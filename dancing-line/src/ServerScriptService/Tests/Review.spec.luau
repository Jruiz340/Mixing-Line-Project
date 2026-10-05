--[[
	El Revisor (Review): lo que está mal o es sospechoso en un nivel.

	Lo que estas pruebas protegen es el contrato: lo que impide jugar sale
	como "error", lo discutible como "warn", y mira el nivel con los mismos
	ojos que el juez (World.forRun), así que no puede opinar distinto de lo
	que pasará jugando.
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local LevelData = require(Modules:WaitForChild("LevelData"))
local Review = require(Modules:WaitForChild("Review"))

-- Una pieza como las que escribe el editor (completa: el juez la construye).
local function pieza(x, y, z, sx, sy, sz, attrs, yaw)
	return {
		t = "part", shape = "Block",
		p = { x, y, z }, r = { 0, yaw or 0, 0 }, s = { sx, sy, sz },
		c = { 200, 200, 200 }, m = "SmoothPlastic", tr = 0,
		a = attrs,
	}
end

-- Un nivel que se puede jugar: suelo, salida hacia +X encima y meta al final.
local function nivel(extra, objetos)
	local objects = objetos or {
		pieza(50, -1, 0, 120, 2, 12, { Floor = true }),
		pieza(0, 0.5, 0, 4, 1, 4, { Start = true }, -90),
		pieza(100, 1, 0, 6, 2, 6, { Finish = true }),
	}
	local data = {
		meta = {
			name = "Prueba", theme = "bosque", audioId = "rbxassetid://123",
			bpm = 120, firstBeatOffset = 0, studsPerBeat = 7,
		},
		turns = {},
		objects = objects,
	}
	for key, value in pairs(extra or {}) do
		data.meta[key] = value
	end
	return data
end

local function buscar(problems, kind, trozo)
	for _, p in ipairs(problems) do
		if p.kind == kind and p.text:find(trozo, 1, true) then
			return p
		end
	end
	return nil
end

local function cuantos(problems, kind)
	local n = 0
	for _, p in ipairs(problems) do
		if p.kind == kind then
			n += 1
		end
	end
	return n
end

local n = 0
local function id()
	n += 1
	return "__review_" .. n
end

return function(t)
	t.test("un nivel completo pasa sin errores", function()
		local problems = Review.check(nivel(), id())
		t.eq(cuantos(problems, "error"), 0, "nada le impide jugarse")
		t.ok(buscar(problems, "info", "partes"), "siempre dice cuántas partes lleva")
		t.eq(Review.blocking(problems), 0)
	end)

	t.test("sin marca de inicio: error", function()
		local problems = Review.check(nivel(nil, {
			pieza(50, -1, 0, 120, 2, 12, { Floor = true }),
			pieza(100, 1, 0, 6, 2, 6, { Finish = true }),
		}), id())
		t.ok(buscar(problems, "error", "INICIO"))
	end)

	t.test("dos marcas de inicio: error", function()
		local problems = Review.check(nivel(nil, {
			pieza(50, -1, 0, 120, 2, 12, { Floor = true }),
			pieza(0, 0.5, 0, 4, 1, 4, { Start = true }),
			pieza(20, 0.5, 0, 4, 1, 4, { Start = true }),
			pieza(100, 1, 0, 6, 2, 6, { Finish = true }),
		}), id())
		t.ok(buscar(problems, "error", "2 marcas de INICIO"))
	end)

	t.test("inicio sin suelo debajo: error, con su sitio", function()
		local problems = Review.check(nivel(nil, {
			pieza(80, -1, 0, 40, 2, 12, { Floor = true }),
			pieza(0, 0.5, 0, 4, 1, 4, { Start = true }),
			pieza(100, 1, 0, 6, 2, 6, { Finish = true }),
		}), id())
		local p = buscar(problems, "error", "se cae nada más salir")
		t.ok(p)
		t.ok(p.where, "y lleva la cámara ahí")
	end)

	t.test("sin meta: error", function()
		local problems = Review.check(nivel(nil, {
			pieza(50, -1, 0, 120, 2, 12, { Floor = true }),
			pieza(0, 0.5, 0, 4, 1, 4, { Start = true }),
		}), id())
		t.ok(buscar(problems, "error", "Falta la META"))
	end)

	t.test("una meta en el aire no se puede ganar: error", function()
		local problems = Review.check(nivel(nil, {
			pieza(50, -1, 0, 120, 2, 12, { Floor = true }),
			pieza(0, 0.5, 0, 4, 1, 4, { Start = true }),
			pieza(100, 40, 0, 6, 2, 6, { Finish = true }),
		}), id())
		t.ok(buscar(problems, "error", "en el aire"))
	end)

	t.test("sin canción no se puede jugar: error", function()
		local problems = Review.check(nivel({ audioId = "" }), id())
		t.ok(buscar(problems, "error", "Sin canción"))
	end)

	t.test("un giro en el aire no hace nada: aviso", function()
		local objects = {
			pieza(50, -1, 0, 120, 2, 12, { Floor = true }),
			pieza(0, 0.5, 0, 4, 1, 4, { Start = true }),
			pieza(100, 1, 0, 6, 2, 6, { Finish = true }),
			pieza(40, 30, 0, 3, 1, 3, { TurnHere = 1 }),
		}
		local problems = Review.check(nivel(nil, objects), id())
		t.ok(buscar(problems, "warn", "giro en el aire"))
		t.eq(cuantos(problems, "error"), 0, "es un aviso, no frena nada")
	end)

	t.test("sin verificar: aviso; verificado: lo dice", function()
		local problems = Review.check(nivel(), id())
		t.ok(buscar(problems, "warn", "Sin verificar"))
		local data = nivel({ updated = 5, verifiedAt = 5, length = 12.5 })
		local verified = Review.check(data, id())
		t.ok(buscar(verified, "info", "12.5 s"), "con lo que tardó")
		t.no(buscar(verified, "warn", "Sin verificar"))
	end)

	--[[
		EL PRESUPUESTO DE PARTES. Pasarse no se puede guardar (ver
		Actions.save): el Revisor tiene que decirlo con cuántas sobran.
	]]
	t.test("contar partes: los modelos cuentan por sus partes, no por uno", function()
		local objects = {
			pieza(0, 0, 0, 4, 1, 4),
			{ t = "model", parts = { pieza(0, 0, 0, 1, 1, 1), pieza(1, 0, 0, 1, 1, 1), pieza(2, 0, 0, 1, 1, 1) } },
		}
		local parts, count = Review.count({ objects = objects })
		t.eq(parts, 4)
		t.eq(count, 2)
	end)

	t.test("pasarse del tope de partes es error, y dice cuántas sobran", function()
		local parts = {}
		for i = 1, LevelData.MAX_PARTS + 25 do
			parts[i] = pieza(-400 - i, 0, -400, 1, 1, 1)
		end
		local data = nivel()
		table.insert(data.objects, { t = "model", parts = parts })
		local p = buscar(Review.check(data, id()), "error", "NO SE PUEDE GUARDAR")
		t.ok(p)
		-- Las 25 de mas y las 3 del nivel de prueba (suelo, inicio, meta).
		local sobran = Review.count(data) - LevelData.MAX_PARTS
		t.eq(sobran, 28)
		t.ok(p.text:find(tostring(sobran), 1, true), "y cuántas sobran")
	end)

	t.test("el resumen dice de una lo que hay", function()
		local roto = select(1, Review.summary({ { kind = "error", text = "x" } }))
		t.ok(roto:find("1", 1, true))
		local limpio = select(1, Review.summary({ { kind = "info", text = "x" } }))
		t.ok(limpio:find("limpio", 1, true))
	end)
end
