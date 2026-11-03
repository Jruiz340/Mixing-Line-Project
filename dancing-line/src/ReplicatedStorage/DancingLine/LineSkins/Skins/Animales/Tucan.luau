--!nonstrict
-- Tucán (estilo vóxel): tucán de pico multicolor (verde, naranja y punta roja,
-- como el de los bosques colombianos) que avanza en saltitos aleteando.
-- Deja frutas silvestres en el camino.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local grid, stamp = Builder.grid, Builder.stamp
local sin, cos, abs, clamp, exp = math.sin, math.cos, math.abs, math.clamp, math.exp

local PX = 0.04
local HOP = 0.9

local PAL = {
	K = "#1b1b22", k = "#2c2c38", Y = "#ffd84a", y = "#f2b92a", W = "#fff6dc", R = "#e23b3b",
	G = "#7fd43a", g = "#5fae2a", O = "#ff8a1f", o = "#e86a10", r = "#d8262e", u = "#3f8fe0", U = "#2e6fc0",
	E = "#c9f04a", n = "#6a4a2a", L = "#4fae3a", P = "#8a2be2",
}

return {
	id = "tucan",
	name = "Tucán",
	theme = "Animales",
	rarity = "Épica",
	description = "Un tucán de pico arcoíris que avanza a saltitos aleteando y deja frutas silvestres.",
	line = { color = "#7fd43a", material = "SmoothPlastic" },
	estela = { color = { "#ffd84a", "#7fd43a" }, width = 0.51, life = 0.9 },

	build = function(b)
		b:bone("body", "root", CF(0, -0.5 + 3 * PX + 4 * PX, 0.08) * A(15, 0, 0))
		b:bone("head", "body", CF(0, 5 * PX, -0.5 * PX) * A(-15, 0, 0))
		b:bone("beak", "head", V(0, 0, -2.5 * PX))
		b:bone("eyeL", "head", V(-2.55 * PX, 0.5 * PX, -0.5 * PX))
		b:bone("eyeR", "head", V(2.55 * PX, 0.5 * PX, -0.5 * PX))
		b:bone("wingL", "body", V(-3 * PX, 2.5 * PX, 0))
		b:bone("wingR", "body", V(3 * PX, 2.5 * PX, 0))
		b:bone("tail", "body", V(0, -2.5 * PX, 3 * PX))
		b:bone("legs", "body", V(0, -4 * PX, 0))

		-- cuerpo negro con pecho amarillo y blanco
		b:pixelBox("body", V(0, 0, 0), V(6, 8, 6), PX, PAL, "K", {
			front = {
				"WWWWWW",
				"YYYYYY",
				"YYyYYY",
				"YYYYyY",
				"kKKKKk",
				"KKKKKK",
				"KKKKKK",
				"KRRRRK",
			},
			left = { "KKKKKK", "YKKKKK", "YKKkKK", "KKKKKK", "KKKKkK", "KKKKKK", "KKKKKK", "RKKKKK" },
			back = { "KKKKKK", "KKkKKK", "KKKKKK", "KKKKkK", "KKKKKK", "KkKKKK", "KKKKKK", "KKKKKK" },
		})
		-- cabeza negra con garganta blanca y anillo azul en el ojo
		b:pixelBox("head", V(0, 0, 0), V(5, 5, 5), PX, PAL, "K", {
			front = { "KKKKK", "KKKKK", "KKKKK", "WWWWW", "WWWWW" },
			left = { "KKKKK", "uuKKK", "uuKKK", "WWKKK", "WWWKK" },
			top = { "KKKKK", "KkKKK", "KKKkK", "KKKKK", "KKKKK" },
		})
		for _, n in ipairs({ "eyeL", "eyeR" }) do
			b:pixelBox(n, V(0, 0, 0), V(0.3, 1.2, 1.2), PX, PAL, "E")
			b:pixelBox(n, V(0, 0, -0.1 * PX), V(0.4, 0.7, 0.7), PX, PAL, "K")
		end
		-- pico grande y multicolor (por tramos)
		b:pixelBox("beak", V(0, 0, -1 * PX), V(4, 4, 2), PX, PAL, "G", {
			left = { "GG", "Gg", "uu", "UU" }, top = { "GG", "gG" },
		})
		b:pixelBox("beak", V(0, -0.25 * PX, -3 * PX), V(3.5, 3.5, 2), PX, PAL, "G", {
			left = { "GG", "gG", "uu", "UU" }, top = { "Gg", "GG" },
		})
		b:pixelBox("beak", V(0, -0.5 * PX, -5 * PX), V(3, 3, 2), PX, PAL, "O", {
			left = { "OO", "Oo", "uu", "UU" }, top = { "OO", "oO" },
		})
		b:pixelBox("beak", V(0, -0.75 * PX, -6.75 * PX), V(2.5, 2.5, 1.5), PX, PAL, "r", { left = { "rr", "rr", "UU" } })
		b:pixelBox("beak", V(0, -1 * PX, -7.75 * PX), V(1.5, 1.5, 0.5), PX, PAL, "K")
		-- línea de la boca
		b:pixelBox("beak", V(0, -0.6 * PX, -3.5 * PX), V(4.05, 0.25, 7), PX, PAL, "K")

		-- alas
		for _, sx in ipairs({ -1, 1 }) do
			local w = sx < 0 and "wingL" or "wingR"
			b:pixelBox(w, V(sx * 0.5 * PX, -2.5 * PX, 0.5 * PX), V(1, 6, 5), PX, PAL, "K", {
				left = { "KKKKK", "KkKKK", "KKKkK", "KKKKK", "kKkKk", "K.K.K" },
			})
		end
		-- cola larga
		b:pixelBox("tail", V(0, -1 * PX, 2.5 * PX), V(4, 1, 5), PX, PAL, "K", { top = { "KKKK", "KkKK", "KKkK", "KKKK", "kKKk" } })
		-- patitas azules
		for _, sx in ipairs({ -1, 1 }) do
			b:pixelBox("legs", V(sx * 1.5 * PX, -1.5 * PX, 0), V(1, 3, 1), PX, PAL, "U")
			b:pixelBox("legs", V(sx * 1.5 * PX, -2.75 * PX, -0.5 * PX), V(1.5, 0.5, 2), PX, PAL, "u")
		end

		b:collect("feathers", function()
			b:emitter("body", CF(0, 0, 0), "sparkle", { Rate = 0, Color = { "#ffd84a", "#7fd43a", "#ff8a1f" }, Size = { 0.08, 0 }, Speed = { 0.5, 1.2 } })
		end)
	end,

	init = function(fx, s)
		s.lastHop = 0
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		local ph = (s.dist % HOP) / HOP
		local hop = math.floor(s.dist / HOP)
		local up = m > 0.05 and sin(ph * math.pi) or 0
		local air = clamp(s.airT * 5, 0, 1)
		local idleHop = m <= 0.05 and ((t % 2) < 0.25 and sin((t % 2) / 0.25 * math.pi) * 0.08 or 0) or 0
		p.body = CF(0, up * 0.22 * m + idleHop + air * 0.1, 0) * A(-up * 10 * m, 0, -s.lean * 16)
		p.head = A(sin(t * 2.2) * 6 - up * 5, s.lean * 18 + sin(t * 0.8) * 25 * (1 - m), sin(t * 1.7) * 6)
		p.beak = A(sin(t * 3) * 2, 0, 0)
		local flap = (up > 0.05 or air > 0) and sin(t * 26) * 55 or 0
		p.wingL = A(0, 0, -abs(flap) - up * 10 * m)
		p.wingR = A(0, 0, abs(flap) + up * 10 * m)
		p.tail = A(-up * 25 * m + sin(t * 4) * 6, sin(t * 3) * 8, 0)
		p.legs = A(up * 35 * m, 0, 0)
		local blink = (t % 3) < 0.12 and 0.15 or 1
		fx:stretch("eyeL", V(1, blink, 1))
		fx:stretch("eyeR", V(1, blink, 1))
		local land = (1 - up) * m
		fx:stretch("body", V(1 + land * 0.05, 1 - land * 0.06, 1))
		if m > 0.05 and hop ~= s.lastHop then
			s.lastHop = hop
			fx:emit("feathers", 3)
		end
	end,

	onTurn = function(fx)
		fx:emit("feathers", 8)
	end,

	decor = {
		every = 1.2,
		life = 3,
		variants = 3,
		max = 20,
		build = function(b, v)
			b:bone("fr", "root", CF(({ -0.27, 0.25, 0 })[v], 0.5, 0) * A(0, v * 40, 0))
			local p = 0.035
			local col = ({ "R", "P", "O" })[v]
			b:pixelBox("fr", V(-0.6 * p, 1 * p, 0), V(2, 2, 2), p, PAL, col)
			b:pixelBox("fr", V(1.2 * p, 0.75 * p, 0.5 * p), V(1.5, 1.5, 1.5), p, PAL, col)
			b:pixelBox("fr", V(0.2 * p, 2.3 * p, 0), V(0.5, 1, 0.5), p, PAL, "n")
			b:pixelBox("fr", V(0.9 * p, 2.6 * p, 0), V(1.5, 0.4, 1), p, PAL, "L")
		end,
		animate = function(p, age, seed, fx)
			local g = clamp(age / 0.25, 0, 1)
			p.fr = CF(0, (1 - g) * 0.25, 0)
		end,
	},
}
