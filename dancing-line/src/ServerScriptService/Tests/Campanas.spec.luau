-- La Campanería (28/11/2026): la prueba de la lógica del paquete del dueño
-- (assets/minijuegos/5-campanas/codigo/pruebas/prueba_logica), tal cual. Son
-- ~9.900 comprobaciones: se cuentan aquí y se informa de los fallos de una vez.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")

return function(t)
	local L = require(Modules:WaitForChild("Minijuegos"):WaitForChild("Campanas"):WaitForChild("CampanasLogica"))

	t.test("campanas: canciones, juez, notas largas, autómata, coro, armonía y premio", function()
		local fallos, ok = {}, 0
		local function check(c, msg)
			if c then
				ok += 1
			elseif #fallos < 10 then
				table.insert(fallos, tostring(msg))
			end
		end
		local function cerca(a, b, e) return math.abs(a - b) <= (e or 1e-9) end

		-- 1. canciones: 50-75 s, frases de 16, notas ordenadas, sin la misma campana dos veces a la vez, todas las campanas con trabajo
		for id = 1, 3 do
			local P = L.partitura(id)
			local cn = P.cancion
			check(P.duracion >= 50 and P.duracion <= 75, ("canción %d dura %.1f s (50-75)"):format(id, P.duracion))
			for k, fr in cn.frases do
				check(#fr == 2, ("canción %d frase %d: dos líneas"):format(id, k))
				check(#fr[1] == 16 and (#fr[2] == 16 or #fr[2] == 0), ("canción %d frase %d: 16 medios tiempos"):format(id, k))
				for _, linea in fr do
					check(linea:sub(1, 1) ~= "=", ("canción %d frase %d: «=» sin nota previa"):format(id, k))
					check(not linea:find("[^1-6=%.]"), ("canción %d frase %d: caracteres válidos"):format(id, k))
				end
			end
			local prev = -math.huge
			local ocupada: { [number]: number } = {}       -- campana -> golpe en que queda libre
			for i, n in P.notas do
				check(n.i == i, "índice global")
				check(n.g >= prev, ("canción %d nota %d ordenada"):format(id, i))
				check(n.g >= cn.intro and n.g + n.dur <= P.golpes - cn.final + 1e-9, ("canción %d nota %d dentro de las frases"):format(id, i))
				check(n.campana >= 1 and n.campana <= 6, "campana válida")
				check((ocupada[n.campana] or -1) <= n.g + 1e-9, ("canción %d nota %d: la campana %d no suena dos veces a la vez"):format(id, i, n.campana))
				ocupada[n.campana] = n.g + n.dur
				check(n.sostenida == (n.dur >= 1), "sostenida = dura >= 1 tiempo")
				check(n.frase == math.floor((n.g - cn.intro) / 8) + 1, ("canción %d nota %d en su frase"):format(id, i))
				prev = n.g
			end
			for c = 1, 6 do
				check(#P.porCampana[c] >= 6, ("canción %d: la campana %d tiene %d notas (>= 6)"):format(id, c, #P.porCampana[c]))
			end
			local largas = 0
			for _, n in P.notas do if n.sostenida then largas += 1 end end
			check(largas >= 3, ("canción %d tiene notas largas (%d)"):format(id, largas))
			check(L.partitura(id) == P, "caché de partitura")
			check(P.frases == #cn.frases, "nº de frases")
		end
		check(L.CANCIONES[1].bpm == 100 and L.CANCIONES[2].bpm == 84 and L.CANCIONES[3].bpm == 126, "bpm de las canciones")
		local function densidad(id) local P = L.partitura(id); return #P.notas / P.duracion end
		check(densidad(3) > densidad(1) and densidad(1) > densidad(2), "la tarantela es la más densa y el alba la más tranquila")
		-- notas largas concretas: canción 1 frase 1 «6===» = 2 tiempos
		local P1 = L.partitura(1)
		local n6 = P1.porCampana[6][1]
		check(n6.g == 8 + 6 and n6.dur == 2 and n6.sostenida, "6=== dura 2 tiempos")
		local n1 = P1.porCampana[1][1]
		check(n1.g == 8 and n1.dur == 0.5 and not n1.sostenida, "nota corta")

		-- 2. canción del día
		check(L.cancionDelDia(0) == 1 and L.cancionDelDia(86400) == 2 and L.cancionDelDia(86400 * 2 + 5) == 3 and L.cancionDelDia(86400 * 3) == 1, "rotación diaria")

		-- 3. juez
		check(L.juzgar(0) == "perfecto" and L.juzgar(0.05) == "perfecto" and L.juzgar(-0.07) == "bien" and L.juzgar(0.14) == "justo", "ventanas")
		check(L.juzgar(0.16) == "fallo" and L.juzgar(0.2, true) == "justo", "fuera de ventana / amplia")
		local _, p3 = L.juzgar(0); local _, p2 = L.juzgar(0.08); local _, p1 = L.juzgar(0.12)
		check(p3 == 3 and p2 == 2 and p1 == 1, "puntos por ventana")

		-- 4. campanero: toque perfecto, vacío, fallo por caducar, nota larga sostenida y soltada
		local P = L.partitura(1)
		local b = P.beat
		local c1 = L.Campanero.nuevo(1, 1)
		local r = c1:tanir(n1.g * b + 0.01)
		check(r.tipo == "perfecto" and r.puntos == 3 and r.nota == n1.i and r.campana == 1, "toque perfecto")
		check(c1:tanir(n1.g * b + 0.02).tipo == "vacio", "segundo toque sobre la misma nota = vacío")
		check(c1.cuenta.vacio == 1 and c1.puntos == 3, "vacío no penaliza")
		local c1b = L.Campanero.nuevo(1, 1)
		local cad = c1b:caducar(n1.g * b + 0.2)
		check(#cad == 1 and cad[1].tipo == "fallo" and c1b.siguiente == 2, "caducar marca fallo")
		check(#c1b:caducar(n1.g * b + 0.2) == 0, "no caduca dos veces")
		local c1c = L.Campanero.nuevo(1, 1)
		check(#c1c:caducar(n1.g * b + 0.2, L.GRACIA) == 0, "la gracia retrasa el caducado")
		-- nota larga
		local c6 = L.Campanero.nuevo(1, 6)
		local r6 = c6:tanir(n6.g * b)
		check(r6.tipo == "perfecto" and r6.sostenida and c6.manteniendo ~= nil, "empieza nota larga")
		local s6 = c6:soltar((n6.g + n6.dur) * b - 0.05)
		check(s6 ~= nil and s6.tipo == "sostenida" and c6.puntos == 4, "soltar cerca del final = sostenida (+1)")
		local c6b = L.Campanero.nuevo(1, 6)
		c6b:tanir(n6.g * b)
		local s6b = c6b:soltar(n6.g * b + 0.3)
		check(s6b ~= nil and s6b.tipo == "soltada" and c6b.puntos == 3, "soltar pronto = soltada (sin +1)")
		local c6c = L.Campanero.nuevo(1, 6)
		c6c:tanir(n6.g * b)
		local auto = c6c:caducar((n6.g + n6.dur) * b + 0.01)
		check(#auto == 1 and auto[1].tipo == "sostenida" and c6c.manteniendo == nil, "mantener más allá del final cierra como sostenida")
		check(c6c:soltar((n6.g + n6.dur) * b + 0.5) == nil, "soltar sin nota en curso")
		-- fallo por error grande dentro de la búsqueda: no hay (fuera de ventana = vacío)
		local c2 = L.Campanero.nuevo(1, 2)
		check(c2:tanir(0).tipo == "vacio", "tañer en la intro = vacío")
		-- precisión perfecta de una campana entera
		for camp = 1, 6 do
			for id = 1, 3 do
				local Pp = L.partitura(id)
				local cc = L.Campanero.nuevo(id, camp)
				for _, n in Pp.porCampana[camp] do
					cc:tanir(n.g * Pp.beat)
					if n.sostenida then cc:soltar((n.g + n.dur) * Pp.beat) end
				end
				check(cerca(cc:precision(), 1), ("canción %d campana %d: precisión perfecta = 1"):format(id, camp))
			end
		end
		-- amplia
		local ca = L.Campanero.nuevo(1, 1, true)
		check(ca:tanir(n1.g * b + 0.2).tipo == "justo", "ventana amplia")

		-- 5. autómata determinista (~92 % de acierto)
		local t1, e1 = L.bot(12345, 7)
		local t2, e2 = L.bot(12345, 7)
		check(t1 == t2 and e1 == e2, "autómata determinista")
		local aciertos, total, distintos = 0, 0, 0
		for s = 1, 20 do
			for i = 1, 200 do
				local tp, err, pts = L.bot(s * 1000 + 17, i)
				total += 1
				if tp ~= "fallo" then aciertos += 1 end
				check(pts >= 0 and pts <= 3, "puntos del autómata")
				check(math.abs(err) <= 0.25, "error del autómata acotado")
				local tp2 = L.bot(s * 1000 + 18, i)
				if tp2 ~= tp then distintos += 1 end
			end
		end
		local tasa = aciertos / total
		check(tasa > 0.88 and tasa < 0.96, ("tasa de acierto del autómata %.3f (0,88-0,96)"):format(tasa))
		check(distintos > total * 0.2, "otra semilla, otros resultados")
		local _, _, ptsL = L.bot(5, 3, true)
		check(ptsL == 0 or ptsL >= 2, "autómata en nota larga suma la sostenida")

		-- 6. coro / armonía
		local coro = L.Coro.nuevo(1)
		local f1 = {}
		for _, n in P.notas do if n.frase == 1 then table.insert(f1, n) end end
		local ultimo = nil
		for k, n in f1 do ultimo = coro:anotar(n.i, "perfecto"); if k < #f1 then check(ultimo == nil, "frase aún incompleta") end end
		check(ultimo == "perfecta" and coro.perfectas == 1, "frase 1 perfecta")
		check(coro:anotar(f1[1].i, "fallo") == nil and coro.perfectas == 1, "una nota no se anota dos veces")
		local f2 = {}
		for _, n in P.notas do if n.frase == 2 then table.insert(f2, n) end end
		for k, n in f2 do ultimo = coro:anotar(n.i, if k == 2 then "fallo" else "bien") end
		check(ultimo == "rota" and coro.perfectas == 1, "un fallo rompe la frase")
		check(cerca(coro:armonia(), 1 / P.frases), "armonía = frases perfectas / frases")
		local coroT = L.Coro.nuevo(3)
		for _, n in L.partitura(3).notas do coroT:anotar(n.i, "justo") end
		check(cerca(coroT:armonia(), 1), "todo acertado = armonía 1")

		-- 7. score y rangos
		check(L.rangoDe(0.85) == "Repique" and L.rangoDe(0.6) == "Aplausos" and L.rangoDe(0.2) == "Silencio", "rangos")
		check(L.scoreEquipo(1, 1) == 30 and L.scoreEquipo(0, 0) == 0 and L.scoreEquipo(0.5, 0.5) == 15 and L.scoreEquipo(2, 2) == 30, "score de equipo con tope 30")
		check(L.scoreJugador(25, 0.9) == 25 and L.scoreJugador(25, 0.1) == 5 and L.scoreJugador(3, 0.0) == 3, "participación")
		check(cerca(L.precisionHumana({ { puntos = 30, maximo = 40 }, { puntos = 10, maximo = 40 } }), 0.5) and L.precisionHumana({}) == 0, "precisión humana")
		check(L.SCORE_MAX == 30, "tope = cap de Minigames.GAMES.campanas")

		-- 8. notas entre golpes (cliente)
		local ne = L.notasEntre(P, 8, 16)
		check(#ne >= 4 and ne[1].g == 8, "notas de la primera frase")
		local ne6 = L.notasEntre(P, 0, 1000, 6)
		check(#ne6 == #P.porCampana[6], "notas de una campana")
		check(#L.CAMPANAS == 6 and L.CAMPANAS[4].nota == "Sol" and L.CAMPANAS[6].midi == 72, "tabla de campanas")

		-- 9. partida simulada: 2 humanos + 4 autómatas; armonía y score coherentes
		local id = 2
		local Ps = L.partitura(id)
		local coroS = L.Coro.nuevo(id)
		local humanos = { [2] = L.Campanero.nuevo(id, 2), [5] = L.Campanero.nuevo(id, 5) }
		local semilla = 4242
		for _, n in Ps.notas do
			local hc = humanos[n.campana]
			if hc then
				local rr = hc:tanir(n.g * Ps.beat + 0.03)
				if n.sostenida then hc:soltar((n.g + n.dur) * Ps.beat) end
				coroS:anotar(n.i, rr.tipo)
			else
				coroS:anotar(n.i, (L.bot(semilla, n.i, n.sostenida)))
			end
		end
		local res = { humanos[2]:resultado(), humanos[5]:resultado() }
		local ph = L.precisionHumana(res)
		check(ph > 0.6 and ph <= 1, ("precisión humana simulada %.2f"):format(ph))
		local eq = L.scoreEquipo(ph, coroS:armonia())
		check(eq > 10 and eq <= 30, ("score de equipo simulado %d"):format(eq))
		check(coroS:armonia() >= 0 and coroS:armonia() <= 1, "armonía en [0,1]")
		for f = 1, Ps.frases do check(coroS.estado[f] ~= nil, ("frase %d resuelta"):format(f)) end
		t.ok(#fallos == 0 and ok > 1000, string.format("%d comprobaciones bien; fallos: %s", ok, table.concat(fallos, " | ")))
	end)
end
