--[[
	EL ATRIL DE LA CABAÑA DE LOS DONADORES (12/11/2026). Al pulsar "Donar"
	(el ProximityPrompt que pone LobbyService en Donate_Kiosk) se abre un
	panel con las cantidades de Config.donations; cada una pide su producto
	de desarrollador. Con id 0 sale "Pronto" y no se puede pulsar. Lo que
	hace la donación (sumar al total y al tablero) está en ProgressService.
]]

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("DancingLine"):WaitForChild("Config"))

local player = Players.LocalPlayer
local WALNUT, WALNUT_D, BRASS, CREAM = Color3.fromRGB(107, 68, 41), Color3.fromRGB(74, 46, 28), Color3.fromRGB(217, 164, 65), Color3.fromRGB(242, 234, 216)

local gui = nil

-- 1000000 -> "1.000.000"
local function thousands(n)
	local out = tostring(math.floor(n)):reverse():gsub("(%d%d%d)", "%1."):reverse()
	return (out:gsub("^%.", ""))
end

local function corner(parent, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = parent
end

local function close()
	if gui then
		gui:Destroy()
		gui = nil
	end
end

local function open()
	close()
	gui = Instance.new("ScreenGui")
	gui.Name = "DonorKiosk"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 20

	local shade = Instance.new("TextButton")
	shade.Text = ""
	shade.AutoButtonColor = false
	shade.BackgroundColor3 = Color3.new(0, 0, 0)
	shade.BackgroundTransparency = 0.45
	shade.Size = UDim2.fromScale(1, 1)
	shade.Parent = gui
	shade.Activated:Connect(close)

	local panel = Instance.new("Frame")
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.Size = UDim2.fromOffset(460, 400)
	panel.BackgroundColor3 = WALNUT
	panel.Parent = gui
	corner(panel, 14)
	local stroke = Instance.new("UIStroke")
	stroke.Color = BRASS
	stroke.Thickness = 3
	stroke.Parent = panel
	-- que quepa en el móvil
	local fit = Instance.new("UISizeConstraint")
	fit.MaxSize = Vector2.new(460, 400)
	fit.Parent = panel
	local camera = workspace.CurrentCamera
	if camera and camera.ViewportSize.X < 500 then
		panel.Size = UDim2.new(0.92, 0, 0, 400)
	end
	if camera and camera.ViewportSize.Y < 440 then
		panel.Size = UDim2.new(panel.Size.X.Scale, panel.Size.X.Offset, 0.9, 0)
	end

	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Position = UDim2.fromOffset(20, 16)
	title.Size = UDim2.new(1, -40, 0, 34)
	title.Font = Enum.Font.GothamBlack
	title.TextScaled = true
	title.TextColor3 = BRASS
	title.Text = "APOYA MIXING LINE"
	title.Parent = panel

	local sub = Instance.new("TextLabel")
	sub.BackgroundTransparency = 1
	sub.Position = UDim2.fromOffset(24, 54)
	sub.Size = UDim2.new(1, -48, 0, 40)
	sub.Font = Enum.Font.GothamMedium
	sub.TextWrapped = true
	sub.TextSize = 15
	sub.TextColor3 = CREAM
	sub.Text = "Tu donación ayuda a seguir haciendo niveles. Los que más apoyan salen en el tablero de la cabaña."
	sub.Parent = panel

	-- (12/11/2026) 15 cantidades: una rejilla de tres que se desliza
	local grid = Instance.new("ScrollingFrame")
	grid.BackgroundTransparency = 1
	grid.BorderSizePixel = 0
	grid.Position = UDim2.fromOffset(20, 104)
	grid.Size = UDim2.new(1, -40, 1, -170)
	grid.CanvasSize = UDim2.new()
	grid.AutomaticCanvasSize = Enum.AutomaticSize.Y
	grid.ScrollBarThickness = 6
	grid.ScrollBarImageColor3 = BRASS
	grid.ScrollingDirection = Enum.ScrollingDirection.Y
	grid.Parent = panel
	local layout = Instance.new("UIGridLayout")
	layout.CellSize = UDim2.new(1 / 3, -10, 0, 50)
	layout.CellPadding = UDim2.fromOffset(10, 10)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = grid

	for i, d in ipairs(Config.donations or {}) do
		local ready = (d.id or 0) ~= 0
		local b = Instance.new("TextButton")
		b.LayoutOrder = i
		b.AutoButtonColor = ready
		b.BackgroundColor3 = ready and WALNUT_D or Color3.fromRGB(90, 80, 72)
		b.Font = Enum.Font.GothamBlack
		b.TextScaled = true
		b.TextColor3 = ready and CREAM or Color3.fromRGB(170, 160, 150)
		b.Text = ready and (thousands(d.robux) .. " R$") or (thousands(d.robux) .. " · Pronto")
		b.Parent = grid
		corner(b, 10)
		local pad = Instance.new("UIPadding")
		pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 12), UDim.new(0, 12)
		pad.Parent = b
		local edge = Instance.new("UIStroke")
		edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		edge.Color = BRASS
		edge.Transparency = ready and 0.2 or 0.7
		edge.Parent = b
		if ready then
			b.Activated:Connect(function()
				MarketplaceService:PromptProductPurchase(player, d.id)
			end)
		end
	end

	local x = Instance.new("TextButton")
	x.AnchorPoint = Vector2.new(0.5, 1)
	x.Position = UDim2.new(0.5, 0, 1, -14)
	x.Size = UDim2.fromOffset(140, 36)
	x.BackgroundColor3 = BRASS
	x.Font = Enum.Font.GothamBold
	x.TextSize = 18
	x.TextColor3 = WALNUT_D
	x.Text = "Cerrar"
	x.Parent = panel
	corner(x, 10)
	x.Activated:Connect(close)

	gui.Parent = player:WaitForChild("PlayerGui")
end

-- Al pagar: un "¡Gracias!" en lugar de las cantidades.
MarketplaceService.PromptProductPurchaseFinished:Connect(function(userId, productId, bought)
	if userId ~= player.UserId or not bought or not gui then
		return
	end
	for _, d in ipairs(Config.donations or {}) do
		if d.id == productId then
			local panel = gui:FindFirstChildOfClass("Frame")
			if panel then
				for _, l in ipairs(panel:GetChildren()) do
					if l:IsA("TextLabel") and l.Text:find("Tu donación") then
						l.Text = "¡Gracias por tus " .. thousands(d.robux) .. " R$! En un momento sales en el tablero."
					end
				end
			end
		end
	end
end)

ProximityPromptService.PromptTriggered:Connect(function(prompt, who)
	if prompt.Name == "DonatePrompt" and who == player then
		open()
	end
end)
