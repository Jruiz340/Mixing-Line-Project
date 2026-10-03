--[[
	El Revisor (Review): lo que está mal o es sospechoso en un nivel.

	Lo que estas pruebas protegen es el contrato del Revisor: que lo que
	impide jugar sale como "error", que lo discutible sale como "warn", y
	sobre todo que su veredicto es el DEL JUEZ. Si un día el Revisor dijera
	"pasa" y el servidor dijera "no pasa", el editor estaría mintiendo a
	quien construye, que es lo peor que puede hacer una herramienta.
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local LevelData = require(Modules:WaitForChild("LevelData"))
local Review = require(Modules:WaitForChild("Review"))

--[[
	Una pieza como las que escribe el editor. Tiene que estar COMPLETA: el
	Revisor hace correr el nivel por el juez de verdad, y el juez construye
	las piezas (LevelData.buildPart), que da por hecho que están todos los
	campos. Una pieza a medias no prueba el Revisor, prueba el pcall.
]]
local function pieza(x, y, z, sx, sy, sz, attrs)
	return {
		t = "part", shape = "Block",
		p = { x, y, z }, r = { 0, 0, 0 }, s = { sx, sy, sz },
		c = { 200, 200, 200 }, m = "SmoothPlastic", tr = 0,
		a = attrs,
	}
end

-- Un nivel de pasillo normal, con su canción y giros de sobra para durar.
local function nivel(extra)
	local turns = {}
	for i = 1, 40 do
		turns[i] = i * 0.8
	end
	local data = {
		meta = {
			name = "Prueba", theme = "bosque", audioId = "rbxassetid://123",
			bpm = 120, firstBeatOffset = 0, studsPerBeat = 7,
		},
		turns = turns,
		objects = {},
	}
	for key, value in pairs(extra or {}) do
		if key == "meta" then
			for k, v in pairs(value) do
				data.meta[k] = v
			end
		else
			data[key] = value
		end
	end
	return data
end

local function buscar(problems, kind, trozo)
	for _, p in ipairs(problems) do
		if p.kind == kind and p.text:lower():find(trozo:lower(), 1, true) then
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

return function(t)
	t.test("un nivel de pasillo normal pasa sin errores", function()
		local problems = Review.check(nivel(), "prueba")
		t.eq(cuantos(problems, "error"), 0, "nada le impide jugarse")
		t.ok(buscar(problems, "info", "partes"), "siempre dice cuántas partes lleva")
		t.eq(Review.blocking(problems), 0)
	end)

	t.test("sin giros no hay nivel, y lo dice como error", function()
		local problems = Review.check(nivel({ turns = {} }), "prueba")
		t.ok(buscar(problems, "error", "giro"), "un nivel sin giros es una recta")
		t.ok(Review.blocking(problems) > 0)
	end)

	t.test("sin canción es aviso, no error: se puede construir antes de elegirla", function()
		local problems = Review.check(nivel({ meta = { audioId = "" } }), "prueba")
		t.ok(buscar(problems, "warn", "canción"))
		t.eq(cuantos(problems, "error"), 0, "no te frena: la canción puede llegar después")
	end)

	t.test("giros encimados: aviso con el segundo para ir ahí", function()
		local problems = Review.check(nivel({ turns = { 1, 1.05, 2, 3, 4, 5, 6, 7, 8, 9, 10,
			11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22 } }), "prueba")
		local p = buscar(problems, "warn", "redoble")
		t.ok(p, "avisa de los giros imposibles de tocar")
		t.ok(p.at and p.at > 0, "y dice en qué segundo, para llevarte ahí")
	end)

	t.test("un nivel corto se avisa", function()
		local problems = Review.check(nivel({ turns = { 1, 2, 3 } }), "prueba")
		t.ok(buscar(problems, "warn", "dura"))
	end)

	--[[
		EL PRESUPUESTO DE PARTES. El fallo que esto evita es el peor de
		todos: pasarse del tope y que `LevelData.sanitize` tire en silencio
		las partes que sobran, o sea, perder trabajo al guardar.
	]]
	t.test("contar partes: los modelos cuentan por sus partes, no por uno", function()
		local objects = {
			pieza(0, 0, 0, 4, 1, 4),
			{ t = "model", parts = { pieza(0, 0, 0, 1, 1, 1), pieza(1, 0, 0, 1, 1, 1), pieza(2, 0, 0, 1, 1, 1) } },
		}
		local parts, count = Review.count({ objects = objects })
		t.eq(parts, 4, "una pieza suelta más tres de un modelo")
		t.eq(count, 2, "pero son dos objetos")
	end)

	-- Un modelo con `n` partes, todas lejos del camino: lo que se prueba es
	-- la cuenta, no el juez.
	local function monton(n)
		local parts = {}
		for i = 1, n do
			parts[i] = pieza(-400 - i, 0, -400, 1, 1, 1)
		end
		return { { t = "model", parts = parts } }
	end

	t.test("pasarse del tope de partes es ERROR, y dice cuántas sobran", function()
		local problems = Review.check(nivel({ objects = monton(LevelData.MAX_PARTS + 25) }), "tope")
		local p = buscar(problems, "error", "AL GUARDAR")
		t.ok(p, "avisa de que guardar costaría trabajo")
		t.ok(p.text:find("25", 1, true), "y de cuántas sobran")
	end)

	t.test("cerca del tope es aviso, no error", function()
		local problems = Review.check(nivel({ objects = monton(math.floor(LevelData.MAX_PARTS * 0.9)) }), "casi")
		t.eq(cuantos(problems, "error"), 0, "todavía cabe")
		t.ok(buscar(problems, "warn", "margen"))
	end)

	--[[
		MAPA LIBRE. Aqui el camino no da suelo, asi que un nivel sin piezas
		de suelo es imposible, y el Revisor tiene que decirlo señalando el
		arranque y no con un "se salio del terreno" que no ayuda.
	]]
	t.test("mapa libre sin suelo: error en el arranque, con su sitio", function()
		local problems = Review.check(nivel({ meta = { freeform = true } }), "prueba")
		local p = buscar(problems, "error", "INICIO")
		t.ok(p, "dice que la línea se cae al empezar")
		t.eq(p.at, 0, "y te lleva al segundo 0")
		t.ok(p.where, "y al sitio")
	end)

	--[[
		El nucleo: el veredicto es el del juez. Una pieza marcada "Sólido"
		encima del camino hace el nivel imposible, y el Revisor lo tiene que
		cazar SIN tener ninguna regla propia sobre solidos: lo caza porque
		hace correr la ruta por World.check.
	]]
	t.test("una pieza sólida encima del camino: imposible, con el segundo", function()
		local limpio = Review.check(nivel(), "solido-no")
		t.eq(cuantos(limpio, "error"), 0, "antes de poner nada, se puede jugar")

		--[[
			La ruta arranca en el origen hacia +X y dobla a los 0,8 s. A 14
			studs por segundo, el primer tramo llega a x = 11,2: el bloque va
			en medio de ÉSE. (Poner el bloque a x = 40 no probaba nada: con
			giros cada 0,8 s el camino zigzaguea y nunca pasa por allí.)
		]]
		local data = nivel({ objects = { pieza(6, 3, 0, 6, 6, 6, { Solid = true }) } })
		local problems = Review.check(data, "solido-si")
		local p = buscar(problems, "error", "imposible")
		t.ok(p, "la propia ruta no llega al final")
		t.ok(p.text:lower():find("choca", 1, true), "y dice que choca, no que se cae")
		t.ok(p.at and p.at > 0, "con el segundo en que pasa")
	end)

	--[[
		El impulso que cae al vacío: el jugador hace todo bien y se cae
		igual, que es el peor sitio donde puede fallar un nivel. Pasa cuando
		se pone la plataforma y se olvida decirle al impulso a qué altura cae.
	]]
	t.test("impulso que cae al vacío: error con el segundo y el sitio", function()
		local data = nivel({ objects = { pieza(6, 1, 0, 3, 1, 3, { Jump = true, Height = 26, Span = 0.6, Land = 40 }) } })
		local problems = Review.check(data, "impulso-vacio")
		local p = buscar(problems, "error", "cae al")
		t.ok(p, "avisa de que a esa altura no hay nada donde caer")
		t.ok(p.at and p.at > 0, "con el segundo")
		t.ok(p.where, "y con el sitio")
	end)

	--[[
		LA RUTA QUE DIBUJAS Y LA QUE SIGUE LA LINEA. Desde que el lado del giro
		lo decide el suelo, si marcas un giro a un lado y el terreno solo tiene
		suelo en el otro, manda el terreno. Eso es lo que da libertad, pero
		callado es una trampa: colocas diamantes y animaciones sobre una ruta
		que nadie va a pisar.
	]]
	t.test("avisa si el terreno manda al otro lado del giro que marcaste", function()
		local suelo = function(p, s)
			return {
				t = "part", shape = "Block", p = p, r = { 0, 0, 0 }, s = s,
				c = { 170, 170, 170 }, m = "SmoothPlastic", tr = 0, a = { Floor = true },
			}
		end
		-- Tronco hacia +X por z = 0, y un ramal colgando hacia -Z en x = 14.
		-- Con alternancia, el giro del segundo 1 (x = 14) querria ir a +Z,
		-- donde no hay nada: el terreno lo manda a -Z.
		local data = {
			meta = {
				name = "Dos rutas", theme = "bosque", audioId = "rbxassetid://1",
				bpm = 120, firstBeatOffset = 0, studsPerBeat = 7, freeform = true,
			},
			turns = { 1, 2 },
			objects = { suelo({ 10, -1, 0 }, { 44, 2, 10 }), suelo({ 14, -1, -35 }, { 10, 2, 60 }) },
		}
		local problems = Review.check(data, "desvio")
		t.ok(buscar(problems, "warn", "manda al OTRO lado"), "lo dice, sin prohibirlo")
	end)

	t.test("el resumen dice de una lo que hay", function()
		local limpio = select(1, Review.summary(Review.check(nivel(), "prueba")))
		t.ok(limpio:lower():find("limpio", 1, true) or limpio:lower():find("aviso", 1, true),
			"o está limpio, o tiene avisos")
		local roto = select(1, Review.summary({ { kind = "error", text = "x" } }))
		t.ok(roto:find("1", 1, true), "con errores, cuenta cuántos")
	end)
end
