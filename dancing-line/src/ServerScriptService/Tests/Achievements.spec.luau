-- Achievements: las estadisticas salen del registro y los logros se
-- cumplen una sola vez.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Achievements = require(Modules:WaitForChild("Achievements"))
local Skins = require(Modules:WaitForChild("Skins"))

return function(t)
	t.test("stats: contadores limpios y lo que se deduce del progreso", function()
		local data = {
			_stats = { runs = 12.6, deaths = -3, finishes = "x" },
			_wallet = { skins = { neon = true, fuego = true } },
			Tutorial = { done = true, diamonds = 10, crowns = 3 },
			Otro = { done = false, diamonds = 4, crowns = 1 },
			_settings = { guide = true },
		}
		local st = Achievements.stats(data, "Tutorial")
		t.eq(st.runs, 12)
		t.eq(st.deaths, 0)
		t.eq(st.finishes, 0)
		t.eq(st.tutorial, 1)
		t.eq(st.diamonds, 14)
		t.eq(st.perfects, 1)
		t.eq(st.threeCrowns, 1)
		t.eq(st.skinsOwned, 2)
	end)

	t.test("newlyDone: solo los nuevos, y una vez", function()
		local st = Achievements.stats({ Tutorial = { done = true, diamonds = 10, crowns = 3 }, _stats = { finishes = 1 } }, "Tutorial")
		local fresh = Achievements.newlyDone(st, {})
		local ids = {}
		for _, def in ipairs(fresh) do
			ids[def.id] = true
		end
		t.ok(ids["primer-paso"] and ids["primera-victoria"] and ids.perfecto and ids.rey)
		t.no(ids.maratonista)
		t.eq(#Achievements.newlyDone(st, ids), 0)
		local cur, goal = Achievements.progress(Achievements.byId("maratonista"), st)
		t.eq(cur, 0)
		t.eq(goal, 100)
	end)

	t.test("cada logro mide algo que existe y su diseño existe", function()
		local st = Achievements.stats({}, "Tutorial")
		for _, def in ipairs(Achievements.LIST) do
			t.ok(st[def.stat] ~= nil, def.id .. ": " .. def.stat)
			if def.skin then
				t.ok(Skins.byId(def.skin), def.id .. ": " .. def.skin)
			end
		end
	end)

	t.test("fame: los records valen mas que repetir, y sin nada es 0", function()
		t.eq(Achievements.fame(Achievements.stats(nil, "tutorial")), 0)
		t.eq(Achievements.fame({ diamonds = 10, crowns = 3, finishes = 2 }), 10 + 9 + 4)
	end)
end
