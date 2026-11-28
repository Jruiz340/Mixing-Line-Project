--[[
	Escribe Minijuegos/Orquesta/SonidosHojasOrquesta.luau (28/11/2026): cada sonido
	de la Orquesta del Granero (juego, Maese Fuelle, Remigio Pajares y Lula Clavijas)
	como "rbxassetid://<hoja>|<inicio>|<duración>", igual que
	Animales/Sonidos/SonidosHojas (SonidosCore lo toca con PlaybackRegion).

	Lee assets/minijuegos/4-orquesta/_hojas/indice.json (de tools/audio/hojas.luau)
	y _hojas/ids.json (el id de Roblox de cada hoja, tras subirlas).

	lune run tools/minijuegos/hojas_orquesta.luau
]]
local fs = require("@lune/fs")
local serde = require("@lune/serde")

local H = "assets/minijuegos/4-orquesta/_hojas/"
local indice = serde.decode("json", fs.readFile(H .. "indice.json"))
local ids = serde.decode("json", fs.readFile(H .. "ids.json"))

local filas = {}
local n, hojas = 0, 0
local nombres = {}
for nombre in indice.hojas do
	table.insert(nombres, nombre)
end
table.sort(nombres)
for _, nombre in nombres do
	local id = assert(ids[nombre], "falta el id de la hoja " .. nombre)
	hojas += 1
	local claves = {}
	for k in indice.hojas[nombre].archivos do
		table.insert(claves, k)
	end
	table.sort(claves)
	for _, k in claves do
		local a = indice.hojas[nombre].archivos[k]
		table.insert(filas, string.format('\t["%s"] = "rbxassetid://%s|%.4f|%.4f",', k, id, a.ini, a.dur))
		n += 1
	end
end

local out = {
	"-- GENERADO por tools/minijuegos/hojas_orquesta.luau: no editar a mano.",
	"-- Los sonidos de la Orquesta del Granero, en hojas de audio subidas:",
	'-- "rbxassetid://<hoja>|<inicio s>|<duración s>". SonidosCore lo toca con PlaybackRegion.',
	string.format("-- %d sonidos en %d hojas.", n, hojas),
	"return {",
}
for _, f in filas do
	table.insert(out, f)
end
table.insert(out, "}")
table.insert(out, "")
fs.writeFile("src/ReplicatedStorage/DancingLine/Minijuegos/Orquesta/SonidosHojasOrquesta.luau", table.concat(out, "\n"))
print(string.format("%d sonidos en %d hojas", n, hojas))
