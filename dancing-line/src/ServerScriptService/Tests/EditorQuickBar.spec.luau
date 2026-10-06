-- La barra junto a la pieza (Editor/QuickBar, 10/10/2026).

local Editor = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts"):WaitForChild("Editor")
local QuickBar = require(Editor:WaitForChild("QuickBar"))

return function(t)
	t.test("barra: el paso de giro da la vuelta 90, 45, 15, 5", function()
		local state = { rotStep = 90 }
		QuickBar.bind(state)
		local seen = {}
		for _ = 1, #QuickBar.ROT_STEPS do
			table.insert(seen, QuickBar.rotStep())
			QuickBar.nextRot()
		end
		t.eq(table.concat(seen, ","), "90,45,15,5")
		t.eq(QuickBar.rotStep(), 90, "y vuelve a empezar")
		QuickBar.bind(nil)
	end)

	t.test("barra: la altura es la de la base, gire como gire", function()
		local part = Instance.new("Part")
		part.Size = Vector3.new(4, 2, 6)
		part.CFrame = CFrame.new(0, 5, 0)
		t.ok(math.abs(QuickBar.bottomOf(part) - 4) < 0.01, "base a 4")
		part.CFrame = CFrame.new(0, 5, 0) * CFrame.Angles(0, 0, math.rad(90))
		t.ok(math.abs(QuickBar.bottomOf(part) - 3) < 0.01, "tumbada, la base baja a 3")
	end)

	t.test("herramientas: seis, con poner, mano, cuentagotas, pincel, borrar y ritmo", function()
		local ids = {}
		for _, tool in ipairs(QuickBar.TOOLS) do
			table.insert(ids, tool[1])
		end
		t.eq(table.concat(ids, ","), "build,edit,pick,paint,delete,rhythm")
	end)
end
