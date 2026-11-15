--[[
	PistaWorlds: los planetas de las Pistas (14/11/2026). Cada Pista tiene
	el suyo, con su estrado para el guardián.
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local PistaWorlds = require(Modules:WaitForChild("PistaWorlds"))
local Pistas = require(Modules:WaitForChild("Pistas"))

return function(t)
	t.test("cada Pista tiene su planeta, con estrado y no demasiado pesado", function()
		for _, p in ipairs(Pistas.LIST) do
			local folder = Instance.new("Folder")
			local info = PistaWorlds.build(folder, p.id)
			t.ok(info ~= nil, "planeta de " .. p.id)
			if info then
				t.ok(info.parts > 60 and info.parts < 1600, p.id .. ": " .. info.parts .. " piezas")
				t.ok(typeof(info.guardianAt) == "Vector3" and info.guardianAt.Y > 0, p.id .. ": estrado")
			end
			folder:Destroy()
		end
	end)
end
