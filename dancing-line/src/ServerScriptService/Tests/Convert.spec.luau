--[[
	Leer los niveles del modelo viejo (Convert).

	La prueba que de verdad importa es la de "se juega": coger un nivel viejo,
	convertirlo, y COMPROBAR QUE SE PUEDE JUGAR con la simulación nueva tocando
	en los mismos segundos en los que estaban sus giros. Si eso pasa, la
	conversión conserva el nivel; si no, lo rompe.
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Convert = require(Modules:WaitForChild("Convert"))
local Run = require(Modules:WaitForChild("Run"))
local World = require(Modules:WaitForChild("World"))

local n = 0
local function viejo(turns, spins, objects)
	return {
		version = 1,
		meta = { name = "Viejo", theme = "bosque", bpm = 120, studsPerBeat = 7, firstBeatOffset = 0 },
		turns = turns,
		spins = spins,
		objects = objects or {},
	}
end

-- Los datos convertidos, montados como los monta el juego para correrlos.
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
	t.test("la ruta se vuelve suelo: una losa por tramo, más la cola", function()
		local nuevo, info = Convert.data(viejo({ 1, 2, 3 }))
		t.eq(info.slabs, 4, "tres tramos y la cola")
		t.eq(cuantos(nuevo.objects, "Floor"), 4)
		t.eq(#nuevo.turns, 0, "y el nivel ya no tiene lista de giros")
		t.no(nuevo.spins)
	end)

	t.test("pone marca de inicio y marca de final", function()
		local nuevo = Convert.data(viejo({ 1, 2 }))
		t.eq(cuantos(nuevo.objects, "Start"), 1)
		t.eq(cuantos(nuevo.objects, "Finish"), 1)
	end)

	t.test("lo que duraba queda apuntado (para el porcentaje)", function()
		local nuevo = Convert.data(viejo({ 1, 2, 3 }))
		t.near(nuevo.meta.length, 3 + Convert.TAIL_SECONDS, 0.01)
	end)

	--[[
		Lo que hace que la conversión no llene el nivel de triggers: en el
		modelo nuevo el toque alterna lado, igual que hacía el viejo sin lados
		a medida. Así que un nivel normal no necesita NINGUNO.
	]]
	t.test("un nivel normal no necesita ni un trigger de giro", function()
		local _, info = Convert.data(viejo({ 1, 2, 3, 4, 5 }))
		t.eq(info.triggers, 0, "la alternancia del toque ya lo reproduce")
	end)

	t.test("solo los giros 'al mismo lado que el anterior' llevan trigger", function()
		-- 1, -1, -1, 1: el tercero repite el lado del segundo. El cuarto
		-- vuelve a alternar respecto del tercero, así que lo hace el jugador.
		local nuevo, info = Convert.data(viejo({ 1, 2, 3, 4 }, { 1, -1, -1, 1 }))
		t.eq(info.triggers, 1, "solo el que repite lado")
		t.eq(cuantos(nuevo.objects, "TurnHere"), 1)
		t.eq(table.concat(info.taps, ","), "1,2,4", "y el jugador toca en los demás")
		-- Tres seguidos al mismo lado: dos triggers.
		local _, otra = Convert.data(viejo({ 1, 2, 3, 4 }, { 1, -1, -1, -1 }))
		t.eq(otra.triggers, 2)
	end)

	t.test("lo que ya tenía el nivel se queda", function()
		local adorno = { t = "part", shape = "Block", p = { 5, 1, 5 }, r = { 0, 0, 0 },
			s = { 2, 2, 2 }, c = { 1, 2, 3 }, m = "SmoothPlastic", tr = 0 }
		local nuevo = Convert.data(viejo({ 1 }, nil, { adorno }))
		t.eq(nuevo.objects[1].p[1], 5, "el decorado sigue ahí, y primero")
	end)

	t.test("la marca de inicio mira hacia donde salía la línea", function()
		-- La ruta arranca siempre hacia +X, y mirar a +X es yaw -90.
		local nuevo = Convert.data(viejo({ 1 }))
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
	-- Lo que se recoge
	----------------------------------------------------------------

	t.test("los diez diamantes automáticos pasan a ser piezas", function()
		local nuevo = Convert.data(viejo({ 1, 2, 3, 4, 5, 6 }))
		t.eq(cuantos(nuevo.objects, "Diamond"), Convert.DIAMONDS)
	end)

	t.test("un diamante puesto a mano sustituye a un automático, no se suma", function()
		local mano = { t = "part", shape = "Block", p = { 7, 3, 0 }, r = { 0, 0, 0 }, s = { 1.6, 1.6, 1.6 },
			c = { 1, 2, 3 }, m = "Neon", tr = 0, a = { Diamond = true } }
		local nuevo = Convert.data(viejo({ 1, 2, 3, 4, 5, 6 }, nil, { mano }))
		t.eq(cuantos(nuevo.objects, "Diamond"), Convert.DIAMONDS, "siguen siendo diez en total")
	end)

	t.test("sin cajas checkpoint, los tres automáticos pasan a ser piezas", function()
		local nuevo = Convert.data(viejo({ 1, 2, 3, 4, 5, 6 }))
		t.eq(cuantos(nuevo.objects, "Checkpoint"), #Convert.AUTO_CHECKPOINTS)
	end)

	t.test("un nivel de archivo: coronas y cajas por segundo pasan a piezas", function()
		local archivo = {
			name = "Archivo", theme = "bosque", bpm = 120, studsPerBeat = 7,
			turns = { 1, 2, 3, 4 }, crownTimes = { 1.5, 2.5 }, checkpointTimes = { 3.5 },
			hints = { { t = 0.5, dur = 1, text = "hola" } },
		}
		local nivel = Convert.level(archivo)
		t.ok(nivel.scene, "ahora tiene escenario")
		t.eq(#nivel.turns, 0, "y no ruta")
		t.eq(cuantos(nivel.scene.objects, "Crown"), 2)
		t.eq(cuantos(nivel.scene.objects, "Checkpoint"), 1, "las suyas, no las automáticas")
		t.eq(nivel.hints[1].text, "hola", "los textos se conservan")
		t.eq(Convert.level(archivo), nivel, "convertir dos veces da el mismo (se guarda)")
	end)

	t.test("un nivel que ya es nuevo no se toca", function()
		local nuevo = { bpm = 120, studsPerBeat = 7, turns = {}, scene = Convert.data(viejo({ 1, 2 })) }
		t.eq(Convert.level(nuevo), nuevo)
		t.no(Convert.isOldData(nuevo.scene), "tiene marca de inicio: es nuevo")
		t.no(Convert.isOldData({ meta = {}, turns = {}, objects = {} }), "uno recién creado tampoco es viejo")
	end)

	----------------------------------------------------------------
	-- La prueba de verdad
	----------------------------------------------------------------

	--[[
		UN NIVEL VIEJO CONVERTIDO SE PUEDE JUGAR. Se toca en los mismos
		segundos en los que estaban sus giros, y la línea tiene que recorrer el
		pasillo convertido, recoger sus diamantes y llegar a la meta.

		A 120 bpm y 7 studs por beat la línea va a 14 studs/s, y los giros del
		nivel caen en 1, 2, 3 y 4 segundos.
	]]
	t.test("un nivel viejo, convertido, se juega tocando en sus mismos segundos", function()
		local turns = { 1, 2, 3, 4 }
		local nuevo = Convert.data(viejo(turns))
		local world = mundo(nuevo)
		t.ok(#world.floors >= 5, "tiene suelo")
		t.eq(world.starts, 1, "una salida")
		t.eq(#world.finishes, 1, "y meta")

		local s = Run.play(world, turns, 12)
		t.eq(s.over, "meta", "tocando donde estaban sus giros, se llega al final")
		t.eq(s.turns, #turns, "y se giró una vez por cada giro del nivel viejo")
		local cogidos = 0
		for _ in pairs(s.got.diamonds) do
			cogidos += 1
		end
		t.eq(cogidos, Convert.DIAMONDS, "y recogiendo los diez diamantes, como antes")
	end)

	t.test("y si no se toca, se cae: el pasillo es de verdad, no una guía", function()
		local nuevo = Convert.data(viejo({ 1, 2, 3 }))
		local s = Run.play(mundo(nuevo), nil, 12)
		t.eq(s.over, "caida", "sin girar se sale del pasillo y se cae")
	end)

	t.test("con lados a medida, también se juega", function()
		local turns, spins = { 1, 2, 3, 4, 5 }, { 1, -1, -1, -1, 1 }
		local nuevo, info = Convert.data(viejo(turns, spins))
		local s = Run.play(mundo(nuevo), info.taps, 14)
		t.eq(s.over, "meta", "el trigger hace los giros que repiten lado, y el jugador los demás")
		t.eq(s.turns, #turns, "y salen todos los giros del nivel viejo")
	end)
end
