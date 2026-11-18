--[[
	Economy: las reglas de la economía que aprobó el dueño (13/11/2026).
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Economy = require(Modules:WaitForChild("Economy"))

return function(t)
	local today = 20000

	t.test("se paga por progresar: la primera vez, mucho; repetir, poco", function()
		local fresh = { done = false, diamonds = 0, crowns = 0 }
		local n, parts, clearDay = Economy.runReward(fresh, { finished = true, diamonds = 10, crowns = 3 }, today)
		t.eq(n, 150 + 30 + 18)
		t.eq(parts.firstClear, 150)
		t.eq(clearDay, today)
		-- repetirlo el mismo día, con todo ya cogido: solo 20
		local done = { done = true, diamonds = 10, crowns = 3, clearDay = today }
		t.eq((Economy.runReward(done, { finished = true, diamonds = 10, crowns = 3 }, today)), 20)
		-- al día siguiente, el primero del día suma 20 más
		t.eq((Economy.runReward(done, { finished = true, diamonds = 10, crowns = 3 }, today + 1)), 40)
	end)

	t.test("diamantes y coronas: solo los nuevos", function()
		local entry = { done = true, diamonds = 6, crowns = 1, clearDay = today }
		local n, parts = Economy.runReward(entry, { finished = true, diamonds = 8, crowns = 1 }, today)
		t.eq(parts.diamonds, 6)
		t.eq(parts.crowns, nil)
		t.eq(n, 20 + 6)
	end)

	t.test("sin acabar: poco, por lo recorrido", function()
		local n = Economy.runReward({ done = false }, { finished = false, fraction = 0.55 }, today)
		t.eq(n, 5)
		t.ok(Economy.runReward({}, { finished = false, fraction = 1 }, today) <= Economy.PARTIAL_MAX)
	end)

	t.test("repetir un nivel dominado ya no es una fábrica de notas", function()
		-- una hora: 30 partidas de 2 min del mismo nivel, ya perfecto
		local entry = { done = true, diamonds = 10, crowns = 3, clearDay = today - 1 }
		local total = 0
		for _ = 1, 30 do
			local n, _, day = Economy.runReward(entry, { finished = true, diamonds = 10, crowns = 3 }, today)
			total += n
			entry.clearDay = day
		end
		t.ok(total <= 30 * 20 + 20, "≈ 620 por hora (antes ≈ 2.000): " .. total)
	end)

	t.test("corazones: se empieza con 3, tope de 10", function()
		local r = Economy.heartsRecord(nil)
		t.eq(r.hearts, 3)
		local full, added = Economy.addHearts(r, 20)
		t.eq(full.hearts, 10)
		t.eq(added, 7)
		t.eq(Economy.heartsRecord({ hearts = 99 }).hearts, 10)
		t.eq(Economy.chestHearts(1), 1)
		t.eq(Economy.chestHearts(7), 3)
	end)

	t.test("revivir: gratis al aprender, si no un corazón, y cortesía si no hay nada", function()
		local r = Economy.heartsRecord({ hearts = 1 })
		local same, how = Economy.revive(r, "PrimeraLuz", 0, today)
		t.eq(how, "free")
		t.eq(same.hearts, 1)
		local after, how2 = Economy.revive(r, "RutaDeAmbar", 0, today)
		t.eq(how2, "heart")
		t.eq(after.hearts, 0)
		-- sin corazones y sin notas para uno: la cortesía, una vez al día
		local c, how3 = Economy.revive(after, "RutaDeAmbar", 40, today)
		t.eq(how3, "courtesy")
		local none, how4 = Economy.revive(c, "RutaDeAmbar", 40, today)
		t.eq(none, nil)
		t.eq(how4, "need")
		-- con notas para comprarlo, no hay cortesía: se compra
		local _, how5 = Economy.revive(after, "RutaDeAmbar", 500, today)
		t.eq(how5, "need")
	end)

	t.test("comprar corazones con notas es caro y respeta el tope", function()
		local r = Economy.heartsRecord({ hearts = 0 })
		local one, left = Economy.buyHearts(r, 200, 1)
		t.eq(one.hearts, 1)
		t.eq(left, 50)
		local five, left5 = Economy.buyHearts(r, 1000, 5)
		t.eq(five.hearts, 5)
		t.eq(left5, 350)
		t.eq((Economy.buyHearts(r, 100, 1)), nil)
		t.eq((Economy.buyHearts(Economy.heartsRecord({ hearts = 8 }), 5000, 5)), nil)
		t.eq((Economy.buyHearts(r, 5000, 3)), nil)
		t.ok(Economy.HEART_PRICE >= 150, "caro (el dueño)")
	end)

	t.test("la guía: gratis al aprender y 3 veces por nivel; luego un pase o para siempre", function()
		local g = Economy.guideRecord(nil)
		t.eq(select(2, Economy.useGuide(g, "PrimeraLuz", 0, 0, nil)), "learning")
		for i = 1, 3 do
			local how
			g, how = Economy.useGuide(g, "RutaDeAmbar", 0, 0, nil)
			t.eq(how, "free", "intento " .. i)
		end
		local _, how, price = Economy.useGuide(g, "RutaDeAmbar", 100, 0, nil)
		t.eq(how, "paid")
		t.eq(price, 10)
		t.eq((Economy.useGuide(g, "RutaDeAmbar", 5, 0, nil)), nil)
		t.eq(select(2, Economy.useGuide(g, "RutaDeAmbar", 0, 100, 500)), "pass")
		local owned, left = Economy.buyGuide(g, "RutaDeAmbar", 200)
		t.eq(left, 50)
		t.eq(select(2, Economy.useGuide(owned, "RutaDeAmbar", 0, 0, nil)), "owned")
		t.eq((Economy.buyGuide(owned, "RutaDeAmbar", 999)), nil)
	end)

	t.test("la pesca tiene tope diario", function()
		local r, pay = Economy.fishPay(nil, 25, today)
		t.eq(pay, 25)
		local total = pay
		for _ = 1, 10 do
			r, pay = Economy.fishPay(r, 25, today)
			total += pay
		end
		t.eq(total, Economy.FISH_DAILY_CAP)
		local _, fresh = Economy.fishPay(r, 25, today + 1)
		t.eq(fresh, 25)
	end)
	t.test("cubos: se empieza con 1, tope 5, se compran con notas", function()
		local r = Economy.cubesRecord(nil)
		t.eq(r.cubes, 1)
		local more, added = Economy.addCubes(r, 10)
		t.eq(more.cubes, 5)
		t.eq(added, 4)
		t.eq(select(2, Economy.buyCube(more, 1000)), "tope")
		t.eq(select(2, Economy.buyCube(r, 299)), "notas")
		local bought, left = Economy.buyCube(r, 1000)
		t.eq(bought.cubes, 2)
		t.eq(left, 700)
	end)

	t.test("cubos: un cubo es UN intento; continuar dentro de él vale", function()
		local now = 1000000
		local r = Economy.cubesRecord({ cubes = 1 })
		local used, how = Economy.useCube(r, "LaFragua", now)
		t.eq(how, "nuevo")
		t.eq(used.cubes, 0)
		-- pedirlo otra vez sin haber jugado no gasta otro
		local again, how2 = Economy.useCube(used, "LaFragua", now + 5)
		t.eq(how2, "ya")
		t.eq(again.cubes, 0)
		-- otro nivel sin cubos: no
		t.eq(select(2, Economy.useCube(used, "Persecucion", now)), "sin")
		-- la primera partida vale y lo consume; la segunda desde el inicio, no
		local ok1, afterRun = Economy.trialOk(used, "LaFragua", now + 10, false)
		t.ok(ok1, "la primera vale")
		t.ok(not (Economy.trialOk(afterRun, "LaFragua", now + 20, false)), "otra desde el inicio no")
		-- continuar con un corazón dentro del intento sí
		t.ok((Economy.trialOk(afterRun, "LaFragua", now + 30, true)), "continuar vale")
		-- otro nivel, no
		t.ok(not (Economy.trialOk(afterRun, "Persecucion", now + 30, false)), "otro nivel no")
		-- si se pasa el tiempo sin empezar, se pierde
		local late = Economy.useCube(Economy.cubesRecord({ cubes = 1 }), "LaFragua", now)
		t.ok(not (Economy.trialOk(late, "LaFragua", now + Economy.CUBE_TRIAL_SECONDS + 1, false)), "caducado")
	end)

end
