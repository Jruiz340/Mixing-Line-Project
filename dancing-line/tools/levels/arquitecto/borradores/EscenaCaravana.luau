--[[
	BORRADOR del arquitecto — EscenaCaravana
	Generado desde: tools/levels/arquitecto/guiones/EscenaCaravana.json
	NO es un nivel oficial. Al correr escribe: tools/ver/salida/EscenaCaravana.luau
	NO escribe en src/.../Levels/ (protegido a propósito).

	Viaje: Salir del campamento dormido y alcanzar a la caravana antes de que se vaya
	Escala: winter (width=5)

	Uso:
	  lune run tools/levels/arquitecto/borradores/EscenaCaravana.luau
	  lune run tools/ver/tira.luau tools/ver/salida/EscenaCaravana.luau
	  lune run tools/levels/arquitecto/3_linter.luau guiones/EscenaCaravana.json tools/ver/salida/EscenaCaravana.luau
]]

local Kit = require("../../../lib/LevelKit")
local LevelProps = require("../../../lib/LevelProps")
local Vida = require("../Vida")

----------------------------------------------------------------------
-- Ritmo (mapeo del dueño si existe; si no, taps del guion)
----------------------------------------------------------------------

local TAPS = { 4, 6, 8, 10, 12, 13, 14, 16, 18, 20, 21, 22, 24, 26, 28, 30, 32, 34, 36, 37, 38, 40, 42, 44, 45, 46, 48, 50, 52, 54 }

local CREAM = { 253, 242, 224 }

local SECTIONS = {
	{ -- 1. campamento — El campamento dormido
		id = "campamento", pal = { sky = { 150, 150, 190 }, cap = { 168, 150, 150 }, body = { 120, 108, 124 } }, b0 = -4, b1 = 14, form = "rise",
		route = { style = "stones", color = { 226, 214, 206 } },
		mesa = { style = "plane", cap = { 168, 150, 150 }, body = { 120, 108, 124 }, width = 6 },
		-- se_mira: Una hilera de fardos junto a la senda y una brasa que aún late
		-- momento: La brasa se apaga al pasar
		-- vocabulario: fardo, brasa
		-- vida: ritmo=latido heroe=ninguno suceso=ninguno | La brasa late con el golpe; los fardos están quietos (duermen)
	},
	{ -- 2. cresta — La cresta
		id = "cresta", pal = { sky = { 250, 208, 176 }, cap = { 236, 196, 140 }, body = { 198, 146, 104 } }, b0 = 14, b1 = 28, form = "side",
		route = { style = "none", color = { 246, 232, 206 } },
		mesa = { style = "pillars", cap = { 236, 196, 140 }, body = { 198, 146, 104 }, width = 5 },
		-- se_mira: La fila de la caravana, muy lejos, caminando
		-- momento: Amanece: el cielo pasa a melocotón
		-- vocabulario: duna, fardo
		-- vida: ritmo=ninguno heroe=bob suceso=ninguno | La fila lejana se mece al andar; nada más se mueve
	},
	{ -- 3. hueco — El hueco entre dunas
		id = "hueco", pal = { sky = { 252, 222, 190 }, cap = { 240, 208, 156 }, body = { 206, 160, 116 } }, b0 = 28, b1 = 42, form = "float",
		route = { style = "walkway", color = { 222, 176, 124 } },
		mesa = { style = "island", cap = { 240, 208, 156 }, body = { 206, 160, 116 }, width = 5 },
		-- se_mira: Nada: la senda sola
		-- momento: La caravana ya no se ve
		-- vocabulario: tabla
		-- vida: ritmo=losas_al_golpe heroe=ninguno suceso=ninguno | Solo el camino formándose al pulso; el vacío del guion
	},
	{ -- 4. alcance — La alcanzas
		id = "alcance", pal = { sky = { 253, 230, 196 }, cap = { 240, 206, 150 }, body = { 204, 150, 104 } }, b0 = 42, b1 = 60, form = "rise",
		route = { style = "rails", color = { 248, 236, 212 } },
		mesa = { style = "wall", cap = { 240, 206, 150 }, body = { 204, 150, 104 }, width = 8 },
		-- se_mira: La caravana al lado, con sus mantas rojas
		-- momento: Los fardos, apilados en el alto, con una manta roja encima
		-- vocabulario: fardo, manta
		-- vida: ritmo=estandartes heroe=heroe_surge suceso=ninguno | Mantas que se alzan por frase; la pila de fardos surge al llegar
	},
}

local L = Kit.begin({
	id = "EscenaCaravana", bpm = 113.35, offset = 0.518, spb = 15, minSpeed = 28,
	width = 5, depth = 3, drop = 10, seed = 7,
	taps = TAPS, endBeat = 60, sections = SECTIONS,
})
local V, at, beat, levelAt, part = L.V, L.at, L.beat, L.levelAt, L.part
local Props = LevelProps.bind(L)

-- Cámara por escena (del guion; raw=true como en el banco Winter)
do
	local keys = {}
	table.insert(keys, { b = -4, fov = 48, offset = { -13, 21, -13 }, blend = 1, roll = 6, raw = true })
	table.insert(keys, { b = 14, fov = 54, offset = { -21, 27, -21 }, blend = 1, roll = 2, raw = true })
	table.insert(keys, { b = 28, fov = 50, offset = { -8, 34, -8 }, blend = 1, roll = 0, raw = true })
	table.insert(keys, { b = 42, fov = 50, offset = { -17, 22, -15 }, blend = 1, roll = -3, raw = true })
	L.camera(keys)
end

L.route()
L.mesas({ sink = 18 })
L.backdrop()
L.ambientAnim = L.RISE_NEAR

----------------------------------------------------------------------
-- VIDA (animación fluida del guion). Ver arquitecto/ANIMACIONES.md
----------------------------------------------------------------------
do
	local plans = {}
	-- 1. campamento
	-- La brasa late con el golpe; los fardos están quietos (duermen)
	table.insert(plans, { kind = "latido", b0 = -4, b1 = 14, beat = 4.1, color = SECTIONS[1].pal.cap, name = "fardo" })
	-- 2. cresta
	-- La fila lejana se mece al andar; nada más se mueve
	table.insert(plans, { kind = "bob", b0 = 14, b1 = 28, beat = 20.3, color = SECTIONS[2].pal.cap, name = "duna" })
	-- 3. hueco
	-- Solo el camino formándose al pulso; el vacío del guion
	table.insert(plans, { kind = "losas_al_golpe", b0 = 28, b1 = 42, beat = 34.3, color = SECTIONS[3].pal.cap, name = "tabla" })
	-- 4. alcance
	-- Mantas que se alzan por frase; la pila de fardos surge al llegar
	table.insert(plans, { kind = "estandartes", b0 = 42, b1 = 60, beat = 50.1, color = SECTIONS[4].pal.cap, name = "fardo" })
	-- (el héroe de esta escena es la pila de fardos compuesta a mano, abajo: la
	-- del preset era un bloque grande que cruzaba la vista)
	Vida.apply(L, plans)
end
L.ambientAnim = nil

----------------------------------------------------------------------
-- Decorado extra (RELLENAR): vocabulario corto, grupos, vacío
-- Regla: si no cuenta la historia, no va. Nada "por turnos".
----------------------------------------------------------------------

--[[
	COMPUESTO A MANO (11/11/2026): cada cosa está donde está por algo, no
	"cada N studs". Una sola forma, el FARDO (un cubo de carga de 3): en
	hilera quieta (el campamento), en fila que anda (la caravana, lejos y
	luego al lado) y apilado (el alto). El rojo de las mantas se guarda para
	el final.
]]
local FARDO, FARDO2 = { 176, 150, 128 }, { 152, 128, 112 }
local ROJO = { 206, 70, 62 }
local function side(dir)
	return V(-dir.Z, 0, dir.X)
end
-- el lado LEJANO de un tramo (el contrario a la cámara)
local function farOf(dir)
	local n = side(dir)
	return n:Dot(L.diag) >= 0 and n or -n
end
-- una caja orientada con el tramo: `a` studs a lo largo, `s` de lado, `y` de alto (su base)
local function box(base, dir, n, a, s, y, la, h, ls, c, extra)
	local p = base + dir * a + n * s + V(0, y + h / 2, 0)
	local t = { n = "Pieza", p = p, s = dir.X ~= 0 and V(la, h, ls) or V(ls, h, la), c = c }
	for k, v in pairs(extra or {}) do
		t[k] = v
	end
	return t
end
-- un rellano junto a la senda, para apoyar lo que cuenta (no se pisa: es decorado)
local function rellano(base, dir, n, a0, a1, s0, s1, top, pal)
	part(box(base, dir, n, (a0 + a1) / 2, (s0 + s1) / 2, top - 0.5, a1 - a0, 0.5, s1 - s0, pal.cap))
	part(box(base, dir, n, (a0 + a1) / 2, (s0 + s1) / 2, top - 14, a1 - a0 - 0.6, 13.5, s1 - s0 - 0.6, pal.body))
end
-- un camello de cubos: cuerpo-fardo, cuatro patas, cuello y cabeza; con manta si se pide
local function camello(base, dir, n, a, s, y, manta)
	local parts = {
		box(base, dir, n, a, s, y + 1.6, 4.2, 2.2, 2.2, FARDO),
		box(base, dir, n, a + 2.4, s, y + 2.6, 0.9, 2.4, 1, FARDO2),
		box(base, dir, n, a + 3.1, s, y + 4.4, 1.6, 1, 1.1, FARDO),
		box(base, dir, n, a - 0.4, s, y + 3.8, 1.6, 0.9, 1.6, FARDO2), -- la joroba
	}
	for _, la in ipairs({ -1.5, 1.5 }) do
		for _, ls in ipairs({ -0.7, 0.7 }) do
			table.insert(parts, box(base, dir, n, a + la, s + ls, y, 0.6, 1.6, 0.6, FARDO2))
		end
	end
	if manta then
		table.insert(parts, box(base, dir, n, a - 0.2, s, y + 3.1, 2.6, 0.8, 2.5, ROJO))
	end
	return parts
end

-- 1. EL CAMPAMENTO DORMIDO: junto al primer tramo, una hilera de fardos y
-- la brasa; en el segundo, dos fardos sueltos más: lo último que se ve.
do
	local pal = SECTIONS[1].pal
	local pos, dir = at(beat(0.5))
	local n = farOf(dir)
	local y = levelAt(beat(1)) - 1
	rellano(pos, dir, n, -2, 34, 3.4, 13, y, pal)
	-- la hilera: siete fardos, dos de ellos con otro encima
	for i = 0, 6 do
		local a = 1 + i * 3.6
		part(box(pos, dir, n, a, 5.2, y, 3, 3, 3, (i % 2 == 0) and FARDO or FARDO2))
		if i == 1 or i == 4 then
			part(box(pos, dir, n, a + 0.3, 5.4, y + 3, 2.4, 2.4, 2.4, FARDO))
		end
	end
	-- la brasa: un corro de piedras y un rescoldo que late con el golpe y se
	-- apaga al pasar la línea (se hunde en su segundo)
	local ba = 30
	for k = 0, 3 do
		local ang = k * math.pi / 2
		part(box(pos, dir, n, ba + math.cos(ang) * 1.5, 9 + math.sin(ang) * 1.5, y, 1, 0.7, 1, { 110, 100, 116 }))
	end
	local ember = box(pos, dir, n, ba, 9, y, 1.3, 1.1, 1.3, { 255, 150, 70 }, { m = "Neon" })
	ember.a = { Anim = "pulse", At = L.r3(beat(0)) }
	part(ember)
	local smoke = box(pos, dir, n, ba, 9, y + 1.2, 0.8, 0.8, 0.8, { 214, 206, 220 })
	smoke.a = { Anim = "bob", Amplitude = 1.6, Speed = 1.2 }
	part(smoke)
end

do
	local pal = SECTIONS[1].pal
	local pos, dir = at(beat(6.3))
	local n = farOf(dir)
	local y = levelAt(beat(7)) - 1
	rellano(pos, dir, n, 0, 20, 3.4, 11, y, pal)
	for i = 0, 2 do
		part(box(pos, dir, n, 2 + i * 3.5, 5.2, y, 3, 3, 3, (i % 2 == 0) and FARDO2 or FARDO))
	end
	-- el que aún duerme: el cuerpo en el suelo, sin patas
	part(box(pos, dir, n, 15, 6.4, y, 4.2, 2.2, 2.2, FARDO))
	part(box(pos, dir, n, 17.6, 6.4, y, 1.6, 1.2, 1.1, FARDO2))
	part(box(pos, dir, n, 14.6, 6.4, y + 2.2, 1.6, 0.9, 1.6, FARDO2))
end

-- 2. LA CRESTA: muy lejos y más abajo, la fila de la caravana, andando.
-- Pequeña y sin color: aún no se la alcanza.
do
	local pal = SECTIONS[2].pal
	local pos, dir = at(beat(19))
	local n = farOf(dir)
	local y = levelAt(beat(19)) - 9
	rellano(pos, dir, n, -34, 44, 30, 37, y, pal)
	for i = 0, 5 do
		L.model("CaravanaLejos", { Anim = "bob", Amplitude = 0.35, Speed = 2 + (i % 2) * 0.4 }, camello(pos, dir, n, -22 + i * 9, 33.5, y, false))
	end
end

-- 3. EL HUECO: nada. (El vacío del guion: la caravana se ha perdido.)

-- 4. LA ALCANZAS: la misma fila, ahora al lado, con sus mantas ROJAS (el
-- color guardado), andando junto a la senda; y al final, la pila de fardos.
do
	local pal = SECTIONS[4].pal
	local pos, dir = at(beat(47))
	local n = farOf(dir)
	local y = levelAt(beat(47)) - 1.4
	-- La fila mide primero el hueco libre que tiene junto a su tramo (a 9,2 de
	-- lado), y se coloca DENTRO: ni al empezar ni al acabar de andar puede
	-- pisar la senda de otro tramo (el dueño: "no superponer objetos").
	local LAT = 9.2
	local lo, hi, bestLo, bestHi = nil, nil, 0, 0
	for a10 = -200, 200, 5 do
		local a = a10 / 10
		local q = pos + dir * a + n * LAT
		if L.clearOfRoad(q.X, q.Z, 3) then
			lo = lo or a
			hi = a
			if hi - lo > bestHi - bestLo then
				bestLo, bestHi = lo, hi
			end
		else
			lo, hi = nil, nil
		end
	end
	local room = bestHi - bestLo
	local count = math.clamp(math.floor((room - 3) / 7), 1, 4)
	local WALK = math.clamp(room - count * 7, 0, 5)
	print(string.format("  caravana: hueco libre de %.0f studs, %d camellos, andan %.1f", room, count, WALK))
	rellano(pos, dir, n, bestLo - 1, bestHi + 1, 6.6, 12, y, pal)
	for i = 0, count - 1 do
		local a0 = bestLo + 3 + i * 7
		for _, a in ipairs({ a0 - 3, a0 + 4 + WALK }) do
			local q = pos + dir * a + n * LAT
			assert(L.clearOfRoad(q.X, q.Z, 2.2), "un camello pisaría la senda (el dueño: no superponer)")
		end
		L.model("Caravana", { Anim = "move", Move = { dir.X * WALK, 0, dir.Z * WALK }, At = L.r3(beat(44)), Duration = 7, Easing = "linear" },
			camello(pos, dir, n, a0, LAT, y, true))
	end
	-- la pila del alto: 3 + 2 + 1 fardos y la manta encima
	local p2, d2 = at(beat(55))
	local n2 = farOf(d2)
	local y2 = levelAt(beat(55)) - 1.4
	rellano(p2, d2, n2, -3, 11, 6.6, 13, y2, pal)
	local pile = {}
	for i = 0, 2 do
		table.insert(pile, box(p2, d2, n2, 0.5 + i * 3.2, 9.6, y2, 3, 3, 3, (i % 2 == 0) and FARDO or FARDO2))
	end
	for i = 0, 1 do
		table.insert(pile, box(p2, d2, n2, 2.1 + i * 3.2, 9.6, y2 + 3, 3, 3, 3, FARDO2))
	end
	table.insert(pile, box(p2, d2, n2, 3.7, 9.6, y2 + 6, 3, 3, 3, FARDO))
	table.insert(pile, box(p2, d2, n2, 3.7, 9.6, y2 + 9, 3.6, 0.5, 3.6, ROJO))
	L.model("Pila", { Anim = "rise", Area = 90, Spread = 40, Easing = "back" }, pile)
end

-- 2. cresta — mirar: La fila de la caravana, muy lejos, caminando | momento: Amanece: el cielo pasa a melocotón
-- (La vida ya se aplicó arriba; aquí solo props que CUENTEN)

-- 3. hueco — mirar: Nada: la senda sola | momento: La caravana ya no se ve
-- (La vida ya se aplicó arriba; aquí solo props que CUENTEN)

-- 4. alcance — mirar: La caravana al lado, con sus mantas rojas | momento: Los fardos, apilados en el alto, con una manta roja encima
-- (La vida ya se aplicó arriba; aquí solo props que CUENTEN)

L.startMarker()
-- Diamantes / coronas: colocar cuando el ritmo y el guion estén firmes
do
	local f = L.finishPos
	part({ n = "Meta", p = V(f.X, levelAt(L.trace.t) + 1, f.Z), s = V(L.WIDTH, 2, L.WIDTH), c = { 255, 210, 120 }, tr = 1, a = { Finish = true } })
end
L.cameraKeys()
do
	local keys = {}
	table.insert(keys, { b = -4, fog = { 150, 150, 190 }, ambient = { 150, 150, 190 }, blend = 0.8, bloom = 0.25, sat = 0.05 })
	table.insert(keys, { b = 14, fog = { 250, 208, 176 }, ambient = { 250, 208, 176 }, blend = 0.8, bloom = 0.25, sat = 0.05 })
	table.insert(keys, { b = 28, fog = { 252, 222, 190 }, ambient = { 252, 222, 190 }, blend = 0.8, bloom = 0.25, sat = 0.05 })
	table.insert(keys, { b = 42, fog = { 253, 230, 196 }, ambient = { 253, 230, 196 }, blend = 0.8, bloom = 0.25, sat = 0.05 })
	L.skyKeys(keys)
end

local length = L.verify({ quick = true })
L.percentLabels(length)

L.write({
	name = "Escena: la caravana despierta", subtitle = "Escena corta de práctica (NO es un nivel del juego)", length = length,
	audio = "95869931651984", theme = "default", world = "primavera", order = 90,
	out = "tools/ver/salida/EscenaCaravana.luau",
	header = {
		"Borrador arquitecto: EscenaCaravana (NO oficial; out en tools/ver/salida).",
		"Viaje: Salir del campamento dormido y alcanzar a la caravana antes de que se vaya",
		"Escala: winter. Mirar con tira antes de enseñar.",
	},
})
print("OK borrador → tools/ver/salida/EscenaCaravana.luau")
print("Siguiente: lune run tools/ver/tira.luau tools/ver/salida/EscenaCaravana.luau")
