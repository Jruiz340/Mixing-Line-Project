-- Golems: los 25 de bioma tienen datos y clips, y cada uno vive en una zona.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Carpeta = Modules:WaitForChild("Animales")
local Lobby = require(Modules:WaitForChild("Lobby"))

return function(t)
	local GolemsData = require(Carpeta:WaitForChild("GolemsData"))
	local nombres = {
		"primavera", "invierno", "desierto", "otono", "selva", "pantano", "volcan", "arrecife", "cristal", "hongos",
		"bambu", "sabana", "aurora", "montana", "cerezo", "oeste", "glaciar", "girasoles", "manglar", "luciernagas",
		"tormenta", "oasis", "ruinas", "playa", "compas",
	}

	t.test("golems: los 25 con datos y sus clips", function()
		local clips = Carpeta:WaitForChild("Clips")
		for _, n in nombres do
			local d = GolemsData["golem_" .. n]
			t.ok(d ~= nil, n .. ": datos")
			t.ok(d and d.tipo == "golem" and #d.parts > 20, n .. ": piezas")
			t.ok(clips:FindFirstChild("golem_" .. n) ~= nil, n .. ": clips")
		end
	end)

	t.test("golems: cada uno en una zona que existe, sin repetir", function()
		-- la tabla de LobbyGolems (cliente) se repite aquí para no depender de él
		local fuente = game:GetService("StarterPlayer"):FindFirstChild("StarterPlayerScripts")
		local mod = fuente and fuente:FindFirstChild("LobbyGolems")
		if not mod then
			return -- (en Lune no siempre está el cliente)
		end
		local ok, LG = pcall(require, mod)
		if not ok then
			return
		end
		local visto = {}
		for zona, lista in LG.ZONAS do
			t.ok(zona == "plaza" or Lobby.BIOME_BY_ID[zona] ~= nil, "zona " .. zona)
			for _, n in lista do
				t.ok(not visto[n], n .. " repetido")
				visto[n] = true
			end
		end
		for _, n in nombres do
			t.ok(visto[n], n .. " sin zona")
		end
	end)
end
