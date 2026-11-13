--!nonstrict
-- Colibrí Esmeralda: colibrí iridiscente que vuela suspendido sobre la línea
-- batiendo las alas a toda velocidad. Va dejando florecitas por el camino.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local sin, cos, abs, clamp = math.sin, math.cos, math.abs, math.clamp

local GREEN = "#17a873"
local GREEN_L = "#3fe0a6"
local BELLY = "#d9efd2"
local RUBY = "#e3234f"
local RUBY_L = "#ff6a8c"
local DARK = "#1a2a26"
local WING = "#4f6f73"

local function wing(b, bone, sx)
	-- plumas primarias (largas) y secundarias (cortas) en abanico
	local root = V(0, 0, 0)
	for i = 0, 6 do
		local a = math.rad(-8 + i * 13)
		local len = 0.48 - i * 0.045
		local dir = V(sx * math.cos(a), 0.0, math.sin(a))
		local tip = root + dir * len + V(0, 0.02 - i * 0.004, 0)
		local side = V(-dir.Z, 0, dir.X) * sx
		local w = 0.045
		local col = i < 3 and WING or Builder.shade(GREEN, -0.2)
		b:tri(bone, root + side * w * 0.4, tip, root - side * w * 0.6 + dir * 0.06, col, "SmoothPlastic", 0.05, 0.012)
		b:tri(bone, root + side * w * 0.4, root + dir * (len * 0.7) + side * w, tip, Builder.shade(col, 0.1), "SmoothPlastic", 0.05, 0.012)
	end
	-- cubiertas (plumas de arriba, verdes)
	for i = 0, 3 do
		local a = math.rad(5 + i * 16)
		local dir = V(sx * math.cos(a), 0, math.sin(a))
		b:tri(bone, V(0, 0.012, 0), dir * 0.2 + V(0, 0.012, 0), dir * 0.1 + V(0, 0.012, 0.06), GREEN_L, "Foil", 0, 0.015)
	end
	b:ellipsoid(bone, V(0.14, 0.04, 0.1), CF(sx * 0.05, 0.01, 0.02), GREEN, "Foil")
	-- "borrón" de movimiento: da sensación de aleteo ultrarrápido
	b:collect("blur", function()
		b:ellipsoid(bone, V(0.62, 0.012, 0.36), CF(sx * 0.27, 0, 0.12), "#cfe7ea", "Glass", 0.82)
	end)
end

return {
	id = "colibri_esmeralda",
	name = "Colibrí Esmeralda",
	theme = "Animales",
	rarity = "Épica",
	description = "Un colibrí iridiscente que flota sobre la línea y siembra florecitas a su paso.",
	line = { color = "#2fbf8f", material = "SmoothPlastic" },

	build = function(b)
		b:bone("body", "root", CF(0, 0.32, 0.02) * A(-28, 0, 0))
		b:bone("head", "body", CF(0, 0.12, -0.13) * A(25, 0, 0))
		b:bone("wingL", "body", V(-0.07, 0.07, -0.04))
		b:bone("wingR", "body", V(0.07, 0.07, -0.04))
		b:bone("tail", "body", V(0, -0.08, 0.17))
		b:bone("feet", "body", V(0, -0.1, -0.02))

		-- cuerpo
		b:ellipsoid("body", V(0.2, 0.22, 0.38), CF(0, 0, 0), GREEN, "Foil")
		b:ellipsoid("body", V(0.16, 0.1, 0.3), CF(0, 0.08, 0.01), GREEN_L, "Foil")
		b:ellipsoid("body", V(0.15, 0.13, 0.28), CF(0, -0.06, 0.0), BELLY, "SmoothPlastic")
		-- gorguera rubí (garganta)
		b:ellipsoid("body", V(0.15, 0.12, 0.12), CF(0, 0.02, -0.17), RUBY, "Foil")
		for i = -1, 1 do
			b:tri("body", V(i * 0.04, 0.0, -0.2), V(i * 0.05 - 0.02, -0.09, -0.14), V(i * 0.05 + 0.02, -0.09, -0.14), RUBY_L, "Foil", 0, 0.015)
		end
		-- patitas recogidas
		for _, x in ipairs({ -0.04, 0.04 }) do
			b:rod("feet", V(x, 0, 0), V(x, -0.05, 0.03), 0.015, DARK)
			for k = -1, 1 do
				b:rod("feet", V(x, -0.05, 0.03), V(x + k * 0.012, -0.065, 0.0), 0.008, DARK)
			end
		end

		-- cabeza
		b:ball("head", 0.17, V(0, 0, 0), Builder.shade(GREEN, -0.1), "Foil")
		b:ellipsoid("head", V(0.12, 0.06, 0.12), CF(0, 0.06, 0.01), GREEN_L, "Foil")
		b:eye("head", V(-0.06, 0.02, -0.04), 0.05, { iris = "#111", look = V(-0.8, 0.1, -0.6) })
		b:eye("head", V(0.06, 0.02, -0.04), 0.05, { iris = "#111", look = V(0.8, 0.1, -0.6) })
		-- manchita blanca detrás del ojo
		b:ball("head", 0.025, V(-0.075, 0.015, 0.0), "#ffffff", "SmoothPlastic")
		b:ball("head", 0.025, V(0.075, 0.015, 0.0), "#ffffff", "SmoothPlastic")
		-- pico largo
		b:taper("head", V(0, -0.005, -0.07), V(0, -0.03, -0.4), 0.035, 0.01, 6, DARK, "SmoothPlastic")

		-- alas
		wing(b, "wingL", -1)
		wing(b, "wingR", 1)

		-- cola en horquilla
		for i = -2, 2 do
			local a = math.rad(i * 14)
			local len = 0.2 + abs(i) * 0.03
			local dir = V(math.sin(a), -0.15, math.cos(a))
			local tip = dir * len
			local side = V(dir.Z, 0, -dir.X) * 0.03
			b:tri("tail", side, tip, -side, i == 0 and GREEN or DARK, "SmoothPlastic", 0, 0.012)
			b:tri("tail", tip + side * 0.8 - dir * 0.04, tip, tip - side * 0.8 - dir * 0.04, "#f3f3f3", "SmoothPlastic", 0, 0.013)
		end

		b:collect("glitter", function()
			b:emitter("body", CF(0, 0, 0.1), "sparkle", { Rate = 6, Color = { GREEN_L, RUBY_L }, Size = { 0.08, 0.05, 0 }, Speed = { 0.1, 0.4 } })
		end)
		b:ribbon("tail", CF(0, 0, 0.15) * A(0, 0, 90), 0.05, {
			Lifetime = 0.35, Color = { GREEN_L, RUBY_L }, Transparency = { 0.3, 1 }, LightEmission = 0.8,
		})
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		local f = t * 52
		local hover = sin(t * 3.2) * 0.04
		local dart = sin(t * 0.9) * sin(t * 2.3)
		p.body = CF(0, hover, 0) * A(-12 * m + sin(t * 1.3) * 4, dart * 10 - s.lean * 15, -s.lean * 30 + sin(t * 1.9) * 4)
		p.head = A(sin(t * 2.1) * 6, dart * 18 + s.lean * 20, 0)
		p.tail = A(sin(t * 4) * 8 + 10 * m, sin(t * 2.7) * 6, 0)
		-- aleteo en forma de ocho
		local up = sin(f) * 70
		local sweep = cos(f) * 30
		p.wingL = A(sweep * 0.3, -sweep, -up)
		p.wingR = A(sweep * 0.3, sweep, up)
		fx:alpha("blur", 0.8 + 0.08 * sin(t * 37))
	end,

	decor = {
		every = 1.2,
		life = 3.2,
		variants = 3,
		max = 30,
		build = function(b, v)
			local cols = { "#ff7aa8", "#ffd23f", "#b48cff" }
			local x = ({ -0.22, 0.2, -0.05 })[v]
			b:bone("flower", "root", CF(x, 0.51, 0) * Builder.A(0, v * 33, 0))
			for i = 0, 4 do
				local a = math.rad(i * 72)
				b:ellipsoid("flower", V(0.07, 0.02, 0.12), CF(math.cos(a) * 0.06, 0, math.sin(a) * 0.06) * Builder.A(0, -math.deg(a) + 90, 0), cols[v], "SmoothPlastic")
			end
			b:ball("flower", 0.05, V(0, 0.01, 0), "#fff4b0", "Neon")
			b:tri("flower", V(0, 0, 0.04), V(0.03, 0, 0.16), V(-0.03, 0, 0.14), "#4fae5a", "SmoothPlastic", 0, 0.01)
		end,
		animate = function(p, age, seed, fx)
			local g = clamp(age / 0.25, 0, 1)
			local pop = g < 1 and (1 + sin(g * math.pi) * 0.3) * g or 1
			fx:stretch("flower", V(pop, 1, pop))
			p.flower = Builder.A(0, age * 30, 0)
		end,
	},
}
