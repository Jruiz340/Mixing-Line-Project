-- Pruebas de DueloBot: partidas bot contra bot, supervivencia, seguridad de las decisiones, niveles y rendimiento.
-- Ejecutar:  luau prueba_bot.luau
local L = require("../DueloLogica")
local Bot = require("../DueloBot")
Bot.L = L
local fallos, ok = 0, 0
local function check(c, msg) if c then ok += 1 else fallos += 1; print("FALLO: " .. msg) end end

-- ¿existía una casilla segura (libre y dentro) que el bot no eligió, si chocó?
local function haySegura(ronda, slot)
	local ln = ronda.lineas[slot]
	for _, g in { 0, -1, 1 } do
		local d = L.DIRS[L.girarDir(ln.dir, g)]
		local ni, nj = ln.i + d[1], ln.j + d[2]
		if L.dentro(ni, nj) and not ronda.ocup[L.idx(ni, nj)] then return true end
	end
	return false
end

-- juega una ronda entera con bots en todos los huecos; devuelve ronda, golpes y nº de choques evitables
local function jugar(niveles, semilla)
	local jug = {}
	local huecos = L.HUECOS[#niveles]
	for n, nv in niveles do table.insert(jug, { id = -n, nombre = "Bot" .. n, bot = true, nivel = nv, slot = huecos[n] }) end
	local ronda = L.Ronda.nuevo(jug, semilla, 0)
	local rng = L.Rng.nuevo(semilla + 17)
	local evitables = 0
	local dorados = 0
	while not ronda.fin do
		local decision = {}
		for _, s in ronda.orden do
			local ln = ronda.lineas[s]
			if ln.vivo then
				local giro, dorado = Bot.decidir(ronda, s, ln.nivel, rng)
				decision[s] = giro
				if giro ~= 0 then ronda:fijarGiro(s, ronda.golpe + 1, giro, dorado) end
			end
		end
		local seguras = {}
		for _, s in ronda.orden do if ronda.lineas[s].vivo then seguras[s] = haySegura(ronda, s) end end
		local p = ronda:avanzar()
		for _, s in p.eliminados do
			-- un choque «linea»/«muro» con casilla segura disponible es un error del bot (los frontales no son evitables con certeza)
			if p.causas[s] ~= "frontal" and seguras[s] then
				-- comprobar si la casilla elegida era realmente mortal ANTES (no por otro que entró a la vez: eso sería frontal)
				evitables += 1
			end
		end
		for _, m in p.movs do if m.dorado then dorados += 1 end end
		if ronda.golpe > 2000 then break end
	end
	return ronda, evitables, dorados
end

-- 1. 1 contra 1 normal: rondas largas, sin choques evitables (salvo despistes, que sólo eligen opciones SEGURAS)
local totalGolpes, totalEvit, rondas = 0, 0, 0
for semilla = 1, 60 do
	local r, ev = jugar({ "normal", "normal" }, semilla)
	totalGolpes += r.golpe; totalEvit += ev; rondas += 1
	check(r.fin, "ronda termina " .. semilla)
end
local media = totalGolpes / rondas
print(("1v1 normal: %.1f tiempos de media (%.1f s a 100 bpm), choques evitables %d"):format(media, media * 0.6, totalEvit))
check(media >= 60, "los bots sobreviven bastante (media >= 60 tiempos): " .. media)
check(totalEvit == 0, "ningún choque evitable con casilla segura disponible: " .. totalEvit)

-- 2. 4 bots: la ronda acaba con un ganador o empate, y en tiempo razonable
local conGanador = 0
for semilla = 100, 140 do
	local r = jugar({ "normal", "dificil", "facil", "normal" }, semilla)
	if r.ganador then conGanador += 1 end
	check(r.golpe < 400, "ronda de 4 no se eterniza " .. r.golpe)
end
check(conGanador >= 35, "casi siempre hay ganador claro con 4 (" .. conGanador .. "/41)")

-- 3. niveles: dificil gana a facil la mayoría de las veces
local victoriasDificil, partidas = 0, 0
for semilla = 200, 299 do
	local r = jugar({ "dificil", "facil" }, semilla)
	if r.ganador then
		partidas += 1
		if r.lineas[r.ganador].nivel == "dificil" then victoriasDificil += 1 end
	end
end
print(("dificil vs facil: %d / %d"):format(victoriasDificil, partidas))
check(victoriasDificil >= partidas * 0.6, "dificil gana >= 60 % a facil")

-- 4. dorados según nivel
local _, _, dF = jugar({ "facil", "facil" }, 7)
local _, _, dD = jugar({ "dificil", "dificil" }, 7)
check(dD >= dF, "dificil hace al menos tantos dorados como facil (" .. dD .. " vs " .. dF .. ")")

-- 5. determinismo: misma semilla -> misma ronda
local a = jugar({ "normal", "dificil", "facil" }, 555)
local b = jugar({ "normal", "dificil", "facil" }, 555)
check(a.golpe == b.golpe and a.ganador == b.ganador, "bots deterministas")

-- 6. situaciones concretas: delante del muro gira; en un pasillo sin salida elige el lado con más espacio
local jug = { { id = -1, nombre = "B", bot = true, nivel = "normal", slot = 1 }, { id = -2, nombre = "C", bot = true, slot = 3 } }
local r = L.Ronda.nuevo(jug, 1, 0)
local ln = r.lineas[1]
r.ocup[L.idx(ln.i, ln.j)] = nil
ln.i, ln.j, ln.dir = 23, 10, 0; r.ocup[L.idx(23, 10)] = 1     -- pegado al borde +X mirando a +X
local giro = Bot.decidir(r, 1, "normal", L.Rng.nuevo(3))
check(giro ~= 0, "frente al muro, gira")
-- pared de rastro a la izquierda (-Z) que cierra una bolsa pequeña: debe girar a la derecha (+Z, espacio grande)
r = L.Ronda.nuevo(jug, 1, 0); ln = r.lineas[1]
r.ocup[L.idx(ln.i, ln.j)] = nil
ln.i, ln.j, ln.dir = 10, 2, 0; r.ocup[L.idx(10, 2)] = 1
r.ocup[L.idx(11, 2)] = 3                                       -- bloqueo delante
for i = 8, 12 do r.ocup[L.idx(i, 0)] = 3 end                    -- la bolsa de arriba (j=0..1) es pequeña y cerrada
r.ocup[L.idx(9, 1)] = 3; r.ocup[L.idx(12, 1)] = 3
giro = Bot.decidir(r, 1, "normal", L.Rng.nuevo(4))
check(giro == 1, "elige el lado con más espacio (derecha, +Z): " .. giro)

-- 7. rendimiento: decisión de 3 bots en una pista a medio llenar
local t0 = os.clock()
local veces = 0
for semilla = 1, 20 do
	local rr = jugar({ "dificil", "dificil", "dificil", "dificil" }, 900 + semilla)
	veces += rr.golpe * 4
end
local ms = (os.clock() - t0) * 1000 / veces
print(("decisión media: %.3f ms por bot y tiempo"):format(ms))
check(ms < 2.0, "decidir < 2 ms por bot y tiempo")

print(("prueba_bot: %d ok, %d fallos"):format(ok, fallos))
if fallos > 0 then error("fallos") end
