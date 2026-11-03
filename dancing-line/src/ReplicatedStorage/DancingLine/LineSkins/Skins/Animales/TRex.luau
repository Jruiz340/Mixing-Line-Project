--!nonstrict
-- T-Rex (estilo vóxel): un tiranosaurio de bloques, cabezón y de bracitos
-- cortos, que corre a zancadas moviendo la cola y ruge de vez en cuando.
-- Deja huellas de tres dedos en el suelo.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local grid, stamp = Builder.grid, Builder.stamp
local sin, cos, abs, clamp, exp = math.sin, math.cos, math.abs, math.clamp, math.exp

local PX = 0.04

local PAL = {
	G = "#4f9a3a", g = "#3c7a2c", L = "#6fbf4f", C = "#e4d9a0", c = "#cfc286", K = "#1b1f14",
	W = "#fbfbf0", Y = "#ffd23a", R = "#c2364a", r = "#8a2234", s = "#2f5e24",
}

local function scales(w, h, seed)
	local rows = grid(w, h, "G")
	for y = 1, h do
		for x = 1, w do
			local v = bit32.bxor(x * 73856093, y * 19349663, seed * 83492791) % 7
			if v == 0 then
				Builder.setPx(rows, x, y, "g")
			elseif v == 3 then
				Builder.setPx(rows, x, y, "L")
			end
		end
	end
	return rows
end

return {
	id = "t_rex",
	name = "T-Rex",
	theme = "Animales",
	rarity = "Legendaria",
	description = "Un tiranosaurio de bloques, cabezón y de bracitos cortos, que corre a zancadas y ruge.",
	line = { color = "#4f9a3a", material = "SmoothPlastic" },
	estela = { color = { "#6fbf4f", "#3c7a2c" }, width = 0.58, life = 1.0 },

	build = function(b)
		local hipY = -0.5 + 9 * PX
		b:bone("body", "root", CF(0, hipY + 3 * PX, 0.15) * A(-12, 0, 0))
		b:bone("neck", "body", V(0, 3 * PX, -5 * PX))
		b:bone("head", "neck", V(0, 2 * PX, -2 * PX))
		b:bone("jaw", "head", V(0, -2 * PX, 0.5 * PX))
		b:bone("eyes", "head", V(0, 1.5 * PX, 0))
		b:bone("armL", "body", V(-3.5 * PX, 0, -4 * PX))
		b:bone("armR", "body", V(3.5 * PX, 0, -4 * PX))
		b:bone("legL", "root", V(-3 * PX, hipY, 0.2))
		b:bone("legR", "root", V(3 * PX, hipY, 0.2))
		b:bone("tail1", "body", V(0, 0.5 * PX, 5 * PX))
		b:bone("tail2", "tail1", V(0, 0, 5 * PX))
		b:bone("tail3", "tail2", V(0, 0, 5 * PX))

		-- cuerpo
		b:pixelBox("body", V(0, 0, 0), V(8, 8, 11), PX, PAL, "G", {
			left = (function()
				local r = scales(11, 8, 1)
				stamp(r, 1, 6, "CCCCCCC")
				stamp(r, 1, 7, "CCCCCCCC")
				stamp(r, 1, 8, "CCCCCCCCC")
				return r
			end)(),
			front = { "GGGGGGGG", "GgGGGGgG", "GCCCCCCG", "CCcCCcCC", "CCCCCCCC", "CcCCCCcC", "CCCCCCCC", "CCCCCCCC" },
			top = scales(8, 11, 2),
			back = scales(8, 8, 3),
			bottom = grid(8, 11, "C"),
		})
		-- placas del lomo
		for k = 0, 3 do
			b:pixelBox("body", V(0, 4.5 * PX, (-3.5 + k * 2.5) * PX), V(2, 1, 1.5), PX, PAL, "s")
		end
		-- cuello
		b:pixelBox("neck", V(0, 1 * PX, -1 * PX), V(6, 5, 4), PX, PAL, "G", { left = scales(4, 5, 4), front = { "GGGGGG", "GgGGGG", "CCCCCC", "CCCCCC", "CCCCCC" } })

		-- cabeza grande
		b:pixelBox("head", V(0, 1 * PX, -3 * PX), V(8, 5, 10), PX, PAL, "G", {
			left = {
				"GGgGGGGGGG",
				"GGGGGGGGGG",
				"GGGGGGGGGG",
				"GGGGGGGGGG",
				"WKWKWKWKGG",
			},
			front = { "GGGGGGGG", "GKGGGGKG", "GGGGGGGG", "GGGGGGGG", "WWKWWKWW" },
			top = scales(8, 10, 5),
		})
		-- ojos con ceja
		for _, sx in ipairs({ -1, 1 }) do
			b:pixelBox("eyes", V(sx * 4.05 * PX, 0, -1 * PX), V(0.2, 1.5, 1.5), PX, PAL, "Y")
			b:pixelBox("eyes", V(sx * 4.15 * PX, 0, -1.2 * PX), V(0.1, 1.2, 0.5), PX, PAL, "K")
			b:pixelBox("head", V(sx * 3.5 * PX, 3.75 * PX, -2 * PX), V(2, 0.5, 2.5), PX, PAL, "g")
		end
		-- mandíbula con dientes y lengua
		b:pixelBox("jaw", V(0, -0.75 * PX, -3.5 * PX), V(7, 1.5, 9), PX, PAL, "G", {
			top = {
				"WKWKWKW",
				"WrRRRrW",
				"KrRRRrK",
				"WrRRRrW",
				"KrrrrrK",
				"WrrrrrW",
				"KrrrrrK",
				"GrrrrrG",
				"GGGGGGG",
			},
			left = { "CCCCCCCCC", "CCCCCCCGG" },
			front = { "CCCCCCC", "CCCCCCC" },
			bottom = grid(7, 9, "C"),
		})

		-- bracitos
		for _, n in ipairs({ "armL", "armR" }) do
			b:pixelBox(n, V(0, -1.5 * PX, -0.5 * PX), V(1.5, 3, 1.5), PX, PAL, "G")
			b:pixelBox(n, V(0, -3 * PX, -1 * PX), V(1.5, 0.6, 1.2), PX, PAL, "W")
		end
		-- piernas fuertes
		for _, n in ipairs({ "legL", "legR" }) do
			b:pixelBox(n, V(0, -2 * PX, 0.5 * PX), V(4, 5, 5), PX, PAL, "G", { left = scales(5, 5, 6), front = scales(4, 5, 7) })
			b:pixelBox(n, V(0, -6 * PX, 0), V(3, 3, 3), PX, PAL, "G")
			b:pixelBox(n, V(0, -8.5 * PX, -1 * PX), V(4, 1, 5), PX, PAL, "g", { front = { "WgWgW" } })
		end
		-- cola en tres tramos
		local tails = { { "tail1", 6 }, { "tail2", 4.5 }, { "tail3", 3 } }
		for i, tl in ipairs(tails) do
			local w = tl[2]
			b:pixelBox(tl[1], V(0, 0, 2.5 * PX), V(w, w, 5), PX, PAL, "G", {
				top = scales(math.floor(w), 5, 7 + i), left = scales(5, math.floor(w), 9 + i),
			})
			b:pixelBox(tl[1], V(0, w / 2 * PX + 0.4 * PX, 2.5 * PX), V(1, 0.8, 1.5), PX, PAL, "s")
		end

		b:collect("dust", function()
			b:emitter("root", CF(0, -0.48, 0.25), "dust", { Color = "#cbb88a", Speed = { 1, 2 } })
		end)
		b:collect("roar", function()
			b:emitter("head", CF(0, 0, -8 * PX) * A(-90, 0, 0), "smoke", {
				Rate = 0, Color = "#ffffff", Size = { 0.1, 0.4 }, Transparency = { 0.5, 1 }, Speed = { 2, 3 }, Lifetime = { 0.3, 0.5 }, SpreadAngle = { 20, 20 },
			})
		end)
	end,

	init = function(fx, s)
		s.step = 0
		s.roarT = 3
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		local ph = s.dist / 1.6 * math.pi * 2
		local sw = sin(ph)
		local air = clamp(s.airT * 5, 0, 1)
		local amp = 40 * m * (1 - air)
		p.legL = CF(0, math.max(0, sw) * 0.05 * m, 0) * A(sw * amp, 0, 0)
		p.legR = CF(0, math.max(0, -sw) * 0.05 * m, 0) * A(-sw * amp, 0, 0)
		p.body = CF(0, abs(cos(ph)) * 0.04 * m, 0) * A(-4 * m - air * 8, sw * 5 * m, sw * 3 * m - s.lean * 14)
		-- rugido periódico: levanta la cabeza y abre la boca
		local r = t - s.roarT
		local roar = 0
		if r > 0 and r < 1.2 then
			roar = sin(r / 1.2 * math.pi)
		elseif r >= 1.2 then
			s.roarT = t + 4.5
		end
		local shake = roar * sin(t * 40) * 4
		p.neck = A(-roar * 20 + sin(ph * 2) * 3 * m, s.lean * 10, 0)
		p.head = A(-roar * 10 + 4 * m, s.lean * 10 + shake, shake * 0.5)
		p.jaw = A(roar * 35 + 3 + sin(t * 2) * 2, 0, 0)
		p.armL = A(sin(t * 6) * 20 + roar * 30, 0, -10)
		p.armR = A(-sin(t * 6) * 20 + roar * 30, 0, 10)
		p.tail1 = A(6 + sin(ph) * 4 * m, -sw * 10 * m + sin(t * 1.5) * 8 - s.lean * 15, 0)
		p.tail2 = A(5, -sin(ph - 0.6) * 12 * m + sin(t * 1.5 - 0.6) * 10, 0)
		p.tail3 = A(5, -sin(ph - 1.2) * 14 * m + sin(t * 1.5 - 1.2) * 12, 0)
		if r > 0.1 and r < 0.15 then
			fx:emit("roar", 10)
		end
		local blink = (t % 3.4) < 0.12 and 0.15 or 1
		fx:stretch("eyes", V(1, blink, 1))
		local step = math.floor(ph / math.pi)
		if m > 0.3 and step ~= s.step then
			s.step = step
			fx:emit("dust", 4)
		end
	end,

	onTurn = function(fx, s)
		s.roarT = s.t
	end,

	onLand = function(fx)
		fx:emit("dust", 16)
	end,

	decor = {
		every = 0.8,
		life = 3.4,
		variants = 2,
		max = 30,
		build = function(b, v)
			local x = v == 1 and -0.12 or 0.12
			b:bone("fp", "root", CF(x, 0.505, 0) * A(0, v == 1 and 8 or -8, 0))
			local print_ = {
				"K...K",
				"K.K.K",
				".KKK.",
				".KKK.",
				"..K..",
			}
			b:pixels("fp", CFrame.fromMatrix(V(), V(1, 0, 0), V(0, 0, -1)), 0.05, print_, { K = "#3c4a2c" }, ".", 0.012)
		end,
	},
}
