--[[
	PUERTA — un solo comando para saber si Claude puede enseñar algo.

	1) Valida el guion.
	2) Si existe tools/ver/salida/<Id>.luau, corre el linter de composición.
	3) Avisa si falta tira PNG.
	4) Exit 0 solo si no hay errores.

	Uso, desde dancing-line:
	  lune run tools/levels/arquitecto/0_puerta.luau guiones/Claroscuro.json
	  lune run tools/levels/arquitecto/0_puerta.luau guiones/_ejemplo_caravana.json
]]

local fs = require("@lune/fs")
local process = require("@lune/process")
local Lib = require("./lib")

local path = process.args[1]
if not path or path == "" then
	print("Uso: lune run tools/levels/arquitecto/0_puerta.luau guiones/<Nombre>.json")
	process.exit(2)
end

local g, resolved = Lib.loadGuion(path)
print("=== PUERTA ===")
print("Guion: " .. resolved)

local report = Lib.validate(g)
local okGuion = Lib.printReport(report, "1 · Guion")

local id = g.id or "?"
local salida = "tools/ver/salida/" .. id .. ".luau"
local tira = "tools/ver/salida/tira_" .. id .. ".png"
local fail = not okGuion

if fs.isFile(salida) then
	print("")
	print("Salida: " .. salida)
	-- Reusa la lógica del linter sin duplicar todo: spawn interno vía require
	-- Ejecutamos validación extra de Anim contando en el archivo.
	local luau = require("@lune/luau")
	local okLoad, level = pcall(function()
		return luau.load(fs.readFile(salida), { debugName = salida })()
	end)
	if not okLoad then
		print("✗ no carga la salida: " .. tostring(level))
		fail = true
	else
		local objects = (level.scene and level.scene.objects) or {}
		local nAnim, nFloor, mx = 0, 0, 0
		for _, o in ipairs(objects) do
			local a = o.a or {}
			if a.Anim then
				nAnim += 1
			end
			if a.Floor and o.s then
				nFloor += 1
				local w = math.min(o.s[1] or 0, o.s[3] or 0)
				if w > mx and w < 80 then
					mx = w
				end
			end
		end
		print(string.format("  objetos=%d  Anim=%d  Floor=%d  FloorMáx=%.1f", #objects, nAnim, nFloor, mx))
		if nAnim < 8 then
			print("✗ casi sin animación — usa Vida / ANIMACIONES.md")
			fail = true
		end
		local escala = g.escala or "winter"
		if (escala == "winter" or escala == "banco") and mx > Lib.WINTER.mesaWidthMax + 2 then
			print(string.format("✗ Floor máx %.1f rompe escala %s", mx, escala))
			fail = true
		end
		-- Firmas de suelo del guion otra vez (rápido)
		if type(g.secciones) == "table" then
			for i = 2, #g.secciones do
				if Lib.floorSignature(g.secciones[i]) == Lib.floorSignature(g.secciones[i - 1]) then
					print("✗ suelos iguales en secciones " .. (i - 1) .. " y " .. i)
					fail = true
				end
			end
		end
	end
else
	print("")
	print("! Sin salida aún (" .. salida .. "). Tras plantilla+generar, vuelve a correr la puerta.")
end

print("")
if fs.isFile(tira) then
	print("Tira: " .. tira .. " (OK existe)")
	-- Ojo automático (juicio de celdas)
	local ojo = process.exec("lune", { "run", "tools/ver/ojo.luau", "juicio", tira })
	if ojo.stdout and #ojo.stdout > 0 then
		print(ojo.stdout)
	end
	if ojo.stderr and #ojo.stderr > 0 then
		print(ojo.stderr)
	end
	if not ojo.ok then
		print("✗ el OJO rechazó la tira")
		fail = true
	end
else
	print("! Falta tira: lune run tools/ver/tira.luau " .. salida)
	print("  (aviso, no bloquea si aún no generaste; bloquea enseñar al dueño)")
end

print("")
if fail then
	print("PUERTA: CERRADA — no enseñar / no promover")
	process.exit(1)
else
	if fs.isFile(salida) and fs.isFile(tira) then
		print("PUERTA: ABIERTA — puedes enseñar la tira (sigue sin tocar src/)")
		print("  Extra (recomendado):")
		print("    lune run tools/ver/movimiento.luau " .. salida .. " 40")
		print("    lune run tools/ver/ojo.luau huellas " .. path .. " " .. salida)
	elseif fs.isFile(salida) then
		print("PUERTA: MEDIA — guion+salida OK; genera la tira antes de enseñar")
	else
		print("PUERTA: GUION OK — sigue con plantilla → generar → tira → puerta otra vez")
	end
end
