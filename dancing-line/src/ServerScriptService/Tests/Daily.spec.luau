-- Daily: el cofre con racha y el desafio del dia.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Daily = require(Modules:WaitForChild("Daily"))

return function(t)
	t.test("cofre: una vez al dia, la racha sube si es seguido y se rompe si no", function()
		local r = Daily.record(nil)
		local r1, n1 = Daily.claim(r, 100)
		t.eq(r1.streak, 1)
		t.eq(n1, Daily.CHEST[1])
		t.eq(Daily.claim(r1, 100), nil, "dos veces el mismo dia no")
		local r2, n2 = Daily.claim(r1, 101)
		t.eq(r2.streak, 2)
		t.eq(n2, Daily.CHEST[2])
		local r3 = Daily.claim(r2, 105)
		t.eq(r3.streak, 1, "saltarse un dia la rompe")
		t.eq(Daily.chestReward(30), Daily.CHEST[#Daily.CHEST])
	end)

	t.test("desafio: cambia por dia y sin coronas no pide coronas", function()
		local c1 = Daily.challenge(10, { "a", "b" }, function() return 0 end)
		local c2 = Daily.challenge(11, { "a", "b" }, function() return 0 end)
		t.ok(c1.levelId ~= c2.levelId)
		for day = 1, 30 do
			local c = Daily.challenge(day, { "a" }, function() return 0 end)
			t.ok(c.rule.crowns == nil, "dia " .. day)
		end
		t.eq(Daily.challenge(1, {}, nil), nil)
	end)

	--[[
		Cada nivel trae los diamantes que puso su autor: las reglas de
		diamantes se vuelven el número de ESE nivel, y el texto lo dice.
	]]
	t.test("desafio: las reglas de diamantes usan los del nivel", function()
		local vistos = {}
		for day = 1, 60 do
			local c = Daily.challenge(day, { "a" }, function() return { crowns = 0, diamonds = 14 } end)
			if c.rule.id == "diamantes" then
				t.eq(c.rule.diamonds, 14)
				t.ok(c.rule.text:find("14", 1, true), "el texto dice cuántos")
				vistos.todos = true
			elseif c.rule.id == "medio" then
				t.eq(c.rule.diamonds, 7, "la mitad de 14")
				vistos.mitad = true
			end
		end
		t.ok(vistos.todos and vistos.mitad, "las dos salen algún día")
	end)

	t.test("desafio: un nivel sin diamantes no pide diamantes", function()
		for day = 1, 30 do
			local c = Daily.challenge(day, { "a" }, function() return { crowns = 3, diamonds = 0 } end)
			t.ok(c.rule.diamonds == nil, "día " .. day)
		end
	end)

	t.test("passes: completado desde el inicio y con lo que pide", function()
		local rule = { diamonds = 10 }
		t.ok(Daily.passes(rule, true, false, 10, 0))
		t.no(Daily.passes(rule, true, false, 9, 0))
		t.no(Daily.passes(rule, true, true, 10, 0), "continuando no vale")
		t.no(Daily.passes({}, false, false, 10, 3))
	end)

	t.test("score: diamantes, coronas y precision, nunca negativo", function()
		t.eq(Daily.score(0, 0, nil), 0)
		t.eq(Daily.score(10, 3, 0), 100 + 90 + 100)
		t.eq(Daily.score(5, 0, 0.05), 50 + 50)
		t.eq(Daily.score(0, 0, 1), 0, "muy impreciso no resta")
		t.eq(Daily.score(0, 0, 0 / 0), 0)
	end)
end
