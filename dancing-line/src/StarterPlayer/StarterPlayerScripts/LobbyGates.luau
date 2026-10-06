--[[
	LAS PUERTAS DE LAS ZONAS (09/10/2026), del lado del cliente: el seto
	del parque tiene una puerta grande en cada zona tematica (las arma
	Lobby, cerradas). Aqui se abren hacia fuera cuando te acercas (a menos
	de OPEN_AT studs) y se cierran cuando te vas, despacio y con un rebote
	suave al final. Cada jugador las ve abrirse para el (y pasa por ellas:
	el choque de tu personaje lo calcula tu maquina).
]]

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))

local LobbyGates = {}

LobbyGates.OPEN_AT = 30
LobbyGates.OPEN_ANGLE = math.rad(100)

-- Cuanto se abre (0..1) con suavidad: sale rapido y frena al final.
function LobbyGates.ease(t)
	t = math.clamp(t, 0, 1)
	return 1 - (1 - t) ^ 3
end

function LobbyGates.start()
	local self = { gates = {} }
	local player = Players.LocalPlayer
	for _, b in ipairs(Lobby.BIOMES) do
		self.gates[b.id] = { frame = Lobby.gateFrame(b.id), open = 0, model = nil }
	end
	local function findModels()
		local lobby = workspace:FindFirstChild("Lobby")
		local fence = lobby and lobby:FindFirstChild("ParkFence", true)
		if not fence then
			return
		end
		for id, g in pairs(self.gates) do
			if not (g.model and g.model.Parent) then
				g.model = fence:FindFirstChild("Gate_" .. id)
				g.doors = nil
			end
			if g.model and not g.doors then
				g.doors = {}
				for _, d in ipairs(g.model:GetChildren()) do
					if d:IsA("Model") and d.Name == "GateDoor" then
						local s = d:GetAttribute("Side") or 1
						-- La bisagra, de los datos (no de las piezas: con
						-- streaming podrian llegar tarde).
						table.insert(g.doors, { model = d, side = s, hinge = g.frame * CFrame.new(s * Lobby.GATE_HALF, 0, 0) })
					end
				end
			end
		end
	end
	local lastFind = 0
	self.connection = RunService.Heartbeat:Connect(function(dt)
		if self.paused then
			return
		end
		local now = os.clock()
		if now - lastFind > 1 then
			lastFind = now
			findModels()
		end
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		for _, g in pairs(self.gates) do
			local near = root and ((root.Position - g.frame.Position) * Vector3.new(1, 0, 1)).Magnitude < LobbyGates.OPEN_AT
			local target = near and 1 or 0
			local before = g.open
			g.open = math.clamp(g.open + (target > g.open and dt / 1.1 or -dt / 1.4), 0, 1)
			if g.doors and (g.open ~= before or not g.placed) then
				g.placed = true
				local angle = LobbyGates.OPEN_ANGLE * LobbyGates.ease(g.open)
				for _, d in ipairs(g.doors) do
					if d.model.Parent then
						-- Hacia fuera (hacia la zona): la de la derecha gira
						-- al reves que la de la izquierda.
						d.model:PivotTo(d.hinge * CFrame.Angles(0, -d.side * angle, 0))
					end
				end
			end
		end
	end)
	function self.setActive(on)
		self.paused = not on
	end
	return self
end

return LobbyGates
