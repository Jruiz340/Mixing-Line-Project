--[[
	Compila TODO el codigo del juego, sin abrir Studio.

	No lo ejecuta: solo le pide a Luau que lo compile. Con eso salen los
	errores que no se ven leyendo (una coma de mas, un `end` que falta) y,
	sobre todo, el limite de Luau de 200 variables locales por funcion, que
	es el que se roza en LineClient y en Interface del editor.

	Uso, desde la carpeta dancing-line:

	    lune run tools/compile

	Sale 0 si todo compila; si no, imprime archivo y error y sale 1.
]]

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")

local CARPETAS = { "src", "plugin", "tools" }

local archivos = {}
local function recorrer(ruta)
	for _, nombre in ipairs(fs.readDir(ruta)) do
		local hijo = ruta .. "/" .. nombre
		if fs.isDir(hijo) then
			recorrer(hijo)
		elseif nombre:match("%.luau$") then
			table.insert(archivos, hijo)
		end
	end
end

for _, carpeta in ipairs(CARPETAS) do
	if fs.isDir(carpeta) then
		recorrer(carpeta)
	end
end
table.sort(archivos)

local fallos = 0
for _, ruta in ipairs(archivos) do
	local ok, err = pcall(function()
		luau.load(fs.readFile(ruta), { debugName = ruta })
	end)
	if not ok then
		fallos += 1
		print("[X] " .. ruta)
		print("    " .. tostring(err):gsub("\n", "\n    "))
	end
end

if fallos == 0 then
	print(string.format("[Compila] %d archivos, todos bien.", #archivos))
else
	print(string.format("[Compila] %d de %d archivos NO compilan.", fallos, #archivos))
	process.exit(1)
end
