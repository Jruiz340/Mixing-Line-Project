--[[
	EL PANEL DE OFERTAS de la plaza (12/11/2026; las ofertas las elige
	Offers.luau, iguales para todos, y cambian cada 6 horas).

	A la derecha, arriba del centro: "OFERTAS" con la cuenta atrás, las de
	ROBUX siempre a la vista (tarjetas grandes con marco dorado y su extra:
	+30 % de notas o +50 % de tiempo) y, debajo, las de NOTAS (diseños con
	descuento), que se pliegan con un toque para no tapar el parque. Una de
	notas se compra con dos toques (el primero pregunta). Se esconde cuando
	está abierto un panel de los que salen a la derecha (`avoid`).

	OffersUI.start(parent, deps) con deps = { UI, Skins, Offers, wallet(),
	owns(skin), bought(result, skin), toast(text), avoid = { frames } }.
]]

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local OffersUI = {}

local WALNUT, WALNUT_D, BRASS, CREAM = Color3.fromRGB(107, 68, 41), Color3.fromRGB(58, 38, 24), Color3.fromRGB(217, 164, 65), Color3.fromRGB(242, 234, 216)
local CARD, CARD_D = Color3.fromRGB(56, 52, 64), Color3.fromRGB(40, 37, 46)

local function clock(seconds)
	seconds = math.max(0, math.floor(seconds))
	local h = math.floor(seconds / 3600)
	local m = math.floor(seconds % 3600 / 60)
	local s = seconds % 60
	if h > 0 then
		return string.format("%d h %02d min", h, m)
	end
	return string.format("%d:%02d", m, s)
end

local function thousands(n)
	local out = tostring(math.floor(n)):reverse():gsub("(%d%d%d)", "%1."):reverse()
	return (out:gsub("^%.", ""))
end

function OffersUI.start(parent, deps)
	local UI, Skins, Offers = deps.UI, deps.Skins, deps.Offers
	local player = Players.LocalPlayer

	local panel = Instance.new("Frame")
	panel.Name = "OffersPanel"
	panel.AnchorPoint = Vector2.new(1, 0)
	panel.Position = UDim2.new(1, -14, 0.24, 0)
	panel.Size = UDim2.new(0, 250, 0, 0)
	panel.AutomaticSize = Enum.AutomaticSize.Y
	panel.BackgroundColor3 = WALNUT_D
	panel.BackgroundTransparency = 0.08
	panel.Parent = parent
	UI.corner(panel, 18)
	UI.stroke(panel, BRASS, 2.5, 0)
	UI.fit(panel, 1280, 720, 0.6, 1)
	local pad = Instance.new("UIPadding")
	pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 10), UDim.new(0, 12)
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
	pad.Parent = panel
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 8)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = panel

	local function label(parentObj, text, size, font, color, height, align, order)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Size = UDim2.new(1, 0, 0, height)
		l.Font = font
		l.TextSize = size
		l.TextColor3 = color
		l.TextXAlignment = align or Enum.TextXAlignment.Left
		l.TextTruncate = Enum.TextTruncate.AtEnd
		l.Text = text
		l.LayoutOrder = order or 0
		l.Parent = parentObj
		return l
	end

	-- la cabecera: OFERTAS y la cuenta atrás
	local head = Instance.new("Frame")
	head.BackgroundTransparency = 1
	head.Size = UDim2.new(1, 0, 0, 40)
	head.LayoutOrder = 1
	head.Parent = panel
	label(head, "OFERTAS", 20, UI.font.display, BRASS, 22)
	local timer = label(head, "", 13, UI.font.bold, CREAM, 16)
	timer.Position = UDim2.new(0, 0, 0, 23)

	local robuxBox = Instance.new("Frame")
	robuxBox.BackgroundTransparency = 1
	robuxBox.Size = UDim2.new(1, 0, 0, 0)
	robuxBox.AutomaticSize = Enum.AutomaticSize.Y
	robuxBox.LayoutOrder = 2
	robuxBox.Parent = panel
	local rl = Instance.new("UIListLayout")
	rl.Padding = UDim.new(0, 8)
	rl.SortOrder = Enum.SortOrder.LayoutOrder
	rl.Parent = robuxBox

	-- el plegable de las de notas
	local fold = Instance.new("TextButton")
	fold.AutoButtonColor = false
	fold.BackgroundColor3 = WALNUT
	fold.Size = UDim2.new(1, 0, 0, 30)
	fold.Font = UI.font.bold
	fold.TextSize = 14
	fold.TextColor3 = CREAM
	fold.LayoutOrder = 3
	fold.Parent = panel
	UI.corner(fold, 10)

	local notasBox = Instance.new("Frame")
	notasBox.BackgroundTransparency = 1
	notasBox.Size = UDim2.new(1, 0, 0, 0)
	notasBox.AutomaticSize = Enum.AutomaticSize.Y
	notasBox.LayoutOrder = 4
	notasBox.Visible = false
	notasBox.Parent = panel
	local nl = Instance.new("UIListLayout")
	nl.Padding = UDim.new(0, 6)
	nl.SortOrder = Enum.SortOrder.LayoutOrder
	nl.Parent = notasBox

	local open = false
	local function setFold()
		notasBox.Visible = open
		fold.Text = (open and "▴  " or "▾  ") .. "Ofertas con notas (" .. #notasBox:GetChildren() - 1 .. ")"
	end
	fold.Activated:Connect(function()
		open = not open
		setFold()
	end)

	local function robuxCard(o, order)
		local p = o.product
		local card = Instance.new("TextButton")
		card.Name = "RobuxOffer"
		card.Text = ""
		card.AutoButtonColor = false
		card.BackgroundColor3 = CARD
		card.Size = UDim2.new(1, 0, 0, 76)
		card.LayoutOrder = order
		card.Parent = robuxBox
		UI.corner(card, 14)
		UI.stroke(card, BRASS, 2, 0)
		local g = Instance.new("UIGradient")
		g.Rotation = 90
		g.Color = ColorSequence.new(Color3.fromRGB(86, 70, 52), CARD_D)
		g.Parent = card
		local icon = label(card, p.icon or "♪", 26, UI.font.display, BRASS, 40, Enum.TextXAlignment.Center)
		icon.Size = UDim2.new(0, 44, 0, 44)
		icon.Position = UDim2.new(0, 6, 0, 6)
		local name = label(card, p.name, 16, UI.font.display, CREAM, 20)
		name.Position = UDim2.new(0, 54, 0, 8)
		name.Size = UDim2.new(1, -62, 0, 20)
		local extra = label(card, o.kind == "time" and string.format("+%d %% de tiempo", o.bonus * 100) or string.format("+%d %% de notas", o.bonus * 100), 14, UI.font.bold, Color3.fromRGB(255, 205, 110), 18)
		extra.Position = UDim2.new(0, 54, 0, 30)
		extra.Size = UDim2.new(1, -62, 0, 18)
		local buy = Instance.new("TextLabel")
		buy.AnchorPoint = Vector2.new(1, 1)
		buy.Position = UDim2.new(1, -8, 1, -7)
		buy.Size = UDim2.new(0, 84, 0, 22)
		buy.BackgroundColor3 = BRASS
		buy.Font = UI.font.display
		buy.TextSize = 15
		buy.TextColor3 = WALNUT_D
		buy.Text = "R$ " .. thousands(p.price or 0)
		buy.Parent = card
		UI.corner(buy, 8)
		card.Activated:Connect(function()
			if (p.id or 0) ~= 0 then
				MarketplaceService:PromptProductPurchase(player, p.id)
			end
		end)
	end

	local function swatch(skin)
		if skin.color then
			return skin.color
		elseif typeof(skin.palette) == "table" and skin.palette[1] then
			return skin.palette[1]
		elseif typeof(skin.gradient) == "table" and skin.gradient[1] then
			return skin.gradient[1]
		end
		return BRASS
	end

	local function notasCard(o, order)
		local skin = o.skin
		local card = Instance.new("TextButton")
		card.Name = "NotasOffer"
		card.Text = ""
		card.AutoButtonColor = false
		card.BackgroundColor3 = CARD
		card.Size = UDim2.new(1, 0, 0, 50)
		card.LayoutOrder = order
		card.Parent = notasBox
		UI.corner(card, 12)
		local dot = Instance.new("Frame")
		dot.Size = UDim2.new(0, 30, 0, 30)
		dot.Position = UDim2.new(0, 8, 0.5, -15)
		dot.BackgroundColor3 = swatch(skin)
		dot.Parent = card
		UI.corner(dot, 8)
		UI.stroke(dot, CREAM, 1.5, 0.4)
		local name = label(card, skin.name, 14, UI.font.display, CREAM, 18)
		name.Position = UDim2.new(0, 46, 0, 6)
		name.Size = UDim2.new(1, -110, 0, 18)
		local was = label(card, string.format("−%d %%  ·  antes ♪ %s", o.off, thousands(o.was)), 11, UI.font.bold, Color3.fromRGB(190, 180, 168), 14)
		was.Position = UDim2.new(0, 46, 0, 26)
		was.Size = UDim2.new(1, -110, 0, 14)
		local buy = Instance.new("TextLabel")
		buy.AnchorPoint = Vector2.new(1, 0.5)
		buy.Position = UDim2.new(1, -8, 0.5, 0)
		buy.Size = UDim2.new(0, 60, 0, 26)
		buy.BackgroundColor3 = Color3.fromRGB(214, 160, 62)
		buy.Font = UI.font.display
		buy.TextSize = 14
		buy.TextColor3 = WALNUT_D
		buy.TextScaled = true
		buy.Parent = card
		UI.corner(buy, 8)
		local armed = false
		local function show()
			if deps.owns(skin) then
				buy.Text = "✓ tuya"
				buy.BackgroundColor3 = Color3.fromRGB(62, 154, 136)
			else
				buy.Text = armed and "¿Comprar?" or ("♪ " .. thousands(o.price))
				buy.BackgroundColor3 = armed and BRASS or Color3.fromRGB(214, 160, 62)
			end
		end
		show()
		card.Activated:Connect(function()
			if deps.owns(skin) then
				return
			end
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
	end

	local shownSlot = nil
	local function rebuild()
		local now = os.time()
		local cur = Offers.current(now)
		shownSlot = cur.slot
		for _, box in ipairs({ robuxBox, notasBox }) do
			for _, c in ipairs(box:GetChildren()) do
				if c:IsA("GuiObject") then
					c:Destroy()
				end
			end
		end
		for i, o in ipairs(cur.robux) do
			robuxCard(o, i)
		end
		for i, o in ipairs(cur.notas) do
			notasCard(o, i)
		end
		robuxBox.Visible = #cur.robux > 0
		setFold()
	end
	rebuild()

	-- la cuenta atrás y el cambio de tanda; esconderse si hay un panel a la derecha
	task.spawn(function()
		while panel.Parent do
			local now = os.time()
			if Offers.slot(now) ~= shownSlot then
				rebuild()
			end
			timer.Text = "cambian en " .. clock(Offers.remaining(now))
			local blocked = false
			for _, f in ipairs(deps.avoid or {}) do
				if f and f.Visible then
					blocked = true
				end
			end
			panel.Visible = not blocked
			task.wait(1)
		end
	end)

	return { panel = panel, rebuild = rebuild }
end

return OffersUI
