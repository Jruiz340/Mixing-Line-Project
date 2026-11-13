--[[
	Offers: las ofertas por tiempo (12/11/2026). Iguales para todos dentro
	de una tanda, distintas entre tandas, y con los precios bien.
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Offers = require(Modules:WaitForChild("Offers"))
local Skins = require(Modules:WaitForChild("Skins"))
local Premium = require(Modules:WaitForChild("Premium"))

return function(t)
	local now = 1794000000

	t.test("una tanda: dos de Robux y tres de notas, sin repetir", function()
		local cur = Offers.current(now)
		t.eq(#cur.robux, Offers.ROBUX_COUNT)
		t.eq(#cur.notas, Offers.NOTAS_COUNT)
		local seen = {}
		for _, o in ipairs(cur.notas) do
			t.no(seen[o.id], "sin repetir " .. o.id)
			seen[o.id] = true
			local skin = Skins.byId(o.id)
			t.ok(skin and skin.price and not skin.robux and not skin.unlock, "se vende con notas: " .. o.id)
			t.ok(o.price < o.was and o.price >= 5, "rebajado: " .. o.id)
			t.ok(o.off >= 30 and o.off <= 50, "del 30 al 50 %")
		end
		for _, o in ipairs(cur.robux) do
			t.ok(Premium.product(o.key), "producto de verdad: " .. o.key)
			t.ok(o.bonus > 0)
		end
	end)

	t.test("la misma en toda la tanda y otra en la siguiente", function()
		local a = Offers.current(now)
		local b = Offers.current(Offers.current(now).endsAt - 1)
		t.eq(a.slot, b.slot)
		t.eq(a.notas[1].id, b.notas[1].id)
		local changed = false
		for k = 1, 6 do
			local c = Offers.current(now + k * Offers.PERIOD)
			if c.notas[1].id ~= a.notas[1].id or c.robux[1].key ~= a.robux[1].key then
				changed = true
			end
		end
		t.ok(changed, "las tandas cambian")
		t.ok(Offers.remaining(now) > 0 and Offers.remaining(now) <= Offers.PERIOD)
	end)

	t.test("el servidor cobra la oferta y nada más que la oferta", function()
		local cur = Offers.current(now)
		local o = cur.notas[1]
		t.eq(Offers.notasPrice(o.id, now), o.price)
		t.no(Offers.notasPrice("clasica", now), "lo que no está de oferta, sin precio de oferta")
		local wallet = Skins.wallet(nil)
		wallet.notas = o.price
		local after = Skins.buy(wallet, o.id, nil, Offers.notasPrice(o.id, now))
		t.ok(after and after.notas == 0 and after.skins[o.id], "con las notas justas de la oferta")
		local bonus, kind = Offers.robuxBonus(cur.robux[1].key, now)
		t.ok(bonus and (kind == "notas" or kind == "time"))
	end)
end
