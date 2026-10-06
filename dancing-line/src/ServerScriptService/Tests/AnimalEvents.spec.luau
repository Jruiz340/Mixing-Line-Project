-- AnimalEvents: las reglas de los eventos con animales que paga el servidor.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local AnimalEvents = require(Modules:WaitForChild("AnimalEvents"))
local Lobby = require(Modules:WaitForChild("Lobby"))
local Achievements = require(Modules:WaitForChild("Achievements"))

return function(t)
	t.test("cada evento esta en una zona que existe y el logro de todos los pide todos", function()
		for _, e in ipairs(AnimalEvents.LIST) do
			t.ok(Lobby.BIOME_BY_ID[e.biome], e.id)
			t.ok(e.minTime < e.maxTime, e.id)
		end
		t.eq(Achievements.byId("guardabosques").goal, #AnimalEvents.LIST)
		t.ok(Achievements.byId("ladron-pollitos").secret, "el del pollito es secreto")
	end)

	t.test("acabar: ni muy rapido, ni muy tarde, y con espera entre premios", function()
		local rec, why = AnimalEvents.finish(nil, "pollito", 100, 110, 1000)
		t.eq(rec, nil, "en 10 s no se aguantan 25")
		t.eq(why, "muy rapido")
		t.eq(AnimalEvents.finish(nil, "pollito", 100, 400, 1000), nil, "demasiado tarde")
		t.eq(AnimalEvents.finish(nil, "nada", 100, 130, 1000), nil, "no existe")
		local r1, n1 = AnimalEvents.finish(nil, "pollito", 100, 126, 1000)
		t.eq(n1, 40)
		t.eq(AnimalEvents.doneCount(r1), 1)
		local r2, n2, wait = AnimalEvents.finish(r1, "pollito", 200, 226, 1100)
		t.eq(n2, 0, "en espera")
		t.ok(wait and wait > 0)
		local _, n3 = AnimalEvents.finish(r2, "pollito", 300, 326, 1000 + AnimalEvents.COOLDOWN + 1)
		t.eq(n3, 40, "pasada la espera, otra vez")
		local r4 = AnimalEvents.finish(r1, "mono", 0, 5, 2000)
		t.eq(AnimalEvents.doneCount(r4), 2)
	end)

	t.test("los logros nuevos se cuentan con sus contadores", function()
		local st = Achievements.stats({ _stats = { pollito = 1, animalEvents = 9, animalFriends = 15 } }, "x")
		local ids = {}
		for _, def in ipairs(Achievements.newlyDone(st, {})) do
			ids[def.id] = true
		end
		t.ok(ids["ladron-pollitos"] and ids["guardabosques"] and ids["amigo-animales"])
	end)
end
