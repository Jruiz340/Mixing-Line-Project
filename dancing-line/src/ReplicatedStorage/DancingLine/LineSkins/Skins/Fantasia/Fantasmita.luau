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

-- Estilo vóxel (03/11/2026): rehecho a cubitos como Morita.
local PX = 0.035
local PAL = {
	K = "#1d1830", -- ojos
	X = "#ffffff",
	m = "#5a2a4a", -- boca
	P = "#ffb3c8", -- mejillas
	B = "#b48cff", -- lazo
	b = "#8a62e0",
	Q = "#c9a14a", -- latón del farol
	q = "#8a6a2a",
}
-- una caja translúcida de la sábana
local function sheet(b, bone, center, size, alpha)
	b:box(bone, size * PX, CF(center * PX), SHEET, "SmoothPlastic", alpha or 0.12)
end
return {
	id = "fantasmita",
	name = "Fantasmita",
	theme = "Fantasía",
	rarity = "Épica",
	description = "Un fantasmita tierno que flota con su farolillo y deja bruma violeta a su paso.",
	line = { color = "#b8a6e8", material = "Glass", transparency = 0.3 },

	build = function(b)
		b:bone("body", "root", V(0, 0.12, 0))
		b:bone("eyeL", "body", V(-0.1, 0.16, -0.27))
		b:bone("eyeR", "body", V(0.1, 0.16, -0.27))
		b:bone("mouth", "body", V(0, 0.03, -0.27))
		b:bone("armL", "body", V(-0.28, -0.02, -0.04))
		b:bone("armR", "body", V(0.28, -0.02, -0.04))
		b:bone("lantern", "armR", V(0.1, -0.1, -0.08))
		b:bone("bow", "body", V(0.17, 0.43, -0.05))
		for i = 1, LOBES do
			local a = (i - 1) / LOBES * math.pi * 2
			b:bone("lobe" .. i, "body", V(math.cos(a) * 0.24, -0.2, math.sin(a) * 0.22))
		end

		-- la sábana: una cúpula escalonada de cubos (casi un cubo con las
		-- esquinas mordidas) y el faldón de lóbulos que ondea
		sheet(b, "body", V(0, 0, 0), V(15, 12, 14))
		sheet(b, "body", V(0, 7.5, 0), V(13, 3, 12))
		sheet(b, "body", V(0, 9.8, 0), V(10, 1.6, 9))
		sheet(b, "body", V(0, 11, 0), V(6, 0.8, 5))
		-- bordes redondeados a escalón en los costados
		for _, sx in ipairs({ -1, 1 }) do
			sheet(b, "body", V(sx * 7.9, 2, 0), V(0.8, 8, 12))
		end
		sheet(b, "body", V(0, 2, 7.4), V(13, 8, 0.8))
		for i = 1, LOBES do
			sheet(b, "lobe" .. i, V(0, -1.5, 0), V(4.6, 5, 4.6))
			sheet(b, "lobe" .. i, V(0, -4.6, 0), V(3, 1.6, 3))
			sheet(b, "lobe" .. i, V(0, -5.8, 0), V(1.4, 0.8, 1.4))
		end
		-- brillo interior
		b:collect("inner", function()
			b:box("body", V(11, 11, 10) * PX, CF(0, 1.6 * PX, 0), GLOW, "Neon", 0.75)
		end)

		-- cara: ojos grandes de píxel, boquita y mejillas
		for _, n in ipairs({ "eyeL", "eyeR" }) do
			local sx = n == "eyeL" and -1 or 1
			b:pixelBox(n, V(0, 0, -0.3 * PX), V(2.4, 3.4, 0.4), PX, PAL, "K")
			b:pixelBox(n, V(-sx * 0.4 * PX, 0.8 * PX, -0.6 * PX), V(0.9, 0.9, 0.1), PX, PAL, "X")
			b:pixelBox(n, V(sx * 0.5 * PX, -0.9 * PX, -0.6 * PX), V(0.4, 0.4, 0.1), PX, PAL, "X")
		end
		b:pixels("mouth", CF(0, 0, -0.5 * PX), PX * 0.8, {
			"m...m",
			".mmm.",
		}, PAL, ".", 0.3 * PX)
		for _, sx in ipairs({ -1, 1 }) do
			b:pixelBox("body", V(sx * 4.6 * PX, 2.2 * PX, -7.25 * PX), V(2, 1, 0.2), PX, PAL, "P")
		end

		-- bracitos
		for _, n in ipairs({ "armL", "armR" }) do
			local sx = n == "armL" and -1 or 1
			sheet(b, n, V(sx * 1.2, -0.4, 0), V(3.4, 3, 3))
			sheet(b, n, V(sx * 2.6, -1.2, 0), V(1.6, 1.6, 2))
		end

		-- farolillo de latón con cristal y llama
		b:pixelBox("lantern", V(0, 0.9 * PX, 0), V(3.6, 0.7, 3.6), PX, PAL, "Q")
		b:pixelBox("lantern", V(0, 1.6 * PX, 0), V(1.8, 0.7, 1.8), PX, PAL, "q")
		b:pixelBox("lantern", V(0, 2.4 * PX, 0), V(0.5, 1, 0.5), PX, PAL, "q")
		b:box("lantern", V(3, 3.4, 3) * PX, CF(0, -1.2 * PX, 0), "#ffe9a8", "Glass", 0.45)
		for _, c in ipairs({ { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }) do
			b:pixelBox("lantern", V(c[1] * 1.55 * PX, -1.2 * PX, c[2] * 1.55 * PX), V(0.5, 3.4, 0.5), PX, PAL, "Q")
		end
		b:pixelBox("lantern", V(0, -3.2 * PX, 0), V(3.6, 0.7, 3.6), PX, PAL, "Q")
		b:collect("flame", function()
			b:box("lantern", V(1.2, 1.8, 1.2) * PX, CF(0, -1.4 * PX, 0), FLAME, "Neon")
			b:box("lantern", V(0.6, 0.8, 0.6) * PX, CF(0, -1.9 * PX, 0), "#ffffff", "Neon")
		end)
		b:collect("lampLight", function()
			b:light("lantern", V(0, -0.04, 0), "#ffcf7a", 8, 1.8)
		end)

		-- lazo violeta en la cabeza
		b:pixelBox("bow", V(0, 0, 0), V(1.6, 1.6, 1.6), PX, PAL, "b")
		for _, sx in ipairs({ -1, 1 }) do
			b:pixelBox("bow", V(sx * 1.9 * PX, 0, 0), V(2.2, 2.6, 1.2), PX, PAL, "B", { front = { "BB", "Bb", "BB" } })
			b:pixelBox("bow", V(sx * 1 * PX, -1.6 * PX, 0), V(0.8, 1.6, 0.8), PX, PAL, "b")
		end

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
