-- splice.luau <spec>
-- spec: linea 1 = ruta; linea 2 = marcador de inicio; linea 3 = marcador de fin
-- (\n y \t se escriben asi); luego una linea "----" y el texto nuevo.
-- Reemplaza desde el inicio del marcador 1 hasta JUSTO ANTES del marcador 2.
local fs = require("@lune/fs")
local process = require("@lune/process")
local spec = string.gsub(fs.readFile(process.args[1]), "\r\n", "\n")
local path, m1, m2, rest = string.match(spec, "^([^\n]+)\n([^\n]+)\n([^\n]+)\n%-%-%-%-\n(.*)$")
assert(path, "spec mal formado")
local function un(s)
	return (string.gsub(string.gsub(s, "\\n", "\n"), "\\t", "\t"))
end
m1, m2 = un(m1), un(m2)
local src = fs.readFile(path)
local crlf = string.find(src, "\r\n", 1, true) ~= nil
src = string.gsub(src, "\r\n", "\n")
local a = string.find(src, m1, 1, true)
assert(a, "inicio no encontrado")
assert(not string.find(src, m1, a + 1, true), "inicio repetido")
local b = string.find(src, m2, a + 1, true)
assert(b, "fin no encontrado")
src = string.sub(src, 1, a - 1) .. rest .. string.sub(src, b)
if crlf then
	src = string.gsub(src, "\n", "\r\n")
end
fs.writeFile(path, src)
print("ok " .. path)
