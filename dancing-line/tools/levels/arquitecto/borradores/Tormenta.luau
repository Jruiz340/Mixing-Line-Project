--[[
	BORRADOR del arquitecto — Tormenta
	Generado desde: tools/levels/arquitecto/guiones/Tormenta.json
	NO es un nivel oficial. Al correr escribe: tools/ver/salida/Tormenta.luau
	NO escribe en src/.../Levels/ (protegido a propósito).

	Viaje: Cruzar una tormenta de arena que crece, aguantar en su ojo y salir al cielo limpio
	Escala: winter (width=5)

	Uso:
	  lune run tools/levels/arquitecto/borradores/Tormenta.luau
	  lune run tools/ver/tira.luau tools/ver/salida/Tormenta.luau
	  lune run tools/levels/arquitecto/3_linter.luau guiones/Tormenta.json tools/ver/salida/Tormenta.luau
]]

local Kit = require("../../../lib/LevelKit")
local LevelProps = require("../../../lib/LevelProps")
local Vida = require("../Vida")

----------------------------------------------------------------------
-- Ritmo (mapeo del dueño si existe; si no, taps del guion)
----------------------------------------------------------------------

local TAPS = { 4, 6, 8, 10, 12, 14, 16, 18, 19, 20, 22, 24, 25, 26, 28, 30, 31, 32, 34, 36, 37, 38, 39, 40, 42, 43, 44, 45, 46, 48, 49, 50, 51, 52, 54, 58, 62, 66, 70, 72, 74, 76, 78, 80, 82 }

local CREAM = { 253, 242, 224 }

local SECTIONS = {
	{ -- 1. calma — La calma
		id = "calma", pal = { sky = { 250, 214, 170 }, cap = { 236, 196, 140 }, body = { 176, 112, 78 } }, b0 = -4, b1 = 16, form = "rise",
		route = { style = "path", color = { 250, 236, 210 } },
		mesa = { style = "plane", cap = { 236, 196, 140 }, body = { 176, 112, 78 }, width = 7 },
		-- se_mira: Piedras que asoman al golpe a los lados
		-- momento: El viento empieza a levantar arena al fondo
		-- vocabulario: bloque
		-- vida: ritmo=metro_cubos heroe=ninguno suceso=ninguno | Piedras pequeñas que asoman a cada golpe
	},
	{ -- 2. viento — El viento
		id = "viento", pal = { sky = { 236, 190, 150 }, cap = { 236, 196, 140 }, body = { 176, 112, 78 } }, b0 = 16, b1 = 36, form = "side",
		route = { style = "none", color = { 250, 236, 210 } },
		mesa = { style = "pillars", cap = { 236, 196, 140 }, body = { 176, 112, 78 }, width = 5 },
		-- se_mira: En cada esquina, un muro sube justo al girar
		-- momento: El primer muro que cierra el paso recto
		-- vocabulario: bloque, muro
		-- vida: ritmo=ninguno heroe=ninguno suceso=pilares_tension | Muros al golpe en las esquinas: el mundo te dice dónde girar
	},
	{ -- 3. tormenta — La tormenta
		id = "tormenta", pal = { sky = { 206, 160, 124 }, cap = { 236, 196, 140 }, body = { 176, 112, 78 } }, b0 = 36, b1 = 56, form = "float",
		route = { style = "stones", color = { 226, 200, 170 } },
		mesa = { style = "island", cap = { 236, 196, 140 }, body = { 176, 112, 78 }, width = 5 },
		-- se_mira: Torres que se levantan en cada esquina entre el polvo
		-- momento: El polvo lo cubre todo; las torres casi rozan
		-- vocabulario: torre, polvo
		-- vida: ritmo=ola_stagger heroe=ninguno suceso=pilares_tension | Torres al golpe + polvo; cámara cerca y temblando
	},
	{ -- 4. ojo — El ojo
		id = "ojo", pal = { sky = { 244, 226, 204 }, cap = { 236, 196, 140 }, body = { 176, 112, 78 } }, b0 = 56, b1 = 70, form = "none",
		route = { style = "walkway", color = { 250, 236, 210 } },
		mesa = { style = "plane", cap = { 236, 196, 140 }, body = { 176, 112, 78 }, width = 6 },
		-- se_mira: Nada más que la senda, que se forma a cada golpe
		-- momento: Silencio: el viento se para
		-- vocabulario: tabla
		-- vida: ritmo=losas_al_golpe heroe=ninguno suceso=ninguno | Solo el camino formándose; nada más
	},
	{ -- 5. despues — Después
		id = "despues", pal = { sky = { 186, 214, 236 }, cap = { 236, 196, 140 }, body = { 176, 112, 78 } }, b0 = 70, b1 = 88, form = "rise",
		route = { style = "path", color = { 250, 236, 210 } },
		mesa = { style = "wall", cap = { 236, 196, 140 }, body = { 176, 112, 78 }, width = 8 },
		-- se_mira: El cielo azul y los bloques caídos
		-- momento: Sale el azul
		-- vocabulario: bloque
		-- vida: ritmo=estandartes heroe=ninguno suceso=ninguno | Bloques derribados por la tormenta; el azul
	},
}

local L = Kit.begin({
	id = "Tormenta", bpm = 113.35, offset = 0.518, spb = 15, minSpeed = 28,
	width = 5, depth = 3, drop = 10, seed = 7,
	taps = TAPS, endBeat = 88, sections = SECTIONS,
})
local V, at, beat, levelAt, part = L.V, L.at, L.beat, L.levelAt, L.part
local Props = LevelProps.bind(L)

-- Cámara por escena (del guion; raw=true como en el banco Winter)
do
	local keys = {}
	table.insert(keys, { b = -4, fov = 52, offset = { -17, 26, -17 }, blend = 1, roll = 2, raw = true })
	table.insert(keys, { b = 16, fov = 50, offset = { -15, 24, -15 }, blend = 1, roll = 4, raw = true })
	table.insert(keys, { b = 36, fov = 48, offset = { -12, 19, -12 }, blend = 1, roll = 9, raw = true, shake = 0.35 })
	-- el tirón: baja y se va de lado justo cuando la ráfaga lo tapa todo
	table.insert(keys, { b = 47, fov = 56, offset = { -4, 11, -19 }, blend = 0.35, roll = -6, raw = true, shake = 0.5 })
	table.insert(keys, { b = 53, fov = 46, offset = { -12, 17, -11 }, blend = 0.35, roll = 11, raw = true, shake = 0.6 })
	table.insert(keys, { b = 56, fov = 50, offset = { -9, 36, -9 }, blend = 2, roll = 0, raw = true, shake = 0 })
	table.insert(keys, { b = 70, fov = 54, offset = { -19, 27, -19 }, blend = 1, roll = -2, raw = true })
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
	-- 1. calma
	-- Piedras pequeñas que asoman a cada golpe
	table.insert(plans, { kind = "metro_cubos", b0 = -4, b1 = 16, beat = 5, color = SECTIONS[1].pal.cap, name = "bloque" })
	-- 2. viento
	-- Muros al golpe en las esquinas: el mundo te dice dónde girar
	-- (los muros de las esquinas, compuestos a mano abajo)
	-- 3. tormenta
	-- Torres al golpe + polvo; cámara cerca y temblando
	-- (las torres de las esquinas y el polvo, compuestos a mano abajo)
	-- 4. ojo
	-- Solo el camino formándose; nada más
	table.insert(plans, { kind = "losas_al_golpe", b0 = 56, b1 = 70, beat = 62.3, color = SECTIONS[4].pal.cap, name = "tabla" })
	-- 5. despues
	-- Bloques derribados por la tormenta; el azul
	-- (los bloques derribados, compuestos a mano abajo)
	Vida.apply(L, plans)
end
L.ambientAnim = nil

----------------------------------------------------------------------
-- Decorado extra (RELLENAR): vocabulario corto, grupos, vacío
-- Regla: si no cuenta la historia, no va. Nada "por turnos".
----------------------------------------------------------------------

--[[
	COMPUESTO A MANO (12/11/2026). La práctica: OBSTÁCULOS QUE APARECEN CON
	EL RITMO (el dueño, de The Winter: "los obstáculos aparecen con el ritmo
	y no es predecible solo visualmente"). Un solo bloque de arenisca que
	ESCALA: piedra pequeña al lado (calma, preset), muro en cada esquina
	(viento), torre en cada esquina entre polvo (tormenta), nada (el ojo) y
	bloques derribados (después).

	EL MURO DE ESQUINA: en cada toque, justo detrás de la esquina (en la
	dirección por la que venías) sube un bloque medio golpe ANTES del giro:
	el mundo cierra el paso recto en el momento de girar. Va fuera del
	suelo (a más de medio ancho de la esquina): el que se pasa ya cae antes
	de tocarlo, así que no cambia el juego, solo lo cuenta.
]]
local SAND, SAND2, TOP = { 196, 132, 92 }, { 176, 112, 78 }, { 240, 206, 156 }
local P = L.P
local function tapsIn(b0, b1)
	local out = {}
	for _, b in ipairs(TAPS) do
		if b >= b0 and b < b1 then
			table.insert(out, b)
		end
	end
	return out
end
-- un bloque de esquina: sale de abajo medio golpe antes del toque (o `early`)
local LIGHT, LIGHT2 = { 232, 188, 132 }, { 216, 168, 116 }
local function cornerBlock(b, h, w, early, k)
	local t = beat(b)
	local corner, dir = at(t - 0.005)
	local floorHalf = L.WIDTH / 2
	local d = floorHalf + 0.7 + w / 2
	local c = corner + dir * d
	if not L.clearOfRoad(c.X, c.Z, w / 2 + 0.3) then
		return false
	end
	-- (un bloque de esquina cae siempre más allá de la esquina, en la dirección
	-- por la que se venía: lejos de la cámara. L.viewClear los quitaba todos,
	-- porque mira la vista de la cabeza al pasar por esa esquina; lo que se
	-- hace es limitar la altura: en la 1ª tira, las torres de 16 tapaban)
	if (c - corner):Dot(L.diag) < 0 then
		return false
	end
	local base = levelAt(t)
	local from = { 0, -(h + 6), 0 }
	local a = { Solid = true, Anim = "slide", From = from, At = L.r3(t - P * early), Duration = 0.22, Easing = "back" }
	part({ n = "Esquina", p = V(c.X, base - 4 + (h + 4) / 2, c.Z), s = V(w, h + 4, w), c = (k % 2 == 0) and LIGHT or LIGHT2, a = a })
	part({ n = "EsquinaTapa", p = V(c.X, base + h + 0.2, c.Z), s = V(w + 0.6, 0.4, w + 0.6), c = { 252, 236, 206 },
		a = { Anim = "slide", From = table.clone(from), At = L.r3(t - P * early), Duration = 0.22, Easing = "back" } })
	return true
end
-- 2. EL VIENTO: muros de 3 en cada esquina
do
	local n = 0
	for k, b in ipairs(tapsIn(16, 36)) do
		if cornerBlock(b, 2.6 + (k % 3) * 0.4, 2.6, 0.5, k) then
			n += 1
		end
	end
	print("  muros de esquina (viento): " .. n)
end
-- 3. LA TORMENTA: torres que crecen frase a frase, más pegadas al golpe, y polvo
do
	local n = 0
	local list = tapsIn(36, 56)
	for k, b in ipairs(list) do
		local grow = (k - 1) / math.max(#list - 1, 1)
		if cornerBlock(b, 5 + grow * 6, 3, 0.5 - grow * 0.25, k) then
			n += 1
		end
	end
	print("  torres de esquina (tormenta): " .. n)
	-- el polvo: tres nubes a lo largo de la escena
	for _, b in ipairs({ 38, 45, 52 }) do
		local p = at(beat(b))
		part({ n = "Polvo", p = V(p.X, levelAt(beat(b)) + 4, p.Z), s = V(70, 10, 70), c = { 220, 200, 170 }, tr = 1,
			a = { Emit = "dust", At = L.r3(beat(36)), Duration = L.r3(beat(56) - beat(36)), Rate = 45 } })
	end
end
-- 5. DESPUÉS: bloques derribados, tumbados junto a la senda (lo que dejó la tormenta)
do
	local n = 0
	for _, b in ipairs({ 73, 77, 81, 85 }) do
		local t = beat(b)
		local pos, dir = at(t)
		local side = V(-dir.Z, 0, dir.X)
		if side:Dot(L.diag) < 0 then
			side = -side -- (al lado lejano: no tapa)
		end
		for dist = 7, 14, 1 do
			local c = pos + side * dist
			if L.clearOfRoad(c.X, c.Z, 3.6) and L.farEnough(c, 3) then
				local y = levelAt(t) - 0.3
				part({ n = "Derribado", p = V(c.X, y + 1.3, c.Z), s = V(2.6, 2.6, 6.5), r = { 0, 25 + b * 7 % 40, 74 }, c = SAND2,
					a = { Anim = "rise", Area = 70, Spread = 30, Easing = "out" } })
				L.take(c, 3)
				n += 1
				break
			end
		end
	end
	print("  bloques derribados: " .. n)
end

-- 2. viento — mirar: En cada esquina, un muro sube justo al girar | momento: El primer muro que cierra el paso recto
-- (La vida ya se aplicó arriba; aquí solo props que CUENTEN)

-- 3. tormenta — mirar: Torres que se levantan en cada esquina entre el polvo | momento: El polvo lo cubre todo; las torres casi rozan
-- (La vida ya se aplicó arriba; aquí solo props que CUENTEN)

-- 4. ojo — mirar: Nada más que la senda, que se forma a cada golpe | momento: Silencio: el viento se para
-- (La vida ya se aplicó arriba; aquí solo props que CUENTEN)

-- 5. despues — mirar: El cielo azul y los bloques caídos | momento: Sale el azul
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
	table.insert(keys, { b = -4, fog = { 250, 214, 170 }, ambient = { 250, 214, 170 }, blend = 0.8, bloom = 0.25, sat = 0.05 })
	table.insert(keys, { b = 16, fog = { 236, 190, 150 }, ambient = { 236, 190, 150 }, blend = 0.8, bloom = 0.25, sat = 0.05 })
	table.insert(keys, { b = 36, fog = { 206, 160, 124 }, ambient = { 206, 160, 124 }, blend = 0.8, bloom = 0.25, sat = 0.05 })
	table.insert(keys, { b = 56, fog = { 244, 226, 204 }, ambient = { 244, 226, 204 }, blend = 0.8, bloom = 0.25, sat = 0.05 })
	table.insert(keys, { b = 70, fog = { 186, 214, 236 }, ambient = { 186, 214, 236 }, blend = 0.8, bloom = 0.25, sat = 0.05 })
	--[[ LAS RÁFAGAS (12/11/2026, idea del dueño: en el original algo tapa un
		momento la pantalla o la línea, y eso da dificultad sin toques
		apretados). Tres golpes de polvo en los huecos de la tormenta (41, 47,
		53: golpes sin toque); cada uno tapa el toque que viene detrás (42, 48,
		54): ese se hace de oído. Cada vez más fuerte; nunca más de golpe y
		medio. La segunda esconde el tirón de la cámara: al aclarar, se mira
		desde otro sitio. ]]
	for i, g in ipairs({ { b = 40.6, blur = 10 }, { b = 46.6, blur = 16 }, { b = 52.6, blur = 22 } }) do
		table.insert(keys, { b = g.b, blend = 0.12, blur = g.blur, tint = { 255, 222, 178 }, bright = 0.06 + i * 0.03, contrast = -0.15 })
		table.insert(keys, { b = g.b + 1.6, blend = 0.45, blur = 0, tint = { 255, 255, 255 }, bright = 0, contrast = 0.1 })
	end
	table.sort(keys, function(x, y)
		return x.b < y.b
	end)
	L.skyKeys(keys)
end

local length = L.verify({ quick = true })
L.percentLabels(length)

L.write({
	name = "Práctica: la tormenta", subtitle = "Práctica de obstáculos al ritmo (NO es un nivel del juego)", length = length,
	audio = "95869931651984", theme = "default", world = "primavera", order = 90,
	out = "tools/ver/salida/Tormenta.luau",
	header = {
		"Borrador arquitecto: Tormenta (NO oficial; out en tools/ver/salida).",
		"Viaje: Cruzar una tormenta de arena que crece, aguantar en su ojo y salir al cielo limpio",
		"Escala: winter. Mirar con tira antes de enseñar.",
	},
})
print("OK borrador → tools/ver/salida/Tormenta.luau")
print("Siguiente: lune run tools/ver/tira.luau tools/ver/salida/Tormenta.luau")
