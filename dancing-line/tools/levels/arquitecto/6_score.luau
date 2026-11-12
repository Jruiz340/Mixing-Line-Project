--[[
	SCORE ÚNICO 0–100 (11/11/2026).

	Suma guion + salida (anim/escala) + juicio de tira + movimiento + huellas.
	Escribe tools/ver/salida/ojo_total_<Id>.json
	Exit 1 si score < 70 (o sin guion válido).

	Uso, desde dancing-line:
	  lune run tools/levels/arquitecto/6_score.luau guiones/Claroscuro.json
]]

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local serde = require("@lune/serde")
local Lib = require("./lib")

local path = process.args[1]
if not path or path == "" then
	print("Uso: lune run tools/levels/arquitecto/6_score.luau guiones/<Nombre>.json")
	process.exit(2)
end

local g, resolved = Lib.loadGuion(path)
local id = g.id or "X"
local salida = "tools/ver/salida/" .. id .. ".luau"
local tira = "tools/ver/salida/tira_" .. id .. ".png"
local MIN = 70

local parts = {}
local total, maxPts = 0, 0

local function add(name, pts, max, note)
	table.insert(parts, { name = name, pts = pts, max = max, note = note })
	total += pts
	maxPts += max
	print(string.format("  %-14s %5.1f / %4.1f  %s", name, pts, max, note or ""))
end

print("=== SCORE " .. id .. " ===")
print("Guion: " .. resolved)

-- 1) Guion (25)
do
	local max = 25
	local report = Lib.validate(g)
	local pts = max
	if not report.ok then
		pts = math.max(0, max - #report.errors * 5)
	end
	pts = math.max(0, pts - #report.warnings * 1.5)
	local nSec = type(g.secciones) == "table" and #g.secciones or 0
	if nSec >= 6 and nSec <= 8 then
		pts = math.min(max, pts + 2)
	end
	add("guion", math.clamp(pts, 0, max), max, report.ok and "OK" or (#report.errors .. " errores"))
end

-- 2) Salida anim/escala (25)
do
	local max = 25
	if not fs.isFile(salida) then
		add("salida", 0, max, "falta " .. salida)
	else
		local level = luau.load(fs.readFile(salida), { debugName = salida })()
		local objects = (level.scene and level.scene.objects) or {}
		local nAnim, mx = 0, 0
		for _, o in ipairs(objects) do
			local a = o.a or {}
			if a.Anim then
				nAnim += 1
			end
			if a.Floor and o.s then
				local w = math.min(o.s[1] or 0, o.s[3] or 0)
				if w > mx and w < 80 then
					mx = w
				end
			end
		end
		local ratio = #objects > 0 and (nAnim / #objects) or 0
		local pts = 0
		if nAnim >= 8 then
			pts += 10
		end
		if ratio >= 0.08 then
			pts += 8
		elseif ratio >= 0.04 then
			pts += 4
		end
		local escala = g.escala or "winter"
		if (escala == "winter" or escala == "banco") and mx <= Lib.WINTER.mesaWidthMax + 0.1 then
			pts += 7
		elseif mx <= 14 then
			pts += 3
		end
		add("salida", math.clamp(pts, 0, max), max, string.format("Anim=%.0f%% FloorMáx=%.1f", ratio * 100, mx))
	end
end

-- 3) Juicio tira (20) — lee JSON si existe; si no, corre ojo
do
	local max = 20
	local juicioPath = "tools/ver/salida/ojo_juicio.json"
	if fs.isFile(tira) then
		local ojo = process.exec("lune", { "run", "tools/ver/ojo.luau", "juicio", tira })
		if ojo.stdout and #ojo.stdout > 0 then
			-- silencioso en score: solo resultado
		end
		if fs.isFile(juicioPath) then
			local j = serde.decode("json", fs.readFile(juicioPath))
			local pts = max
			pts -= #(j.errors or {}) * 8
			pts -= #(j.warnings or {}) * 2
			local n = j.n or 0
			-- bonus si el juicio pasó
			if ojo.ok then
				pts = math.max(pts, 12)
			else
				pts = math.min(pts, 8)
			end
			add("juicio", math.clamp(pts, 0, max), max, ojo.ok and ("OK celdas=" .. n) or "RECHAZA")
		else
			add("juicio", ojo.ok and 14 or 4, max, ojo.ok and "OK (sin json)" or "RECHAZA")
		end
	else
		add("juicio", 0, max, "falta tira")
	end
end

-- 4) Movimiento (15) — usa JSON si hay; si no, no obliga a regenerar (caro)
do
	local max = 15
	local best, bestPath = nil, nil
	if fs.isDir("tools/ver/salida") then
		for _, name in ipairs(fs.readDir("tools/ver/salida")) do
			if string.find(name, "^mov_" .. id .. "_t%d+%.json$") then
				local p = "tools/ver/salida/" .. name
				local j = serde.decode("json", fs.readFile(p))
				if not best or (j.avg or 0) > (best.avg or 0) then
					best, bestPath = j, p
				end
			end
		end
	end
	if best then
		local avg = best.avg or 0
		local min = best.min or 3.5
		local pts = 0
		if avg >= min then
			pts = 10 + math.clamp((avg - min) / 5 * 5, 0, 5)
		else
			pts = math.clamp(avg / min * 8, 0, 8)
		end
		add("movimiento", math.clamp(pts, 0, max), max, string.format("avg=%.2f (%s)", avg, bestPath))
	else
		add("movimiento", 0, max, "sin mov_*.json — corre movimiento.luau")
	end
end

-- 5) Huellas (15)
do
	local max = 15
	local hp = "tools/ver/salida/ojo_huellas_" .. id .. ".json"
	if fs.isFile(hp) then
		local j = serde.decode("json", fs.readFile(hp))
		local pts = max - #(j.errors or {}) * 5
		add("huellas", math.clamp(pts, 0, max), max, #(j.errors or {}) == 0 and "OK" or "con errores")
	else
		add("huellas", 0, max, "sin ojo_huellas — corre ojo.luau huellas")
	end
end

local score = maxPts > 0 and (total / maxPts * 100) or 0
score = math.floor(score * 10 + 0.5) / 10
print("")
print(string.format("TOTAL: %.1f / 100  (mínimo para enseñar/promover: %d)", score, MIN))

local out = {
	id = id,
	guion = resolved,
	score = score,
	min = MIN,
	ok = score >= MIN,
	parts = parts,
	when = os.time(),
}
local outPath = "tools/ver/salida/ojo_total_" .. id .. ".json"
fs.writeDir("tools/ver/salida")
fs.writeFile(outPath, serde.encode("json", out))
print("escrito: " .. outPath)

if score < MIN then
	print("SCORE BAJO — no enseñar / no promover")
	process.exit(1)
end
print("SCORE OK")
