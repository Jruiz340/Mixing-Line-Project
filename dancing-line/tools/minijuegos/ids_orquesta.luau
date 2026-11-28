--[[
	Escribe Minijuegos/Orquesta/IdsOrquesta.luau (28/11/2026): los rbxassetid de las
	imágenes de la Orquesta del Granero (pantalla y efectos) y cómo se estira cada
	pieza (SliceCenter @2x del png_index de la UI).

	lune run tools/minijuegos/ids_orquesta.luau <ids.json>
	ids.json: { "nombre_de_archivo_sin_png": "rbxassetid://...", ... } (los de
	efectos con el prefijo "vfx_").
]]
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local process = require("@lune/process")

local BASE = "assets/minijuegos/4-orquesta/"
local ESCALA = { panel_atril = 1024 / 1060 }
local ids = serde.decode("json", fs.readFile(process.args[1]))
local indice = serde.decode("json", fs.readFile(BASE .. "ui/png_index.json"))

local nombres = {}
for k in ids do
	table.insert(nombres, k)
end
table.sort(nombres)

local out = {
	"-- GENERADO por tools/minijuegos/ids_orquesta.luau: no editar a mano.",
	"-- Las imágenes de la Orquesta del Granero subidas a Roblox (UI y efectos).",
	"local I = {}",
	"I.ui = {",
}
for _, k in nombres do
	if k:sub(1, 4) ~= "vfx_" then
		table.insert(out, string.format('\t%s = "%s",', k, ids[k]))
	end
end
table.insert(out, "}")
table.insert(out, "I.vfx = {")
for _, k in nombres do
	if k:sub(1, 4) == "vfx_" then
		table.insert(out, string.format('\t%s = "%s",', k:sub(5), ids[k]))
	end
end
table.insert(out, "}")
table.insert(out, "-- 9-slice: SliceCenter en px del PNG @2x (los que no salen, Fit)")
table.insert(out, "I.slice = {")
local claves = {}
for k in indice do
	table.insert(claves, k)
end
table.sort(claves)
for _, k in claves do
	local d = indice[k]
	if d.ScaleType == "Slice" and d.SliceCenter then
		-- (panel_atril medía 1060 de ancho: se subió a 1024, y su corte va a escala)
		local e = ESCALA[k] or 1
		local s = { math.round(d.SliceCenter[1] * e), math.round(d.SliceCenter[2] * e), math.round(d.SliceCenter[3] * e), math.round(d.SliceCenter[4] * e) }
		table.insert(out, string.format("\t%s = { %d, %d, %d, %d },", k, s[1], s[2], s[3], s[4]))
	end
end
table.insert(out, "}")
table.insert(out, "return I")
fs.writeFile("src/ReplicatedStorage/DancingLine/Minijuegos/Orquesta/IdsOrquesta.luau", table.concat(out, "\n") .. "\n")
print("IdsOrquesta:", #nombres, "imágenes")
