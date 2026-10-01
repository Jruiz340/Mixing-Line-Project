--[[
	Keys
	Las pestanas "Camara" y "Cielo": claves por tiempo dentro del escenario.

	Una clave es una parte pequena (un marcador que el juego no muestra)
	con atributos. La de camara dice desde donde se mira a partir de un
	segundo; la forma mas natural de ponerla es mover la camara de Studio
	a donde te guste y pulsar "Usar la vista actual de Studio". La de cielo
	dice de que color se vuelve el fondo y la luz a partir de un segundo.
]]

local ChangeHistoryService = game:GetService("ChangeHistoryService")
local Selection = game:GetService("Selection")

local State = require(script.Parent.State)
local Widgets = require(script.Parent.Widgets)
local Route = require(script.Parent.Route)
local Cursor = require(script.Parent.Cursor)

local Keys = {}

local LOOK_DIR = Vector3.new(1, 0, 1).Unit

-- Donde se guardan las claves: dentro del escenario abierto, en una
-- carpeta "Keys". Si el escenario no esta abierto, se abre.
local function keysFolder(status)
	local model, where = Route.scene()
	if not model or where ~= "editing" then
		Route.openScene(status)
		model = Route.scene()
	end
	if not model then
		return nil
	end
	local folder = model:FindFirstChild("Keys")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "Keys"
		folder.Parent = model
	end
	return folder
end

local function marker(folder, name, color, position)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Color = color
	part.Transparency = 0.3
	part.Size = Vector3.new(1.6, 1.6, 1.6)
	part.Position = position
	part.Parent = folder
	return part
end

local function listKeys(kind)
	local model = Route.scene()
	local list = {}
	if not model then
		return list
	end
	for _, part in ipairs(model:GetDescendants()) do
		if part:IsA("BasePart") and part:GetAttribute(kind) == true then
			table.insert(list, part)
		end
	end
	table.sort(list, function(a, b)
		return (tonumber(a:GetAttribute("At")) or 0) < (tonumber(b:GetAttribute("At")) or 0)
	end)
	return list
end

----------------------------------------------------------------------
-- Camara

function Keys.cameraTab(parent)
	local col = Widgets.column(parent, 8, 10)
	Widgets.title(col, "Claves de camara")
	Widgets.hint(col, "Cada clave dice desde donde se mira a partir de un segundo. Entre clave y clave la camara pasa suavemente (Blend). Sin claves, el juego usa su camara de siempre.")

	local _, _, _, mods = State.level()
	local status = Widgets.status(col)
	local listHolder = Widgets.column(col, 4)
	local current = nil

	local values = { At = 0, Offset = Vector3.new(-27, 20, -27), LookAhead = 17, Fov = 65, Blend = 1.5 }

	local atBox, ox, oy, oz, lookBox, fovBox, blendBox

	local function paintFields()
		atBox.Text = string.format("%.2f", values.At)
		ox.Text, oy.Text, oz.Text = string.format("%.1f", values.Offset.X), string.format("%.1f", values.Offset.Y), string.format("%.1f", values.Offset.Z)
		lookBox.Text = tostring(values.LookAhead)
		fovBox.Text = tostring(values.Fov)
		blendBox.Text = tostring(values.Blend)
	end

	local function readKey(part)
		current = part
		values.At = tonumber(part:GetAttribute("At")) or 0
		local off = part:GetAttribute("Offset")
		values.Offset = typeof(off) == "Vector3" and off or values.Offset
		values.LookAhead = tonumber(part:GetAttribute("LookAhead")) or values.LookAhead
		values.Fov = tonumber(part:GetAttribute("Fov")) or values.Fov
		values.Blend = tonumber(part:GetAttribute("Blend")) or values.Blend
		paintFields()
	end

	local refreshList
	local function writeKey()
		if not current or not current.Parent then
			status("Crea o elige una clave primero.", "warn")
			return
		end
		current:SetAttribute("At", values.At)
		current:SetAttribute("Offset", values.Offset)
		current:SetAttribute("LookAhead", values.LookAhead)
		current:SetAttribute("Fov", values.Fov)
		current:SetAttribute("Blend", values.Blend)
		local pos = State.positionAt(values.At)
		current.Position = Vector3.new(pos.X, 4, pos.Z)
		current.Name = string.format("CameraKey %.2fs", values.At)
		ChangeHistoryService:SetWaypoint("Dancing Line: clave de camara")
		status("Clave guardada.", "ok")
		refreshList()
	end

	function refreshList()
		for _, child in ipairs(listHolder:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		local keys = listKeys("CameraKey")
		if #keys == 0 then
			Widgets.label(listHolder, "Sin claves todavia.", { color = Widgets.color.inkDim, size = 12 })
		end
		for _, key in ipairs(keys) do
			local b = Widgets.button(listHolder, string.format("%.2f s   ·   fov %s   ·   blend %s", tonumber(key:GetAttribute("At")) or 0, tostring(key:GetAttribute("Fov") or "-"), tostring(key:GetAttribute("Blend") or "-")), function()
				readKey(key)
				Selection:Set({ key })
			end, { height = 26, size = 12 })
			Widgets.setChosen(b, key == current)
		end
	end

	Widgets.button(col, "+ Nueva clave en el tiempo del cursor", function()
		local folder = keysFolder(status)
		if not folder then
			status("Elige un nivel primero.", "warn")
			return
		end
		local t = State.time
		local pos = State.positionAt(t)
		local part = marker(folder, "CameraKey", Color3.fromRGB(110, 232, 255), Vector3.new(pos.X, 4, pos.Z))
		part:SetAttribute("CameraKey", true)
		-- Arranca con la camara del juego, para editar desde algo razonable.
		local level = State.level()
		local base = (mods and level and mods.World.isField(level)) and mods.Config.fieldCameraOffset or (mods and mods.Config.cameraOffset) or values.Offset
		values = { At = t, Offset = base, LookAhead = mods and mods.Config.cameraLookAhead or 17, Fov = mods and mods.Config.cameraFov or 65, Blend = 1.5 }
		current = part
		writeKey()
		Selection:Set({ part })
	end, { primary = true })

	Widgets.separator(col)
	Widgets.title(col, "La clave elegida")
	atBox = Widgets.number(col, "Segundo (At)", 0, function(n) values.At = n end)
	Widgets.button(col, "= tiempo del cursor", function()
		values.At = State.time
		paintFields()
	end, { height = 26, size = 12 })
	local offRow = Widgets.row(col, 4, 30)
	Widgets.label(offRow, "Offset x y z", { width = UDim2.new(0, 90, 1, 0) })
	ox = Widgets.textBox(offRow, "x", { width = UDim2.new(0, 50, 1, 0), text = "-27" })
	oy = Widgets.textBox(offRow, "y", { width = UDim2.new(0, 50, 1, 0), text = "20" })
	oz = Widgets.textBox(offRow, "z", { width = UDim2.new(0, 50, 1, 0), text = "-27" })
	local function readOffset()
		values.Offset = Vector3.new(tonumber(ox.Text) or values.Offset.X, tonumber(oy.Text) or values.Offset.Y, tonumber(oz.Text) or values.Offset.Z)
	end
	ox.FocusLost:Connect(readOffset)
	oy.FocusLost:Connect(readOffset)
	oz.FocusLost:Connect(readOffset)
	Widgets.hint(col, "Offset: donde esta la camara respecto a la cabeza de la linea (x y z, en studs). Negativo en x y z = detras de la linea.")
	lookBox = Widgets.number(col, "Mira adelante", 17, function(n) values.LookAhead = n end)
	fovBox = Widgets.number(col, "Campo (FOV)", 65, function(n) values.Fov = n end)
	blendBox = Widgets.number(col, "Blend (s)", 1.5, function(n) values.Blend = n end)

	Widgets.button(col, "Usar la vista actual de Studio", function()
		local cam = workspace.CurrentCamera
		local pos = State.positionAt(values.At)
		local head = Vector3.new(pos.X, (mods and mods.Config.lineHeight or 2.8) / 2, pos.Z)
		values.Offset = cam.CFrame.Position - head
		values.Fov = cam.FieldOfView
		paintFields()
		status("Offset y FOV tomados de la camara de Studio. Guarda la clave.", "ok")
	end)
	Widgets.button(col, "Ver desde esta clave", function()
		local pos = State.positionAt(values.At)
		local head = Vector3.new(pos.X, (mods and mods.Config.lineHeight or 2.8) / 2, pos.Z)
		workspace.CurrentCamera.CFrame = CFrame.lookAt(head + values.Offset, head + LOOK_DIR * values.LookAhead)
		workspace.CurrentCamera.FieldOfView = values.Fov
	end, { height = 28, size = 12 })
	Widgets.button(col, "Guardar clave", writeKey, { primary = true })
	Widgets.button(col, "Borrar clave", function()
		if current then
			current:Destroy()
			current = nil
			ChangeHistoryService:SetWaypoint("Dancing Line: borrar clave")
			refreshList()
		end
	end, { danger = true, height = 26, size = 12 })

	paintFields()
	refreshList()
	State.onChange(function(field)
		if field == "levelId" then
			current = nil
			refreshList()
		end
	end)
	local _ = Cursor
end

----------------------------------------------------------------------
-- Cielo

function Keys.skyTab(parent)
	local col = Widgets.column(parent, 8, 10)
	Widgets.title(col, "Claves de cielo")
	Widgets.hint(col, "A partir de un segundo, el fondo (Fog) y la luz (Ambient) cambian a estos colores durante Blend. Es el cambio de color en el drop.")

	local _, _, _, mods = State.level()
	local status = Widgets.status(col)
	local listHolder = Widgets.column(col, 4)
	local current = nil
	local values = { At = 0, Fog = Color3.fromRGB(12, 12, 28), Ambient = Color3.fromRGB(150, 154, 182), Blend = 1.5 }

	local atBox, blendBox
	local fr, fg, fb, ar, ag, ab
	local fogSwatch, ambientSwatch

	local function paintFields()
		atBox.Text = string.format("%.2f", values.At)
		blendBox.Text = tostring(values.Blend)
		fr.Text, fg.Text, fb.Text = tostring(math.floor(values.Fog.R * 255 + 0.5)), tostring(math.floor(values.Fog.G * 255 + 0.5)), tostring(math.floor(values.Fog.B * 255 + 0.5))
		ar.Text, ag.Text, ab.Text = tostring(math.floor(values.Ambient.R * 255 + 0.5)), tostring(math.floor(values.Ambient.G * 255 + 0.5)), tostring(math.floor(values.Ambient.B * 255 + 0.5))
		fogSwatch.BackgroundColor3 = values.Fog
		ambientSwatch.BackgroundColor3 = values.Ambient
	end

	local refreshList
	local function readKey(part)
		current = part
		values.At = tonumber(part:GetAttribute("At")) or 0
		local fog = part:GetAttribute("Fog")
		local ambient = part:GetAttribute("Ambient")
		values.Fog = typeof(fog) == "Color3" and fog or values.Fog
		values.Ambient = typeof(ambient) == "Color3" and ambient or values.Ambient
		values.Blend = tonumber(part:GetAttribute("Blend")) or 1.5
		paintFields()
	end

	local function writeKey()
		if not current or not current.Parent then
			status("Crea o elige una clave primero.", "warn")
			return
		end
		current:SetAttribute("At", values.At)
		current:SetAttribute("Fog", values.Fog)
		current:SetAttribute("Ambient", values.Ambient)
		current:SetAttribute("Blend", values.Blend)
		current.Color = values.Fog
		local pos = State.positionAt(values.At)
		current.Position = Vector3.new(pos.X, 7, pos.Z)
		current.Name = string.format("SkyKey %.2fs", values.At)
		ChangeHistoryService:SetWaypoint("Dancing Line: clave de cielo")
		status("Clave guardada.", "ok")
		refreshList()
	end

	function refreshList()
		for _, child in ipairs(listHolder:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		local keys = listKeys("SkyKey")
		if #keys == 0 then
			Widgets.label(listHolder, "Sin claves todavia.", { color = Widgets.color.inkDim, size = 12 })
		end
		for _, key in ipairs(keys) do
			local b = Widgets.button(listHolder, string.format("%.2f s   ·   blend %s", tonumber(key:GetAttribute("At")) or 0, tostring(key:GetAttribute("Blend") or "-")), function()
				readKey(key)
				Selection:Set({ key })
			end, { height = 26, size = 12 })
			local fog = key:GetAttribute("Fog")
			if typeof(fog) == "Color3" then
				b.BackgroundColor3 = fog
				b.TextColor3 = (fog.R + fog.G + fog.B) / 3 > 0.55 and Widgets.color.accentInk or Widgets.color.ink
			end
		end
	end

	Widgets.button(col, "+ Nueva clave en el tiempo del cursor", function()
		local folder = keysFolder(status)
		if not folder then
			status("Elige un nivel primero.", "warn")
			return
		end
		local t = State.time
		local pos = State.positionAt(t)
		local part = marker(folder, "SkyKey", values.Fog, Vector3.new(pos.X, 7, pos.Z))
		part:SetAttribute("SkyKey", true)
		values.At = t
		current = part
		writeKey()
		Selection:Set({ part })
	end, { primary = true })

	Widgets.separator(col)
	Widgets.title(col, "La clave elegida")
	atBox = Widgets.number(col, "Segundo (At)", 0, function(n) values.At = n end)
	Widgets.button(col, "= tiempo del cursor", function()
		values.At = State.time
		paintFields()
	end, { height = 26, size = 12 })

	local function colorRow(labelText, get, set)
		local row = Widgets.row(col, 4, 30)
		Widgets.label(row, labelText, { width = UDim2.new(0, 70, 1, 0) })
		local r = Widgets.textBox(row, "R", { width = UDim2.new(0, 46, 1, 0) })
		local g = Widgets.textBox(row, "G", { width = UDim2.new(0, 46, 1, 0) })
		local b = Widgets.textBox(row, "B", { width = UDim2.new(0, 46, 1, 0) })
		local swatch = Instance.new("Frame")
		swatch.BorderSizePixel = 0
		swatch.Size = UDim2.new(0, 30, 0, 26)
		swatch.Parent = row
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 6)
		c.Parent = swatch
		local function read()
			local color = get()
			set(Color3.fromRGB(
				math.clamp(tonumber(r.Text) or color.R * 255, 0, 255),
				math.clamp(tonumber(g.Text) or color.G * 255, 0, 255),
				math.clamp(tonumber(b.Text) or color.B * 255, 0, 255)))
			swatch.BackgroundColor3 = get()
		end
		r.FocusLost:Connect(read)
		g.FocusLost:Connect(read)
		b.FocusLost:Connect(read)
		return r, g, b, swatch
	end
	fr, fg, fb, fogSwatch = colorRow("Fondo", function() return values.Fog end, function(c) values.Fog = c end)
	ar, ag, ab, ambientSwatch = colorRow("Luz", function() return values.Ambient end, function(c) values.Ambient = c end)

	Widgets.label(col, "Tomar los colores de un tema:", { size = 12, color = Widgets.color.inkDim })
	local themeRow = Widgets.row(col, 4, 26)
	if mods then
		for name, theme in pairs(mods.Config.themes) do
			Widgets.button(themeRow, name, function()
				values.Fog = theme.fog
				values.Ambient = theme.ambient
				paintFields()
			end, { width = UDim2.new(0.25, -3, 1, 0), size = 11 })
		end
	end
	blendBox = Widgets.number(col, "Blend (s)", 1.5, function(n) values.Blend = n end)
	Widgets.button(col, "Guardar clave", writeKey, { primary = true })
	Widgets.button(col, "Borrar clave", function()
		if current then
			current:Destroy()
			current = nil
			ChangeHistoryService:SetWaypoint("Dancing Line: borrar clave")
			refreshList()
		end
	end, { danger = true, height = 26, size = 12 })

	paintFields()
	refreshList()
	State.onChange(function(field)
		if field == "levelId" then
			current = nil
			refreshList()
		end
	end)
end

return Keys
