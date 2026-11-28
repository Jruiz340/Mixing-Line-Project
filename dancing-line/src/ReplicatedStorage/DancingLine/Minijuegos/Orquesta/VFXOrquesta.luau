--[[
	VFXOrquesta (ModuleScript, CLIENTE) · La Orquesta del Granero · Mixing Line
	Músicos (animales del lobby sentados en sus gradas), avisos de sección (farol + salto del animal + anillo de color),
	entradas (notas musicales que brotan de la sección), estela de la batuta, armonía, ovaciómetro, partículas por EVENTO y cámaras.
	Lo usa OrquestaJuego (misma carpeta que OrquestaLogica y ConstruirZonaOrquesta).

	local VFX = require(ReplicatedStorage.Minijuegos.Orquesta.VFXOrquesta)
	VFX.sentarMusicos(zona, {Izq = "rana", Arr = "gallina", Der = "vaca", Aba = "pato"})   -- 16 animales (4 por sección)
	VFX.aviso(zona, "Izq", beat)                       -- UN tiempo antes de la entrada: farol + los animales se preparan
	VFX.entrada(zona, "Izq", "perfecto", ctx)          -- tipo: perfecto | bien | justo | desafinado | fallo
	VFX.batuta(zona, "Izq")                            -- estela del gesto del director hacia la sección
	VFX.armonia(zona, nivel, ctx) · VFX.ovacion(zona, frac, recien, ctx) · VFX.final(zona, rango, ctx)
	VFX.disparar(zona, "ovacion_llena", { sonar = fn }) · VFX.recorrido(zona, "intro", dur) · VFX.camara(zona, "Camara_Juego", 0.8)
	VFX.limpiar(zona)

	- Animales: si existe ConstruirAnimal (ReplicatedStorage.Animales) se construyen con su clip "idle"; si no, un bloque de color.
	  Cada sección lleva su color + la FORMA de su chevrón (◄ ▲ ► ▼) + su sonido de aviso: nunca sólo el color.
	- Texturas: sube vfx/png/*.png y pega los rbxassetid en VFX.Texturas (mismo nombre de archivo).
	- Sonidos: claves de SonidosOrquestaConfig.JUEGO (ctx.sonar(clave)).
]]
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local base = script.Parent
local CZ = require(base:WaitForChild("ConstruirZonaOrquesta"))
local L = require(base:WaitForChild("OrquestaLogica"))

local VFX = {}
VFX.Texturas = {
	nota_corchea = "", nota_doble = "", nota_negra = "", clave_sol = "", chevron = "", anillo_aviso = "", estela_batuta = "",
	chispa = "", brillo = "", onda = "", estrella = "", confeti = "", haz = "", humo = "", mano_palmada = "", paja = "", nota_agria = "",
}
-- (Mixing Line, 28/11/2026) los ids subidos (tools/minijuegos/ids_orquesta.luau)
do
	local m = base:FindFirstChild("IdsOrquesta")
	local ok, I = pcall(function() return m and require(m :: ModuleScript) end)
	if ok and I and I.vfx then
		for k, v in I.vfx do VFX.Texturas[k] = v end
	end
end
local function hex(h: string): Color3 return Color3.fromHex(h) end
VFX.Colores = { oro = hex("FFE2A0"), laton = hex("DEB260"), crema = hex("EFE3C8"), agrio = hex("8C7AA0") }
local function colorSec(sec: string): Color3 return hex(CZ.SECCIONES[sec].claro) end

-------------------------------------------------------------------------------- emisores (studs / segundos) · tinte = toma ctx.color
VFX.Emisores = {
	anillo_aviso = { textura = "anillo_aviso", color = { "FFFFFF", "FFFFFF" }, tam = { 4.0, 1.2 }, transp = { 0.6, 0 }, vida = { 0.5, 0.5 },
		vel = { 0, 0 }, emitir = 1, luz = 1, orientacion = "FacingCamera", dir = "Top", tinte = true, yoff = 0.5 },
	chevron_aviso = { textura = "chevron", color = { "FFFFFF", "FFFFFF" }, tam = { 1.6, 2.0 }, transp = { 0, 1 }, vida = { 0.6, 0.6 },
		vel = { 1.5, 1.5 }, emitir = 1, luz = 1, dir = "Top", tinte = true, yoff = 1.2 },
	notas_perfecto = { textura = "nota_corchea", color = { "FFE2A0", "FFF0C8" }, tam = { 0.9, 0.5 }, transp = { 0, 1 }, vida = { 1.0, 1.4 },
		vel = { 5, 9 }, spread = { 35, 35 }, emitir = 9, luz = 1, acel = { 0, -3, 0 }, rotvel = { -90, 90 }, dir = "Top" },
	notas_bien = { textura = "nota_negra", color = { "FFFFFF", "FFFFFF" }, tam = { 0.8, 0.4 }, transp = { 0, 1 }, vida = { 0.9, 1.2 },
		vel = { 4, 7 }, spread = { 30, 30 }, emitir = 5, luz = 0.7, acel = { 0, -3, 0 }, rotvel = { -60, 60 }, dir = "Top", tinte = true },
	notas_justo = { textura = "nota_negra", color = { "D8CCB8", "D8CCB8" }, tam = { 0.6, 0.3 }, transp = { 0.2, 1 }, vida = { 0.7, 0.9 },
		vel = { 3, 5 }, spread = { 25, 25 }, emitir = 3, luz = 0.4, acel = { 0, -4, 0 }, dir = "Top" },
	nota_agria = { textura = "nota_agria", color = { "8C7AA0", "5E5070" }, tam = { 0.9, 0.7 }, transp = { 0, 1 }, vida = { 0.8, 1.0 },
		vel = { 1.5, 3 }, spread = { 20, 20 }, emitir = 3, luz = 0, acel = { 0, -6, 0 }, rotvel = { -200, 200 }, dir = "Top" },
	humo_fallo = { textura = "humo", color = { "B8A48E", "6E6252" }, tam = { 1.0, 3.0 }, transp = { 0.45, 1 }, vida = { 0.8, 1.0 },
		vel = { 1, 2 }, spread = { 60, 60 }, emitir = 4, luz = 0, rot = { 0, 360 }, rotvel = { -40, 40 }, dir = "Top" },
	destello_seccion = { textura = "brillo", color = { "FFFFFF", "FFFFFF" }, tam = { 2, 8 }, transp = { 0.2, 1 }, vida = { 0.35, 0.35 },
		vel = { 0, 0 }, emitir = 1, luz = 1, dir = "Top", tinte = true },
	estela_batuta = { textura = "estela_batuta", color = { "FFF0C8", "DEB260" }, tam = { 0.5, 0 }, transp = { 0, 1 }, vida = { 0.25, 0.4 },
		vel = { 14, 18 }, spread = { 6, 6 }, emitir = 14, luz = 1, arrastre = 4, dir = "Front", tinte = true },
	chispas_batuta = { textura = "chispa", color = { "FFF0C8", "DEB260" }, tam = { 0.4, 0 }, transp = { 0, 0.3 }, vida = { 0.25, 0.4 },
		vel = { 8, 14 }, spread = { 20, 20 }, emitir = 8, luz = 1, arrastre = 5, dir = "Front" },
	onda_armonia = { textura = "onda", color = { "FFE2A0", "DEB260" }, tam = { 3, 40 }, transp = { 0.3, 1 }, vida = { 0.9, 0.9 },
		vel = { 0, 0 }, emitir = 1, luz = 0.8, orientacion = "VelocityPerpendicular", dir = "Top" },
	clave_sol = { textura = "clave_sol", color = { "FFE2A0", "DEB260" }, tam = { 2.5, 4.5 }, transp = { 0, 1 }, vida = { 1.0, 1.0 },
		vel = { 2, 2 }, emitir = 1, luz = 1, dir = "Top" },
	manos_palmada = { textura = "mano_palmada", color = { "FFF0C8", "FFE2A0" }, tam = { 1.0, 0.4 }, transp = { 0, 1 }, vida = { 0.6, 0.9 },
		vel = { 3, 6 }, spread = { 40, 40 }, emitir = 2, luz = 0.6, acel = { 0, 2, 0 }, dir = "Top", forma = { 30, 1, 10 } },
	destello_ovacion = { textura = "brillo", color = { "FFE2A0", "FF9A40" }, tam = { 3, 12 }, transp = { 0.1, 1 }, vida = { 0.6, 0.6 },
		vel = { 0, 0 }, emitir = 1, luz = 1, dir = "Top" },
	paja = { textura = "paja", color = { "E6C470", "B08A3C" }, tam = { 0.5, 0.4 }, transp = { 0, 0.2 }, vida = { 2.5, 3.5 },
		vel = { 2, 5 }, spread = { 70, 70 }, emitir = 30, luz = 0, arrastre = 1.2, acel = { 0, -3, 0 }, rot = { 0, 360 }, rotvel = { -200, 200 }, dir = "Top", forma = { 20, 1, 6 } },
	confeti = { textura = "confeti", flipbook = "Grid4x4", color = { "FFFFFF", "FFFFFF" }, tam = { 0.5, 0.45 }, transp = { 0, 0.1 }, vida = { 2.6, 3.6 },
		vel = { 22, 32 }, spread = { 22, 22 }, emitir = 70, luz = 0, arrastre = 1.4, acel = { 0, -14, 0 }, rot = { 0, 360 }, rotvel = { -300, 300 }, dir = "Front" },
	estrellas_bravo = { textura = "estrella", color = { "FFE2A0", "DEB260" }, tam = { 0.8, 0.2 }, transp = { 0, 0.6 }, vida = { 1.2, 1.8 },
		vel = { 6, 10 }, spread = { 50, 50 }, emitir = 18, luz = 0.8, acel = { 0, -6, 0 }, rotvel = { -120, 120 }, dir = "Top", yoff = 2 },
	haz_atril = { textura = "haz", color = { "FFE6B8", "FFE6B8" }, tam = { 2.2, 2.2 }, transp = { 0.3, 1 }, vida = { 1.0, 1.0 },
		vel = { 3, 3 }, emitir = 5, luz = 1, dir = "Top", forma = { 3, 0.2, 3 } },
}

-------------------------------------------------------------------------------- eventos
-- emisores = { {plantilla, ancla} } · ancla "@pos" = ctx.pos o la sección ctx.sec
VFX.Eventos = {
	aviso = { emisores = { { "anillo_aviso", "@pos" }, { "chevron_aviso", "@pos" } } },
	perfecto = { emisores = { { "notas_perfecto", "@pos" }, { "destello_seccion", "@pos" } },
		luz = { ancla = "@pos", color = "FFE2A0", brillo = 3, rango = 14, dur = 0.25 }, sonido = "entrada_perfecta" },
	bien = { emisores = { { "notas_bien", "@pos" }, { "destello_seccion", "@pos" } }, sonido = "entrada_bien" },
	justo = { emisores = { { "notas_justo", "@pos" } } },
	desafinado = { emisores = { { "nota_agria", "@pos" }, { "humo_fallo", "@pos" } }, sonido = "entrada_fallo", sacudidaMia = { 0.12, 0.25 } },
	fallo = { emisores = { { "humo_fallo", "@pos" } }, sonido = "entrada_fallo" },
	batuta = { emisores = { { "estela_batuta", "@pos" }, { "chispas_batuta", "@pos" } }, sonido = "batuta_swish" },
	armonia = { emisores = { { "onda_armonia", "VFX_Escenario" }, { "clave_sol", "VFX_Escenario" } },
		luz = { ancla = "VFX_Escenario", color = "FFD8A0", brillo = 3, rango = 30, dur = 0.5 } },
	armonia_rota = { emisores = {}, sonido = "armonia_rota" },
	palmada = { emisores = { { "manos_palmada", "VFX_Publico" } } },
	ovacion_llena = { emisores = { { "destello_ovacion", "VFX_Ovacion" }, { "confeti", "VFX_Confeti_L" }, { "confeti", "VFX_Confeti_R" } },
		luz = { ancla = "VFX_Ovacion", color = "FFE2A0", brillo = 4, rango = 24, dur = 1.0 }, sonido = "ovacion_llena" },
	inicio = { emisores = { { "haz_atril", "VFX_Batuta" } }, sonido = "pieza_empieza" },
	bravo = { emisores = { { "confeti", "VFX_Confeti_L" }, { "confeti", "VFX_Confeti_R" }, { "estrellas_bravo", "VFX_Escenario" }, { "paja", "VFX_Publico" } },
		luz = { ancla = "VFX_Escenario", color = "FFE2A0", brillo = 4, rango = 30, dur = 1.2 }, sonido = "rango_bravo" },
	aplausos = { emisores = { { "estrellas_bravo", "VFX_Escenario" }, { "manos_palmada", "VFX_Publico" } }, sonido = "rango_aplausos" },
	silencio = { emisores = { { "humo_fallo", "VFX_Escenario" } }, sonido = "rango_silencio" },
}

-------------------------------------------------------------------------------- cámaras (anclas de la zona; FOV en el atributo "FOV")
VFX.Camaras = {
	intro = {
		{ ancla = "Camara_Intro_1", dur = 0 },
		{ ancla = "Camara_Intro_2", dur = 1.6, estilo = "Sine", dir = "InOut", pausa = 0.3 },   -- travelling por las gradas
		{ ancla = "Camara_Intro_3", dur = 1.2, estilo = "Quad", dir = "InOut", pausa = 0.6 },   -- Maese Fuelle da el la
		{ ancla = "Camara_Juego", dur = 1.0, estilo = "Quart", dir = "Out" },
	},
	intro_movil = {
		{ ancla = "Camara_Intro_1", dur = 0 },
		{ ancla = "Camara_Intro_3", dur = 1.8, estilo = "Sine", dir = "InOut", pausa = 0.6 },
		{ ancla = "Camara_Juego_Movil", dur = 1.2, estilo = "Quart", dir = "Out" },
	},
	publico = { { ancla = "Camara_Publico", dur = 1.0, estilo = "Sine", dir = "InOut" } },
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
	assert(d, "VFXOrquesta: emisor desconocido " .. nombre)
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

-- posición del evento: ctx.pos > ancla VFX_Seccion_<ctx.sec>
local function posEvento(zona: Model, ctx: any): Vector3?
	if ctx.pos then return ctx.pos end
	if ctx.sec then local a = ancla(zona, "VFX_Seccion_" .. ctx.sec); if a then return a.WorldPosition end end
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

-- ctx: { pos?, sec?, color?, mio?, sonar? } · ctx.color tiñe los emisores marcados con tinte = true
function VFX.disparar(zona: Model, evento: string, ctx: any?)
	local ev = VFX.Eventos[evento]
	if not ev then warn("VFXOrquesta: evento desconocido", evento) return end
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
	assert(pasos, "VFXOrquesta: recorrido desconocido " .. nombre)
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


-------------------------------------------------------------------------------- músicos
-- ConstruirAnimal / AnimalAnimator: se buscan junto a este módulo o en ReplicatedStorage.Animales (o se inyectan con VFX.usar)
local function buscar(nombre: string): any
	local m = base:FindFirstChild(nombre)
	-- (Mixing Line) los animales viven en ReplicatedStorage.DancingLine.Animales
	local dl = ReplicatedStorage:FindFirstChild("DancingLine")
	local carpetaA = dl and dl:FindFirstChild("Animales") or ReplicatedStorage:FindFirstChild("Animales")
	if not m and carpetaA then m = carpetaA:FindFirstChild(nombre) end
	if m and m:IsA("ModuleScript") then return require(m) end
	return nil
end
local ConstruirAnimal: any = buscar("ConstruirAnimal")
local Gestor: any = nil
do
	local AA = buscar("AnimalAnimator")
	if AA then Gestor = AA.gestor() end
end
function VFX.usar(construirAnimal: any, gestor: any) ConstruirAnimal = construirAnimal; Gestor = gestor end
local musicos: { [Model]: { [string]: { any } } } = {}

function VFX.sentarMusicos(zona: Model, eleccion: { [string]: string })
	VFX.limpiar(zona)
	local f = Instance.new("Folder"); f.Name = "Musicos"; f.Parent = zona
	local asientos = CZ.asientos(zona)
	local tabla = {}
	for sec, lista in asientos do
		tabla[sec] = {}
		for k, cf in lista do
			local esp = eleccion[sec] or L.POR_DEFECTO[sec]
			local modelo: Model
			local anim: any = nil
			local ok = false
			if ConstruirAnimal then
				ok = pcall(function() modelo = ConstruirAnimal.construir(esp, cf, f) end)
			end
			if not ok or not modelo then
				modelo = Instance.new("Model"); modelo.Name = esp
				local p = Instance.new("Part"); p.Size = Vector3.new(1.4, 1.4, 1.4); p.Color = colorSec(sec); p.Anchored = true
				p.CanCollide = false; p.CFrame = cf * CFrame.new(0, 0.7, 0); p.Parent = modelo
				modelo.PrimaryPart = p; modelo.Parent = f
			elseif Gestor then
				anim = Gestor:agregar(modelo)
				pcall(function() anim:base_("idle", 0.2) end)
			end
			modelo:SetAttribute("Seccion", sec); modelo:SetAttribute("Especie", esp)
			table.insert(tabla[sec], { modelo = modelo, anim = anim, cf = modelo:GetPivot() })
		end
	end
	musicos[zona] = tabla
end

-- salto corto (o clip si el animal tiene uno): s = altura; los 4 de la sección con un pequeño desfase
local function saltar(m: any, alto: number, dur: number, retraso: number)
	task.delay(retraso, function()
		if not m.modelo.Parent then return end
		if m.anim then   -- animado por AnimalAnimator: el clip manda (PivotTo se pisaría cada frame)
			if alto >= 0.5 and m.anim:tiene("feliz") then m.anim:accion("feliz", { fundido = 0.05 }) end
			return
		end
		local v = Instance.new("CFrameValue"); v.Value = m.cf
		local con = v.Changed:Connect(function(c) if m.modelo.Parent then m.modelo:PivotTo(c) end end)
		local up = TweenService:Create(v, TweenInfo.new(dur / 2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Value = m.cf + Vector3.new(0, alto, 0) })
		up:Play(); up.Completed:Wait()
		local dn = TweenService:Create(v, TweenInfo.new(dur / 2, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), { Value = m.cf })
		dn:Play(); dn.Completed:Wait()
		con:Disconnect(); v:Destroy()
	end)
end

-- aviso UN tiempo antes: farol encendido durante ese tiempo, anillo + chevrón del color, los animales se preparan (salto pequeño)
function VFX.aviso(zona: Model, sec: string, beat: number, ctx: any?)
	CZ.farol(zona, sec, true)
	CZ.rosa(zona, sec, true)
	local c = ctx or {}
	c.sec = sec; c.color = colorSec(sec)
	VFX.disparar(zona, "aviso", c)
	if c.sonar then
		local esp = (musicos[zona] and musicos[zona][sec] and musicos[zona][sec][1] and musicos[zona][sec][1].modelo:GetAttribute("Especie")) or L.POR_DEFECTO[sec]
		c.sonar("aviso_" .. L.familia(esp :: string))
	end
	for k, m in (musicos[zona] and musicos[zona][sec]) or {} do saltar(m, 0.35, beat * 0.5, (k - 1) * 0.03) end
	task.delay(beat * 1.15, function() CZ.farol(zona, sec, false); CZ.rosa(zona, sec, false) end)
end

-- entrada juzgada: notas que brotan de la sección (o nota agria), salto grande si perfecto
function VFX.entrada(zona: Model, sec: string, tipo: string, ctx: any?)
	local c = ctx or {}
	c.sec = sec; c.color = colorSec(sec)
	VFX.disparar(zona, tipo, c)
	local alto = if tipo == "perfecto" then 0.9 elseif tipo == "bien" then 0.6 elseif tipo == "justo" then 0.35 else 0
	if alto > 0 then
		for k, m in (musicos[zona] and musicos[zona][sec]) or {} do saltar(m, alto, 0.32, (k - 1) * 0.02) end
	end
end

-- estela del gesto: desde la punta de la batuta hacia la sección
function VFX.batuta(zona: Model, sec: string, ctx: any?)
	local raiz = zona:FindFirstChild("Anclas") :: BasePart?
	local a = raiz and raiz:FindFirstChild("VFX_Batuta") :: Attachment?
	local s = raiz and raiz:FindFirstChild("VFX_Seccion_" .. sec) :: Attachment?
	if not (raiz and a and s) then return end
	local t = Instance.new("Attachment")
	t.CFrame = raiz.CFrame:ToObjectSpace(CFrame.lookAt(a.WorldPosition, s.WorldPosition))
	t.Parent = raiz
	for _, nombre in { "estela_batuta", "chispas_batuta" } do
		local e = VFX.crearEmisor(nombre, t)
		if VFX.Emisores[nombre].tinte then e.Color = ColorSequence.new(colorSec(sec), VFX.Colores.oro) end
		e:Emit(VFX.Emisores[nombre].emitir)
	end
	Debris:AddItem(t, 0.6)
	if ctx and ctx.sonar then ctx.sonar("batuta_swish") end
end

function VFX.armonia(zona: Model, nivel: number, ctx: any?)
	if nivel <= 0 then VFX.disparar(zona, "armonia_rota", ctx); return end
	VFX.disparar(zona, "armonia", ctx)
	if ctx and ctx.sonar then ctx.sonar("armonia_" .. math.clamp(nivel, 1, 4)) end
end

function VFX.ovacion(zona: Model, frac: number, recien: boolean?, ctx: any?)
	CZ.ovacion(zona, frac)
	if recien then VFX.disparar(zona, "ovacion_llena", ctx) end
end

function VFX.palmada(zona: Model, ctx: any?)
	VFX.disparar(zona, "palmada", ctx)
	if ctx and ctx.sonar then ctx.sonar("palmada") end
end

function VFX.final(zona: Model, rango: string, ctx: any?)
	VFX.disparar(zona, if rango == "Bravo" then "bravo" elseif rango == "Aplausos" then "aplausos" else "silencio", ctx)
	local alto = if rango == "Bravo" then 1.2 elseif rango == "Aplausos" then 0.6 else 0
	if alto > 0 then
		for _, lista in musicos[zona] or {} do for k, m in lista do saltar(m, alto, 0.4, k * 0.08) end end
	end
end

function VFX.limpiar(zona: Model)
	local f = zona:FindFirstChild("Musicos")
	if f then f:Destroy() end
	for _, lista in musicos[zona] or {} do for _, m in lista do if m.anim and Gestor then Gestor:quitar(m.anim) end end end
	musicos[zona] = nil
	for sec in CZ.SECCIONES do CZ.farol(zona, sec, false); CZ.rosa(zona, sec, false) end
end

return VFX
