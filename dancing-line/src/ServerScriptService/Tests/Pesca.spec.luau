-- Pesca: lanzar con fuerza, tallas, récords, clavar a tiempo y la pelea.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Pesca = require(Modules:WaitForChild("Pesca"))
local Minigames = require(Modules:WaitForChild("Minigames"))

return function(t)
	t.test("pesca: cada pez tiene talla y dificultad", function()
		for _, f in ipairs(Minigames.FISH) do
			local e = Pesca.ESPECIE[f.id]
			t.ok(e ~= nil, f.id .. " sin talla")
			t.ok(e and e.talla[1] <= e.talla[2] and e.dif >= 1 and e.dif <= 5, f.id)
		end
	end)

	t.test("pesca: más fuerza, más suerte; la franja dorada es la mejor", function()
		t.eq(Pesca.suerteLanzar(0), 1)
		t.ok(Pesca.suerteLanzar(0.6) > Pesca.suerteLanzar(0.3))
		t.ok(Pesca.suerteLanzar(0.8) > Pesca.suerteLanzar(1))
		t.eq(Pesca.suerteLanzar(-3), 1)
	end)

	t.test("pesca: talla dentro de su rango y lo grande paga más", function()
		for _, r in ipairs({ 0, 0.3, 0.7, 0.999 }) do
			local s = Pesca.talla("lucio", r)
			t.ok(s >= 50 and s <= 115, tostring(s))
		end
		t.ok(Pesca.notas(10, "lucio", 115) > Pesca.notas(10, "lucio", 50))
		t.eq(Pesca.notas(0, "bota", 28), 0)
	end)

	t.test("pesca: el récord es por especie y el primero es 'nuevo'", function()
		local rec = Pesca.registro({ count = 2, caught = { carpa = 2 }, best = { carpa = 30, [4] = 9 } })
		t.eq(rec.best.carpa, 30)
		t.no(Pesca.apuntar(rec, "carpa", 25), "más chica no es récord")
		t.ok(Pesca.apuntar(rec, "carpa", 40), "más grande sí")
		t.no(Pesca.apuntar(rec, "lucio", 60), "el primero no cuenta como récord")
		t.eq(rec.best.lucio, 60)
		t.eq(rec.count, 5)
	end)

	t.test("pesca: clavar solo cuando pica, y la pelea no puede ser instantánea", function()
		t.no(Pesca.clavarATiempo(100, 5, 103), "antes de picar")
		t.ok(Pesca.clavarATiempo(100, 5, 105.5))
		t.no(Pesca.clavarATiempo(100, 5, 108), "tarde")
		t.no(Pesca.peleaCreible(10, 10.5))
		t.ok(Pesca.peleaCreible(10, 15))
	end)

	t.test("pesca: pez del día, nocturnos y racha", function()
		local hoy = Pesca.pezDelDia(20000)
		t.ok(hoy ~= nil and hoy ~= "pececito" and hoy ~= "titulo" and hoy ~= "bota", tostring(hoy))
		t.eq(Pesca.pezDelDia(20000), hoy, "el mismo todo el día")
		local function prob(deNoche)
			local n = 0
			for i = 0, 1999 do
				if Pesca.NOCTURNOS[Pesca.elegir(i / 2000, 1, deNoche).id] then
					n += 1
				end
			end
			return n
		end
		t.ok(prob(true) > prob(false) * 1.8, "de noche, más nocturnos")
		t.eq(Pesca.multRacha(0), 1)
		t.eq(Pesca.multRacha(99), 1.5)
	end)

	t.test("pesca: siguiendo al pez se pesca; sin tocar se escapa; a tope se rompe", function()
		-- un jugador que sigue la zona (tensa si la aguja va por detrás)
		local e = Pesca.pelea(3, 7)
		for _ = 1, 60 * 40 do
			Pesca.paso(e, 1 / 60, e.aguja < e.zona)
			if e.fin then
				break
			end
		end
		t.eq(e.fin, "ok")
		t.ok(e.t >= Pesca.PELEA_MIN, "no es instantánea: " .. e.t)
		-- sin tocar nada
		local f = Pesca.pelea(3, 7)
		for _ = 1, 60 * 40 do
			Pesca.paso(f, 1 / 60, false)
			if f.fin then
				break
			end
		end
		t.ok(f.fin == "escapa", tostring(f.fin))
		-- tensando sin parar
		local g = Pesca.pelea(1, 3)
		for _ = 1, 60 * 40 do
			Pesca.paso(g, 1 / 60, true)
			if g.fin then
				break
			end
		end
		t.ok(g.fin == "rompe" or g.fin == "escapa", tostring(g.fin))
	end)
end
