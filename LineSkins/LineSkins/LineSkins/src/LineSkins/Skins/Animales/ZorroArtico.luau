--!nonstrict
-- Zorro Ártico: zorrito blanco de cola esponjosa que galopa a cuatro patas,
-- con bufanda tejida turquesa y vaho de frío. Levanta nieve y deja escarcha.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local sin, cos, abs, clamp, exp = math.sin, math.cos, math.abs, math.clamp, math.exp

local WHITE = "#f4f6f8"
local WHITE_S = "#dfe6ec"
local SHADOW = "#c9d4de"
local NOSE = "#26262c"
local SCARF = "#2bb3a8"
local SCARF_D = "#1d8a82"
local SCARF_L = "#e8f7f5"

return {
	id = "zorro_artico",
	name = "Zorro Ártico",
	theme = "Animales",
	rarity = "Épica",
	description = "Un zorrito ártico que galopa entre la nieve con su cola esponjosa y su bufanda tejida.",
	line = { color = "#bfe3f2", material = "Ice" },

	build = function(b)
		b:bone("body", "root", V(0, -0.06, 0.02))
		b:bone("head", "body", V(0, 0.2, -0.33))
		b:bone("eyeL", "head", V(-0.07, 0.035, -0.125))
		b:bone("eyeR", "head", V(0.07, 0.035, -0.125))
		b:bone("earL", "head", V(-0.085, 0.1, 0.02))
		b:bone("earR", "head", V(0.085, 0.1, 0.02))
		b:bone("jaw", "head", V(0, -0.07, -0.1))
		b:bone("legFL", "body", V(-0.1, -0.08, -0.2))
		b:bone("legFR", "body", V(0.1, -0.08, -0.2))
		b:bone("legBL", "body", V(-0.11, -0.06, 0.2))
		b:bone("legBR", "body", V(0.11, -0.06, 0.2))
		b:bone("tail1", "body", V(0, 0.07, 0.3))
		b:bone("tail2", "tail1", V(0, 0.02, 0.24))
		b:bone("tail3", "tail2", V(0, 0.01, 0.26))
		b:bone("scarf", "body", V(0.06, 0.12, -0.2))

		-- cuerpo
		b:ellipsoid("body", V(0.34, 0.32, 0.62), CF(0, 0, 0), WHITE, "Fabric")
		b:ellipsoid("body", V(0.27, 0.09, 0.46), CF(0, 0.13, 0.04), WHITE_S, "Fabric")
		b:ellipsoid("body", V(0.3, 0.3, 0.26), CF(0, -0.01, -0.24), WHITE, "Fabric")
		-- pelaje del pecho (mechones)
		for i = 0, 6 do
			local a = math.rad(-60 + i * 20)
			local p = V(math.sin(a) * 0.1, -0.08 - math.cos(a) * 0.02, -0.35 + math.abs(math.sin(a)) * 0.05)
			b:ball("body", 0.08 + (i % 2) * 0.02, p, i % 2 == 0 and WHITE or WHITE_S, "Fabric")
		end
		-- mechones a los costados
		for _, sx in ipairs({ -1, 1 }) do
			for i = 0, 3 do
				local z = -0.15 + i * 0.12
				b:ellipsoid("body", V(0.06, 0.1, 0.14), CF(sx * 0.14, -0.07 + (i % 2) * 0.03, z) * A(20, 0, sx * -25), i % 2 == 0 and WHITE_S or WHITE, "Fabric")
			end
		end
		-- bufanda tejida
		b:ring("body", CF(0, 0.11, -0.27) * A(-55, 0, 0), 0.135, 0.075, 16, SCARF, "Fabric")
		for i = 0, 7 do
			local a = math.rad(i * 45)
			b:box("body", V(0.022, 0.08, 0.04), CF(0, 0.11, -0.27) * A(-55, 0, 0) * CF(math.cos(a) * 0.135, 0, math.sin(a) * 0.135) * A(0, -math.deg(a), 0), SCARF_L, "Fabric")
		end
		b:box("scarf", V(0.07, 0.025, 0.2), CF(0, 0, 0.1), SCARF, "Fabric")
		b:box("scarf", V(0.072, 0.027, 0.03), CF(0, 0, 0.08), SCARF_L, "Fabric")
		b:box("scarf", V(0.072, 0.027, 0.03), CF(0, 0, 0.15), SCARF_D, "Fabric")
		for i = -1, 1 do
			b:box("scarf", V(0.015, 0.02, 0.05), CF(i * 0.025, 0, 0.215), SCARF_L, "Fabric")
		end

		-- patas delanteras
		for _, n in ipairs({ "legFL", "legFR" }) do
			b:ellipsoid(n, V(0.11, 0.17, 0.13), CF(0, -0.04, 0), WHITE, "Fabric")
			b:capsule(n, V(0, -0.1, 0), V(0, -0.3, -0.01), 0.065, WHITE, "Fabric")
			b:ellipsoid(n, V(0.085, 0.05, 0.12), CF(0, -0.33, -0.03), WHITE_S, "Fabric")
			for i = -1, 1 do
				b:ball(n, 0.025, V(i * 0.022, -0.335, -0.09), SHADOW, "Fabric")
			end
		end
		-- patas traseras
		for _, n in ipairs({ "legBL", "legBR" }) do
			b:ellipsoid(n, V(0.14, 0.22, 0.2), CF(0, -0.04, 0.0), WHITE, "Fabric")
			b:capsule(n, V(0, -0.12, 0.03), V(0, -0.22, 0.07), 0.07, WHITE, "Fabric")
			b:capsule(n, V(0, -0.22, 0.07), V(0, -0.32, 0.03), 0.06, WHITE, "Fabric")
			b:ellipsoid(n, V(0.085, 0.05, 0.12), CF(0, -0.35, 0.0), WHITE_S, "Fabric")
			for i = -1, 1 do
				b:ball(n, 0.025, V(i * 0.022, -0.355, -0.06), SHADOW, "Fabric")
			end
		end

		-- cola esponjosa
		b:ellipsoid("tail1", V(0.17, 0.17, 0.3), CF(0, 0, 0.12) * A(-10, 0, 0), WHITE, "Fabric")
		b:ellipsoid("tail2", V(0.24, 0.24, 0.32), CF(0, 0, 0.13), WHITE, "Fabric")
		b:ellipsoid("tail3", V(0.21, 0.21, 0.28), CF(0, 0, 0.1), WHITE, "Fabric")
		b:ellipsoid("tail3", V(0.13, 0.13, 0.14), CF(0, 0, 0.24), "#ffffff", "Fabric")
		for _, bn in ipairs({ "tail1", "tail2", "tail3" }) do
			local r = bn == "tail2" and 0.1 or 0.075
			for k = 0, 5 do
				local a = math.rad(k * 60 + (bn == "tail2" and 30 or 0))
				local dir = V(math.cos(a), math.sin(a), 0)
				b:ball(bn, 0.09, dir * r + V(0, 0, 0.13), k % 2 == 0 and WHITE_S or WHITE, "Fabric")
			end
		end

		-- cabeza
		b:ellipsoid("head", V(0.3, 0.26, 0.28), CF(0, 0, 0), WHITE, "Fabric")
		b:ellipsoid("head", V(0.22, 0.08, 0.2), CF(0, 0.1, 0.02), WHITE_S, "Fabric")
		-- mejillas con mechones
		for _, sx in ipairs({ -1, 1 }) do
			b:tri("head", V(sx * 0.12, 0.0, -0.04), V(sx * 0.13, -0.1, 0.04), V(sx * 0.22, -0.08, 0.08), WHITE, "Fabric", 0, 0.03)
			b:tri("head", V(sx * 0.12, -0.04, -0.02), V(sx * 0.12, -0.11, 0.06), V(sx * 0.19, -0.13, 0.1), WHITE_S, "Fabric", 0, 0.03)
		end
		-- hocico
		b:taper("head", V(0, -0.02, -0.1), V(0, -0.04, -0.27), 0.17, 0.08, 4, WHITE, "Fabric")
		b:ellipsoid("head", V(0.065, 0.045, 0.05), CF(0, -0.03, -0.285), NOSE, "SmoothPlastic")
		b:ball("head", 0.018, V(-0.012, -0.018, -0.305), "#ffffff", "Neon")
		b:rod("head", V(0, -0.055, -0.27), V(0, -0.07, -0.25), 0.012, NOSE)
		-- bigotes
		for _, sx in ipairs({ -1, 1 }) do
			for k = 0, 1 do
				b:rod("head", V(sx * 0.04, -0.045 - k * 0.012, -0.24), V(sx * 0.15, -0.03 - k * 0.04, -0.21), 0.006, "#b8c4cf")
			end
		end
		-- mandíbula (se abre al jadear)
		b:ellipsoid("jaw", V(0.1, 0.035, 0.14), CF(0, 0, -0.07), WHITE, "Fabric")
		b:ellipsoid("jaw", V(0.06, 0.02, 0.08), CF(0, 0.012, -0.08), "#e88895", "SmoothPlastic")
		-- ojos ámbar
		b:eye("eyeL", V(0, 0, 0), 0.065, { iris = "#e0a024", look = V(-0.3, 0, -1) })
		b:eye("eyeR", V(0, 0, 0), 0.065, { iris = "#e0a024", look = V(0.3, 0, -1) })
		-- orejas triangulares
		for _, sx in ipairs({ -1, 1 }) do
			local ear = sx < 0 and "earL" or "earR"
			b:cone(ear, V(0, 0, 0), V(sx * 0.04, 0.17, 0.02), 0.06, 4, WHITE, "Fabric")
			b:tri(ear, V(sx * -0.03, 0.02, -0.045), V(sx * 0.05, 0.02, -0.045), V(sx * 0.035, 0.14, -0.012), "#f2b8c0", "SmoothPlastic", 0, 0.012)
		end

		-- efectos
		b:collect("snow", function()
			b:emitter("root", CF(0, -0.45, 0.25) * A(-50, 0, 0), "snow", {
				Rate = 0, Speed = { 0.8, 1.6 }, SpreadAngle = { 40, 25 }, Acceleration = { 0, -2, 0 }, Lifetime = { 0.4, 0.8 },
			})
		end)
		b:collect("breath", function()
			b:emitter("head", CF(0, -0.04, -0.3) * A(-90, 0, 0), "smoke", {
				Rate = 0, Color = "#ffffff", Size = { 0.05, 0.16 }, Transparency = { 0.4, 1 }, Lifetime = { 0.4, 0.6 }, Speed = { 0.3, 0.5 },
			})
		end)
	end,

	init = function(fx, s)
		s.nextBreath = 1
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		local ph = s.dist / 1.35 * math.pi * 2
		local air = clamp(s.airT * 5, 0, 1)
		local gal = sin(ph)
		local lift = abs(sin(ph))

		p.body = CF(0, lift * 0.07 * m, 0) * A(cos(ph) * 7 * m - 10 * air, 0, -s.lean * 16)
		p.head = A(-cos(ph) * 6 * m + sin(t * 1.5) * 3 - 8 * m, s.lean * 15 + sin(t * 0.7) * 4 * (1 - m), 0)
		p.jaw = A(12 * m + sin(ph * 2) * 4 * m, 0, 0)

		local amp = 48 * m * (1 - air)
		p.legFL = A(gal * amp - 35 * air, 0, 0)
		p.legFR = A(sin(ph + 0.45) * amp - 35 * air, 0, 0)
		p.legBL = A(sin(ph + math.pi) * amp + 40 * air, 0, 0)
		p.legBR = A(sin(ph + math.pi + 0.45) * amp + 40 * air, 0, 0)

		local wag = sin(t * 4)
		p.tail1 = A(-18 + sin(ph) * 10 * m + 15 * air, wag * 10 - s.lean * 20, 0)
		p.tail2 = A(8 + sin(ph - 0.7) * 12 * m, sin(t * 4 - 0.8) * 14, 0)
		p.tail3 = A(10 + sin(ph - 1.4) * 14 * m, sin(t * 4 - 1.6) * 16, 0)

		p.scarf = A(-25 * m + sin(t * 14) * 12 * m, 20 + sin(t * 9) * 15 * m, 0)
		local wig = s.turn * sin(t * 45) * 20
		p.earL = A(-10 * m, 0, 8 - wig)
		p.earR = A(-10 * m, 0, -8 + wig)

		local blink = (t % 2.8) < 0.12 and 0.12 or 1
		fx:stretch("eyeL", V(1, blink, 1))
		fx:stretch("eyeR", V(1, blink, 1))
		local land = exp(-s.landT * 9)
		fx:stretch("body", V(1 + land * 0.15, 1 - land * 0.2, 1 + 0.06 * lift * m))

		fx:rate("snow", m > 0.2 and 30 * m or 0)
		if t > s.nextBreath then
			s.nextBreath = t + 1.4
			fx:emit("breath", 4)
		end
	end,

	onLand = function(fx)
		fx:emit("snow", 18)
	end,

	decor = {
		every = 1.3,
		life = 3,
		variants = 2,
		max = 30,
		build = function(b, v)
			b:bone("frost", "root", CF(v == 1 and -0.22 or 0.2, 0.505, 0) * Builder.A(0, v * 25, 0))
			local c = "#dff4ff"
			for i = 0, 5 do
				local a = math.rad(i * 60)
				local d = V(math.cos(a), 0, math.sin(a))
				local side = V(-d.Z, 0, d.X)
				b:rod("frost", V(), d * 0.12, 0.012, c, "Neon", 0.2)
				b:rod("frost", d * 0.07, d * 0.1 + side * 0.03, 0.008, c, "Neon", 0.2)
				b:rod("frost", d * 0.07, d * 0.1 - side * 0.03, 0.008, c, "Neon", 0.2)
			end
			b:ball("frost", 0.03, V(), "#ffffff", "Neon")
		end,
		animate = function(p, age, seed, fx)
			local g = clamp(age / 0.25, 0, 1)
			fx:stretch("frost", V(g, 1, g))
		end,
	},
}
