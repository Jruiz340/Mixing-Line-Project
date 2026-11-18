--[[
	LA TIENDA PREMIUM (05/10/2026): lo que se paga con Robux, sin nada de
	Roblox (se prueba en Lune). La usan el servidor (que cobra y da) y el
	cliente (que muestra la tienda).

	Dos clases de cosas:
	  - PASES (GamePass, se compran una vez y son para siempre):
	      vip     +50 % de notas en todo lo que se gana jugando, el titulo
	              "VIP ✦" y tu nombre dorado en la plaza.
	      pack    el Pack Premium: tres accesorios exclusivos (linea
	              Nebulosa, Alas de oro, adorno Corona de diamante; la
	              estela Cometa se retiró el 03/11/2026) y el titulo
	              "★ Superestrella ★".
	Guía para crearlos en el Creator Hub: GUIA_PASES_ROBLOX.md (raíz).
	      avatar  "Tu avatar corriendo" (el de siempre, Config.avatarPassId).
	  - PRODUCTOS (Developer Product, se compran las veces que quieras):
	      notas2  potenciador: notas x2 durante 30 minutos.
	      luck    potenciador: suerte de pesca x3 durante 30 minutos.
	      notas500 / notas1500 / notas5000: paquetes de notas.
	Los potenciadores se suman: comprar otro con uno activo alarga el tiempo.

	Los numeros de cada pase y producto van en Config.premium; en 0, ese no
	se vende todavia (la tienda lo muestra con "Pronto"). Hay que crearlos
	en el Creator Hub y copiar aqui sus numeros.

	El registro, en _premium: { boosts = { [tipo] = vence (os.time) },
	passes = { [pase] = true }, receipts = { ids de compras ya dadas } }.
]]

local Config = require(script.Parent.Config)

local Premium = {}

local ids = Config.premium or {}
local products = ids.products or {}

Premium.PASSES = {
	{ key = "vip", name = "VIP", icon = "✦", tint = "butter", price = ids.vipPrice or 299, id = ids.vipPass or 0,
		desc = "+50 % de notas para siempre, el título VIP ★ y tu nombre dorado en la plaza", title = "vip" },
	{ key = "pack", name = "Pack Premium", icon = "💎", tint = "lilac", price = ids.packPrice or 249, id = ids.packPass or 0,
		desc = "+15 % de notas y suerte de pesca x1,5 para siempre; la línea Nebulosa, las Alas de oro, la Corona de diamante y el título ★ Superestrella ★",
		skins = { "nebulosa", "alasoro", "coronadiamante" }, title = "superestrella" },
	{ key = "avatar", name = "Tu avatar corriendo", icon = "🏃", tint = "pink", price = Config.avatarPrice or 199, id = Config.avatarPassId or 0,
		desc = "Tu personaje de Roblox ES la línea: corre en su lugar", skins = { "avatar" } },
	-- (18/11/2026) LOS ACCESORIOS DE ROBUX, uno por pase (LineDecosPremium).
	-- Solo se ven: nada de ventaja en el juego.
	{ key = "aura", name = "Aura dorada", icon = "", tint = "butter", price = 179, id = (ids.accessories or {}).aura or 0,
		desc = "Tres anillos de oro orbitan tu línea y motas de oro suben a su alrededor.", skins = { "auradorada" } },
	{ key = "halo", name = "Halo de luz", icon = "", tint = "butter", price = 129, id = (ids.accessories or {}).halo or 0,
		desc = "Un halo de oro pulido con cuentas de cristal que brillan por turnos sobre tu línea.", skins = { "haloluz" } },
	{ key = "capa", name = "Capa real", icon = "", tint = "pink", price = 199, id = (ids.accessories or {}).capa or 0,
		desc = "Capa de terciopelo granate con ribete de oro y cuello de armiño que ondea al correr.", skins = { "capareal" } },
	{ key = "gafas", name = "Gafas estrella", icon = "", tint = "lilac", price = 99, id = (ids.accessories or {}).gafas or 0,
		desc = "Gafas de estrella con montura de oro y cristal ahumado, con un destello que las cruza.", skins = { "gafasestrella" } },
	{ key = "notas", name = "Estela de notas", icon = "", tint = "sky", price = 149, id = (ids.accessories or {}).notas or 0,
		desc = "Seis notas de oro giran alrededor de tu línea al ritmo, como si dejara su canción.", skins = { "estelanotas" } },
}

Premium.PRODUCTS = {
	{ key = "notas2", name = "Notas x2", icon = "⚡", tint = "mint", price = 49, id = products.notas2 or 0,
		desc = "Ganas el doble de notas durante 30 minutos", boost = "notas2", seconds = 1800 },
	{ key = "luck", name = "Suerte de pesca x3", icon = "🍀", tint = "sky", price = 39, id = products.luck or 0,
		desc = "Tres veces más suerte en el lago durante 30 minutos", boost = "luck", seconds = 1800 },
	-- (18/11/2026) la poción corta y el cofre de 3.000 (eran de escaparate)
	{ key = "notas2corto", name = "Notas x2 (15 min)", icon = "⚡", tint = "mint", price = 29, id = products.notas2corto or 0,
		desc = "Ganas el doble de notas durante 15 minutos", boost = "notas2", seconds = 900 },
	{ key = "notas3000", name = "3000 notas", icon = "♫", tint = "peach", price = 279, id = products.notas3000 or 0,
		desc = "Un cofre de notas (¡+27 % gratis!)", notas = 3000 },
	{ key = "notas500", name = "500 notas", icon = "♪", tint = "peach", price = 59, id = products.notas500 or 0,
		desc = "Un saquito de notas", notas = 500 },
	{ key = "notas1500", name = "1500 notas", icon = "♫", tint = "pink", price = 149, id = products.notas1500 or 0,
		desc = "Un cofre de notas (¡+25 % gratis!)", notas = 1500 },
	{ key = "notas5000", name = "5000 notas", icon = "🎼", tint = "butter", price = 399, id = products.notas5000 or 0,
		desc = "Una montaña de notas (¡+50 % gratis!)", notas = 5000 },
}

-- Cuanto multiplica cada cosa las notas que se ganan jugando.
Premium.VIP_BONUS = 1.5
Premium.BOOST_NOTAS = 2
Premium.BOOST_LUCK = 3
-- Cuantas compras se recuerdan para no dar dos veces la misma.
Premium.RECEIPTS = 60

function Premium.pass(key)
	for _, p in ipairs(Premium.PASSES) do
		if p.key == key then
			return p
		end
	end
	return nil
end

function Premium.product(key)
	for _, p in ipairs(Premium.PRODUCTS) do
		if p.key == key then
			return p
		end
	end
	return nil
end

-- El pase o producto de un numero de Roblox (0 nunca es nada).
function Premium.passById(id)
	if typeof(id) ~= "number" or id <= 0 then
		return nil
	end
	for _, p in ipairs(Premium.PASSES) do
		if p.id == id then
			return p
		end
	end
	return nil
end

function Premium.productById(id)
	if typeof(id) ~= "number" or id <= 0 then
		return nil
	end
	for _, p in ipairs(Premium.PRODUCTS) do
		if p.id == id then
			return p
		end
	end
	return nil
end

-- Un registro limpio a partir de lo guardado (o de nada).
function Premium.record(raw)
	local rec = { boosts = {}, passes = {}, receipts = {} }
	if typeof(raw) ~= "table" then
		return rec
	end
	if typeof(raw.boosts) == "table" then
		for kind, expires in pairs(raw.boosts) do
			if typeof(kind) == "string" and typeof(expires) == "number" then
				rec.boosts[kind] = expires
			end
		end
	end
	if typeof(raw.passes) == "table" then
		for key, owned in pairs(raw.passes) do
			if owned == true and Premium.pass(key) then
				rec.passes[key] = true
			end
		end
	end
	if typeof(raw.receipts) == "table" then
		for _, id in ipairs(raw.receipts) do
			if typeof(id) == "string" then
				table.insert(rec.receipts, id)
			end
		end
	end
	return rec
end

-- Segundos que le quedan a un potenciador (0 si no hay).
function Premium.remaining(rec, kind, now)
	local expires = rec.boosts[kind]
	if not expires then
		return 0
	end
	return math.max(0, expires - now)
end

-- Suma tiempo a un potenciador (si ya habia, se alarga).
function Premium.addBoost(rec, kind, seconds, now)
	local from = math.max(rec.boosts[kind] or 0, now)
	rec.boosts[kind] = from + seconds
	return rec
end

-- Cuanto se multiplican las notas ganadas jugando ahora mismo.
--[[
	(18/11/2026) EL PACK PREMIUM, CON MEJORAS PARA SIEMPRE (el dueño: "solo
	tiene skins y de por sí no vale la pena; debe tener algún potenciador
	permanente o mejora"): +15 % de notas en todo lo que se gana jugando y
	suerte de pesca x1,5, para siempre. Se suma al VIP. Nada de esto da
	ventaja en los niveles (récords, perfecto, desafío y fama no cambian).
]]
Premium.PACK_BONUS = 1.15
Premium.PACK_LUCK = 1.5

function Premium.notasMultiplier(rec, now)
	local m = 1
	if rec.passes.vip then
		m *= Premium.VIP_BONUS
	end
	if rec.passes.pack then
		m *= Premium.PACK_BONUS
	end
	if Premium.remaining(rec, "notas2", now) > 0 then
		m *= Premium.BOOST_NOTAS
	end
	return m
end

-- Las notas de un premio, con lo que multiplique (redondeado hacia arriba).
function Premium.boosted(rec, notas, now)
	return math.ceil(notas * Premium.notasMultiplier(rec, now) - 1e-9)
end

function Premium.luck(rec, now)
	local l = Premium.remaining(rec, "luck", now) > 0 and Premium.BOOST_LUCK or 1
	if rec.passes and rec.passes.pack then
		l *= Premium.PACK_LUCK
	end
	return l
end

--[[
	Dar un producto comprado. `receipt` es el id de compra de Roblox: si ya
	se dio, no se da otra vez (Roblox reintenta si el servidor no contesto).
	Devuelve las notas que hay que sumar a la cartera (0 si era un
	potenciador) o nil si ya estaba dado o no existe.
]]
function Premium.grant(rec, productKey, receipt, now)
	local product = Premium.product(productKey)
	if not product then
		return nil
	end
	if receipt then
		if table.find(rec.receipts, receipt) then
			return nil
		end
		table.insert(rec.receipts, receipt)
		while #rec.receipts > Premium.RECEIPTS do
			table.remove(rec.receipts, 1)
		end
	end
	if product.boost then
		Premium.addBoost(rec, product.boost, product.seconds, now)
		return 0
	end
	return product.notas or 0
end

return Premium
