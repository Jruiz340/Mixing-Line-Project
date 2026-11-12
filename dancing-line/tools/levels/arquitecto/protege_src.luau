--[[
	PROTEGE SRC — detecta borradores del arquitecto que podrían pisar Levels.

	No modifica nada. Exit 1 solo si un borrador en arquitecto/borradores/
	hace L.write sin out → tools/ver/salida.

	Uso, desde dancing-line:
	  lune run tools/levels/arquitecto/protege_src.luau
]]

local fs = require("@lune/fs")
local process = require("@lune/process")

local function listLuau(dir, acc)
	if not fs.isDir(dir) then
		return
	end
	for _, name in ipairs(fs.readDir(dir)) do
		local path = dir .. "/" .. name
		if fs.isDir(path) then
			listLuau(path, acc)
		elseif string.find(name, "%.luau$") then
			table.insert(acc, path)
		end
	end
end

local files = {}
listLuau("tools/levels/arquitecto", files)
listLuau("tools/ver/banco", files)

local errors, avisos = {}, {}

for _, path in ipairs(files) do
	local src = fs.readFile(path)
	local hasWrite = string.find(src, "L%.write%s*%(") ~= nil
	if hasWrite then
		local hasOutSalida = string.find(src, "tools/ver/salida") ~= nil
		if string.find(path, "arquitecto/borradores/") then
			if hasOutSalida then
				-- ok
			else
				table.insert(errors, path .. " — BORRADOR con L.write sin out a tools/ver/salida")
			end
		elseif string.find(path, "ver/banco/") and not hasOutSalida then
			table.insert(avisos, path .. " — banco sin salida explícita (revisar)")
		end
	end
end

-- Cuadernos oficiales (aviso informativo)
for _, name in ipairs({ "PrimeraLuz.luau", "RutaDeAmbar.luau", "SendaDeEscarcha.luau", "LaFragua.luau" }) do
	local path = "tools/levels/" .. name
	if fs.isFile(path) then
		table.insert(avisos, path .. " — cuaderno OFICIAL (escribe Levels a propósito; no lo toques sin pedido)")
	end
end

local gitOk, gitOut = pcall(function()
	return process.exec("git", {
		"status",
		"--short",
		"--",
		"src/ReplicatedStorage/DancingLine/Levels",
		"dancing-line/src/ReplicatedStorage/DancingLine/Levels",
	})
end)
if gitOk and gitOut and gitOut.ok and type(gitOut.stdout) == "string" then
	local s = string.gsub(gitOut.stdout, "%s+$", "")
	if #s > 0 then
		table.insert(avisos, "git: cambios en Levels/\n" .. s)
	end
end

print("=== PROTEGE SRC ===")
print(string.format("Revisados %d archivos (arquitecto + banco)", #files))

for _, a in ipairs(avisos) do
	print("! " .. a)
end
for _, e in ipairs(errors) do
	print("✗ " .. e)
end

if #errors > 0 then
	print("PELIGRO: corrige los borradores antes de generar")
	process.exit(1)
end

print("OK: borradores del arquitecto no apuntan a src/.../Levels/")
print("Recuerda: sin 'promover' del dueño, no escribas Levels.")
