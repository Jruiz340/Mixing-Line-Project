--[[
	Review — el Revisor

	Lo que está mal o es sospechoso en un nivel, dicho antes de guardarlo o
	de publicarlo. Son datos: no mira la interfaz, así que se comprueba con
	pruebas y lo puede usar el servidor igual que el editor.

	Mira el nivel con LOS MISMOS OJOS que el juez: arma el mundo con
	World.forRun y pregunta lo que la simulación preguntará (¿hay suelo
	aquí?). Así no puede opinar distinto de lo que pasará jugando.

	Lo que NO puede saber es si el nivel se puede completar: eso depende de
	cuándo toque el jugador. Para eso está VERIFICAR: completarlo con Probar.
	El Revisor dice si lo está y, si no, que falta.

	    local problemas = Review.check(data, id)
	    -- { { kind = "error" | "warn" | "info", text, where? }, ... }

	`where` es el sitio en el mundo (el editor lleva la cámara ahí). La lista
	viene en orden: primero los errores.
]]

local LevelData = require(script.Parent.LevelData)
local World = require(script.Parent.World)
local Run = require(script.Parent.Run)

local Review = {}

-- A partir de qué parte del presupuesto de partes conviene avisar.
Review.BUDGET_WARN = 0.85

--[[
	Cuántas partes y cuántos objetos ocupa el nivel. Se cuenta sobre los
	datos crudos a propósito: lo que hace falta saber es si al guardar se va
	a perder algo, y eso solo se ve contando antes de que se corte.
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

local ORDER = { error = 1, warn = 2, info = 3 }

local function center(box)
	return Vector3.new((box.x0 + box.x1) / 2, box.y or 0, (box.z0 + box.z1) / 2)
end

-- Si hay suelo bajo el centro de una caja, a su altura de abajo (con lo que
-- perdona apoyarse).
local function floorUnder(world, box)
	local c = center(box)
	local bottom = box.y0 or c.Y
	local top = Run.floorUnder(world, c.X, c.Z, bottom + Run.REACH)
	return top ~= nil and top >= bottom - 3
end

function Review.check(data, levelId)
	local out = {}
	local function add(kind, text, where)
		table.insert(out, { kind = kind, text = text, where = where })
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
			"%d partes: te pasas %d del tope y NO SE PUEDE GUARDAR. Borra o simplifica algo.",
			parts, parts - LevelData.MAX_PARTS))
	elseif parts > LevelData.MAX_PARTS * Review.BUDGET_WARN then
		add("warn", string.format("%d de %d partes: queda poco margen. Los diseños del catálogo traen hasta 200 partes cada uno.",
			parts, LevelData.MAX_PARTS))
	end
	if objects > LevelData.MAX_OBJECTS then
		add("error", string.format("%d objetos: el tope es %d y no se puede guardar.", objects, LevelData.MAX_OBJECTS))
	end

	----------------------------------------------------------------
	-- La canción
	----------------------------------------------------------------
	if typeof(data.meta.audioId) ~= "string" or data.meta.audioId == "" then
		add("error", "Sin canción: el nivel no se puede jugar (el reloj del juego es la canción). Ponla en Ritmo → Canción.")
	end

	----------------------------------------------------------------
	-- Lo que el juez va a ver
	----------------------------------------------------------------
	local level = LevelData.toLevel(data, levelId or "review")
	--[[
		El juez guarda el escenario en caché por id y marca de tiempo. Para
		que revise lo de AHORA hace falta una marca nueva, pero en una copia
		del meta: escribir en los datos del editor le cambiaría al nivel su
		fecha de verdad. El id se queda fijo: con uno distinto cada vez, la
		caché se llenaría de escenarios muertos.
	]]
	level.dataId = "review"
	local meta = table.clone(data.meta)
	meta.updated = os.clock()
	level.scene = { meta = meta, objects = data.objects, turns = {} }
	local ok, world = pcall(World.forRun, level, "review")
	if not ok or typeof(world) ~= "table" then
		add("error", "El nivel no se puede juzgar: " .. tostring(world))
		return out
	end

	-- La salida.
	if world.starts == 0 then
		add("error", "Falta la marca de INICIO: la línea no sabe de dónde sale (Marcadores → Inicio).")
	elseif world.starts > 1 then
		add("error", string.format("Hay %d marcas de INICIO y solo puede haber una: quita las que sobran.", world.starts),
			Vector3.new(world.start.x, 0, world.start.z))
	else
		local s = Run.new(world)
		if not Run.standing(world, s.pos.X, s.pos.Z, s.y) then
			add("error", "Bajo la marca de INICIO no hay suelo: la línea se cae nada más salir. Pon debajo una pieza marcada «Suelo».",
				Vector3.new(world.start.x, 0, world.start.z))
		end
	end

	-- La meta.
	if #world.finishes == 0 then
		add("error", "Falta la META: sin ella el nivel no se puede ganar (Marcadores → Meta).")
	end
	for _, finish in ipairs(world.finishes) do
		--[[
			Se gana tocando la meta CON LOS PIES EN EL SUELO (en el aire se
			pasa por encima). Una meta sin suelo debajo no se puede ganar.
		]]
		if not floorUnder(world, finish) then
			add("error", "Una META está en el aire: solo se gana pisándola, y ahí no hay suelo. Pon suelo debajo o bájala.", center(finish))
		end
	end

	-- Los triggers que nunca harán nada.
	local floating = 0
	local where = nil
	for _, trigger in ipairs(world.turns) do
		if not floorUnder(world, trigger) then
			floating += 1
			where = where or center(trigger)
		end
	end
	if floating > 0 then
		add("warn", string.format("%d giro%s en el aire: en el aire la línea no gira, así que no hará%s nada.",
			floating, floating == 1 and "" or "s", floating == 1 and "" or "n"), where)
	end
	floating, where = 0, nil
	for _, jump in ipairs(world.jumps) do
		if not floorUnder(world, jump) then
			floating += 1
			where = where or center(jump)
		end
	end
	if floating > 0 then
		add("warn", string.format("%d impulso%s en el aire: solo lanza%s si se pisa%s con suelo debajo.",
			floating, floating == 1 and "" or "s", floating == 1 and "" or "n", floating == 1 and "" or "n"), where)
	end

	-- Lo que se recoge (informativo: cada nivel trae lo que pone su autor).
	if #world.diamonds == 0 and #world.crowns == 0 then
		add("info", "Sin diamantes ni coronas: el nivel solo se puede completar, no hacer perfecto.")
	else
		add("info", string.format("%d diamante%s · %d corona%s · %d checkpoint%s",
			#world.diamonds, #world.diamonds == 1 and "" or "s",
			#world.crowns, #world.crowns == 1 and "" or "s",
			#world.hearts, #world.hearts == 1 and "" or "s"))
	end

	----------------------------------------------------------------
	-- Verificado
	----------------------------------------------------------------
	if LevelData.isVerified(data) then
		local length = World.lengthOf(level)
		add("info", length and string.format("Verificado: lo completaste en %.1f s. Ya se puede hacer oficial.", length)
			or "Verificado. Ya se puede hacer oficial.")
	else
		add("warn", "Sin verificar: complétalo con Probar (en el juego, desde el inicio) para poder hacerlo oficial. Cada cambio guardado lo deja sin verificar.")
	end

	table.sort(out, function(a, b)
		return (ORDER[a.kind] or 9) < (ORDER[b.kind] or 9)
	end)
	return out
end

-- Si el nivel se puede publicar: ningún error. Los avisos no frenan nada,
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

-- Un resumen de una línea, para el botón y la barra de estado.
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
