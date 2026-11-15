--[[
	HeartsUI (13/11/2026) — los CORAZONES en la interfaz (Economy).

	- HeartsUI.pill(parent, props): la pastilla con tu número de corazones
	  (sigue el atributo "Hearts" que pone el servidor). Al tocarla abre el
	  puesto de corazones.
	- HeartsUI.open(reason): el PUESTO DE CORAZONES, en nogal y latón: cuántos
	  tienes (de 10), para qué sirven, y comprar 1 (♪150) o 5 (♪650) con
	  notas. `reason` cambia la frase de arriba (p. ej. "para continuar").
	- HeartsUI.onBought(fn): avisa al comprar (Continuar lo usa para seguir).

	Todo lo decide el servidor (BuyHearts); aquí solo se pide y se enseña.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local Economy = require(Modules:WaitForChild("Economy"))
-- (15/11/2026) corazones con Robux (Config.heartsRobux; 0 = aún no se vende)
local Config = require(Modules:WaitForChild("Config"))
-- (15/11/2026) las piezas del paquete ui-juego del dueño
local UISkin = require(script.Parent:WaitForChild("UISkin"))

local HeartsUI = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end
local WALNUT, WALNUT_D = rgb(66, 45, 31), rgb(36, 24, 17)
local BRASS, BRASS_L = rgb(217, 164, 65), rgb(255, 214, 120)
local CREAM, CREAM_D = rgb(242, 234, 216), rgb(196, 182, 160)
local HEART = rgb(226, 72, 86)

local player = Players.LocalPlayer
local ui, gui, panel, bought = nil, nil, nil, {}
local refreshText -- la arma build()
local flashLabel

local function new(class, props, parent)
	local i = Instance.new(class)
	for k, v in pairs(props) do
		(i :: any)[k] = v
	end
	if parent then
		i.Parent = parent
	end
	return i
end

local function corner(p, r)
	new("UICorner", { CornerRadius = UDim.new(0, r) }, p)
end

-- Un corazón de vóxeles (cuadraditos), sin depender de la fuente.
local PIXELS = {
	".XX.XX.",
	"XXXXXXX",
	"XXXXXXX",
	".XXXXX.",
	"..XXX..",
	"...X...",
}
function HeartsUI.icon(parent, size, color)
	local holder = new("Frame", { Name = "Heart", BackgroundTransparency = 1, Size = UDim2.fromOffset(size, size) }, parent)
	local cell = size / 7
	for row, line in ipairs(PIXELS) do
		for col = 1, #line do
			if string.sub(line, col, col) == "X" then
				new("Frame", {
					BorderSizePixel = 0, BackgroundColor3 = color or HEART,
					Position = UDim2.fromOffset((col - 1) * cell, (row - 0.5) * cell),
					Size = UDim2.fromOffset(math.ceil(cell), math.ceil(cell)),
				}, holder)
			end
		end
	end
	-- un brillo arriba a la izquierda
	new("Frame", {
		BorderSizePixel = 0, BackgroundColor3 = rgb(255, 200, 206),
		Position = UDim2.fromOffset(cell * 1, cell * 1.5), Size = UDim2.fromOffset(math.ceil(cell), math.ceil(cell)),
	}, holder)
	return holder
end

function HeartsUI.setup(deps)
	ui = deps.UI
	gui = deps.gui
end

function HeartsUI.onBought(fn)
	table.insert(bought, fn)
end

----------------------------------------------------------------------
-- La pastilla
----------------------------------------------------------------------

function HeartsUI.pill(parent, props)
	local b = new("TextButton", {
		Name = "Hearts", Text = "", AutoButtonColor = false, BorderSizePixel = 0,
		BackgroundColor3 = rgb(110, 34, 44), Size = props.size or UDim2.fromOffset(70, 28),
		Position = props.position or UDim2.new(), AnchorPoint = props.anchor or Vector2.new(),
	}, parent)
	corner(b, 14)
	new("UIStroke", { Color = rgb(70, 18, 26), Thickness = 2 }, b)
	local icon = HeartsUI.icon(b, 18)
	icon.Position = UDim2.new(0, 7, 0.5, -9)
	local label = new("TextLabel", {
		BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 16, TextColor3 = CREAM,
		TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -32, 1, 0),
	}, b)
	local function refresh()
		label.Text = tostring(player:GetAttribute("Hearts") or Economy.HEART_START)
	end
	player:GetAttributeChangedSignal("Hearts"):Connect(refresh)
	refresh()
	b.MouseButton1Click:Connect(function()
		HeartsUI.open()
	end)
	return b
end

----------------------------------------------------------------------
-- El puesto de corazones
----------------------------------------------------------------------

local function build()
	panel = new("Frame", {
		Name = "HeartsStall", BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 0.45,
		Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 60,
	}, gui)
	local card = new("Frame", {
		Name = "Card", BackgroundColor3 = WALNUT, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(440, 330), ZIndex = 61,
	}, panel)
	corner(card, 22)
	new("UIStroke", { Color = BRASS, Thickness = 2.5 }, card)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(255, 236, 214), rgb(150, 132, 120)) }, card)
	if ui and ui.fit then
		ui.fit(card, 560, 420, 0.6, 1)
	end

	local big = HeartsUI.icon(card, 56)
	big.Position = UDim2.new(0.5, -28, 0, 20)
	big.ZIndex = 62
	for _, d in ipairs(big:GetChildren()) do
		d.ZIndex = 62
	end
	local function text(t, size, color, y, h, font)
		return new("TextLabel", {
			BackgroundTransparency = 1, Font = font or Enum.Font.GothamBold, TextSize = size, TextColor3 = color,
			Text = t, TextWrapped = true, Position = UDim2.new(0, 24, 0, y), Size = UDim2.new(1, -48, 0, h), ZIndex = 62,
		}, card)
	end
	local title = text("CORAZONES", 26, BRASS_L, 82, 30, Enum.Font.GothamBlack)
	local count = text("", 16, CREAM, 112, 22)
	local why = text("", 13, CREAM_D, 136, 36)
	local note = text("", 13, BRASS_L, 268, 20)

	local function buyButton(n, price, x)
		local b = new("TextButton", {
			Name = "Buy" .. n, AutoButtonColor = false, BackgroundColor3 = BRASS, Text = "",
			Position = UDim2.new(x, x == 0 and 24 or 8, 0, 182), Size = UDim2.new(0.5, -32, 0, 76), ZIndex = 62,
		}, card)
		corner(b, 16)
		new("UIStroke", { Color = rgb(150, 104, 30), Thickness = 2 }, b)
		new("UIGradient", { Rotation = 90, Color = ColorSequence.new(BRASS_L, BRASS) }, b)
		new("TextLabel", {
			BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 20, TextColor3 = rgb(48, 30, 10),
			Text = n == 1 and "1 corazón" or (n .. " corazones"), Position = UDim2.fromOffset(0, 10), Size = UDim2.new(1, 0, 0, 26), ZIndex = 63,
		}, b)
		new("TextLabel", {
			BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = rgb(80, 52, 18),
			Text = "♪ " .. price, Position = UDim2.fromOffset(0, 40), Size = UDim2.new(1, 0, 0, 22), ZIndex = 63,
		}, b)
		local scale = new("UIScale", {}, b)
		b.MouseEnter:Connect(function()
			TweenService:Create(scale, TweenInfo.new(0.12), { Scale = 1.04 }):Play()
		end)
		b.MouseLeave:Connect(function()
			TweenService:Create(scale, TweenInfo.new(0.15), { Scale = 1 }):Play()
		end)
		b.MouseButton1Click:Connect(function()
			if ui and ui.click then
				ui.click()
			end
			local ok, result = pcall(function()
				return Modules:WaitForChild("Remotes"):WaitForChild("BuyHearts"):InvokeServer(n)
			end)
			if ok and typeof(result) == "table" and result.ok then
				note.Text = n == 1 and "¡Un corazón más!" or "¡Cinco corazones más!"
				for _, fn in ipairs(bought) do
					task.spawn(fn, result.hearts)
				end
			else
				local w = ok and typeof(result) == "table" and result.why
				note.Text = w == "lleno" and "Ya tienes casi todos: caben 10."
					or w == "notas" and "Te faltan notas: se ganan jugando."
					or "No se pudo. Prueba otra vez."
			end
		end)
		return b
	end
	buyButton(1, Economy.HEART_PRICE, 0)
	buyButton(Economy.HEART_PACK.count, Economy.HEART_PACK.price, 0.5)

	-- (15/11/2026) Y con Robux, debajo, más discretos (mismo valor que con
	-- notas, el mismo tope de 10, y continuar no cuenta para récords).
	local hr = Config.heartsRobux or {}
	if (hr.one or 0) ~= 0 or (hr.five or 0) ~= 0 then
		card.Size = UDim2.fromOffset(440, 384)
		note.Position = UDim2.new(0, 24, 0, 322)
		local function robuxButton(n, productId, price, x)
			if (productId or 0) == 0 then
				return
			end
			local b = new("TextButton", {
				Name = "Robux" .. n, AutoButtonColor = false, BackgroundColor3 = WALNUT_D, Text = "",
				Position = UDim2.new(x, x == 0 and 24 or 8, 0, 268), Size = UDim2.new(0.5, -32, 0, 44), ZIndex = 62,
			}, card)
			corner(b, 12)
			new("UIStroke", { Color = BRASS, Thickness = 1.2, Transparency = 0.35 }, b)
			new("TextLabel", {
				BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = CREAM,
				Text = string.format("%d  ·  R$ %d", n, price), Size = UDim2.fromScale(1, 1), ZIndex = 63,
			}, b)
			b.MouseButton1Click:Connect(function()
				if ui and ui.click then
					ui.click()
				end
				local have = player:GetAttribute("Hearts") or 0
				if have + n > Economy.HEART_CAP then
					note.Text = "Ya tienes casi todos: caben 10."
					return
				end
				pcall(function()
					game:GetService("MarketplaceService"):PromptProductPurchase(player, productId)
				end)
			end)
		end
		robuxButton(1, hr.one, hr.onePrice or 19, 0)
		robuxButton(5, hr.five, hr.fivePrice or 79, 0.5)
	end

	local close = new("TextButton", {
		Name = "Close", AutoButtonColor = false, BackgroundColor3 = WALNUT_D, Text = "Cerrar", Font = Enum.Font.GothamBold,
		TextSize = 15, TextColor3 = CREAM, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -14),
		Size = UDim2.fromOffset(140, 34), ZIndex = 62,
	}, card)
	corner(close, 12)
	new("UIStroke", { Color = BRASS, Thickness = 1.2, Transparency = 0.4 }, close)
	close.MouseButton1Click:Connect(function()
		panel.Visible = false
	end)

	-- (15/11/2026) EL PAQUETE ui-juego: la tarjeta es el panel principal
	-- (filete dorado y tachuelas); comprar con notas, en oro; con Robux,
	-- secundario; Cerrar, fantasma.
	do
		card.BackgroundTransparency = 1
		for _, c in ipairs(card:GetChildren()) do
			if c:IsA("UIStroke") then
				c.Enabled = false
			elseif c:IsA("UIGradient") then
				c:Destroy()
			end
		end
		UISkin.image(card, "panel_principal", { name = "Skin", z = 61 })
		title.FontFace = UISkin.TITLE
		title.TextColor3 = UISkin.C.texto1
		count.TextColor3 = UISkin.C.oro
		why.TextColor3 = UISkin.C.texto2
		for _, b in ipairs(card:GetChildren()) do
			if b:IsA("TextButton") then
				local kind = b.Name:match("^Buy") and "primario" or b.Name:match("^Robux") and "secundario" or nil
				if kind then
					b.BackgroundTransparency = 1
					for _, c in ipairs(b:GetChildren()) do
						if c:IsA("UIStroke") then
							c.Enabled = false
						elseif c:IsA("UIGradient") then
							c:Destroy()
						elseif c:IsA("TextLabel") then
							c.FontFace = UISkin.TITLE
							c.TextColor3 = kind == "primario" and UISkin.C.tinta or UISkin.C.texto1
						end
					end
					local h = b.Size.Y.Offset
					UISkin.image(b, "boton_" .. kind, { name = "Skin", z = 62, scale = math.clamp(h / 112, 0.25, 0.5) })
				end
			end
		end
		UISkin.skinButton(nil, close, "fantasma")
	end

	refreshText = function(reason)
		local n = player:GetAttribute("Hearts") or Economy.HEART_START
		count.Text = string.format("Tienes %d de %d", n, Economy.HEART_CAP)
		why.Text = reason or "Un corazón te devuelve al último checkpoint. Se ganan con el cofre diario, el desafío y al completar un nivel por primera vez."
		note.Text = ""
		title.Text = "CORAZONES"
	end
end

function HeartsUI.open(reason)
	if not gui then
		return
	end
	if not panel then
		build()
	end
	refreshText(reason)
	panel.Visible = true
	if ui and ui.pop then
		ui.pop(panel:FindFirstChild("Card"), 1.04)
	end
end

function HeartsUI.close()
	if panel then
		panel.Visible = false
	end
end

--[[
	Un aviso corto arriba al centro, que se desvanece solo (para la guía y
	los corazones mientras se juega: "Guía: pase de 10 min · ♪10").
]]
function HeartsUI.flash(text)
	if not gui then
		return
	end
	if not flashLabel then
		flashLabel = new("TextLabel", {
			Name = "EconomyFlash", BackgroundColor3 = WALNUT_D, BackgroundTransparency = 0.1,
			Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = CREAM, AutomaticSize = Enum.AutomaticSize.X,
			AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 74), Size = UDim2.fromOffset(0, 34),
			Visible = false, ZIndex = 70,
		}, gui)
		corner(flashLabel, 12)
		new("UIStroke", { Color = BRASS, Thickness = 1.2, Transparency = 0.3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, flashLabel)
		new("UIPadding", { PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16) }, flashLabel)
	end
	flashLabel.Text = text
	flashLabel.TextTransparency = 0
	flashLabel.BackgroundTransparency = 0.1
	flashLabel.Visible = true
	local stamp = os.clock()
	flashLabel:SetAttribute("Stamp", stamp)
	task.delay(2.6, function()
		if flashLabel:GetAttribute("Stamp") ~= stamp then
			return
		end
		local info = TweenInfo.new(0.5)
		TweenService:Create(flashLabel, info, { TextTransparency = 1, BackgroundTransparency = 1 }):Play()
		task.delay(0.55, function()
			if flashLabel:GetAttribute("Stamp") == stamp then
				flashLabel.Visible = false
			end
		end)
	end)
end

return HeartsUI
