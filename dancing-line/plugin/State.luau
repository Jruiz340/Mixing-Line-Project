--[[
	State
	Lo que comparten las pestanas del plugin: que nivel esta elegido, en que
	segundo esta el cursor de tiempo, y los modulos del juego (que se leen
	del propio place, sincronizado por Rojo, para que el plugin dibuje
	EXACTAMENTE lo que el juego construye).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local State = {
	levelId = nil,
	time = 0,
	listeners = {},
}

-- Modulos del juego. Se cargan al abrir el plugin; si Rojo no esta
-- conectado no existen y el plugin lo dice en vez de reventar.
function State.modules()
	local root = ReplicatedStorage:FindFirstChild("DancingLine")
	if not root then
		return nil, "No encuentro ReplicatedStorage.DancingLine. Conecta Rojo (Plugins → Rojo → Connect)."
	end
	local ok, result = pcall(function()
		return {
			Config = require(root:WaitForChild("Config")),
			Chart = require(root:WaitForChild("Chart")),
			PathBuilder = require(root:WaitForChild("PathBuilder")),
			World = require(root:WaitForChild("World")),
			Theme = require(root:WaitForChild("Theme")),
			Scenery = require(root:WaitForChild("Scenery")),
			Stage = require(root:WaitForChild("Stage")),
		}
	end)
	if not ok then
		return nil, "No pude cargar los modulos del juego: " .. tostring(result)
	end
	return result
end

-- Los niveles del juego: los ModuleScripts de la carpeta Levels.
function State.levelIds()
	local ids = {}
	local root = ReplicatedStorage:FindFirstChild("DancingLine")
	local levels = root and root:FindFirstChild("Levels")
	if levels then
		for _, module in ipairs(levels:GetChildren()) do
			if module:IsA("ModuleScript") then
				table.insert(ids, module.Name)
			end
		end
	end
	table.sort(ids)
	return ids
end

-- El nivel elegido, ya cargado, con sus tiempos y velocidad. nil si no hay.
function State.level()
	local mods = State.modules()
	if not mods or not State.levelId then
		return nil
	end
	local ok, level = pcall(mods.Chart.getLevel, State.levelId)
	if not ok then
		return nil
	end
	local times = mods.Chart.build(level)
	local speed = mods.Chart.speed(level)
	return level, times, speed, mods
end

-- Duracion de la cancion segun el nivel: ultimo giro mas la cola.
function State.duration()
	local level, times, _, mods = State.level()
	if not level then
		return 0
	end
	return (times[#times] or 0) + mods.World.TAIL_SECONDS
end

-- Donde esta la linea (siguiendo la ruta) en el segundo t.
function State.positionAt(t)
	local level, times, speed, mods = State.level()
	if not level then
		return Vector3.zero, Vector3.new(1, 0, 0)
	end
	local corners = mods.World.corners(times, speed)
	local i = 1
	while i <= #times and t >= times[i] do
		i += 1
	end
	local dir = mods.World.directionFor(i)
	local from = corners[i - 1]
	local since = (i > 1) and times[i - 1] or 0
	return from + dir * speed * (t - since), dir
end

-- Duracion de un beat y el beat mas cercano a t.
function State.beat()
	local level = State.level()
	if not level or not level.bpm then
		return nil
	end
	return 60 / level.bpm, level.firstBeatOffset or 0
end

function State.snap(t)
	local beat, offset = State.beat()
	if not beat then
		return t
	end
	return offset + math.floor((t - offset) / beat + 0.5) * beat
end

-- Cambios de nivel o de tiempo: las pestanas se enteran y se repintan.
function State.onChange(fn)
	table.insert(State.listeners, fn)
end

function State.set(field, value)
	State[field] = value
	for _, fn in ipairs(State.listeners) do
		task.spawn(fn, field, value)
	end
end

return State
