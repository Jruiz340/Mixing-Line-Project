--[[
	De las piezas del editor a la simulación (World.forRun + Run).

	Run.spec prueba las reglas con mundos escritos a mano. Esto prueba el paso
	que de verdad usa el juego: unas piezas como las que escribe el editor
	pasan por el juez (Stage.judge) y salen convertidas en un mundo que se
	puede correr. Si este paso se rompe, las reglas pueden estar perfectas y el
	nivel no funcionar.
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Run = require(Modules:WaitForChild("Run"))
local World = require(Modules:WaitForChild("World"))

--[[
	LA MARCA DE INICIO MIRA HACIA DONDE SALE LA LÍNEA, y "mirar" es la cara
	frontal de la pieza, que sin girar apunta a −Z. Por eso las marcas de
	inicio de estas pruebas van con yaw −90: para que salgan hacia +X, que es
	por donde corren las pistas de aquí. (Esto es lo primero que confunde al
	colocarla, así que en el editor la marca tiene que llevar su flecha
	dibujada.)
]]
local n = 0
local function pieza(p, s, attrs, shape, yaw)
	return {
		t = "part", shape = shape or "Block",
		p = p, r = { 0, yaw or 0, 0 }, s = s,
		c = { 180, 180, 180 }, m = "SmoothPlastic", tr = 0, a = attrs,
	}
end

-- Un nivel como lo guarda el editor, con los objetos que se le pasen.
local function nivel(objects)
	n += 1
	local data = { version = 1, meta = { updated = os.clock() + n }, turns = {}, objects = objects }
	return {
		bpm = 120, studsPerBeat = 7, turns = {},
		dataId = "__spec_run_" .. n .. "_" .. tostring(os.clock()),
		scene = data,
	}
end

return function(t)
	t.test("las marcas de inicio y final llegan a la simulación", function()
		local level = nivel({
			pieza({ 0, -1, 0 }, { 10, 2, 10 }, { Start = true }, nil, -90),
			pieza({ 100, 2, 0 }, { 6, 8, 12 }, { Finish = true }),
			pieza({ 50, -1, 0 }, { 200, 2, 12 }, { Floor = true }),
		})
		local world = World.forRun(level, level.dataId)
		t.ok(world.start, "hay salida")
		t.near(world.start.x, 0, 0.01)
		t.eq(#world.finishes, 1, "hay meta")
		t.ok(Run.inside(world.finishes[1], 100, 0), "y la meta es la caja de su pieza")
	end)

	t.test("un nivel entero: sale, corre por el suelo y gana en la meta", function()
		local level = nivel({
			pieza({ 0, -1, 0 }, { 10, 2, 10 }, { Start = true }, nil, -90),
			pieza({ 60, -1, 0 }, { 140, 2, 14 }, { Floor = true }),
			pieza({ 120, 2, 0 }, { 6, 8, 14 }, { Finish = true }),
		})
		local world = World.forRun(level, level.dataId)
		local s = Run.play(world, nil, 20)
		t.eq(s.over, "meta", "llegó al final")
	end)

	t.test("el giro del editor decide el lado del toque que cae dentro", function()
		local level = nivel({
			pieza({ 0, -1, 0 }, { 10, 2, 10 }, { Start = true }, nil, -90),
			-- Una explanada ancha para poder girar sin caerse.
			pieza({ 60, -1, 0 }, { 200, 2, 300 }, { Floor = true }),
			pieza({ 40, 1, 0 }, { 4, 3, 10 }, { TurnHere = -1 }),
			pieza({ 40, 2, -100 }, { 12, 8, 6 }, { Finish = true }),
		})
		local world = World.forRun(level, level.dataId)
		t.eq(#world.turns, 1, "el trigger llegó")
		t.eq(world.turns[1].side, -1)
		local sinTocar = Run.play(world, nil, 20)
		t.ok(sinTocar.over ~= "meta", "pisarlo sin tocar no gira: no llega")
		-- El primer toque normal iría al mismo lado; para que la prueba mida
		-- algo, el giro va al otro (-1) y la meta está de ese lado.
		local s = Run.play(world, { 40 / world.speed }, 20)
		t.eq(s.over, "meta", "tocó dentro del giro y llegó a la meta, que está de lado")
	end)

	t.test("el giro de momento del editor llega al juez", function()
		local level = nivel({
			pieza({ 0, -1, 0 }, { 10, 2, 10 }, { Start = true }, nil, -90),
			pieza({ 60, -1, 0 }, { 140, 2, 14 }, { Floor = true }),
			pieza({ 10, 3, 0 }, { 2, 2, 2 }, { TurnWhen = -1, At = 2, Duration = 0.4 }),
		})
		local world = World.forRun(level, level.dataId)
		t.eq(#world.turnTimes, 1)
		t.near(world.turnTimes[1].t, 2)
		t.near(world.turnTimes[1].t1, 2.4)
		t.eq(world.turnTimes[1].side, -1)
	end)

	t.test("el trigger de velocidad del editor cambia la velocidad", function()
		local level = nivel({
			pieza({ 0, -1, 0 }, { 10, 2, 10 }, { Start = true }, nil, -90),
			pieza({ 60, -1, 0 }, { 200, 2, 14 }, { Floor = true }),
			pieza({ 40, 1, 0 }, { 4, 3, 10 }, { SpeedHere = 70 }),
		})
		local world = World.forRun(level, level.dataId)
		t.eq(#world.boosts, 1)
		t.eq(world.boosts[1].speed, 70)
		local s = Run.play(world, nil, 4)
		t.eq(s.speed, 70, "al pisarlo se acelera")
	end)

	t.test("el trigger de momento cambia la velocidad en su segundo", function()
		local level = nivel({
			pieza({ 0, -1, 0 }, { 10, 2, 10 }, { Start = true }, nil, -90),
			pieza({ 60, -1, 0 }, { 200, 2, 14 }, { Floor = true }),
			pieza({ 5, 6, 0 }, { 2, 2, 2 }, { SpeedWhen = 45, At = 2 }),
		})
		local world = World.forRun(level, level.dataId)
		t.eq(#world.times, 1)
		t.eq(world.times[1].t, 2)
		local s = Run.new(world)
		Run.advance(s, 1.5, nil)
		t.ok(s.speed < 45, "antes de su segundo, no")
		Run.advance(s, 2.5, nil)
		t.eq(s.speed, 45, "en su segundo, sí")
	end)

	--[[
		El suelo mas bajo decide donde se da por perdida una caida. Asi un
		nivel que pasa a 300 studs de altura funciona igual que uno a ras y el
		autor no tiene que configurar nada.
	]]
	t.test("un nivel en alto: la caída se mide desde su propio suelo", function()
		local level = nivel({
			pieza({ 0, 299, 0 }, { 10, 2, 10 }, { Start = true }, nil, -90),
			-- El suelo tiene que cubrir también la salida: la marca de inicio
			-- no es suelo, solo dice dónde y hacia dónde se empieza.
			pieza({ 15, 299, 0 }, { 40, 2, 14 }, { Floor = true }),
		})
		local world = World.forRun(level, level.dataId)
		t.ok(world.deathY > 200, "no se mide contra el cero, sino contra el nivel")
		local s = Run.play(world, nil, 1)
		t.no(s.over, "andando por su suelo no se cae, aunque esté a 300 studs")
	end)

	t.test("el impulso del editor lanza y aterriza en lo que haya", function()
		local level = nivel({
			pieza({ 0, -1, 0 }, { 10, 2, 10 }, { Start = true }, nil, -90),
			pieza({ 15, -1, 0 }, { 40, 2, 14 }, { Floor = true }),
			-- La plataforma de llegada, a 20 studs de alto y al otro lado.
			pieza({ 70, 19, 0 }, { 60, 2, 14 }, { Floor = true }),
			pieza({ 30, 1, 0 }, { 4, 3, 10 }, { Jump = true, Rise = 45 }),
		})
		local world = World.forRun(level, level.dataId)
		t.eq(#world.jumps, 1, "el impulso llegó con su caja")
		t.eq(world.jumps[1].rise, 45)
		-- Salta en el segundo 2, sube hasta 45 y aterriza sobre los 3,5. Con 5
		-- basta: si se dejara correr más, llegaría al final de la plataforma
		-- alta y se caería por el otro lado (que también es correcto, pero no
		-- es lo que esta prueba mide).
		local s = Run.play(world, nil, 5)
		t.no(s.over, "cruzó sin morir")
		t.near(s.y, 20, Run.REACH, "y se quedó ENCIMA de la plataforma alta")
	end)
end
