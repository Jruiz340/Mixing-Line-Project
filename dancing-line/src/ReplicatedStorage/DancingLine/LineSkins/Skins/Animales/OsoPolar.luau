--!nonstrict
-- Oso Polar con Gafas: un oso blanco grandote que camina a cuatro patas con
-- paso pesado, gafas redondas que brillan y bufanda a rayas. Deja huellas en la nieve.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local sin, cos, abs, clamp, exp = math.sin, math.cos, math.abs, math.clamp, math.exp

local FUR = "#f5f3ec"
local FUR_S = "#dedbd0"
local FUR_D = "#c9c5b8"
local NOSE = "#24232a"
local FRAME = "#2b2b33"
local LENS = "#9fd8ff"
local SCARF = "#3f6fd8"
local SCARF_L = "#f2f2f2"

return {
	id = "oso_polar",
	name = "Oso Polar con Gafas",
	theme = "Animales",
	rarity = "Épica",
	description = "Un oso polar grandote y tranquilo con gafas redondas y bufanda a rayas que camina sobre la nieve.",
	line = { color = "#cfe9f7", material = "Snow" },
	estela = { color = { "#ffffff", "#cfe9f7" }, width = 0.62, life = 1.0 },

	build = function(b)
		b:bone("body", "root", V(0, -0.02, 0.04))
		b:bone("head", "body", V(0, 0.12, -0.42))
		b:bone("eyeL", "head", V(-0.085, 0.06, -0.15))
		b:bone("eyeR", "head", V(0.085, 0.06, -0.15))
		b:bone("glasses", "head", V(0, 0.06, -0.19))
		b:bone("legFL", "body", V(-0.15, -0.12, -0.24))
		b:bone("legFR", "body", V(0.15, -0.12, -0.24))
		b:bone("legBL", "body", V(-0.16, -0.1, 0.22))
		b:bone("legBR", "body", V(0.16, -0.1, 0.22))
		b:bone("scarf", "body", V(0.12, 0.12, -0.24))

		-- cuerpo robusto
		b:ellipsoid("body", V(0.5, 0.46, 0.78), CF(0, 0, 0), FUR, "Fabric")
		b:ellipsoid("body", V(0.42, 0.36, 0.36), CF(0, 0.05, 0.22), FUR, "Fabric")
		b:ellipsoid("body", V(0.46, 0.44, 0.36), CF(0, 0.03, -0.25), FUR, "Fabric")
		b:ellipsoid("body", V(0.36, 0.12, 0.6), CF(0, -0.18, 0), FUR_S, "Fabric")
		-- joroba de los hombros y mechones
		b:ellipsoid("body", V(0.3, 0.14, 0.26), CF(0, 0.2, -0.16), FUR_S, "Fabric")
		for _, sx in ipairs({ -1, 1 }) do
			for i = 0, 4 do
				b:ellipsoid("body", V(0.07, 0.12, 0.16), CF(sx * 0.23, -0.1 + (i % 2) * 0.04, -0.28 + i * 0.13) * A(10, 0, sx * -20), i % 2 == 0 and FUR_S or FUR, "Fabric")
			end
		end
		-- colita
		b:ball("body", 0.1, V(0, 0.08, 0.42), FUR, "Fabric")
		-- bufanda a rayas
		b:ring("body", CF(0, 0.1, -0.33) * A(-60, 0, 0), 0.165, 0.075, 18, SCARF, "Fabric")
		for i = 0, 8 do
			local a = math.rad(i * 40)
			b:box("body", V(0.025, 0.08, 0.045), CF(0, 0.1, -0.33) * A(-60, 0, 0) * CF(math.cos(a) * 0.165, 0, math.sin(a) * 0.165) * A(0, -math.deg(a), 0), SCARF_L, "Fabric")
		end
		for k = 0, 3 do
			b:box("scarf", V(0.09, 0.03, 0.06), CF(0, 0, 0.03 + k * 0.06), k % 2 == 0 and SCARF or SCARF_L, "Fabric")
		end
		for i = -1, 1 do
			b:box("scarf", V(0.02, 0.025, 0.05), CF(i * 0.03, 0, 0.27), SCARF_L, "Fabric")
		end

		-- patas
		for _, n in ipairs({ "legFL", "legFR", "legBL", "legBR" }) do
			local back = n:sub(4, 4) == "B"
			b:ellipsoid(n, V(0.19, back and 0.26 or 0.22, back and 0.24 or 0.2), CF(0, -0.04, 0), FUR, "Fabric")
			b:capsule(n, V(0, -0.1, 0), V(0, -0.28, -0.01), 0.15, FUR, "Fabric")
			b:ellipsoid(n, V(0.18, 0.08, 0.22), CF(0, -0.32, -0.04), FUR_S, "Fabric")
			-- uñas negras
			for k = -1, 2 do
				local x = (k - 0.5) * 0.04
				b:cone(n, V(x, -0.33, -0.13), V(x, -0.355, -0.17), 0.012, 4, NOSE, "SmoothPlastic", 0, false)
			end
		end

		-- cabeza
		b:ellipsoid("head", V(0.36, 0.3, 0.34), CF(0, 0.02, 0), FUR, "Fabric")
		b:ellipsoid("head", V(0.24, 0.17, 0.2), CF(0, -0.04, -0.16), FUR, "Fabric")
		b:ellipsoid("head", V(0.11, 0.07, 0.07), CF(0, -0.0, -0.27), NOSE, "SmoothPlastic")
		b:ball("head", 0.025, V(-0.02, 0.015, -0.295), "#ffffff", "Neon")
		b:rod("head", V(0, -0.04, -0.265), V(0, -0.08, -0.25), 0.014, NOSE)
		b:rod("head", V(0, -0.08, -0.25), V(-0.04, -0.095, -0.23), 0.014, NOSE)
		b:rod("head", V(0, -0.08, -0.25), V(0.04, -0.095, -0.23), 0.014, NOSE)
		-- orejas redondas
		for _, sx in ipairs({ -1, 1 }) do
			b:ellipsoid("head", V(0.1, 0.1, 0.06), CF(sx * 0.13, 0.15, 0.03), FUR, "Fabric")
			b:ellipsoid("head", V(0.055, 0.055, 0.02), CF(sx * 0.13, 0.15, 0.0), FUR_D, "Fabric")
			b:disc("head", V(sx * 0.12, -0.04, -0.15), V(sx * 0.6, 0, -1), 0.06, 0.01, "#ffb4be", "SmoothPlastic", 0.25)
		end
		-- ojos (detrás de las gafas)
		b:eye("eyeL", V(0, 0, 0), 0.06, { iris = "#2a2a30" })
		b:eye("eyeR", V(0, 0, 0), 0.06, { iris = "#2a2a30" })
		-- gafas redondas
		for _, sx in ipairs({ -1, 1 }) do
			b:ring("glasses", CF(sx * 0.085, 0, 0) * A(90, 0, 0), 0.06, 0.018, 16, FRAME, "Metal")
			b:disc("glasses", V(sx * 0.085, 0, 0.004), V(0, 0, -1), 0.11, 0.008, LENS, "Glass", 0.55)
			b:collect("glint", function()
				b:box("glasses", V(0.06, 0.012, 0.01), CF(sx * 0.085 - 0.01, 0.02, -0.01) * A(0, 0, 35), "#ffffff", "Neon", 0.3)
			end)
			-- patillas hasta las orejas
			b:rod("glasses", V(sx * 0.145, 0.005, 0.01), V(sx * 0.165, 0.02, 0.17), 0.014, FRAME, "Metal")
		end
		b:rod("glasses", V(-0.03, 0.01, 0), V(0.03, 0.01, 0), 0.016, FRAME, "Metal")

		b:collect("snow", function()
			b:emitter("root", CF(0, -0.47, 0.3) * A(-40, 0, 0), "snow", {
				Rate = 0, Speed = { 0.5, 1.2 }, SpreadAngle = { 45, 25 }, Acceleration = { 0, -2.5, 0 }, Lifetime = { 0.4, 0.8 },
			})
		end)
		b:collect("breath", function()
			b:emitter("head", CF(0, -0.02, -0.3) * A(-90, 0, 0), "smoke", {
				Rate = 0, Color = "#ffffff", Size = { 0.06, 0.18 }, Transparency = { 0.45, 1 }, Lifetime = { 0.4, 0.6 }, Speed = { 0.3, 0.5 },
			})
		end)
	end,

	init = function(fx, s)
		s.nextBreath = 1.2
		s.step = 0
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		-- paso de cuatro tiempos, pesado
		local ph = s.dist / 1.5 * math.pi * 2
		local air = clamp(s.airT * 5, 0, 1)
		local amp = 32 * m * (1 - air)
		p.legFL = CF(0, math.max(0, sin(ph)) * 0.05 * m, 0) * A(sin(ph) * amp, 0, 0)
		p.legBR = CF(0, math.max(0, sin(ph + 0.4)) * 0.05 * m, 0) * A(sin(ph + 0.4) * amp, 0, 0)
		p.legFR = CF(0, math.max(0, sin(ph + math.pi)) * 0.05 * m, 0) * A(sin(ph + math.pi) * amp, 0, 0)
		p.legBL = CF(0, math.max(0, sin(ph + math.pi + 0.4)) * 0.05 * m, 0) * A(sin(ph + math.pi + 0.4) * amp, 0, 0)
		-- balanceo de lado a lado típico del oso
		local sway = sin(ph)
		p.body = CF(0, abs(cos(ph)) * 0.025 * m, 0) * A(-air * 10, sway * 4 * m, sway * 4 * m - s.lean * 14)
		p.head = A(sin(ph * 2) * 3 * m + sin(t * 1.3) * 3, -sway * 8 * m + s.lean * 18 + sin(t * 0.6) * 10 * (1 - m), 0)
		p.glasses = CF(0, sin(ph * 2) * 0.004 * m, 0)
		p.scarf = A(-15 * m + sin(t * 10) * 8 * m, 30 + sin(t * 7) * 12 * m, 0)
		local blink = (t % 3.6) < 0.13 and 0.12 or 1
		fx:stretch("eyeL", V(1, blink, 1))
		fx:stretch("eyeR", V(1, blink, 1))
		local land = exp(-s.landT * 9)
		fx:stretch("body", V(1 + land * 0.12, 1 - land * 0.16, 1))
		fx:alpha("glint", 0.15 + 0.75 * (0.5 + 0.5 * sin(t * 1.7)))
		local step = math.floor(ph / math.pi)
		if m > 0.3 and step ~= s.step then
			s.step = step
			fx:emit("snow", 4)
		end
		if t > s.nextBreath then
			s.nextBreath = t + 1.6
			fx:emit("breath", 4)
		end
	end,

	onLand = function(fx)
		fx:emit("snow", 16)
	end,

	decor = {
		every = 0.75,
		life = 3.5,
		variants = 2,
		max = 40,
		build = function(b, v)
			local x = v == 1 and -0.22 or 0.22
			local col = "#bcd8e8"
			local cf = CF(x, 0.505, 0) * A(0, v == 1 and 6 or -6, 0)
			b:ellipsoid("root", V(0.24, 0.02, 0.22), cf * CF(0, 0, 0.03), col, "SmoothPlastic", 0.15)
			for i = -1.5, 1.5 do
				b:ellipsoid("root", V(0.06, 0.02, 0.07), cf * CF(i * 0.065, 0, -0.11 + abs(i) * 0.02), col, "SmoothPlastic", 0.15)
			end
		end,
	},
}
