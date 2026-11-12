--[[
	Arquitecto 1 — VALIDAR GUION (11/11/2026).

	Comprueba el JSON del guion ANTES de escribir un cuaderno.
	No toca src/ ni genera niveles.

	Uso, desde dancing-line:
	  lune run tools/levels/arquitecto/1_validar.luau
	  lune run tools/levels/arquitecto/1_validar.luau guiones/_ejemplo_caravana.json
	  lune run tools/levels/arquitecto/1_validar.luau MiGuion.json

	Salida: código 0 si OK, 1 si hay errores.
]]

local process = require("@lune/process")
local Lib = require("./lib")

local path = Lib.argPath("guiones/_ejemplo_caravana.json")
local g, resolved = Lib.loadGuion(path)
print("Guion: " .. resolved)
local report = Lib.validate(g)
local ok = Lib.printReport(report, "Validar guion")
if ok then
	print("")
	print("Siguiente: lune run tools/levels/arquitecto/2_plantilla.luau " .. path)
end
if not ok then
	process.exit(1)
end
