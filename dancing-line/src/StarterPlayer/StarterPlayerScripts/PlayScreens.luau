--[[
	PlayScreens — lo que se ve AL ENTRAR a un nivel y AL ACABAR (05/11/2026).

	El dueño: "cuando entras a un nivel, que sea como en el original, con
	esa interfaz", y "hay exceso de información". En el video del original
	que mandó se ve así, y así se hace aquí (con lo nuestro: sin copiar
	nombres ni dibujos):

	  - AL ENTRAR: el nivel a pantalla completa, la línea esperando en la
	    salida, y casi nada encima. Abajo, dos botones finos de contorno
	    (Guía y Línea) y un "toca para jugar" que respira; abajo a la
	    izquierda, volver. Al tocar, los botones se van y empieza la
	    canción, sin cuenta atrás.
	  - JUGANDO: nada en pantalla salvo una pausa discreta (eso lo hace
	    LineClient: ya no enseña nombre, porcentaje, gemas ni milisegundos).
	  - AL ACABAR: el mundo oscurecido detrás, el nombre del nivel, las
	    tres coronas, el porcentaje grande con su barra, los diamantes, y
	    una fila de botones de contorno. Nada de tarjetas de colores.

	Es un módulo aparte porque LineClient está en el tope de 200 locales.
	Colores fijos (blanco roto sobre el mundo): no siguen la paleta de los
	menús, para que se lean igual de día y de noche.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local Icons = require(Modules:WaitForChild("Icons"))

local PlayScreens = {}

local WHITE = Color3.fromRGB(250, 247, 240)
local SOFT = Color3.fromRGB(222, 216, 204)
local DIM = Color3.fromRGB(170, 164, 154)
local BRASS = Color3.fromRGB(232, 186, 92)
local LIGHT = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Light)
local BOOK = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular)
local MEDIUM = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium)
PlayScreens.WHITE, PlayScreens.LIGHT, PlayScreens.MEDIUM = WHITE, LIGHT, MEDIUM

local function tween(object, seconds, goal, style)
	local t = TweenService:Create(object, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal)
	t:Play()
	return t
end

local function label(parent, props)
	local l = Instance.new("TextLabel")
	l.Name = props.name or "Label"
	l.BackgroundTransparency = 1
	l.Size = props.size or UDim2.new(1, 0, 0, (props.textSize or 16) + 8)
	l.Position = props.pos or UDim2.new()
	l.AnchorPoint = props.anchor or Vector2.new()
	l.FontFace = props.font or BOOK
	l.TextSize = props.textSize or 16
	l.TextColor3 = props.color or WHITE
	l.TextTransparency = props.transparency or 0
	l.Text = props.text or ""
	l.RichText = props.rich or false
	l.LayoutOrder = props.order or 0
	l.TextStrokeColor3 = Color3.new(0, 0, 0)
	l.TextStrokeTransparency = props.stroke or 0.82
	l.Parent = parent
	return l
end
PlayScreens.label = label

--[[
	Un botón de contorno fino, como los del original: transparente, borde
	blanco, dibujo arriba y su nombre abajo. Se aclara al pasar el ratón y se
	hunde un poco al tocarlo. Es un TextButton: .Text es su nombre (lo que
	cambia LineClient, p. ej. "Desde el inicio").
]]
function PlayScreens.button(parent, props)
	local b = Instance.new("TextButton")
	b.Name = props.name or "Button"
	b.AutoButtonColor = false
	b.BackgroundColor3 = WHITE
	b.BackgroundTransparency = 1
	b.BorderSizePixel = 0
	b.Size = props.size or UDim2.fromOffset(78, 78)
	b.Position = props.pos or UDim2.new()
	b.AnchorPoint = props.anchor or Vector2.new()
	b.LayoutOrder = props.order or 0
	b.Text = props.text or ""
	b.FontFace = MEDIUM
	b.TextSize = props.textSize or 13
	b.TextColor3 = WHITE
	b.TextStrokeTransparency = 0.85
	b.TextYAlignment = props.icon and Enum.TextYAlignment.Bottom or Enum.TextYAlignment.Center
	b.TextWrapped = true
	b.Parent = parent
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, props.radius or 10)
	c.Parent = b
	local s = Instance.new("UIStroke")
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Color = WHITE
	s.Thickness = 1.6
	s.Transparency = 0.12
	s.Parent = b
	if props.icon then
		local pad = Instance.new("UIPadding")
		pad.PaddingBottom = UDim.new(0, 9)
		pad.PaddingLeft = UDim.new(0, 4)
		pad.PaddingRight = UDim.new(0, 4)
		pad.Parent = b
		local img = Icons.image(b, props.icon, {
			size = UDim2.fromOffset(props.iconSize or 30, props.iconSize or 30),
			pos = UDim2.new(0.5, 0, 0, 10), anchor = Vector2.new(0.5, 0),
		})
		img.Name = "Icon"
	end
	local scale = Instance.new("UIScale")
	scale.Parent = b
	b.MouseEnter:Connect(function()
		tween(b, 0.12, { BackgroundTransparency = 0.86 })
	end)
	b.MouseLeave:Connect(function()
		tween(b, 0.18, { BackgroundTransparency = 1 })
		tween(scale, 0.18, { Scale = 1 })
	end)
	b.MouseButton1Down:Connect(function()
		tween(scale, 0.08, { Scale = 0.93 })
	end)
	b.MouseButton1Up:Connect(function()
		tween(scale, 0.2, { Scale = 1 }, Enum.EasingStyle.Back)
	end)
	return b
end

-- Un lienzo que se escala con la pantalla (cabe en móvil y en PC).
local function canvas(parent, name, w, h, z)
	local f = Instance.new("Frame")
	f.Name = name
	f.BackgroundTransparency = 1
	f.Size = UDim2.fromOffset(w, h)
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale(0.5, 0.5)
	f.ZIndex = z or 1
	f.Parent = parent
	local scale = Instance.new("UIScale")
	scale.Parent = f
	local function fit()
		local room = parent.AbsoluteSize
		if room.X > 0 and room.Y > 0 then
			scale.Scale = math.clamp(math.min(room.X / w, room.Y / h), 0.5, 1.4)
		end
	end
	parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()
	return f
end

----------------------------------------------------------------------
-- La entrada al nivel
----------------------------------------------------------------------

--[[
	ctx: onGuide(), onLine(), onBack(), guideOn() -> bool.
	api: show(), hide() (los botones se van; empieza), setGuide(on),
	     frame, guide, line, back.
	El fondo NO atrapa toques: tocar en cualquier sitio que no sea un botón
	llega al juego (handleInput) y empieza.
]]
function PlayScreens.intro(gui, ctx)
	local root = Instance.new("Frame")
	root.Name = "LevelIntro"
	root.BackgroundTransparency = 1
	root.Size = UDim2.fromScale(1, 1)
	root.Active = false
	root.Visible = false
	root.ZIndex = 5
	root.Parent = gui

	-- Un velo muy suave abajo, para que los botones se lean sobre cualquier mundo.
	local shade = Instance.new("Frame")
	shade.Name = "Shade"
	shade.BackgroundColor3 = Color3.new(0, 0, 0)
	shade.BorderSizePixel = 0
	shade.AnchorPoint = Vector2.new(0, 1)
	shade.Position = UDim2.fromScale(0, 1)
	shade.Size = UDim2.fromScale(1, 0.42)
	shade.Active = false
	shade.Parent = root
	local grad = Instance.new("UIGradient")
	grad.Rotation = -90
	grad.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.62), NumberSequenceKeypoint.new(1, 1) })
	grad.Parent = shade

	local area = canvas(root, "Area", 900, 560, 5)
	-- (06/11/2026) los botones, abajo a la derecha (en el centro tapaban la
	-- línea y la plataforma; el dueño: "mal posicionados")
	local row = Instance.new("Frame")
	row.Name = "Row"
	row.BackgroundTransparency = 1
	row.AnchorPoint = Vector2.new(1, 1)
	row.Position = UDim2.new(1, -18, 1, -18)
	row.Size = UDim2.fromOffset(200, 100)
	row.Parent = root

	local guide = PlayScreens.button(row, { name = "Guide", icon = "compass", text = "Guía: no", pos = UDim2.fromOffset(4, 0), size = UDim2.fromOffset(82, 82) })
	local line = PlayScreens.button(row, { name = "Line", icon = "palette", text = "Línea", pos = UDim2.fromOffset(114, 0), size = UDim2.fromOffset(82, 82) })

	local tapText = label(area, {
		name = "TapToPlay", text = "toca para jugar", font = LIGHT, textSize = 26,
		size = UDim2.fromOffset(500, 36), pos = UDim2.new(0.5, 0, 0, 500), anchor = Vector2.new(0.5, 0),
		stroke = 0.7,
	})
	local back = PlayScreens.button(root, { name = "Back", text = "←", textSize = 22, size = UDim2.fromOffset(44, 44), radius = 8,
		pos = UDim2.new(0, 18, 1, -18), anchor = Vector2.new(0, 1) })

	guide.MouseButton1Click:Connect(function()
		if ctx.onGuide then
			ctx.onGuide()
		end
	end)
	line.MouseButton1Click:Connect(function()
		if ctx.onLine then
			ctx.onLine()
		end
	end)
	back.MouseButton1Click:Connect(function()
		if ctx.onBack then
			ctx.onBack()
		end
	end)

	local api = { frame = root, guide = guide, line = line, back = back }
	local token = 0

	function api.setGuide(on)
		guide.Text = on and "Guía: sí" or "Guía: no"
		local icon = guide:FindFirstChild("Icon")
		if icon then
			icon.ImageTransparency = on and 0 or 0.45
		end
	end

	function api.show()
		token += 1
		local my = token
		root.Visible = true
		api.setGuide(ctx.guideOn and ctx.guideOn())
		row.Position = UDim2.new(1, -18, 1, -18)
		row.Size = UDim2.fromOffset(200, 100)
		for _, b in ipairs({ guide, line }) do
			b.Visible = true
			b.BackgroundTransparency = 1
			b.TextTransparency = 1
			b:FindFirstChildOfClass("UIStroke").Transparency = 1
			tween(b, 0.5, { TextTransparency = 0 })
			tween(b:FindFirstChildOfClass("UIStroke"), 0.5, { Transparency = 0.12 })
		end
		back.Visible = true
		shade.BackgroundTransparency = 0
		tapText.TextTransparency = 1
		-- "toca para jugar" respira despacio mientras se espera.
		task.spawn(function()
			task.wait(0.35)
			while token == my and root.Visible do
				tween(tapText, 1.1, { TextTransparency = 0.05 }, Enum.EasingStyle.Sine).Completed:Wait()
				if token ~= my then
					return
				end
				tween(tapText, 1.1, { TextTransparency = 0.55 }, Enum.EasingStyle.Sine).Completed:Wait()
			end
		end)
	end

	-- Al empezar: el texto y el velo se van; los botones se encogen hacia
	-- la izquierda y desaparecen (como en el original), y la volver también.
	function api.hide()
		token += 1
		if not root.Visible then
			return
		end
		local my = token
		tween(tapText, 0.25, { TextTransparency = 1 })
		tween(shade, 0.6, { BackgroundTransparency = 1 })
		tween(row, 0.45, { Position = UDim2.new(1, 220, 1, -18) }, Enum.EasingStyle.Quint)
		for _, b in ipairs({ guide, line }) do
			tween(b, 0.6, { TextTransparency = 1 })
			tween(b:FindFirstChildOfClass("UIStroke"), 0.6, { Transparency = 1 })
			local icon = b:FindFirstChild("Icon")
			if icon then
				tween(icon, 0.6, { ImageTransparency = 1 })
			end
		end
		back.Visible = false
		task.delay(0.7, function()
			if token == my then
				root.Visible = false
				for _, b in ipairs({ guide, line }) do
					local icon = b:FindFirstChild("Icon")
					if icon then
						icon.ImageTransparency = 0
					end
				end
			end
		end)
	end

	-- Sin animación (al irse al menú, al morir...).
	function api.close()
		token += 1
		root.Visible = false
	end

	return api
end

----------------------------------------------------------------------
-- Los resultados
----------------------------------------------------------------------

--[[
	Arma la pantalla de resultados dentro de `results` (la tabla de
	LineClient) con los MISMOS campos que tenía la tarjeta vieja, para que
	el resto del juego no cambie: card, title, level, percent, setGems,
	fillGem, diamondsLabel, best, retry, toEditor, continue, menu. Además:
	setCrowns(got, total) y setBar(fraction).
]]
function PlayScreens.results(gui, results)
	local dim = Instance.new("Frame")
	dim.Name = "Results"
	dim.BackgroundColor3 = Color3.fromRGB(12, 12, 16)
	dim.BackgroundTransparency = 0.38
	dim.BorderSizePixel = 0
	dim.Size = UDim2.fromScale(1, 1)
	dim.Visible = false
	dim.ZIndex = 20
	dim.Parent = gui
	-- Un poco más oscuro en el centro: lo que se lee, se lee.
	local grad = Instance.new("UIGradient")
	grad.Rotation = 90
	grad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 0.25),
	})
	grad.Parent = dim
	results.card = dim

	local area = canvas(dim, "Area", 600, 600, 21)

	results.title = label(area, { name = "Title", font = MEDIUM, textSize = 15, color = SOFT,
		size = UDim2.fromOffset(600, 22), pos = UDim2.fromOffset(0, 70) })
	results.level = label(area, { name = "Level", font = LIGHT, textSize = 38,
		size = UDim2.fromOffset(600, 48), pos = UDim2.fromOffset(0, 96) })

	-- Las tres coronas: contorno las que faltan, latón las que tienes.
	local crownRow = Instance.new("Frame")
	crownRow.Name = "Crowns"
	crownRow.BackgroundTransparency = 1
	crownRow.Size = UDim2.fromOffset(600, 44)
	crownRow.Position = UDim2.fromOffset(0, 160)
	crownRow.Parent = area
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.Padding = UDim.new(0, 18)
	list.Parent = crownRow
	local crowns = {}
	for i = 1, 3 do
		local img = Icons.image(crownRow, "crown", { size = UDim2.fromOffset(40, 40), pos = UDim2.new(), anchor = Vector2.new() })
		img.LayoutOrder = i
		crowns[i] = img
	end
	function results.setCrowns(got, total)
		crownRow.Visible = (total or 0) > 0
		for i, img in ipairs(crowns) do
			img.Visible = i <= math.max(total or 3, 1)
			local have = i <= (got or 0)
			img.ImageColor3 = have and Color3.new(1, 1, 1) or Color3.fromRGB(60, 58, 64)
			img.ImageTransparency = have and 0 or 0.35
		end
	end

	results.percent = label(area, { name = "Percent", font = LIGHT, textSize = 64,
		size = UDim2.fromOffset(600, 74), pos = UDim2.fromOffset(0, 214) })

	-- La barra fina del recorrido, con marcas cada 10 %.
	local bar = Instance.new("Frame")
	bar.Name = "Bar"
	bar.BackgroundColor3 = WHITE
	bar.BackgroundTransparency = 0.78
	bar.BorderSizePixel = 0
	bar.Size = UDim2.fromOffset(360, 6)
	bar.AnchorPoint = Vector2.new(0.5, 0)
	bar.Position = UDim2.new(0.5, 0, 0, 296)
	bar.Parent = area
	do
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(1, 0)
		c.Parent = bar
	end
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.BackgroundColor3 = WHITE
	fill.BorderSizePixel = 0
	fill.Size = UDim2.fromScale(0, 1)
	fill.Parent = bar
	do
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(1, 0)
		c.Parent = fill
	end
	for k = 1, 9 do
		local tick = Instance.new("Frame")
		tick.BackgroundColor3 = Color3.fromRGB(12, 12, 16)
		tick.BackgroundTransparency = 0.4
		tick.BorderSizePixel = 0
		tick.Size = UDim2.new(0, 2, 1, 0)
		tick.Position = UDim2.new(k / 10, -1, 0, 0)
		tick.ZIndex = 3
		tick.Parent = bar
	end
	function results.setBar(fraction)
		fill.Size = UDim2.fromScale(0, 1)
		tween(fill, 0.55, { Size = UDim2.fromScale(math.clamp(fraction, 0, 1), 1) }, Enum.EasingStyle.Cubic)
	end

	-- Los diamantes: el dibujo y "3 / 10", que sube al encenderse cada uno.
	local gemRow = Instance.new("Frame")
	gemRow.Name = "Diamonds"
	gemRow.BackgroundTransparency = 1
	gemRow.Size = UDim2.fromOffset(600, 30)
	gemRow.Position = UDim2.fromOffset(0, 318)
	gemRow.Parent = area
	local gemIcon = Icons.image(gemRow, "diamond", { size = UDim2.fromOffset(24, 24), pos = UDim2.new(0.5, -34, 0.5, 0) })
	local gemText = label(gemRow, { name = "Count", font = BOOK, textSize = 20, size = UDim2.fromOffset(90, 30),
		pos = UDim2.new(0.5, -18, 0, 0) })
	gemText.TextXAlignment = Enum.TextXAlignment.Left
	local gemTotal = 0
	function results.setGems(n)
		gemTotal = n
		gemRow.Visible = n > 0
		gemText.Text = string.format("0 / %d", n)
		gemIcon.ImageTransparency = 0.4
	end
	function results.fillGem(i)
		gemText.Text = string.format("%d / %d", i, gemTotal)
		gemIcon.ImageTransparency = 0
	end

	results.diamondsLabel = label(area, { name = "Detail", font = BOOK, textSize = 14, color = SOFT,
		size = UDim2.fromOffset(600, 20), pos = UDim2.fromOffset(0, 352) })
	results.best = label(area, { name = "Best", font = BOOK, textSize = 13, color = DIM,
		size = UDim2.fromOffset(600, 20), pos = UDim2.fromOffset(0, 374) })
	results.best.TextColor3 = DIM

	-- La fila de botones de contorno (LineClient elige cuáles se ven y su ancho).
	local actions = Instance.new("Frame")
	actions.Name = "Actions"
	actions.BackgroundTransparency = 1
	actions.AnchorPoint = Vector2.new(0.5, 0)
	actions.Position = UDim2.new(0.5, 0, 0, 420)
	actions.Size = UDim2.fromOffset(440, 84)
	actions.Parent = area
	local alist = Instance.new("UIListLayout")
	alist.FillDirection = Enum.FillDirection.Horizontal
	alist.HorizontalAlignment = Enum.HorizontalAlignment.Center
	alist.SortOrder = Enum.SortOrder.LayoutOrder
	alist.Padding = UDim.new(0, 10)
	alist.Parent = actions
	results.actions = actions
	results.continue = PlayScreens.button(actions, { name = "Continue", icon = "heart", text = "Continuar", order = 0 })
	results.retry = PlayScreens.button(actions, { name = "Retry", icon = "repeat", text = "Reintentar", order = 1 })
	results.toEditor = PlayScreens.button(actions, { name = "Editor", icon = "tools", text = "Editor", order = 2 })
	results.menu = PlayScreens.button(actions, { name = "Menu", icon = "home", text = "Menú", order = 3 })
	results.continue.Visible = false
	results.toEditor.Visible = false
	-- El de Continuar, con su filo de latón: es la salida buena.
	results.continue:FindFirstChildOfClass("UIStroke").Color = BRASS

	return results
end

return PlayScreens
