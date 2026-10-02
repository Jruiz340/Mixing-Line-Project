-- Stage: el escenario con autoria. El juez (judge/blockedAt) decide muertes
-- en cliente y servidor; attach/update colocan el escenario en el segundo t.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Stage = require(Modules:WaitForChild("Stage"))

local nextId = 0
-- Un nivel con escenario de DATOS (como los del editor). Id unico por
-- prueba: Stage cachea los Model por id.
local function levelWith(objects)
	nextId += 1
	return {
		bpm = 120, studsPerBeat = 7, turns = { 1, 2 },
		scene = { version = 1, meta = { updated = nextId }, turns = { 1, 2 }, objects = objects },
		dataId = "__spec_stage_" .. nextId,
	}
end

local function part(p, s, a, g)
	return { t = "part", shape = "Block", p = p, r = { 0, 0, 0 }, s = s or { 4, 4, 4 }, c = { 200, 200, 200 }, m = "SmoothPlastic", tr = 0, a = a, g = g }
end

return function(t)
	t.test("judge: Floor y Solid en cajas XZ; lo demas es decoracion", function()
		local floors, solids = Stage.judge(levelWith({
			part({ 10, 0, 0 }, { 4, 1, 6 }, { Floor = true }),
			part({ 30, 2, 0 }, { 2, 4, 2 }, { Solid = true }),
			part({ 50, 2, 0 }),
		}))
		t.eq(#floors, 1)
		t.eq(#solids, 1)
		t.near(floors[1].x0, 8)
		t.near(floors[1].x1, 12)
		t.near(floors[1].z0, -3)
		t.near(floors[1].z1, 3)
		t.no(solids[1].from)
		t.no(solids[1].until_)
	end)

	--[[
		Lo que el dueño reportó el 02/10: marcar "Sólido" en una escalera
		(que es un Model de varias partes) y que la línea la atraviese.
		Aquí se comprueba la cadena entera: los atributos de las SUB-PARTES
		de un Model tienen que llegar al juez.
	]]
	t.test("judge: Solid dentro de un Model (una escalera) tambien cuenta", function()
		local escalera = {
			t = "model", n = "Escalera",
			parts = {
				part({ 20, 1, 0 }, { 4, 2, 4 }, { Solid = true }),
				part({ 24, 3, 0 }, { 4, 2, 4 }, { Solid = true }),
			},
		}
		local _, solids = Stage.judge(levelWith({ escalera }))
		t.eq(#solids, 2, "las dos partes de la escalera matan")
	end)

	t.test("judge: una caja girada 90 grados cambia de eje", function()
		local obj = part({ 0, 0, 0 }, { 10, 1, 2 }, { Floor = true })
		obj.r = { 0, 90, 0 }
		local floors = Stage.judge(levelWith({ obj }))
		t.near(floors[1].x1 - floors[1].x0, 2, 1e-3)
		t.near(floors[1].z1 - floors[1].z0, 10, 1e-3)
	end)

	t.test("judge: un solido que sube solo mata desde su At; uno que se esfuma, hasta su At", function()
		local _, solids = Stage.judge(levelWith({
			part({ 0, 0, 0 }, nil, { Solid = true, Anim = "rise", At = 10 }),
			part({ 20, 0, 0 }, nil, { Solid = true, Anim = "vanish", At = 30 }),
		}))
		t.eq(solids[1].from, 10)
		t.no(solids[1].until_)
		t.no(solids[2].from)
		t.eq(solids[2].until_, 30)
	end)

	t.test("judge: el solido hereda la animacion del Model que lo contiene", function()
		local _, solids = Stage.judge(levelWith({
			{ t = "model", n = "Puerta", a = { Anim = "appear", At = 7 }, parts = { part({ 0, 0, 0 }, nil, { Solid = true }) } },
		}))
		t.eq(solids[1].from, 7)
	end)

	t.test("judge: triggers de grupo dan la ventana (rise@10 + vanish@30)", function()
		local _, solids = Stage.judge(levelWith({
			part({ 0, 0, 0 }, nil, { Solid = true }, 5),
			part({ 50, 0, 0 }, { 3, 3, 3 }, { Target = 5, Anim = "rise", At = 10 }),
			part({ 60, 0, 0 }, { 3, 3, 3 }, { Target = 5, Anim = "vanish", At = 30 }),
		}))
		t.eq(#solids, 1, "los triggers no son solidos")
		t.eq(solids[1].from, 10)
		t.eq(solids[1].until_, 30)
	end)

	t.test("blockedAt: respeta la ventana de tiempo y el margen", function()
		local solids = { { x0 = 0, x1 = 2, z0 = 0, z1 = 2, from = 10, until_ = 30 } }
		t.no(Stage.blockedAt(solids, 1, 1, 0, 5), "antes de entrar")
		t.ok(Stage.blockedAt(solids, 1, 1, 0, 20), "dentro")
		t.no(Stage.blockedAt(solids, 1, 1, 0, 30), "ya se fue")
		t.ok(Stage.blockedAt(solids, 3, 1, 1.4, 20), "toca con el margen")
		t.no(Stage.blockedAt(solids, 3.5, 1, 1.4, 20), "fuera del margen")
	end)

	t.test("judge: marcadores de diamante, checkpoint y corona", function()
		local _, solids, marks = Stage.judge(levelWith({
			part({ 10, 3, 2 }),
			part({ 20, 4, 0 }, nil, { Diamond = true }),
			part({ 30, 0, 0 }, nil, { Checkpoint = true }),
			part({ 40, 0, 0 }, nil, { Crown = true }),
		}))
		t.eq(#solids, 0)
		t.eq(#marks.diamonds, 1)
		t.near(marks.diamonds[1].x, 20)
		t.near(marks.diamonds[1].y, 4)
		t.eq(#marks.checkpoints, 1)
		t.eq(#marks.crowns, 1)
		t.near(marks.crowns[1].x, 40)
	end)

	t.test("judge: un nivel sin escenario no aporta nada", function()
		local floors, solids = Stage.judge({ turns = { 1 } }, "__spec_no_existe")
		t.eq(#floors, 0)
		t.eq(#solids, 0)
	end)

	t.test("update: rise esta bajo el suelo antes de su At y en su sitio despues", function()
		local model = Instance.new("Model")
		local p = Instance.new("Part")
		p.Name = "Torre"
		p.Size = Vector3.new(2, 6, 2)
		p.CFrame = CFrame.new(0, 3, 0)
		p:SetAttribute("Anim", "rise")
		p:SetAttribute("At", 10)
		p:SetAttribute("Duration", 1)
		p.Parent = model
		local stage = Stage.attach(model)
		Stage.update(stage, 5, nil)
		t.ok(p.CFrame.Position.Y < 3 - 6, "escondida bajo el suelo, y = " .. p.CFrame.Position.Y)
		Stage.update(stage, 11, nil)
		t.near(p.CFrame.Position, Vector3.new(0, 3, 0))
		Stage.update(stage, 2, nil)
		t.ok(p.CFrame.Position.Y < 0, "volver atras en el tiempo la esconde otra vez")
		Stage.reset(stage)
		t.near(p.CFrame.Position, Vector3.new(0, 3, 0), 1e-4, "reset la devuelve")
		model:Destroy()
	end)

	t.test("update: grupo con rise@10 y vanish@30 (escondido, en su sitio, esfumado)", function()
		local model = Instance.new("Model")
		local p = Instance.new("Part")
		p.Size = Vector3.new(2, 2, 2)
		p.CFrame = CFrame.new(0, 1, 0)
		p:SetAttribute("Group", 3)
		p.Parent = model
		for _, spec in ipairs({ { "rise", 10 }, { "vanish", 30 } }) do
			local trigger = Instance.new("Part")
			trigger:SetAttribute("Target", 3)
			trigger:SetAttribute("Anim", spec[1])
			trigger:SetAttribute("At", spec[2])
			trigger.Parent = model
		end
		local stage = Stage.attach(model)
		Stage.update(stage, 5, nil)
		t.ok(p.CFrame.Position.Y < 0, "a los 5 s escondido")
		Stage.update(stage, 20, nil)
		t.near(p.CFrame.Position, Vector3.new(0, 1, 0))
		t.eq(p.Transparency, 0)
		Stage.update(stage, 35, nil)
		t.near(p.Transparency, 1, 1e-4, "a los 35 s esfumado")
		model:Destroy()
	end)

	t.test("post: la base del tema y las claves de cielo mezcladas", function()
		local Theme = require(Modules:WaitForChild("Theme"))
		local stage = { skyKeys = {
			{ at = 10, blend = 2, bloom = 2, saturation = -1 },
		} }
		local before = Stage.post(stage, 5)
		t.eq(before.bloom, Theme.POST.bloom)
		t.eq(before.blur, Theme.POST.blur)
		local after = Stage.post(stage, 20)
		t.eq(after.bloom, 2)
		t.eq(after.saturation, -1)
		t.eq(after.contrast, Theme.POST.contrast, "lo que la clave no dice queda en la base")
	end)

	t.test("cameraKeys: lee las mismas claves que attach, sin mover nada", function()
		local model = Instance.new("Model")
		local folder = Instance.new("Folder")
		folder.Parent = model
		for _, at in ipairs({ 20, 5 }) do
			local k = Instance.new("Part")
			k:SetAttribute("CameraKey", true)
			k:SetAttribute("At", at)
			k:SetAttribute("Offset", Vector3.new(0, at, 0))
			k:SetAttribute("Fov", 70)
			k.Parent = folder
		end
		local tower = Instance.new("Part")
		tower.CFrame = CFrame.new(0, 3, 0)
		tower:SetAttribute("Anim", "rise")
		tower:SetAttribute("At", 10)
		tower.Parent = model

		local keys = Stage.cameraKeys(model).cameraKeys
		t.near(tower.CFrame.Position, Vector3.new(0, 3, 0), 1e-4, "cameraKeys no mueve el escenario")
		t.eq(#keys, 2)
		t.eq(keys[1].at, 5, "ordenadas por segundo")
		t.eq(keys[2].at, 20)

		local stage = Stage.attach(model)
		t.eq(#stage.cameraKeys, #keys)
		for i, key in ipairs(stage.cameraKeys) do
			t.eq(key.at, keys[i].at)
			t.near(key.offset, keys[i].offset)
			t.eq(key.fov, keys[i].fov)
			t.eq(key.blend, keys[i].blend)
		end
		t.eq(#Stage.cameraKeys(nil).cameraKeys, 0, "sin escenario, sin claves")
		model:Destroy()
	end)
end
