-- World: el juez. Decide si una corrida sobrevive, en el cliente cada frame
-- y en el servidor al recibir el reporte (World.check).

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Config = require(Modules:WaitForChild("Config"))
local Chart = require(Modules:WaitForChild("Chart"))
local World = require(Modules:WaitForChild("World"))
local Stage = require(Modules:WaitForChild("Stage"))

-- Niveles de prueba: el id no existe, asi que no tienen escenario.
local CORRIDOR = { bpm = 120, studsPerBeat = 7, turns = { 1, 2, 3.5, 4.5, 6 } }
local FIELD = { bpm = 120, studsPerBeat = 7, fieldWidth = 52, turns = { 2, 4, 6, 8, 10, 12 } }

local function worldOf(level, id)
	local times = Chart.build(level)
	local speed = Chart.speed(level)
	return World.of(level, times, speed, id), times
end

local function finish(times)
	return times[#times] + World.TAIL_SECONDS * 0.9
end

return function(t)
	t.test("corners: alterna +X / +Z, cada tramo mide tiempo x velocidad", function()
		local corners = World.corners({ 1, 3 }, 10)
		t.near(corners[0], Vector3.zero)
		t.near(corners[1], Vector3.new(10, 0, 0))
		t.near(corners[2], Vector3.new(10, 0, 20))
	end)

	--[[
		Giros libres: un nivel puede decir el sentido de cada giro (spins)
		en vez de alternar siempre. Lo de siempre tiene que seguir saliendo
		igual cuando no se dice nada.
	]]
	t.test("directionFor: sin spins alterna como toda la vida", function()
		t.near(World.directionFor(1), Vector3.new(1, 0, 0))
		t.near(World.directionFor(2), Vector3.new(0, 0, 1))
		t.near(World.directionFor(3), Vector3.new(1, 0, 0))
		t.near(World.directionFor(4), Vector3.new(0, 0, 1))
	end)

	t.test("directionFor: spins alternos dan exactamente lo de siempre", function()
		local spins = { 1, -1, 1, -1 }
		for i = 1, 5 do
			t.near(World.directionFor(i, spins), World.directionFor(i))
		end
	end)

	t.test("directionFor: dos giros al mismo lado dan media vuelta", function()
		-- +X, giro, +Z, mismo giro otra vez: vuelve sobre si misma (-X).
		local spins = { 1, 1, 1 }
		t.near(World.directionFor(1, spins), Vector3.new(1, 0, 0))
		t.near(World.directionFor(2, spins), Vector3.new(0, 0, 1))
		t.near(World.directionFor(3, spins), Vector3.new(-1, 0, 0))
		t.near(World.directionFor(4, spins), Vector3.new(0, 0, -1))
	end)

	t.test("directions: la lista de una pasada dice lo mismo que una a una", function()
		local spins = { 1, 1, -1, 1, -1 }
		local dirs = World.directions(6, spins)
		for i = 1, 6 do
			t.near(dirs[i], World.directionFor(i, spins))
		end
	end)

	t.test("corners: con spins la ruta dobla donde toca", function()
		-- Dos giros al mismo lado: el tercer tramo vuelve hacia atras en X.
		local corners = World.corners({ 1, 2, 3 }, 10, { 1, 1, 1 })
		t.near(corners[1], Vector3.new(10, 0, 0))
		t.near(corners[2], Vector3.new(10, 0, 10))
		t.near(corners[3], Vector3.new(0, 0, 10))
	end)

	t.test("corners: sin spins sale igual que antes", function()
		local libre = World.corners({ 1, 3 }, 10, nil)
		t.near(libre[1], Vector3.new(10, 0, 0))
		t.near(libre[2], Vector3.new(10, 0, 20))
	end)

	--[[
		MAPA LIBRE: la ruta deja de regalar suelo. Lo que se pisa es solo lo
		que alguien construyó y marcó como "Suelo", así que un nivel puede
		ser pilares sueltos sobre el vacío o un campo enorme.
	]]
	t.test("mapa libre: la ruta ya no pone suelo", function()
		local corners = World.corners({ 1, 2 }, 10)
		local normal = World.walkable({}, corners, 10)
		t.ok(#normal > 0, "un pasillo normal sí tiene suelo bajo la ruta")
		local libre = World.walkable({ freeform = true }, corners, 10)
		t.eq(#libre, 0, "en mapa libre no hay suelo regalado")
	end)

	t.test("mapa libre: el suelo son las piezas marcadas, y se muere fuera", function()
		local suelo = {
			t = "part", shape = "Block",
			p = { 7, 0, 0 }, r = { 0, 0, 0 }, s = { 40, 1, 40 },
			c = { 120, 200, 120 }, m = "SmoothPlastic", tr = 0,
			a = { Floor = true },
		}
		local nivel = {
			bpm = 120, studsPerBeat = 7, turns = { 1, 2 }, freeform = true,
			dataId = "__spec_free_" .. os.clock(),
			scene = { version = 1, meta = { updated = os.clock() }, turns = { 1, 2 }, objects = { suelo } },
		}
		local world, times = worldOf(nivel, nivel.dataId)
		t.eq(#world.rects, 1, "solo la pieza marcada como Suelo")
		-- La plataforma llega de -13 a 27 en X y de -20 a 20 en Z: la ruta
		-- se sale de ella antes de terminar, y ahí se cae.
		t.no(World.check(world, times, finish(times)), "fuera de lo construido, se cae")
	end)

	--[[
		LA LINEA TIENE ALTURA (lo que reportó el dueño: puso un bloque de
		suelo en el aire donde cae el cubo tras un impulso y el cubo lo
		atravesaba). La altura la cambian SOLO los impulsos, con su `land`, y
		es una función pura del tiempo: por eso el cliente y el servidor no
		pueden discrepar.
	]]
	t.test("baseYAt: cero hasta que un impulso deja la línea mas arriba", function()
		local jumps = { { t = 1, span = 1, height = 20, land = 18 } }
		t.eq(World.baseYAt(jumps, 0.5), 0, "antes del impulso, el suelo")
		t.eq(World.baseYAt(jumps, 1.5), 0, "en el aire, el suelo sigue siendo el de salida")
		t.eq(World.baseYAt(jumps, 2), 18, "al aterrizar, la plataforma")
		t.eq(World.baseYAt(jumps, 60), 18, "y ahí se queda hasta el siguiente")
		local vuelta = { { t = 1, span = 1, height = 20, land = 18 }, { t = 5, span = 1, height = 6, land = 0 } }
		t.eq(World.baseYAt(vuelta, 7), 0, "otro impulso la baja")
	end)

	t.test("lineYAt: el arco sale del suelo de salida y acaba en el de llegada", function()
		local jumps = { { t = 1, span = 2, height = 20, land = 18 } }
		t.near(World.lineYAt(jumps, 1), 0, 1e-6, "al despegar, en el suelo")
		t.near(World.lineYAt(jumps, 3), 18, 1e-6, "al aterrizar, en la plataforma")
		-- A mitad de vuelo: 9 de la subida mas el arco entero (20).
		t.near(World.lineYAt(jumps, 2), 9 + 20, 1e-6, "por el medio, mas alto que los dos extremos")
		t.near(World.heightAt(jumps, 2), 29 - 0, 1e-6, "heightAt es lo que se levanta del suelo")
	end)

	t.test("standing: una plataforma alta no sirve de suelo a ras, y al revés", function()
		local sinAltura = { { x0 = -10, x1 = 10, z0 = -10, z1 = 10 } }
		t.ok(World.standing(sinAltura, 0, 0, 0), "lo que pone la ruta cuenta como suelo a cero")
		t.no(World.standing(sinAltura, 0, 0, 18), "pero no sostiene una línea a 18")
		local alta = { { x0 = -10, x1 = 10, z0 = -10, z1 = 10, y = 18 } }
		t.no(World.standing(alta, 0, 0, 0), "y una plataforma a 18 no sostiene una línea a cero")
		t.ok(World.standing(alta, 0, 0, 18), "a su altura, sí")
		t.ok(World.standing(alta, 0, 0, 18 + World.REACH - 0.01), "con lo que perdona, también")
		t.no(World.standing(alta, 0, 0, 18 + World.REACH + 1), "pasado eso, no")
	end)

	--[[
		De punta a punta, que es el fallo de verdad: un mapa libre con suelo
		al principio, un hueco, y una plataforma en el aire al otro lado. Con
		el impulso diciendo a qué altura cae, se puede pasar; sin decirlo, el
		cubo atraviesa la plataforma y se cae. Son los mismos datos y el mismo
		juez: solo cambia el `Land`.
	]]
	local function conPlataforma(land)
		local pieza = function(p, s, a)
			return {
				t = "part", shape = "Block", p = p, r = { 0, 0, 0 }, s = s,
				c = { 180, 180, 180 }, m = "SmoothPlastic", tr = 0, a = a,
			}
		end
		local objects = {
			-- El suelo del arranque: de x -6 a 8 (la línea despega en x = 6).
			pieza({ 1, -2, 0 }, { 14, 4, 12 }, { Floor = true }),
			-- La plataforma del otro lado, con la cara de arriba en y = 18.
			pieza({ 28, 16, 7 }, { 34, 4, 22 }, { Floor = true }),
			-- El impulso, sobre el suelo del arranque.
			pieza({ 6, 1, 0 }, { 3, 1, 3 }, { Jump = true, Height = 26, Span = 0.6, Land = land }),
		}
		return {
			bpm = 120, studsPerBeat = 7, turns = { 1, 2 }, freeform = true,
			dataId = "__spec_land_" .. tostring(land) .. "_" .. os.clock(),
			scene = { version = 1, meta = { updated = os.clock() }, turns = { 1, 2 }, objects = objects },
		}
	end

	t.test("impulso con 'cae a': la línea aterriza ENCIMA de la plataforma", function()
		local nivel = conPlataforma(18)
		local world, times = worldOf(nivel, nivel.dataId)
		t.eq(#world.jumps, 1, "el impulso llegó al mundo")
		t.eq(world.jumps[1].land, 18, "con su altura de llegada")
		t.ok(World.check(world, times, finish(times)), "cruza el hueco y sigue por la plataforma")
	end)

	t.test("el mismo impulso sin 'cae a': el cubo la atraviesa y se cae", function()
		local nivel = conPlataforma(0)
		local world, times = worldOf(nivel, nivel.dataId)
		t.no(World.check(world, times, finish(times)), "vuelve al suelo, que ahí no existe")
	end)

	--[[
		EL LADO DEL GIRO LO DECIDE EL SUELO (World.turnInto).

		El fallo que arregla: el lado de tu giro N salia de N, asi que si
		tomabas otra ruta seguias girando hacia donde el autor habia escrito
		para SU giro N. El nivel era un guion y no se podian hacer rutas
		alternativas. Ahora se mira por donde hay suelo.
	]]
	local function franja(x0, x1, z0, z1, y)
		return { x0 = x0, x1 = x1, z0 = z0, z1 = z1, y = y }
	end

	t.test("turnInto: con suelo solo a un lado, va por ahi aunque el autor diga otro", function()
		local X, Z = Vector3.new(1, 0, 0), Vector3.new(0, 0, 1)
		local at = Vector3.new(0, 0, 0)
		-- Suelo solo hacia -Z. El autor (alternancia) querria +Z.
		local soloMenosZ = { franja(-40, 40, -40, -1) }
		t.eq(World.turnInto(soloMenosZ, at, X, nil, 1), -Z, "dobla hacia donde hay suelo")
		-- Suelo solo hacia +Z: coincide con lo que queria el autor.
		local soloMasZ = { franja(-40, 40, 1, 40) }
		t.eq(World.turnInto(soloMasZ, at, X, nil, 1), Z)
	end)

	t.test("turnInto: con suelo a los dos lados manda el autor, y sin suelo tambien", function()
		local X, Z = Vector3.new(1, 0, 0), Vector3.new(0, 0, 1)
		local at = Vector3.new(0, 0, 0)
		local todo = { franja(-40, 40, -40, 40) }
		t.eq(World.turnInto(todo, at, X, nil, 1), Z, "en una explanada, el lado del autor")
		t.eq(World.turnInto(todo, at, X, { 1 }, 1), Z)
		t.eq(World.turnInto(todo, at, X, { -1 }, 1), -Z, "y si el autor dice el otro, el otro")
		t.eq(World.turnInto({}, at, X, nil, 1), Z, "sin nada de suelo, el del autor")
	end)

	t.test("turnInto: una plataforma a otra altura no cuenta como suelo", function()
		local X, Z = Vector3.new(1, 0, 0), Vector3.new(0, 0, 1)
		local at = Vector3.new(0, 0, 0)
		-- Hacia -Z hay suelo a ras; hacia +Z, solo una plataforma a 30.
		local rects = { franja(-40, 40, -40, -1, 0), franja(-40, 40, 1, 40, 30) }
		t.eq(World.turnInto(rects, at, X, nil, 1, 0), -Z, "a ras, solo sirve el de ras")
		t.eq(World.turnInto(rects, at, X, nil, 1, 30), Z, "a 30, solo sirve la plataforma")
	end)

	--[[
		De punta a punta: un nivel con DOS RUTAS. Un pasillo hacia +X con un
		cruce; girando pronto se va por el ramal de -Z y girando tarde por el
		de +Z. Antes, una de las dos tenia que morir, porque el lado del giro
		estaba escrito. Ahora las dos se pueden pasar, y es el mismo nivel y
		el mismo juez: lo unico que cambia es CUANDO toca el jugador.
	]]
	t.test("dos rutas: girando pronto o tarde, las dos se pueden pasar", function()
		local function losa(p, s)
			return {
				t = "part", shape = "Block", p = p, r = { 0, 0, 0 }, s = s,
				c = { 170, 170, 170 }, m = "SmoothPlastic", tr = 0, a = { Floor = true },
			}
		end
		-- A 14 st/s. El tronco va de x -8 a 60 por z = 0; el ramal de -Z
		-- cuelga en x ~ 14 y el de +Z en x ~ 42, asi que en cada cruce solo
		-- hay suelo a UN lado.
		local objects = {
			losa({ 26, -1, 0 }, { 68, 2, 10 }),          -- el tronco
			losa({ 14, -1, -35 }, { 10, 2, 60 }),        -- ramal hacia -Z
			losa({ 42, -1, 35 }, { 10, 2, 60 }),         -- ramal hacia +Z
		}
		local function nivelDeDos()
			return {
				bpm = 120, studsPerBeat = 7, freeform = true, turns = { 1, 2 },
				dataId = "__spec_dos_" .. os.clock() .. tostring(math.random()),
				scene = { version = 1, meta = { updated = os.clock() }, turns = { 1, 2 }, objects = objects },
			}
		end
		local nivel = nivelDeDos()
		local world, times = worldOf(nivel, nivel.dataId)
		t.eq(#world.rects, 3, "las tres losas son el suelo")

		-- Ruta A: girar en el segundo 1 (x = 14), donde el ramal es el de -Z.
		t.ok(World.check(world, { 1 }, 4), "girando pronto, por el ramal de -Z")
		-- Ruta B: girar en el segundo 3 (x = 42), donde el ramal es el de +Z.
		t.ok(World.check(world, { 3 }, 6), "girando tarde, por el ramal de +Z")
		-- Y en medio no hay nada: girar a mitad de camino se cae.
		t.no(World.check(world, { 2 }, 5), "girando donde no hay ramal, se cae")
	end)

	--[[
		runPath devuelve ademas la direccion de cada tramo, y hay una mas que
		giros. La usa el fantasma: si trazara su camino con los lados escritos
		en el nivel, en un nivel de dos rutas se iria al vacio por la que el
		jugador no tomo.
	]]
	t.test("runPath: una direccion por tramo, y cuadran con las esquinas", function()
		local turns = { 1, 2, 3 }
		local corners, dirs = World.runPath(turns, 10, nil, nil)
		t.eq(#dirs, #turns + 1, "un tramo mas que giros: el ultimo sigue")
		for i = 1, #turns do
			local tramo = corners[i] - corners[i - 1]
			t.ok(tramo.Unit:Dot(dirs[i]) > 0.99, "el tramo va hacia donde dice su direccion")
		end
	end)

	t.test("isField: solo con fieldWidth mas ancho que el camino", function()
		t.ok(World.isField(FIELD))
		t.no(World.isField(CORRIDOR))
		t.no(World.isField({ fieldWidth = Config.pathWidth }))
	end)

	t.test("check: seguir la ruta exacta en un pasillo sobrevive", function()
		local world, times = worldOf(CORRIDOR, "__spec_corridor")
		t.ok(World.check(world, times, finish(times)))
	end)

	--[[
		Lo que reportó el dueño: marcar "Sólido" y que la línea pase de
		largo. Esta prueba recorre el camino ENTERO (datos del editor →
		World.of → World.check), que es lo que hace el juego al probar.

		A 120 bpm y 7 studs por beat la línea va a 14 st/s: con giros en
		1, 2 y 3 s, en el segundo 1,5 está en (14, 0, 7).
	]]
	t.test("check: una pieza Solid sobre la ruta mata (camino entero)", function()
		local nivel = {
			bpm = 120, studsPerBeat = 7, turns = { 1, 2, 3 },
			dataId = "__spec_solid_" .. os.clock(),
			scene = {
				version = 1, meta = { updated = os.clock() }, turns = { 1, 2, 3 },
				objects = {
					{
						t = "part", shape = "Block",
						p = { 14, 2, 7 }, r = { 0, 0, 0 }, s = { 4, 4, 4 },
						c = { 200, 60, 60 }, m = "SmoothPlastic", tr = 0,
						a = { Solid = true },
					},
				},
			},
		}
		local world, times = worldOf(nivel, nivel.dataId)
		t.eq(#world.solids, 1, "el juez ve la pieza como sólida")
		local ok, reason = World.check(world, times, finish(times))
		t.no(ok, "pasar por encima de un sólido tiene que matar")
		t.eq(reason, "choco")
	end)

	--[[
		Impulsos (saltos): mientras la línea vuela no hay suelo que pisar,
		que es lo que permite cruzar de pilar en pilar.
	]]
	t.test("jumpAt / heightAt: la curva del salto sube y baja", function()
		local jumps = { { t = 2, span = 1, height = 10 } }
		t.no(World.jumpAt(jumps, 1.9), "antes de empezar")
		t.ok(World.jumpAt(jumps, 2.5), "en el aire")
		t.no(World.jumpAt(jumps, 3.1), "ya aterrizó")
		t.near(World.heightAt(jumps, 2), 0, 1e-6, "despega del suelo")
		t.near(World.heightAt(jumps, 2.5), 10, 1e-6, "lo más alto, a la mitad")
		t.near(World.heightAt(jumps, 3), 0, 1e-6, "aterriza")
		t.near(World.heightAt(jumps, 5), 0, 1e-6, "fuera del salto, en el suelo")
	end)

	t.test("check: volando se pasa por encima de lo que mata a ras de suelo", function()
		local nivel = {
			bpm = 120, studsPerBeat = 7, turns = { 1, 2, 3 },
			dataId = "__spec_jump_" .. os.clock(),
			scene = {
				version = 1, meta = { updated = os.clock() }, turns = { 1, 2, 3 },
				objects = {
					{
						t = "part", shape = "Block",
						p = { 14, 2, 7 }, r = { 0, 0, 0 }, s = { 4, 4, 4 },
						c = { 200, 60, 60 }, m = "SmoothPlastic", tr = 0,
						a = { Solid = true },
					},
				},
			},
		}
		local world, times = worldOf(nivel, nivel.dataId)
		t.no(World.check(world, times, finish(times)), "a ras de suelo, choca")

		-- Un impulso que cubre justo ese instante: pasa volando.
		world.jumps = { { t = 1.2, span = 0.8, height = 12 } }
		t.ok(World.check(world, times, finish(times)), "en el aire no choca con nada")
	end)

	t.test("check: girar muy tarde en un pasillo se sale del terreno", function()
		local world, times = worldOf(CORRIDOR, "__spec_corridor")
		local late = table.clone(times)
		late[2] += 0.6
		local ok, reason = World.check(world, late, finish(times))
		t.no(ok)
		t.eq(reason, "se salio del terreno")
	end)

	t.test("check: no girar nunca se sale del terreno", function()
		local world, times = worldOf(CORRIDOR, "__spec_corridor")
		t.no(World.check(world, {}, finish(times)))
	end)

	t.test("check: rechaza giros invalidos (no crecientes, NaN, despues del final)", function()
		local world, times = worldOf(CORRIDOR, "__spec_corridor")
		local elapsed = finish(times)
		t.eq(select(2, World.check(world, "nada", elapsed)), "sin giros")
		t.eq(select(2, World.check(world, { 2, 1 }, elapsed)), "giros invalidos")
		t.eq(select(2, World.check(world, { 1, 0 / 0 }, elapsed)), "giros invalidos")
		t.eq(select(2, World.check(world, { 1, elapsed + 1 }, elapsed)), "giros invalidos")
		t.eq(select(2, World.check(world, { 0 }, elapsed)), "giros invalidos")
	end)

	t.test("check: en un campo, seguir la ruta nunca choca con un arbol", function()
		local world, times = worldOf(FIELD, "__spec_field")
		t.ok(#world.obstacles > 0, "un campo siembra obstaculos")
		t.ok(World.check(world, times, finish(times)))
	end)

	t.test("check: en un campo, un camino distinto pero libre tambien sobrevive", function()
		local world, times = worldOf(FIELD, "__spec_field")
		-- Girar un poco antes deja la linea corrida dentro de la meseta.
		local early = table.clone(times)
		early[1] -= 0.1
		-- 1.4 studs corrida: la meseta tiene 26 a cada lado y los arboles
		-- estan a mas de 13 de la ruta, asi que no hay con que chocar.
		local ok, reason = World.check(world, early, finish(times))
		t.ok(ok, tostring(reason))
	end)

	t.test("obstacles: deterministas, en el terreno y lejos de la ruta", function()
		local world = worldOf(FIELD, "__spec_field")
		local again = worldOf(FIELD, "__spec_field")
		t.eq(#world.obstacles, #again.obstacles, "misma semilla, misma siembra")
		for i, o in ipairs(world.obstacles) do
			t.eq(o.x, again.obstacles[i].x)
			t.ok(World.contains(world.rects, o.x, o.z), "obstaculo fuera del terreno")
			t.ok(World.distanceToRoute(world.route, o.x, o.z) > Config.pathWidth * 2.2, "obstaculo encima de la ruta")
		end
	end)

	t.test("obstacles: un pasillo no tiene", function()
		local world = worldOf(CORRIDOR, "__spec_corridor")
		t.eq(#world.obstacles, 0)
	end)

	t.test("blocked: toca con el radio de la linea", function()
		local list = { { x = 10, z = 0, r = 1.6 } }
		t.ok(World.blocked(list, 10 - 1.6 - 1.3, 0, 1.4))
		t.no(World.blocked(list, 10 - 1.6 - 1.5, 0, 1.4))
	end)

	t.test("diamonds: siempre diez, sobre la ruta y dentro de la cancion", function()
		local world, times = worldOf(CORRIDOR, "__spec_corridor")
		t.eq(#world.diamonds, World.DIAMONDS)
		for _, d in ipairs(world.diamonds) do
			t.ok(d.t > 0 and d.t <= times[#times])
			t.ok(World.distanceToRoute(world.corners, d.x, d.z) < 1e-3, "sobre la ruta")
		end
	end)
	-- Ojo: en un nivel MUY corto y denso dos diamantes pueden caer en el
	-- mismo tramo, moverse los dos a su centro y quedar uno encima del otro
	-- (se ven nueve). En los niveles del juego no pasa: lo comprueba la
	-- prueba de cada nivel, mas abajo.

	t.test("collected: la corrida perfecta recoge los diez; morir a la mitad no", function()
		local world, times = worldOf(CORRIDOR, "__spec_corridor")
		t.eq(World.collected(world, times, finish(times)), World.DIAMONDS)
		local half = times[#times] / 2
		local partial = {}
		for _, turn in ipairs(times) do
			if turn < half then
				table.insert(partial, turn)
			end
		end
		local got = World.collected(world, partial, half)
		t.ok(got > 0 and got < World.DIAMONDS, "a la mitad recoge algunos, salio " .. got)
	end)

	t.test("un nivel sin giros (recien creado en el editor) es una recta valida", function()
		local level = { bpm = 120, studsPerBeat = 7, turns = {} }
		local times = Chart.build(level)
		t.eq(#times, 0)
		local world = World.of(level, times, Chart.speed(level), "__spec_empty")
		t.eq(#world.diamonds, 0)
		t.ok(World.contains(world.rects, 5, 0), "hay suelo delante del origen")
		t.ok(World.check(world, {}, World.TAIL_SECONDS * 0.9))
	end)

	t.test("routeTime: el segundo en que la ruta pasa mas cerca", function()
		local times = { 1, 2 }
		local corners = World.corners(times, 10)
		local route = table.clone(corners)
		route[3] = corners[2] + Vector3.new(20, 0, 0)
		local at, d = World.routeTime(route, times, 10, 5, 3)
		t.near(at, 0.5)
		t.near(d, 3)
		at = World.routeTime(route, times, 10, 12, 5)
		t.near(at, 1.5, 1e-6, "en el segundo tramo")
		at = World.routeTime(route, times, 10, 25, 20)
		t.near(at, 3.5, 1e-6, "en la cola")
	end)

	t.test("diamantes a mano: siempre diez, cada uno en lugar del automatico mas cercano", function()
		local auto = {}
		for i = 1, 10 do
			auto[i] = { x = i, z = 0, t = i }
		end
		local times = { 20 }
		local route = World.corners(times, 1)
		route[2] = route[1] + Vector3.new(0, 0, 2)
		-- Uno cerca del segundo 3 (x = 3.2) y otro fuera de la ruta cerca del 7.
		local mixed = World.mixDiamonds(auto, { { x = 3.2, z = 0, y = 9 }, { x = 7.1, z = 5, y = 2 } }, route, times, 1)
		t.eq(#mixed, 10)
		local hand = 0
		for i, d in ipairs(mixed) do
			if d.hand then
				hand += 1
			end
			if i > 1 then
				t.ok(d.t >= mixed[i - 1].t, "en orden de tiempo")
			end
		end
		t.eq(hand, 2)
		for _, d in ipairs(mixed) do
			t.ok(d.t ~= 3 and d.t ~= 7, "los automaticos de 3 y 7 se fueron")
		end
	end)

	t.test("un diamante a mano fuera de la ruta solo lo recoge quien va a por el", function()
		local level = { bpm = 120, studsPerBeat = 7, fieldWidth = 52, turns = { 4, 8 } }
		local times = Chart.build(level)
		local speed = Chart.speed(level)
		local world = World.of(level, times, speed, "__spec_handgem")
		local route = world.route
		local auto = world.diamonds
		local mixed = World.mixDiamonds(auto, { { x = 20, z = 8 } }, route, times, speed)
		world.diamonds = mixed
		local finish = times[#times] + World.TAIL_SECONDS * 0.9
		t.eq(World.collected(world, times, finish), World.DIAMONDS - 1, "por la ruta se pierde el de fuera")
	end)

	t.test("checkpoints: sin cajas hay tres automaticos; las coronas tambien cuentan", function()
		local times = { 2, 4, 6, 8 }
		local corners = World.corners(times, 10)
		local list = World.checkpointsOf({}, { { x = 1, z = 1, t = 7 } }, corners, times, 10)
		t.eq(#list, #World.AUTO_CHECKPOINTS + 1)
		for i = 2, #list do
			t.ok(list[i].t >= list[i - 1].t, "en orden de tiempo")
		end
		t.eq(list[#list].kind, "crown")
		t.eq(list[1].kind, "auto")
		-- Con una caja puesta a mano ya no hay automaticos.
		local hand = World.checkpointsOf({ { x = 0, z = 0, t = 3 } }, {}, corners, times, 10)
		t.eq(#hand, 1)
		t.eq(hand[1].kind, "heart")
	end)

	t.test("checkpointAt: solo vale el segundo de un checkpoint real", function()
		local world = { checkpoints = { { t = 2.5 }, { t = 5 } } }
		t.ok(World.checkpointAt(world, 2.5))
		t.ok(World.checkpointAt(world, 5.01))
		t.eq(World.checkpointAt(world, 3), nil)
		t.eq(World.checkpointAt(world, 0 / 0), nil)
	end)

	t.test("collected desde un checkpoint: lo anterior no cuenta", function()
		local level = { bpm = 120, studsPerBeat = 7, turns = { 4, 8, 12 } }
		local times = Chart.build(level)
		local world = World.of(level, times, Chart.speed(level), "__spec_from")
		local finish = times[#times] + World.TAIL_SECONDS * 0.9
		local from = times[#times] / 2
		local after = 0
		for _, d in ipairs(world.diamonds) do
			if d.t >= from then
				after += 1
			end
		end
		t.ok(after > 0 and after < World.DIAMONDS)
		t.eq(World.collected(world, times, finish, from), after)
		t.eq(World.collected(world, times, finish), World.DIAMONDS)
	end)

	t.test("el tutorial: tres coronas y dos cajas por segundo, todas sobre la ruta", function()
		local level = Chart.getLevel("Tutorial")
		local times = Chart.build(level)
		local world = World.of(level, times, Chart.speed(level), "Tutorial")
		t.eq(#world.crowns, 3)
		local hearts = 0
		for _, c in ipairs(world.checkpoints) do
			if c.kind == "heart" then
				hearts += 1
			end
		end
		t.eq(hearts, 2, "con cajas propias no hay automaticas")
		local finish = times[#times] + World.TAIL_SECONDS * 0.9
		t.eq(World.collected(world, times, finish, nil, world.crowns), 3, "siguiendo la ruta se recogen las tres")
	end)

	t.test("textos del tutorial: en orden y sin pisarse", function()
		local level = Chart.getLevel("Tutorial")
		local list = Stage.texts(level, "Tutorial")
		t.ok(#list >= 10)
		for i = 2, #list do
			t.ok(list[i].t >= list[i - 1].t + list[i - 1].dur - 1e-6,
				string.format("el texto %d empieza antes de que acabe el %d", i, i - 1))
		end
		t.eq(Stage.textAt(list, list[2].t + 0.05), list[2])
		t.eq(Stage.textAt(list, -1), nil)
	end)

	t.test("seed: sale de los datos, no del reloj", function()
		t.eq(World.seed({ 1.5, 2, 3 }), World.seed({ 1.5, 2, 3 }))
		t.ok(World.seed({ 1.5, 2, 3 }) ~= World.seed({ 1.5, 2, 3, 4 }))
	end)

	-- Los niveles del juego: seguir su propia ruta tiene que llegar al
	-- final. Si esto falla, hay un nivel que no se puede completar.
	for _, id in ipairs(Chart.listLevels()) do
		t.test("el nivel " .. id .. " se completa siguiendo su ruta", function()
			local level = Chart.getLevel(id)
			local world, times = worldOf(level, id)
			local ok, reason = World.check(world, times, finish(times))
			t.ok(ok, tostring(reason))
			t.eq(World.collected(world, times, finish(times)), World.DIAMONDS, "diamantes")
			for i = 2, #world.diamonds do
				local a, b = world.diamonds[i - 1], world.diamonds[i]
				t.ok(b.t > a.t, string.format("diamantes %d y %d fuera de orden o encimados", i - 1, i))
			end
		end)
	end
end
