--!nonstrict
-- Flor de Cerezo: una gran flor de sakura que rueda como una rueda,
-- con pétalos de doble capa, estambres dorados y una lluvia de pétalos.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local sin, cos, clamp = math.sin, math.cos, math.clamp

local PINK = "#f7a8c4"
local PINK_D = "#e27aa0"
local PINK_L = "#ffe1ec"
local CENTER = "#b9d36a"
local POLLEN = "#ffd84a"
local RADIUS = 0.58

-- Pétalo de cerezo (con muesca en la punta) en el plano YZ, mirando hacia +X.
local function petal(b, bone, ang, len, width, cup, color, x0)
	local d = V(0, math.cos(ang), math.sin(ang))
	local s = V(0, -math.sin(ang), math.cos(ang))
	local function P(u, w)
		local k = u / len
		return d * u + s * w + V(x0 + cup * k * k, 0, 0)
	end
	local outline = {
		P(0.06, 0),
		P(0.4 * len, 0.34 * width),
		P(0.75 * len, 0.38 * width),
		P(0.98 * len, 0.16 * width),
		P(0.86 * len, 0),
		P(0.98 * len, -0.16 * width),
		P(0.75 * len, -0.38 * width),
		P(0.4 * len, -0.34 * width),
	}
	local c = P(0.5 * len, 0)
	for i = 1, #outline do
		local j = i % #outline + 1
		-- degradado: más oscuro cerca del centro
		local col = (i <= 1 or i >= 8) and Builder.shade(color, -0.12) or color
		b:tri(bone, c, outline[i], outline[j], col, "SmoothPlastic", 0, 0.015)
	end
	-- nervadura
	b:rod(bone, P(0.08, 0) + V(0.008, 0, 0), P(0.75 * len, 0) + V(0.008, 0, 0), 0.008, PINK_D, "SmoothPlastic")
end

return {
	id = "flor_cerezo",
	name = "Flor de Cerezo",
	theme = "Naturaleza",
	rarity = "Épica",
	description = "Una flor de sakura que rueda por la línea dejando una lluvia de pétalos rosados.",
	line = { color = "#f4b6cc", material = "SmoothPlastic" },

	build = function(b)
		b:bone("hub", "root", V(0, RADIUS - 0.5, 0))
		b:bone("flower", "hub", CF())
		-- dos capas de pétalos a cada lado
		for i = 0, 4 do
			local a = math.rad(i * 72)
			petal(b, "flower", a, RADIUS, 0.62, 0.0, PINK, 0)
			petal(b, "flower", a + math.rad(36), RADIUS * 0.72, 0.44, 0.08, PINK_L, 0.045)
			petal(b, "flower", a + math.rad(36), RADIUS * 0.72, 0.44, -0.08, PINK_L, -0.045)
		end
		-- centro
		b:disc("flower", V(0, 0, 0), V(1, 0, 0), 0.2, 0.16, CENTER, "SmoothPlastic")
		b:disc("flower", V(0, 0, 0), V(1, 0, 0), 0.12, 0.2, "#e9f0a0", "SmoothPlastic")
		-- estambres en ambas caras
		for _, side in ipairs({ -1, 1 }) do
			for i = 0, 13 do
				local a = math.rad(i * (360 / 14) + side * 10)
				local r = 0.13 + (i % 2) * 0.05
				local tip = V(side * (0.14 + (i % 3) * 0.02), math.cos(a) * r, math.sin(a) * r)
				b:rod("flower", V(side * 0.08, math.cos(a) * 0.04, math.sin(a) * 0.04), tip, 0.012, "#f6f0d0", "SmoothPlastic")
				b:ball("flower", 0.032, tip, POLLEN, i % 3 == 0 and "Neon" or "SmoothPlastic")
			end
			b:ball("flower", 0.06, V(side * 0.1, 0, 0), "#9bc15a", "SmoothPlastic")
		end
		-- sépalos verdes asomando entre pétalos (atrás de la capa externa)
		for i = 0, 4 do
			local a = math.rad(i * 72 + 36)
			local d = V(0, math.cos(a), math.sin(a))
			local s = V(0, -math.sin(a), math.cos(a))
			b:tri("flower", d * 0.08 + s * 0.05, d * 0.08 - s * 0.05, d * 0.24, "#6fa84a", "SmoothPlastic", 0, 0.012)
		end
		b:collect("petals", function()
			b:emitter("hub", CF(0, 0.2, 0.3), "sparkle", {
				Rate = 10, Color = { PINK, PINK_L }, Size = { 0.14, 0.1 }, Speed = { 0.3, 0.8 },
				Acceleration = { 0, -0.6, 0 }, Lifetime = { 0.8, 1.4 }, LightEmission = 0.3, RotSpeed = { -180, 180 },
			})
		end)
		b:collect("burst", function()
			b:emitter("hub", CF(), "sparkle", { Rate = 0, Color = { PINK, "#ffffff" }, Size = { 0.2, 0.1 }, Speed = { 1.5, 3 }, LightEmission = 0.4 })
		end)
	end,

	animate = function(p, t, s, fx)
		local roll = -s.dist / RADIUS
		local idle = (1 - s.move) * sin(t * 1.2) * 0.4
		p.hub = CF(0, sin(t * 2) * 0.015 * (1 - s.move), 0) * A(0, 0, -s.lean * 18)
		p.flower = CFrame.Angles(roll + idle, 0, 0)
		local breathe = 1 + sin(t * 3) * 0.02
		fx:stretch("flower", V(1, breathe, breathe))
	end,

	onTurn = function(fx)
		fx:emit("burst", 8)
	end,

	decor = {
		every = 0.6,
		life = 3,
		variants = 3,
		max = 40,
		build = function(b, v)
			b:bone("petal", "root", V(({ -0.25, 0.1, 0.3 })[v], 0.51, 0))
			local col = ({ PINK, PINK_L, "#f9c2d6" })[v]
			local pts = { V(0, 0, -0.08), V(0.05, 0, -0.03), V(0.045, 0, 0.04), V(0.015, 0, 0.07), V(0, 0, 0.05), V(-0.015, 0, 0.07), V(-0.045, 0, 0.04), V(-0.05, 0, -0.03) }
			b:fan("petal", V(0, 0, 0), pts, col, "SmoothPlastic", 0, 0.012)
		end,
		animate = function(p, age, seed, fx)
			local fall = clamp(1 - age / 0.7, 0, 1)
			local h = fall * fall * 0.7
			local spin = seed * 47 % 360
			p.petal = CF(sin(age * 9 + seed) * 0.12 * fall, h, 0) * A(sin(age * 7) * 50 * fall, spin + age * 200 * fall, cos(age * 6) * 40 * fall)
		end,
	},
}
