-- Varios grupos por pieza (Groups): el formato, la frontera (LevelData) y
-- lo que hacen con ellos los triggers y el juez (Stage).

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Groups = require(Modules:WaitForChild("Groups"))
local LevelData = require(Modules:WaitForChild("LevelData"))
local Stage = require(Modules:WaitForChild("Stage"))

local nextId = 0
local function levelWith(objects)
	nextId += 1
	return {
		bpm = 120, studsPerBeat = 7, turns = { 1, 2 },
		scene = { version = 1, meta = { updated = nextId }, turns = { 1, 2 }, objects = objects },
		dataId = "__spec_groups_" .. nextId,
	}
end

local function part(p, a, g, gs)
	return { t = "part", shape = "Block", p = p, r = { 0, 0, 0 }, s = { 4, 4, 4 }, c = { 200, 200, 200 }, m = "SmoothPlastic", tr = 0, a = a, g = g, gs = gs }
end

return function(t)
	t.test("clean: enteros validos, sin repetir, sin el principal, como mucho nueve", function()
		t.eq(Groups.format(Groups.clean("3, 7 12,3", nil)), "3,7,12")
		t.eq(Groups.format(Groups.clean({ 5, 0, -1, 2.5, 10000, 6 }, 5)), "6")
		local many = {}
		for i = 1, 20 do
			many[i] = i
		end
		t.eq(#Groups.clean(many), Groups.MAX - 1)
		t.eq(#Groups.clean(nil), 0)
	end)

	t.test("of / has: el principal y los demas", function()
		local p = Instance.new("Part")
		p:SetAttribute("Group", 4)
		p:SetAttribute("Groups", "9,11")
		t.eq(table.concat(Groups.of(p), ","), "4,9,11")
		t.ok(Groups.has(p, 11))
		t.no(Groups.has(p, 5))
		local q = Instance.new("Part")
		t.eq(#Groups.of(q), 0)
		t.no(Groups.any(q))
	end)

	t.test("la frontera limpia gs y los datos van y vuelven", function()
		local data = LevelData.sanitize({ meta = {}, turns = {}, objects = {
			part({ 0, 0, 0 }, nil, 3, { 3, 8, "x", 9 }),
			{ t = "model", n = "M", g = 2, gs = { 5 }, parts = { part({ 1, 1, 1 }) } },
		} })
		t.eq(Groups.format(data.objects[1].gs), "8,9", "sin el principal ni basura")
		t.eq(Groups.format(data.objects[2].gs), "5")
		local model = LevelData.buildModel(data, "S")
		local back = LevelData.objectsFromModel(model)
		t.eq(Groups.format(back[1].gs), "8,9")
		t.eq(back[1].g, 3)
		t.eq(Groups.format(back[2].gs), "5")
		model:Destroy()
	end)

	t.test("un nivel viejo (solo g) no gana gs", function()
		local data = LevelData.sanitize({ meta = {}, turns = {}, objects = { part({ 0, 0, 0 }, nil, 3) } })
		t.no(data.objects[1].gs)
	end)

	t.test("un trigger anima a una pieza por un grupo que no es el principal", function()
		local model = Instance.new("Model")
		local p = Instance.new("Part")
		p.Size = Vector3.new(2, 2, 2)
		p.CFrame = CFrame.new(0, 1, 0)
		p:SetAttribute("Group", 1)
		p:SetAttribute("Groups", "7")
		p.Parent = model
		local trigger = Instance.new("Part")
		trigger:SetAttribute("Target", 7)
		trigger:SetAttribute("Anim", "rise")
		trigger:SetAttribute("At", 10)
		trigger.Parent = model
		local stage = Stage.attach(model)
		Stage.update(stage, 5, nil)
		t.ok(p.CFrame.Position.Y < 0, "escondida antes del trigger del grupo 7")
		Stage.update(stage, 20, nil)
		t.near(p.CFrame.Position, Vector3.new(0, 1, 0))
		model:Destroy()
	end)

	t.test("el juez: entra con el primer trigger de entrada de cualquiera de sus grupos", function()
		local _, solids = Stage.judge(levelWith({
			part({ 0, 0, 0 }, { Solid = true }, 1, { 2 }),
			part({ 50, 0, 0 }, { Target = 1, Anim = "rise", At = 12 }),
			part({ 60, 0, 0 }, { Target = 2, Anim = "appear", At = 8 }),
			part({ 70, 0, 0 }, { Target = 2, Anim = "vanish", At = 30 }),
		}))
		t.eq(#solids, 1)
		t.eq(solids[1].from, 8)
		t.eq(solids[1].until_, 30)
	end)
end
