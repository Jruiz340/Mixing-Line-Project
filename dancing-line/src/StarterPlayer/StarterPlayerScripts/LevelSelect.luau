--[[
	LevelSelect — la pantalla de NIVELES (lo que sale al darle a JUGAR).

	Rehecha el 04/11/2026 ("mejora totalmente la interfaz de niveles; nada de
	prototipos: algo profesional"). Lo aprendido del informe de Grok: cada
	nivel se presenta como una MAQUETA de su mundo sobre una isla, con su
	nombre, su historia en una frase, lo que dura, su ritmo, su dificultad y
	lo que llevas recogido (los diez diamantes y las tres coronas). Con el
	estilo del juego (cabaña: nogal, crema y latón; nada infantil):

	  - A la izquierda, la maqueta 3D del nivel girando despacio sobre una
	    isla de tierra con su peana de nogal y filete de latón; debajo, la
	    TIRA de niveles (con "Próximamente" mientras haya pocos).
	  - A la derecha, la FICHA: "NIVEL 1 · mundo", el nombre con letra de
	    libro (Merriweather), la frase del nivel, Dificultad / Duración /
	    Ritmo, tu mejor marca con su barra, diamantes y coronas, el récord y
	    los créditos de la música. Abajo, JUGAR (latón) y Guía y Línea.

	Es un módulo aparte (no vive en LineClient, que está en el tope de
	locales) y no sabe nada del juego: todo lo que necesita se lo pasa quien
	lo arma (ctx). Así también se puede armar en Studio sin darle a Probar
	para verlo.

	ctx:
	  UI            el módulo UI
	  levels()      la lista de ids que se ve (en orden)
	  index()       el elegido (1..n);  setIndex(i)
	  progressOf(id)  { done, best (0..1), diamonds, crowns }
	  bestRun(id)   la mejor corrida: tabla { name, userId, accuracy },
	                false (nadie) o nil (aún no se sabe: la pide y llama a
	                refresh cuando llegue)
	  authorOf(id)  el autor (niveles de la comunidad) o nil
	  worldLabel(worldId)  el nombre del mundo
	  onTheme(theme)  se llama al cambiar de nivel (tiñe el fondo y la UI)
	  isActive()    si la pantalla está a la vista (teclas y mando)
	  onPlay()      jugar el elegido (Enter / A)
	  faceFor(userId, imageLabel)  pone la cara de alguien
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local Chart = require(Modules:WaitForChild("Chart"))
local Config = require(Modules:WaitForChild("Config"))
local LevelData = require(Modules:WaitForChild("LevelData"))
local PathBuilder = require(Modules:WaitForChild("PathBuilder"))
local Stage = require(Modules:WaitForChild("Stage"))
local Theme = require(Modules:WaitForChild("Theme"))
local World = require(Modules:WaitForChild("World"))
-- (13/11/2026) Las PORTADAS: una isla ilustrada por mundo (ver LevelCovers).
local LevelCovers = require(Modules:WaitForChild("LevelCovers"))
-- (14/11/2026, H4) el mapa de las Pistas: qué niveles van en cada una y
-- cuáles están abiertas
local Pistas = require(Modules:WaitForChild("Pistas"))

local LevelSelect = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

-- La paleta propia de esta pantalla (cabaña de noche): no sale del tema
-- del nivel, salvo el acento (la línea) y el tono del fondo.
local INK = rgb(242, 234, 216)
local INK_SOFT = rgb(206, 194, 172)
local INK_DIM = rgb(150, 140, 124)
local BRASS = rgb(217, 164, 65)
local BRASS_DIM = rgb(120, 96, 56)
local WALNUT = rgb(74, 50, 34)
local WALNUT_D = rgb(52, 36, 26)
-- (fase 9, 13/11/2026) nogal de noche, no carbón: como todo el menú
local CARD = rgb(44, 30, 22)

local SERIF = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold)
local SERIF_ITALIC = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Regular, Enum.FontStyle.Italic)
-- (14/11/2026) el paquete ui-juego del dueño: panel principal y botones
local UISkin = require(script.Parent:WaitForChild("UISkin"))
-- el margen del panel principal alrededor del lienzo
local FRAME_M = 34

-- El lienzo: tamaño fijo que se escala entero (cabe en móvil y en PC).
local W, H = 1200, 600

local function frame(parent, props)
	local f = Instance.new("Frame")
	f.Name = props.name or "Frame"
	f.BorderSizePixel = 0
	f.BackgroundColor3 = props.color or Color3.new(0, 0, 0)
	f.BackgroundTransparency = props.transparency or 0
	f.Size = props.size or UDim2.new(1, 0, 1, 0)
	f.Position = props.pos or UDim2.new()
	f.AnchorPoint = props.anchor or Vector2.new()
	if props.z then
		f.ZIndex = props.z
	end
	f.Parent = parent
	if props.radius then
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, props.radius)
		c.Parent = f
	end
	return f
end

local function text(parent, props)
	local l = Instance.new("TextLabel")
	l.Name = props.name or "Text"
	l.BackgroundTransparency = 1
	l.Size = props.size or UDim2.new(1, 0, 0, 20)
	l.Position = props.pos or UDim2.new()
	l.AnchorPoint = props.anchor or Vector2.new()
	if props.face then
		l.FontFace = props.face
	else
		l.Font = props.font or Enum.Font.GothamBold
	end
	l.TextSize = props.textSize or 14
	l.TextColor3 = props.color or INK
	l.TextXAlignment = props.align or Enum.TextXAlignment.Left
	l.TextYAlignment = props.valign or Enum.TextYAlignment.Center
	l.TextWrapped = props.wrap == true
	l.Text = props.text or ""
	l.RichText = props.rich == true
	if props.z then
		l.ZIndex = props.z
	end
	l.Parent = parent
	return l
end

local function stroke(parent, color, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness or 1
	s.Transparency = transparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function tween(obj, seconds, goal, style)
	local t = TweenService:Create(obj, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal)
	t:Play()
	return t
end

-- Un icono propio (Icons) o, si no está, el texto tal cual.
local function icon(parent, name, size, pos, anchor, color)
	local Icons = nil
	pcall(function()
		Icons = require(Modules:WaitForChild("Icons"))
	end)
	if Icons then
		local img = Icons.image(parent, name, { size = size, pos = pos, anchor = anchor })
		if color then
			img.ImageColor3 = color
		end
		return img
	end
	return text(parent, { text = name, size = size, pos = pos, anchor = anchor, color = color, align = Enum.TextXAlignment.Center })
end

----------------------------------------------------------------------
-- La maqueta
----------------------------------------------------------------------

local DIORAMA_PARTS = 900

local function dataPosition(obj)
	if typeof(obj) ~= "table" then
		return nil
	end
	if typeof(obj.p) == "table" then
		return Vector3.new(obj.p[1] or 0, obj.p[2] or 0, obj.p[3] or 0)
	end
	local first = typeof(obj.parts) == "table" and obj.parts[1]
	if typeof(first) == "table" and typeof(first.p) == "table" then
		return Vector3.new(first.p[1] or 0, first.p[2] or 0, first.p[3] or 0)
	end
	return nil
end

-- La salida de un nivel: dónde y hacia dónde.
local function startOf(scene)
	for _, obj in ipairs((scene and scene.objects) or {}) do
		if typeof(obj) == "table" and typeof(obj.a) == "table" and obj.a.Start == true then
			local at = dataPosition(obj)
			local yaw = math.rad(typeof(obj.r) == "table" and obj.r[2] or 0)
			local look = Vector3.new(-math.sin(yaw), 0, -math.cos(yaw))
			local dir = math.abs(look.X) > math.abs(look.Z) and Vector3.new(look.X > 0 and 1 or -1, 0, 0)
				or Vector3.new(0, 0, look.Z > 0 and 1 or -1)
			local half = (typeof(obj.s) == "table" and tonumber(obj.s[2]) or 2) / 2
			return at, dir, half
		end
	end
	return nil
end

--[[
	Arma la maqueta de un nivel dentro de un ViewportFrame: lo que hay en su
	PORTADA (level.cover = { x, z, radius }: el sitio que eligió quien lo
	hizo) o, si no tiene, alrededor de la salida. Sobre una ISLA de tierra
	con su borde de roca (como una maqueta de verdad, no piezas flotando),
	los diamantes y coronas de esa zona, y un trozo de línea en la salida.
	Devuelve el centro y el radio para la cámara.
]]
function LevelSelect.buildDiorama(viewport, levelId)
	for _, child in ipairs(viewport:GetChildren()) do
		if not child:IsA("Camera") then
			child:Destroy()
		end
	end
	local lvl = Chart.getLevel(levelId)
	local theme = Theme.get(lvl)
	-- Si su mundo tiene PORTADA, la portada (no un trozo del nivel).
	local cover = LevelCovers.build(viewport, lvl, theme)
	if cover then
		return cover.center, cover.radius, cover
	end
	local scene = typeof(lvl.scene) == "table" and lvl.scene or nil
	local at, dir, half = startOf(scene)
	at = at or Vector3.zero
	dir = dir or Vector3.new(1, 0, 0)
	local floorTop = at.Y - (half or 0)
	local center, radius
	if typeof(lvl.cover) == "table" and tonumber(lvl.cover.x) then
		center = Vector3.new(lvl.cover.x, 0, lvl.cover.z or 0)
		radius = math.clamp(tonumber(lvl.cover.radius) or 60, 30, 120)
	else
		center = Vector3.new(at.X, 0, at.Z) + dir * 20
		radius = 60
	end
	local function near(p)
		return p and math.abs(p.X - center.X) <= radius and math.abs(p.Z - center.Z) <= radius
	end
	local diamonds, crowns = {}, {}
	local count = 0
	for _, obj in ipairs((scene and scene.objects) or {}) do
		if count >= DIORAMA_PARTS then
			break
		end
		local p = dataPosition(obj)
		if near(p) and p.Y > floorTop - 30 and p.Y < floorTop + 40 then
			local attrs = typeof(obj.a) == "table" and obj.a or nil
			if attrs and attrs.Diamond == true then
				table.insert(diamonds, { x = p.X, y = p.Y, z = p.Z })
			elseif attrs and attrs.Crown == true then
				table.insert(crowns, { x = p.X, y = p.Y, z = p.Z })
			elseif not Stage.isMarkerData(attrs) and obj.n ~= "Terreno" then
				local built = LevelData.buildObject(obj, viewport)
				count += typeof(obj.parts) == "table" and #obj.parts or 1
				-- Lo que flota muy alto (farolillos, estrellas) no cabe en la isla.
				if built and built:IsA("BasePart") and built.Position.Y > floorTop + 40 then
					built:Destroy()
				end
			end
		end
	end
	pcall(function()
		PathBuilder.buildDiamonds(viewport, diamonds, theme, 0)
		PathBuilder.buildCrowns(viewport, crowns, 0)
	end)
	-- LA ISLA: el suelo del nivel en un cuadrado con las esquinas en
	-- escalón, y debajo dos capas de tierra y roca que se estrechan.
	local ground = theme.ground or rgb(80, 100, 70)
	local function slab(size, y, color, material)
		local p = Instance.new("Part")
		p.Anchored = true
		p.Material = material or Enum.Material.SmoothPlastic
		p.Color = color
		p.Size = size
		p.Position = Vector3.new(center.X, y, center.Z)
		p.Parent = viewport
		return p
	end
	local side = radius * 2 + 4
	slab(Vector3.new(side, 2, side * 0.86), floorTop - 2, ground, Enum.Material.Grass)
	slab(Vector3.new(side * 0.86, 2, side), floorTop - 2, ground, Enum.Material.Grass)
	slab(Vector3.new(side * 0.92, 7, side * 0.8), floorTop - 6.5, ground:Lerp(rgb(70, 52, 38), 0.65), Enum.Material.Ground)
	slab(Vector3.new(side * 0.8, 7, side * 0.92), floorTop - 6.5, ground:Lerp(rgb(70, 52, 38), 0.65), Enum.Material.Ground)
	slab(Vector3.new(side * 0.7, 9, side * 0.6), floorTop - 14, rgb(96, 90, 84), Enum.Material.Slate)
	slab(Vector3.new(side * 0.6, 9, side * 0.7), floorTop - 14, rgb(96, 90, 84), Enum.Material.Slate)
	-- Un trozo de línea en la salida, del color del nivel (si se ve).
	if near(at) then
		local sample = Instance.new("Part")
		sample.Anchored = true
		sample.Material = Enum.Material.SmoothPlastic
		sample.Color = theme.trail
		local length = 14
		sample.Size = math.abs(dir.X) > 0.5 and Vector3.new(length, Config.lineHeight, Config.lineWidth) or Vector3.new(Config.lineWidth, Config.lineHeight, length)
		local mid = Vector3.new(at.X, 0, at.Z) + dir * (length / 2)
		sample.Position = Vector3.new(mid.X, floorTop + Config.lineHeight / 2, mid.Z)
		sample.Parent = viewport
	end
	return Vector3.new(center.X, floorTop - 4, center.Z), radius
end

----------------------------------------------------------------------
-- La pantalla
----------------------------------------------------------------------

function LevelSelect.build(parent, ctx)
	local UI = ctx.UI
	local api = {}

	local canvas = frame(parent, { name = "LevelSelect", size = UDim2.new(0, W, 0, H), pos = UDim2.new(0.5, 0, 0.5, 0), anchor = Vector2.new(0.5, 0.5), transparency = 1 })
	local scale = Instance.new("UIScale")
	scale.Parent = canvas
	function api.fit()
		local room = parent.AbsoluteSize
		if room.X > 0 and room.Y > 0 then
			scale.Scale = math.clamp(math.min(room.X / (W + 2 * FRAME_M), room.Y / (H + 2 * FRAME_M)), 0.3, 1.25)
		end
	end
	parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(api.fit)
	api.canvas = canvas

	------------------------------------------------------------------
	-- Izquierda: la maqueta en su peana
	------------------------------------------------------------------
	local stageArea = frame(canvas, { name = "Stage", size = UDim2.new(0, 720, 0, 460), transparency = 1 })
	-- Un halo cálido detrás, como luz de farol sobre la maqueta.
	local halo = frame(stageArea, { name = "Halo", size = UDim2.new(0, 620, 0, 340), pos = UDim2.new(0.5, 0, 0, 176), anchor = Vector2.new(0.5, 0.5), color = rgb(255, 214, 150), transparency = 0.94, radius = 170 })
	do
		local g = Instance.new("UIGradient")
		g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.15), NumberSequenceKeypoint.new(1, 1) })
		g.Parent = halo
	end
	-- La peana: losa de nogal, filete de latón y base, con su sombra.
	local plinthShadow = frame(stageArea, { name = "PlinthShadow", size = UDim2.new(0, 470, 0, 30), pos = UDim2.new(0.5, 0, 0, 372), anchor = Vector2.new(0.5, 0.5), transparency = 0.8, radius = 15 })
	plinthShadow.ZIndex = 1
	local plinth = frame(stageArea, { name = "Plinth", size = UDim2.new(0, 440, 0, 16), pos = UDim2.new(0.5, 0, 0, 344), anchor = Vector2.new(0.5, 0), color = WALNUT, radius = 4 })
	plinth.ZIndex = 2
	frame(plinth, { name = "Brass", size = UDim2.new(1, 8, 0, 3), pos = UDim2.new(0.5, 0, 0, -2), anchor = Vector2.new(0.5, 0), color = BRASS, radius = 2 }).ZIndex = 3
	frame(plinth, { name = "Base", size = UDim2.new(1, -40, 0, 12), pos = UDim2.new(0.5, 0, 1, 0), anchor = Vector2.new(0.5, 0), color = WALNUT_D, radius = 3 }).ZIndex = 2

	-- EL CUADRO DE LA PORTADA (13/11/2026): el cielo del nivel en degradado,
	-- con marco de latón; la isla flota dentro. Solo con portada: los
	-- niveles sin ella (comunidad) siguen con su maqueta sobre la peana.
	-- (14/11/2026, H4: un poco más baja, para que quepa el Pentagrama debajo)
	local coverFrame = frame(stageArea, { name = "Cover", size = UDim2.new(0, 640, 0, 360), pos = UDim2.new(0.5, 0, 0, 2), anchor = Vector2.new(0.5, 0), color = rgb(255, 255, 255), radius = 22 })
	coverFrame.Visible = false
	coverFrame.ZIndex = 2
	stroke(coverFrame, BRASS, 2.5, 0)
	local coverSky = Instance.new("UIGradient")
	coverSky.Rotation = 90
	coverSky.Parent = coverFrame
	-- un velo abajo, para que la isla "flote" sobre bruma
	local coverMist = frame(coverFrame, { name = "Mist", size = UDim2.new(1, 0, 0.45, 0), pos = UDim2.new(0, 0, 0.55, 0), color = rgb(255, 255, 255), radius = 22 })
	coverMist.ZIndex = 2
	do
		local g = Instance.new("UIGradient")
		g.Rotation = 90
		g.Transparency = NumberSequence.new(1, 0.55)
		g.Parent = coverMist
	end

	local viewport = Instance.new("ViewportFrame")
	viewport.Name = "Diorama"
	viewport.BackgroundTransparency = 1
	viewport.Size = UDim2.new(0, 720, 0, 430)
	viewport.Position = UDim2.new(0, 0, 0, -6)
	viewport.Ambient = rgb(150, 146, 150)
	viewport.LightColor = rgb(255, 240, 220)
	viewport.LightDirection = Vector3.new(-1, -1.6, -0.5)
	viewport.ZIndex = 4
	viewport.Parent = stageArea
	local vcam = Instance.new("Camera")
	vcam.FieldOfView = 34
	vcam.Parent = viewport
	viewport.CurrentCamera = vcam
	api.diorama = viewport
	local dioCenter, dioRadius = Vector3.zero, 60
	local coverInfo = nil
	-- Con portada: el cuadro con el cielo, el visor encajado en él y sin
	-- peana; sin ella, como antes.
	local function applyCover(info)
		coverInfo = info
		local on = info ~= nil
		coverFrame.Visible = on
		halo.Visible = not on
		plinth.Visible = not on
		plinthShadow.Visible = not on
		if on then
			coverSky.Color = ColorSequence.new(info.sky.top, info.sky.bottom)
			coverMist.BackgroundColor3 = info.sky.bottom:Lerp(Color3.new(1, 1, 1), 0.35)
			viewport.AnchorPoint = Vector2.new(0.5, 0)
			viewport.Position = UDim2.new(0.5, 0, 0, 4)
			viewport.Size = UDim2.new(0, 632, 0, 354)
			viewport.Ambient = rgb(178, 170, 178)
			viewport.LightColor = rgb(255, 244, 228)
			viewport.LightDirection = Vector3.new(-0.7, -1.2, 0.4)
		else
			viewport.AnchorPoint = Vector2.new(0, 0)
			viewport.Position = UDim2.new(0, 0, 0, -6)
			viewport.Size = UDim2.new(0, 720, 0, 380)
			viewport.Ambient = rgb(150, 146, 150)
			viewport.LightColor = rgb(255, 240, 220)
			viewport.LightDirection = Vector3.new(-1, -1.6, -0.5)
		end
	end

	-- Flechas (solo si hay más de un nivel).
	local function arrow(label, x, name, delta)
		local b = Instance.new("TextButton")
		b.Name = name
		b.Text = ""
		b.AutoButtonColor = false
		b.Size = UDim2.new(0, 50, 0, 50)
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.Position = UDim2.new(0, x, 0, 186)
		b.BackgroundColor3 = CARD
		b.BackgroundTransparency = 0.2
		b.ZIndex = 6
		b.Parent = stageArea
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(1, 0)
		c.Parent = b
		stroke(b, BRASS, 1.5, 0.35)
		text(b, { text = label, size = UDim2.new(1, 0, 1, 0), textSize = 28, font = Enum.Font.GothamBold, color = BRASS, align = Enum.TextXAlignment.Center, z = 7 })
		UI.juice(b, { hover = 1.1, press = 0.92 })
		b.MouseButton1Click:Connect(function()
			UI.click()
			api.select(delta)
		end)
		return b
	end
	local prev = arrow("‹", 30, "Prev", -1)
	local nextB = arrow("›", 690, "Next", 1)

	-- La TIRA de niveles.
	local strip = frame(canvas, { name = "Strip", size = UDim2.new(0, 720, 0, 88), pos = UDim2.new(0, 0, 0, 370), transparency = 1 })
	local stripList = Instance.new("UIListLayout")
	stripList.FillDirection = Enum.FillDirection.Horizontal
	stripList.HorizontalAlignment = Enum.HorizontalAlignment.Center
	stripList.VerticalAlignment = Enum.VerticalAlignment.Center
	stripList.Padding = UDim.new(0, 12)
	stripList.SortOrder = Enum.SortOrder.LayoutOrder
	stripList.Parent = strip

	--[[
		(14/11/2026, fase H4) EL PENTAGRAMA: las siete Pistas en fila sobre un
		hilo, debajo de la tira. Tocar una enseña sus niveles. Cerrada: gris
		con candado (la ficha dice qué falta y deja abrirla con notas o con el
		Fast Pass); sin niveles todavía: "Pronto". "Más": todos los niveles
		(los de la comunidad y los de prueba).
	]]
	local pistaBar = frame(canvas, { name = "Pentagrama", size = UDim2.new(0, 720, 0, 44), pos = UDim2.new(0, 0, 0, 466), transparency = 1 })
	frame(pistaBar, { name = "Hilo", size = UDim2.new(1, -40, 0, 2), pos = UDim2.new(0.5, 0, 0.5, 0), anchor = Vector2.new(0.5, 0.5), color = BRASS, transparency = 0.55 })
	-- (las fichas en su propia caja: el hilo no cuenta en la fila)
	local pistaChips = frame(pistaBar, { name = "Chips", size = UDim2.new(1, 0, 1, 0), transparency = 1 })
	local pistaList = Instance.new("UIListLayout")
	pistaList.FillDirection = Enum.FillDirection.Horizontal
	pistaList.HorizontalAlignment = Enum.HorizontalAlignment.Center
	pistaList.VerticalAlignment = Enum.VerticalAlignment.Center
	pistaList.Padding = UDim.new(0, 6)
	pistaList.SortOrder = Enum.SortOrder.LayoutOrder
	pistaList.Parent = pistaChips
	local function shortName(p)
		return (p.name:gsub("^El ", ""):gsub("^La ", ""):gsub(" de Otoño", ""))
	end
	local function pistaChip(order, p)
		local current = ctx.pista and ctx.pista() or nil
		local selected = (p and p.id or nil) == current
		local open = p == nil or (ctx.pistaOpen and ctx.pistaOpen(p.id))
		local ready = p == nil or Pistas.ready(p)
		local b = Instance.new("TextButton")
		b.Name = p and p.id or "Mas"
		b.Text = ""
		b.AutoButtonColor = false
		b.LayoutOrder = order
		b.Size = UDim2.new(0, p and 86 or 58, 0, 38)
		b.BackgroundColor3 = selected and rgb(74, 50, 34) or (open and ready and CARD or rgb(34, 26, 22))
		b.BackgroundTransparency = selected and 0 or 0.1
		b.Parent = pistaChips
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(1, 0)
		c.Parent = b
		stroke(b, selected and BRASS or BRASS_DIM, selected and 2 or 1, selected and 0 or 0.4)
		if p then
			-- el punto de su color (gris si está cerrada o sin niveles)
			frame(b, { name = "Dot", size = UDim2.new(0, 10, 0, 10), pos = UDim2.new(0, 10, 0.5, 0), anchor = Vector2.new(0, 0.5),
				color = (open and ready) and p.color or rgb(110, 104, 98), radius = 5 })
		end
		local label = p and shortName(p) or "Más"
		if p and not ready then
			label ..= " · pronto"
		end
		text(b, { text = label, textSize = 13, font = Enum.Font.GothamBold, color = (open and ready) and INK or INK_DIM,
			size = UDim2.new(1, p and -26 or -10, 1, 0), pos = UDim2.new(0, p and 22 or 5, 0, 0), align = Enum.TextXAlignment.Center })
		if p and ready and not open then
			icon(b, "lock", UDim2.new(0, 12, 0, 12), UDim2.new(1, -8, 0.5, 0), Vector2.new(1, 0.5), INK_DIM)
		end
		UI.juice(b, { hover = 1.06, press = 0.94 })
		b.MouseButton1Click:Connect(function()
			UI.click()
			if ctx.setPista then
				ctx.setPista(p and p.id or nil)
				ctx.setIndex(1)
				api.refresh()
			end
		end)
	end
	local function refreshPistas()
		for _, child in ipairs(pistaChips:GetChildren()) do
			if child:IsA("TextButton") then
				child:Destroy()
			end
		end
		for i, p in ipairs(Pistas.LIST) do
			pistaChip(i, p)
		end
		pistaChip(99, nil)
	end

	------------------------------------------------------------------
	-- Derecha: la ficha
	------------------------------------------------------------------
	local card = frame(canvas, { name = "Card", size = UDim2.new(0, 450, 0, 600), pos = UDim2.new(1, 0, 0, 0), anchor = Vector2.new(1, 0), color = CARD, transparency = 0.12, radius = 18 })
	stroke(card, BRASS, 1.5, 0.3)
	do
		local g = Instance.new("UIGradient")
		g.Rotation = 90
		g.Color = ColorSequence.new(rgb(255, 236, 214), rgb(170, 150, 136))
		g.Parent = card
	end
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 30)
	pad.PaddingRight = UDim.new(0, 30)
	pad.PaddingTop = UDim.new(0, 26)
	pad.PaddingBottom = UDim.new(0, 24)
	pad.Parent = card
	-- (las piezas de la ficha van colocadas a mano: y en px desde arriba)
	local kicker = text(card, { name = "Kicker", rich = true, textSize = 13, font = Enum.Font.GothamBold, color = BRASS, size = UDim2.new(1, 0, 0, 18), pos = UDim2.new(0, 0, 0, 0) })
	local title = text(card, { name = "Title", face = SERIF, textSize = 42, color = INK, size = UDim2.new(1, 0, 0, 56), pos = UDim2.new(0, 0, 0, 22) })
	title.TextScaled = false
	title.TextTruncate = Enum.TextTruncate.AtEnd
	local subtitle = text(card, { name = "Subtitle", face = SERIF_ITALIC, textSize = 15, color = INK_SOFT, wrap = true, size = UDim2.new(1, 0, 0, 40), pos = UDim2.new(0, 0, 0, 80), valign = Enum.TextYAlignment.Top })
	local rule = frame(card, { name = "Rule", size = UDim2.new(1, 0, 0, 1), pos = UDim2.new(0, 0, 0, 130), color = BRASS, transparency = 0.2 })
	do
		local g = Instance.new("UIGradient")
		g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.7, 0.4), NumberSequenceKeypoint.new(1, 1) })
		g.Parent = rule
	end

	-- Las tres cifras.
	local stats = frame(card, { name = "Stats", size = UDim2.new(1, 0, 0, 62), pos = UDim2.new(0, 0, 0, 146), transparency = 1 })
	local function stat(i, label)
		local cell = frame(stats, { name = label, size = UDim2.new(1 / 3, -8, 1, 0), pos = UDim2.new((i - 1) / 3, (i - 1) * 4, 0, 0), color = rgb(255, 255, 255), transparency = 0.95, radius = 10 })
		text(cell, { text = label, textSize = 10, font = Enum.Font.GothamBold, color = INK_DIM, size = UDim2.new(1, -20, 0, 14), pos = UDim2.new(0, 10, 0, 9) })
		local value = text(cell, { name = "Value", textSize = 20, font = Enum.Font.GothamBlack, color = INK, size = UDim2.new(1, -20, 0, 26), pos = UDim2.new(0, 10, 0, 26) })
		return cell, value
	end
	local diffCell, diffValue = stat(1, "DIFICULTAD")
	diffValue.Visible = false
	local starRow = frame(diffCell, { name = "Stars", size = UDim2.new(1, -20, 0, 18), pos = UDim2.new(0, 10, 0, 30), transparency = 1 })
	local stars = {}
	for i = 1, 5 do
		local s = icon(starRow, "star", UDim2.new(0, 19, 0, 19), UDim2.new(0, (i - 1) * 22, 0.5, 0), Vector2.new(0, 0.5))
		stars[i] = s
	end
	local _, lengthValue = stat(2, "DURACIÓN")
	local _, bpmValue = stat(3, "RITMO")

	-- Tu mejor marca.
	local bestLabel = text(card, { text = "TU MEJOR MARCA", textSize = 10, font = Enum.Font.GothamBold, color = INK_DIM, size = UDim2.new(0.6, 0, 0, 14), pos = UDim2.new(0, 0, 0, 226) })
	local bestPct = text(card, { name = "Pct", textSize = 13, font = Enum.Font.GothamBlack, color = INK, align = Enum.TextXAlignment.Right, size = UDim2.new(0.4, 0, 0, 14), pos = UDim2.new(0.6, 0, 0, 226) })
	local track = frame(card, { name = "Track", size = UDim2.new(1, 0, 0, 8), pos = UDim2.new(0, 0, 0, 246), color = rgb(255, 255, 255), transparency = 0.9, radius = 4 })
	local fill = frame(track, { name = "Fill", size = UDim2.new(0, 0, 1, 0), color = rgb(232, 87, 74), radius = 4 })
	local state = text(card, { name = "State", textSize = 12, font = Enum.Font.GothamBold, color = INK_SOFT, size = UDim2.new(1, 0, 0, 16), pos = UDim2.new(0, 0, 0, 260) })
	local _ = bestLabel

	-- Lo recogido: diamantes y coronas.
	local loot = frame(card, { name = "Loot", size = UDim2.new(1, 0, 0, 46), pos = UDim2.new(0, 0, 0, 290), color = rgb(255, 255, 255), transparency = 0.95, radius = 10 })
	icon(loot, "diamond", UDim2.new(0, 24, 0, 24), UDim2.new(0, 14, 0.5, 0), Vector2.new(0, 0.5), rgb(236, 186, 92))
	local gemText = text(loot, { name = "Gems", textSize = 18, font = Enum.Font.GothamBlack, color = INK, size = UDim2.new(0, 120, 1, 0), pos = UDim2.new(0, 46, 0, 0), rich = true })
	local crownIcons = {}
	for i = 1, 3 do
		crownIcons[i] = icon(loot, "crown", UDim2.new(0, 26, 0, 26), UDim2.new(1, -14 - (3 - i) * 32, 0.5, 0), Vector2.new(1, 0.5))
	end

	-- El récord: quién dejó la mejor corrida.
	local recordRow = frame(card, { name = "Record", size = UDim2.new(1, 0, 0, 30), pos = UDim2.new(0, 0, 0, 350), transparency = 1 })
	local face = Instance.new("ImageLabel")
	face.Name = "Face"
	face.BackgroundColor3 = rgb(60, 54, 50)
	face.Size = UDim2.new(0, 28, 0, 28)
	face.Position = UDim2.new(0, 0, 0.5, 0)
	face.AnchorPoint = Vector2.new(0, 0.5)
	face.Parent = recordRow
	do
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(1, 0)
		c.Parent = face
		stroke(face, BRASS, 1, 0.4)
	end
	local recordText = text(recordRow, { name = "RecordText", textSize = 13, font = Enum.Font.GothamMedium, color = INK_SOFT, size = UDim2.new(1, -38, 1, 0), pos = UDim2.new(0, 38, 0, 0), rich = true })
	recordText.TextTruncate = Enum.TextTruncate.AtEnd

	local credits = text(card, { name = "Credits", textSize = 11, font = Enum.Font.GothamMedium, color = INK_DIM, wrap = true, size = UDim2.new(1, 0, 0, 30), pos = UDim2.new(0, 0, 0, 388), valign = Enum.TextYAlignment.Top })

	-- Los botones: JUGAR (latón) y, debajo, Guía y Línea.
	local play = UI.tile(card, {
		name = "Play", text = "JUGAR", tint = "butter", layout = "row",
		width = UDim2.new(1, 0, 0, 68), radius = 16, textSize = 28, pulse = true, hoverScale = 1.03,
	})
	play.Position = UDim2.new(0, 0, 1, -128)
	--[[
		(H4) PISTA CERRADA: tapa JUGAR y dice qué falta; deja abrirla con
		notas (Pistas.NOTES_PRICE) o con el Fast Pass (si ya se vende).
		Abrirla solo deja jugar antes: los guardianes y los récords se ganan
		jugando.
	]]
	local lock = frame(card, { name = "Locked", size = UDim2.new(1, 0, 0, 128), pos = UDim2.new(0, 0, 1, -128), color = rgb(30, 22, 18), transparency = 0.05, radius = 16 })
	lock.Visible = false
	lock.ZIndex = 8
	stroke(lock, BRASS_DIM, 1, 0.2)
	local lockWhy = text(lock, { name = "Why", textSize = 14, font = Enum.Font.GothamBold, color = INK, wrap = true, size = UDim2.new(1, -24, 0, 40), pos = UDim2.new(0, 12, 0, 8), align = Enum.TextXAlignment.Center, z = 9 })
	local lockNote = text(lock, { name = "Note", textSize = 11, font = Enum.Font.GothamMedium, color = INK_DIM, wrap = true, size = UDim2.new(1, -24, 0, 16), pos = UDim2.new(0, 12, 0, 46), align = Enum.TextXAlignment.Center, z = 9 })
	local function lockButton(name, x, color, onClick)
		local b = Instance.new("TextButton")
		b.Name = name
		b.Text = ""
		b.AutoButtonColor = false
		b.Size = UDim2.new(0.5, -18, 0, 46)
		b.Position = UDim2.new(x, x == 0 and 12 or 6, 1, -56)
		b.BackgroundColor3 = color
		b.ZIndex = 9
		b.Parent = lock
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 12)
		c.Parent = b
		stroke(b, BRASS, 1, 0.3)
		local l = text(b, { name = "Label", textSize = 15, font = Enum.Font.GothamBlack, color = INK, size = UDim2.new(1, -10, 1, 0), pos = UDim2.new(0, 5, 0, 0), align = Enum.TextXAlignment.Center, z = 10 })
		UI.juice(b, { hover = 1.04, press = 0.95 })
		b.MouseButton1Click:Connect(function()
			UI.click()
			onClick()
		end)
		return b, l
	end
	local buyNotes, buyNotesLabel = lockButton("BuyNotas", 0, rgb(112, 80, 40), function()
		local p = ctx.pista and Pistas.byId(ctx.pista())
		if p and ctx.buyPista then
			local result = ctx.buyPista(p.id)
			if result and result.ok then
				lockNote.Text = "¡Abierta! Ya puedes jugar sus niveles."
				api.refresh()
			else
				lockNote.Text = (result and result.why) or "No se pudo."
				UI.pop(lock, 0.97)
			end
		end
	end)
	local buyPass, buyPassLabel = lockButton("FastPass", 0.5, rgb(64, 96, 56), function()
		local fast = Config.fastPass or {}
		if (fast.siguiente or 0) == 0 or not ctx.fastPass then
			lockNote.Text = "El Fast Pass llega muy pronto."
			return
		end
		ctx.fastPass("siguiente")
	end)
	local _ = buyNotes, buyPass
	api.locked = false
	local function applyLock(id)
		local pid = ctx.pista and ctx.pista() or nil
		local p = pid and Pistas.byId(pid) or Pistas.pistaOfLevel(id or "")
		local open, why = true, nil
		if p and ctx.pistaOpen then
			open, why = ctx.pistaOpen(p.id)
		end
		api.locked = not open
		lock.Visible = not open
		play.Visible = open
		if not open then
			local fast = Config.fastPass or {}
			lockWhy.Text = (why or "Esta Pista está cerrada") .. "."
			lockNote.Text = "O ábrela ya (solo deja jugarla antes; los guardianes se liberan jugando)."
			buyNotesLabel.Text = string.format("♪ %s", tostring(Pistas.NOTES_PRICE):reverse():gsub("(%d%d%d)", "%1."):reverse():gsub("^%.", ""))
			buyPassLabel.Text = (fast.siguiente or 0) ~= 0 and string.format("Fast Pass R$ %d", fast.siguientePrice or 149) or "Fast Pass · pronto"
		end
	end
	local guide = UI.tile(card, {
		name = "Guide", icon = "🧭", text = "Guía: no", tint = "walnut", layout = "row",
		width = UDim2.new(0.5, -6, 0, 50), radius = 14, textSize = 17, iconSize = 20, shine = false,
	})
	guide.Position = UDim2.new(0, 0, 1, -50)
	local line = UI.tile(card, {
		name = "Line", icon = "🎨", text = "Línea", tint = "walnut", layout = "row",
		width = UDim2.new(0.5, -6, 0, 50), radius = 14, textSize = 17, iconSize = 20, shine = false,
	})
	line.Position = UDim2.new(0.5, 6, 1, -50)
	api.playButton, api.guideButton, api.lineButton = play, guide, line
	-- (14/11/2026) con las piezas del paquete: JUGAR es EL botón dorado de
	-- la pantalla; Guía y Línea, fantasmas con su icono de línea.
	UISkin.skinTile(play, "primario", "jugar")
	UISkin.skinTile(guide, "fantasma", "guia")
	UISkin.skinTile(line, "fantasma", "linea")
	do
		local panel = UISkin.image(canvas, "panel_principal", { name = "PanelFrame", z = 0, inset = -FRAME_M })
		panel.Active = false
	end

	------------------------------------------------------------------
	-- Rellenar
	------------------------------------------------------------------
	local function stripCard(order, id, selected, n)
		local b = Instance.new("TextButton")
		b.Name = id or "Soon"
		b.Text = ""
		b.AutoButtonColor = false
		b.LayoutOrder = order
		b.Size = UDim2.new(0, 168, 0, 78)
		b.BackgroundColor3 = selected and rgb(74, 50, 34) or CARD
		b.BackgroundTransparency = selected and 0.05 or 0.25
		b.Parent = strip
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 12)
		c.Parent = b
		stroke(b, selected and BRASS or BRASS_DIM, selected and 2 or 1, selected and 0 or 0.5)
		if id then
			local lvl = Chart.getLevel(id)
			text(b, { text = string.format("%02d", n), textSize = 24, font = Enum.Font.GothamBlack, color = selected and BRASS or INK_DIM, size = UDim2.new(0, 44, 1, 0), pos = UDim2.new(0, 12, 0, 0) })
			-- (en Gotham: a 14 px la serifa no se leía)
			local name = text(b, { text = lvl.name or id, textSize = 14, font = Enum.Font.GothamBold, color = INK, wrap = true, size = UDim2.new(1, -66, 0, 36), pos = UDim2.new(0, 58, 0, 12), valign = Enum.TextYAlignment.Top })
			name.TextTruncate = Enum.TextTruncate.AtEnd
			local entry = ctx.progressOf(id)
			local status = entry.done and "Completado" or (entry.best > 0 and string.format("%d %%", math.floor(entry.best * 100)) or "Nuevo")
			text(b, { text = status, textSize = 11, font = Enum.Font.GothamBold, color = entry.done and rgb(150, 200, 150) or INK_DIM, size = UDim2.new(1, -66, 0, 14), pos = UDim2.new(0, 58, 1, -22) })
			UI.juice(b, { hover = 1.05, press = 0.95 })
			b.MouseButton1Click:Connect(function()
				local list = ctx.levels()
				for i, other in ipairs(list) do
					if other == id then
						UI.click()
						api.select(i - ctx.index())
					end
				end
			end)
		else
			icon(b, "lock", UDim2.new(0, 22, 0, 22), UDim2.new(0, 30, 0.5, 0), Vector2.new(0.5, 0.5), INK_DIM)
			text(b, { text = "Próximamente", face = SERIF_ITALIC, textSize = 14, color = INK_DIM, size = UDim2.new(1, -60, 0, 20), pos = UDim2.new(0, 52, 0.5, -16) })
			text(b, { text = "Más niveles en camino", textSize = 10, font = Enum.Font.GothamMedium, color = INK_DIM, size = UDim2.new(1, -60, 0, 14), pos = UDim2.new(0, 52, 0.5, 4) })
		end
		return b
	end

	local function refreshStrip()
		for _, child in ipairs(strip:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		local list = ctx.levels()
		local sel = ctx.index()
		-- Se ven hasta 4: el elegido y los de alrededor.
		local first = math.clamp(sel - 1, 1, math.max(1, #list - 3))
		local shownCount = 0
		for i = first, math.min(#list, first + 3) do
			stripCard(i, list[i], i == sel, i)
			shownCount += 1
		end
		if shownCount < 3 then
			stripCard(99, nil, false)
		end
	end

	local function difficultyOf(lvl, seconds)
		local d = tonumber(lvl.difficulty)
		if d then
			return math.clamp(math.floor(d + 0.5), 1, 5)
		end
		local taps = lvl.solution and #lvl.solution or nil
		local perMinute = (seconds and taps) and taps / math.max(seconds / 60, 0.1) or nil
		if not perMinute then
			return 0
		end
		return perMinute < 40 and 1 or perMinute < 60 and 2 or perMinute < 85 and 3 or perMinute < 110 and 4 or 5
	end

	function api.refresh()
		local list = ctx.levels()
		local sel = ctx.index()
		local id = list[sel]
		prev.Visible = #list > 1
		nextB.Visible = #list > 1
		refreshStrip()
		refreshPistas()
		if not id then
			-- (H4) una Pista sin niveles todavía
			local p = ctx.pista and ctx.pista() and Pistas.byId(ctx.pista())
			title.Text = p and p.name or "Sin niveles"
			subtitle.Text = p and ("Toca " .. p.part .. ". Se está despertando: muy pronto tendrá sus niveles.") or ""
			kicker.Text = p and string.format("PISTA %d", p.n) or ""
			-- (sin niveles no hay nada que abrir ni que jugar)
			lock.Visible = false
			api.locked = true
			play.Visible = false
			return
		end
		local lvl = Chart.getLevel(id)
		local theme = Theme.get(lvl)
		if ctx.onTheme then
			ctx.onTheme(theme)
		end
		fill.BackgroundColor3 = theme.trail
		local author = ctx.authorOf and ctx.authorOf(id)
		local worldId = lvl.world or lvl.theme
		local worldName = ctx.worldLabel and ctx.worldLabel(worldId) or nil
		kicker.Text = author and string.format("COMUNIDAD  <font color=\"#9c8c7c\">·  de %s</font>", author)
			or string.format("NIVEL %d%s", sel, worldName and string.format("  <font color=\"#9c8c7c\">·  %s</font>", string.upper(worldName)) or "")
		title.Text = lvl.name or id
		subtitle.Text = lvl.subtitle or ""
		local seconds = World.lengthOf(lvl)
		lengthValue.Text = seconds and string.format("%d:%02d", math.floor(seconds / 60), math.floor(seconds % 60)) or "—"
		bpmValue.Text = lvl.bpm and string.format("%d BPM", math.floor(lvl.bpm + 0.5)) or "—"
		local diff = difficultyOf(lvl, seconds)
		for i, s in ipairs(stars) do
			if s:IsA("ImageLabel") then
				s.ImageColor3 = i <= diff and BRASS or rgb(80, 72, 64)
			end
		end
		-- Lo tuyo.
		local entry = ctx.progressOf(id)
		local total = 0
		for _, obj in ipairs((typeof(lvl.scene) == "table" and lvl.scene.objects) or {}) do
			if typeof(obj) == "table" and typeof(obj.a) == "table" and obj.a.Diamond == true then
				total += 1
			end
		end
		local pct = entry.done and 1 or math.clamp(entry.best or 0, 0, 1)
		bestPct.Text = string.format("%d %%", math.floor(pct * 100 + 0.5))
		fill.Size = UDim2.new(0, 0, 1, 0)
		tween(fill, 0.6, { Size = UDim2.new(pct, 0, 1, 0) })
		if entry.done and total > 0 and entry.diamonds >= total and (entry.crowns or 0) >= 3 then
			state.Text = "Perfecto: todo recogido"
			state.TextColor3 = BRASS
		elseif entry.done then
			state.Text = "Completado"
			state.TextColor3 = rgb(150, 200, 150)
		elseif pct > 0 then
			state.Text = "Aún sin completar"
			state.TextColor3 = INK_SOFT
		else
			state.Text = "Todavía no lo has jugado"
			state.TextColor3 = INK_DIM
		end
		gemText.Text = string.format("%d <font color=\"#9c8c7c\" size=\"14\">/ %d</font>", entry.diamonds or 0, total)
		for i, c in ipairs(crownIcons) do
			if c:IsA("ImageLabel") then
				local got = (entry.crowns or 0) >= i
				c.ImageColor3 = got and rgb(255, 205, 90) or rgb(80, 72, 64)
				c.ImageTransparency = got and 0 or 0.2
			end
		end
		-- El récord.
		local run = ctx.bestRun and ctx.bestRun(id)
		if run then
			recordText.Text = string.format("Récord: <b>%s</b>  <font color=\"#9c8c7c\">·  %.0f ms de precisión</font>", run.name, (run.accuracy or 0) * 1000)
			if ctx.faceFor then
				ctx.faceFor(run.userId, face)
			end
			face.Visible = true
		elseif run == false then
			recordText.Text = "Nadie lo ha completado todavía. ¿Serás el primero?"
			face.Visible = false
		else
			recordText.Text = ""
			face.Visible = false
		end
		credits.Text = lvl.credits or ""
		applyLock(id)
		-- La maqueta (o la portada).
		local info
		dioCenter, dioRadius, info = LevelSelect.buildDiorama(viewport, id)
		applyCover(info)
		-- Entrada suave de la ficha.
		title.TextTransparency = 1
		subtitle.TextTransparency = 1
		tween(title, 0.35, { TextTransparency = 0 })
		tween(subtitle, 0.5, { TextTransparency = 0 })
	end

	function api.buildDiorama(id)
		local info
		dioCenter, dioRadius, info = LevelSelect.buildDiorama(viewport, id)
		applyCover(info)
	end

	function api.select(delta)
		local list = ctx.levels()
		if #list == 0 then
			return
		end
		local i = ((ctx.index() - 1 + delta) % #list) + 1
		ctx.setIndex(i)
		api.refresh()
		UI.pop(viewport, 1.05)
	end

	-- La maqueta gira despacio, un poco desde arriba.
	RunService.RenderStepped:Connect(function()
		if not canvas.Visible or not parent.Visible then
			return
		end
		if coverInfo then
			-- La portada no gira: está compuesta desde un sitio. Se mece.
			local yaw = coverInfo.yaw + math.sin(os.clock() * 0.35) * 0.1
			local r = dioRadius * 2.4
			local eye = dioCenter + Vector3.new(math.cos(yaw) * r, r * 0.5, math.sin(yaw) * r)
			vcam.CFrame = CFrame.lookAt(eye, dioCenter + Vector3.new(0, 3 + math.sin(os.clock() * 0.6) * 0.4, 0))
			return
		end
		local angle = os.clock() * 0.18 + 0.6
		local r = dioRadius * 2.75
		local eye = dioCenter + Vector3.new(math.cos(angle) * r, r * 0.58, math.sin(angle) * r)
		vcam.CFrame = CFrame.lookAt(eye, dioCenter + Vector3.new(0, 6, 0))
	end)

	-- Teclado y mando: ← → cambian de nivel; Enter / A juega.
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed or not (ctx.isActive and ctx.isActive()) then
			return
		end
		local k = input.KeyCode
		if k == Enum.KeyCode.Left or k == Enum.KeyCode.DPadLeft then
			api.select(-1)
		elseif k == Enum.KeyCode.Right or k == Enum.KeyCode.DPadRight then
			api.select(1)
		elseif (k == Enum.KeyCode.Return or k == Enum.KeyCode.ButtonA) and ctx.onPlay and not api.locked then
			ctx.onPlay()
		end
	end)

	api.fit()
	return api
end

return LevelSelect
