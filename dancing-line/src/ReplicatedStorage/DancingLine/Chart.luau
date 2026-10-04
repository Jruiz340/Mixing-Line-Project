--[[
	Chart
	Un nivel NO es geometria: es una lista de instantes de la cancion.
	Todo lo demas (el camino, la longitud de cada tramo) se deriva de aqui.

	Acepta dos fuentes y devuelve siempre lo mismo: una tabla de tiempos.
	Por eso el editor de niveles no obliga a reescribir nada del juego.
]]

local Chart = {}

--[[
	Niveles que no vienen de un archivo: los de la comunidad, que llegan como
	tabla desde el servidor. Se registran aqui para que todo lo de abajo
	(build, speed, PathBuilder, el fantasma) no tenga que saber de donde
	salio el nivel. Un nivel sigue siendo solo datos.

	El registro es local a cada maquina: el servidor tiene el suyo y cada
	cliente el suyo, que es exactamente lo que se quiere.
]]
local registered = {}

--[[
	Todo nivel que entra al juego pasa por aqui, y aqui se convierte al modelo
	nuevo si era del viejo (ver Convert). Es el unico sitio: el juego, el
	editor y el juez del servidor reciben siempre niveles nuevos, y ningun
	nivel viejo (de archivo, de la comunidad o borrador) se pierde.
]]
local Convert = require(script.Parent.Convert)

function Chart.register(id, level)
	registered[id] = Convert.level(level)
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

	return Convert.level(require(module))
end

-- Nombres de todos los niveles disponibles (los archivos de la carpeta Levels),
-- en orden alfabetico. Los usa el menu para listarlos y el servidor para
-- validar que un nivel reportado existe de verdad.
function Chart.listLevels()
	local levels = script.Parent:FindFirstChild("Levels")
	assert(levels, "No existe la carpeta Levels en DancingLine")

	local names = {}
	for _, module in ipairs(levels:GetChildren()) do
		table.insert(names, module.Name)
	end
	table.sort(names)
	return names
end

-- Devuelve una tabla de tiempos (en segundos de la cancion) donde debe ocurrir un giro.
function Chart.build(level)
	-- Giros marcados a mano con el editor: mandan sobre todo lo demas.
	if level.turns and #level.turns > 0 then
		local out = table.create(#level.turns)
		for i, t in ipairs(level.turns) do
			out[i] = t
		end
		return out
	end

	-- Un nivel del editor recien creado aun no tiene giros: se marcan en la
	-- pestana Ritmo. Una ruta sin giros es una recta (y PathBuilder, World y
	-- Track saben dibujarla).
	if typeof(level.turns) == "table" and not level.sections then
		return {}
	end

	assert(level.sections, "El nivel necesita una tabla turns o una tabla sections")

	local secondsPerBeat = 60 / level.bpm
	local offset = level.firstBeatOffset or 0

	local times = {}
	local beatCursor = 0
	local i = 0

	for _, section in ipairs(level.sections) do
		for _ = 1, section.turns do
			i += 1
			beatCursor += section.beats
			times[i] = offset + beatCursor * secondsPerBeat
		end
	end

	return times
end

-- Velocidad de avance en studs por segundo.
-- Se deriva del tempo para que un tramo de N beats siempre mida N * studsPerBeat.
function Chart.speed(level)
	return level.studsPerBeat * level.bpm / 60
end

return Chart
