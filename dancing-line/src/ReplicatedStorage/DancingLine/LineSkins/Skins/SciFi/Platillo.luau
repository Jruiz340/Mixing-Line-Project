--!nonstrict
-- Platillo Volador: un OVNI retro de casco cromado con luces que giran en
-- secuencia, cúpula de cristal con su piloto alienígena y rayo tractor.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local sin, cos, clamp = math.sin, math.cos, math.clamp

local HULL = "#c3ccd6"
local HULL_D = "#8a96a3"
local RIM = "#4b5563"
local BEAM = "#7cff6b"
local ALIEN = "#8be36b"
local LIGHTS = 12

return {
	id = "platillo_volador",
	name = "Platillo Volador",
	theme = "Sci-Fi",
	rarity = "Épica",
	description = "Un OVNI retro con luces en secuencia, piloto alienígena y rayo tractor.",
	line = { color = "#7cff6b", material = "Neon" },

	build = function(b)
		b:bone("ship", "root", V(0, 0.12, 0))
		b:bone("hull", "ship", CF())
		b:bone("cabin", "ship", CF())
		b:bone("alien", "cabin", V(0, 0.2, 0.02))
		b:bone("eyes", "alien", V(0, 0.1, -0.08))
		b:bone("beam", "ship", V(0, -0.1, 0))

		-- casco inferior y superior
		b:ellipsoid("hull", V(1.12, 0.2, 1.12), CF(0, -0.02, 0), HULL, "Metal")
		b:ellipsoid("hull", V(0.84, 0.2, 0.84), CF(0, 0.05, 0), "#d9e0e8", "Metal")
		b:ellipsoid("hull", V(0.5, 0.12, 0.5), CF(0, -0.09, 0), HULL_D, "Metal")
		-- borde y líneas de paneles
		b:ring("hull", CF(0, -0.02, 0), 0.54, 0.05, 32, RIM, "Metal")
		b:ring("hull", CF(0, 0.07, 0), 0.38, 0.015, 24, HULL_D, "Metal")
		b:ring("hull", CF(0, -0.08, 0), 0.4, 0.015, 24, HULL_D, "Metal")
		for i = 0, 7 do
			local a = math.rad(i * 45)
			local d = V(math.cos(a), 0, math.sin(a))
			b:rod("hull", d * 0.22 + V(0, 0.12, 0), d * 0.42 + V(0, 0.05, 0), 0.012, HULL_D, "Metal")
			b:ball("hull", 0.03, d * 0.46 + V(0, 0.035, 0), "#e8edf2", "Metal")
		end
		-- luces del borde (secuencia)
		for i = 1, LIGHTS do
			local a = math.rad((i - 1) * 360 / LIGHTS)
			b:collect("l" .. i, function()
				b:ball("hull", 0.07, V(math.cos(a) * 0.56, -0.02, math.sin(a) * 0.56), "#ffe066", "Neon")
			end)
		end
		-- tren de aterrizaje (patitas)
		for i = 0, 2 do
			local a = math.rad(i * 120 + 30)
			local d = V(math.cos(a), 0, math.sin(a))
			b:rod("hull", d * 0.2 + V(0, -0.1, 0), d * 0.28 + V(0, -0.2, 0), 0.03, HULL_D, "Metal")
			b:disc("hull", d * 0.28 + V(0, -0.21, 0), V(0, -1, 0), 0.07, 0.02, RIM, "Metal")
		end
		-- emisor del rayo
		b:disc("hull", V(0, -0.14, 0), V(0, -1, 0), 0.22, 0.03, "#2a3038", "Metal")
		b:collect("emitterRing", function()
			b:ring("hull", CF(0, -0.15, 0), 0.09, 0.025, 14, BEAM, "Neon")
		end)

		-- cabina
		b:ring("cabin", CF(0, 0.13, 0), 0.21, 0.04, 22, "#9aa6b2", "Metal")
		b:ball("cabin", 0.44, V(0, 0.18, 0), "#bff4ff", "Glass", 0.55)
		b:ball("cabin", 0.06, V(-0.08, 0.34, -0.12), "#ffffff", "Neon", 0.3)
		-- panel de control
		b:box("cabin", V(0.22, 0.05, 0.08), CF(0, 0.17, -0.12) * A(-25, 0, 0), "#3a4250", "Metal")
		for k = -2, 2 do
			b:ball("cabin", 0.022, V(k * 0.04, 0.2, -0.13), ({ "#ff4d4d", "#ffe066", "#4dff88", "#4dc3ff", "#ff4dff" })[k + 3], "Neon")
		end
		-- alienígena
		b:ellipsoid("alien", V(0.08, 0.1, 0.08), CF(0, -0.02, 0), ALIEN, "SmoothPlastic")
		b:ellipsoid("alien", V(0.17, 0.15, 0.15), CF(0, 0.09, 0), ALIEN, "SmoothPlastic")
		b:ellipsoid("eyes", V(0.06, 0.035, 0.03), CF(-0.04, 0, 0) * A(0, 0, -20), "#101418", "SmoothPlastic")
		b:ellipsoid("eyes", V(0.06, 0.035, 0.03), CF(0.04, 0, 0) * A(0, 0, 20), "#101418", "SmoothPlastic")
		b:ball("eyes", 0.012, V(-0.05, 0.008, -0.015), "#ffffff", "Neon")
		b:ball("eyes", 0.012, V(0.03, 0.008, -0.015), "#ffffff", "Neon")
		b:rod("alien", V(0, 0.05, -0.075), V(0, 0.04, -0.075), 0.01, "#2a5a20")
		for _, sx in ipairs({ -1, 1 }) do
			b:rod("alien", V(sx * 0.04, 0.15, 0), V(sx * 0.07, 0.24, 0.02), 0.012, ALIEN)
			b:ball("alien", 0.03, V(sx * 0.07, 0.24, 0.02), "#ff66cc", "Neon")
			b:capsule("alien", V(sx * 0.04, -0.02, 0), V(sx * 0.07, -0.02, -0.07), 0.025, ALIEN)
		end

		-- rayo tractor
		b:collect("beam", function()
			b:cone("beam", V(0, -0.42, 0), V(0, -0.02, 0), 0.34, 14, BEAM, "Neon", 0.82, false)
			b:ring("beam", CF(0, -0.41, 0), 0.32, 0.02, 24, BEAM, "Neon", 0.4)
		end)
		b:collect("beamFx", function()
			b:emitter("beam", CF(0, -0.4, 0), "sparkle", {
				Rate = 14, Color = { BEAM, "#ffffff" }, Speed = { 0.4, 0.8 }, SpreadAngle = { 8, 8 }, Size = { 0.1, 0.05 },
				Shape = Enum.ParticleEmitterShape.Disc, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
			})
		end)
		b:collect("glow", function()
			b:light("beam", V(0, -0.3, 0), BEAM, 8, 1.5)
		end)
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		p.ship = CF(0, sin(t * 2.3) * 0.05, 0) * A(-10 * m + sin(t * 1.7) * 4, 0, -s.lean * 25 + sin(t * 1.3) * 5)
		p.hull = A(0, t * 90 + s.dist * 20, 0)
		p.alien = A(sin(t * 1.4) * 6, sin(t * 0.9) * 25 + s.lean * 30, sin(t * 2.2) * 6)
		p.beam = A(0, -t * 40, 0)
		-- persecución de luces
		local head = (t * 14) % LIGHTS
		for i = 1, LIGHTS do
			local d = (head - (i - 1)) % LIGHTS
			fx:alpha("l" .. i, clamp(d / 6, 0, 0.75))
		end
		local pulse = 0.5 + 0.5 * sin(t * 5)
		fx:alpha("beam", 0.78 + 0.12 * pulse)
		fx:stretch("beam", V(1 + pulse * 0.06, 1, 1 + pulse * 0.06))
		local blink = (t % 2.6) < 0.12 and 0.15 or 1
		fx:stretch("eyes", V(1, blink, 1))
	end,

	decor = {
		every = 1.2,
		life = 2,
		variants = 1,
		max = 16,
		build = function(b, v)
			b:bone("r", "root", V(0, 0.51, 0))
			b:ring("r", CF(), 0.3, 0.025, 20, BEAM, "Neon", 0.2)
			b:ring("r", CF(), 0.18, 0.018, 16, BEAM, "Neon", 0.35)
		end,
		animate = function(p, age, seed, fx)
			local g = 0.4 + age * 0.7
			fx:stretch("r", V(g, 1, g))
		end,
	},
}
