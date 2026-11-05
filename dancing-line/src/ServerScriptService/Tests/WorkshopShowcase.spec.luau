-- WorkshopShowcase: la maqueta de un nivel del editor cabe en su pedestal.

local StarterScripts = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
local WorkshopShowcase = require(StarterScripts:WaitForChild("WorkshopShowcase"))
local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Chart = require(Modules:WaitForChild("Chart"))

return function(t)
	t.test("la maqueta de un nivel: sin marcadores invisibles, pequeña", function()
		local level = Chart.getLevel("PrimeraLuz")
		local mini = WorkshopShowcase.miniature(level.scene)
		t.ok(mini, "se arma")
		local parts = 0
		for _, d in ipairs(mini:GetDescendants()) do
			if d:IsA("BasePart") then
				parts += 1
				t.no(d:GetAttribute("Diamond"), "sin diamantes (marcadores)")
			end
		end
		t.ok(parts > 0 and parts <= WorkshopShowcase.MAX_PARTS, tostring(parts))
	end)

	t.test("un nivel vacio no da maqueta", function()
		t.no(WorkshopShowcase.miniature({ version = 1, meta = {}, turns = {}, objects = {} }))
	end)
end
