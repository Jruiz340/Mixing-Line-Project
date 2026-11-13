--[[
	EL PANEL DE OFERTAS de la plaza (12/11/2026; las elige Offers.luau,
	iguales para todos, y cambian cada 6 horas).

	Segunda versión, el mismo día. El dueño: "métele más trabajo de diseño
	a lo de las ofertas: debe ser llamativo, único, animado". Todo late al
	pulso de la plaza (Lobby.BEAT_BPM), como el juego:
	  - CABECERA: una estrella de latón que gira detrás de un "%", OFERTAS
	    que late, y la cuenta atrás en una pastilla (en los últimos 10
	    minutos se pone roja y tiembla). Un botón la pliega.
	  - LA DE ROBUX, EN GRANDE: un cartel de nogal con marco de latón por el
	    que pasa un brillo; va pasando sola de una oferta a otra (desliza);
	    una CINTA en diagonal con el extra (+30 % NOTAS / +50 % TIEMPO), lo
	    que te llevas ("5000 notas + 1500 de regalo"), el botón del precio
	    latiendo y, al fondo, un ECUALIZADOR que salta al ritmo.
	  - LAS DE NOTAS, COMO ENTRADAS DE CONCIERTO: tres tickets de papel con
	    la línea en ZIGZAG con los colores del diseño (la línea del juego),
	    un sello "−40 %" torcido y el precio; se compran con dos toques.
	  - PLEGADO: una pastilla con la estrella y la cuenta atrás, que sigue
	    latiendo para que no se olvide.
	Se esconde si está abierto un panel de los que salen a la derecha.

	OffersUI.start(parent, deps): deps = { UI, Skins, Offers, owns(skin),
	bought(result, skin), toast(text), avoid = { frames }, bpm }.
]]

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage:WaitForChild("DancingLine"):WaitForChild("Config"))

local OffersUI = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end
local WALNUT, WALNUT_D, WALNUT_DD = rgb(107, 68, 41), rgb(66, 42, 26), rgb(40, 26, 18)
local BRASS, BRASS_L, CREAM, PAPER = rgb(217, 164, 65), rgb(255, 214, 120), rgb(242, 234, 216), rgb(236, 224, 196)
local RIBBON, RIBBON_D, INK = rgb(176, 58, 52), rgb(118, 32, 28), rgb(58, 38, 24)
local NIGHT = rgb(24, 24, 34)

local FONT = { display = Enum.Font.GothamBlack, bold = Enum.Font.GothamBold, body = Enum.Font.GothamMedium }

local function clockText(seconds)
	seconds = math.max(0, math.floor(seconds))
	return string.format("%02d:%02d:%02d", math.floor(seconds / 3600), math.floor(seconds % 3600 / 60), seconds % 60)
end

local function thousands(n)
	local out = tostring(math.floor(n)):reverse():gsub("(%d%d%d)", "%1."):reverse()
	return (out:gsub("^%.", ""))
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
local function text(parent, str, size, font, color, props)
	local l = new("TextLabel", {
		BackgroundTransparency = 1, Text = str, TextSize = size, Font = font, TextColor3 = color,
		TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, size + 4),
	}, parent)
	for k, v in pairs(props or {}) do
		l[k] = v
	end
	return l
end

-- La estrella de latón (dos cuadrados girados) con su "%" encima.
local function star(parent, size, pos)
	local holder = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0, size, 0, size), Position = pos, AnchorPoint = Vector2.new(0.5, 0.5) }, parent)
	local rays = {}
	for k = 0, 1 do
		local sq = new("Frame", { BackgroundColor3 = BRASS, Size = UDim2.new(0.72, 0, 0.72, 0), Position = UDim2.new(0.5, 0, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = k * 45 }, holder)
		corner(sq, 3)
		new("UIGradient", { Color = ColorSequence.new(BRASS_L, BRASS), Rotation = 45 }, sq)
		table.insert(rays, sq)
	end
	local disc = new("Frame", { BackgroundColor3 = RIBBON, Size = UDim2.new(0.5, 0, 0.5, 0), Position = UDim2.new(0.5, 0, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5) }, holder)
	corner(disc, size)
	stroke(disc, BRASS_L, 1.5, 0)
	text(disc, "%", math.floor(size * 0.32), FONT.display, CREAM, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center })
	return holder, rays
end

-- La línea en zigzag con los colores de un diseño (como en la tienda).
local function zigzag(parent, skin, Skins, w)
	local pieces = {
		{ UDim2.new(0.08, 0, 0.62, 0), UDim2.new(0.36, 0, 0, w) },
		{ UDim2.new(0.44, -w, 0.24, 0), UDim2.new(0, w, 0.38, w) },
		{ UDim2.new(0.44, -w, 0.24, 0), UDim2.new(0.34, 0, 0, w) },
		{ UDim2.new(0.78, -w, 0.24, 0), UDim2.new(0, w, 0.38, w) },
	}
	for i, p in ipairs(pieces) do
		local color = BRASS
		pcall(function()
			color = Skins.lineColor(skin, nil, i) or BRASS
		end)
		local f = new("Frame", { BackgroundColor3 = color, Position = p[1], Size = p[2], BorderSizePixel = 0 }, parent)
		corner(f, 3)
		stroke(f, color:Lerp(Color3.new(0, 0, 0), 0.35), 1.5, 0.1)
	end
end

function OffersUI.start(parent, deps)
	local UI, Skins, Offers = deps.UI, deps.Skins, deps.Offers
	local player = Players.LocalPlayer
	local bpm = deps.bpm or 120

	local root = new("Frame", {
		Name = "OffersPanel", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0.2, 0), Size = UDim2.new(0, 296, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
	}, parent)
	UI.fit(root, 1280, 720, 0.6, 1)
	new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Right }, root)

	--------------------------------------------------------------------
	-- La cabecera (y el plegado)
	--------------------------------------------------------------------
	local head = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = WALNUT_DD, Size = UDim2.new(1, 0, 0, 52), LayoutOrder = 1 }, root)
	corner(head, 16)
	stroke(head, BRASS, 2.5, 0)
	new("UIGradient", { Color = ColorSequence.new(rgb(86, 56, 34), WALNUT_DD), Rotation = 90 }, head)
	local headStar, headRays = star(head, 44, UDim2.new(0, 30, 0.5, 0))
	local title = text(head, "OFERTAS", 22, FONT.display, BRASS_L, { Position = UDim2.new(0, 58, 0, 5), Size = UDim2.new(0, 140, 0, 24) })
	new("UIStroke", { Color = WALNUT_DD, Thickness = 2 }, title)
	local titleScale = new("UIScale", {}, title)
	local sub = text(head, "cambian cada 6 horas", 11, FONT.bold, rgb(200, 184, 160), { Position = UDim2.new(0, 58, 0, 30), Size = UDim2.new(0, 140, 0, 14) })
	local timerPill = new("Frame", { BackgroundColor3 = rgb(30, 20, 14), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -36, 0.5, 0), Size = UDim2.new(0, 84, 0, 26) }, head)
	corner(timerPill, 13)
	local timerStroke = stroke(timerPill, BRASS, 1.5, 0.2)
	local timer = text(timerPill, "00:00:00", 15, FONT.display, CREAM, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center })
	local chevron = text(head, "–", 18, FONT.display, BRASS_L, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.new(0, 20, 0, 22), TextXAlignment = Enum.TextXAlignment.Center })

	local body = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2 }, root)
	new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, body)

	--------------------------------------------------------------------
	-- El cartel de Robux (carrusel)
	--------------------------------------------------------------------
	local hero = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = WALNUT_D, Size = UDim2.new(1, 0, 0, 158), LayoutOrder = 1, ClipsDescendants = true }, body)
	corner(hero, 18)
	local heroStroke = stroke(hero, BRASS, 3, 0)
	new("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, rgb(96, 62, 38)), ColorSequenceKeypoint.new(0.6, WALNUT_D), ColorSequenceKeypoint.new(1, WALNUT_DD) }), Rotation = 90 }, hero)
	local heroScale = new("UIScale", {}, hero)
	-- el ecualizador del fondo
	local eq = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 10, 1, -6), Size = UDim2.new(1, -20, 0, 46) }, hero)
	local bars = {}
	for i = 1, 16 do
		local b = new("Frame", { BackgroundColor3 = BRASS, BackgroundTransparency = 0.72, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new((i - 1) / 16, 2, 1, 0), Size = UDim2.new(1 / 16, -4, 0.3, 0) }, eq)
		corner(b, 2)
		bars[i] = b
	end
	-- la diapositiva (lo que desliza)
	local slide = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, hero)
	local iconHalo = new("Frame", { BackgroundColor3 = BRASS, BackgroundTransparency = 0.82, Position = UDim2.new(0, 12, 0, 30), Size = UDim2.new(0, 70, 0, 70) }, slide)
	local icon = text(slide, "♪", 48, FONT.display, BRASS_L, { Position = UDim2.new(0, 12, 0, 30), Size = UDim2.new(0, 70, 0, 70), TextXAlignment = Enum.TextXAlignment.Center })
	corner(iconHalo, 35)
	local kicker = text(slide, "OFERTA ROBUX", 11, FONT.display, BRASS, { Position = UDim2.new(0, 92, 0, 40), Size = UDim2.new(1, -100, 0, 14) })
	local name = text(slide, "", 19, FONT.display, CREAM, { Position = UDim2.new(0, 92, 0, 54), Size = UDim2.new(1, -100, 0, 22), TextTruncate = Enum.TextTruncate.AtEnd })
	local gift = text(slide, "", 13, FONT.bold, BRASS_L, { Position = UDim2.new(0, 92, 0, 78), Size = UDim2.new(1, -100, 0, 32), TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
	local priceBtn = new("Frame", { BackgroundColor3 = BRASS, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12, 1, -12), Size = UDim2.new(0, 128, 0, 34) }, slide)
	corner(priceBtn, 12)
	new("UIGradient", { Color = ColorSequence.new(BRASS_L, BRASS), Rotation = 90 }, priceBtn)
	stroke(priceBtn, rgb(120, 82, 24), 2, 0)
	local priceScale = new("UIScale", {}, priceBtn)
	local price = text(priceBtn, "", 16, FONT.display, INK, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center })
	-- la cinta en diagonal con el extra
	local ribbon = new("Frame", { BackgroundColor3 = RIBBON, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -70, 0, 18), Size = UDim2.new(0, 120, 0, 22), Rotation = 6, ZIndex = 5 }, hero)
	corner(ribbon, 6)
	stroke(ribbon, RIBBON_D, 2, 0)
	local ribbonText = text(ribbon, "", 11, FONT.display, CREAM, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 6 })
	-- el brillo que pasa
	local shine = new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0, Size = UDim2.fromScale(1, 1), ZIndex = 4 }, hero)
	corner(shine, 18)
	local shineGrad = new("UIGradient", {
		Rotation = 20,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.42, 1), NumberSequenceKeypoint.new(0.5, 0.8),
			NumberSequenceKeypoint.new(0.58, 1), NumberSequenceKeypoint.new(1, 1),
		}),
	}, shine)
	-- los puntitos de qué oferta es
	local dots = new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -14), Size = UDim2.new(0, 60, 0, 8), ZIndex = 5 }, hero)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6) }, dots)

	--------------------------------------------------------------------
	-- Las entradas de concierto (notas)
	--------------------------------------------------------------------
	local tickets = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 132), LayoutOrder = 2 }, body)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, tickets)

	--------------------------------------------------------------------
	-- Datos
	--------------------------------------------------------------------
	local cur = nil
	local robuxIndex = 1
	local ticketParts = {}
	local folded = false

	local function showRobux(i, animate)
		if not cur or #cur.robux == 0 then
			hero.Visible = false
			return
		end
		hero.Visible = true
		robuxIndex = (i - 1) % #cur.robux + 1
		local o = cur.robux[robuxIndex]
		local p = o.product
		icon.Text = p.icon or "♪"
		name.Text = p.name or ""
		if o.kind == "time" then
			ribbonText.Text = string.format("+%d %% TIEMPO", o.bonus * 100)
			gift.Text = string.format("%d min en vez de %d", math.floor((p.seconds or 0) * (1 + o.bonus) / 60), math.floor((p.seconds or 0) / 60))
		else
			ribbonText.Text = string.format("+%d %% NOTAS", o.bonus * 100)
			local extra = math.floor((p.notas or 0) * o.bonus + 0.5)
			gift.Text = string.format("♪ %s + %s de regalo", thousands(p.notas or 0), thousands(extra))
		end
		price.Text = "R$ " .. thousands(p.price or 0) .. "  ·  ¡YA!"
		for k, d in ipairs(dots:GetChildren()) do
			if d:IsA("Frame") then
				d.BackgroundTransparency = (tonumber(d.Name) == robuxIndex) and 0 or 0.6
			end
		end
		if animate then
			slide.Position = UDim2.new(1, 0, 0, 0)
			TweenService:Create(slide, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.new(0, 0, 0, 0) }):Play()
		end
	end

	hero.Activated:Connect(function()
		local o = cur and cur.robux[robuxIndex]
		if o and (o.product.id or 0) ~= 0 then
			MarketplaceService:PromptProductPurchase(player, o.product.id)
		end
	end)

	local function ticket(o, order)
		local skin = o.skin
		local t = new("TextButton", { Name = "Ticket", Text = "", AutoButtonColor = false, BackgroundColor3 = PAPER, Size = UDim2.new(1 / 3, -4, 1, 0), LayoutOrder = order, ClipsDescendants = false }, tickets)
		corner(t, 10)
		stroke(t, rgb(150, 112, 76), 1.5, 0)
		local scale = new("UIScale", {}, t)
		-- la ventana oscura con la línea en zigzag
		local win = new("Frame", { BackgroundColor3 = NIGHT, Position = UDim2.new(0, 6, 0, 6), Size = UDim2.new(1, -12, 0, 44) }, t)
		corner(win, 7)
		new("UIGradient", { Color = ColorSequence.new(rgb(46, 46, 64), NIGHT), Rotation = 90 }, win)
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
				BackgroundTransparency = 1, Image = sheet.image, ScaleType = Enum.ScaleType.Fit,
				ImageRectOffset = Vector2.new((index % cols) * cell.X, math.floor(index / cols) * cell.Y), ImageRectSize = sheet.crop or cell,
				Size = UDim2.new(1, 0, 1, 0),
			}, win)
		elseif Skins.kindOf(skin) == "line" then
			zigzag(win, skin, Skins, 6)
		else
			text(win, skin.icon or "✨", 24, FONT.display, BRASS_L, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center })
		end
		-- la línea de puntos del troquel
		for k = 0, 9 do
			local dot = new("Frame", { BackgroundColor3 = rgb(190, 172, 140), BorderSizePixel = 0, Size = UDim2.new(0, 4, 0, 2), Position = UDim2.new(k / 10, 3, 0, 56) }, t)
			dot.BackgroundTransparency = 0.2
		end
		text(t, skin.name or "", 12, FONT.display, INK, { Position = UDim2.new(0, 6, 0, 62), Size = UDim2.new(1, -12, 0, 28), TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Top })
		local was = text(t, "♪ " .. thousands(o.was), 10, FONT.bold, rgb(150, 124, 100), { Position = UDim2.new(0, 0, 0, 92), Size = UDim2.new(1, 0, 0, 12), TextXAlignment = Enum.TextXAlignment.Center })
		local cross = new("Frame", { BackgroundColor3 = RIBBON, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 98), Size = UDim2.new(0, 40, 0, 1.5) }, t)
		local buy = new("Frame", { BackgroundColor3 = BRASS, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -6), Size = UDim2.new(1, -12, 0, 22) }, t)
		corner(buy, 8)
		local buyText = text(buy, "", 13, FONT.display, INK, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center })
		-- el sello torcido
		local stamp = new("Frame", { BackgroundColor3 = RIBBON, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -8, 0, 8), Size = UDim2.new(0, 46, 0, 22), Rotation = 14, ZIndex = 5 }, t)
		corner(stamp, 6)
		stroke(stamp, CREAM, 1.5, 0)
		text(stamp, string.format("−%d%%", o.off), 12, FONT.display, CREAM, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 6 })
		local stampScale = new("UIScale", {}, stamp)
		local armed = false
		local function show()
			if deps.owns(skin) then
				buyText.Text = "✓ TUYA"
				buy.BackgroundColor3 = rgb(62, 154, 136)
				stamp.Visible = false
			else
				buyText.Text = armed and "¿SEGURO?" or ("♪ " .. thousands(o.price))
				buy.BackgroundColor3 = armed and RIBBON or BRASS
				buyText.TextColor3 = armed and CREAM or INK
			end
		end
		show()
		t.Activated:Connect(function()
			if deps.owns(skin) then
				return
			end
			scale.Scale = 0.92
			TweenService:Create(scale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
			if not armed then
				armed = true
				show()
				task.delay(3, function()
					armed = false
					show()
				end)
				return
			end
			armed = false
			local ok, result = pcall(function()
				return ReplicatedStorage.DancingLine.Remotes.BuySkin:InvokeServer(skin.id)
			end)
			if ok and typeof(result) == "table" and result.ok then
				deps.bought(result, skin)
				deps.toast(string.format("¡%s es tuya! (♪ %s)", skin.name, thousands(o.price)))
			else
				deps.toast(ok and typeof(result) == "table" and tostring(result.error or "No se pudo comprar") or "No se pudo comprar")
			end
			show()
		end)
		table.insert(ticketParts, { stampScale = stampScale, index = order, was = was, cross = cross })
	end

	local shownSlot = nil
	local function rebuild()
		cur = Offers.current(os.time())
		shownSlot = cur.slot
		for _, c in ipairs(tickets:GetChildren()) do
			if c:IsA("GuiObject") then
				c:Destroy()
			end
		end
		for _, c in ipairs(dots:GetChildren()) do
			if c:IsA("GuiObject") then
				c:Destroy()
			end
		end
		ticketParts = {}
		for i = 1, #cur.robux do
			local d = new("Frame", { Name = tostring(i), BackgroundColor3 = BRASS_L, Size = UDim2.new(0, 8, 0, 8) }, dots)
			corner(d, 4)
		end
		for i, o in ipairs(cur.notas) do
			ticket(o, i)
		end
		tickets.Visible = #cur.notas > 0
		showRobux(1, true)
	end
	rebuild()

	local function setFolded(v)
		folded = v
		body.Visible = not v
		chevron.Text = v and "+" or "–" -- (la fuente no tiene flechas)
		sub.Text = v and "toca para verlas" or "cambian cada 6 horas"
	end
	head.Activated:Connect(function()
		setFolded(not folded)
	end)
	setFolded(false)

	--------------------------------------------------------------------
	-- Lo que se mueve (al pulso)
	--------------------------------------------------------------------
	local lastSlide = os.clock()
	local lastSecond = -1
	local conn
	conn = RunService.RenderStepped:Connect(function()
		if not root.Parent then
			conn:Disconnect()
			return
		end
		if not root.Visible or not parent.Visible then
			return
		end
		local now = os.clock()
		local beat = (now * bpm / 60) % 1
		local kick = (1 - beat) ^ 3 -- golpe seco y se apaga
		-- la estrella gira y late
		for k, sq in ipairs(headRays) do
			sq.Rotation = k * 45 + now * 40
		end
		headStar.Size = UDim2.new(0, 44 + kick * 6, 0, 44 + kick * 6)
		titleScale.Scale = 1 + kick * 0.06
		if not folded then
			-- el brillo pasa cada 3 s
			shineGrad.Offset = Vector2.new(((now % 3) / 3) * 2.4 - 1.2, 0)
			heroStroke.Color = BRASS:Lerp(BRASS_L, kick * 0.8)
			priceScale.Scale = 1 + kick * 0.08
			icon.Rotation = math.sin(now * 2) * 6
			iconHalo.Size = UDim2.new(0, 70 + kick * 10, 0, 70 + kick * 10)
			iconHalo.Position = UDim2.new(0, 12 - kick * 5, 0, 30 - kick * 5)
			for i, b in ipairs(bars) do
				local h = 0.18 + 0.55 * kick * (0.5 + 0.5 * math.sin(i * 1.7 + math.floor(now * bpm / 60) * 2.3)) + 0.12 * math.sin(now * 3 + i)
				b.Size = UDim2.new(1 / 16, -4, math.clamp(h, 0.08, 1), 0)
			end
			for _, tp in ipairs(ticketParts) do
				local local_ = ((now * bpm / 60) + tp.index * 0.33) % 1
				tp.stampScale.Scale = 1 + (1 - local_) ^ 4 * 0.12
			end
			-- pasa sola a la siguiente oferta de Robux
			if cur and #cur.robux > 1 and now - lastSlide > 4.5 then
				lastSlide = now
				showRobux(robuxIndex + 1, true)
			end
		end
		-- la cuenta atrás (y la tanda nueva)
		local sec = os.time()
		if sec ~= lastSecond then
			lastSecond = sec
			if Offers.slot(sec) ~= shownSlot then
				rebuild()
			end
			local left = Offers.remaining(sec)
			timer.Text = clockText(left)
			local urgent = left < 600
			timer.TextColor3 = urgent and rgb(255, 150, 130) or CREAM
			timerStroke.Color = urgent and RIBBON or BRASS
		end
		if Offers.remaining(os.time()) < 600 then
			timerPill.Rotation = math.sin(now * 30) * 2.5 * kick
		else
			timerPill.Rotation = 0
		end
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

	return { panel = root, rebuild = rebuild, fold = setFolded }
end

return OffersUI
