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

	t.test("la pesca: con 0 sale lo primero y con casi 1 lo ultimo", function()
		t.eq(Minigames.fish(0, 1).id, Minigames.FISH[1].id)
		t.eq(Minigames.fish(0.9999999, 1).id, Minigames.FISH[#Minigames.FISH].id)
	end)

	t.test("la pesca: lo especial es raro, y la suerte lo sube", function()
		local function chance(luck, pred)
			local weights = Minigames.fishWeights(luck)
			local total, hit = 0, 0
			for i, w in ipairs(weights) do
				total += w
				if pred(Minigames.FISH[i]) then
					hit += w
				end
			end
			return hit / total
		end
		local special = function(f)
			return f.skin ~= nil or f.title ~= nil
		end
		local base = chance(1, special)
		t.ok(base > 0 and base < 0.01, string.format("especial: %.4f", base))
		t.ok(chance(3, special) > base * 2.5, "la suerte x3 lo sube")
		-- Lo comun no cambia de peso con la suerte.
		t.eq(Minigames.fishWeights(3)[1], Minigames.FISH[1].weight)
	end)

	t.test("la pesca: cada pez tiene nombre, icono y notas", function()
		local ids = {}
		for _, f in ipairs(Minigames.FISH) do
			t.ok(f.name and f.icon and f.notas and f.weight > 0, f.id)
			t.no(ids[f.id], "repetido " .. f.id)
			ids[f.id] = true
		end
	end)

	t.test("la pesca: hay que tocar despues de picar y antes de que se escape", function()
		t.no(Minigames.reelInTime(100, 3, 101), "antes de picar")
		t.ok(Minigames.reelInTime(100, 3, 103.2))
		t.ok(Minigames.reelInTime(100, 3, 103 + Minigames.WINDOW))
		t.no(Minigames.reelInTime(100, 3, 104 + Minigames.WINDOW), "tarde")
	end)

	t.test("la pesca: un registro roto se lee como vacio", function()
		local rec = Minigames.fishRecord({ count = "x", caught = { carpa = 2, [3] = 1 } })
		t.eq(rec.count, 0)
		t.eq(rec.caught.carpa, 2)
	end)

	t.test("el reloj de espera", function()
		t.eq(Minigames.clock(425), "7:05")
		t.eq(Minigames.clock(0.2), "0:01")
		t.eq(Minigames.clock(-3), "0:00")
	end)
end
