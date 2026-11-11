--[[
	EL MUESTRARIO DE CAMINOS (05/11/2026): NO es un nivel del juego. Es la
	prueba de los estilos nuevos del kit (ESTUDIO_CAMINOS.md §13): un tramo
	de cada uno, seguidos, y un DESVÍO EN ROMBO con su diamante, para
	comprobarlos con el juez y mirarlos en Studio.

	  1. camino normal (con el rombo: el desvío, más estrecho y con toques
	     a cada golpe, se va por fuera y vuelve)
	  2. vías ("rails")        3. pista ("racing")
	  4. losas sueltas sobre el vacío ("stones")
	  5. pasarela con torres ("walkway")
	  6. surco ("trench")      7. teclas ("keys")
	  8. espina de pilares (mesa.style "pillars")
	  9. muralla (mesa.style "wall")
	 10. islas flotantes (mesa.style "island"), con una caída

	Uso, desde dancing-line:   lune run tools/levels/Muestrario
	Escribe en tools/levels/muestrario/Muestrario.luau (fuera de src: no
	sale en el juego). Para mirarlo en Studio se copia un rato a Levels.
]]

local Kit = require("../lib/LevelKit")

local BPM, OFFSET, SPB = 120, 0.5, 14 -- 28 studs/s
local CREAM = { 253, 242, 224 }
local function pal(cap, body)
	return { cap = cap, body = body }
end
local PAL = {
	menta = pal({ 168, 214, 160 }, { 214, 160, 128 }),
	arena = pal({ 238, 214, 170 }, { 206, 150, 110 }),
	piedra = pal({ 214, 206, 196 }, { 160, 144, 140 }),
	lila = pal({ 206, 190, 232 }, { 150, 130, 180 }),
	nieve = pal({ 236, 242, 250 }, { 170, 190, 216 }),
}

-- Los toques: cada 2 golpes, del 4 al 268 (sin el 246: la caída del 245)
local TAPS = {}
for b = 4, 268, 2 do
	if b ~= 246 then
		table.insert(TAPS, b)
	end
end
local function sec(id, b0, b1, p, route, mesa)
	mesa = mesa or {}
	mesa.cap, mesa.body = mesa.cap or p.cap, mesa.body or p.body
	mesa.width = mesa.width or 12
	return { id = id, b0 = b0, b1 = b1, form = "rise", route = route, mesa = mesa }
end
local SECTIONS = {
	sec("normal", -10, 26, PAL.menta, { style = "path", color = CREAM }),
	sec("vias", 26, 50, PAL.arena, { style = "rails", color = { 226, 212, 190 } }),
	sec("pista", 50, 74, PAL.piedra, { style = "racing", color = { 150, 150, 164 } }),
	sec("losas", 74, 98, PAL.menta, { style = "stones" }),
	sec("pasarela", 98, 122, PAL.arena, { style = "walkway" }),
	sec("surco", 122, 146, PAL.nieve, { style = "trench", color = { 226, 232, 244 }, wallColor = { 196, 210, 232 } }),
	sec("teclas", 146, 170, PAL.lila, { style = "keys" }),
	sec("pilares", 170, 194, PAL.lila, { style = "none" }, { style = "pillars", width = 8 }),
	sec("muralla", 194, 218, PAL.piedra, { style = "path", color = CREAM }, { style = "wall", width = 12 }),
	sec("islas", 218, 300, PAL.nieve, { style = "path", color = CREAM }, { style = "island", width = 12 }),
}

local L = Kit.begin({
	id = "Muestrario", bpm = BPM, offset = OFFSET, spb = SPB,
	taps = TAPS, endBeat = 272, sections = SECTIONS, seed = 7,
	width = 8, depth = 3, drop = 10, falls = { 245 },
	-- ESCALONES (11/11/2026): en la muralla la senda sube 7 escalones y
	-- luego baja 5 (la línea los anda; antes solo podía bajar cayendo)
	steps = { { b0 = 197.5, b1 = 203.5, rise = 1.2, allowUp = true }, { b0 = 209.5, b1 = 213.5, rise = -1.2 } },
	-- EL ROMBO: del toque 12 al 20. El camino va en zigzag de 2 golpes
	-- (2 en X, 2 en Z, 2 en X, 2 en Z); el desvío sigue 3 golpes recto, y
	-- luego 1 + 1 + 3: el mismo tiempo en cada eje, así que vuelve a la
	-- esquina del 20 en el mismo segundo. Más estrecho (6) y con toques a
	-- cada golpe; el diamante, al final.
	branches = { { fork = 12, merge = 20, taps = { 15, 16, 17 }, width = 7, diamonds = { 17.5 } } },
})

L.camera({ { b = 0, fov = 60, offset = { -19, 30, -19 }, blend = 1 } })
L.route()
L.mesas()
L.backdrop()
L.startMarker()
do -- la meta (sin túnel: es una prueba)
	local f = L.finishPos
	L.part({ n = "Meta", p = Kit.V(f.X, L.levelAt(L.trace.t) + 1, f.Z), s = Kit.V(7, 2, 7), c = { 255, 210, 120 }, m = "Neon", tr = 0.4, a = { Finish = true } })
end
L.diamonds({ 9, 60, 110, 180, 230 })
L.crowns({ 40, 150, 250 })
L.cameraKeys()
L.skyKeys({ { b = -0.2, fog = { 214, 232, 240 }, ambient = { 180, 190, 200 }, blend = 0.1, bloom = 0.3, sat = 0.1 } })
local length = L.verify({ quick = require("@lune/process").env.QUICK == "1" })
L.write({
	name = "Muestrario", length = length, audio = "", theme = "default", world = "primavera",
	order = 99, difficulty = 1, out = "tools/levels/muestrario/Muestrario.luau",
	subtitle = "Prueba de los estilos de camino (no es un nivel)",
	header = { "El muestrario de caminos (prueba del kit; no es un nivel del juego)." },
})
