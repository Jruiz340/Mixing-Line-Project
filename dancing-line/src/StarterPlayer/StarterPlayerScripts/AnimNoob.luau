--[[
	AnimNoob (22/11/2026): EL PACK DE ANIMACIONES DE LOS NOOBS.

	El dueño: "crea un pack de animaciones bien detalladito para los noobs
	acorde al juego; que cada que interactúen con un animal queden bien
	sentados en los caballos, camellos y demás; si van a alimentar algún
	animal saquen una manzana o la fruta que les van a dar; que se vea
	literalmente lo que saca de las manos... y noobs con oficios (rastrillos,
	picando hielo...)".

	EL ESQUELETO (R6, en el espacio del noob: pies en y=0, mira a -Z):
	  cadera (0,2,0) -> torso -> cuello (0,4,0) -> cabeza
	                         -> hombros (±1.5, 3.8, 0) -> brazos
	  cadera -> piernas (±0.5, 2, 0)
	Cada pieza del cuerpo va con su hueso: "head" con la cabeza, "arm" con su
	brazo (side), "leg" con su pierna, lo demás con el torso.

	LA POSE: unos números (ángulos en radianes) que cada movimiento da en
	cada instante:
	  ry rz      bajar o adelantar todo el cuerpo (agacharse, sentarse)
	  tp ty tr   el torso (inclinarse, girar, ladearse) desde la cadera
	  hp hy hr   la cabeza
	  rap ray raa / lap lay laa   brazo derecho / izquierdo: hacia delante
	             (positivo = hacia delante y arriba), giro, y separarse del
	             cuerpo (positivo = hacia fuera)
	  rlp rla / llp lla           piernas: hacia delante, y abrirse
	Al cambiar de movimiento se MEZCLA con el anterior (0,3 s): nada salta.

	LOS MOVIMIENTOS (CLIPS): idle (respira, cambia el peso, mira alrededor),
	walk, wave, pet, feed (mete la mano al bolsillo, saca la comida, la
	ofrece, el animal se la come), brush, milk (sentado en un taburete con su
	cubo), eggs (con la cesta), shear, fetch (lanza el palo), ride (a
	horcajadas con las riendas) y los OFICIOS: rake, hoe, water, chop,
	icepick, sweep, shovel, pan, lasso, binoculars, machete, pick.

	LOS OBJETOS: de cubitos, como el resto del juego (OBJETOS); van en la mano
	derecha (o en el suelo: taburete, cubo) y aparecen y desaparecen cuando
	toca.
]]
local AnimNoob = {}

local sin, cos, abs, clamp, pi = math.sin, math.cos, math.abs, math.clamp, math.pi
local V = Vector3.new
local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end
local function lerp(a, b, t)
	return a + (b - a) * t
end
-- suave de 0 a 1 entre t0 y t1
local function ease(t, t0, t1)
	local x = clamp((t - t0) / (t1 - t0), 0, 1)
	return x * x * (3 - 2 * x)
end

local KEYS = { "ry", "rz", "tp", "ty", "tr", "hp", "hy", "hr", "rap", "ray", "raa", "lap", "lay", "laa", "rlp", "rla", "llp", "lla" }

----------------------------------------------------------------------
-- LOS OBJETOS (cada pieza: tamaño, posición y giro respecto al puño, color,
-- material). El puño: el centro de la mano (al final del brazo), con -Y a lo
-- largo del brazo; un mango "en el puño" va a lo largo de Z.
----------------------------------------------------------------------
local M = Enum.Material
local function pz(size, pos, color, mat, rot)
	return { size = size, cf = CFrame.new(pos) * (rot or CFrame.new()), color = color, mat = mat or M.SmoothPlastic }
end
local MADERA, MADERA2, HIERRO = rgb(128, 92, 62), rgb(104, 74, 50), rgb(120, 122, 130)
local A = CFrame.Angles
AnimNoob.OBJETOS = {
	-- la comida (en la palma, un poco por delante)
	manzana = { pz(V(0.55, 0.5, 0.55), V(0, -0.35, -0.2), rgb(196, 52, 48)), pz(V(0.08, 0.2, 0.08), V(0, -0.05, -0.2), rgb(90, 60, 40)), pz(V(0.2, 0.06, 0.12), V(0.1, -0.04, -0.2), rgb(90, 150, 70)) },
	zanahoria = { pz(V(0.28, 0.28, 0.8), V(0, -0.3, -0.45), rgb(232, 124, 44)), pz(V(0.18, 0.18, 0.3), V(0, -0.3, -0.95), rgb(222, 110, 40)), pz(V(0.3, 0.3, 0.3), V(0, -0.3, 0), rgb(90, 150, 70)) },
	heno = { pz(V(0.6, 0.35, 0.9), V(0, -0.3, -0.3), rgb(214, 186, 108), M.Grass), pz(V(0.62, 0.1, 0.92), V(0, -0.15, -0.3), rgb(196, 166, 92), M.Grass) },
	hueso = { pz(V(0.2, 0.2, 0.9), V(0, -0.3, -0.35), rgb(236, 230, 212)), pz(V(0.35, 0.3, 0.25), V(0, -0.3, 0.1), rgb(236, 230, 212)), pz(V(0.35, 0.3, 0.25), V(0, -0.3, -0.8), rgb(236, 230, 212)) },
	pescado = { pz(V(0.25, 0.4, 0.9), V(0, -0.3, -0.35), rgb(150, 170, 190), M.Metal), pz(V(0.08, 0.45, 0.3), V(0, -0.3, 0.2), rgb(120, 140, 160), M.Metal) },
	maiz = { pz(V(0.32, 0.32, 0.8), V(0, -0.3, -0.35), rgb(236, 200, 70)), pz(V(0.36, 0.2, 0.4), V(0, -0.3, 0.1), rgb(110, 150, 70)) },
	platano = { pz(V(0.25, 0.25, 0.75), V(0, -0.3, -0.35), rgb(240, 214, 80), M.SmoothPlastic, A(0.3, 0, 0)), pz(V(0.1, 0.1, 0.15), V(0, -0.2, 0.05), rgb(90, 70, 40)) },
	bambu = { pz(V(0.2, 0.2, 1.4), V(0, -0.3, -0.5), rgb(150, 170, 90)), pz(V(0.35, 0.06, 0.6), V(0.15, -0.2, -1.1), rgb(90, 140, 70)), pz(V(0.35, 0.06, 0.5), V(-0.15, -0.2, -0.9), rgb(80, 130, 64)) },
	hojas = { pz(V(0.15, 0.15, 0.7), V(0, -0.3, -0.25), rgb(100, 80, 54)), pz(V(0.7, 0.08, 0.5), V(0, -0.25, -0.7), rgb(96, 150, 70), M.Grass), pz(V(0.5, 0.08, 0.4), V(0.1, -0.15, -0.5), rgb(110, 160, 80), M.Grass) },
	sandia = { pz(V(0.7, 0.4, 0.5), V(0, -0.35, -0.3), rgb(214, 70, 66)), pz(V(0.72, 0.12, 0.52), V(0, -0.58, -0.3), rgb(80, 140, 70)) },
	huevo = { pz(V(0.3, 0.38, 0.3), V(0, -0.3, -0.1), rgb(240, 232, 214)) },
	-- herramientas de las tareas
	cepillo = { pz(V(0.4, 0.25, 0.9), V(0, -0.3, -0.2), MADERA), pz(V(0.42, 0.22, 0.85), V(0, -0.52, -0.2), rgb(70, 56, 46), M.Fabric) },
	tijeras = { pz(V(0.12, 0.15, 0.9), V(0.08, -0.3, -0.45), HIERRO, M.Metal, A(0, 0.15, 0)), pz(V(0.12, 0.15, 0.9), V(-0.08, -0.3, -0.45), HIERRO, M.Metal, A(0, -0.15, 0)), pz(V(0.4, 0.2, 0.3), V(0, -0.3, 0.05), rgb(176, 60, 50)) },
	palo = { pz(V(0.18, 0.18, 1.8), V(0, -0.3, -0.5), MADERA2) },
	cesta = { pz(V(1, 0.6, 0.8), V(0, -0.55, -0.3), rgb(170, 128, 76), M.WoodPlanks), pz(V(0.1, 0.6, 0.1), V(0.45, -0.1, -0.3), rgb(150, 110, 66)), pz(V(0.1, 0.6, 0.1), V(-0.45, -0.1, -0.3), rgb(150, 110, 66)), pz(V(0.25, 0.3, 0.25), V(0.15, -0.25, -0.35), rgb(240, 232, 214)), pz(V(0.25, 0.3, 0.25), V(-0.2, -0.25, -0.2), rgb(236, 222, 200)) },
	prismaticos = { pz(V(0.28, 0.28, 0.5), V(0.18, -0.1, -0.35), rgb(40, 40, 44), M.Metal), pz(V(0.28, 0.28, 0.5), V(-0.42, -0.1, -0.35), rgb(40, 40, 44), M.Metal), pz(V(0.4, 0.12, 0.2), V(-0.12, -0.1, -0.35), rgb(60, 60, 64), M.Metal) },
	-- los oficios: el mango a lo largo de Z, la mano a ~2/3
	rastrillo = { pz(V(0.15, 0.15, 4.4), V(0, -0.2, -1.2), MADERA), pz(V(1.6, 0.15, 0.15), V(0, -0.2, -3.35), HIERRO, M.Metal), pz(V(0.08, 0.45, 0.08), V(-0.6, -0.4, -3.35), HIERRO, M.Metal), pz(V(0.08, 0.45, 0.08), V(-0.2, -0.4, -3.35), HIERRO, M.Metal), pz(V(0.08, 0.45, 0.08), V(0.2, -0.4, -3.35), HIERRO, M.Metal), pz(V(0.08, 0.45, 0.08), V(0.6, -0.4, -3.35), HIERRO, M.Metal) },
	azada = { pz(V(0.15, 0.15, 4), V(0, -0.2, -1), MADERA), pz(V(0.7, 0.6, 0.1), V(0, -0.45, -3), HIERRO, M.Metal) },
	regadera = { pz(V(0.8, 0.8, 0.9), V(0, -0.8, -0.2), rgb(96, 140, 110), M.Metal), pz(V(0.12, 0.5, 0.12), V(0, -0.2, -0.2), rgb(80, 120, 96), M.Metal), pz(V(0.15, 0.15, 0.8), V(0, -0.7, -0.95), rgb(96, 140, 110), M.Metal, A(-0.5, 0, 0)), pz(V(0.25, 0.25, 0.12), V(0, -0.55, -1.32), rgb(80, 120, 96), M.Metal) },
	hacha = { pz(V(0.15, 0.15, 2.6), V(0, -0.2, -0.6), MADERA), pz(V(0.12, 0.7, 0.6), V(0, -0.45, -1.75), HIERRO, M.Metal) },
	pico = { pz(V(0.15, 0.15, 2.6), V(0, -0.2, -0.6), MADERA), pz(V(0.12, 1.4, 0.18), V(0, -0.2, -1.8), rgb(150, 156, 166), M.Metal) },
	escoba = { pz(V(0.15, 0.15, 3.6), V(0, -0.2, -1), MADERA), pz(V(0.8, 0.25, 0.7), V(0, -0.2, -3), rgb(196, 166, 92), M.Grass) },
	pala = { pz(V(0.15, 0.15, 3.4), V(0, -0.2, -1), MADERA), pz(V(0.6, 0.1, 0.8), V(0, -0.2, -2.9), HIERRO, M.Metal) },
	batea = { pz(V(1.3, 0.15, 1.3), V(0, -0.35, -0.6), rgb(84, 80, 84), M.Metal), pz(V(1.4, 0.2, 0.1), V(0, -0.27, -1.25), rgb(70, 66, 70), M.Metal), pz(V(1.4, 0.2, 0.1), V(0, -0.27, 0.05), rgb(70, 66, 70), M.Metal) },
	lazo = { pz(V(0.15, 0.15, 1.2), V(0, -0.2, -0.4), rgb(196, 170, 120), M.Fabric) },
	machete = { pz(V(0.15, 0.2, 0.5), V(0, -0.2, 0), rgb(60, 44, 36)), pz(V(0.08, 0.35, 1.6), V(0, -0.25, -1), rgb(176, 180, 186), M.Metal) },
}
AnimNoob.OBJETOS.cesta_izq = AnimNoob.OBJETOS.cesta
-- el lazo: un aro de cuerda por encima de la mano (gira con el movimiento)
for k = 0, 9 do
	local ang = k / 10 * math.pi * 2
	table.insert(AnimNoob.OBJETOS.lazo, pz(V(0.14, 0.14, 0.8), V(math.cos(ang) * 1.25, -1.6, math.sin(ang) * 1.25), rgb(196, 170, 120), M.Fabric, A(0, -ang, 0)))
end
-- Las herramientas largas siguen la línea del brazo (el mango sale del puño
-- hacia abajo, -Y): con los brazos al frente, la cabeza toca el suelo delante;
-- arriba, queda por encima de la cabeza (al tomar impulso).
for _, nombre in ipairs({ "rastrillo", "azada", "hacha", "pico", "escoba", "pala", "machete", "palo" }) do
	for _, d in ipairs(AnimNoob.OBJETOS[nombre]) do
		d.cf = CFrame.Angles(-math.pi / 2, 0, 0) * d.cf
	end
end
-- lo que va en el suelo (respecto a los pies del noob)
AnimNoob.SUELO = {
	taburete = { pz(V(0.9, 0.12, 0.9), V(0, 1.2, 0.2), MADERA), pz(V(0.12, 1.15, 0.12), V(0.3, 0.6, 0.5), MADERA2), pz(V(0.12, 1.15, 0.12), V(-0.3, 0.6, 0.5), MADERA2), pz(V(0.12, 1.15, 0.12), V(0, 0.6, -0.1), MADERA2) },
	cubo = { pz(V(0.9, 0.9, 0.9), V(0, 0.45, -1.6), rgb(150, 150, 156), M.Metal), pz(V(0.75, 0.05, 0.75), V(0, 0.75, -1.6), rgb(244, 242, 236)) },
	leno = { pz(V(1.2, 0.9, 1.2), V(0, 0.45, -2.6), rgb(110, 80, 56), M.Wood), pz(V(0.5, 0.5, 1.6), V(0.15, 1.15, -2.6), rgb(150, 110, 74), M.Wood) },
	hielo = { pz(V(1.6, 0.8, 1.4), V(0, 0.4, -2.9), rgb(186, 216, 232), M.Ice), pz(V(0.6, 0.4, 0.5), V(0.7, 0.2, -2.2), rgb(200, 226, 240), M.Ice) },
	saco = { pz(V(0.9, 1.1, 0.8), V(1.6, 0.55, -0.4), rgb(176, 150, 104), M.Fabric), pz(V(0.5, 0.25, 0.5), V(1.6, 1.2, -0.4), rgb(150, 126, 86), M.Fabric) },
}
-- la comida de cada animal
AnimNoob.COMIDA = {
	vaca = "heno", oveja = "heno", cabra = "heno", camello = "heno", caballo = "zanahoria", mustang = "zanahoria",
	conejo = "zanahoria", reno = "zanahoria", liebre = "zanahoria", perro = "hueso", gato = "pescado",
	pinguino = "pescado", foca = "pescado", osopolar = "pescado", cerdo = "manzana", gallina = "maiz",
	panda = "bambu", pandita = "bambu", mono = "platano", jirafa = "hojas", elefante = "sandia",
}

----------------------------------------------------------------------
-- LOS MOVIMIENTOS. Cada uno: f(t, a, c) -> pose (claves que falten = 0) y,
-- si toca, qué lleva en la mano (mano) o en el suelo (suelo). t = segundos
-- desde que empezó; c = el contexto (alto del animal, si se mueve...).
----------------------------------------------------------------------
local C = {}

function C.idle(t, a)
	local ph = a.phase or 0
	local b = sin(t * 2.1 + ph)
	return {
		ry = b * 0.025,
		tp = 0.03 + b * 0.015,
		tr = sin(t * 0.37 + ph) * 0.03,
		hy = sin(t * 0.31 + ph) * sin(t * 0.13 + ph * 2) * 0.7,
		hp = sin(t * 0.23 + ph) * 0.08 - 0.03,
		rap = 0.05 + sin(t * 1.05 + ph) * 0.04,
		lap = 0.05 + sin(t * 1.05 + ph + 1) * 0.04,
		raa = 0.07,
		laa = 0.07,
		rla = 0.04,
		lla = 0.04,
	}
end

function C.walk(t, a, c)
	local ph = a.phase or 0
	local f = 8.5 * (c.paso or 1)
	local s = sin(t * f + ph)
	return {
		ry = abs(sin(t * f + ph)) * 0.12 - 0.04,
		tp = 0.07,
		ty = s * 0.08,
		hy = -s * 0.05,
		hp = -0.03,
		rap = -s * 0.6,
		lap = s * 0.6,
		raa = 0.06,
		laa = 0.06,
		rlp = s * 0.62,
		llp = -s * 0.62,
	}
end

function C.wave(t, a)
	local p = C.idle(t, a)
	local u = ease(t, 0, 0.3)
	p.rap = lerp(p.rap, 2.75, u)
	p.raa = lerp(p.raa, 0.35 + sin(t * 9) * 0.35, u)
	p.hy = 0
	p.tr = -0.05
	return p
end

function C.pet(t, a, c)
	local low = c.bajo
	local s = sin(t * 3.6)
	return {
		ry = low and -0.85 or -0.12,
		tp = low and 0.55 or 0.35,
		hp = 0.35,
		rap = (low and 0.75 or 1.05) + s * 0.22,
		ray = -0.15,
		raa = -0.12 + s * 0.05,
		lap = 0.25,
		laa = 0.1,
		rlp = low and 1.1 or -0.08,
		llp = low and 0.6 or 0.18,
	}
end

-- dar de comer: bolsillo -> sacar -> ofrecer -> se lo come -> vuelve
function C.feed(t, a, c)
	local low = c.bajo
	local bolsillo = ease(t, 0, 0.45) * (1 - ease(t, 0.5, 1.0))
	local ofrece = ease(t, 0.55, 1.15) * (1 - ease(t, 3.5, 4.1))
	local p = {
		ry = (low and -0.85 or -0.08) * ofrece,
		tp = 0.05 + (low and 0.5 or 0.25) * ofrece,
		hp = 0.3 * ofrece + 0.1 * bolsillo,
		hy = -0.2 * bolsillo,
		rap = -0.35 * bolsillo + (low and 0.95 or 1.4) * ofrece + sin(t * 5) * 0.04 * ofrece,
		raa = 0.35 * bolsillo - 0.05 * ofrece,
		ray = 0.15 * ofrece,
		lap = 0.1,
		laa = 0.08,
		rlp = (low and 1.0 or 0) * ofrece,
		llp = (low and 0.55 or 0.12) * ofrece,
	}
	-- la comida: aparece al sacar la mano del bolsillo; al final, mordida
	local mano = nil
	if t > 0.5 and t < 3.4 then
		mano = { c.comida or "manzana", t > 2.9 and (1 - ease(t, 2.9, 3.35)) or 1 }
	end
	return p, mano
end

function C.brush(t, a, c)
	local s = sin(t * 3)
	return {
		ry = -0.08,
		tp = 0.22,
		ty = s * 0.12,
		hp = 0.18,
		rap = 1.25 + cos(t * 3) * 0.12,
		ray = s * 0.35,
		raa = -0.1 + s * 0.12,
		lap = 0.35,
		laa = 0.15,
		llp = 0.2,
		rlp = -0.1,
	}, { "cepillo", 1 }
end

-- ordeñar: sentado en un taburete, el cubo delante, las manos se turnan
function C.milk(t, a, c)
	local s = sin(t * 7)
	return {
		ry = -0.95,
		tp = 0.35,
		hp = 0.25,
		rap = 0.95 + s * 0.25,
		lap = 0.95 - s * 0.25,
		raa = -0.15,
		laa = -0.15,
		rlp = 1.45,
		llp = 1.45,
		rla = 0.18,
		lla = 0.18,
	}, nil, { "taburete", "cubo" }
end

-- recoger huevos: se agacha, coge, lo deja en la cesta (mano izquierda)
function C.eggs(t, a, c)
	local ciclo = t % 2.6
	local abajo = ease(ciclo, 0.1, 0.8) * (1 - ease(ciclo, 1.2, 1.8))
	return {
		ry = -0.35 * abajo,
		tp = 0.15 + 0.75 * abajo,
		hp = 0.4 * abajo,
		rap = 0.6 + 0.9 * abajo,
		ray = -0.35 * (1 - abajo),
		raa = -0.1,
		lap = 0.55,
		laa = -0.15,
		rlp = 0.35 * abajo,
		llp = -0.15 * abajo,
	}, (ciclo > 1.0 and ciclo < 2.0) and { "huevo", 1 } or nil, { "cesta_izq" }
end

function C.shear(t, a, c)
	local s = sin(t * 12)
	return {
		ry = -0.15,
		tp = 0.3,
		ty = sin(t * 0.8) * 0.15,
		hp = 0.3,
		rap = 1.15 + s * 0.05,
		ray = s * 0.08,
		raa = -0.25,
		lap = 1.05,
		laa = -0.28,
		llp = 0.2,
	}, { "tijeras", 1 }
end

-- lanzar el palo: arriba atrás, ¡suelta!, y lo mira volar
function C.fetch(t, a, c)
	local ciclo = t % 3
	local arriba = ease(ciclo, 0, 0.6) * (1 - ease(ciclo, 0.62, 0.8))
	local suelta = ease(ciclo, 0.62, 0.8) * (1 - ease(ciclo, 1.6, 2.4))
	return {
		tp = -0.15 * arriba + 0.3 * suelta,
		ty = 0.3 * arriba - 0.2 * suelta,
		hp = -0.25 * suelta,
		rap = 2.9 * arriba + 0.7 * suelta,
		raa = 0.2 * arriba,
		lap = 0.6 * arriba + 0.2,
		laa = 0.1,
		rlp = -0.2 * arriba + 0.25 * suelta,
		llp = 0.3 * arriba - 0.1 * suelta,
	}, ciclo < 0.72 and { "palo", 1 } or nil
end

-- montar: a horcajadas, las riendas en las dos manos, se mece con el paso
function C.ride(t, a, c)
	local mueve = c.montura_mueve and 1 or 0
	local bob = abs(sin(t * 7)) * 0.14 * mueve
	return {
		ry = bob,
		tp = 0.1 + 0.05 * mueve,
		hp = -0.06,
		hy = sin(t * 0.4) * 0.25 * (1 - mueve),
		rap = 0.7 + sin(t * 7) * 0.06 * mueve,
		lap = 0.7 + sin(t * 7) * 0.06 * mueve,
		raa = -0.28,
		laa = -0.28,
		rlp = 0.35,
		llp = 0.35,
		rla = 0.5,
		lla = 0.5,
	}
end

-- LOS OFICIOS
function C.rake(t)
	local s = sin(t * 2.2)
	return { ry = -0.1, tp = 0.3, ty = 0.15, hp = 0.25, rap = 0.85 + s * 0.35, ray = -0.2, raa = -0.2, lap = 0.65 + s * 0.35, lay = 0.25, laa = -0.15, rlp = -0.1 + s * 0.08, llp = 0.25 }, { "rastrillo", 1 }
end
function C.hoe(t)
	local ciclo = t % 1.8
	local arriba = ease(ciclo, 0, 0.8) * (1 - ease(ciclo, 0.85, 1.05))
	return { ry = -0.1, tp = 0.1 + 0.4 * (1 - arriba), hp = 0.2, rap = 0.6 + 1.9 * arriba, lap = 0.5 + 1.9 * arriba, raa = -0.22, laa = -0.22, llp = 0.25, rlp = -0.1 }, { "azada", 1 }
end
function C.water(t)
	local s = sin(t * 1.2)
	return { tp = 0.12, ty = s * 0.25, hp = 0.3, hy = s * 0.2, rap = 0.85, raa = 0.05, lap = 0.15, laa = 0.1, llp = 0.12 }, { "regadera", 1 }
end
function C.chop(t)
	local ciclo = t % 1.7
	local arriba = ease(ciclo, 0, 0.85) * (1 - ease(ciclo, 0.88, 1.02))
	return { ry = -0.1, tp = -0.12 * arriba + 0.42 * (1 - arriba), hp = 0.2, rap = 0.55 + 2.45 * arriba, lap = 0.5 + 2.45 * arriba, raa = -0.18, laa = -0.18, llp = 0.3, rlp = -0.15 }, { "hacha", 1 }, { "leno" }
end
function C.icepick(t)
	local ciclo = t % 1.5
	local arriba = ease(ciclo, 0, 0.75) * (1 - ease(ciclo, 0.78, 0.92))
	return { ry = -0.35, tp = 0.55 * (1 - arriba) + 0.1, hp = 0.3, rap = 0.45 + 2.3 * arriba, lap = 0.4 + 2.3 * arriba, raa = -0.18, laa = -0.18, llp = 0.55, rlp = -0.1 }, { "pico", 1 }, { "hielo" }
end
function C.sweep(t)
	local s = sin(t * 2.6)
	return { tp = 0.2, ty = s * 0.35, hp = 0.25, rap = 0.6 + s * 0.15, ray = s * 0.3, raa = -0.15, lap = 0.35, laa = -0.1, llp = 0.15 }, { "escoba", 1 }
end
function C.shovel(t)
	local ciclo = t % 2.4
	local mete = ease(ciclo, 0, 0.5) * (1 - ease(ciclo, 0.7, 1.1))
	local tira = ease(ciclo, 1.1, 1.5) * (1 - ease(ciclo, 1.7, 2.3))
	return { ry = -0.25 * mete, tp = 0.2 + 0.4 * mete, ty = -0.6 * tira, hp = 0.2, rap = 0.8 + 0.6 * tira, lap = 0.95 + 0.4 * tira, raa = -0.2, laa = -0.15, llp = 0.35, rlp = 0.1 * mete }, { "pala", 1 }, { "saco" }
end
function C.pan(t)
	return { ry = -0.95, tp = 0.35, hp = 0.35, rap = 0.95 + cos(t * 6) * 0.1, ray = sin(t * 6) * 0.15, lap = 0.95 + cos(t * 6) * 0.1, lay = sin(t * 6) * 0.15, raa = -0.25, laa = -0.25, rlp = 1.45, llp = 1.45, rla = 0.2, lla = 0.2 }, { "batea", 1 }
end
function C.lasso(t)
	return { tp = -0.05, tr = 0.05, hp = -0.25, rap = 2.85, raa = 0.25 + sin(t * 8) * 0.2, ray = cos(t * 8) * 0.25, lap = 0.35, laa = 0.15, llp = 0.15 }, { "lazo", 1, spin = t * 8 }
end
function C.binoculars(t)
	return { tp = -0.04, hp = -0.08, hy = sin(t * 0.45) * 0.55, ty = sin(t * 0.45) * 0.25, rap = 2.0, raa = -0.62, lap = 2.0, laa = -0.62, llp = 0.1 }, { "prismaticos", 1 }
end
function C.machete(t)
	local ciclo = t % 1.4
	local golpe = ease(ciclo, 0.5, 0.75)
	return { tp = 0.2, ty = 0.5 - 1.0 * golpe, hp = 0.15, rap = 1.4, ray = 0.9 - 1.6 * golpe, raa = 0.1, lap = 0.3, laa = 0.1, llp = 0.2 }, { "machete", 1 }
end
-- coger fruta de un árbol: arriba, coge, a la cesta
function C.pick(t)
	local ciclo = t % 2.8
	local arriba = ease(ciclo, 0.1, 0.8) * (1 - ease(ciclo, 1.3, 1.9))
	return { tp = -0.1 * arriba + 0.1, hp = -0.5 * arriba + 0.2, rap = 0.6 + 2.3 * arriba, raa = 0.05, lap = 0.55, laa = -0.15 }, (ciclo > 1.2 and ciclo < 2.2) and { "manzana", 1 } or nil, { "cesta_izq" }
end

AnimNoob.CLIPS = C
AnimNoob.OFICIOS = { "rake", "hoe", "water", "chop", "icepick", "sweep", "shovel", "pan", "lasso", "binoculars", "machete", "pick" }

----------------------------------------------------------------------
-- EL CUERPO
----------------------------------------------------------------------
-- st = AnimNoob.nuevo(body): body es el de LobbyFauna (rest, role, side).
function AnimNoob.nuevo(body)
	local st = { body = body, bones = {}, props = {}, pose = nil, clip = nil, desde = 0 }
	for p, rest in pairs(body.rest) do
		local role, side = body.role[p], body.side[p]
		local bone = "torso"
		if role == "head" or role == "eye" or role == "ear" then
			bone = "head"
		elseif role == "arm" then
			bone = (side or 1) == 1 and "ra" or "la"
		elseif role == "leg" then
			bone = (side or 1) == 1 and "rl" or "ll"
		end
		st.bones[p] = bone
	end
	return st
end

-- la posición de reposo de cada hueso (en el espacio del noob)
local REST = {
	torso = CFrame.new(0, 3, 0),
	head = CFrame.new(0, 4.5, 0),
	ra = CFrame.new(1.5, 3, 0),
	la = CFrame.new(-1.5, 3, 0),
	rl = CFrame.new(0.5, 1, 0),
	ll = CFrame.new(-0.5, 1, 0),
}
local INV = {}
for k, v in pairs(REST) do
	INV[k] = v:Inverse()
end

local function brazo(torsoW, s, pitch, yaw, abd)
	return torsoW * CFrame.new(s * 1.5, 0.8, 0) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, 0) * CFrame.Angles(0, 0, s * abd) * CFrame.new(0, -0.8, 0)
end

-- Las CFrames de los 6 huesos en el mundo, para una pose y una base.
function AnimNoob.huesos(base, p)
	local root = base * CFrame.new(0, p.ry or 0, p.rz or 0)
	local hip = root * CFrame.new(0, 2, 0)
	local torsoW = hip * CFrame.Angles(0, p.ty or 0, 0) * CFrame.Angles(-(p.tp or 0), 0, p.tr or 0) * CFrame.new(0, 1, 0)
	local head = torsoW * CFrame.new(0, 1, 0) * CFrame.Angles(0, p.hy or 0, 0) * CFrame.Angles(-(p.hp or 0), 0, p.hr or 0) * CFrame.new(0, 0.5, 0)
	local ra = brazo(torsoW, 1, p.rap or 0, p.ray or 0, p.raa or 0)
	local la = brazo(torsoW, -1, p.lap or 0, p.lay or 0, p.laa or 0)
	local rl = root * CFrame.new(0.5, 2, 0) * CFrame.Angles(p.rlp or 0, 0, 0) * CFrame.Angles(0, 0, p.rla or 0) * CFrame.new(0, -1, 0)
	local ll = root * CFrame.new(-0.5, 2, 0) * CFrame.Angles(p.llp or 0, 0, 0) * CFrame.Angles(0, 0, -(p.lla or 0)) * CFrame.new(0, -1, 0)
	return { torso = torsoW, head = head, ra = ra, la = la, rl = rl, ll = ll }
end

-- un objeto (se arma la primera vez; luego se enseña o se esconde)
local function objeto(st, nombre, lista, modelo)
	local o = st.props[nombre]
	if o then
		return o
	end
	local def = lista[nombre]
	if not def then
		return nil
	end
	o = { piezas = {}, visible = false, modelo = Instance.new("Model") }
	o.modelo.Name = "Objeto_" .. nombre
	for _, d in ipairs(def) do
		local p = Instance.new("Part")
		p.Size = d.size
		p.Color = d.color
		p.Material = d.mat
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = o.modelo
		table.insert(o.piezas, { p, d.cf, d.size })
	end
	st.props[nombre] = o
	local _ = modelo
	return o
end

-- Pone al noob: mezcla la pose del clip con la anterior, mueve el cuerpo y los
-- objetos. a: el noob de LobbyFauna (pos, yaw, liftY, hidden, clip, ...);
-- c: el contexto del clip; base: su CFrame en el mundo (pies). Devuelve nada:
-- añade a outP/outC lo que hay que mover.
function AnimNoob.poner(st, a, now, base, c, outP, outC)
	local nombre = a.clip or "idle"
	if nombre ~= st.clip then
		st.desdePose = st.pose
		st.clip = nombre
		st.desde = a.clipT0 or now
		st.mezcla0 = now
	end
	local f = C[nombre] or C.idle
	local p, mano, suelo = f(now - st.desde, a, c)
	-- mezcla con la pose anterior (0,3 s)
	local m = st.desdePose and clamp((now - (st.mezcla0 or now)) / 0.3, 0, 1) or 1
	if m < 1 then
		local q = {}
		for _, k in ipairs(KEYS) do
			q[k] = lerp(st.desdePose[k] or 0, p[k] or 0, m)
		end
		p = q
	end
	st.pose = p
	local H = AnimNoob.huesos(base, p)
	for part, bone in pairs(st.bones) do
		table.insert(outP, part)
		table.insert(outC, H[bone] * INV[bone] * st.body.rest[part])
	end
	-- los objetos: los que no tocan, fuera
	local quiere = {}
	if mano then
		quiere[mano[1]] = { "mano", mano[2], mano.spin }
	end
	for _, s in ipairs(suelo or {}) do
		quiere[s] = { "suelo", 1 }
	end
	for nombreO, o in pairs(st.props) do
		if not quiere[nombreO] and o.visible then
			o.visible = false
			o.modelo.Parent = nil
		end
	end
	for nombreO, q in pairs(quiere) do
		local lista = q[1] == "mano" and AnimNoob.OBJETOS or AnimNoob.SUELO
		local real = nombreO
		local enIzq = false
		if nombreO == "cesta_izq" then
			lista, real, enIzq = AnimNoob.OBJETOS, "cesta", true
		end
		local o = objeto(st, nombreO, lista)
		local _ = real
		if o then
			if not o.visible then
				o.visible = true
				o.modelo.Parent = st.body.model
			end
			local ref
			if q[1] == "mano" or enIzq then
				local arm = enIzq and H.la or H.ra
				ref = arm * CFrame.new(0, -0.85, 0)
				if q[3] then
					ref *= CFrame.Angles(0, q[3], 0)
				end
			else
				-- en el suelo: los pies del noob, sin su agacharse
				ref = base
			end
			local esc = q[2] or 1
			for _, it in ipairs(o.piezas) do
				local part, cf, size = it[1], it[2], it[3]
				if esc < 0.999 then
					part.Size = size * math.max(0.05, esc)
				elseif part.Size ~= size then
					part.Size = size
				end
				table.insert(outP, part)
				table.insert(outC, ref * cf)
			end
		end
	end
end

return AnimNoob
