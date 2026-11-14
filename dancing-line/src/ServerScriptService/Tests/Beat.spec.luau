--[[
	Beat: el reloj del ritmo (14/11/2026, fase H2). Sabe en qué golpe va la
	canción y da un latido suave (sin destellos).
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Beat = require(Modules:WaitForChild("Beat"))
local Config = require(Modules:WaitForChild("Config"))

return function(t)
	t.test("el golpe sale del segundo, el tempo y el primer golpe", function()
		t.eq(Beat.at(0, 120, 0), 0)
		t.eq(Beat.at(1, 120, 0), 2)
		t.eq(Beat.at(1.5, 120, 0.5), 2)
		t.eq(Beat.at(3, 0, 0), 0, "sin tempo, nada")
	end)

	t.test("el latido: sube rápido pero no de golpe, y se apaga antes del siguiente", function()
		t.eq(Beat.envelope(-0.5), 0, "antes del primer golpe, nada")
		t.eq(Beat.envelope(0), 0, "justo en el golpe aún no ha subido (no destella)")
		local peak = Beat.envelope(Beat.RISE)
		t.ok(peak > 0.8, "arriba enseguida: " .. peak)
		t.ok(Beat.envelope(0.9) < 0.01, "casi apagado antes del siguiente")
		t.ok(Beat.envelope(1 + Beat.RISE) < peak, "el primero del compás pesa más")
		local last = 2
		for k = 1, 9 do
			local v = Beat.envelope(Beat.RISE + k * 0.1)
			t.ok(v <= last, "baja sin rebotes")
			last = v
		end
	end)

	t.test("las canciones de la plaza tienen su tempo medido", function()
		local lista = Config.lobbyMusic
		if typeof(lista) == "string" then
			lista = { lista }
		end
		for _, id in ipairs(lista or {}) do
			local info = Beat.TRACKS[id]
			t.ok(info ~= nil, "tempo de " .. id)
			if info then
				t.ok(info.bpm >= 50 and info.bpm <= 200, "tempo razonable " .. id)
			end
		end
		Beat.register("rbxassetid://1", 100, 0.2)
		t.eq(Beat.TRACKS["rbxassetid://1"].bpm, 100)
		Beat.TRACKS["rbxassetid://1"] = nil
	end)
end
