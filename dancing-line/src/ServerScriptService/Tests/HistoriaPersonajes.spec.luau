-- Los personajes de la historia «La Última Nota» (29/11/2026; fases 2 a 5 del
-- dueño): la sombra (Sordina, los Mudos, Batuta) y los mentores (con Pinta y
-- Lucero). Cada uno: datos completos (los grupos que necesita ConstruirAnimal)
-- y sus clips (los que pide AnimalAnimator), que solo mueven grupos que existen.
-- Y los 25 golems con su despertar de la historia.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")

return function(t)
	local Animales = Modules:WaitForChild("Animales")
	local Clips = Animales:WaitForChild("Clips")
	local CA = require(Animales:WaitForChild("ConstruirAnimal"))
	local Historia = require(Animales:WaitForChild("PersonajesHistoriaData"))
	local Mentores = require(Animales:WaitForChild("MentoresData"))
	local GolemsData = require(Animales:WaitForChild("GolemsData"))

	local function revisar(clave, d)
		local mal = {}
		for _, g in { "body", "head", "armL", "armR", "legL", "legR" } do
			if not (d.pivots and d.pivots[g]) then
				table.insert(mal, "sin " .. g)
			end
		end
		for _, p in d.parts or {} do
			if not d.pivots[p.group] then
				table.insert(mal, "pieza sin grupo " .. tostring(p.name))
				break
			end
		end
		local m = Clips:FindFirstChild(clave)
		if not m then
			table.insert(mal, "sin clips")
			return mal
		end
		local C = require(m)
		if C.especie ~= clave then
			table.insert(mal, "especie del clip " .. tostring(C.especie))
		end
		local n = 0
		for nombre, clip in C.clips or {} do
			n += 1
			for g in clip.pistas or {} do
				if not d.pivots[g] then
					table.insert(mal, nombre .. " mueve " .. g)
					break
				end
			end
		end
		for _, req in { "idle", "caminar", "hablar", "feliz" } do
			if not (C.clips and C.clips[req]) then
				table.insert(mal, "falta el clip " .. req)
			end
		end
		return mal, n
	end

	t.test("historia: la sombra y los mentores tienen datos y clips completos", function()
		local cuantos = 0
		for _, tabla in { Historia, Mentores } do
			for clave, d in tabla do
				if type(d) == "table" and d.parts then
					cuantos += 1
					local mal = revisar(clave, d)
					t.ok(#mal == 0, clave .. ": " .. table.concat(mal, ", "))
					t.ok(CA.datos(clave) == d, clave .. ": ConstruirAnimal lo encuentra")
				end
			end
		end
		-- Sordina, Raso, Plomo, Polilla, Batuta (+ dormida) y 5 mentores, Pinta y Lucero (+ muda)
		t.ok(cuantos >= 14, "son " .. cuantos .. " personajes")
	end)

	t.test("historia: los 25 golems tienen su despertar de la historia", function()
		local n = 0
		for clave, d in GolemsData do
			local m = type(d) == "table" and Clips:FindFirstChild(clave)
			if m then
				local C = require(m)
				if C.clips and C.clips.despertar_historia then
					n += 1
					for g in C.clips.despertar_historia.pistas or {} do
						t.ok(d.pivots[g] ~= nil, clave .. ": despertar_historia mueve " .. g)
					end
				end
			end
		end
		t.ok(n >= 25, n .. " golems con despertar_historia")
	end)
end
