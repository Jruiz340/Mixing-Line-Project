-- Simulación de rondas completas en el servidor (CombaRonda) con bots que fallan en momentos distintos.
local P = require("../CombaPatrones")
local R = require("../CombaRonda")
local fallos, ok = 0, 0
local function check(c, msg) if c then ok += 1 else fallos += 1; print("FALLO: " .. msg) end end

-- bot: despegues perfectos (con ruido) hasta su golpe de fallo; 'modo' = "silencio" salta en el primer silencio tras ese golpe
local function despeguesBot(plan, falla, modo, ruido, semilla)
	local r = P.rng(semilla)
	local s = {}
	for _, g in plan.golpes do
		local d = P.objetivo(plan, g) - P.aire(g.bpm) / 2 + (r.n() * 2 - 1) * ruido
		if g.tipo == "silencio" then
			if modo == "silencio" and falla and g.i >= falla then table.insert(s, d); break end
		else
			if modo == "omite" and falla and g.i >= falla then break end
			table.insert(s, d)
		end
	end
	return s
end

local function simular(n, fallan, semillaRonda)
	local ronda = R.nuevo(function() return semillaRonda end)
	local ahora = 1000
	local eventos = {}
	local function paso(dt)
		ahora += dt
		for _, e in ronda:actualizar(ahora) do table.insert(eventos, e) end
	end
	for k = 1, n do check(ronda:unirse("J" .. k, "Bot" .. k, ahora) == true, "unirse") end
	check(ronda:unirse("J1", "Bot1", ahora) == true and #ronda.cola == n, "unirse dos veces no duplica")
	while ronda.estado == "espera" do paso(0.1) end
	local ini = eventos[#eventos]
	check(ini.tipo == "inicio" and #ini.jugadores == n, "evento inicio")
	check(math.abs(ini.t0 - ahora - R.PREPARACION) < 1e-9, "t0 = ahora + preparación")
	check(ronda:unirse("tarde", "Tarde", ahora) == false, "no se entra con la ronda en marcha")
	local plan = P.generar(ini.semilla)
	local bots = {}
	for k = 1, n do
		local f = fallan[k]
		bots[k] = { id = "J" .. k, s = despeguesBot(plan, f and f[1], f and f[2], 0.05, k * 17), idx = 1 }
	end
	-- bucle: cada bot manda sus despegues cuando ocurren (latencia 0.12 s), el servidor actualiza a 10 Hz
	while ronda.estado == "juego" do
		local t = ahora - ronda.t0
		for _, b in bots do
			while b.s[b.idx] and b.s[b.idx] <= t - 0.12 do ronda:salto(b.id, b.s[b.idx], ahora); b.idx += 1 end
		end
		paso(0.1)
	end
	local fin = eventos[#eventos]
	check(fin.tipo == "fin", "termina con 'fin'")
	return fin, eventos, ronda
end

-- 1) 12 jugadores, 11 fallan en golpes distintos; gana el que no falla
do
	local fallan = {}
	for k = 1, 11 do fallan[k] = { 20 + k * 9, (k % 2 == 0) and "silencio" or "omite" } end
	local fin, eventos, ronda = simular(12, fallan, 4242)
	check(#fin.ganadores == 1 and fin.ganadores[1] == "J12", "gana el último en pie")
	local c = fin.clasificacion
	check(c[1].id == "J12" and c[1].puesto == 1 and c[1].ganador and c[1].rango == "S", "1º = J12, rango S")
	local puestos = {}
	for _, e in c do puestos[e.puesto] = (puestos[e.puesto] or 0) + 1 end
	local elim = 0
	for _, e in eventos do if e.tipo == "eliminado" then elim += 1; check(e.puesto ~= nil, "eliminado con puesto") end end
	check(elim == 11, "11 eliminados (" .. elim .. ")")
	for _, e in c do
		check(e.score == P.score(e.saltos, e.ganador) and e.score <= 24, "score validado <= 24")
		check(ronda:scoreMaximo(e.id) == e.score, "scoreMaximo")
	end
	check(fin.record.saltos == c[1].saltos and fin.nuevoRecord, "récord del servidor")
	print(("12 jugadores: gana %s con %d saltos (score %d) · último eliminado %s puesto %d · récord %d"):format(
		c[1].nombre, c[1].saltos, c[1].score, c[2].nombre, c[2].puesto, fin.record.saltos))
	-- vuelve a la cola tras R.FIN
	local t = ronda.tFin
	local vuelta = false
	for i = 1, 100 do for _, e in ronda:actualizar(t + i * 0.1) do if e.tipo == "espera" then vuelta = true end end end
	check(vuelta and ronda.estado == "espera", "vuelve a 'espera'")
end

-- 2) dos caen en el mismo golpe siendo los últimos -> empate, comparten puesto 1
do
	local fin = simular(3, { { 30, "omite" }, { 60, "omite" }, { 60, "omite" } }, 777)
	check(#fin.ganadores == 2, "empate de dos (" .. #fin.ganadores .. ")")
	check(fin.clasificacion[1].puesto == 1 and fin.clasificacion[2].puesto == 1 and fin.clasificacion[3].puesto == 3, "puestos de empate")
end

-- 3) solo: juega contra el récord hasta que falla
do
	local fin = simular(1, { { 50, "silencio" } }, 99)
	local c = fin.clasificacion[1]
	check(c.causa == "silencio" and c.puesto == 1 and not c.ganador, "solo: termina al enredarse, sin bono de ganador")
	check(c.rango == "S", "solo: récord nuevo = rango S")
	print(("solo: %d saltos, causa %s, rango %s, score %d"):format(c.saltos, c.causa, c.rango, c.score))
end

-- 4) nadie falla -> la ronda acaba a los ~120 s y ganan todos los que siguen en pie
do
	local fin = simular(4, {}, 31337)
	check(#fin.ganadores == 4, "fin por tiempo: 4 ganadores")
end

-- 5) anti-trampas: saltos del futuro y ráfagas se rechazan; abandonar elimina
do
	local ronda = R.nuevo(function() return 5 end)
	ronda:unirse("A", "A", 0); ronda:unirse("B", "B", 0)
	local i = 0
	while ronda.estado == "espera" do i += 1; ronda:actualizar(i * 0.1) end
	local ahora = ronda.t0 + 2          -- (sin actualizar: sólo se prueban las validaciones de entrada)
	check(ronda:salto("A", 5, ahora) == false, "salto del futuro rechazado")
	check(ronda:salto("A", 1.0, ahora) == true and ronda:salto("A", 1.05, ahora) == false, "ráfaga rechazada")
	ronda:salir("B", ahora)
	check(ronda.jugadores.B.vivo == false and ronda.jugadores.B.causa == "abandono", "abandonar = eliminado")
end

print(("\n%d comprobaciones OK, %d fallos"):format(ok, fallos))
if fallos > 0 then error("pruebas fallidas") end
