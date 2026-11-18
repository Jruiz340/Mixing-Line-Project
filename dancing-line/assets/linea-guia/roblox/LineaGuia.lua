--[[
	LineaGuia (ModuleScript, CLIENTE)  ->  ReplicatedStorage/DancingLine/LineaGuia          · Mixing Line
	La línea guía bonita: trazo punteado sobre la ruta de la SOLUCIÓN del nivel, un recuadro de latón en cada
	giro con su etiqueta "TOCA", y el efecto al acertar (destello, recuadro que crece y se desvanece, onda,
	chispas y esquinitas de latón). Fallo: el recuadro se apaga, tiembla y suelta un soplo gris.

	Datos reales del juego (ver PLAN_LINEA_GUIA.md):
	  · level.solution        = segundos de los toques con que el autor completó el nivel (lo pone el servidor al verificar).
	  · Run.play(world, taps) = simulación determinista; su `s.path` es la lista de puntos del trazo:
	                            { kind = "start"|"turn"|"air"|"land", pos = Vector3 (Y=0), y = suelo, t, dir, source = "tap"|"trigger" }.
	  · Los giros que hay que TOCAR son los `kind == "turn" and source == "tap"` (lo mismo que ya hace refreshGuide()).
	  · El primer punto ("start") no se toca: en Mixing Line el primer toque solo arranca la canción.

	Por defecto es discreta (modo "equilibrado" de LineaGuiaConfig). LineaGuiaConfig.aplicar("minimo") la deja aún más sutil.

	Uso:
	  local LineaGuia = require(ReplicatedStorage.DancingLine.LineaGuia)
	  local ruta = LineaGuia.rutaDesdeNivel(Run, play.world, level.solution, play.length)
	  local guia = LineaGuia.new(workspace, { tema = themeName, nivel = currentLevelId })   -- nivel: decide si sale TOCA
	  guia:construir(ruta)
	  -- cada frame (en step()):      guia:actualizar(tiempoSimulacion)
	  -- cuando el jugador gira:     guia:alGirar(punto)       (punto = el `turn` nuevo de play.s.path)
	  -- al continuar (checkpoint):   guia:reiniciar(desdeT)
	  -- al salir del nivel:          guia:destruir()
]]
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local Config = require(script.Parent:WaitForChild("LineaGuiaConfig"))

local LineaGuia = {}
LineaGuia.__index = LineaGuia
LineaGuia.Config = Config

local VACIO = {}
local function tw(o, t, props, estilo, dir)
	local tween = TweenService:Create(o, TweenInfo.new(t, estilo or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tween:Play()
	return tween
end

local function parte(nombre, padre)
	local p = Instance.new("Part")
	p.Name = nombre
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Transparency = 1
	p.Size = Vector3.new(1, 0.05, 1)
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = padre
	return p
end

----------------------------------------------------------------------
-- 1. De los datos del nivel a una ruta (tramos + giros)
----------------------------------------------------------------------

--[[
	Adaptador para el juego real: corre la simulación con la solución del nivel, igual que refreshGuide().
	Devuelve nil si el nivel no tiene solución (sin verificar): sin solución no hay forma honesta de guiar.
]]
function LineaGuia.rutaDesdeNivel(Run, world, solution, length)
	if not (Run and world and solution and #solution > 0) then
		return nil
	end
	local ok, s = pcall(Run.play, world, solution, (length or 600) + 5)
	if not ok or not s then
		return nil
	end
	return LineaGuia.rutaDesdeTrazo(s.path, s.pos, s.y, s.t)
end

--[[
	De una lista de puntos tipo Run (`path`) a { tramos, giros, inicio }. Sirve también para datos de prueba.
	finPos/finY/finT: dónde acabó la simulación (para el último tramo, hasta la meta).
]]
function LineaGuia.rutaDesdeTrazo(path, finPos, finY, finT)
	local ruta = { tramos = {}, giros = {}, inicio = nil }
	if not path or #path == 0 then
		return ruta
	end
	local n = #path
	for k = 1, n do
		local p = path[k]
		local sig = path[k + 1]
		local bPos, bT = nil, nil
		if sig then
			bPos, bT = sig.pos, sig.t
		elseif finPos then
			bPos, bT = finPos, finT
		end
		local dir = p.dir
		if bPos and (bPos - p.pos).Magnitude > 1e-3 then
			dir = (bPos - p.pos).Unit
		end
		if k == 1 then
			ruta.inicio = { pos = p.pos, y = p.y or 0, t = p.t or 0, dir = dir or Vector3.new(1, 0, 0) }
		end
		if bPos and p.kind ~= "air" and (bPos - p.pos).Magnitude > 0.05 then
			table.insert(ruta.tramos, { a = p.pos, b = bPos, y = p.y or 0, t0 = p.t or 0, t1 = bT or (p.t or 0), dir = dir })
		end
		if p.kind == "turn" and p.source == "tap" then
			local antes = path[k - 1]
			local dirAntes = antes and (p.pos - antes.pos).Magnitude > 1e-3 and (p.pos - antes.pos).Unit or nil
			table.insert(ruta.giros, { pos = p.pos, y = p.y or 0, t = p.t, dir = p.dir, dirAntes = dirAntes, indice = #ruta.giros + 1 })
		end
	end
	return ruta
end

----------------------------------------------------------------------
-- 2. El objeto guía
----------------------------------------------------------------------
function LineaGuia.new(padre, opciones)
	opciones = opciones or VACIO
	local self = setmetatable({}, LineaGuia)
	self.padre = padre or workspace
	self.tema = opciones.tema
	-- TOCA solo en los niveles de Config.etiqueta.niveles (o siempre, o si se fuerza con opciones.etiquetas)
	local E = Config.etiqueta
	self.etiquetas = E.usar and (opciones.etiquetas == true or E.siempre or (opciones.nivel ~= nil and E.niveles[opciones.nivel] == true))
	self.activa = opciones.activa
	if self.activa == nil then
		self.activa = Config.activaPorDefecto
	end
	self.carpeta = Instance.new("Folder")
	self.carpeta.Name = "LineaGuia"
	self.poolMarcas, self.poolTramos, self.poolAnillos = {}, {}, {}
	self.vivas, self.tramosVivos = {}, {}
	self.t = 0
	self:_efectos()
	self.carpeta.Parent = self.activa and self.padre or nil
	return self
end

-- Emisores compartidos: uno de cada, se mueven al sitio y se llama a :Emit(n). Cero instancias por acierto.
function LineaGuia:_efectos()
	local ancla = parte("Efectos", self.carpeta)
	ancla.Size = Vector3.new(0.2, 0.2, 0.2)
	self.ancla = ancla
	local at = Instance.new("Attachment")
	at.Parent = ancla
	self.at = at
	local I = Config.imagenes
	local function emisor(nombre, props)
		local e = Instance.new("ParticleEmitter")
		e.Name = nombre
		e.Enabled = false
		e.Rate = 0
		e.LightInfluence = 0
		e.ZOffset = 1
		for k, v in pairs(props) do
			(e :: any)[k] = v
		end
		e.Parent = at
		return e
	end
	self.eDestello = emisor("Destello", {
		Texture = I.destelloHoja, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4,
		FlipbookMode = Enum.ParticleFlipbookMode.OneShot, Lifetime = NumberRange.new(0.42),
		Size = NumberSequence.new(Config.acierto.destelloTam), Speed = NumberRange.new(0), LightEmission = 0.9,
		Brightness = 1.4, Orientation = Enum.ParticleOrientation.FacingCamera,
	})
	self.eChispas = emisor("Chispas", {
		Texture = I.chispa, Lifetime = NumberRange.new(0.45, 0.8), Speed = NumberRange.new(9, 16),
		SpreadAngle = Vector2.new(70, 70), EmissionDirection = Enum.NormalId.Top, Acceleration = Vector3.new(0, -26, 0),
		Drag = 2.5, Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.75), NumberSequenceKeypoint.new(1, 0) }),
		Rotation = NumberRange.new(0, 90), RotSpeed = NumberRange.new(-180, 180), LightEmission = 0.8,
		Color = ColorSequence.new(Config.acierto.colorPerfecto),
	})
	self.eMotas = emisor("Motas", {
		Texture = I.puntoLuz, Lifetime = NumberRange.new(0.6, 1.1), Speed = NumberRange.new(2, 5),
		SpreadAngle = Vector2.new(180, 180), Acceleration = Vector3.new(0, 3, 0), Drag = 1.5,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0) }),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) }),
		LightEmission = 1,
	})
	self.eFragmentos = emisor("Fragmentos", {
		Texture = I.fragmento, Lifetime = NumberRange.new(0.5, 0.75), Speed = NumberRange.new(7, 11),
		SpreadAngle = Vector2.new(55, 55), EmissionDirection = Enum.NormalId.Top, Acceleration = Vector3.new(0, -40, 0),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.42), NumberSequenceKeypoint.new(1, 0.24) }),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.7, 0), NumberSequenceKeypoint.new(1, 1) }),
		Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-360, 360),
	})
	self.eHumo = emisor("Humo", {
		Texture = I.humo, Lifetime = NumberRange.new(0.6, 0.9), Speed = NumberRange.new(1, 2.5),
		SpreadAngle = Vector2.new(180, 30), Acceleration = Vector3.new(0, 2, 0),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.2), NumberSequenceKeypoint.new(1, 3) }),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 1) }),
	})
	if Config.acierto.sonido ~= "" then
		local s = Instance.new("Sound")
		s.SoundId = Config.acierto.sonido
		s.Volume = Config.acierto.volumen
		s.Parent = self.carpeta
		self.sonido = s
	end
end

function LineaGuia:_img(cual: string): string
	local I = Config.imagenes
	if Config.marca.detallada then
		return ({ normal = I.marcaDetallada, acierto = I.marcaDetalladaAcierto, fallo = I.marcaDetalladaFallo })[cual]
	end
	return ({ normal = I.marca, acierto = I.marcaAcierto, fallo = I.marcaFallo })[cual]
end

function LineaGuia:_tinte(): Color3
	return (self.tema and Config.tintes[self.tema]) or Config.trazo.color
end

-- Construye la guía para una ruta (de rutaDesdeNivel o rutaDesdeTrazo). Se puede llamar otra vez con otra ruta.
-- `desde` (opcional): segundo desde el que se juega (checkpoint); lo anterior cuenta como pasado.
function LineaGuia:construir(ruta, desde: number?)
	local d0 = desde or 0
	self:_soltarTodo()
	self.ruta = ruta or { tramos = {}, giros = {} }
	self.estado = {} -- índice de giro -> "pendiente" | "acierto" | "fallo" | "pasado"
	for i, g in ipairs(self.ruta.giros) do
		self.estado[i] = g.t < d0 and "pasado" or "pendiente"
	end
	self.sigTramo, self.sigMarca = 1, 1
	self.t = d0
	if Config.marca.mostrarInicio and self.ruta.inicio and d0 <= 0 then
		self.marcaInicio = self:_sacarMarca()
		self:_ponerMarca(self.marcaInicio, self.ruta.inicio, Config.imagenes.marcaInicio, false)
	end
	self:actualizar(d0)
end

----------------------------------------------------------------------
-- 3. Pools
----------------------------------------------------------------------
function LineaGuia:_sacarTramo()
	local p = table.remove(self.poolTramos)
	if not p then
		p = parte("Tramo", self.carpeta)
		local tex = Instance.new("Texture")
		tex.Face = Enum.NormalId.Top
		tex.Texture = Config.imagenes.trazo
		tex.Transparency = Config.trazo.transparencia
		tex.Parent = p
	end
	p.Parent = self.carpeta
	return p
end

function LineaGuia:_soltarTramo(p)
	p.Parent = nil
	table.insert(self.poolTramos, p)
end

function LineaGuia:_sacarMarca()
	local p = table.remove(self.poolMarcas)
	if not p then
		p = parte("Marca", self.carpeta)
		local d = Instance.new("Decal")
		d.Face = Enum.NormalId.Top
		d.Parent = p
		if Config.etiqueta.usar then
			local bb = Instance.new("BillboardGui")
			bb.Name = "Etiqueta"
			bb.Size = UDim2.fromScale(Config.etiqueta.tamano.X, Config.etiqueta.tamano.Y)
			bb.StudsOffsetWorldSpace = Vector3.new(0, Config.etiqueta.altura, 0)
			bb.LightInfluence = 0
			bb.MaxDistance = Config.etiqueta.distanciaMax
			bb.Adornee = p
			bb.Parent = p
			local img = Instance.new("ImageLabel")
			img.Name = "Imagen"
			img.BackgroundTransparency = 1
			img.AnchorPoint = Vector2.new(0.5, 1)
			img.Position = UDim2.fromScale(0.5, 1)
			img.Size = UDim2.fromScale(1, 1)
			img.Parent = bb
			local esc = Instance.new("UIScale")
			esc.Parent = img
		end
	end
	p.Parent = self.carpeta
	return p
end

function LineaGuia:_soltarMarca(p)
	p.Parent = nil
	table.insert(self.poolMarcas, p)
end

function LineaGuia:_ponerMarca(p, giro, imagen, conEtiqueta)
	local L = Config.marca.lado
	p.Size = Vector3.new(L, 0.05, L)
	local d = giro.dir or Vector3.new(1, 0, 0)
	local pos = Vector3.new(giro.pos.X, giro.y + Config.marca.sobreSuelo, giro.pos.Z)
	p.CFrame = CFrame.lookAt(pos, pos + d)
	local decal = p:FindFirstChildOfClass("Decal")
	if decal then
		decal.Texture = imagen
		decal.Transparency = Config.marca.transparencia
		decal.Color3 = self:_tinte()
	end
	local bb = p:FindFirstChild("Etiqueta")
	if bb then
		bb.Enabled = conEtiqueta
		local img = bb:FindFirstChild("Imagen")
		img.Image = Config.etiqueta.estilo == "dedo" and Config.imagenes.etiquetaDedo or Config.imagenes.etiqueta
		img.ImageTransparency = 0
		img.UIScale.Scale = 1
	end
end

function LineaGuia:_soltarTodo()
	for _, v in pairs(self.vivas) do
		self:_soltarMarca(v)
	end
	for _, v in pairs(self.tramosVivos) do
		self:_soltarTramo(v)
	end
	if self.marcaInicio then
		self:_soltarMarca(self.marcaInicio)
		self.marcaInicio = nil
	end
	self.vivas, self.tramosVivos = {}, {}
end

----------------------------------------------------------------------
-- 4. Cada frame: sacar lo que entra por delante, quitar lo que ya pasó, fallos por tarde
----------------------------------------------------------------------
function LineaGuia:actualizar(t: number)
	if not self.ruta or not self.activa then
		return
	end
	self.t = t
	local A = Config.adelante
	local tramos, giros = self.ruta.tramos, self.ruta.giros

	-- tramos que entran
	while self.sigTramo <= #tramos and tramos[self.sigTramo].t0 <= t + A.segundos do
		local i = self.sigTramo
		self.sigTramo += 1
		local tr = tramos[i]
		if tr.t1 + Config.trazo.ocultarTras > t and self:_contar(self.tramosVivos) < A.maxTramos then
			self:_ponerTramo(i, tr)
		elseif tr.t1 + Config.trazo.ocultarTras > t then
			self.sigTramo -= 1 -- sin hueco en el pool: se intenta el frame siguiente
			break
		end
	end
	-- tramos que salen
	for i, p in pairs(self.tramosVivos) do
		if tramos[i].t1 + Config.trazo.ocultarTras < t then
			self.tramosVivos[i] = nil
			self:_soltarTramo(p)
		end
	end

	-- recuadros que entran
	while self.sigMarca <= #giros and giros[self.sigMarca].t <= t + A.segundos do
		if self:_contar(self.vivas) >= math.min(A.maxMarcas, Config.marca.visibles) then
			break -- solo los N próximos giros
		end
		local i = self.sigMarca
		self.sigMarca += 1
		local g = giros[i]
		if self.estado[i] == "pendiente" and g.t + Config.marca.ocultarTras > t then
			local p = self:_sacarMarca()
			self:_ponerMarca(p, g, self:_img("normal"), self.etiquetas)
			local d = p:FindFirstChildOfClass("Decal")
			if d and Config.marca.aparecer > 0 then
				d.Transparency = 1
				tw(d, Config.marca.aparecer, { Transparency = Config.marca.transparencia })
			end
			self.vivas[i] = p
		end
	end
	-- nadie tocó a tiempo: fallo "tarde"
	local ventana = Config.juez.ventana
	for i, _ in pairs(self.vivas) do
		if self.estado[i] == "pendiente" and t > giros[i].t + ventana then
			self:_fallo(i, "tarde")
		end
	end
	-- el trazo se apaga a lo lejos (por tiempo que falta para llegar a cada tramo)
	local T = Config.trazo
	for i, p in pairs(self.tramosVivos) do
		local falta = math.max(0, tramos[i].t0 - t)
		local k = math.clamp((falta - T.desvanecerDe) / math.max(0.01, T.desvanecerA - T.desvanecerDe), 0, 1)
		local tex = p:FindFirstChildOfClass("Texture")
		if tex then
			tex.Transparency = T.transparencia + (T.transparenciaLejos - T.transparencia) * k
		end
	end
	-- TOCA solo sobre el giro siguiente
	if self.etiquetas and Config.etiqueta.soloLaSiguiente then
		local sig = nil
		for i = 1, #giros do
			if self.estado[i] == "pendiente" then
				sig = i
				break
			end
		end
		for i, p in pairs(self.vivas) do
			local bb = p:FindFirstChild("Etiqueta")
			if bb then
				bb.Enabled = (i == sig)
			end
		end
	end
	-- la salida se va cuando arranca
	if self.marcaInicio and t > 0.6 then
		local p = self.marcaInicio
		self.marcaInicio = nil
		local d = p:FindFirstChildOfClass("Decal")
		if d then
			tw(d, 0.4, { Transparency = 1 })
		end
		task.delay(0.45, function()
			self:_soltarMarca(p)
		end)
	end
end

function LineaGuia:_contar(t)
	local n = 0
	for _ in pairs(t) do
		n += 1
	end
	return n
end

function LineaGuia:_ponerTramo(i, tr)
	local p = self:_sacarTramo()
	local largo = (tr.b - tr.a).Magnitude
	local centro = (tr.a + tr.b) / 2
	local pos = Vector3.new(centro.X, tr.y + Config.trazo.sobreSuelo, centro.Z)
	-- La Part mide (largo, alto, ancho) con su X a lo largo del tramo.
	p.Size = Vector3.new(largo, 0.05, Config.trazo.ancho)
	p.CFrame = CFrame.lookAt(pos, pos + tr.dir) * CFrame.Angles(0, math.rad(90), 0)
	local tex = p:FindFirstChildOfClass("Texture")
	if tex then
		tex.Color3 = self:_tinte()
		local U, V = Config.trazo.periodo, Config.trazo.ancho
		if Config.trazo.intercambiarUV then
			U, V = V, U
		end
		tex.StudsPerTileU, tex.StudsPerTileV = U, V
		-- Que el primer guion empiece justo en la esquina (y no a medias).
		tex.OffsetStudsU, tex.OffsetStudsV = 0, 0
	end
	self.tramosVivos[i] = p
end

----------------------------------------------------------------------
-- 5. Toques: acierto / fallo
----------------------------------------------------------------------

--[[
	Avisa a la guía de que el jugador giró. `punto` es el `turn` nuevo de la simulación del jugador
	(play.s.path), o al menos { t = segundo }. Devuelve "perfecto" | "bien" | nil (no había recuadro cerca).
]]
function LineaGuia:alGirar(punto)
	if not self.ruta then
		return nil
	end
	local t = punto.t or self.t
	local mejor, mejorDt = nil, math.huge
	for i, g in ipairs(self.ruta.giros) do
		if self.estado[i] == "pendiente" then
			local dt = math.abs(t - g.t)
			if dt < mejorDt then
				mejor, mejorDt = i, dt
			end
			if g.t > t + Config.juez.ventana then
				break
			end
		end
	end
	if not mejor or mejorDt > Config.juez.ventana then
		-- Toque sin recuadro: si el siguiente estaba cerca, es "pronto".
		if mejor and self.ruta.giros[mejor].t > t and mejorDt <= Config.juez.ventana * 2.5 then
			self:_fallo(mejor, "pronto")
		end
		return nil
	end
	-- los anteriores que nadie tocó ya son fallo
	for i = 1, mejor - 1 do
		if self.estado[i] == "pendiente" then
			self:_fallo(i, "tarde")
		end
	end
	local calidad = mejorDt <= Config.juez.perfecto and "perfecto" or "bien"
	self:_acierto(mejor, calidad)
	return calidad
end

-- Equivalente a llamar alGirar por cada `turn` de jugador nuevo en `path` desde `desde` (devuelve el nuevo índice).
function LineaGuia:sincronizar(path, desde: number): number
	for k = desde + 1, #path do
		local p = path[k]
		if p.kind == "turn" and p.source == "tap" then
			self:alGirar(p)
		end
	end
	return #path
end

function LineaGuia:_posGiro(i)
	local g = self.ruta.giros[i]
	return Vector3.new(g.pos.X, g.y + Config.marca.sobreSuelo, g.pos.Z)
end

function LineaGuia:_acierto(i, calidad)
	self.estado[i] = "acierto"
	local p = self.vivas[i]
	local A = Config.acierto
	local color = calidad == "perfecto" and A.colorPerfecto or A.colorBien
	local pos = self:_posGiro(i)
	if p then
		self.vivas[i] = nil
		local d = p:FindFirstChildOfClass("Decal")
		if d then
			d.Texture = self:_img("acierto")
			d.Color3 = Color3.new(1, 1, 1)
			d.Transparency = 0
			tw(d, A.duracion, { Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		end
		local L = Config.marca.lado * A.escala
		tw(p, A.duracion, { Size = Vector3.new(L, 0.05, L) }, Enum.EasingStyle.Back)
		local bb = p:FindFirstChild("Etiqueta")
		if bb and bb.Enabled then
			local img = bb.Imagen
			tw(img.UIScale, 0.16, { Scale = 1.25 }, Enum.EasingStyle.Back)
			tw(img, A.duracion, { ImageTransparency = 1 })
		end
		task.delay(A.duracion + 0.05, function()
			self:_soltarMarca(p)
		end)
	end
	-- onda en el suelo
	local an = table.remove(self.poolAnillos)
	if not an then
		an = parte("Anillo", nil)
		local d = Instance.new("Decal")
		d.Face = Enum.NormalId.Top
		d.Texture = Config.imagenes.anillo
		d.Parent = an
	end
	an.Size = Vector3.new(A.anilloDe, 0.05, A.anilloDe)
	an.CFrame = CFrame.new(pos + Vector3.new(0, 0.02, 0))
	an.Parent = self.carpeta
	local ad = an:FindFirstChildOfClass("Decal")
	ad.Transparency = 1 - A.anilloOpacidad
	ad.Color3 = color
	an.Parent = A.anilloOpacidad > 0 and self.carpeta or nil
	tw(an, A.anilloDuracion, { Size = Vector3.new(A.anilloA, 0.05, A.anilloA) })
	tw(ad, A.anilloDuracion, { Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	task.delay(A.anilloDuracion + 0.05, function()
		an.Parent = nil
		table.insert(self.poolAnillos, an)
	end)
	-- partículas (emisores compartidos)
	self.ancla.CFrame = CFrame.new(pos + Vector3.new(0, 1.6, 0))
	if A.destello then
		self.eDestello.Color = ColorSequence.new(color)
		self.eDestello:Emit(1)
	end
	local n = calidad == "perfecto" and 1 or 0.6
	self.eChispas.Color = ColorSequence.new(color)
	if A.chispas > 0 then
		self.eChispas:Emit(math.max(1, math.floor(A.chispas * n)))
	end
	if A.motas > 0 then
		self.eMotas:Emit(math.floor(A.motas * n))
	end
	if A.fragmentos > 0 then
		self.eFragmentos:Emit(A.fragmentos)
	end
	if self.sonido then
		self.sonido.PlaybackSpeed = calidad == "perfecto" and 1.12 or 1
		self.sonido:Play()
	end
end

function LineaGuia:_fallo(i, como)
	if self.estado[i] ~= "pendiente" then
		return
	end
	self.estado[i] = "fallo"
	local p = self.vivas[i]
	local F = Config.fallo
	if p then
		self.vivas[i] = nil
		local d = p:FindFirstChildOfClass("Decal")
		if d then
			d.Texture = self:_img("fallo")
			d.Color3 = Color3.new(1, 1, 1)
			tw(d, F.duracion, { Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		end
		if F.sacudida > 0 then
			local base = p.CFrame
			task.spawn(function()
				for k = 1, 5 do
					local a = (k % 2 == 0 and -1 or 1) * F.sacudida * (1 - k / 6)
					p.CFrame = base * CFrame.new(a, 0, 0)
					task.wait(0.035)
				end
				p.CFrame = base
			end)
		end
		local bb = p:FindFirstChild("Etiqueta")
		if bb and bb.Enabled then
			if F.etiquetas then
				bb.Imagen.Image = como == "pronto" and Config.imagenes.etiquetaPronto or Config.imagenes.etiquetaTarde
			end
			tw(bb.Imagen, F.duracion, { ImageTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		end
		task.delay(F.duracion + 0.05, function()
			self:_soltarMarca(p)
		end)
	end
	if F.humo > 0 then
		self.ancla.CFrame = CFrame.new(self:_posGiro(i) + Vector3.new(0, 0.6, 0))
		self.eHumo:Emit(F.humo)
	end
end

----------------------------------------------------------------------
-- 6. Encender / apagar, continuar, destruir
----------------------------------------------------------------------
function LineaGuia:setActiva(activa: boolean)
	self.activa = activa
	self.carpeta.Parent = activa and self.padre or nil
	if activa and self.ruta then
		self:reiniciar(self.t)
	end
end

-- Al continuar desde un checkpoint (o reintentar con t = 0): lo anterior a `desde` cuenta como pasado.
function LineaGuia:reiniciar(desde: number)
	if self.ruta then
		self:construir(self.ruta, desde)
	end
end

function LineaGuia:destruir()
	self.ruta = nil
	self.carpeta:Destroy()
end

return LineaGuia
