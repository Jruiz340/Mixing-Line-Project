--[[
	PRIMERA LUZ — cómo se armó el primer nivel del juego (04-05/11/2026).

	Este script NO es parte del juego: es el cuaderno de quien hizo el nivel.
	Coloca a mano, con números, cada pieza y lo escribe en
	src/ReplicatedStorage/DancingLine/Levels/PrimeraLuz.luau (DATOS: se juega
	como cualquier nivel y se puede copiar al editor). Nada corre al jugar.

	Lo que repiten todos los niveles está en el KIT (tools/lib/LevelKit.luau)
	y el decorado reutilizable en el CATÁLOGO (tools/lib/LevelProps.luau).
	Cómo se diseña un nivel y lo aprendido: tools/levels/MANUAL.md.

	HISTORIA. 1ª-4ª vueltas (04-05/11): ver la bitácora del manual. 5ª
	(05/11, ESTA): EL ARTE NUEVO. El dueño: "en gameplay es aburrido y
	estéticamente horrible; mira las capturas en su totalidad"; "su uso de
	colores vivos y bien contrastados, la buena forma de crear montañas u
	objetos e integrarlos, los colores pastel o suaves; no hay tanto caos
	visual; la ambientación es lo que debes investigar". Tras ver las 75
	hojas de capturas y hacer una escena de muestra en Studio:
	  - UNA FAMILIA DE COLOR POR SECCIÓN: el cielo, la niebla y el FONDO
	    (un plano hondo que Stage pinta del color del cielo) son el mismo
	    tono; el suelo, un tono hermano; la línea coral, el único acento.
	  - POCAS FORMAS, GRANDES Y LIMPIAS: una meseta por tramo (pradera y
	    acantilado), el camino crema encima, terrazas a los lados donde va
	    el decorado EN GRUPOS, mesetas lejanas que se funden en el cielo.
	  - FACETAS: árboles, pinos y rocas de bloques girados; el sol de lado
	    hace que cada cara tenga su tono. Todo liso (sin texturas).
	  - Un MOMENTO por sección (el arco de salida, los farolillos del lago,
	    la cascada, el molino, los arcos del huerto, la puerta).

	LA CANCIÓN: "Early Morning Uplift (c)" (KPM Main Series, cortesía de APM
	Music; Creator Store 9045830879). 105 BPM, primer golpe a 0,168 s.
	Entrada 0-11 compases, crece 12-23, respiración 24-25, segundo acto
	26-49, se apaga 50-52.

	LAS SECCIONES (paleta / escena / momento):
	  1. LAVANDA (0-11): cielo lavanda, pradera menta, acantilados lila;
	     pinos turquesa en grupos, faroles, cristales que suben al golpe.
	     El arco de salida.
	  2. ROSA (12-23): el lago. Cielo rosa, agua menta, un muelle de tablas
	     que sale del agua, islotes con cerezos; los farolillos despegan.
	  3. LA RESPIRACIÓN (24-25): cielo melocotón, dos caídas por mesetas de
	     roca y la cascada.
	  4. DORADO (26-37): cielo dorado, pradera lima, bancales de trigo en
	     hileras, el molino, estandartes que brotan, rebaños.
	  5. MENTA (38-49): cielo menta, prado verde, acantilados durazno,
	     cerezos en flor y arcos sobre el camino. La puerta de la meta.

	DIFICULTAD: el primer nivel. 86 toques en 1:55, siempre en el golpe;
	ráfaga máxima de 4, anunciada; camino de 8 sobre meseta de 14; coronas
	al 24/53/89 % y un corazón al 75 %; 10 diamantes (uno se coge cayendo).

	Uso, desde dancing-line:   lune run tools/levels/PrimeraLuz
]]

local Kit = require("../lib/LevelKit")
local LevelProps = require("../lib/LevelProps")

----------------------------------------------------------------------
-- La canción, los toques y las secciones
----------------------------------------------------------------------

local TAPS = {}
local function add(list)
	for _, b in ipairs(list) do
		table.insert(TAPS, b)
	end
end
--[[
	(06/11/2026) MÁS DIFÍCIL Y SIN REPETIR. El dueño: "los toques y los
	niveles son absurdamente fáciles, no te hacen esforzarte; el gameplay no
	te hace pensar, ya sabes lo que vendrá". Cada frase de 8 golpes trae su
	propio dibujo (con contratiempos de medio golpe y ráfagas), y ninguna se
	repite tal cual. Lo que manda: no tocar en el aire de un salto ni pegado
	a una caída (el kit lo comprueba).
]]
-- la noche: se entra suave, pero ya con síncopas
add({ 8, 12, 16, 20, 22, 24, 28, 30, 32, 36, 38, 39, 40, 44, 46 })
-- el lago: frases distintas
add({ 48, 50, 51, 52, 54 })
add({ 56, 57.5, 59, 60, 62, 63 })
add({ 64, 66, 66.5, 67, 68, 70 })
add({ 72, 73, 74, 76, 77, 78 })
add({ 80, 82, 84, 84.5, 85, 86, 87 })
add({ 88, 89, 90, 91, 92, 94 }) -- la ráfaga antes de la cascada
add({ 99 }) -- entre las dos caídas
-- el amanecer: frases con medio golpe (saltos en 126,4 y 142,4)
add({ 104, 106, 107, 108, 110, 111 })
add({ 112, 113, 114, 116, 117.5, 118 })
add({ 120, 122, 123, 124, 126 })
add({ 128, 129, 130, 131, 132, 134 })
add({ 136, 138, 139.5, 140, 142 })
add({ 144, 145, 146, 148, 149, 150, 151 })
-- la mañana: el clímax, sobre el puente que se cae (saltos en 166,4 y 182,4)
add({ 152, 153, 154, 155, 156, 158 })
add({ 160, 162, 163, 164, 165, 166 })
add({ 168, 169, 170, 172, 173, 174, 175 })
add({ 176, 178, 179, 180, 182 })
add({ 184, 186, 187 })
add({ 190, 192, 194, 196 })

-- Las PALETAS (una familia por sección; el cielo = la niebla = el fondo).
local PAL = {
	lavanda = { sky = { 206, 198, 240 }, cap = { 150, 206, 176 }, body = { 184, 168, 226 }, far = { 190, 178, 230 }, tree = { { 92, 176, 150 }, { 108, 190, 160 }, { 80, 160, 140 } }, rock = { 190, 176, 226 } },
	rosa = { sky = { 252, 204, 206 }, water = { 150, 222, 218 }, bed = { 120, 176, 180 }, islet = { 168, 214, 150 }, isletBody = { 236, 170, 160 }, tree = { { 248, 166, 176 }, { 252, 198, 198 }, { 242, 148, 164 } } },
	melocoton = { sky = { 252, 212, 176 }, cap = { 164, 208, 126 }, body = { 232, 154, 120 }, rock = { 236, 186, 160 } },
	dorado = { sky = { 253, 226, 166 }, cap = { 196, 216, 108 }, body = { 236, 168, 108 }, far = { 240, 196, 140 }, wheat = { { 246, 206, 108 }, { 236, 190, 92 } }, tree = { { 172, 206, 96 }, { 188, 214, 104 }, { 160, 196, 90 } } },
	menta = { sky = { 204, 238, 226 }, cap = { 150, 212, 120 }, body = { 240, 176, 144 }, far = { 214, 228, 206 }, tree = { { 248, 168, 178 }, { 252, 200, 200 }, { 244, 150, 166 } }, rock = { 226, 200, 190 } },
}
local CREAM = { 253, 242, 224 }

local SECTIONS = {
	{ id = "noche", pal = PAL.lavanda, b0 = -10, b1 = 48, form = "rise",
		route = { style = "path", color = CREAM }, mesa = { cap = PAL.lavanda.cap, body = PAL.lavanda.body, width = 20 } },
	{ id = "alba", pal = PAL.rosa, b0 = 48, b1 = 96, form = "float",
		route = { style = "planks", tile = { { 222, 168, 112 }, { 210, 156, 102 } }, mat = "WoodPlanks", thick = 0.8 }, mesa = { style = "lake" } },
	{ id = "caida", pal = PAL.melocoton, b0 = 96, b1 = 104, form = "rise",
		route = { style = "path", color = CREAM }, mesa = { cap = PAL.melocoton.cap, body = PAL.melocoton.body } },
	{ id = "amanecer", pal = PAL.dorado, b0 = 104, b1 = 152, form = "rise",
		route = { style = "path", color = CREAM }, mesa = { cap = PAL.dorado.cap, body = PAL.dorado.body } },
	{ id = "manana", pal = PAL.menta, b0 = 152, b1 = 188, form = "side",
		route = { style = "path", color = CREAM }, mesa = { cap = PAL.menta.cap, body = PAL.menta.body, width = 12 } },
	-- la CODA: ancha y tranquila hasta la puerta (curva de tensión del informe)
	{ id = "coda", pal = PAL.menta, b0 = 188, b1 = 400, form = "side",
		route = { style = "path", color = CREAM }, mesa = { cap = PAL.menta.cap, body = PAL.menta.body, width = 20 } },
}

--[[
	EL JUEGO (5ª vuelta, tras repasar las reglas del informe, sección 12):
	  - Curva de tensión: intro ANCHA (meseta de 20), prueba (el muelle de 8
	    sobre el agua), cambio (las caídas), clímax ESTRECHO (meseta de 12 y
	    un PUENTE de tablas sobre el vacío), coda ancha.
	  - La IDEA del nivel: los SALTOS. Cuatro impulsos que lanzan sobre un
	    hueco, siempre en la respiración entre dos frases (golpe 6,4 de la
	    frase: el siguiente toque cae ya en el suelo).
	  - Más energía en el segundo acto: 16 studs por golpe desde el
	    amanecer; vuelve a 14 en la coda.
]]
local L = Kit.begin({
	-- (06/11/2026, el dueño: "hay partes donde la línea es muy lenta, no
	-- puede ser así": 28 studs/s de base, 31,5 en el segundo acto)
	id = "PrimeraLuz", bpm = 105, offset = 0.168, spb = 16,
	width = 8, depth = 3, drop = 10, falls = { 97, 100.5 },
	speeds = { { b = 104, spb = 18 }, { b = 189, spb = 16 } },
	-- (rise 3,2: con la gravedad de 45 el vuelo de 4 caía encima del toque siguiente)
	jumps = { { b = 126.4, rise = 3.2 }, { b = 142.4, rise = 3.2 }, { b = 166.4, rise = 3.2 }, { b = 182.4, rise = 3.2 } },
	bridges = { { b0 = 168, b1 = 180, crumble = true } }, -- (las tablas se caen al pasar)
	taps = TAPS, endBeat = 202, sections = SECTIONS, seed = 20261105,
})
local AUDIO = "rbxassetid://9045830879"

local V, r3, mix, lap = L.V, L.r3, L.mix, L.lap
local P, beat, at, levelAt = L.P, L.beat, L.at, L.levelAt
local WIDTH, HALF, DEPTH, DROP, FALLS, END_BEAT = L.WIDTH, L.HALF, L.DEPTH, L.DROP, L.FALLS, L.END_BEAT
local part, model, rnd, pick = L.part, L.model, L.rnd, L.pick
local take, farEnough, besideRoad = L.take, L.farEnough, L.besideRoad
local walk, distAtTime, TOTAL = L.walk, L.distAtTime, L.TOTAL
local diag, DN, fallDir, fallEdges = L.diag, L.DN, L.fallDir, L.fallEdges
local finishPos, finishDir = L.finishPos, L.finishDir

----------------------------------------------------------------------
-- La cámara, el camino, las mesetas y el fondo
----------------------------------------------------------------------

local CAM = {
	{ b = 0, fov = 58, offset = { -19, 27, -19 }, blend = 1 },
	{ b = 46, fov = 60, offset = { -22, 25, -22 }, blend = 3 },
	{ b = 92, fov = 70, offset = { -fallDir.X * 36 + (fallDir.X == 0 and -12 or 0), 36, -fallDir.Z * 36 + (fallDir.Z == 0 and -12 or 0) }, blend = 2.4 },
	{ b = 104, fov = 66, offset = { -21, 29, -21 }, blend = 0.9, shake = 0.25 },
	{ b = 106, fov = 62, offset = { -20, 28, -20 }, blend = 1.5, shake = 0 },
	{ b = 152, fov = 62, offset = { -22, 27, -18 }, blend = 2, roll = 2.5 },
	{ b = 190, fov = 60, offset = { -20, 27, -20 }, blend = 2, roll = 0 },
	{ b = 198, fov = 68, offset = { -30, 36, -30 }, blend = 2.4 },
}
L.camera(CAM)
L.route()
L.mesas()
L.backdrop()
local Props = LevelProps.bind(L)

local D_ALBA, D_CAIDA = distAtTime(beat(48)), distAtTime(beat(96))

----------------------------------------------------------------------
-- 1. EL LAGO (rosa): agua que mata, lecho, pilotes, islotes con cerezos
----------------------------------------------------------------------

do
	local x0, x1, z0, z1 = math.huge, -math.huge, math.huge, -math.huge
	for _, pc in ipairs(L.pieces) do
		if pc.sec.id == "alba" then
			x0, x1 = math.min(x0, pc.rect.x0), math.max(x1, pc.rect.x1)
			z0, z1 = math.min(z0, pc.rect.z0), math.max(z1, pc.rect.z1)
		end
	end
	-- el lago acaba en el borde de la primera caída (allí cae la cascada)
	local edge = L.along(fallEdges[1])
	x0, z0 = x0 - 60, z0 - 60
	if fallDir.X ~= 0 then
		x1 = math.min(x1 + 60, edge)
		z1 = z1 + 60
	else
		z1 = math.min(z1 + 60, edge)
		x1 = x1 + 60
	end
	local cx, cz, sx, sz = (x0 + x1) / 2, (z0 + z1) / 2, x1 - x0, z1 - z0
	part({ n = "Agua", p = V(cx, -2.6, cz), s = V(sx, 0.8, sz), c = PAL.rosa.water, tr = 0.05 }) -- (liso: el Glass reflejaba el cielo blanco)
	-- el lecho: sólido (caer al agua es perder)
	part({ n = "Lecho", p = V(cx, -5 - 30, cz), s = V(sx, 60, sz), c = PAL.rosa.bed, a = { Solid = true } })
	-- pilotes bajo el muelle (salen del agua con él)
	walk(10, D_ALBA, D_CAIDA - 4, function(pos, dir, _, sec)
		local normal = V(-dir.Z, 0, dir.X)
		for _, sgn in ipairs({ -1, 1 }) do
			local q = pos + normal * (sgn * (HALF - 0.6))
			part({ n = "Pilote", p = V(q.X, -3, q.Z), s = V(0.7, 4.4, 0.7), c = { 176, 120, 82 }, a = L.formOf(sec, 1) })
		end
	end)
	-- ISLOTES con cerezos, a los lados (pocos, grandes)
	local islets = 0
	walk(46, D_ALBA + 20, D_CAIDA - 20, function(pos, _, _, _, i)
		local sgn = (i % 2 == 0) and 1 or -1
		for far = 18, 40, 4 do
			local size = 18 + rnd() * 10
			local c = pos + DN * (sgn * (far + size / 2))
			if L.terraceFits(c, size, size, 2) then
				L.terrace(c, size, size, -1.4, { cap = PAL.rosa.islet, body = PAL.rosa.isletBody, depth = 8 })
				for _ = 1, 2 + math.floor(rnd() * 2) do
					local q = c + V((rnd() - 0.5) * size * 0.5, 0, (rnd() - 0.5) * size * 0.5)
					Props.gemTree(q, 12 + rnd() * 5, PAL.rosa.tree)
				end
				islets += 1
				break
			end
		end
	end)
	L.counts.islotes = islets
	-- NENÚFARES grandes y pocos, en grupos
	walk(16, D_ALBA, D_CAIDA - 6, function(pos, _, _, _, i)
		if i % 2 == 0 then
			local p = besideRoad(pos, (i % 4 == 0) and 1 or -1, 2 + rnd() * 8)
			if p and farEnough(p, 2) then
				for _ = 1, 3 do
					local q = p + V((rnd() - 0.5) * 4, 0, (rnd() - 0.5) * 4)
					part({ n = "Nenufar", p = V(q.X, -2.12, q.Z), s = V(2.4, 0.15, 2.4), r = { 0, math.floor(rnd() * 90), 0 }, c = { 130, 198, 140 } })
				end
				if rnd() < 0.4 then
					part({ n = "Flor", p = V(p.X, -1.8, p.Z), s = V(0.8, 0.6, 0.8), r = { 0, 45, 0 }, c = { 252, 214, 222 } })
				end
				take(p, 2)
			end
		end
	end)
	-- LOS FAROLILLOS flotan y despegan cuando el cielo se vuelve más rosa (golpe 72)
	local launched = 0
	walk(9, distAtTime(beat(56)), distAtTime(beat(92)), function(pos, _, _, _, i)
		local sgn = (i % 2 == 0) and 1 or -1
		local p = besideRoad(pos, sgn, 4 + rnd() * 20)
		if p and farEnough(p, 1.5) then
			local high = 34 + rnd() * 50
			local drift = V((rnd() - 0.5) * 24, 0, (rnd() - 0.5) * 24)
			local top = p + drift + V(0, high, 0)
			model("Farolillo", { Anim = "slide", From = { -drift.X, -(high + 0.4), -drift.Z }, At = r3(beat(72) + launched * 0.28), Duration = 9, Easing = "inout" }, {
				{ n = "Papel", p = top, s = V(1.5, 1.9, 1.5), c = { 255, 206, 150 }, m = "Neon", tr = 0.05 },
				{ n = "Aro", p = top + V(0, 1.05, 0), s = V(1.7, 0.2, 1.7), c = { 196, 132, 96 } },
			})
			take(p, 1.2)
			launched += 1
		end
	end)
	L.counts.farolillos = launched
end
lap("lago")

----------------------------------------------------------------------
-- 2. LAS TERRAZAS: el escenario del decorado, a los lados, en grupos
----------------------------------------------------------------------

-- Lo que va en cada terraza según la sección (una escena, no cosas sueltas).
local SITES = {}
local function vignette(sec, c, size, top)
	local pal = sec.pal
	if sec.id == "noche" then
		-- (v3: conos de verdad, más altos y de varios tamaños)
		for _ = 1, 4 + math.floor(rnd() * 3) do
			local q = c + V((rnd() - 0.5) * size * 0.7, 0, (rnd() - 0.5) * size * 0.7)
			Props.conePine(q, 12 + rnd() * 12, pick(pal.tree))
		end
		if rnd() < 0.6 then
			Props.facetRock(c + V((rnd() - 0.5) * size * 0.4, 0, (rnd() - 0.5) * size * 0.4), 2.5 + rnd() * 2, pal.rock)
		end
	elseif sec.id == "caida" then
		for _ = 1, 3 do
			Props.facetRock(c + V((rnd() - 0.5) * size * 0.6, 0, (rnd() - 0.5) * size * 0.6), 3 + rnd() * 3, pal.rock)
		end
	elseif sec.id == "amanecer" then
		-- bancales de trigo en HILERAS ordenadas, de dos dorados
		local rows = math.floor(size / 5)
		for k = 0, rows - 1 do
			local q = c + V(-size / 2 + 2.5 + k * 5, 0, 0)
			part({ n = "Trigo", p = V(q.X, top + 0.9, q.Z), s = V(3.2, 1.8, size - 5), c = pal.wheat[1 + (k % 2)], a = { Anim = "bob", Amplitude = 0.1, Speed = r3(0.8 + rnd() * 0.4) } })
		end
		L.count("trigo", rows)
	else
		-- (v3: copas redondas facetadas y grandes; cerezos y frutales mezclados)
		for k = 1, 2 + math.floor(rnd() * 2) do
			local q = c + V((rnd() - 0.5) * size * 0.55, 0, (rnd() - 0.5) * size * 0.55)
			if k % 2 == 0 then
				Props.gemTree(q, 14 + rnd() * 6, { { 132, 196, 96 }, { 120, 186, 88 }, { 146, 204, 104 } }, { 230, 96, 84 })
			else
				Props.gemTree(q, 14 + rnd() * 6, pal.tree)
			end
		end
		if rnd() < 0.5 then
			Props.facetRock(c + V((rnd() - 0.5) * size * 0.4, 0, (rnd() - 0.5) * size * 0.4), 2 + rnd() * 2, pal.rock)
		end
	end
end
do
	-- (06/11/2026) "que todo se vaya generando a medida que pasamos": las
	-- terrazas y lo que llevan SUBEN cuando la línea se acerca
	L.ambientAnim = L.RISE_NEAR
	local k = 0
	walk(34, 30, TOTAL - 30, function(pos, _, _, sec)
		if sec.id == "alba" then
			return
		end
		k += 1
		local sgn = (k % 2 == 0) and 1 or -1
		local base = L.bandBase(pos) + DEPTH -- el nivel del camino aquí
		-- (variadas: alturas y tamaños distintos, y a veces dos pisos; las
		-- columnas todas iguales cansaban)
		local drops = { -6, -16, -10, -24, -4, -12 }
		for far = 12, 50, 4 do
			local sx, sz = 18 + rnd() * 30, 18 + rnd() * 30
			local size = math.min(sx, sz)
			local c = pos + DN * (sgn * (10 + far + math.max(sx, sz) / 2))
			if L.terraceFits(c, sx, sz, 3) then
				local top = base + drops[1 + (k % #drops)]
				L.terrace(c, sx, sz, top, { cap = mix(sec.pal.cap, 0.08), body = sec.pal.body })
				if rnd() < 0.35 and math.max(sx, sz) > 30 then
					-- un segundo piso, más pequeño y más alto, a un lado
					local c2 = c + V((rnd() - 0.5) * sx * 0.3, 0, (rnd() - 0.5) * sz * 0.3)
					local s2 = size * 0.5
					if L.viewClear(c2, s2 * 0.5) then
						L.terrace(c2, s2, s2, top + 5, { cap = mix(sec.pal.cap, 0.14), body = mix(sec.pal.body, 0.06) })
						vignette(sec, c2, s2, top + 5)
					end
				end
				table.insert(SITES, { c = c, size = size, top = top, sec = sec })
				-- (06/11) árboles con ritmo: en la mañana y la coda, algunas
				-- terrazas laten con el golpe en vez de subir
				if (sec.id == "manana" or sec.id == "coda") and rnd() < 0.45 then
					L.ambientAnim = { Anim = "pulse", At = r3(beat(152)) }
				end
				vignette(sec, c, size, top)
				L.ambientAnim = L.RISE_NEAR
				break
			end
		end
	end)
	L.ambientAnim = nil
end
lap("terrazas")

----------------------------------------------------------------------
-- 3. LOS MOMENTOS de cada sección
----------------------------------------------------------------------

-- LAVANDA: el arco de salida, faroles, cristales lila que suben en cada
-- golpe junto al camino (en el filo de la meseta) y luciérnagas.
Props.arch(V(16, 0, 0), V(1, 0, 0), { 246, 238, 250 }, { 176, 150, 220 }, -0.3)
for b = 2, 46, 2 do
	local pos = at(beat(b))
	local p = besideRoad(pos, (b % 4 == 0) and 1 or -1, 1, 0.2)
	if p then
		model("Latido", { Anim = "rise", At = r3(beat(b) - 0.12), Duration = 0.3, Easing = "back" }, {
			{ n = "Cristal", p = V(p.X, -0.3 + 0.9, p.Z), s = V(1, 1.8, 1), r = { 0, 45, 0 }, c = { 214, 200, 250 }, m = "Glass", tr = 0.1 },
		})
		L.count("latidos")
	end
end
for _, b in ipairs({ 16, 28, 40 }) do
	local pos = at(beat(b))
	local p = besideRoad(pos, (b % 8 == 0) and 1 or -1, 1.6, 0.2)
	if p then
		Props.lamp(p, -0.3)
	end
end
walk(80, 20, D_ALBA, function(pos)
	part({ n = "Luciernagas", p = V(pos.X, 3, pos.Z), s = V(50, 6, 50), c = { 255, 230, 160 }, m = "Neon", tr = 0.35, a = { Emit = "fireflies", At = 0, Duration = r3(beat(70)) } })
end)

-- LA RESPIRACIÓN: la cascada del lago al valle, a cada lado del camino.
do
	local _, dir = at(beat(FALLS[1]))
	local normal = V(-dir.Z, 0, dir.X)
	for i, e in ipairs(fallEdges) do
		local yTop = -DEPTH - DROP * (i - 1)
		for _, sgn in ipairs({ -1, 1 }) do
			local p = e + normal * (sgn * (HALF + 9)) + dir * 0.6
			part({ n = "Cascada", p = V(p.X, yTop - 20, p.Z), s = dir.X ~= 0 and V(1, 40, 10) or V(10, 40, 1), c = { 214, 242, 242 }, tr = 0.2 })
			part({ n = "Espuma", p = V(p.X, yTop - DROP + 0.4, p.Z) + dir * 3, s = V(10, 1, 10), c = { 250, 252, 252 }, tr = 0.2, a = { Emit = "dust", At = 0, Rate = 6 } })
		end
	end
	for k = 1, 9 do
		local start = fallEdges[1] + V((rnd() - 0.5) * 30, -1, (rnd() - 0.5) * 30)
		local fly = diag * (60 + rnd() * 50) + V((rnd() - 0.5) * 40, 38 + rnd() * 26, (rnd() - 0.5) * 40)
		local p = start + fly
		model("Pajaro", { Anim = "slide", From = { -fly.X, -fly.Y, -fly.Z }, At = r3(beat(96.6) + k * 0.12), Duration = r3(3.2 + rnd()), Easing = "in" }, {
			{ n = "Cuerpo", p = p, s = V(0.8, 0.5, 1.2), r = { 0, 45, 0 }, c = { 250, 246, 240 } },
			{ n = "Ala", p = p + V(-0.6, 0.25, 0.6), s = V(1.6, 0.15, 0.6), r = { 0, 45, 18 }, c = { 240, 232, 226 } },
			{ n = "Ala", p = p + V(0.6, 0.25, -0.6), s = V(1.6, 0.15, 0.6), r = { 0, 45, -18 }, c = { 240, 232, 226 } },
		})
	end
end

-- DORADO: el molino en la terraza más grande, estandartes que brotan en
-- cada frase, rebaños que cruzan y polen.
do
	local best = nil
	for _, s in ipairs(SITES) do
		if s.sec.id == "amanecer" and (not best or s.size > best.size) then
			best = s
		end
	end
	if best then
		Props.windmill(best.c.X + best.size * 0.25, best.c.Z + best.size * 0.25)
	end
	for k = 0, 5 do
		local b = 104 + k * 8
		local pos = at(beat(b + 3))
		for _, sgn in ipairs({ -1, 1 }) do
			local p = besideRoad(pos, sgn, 1.4, 0.2)
			if p then
				local y = levelAt(beat(b + 3)) - 0.3
				model("Estandarte", { Anim = "rise", At = r3(beat(b) - P), Duration = 0.55, Easing = "back" }, {
					{ n = "Asta", p = V(p.X, y + 4, p.Z), s = V(0.4, 8, 0.4), c = { 150, 104, 80 } },
					{ n = "Pano", p = V(p.X, y + 6, p.Z), s = V(2.2, 3.2, 0.2), r = { 0, 45, 0 }, c = { 236, 104, 88 } },
				})
				L.count("estandartes")
			end
		end
	end
	Props.flocks({ 110, 122, 134, 146 })
	for _, b in ipairs({ 112, 136 }) do
		local q = at(beat(b))
		part({ n = "Polen", p = V(q.X, -2 * DROP + 4, q.Z), s = V(50, 6, 50), c = { 255, 236, 170 }, m = "Neon", tr = 0.35, a = { Emit = "pollen", At = r3(beat(104)), Rate = 10 } })
	end
	-- (06/11) LA HISTORIA: con el sol suben globos del valle (Decor "globo")
	for k, b in ipairs({ 104, 110, 118 }) do
		local q = at(beat(b))
		local side = L.sideAt(beat(b)) * ((k % 2 == 0) and 1 or -1)
		local p = q + side * (60 + rnd() * 30) + L.headAt(beat(b)) * (50 + rnd() * 30)
		local rise = { Anim = "slide", From = { 0, -70, 0 }, At = r3(beat(b) - 1), Duration = r3(10 + rnd() * 4), Easing = "out" }
		Props.place("Globo", p, -2 * DROP + 26 + rnd() * 14, L.decor("globo", { seed = 40 + k, scale = 2.2 + rnd() * 0.6 }), rise)
		L.count("globos")
	end
	local pos = at(beat(104) + P)
	part({ n = "Destello", p = V(pos.X, -2 * DROP + 1, pos.Z), s = V(18, 2, 18), c = { 255, 236, 150 }, m = "Neon", tr = 0.35, a = { Emit = "sparks", At = r3(beat(104)), Duration = 1.6, Rate = 50 } })
end

-- MENTA: arcos sobre el camino al empezar cada frase, pétalos.
for k = 0, 4 do
	local b = 152 + k * 8 + 1
	if b < 168 or b > 180 then -- (no sobre el puente)
		local pos, dir = at(beat(b))
		Props.arch(pos, dir, { 250, 242, 230 }, { 240, 150, 128 }, levelAt(beat(b)) - 0.3)
	end
end
for _, b in ipairs({ 156, 172, 188 }) do
	local pos = at(beat(b))
	part({ n = "Petalos", p = V(pos.X, -2 * DROP + 6, pos.Z), s = V(40, 4, 40), c = { 255, 210, 210 }, m = "Neon", tr = 0.35, a = { Emit = "petals", At = r3(beat(152)), Rate = 8 } })
end
Props.birds({ 60, 116, 164 })

-- LA CODA, de fiesta (v3: estaba vacía): arriates de flores en hilera a los
-- dos lados del camino y faroles que LATEN con el golpe, hasta la puerta.
do
	local d0 = distAtTime(beat(189))
	walk(6, d0, TOTAL - 6, function(pos, _, t, _, i)
		local y = levelAt(t) - 0.3
		for _, sgn in ipairs({ -1, 1 }) do
			local p = besideRoad(pos, sgn, 2.2, 0.2)
			if p and farEnough(p, 1.2) then
				local petal = ({ { 250, 214, 222 }, { 255, 244, 236 }, { 150, 176, 236 }, { 252, 196, 170 } })[1 + ((i + (sgn > 0 and 1 or 0)) % 4)]
				Props.flower(p, petal)
				take(p, 1)
			end
		end
		if i % 3 == 0 then
			local sgn = (i % 6 == 0) and 1 or -1
			local p = besideRoad(pos, sgn, 4.6, 0.2)
			if p and farEnough(p, 1) then
				model("Farol", nil, {
					{ n = "Poste", p = V(p.X, y + 2.6, p.Z), s = V(0.4, 5.2, 0.4), c = { 196, 150, 120 } },
				})
				part({ n = "Luz", p = V(p.X, y + 5.4, p.Z), s = V(1, 1, 1), r = { 0, 45, 0 }, c = { 255, 222, 160 }, m = "Neon", a = { Anim = "pulse", At = r3(beat(189)) } })
				take(p, 1)
				L.count("faroles")
			end
		end
	end)
end
lap("momentos")

-- LAS MESETAS LEJANAS, del color de cada sección, que se funden en el cielo.
-- (v3: sin mesetas lejanas de caja, que se veían como cajones; solo PICOS de
-- pirámide con la cumbre clara, más seguidos)
Props.peaks(80, function(sec)
	local pal = sec.pal
	local body = pal.far or pal.body or pal.isletBody
	return { body = mix(body, 0.3, pal.sky), cap = mix({ 255, 252, 248 }, 0.25, pal.sky) }
end)

-- ÁRBOLES GRANDES en las esquinas de fuera del camino (enmarcan, como en las
-- referencias) y unas MATAS y FLORES junto al camino, para dar escala.
do
	for i, pc in ipairs(L.pieces) do
		local sec = pc.sec
		if pc.endKind == "turn" and pc.next and not pc.bridge and (sec.id == "noche" or sec.id == "manana" or sec.id == "coda") and i % 3 == 0 then
			-- la esquina de fuera: hacia donde iba la línea, del lado contrario al giro
			local normal = V(-pc.dir.Z, 0, pc.dir.X)
			local turnSide = pc.next.dir:Dot(normal) > 0 and 1 or -1
			local width = (sec.mesa and sec.mesa.width or 14) / 2
			local q = pc.b + pc.dir * (HALF + 1.5) - normal * (turnSide * (width - 2.5))
			if farEnough(q, 3) then
				if sec.id == "noche" then
					Props.conePine(q, 16 + rnd() * 8, pick(sec.pal.tree))
				else
					Props.gemTree(q, 16 + rnd() * 6, sec.pal.tree)
				end
			end
		end
	end
	walk(18, 10, TOTAL - 10, function(pos, _, _, sec, i)
		if sec.id == "alba" or sec.id == "caida" then
			return
		end
		local p = besideRoad(pos, (i % 2 == 0) and 1 or -1, 0.6 + rnd() * 1.2, 0.2)
		if p and farEnough(p, 1) then
			if sec.id == "noche" then
				Props.tuft(p, { 120, 186, 156 })
			elseif sec.id == "amanecer" then
				Props.tuft(p, { 176, 196, 92 })
			elseif i % 3 == 0 then
				Props.flower(p, pick({ { 150, 176, 236 }, { 250, 214, 222 }, { 255, 244, 236 } }))
			else
				Props.tuft(p, { 124, 190, 104 })
			end
			take(p, 0.8)
			L.count("detalles")
		end
	end)
end
lap("fondo")

----------------------------------------------------------------------
-- 4. La meta: puerta crema y coral, y la celebración
----------------------------------------------------------------------

do
	-- (06/11/2026) no una puerta: la senda entra en una montaña y la línea
	-- sigue por el túnel y se va (ver L.tunnel y LineClient)
	local y = -2 * DROP
	L.tunnel({ stone = { 250, 240, 228 }, inner = { 214, 170, 160 }, path = CREAM, rim = { 236, 84, 72 }, light = { 255, 222, 160 }, peak = { 228, 168, 150 } })
end

----------------------------------------------------------------------
-- 5. Lo que se recoge, la salida, cámara, cielo y textos
----------------------------------------------------------------------

L.startMarker()
L.diamonds({ 12, 30, 52.5, 75, 111, 135, 163, 185 }) -- + dos en el aire (caída y primer salto)
L.crowns({ 46, 121, 186 }) -- ~25 / 60 / 92 % (el informe)
L.checkpoint(150)
L.cameraKeys(21)
-- El CIELO de cada sección (= la niebla = el fondo del nivel).
local function sky(b, pal, blend, extra)
	local key = { b = b, fog = pal.sky, ambient = mix(pal.sky, 0.25, { 160, 130, 130 }), blend = blend, bloom = 0.35, sat = 0.12 }
	for k, v in pairs(extra or {}) do
		key[k] = v
	end
	return key
end
L.skyKeys({
	sky(-0.5, PAL.lavanda, 0.1), -- (antes del 0: la entrada ya se ve lavanda)
	sky(48, PAL.rosa, 5),
	sky(94, PAL.melocoton, 3),
	sky(104, PAL.dorado, 1.2, { bloom = 0.6 }),
	sky(152, PAL.menta, 4),
})
-- (06/11/2026: sin textos de guía; el dueño: "todo es intuitivo visualmente")
lap("recogibles y marcadores")

----------------------------------------------------------------------
-- 6. Comprobar con el juez, los % y escribir
----------------------------------------------------------------------

local length = L.verify({ airDiamonds = { beat(FALLS[1]) + 0.28, L.jumps[1].t0 + 0.36 } })
L.percentLabels(length)
L.write({
	name = "Primera Luz", length = length, audio = AUDIO, theme = "alba", world = "primavera",
	order = 1, difficulty = 1,
	subtitle = "Del lago al amanecer, por las mesetas del valle",
	credits = "Música: \"Early Morning Uplift\" · KPM Main Series (APM Music)",
	cover = { x = 30, z = 14, radius = 62 },
	header = {
		"Primera Luz — el primer nivel del juego (04-05/11/2026).",
		"Cinco paletas, de la lavanda a la menta, con \"Early Morning Uplift\"",
		"(105 BPM). Son DATOS: se juega como cualquier nivel y se puede copiar",
		"al editor. Lo armó tools/levels/PrimeraLuz.luau con el kit de tools/lib.",
	},
})
