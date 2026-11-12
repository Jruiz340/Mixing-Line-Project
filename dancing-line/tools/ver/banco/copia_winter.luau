--[[
	EJERCICIO DE COPIA (11/11/2026): los primeros ~20 s de The Winter, lo más
	fiel que pueda, para MEDIR mi distancia con el original. Es práctica: no
	es un nivel del juego, no se publica ni se copia a Levels. Se escribe en
	tools/ver/salida/ y se mira con tools/ver/tira.luau.

	Lo que se ve en el video (segundos 12-24, ESTUDIO_CAMINOS.md §14):
	  - casi un solo color: blanco, con azul muy pálido en las caras;
	  - la senda es una cresta ESTRECHA (poco más ancha que la línea), blanca;
	  - pegados a los dos lados, FILAS de cubos de hielo, cada uno suelto, de
	    2-3 anchos de línea, más bajos que la senda, con alturas que varían;
	  - debajo, lejos, un suelo blanco; nada más (un árbol seco);
	  - la cámara cerca y el mundo ladeado.

	Uso, desde dancing-line:
	  lune run tools/ver/banco/copia_winter.luau
	  lune run tools/ver/tira.luau tools/ver/salida/copia_winter.luau 2 22 12 4
]]
local Kit = require("../../lib/LevelKit")

local WHITE = { 250, 251, 255 }
local TAPS = {}
for b = 3, 31, 2 do
	table.insert(TAPS, b)
end
local L = Kit.begin({
	id = "copia_winter", bpm = 84, offset = 0.3, spb = 13, minSpeed = 10,
	taps = TAPS, endBeat = 34, seed = 3, width = 5, depth = 3,
	sections = { { id = "nieve", b0 = -10, b1 = 400, form = "none",
		route = { style = "path", color = WHITE },
		mesa = { cap = WHITE, body = { 206, 218, 240 }, width = 5 } } },
})
local V, at, beat, levelAt, part, rnd = L.V, L.at, L.beat, L.levelAt, L.part, L.rnd
L.camera({ { b = 0, fov = 46, offset = { -15, 27, -15 }, blend = 1, roll = 14, raw = true } })
L.route()
L.mesas({ sink = 26 })

-- el suelo de abajo
do
	local f = L.finishPos
	part({ n = "Nieve", p = V(f.X / 2, -26.5, f.Z / 2), s = V(900, 1, 900), c = { 244, 247, 253 } })
end
-- las dos filas de cubos: uno cada ~7 studs a cada lado de cada tramo
local ICE_TOP, ICE_SIDE = { 232, 242, 252 }, { 186, 208, 236 }
local n = 0
for _, pc in ipairs(L.pieces) do
	local nrm = V(-pc.dir.Z, 0, pc.dir.X)
	local len = (pc.b - pc.a).Magnitude
	local u = 3.5
	while u < len - 1 do
		for _, sgn in ipairs({ -1, 1 }) do
			local w = 5.4 + rnd() * 1.2
			local c = pc.a + pc.dir * u + nrm * (sgn * (2.5 + w / 2 + 0.5))
			if L.clearOfRoad(c.X, c.Z, w / 2 + 0.2) and L.farEnough(c, w / 2 + 0.2) then
				local top = pc.level - 1.2 - rnd() * 1.8
				part({ n = "Hielo", p = V(c.X, (top - 26) / 2, c.Z), s = V(w, top + 26, w), c = ICE_SIDE })
				part({ n = "Hielo", p = V(c.X, top + 0.1, c.Z), s = V(w, 0.2, w), c = ICE_TOP })
				L.take(c, w / 2)
				n += 1
			end
		end
		u += 6.6
	end
end
print("  cubos de hielo: " .. n)
-- un árbol seco, al principio (tronco y dos ramas)
do
	local p = at(beat(5)) + V(-9, 0, 6)
	part({ n = "Tronco", p = V(p.X, 3, p.Z), s = V(1.2, 9, 1.2), r = { 0, 20, 8 }, c = { 150, 116, 100 } })
	part({ n = "Rama", p = V(p.X + 1.6, 7, p.Z), s = V(0.7, 5, 0.7), r = { 0, 0, -48 }, c = { 150, 116, 100 } })
	part({ n = "Rama", p = V(p.X - 1.4, 6, p.Z + 0.4), s = V(0.6, 4, 0.6), r = { 0, 30, 42 }, c = { 150, 116, 100 } })
end
L.startMarker()
do
	local f = L.finishPos
	part({ n = "Meta", p = V(f.X, levelAt(L.trace.t) + 1, f.Z), s = V(5, 2, 5), c = { 255, 210, 120 }, tr = 1, a = { Finish = true } })
end
L.cameraKeys()
L.skyKeys({ { b = -0.2, fog = { 236, 241, 250 }, ambient = { 200, 206, 220 }, blend = 0.1, bloom = 0.2, sat = 0 } })
local length = L.verify({ quick = true })
L.write({ name = "copia", length = length, audio = "", theme = "default", world = "primavera", order = 99, out = "tools/ver/salida/copia_winter.luau",
	header = { "Ejercicio de copia (práctica; no es un nivel)." } })
