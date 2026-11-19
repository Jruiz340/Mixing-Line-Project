--[[
	TorreParkour (18/11/2026): lo que SE MUEVE en la torre que sigue subiendo
	(TorreArriba), en el cliente (cada uno ve su torre viva, como el resto
	del parque):
	  - "Cae": la plataforma tiembla al pisarla, se hunde y vuelve a salir.
	  - "Gira": las barras dan vueltas; si te tocan, vuelves al puesto.
	  - "Lava"/"Devuelve": tocarla te devuelve a tu último puesto.
	  - "Salto": el trampolín te lanza hacia arriba.
	Y el PUESTO: el último que tocaste en esta subida (lo marca LobbyGames al
	pisar un puesto); una pastilla abajo con el puesto y la altura mientras
	estás en la torre, y un botón para volver al puesto.

	TorreParkour.start(gui) -> { marcar(n, pos), devolver() }
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))
local TA = require(Modules:WaitForChild("TorreArriba"))

local TorreParkour = {}

local NUNITO = "rbxasset://fonts/families/Nunito.json"

function TorreParkour.start(gui)
	local player = Players.LocalPlayer
	local self = { puesto = nil, posPuesto = nil }
	local barras = {}
	local vistos = {}
	local ultimoDevolver = 0

	local function raiz()
		local ch = player.Character
		return ch and ch:FindFirstChild("HumanoidRootPart"), ch
	end
	local function esMio(hit)
		local ch = player.Character
		return ch ~= nil and hit:IsDescendantOf(ch)
	end

	function self.devolver()
		if os.clock() - ultimoDevolver < 0.8 then
			return
		end
		ultimoDevolver = os.clock()
		local hrp, ch = raiz()
		if not hrp or not ch then
			return
		end
		local destino = self.posPuesto or Lobby.parkourStart().Position
		hrp.AssemblyLinearVelocity = Vector3.zero
		ch:PivotTo(CFrame.new(destino + Vector3.new(0, 3, 0)))
		-- un destello rojo corto
		if self.flash then
			self.flash.BackgroundTransparency = 0.6
			TweenService:Create(self.flash, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
		end
	end

	function self.marcar(n, pos)
		if not self.puesto or n ~= self.puesto then
			self.puesto = n
			self.posPuesto = pos
		end
	end

	local function preparar(p)
		if vistos[p] or not p:IsA("BasePart") then
			return
		end
		if p:GetAttribute("Cae") then
			vistos[p] = true
			local cf0, abajo = p.CFrame, false
			p.Touched:Connect(function(hit)
				if abajo or not esMio(hit) then
					return
				end
				abajo = true
				-- tiembla, se hunde y desaparece; vuelve al rato
				local t0 = os.clock()
				while os.clock() - t0 < 0.55 and p.Parent do
					p.CFrame = cf0 * CFrame.new(math.random() * 0.16 - 0.08, 0, math.random() * 0.16 - 0.08)
					RunService.RenderStepped:Wait()
				end
				p.CFrame = cf0
				TweenService:Create(p, TweenInfo.new(0.35), { Transparency = 0.85 }):Play()
				task.wait(0.15)
				p.CanCollide = false
				task.wait(2.4)
				p.CanCollide = true
				TweenService:Create(p, TweenInfo.new(0.3), { Transparency = 0 }):Play()
				abajo = false
			end)
		end
		if p:GetAttribute("Gira") then
			vistos[p] = true
			table.insert(barras, { p = p, v = p:GetAttribute("Gira"), c = p:GetAttribute("Centro") or p.Position, cf0 = p.CFrame })
		end
		if p:GetAttribute("Devuelve") then
			vistos[p] = true
			p.Touched:Connect(function(hit)
				if esMio(hit) then
					self.devolver()
				end
			end)
		end
		if p:GetAttribute("Salto") then
			vistos[p] = true
			local ultimo = 0
			p.Touched:Connect(function(hit)
				if not esMio(hit) or os.clock() - ultimo < 0.4 then
					return
				end
				ultimo = os.clock()
				local hrp = raiz()
				if hrp then
					local v = hrp.AssemblyLinearVelocity
					hrp.AssemblyLinearVelocity = Vector3.new(v.X, p:GetAttribute("Salto"), v.Z)
				end
				-- el trampolín se hunde y rebota
				local cf0 = p.CFrame
				p.CFrame = cf0 * CFrame.new(0, -0.25, 0)
				TweenService:Create(p, TweenInfo.new(0.35, Enum.EasingStyle.Elastic), { CFrame = cf0 }):Play()
			end)
		end
	end
	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA("BasePart") and (d:GetAttribute("Cae") or d:GetAttribute("Gira") or d:GetAttribute("Devuelve") or d:GetAttribute("Salto")) then
			preparar(d)
		end
	end
	workspace.DescendantAdded:Connect(function(d)
		if d:IsA("BasePart") then
			task.defer(function()
				if d:GetAttribute("Cae") or d:GetAttribute("Gira") or d:GetAttribute("Devuelve") or d:GetAttribute("Salto") then
					preparar(d)
				end
			end)
		end
	end)

	-- las barras giran (todas a la vez, con el reloj)
	RunService.RenderStepped:Connect(function()
		local t = os.clock()
		for i = #barras, 1, -1 do
			local b = barras[i]
			if not b.p.Parent then
				vistos[b.p] = nil
				table.remove(barras, i)
			else
				local giroBase = b.cf0 - b.cf0.Position
				b.p.CFrame = CFrame.new(b.c) * CFrame.Angles(0, t * b.v, 0) * giroBase
			end
		end
	end)

	-- LA PASTILLA de la torre: puesto y altura, y volver al puesto
	local centro = Lobby.at(Lobby.PARKOUR.at[1], Lobby.PARKOUR.at[2], 0)
	local marco = Instance.new("Frame")
	marco.Name = "TorrePastilla"
	marco.AnchorPoint = Vector2.new(0.5, 1)
	marco.Position = UDim2.new(0.5, 0, 1, -150)
	marco.Size = UDim2.fromOffset(420, 54)
	marco.BackgroundColor3 = Color3.fromHex("#1E1610")
	marco.BackgroundTransparency = 0.15
	marco.Visible = false
	marco.Parent = gui
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(1, 0)
	c.Parent = marco
	local st = Instance.new("UIStroke")
	st.Color = Color3.fromHex("#C4964A")
	st.Thickness = 2
	st.Parent = marco
	local esc = Instance.new("UIScale")
	esc.Parent = marco
	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.FontFace = Font.new(NUNITO, Enum.FontWeight.ExtraBold)
	lbl.TextSize = 22
	lbl.TextColor3 = Color3.fromHex("#EFE3C8")
	lbl.Position = UDim2.fromOffset(18, 0)
	lbl.Size = UDim2.new(1, -150, 1, 0)
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = marco
	local volver = Instance.new("TextButton")
	volver.Name = "VolverPuesto"
	volver.AnchorPoint = Vector2.new(1, 0.5)
	volver.Position = UDim2.new(1, -8, 0.5, 0)
	volver.Size = UDim2.fromOffset(130, 40)
	volver.BackgroundColor3 = Color3.fromHex("#EFE3C8")
	volver.FontFace = Font.new(NUNITO, Enum.FontWeight.ExtraBold)
	volver.TextSize = 18
	volver.TextColor3 = Color3.fromHex("#2A1D15")
	volver.Text = "Al puesto"
	volver.Parent = marco
	local vc = Instance.new("UICorner")
	vc.CornerRadius = UDim.new(1, 0)
	vc.Parent = volver
	volver.Activated:Connect(function()
		if self.posPuesto then
			ultimoDevolver = 0
			self.devolver()
		end
	end)
	local flash = Instance.new("Frame")
	flash.Name = "TorreFlash"
	flash.BackgroundColor3 = Color3.fromRGB(232, 87, 74)
	flash.BackgroundTransparency = 1
	flash.BorderSizePixel = 0
	flash.Size = UDim2.fromScale(1, 1)
	flash.ZIndex = 50
	flash.Parent = gui
	self.flash = flash
	local cumbre = TA.pasos().cumbre
	RunService.Heartbeat:Connect(function()
		local hrp = raiz()
		local cerca = false
		if hrp then
			local d = (hrp.Position - centro) * Vector3.new(1, 0, 1)
			cerca = d.Magnitude < 40 and hrp.Position.Y > 6
		end
		marco.Visible = cerca and gui.Enabled ~= false
		if cerca then
			local cam = workspace.CurrentCamera
			local v = cam and cam.ViewportSize or Vector2.new(1280, 720)
			esc.Scale = math.clamp(math.min(v.X / 1280, v.Y / 720), 0.7, 1.3)
			local alto = math.max(0, math.floor(hrp.Position.Y))
			lbl.Text = string.format("Puesto %d de %d  ·  altura %d / %d", self.puesto or 0, #TA.TRAMOS + 1, alto, math.floor(cumbre))
			volver.Visible = self.posPuesto ~= nil
		end
	end)
	return self
end

return TorreParkour
