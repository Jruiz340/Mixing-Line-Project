--[[
	Route
	La pestana "Ruta": elegir el nivel, dibujar en el Workspace el camino
	que el juego va a construir (con el segundo de cada esquina, una marca
	por beat y los diamantes), abrir el escenario del nivel para editarlo a
	la vista y guardarlo de vuelta.

	Todo lo dibujado vive en workspace.DL_Route y se puede quitar con un
	boton; si se le da a Play con la ruta puesta, el servidor la quita solo
	(ver GameSetup).
]]

local ChangeHistoryService = game:GetService("ChangeHistoryService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Selection = game:GetService("Selection")

local State = require(script.Parent.State)
local Widgets = require(script.Parent.Widgets)

local Route = {}

Route.FOLDER = "DL_Route"
Route.EDIT_FOLDER = "DancingLineEdit"

local function routeFolder(create)
	local folder = workspace:FindFirstChild(Route.FOLDER)
	if not folder and create then
		folder = Instance.new("Folder")
		folder.Name = Route.FOLDER
		folder.Parent = workspace
	end
	return folder
end

function Route.clear()
	local folder = routeFolder(false)
	if folder then
		folder:Destroy()
	end
end

-- Etiqueta flotante en un punto: "#7 · 12.50 s".
local function tag(parent, position, text, color)
	local part = Instance.new("Part")
	part.Name = "Tag"
	part.Anchored = true
	part.CanCollide = false
	part.Transparency = 1
	part.Size = Vector3.new(1, 1, 1)
	part.Position = position
	part.Parent = parent

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.new(0, 120, 0, 36)
	billboard.StudsOffset = Vector3.new(0, 3, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = part

	local label = Instance.new("TextLabel")
	label.BackgroundColor3 = Color3.fromRGB(30, 46, 58)
	label.BackgroundTransparency = 0.15
	label.BorderSizePixel = 0
	label.Size = UDim2.new(1, 0, 1, 0)
	label.Font = Enum.Font.GothamBold
	label.TextSize = 13
	label.TextColor3 = color or Color3.fromRGB(255, 255, 255)
	label.Text = text
	label.Parent = billboard
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 6)
	c.Parent = label
	return part
end

--[[
	Dibuja la ruta del nivel elegido: el camino y (si se pide) el paisaje
	base que el juego genera, los diamantes, una etiqueta por esquina y una
	marca por beat sobre el camino. Es lo mismo que construye el cliente,
	con los mismos modulos.
]]
function Route.draw(withScenery, status)
	local level, times, speed, mods = State.level()
	if not level then
		status("Elige un nivel primero.", "warn")
		return
	end
	Route.clear()
	local folder = routeFolder(true)

	-- El Baseplate de la plantilla tiene la cara superior en y = 0, justo
	-- donde va el suelo del nivel: parpadea contra la ruta. El juego lo
	-- borra al dar Play; aqui tambien, para construir sobre lo real.
	local baseplate = workspace:FindFirstChild("Baseplate")
	if baseplate then
		baseplate:Destroy()
	end

	local model, corners = mods.PathBuilder.build(folder, level)
	model.Name = "Path"
	local world = mods.World.of(level, times, speed, State.levelId)
	local theme = mods.Theme.get(level)

	if withScenery then
		local scenery = mods.Scenery.build(folder, level, world, theme, times)
		scenery.Name = "BaseScenery"
	end

	local surface = mods.World.isField(level) and mods.PathBuilder.FIELD_ROUTE_HEIGHT or 0
	mods.PathBuilder.buildGuide(folder, corners, theme, surface)
	mods.PathBuilder.buildDiamonds(folder, world.diamonds, theme, surface)

	-- Etiquetas de esquina.
	local tags = Instance.new("Folder")
	tags.Name = "Tags"
	tags.Parent = folder
	tag(tags, Vector3.new(0, surface + 1, 0), "inicio · 0.00 s", Color3.fromRGB(120, 235, 160))
	for i, corner in ipairs(corners) do
		tag(tags, Vector3.new(corner.X, surface + 1, corner.Z), string.format("#%d · %.2f s", i, times[i]))
	end
	local finish = corners[#corners] + mods.World.directionFor(#corners + 1) * speed * mods.World.TAIL_SECONDS
	tag(tags, Vector3.new(finish.X, surface + 1, finish.Z), string.format("fin · %.2f s", times[#times] + mods.World.TAIL_SECONDS), Color3.fromRGB(255, 200, 96))

	-- Marcas de beat: una barra corta y clara por beat, cruzando el camino.
	local beat, offset = State.beat()
	if beat then
		local beats = Instance.new("Folder")
		beats.Name = "Beats"
		beats.Parent = folder
		local duration = times[#times] + mods.World.TAIL_SECONDS
		local n = 0
		for t = offset, duration, beat do
			n += 1
			local pos, dir = State.positionAt(t)
			local across = Vector3.new(-dir.Z, 0, dir.X)
			local strong = (n - 1) % 4 == 0
			local bar = Instance.new("Part")
			bar.Name = "Beat"
			bar.Anchored = true
			bar.CanCollide = false
			bar.CastShadow = false
			bar.Material = Enum.Material.Neon
			bar.Color = strong and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(110, 232, 255)
			bar.Transparency = strong and 0.2 or 0.55
			bar.Size = Vector3.new(strong and 0.35 or 0.2, 0.12, mods.Config.pathWidth + (strong and 2 or 0.6))
			bar.CFrame = CFrame.lookAt(Vector3.new(pos.X, surface + 0.3, pos.Z), Vector3.new(pos.X, surface + 0.3, pos.Z) + across) * CFrame.Angles(0, math.rad(90), 0)
			bar.Parent = beats
		end
	end

	ChangeHistoryService:SetWaypoint("Dancing Line: dibujar ruta")
	status(string.format("Ruta dibujada: %d giros, %.1f s, tema %s.", #times, times[#times] + mods.World.TAIL_SECONDS, level.theme or mods.Config.defaultTheme), "ok")
end

----------------------------------------------------------------------
-- Escenario: abrir para editar / guardar

local function scenesFolder()
	local folder = ReplicatedStorage:FindFirstChild("Scenes")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "Scenes"
		folder.Parent = ReplicatedStorage
	end
	return folder
end

local function editFolder(create)
	local folder = workspace:FindFirstChild(Route.EDIT_FOLDER)
	if not folder and create then
		folder = Instance.new("Folder")
		folder.Name = Route.EDIT_FOLDER
		folder.Parent = workspace
	end
	return folder
end

-- El escenario del nivel elegido, este donde este (editandose o guardado).
function Route.scene()
	if not State.levelId then
		return nil
	end
	local editing = editFolder(false)
	local model = editing and editing:FindFirstChild(State.levelId)
	if model then
		return model, "editing"
	end
	model = scenesFolder():FindFirstChild(State.levelId)
	if model then
		return model, "saved"
	end
	return nil
end

function Route.openScene(status)
	if not State.levelId then
		status("Elige un nivel primero.", "warn")
		return
	end
	local model, where = Route.scene()
	if where == "editing" then
		Selection:Set({ model })
		status("El escenario ya esta abierto en workspace." .. Route.EDIT_FOLDER, "ok")
		return
	end
	if not model then
		model = Instance.new("Model")
		model.Name = State.levelId
	end
	model.Parent = editFolder(true)
	Selection:Set({ model })
	ChangeHistoryService:SetWaypoint("Dancing Line: abrir escenario")
	status("Escenario abierto: construye dentro de workspace." .. Route.EDIT_FOLDER .. "." .. State.levelId .. ". Guardalo al terminar.", "ok")
end

function Route.saveScene(status)
	local model, where = Route.scene()
	if not model or where ~= "editing" then
		status("No hay ningun escenario abierto.", "warn")
		return
	end
	local folder = scenesFolder()
	local old = folder:FindFirstChild(model.Name)
	if old then
		old:Destroy()
	end
	model.Parent = folder
	local editing = editFolder(false)
	if editing and #editing:GetChildren() == 0 then
		editing:Destroy()
	end
	ChangeHistoryService:SetWaypoint("Dancing Line: guardar escenario")
	status("Escenario guardado en ReplicatedStorage.Scenes." .. model.Name .. ". Recuerda guardar el place (Ctrl+S).", "ok")
end

----------------------------------------------------------------------
-- Pestana

function Route.tab(parent)
	local col = Widgets.column(parent, 8, 10)
	Widgets.title(col, "Nivel")
	Widgets.hint(col, "Los niveles del juego (ReplicatedStorage.DancingLine.Levels). Los giros se marcan con el editor de tap dentro del juego; aqui se construye el escenario alrededor.")

	local levelsHolder = Widgets.column(col, 4)
	local status = Widgets.status(col)
	local info = Widgets.label(col, "", { wrap = true, size = 12, color = Widgets.color.inkDim })

	local setLevelChosen
	local function refreshInfo()
		local level, times, _, mods = State.level()
		if not level then
			info.Text = ""
			return
		end
		local count = #times
		info.Text = string.format("%s  ·  tema %s  ·  %d giros  ·  %.1f s  ·  %s bpm%s",
			level.name or State.levelId, level.theme or mods.Config.defaultTheme, count,
			(times[count] or 0) + mods.World.TAIL_SECONDS, tostring(level.bpm or "?"),
			mods.World.isField(level) and "  ·  campo abierto" or "")
		local _, where = Route.scene()
		info.Text ..= where == "editing" and "\nEscenario: ABIERTO para editar" or (where == "saved" and "\nEscenario: guardado" or "\nEscenario: todavia no tiene")
	end

	local function refreshLevels()
		for _, child in ipairs(levelsHolder:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		local ids = State.levelIds()
		if #ids == 0 then
			Widgets.label(levelsHolder, "No hay niveles. ¿Rojo conectado?", { color = Widgets.color.warn })
			return
		end
		local options = {}
		for _, id in ipairs(ids) do
			table.insert(options, { id, id })
		end
		setLevelChosen = Widgets.options(levelsHolder, options, function(id)
			State.set("levelId", id)
			refreshInfo()
		end, 2)
		if State.levelId then
			setLevelChosen(State.levelId)
		end
	end
	refreshLevels()
	Widgets.button(col, "Actualizar lista de niveles", refreshLevels, { height = 26, size = 12 })

	Widgets.separator(col)
	Widgets.title(col, "Ruta en el Workspace")
	Widgets.hint(col, "Dibuja el camino tal como lo construye el juego, con el segundo de cada esquina, una marca por beat (las blancas son el primer beat de cada compas) y los diamantes. Construye tu escenario encima.")
	local withScenery = true
	Widgets.toggle(col, "Incluir el paisaje base que genera el juego", true, function(v)
		withScenery = v
	end)
	Widgets.button(col, "Dibujar ruta", function()
		Route.draw(withScenery, status)
	end, { primary = true })
	Widgets.button(col, "Quitar ruta", function()
		Route.clear()
		status("Ruta quitada.", "ok")
	end, { height = 28, size = 12 })

	Widgets.separator(col)
	Widgets.title(col, "Escenario del nivel")
	Widgets.hint(col, "El escenario es un Model con el nombre del nivel. Abrirlo lo trae al Workspace para construir a la vista; guardarlo lo devuelve a ReplicatedStorage.Scenes, que es donde el juego lo busca. Si le das a Play con el escenario abierto, se guarda solo.")
	Widgets.button(col, "Abrir escenario para editar", function()
		Route.openScene(status)
		refreshInfo()
	end, { primary = true })
	Widgets.button(col, "Guardar escenario", function()
		Route.saveScene(status)
		refreshInfo()
	end)

	--[[
		Prefabs: lo que construyas en Studio (varias partes) se guarda como un
		Model en ReplicatedStorage.Prefabs y aparece en el catalogo del editor
		del juego, en "Mis prefabs". Studio es el taller de piezas.
	]]
	Widgets.separator(col)
	Widgets.title(col, "Prefabs para el editor del juego")
	Widgets.hint(col, "Selecciona las partes (o un Model) que formen una pieza, ponle nombre y guardala. Aparece en el editor del juego, en Mis prefabs. Guardar con el mismo nombre la reemplaza.")
	local nameBox = Widgets.textBox(col, "nombre del prefab")
	Widgets.button(col, "Guardar seleccion como prefab", function()
		local name = nameBox.Text
		if #name == 0 then
			status("Ponle un nombre al prefab.", "warn")
			return
		end
		local selected = Selection:Get()
		local parts = {}
		for _, obj in ipairs(selected) do
			if obj:IsA("BasePart") then
				table.insert(parts, obj)
			elseif obj:IsA("Model") or obj:IsA("Folder") then
				for _, d in ipairs(obj:GetDescendants()) do
					if d:IsA("BasePart") then
						table.insert(parts, d)
					end
				end
			end
		end
		if #parts == 0 then
			status("Selecciona alguna parte primero.", "warn")
			return
		end
		local folder = ReplicatedStorage:FindFirstChild("Prefabs")
		if not folder then
			folder = Instance.new("Folder")
			folder.Name = "Prefabs"
			folder.Parent = ReplicatedStorage
		end
		local old = folder:FindFirstChild(name)
		if old then
			old:Destroy()
		end
		local model = Instance.new("Model")
		model.Name = name
		for _, part in ipairs(parts) do
			local clone = part:Clone()
			clone.Anchored = true
			clone.Parent = model
		end
		model.Parent = folder
		ChangeHistoryService:SetWaypoint("Dancing Line: guardar prefab")
		status(string.format("Prefab \"%s\" guardado con %d partes. Guarda el place (Ctrl+S).", name, #parts), "ok")
	end, { primary = true })

	State.onChange(function(field)
		if field == "levelId" then
			refreshInfo()
		end
	end)
	refreshInfo()
end

return Route
