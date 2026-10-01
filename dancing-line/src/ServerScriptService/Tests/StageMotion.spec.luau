-- E3: transformaciones que se suman (move, turn, scale, fade, tint),
-- fotogramas clave (key), animaciones por cercania (Area) y el juez con
-- solidos que se mueven.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Stage = require(Modules:WaitForChild("Stage"))
local LevelData = require(Modules:WaitForChild("LevelData"))

local function scene()
	local model = Instance.new("Model")
	local p = Instance.new("Part")
	p.Name = "P"
	p.Size = Vector3.new(2, 2, 2)
	p.CFrame = CFrame.new(0, 1, 0)
	p.Color = Color3.new(1, 1, 1)
	p:SetAttribute("Group", 1)
	p.Parent = model
	return model, p
end

local function trigger(model, attrs)
	local tr = Instance.new("Part")
	tr:SetAttribute("Target", 1)
	for k, v in pairs(attrs) do
		tr:SetAttribute(k, v)
	end
	tr.Parent = model
	return tr
end

local function pos(p)
	return p.CFrame.Position
end

local nextId = 0
local function judge(objects)
	nextId += 1
	return Stage.judge({
		bpm = 120, studsPerBeat = 7, turns = { 1 },
		scene = LevelData.sanitize({ meta = { updated = nextId }, turns = { 1 }, objects = objects }),
		dataId = "__spec_motion_" .. nextId,
	})
end

local function part(p, a, g)
	return { t = "part", shape = "Block", p = p, r = { 0, 0, 0 }, s = { 2, 2, 2 }, c = { 1, 1, 1 }, a = a, g = g }
end

return function(t)
	t.test("move: antes nada, a mitad a medias, despues entero", function()
		local model, p = scene()
		trigger(model, { Anim = "move", At = 10, Duration = 2, Easing = "linear", Move = Vector3.new(10, 0, 0) })
		local stage = Stage.attach(model)
		Stage.update(stage, 5, nil)
		t.near(pos(p), Vector3.new(0, 1, 0))
		Stage.update(stage, 11, nil)
		t.near(pos(p), Vector3.new(5, 1, 0))
		Stage.update(stage, 20, nil)
		t.near(pos(p), Vector3.new(10, 1, 0))
		Stage.update(stage, 0, nil)
		t.near(pos(p), Vector3.new(0, 1, 0), 1e-4, "volver atras en el tiempo vuelve a la base")
	end)

	t.test("varios move se suman en orden", function()
		local model, p = scene()
		trigger(model, { Anim = "move", At = 1, Duration = 1, Move = Vector3.new(4, 0, 0) })
		trigger(model, { Anim = "move", At = 5, Duration = 1, Move = Vector3.new(0, 0, -3) })
		local stage = Stage.attach(model)
		Stage.update(stage, 3, nil)
		t.near(pos(p), Vector3.new(4, 1, 0))
		Stage.update(stage, 10, nil)
		t.near(pos(p), Vector3.new(4, 1, -3))
	end)

	t.test("turn gira la pieza; scale la agranda; fade y tint", function()
		local model, p = scene()
		trigger(model, { Anim = "turn", At = 0, Duration = 1, Turn = Vector3.new(0, 90, 0) })
		trigger(model, { Anim = "scale", At = 0, Duration = 1, Scale = 2 })
		trigger(model, { Anim = "fade", At = 0, Duration = 1, Fade = 0.5 })
		trigger(model, { Anim = "tint", At = 0, Duration = 1, Tint = Color3.new(1, 0, 0) })
		local stage = Stage.attach(model)
		Stage.update(stage, 5, nil)
		t.near(math.abs(p.CFrame.LookVector.X), 1, 1e-3, "un cuarto de vuelta")
		t.near(p.Size, Vector3.new(4, 4, 4))
		t.near(p.Transparency, 0.5)
		t.near(p.Color.G, 0, 1e-3)
		Stage.reset(stage)
		t.near(p.Size, Vector3.new(2, 2, 2), 1e-4, "reset devuelve el tamano")
		t.near(p.Color.G, 1, 1e-3, "y el color")
		t.near(p.Transparency, 0)
	end)

	t.test("key: viaja a cada pose absoluta y se queda", function()
		local model, p = scene()
		trigger(model, { Anim = "key", At = 2, Duration = 2, Easing = "linear", Move = Vector3.new(0, 10, 0) })
		trigger(model, { Anim = "key", At = 6, Duration = 2, Easing = "linear", Move = Vector3.new(8, 10, 0) })
		local stage = Stage.attach(model)
		Stage.update(stage, 0, nil)
		t.near(pos(p), Vector3.new(0, 1, 0), 1e-4, "antes de la primera, la base")
		Stage.update(stage, 1, nil)
		t.near(pos(p), Vector3.new(0, 6, 0), 1e-4, "a mitad del viaje a la primera")
		Stage.update(stage, 3, nil)
		t.near(pos(p), Vector3.new(0, 11, 0), 1e-4, "quieta en la primera")
		Stage.update(stage, 5, nil)
		t.near(pos(p), Vector3.new(4, 11, 0), 1e-4, "a mitad hacia la segunda")
		Stage.update(stage, 9, nil)
		t.near(pos(p), Vector3.new(8, 11, 0))
	end)

	t.test("Area: el camino sube cuando la linea se acerca, no con el reloj", function()
		local model, p = scene()
		p:SetAttribute("Anim", "rise")
		p:SetAttribute("Area", 20)
		p:SetAttribute("Spread", 10)
		p:SetAttribute("Easing", "linear")
		local stage = Stage.attach(model)
		Stage.update(stage, 100, nil, Vector3.new(50, 0, 0))
		t.ok(pos(p).Y < 0, "lejos: escondida, aunque el reloj vaya avanzado")
		Stage.update(stage, 0, nil, Vector3.new(5, 0, 0))
		t.near(pos(p), Vector3.new(0, 1, 0), 1e-4, "cerca: en su sitio, aunque sea el segundo 0")
		Stage.update(stage, 0, nil, Vector3.new(15, 0, 0))
		local y = pos(p).Y
		t.ok(y < 1 and y > -3, "a medio camino del radio, a medio subir: " .. y)
	end)

	t.test("Area en un move por trigger", function()
		local model, p = scene()
		trigger(model, { Anim = "move", Area = 10, Spread = 5, Easing = "linear", Move = Vector3.new(0, 6, 0) })
		local stage = Stage.attach(model)
		Stage.update(stage, 0, nil, Vector3.new(0, 0, 30))
		t.near(pos(p), Vector3.new(0, 1, 0))
		Stage.update(stage, 0, nil, Vector3.new(0, 0, 2))
		t.near(pos(p), Vector3.new(0, 7, 0))
	end)

	t.test("juez: un solido que se mueve mata donde esta en ese segundo", function()
		local _, solids = judge({
			part({ 0, 1, 0 }, { Solid = true }, 1),
			part({ 50, 0, 0 }, { Target = 1, Anim = "move", At = 10, Duration = 1, Move = { 20, 0, 0 } }),
		})
		t.eq(#solids, 1)
		t.ok(Stage.blockedAt(solids, 0, 0, 0.5, 5), "antes del move, en el origen")
		t.no(Stage.blockedAt(solids, 0, 0, 0.5, 15), "despues ya no esta ahi")
		t.ok(Stage.blockedAt(solids, 20, 0, 0.5, 15), "esta 20 studs mas alla")
	end)

	t.test("juez: lo que se va al acercarse no mata; lo que llega, si", function()
		local _, solids = judge({
			part({ 0, 1, 0 }, { Solid = true, Anim = "vanish", Area = 12 }),
			part({ 30, 1, 0 }, { Solid = true, Anim = "rise", Area = 12 }),
		})
		t.no(Stage.blockedAt(solids, 0, 0, 0.5, 0), "se esfumo antes de llegar")
		t.ok(Stage.blockedAt(solids, 30, 0, 0.5, 0), "subio antes de llegar: mata")
	end)

	t.test("un trigger de canal tine todo el canal desde su segundo", function()
		local model = Instance.new("Model")
		local inChannel = Instance.new("Part")
		inChannel.Color = Color3.new(1, 1, 1)
		inChannel:SetAttribute("Channel", 2)
		inChannel.Parent = model
		local group = Instance.new("Model")
		local inside = Instance.new("Part")
		inside.Color = Color3.new(1, 1, 1)
		inside:SetAttribute("Channel", 2)
		inside.Parent = group
		group.Parent = model
		local other = Instance.new("Part")
		other.Color = Color3.new(1, 1, 1)
		other:SetAttribute("Channel", 3)
		other.Parent = model
		local tr = Instance.new("Part")
		tr:SetAttribute("Target", 0)
		tr:SetAttribute("TargetChannel", 2)
		tr:SetAttribute("Anim", "tint")
		tr:SetAttribute("At", 4)
		tr:SetAttribute("Duration", 1)
		tr:SetAttribute("Tint", Color3.new(1, 0, 0))
		tr.Parent = model
		local stage = Stage.attach(model)
		Stage.update(stage, 1, nil)
		t.near(inChannel.Color.G, 1, 1e-3, "antes del segundo, como era")
		Stage.update(stage, 10, nil)
		t.near(inChannel.Color.G, 0, 1e-3, "rojo")
		t.near(inside.Color.G, 0, 1e-3, "tambien dentro de un Model")
		t.near(other.Color.G, 1, 1e-3, "otro canal no cambia")
		t.ok(tr.Color.G > 0.5, "el trigger no se tine a si mismo")
	end)

	t.test("particulas: el emisor se enciende solo dentro de su tramo", function()
		local model = Instance.new("Model")
		local marker = Instance.new("Part")
		marker:SetAttribute("Emit", "sparks")
		marker:SetAttribute("At", 4)
		marker:SetAttribute("Duration", 2)
		marker.Parent = model
		local stage = Stage.attach(model)
		t.eq(#stage.emitters, 1)
		local emitter = stage.emitters[1].emitter
		Stage.update(stage, 3, nil)
		t.eq(emitter.Enabled, false)
		Stage.update(stage, 5, nil)
		t.eq(emitter.Enabled, true)
		Stage.update(stage, 7, nil)
		t.eq(emitter.Enabled, false)
		local unknown = Instance.new("Part")
		unknown:SetAttribute("Emit", "lava")
		unknown.Parent = model
		t.eq(#Stage.attach(model).emitters, 1, "un efecto que no existe se ignora")
	end)

	t.test("sonidos: suenan una vez al pasar por su segundo, no al saltar", function()
		local model = Instance.new("Model")
		local marker = Instance.new("Part")
		marker:SetAttribute("Sfx", "collect")
		marker:SetAttribute("At", 5)
		marker.Parent = model
		local stage = Stage.attach(model)
		t.eq(#stage.sounds, 1)
		local plays = 0
		stage.sounds[1].sound = { Play = function() plays += 1 end, Destroy = function() end }
		Stage.update(stage, 4.8, nil)
		Stage.update(stage, 5.1, nil)
		t.eq(plays, 1, "al pasar")
		Stage.update(stage, 5.3, nil)
		t.eq(plays, 1, "una sola vez")
		Stage.update(stage, 2, nil)
		Stage.update(stage, 20, nil)
		t.eq(plays, 1, "un salto no suena")
		t.eq(Stage.soundId("123456"), "rbxassetid://123456")
		t.no(Stage.soundId("nada"))
	end)

	t.test("la frontera acepta las animaciones y atributos nuevos", function()
		local data = LevelData.sanitize({ meta = {}, turns = {}, objects = {
			part({ 0, 0, 0 }, { Anim = "key", Move = { 1, 2, 3 }, Turn = { 0, 90, 0 }, Scale = 2, Fade = 0.5, Tint = { 255, 0, 0 }, Area = 10, Spread = 4 }),
		} })
		local a = data.objects[1].a
		t.eq(a.Anim, "key")
		t.eq(a.Move[2], 2)
		t.eq(a.Turn[2], 90)
		t.eq(a.Scale, 2)
		t.eq(a.Area, 10)
		t.eq(a.Tint[1], 255)
	end)
end
