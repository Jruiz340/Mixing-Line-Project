--[[
	SkinShop — la tienda de diseños, rehecha el 03/11/2026

	"Rediseña toda la tienda: muchísimo mejor, más interactiva, grande,
	detallada, mejor menú, previsualización, interfaz". Con la llegada de los
	36 PERSONAJES 3D (LineSkins), la tienda pasa a ser un escaparate:

	  ┌ TIENDA ·························· ♪ notas · 🏷 Títulos · ✕ ┐
	  │ ⭐ Destacados │ 🔎 buscar · ordenar   │   LA VITRINA          │
	  │ 🧸 Personajes │ [temas: 🐾 🧑 🌸 🐉…]  │   (3D, gira, corre,   │
	  │ 〰 Líneas     │ ┌───┐┌───┐┌───┐       │    se le prueba un    │
	  │ ✨ Estelas    │ │ 3D││ 3D││ 3D│ ...   │    giro y un choque)  │
	  │ 🎩 Adornos    │ └───┘└───┘└───┘       │   rareza · nombre     │
	  │ 💎 Especiales │                       │   descripción         │
	  │ 🎒 Lo mío     │                       │   ♪ precio  [Comprar] │
	  │ PUESTO AHORA  │                       │                       │
	  └───────────────┴───────────────────────┴───────────────────────┘

	- Menú lateral con lo que hay en cada sección y cuánto tienes.
	- Fichas grandes: los personajes 3D salen en 3D en su ficha (y corren
	  al pasar el ratón por encima); líneas, estelas y adornos con su
	  muestra. Borde y franja del color de su rareza; ✓ si lo llevas.
	- Buscador (sin tildes ni mayúsculas) y orden por rareza, precio o nombre.
	- LA VITRINA: el personaje sobre un pedestal con su línea detrás. Se
	  gira arrastrando (ratón o dedo), se acerca con ＋ −, y se le prueba:
	  🏃 correr / 🧍 quieto, ↪ un giro (cada uno reacciona a su manera) y
	  💥 un choque (estalla y vuelve). Las líneas, estelas y adornos se ven
	  corriendo en zigzag, como al jugar (LineLook).
	- Comprar celebra: tarjeta con confeti del color de la rareza.

	Tres modos sobre la misma pantalla (lo pide LineClient):
	  "pick"   antes de jugar: eliges y "Jugar con…" lo pone y empieza.
	  "shop"   la tienda.
	  "logros" la lista de logros.

	ctx (lo da LineClient; la tienda no sabe nada más del juego):
	  UI, Skins, wallet(), stats(), buy(id), equip(id), theme(),
	  achievements(), openTitles()
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local MarketplaceService = game:GetService("MarketplaceService")

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Premium = require(Modules:WaitForChild("Premium"))
local LineLook = require(script.Parent:WaitForChild("LineLook"))

-- Los personajes 3D se cargan la primera vez que se abre la tienda.
local LineSkins = nil
local function lineSkins()
	if not LineSkins then
		LineSkins = require(Modules:WaitForChild("LineSkins"))
	end
	return LineSkins
end

local SkinShop = {}

local W, H = 1280, 720

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

-- La tienda tiene su propia piel: noche violeta de escaparate, con
-- turquesa para lo activo y dorado para los precios. No sigue al tema del
-- nivel: los diseños son lo que tiene que lucir.
local C = {
	bgTop = rgb(34, 24, 72),
	bgBottom = rgb(12, 9, 30),
	panel = rgb(30, 24, 62),
	panel2 = rgb(44, 36, 88),
	card = rgb(40, 32, 80),
	cardHover = rgb(56, 46, 108),
	ink = rgb(248, 245, 255),
	inkSoft = rgb(200, 192, 232),
	inkDim = rgb(146, 138, 186),
	accent = rgb(58, 214, 196),
	accentInk = rgb(8, 30, 34),
	gold = rgb(255, 204, 84),
	good = rgb(108, 226, 150),
	bad = rgb(255, 110, 128),
	robux = rgb(255, 196, 64),
}

local FONT = { display = Enum.Font.FredokaOne, bold = Enum.Font.GothamBold, body = Enum.Font.GothamMedium }

-- El icono de cada estela y cada adorno en su ficha.
local ICONS = {
	sinestela = "—", cinta = "🎀", humo = "💨", chispas = "✨", nieve = "❄️", burbujas = "🫧",
	rayos = "⚡", fuego = "🔥", estelaarcoiris = "🌈", confeti = "🎉", polvo = "🌟", cometa = "☄️",
	sincabeza = "—", cubo = "🧊", nota = "🎵", orbita = "🪐", gema = "💎", estrella = "⭐",
	auriculares = "🎧", gorro = "🥳", alas = "🕊️", halo = "😇", corona = "👑",
	coronadiamante = "💎", pez = "🐟", sinfigura = "🚫",
}

local CATS = {
	{ id = "destacados", icon = "⭐", label = "Destacados" },
	{ id = "figuras", icon = "🧸", label = "Personajes 3D" },
	{ id = "lineas", icon = "〰️", label = "Líneas" },
	{ id = "estelas", icon = "✨", label = "Estelas" },
	{ id = "cabezas", icon = "🎩", label = "Adornos" },
	{ id = "especiales", icon = "💎", label = "Especiales" },
	{ id = "mio", icon = "🎒", label = "Lo mío" },
}

local THEME_ICON = {
	Animales = "🐾", Personajes = "🧑", Naturaleza = "🌸", ["Fantasía"] = "🐉", ["Sci-Fi"] = "🚀", Abstractas = "🌀",
}

local KIND = {
	line = { icon = "〰️", label = "Línea" },
	trail = { icon = "✨", label = "Estela" },
	head = { icon = "🎩", label = "Adorno" },
	figure = { icon = "🧸", label = "Personaje 3D" },
}

-- Orden de las rarezas, de la más especial a la más común.
local RARITY_ORDER = { legendaria = 1, premium = 2, epica = 3, especial = 4, lago = 5, rara = 6, comun = 7, gratis = 8 }

-- Sin tildes ni mayúsculas, para buscar.
local function plain(text)
	text = string.lower(text or "")
	for from, to in pairs({ ["á"] = "a", ["é"] = "e", ["í"] = "i", ["ó"] = "o", ["ú"] = "u", ["ü"] = "u", ["ñ"] = "n",
		["Á"] = "a", ["É"] = "e", ["Í"] = "i", ["Ó"] = "o", ["Ú"] = "u", ["Ñ"] = "n" }) do
		text = string.gsub(text, from, to)
	end
	return text
end

-- 1500 -> "1.500"
local function thousands(n)
	local s = tostring(math.floor(n or 0))
	local out = string.reverse(s):gsub("(%d%d%d)", "%1."):reverse()
	return (string.gsub(out, "^%.", ""))
end

----------------------------------------------------------------------
-- Piezas de interfaz (con la piel de la tienda)
----------------------------------------------------------------------

local function corner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 12)
	c.Parent = parent
	return c
end

local function stroke(parent, color, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Color = color or C.ink
	s.Thickness = thickness or 1.5
	s.Transparency = transparency or 0.85
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function gradient(parent, from, to, rotation, transparency)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(from, to)
	g.Rotation = rotation or 90
	if transparency then
		g.Transparency = transparency
	end
	g.Parent = parent
	return g
end

local function frame(parent, props)
	local f = Instance.new("Frame")
	f.Name = props.name or "Frame"
	f.BorderSizePixel = 0
	f.Size = props.size or UDim2.new(1, 0, 1, 0)
	f.Position = props.pos or UDim2.new()
	f.AnchorPoint = props.anchor or Vector2.zero
	f.BackgroundColor3 = props.color or C.panel
	f.BackgroundTransparency = props.alpha or 0
	f.LayoutOrder = props.order or 0
	f.Visible = props.visible ~= false
	if props.z then
		f.ZIndex = props.z
	end
	f.Parent = parent
	if props.radius then
		corner(f, props.radius)
	end
	return f
end

local function label(parent, text, props)
	local l = Instance.new("TextLabel")
	l.Name = props.name or "Label"
	l.BackgroundTransparency = 1
	l.BorderSizePixel = 0
	l.Text = text or ""
	l.Font = props.font or FONT.bold
	l.TextSize = props.textSize or 14
	l.TextColor3 = props.color or C.ink
	l.TextXAlignment = Enum.TextXAlignment[props.align or "Center"]
	l.TextYAlignment = Enum.TextYAlignment[props.valign or "Center"]
	l.TextWrapped = props.wrap == true
	l.TextScaled = props.scaled == true
	l.Size = props.size or UDim2.new(1, 0, 0, 20)
	l.Position = props.pos or UDim2.new()
	l.AnchorPoint = props.anchor or Vector2.zero
	l.LayoutOrder = props.order or 0
	l.RichText = props.rich == true
	if props.z then
		l.ZIndex = props.z
	end
	l.Parent = parent
	return l
end

--[[
	Un botón de la tienda: crece un poco al pasar por encima, se hunde al
	pulsar y suena (UI.hover / UI.click). `color`/`hover` de fondo.
]]
local function button(UI, parent, props)
	local b = Instance.new("TextButton")
	b.Name = props.name or "Button"
	b.AutoButtonColor = false
	b.BorderSizePixel = 0
	b.Text = props.text or ""
	b.Font = props.font or FONT.bold
	b.TextSize = props.textSize or 15
	b.TextColor3 = props.ink or C.ink
	b.BackgroundColor3 = props.color or C.panel2
	b.BackgroundTransparency = props.alpha or 0
	b.Size = props.size or UDim2.new(0, 120, 0, 40)
	b.Position = props.pos or UDim2.new()
	b.AnchorPoint = props.anchor or Vector2.zero
	b.LayoutOrder = props.order or 0
	b.TextWrapped = props.wrap == true
	if props.z then
		b.ZIndex = props.z
	end
	b.Parent = parent
	corner(b, props.radius or 12)
	local scale = Instance.new("UIScale")
	scale.Parent = b
	local base, hover = props.color or C.panel2, props.hover or C.cardHover
	local quick = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	b.MouseEnter:Connect(function()
		if b:GetAttribute("Active") ~= true then
			TweenService:Create(b, quick, { BackgroundColor3 = hover }):Play()
		end
		TweenService:Create(scale, quick, { Scale = props.grow or 1.04 }):Play()
		pcall(UI.hover)
	end)
	b.MouseLeave:Connect(function()
		if b:GetAttribute("Active") ~= true then
			TweenService:Create(b, quick, { BackgroundColor3 = b:GetAttribute("Base") or base }):Play()
		end
		TweenService:Create(scale, quick, { Scale = 1 }):Play()
	end)
	b.MouseButton1Down:Connect(function()
		TweenService:Create(scale, quick, { Scale = 0.95 }):Play()
	end)
	b.MouseButton1Up:Connect(function()
		TweenService:Create(scale, quick, { Scale = 1 }):Play()
	end)
	if props.onClick then
		b.MouseButton1Click:Connect(function()
			pcall(UI.click)
			props.onClick()
		end)
	end
	b:SetAttribute("Base", base)
	return b
end

-- Pinta un botón como activo (turquesa) o normal.
local function setActive(b, on, base)
	b:SetAttribute("Active", on == true)
	b.BackgroundColor3 = on and C.accent or (base or b:GetAttribute("Base") or C.panel2)
	b.TextColor3 = on and C.accentInk or C.ink
	for _, d in ipairs(b:GetDescendants()) do
		if d:IsA("TextLabel") and d:GetAttribute("Follow") then
			d.TextColor3 = on and C.accentInk or (d:GetAttribute("Follow") == "dim" and C.inkDim or C.ink)
		end
	end
end

----------------------------------------------------------------------
-- La tienda
----------------------------------------------------------------------

function SkinShop.build(gui, ctx)
	local UI, Skins = ctx.UI, ctx.Skins
	local player = Players.LocalPlayer
	local self: any = {
		mode = "shop", cat = "destacados", theme = nil, query = "", sort = "rareza",
		selected = nil, onPlay = nil, onClose = nil,
	}

	local overlay = frame(gui, { name = "SkinShop", color = C.bgBottom, visible = false, z = 20 })
	gradient(overlay, C.bgTop, C.bgBottom, 90)
	-- Dos manchas de luz que respiran detrás de todo.
	local glows = {}
	for i, spec in ipairs({ { 0.18, 0.2, rgb(150, 90, 255) }, { 0.85, 0.75, rgb(58, 214, 196) } }) do
		local g = frame(overlay, { name = "Glow" .. i, size = UDim2.new(0, 700, 0, 700), pos = UDim2.new(spec[1], 0, spec[2], 0), anchor = Vector2.new(0.5, 0.5), color = spec[3], alpha = 0.86, radius = 350 })
		glows[i] = g
	end

	local canvas = frame(overlay, { name = "Canvas", size = UDim2.new(0, W, 0, H), pos = UDim2.new(0.5, 0, 0.5, 0), anchor = Vector2.new(0.5, 0.5), alpha = 1 })
	local canvasScale = Instance.new("UIScale")
	canvasScale.Parent = canvas
	local function fit()
		local size = overlay.AbsoluteSize
		if size.X > 0 then
			canvasScale.Scale = math.clamp(math.min(size.X / W, size.Y / H), 0.4, 1.6)
		end
	end
	overlay:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)

	local function owns(skin)
		return Skins.owns(ctx.wallet(), skin, ctx.stats(), player.UserId)
	end
	local function notas()
		return player:GetAttribute("Notas") or ctx.wallet().notas or 0
	end
	local function worn(kind)
		local slot = Skins.SLOTS[kind]
		return Skins.byId(ctx.wallet()[slot.field]) or Skins.byId(slot.default)
	end
	local function rarityOf(skin)
		return Skins.RARITY[Skins.rarity(skin)] or Skins.RARITY.gratis
	end
	-- El número del GamePass que da un diseño de Robux (0 = no se vende).
	local function passIdFor(skin)
		local pass = Premium.pass(skin.pass or "avatar")
		return pass and pass.id or 0
	end

	-- Lo que se puede hacer con un diseño, y la etiqueta corta de su ficha.
	local function stateOf(skin)
		local wallet, stats = ctx.wallet(), ctx.stats()
		local equipped = wallet[Skins.SLOTS[Skins.kindOf(skin)].field]
		if skin.id == equipped then
			return "equipped", "✓ Puesto"
		elseif skin.unlock and Skins.unlocked(skin, stats) and not wallet.skins[skin.id] then
			return "claim", "¡Reclámalo!"
		elseif owns(skin) then
			return "owned", "Tuyo"
		elseif skin.robux then
			return "robux", string.format("R$ %d", skin.robux)
		elseif skin.unlock then
			return "locked", "🔒 Bloqueado"
		end
		return "price", "♪ " .. thousands(skin.price or 0)
	end

	------------------------------------------------------------------
	-- Arriba: título, notas, títulos y la X
	------------------------------------------------------------------

	local title = label(canvas, "TIENDA", { font = FONT.display, textSize = 44, align = "Left", size = UDim2.new(0, 520, 0, 48), pos = UDim2.new(0, 28, 0, 18) })
	local titleGradient = gradient(title, rgb(255, 255, 255), rgb(200, 180, 255), 90)
	titleGradient.Enabled = true
	local subtitle = label(canvas, "", { font = FONT.bold, textSize = 14, color = C.inkSoft, align = "Left", size = UDim2.new(0, 640, 0, 18), pos = UDim2.new(0, 30, 0, 66) })

	local close = button(UI, canvas, { name = "Close", text = "✕", font = FONT.display, textSize = 26, size = UDim2.new(0, 54, 0, 54), pos = UDim2.new(1, -24, 0, 20), anchor = Vector2.new(1, 0), radius = 27, color = C.panel2, hover = C.bad, grow = 1.08 })

	local notasChip = frame(canvas, { name = "Notas", size = UDim2.new(0, 210, 0, 50), pos = UDim2.new(1, -92, 0, 22), anchor = Vector2.new(1, 0), color = C.panel2, radius = 25 })
	stroke(notasChip, C.gold, 2, 0.35)
	local notasLabel = label(notasChip, "", { font = FONT.display, textSize = 22, color = C.gold, size = UDim2.new(1, 0, 1, 0) })

	if ctx.openTitles then
		button(UI, canvas, {
			name = "Titles", text = "🏷️  Títulos", font = FONT.display, textSize = 18, size = UDim2.new(0, 150, 0, 50),
			pos = UDim2.new(1, -316, 0, 22), anchor = Vector2.new(1, 0), radius = 25, color = rgb(255, 150, 196), hover = rgb(255, 178, 214), ink = rgb(110, 20, 64),
			onClick = function()
				self.close()
				ctx.openTitles()
			end,
		})
	end

	local testerChip = frame(canvas, { name = "Tester", size = UDim2.new(0, 240, 0, 26), pos = UDim2.new(0, 560, 0, 34), color = C.gold, radius = 13, visible = false })
	label(testerChip, "🔓  Cuenta de prueba: todo tuyo", { textSize = 12, color = rgb(70, 50, 10), size = UDim2.new(1, 0, 1, 0) })

	local function refreshNotas()
		notasLabel.Text = "♪  " .. thousands(notas())
	end
	player:GetAttributeChangedSignal("Notas"):Connect(function()
		if overlay.Visible then
			refreshNotas()
		end
	end)

	------------------------------------------------------------------
	-- A la izquierda: el menú y lo que llevas puesto
	------------------------------------------------------------------

	local rail = frame(canvas, { name = "Rail", size = UDim2.new(0, 200, 0, 612), pos = UDim2.new(0, 24, 0, 96), color = C.panel, alpha = 0.15, radius = 22 })
	stroke(rail, C.ink, 1, 0.9)
	local railList = frame(rail, { name = "List", size = UDim2.new(1, -16, 0, 7 * 52), pos = UDim2.new(0, 8, 0, 8), alpha = 1 })
	local railLayout = Instance.new("UIListLayout")
	railLayout.Padding = UDim.new(0, 4)
	railLayout.SortOrder = Enum.SortOrder.LayoutOrder
	railLayout.Parent = railList
	local catButtons, catCounts = {}, {}

	label(rail, "PUESTO AHORA", { textSize = 11, color = C.inkDim, align = "Left", size = UDim2.new(1, -24, 0, 16), pos = UDim2.new(0, 14, 0, 7 * 52 + 22) })
	local wornList = frame(rail, { name = "Worn", size = UDim2.new(1, -16, 0, 4 * 50), pos = UDim2.new(0, 8, 0, 7 * 52 + 42), alpha = 1 })
	local wornLayout = Instance.new("UIListLayout")
	wornLayout.Padding = UDim.new(0, 4)
	wornLayout.SortOrder = Enum.SortOrder.LayoutOrder
	wornLayout.Parent = wornList
	local wornButtons = {}

	------------------------------------------------------------------
	-- En medio: buscar, ordenar, temas y las fichas
	------------------------------------------------------------------

	local middle = frame(canvas, { name = "Middle", size = UDim2.new(0, 528, 0, 612), pos = UDim2.new(0, 236, 0, 96), alpha = 1 })
	local searchBox = Instance.new("TextBox")
	searchBox.Name = "Search"
	searchBox.ClearTextOnFocus = false
	searchBox.Text = ""
	searchBox.PlaceholderText = "🔎  Buscar: dragón, oso, fuego, oro…"
	searchBox.PlaceholderColor3 = C.inkDim
	searchBox.Font = FONT.bold
	searchBox.TextSize = 15
	searchBox.TextColor3 = C.ink
	searchBox.TextXAlignment = Enum.TextXAlignment.Left
	searchBox.BackgroundColor3 = C.panel2
	searchBox.BorderSizePixel = 0
	searchBox.Size = UDim2.new(0, 330, 0, 42)
	searchBox.Parent = middle
	corner(searchBox, 21)
	local searchPad = Instance.new("UIPadding")
	searchPad.PaddingLeft = UDim.new(0, 16)
	searchPad.PaddingRight = UDim.new(0, 16)
	searchPad.Parent = searchBox
	stroke(searchBox, C.ink, 1, 0.85)

	local SORTS = { { "rareza", "Rareza" }, { "precio", "Precio" }, { "nombre", "Nombre" } }
	local sortButton = button(UI, middle, { name = "Sort", text = "", textSize = 14, size = UDim2.new(0, 186, 0, 42), pos = UDim2.new(1, 0, 0, 0), anchor = Vector2.new(1, 0), radius = 21 })

	local themeRow = frame(middle, { name = "Themes", size = UDim2.new(1, 0, 0, 36), pos = UDim2.new(0, 0, 0, 52), alpha = 1, visible = false })
	local themeLayout = Instance.new("UIListLayout")
	themeLayout.FillDirection = Enum.FillDirection.Horizontal
	themeLayout.Padding = UDim.new(0, 6)
	themeLayout.SortOrder = Enum.SortOrder.LayoutOrder
	themeLayout.Parent = themeRow
	local themeButtons = {}

	local content = Instance.new("ScrollingFrame")
	content.Name = "Content"
	content.BackgroundTransparency = 1
	content.BorderSizePixel = 0
	content.ScrollBarThickness = 6
	content.ScrollBarImageColor3 = C.accent
	content.AutomaticCanvasSize = Enum.AutomaticSize.Y
	content.CanvasSize = UDim2.new()
	content.ScrollingDirection = Enum.ScrollingDirection.Y
	content.Parent = middle
	local contentLayout = Instance.new("UIListLayout")
	contentLayout.Padding = UDim.new(0, 12)
	contentLayout.SortOrder = Enum.SortOrder.LayoutOrder
	contentLayout.Parent = content
	local contentPad = Instance.new("UIPadding")
	contentPad.PaddingTop = UDim.new(0, 4)
	contentPad.PaddingBottom = UDim.new(0, 12)
	contentPad.PaddingLeft = UDim.new(0, 2)
	contentPad.PaddingRight = UDim.new(0, 8)
	contentPad.Parent = content

	local emptyLabel = label(middle, "", { textSize = 15, color = C.inkDim, wrap = true, size = UDim2.new(1, -40, 0, 60), pos = UDim2.new(0.5, 0, 0, 160), anchor = Vector2.new(0.5, 0), visible = false })
	emptyLabel.Visible = false

	------------------------------------------------------------------
	-- A la derecha: LA VITRINA
	------------------------------------------------------------------

	local stage = frame(canvas, { name = "Stage", size = UDim2.new(0, 480, 0, 612), pos = UDim2.new(0, 776, 0, 96), color = C.panel, alpha = 0.05, radius = 26 })
	stroke(stage, C.ink, 1.5, 0.85)
	local stageBack = frame(stage, { name = "Back", size = UDim2.new(1, -16, 0, 372), pos = UDim2.new(0, 8, 0, 8), color = rgb(255, 255, 255), radius = 20 })
	gradient(stageBack, rgb(70, 52, 140), rgb(22, 16, 48), 90)
	local viewport = Instance.new("ViewportFrame")
	viewport.Name = "Vitrina"
	viewport.BackgroundTransparency = 1
	viewport.Size = UDim2.new(1, 0, 1, 0)
	viewport.Ambient = rgb(170, 160, 200)
	viewport.LightColor = rgb(255, 250, 240)
	viewport.LightDirection = Vector3.new(-0.6, -1, -0.8)
	viewport.Parent = stageBack
	corner(viewport, 20)
	local world = Instance.new("WorldModel")
	world.Parent = viewport
	local vcam = Instance.new("Camera")
	vcam.FieldOfView = 34
	vcam.Parent = viewport
	viewport.CurrentCamera = vcam

	-- Los controles de la vitrina, sobre ella, abajo.
	local stageControls = frame(stageBack, { name = "Controls", size = UDim2.new(1, -20, 0, 40), pos = UDim2.new(0.5, 0, 1, -10), anchor = Vector2.new(0.5, 1), alpha = 1 })
	local controlsLayout = Instance.new("UIListLayout")
	controlsLayout.FillDirection = Enum.FillDirection.Horizontal
	controlsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	controlsLayout.Padding = UDim.new(0, 6)
	controlsLayout.SortOrder = Enum.SortOrder.LayoutOrder
	controlsLayout.Parent = stageControls
	local function control(text, order, width, hint, onClick)
		local b = button(UI, stageControls, { name = hint, text = text, textSize = 13, size = UDim2.new(0, width, 1, 0), order = order, radius = 20, color = rgb(20, 14, 44), hover = rgb(60, 48, 120), alpha = 0.15, onClick = onClick })
		return b
	end
	local hintLabel = label(stageBack, "Arrastra para girar", { textSize = 11, color = C.inkSoft, size = UDim2.new(0, 200, 0, 16), pos = UDim2.new(0.5, 0, 0, 10), anchor = Vector2.new(0.5, 0) })
	hintLabel.TextTransparency = 0.25

	-- La ficha del diseño elegido, bajo la vitrina.
	local info = frame(stage, { name = "Info", size = UDim2.new(1, -32, 0, 216), pos = UDim2.new(0, 16, 0, 388), alpha = 1 })
	local rarityPill = frame(info, { name = "Rarity", size = UDim2.new(0, 116, 0, 26), color = C.gold, radius = 13 })
	local rarityLabel = label(rarityPill, "", { textSize = 12, color = rgb(255, 255, 255), size = UDim2.new(1, 0, 1, 0) })
	local kindLabel = label(info, "", { textSize = 13, color = C.inkSoft, align = "Left", size = UDim2.new(0, 300, 0, 26), pos = UDim2.new(0, 126, 0, 0) })
	local nameLabel = label(info, "", { font = FONT.display, textSize = 32, align = "Left", size = UDim2.new(1, 0, 0, 38), pos = UDim2.new(0, 0, 0, 32) })
	nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
	local descLabel = label(info, "", { font = FONT.body, textSize = 14, color = C.inkSoft, align = "Left", valign = "Top", wrap = true, size = UDim2.new(1, 0, 0, 40), pos = UDim2.new(0, 0, 0, 74) })
	local priceLabel = label(info, "", { font = FONT.display, textSize = 28, color = C.gold, align = "Left", size = UDim2.new(0, 180, 0, 56), pos = UDim2.new(0, 0, 0, 130) })
	local action = button(UI, info, { name = "Action", text = "", font = FONT.display, textSize = 20, size = UDim2.new(0, 250, 0, 56), pos = UDim2.new(1, 0, 0, 128), anchor = Vector2.new(1, 0), radius = 18, color = C.accent, hover = rgb(120, 238, 222), ink = C.accentInk, grow = 1.05 })
	local secondary = button(UI, info, { name = "Secondary", text = "Quitar", textSize = 13, size = UDim2.new(0, 110, 0, 26), pos = UDim2.new(1, 0, 0, 0), anchor = Vector2.new(1, 0), radius = 13, color = C.panel2 })
	secondary.Visible = false
	local noteLabel = label(info, "", { textSize = 12, color = C.inkSoft, align = "Right", wrap = true, size = UDim2.new(1, 0, 0, 22), pos = UDim2.new(0, 0, 0, 190) })

	------------------------------------------------------------------
	-- La escena del zigzag: líneas, estelas y adornos corriendo
	------------------------------------------------------------------

	local zig = Instance.new("Folder")
	zig.Name = "Zigzag"
	local PATH = { Vector3.new(0, 0, 0), Vector3.new(16, 0, 0), Vector3.new(16, 0, 12), Vector3.new(28, 0, 12), Vector3.new(28, 0, 24), Vector3.new(40, 0, 24) }
	local LINE = 1.2
	local function part(parent, size, cf, color, material)
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide = false
		p.CastShadow = false
		p.Size = size
		p.CFrame = cf
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = parent
		return p
	end
	for i = 1, #PATH - 1 do
		local a, b = PATH[i], PATH[i + 1]
		local mid = (a + b) / 2
		local len = (b - a).Magnitude
		local horizontal = math.abs(b.X - a.X) > 0
		part(zig, horizontal and Vector3.new(len + 3, 1, 3) or Vector3.new(3, 1, len + 3), CFrame.new(mid - Vector3.new(0, 0.5, 0)), rgb(244, 242, 252))
		part(zig, horizontal and Vector3.new(len + 3, 2, 3) or Vector3.new(3, 2, len + 3), CFrame.new(mid - Vector3.new(0, 2, 0)), rgb(124, 110, 220))
	end
	local zigSegments = {}
	for i = 1, #PATH - 1 do
		zigSegments[i] = part(zig, Vector3.new(LINE, LINE, LINE), CFrame.new(PATH[i] + Vector3.new(0, LINE / 2, 0)), rgb(255, 255, 255))
	end
	local zigCenter = Vector3.new(20, 0, 12)

	------------------------------------------------------------------
	-- La escena del pedestal: un personaje 3D
	------------------------------------------------------------------

	local ped = Instance.new("Folder")
	ped.Name = "Pedestal"
	local FIG = 3 -- el ancho de la línea en la vitrina
	local floorY = -FIG / 2
	local disc = part(ped, Vector3.new(0.8, 26, 26), CFrame.new(0, floorY - 0.4, 0) * CFrame.Angles(0, 0, math.rad(90)), rgb(56, 44, 110))
	disc.Shape = Enum.PartType.Cylinder
	local rim = part(ped, Vector3.new(0.5, 27.4, 27.4), CFrame.new(0, floorY - 0.7, 0) * CFrame.Angles(0, 0, math.rad(90)), C.accent, Enum.Material.Neon)
	rim.Shape = Enum.PartType.Cylinder
	local base = part(ped, Vector3.new(3, 30, 30), CFrame.new(0, floorY - 2.4, 0) * CFrame.Angles(0, 0, math.rad(90)), rgb(30, 22, 64))
	base.Shape = Enum.PartType.Cylinder
	-- La línea, solo con "Sin personaje" (un personaje ES la línea: no
	-- lleva línea detrás), y las rayas del suelo que corren hacia atrás.
	local pedLine = part(ped, Vector3.new(FIG, FIG, 11), CFrame.new(0, 0, 6), rgb(255, 255, 255))
	local stripes = {}
	for i = 1, 6 do
		stripes[i] = part(ped, Vector3.new(FIG + 1.4, 0.06, 0.45), CFrame.new(0, floorY + 0.03, -10 + i * 3.4), rgb(255, 255, 255), Enum.Material.Neon)
		stripes[i].Transparency = 0.6
	end

	local view = {
		scene = nil, -- "zig" o "ped"
		look = nil, -- LineLook del zigzag
		figure = nil, -- la instancia LineSkins del pedestal
		figureId = nil,
		yaw = math.rad(205), pitch = math.rad(16), dist = 24,
		dragging = false, lastDrag = nil, autoSpin = true, idleSince = 0,
		running = true, facing = 0, turnSign = 1, loopStart = os.clock(), last = os.clock(),
		stripeShift = 0, crashing = false,
	}

	local runButton = control("🧍 Quieto", 1, 100, "Run", function()
		view.running = not view.running
	end)
	control("↪ Girar", 2, 86, "Turn", function()
		if view.figure then
			view.facing += view.turnSign * math.rad(90)
			pcall(view.figure.notifyTurn, view.figure, view.turnSign)
			view.turnSign = -view.turnSign
		end
	end)
	local crashButton = control("💥 Choque", 3, 96, "Crash", function()
		if view.figure and not view.crashing then
			view.crashing = true
			pcall(view.figure.die, view.figure)
			task.delay(1.7, function()
				if view.figure then
					pcall(view.figure.revive, view.figure)
				end
				view.crashing = false
			end)
		end
	end)
	control("＋", 4, 40, "ZoomIn", function()
		view.dist = math.clamp(view.dist * 0.82, 10, 46)
	end)
	control("－", 5, 40, "ZoomOut", function()
		view.dist = math.clamp(view.dist * 1.2, 10, 46)
	end)

	-- Arrastrar sobre la vitrina gira la cámara (ratón o dedo).
	viewport.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			view.dragging = true
			view.lastDrag = input.Position
			view.autoSpin = false
		end
	end)
	viewport.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseWheel then
			view.dist = math.clamp(view.dist * (input.Position.Z > 0 and 0.88 or 1.14), 10, 46)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if view.dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - (view.lastDrag or input.Position)
			view.lastDrag = input.Position
			view.yaw -= delta.X * 0.012
			view.pitch = math.clamp(view.pitch + delta.Y * 0.008, math.rad(-5), math.rad(60))
			view.idleSince = os.clock()
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if view.dragging then
				view.dragging = false
				view.idleSince = os.clock()
			end
		end
	end)

	local function clearScenes()
		if view.look then
			view.look:destroy()
			view.look = nil
		end
		if view.figure then
			pcall(view.figure.destroy, view.figure)
			view.figure = nil
			view.figureId = nil
		end
		zig.Parent = nil
		ped.Parent = nil
	end

	-- Las líneas, estelas y adornos: la combinación entera, corriendo en zigzag.
	local function showZig(skin)
		clearScenes()
		view.scene = "zig"
		zig.Parent = world
		local kind = Skins.kindOf(skin)
		local function pick(k)
			return kind == k and skin or worn(k)
		end
		local line = pick("line")
		for i, seg in ipairs(zigSegments) do
			Skins.apply(seg, line, ctx.theme(), i)
		end
		view.look = LineLook.new(world, {
			line = line, trail = pick("trail"), head = pick("head"),
			theme = ctx.theme(), viewport = true, scale = LINE / 2.8, lineHeight = LINE,
			runnerTemplate = LineLook.runnerTemplate(player.UserId),
		})
		view.loopStart = os.clock()
		stageControls.Visible = false
		hintLabel.Text = "Así se ve al jugar"
	end

	-- Un personaje 3D, en el pedestal.
	local function showFigure(skin)
		clearScenes()
		view.scene = "ped"
		ped.Parent = world
		view.facing = 0
		view.crashing = false
		view.dist = 24
		view.pitch = math.rad(16)
		stageControls.Visible = true
		hintLabel.Text = "Arrastra para girar · rueda para acercar"
		if not skin.figure then
			-- "Sin personaje": solo la línea.
			pedLine.Color = Skins.lineColor(worn("line"), ctx.theme(), 1)
			pedLine.Material = Enum.Material.SmoothPlastic
			pedLine.Transparency = 0
			return
		end
		local ok, inst = pcall(function()
			return lineSkins().create(skin.figure, { parent = ped, scale = FIG, decor = false, estela = false })
		end)
		pedLine.Transparency = 1
		if ok then
			view.figure = inst
			view.figureId = skin.figure
		else
			warn("[SkinShop] no se pudo armar " .. tostring(skin.figure) .. ": " .. tostring(inst))
		end
	end

	local function stepZig()
		local total = 0
		for i = 1, #PATH - 1 do
			total += (PATH[i + 1] - PATH[i]).Magnitude
		end
		local d = ((os.clock() - view.loopStart) * 12) % (total + 10)
		local acc = 0
		local headAt, headDir = PATH[#PATH], (PATH[#PATH] - PATH[#PATH - 1]).Unit
		for i, seg in ipairs(zigSegments) do
			local a, b = PATH[i], PATH[i + 1]
			local len = (b - a).Magnitude
			local along = math.clamp(d - acc, 0, len)
			local dir = (b - a).Unit
			local p = a + dir * along
			if along <= 0 then
				seg.Size = Vector3.new(0.1, 0.1, 0.1)
				seg.CFrame = CFrame.new(a + Vector3.new(0, -5, 0))
			else
				seg.Size = Vector3.new(LINE, LINE, along + LINE)
				seg.CFrame = CFrame.lookAt((a + p) / 2 + Vector3.new(0, LINE / 2, 0), p + Vector3.new(0, LINE / 2, 0) + dir * 0.01)
			end
			acc += len
			if along > 0 and along < len then
				headAt, headDir = p + dir * (LINE / 2), dir
			end
		end
		if view.look then
			view.look:update(headAt + Vector3.new(0, LINE / 2, 0), headDir, false)
		end
		vcam.CFrame = CFrame.lookAt(zigCenter + Vector3.new(-30, 52, 46), zigCenter)
	end

	local function stepPed(dt)
		-- Gira solo mientras no la toques (y vuelve a girar a los 3 s).
		if not view.dragging and (view.autoSpin or os.clock() - view.idleSince > 3) then
			view.autoSpin = true
			view.yaw += dt * 0.35
		end
		local dir = Vector3.new(-math.sin(view.facing), 0, -math.cos(view.facing))
		local head = CFrame.lookAt(Vector3.zero, dir)
		pedLine.CFrame = head * CFrame.new(0, 0, FIG / 2 + 5.5)
		local speed = view.running and 8 * FIG or 0
		view.stripeShift = (view.stripeShift + dt * (view.running and 10 or 0)) % 3.4
		for i, s in ipairs(stripes) do
			local z = ((i * 3.4 + view.stripeShift) % 20.4) - 10.2
			s.CFrame = head * CFrame.new(0, floorY + 0.03, z)
			s.Transparency = 0.55 + math.abs(z) / 22
		end
		if view.figure then
			pcall(view.figure.update, view.figure, dt, head, { direction = dir, speed = speed })
		end
		local target = Vector3.new(0, FIG * 0.45, 0)
		local offset = Vector3.new(math.sin(view.yaw) * math.cos(view.pitch), math.sin(view.pitch), math.cos(view.yaw) * math.cos(view.pitch)) * view.dist
		vcam.CFrame = CFrame.lookAt(target + offset, target)
		runButton.Text = view.running and "🧍 Quieto" or "🏃 Correr"
		crashButton.Text = view.crashing and "…" or "💥 Choque"
	end

	------------------------------------------------------------------
	-- Las fichas
	------------------------------------------------------------------

	-- Las miniaturas 3D de los personajes: se arman de una en una (cada
	-- una son cientos de piezas) y la que tienes debajo del ratón corre.
	local thumbs = {} -- [id] = { inst, cf, world }
	local thumbQueue = {}
	local hoverThumb = nil

	local function buildThumb(skin, holder)
		if not holder.Parent then
			return
		end
		local vp = Instance.new("ViewportFrame")
		vp.Name = "Thumb3D"
		vp.BackgroundTransparency = 1
		vp.Size = UDim2.new(1, 0, 1, 0)
		vp.Ambient = rgb(185, 178, 210)
		vp.LightColor = rgb(255, 250, 240)
		vp.LightDirection = Vector3.new(-0.5, -1, -0.9)
		vp.Parent = holder
		local wm = Instance.new("WorldModel")
		wm.Parent = vp
		local cam = Instance.new("Camera")
		cam.FieldOfView = 30
		cam.Parent = vp
		vp.CurrentCamera = cam
		local ok, inst = pcall(function()
			return lineSkins().create(skin.figure, { parent = wm, scale = 1, decor = false, estela = false })
		end)
		if not ok then
			vp:Destroy()
			return
		end
		local cf = CFrame.new()
		pcall(inst.update, inst, 1 / 60, cf, { speed = 0 })
		local lo, hi = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
		for _, d in ipairs(wm:GetDescendants()) do
			if d:IsA("BasePart") and d.Transparency < 0.95 then
				local p, s = d.CFrame.Position, d.Size / 2
				local r = math.max(s.X, s.Y, s.Z)
				lo = lo:Min(p - Vector3.new(r, r, r))
				hi = hi:Max(p + Vector3.new(r, r, r))
			end
		end
		local center = (lo.X < math.huge) and (lo + hi) / 2 or Vector3.zero
		local extent = (lo.X < math.huge) and (hi - lo).Magnitude or 2
		cam.CFrame = CFrame.lookAt(center + Vector3.new(0.85, 0.45, -1.4).Unit * extent * 1.15, center)
		thumbs[skin.id] = { inst = inst, cf = cf, vp = vp, rest = 0 }
	end

	-- La muestra de una línea (en L, con su material y sus rayas) o el
	-- icono de la estela / el adorno, con la cinta de sus colores.
	local face = nil
	local function swatch(holder, skin)
		local kind = Skins.kindOf(skin)
		if skin.avatar then
			if face then
				local img = face:Clone()
				img.Size = UDim2.new(0, 84, 0, 84)
				img.Position = UDim2.new(0.5, 0, 0.5, 0)
				img.AnchorPoint = Vector2.new(0.5, 0.5)
				img.Parent = holder
			end
			return
		end
		if kind ~= "line" then
			local icon = label(holder, ICONS[skin.id] or "?", { font = FONT.display, textSize = 54, size = UDim2.new(1, 0, 1, -10) })
			icon.TextTransparency = (ICONS[skin.id] == "—") and 0.5 or 0
			if skin.ribbon then
				local bar = frame(holder, { size = UDim2.new(0.76, 0, 0, 8), pos = UDim2.new(0.12, 0, 1, -16), color = rgb(255, 255, 255), radius = 4 })
				local colors = skin.ribbon.rainbow and Skins.RAINBOW or skin.ribbon.colors
				local keys = {}
				for i, c in ipairs(colors) do
					table.insert(keys, ColorSequenceKeypoint.new((i - 1) / math.max(#colors - 1, 1), c))
				end
				if #keys == 1 then
					table.insert(keys, ColorSequenceKeypoint.new(1, colors[1]))
				end
				local g = Instance.new("UIGradient")
				g.Color = ColorSequence.new(keys)
				g.Transparency = NumberSequence.new(1, 0)
				g.Parent = bar
			end
			return
		end
		local theme = ctx.theme()
		local pieces = {
			{ UDim2.new(0.12, 0, 0.64, 0), UDim2.new(0.44, 0, 0, 18) },
			{ UDim2.new(0.5, 0, 0.16, 0), UDim2.new(0, 18, 0.6, 0) },
			{ UDim2.new(0.5, 0, 0.16, 0), UDim2.new(0.38, 0, 0, 18) },
		}
		for i, p in ipairs(pieces) do
			local f = frame(holder, { pos = p[1], size = p[2], color = Skins.lineColor(skin, theme, i), alpha = math.min(skin.transparency or 0, 0.5), radius = 4 })
			if skin.rainbow then
				local keys = {}
				for k, c in ipairs(Skins.RAINBOW) do
					table.insert(keys, ColorSequenceKeypoint.new((k - 1) / (#Skins.RAINBOW - 1), c))
				end
				local g = Instance.new("UIGradient")
				g.Color = ColorSequence.new(keys)
				g.Parent = f
			elseif skin.neon or skin.glow then
				stroke(f, skin.glow or Skins.lineColor(skin, theme, i), 2.5, 0.35)
			end
		end
	end

	local cards = {}
	local grid = nil
	local choose -- (skin) se define más abajo
	local refresh

	local function makeCard(skin, order)
		local rarity = rarityOf(skin)
		local state, tagText = stateOf(skin)
		local card = button(UI, grid, { name = skin.id, size = UDim2.new(0, 162, 0, 214), order = order, radius = 18, color = C.card, hover = C.cardHover, grow = 1.05 })
		local rareStroke = stroke(card, rarity.color, 2, 0.45)
		rareStroke.Name = "Rarity"
		local pick = stroke(card, C.accent, 3.5, 0)
		pick.Name = "Pick"
		pick.Enabled = self.selected ~= nil and self.selected.id == skin.id
		-- La vitrina de la ficha, del color de su rareza.
		local thumb = frame(card, { name = "Thumb", size = UDim2.new(1, -12, 0, 128), pos = UDim2.new(0, 6, 0, 6), color = rarity.color, alpha = 0.35, radius = 14 })
		gradient(thumb, rgb(255, 255, 255), rgb(120, 110, 170), 90, NumberSequence.new(0.35, 0.75))
		thumb.ClipsDescendants = true
		if skin.figure then
			table.insert(thumbQueue, { skin = skin, holder = thumb })
			local chip = frame(card, { name = "Chip3D", size = UDim2.new(0, 36, 0, 20), pos = UDim2.new(0, 12, 0, 12), color = rgb(20, 14, 44), alpha = 0.25, radius = 10, z = 3 })
			label(chip, "3D", { font = FONT.display, textSize = 13, color = C.accent, size = UDim2.new(1, 0, 1, 0), z = 3 })
		else
			swatch(thumb, skin)
		end
		if state == "equipped" then
			local eq = frame(card, { name = "Equipped", size = UDim2.new(0, 28, 0, 28), pos = UDim2.new(1, -12, 0, 12), anchor = Vector2.new(1, 0), color = C.good, radius = 14, z = 3 })
			label(eq, "✓", { font = FONT.display, textSize = 16, color = rgb(10, 40, 20), size = UDim2.new(1, 0, 1, 0), z = 3 })
		end
		label(card, skin.name, { font = FONT.display, textSize = 16, wrap = true, size = UDim2.new(1, -14, 0, 38), pos = UDim2.new(0, 7, 0, 136) })
		label(card, rarity.label, { textSize = 11, color = rarity.color, size = UDim2.new(1, 0, 0, 14), pos = UDim2.new(0, 0, 0, 172) })
		local tagColor = state == "equipped" and C.good or (state == "price" and C.panel2) or (state == "robux" and C.robux) or (state == "claim" and C.gold) or C.panel2
		local tag = frame(card, { name = "Tag", size = UDim2.new(1, -24, 0, 22), pos = UDim2.new(0.5, 0, 1, -8), anchor = Vector2.new(0.5, 1), color = tagColor, radius = 11 })
		label(tag, tagText, { textSize = 12, color = (state == "equipped" or state == "robux" or state == "claim") and rgb(30, 24, 10) or (state == "price" and C.gold or C.inkSoft), size = UDim2.new(1, -6, 1, 0), pos = UDim2.new(0, 3, 0, 0) })
		if state == "locked" then
			card.BackgroundTransparency = 0.3
		end
		card.MouseEnter:Connect(function()
			hoverThumb = skin.id
		end)
		card.MouseLeave:Connect(function()
			if hoverThumb == skin.id then
				hoverThumb = nil
			end
		end)
		card.MouseButton1Click:Connect(function()
			pcall(UI.click)
			choose(skin)
		end)
		cards[skin.id] = card
		return card
	end

	-- Las secciones: lo que sale en cada una.
	local function featured()
		-- Cada día, otros tres personajes legendarios de portada.
		local legends = {}
		for _, s in ipairs(Skins.LIST) do
			if s.figure and s.figureRarity == "Legendaria" then
				table.insert(legends, s)
			end
		end
		local day = math.floor(os.time() / 86400)
		local out = {}
		for k = 0, 2 do
			if #legends > 0 then
				table.insert(out, legends[(day * 7 + k * 5) % #legends + 1])
			end
		end
		local seen = {}
		local list = {}
		for _, s in ipairs(out) do
			if not seen[s.id] then
				seen[s.id] = true
				table.insert(list, s)
			end
		end
		for _, id in ipairs({ "dragon_bebe", "morita", "astronauta", "arcoiris", "estelaarcoiris", "alas", "galaxia", "fuego" }) do
			local s = Skins.byId(id)
			if s and not seen[id] and #list < 9 then
				seen[id] = true
				table.insert(list, s)
			end
		end
		return list
	end

	local function itemsFor(cat)
		local list = {}
		local q = plain(self.query)
		if #q >= 2 then
			for _, s in ipairs(Skins.LIST) do
				if string.find(plain(s.name .. " " .. (s.desc or "") .. " " .. (s.theme or "")), q, 1, true) then
					table.insert(list, s)
				end
			end
			return list
		end
		if cat == "destacados" then
			return featured()
		end
		for _, s in ipairs(Skins.LIST) do
			local ok = false
			if cat == "figuras" then
				ok = Skins.kindOf(s) == "figure" and (self.theme == nil or s.theme == self.theme or s.id == "sinfigura")
			elseif cat == "mio" then
				ok = owns(s)
			else
				ok = s.tab == cat and Skins.kindOf(s) ~= "figure"
			end
			if ok then
				table.insert(list, s)
			end
		end
		return list
	end

	local function sortItems(list)
		local keep = {}
		for i, s in ipairs(list) do
			keep[s] = i
		end
		table.sort(list, function(a, b)
			-- Lo gratis ("sin…") siempre primero: es la forma de quitarse algo.
			local fa, fb = (a.price or a.robux or a.unlock) == nil, (b.price or b.robux or b.unlock) == nil
			if fa ~= fb then
				return fa
			end
			if self.sort == "nombre" then
				return plain(a.name) < plain(b.name)
			elseif self.sort == "precio" then
				local pa, pb = a.robux and 1e7 + a.robux or (a.price or 0), b.robux and 1e7 + b.robux or (b.price or 0)
				if pa ~= pb then
					return pa < pb
				end
			else
				local ra, rb = RARITY_ORDER[Skins.rarity(a)] or 9, RARITY_ORDER[Skins.rarity(b)] or 9
				if ra ~= rb then
					return ra < rb
				end
			end
			return keep[a] < keep[b]
		end)
		return list
	end

	-- Las portadas de "Destacados".
	local function banner(order, props)
		local b = button(UI, content, { name = props.name, size = UDim2.new(1, -6, 0, 112), order = order, radius = 20, color = rgb(255, 255, 255), hover = rgb(255, 255, 255), grow = 1.02, onClick = props.onClick })
		gradient(b, props.from, props.to, 0)
		label(b, props.title, { font = FONT.display, textSize = 24, color = rgb(255, 255, 255), align = "Left", size = UDim2.new(1, -150, 0, 30), pos = UDim2.new(0, props.left or 20, 0, 18) })
		label(b, props.text, { font = FONT.bold, textSize = 13, color = rgb(255, 250, 240), align = "Left", valign = "Top", wrap = true, size = UDim2.new(1, -(props.left or 20) - 150, 0, 44), pos = UDim2.new(0, props.left or 20, 0, 52) })
		local cta = frame(b, { size = UDim2.new(0, 120, 0, 40), pos = UDim2.new(1, -16, 0.5, 0), anchor = Vector2.new(1, 0.5), color = rgb(255, 255, 255), alpha = 0.15, radius = 20 })
		label(cta, props.cta, { font = FONT.display, textSize = 17, color = rgb(255, 255, 255), size = UDim2.new(1, 0, 1, 0) })
		stroke(b, rgb(255, 255, 255), 2, 0.6)
		return b, cta
	end

	local setCat

	local function buildContent()
		for _, child in ipairs(content:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		for _, entry in pairs(thumbs) do
			pcall(entry.inst.destroy, entry.inst)
		end
		thumbs = {}
		thumbQueue = {}
		hoverThumb = nil
		cards = {}
		local searching = #plain(self.query) >= 2
		if self.cat == "destacados" and not searching then
			banner(1, {
				name = "NewFigures", title = "NUEVO · PERSONAJES 3D", cta = "Ver →",
				text = "36 personajes animados que corren en la punta de tu línea: animales, astronautas, dragones…",
				from = rgb(150, 90, 255), to = rgb(255, 110, 170),
				onClick = function()
					setCat("figuras")
				end,
			})
			local avatar = Skins.byId("avatar")
			if avatar then
				local avatarState = stateOf(avatar)
				local b, cta = banner(2, {
					name = "AvatarBanner", title = "TU AVATAR ES LA LÍNEA", left = 110,
					cta = avatarState == "equipped" and "✓ Puesto" or (avatarState == "owned" and "Tuyo" or string.format("R$ %d", avatar.robux or 0)),
					text = "En vez de la línea corre tu personaje de Roblox, con tu ropa y tus accesorios",
					from = rgb(255, 196, 64), to = rgb(255, 120, 170),
					onClick = function()
						choose(avatar)
					end,
				})
				if face then
					local img = face:Clone()
					img.Size = UDim2.new(0, 80, 0, 80)
					img.Position = UDim2.new(0, 18, 0.5, 0)
					img.AnchorPoint = Vector2.new(0, 0.5)
					img.Parent = b
				end
				if avatarState == "equipped" then
					cta.BackgroundColor3 = C.good
				end
			end
			label(content, "DESTACADOS DE HOY", { font = FONT.display, textSize = 15, color = C.inkSoft, align = "Left", size = UDim2.new(1, 0, 0, 18), order = 3 })
		end
		grid = frame(content, { name = "Grid", size = UDim2.new(1, -6, 0, 0), alpha = 1, order = 4 })
		grid.AutomaticSize = Enum.AutomaticSize.Y
		local layout = Instance.new("UIGridLayout")
		layout.CellSize = UDim2.new(0, 162, 0, 214)
		layout.CellPadding = UDim2.new(0, 10, 0, 12)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = grid
		local items = sortItems(itemsFor(self.cat))
		for i, skin in ipairs(items) do
			makeCard(skin, i)
		end
		emptyLabel.Visible = #items == 0
		emptyLabel.Text = searching and "No hay nada que se llame así. Prueba con otra palabra." or (self.cat == "mio" and "Aún no tienes diseños: ¡las notas se ganan jugando!" or "")
		content.CanvasPosition = Vector2.zero
	end

	------------------------------------------------------------------
	-- Menú, temas y orden
	------------------------------------------------------------------

	local function countFor(cat)
		local total, mine = 0, 0
		for _, s in ipairs(Skins.LIST) do
			local inCat
			if cat == "figuras" then
				inCat = Skins.kindOf(s) == "figure" and s.id ~= "sinfigura"
			elseif cat == "mio" or cat == "destacados" then
				inCat = false
			else
				inCat = s.tab == cat and Skins.kindOf(s) ~= "figure"
			end
			if inCat then
				total += 1
				if owns(s) then
					mine += 1
				end
			end
		end
		return total, mine
	end

	for i, cat in ipairs(CATS) do
		local b = button(UI, railList, { name = cat.id, size = UDim2.new(1, 0, 0, 48), order = i, radius = 14, color = C.panel, hover = C.panel2, alpha = 0, grow = 1.02,
			onClick = function()
				setCat(cat.id)
			end })
		local icon = label(b, cat.icon, { font = FONT.display, textSize = 20, size = UDim2.new(0, 36, 1, 0), pos = UDim2.new(0, 8, 0, 0) })
		icon:SetAttribute("Follow", "ink")
		local text = label(b, cat.label, { font = FONT.display, textSize = 16, align = "Left", size = UDim2.new(1, -96, 1, 0), pos = UDim2.new(0, 46, 0, 0) })
		text:SetAttribute("Follow", "ink")
		local count = label(b, "", { textSize = 11, color = C.inkDim, align = "Right", size = UDim2.new(0, 46, 1, 0), pos = UDim2.new(1, -10, 0, 0), anchor = Vector2.new(1, 0) })
		count:SetAttribute("Follow", "dim")
		catButtons[cat.id] = b
		catCounts[cat.id] = count
	end

	local function refreshCounts()
		for _, cat in ipairs(CATS) do
			local total, mine = countFor(cat.id)
			catCounts[cat.id].Text = total > 0 and string.format("%d/%d", mine, total) or ""
		end
	end

	local function buildThemes()
		for _, b in pairs(themeButtons) do
			b:Destroy()
		end
		themeButtons = {}
		local list = { { nil, "Todos" } }
		for _, theme in ipairs(Skins.FIGURE_THEMES) do
			table.insert(list, { theme, (THEME_ICON[theme] or "") .. " " .. theme })
		end
		for i, entry in ipairs(list) do
			local key = entry[1] or "todos"
			local b = button(UI, themeRow, { name = key, text = entry[2], textSize = 12, size = UDim2.new(0, i == 1 and 56 or 0, 1, 0), order = i, radius = 18, color = C.panel2,
				onClick = function()
					self.theme = entry[1]
					for k, other in pairs(themeButtons) do
						setActive(other, k == key)
					end
					buildContent()
				end })
			if i > 1 then
				b.AutomaticSize = Enum.AutomaticSize.X
				local pad = Instance.new("UIPadding")
				pad.PaddingLeft = UDim.new(0, 10)
				pad.PaddingRight = UDim.new(0, 10)
				pad.Parent = b
			end
			themeButtons[key] = b
			setActive(b, (self.theme or "todos") == key)
		end
	end

	local function placeContent()
		local themed = self.cat == "figuras" and #plain(self.query) < 2
		themeRow.Visible = themed
		local top = themed and 96 or 54
		content.Position = UDim2.new(0, 0, 0, top)
		content.Size = UDim2.new(1, 0, 1, -top)
	end

	function setCat(id)
		self.cat = id
		for other, b in pairs(catButtons) do
			setActive(b, other == id, C.panel)
		end
		if id ~= "figuras" then
			self.theme = nil
		end
		buildThemes()
		placeContent()
		buildContent()
	end

	local function refreshSort()
		for _, s in ipairs(SORTS) do
			if s[1] == self.sort then
				sortButton.Text = "Ordenar: " .. s[2] .. "  ▾"
			end
		end
	end
	sortButton.MouseButton1Click:Connect(function()
		pcall(UI.click)
		local i = 1
		for k, s in ipairs(SORTS) do
			if s[1] == self.sort then
				i = k
			end
		end
		self.sort = SORTS[i % #SORTS + 1][1]
		refreshSort()
		buildContent()
	end)
	refreshSort()

	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		self.query = searchBox.Text
		placeContent()
		buildContent()
	end)

	-- Lo que llevas puesto: tocarlo lo enseña en la vitrina.
	local function refreshWorn()
		for _, b in pairs(wornButtons) do
			b:Destroy()
		end
		wornButtons = {}
		for i, kind in ipairs({ "figure", "line", "trail", "head" }) do
			local skin = worn(kind)
			local b = button(UI, wornList, { name = kind, size = UDim2.new(1, 0, 0, 44), order = i, radius = 12, color = C.panel2, alpha = 0.2,
				onClick = function()
					choose(skin)
				end })
			label(b, KIND[kind].icon, { font = FONT.display, textSize = 16, size = UDim2.new(0, 30, 1, 0), pos = UDim2.new(0, 6, 0, 0) })
			label(b, KIND[kind].label, { textSize = 10, color = C.inkDim, align = "Left", size = UDim2.new(1, -44, 0, 14), pos = UDim2.new(0, 38, 0, 5) })
			local n = label(b, skin.name, { font = FONT.display, textSize = 14, align = "Left", size = UDim2.new(1, -44, 0, 20), pos = UDim2.new(0, 38, 0, 19) })
			n.TextTruncate = Enum.TextTruncate.AtEnd
			wornButtons[kind] = b
		end
	end

	------------------------------------------------------------------
	-- Elegir, comprar, ponerse
	------------------------------------------------------------------

	function choose(skin)
		self.selected = skin
		local kind = Skins.kindOf(skin)
		if kind == "figure" then
			showFigure(skin)
		else
			showZig(skin)
		end
		local rarity = rarityOf(skin)
		rarityPill.BackgroundColor3 = rarity.color
		rarityLabel.Text = rarity.label
		local kindText = KIND[kind].icon .. "  " .. KIND[kind].label
		if skin.theme then
			kindText ..= "  ·  " .. (THEME_ICON[skin.theme] or "") .. " " .. skin.theme
		end
		kindLabel.Text = kindText
		nameLabel.Text = skin.name
		descLabel.Text = skin.desc or ""
		for id, card in pairs(cards) do
			local p = card:FindFirstChild("Pick")
			if p then
				p.Enabled = id == skin.id
			end
		end
		UI.pop(stageBack, 1.03)
		refresh()
	end

	function refresh()
		refreshNotas()
		local skin = self.selected
		if not skin then
			return
		end
		local state = stateOf(skin)
		action.Visible = true
		noteLabel.Text = ""
		noteLabel.TextColor3 = C.inkSoft
		secondary.Visible = false
		action.BackgroundColor3 = C.accent
		action.TextColor3 = C.accentInk
		if state == "robux" then
			priceLabel.Text = string.format("R$ %d", skin.robux or 0)
			priceLabel.TextColor3 = C.robux
			action.Text = "Comprar con Robux"
			action.BackgroundColor3 = C.robux
			action.TextColor3 = rgb(60, 40, 0)
			if passIdFor(skin) <= 0 then
				noteLabel.Text = "Aún no está a la venta."
			elseif skin.pass == "pack" then
				noteLabel.Text = "Viene en el Pack Premium (con 2 piezas más y un título)."
			end
		elseif state == "locked" then
			priceLabel.Text = "🔒"
			priceLabel.TextColor3 = C.inkDim
			action.Text = "Bloqueado"
			action.BackgroundColor3 = C.panel2
			action.TextColor3 = C.inkDim
			noteLabel.Text = skin.desc or ""
		elseif state == "claim" then
			priceLabel.Text = "¡Ganado!"
			priceLabel.TextColor3 = C.gold
			action.Text = "Reclamar"
			action.BackgroundColor3 = C.gold
			action.TextColor3 = rgb(70, 50, 0)
		elseif state == "price" then
			priceLabel.Text = "♪ " .. thousands(skin.price)
			priceLabel.TextColor3 = C.gold
			action.Text = "Comprar"
			local missing = (skin.price or 0) - notas()
			if missing > 0 then
				noteLabel.Text = string.format("Te faltan ♪ %s: se ganan jugando.", thousands(missing))
				noteLabel.TextColor3 = C.bad
				action.BackgroundColor3 = C.panel2
				action.TextColor3 = C.inkSoft
			end
		else
			priceLabel.Text = state == "equipped" and "✓ Puesto" or "Tuyo"
			priceLabel.TextColor3 = state == "equipped" and C.good or C.inkSoft
			if self.mode == "pick" then
				action.Text = "▶  Jugar con esto"
			else
				action.Text = state == "equipped" and "✓ Puesto" or "Ponérmelo"
				if state == "equipped" then
					action.BackgroundColor3 = C.panel2
					action.TextColor3 = C.good
				end
			end
			-- Un personaje puesto se puede quitar (volver a la línea sola).
			secondary.Visible = state == "equipped" and Skins.kindOf(skin) == "figure" and skin.id ~= "sinfigura"
		end
		-- Con un personaje puesto, el personaje ES la línea: líneas, estelas
		-- y adornos no se ven hasta quitarlo.
		local figureOn = worn("figure")
		if Skins.kindOf(skin) ~= "figure" and figureOn and figureOn.figure and noteLabel.Text == "" then
			noteLabel.Text = string.format("Llevas a %s: él es tu línea. Quítalo para ver esto al jugar.", figureOn.name)
		end
	end

	-- Comprar: una tarjeta que celebra, con confeti del color de la rareza.
	local celebration = frame(canvas, { name = "Celebrate", size = UDim2.new(0, 440, 0, 220), pos = UDim2.new(0.5, 0, 0.5, 0), anchor = Vector2.new(0.5, 0.5), color = C.panel2, radius = 28, visible = false, z = 40 })
	local celebrationStroke = stroke(celebration, C.gold, 4, 0)
	local celebrationTitle = label(celebration, "¡ES TUYO!", { font = FONT.display, textSize = 40, size = UDim2.new(1, 0, 0, 48), pos = UDim2.new(0, 0, 0, 40), z = 41 })
	local celebrationName = label(celebration, "", { font = FONT.display, textSize = 24, color = C.inkSoft, size = UDim2.new(1, -20, 0, 30), pos = UDim2.new(0, 10, 0, 100), z = 41 })
	local celebrationHint = label(celebration, "Ya lo llevas puesto", { textSize = 13, color = C.inkDim, size = UDim2.new(1, 0, 0, 18), pos = UDim2.new(0, 0, 0, 150), z = 41 })
	local celebrationScale = Instance.new("UIScale")
	celebrationScale.Parent = celebration

	local function celebrate(skin)
		local rarity = rarityOf(skin)
		celebrationStroke.Color = rarity.color
		celebrationName.Text = skin.name
		celebrationTitle.TextColor3 = rarity.color
		celebrationHint.Text = Skins.kindOf(skin) == "figure" and "Ahora es tu línea: corre en su lugar" or "Ya lo llevas puesto"
		celebration.Visible = true
		celebrationScale.Scale = 0.6
		TweenService:Create(celebrationScale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		pcall(UI.whoosh)
		local colors = { rarity.color, C.gold, C.accent, rgb(255, 130, 190), rgb(255, 255, 255) }
		local rng = Random.new()
		for k = 1, 36 do
			local bit = frame(canvas, { size = UDim2.new(0, rng:NextInteger(8, 14), 0, rng:NextInteger(5, 9)), pos = UDim2.new(0.5, rng:NextInteger(-60, 60), 0.5, rng:NextInteger(-40, 20)), anchor = Vector2.new(0.5, 0.5), color = colors[k % #colors + 1], z = 42, radius = 2 })
			bit.Rotation = rng:NextInteger(0, 360)
			local angle = rng:NextNumber(0, math.pi * 2)
			local dist = rng:NextInteger(160, 380)
			TweenService:Create(bit, TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = UDim2.new(0.5, math.cos(angle) * dist, 0.5, math.sin(angle) * dist * 0.7 + 120),
				Rotation = bit.Rotation + rng:NextInteger(-360, 360),
				BackgroundTransparency = 1,
			}):Play()
			task.delay(1.5, function()
				bit:Destroy()
			end)
		end
		task.delay(1.9, function()
			celebration.Visible = false
		end)
	end

	local function rebuildKeeping(skin)
		refreshCounts()
		refreshWorn()
		buildContent()
		choose(skin)
	end

	-- Comprar lo de Robux: el GamePass que lo da (Premium.PASSES).
	local function buyRobux(skin)
		local passId = passIdFor(skin)
		if passId <= 0 then
			noteLabel.Text = "Aún no está a la venta (falta crear el pase en Roblox)."
			return
		end
		pcall(function()
			MarketplaceService:PromptGamePassPurchase(player, passId)
		end)
	end
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(who, passId, purchased)
		local pass = who == player and purchased and Premium.passById(passId)
		if pass then
			local wallet = ctx.wallet()
			for _, id in ipairs(pass.skins or {}) do
				wallet.skins[id] = true
			end
			if pass.key == "avatar" then
				wallet.equipped = "avatar"
			end
			if overlay.Visible and self.mode ~= "logros" then
				local skin = self.selected or Skins.byId("avatar")
				rebuildKeeping(skin)
				celebrate(skin)
			end
		end
	end)

	action.MouseButton1Click:Connect(function()
		local skin = self.selected
		if not skin then
			return
		end
		local state = stateOf(skin)
		if state == "robux" then
			buyRobux(skin)
		elseif state == "claim" or state == "price" then
			local result = ctx.buy(skin.id)
			if result and result.ok then
				ctx.equip(skin.id)
				celebrate(skin)
			else
				noteLabel.Text = (result and result.error) or "No se pudo."
				noteLabel.TextColor3 = C.bad
				UI.pop(action, 0.9)
			end
			task.delay(0.3, function()
				rebuildKeeping(skin)
			end)
		elseif state == "owned" or state == "equipped" then
			if state == "owned" then
				ctx.equip(skin.id)
			end
			if self.mode == "pick" and self.onPlay then
				local play = self.onPlay
				self.close()
				play(skin.id)
			else
				task.delay(0.2, function()
					rebuildKeeping(skin)
				end)
			end
		end
	end)

	secondary.MouseButton1Click:Connect(function()
		pcall(UI.click)
		ctx.equip("sinfigura")
		task.delay(0.2, function()
			rebuildKeeping(Skins.byId("sinfigura"))
		end)
	end)

	------------------------------------------------------------------
	-- Logros
	------------------------------------------------------------------

	local function buildAchievements()
		for _, child in ipairs(content:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		grid = frame(content, { name = "Grid", size = UDim2.new(1, -6, 0, 0), alpha = 1, order = 1 })
		grid.AutomaticSize = Enum.AutomaticSize.Y
		local layout = Instance.new("UIGridLayout")
		layout.CellSize = UDim2.new(0, 290, 0, 116)
		layout.CellPadding = UDim2.new(0, 12, 0, 12)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = grid
		for i, a in ipairs(ctx.achievements()) do
			local card = frame(grid, { name = a.def.id, color = a.done and C.panel2 or C.card, radius = 18, order = (a.done and 0 or 100) + i })
			stroke(card, a.done and C.accent or C.ink, a.done and 2 or 1, a.done and 0.2 or 0.88)
			local hidden = a.def.secret and not a.done
			label(card, (a.done and "✓  " or "") .. (hidden and "🔒 Logro secreto" or a.def.name), { font = FONT.display, textSize = 18, color = a.done and C.accent or C.ink, align = "Left", size = UDim2.new(1, -24, 0, 24), pos = UDim2.new(0, 14, 0, 10) })
			label(card, hidden and "¿Qué será? Explora el parque y sus animales..." or a.def.desc, { textSize = 12, color = C.inkSoft, align = "Left", valign = "Top", wrap = true, size = UDim2.new(1, -28, 0, 30), pos = UDim2.new(0, 14, 0, 38) })
			local reward = "♪ " .. thousands(a.def.reward or 0)
			if a.def.skin and Skins.byId(a.def.skin) then
				reward ..= "  +  " .. Skins.byId(a.def.skin).name
			end
			label(card, reward, { textSize = 12, color = C.gold, align = "Left", size = UDim2.new(0.6, 0, 0, 18), pos = UDim2.new(0, 14, 0, 88) })
			label(card, a.done and "cumplido" or string.format("%d / %d", a.cur, a.goal), { textSize = 12, color = C.inkDim, align = "Right", size = UDim2.new(0.4, -14, 0, 18), pos = UDim2.new(0.6, 0, 0, 88) })
			local track = frame(card, { size = UDim2.new(1, -28, 0, 6), pos = UDim2.new(0, 14, 0, 76), color = C.bgBottom, radius = 3 })
			frame(track, { size = UDim2.new(a.goal > 0 and math.clamp(a.cur / a.goal, 0, 1) or 0, 0, 1, 0), color = C.accent, radius = 3 })
		end
	end

	------------------------------------------------------------------
	-- Cada frame
	------------------------------------------------------------------

	local renderConn = nil
	local function step()
		local now = os.clock()
		local dt = math.clamp(now - view.last, 0, 0.1)
		view.last = now
		if view.scene == "zig" then
			stepZig()
		elseif view.scene == "ped" then
			stepPed(dt)
		end
		-- Las miniaturas 3D: una nueva por frame, y la de debajo del ratón corre.
		local nextThumb = table.remove(thumbQueue, 1)
		if nextThumb then
			buildThumb(nextThumb.skin, nextThumb.holder)
		end
		for id, entry in pairs(thumbs) do
			if id == hoverThumb then
				entry.rest = 1
				pcall(entry.inst.update, entry.inst, dt, entry.cf, { speed = 8 })
			elseif entry.rest > 0 then
				entry.rest -= dt
				pcall(entry.inst.update, entry.inst, dt, entry.cf, { speed = 0 })
			end
		end
		-- Las manchas de luz del fondo respiran despacio.
		local k = math.sin(now * 0.5)
		glows[1].BackgroundTransparency = 0.86 + k * 0.03
		glows[2].BackgroundTransparency = 0.88 - k * 0.03
	end

	------------------------------------------------------------------
	-- Abrir y cerrar
	------------------------------------------------------------------

	task.spawn(function()
		local ok, image = pcall(function()
			return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
		end)
		if ok then
			face = Instance.new("ImageLabel")
			face.Name = "Face"
			face.BackgroundColor3 = rgb(255, 255, 255)
			face.BackgroundTransparency = 0.3
			face.Image = image
			corner(face, 42)
		end
	end)

	function self.open(mode, opts)
		opts = opts or {}
		self.mode = mode
		self.onPlay = opts.onPlay
		local logros = mode == "logros"
		testerChip.Visible = Skins.isTester(player.UserId) and not logros
		rail.Visible = not logros
		stage.Visible = not logros
		searchBox.Visible = not logros
		sortButton.Visible = not logros
		themeRow.Visible = false
		overlay.Visible = true
		fit()
		refreshNotas()
		pcall(UI.whoosh)
		if not renderConn then
			renderConn = RunService.RenderStepped:Connect(step)
		end
		if logros then
			local list = ctx.achievements()
			local done = 0
			for _, a in ipairs(list) do
				if a.done then
					done += 1
				end
			end
			title.Text = "LOGROS"
			subtitle.Text = string.format("%d de %d cumplidos · cada uno da notas, y algunos un diseño único", done, #list)
			middle.Position = UDim2.new(0, 24, 0, 96)
			middle.Size = UDim2.new(1, -48, 0, 612)
			content.Position = UDim2.new(0, 0, 0, 0)
			content.Size = UDim2.new(1, 0, 1, 0)
			emptyLabel.Visible = false
			clearScenes()
			view.scene = nil
			buildAchievements()
			return
		end
		middle.Position = UDim2.new(0, 236, 0, 96)
		middle.Size = UDim2.new(0, 528, 0, 612)
		title.Text = mode == "shop" and "TIENDA" or "ELIGE TU LOOK"
		subtitle.Text = opts.subtitle or (mode == "shop" and "Personajes 3D, líneas, estelas y adornos · se compran con notas, y los especiales se ganan" or "")
		self.query = ""
		searchBox.Text = ""
		refreshCounts()
		refreshWorn()
		-- Abre en Destacados, enseñando el personaje que llevas (o la línea).
		local figure = worn("figure")
		local first = (figure and figure.figure) and figure or worn("line")
		setCat(mode == "pick" and (figure and figure.figure and "figuras" or "lineas") or "destacados")
		choose(first)
		local s = Instance.new("UIScale")
		s.Scale = 0.94
		s.Parent = stage
		TweenService:Create(s, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		task.delay(0.35, function()
			s:Destroy()
		end)
	end

	function self.close()
		overlay.Visible = false
		if renderConn then
			renderConn:Disconnect()
			renderConn = nil
		end
		clearScenes()
		view.scene = nil
		for _, entry in pairs(thumbs) do
			pcall(entry.inst.destroy, entry.inst)
		end
		thumbs = {}
		thumbQueue = {}
		for _, child in ipairs(content:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		if self.onClose then
			self.onClose()
		end
	end

	function self.isOpen()
		return overlay.Visible
	end

	close.MouseButton1Click:Connect(function()
		pcall(UI.click)
		self.close()
	end)
	-- Esc, o B en el mando, también cierran.
	UserInputService.InputBegan:Connect(function(input, processed)
		if overlay.Visible and not processed and (input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB) then
			self.close()
		end
	end)

	return self
end

return SkinShop
