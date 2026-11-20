--[[
	VFXComba (ModuleScript, CLIENTE) · La Comba de los Golems · Mixing Line
	Partículas, luces, sacudidas, la CUERDA (Beam trenzado + halo + estela) y recorridos de cámara, por EVENTO del juego.

	local VFX = require(ReplicatedStorage.Minijuegos.Comba.VFXComba)
	local cuerda = VFX.crearCuerda(zona)                    -- Beam entre Cuerda_Mano_Izq y Cuerda_Mano_Der (+ halo + estela)
	VFX.moverCuerda(cuerda, angulo, { silencio = bool })    -- cada frame: angulo = CombaPatrones.angulo(plan, t) (radianes, 0 = abajo)
	VFX.disparar(zona, "salto_perfecto", { pos = raiz.Position, camara = cam, sonar = fn, ui = fn, golems = {animI, animD} })
	VFX.recorrido(workspace.CurrentCamera, zona, "intro", function() ... end)

	- Anclas = Attachments de ConstruirZonaComba (Part "Anclas"). ctx.pos (Vector3) sustituye al ancla "@pos" (pies de un jugador).
	- Texturas: sube vfx/png/*.png y pega los rbxassetid en VFX.Texturas (mismo nombre de archivo).
	- Sonidos: claves de SonidosCombaConfig.JUEGO (ctx.sonar(clave)). UI: claves de CombaUIConfig.Anim (ctx.ui(clave)).
	- Coste: cada evento crea <= 3 emisores con Emit() que se destruyen con Debris; la cuerda son 2 Beams + 1 Trail (sin partículas fijas).
]]
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local VFX = {}

VFX.Texturas = {
	cuerda_trenzada = "", cuerda_brillo = "", estela_cuerda = "", tiza = "", polvo = "", mota = "", anillo_perfecto = "", onda = "",
	chispa = "", brillo = "", aspa_tropiezo = "", chispa_tropiezo = "", estrella = "", confeti = "", haz = "",
}

local function hex(h: string): Color3 return Color3.fromHex(h) end
VFX.Colores = {
	oro = hex("FFE2A0"), laton = hex("DEB260"), crema = hex("EFE3C8"), granate = hex("7E2E25"), cuerda = hex("D9C08A"),
	rojo = hex("E0503A"), tiza = hex("F4EFE4"), ceniza = hex("9A9088"),
}

-------------------------------------------------------------------------------- la cuerda
VFX.Cuerda = {
	radio = 5.6,                 -- = Y_MANO - tarima (la cuerda roza la tarima abajo)
	ancho = 0.32,                -- Beam trenzado (studs)
	anchoHalo = 0.9,
	segmentos = 24,
	brilloNormal = 0.35,         -- LightEmission del Beam trenzado (se ilumina un poco en la penumbra)
	haloNormal = { color = "FFD27A", transp = 0.72 },
	haloSilencio = { color = "FF5A40", transp = 0.45 },
	haloPerfecto = { color = "FFF0C8", transp = 0.35 },
	estela = { vida = 0.16, ancho = 6.0, color = "FFE6B8", transp = { 0.55, 1 } },   -- lámina 'whoosh' de 6 studs a lo largo de la cuerda
	sentido = 1,                 -- 1: la cuerda sube por delante (hacia la cámara) y baja por detrás; -1 al revés
}

--[[
	Geometría: Beam de Bézier cúbica entre las dos manos. Para que el punto medio quede a 'radio' del eje en la dirección d
	(perpendicular al eje), los dos Attachments miran con su eje X hacia d y CurveSize0 = -CurveSize1 = radio * 4/3
	(el punto medio de la Bézier con P1 = P0 + c·d y P2 = P3 + c·d es la base + 0.75·c·d).
]]
function VFX.crearCuerda(zona: Model, manoIzq: BasePart?, manoDer: BasePart?)
	local raiz = zona:FindFirstChild("Anclas") :: BasePart
	local aI = raiz:FindFirstChild("Cuerda_Mano_Izq") :: Attachment
	local aD = raiz:FindFirstChild("Cuerda_Mano_Der") :: Attachment
	local C = VFX.Cuerda
	local function att(nombre: string, padre: Instance, cf: CFrame): Attachment
		local a = Instance.new("Attachment"); a.Name = nombre; a.CFrame = cf; a.Parent = padre; return a
	end
	-- attachments propios (si se pasan las manos del golem, la cuerda las sigue; si no, quedan en las anclas)
	local a0 = att("Cuerda0", manoIzq or raiz, if manoIzq then CFrame.new() else aI.CFrame)
	local a1 = att("Cuerda1", manoDer or raiz, if manoDer then CFrame.new() else aD.CFrame)
	local function beam(nombre: string, tex: string, ancho: number, luz: number): Beam
		local b = Instance.new("Beam")
		b.Name = nombre
		b.Attachment0, b.Attachment1 = a0, a1
		b.Texture = VFX.Texturas[tex] or ""
		b.TextureMode = Enum.TextureMode.Wrap
		b.TextureLength = 1.6
		b.TextureSpeed = 0
		b.Width0, b.Width1 = ancho, ancho
		b.Segments = C.segmentos
		b.FaceCamera = true
		b.LightEmission = luz
		b.LightInfluence = 1 - luz
		b.Parent = raiz
		return b
	end
	local trenza = beam("Cuerda_Trenza", "cuerda_trenzada", C.ancho, C.brilloNormal)
	trenza.Color = ColorSequence.new(Color3.new(1, 1, 1))
	if VFX.Texturas.cuerda_trenzada == "" then trenza.Color = ColorSequence.new(VFX.Colores.cuerda) end
	local halo = beam("Cuerda_Halo", "cuerda_brillo", C.anchoHalo, 1)
	halo.TextureMode = Enum.TextureMode.Stretch
	halo.Color = ColorSequence.new(hex(C.haloNormal.color))
	halo.Transparency = NumberSequence.new(C.haloNormal.transp)
	-- estela: Part invisible que recorre el punto medio de la cuerda con dos attachments separados a lo largo del eje
	local punta = Instance.new("Part")
	punta.Name = "Cuerda_Punta"; punta.Size = Vector3.new(0.2, 0.2, 0.2); punta.Transparency = 1
	punta.Anchored = true; punta.CanCollide = false; punta.CanQuery = false; punta.CanTouch = false
	punta.Parent = zona
	local e0 = att("Estela0", punta, CFrame.new(-C.estela.ancho / 2, 0, 0))
	local e1 = att("Estela1", punta, CFrame.new(C.estela.ancho / 2, 0, 0))
	local tr = Instance.new("Trail")
	tr.Name = "Cuerda_Estela"; tr.Attachment0, tr.Attachment1 = e0, e1
	tr.Texture = VFX.Texturas.estela_cuerda; tr.TextureMode = Enum.TextureMode.Stretch
	tr.Lifetime = C.estela.vida; tr.MinLength = 0.05; tr.FaceCamera = false
	tr.LightEmission = 0.8; tr.LightInfluence = 0.2
	tr.Color = ColorSequence.new(hex(C.estela.color))
	tr.Transparency = NumberSequence.new(C.estela.transp[1], C.estela.transp[2])
	tr.WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(1, 0.6) })
	tr.Parent = punta
	return { zona = zona, raiz = raiz, a0 = a0, a1 = a1, base0 = aI, base1 = aD, trenza = trenza, halo = halo, punta = punta, estela = tr,
		manoIzq = manoIzq, manoDer = manoDer, silencio = false }
end

-- angulo en radianes (CombaPatrones.angulo): 0 = abajo (toca la tarima), π = arriba. op.silencio tiñe el halo de rojo.
function VFX.moverCuerda(c: any, angulo: number, op: any?)
	local C = VFX.Cuerda
	local p0 = c.a0.WorldPosition
	local p1 = c.a1.WorldPosition
	local eje = (p1 - p0).Unit
	local arriba = c.raiz.CFrame.UpVector
	local frente = eje:Cross(arriba).Unit * C.sentido     -- perpendicular horizontal
	-- dirección del punto medio: abajo en 0, por delante en π/2, arriba en π
	local d = (-arriba * math.cos(angulo) + frente * math.sin(angulo)).Unit
	local k = C.radio * 4 / 3
	-- orientar los attachments con su X hacia d (Y = eje para que el Beam no se retuerza)
	local function orientar(a: Attachment, pos: Vector3)
		local wcf = CFrame.fromMatrix(pos, d, eje)
		a.CFrame = (a.Parent :: BasePart).CFrame:ToObjectSpace(wcf)
	end
	orientar(c.a0, p0); orientar(c.a1, p1)
	c.trenza.CurveSize0, c.trenza.CurveSize1 = k, -k
	c.halo.CurveSize0, c.halo.CurveSize1 = k, -k
	-- estela en el punto medio, mirando a lo largo del eje
	local medio = (p0 + p1) / 2 + d * C.radio
	c.punta.CFrame = CFrame.fromMatrix(medio, eje, d)
	local sil = op and op.silencio == true
	if sil ~= c.silencio then
		c.silencio = sil
		local h = if sil then C.haloSilencio else C.haloNormal
		c.halo.Color = ColorSequence.new(hex(h.color))
		c.halo.Transparency = NumberSequence.new(h.transp)
		c.estela.Enabled = not sil
	end
end

-- destello breve del halo (salto perfecto colectivo / sube el tempo)
function VFX.destellarCuerda(c: any, dur: number?)
	local h = VFX.Cuerda.haloPerfecto
	c.halo.Color = ColorSequence.new(hex(h.color)); c.halo.Transparency = NumberSequence.new(h.transp)
	task.delay(dur or 0.18, function()
		local n = if c.silencio then VFX.Cuerda.haloSilencio else VFX.Cuerda.haloNormal
		c.halo.Color = ColorSequence.new(hex(n.color)); c.halo.Transparency = NumberSequence.new(n.transp)
	end)
end

function VFX.destruirCuerda(c: any)
	for _, i in { c.a0, c.a1, c.trenza, c.halo, c.punta } do if i then i:Destroy() end end
end

-------------------------------------------------------------------------------- emisores (valores en studs / segundos)
VFX.Emisores = {
	tiza_suelo = { textura = "tiza", flipbook = "Grid2x2", color = { "F4EFE4", "D9CFC0" }, tam = { 0.8, 2.6 }, transp = { 0.35, 1 }, vida = { 0.45, 0.7 },
		vel = { 2, 5 }, spread = { 80, 10 }, emitir = 6, luz = 0, arrastre = 4, rot = { 0, 360 }, rotvel = { -40, 40 }, dir = "Top", forma = { 10, 0.2, 1 } },
	motas_tiza = { textura = "mota", color = { "FFFFFF", "F4EFE4" }, tam = { 0.18, 0.05 }, transp = { 0, 0.6 }, vida = { 0.4, 0.8 },
		vel = { 4, 8 }, spread = { 60, 60 }, emitir = 10, luz = 0.2, arrastre = 2, acel = { 0, -18, 0 }, dir = "Top" },
	tiza_pies = { textura = "tiza", flipbook = "Grid2x2", color = { "F4EFE4", "D9CFC0" }, tam = { 0.5, 1.6 }, transp = { 0.4, 1 }, vida = { 0.35, 0.55 },
		vel = { 1.5, 3 }, spread = { 90, 10 }, emitir = 3, luz = 0, arrastre = 4, rot = { 0, 360 }, dir = "Top" },
	aro_perfecto = { textura = "anillo_perfecto", color = { "FFF0C8", "DEB260" }, tam = { 0.8, 4.2 }, transp = { 0, 1 }, vida = { 0.35, 0.35 },
		vel = { 0, 0 }, emitir = 1, luz = 1, orientacion = "VelocityPerpendicular", dir = "Top", yoff = 0.08 },
	chispas_oro = { textura = "chispa", color = { "FFF0C8", "DEB260" }, tam = { 0.55, 0 }, transp = { 0, 0.2 }, vida = { 0.3, 0.55 },
		vel = { 6, 11 }, spread = { 60, 60 }, emitir = 10, luz = 1, arrastre = 5, acel = { 0, -10, 0 }, rotvel = { -240, 240 }, dir = "Top" },
	aspa = { textura = "aspa_tropiezo", color = { "FFFFFF", "FFFFFF" }, tam = { 1.6, 2.0 }, transp = { 0, 1 }, vida = { 0.9, 0.9 },
		vel = { 2.5, 2.5 }, spread = { 0, 0 }, emitir = 1, luz = 0.3, acel = { 0, -2, 0 }, dir = "Top", yoff = 3.4 },
	chispa_tropiezo = { textura = "chispa_tropiezo", color = { "FF8A50", "E0503A" }, tam = { 0.6, 2.6 }, transp = { 0, 1 }, vida = { 0.22, 0.22 },
		vel = { 0, 0 }, emitir = 1, luz = 1, rot = { 0, 360 }, dir = "Top", yoff = 1.0 },
	polvo_tropiezo = { textura = "polvo", color = { "B8A48E", "6E6252" }, tam = { 1.2, 3 }, transp = { 0.4, 1 }, vida = { 0.6, 0.9 },
		vel = { 1.5, 3.5 }, spread = { 85, 85 }, emitir = 6, luz = 0, arrastre = 3, rot = { 0, 360 }, rotvel = { -40, 40 }, dir = "Top" },
	onda_tempo = { textura = "onda", color = { "FFE2A0", "DEB260" }, tam = { 3, 34 }, transp = { 0.2, 1 }, vida = { 0.7, 0.7 },
		vel = { 0, 0 }, emitir = 1, luz = 0.8, orientacion = "VelocityPerpendicular", dir = "Top" },
	onda_silencio = { textura = "onda", color = { "FF8A70", "E0503A" }, tam = { 30, 6 }, transp = { 0.5, 1 }, vida = { 0.45, 0.45 },
		vel = { 0, 0 }, emitir = 1, luz = 0.6, orientacion = "VelocityPerpendicular", dir = "Top" },
	destello_golem = { textura = "brillo", color = { "FFE2A0", "FF9A40" }, tam = { 3, 9 }, transp = { 0.2, 1 }, vida = { 0.4, 0.4 },
		vel = { 0, 0 }, emitir = 1, luz = 1, dir = "Top" },
	destello_campana = { textura = "chispa", color = { "FFF0C8", "DEB260" }, tam = { 1, 3.5 }, transp = { 0, 1 }, vida = { 0.3, 0.3 },
		vel = { 0, 0 }, emitir = 1, luz = 1, rot = { 0, 90 }, dir = "Top" },
	confeti = { textura = "confeti", flipbook = "Grid4x4", color = { "FFFFFF", "FFFFFF" }, tam = { 0.5, 0.45 }, transp = { 0, 0.1 }, vida = { 2.6, 3.6 },
		vel = { 22, 32 }, spread = { 22, 22 }, emitir = 70, luz = 0, arrastre = 1.4, acel = { 0, -14, 0 }, rot = { 0, 360 }, rotvel = { -300, 300 }, dir = "Front" },
	estrellas_victoria = { textura = "estrella", color = { "FFE2A0", "DEB260" }, tam = { 0.8, 0.2 }, transp = { 0, 0.6 }, vida = { 1.2, 1.8 },
		vel = { 6, 10 }, spread = { 50, 50 }, emitir = 18, luz = 0.8, acel = { 0, -6, 0 }, rotvel = { -120, 120 }, dir = "Top", yoff = 2 },
	brillo_entrada = { textura = "mota", color = { "FFE2A0", "DEB260" }, tam = { 0.3, 0 }, transp = { 0.1, 1 }, vida = { 1, 1.6 },
		vel = { 0.8, 1.6 }, spread = { 20, 20 }, emitir = 14, luz = 1, acel = { 0, 1, 0 }, dir = "Top", forma = { 10, 0.1, 2.4 } },
}

-------------------------------------------------------------------------------- eventos
-- emisores = { {plantilla, ancla} }  ancla "@pos" = ctx.pos (pies del jugador). golems = clip para los dos giradores.
VFX.Eventos = {
	cuerda_suelo = { -- cada pase de la cuerda por la tarima (lo llama el bucle del cliente)
		emisores = { { "tiza_suelo", "VFX_Cuerda_Suelo" } }, sonido = "cuerda_golpe",
	},
	salto = { emisores = { { "tiza_pies", "@pos" } }, sonido = "salto" },
	salto_perfecto = {
		emisores = { { "aro_perfecto", "@pos" }, { "chispas_oro", "@pos" }, { "motas_tiza", "@pos" } },
		luz = { ancla = "@pos", color = "FFE2A0", brillo = 3, rango = 10, dur = 0.2 }, sonido = "salto_perfecto", ui = "golpe_valor",
	},
	tropiezo = { -- el jugador local se enreda (eliminado)
		emisores = { { "chispa_tropiezo", "@pos" }, { "aspa", "@pos" }, { "polvo_tropiezo", "@pos" } },
		sacudida = { 0.18, 0.3 }, sonido = "tropiezo", sonido2 = "campana_eliminado", ui = "aviso_sacudida",
		golems = { cabrestante = "reir", campanario = "compadecer" },
	},
	tropiezo_otro = { -- otro jugador se enreda (más discreto)
		emisores = { { "aspa", "@pos" }, { "polvo_tropiezo", "@pos" } }, sonido = "campana_eliminado",
		golems = { cabrestante = "reir", campanario = "compadecer" },
	},
	campana = { emisores = { { "destello_campana", "VFX_Campana" } }, sonido = "badajo_campana" },
	silencio_inicio = {
		emisores = { { "onda_silencio", "VFX_Cuerda_Suelo" } }, sonido = "silencio_corte", sonido2 = "silencio_aviso", ui = "aviso_sacudida",
		cuerda = "silencio",
	},
	silencio_fin = { sonido = "silencio_fin", cuerda = "normal" },
	tempo_sube = {
		emisores = { { "onda_tempo", "VFX_Cuerda_Suelo" }, { "destello_golem", "VFX_Golem_Izq" }, { "destello_golem", "VFX_Golem_Der" } },
		luz = { ancla = "VFX_Cuerda_Suelo", color = "FFD8A0", brillo = 3, rango = 24, dur = 0.5 }, sonido = "tempo_sube", ui = "destello",
		cuerda = "destello",
	},
	doble_tiempo = {
		emisores = { { "destello_golem", "VFX_Golem_Izq" }, { "destello_golem", "VFX_Golem_Der" } }, sonido = "doble_tiempo", ui = "caer_cartel",
		cuerda = "destello",
	},
	superviviente = { -- cada vez que cae alguien, los que siguen en pie
		golems = { cabrestante = "celebrar_superviviente", campanario = "celebrar_superviviente" }, sonido = "racha",
	},
	victoria = {
		emisores = { { "confeti", "VFX_Confeti_L" }, { "confeti", "VFX_Confeti_R" }, { "estrellas_victoria", "@pos" } },
		luz = { ancla = "VFX_Cuerda_Suelo", color = "FFE2A0", brillo = 4, rango = 30, dur = 1.2 },
		sonido = "victoria", sonido2 = "campana_victoria", ui = "sello_golpe",
		golems = { cabrestante = "celebrar_superviviente", campanario = "celebrar_superviviente" },
	},
	entrada = { emisores = { { "brillo_entrada", "VFX_Entrada" } }, sonido = "unirse" },
}

-------------------------------------------------------------------------------- cámaras (anclas de la zona; FOV en el atributo "FOV")
VFX.Camaras = {
	intro = {
		{ ancla = "Camara_Intro_1", dur = 0 },
		{ ancla = "Camara_Intro_2", dur = 2.0, estilo = "Sine", dir = "InOut", pausa = 0.5 },     -- Tío Molinete saluda
		{ ancla = "Camara_Intro_3", dur = 1.6, estilo = "Quad", dir = "InOut", pausa = 0.5 },     -- Doña Badajo hace la reverencia
		{ ancla = "Camara_Juego", dur = 1.1, estilo = "Quart", dir = "Out" },
	},
	intro_movil = {
		{ ancla = "Camara_Intro_1", dur = 0 },
		{ ancla = "Camara_Intro_2", dur = 2.2, estilo = "Sine", dir = "InOut", pausa = 0.4 },
		{ ancla = "Camara_Juego_Movil", dur = 1.2, estilo = "Quart", dir = "Out" },
	},
	juego = { { ancla = "Camara_Juego", dur = 0.6, estilo = "Quad", dir = "Out" } },
	juego_movil = { { ancla = "Camara_Juego_Movil", dur = 0.6, estilo = "Quad", dir = "Out" } },
	eliminado = {
		{ ancla = "Camara_Lateral", dur = 0.35, estilo = "Quad", dir = "Out", pausa = 0.9 },      -- repetición corta a la altura del salto
		{ ancla = "Camara_Eliminado", dur = 1.4, estilo = "Sine", dir = "InOut" },                -- grada: mira a los que quedan
	},
	victoria = {
		{ ancla = "Camara_Victoria_1", dur = 0.9, estilo = "Quad", dir = "Out", pausa = 1.6 },    -- contrapicado del último en pie
		{ ancla = "Camara_Victoria_2", dur = 3.0, estilo = "Sine", dir = "InOut" },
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
	assert(d, "VFXComba: emisor desconocido " .. nombre)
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

-- Attachment temporal: en un ancla (copia su orientación) o en una posición del mundo (ctx.pos)
local function puntoTemporal(zona: Model, nombre: string, ctx: any, yoff: number?): Attachment?
	local raiz = zona:FindFirstChild("Anclas") :: BasePart?
	if not raiz then return nil end
	local t = Instance.new("Attachment")
	t.Name = "VFX_tmp"
	if nombre == "@pos" then
		if not ctx.pos then return nil end
		t.CFrame = raiz.CFrame:ToObjectSpace(CFrame.new(ctx.pos + Vector3.new(0, yoff or 0, 0)))
	else
		local a = ancla(zona, nombre)
		if not a then return nil end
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

-- ctx: { pos = Vector3?, camara = Camera?, sonar = (clave) -> ()?, ui = (anim) -> ()?, golems = { cabrestante = anim, campanario = anim }?, cuerda = obj? }
function VFX.disparar(zona: Model, evento: string, ctx: any?)
	local ev = VFX.Eventos[evento]
	if not ev then warn("VFXComba: evento desconocido", evento) return end
	ctx = ctx or {}
	for _, par in ev.emisores or {} do
		local d = VFX.Emisores[par[1]]
		local t = puntoTemporal(zona, par[2], ctx, d.yoff)
		if t then
			local e = VFX.crearEmisor(par[1], t)
			if not e.Enabled then e:Emit(d.emitir or 1) end
			Debris:AddItem(t, (d.vida[2] or 1) + 0.2)
		end
	end
	if ev.luz then flashLuz(zona, ev.luz, ctx) end
	if ev.sacudida and ctx.camara then VFX.sacudir(ctx.camara, ev.sacudida[1], ev.sacudida[2]) end
	if ctx.sonar then
		if ev.sonido then ctx.sonar(ev.sonido) end
		if ev.sonido2 then ctx.sonar(ev.sonido2) end
	end
	if ctx.ui and ev.ui then ctx.ui(ev.ui) end
	if ctx.golems and ev.golems then
		for quien, clip in ev.golems do
			local anim = ctx.golems[quien]
			if anim then anim:accion(clip, { fundido = 0.1 }) end
		end
	end
	if ctx.cuerda and ev.cuerda == "destello" then VFX.destellarCuerda(ctx.cuerda) end
end

-- Recorrido de cámara por anclas (Scriptable durante el recorrido). alTerminar se llama al final.
function VFX.recorrido(camara: Camera, zona: Model, nombre: string, alTerminar: (() -> ())?)
	local pasos = VFX.Camaras[nombre]
	assert(pasos, "VFXComba: recorrido desconocido " .. nombre)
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
