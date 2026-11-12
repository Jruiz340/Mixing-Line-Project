--[[
	TIRA DE MOVIMIENTO (11/11/2026) — ¿se mueve de verdad la escena?

	Renderiza N fotogramas en una ventana corta (por defecto 2 s) en el
	mismo tramo del nivel y mide el cambio píxel a píxel. Si casi no hay
	diff, la "animación" es decorado muerto.

	Uso, desde dancing-line:
	  lune run tools/ver/movimiento.luau tools/ver/salida/Claroscuro.luau
	  lune run tools/ver/movimiento.luau Claroscuro 40          (centro en t=40)
	  lune run tools/ver/movimiento.luau Claroscuro 40 2 8      (2 s, 8 frames)

	Escribe tools/ver/salida/mov_<nombre>_t<seg>.png
	Exit 1 si movimiento medio < umbral.
]]

local process = require("@lune/process")
local serde = require("@lune/serde")
local fs = require("@lune/fs")
local Raster = require("./Raster")

local args = process.args
local id = args[1]
if not id then
	print("Uso: lune run tools/ver/movimiento.luau <nivel> [tCentro] [duracion] [frames]")
	process.exit(2)
end

local R = Raster.open(id)
local length = R.level.length or 120
local tMid = tonumber(args[2]) or math.min(40, length * 0.35)
local dur = tonumber(args[3]) or 2
local n = tonumber(args[4]) or 8
local t0 = math.max(0.5, tMid - dur / 2)
local t1 = math.min(length - 0.5, tMid + dur / 2)

print(string.format("=== MOVIMIENTO %s  t=%.1f–%.1f (%d frames) ===", R.name, t0, t1, n))
local sheet, info = R:sheet({
	t0 = t0,
	t1 = t1,
	n = n,
	cols = n,
	fw = 320,
	fh = 160,
	keepFrames = true,
	quiet = false,
})

local diffs = {}
local sum = 0
for i = 2, #info.frames do
	local d = Raster.diffMotion(info.frames[i - 1], info.frames[i], info.w, info.h, 3)
	table.insert(diffs, d)
	sum += d
	print(string.format("  Δ frame %d→%d: %.2f", i - 1, i, d))
end
local avg = (#diffs > 0) and (sum / #diffs) or 0
-- Umbral empírico: estela+cabeza solas ~1–3; con metro/rise suele >4
local MIN = 3.5
print(string.format("movimiento medio: %.2f  (mínimo %.1f)", avg, MIN))

local out = string.format("tools/ver/salida/mov_%s_t%d.png", R.name, math.floor(tMid + 0.5))
Raster.writePng(out, sheet, info.sw, info.sh)
print("escrito: " .. out)

local report = {
	name = R.name,
	t0 = t0,
	t1 = t1,
	avg = avg,
	min = MIN,
	ok = avg >= MIN,
	diffs = diffs,
}
fs.writeFile(
	string.format("tools/ver/salida/mov_%s_t%d.json", R.name, math.floor(tMid + 0.5)),
	serde.encode("json", report)
)

if avg < MIN then
	print("FALLO: casi no se mueve. Revisa Vida (metro/rise/At) o elige otro t.")
	process.exit(1)
end
print("OK: hay movimiento visible en la ventana")
