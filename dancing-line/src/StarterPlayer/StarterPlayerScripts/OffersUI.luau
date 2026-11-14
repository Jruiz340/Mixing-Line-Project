--[[
	EL PANEL DE OFERTAS de la plaza (cuarta versión, 13/11/2026; las elige
	Offers.luau, iguales para todos, cada 6 h).

	El dueño, de la tercera (un nivel en miniatura con una línea que corría
	y el borde latiendo al pulso): "se me hace horrible, no me cuadra para
	nada y es estroboso". Esta es un ESCAPARATE TRANQUILO, del mismo nogal
	y latón que el menú y la tienda Premium:
	  - arriba, "OFERTAS" y cuánto falta para que cambien, con un filo de
	    latón que se va llenando (cambia una vez por segundo, sin parpadear);
	  - dos TARJETAS grandes para las de Robux (las que más se tienen que
	    ver): icono en su hueco, el extra en letras de latón, nombre, lo que
	    das y el precio en una pastilla;
	  - "CON NOTAS": tres FILAS con la foto del diseño, el precio de antes
	    tachado, el descuento y el precio nuevo.
	Nada se mueve solo: solo responde al pasar el ratón o al tocar. Un toque
	en una fila de notas pide confirmación ("¿Seguro?") y el segundo compra.
	Se pliega tocando la cabecera y se esconde si hay un panel a la derecha.

	OffersUI.start(parent, deps): deps = { UI, Skins, Offers, owns(skin),
	bought(result, skin), toast(text), avoid = { frames } }.
]]

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage:WaitForChild("DancingLine"):WaitForChild("Config"))

local OffersUI = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end
-- el nogal y el latón del menú (UI.paletteFor, MenuArt, PremiumShop)
local WALNUT, WALNUT_L, WALNUT_D, WALNUT_DD = rgb(62, 41, 27), rgb(86, 58, 38), rgb(46, 31, 21), rgb(30, 20, 14)
local BRASS, BRASS_L, BRASS_D = rgb(217, 164, 65), rgb(255, 214, 120), rgb(150, 104, 30)
local CREAM, MUTED, INK = rgb(242, 234, 216), rgb(196, 178, 152), rgb(36, 24, 10)
local LINE = rgb(232, 87, 74)
local FONT = { display = Enum.Font.GothamBlack, bold = Enum.Font.GothamBold, body = Enum.Font.GothamMedium }
local W = 292

local function thousands(n)
	local out = tostring(math.floor(n)):reverse():gsub("(%d%d%d)", "%1."):reverse()
	return (out:gsub("^%.", ""))
end
local function clockText(seconds)
	seconds = math.max(0, math.floor(seconds))
	local h, m, s = math.floor(seconds / 3600), math.floor(seconds % 3600 / 60), seconds % 60
	if h > 0 then
		return string.format("%d h %02d min", h, m)
	end
	return string.format("%d:%02d", m, s)
end

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do
		o[k] = v
	end
	o.Parent = parent
	return o
end
local function corner(o, r)
	new("UICorner", { CornerRadius = UDim.new(0, r) }, o)
end
local function stroke(o, color, thick, alpha)
	return new("UIStroke", { Color = color, Thickness = thick, Transparency = alpha or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
end
local function gradient(o, top, bottom)
	return new("UIGradient", { Color = ColorSequence.new(top, bottom), Rotation = 90 }, o)
end
local function label(parent, str, size, font, color, props)
	local l = new("TextLabel", {
		BackgroundTransparency = 1, Text = str, TextSize = size, Font = font, TextColor3 = color,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
		Size = UDim2.new(1, 0, 0, size + 4),
	}, parent)
	for k, v in pairs(props or {}) do
		l[k] = v
	end
	return l
end
local function hex(c)
	return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end

-- La línea en zigzag con los colores de un diseño (como en la tienda).
local function zigzag(parent, skin, Skins, w)
	local pieces = {
		{ UDim2.new(0.12, 0, 0.6, 0), UDim2.new(0.34, 0, 0, w) },
		{ UDim2.new(0.46, -w, 0.28, 0), UDim2.new(0, w, 0.32, w) },
		{ UDim2.new(0.46, -w, 0.28, 0), UDim2.new(0.38, 0, 0, w) },
	}
	for i, p in ipairs(pieces) do
		local color = BRASS
		pcall(function()
			color = Skins.lineColor(skin, nil, i) or BRASS
		end)
		local f = new("Frame", { BackgroundColor3 = color, Position = p[1], Size = p[2], BorderSizePixel = 0, ZIndex = 4 }, parent)
		corner(f, 2)
	end
end

-- La foto o el dibujo de un diseño de notas, dentro de `holder`.
local function picture(holder, skin, Skins)
	local sheet = Config.figureSheet
	if skin.figure and sheet and sheet.image and sheet.image ~= "" then
		local index = 0
		for k, fig in ipairs(Skins.FIGURES) do
			if fig[1] == skin.figure then
				index = k - 1
			end
		end
		local cols = sheet.columns or 6
		local cell = sheet.cell or Vector2.new(168, 165)
		new("ImageLabel", {
			BackgroundTransparency = 1, Image = sheet.image, ScaleType = Enum.ScaleType.Fit, ZIndex = 4,
			ImageRectOffset = Vector2.new((index % cols) * cell.X, math.floor(index / cols) * cell.Y), ImageRectSize = sheet.crop or cell,
			Size = UDim2.fromScale(1, 1),
		}, holder)
	elseif Skins.kindOf(skin) == "line" then
		zigzag(holder, skin, Skins, 4)
	else
		-- un emoji suelto: Icons.watch lo cambia por su dibujo
		label(holder, skin.icon or "✨", 20, FONT.display, BRASS_L, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 4 })
	end
end

-- Al pasar el ratón: el borde se aclara y la tarjeta sube un pelo; al
-- apretar, baja. Nada más (nada late solo).
local function hoverable(button, edge, base, hot)
	local scale = new("UIScale", {}, button)
	local function to(value, seconds)
		TweenService:Create(scale, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = value }):Play()
	end
	button.MouseEnter:Connect(function()
		edge.Color = hot
		to(1.02, 0.15)
	end)
	button.MouseLeave:Connect(function()
		edge.Color = base
		to(1, 0.15)
	end)
	button.MouseButton1Down:Connect(function()
		to(0.97, 0.06)
	end)
	button.MouseButton1Up:Connect(function()
		to(1, 0.2)
	end)
end

-- Una pastilla de precio de latón (o apagada, si ya es tuyo).
local function pricePill(parent, width)
	local pill = new("Frame", {
		BackgroundColor3 = BRASS, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.new(0, width, 0, 30), ZIndex = 3,
	}, parent)
	corner(pill, 9)
	local grad = gradient(pill, BRASS_L, BRASS)
	local edge = stroke(pill, BRASS_D, 1.5, 0)
	local text = label(pill, "", 14, FONT.display, INK, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 4 })
	return {
		frame = pill,
		text = text,
		set = function(str, mode)
			text.Text = str
			if mode == "owned" then
				pill.BackgroundColor3 = WALNUT_DD
				grad.Enabled = false
				edge.Color = rgb(96, 70, 46)
				text.TextColor3 = MUTED
			elseif mode == "confirm" then
				pill.BackgroundColor3 = LINE
				grad.Enabled = false
				edge.Color = rgb(255, 170, 150)
				text.TextColor3 = CREAM
			else
				pill.BackgroundColor3 = BRASS
				grad.Enabled = true
				edge.Color = BRASS_D
				text.TextColor3 = INK
			end
		end,
	}
end

function OffersUI.start(parent, deps)
	local UI, Skins, Offers = deps.UI, deps.Skins, deps.Offers
	local player = Players.LocalPlayer

	local root = new("Frame", {
		Name = "OffersPanel", BackgroundColor3 = WALNUT, AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0.17, 0), Size = UDim2.new(0, W, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
	}, parent)
	corner(root, 16)
	gradient(root, WALNUT_L, WALNUT_D)
	stroke(root, BRASS, 2, 0.1)
	UI.fit(root, 1280, 720, 0.6, 1)
	new("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, root)
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }, root)

	--------------------------------------------------------------------
	-- La cabecera: título, cuánto falta y el filo de latón que se llena
	--------------------------------------------------------------------
	local head = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 42), LayoutOrder = 1 }, root)
	label(head, "OFERTAS", 18, FONT.display, BRASS_L, { Position = UDim2.new(0, 2, 0, 0), Size = UDim2.new(1, -30, 0, 22) })
	local timer = label(head, "", 11, FONT.bold, MUTED, { Position = UDim2.new(0, 2, 0, 21), Size = UDim2.new(1, -30, 0, 14) })
	local fold = label(head, "–", 18, FONT.display, BRASS_L, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0, 22, 0, 22), TextXAlignment = Enum.TextXAlignment.Center })
	local track = new("Frame", { BackgroundColor3 = WALNUT_DD, BorderSizePixel = 0, Position = UDim2.new(0, 2, 1, -3), Size = UDim2.new(1, -4, 0, 3) }, head)
	corner(track, 2)
	local fill = new("Frame", { BackgroundColor3 = BRASS, BorderSizePixel = 0, Size = UDim2.new(0, 0, 1, 0) }, track)
	corner(fill, 2)

	local body = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2 }, root)
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) }, body)

	local cur, shownSlot = nil, nil
	local rows = {}

	-- Una tarjeta grande de Robux.
	local function robuxCard(order, offer)
		local p = offer.product
		local card = new("TextButton", {
			Text = "", AutoButtonColor = false, BackgroundColor3 = WALNUT_L, Size = UDim2.new(1, 0, 0, 74), LayoutOrder = order,
		}, body)
		corner(card, 12)
		gradient(card, rgb(104, 70, 44), rgb(64, 42, 28))
		local edge = stroke(card, BRASS_D, 1.5, 0)
		hoverable(card, edge, BRASS_D, BRASS_L)
		-- el hueco del icono
		local well = new("Frame", { BackgroundColor3 = WALNUT_DD, Position = UDim2.new(0, 10, 0.5, -27), Size = UDim2.new(0, 54, 0, 54), ZIndex = 2 }, card)
		corner(well, 10)
		stroke(well, BRASS_D, 1, 0.2)
		label(well, p.icon or "♪", 28, FONT.display, BRASS_L, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 3 })
		-- el extra, el nombre y lo que das
		local extra, what
		if offer.kind == "time" then
			extra = string.format("+%d %% DE TIEMPO", math.floor(offer.bonus * 100 + 0.5))
			what = string.format("%d min en vez de %d", math.floor((p.seconds or 0) * (1 + offer.bonus) / 60), math.floor((p.seconds or 0) / 60))
		else
			extra = string.format("+%d %% DE NOTAS", math.floor(offer.bonus * 100 + 0.5))
			what = string.format("♪ %s + %s de regalo", thousands(p.notas or 0), thousands(math.floor((p.notas or 0) * offer.bonus + 0.5)))
		end
		local textW = UDim2.new(1, -150, 0, 0)
		label(card, extra, 10, FONT.display, BRASS, { Position = UDim2.new(0, 74, 0, 11), Size = textW + UDim2.new(0, 0, 0, 12), ZIndex = 2 })
		-- el nombre encoge para caber entero ("Suerte de pesca x3")
		local name = label(card, p.name or "", 15, FONT.display, CREAM, { Position = UDim2.new(0, 74, 0, 25), Size = textW + UDim2.new(0, 0, 0, 18), TextScaled = true, ZIndex = 2 })
		new("UITextSizeConstraint", { MaxTextSize = 15, MinTextSize = 10 }, name)
		label(card, what, 11, FONT.bold, MUTED, { Position = UDim2.new(0, 74, 0, 46), Size = textW + UDim2.new(0, 0, 0, 14), TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 2 })
		local pill = pricePill(card, 66)
		pill.set("R$ " .. thousands(p.price or 0))
		card.Activated:Connect(function()
			if (p.id or 0) ~= 0 then
				MarketplaceService:PromptProductPurchase(player, p.id)
			end
		end)
		return card
	end

	-- Una fila de notas: foto, nombre, antes tachado y descuento, precio.
	local function notasRow(order, offer)
		local row = new("TextButton", {
			Text = "", AutoButtonColor = false, BackgroundColor3 = WALNUT_D, Size = UDim2.new(1, 0, 0, 50), LayoutOrder = order,
		}, body)
		corner(row, 10)
		local edge = stroke(row, rgb(96, 70, 46), 1, 0)
		hoverable(row, edge, rgb(96, 70, 46), BRASS)
		local thumb = new("Frame", { BackgroundColor3 = WALNUT_DD, Position = UDim2.new(0, 6, 0.5, -19), Size = UDim2.new(0, 38, 0, 38), ClipsDescendants = true, ZIndex = 2 }, row)
		corner(thumb, 8)
		picture(thumb, offer.skin, Skins)
		local name = label(row, offer.skin.name or "", 13, FONT.display, CREAM, { Position = UDim2.new(0, 52, 0, 7), Size = UDim2.new(1, -136, 0, 17), TextScaled = true, ZIndex = 2 })
		new("UITextSizeConstraint", { MaxTextSize = 13, MinTextSize = 9 }, name)
		label(row, string.format('<s>♪ %s</s>   <font color="%s">−%d %%</font>', thousands(offer.was), hex(LINE), offer.off), 11, FONT.bold, MUTED, {
			Position = UDim2.new(0, 52, 0, 26), Size = UDim2.new(1, -136, 0, 15), RichText = true, ZIndex = 2,
		})
		local pill = pricePill(row, 72)
		local armed = false
		local function refresh()
			armed = false
			if deps.owns(offer.skin) then
				pill.set("TUYA ✓", "owned")
			else
				pill.set("♪ " .. thousands(offer.price))
			end
		end
		refresh()
		row.Activated:Connect(function()
			if deps.owns(offer.skin) then
				return
			end
			if not armed then
				armed = true
				pill.set("¿Seguro?", "confirm")
				task.delay(3, function()
					if armed and row.Parent then
						refresh()
					end
				end)
				return
			end
			armed = false
			local ok, result = pcall(function()
				return ReplicatedStorage.DancingLine.Remotes.BuySkin:InvokeServer(offer.skin.id)
			end)
			if ok and typeof(result) == "table" and result.ok then
				deps.bought(result, offer.skin)
				deps.toast(string.format("¡%s es tuya! (♪ %s)", offer.skin.name, thousands(offer.price)))
			else
				deps.toast(ok and typeof(result) == "table" and tostring(result.error or "No se pudo comprar") or "No se pudo comprar")
			end
			refresh()
		end)
		return row
	end

	local function rebuild()
		cur = Offers.current(os.time())
		shownSlot = cur.slot
		for _, r in ipairs(rows) do
			r:Destroy()
		end
		rows = {}
		local order = 1
		for _, offer in ipairs(cur.robux) do
			table.insert(rows, robuxCard(order, offer))
			order += 1
		end
		if #cur.notas > 0 then
			-- la cabecera de la sección: versalitas y un filo de latón
			local sec = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 20), LayoutOrder = order }, body)
			local caps = label(sec, UI.sectionCaps("Con notas"), 10, FONT.bold, BRASS, {
				AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0), Position = UDim2.new(0, 2, 0, 0),
			})
			local capsW = TextService:GetTextSize(caps.Text, 10, FONT.bold, Vector2.new(1000, 20)).X
			new("Frame", {
				BackgroundColor3 = BRASS_D, BackgroundTransparency = 0.3, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.new(1, -(capsW + 14), 0, 1),
			}, sec)
			table.insert(rows, sec)
			order += 1
		end
		for _, offer in ipairs(cur.notas) do
			table.insert(rows, notasRow(order, offer))
			order += 1
		end
	end
	rebuild()

	local folded = false
	head.Activated:Connect(function()
		folded = not folded
		body.Visible = not folded
		fold.Text = folded and "+" or "–"
	end)

	-- Una vez por segundo: el reloj, el filo y, si toca, la tanda nueva.
	local lastSecond = -1
	local conn
	conn = RunService.Heartbeat:Connect(function()
		if not root.Parent then
			conn:Disconnect()
			return
		end
		local sec = os.time()
		if sec == lastSecond then
			return
		end
		lastSecond = sec
		if Offers.slot(sec) ~= shownSlot then
			rebuild()
		end
		local left = Offers.remaining(sec)
		fill.Size = UDim2.new(1 - left / Offers.PERIOD, 0, 1, 0)
		timer.Text = "Cambian en " .. clockText(left)
		timer.TextColor3 = left < 600 and rgb(255, 150, 130) or MUTED
	end)

	-- esconderse si hay un panel a la derecha
	task.spawn(function()
		while root.Parent do
			local blocked = false
			for _, f in ipairs(deps.avoid or {}) do
				if f and f.Visible then
					blocked = true
				end
			end
			root.Visible = not blocked
			task.wait(0.3)
		end
	end)

	return { panel = root, rebuild = rebuild }
end

return OffersUI
