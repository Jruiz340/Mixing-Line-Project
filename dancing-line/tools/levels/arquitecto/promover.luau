--[[
	PROMOVER — candado para copiar un borrador a Levels oficiales.

	SIN la bandera exacta no hace nada. Además exige:
	  - puerta abierta (0_puerta exit 0)
	  - score >= 70 (6_score), si se puede calcular
	  - tira PNG existente

	Copia SOLO:
	  tools/ver/salida/<Id>.luau
	    → src/ReplicatedStorage/DancingLine/Levels/<Id>.luau

	NO reescribe cuadernos oficiales ni toca otros archivos de src/.

	Uso, desde dancing-line:
	  lune run tools/levels/arquitecto/promover.luau guiones/Claroscuro.json --dueño-dijo-promover
]]

local fs = require("@lune/fs")
local process = require("@lune/process")
local Lib = require("./lib")

local FLAG = "--dueño-dijo-promover"
local guionArg, hasFlag = nil, false
for _, a in ipairs(process.args) do
	if a == FLAG then
		hasFlag = true
	elseif not guionArg and not string.find(a, "^%-%-") then
		guionArg = a
	end
end

if not guionArg then
	print("Uso: lune run tools/levels/arquitecto/promover.luau guiones/<Id>.json " .. FLAG)
	process.exit(2)
end

if not hasFlag then
	print("BLOQUEADO: falta la bandera exacta:")
	print("  " .. FLAG)
	print("Sin eso no se toca src/.../Levels/.")
	process.exit(2)
end

local g, resolved = Lib.loadGuion(guionArg)
local id = g.id
assert(type(id) == "string" and string.match(id, "^[%w_]+$"), "id de guion inválido")

local salida = "tools/ver/salida/" .. id .. ".luau"
local dest = "src/ReplicatedStorage/DancingLine/Levels/" .. id .. ".luau"
local tira = "tools/ver/salida/tira_" .. id .. ".png"

print("=== PROMOVER " .. id .. " ===")
print("Guion: " .. resolved)
print("Origen: " .. salida)
print("Destino: " .. dest)

if not fs.isFile(salida) then
	print("✗ no existe la salida de práctica")
	process.exit(1)
end
if not fs.isFile(tira) then
	print("✗ falta tira — genera antes: lune run tools/ver/tira.luau " .. salida)
	process.exit(1)
end

-- Fixtures de ejemplo: no promover por defecto
if id == "EjemploCaravana" or id == "banco_vida" or id == "copia_winter" or id == "Claroscuro" then
	print("✗ '" .. id .. "' es fixture/práctica del arquitecto, no un nivel para publicar")
	print("  (Si de verdad quieres publicarlo, cambia el id del guion a uno nuevo y regenera.)")
	process.exit(1)
end

print("")
print("· Puerta...")
local puerta = process.exec("lune", { "run", "tools/levels/arquitecto/0_puerta.luau", guionArg })
if puerta.stdout and #puerta.stdout > 0 then
	print(puerta.stdout)
end
if not puerta.ok then
	print("✗ puerta CERRADA — no promociono")
	process.exit(1)
end

print("")
print("· Score...")
local score = process.exec("lune", { "run", "tools/levels/arquitecto/6_score.luau", guionArg })
if score.stdout and #score.stdout > 0 then
	print(score.stdout)
end
if not score.ok then
	print("✗ score < 70 — no promociono")
	process.exit(1)
end

print("")
print("· protege_src...")
local prot = process.exec("lune", { "run", "tools/levels/arquitecto/protege_src.luau" })
if not prot.ok then
	print(prot.stdout or "")
	print("✗ protege_src falló")
	process.exit(1)
end

-- Copia
local body = fs.readFile(salida)
if fs.isFile(dest) then
	local bak = dest .. ".bak_promover"
	fs.writeFile(bak, fs.readFile(dest))
	print("backup: " .. bak)
end
fs.writeFile(dest, body)
print("OK copiado → " .. dest)
print("")
print("Siguiente (humano):")
print("  1. Rojo sync / revisar en Studio (edición, SIN Play)")
print("  2. Si quieres cuaderno oficial: adaptar arquitecto/borradores/" .. id .. ".luau")
print("     a tools/levels/" .. id .. ".luau sin out→salida")
print("  3. Commit solo cuando el dueño lo pida")
