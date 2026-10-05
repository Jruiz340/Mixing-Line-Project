-- Minigames: los premios de la plaza.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Minigames = require(Modules:WaitForChild("Minigames"))

return function(t)
	t.test("la torre: la primera cima da el premio grande", function()
		local after, notas = Minigames.parkour(nil, 1000)
		t.eq(notas, Minigames.PARKOUR.first)
		t.eq(after.count, 1)
		t.eq(after.last, 1000)
	end)

	t.test("la torre: subir otra vez antes de tiempo no da nada", function()
		local after = Minigames.parkour(nil, 1000)
		local again, wait = Minigames.parkour(after, 1000 + 60)
		t.no(again)
		t.eq(wait, Minigames.PARKOUR.cooldown - 60)
	end)

	t.test("la torre: pasado el tiempo, el premio normal", function()
		local after = Minigames.parkour(nil, 1000)
		local again, notas = Minigames.parkour(after, 1000 + Minigames.PARKOUR.cooldown)
		t.ok(again)
		t.eq(notas, Minigames.PARKOUR.reward)
		t.eq(again.count, 2)
	end)

	t.test("la torre: un registro roto se lee como vacio", function()
		local record = Minigames.parkourRecord({ last = "x", count = {} })
		t.eq(record.last, 0)
		t.eq(record.count, 0)
	end)

	t.test("el reloj de espera", function()
		t.eq(Minigames.clock(425), "7:05")
		t.eq(Minigames.clock(0.2), "0:01")
		t.eq(Minigames.clock(-3), "0:00")
	end)
end
