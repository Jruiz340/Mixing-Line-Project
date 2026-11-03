--!nonstrict
-- Fantasmita: un fantasma tierno y translúcido con faldón ondulante que flota
-- con su farolillo encendido. Deja estelas de bruma que se desvanecen.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local sin, cos, clamp = math.sin, math.cos, math.clamp

local SHEET = "#f2f4ff"
local GLOW = "#b9c8ff"
local LANTERN = "#c9a14a"
local FLAME = "#ffd36b"
local LOBES = 9

return {
	id = "fantasmita",
	name = "Fantasmita",
	theme = "Fantasía",
	rarity = "Épica",
	description = "Un fantasmita tierno que flota con su farolillo y deja bruma violeta a su paso.",
	line = { color = "#b8a6e8", material = "Glass", transparency = 0.3 },

	build = function(b)
		b:bone("body", "root", V(0, 0.12, 0))
		b:bone("eyeL", "body", V(-0.11, 0.2, -0.27))
		b:bone("eyeR", "body", V(0.11, 0.2, -0.27))
		b:bone("mouth", "body", V(0, 0.06, -0.3))
		b:bone("armL", "body", V(-0.29, 0.0, -0.04))
		b:bone("armR", "body", V(0.29, 0.0, -0.04))
		b:bone("lantern", "armR", V(0.12, -0.08, -0.08))
		b:bone("bow", "body", V(0.17, 0.43, -0.05))
		for i = 1, LOBES do
			local a = (i - 1) / LOBES * math.pi * 2
			b:bone("lobe" .. i, "body", V(math.cos(a) * 0.27, -0.2, math.sin(a) * 0.25))
		end

		-- sábana: cúpula + cuerpo + faldón
		b:ellipsoid("body", V(0.62, 0.62, 0.58), CF(0, 0.16, 0), SHEET, "SmoothPlastic", 0.12)
		b:ellipsoid("body", V(0.6, 0.42, 0.56), CF(0, -0.06, 0), SHEET, "SmoothPlastic", 0.12)
		for i = 1, LOBES do
			local a = (i - 1) / LOBES * math.pi * 2
			b:ellipsoid("lobe" .. i, V(0.19, 0.26, 0.19), CF(0, -0.08, 0) * A(math.deg(math.sin(a)) * 0.2, 0, -math.deg(math.cos(a)) * 0.2), SHEET, "SmoothPlastic", 0.12)
			b:ball("lobe" .. i, 0.12, V(0, -0.2, 0), SHEET, "SmoothPlastic", 0.12)
		end
		-- brillo interior
		b:collect("inner", function()
			b:ball("body", 0.36, V(0, 0.08, 0), GLOW, "Neon", 0.75)
		end)
		-- cara
		for _, sx in ipairs({ -1, 1 }) do
			local e = sx < 0 and "eyeL" or "eyeR"
			b:ellipsoid(e, V(0.1, 0.15, 0.06), CF(0, 0, 0), "#1b1a2e", "SmoothPlastic")
			b:ball(e, 0.045, V(-0.02 * sx + 0.0, 0.035, -0.03), "#ffffff", "Neon")
			b:ball(e, 0.02, V(0.02 * sx, -0.035, -0.03), "#ffffff", "Neon")
			b:disc("body", V(sx * 0.19, 0.1, -0.24), V(sx * 0.7, 0, -1), 0.08, 0.01, "#ff9ec7", "SmoothPlastic", 0.1)
		end
		b:ellipsoid("mouth", V(0.09, 0.075, 0.05), CF(0, 0, 0), "#2a1630", "SmoothPlastic")
		b:ellipsoid("mouth", V(0.05, 0.03, 0.03), CF(0, -0.02, -0.015), "#ff7fa4", "SmoothPlastic")
		-- lacito
		b:tri("bow", V(0, 0, 0), V(-0.11, 0.06, 0), V(-0.1, -0.06, 0.02), "#a774ff", "SmoothPlastic", 0, 0.03)
		b:tri("bow", V(0, 0, 0), V(0.11, 0.06, 0), V(0.1, -0.06, 0.02), "#a774ff", "SmoothPlastic", 0, 0.03)
		b:ball("bow", 0.05, V(0, 0, 0), "#8e5cf0", "SmoothPlastic")
		-- bracitos
		b:ellipsoid("armL", V(0.14, 0.1, 0.1), CF(-0.05, -0.02, 0) * A(0, 0, 30), SHEET, "SmoothPlastic", 0.12)
		b:ellipsoid("armR", V(0.14, 0.1, 0.1), CF(0.05, -0.02, 0) * A(0, 0, -30), SHEET, "SmoothPlastic", 0.12)

		-- farolillo
		b:ring("lantern", CF(0, 0.12, 0), 0.03, 0.015, 8, LANTERN, "Metal")
		b:rod("lantern", V(0, 0.12, 0), V(0, 0.07, 0), 0.012, LANTERN, "Metal")
		b:cone("lantern", V(0, 0.04, 0), V(0, 0.08, 0), 0.08, 6, LANTERN, "Metal")
		b:cyl("lantern", 0.02, 0.15, CF(0, 0.04, 0) * A(0, 0, 90), "#8a6a2a", "Metal")
		for k = 0, 3 do
			local a = math.rad(k * 90 + 45)
			b:rod("lantern", V(math.cos(a) * 0.06, 0.04, math.sin(a) * 0.06), V(math.cos(a) * 0.06, -0.12, math.sin(a) * 0.06), 0.015, LANTERN, "Metal")
		end
		b:box("lantern", V(0.1, 0.14, 0.1), CF(0, -0.04, 0) * A(0, 45, 0), "#ffe9a8", "Glass", 0.45)
		b:cyl("lantern", 0.025, 0.15, CF(0, -0.13, 0) * A(0, 0, 90), "#8a6a2a", "Metal")
		b:collect("flame", function()
			b:ellipsoid("lantern", V(0.04, 0.07, 0.04), CF(0, -0.04, 0), FLAME, "Neon")
			b:ball("lantern", 0.025, V(0, -0.06, 0), "#ffffff", "Neon")
		end)
		b:collect("lampLight", function()
			b:light("lantern", V(0, -0.04, 0), "#ffcf7a", 8, 1.8)
		end)

		b:collect("wisps", function()
			b:emitter("body", CF(0, -0.3, 0.1), "smoke", {
				Rate = 10, Color = { "#d9d0ff", "#a58cf0" }, Size = { 0.25, 0.45, 0.6 }, Transparency = { 0.6, 0.8, 1 },
				Speed = { 0.1, 0.3 }, Acceleration = { 0, 0.3, 0 }, LightEmission = 0.5,
			})
		end)
		b:collect("boo", function()
			b:emitter("body", CF(), "sparkle", { Rate = 0, Color = { GLOW, "#ffffff" }, Speed = { 1.5, 3 } })
		end)
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		local float = sin(t * 2.2) * 0.07
		p.body = CF(0, float, 0) * A(-12 * m + sin(t * 1.5) * 3, sin(t * 0.9) * 8 + s.lean * 15, -s.lean * 20 + sin(t * 1.7) * 4)
		for i = 1, LOBES do
			local a = (i - 1) / LOBES * math.pi * 2
			local w = sin(t * 4.5 - a * 2 + (m * t * 3))
			p["lobe" .. i] = A(w * 14 * math.sin(a) - 28 * m * (0.5 + 0.5 * math.sin(a)), 0, -w * 14 * math.cos(a))
		end
		p.armL = A(sin(t * 3) * 15, 0, 20 + sin(t * 2.4) * 25)
		p.armR = A(-30 + sin(t * 2) * 8, 0, -15)
		-- el farol se balancea como un péndulo
		p.lantern = A(sin(t * 2.6 + 0.5) * 18 + 20 * m, 0, sin(t * 2) * 12)
		p.bow = A(0, 0, sin(t * 3) * 10)
		local shout = (t % 5) < 0.6
		fx:stretch("mouth", shout and V(1.2, 1.6, 1) or V(1, 1, 1))
		local blink = (t % 3.5) < 0.12 and 0.15 or 1
		fx:stretch("eyeL", V(1, blink, 1))
		fx:stretch("eyeR", V(1, blink, 1))
		local flick = 0.85 + 0.15 * sin(t * 19) + 0.08 * sin(t * 31)
		fx:light("lampLight", 1.4 + flick * 0.8)
		fx:alpha("inner", 0.7 + sin(t * 2.2) * 0.1)
	end,

	onTurn = function(fx)
		fx:emit("boo", 8)
	end,

	decor = {
		every = 0.9,
		life = 2.2,
		variants = 2,
		max = 24,
		build = function(b, v)
			b:bone("w", "root", V(v == 1 and -0.2 or 0.2, 0.6, 0))
			b:ellipsoid("w", V(0.16, 0.2, 0.16), CF(0, 0, 0), "#cbbcff", "Neon", 0.55)
			b:ellipsoid("w", V(0.08, 0.14, 0.08), CF(0, 0.12, 0), "#e2d9ff", "Neon", 0.6)
		end,
		animate = function(p, age, seed, fx)
			p.w = CF(math.sin(age * 4 + seed) * 0.06, age * 0.35, 0)
			local g = clamp(age / 0.3, 0, 1)
			fx:stretch("w", V(g, g * (1 + age * 0.4), g))
		end,
	},
}
