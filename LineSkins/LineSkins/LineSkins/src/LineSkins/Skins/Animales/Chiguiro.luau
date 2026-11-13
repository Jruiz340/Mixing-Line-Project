--!nonstrict
-- Chigüiro Zen (estilo vóxel): un chigüiro (capibara) de los Llanos, tranquilo
-- y regordete, que camina sin afán con una naranja en la cabeza. Cierra los
-- ojos de felicidad de vez en cuando y deja rodajas de naranja en el camino.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local grid, stamp = Builder.grid, Builder.stamp
local sin, cos, abs, clamp, exp = math.sin, math.cos, math.abs, math.clamp, math.exp

local PX = 0.04

local PAL = {
	B = { "#9a6a40", "Fabric" }, b = { "#7e5432", "Fabric" }, c = { "#b5865a", "Fabric" }, d = { "#5e3f25", "Fabric" },
	K = "#1e140c", N = "#3a271a", p = "#c88a7a", W = "#ffffff",
	O = "#ff9a1f", o = "#f07c0a", L = "#4fae3a", l = "#2f7d2a", S = "#6b4a2a", Y = "#ffe08a",
}

local function fur(w, h, seed)
	local rows = grid(w, h, "B")
	for y = 1, h do
		for x = 1, w do
			local v = bit32.bxor(x * 73856093, y * 19349663, seed * 83492791) % 9
			if v == 0 then
				Builder.setPx(rows, x, y, "b")
			elseif v == 4 then
				Builder.setPx(rows, x, y, "c")
			end
		end
	end
	return rows
end

return {
	id = "chiguiro_zen",
	name = "Chigüiro Zen",
	theme = "Animales",
	rarity = "Épica",
	description = "Un chigüiro de los Llanos, tranquilo y regordete, que pasea con una naranja en la cabeza.",
	line = { color = "#a0754a", material = "SmoothPlastic" },
	estela = { color = { "#c79a66", "#a0754a" }, width = 0.62, life = 1.0 },

	build = function(b)
		local legH = 4
		local bodyY = -0.5 + legH * PX + 4.5 * PX
		b:bone("body", "root", V(0, bodyY, 0.12))
		b:bone("head", "body", V(0, 2 * PX, -8.5 * PX))
		b:bone("eyes", "head", V(0, 1.5 * PX, 0))
		b:bone("earL", "head", V(-3 * PX, 4 * PX, 2 * PX))
		b:bone("earR", "head", V(3 * PX, 4 * PX, 2 * PX))
		b:bone("orange", "head", V(0, 4 * PX, 0.5 * PX))
		b:bone("legFL", "body", V(-3.5 * PX, -4.5 * PX, -5 * PX))
		b:bone("legFR", "body", V(3.5 * PX, -4.5 * PX, -5 * PX))
		b:bone("legBL", "body", V(-3.5 * PX, -4.5 * PX, 5 * PX))
		b:bone("legBR", "body", V(3.5 * PX, -4.5 * PX, 5 * PX))

		-- cuerpo barrilito
		b:pixelBox("body", V(0, 0, 0), V(10, 9, 15), PX, PAL, "B", {
			left = fur(15, 9, 1), front = fur(10, 9, 2), back = fur(10, 9, 3), top = fur(10, 15, 4), bottom = grid(10, 15, "c"),
		})
		-- lomo un poco más alto atrás
		b:pixelBox("body", V(0, 5 * PX, 3 * PX), V(8, 1, 7), PX, PAL, "b", { top = fur(8, 7, 5) })

		-- cabeza rectangular con hocico grande
		b:pixelBox("head", V(0, 0, 0), V(7, 7, 7), PX, PAL, "B", {
			left = fur(7, 7, 6), top = fur(7, 7, 7), front = fur(7, 7, 8),
		})
		b:pixelBox("head", V(0, -1 * PX, -5 * PX), V(7, 5, 3), PX, PAL, "B", {
			front = {
				"BBBBBBB",
				"BBBBBBB",
				"BBNBNBB",
				"BBBdBBB",
				"BBdBdBB",
			},
			left = { "BBB", "BBB", "BBB", "dBB", "BBB" },
			top = { "bBBBBBb", "BBBBBBB", "BBcBcBB" },
		})
		-- ojos pequeños a los lados (hueso propio: se cierran felices)
		for _, sx in ipairs({ -1, 1 }) do
			b:pixelBox("eyes", V(sx * 3.55 * PX, 0, -1.5 * PX), V(0.2, 1, 1.4), PX, PAL, "K")
			b:pixelBox("eyes", V(sx * 3.62 * PX, 0.25 * PX, -1.8 * PX), V(0.1, 0.4, 0.4), PX, PAL, "W")
		end
		-- orejas
		b:pixelBox("earL", V(0, 0.5 * PX, 0), V(2, 1, 1.5), PX, PAL, "d")
		b:pixelBox("earR", V(0, 0.5 * PX, 0), V(2, 1, 1.5), PX, PAL, "d")

		-- naranja con hojita
		b:pixelBox("orange", V(0, 2 * PX, 0), V(4, 4, 4), PX, PAL, "O", {
			front = { "OoOO", "OOOo", "oOOO", "OOoO" },
			left = { "OOoO", "oOOO", "OOOo", "OoOO" },
			top = { "OOOO", "OSOO", "OOOO", "OOoO" },
		})
		b:pixelBox("orange", V(-0.5 * PX, 4.25 * PX, 0), V(1, 0.5, 1), PX, PAL, "S")
		b:pixelBox("orange", V(0.5 * PX, 4.5 * PX, 0), V(2, 0.4, 1), PX, PAL, "L", { top = { "Ll" } })

		-- patas cortas
		local legFace = { "BBB", "BbB", "BBB", "ddd" }
		for _, n in ipairs({ "legFL", "legFR", "legBL", "legBR" }) do
			b:pixelBox(n, V(0, -2 * PX, 0), V(3, 4, 3), PX, PAL, "B", { front = legFace, back = legFace, left = legFace, right = legFace })
		end

		b:collect("dust", function()
			b:emitter("root", CF(0, -0.48, 0.3), "dust", { Color = "#d9c3a0" })
		end)
		b:collect("hearts", function()
			b:emitter("head", CF(0, 6 * PX, 0), "sparkle", { Rate = 0, Color = { "#ffb347", "#ffe08a" }, Size = { 0.1, 0 }, Speed = { 0.3, 0.6 } })
		end)
	end,

	init = function(fx, s)
		s.step = 0
		s.zenT = 3
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		local ph = s.dist / 1.3 * math.pi * 2
		local air = clamp(s.airT * 5, 0, 1)
		local amp = 28 * m * (1 - air)
		p.legFL = A(sin(ph) * amp, 0, 0)
		p.legBR = A(sin(ph) * amp, 0, 0)
		p.legFR = A(-sin(ph) * amp, 0, 0)
		p.legBL = A(-sin(ph) * amp, 0, 0)
		local bob = abs(sin(ph)) * 0.025 * m
		p.body = CF(0, bob, 0) * A(sin(ph * 2) * 1.5 * m - air * 8, 0, sin(ph) * 2 * m - s.lean * 12)
		p.head = A(sin(t * 1.1) * 3 + sin(ph * 2) * 2 * m, s.lean * 14 + sin(t * 0.5) * 8 * (1 - m), 0)
		-- la naranja hace equilibrio
		p.orange = A(sin(t * 3) * 6 + sin(ph * 2) * 4 * m, t * 10, sin(t * 2.4) * 6 - s.lean * 18)
		p.earL = A(0, 0, -sin(t * 5) * 8)
		p.earR = A(0, 0, sin(t * 5 + 1) * 8)
		-- cada tanto cierra los ojos, feliz
		local zen = t - s.zenT
		if zen > 1.6 then
			s.zenT = t + 4 + (math.floor(t) % 3)
			zen = -1
		end
		local closed = (zen >= 0 and zen < 1.4) or ((t % 3.2) < 0.12)
		fx:stretch("eyes", V(1, closed and 0.2 or 1, 1))
		if zen >= 0 and zen < 0.05 then
			fx:emit("hearts", 4)
		end
		local land = exp(-s.landT * 9)
		fx:stretch("body", V(1 + land * 0.1, 1 - land * 0.12, 1))
		local step = math.floor(ph / math.pi)
		if m > 0.3 and step ~= s.step then
			s.step = step
			fx:emit("dust", 2)
		end
	end,

	onLand = function(fx)
		fx:emit("dust", 10)
	end,

	decor = {
		every = 1.4,
		life = 3,
		variants = 2,
		max = 16,
		build = function(b, v)
			b:bone("sl", "root", CF(v == 1 and -0.26 or 0.26, 0.51, 0) * A(0, v * 50, 0))
			local slice = {
				"..ooo..",
				".oYOYo.",
				"oOYOYOo",
				"oYYWYYo",
				"oOYOYOo",
				".oYOYo.",
				"..ooo..",
			}
			b:pixels("sl", CFrame.fromMatrix(V(), V(1, 0, 0), V(0, 0, -1)), 0.035, slice, PAL, ".", 0.02)
		end,
		animate = function(p, age, seed, fx)
			local g = clamp(age / 0.25, 0, 1)
			fx:stretch("sl", V(g, 1, g))
		end,
	},
}
