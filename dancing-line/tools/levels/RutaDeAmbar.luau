--[[
	RUTA DE ÁMBAR — el segundo nivel del juego (05/11/2026).

	El cuaderno de quien hizo el nivel (ver tools/levels/MANUAL.md y el de
	Primera Luz). Escribe src/ReplicatedStorage/DancingLine/Levels/RutaDeAmbar.luau.
	Es el primer nivel que sale ENTERO del kit (tools/lib/LevelKit.luau), las
	formas compartidas (Shapes.luau) y el catálogo (tools/lib/LevelProps.luau):
	la prueba de que el constructor de niveles sirve.

	LA CANCIÓN: "Arabian Night Caravan" (Creator Store 95869931651984,
	DistroKid oficial, gratis). Medida en Studio sin darle a Probar: 113,35
	BPM, primer golpe a 0,518 s, 120,8 s (56 compases). La energía por
	compás marca las secciones: entrada 0-7, crece 8-18, primer pico 19-26,
	calma 27-31, mitad 32-39, segundo pico (largo) 40-50, final 51-55.
	(Dos medidas dieron 113,20 y 113,36: se eligió la que mantiene los
	golpes alineados hasta el final, comparando cuartos de canción.)

	LA IDEA DEL NIVEL (una nueva, que desarrolla la de Primera Luz): GIRA Y
	SALTA. En el clímax, cada dos golpes un giro y, entre giro y giro, un
	impulso que lanza de PILAR en PILAR sobre el vacío. Se prepara antes:
	dos saltos sueltos en el cañón, dos en la caravana.

	LAS SECCIONES (paleta / escena / juego):
	  1. ALBA DEL DESIERTO (0-7): cielo albaricoque, dunas, cactus en grupos.
	     Un toque por compás. Meseta ancha.
	  2. EL CAÑÓN (8-18): cielo coral, acantilados rojos, agujas de roca.
	     Cada dos golpes; dos saltos. Al final, la primera CAÍDA.
	  3. LA CARAVANA (19-26, primer pico): cielo dorado, dunas y camellos que
	     cruzan; más deprisa (16); frases; dos saltos; la segunda caída.
	  4. EL OASIS (27-31, calma): cielo turquesa, palmeras y estanques; más
	     despacio (12); un toque por compás.
	  5. LAS RUINAS (32-39): cielo lila, columnas, obeliscos, arcos sobre el
	     camino y un PUENTE; contratiempos.
	  6. LOS PILARES (40-50, clímax): cielo rosa de atardecer; 17 studs por
	     golpe; GIRA Y SALTA; meseta estrecha (10).
	  7. LA NOCHE (51-55, coda): cielo índigo, faroles, la puerta.

	DIFICULTAD: 2. Coronas ~25/60/92 %, un corazón antes del clímax, 10
	diamantes (dos en el aire).

	Uso, desde dancing-line:   lune run tools/levels/RutaDeAmbar
]]

local Kit = require("../lib/LevelKit")
local LevelProps = require("../lib/LevelProps")

----------------------------------------------------------------------
-- Los toques
----------------------------------------------------------------------

local TAPS = {}
local function add(list)
	for _, b in ipairs(list) do
		table.insert(TAPS, b)
	end
end
--[[
	(06/11/2026) MÁS DIFÍCIL Y SIN REPETIR (el dueño: "absurdamente fáciles";
	"ya sabes lo que vendrá"). Cada frase su dibujo, con contratiempos y
	ráfagas; el oasis ya no es un toque por compás; en los pilares, TRES
	giros seguidos y un salto, cada cuatro golpes.
]]
add({ 8, 10, 12, 16, 18, 20, 22, 24, 26, 27, 28, 30 }) -- alba
-- el cañón (saltos en 50,4 y 66,4; la caída a 77)
add({ 32, 33, 34, 36, 38 })
add({ 40, 42, 43, 44, 45, 46 })
add({ 48, 50 })
add({ 52, 53, 54, 56, 58, 59 })
add({ 60, 62, 63, 64, 66 })
add({ 68, 69, 70, 72, 74, 75, 76 })
-- la caravana (saltos en 86,4 y 94,4; la caída a 105)
add({ 79, 80, 81, 82, 84, 86 })
add({ 88, 89, 90, 92, 94 })
add({ 96, 97, 98, 99, 100, 102, 103, 104 })
-- el oasis: ya no se duerme
add({ 107, 108, 110, 112, 113, 114, 116, 118, 119, 120, 122, 124, 125, 126 })
-- las ruinas (el puente de 144 a 152)
add({ 128, 129.5, 130, 132, 134, 135 })
add({ 136, 137, 138, 140, 141, 142 })
add({ 144, 146, 147, 148, 150, 151 })
add({ 152, 153, 154, 156, 157, 158 })
-- los pilares: gira, gira, gira y salta
for b = 160, 196, 4 do
	add({ b, b + 1, b + 2 })
end
add({ 200, 201, 202 })
add({ 206, 208, 210, 211, 212, 214 }) -- la noche

-- Los saltos: en el cañón y la caravana, sueltos; en el clímax, entre cada
-- dos giros (el impulso a 0,4 golpes del giro: el siguiente toque cae ya en
-- el suelo; el kit lo comprueba).
local JUMPS = {
	{ b = 50.4, rise = 3 }, { b = 66.4, rise = 3 },
	{ b = 86.4, rise = 3 }, { b = 94.4, rise = 3 },
}
for b = 162, 198, 4 do
	table.insert(JUMPS, { b = b + 0.4, rise = 3 })
end

----------------------------------------------------------------------
-- Las paletas y las secciones
----------------------------------------------------------------------

local PAL = {
	alba = { sky = { 252, 220, 176 }, cap = { 238, 194, 118 }, body = { 226, 150, 104 }, plant = { 120, 172, 108 }, rock = { 232, 184, 144 } },
	campo = { sky = { 252, 210, 172 }, cap = { 240, 190, 122 }, body = { 220, 134, 96 }, plant = { 120, 168, 106 }, rock = { 228, 160, 124 } },
	canon = { sky = { 250, 196, 166 }, cap = { 234, 180, 120 }, body = { 206, 112, 86 }, plant = { 118, 160, 104 }, rock = { 214, 132, 104 } },
	caravana = { sky = { 253, 230, 160 }, cap = { 236, 196, 112 }, body = { 232, 168, 96 }, plant = { 128, 176, 100 }, rock = { 236, 196, 140 } },
	oasis = { sky = { 250, 222, 180 }, cap = { 236, 222, 174 }, body = { 214, 170, 120 }, plant = { 112, 182, 120 }, water = { 110, 204, 200 }, rock = { 222, 200, 160 } },
	ruinas = { sky = { 248, 198, 176 }, cap = { 238, 214, 190 }, body = { 200, 150, 150 }, stone = { 246, 224, 196 }, rock = { 224, 180, 176 } },
	pilares = { sky = { 46, 116, 124 }, cap = { 252, 190, 130 }, body = { 222, 98, 112 }, rock = { 226, 150, 140 } }, -- (tras el apagón: verde azulado y coral)
	noche = { sky = { 170, 162, 216 }, cap = { 222, 204, 194 }, body = { 150, 122, 164 }, rock = { 186, 160, 196 } },
}
local CREAM = { 255, 252, 246 } -- (casi blanco: sobre la arena, el crema no destacaba)
local mix3 = Kit.mix
local function sec(id, pal, b0, b1, form, width, crumble)
	return { id = id, pal = pal, b0 = b0, b1 = b1, form = form, crumble = crumble, route = { style = "path", color = CREAM }, mesa = { cap = pal.cap, body = pal.body, width = width } }
end
local SECTIONS = {
	sec("alba", PAL.alba, -10, 32, "rise", 12),
	sec("campo", PAL.campo, 32, 56, "rise", 10),
	sec("canon", PAL.canon, 56, 78, "rise", 14),
	sec("caravana", PAL.caravana, 78, 106, "side", 14),
	sec("oasis", PAL.oasis, 106, 128, "rise", 18),
	sec("ruinas", PAL.ruinas, 128, 160, "rise", 14),
	sec("pilares", PAL.pilares, 160, 204, "rise", 12, true), -- (los pilares se caen al dejarlos)
	sec("noche", PAL.noche, 204, 400, "rise", 18),
}
--[[
	(05/11/2026) CADA SECCIÓN CON SU TIPO DE CAMINO (el dueño: "siempre el
	camino de la línea es lo mismo de siempre"; ver ESTUDIO_CAMINOS.md):
	  - el cañón es un DESFILADERO: la senda va por un surco entre muros
	    de roca (el del lado de la cámara, bajo); las piedras que caen al
	    ritmo, encima de los muros;
	  - el oasis, más estrecho (14), con un DESVÍO DE PASADERAS: losas
	    sueltas sobre el vacío, a cada golpe, con un diamante (ver abajo,
	    `branches`);
	  - las ruinas van por lo alto de una MURALLA con almenas;
	  - los pilares son una ESPINA DE PILARES de verdad: sin camino crema,
	    cada pilar sube por su lado y se cae al dejarlo.
	La caravana, el alba y la noche siguen con la senda de siempre.
]]
-- (11/11/2026) el suelo con relieve: losas con borde en la senda y
-- estratos de roca en todos los acantilados
for _, s in ipairs(SECTIONS) do
	s.route.trim = true
	s.mesa.strata = true
end
local SEC = {}
for _, s in ipairs(SECTIONS) do
	SEC[s.id] = s
end
SEC.canon.route = { style = "trench", color = CREAM, wallColor = mix3(PAL.canon.body, 0.08) }
SEC.oasis.mesa.width = 14
SEC.ruinas.mesa.style = "wall"
SEC.pilares.route = { style = "none" }
SEC.pilares.mesa.style = "pillars"
--[[
	(11/11/2026, 3ª vuelta) SUELOS QUE NO SON "MESETA ALARGADA". El dueño,
	tras jugarlo: "el camino mejora pero no deja de ser lo mismo". Visto The
	Desert en video (ESTUDIO_CAMINOS.md §15): allí la línea va muchas veces
	por un plano, por losas o por franjas, y lo que dibuja el recorrido es
	su estela.
	  - EL ALBA es un PLANO ancho (60) sin senda marcada: la línea va libre
	    y lo que marca el paso son los bloques que brotan al golpe a sus dos
	    lados (un pasillo de 10). El estilo "plane" es una meseta normal;
	    lleva nombre para que la escena siguiente empiece donde acaba esta.
	  - LA NOCHE va por LOSAS sueltas que cruzan la rejilla de bloques.
	  - EL VACÍO llega tras un APAGÓN, con el mundo de otro color (ver el
	    cielo): el suceso del nivel.
]]
SEC.alba.mesa.width = 60
SEC.alba.mesa.style = "plane"
SEC.alba.route = { style = "none" }
SEC.noche.route = { style = "stones", tile = { { 236, 226, 240 }, { 216, 204, 228 } }, root = { 150, 130, 176 } }
--[[
	(11/11/2026) REHECHO CON LO DE THE WINTER (ESTUDIO_CAMINOS.md §14). El
	dueño: los modelos "a lo loco o sin sentido" no hacen nada; el nivel
	tiene que variar y tener transiciones. Ahora es UNA travesía, del alba a
	la noche, con OCHO TERRENOS, un vocabulario (el bloque de arenisca: en
	fila, en pilar, en rejilla), lleno y vacío alternados, la cámara
	distinta en cada escena y un solo cambio grande de color (la noche):
	  1. ALBA: la senda entre dos filas de bloques que salen al golpe.
	     Cámara cerca. La salida: el campamento y un globo con el sol.
	  2. CAMPO ABIERTO (vacío): una cresta estrecha, nada alrededor; la
	     senda BAJA cuatro escalones. Cámara lejos, ladeada.
	  3. DESFILADERO: el surco entre muros; el zorro guardián.
	  4. CARAVANA: dunas, la senda BAJA cuatro escalones; los camellos en
	     fila, al lado.
	  5. OASIS: agua, palmeras, el pozo; el desvío de pasaderas.
	  6. LA CIUDAD DE PILARES (lo más lleno): la muralla entre pilares que
	     crecen, cada vez más altos; baja cuatro escalones; cámara baja y
	     hacia delante. Al final, la puerta del templo.
	  7. EL VACÍO: la espina de pilares sobre el abismo, sin nada más que un
	     barco que cruza. Cámara lejos.
	  8. LA NOCHE: una rejilla de bloques hasta donde se ve, con luces que
	     se encienden en ola al paso de la línea; cámara casi cenital. El
	     faro, y el túnel.
]]

local L = Kit.begin({
	-- (06/11/2026: nunca lenta; el oasis iba a 22,7 studs/s y "no puede ser
	-- así". Ahora de 28,3 a 32,1)
	id = "RutaDeAmbar", bpm = 113.35, offset = 0.518, spb = 15,
	width = 8, depth = 3, drop = 10, falls = { 77, 105 },
	speeds = { { b = 78, spb = 17 }, { b = 106, spb = 15 }, { b = 128, spb = 16 }, { b = 158, spb = 17 }, { b = 204, spb = 15 } },
	jumps = JUMPS,
	-- (11/11/2026) la senda BAJA escalones que la línea anda. Primero
	-- también subía (campo abierto y ciudad de pilares); el dueño, al
	-- jugarlo: "que baje escaleras funciona, pero que suba se ve mal, eso
	-- no está en el original". Solo se baja.
	steps = {
		{ b0 = 34.5, b1 = 37.5, rise = -1.2 }, -- campo abierto: baja
		{ b0 = 89.5, b1 = 92.5, rise = -1.2 }, -- la caravana: baja
		{ b0 = 131, b1 = 133, rise = -1.2, every = 2 }, -- la ciudad de pilares: baja
		{ b0 = 139, b1 = 143, rise = -1.2, every = 4 },
	},
	bridges = { { b0 = 144, b1 = 152, crumble = true } },
	taps = TAPS, endBeat = 220, sections = SECTIONS, seed = 20261106,
	--[[
		EL DESVÍO DE PASADERAS, en el oasis (05/11/2026; ESTUDIO_CAMINOS.md
		§11, el ROMBO). Del toque 108 al 118 la senda va 2-2-1-1-2-2 golpes;
		el desvío se abre hacia fuera y va 3-1-1-1-1-3, a CADA GOLPE, por
		losas sueltas de 6 sobre el vacío (la senda tiene 14). En cada eje
		pasa el mismo tiempo, así que vuelve a la esquina del 118 en el mismo
		segundo, y la música sigue igual. Uno de los 10 diamantes solo está
		ahí: agarrarlos todos no es tan sencillo.
	]]
	--[[
		(11/11/2026) El dueño: "no debe haber un solo camino difícil para
		conseguir diamantes, no te tomes todo literalmente, debe haber
		variedad". Los 10 diamantes se ganan de CUATRO maneras: 6 en la senda,
		2 en el aire (en un salto), 1 en el desvío de pasaderas del oasis
		(estrecho y a cada golpe) y 1 en LA PASARELA del campo abierto: un
		puente de caballetes largo y estrecho que sale hacia un lado en el
		golpe 41 (donde la senda sigue recta) y vuelve en el 46 con solo dos
		giros: el camino tranquilo... si te atreves con lo estrecho.
	]]
	branches = { {
		fork = 40, merge = 46, taps = { 41, 43 }, width = 7, diamonds = { 44.5 },
		route = { style = "bridge" },
	}, {
		fork = 108, merge = 118, taps = { 111, 112, 113, 114, 115 }, width = 7, diamonds = { 114.5 },
		-- (terracota: en Studio, las losas color arena no se distinguían de la meseta)
		route = { style = "stones", tile = { { 226, 150, 110 }, { 212, 136, 100 } }, root = { 176, 108, 86 } },
	} },
})
local AUDIO = "rbxassetid://95869931651984"

local V, r3, mix, lap = L.V, L.r3, L.mix, L.lap
local P, beat, at, levelAt = L.P, L.beat, L.at, L.levelAt
local WIDTH, HALF, DEPTH, END_BEAT = L.WIDTH, L.HALF, L.DEPTH, L.END_BEAT
local part, model, rnd, pick = L.part, L.model, L.rnd, L.pick
local take, farEnough, besideRoad = L.take, L.farEnough, L.besideRoad
local walk, distAtTime, TOTAL = L.walk, L.distAtTime, L.TOTAL
local DN, fallDir, fallEdges = L.DN, L.fallDir, L.fallEdges
local finishPos, finishDir = L.finishPos, L.finishDir
local Shapes = L.Shapes

----------------------------------------------------------------------
-- La cámara, el camino, las mesetas y el fondo
----------------------------------------------------------------------

L.camera({
	{ b = 0, fov = 58, offset = { -15, 25, -15 }, blend = 1, raw = true }, -- cerca
	{ b = 32, fov = 60, offset = { -27, 40, -27 }, blend = 3, roll = 3, raw = true }, -- campo abierto: lejos y ladeada
	{ b = 56, fov = 56, offset = { -17, 30, -17 }, blend = 3, roll = 0 },
	{ b = 74, fov = 70, offset = { -fallDir.X * 34 + (fallDir.X == 0 and -12 or 0), 36, -fallDir.Z * 34 + (fallDir.Z == 0 and -12 or 0) }, blend = 2 },
	{ b = 79, fov = 62, offset = { -22, 26, -22 }, blend = 1, shake = 0.2, roll = 2 },
	{ b = 81, fov = 62, offset = { -22, 26, -22 }, blend = 1.5, shake = 0, roll = 2 },
	{ b = 106, fov = 64, offset = { -24, 28, -24 }, blend = 3, roll = 0 },
	{ b = 128, fov = 66, offset = { -25, 23, -25 }, blend = 2.5, roll = -2, raw = true }, -- entre pilares: baja y hacia delante
	{ b = 158, fov = 62, offset = { -25, 37, -25 }, blend = 2, roll = 0, shake = 0.2, raw = true }, -- el vacío: lejos
	{ b = 162, fov = 62, offset = { -25, 37, -25 }, blend = 1, shake = 0, raw = true },
	{ b = 204, fov = 56, offset = { -10, 46, -10 }, blend = 3, raw = true }, -- la rejilla: casi cenital
})
L.route()
L.mesas()
L.backdrop()
local Props = LevelProps.bind(L)

----------------------------------------------------------------------
-- Las terrazas: una escena por terraza, en grupos, según la sección
----------------------------------------------------------------------

--[[
	LOS PROTAGONISTAS (11/11/2026). El dueño: "seguimos teniendo un nivel 0
	innovador, aburrido". Cada escena lleva ahora MODELOS DE VERDAD (mallas
	del generador de Studio, en ReplicatedStorage.Prefabs; ver
	tools/levels/modelos/modelos.json), grandes, en su propio pedestal, que
	surgen de la bruma al acercarse:
	  alba: un campamento nómada y globos que suben con el sol;
	  cañón: el coloso del zorro guardián;
	  caravana: camellos de verdad en las dunas;
	  oasis: palmerales y otro campamento;
	  ruinas: la puerta del templo y el observatorio;
	  pilares: un barco de arena que cruza el abismo;
	  noche: el faro y más globos.
	Se eligen sus sitios ANTES que las terrazas (que los esquivan).
]]
local HEROES = {}
local MODELS = { faro = { 24, 33, 24 }, camello = { 5, 10.6, 10.7 }, zorro = { 14.3, 31.2, 24 }, palmeras = { 18, 17.3, 14 },
	observatorio = { 14.5, 28.4, 18 }, barco = { 7.6, 18.4, 18 }, templo = { 24.7, 25.8, 20 }, campamento = { 20, 8, 20 }, globo = { 19.6, 29.6, 20 } }
-- name, golpe, lado (±1), escala, yaw, y opts: drop (cuánto más bajo que la
-- senda), air (altura en el aire, sin pedestal), anim
local function hero(name, b, sgn, scale, yaw, opts)
	opts = opts or {}
	local size = MODELS[name]
	local radius = math.max(size[1], size[3]) * scale / 2
	local t = beat(b)
	local pos = at(t)
	local side = L.sideAt(t)
	--[[
		(11/11/2026, 2ª vuelta) CERCA. Con la cámara del juego solo se ve lo
		que está a menos de ~35 studs de la senda: a 60, un coloso no sale en
		pantalla. Primero se busca un sitio cercano donde no tape la línea;
		si no lo hay, va HUNDIDO en el abismo junto a la senda (solo asoma lo
		de arriba: la cámara, que mira desde lo alto, lo ve entero y no tapa).
	]]
	local function free(c)
		if not L.farFromRoad(c, radius + 5) then
			return false
		end
		for _, h in ipairs(HEROES) do
			if (h.c - c).Magnitude < h.radius + radius + 6 then
				return false
			end
		end
		return true
	end
	local first = (opts.near or 9) + radius
	for pass = 1, 2 do
		for dist = first, first + (pass == 1 and 22 or 90), 3 do
			local c = pos + side * (sgn * dist)
			if free(c) then
				local clear = opts.air or L.viewClear(c, radius + size[2] * scale * 0.35)
				if clear or pass == 2 then
					local h = { name = name, c = c, radius = radius, scale = scale, yaw = yaw, t = t, opts = opts }
					if not clear then
						h.drop = math.max(opts.drop or 5, size[2] * scale - 3)
					end
					table.insert(HEROES, h)
					return
				end
			end
		end
	end
	print("  (sin sitio para " .. name .. " en el golpe " .. b .. ")")
end
-- (2ª vuelta: pocos, y cada uno cuenta algo de la travesía: la salida, el
-- sol, el guardián, la caravana, el agua, la puerta, el cruce, la llegada)
MODELS.pozo = { 7.1, 10, 7 }
hero("campamento", 6, 1, 1.0, 30, { flat = true }) -- (sobre el plano del alba, sin pedestal)
hero("globo", 24, 1, 1.3, 0, { air = 24, near = 34, bob = 2.5 })
hero("zorro", 64, 1, 2.2, -45, { drop = 12 })
for b = 81, 89, 2 do
	hero("camello", b, 1, 1.5, 45)
end
hero("palmeras", 109, 1, 1.6, 0)
hero("pozo", 115, 1, 1.4, 0)
hero("palmeras", 121, -1, 1.8, 90)
hero("templo", 154, 1, 2.6, 45, { drop = 4 })
hero("barco", 182, 1, 3.2, 45, { air = -24, near = 28, sail = true })
hero("faro", 214, 1, 2.2, 0, { drop = 6 })
local function heroFree(c, sx, sz)
	local r = math.max(sx, sz) / 2
	for _, h in ipairs(HEROES) do
		if not h.opts.air and (h.c - c).Magnitude < h.radius + r + 4 then
			return false
		end
	end
	return true
end

local SITES = {}
local function spot(c, size)
	return c + V((rnd() - 0.5) * size * 0.6, 0, (rnd() - 0.5) * size * 0.6)
end
local function vignette(s, c, size, top)
	local pal = s.pal
	if s.id == "alba" then
		Props.shape("Duna", spot(c, size * 0.3), Shapes.dune(size * 0.7, 3 + rnd() * 2, mix(pal.cap, 0.1), rnd))
		for _ = 1, 2 + math.floor(rnd() * 3) do
			Props.shape("Cactus", spot(c, size), Shapes.cactus(7 + rnd() * 6, pal.plant, rnd), 2)
		end
	elseif s.id == "canon" then
		-- agujas de roca (columnas octogonales con la punta en pirámide)
		for _ = 1, 2 + math.floor(rnd() * 2) do
			local h = 10 + rnd() * 16
			local w = 3 + rnd() * 3
			local parts = {
				{ n = "Aguja", p = V(0, h / 2, 0), s = V(w, h, w), c = pal.body },
				{ n = "Aguja", p = V(0, h / 2, 0), s = V(w, h, w), r = { 0, 45, 0 }, c = mix(pal.body, 0.06) },
			}
			for _, q in ipairs(Shapes.pyramid("Punta", V(0, h, 0), w, w * 0.9, mix(pal.body, 0.12), 22)) do
				table.insert(parts, q)
			end
			Props.shape("Aguja", spot(c, size), parts, w)
		end
		Props.shape("Cactus", spot(c, size), Shapes.cactus(8 + rnd() * 4, pal.plant, rnd), 2)
		if size > 24 and rnd() < 0.4 then
			Props.decor("arco_roca", spot(c, size * 0.3), { palette = "desierto", scale = 1.6, tint = pal.body, tintAmount = 0.45 }, 6)
		end
	elseif s.id == "caravana" then
		Props.shape("Duna", spot(c, size * 0.3), Shapes.dune(size * 0.8, 4 + rnd() * 2, mix(pal.cap, 0.08), rnd))
		if rnd() < 0.5 then
			Props.shape("Palmera", spot(c, size), Shapes.palm(12 + rnd() * 4, rnd), 4)
		end
	elseif s.id == "oasis" then
		-- un estanque con su orilla y palmeras alrededor
		local w = size * 0.5
		part({ n = "Orilla", p = V(c.X, top + 0.15, c.Z), s = V(w + 3, 0.3, w + 3), r = { 0, 45, 0 }, c = { 250, 240, 214 } })
		part({ n = "Estanque", p = V(c.X, top + 0.3, c.Z), s = V(w, 0.3, w), r = { 0, 45, 0 }, c = pal.water })
		for k = 1, 3 + math.floor(rnd() * 2) do
			local a = k * 1.7 + rnd()
			local q = c + V(math.cos(a) * (w * 0.75 + 2), 0, math.sin(a) * (w * 0.75 + 2))
			Props.shape("Palmera", q, Shapes.palm(11 + rnd() * 6, rnd), 4)
		end
	elseif s.id == "ruinas" then
		-- columnas en hilera (enteras y rotas) y un obelisco
		local n = 3 + math.floor(rnd() * 2)
		for k = 0, n - 1 do
			local q = c + V(-size * 0.35 + k * size * 0.7 / math.max(n - 1, 1), 0, (rnd() - 0.5) * 3)
			Props.shape("Columna", q, Shapes.column(10 + rnd() * 4, pal.stone, rnd() < 0.4, rnd), 2.5)
		end
		if rnd() < 0.6 then
			Props.shape("Obelisco", spot(c, size * 0.5), Shapes.obelisk(16 + rnd() * 10, pal.stone), 3)
		end
	elseif s.id == "pilares" then
		for _ = 1, 2 do
			Props.facetRock(spot(c, size), 2.5 + rnd() * 2, pal.rock)
		end
	else
		Props.shape("Duna", spot(c, size * 0.3), Shapes.dune(size * 0.6, 3, mix(pal.cap, 0.05), rnd))
	end
end
do
	-- (06/11/2026) las terrazas y su escena SUBEN cuando la línea se acerca;
	-- en la caravana y los pilares, algunas laten con el golpe
	L.ambientAnim = L.RISE_NEAR
	L.terraceStrata = true
	local k = 0
	local EMPTY = { alba = true, campo = true, ruinas = true, pilares = true, noche = true }
	walk(34, 30, TOTAL - 30, function(pos, _, tt, s)
		if EMPTY[s.id] then
			return -- (su terreno es otro: bloques, vacío, pilares, rejilla)
		end
		k += 1
		local sgn = (k % 2 == 0) and 1 or -1
		local base = levelAt(tt)
		local drops = s.id == "canon" and { 6, -14, 10, -20 } or { -6, -14, -10, -22, -4, -12 }
		for far = 12, 50, 4 do
			local sx, sz = 18 + rnd() * 30, 18 + rnd() * 30
			local size = math.min(sx, sz)
			local c = pos + DN * (sgn * (10 + far + math.max(sx, sz) / 2))
			if L.terraceFits(c, sx, sz, 3) and heroFree(c, sx, sz) then
				local top = base + drops[1 + (k % #drops)]
				-- (las terrazas altas del cañón: solo si no tapan la cámara)
				if top <= base or L.viewClear(c, math.max(sx, sz) * 0.5) then
					L.terrace(c, sx, sz, top, { cap = mix(s.pal.cap, 0.06), body = s.pal.body })
					table.insert(SITES, { c = c, size = size, top = top, sec = s })
					if (s.id == "caravana" or s.id == "pilares") and rnd() < 0.5 then
						L.ambientAnim = { Anim = "pulse", At = r3(beat(s.b0)) }
					end
					vignette(s, c, size, top)
					L.ambientAnim = L.RISE_NEAR
					break
				end
			end
		end
	end)
	L.ambientAnim = nil
end
lap("terrazas")

----------------------------------------------------------------------
-- Los momentos
----------------------------------------------------------------------

-- ALBA: un arco de arenisca a la salida y cactus en las esquinas de fuera.
Props.arch(V(16, 0, 0), V(1, 0, 0), { 250, 232, 204 }, { 226, 132, 100 }, -0.3)
for i, pc in ipairs(L.pieces) do
	if pc.endKind == "turn" and pc.next and not pc.bridge and i % 3 == 0 and pc.sec.id == "caravana" then
		local normal = V(-pc.dir.Z, 0, pc.dir.X)
		local turnSide = pc.next.dir:Dot(normal) > 0 and 1 or -1
		local width = (pc.sec.mesa.width or 14) / 2
		local q = pc.b + pc.dir * (HALF + 1.5) - normal * (turnSide * (width - 2.5))
		if farEnough(q, 3) then
			Props.shape("Cactus", q, Shapes.cactus(9 + rnd() * 5, pc.sec.pal.plant or PAL.alba.plant, rnd), 2.5)
		end
	end
end

-- CAÑÓN: piedras que caen a su sitio en cada golpe, ENCIMA DE LOS MUROS del
-- desfiladero (05/11/2026: antes iban al lado del camino, donde ahora está
-- el muro). Van medio golpe más allá de la esquina (en la esquina el muro
-- se abre) y no donde se salta (ahí no hay muro).
for b = 58, 74, 2 do
	local nearJump = false
	for _, j in ipairs(JUMPS) do
		if j.b > b - 0.6 and j.b < b + 1.6 then
			nearJump = true
		end
	end
	if not nearJump then
		local t = beat(b + 0.5)
		local pos, dir = at(t)
		local n = V(-dir.Z, 0, dir.X) * ((b % 4 == 0) and 1 or -1)
		local h = n:Dot(L.headAt(t)) < 0 and 1.2 or 2.6 -- (el muro de la cámara es bajo)
		local p = pos + n * (HALF + 1)
		local y = levelAt(t) + h
		model("Latido", { Anim = "rise", At = r3(beat(b) - 0.1), Duration = 0.28, Easing = "back" }, {
			{ n = "Piedra", p = V(p.X, y + 0.8, p.Z), s = V(1.4, 1.6, 1.4), r = { 0, 45, 0 }, c = PAL.canon.rock },
		})
		L.count("latidos")
	end
end

-- CARAVANA: camellos que cruzan, estandartes que brotan por frase.
for _, b in ipairs({ 80, 88, 96 }) do
	local pos = at(beat(b + 3))
	for _, sgn in ipairs({ -1, 1 }) do
		local p = besideRoad(pos, sgn, 1.4, 0.2)
		if p then
			local y = levelAt(beat(b + 3)) - 0.3
			model("Estandarte", { Anim = "rise", At = r3(beat(b) - P), Duration = 0.5, Easing = "back" }, {
				{ n = "Asta", p = V(p.X, y + 4, p.Z), s = V(0.4, 8, 0.4), c = { 150, 104, 80 } },
				{ n = "Pano", p = V(p.X, y + 6, p.Z), s = V(2.2, 3.2, 0.2), r = { 0, 45, 0 }, c = { 196, 84, 80 } },
			})
		end
	end
end

-- OASIS: el agua junto al camino y las luciérnagas de la calma.
walk(60, distAtTime(beat(106)), distAtTime(beat(128)), function(pos)
	part({ n = "Luciernagas", p = V(pos.X, -2 * L.DROP + 3, pos.Z), s = V(50, 6, 50), c = { 255, 236, 170 }, m = "Neon", tr = 0.35, a = { Emit = "fireflies", At = r3(beat(106)), Duration = r3(beat(128) - beat(106)) } })
end)

-- RUINAS: arcos de arenisca sobre el camino al empezar cada frase (y, donde
-- se apoyan, fuera las almenas y el parapeto de la muralla: si no, se meten
-- unos en otros).
local archFeet = {}
for k = 0, 3 do
	local b = 128 + k * 8 + 1
	if b < 144 or b > 152 then
		local pos, dir = at(beat(b))
		Props.arch(pos, dir, PAL.ruinas.stone, { 200, 130, 140 }, levelAt(beat(b)) - 0.3)
		local normal = V(-dir.Z, 0, dir.X)
		for _, sgn in ipairs({ -1, 1 }) do
			table.insert(archFeet, pos + normal * (sgn * (HALF + 3)))
		end
	end
end
for i = #L.objects, 1, -1 do
	local obj = L.objects[i]
	if obj.t == "part" and (obj.n == "Almena" or obj.n == "Parapeto") then
		for _, f in ipairs(archFeet) do
			local dx, dz = obj.p[1] - f.X, obj.p[3] - f.Z
			local reach = 2.4 + math.max(obj.s[1], obj.s[3]) / 2
			if dx * dx + dz * dz < reach * reach then
				table.remove(L.objects, i)
				break
			end
		end
	end
end

-- PILARES: chispas en cada salto del clímax (al despegar).
for _, j in ipairs(L.jumps) do
	if j.b > 160 then
		part({ n = "Chispas", p = V(j.pos.X, levelAt(j.t0) + 1, j.pos.Z), s = V(6, 2, 6), c = { 255, 226, 160 }, m = "Neon", tr = 0.35, a = { Emit = "sparks", At = r3(j.t0 - 0.05), Duration = 0.5, Rate = 40 } })
	end
end

-- NOCHE: faroles que laten a los lados y estrellas.
do
	-- (11/11: los faroles iban en el borde de la meseta; ahora la senda son
	-- losas sueltas y las luces son las de la rejilla)
	for _ = 1, 40 do
		local d = rnd() * TOTAL
		local pos = L.routeAt(d)
		local p = pos + DN * ((rnd() - 0.5) * 500) + V(0, 80 + rnd() * 120, 0)
		local s = 1 + rnd() * 1.5
		part({ n = "Estrella", p = p, s = V(s, s, s), r = { 45, 45, 0 }, c = { 255, 250, 236 }, m = "Neon", a = { Anim = "appear", At = r3(beat(200 + rnd() * 8)), Duration = 2 } })
	end
end
--[[
	LOS TERRENOS (11/11/2026, 2ª vuelta): lo que rodea a la senda en cada
	escena es UNA forma, el bloque de arenisca, ordenada de tres maneras.
	(Antes había aquí balcones con vasijas, pozos, puestos... por turnos:
	el dueño, "ponerlos a lo loco o sin sentido no hace nada".)
]]
local function nearHero(c, r)
	for _, h in ipairs(HEROES) do
		if (h.c - c).Magnitude < h.radius + r + 4 then
			return true
		end
	end
	return false
end
-- 1. ALBA: dos filas de bloques pegados a la senda que salen AL GOLPE,
-- alternando lados (el metrónomo que se ve). Matan como un muro: están.
do
	-- (1ª vuelta en Studio: con un bloque por golpe, de 1,4 a 3,2 de alto,
	-- el plano se veía vacío y los bloques parecían baldosas. Ahora van a los
	-- DOS lados en cada golpe, altos y escalonados, y el plano lleva ondas
	-- de arena: tiras bajas atravesadas, como dunas vistas desde arriba.)
	local half = 4.6 -- (el pasillo: las caras de dentro, a 5 del centro)
	local n = 0
	for b = 3, 31 do
		local t = beat(b)
		local pos, dir = at(t)
		local nrm = V(-dir.Z, 0, dir.X)
		for _, sgn in ipairs({ 1, -1 }) do
			local w = 4.4
			local c = pos + nrm * (sgn * (half + w / 2 + 0.4))
			if L.clearOfRoad(c.X, c.Z, 3) and farEnough(c, w / 2 + 0.5) and not nearHero(c, w) then
				-- (el del lado de la cámara, más bajo: no tapa la línea)
				local camSide = (nrm * sgn):Dot(L.headAt(t)) < 0
				local top = levelAt(t) + (camSide and 1.6 or 3.4) + ((b + (sgn > 0 and 0 or 1)) % 3) * (camSide and 0.5 or 1.5)
				local bottom = levelAt(t) - 6
				local late = (sgn > 0) and 0 or 0.5 -- (un lado al golpe, el otro al contratiempo)
				local from = { 0, -(top - levelAt(t) + 3), 0 }
				local at0 = r3(beat(b + late) - P * 2)
				part({ n = "BloqueAlba", p = V(c.X, (top + bottom) / 2, c.Z), s = V(w, top - bottom, w), c = mix(PAL.alba.body, 0.4 + ((b + sgn) % 2) * 0.12),
					a = { Solid = true, Anim = "slide", From = from, At = at0, Duration = 0.35, Easing = "back" } })
				part({ n = "BloqueAlba", p = V(c.X, top + 0.2, c.Z), s = V(w + 0.5, 0.4, w + 0.5), c = { 255, 246, 226 },
					a = { Anim = "slide", From = table.clone(from), At = at0, Duration = 0.35, Easing = "back" } })
				take(c, w / 2)
				n += 1
			end
		end
	end
	print("  bloques al golpe (alba): " .. n)
	-- las ondas de arena
	local ripples = 0
	local d0, d1 = 6, distAtTime(beat(31))
	for _ = 1, 260 do
		local pos, dir, t = L.routeAt(d0 + rnd() * (d1 - d0))
		local nrm = V(-dir.Z, 0, dir.X)
		local c = pos + nrm * ((rnd() < 0.5 and 1 or -1) * (9 + rnd() * 18))
		local len = 8 + rnd() * 12
		if L.clearOfRoad(c.X, c.Z, 4.5 + len * 0.36) and farEnough(c, len * 0.5) and not nearHero(c, len * 0.5) then
			part({ n = "Onda", p = V(c.X, levelAt(t) + 0.09, c.Z), s = V(len, 0.18, 1.2), r = { 0, 45, 0 }, c = mix(PAL.alba.cap, 0.16, { 150, 96, 60 }) })
			take(c, len * 0.5)
			ripples += 1
		end
	end
	print("  ondas de arena: " .. ripples)
end
-- 6. LA CIUDAD DE PILARES: pilares que crecen al acercarse, bajos junto a
-- la cámara (no tapan) y altos como torres donde no tapan.
do
	local pal = PAL.ruinas
	local n = 0
	walk(5, distAtTime(beat(128)), distAtTime(beat(159)), function(pos, dir, t, _, i)
		local nrm = V(-dir.Z, 0, dir.X)
		for _, sgn in ipairs({ -1, 1 }) do
			local w = 5 + rnd() * 5
			local c = pos + nrm * (sgn * (13 + rnd() * 30))
			if L.farFromRoad(c, w / 2 + 9) and farEnough(c, w / 2 + 1.5) and not nearHero(c, w) then
				local level = levelAt(t)
				local tall = L.viewClear(c, w / 2 + 10)
				local top = tall and (level + 12 + rnd() * 44) or (level - 3 - rnd() * 12)
				local bottom = level - 64
				-- (cuerpo y tapa suben juntos, y cerca: ver los bloques del alba)
				local a = { Anim = "slide", From = { 0, -(top - bottom), 0 }, Area = 100, Spread = 50, Easing = "out" }
				part({ n = "PilarCiudad", p = V(c.X, (top + bottom) / 2, c.Z), s = V(w, top - bottom, w), c = mix(pal.body, rnd() * 0.22), a = a })
				part({ n = "PilarCiudad", p = V(c.X, top + 0.3, c.Z), s = V(w + 0.8, 0.6, w + 0.8), c = mix(pal.stone, rnd() * 0.1), a = table.clone(a) })
				take(c, w / 2)
				n += 1
			end
		end
	end)
	print("  pilares de la ciudad: " .. n)
end
-- 8. LA NOCHE: una rejilla de bloques hasta donde se ve, más bajos que la
-- senda, y luces que se encienden en ola justo delante de la línea.
do
	local pal = PAL.noche
	local seen, n, lights = {}, 0, 0
	local CELL = 8
	walk(6, distAtTime(beat(205)), TOTAL - 46, function(pos, dir, t)
		local level = levelAt(t)
		for dx = -56, 56, CELL do
			for dz = -56, 56, CELL do
				local gx = math.floor((pos.X + dx) / CELL + 0.5) * CELL
				local gz = math.floor((pos.Z + dz) / CELL + 0.5) * CELL
				local key = gx * 100003 + gz
				if not seen[key] then
					seen[key] = true
					local c = V(gx, 0, gz)
					if L.clearOfRoad(gx, gz, 6.4) and not nearHero(c, 4) then
						local top = level - 1.2 - ((gx / CELL + gz / CELL * 3) % 4) * 0.9
						local bottom = level - 40
						part({ n = "Rejilla", p = V(gx, (top + bottom) / 2, gz), s = V(6.4, top - bottom, 6.4), c = mix(pal.body, 0.1 + ((gx / CELL + gz / CELL) % 2) * 0.1),
							a = { Anim = "slide", From = { 0, -10, 0 }, Area = 110, Spread = 60, Easing = "out" } })
						n += 1
						if (gx / CELL + 2 * gz / CELL) % 5 == 0 then
							part({ n = "LuzRejilla", p = V(gx, top + 0.6, gz), s = V(1.6, 1.2, 1.6), c = { 250, 170, 90 }, m = "Neon", tr = 0.15,
								a = { Anim = "appear", At = r3(t - 0.9 + rnd() * 0.3), Duration = 0.4 } })
							lights += 1
						end
					end
				end
			end
		end
	end)
	print("  rejilla de la noche: " .. n .. " bloques, " .. lights .. " luces")
end

-- LOS PROTAGONISTAS: cada uno en su pedestal (los del aire, sin él).
for _, h in ipairs(HEROES) do
	local s = L.sectionAt(h.t)
	local level = levelAt(h.t)
	local o = h.opts
	if o.air then
		local y = level + o.air
		local a
		if o.sail then
			-- el barco cruza despacio mientras dura su escena
			local d = L.headAt(h.t)
			a = { Anim = "move", Move = { r3(d.X * 70), 0, r3(d.Z * 70) }, At = r3(h.t - 5), Duration = 12, Easing = "linear" }
		else
			a = { Anim = "bob", Amplitude = o.bob or 2, Speed = 0.5 }
		end
		L.prefab(h.name, V(h.c.X, y, h.c.Z), { yaw = h.yaw, scale = h.scale, a = a })
	else
		local top = o.flat and level or (level - (h.drop or o.drop or 5))
		if not o.flat then
			local w = h.radius * 2 + 8
			L.terrace(h.c, w, w, top, { cap = mix(s.pal.cap, 0.08), body = s.pal.body })
			table.remove(L.terraces) -- (en su pedestal no se pintan % ni sellos)
		end
		L.prefab(h.name, V(h.c.X, top, h.c.Z), { yaw = h.yaw, scale = h.scale, a = { Anim = "rise", Area = 130, Spread = 60, Easing = "out" } })
	end
end
lap("momentos")

-- PICOS lejanos del color de cada sección (arenisca y rosa) y fondo.
Props.peaks(80, function(s)
	return { body = mix(s.pal.body, 0.35, s.pal.sky), cap = mix(s.pal.cap, 0.2, { 255, 252, 246 }) }
end)

-- MATAS y florecillas del desierto junto al camino (pocas).
walk(22, 10, TOTAL - 10, function(pos, _, _, s, i)
	-- (en el desfiladero y la muralla, a ese lado están los muros y almenas)
	if s.id ~= "caravana" and s.id ~= "oasis" then
		return
	end
	local p = besideRoad(pos, (i % 2 == 0) and 1 or -1, 0.6 + rnd() * 1.4, 0.2)
	if p and farEnough(p, 1) then
		if i % 3 == 0 then
			Props.flower(p, pick({ { 250, 170, 160 }, { 255, 236, 200 }, { 214, 170, 230 } }))
		else
			Props.tuft(p, mix(s.pal.plant or PAL.alba.plant, 0.1))
		end
		take(p, 0.8)
	end
end)
lap("fondo")

----------------------------------------------------------------------
-- La meta: una puerta de arenisca con tejado en pirámide
----------------------------------------------------------------------

do
	-- (06/11/2026) no una puerta: la senda entra en la montaña de noche y la
	-- línea sigue por el túnel y se va
	local y = levelAt(L.trace.t)
	L.tunnel({ stone = PAL.ruinas.stone, inner = PAL.noche.body, path = CREAM, rim = { 40, 150, 168 }, light = { 255, 222, 160 }, peak = mix(PAL.noche.body, 0.15), snow = PAL.noche.cap })
end

----------------------------------------------------------------------
-- Lo que se recoge, cámara, cielo y textos
----------------------------------------------------------------------

L.startMarker()
L.diamonds({ 14, 58, 84, 136, 170, 212 }) -- + dos en el aire + uno en el desvío de pasaderas
L.crowns({ 54, 132, 202 }) -- ~25 / 60 / 92 %
L.checkpoint(156)
L.cameraKeys(21)
local function sky(b, pal, blend, extra)
	local key = { b = b, fog = pal.sky, ambient = mix(pal.sky, 0.25, { 160, 130, 130 }), blend = blend, bloom = 0.35, sat = 0.12 }
	for k, v in pairs(extra or {}) do
		key[k] = v
	end
	return key
end
L.skyKeys({
	sky(-0.5, PAL.alba, 0.1),
	sky(32, PAL.campo, 4),
	sky(56, PAL.canon, 4),
	sky(77, PAL.caravana, 1.5, { bloom = 0.6 }),
	sky(106, PAL.oasis, 3),
	sky(128, PAL.ruinas, 3),
	-- EL APAGÓN (el suceso del nivel): el cielo se va a negro y, al volver,
	-- el mundo es de otro color. Sin toques dentro (158 a 160 no hay).
	sky(157.3, { sky = { 12, 12, 18 } }, 0.35, { bloom = 0.2 }),
	sky(159.2, PAL.pilares, 0.7, { bloom = 0.55 }),
	sky(204, PAL.noche, 4),
})
-- (06/11/2026: sin textos de guía; el dueño: "todo es intuitivo visualmente")
lap("marcadores")

----------------------------------------------------------------------
-- Comprobar, % y escribir
----------------------------------------------------------------------

-- (QUICK=1 lune run ...: sin los jugadores simulados, para mirar deprisa en
-- Studio; lo que se guarda en git se arma siempre entero)
local QUICK = require("@lune/process").env.QUICK == "1"
local length = L.verify({ airDiamonds = { L.jumps[1].t0 + 0.3, L.jumps[6].t0 + 0.3 }, quick = QUICK })
L.percentLabels(length)
L.write({
	name = "Ruta de Ámbar", length = length, audio = AUDIO, theme = "ambar", world = "desierto",
	order = 2, difficulty = 2,
	subtitle = "Del alba en las dunas a la noche, de pilar en pilar",
	credits = "Música: \"Arabian Night Caravan\" (DistroKid, Creator Store)",
	cover = { x = 30, z = 14, radius = 62 },
	header = {
		"Ruta de Ámbar — el segundo nivel del juego (05/11/2026).",
		"Siete paletas del desierto con \"Arabian Night Caravan\" (113,35 BPM).",
		"Son DATOS. Lo armó tools/levels/RutaDeAmbar.luau con el kit de tools/lib.",
	},
})
local _ = { model, pick }
