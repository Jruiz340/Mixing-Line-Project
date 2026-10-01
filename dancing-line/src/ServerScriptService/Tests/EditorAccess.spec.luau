-- Quien puede usar el editor y con que topes (EditorAccess). Las pruebas
-- cambian Config.editorOpen un momento y lo devuelven siempre.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Config = require(Modules:WaitForChild("Config"))
local LevelData = require(Modules:WaitForChild("LevelData"))
local EditorAccess = require(Modules:WaitForChild("EditorAccess"))

local OWNER = next(Config.editors)
local PLAYER = 1 -- una cuenta que no esta en Config.editors

local function withOpen(open, fn)
	local before = Config.editorOpen
	Config.editorOpen = open
	local ok, err = pcall(fn)
	Config.editorOpen = before
	if not ok then
		error(err, 0)
	end
end

local function levelWith(objects, partsPerModel)
	local list = {}
	for i = 1, objects do
		if partsPerModel then
			local parts = {}
			for j = 1, partsPerModel do
				parts[j] = { t = "part", p = { j, 0, 0 } }
			end
			list[i] = { t = "model", parts = parts }
		else
			list[i] = { t = "part", p = { i, 0, 0 } }
		end
	end
	return { objects = list }
end

return function(t)
	t.test("un dueno edita y marca oficiales; con el editor cerrado, nadie mas", function()
		withOpen(false, function()
			t.ok(OWNER ~= nil, "Config.editors tiene al menos una cuenta")
			t.ok(EditorAccess.canEdit(OWNER))
			t.ok(EditorAccess.canMarkOfficial(OWNER))
			t.no(EditorAccess.canEdit(PLAYER))
			t.no(EditorAccess.canMarkOfficial(PLAYER))
			t.eq(select(2, EditorAccess.check(PLAYER, levelWith(1), 0, true)), "sin permiso")
		end)
	end)

	t.test("con el editor abierto, un jugador edita pero no marca oficiales", function()
		withOpen(true, function()
			t.ok(EditorAccess.canEdit(PLAYER))
			t.no(EditorAccess.canMarkOfficial(PLAYER))
		end)
	end)

	t.test("topes de un jugador: piezas, partes y cantidad de niveles", function()
		withOpen(true, function()
			local limits = EditorAccess.limits(PLAYER)
			t.ok(limits.objects <= LevelData.MAX_OBJECTS)
			t.ok(EditorAccess.check(PLAYER, levelWith(10), 0, true))
			local ok, why = EditorAccess.check(PLAYER, levelWith(limits.objects + 1), 0, true)
			t.no(ok)
			t.ok(string.find(why, "piezas", 1, true) ~= nil, why)
			ok, why = EditorAccess.check(PLAYER, levelWith(2, math.ceil(limits.parts / 2) + 1), 0, true)
			t.no(ok)
			t.ok(string.find(why, "partes", 1, true) ~= nil, why)
			ok = EditorAccess.check(PLAYER, levelWith(1), limits.levels, true)
			t.no(ok, "uno nuevo pasado el tope de niveles")
			t.ok(EditorAccess.check(PLAYER, levelWith(1), limits.levels, false), "guardar uno que ya existe si se puede")
		end)
	end)

	t.test("un dueno no tiene la espera ni los topes de jugador", function()
		local limits = EditorAccess.limits(OWNER)
		t.eq(limits.saveCooldown, 0)
		t.eq(limits.objects, LevelData.MAX_OBJECTS)
		t.ok(EditorAccess.check(OWNER, levelWith(2000), 0, true))
	end)

	t.test("count: un Model cuenta una pieza y sus partes", function()
		local objects, parts = EditorAccess.count(levelWith(3, 4))
		t.eq(objects, 3)
		t.eq(parts, 12)
	end)
end
