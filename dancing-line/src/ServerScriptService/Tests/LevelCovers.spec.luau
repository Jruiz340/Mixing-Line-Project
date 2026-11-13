--[[
	LevelCovers: las portadas de los niveles (13/11/2026). Cada nivel oficial
	tiene la suya, se arma igual siempre, cabe en su isla y no pesa de más.
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local LevelCovers = require(Modules:WaitForChild("LevelCovers"))
local Chart = require(Modules:WaitForChild("Chart"))
local Theme = require(Modules:WaitForChild("Theme"))

return function(t)
	t.test("cada nivel oficial tiene portada", function()
		for _, id in ipairs(Chart.listLevels()) do
			local lvl = Chart.getLevel(id)
			t.ok(LevelCovers.recipeFor(lvl) ~= nil, "portada para " .. id)
		end
	end)

	t.test("un nivel sin mundo conocido se queda con su maqueta", function()
		t.eq(LevelCovers.recipeFor({ theme = "default", world = "ciudad" }), nil)
		t.eq(LevelCovers.recipeFor(nil), nil)
		-- y quien lo hace puede elegirla
		t.eq(LevelCovers.recipeFor({ theme = "default", cover = { style = "fragua" } }), "fragua")
	end)

	t.test("cada portada se arma, siempre igual, y no pesa de más", function()
		for name in pairs(LevelCovers.RECIPES) do
			local level = { theme = name ~= "caravana" and name or "default", world = "desierto" }
			local theme = Theme.get(level)
			local a = Instance.new("Folder")
			local info = LevelCovers.build(a, level, theme)
			t.ok(info ~= nil, "se arma " .. name)
			t.eq(info.recipe, name)
			t.ok(info.parts > 60 and info.parts < 900, name .. ": " .. tostring(info.parts) .. " piezas")
			t.ok(info.sky and info.sky.top and info.sky.bottom, "con su cielo")
			local b = Instance.new("Folder")
			local again = LevelCovers.build(b, level, theme)
			t.eq(again.parts, info.parts, "determinista")
			-- todo lo de la isla cabe en el cuadro: nada más allá de 40 en
			-- horizontal (el sol va lejos, a propósito)
			local far = 0
			for _, d in ipairs(a:GetDescendants()) do
				if d:IsA("BasePart") and d.Material ~= Enum.Material.Neon and d.Name ~= "Sky" then
					local p = d.CFrame.Position
					far = math.max(far, math.abs(p.X), math.abs(p.Z))
				end
			end
			t.ok(far <= 42, name .. ": cabe (" .. math.floor(far) .. ")")
			a:Destroy()
			b:Destroy()
		end
	end)
end
