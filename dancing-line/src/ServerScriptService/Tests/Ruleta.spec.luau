-- Ruleta: un giro al día, los pesos y el premio seguro.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Ruleta = require(Modules:WaitForChild("Ruleta"))

return function(t)
	t.test("ruleta: ocho premios con peso, el cofre en el 8", function()
		t.eq(#Ruleta.PREMIOS, 8)
		t.eq(Ruleta.PREMIOS[Ruleta.COFRE].tipo, "cofre")
		local total = 0
		for _, p in ipairs(Ruleta.PREMIOS) do
			t.ok(p.peso > 0, p.id)
			total += p.peso
		end
		t.eq(total, 100)
	end)

	t.test("ruleta: un giro gratis al día", function()
		local r = Ruleta.record(nil)
		t.ok(Ruleta.puede(r, 50))
		local r1, k = Ruleta.girar(r, 50, 0.1)
		t.ok(k >= 1 and k <= 8)
		t.eq(r1.spins, 1)
		local again, why = Ruleta.girar(r1, 50, 0.1)
		t.eq(again, nil)
		t.eq(why, "ya")
		t.ok(Ruleta.girar(r1, 51, 0.1) ~= nil, "al día siguiente, otra vez")
		t.eq(Ruleta.falta(r1, 50 * 86400 + 86000), 400)
		t.eq(Ruleta.falta(r1, 51 * 86400), 0)
	end)

	t.test("ruleta: los pesos cubren todos los premios", function()
		local vistos = {}
		for i = 0, 999 do
			vistos[Ruleta.porPeso(i / 1000)] = true
		end
		for k = 1, 8 do
			t.ok(vistos[k], "segmento " .. k)
		end
		t.eq(Ruleta.porPeso(0), 1)
		t.eq(Ruleta.porPeso(0.99999), 8)
	end)

	t.test("ruleta: premio seguro al décimo giro sin cofre", function()
		local r = Ruleta.record(nil)
		for day = 1, Ruleta.SEGURO - 1 do
			local k
			r, k = Ruleta.girar(r, day, 0) -- 0 = siempre el primero (notas)
			t.eq(k, 1)
		end
		t.eq(r.seguro, Ruleta.SEGURO - 1)
		local r2, k2 = Ruleta.girar(r, 100, 0)
		t.eq(k2, Ruleta.COFRE)
		t.eq(r2.seguro, 0)
		local r3, k3 = Ruleta.girar(Ruleta.record({ seguro = 3 }), 1, 0.9999)
		t.eq(k3, Ruleta.COFRE, "el cofre que sale solo también reinicia")
		t.eq(r3.seguro, 0)
	end)

	t.test("ruleta: el cofre da diseños de notas que no tienes", function()
		local lista = {
			{ id = "a", price = 400 },
			{ id = "b", price = 400, robux = true },
			{ id = "c", unlock = {} },
			{ id = "d", price = 5000 },
			{ id = "e", price = 600, retired = true },
			{ id = "f", price = 800 },
		}
		local out = Ruleta.disenos(lista, function(s)
			return s.id == "f"
		end)
		t.eq(#out, 1)
		t.eq(out[1].id, "a")
		t.eq(Ruleta.record({ seguro = 99 }).seguro, Ruleta.SEGURO - 1)
	end)
	t.test("giros con notas: solo después del gratis, con precio y tope diario", function()
		local today = 30000
		local r = Ruleta.record(nil)
		t.eq(Ruleta.pagablesHoy(r, today), 0)
		t.eq(select(2, Ruleta.girarPagado(r, today, 0.5, 9999)), "gratis")
		local afterFree = Ruleta.girar(r, today, 0.5)
		t.eq(Ruleta.pagablesHoy(afterFree, today), Ruleta.PAGADOS_DIA)
		t.eq(select(2, Ruleta.girarPagado(afterFree, today, 0.5, Ruleta.PRECIO - 1)), "notas")
		local rec, notas = afterFree, 10000
		for _ = 1, Ruleta.PAGADOS_DIA do
			local out, k, left = Ruleta.girarPagado(rec, today, 0.5, notas)
			t.ok(out ~= nil and k ~= nil, "giro pagado")
			t.eq(left, notas - Ruleta.PRECIO)
			rec, notas = out, left
		end
		t.eq(Ruleta.pagablesHoy(rec, today), 0)
		t.eq(select(2, Ruleta.girarPagado(rec, today, 0.5, notas)), "tope")
		-- al día siguiente vuelve el gratis y luego otra vez los pagados
		t.ok(Ruleta.puede(rec, today + 1), "gratis mañana")
		local nextDay = Ruleta.girar(Ruleta.record(rec), today + 1, 0.5)
		t.eq(Ruleta.pagablesHoy(nextDay, today + 1), Ruleta.PAGADOS_DIA)
	end)

end
