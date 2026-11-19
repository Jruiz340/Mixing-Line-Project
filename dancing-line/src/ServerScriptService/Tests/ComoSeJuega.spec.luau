-- Cómo se juega (18/11/2026): todos los juegos de mesa tienen su nota
-- (meta, de 2 a 4 pasos, cómo se gana y qué tocar), corta y sin emojis.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")

return function(t)
	local BoardGames = require(Modules:WaitForChild("BoardGames"))
	local Como = require(Modules:WaitForChild("ComoSeJuega"))

	local function corto(s, max)
		return type(s) == "string" and #s > 5 and utf8.len(s) ~= nil and utf8.len(s) <= max
	end
	local function sinEmoji(s)
		for _, cp in utf8.codes(s) do
			if cp >= 0x2190 and cp ~= 0x2026 then
				return false
			end
		end
		return true
	end

	t.test("cómo se juega: los 20 juegos con meta, pasos, cómo se gana y qué tocar", function()
		local n = 0
		for _, g in ipairs(BoardGames.LIST) do
			n += 1
			local c = Como[g.id]
			t.ok(c ~= nil, g.id .. ": tiene su nota")
			if c then
				t.ok(corto(c.meta, 80), g.id .. ": meta corta")
				t.ok(type(c.pasos) == "table" and #c.pasos >= 2 and #c.pasos <= 4, g.id .. ": de 2 a 4 pasos")
				for _, p in ipairs(c.pasos or {}) do
					t.ok(corto(p, 190) and sinEmoji(p), g.id .. ": paso corto y sin emojis")
				end
				t.ok(corto(c.gana, 160) and sinEmoji(c.gana), g.id .. ": cómo se gana")
				t.ok(corto(c.toca, 100), g.id .. ": qué tocar")
			end
		end
		t.eq(n, 20, "los 5 del club y los 15 de la Galería")
		for id in pairs(Como) do
			t.ok(BoardGames.BY_ID[id] ~= nil, id .. ": es un juego que existe")
		end
	end)
end
