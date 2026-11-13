--[[
	BORRADOR del arquitecto — Persecucion
	Generado desde: tools/levels/arquitecto/guiones/Persecucion.json
	NO es un nivel oficial. Al correr escribe: tools/ver/salida/Persecucion.luau
	NO escribe en src/.../Levels/ (protegido a propósito).

	Viaje: Salir del campamento dormido y alcanzar a la caravana antes de que se vaya
	Escala: winter (width=5)

	Uso:
	  lune run tools/levels/arquitecto/borradores/Persecucion.luau
	  lune run tools/ver/tira.luau tools/ver/salida/Persecucion.luau
	  lune run tools/levels/arquitecto/3_linter.luau guiones/Persecucion.json tools/ver/salida/Persecucion.luau
]]

local Kit = require("../../../lib/LevelKit")
local LevelProps = require("../../../lib/LevelProps")
local Vida = require("../Vida")

----------------------------------------------------------------------
-- Ritmo (mapeo del dueño si existe; si no, taps del guion)
----------------------------------------------------------------------

local TAPS = { 4, 6, 8, 10, 12, 13, 14, 16, 18, 20, 21, 22, 24, 26, 28, 30, 32, 34, 36, 37, 38, 40, 42, 44, 45, 46, 48, 50, 52, 53, 54, 56, 58, 60, 62, 64, 65, 66, 68, 70, 72, 74, 76, 78, 80, 82, 84, 86, 88, 90, 92, 93, 94, 96, 98, 100, 101, 102, 104, 106 }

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
		id = "cresta", pal = { sky = { 250, 208, 176 }, cap = { 236, 198, 142 }, body = { 176, 112, 78 } }, b0 = 14, b1 = 28, form = "side",
		route = { style = "none", color = { 248, 234, 208 } },
		mesa = { style = "pillars", cap = { 236, 198, 142 }, body = { 176, 112, 78 }, width = 5 },
		-- se_mira: La fila de la caravana, muy lejos, caminando
		-- momento: Amanece: el cielo pasa a melocotón
		-- vocabulario: duna, fardo
		-- vida: ritmo=ninguno heroe=bob suceso=ninguno | La fila lejana se mece al andar; nada más se mueve
	},
	{ -- 3. hueco — El hueco entre dunas
		id = "hueco", pal = { sky = { 252, 218, 186 }, cap = { 236, 198, 142 }, body = { 176, 112, 78 } }, b0 = 28, b1 = 42, form = "float",
		route = { style = "walkway", color = { 248, 234, 208 } },
		mesa = { style = "island", cap = { 236, 198, 142 }, body = { 176, 112, 78 }, width = 5 },
		-- se_mira: Nada: la senda sola
		-- momento: La caravana ya no se ve
		-- vocabulario: tabla
		-- vida: ritmo=losas_al_golpe heroe=ninguno suceso=ninguno | Solo el camino formándose al pulso; el vacío del guion
	},
	{ -- 4. rastro — El rastro
		id = "rastro", pal = { sky = { 252, 222, 190 }, cap = { 236, 198, 142 }, body = { 176, 112, 78 } }, b0 = 42, b1 = 58, form = "side",
		route = { style = "path", color = { 248, 234, 208 } },
		mesa = { style = "wall", cap = { 236, 198, 142 }, body = { 176, 112, 78 }, width = 8 },
		-- se_mira: Huellas en la arena y un fardo que se les cayó
		-- momento: El fardo caído, solo, junto a la senda
		-- vocabulario: huella, fardo
		-- vida: ritmo=ola_stagger heroe=ninguno suceso=ninguno | Las huellas aparecen una tras otra, por delante, como si alguien acabara de pasar
	},
	{ -- 5. vado — El vado
		id = "vado", pal = { sky = { 252, 226, 194 }, cap = { 236, 198, 142 }, body = { 176, 112, 78 } }, b0 = 58, b1 = 74, form = "none",
		route = { style = "planks", tile = { { 214, 170, 122 }, { 236, 198, 142 } }, mat = "WoodPlanks", thick = 0.8 },
		mesa = { style = "lake" },
		-- se_mira: La caravana, entera, al otro lado del agua
		-- momento: Se ve por primera vez de cuerpo entero, pero el agua está en medio
		-- vocabulario: tabla, fardo
		-- vida: ritmo=ninguno heroe=bob suceso=ninguno | El agua quieta; la caravana se mece al andar al otro lado
	},
	{ -- 6. ladera — La ladera
		id = "ladera", pal = { sky = { 253, 230, 198 }, cap = { 236, 198, 142 }, body = { 176, 112, 78 } }, b0 = 74, b1 = 90, form = "rise",
		-- (Studio, 12/11: con el color claro por defecto las losas se perdían
		-- contra la arena; ahora de arenisca rojiza, con raíz oscura)
		route = { style = "stones", color = { 248, 234, 208 }, tile = { { 214, 146, 102 }, { 198, 130, 90 } }, root = { 150, 96, 70 } },
		mesa = { style = "island", cap = { 236, 198, 142 }, body = { 176, 112, 78 }, width = 6 },
		-- se_mira: La caravana abajo, cada escalón más cerca
		-- momento: La senda baja cuatro escalones hacia ella
		-- vocabulario: escalón, fardo
		-- vida: ritmo=metro_cubos heroe=ninguno suceso=ninguno | Un mojón de piedra a cada golpe, alternando lados, marca la bajada
	},
	{ -- 7. alcance — La alcanzas
		id = "alcance", pal = { sky = { 253, 232, 200 }, cap = { 236, 198, 142 }, body = { 176, 112, 78 } }, b0 = 90, b1 = 112, form = "rise",
		route = { style = "rails", color = { 248, 234, 208 } },
		mesa = { style = "wall", cap = { 236, 198, 142 }, body = { 176, 112, 78 }, width = 8 },
		-- se_mira: La caravana al lado, con sus mantas rojas
		-- momento: Los fardos, apilados en el alto, con una manta roja encima
		-- vocabulario: fardo, manta
		-- vida: ritmo=estandartes heroe=heroe_surge suceso=ninguno | Mantas que se alzan por frase; la pila de fardos surge al llegar
	},
}

local L = Kit.begin({
	id = "Persecucion", bpm = 113.35, offset = 0.518, spb = 15, minSpeed = 28,
	width = 5, depth = 3, drop = 10, seed = 7,
	taps = TAPS, endBeat = 112, sections = SECTIONS,
	-- la ladera: la senda BAJA cuatro escalones (solo se baja: lo decidió el dueño)
	steps = { { b0 = 77, b1 = 83, rise = -1.2, every = 2 } },
})
local V, at, beat, levelAt, part = L.V, L.at, L.beat, L.levelAt, L.part
local Props = LevelProps.bind(L)

-- Cámara por escena (del guion; raw=true como en el banco Winter)
do
	local keys = {}
	table.insert(keys, { b = -4, fov = 48, offset = { -13, 21, -13 }, blend = 1, roll = 6, raw = true })
	table.insert(keys, { b = 14, fov = 54, offset = { -21, 27, -21 }, blend = 1, roll = 2, raw = true })
	table.insert(keys, { b = 28, fov = 50, offset = { -8, 34, -8 }, blend = 1, roll = 0, raw = true })
	table.insert(keys, { b = 42, fov = 46, offset = { -12, 19, -12 }, blend = 1, roll = 4, raw = true })
	table.insert(keys, { b = 58, fov = 56, offset = { -22, 28, -22 }, blend = 1, roll = 0, raw = true })
	table.insert(keys, { b = 74, fov = 52, offset = { -16, 30, -16 }, blend = 1, roll = -5, raw = true })
	table.insert(keys, { b = 90, fov = 50, offset = { -17, 22, -15 }, blend = 1, roll = -3, raw = true })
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
	-- 4. rastro
	-- Las huellas aparecen una tras otra, por delante, como si alguien acabara de pasar
	table.insert(plans, { kind = "ola_stagger", b0 = 42, b1 = 58, beat = 49.2, color = SECTIONS[4].pal.cap, name = "huella" })
	-- 5. vado
	-- El agua quieta; la caravana se mece al andar al otro lado
	table.insert(plans, { kind = "bob", b0 = 58, b1 = 74, beat = 65.2, color = SECTIONS[5].pal.cap, name = "tabla" })
	-- 6. ladera
	-- Un mojón de piedra a cada golpe, alternando lados, marca la bajada
	table.insert(plans, { kind = "metro_cubos", b0 = 74, b1 = 90, beat = 81.2, color = SECTIONS[6].pal.cap, name = "escalón" })
	-- 7. alcance
	-- Mantas que se alzan por frase; la pila de fardos surge al llegar
	table.insert(plans, { kind = "estandartes", b0 = 90, b1 = 112, beat = 99.9, color = SECTIONS[7].pal.cap, name = "fardo" })
	-- (el héroe del final es la pila de fardos compuesta a mano, abajo)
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
local FARDO, FARDO2 = { 150, 112, 86 }, { 120, 88, 70 } -- (más oscuros: en Studio se perdían contra la arena)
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
	part(box(base, dir, n, (a0 + a1) / 2, (s0 + s1) / 2, top - 4, a1 - a0 - 0.6, 3.5, s1 - s0 - 0.6, pal.body))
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

--[[
	EL HUECO LIBRE junto a un tramo, a `lat` studs de lado (franja de ancho
	2·half): el trozo más largo, a lo largo, que no pisa NINGÚN tramo de la
	senda (la senda va en zigzag: una fila paralela a un tramo acaba
	cruzándose con otro más adelante). Todo lo que se pone en fila mide
	primero su hueco. El dueño: "no superponer objetos en otros".
]]
local function hueco(pos, dir, n, lat, half, reach)
	local lo, hi, bestLo, bestHi = nil, nil, 0, 0
	for a10 = -(reach or 40) * 10, (reach or 40) * 10, 5 do
		local a = a10 / 10
		local ok = true
		for _, s in ipairs({ lat - half, lat, lat + half }) do
			local q = pos + dir * a + n * s
			if not L.clearOfRoad(q.X, q.Z, 2.5) then
				ok = false
			end
		end
		if ok then
			lo = lo or a
			hi = a
			if hi - lo > bestHi - bestLo then
				bestLo, bestHi = lo, hi
			end
		else
			lo, hi = nil, nil
		end
	end
	return bestLo, bestHi
end
-- una fila de camellos en su repisa, dentro de su hueco; devuelve cuántos caben
local function fila(nombre, pos, dir, n, lat, y, pal, quiere, anim, manta)
	local lo, hi = hueco(pos, dir, n, lat, 3.5)
	local count = math.clamp(math.floor((hi - lo - 2) / 7.5), 0, quiere)
	if count == 0 then
		print("  (sin hueco para " .. nombre .. ")")
		return 0
	end
	local a0 = (lo + hi) / 2 - (count - 1) * 7.5 / 2
	rellano(pos, dir, n, a0 - 4.5, a0 + (count - 1) * 7.5 + 5.5, lat - 3.5, lat + 3.5, y, pal)
	for i = 0, count - 1 do
		L.model(nombre, anim(i), camello(pos, dir, n, a0 + i * 7.5, lat, y, manta))
	end
	print(string.format("  %s: hueco de %.0f studs, %d camellos", nombre, hi - lo, count))
	return count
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
	-- (Studio, 12/11: a 33 de lado y 9 más abajo salía grande y en primer
	-- plano; ahora a 58 y 26 más abajo)
	y = levelAt(beat(19)) - 26
	fila("CaravanaLejos", pos, dir, n, 58, y, pal, 6, function(i)
		return { Anim = "bob", Amplitude = 0.35, Speed = 2 + (i % 2) * 0.4 }
	end, false)
end

-- 3. EL HUECO: nada. (El vacío del guion: la caravana se ha perdido.)

-- 4. EL RASTRO: nadie; solo sus huellas, que aparecen por delante de la
-- línea como si acabaran de pasar, y un fardo que se les cayó.
do
	local pal = SECTIONS[4].pal
	local dark = { 206, 180, 150 }
	local k = 0
	for _, pc in ipairs(L.pieces) do
		if pc.sec.id == "rastro" then
			local n = side(pc.dir)
			local len = (pc.b - pc.a).Magnitude
			local u = 2
			while u < len - 2 do
				k += 1
				local t = pc.t0 + (pc.t1 - pc.t0) * (u / len)
				local hp = box(pc.a, pc.dir, n, u, (k % 2 == 0) and 0.8 or -0.8, pc.level + 0.02, 1, 0.06, 0.6, dark)
				hp.a = { Anim = "appear", At = L.r3(t - 1.3), Duration = 0.25 }
				part(hp)
				u += 2.4
			end
		end
	end
	-- el fardo caído, de lado, en su repisa: lo único que hay
	local pos, dir = at(beat(51))
	local n = farOf(dir)
	local y = levelAt(beat(51)) - 1.2
	rellano(pos, dir, n, -3, 5, 5.2, 10.5, y, pal)
	part(box(pos, dir, n, 1, 7.6, y + 0.3, 3, 3, 3, FARDO, { r = { 14, 28, 0 } }))
end

-- 5. EL VADO: el agua, y al otro lado la caravana entera, por primera vez
-- de cuerpo entero; aún sin color. El agua está en medio.
do
	local pal = SECTIONS[5].pal
	local pos, dir = at(beat(66))
	local n = farOf(dir)
	local y = levelAt(beat(66))
	-- (Studio, 12/11: las tablas "salían del agua" al acercarse y las de
	-- delante se veían sumergidas; ahora el vado ya está hecho y el agua
	-- queda 2,6 por debajo, más opaca)
	part({ n = "Agua", p = V(pos.X, y - 2.8, pos.Z), s = V(120, 0.4, 120), c = { 112, 168, 170 }, tr = 0.08 })
	fila("CaravanaVado", pos, dir, n, 25.5, y - 0.6, pal, 5, function(i)
		return { Anim = "bob", Amplitude = 0.3, Speed = 2 + (i % 2) * 0.5 }
	end, false)
end

-- 6. LA LADERA: la senda baja cuatro escalones y la caravana queda abajo,
-- cada vez más cerca.
do
	local pal = SECTIONS[6].pal
	local pos, dir = at(beat(85))
	local n = farOf(dir)
	local y = levelAt(beat(89)) - 3
	fila("CaravanaLadera", pos, dir, n, 15, y, pal, 4, function(i)
		return { Anim = "bob", Amplitude = 0.3, Speed = 2.2 + (i % 2) * 0.4 }
	end, false)
end

-- 7. LA ALCANZAS: la misma fila, ahora al lado, con sus mantas ROJAS (el
-- color guardado), andando junto a la senda; y al final, la pila de fardos.
do
	local pal = SECTIONS[7].pal
	local pos, dir = at(beat(95))
	local n = farOf(dir)
	local y = levelAt(beat(95)) - 1.4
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
		L.model("Caravana", { Anim = "move", Move = { dir.X * WALK, 0, dir.Z * WALK }, At = L.r3(beat(92)), Duration = 7, Easing = "linear" },
			camello(pos, dir, n, a0, LAT, y, true))
	end
	-- la pila del alto: 3 + 2 + 1 fardos y la manta encima
	local p2, d2 = at(beat(103))
	local n2 = farOf(d2)
	local y2 = levelAt(beat(103)) - 1.4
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
	table.insert(keys, { b = 28, fog = { 252, 218, 186 }, ambient = { 252, 218, 186 }, blend = 0.8, bloom = 0.25, sat = 0.05 })
	table.insert(keys, { b = 42, fog = { 252, 222, 190 }, ambient = { 252, 222, 190 }, blend = 0.8, bloom = 0.25, sat = 0.05 })
	table.insert(keys, { b = 58, fog = { 252, 226, 194 }, ambient = { 252, 226, 194 }, blend = 0.8, bloom = 0.25, sat = 0.05 })
	table.insert(keys, { b = 74, fog = { 253, 230, 198 }, ambient = { 253, 230, 198 }, blend = 0.8, bloom = 0.25, sat = 0.05 })
	table.insert(keys, { b = 90, fog = { 253, 232, 200 }, ambient = { 253, 232, 200 }, blend = 0.8, bloom = 0.25, sat = 0.05 })
	L.skyKeys(keys)
end

local length = L.verify({ quick = true })
L.percentLabels(length)

L.write({
	name = "Práctica: la persecución de la caravana", subtitle = "Práctica de un minuto (NO es un nivel del juego)", length = length,
	audio = "95869931651984", theme = "default", world = "primavera", order = 90,
	out = "tools/ver/salida/Persecucion.luau",
	header = {
		"Borrador arquitecto: Persecucion (NO oficial; out en tools/ver/salida).",
		"Viaje: Salir del campamento dormido y alcanzar a la caravana antes de que se vaya",
		"Escala: winter. Mirar con tira antes de enseñar.",
	},
})
print("OK borrador → tools/ver/salida/Persecucion.luau")
print("Siguiente: lune run tools/ver/tira.luau tools/ver/salida/Persecucion.luau")
