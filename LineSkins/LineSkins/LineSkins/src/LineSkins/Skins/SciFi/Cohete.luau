--!nonstrict
-- Cohete Retro: cohete de los años 50 con franjas rojas, remaches, ojos de buey,
-- aletas y una llama que parpadea. Deja nubecitas de humo.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local sin, cos, clamp = math.sin, math.cos, math.clamp

local WHITE = "#eef1f4"
local RED = "#e23b3b"
local RED_D = "#b52a2a"
local STEEL = "#8c96a2"
local DARK = "#3a414b"

return {
	id = "cohete_retro",
	name = "Cohete Retro",
	theme = "Sci-Fi",
	rarity = "Rara",
	description = "Un cohete de los años 50 con franjas, remaches y una llama que nunca se apaga.",
	line = { color = "#ececec", material = "SmoothPlastic" },

	build = function(b)
		b:bone("rocket", "root", V(0, 0.02, 0.05))
		b:bone("spin", "rocket", CF())
		b:bone("flame", "rocket", V(0, 0, 0.52))

		local axis = A(0, 90, 0) -- eje X del cilindro -> -Z
		-- fuselaje
		b:cyl("spin", 0.66, 0.4, CF(0, 0, 0.0) * axis, WHITE, "SmoothPlastic")
		b:cyl("spin", 0.16, 0.36, CF(0, 0, 0.38) * axis, WHITE, "SmoothPlastic")
		-- franjas rojas
		for _, z in ipairs({ -0.2, 0.18 }) do
			b:cyl("spin", 0.06, 0.41, CF(0, 0, z) * axis, RED, "SmoothPlastic")
		end
		-- remaches en las costuras
		for _, z in ipairs({ -0.3, -0.12, 0.08, 0.27 }) do
			for i = 0, 11 do
				local a = math.rad(i * 30)
				b:ball("spin", 0.022, V(math.cos(a) * 0.2, math.sin(a) * 0.2, z), STEEL, "Metal")
			end
		end
		-- nariz
		b:cone("spin", V(0, 0, -0.33), V(0, 0, -0.72), 0.2, 14, RED, "SmoothPlastic", 0, false)
		b:ball("spin", 0.05, V(0, 0, -0.71), STEEL, "Metal")
		b:ring("spin", CF(0, 0, -0.33) * A(90, 0, 0), 0.2, 0.025, 20, STEEL, "Metal")
		-- ojos de buey (con astronauta asomado en el de arriba)
		local ports = { { 90, -0.02 }, { 0, -0.05 }, { 180, -0.05 } }
		for i, pt in ipairs(ports) do
			local a = math.rad(pt[1])
			local n = V(math.cos(a), math.sin(a), 0)
			local c = n * 0.2 + V(0, 0, pt[2])
			b:disc("spin", c, n, 0.14, 0.03, STEEL, "Metal")
			b:disc("spin", c + n * 0.01, n, 0.1, 0.02, "#7fd4ff", "Glass", 0.2)
			b:ball("spin", 0.025, c + n * 0.025 + V(0, 0, -0.025) + (i == 1 and V(0.02, 0, 0) or V(0, 0.02, 0)), "#ffffff", "Neon")
			for k = 0, 5 do
				local ka = math.rad(k * 60)
				local side = n:Cross(V(0, 0, 1)).Unit
				b:ball("spin", 0.016, c + n * 0.015 + side * (math.cos(ka) * 0.065) + V(0, 0, math.sin(ka) * 0.065), "#c8d0d8", "Metal")
			end
		end
		-- astronauta (casco visible en el ojo de buey superior)
		b:ball("spin", 0.08, V(0, 0.15, -0.02), "#f6f6f6", "SmoothPlastic")
		b:disc("spin", V(0, 0.19, -0.03), V(0, 1, -0.3), 0.055, 0.01, "#2b2f3a", "Glass", 0.1)
		-- aletas (4)
		for i = 0, 3 do
			local a = math.rad(i * 90 + 45)
			local n = V(math.cos(a), math.sin(a), 0)
			local r0 = n * 0.18
			b:tri("spin", r0 + V(0, 0, 0.05), r0 + V(0, 0, 0.42), n * 0.42 + V(0, 0, 0.5), RED, "SmoothPlastic", 0, 0.035)
			b:tri("spin", r0 + V(0, 0, 0.05), n * 0.42 + V(0, 0, 0.5), n * 0.36 + V(0, 0, 0.28), RED_D, "SmoothPlastic", 0, 0.035)
			b:ball("spin", 0.04, n * 0.42 + V(0, 0, 0.5), STEEL, "Metal")
		end
		-- tobera
		b:cone("spin", V(0, 0, 0.58), V(0, 0, 0.42), 0.17, 14, DARK, "Metal", 0, false)
		b:ring("spin", CF(0, 0, 0.58) * A(90, 0, 0), 0.165, 0.03, 18, STEEL, "Metal")
		b:disc("spin", V(0, 0, 0.53), V(0, 0, 1), 0.24, 0.02, "#ffb347", "Neon")

		-- llama (conos de neón superpuestos)
		b:collect("flameParts", function()
			b:cone("flame", V(0, 0, 0.05), V(0, 0, 0.6), 0.14, 10, "#ff6a1a", "Neon", 0.2, false)
			b:cone("flame", V(0, 0, 0.05), V(0, 0, 0.42), 0.1, 10, "#ffc23a", "Neon", 0.1, false)
			b:cone("flame", V(0, 0, 0.05), V(0, 0, 0.25), 0.06, 8, "#fff7c2", "Neon", 0, false)
		end)
		b:collect("fire", function()
			b:emitter("flame", CF(0, 0, 0.15) * A(90, 0, 0), "fire", { Rate = 35, Speed = { 1.5, 3 }, SpreadAngle = { 10, 10 }, Size = { 0.25, 0.15, 0 } })
		end)
		b:collect("smoke", function()
			b:emitter("flame", CF(0, 0, 0.5) * A(90, 0, 0), "smoke", { Rate = 12, Speed = { 0.5, 1 }, Size = { 0.2, 0.5, 0.8 } })
		end)
		b:light("flame", V(0, 0, 0.3), "#ffa040", 9, 2)
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		p.rocket = CF(sin(t * 1.3) * 0.02, sin(t * 2.1) * 0.04, 0) * A(sin(t * 1.7) * 2 + clamp(s.airT * 4, 0, 1) * 10, sin(t * 2.9) * 2, -s.lean * 30)
		p.spin = A(0, 0, s.dist * 25 + t * 20)
		local flick = 0.8 + 0.2 * sin(t * 31) + 0.12 * sin(t * 53) + m * 0.3
		fx:stretch("flame", V(1 + 0.1 * sin(t * 40), 1 + 0.1 * sin(t * 37), flick))
		fx:rate("smoke", 8 + 14 * m)
	end,

	decor = {
		every = 0.8,
		life = 2.2,
		variants = 3,
		max = 30,
		build = function(b, v)
			b:bone("puff", "root", V(({ -0.15, 0.12, 0 })[v], 0.6, 0.15))
			local g = ({ "#e9ecef", "#d6dade", "#f5f6f7" })[v]
			b:ball("puff", 0.22, V(0, 0, 0), g, "SmoothPlastic", 0.1)
			b:ball("puff", 0.16, V(0.1, 0.04, 0.02), g, "SmoothPlastic", 0.1)
			b:ball("puff", 0.15, V(-0.09, 0.03, -0.03), g, "SmoothPlastic", 0.1)
			b:ball("puff", 0.12, V(0.02, 0.1, 0.04), g, "SmoothPlastic", 0.1)
		end,
		animate = function(p, age, seed, fx)
			local g = 0.3 + clamp(age / 0.5, 0, 1) * 0.9 + age * 0.15
			fx:stretch("puff", V(g, g, g))
			p.puff = CF(0, age * 0.15, 0)
		end,
	},
}
