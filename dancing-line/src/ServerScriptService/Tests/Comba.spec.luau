-- La Comba de los Golems (19/11/2026): las reglas del plan y el juicio de los
-- saltos (CombaPatrones, con RitmoCore de juez), como las del paquete.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")

return function(t)
	local Carpeta = Modules:WaitForChild("Minijuegos")
	local RC = require(Carpeta:WaitForChild("RitmoCore"))
	local P = require(Carpeta:WaitForChild("Comba"):WaitForChild("CombaPatrones"))

	-- un saltador que despega en el momento justo (objetivo - aire / 2) + err
	local function bot(plan, err, saltarSilencio)
		local s = {}
		for _, g in plan.golpes do
			local despegue = P.objetivo(plan, g) - P.aire(g.bpm) / 2 + err
			if g.tipo == "silencio" then
				if saltarSilencio == g.i then
					table.insert(s, despegue)
				end
			else
				table.insert(s, despegue)
			end
		end
		table.sort(s)
		return s
	end

	t.test("comba: el plan es el mismo con la misma semilla y el tempo sube hasta 150", function()
		local a, b = P.generar(1234), P.generar(1234)
		t.ok(#a.golpes == #b.golpes and #a.golpes > 50, "mismo número de golpes")
		local igual = true
		for i, g in a.golpes do
			if b.golpes[i].tipo ~= g.tipo or math.abs(b.golpes[i].t - g.t) > 1e-9 then
				igual = false
			end
		end
		t.ok(igual, "mismos golpes")
		local maxBpm = 0
		for _, g in a.golpes do
			maxBpm = math.max(maxBpm, g.bpm)
		end
		t.ok(maxBpm <= P.BPM_MAX and maxBpm > P.BPM_INICIO, "sube el tempo sin pasar del tope")
		-- calentamiento: las 3 primeras frases, solo saltos
		for _, g in a.golpes do
			if g.i <= P.GOLPES_CALENTAR then
				t.ok(g.tipo == "salto", "calentamiento sin silencios ni dobles")
			end
		end
		t.ok(a.golpes[1].bpm == P.BPM_INICIO and P.BPM_INICIO <= 70, "empieza despacio")
	end)

	t.test("comba: el saltador perfecto aguanta y saltar en un silencio elimina", function()
		for _, semilla in { 7, 99, 2026 } do
			local plan = P.generar(semilla)
			local e = P.evaluar(plan, bot(plan, 0), math.huge, RC)
			t.ok(e.eliminado == nil and e.saltos > 0, "perfecto sobrevive (" .. semilla .. ")")
			local tarde = P.evaluar(plan, bot(plan, 0.3), math.huge, RC)
			t.ok(tarde.eliminado ~= nil and tarde.eliminado.causa == "enredo", "a destiempo se enreda")
			local sil
			for _, g in plan.golpes do
				if g.tipo == "silencio" then
					sil = g
					break
				end
			end
			if sil then
				-- (19/11/2026) con 3 vidas: saltar en un silencio quita una, no echa
				local es = P.evaluar(plan, bot(plan, 0, sil.i), math.huge, RC)
				t.ok(es.eliminado == nil and es.tropiezos == 1 and es.vidas == P.VIDAS - 1, "saltar en el silencio quita una vida")
			end
			-- y no saltar en 3 golpes seguidos (después del calentamiento) echa
			local s = bot(plan, 0)
			local quitar = {}
			for k = 30, 32 do
				quitar[k] = true
			end
			local menos = {}
			for k, x in s do
				if not quitar[k] then
					table.insert(menos, x)
				end
			end
			local e3 = P.evaluar(plan, menos, math.huge, RC)
			t.ok(e3.eliminado ~= nil and e3.tropiezos == P.VIDAS, "tres fallos, fuera")
		end
	end)

	t.test("comba: el premio tiene tope y el rango sale bien", function()
		t.ok(P.score(1000, true) == P.SCORE_MAX, "tope")
		t.ok(P.score(10, false) == 5, "medio por salto")
		t.ok(P.rango(30, 1, 6) == "S", "último en pie = S")
		t.ok(P.rango(3, 5, 6) == "C", "pocos saltos = C")
	end)
end
