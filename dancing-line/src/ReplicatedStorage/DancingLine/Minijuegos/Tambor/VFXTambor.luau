--[[
	VFXTambor (ModuleScript, CLIENTE) · El Tambor del Compás · Mixing Line
	Destellos, partículas, luces, sacudidas y recorridos de cámara, por EVENTO del juego.

	local VFX = require(ReplicatedStorage.Minijuegos.Tambor.VFXTambor)
	VFX.disparar(zona, "golpe_perfecto", { golpe = "PUM", quien = "Jugador" })
	VFX.fiebre(zona, true)                       -- halo + chispas continuas; VFX.fiebre(zona, false) lo apaga
	VFX.recorrido(workspace.CurrentCamera, zona, "intro", function() ... end)

	- Las anclas son los Attachments de ConstruirZonaTambor (Part "Anclas"). "{golpe}" -> PUM|TAC, "{quien}" -> Jugador|Maestro.
	- Texturas: sube vfx/png/*.png y pega los rbxassetid en VFX.Texturas (mismo nombre de archivo).
	- Sonidos: VFX.Eventos[e].sonido es una clave de SonidosTamborConfig.JUEGO; si pasas ctx.sonar = function(clave) end, se llama.
	- UI: VFX.Eventos[e].ui es una clave de TamborUIConfig.Anim (la dispara tu controlador de UI con ctx.ui(clave)).
	- Coste: cada golpe crea <= 3 emisores con Emit() (sin Rate) que se destruyen con Debris; la fiebre usa 2 emisores fijos.
]]
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local VFX = {}

-- (Mixing Line) las texturas subidas a Roblox, de IdsTambor (tools/minijuegos/ids_tambor.luau)
VFX.Texturas = require(script.Parent:WaitForChild("IdsTambor")).vfx

local function hex(h: string): Color3 return Color3.fromHex(h) end
VFX.Colores = {
	oro = hex("FFE2A0"), laton = hex("DEB260"), crema = hex("EFE3C8"), granate = hex("7E2E25"),
	cobre = hex("B8734A"), ceniza = hex("9A9088"), fuego = hex("FF9A40"),
}

-- Plantillas de ParticleEmitter (valores en studs/segundos). emitir = nº de partículas con Emit().
VFX.Emisores = {
	aro_perfecto = { textura = "anillo_golpe", color = { "FFF0C8", "DEB260" }, tam = { 0.6, 5.5 }, transp = { 0, 1 }, vida = { 0.32, 0.32 },
		vel = { 0, 0 }, emitir = 1, luz = 1, orientacion = "VelocityPerpendicular", dir = "Top", zoff = 0.05 },
	onda_perfecta = { textura = "onda", color = { "FFF6E0", "FFE2A0" }, tam = { 1, 8 }, transp = { 0.1, 1 }, vida = { 0.45, 0.45 },
		vel = { 0, 0 }, emitir = 1, luz = 0.8, orientacion = "VelocityPerpendicular", dir = "Top" },
	chispas_oro = { textura = "chispa", color = { "FFF0C8", "DEB260" }, tam = { 0.7, 0 }, transp = { 0, 0.2 }, vida = { 0.35, 0.65 },
		vel = { 7, 14 }, spread = { 70, 70 }, emitir = 16, luz = 1, arrastre = 5, acel = { 0, -10, 0 }, rotvel = { -240, 240 }, dir = "Top" },
	aro_bien = { textura = "anillo_golpe", color = { "F2D7A0", "B8734A" }, tam = { 0.6, 4 }, transp = { 0.2, 1 }, vida = { 0.28, 0.28 },
		vel = { 0, 0 }, emitir = 1, luz = 0.6, orientacion = "VelocityPerpendicular", dir = "Top" },
	chispas_bien = { textura = "chispa", color = { "F2D7A0", "B8734A" }, tam = { 0.45, 0 }, transp = { 0.1, 0.4 }, vida = { 0.25, 0.45 },
		vel = { 5, 9 }, spread = { 60, 60 }, emitir = 7, luz = 0.6, arrastre = 6, acel = { 0, -8, 0 }, dir = "Top" },
	aro_roto = { textura = "anillo_roto", color = { "9A9088", "5E5650" }, tam = { 1.2, 3.2 }, transp = { 0.25, 1 }, vida = { 0.4, 0.4 },
		vel = { 0, 0 }, emitir = 1, luz = 0, orientacion = "VelocityPerpendicular", dir = "Top", rot = { 0, 360 } },
	polvo_fallo = { textura = "polvo", color = { "B8A48E", "6E6252" }, tam = { 1, 2.6 }, transp = { 0.45, 1 }, vida = { 0.6, 0.9 },
		vel = { 1.5, 3 }, spread = { 80, 80 }, emitir = 5, luz = 0, arrastre = 3, rot = { 0, 360 }, rotvel = { -40, 40 }, dir = "Top" },
	notas_frase = { textura = "nota", color = { "EFE3C8", "DEB260" }, tam = { 0.9, 0.5 }, transp = { 0, 1 }, vida = { 1.1, 1.5 },
		vel = { 3, 5 }, spread = { 35, 35 }, emitir = 6, luz = 0.3, acel = { 0, 1.5, 0 }, rot = { -20, 20 }, rotvel = { -30, 30 }, dir = "Top" },
	onda_escenario = { textura = "onda", color = { "FFE2A0", "DEB260" }, tam = { 3, 26 }, transp = { 0.2, 1 }, vida = { 0.7, 0.7 },
		vel = { 0, 0 }, emitir = 1, luz = 0.7, orientacion = "VelocityPerpendicular", dir = "Top" },
	halo_fiebre = { textura = "brillo_fiebre", color = { "FFFFFF", "FFFFFF" }, tam = { 13, 15 }, transp = { 0.35, 0.6 }, vida = { 1.2, 1.2 },
		vel = { 0, 0 }, rate = 2.5, luz = 1, rotvel = { -10, 10 }, dir = "Front", zoff = -0.5 },
	chispas_fiebre = { textura = "chispa", color = { "FFD080", "FF9A40" }, tam = { 0.5, 0 }, transp = { 0, 0.3 }, vida = { 1, 1.6 },
		vel = { 1, 3 }, spread = { 180, 180 }, rate = 14, luz = 1, acel = { 0, 2.5, 0 }, rotvel = { -90, 90 }, dir = "Top", forma = { 14, 1, 10 } },
	destello_fiebre = { textura = "brillo", color = { "FFE2A0", "FF9A40" }, tam = { 4, 18 }, transp = { 0, 1 }, vida = { 0.5, 0.5 },
		vel = { 0, 0 }, emitir = 1, luz = 1, dir = "Front" },
	confeti = { textura = "confeti", flipbook = "Grid4x4", color = { "FFFFFF", "FFFFFF" }, tam = { 0.5, 0.45 }, transp = { 0, 0.1 }, vida = { 2.6, 3.6 },
		vel = { 22, 32 }, spread = { 22, 22 }, emitir = 70, luz = 0, arrastre = 1.4, acel = { 0, -14, 0 }, rot = { 0, 360 }, rotvel = { -300, 300 }, dir = "Front" },
	estrellas_victoria = { textura = "estrella", color = { "FFE2A0", "DEB260" }, tam = { 0.8, 0.2 }, transp = { 0, 0.6 }, vida = { 1.2, 1.8 },
		vel = { 6, 10 }, spread = { 50, 50 }, emitir = 18, luz = 0.8, acel = { 0, -6, 0 }, rotvel = { -120, 120 }, dir = "Top" },
	humo_entrada = { textura = "humo", flipbook = "Grid2x2", color = { "C9B8A4", "8C7A66" }, tam = { 1.4, 3.4 }, transp = { 0.55, 1 }, vida = { 1.6, 2.2 },
		vel = { 0.6, 1.4 }, spread = { 180, 180 }, emitir = 8, luz = 0, rot = { 0, 360 }, rotvel = { -20, 20 }, dir = "Top" },
}

-- Evento -> qué se ve, qué suena, qué luz/cámara/UI. Las anclas admiten {golpe} y {quien}.
VFX.Eventos = {
	golpe_maestro = { -- el golem toca un golpe de la frase (sin juicio)
		emisores = { { "aro_bien", "VFX_{golpe}_Maestro" } }, iluminar = { quien = "Maestro", dur = 0.1 },
		sonido = "{golpe_min}", anim_golem = "golpe_{golpe_min}",
	},
	golpe_perfecto = {
		emisores = { { "aro_perfecto", "VFX_{golpe}_{quien}" }, { "onda_perfecta", "VFX_{golpe}_{quien}" }, { "chispas_oro", "VFX_{golpe}_{quien}" } },
		luz = { ancla = "VFX_PUM_{quien}", color = "FFE2A0", brillo = 4, rango = 14, dur = 0.22 },
		iluminar = { dur = 0.14 }, sacudida = { 0.10, 0.10 }, sonido = "{golpe_min}_perfecto", sonido2 = "juicio_perfecto", ui = "juicio_pop",
	},
	-- (Mixing Line, 19/11/2026) el golpe del otro jugador en el dúo: se ve y se
	-- oye en su tambor, sin juicio (el juez es de cada uno)
	-- (Mixing Line, 19/11/2026) la GUÍA: tu tambor se enciende en el momento
	-- en que te toca dar ese golpe
	guia = { iluminar = { dur = 0.16 } },
	golpe_rival = {
		emisores = { { "aro_bien", "VFX_{golpe}_{quien}" } }, iluminar = { dur = 0.1 }, sonido = "{golpe_min}",
	},
	golpe_bien = {
		emisores = { { "aro_bien", "VFX_{golpe}_{quien}" }, { "chispas_bien", "VFX_{golpe}_{quien}" } },
		luz = { ancla = "VFX_PUM_{quien}", color = "F2D7A0", brillo = 2.2, rango = 10, dur = 0.16 },
		iluminar = { dur = 0.1 }, sonido = "{golpe_min}", sonido2 = "juicio_bien", ui = "juicio_pop",
	},
	golpe_justo = {
		emisores = { { "aro_bien", "VFX_{golpe}_{quien}" } }, iluminar = { dur = 0.08 }, sonido = "{golpe_min}", ui = "juicio_pop",
	},
	fallo = {
		emisores = { { "aro_roto", "VFX_PUM_{quien}" }, { "polvo_fallo", "VFX_PUM_{quien}" } },
		sacudida = { 0.06, 0.18 }, sonido = "fallo", ui = "temblar", anim_golem = "decepcion",
	},
	frase_completa = {
		emisores = { { "onda_escenario", "VFX_Escenario" }, { "notas_frase", "VFX_PUM_Jugador" } },
		luz = { ancla = "VFX_Escenario", color = "FFD8A0", brillo = 3, rango = 24, dur = 0.5 },
		sonido = "frase_completa", ui = "destello_acierto", anim_golem = "aprobar",
	},
	fiebre_on = {
		emisores = { { "destello_fiebre", "VFX_Fiebre" }, { "onda_escenario", "VFX_Escenario" } },
		continuo = true, sacudida = { 0.14, 0.25 }, sonido = "fiebre_on", bucle = "fiebre_bucle", ui = "pulso_fiebre", anim_golem = "celebrar_fiebre",
	},
	victoria = {
		emisores = { { "confeti", "VFX_Confeti_L" }, { "confeti", "VFX_Confeti_R" }, { "estrellas_victoria", "VFX_Escenario" } },
		luz = { ancla = "VFX_Escenario", color = "FFE2A0", brillo = 4, rango = 30, dur = 1.2 },
		sonido = "victoria", sonido2 = "aplauso_publico", ui = "sello_golpe", anim_golem = "reverencia_final",
	},
	entrada = { emisores = { { "humo_entrada", "VFX_Entrada" } }, sonido = "ui_click" },
}

-- Recorridos de cámara: cada paso va a la CFrame (lookAt) y FOV del Attachment ancla. dur = segundos hasta llegar.
VFX.Camaras = {
	intro = {
		{ ancla = "Camara_Intro_1", dur = 0 },
		{ ancla = "Camara_Intro_2", dur = 2.2, estilo = "Sine", dir = "InOut" },
		{ ancla = "Camara_Intro_3", dur = 1.6, estilo = "Quad", dir = "InOut", pausa = 0.8 },   -- el golem saluda (clip "saludar")
		{ ancla = "Camara_Juego", dur = 1.1, estilo = "Quart", dir = "Out" },
	},
	intro_movil = {
		{ ancla = "Camara_Intro_1", dur = 0 },
		{ ancla = "Camara_Intro_3", dur = 2.4, estilo = "Sine", dir = "InOut", pausa = 0.6 },
		{ ancla = "Camara_Juego_Movil", dur = 1.1, estilo = "Quart", dir = "Out" },
	},
	duo = { { ancla = "Camara_Intro_1", dur = 0 }, { ancla = "Camara_Duo", dur = 2.0, estilo = "Sine", dir = "InOut" } },
	outro = {
		{ ancla = "Camara_Outro_1", dur = 0.9, estilo = "Quad", dir = "Out", pausa = 1.6 },       -- contrapicado: reverencia del golem
		{ ancla = "Camara_Outro_2", dur = 3.0, estilo = "Sine", dir = "InOut" },
	},
}

-------------------------------------------------------------------------------- utilidades
local function sustituir(s: string, ctx: any): string
	local golpe = (ctx and ctx.golpe) or "PUM"
	local r = s:gsub("{golpe_min}", string.lower(golpe)):gsub("{golpe}", golpe):gsub("{quien}", (ctx and ctx.quien) or "Jugador")
	return r
end

local function ancla(zona: Model, nombre: string): Attachment?
	local raiz = zona:FindFirstChild("Anclas")
	local a = raiz and raiz:FindFirstChild(nombre)
	if a and a:IsA("Attachment") then return a end
	return nil
end

local function rango(par: { number }): NumberRange return NumberRange.new(par[1], par[2]) end

function VFX.crearEmisor(nombre: string, padre: Instance): ParticleEmitter
	local d = VFX.Emisores[nombre]
	assert(d, "VFXTambor: emisor desconocido " .. nombre)
	local e = Instance.new("ParticleEmitter")
	e.Name = nombre
	local id = VFX.Texturas[d.textura]
	e.Texture = if id and id ~= "" then id else "rbxasset://textures/particles/sparkles_main.dds"
	e.Color = ColorSequence.new(hex(d.color[1]), hex(d.color[2]))
	e.Size = NumberSequence.new(d.tam[1], d.tam[2])
	e.Transparency = NumberSequence.new(d.transp[1], d.transp[2])
	e.Lifetime = rango(d.vida)
	e.Speed = rango(d.vel)
	e.LightEmission = d.luz or 0
	e.LightInfluence = if (d.luz or 0) > 0.5 then 0 else 0.6
	e.Rate = d.rate or 0
	e.Enabled = d.rate ~= nil
	e.Drag = d.arrastre or 0
	if d.spread then e.SpreadAngle = Vector2.new(d.spread[1], d.spread[2]) end
	if d.acel then e.Acceleration = Vector3.new(d.acel[1], d.acel[2], d.acel[3]) end
	if d.rot then e.Rotation = rango(d.rot) end
	if d.rotvel then e.RotSpeed = rango(d.rotvel) end
	if d.orientacion then e.Orientation = (Enum.ParticleOrientation :: any)[d.orientacion] end
	e.EmissionDirection = (Enum.NormalId :: any)[d.dir or "Top"]
	if d.flipbook then
		e.FlipbookLayout = (Enum.ParticleFlipbookLayout :: any)[d.flipbook]
		e.FlipbookMode = if d.flipbook == "Grid4x4" then Enum.ParticleFlipbookMode.Random else Enum.ParticleFlipbookMode.OneShot
	end
	if d.forma then
		e.Shape = Enum.ParticleEmitterShape.Box
		e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	end
	e.Parent = padre
	return e
end

-- Attachment temporal en el mundo, copiando la orientación del ancla (Top = arriba del ancla; para los parches, la normal del parche)
local function puntoTemporal(a: Attachment, zoff: number?): Attachment
	local t = Instance.new("Attachment")
	t.Name = "VFX_tmp"
	t.Parent = a.Parent
	t.CFrame = a.CFrame * CFrame.new(0, 0, -(zoff or 0))
	return t
end

function VFX.sacudir(camara: Camera, fuerza: number, dur: number)
	local t0 = os.clock()
	local con: RBXScriptConnection
	con = RunService.RenderStepped:Connect(function()
		local k = (os.clock() - t0) / dur
		if k >= 1 then con:Disconnect() return end
		local a = fuerza * (1 - k) ^ 2
		camara.CFrame = camara.CFrame * CFrame.new((math.random() - 0.5) * a, (math.random() - 0.5) * a, 0)
	end)
end

local function flashLuz(zona: Model, l: any, ctx: any)
	local a = ancla(zona, sustituir(l.ancla, ctx))
	if not a then return end
	local p = Instance.new("PointLight")
	p.Color = hex(l.color); p.Brightness = l.brillo; p.Range = l.rango; p.Shadows = false
	p.Parent = a
	TweenService:Create(p, TweenInfo.new(l.dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Brightness = 0 }):Play()
	Debris:AddItem(p, l.dur + 0.1)
end

local continuos: { [Model]: { Instance } } = {}

-- ctx: { golpe = "PUM"|"TAC", quien = "Jugador"|"Maestro", camara = Camera?, sonar = (clave) -> ()?, ui = (anim) -> ()?, golem = AnimalAnimator? }
function VFX.disparar(zona: Model, evento: string, ctx: any?)
	local ev = VFX.Eventos[evento]
	if not ev then warn("VFXTambor: evento desconocido", evento) return end
	ctx = ctx or {}
	for _, par in ev.emisores or {} do
		local a = ancla(zona, sustituir(par[2], ctx))
		if a then
			local d = VFX.Emisores[par[1]]
			local t = puntoTemporal(a, d.zoff)
			local e = VFX.crearEmisor(par[1], t)
			if not e.Enabled then e:Emit(d.emitir or 1) end
			Debris:AddItem(t, (d.vida[2] or 1) + 0.2)
		end
	end
	if ev.luz then flashLuz(zona, ev.luz, ctx) end
	if ev.iluminar then
		local p = zona:FindFirstChild("Zona_" .. (ctx.golpe or "PUM") .. "_" .. (ev.iluminar.quien or ctx.quien or "Jugador"), true)
		if p and p:IsA("BasePart") then
			-- (Mixing Line) lo de antes se guarda UNA vez: si dos luces se
			-- pisaban, la segunda guardaba el Neon y el parche se quedaba encendido
			if p:GetAttribute("ColorOrig") == nil then
				p:SetAttribute("ColorOrig", p.Color)
				p:SetAttribute("MatOrig", p.Material.Name)
			end
			local n = (p:GetAttribute("Luces") or 0) + 1
			p:SetAttribute("Luces", n)
			p.Material = Enum.Material.Neon
			p.Color = if (ctx.golpe or "PUM") == "PUM" then hex("F2D7A0") else hex("FFE2A8")
			task.delay(ev.iluminar.dur or 0.12, function()
				if p:GetAttribute("Luces") == n then
					p.Material = Enum.Material[p:GetAttribute("MatOrig")]
					p.Color = p:GetAttribute("ColorOrig")
				end
			end)
		end
	end
	if ev.sacudida and ctx.camara then VFX.sacudir(ctx.camara, ev.sacudida[1], ev.sacudida[2]) end
	if ctx.sonar then
		if ev.sonido then ctx.sonar(sustituir(ev.sonido, ctx)) end
		if ev.sonido2 then ctx.sonar(ev.sonido2) end
	end
	if ctx.ui and ev.ui then ctx.ui(ev.ui) end
	if ctx.golem and ev.anim_golem then   -- AnimalAnimator del golem
		local clip = sustituir(ev.anim_golem, ctx)
		if clip == "celebrar_fiebre" then ctx.golem:base_(clip, 0.2) else ctx.golem:accion(clip) end
	end
	if evento == "fiebre_on" then VFX.fiebre(zona, true) end
end

function VFX.fiebre(zona: Model, activa: boolean)
	if continuos[zona] then
		for _, i in continuos[zona] do i:Destroy() end
		continuos[zona] = nil
	end
	if not activa then return end
	local lista = {}
	local aF, aE = ancla(zona, "VFX_Fiebre"), ancla(zona, "VFX_Escenario")
	if aF then
		local t = puntoTemporal(aF, VFX.Emisores.halo_fiebre.zoff); VFX.crearEmisor("halo_fiebre", t); table.insert(lista, t)
	end
	if aE then
		local t = puntoTemporal(aE, 0); VFX.crearEmisor("chispas_fiebre", t); table.insert(lista, t)
	end
	continuos[zona] = lista
end

-- Recorrido de cámara por anclas (Scriptable durante el recorrido). alTerminar se llama al final.
function VFX.recorrido(camara: Camera, zona: Model, nombre: string, alTerminar: (() -> ())?)
	local pasos = VFX.Camaras[nombre]
	assert(pasos, "VFXTambor: recorrido desconocido " .. nombre)
	camara.CameraType = Enum.CameraType.Scriptable
	task.spawn(function()
		for _, p in pasos do
			local a = ancla(zona, p.ancla)
			if a then
				local fov = (a:GetAttribute("FOV") :: number?) or camara.FieldOfView
				if p.dur <= 0 then
					camara.CFrame = a.WorldCFrame; camara.FieldOfView = fov
				else
					local info = TweenInfo.new(p.dur, (Enum.EasingStyle :: any)[p.estilo or "Sine"], (Enum.EasingDirection :: any)[p.dir or "InOut"])
					local tw = TweenService:Create(camara, info, { CFrame = a.WorldCFrame, FieldOfView = fov })
					tw:Play(); tw.Completed:Wait()
				end
				if p.pausa then task.wait(p.pausa) end
			end
		end
		if alTerminar then alTerminar() end
	end)
end

return VFX
