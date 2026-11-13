--!nonstrict
-- Núcleo Atómico: núcleo de protones y neutrones que vibra, con tres órbitas
-- de neón y electrones que dejan estela. Deja pulsos hexagonales de energía.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local sin, cos, clamp = math.sin, math.cos, math.clamp

local PROTON = "#ff4f5e"
local NEUTRON = "#5b8cff"
local ORBIT = "#36e2ff"
local ELECTRON = "#d9fbff"
local R = 0.52

-- posiciones de un empaquetado compacto (13 nucleones)
local NUC = {
	V(0, 0, 0), V(0.1, 0.03, 0.03), V(-0.1, 0.02, -0.03), V(0.03, 0.1, -0.03), V(-0.03, -0.1, 0.03),
	V(0.02, -0.02, 0.1), V(-0.02, 0.03, -0.1), V(0.08, 0.08, 0.07), V(-0.08, -0.07, -0.07),
	V(0.08, -0.08, -0.06), V(-0.07, 0.08, 0.07), V(0.06, 0.02, -0.1), V(-0.06, -0.02, 0.1),
}

return {
	id = "nucleo_atomico",
	name = "Núcleo Atómico",
	theme = "Sci-Fi",
	rarity = "Épica",
	description = "Un núcleo inestable con tres órbitas de neón y electrones que dejan estela.",
	line = { color = "#36e2ff", material = "Neon" },

	build = function(b)
		b:bone("atom", "root", V(0, 0.15, 0))
		b:bone("nucleus", "atom", CF())
		local tilts = { A(0, 0, 0), A(60, 0, 0), A(-60, 0, 0) }
		for i = 1, 3 do
			b:bone("plane" .. i, "atom", tilts[i] * A(0, 0, 20 * (i - 2)))
			b:bone("e" .. i, "plane" .. i, CF())
		end

		-- núcleo
		for i, p in ipairs(NUC) do
			local proton = i % 2 == 1
			b:ball("nucleus", 0.12, p * 1.05, proton and PROTON or NEUTRON, "SmoothPlastic")
			b:ball("nucleus", 0.035, p * 1.05 + V(-0.025, 0.03, -0.03), "#ffffff", "Neon", 0.3)
		end
		b:collect("core", function()
			b:ball("nucleus", 0.32, V(0, 0, 0), "#ffd0e0", "Neon", 0.8)
		end)
		-- campo (esfera de cristal tenue)
		b:ball("atom", 1.18, V(0, 0, 0), "#9ff0ff", "Glass", 0.9)

		-- órbitas y electrones
		for i = 1, 3 do
			b:ring("plane" .. i, CF(), R, 0.022, 36, ORBIT, "Neon", 0.25)
			-- marcas de energía en la órbita
			for k = 0, 5 do
				local a = math.rad(k * 60 + 15)
				b:ball("plane" .. i, 0.035, V(math.cos(a) * R, 0, math.sin(a) * R), "#ffffff", "Neon", 0.4)
			end
			local ep = V(R, 0, 0)
			b:ball("e" .. i, 0.1, ep, ELECTRON, "Neon")
			b:ball("e" .. i, 0.16, ep, ORBIT, "Neon", 0.7)
			b:ribbon("e" .. i, CF(ep) * A(0, 0, 90), 0.06, {
				Lifetime = 0.3, Color = { ELECTRON, ORBIT }, Transparency = { 0.1, 1 }, LightEmission = 1, WidthScale = { 1, 0.2 },
			})
		end
		b:collect("light", function()
			b:light("atom", V(0, 0, 0), ORBIT, 10, 2)
		end)
		b:collect("zap", function()
			b:emitter("atom", CF(), "sparkle", { Rate = 6, Color = { ORBIT, "#ffffff" }, Speed = { 0.6, 1.2 }, Size = { 0.12, 0 } })
		end)
		b:collect("burst", function()
			b:emitter("atom", CF(), "burst", { Color = { ORBIT, ELECTRON }, Speed = { 2, 5 } })
		end)
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		p.atom = CF(0, sin(t * 2) * 0.04, 0) * A(-6 * m, t * 15, -s.lean * 20)
		-- el núcleo vibra (inestable)
		local j = 1.5 + m
		p.nucleus = CF(sin(t * 37) * 0.006 * j, sin(t * 41) * 0.006 * j, sin(t * 43) * 0.006 * j) * A(t * 40, t * 25, 0)
		local spd = 300 + 160 * m
		for i = 1, 3 do
			p["e" .. i] = A(0, t * spd * (i % 2 == 0 and -1 or 1) + i * 120, 0)
		end
		local pulse = 0.5 + 0.5 * sin(t * 6)
		fx:stretch("nucleus", V(1, 1, 1) * (0.96 + pulse * 0.08))
		fx:alpha("core", 0.75 - pulse * 0.2)
		fx:light("light", 1.5 + pulse)
	end,

	onTurn = function(fx)
		fx:emit("burst", 12)
	end,

	decor = {
		every = 1.0,
		life = 1.6,
		variants = 1,
		max = 16,
		build = function(b, v)
			b:bone("hex", "root", V(0, 0.51, 0))
			local pts = {}
			for k = 0, 5 do
				local a = math.rad(k * 60 + 30)
				pts[k + 1] = V(math.cos(a) * 0.3, 0, math.sin(a) * 0.3)
			end
			for k = 1, 6 do
				b:rod("hex", pts[k], pts[k % 6 + 1], 0.025, ORBIT, "Neon", 0.15)
				b:ball("hex", 0.05, pts[k], "#ffffff", "Neon", 0.2)
			end
		end,
		animate = function(p, age, seed, fx)
			local g = 0.5 + age * 0.8
			fx:stretch("hex", V(g, 1, g))
		end,
	},
}
