--[[
	TIRA DE FOTOGRAMAS DE UN NIVEL, SIN STUDIO (11/11/2026).

	Ahora usa tools/ver/Raster.luau (mismo resultado).

	Uso, desde dancing-line:
	  lune run tools/ver/tira.luau RutaDeAmbar
	  lune run tools/ver/tira.luau tools/ver/salida/Claroscuro.luau
	  lune run tools/ver/tira.luau Claroscuro 12 30 16
	Escribe tools/ver/salida/tira_<nombre>.png.
]]

local process = require("@lune/process")
local Raster = require("./Raster")

local args = process.args
local id = args[1] or "RutaDeAmbar"
local R = Raster.open(id)
print(string.format("%s: %d piezas visibles (Raster)", R.name, #R.parts))

local T0 = tonumber(args[2]) or 1
local T1 = tonumber(args[3]) or ((R.level.length or 120) - 1)
local N = tonumber(args[4]) or 24
local COLS = tonumber(args[5]) or 6
local FW, FH = tonumber(args[6]) or 440, tonumber(args[7]) or 200

local t00 = os.clock()
local sheet, info = R:sheet({ t0 = T0, t1 = T1, n = N, cols = COLS, fw = FW, fh = FH })
local out = "tools/ver/salida/tira_" .. R.name .. ".png"
Raster.writePng(out, sheet, info.sw, info.sh)
print(string.format("%s  (%dx%d, %d fotogramas, %.1f s)", out, info.sw, info.sh, N, os.clock() - t00))
