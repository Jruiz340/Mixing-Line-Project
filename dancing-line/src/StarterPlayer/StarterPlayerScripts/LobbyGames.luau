--[[
	LOS MINIJUEGOS DE LA PLAZA, del lado del cliente (05/10/2026).

	LineClient le pasa cada disparador que se pisa (handle) y cada frame en
	la plaza (step). Aqui viven:
	  - LA TORRE DEL RITMO: al pisar la salida empieza un cronometro arriba
	    al centro; al llegar a la meta se le pide el premio al servidor
	    (ClaimParkour) y se celebra con una tarjeta, confeti y fanfarria;
	    la nube "Bajar" te deja otra vez en la salida.
	  - la tarjeta de premio (LobbyGames.celebrate), que usan todos.
	Lo que se gana lo decide el servidor (Minigames); aqui solo se muestra.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))
local Minigames = require(Modules:WaitForChild("Minigames"))
local UI = require(script.Parent:WaitForChild("UI"))

local LobbyGames = {}

local function tween(object, seconds, goal, style, direction)
	local t = TweenService:Create(object, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out), goal)
	t:Play()
	return t
end

--[[
	ctx: { gui (ScreenGui), toast(text), sounds = { reward, fanfare } }
]]
function LobbyGames.start(ctx)
	local self = { ctx = ctx, player = Players.LocalPlayer }
	local remotes = Modules:WaitForChild("Remotes")
	self.claimParkour = remotes:WaitForChild("ClaimParkour", 10)

	-- El cronometro de la torre: una pastilla lila arriba al centro.
	local timer = Instance.new("Frame")
	timer.Name = "ParkourTimer"
	timer.AnchorPoint = Vector2.new(0.5, 0)
	timer.Position = UDim2.new(0.5, 0, 0, 52)
	timer.Size = UDim2.new(0, 170, 0, 44)
	timer.BackgroundColor3 = UI.pastel.lilac.fill
	timer.Visible = false
	timer.Parent = ctx.gui
	UI.corner(timer, 22)
	UI.stroke(timer, UI.pastel.lilac.lip, 3, 0)
	UI.fit(timer, 1280, 720, 0.7, 1)
	local timerLabel = Instance.new("TextLabel")
	timerLabel.BackgroundTransparency = 1
	timerLabel.Size = UDim2.new(1, 0, 1, 0)
	timerLabel.Font = UI.font.display
	timerLabel.TextSize = 24
	timerLabel.TextColor3 = UI.pastel.lilac.ink
	timerLabel.Text = "⏱ 0:00.0"
	timerLabel.Parent = timer
	self.timer, self.timerLabel = timer, timerLabel
	self.startedAt = nil

	local towerCenter = Lobby.at(Lobby.PARKOUR.at[1], Lobby.PARKOUR.at[2], 0)

	local function clockOf(seconds)
		return string.format("%d:%04.1f", seconds // 60, seconds % 60)
	end

	function self.step(root)
		if not self.startedAt then
			return
		end
		-- Lejos de la torre, el cronometro se apaga solo.
		local flat = (root.Position - towerCenter) * Vector3.new(1, 0, 1)
		if flat.Magnitude > 60 then
			self.startedAt = nil
			timer.Visible = false
			return
		end
		timerLabel.Text = "⏱ " .. clockOf(os.clock() - self.startedAt)
	end

	function self.leave()
		-- Nada: el cronometro sigue mientras se sube.
	end

	function self.handle(trigger)
		if trigger.kind == "parkourStart" then
			self.startedAt = os.clock()
			timer.Visible = true
			UI.pop(timer, 1.2)
			return true
		elseif trigger.kind == "parkourDown" then
			local character = self.player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if root then
				root.AssemblyLinearVelocity = Vector3.zero
				character:PivotTo(Lobby.parkourStart())
			end
			self.startedAt = nil
			timer.Visible = false
			return true
		elseif trigger.kind == "parkour" then
			local seconds = self.startedAt and (os.clock() - self.startedAt) or nil
			self.startedAt = nil
			timer.Visible = false
			task.spawn(function()
				if not self.claimParkour then
					return
				end
				local ok, result = pcall(function()
					return self.claimParkour:InvokeServer()
				end)
				if not ok or typeof(result) ~= "table" then
					return
				end
				local time = seconds and ("Tiempo: " .. clockOf(seconds)) or "¡Lo lograste!"
				if result.ok then
					LobbyGames.celebrate(ctx, {
						icon = "🏆",
						title = result.first and "¡PRIMERA CIMA!" or "¡CIMA!",
						subtitle = time,
						notas = result.reward,
					})
				elseif result.wait then
					ctx.toast(string.format("¡Cima! %s · el próximo premio en %s", time, Minigames.clock(result.wait)))
				end
			end)
			return true
		end
		return false
	end

	return self
end

--[[
	LA TARJETA DE PREMIO: aparece arriba al centro con rebote, con su icono
	grande, un titulo, una linea y las notas contando hacia arriba ("+30 ♪"),
	mientras cae confeti y suena la fanfarria. Se va sola.
	info: { icon, title, subtitle, notas?, tint? }
]]
function LobbyGames.celebrate(ctx, info)
	local tint = UI.pastel[info.tint or "butter"]
	local card = Instance.new("Frame")
	card.Name = "Reward"
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.new(0.5, 0, 0.32, 0)
	card.Size = UDim2.new(0, 360, 0, 190)
	card.BackgroundColor3 = Color3.new(1, 1, 1)
	card.Parent = ctx.gui
	UI.corner(card, 28)
	UI.stroke(card, tint.lip, 4, 0)
	local fill = Instance.new("UIGradient")
	fill.Rotation = 90
	fill.Color = ColorSequence.new(tint.top, tint.fill)
	fill.Parent = card
	UI.shine(card, 1.6, 28)
	local fit = UI.fit(card, 1100, 640, 0.6, 1)

	local function label(text, size, y, color)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Font = UI.font.display
		l.Text = text
		l.TextSize = size
		l.TextColor3 = color or tint.ink
		l.AnchorPoint = Vector2.new(0.5, 0)
		l.Position = UDim2.new(0.5, 0, 0, y)
		l.Size = UDim2.new(1, -20, 0, size + 6)
		l.Parent = card
		return l
	end
	local icon = label(info.icon or "♪", 54, -34)
	label(info.title or "", 30, 30)
	label(info.subtitle or "", 18, 70, tint.ink:Lerp(Color3.new(1, 1, 1), 0.25))
	local amount = label("", 40, 108)
	if info.notas then
		task.spawn(function()
			local n = info.notas
			local steps = math.min(n, 24)
			for i = 1, steps do
				amount.Text = string.format("+%d ♪", math.floor(n * i / steps))
				task.wait(0.03)
			end
			amount.Text = string.format("+%d ♪", n)
			UI.pop(amount, 1.4)
		end)
	end
	-- La manita del icono se mece.
	task.spawn(function()
		for _ = 1, 6 do
			tween(icon, 0.25, { Rotation = 12 }, Enum.EasingStyle.Sine).Completed:Wait()
			tween(icon, 0.25, { Rotation = -12 }, Enum.EasingStyle.Sine).Completed:Wait()
		end
	end)

	-- Confeti desde la tarjeta.
	local tints = { "pink", "mint", "sky", "lilac", "butter", "peach" }
	local rng = Random.new()
	for i = 1, 36 do
		local bit = Instance.new("Frame")
		bit.BorderSizePixel = 0
		bit.BackgroundColor3 = UI.pastel[tints[(i - 1) % #tints + 1]].fill
		bit.Size = UDim2.new(0, rng:NextInteger(7, 12), 0, rng:NextInteger(10, 16))
		bit.AnchorPoint = Vector2.new(0.5, 0.5)
		bit.Position = UDim2.new(0.5, 0, 0.32, 0)
		bit.Rotation = rng:NextNumber(0, 360)
		bit.Parent = ctx.gui
		local a = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(0.15, 0.45)
		tween(bit, rng:NextNumber(1.2, 2), {
			Position = UDim2.new(0.5 + math.cos(a) * r, 0, 0.32 + math.sin(a) * r * 0.9 + 0.25, 0),
			Rotation = bit.Rotation + rng:NextNumber(-360, 360),
			BackgroundTransparency = 1,
		}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		task.delay(2.2, function()
			bit:Destroy()
		end)
	end

	local sounds = ctx.sounds or {}
	if sounds.fanfare then
		sounds.fanfare:Play()
	end
	if sounds.reward then
		task.delay(0.25, function()
			sounds.reward:Play()
		end)
	end
	UI.pop(card, 0.3)
	task.delay(3.4, function()
		tween(fit, 0.25, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In).Completed:Wait()
		card:Destroy()
	end)
	return card
end

return LobbyGames
