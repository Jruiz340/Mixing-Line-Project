--!nonstrict
-- Geoda de Amatista: una roca de cueva flotante de la que brotan cristales
-- violetas con un núcleo que late de luz. Fragmentos orbitan a su alrededor.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local sin, cos, clamp = math.sin, math.cos, math.clamp

local ROCK = "#55505c"
local ROCK_D = "#3d3943"
local ROCK_L = "#6e6876"
local AME = "#9b5de5"
local AME_L = "#c9a2ff"
local AME_D = "#6a33b8"
local CORE = "#e9b8ff"

return {
	id = "geoda_amatista",
	name = "Geoda de Amatista",
	theme = "Naturaleza",
	rarity = "Legendaria",
	description = "Una geoda flotante de la cueva con cristales de amatista y un núcleo que late de luz.",
	line = { color = "#8f55d6", material = "Glass", transparency = 0.15 },

	build = function(b)
		b:bone("float", "root", V(0, 0.05, 0))
		b:bone("geode", "float", CF())
		b:bone("orbit", "float", CF())
		b:bone("core", "geode", V(0, 0.05, 0))

		-- roca: cuenco irregular hecho de rocas superpuestas
		b:ellipsoid("geode", V(0.78, 0.42, 0.72), CF(0, -0.12, 0), ROCK, "Slate")
		local rocks = {
			{ V(0.28, -0.05, 0.12), V(0.3, 0.28, 0.32), ROCK_L },
			{ V(-0.26, -0.06, -0.1), V(0.32, 0.3, 0.3), ROCK },
			{ V(0.08, -0.07, -0.3), V(0.36, 0.26, 0.24), ROCK_D },
			{ V(-0.1, -0.05, 0.3), V(0.34, 0.26, 0.24), ROCK_L },
			{ V(0.0, -0.3, 0.0), V(0.4, 0.2, 0.36), ROCK_D },
			{ V(0.3, -0.2, -0.18), V(0.2, 0.2, 0.22), ROCK },
			{ V(-0.3, -0.22, 0.2), V(0.22, 0.18, 0.2), ROCK_D },
		}
		for i, r in ipairs(rocks) do
			b:box("geode", r[2] * 0.82, CF(r[1]) * A(i * 23, i * 41, i * 17), r[3], "Slate")
		end
		-- borde interior de cuarzo blanco (anillo de la geoda)
		b:ring("geode", CF(0, 0.07, 0), 0.3, 0.07, 18, "#e8e2f0", "Marble")
		b:ring("geode", CF(0, 0.06, 0), 0.26, 0.05, 16, AME_D, "Glass")
		-- vetas de mineral en la roca
		for i = 0, 5 do
			local a = math.rad(i * 60 + 10)
			b:rod("geode", V(math.cos(a) * 0.34, -0.05, math.sin(a) * 0.32), V(math.cos(a + 0.4) * 0.3, -0.26, math.sin(a + 0.4) * 0.28), 0.02, i % 2 == 0 and "#b98be8" or "#d9cfa0", "Neon", 0.4)
		end

		-- racimo de cristales
		local crystals = {
			{ V(0, 0.02, 0), V(0, 1, 0), 0.09, 0.42, 0.16, AME },
			{ V(0.12, 0.03, 0.05), V(0.45, 1, 0.15), 0.065, 0.28, 0.12, AME_L },
			{ V(-0.13, 0.03, 0.03), V(-0.5, 1, 0.1), 0.07, 0.3, 0.12, AME },
			{ V(0.04, 0.03, -0.13), V(0.1, 1, -0.45), 0.06, 0.26, 0.1, AME_L },
			{ V(-0.05, 0.03, 0.14), V(-0.1, 1, 0.5), 0.06, 0.24, 0.1, AME_D },
			{ V(0.17, 0.04, -0.1), V(0.6, 0.8, -0.4), 0.04, 0.16, 0.08, AME_L },
			{ V(-0.18, 0.04, -0.12), V(-0.6, 0.8, -0.4), 0.045, 0.16, 0.08, AME },
			{ V(0.15, 0.04, 0.17), V(0.5, 0.8, 0.6), 0.04, 0.14, 0.07, AME_D },
			{ V(-0.2, 0.04, 0.12), V(-0.7, 0.7, 0.4), 0.035, 0.12, 0.06, AME_L },
		}
		for _, c in ipairs(crystals) do
			b:crystal("geode", c[1], c[2], c[3], c[4], c[5], c[3] > 0.065 and 6 or 5, c[6], "Glass", 0.08, false)
		end
		-- núcleo brillante dentro del racimo
		b:collect("core", function()
			b:ball("core", 0.16, V(0, 0, 0), CORE, "Neon", 0.1)
			b:ball("core", 0.26, V(0, 0, 0), AME_L, "Neon", 0.75)
		end)
		b:collect("light", function()
			b:light("core", V(0, 0.15, 0), AME_L, 9, 2)
		end)

		-- fragmentos en órbita
		for i = 0, 3 do
			local a = math.rad(i * 90)
			local p = V(math.cos(a) * 0.62, 0.15 + (i % 2) * 0.12, math.sin(a) * 0.62)
			b:crystal("orbit", p - V(0, 0.06, 0), V(math.cos(a) * 0.3, 1, math.sin(a) * 0.3), 0.035, 0.08, 0.06, 4, i % 2 == 0 and AME_L or AME, "Glass", 0.05, 0.06)
			b:ball("orbit", 0.05, p, CORE, "Neon", 0.6)
		end
		-- polvo de piedrecitas
		for i = 0, 5 do
			local a = math.rad(i * 60 + 30)
			b:box("orbit", V(0.05, 0.04, 0.05), CF(math.cos(a) * 0.5, -0.05 + (i % 3) * 0.05, math.sin(a) * 0.5) * A(i * 30, i * 50, 0), ROCK_L, "Slate")
		end

		b:collect("sparkle", function()
			b:emitter("core", CF(0, 0.15, 0), "sparkle", { Rate = 12, Color = { AME_L, "#ffffff" }, Speed = { 0.4, 1 }, Size = { 0.16, 0.1, 0 } })
		end)
		b:collect("burst", function()
			b:emitter("core", CF(), "sparkle", { Rate = 0, Color = { AME_L, CORE }, Speed = { 2, 4 }, Size = { 0.2, 0 } })
		end)
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		p.float = CF(0, sin(t * 2) * 0.06 + clamp(s.airT * 3, 0, 1) * 0.1, 0) * A(-8 * m, 0, -s.lean * 20)
		p.geode = A(sin(t * 1.3) * 4, t * 25, sin(t * 1.7) * 4)
		p.orbit = A(0, -t * 70, 0)
		local pulse = 0.5 + 0.5 * sin(t * 3.4)
		fx:stretch("core", V(1, 1, 1) * (0.85 + pulse * 0.3))
		fx:light("light", 1.4 + pulse * 1.6)
	end,

	onTurn = function(fx)
		fx:emit("burst", 10)
	end,

	decor = {
		every = 1.0,
		life = 3,
		variants = 2,
		max = 16,
		build = function(b, v)
			local x = v == 1 and -0.25 or 0.25
			b:bone("c", "root", V(x, 0.5, 0))
			b:crystal("c", V(0, 0, 0), V(0, 1, 0), 0.05, 0.14, 0.08, 5, v == 1 and AME or AME_L, "Glass", 0.1)
			b:crystal("c", V(0.06, 0, 0.03), V(0.6, 1, 0.2), 0.035, 0.08, 0.06, 4, AME_D, "Glass", 0.1)
		end,
		animate = function(p, age, seed, fx)
			local g = clamp(age / 0.25, 0, 1)
			fx:stretch("c", V(g, g * (1 + 0.2 * math.sin(g * math.pi)), g))
		end,
	},
}
