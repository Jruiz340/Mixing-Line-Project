-- Submissions: enviar niveles a revision, y el desafio diario con los "Diario".

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Submissions = require(Modules:WaitForChild("Submissions"))
local Daily = require(Modules:WaitForChild("Daily"))

local function entry(id, userId, difficulty, at)
	return { id = id, userId = userId, author = "A" .. userId, name = "Nivel " .. id, difficulty = difficulty or "normal", at = at or 1 }
end

return function(t)
	t.test("enviar: entra pendiente, con su dificultad", function()
		local q = Submissions.submit({}, entry("e1_a", 1, "dificil"))
		t.eq(#q, 1)
		t.eq(q[1].status, "pending")
		t.eq(Submissions.statusOf(q, "e1_a").difficulty, "dificil")
		t.ok(Submissions.label(Submissions.statusOf(q, "e1_a")):find("En revisión") ~= nil)
	end)

	t.test("enviar: dificultad rara, otra cuenta y tope por jugador", function()
		local q, why = Submissions.submit({}, entry("e1_a", 1, "imposible"))
		t.eq(q, nil)
		t.ok(why ~= nil)
		q = Submissions.submit({}, entry("e1_a", 1))
		local again, why2 = Submissions.submit(q, entry("e1_a", 2))
		t.eq(again, nil)
		t.ok(why2:find("otra cuenta") ~= nil)
		for i = 2, Submissions.MAX_PENDING do
			q = Submissions.submit(q, entry("e1_" .. i, 1))
		end
		local over, why3 = Submissions.submit(q, entry("e1_x", 1))
		t.eq(over, nil, "pasa del tope")
		t.ok(why3 ~= nil)
		t.ok(Submissions.submit(q, entry("e2_x", 2)) ~= nil, "otra cuenta si puede")
	end)

	t.test("reenviar uno pendiente cambia la dificultad sin duplicarlo", function()
		local q = Submissions.submit({}, entry("e1_a", 1, "facil"))
		q = Submissions.submit(q, entry("e1_a", 1, "demonio"))
		t.eq(#q, 1)
		t.eq(q[1].difficulty, "demonio")
	end)

	t.test("retirar: solo su autor y solo si esta pendiente", function()
		local q = Submissions.submit({}, entry("e1_a", 1))
		t.eq(Submissions.cancel(q, "e1_a", 2), nil)
		q = Submissions.cancel(q, "e1_a", 1)
		t.eq(#q, 0)
	end)

	t.test("decidir: aceptar pide estrellas; guarda la dificultad final y la nota", function()
		local q = Submissions.submit({}, entry("e1_a", 1, "normal"))
		local no = Submissions.decide(q, "e1_a", { action = "accept", stars = 0 })
		t.eq(no, nil, "sin estrellas no")
		local q2, e = Submissions.decide(q, "e1_a", { action = "accept", stars = 4, difficulty = "experto", note = "genial", at = 10 })
		t.ok(q2 ~= nil)
		t.eq(e.status, "accepted")
		t.eq(e.final, "experto")
		local s = Submissions.statusOf(q2, "e1_a")
		t.eq(s.difficulty, "experto")
		t.eq(s.stars, 4)
		t.ok(Submissions.label(s):find("★★★★☆") ~= nil)
		-- Aceptado ya no se reenvia.
		t.eq(Submissions.submit(q2, entry("e1_a", 1)), nil)
	end)

	t.test("rechazado: se ve la nota y se puede volver a enviar", function()
		local q = Submissions.submit({}, entry("e1_a", 1))
		q = Submissions.decide(q, "e1_a", { action = "reject", note = "muy corto", at = 5 })
		t.ok(Submissions.label(Submissions.statusOf(q, "e1_a")):find("muy corto") ~= nil)
		q = Submissions.submit(q, entry("e1_a", 1, "facil", 9))
		t.eq(#q, 1)
		t.eq(q[1].status, "pending")
		t.eq(q[1].note, nil)
	end)

	t.test("la cola: pendientes por orden de llegada; las decisiones viejas se recortan", function()
		local q = {}
		for i = 1, Submissions.KEEP_DONE + 10 do
			table.insert(q, { id = "d" .. i, userId = 1, status = "rejected", decidedAt = i })
		end
		table.insert(q, { id = "p2", userId = 2, status = "pending", at = 20 })
		table.insert(q, { id = "p1", userId = 3, status = "pending", at = 10 })
		q = Submissions.trim(q)
		local pending, done = Submissions.sorted(q)
		t.eq(#pending, 2)
		t.eq(pending[1].id, "p1")
		t.eq(#done, Submissions.KEEP_DONE)
		t.eq(done[1].id, "d" .. (Submissions.KEEP_DONE + 10), "la mas nueva arriba")
		t.eq(#Submissions.clean({ { id = 3 }, "x", { id = "ok", userId = 1, status = "pending" } }), 1)
	end)

	t.test("desafio diario: solo los marcados Diario si hay alguno; si no, todos", function()
		local levels = { "c", "a", "b" }
		local all = Daily.pool(levels, function()
			return false
		end)
		t.eq(#all, 3)
		t.eq(all[1], "a", "ordenados igual en todos los servidores")
		local only = Daily.pool(levels, function(id)
			return id == "b"
		end)
		t.eq(#only, 1)
		t.eq(only[1], "b")
		t.eq(#levels, 3, "no toca la lista original")
	end)
end
