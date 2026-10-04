--[[
	Pasar un nivel del modelo viejo al nuevo (Convert).

	La prueba que de verdad importa aquí es la última: coger un nivel viejo,
	convertirlo, y COMPROBAR QUE SE PUEDE JUGAR con la simulación nueva
	tocando en los mismos segundos en los que estaban sus giros. Si eso pasa,
	la conversión conserva el nivel; si no, lo rompe.
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Convert = require(Modules:WaitForChild("Convert"))
local Run = require(Modules:WaitForChild("Run"))
local World = require(Modules:WaitForChild("World"))

local n = 0
local function viejo(turns, spins, objects)
	n += 1
	return {
		version = 1,
		meta = { name = "Viejo", theme = "bosque", bpm = 120, studsPerBeat = 7, firstBeatOffset = 0 },
		turns = turns,
		spins = spins,
		objects = objects or {},
	}
end

-- El nivel convertido, montado como lo monta el juego para poder correrlo.
local function mundo(data)
	n += 1
	local level = {
		bpm = data.meta.bpm, studsPerBeat = data.meta.studsPerBeat, turns = {},
		dataId = "__spec_conv_" .. n .. "_" .. tostring(os.clock()),
		scene = { version = 1, meta = { updated = os.clock() + n }, turns = {}, objects = data.objects },
	}
	return World.forRun(level, level.dataId)
end

local function cuantos(objects, attr)
	local k = 0
	for _, obj in ipairs(objects) do
		if obj.a and obj.a[attr] ~= nil then
			k += 1
		end
	end
	return k
end

return function(t)
	t.test("la ruta se vuelve suelo: una losa por tramo, mas la cola", function()
		local nuevo, info = Convert.route(viejo({ 1, 2, 3 }))
		t.eq(info.slabs, 4, "tres tramos y la cola")
		t.eq(cuantos(nuevo.objects, "Floor"), 4)
		t.eq(#nuevo.turns, 0, "y el nivel ya no tiene lista de giros")
		t.no(nuevo.spins)
	end)

	t.test("pone marca de inicio y marca de final", function()
		local nuevo = Convert.route(viejo({ 1, 2 }))
		t.eq(cuantos(nuevo.objects, "Start"), 1)
		t.eq(cuantos(nuevo.objects, "Finish"), 1)
	end)

	--[[
		Lo que hace que la conversión no llene el nivel de triggers: en el
		modelo nuevo el toque alterna lado, igual que hacía el viejo sin lados
		a medida. Así que un nivel normal no necesita NINGUNO.
	]]
	t.test("un nivel normal no necesita ni un trigger de giro", function()
		local _, info = Convert.route(viejo({ 1, 2, 3, 4, 5 }))
		t.eq(info.triggers, 0, "la alternancia del toque ya lo reproduce")
	end)

	t.test("solo los giros 'al mismo lado' llevan trigger", function()
		-- Sin lados: 1, -1, 1, -1. Con el tercero puesto a -1, ese difiere.
		local _, info = Convert.route(viejo({ 1, 2, 3, 4 }, { 1, -1, -1, -1 }))
		t.eq(info.triggers, 1, "solo el que la alternancia no puede dar")
		local nuevo = Convert.route(viejo({ 1, 2, 3, 4 }, { 1, -1, -1, -1 }))
		t.eq(cuantos(nuevo.objects, "TurnHere"), 1)
	end)

	t.test("lo que ya tenía el nivel se queda", function()
		local adorno = { t = "part", shape = "Block", p = { 5, 1, 5 }, r = { 0, 0, 0 },
			s = { 2, 2, 2 }, c = { 1, 2, 3 }, m = "SmoothPlastic", tr = 0 }
		local nuevo = Convert.route(viejo({ 1 }, nil, { adorno }))
		t.eq(nuevo.objects[1].p[1], 5, "el decorado sigue ahí, y primero")
	end)

	t.test("la marca de inicio mira hacia donde salía la línea", function()
		-- La ruta arranca siempre hacia +X, y mirar a +X es yaw -90.
		local nuevo = Convert.route(viejo({ 1 }))
		for _, obj in ipairs(nuevo.objects) do
			if obj.a and obj.a.Start then
				t.eq(obj.r[2], -90)
			end
		end
		t.eq(Convert.yawFor(Vector3.new(1, 0, 0)), -90)
		t.eq(Convert.yawFor(Vector3.new(0, 0, 1)), 180)
		t.eq(Convert.yawFor(Vector3.new(0, 0, -1)), 0)
		t.eq(Convert.yawFor(Vector3.new(-1, 0, 0)), 90)
	end)

	----------------------------------------------------------------
	-- La prueba de verdad
	----------------------------------------------------------------

	--[[
		UN NIVEL VIEJO CONVERTIDO SE PUEDE JUGAR. Se toca en los mismos
		segundos en los que estaban sus giros, y la línea tiene que recorrer el
		pasillo convertido y llegar a la meta sin caerse.

		A 120 bpm y 7 studs por beat la línea va a 14 studs/s, y los giros del
		nivel caen en 1, 2, 3 y 4 segundos.
	]]
	t.test("un nivel viejo, convertido, se juega tocando en sus mismos segundos", function()
		local turns = { 1, 2, 3, 4 }
		local nuevo = Convert.route(viejo(turns))
		local world = mundo(nuevo)
		t.ok(#world.floors >= 5, "tiene suelo")
		t.ok(world.start, "y salida")
		t.ok(world.finish, "y meta")

		local s = Run.play(world, turns, 12)
		t.eq(s.over, "meta", "tocando donde estaban sus giros, se llega al final")
		t.eq(s.turns, #turns, "y se giró una vez por cada giro del nivel viejo")
	end)

	t.test("y si no se toca, se cae: el pasillo es de verdad, no una guia", function()
		local nuevo = Convert.route(viejo({ 1, 2, 3 }))
		local s = Run.play(mundo(nuevo), nil, 12)
		t.eq(s.over, "caida", "sin girar se sale del pasillo y se cae")
	end)
end
