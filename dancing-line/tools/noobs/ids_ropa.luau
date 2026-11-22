--[[
	Rellena T.IDS de Animales/RopaNoobTrajes.luau con las plantillas subidas
	(22/11/2026): lee assets/noobs/todos_ids.txt ("zona_n_camisa id" por línea;
	lo arma la huella md5 de cada imagen: las iguales comparten número).
	Orden: generar.luau -> ropa_json.luau -> ropa.ps1 -> subir -> este.
]]
local fs = require("@lune/fs")
local ids = {}
for linea in string.gmatch(fs.readFile("assets/noobs/todos_ids.txt"), "[^\r\n]+") do
	local nombre, id = linea:match("^(%S+)%s+(%d+)$")
	if nombre then
		ids[nombre] = "rbxassetid://" .. id
	end
end
local f = "src/ReplicatedStorage/DancingLine/Animales/RopaNoobTrajes.luau"
local s = fs.readFile(f)
local L = { "T.IDS = {" }
for _, zona in { "granja", "otono", "bambu", "selva", "oeste", "desierto", "sabana", "invierno" } do
	table.insert(L, "\t" .. zona .. " = {")
	for n = 1, 20 do
		local c, p = ids[zona .. "_" .. n .. "_camisa"], ids[zona .. "_" .. n .. "_pantalon"]
		assert(c and p, "falta " .. zona .. " " .. n)
		table.insert(L, string.format('\t\t{ shirt = "%s", pants = "%s" },', c, p))
	end
	table.insert(L, "\t},")
end
table.insert(L, "}")
local a, b = s:find("T.IDS = {}", 1, true)
assert(a, "sin T.IDS")
s = s:sub(1, a - 1) .. table.concat(L, "\n") .. s:sub(b + 1)
fs.writeFile(f, s)
print("ids: 160 trajes")
