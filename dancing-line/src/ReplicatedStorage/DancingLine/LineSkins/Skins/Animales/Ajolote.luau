--!nonstrict
-- Ajolote (estilo vóxel): ajolote rosado de bloques con branquias plumosas
-- que ondean, carita sonriente y cola con aleta. Avanza ondulando como si
-- nadara y deja burbujas que suben.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local grid, stamp = Builder.grid, Builder.stamp
local sin, cos, abs, clamp, exp = math.sin, math.cos, math.abs, math.clamp, math.exp

local PX = 0.04

local PAL = {
	P = "#ffa6c9", p = "#f08ab4", L = "#ffd1e3", M = "#e0457f", m = "#ff6fa3", K = "#2a1a24", k = "#b0507a",
	W = "#ffffff", F = { "#ffc4dc", "Glass" }, B = { "#bff0ff", "Glass" },
}

local function skin(w, h, seed)
	local rows = grid(w, h, "P")
	for y = 1, h do
		for x = 1, w do
			if bit32.bxor(x * 73856093, y * 19349663, seed * 83492791) % 13 == 0 then
				Builder.setPx(rows, x, y, "p")
			end
		end
	end
	return rows
end

return {
	id = "ajolote",
	name = "Ajolote",
	theme = "Animales",
	rarity = "Épica",
	description = "Un ajolote rosado de branquias plumosas que avanza ondulando y deja burbujas.",
	line = { color = "#ff8fbf", material = "SmoothPlastic" },
	estela = { color = { "#bff0ff", "#ffa6c9" }, width = 0.55, life = 1.0 },

	build = function(b)
		local bodyY = -0.5 + 2 * PX + 2.5 * PX
		b:bone("body", "root", V(0, bodyY, 0.05))
		b:bone("head", "body", V(0, 0.5 * PX, -7.5 * PX))
		b:bone("eyes", "head", V(0, 0.5 * PX, -3 * PX))
		b:bone("gillL", "head", V(-4.5 * PX, 1 * PX, 1 * PX))
		b:bone("gillR", "head", V(4.5 * PX, 1 * PX, 1 * PX))
		b:bone("tail1", "body", V(0, 0, 6 * PX))
		b:bone("tail2", "tail1", V(0, 0, 5 * PX))
		b:bone("legFL", "body", V(-3 * PX, -1.5 * PX, -4 * PX))
		b:bone("legFR", "body", V(3 * PX, -1.5 * PX, -4 * PX))
		b:bone("legBL", "body", V(-3 * PX, -1.5 * PX, 4 * PX))
		b:bone("legBR", "body", V(3 * PX, -1.5 * PX, 4 * PX))

		-- cuerpo
		b:pixelBox("body", V(0, 0, 0), V(6, 5, 12), PX, PAL, "P", {
			left = (function()
				local r = skin(12, 5, 1)
				r[5] = string.rep("L", 12)
				return r
			end)(),
			top = skin(6, 12, 2), bottom = grid(6, 12, "L"),
		})
		-- aleta dorsal
		b:pixelBox("body", V(0, 3 * PX, 1 * PX), V(1, 1, 9), PX, PAL, "F")

		-- cabeza ancha y plana
		b:pixelBox("head", V(0, 0, 0), V(9, 5, 6), PX, PAL, "P", {
			front = {
				"PPPPPPPPP",
				"PPPPPPPPP",
				"PPPPPPPPP",
				"PmPkkkPmP",
				"LLLLLLLLL",
			},
			left = skin(6, 5, 3), top = skin(9, 6, 4), bottom = grid(9, 6, "L"),
		})
		-- ojitos (hueso para parpadear)
		for _, sx in ipairs({ -1, 1 }) do
			b:pixelBox("eyes", V(sx * 3 * PX, 0, -0.1 * PX), V(1, 1, 0.3), PX, PAL, "K")
			b:pixelBox("eyes", V(sx * 3 * PX + 0.25 * PX, 0.25 * PX, -0.3 * PX), V(0.4, 0.4, 0.1), PX, PAL, "W")
		end
		-- branquias: tres ramas plumosas por lado
		for _, sx in ipairs({ -1, 1 }) do
			local g = sx < 0 and "gillL" or "gillR"
			for k = -1, 1 do
				local cf = CF(0, k * 1.6 * PX, 0) * A(0, 0, sx * k * -28)
				b:box(g, V(4 * PX, 0.9 * PX, 0.9 * PX), cf * CF(sx * 2 * PX, 0, 0), "#e0457f", "SmoothPlastic")
				for f = 0, 2 do
					b:box(g, V(0.7 * PX, 0.7 * PX, 1.6 * PX), cf * CF(sx * (1 + f * 1.2) * PX, 0.6 * PX, 0.3 * PX), "#ff6fa3", "SmoothPlastic")
				end
				b:box(g, V(1 * PX, 1 * PX, 1 * PX), cf * CF(sx * 4.2 * PX, 0, 0), "#ff6fa3", "SmoothPlastic")
			end
		end
		-- cola con aleta
		b:pixelBox("tail1", V(0, 0, 2.5 * PX), V(4, 4, 5), PX, PAL, "P", { left = skin(5, 4, 5), top = skin(4, 5, 6) })
		b:pixelBox("tail1", V(0, 2.5 * PX, 2.5 * PX), V(0.8, 1.5, 5), PX, PAL, "F")
		b:pixelBox("tail1", V(0, -2.5 * PX, 2.5 * PX), V(0.8, 1, 5), PX, PAL, "F")
		b:pixelBox("tail2", V(0, 0, 2.5 * PX), V(2, 3, 5), PX, PAL, "P", { left = skin(5, 3, 7) })
		b:pixelBox("tail2", V(0, 0, 2.5 * PX), V(0.8, 6, 5.5), PX, PAL, "F")
		-- patitas con deditos
		for _, n in ipairs({ "legFL", "legFR", "legBL", "legBR" }) do
			local sx = n:sub(5, 5) == "L" and -1 or 1
			b:pixelBox(n, V(sx * 1 * PX, -1 * PX, 0), V(2, 2, 2), PX, PAL, "P")
			b:pixelBox(n, V(sx * 1.5 * PX, -1.75 * PX, -1 * PX), V(2.5, 0.5, 2), PX, PAL, "L", { top = { "L.L", "LLL" } })
		end

		b:collect("bubbles", function()
			b:emitter("head", CF(0, 2 * PX, -2 * PX), "bubble", {
				Rate = 3, Color = "#bff0ff", Size = { 0.06, 0.12 }, Speed = { 0.3, 0.6 }, Acceleration = { 0, 0.8, 0 }, LightEmission = 0.3,
			})
		end)
		b:collect("splash", function()
			b:emitter("root", CF(0, -0.45, 0), "bubble", { Rate = 0, Color = "#bff0ff", Speed = { 0.6, 1.4 }, SpreadAngle = { 60, 60 }, Size = { 0.08, 0.04 } })
		end)
	end,

	init = function(fx, s)
		s.step = 0
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		local ph = s.dist / 1.2 * math.pi * 2 + t * 2 * (1 - m)
		local air = clamp(s.airT * 5, 0, 1)
		-- ondulación lateral, como nadando
		local wave = sin(ph)
		p.body = CF(0, abs(sin(ph)) * 0.015 * m, 0) * A(-air * 10, wave * 10 * m + sin(t * 1.2) * 4 * (1 - m), -s.lean * 14)
		p.head = A(sin(t * 1.5) * 3, -wave * 14 * m + s.lean * 15 + sin(t * 0.7) * 10 * (1 - m), sin(t * 1.1) * 3)
		p.tail1 = A(0, -sin(ph - 0.8) * 22 * m - sin(t * 2) * 10 * (1 - m), 0)
		p.tail2 = A(0, -sin(ph - 1.6) * 28 * m - sin(t * 2 - 0.6) * 14 * (1 - m), 0)
		local gw = sin(t * 4) * 12
		p.gillL = A(0, gw - 10 * m, -gw * 0.5)
		p.gillR = A(0, -gw + 10 * m, gw * 0.5)
		local amp = 45 * m * (1 - air)
		p.legFL = A(sin(ph) * amp, 0, 0)
		p.legBR = A(sin(ph) * amp, 0, 0)
		p.legFR = A(-sin(ph) * amp, 0, 0)
		p.legBL = A(-sin(ph) * amp, 0, 0)
		local blink = (t % 3.2) < 0.12 and 0.15 or 1
		fx:stretch("eyes", V(1, blink, 1))
		local land = exp(-s.landT * 9)
		fx:stretch("body", V(1 + land * 0.1, 1 - land * 0.12, 1))
		local step = math.floor(ph / math.pi)
		if m > 0.3 and step ~= s.step then
			s.step = step
			fx:emit("splash", 2)
		end
	end,

	onLand = function(fx)
		fx:emit("splash", 14)
	end,

	decor = {
		every = 0.9,
		life = 2.6,
		variants = 3,
		max = 24,
		build = function(b, v)
			b:bone("bb", "root", V(({ -0.25, 0.22, 0 })[v], 0.55, 0.1))
			local p = 0.035
			b:pixelBox("bb", V(0, 0, 0), V(2, 2, 2), p, PAL, "B")
			b:pixelBox("bb", V(-0.5 * p, 0.5 * p, -1.05 * p), V(0.6, 0.6, 0.1), p, { W = { "#ffffff", "Neon" } }, "W")
			if v ~= 3 then
				b:pixelBox("bb", V(1.8 * p, 1.6 * p, 0.4 * p), V(1, 1, 1), p, PAL, "B")
			end
		end,
		animate = function(p, age, seed, fx)
			p.bb = CF(math.sin(age * 5 + seed) * 0.05, age * 0.4, 0)
			local g = clamp(age / 0.2, 0, 1)
			fx:stretch("bb", V(g, g, g))
		end,
	},
}
