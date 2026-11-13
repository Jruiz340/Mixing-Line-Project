--!nonstrict
-- Osito Explorador: osito de peluche que corre sobre dos patas con sombrero
-- de safari, bufanda al viento y mochila de aventura. Deja huellas en la línea.
local V, CF = Vector3.new, CFrame.new
local A = require(script.Parent.Parent.Parent.Builder).A
local sin, cos, abs, clamp, exp = math.sin, math.cos, math.abs, math.clamp, math.exp

local FUR = "#9a6235"
local FUR_D = "#7b4a24"
local FUR_L = "#e2bb8a"
local PAD = "#5a3420"
local KHAKI = "#c9b07a"
local KHAKI_D = "#9c8653"
local SCARF = "#d8423a"
local SCARF_L = "#f4ede0"
local PACK = "#5f7a3c"
local PACK_D = "#465c2b"
local LEATHER = "#6b4423"
local BRASS = "#d9b25a"

return {
	id = "oso_explorador",
	name = "Osito Explorador",
	theme = "Animales",
	rarity = "Rara",
	description = "Un osito de peluche aventurero con sombrero de safari, bufanda y mochila. Deja huellitas sobre la línea.",
	line = { color = "#d9a066", material = "SmoothPlastic" },

	build = function(b)
		b:bone("hips", "root", V(0, -0.2, 0))
		b:bone("body", "hips", V(0, 0.25, 0))
		b:bone("head", "body", V(0, 0.48, -0.02))
		b:bone("eyeL", "head", V(-0.12, 0.04, -0.25))
		b:bone("eyeR", "head", V(0.12, 0.04, -0.25))
		b:bone("earL", "head", V(-0.25, 0.17, 0.03))
		b:bone("earR", "head", V(0.25, 0.17, 0.03))
		b:bone("hat", "head", V(0, 0.27, 0.02))
		b:bone("armL", "body", V(-0.29, 0.15, 0))
		b:bone("armR", "body", V(0.29, 0.15, 0))
		b:bone("legL", "hips", V(-0.15, 0, 0))
		b:bone("legR", "hips", V(0.15, 0, 0))
		b:bone("scarf", "body", V(0.17, 0.28, 0.14))
		b:bone("scarf2", "scarf", V(0, -0.02, 0.2))
		b:bone("tail", "hips", V(0, 0.04, 0.27))

		-- piernas y pies
		for _, side in ipairs({ "L", "R" }) do
			local leg = "leg" .. side
			b:capsule(leg, V(0, 0, 0), V(0, -0.17, -0.01), 0.2, FUR, "Fabric")
			b:ellipsoid(leg, V(0.21, 0.13, 0.3), CF(0, -0.235, -0.05), FUR_D, "Fabric")
			-- almohadilla visible en la planta trasera
			b:ellipsoid(leg, V(0.15, 0.03, 0.16), CF(0, -0.3, 0.0) * A(0, 0, 0), FUR_L, "Fabric")
			b:disc(leg, V(0, -0.24, 0.1), V(0, -0.3, 1), 0.11, 0.015, PAD, "SmoothPlastic")
			for i = -1, 1 do
				b:ball(leg, 0.045, V(i * 0.055, -0.27, 0.09) + V(0, abs(i) * 0.01, 0), PAD, "SmoothPlastic")
			end
		end

		-- cuerpo
		b:ellipsoid("body", V(0.64, 0.66, 0.56), CF(0, 0, 0), FUR, "Fabric")
		b:ellipsoid("body", V(0.42, 0.46, 0.14), CF(0, -0.04, -0.23), FUR_L, "Fabric")
		-- costura del peluche en la barriga
		for i = -2, 2 do
			b:box("body", V(0.012, 0.035, 0.012), CF(0, -0.04 + i * 0.07, -0.305), "#b98c5c", "SmoothPlastic")
		end
		-- bufanda: rosca alrededor del cuello
		b:ring("body", CF(0, 0.29, 0.01) * A(-8, 0, 0), 0.235, 0.125, 18, SCARF, "Fabric")
		for i = 0, 5 do
			local a = math.rad(i * 60 + 15)
			b:box("body", V(0.03, 0.13, 0.065), CF(0, 0.29, 0.01) * A(-8, 0, 0) * CF(math.cos(a) * 0.235, 0, math.sin(a) * 0.235) * A(0, -math.deg(a), 0), SCARF_L, "Fabric")
		end
		b:ball("body", 0.13, V(0.12, 0.27, -0.19), SCARF, "Fabric")
		-- puntas de bufanda (animadas)
		for _, bn in ipairs({ "scarf", "scarf2" }) do
			b:box(bn, V(0.035, 0.12, 0.2), CF(0, 0, 0.1), SCARF, "Fabric")
			b:box(bn, V(0.037, 0.122, 0.035), CF(0, 0, 0.13), SCARF_L, "Fabric")
		end
		for i = -1, 1 do
			b:box("scarf2", V(0.03, 0.025, 0.05), CF(0, i * 0.04, 0.22), SCARF_L, "Fabric")
		end

		-- mochila
		b:box("body", V(0.42, 0.42, 0.2), CF(0, 0.02, 0.33), PACK, "Fabric")
		b:box("body", V(0.44, 0.15, 0.22), CF(0, 0.18, 0.33) * A(-6, 0, 0), PACK_D, "Fabric")
		b:box("body", V(0.26, 0.17, 0.08), CF(0, -0.07, 0.45), PACK_D, "Fabric")
		b:box("body", V(0.06, 0.06, 0.02), CF(0, 0.0, 0.49), BRASS, "Metal")
		b:box("body", V(0.05, 0.13, 0.02), CF(0, 0.13, 0.44), LEATHER, "Leather")
		b:box("body", V(0.07, 0.04, 0.025), CF(0, 0.08, 0.445), BRASS, "Metal")
		-- saco de dormir enrollado
		b:cyl("body", 0.5, 0.15, CF(0, 0.31, 0.34), "#3f6f8c", "Fabric")
		b:disc("body", V(0.25, 0.31, 0.34), V(1, 0, 0), 0.1, 0.01, "#2c5068", "Fabric")
		b:disc("body", V(-0.25, 0.31, 0.34), V(-1, 0, 0), 0.1, 0.01, "#2c5068", "Fabric")
		for _, x in ipairs({ -0.15, 0.15 }) do
			b:ring("body", CF(x, 0.31, 0.34) * A(0, 0, 90), 0.08, 0.025, 10, LEATHER, "Leather")
		end
		-- cantimplora
		b:cyl("body", 0.09, 0.15, CF(0.26, -0.05, 0.33) * A(0, 90, 0), "#8e9aa3", "Metal")
		b:cyl("body", 0.03, 0.05, CF(0.26, 0.04, 0.33) * A(0, 0, 90), "#2b2b2b", "SmoothPlastic")
		-- tirantes por delante
		for _, x in ipairs({ -0.16, 0.16 }) do
			b:tube("body", { V(x, 0.26, 0.2), V(x * 1.15, 0.24, -0.15), V(x * 1.05, 0.05, -0.27), V(x * 0.9, -0.12, -0.23) }, 0.04, LEATHER, "Leather")
			b:box("body", V(0.05, 0.035, 0.02), CF(x * 1.05, 0.05, -0.285), BRASS, "Metal")
		end

		-- brazos
		for _, side in ipairs({ -1, 1 }) do
			local arm = side < 0 and "armL" or "armR"
			b:capsule(arm, V(0, 0, 0), V(side * 0.06, -0.22, -0.02), 0.16, FUR, "Fabric")
			b:ball(arm, 0.17, V(side * 0.07, -0.26, -0.03), FUR_D, "Fabric")
			b:disc(arm, V(side * 0.07, -0.29, -0.09), V(0, -0.4, -1), 0.09, 0.015, FUR_L, "Fabric")
		end

		-- cola
		b:ball("tail", 0.13, V(0, 0, 0), FUR_L, "Fabric")

		-- cabeza
		b:ellipsoid("head", V(0.66, 0.58, 0.6), CF(0, 0, 0), FUR, "Fabric")
		b:ellipsoid("head", V(0.34, 0.23, 0.24), CF(0, -0.1, -0.23), FUR_L, "Fabric")
		b:ellipsoid("head", V(0.13, 0.085, 0.09), CF(0, -0.045, -0.345), "#2a1a12", "SmoothPlastic")
		b:ball("head", 0.03, V(-0.025, -0.025, -0.385), "#ffffff", "Neon")
		-- boca en "w"
		b:rod("head", V(0, -0.09, -0.35), V(0, -0.13, -0.345), 0.015, "#2a1a12")
		b:rod("head", V(0, -0.13, -0.345), V(-0.045, -0.15, -0.33), 0.015, "#2a1a12")
		b:rod("head", V(0, -0.13, -0.345), V(0.045, -0.15, -0.33), 0.015, "#2a1a12")
		-- mejillas
		for _, x in ipairs({ -0.21, 0.21 }) do
			b:disc("head", V(x, -0.07, -0.245), V(x * 2.4, 0, -1), 0.1, 0.012, "#f19a9a", "SmoothPlastic", 0.15)
		end
		-- cejas
		b:rod("head", V(-0.18, 0.15, -0.255), V(-0.08, 0.16, -0.28), 0.025, FUR_D)
		b:rod("head", V(0.18, 0.15, -0.255), V(0.08, 0.16, -0.28), 0.025, FUR_D)
		-- ojos
		b:eye("eyeL", V(0, 0, 0), 0.12, { iris = "#4a2c16" })
		b:eye("eyeR", V(0, 0, 0), 0.12, { iris = "#4a2c16" })
		-- orejas
		for _, side in ipairs({ -1, 1 }) do
			local ear = side < 0 and "earL" or "earR"
			b:ellipsoid(ear, V(0.2, 0.2, 0.1), CF(0, 0, 0), FUR, "Fabric")
			b:ellipsoid(ear, V(0.12, 0.12, 0.04), CF(0, -0.005, -0.04), "#d99a8a", "Fabric")
		end
		-- sombrero de safari
		b:cyl("hat", 0.035, 0.6, CF(0, 0, 0) * A(-6, 0, 90), KHAKI, "Fabric")
		b:ring("hat", CF(0, 0, 0) * A(-6, 0, 0), 0.3, 0.04, 22, KHAKI_D, "Fabric")
		b:ellipsoid("hat", V(0.4, 0.26, 0.38), CF(0, 0.1, 0.01) * A(-6, 0, 0), KHAKI, "Fabric")
		b:ellipsoid("hat", V(0.3, 0.06, 0.12), CF(0, 0.2, 0.01) * A(-6, 0, 0), KHAKI_D, "Fabric")
		b:ring("hat", CF(0, 0.05, 0.01) * A(-6, 0, 0), 0.2, 0.06, 18, "#4b3221", "Leather")
		-- pluma
		b:tri("hat", V(0.19, 0.06, 0.05), V(0.27, 0.27, 0.12), V(0.22, 0.05, 0.12), "#c4412f", "SmoothPlastic", 0, 0.02)
		b:tri("hat", V(0.2, 0.06, 0.08), V(0.27, 0.27, 0.12), V(0.25, 0.2, 0.06), "#e8623a", "SmoothPlastic", 0, 0.02)
		b:rod("hat", V(0.2, 0.05, 0.08), V(0.27, 0.27, 0.12), 0.012, "#f6e5c8")
		-- polvo al pisar
		b:collect("dust", function()
			b:emitter("root", CF(0, -0.48, 0.15), "dust", { Color = "#d9c3a0" })
		end)
	end,

	init = function(fx, s)
		s.stepSide = 0
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		local ph = s.dist / 1.05 * math.pi * 2
		local sw = sin(ph)
		local bob = abs(cos(ph))
		local air = clamp(s.airT * 5, 0, 1)

		p.hips = CF(0, bob * 0.07 * m - 0.02 * m, 0) * A(0, sw * 9 * m, -s.lean * 14)
		p.body = A(-12 * m - 6 * air, -sw * 6 * m, 0)
		p.head = CF(0, -bob * 0.02 * m, 0) * A(8 * m + sin(t * 2) * 2, sw * 4 * m + s.lean * 12, sin(t * 1.6) * 2)

		local legAmp = 52 * m * (1 - air)
		p.legL = CF(0, math.max(0, sw) * 0.05 * m, 0) * A(sw * legAmp - 20 * air, 0, 0)
		p.legR = CF(0, math.max(0, -sw) * 0.05 * m, 0) * A(-sw * legAmp + 25 * air, 0, 0)

		local armAmp = 60 * m * (1 - air)
		local flap = sin(t * 22) * 18 * air
		p.armL = A(-sw * armAmp, 0, -10 * m - 110 * air - flap)
		p.armR = A(sw * armAmp, 0, 10 * m + 110 * air + flap)

		p.scarf = A(-20 * m + sin(t * 13) * 10 * m + sin(t * 2) * 5, 25 + sin(t * 9) * 12 * m, 0)
		p.scarf2 = A(10 + sin(t * 15 + 1) * 22 * m, sin(t * 11) * 10, 0)
		p.tail = A(0, sin(t * 10) * 25 * m, 0)
		p.hat = A(-bob * 4 * m, 0, sin(ph * 0.5) * 3 * m)

		local wig = s.turn * sin(t * 40) * 25
		p.earL = A(0, 0, -wig)
		p.earR = A(0, 0, wig)

		-- parpadeo
		local blink = (t % 3.3) < 0.13 and 0.12 or 1
		fx:stretch("eyeL", V(1, blink, 1))
		fx:stretch("eyeR", V(1, blink, 1))
		-- aplastado al aterrizar + respiración
		local land = exp(-s.landT * 10)
		local breath = sin(t * 3) * 0.02
		fx:stretch("body", V(1 + land * 0.18 + breath, 1 - land * 0.22 - breath, 1 + land * 0.18))

		-- polvo en cada paso
		local side = sw > 0 and 1 or -1
		if m > 0.3 and side ~= s.stepSide then
			s.stepSide = side
			fx:emit("dust", 3)
		end
	end,

	onLand = function(fx, s)
		fx:emit("dust", 12)
	end,

	decor = {
		every = 0.75,
		max = 40,
		life = 3.5,
		variants = 2,
		build = function(b, v)
			local x = v == 1 and -0.2 or 0.2
			local col = "#8a5630"
			local cf = CF(x, 0.505, 0) * A(0, v == 1 and 8 or -8, 0)
			b:ellipsoid("root", V(0.2, 0.02, 0.17), cf * CF(0, 0, 0.03), col, "SmoothPlastic")
			for i = -1, 1 do
				b:ellipsoid("root", V(0.065, 0.02, 0.075), cf * CF(i * 0.075, 0, -0.1 + abs(i) * 0.025), col, "SmoothPlastic")
			end
		end,
	},
}
