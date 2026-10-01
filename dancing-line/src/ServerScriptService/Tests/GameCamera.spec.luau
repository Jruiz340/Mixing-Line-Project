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

	t.test("roll inclina la camara; shake tiembla igual en cada intento", function()
		local head = Vector3.new(0, 1.4, 0)
		local flat = GameCamera.frame(head, Config.cameraOffset, 17)
		local tilted = GameCamera.frame(head, Config.cameraOffset, 17, 30)
		t.near(tilted.Position, flat.Position, 1e-4, "inclinar no la mueve")
		t.near(tilted.LookVector, flat.LookVector, 1e-4, "ni cambia hacia donde mira")
		t.ok((tilted.UpVector - flat.UpVector).Magnitude > 0.1, "pero el horizonte se inclina")
		local a = GameCamera.shakeAt(3.25, 2)
		local b = GameCamera.shakeAt(3.25, 2)
		t.near(a.Position, b.Position, 1e-6, "mismo segundo, mismo temblor")
		t.near(GameCamera.shakeAt(3.25, 0).Position, Vector3.zero, 1e-6, "sin temblor, nada")
	end)

	t.test("las claves mezclan roll y shake (0 sin clave)", function()
		local stage = { cameraKeys = { key(10, 2, { roll = 20, shake = 3 }) } }
		local _, _, _, roll, shake = GameCamera.params(nil, stage, 5)
		t.eq(roll, 0)
		t.eq(shake, 0)
		_, _, _, roll, shake = GameCamera.params(nil, stage, 20)
		t.eq(roll, 20)
		t.eq(shake, 3)
	end)

	t.test("at: frame y fov juntos", function()
		local head = Vector3.new(3, 1.4, 4)
		local cf, fov = GameCamera.at({ fieldWidth = 52 }, nil, 0, head)
		t.near(cf.Position, head + Config.fieldCameraOffset)
		t.eq(fov, Config.cameraFov)
	end)
end
