--[[
	TitleTags (05/10/2026)
	El titulo que lleva puesto cada jugador (atributo Title, que pone
	ProgressService) flota sobre su cabeza, para que lo vean todos en la
	plaza: el texto en su color (o en su degradado), con un filo oscuro
	para que se lea sobre el cielo. Los VIP (atributo Vip) llevan ademas su
	nombre dorado debajo del titulo.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local Titles = require(Modules:WaitForChild("Titles"))

local function refresh(player)
	local character = player.Character
	local head = character and character:FindFirstChild("Head")
	if not head then
		return
	end
	local old = head:FindFirstChild("TitleTag")
	if old then
		old:Destroy()
	end
	local title = Titles.byId(player:GetAttribute("Title") or "")
	local vip = player:GetAttribute("Vip") == true
	if not title and not vip then
		return
	end

	local tag = Instance.new("BillboardGui")
	tag.Name = "TitleTag"
	tag.Adornee = head
	tag.Size = UDim2.new(0, 200, 0, vip and 38 or 22)
	tag.StudsOffsetWorldSpace = Vector3.new(0, 3.1, 0)
	tag.MaxDistance = 90
	tag.LightInfluence = 0
	tag.ResetOnSpawn = false
	-- Tu propio titulo no lo ves tu (como el nombre de Roblox): en el centro
	-- de la pantalla tapaba letreros y tableros (13/11/2026). Los demas si.
	tag.PlayerToHideFrom = player
	tag.Parent = head

	local function line(text, y, height, size, color, gradient)
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Size = UDim2.new(1, 0, 0, height)
		label.Position = UDim2.new(0, 0, 0, y)
		label.Font = Enum.Font.GothamBlack
		label.TextSize = size
		label.Text = text
		label.TextColor3 = gradient and Color3.new(1, 1, 1) or color
		label.Parent = tag
		local edge = Instance.new("UIStroke")
		edge.Color = Color3.fromRGB(40, 30, 70)
		edge.Thickness = 2
		edge.Transparency = 0.25
		edge.Parent = label
		if gradient then
			local keys = {}
			for i, c in ipairs(gradient) do
				table.insert(keys, ColorSequenceKeypoint.new((i - 1) / math.max(#gradient - 1, 1), c))
			end
			if #keys == 1 then
				table.insert(keys, ColorSequenceKeypoint.new(1, gradient[1]))
			end
			local g = Instance.new("UIGradient")
			g.Color = ColorSequence.new(keys)
			g.Parent = label
		end
		return label
	end
	if title then
		line(title.text, 0, 20, 16, title.color or Color3.new(1, 1, 1), title.gradient)
	end
	if vip then
		line(player.DisplayName, title and 20 or 0, 18, 13, Color3.fromRGB(255, 214, 90),
			{ Color3.fromRGB(255, 240, 160), Color3.fromRGB(255, 186, 60) })
	end
end

local function watch(player)
	player.CharacterAdded:Connect(function(character)
		character:WaitForChild("Head", 10)
		refresh(player)
	end)
	player:GetAttributeChangedSignal("Title"):Connect(function()
		refresh(player)
	end)
	player:GetAttributeChangedSignal("Vip"):Connect(function()
		refresh(player)
	end)
	if player.Character then
		task.spawn(refresh, player)
	end
end
Players.PlayerAdded:Connect(watch)
-- Quien ya estaba (en Studio el jugador puede entrar antes que este script).
for _, player in ipairs(Players:GetPlayers()) do
	watch(player)
end
