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

	-- (19/11/2026) los minijuegos del parque se quitaron: las cuentas se
	-- prueban con los juegos de mesa ("mesa"), que las siguen usando
	t.test("premios: los puntos pagan, recortados a su tope", function()
		local rec, notas = Minigames.claimGame(nil, "mesa", 5, 1000, 7)
		t.eq(notas, 5)
		local rec2, big = Minigames.claimGame(nil, "mesa", 999, 1000, 7)
		t.eq(big, Minigames.GAMES.mesa.cap * Minigames.GAMES.mesa.rate)
		t.ok(rec and rec2)
	end)

	t.test("premios: hay espera entre premio y premio", function()
		local rec = Minigames.claimGame(nil, "mesa", 10, 1000, 7)
		local again, why, wait = Minigames.claimGame(rec, "mesa", 10, 1010, 7)
		t.no(again)
		t.eq(why, "espera")
		t.eq(wait, Minigames.GAMES.mesa.cooldown - 10)
	end)

	t.test("premios: tope por dia, y al dia siguiente se vuelve a ganar", function()
		local rec = { day = 7, earned = Minigames.DAILY_CAP - 4, last = {} }
		local after, notas = Minigames.claimGame(rec, "mesa", 10, 1000, 7)
		t.eq(notas, 4)
		local after2 = { day = after.day, earned = after.earned, last = {} }
		local none, why = Minigames.claimGame(after2, "mesa", 10, 2000, 7)
		t.no(none)
		t.eq(why, "tope")
		local nextDay, more = Minigames.claimGame(after2, "mesa", 3, 2000, 8)
		t.ok(nextDay)
		t.eq(more, 3)
	end)

	t.test("premios: no acepta puntos raros ni juegos que no existen", function()
		t.no(Minigames.claimGame(nil, "mesa", -5, 1000, 7))
		t.no(Minigames.claimGame(nil, "mesa", 0 / 0, 1000, 7))
		t.no(Minigames.claimGame(nil, "simon", 5, 1000, 7))
		t.no(Minigames.claimGame(nil, "nada", 1, 1000, 7))
	end)

	t.test("el reloj de espera", function()
		t.eq(Minigames.clock(425), "7:05")
		t.eq(Minigames.clock(0.2), "0:01")
		t.eq(Minigames.clock(-3), "0:00")
	end)
end
