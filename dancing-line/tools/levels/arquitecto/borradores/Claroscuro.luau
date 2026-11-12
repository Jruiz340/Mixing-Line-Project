--[[
	BORRADOR del arquitecto — Claroscuro
	Generado desde: tools/levels/arquitecto/guiones/Claroscuro.json
	NO es un nivel oficial. Al correr escribe: tools/ver/salida/Claroscuro.luau
	NO escribe en src/.../Levels/ (protegido a propósito).

	Viaje: Entrar de noche en el bosque y llegar al claro donde suenan los tambores
	Escala: winter (width=5)

	Uso:
	  lune run tools/levels/arquitecto/borradores/Claroscuro.luau
	  lune run tools/ver/tira.luau tools/ver/salida/Claroscuro.luau
	  lune run tools/levels/arquitecto/3_linter.luau guiones/Claroscuro.json tools/ver/salida/Claroscuro.luau
]]

local Kit = require("../../../lib/LevelKit")
local LevelProps = require("../../../lib/LevelProps")
local Vida = require("../Vida")

----------------------------------------------------------------------
-- Ritmo (mapeo del dueño si existe; si no, taps del guion)
----------------------------------------------------------------------

local MAP = Kit.loadMap("tools/levels/mapeos/claroscuro.json")
local TAPS = Kit.tapsFromSeconds(MAP.taps, 112, 0.28)
-- NO editar los giros del mapeo. Saltos/caídas solo si caben.

local CREAM = { 253, 242, 224 }

local SECTIONS = {
	{ -- 1. umbrales — Umbral del bosque
		id = "umbrales", pal = { sky = { 120, 130, 160 }, cap = { 70, 90, 70 }, body = { 50, 60, 55 } }, b0 = -4, b1 = 40, form = "rise",
		route = { style = "stones", color = { 200, 190, 160 } },
		mesa = { style = "plane", cap = { 70, 90, 70 }, body = { 50, 60, 55 }, width = 6 },
		-- se_mira: Dos totems lejanos entre la bruma
		-- momento: La senda se enciende bajo los pies
		-- vocabulario: totem, bruma
		-- vida: ritmo=metro_cubos heroe=heroe_surge suceso=ninguno | Metrónomo de raíces; el primer totem surge
	},
	{ -- 2. totems — Calle de totems
		id = "totems", pal = { sky = { 100, 110, 140 }, cap = { 80, 100, 75 }, body = { 45, 55, 50 } }, b0 = 40, b1 = 88, form = "side",
		route = { style = "rails", color = { 210, 195, 165 } },
		mesa = { style = "pillars", cap = { 80, 100, 75 }, body = { 45, 55, 50 }, width = 7 },
		-- se_mira: Estacas y rostros tallados a los lados
		-- momento: Un totem grande marca el primer tambor cercano
		-- vocabulario: estaca, rostro
		-- vida: ritmo=estandartes heroe=heroe_surge suceso=pilares_tension | Totems-bandera por frase; pilares que se acercan sin matar
	},
	{ -- 3. claro — El claro vacío
		id = "claro", pal = { sky = { 140, 150, 170 }, cap = { 90, 100, 95 }, body = { 60, 70, 68 } }, b0 = 88, b1 = 112, form = "none",
		route = { style = "walkway", color = { 220, 210, 185 } },
		mesa = { style = "island", cap = { 90, 100, 95 }, body = { 60, 70, 68 }, width = 5 },
		-- se_mira: Nada: niebla y el borde del camino
		-- momento: Un salto corto sobre raíces huecas
		-- vocabulario: niebla
		-- vida: ritmo=losas_al_golpe heroe=ninguno suceso=ninguno | Contraste: vacío máximo; solo losas al pulso
	},
	{ -- 4. llamada — La llamada
		id = "llamada", pal = { sky = { 90, 95, 120 }, cap = { 75, 85, 70 }, body = { 40, 48, 45 } }, b0 = 112, b1 = 148, form = "rise",
		route = { style = "path", color = { 230, 210, 170 } },
		mesa = { style = "wall", cap = { 75, 85, 70 }, body = { 40, 48, 45 }, width = 8 },
		-- se_mira: Humo y un tambor enorme al lado lejano
		-- momento: El tambor late con la frase
		-- vocabulario: tambor, humo
		-- vida: ritmo=latido heroe=heroe_surge suceso=ola_stagger | Latido + ola de bloques; el tambor es el héroe
	},
	{ -- 5. niebla — Niebla densa
		id = "niebla", pal = { sky = { 70, 80, 100 }, cap = { 55, 70, 60 }, body = { 35, 45, 50 } }, b0 = 148, b1 = 184, form = "float",
		route = { style = "planks", tile = { { 180, 160, 120 }, { 55, 70, 60 } }, mat = "WoodPlanks", thick = 0.8 },
		mesa = { style = "lake" },
		-- se_mira: Luciérnagas que se van hacia arriba
		-- momento: La niebla se lleva las siluetas
		-- vocabulario: luciernaga
		-- vida: ritmo=ninguno heroe=bob suceso=despegan | Despegan como luciérnagas; un hito vivo en la bruma
	},
	{ -- 6. rio — Cauce de piedras
		id = "rio", pal = { sky = { 85, 100, 125 }, cap = { 100, 110, 90 }, body = { 55, 65, 60 } }, b0 = 184, b1 = 208, form = "float",
		route = { style = "stones", color = { 200, 185, 150 } },
		mesa = { style = "lake" },
		-- se_mira: Piedras en el agua que marcan el paso
		-- momento: Segunda llamada del tambor, más cerca
		-- vocabulario: piedra, agua
		-- vida: ritmo=metro_cubos heroe=ninguno suceso=ninguno | Metrónomo sobre el cauce; distinta llegada que la niebla (mismo float OK si ritmo cambia — ritmo sí cambia)
	},
	{ -- 7. ritual — Círculo ritual
		id = "ritual", pal = { sky = { 60, 50, 55 }, cap = { 90, 55, 40 }, body = { 50, 35, 30 } }, b0 = 208, b1 = 240, form = "rise",
		route = { style = "path", color = { 240, 200, 140 } },
		mesa = { style = "plane", cap = { 90, 55, 40 }, body = { 50, 35, 30 }, width = 7 },
		-- se_mira: El rojo-ámbar de las hogueras (color guardado)
		-- momento: El círculo de fuego se enciende a tu paso
		-- vocabulario: fuego, circulo
		-- vida: ritmo=estandartes heroe=heroe_surge suceso=latido | Color guardado; hogueras-latido; tótem central
	},
	{ -- 8. salida — Salida al claro final
		id = "salida", pal = { sky = { 150, 160, 180 }, cap = { 85, 105, 80 }, body = { 55, 70, 60 } }, b0 = 240, b1 = 256, form = "side",
		route = { style = "stones", color = { 230, 220, 190 } },
		mesa = { style = "plane", cap = { 85, 105, 80 }, body = { 55, 70, 60 }, width = 6 },
		-- se_mira: El horizonte se abre; dejas el círculo atrás
		-- momento: El túnel de ramas se cierra detrás
		-- vocabulario: rama, claro
		-- vida: ritmo=ola_stagger heroe=ninguno suceso=ninguno | Ola corta de ramas; vacío y salida
	},
}

local L = Kit.begin({
	id = "Claroscuro", bpm = 112, offset = 0.28, spb = 15.5, minSpeed = 28,
	width = 5, depth = 3, drop = 10, seed = 7,
	taps = TAPS, endBeat = 256, sections = SECTIONS,
})
local V, at, beat, levelAt, part = L.V, L.at, L.beat, L.levelAt, L.part
local Props = LevelProps.bind(L)

-- Cámara por escena (del guion; raw=true como en el banco Winter)
do
	local keys = {}
	table.insert(keys, { b = -4, fov = 50, offset = { -16, 24, -16 }, blend = 1, roll = 5, raw = true })
	table.insert(keys, { b = 40, fov = 48, offset = { -14, 22, -14 }, blend = 1, roll = 3, raw = true })
	table.insert(keys, { b = 88, fov = 54, offset = { -20, 28, -20 }, blend = 1, roll = 0, raw = true })
	table.insert(keys, { b = 112, fov = 49, offset = { -15, 23, -15 }, blend = 1, roll = 6, raw = true })
	table.insert(keys, { b = 148, fov = 46, offset = { -13, 20, -13 }, blend = 1, roll = 8, raw = true })
	table.insert(keys, { b = 184, fov = 50, offset = { -16, 24, -16 }, blend = 1, roll = 2, raw = true })
	table.insert(keys, { b = 208, fov = 52, offset = { -17, 25, -17 }, blend = 1, roll = 4, raw = true })
	table.insert(keys, { b = 240, fov = 56, offset = { -19, 27, -19 }, blend = 1, roll = 0, raw = true })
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
	-- 1. umbrales
	-- Metrónomo de raíces; el primer totem surge
	table.insert(plans, { kind = "metro_cubos", b0 = -4, b1 = 40, beat = 15.8, color = SECTIONS[1].pal.cap, name = "totem" })
	table.insert(plans, { kind = "heroe_surge", b0 = -4, b1 = 40, beat = 15.8, color = SECTIONS[1].pal.cap, name = "totem" })
	-- 2. totems
	-- Totems-bandera por frase; pilares que se acercan sin matar
	table.insert(plans, { kind = "estandartes", b0 = 40, b1 = 88, beat = 61.6, color = SECTIONS[2].pal.cap, name = "estaca" })
	table.insert(plans, { kind = "heroe_surge", b0 = 40, b1 = 88, beat = 61.6, color = SECTIONS[2].pal.cap, name = "estaca" })
	table.insert(plans, { kind = "pilares_tension", b0 = 40, b1 = 88, beat = 61.6, color = SECTIONS[2].pal.cap, name = "estaca" })
	-- 3. claro
	-- Contraste: vacío máximo; solo losas al pulso
	table.insert(plans, { kind = "losas_al_golpe", b0 = 88, b1 = 112, beat = 98.8, color = SECTIONS[3].pal.cap, name = "niebla" })
	-- 4. llamada
	-- Latido + ola de bloques; el tambor es el héroe
	table.insert(plans, { kind = "latido", b0 = 112, b1 = 148, beat = 128.2, color = SECTIONS[4].pal.cap, name = "tambor" })
	table.insert(plans, { kind = "heroe_surge", b0 = 112, b1 = 148, beat = 128.2, color = SECTIONS[4].pal.cap, name = "tambor" })
	table.insert(plans, { kind = "ola_stagger", b0 = 112, b1 = 148, beat = 128.2, color = SECTIONS[4].pal.cap, name = "tambor" })
	-- 5. niebla
	-- Despegan como luciérnagas; un hito vivo en la bruma
	table.insert(plans, { kind = "bob", b0 = 148, b1 = 184, beat = 164.2, color = SECTIONS[5].pal.cap, name = "luciernaga" })
	table.insert(plans, { kind = "despegan", b0 = 148, b1 = 184, beat = 164.2, color = SECTIONS[5].pal.cap, name = "luciernaga" })
	-- 6. rio
	-- Metrónomo sobre el cauce; distinta llegada que la niebla (mismo float OK si ritmo cambia — ritmo sí cambia)
	table.insert(plans, { kind = "metro_cubos", b0 = 184, b1 = 208, beat = 194.8, color = SECTIONS[6].pal.cap, name = "piedra" })
	-- 7. ritual
	-- Color guardado; hogueras-latido; tótem central
	table.insert(plans, { kind = "estandartes", b0 = 208, b1 = 240, beat = 222.4, color = SECTIONS[7].pal.cap, name = "fuego" })
	table.insert(plans, { kind = "heroe_surge", b0 = 208, b1 = 240, beat = 222.4, color = SECTIONS[7].pal.cap, name = "fuego" })
	table.insert(plans, { kind = "latido", b0 = 208, b1 = 240, beat = 222.4, color = SECTIONS[7].pal.cap, name = "fuego" })
	-- 8. salida
	-- Ola corta de ramas; vacío y salida
	table.insert(plans, { kind = "ola_stagger", b0 = 240, b1 = 256, beat = 247.2, color = SECTIONS[8].pal.cap, name = "rama" })
	Vida.apply(L, plans)
end
L.ambientAnim = nil

----------------------------------------------------------------------
-- Decorado extra (RELLENAR): vocabulario corto, grupos, vacío
-- Regla: si no cuenta la historia, no va. Nada "por turnos".
----------------------------------------------------------------------

-- 1. umbrales — mirar: Dos totems lejanos entre la bruma | momento: La senda se enciende bajo los pies
-- (La vida ya se aplicó arriba; aquí solo props que CUENTEN)

-- 2. totems — mirar: Estacas y rostros tallados a los lados | momento: Un totem grande marca el primer tambor cercano
-- (La vida ya se aplicó arriba; aquí solo props que CUENTEN)

-- 3. claro — mirar: Nada: niebla y el borde del camino | momento: Un salto corto sobre raíces huecas
-- (La vida ya se aplicó arriba; aquí solo props que CUENTEN)

-- 4. llamada — mirar: Humo y un tambor enorme al lado lejano | momento: El tambor late con la frase
-- (La vida ya se aplicó arriba; aquí solo props que CUENTEN)

-- 5. niebla — mirar: Luciérnagas que se van hacia arriba | momento: La niebla se lleva las siluetas
-- (La vida ya se aplicó arriba; aquí solo props que CUENTEN)

-- 6. rio — mirar: Piedras en el agua que marcan el paso | momento: Segunda llamada del tambor, más cerca
-- (La vida ya se aplicó arriba; aquí solo props que CUENTEN)

-- 7. ritual — mirar: El rojo-ámbar de las hogueras (color guardado) | momento: El círculo de fuego se enciende a tu paso
-- (La vida ya se aplicó arriba; aquí solo props que CUENTEN)

-- 8. salida — mirar: El horizonte se abre; dejas el círculo atrás | momento: El túnel de ramas se cierra detrás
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
	table.insert(keys, { b = -4, fog = { 120, 130, 160 }, ambient = { 120, 130, 160 }, blend = 0.8, bloom = 0.25, sat = 0.05 })
	table.insert(keys, { b = 40, fog = { 100, 110, 140 }, ambient = { 100, 110, 140 }, blend = 0.8, bloom = 0.25, sat = 0.05 })
	table.insert(keys, { b = 88, fog = { 140, 150, 170 }, ambient = { 140, 150, 170 }, blend = 0.8, bloom = 0.25, sat = 0.05 })
	table.insert(keys, { b = 112, fog = { 90, 95, 120 }, ambient = { 90, 95, 120 }, blend = 0.8, bloom = 0.25, sat = 0.05 })
	table.insert(keys, { b = 148, fog = { 70, 80, 100 }, ambient = { 70, 80, 100 }, blend = 0.8, bloom = 0.25, sat = 0.05 })
	table.insert(keys, { b = 184, fog = { 85, 100, 125 }, ambient = { 85, 100, 125 }, blend = 0.8, bloom = 0.25, sat = 0.05 })
	table.insert(keys, { b = 208, fog = { 60, 50, 55 }, ambient = { 60, 50, 55 }, blend = 0.8, bloom = 0.25, sat = 0.05 })
	table.insert(keys, { b = 240, fog = { 150, 160, 180 }, ambient = { 150, 160, 180 }, blend = 0.8, bloom = 0.25, sat = 0.05 })
	L.skyKeys(keys)
end

local length = L.verify({ quick = true })
L.percentLabels(length)

L.write({
	name = "Claroscuro", subtitle = "De la bruma del bosque al círculo de tambores", length = length,
	audio = "133088938491174", theme = "default", world = "primavera", order = 90,
	out = "tools/ver/salida/Claroscuro.luau",
	header = {
		"Borrador arquitecto: Claroscuro (NO oficial; out en tools/ver/salida).",
		"Viaje: Entrar de noche en el bosque y llegar al claro donde suenan los tambores",
		"Escala: winter. Mirar con tira antes de enseñar.",
	},
})
print("OK borrador → tools/ver/salida/Claroscuro.luau")
print("Siguiente: lune run tools/ver/tira.luau tools/ver/salida/Claroscuro.luau")
