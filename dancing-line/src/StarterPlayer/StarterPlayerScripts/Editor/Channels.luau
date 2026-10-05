--[[
	Channels
	Canales de color (E2): piezas que toman su color de un canal del nivel
	(meta.channels). Cambiar el color de un canal cambia todas sus piezas a
	la vez: el suelo de todo un tramo, todas las luces, el acento del drop.
	Ver LevelData (Channel, applyChannels).

	Todo se deshace: las piezas van en el paso de historial y la paleta
	tambien (History guarda meta.channels con el ritmo).

	Parte del editor (ver Editor/init.luau).
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local LevelData = require(Modules:WaitForChild("LevelData"))

local Timeline = require(script.Parent:WaitForChild("Timeline"))
local Selection = require(script.Parent:WaitForChild("Selection"))
local History = require(script.Parent:WaitForChild("History"))
local partsOf = Selection.partsOf
local refreshHighlights = Selection.refreshHighlights
local selectedList = Selection.selectedList
local snapshot = History.snapshot

local Channels = {}

-- El estado del editor abierto (nil si esta cerrado); lo pone init.
local S = nil
function Channels.bind(state)
	S = state
end

-- Cuantos canales se ofrecen en el editor (el formato admite MAX_CHANNELS).
Channels.COUNT = 8

local function palette()
	S.data.meta.channels = S.data.meta.channels or {}
	return S.data.meta.channels
end

-- El canal de un objeto: el suyo, o el de su primera parte.
local function channelOf(obj)
	local id = tonumber(obj:GetAttribute("Channel"))
	if id then
		return id
	end
	local first = partsOf(obj)[1]
	return first and tonumber(first:GetAttribute("Channel")) or nil
end

-- Los objetos del escenario que estan en el canal id.
local function members(id)
	local list = {}
	for _, obj in ipairs(S.scene:GetChildren()) do
		if (obj:IsA("BasePart") or obj:IsA("Model")) and channelOf(obj) == id then
			table.insert(list, obj)
		end
	end
	return list
end

function Channels.color(id)
	return LevelData.channelColor(S.data.meta.channels, id)
end

--[[
	Pone la seleccion en el canal id. Si el canal aun no tiene color, toma
	el de la primera pieza elegida (asi nada cambia de color al asignarlo).
]]
local function assign(id)
	local list = selectedList()
	if #list == 0 then
		return 0
	end
	snapshot(list, true)
	if not Channels.color(id) then
		local first = partsOf(list[1])[1]
		if first then
			LevelData.setChannel(palette(), id, first.Color)
		end
	end
	for _, obj in ipairs(list) do
		obj:SetAttribute("Channel", id)
		-- El canal del objeto manda sobre los de sus partes.
		if obj:IsA("Model") then
			for _, part in ipairs(partsOf(obj)) do
				part:SetAttribute("Channel", nil)
			end
		end
	end
	LevelData.applyChannels(S.scene, S.data.meta.channels, id)
	S.dirty = true
	return #list
end

-- Saca la seleccion de su canal (se queda con el color que tiene).
local function clear()
	local list = selectedList()
	if #list == 0 then
		return 0
	end
	snapshot(list)
	for _, obj in ipairs(list) do
		obj:SetAttribute("Channel", nil)
		for _, part in ipairs(partsOf(obj)) do
			part:SetAttribute("Channel", nil)
		end
	end
	S.dirty = true
	return #list
end

-- Cambia el color del canal id: todas sus piezas a la vez.
local function setColor(id, color)
	local list = members(id)
	snapshot(list, true)
	LevelData.setChannel(palette(), id, color)
	LevelData.applyChannels(S.scene, S.data.meta.channels, id)
	S.dirty = true
	if S.onChannelsChanged then
		S.onChannelsChanged()
	end
	return #list
end

-- Elige todo lo que esta en el canal id.
local function selectMembers(id)
	S.selected = {}
	for _, obj in ipairs(members(id)) do
		if Selection.pickable(obj) then
			S.selected[obj] = true
		end
	end
	refreshHighlights()
end

--[[
	Un cambio de color del canal en el segundo del cursor (el "drop"): un
	trigger de canal (TargetChannel = id, Target = 0) que tine todas sus
	piezas a `color` durante `duration` segundos (ver Stage).
]]
local function colorTrigger(id, color, duration)
	snapshot({})
	local marker = Instance.new("Part")
	marker.Name = "Cambio de color"
	marker.Shape = Enum.PartType.Ball
	marker.Size = Vector3.new(3, 3, 3)
	marker.Material = Enum.Material.Neon
	marker.Color = color
	marker.Transparency = 0.35
	marker.Anchored = true
	marker.CanCollide = false
	-- Donde va la linea en ese segundo (segun la ultima prueba).
	local at = Timeline.positionAt(S.time)
	marker.CFrame = CFrame.new(at + Vector3.new(0, 8, 0))
	marker:SetAttribute("Target", 0)
	marker:SetAttribute("TargetChannel", id)
	marker:SetAttribute("Anim", "tint")
	marker:SetAttribute("At", math.floor(S.time * 100 + 0.5) / 100)
	marker:SetAttribute("Duration", math.max(duration or 0.5, 0.01))
	marker:SetAttribute("Easing", "inout")
	marker:SetAttribute("Tint", color)
	marker.Parent = S.scene
	S.selected = { [marker] = true }
	refreshHighlights()
	S.stageDirty = true
	S.dirty = true
	return marker
end

Channels.colorTrigger = colorTrigger
Channels.channelOf = channelOf
Channels.members = members
Channels.assign = assign
Channels.clear = clear
Channels.setColor = setColor
Channels.selectMembers = selectMembers

return Channels
