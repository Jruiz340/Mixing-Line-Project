--[[
	OwnerPanel — el panel del DUEÑO en la plaza (06/11/2026). Solo él lo ve.
	El dueño: "ponme otro botón que solo pueda ver yo y usar yo para poder
	volar en el lobby y moverme rápido, para kick usuarios".

	  - VOLAR: el avatar vuela hacia donde mira la cámara con el movimiento
	    de siempre (WASD / palanca); Espacio sube, Shift o Q baja (y en el
	    móvil, los botones ▲ ▼ del panel). Sin gravedad mientras vuela.
	  - RÁPIDO: corre al triple (y vuela más deprisa).
	  - SACAR: la lista de los jugadores del servidor; dos toques en "Sacar"
	    (el segundo confirma) y el servidor lo expulsa (OwnerService
	    comprueba que eres tú).
	  - DINERO DE PRUEBAS (21/11/2026, el dueño: "dame un botón a mí para
	    agregarme dinero del juego y poder quitármelo, para hacer pruebas"):
	    notas, corazones y cubos con − / + / 0 (OwnerWallet en
	    ProgressService; el servidor comprueba que eres tú).
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local OwnerPanel = {}

local INK = Color3.fromRGB(250, 246, 240)
local PANEL = Color3.fromRGB(24, 22, 32)
local GOLD = Color3.fromRGB(255, 205, 90)
local RED = Color3.fromRGB(226, 84, 96)

local function corner(o, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 10)
	c.Parent = o
end

local function button(parent, txt, pos, dims, color)
	local b = Instance.new("TextButton")
	b.AutoButtonColor = true
	b.Font = Enum.Font.GothamBold
	b.TextSize = 15
	b.Text = txt
	b.TextColor3 = color and PANEL or INK
	b.BackgroundColor3 = color or Color3.fromRGB(56, 52, 72)
	b.Position = pos
	b.Size = dims
	b.Parent = parent
	corner(b, 10)
	return b
end

function OwnerPanel.build(ctx)
	local player = Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name = "DL_OwnerPanel"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 40
	gui.Enabled = false
	gui.Parent = player:WaitForChild("PlayerGui")

	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(1, 0.5)
	frame.Position = UDim2.new(1, -16, 0.5, 0)
	frame.Size = UDim2.new(0, 300, 1, -40)
	local tope = Instance.new("UISizeConstraint")
	tope.MaxSize = Vector2.new(300, 600)
	tope.Parent = frame
	frame.BackgroundColor3 = PANEL
	frame.BackgroundTransparency = 0.06
	frame.Parent = gui
	corner(frame, 16)

	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBold
	title.TextSize = 20
	title.TextColor3 = INK
	title.Text = "Panel del dueño"
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Position = UDim2.fromOffset(16, 10)
	title.Size = UDim2.new(1, -80, 0, 30)
	title.Parent = frame
	local close = button(frame, "✕", UDim2.new(1, -48, 0, 10), UDim2.fromOffset(36, 32))

	local flyB = button(frame, "Volar: no", UDim2.fromOffset(16, 52), UDim2.new(0.5, -20, 0, 42))
	local fastB = button(frame, "Rápido: no", UDim2.new(0.5, 4, 0, 52), UDim2.new(0.5, -20, 0, 42))
	local upB = button(frame, "▲ Subir", UDim2.fromOffset(16, 100), UDim2.new(0.5, -20, 0, 36))
	local downB = button(frame, "▼ Bajar", UDim2.new(0.5, 4, 0, 100), UDim2.new(0.5, -20, 0, 36))

	-- EL DINERO DE PRUEBAS: una fila por moneda, con su cantidad y − / + / 0
	local moneyTitle = title:Clone()
	moneyTitle.Text = "Dinero de pruebas"
	moneyTitle.TextSize = 15
	moneyTitle.Position = UDim2.fromOffset(16, 144)
	moneyTitle.Parent = frame
	local walletRemote = ctx.Remotes:WaitForChild("OwnerWallet", 10)
	local MONEY = {
		{ kind = "notas", name = "Notas", attr = "Notas", step = 1000 },
		{ kind = "corazones", name = "Corazones", attr = "Hearts", step = 5 },
		{ kind = "cubos", name = "Cubos", attr = "Cubos", step = 1 },
	}
	for i, m in ipairs(MONEY) do
		local y = 176 + (i - 1) * 38
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.GothamMedium
		label.TextSize = 14
		label.TextColor3 = INK
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Position = UDim2.fromOffset(16, y)
		label.Size = UDim2.new(1, -170, 0, 32)
		label.Parent = frame
		local function show()
			label.Text = string.format("%s: %d", m.name, player:GetAttribute(m.attr) or 0)
		end
		show()
		player:GetAttributeChangedSignal(m.attr):Connect(show)
		local function send(n)
			if not walletRemote then
				return
			end
			task.spawn(function()
				pcall(function()
					walletRemote:InvokeServer(m.kind, n)
				end)
			end)
		end
		local minus = button(frame, "−" .. m.step, UDim2.new(1, -152, 0, y), UDim2.fromOffset(56, 32))
		local plus = button(frame, "+" .. m.step, UDim2.new(1, -92, 0, y), UDim2.fromOffset(56, 32))
		local zero = button(frame, "0", UDim2.new(1, -32, 0, y), UDim2.fromOffset(24, 32), RED)
		minus.TextSize, plus.TextSize = 13, 13
		minus.MouseButton1Click:Connect(function()
			send(-m.step)
		end)
		plus.MouseButton1Click:Connect(function()
			send(m.step)
		end)
		zero.MouseButton1Click:Connect(function()
			send("cero")
		end)
	end

	local listTitle = title:Clone()
	listTitle.Text = "Jugadores en el servidor"
	listTitle.TextSize = 15
	listTitle.Position = UDim2.fromOffset(16, 294)
	listTitle.Parent = frame
	local list = Instance.new("ScrollingFrame")
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.Position = UDim2.fromOffset(12, 326)
	list.Size = UDim2.new(1, -24, 1, -338)
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.new()
	list.ScrollBarThickness = 4
	list.Parent = frame
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.Parent = list

	local api = {}
	local flying, fast = false, false
	local vertical = 0
	local holdUp, holdDown = false, false
	local mover, attach, conn = nil, nil, nil

	local function humanoid()
		local char = player.Character
		return char and char:FindFirstChildOfClass("Humanoid"), char and char:FindFirstChild("HumanoidRootPart")
	end

	local function stopFly()
		if conn then
			conn:Disconnect()
			conn = nil
		end
		if mover then
			mover:Destroy()
			mover = nil
		end
		if attach then
			attach:Destroy()
			attach = nil
		end
		local hum = humanoid()
		if hum then
			hum.PlatformStand = false
		end
	end

	local function startFly()
		local hum, root = humanoid()
		if not hum or not root then
			return false
		end
		attach = Instance.new("Attachment")
		attach.Parent = root
		mover = Instance.new("LinearVelocity")
		mover.Attachment0 = attach
		mover.MaxForce = math.huge
		mover.RelativeTo = Enum.ActuatorRelativeTo.World
		mover.VectorVelocity = Vector3.zero
		mover.Parent = root
		conn = RunService.Heartbeat:Connect(function()
			local h, r = humanoid()
			if not h or not r or not mover then
				return
			end
			local speed = fast and 90 or 40
			local move = h.MoveDirection
			local up = 0
			if holdUp or UserInputService:IsKeyDown(Enum.KeyCode.Space) then
				up += 1
			end
			if holdDown or UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.Q) then
				up -= 1
			end
			-- hacia donde mira la cámara (también arriba o abajo si miras así)
			local look = workspace.CurrentCamera.CFrame.LookVector
			local forward = Vector3.new(look.X, 0, look.Z)
			local aim = Vector3.zero
			if move.Magnitude > 0.05 and forward.Magnitude > 0.05 then
				aim = move * speed + Vector3.new(0, look.Y * speed * move:Dot(forward.Unit), 0)
			end
			mover.VectorVelocity = aim + Vector3.new(0, up * speed * 0.8, 0)
		end)
		return true
	end

	local function refreshButtons()
		flyB.Text = flying and "Volar: sí" or "Volar: no"
		flyB.BackgroundColor3 = flying and GOLD or Color3.fromRGB(56, 52, 72)
		flyB.TextColor3 = flying and PANEL or INK
		fastB.Text = fast and "Rápido: sí" or "Rápido: no"
		fastB.BackgroundColor3 = fast and GOLD or Color3.fromRGB(56, 52, 72)
		fastB.TextColor3 = fast and PANEL or INK
		local hum = humanoid()
		if hum then
			hum.WalkSpeed = fast and 48 or 16
		end
	end

	flyB.MouseButton1Click:Connect(function()
		if flying then
			stopFly()
			flying = false
		else
			flying = startFly()
		end
		refreshButtons()
	end)
	fastB.MouseButton1Click:Connect(function()
		fast = not fast
		refreshButtons()
	end)
	upB.MouseButton1Down:Connect(function()
		holdUp = true
	end)
	upB.MouseButton1Up:Connect(function()
		holdUp = false
	end)
	downB.MouseButton1Down:Connect(function()
		holdDown = true
	end)
	downB.MouseButton1Up:Connect(function()
		holdDown = false
	end)

	local function renderPlayers()
		for _, c in ipairs(list:GetChildren()) do
			if c:IsA("GuiObject") then
				c:Destroy()
			end
		end
		for _, other in ipairs(Players:GetPlayers()) do
			local row = Instance.new("Frame")
			row.BackgroundColor3 = Color3.fromRGB(40, 36, 52)
			row.Size = UDim2.new(1, -6, 0, 40)
			row.Parent = list
			corner(row, 8)
			local name = Instance.new("TextLabel")
			name.BackgroundTransparency = 1
			name.Font = Enum.Font.GothamMedium
			name.TextSize = 14
			name.TextColor3 = INK
			name.TextXAlignment = Enum.TextXAlignment.Left
			name.Text = "  " .. other.DisplayName .. (other == player and "  (tú)" or "")
			name.Size = UDim2.new(1, -100, 1, 0)
			name.Parent = row
			if other ~= player then
				local kick = button(row, "Sacar", UDim2.new(1, -90, 0.5, -15), UDim2.fromOffset(84, 30), RED)
				local armed = false
				kick.MouseButton1Click:Connect(function()
					if not armed then
						armed = true
						kick.Text = "¿Seguro?"
						task.delay(3, function()
							if kick.Parent then
								armed = false
								kick.Text = "Sacar"
							end
						end)
						return
					end
					ctx.Remotes:WaitForChild("AdminKick"):FireServer(other.UserId)
					kick.Text = "Fuera"
					kick.Active = false
				end)
			end
		end
	end
	Players.PlayerAdded:Connect(function()
		if gui.Enabled then
			renderPlayers()
		end
	end)
	Players.PlayerRemoving:Connect(function()
		if gui.Enabled then
			task.defer(renderPlayers)
		end
	end)
	player.CharacterAdded:Connect(function()
		stopFly()
		flying = false
		task.wait(0.5)
		refreshButtons()
	end)

	function api.toggle()
		gui.Enabled = not gui.Enabled
		if gui.Enabled then
			renderPlayers()
			refreshButtons()
		end
	end
	-- Al irse de la plaza (a un nivel), dejar de volar y la velocidad normal.
	function api.leaveLobby()
		if flying then
			stopFly()
			flying = false
		end
		gui.Enabled = false
	end
	close.MouseButton1Click:Connect(function()
		gui.Enabled = false
	end)
	return api
end

return OwnerPanel
