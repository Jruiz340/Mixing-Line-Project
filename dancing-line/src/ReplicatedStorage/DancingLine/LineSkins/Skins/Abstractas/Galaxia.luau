--!nonstrict
-- Galaxia Espiral: una galaxia en miniatura con núcleo brillante, brazos en
-- espiral de estrellas de colores, nubes de polvo y un planeta con anillos.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local sin, cos, clamp, exp = math.sin, math.cos, math.clamp, math.exp

local CORE = "#fff3c4"
local INNER = Color3.fromRGB(255, 214, 140)
local MID = Color3.fromRGB(255, 120, 200)
local OUTER = Color3.fromRGB(110, 140, 255)

local function armColor(k)
	if k < 0.5 then
		return INNER:Lerp(MID, k / 0.5)
	end
	return MID:Lerp(OUTER, (k - 0.5) / 0.5)
end

return {
	id = "galaxia_espiral",
	name = "Galaxia Espiral",
	theme = "Abstractas",
	rarity = "Legendaria",
	description = "Una galaxia en miniatura con brazos de estrellas, polvo cósmico y un planeta con anillos.",
	line = { color = "#5b3cc4", material = "Neon" },

	build = function(b)
		b:bone("tilt", "root", CF(0, 0.12, 0) * A(-28, 0, 12))
		b:bone("disc", "tilt", CF())
		b:bone("planetOrbit", "tilt", CF())
		b:bone("planet", "planetOrbit", V(0.68, 0.06, 0))

		-- núcleo
		b:collect("core", function()
			b:ball("disc", 0.2, V(), CORE, "Neon")
			b:ellipsoid("disc", V(0.3, 0.14, 0.3), CF(), "#ffd88a", "Neon", 0.5)
			b:ellipsoid("disc", V(0.46, 0.06, 0.46), CF(), "#ffb0e0", "Neon", 0.85)
		end)
		-- brazos en espiral logarítmica
		for arm = 0, 1 do
			local n = 26
			local prev
			for i = 0, n - 1 do
				local k = i / (n - 1)
				local th = k * math.pi * 2.1 + arm * math.pi
				local r = 0.1 * exp(k * 1.75)
				local p = V(math.cos(th) * r, (k * 0.7 % 0.1 - 0.05) * 0.3, math.sin(th) * r)
				local c = armColor(k)
				local size = 0.1 - k * 0.05
				b:ball("disc", size, p, c, "Neon", k * 0.3)
				if prev then
					b:rod("disc", prev, p, size * 1.1, c, "Neon", 0.6 + k * 0.3)
				end
				prev = p
				-- estrellas acompañantes alrededor del brazo
				if i % 2 == 0 then
					local off = V(math.cos(th + 1.7), 0, math.sin(th + 1.7)) * (0.04 + k * 0.05)
					b:ball("disc", size * 0.45, p + off, "#ffffff", "Neon", 0.1)
				end
				-- nubes de polvo oscuras por dentro del brazo
				if i % 4 == 1 and k > 0.15 then
					local inward = V(math.cos(th - 0.5), 0, math.sin(th - 0.5)) * (r * 0.85)
					b:ellipsoid("disc", V(0.12, 0.02, 0.06) * (1 + k), CF(inward) * A(0, -math.deg(th), 0), "#2a1a40", "SmoothPlastic", 0.45)
				end
			end
		end
		-- estrellas sueltas del halo
		for i = 0, 17 do
			local a = i * 2.39996
			local r = 0.18 + (i % 7) * 0.065
			b:ball("disc", 0.025 + (i % 3) * 0.01, V(math.cos(a) * r, ((i % 5) - 2) * 0.025, math.sin(a) * r), i % 3 == 0 and "#bcd0ff" or "#ffffff", "Neon")
		end
		-- disco tenue
		b:disc("disc", V(), V(0, 1, 0), 1.1, 0.01, "#3b2a7a", "Glass", 0.85)

		-- planeta con anillos
		b:ball("planet", 0.13, V(), "#e0925a", "SmoothPlastic")
		b:ellipsoid("planet", V(0.132, 0.03, 0.132), CF(0, 0.02, 0), "#c46e3a", "SmoothPlastic")
		b:ellipsoid("planet", V(0.132, 0.025, 0.132), CF(0, -0.025, 0), "#f2b98a", "SmoothPlastic")
		b:ring("planet", CF() * A(20, 0, 15), 0.1, 0.015, 18, "#f4e2b8", "SmoothPlastic", 0.2)
		b:ring("planet", CF() * A(20, 0, 15), 0.125, 0.01, 18, "#d9c08a", "SmoothPlastic", 0.35)

		b:collect("light", function()
			b:light("disc", V(0, 0.1, 0), "#ffc8f0", 10, 2)
		end)
		b:emitter("disc", CF(), "sparkle", {
			Rate = 10, Color = { "#ffffff", "#a8b8ff", "#ffb0e0" }, Speed = { 0.05, 0.2 }, Size = { 0.12, 0 },
			Shape = Enum.ParticleEmitterShape.Disc, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, LockedToPart = true,
		})
		b:collect("nova", function()
			b:emitter("disc", CF(), "burst", { Color = { CORE, "#ffb0e0", "#8fa8ff" } })
		end)
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		p.tilt = CF(0, sin(t * 1.4) * 0.04, 0) * A(sin(t * 0.6) * 5 - 6 * m, 0, -s.lean * 20 + sin(t * 0.8) * 4)
		p.disc = A(0, -t * 40 - s.dist * 10, 0)
		p.planetOrbit = A(0, t * 70, 0)
		p.planet = A(0, t * 120, 0)
		local pulse = 0.5 + 0.5 * sin(t * 2.5)
		fx:stretch("disc", V(1, 1 + pulse * 0.4, 1))
		fx:light("light", 1.4 + pulse)
	end,

	onTurn = function(fx)
		fx:emit("nova", 16)
	end,

	decor = {
		every = 0.7,
		life = 2,
		variants = 3,
		max = 30,
		build = function(b, v)
			b:bone("st", "root", V(({ -0.3, 0.3, 0.05 })[v], 0.56, 0))
			local col = ({ "#ffffff", "#ffd88a", "#a8b8ff" })[v]
			b:ball("st", 0.05, V(), col, "Neon")
			b:rod("st", V(-0.1, 0, 0), V(0.1, 0, 0), 0.015, col, "Neon", 0.2)
			b:rod("st", V(0, -0.1, 0), V(0, 0.1, 0), 0.015, col, "Neon", 0.2)
			b:rod("st", V(-0.05, -0.05, 0), V(0.05, 0.05, 0), 0.01, col, "Neon", 0.4)
			b:rod("st", V(-0.05, 0.05, 0), V(0.05, -0.05, 0), 0.01, col, "Neon", 0.4)
		end,
		animate = function(p, age, seed, fx)
			local tw = 0.6 + 0.4 * sin(age * 12 + seed)
			local g = clamp(age / 0.15, 0, 1) * tw
			fx:stretch("st", V(g, g, g))
			p.st = A(0, age * 90, 0)
		end,
	},
}
