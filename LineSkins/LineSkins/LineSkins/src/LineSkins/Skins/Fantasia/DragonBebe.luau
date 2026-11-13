--!nonstrict
-- Dragón Bebé: dragoncito jade de panza dorada que vuela batiendo sus alas
-- membranosas, sacude la cola de punta de flecha y escupe fuego al girar.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local sin, cos, clamp, exp = math.sin, math.cos, math.clamp, math.exp

local SKIN = "#2fb38a"
local SKIN_D = "#1f8a69"
local SKIN_L = "#58d6a8"
local BELLY = "#f4d36b"
local BELLY_D = "#d9b24a"
local HORN = "#f3ead2"
local SPIKE = "#f08a3a"
local MEMBRANE = "#8fe3c6"

return {
	id = "dragon_bebe",
	name = "Dragón Bebé",
	theme = "Fantasía",
	rarity = "Legendaria",
	description = "Un dragoncito jade de panza dorada que bate sus alas y escupe fuego en cada giro.",
	line = { color = "#2f9e8f", material = "SmoothPlastic" },
	burstColor = "#ffb347",

	build = function(b)
		b:bone("body", "root", CF(0, 0.12, 0.05) * A(-8, 0, 0))
		b:bone("head", "body", V(0, 0.2, -0.27))
		b:bone("jaw", "head", V(0, -0.07, -0.08))
		b:bone("eyeL", "head", V(-0.085, 0.04, -0.12))
		b:bone("eyeR", "head", V(0.085, 0.04, -0.12))
		b:bone("wingL", "body", V(-0.13, 0.13, -0.05))
		b:bone("wingR", "body", V(0.13, 0.13, -0.05))
		b:bone("tipL", "wingL", V(-0.3, 0.06, 0.02))
		b:bone("tipR", "wingR", V(0.3, 0.06, 0.02))
		b:bone("tail1", "body", V(0, -0.02, 0.23))
		b:bone("tail2", "tail1", V(0, 0, 0.17))
		b:bone("tail3", "tail2", V(0, 0, 0.15))
		b:bone("tail4", "tail3", V(0, 0, 0.13))
		b:bone("legsF", "body", V(0, -0.14, -0.1))
		b:bone("legsB", "body", V(0, -0.12, 0.13))

		-- cuerpo
		b:ellipsoid("body", V(0.34, 0.34, 0.52), CF(0, 0, 0), SKIN, "SmoothPlastic")
		b:ellipsoid("body", V(0.24, 0.1, 0.4), CF(0, 0.13, 0.02), SKIN_D, "SmoothPlastic")
		-- placas del vientre
		for i = 0, 4 do
			local z = -0.18 + i * 0.085
			local w = 0.22 - math.abs(i - 1.5) * 0.025
			b:ellipsoid("body", V(w, 0.07, 0.1), CF(0, -0.135 + math.abs(i - 1.5) * 0.008, z) * A(-5 + i * 4, 0, 0), i % 2 == 0 and BELLY or BELLY_D, "SmoothPlastic")
		end
		-- púas del lomo
		for i = 0, 3 do
			local z = -0.15 + i * 0.1
			b:cone("body", V(0, 0.15 - i * 0.005, z), V(0, 0.25 - i * 0.01, z + 0.05), 0.035, 4, SPIKE, "SmoothPlastic", 0, false)
		end
		-- cuello
		b:capsule("body", V(0, 0.08, -0.18), V(0, 0.17, -0.25), 0.16, SKIN, "SmoothPlastic")

		-- cabeza
		b:ellipsoid("head", V(0.3, 0.26, 0.29), CF(0, 0.02, 0), SKIN, "SmoothPlastic")
		b:ellipsoid("head", V(0.2, 0.13, 0.2), CF(0, -0.03, -0.15), SKIN_L, "SmoothPlastic")
		b:ball("head", 0.025, V(-0.04, 0.0, -0.245), SKIN_D)
		b:ball("head", 0.025, V(0.04, 0.0, -0.245), SKIN_D)
		b:eye("eyeL", V(0, 0, 0), 0.09, { iris = "#ffb000", look = V(-0.3, 0, -1) })
		b:eye("eyeR", V(0, 0, 0), 0.09, { iris = "#ffb000", look = V(0.3, 0, -1) })
		-- cejas escamosas
		b:wedge("head", V(0.08, 0.03, 0.06), CF(-0.085, 0.1, -0.1) * A(0, 0, 10), SKIN_D, "SmoothPlastic")
		b:wedge("head", V(0.08, 0.03, 0.06), CF(0.085, 0.1, -0.1) * A(0, 0, -10), SKIN_D, "SmoothPlastic")
		-- cuernos curvos
		for _, sx in ipairs({ -1, 1 }) do
			local pts = Builder.bezier(V(sx * 0.07, 0.11, 0.02), V(sx * 0.1, 0.2, 0.06), V(sx * 0.12, 0.24, 0.14), V(sx * 0.1, 0.22, 0.22), 4)
			b:tube("head", pts, function(t) return 0.06 * (1 - t) + 0.012 end, HORN, "SmoothPlastic")
			-- aletas de oreja
			b:tri("head", V(sx * 0.13, 0.04, 0.02), V(sx * 0.27, 0.1, 0.1), V(sx * 0.13, -0.03, 0.08), SKIN_L, "SmoothPlastic", 0, 0.015)
			b:rod("head", V(sx * 0.13, 0.04, 0.02), V(sx * 0.27, 0.1, 0.1), 0.015, SKIN_D)
			-- púas de mejilla
			b:cone("head", V(sx * 0.12, -0.04, 0.0), V(sx * 0.2, -0.07, 0.06), 0.025, 4, SKIN_L, "SmoothPlastic", 0, false)
		end
		-- mandíbula con colmillitos
		b:ellipsoid("jaw", V(0.16, 0.06, 0.18), CF(0, 0, -0.07), SKIN_L, "SmoothPlastic")
		b:ellipsoid("jaw", V(0.11, 0.03, 0.12), CF(0, 0.02, -0.07), "#d9566a", "SmoothPlastic")
		b:cone("jaw", V(-0.05, 0.02, -0.13), V(-0.05, 0.06, -0.13), 0.012, 4, "#ffffff", "SmoothPlastic", 0, false)
		b:cone("jaw", V(0.05, 0.02, -0.13), V(0.05, 0.06, -0.13), 0.012, 4, "#ffffff", "SmoothPlastic", 0, false)

		-- alas: brazo + dedos + membrana
		for _, sx in ipairs({ -1, 1 }) do
			local w = sx < 0 and "wingL" or "wingR"
			local tip = sx < 0 and "tipL" or "tipR"
			local wrist = V(sx * 0.3, 0.06, 0.02)
			b:capsule(w, V(0, 0, 0), wrist, 0.05, SKIN_D, "SmoothPlastic")
			b:tri(w, V(0, 0, 0.02), wrist, V(sx * 0.12, -0.02, 0.22), MEMBRANE, "SmoothPlastic", 0.12, 0.015)
			b:tri(w, wrist, V(sx * 0.28, 0.03, 0.2), V(sx * 0.12, -0.02, 0.22), MEMBRANE, "SmoothPlastic", 0.12, 0.015)
			local fingers = {
				V(sx * 0.3, 0.08, -0.08),
				V(sx * 0.34, 0.02, 0.06),
				V(sx * 0.26, -0.03, 0.18),
			}
			b:ball(tip, 0.06, V(0, 0, 0), SKIN_D, "SmoothPlastic")
			b:cone(tip, V(0, 0.03, -0.01), V(sx * 0.02, 0.1, -0.06), 0.02, 4, HORN, "SmoothPlastic", 0, false)
			local prev = V(sx * -0.02, -0.03, 0.18)
			for i = #fingers, 1, -1 do
				local f = fingers[i]
				b:rod(tip, V(0, 0, 0), f, 0.028 - i * 0.003, SKIN_D, "SmoothPlastic")
				b:tri(tip, V(0, 0, 0), prev, f, i % 2 == 0 and MEMBRANE or Builder.shade(MEMBRANE, -0.08), "SmoothPlastic", 0.12, 0.015)
				prev = f
			end
		end

		-- cola
		local tails = { { "tail1", 0.15 }, { "tail2", 0.12 }, { "tail3", 0.09 }, { "tail4", 0.065 } }
		for i, tl in ipairs(tails) do
			b:ellipsoid(tl[1], V(tl[2], tl[2], 0.2), CF(0, 0, 0.08), SKIN, "SmoothPlastic")
			b:ellipsoid(tl[1], V(tl[2] * 0.7, tl[2] * 0.35, 0.16), CF(0, -tl[2] * 0.35, 0.08), BELLY, "SmoothPlastic")
			b:cone(tl[1], V(0, tl[2] * 0.4, 0.06), V(0, tl[2] * 0.4 + 0.07 - i * 0.01, 0.11), 0.025, 4, SPIKE, "SmoothPlastic", 0, false)
		end
		-- punta de flecha
		b:tri("tail4", V(0, 0, 0.14), V(-0.09, 0, 0.22), V(0, 0, 0.32), SPIKE, "SmoothPlastic", 0, 0.025)
		b:tri("tail4", V(0, 0, 0.14), V(0.09, 0, 0.22), V(0, 0, 0.32), Builder.shade(SPIKE, -0.1), "SmoothPlastic", 0, 0.025)

		-- patitas recogidas con garras
		for _, sx in ipairs({ -1, 1 }) do
			for _, lb in ipairs({ "legsF", "legsB" }) do
				local hip = V(sx * 0.1, 0, 0)
				local foot = V(sx * 0.11, -0.1, lb == "legsF" and -0.03 or 0.05)
				b:capsule(lb, hip, foot, lb == "legsF" and 0.06 or 0.08, SKIN, "SmoothPlastic")
				for k = -1, 1 do
					b:cone(lb, foot + V(k * 0.02, -0.01, -0.02), foot + V(k * 0.025, -0.04, -0.06), 0.012, 4, HORN, "SmoothPlastic", 0, false)
				end
			end
		end

		b:collect("fire", function()
			b:emitter("head", CF(0, -0.05, -0.27) * A(-90, 0, 0), "fire", {
				Rate = 0, Speed = { 2.5, 4 }, SpreadAngle = { 14, 14 }, Size = { 0.18, 0.28, 0.05 }, Lifetime = { 0.25, 0.45 },
			})
		end)
		b:collect("smoke", function()
			b:emitter("head", CF(0, 0.0, -0.25) * A(-60, 0, 0), "smoke", { Rate = 0, Size = { 0.06, 0.18 }, Lifetime = { 0.5, 0.8 }, Speed = { 0.3, 0.6 } })
		end)
		b:collect("fireLight", function()
			b:light("head", V(0, -0.05, -0.4), "#ffa040", 7, 0)
		end)
	end,

	init = function(fx, s)
		s.fireT = -10
		s.nextPuff = 2
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		local f = t * 7.5
		local flap = sin(f)
		p.body = CF(0, -flap * 0.04 + sin(t * 1.5) * 0.02, 0) * A(-6 * m + flap * 3, 0, -s.lean * 25)
		local breath = t - s.fireT
		local firing = breath < 0.45
		p.head = A(firing and -12 or (sin(t * 1.3) * 5), s.lean * 20 + sin(t * 0.8) * 6 * (1 - m), sin(t * 1.1) * 4)
		p.jaw = A(firing and 30 or 4 + sin(t * 2) * 3, 0, 0)
		p.wingL = A(0, -10 + cos(f) * 10, -flap * 40 + 10)
		p.wingR = A(0, 10 - cos(f) * 10, flap * 40 - 10)
		local lag = sin(f - 0.9)
		p.tipL = A(0, 0, -lag * 30)
		p.tipR = A(0, 0, lag * 30)
		for i = 1, 4 do
			p["tail" .. i] = A(-4 + sin(t * 3 - i * 0.7) * 6, sin(t * 2.5 - i * 0.6) * 14 - s.lean * 12, 0)
		end
		p.legsF = A(25 * m + sin(t * 4) * 5, 0, 0)
		p.legsB = A(35 * m, 0, 0)
		local blink = (t % 3.2) < 0.12 and 0.12 or 1
		fx:stretch("eyeL", V(1, blink, 1))
		fx:stretch("eyeR", V(1, blink, 1))
		fx:rate("fire", firing and 70 or 0)
		fx:light("fireLight", firing and 3 or 0)
		if t > s.nextPuff then
			s.nextPuff = t + 2.2
			fx:emit("smoke", 3)
		end
	end,

	onTurn = function(fx, s)
		s.fireT = s.t
	end,

	decor = {
		every = 1.3,
		life = 3,
		variants = 2,
		max = 20,
		build = function(b, v)
			b:bone("coin", "root", CF(v == 1 and -0.25 or 0.25, 0.62, 0))
			b:cyl("coin", 0.03, 0.18, CF() * A(0, 90, 0), "#f2c037", "Metal")
			b:ring("coin", CF() * A(90, 0, 0), 0.085, 0.02, 14, "#d9a21b", "Metal")
			b:cyl("coin", 0.04, 0.08, CF() * A(0, 90, 0), "#ffe27a", "Metal")
			b:ball("coin", 0.03, V(0.03, 0.04, -0.02), "#ffffff", "Neon", 0.3)
		end,
		animate = function(p, age, seed, fx)
			local g = clamp(age / 0.3, 0, 1)
			p.coin = CF(0, math.sin(g * math.pi) * 0.15 + math.sin(age * 3) * 0.02, 0) * A(0, age * 220, 0)
			fx:stretch("coin", V(1, 1, 1) * clamp(g * 1.3, 0, 1))
		end,
	},
}
