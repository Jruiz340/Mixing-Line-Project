--[[
	LA GALERIA DEL TALLER (06/10/2026): en los tres pedestales de la cabaña
	del Taller (Lobby.showcaseSpots), las MAQUETAS de los tres ultimos
	niveles que el jugador ha hecho en el editor, girando despacio, con su
	nombre encima. Cada jugador ve los suyos (se piden con EditorList /
	EditorLoad, que solo dan lo de cada cuenta). Si no tiene, un holograma
	"Crea tu nivel en el Editor".

	La maqueta es el principio del nivel (lo cercano a su INICIO, como la
	del menu), sin los marcadores que no se ven al jugar, y escalada para
	caber en el pedestal.
]]

local RunService = game:GetService("RunService")

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))
local LevelData = require(Modules:WaitForChild("LevelData"))
local Stage = require(Modules:WaitForChild("Stage"))

local WorkshopShowcase = {}

WorkshopShowcase.RADIUS = 45 -- studs alrededor del INICIO que entran en la maqueta
WorkshopShowcase.MAX_PARTS = 300
WorkshopShowcase.SIZE = 4.6 -- lo ancho que queda la maqueta

local function label(parent, title, sub)
	local gui = Instance.new("BillboardGui")
	gui.Name = "ShowcaseLabel"
	gui.Size = UDim2.fromOffset(150, 40)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 4.4, 0)
	gui.MaxDistance = 40
	gui.LightInfluence = 0
	gui.Parent = parent
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.new(1, 0, 0.6, 0)
	t.Font = Enum.Font.GothamBlack
	t.TextScaled = true
	t.TextColor3 = Color3.new(1, 1, 1)
	t.TextStrokeTransparency = 0.4
	t.Text = title
	t.Parent = gui
	local s = Instance.new("TextLabel")
	s.BackgroundTransparency = 1
	s.Position = UDim2.new(0, 0, 0.6, 0)
	s.Size = UDim2.new(1, 0, 0.4, 0)
	s.Font = Enum.Font.GothamBold
	s.TextScaled = true
	s.TextColor3 = Color3.fromRGB(255, 214, 102)
	s.TextStrokeTransparency = 0.5
	s.Text = sub
	s.Parent = gui
	return gui
end

--[[
	Una maqueta de un nivel (sus datos). Devuelve un Model ya escalado,
	con el pivote abajo en el centro, o nil si no hay nada que enseñar.
]]
function WorkshopShowcase.miniature(data)
	local ok, full = pcall(LevelData.buildModel, data, "Showcase")
	if not ok or not full then
		return nil
	end
	-- Donde empieza: el INICIO, o el centro de todo si no tiene.
	local start = nil
	for _, d in ipairs(full:GetDescendants()) do
		if d:IsA("BasePart") and d:GetAttribute("Start") == true then
			start = d.CFrame.Position
		end
	end
	local mini = Instance.new("Model")
	mini.Name = "Miniature"
	local count = 0
	for _, d in ipairs(full:GetDescendants()) do
		if d:IsA("BasePart") and count < WorkshopShowcase.MAX_PARTS then
			local keep = not Stage.isMarker(d) or d:GetAttribute("Start") == true or d:GetAttribute("Finish") == true
			if keep and start and (d.CFrame.Position - start).Magnitude > WorkshopShowcase.RADIUS then
				keep = false
			end
			if keep then
				local copy = d:Clone()
				for _, child in ipairs(copy:GetChildren()) do
					child:Destroy()
				end
				copy.Anchored = true
				copy.CanCollide = false
				copy.CanQuery = false
				copy.CanTouch = false
				copy.CastShadow = false
				copy.Parent = mini
				count += 1
			end
		end
	end
	full:Destroy()
	if count == 0 then
		mini:Destroy()
		return nil
	end
	local cf, size = mini:GetBoundingBox()
	local biggest = math.max(size.X, size.Z, size.Y * 0.8)
	mini.WorldPivot = CFrame.new(cf.Position - Vector3.new(0, size.Y / 2, 0))
	pcall(function()
		mini:ScaleTo(WorkshopShowcase.SIZE / math.max(biggest, 0.1))
	end)
	return mini
end

-- Un holograma "+" para los pedestales sin nivel.
local function placeholder(parent)
	local m = Instance.new("Model")
	m.Name = "Miniature"
	for _, s in ipairs({ Vector3.new(3, 0.6, 0.6), Vector3.new(0.6, 3, 0.6) }) do
		local p = Instance.new("Part")
		p.Size = s
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CastShadow = false
		p.Material = Enum.Material.Neon
		p.Color = Color3.fromRGB(150, 220, 255)
		p.Transparency = 0.35
		p.CFrame = CFrame.new(0, 1.6, 0)
		p.Parent = m
	end
	m.WorldPivot = CFrame.new()
	m.Parent = parent
	return m
end

function WorkshopShowcase.start()
	local self = { slots = {}, lastRefresh = -math.huge }
	local folder = Instance.new("Folder")
	folder.Name = "WorkshopShowcase"
	folder.Parent = workspace
	local spots = Lobby.showcaseSpots()
	local remotes = Modules:WaitForChild("Remotes")

	local function clear()
		for _, slot in ipairs(self.slots) do
			slot.model:Destroy()
			if slot.anchor then
				slot.anchor:Destroy()
			end
		end
		self.slots = {}
	end

	local function put(i, model, title, sub)
		local spot = spots[i]
		model.Parent = folder
		local anchor = Instance.new("Part")
		anchor.Name = "ShowcaseAnchor"
		anchor.Anchored = true
		anchor.CanCollide = false
		anchor.CanQuery = false
		anchor.Transparency = 1
		anchor.Size = Vector3.new(0.2, 0.2, 0.2)
		anchor.CFrame = spot
		anchor.Parent = folder
		label(anchor, title, sub)
		table.insert(self.slots, { model = model, anchor = anchor, spot = spot, phase = i })
	end

	function self.refresh()
		if os.clock() - self.lastRefresh < 30 then
			return
		end
		self.lastRefresh = os.clock()
		task.spawn(function()
			local ok, list = pcall(function()
				return remotes:WaitForChild("EditorList"):InvokeServer()
			end)
			list = ok and typeof(list) == "table" and list or {}
			table.sort(list, function(a, b)
				return (a.updated or 0) > (b.updated or 0)
			end)
			local built = {}
			for i = 1, 3 do
				local entry = list[i]
				if entry then
					local okLoad, data = pcall(function()
						return remotes:WaitForChild("EditorLoad"):InvokeServer(entry.id)
					end)
					local mini = okLoad and typeof(data) == "table" and WorkshopShowcase.miniature(data) or nil
					built[i] = { model = mini, name = entry.name or "Nivel", official = entry.official }
				end
			end
			clear()
			for i = 1, 3 do
				local b = built[i]
				if b and b.model then
					put(i, b.model, b.name, b.official and "★ Oficial" or "Tu nivel")
				elseif b then
					put(i, placeholder(folder), b.name, "Tu nivel (vacío)")
				else
					put(i, placeholder(folder), "¡Crea un nivel!", "Pestaña Editor")
				end
			end
		end)
	end

	self.connection = RunService.Heartbeat:Connect(function()
		local t = os.clock()
		for _, slot in ipairs(self.slots) do
			if slot.model.Parent then
				local cf = CFrame.new(slot.spot.Position + Vector3.new(0, 0.15 + math.sin(t * 1.4 + slot.phase) * 0.12, 0)) * CFrame.Angles(0, t * 0.5 + slot.phase, 0)
				slot.model:PivotTo(cf)
			end
		end
	end)

	function self.setActive(on)
		folder.Parent = on and workspace or nil
	end

	self.refresh()
	return self
end

return WorkshopShowcase
