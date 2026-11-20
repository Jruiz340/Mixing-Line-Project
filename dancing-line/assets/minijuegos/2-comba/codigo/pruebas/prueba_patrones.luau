-- Pruebas de CombaPatrones (+ RitmoCore real del Tambor como juez). Ejecutar:  luau prueba_patrones.luau
local P = require("../CombaPatrones")
local RC = require("../../../1-tambor/codigo/RitmoCore")
local fallos, ok = 0, 0
local function check(c, msg) if c then ok += 1 else fallos += 1; print("FALLO: " .. msg) end end
local TAU = 2 * math.pi
local function modTau(a) local m = a % TAU; return math.min(m, TAU - m) end

for _, semilla in { 1, 7, 12345, 99991, 2026 } do
	local plan = P.generar(semilla)
	local plan2 = P.generar(semilla)
	-- determinismo
	local igual = #plan.golpes == #plan2.golpes
	for i, g in plan.golpes do if plan2.golpes[i].tipo ~= g.tipo or plan2.golpes[i].t ~= g.t then igual = false end end
	check(igual, "determinista " .. semilla)
	-- estructura
	local c = { salto = 0, silencio = 0, doble = 0 }
	local bpmMax, sube = 0, 0
	for i, g in plan.golpes do
		c[g.tipo] += 1; bpmMax = math.max(bpmMax, g.bpm)
		if g.tempoSube then sube += 1 end
		if i <= P.GOLPES_CALENTAR then check(g.tipo == "salto", "calentamiento sin silencios/dobles") end
		if i > 1 then
			check(g.t > plan.golpes[i - 1].t, "tiempos crecientes")
			check(not (g.tipo == "silencio" and plan.golpes[i - 1].tipo == "silencio"), "sin silencios seguidos")
		end
		-- ángulo en el golpe: abajo (salto/doble) o arriba (silencio)
		local a = P.angulo(plan, g.t)
		if g.tipo == "silencio" then check(math.abs(modTau(a) - math.pi) < 1e-6, "silencio = cuerda arriba " .. i)
		else check(modTau(a) < 1e-6, "golpe = cuerda abajo " .. i .. " " .. a) end
	end
	check(bpmMax == P.BPM_MAX, "llega al tempo máximo")
	check(c.silencio > 10 and c.doble > 3, "hay silencios y dobles")
	check(plan.duracion <= P.DURACION_MAX and plan.duracion > P.DURACION_MAX - 1, "dura ~120 s")
	-- tempo sube cada 8 saltos
	local n = 0
	for _, g in plan.golpes do
		if g.tipo ~= "silencio" then n += 1 end
		check(g.tempoSube == (g.tipo ~= "silencio" and n % 8 == 0 and g.bpm < P.BPM_MAX), "tempo cada 8 saltos")
	end
	-- ángulo continuo, no decreciente, y pases = cruces por abajo
	local prev = P.angulo(plan, -1)
	local cruces = 0
	local t = -1
	local maxPaso = 0
	while t < plan.duracion do
		t += 0.002
		local a = P.angulo(plan, t)
		check(a >= prev - 1e-9, "cuerda no retrocede")
		maxPaso = math.max(maxPaso, a - prev)
		if t > 0.001 and math.floor(a / TAU + 1e-7) > math.floor(prev / TAU + 1e-7) then cruces += 1 end
		prev = a
	end
	check(maxPaso < 0.5, "cuerda continua (paso máx " .. maxPaso .. ")")
	check(cruces == #plan.pases - 1, ("pases %d vs cruces %d"):format(#plan.pases, cruces))
	for _, p in plan.pases do check(modTau(P.angulo(plan, p.t)) < 1e-6, "pase con cuerda abajo") end

	-- jugador perfecto: despega objetivo - aire/2 -> sobrevive todo
	local function bot(err, saltarSilencio, saltarseGolpe)
		local s = {}
		for _, g in plan.golpes do
			local obj = P.objetivo(plan, g)
			local despegue = obj - P.aire(g.bpm) / 2 + (if type(err) == "function" then err(g) else err)
			if g.tipo == "silencio" then
				if saltarSilencio == g.i then table.insert(s, despegue) end
			elseif saltarseGolpe ~= g.i then
				table.insert(s, despegue)
			end
		end
		table.sort(s)
		return s
	end
	local e = P.evaluar(plan, bot(0), math.huge, RC)
	check(e.eliminado == nil, "perfecto sobrevive")
	check(e.saltos == c.salto + c.doble and e.perfectos == e.saltos, "perfecto: todos perfectos")
	check(e.silencios == c.silencio, "silencios superados")
	-- sin RC (juez interno) da lo mismo
	local e2 = P.evaluar(plan, bot(0), math.huge)
	check(e2.saltos == e.saltos and e2.eliminado == nil, "juez interno = RitmoCore")
	-- error de 0.09 s -> 'bien' en saltos normales, sobrevive mientras el doble lo permita (0.08 bien, 0.11+ justo)
	local eb = P.evaluar(plan, bot(0.09), math.huge, RC)
	check(eb.eliminado == nil and eb.bien > 0, "error 0.09 s sobrevive")
	-- error enorme -> enredo en el primer golpe
	local ee = P.evaluar(plan, bot(0.3), math.huge, RC)
	check(ee.eliminado ~= nil and ee.eliminado.golpe == 1 and ee.eliminado.causa == "enredo", "a destiempo = enredo")
	-- salta en el 1er silencio
	local sil
	for _, g in plan.golpes do if g.tipo == "silencio" then sil = g; break end end
	local es = P.evaluar(plan, bot(0, sil.i), math.huge, RC)
	check(es.eliminado and es.eliminado.causa == "silencio" and es.eliminado.golpe == sil.i, "saltar en silencio elimina")
	check(es.saltos == sil.saltoN, "saltos contados hasta el silencio")
	-- se salta el golpe 20 -> enredo en el 20
	local tgt = 20
	while plan.golpes[tgt].tipo == "silencio" do tgt += 1 end
	local eo = P.evaluar(plan, bot(0, nil, tgt), math.huge, RC)
	check(eo.eliminado and eo.eliminado.golpe == tgt and eo.eliminado.causa == "enredo", "no saltar = enredo")
	-- 'hasta' parcial: sólo juzga golpes vencidos
	local ep = P.evaluar(plan, bot(0), 10, RC)
	check(ep.eliminado == nil and ep.saltos > 5 and ep.saltos < 20, "evaluación parcial")
	-- física: tiempo en el suelo entre saltos seguidos >= 0.2 del tiempo (Humanoid puede volver a saltar)
	local s = bot(0)
	local minSuelo = math.huge
	for k = 2, #s do
		local g = plan.golpes[P.golpeEn(plan, s[k - 1] + P.aire(P.BPM_MAX) / 2 - 0.01)]
		local suelo = s[k] - (s[k - 1] + P.aire(g.bpm))
		minSuelo = math.min(minSuelo, suelo / g.beat)
	end
	check(minSuelo >= 0.2, "tiempo en el suelo entre saltos (mín " .. string.format("%.2f", minSuelo) .. " tiempos)")
	-- doble: el salto cubre los dos pases
	for _, g in plan.golpes do
		if g.tipo == "doble" then
			local obj = P.objetivo(plan, g); local m = P.aire(g.bpm) / 2
			local a, b
			for _, p in plan.pases do if p.golpe == g.i then if a then b = p.t else a = p.t end end end
			check(a and b and a > obj - m and b < obj + m, "doble cubierto en el aire")
		end
	end
	-- fase y frase del HUD
	local h = P.fraseHUD(plan, 30)
	check(#h.tipos == 8 and h.activa >= 1 and h.activa <= 8, "frase HUD")
	check(math.abs(P.fase(plan, 0)) < 1e-9, "fase 0 en t0")
	print(("semilla %6d: %d golpes (%d saltos, %d silencios, %d dobles), %d pases, %d subidas de tempo, %.1f s"):format(
		semilla, #plan.golpes, c.salto, c.silencio, c.doble, #plan.pases, sube, plan.duracion))
end

-- alturas de salto y puntos
check(math.abs(P.alturaSalto(90) - 196.2 * 0.4 ^ 2 / 8) < 1e-9, "JumpHeight a 90 bpm")
print(("JumpHeight: 90 bpm %.2f studs · 150 bpm %.2f studs"):format(P.alturaSalto(90), P.alturaSalto(150)))
check(P.score(100, true) == 24 and P.score(10, false) == 5 and P.score(10, true) == 11, "score con tope 24")
check(P.rango(30, 1, 6) == "S" and P.rango(30, 1, 1) ~= "S" and P.rango(30, 1, 1, true) == "S", "rango S")
check(P.rango(20, 2, 8) == "A" and P.rango(20, 5, 12) == "B" and P.rango(3, 9, 12) == "C", "rangos A/B/C")
-- RitmoCore sigue siendo el núcleo: reloj y juez
local j = RC.Juez.nuevo(0.1, P.ventanas(120))
check(j:juzgar(1.15, 1.0).tipo == "perfecto", "RC.Juez con ventanas de la comba y offset")
print(("\n%d comprobaciones OK, %d fallos"):format(ok, fallos))
if fallos > 0 then error("pruebas fallidas") end
