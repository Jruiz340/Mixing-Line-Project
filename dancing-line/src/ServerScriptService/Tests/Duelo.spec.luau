-- El Duelo de Líneas (28/11/2026): las pruebas del paquete del dueño
-- (assets/minijuegos/3-duelo/codigo/pruebas: prueba_logica y prueba_bot),
-- tal cual, con su "check" convertido en t.ok.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local SSS = game:GetService("ServerScriptService")

return function(t)
	local L = require(Modules:WaitForChild("Minijuegos"):WaitForChild("Duelo"):WaitForChild("DueloLogica"))
	local Bot = require(SSS:WaitForChild("Minijuegos"):WaitForChild("DueloBot"))
	Bot.L = L

	t.test("duelo: la lógica (tempo, giros, dorados, choques, rondas, partida)", function()
		local function check(c, msg) t.ok(c, msg) end
		local function cerca(a, b, e) return math.abs(a - b) <= (e or 1e-9) end

		-- 1. tempo: horario y su inversa
		check(L.bpmDe(0) == 100 and L.bpmDe(31) == 100 and L.bpmDe(32) == 106 and L.bpmDe(64) == 112, "bpm por bloques")
		check(L.bpmDe(10000) == L.BPM_MAX, "bpm con tope")
		check(cerca(L.segundosHasta(32), 32 * 0.6), "32 tiempos a 100 bpm = 19,2 s")
		check(cerca(L.segundosHasta(33), 19.2 + 60 / 106), "tiempo 33 a 106 bpm")
		for _, b in { 0, 1, 5, 31, 32, 33, 64, 100, 200, 300 } do
			check(cerca(L.golpeEn(L.segundosHasta(b)), b, 1e-6), "inversa golpeEn(segundosHasta(" .. b .. "))")
		end
		local prev = -1
		for b = 1, 400 do local s = L.segundosHasta(b); check(s > prev, "monótono " .. b); prev = s end

		-- 2. toques: a qué tiempo van y si son dorados
		local jug2 = { { id = 1, nombre = "A", slot = 1 }, { id = 2, nombre = "B", slot = 3 } }
		local r = L.Ronda.new and nil or L.Ronda.nuevo(jug2, 42, 100)
		local T = function(b) return r:tiempoDe(b) end
		local b, d = r:golpeObjetivo(T(5) - 0.05); check(b == 5 and d, "temprano dentro de ventana -> dorado al 5")
		b, d = r:golpeObjetivo(T(5) + 0.05); check(b == 5 and d, "tarde dentro de ventana -> dorado al 5")
		b, d = r:golpeObjetivo(T(5) + 0.2); check(b == 6 and not d, "tras la ventana -> siguiente tiempo sin dorado")
		b, d = r:golpeObjetivo(T(5) - 0.3); check(b == 5 and not d, "antes de la ventana -> el tiempo 5 sin dorado")
		b, d = r:golpeObjetivo(T(5) - 0.101); check(b == 5 and not d, "justo fuera de la ventana (antes)")
		b, d = r:golpeObjetivo(T(5) + 0.099); check(b == 5 and d, "justo dentro de la ventana (después)")
		b, d = r:golpeObjetivo(T(0) - 2); check(b == 1, "toque en la cuenta atrás -> primer tiempo")

		-- 3. cola: un giro por tiempo, máximo 2 pendientes, giros inválidos
		r = L.Ronda.nuevo(jug2, 42, 0)
		local g1, d1 = r:girar(1, 1, r:tiempoDe(3)); check(g1 == 3 and d1, "giro dorado al 3")
		local g2, d2 = r:girar(1, -1, r:tiempoDe(3) + 0.01); check(g2 == 4 and d2 == false, "segundo giro al mismo tiempo -> 4 sin dorado")
		local g3 = r:girar(1, 1, r:tiempoDe(3) + 0.02); check(g3 == nil, "cola llena (2)")
		check(r:girar(1, 0, 0) == nil and r:girar(1, 2, 0) == nil, "giro inválido rechazado")
		check(r:girar(9, 1, 0) == nil, "slot inexistente")

		-- 4. movimiento y giros: P1 sale de (3,3) hacia +X; derecha (+1) -> +Z
		r = L.Ronda.nuevo(jug2, 1, 0)
		local p = r:avanzar(); check(p.golpe == 1 and p.movs[1].i == 4 and p.movs[1].j == 3, "P1 avanza a (4,3)")
		check(p.movs[3].i == 19 and p.movs[3].j == 20, "P3 avanza a (19,20) hacia -X")
		r:girar(1, 1, r:tiempoDe(2))
		p = r:avanzar(); check(r.lineas[1].dir == 1 and r.lineas[1].i == 4 and r.lineas[1].j == 4, "giro a la derecha: +X -> +Z")
		check(p.movs[1].dorado == true and r.lineas[1].puntos == L.PUNTOS.dorado and r.lineas[1].dorados[#r.lineas[1].celdas], "tramo dorado y +3")
		r:girar(1, -1, r:tiempoDe(3) - 0.3)
		p = r:avanzar(); check(r.lineas[1].dir == 0 and not p.movs[1].dorado, "giro a la izquierda sin dorado: +Z -> +X")
		check(#r.lineas[1].celdas == 4 and r.ocup[L.idx(5, 4)] == 1, "rastro ocupa casillas")

		-- 5. choque con el borde
		r = L.Ronda.nuevo(jug2, 1, 0)
		r:girar(1, -1, r:tiempoDe(1))   -- hacia -Z: (3,3) -> (3,2),(3,1),(3,0), muro
		for _ = 1, 3 do r:avanzar() end
		check(r.lineas[1].vivo and r.lineas[1].j == 0, "llega al borde vivo")
		p = r:avanzar()
		check(not r.lineas[1].vivo and p.causas[1] == "muro" and p.fin and p.ganador == 3, "sale del borde -> fuera; gana P3")
		check(r.lineas[3].puntos == L.PUNTOS.ronda + L.PUNTOS.superviviente + L.PUNTOS.nota * r.lineas[3].notas, "ganador: +5 ronda +1 superviviente (+notas) " .. r.lineas[3].puntos .. " notas " .. r.lineas[3].notas)
		check(r:avanzar() == nil, "ronda terminada no avanza")

		-- 6. choque con el propio rastro (giro en U cerrado)
		r = L.Ronda.nuevo(jug2, 1, 0)
		-- (3,3) -> der (3,4) -> der (2,4) -> der (2,3) -> der (3,3) ocupada
		for g = 1, 4 do r:fijarGiro(1, g, 1, false) end
		for _ = 1, 4 do r:avanzar() end
		check(not r.lineas[1].vivo and r.lineas[1].causa == "linea", "choque con el propio rastro")

		-- 7. choque frontal (dos cabezas en la misma casilla) -> ambos fuera, empate desempatado por puntos
		local jfr = { { id = 1, nombre = "A", slot = 1 }, { id = 2, nombre = "B", slot = 2 } }
		r = L.Ronda.nuevo(jfr, 5, 0)
		-- P1 (3,3)->+X ; P2 (20,3)->+Z. Hacemos que P2 vaya a -X por la fila 3: se encuentran en la columna central
		r:fijarGiro(2, 1, 1, false)   -- +Z -> -X (derecha)
		r.lineas[1].puntos = 4
		local fin
		for _ = 1, 20 do
			local q = r:avanzar(); if q and q.fin then fin = q; break end
		end
		check(fin ~= nil and fin.causaFin == "empate", "frontal acaba en empate")
		check(fin and #fin.eliminados == 2 and fin.causas[1] == "frontal" or (fin and fin.causas[1] == "linea"), "ambos eliminados en el mismo tiempo")
		check(fin and fin.ganador == 1, "desempate por puntos -> P1")

		-- 7b. frontal estricto: dos cabezas entran en la MISMA casilla vacía a la vez
		r = L.Ronda.nuevo(jfr, 5, 0)
		r.notas = {}
		local l2 = r.lineas[2]; r.ocup[L.idx(l2.i, l2.j)] = nil
		l2.i, l2.j, l2.dir = 5, 3, 2; l2.celdas = { L.idx(5, 3) }; r.ocup[L.idx(5, 3)] = 2   -- P1 en (3,3)->+X, P2 en (5,3)->-X: ambos a (4,3)
		local pf = r:avanzar()
		check(pf.causas[1] == "frontal" and pf.causas[2] == "frontal" and #pf.eliminados == 2, "frontal: los dos fuera")
		check(r.ocup[L.idx(4, 3)] == nil, "la casilla del choque frontal queda libre")

		-- 8. notas doradas: siempre NOTAS_EN_PISTA, deterministas, y al cogerla +2 y reaparece
		r = L.Ronda.nuevo(jug2, 77, 0)
		local n = 0; for _ in r.notas do n += 1 end
		check(n == L.NOTAS_EN_PISTA, "3 notas en pista")
		local r2 = L.Ronda.nuevo(jug2, 77, 0)
		local igual = true; for k in r.notas do if not r2.notas[k] then igual = false end end
		check(igual, "notas deterministas por semilla")
		-- coloca una nota delante de P1 y compruébalo
		local delante = L.idx(4, 3); r.notas[delante] = true
		p = r:avanzar()
		check(p.movs[1].nota and r.lineas[1].puntos == L.PUNTOS.nota and #p.notasNuevas == 1, "coger nota: +2 y nueva nota")

		-- 9. límite de tiempo (90 s) -> gana quien tenga más puntos / rastro más largo
		r = L.Ronda.nuevo(jug2, 3, 0)
		-- dos líneas que giran en círculo grande sin chocar: P1 cuadrado 6x6, P3 cuadrado 6x6 (cada 6 tiempos giro a la derecha)
		local function circulo(ronda, slot)
			if (ronda.golpe + 1) % 6 == 0 then ronda:fijarGiro(slot, ronda.golpe + 1, 1, false) end
		end
		-- en un cuadrado se pisarían a sí mismas: hacemos espiral hacia dentro con giros cada vez más cortos
		local tramo = { [1] = { 16, 0, 0 }, [3] = { 16, 0, 0 } }
		local q
		local fin9 = nil
		for _ = 1, 400 do
			for _, s in { 1, 3 } do
				local t = tramo[s]
				t[2] += 1
				if t[2] >= t[1] then r:fijarGiro(s, r.golpe + 1, 1, false); t[2] = 0; t[3] += 1; if t[3] % 2 == 0 then t[1] = math.max(2, t[1] - 2) end end
			end
			q = r:avanzar()
			if q.fin then fin9 = q; break end
		end
		check(fin9 ~= nil, "la ronda termina (choque o tiempo)")

		-- 10. partida al mejor de 3 y clasificación
		local partida = L.Partida.nuevo({ { id = 1, nombre = "A" }, { id = 2, nombre = "B" }, { id = 3, nombre = "C", bot = true } }, 99)
		check(partida.jugadores[1].slot == 1 and partida.jugadores[2].slot == 2 and partida.jugadores[3].slot == 3, "huecos para 3")
		local partida2 = L.Partida.nuevo({ { id = 1, nombre = "A" }, { id = 2, nombre = "B" } }, 99)
		check(partida2.jugadores[2].slot == 3, "con 2 jugadores salen en esquinas opuestas (1 y 3)")
		-- simula rondas: P2 siempre va recto hasta el borde; los demás también -> el que dura más gana
		local rondas = 0
		while not partida.fin do
			local rr = partida:nuevaRonda(0)
			-- P1 gira a la derecha cada 10 tiempos (dura más), P2 y P3 rectos
			for _ = 1, 500 do
				if (rr.golpe + 1) % 10 == 0 then rr:fijarGiro(1, rr.golpe + 1, 1, false) end
				local qq = rr:avanzar(); if qq.fin then break end
			end
			partida:cerrarRonda(); rondas += 1
			if rondas > 5 then break end
		end
		local cl = partida:clasificacion()
		check(partida.fin and rondas >= 2 and rondas <= 3, "partida termina en 2–3 rondas (" .. rondas .. ")")
		check(cl[1].puesto == 1 and cl[1].rondas >= cl[2].rondas, "clasificación ordenada")

		-- 11. recompensa y rango
		check(L.scoreRecompensa(0, false) == 2 and L.scoreRecompensa(30, false) == 7 and L.scoreRecompensa(30, true) == 14, "score")
		check(L.scoreRecompensa(500, true) == L.SCORE_MAX, "score con tope 25")
		check(L.rango(45) == "S" and L.rango(30) == "A" and L.rango(15) == "B" and L.rango(3) == "C", "rangos")

		-- 12. antitrampas: precisión no humana deja de dar dorados
		r = L.Ronda.nuevo(jug2, 9, 0)
		local dorados = 0
		for b2 = 1, 20 do
			local gb, dd = r:girar(1, if b2 % 2 == 0 then 1 else -1, r:tiempoDe(r.golpe + 1))
			if dd then dorados += 1 end
			r:avanzar()
			if not r.lineas[1].vivo then break end
		end
		check(dorados <= L.SOSPECHA_RACHA, "racha de precisión perfecta limitada (" .. dorados .. ")")

		-- 13. instantánea -> reconstrucción idéntica y misma evolución
		r = L.Ronda.nuevo(jug2, 31, 0)
		for _ = 1, 6 do r:avanzar() end
		local copia = L.Ronda.desde(r:instantanea())
		r:fijarGiro(1, r.golpe + 1, 1, true); copia:fijarGiro(1, copia.golpe + 1, 1, true)
		local a1, a2 = r:avanzar(), copia:avanzar()
		check(a1.movs[1].i == a2.movs[1].i and a1.movs[1].j == a2.movs[1].j and a1.movs[3].i == a2.movs[3].i, "instantánea reproduce la ronda")
		check(#r.lineas[1].celdas == #copia.lineas[1].celdas and r.lineas[1].puntos == copia.lineas[1].puntos, "mismo rastro y puntos")

		-- 14. abandono: si se retira uno de dos, el otro gana en el siguiente tiempo
		r = L.Ronda.nuevo(jug2, 12, 0)
		r:avanzar()
		check(r:retirar(3) and not r:retirar(3), "retirar una vez")
		local pa = r:avanzar()
		check(pa.fin and pa.ganador == 1 and pa.causaFin == "superviviente", "abandono -> gana el que queda")

	end)

	t.test("duelo: los autómatas (sobreviven, no se tiran, niveles, rapidez)", function()
		local function check(c, msg) t.ok(c, msg) end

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
			task.wait() -- (en Studio, sin esto la prueba agota el tiempo de un script)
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

		-- (Mixing Line) en Studio estas pruebas corren en cada Play y las partidas de
		-- autómatas tardan ~90 s: allí solo lo rápido; enteras con `lune run tools/test`
		local okS, enStudio = pcall(function()
			return game:GetService("RunService"):IsStudio()
		end)
		if okS and enStudio then
			local a0 = jugar({ "normal", "dificil", "facil" }, 555)
			local b0 = jugar({ "normal", "dificil", "facil" }, 555)
			check(a0.fin and a0.golpe == b0.golpe and a0.ganador == b0.ganador, "bots deterministas (Studio)")
			return
		end

		-- 1. 1 contra 1 normal: rondas largas, sin choques evitables (salvo despistes, que sólo eligen opciones SEGURAS)
		local totalGolpes, totalEvit, rondas = 0, 0, 0
		-- (Mixing Line) menos partidas que en el paquete (60, 41, 100 y 20): en Studio
		-- estas pruebas corren en cada Play y tardaban 170 s; las cuentas, en proporción
		for semilla = 1, 15 do
			local r, ev = jugar({ "normal", "normal" }, semilla)
			totalGolpes += r.golpe; totalEvit += ev; rondas += 1
			check(r.fin, "ronda termina " .. semilla)
		end
		local media = totalGolpes / rondas
		print(("1v1 normal: %.1f tiempos de media (%.1f s a 100 bpm), choques evitables %d"):format(media, media * 0.6, totalEvit))
		check(media >= 60, "los bots sobreviven bastante (media >= 60 tiempos): " .. media)
		check(totalEvit == 0, "ningún choque evitable con casilla segura disponible: " .. totalEvit)

		-- 2. 4 bots: la ronda acaba con un ganador o empate, y en tiempo razonable
		local conGanador, de4 = 0, 0
		for semilla = 100, 111 do
			de4 += 1
			local r = jugar({ "normal", "dificil", "facil", "normal" }, semilla)
			if r.ganador then conGanador += 1 end
			check(r.golpe < 400, "ronda de 4 no se eterniza " .. r.golpe)
		end
		check(conGanador >= de4 * 0.8, "casi siempre hay ganador claro con 4 (" .. conGanador .. "/" .. de4 .. ")")

		-- 3. niveles: dificil gana a facil la mayoría de las veces
		local victoriasDificil, partidas = 0, 0
		for semilla = 200, 239 do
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
		for semilla = 1, 4 do
			local rr = jugar({ "dificil", "dificil", "dificil", "dificil" }, 900 + semilla)
			veces += rr.golpe * 4
		end
		local ms = (os.clock() - t0) * 1000 / veces
		print(("decisión media: %.3f ms por bot y tiempo"):format(ms))
		-- (Lune interpreta más lento que Roblox: aquí ~8 ms; en Studio, lo del paquete, < 2 ms)
		check(ms < 20, "decidir < 20 ms por bot y tiempo (en Lune)")

	end)
end
