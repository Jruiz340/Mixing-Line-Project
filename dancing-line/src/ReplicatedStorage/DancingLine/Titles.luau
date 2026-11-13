--[[
	LOS TITULOS DE JUGADOR (05/10/2026): un texto de colores que flota
	sobre tu cabeza en la plaza (y sale en tu tarjeta). Se llevan de uno en
	uno. Como se consigue cada uno (`how`):
	  free         de todos.
	  notas        se compra con notas (la tienda normal y la Premium).
	  pass         viene con un pase de Robux (Premium.PASSES: vip, pack).
	  fish         sale pescando en el lago, con poca suerte (Minigames).
	  fishCount    por pescar N peces.
	  parkour      por subir la Torre del Ritmo N veces.
	  achievement  por cumplir un logro (Achievements).
	  tutor        por terminar la Academia del Editor (el Profe Noob).
	Las cuentas de prueba (Skins.isTester) los tienen todos.

	El registro, en _titles: { owned = { [id] = true }, equipped = id? }.
	`owned` solo guarda lo comprado o lo que salio pescando; lo demas se
	mira cada vez (si tienes el pase, el logro, las cimas...).
]]

local Titles = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

-- color: el del texto; gradient: varios colores de izquierda a derecha.
Titles.LIST = {
	{ id = "novato", text = "Novato del Ritmo", color = rgb(150, 200, 170), how = "free" },
	{ id = "bailarin", text = "Bailarín", color = rgb(255, 150, 196), how = "notas", price = 400 },
	{ id = "melomano", text = "Melómano ♪", color = rgb(150, 190, 255), how = "notas", price = 900 },
	{ id = "fiestero", text = "Alma de la Fiesta", color = rgb(255, 180, 90), how = "notas", price = 1500 },
	{ id = "estrellaparque", text = "Estrella del Parque", color = rgb(255, 214, 80), how = "notas", price = 2500 },
	{ id = "leyenda", text = "Leyenda del Ritmo", how = "notas", price = 6000,
		gradient = { rgb(255, 120, 170), rgb(255, 214, 90), rgb(120, 220, 200), rgb(140, 160, 255) } },
	{ id = "vip", text = "VIP ★", color = rgb(255, 206, 70), how = "pass", pass = "vip",
		gradient = { rgb(255, 236, 140), rgb(255, 180, 50) } },
	{ id = "superestrella", text = "★ Superestrella ★", how = "pass", pass = "pack",
		gradient = { rgb(200, 150, 255), rgb(255, 150, 210), rgb(120, 210, 255) } },
	{ id = "escalador", text = "Escalador del Ritmo", color = rgb(190, 160, 255), how = "parkour", count = 10 },
	{ id = "pescador", text = "Pescador Legendario 🎣", how = "fish",
		gradient = { rgb(110, 210, 255), rgb(90, 140, 255) } },
	{ id = "reylago", text = "Rey del Lago", color = rgb(120, 210, 230), how = "fishCount", count = 50 },
	{ id = "perfeccionista", text = "Perfeccionista", color = rgb(255, 120, 150), how = "achievement", achievement = "perfecto" },
	{ id = "realeza", text = "Realeza 👑", color = rgb(255, 196, 64), how = "achievement", achievement = "rey" },
	{ id = "arquitecto", text = "Arquitecto 🎓", color = rgb(150, 140, 255), how = "tutor" },
}

local byId = {}
for _, t in ipairs(Titles.LIST) do
	byId[t.id] = t
end

function Titles.byId(id)
	return byId[id]
end

-- Un registro limpio a partir de lo guardado (o de nada).
function Titles.record(raw)
	local rec = { owned = {}, equipped = nil }
	if typeof(raw) ~= "table" then
		return rec
	end
	if typeof(raw.owned) == "table" then
		for id, owned in pairs(raw.owned) do
			if owned == true and byId[id] then
				rec.owned[id] = true
			end
		end
	end
	if typeof(raw.equipped) == "string" and byId[raw.equipped] then
		rec.equipped = raw.equipped
	end
	return rec
end

--[[
	Si un titulo es tuyo. ctx: { passes = { vip = true... }, parkour = n
	(cimas), fishCount = n, achievements = { [id] = true }, tester = bool }.
]]
function Titles.owns(rec, title, ctx)
	if not title then
		return false
	end
	ctx = ctx or {}
	if ctx.tester or title.how == "free" or rec.owned[title.id] then
		return true
	end
	if title.how == "pass" then
		return ctx.passes ~= nil and ctx.passes[title.pass] == true
	elseif title.how == "parkour" then
		return (ctx.parkour or 0) >= title.count
	elseif title.how == "fishCount" then
		return (ctx.fishCount or 0) >= title.count
	elseif title.how == "achievement" then
		return ctx.achievements ~= nil and ctx.achievements[title.achievement] == true
	elseif title.how == "tutor" then
		return ctx.tutor == true
	end
	return false
end

-- Lo que dice la ficha de como se consigue.
function Titles.howText(title)
	if title.how == "free" then
		return "De todos"
	elseif title.how == "notas" then
		return string.format("♪ %d", title.price)
	elseif title.how == "pass" then
		return title.pass == "vip" and "Pase VIP" or "Pack Premium"
	elseif title.how == "parkour" then
		return string.format("Sube la torre %d veces", title.count)
	elseif title.how == "fish" then
		return "Sale pescando (raro)"
	elseif title.how == "fishCount" then
		return string.format("Pesca %d peces", title.count)
	elseif title.how == "achievement" then
		return "Por un logro"
	elseif title.how == "tutor" then
		return "Termina la Academia del Editor"
	end
	return ""
end

--[[
	Comprar un titulo con notas. Devuelve el registro y las notas que
	quedan, o nil y el motivo. No toca lo que recibe.
]]
function Titles.buy(rec, notas, id)
	local title = byId[id]
	if not title then
		return nil, "no existe"
	end
	if rec.owned[id] or title.how == "free" then
		return nil, "ya es tuyo"
	end
	if title.how ~= "notas" then
		return nil, "no se vende con notas"
	end
	if notas < title.price then
		return nil, "te faltan notas"
	end
	local out = { owned = table.clone(rec.owned), equipped = rec.equipped }
	out.owned[id] = true
	return out, notas - title.price
end

return Titles
