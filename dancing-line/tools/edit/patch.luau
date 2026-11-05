-- patch.luau <archivo de parches>
-- Formato (uno o varios bloques):
-- @@@ ruta/al/archivo
-- <<<
-- texto viejo (exacto, debe aparecer UNA sola vez)
-- ===
-- texto nuevo
-- >>>
-- Escribe en el sitio (fs.writeFile), sin archivos temporales (no tumba a Rojo).
local fs = require("@lune/fs")
local process = require("@lune/process")

local spec = fs.readFile(process.args[1])
spec = string.gsub(spec, "\r\n", "\n")
local files = {}
local order = {}
local pos = 1
while true do
	local s, e, path = string.find(spec, "@@@ ([^\n]+)\n<<<\n", pos)
	if not s then
		break
	end
	local midS, midE = string.find(spec, "\n===\n", e + 1, true)
	assert(midS, "falta === tras " .. path)
	-- reemplazo vacío: "===" seguido directamente de ">>>"
	local endS, endE
	if string.sub(spec, midE + 1, midE + 3) == ">>>" then
		endS, endE = midE, midE + 3
	else
		endS, endE = string.find(spec, "\n>>>", midE + 1, true)
	end
	assert(endS, "falta >>> tras " .. path)
	local old = string.sub(spec, e + 1, midS - 1)
	local new = string.sub(spec, midE + 1, endS - 1)
	if not files[path] then
		files[path] = {}
		table.insert(order, path)
	end
	table.insert(files[path], { old, new })
	pos = endE + 1
end
for _, path in ipairs(order) do
	local src = fs.readFile(path)
	local crlf = string.find(src, "\r\n", 1, true) ~= nil
	if crlf then
		src = string.gsub(src, "\r\n", "\n")
	end
	for i, pair in ipairs(files[path]) do
		local old, new = pair[1], pair[2]
		local a, b = string.find(src, old, 1, true)
		assert(a, string.format("%s: bloque %d no encontrado:\n%s", path, i, string.sub(old, 1, 200)))
		assert(not string.find(src, old, b + 1, true), string.format("%s: bloque %d aparece mas de una vez", path, i))
		src = string.sub(src, 1, a - 1) .. new .. string.sub(src, b + 1)
	end
	if crlf then
		src = string.gsub(src, "\n", "\r\n")
	end
	fs.writeFile(path, src)
	print("ok " .. path)
end
