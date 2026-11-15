--[[
	Pistas — los siete planetas de la Gran Mezcla y sus guardianes
	(14/11/2026, PLAN_MUNDOS_Y_GUARDIANES.md; aprobado por el dueño).

	Cada Pista toca una parte de la canción y tiene cuatro guardianes, que
	son skins de la tienda: un Mayor (el jefe de su nivel del Guardián) y
	tres Menores (uno por nivel). El Silencio los enmudeció: en la tienda
	salen en SILUETA GRIS hasta que los liberas.

	  - Un Menor se libera al completar el nivel de su Pista que le toca
	    (el 1.º libera al 1.º, etc.).
	  - El Mayor, al completar el nivel del Guardián (`boss`).
	  - Los del Núcleo, en el final (aún no existe: siguen enmudecidos).
	  - Los del Campamento (Morita, la Pareja de Gala) no son guardianes:
	    siempre a la venta.

	Solo datos y reglas puras: lo usan la tienda (cliente) y el servidor
	(Skins.buy). Los niveles van por su id (el nombre del módulo de Levels).
]]

local Pistas = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

-- En el orden en que se juegan. `zones`: las zonas del lobby que son suyas
-- (Lobby.BIOMES). `levels`: sus niveles 1-3 (los que aún no existen,
-- faltan); `boss`: el nivel del Guardián.
Pistas.LIST = {
	{
		id = "primavera", n = 1, name = "La Primavera", part = "la Melodía", color = rgb(104, 172, 92),
		zones = { "granja" },
		mayor = "colibri_esmeralda", menores = { "flor_cerezo", "oso_explorador", "bellota_surfista" },
		levels = { "PrimeraLuz" }, boss = nil,
	},
	{
		id = "desierto", n = 2, name = "El Desierto", part = "el Ritmo", color = rgb(222, 160, 74),
		zones = { "desierto", "oeste", "sabana" },
		mayor = "t_rex", menores = { "chiva_patinadora", "abuelo_obrero", "robot_monociclo" },
		levels = { "EscenaCaravana", "Persecucion", "Tormenta" }, boss = "RutaDeAmbar",
	},
	{
		id = "invierno", n = 3, name = "El Invierno", part = "la Armonía", color = rgb(110, 160, 220),
		zones = { "invierno" },
		mayor = "oso_polar", menores = { "zorro_artico", "pinguino_tobogan", "copo_nieve" },
		levels = { "SendaDeEscarcha" }, boss = nil,
	},
	{
		id = "volcan", n = 4, name = "El Volcán", part = "los Graves", color = rgb(204, 72, 52),
		zones = {},
		mayor = "fenix", menores = { "dragon_bebe", "rey_slime", "geoda_amatista" },
		levels = { "LaFragua" }, boss = nil,
	},
	{
		id = "selva", n = 5, name = "La Selva", part = "el Timbre", color = rgb(58, 170, 160),
		zones = { "selva", "bambu" },
		mayor = "tucan", menores = { "ajolote", "chiguiro_zen", "rana_saltarina" },
		levels = {}, boss = nil,
	},
	{
		id = "bosque", n = 6, name = "El Bosque de Otoño", part = "el Eco", color = rgb(150, 104, 170),
		zones = { "otono" },
		mayor = "grimorio_arcano", menores = { "fantasmita", "seta_luminosa", "gato_raton" },
		levels = {}, boss = nil,
	},
	{
		id = "orbita", n = 7, name = "La Órbita", part = "el Tempo", color = rgb(190, 196, 210),
		zones = {},
		mayor = "astronauta", menores = { "platillo_volador", "cohete_retro", "sonda_satelite" },
		levels = {}, boss = nil,
	},
}

-- El centro: la Mesa Mayor. Sus seis guardianes eran piezas vivas de la
-- Mesa; se liberan en el final (con Coda).
Pistas.NUCLEO = {
	id = "nucleo", name = "El Núcleo", part = "el Pulso", color = rgb(232, 200, 120),
	guardians = { "giroscopio", "teseracto", "helice_adn", "galaxia_espiral", "ecualizador", "nucleo_atomico" },
}

-- La familia del Campamento: no son guardianes, siempre a la venta.
Pistas.CAMP = { "morita", "pareja_gala" }

local byId = {}
local guardian = {}
for _, p in ipairs(Pistas.LIST) do
	byId[p.id] = p
	guardian[p.mayor] = { pista = p, role = "mayor" }
	for k, id in ipairs(p.menores) do
		guardian[id] = { pista = p, role = "menor", index = k }
	end
end
byId.nucleo = Pistas.NUCLEO
for k, id in ipairs(Pistas.NUCLEO.guardians) do
	guardian[id] = { pista = Pistas.NUCLEO, role = "nucleo", index = k }
end

function Pistas.byId(id)
	return byId[id]
end

-- { pista, role = "mayor" | "menor" | "nucleo", index } o nil si la skin no
-- es de un guardián.
function Pistas.guardianOf(skinId)
	return guardian[skinId]
end

-- Si el nivel está completado en el progreso guardado.
function Pistas.done(progress, levelId)
	if typeof(progress) ~= "table" or typeof(levelId) ~= "string" then
		return false
	end
	local entry = progress[levelId]
	return entry == true or (typeof(entry) == "table" and entry.done == true)
end

-- Los guardianes liberados: { [skinId] = true }.
function Pistas.freed(progress)
	local out = {}
	for _, p in ipairs(Pistas.LIST) do
		for k, id in ipairs(p.menores) do
			if Pistas.done(progress, p.levels[k]) then
				out[id] = true
			end
		end
		if Pistas.done(progress, p.boss) then
			out[p.mayor] = true
		end
	end
	return out
end

-- Si una skin está enmudecida para este jugador (guardián sin liberar).
-- `freed`: lo de Pistas.freed (si falta, se toma como nada liberado).
function Pistas.locked(skinId, freed)
	return guardian[skinId] ~= nil and not (freed and freed[skinId])
end

--[[
	ABRIR PISTAS (14/11/2026, fase H4; el dueño: "completar abre la
	siguiente, el perfecto da lo extra", y el Fast Pass adelanta sin dar
	ventaja). La Primavera siempre está abierta; las demás, al COMPLETAR
	todos los niveles de la anterior (sus niveles y el del Guardián), o
	compradas: con notas (Pistas.NOTES_PRICE) o con el Fast Pass (Robux).
	Comprar una Pista solo deja JUGAR sus niveles: los guardianes, los
	récords y el perfecto se siguen ganando jugando.

	Lo comprado se guarda en progress._pistas = { bought = { [id] = true },
	pass = { [id] = true }, all = true|nil, receipts = { [compra] = true } }.
]]
Pistas.NOTES_PRICE = 4000

-- Los niveles de una Pista, en orden (sus niveles y luego el del Guardián).
function Pistas.levelsOf(p)
	local out = table.clone(p.levels or {})
	if p.boss then
		table.insert(out, p.boss)
	end
	return out
end

-- La Pista de un nivel (o nil si no es de ninguna: comunidad, pruebas…).
function Pistas.pistaOfLevel(levelId)
	for _, p in ipairs(Pistas.LIST) do
		if table.find(Pistas.levelsOf(p), levelId) then
			return p
		end
	end
	return nil
end

-- Si ya tiene niveles (si no, sale "Próximamente").
function Pistas.ready(p)
	return p ~= nil and #Pistas.levelsOf(p) > 0
end

-- Si están completados todos sus niveles.
function Pistas.complete(progress, p)
	if not Pistas.ready(p) then
		return false
	end
	for _, id in ipairs(Pistas.levelsOf(p)) do
		if not Pistas.done(progress, id) then
			return false
		end
	end
	return true
end

local function record(progress)
	local r = typeof(progress) == "table" and progress._pistas
	return typeof(r) == "table" and r or nil
end

-- Si la abrió pagando (notas o Fast Pass).
function Pistas.owned(progress, id)
	local r = record(progress)
	if not r then
		return false
	end
	return r.all == true or (typeof(r.bought) == "table" and r.bought[id] == true) or (typeof(r.pass) == "table" and r.pass[id] == true)
end

-- Si se puede jugar. Devuelve también por qué no (para la pantalla).
function Pistas.open(progress, id)
	local p = byId[id]
	if not p or p == Pistas.NUCLEO then
		return false, "Se abre al final de la historia"
	end
	if p.n == 1 or Pistas.owned(progress, id) then
		return true
	end
	local prev = Pistas.LIST[p.n - 1]
	if Pistas.complete(progress, prev) then
		return true
	end
	return false, "Completa " .. prev.name .. " para abrirla"
end

-- La primera Pista con niveles que aún está cerrada (la del Fast Pass).
function Pistas.nextLocked(progress)
	for _, p in ipairs(Pistas.LIST) do
		if Pistas.ready(p) and not Pistas.open(progress, p.id) then
			return p
		end
	end
	return nil
end

--[[
	Comprarla con notas: devuelve el registro nuevo (_pistas) y las notas
	que quedan, o nil y el porqué. No toca lo que recibe.
]]
function Pistas.buy(progress, id, notas)
	local p = byId[id]
	if not p or p == Pistas.NUCLEO then
		return nil, "no existe"
	end
	if not Pistas.ready(p) then
		return nil, "Aún no tiene niveles"
	end
	if Pistas.open(progress, id) then
		return nil, "Ya está abierta"
	end
	if (notas or 0) < Pistas.NOTES_PRICE then
		return nil, "te faltan notas"
	end
	local r = record(progress) or {}
	local out = table.clone(r)
	out.bought = table.clone(typeof(r.bought) == "table" and r.bought or {})
	out.bought[id] = true
	return out, notas - Pistas.NOTES_PRICE
end

--[[
	El Fast Pass (Robux): "siguiente" abre la primera Pista cerrada; "todas"
	las abre todas. `receipt` evita darlo dos veces (reintentos de Roblox).
	Devuelve el registro nuevo, o nil si ya estaba dado o no hay nada que abrir.
]]
function Pistas.grantPass(progress, kind, receipt)
	local r = record(progress) or {}
	if typeof(r.receipts) == "table" and r.receipts[receipt] then
		return nil
	end
	local out = table.clone(r)
	out.receipts = table.clone(typeof(r.receipts) == "table" and r.receipts or {})
	out.receipts[receipt] = true
	if kind == "todas" then
		out.all = true
	else
		local p = Pistas.nextLocked(progress)
		if not p then
			return nil
		end
		out.pass = table.clone(typeof(r.pass) == "table" and r.pass or {})
		out.pass[p.id] = true
	end
	return out
end

-- Lo que dice la tienda de un guardián enmudecido: { title, how }.
function Pistas.lockText(skinId)
	local g = guardian[skinId]
	if not g then
		return nil
	end
	local p = g.pista
	local title = "Enmudecido en " .. p.name
	if g.role == "mayor" then
		return { title = title, how = "Guardián Mayor de " .. p.name .. ": libéralo venciéndolo en su nivel del Guardián." }
	elseif g.role == "menor" then
		return { title = title, how = "Libéralo completando el nivel " .. g.index .. " de " .. p.name .. "." }
	end
	return { title = title, how = "Guarda la Mesa Mayor: despertará al final de la historia." }
end

return Pistas
