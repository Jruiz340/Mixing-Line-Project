--[[
	CLAUDE CHECK — un solo veredicto PASS/FAIL (11/11/2026).

	Encadena: protege_src → puerta → score.
	Imprime al final una línea clara. Exit 0 = PASS, 1 = FAIL.

	Uso, desde dancing-line:
	  lune run tools/levels/arquitecto/claude_check.luau guiones/Claroscuro.json
]]

local process = require("@lune/process")
local fs = require("@lune/fs")

local guion = process.args[1]
if not guion or guion == "" then
	print("Uso: lune run tools/levels/arquitecto/claude_check.luau guiones/<Nombre>.json")
	print("FAIL")
	process.exit(2)
end

local function run(label, args)
	print("")
	print("—— " .. label .. " ——")
	local r = process.exec("lune", args)
	if r.stdout and #r.stdout > 0 then
		print(r.stdout)
	end
	if r.stderr and #r.stderr > 0 then
		print(r.stderr)
	end
	return r.ok == true
end

print("=== CLAUDE CHECK ===")
print("Guion: " .. guion)

local okProt = run("protege_src", { "run", "tools/levels/arquitecto/protege_src.luau" })
local okPuerta = run("puerta", { "run", "tools/levels/arquitecto/0_puerta.luau", guion })
local okScore = run("score", { "run", "tools/levels/arquitecto/6_score.luau", guion })

local pass = okProt and okPuerta and okScore

-- Resumen score si existe
local idMatch = string.match(guion, "([%w_]+)%.json$")
if idMatch then
	-- id real del guion puede diferir del nombre de archivo; leer ojo_total más reciente
	local best
	if fs.isDir("tools/ver/salida") then
		for _, name in ipairs(fs.readDir("tools/ver/salida")) do
			if string.find(name, "^ojo_total_.*%.json$") then
				local p = "tools/ver/salida/" .. name
				-- prefer exact if we can load guion id via puerta output; fallback any
				best = p
			end
		end
	end
	-- better: load guion id
	local ok, Lib = pcall(require, "./lib")
	if ok then
		local okG, g = pcall(function()
			return Lib.loadGuion(guion)
		end)
		if okG and g and g.id then
			local p = "tools/ver/salida/ojo_total_" .. g.id .. ".json"
			if fs.isFile(p) then
				best = p
			end
		end
	end
	if best and fs.isFile(best) then
		local serde = require("@lune/serde")
		local j = serde.decode("json", fs.readFile(best))
		print("")
		print(string.format("Score: %.1f / 100 (ok=%s)  [%s]", j.score or -1, tostring(j.ok), best))
	end
end

print("")
if pass then
	print("PASS — puedes enseñar la tira (aún sin tocar src/ ni promover)")
	process.exit(0)
else
	print("FAIL — no enseñar / no promover. Arregla puerta o score y vuelve a correr.")
	process.exit(1)
end
