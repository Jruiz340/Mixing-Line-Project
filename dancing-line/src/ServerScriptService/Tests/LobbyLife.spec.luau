-- LobbyLife: la vida del parque (cliente). Aqui se mira que cada animal se
-- arme y se mueva sin romperse; lo bonito se mira en Studio.

local StarterScripts = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
local LobbyLife = require(StarterScripts:WaitForChild("LobbyLife"))
local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))

return function(t)
	t.test("cada animal se arma y anda", function()
		local folder = Instance.new("Folder")
		for kind in pairs(LobbyLife.SPECIES) do
			local a = LobbyLife.makeAnimal(folder, kind)
			t.ok(#a.model:GetChildren() >= 4, kind .. " tiene piezas")
			a.state = "walk"
			for k = 1, 4 do
				LobbyLife.placeAnimal(a, Vector3.new(k, 0, 0), k * 0.3, k / 10)
			end
			a.state = "idle"
			LobbyLife.placeAnimal(a, Vector3.zero, 0, 0)
		end
	end)

	t.test("el parque tiene sitios libres para el cesped y los animales", function()
		local free = 0
		for k = 1, 60 do
			local a = k / 60 * math.pi * 2
			local p = Lobby.ORIGIN + Vector3.new(math.cos(a) * 140, 0, math.sin(a) * 140)
			if Lobby.freeSpot(p) then
				free += 1
			end
		end
		t.ok(free > 20, "sitios libres: " .. free)
	end)
end
