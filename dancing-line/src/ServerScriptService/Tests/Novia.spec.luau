-- La novia (personaje del dueño, 18/11/2026): datos, rig y clips en orden.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Carpeta = Modules:WaitForChild("Animales")

return function(t)
	t.test("novia: datos con sus grupos y padres que existen", function()
		local PD = require(Carpeta:WaitForChild("PersonajesData"))
		local d = PD.novia
		t.ok(d ~= nil, "datos")
		t.ok(#d.parts > 200, "piezas")
		for g, padre in d.parents do
			t.ok(d.pivots[g] ~= nil, g .. ": pivote")
			t.ok(padre == "Raiz" or d.pivots[padre] ~= nil, g .. ": padre " .. tostring(padre))
		end
		for _, p in d.parts do
			t.ok(p.group == "body" or d.pivots[p.group] ~= nil, p.name .. ": grupo " .. tostring(p.group))
		end
	end)

	t.test("novia: los clips mueven grupos suyos y estan los gestos", function()
		local PD = require(Carpeta:WaitForChild("PersonajesData"))
		local d = PD.novia
		local C = require(Carpeta:WaitForChild("Clips"):WaitForChild("novia"))
		for _, n in { "idle", "caminar", "saludar", "tocar_afro", "mirar_mariquita", "feliz", "timida", "mariquitas" } do
			t.ok(C.clips[n] ~= nil, "clip " .. n)
		end
		for nombre, clip in C.clips do
			if type(clip) == "table" and clip.pistas then
				for g in clip.pistas do
					t.ok(d.pivots[g] ~= nil, nombre .. ": grupo " .. g)
				end
			end
		end
	end)
end
