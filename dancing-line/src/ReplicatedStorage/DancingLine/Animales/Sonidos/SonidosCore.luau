--!strict
-- SonidosCore: motor común de GolemSonidos y AnimalSonidos (LocalScript / cliente).
-- · Sonidos 3D colgados de un Attachment del modelo (RollOff InverseTapered, distancias por config).
-- · Límite global de voces simultáneas con prioridad (voz > sfx > paso > ambiente).
-- · Observa el AnimalAnimator de cada modelo (anim.base / anim.acc) cada frame: dispara sonidos al
--   cambiar de clip y pisadas al cruzar las fases del ciclo de marcha (FasesPasos).
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Core = {}
Core.PRIORIDAD = { voz = 4, emote = 4, sfx = 3, ding = 4, paso = 2, ambiente = 1 }

local activos = 0          -- sonidos de un disparo sonando ahora mismo
local maxVoces = 10
local observados: { any } = {}
local conexion: RBXScriptConnection? = nil
local rng = Random.new()

function Core.grupo(nombre: string): SoundGroup
	local g = SoundService:FindFirstChild(nombre)
	if not g then
		g = Instance.new("SoundGroup")
		g.Name = nombre
		g.Volume = 1
		g.Parent = SoundService
	end
	return g :: SoundGroup
end

function Core.limite(n: number) maxVoces = n end

local function camara(): Vector3
	local c = workspace.CurrentCamera
	return if c then c.CFrame.Position else Vector3.zero
end

-- fuente 3D de un modelo: un Attachment en el ancla con un pool de Sound reutilizables por id
function Core.fuente(modelo: Model, ancla: BasePart, cfg: any, grupo: SoundGroup)
	local at = Instance.new("Attachment")
	at.Name = "Sonidos"
	at.Parent = ancla
	local f = { modelo = modelo, ancla = ancla, at = at, cfg = cfg, grupo = grupo, pool = {}, bucles = {} }
	modelo.Destroying:Connect(function() Core.olvidar(f) end)
	return f
end

-- (Mixing Line, 18/11/2026) los sonidos viven en HOJAS: un audio con muchos
-- sonidos seguidos. El id es "rbxassetid://<hoja>|<inicio>|<duración>" y el
-- Sound toca solo su trozo (PlaybackRegion; los bucles, con LoopRegion).
-- Un id normal ("rbxassetid://123") sigue valiendo.
local function trozo(id: string): (string, number?, number?)
	local base, ini, dur = id:match("^([^|]+)|([%d%.]+)|([%d%.]+)$")
	if base then
		return base, tonumber(ini), tonumber(dur)
	end
	return id, nil, nil
end

-- lo que dura un sonido (su trozo de la hoja si lo es)
function Core.duracion(id: string?, s: Sound?): number
	if id then
		local _, _, dur = trozo(id)
		if dur then
			return dur
		end
	end
	return if s then s.TimeLength else 1
end

local function nuevoSonido(f: any, id: string): Sound
	local s = Instance.new("Sound")
	local base, ini, dur = trozo(id)
	s.SoundId = base
	if ini and dur then
		s.PlaybackRegionsEnabled = true
		s.PlaybackRegion = NumberRange.new(ini, ini + dur)
		s.LoopRegion = NumberRange.new(ini, ini + dur)
		s:SetAttribute("Ini", ini)
		s:SetAttribute("Dur", dur)
	end
	s.RollOffMode = Enum.RollOffMode.InverseTapered
	s.RollOffMinDistance = f.cfg.DISTANCIA_MIN
	s.RollOffMaxDistance = f.cfg.DISTANCIA_MAX
	s.SoundGroup = f.grupo
	s.Parent = f.at
	return s
end

-- reproduce una vez. tipo decide volumen (cfg.VOLUMEN[tipo]) y prioridad. Devuelve el Sound o nil si se descartó.
function Core.tocar(f: any, id: string?, tipo: string, op: any?): Sound?
	if not id or id == "" then return nil end
	local o = op or {}
	local pr = Core.PRIORIDAD[tipo] or 2
	if activos >= maxVoces and pr < 4 then return nil end -- lleno: solo pasan voces/emotes
	local lista = f.pool[id]
	if not lista then lista = {}; f.pool[id] = lista end
	local s: Sound? = nil
	for _, c in lista do if not c.IsPlaying then s = c; break end end
	if not s then
		if #lista >= 3 then s = lista[1]; s:Stop() else s = nuevoSonido(f, id); table.insert(lista, s) end
	end
	local snd = s :: Sound
	snd.Looped = false
	snd.Volume = (f.cfg.VOLUMEN[tipo] or 0.5) * (o.volumen or 1) * f.cfg.VOLUMEN_GENERAL
	snd.PlaybackSpeed = (o.tono or 1) * (1 + (o.variacion or 0) * (rng:NextNumber() * 2 - 1))
	snd.TimePosition = snd:GetAttribute("Ini") or 0
	snd:Play()
	activos += 1
	local fin; fin = snd.Ended:Connect(function() activos = math.max(0, activos - 1); fin:Disconnect() end)
	task.delay(8, function() if fin.Connected then fin:Disconnect(); activos = math.max(0, activos - 1) end end)
	return snd
end

-- bucle con nombre (ambiente, jadeo, ronquido…). id nil/"" lo apaga.
function Core.bucle(f: any, clave: string, id: string?, tipo: string, op: any?)
	local b = f.bucles[clave]
	if not id or id == "" then
		if b then b:Stop() end
		return
	end
	if not b or b:GetAttribute("Clave") ~= id then
		if b then b:Destroy() end
		b = nuevoSonido(f, id)
		b:SetAttribute("Clave", id)
		b.Looped = true
		f.bucles[clave] = b
	end
	local o = op or {}
	b.Volume = (f.cfg.VOLUMEN[tipo] or 0.2) * (o.volumen or 1) * f.cfg.VOLUMEN_GENERAL
	b.PlaybackSpeed = o.tono or 1
	if not b.IsPlaying then
		-- cada animal arranca el bucle en otro punto (dentro de su trozo)
		local ini = b:GetAttribute("Ini") or 0
		local largo = b:GetAttribute("Dur") or b.TimeLength
		b.TimePosition = ini + rng:NextNumber() * math.max(0, largo - 0.1)
		b:Play()
	end
end

function Core.cerca(f: any, dist: number): boolean
	return (f.ancla.Position - camara()).Magnitude <= dist
end

function Core.elegir(lista: { string }): string
	return lista[rng:NextInteger(1, #lista)]
end

function Core.olvidar(f: any)
	for i, o in observados do
		if o.f == f then table.remove(observados, i); break end
	end
	if f.at then f.at:Destroy() end
end

-- observa un AnimalAnimator. ganchos = { alCambiarBase(f, clip), alAccion(f, clip), alPisar(f, clip, i), cadaFrame(f, dt) }
-- fases = { [clip] = {0, 0.5, ...} } (FasesPasos)
function Core.observar(f: any, anim: any, fases: any, ganchos: any)
	table.insert(observados, { f = f, anim = anim, fases = fases or {}, g = ganchos, base = nil, acc = nil, u = 0 })
	if conexion then return end
	conexion = RunService.Heartbeat:Connect(function(dt)
		for _, o in observados do
			local a = o.anim
			local b = a.base
			if b ~= o.base then
				o.base = b
				o.u = if b and b.c then (b.t / b.c.dur) % 1 else 0
				if b and b.c and o.g.alCambiarBase then o.g.alCambiarBase(o.f, b.c) end
			elseif b and b.c then
				local u = (b.t / b.c.dur) % 1
				local fs = o.fases[b.c.nombre]
				if fs and o.g.alPisar then
					for i, fase in fs do
						local cruzo = if u >= o.u then (fase > o.u and fase <= u) else (fase > o.u or fase <= u)
						if cruzo then o.g.alPisar(o.f, b.c, i) end
					end
				end
				o.u = u
			end
			local ac = a.acc
			if ac ~= o.acc then
				o.acc = ac
				if ac and ac.c and not ac.saliendo and o.g.alAccion then o.g.alAccion(o.f, ac.c) end
			end
			if o.g.cadaFrame then o.g.cadaFrame(o.f, dt) end
		end
	end)
end

return Core
