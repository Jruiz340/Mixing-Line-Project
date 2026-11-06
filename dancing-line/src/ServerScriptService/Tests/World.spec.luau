--[[
	World: el mundo de un nivel para la simulación (World.forRun), y los
	niveles del juego.

	Las reglas de la simulación se prueban en Run.spec, y el paso de las
	piezas del editor al mundo en RunWorld.spec. Aquí está lo que junta todo:
	que CADA NIVEL DEL JUEGO se pueda completar de verdad. Si esto falla, hay
	un nivel que nadie puede pasar.
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Chart = require(Modules:WaitForChild("Chart"))
local World = require(Modules:WaitForChild("World"))
local Stage = require(Modules:WaitForChild("Stage"))
local Run = require(Modules:WaitForChild("Run"))

local function count(set)
	local n = 0
	for _ in pairs(set) do
		n += 1
	end
	return n
end

return function(t)
	t.test("lengthOf: lo que dura un nivel, de donde lo haya", function()
		t.eq(World.lengthOf({ length = 42 }), 42)
		t.eq(World.lengthOf({ scene = { meta = { length = 30 } } }), 30, "o lo que guardó el editor al verificarlo")
		t.no(World.lengthOf({}), "sin saberlo, nil (el cliente usa la canción)")
		t.no(World.lengthOf({ length = 0 / 0 }), "y un NaN no cuela")
	end)

	t.test("un nivel sin nada construido: sale del origen, sin meta", function()
		local world = World.forRun({ bpm = 120, studsPerBeat = 7, turns = {} }, "__spec_vacio")
		t.eq(world.starts, 0, "sin marca de inicio (el Revisor lo dice)")
		t.eq(#world.finishes, 0)
		t.eq(world.speed, 14, "a 120 bpm y 7 studs por beat, 14 st/s")
	end)

	t.test("el primer nivel: tres coronas, su corazón, diez diamantes y sin textos", function()
		local level = Chart.getLevel("PrimeraLuz")
		t.eq(Chart.listLevels()[1], "PrimeraLuz", "es el primero de la lista")
		local world = World.forRun(level, "PrimeraLuz")
		t.eq(#world.crowns, 3)
		t.ok(#world.hearts >= 1, "la caja con corazón")
		t.eq(#world.diamonds, 10)
		t.eq(world.starts, 1)
		t.eq(#world.finishes, 1)
		-- (06/11/2026) ningún texto de guía en los niveles del juego: el dueño,
		-- "quita los textos de guía, todo es intuitivo visualmente"
		for _, id in ipairs(Chart.listLevels()) do
			t.eq(#Stage.texts(Chart.getLevel(id), id), 0, id .. " sin textos de guía")
		end
	end)

	t.test("el segundo nivel: el desierto, gira y salta", function()
		local level = Chart.getLevel("RutaDeAmbar")
		t.eq(Chart.listLevels()[2], "RutaDeAmbar", "es el segundo de la lista")
		t.eq(level.world, "desierto")
		local world = World.forRun(level, "RutaDeAmbar")
		t.eq(#world.crowns, 3)
		t.ok(#world.hearts >= 1, "la caja con corazón")
		t.eq(#world.diamonds, 10)
		t.ok(#world.jumps >= 10, "los impulsos del clímax")
		t.ok(#world.times >= 4, "los cambios de velocidad")
		t.eq(world.starts, 1)
	end)

	t.test("el tercer nivel: la nieve, cambia de rumbo", function()
		local level = Chart.getLevel("SendaDeEscarcha")
		t.eq(Chart.listLevels()[3], "SendaDeEscarcha", "es el tercero de la lista")
		t.eq(level.world, "nieve")
		local world = World.forRun(level, "SendaDeEscarcha")
		t.eq(#world.crowns, 3)
		t.ok(#world.hearts >= 1, "la caja con corazón")
		t.eq(#world.diamonds, 10)
		t.ok(#world.jumps >= 5, "los saltos de la ventisca")
		t.eq(#world.turns, 6, "los seis cambios de rumbo (cajas TurnHere)")
		-- sin los cambios de rumbo, la misma solución se sale del camino
		local plain = table.clone(world)
		plain.turns = {}
		local verdict = Run.judge(plain, level.solution, (World.lengthOf(level) or 300) + 10)
		t.ok(verdict and verdict.over ~= "meta", "sin ellos no se llega")
	end)

	t.test("el cuarto nivel: el mapeo del dueño, tal cual", function()
		local level = Chart.getLevel("LaFragua")
		t.eq(Chart.listLevels()[4], "LaFragua", "es el cuarto de la lista")
		-- los 444 giros del mapeo "prueba 1" (MapTool), ni uno más ni uno menos
		t.eq(#level.solution, 444)
		local world = World.forRun(level, "LaFragua")
		t.eq(#world.crowns, 3)
		t.eq(#world.diamonds, 10)
		t.ok(#world.jumps >= 10, "los saltos de sus marcas")
	end)

	--[[
		LOS NIVELES DEL JUEGO SE PUEDEN COMPLETAR. Cada uno trae su solución
		(los segundos en que hay que tocar para completarlo) y con ella la
		simulación tiene que llegar a la meta recogiendo todos los diamantes y
		las tres coronas. Si un día se rompe la simulación o un nivel, esto lo
		dice antes de que lo diga un jugador.
	]]
	for _, id in ipairs(Chart.listLevels()) do
		t.test("el nivel " .. id .. " se completa", function()
			local level = Chart.getLevel(id)
			t.ok(level.solution, "trae su solución")
			local world = World.forRun(level, id)
			local verdict, s = Run.judge(world, level.solution, (World.lengthOf(level) or 300) + 10)
			t.ok(verdict, "la solución es una lista de toques válida")
			t.eq(verdict.over, "meta", "llega a la meta")
			--[[
				(05/11/2026) Con DESVÍOS EN ROMBO (rutas opcionales con su
				diamante, ver ESTUDIO_CAMINOS.md §11), un diamante puede estar
				solo en el desvío: el nivel trae también la solución de cada
				desvío (branchSolutions); cada una llega a la meta y, ENTRE
				TODAS, se coge cada diamante.
			]]
			local got = {}
			for i in pairs(s.got.diamonds) do
				got[i] = true
			end
			for k, alt in ipairs(level.branchSolutions or {}) do
				local v2, s2 = Run.judge(world, alt, (World.lengthOf(level) or 300) + 10)
				t.ok(v2, "el desvío " .. k .. " es una lista de toques válida")
				t.eq(v2.over, "meta", "el desvío " .. k .. " también llega a la meta")
				for i in pairs(s2.got.diamonds) do
					got[i] = true
				end
			end
			t.eq(count(got), #world.diamonds, "con todos los diamantes (entre el camino y sus desvíos)")
			t.eq(count(s.got.crowns), #world.crowns, "y todas las coronas")
			t.near(verdict.t, World.lengthOf(level), 0.5, "y tarda lo que dice que dura")
		end)
	end
end
