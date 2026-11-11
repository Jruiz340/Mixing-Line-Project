--[[
	La simulación de una corrida (Run): el corazón del juego nuevo.

	Un nivel ya no es una lista de tiempos de giro: es un sitio donde empiezas,
	un sitio donde acabas, suelo y cosas que te empujan. Aquí se comprueban
	TODAS las reglas, porque esto es lo que decide si vives, y lo corren igual
	el jugador, el editor y el juez del servidor.
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Run = require(Modules:WaitForChild("Run"))

-- Una losa de suelo con su cara de arriba en `y`.
local function losa(x0, x1, z0, z1, y)
	return { x0 = x0, x1 = x1, z0 = z0, z1 = z1, y = y or 0, y0 = (y or 0) - 2 }
end

-- Un nivel mínimo: una pista recta de 200 studs hacia +X por z = 0.
local function pista(extra)
	local world = {
		start = { x = 0, z = 0, dir = Vector3.new(1, 0, 0) },
		speed = 20,
		floors = { losa(-10, 200, -10, 10, 0) },
		solids = {},
		deathY = -40,
	}
	for key, value in pairs(extra or {}) do
		world[key] = value
	end
	return world
end

return function(t)
	----------------------------------------------------------------
	-- Avanzar y girar
	----------------------------------------------------------------

	t.test("avanza recta a su velocidad", function()
		local s = Run.play(pista(), nil, 2)
		t.near(s.pos.X, 40, 0.5, "20 studs por segundo, dos segundos")
		t.near(s.pos.Z, 0, 1e-6)
		t.no(s.over, "sobre la pista no le pasa nada")
	end)

	t.test("tocar gira 90 grados, y alterna de lado", function()
		local world = pista({ floors = { losa(-40, 200, -200, 200, 0) } })
		local s = Run.new(world)
		t.eq(s.dir, Vector3.new(1, 0, 0))
		Run.tap(s)
		t.eq(s.dir, Vector3.new(0, 0, 1), "el primer giro va a un lado")
		Run.tap(s)
		t.eq(s.dir, Vector3.new(1, 0, 0), "el segundo al otro: vuelve al eje")
		Run.tap(s)
		t.eq(s.dir, Vector3.new(0, 0, 1), "y así: la línea va y viene entre dos ejes")
	end)

	t.test("tocar mas veces dibuja el zigzag del original", function()
		local world = pista({ floors = { losa(-40, 400, -400, 400, 0) } })
		local s = Run.new(world)
		Run.advance(s, 4, { 1, 2, 3 })
		-- 20 st/s: un segundo hacia +X, uno hacia +Z, uno hacia +X, uno +Z.
		t.near(s.pos.X, 40, 0.5)
		t.near(s.pos.Z, 40, 0.5)
	end)

	----------------------------------------------------------------
	-- Caer, que es lo que antes mataba
	----------------------------------------------------------------

	t.test("al acabarse el suelo NO se muere: se cae", function()
		-- La pista acaba en x = 50 y no hay nada más. A 20 st/s, el borde se
		-- pasa en el segundo 2,5.
		local s = Run.new(pista({ floors = { losa(-10, 50, -10, 10, 0) } }))
		Run.advance(s, 3, nil)
		t.ok(s.air, "está en el aire")
		t.ok(s.y < 0, "y bajando")
		t.ok(s.pos.X > 50, "habiendo pasado el borde con su velocidad")
	end)

	t.test("cayendo se cruza un hueco y se aterriza al otro lado", function()
		--[[
			Pista hasta x = 50, hueco, y otra losa a la MISMA altura desde
			x = 62. A 20 studs/s, caer 12 studs cuesta 0,44 s y en ese rato se
			cruzan 8,9 studs... así que un hueco de 12 no se cruza a ras: hace
			falta que la losa de enfrente esté mas abajo. Eso es exactamente la
			física que se quería: los huecos se cruzan según tu velocidad.
		]]
		local world = pista({
			floors = { losa(-10, 50, -10, 10, 0), losa(56, 200, -10, 10, -6) },
		})
		local s = Run.play(world, nil, 6)
		t.no(s.over, "no se murió")
		t.no(s.air, "aterrizó")
		t.near(s.y, -6, Run.REACH, "en la losa de abajo")
		t.ok(s.pos.X > 60, "y siguió desde ahí")
	end)

	t.test("si abajo no hay nada, la caida se acaba", function()
		local s = Run.play(pista({ floors = { losa(-10, 50, -10, 10, 0) } }), nil, 10)
		t.eq(s.over, "caida", "se cayó del nivel")
	end)

	t.test("la caida no atraviesa una plataforma fina", function()
		--[[
			El fallo que tenia el impulso: cayendo rapido, un paso entero puede
			pasar de estar encima a estar debajo de una losa delgada, y el cubo
			seguia de largo. Aqui se cae de muy alto sobre una losa fina.
		]]
		local world = pista({
			floors = { losa(-10, 2, -10, 10, 300), losa(20, 200, -10, 10, 0) },
			deathY = -200,
		})
		-- Caer 300 studs cuesta 2,24 s; con 4 basta y no se llega al final de
		-- la losa de abajo (si se pasara, se caería del nivel y la prueba
		-- estaría midiendo otra cosa).
		local s = Run.play(world, nil, 4)
		t.no(s.over, "ni se cayó del nivel ni murió")
		t.near(s.y, 0, Run.REACH, "frenó encima de la losa fina")
	end)

	----------------------------------------------------------------
	-- Triggers
	----------------------------------------------------------------

	--[[
		EL GIRO DE TOQUE (lo pidió el dueño el 05/10/2026): no gira solo al
		pisarlo. Su caja dice el LADO: si el jugador toca estando dentro, el
		giro va a ese lado en vez de alternar.
	]]
	t.test("giro de toque: pisarlo sin tocar no gira", function()
		local world = pista({
			floors = { losa(-40, 400, -400, 400, 0) },
			turns = { { x0 = 18, x1 = 22, z0 = -4, z1 = 4, side = -1 } },
		})
		local s = Run.play(world, nil, 2)
		t.eq(s.turns, 0, "pasó por encima y siguió recta")
		t.eq(s.dir, Vector3.new(1, 0, 0))
	end)

	t.test("giro de toque: tocar dentro gira a su lado, repitiendo lado si quiere", function()
		local world = pista({
			floors = { losa(-40, 400, -400, 400, 0) },
			-- Dos cajas al MISMO lado: tocando en las dos, la linea da media
			-- vuelta. Con la alternancia sola esto es imposible.
			turns = {
				{ x0 = 18, x1 = 22, z0 = -4, z1 = 4, side = 1 },
				{ x0 = 18, x1 = 22, z0 = 18, z1 = 22, side = 1 },
			},
		})
		-- A 20 studs/s: en x = 20 al segundo 1; tras girar, en z = 20 al 2.
		local s = Run.play(world, { 1, 2 }, 3)
		t.eq(s.turns, 2, "los dos toques giraron")
		t.eq(s.dir, Vector3.new(-1, 0, 0), "media vuelta: va de vuelta")
	end)

	t.test("giro de toque: manda sobre la alternancia, y ésta sigue después", function()
		local world = pista({
			floors = { losa(-40, 400, -400, 400, 0) },
			turns = { { x0 = 18, x1 = 22, z0 = -4, z1 = 4, side = -1 } },
		})
		local libre = Run.new(pista({ floors = { losa(-40, 400, -400, 400, 0) } }))
		Run.advance(libre, 1.1, { 1 })
		local s = Run.new(world)
		Run.advance(s, 1.1, { 1 })
		t.eq(libre.dir, Vector3.new(0, 0, 1))
		t.eq(s.dir, -libre.dir, "dentro de la caja fue al otro lado del normal")
		t.eq(s.side, 1, "y el siguiente toque va al lado contrario del forzado")
	end)

	t.test("trigger de toque: cambia la velocidad", function()
		local world = pista({ boosts = { { x0 = 18, x1 = 22, z0 = -4, z1 = 4, speed = 60 } } })
		local s = Run.play(world, nil, 2)
		t.eq(s.speed, 60, "al pisarlo va mas rapido")
		t.ok(s.pos.X > 40, "y por tanto ha llegado mas lejos que sin el")
	end)

	t.test("trigger de momento: cambia la velocidad en su segundo", function()
		local world = pista({ times = { { t = 1, speed = 40 }, { t = 2, speed = 5 } } })
		local s = Run.new(world)
		Run.advance(s, 0.9, nil)
		t.eq(s.speed, 20, "antes del primero, la de salida")
		Run.advance(s, 1.5, nil)
		t.eq(s.speed, 40)
		Run.advance(s, 2.5, nil)
		t.eq(s.speed, 5, "y los cambios van en orden")
	end)

	t.test("giro de momento: tocar en su tramo gira a su lado; fuera, alterna", function()
		local floors = { losa(-40, 400, -400, 400, 0) }
		local world = pista({ floors = floors, turnTimes = { { t = 1, t1 = 1.5, side = -1 } } })
		local antes = Run.new(world)
		Run.advance(antes, 0.6, { 0.5 })
		t.eq(antes.dir, Vector3.new(0, 0, 1), "antes del tramo: el lado de siempre")
		local dentro = Run.new(world)
		Run.advance(dentro, 1.3, { 1.2 })
		t.eq(dentro.dir, Vector3.new(0, 0, -1), "en el tramo: el lado del giro")
		local despues = Run.new(world)
		Run.advance(despues, 1.7, { 1.6 })
		t.eq(despues.dir, Vector3.new(0, 0, 1), "pasado el tramo: otra vez el de siempre")
		local quieto = Run.play(world, nil, 2)
		t.eq(quieto.turns, 0, "sin tocar no gira nada")
	end)

	----------------------------------------------------------------
	-- Impulso: ya no hace falta decirle donde cae
	----------------------------------------------------------------

	t.test("impulso: lanza hacia arriba y aterriza en lo que haya", function()
		--[[
			Lo que el dueno reporto: el cubo atravesaba la plataforma puesta en
			el aire. Ahora no hay que decirle a que altura cae: sube, cae como
			una piedra y se para en lo primero que encuentra. La plataforma esta
			a 20 studs y el impulso sube 40.
		]]
		local world = pista({
			floors = { losa(-10, 30, -10, 10, 0), losa(40, 200, -10, 10, 20) },
			jumps = { { x0 = 18, x1 = 22, z0 = -4, z1 = 4, rise = 40 } },
		})
		local s = Run.play(world, nil, 8)
		t.no(s.over, "cruzó")
		t.near(s.y, 20, Run.REACH, "y se quedó ENCIMA de la plataforma")
	end)

	t.test("en el aire, tocar no hace nada", function()
		local world = pista({
			floors = { losa(-40, 400, -400, 400, 0) },
			jumps = { { x0 = 18, x1 = 22, z0 = -4, z1 = 4, rise = 40 } },
		})
		local s = Run.new(world)
		Run.advance(s, 1.2, nil)
		t.ok(s.air, "va volando")
		local antes = s.dir
		t.no(Run.tap(s), "el toque se ignora")
		t.eq(s.dir, antes, "y no cambia de sentido")
	end)

	----------------------------------------------------------------
	-- Morir y ganar
	----------------------------------------------------------------

	t.test("chocar con algo solido mata, pero volar por encima no", function()
		local pincho = { x0 = 38, x1 = 42, z0 = -4, z1 = 4, y = 3, y0 = 0 }
		t.eq(Run.play(pista({ solids = { pincho } }), nil, 4).over, "choque")

		-- Con un impulso antes, le pasa por encima.
		local world = pista({
			solids = { pincho },
			jumps = { { x0 = 18, x1 = 22, z0 = -4, z1 = 4, rise = 30 } },
		})
		local s = Run.play(world, nil, 6)
		t.no(s.over, "por encima del pincho no pasa nada")
	end)

	t.test("tocar la marca de FINAL es ganar", function()
		local world = pista({ finishes = { { x0 = 78, x1 = 82, z0 = -6, z1 = 6 } } })
		local s = Run.play(world, nil, 10)
		t.eq(s.over, "meta", "llegar al final gana")
		t.near(s.pos.X, 78, 1, "justo al entrar en la marca")
	end)

	t.test("sin llegar al final, la corrida sigue abierta", function()
		local world = pista({ finishes = { { x0 = 500, x1 = 510, z0 = -6, z1 = 6 } } })
		local s = Run.play(world, nil, 2)
		t.no(s.over, "ni ganó ni perdió: sigue")
	end)

	----------------------------------------------------------------
	-- Lo que hace que el juez no pueda mentir
	----------------------------------------------------------------

	--[[
		DOS CORRIDAS IGUALES DAN LO MISMO. Es la propiedad de la que depende
		todo: el servidor repite la corrida del jugador con sus toques y tiene
		que llegar al mismo sitio exacto. Si esto se rompe, el juego se puede
		hacer trampa o, peor, acusa a gente que jugó bien.
	]]
	t.test("determinismo: los mismos toques dan exactamente lo mismo", function()
		local function correr()
			local world = pista({
				floors = { losa(-40, 400, -400, 400, 0) },
				turns = { { x0 = 30, x1 = 34, z0 = -4, z1 = 4, side = -1 } },
				boosts = { { x0 = 60, x1 = 64, z0 = -40, z1 = 40, speed = 35 } },
				times = { { t = 2.5, speed = 25 } },
				jumps = { { x0 = 100, x1 = 104, z0 = -40, z1 = 40, rise = 20 } },
			})
			return Run.play(world, { 0.7, 1.9, 3.1, 4.4 }, 8)
		end
		local a, b = correr(), correr()
		t.eq(a.pos, b.pos, "el mismo sitio, al stud")
		t.eq(a.y, b.y)
		t.eq(a.dir, b.dir)
		t.eq(a.speed, b.speed)
		t.eq(a.turns, b.turns)
		t.eq(tostring(a.over), tostring(b.over))
	end)

	t.test("determinismo: avanzar de golpe o a trocitos da lo mismo", function()
		--[[
			El juego avanza frame a frame y el juez de una tirada. Si el
			resultado dependiera de cada cuanto se le llama, el veredicto
			cambiaria segun los fps del jugador: inaceptable.
		]]
		local function world()
			return pista({
				floors = { losa(-40, 400, -400, 400, 0) },
				turns = { { x0 = 30, x1 = 34, z0 = -4, z1 = 4, side = 1 } },
			})
		end
		local taps = { 0.5, 1.4, 2.2 }
		local golpe = Run.new(world())
		Run.advance(golpe, 3, taps)

		local trocitos = Run.new(world())
		local at = 0
		while at < 3 do
			at = math.min(at + 0.037, 3)
			Run.advance(trocitos, at, taps)
		end
		t.eq(golpe.pos, trocitos.pos, "el mismo sitio")
		t.eq(golpe.dir, trocitos.dir)
		t.eq(golpe.turns, trocitos.turns)
	end)

	----------------------------------------------------------------
	-- Lo que se recoge, y continuar
	----------------------------------------------------------------

	t.test("pasar por un diamante lo recoge, y solo una vez", function()
		local world = pista({ diamonds = { { x = 30, z = 0, y = 1 }, { x = 30, z = 40, y = 1 } } })
		local s = Run.play(world, nil, 3)
		t.ok(s.got.diamonds[1], "el que está en el camino, sí")
		t.no(s.got.diamonds[2], "el que está lejos, no")
		-- Se recoge al ENTRAR en su alcance (PICK_REACH antes del centro), no
		-- al pasar por el centro: a 20 st/s, en 27 studs son 1,35 s.
		local cuando = s.got.diamonds[1]
		t.near(cuando, (30 - Run.PICK_REACH) / 20, 0.02, "al llegar a su alcance")
	end)

	t.test("un diamante en el aire se coge de un salto", function()
		local world = pista({
			jumps = { { x0 = 18, x1 = 22, z0 = -4, z1 = 4, rise = 12 } },
			diamonds = { { x = 34, z = 0, y = 10 } },
		})
		local s = Run.play(world, nil, 3)
		t.ok(s.got.diamonds[1], "saltando por debajo de él se recoge")
	end)

	t.test("una caja con corazón guarda el punto, con su foto exacta", function()
		local world = pista({ hearts = { { x = 40, z = 0, y = 1 } } })
		local s = Run.play(world, nil, 4)
		t.eq(#s.checkpoints, 1, "pasó por un checkpoint")
		local c = s.checkpoints[1]
		t.eq(c.kind, "heart")
		t.near(c.snap.pos.X, 40, Run.PICK_REACH + 0.5, "la foto es de donde estaba")
		t.near(c.t, c.snap.t, 1e-9, "y del mismo instante")
	end)

	t.test("una corona se recoge y también es checkpoint", function()
		local world = pista({ crowns = { { x = 40, z = 0, y = 1 } } })
		local s = Run.play(world, nil, 4)
		t.ok(s.got.crowns[1])
		t.eq(#s.checkpoints, 1)
		t.eq(s.checkpoints[1].kind, "crown")
	end)

	--[[
		CONTINUAR. Seguir desde la foto de un checkpoint tiene que dar
		EXACTAMENTE lo mismo que repetir desde el principio los toques de
		antes del checkpoint más los de después. Es lo que permite al
		servidor revisar una corrida continuada sin que el cliente le mande
		ninguna foto: se la rehace él.
	]]
	t.test("continuar desde la foto = repetir los toques desde el principio", function()
		local function world()
			return pista({
				floors = { losa(-40, 400, -400, 400, 0) },
				hearts = { { x = 30, z = 0, y = 1 } },
			})
		end
		-- Primera corrida: toca en 0,3 (antes del corazón) y otra vez en 3.
		local primera = Run.new(world())
		Run.advance(primera, 2.5, { 0.3 })
		t.eq(#primera.checkpoints, 0, "con el giro en 0,3 no llega al corazón")

		-- Una corrida que sí pasa por el corazón.
		local antes = { 2.0 }
		local a = Run.new(world())
		Run.advance(a, 6, antes)
		t.eq(#a.checkpoints, 1, "esta sí lo coge")
		local c = a.checkpoints[1]

		-- Los toques: los de antes del checkpoint, y los nuevos detrás. Es la
		-- misma lista para seguir desde la foto (el cliente) y para repetir
		-- desde el principio (el servidor).
		local despues = { c.t + 0.8, c.t + 1.9 }
		local juntos = {}
		for _, tap in ipairs(antes) do
			if tap <= c.t then
				table.insert(juntos, tap)
			end
		end
		t.eq(c.snap.tapIndex, #juntos + 1, "la foto sabe qué toques ya entraron")
		for _, tap in ipairs(despues) do
			table.insert(juntos, tap)
		end

		-- Continuar desde la foto...
		local seguida = Run.restore(c.snap)
		Run.advance(seguida, c.t + 3, juntos)

		-- ...y lo que hace el servidor: todo desde el principio.
		local repetida = Run.new(world())
		Run.advance(repetida, c.t + 3, juntos)

		t.eq(seguida.pos, repetida.pos, "el mismo sitio, al stud")
		t.eq(seguida.dir, repetida.dir)
		t.eq(seguida.turns, repetida.turns)
	end)

	----------------------------------------------------------------
	-- El juez del servidor
	----------------------------------------------------------------

	t.test("juez: una corrida que llega a la meta, gana", function()
		local world = pista({ finishes = { { x0 = 78, x1 = 82, z0 = -6, z1 = 6 } } })
		local verdict = Run.judge(world, {}, 10)
		t.ok(verdict.finished)
		t.near(verdict.t, 3.9, 0.1, "y dice en qué segundo")
	end)

	t.test("juez: no se cree toques imposibles", function()
		local world = pista()
		t.no(Run.judge(world, { 2, 1 }, 5), "desordenados")
		t.no(Run.judge(world, { 1, 1 }, 5), "repetidos")
		t.no(Run.judge(world, { -1 }, 5), "negativos")
		t.no(Run.judge(world, { 0 / 0 }, 5), "NaN")
		t.no(Run.judge(world, { math.huge }, 5), "infinitos")
		t.no(Run.judge(world, "nada", 5), "lo que no es una lista")
	end)

	t.test("juez: continuar desde un checkpoint que no existe, no vale", function()
		local world = pista({ hearts = { { x = 40, z = 0, y = 1 } } })
		local bueno = Run.judge(world, {}, 4, nil)
		t.ok(bueno.checkpointOk)
		local _, s = Run.judge(world, {}, 4, nil)
		local de_verdad = s.checkpoints[1].t
		t.ok(Run.judge(world, {}, 4, de_verdad).checkpointOk, "el de verdad, sí")
		t.no(Run.judge(world, {}, 4, de_verdad + 0.7).checkpointOk, "uno inventado, no")
	end)

	t.test("juez: al continuar, lo de antes del checkpoint no cuenta", function()
		local world = pista({
			diamonds = { { x = 20, z = 0, y = 1 }, { x = 60, z = 0, y = 1 } },
			hearts = { { x = 40, z = 0, y = 1 } },
		})
		local _, s = Run.judge(world, {}, 5, nil)
		local desde = s.checkpoints[1].t
		local entera = Run.judge(world, {}, 5, nil)
		t.eq(entera.diamonds, 2, "entera, los dos")
		local seguida = Run.judge(world, {}, 5, desde)
		t.eq(seguida.diamonds, 1, "continuando, solo el de después")
	end)

	----------------------------------------------------------------
	-- El ritmo
	----------------------------------------------------------------

	t.test("ritmo: un toque en el golpe vale 0, y mide tarde o pronto", function()
		-- 120 bpm: un beat 0,5 s; la rejilla es de medio beat (0,25 s).
		t.near(Run.beatOffset(1.0, 120, 0), 0, 1e-9, "en el golpe")
		t.near(Run.beatOffset(1.25, 120, 0), 0, 1e-9, "en el contratiempo también")
		t.near(Run.beatOffset(1.03, 120, 0), 0.03, 1e-9, "tarde, positivo")
		t.near(Run.beatOffset(0.98, 120, 0), -0.02, 1e-9, "pronto, negativo")
		t.near(Run.beatOffset(1.13, 120, 0.1), 0.03, 1e-9, "con el desfase de la canción")
		t.no(Run.beatOffset(1, nil, 0), "sin tempo no hay rejilla")
	end)

	t.test("ritmo: la precisión de una corrida es la media de sus desvíos", function()
		t.near(Run.accuracy({ 1.0, 1.52, 2.04 }, 120, 0), (0 + 0.02 + 0.04) / 3, 1e-9)
		t.no(Run.accuracy({}, 120, 0), "sin toques no hay nada que medir")
	end)

	t.test("el trazo guarda cada giro, despegue y aterrizaje", function()
		local world = pista({
			floors = { losa(-40, 400, -400, 400, 0) },
			jumps = { { x0 = 38, x1 = 42, z0 = -4, z1 = 4, rise = 10 } },
		})
		local s = Run.play(world, { 1 }, 4)
		local tipos = {}
		for _, p in ipairs(s.path) do
			table.insert(tipos, p.kind)
		end
		t.eq(table.concat(tipos, ","), "start,turn", "con un giro en 1 s no pasa por el impulso")
		local s2 = Run.play(world, nil, 4)
		local tipos2 = {}
		for _, p in ipairs(s2.path) do
			table.insert(tipos2, p.kind)
		end
		t.eq(table.concat(tipos2, ","), "start,air,land", "sin girar: salta y aterriza")
	end)

	--[[
		EL ÍNDICE no puede cambiar ningún resultado: es solo para que el
		servidor no tarde. Se comprueba corriendo lo mismo con muchas piezas
		pequeñas (que van al índice) y con la lista a pelo.
	]]
	--[[
		ESCALONES (11/11/2026): andando, la línea sube y baja lo que esté a
		su alcance; más alto es una pared y más bajo, una caída.
	]]
	local function bloque(x0, x1, top)
		return losa(x0, x1, -10, 10, top), { x0 = x0, x1 = x1, z0 = -10, z1 = 10, y = top - 1.8, y0 = -50 }
	end
	local function escalera(tops)
		local floors, solids = {}, {}
		for i, top in ipairs(tops) do
			local f, s = bloque(i == 1 and -10 or (i - 1) * 20, i == #tops and 200 or i * 20, top)
			table.insert(floors, f)
			table.insert(solids, s)
		end
		return pista({ floors = floors, solids = solids })
	end
	local function cuenta(s, kind)
		local n = 0
		for _, p in ipairs(s.path) do
			if p.kind == kind then
				n += 1
			end
		end
		return n
	end
	t.test("escalones: andando sube los que están a su alcance, sin despegar", function()
		local s = Run.play(escalera({ 0, 1.2, 2.4, 3.6 }), {}, 4)
		t.eq(tostring(s.over), "nil", "no choca")
		t.near(s.y, 3.6, 1e-6, "acaba arriba")
		t.eq(cuenta(s, "step"), 3)
		t.eq(cuenta(s, "air"), 0)
	end)
	t.test("escalones: también los baja, sin caer", function()
		local s = Run.play(escalera({ 0, -1, -2 }), {}, 3)
		t.eq(tostring(s.over), "nil")
		t.near(s.y, -2, 1e-6)
		t.eq(cuenta(s, "step"), 2)
		t.eq(cuenta(s, "air"), 0)
	end)
	t.test("escalones: uno más alto que el alcance es una pared", function()
		local s = Run.play(escalera({ 0, 2 }), {}, 3)
		t.eq(s.over, "choque")
	end)
	t.test("escalones: uno más bajo que el alcance es una caída", function()
		local s = Run.play(escalera({ 0, -4 }), {}, 3)
		t.eq(tostring(s.over), "nil")
		t.near(s.y, -4, 1e-6)
		t.eq(cuenta(s, "air"), 1, "despega en el borde")
		t.eq(cuenta(s, "land"), 1)
	end)
	t.test("escalones: dos losas casi a ras no cuentan como escalón", function()
		local s = Run.play(escalera({ 0, 0.1, 0 }), {}, 3)
		t.eq(cuenta(s, "step"), 0)
		t.near(s.y, 0, 1e-6)
	end)

	t.test("el índice de piezas da lo mismo que mirarlas todas", function()
		local floors = {}
		for i = 0, 60 do
			table.insert(floors, losa(i * 10 - 5, i * 10 + 5, -6, 6, (i % 7 == 3) and -4 or 0))
		end
		local conIndice = Run.play(pista({ floors = floors }), { 4.4 }, 8)
		-- La misma lista, pero mirada entera en cada paso.
		local sin = Run.play(pista({ floors = floors, _floorIndex = { cells = {}, big = floors } }), { 4.4 }, 8)
		t.eq(conIndice.pos, sin.pos)
		t.eq(conIndice.y, sin.y)
		t.eq(tostring(conIndice.over), tostring(sin.over))
	end)
end
