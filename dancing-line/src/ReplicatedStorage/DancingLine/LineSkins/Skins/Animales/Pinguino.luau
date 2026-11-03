--!nonstrict
-- Pingüino Tobogán: pingüino deslizándose de panza con gorro de lana y
-- gafas de esquí. Rema con las aletas, patalea y levanta polvo de hielo.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local sin, cos, abs, clamp, exp = math.sin, math.cos, math.abs, math.clamp, math.exp

local BLACK = "#22262e"
local BLACK_L = "#343b47"
local BELLY = "#f7f6f1"
local ORANGE = "#ff9a1f"
local ORANGE_D = "#e0700f"
local HAT = "#e0393e"
local HAT_L = "#f4f1ea"
local GOGGLE = "#3fc7e8"

return {
	id = "pinguino_tobogan",
	name = "Pingüino Tobogán",
	theme = "Animales",
	rarity = "Rara",
	description = "Se desliza de panza a toda velocidad con su gorro de lana y gafas de esquí.",
	line = { color = "#e4f4ff", material = "Glacier" },

	build = function(b)
		b:bone("body", "root", V(0, -0.27, 0.04))
		b:bone("head", "body", V(0, 0.16, -0.36))
		b:bone("eyeL", "head", V(-0.075, 0.06, -0.19))
		b:bone("eyeR", "head", V(0.075, 0.06, -0.19))
		b:bone("pom", "head", V(0, 0.29, 0.06))
		b:bone("finL", "body", V(-0.19, 0.04, -0.12))
		b:bone("finR", "body", V(0.19, 0.04, -0.12))
		b:bone("footL", "body", V(-0.08, -0.06, 0.4))
		b:bone("footR", "body", V(0.08, -0.06, 0.4))
		b:bone("tail", "body", V(0, 0.02, 0.43))

		-- cuerpo tumbado
		b:ellipsoid("body", V(0.42, 0.34, 0.84), CF(0, 0, 0), BLACK, "SmoothPlastic")
		b:ellipsoid("body", V(0.36, 0.22, 0.78), CF(0, -0.07, -0.02), BELLY, "SmoothPlastic")
		b:ellipsoid("body", V(0.2, 0.06, 0.5), CF(0, 0.155, 0.02), BLACK_L, "SmoothPlastic")
		-- pecho amarillento
		b:ellipsoid("body", V(0.24, 0.14, 0.2), CF(0, -0.02, -0.34), "#fbe7a1", "SmoothPlastic")
		-- cola
		b:wedge("tail", V(0.14, 0.05, 0.14), CF(0, 0, 0.04) * A(0, 180, 0), BLACK, "SmoothPlastic")

		-- cabeza
		b:ellipsoid("head", V(0.34, 0.33, 0.32), CF(0, 0.05, -0.03), BLACK, "SmoothPlastic")
		b:ellipsoid("head", V(0.26, 0.22, 0.14), CF(0, 0.02, -0.15), BELLY, "SmoothPlastic")
				-- pico
		b:cone("head", V(0, -0.0, -0.2), V(0, -0.02, -0.36), 0.05, 8, ORANGE, "SmoothPlastic")
		b:rod("head", V(0, -0.01, -0.2), V(0, -0.02, -0.34), 0.01, ORANGE_D)
		-- mejillas
		for _, x in ipairs({ -0.1, 0.1 }) do
			b:disc("head", V(x, -0.02, -0.17), V(x * 3, -0.2, -1), 0.06, 0.01, "#ffb0b8", "SmoothPlastic", 0.1)
		end
		-- ojos
		b:eye("eyeL", V(0, 0, 0), 0.07, { iris = "#1c1c22", look = V(-0.2, 0, -1) })
		b:eye("eyeR", V(0, 0, 0), 0.07, { iris = "#1c1c22", look = V(0.2, 0, -1) })
		-- gafas de esquí sobre la frente
		b:ring("head", CF(0, 0.13, -0.03) * A(-15, 0, 0), 0.172, 0.035, 20, "#2f2f3a", "Rubber", 0, 0, 360)
		for _, x in ipairs({ -0.07, 0.07 }) do
			b:ellipsoid("head", V(0.11, 0.075, 0.04), CF(x, 0.17, -0.165) * A(-30, 0, 0), GOGGLE, "Glass", 0.15)
			b:ring("head", CF(x, 0.17, -0.165) * A(60, 0, 0), 0.055, 0.018, 12, "#f2f2f2", "SmoothPlastic")
			b:ball("head", 0.018, V(x - 0.02, 0.185, -0.19), "#ffffff", "Neon")
		end
		b:box("head", V(0.03, 0.025, 0.03), CF(0, 0.17, -0.17), "#f2f2f2", "SmoothPlastic")
		-- gorro de lana
		b:ellipsoid("head", V(0.3, 0.2, 0.29), CF(0, 0.2, 0.0), HAT, "Fabric")
		b:ring("head", CF(0, 0.15, 0.0) * A(-8, 0, 0), 0.15, 0.07, 18, HAT_L, "Fabric")
		for i = 0, 7 do
			local a = math.rad(i * 45)
			b:rod("head", V(math.cos(a) * 0.12, 0.17, math.sin(a) * 0.12), V(math.cos(a) * 0.04, 0.29, math.sin(a) * 0.04), 0.02, "#c62e33", "Fabric")
		end
		b:ball("pom", 0.12, V(0, 0, 0), HAT_L, "Fabric")
		for i = 0, 5 do
			local a = math.rad(i * 60)
			b:ball("pom", 0.05, V(math.cos(a) * 0.05, math.sin(i) * 0.03, math.sin(a) * 0.05), "#ffffff", "Fabric")
		end

		-- aletas
		for _, sx in ipairs({ -1, 1 }) do
			local fin = sx < 0 and "finL" or "finR"
			b:ellipsoid(fin, V(0.36, 0.045, 0.14), CF(sx * 0.16, 0, 0.03) * A(0, sx * 12, 0), BLACK, "SmoothPlastic")
			b:ellipsoid(fin, V(0.3, 0.02, 0.1), CF(sx * 0.16, -0.022, 0.03) * A(0, sx * 12, 0), BELLY, "SmoothPlastic")
		end
		-- patas palmeadas
		for _, sx in ipairs({ -1, 1 }) do
			local foot = sx < 0 and "footL" or "footR"
			b:capsule(foot, V(0, 0, 0), V(0, -0.02, 0.05), 0.05, ORANGE_D, "SmoothPlastic")
			local toes = { V(-0.06, -0.03, 0.17), V(0, -0.03, 0.19), V(0.06, -0.03, 0.17) }
			b:tri(foot, V(0, -0.025, 0.05), toes[1], toes[2], ORANGE, "SmoothPlastic", 0, 0.02)
			b:tri(foot, V(0, -0.025, 0.05), toes[2], toes[3], ORANGE, "SmoothPlastic", 0, 0.02)
			for _, tp in ipairs(toes) do
				b:rod(foot, V(0, -0.02, 0.05), tp, 0.022, ORANGE_D, "SmoothPlastic")
				b:ball(foot, 0.028, tp, ORANGE_D, "SmoothPlastic")
			end
		end

		b:collect("spray", function()
			b:emitter("root", CF(0, -0.47, -0.38) * A(-70, 0, 0), "snow", {
				Rate = 25, Speed = { 1, 2.2 }, SpreadAngle = { 50, 20 }, Acceleration = { 0, -3, 0 }, Lifetime = { 0.3, 0.6 }, Size = { 0.1, 0.04 },
			})
		end)
		b:collect("splash", function()
			b:emitter("root", CF(0, -0.45, 0), "snow", {
				Rate = 0, Speed = { 1.5, 3 }, SpreadAngle = { 80, 80 }, Acceleration = { 0, -4, 0 }, Lifetime = { 0.4, 0.7 },
			})
		end)
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		local air = clamp(s.airT * 5, 0, 1)
		local land = exp(-s.landT * 9)
		p.body = CF(0, land * -0.03 + air * 0.05, 0) * A(sin(t * 3) * 1.5 - 10 * air, sin(t * 2.2) * 3, sin(t * 3.3) * 4 - s.lean * 22)
		p.head = A(sin(t * 1.7) * 4 + 6 * air, sin(t * 1.1) * 12 * (1 - s.turn) + s.lean * 25, sin(t * 2) * 4)
		p.pom = A(sin(t * 7) * 15, 0, sin(t * 6) * 18 + s.lean * 25)

		-- remar con las aletas cada cierto tiempo; aletear en el aire
		local stroke = sin(t * 5)
		local paddle = clamp(stroke, 0, 1) * 35 * m
		local flap = sin(t * 30) * 45 * air
		p.finL = A(0, -paddle, -10 + flap - 15 * air)
		p.finR = A(0, paddle, 10 - flap + 15 * air)

		p.footL = A(sin(t * 11) * 25 * m + 10, 0, 0)
		p.footR = A(sin(t * 11 + math.pi) * 25 * m + 10, 0, 0)
		p.tail = A(0, sin(t * 8) * 12, 0)

		local blink = (t % 3) < 0.12 and 0.12 or 1
		fx:stretch("eyeL", V(1, blink, 1))
		fx:stretch("eyeR", V(1, blink, 1))
		fx:stretch("body", V(1 + land * 0.15, 1 - land * 0.2, 1 + land * 0.05))
		fx:rate("spray", s.air and 0 or 40 * m)
	end,

	onLand = function(fx)
		fx:emit("splash", 20)
	end,

	decor = {
		every = 1.1,
		life = 2.6,
		variants = 3,
		max = 30,
		build = function(b, v)
			local x = ({ -0.25, 0.05, 0.28 })[v]
			b:bone("chip", "root", CF(x, 0.52, 0) * Builder.A(0, v * 40, 0))
			b:crystal("chip", V(0, -0.02, 0), V(0.2, 1, 0.1), 0.035, 0.05, 0.04, 5, "#cdefff", "Glass", 0.15)
			b:crystal("chip", V(0.05, -0.02, 0.03), V(-0.3, 1, 0.2), 0.022, 0.03, 0.03, 5, "#e8f8ff", "Glass", 0.15)
		end,
		animate = function(p, age, seed, fx)
			local g = clamp(age / 0.2, 0, 1)
			fx:stretch("chip", V(1, g, 1))
		end,
	},
}
