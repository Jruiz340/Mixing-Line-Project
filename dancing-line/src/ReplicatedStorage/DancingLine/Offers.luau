--[[
	LAS OFERTAS POR TIEMPO (12/11/2026). El dueño: "en la UI del usuario,
	aparte de los botones que tenemos, crea ofertas de líneas o paquetes o
	cosas así visibles en su interfaz, que sean de x tiempo y se vayan
	cambiando y actualizando cada tiempo; que tengan más visibilidad las de
	Robux y otras a precio de notas".

	Cada PERIOD (6 h) hay una tanda nueva, la MISMA para todos: sale de la
	hora (Offers.slot), no del azar de cada servidor, así que el cliente la
	enseña y el servidor la cobra sin hablar entre ellos.
	  robux  ROBUX_COUNT productos de Robux destacados (Premium.PRODUCTS en
	         venta) con un extra mientras dura: +30 % de notas en los
	         paquetes, +50 % de tiempo en los potenciadores (ProgressService,
	         ProcessReceipt, Offers.robuxBonus).
	  notas  NOTAS_COUNT diseños que se compran con notas (líneas, estelas,
	         adornos, personajes), con un descuento del 30 al 50 %
	         (ProgressService, BuySkin, Offers.notasPrice).
	La oferta cuenta en el momento de pagar: si la tanda cambió entre que
	se pulsó y que Roblox avisa del pago, ya no hay extra.
]]

local Skins = require(script.Parent:WaitForChild("Skins"))
local Premium = require(script.Parent:WaitForChild("Premium"))
local Pistas = require(script.Parent:WaitForChild("Pistas"))

local Offers = {}

Offers.PERIOD = 6 * 3600
Offers.ROBUX_COUNT = 2
Offers.NOTAS_COUNT = 3
Offers.BONUS_NOTAS = 0.3
Offers.BONUS_TIME = 0.5

function Offers.slot(now)
	return math.floor((now or os.time()) / Offers.PERIOD)
end

-- Segundos que le quedan a la tanda de ahora.
function Offers.remaining(now)
	now = now or os.time()
	return (Offers.slot(now) + 1) * Offers.PERIOD - now
end

-- Un número de 0 a 1 que sale solo de la tanda y de `k` (igual en todas partes).
local function hash(slot, k)
	-- (MINSTD: los productos caben siempre en un double, sin perder bits)
	local M = 2147483647
	local x = (slot * 7919 + k * 104729 + 1) % M
	for _ = 1, 4 do
		x = (x * 48271) % M
	end
	return x / M
end

-- De `list`, `n` distintos, elegidos por la tanda.
local function pickN(list, n, slot, salt)
	local pool = table.clone(list)
	local out = {}
	for k = 1, math.min(n, #pool) do
		local i = math.floor(hash(slot, salt + k) * #pool) + 1
		table.insert(out, table.remove(pool, i))
	end
	return out
end

local function sellable()
	local list = {}
	for _, skin in ipairs(Skins.LIST) do
		-- (14/11/2026) sin guardianes: cada jugador los libera a su ritmo
		if skin.price and not skin.robux and not skin.unlock and not skin.retired and not Pistas.guardianOf(skin.id) then
			table.insert(list, skin)
		end
	end
	return list
end

local function robuxPool()
	local list = {}
	for _, p in ipairs(Premium.PRODUCTS) do
		if (p.id or 0) ~= 0 then
			table.insert(list, p)
		end
	end
	return list
end

--[[
	La tanda de `now`: { slot, endsAt, robux = { {key, product, bonus, kind} },
	notas = { {id, skin, price, was, off} } }.
]]
function Offers.current(now)
	now = now or os.time()
	local slot = Offers.slot(now)
	local out = { slot = slot, endsAt = (slot + 1) * Offers.PERIOD, robux = {}, notas = {} }
	for _, p in ipairs(pickN(robuxPool(), Offers.ROBUX_COUNT, slot, 100)) do
		local kind = p.boost and "time" or "notas"
		table.insert(out.robux, { key = p.key, product = p, kind = kind, bonus = kind == "time" and Offers.BONUS_TIME or Offers.BONUS_NOTAS })
	end
	for k, skin in ipairs(pickN(sellable(), Offers.NOTAS_COUNT, slot, 200)) do
		-- 30, 40 o 50 % menos, redondeado a 5 notas
		local off = 0.3 + math.floor(hash(slot, 300 + k) * 3) * 0.1
		local price = math.max(5, math.floor(skin.price * (1 - off) / 5 + 0.5) * 5)
		table.insert(out.notas, { id = skin.id, skin = skin, price = price, was = skin.price, off = math.floor(off * 100 + 0.5) })
	end
	return out
end

-- El precio rebajado de un diseño ahora (o nil si no está de oferta).
function Offers.notasPrice(id, now)
	for _, o in ipairs(Offers.current(now).notas) do
		if o.id == id then
			return o.price
		end
	end
	return nil
end

-- El extra de un producto de Robux ahora: (fracción, "notas" | "time") o nil.
function Offers.robuxBonus(key, now)
	for _, o in ipairs(Offers.current(now).robux) do
		if o.key == key then
			return o.bonus, o.kind
		end
	end
	return nil
end

return Offers
