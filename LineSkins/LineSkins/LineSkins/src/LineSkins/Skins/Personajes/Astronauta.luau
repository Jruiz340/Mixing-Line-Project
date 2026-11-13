--!nonstrict
-- Astronauta (estilo vóxel): astronauta chibi con casco de visor dorado, panel
-- de luces en el pecho y mochila propulsora. Avanza dando saltos lentos como
-- en la Luna y deja huellas de bota en el polvo lunar.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local grid, stamp = Builder.grid, Builder.stamp
local sin, cos, abs, clamp, exp = math.sin, math.cos, math.abs, math.clamp, math.exp

local PX = 0.042
local HOP = 1.6

local PAL = {
	W = "#f2f4f7", w = "#d9dee6", S = "#b8c0cc", D = "#7d8796", K = "#2a2f38",
	O = "#ff8a2a", R = "#e23b3b", G = "#3ad46a", B = "#3a8fe8", Y = "#ffd84a",
	V = { "#ffcc55", "Glass" }, v = { "#fff3c2", "Neon" }, F = { "#7fd8ff", "Neon" }, f = { "#ffffff", "Neon" },
}

return {
	id = "astronauta",
	name = "Astronauta",
	theme = "Personajes",
	rarity = "Legendaria",
	description = "Un astronauta chibi con visor dorado y mochila propulsora que avanza a saltos lunares.",
	line = { color = "#cfd8e8", material = "SmoothPlastic" },
	estela = { color = { "#e8eef8", "#9fb3d1" }, width = 0.58, life = 1.1 },

	build = function(b)
		local hip = -0.5 + 6 * PX
		b:bone("body", "root", V(0, hip, 0))
		b:bone("head", "body", V(0, 8 * PX, 0))
		b:bone("antenna", "head", V(3 * PX, 9 * PX, 1 * PX))
		b:bone("armL", "body", V(-5.5 * PX, 7 * PX, 0))
		b:bone("armR", "body", V(5.5 * PX, 7 * PX, 0))
		b:bone("legL", "body", V(-2 * PX, 0, 0))
		b:bone("legR", "body", V(2 * PX, 0, 0))
		b:bone("jet", "body", V(0, 3 * PX, 4.5 * PX))

		-- traje (torso) con panel de control
		b:pixelBox("body", V(0, 4 * PX, 0), V(8, 8, 5), PX, PAL, "W", {
			front = {
				"wWWWWWWw",
				"WKKKKKKW",
				"WKBBBBKW",
				"WKKKKKKW",
				"WWRWGWYW",
				"WWWWWWWW",
				"OOOOOOOO",
				"wWWWWWWw",
			},
			left = { "wWWWw", "WWWWW", "WBBWW", "WBBWW", "WWWWW", "WWWWW", "OOOOO", "wWWWw" },
			back = grid(8, 8, "w"),
		})
		-- parche de misión (estrella) en el hombro
		b:pixelBox("body", V(-4.05 * PX, 5.5 * PX, 0), V(0.1, 2, 2), PX, PAL, "B")
		b:pixelBox("body", V(-4.1 * PX, 5.5 * PX, 0), V(0.1, 1, 1), PX, PAL, "Y")

		-- casco grande con visor
		b:pixelBox("head", V(0, 4.5 * PX, 0), V(10, 9, 9), PX, PAL, "W", {
			front = {
				"wWWWWWWWWw",
				"WWWWWWWWWW",
				"WW......WW",
				"WW......WW",
				"WW......WW",
				"WW......WW",
				"WWWWWWWWWW",
				"wWWWWWWWWw",
				"SSSSSSSSSS",
			},
			left = { "wWWWWWWWw", "WWWWWWWWW", "WWWSSWWWW", "WWSDDSWWW", "WWSDDSWWW", "WWWSSWWWW", "WWWWWWWWW", "wWWWWWWWw", "SSSSSSSSS" },
			top = grid(10, 9, "W"),
		})
		-- visor dorado reflectante
		b:pixelBox("head", V(0, 5 * PX, -4.6 * PX), V(6, 4, 0.4), PX, PAL, "V")
		b:pixelBox("head", V(-1.5 * PX, 6 * PX, -4.85 * PX), V(1, 1, 0.1), PX, PAL, "v")
		b:pixelBox("head", V(-0.5 * PX, 6.5 * PX, -4.85 * PX), V(0.5, 0.5, 0.1), PX, PAL, "f")
		b:pixelBox("head", V(1.5 * PX, 4 * PX, -4.85 * PX), V(1.5, 0.4, 0.1), PX, PAL, "v")
		-- antena con luz
		b:pixelBox("antenna", V(0, 1 * PX, 0), V(0.5, 2, 0.5), PX, PAL, "S")
		b:collect("beacon", function()
			b:pixelBox("antenna", V(0, 2.4 * PX, 0), V(1, 1, 1), PX, PAL, "R", nil, "Neon")
		end)

		-- brazos y guantes
		for _, n in ipairs({ "armL", "armR" }) do
			b:pixelBox(n, V(0, -2.5 * PX, 0), V(3, 6, 3), PX, PAL, "W", {
				front = { "WWW", "WWW", "WwW", "OOO", "SSS", "SSS" }, left = { "WWW", "WWW", "WWW", "OOO", "SSS", "SSS" },
				back = { "WWW", "WWW", "WWW", "OOO", "SSS", "SSS" }, right = { "WWW", "WWW", "WWW", "OOO", "SSS", "SSS" },
			})
		end
		-- piernas y botas
		for _, n in ipairs({ "legL", "legR" }) do
			b:pixelBox(n, V(0, -2.5 * PX, 0), V(3.5, 5, 3.5), PX, PAL, "W", {
				front = { "WWW", "WwW", "OOO", "DDD", "DDD" }, left = { "WWW", "WWW", "OOO", "DDD", "DDD" },
				back = { "WWW", "WWW", "OOO", "DDD", "DDD" }, right = { "WWW", "WWW", "OOO", "DDD", "DDD" },
			})
			b:pixelBox(n, V(0, -5.5 * PX, -0.5 * PX), V(4, 1, 4.5), PX, PAL, "K")
		end

		-- mochila propulsora
		b:pixelBox("jet", V(0, 1 * PX, 0), V(7, 8, 4), PX, PAL, "S", {
			back = { "SSSSSSS", "SDDSDDS", "SDDSDDS", "SSSSSSS", "SRSGSBS", "SSSSSSS", "SDSSSDS", "SSSSSSS" },
			left = { "SSSS", "SDSS", "SSSS", "SSDS", "SSSS", "SSSS", "SDSS", "SSSS" },
			top = { "SDDDDDS", "SSSSSSS", "SSSSSSS", "SDDDDDS" },
		})
		for _, sx in ipairs({ -1, 1 }) do
			b:pixelBox("jet", V(sx * 2 * PX, -3.5 * PX, 0.5 * PX), V(2, 1, 2), PX, PAL, "K")
			b:collect("flame", function()
				b:pixelBox("jet", V(sx * 2 * PX, -4.5 * PX, 0.5 * PX), V(1.4, 1, 1.4), PX, PAL, "F")
				b:pixelBox("jet", V(sx * 2 * PX, -5.3 * PX, 0.5 * PX), V(0.8, 0.8, 0.8), PX, PAL, "f")
			end)
		end
		b:collect("thrust", function()
			b:emitter("jet", CF(0, -4.5 * PX, 0.5 * PX) * A(180, 0, 0), "fire", {
				Rate = 0, Color = { "#ffffff", "#7fd8ff", "#3a8fe8" }, Size = { 0.15, 0.08, 0 }, Speed = { 1, 2 }, Lifetime = { 0.2, 0.35 },
			})
		end)
		b:collect("moondust", function()
			b:emitter("root", CF(0, -0.48, 0), "dust", { Color = "#c8ccd6", Speed = { 0.4, 0.9 }, Lifetime = { 0.8, 1.3 }, Drag = 1.5 })
		end)
		b:light("jet", V(0, -5 * PX, 0.5 * PX), "#7fd8ff", 6, 0.8)
	end,

	init = function(fx, s)
		s.lastHop = 0
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		-- salto lunar: lento y alto
		local ph = (s.dist % HOP) / HOP
		local hop = math.floor(s.dist / HOP)
		local up = sin(ph * math.pi)
		local h = up * 0.3 * m
		local idle = (1 - m) * (sin(t * 1.4) * 0.03 + 0.03)
		p.body = CF(0, h + idle, 0) * A(-10 * m + up * 6 * m, sin(t * 0.7) * 6 * (1 - m), -s.lean * 16 + sin(t * 1.1) * 3)
		p.head = A(sin(t * 1.3) * 4 - up * 4 * m, s.lean * 14 + sin(t * 0.6) * 12 * (1 - m), sin(t * 0.9) * 3)
		-- brazos flotando
		p.armL = A(-25 * m * up + sin(t * 1.8) * 10, 0, -20 - up * 25 * m)
		p.armR = A(-25 * m * up + sin(t * 1.8 + 1) * 10, 0, 20 + up * 25 * m)
		p.legL = A(-up * 25 * m + sin(t * 2) * 4, 0, -4)
		p.legR = A(up * 15 * m - sin(t * 2) * 4, 0, 4)
		p.antenna = A(sin(t * 4) * 12, 0, cos(t * 3.5) * 12)
		p.jet = CF()
		local thrusting = up > 0.15 and ph < 0.5 and m > 0.1
		fx:alpha("flame", thrusting and 0 or 0.85)
		fx:rate("thrust", thrusting and 40 or 0)
		fx:alpha("beacon", (t % 1.2) < 0.2 and 0 or 0.6)
		if m > 0.1 and hop ~= s.lastHop then
			s.lastHop = hop
			fx:emit("moondust", 8)
		end
	end,

	onLand = function(fx)
		fx:emit("moondust", 14)
	end,

	decor = {
		every = HOP,
		life = 4,
		variants = 2,
		max = 14,
		build = function(b, v)
			local boot = {
				".KKK.",
				"KKKKK",
				"K.K.K",
				"KKKKK",
				"K.K.K",
				"KKKKK",
				".KKK.",
			}
			for _, x in ipairs({ -0.09, 0.09 }) do
				b:bone("bp" .. x, "root", CF(x, 0.505, (x > 0 and 0.06 or -0.02)))
				b:pixels("bp" .. x, CFrame.fromMatrix(V(), V(1, 0, 0), V(0, 0, -1)), 0.025, boot, { K = "#8f97a6" }, ".", 0.01)
			end
		end,
	},
}
