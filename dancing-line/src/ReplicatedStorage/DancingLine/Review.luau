--[[
	Review — el Revisor

	Lo que está mal o es sospechoso en un nivel, dicho antes de guardarlo o
	de publicarlo. Son datos: no mira el Workspace ni la interfaz, así que
	se comprueba con pruebas y lo puede usar el servidor igual que el editor.

	LA IDEA DE FONDO: el Revisor no tiene reglas propias sobre si un nivel
	se puede jugar. Hace correr la ruta del nivel por EL MISMO JUEZ que
	juzga la partida (`World.check`) y cuenta lo que pasa. Así no puede
	opinar distinto del servidor, que es la regla de oro del proyecto: si el
	Revisor dice que pasa, pasa. Lo que sí tiene son reglas sobre lo que es
	una buena idea (presupuesto de partes, giros demasiado juntos, duración),
	y ésas son avisos, no errores.

	    local problemas = Review.check(data, id)
	    -- { { kind = "error" | "warn" | "info", text, at?, where? }, ... }

	`at` es el segundo de la canción donde está el problema (el editor
	mueve el cursor ahí) y `where` el sitio en el mundo (la cámara va ahí).
	La lista viene en orden: primero los errores.
]]

local Chart = require(script.Parent.Chart)
local LevelData = require(script.Parent.LevelData)
local Track = require(script.Parent.Track)
local World = require(script.Parent.World)

local Review = {}

-- Dos giros a menos de esto se vuelven un redoble imposible de tocar. Es el
-- numero que ya usaba el aviso de la pestana Ritmo, que ahora vive aqui.
Review.CROWDED = 0.25

-- Un nivel mas corto que esto no da tiempo ni a cogerle el ritmo.
Review.SHORT = 20

-- A partir de que parte del presupuesto de partes conviene avisar.
Review.BUDGET_WARN = 0.85

----------------------------------------------------------------------
-- Piezas sueltas (sirven tambien al editor por separado)
----------------------------------------------------------------------

-- Los giros que llegan demasiado pronto tras el anterior (sus indices).
function Review.crowded(turns, gap)
	gap = gap or Review.CROWDED
	local out = {}
	for i = 2, #turns do
		if turns[i] - turns[i - 1] < gap then
			table.insert(out, i)
		end
	end
	return out
end

--[[
	Cuantas partes y cuantos objetos ocupa el nivel. Se cuenta sobre los
	datos crudos y no sobre el nivel saneado a proposito: lo que hace falta
	saber es si al guardar se va a perder algo, y eso solo se ve contando
	antes de que `LevelData.sanitize` corte.
]]
function Review.count(data)
	local objects, parts = 0, 0
	for _, obj in ipairs((data and data.objects) or {}) do
		objects += 1
		if typeof(obj) == "table" and typeof(obj.parts) == "table" then
			parts += #obj.parts
		else
			parts += 1
		end
	end
	return parts, objects
end

----------------------------------------------------------------------
-- La revision
----------------------------------------------------------------------

local ORDER = { error = 1, warn = 2, info = 3 }

function Review.check(data, levelId)
	local out = {}
	local function add(kind, text, at, where)
		table.insert(out, { kind = kind, text = text, at = at, where = where })
	end

	if typeof(data) ~= "table" or typeof(data.meta) ~= "table" then
		add("error", "El nivel no tiene datos: algo se perdió al cargarlo.")
		return out
	end

	----------------------------------------------------------------
	-- El presupuesto de partes
	----------------------------------------------------------------
	local parts, objects = Review.count(data)
	add("info", string.format("%d de %d partes · %d de %d objetos",
		parts, LevelData.MAX_PARTS, objects, LevelData.MAX_OBJECTS))
	if parts > LevelData.MAX_PARTS then
		add("error", string.format(
			"%d partes: te pasas %d del tope. AL GUARDAR SE PERDERÍAN las que sobran, sin avisar. Borra o simplifica antes de guardar.",
			parts, parts - LevelData.MAX_PARTS))
	elseif parts > LevelData.MAX_PARTS * Review.BUDGET_WARN then
		add("warn", string.format("%d de %d partes: queda poco margen. Los diseños del catálogo traen hasta 200 partes cada uno.",
			parts, LevelData.MAX_PARTS))
	end
	if objects > LevelData.MAX_OBJECTS then
		add("error", string.format("%d objetos: el tope es %d y al guardar daría error.",
			objects, LevelData.MAX_OBJECTS))
	end

	----------------------------------------------------------------
	-- Lo que hace falta para que haya nivel
	----------------------------------------------------------------
	local turns = data.turns or {}
	if #turns == 0 then
		add("error", "No hay ningún giro: el nivel es una recta y no hay nada que tocar. Píntalo en la pestaña Camino.")
		return out
	end
	if typeof(data.meta.audioId) ~= "string" or data.meta.audioId == "" then
		add("warn", "Sin canción: el nivel se juega en silencio y los giros no caen en ninguna música. Ponla en Ritmo → Canción.")
	end

	local apretados = Review.crowded(turns)
	if #apretados > 0 then
		add("warn", string.format("%d giro%s a menos de %.2f s del anterior: es un redoble difícil de tocar.",
			#apretados, #apretados == 1 and "" or "s", Review.CROWDED), turns[apretados[1]])
	end

	----------------------------------------------------------------
	-- El juez: que la ruta del propio nivel se pueda recorrer
	----------------------------------------------------------------
	local level = LevelData.toLevel(data, levelId or "review")
	--[[
		El juez guarda el escenario en cache por id y marca de tiempo (ver
		Stage.judge). Para que revise lo de AHORA hace falta una marca nueva,
		pero `toLevel` deja `scene` apuntando a los mismos datos del editor,
		y escribir ahi le cambiaria al nivel su fecha de verdad. Asi que se
		copia el `meta` (los objetos se leen y no se tocan) y la marca nueva
		va en la copia. El id se queda fijo: con un id distinto cada vez, la
		cache se llenaria de escenarios muertos.
	]]
	level.dataId = "review"
	if typeof(data.meta) == "table" then
		local meta = table.clone(data.meta)
		meta.updated = os.clock()
		level.scene = { meta = meta, objects = data.objects, turns = data.turns, spins = data.spins }
	end

	local okTimes, times = pcall(Chart.build, level)
	if not okTimes or typeof(times) ~= "table" or #times == 0 then
		add("error", "Los giros no forman un camino: revisa el tempo (BPM y studs por beat) en Ritmo.")
		return out
	end
	local speed = Chart.speed(level)
	local okWorld, world = pcall(World.of, level, times, speed, "review")
	if not okWorld or typeof(world) ~= "table" then
		add("error", "El nivel no se puede juzgar: " .. tostring(world))
		return out
	end

	local duration = times[#times] + World.TAIL_SECONDS
	if duration < Review.SHORT then
		add("warn", string.format("El nivel dura %.0f s: menos de %d no da tiempo a cogerle el ritmo.",
			duration, Review.SHORT))
	end

	--[[
		MAPA LIBRE sin suelo en el arranque. Va aparte del juez porque es el
		fallo que mas va a pasar y merece su propia frase: el juez diria "se
		salio del terreno en el segundo 0", que es verdad pero no ayuda.
	]]
	if World.isFreeform(level) and not World.contains(world.rects, 0, 0) then
		add("error", "Mapa libre sin suelo en el INICIO: la línea se cae en el segundo 0. Pon una losa «Suelo (se pisa)» en el punto de inicio.",
			0, Vector3.new(0, 0, 0))
	end

	--[[
		LA RUTA QUE DIBUJAS Y LA QUE SIGUE LA LINEA.

		Desde que el lado del giro lo decide el suelo (World.turnInto), la
		ruta que el editor te pinta puede no ser la que recorra la linea: si
		en una esquina marcaste un lado y el terreno solo tiene suelo en el
		otro, manda el terreno. Eso es lo que da libertad, pero callado es
		una trampa, porque colocas los diamantes y las animaciones sobre una
		ruta que nadie va a pisar. Asi que se dice.
	]]
	local desvios = {}
	local autoras = World.directions(#times + 1, level.spins)
	local recorrido = World.corners(times, speed, level.spins)
	for i = 1, #times do
		local sigue = World.turnInto(world.rects, recorrido[i], autoras[i], level.spins, i,
			World.baseYAt(world.jumps, times[i]))
		if (sigue - autoras[i + 1]).Magnitude > 0.01 then
			table.insert(desvios, times[i])
		end
	end
	if #desvios > 0 then
		add("warn", string.format(
			"%d giro%s donde el terreno manda al OTRO lado del que marcaste: ahí la línea no seguirá el camino que ves (es lo que permite las rutas alternativas, pero revisa que sea a propósito).",
			#desvios, #desvios == 1 and "" or "s"), desvios[1])
	end

	--[[
		Y aqui el Revisor deja de opinar: hace correr la ruta del nivel por
		el juez de verdad. Si la propia ruta no llega al final, el nivel es
		imposible, y da igual lo que piense cualquiera.
	]]
	local vivo, porque, cuando, donde = World.check(world, times, duration)
	if not vivo then
		local razon = porque == "se salio del terreno"
			and "la línea se queda sin suelo"
			or "la línea choca con algo"
		local text = string.format("Siguiendo su propio camino, %s en el segundo %.2f: el nivel es imposible.",
			razon, cuando or 0)
		if porque ~= "se salio del terreno" then
			text ..= " Mira si hay una pieza marcada «Sólido» encima del camino."
		end
		add("error", text, cuando, donde)
	else
		local cogidos = World.collected(world, times, duration)
		if cogidos < World.DIAMONDS then
			add("warn", string.format("Siguiendo el camino solo se cogen %d de los %d diamantes: los otros quedan fuera de la ruta.",
				cogidos, World.DIAMONDS), nil, nil)
		end
	end

	----------------------------------------------------------------
	-- Marcadores que no van a hacer nada
	----------------------------------------------------------------
	local sueltos = 0
	local track = Track.of(times, speed, level.spins)
	for _, j in ipairs((world.jumps) or {}) do
		if j.t > duration then
			sueltos += 1
		else
			--[[
				UN IMPULSO QUE CAE AL VACIO. El impulso dice a que altura deja
				la linea (`land`, ver World.baseYAt); si ahi no hay suelo, el
				nivel mata justo al aterrizar, que es el peor sitio: el
				jugador ha hecho todo bien y se cae igual. Pasa sobre todo
				cuando se pone la plataforma y se olvida darle a "Buscar
				suelo" en el panel del impulso.
			]]
			local cae = Track.positionAt(track, j.t + j.span)
			if not World.standing(world.rects, cae.X, cae.Z, j.land or 0) then
				add("error", string.format(
					"El impulso del segundo %.2f cae al vacío: a la altura %.1f no hay suelo donde aterriza. Pon la plataforma y dale a «Buscar suelo» en el panel del Impulso.",
					j.t, j.land or 0), j.t, cae)
			end
		end
	end
	if sueltos > 0 then
		add("warn", string.format("%d impulso%s más allá del final del nivel: nunca se van a usar.",
			sueltos, sueltos == 1 and "" or "s"))
	end

	table.sort(out, function(a, b)
		local ka, kb = ORDER[a.kind] or 9, ORDER[b.kind] or 9
		if ka ~= kb then
			return ka < kb
		end
		return (a.at or math.huge) < (b.at or math.huge)
	end)
	return out
end

-- Si el nivel se puede publicar: ningun error. Los avisos no frenan nada,
-- son decisiones del autor.
function Review.blocking(problems)
	local n = 0
	for _, p in ipairs(problems or {}) do
		if p.kind == "error" then
			n += 1
		end
	end
	return n
end

-- Un resumen de una linea, para el boton y la barra de estado.
function Review.summary(problems)
	local errores, avisos = 0, 0
	for _, p in ipairs(problems or {}) do
		if p.kind == "error" then
			errores += 1
		elseif p.kind == "warn" then
			avisos += 1
		end
	end
	if errores > 0 then
		return string.format("%d problema%s que impiden jugarlo", errores, errores == 1 and "" or "s"), "danger"
	elseif avisos > 0 then
		return string.format("Se puede jugar, con %d aviso%s", avisos, avisos == 1 and "" or "s"), "inkSoft"
	end
	return "El nivel está limpio: se puede jugar y publicar.", "success"
end

return Review
