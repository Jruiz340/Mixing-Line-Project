-- La Orquesta del Granero (28/11/2026): la prueba de la lógica del paquete del
-- dueño (assets/minijuegos/4-orquesta/codigo/pruebas/prueba_logica), tal cual,
-- con su "check" convertido en t.ok.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")

return function(t)
	local L = require(Modules:WaitForChild("Minijuegos"):WaitForChild("Orquesta"):WaitForChild("OrquestaLogica"))

	t.test("orquesta: partituras, juez, armonía, director, ovación, músicos y premio", function()
		local function check(c, msg) t.ok(c, msg) end
		local function cerca(a, b, e) return math.abs(a - b) <= (e or 1e-9) end

		-- 1. partituras: duración ~75 s, entradas ordenadas, separadas >= medio tiempo, aviso dentro de la pieza, notas en rango
		for id = 1, 3 do
			local P = L.partitura(id)
			check(P.duracion >= 70 and P.duracion <= 80, ("pieza %d dura %.1f s (70-80)"):format(id, P.duracion))
			check(#P.entradas >= 36, ("pieza %d tiene %d entradas"):format(id, #P.entradas))
			local prev = -math.huge
			for i, e in P.entradas do
				check(e.g - prev >= 0.5 - 1e-9, ("pieza %d entrada %d separada"):format(id, i))
				check(e.aviso == e.g - 1 and e.aviso >= P.pieza.intro - 1, ("pieza %d aviso %d un tiempo antes y tras la intro"):format(id, i))
				check(e.g < P.golpes - 2, ("pieza %d entrada %d antes del final"):format(id, i))
				check(e.nota >= 36 and e.nota <= 96, "nota MIDI en rango")
				check(L.NOMBRE_SECCION[e.sec] ~= nil, "sección válida")
				prev = e.g
			end
			for _, f in P.pieza.frases do check(#f == 16, ("pieza %d: frase de 16 medios tiempos"):format(id)) end
			check(L.partitura(id) == P, "caché de partitura")
			local usadas = {}
			for _, e in P.entradas do usadas[e.sec] = true end
			check(usadas.Izq and usadas.Arr and usadas.Der and usadas.Aba, ("pieza %d usa las 4 secciones"):format(id))
		end
		check(L.PIEZAS[1].bpm == 104 and L.PIEZAS[2].bpm == 88 and L.PIEZAS[3].bpm == 120, "bpm de las piezas")
		-- la dificultad crece: la 3ª (galop) tiene más entradas por segundo que la 2ª (nana)
		local function densidad(id) local P = L.partitura(id); return #P.entradas / P.duracion end
		check(densidad(3) > densidad(1) and densidad(1) > densidad(2), "densidad galop > polca > nana")

		-- 2. rotación diaria
		check(L.piezaDelDia(0) == 1 and L.piezaDelDia(86400) == 2 and L.piezaDelDia(2 * 86400 + 5) == 3 and L.piezaDelDia(3 * 86400) == 1, "rota cada día")
		check(L.piezaDelDia(86399.9) == 1, "cambia a medianoche UTC")

		-- 3. juez y armonía
		check(L.juzgar(0) == "perfecto" and L.juzgar(-0.06) == "perfecto" and L.juzgar(0.061) == "bien", "perfecto ±60 ms")
		check(L.juzgar(0.12) == "bien" and L.juzgar(-0.15) == "justo" and L.juzgar(0.181) == "fallo", "bien ±120, justo ±180")
		check(L.juzgar(0.08, true) == "perfecto" and L.juzgar(0.25, true) == "justo", "ventana amplia x1,5")
		check(L.nivelArmonia(0) == 0 and L.nivelArmonia(3) == 0 and L.nivelArmonia(4) == 1 and L.nivelArmonia(16) == 3 and L.nivelArmonia(99) == 4, "niveles de armonía")
		check(L.direccionDe(-80, 5) == "Izq" and L.direccionDe(90, -20) == "Der" and L.direccionDe(3, -70) == "Arr" and L.direccionDe(10, 60) == "Aba", "dirección de deslizamiento")
		check(L.direccionDe(10, 12) == nil, "deslizamiento corto = nada")

		-- 4. director perfecto: todas las entradas en su tiempo exacto -> Bravo, precisión 1, score con y sin ovación
		for id = 1, 3 do
			local d = L.Director.nuevo(id); local P = d.P
			for _, e in P.entradas do
				local r = d:gesto(e.sec, e.g * P.beat)
				check(r.tipo == "perfecto", "perfecto en el tiempo")
			end
			local res = d:resultado(false)
			check(res.rango == "Bravo" and cerca(res.precision, 1), ("pieza %d perfecta = Bravo"):format(id))
			check(res.nivelMax == 4 and res.cadenaMax == #P.entradas, "armonía máxima")
			check(res.score == 36, ("score perfecto sin ovación = 36 (%d)"):format(res.score))
			check(d:resultado(true).score == 40, "con ovación llena = 40 (tope)")
			check(#d:caducar(P.duracion + 5) == 0, "nada que caducar")
		end

		-- 5. fallos: dirección equivocada (desafinado), fuera de ventana, gesto vacío, caducados
		local d = L.Director.nuevo(1); local P = d.P
		local e1, e2, e3 = P.entradas[1], P.entradas[2], P.entradas[3]
		local otra = if e1.sec == "Izq" then "Der" else "Izq"
		local r = d:gesto(otra, e1.g * P.beat + 0.02)
		check(r.tipo == "desafinado" and r.entrada == 1 and d.cadena == 0, "dirección equivocada = desafinado")
		r = d:gesto(e1.sec, e1.g * P.beat + 0.03)
		check(r.tipo == "vacio", "la entrada ya juzgada no se puede repetir")
		r = d:gesto(e2.sec, e2.g * P.beat + 0.1)
		check(r.tipo == "bien" and r.armonia == 1, "bien a +100 ms y la cadena empieza")
		r = d:gesto(e3.sec, e3.g * P.beat - 0.17)
		check(r.tipo == "justo", "justo a -170 ms")
		r = d:gesto("Arr", (P.entradas[3].g + 0.5) * P.beat + 0.3)
		check(r.tipo == "vacio" or r.tipo == "desafinado", "gesto entre entradas")
		local cad = d:caducar(P.entradas[10].g * P.beat + 0.2)
		check(#cad >= 5, "caducan las entradas pasadas sin gesto (" .. #cad .. ")")
		for _, c in cad do check(c.tipo == "fallo", "caducado = fallo") end
		check(d.cadena == 0, "un fallo rompe la armonía")
		check(d.siguiente >= 10, "el cursor avanza")
		-- con gracia del servidor no caduca antes de tiempo
		local d2 = L.Director.nuevo(1)
		check(#d2:caducar(d2.P.entradas[1].g * d2.P.beat + 0.2, 0.3) == 0, "gracia de 0,3 s")
		check(#d2:caducar(d2.P.entradas[1].g * d2.P.beat + 0.5, 0.3) == 1, "tras la gracia sí caduca")

		-- 6. rangos y score
		check(L.rangoDe(0.85) == "Bravo" and L.rangoDe(0.6) == "Aplausos" and L.rangoDe(0.2) == "Silencio", "rangos")
		check(L.scoreDirector(0, 0, false) == 0 and L.scoreDirector(0.5, 1, false) == 17, "score medio")
		check(L.scoreDirector(2, 9, true) == 40, "score con tope")
		check(L.scorePublico(0, false) == 2 and L.scorePublico(24, false) == 8 and L.scorePublico(100, true) == 9, "score de público")
		-- un director que acierta la mitad (bien) y falla la otra mitad
		local dm = L.Director.nuevo(2)
		for i, e in dm.P.entradas do if i % 2 == 0 then dm:gesto(e.sec, e.g * dm.P.beat + 0.09) end end
		dm:caducar(dm.P.duracion + 1)
		local rm = dm:resultado(false)
		check(rm.rango == "Silencio" and rm.precision > 0.3 and rm.precision < 0.36, ("mitad bien -> Silencio (%.2f)"):format(rm.precision))
		check(rm.cuenta.fallo == math.floor(#dm.P.entradas / 2 + 0.5) or rm.cuenta.fallo == #dm.P.entradas - math.floor(#dm.P.entradas / 2), "fallos contados")

		-- 7. ovación
		local o = L.Ovacion.nuevo(104); local b = 60 / 104
		local buena = o:palmada("a", 10 * b + 0.05)
		check(buena == true and cerca(o.valor, 1), "palmada a tiempo suma 1")
		local nada = o:palmada("a", 10 * b + 0.1)
		check(nada == nil and cerca(o.valor, 1), "palmadas demasiado seguidas se ignoran")
		buena = o:palmada("a", 11.5 * b)
		check(buena == false and cerca(o.valor, 0.5), "palmada a contratiempo resta 0,5")
		local recien = false
		for k = 1, 60 do local _, _, rr = o:palmada("b", (20 + k) * b); recien = recien or rr end
		check(o.llena and recien and cerca(o:fraccion(), 1), "la barra se llena una vez")
		local _, f2, r2 = o:palmada("c", 90 * b)
		check(f2 == 1 and r2 == false, "llena se queda llena")
		check(o.buenas.b == 60 and o.buenas.a == 1, "palmadas buenas por persona")
		local o2 = L.Ovacion.nuevo(120)
		for _ = 1, 79 do o2:perfecto() end
		check(not o2.llena, "79 perfectos del director no llenan solos (hace falta público)")
		o2:perfecto(); check(o2.llena, "80 perfectos sí")

		-- 8. músicos
		check(#L.desbloqueados(0) == 4 and #L.desbloqueados(5) == 9 and #L.desbloqueados(99) == #L.MUSICOS, "desbloqueos por Bravos")
		local el = L.validarEleccion({ Izq = "cerdo", Arr = "gallina", Der = "gallina", Aba = "pinguino" }, 1)
		check(el.Izq == "cerdo" and el.Arr == "gallina" and el.Der == "vaca" and el.Aba == "pato", "elección validada (sin repetir, sólo desbloqueados)")
		local el2 = L.validarEleccion({ Izq = "rana", Arr = "rana", Der = "rana", Aba = "rana" }, 0)
		local vistos = {}
		for _, s in L.SECCIONES do check(not vistos[el2[s]], "sin especies repetidas"); vistos[el2[s]] = true end
		check(L.familia("cerdo") == "vaca" and L.familia("loro") == "gallina" and L.familia("desconocido") == "pato", "familias de timbre")
		local el3 = L.validarEleccion(nil, 0)
		check(el3.Izq == "rana" and el3.Arr == "gallina" and el3.Der == "vaca" and el3.Aba == "pato", "por defecto")

		-- 9. avisos entre golpes (cliente)
		local d9 = L.Director.nuevo(1)
		local av = d9:avisosEntre(0, d9.P.pieza.intro + 8)
		check(#av >= 2 and av[1].aviso == d9.P.entradas[1].g - 1, "avisos de la primera frase")
	end)
end
