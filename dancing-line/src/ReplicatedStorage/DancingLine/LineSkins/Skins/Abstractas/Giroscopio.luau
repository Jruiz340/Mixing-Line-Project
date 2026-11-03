--!nonstrict
-- Giroscopio: tres anillos de cardán de latón, plata y cobre con marcas
-- grabadas que giran en ejes distintos alrededor de un cristal de energía.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local sin, cos, clamp = math.sin, math.cos, math.clamp

local BRASS = "#d4a640"
local SILVER = "#c8d0d8"
local COPPER = "#c8743a"
local GEM = "#4dfff0"

local function gimbal(b, bone, radius, thick, col, mat, axisA, tickCol)
	-- anillo en el plano XY local (normal = Z)
	b:ring(bone, CF() * A(90, 0, 0), radius, thick, 28, col, mat)
	b:ring(bone, CF() * A(90, 0, 0), radius - thick * 0.55, thick * 0.35, 28, Builder.shade(col, -0.25), mat)
	-- marcas grabadas
	for i = 0, 23 do
		local a = math.rad(i * 15)
		local d = V(math.cos(a), math.sin(a), 0)
		local long = i % 6 == 0
		b:box(bone, V(long and 0.05 or 0.03, 0.012, thick * 0.6), CF(d * (radius + thick * 0.45)) * A(0, 0, math.deg(a)), tickCol, "Metal")
	end
	-- ejes / pivotes hacia el anillo exterior
	for _, s in ipairs({ -1, 1 }) do
		local p = axisA * (radius + thick * 0.5) * s
		b:cyl(bone, 0.09, thick * 1.2, Builder.frameX(p, axisA), Builder.shade(col, 0.15), "Metal")
		b:ball(bone, thick * 0.9, p + axisA * 0.05 * s, "#2d333b", "Metal")
	end
end

return {
	id = "giroscopio",
	name = "Giroscopio",
	theme = "Abstractas",
	rarity = "Legendaria",
	description = "Tres anillos de cardán de latón, plata y cobre que giran alrededor de un cristal de energía.",
	line = { color = "#d4a640", material = "Metal" },

	build = function(b)
		b:bone("base", "root", V(0, 0.18, 0))
		b:bone("outer", "base", CF())
		b:bone("middle", "outer", CF())
		b:bone("inner", "middle", CF())
		b:bone("gem", "base", CF())
		b:bone("halo", "base", CF())

		gimbal(b, "outer", 0.6, 0.05, BRASS, "Metal", V(0, 1, 0), "#7a5a1a")
		gimbal(b, "middle", 0.47, 0.045, SILVER, "Metal", V(1, 0, 0), "#5a6470")
		gimbal(b, "inner", 0.34, 0.04, COPPER, "Metal", V(0, 1, 0), "#6a3410")

		-- cristal de energía central (octaedro doble)
		b:collect("gemParts", function()
			b:crystal("gem", V(0, 0, 0), V(0, 1, 0), 0.11, 0.0, 0.17, 6, GEM, "Glass", 0.05, 0.17)
			b:ball("gem", 0.12, V(), "#ffffff", "Neon", 0.2)
		end)
		b:collect("halo", function()
			b:ball("halo", 0.3, V(), GEM, "Neon", 0.8)
		end)
		-- pequeñas gemas en el anillo exterior
		for i = 0, 3 do
			local a = math.rad(i * 90 + 45)
			b:ball("outer", 0.06, V(math.cos(a) * 0.6, math.sin(a) * 0.6, -0.03), i % 2 == 0 and "#ff4d6d" or "#4d8cff", "Glass")
		end
		b:collect("light", function()
			b:light("gem", V(), GEM, 10, 2)
		end)
		b:emitter("gem", CF(), "sparkle", { Rate = 8, Color = { GEM, "#ffffff" }, Speed = { 0.4, 1 }, Size = { 0.1, 0 } })
		b:collect("burst", function()
			b:emitter("gem", CF(), "burst", { Color = { GEM, BRASS } })
		end)
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		local boost = 1 + m * 0.8 + s.turn * 3
		p.base = CF(0, sin(t * 1.7) * 0.04, 0) * A(-6 * m, 0, -s.lean * 18)
		p.outer = A(0, t * 35 * boost, 0)
		p.middle = A(t * 55 * boost, 0, 0)
		p.inner = A(0, t * 80 * boost, 0) * A(0, 0, 0)
		p.gem = A(0, t * 220, 0)
		local pulse = 0.5 + 0.5 * sin(t * 4)
		fx:stretch("halo", V(1, 1, 1) * (0.8 + pulse * 0.4))
		fx:light("light", 1.3 + pulse * 1.3)
	end,

	onTurn = function(fx)
		fx:emit("burst", 12)
	end,

	decor = {
		every = 1.0,
		life = 2.4,
		variants = 2,
		max = 18,
		build = function(b, v)
			b:bone("g", "root", V(v == 1 and -0.26 or 0.26, 0.52, 0))
			local r = v == 1 and 0.1 or 0.075
			b:cyl("g", 0.03, r * 2, CF() * A(0, 0, 90), v == 1 and BRASS or COPPER, "Metal")
			b:cyl("g", 0.04, r * 0.7, CF() * A(0, 0, 90), "#2d333b", "Metal")
			local teeth = v == 1 and 10 or 8
			for i = 0, teeth - 1 do
				local a = math.rad(i * 360 / teeth)
				b:box("g", V(0.04, 0.03, 0.035), CF(math.cos(a) * (r + 0.015), 0, math.sin(a) * (r + 0.015)) * A(0, -math.deg(a), 0), v == 1 and BRASS or COPPER, "Metal")
			end
		end,
		animate = function(p, age, seed, fx)
			p.g = A(0, age * (seed % 2 == 0 and 120 or -120), 0)
			local g = clamp(age / 0.2, 0, 1)
			fx:stretch("g", V(g, 1, g))
		end,
	},
}
