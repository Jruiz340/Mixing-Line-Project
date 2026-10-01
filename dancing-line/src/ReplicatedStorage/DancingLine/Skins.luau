--[[
	Skins
	Las lineas (disenos de la linea) y las NOTAS, la moneda que se gana
	jugando. Es datos y reglas, sin interfaz: lo usan el servidor (que
	guarda la cartera, cobra y da notas) y el cliente (que pinta la linea,
	la tienda y el selector). Ver README, Fase V.

	Como se consigue una linea:
	  - price: se compra con notas en la tienda;
	  - unlock: se gana por un logro (completar un mundo, juntar coronas);
	    no se gasta nada, se "reclama";
	  - robux: de pago con Robux (por ahora "pronto": no se vende).
	La Clasica es de todos y usa el color de la linea de cada mundo.

	La cartera, en el registro del jugador (ProgressService):
	  _wallet = { notas = n, skins = { [id] = true }, equipped = id }
]]

local Skins = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

Skins.DEFAULT = "clasica"

--[[
	tab: en que pestana de la tienda va (colores, brillos, estelas,
	especiales). color: el de la linea (sin color = el del mundo).
	neon/material/transparency: como se ve. burst: el color de las chispas
	al girar (sin el, el de la linea). rainbow: cambia de color en cada
	tramo.
]]
Skins.LIST = {
	{ id = "clasica", name = "Clásica", desc = "El color de cada mundo", tab = "colores" },
	{ id = "hielo", name = "Hielo", desc = "Deja escarcha al girar", tab = "estelas",
		color = rgb(90, 200, 255), burst = rgb(214, 244, 255), price = 400 },
	{ id = "menta", name = "Menta", desc = "Fresca y suave", tab = "colores", color = rgb(124, 207, 188), price = 300 },
	{ id = "noche", name = "Noche", desc = "Del color del cielo de noche", tab = "colores", color = rgb(75, 70, 140), price = 500 },
	{ id = "oro", name = "Oro", desc = "Brilla como un diamante", tab = "brillos",
		color = rgb(255, 200, 70), material = "Metal", burst = rgb(255, 236, 160), price = 600 },
	{ id = "neon", name = "Neón", desc = "Luz pura", tab = "brillos", color = rgb(255, 74, 216), neon = true, price = 800 },
	{ id = "pixel", name = "Píxel", desc = "De los juegos de antes", tab = "colores", color = rgb(46, 204, 113), price = 1200 },
	{ id = "cristal", name = "Cristal", desc = "Se ve el camino a través", tab = "brillos",
		color = rgb(191, 243, 255), material = "Glass", transparency = 0.25, price = 1500 },
	{ id = "arcoiris", name = "Arcoíris", desc = "Un color en cada tramo", tab = "especiales", rainbow = true, price = 2500 },
	{ id = "lava", name = "Lava", desc = "Completa la Cueva", tab = "especiales",
		color = rgb(255, 106, 0), neon = true, burst = rgb(255, 200, 80), unlock = { kind = "world", id = "cueva" } },
	{ id = "estrellas", name = "Estrellas", desc = "Junta 30 coronas", tab = "estelas",
		color = rgb(139, 123, 255), burst = rgb(255, 255, 255), unlock = { kind = "crowns", count = 30 } },
	{ id = "avatar", name = "Tu avatar corriendo", desc = "Corre tu avatar con la animación clásica de Roblox", tab = "especiales",
		robux = 199, soon = true },
}

Skins.TABS = {
	{ id = "todo", label = "Todo" }, { id = "colores", label = "Colores" }, { id = "brillos", label = "Brillos" },
	{ id = "estelas", label = "Estelas" }, { id = "especiales", label = "Especiales" },
}

local byId = {}
for _, skin in ipairs(Skins.LIST) do
	byId[skin.id] = skin
end

function Skins.byId(id)
	return byId[id]
end

----------------------------------------------------------------------
-- Cartera y logros
----------------------------------------------------------------------

-- Una cartera limpia a partir de lo guardado (o de nada).
function Skins.wallet(raw)
	local w = { notas = 0, skins = {}, equipped = Skins.DEFAULT }
	if typeof(raw) ~= "table" then
		return w
	end
	if typeof(raw.notas) == "number" and raw.notas == raw.notas then
		w.notas = math.clamp(math.floor(raw.notas), 0, 1e9)
	end
	if typeof(raw.skins) == "table" then
		for id, owned in pairs(raw.skins) do
			if owned == true and byId[id] then
				w.skins[id] = true
			end
		end
	end
	if typeof(raw.equipped) == "string" and byId[raw.equipped] then
		w.equipped = raw.equipped
	end
	return w
end

--[[
	Lo que cuenta para los logros, a partir del progreso del jugador y de
	los niveles de cada mundo ({ [mundo] = { ids } }):
	{ crowns = total de coronas, worlds = { [mundo] = true si completo todos } }
]]
function Skins.stats(progress, levelsByWorld)
	local stats = { crowns = 0, worlds = {} }
	for id, entry in pairs(progress or {}) do
		if typeof(entry) == "table" and typeof(id) == "string" and id:sub(1, 1) ~= "_" then
			stats.crowns += typeof(entry.crowns) == "number" and entry.crowns or 0
		end
	end
	for world, ids in pairs(levelsByWorld or {}) do
		local all = #ids > 0
		for _, id in ipairs(ids) do
			local entry = progress and progress[id]
			local done = entry == true or (typeof(entry) == "table" and entry.done == true)
			if not done then
				all = false
			end
		end
		stats.worlds[world] = all
	end
	return stats
end

function Skins.unlocked(skin, stats)
	local u = skin and skin.unlock
	if not u then
		return false
	end
	if u.kind == "world" then
		return stats.worlds[u.id] == true
	elseif u.kind == "crowns" then
		return stats.crowns >= u.count
	end
	return false
end

-- Si la linea es del jugador (para usarla).
function Skins.owns(wallet, skin, stats)
	if not skin or skin.soon then
		return false
	end
	if skin.id == Skins.DEFAULT then
		return true
	end
	if wallet.skins[skin.id] then
		return true
	end
	return skin.unlock ~= nil and Skins.unlocked(skin, stats)
end

--[[
	Comprar (o reclamar, si es de logro). Devuelve la cartera nueva (no
	toca la que recibe) o nil y el motivo. La usa el servidor; el cliente
	la usa solo para saber que boton mostrar.
]]
function Skins.buy(wallet, id, stats)
	local skin = byId[id]
	if not skin then
		return nil, "no existe"
	end
	if skin.soon then
		return nil, "pronto"
	end
	if wallet.skins[id] or id == Skins.DEFAULT then
		return nil, "ya es tuya"
	end
	local out = { notas = wallet.notas, skins = table.clone(wallet.skins), equipped = wallet.equipped }
	if skin.unlock then
		if not Skins.unlocked(skin, stats) then
			return nil, skin.desc
		end
	elseif skin.price then
		if wallet.notas < skin.price then
			return nil, "te faltan notas"
		end
		out.notas -= skin.price
	else
		return nil, "no se vende"
	end
	out.skins[id] = true
	return out
end

--[[
	Cuantas notas da una corrida aceptada. Completar paga mas; morir paga
	por lo recorrido. Diamantes y coronas suman. Ninguna corrida da mucho:
	se juntan jugando, no repitiendo el primer segundo.
]]
function Skins.reward(finished, fraction, diamonds, crowns)
	diamonds = diamonds or 0
	crowns = crowns or 0
	if finished then
		return 20 + 3 * diamonds + 6 * crowns
	end
	return math.floor(math.clamp(fraction or 0, 0, 1) * 12) + 2 * diamonds + 4 * crowns
end

----------------------------------------------------------------------
-- Como se ve
----------------------------------------------------------------------

-- El color del tramo numero `index` de la linea (theme: el del mundo).
function Skins.lineColor(skin, theme, index)
	if skin and skin.rainbow then
		return Color3.fromHSV(((index or 0) * 0.085) % 1, 0.72, 1)
	end
	return (skin and skin.color) or (theme and theme.trail) or rgb(240, 82, 66)
end

-- Pinta un tramo de la linea.
function Skins.apply(part, skin, theme, index)
	part.Color = Skins.lineColor(skin, theme, index)
	if skin and skin.neon then
		part.Material = Enum.Material.Neon
	elseif skin and skin.material then
		part.Material = Enum.Material[skin.material]
	else
		part.Material = Enum.Material.SmoothPlastic
	end
	part.Transparency = (skin and skin.transparency) or 0
end

-- El color de las chispas al girar.
function Skins.burstColor(skin, theme, index)
	return (skin and skin.burst) or Skins.lineColor(skin, theme, index)
end

return Skins
