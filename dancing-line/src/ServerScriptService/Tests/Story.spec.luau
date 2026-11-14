--[[
	Story: la historia del prólogo (13/11/2026). Corta, una frase por plano,
	saltable, con premio una sola vez.
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Story = require(Modules:WaitForChild("Story"))
local LevelCovers = require(Modules:WaitForChild("LevelCovers"))

return function(t)
	t.test("la cinemática dura entre 45 y 110 s, una frase por plano", function()
		local s = Story.prologueSeconds()
		t.ok(s >= 45 and s <= 110, "dura " .. s)
		for _, shot in ipairs(Story.PROLOGUE) do
			t.ok(#shot.text <= 110, "frase corta: " .. shot.text)
			t.ok(shot.seconds >= 2, "cada plano se deja ver")
		end
	end)

	t.test("los cuatro canales tienen portada", function()
		t.eq(#Story.CHANNELS, 4)
		for _, ch in ipairs(Story.CHANNELS) do
			t.ok(LevelCovers.RECIPES[ch.cover] ~= nil, "portada " .. ch.cover)
		end
	end)

	t.test("el recorrido: pocas paradas, frases cortas", function()
		t.ok(#Story.TOUR >= 5 and #Story.TOUR <= 8)
		for _, stop in ipairs(Story.TOUR) do
			t.ok(stop.find ~= nil, "mira a algo: " .. stop.id)
			t.ok(#stop.text <= 130, "frase corta: " .. stop.id)
		end
	end)

	t.test("el Campamento se cura con los canales recuperados", function()
		t.eq(Story.campStage(nil), 0)
		t.eq(Story.campStage({}), 0)
		local progress = { PrimeraLuz = { done = true }, RutaDeAmbar = { done = false, best = 0.5 }, LaFragua = true }
		t.eq(Story.campStage(progress), 2)
		t.eq(#Story.CAMP_STEPS, #Story.CAMP_LEVELS)
		-- no se puede "ver" más de lo recuperado, ni ir hacia atrás
		local seen = Story.seeCamp(nil, 4, progress)
		t.eq(seen.camp, 2)
		t.eq(Story.seeCamp(seen, 1, progress).camp, 2)
		t.eq(Story.seeCamp(seen, "x", progress).camp, 2)
		-- acabar el prólogo no borra lo visto
		local done = Story.finish(seen)
		t.eq(done.camp, 2)
	end)

	t.test("acabar el prólogo da el premio una sola vez", function()
		local r = Story.record(nil)
		t.eq(r.prologue, false)
		local done, reward = Story.finish(r)
		t.eq(done.prologue, true)
		t.eq(reward.notas, 100)
		t.eq(reward.hearts, 1)
		local again, none = Story.finish(done)
		t.eq(again.prologue, true)
		t.eq(none, nil)
	end)
end
