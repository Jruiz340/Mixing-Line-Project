--[[
	EL PANEL DE OFERTAS de la plaza: LAS OFERTAS SON UN NIVEL (12/11/2026,
	tercera versión; las elige Offers.luau, iguales para todos, cada 6 h).

	El dueño, tras la segunda: "mejora aún más lo de las ofertas, diseña algo
	único". Ahora el panel es un NIVEL EN MINIATURA del propio juego:
	  - un escenario de noche con estrellas y un CAMINO EN ZIGZAG de losas
	    (los dos ejes isométricos, como en el juego);
	  - las ofertas están en las esquinas del camino: las de ROBUX son
	    CORONAS de latón grandes (con su icono, el precio y el extra), las de
	    NOTAS son DIAMANTES (con la línea en zigzag de sus colores o la foto
	    del personaje y el descuento);
	  - una LÍNEA recorre el camino sin parar, al pulso de la plaza; al
	    llegar a una oferta, esa oferta salta con chispas y se enseña abajo
	    en grande, con su botón de comprar (tocar una oferta la elige a mano);
	  - la cuenta atrás es la BARRA DE LA CANCIÓN del nivel: cuando se
	    acaba, cambian las ofertas.
	Se pliega tocando la cabecera y se esconde si hay un panel a la derecha.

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
local WALNUT_D, WALNUT_DD = rgb(66, 42, 26), rgb(40, 26, 18)
local BRASS, BRASS_L, BRASS_D, CREAM = rgb(217, 164, 65), rgb(255, 214, 120), rgb(150, 104, 30), rgb(242, 234, 216)
local NIGHT_T, NIGHT_B = rgb(40, 36, 62), rgb(18, 18, 30)
local ROAD, ROAD_EDGE = rgb(204, 194, 214), rgb(122, 112, 136)
local LINE = rgb(232, 87, 74)
local GEM, GEM_D = rgb(120, 200, 230), rgb(52, 120, 160)
local RED, INK = rgb(176, 58, 52), rgb(58, 38, 24)
local FONT = { display = Enum.Font.GothamBlack, bold = Enum.Font.GothamBold }

local function thousands(n)
	local out = tostring(math.floor(n)):reverse():gsub("(%d%d%d)", "%1."):reverse()
	return (out:gsub("^%.", ""))
end
local function clockText(seconds)
	seconds = math.max(0, math.floor(seconds))
	return string.format("%02d:%02d:%02d", math.floor(seconds / 3600), math.floor(seconds % 3600 / 60), seconds % 60)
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
		TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, 0, 0, size + 4),
	}, parent)
	for k, v in pairs(props or {}) do
		l[k] = v
	end
	return l
end
local function bar(parent, a, b, width, color, z, alpha)
	local mid, d = (a + b) / 2, b - a
	return new("Frame", {
		BackgroundColor3 = color, BackgroundTransparency = alpha or 0, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.new(0, d.Magnitude, 0, width), Position = UDim2.new(0, mid.X, 0, mid.Y), Rotation = math.deg(math.atan2(d.Y, d.X)), ZIndex = z,
	}, parent)
end
local function dot(parent, at, size, color, z, alpha)
	local f = new("Frame", {
		BackgroundColor3 = color, BackgroundTransparency = alpha or 0, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.new(0, size, 0, size), Position = UDim2.new(0, at.X, 0, at.Y), ZIndex = z,
	}, parent)
	corner(f, size)
	return f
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
		local f = new("Frame", { BackgroundColor3 = color, Position = p[1], Size = p[2], BorderSizePixel = 0, ZIndex = 9 }, parent)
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
			BackgroundTransparency = 1, Image = sheet.image, ScaleType = Enum.ScaleType.Fit, ZIndex = 9,
			ImageRectOffset = Vector2.new((index % cols) * cell.X, math.floor(index / cols) * cell.Y), ImageRectSize = sheet.crop or cell,
			Size = UDim2.fromScale(1, 1),
		}, holder)
	elseif Skins.kindOf(skin) == "line" then
		zigzag(holder, skin, Skins, 4)
	else
		text(holder, skin.icon or "✨", 18, FONT.display, BRASS_L, { Size = UDim2.fromScale(1, 1), ZIndex = 9 })
	end
end

function OffersUI.start(parent, deps)
	local UI, Skins, Offers = deps.UI, deps.Skins, deps.Offers
	local player = Players.LocalPlayer
	local bpm = deps.bpm or 120
	local W = 300

	local root = new("Frame", {
		Name = "OffersPanel", BackgroundColor3 = WALNUT_DD, AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0.17, 0), Size = UDim2.new(0, W, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
	}, parent)
	corner(root, 18)
	local rootStroke = stroke(root, BRASS, 3, 0)
	UI.fit(root, 1280, 720, 0.6, 1)
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, root)

	--------------------------------------------------------------------
	-- La cabecera: el título del "nivel" y la barra de la canción
	--------------------------------------------------------------------
	local head = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 58), LayoutOrder = 1 }, root)
	local title = text(head, "OFERTAS", 21, FONT.display, BRASS_L, { Position = UDim2.new(0, 14, 0, 7), Size = UDim2.new(0, 160, 0, 24), TextXAlignment = Enum.TextXAlignment.Left })
	new("UIStroke", { Color = WALNUT_DD, Thickness = 2 }, title)
	local titleScale = new("UIScale", {}, title)
	local level = text(head, "NIVEL: EL MERCADILLO", 10, FONT.bold, rgb(200, 184, 160), { Position = UDim2.new(0, 14, 0, 30), Size = UDim2.new(0, 170, 0, 12), TextXAlignment = Enum.TextXAlignment.Left })
	local timer = text(head, "", 13, FONT.display, CREAM, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -36, 0, 9), Size = UDim2.new(0, 110, 0, 18), TextXAlignment = Enum.TextXAlignment.Right })
	local fold = text(head, "–", 20, FONT.display, BRASS_L, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 6), Size = UDim2.new(0, 20, 0, 22) })
	-- la barra de la canción (lo que queda de la tanda)
	local track = new("Frame", { BackgroundColor3 = rgb(24, 16, 10), BorderSizePixel = 0, Position = UDim2.new(0, 14, 0, 46), Size = UDim2.new(1, -28, 0, 6) }, head)
	corner(track, 3)
	local fill = new("Frame", { BackgroundColor3 = LINE, BorderSizePixel = 0, Size = UDim2.new(0, 0, 1, 0) }, track)
	corner(fill, 3)
	local fillHead = new("Frame", { BackgroundColor3 = CREAM, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(0, 10, 0, 10), ZIndex = 3 }, track)
	corner(fillHead, 2)

	local body = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2 }, root)
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, body)

	--------------------------------------------------------------------
	-- El escenario: noche, estrellas, el camino en zigzag
	--------------------------------------------------------------------
	local stageH = 280
	local stage = new("Frame", { BackgroundColor3 = NIGHT_B, Size = UDim2.new(1, -16, 0, stageH), Position = UDim2.new(0, 8, 0, 0), LayoutOrder = 1, ClipsDescendants = true }, body)
	local stageWrap = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, stageH + 6), LayoutOrder = 1 }, body)
	stage.Parent = stageWrap
	corner(stage, 14)
	new("UIGradient", { Color = ColorSequence.new(NIGHT_T, NIGHT_B), Rotation = 90 }, stage)
	stroke(stage, rgb(90, 70, 50), 2, 0)
	local stars = {}
	do
		local rng = Random.new(3)
		for i = 1, 26 do
			local s = rng:NextInteger(1, 2)
			stars[i] = { f = new("Frame", { BackgroundColor3 = CREAM, BorderSizePixel = 0, Size = UDim2.new(0, s, 0, s), Position = UDim2.new(rng:NextNumber(), 0, rng:NextNumber() * 0.8, 0), ZIndex = 2 }, stage), phase = rng:NextNumber() * 6.28 }
		end
	end
	-- los vértices del camino (dos ejes isométricos: subir a la derecha y a la izquierda)
	local P = {
		Vector2.new(95, 309), Vector2.new(189, 262), Vector2.new(95, 215), Vector2.new(189, 168),
		Vector2.new(95, 121), Vector2.new(189, 74), Vector2.new(283, 27),
	}
	local segLen, total = {}, 0
	for i = 1, #P - 1 do
		segLen[i] = (P[i + 1] - P[i]).Magnitude
		total += segLen[i]
	end
	local ROADW, LINEW = 20, 8
	for i = 1, #P - 1 do
		bar(stage, P[i] + Vector2.new(0, 4), P[i + 1] + Vector2.new(0, 4), ROADW, rgb(8, 8, 14), 3, 0.4)
	end
	for i = 1, #P - 1 do
		bar(stage, P[i], P[i + 1], ROADW + 3, ROAD_EDGE, 3)
		dot(stage, P[i], ROADW + 3, ROAD_EDGE, 3)
	end
	for i = 1, #P - 1 do
		bar(stage, P[i], P[i + 1], ROADW, ROAD, 3)
		dot(stage, P[i], ROADW, ROAD, 3)
	end
	-- la línea
	local segs, joints = {}, {}
	for i = 1, #P - 1 do
		segs[i] = bar(stage, P[i], P[i], LINEW, LINE, 4)
		segs[i].Visible = false
		joints[i] = dot(stage, P[i], LINEW, LINE, 4)
		joints[i].Visible = false
	end
	local headBox = new("Frame", { BackgroundColor3 = rgb(196, 70, 58), BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, 13, 0, 13), ZIndex = 6 }, stage)
	corner(headBox, 2)
	new("Frame", { BackgroundColor3 = rgb(255, 150, 130), BorderSizePixel = 0, Size = UDim2.new(1, 0, 0.42, 0), ZIndex = 7 }, headBox)
	local function pointAt(dist)
		local acc = 0
		for i = 1, #P - 1 do
			if dist <= acc + segLen[i] then
				local t = (dist - acc) / segLen[i]
				return P[i]:Lerp(P[i + 1], t), i, t
			end
			acc += segLen[i]
		end
		return P[#P], #P - 1, 1
	end
	local function drawLine(dist, alpha)
		local head, index, t = pointAt(dist)
		for i, seg in ipairs(segs) do
			local a, b = P[i], P[i + 1]
			local on = i < index or (i == index and t > 0)
			if i == index then
				b = a:Lerp(b, t)
			end
			seg.Visible, joints[i].Visible = on, on
			if on then
				local mid, d = (a + b) / 2, b - a
				seg.Size = UDim2.new(0, d.Magnitude, 0, LINEW)
				seg.Position = UDim2.new(0, mid.X, 0, mid.Y)
				seg.Rotation = math.deg(math.atan2(d.Y, d.X))
				seg.BackgroundTransparency = alpha
				joints[i].BackgroundTransparency = alpha
			end
		end
		headBox.Position = UDim2.new(0, head.X, 0, head.Y - 3)
		headBox.BackgroundTransparency = alpha
	end
	local function sparks(at, color)
		for k = 1, 8 do
			local a = k / 8 * math.pi * 2
			local s = new("Frame", { BackgroundColor3 = color, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Rotation = 45, Size = UDim2.new(0, 5, 0, 5), Position = UDim2.new(0, at.X, 0, at.Y), ZIndex = 12 }, stage)
			local to = at + Vector2.new(math.cos(a), math.sin(a)) * 26
			TweenService:Create(s, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.new(0, to.X, 0, to.Y), BackgroundTransparency = 1, Size = UDim2.new(0, 2, 0, 2) }):Play()
			task.delay(0.5, function()
				s:Destroy()
			end)
		end
	end

	--------------------------------------------------------------------
	-- Abajo: la oferta elegida, en grande
	--------------------------------------------------------------------
	local detail = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = WALNUT_D, Size = UDim2.new(1, -16, 0, 92), Position = UDim2.new(0, 8, 0, 0) }, nil)
	local detailWrap = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 102), LayoutOrder = 2 }, body)
	detail.Parent = detailWrap
	corner(detail, 14)
	local detailStroke = stroke(detail, BRASS, 2, 0)
	new("UIGradient", { Color = ColorSequence.new(rgb(96, 62, 38), WALNUT_DD), Rotation = 90 }, detail)
	local dIconBox = new("Frame", { BackgroundColor3 = NIGHT_B, Position = UDim2.new(0, 10, 0, 10), Size = UDim2.new(0, 70, 0, 70) }, detail)
	corner(dIconBox, 12)
	stroke(dIconBox, BRASS_D, 1.5, 0)
	local dKicker = text(detail, "", 10, FONT.display, BRASS, { Position = UDim2.new(0, 90, 0, 10), Size = UDim2.new(1, -100, 0, 12), TextXAlignment = Enum.TextXAlignment.Left })
	local dName = text(detail, "", 17, FONT.display, CREAM, { Position = UDim2.new(0, 90, 0, 23), Size = UDim2.new(1, -100, 0, 20), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd })
	local dExtra = text(detail, "", 12, FONT.bold, BRASS_L, { Position = UDim2.new(0, 90, 0, 44), Size = UDim2.new(1, -100, 0, 14), TextXAlignment = Enum.TextXAlignment.Left })
	local dBuy = new("Frame", { BackgroundColor3 = BRASS, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -10, 1, -9), Size = UDim2.new(0, 130, 0, 26) }, detail)
	corner(dBuy, 9)
	new("UIGradient", { Color = ColorSequence.new(BRASS_L, BRASS), Rotation = 90 }, dBuy)
	stroke(dBuy, BRASS_D, 1.5, 0)
	local dBuyScale = new("UIScale", {}, dBuy)
	local dBuyText = text(dBuy, "", 14, FONT.display, INK, { Size = UDim2.fromScale(1, 1) })

	--------------------------------------------------------------------
	-- Las ofertas en las esquinas
	--------------------------------------------------------------------
	local cur, nodes = nil, {}
	local selected, manualUntil, armed = nil, 0, false

	local function showDetail(node, pop)
		selected = node
		armed = false
		for _, c in ipairs(dIconBox:GetChildren()) do
			if c:IsA("GuiObject") then
				c:Destroy()
			end
		end
		local o = node.offer
		if node.robux then
			local p = o.product
			text(dIconBox, p.icon or "♪", 38, FONT.display, BRASS_L, { Size = UDim2.fromScale(1, 1), ZIndex = 9 })
			dKicker.Text = "CORONA · OFERTA ROBUX"
			dName.Text = p.name or ""
			if o.kind == "time" then
				dExtra.Text = string.format("+%d %% de tiempo: %d min", o.bonus * 100, math.floor((p.seconds or 0) * (1 + o.bonus) / 60))
			else
				dExtra.Text = string.format("♪ %s + %s de regalo", thousands(p.notas or 0), thousands(math.floor((p.notas or 0) * o.bonus + 0.5)))
			end
			dBuyText.Text = "R$ " .. thousands(p.price or 0) .. " · ¡YA!"
			detailStroke.Color = BRASS
		else
			picture(dIconBox, o.skin, Skins)
			dKicker.Text = string.format("DIAMANTE · −%d %%", o.off)
			dName.Text = o.skin.name or ""
			dExtra.Text = "antes ♪ " .. thousands(o.was)
			if deps.owns(o.skin) then
				dBuyText.Text = "✓ YA ES TUYA"
			else
				dBuyText.Text = "♪ " .. thousands(o.price)
			end
			detailStroke.Color = GEM
		end
		for _, n in ipairs(nodes) do
			n.ring.Enabled = n == node
		end
		if pop then
			detail.Position = UDim2.new(0, 8, 0, 10)
			TweenService:Create(detail, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.new(0, 8, 0, 0) }):Play()
		end
	end

	detail.Activated:Connect(function()
		local node = selected
		if not node then
			return
		end
		local o = node.offer
		if node.robux then
			if (o.product.id or 0) ~= 0 then
				MarketplaceService:PromptProductPurchase(player, o.product.id)
			end
			return
		end
		if deps.owns(o.skin) then
			return
		end
		if not armed then
			armed = true
			dBuyText.Text = "¿SEGURO? TOCA OTRA VEZ"
			manualUntil = os.clock() + 6
			task.delay(3, function()
				if armed and selected == node then
					armed = false
					showDetail(node)
				end
			end)
			return
		end
		armed = false
		local ok, result = pcall(function()
			return ReplicatedStorage.DancingLine.Remotes.BuySkin:InvokeServer(o.skin.id)
		end)
		if ok and typeof(result) == "table" and result.ok then
			deps.bought(result, o.skin)
			deps.toast(string.format("¡%s es tuya! (♪ %s)", o.skin.name, thousands(o.price)))
		else
			deps.toast(ok and typeof(result) == "table" and tostring(result.error or "No se pudo comprar") or "No se pudo comprar")
		end
		showDetail(node)
	end)

	local function makeNode(i, offer, robux, at, dist)
		local size = robux and 46 or 34
		local btn = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, size + 14, 0, size + 14), Position = UDim2.new(0, at.X, 0, at.Y - (robux and 24 or 20)), ZIndex = 8 }, stage)
		local scale = new("UIScale", {}, btn)
		local shadow = new("Frame", { BackgroundColor3 = rgb(8, 8, 14), BackgroundTransparency = 0.5, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, size * 0.8, 0, 7), Position = UDim2.new(0, at.X, 0, at.Y + 2), ZIndex = 5 }, stage)
		corner(shadow, 4)
		local body_ = new("Frame", { BackgroundColor3 = robux and BRASS or GEM, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, size, 0, size), Rotation = robux and 0 or 45, ZIndex = 8 }, btn)
		corner(body_, robux and 10 or 6)
		new("UIGradient", { Color = robux and ColorSequence.new(BRASS_L, BRASS_D) or ColorSequence.new(rgb(200, 240, 255), GEM_D), Rotation = robux and 90 or -45 }, body_)
		stroke(body_, robux and rgb(255, 236, 170) or rgb(220, 248, 255), 1.5, 0.1)
		local ring = stroke(body_, CREAM, 3, 0)
		ring.Enabled = false
		local face = new("Frame", { BackgroundColor3 = NIGHT_B, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0.68, 0, 0.68, 0), Rotation = robux and 0 or -45, ZIndex = 9 }, body_)
		corner(face, robux and 7 or 4)
		if robux then
			text(face, offer.product.icon or "♪", 20, FONT.display, BRASS_L, { Size = UDim2.fromScale(1, 1), ZIndex = 10 })
			-- las puntas de la corona
			for k = -1, 1 do
				local tip = new("Frame", { BackgroundColor3 = BRASS_L, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, k * 14, 0, 2), Size = UDim2.new(0, 8, 0, k == 0 and 11 or 8), Rotation = 45, ZIndex = 7 }, body_)
				corner(tip, 2)
			end
		else
			picture(face, offer.skin, Skins)
		end
		-- una cintita pegada abajo: el precio (Robux) o el descuento (notas)
		local badge = new("Frame", { BackgroundColor3 = robux and RED or WALNUT_D, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, robux and -12 or -8), Size = UDim2.new(0, robux and 64 or 50, 0, robux and 18 or 16), ZIndex = 11 }, btn)
		corner(badge, 5)
		stroke(badge, robux and rgb(255, 196, 176) or GEM, 1.2, 0.15)
		text(badge, robux and ("R$ " .. thousands(offer.product.price or 0)) or string.format("−%d%%", offer.off), robux and 12 or 11, FONT.display, robux and CREAM or GEM, { Size = UDim2.fromScale(1, 1), ZIndex = 12 })
		local node = { i = i, offer = offer, robux = robux, at = at, dist = dist, btn = btn, scale = scale, ring = ring, reached = false, phase = i * 0.7 }
		btn.Activated:Connect(function()
			manualUntil = os.clock() + 8
			showDetail(node, true)
			scale.Scale = 1.25
			TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		end)
		table.insert(nodes, node)
		return node
	end

	local shownSlot = nil
	local function rebuild()
		cur = Offers.current(os.time())
		shownSlot = cur.slot
		for _, n in ipairs(nodes) do
			n.btn:Destroy()
		end
		for _, c in ipairs(stage:GetChildren()) do
			if c:IsA("Frame") and (c.ZIndex == 5 or (c.ZIndex == 8 and not c:IsA("TextButton"))) then
				c:Destroy()
			end
		end
		nodes = {}
		-- coronas (Robux) y diamantes (notas) en las esquinas, alternando
		local order = {}
		local r, n = 1, 1
		for k = 1, 5 do
			if (k == 1 or k == 3) and cur.robux[r] then
				table.insert(order, { cur.robux[r], true })
				r += 1
			elseif cur.notas[n] then
				table.insert(order, { cur.notas[n], false })
				n += 1
			elseif cur.robux[r] then
				table.insert(order, { cur.robux[r], true })
				r += 1
			end
		end
		local acc = 0
		for k = 1, math.min(#order, #P - 2) do
			acc += segLen[k]
			makeNode(k, order[k][1], order[k][2], P[k + 1], acc)
		end
		if nodes[1] then
			showDetail(nodes[1])
		end
	end
	rebuild()

	local folded = false
	head.Activated:Connect(function()
		folded = not folded
		body.Visible = not folded
		fold.Text = folded and "+" or "–"
		level.Text = folded and "TOCA PARA VERLAS" or "NIVEL: EL MERCADILLO"
	end)

	--------------------------------------------------------------------
	-- Lo que se mueve
	--------------------------------------------------------------------
	local dist, alpha = 0, 0
	local lastSecond = -1
	local conn
	conn = RunService.RenderStepped:Connect(function(dt)
		if not root.Parent then
			conn:Disconnect()
			return
		end
		if not root.Visible or not parent.Visible then
			return
		end
		local now = os.clock()
		local beat = (now * bpm / 60) % 1
		local kick = (1 - beat) ^ 3
		titleScale.Scale = 1 + kick * 0.05
		rootStroke.Color = BRASS:Lerp(BRASS_L, kick * 0.6)
		if not folded then
			for _, s in ipairs(stars) do
				s.f.BackgroundTransparency = 0.3 + 0.6 * (0.5 + 0.5 * math.sin(now * 1.6 + s.phase))
			end
			-- la línea recorre el camino; al final se desvanece y vuelve a salir
			dist += dt * 64
			if dist > total + 40 then
				alpha = math.min(1, alpha + dt * 3)
				if alpha >= 1 then
					dist, alpha = 0, 0
					for _, n in ipairs(nodes) do
						n.reached = false
					end
				end
			end
			drawLine(math.min(dist, total), alpha)
			headBox.Size = UDim2.new(0, 13 + kick * 3, 0, 13 + kick * 3)
			for _, n in ipairs(nodes) do
				-- cada oferta respira al pulso, y salta cuando llega la línea
				if not n.reached and dist >= n.dist then
					n.reached = true
					n.scale.Scale = 1.35
					TweenService:Create(n.scale, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
					sparks(n.at - Vector2.new(0, n.robux and 24 or 20), n.robux and BRASS_L or rgb(200, 240, 255))
					if os.clock() > manualUntil then
						showDetail(n, true)
					end
				end
				n.btn.Position = UDim2.new(0, n.at.X, 0, n.at.Y - (n.robux and 24 or 20) + math.sin(now * 2.2 + n.phase) * 2)
			end
			dBuyScale.Scale = 1 + kick * 0.06
		end
		-- la barra de la canción y la tanda nueva
		local sec = os.time()
		if sec ~= lastSecond then
			lastSecond = sec
			if Offers.slot(sec) ~= shownSlot then
				rebuild()
			end
			local left = Offers.remaining(sec)
			local done = 1 - left / Offers.PERIOD
			fill.Size = UDim2.new(done, 0, 1, 0)
			fillHead.Position = UDim2.new(done, 0, 0.5, 0)
			timer.Text = "♪ " .. clockText(left)
			timer.TextColor3 = left < 600 and rgb(255, 150, 130) or CREAM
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

	return { panel = root, rebuild = rebuild }
end

return OffersUI
