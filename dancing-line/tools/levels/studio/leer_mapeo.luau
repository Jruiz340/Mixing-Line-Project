--[[
	LEER UN MAPEO DEL DUEÑO (pegar en execute_luau del MCP de Studio, modo
	edición; hace falta "Enable Studio Access to API Services"). Los guarda
	MapTool (el botón "Mapear" del dueño, en el juego) en el DataStore
	MixingLine_Mapeos_v1. Sin CLAVE, lista los que hay; con CLAVE, devuelve
	el texto (JSON) del mapeo: guardarlo en tools/levels/mapeos/<clave>.json
	y hacer el nivel con Kit.loadMap + Kit.tapsFromSeconds (ver MANUAL).
]]
local CLAVE = nil -- p. ej. "Nivel_4_-_Desierto"
local store = game:GetService("DataStoreService"):GetDataStore("MixingLine_Mapeos_v1")
if not CLAVE then
	local list = store:GetAsync("_lista") or {}
	local out = {}
	for _, it in ipairs(list) do
		table.insert(out, string.format("%s  (%s, %d giros, %s)", it.key, it.name or "?", it.taps or 0, os.date("%d/%m %H:%M", it.savedAt or 0)))
	end
	return #out > 0 and table.concat(out, "\n") or "no hay mapeos"
end
return store:GetAsync(CLAVE)
