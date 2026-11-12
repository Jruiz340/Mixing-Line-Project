--[[
	BANCO DE VIDA (11/11/2026) — ejercicio corto de animación fluida.

	NO es un nivel del juego. Escribe tools/ver/salida/banco_vida.luau.
	Objetivo: ver en la tira (1) camino que sube, (2) metrónomo Winter,
	(3) un héroe que surge. Escala winter.

	Uso, desde dancing-line:
	  lune run tools/levels/arquitecto/4_banco_vida.luau
	  lune run tools/ver/tira.luau tools/ver/salida/banco_vida.luau 1 18 12 4
]]

local Kit = require("../../lib/LevelKit")
local Vida = require("./Vida")

local WHITE = { 250, 251, 255 }
local ICE = { 186, 208, 236 }
local TAPS = {}
for b = 4, 28, 2 do
	table.insert(TAPS, b)
end

local L = Kit.begin({
	id = "banco_vida",
	bpm = 100,
	offset = 0.2,
	spb = 17,
	minSpeed = 28,
	width = 5,
	depth = 3,
	taps = TAPS,
	endBeat = 32,
	seed = 2,
	sections = {
		{
			id = "metro",
			b0 = -4,
			b1 = 400,
			form = "rise",
			route = { style = "path", color = WHITE },
			mesa = { cap = WHITE, body = { 200, 210, 230 }, width = 6 },
		},
	},
})

local V, part, levelAt = L.V, L.part, L.levelAt
L.camera({ { b = 0, fov = 48, offset = { -15, 24, -15 }, blend = 1, roll = 8, raw = true } })
L.route()
L.mesas({ sink = 16 })
L.backdrop()

Vida.apply(L, {
	{ kind = "metro_cubos", b0 = 4, b1 = 28, every = 2, size = 2.0, color = WHITE, sideColor = ICE },
	{ kind = "heroe_surge", beat = 12, size = { 6, 10, 6 }, color = { 210, 190, 160 }, gap = 12 },
	{ kind = "ola_stagger", beat = 18, count = 5, everyBeat = 0.5, color = ICE },
})

L.startMarker()
do
	local f = L.finishPos
	part({
		n = "Meta",
		p = V(f.X, levelAt(L.trace.t) + 1, f.Z),
		s = V(5, 2, 5),
		c = { 255, 210, 120 },
		tr = 1,
		a = { Finish = true },
	})
end
L.cameraKeys()
L.skyKeys({
	{ b = -0.2, fog = { 230, 236, 245 }, ambient = { 200, 210, 220 }, blend = 0.1, bloom = 0.2, sat = 0 },
})
local length = L.verify({ quick = true })
L.write({
	name = "banco_vida",
	length = length,
	audio = "",
	theme = "default",
	world = "primavera",
	order = 98,
	out = "tools/ver/salida/banco_vida.luau",
	header = { "Banco de vida (práctica de animación; no oficial)." },
})
print("OK → tools/ver/salida/banco_vida.luau")
print("Mira movimiento: lune run tools/ver/tira.luau tools/ver/salida/banco_vida.luau 1 18 12 4")
