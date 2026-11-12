--[[
	BORRADOR del arquitecto — EjemploCaravana
	Generado desde: tools/levels/arquitecto/guiones/_ejemplo_caravana.json
	NO es un nivel oficial. Al correr escribe: tools/ver/salida/EjemploCaravana.luau
	NO escribe en src/.../Levels/ (protegido a propósito).

	Viaje: Cruzar el desierto al atardecer hasta el primer verde del oasis
	Escala: winter (width=5)

	Uso:
	  lune run tools/levels/arquitecto/borradores/EjemploCaravana.luau
	  lune run tools/ver/tira.luau tools/ver/salida/EjemploCaravana.luau
	  lune run tools/levels/arquitecto/3_linter.luau guiones/_ejemplo_caravana.json tools/ver/salida/EjemploCaravana.luau
]]

local Kit = require("../../../lib/LevelKit")
local LevelProps = require("../../../lib/LevelProps")

----------------------------------------------------------------------
-- Ritmo (mapeo del dueño si existe; si no, taps del guion)
----------------------------------------------------------------------

local TAPS = { 8, 12, 16, 20, 24, 28, 32, 36, 40, 44, 48, 52, 56, 60, 64, 68, 72, 76, 80, 84, 88, 92, 96, 100, 104, 108, 112, 116, 120, 124, 128, 132, 136, 140, 144, 148, 152, 156, 160, 164, 168, 172, 176, 180, 184, 188, 192 }

local CREAM = { 253, 242, 224 }

local SECTIONS = {
	{ -- 1. alba — Alba en la duna
		id = "alba", pal = { sky = { 252, 214, 176 }, cap = { 214, 178, 120 }, body = { 186, 140, 92 } }, b0 = -4, b1 = 32, form = "rise",
		route = { style = "stones", color = { 244, 228, 196 } },
		mesa = { style = "plane", cap = { 214, 178, 120 }, body = { 186, 140, 92 }, width = 6 },
		-- se_mira: La caravana muy lejos, una silueta
		-- momento: El sol asoma detrás de una duna baja
		-- vocabulario: duna, losa
	},
	{ -- 2. franjas — Franjas de arena
		id = "franjas", pal = { sky = { 248, 200, 150 }, cap = { 222, 168, 108 }, body = { 168, 120, 78 } }, b0 = 32, b1 = 64, form = "rise",
		route = { style = "path", color = { 250, 236, 210 } },
		mesa = { style = "wall", cap = { 222, 168, 108 }, body = { 168, 120, 78 }, width = 8 },
		-- se_mira: Bandas de color que marcan el ritmo
		-- momento: La caravana pasa por el lado derecho
		-- vocabulario: franja, poste
	},
	{ -- 3. corredor — Corredor de peñas
		id = "corredor", pal = { sky = { 230, 186, 150 }, cap = { 196, 150, 104 }, body = { 140, 100, 70 } }, b0 = 64, b1 = 96, form = "side",
		route = { style = "rails", color = { 236, 214, 180 } },
		mesa = { style = "pillars", cap = { 196, 150, 104 }, body = { 140, 100, 70 }, width = 7 },
		-- se_mira: Paredes cercanas, poco cielo
		-- momento: Un arco natural al final del corredor
		-- vocabulario: peña, arco
	},
	{ -- 4. tormenta — Tormenta de arena
		id = "tormenta", pal = { sky = { 210, 180, 150 }, cap = { 190, 160, 120 }, body = { 160, 130, 100 } }, b0 = 96, b1 = 128, form = "none",
		route = { style = "walkway", color = { 220, 200, 170 } },
		mesa = { style = "island", cap = { 190, 160, 120 }, body = { 160, 130, 100 }, width = 5 },
		-- se_mira: Casi nada: bruma y el borde del camino
		-- momento: La arena borra el horizonte unos segundos
		-- vocabulario: bruma
	},
	{ -- 5. mediodia — Mediodía sin sombra
		id = "mediodia", pal = { sky = { 255, 236, 200 }, cap = { 230, 200, 150 }, body = { 200, 170, 120 } }, b0 = 128, b1 = 160, form = "float",
		route = { style = "planks", tile = { { 210, 170, 120 }, { 230, 200, 150 } }, mat = "WoodPlanks", thick = 0.8 },
		mesa = { style = "lake" },
		-- se_mira: Plano vacío, calor
		-- momento: La caravana te adelanta y se va
		-- vocabulario: plano, sombra
	},
	{ -- 6. oasis — Oasis
		id = "oasis", pal = { sky = { 200, 230, 210 }, cap = { 120, 170, 110 }, body = { 90, 130, 90 } }, b0 = 160, b1 = 200, form = "rise",
		route = { style = "stones", color = { 240, 230, 200 } },
		mesa = { style = "plane", cap = { 120, 170, 110 }, body = { 90, 130, 90 }, width = 7 },
		-- se_mira: El primer verde
		-- momento: Llegada al campamento con luces cálidas
		-- vocabulario: palmera, luz
	},
}

local L = Kit.begin({
	id = "EjemploCaravana", bpm = 130, offset = 0.2, spb = 14.5, minSpeed = 28,
	width = 5, depth = 3, drop = 10, seed = 7,
	taps = TAPS, endBeat = 200, sections = SECTIONS,
})
local V, at, beat, levelAt, part = L.V, L.at, L.beat, L.levelAt, L.part
local Props = LevelProps.bind(L)

-- Cámara por escena (del guion; raw=true como en el banco Winter)
do
	local keys = {}
	table.insert(keys, { b = -4, fov = 52, offset = { -18, 26, -18 }, blend = 1, roll = 6, raw = true })
	table.insert(keys, { b = 32, fov = 50, offset = { -16, 24, -16 }, blend = 1, roll = 4, raw = true })
	table.insert(keys, { b = 64, fov = 48, offset = { -14, 22, -14 }, blend = 1, roll = 2, raw = true })
	table.insert(keys, { b = 96, fov = 46, offset = { -12, 20, -12 }, blend = 1, roll = 10, raw = true })
	table.insert(keys, { b = 128, fov = 54, offset = { -20, 28, -20 }, blend = 1, roll = 0, raw = true })
	table.insert(keys, { b = 160, fov = 56, offset = { -18, 25, -18 }, blend = 1, roll = 3, raw = true })
	L.camera(keys)
end

L.route()
L.mesas({ sink = 18 })
L.backdrop()

----------------------------------------------------------------------
-- Decorado por sección (RELLENAR: vocabulario corto, grupos, vacío)
-- Regla: si no cuenta la historia, no va. Nada "por turnos".
----------------------------------------------------------------------

-- 1. alba — mirar: La caravana muy lejos, una silueta
-- momento: El sol asoma detrás de una duna baja | vocab: duna, losa | vacio=true
do
	local sec = SECTIONS[1]
	local t0, t1 = beat(sec.b0), beat(math.max(sec.b0 + 1, sec.b1 - 1))
	-- TODO: 1 momento + pocos props del vocabulario, con L.take / viewClear
	-- Ejemplo mínimo (quita o cambia): un hito al lado del camino a mitad de sección
	do
		local t = (t0 + t1) / 2
		local p = L.besideRoad(at(t), 1, 6, 2)
		if p and L.viewClear(p, 3) and L.farEnough(p, 3) then
			part({ n = "duna", p = V(p.X, levelAt(t) + 1.2, p.Z), s = V(2.4, 2.4, 2.4), c = sec.pal.cap })
			L.take(p, 3)
		end
	end
end

-- 2. franjas — mirar: Bandas de color que marcan el ritmo
-- momento: La caravana pasa por el lado derecho | vocab: franja, poste | vacio=false
do
	local sec = SECTIONS[2]
	local t0, t1 = beat(sec.b0), beat(math.max(sec.b0 + 1, sec.b1 - 1))
	-- TODO: 1 momento + pocos props del vocabulario, con L.take / viewClear
	-- Ejemplo mínimo (quita o cambia): un hito al lado del camino a mitad de sección
	do
		local t = (t0 + t1) / 2
		local p = L.besideRoad(at(t), 1, 6, 2)
		if p and L.viewClear(p, 3) and L.farEnough(p, 3) then
			part({ n = "franja", p = V(p.X, levelAt(t) + 1.2, p.Z), s = V(2.4, 2.4, 2.4), c = sec.pal.cap })
			L.take(p, 3)
		end
	end
end

-- 3. corredor — mirar: Paredes cercanas, poco cielo
-- momento: Un arco natural al final del corredor | vocab: peña, arco | vacio=false
do
	local sec = SECTIONS[3]
	local t0, t1 = beat(sec.b0), beat(math.max(sec.b0 + 1, sec.b1 - 1))
	-- TODO: 1 momento + pocos props del vocabulario, con L.take / viewClear
	-- Ejemplo mínimo (quita o cambia): un hito al lado del camino a mitad de sección
	do
		local t = (t0 + t1) / 2
		local p = L.besideRoad(at(t), 1, 6, 2)
		if p and L.viewClear(p, 3) and L.farEnough(p, 3) then
			part({ n = "peña", p = V(p.X, levelAt(t) + 1.2, p.Z), s = V(2.4, 2.4, 2.4), c = sec.pal.cap })
			L.take(p, 3)
		end
	end
end

-- 4. tormenta — mirar: Casi nada: bruma y el borde del camino
-- momento: La arena borra el horizonte unos segundos | vocab: bruma | vacio=true
do
	local sec = SECTIONS[4]
	local t0, t1 = beat(sec.b0), beat(math.max(sec.b0 + 1, sec.b1 - 1))
	-- TODO: 1 momento + pocos props del vocabulario, con L.take / viewClear
	-- Ejemplo mínimo (quita o cambia): un hito al lado del camino a mitad de sección
	do
		local t = (t0 + t1) / 2
		local p = L.besideRoad(at(t), 1, 6, 2)
		if p and L.viewClear(p, 3) and L.farEnough(p, 3) then
			part({ n = "bruma", p = V(p.X, levelAt(t) + 1.2, p.Z), s = V(2.4, 2.4, 2.4), c = sec.pal.cap })
			L.take(p, 3)
		end
	end
end

-- 5. mediodia — mirar: Plano vacío, calor
-- momento: La caravana te adelanta y se va | vocab: plano, sombra | vacio=true
do
	local sec = SECTIONS[5]
	local t0, t1 = beat(sec.b0), beat(math.max(sec.b0 + 1, sec.b1 - 1))
	-- TODO: 1 momento + pocos props del vocabulario, con L.take / viewClear
	-- Ejemplo mínimo (quita o cambia): un hito al lado del camino a mitad de sección
	do
		local t = (t0 + t1) / 2
		local p = L.besideRoad(at(t), 1, 6, 2)
		if p and L.viewClear(p, 3) and L.farEnough(p, 3) then
			part({ n = "plano", p = V(p.X, levelAt(t) + 1.2, p.Z), s = V(2.4, 2.4, 2.4), c = sec.pal.cap })
			L.take(p, 3)
		end
	end
end

-- 6. oasis — mirar: El primer verde
-- momento: Llegada al campamento con luces cálidas | vocab: palmera, luz | vacio=false
do
	local sec = SECTIONS[6]
	local t0, t1 = beat(sec.b0), beat(math.max(sec.b0 + 1, sec.b1 - 1))
	-- TODO: 1 momento + pocos props del vocabulario, con L.take / viewClear
	-- Ejemplo mínimo (quita o cambia): un hito al lado del camino a mitad de sección
	do
		local t = (t0 + t1) / 2
		local p = L.besideRoad(at(t), 1, 6, 2)
		if p and L.viewClear(p, 3) and L.farEnough(p, 3) then
			part({ n = "palmera", p = V(p.X, levelAt(t) + 1.2, p.Z), s = V(2.4, 2.4, 2.4), c = sec.pal.cap })
			L.take(p, 3)
		end
	end
end

L.startMarker()
-- Diamantes / coronas: colocar cuando el ritmo y el guion estén firmes
do
	local f = L.finishPos
	part({ n = "Meta", p = V(f.X, levelAt(L.trace.t) + 1, f.Z), s = V(L.WIDTH, 2, L.WIDTH), c = { 255, 210, 120 }, tr = 1, a = { Finish = true } })
end
L.cameraKeys()
do
	local keys = {}
	table.insert(keys, { b = -4, fog = { 252, 214, 176 }, ambient = { 252, 214, 176 }, blend = 0.8, bloom = 0.25, sat = 0.05 })
	table.insert(keys, { b = 32, fog = { 248, 200, 150 }, ambient = { 248, 200, 150 }, blend = 0.8, bloom = 0.25, sat = 0.05 })
	table.insert(keys, { b = 64, fog = { 230, 186, 150 }, ambient = { 230, 186, 150 }, blend = 0.8, bloom = 0.25, sat = 0.05 })
	table.insert(keys, { b = 96, fog = { 210, 180, 150 }, ambient = { 210, 180, 150 }, blend = 0.8, bloom = 0.25, sat = 0.05 })
	table.insert(keys, { b = 128, fog = { 255, 236, 200 }, ambient = { 255, 236, 200 }, blend = 0.8, bloom = 0.25, sat = 0.05 })
	table.insert(keys, { b = 160, fog = { 200, 230, 210 }, ambient = { 200, 230, 210 }, blend = 0.8, bloom = 0.25, sat = 0.05 })
	L.skyKeys(keys)
end

local length = L.verify({ quick = true })
L.percentLabels(length)

L.write({
	name = "Ejemplo Caravana", subtitle = "Guion de práctica del arquitecto (NO es un nivel del juego)", length = length,
	audio = "9042020196", theme = "default", world = "primavera", order = 90,
	out = "tools/ver/salida/EjemploCaravana.luau",
	header = {
		"Borrador arquitecto: EjemploCaravana (NO oficial; out en tools/ver/salida).",
		"Viaje: Cruzar el desierto al atardecer hasta el primer verde del oasis",
		"Escala: winter. Mirar con tira antes de enseñar.",
	},
})
print("OK borrador → tools/ver/salida/EjemploCaravana.luau")
print("Siguiente: lune run tools/ver/tira.luau tools/ver/salida/EjemploCaravana.luau")
