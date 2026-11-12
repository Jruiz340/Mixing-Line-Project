--[[
	OJO — juez visual + huellas por sección (11/11/2026).

	1) juicio  — lee una tira PNG y compara celdas (¿todas iguales?).
	2) huellas — renderiza 1 frame por sección del guion y exige distancia
	   mínima entre secciones vecinas.

	Uso, desde dancing-line:
	  lune run tools/ver/ojo.luau juicio tools/ver/salida/tira_Claroscuro.png
	  lune run tools/ver/ojo.luau juicio tira_Claroscuro.png 6 440 200 4
	  lune run tools/ver/ojo.luau huellas guiones/Claroscuro.json tools/ver/salida/Claroscuro.luau

	Exit 1 si el ojo dice que no.
]]

local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local Raster = require("./Raster")

local mode = process.args[1]
if mode ~= "juicio" and mode ~= "huellas" then
	print("Uso:")
	print("  lune run tools/ver/ojo.luau juicio <tira.png> [cols] [fw] [fh] [gap]")
	print("  lune run tools/ver/ojo.luau huellas <guion.json> <nivel.luau>")
	process.exit(2)
end

local function resolvePng(p)
	if fs.isFile(p) then
		return p
	end
	local a = "tools/ver/salida/" .. p
	if fs.isFile(a) then
		return a
	end
	if not string.find(p, "%.png$") then
		return resolvePng(p .. ".png")
	end
	error("no encuentro PNG: " .. p)
end

if mode == "juicio" then
	local pngPath = resolvePng(process.args[2] or "tira_Claroscuro.png")
	local COLS = tonumber(process.args[3]) or 6
	local FW = tonumber(process.args[4]) or 440
	local FH = tonumber(process.args[5]) or 200
	local GAP = tonumber(process.args[6]) or 4
	print("=== OJO · juicio ===")
	print("PNG: " .. pngPath)
	local sheet, SW, SH = Raster.readPng(pngPath)
	local cellW, cellH = FW + GAP, FH + GAP
	local cols = COLS
	local rows = math.floor((SH + GAP) / cellH)
	local n = 0
	local fps = {}
	for row = 0, rows - 1 do
		for col = 0, cols - 1 do
			local ox, oy = col * cellW, row * cellH
			if ox + FW <= SW and oy + FH <= SH then
				local cell = buffer.create(FW * FH * 3)
				for y = 0, FH - 1 do
					buffer.copy(cell, y * FW * 3, sheet, ((oy + y) * SW + ox) * 3, FW * 3)
				end
				n += 1
				local fp = Raster.fingerprint(cell, FW, FH)
				fp.i = n
				table.insert(fps, fp)
			end
		end
	end
	print(string.format("celdas=%d  hoja=%dx%d", n, SW, SH))
	local errors, warnings = {}, {}
	-- Distancia entre vecinas (informativo: dentro de una sección suele ser baja)
	local tooClose = 0
	for i = 2, #fps do
		local d = Raster.distance(fps[i - 1], fps[i])
		print(string.format("  celda %d→%d dist=%.3f  sky=%.2f colors=%d var=%d", i - 1, i, d, fps[i].sky, fps[i].colors, fps[i].var))
		if d < 0.18 then
			tooClose += 1
		end
	end
	if tooClose >= math.floor(#fps * 0.75) then
		table.insert(errors, "casi toda la tira es la misma imagen (vecinas idénticas)")
	elseif tooClose >= math.floor(#fps * 0.5) then
		table.insert(warnings, tooClose .. " pares muy parecidos seguidos (¿poca variedad de escenas?)")
	end
	-- Clusters: ¿cuántos "looks" distintos hay en toda la tira?
	local CLUSTER = 0.45
	local centers = {}
	for _, fp in ipairs(fps) do
		local placed = false
		for _, c in ipairs(centers) do
			if Raster.distance(fp, c) < CLUSTER then
				placed = true
				break
			end
		end
		if not placed then
			table.insert(centers, fp)
		end
	end
	print(string.format("  looks distintos≈%d (de %d celdas)", #centers, #fps))
	local need = math.min(4, math.max(3, math.floor(#fps / 6)))
	if #centers < need then
		table.insert(errors, string.format(
			"solo %d looks distintos (mínimo %d) — cambia suelo/paleta/cámara entre secciones",
			#centers,
			need
		))
	end
	-- Cielo dominante extremo
	local skyHigh = 0
	for _, fp in ipairs(fps) do
		if fp.sky > 0.88 then
			skyHigh += 1
		end
	end
	if skyHigh >= #fps - 1 and #fps > 4 then
		table.insert(errors, "casi todas las celdas son cielo vacío — falta mundo")
	elseif skyHigh >= math.floor(#fps * 0.7) then
		table.insert(warnings, "muchas celdas muy vacías (sky)")
	end
	local maxColors = 0
	for _, fp in ipairs(fps) do
		maxColors = math.max(maxColors, fp.colors)
	end
	if maxColors < 6 then
		table.insert(warnings, "pocos colores en celdas (max " .. maxColors .. ")")
	end
	for _, w in ipairs(warnings) do
		print("! " .. w)
	end
	for _, e in ipairs(errors) do
		print("✗ " .. e)
	end
	local report = { mode = "juicio", png = pngPath, n = n, errors = errors, warnings = warnings, fingerprints = fps }
	fs.writeFile("tools/ver/salida/ojo_juicio.json", serde.encode("json", report))
	if #errors > 0 then
		print("OJO: RECHAZA")
		process.exit(1)
	end
	print("OJO: OK (juicio de tira)")
	return
end

-- huellas
local guionPath = process.args[2]
local nivelPath = process.args[3]
if not guionPath or not nivelPath then
	print("Uso: lune run tools/ver/ojo.luau huellas <guion.json> <nivel.luau>")
	process.exit(2)
end
local Lib = require("../levels/arquitecto/lib")
local g = Lib.loadGuion(guionPath)
local R = Raster.open(nivelPath)
local bpm = (g.audio and g.audio.bpm) or R.level.bpm or 120
local offset = (g.audio and g.audio.offset) or R.level.firstBeatOffset or 0
local P = 60 / bpm

print("=== OJO · huellas por sección ===")
print("Guion: " .. guionPath .. "  Nivel: " .. R.path)

local fps = {}
local cells = {}
local FW, FH = 360, 160
for i, sec in ipairs(g.secciones or {}) do
	local bMid = (sec.b0 + sec.b1) / 2
	local t = offset + bMid * P
	t = math.clamp(t, 1, (R.level.length or 120) - 1)
	print(string.format("  [%d] %s @ t=%.1f s (golpe %.1f)", i, sec.id, t, bMid))
	local sheet, info = R:sheet({
		t0 = t,
		t1 = t,
		n = 1,
		cols = 1,
		fw = FW,
		fh = FH,
		quiet = true,
		keepFrames = true,
	})
	local fp = info.fingerprints[1]
	fp.id = sec.id
	fp.t = t
	table.insert(fps, fp)
	table.insert(cells, { sheet = sheet, sw = info.sw, sh = info.sh })
end

-- hoja de huellas
local GAP = 4
local COLS = math.min(4, #cells)
local ROWS = math.ceil(#cells / COLS)
local SW = COLS * (FW + GAP) - GAP
local SH = ROWS * (FH + GAP) - GAP
local big = buffer.create(SW * SH * 3)
buffer.fill(big, 0, 17)
for i, cell in ipairs(cells) do
	local idx = i - 1
	local ox = (idx % COLS) * (FW + GAP)
	local oy = math.floor(idx / COLS) * (FH + GAP)
	for y = 0, FH - 1 do
		buffer.copy(big, ((oy + y) * SW + ox) * 3, cell.sheet, y * FW * 3, FW * 3)
	end
end
local outPng = "tools/ver/salida/huellas_" .. R.name .. ".png"
Raster.writePng(outPng, big, SW, SH)
print("huellas: " .. outPng)

local errors = {}
local MIN_DIST = 0.28
for i = 2, #fps do
	local d = Raster.distance(fps[i - 1], fps[i])
	print(string.format("  %s → %s  dist=%.3f", fps[i - 1].id, fps[i].id, d))
	if d < MIN_DIST then
		table.insert(errors, string.format(
			"secciones '%s' y '%s' se ven casi iguales (dist %.3f < %.2f). Cambia suelo/paleta/cámara/vida",
			fps[i - 1].id,
			fps[i].id,
			d,
			MIN_DIST
		))
	end
end

for _, e in ipairs(errors) do
	print("✗ " .. e)
end
fs.writeFile(
	"tools/ver/salida/ojo_huellas_" .. R.name .. ".json",
	serde.encode("json", { name = R.name, min = MIN_DIST, fingerprints = fps, errors = errors })
)
if #errors > 0 then
	print("OJO: RECHAZA huellas")
	process.exit(1)
end
print("OJO: OK (huellas distintas entre secciones)")
