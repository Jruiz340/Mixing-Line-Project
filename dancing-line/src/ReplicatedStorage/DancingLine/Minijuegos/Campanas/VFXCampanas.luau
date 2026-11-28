--[[
	VFXCampanas (ModuleScript, CLIENTE) · La Campanería · Mixing Line
	Raíles de luz (las notas bajan hacia cada campana), tañidos (la campana se balancea + ondas de sonido + notas), notas largas
	(aro que vibra mientras se mantiene), frase perfecta (repica la campana mayor de la torre), autómatas de latón en las campanas
	libres, círculos (libre / humano / yo / autómata), horno de Tío Crisol, partículas por EVENTO y cámaras.
	Lo usa CampanasJuego (misma carpeta que CampanasLogica y ConstruirZonaCampanas).

	local VFX = require(ReplicatedStorage.Minijuegos.Campanas.VFXCampanas)
	VFX.circulos(zona, {userId|0 x6}, miUserId)        -- color de cada círculo + autómatas en las campanas libres (en partida)
	VFX.automatas(zona, {true, false, ...})            -- crea / quita los autómatas de latón
	VFX.rieles(zona, P, g, resueltas)                  -- cada frame: enciende las luces de los raíles (LEAD tiempos de antelación)
	VFX.tanido(zona, 3, "perfecto", ctx)               -- tipo: perfecto | bien | justo | fallo · ctx.automata = true para los autómatas
	VFX.sostener(zona, 3, true) · VFX.frase(zona, "perfecta", ctx) · VFX.horno(zona, 0.8) · VFX.final(zona, rango, ctx)
	VFX.disparar(zona, "inicio", { sonar = fn }) · VFX.recorrido(zona, "intro", dur) · VFX.camara(zona, "Camara_Juego", 0.8)
	VFX.limpiar(zona)

	- Cada campana tiene su color + su FORMA (círculo, triángulo, cuadrado, rombo, hexágono, estrella) en el HUD + su NOTA: nunca sólo color.
	- Texturas: sube vfx/png/*.png y pega los rbxassetid en VFX.Texturas (mismo nombre de archivo).
	- Sonidos: claves de SonidosCampanasConfig.JUEGO (ctx.sonar(clave)).
]]
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local base = script.Parent
local CZ = require(base:WaitForChild("ConstruirZonaCampanas"))
local L = require(base:WaitForChild("CampanasLogica"))

local VFX = {}
VFX.LEAD = 3                  -- tiempos de antelación con que una nota aparece arriba del raíl
VFX.Texturas = {
	onda = "", campanita = "", chispa = "", brillo = "", estrella = "", confeti = "", humo = "", rayos = "", engranaje = "",
	brasa = "", nota_corchea = "", partitura = "", clanc = "",
}
-- (Mixing Line, 28/11/2026) los ids subidos (tools/minijuegos/ids_campanas.luau)
do
	local m = base:FindFirstChild("IdsCampanas")
	local ok, I = pcall(function() return m and require(m :: ModuleScript) end)
	if ok and I and I.vfx then
		for k, v in I.vfx do VFX.Texturas[k] = v end
	end
end
local function hex(h: string): Color3 return Color3.fromHex(h) end
VFX.Colores = { oro = hex("FFE2A0"), laton = hex("DEB260"), crema = hex("EFE3C8"), bronce = hex("C08A48"), brasa = hex("FF8A3A") }
local function colorCampana(i: number): Color3 return hex(L.CAMPANAS[i].color) end

-------------------------------------------------------------------------------- emisores (studs / segundos) · tinte = toma ctx.color
VFX.Emisores = {
	onda_perfecto = { textura = "onda", color = { "FFFFFF", "FFFFFF" }, tam = { 1.5, 9 }, transp = { 0.1, 1 }, vida = { 0.55, 0.55 },
		vel = { 0, 0 }, emitir = 2, luz = 1, orientacion = "FacingCamera", dir = "Top", tinte = true },
	onda_bien = { textura = "onda", color = { "FFFFFF", "FFFFFF" }, tam = { 1.2, 6 }, transp = { 0.3, 1 }, vida = { 0.45, 0.45 },
		vel = { 0, 0 }, emitir = 1, luz = 0.8, orientacion = "FacingCamera", dir = "Top", tinte = true },
	notas_perfecto = { textura = "nota_corchea", color = { "FFE2A0", "FFF0C8" }, tam = { 0.8, 0.4 }, transp = { 0, 1 }, vida = { 1.0, 1.3 },
		vel = { 4, 8 }, spread = { 40, 40 }, emitir = 7, luz = 1, acel = { 0, -2, 0 }, rotvel = { -90, 90 }, dir = "Top", tinte = true },
	chispas_bronce = { textura = "chispa", color = { "FFE2A0", "DEB260" }, tam = { 0.35, 0 }, transp = { 0, 0.4 }, vida = { 0.3, 0.6 },
		vel = { 6, 12 }, spread = { 80, 80 }, emitir = 10, luz = 1, arrastre = 3, acel = { 0, -10, 0 }, dir = "Bottom" },
	clanc = { textura = "clanc", color = { "B8A48E", "8A7A68" }, tam = { 1.4, 1.8 }, transp = { 0, 1 }, vida = { 0.5, 0.5 },
		vel = { 1, 1 }, emitir = 1, luz = 0, dir = "Top", yoff = 1.4 },
	humo_fallo = { textura = "humo", color = { "B8A48E", "6E6252" }, tam = { 0.8, 2.4 }, transp = { 0.5, 1 }, vida = { 0.7, 0.9 },
		vel = { 1, 2 }, spread = { 60, 60 }, emitir = 3, luz = 0, rot = { 0, 360 }, rotvel = { -40, 40 }, dir = "Top" },
	aro_sostener = { textura = "onda", color = { "FFFFFF", "FFFFFF" }, tam = { 2.6, 3.2 }, transp = { 0.35, 0.8 }, vida = { 0.3, 0.3 },
		vel = { 0, 0 }, emitir = 1, luz = 1, orientacion = "FacingCamera", dir = "Top", tinte = true },
	rayos_mayor = { textura = "rayos", color = { "FFE2A0", "FFC266" }, tam = { 3, 16 }, transp = { 0.1, 1 }, vida = { 0.9, 0.9 },
		vel = { 0, 0 }, emitir = 1, luz = 1, rotvel = { 30, 60 }, dir = "Top" },
	onda_mayor = { textura = "onda", color = { "FFE2A0", "DEB260" }, tam = { 3, 34 }, transp = { 0.2, 1 }, vida = { 1.1, 1.1 },
		vel = { 0, 0 }, emitir = 2, luz = 0.9, orientacion = "FacingCamera", dir = "Top" },
	campanitas = { textura = "campanita", color = { "FFE2A0", "DEB260" }, tam = { 1.0, 0.5 }, transp = { 0, 1 }, vida = { 1.4, 1.9 },
		vel = { 6, 10 }, spread = { 55, 55 }, emitir = 10, luz = 0.8, acel = { 0, -5, 0 }, rotvel = { -120, 120 }, dir = "Top" },
	confeti = { textura = "confeti", flipbook = "Grid4x4", color = { "FFFFFF", "FFFFFF" }, tam = { 0.5, 0.45 }, transp = { 0, 0.1 }, vida = { 2.6, 3.6 },
		vel = { 18, 28 }, spread = { 25, 25 }, emitir = 60, luz = 0, arrastre = 1.4, acel = { 0, -12, 0 }, rot = { 0, 360 }, rotvel = { -300, 300 }, dir = "Front" },
	estrellas = { textura = "estrella", color = { "FFE2A0", "DEB260" }, tam = { 0.8, 0.2 }, transp = { 0, 0.6 }, vida = { 1.2, 1.8 },
		vel = { 6, 10 }, spread = { 50, 50 }, emitir = 16, luz = 0.8, acel = { 0, -6, 0 }, rotvel = { -120, 120 }, dir = "Top", yoff = 2 },
	brasas = { textura = "brasa", color = { "FFC266", "FF6A2A" }, tam = { 0.3, 0.05 }, transp = { 0, 0.3 }, vida = { 0.8, 1.4 },
		vel = { 2, 5 }, spread = { 25, 25 }, emitir = 12, luz = 1, acel = { 0, 3, 0 }, dir = "Top" },
	humo_golem = { textura = "humo", color = { "D8CCBC", "8A7E70" }, tam = { 1.0, 4.0 }, transp = { 0.3, 1 }, vida = { 1.4, 2.0 },
		vel = { 3, 5 }, spread = { 15, 15 }, emitir = 6, luz = 0, rot = { 0, 360 }, rotvel = { -30, 30 }, dir = "Top" },
	engranajes = { textura = "engranaje", color = { "DEB260", "B48F55" }, tam = { 0.5, 0.3 }, transp = { 0, 1 }, vida = { 0.6, 0.9 },
		vel = { 3, 5 }, spread = { 50, 50 }, emitir = 3, luz = 0.3, acel = { 0, -8, 0 }, rotvel = { -300, 300 }, dir = "Top" },
	partituras = { textura = "partitura", color = { "F1E8D2", "D9CCAA" }, tam = { 0.9, 0.8 }, transp = { 0, 0.4 }, vida = { 1.6, 2.2 },
		vel = { 4, 7 }, spread = { 40, 40 }, emitir = 6, luz = 0, arrastre = 1.5, acel = { 0, -3, 0 }, rotvel = { -150, 150 }, dir = "Top" },
}

-------------------------------------------------------------------------------- eventos
-- emisores = { {plantilla, ancla} } · ancla "@pos" = ctx.pos o la campana ctx.campana
VFX.Eventos = {
	perfecto = { emisores = { { "onda_perfecto", "@pos" }, { "notas_perfecto", "@pos" }, { "chispas_bronce", "@pos" } },
		luz = { ancla = "@pos", color = "FFE2A0", brillo = 3, rango = 12, dur = 0.25 }, sonido = "tano_perfecto" },
	bien = { emisores = { { "onda_bien", "@pos" }, { "chispas_bronce", "@pos" } }, sonido = "tano_bien" },
	justo = { emisores = { { "onda_bien", "@pos" } } },
	fallo = { emisores = { { "clanc", "@pos" }, { "humo_fallo", "@pos" } }, sacudidaMia = { 0.1, 0.2 } },
	frase_perfecta = { emisores = { { "rayos_mayor", "VFX_CampanaMayor" }, { "onda_mayor", "VFX_CampanaMayor" }, { "campanitas", "VFX_CampanaMayor" } },
		luz = { ancla = "VFX_CampanaMayor", color = "FFE2A0", brillo = 5, rango = 34, dur = 0.8 }, sonido = "armonia_repique" },
	frase_rota = { emisores = {}, sonido = "armonia_rota" },
	horno = { emisores = { { "brasas", "VFX_Horno" } } },
	humo_golem = { emisores = { { "humo_golem", "VFX_Golem" } }, sonido = "fundidor_humo" },
	automata = { emisores = { { "engranajes", "@pos" } }, sonido = "automata_cuerda" },
	partitura = { emisores = { { "partituras", "VFX_Centro" } }, sonido = "partitura_entrega" },
	inicio = { emisores = { { "onda_mayor", "VFX_CampanaMayor" } }, sonido = "cancion_empieza" },
	repique = { emisores = { { "confeti", "VFX_Confeti_L" }, { "confeti", "VFX_Confeti_R" }, { "estrellas", "VFX_Centro" }, { "campanitas", "VFX_CampanaMayor" } },
		luz = { ancla = "VFX_CampanaMayor", color = "FFE2A0", brillo = 5, rango = 36, dur = 1.4 }, sonido = "rango_repique" },
	aplausos = { emisores = { { "estrellas", "VFX_Centro" } }, sonido = "rango_aplausos" },
	silencio = { emisores = { { "humo_fallo", "VFX_Centro" } }, sonido = "rango_silencio" },
}

-------------------------------------------------------------------------------- cámaras (anclas de la zona; FOV en el atributo "FOV")
VFX.Camaras = {
	intro = {
		{ ancla = "Camara_Intro_1", dur = 0 },
		{ ancla = "Camara_Intro_2", dur = 1.4, estilo = "Sine", dir = "InOut", pausa = 0.3 },   -- sube a la torre: Gaspar en el nido
		{ ancla = "Camara_Intro_3", dur = 1.2, estilo = "Quad", dir = "InOut", pausa = 0.5 },   -- Tío Crisol tararea la nota
		{ ancla = "Camara_Juego", dur = 1.0, estilo = "Quart", dir = "Out" },
	},
	intro_movil = {
		{ ancla = "Camara_Intro_1", dur = 0 },
		{ ancla = "Camara_Intro_3", dur = 1.8, estilo = "Sine", dir = "InOut", pausa = 0.5 },
		{ ancla = "Camara_Juego_Movil", dur = 1.2, estilo = "Quart", dir = "Out" },
	},
	final = {
		{ ancla = "Camara_Final_1", dur = 1.0, estilo = "Quad", dir = "Out", pausa = 1.2 },
		{ ancla = "Camara_Final_2", dur = 2.4, estilo = "Sine", dir = "InOut" },
	},
}

-------------------------------------------------------------------------------- utilidades
local function ancla(zona: Model, nombre: string): Attachment?
	local raiz = zona:FindFirstChild("Anclas")
	local a = raiz and raiz:FindFirstChild(nombre)
	if a and a:IsA("Attachment") then return a end
	return nil
end
local function rango(par: { number }): NumberRange return NumberRange.new(par[1], par[2]) end

function VFX.crearEmisor(nombre: string, padre: Instance): ParticleEmitter
	local d = VFX.Emisores[nombre]
	assert(d, "VFXCampanas: emisor desconocido " .. nombre)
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
	e.Rate = 0
	e.Enabled = false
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

-- posición del evento: ctx.pos > ancla VFX_Campana_<ctx.campana>
local function posEvento(zona: Model, ctx: any): Vector3?
	if ctx.pos then return ctx.pos end
	if ctx.campana then local a = ancla(zona, "VFX_Campana_" .. ctx.campana); if a then return a.WorldPosition end end
	return nil
end
local function puntoTemporal(zona: Model, nombre: string, ctx: any, yoff: number?): Attachment?
	local raiz = zona:FindFirstChild("Anclas") :: BasePart?
	if not raiz then return nil end
	local t = Instance.new("Attachment")
	t.Name = "VFX_tmp"
	if nombre == "@pos" then
		local p = posEvento(zona, ctx)
		if not p then t:Destroy(); return nil end
		t.CFrame = raiz.CFrame:ToObjectSpace(CFrame.new(p + Vector3.new(0, yoff or 0, 0)))
	else
		local a = ancla(zona, nombre)
		if not a then t:Destroy(); return nil end
		t.CFrame = a.CFrame * CFrame.new(0, yoff or 0, 0)
	end
	t.Parent = raiz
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
	local t = puntoTemporal(zona, l.ancla, ctx, 1.5)
	if not t then return end
	local p = Instance.new("PointLight")
	p.Color = hex(l.color); p.Brightness = l.brillo; p.Range = l.rango; p.Shadows = false
	p.Parent = t
	TweenService:Create(p, TweenInfo.new(l.dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Brightness = 0 }):Play()
	Debris:AddItem(t, l.dur + 0.1)
end

-- ctx: { pos?, campana?, color?, mio?, sonar? } · ctx.color tiñe los emisores marcados con tinte = true
function VFX.disparar(zona: Model, evento: string, ctx: any?)
	local ev = VFX.Eventos[evento]
	if not ev then warn("VFXCampanas: evento desconocido", evento) return end
	ctx = ctx or {}
	for _, par in ev.emisores or {} do
		local d = VFX.Emisores[par[1]]
		local t = puntoTemporal(zona, par[2], ctx, d.yoff)
		if t then
			local e = VFX.crearEmisor(par[1], t)
			if d.tinte and ctx.color then e.Color = ColorSequence.new(ctx.color, Color3.new(1, 1, 1):Lerp(ctx.color, 0.5)) end
			e:Emit(d.emitir or 1)
			Debris:AddItem(t, (d.vida[2] or 1) + 0.2)
		end
	end
	if ev.luz then flashLuz(zona, ev.luz, ctx) end
	if ev.sacudidaMia and ctx.mio then VFX.sacudir(workspace.CurrentCamera, ev.sacudidaMia[1], ev.sacudidaMia[2]) end
	if ctx.sonar and ev.sonido then ctx.sonar(ev.sonido) end
end

-------------------------------------------------------------------------------- cámara
local recorridoActivo = 0
function VFX.camara(zona: Model, nombre: string?, dur: number?): Camera
	local camara = workspace.CurrentCamera
	recorridoActivo += 1
	if not nombre then
		camara.CameraType = Enum.CameraType.Custom
		camara.FieldOfView = 70
		return camara
	end
	local a = ancla(zona, nombre)
	if not a then return camara end
	camara.CameraType = Enum.CameraType.Scriptable
	local fov = (a:GetAttribute("FOV") :: number?) or camara.FieldOfView
	if (dur or 0) <= 0 then
		camara.CFrame = a.WorldCFrame; camara.FieldOfView = fov
	else
		TweenService:Create(camara, TweenInfo.new(dur :: number, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CFrame = a.WorldCFrame, FieldOfView = fov }):Play()
	end
	return camara
end

-- Recorrido por anclas; las duraciones se escalan para que dure 'total' segundos (si se da). Lo cancela otra llamada a camara/recorrido.
function VFX.recorrido(zona: Model, nombre: string, total: number?, alTerminar: (() -> ())?)
	local pasos = VFX.Camaras[nombre]
	assert(pasos, "VFXCampanas: recorrido desconocido " .. nombre)
	local suma = 0
	for _, p in pasos do suma += p.dur + (p.pausa or 0) end
	local k = if total and suma > 0 then total / suma else 1
	local camara = workspace.CurrentCamera
	camara.CameraType = Enum.CameraType.Scriptable
	recorridoActivo += 1
	local mio = recorridoActivo
	task.spawn(function()
		for _, p in pasos do
			if recorridoActivo ~= mio then return end
			local a = ancla(zona, p.ancla)
			if a then
				local fov = (a:GetAttribute("FOV") :: number?) or camara.FieldOfView
				if p.dur <= 0 then
					camara.CFrame = a.WorldCFrame; camara.FieldOfView = fov
				else
					local info = TweenInfo.new(p.dur * k, (Enum.EasingStyle :: any)[p.estilo or "Sine"], (Enum.EasingDirection :: any)[p.dir or "InOut"])
					local tw = TweenService:Create(camara, info, { CFrame = a.WorldCFrame, FieldOfView = fov })
					tw:Play(); tw.Completed:Wait()
				end
				if p.pausa then task.wait(p.pausa * k) end
			end
		end
		if alTerminar and recorridoActivo == mio then alTerminar() end
	end)
end


-------------------------------------------------------------------------------- autómatas de latón
local automatas: { [Model]: { [number]: Model } } = setmetatable({}, { __mode = "k" }) :: any
local function crearAutomata(zona: Model, i: number): Model?
	local a = ancla(zona, "PuntoCampana_" .. i)
	if not a then return nil end
	local m = Instance.new("Model")
	m.Name = "Automata_" .. i
	local cf0 = a.WorldCFrame
	local function p(nombre: string, size: Vector3, off: Vector3, color: string, forma: Enum.PartType?, mat: Enum.Material?, rot: CFrame?)
		local q = Instance.new("Part")
		q.Name = nombre; q.Size = size; q.Anchored = true; q.CanCollide = false; q.CanQuery = false; q.CanTouch = false
		q.Color = hex(color); q.Material = mat or Enum.Material.Metal
		if forma then q.Shape = forma end
		q.CFrame = cf0 * CFrame.new(off) * (rot or CFrame.identity)
		q.Parent = m
		return q
	end
	local rotCil = CFrame.Angles(0, 0, math.rad(90))
	p("PiernaL", Vector3.new(0.42, 0.95, 0.42), Vector3.new(-0.26, 0.48, 0), "3A3532")
	p("PiernaR", Vector3.new(0.42, 0.95, 0.42), Vector3.new(0.26, 0.48, 0), "3A3532")
	p("Torso", Vector3.new(1.05, 1.0, 1.0), Vector3.new(0, 1.5, 0), "B48F55", Enum.PartType.Cylinder, nil, rotCil)
	p("Faja", Vector3.new(0.12, 1.06, 1.06), Vector3.new(0, 1.3, 0), "CDAE72", Enum.PartType.Cylinder, nil, rotCil)
	p("BrazoL", Vector3.new(0.36, 0.95, 0.36), Vector3.new(-0.72, 1.55, 0), "CDAE72")
	local br = p("BrazoR", Vector3.new(0.36, 0.95, 0.36), Vector3.new(0.72, 1.55, 0), "CDAE72")
	p("Cuello", Vector3.new(0.3, 0.2, 0.3), Vector3.new(0, 2.1, 0), "3A3532", Enum.PartType.Cylinder, nil, rotCil)
	local cab = p("Cabeza", Vector3.new(0.72, 0.72, 0.72), Vector3.new(0, 2.55, 0), "E8D9B0", Enum.PartType.Ball, Enum.Material.Glass)
	cab.Transparency = 0.15
	p("OjoL", Vector3.new(0.12, 0.12, 0.06), Vector3.new(-0.15, 2.6, -0.35), "3A3532")
	p("OjoR", Vector3.new(0.12, 0.12, 0.06), Vector3.new(0.15, 2.6, -0.35), "3A3532")
	local llave = p("Llave", Vector3.new(0.08, 0.36, 0.5), Vector3.new(0, 1.6, 0.6), "CDAE72")
	m.PrimaryPart = cab
	m:SetAttribute("BrazoBase", br.CFrame)
	m:SetAttribute("LlaveBase", llave.CFrame)
	m.Parent = zona
	return m
end
function VFX.automatas(zona: Model, libres: { boolean })
	automatas[zona] = automatas[zona] or {}
	local t = automatas[zona]
	for i = 1, L.N_CAMPANAS do
		if libres[i] and not t[i] then
			t[i] = crearAutomata(zona, i) :: Model
		elseif not libres[i] and t[i] then
			t[i]:Destroy(); t[i] = nil
		end
	end
end
-- el autómata golpea (el brazo sube y baja; la llave da un cuarto de vuelta)
local function golpeAutomata(zona: Model, i: number)
	local m = automatas[zona] and automatas[zona][i]
	if not m then return end
	local br = m:FindFirstChild("BrazoR") :: BasePart?
	local base0 = m:GetAttribute("BrazoBase") :: CFrame?
	if br and base0 then
		br.CFrame = base0 * CFrame.new(0, 0.45, 0) * CFrame.Angles(math.rad(-70), 0, 0) * CFrame.new(0, -0.45, 0)
		TweenService:Create(br, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { CFrame = base0 }):Play()
	end
	local ll = m:FindFirstChild("Llave") :: BasePart?
	local lb = m:GetAttribute("LlaveBase") :: CFrame?
	if ll and lb then
		local giro = ((m:GetAttribute("Giro") :: number?) or 0) + 90
		m:SetAttribute("Giro", giro)
		ll.CFrame = lb * CFrame.Angles(0, 0, math.rad(giro))
	end
end

-------------------------------------------------------------------------------- círculos
function VFX.circulos(zona: Model, campanas: { number }, yo: number?, enPartida: boolean?)
	local libres = {}
	for i = 1, L.N_CAMPANAS do
		local uid = campanas[i] or 0
		CZ.circulo(zona, i, if uid == 0 then (if enPartida then "automata" else "libre") elseif uid == yo then "yo" else "humano")
		libres[i] = enPartida == true and uid == 0
	end
	VFX.automatas(zona, libres)
end

-------------------------------------------------------------------------------- raíles de luz
-- g = golpe actual (fraccional). Una nota de la campana i a d tiempos de llegar enciende la luz j = 1 + d/LEAD*(LUCES-1).
-- Las notas largas encienden también las luces de su cola. 'resueltas' = {[i_nota] = true}: ya tañidas -> no se pintan.
local encendidas: { [Model]: { [string]: boolean } } = setmetatable({}, { __mode = "k" }) :: any
function VFX.rieles(zona: Model, P: any, g: number, resueltas: { [number]: boolean }?)
	local n = CZ.LUCES_RIEL
	local nuevo: { [string]: number } = {}
	for i = 1, L.N_CAMPANAS do
		for _, nota in P.porCampana[i] do
			local d = nota.g - g
			if d > VFX.LEAD then break end
			local fin = nota.g + nota.dur - g
			if fin >= -0.1 and not (resueltas and resueltas[nota.i] and not nota.sostenida) then
				local j0 = 1 + math.max(d, 0) / VFX.LEAD * (n - 1)
				local j1 = if nota.sostenida then 1 + math.clamp(fin, 0, VFX.LEAD) / VFX.LEAD * (n - 1) else j0
				for j = math.max(1, math.floor(j0 + 0.5)), math.min(n, math.floor(j1 + 0.5)) do
					local k = i .. "_" .. j
					nuevo[k] = math.max(nuevo[k] or 0, if d <= 0.25 then 1 else 0)
				end
			end
		end
	end
	local prev = encendidas[zona] or {}
	for k in prev do
		if not nuevo[k] then local i, j = k:match("(%d)_(%d)"); CZ.riel(zona, tonumber(i) :: number, tonumber(j) :: number, false) end
	end
	local ahora = {}
	for k, b in nuevo do
		local i, j = k:match("(%d)_(%d)")
		CZ.riel(zona, tonumber(i) :: number, tonumber(j) :: number, true, b)
		ahora[k] = true
	end
	encendidas[zona] = ahora
end

-------------------------------------------------------------------------------- tañidos
function VFX.tanido(zona: Model, i: number, tipo: string, ctx: any?)
	ctx = table.clone(ctx or {})
	ctx.campana = i
	ctx.color = ctx.color or colorCampana(i)
	if ctx.automata then golpeAutomata(zona, i) end
	if tipo == "fallo" then
		CZ.balancear(zona, i, 0.25)
		VFX.disparar(zona, "fallo", ctx)
		if ctx.sonar then ctx.sonar(("campana_%d_fallo"):format(i)) end
		return
	end
	CZ.balancear(zona, i, if tipo == "perfecto" then 1 elseif tipo == "bien" then 0.75 else 0.5)
	if ctx.sonar then ctx.sonar("campana_" .. i) end
	local s = ctx.sonar
	if ctx.automata then ctx.sonar = nil end       -- los autómatas no hacen sonar el «¡perfecto!»
	VFX.disparar(zona, tipo, ctx)
	ctx.sonar = s
end

-- aro que late mientras se mantiene una nota larga (se repite cada 0,25 s hasta sostener(false))
local sosteniendo: { [string]: boolean } = {}
function VFX.sostener(zona: Model, i: number, activo: boolean, ctx: any?)
	-- (Mixing Line) GetDebugId solo lo pueden usar los plugins: en el juego daba
	-- error y cortaba el final de la canción (no salían los resultados)
	local k = zona.Name .. "_" .. i
	if not activo then
		sosteniendo[k] = nil
		return
	end
	if sosteniendo[k] then return end
	sosteniendo[k] = true
	task.spawn(function()
		while sosteniendo[k] and zona.Parent do
			VFX.disparar(zona, "justo", { campana = i, color = colorCampana(i) })
			task.wait(0.25)
		end
	end)
end

function VFX.frase(zona: Model, estado: string, ctx: any?)
	if estado == "perfecta" then
		CZ.campanaMayor(zona, 1)
		VFX.disparar(zona, "frase_perfecta", ctx)
	else
		VFX.disparar(zona, "frase_rota", ctx)
	end
end

function VFX.horno(zona: Model, k: number)
	CZ.horno(zona, k)
	if k >= 0.95 then VFX.disparar(zona, "horno", {}) end
end

function VFX.final(zona: Model, rango: string, ctx: any?)
	VFX.disparar(zona, if rango == "Repique" then "repique" elseif rango == "Aplausos" then "aplausos" else "silencio", ctx)
	if rango == "Repique" then
		CZ.campanaMayor(zona, 1)
		for i = 1, L.N_CAMPANAS do task.delay(i * 0.11, function() CZ.balancear(zona, i, 1) end) end
	end
end

function VFX.limpiar(zona: Model)
	VFX.automatas(zona, {})
	CZ.apagarRieles(zona)
	encendidas[zona] = nil
	for i = 1, L.N_CAMPANAS do VFX.sostener(zona, i, false); CZ.circulo(zona, i, "libre") end
	CZ.horno(zona, 0.4)
end

return VFX
