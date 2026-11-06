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
	canon = { sky = { 250, 196, 166 }, cap = { 234, 180, 120 }, body = { 206, 112, 86 }, plant = { 118, 160, 104 }, rock = { 214, 132, 104 } },
	caravana = { sky = { 253, 230, 160 }, cap = { 236, 196, 112 }, body = { 232, 168, 96 }, plant = { 128, 176, 100 }, rock = { 236, 196, 140 } },
	oasis = { sky = { 196, 234, 222 }, cap = { 236, 222, 174 }, body = { 214, 170, 120 }, plant = { 112, 182, 120 }, water = { 110, 204, 200 }, rock = { 222, 200, 160 } },
	ruinas = { sky = { 224, 198, 228 }, cap = { 238, 214, 190 }, body = { 200, 150, 150 }, stone = { 246, 224, 196 }, rock = { 224, 180, 176 } },
	pilares = { sky = { 248, 176, 172 }, cap = { 250, 216, 164 }, body = { 194, 112, 112 }, rock = { 226, 150, 140 } },
	noche = { sky = { 170, 162, 216 }, cap = { 222, 204, 194 }, body = { 150, 122, 164 }, rock = { 186, 160, 196 } },
}
local CREAM = { 255, 252, 246 } -- (casi blanco: sobre la arena, el crema no destacaba)
local mix3 = Kit.mix
local function sec(id, pal, b0, b1, form, width, crumble)
	return { id = id, pal = pal, b0 = b0, b1 = b1, form = form, crumble = crumble, route = { style = "path", color = CREAM }, mesa = { cap = pal.cap, body = pal.body, width = width } }
end
local SECTIONS = {
	sec("alba", PAL.alba, -10, 32, "rise", 18),
	sec("canon", PAL.canon, 32, 78, "rise", 14),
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
SECTIONS[2].route = { style = "trench", color = CREAM, wallColor = mix3(PAL.canon.body, 0.08) }
SECTIONS[4].mesa.width = 14
SECTIONS[5].mesa.style = "wall"
SECTIONS[6].route = { style = "none" }
SECTIONS[6].mesa.style = "pillars"

local L = Kit.begin({
	-- (06/11/2026: nunca lenta; el oasis iba a 22,7 studs/s y "no puede ser
	-- así". Ahora de 28,3 a 32,1)
	id = "RutaDeAmbar", bpm = 113.35, offset = 0.518, spb = 15,
	width = 8, depth = 3, drop = 10, falls = { 77, 105 },
	speeds = { { b = 78, spb = 17 }, { b = 106, spb = 15 }, { b = 128, spb = 16 }, { b = 158, spb = 17 }, { b = 204, spb = 15 } },
	jumps = JUMPS,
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
	branches = { {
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
	{ b = 0, fov = 58, offset = { -19, 27, -19 }, blend = 1 },
	{ b = 32, fov = 56, offset = { -17, 30, -17 }, blend = 3 },
	{ b = 74, fov = 70, offset = { -fallDir.X * 34 + (fallDir.X == 0 and -12 or 0), 36, -fallDir.Z * 34 + (fallDir.Z == 0 and -12 or 0) }, blend = 2 },
	{ b = 79, fov = 62, offset = { -22, 26, -22 }, blend = 1, shake = 0.2, roll = 2 },
	{ b = 81, fov = 62, offset = { -22, 26, -22 }, blend = 1.5, shake = 0, roll = 2 },
	{ b = 106, fov = 64, offset = { -24, 28, -24 }, blend = 3, roll = 0 },
	{ b = 128, fov = 60, offset = { -20, 27, -20 }, blend = 2, roll = -2 },
	{ b = 158, fov = 62, offset = { -18, 32, -18 }, blend = 1.5, roll = 0, shake = 0.2 },
	{ b = 162, fov = 62, offset = { -18, 32, -18 }, blend = 1, shake = 0 },
	{ b = 204, fov = 68, offset = { -28, 34, -28 }, blend = 3 },
})
L.route()
L.mesas()
L.backdrop()
local Props = LevelProps.bind(L)

----------------------------------------------------------------------
-- Las terrazas: una escena por terraza, en grupos, según la sección
----------------------------------------------------------------------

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
	local k = 0
	walk(34, 30, TOTAL - 30, function(pos, _, _, s)
		k += 1
		local sgn = (k % 2 == 0) and 1 or -1
		local base = L.bandBase(pos) + DEPTH
		local drops = s.id == "canon" and { 6, -14, 10, -20 } or { -6, -14, -10, -22, -4, -12 }
		for far = 12, 50, 4 do
			local sx, sz = 18 + rnd() * 30, 18 + rnd() * 30
			local size = math.min(sx, sz)
			local c = pos + DN * (sgn * (10 + far + math.max(sx, sz) / 2))
			if L.terraceFits(c, sx, sz, 3) then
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
	if pc.endKind == "turn" and pc.next and not pc.bridge and i % 3 == 0 and (pc.sec.id == "alba" or pc.sec.id == "caravana" or pc.sec.id == "noche") then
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
for b = 34, 74, 2 do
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
Props.caravans({ 82, 90, 98 })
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
	local d0 = distAtTime(beat(204))
	walk(10, d0, TOTAL - 6, function(pos, _, t, _, i)
		local sgn = (i % 2 == 0) and 1 or -1
		local p = besideRoad(pos, sgn, 4, 0.2)
		if p and farEnough(p, 1) then
			local y = levelAt(t) - 0.3
			model("Farol", nil, { { n = "Poste", p = V(p.X, y + 2.6, p.Z), s = V(0.4, 5.2, 0.4), c = { 120, 96, 120 } } })
			part({ n = "Luz", p = V(p.X, y + 5.4, p.Z), s = V(1, 1, 1), r = { 0, 45, 0 }, c = { 255, 222, 160 }, m = "Neon", a = { Anim = "pulse", At = r3(beat(204)) } })
			take(p, 1)
		end
	end)
	for _ = 1, 40 do
		local d = rnd() * TOTAL
		local pos = L.routeAt(d)
		local p = pos + DN * ((rnd() - 0.5) * 500) + V(0, 80 + rnd() * 120, 0)
		local s = 1 + rnd() * 1.5
		part({ n = "Estrella", p = p, s = V(s, s, s), r = { 45, 45, 0 }, c = { 255, 250, 236 }, m = "Neon", a = { Anim = "appear", At = r3(beat(200 + rnd() * 8)), Duration = 2 } })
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
	if s.id == "pilares" or s.id == "canon" or s.id == "ruinas" then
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
L.diamonds({ 14, 40, 58, 84, 136, 170, 212 }) -- + dos en el aire + uno en el desvío de pasaderas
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
	sky(32, PAL.canon, 4),
	sky(77, PAL.caravana, 1.5, { bloom = 0.6 }),
	sky(106, PAL.oasis, 3),
	sky(128, PAL.ruinas, 3),
	sky(158, PAL.pilares, 2, { bloom = 0.55 }),
	sky(204, PAL.noche, 4),
})
-- (06/11/2026: sin textos de guía; el dueño: "todo es intuitivo visualmente")
lap("marcadores")

----------------------------------------------------------------------
-- Comprobar, % y escribir
----------------------------------------------------------------------

local length = L.verify({ airDiamonds = { L.jumps[1].t0 + 0.3, L.jumps[6].t0 + 0.3 } })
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
