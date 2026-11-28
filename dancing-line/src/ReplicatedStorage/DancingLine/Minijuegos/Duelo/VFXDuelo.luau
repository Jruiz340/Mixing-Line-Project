--[[
	VFXDuelo (ModuleScript, CLIENTE) · Duelo de Líneas · Mixing Line
	Las LÍNEAS (tramos de Part + cabeza con emblema + estela), las notas doradas de la pista, partículas por EVENTO
	y cámaras por anclas. Lo usa DueloJuego (misma carpeta que DueloLogica y ConstruirZonaDuelo).

	local VFX = require(ReplicatedStorage.Minijuegos.Duelo.VFXDuelo)
	VFX.prepararNotas(zona)                                   -- carpeta de notas y de líneas
	local linea = VFX.crearLinea(zona, slot, VFX.estilo(slot, skin), esMia)
	VFX.sincronizar(linea, celdas, dorados, dir)              -- en cada tiempo (celdas = índices j*24+i ; dorados[n] = tramo n dorado)
	VFX.interpolar(linea, frac)                               -- cada frame: la cabeza se desliza dentro del tiempo (0..1)
	VFX.notas(zona, notas)                                    -- notas = { [idx] = true }
	VFX.disparar(zona, "giro_dorado", { linea = linea, sonar = fn })   -- también { celda = idx } o { pos = Vector3 }
	VFX.recorrido(zona, "intro", duracion) · VFX.camara(zona, "Camara_Juego", 0.8) · VFX.camara(zona, nil, 0.6) (devuelve la cámara)
	VFX.destruirLinea(linea)

	- Las líneas son Parts finas ancladas sin colisión (un tramo por casilla, máx. ~24*24 por ronda; se reutilizan en un pool).
	- Skin del jugador (ctx.skinDe -> tabla opcional { color = "RRGGBB", material = "Neon"|..., textura = "rbxassetid://..." }).
	- Accesibilidad: cada hueco lleva color + FORMA del emblema de la cabeza (rombo, círculo, triángulo, cuadrado).
	- Texturas: sube vfx/png/*.png y pega los rbxassetid en VFX.Texturas (mismo nombre de archivo).
	- Sonidos: claves de SonidosDueloConfig.JUEGO (ctx.sonar(clave)).
]]
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local base = script.Parent
local CZ = require(base:WaitForChild("ConstruirZonaDuelo"))
local L = require(base:WaitForChild("DueloLogica"))

local VFX = {}

VFX.Texturas = {
	tramo = "", tramo_dorado = "", estela_linea = "", cabeza_rombo = "", cabeza_circulo = "", cabeza_triangulo = "", cabeza_cuadrado = "",
	nota_dorada = "", anillo_giro = "", chispa = "", brillo = "", humo = "", astilla = "", onda = "", estrella = "", confeti = "", haz = "",
}
-- (Mixing Line, 28/11/2026) los ids subidos (tools/minijuegos/ids_duelo.luau)
do
	local m = base:FindFirstChild("IdsDuelo")
	local ok, I = pcall(function() return m and require(m :: ModuleScript) end)
	if ok and I and I.vfx then
		for k, v in I.vfx do VFX.Texturas[k] = v end
	end
end

local function hex(h: string): Color3 return Color3.fromHex(h) end
VFX.Colores = { oro = hex("FFE2A0"), laton = hex("DEB260"), crema = hex("EFE3C8"), rojo = hex("E0503A"), humo = hex("6E6252") }

-------------------------------------------------------------------------------- las líneas
VFX.Linea = {
	ancho = 0.9,           -- studs (la casilla mide 2,5)
	alto = 0.5,
	sobre = 0.08,          -- altura sobre la pista
	cabeza = 1.25,         -- tamaño de la cabeza
	brillo = 0.15,         -- LightEmission de los tramos normales (los dorados 0.9)
	estela = { vida = 0.35, transp = { 0.4, 1 } },
	luzCabeza = { brillo = 1.6, rango = 7 },
	muerta = { color = "6A625A", transp = 0.35 },  -- la línea eliminada se apaga
}
local FORMAS = { "rombo", "circulo", "triangulo", "cuadrado" }

function VFX.estilo(slot: number, skin: any?)
	local e = { color = hex(L.COLORES[slot] or "B04A3C"), forma = FORMAS[slot] or "rombo", material = Enum.Material.SmoothPlastic, textura = nil }
	if skin then
		if skin.color then e.color = if typeof(skin.color) == "Color3" then skin.color else hex(skin.color) end
		if skin.material then e.material = (Enum.Material :: any)[skin.material] or e.material end
		e.textura = skin.textura
	end
	return e
end

local function carpeta(zona: Model, nombre: string): Folder
	local f = zona:FindFirstChild(nombre) :: Folder?
	if not f then f = Instance.new("Folder"); f.Name = nombre; f.Parent = zona end
	return f :: Folder
end
local function celdaPos(zona: Model, idx: number, alto: number?): Vector3
	return CZ.celdaMundo(zona, idx % L.N, idx // L.N, alto)
end
local function bloque(nombre: string, tam: Vector3, color: Color3, material: Enum.Material, padre: Instance): Part
	local p = Instance.new("Part")
	p.Name = nombre; p.Size = tam; p.Color = color; p.Material = material
	p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = padre
	return p
end

function VFX.prepararNotas(zona: Model)
	carpeta(zona, "DueloNotas"); carpeta(zona, "DueloLineas")
end

function VFX.crearLinea(zona: Model, slot: number, estilo: any, esMia: boolean?)
	local m = Instance.new("Model"); m.Name = "Linea_" .. slot; m.Parent = carpeta(zona, "DueloLineas")
	local C = VFX.Linea
	local cab = bloque("Cabeza", Vector3.new(C.cabeza, C.alto + 0.2, C.cabeza), estilo.color:Lerp(Color3.new(1, 1, 1), 0.25), Enum.Material.SmoothPlastic, m)
	-- emblema (forma) encima de la cabeza: Decal con la textura cabeza_<forma>
	local d = Instance.new("Decal"); d.Face = Enum.NormalId.Top; d.Name = "Emblema"
	local id = VFX.Texturas["cabeza_" .. estilo.forma]; d.Texture = if id ~= "" then id else ""; d.Parent = cab
	local a0 = Instance.new("Attachment"); a0.Position = Vector3.new(-C.ancho/2, 0, 0); a0.Parent = cab
	local a1 = Instance.new("Attachment"); a1.Position = Vector3.new(C.ancho/2, 0, 0); a1.Parent = cab
	local tr = Instance.new("Trail")
	tr.Attachment0 = a0; tr.Attachment1 = a1; tr.Lifetime = C.estela.vida; tr.LightEmission = 0.8; tr.FaceCamera = false
	tr.Color = ColorSequence.new(estilo.color:Lerp(Color3.new(1, 1, 1), 0.4)); tr.Transparency = NumberSequence.new(C.estela.transp[1], C.estela.transp[2])
	local tid = VFX.Texturas.estela_linea; if tid ~= "" then tr.Texture = tid end
	tr.Parent = cab
	local luz = Instance.new("PointLight"); luz.Color = estilo.color; luz.Brightness = if esMia then C.luzCabeza.brillo else C.luzCabeza.brillo*0.5
	luz.Range = C.luzCabeza.rango; luz.Shadows = false; luz.Parent = cab
	return { zona = zona, modelo = m, cabeza = cab, estilo = estilo, mia = esMia == true, tramos = {}, n = 0, dir = 0, desde = nil, hasta = nil, vivo = true }
end

-- tramo n: une la casilla n-1 con la n (el primero es un tapón en la casilla de salida)
local function tramo(linea: any, n: number, a: Vector3, b: Vector3, dorado: boolean)
	local C = VFX.Linea
	local p = linea.tramos[n]
	local largo = (b - a).Magnitude + C.ancho
	if not p then
		p = bloque("Tramo", Vector3.new(C.ancho, C.alto, largo), linea.estilo.color, linea.estilo.material, linea.modelo)
		linea.tramos[n] = p
	end
	local medio = (a + b) / 2
	p.Size = Vector3.new(C.ancho, C.alto, math.max(largo, C.ancho))
	p.CFrame = if (b - a).Magnitude > 0.01 then CFrame.lookAt(medio, b) else CFrame.new(medio)
	if dorado then
		p.Color = hex(L.COLOR_DORADO); p.Material = Enum.Material.Neon
	else
		p.Color = linea.estilo.color; p.Material = linea.estilo.material
	end
	p.Transparency = 0
end

function VFX.sincronizar(linea: any, celdas: { number }, dorados: any, dir: number)
	if not linea or not linea.modelo.Parent then return end
	local C = VFX.Linea
	local alto = C.sobre + C.alto/2
	local n = #celdas
	local esDorado = function(k: number) return dorados and dorados[k] == true end
	-- reconstruye desde el primer tramo que difiera (la predicción puede corregirse una casilla)
	linea.firmas = linea.firmas or {}
	for k = 1, n - 1 do
		local firma = celdas[k] * 4 + (if k > 1 then celdas[k - 1] else celdas[k]) * 8192 + (if esDorado(k) then 1 else 0)
		if linea.firmas[k] ~= firma or not linea.tramos[k] then
			local b = celdaPos(linea.zona, celdas[k], alto)
			local a = if k > 1 then celdaPos(linea.zona, celdas[k - 1], alto) else b
			tramo(linea, k, a, b, esDorado(k)); linea.firmas[k] = firma
		end
	end
	linea.firmas[n] = nil
	for k = n + 1, #linea.tramos do linea.firmas[k] = nil end
	for k = n + 1, #linea.tramos do
		local p = linea.tramos[k]; if p then p:Destroy(); linea.tramos[k] = nil end
	end
	linea.desde = if n > 1 then celdaPos(linea.zona, celdas[n - 1], alto) else celdaPos(linea.zona, celdas[1], alto)
	linea.hasta = celdaPos(linea.zona, celdas[n], alto)
	linea.doradoUltimo = esDorado(n)
	linea.n = n; linea.dir = dir
	VFX.interpolar(linea, 0)
end

-- la cabeza (y el último tramo, que crece con ella) se desliza de la casilla anterior a la actual
function VFX.interpolar(linea: any, frac: number)
	if not linea or not linea.hasta or not linea.vivo then return end
	local k = 1 - (1 - math.clamp(frac * 2.2, 0, 1)) ^ 2          -- llega pronto y espera (se lee el compás)
	local pos = linea.desde:Lerp(linea.hasta, k)
	local d = VFX.Dirs[linea.dir] or Vector3.new(1, 0, 0)
	linea.cabeza.CFrame = CFrame.lookAt(pos, pos + CZ.marcoRejilla(linea.zona):VectorToWorldSpace(d))
	if linea.n > 1 then tramo(linea, linea.n, linea.desde, pos, linea.doradoUltimo) end
end
VFX.Dirs = { [0] = Vector3.new(1, 0, 0), [1] = Vector3.new(0, 0, 1), [2] = Vector3.new(-1, 0, 0), [3] = Vector3.new(0, 0, -1) }

function VFX.apagarLinea(linea: any)
	if not linea then return end
	linea.vivo = false
	local C = VFX.Linea
	for _, p in linea.tramos do
		if p.Material ~= Enum.Material.Neon then
			TweenService:Create(p, TweenInfo.new(0.6), { Color = hex(C.muerta.color), Transparency = C.muerta.transp }):Play()
		end
	end
	local luz = linea.cabeza:FindFirstChildOfClass("PointLight"); if luz then luz.Enabled = false end
	local tr = linea.cabeza:FindFirstChildOfClass("Trail"); if tr then tr.Enabled = false end
end

function VFX.destruirLinea(linea: any)
	if linea and linea.modelo then linea.modelo:Destroy() end
end

-- notas doradas de la pista: disco de latón que flota y gira (pool por casilla)
function VFX.notas(zona: Model, notas: any)
	local f = carpeta(zona, "DueloNotas")
	local vistas = {}
	for idx in notas or {} do
		vistas[tostring(idx)] = true
		if not f:FindFirstChild(tostring(idx)) then
			local p = bloque(tostring(idx), Vector3.new(0.18, 1.3, 1.3), hex("FFD27A"), Enum.Material.Neon, f)
			p.Shape = Enum.PartType.Cylinder
			local pos = celdaPos(zona, idx, 1.1)
			p.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90))
			local bb = Instance.new("BillboardGui"); bb.Size = UDim2.fromScale(2.2, 2.2); bb.LightInfluence = 0; bb.AlwaysOnTop = false; bb.Parent = p
			local img = Instance.new("ImageLabel"); img.BackgroundTransparency = 1; img.Size = UDim2.fromScale(1, 1)
			img.Image = VFX.Texturas.nota_dorada; img.Parent = bb
			TweenService:Create(p, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
				{ CFrame = CFrame.new(pos + Vector3.new(0, 0.5, 0)) * CFrame.Angles(0, math.rad(180), math.rad(90)) }):Play()
		end
	end
	for _, p in f:GetChildren() do if not vistas[p.Name] then p:Destroy() end end
end

-------------------------------------------------------------------------------- emisores (valores en studs / segundos)
VFX.Emisores = {
	anillo_giro = { textura = "anillo_giro", color = { "FFF0C8", "DEB260" }, tam = { 0.8, 4.0 }, transp = { 0, 1 }, vida = { 0.32, 0.32 },
		vel = { 0, 0 }, emitir = 1, luz = 1, orientacion = "VelocityPerpendicular", dir = "Top", yoff = 0.4 },
	chispas_oro = { textura = "chispa", color = { "FFF0C8", "DEB260" }, tam = { 0.5, 0 }, transp = { 0, 0.2 }, vida = { 0.3, 0.5 },
		vel = { 5, 10 }, spread = { 70, 70 }, emitir = 9, luz = 1, arrastre = 5, acel = { 0, -10, 0 }, rotvel = { -240, 240 }, dir = "Top", yoff = 0.5 },
	destello_nota = { textura = "brillo", color = { "FFE2A0", "FFB040" }, tam = { 1, 5 }, transp = { 0.1, 1 }, vida = { 0.35, 0.35 },
		vel = { 0, 0 }, emitir = 1, luz = 1, dir = "Top", yoff = 1.1 },
	estrellas_nota = { textura = "estrella", color = { "FFE2A0", "DEB260" }, tam = { 0.55, 0.1 }, transp = { 0, 0.5 }, vida = { 0.6, 0.9 },
		vel = { 5, 9 }, spread = { 40, 40 }, emitir = 7, luz = 0.8, acel = { 0, -12, 0 }, rotvel = { -180, 180 }, dir = "Top", yoff = 1.1 },
	astillas = { textura = "astilla", color = { "C69A64", "6E4B31" }, tam = { 0.45, 0.3 }, transp = { 0, 0.3 }, vida = { 0.5, 0.9 },
		vel = { 6, 12 }, spread = { 80, 80 }, emitir = 12, luz = 0, arrastre = 2, acel = { 0, -30, 0 }, rot = { 0, 360 }, rotvel = { -400, 400 }, dir = "Top", yoff = 0.5 },
	humo_choque = { textura = "humo", color = { "B8A48E", "6E6252" }, tam = { 1.2, 3.6 }, transp = { 0.35, 1 }, vida = { 0.7, 1.1 },
		vel = { 1.5, 3.5 }, spread = { 80, 80 }, emitir = 6, luz = 0, arrastre = 3, rot = { 0, 360 }, rotvel = { -40, 40 }, dir = "Top", yoff = 0.5 },
	chispa_choque = { textura = "chispa", color = { "FF8A50", "E0503A" }, tam = { 0.8, 3.2 }, transp = { 0, 1 }, vida = { 0.22, 0.22 },
		vel = { 0, 0 }, emitir = 1, luz = 1, rot = { 0, 360 }, dir = "Top", yoff = 0.7 },
	onda_tempo = { textura = "onda", color = { "FFE2A0", "DEB260" }, tam = { 4, 70 }, transp = { 0.25, 1 }, vida = { 0.8, 0.8 },
		vel = { 0, 0 }, emitir = 1, luz = 0.8, orientacion = "VelocityPerpendicular", dir = "Top" },
	destello_golem = { textura = "brillo", color = { "FFE2A0", "FF9A40" }, tam = { 3, 10 }, transp = { 0.2, 1 }, vida = { 0.4, 0.4 },
		vel = { 0, 0 }, emitir = 1, luz = 1, dir = "Top" },
	destello_metronomo = { textura = "chispa", color = { "FFF0C8", "DEB260" }, tam = { 1, 4 }, transp = { 0, 1 }, vida = { 0.3, 0.3 },
		vel = { 0, 0 }, emitir = 1, luz = 1, rot = { 0, 90 }, dir = "Top" },
	haz_puerta = { textura = "haz", color = { "FFE6B8", "FFE6B8" }, tam = { 1.6, 1.6 }, transp = { 0.3, 1 }, vida = { 0.9, 0.9 },
		vel = { 3, 3 }, emitir = 4, luz = 1, dir = "Top", forma = { 2, 0.2, 2 } },
	confeti = { textura = "confeti", flipbook = "Grid4x4", color = { "FFFFFF", "FFFFFF" }, tam = { 0.5, 0.45 }, transp = { 0, 0.1 }, vida = { 2.6, 3.6 },
		vel = { 22, 32 }, spread = { 22, 22 }, emitir = 70, luz = 0, arrastre = 1.4, acel = { 0, -14, 0 }, rot = { 0, 360 }, rotvel = { -300, 300 }, dir = "Front" },
	estrellas_podio = { textura = "estrella", color = { "FFE2A0", "DEB260" }, tam = { 0.8, 0.2 }, transp = { 0, 0.6 }, vida = { 1.2, 1.8 },
		vel = { 6, 10 }, spread = { 50, 50 }, emitir = 18, luz = 0.8, acel = { 0, -6, 0 }, rotvel = { -120, 120 }, dir = "Top", yoff = 2 },
	brillo_entrada = { textura = "brillo", color = { "FFE2A0", "DEB260" }, tam = { 0.3, 0.1 }, transp = { 0.2, 1 }, vida = { 0.8, 1.2 },
		vel = { 0.8, 1.6 }, spread = { 20, 20 }, emitir = 14, luz = 1, acel = { 0, 1, 0 }, dir = "Top", forma = { 10, 0.1, 2.4 } },
}

-------------------------------------------------------------------------------- eventos
-- emisores = { {plantilla, ancla} } · ancla "@pos" = ctx.pos, o la cabeza de ctx.linea, o el centro de la casilla ctx.celda
VFX.Eventos = {
	giro_dorado = { emisores = { { "anillo_giro", "@pos" }, { "chispas_oro", "@pos" } },
		luz = { ancla = "@pos", color = "FFE2A0", brillo = 3, rango = 9, dur = 0.2 }, sonido = "giro_dorado" },
	nota = { emisores = { { "destello_nota", "@pos" }, { "estrellas_nota", "@pos" } }, sonido = "nota_dorada" },
	choque = { emisores = { { "chispa_choque", "@pos" }, { "astillas", "@pos" }, { "humo_choque", "@pos" } },
		luz = { ancla = "@pos", color = "FF8A50", brillo = 4, rango = 12, dur = 0.3 }, sonido = "choque", sacudidaMia = { 0.25, 0.35 }, apagar = true },
	tempo_sube = { emisores = { { "onda_tempo", "VFX_Centro" }, { "destello_metronomo", "VFX_Metronomo" } },
		luz = { ancla = "VFX_Centro", color = "FFD8A0", brillo = 3, rango = 40, dur = 0.5 }, sonido = "tempo_sube" },
	ronda_inicio = { emisores = { { "haz_puerta", "VFX_Puerta_1" }, { "haz_puerta", "VFX_Puerta_2" }, { "haz_puerta", "VFX_Puerta_3" }, { "haz_puerta", "VFX_Puerta_4" } },
		sonido = "cuenta_ya" },
	ronda_fin = { emisores = { { "destello_golem", "VFX_Golem" } }, sonido = "ronda_fin" },
	victoria = { emisores = { { "confeti", "VFX_Confeti_L" }, { "confeti", "VFX_Confeti_R" }, { "estrellas_podio", "VFX_Podio" } },
		luz = { ancla = "VFX_Podio", color = "FFE2A0", brillo = 4, rango = 26, dur = 1.2 }, sonido = "victoria" },
	entrada = { emisores = { { "brillo_entrada", "VFX_Entrada" } }, sonido = "unirse" },
}

-------------------------------------------------------------------------------- cámaras (anclas de la zona; FOV en el atributo "FOV")
VFX.Camaras = {
	intro = {   -- duraciones relativas: se escalan a la duración pedida en VFX.recorrido
		{ ancla = "Camara_Intro_1", dur = 0 },
		{ ancla = "Camara_Intro_2", dur = 2.0, estilo = "Sine", dir = "InOut", pausa = 0.4 },   -- grada lateral, se ve la pista
		{ ancla = "Camara_Intro_3", dur = 1.6, estilo = "Quad", dir = "InOut", pausa = 0.5 },   -- Don Agujas y el metrónomo
		{ ancla = "Camara_Juego", dur = 1.1, estilo = "Quart", dir = "Out" },
	},
	intro_movil = {
		{ ancla = "Camara_Intro_1", dur = 0 },
		{ ancla = "Camara_Intro_3", dur = 2.2, estilo = "Sine", dir = "InOut", pausa = 0.4 },
		{ ancla = "Camara_Juego_Movil", dur = 1.2, estilo = "Quart", dir = "Out" },
	},
	espectador = { { ancla = "Camara_Espectador", dur = 1.2, estilo = "Sine", dir = "InOut" } },
	podio = {
		{ ancla = "Camara_Podio_2", dur = 1.0, estilo = "Quad", dir = "Out", pausa = 0.6 },
		{ ancla = "Camara_Podio_1", dur = 2.2, estilo = "Sine", dir = "InOut" },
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
	assert(d, "VFXDuelo: emisor desconocido " .. nombre)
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

-- posición del evento: ctx.pos > cabeza de ctx.linea > casilla ctx.celda
local function posEvento(zona: Model, ctx: any): Vector3?
	if ctx.pos then return ctx.pos end
	if ctx.linea and ctx.linea.cabeza then return ctx.linea.cabeza.Position end
	if ctx.celda then return celdaPos(zona, ctx.celda, 0) end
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

-- ctx: { pos?, linea?, celda?, causa?, mio?, sonar? }
function VFX.disparar(zona: Model, evento: string, ctx: any?)
	local ev = VFX.Eventos[evento]
	if not ev then warn("VFXDuelo: evento desconocido", evento) return end
	ctx = ctx or {}
	for _, par in ev.emisores or {} do
		local d = VFX.Emisores[par[1]]
		local t = puntoTemporal(zona, par[2], ctx, d.yoff)
		if t then
			local e = VFX.crearEmisor(par[1], t)
			e:Emit(d.emitir or 1)
			Debris:AddItem(t, (d.vida[2] or 1) + 0.2)
		end
	end
	if ev.luz then flashLuz(zona, ev.luz, ctx) end
	if ev.sacudidaMia and ctx.mio then VFX.sacudir(workspace.CurrentCamera, ev.sacudidaMia[1], ev.sacudidaMia[2]) end
	if ev.apagar and ctx.linea then VFX.apagarLinea(ctx.linea) end
	if ev.linea_destello and ctx.linea then
		local p = ctx.linea.tramos[ctx.linea.n]
		if p then p.Material = Enum.Material.Neon end
	end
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
	assert(pasos, "VFXDuelo: recorrido desconocido " .. nombre)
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

return VFX
