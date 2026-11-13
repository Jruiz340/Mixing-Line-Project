--!nonstrict
-- Hélice de ADN: doble hélice que gira con pares de bases de colores
-- (A-T y G-C), esqueleto de fosfatos brillantes y un aura de luz.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local sin, cos, clamp = math.sin, math.cos, math.clamp

local STRAND_A = "#4f8cff"
local STRAND_B = "#ff4fa3"
local BASES = {
	{ "#ffd84d", "#4dff88" }, -- A - T
	{ "#ff8a3a", "#a64dff" }, -- G - C
}
local STEPS = 13
local HEIGHT = 1.3
local RADIUS = 0.28

return {
	id = "helice_adn",
	name = "Hélice de ADN",
	theme = "Abstractas",
	rarity = "Épica",
	description = "Una doble hélice de ADN que gira con pares de bases de colores. ¡Ciencia que brilla!",
	line = { color = "#ff4fa3", material = "Neon" },

	build = function(b)
		b:bone("helix", "root", V(0, 0.22, 0))
		b:bone("spin", "helix", CF())
		local prevA, prevB
		for i = 0, STEPS - 1 do
			local y = -HEIGHT / 2 + HEIGHT * i / (STEPS - 1)
			local a = math.rad(i * 34)
			local pa = V(math.cos(a) * RADIUS, y, math.sin(a) * RADIUS)
			local pb = V(-math.cos(a) * RADIUS, y, -math.sin(a) * RADIUS)
			-- fosfatos y azúcares
			b:ball("spin", 0.085, pa, STRAND_A, "SmoothPlastic")
			b:ball("spin", 0.085, pb, STRAND_B, "SmoothPlastic")
			b:ball("spin", 0.04, pa + V(0, 0.035, 0), "#ffffff", "Neon", 0.2)
			b:ball("spin", 0.04, pb + V(0, 0.035, 0), "#ffffff", "Neon", 0.2)
			-- esqueleto
			if prevA then
				local ma = (prevA + pa) / 2 * 1.08
				local mb = (prevB + pb) / 2 * 1.08
				ma = V(ma.X, (prevA.Y + pa.Y) / 2, ma.Z)
				mb = V(mb.X, (prevB.Y + pb.Y) / 2, mb.Z)
				b:rod("spin", prevA, ma, 0.045, STRAND_A, "SmoothPlastic")
				b:rod("spin", ma, pa, 0.045, STRAND_A, "SmoothPlastic")
				b:rod("spin", prevB, mb, 0.045, STRAND_B, "SmoothPlastic")
				b:rod("spin", mb, pb, 0.045, STRAND_B, "SmoothPlastic")
				b:ball("spin", 0.05, ma, "#9fc0ff", "Neon", 0.1)
				b:ball("spin", 0.05, mb, "#ffb0d6", "Neon", 0.1)
			end
			-- par de bases (dos mitades de distinto color)
			local pair = BASES[(i * 7 % 3 == 0) and 2 or 1]
			local flip = i % 2 == 0
			local c1, c2 = pair[flip and 1 or 2], pair[flip and 2 or 1]
			local mid = (pa + pb) / 2
			b:rod("spin", pa, mid, 0.05, c1, "SmoothPlastic")
			b:rod("spin", mid, pb, 0.05, c2, "SmoothPlastic")
			b:ball("spin", 0.04, mid, "#ffffff", "Neon", 0.3)
			prevA, prevB = pa, pb
		end
		-- aura y anillos de energía
		b:collect("aura", function()
			b:ring("helix", CF(0, -HEIGHT / 2 - 0.05, 0), 0.38, 0.02, 24, STRAND_B, "Neon", 0.3)
			b:ring("helix", CF(0, HEIGHT / 2 + 0.05, 0), 0.38, 0.02, 24, STRAND_A, "Neon", 0.3)
			b:cyl("helix", HEIGHT + 0.1, 0.72, CF() * A(0, 0, 90), "#ffd6f0", "Glass", 0.92)
		end)
		b:collect("light", function()
			b:light("helix", V(), STRAND_B, 9, 1.6)
		end)
		b:emitter("helix", CF(0, 0, 0), "sparkle", { Rate = 8, Color = { STRAND_A, STRAND_B }, Speed = { 0.3, 0.7 }, Size = { 0.1, 0 } })
		b:collect("burst", function()
			b:emitter("helix", CF(), "burst", { Color = { STRAND_A, STRAND_B, "#ffd84d" } })
		end)
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		p.helix = CF(0, sin(t * 1.5) * 0.04, 0) * A(-10 * m + sin(t * 0.9) * 4, 0, -s.lean * 20)
		p.spin = A(0, t * 70 + s.dist * 25, 0)
		local wave = sin(t * 3)
		fx:stretch("spin", V(1 + wave * 0.04, 1 - wave * 0.03, 1 + wave * 0.04))
		fx:light("light", 1.2 + (wave + 1) * 0.6)
	end,

	onTurn = function(fx)
		fx:emit("burst", 12)
	end,

	decor = {
		every = 0.9,
		life = 2,
		variants = 2,
		max = 20,
		build = function(b, v)
			b:bone("bp", "root", V(v == 1 and -0.2 or 0.2, 0.62, 0))
			local pair = BASES[v]
			b:rod("bp", V(-0.12, 0, 0), V(0, 0, 0), 0.04, pair[1], "Neon")
			b:rod("bp", V(0, 0, 0), V(0.12, 0, 0), 0.04, pair[2], "Neon")
			b:ball("bp", 0.06, V(-0.13, 0, 0), STRAND_A, "SmoothPlastic")
			b:ball("bp", 0.06, V(0.13, 0, 0), STRAND_B, "SmoothPlastic")
		end,
		animate = function(p, age, seed, fx)
			p.bp = CF(0, age * 0.3, 0) * A(0, age * 180 + seed * 30, 0)
			local g = clamp(age / 0.2, 0, 1)
			fx:stretch("bp", V(g, g, g))
		end,
	},
}
