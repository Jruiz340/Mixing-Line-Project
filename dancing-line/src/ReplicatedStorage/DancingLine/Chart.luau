--[[
	Chart
	El registro de niveles: los del juego (carpeta Levels) y los que llegan
	como tabla (los del editor), para que todo lo demas los pida igual por
	su id. Y la velocidad de salida que sale del tempo.

	Antes un nivel era una lista de instantes de giro y Chart la construia.
	Desde EL MODELO NUEVO (ver el README) un nivel son piezas: ver World.forRun.
]]

local Chart = {}

--[[
	Niveles que no vienen de un archivo: los de la comunidad, que llegan como
	tabla desde el servidor. Se registran aqui para que todo lo de abajo
	(speed, World, el fantasma) no tenga que saber de donde
	salio el nivel. Un nivel sigue siendo solo datos.

	El registro es local a cada maquina: el servidor tiene el suyo y cada
	cliente el suyo, que es exactamente lo que se quiere.
]]
local registered = {}

function Chart.register(id, level)
	registered[id] = level
end

function Chart.unregister(id)
	registered[id] = nil
end

-- Los ids registrados (comunidad y oficiales del editor), en orden
-- alfabetico. Los usa el lobby para contar niveles por mundo.
function Chart.listRegistered()
	local ids = {}
	for id in pairs(registered) do
		table.insert(ids, id)
	end
	table.sort(ids)
	return ids
end

-- Carga un nivel por su id: un archivo de la carpeta Levels, o uno de la
-- comunidad ya registrado.
function Chart.getLevel(name)
	if registered[name] then
		return registered[name]
	end

	local levels = script.Parent:FindFirstChild("Levels")
	assert(levels, "No existe la carpeta Levels en DancingLine")

	local module = levels:FindFirstChild(name)
	assert(module, string.format("No existe el nivel '%s' en la carpeta Levels", tostring(name)))

	return require(module)
end

-- Nombres de todos los niveles disponibles (los archivos de la carpeta Levels),
-- en orden alfabetico. Los usa el menu para listarlos y el servidor para
-- validar que un nivel reportado existe de verdad.
function Chart.listLevels()
	local levels = script.Parent:FindFirstChild("Levels")
	assert(levels, "No existe la carpeta Levels en DancingLine")

	-- (04/11/2026) En el orden del juego (`order` de cada nivel: el 1 es el
	-- primero) y, a igualdad, por nombre.
	local names, order = {}, {}
	for _, module in ipairs(levels:GetChildren()) do
		table.insert(names, module.Name)
		local ok, level = pcall(require, module)
		order[module.Name] = (ok and typeof(level) == "table" and tonumber(level.order)) or math.huge
	end
	table.sort(names, function(a, b)
		if order[a] ~= order[b] then
			return order[a] < order[b]
		end
		return a < b
	end)
	return names
end

-- Velocidad de avance en studs por segundo.
-- Se deriva del tempo para que un tramo de N beats siempre mida N * studsPerBeat.
function Chart.speed(level)
	return level.studsPerBeat * level.bpm / 60
end

return Chart
