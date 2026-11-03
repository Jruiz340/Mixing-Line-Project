--!nonstrict
-- Bellota Surfista: una bellota valiente que surfea sobre una hoja de arce
-- otoñal que ondea con el viento. Deja hojas caídas de colores.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local sin, cos, clamp, exp = math.sin, math.cos, math.clamp, math.exp

local LEAF_A = "#e2572b"
local LEAF_B = "#f08a2c"
local LEAF_C = "#f6c443"
local VEIN = "#b33a1c"
local NUT = "#c98b3e"
local NUT_D = "#a46a2a"
local CAP = "#6e4a2a"
local CAP_D = "#553620"

-- contorno de una hoja de arce (mitad derecha), x hacia la derecha, y = hacia adelante
local HALF = {
	{ 0.0, -0.46 }, { 0.07, -0.3 }, { 0.3, -0.36 }, { 0.22, -0.18 }, { 0.47, -0.06 }, { 0.36, 0.0 },
	{ 0.5, 0.18 }, { 0.3, 0.15 }, { 0.32, 0.36 }, { 0.15, 0.26 }, { 0.0, 0.56 },
}

local function mapleLeaf(b, bone, cf, scale, colA, colB, veins)
	local function pt(x, y)
		return cf * V(x * scale, 0, -y * scale)
	end
	for _, sx in ipairs({ -1, 1 }) do
		local fold = CF(0, 0, 0) * A(0, 0, sx * 7)
		local c = pt(sx * 0.14, 0.06)
		for i = 1, #HALF - 1 do
			local p0 = HALF[i]
			local p1 = HALF[i + 1]
			local col = (i % 2 == 0) and colA or colB
			b:tri(bone, fold * c, fold * pt(sx * p0[1], p0[2]), fold * pt(sx * p1[1], p1[2]), col, "SmoothPlastic", 0, 0.02)
		end
		-- cerrar contra el nervio central
		b:tri(bone, fold * c, fold * pt(0, 0.56), fold * pt(0, -0.46), colA, "SmoothPlastic", 0, 0.02)
		if veins then
			for _, tipIdx in ipairs({ 3, 5, 7, 9 }) do
				local tp = HALF[tipIdx]
				b:rod(bone, fold * (pt(0, -0.1) + V(0, 0.014, 0)), fold * (pt(sx * tp[1] * 0.85, tp[2] * 0.85) + V(0, 0.014, 0)), 0.012, VEIN, "SmoothPlastic")
			end
		end
	end
	if veins then
		b:rod(bone, pt(0, -0.62) + V(0, 0.014, 0), pt(0, 0.5) + V(0, 0.014, 0), 0.016, VEIN, "SmoothPlastic")
		b:rod(bone, pt(0, -0.46), pt(0, -0.66), 0.022, "#7a3a1a", "SmoothPlastic")
	end
end

return {
	id = "bellota_surfista",
	name = "Bellota Surfista",
	theme = "Naturaleza",
	rarity = "Rara",
	description = "Una bellota surfea sobre una hoja de arce otoñal y llena la línea de hojas caídas.",
	line = { color = "#e07b39", material = "SmoothPlastic" },

	build = function(b)
		b:bone("leaf", "root", V(0, -0.36, 0))
		b:bone("nut", "leaf", V(0, 0.03, 0.06))
		b:bone("cap", "nut", V(0, 0.36, 0))
		b:bone("armL", "nut", V(-0.15, 0.17, 0))
		b:bone("armR", "nut", V(0.15, 0.17, 0))
		b:bone("eyeL", "nut", V(-0.07, 0.24, -0.15))
		b:bone("eyeR", "nut", V(0.07, 0.24, -0.15))

		-- hoja de arce (tabla de surf)
		mapleLeaf(b, "leaf", CF(), 1.05, LEAF_A, LEAF_B, true)
		-- manchitas amarillas y verdes de otoño
		for i, sp in ipairs({ { -0.2, -0.1 }, { 0.25, 0.1 }, { -0.1, 0.3 }, { 0.18, -0.25 }, { -0.32, 0.12 } }) do
			b:disc("leaf", V(sp[1], 0.012, -sp[2]), V(0, 1, 0), 0.07 + (i % 2) * 0.04, 0.008, i % 2 == 0 and LEAF_C or "#c6b03a", "SmoothPlastic", 0.15)
		end

		-- bellota
		b:ellipsoid("nut", V(0.32, 0.38, 0.32), CF(0, 0.2, 0), NUT, "SmoothPlastic")
		b:ellipsoid("nut", V(0.24, 0.12, 0.24), CF(0, 0.05, 0), NUT_D, "SmoothPlastic")
		b:cone("nut", V(0, 0.03, 0), V(0, -0.02, 0), 0.05, 6, NUT_D, "SmoothPlastic")
		-- brillo
		b:ellipsoid("nut", V(0.05, 0.12, 0.03), CF(-0.09, 0.24, -0.13) * A(0, 30, 10), "#e8b877", "SmoothPlastic")
		-- cara
		b:eye("eyeL", V(0, 0, 0), 0.07, { iris = "#3a2412" })
		b:eye("eyeR", V(0, 0, 0), 0.07, { iris = "#3a2412" })
		local smile = {}
		for i = 0, 6 do
			local a = math.rad(200 + i * 20)
			smile[#smile + 1] = V(math.cos(a) * 0.05, 0.16 + math.sin(a) * 0.03, -0.158 + math.abs(math.cos(a)) * 0.01)
		end
		b:tube("nut", smile, 0.012, "#4a2a12", "SmoothPlastic")
		b:disc("nut", V(-0.11, 0.18, -0.12), V(-0.7, 0, -1), 0.05, 0.01, "#ef8f7a", "SmoothPlastic", 0.15)
		b:disc("nut", V(0.11, 0.18, -0.12), V(0.7, 0, -1), 0.05, 0.01, "#ef8f7a", "SmoothPlastic", 0.15)

		-- caperuza con textura escamada
		b:ellipsoid("cap", V(0.36, 0.2, 0.36), CF(0, 0.0, 0), CAP, "SmoothPlastic")
		for row = 0, 2 do
			local r = 0.17 - row * 0.045
			local y = -0.03 + row * 0.045
			local n = 12 - row * 3
			for i = 0, n - 1 do
				local a = math.rad(i * 360 / n + row * 15)
				b:ball("cap", 0.05 - row * 0.008, V(math.cos(a) * r, y, math.sin(a) * r), row % 2 == 0 and CAP_D or "#7d5634", "SmoothPlastic")
			end
		end
		b:capsule("cap", V(0, 0.08, 0), V(0.03, 0.17, 0.02), 0.035, "#4a2f1a", "SmoothPlastic")
		-- hojita en el tallo
		b:tri("cap", V(0.03, 0.15, 0.02), V(0.14, 0.2, -0.02), V(0.09, 0.13, 0.04), "#7bb342", "SmoothPlastic", 0, 0.012)

		-- bracitos de ramita
		for _, sx in ipairs({ -1, 1 }) do
			local arm = sx < 0 and "armL" or "armR"
			b:rod(arm, V(0, 0, 0), V(sx * 0.16, -0.05, 0), 0.025, "#5a3a20", "Wood")
			b:rod(arm, V(sx * 0.16, -0.05, 0), V(sx * 0.21, -0.02, -0.02), 0.018, "#5a3a20", "Wood")
			b:rod(arm, V(sx * 0.16, -0.05, 0), V(sx * 0.21, -0.08, -0.02), 0.018, "#5a3a20", "Wood")
		end

		b:collect("leaves", function()
			b:emitter("leaf", CF(0, 0.05, 0.4), "sparkle", {
				Rate = 6, Color = { LEAF_A, LEAF_C }, Size = { 0.12, 0.08 }, Speed = { 0.2, 0.6 },
				Acceleration = { 0, -0.8, 0 }, Lifetime = { 0.8, 1.4 }, LightEmission = 0.2, RotSpeed = { -200, 200 },
			})
		end)
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		local air = clamp(s.airT * 4, 0, 1)
		local wave = sin(t * 2.4)
		p.leaf = CF(0, sin(t * 2.4 + 1) * 0.03 + air * 0.08, 0) * A(wave * 5 * m + sin(t * 5.3) * 2 - 8 * air, sin(t * 0.8) * 6, sin(t * 3.1) * 6 * m - s.lean * 25)
		-- la bellota compensa el balanceo para mantener el equilibrio
		p.nut = A(-wave * 4 * m + 6 * m, -15 - s.lean * 20, -sin(t * 3.1) * 8 * m + s.lean * 18)
		p.cap = A(sin(t * 4) * 4, 0, sin(t * 3.5) * 5)
		p.armL = A(0, 0, 25 + sin(t * 3.1) * 25 * m + sin(t * 18) * 30 * air)
		p.armR = A(0, 0, -25 + sin(t * 3.1) * 25 * m - sin(t * 18) * 30 * air)
		local blink = (t % 3.1) < 0.12 and 0.12 or 1
		fx:stretch("eyeL", V(1, blink, 1))
		fx:stretch("eyeR", V(1, blink, 1))
		local land = exp(-s.landT * 9)
		fx:stretch("nut", V(1 + land * 0.15, 1 - land * 0.18, 1 + land * 0.15))
	end,

	decor = {
		every = 0.9,
		life = 3.4,
		variants = 3,
		max = 30,
		build = function(b, v)
			b:bone("l", "root", V(({ -0.26, 0.24, 0.0 })[v], 0.52, 0))
			local cols = { { "#d9452a", "#e8632f" }, { "#f08a2c", "#f6a23a" }, { "#f6c443", "#e9b236" } }
			mapleLeaf(b, "l", CF(), 0.32, cols[v][1], cols[v][2], false)
		end,
		animate = function(p, age, seed, fx)
			local fall = clamp(1 - age / 0.9, 0, 1)
			p.l = CF(sin(age * 6 + seed) * 0.2 * fall, fall * fall * 0.9, 0) * A(sin(age * 8) * 40 * fall, seed * 61 % 360 + age * 150 * fall, cos(age * 7) * 35 * fall)
		end,
	},
}
