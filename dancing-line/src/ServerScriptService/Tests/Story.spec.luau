-- La historia «La Última Nota» (29/11/2026): la prueba de StoryData del
-- paquete del dueño (historia/test_story.luau), tal cual, con su "check"
-- convertido en t.ok. Son datos puros: 33 niveles, 25 teclas (10 negras),
-- requisitos, desbloqueos, escenas, Páginas, logros y títulos.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")

return function(t)
	local S = require(Modules:WaitForChild("StoryData"))

	t.test("historia: StoryData (niveles, teclas, desbloqueos, escenas, Páginas)", function()
		local function check(c, m) t.ok(c, m) end

		check(#S.validar() == 0, "validar: " .. table.concat(S.validar(), "; "))
		check(#S.ORDEN == 33, "33 niveles, hay " .. #S.ORDEN)
		local caps, negras, golems = 0, 0, {}
		for _, id in ipairs(S.ORDEN) do
			local n = S.NIVELES[id]
			if n.tipo == "capitulo" then
				caps += 1
				if n.tecla == "negra" then negras += 1 end
				check(golems[n.golem] == nil, "golem repetido " .. n.golem)
				golems[n.golem] = true
				check(n.nota == 48 + n.n - 1, "nota de " .. id)
			end
		end
		check(caps == 25, "25 capítulos")
		check(negras == 10, "10 teclas negras, hay " .. negras)

		-- Simula jugar la historia entera: en cada vuelta completa el primer nivel abierto y no completado.
		local prog = {}
		local pasos = 0
		local vistoEnOrden = {}
		while true do
			local sig = S.siguiente(prog)
			if not sig then break end
			prog[sig] = { done = true, diamonds = 10, crowns = 3, of = 10 }
			table.insert(vistoEnOrden, sig)
			pasos += 1
			check(pasos < 100, "bucle infinito")
		end
		check(pasos == 33, "se pueden completar los 33 niveles en orden, fueron " .. pasos)
		check(S.teclas(prog) == 25, "25 teclas")
		check(S.actosCompletos(prog) == 5, "5 actos")
		check(S.estado("bis", prog) == "maestro", "estado maestro")

		-- Cada nivel sin completar su requisito está bloqueado.
		check(S.estado("terrazas_de_primavera", {}) == "bloqueado", "cap 2 bloqueado al inicio")
		check(S.estado("prologo_tutorial", {}) == "abierto", "prólogo abierto")
		check(S.estado("teclas_de_marfil", { prologo_tutorial = { done = true } }) == "abierto", "cap 1 abre con el prólogo")

		-- Acto II: libre; el 5.º pide tres de cuatro.
		local p2 = { prologo_tutorial = { done = true } }
		for i = 1, 5 do p2[S.ACTOS[1].capitulos[i]] = { done = true } end
		p2[S.ACTOS[1].concertino] = { done = true }
		check(S.abierto("selva_inquieta", p2) and S.abierto("oasis_sin_prisa", p2), "acto II: cuatro abiertos a la vez")
		check(not S.abierto("canon_del_eco_rojo", p2), "cañón cerrado con 0 de 4")
		p2.selva_inquieta = { done = true }; p2.sabana_de_acacias = { done = true }
		check(not S.abierto("canon_del_eco_rojo", p2), "cañón cerrado con 2 de 4")
		p2.dunas_que_susurran = { done = true }
		check(S.abierto("canon_del_eco_rojo", p2), "cañón abierto con 3 de 4")

		-- Desbloqueos: antes y después.
		local d0 = S.desbloqueados({})
		check(d0["cielo_primavera"] and d0["zona_teclado"], "siempre")
		check(not d0["cielo_amanecer"] and not d0["zona_foso"], "bloqueados al inicio")
		local nuevos = S.nuevos({}, p2)
		local set = {}
		for _, id in ipairs(nuevos) do set[id] = true end
		check(set["cielo_amanecer"] and set["modo_espejo"] and set["zona_selva"] and set["zona_sabana"], "nuevos tras el Concertino del Alba")
		local dfull = S.desbloqueados(prog)
		check(dfull["zona_foso"] and dfull["cielo_cosmos"] and dfull["zona_mirador"], "todo abierto al final")
		check(not dfull["modo_descanso"] and not dfull["zona_camara_eco"], "final B no sin páginas")
		prog._story = { pages = {} }
		for _, p in ipairs(S.PAGINAS) do prog._story.pages[p.id] = true end
		check(S.finalB(prog) and S.desbloqueados(prog)["zona_camara_eco"], "final B con 10 páginas")
		check(S.stats(prog).storyGold == 25 and S.stats(prog).storyPages == 10, "stats")

		-- Escenas
		local esc = S.escenasPendientes({}, {})
		check(esc[1] == "C00" and #esc == 1, "al inicio solo C00")
		local esc2 = S.escenasPendientes({ prologo_tutorial = { done = true } }, { C00 = true, C01 = true })
		check(esc2[1] == "C02", "tras el tutorial, C02")
		check(#S.TITULOS == 8 and #S.LOGROS == 10 and #S.PAGINAS == 10, "conteos")
	end)
end
