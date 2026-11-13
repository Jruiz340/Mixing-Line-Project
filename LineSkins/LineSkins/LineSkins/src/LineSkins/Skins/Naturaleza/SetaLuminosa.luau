--!nonstrict
-- Seta Luminosa (estilo vóxel): un hongo saltarín de bloques con sombrero
-- escalonado, manchas que brillan, láminas pixeladas y una setita en la cabeza.
-- Suelta esporas de luz y hace brotar setitas brillantes en el suelo.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local grid, stamp = Builder.grid, Builder.stamp
local sin, cos, clamp, abs = math.sin, math.cos, math.clamp, math.abs

local PX = 0.045
local STRIDE = 0.9

local PAL = {
	S = "#efe6d2", s = "#d9cdb3", f = "#cbbd9f", K = "#22183d", W = "#ffffff", P = "#ff9ec0", m = "#5a4a3a",
	C = "#3d2b78", c = "#4d389a", D = "#2c1f5a", g = "#b7a9d9", G = "#8e7fc0",
	O = { "#49f2e0", "Neon" }, Q = { "#c46bff", "Neon" }, R = "#f7f1e2", r = "#e3dac4",
}

-- manchas brillantes repartidas de forma determinista sobre una cara
local function spots(w, h, seed, density)
	local rows = grid(w, h, ".")
	for y = 1, h do
		for x = 1, w do
			local v = (x * 41 + y * 97 + seed * 13) % density
			if v == 0 then
				Builder.setPx(rows, x, y, ((x + y + seed) % 4 == 0) and "Q" or "O")
			end
		end
	end
	return rows
end

-- láminas bajo el sombrero: anillos concéntricos
local function gills(n)
	local rows = grid(n, n, "g")
	local c = (n + 1) / 2
	for y = 1, n do
		for x = 1, n do
			local dx, dy = x - c, y - c
			local r = math.sqrt(dx * dx + dy * dy)
			if r < 2.2 then
				Builder.setPx(rows, x, y, "s")
			elseif math.floor(math.atan2(dy, dx) / (math.pi / 8)) % 2 == 0 then
				Builder.setPx(rows, x, y, "G")
			end
		end
	end
	return rows
end

return {
	id = "seta_luminosa",
	name = "Seta Luminosa",
	theme = "Naturaleza",
	rarity = "Épica",
	description = "Un hongo de bloques saltarín con manchas que brillan y esporas de luz. Hace brotar setitas en el camino.",
	line = { color = "#2a4d5c", material = "SmoothPlastic" },
	estela = { color = { "#49f2e0", "#2a4d5c" }, width = 0.55, life = 1.0, glow = true },

	build = function(b)
		b:bone("stem", "root", V(0, -0.5, 0))
		b:bone("cap", "stem", V(0, 9 * PX, 0))
		b:bone("eyes", "stem", V(0, 6.5 * PX, -3 * PX))
		b:bone("armL", "stem", V(-3 * PX, 5 * PX, 0))
		b:bone("armR", "stem", V(3 * PX, 5 * PX, 0))
		b:bone("footL", "stem", V(-1.5 * PX, 0, 0))
		b:bone("footR", "stem", V(1.5 * PX, 0, 0))
		b:bone("sprout", "cap", V(2 * PX, 7 * PX, 1 * PX))

		-- pies
		b:pixelBox("footL", V(0, 0.5 * PX, -0.5 * PX), V(2, 1, 3), PX, PAL, "f")
		b:pixelBox("footR", V(0, 0.5 * PX, -0.5 * PX), V(2, 1, 3), PX, PAL, "f")
		-- tallo con carita
		b:pixelBox("stem", V(0, 5 * PX, 0), V(6, 8, 6), PX, PAL, "S", {
			front = {
				"SSSSSS",
				"SSSSSS",
				"SSSSSS",
				"SSSSSS",
				"PSSSSP",
				"SSmmSS",
				"SSSSSS",
				"ssssss",
			},
			left = { "SSSSSS", "SsSSSS", "SSSSsS", "SSSSSS", "SSsSSS", "SSSSSS", "SSSSSS", "ssssss" },
			back = { "SSSSSS", "SSSsSS", "SSSSSS", "SsSSSS", "SSSSSS", "SSSSsS", "SSSSSS", "ssssss" },
		})
		-- ojos (hueso propio para parpadear)
		for _, sx in ipairs({ -1, 1 }) do
			b:pixelBox("eyes", V(sx * 1.5 * PX, 0, -0.35 * PX), V(1, 2, 0.2), PX, PAL, "K")
			b:pixelBox("eyes", V(sx * 1.5 * PX + 0.25 * PX, 0.5 * PX, -0.5 * PX), V(0.5, 0.5, 0.1), PX, PAL, "W")
		end
		-- anillo (falda) del hongo
		b:pixelBox("stem", V(0, 7.5 * PX, 0), V(8, 1, 8), PX, PAL, "R", {
			front = { "RrRrRrRr" }, left = { "rRrRrRrR" }, back = { "RrRrRrRr" },
		})
		-- bracitos
		b:pixelBox("armL", V(-0.5 * PX, -1.5 * PX, 0), V(1, 3, 1), PX, PAL, "S")
		b:pixelBox("armR", V(0.5 * PX, -1.5 * PX, 0), V(1, 3, 1), PX, PAL, "S")

		-- sombrero escalonado
		local layers = {
			{ y = 1, n = 14, h = 2 },
			{ y = 3, n = 12, h = 2 },
			{ y = 5, n = 9, h = 2 },
			{ y = 6.5, n = 5, h = 1 },
		}
		for i, L in ipairs(layers) do
			local faces = {}
			local side = grid(L.n, L.h, "C")
			side[L.h] = string.rep("D", L.n)
			if L.h > 1 then
				side[1] = string.rep("c", L.n)
			end
			faces.front, faces.left, faces.back = side, side, side
			faces.top = grid(L.n, L.n, "c")
			if i == 1 then
				faces.bottom = gills(L.n)
			end
			b:pixelBox("cap", V(0, L.y * PX, 0), V(L.n, L.h, L.n), PX, PAL, "C", faces)
		end
		-- manchas que brillan (en una referencia para hacerlas latir)
		b:collect("spots", function()
			for i, L in ipairs(layers) do
				local sideSpots = spots(L.n, L.h, i, 5)
				b:pixelFaces("cap", V(0, L.y * PX, 0), V(L.n, L.h, L.n), PX, PAL, ".", {
					front = sideSpots, back = spots(L.n, L.h, i + 7, 5), left = spots(L.n, L.h, i + 3, 5),
					top = spots(L.n, L.n, i * 5, 6),
				}, "Neon")
			end
		end)
		-- setita en la cabeza
		b:pixelBox("sprout", V(0, 1 * PX, 0), V(1, 2, 1), PX, PAL, "S")
		b:pixelBox("sprout", V(0, 2.5 * PX, 0), V(3, 1, 3), PX, PAL, "Q")

		b:collect("light", function()
			b:light("cap", V(0, 2 * PX, 0), "#49f2e0", 9, 1.6)
		end)
		b:collect("spores", function()
			b:emitter("cap", CF(0, 6 * PX, 0), "sparkle", {
				Rate = 9, Color = { "#49f2e0", "#c46bff" }, Size = { 0.09, 0.06, 0 }, Speed = { 0.2, 0.5 },
				Acceleration = { 0, 0.5, 0 }, Lifetime = { 1, 1.8 }, SpreadAngle = { 60, 60 },
			})
		end)
		b:collect("puff", function()
			b:emitter("root", CF(0, -0.45, 0), "sparkle", {
				Rate = 0, Color = { "#49f2e0", "#c46bff" }, Size = { 0.1, 0 }, Speed = { 0.8, 1.6 }, SpreadAngle = { 80, 20 },
			})
		end)
	end,

	init = function(fx, s)
		s.lastHop = 0
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		local ph = (s.dist % STRIDE) / STRIDE
		local hop = math.floor(s.dist / STRIDE)
		local h = abs(sin(ph * math.pi)) * 0.16 * m
		local squash = (1 - abs(sin(ph * math.pi))) * m
		local idle = 1 - m
		p.stem = CF(0, h, 0) * A(-5 * m, sin(t * 1.2) * 10 * idle, -s.lean * 14 + sin(ph * math.pi * 2) * 4 * m)
		p.cap = A(cos(ph * math.pi * 2) * 6 * m + sin(t * 2) * 3, 0, sin(ph * math.pi * 2) * 5 * m + s.lean * 10)
		p.sprout = A(sin(t * 6) * 15, 0, cos(t * 5) * 15)
		p.footL = CF(0, math.max(0, sin(ph * math.pi * 2)) * 0.04 * m, 0)
		p.footR = CF(0, math.max(0, -sin(ph * math.pi * 2)) * 0.04 * m, 0)
		p.armL = A(sin(ph * math.pi * 2) * 30 * m, 0, -15 - h * 150)
		p.armR = A(-sin(ph * math.pi * 2) * 30 * m, 0, 15 + h * 150)
		fx:stretch("stem", V(1 + squash * 0.06, 1 - squash * 0.12, 1 + squash * 0.06))
		local blink = (t % 3.4) < 0.12 and 0.15 or 1
		fx:stretch("eyes", V(1, blink, 1))
		local pulse = 0.5 + 0.5 * sin(t * 2.2)
		fx:alpha("spots", 0.35 - pulse * 0.35)
		fx:light("light", 1 + pulse * 1.2)
		if m > 0.2 and hop ~= s.lastHop then
			s.lastHop = hop
			fx:emit("puff", 5)
		end
	end,

	decor = {
		every = 1.1,
		life = 3.5,
		variants = 2,
		max = 24,
		build = function(b, v)
			local pal = { S = "#efe6d2", O = { "#49f2e0", "Neon" }, Q = { "#c46bff", "Neon" } }
			local col = v == 1 and "O" or "Q"
			local p = 0.035
			b:bone("m", "root", V(v == 1 and -0.27 or 0.27, 0.5, 0))
			b:pixelBox("m", V(0, 1 * p, 0), V(1, 2, 1), p, pal, "S")
			b:pixelBox("m", V(0, 2.5 * p, 0), V(3, 1, 3), p, pal, col)
			b:pixelBox("m", V(1.5 * p, 0.5 * p, 1 * p), V(1, 1, 1), p, pal, "S")
			b:pixelBox("m", V(1.5 * p, 1.5 * p, 1 * p), V(2, 1, 2), p, pal, col)
		end,
		animate = function(p, age, seed, fx)
			local g = clamp(age / 0.3, 0, 1)
			local over = g < 1 and g * (1 + sin(g * math.pi) * 0.3) or 1
			fx:stretch("m", V(over, over, over))
		end,
	},
}
