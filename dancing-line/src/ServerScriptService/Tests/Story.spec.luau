-- La historia «La Última Nota»: la prueba de StoryData. v2 (30/11/2026,
-- tanda D): Prólogo + 7 Pistas + Núcleo + Bis según LORE.md v2, las 25
-- teclas en su orden (10 negras), los niveles que ya existen enlazados a
-- su golem, los ids de la biblia v1 (alias), desbloqueos, escenas y Páginas.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")

return function(t)
	local S = require(Modules:WaitForChild("StoryData"))

	t.test("historia: StoryData v2 (Pistas, teclas, desbloqueos, escenas, Páginas)", function()
		local function check(c, m) t.ok(c, m) end

		check(#S.validar() == 0, "validar: " .. table.concat(S.validar(), "; "))
		check(#S.ORDEN == 34, "34 niveles (prólogo, 25 golems... ), hay " .. #S.ORDEN)
		check(#S.PISTAS == 7 and #S.TECLAS == 25, "7 Pistas y 25 teclas")
		local golems, negras, conGolem = {}, 0, 0
		for _, id in ipairs(S.ORDEN) do
			local n = S.NIVELES[id]
			if n.golem then
				conGolem += 1
				if n.tecla == "negra" then negras += 1 end
				check(golems[n.golem] == nil, "golem repetido " .. n.golem)
				golems[n.golem] = true
				check(n.nota == 48 + n.n - 1, "nota de " .. id)
				check(S.TECLAS[n.n] == n.golem, "tecla de " .. id)
			end
		end
		check(conGolem == 25, "25 golems, hay " .. conGolem)
		check(negras == 10, "10 teclas negras, hay " .. negras)
		-- el orden del LORE (9.1)
		check(S.nivelDeTecla(1) == "prologo" and S.nivelDeTecla(5) == "caravana" and S.nivelDeTecla(14) == "la_fragua"
			and S.nivelDeTecla(25) == "la_montana_anciana", "orden de las teclas del LORE")

		-- los niveles que ya existen, por su nivel de verdad
		local real = { _story = { prologue = true }, PrimeraLuz = { done = true }, EscenaCaravana = { done = true }, LaFragua = { done = true } }
		check(S.completado(real, "prologo") and S.completado(real, "primera_luz") and S.completado(real, "caravana") and S.completado(real, "la_fragua"), "completados por su nivel")
		check(S.teclas(real) == 4, "4 teclas con el prólogo y 3 niveles, hay " .. S.teclas(real))
		check(not S.completado(real, "persecucion"), "Persecución sin jugar")
		-- los ids de la biblia v1 siguen valiendo
		check(S.id("teclas_de_marfil") == "prologo" and S.id("dunas_que_susurran") == "caravana" and S.id("concertino_mediodia") == "ruta_de_ambar", "alias")
		check(S.completado(real, "teclas_de_marfil") and S.completado(real, "corazon_del_volcan"), "alias completados")

		-- Simula jugar la historia entera: en cada vuelta completa el primer nivel abierto y no completado.
		local prog = {}
		local pasos = 0
		while true do
			local sig = S.siguiente(prog)
			if not sig then break end
			prog[sig] = { done = true, diamonds = 10, crowns = 3, of = 10 }
			pasos += 1
			check(pasos < 100, "bucle infinito")
			if pasos >= 100 then break end
		end
		check(pasos == 34, "se pueden completar los 34 en orden, fueron " .. pasos)
		check(S.teclas(prog) == 25, "25 teclas")
		check(S.actosCompletos(prog) == 8, "7 Pistas y el Núcleo")
		check(S.estado("bis", prog) == "maestro", "estado maestro")
		check(S.CALDERON_ESCALA[8] == 0 and S.ESCENARIO_ESTADO[8] == 5, "el Calderón se va y el Escenario queda completo")

		-- requisitos
		check(S.estado("prologo", {}) == "abierto", "prólogo abierto")
		check(S.estado("primera_luz", {}) == "bloqueado", "la Primavera espera al prólogo")
		check(S.estado("primera_luz", { _story = { prologue = true } }) == "abierto", "la Primavera abre con el prólogo")
		local p1 = { _story = { prologue = true }, PrimeraLuz = { done = true } }
		check(not S.abierto("concertino_primavera", p1), "Concertino cerrado sin sus golems")
		p1.campo_de_girasoles = { done = true }; p1.petalos_en_el_aire = { done = true }
		check(S.abierto("concertino_primavera", p1), "Concertino abierto con sus 3 golems")
		check(not S.abierto("caravana", p1), "el Desierto espera al Concertino")
		p1.concertino_primavera = { done = true }
		check(S.abierto("caravana", p1) and S.abierto("sabana_de_acacias", p1), "el Desierto entero abierto")
		check(S.actosCompletos(p1) == 1, "una Pista")

		-- Desbloqueos
		local d0 = S.desbloqueados({})
		check(d0["cielo_primavera"] and d0["zona_teclado"], "siempre")
		check(not d0["cielo_amanecer"] and not d0["zona_foso"], "bloqueados al inicio")
		local set = {}
		for _, id in ipairs(S.nuevos({}, p1)) do set[id] = true end
		check(set["cielo_amanecer"] and set["zona_granja"], "nuevos tras la Primavera")
		local dfull = S.desbloqueados(prog)
		check(dfull["zona_foso"] and dfull["cielo_cosmos"] and dfull["zona_mirador"] and dfull["zona_muelle"], "todo abierto al final")
		check(not dfull["modo_descanso"] and not dfull["zona_camara_eco"], "final B no sin páginas")
		prog._story = { pages = {} }
		for _, p in ipairs(S.PAGINAS) do prog._story.pages[p.id] = true end
		check(S.finalB(prog) and S.desbloqueados(prog)["zona_camara_eco"], "final B con 10 páginas")
		check(S.stats(prog).storyGold == 25 and S.stats(prog).storyPages == 10 and S.stats(prog).storyConcertinos == 7, "stats")

		-- Escenas: al inicio la apertura y la plaza gris; tras el prólogo, la primera tecla y Concha
		local esc = S.escenasPendientes({}, {})
		check(esc[1] == "C00" and esc[2] == "C01" and #esc == 2, "al inicio C00 y C01")
		local esc2 = S.escenasPendientes({ _story = { prologue = true } }, { C00 = true, C01 = true })
		check(esc2[1] == "C03" and esc2[2] == "C02", "tras el prólogo, C03 y C02")
		check(S.escena("C16") ~= nil and S.escena("C16").cuando.completa == "concierto_del_foso", "escena por id")
		check(#S.TITULOS == 10 and #S.LOGROS == 8 and #S.PAGINAS == 10, "conteos")
	end)
end
