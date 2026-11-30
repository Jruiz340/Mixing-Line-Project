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
local Config = require(Modules:WaitForChild("Config"))
local Scenery = require(Modules:WaitForChild("Scenery"))

local Remotes = Modules:WaitForChild("Remotes")
local setPresence = Remotes:WaitForChild("SetPresence")

-- Los niveles oficiales del editor se cargan del DataStore al arrancar;
-- el hub los cuenta en los letreros, asi que espera a que esten.
task.spawn(function()
	if not ReplicatedStorage:GetAttribute("OfficialsLoaded") then
		ReplicatedStorage:GetAttributeChangedSignal("OfficialsLoaded"):Wait()
	end
	Lobby.build(workspace)
	-- (21/11/2026) el mapa de lo que no pisan los animales (Lobby.mapaObstaculos)
	local ok, err = pcall(function()
		local mapa = Instance.new("StringValue")
		mapa.Name = "LobbyMapaFauna"
		mapa.Value = Lobby.mapaObstaculos(workspace:WaitForChild("Lobby"))
		mapa.Parent = ReplicatedStorage
	end)
	if not ok then
		warn("LobbyMapaFauna: " .. tostring(err))
	end
	-- (22/11/2026) los sitios de las escenas de cada zona, para las
	-- actividades de los noobs (atributos "zona_Escena" = posición)
	pcall(function()
		local BV = require(Modules:WaitForChild("BiomasVida"))
		local f = Instance.new("Folder")
		f.Name = "LobbySitiosVida"
		for zona, l in pairs(BV.SITIOS) do
			for nombre, p in pairs(l) do
				f:SetAttribute(zona .. "_" .. nombre, p)
			end
		end
		f.Parent = ReplicatedStorage
	end)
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
local MEDALS = { "1.º", "2.º", "3.º" }

--[[
	Un avatar de verdad de pie y quieto en `feet` (el punto del suelo entre
	sus pies), mirando hacia `facing`. Lo usan las estatuas y el tendero de
	la tienda. Devuelve el modelo y su Humanoid (o nil si no se pudo cargar:
	sin acceso a la API, por ejemplo).
]]
--[[
	(12/11/2026) Los del podio BAILAN, cada puesto con un baile distinto (el
	dueño: "que estén bailando con un emote diferente cada uno en su
	podio"). Los bailes de Roblox, en R15 y en R6.
]]
local DANCES = {
	{ R15 = "rbxassetid://507771019", R6 = "rbxassetid://182435998" },
	{ R15 = "rbxassetid://507776043", R6 = "rbxassetid://182491037" },
	{ R15 = "rbxassetid://507777268", R6 = "rbxassetid://182491065" },
}

local function standing(userId, feet, facing, dance)
	local ok, model = pcall(function()
		return Players:CreateHumanoidModelFromUserId(userId)
	end)
	if not ok or not model then
		return nil
	end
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
			local d = dance and DANCES[(dance - 1) % #DANCES + 1]
			if d then
				pose.AnimationId = humanoid.RigType == Enum.HumanoidRigType.R6 and d.R6 or d.R15
			end
			local track = animator:LoadAnimation(pose)
			track.Looped = true
			track:Play()
		end)
	end
	for _, part in ipairs(model:GetDescendants()) do
		if part:IsA("BasePart") then
			part.Anchored = (part == root)
			part.CanCollide = false
			part.Massless = part ~= root
		end
	end
	--[[
		Los pies en el suelo, mirando hacia `facing`. La altura NO se saca
		de la caja que ocupa el modelo (con las piernas colgando del rig
		sale mal y la estatua queda flotando), sino del propio avatar: el
		pivote esta en la cadera, a HipHeight + media pierna del suelo (en
		R6, HipHeight es 0 y las piernas miden 2).
	]]
	local rootHeight = root and (root.Size.Y / 2) or 1
	local hip = (humanoid and humanoid.HipHeight or 2) + rootHeight
	if humanoid and humanoid.RigType == Enum.HumanoidRigType.R6 then
		hip = rootHeight + 2
	end
	model:PivotTo(CFrame.lookAt(feet + Vector3.new(0, hip, 0), feet + Vector3.new(0, hip, 0) + facing))
	return model, humanoid
end

local function statue(userId, place, points, podium, facing)
	local spot = podium.CFrame.Position + Vector3.new(0, podium.Size.Y / 2, 0)
	local model = standing(userId, spot, facing, place)
	if not model then
		return nil
	end
	model.Name = "Statue" .. place
	return model
end

--[[
	La PLACA del atril de cada podio (04/11/2026: antes un cartel flotando
	sobre la cabeza de la estatua, que estorbaba). Puesto, nombre y puntos,
	o "Este sitio te espera" si aún no hay nadie.
]]
local function plaque(room, place, userId, points)
	local part = room:FindFirstChild("PodiumPlaque" .. place, true)
	if not part then
		return
	end
	local old = part:FindFirstChild("FameName")
	if old then
		old:Destroy()
	end
	local name = nil
	if userId then
		local okName, n = pcall(function()
			return Players:GetNameFromUserIdAsync(userId)
		end)
		name = okName and n or "?"
	end
	local gui = Instance.new("SurfaceGui")
	gui.Name = "FameName"
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 60
	gui.MaxDistance = 90
	gui.LightInfluence = 0.3
	local function label(text, y, h, color, font)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Size = UDim2.new(0.9, 0, h, 0)
		l.Position = UDim2.new(0.05, 0, y, 0)
		l.Font = font
		l.TextScaled = true
		l.TextColor3 = color
		l.Text = text
		l.Parent = gui
	end
	label(MEDALS[place] .. " PUESTO", 0.06, 0.22, Color3.fromRGB(217, 164, 65), Enum.Font.GothamBold)
	if name then
		label(name, 0.32, 0.36, Color3.fromRGB(242, 234, 216), Enum.Font.GothamBlack)
		label(string.format("%d puntos", points or 0), 0.7, 0.22, Color3.fromRGB(200, 188, 168), Enum.Font.GothamBold)
	else
		label("Este sitio te espera", 0.4, 0.3, Color3.fromRGB(200, 188, 168), Enum.Font.GothamBold)
	end
	gui.Parent = part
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
	for place = 1, 3 do
		local entry = page[place]
		local podium = room:FindFirstChild("Podium" .. place, true)
		local userId = entry and tonumber(entry.key)
		if podium and userId then
			local model = statue(userId, place, entry.value, podium, facing)
			if model then
				model.Parent = folder
			end
		end
		pcall(plaque, room, place, userId, entry and entry.value)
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

--[[
	LA CABAÑA DE LOS DONADORES (12/11/2026). El modelo del dueño
	(ServerScriptService.LeaderboardCabana, piezas de Roblox con sus
	SurfaceGui) va en Lobby.donorFrame, sin su decorado de nieve (el disco y
	los pinos nevados: el campamento tiene los suyos). El tablero lee el top
	10 de MixingLine_DonorsTop_v1 (lo escribe ProgressService al donar):
	nombre y Robux en cada fila y los tres primeros, de estatua en el
	podio. El atril lleva el ProximityPrompt "Donar" (el menú, en el
	cliente: DonorKiosk).
]]
local donorsTop = DataStoreService:GetOrderedDataStore("MixingLine_DonorsTop_v1")
local DONOR_REFRESH = 120
local donorNames = {}

local function thousands(n)
	local s = tostring(math.floor(n or 0))
	local out = s:reverse():gsub("(%d%d%d)", "%1."):reverse()
	return (out:gsub("^%.", ""))
end

local function donorName(userId)
	if not donorNames[userId] then
		local ok, n = pcall(function()
			return Players:GetNameFromUserIdAsync(userId)
		end)
		if not ok then
			return "?"
		end
		donorNames[userId] = n
	end
	return donorNames[userId]
end

local function buildDonorCabin()
	local lobby = workspace:FindFirstChild("Lobby")
	local source = script.Parent:FindFirstChild("LeaderboardCabana")
	if not lobby or not source then
		return nil
	end
	local cabin = source:Clone()
	cabin.Name = "DonorCabin"
	local decor = cabin:FindFirstChild("Decor")
	if decor then
		decor:Destroy()
	end
	-- ni nieve en el tejado (el campamento no tiene; se ve la madera)
	for _, d in ipairs(cabin:GetDescendants()) do
		if d:IsA("BasePart") and d.Name:match("^Roof_Snow") then
			d:Destroy()
		end
	end
	-- el modelo viene con su suelo en y = 0 y el tablero mirando a -Z
	local frame = Lobby.donorFrame()
	cabin:PivotTo(frame * cabin:GetPivot())
	for _, d in ipairs(cabin:GetDescendants()) do
		--[[
			Los paneles del diseño vienen volteados: su cara Front da a la
			pared y, por la otra, el texto sale boca abajo (visto en Studio el
			12/11/2026). Cada pieza con SurfaceGui se endereza: Front a la
			plaza y arriba arriba (ocupa la misma caja: solo cambia el signo de
			sus ejes).
		]]
		if d:IsA("SurfaceGui") and d.Parent:IsA("BasePart") then
			local part = d.Parent
			if math.abs(part.CFrame.LookVector:Dot(frame.LookVector)) > 0.9 then
				local p = part.Position
				part.CFrame = CFrame.lookAt(p, p + frame.LookVector)
				d.Face = Enum.NormalId.Front
			end
		end
		if d:IsA("BasePart") then
			d.Anchored = true
			if d.Name:match("^Spot_") then
				d.Transparency = 1
				d.CanCollide = false
				d.CanQuery = false
			end
		end
	end
	local kiosk = cabin:FindFirstChild("Donate_Kiosk", true)
	local kioskPart = kiosk and (kiosk:IsA("BasePart") and kiosk or kiosk:FindFirstChildWhichIsA("BasePart", true))
	if kioskPart then
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "DonatePrompt"
		prompt.ActionText = "Donar"
		prompt.ObjectText = "Apoya Mixing Line"
		prompt.HoldDuration = 0
		prompt.MaxActivationDistance = 12
		prompt.RequiresLineOfSight = false
		prompt.Parent = kioskPart
	end
	--[[
		EL MÁSTIL (12/11/2026): para que la cabaña se vea desde la plaza
		por encima del Escenario, un mástil de nogal de 34 studs en su
		esquina de delante con un estandarte dorado "TOP DONADORES" por las
		dos caras, una corona de latón arriba y un farol.
	]]
	do
		local mast = Instance.new("Model")
		mast.Name = "DonorMast"
		local function piece(name, size, cf, color, material, shape)
			local p = Instance.new("Part")
			p.Name = name
			p.Anchored = true
			p.Size = size
			p.CFrame = cf
			p.Color = color
			p.Material = material or Enum.Material.Wood
			p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
			if shape then
				p.Shape = shape
			end
			p.Parent = mast
			return p
		end
		local foot = frame * CFrame.new(-23.5, 0, -15)
		local walnut, brass, cream = Color3.fromRGB(74, 46, 28), Color3.fromRGB(217, 164, 65), Color3.fromRGB(242, 234, 216)
		piece("MastBase", Vector3.new(3, 1.2, 3), foot * CFrame.new(0, 0.6, 0), Color3.fromRGB(118, 112, 104), Enum.Material.Cobblestone)
		piece("MastPole", Vector3.new(34, 0.9, 0.9), foot * CFrame.new(0, 17.6, 0) * CFrame.Angles(0, 0, math.rad(90)), walnut, Enum.Material.Wood, Enum.PartType.Cylinder)
		piece("MastCap", Vector3.new(1.6, 1.6, 1.6), foot * CFrame.new(0, 35, 0), brass, Enum.Material.Metal, Enum.PartType.Ball)
		local lamp = piece("MastLamp", Vector3.new(1, 1.4, 1), foot * CFrame.new(0, 33.4, 0), Color3.fromRGB(255, 196, 120), Enum.Material.Neon)
		local glow = Instance.new("PointLight")
		glow.Color, glow.Range, glow.Brightness = Color3.fromRGB(255, 179, 102), 18, 1.5
		glow.Parent = lamp
		-- el estandarte cuelga de una vara, mirando a la plaza
		piece("BannerRod", Vector3.new(9, 0.35, 0.35), foot * CFrame.new(4.5, 31.6, 0), brass, Enum.Material.Metal)
		local banner = piece("Banner", Vector3.new(8, 12, 0.2), foot * CFrame.new(4.5, 25.4, 0), Color3.fromRGB(150, 50, 70), Enum.Material.Fabric)
		banner.CanCollide = false
		piece("BannerTrim", Vector3.new(8.2, 0.5, 0.3), foot * CFrame.new(4.5, 19.3, 0), brass, Enum.Material.Metal).CanCollide = false
		for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
			local gui = Instance.new("SurfaceGui")
			gui.Face = face
			gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			gui.PixelsPerStud = 40
			gui.LightInfluence = 0.2
			local l = Instance.new("TextLabel")
			l.BackgroundTransparency = 1
			l.Size = UDim2.fromScale(0.86, 0.8)
			l.Position = UDim2.fromScale(0.07, 0.1)
			l.Font = Enum.Font.FredokaOne
			l.TextScaled = true
			l.TextWrapped = true
			l.TextColor3 = cream
			l.Text = "TOP\nDONA-\nDORES"
			l.Parent = gui
			gui.Parent = banner
		end
		mast.Parent = cabin
	end
	cabin.Parent = lobby
	-- el pasto del terreno atravesaba la tarima: debajo, tierra
	if Lobby.parkIsTerrain then
		pcall(function()
			local a = (frame * CFrame.new(-22, -6, -21)).Position
			local b = (frame * CFrame.new(22, 0.5, 20)).Position
			local region = Region3.new(a:Min(b), a:Max(b)):ExpandToGrid(4)
			workspace.Terrain:ReplaceMaterial(region, 4, Enum.Material.Grass, Enum.Material.Ground)
			workspace.Terrain:ReplaceMaterial(region, 4, Enum.Material.LeafyGrass, Enum.Material.Ground)
		end)
	end
	return cabin
end

local function refreshDonors(cabin)
	local ok, page = pcall(function()
		return donorsTop:GetSortedAsync(false, 10, 1):GetCurrentPage()
	end)
	if not ok then
		page = {}
	end
	for i = 1, 10 do
		local entry = page[i]
		local row = cabin:FindFirstChild(string.format("Row_%02d", i), true)
		local gui = row and row:FindFirstChildOfClass("SurfaceGui")
		if gui then
			local name, amount = gui:FindFirstChild("Nombre"), gui:FindFirstChild("Monto")
			if name then
				name.Text = entry and donorName(tonumber(entry.key)) or (i == 1 and "¡Sé el primero!" or "")
			end
			if amount then
				amount.Text = entry and ("R$ " .. thousands(entry.value)) or ""
			end
		end
	end
	local footer = cabin:FindFirstChild("Board_Footer", true)
	local fgui = footer and footer:FindFirstChildOfClass("SurfaceGui")
	local ftext = fgui and fgui:FindFirstChildWhichIsA("TextLabel")
	if ftext then
		ftext.Text = "¡Gracias por apoyar Mixing Line!"
	end
	-- los tres primeros, de estatua en su escalón, mirando a la plaza
	local facing = Lobby.donorFrame().LookVector
	local folder = Instance.new("Folder")
	folder.Name = "DonorStatues"
	for place = 1, 3 do
		local entry = page[place]
		local spot = cabin:FindFirstChild("Spot_" .. place, true)
		local userId = entry and tonumber(entry.key)
		if spot and userId then
			local model = standing(userId, spot.Position + Vector3.new(0, spot.Size.Y / 2, 0), facing, place)
			if model then
				model.Name = "Donor" .. place
				model.Parent = folder
			end
		end
	end
	local old = cabin:FindFirstChild("DonorStatues")
	if old then
		old:Destroy()
	end
	folder.Parent = cabin
end

task.spawn(function()
	workspace:WaitForChild("Lobby", 120)
	local ok, cabin = pcall(buildDonorCabin)
	if not ok or not cabin then
		warn("[Donadores] no se pudo poner la cabaña: " .. tostring(cabin))
		return
	end
	local dirty = true
	ReplicatedStorage:GetAttributeChangedSignal("DonorsVersion"):Connect(function()
		dirty = true
	end)
	local last = -math.huge
	while true do
		if dirty or os.clock() - last >= DONOR_REFRESH then
			dirty = false
			last = os.clock()
			pcall(refreshDonors, cabin)
		end
		task.wait(5)
	end
end)

--[[
	EL TENDERO. Detras del mostrador de la tienda atiende el avatar del
	dueño (Config.shopkeeper), con su nombre encima, y de vez en cuando
	saluda con la mano. Si su avatar no se puede cargar, atiende un noob de
	bloques, que tambien saluda (moviendo el brazo a mano).
]]
local WAVE = { R15 = "rbxassetid://507770239", R6 = "rbxassetid://128777973" }

local function nameTag(head, text, sub)
	local tag = Instance.new("BillboardGui")
	tag.Size = UDim2.fromOffset(160, 40)
	tag.StudsOffset = Vector3.new(0, 2.6, 0)
	tag.MaxDistance = 80
	tag.Parent = head
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 0.6)
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.4
	label.Text = text
	label.Parent = tag
	local small = label:Clone()
	small.Position = UDim2.fromScale(0, 0.6)
	small.Size = UDim2.fromScale(1, 0.4)
	small.TextColor3 = Color3.fromRGB(255, 214, 226)
	small.Text = sub
	small.Parent = tag
end

local function shopkeeper()
	local lobby = workspace:WaitForChild("Lobby", 120)
	local spot = lobby and lobby:FindFirstChild("ShopKeeperSpot", true)
	if not spot then
		return
	end
	local feet = spot.CFrame.Position
	local facing = spot.CFrame.LookVector
	local userId = Config.shopkeeper
	local model, humanoid = nil, nil
	if typeof(userId) == "number" and userId > 0 then
		model, humanoid = standing(userId, feet, facing)
	end
	local name = "Tendero"
	if model then
		local okName, got = pcall(function()
			return Players:GetNameFromUserIdAsync(userId)
		end)
		name = okName and got or name
	else
		-- El noob: sus pies en el suelo y mirando a la plaza (mira a -Z).
		model = Scenery.noob(nil)
		model:PivotTo(CFrame.lookAt(feet, feet + facing))
	end
	model.Name = "Shopkeeper"
	local head = model:FindFirstChild("Head")
	if head then
		nameTag(head, name, "🛍  Tienda de líneas")
	end
	model.Parent = spot.Parent

	-- Saludar cada pocos segundos.
	local wave = nil
	if humanoid then
		pcall(function()
			local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoid)
			local anim = Instance.new("Animation")
			anim.AnimationId = humanoid.RigType == Enum.HumanoidRigType.R6 and WAVE.R6 or WAVE.R15
			wave = animator:LoadAnimation(anim)
			wave.Priority = Enum.AnimationPriority.Action
		end)
	end
	local arm = not humanoid and model:FindFirstChild("RightArm")
	local armRest = arm and arm.CFrame
	while model.Parent do
		task.wait(6)
		if wave then
			wave:Play()
		elseif arm and armRest then
			-- El noob levanta el brazo y lo mueve de lado a lado.
			local shoulder = armRest * CFrame.new(0, 1, 0)
			for k = 0, 24 do
				local a = math.rad(150) + math.sin(k * 0.6) * 0.35
				arm.CFrame = shoulder * CFrame.Angles(0, 0, a) * CFrame.new(0, -1, 0)
				task.wait(1 / 20)
			end
			arm.CFrame = armRest
		end
	end
end
task.spawn(function()
	workspace:WaitForChild("Lobby", 120)
	pcall(shopkeeper)
end)

--[[
	TU AVATAR (Skins: el diseño de linea "avatar", que la reemplaza). Al
	entrar, el servidor arma una copia del avatar de cada jugador y la deja
	en DancingLine.Runners con su UserId de nombre; el cliente la clona y la
	hace correr en lugar de la linea (LineLook). Asi el cliente no tiene que
	pedir nada a la API de avatares, que solo el servidor puede usar.
]]
--[[
	EL PROFE DE LA ACADEMIA (EditorTutor): el avatar de Config.teacher (el
	dueño). Solo el servidor puede armar avatares, asi que lo arma una vez y
	lo deja en DancingLine.TutorAvatar, con su UserId y su nombre en
	atributos; cada cliente lo clona y lo anima. (Lo dejo en
	ReplicatedStorage y no en el mapa: con StreamingEnabled el mapa lejano
	no llega al cliente al arrancar.)
]]
task.spawn(function()
	local userId = Config.teacher or Config.shopkeeper
	if typeof(userId) ~= "number" or userId <= 0 then
		return
	end
	local ok, model = pcall(function()
		return Players:CreateHumanoidModelFromUserId(userId)
	end)
	if not ok or not model then
		return
	end
	local okName, name = pcall(function()
		return Players:GetNameFromUserIdAsync(userId)
	end)
	model.Name = "TutorAvatar"
	model:SetAttribute("UserId", userId)
	model:SetAttribute("DisplayName", okName and name or "Profe")
	model.Parent = Modules
end)

local runners = Modules:FindFirstChild("Runners") or Instance.new("Folder")
runners.Name = "Runners"
runners.Parent = Modules
local function buildRunner(player)
	local ok, model = pcall(function()
		return Players:CreateHumanoidModelFromUserId(player.UserId)
	end)
	if ok and model and player.Parent then
		model.Name = tostring(player.UserId)
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") then
				d.Anchored = true
				d.CanCollide = false
			end
		end
		model.Parent = runners
	end
end
Players.PlayerAdded:Connect(function(player)
	task.spawn(buildRunner, player)
end)
for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(buildRunner, player)
end
Players.PlayerRemoving:Connect(function(player)
	local model = runners:FindFirstChild(tostring(player.UserId))
	if model then
		model:Destroy()
	end
end)

--[[
	LOS AMIGOS DE LA PLAZA (LobbyNPCs). Cada jugador ve pasear por el parque
	a unos cuantos de SUS amigos de Roblox (hasta 12 preparados, que se
	turnan saliendo y entrando por la puerta de la roca), y nadie mas los ve: el servidor
	arma sus avatares (solo el servidor puede) y los deja en una carpeta
	dentro del PlayerGui de ese jugador, que Roblox solo le manda a el. El
	cliente los clona y los pone a andar. Se eligen al azar entre sus
	amigos (otros la proxima vez que entre). Sin amigos, o sin acceso a la
	API (Studio), la carpeta llega vacia y el cliente pone noobs.
]]
-- Cuantos amigos se preparan (pasean menos a la vez y van turnandose por
-- la puerta de la roca: ver LobbyNPCs).
local FRIEND_NPCS = 20
-- Si hay menos amigos que esto, se completa con VISITANTES (06/10/2026:
-- con pocos amigos el parque "se sentia vacio"): avatares de bloques con
-- colores al azar y un nombre, sin cuenta de nadie detras.
local MIN_WALKERS = 12
local VISITOR_NAMES = { "Ana", "Leo", "Sofi", "Mateo", "Vale", "Nico", "Lu", "Tomi", "Emma", "Gael", "Mia", "Bruno", "Zoe", "Iker" }
local VISITOR_COLORS = {
	Color3.fromRGB(255, 204, 170), Color3.fromRGB(234, 184, 146), Color3.fromRGB(198, 140, 100), Color3.fromRGB(140, 96, 70),
}
local VISITOR_CLOTH = {
	Color3.fromRGB(255, 150, 190), Color3.fromRGB(120, 200, 255), Color3.fromRGB(150, 230, 170), Color3.fromRGB(255, 214, 90),
	Color3.fromRGB(190, 160, 255), Color3.fromRGB(255, 170, 110), Color3.fromRGB(90, 110, 200), Color3.fromRGB(240, 240, 250),
}
local function visitor(rng)
	local desc = Instance.new("HumanoidDescription")
	local skin = VISITOR_COLORS[rng:NextInteger(1, #VISITOR_COLORS)]
	local top = VISITOR_CLOTH[rng:NextInteger(1, #VISITOR_CLOTH)]
	local legs = VISITOR_CLOTH[rng:NextInteger(1, #VISITOR_CLOTH)]
	desc.HeadColor = skin
	desc.LeftArmColor = skin
	desc.RightArmColor = skin
	desc.TorsoColor = top
	desc.LeftLegColor = legs
	desc.RightLegColor = legs
	local ok, model = pcall(function()
		return Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
	end)
	return ok and model or nil
end
local function buildFriends(player)
	local folder = Instance.new("Folder")
	folder.Name = "FriendAvatars"
	local friends = {}
	local ok, pages = pcall(function()
		return Players:GetFriendsAsync(player.UserId)
	end)
	if ok and pages then
		for _ = 1, 4 do
			for _, item in ipairs(pages:GetCurrentPage()) do
				table.insert(friends, { id = item.Id, name = item.DisplayName or item.Username })
			end
			if pages.IsFinished or #friends >= 60 then
				break
			end
			if not pcall(function()
				pages:AdvanceToNextPageAsync()
			end) then
				break
			end
		end
	end
	-- La carpeta llega ya al jugador y los avatares le van llegando uno a
	-- uno: el primero puede salir sin esperar a los doce.
	local gui = player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 30)
	if not gui or not player.Parent then
		return
	end
	folder.Parent = gui
	local rng = Random.new()
	for k = #friends, 2, -1 do
		local m = rng:NextInteger(1, k)
		friends[k], friends[m] = friends[m], friends[k]
	end
	local made = 0
	for _, friend in ipairs(friends) do
		if made >= FRIEND_NPCS or not player.Parent then
			break
		end
		local okModel, model = pcall(function()
			return Players:CreateHumanoidModelFromUserId(friend.id)
		end)
		if okModel and model then
			made += 1
			-- Sin nombre de modelo que Roblox pueda pintar ("Friend3" salia
			-- como texto en pantalla): el nombre de verdad va en un atributo.
			model.Name = "Amigo" .. made
			model:SetAttribute("FriendName", friend.name)
			model:SetAttribute("UserId", friend.id)
			local templateHumanoid = model:FindFirstChildOfClass("Humanoid")
			if templateHumanoid then
				templateHumanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			end
			for _, d in ipairs(model:GetDescendants()) do
				if d:IsA("BasePart") then
					d.Anchored = true
					d.CanCollide = false
				elseif d:IsA("Script") or d:IsA("LocalScript") then
					d:Destroy()
				end
			end
			model.Parent = folder
		end
	end
	-- Pocos amigos: visitantes hasta MIN_WALKERS.
	local vrng = Random.new()
	local tries = 0
	while made < MIN_WALKERS and player.Parent and tries < MIN_WALKERS * 2 do
		tries += 1
		local model = visitor(vrng)
		if model then
			made += 1
			model.Name = "Amigo" .. made
			model:SetAttribute("FriendName", VISITOR_NAMES[vrng:NextInteger(1, #VISITOR_NAMES)])
			model:SetAttribute("Visitor", true)
			local h = model:FindFirstChildOfClass("Humanoid")
			if h then
				h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			end
			for _, d in ipairs(model:GetDescendants()) do
				if d:IsA("BasePart") then
					d.Anchored = true
					d.CanCollide = false
				elseif d:IsA("Script") or d:IsA("LocalScript") then
					d:Destroy()
				end
			end
			model.Parent = folder
		end
	end
	folder:SetAttribute("Ready", true)
end
-- (15/11/2026) quitados por el dueño: Config.friendNPCs
if Config.friendNPCs then
	Players.PlayerAdded:Connect(function(player)
		task.spawn(buildFriends, player)
	end)
	for _, player in ipairs(Players:GetPlayers()) do
		task.spawn(buildFriends, player)
	end
end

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

--[[
	EL EDITOR, CON TU PERSONAJE (10/10/2026). Al abrir el editor ya no se
	quita el avatar: se pone junto al origen, que es donde se construyen
	los niveles, y el cliente (Editor/Walk) lo lleva hasta tu nivel. Ahi
	abajo hay un suelo invisible y persistente (llega a todos con
	StreamingEnabled), del tamano de 3x3 placas de 2048: andes por donde
	andes construyendo, no te caes al vacio. No se ve, no lo toca el raton
	(CanQuery = false) y la linea no lo usa (Run no es fisica).
]]
local EDITOR_SPAWN = CFrame.new(0, 2, 0)
-- A ras del lienzo del taller (sus baldosas acaban en -1.9, ver Workshop).
local EDITOR_FLOOR_TOP = -1.9

local function buildEditorFloor()
	local model = Instance.new("Model")
	model.Name = "EditorFloor"
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	for gx = -1, 1 do
		for gz = -1, 1 do
			local part = Instance.new("Part")
			part.Name = "Floor"
			part.Anchored = true
			part.CanCollide = true
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = false
			part.Transparency = 1
			part.Size = Vector3.new(2048, 4, 2048)
			part.CFrame = CFrame.new(gx * 2048, EDITOR_FLOOR_TOP - 2, gz * 2048)
			part.Parent = model
		end
	end
	model.Parent = workspace
end
buildEditorFloor()

--[[
	(18/11/2026) CADA EDITOR ES PRIVADO: todos los que editan aparecen junto
	al origen, así que el servidor los pone en un grupo de colisión que no
	choca consigo mismo (no se empujan ni se suben unos encima de otros).
	Que no se VEAN lo hace cada cliente (Editor/Walk, hideOthers).
]]
local PhysicsService = game:GetService("PhysicsService")
local EDITOR_GROUP = "EditorPrivado"
pcall(function()
	PhysicsService:RegisterCollisionGroup(EDITOR_GROUP)
end)
pcall(function()
	PhysicsService:CollisionGroupSetCollidable(EDITOR_GROUP, EDITOR_GROUP, false)
end)

local function privateCharacter(character)
	local function put(d)
		if d:IsA("BasePart") then
			d.CollisionGroup = EDITOR_GROUP
		end
	end
	for _, d in ipairs(character:GetDescendants()) do
		put(d)
	end
	character.DescendantAdded:Connect(put)
end

local function spawnEditor(player)
	player:LoadCharacter()
	local character = player.Character
	if character and character:WaitForChild("HumanoidRootPart", 5) then
		privateCharacter(character)
		character:PivotTo(EDITOR_SPAWN)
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
-- (29/11/2026) bajo el parque está la Caverna: ahí solo se rescata a quien
-- cae por debajo de su suelo
local Caverna = require(Modules:WaitForChild("Caverna"))
-- (30/11/2026) 40 por debajo del suelo de la cueva: el Foso de la Fase 7 está
-- bajo ella (su suelo, a 27 por debajo) y el disco de seguridad, a -152
local RESCUE_CAVERNA_Y = Caverna.SUELO - 40

local function rescue(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local pos = root.CFrame.Position
	local flat = Vector2.new(pos.X - Lobby.ORIGIN.X, pos.Z - Lobby.ORIGIN.Z).Magnitude
	local umbral = flat < Caverna.RADIO + 12 and RESCUE_CAVERNA_Y or RESCUE_Y
	if pos.Y > umbral then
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
			elseif player.Parent and presence[player] == "editing" and not player.Character then
				spawnEditor(player)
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
				elseif player.Parent and presence[player] == "editing" then
					spawnEditor(player)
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
	if where ~= "lobby" and where ~= "playing" and where ~= "editing" then
		return
	end
	if worldId ~= nil and typeof(worldId) ~= "string" then
		worldId = nil
	end

	local before = presence[player]
	presence[player] = where
	-- En el editor, Shift es correr y sumar a la seleccion: el bloqueo de
	-- raton con Shift de Roblox se apaga mientras editas.
	player.DevEnableMouseLock = where ~= "editing"

	if where == "lobby" then
		if not player.Character or before ~= "lobby" then
			removeCharacter(player)
			spawnAt(player, worldId)
		end
	elseif where == "editing" then
		-- Al editor con tu personaje (ver EDITOR_SPAWN arriba).
		removeCharacter(player)
		spawnEditor(player)
	else
		removeCharacter(player)
	end
end)
