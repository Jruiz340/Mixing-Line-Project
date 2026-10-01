--[[
	Export
	La pestana "Editor": el puente entre Studio y el editor del juego.

	  Exportar: el nivel elegido (sus giros y datos) mas el escenario abierto
	            se convierten en un nivel del editor (LevelData) y se guardan
	            en el DataStore, bajo tu cuenta, con un id fijo por nivel
	            (volver a exportar lo sobrescribe). Despues, dentro del
	            juego, en la pestana Editor lo juegas y lo marcas oficial.
	  Importar: un nivel del editor se reconstruye como Model en
	            workspace.DancingLineEdit para retocarlo con las herramientas
	            de Studio, y se vuelve a exportar.

	Necesita "Enable Studio Access to API Services" (Game Settings →
	Security): sin eso el DataStore no responde desde Studio.
]]

local DataStoreService = game:GetService("DataStoreService")
local StudioService = game:GetService("StudioService")
local ChangeHistoryService = game:GetService("ChangeHistoryService")
local Selection = game:GetService("Selection")

local State = require(script.Parent.State)
local Widgets = require(script.Parent.Widgets)
local Route = require(script.Parent.Route)

local Export = {}

local function stores()
	return DataStoreService:GetDataStore("DancingLine_EditorLevels_v1"),
		DataStoreService:GetDataStore("DancingLine_EditorIndex_v1")
end

local function userId()
	local ok, id = pcall(function()
		return StudioService:GetUserId()
	end)
	return (ok and id) or 0
end

local function idFor(levelId)
	local slug = tostring(levelId):lower():gsub("[^%w]", "")
	return string.format("e%d_%s", userId(), slug)
end

function Export.exportLevel(status)
	local level, times, _, mods = State.level()
	if not level then
		status("Elige un nivel en la pestana Ruta.", "warn")
		return
	end
	local LevelData = require(game:GetService("ReplicatedStorage").DancingLine.LevelData)
	local model = Route.scene()

	local data = LevelData.new({
		name = level.name or State.levelId,
		theme = level.theme,
		audioId = level.audioId,
		bpm = level.bpm,
		firstBeatOffset = level.firstBeatOffset,
		studsPerBeat = level.studsPerBeat,
		fieldWidth = level.fieldWidth,
		turns = times,
	}, { userId = userId(), name = "Studio" })
	data.objects = model and LevelData.objectsFromModel(model) or {}
	data.meta.updated = os.time()

	local clean, why = LevelData.sanitize(data)
	if not clean then
		status("El nivel no pasa la validacion: " .. tostring(why), "danger")
		return
	end

	local id = idFor(State.levelId)
	local levelStore, indexStore = stores()
	local ok, err = pcall(function()
		levelStore:SetAsync("L_" .. id, clean)
		indexStore:UpdateAsync("U_" .. userId(), function(index)
			index = typeof(index) == "table" and index or {}
			local found = false
			for _, entry in ipairs(index) do
				if entry.id == id then
					entry.name, entry.updated = clean.meta.name, clean.meta.updated
					found = true
				end
			end
			if not found then
				table.insert(index, { id = id, name = clean.meta.name, updated = clean.meta.updated })
			end
			return index
		end)
	end)
	if not ok then
		status("No se pudo guardar en el DataStore: " .. tostring(err) .. "\n¿Esta activado Enable Studio Access to API Services?", "danger")
		return
	end
	local _ = mods
	status(string.format("Exportado como %s: %d objetos, %d giros. En el juego → pestana Editor.", id, #clean.objects, #clean.turns), "ok")
end

function Export.importLevel(id, status)
	local LevelData = require(game:GetService("ReplicatedStorage").DancingLine.LevelData)
	local levelStore = stores()
	local ok, data = pcall(function()
		return levelStore:GetAsync("L_" .. id)
	end)
	if not ok or typeof(data) ~= "table" then
		status("No se pudo leer el nivel del DataStore.", "danger")
		return
	end
	local clean = LevelData.sanitize(data)
	if not clean then
		status("El nivel guardado no es valido.", "danger")
		return
	end
	local editing = workspace:FindFirstChild(Route.EDIT_FOLDER)
	if not editing then
		editing = Instance.new("Folder")
		editing.Name = Route.EDIT_FOLDER
		editing.Parent = workspace
	end
	local name = State.levelId or clean.meta.name
	local old = editing:FindFirstChild(name)
	if old then
		old:Destroy()
	end
	local model = LevelData.buildModel(clean, name)
	model.Parent = editing
	Selection:Set({ model })
	ChangeHistoryService:SetWaypoint("Dancing Line: importar nivel del editor")
	status(string.format("Importado como workspace.%s.%s (%d objetos). Sus giros: %d. Retocalo y vuelve a exportar.", Route.EDIT_FOLDER, name, #clean.objects, #clean.turns), "ok")
	print("[Dancing Line] giros del nivel importado:", table.concat(clean.turns, ", "))
end

function Export.tab(parent)
	local col = Widgets.column(parent, 8, 10)
	Widgets.title(col, "Editor del juego")
	Widgets.hint(col, "Manda el nivel elegido (giros y datos) junto con el escenario abierto al editor del juego, guardado como datos en el DataStore bajo tu cuenta. Dentro del juego, en la pestana Editor, lo juegas y lo marcas como oficial.")
	local status = Widgets.status(col)

	Widgets.button(col, "Exportar nivel + escenario al editor", function()
		Export.exportLevel(status)
	end, { primary = true })
	Widgets.hint(col, "Se guarda con un id fijo por nivel (e<usuario>_<nivel>): volver a exportar lo sobrescribe.")

	Widgets.separator(col)
	Widgets.title(col, "Importar del editor")
	Widgets.hint(col, "Tus niveles del editor. Importar reconstruye el escenario como Model en workspace." .. Route.EDIT_FOLDER .. " para retocarlo aqui.")
	local listHolder = Widgets.column(col, 4)

	local function refresh()
		for _, child in ipairs(listHolder:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		local _, indexStore = stores()
		local ok, index = pcall(function()
			return indexStore:GetAsync("U_" .. userId())
		end)
		if not ok then
			Widgets.label(listHolder, "No pude leer el DataStore. ¿API Services activado?", { color = Widgets.color.warn, wrap = true })
			return
		end
		index = typeof(index) == "table" and index or {}
		if #index == 0 then
			Widgets.label(listHolder, "Sin niveles del editor todavia.", { color = Widgets.color.inkDim })
		end
		table.sort(index, function(a, b)
			return (a.updated or 0) > (b.updated or 0)
		end)
		for _, entry in ipairs(index) do
			Widgets.button(listHolder, string.format("%s   ·   %s", entry.name or entry.id, entry.updated and os.date("%d/%m %H:%M", entry.updated) or ""), function()
				Export.importLevel(entry.id, status)
			end, { height = 28, size = 12 })
		end
	end
	Widgets.button(col, "Actualizar lista", refresh, { height = 26, size = 12 })
	-- El plugin tambien vive durante Play, donde no hay DataStore: solo se
	-- consulta en modo edicion.
	if game:GetService("RunService"):IsEdit() then
		task.defer(refresh)
	end
end

return Export
