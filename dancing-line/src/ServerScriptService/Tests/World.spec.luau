--[[
	World: el mundo de un nivel para la simulación (World.forRun), y los
	niveles del juego.

	Las reglas de la simulación se prueban en Run.spec; el paso de las piezas
	del editor al mundo, en RunWorld.spec; leer niveles viejos, en
	Convert.spec. Aquí está lo que junta todo: que CADA NIVEL DEL JUEGO se
	pueda completar de verdad con la simulación nueva. Si esto falla, hay un
	nivel que nadie puede pasar.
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

	t.test("el tutorial: tres coronas, sus cajas, y sus textos", function()
		local level = Chart.getLevel("Tutorial")
		local world = World.forRun(level, "Tutorial")
		t.eq(#world.crowns, 3)
		t.ok(#world.hearts >= 2, "las cajas con corazón")
		t.eq(#world.diamonds, 10)
		t.eq(world.starts, 1)
		t.eq(#world.finishes, 1)
		local list = Stage.texts(level, "Tutorial")
		t.ok(#list >= 10, "los textos se conservan")
		for i = 2, #list do
			t.ok(list[i].t >= list[i - 1].t + list[i - 1].dur - 1e-6,
				string.format("el texto %d empieza antes de que acabe el %d", i, i - 1))
		end
	end)

	--[[
		LOS NIVELES DEL JUEGO SE PUEDEN COMPLETAR. Cada uno trae su solución
		(los segundos en que hay que tocar; ver Convert.level) y con ella la
		simulación tiene que llegar a la meta recogiendo todos los diamantes y
		las tres coronas. Si un día se rompe la simulación, la conversión o un
		nivel, esto lo dice antes de que lo diga un jugador.
	]]
	for _, id in ipairs(Chart.listLevels()) do
		t.test("el nivel " .. id .. " se completa", function()
			local level = Chart.getLevel(id)
			t.ok(level.solution, "trae su solución")
			local world = World.forRun(level, id)
			local verdict, s = Run.judge(world, level.solution, (World.lengthOf(level) or 300) + 10)
			t.ok(verdict, "la solución es una lista de toques válida")
			t.eq(verdict.over, "meta", "llega a la meta")
			t.eq(count(s.got.diamonds), #world.diamonds, "con todos los diamantes")
			t.eq(count(s.got.crowns), #world.crowns, "y todas las coronas")
			t.near(verdict.t, World.lengthOf(level), 0.5, "y tarda lo que dice que dura")
		end)
	end
end
