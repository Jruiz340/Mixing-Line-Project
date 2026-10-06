-- Construir andando con tu personaje (Editor/Walk, 10/10/2026).

local Editor = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts"):WaitForChild("Editor")
local Walk = require(Editor:WaitForChild("Walk"))

return function(t)
	--[[
		Las piezas del nivel no guardan colision (la linea no usa fisica).
		Con tu personaje se vuelven solidas para poder pisarlas, menos los
		marcadores, que se atraviesan; y al pasar a la camara libre (o al
		cerrar) vuelven a no chocar.
	]]
	t.test("caminar: las piezas se pisan y los marcadores se atraviesan", function()
		local scene = Instance.new("Model")
		local floor = Instance.new("Part")
		floor.CanCollide = false
		floor.Parent = scene
		local diamond = Instance.new("Part")
		diamond.CanCollide = false
		diamond:SetAttribute("Diamond", true)
		diamond.Parent = scene
		local glass = Instance.new("Part")
		glass.CanCollide = false
		glass.Transparency = 1
		glass.Parent = scene
		local state = { scene = scene, view = "walk" }
		Walk.bind(state)
		t.ok(Walk.isBody(), "caminar es con tu cuerpo")
		Walk.syncCollision()
		t.eq(floor.CanCollide, true, "una pieza normal se pisa")
		t.eq(diamond.CanCollide, false, "un diamante se atraviesa")
		t.eq(glass.CanCollide, false, "lo invisible se atraviesa")
		state.view = "fly"
		t.ok(Walk.isBody(), "volar tambien es con tu cuerpo")
		state.view = "free"
		t.ok(not Walk.isBody(), "la camara libre no")
		Walk.syncCollision()
		t.eq(floor.CanCollide, false, "con la camara libre vuelve a no chocar")
		Walk.bind(nil)
	end)

	t.test("caminar: velocidades y distancia de camara con sentido", function()
		t.ok(Walk.RUN_SPEED > Walk.WALK_SPEED, "Shift corre mas")
		t.ok(Walk.FLY_FAST > Walk.FLY_SPEED, "volando, Shift va mas rapido")
		t.ok(Walk.MAX_ZOOM >= 400, "la camara se aleja mucho, como en TPT2")
	end)
end
