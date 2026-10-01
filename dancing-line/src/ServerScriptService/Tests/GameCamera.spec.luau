-- GameCamera: la camara del juego. La usan el juego, el editor y el plugin.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Config = require(Modules:WaitForChild("Config"))
local GameCamera = require(Modules:WaitForChild("GameCamera"))

local function key(at, blend, fields)
	fields.at = at
	fields.blend = blend
	return fields
end

return function(t)
	t.test("base: pasillo y sin nivel usan cameraOffset", function()
		t.near(GameCamera.base(nil), Config.cameraOffset)
		t.near(GameCamera.base({ studsPerBeat = 7 }), Config.cameraOffset)
		local _, lookAhead, fov = GameCamera.base(nil)
		t.eq(lookAhead, Config.cameraLookAhead)
		t.eq(fov, Config.cameraFov)
	end)

	t.test("base: un campo usa fieldCameraOffset", function()
		t.near(GameCamera.base({ fieldWidth = 52 }), Config.fieldCameraOffset)
	end)

	t.test("frame: se pone en cabeza + offset y mira por delante en la diagonal", function()
		local head = Vector3.new(10, 1.4, 20)
		local offset = Vector3.new(-27, 20, -27)
		local cf = GameCamera.frame(head, offset, 17)
		t.near(cf.Position, head + offset)
		local aim = head + GameCamera.LOOK_DIR * 17
		t.near(cf.LookVector, (aim - (head + offset)).Unit)
	end)

	t.test("params: sin escenario o sin claves, la base", function()
		local offset = GameCamera.params(nil, nil, 5)
		t.near(offset, Config.cameraOffset)
		offset = GameCamera.params(nil, { cameraKeys = {} }, 5)
		t.near(offset, Config.cameraOffset)
	end)

	t.test("params: las claves mandan y se mezclan durante Blend", function()
		local target = Vector3.new(0, 50, 0)
		local stage = { cameraKeys = { key(10, 2, { offset = target, fov = 90 }) } }
		local before, lookBefore, fovBefore = GameCamera.params(nil, stage, 9)
		t.near(before, Config.cameraOffset, 1e-4, "antes de la clave")
		t.eq(lookBefore, Config.cameraLookAhead, "lookAhead sin clave")
		t.eq(fovBefore, Config.cameraFov)
		local after, _, fovAfter = GameCamera.params(nil, stage, 12.5)
		t.near(after, target, 1e-4, "pasado el blend")
		t.eq(fovAfter, 90)
		local mid = GameCamera.params(nil, stage, 11)
		t.near(mid, Config.cameraOffset:Lerp(target, 0.5), 1e-3, "a mitad del blend (inout = 0.5)")
	end)

	t.test("at: frame y fov juntos", function()
		local head = Vector3.new(3, 1.4, 4)
		local cf, fov = GameCamera.at({ fieldWidth = 52 }, nil, 0, head)
		t.near(cf.Position, head + Config.fieldCameraOffset)
		t.eq(fov, Config.cameraFov)
	end)
end
