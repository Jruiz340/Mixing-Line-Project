--!nonstrict
-- Rana Saltarina (estilo vóxel): ranita de bloques con ojos saltones, boca
-- de lado a lado, manchas pixeladas y sombrero de hoja de nenúfar con flor.
-- Avanza a saltos, caza con la lengua y deja nenúfares al aterrizar.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local grid, stamp = Builder.grid, Builder.stamp
local sin, cos, abs, clamp = math.sin, math.cos, math.abs, math.clamp

local PX = 0.04
local HOP = 1.4

local PAL = {
	G = "#4cb050", g = "#2f7d3a", L = "#8fd16a", Y = "#f2e7a6", y = "#e0d48a", K = "#1d2a1a",
	P = "#f59aab", O = "#e8b923", W = "#ffffff", T = "#ff6f8e",
	N = "#3f9a46", n = "#2f7d3a", F = "#ff9ec4", f = "#ffe066", B = { "#bfe9ff", "Glass" },
}

local PAD = {
	"..NNNNN..",
	".NNnNNNN.",
	"NNNNnNNNN",
	"NNnNNnNNN",
	"....NnNNN",
	"NNnNNnNNN",
	"NNNNnNNNN",
	".NNnNNNN.",
	"..NNNNN..",
}

return {
	id = "rana_saltarina",
	name = "Rana Saltarina",
	theme = "Animales",
	rarity = "Rara",
	description = "Una ranita de bloques con sombrero de nenúfar que avanza a saltos y caza moscas con la lengua.",
	line = { color = "#4fae6f", material = "SmoothPlastic" },
	estela = { color = { "#8fd16a", "#4fae6f" }, width = 0.55, life = 0.9 },

	build = function(b)
		b:bone("body", "root", V(0, -0.5 + 0.5 * PX, 0.02))
		b:bone("eyeL", "body", V(-3 * PX, 7.5 * PX, -3 * PX))
		b:bone("eyeR", "body", V(3 * PX, 7.5 * PX, -3 * PX))
		b:bone("hat", "body", V(0, 7 * PX, 1.5 * PX))
		b:bone("tongue", "body", V(0, 3 * PX, -5.5 * PX))
		b:bone("tip", "tongue", V(0, 0, -2 * PX))
		b:bone("armL", "body", V(-3.5 * PX, 2 * PX, -3.5 * PX))
		b:bone("armR", "body", V(3.5 * PX, 2 * PX, -3.5 * PX))
		b:bone("legL", "body", V(-5 * PX, 2.5 * PX, 3 * PX))
		b:bone("legR", "body", V(5 * PX, 2.5 * PX, 3 * PX))
		b:bone("footL", "legL", V(-0.5 * PX, -1.5 * PX, -1 * PX))
		b:bone("footR", "legR", V(0.5 * PX, -1.5 * PX, -1 * PX))

		-- cuerpo/cabeza de una sola pieza (como una rana de verdad)
		local top = grid(10, 10, "G")
		for _, sp in ipairs({ { 2, 3 }, { 7, 2 }, { 4, 6 }, { 8, 6 }, { 3, 9 }, { 6, 8 }, { 9, 9 } }) do
			stamp(top, sp[1], sp[2], "gg")
			stamp(top, sp[1], sp[2] + 1, "g")
		end
		b:pixelBox("body", V(0, 3 * PX, 0), V(10, 6, 10), PX, PAL, "G", {
			front = {
				"GGGGGGGGGG",
				"GGGGGGGGGG",
				"GPGGGGGGPG",
				"KKKKKKKKKK",
				"YYYYYYYYYY",
				"YyYYYYYYyY",
			},
			left = {
				"GGGGgGGGGG",
				"GGGGGGGgGG",
				"GGgGGGGGGG",
				"KGGGGGGGGG",
				"YYYYYGGGGG",
				"YYYYYYYGGG",
			},
			back = { "GGGGGGGGGG", "GgGGGGGgGG", "GGGGgGGGGG", "GGGGGGGGGG", "GGGGGGGGGG", "LLLLLLLLLL" },
			top = top,
			bottom = grid(10, 10, "Y"),
		})
		-- fosas nasales
		b:pixelBox("body", V(-1 * PX, 5.25 * PX, -5.1 * PX), V(0.6, 0.5, 0.2), PX, PAL, "K")
		b:pixelBox("body", V(1 * PX, 5.25 * PX, -5.1 * PX), V(0.6, 0.5, 0.2), PX, PAL, "K")
		-- ojos saltones (con párpado para parpadear)
		for _, n in ipairs({ "eyeL", "eyeR" }) do
			b:pixelBox(n, V(0, 0, 0), V(3, 3, 3), PX, PAL, "G", {
				front = { "LLL", "OKO", "WOO" },
				left = { "LGG", "OGG", "GGG" },
				top = { "LLL", "GGG", "GGG" },
			})
		end
		-- sombrero de nenúfar con flor y gota
		b:pixels("hat", CFrame.fromMatrix(V(0, 0, 0), V(1, 0, 0), V(0, 0, -1)), PX, PAD, PAL, ".", 0.6 * PX)
		b:pixelBox("hat", V(-2 * PX, 1.1 * PX, 1 * PX), V(2, 1, 2), PX, PAL, "F", { top = { "Ff", "FF" } })
		b:pixelBox("hat", V(-2 * PX, 1.9 * PX, 1 * PX), V(1, 0.6, 1), PX, PAL, "f")
		b:pixelBox("hat", V(2 * PX, 1 * PX, -1 * PX), V(1, 1, 1), PX, PAL, "B")

		-- lengua
		b:collect("tongue", function()
			b:pixelBox("tongue", V(0, 0, -1 * PX), V(1.2, 0.8, 2), PX, PAL, "T")
			b:pixelBox("tip", V(0, 0, 0), V(2, 1.5, 1.5), PX, PAL, "T")
		end)

		-- bracitos con dedos
		for _, n in ipairs({ "armL", "armR" }) do
			b:pixelBox(n, V(0, -1 * PX, 0), V(2, 3, 2), PX, PAL, "G", { front = { "GG", "GG", "LL" } })
			b:pixelBox(n, V(0, -2.25 * PX, -1.5 * PX), V(3, 0.5, 1.5), PX, PAL, "L")
		end
		-- patas traseras (muslo + pie palmeado)
		for _, n in ipairs({ "L", "R" }) do
			b:pixelBox("leg" .. n, V(0, 0, 0), V(3, 3, 5), PX, PAL, "G", { top = { "GgG", "GGG", "gGG", "GGg", "GGG" } })
			b:pixelBox("foot" .. n, V(0, -0.75 * PX, -1.5 * PX), V(4, 0.5, 4), PX, PAL, "L", { top = { "L.L.", "LLLL", "LLLL", ".LL." } })
		end

		b:collect("splash", function()
			b:emitter("root", CF(0, -0.48, 0), "bubble", {
				Rate = 0, Color = "#9fdcff", Speed = { 1.2, 2.4 }, SpreadAngle = { 70, 70 }, Acceleration = { 0, -5, 0 },
				Lifetime = { 0.35, 0.6 }, Size = { 0.08, 0.03 }, Transparency = { 0.1, 1 },
			})
		end)
	end,

	init = function(fx, s)
		s.nextTongue = 2
		s.lastHop = 0
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		local ph = (s.dist % HOP) / HOP
		local hop = math.floor(s.dist / HOP)
		local h, ext, crouch = 0, 0, 0
		if m > 0.05 then
			if ph < 0.72 then
				local u = ph / 0.72
				h = sin(u * math.pi) * 0.42
				ext = clamp(1 - u * 1.8, 0, 1)
			else
				crouch = sin((ph - 0.72) / 0.28 * math.pi)
			end
		else
			local idle = (t % 2.5) / 2.5
			if idle < 0.15 then
				h = sin(idle / 0.15 * math.pi) * 0.12
			end
		end
		p.body = CF(0, h - crouch * 0.03, 0) * A(ext * 22 - crouch * 6, 0, -s.lean * 14)
		p.hat = A(sin(t * 5) * 4 - ext * 12, 0, sin(t * 3) * 5)
		p.legL = A(ext * 60, 0, 0)
		p.legR = A(ext * 60, 0, 0)
		p.footL = A(ext * 40, 0, 0)
		p.footR = A(ext * 40, 0, 0)
		p.armL = A(-ext * 50 + crouch * 10, 0, -ext * 12)
		p.armR = A(-ext * 50 + crouch * 10, 0, ext * 12)

		-- lengua
		local tg = t - s.nextTongue
		if tg > 0.35 then
			s.nextTongue = t + 2.5 + (hop % 3)
			tg = -1
		end
		local out = (tg >= 0) and sin(clamp(tg / 0.35, 0, 1) * math.pi) or 0
		local k = 0.2 + out * 6
		fx:stretch("tongue", V(1, 1, k))
		p.tip = CF(0, 0, -2 * PX * (k - 1))
		fx:alpha("tongue", out > 0.02 and 0 or 1)

		local blink = (t % 3.6) < 0.14 and 0.2 or 1
		fx:stretch("eyeL", V(1, blink, 1))
		fx:stretch("eyeR", V(1, blink, 1))
		fx:stretch("body", V(1 + crouch * 0.12 - ext * 0.04, 1 - crouch * 0.15 + ext * 0.08, 1 + ext * 0.08))
		if m > 0.05 and hop ~= s.lastHop then
			s.lastHop = hop
			fx:emit("splash", 10)
		end
	end,

	onLand = function(fx)
		fx:emit("splash", 20)
	end,

	decor = {
		every = HOP,
		life = 3.4,
		variants = 2,
		max = 16,
		build = function(b, v)
			b:bone("pad", "root", CF(0, 0.512, 0.15) * A(0, v * 140, 0))
			b:pixels("pad", CFrame.fromMatrix(V(), V(1, 0, 0), V(0, 0, -1)), 0.06, PAD, PAL, ".", 0.02)
			if v == 2 then
				b:pixelBox("pad", V(0.1, 0.03, 0), V(2, 1, 2), 0.04, PAL, "F", { top = { "Ff", "FF" } })
			end
		end,
		animate = function(p, age, seed, fx)
			local g = clamp(age / 0.3, 0, 1)
			local s = g * (1 + sin(g * math.pi) * 0.25)
			fx:stretch("pad", V(s, 1, s))
		end,
	},
}
