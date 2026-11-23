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


----------------------------------------------------------------------
-- (22/11/2026, segunda tanda: "que cada zona se sienta como su mini
-- pueblito con vida") MÁS OBJETOS Y MÁS MOVIMIENTOS: carretillas, cargar
-- sacos, tablones, leña, cubos y jarras; tiro al blanco, guitarra, charlar,
-- sentarse, leer, pescar, cocinar, pintar la valla, martillar, echar grano,
-- bolas de nieve, patinar, taichí, meditar, té, fotos, dibujar, mapa,
-- excavar, tambor, bailar, señalar y malvaviscos.
----------------------------------------------------------------------
local O, SU = AnimNoob.OBJETOS, AnimNoob.SUELO
local METAL = rgb(60, 58, 62)
-- (en la mano: el puño; -Y sigue el brazo)
O.revolver = { pz(V(0.25, 0.45, 0.22), V(0, -0.2, 0.05), rgb(90, 64, 44)), pz(V(0.32, 0.32, 0.32), V(0, -0.45, -0.12), METAL, M.Metal), pz(V(0.16, 0.8, 0.16), V(0, -0.85, -0.12), METAL, M.Metal) }
O.fogonazo = { pz(V(0.45, 0.45, 0.45), V(0, -1.4, -0.12), rgb(255, 214, 120), M.Neon) }
O.cana = { pz(V(0.12, 0.12, 5), V(0, -0.1, -2.4), rgb(120, 92, 60)), pz(V(0.25, 0.25, 0.25), V(0, -0.15, 0.1), rgb(70, 70, 76), M.Metal),
	pz(V(0.04, 0.04, 4), V(0, -0.1, -4.9) + V(0, -0.54, -0.84) * 2, rgb(236, 236, 236), M.SmoothPlastic, CFrame.lookAt(Vector3.zero, V(0, -0.54, -0.84)) - Vector3.zero) }
O.brocha = { pz(V(0.15, 0.6, 0.15), V(0, -0.35, 0), MADERA), pz(V(0.4, 0.3, 0.2), V(0, -0.75, 0), rgb(236, 232, 222)) }
O.martillo = { pz(V(0.15, 1.2, 0.15), V(0, -0.45, 0), MADERA), pz(V(0.6, 0.3, 0.3), V(0, -1.0, 0), METAL, M.Metal) }
O.bola_nieve = { pz(V(0.5, 0.5, 0.5), V(0, -0.35, -0.15), rgb(240, 244, 250), M.Snow) }
O.malvavisco = { pz(V(0.1, 2.6, 0.1), V(0, -1.3, 0), MADERA2), pz(V(0.35, 0.4, 0.35), V(0, -2.65, 0), rgb(246, 236, 220)) }
O.taza = { pz(V(0.35, 0.4, 0.35), V(0, -0.3, -0.15), rgb(236, 232, 222)), pz(V(0.28, 0.05, 0.28), V(0, -0.1, -0.15), rgb(150, 110, 60)) }
O.lapiz = { pz(V(0.08, 0.6, 0.08), V(0, -0.35, -0.05), rgb(214, 170, 60)) }
O.libreta = { pz(V(0.8, 0.12, 1), V(0, -0.25, -0.35), rgb(150, 110, 74)), pz(V(0.72, 0.13, 0.9), V(0, -0.25, -0.35), rgb(240, 232, 210)) }
O.cubo_mano = { pz(V(0.75, 0.75, 0.75), V(0, -0.85, 0), rgb(150, 150, 156), M.Metal), pz(V(0.6, 0.05, 0.6), V(0, -0.5, 0), rgb(110, 150, 180)), pz(V(0.08, 0.5, 0.08), V(0, -0.3, 0), METAL, M.Metal) }
O.bolsa_grano = { pz(V(0.6, 0.7, 0.5), V(0, -0.55, -0.1), rgb(196, 170, 120), M.Fabric), pz(V(0.4, 0.15, 0.35), V(0, -0.15, -0.1), rgb(214, 190, 110)) }
-- (en el torso: su centro; -Z delante)
O.guitarra = { pz(V(1.2, 1.4, 0.35), V(0.4, -0.5, -0.75), rgb(176, 112, 60), M.Wood, A(0, 0, 0.6)), pz(V(0.35, 0.35, 0.37), V(0.4, -0.5, -0.76), rgb(40, 30, 26), M.SmoothPlastic, A(0, 0, 0.6)), pz(V(1.9, 0.22, 0.16), V(-0.55, 0.2, -0.75), rgb(110, 74, 44), M.Wood, A(0, 0, 0.6)) }
O.libro = { pz(V(1.1, 0.12, 0.8), V(0, -0.1, -1.1), rgb(120, 50, 46), M.SmoothPlastic, A(-0.7, 0, 0)), pz(V(1.0, 0.13, 0.72), V(0, -0.08, -1.12), rgb(240, 232, 210), M.SmoothPlastic, A(-0.7, 0, 0)) }
O.mapa = { pz(V(1.7, 0.05, 1.2), V(0, 0.05, -1.15), rgb(226, 206, 160), M.SmoothPlastic, A(-0.9, 0, 0)), pz(V(0.5, 0.06, 0.06), V(-0.3, 0.1, -1.15), rgb(176, 70, 56), M.SmoothPlastic, A(-0.9, 0.4, 0)), pz(V(0.06, 0.06, 0.5), V(0.4, 0.05, -1.15), rgb(70, 110, 160), M.SmoothPlastic, A(-0.9, 0, 0)) }
O.saco_hombro = { pz(V(1.0, 0.8, 1.6), V(0.95, 1.25, 0.1), rgb(196, 170, 120), M.Fabric), pz(V(0.6, 0.3, 0.4), V(0.95, 1.4, 0.95), rgb(176, 150, 100), M.Fabric) }
O.tablones = { pz(V(0.45, 0.22, 4.2), V(0.95, 1.2, 0), MADERA, M.WoodPlanks), pz(V(0.45, 0.22, 4), V(0.95, 1.44, 0.1), MADERA2, M.WoodPlanks) }
O.lena = { pz(V(1.6, 0.4, 0.4), V(0, -0.35, -1.0), rgb(120, 86, 58), M.Wood), pz(V(1.5, 0.4, 0.4), V(0.05, 0.05, -1.05), rgb(130, 94, 62), M.Wood), pz(V(1.4, 0.4, 0.4), V(-0.05, -0.35, -1.45), rgb(110, 80, 54), M.Wood) }
-- (en la cabeza: su centro)
O.jarra = { pz(V(0.95, 0.9, 0.95), V(0, 1.15, 0), rgb(186, 110, 70)), pz(V(0.55, 0.35, 0.55), V(0, 1.75, 0), rgb(170, 100, 64)) }
O.camara = { pz(V(0.85, 0.55, 0.4), V(0, -0.05, -0.8), METAL, M.Metal), pz(V(0.4, 0.4, 0.35), V(0, -0.05, -1.1), rgb(30, 30, 34), M.Metal) }
O.flash = { pz(V(0.6, 0.6, 0.2), V(0, -0.05, -1.35), rgb(255, 252, 236), M.Neon) }
-- (en el suelo, respecto a los pies)
SU.dianas = {
	pz(V(4.5, 0.3, 0.3), V(0, 2.2, -10), MADERA, M.WoodPlanks), pz(V(0.3, 2.4, 0.3), V(-2, 1.2, -10), MADERA2), pz(V(0.3, 2.4, 0.3), V(2, 1.2, -10), MADERA2),
	pz(V(0.4, 0.6, 0.4), V(-1.3, 2.65, -10), rgb(176, 180, 186), M.Metal), pz(V(0.4, 0.6, 0.4), V(0, 2.65, -10), rgb(196, 70, 56), M.Metal), pz(V(0.4, 0.6, 0.4), V(1.3, 2.65, -10), rgb(176, 180, 186), M.Metal),
	pz(V(2.2, 2.2, 0.2), V(3.6, 2.1, -11), rgb(236, 230, 214)), pz(V(1.4, 1.4, 0.22), V(3.6, 2.1, -11), rgb(196, 70, 56)), pz(V(0.6, 0.6, 0.24), V(3.6, 2.1, -11), rgb(236, 230, 214)),
	pz(V(0.25, 2.2, 0.25), V(3.6, 1.0, -11.2), MADERA2),
}
SU.barril_asiento = { pz(V(1.2, 1.05, 1.2), V(0, 0.52, 0.35), rgb(130, 92, 62), M.WoodPlanks), pz(V(1.25, 0.12, 1.25), V(0, 0.3, 0.35), METAL, M.Metal), pz(V(1.25, 0.12, 1.25), V(0, 0.8, 0.35), METAL, M.Metal) }
SU.tambor = { pz(V(1.1, 1.0, 1.1), V(0, 0.95, -1.0), rgb(150, 90, 56), M.Wood), pz(V(1.12, 0.08, 1.12), V(0, 1.47, -1.0), rgb(226, 210, 176), M.Fabric) }
SU.olla = { pz(V(1.2, 0.85, 1.2), V(0, 0.95, -2.3), rgb(54, 52, 56), M.Metal), pz(V(1.0, 0.06, 1.0), V(0, 1.36, -2.3), rgb(196, 140, 70)), pz(V(0.7, 0.35, 0.7), V(0, 0.2, -2.3), rgb(255, 150, 60), M.Neon), pz(V(1.8, 0.3, 0.3), V(0, 0.15, -1.55), rgb(130, 126, 120), M.Slate), pz(V(1.8, 0.3, 0.3), V(0, 0.15, -3.05), rgb(130, 126, 120), M.Slate) }
SU.valla_pintar = { pz(V(3.6, 0.28, 0.2), V(0, 1.2, -1.9), rgb(236, 232, 222)), pz(V(3.6, 0.28, 0.2), V(0.9, 2.2, -1.9), rgb(150, 110, 74)), pz(V(1.8, 0.28, 0.2), V(-0.9, 2.2, -1.9), rgb(236, 232, 222)), pz(V(0.3, 2.6, 0.3), V(-1.8, 1.3, -1.9), MADERA2), pz(V(0.3, 2.6, 0.3), V(1.8, 1.3, -1.9), MADERA2), pz(V(0.5, 0.5, 0.5), V(1.1, 0.25, -1.2), rgb(150, 150, 156), M.Metal), pz(V(0.42, 0.05, 0.42), V(1.1, 0.5, -1.2), rgb(244, 242, 236)) }
SU.tablas = { pz(V(2.6, 0.22, 0.8), V(0, 0.11, -1.8), MADERA, M.WoodPlanks), pz(V(2.4, 0.22, 0.8), V(0.2, 0.33, -1.9), MADERA2, M.WoodPlanks), pz(V(0.3, 0.3, 0.3), V(-1.0, 0.15, -1.2), METAL, M.Metal) }
SU.huesos_excavar = { pz(V(2.2, 0.15, 1.4), V(0, 0.08, -1.9), rgb(214, 190, 140), M.Sand), pz(V(1.4, 0.25, 0.3), V(0.1, 0.2, -1.9), rgb(236, 230, 212)), pz(V(0.45, 0.35, 0.45), V(-0.75, 0.22, -1.8), rgb(236, 230, 212)), pz(V(0.15, 0.6, 0.15), V(0.9, 0.3, -1.4), MADERA2) }
local function carretilla(carga)
	local l = {
		pz(V(1.6, 0.7, 2.0), V(0, 1.15, -2.7), rgb(150, 150, 156), M.Metal),
		pz(V(1.4, 0.1, 1.8), V(0, 1.45, -2.7), rgb(90, 90, 96), M.Metal),
		pz(V(0.3, 1.0, 1.0), V(0, 0.5, -3.75), rgb(54, 52, 56), M.Metal),
		pz(V(0.14, 0.14, 2.0), V(0.6, 1.2, -1.35), MADERA, M.Wood),
		pz(V(0.14, 0.14, 2.0), V(-0.6, 1.2, -1.35), MADERA, M.Wood),
		pz(V(0.14, 0.75, 0.14), V(0.55, 0.4, -2.1), MADERA2),
		pz(V(0.14, 0.75, 0.14), V(-0.55, 0.4, -2.1), MADERA2),
	}
	for _, c in ipairs(carga or {}) do
		table.insert(l, c)
	end
	return l
end
SU.carretilla = carretilla()
SU.carretilla_heno = carretilla({ pz(V(1.4, 0.7, 1.7), V(0, 1.75, -2.7), rgb(214, 186, 108), M.Grass) })
SU.carretilla_lena = carretilla({ pz(V(1.3, 0.4, 0.4), V(0, 1.7, -2.4), rgb(120, 86, 58), M.Wood), pz(V(1.3, 0.4, 0.4), V(0, 1.7, -2.9), rgb(130, 94, 62), M.Wood), pz(V(1.3, 0.4, 0.4), V(0, 2.05, -2.65), rgb(110, 80, 54), M.Wood) })
SU.carretilla_tierra = carretilla({ pz(V(1.4, 0.5, 1.7), V(0, 1.65, -2.7), rgb(110, 80, 56), M.Ground) })
SU.carretilla_piedra = carretilla({ pz(V(0.7, 0.5, 0.6), V(0.3, 1.7, -2.5), rgb(150, 146, 136), M.Slate), pz(V(0.6, 0.5, 0.6), V(-0.3, 1.75, -2.95), rgb(130, 126, 120), M.Slate) })
SU.carretilla_nieve = carretilla({ pz(V(1.4, 0.6, 1.7), V(0, 1.7, -2.7), rgb(236, 240, 246), M.Snow) })
SU.carretilla_fruta = carretilla({ pz(V(1.4, 0.5, 1.7), V(0, 1.6, -2.7), rgb(176, 130, 80), M.WoodPlanks), pz(V(0.4, 0.4, 0.4), V(0.3, 1.95, -2.5), rgb(196, 52, 48)), pz(V(0.4, 0.4, 0.4), V(-0.3, 1.95, -2.9), rgb(236, 200, 70)) })

local function sentado(t, a)
	local ph = a.phase or 0
	return { ry = -0.95, tp = 0.08, hp = 0.05, hy = sin(t * 0.3 + ph) * 0.4, rap = 0.6, lap = 0.6, raa = -0.05, laa = -0.05, rlp = 1.45, llp = 1.45, rla = 0.12, lla = 0.12 }
end
-- empujar la carretilla (la carga: c.carga = "heno", "lena", "tierra"...)
function C.push(t, a, c)
	local w = C.walk(t, a, c)
	w.tp = 0.22
	w.rap, w.lap = 0.85, 0.85
	w.raa, w.laa = -0.2, -0.2
	w.ty, w.hy = 0, 0
	return w, nil, { c.carga and ("carretilla_" .. c.carga) or "carretilla" }
end
function C.carry_saco(t, a, c)
	local w = C.walk(t, a, c)
	w.rap, w.raa = 2.75, -0.15
	w.tr = -0.06
	return w, nil, { "torso:saco_hombro" }
end
function C.carry_tablones(t, a, c)
	local w = C.walk(t, a, c)
	w.rap, w.raa = 2.75, -0.15
	return w, nil, { "torso:tablones" }
end
function C.carry_lena(t, a, c)
	local w = C.walk(t, a, c)
	w.rap, w.lap, w.raa, w.laa = 1.25, 1.25, -0.3, -0.3
	w.tp = -0.05
	return w, nil, { "torso:lena" }
end
function C.carry_cubos(t, a, c)
	local w = C.walk(t, a, c)
	w.rap, w.lap = 0.05 + w.rap * 0.2, 0.05 + w.lap * 0.2
	w.raa, w.laa = 0.28, 0.28
	return w, nil, { "der:cubo_mano", "izq:cubo_mano" }
end
function C.carry_jarra(t, a, c)
	local w = C.walk(t, a, c)
	w.rap, w.raa = 2.95, 0.42
	w.hp = 0
	return w, nil, { "cabeza:jarra" }
end
-- tiro al blanco: revólver al frente, la otra mano sujeta; cada 2,2 s, ¡pum!
function C.shoot(t, a, c)
	local ciclo = (t + (a.phase or 0)) % 2.2
	local retro = ciclo > 1.2 and math.exp(-(ciclo - 1.2) * 9) or 0
	local p = { tp = 0.02 - 0.08 * retro, hy = 0.05, hp = 0.05, rap = 1.55 + 0.4 * retro, ray = -0.05, raa = -0.05, lap = 1.4 + 0.3 * retro, laa = -0.32, rla = 0.16, lla = 0.16, rlp = -0.1, llp = 0.15 }
	local extra = { "dianas" }
	if ciclo > 1.2 and ciclo < 1.3 then
		table.insert(extra, "der:fogonazo")
	end
	return p, { "revolver", 1 }, extra
end
function C.guitar(t, a)
	local p = sentado(t, a)
	p.hp, p.hy = 0.12 + abs(sin(t * 4.5)) * 0.06, 0.1
	p.lap, p.lay, p.laa = 1.15, 0.45, 0.35
	p.rap, p.raa = 0.75 + sin(t * 9) * 0.12, -0.45
	return p, nil, { "barril_asiento", "torso:guitarra" }
end
-- charlar: gestos con las manos, asentir, alguna risa
function C.talk(t, a)
	local ph = a.phase or 0
	local p = C.idle(t, a)
	local g1, g2 = math.max(0, sin(t * 1.6 + ph)), math.max(0, sin(t * 1.3 + ph + 2))
	p.rap = 0.2 + g1 * 0.9
	p.ray = -0.3 * g1
	p.raa = 0.1 + 0.1 * sin(t * 5 + ph)
	p.lap = 0.15 + g2 * 0.7
	p.lay = 0.3 * g2
	p.hp = sin(t * 2.4 + ph) * 0.12
	p.hy = sin(t * 0.7 + ph) * 0.25
	local risa = math.max(0, sin(t * 0.35 + ph) - 0.85) * 6
	p.tp = 0.05 + risa * 0.08 * abs(sin(t * 16))
	return p
end
function C.sit(t, a)
	return sentado(t, a), nil, { "barril_asiento" }
end
function C.read(t, a)
	local p = sentado(t, a)
	p.hp, p.hy = 0.4, 0
	p.rap, p.lap, p.raa, p.laa = 1.0, 1.0, -0.3, -0.3
	return p, nil, { "barril_asiento", "torso:libro" }
end
function C.fish(t, a)
	local ciclo = (t + (a.phase or 0)) % 7
	local tiron = ciclo > 6 and sin((ciclo - 6) * pi) or 0
	return { tp = -0.05 * tiron, hp = 0.15, rap = 1.0 + 0.5 * tiron, lap = 0.85 + 0.45 * tiron, raa = -0.25, laa = -0.3, rla = 0.1, lla = 0.1 }, { "cana", 1 }
end
function C.stir(t, a)
	return { ry = -0.55, tp = 0.35, hp = 0.35, rap = 1.0 + cos(t * 2.5) * 0.18, ray = sin(t * 2.5) * 0.25, raa = -0.15, lap = 0.35, laa = 0.1, rlp = 0.9, llp = 0.5 }, { "palo", 1 }, { "olla" }
end
function C.paint(t, a)
	return { tp = 0.08, hp = 0.1, hy = 0.1, rap = 1.05 + sin(t * 2.4) * 0.45, raa = -0.1, ray = sin(t * 0.9) * 0.2, lap = 0.15, laa = 0.1, llp = 0.12 }, { "brocha", 1 }, { "valla_pintar" }
end
function C.hammer(t, a)
	local golpe = abs(sin(t * 4))
	return { ry = -0.9, tp = 0.4, hp = 0.35, rap = 0.65 + 0.9 * golpe, raa = -0.1, lap = 0.7, laa = -0.15, rlp = 1.35, llp = 0.2 }, { "martillo", 1 }, { "tablas" }
end
function C.seed(t, a)
	local ciclo = (t + (a.phase or 0)) % 1.8
	local tira = ease(ciclo, 0.6, 0.85) * (1 - ease(ciclo, 1.0, 1.6))
	return { tp = 0.08, hp = 0.25, hy = 0.3 * tira, rap = 0.35 + 1.0 * tira, raa = 0.2 + 0.6 * tira, ray = 0.3 * tira, lap = 0.65, laa = -0.1, llp = 0.1 }, nil, { "izq:bolsa_grano" }
end
function C.snowball(t, a, c)
	local p, mano = C.fetch(t, a, c)
	if mano then
		mano = { "bola_nieve", 1 }
	end
	p.ry = -0.05
	return p, mano
end
function C.skate(t, a)
	local s = sin(t * 2.2)
	return { ry = -0.12, tp = 0.28, tr = s * 0.08, hp = -0.08, rap = 0.35, lap = 0.35, raa = 1.0 + s * 0.15, laa = 1.0 - s * 0.15, rlp = -0.45 * math.max(0, s), llp = -0.45 * math.max(0, -s), rla = 0.1, lla = 0.1 }
end
function C.taichi(t, a)
	local u = t * 0.55 + (a.phase or 0)
	return { ry = -0.35 + sin(u) * 0.1, ty = sin(u * 0.5) * 0.45, hy = sin(u * 0.5) * 0.4, rap = 0.9 + sin(u) * 0.6, lap = 0.9 + sin(u + 1.2) * 0.6, ray = sin(u * 0.5) * 0.5, lay = sin(u * 0.5) * 0.5, raa = 0.2 + sin(u + 2) * 0.3, laa = 0.2 + sin(u + 3) * 0.3, rla = 0.22, lla = 0.22, rlp = 0.25, llp = 0.25 }
end
function C.meditate(t, a)
	local b = sin(t * 1.2) * 0.03
	return { ry = -1.55 + b, tp = 0.02, hp = 0.1, rap = 0.55, lap = 0.55, raa = 0.35, laa = 0.35, rlp = 1.5, llp = 1.5, rla = 0.6, lla = 0.6 }
end
function C.drink(t, a)
	local p = sentado(t, a)
	local ciclo = (t + (a.phase or 0)) % 5
	local bebe = ease(ciclo, 2.6, 3.2) * (1 - ease(ciclo, 4.0, 4.6))
	p.rap, p.raa, p.ray = 0.7 + 1.35 * bebe, -0.1 - 0.35 * bebe, 0
	p.hp = 0.05 - 0.2 * bebe
	return p, { "taza", 1 }, { "barril_asiento" }
end
function C.photo(t, a)
	local ciclo = (t + (a.phase or 0)) % 3.5
	local extra = { "cabeza:camara" }
	if ciclo > 2.4 and ciclo < 2.5 then
		table.insert(extra, "cabeza:flash")
	end
	return { ry = -0.5, tp = 0.15, hy = sin(t * 0.4) * 0.3, rap = 2.0, raa = -0.62, lap = 2.0, laa = -0.62, rlp = 0.9, llp = 0.2 }, nil, extra
end
function C.sketch(t, a)
	local mira = math.max(0, sin(t * 0.8 + (a.phase or 0)) - 0.4) * 2
	return { tp = 0.06, hp = 0.4 - 0.55 * mira, hy = 0.2 * mira, lap = 1.1, laa = -0.2, rap = 1.2 + sin(t * 9) * 0.05, raa = -0.38, ray = sin(t * 3) * 0.08 }, { "lapiz", 1 }, { "izq:libreta" }
end
function C.map(t, a)
	local gira = sin(t * 0.4 + (a.phase or 0))
	return { tp = 0.05, ty = gira * 0.25, hp = 0.35, hy = gira * 0.15, rap = 1.3, lap = 1.3, raa = -0.22, laa = -0.22 }, nil, { "torso:mapa" }
end
function C.excavar(t, a)
	return { ry = -0.9, tp = 0.6, hp = 0.45, rap = 0.9 + sin(t * 5) * 0.2, ray = sin(t * 2.5) * 0.2, raa = -0.1, lap = 0.55, laa = 0.1, rlp = 1.35, llp = 0.25 }, { "cepillo", 1 }, { "huesos_excavar" }
end
function C.drum(t, a)
	local p = sentado(t, a)
	p.rap, p.lap = 1.0 + abs(sin(t * 8)) * 0.4, 1.0 + abs(sin(t * 8 + 1.6)) * 0.4
	p.raa, p.laa = -0.2, -0.2
	p.rla, p.lla = 0.35, 0.35
	p.hp = 0.15 + abs(sin(t * 4)) * 0.05
	return p, nil, { "barril_asiento", "tambor" }
end
function C.dance(t, a)
	local u = t * 6 + (a.phase or 0)
	return { ry = abs(sin(u)) * 0.3, ty = sin(u * 0.5) * 0.35, hy = sin(u * 0.5) * 0.2, rap = 2.4 + sin(u) * 0.5, lap = 2.4 - sin(u) * 0.5, raa = 0.4, laa = 0.4, rlp = math.max(0, sin(u)) * 0.6, llp = math.max(0, -sin(u)) * 0.6 }
end
function C.point(t, a)
	local p = C.idle(t, a)
	local u = sin(t * 0.4 + (a.phase or 0))
	p.rap, p.ray, p.raa = 1.6, 0.5 * u, -0.05
	p.hy = 0.55 * u
	p.hp = -0.05
	return p
end
function C.marshmallow(t, a)
	local p = sentado(t, a)
	p.rap, p.raa = 1.05, -0.05
	p.ray = sin(t * 0.8) * 0.08
	p.hp = 0.25
	return p, { "malvavisco", 1 }, { "barril_asiento" }
end

--[[
	(22/11/2026, el dueño: "que los noobs tengan buenas animaciones con sus
	herramientas y que cuando hablan se sientan vivos")
	  - ESCUCHAR y REÍR: el que no habla en una charla asiente, ladea la
	    cabeza, se cruza de brazos o pone las manos en la cintura; la risa
	    sacude los hombros y echa la cabeza atrás.
	  - EL MARTILLO con anticipación: sube despacio, baja de golpe, rebota y
	    descansa un instante (antes subía y bajaba como una máquina).
	  - LOS GOLPES se notan: cada herramienta, en su momento de impacto,
	    suelta lo suyo (golpe = { tipo, periodo, momento del ciclo, distancia
	    delante, altura }): chispas en el yunque, astillas en la leña, tierra
	    con la azada y la pala, esquirlas de hielo y hojas con el machete.
]]
function C.listen(t, a)
	local ph = a.phase or 0
	local p = C.idle(t, a)
	local modo = math.floor((ph * 10) % 3)
	-- asentir de vez en cuando
	local asiente = math.max(0, sin(t * 0.9 + ph) - 0.6) * 2.5
	p.hp = 0.05 + asiente * 0.18 * sin(t * 9)
	p.hr = sin(t * 0.5 + ph) * 0.12
	if modo == 0 then
		-- brazos cruzados
		p.rap, p.ray, p.raa = 1.2, -0.95, 0.15
		p.lap, p.lay, p.laa = 1.1, 0.95, 0.15
	elseif modo == 1 then
		-- manos en la cintura
		p.raa, p.laa = 0.75, 0.75
		p.rap, p.lap = -0.25, -0.25
	else
		-- una mano en la barbilla, pensando
		p.rap, p.ray, p.raa = 2.0, -0.5, -0.35
		p.lap, p.lay, p.laa = 1.0, 0.8, 0.1
	end
	return p
end
function C.laugh(t, a)
	local p = C.idle(t, a)
	local sacude = abs(sin(t * 14))
	p.tp = -0.12 + sacude * 0.05
	p.hp = -0.35 + sacude * 0.06
	p.ty = sin(t * 3) * 0.1
	p.rap, p.raa = 0.55 + sacude * 0.1, -0.2
	p.lap, p.laa = 0.55 + sacude * 0.1, -0.2
	return p
end
-- charlar (el que habla): manos que acompañan, un paso de peso a otro y la
-- cabeza que busca al otro
function C.talk(t, a)
	local ph = a.phase or 0
	local p = C.idle(t, a)
	local g1, g2 = math.max(0, sin(t * 2.1 + ph)), math.max(0, sin(t * 1.6 + ph + 2))
	local enfasis = math.max(0, sin(t * 0.8 + ph) - 0.5) * 2
	p.rap = 0.25 + g1 * (0.9 + enfasis * 0.6)
	p.ray = -0.35 * g1
	p.raa = 0.12 + 0.12 * sin(t * 6 + ph)
	p.lap = 0.15 + g2 * 0.75
	p.lay = 0.35 * g2
	p.laa = 0.1 + 0.25 * enfasis
	p.hp = sin(t * 2.6 + ph) * 0.1 - 0.04 * enfasis
	p.hy = sin(t * 0.7 + ph) * 0.18
	p.ty = sin(t * 0.45 + ph) * 0.12
	p.tr = sin(t * 0.45 + ph) * 0.05
	return p
end
function C.hammer(t, a)
	local ciclo = (t + (a.phase or 0) * 0.3) % 1.15
	local sube = ease(ciclo, 0, 0.62)
	local baja = ease(ciclo, 0.62, 0.72)
	local rebote = ciclo > 0.72 and math.max(0, sin((ciclo - 0.72) * 14)) * 0.15 * (1 - ease(ciclo, 0.72, 1.0)) or 0
	local brazo = 0.6 + 1.25 * sube * (1 - baja) + rebote
	return { ry = -0.9, tp = 0.4 + 0.12 * baja * (1 - ease(ciclo, 0.8, 1.1)), hp = 0.35 + 0.08 * baja, rap = brazo, raa = -0.1, lap = 0.7, laa = -0.15, rlp = 1.35, llp = 0.2 }, { "martillo", 1 }, { "tablas" }
end
local function conGolpe(nombre, golpe)
	local f = C[nombre]
	if not f then
		return
	end
	C[nombre] = function(t, a, c)
		local p, mano, suelo = f(t, a, c)
		return p, mano, suelo, golpe
	end
end
conGolpe("chop", { "astillas", 1.7, 0.52, 2.5, 1.35 })
conGolpe("icepick", { "hielo", 1.5, 0.52, 2.8, 0.7 })
conGolpe("hoe", { "tierra", 1.8, 0.47, 2.4, 0.2 })
conGolpe("shovel", { "tierra", 2.4, 0.21, 1.8, 0.2 })
conGolpe("machete", { "hojas", 1.4, 0.54, 2.0, 2.4 })
conGolpe("hammer", { "golpe", 1.15, 0.63, 1.85, 0.5 })

-- LAS PARTÍCULAS DE LOS GOLPES: un emisor por tipo, que se mueve al sitio
-- del golpe y suelta unas cuantas (en el cliente; nada por la red)
local EMISORES = {}
local TIPOS_GOLPE = {
	chispas = { color = { rgb(255, 210, 120), rgb(255, 120, 40) }, n = 9, vel = { 6, 11 }, vida = { 0.25, 0.5 }, tam = 0.16, grav = -40, luz = 1, textura = "rbxasset://textures/particles/sparkles_main.dds" },
	astillas = { color = { rgb(176, 130, 86), rgb(130, 92, 60) }, n = 6, vel = { 5, 9 }, vida = { 0.5, 0.8 }, tam = 0.22, grav = -45 },
	tierra = { color = { rgb(120, 92, 66), rgb(96, 74, 54) }, n = 7, vel = { 3, 6 }, vida = { 0.5, 0.9 }, tam = 0.35, grav = -30 },
	hielo = { color = { rgb(220, 240, 255), rgb(170, 214, 240) }, n = 8, vel = { 5, 9 }, vida = { 0.4, 0.7 }, tam = 0.2, grav = -45 },
	hojas = { color = { rgb(96, 140, 70), rgb(70, 110, 56) }, n = 6, vel = { 3, 6 }, vida = { 0.8, 1.3 }, tam = 0.3, grav = -12 },
	golpe = { color = { rgb(200, 180, 150), rgb(160, 140, 110) }, n = 4, vel = { 2, 4 }, vida = { 0.3, 0.5 }, tam = 0.25, grav = -20 },
}
local function emisor(tipo)
	local e = EMISORES[tipo]
	if e then
		return e
	end
	local d = TIPOS_GOLPE[tipo]
	if not d then
		return nil
	end
	local at = Instance.new("Attachment")
	at.Name = "GolpeNoob_" .. tipo
	at.Parent = workspace.Terrain
	local pe = Instance.new("ParticleEmitter")
	pe.Enabled = false
	pe.Texture = d.textura or "rbxasset://textures/particles/sparkles_main.dds"
	pe.Color = ColorSequence.new(d.color[1], d.color[2])
	pe.Size = NumberSequence.new(d.tam, d.tam * 0.4)
	pe.Lifetime = NumberRange.new(d.vida[1], d.vida[2])
	pe.Speed = NumberRange.new(d.vel[1], d.vel[2])
	pe.SpreadAngle = Vector2.new(55, 55)
	pe.Acceleration = Vector3.new(0, d.grav, 0)
	pe.EmissionDirection = Enum.NormalId.Top
	pe.LightEmission = d.luz or 0
	pe.Rotation = NumberRange.new(0, 360)
	pe.RotSpeed = NumberRange.new(-200, 200)
	if tipo == "tierra" or tipo == "golpe" then
		-- la tierra y el polvo, en nubecillas
		pe.Texture = "rbxasset://textures/particles/smoke_main.dds"
		pe.Transparency = NumberSequence.new(0.35, 1)
	end
	pe.Parent = at
	e = { at = at, pe = pe, n = d.n }
	EMISORES[tipo] = e
	return e
end
function AnimNoob.golpe(tipo, pos)
	local e = emisor(tipo)
	if e then
		e.at.WorldPosition = pos
		e.pe:Emit(e.n)
	end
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
local function objeto(st, nombre, def)
	local o = st.props[nombre]
	if o then
		return o
	end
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
	local p, mano, suelo, golpe = f(now - st.desde, a, c)
	-- el momento del golpe de la herramienta: sus partículas
	if golpe then
		local fase = ((now - st.desde) % golpe[2]) / golpe[2]
		local antes = st.faseGolpe
		if antes and fase >= golpe[3] and (antes < golpe[3] or antes > fase) then
			local tipo = golpe[1]
			if tipo == "golpe" and a.golpeTipo then
				tipo = a.golpeTipo -- (el martillo en el yunque echa chispas)
			end
			AnimNoob.golpe(tipo, (base * CFrame.new(0, golpe[5], -golpe[4])).Position)
		end
		st.faseGolpe = fase
	else
		st.faseGolpe = nil
	end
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
	--[=[
		(22/11/2026) dónde va cada objeto, por su prefijo: "izq:" / "der:" en una
		mano, "torso:" pegado al torso (la guitarra), "cabeza:" en la cabeza (la
		jarra), y sin prefijo en el SUELO (respecto a los pies). Lo que da el clip
		como "mano" va en la derecha.
	]=]
	for nombreO, q in pairs(quiere) do
		local donde, real = nombreO:match("^(%a+):(.+)$")
		if not donde then
			donde, real = (q[1] == "mano" and "der" or "suelo"), nombreO
		end
		if nombreO == "cesta_izq" then
			donde, real = "izq", "cesta"
		end
		local def = donde == "suelo" and AnimNoob.SUELO[real] or AnimNoob.OBJETOS[real]
		local o = objeto(st, nombreO, def)
		if o then
			if not o.visible then
				o.visible = true
				o.modelo.Parent = st.body.model
			end
			local ref
			if donde == "der" or donde == "izq" then
				ref = (donde == "izq" and H.la or H.ra) * CFrame.new(0, -0.85, 0)
				if q[3] then
					ref *= CFrame.Angles(0, q[3], 0)
				end
			elseif donde == "torso" then
				ref = H.torso
			elseif donde == "cabeza" then
				ref = H.head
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
