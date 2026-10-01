--[[
	LobbyService
	Arma la plaza (Lobby.build) una vez, y decide cuando cada jugador TIENE
	personaje. La regla: en el lobby eres tu avatar; jugando eres la linea y
	el avatar desaparece de la plaza para los demas. Por eso el avatar no se
	carga solo (CharacterAutoLoads = false, en GameSetup): se carga cuando
	el cliente dice que esta en el lobby, y se destruye cuando dice que va a
	jugar. Al volver reaparece dentro de la sala del mundo del que vino.

	El cliente solo informa donde esta; el servidor es quien mueve el avatar.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))

local Remotes = Modules:WaitForChild("Remotes")
local setPresence = Remotes:WaitForChild("SetPresence")

-- Los niveles oficiales del editor se cargan del DataStore al arrancar;
-- el hub los cuenta en los letreros, asi que espera a que esten.
task.spawn(function()
	if not ReplicatedStorage:GetAttribute("OfficialsLoaded") then
		ReplicatedStorage:GetAttributeChangedSignal("OfficialsLoaded"):Wait()
	end
	Lobby.build(workspace)
end)

--[[
	Estatuas del Salon de la fama: los tres jugadores con mas puntos
	(ProgressService escribe los puntos en MixingLine_Fame_v1) aparecen
	sobre el podio con su avatar de verdad, quietos y con su nombre. Se
	renuevan cada pocos minutos. Sin datos (o en Studio sin acceso a la
	API) el podio se queda vacio.
]]
local fameStore = DataStoreService:GetOrderedDataStore("MixingLine_Fame_v1")
local FAME_REFRESH = 300
local MEDALS = { "🥇", "🥈", "🥉" }

local function statue(userId, place, points, podium, facing)
	local ok, model = pcall(function()
		return Players:CreateHumanoidModelFromUserId(userId)
	end)
	if not ok or not model then
		return nil
	end
	local okName, name = pcall(function()
		return Players:GetNameFromUserIdAsync(userId)
	end)
	--[[
		Una estatua es un avatar de pie y quieto. La clave: NO se anclan
		todas las partes. Un avatar se sostiene por sus uniones (Motor6D)
		colgando de la raiz; si se anclan todas, cada parte se queda donde
		estaba y el cuerpo sale descosido, unas piezas arriba y otras
		abajo. Se ancla SOLO la raiz y el esqueleto hace el resto.
	]]
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local root = model:FindFirstChild("HumanoidRootPart")
	if humanoid then
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humanoid.WalkSpeed = 0
		humanoid.JumpPower = 0
		humanoid.AutoRotate = false
		humanoid.BreakJointsOnDeath = false
		-- Que no intente caerse, nadar ni trepar mientras esta en el podio.
		pcall(function()
			humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
			humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
			humanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
		end)
		--[[
			La pose: si el jugador tiene comprada una animacion de estar de
			pie (su paquete de animaciones), se usa LA SUYA; es parte de su
			personaje y por eso se ve en su estatua. Si no tiene, la de
			siempre. Sin esto nace en pose de T.
		]]
		pcall(function()
			local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoid)
			local pose = Instance.new("Animation")
			pose.AnimationId = humanoid.RigType == Enum.HumanoidRigType.R6
				and "rbxassetid://180435571" or "rbxassetid://507766666"
			local propia = select(2, pcall(function()
				return Players:GetHumanoidDescriptionFromUserId(userId).IdleAnimation
			end))
			if typeof(propia) == "number" and propia ~= 0 then
				pose.AnimationId = "rbxassetid://" .. propia
			end
			animator:LoadAnimation(pose):Play()
		end)
	end
	for _, part in ipairs(model:GetDescendants()) do
		if part:IsA("BasePart") then
			part.Anchored = (part == root)
			part.CanCollide = false
			part.Massless = part ~= root
		end
	end
	model.Name = "Statue" .. place
	--[[
		Los pies sobre el escalon, mirando a la plaza. La altura NO se saca
		de la caja que ocupa el modelo (con las piernas colgando del rig
		sale mal y la estatua queda flotando), sino del propio avatar: el
		pivote esta en la cadera, a HipHeight + media pierna del suelo.
	]]
	local spot = podium.CFrame.Position + Vector3.new(0, podium.Size.Y / 2, 0)
	local rootHeight = root and (root.Size.Y / 2) or 1
	local hip = (humanoid and humanoid.HipHeight or 2) + rootHeight
	model:PivotTo(CFrame.lookAt(spot + Vector3.new(0, hip, 0), spot + Vector3.new(0, hip, 0) + facing))

	local head = model:FindFirstChild("Head")
	if head then
		local tag = Instance.new("BillboardGui")
		tag.Size = UDim2.fromOffset(200, 50)
		tag.StudsOffset = Vector3.new(0, 2.6, 0)
		tag.MaxDistance = 90
		tag.Parent = head
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Size = UDim2.fromScale(1, 1)
		label.Font = Enum.Font.FredokaOne
		label.TextScaled = true
		label.TextColor3 = Color3.new(1, 1, 1)
		label.TextStrokeTransparency = 0.4
		label.Text = string.format("%s %s\n%d puntos", MEDALS[place], okName and name or "?", points)
		label.Parent = tag
	end
	return model
end

local function refreshFame()
	local lobby = workspace:FindFirstChild("Lobby")
	local room = lobby and lobby:FindFirstChild("Room_fama", true)
	local board = lobby and lobby:FindFirstChild("RecordsBoard")
	if not room then
		return
	end
	local ok, page = pcall(function()
		return fameStore:GetSortedAsync(false, 3, 1):GetCurrentPage()
	end)
	if not ok then
		return
	end
	local facing = board and board.CFrame.LookVector or Vector3.new(0, 0, 1)
	facing = Vector3.new(facing.X, 0, facing.Z).Unit
	local folder = Instance.new("Folder")
	folder.Name = "FameStatues"
	for place, entry in ipairs(page) do
		local podium = room:FindFirstChild("Podium" .. place, true)
		local userId = tonumber(entry.key)
		if podium and userId then
			local model = statue(userId, place, entry.value, podium, facing)
			if model then
				model.Parent = folder
			end
		end
	end
	local old = lobby:FindFirstChild("FameStatues")
	if old then
		old:Destroy()
	end
	folder.Parent = lobby
end

task.spawn(function()
	workspace:WaitForChild("Lobby", 120)
	while true do
		pcall(refreshFame)
		task.wait(FAME_REFRESH)
	end
end)

-- Donde esta cada jugador: "lobby" o "playing". Sin entrada = todavia no
-- ha dicho nada (esta cargando).
local presence = {}
-- Quitar el avatar a proposito no es morir: no hay que reaparecerlo.
local removingOnPurpose = {}

local RESPAWN_SECONDS = 1.5

local function spawnAt(player, worldId)
	-- Sin plaza todavia no hay donde aparecer.
	if not workspace:FindFirstChild("Lobby") then
		workspace:WaitForChild("Lobby", 30)
	end
	player:LoadCharacter()
	local character = player.Character
	if not character then
		return
	end
	if worldId then
		local root = character:WaitForChild("HumanoidRootPart", 5)
		if root then
			character:PivotTo(Lobby.spawnFrame(worldId))
		end
	end
end

local function removeCharacter(player)
	local character = player.Character
	if character then
		removingOnPurpose[player] = true
		character:Destroy()
		removingOnPurpose[player] = nil
	end
end

--[[
	La plaza no es una trampa: quien se cae por el borde vuelve arriba
	sano y salvo, sin morir y sin pantalla de espera. Se rescata ANTES de
	que la caida lo mate, por eso el umbral esta cerca del suelo y no en
	el fondo del mundo.
]]
local RESCUE_Y = Lobby.ORIGIN.Y - 40

local function rescue(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or root.CFrame.Position.Y > RESCUE_Y then
		return
	end
	character:PivotTo(Lobby.spawnFrame(nil))
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
end

task.spawn(function()
	while true do
		task.wait(0.4)
		for player, where in pairs(presence) do
			if where == "lobby" then
				pcall(rescue, player)
			end
		end
	end
end)

-- Caerse de la isla (o cualquier muerte) devuelve al jugador a la plaza,
-- siempre que siga en el lobby.
local function watch(player)
	player.CharacterRemoving:Connect(function()
		if removingOnPurpose[player] then
			return
		end
		task.delay(RESPAWN_SECONDS, function()
			if player.Parent and presence[player] == "lobby" and not player.Character then
				spawnAt(player, nil)
			end
		end)
	end)

	--[[
		Morir NO quita el avatar por si solo: este juego carga los avatares
		a mano (CharacterAutoLoads = false), asi que sin esto quien moria se
		quedaba sin personaje para siempre. Pasaba al caer al vacio.
	]]
	player.CharacterAdded:Connect(function(character)
		local humanoid = character:WaitForChild("Humanoid", 10)
		if not humanoid then
			return
		end
		humanoid.Died:Connect(function()
			task.delay(RESPAWN_SECONDS, function()
				if player.Parent and presence[player] == "lobby" then
					spawnAt(player, nil)
				end
			end)
		end)
	end)
end

Players.PlayerAdded:Connect(watch)
for _, player in ipairs(Players:GetPlayers()) do
	watch(player)
end

Players.PlayerRemoving:Connect(function(player)
	presence[player] = nil
	removingOnPurpose[player] = nil
end)

setPresence.OnServerEvent:Connect(function(player, where, worldId)
	if where ~= "lobby" and where ~= "playing" then
		return
	end
	if worldId ~= nil and typeof(worldId) ~= "string" then
		worldId = nil
	end

	local before = presence[player]
	presence[player] = where

	if where == "lobby" then
		if not player.Character or before ~= "lobby" then
			removeCharacter(player)
			spawnAt(player, worldId)
		end
	else
		removeCharacter(player)
	end
end)
