--[[
	Pasa las hojas de sonido al juego (18/11/2026).

	Lee assets/sonidos/hojas/indice.json (lo escribe tools/audio/hojas.luau)
	y assets/sonidos/hojas/ids.json (el id de Roblox de cada hoja, tras
	subirlas) y escribe src/.../Animales/Sonidos/SonidosHojas.luau: para cada
	sonido, "rbxassetid://<hoja>|<inicio>|<duración>" (SonidosCore lo toca con
	PlaybackRegion). También copia los módulos del paquete de sonidos
	(assets/sonidos/fuente/codigo/roblox) a esa carpeta, con su tabla IDS
	apuntando a SonidosHojas en vez de a la lista vacía.

	lune run tools/audio/hojas_luau.luau
]]
local fs = require("@lune/fs")
local serde = require("@lune/serde")

local A = "assets/sonidos/"
local DEST = "src/ReplicatedStorage/DancingLine/Animales/Sonidos/"
local indice = serde.decode("json", fs.readFile(A .. "hojas/indice.json"))
local ids = serde.decode("json", fs.readFile(A .. "hojas/ids.json"))

local grupos = { golems = {}, animales = {} }
local nombresHoja = {}
for nombre in indice.hojas do
	table.insert(nombresHoja, nombre)
end
table.sort(nombresHoja)
local cuenta = 0
for _, nombre in nombresHoja do
	local h = indice.hojas[nombre]
	local id = ids[nombre]
	assert(id, "falta el id de la hoja " .. nombre)
	for clave, s in h.archivos do
		local grupo, resto = clave:match("^(%a+)/(.+)$")
		assert(grupos[grupo], "grupo raro: " .. clave)
		grupos[grupo][resto] = string.format("rbxassetid://%.0f|%.4f|%.4f", id, s.ini, s.dur)
		cuenta += 1
	end
end

local out = {
	"-- GENERADO por tools/audio/hojas_luau.luau: no editar a mano.",
	"-- Cada sonido vive en una \"hoja\" (un audio con muchos sonidos seguidos):",
	"-- \"rbxassetid://<hoja>|<inicio s>|<duración s>\". SonidosCore lo toca con PlaybackRegion.",
	"-- " .. cuenta .. " sonidos en " .. #nombresHoja .. " hojas.",
	"return {",
}
for _, g in { "golems", "animales" } do
	table.insert(out, "\t" .. g .. " = {")
	local claves = {}
	for k in grupos[g] do
		table.insert(claves, k)
	end
	table.sort(claves)
	for _, k in claves do
		table.insert(out, string.format('\t\t["%s"] = "%s",', k, grupos[g][k]))
	end
	table.insert(out, "\t},")
end
table.insert(out, "}")
if not fs.isDir(DEST) then
	fs.writeDir(DEST)
end
fs.writeFile(DEST .. "SonidosHojas.luau", table.concat(out, "\n") .. "\n")

-- los módulos del paquete; los configs, con IDS = SonidosHojas
local SRC = A .. "fuente/codigo/roblox/"
local function ids_de(texto: string, grupo: string): string
	local lineas = texto:split("\n")
	local res = {}
	local dentro = false
	for _, l in lineas do
		if not dentro and l:match("^%s*IDS = {%s*$") then
			dentro = true
			table.insert(res, "\t-- (Mixing Line) los ids salen de las hojas subidas: SonidosHojas (tools/audio)")
			table.insert(res, "\tIDS = require(script.Parent.SonidosHojas)." .. grupo .. ",")
		elseif dentro then
			if l:match("^%s*},%s*$") then
				dentro = false
			end
		else
			table.insert(res, l)
		end
	end
	assert(not dentro, "IDS sin cerrar")
	return table.concat(res, "\n")
end
for _, m in { "SonidosCore", "GolemSonidos", "AnimalSonidos", "FasesPasos", "GolemSonidosConfig", "AnimalSonidosConfig" } do
	local destino = DEST .. m .. ".luau"
	if fs.isFile(destino) then
		-- los módulos ya copiados llevan arreglos nuestros (las hojas en
		-- SonidosCore, los volúmenes más bajos del 19/11 en los configs): no
		-- se pisan. Para volver a copiar uno, bórralo antes.
		continue
	end
	local t = fs.readFile(SRC .. m .. ".lua")
	if m == "GolemSonidosConfig" then
		t = ids_de(t, "golems")
	elseif m == "AnimalSonidosConfig" then
		t = ids_de(t, "animales")
	end
	fs.writeFile(destino, t)
end
print(string.format("SonidosHojas: %d sonidos en %d hojas", cuenta, #nombresHoja))
