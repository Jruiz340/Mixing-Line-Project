--!nonstrict
-- Zorro Ártico (estilo vóxel, 03/11/2026): zorrito blanco de cola enorme y
-- esponjosa, antifaz gris claro, ojos ámbar y bufanda tejida turquesa a
-- rayas. Galopa a cuatro patas levantando nieve, con vaho de frío, y deja
-- escarcha. Rehecho a cubitos como Morita (antes era de óvalos).
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local grid, setPx = Builder.grid, Builder.setPx
local sin, cos, abs, clamp, exp = math.sin, math.cos, math.abs, math.clamp, math.exp

local PX = 0.035

local PAL = {
	W = { "#f4f7fa", "Fabric" }, -- pelaje blanco
	w = { "#dfe7ee", "Fabric" }, -- sombra del pelaje
	g = { "#c6d2dd", "Fabric" }, -- sombra honda
	H = { "#ffffff", "Fabric" }, -- mechones claros
	E = "#d89a1e", -- iris ámbar
	e = "#a86e0e",
	K = "#18161c", -- pupila
	N = "#26252c", -- nariz
	n = "#46444e",
	X = "#ffffff",
	P = "#f2aeb8", -- interior de la oreja
	T = "#e9808f", -- lengua
	S = { "#2bb3a8", "Fabric" }, -- bufanda
	s = { "#1d857d", "Fabric" },
	L = { "#e8f7f5", "Fabric" },
}

local function hash(x, y, s)
	return bit32.bxor(x * 73856093, y * 19349663, s * 83492791)
end

-- pelaje: mechones en diagonal y motas de sombra, que se vea esponjoso
local function fur(w, h, seed, base)
	base = base or "W"
	local rows = grid(w, h, base)
	for y = 1, h do
		for x = 1, w do
			local wave = (x + math.floor(y / 2) + seed) % 5
			local r = hash(x, y, seed) % 9
			local ch
			if wave == 0 and r < 5 then
				ch = "w"
			elseif r == 7 then
				ch = "H"
			elseif r == 3 and wave == 2 then
				ch = "g"
			end
			if ch and ch ~= base then
				setPx(rows, x, y, ch)
			end
		end
	end
	return rows
end

-- tejido de la bufanda: rayas con puntos de punto
local function knit(w, h, vertical)
	local rows = grid(w, h, "S")
	for y = 1, h do
		for x = 1, w do
			local k = vertical and y or x
			if k % 4 == 0 then
				setPx(rows, x, y, "L")
			elseif k % 4 == 2 then
				setPx(rows, x, y, "s")
			elseif (x + y) % 2 == 0 then
				setPx(rows, x, y, "s")
			end
		end
	end
	return rows
end

return {
	id = "zorro_artico",
	name = "Zorro Ártico",
	theme = "Animales",
	rarity = "Épica",
	description = "Un zorrito ártico que galopa entre la nieve con su cola esponjosa y su bufanda tejida.",
	line = { color = "#bfe3f2", material = "Ice" },

	build = function(b)
		local bodyY = -0.5 + 6 * PX + 3.5 * PX
		b:bone("body", "root", V(0, bodyY, 0.04))
		b:bone("head", "body", V(0, 4 * PX, -8.5 * PX))
		b:bone("eyeL", "head", V(-2 * PX, 1.2 * PX, -3.16 * PX))
		b:bone("eyeR", "head", V(2 * PX, 1.2 * PX, -3.16 * PX))
		b:bone("earL", "head", V(-2.6 * PX, 3 * PX, 0.6 * PX))
		b:bone("earR", "head", V(2.6 * PX, 3 * PX, 0.6 * PX))
		b:bone("jaw", "head", V(0, -2.6 * PX, -3.6 * PX))
		b:bone("legFL", "body", V(-2.4 * PX, -3 * PX, -5 * PX))
		b:bone("legFR", "body", V(2.4 * PX, -3 * PX, -5 * PX))
		b:bone("legBL", "body", V(-2.6 * PX, -2.5 * PX, 4.8 * PX))
		b:bone("legBR", "body", V(2.6 * PX, -2.5 * PX, 4.8 * PX))
		b:bone("tail1", "body", V(0, 2 * PX, 7 * PX))
		b:bone("tail2", "tail1", V(0, 0.5 * PX, 4 * PX))
		b:bone("tail3", "tail2", V(0, 0.3 * PX, 4.2 * PX))
		b:bone("scarf", "body", V(4.4 * PX, 3 * PX, -6 * PX))

		-- cuerpo
		b:pixelBox("body", V(0, 0, 0), V(8, 7, 14), PX, PAL, "W", {
			left = fur(14, 7, 1), right = fur(14, 7, 2), top = fur(8, 14, 3), back = fur(8, 7, 4), front = fur(8, 7, 5),
			bottom = fur(8, 14, 6, "w"),
		})
		-- lomo un poco más alto
		b:pixelBox("body", V(0, 3.9 * PX, 0.5 * PX), V(6, 1, 11), PX, PAL, "W", { top = fur(6, 11, 7), left = fur(11, 1, 8) })
		-- pechera esponjosa que sobresale
		b:pixelBox("body", V(0, -0.6 * PX, -7.5 * PX), V(6, 5, 2), PX, PAL, "H", { front = fur(6, 5, 9, "H") })
		b:pixelBox("body", V(0, -3.2 * PX, -6.8 * PX), V(4, 1.4, 2), PX, PAL, "H")
		-- mechones a los costados de la barriga
		for k = 0, 4 do
			for _, sx in ipairs({ -1, 1 }) do
				b:pixelBox("body", V(sx * (3.4 - (k % 2) * 0.5) * PX, -3.9 * PX, (-4 + k * 2) * PX), V(1, 0.8, 1.2), PX, PAL, k % 2 == 0 and "w" or "W")
			end
		end

		-- bufanda tejida: vuelta al cuello y la punta que ondea (hueso scarf)
		b:pixelBox("body", V(0, 2.6 * PX, -7 * PX), V(10, 3, 3.6), PX, PAL, "S", {
			front = knit(10, 3), left = knit(4, 3), right = knit(4, 3), top = knit(10, 4), back = knit(10, 3),
		})
		-- el nudo de la bufanda, delante y a un lado
		b:pixelBox("body", V(2.4 * PX, 1.2 * PX, -8.9 * PX), V(2, 2, 1), PX, PAL, "s")
		b:pixelBox("scarf", V(0, 0, 3 * PX), V(2.4, 0.8, 6), PX, PAL, "S", { top = knit(2, 6, true), left = knit(6, 1, false) })
		for k = -1, 1 do
			b:pixelBox("scarf", V(k * 0.8 * PX, 0, 6.4 * PX), V(0.4, 0.5, 1), PX, PAL, "L")
		end

		-- cabeza
		b:pixelBox("head", V(0, 0.5 * PX, 0), V(8, 6, 6), PX, PAL, "W", {
			front = {
				"WWWWWWWW",
				"WWwWWwWW",
				"WWWWWWWW",
				"wWWWWWWw",
				"wwWWWWww",
				"wwWWWWww",
			},
			top = fur(8, 6, 21), back = fur(8, 6, 22), left = fur(6, 6, 23), right = fur(6, 6, 24),
		})
		-- mejillas con mechones que salen a los lados
		for _, sx in ipairs({ -1, 1 }) do
			b:pixelBox("head", V(sx * 4.6 * PX, -1.4 * PX, 0.4 * PX), V(1.4, 3, 3.4), PX, PAL, "H", { front = { "H", "w", "w" } })
			b:pixelBox("head", V(sx * 5.3 * PX, -2.4 * PX, 0.8 * PX), V(0.8, 1.4, 2), PX, PAL, "w")
		end
		-- hocico fino y largo con la nariz negra
		b:pixelBox("head", V(0, -1.1 * PX, -4.6 * PX), V(4, 3, 3.4), PX, PAL, "W", {
			front = { "WWWW", "wWWw", "wwww" },
			top = { "WWWW", "WwWW", "WWWW" },
			left = { "WWw", "WWw", "wwg" },
		})
		b:pixelBox("head", V(0, -0.2 * PX, -6.5 * PX), V(2, 1.6, 0.8), PX, PAL, "N", { front = { "nN", "NN" } })
		b:pixelBox("head", V(-0.45 * PX, 0.3 * PX, -6.95 * PX), V(0.5, 0.4, 0.1), PX, PAL, "X")
		-- cejas
		for _, sx in ipairs({ -1, 1 }) do
			b:pixelBox("head", V(sx * 2.1 * PX, 2.8 * PX, -3.1 * PX), V(2.2, 0.6, 0.4), PX, PAL, "w")
		end
		-- bigotes de cubitos finos
		for _, sx in ipairs({ -1, 1 }) do
			for k = 0, 1 do
				b:pixelBox("head", V(sx * 3.3 * PX, (-1.2 - k * 0.8) * PX, -5 * PX), V(2.4, 0.2, 0.2), PX, PAL, "g")
			end
		end

		-- mandíbula (se abre al jadear) con la lengua
		b:pixelBox("jaw", V(0, -0.3 * PX, -0.9 * PX), V(3.4, 1, 3), PX, PAL, "W", { bottom = fur(3, 3, 25, "w") })
		b:pixelBox("jaw", V(0, 0.25 * PX, -1 * PX), V(2, 0.3, 2.2), PX, PAL, "T")

		-- ojos ámbar (hueso propio para parpadear)
		for _, n in ipairs({ "eyeL", "eyeR" }) do
			local sx = n == "eyeL" and -1 or 1
			b:pixelBox(n, V(0, 0, 0), V(1.8, 1.8, 0.3), PX, PAL, "E", { front = { "eE", "EE" } })
			b:pixelBox(n, V(sx * 0.15 * PX, -0.05 * PX, -0.17 * PX), V(0.9, 1.3, 0.1), PX, PAL, "K")
			b:pixelBox(n, V(-sx * 0.35 * PX, 0.45 * PX, -0.24 * PX), V(0.5, 0.5, 0.1), PX, PAL, "X")
			-- contorno oscuro de "antifaz" del zorro
			b:pixelBox(n, V(sx * 0.9 * PX, -0.6 * PX, 0.02 * PX), V(0.9, 0.5, 0.25), PX, PAL, "g")
		end

		-- orejas grandes en punta (tres pisos), con el interior rosa
		for _, n in ipairs({ "earL", "earR" }) do
			b:pixelBox(n, V(0, 0.8 * PX, 0), V(3, 1.6, 1.6), PX, PAL, "W", { back = fur(3, 2, 30) })
			b:pixelBox(n, V(0, 2.3 * PX, 0.1 * PX), V(2.2, 1.6, 1.3), PX, PAL, "W")
			b:pixelBox(n, V(0, 3.6 * PX, 0.2 * PX), V(1.2, 1.2, 1), PX, PAL, "W")
			b:pixelBox(n, V(0, 4.4 * PX, 0.25 * PX), V(0.6, 0.6, 0.8), PX, PAL, "w")
			b:pixelBox(n, V(0, 1.4 * PX, -0.82 * PX), V(1.8, 2.2, 0.1), PX, PAL, "P")
			b:pixelBox(n, V(0, 3 * PX, -0.67 * PX), V(0.8, 1.2, 0.1), PX, PAL, "P")
		end

		-- patas delanteras finas con "calcetines" grises
		for _, n in ipairs({ "legFL", "legFR" }) do
			b:pixelBox(n, V(0, -1.6 * PX, 0), V(2.6, 3.6, 2.6), PX, PAL, "W", { front = fur(3, 4, 40), left = fur(3, 4, 41) })
			b:pixelBox(n, V(0, -4.4 * PX, 0), V(2.2, 2.4, 2.2), PX, PAL, "w")
			b:pixelBox(n, V(0, -6 * PX, -0.4 * PX), V(2.6, 1, 3), PX, PAL, "g", { top = { "g.g", "ggg", "ggg" } })
		end
		-- patas traseras (muslo grande y corvejón)
		for _, n in ipairs({ "legBL", "legBR" }) do
			b:pixelBox(n, V(0, -1 * PX, 0.4 * PX), V(3.2, 4.2, 4), PX, PAL, "W", { left = fur(4, 4, 42), right = fur(4, 4, 43), back = fur(3, 4, 44) })
			b:pixelBox(n, V(0, -4.4 * PX, 1 * PX), V(2.2, 2.8, 2.2), PX, PAL, "w")
			b:pixelBox(n, V(0, -6.5 * PX, 0.4 * PX), V(2.6, 1, 3), PX, PAL, "g")
		end

		-- la cola enorme, en tres tramos que engordan y una punta blanquísima
		b:pixelBox("tail1", V(0, 0, 2 * PX), V(3.4, 3.4, 4.4), PX, PAL, "W", { top = fur(3, 4, 50), left = fur(4, 3, 51), right = fur(4, 3, 52) })
		b:pixelBox("tail2", V(0, 0, 2.1 * PX), V(5.2, 5, 4.6), PX, PAL, "W", {
			top = fur(5, 5, 53), left = fur(5, 5, 54), right = fur(5, 5, 55), bottom = fur(5, 5, 56, "w"),
		})
		b:pixelBox("tail3", V(0, 0, 1.9 * PX), V(4.6, 4.4, 4.2), PX, PAL, "W", { top = fur(5, 4, 57), left = fur(4, 4, 58), right = fur(4, 4, 59) })
		b:pixelBox("tail3", V(0, 0.2 * PX, 4.8 * PX), V(3, 3, 2), PX, PAL, "H")
		b:pixelBox("tail3", V(0, 0.4 * PX, 6 * PX), V(1.6, 1.6, 1), PX, PAL, "H")
		-- mechones sueltos en la cola
		for k = 0, 3 do
			b:pixelBox("tail2", V(((k % 2) - 0.5) * 5.6 * PX, (1 - k * 0.8) * PX, (1 + k) * PX), V(0.8, 1.2, 1.2), PX, PAL, k % 2 == 0 and "H" or "w")
		end

		-- efectos
		b:collect("snow", function()
			b:emitter("root", CF(0, -0.45, 0.25) * A(-50, 0, 0), "snow", {
				Rate = 0, Speed = { 0.8, 1.6 }, SpreadAngle = { 40, 25 }, Acceleration = { 0, -2, 0 }, Lifetime = { 0.4, 0.8 },
			})
		end)
		b:collect("breath", function()
			b:emitter("head", CF(0, -0.04, -0.26) * A(-90, 0, 0), "smoke", {
				Rate = 0, Color = "#ffffff", Size = { 0.05, 0.16 }, Transparency = { 0.4, 1 }, Lifetime = { 0.4, 0.6 }, Speed = { 0.3, 0.5 },
			})
		end)
	end,

	init = function(fx, s)
		s.nextBreath = 1
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		local ph = s.dist / 1.35 * math.pi * 2
		local air = clamp(s.airT * 5, 0, 1)
		local gal = sin(ph)
		local lift = abs(sin(ph))

		p.body = CF(0, lift * 0.06 * m, 0) * A(cos(ph) * 6 * m - 10 * air, 0, 0)
		p.head = A(-cos(ph) * 5 * m + sin(t * 1.5) * 3 - 6 * m, sin(t * 0.7) * 5 * (1 - m), 0)
		p.jaw = A(10 * m + sin(ph * 2) * 4 * m, 0, 0)

		local amp = 46 * m * (1 - air)
		p.legFL = A(gal * amp - 35 * air, 0, 0)
		p.legFR = A(sin(ph + 0.45) * amp - 35 * air, 0, 0)
		p.legBL = A(sin(ph + math.pi) * amp + 40 * air, 0, 0)
		p.legBR = A(sin(ph + math.pi + 0.45) * amp + 40 * air, 0, 0)

		local wag = sin(t * 4)
		p.tail1 = A(-14 + sin(ph) * 8 * m + 15 * air, wag * 10, 0)
		p.tail2 = A(6 + sin(ph - 0.7) * 10 * m, sin(t * 4 - 0.8) * 12, 0)
		p.tail3 = A(8 + sin(ph - 1.4) * 12 * m, sin(t * 4 - 1.6) * 14, 0)

		p.scarf = A(-20 * m + sin(t * 14) * 10 * m, 15 + sin(t * 9) * 12 * m, 0)
		local twitch = (t % 4) < 0.15 and 12 or 0
		p.earL = A(-8 * m, 0, 6 + twitch)
		p.earR = A(-8 * m, 0, -6)

		local blink = (t % 2.8) < 0.12 and 0.12 or 1
		fx:stretch("eyeL", V(1, blink, 1))
		fx:stretch("eyeR", V(1, blink, 1))
		local land = exp(-s.landT * 9)
		fx:stretch("body", V(1 + land * 0.12, 1 - land * 0.16, 1))

		fx:rate("snow", m > 0.2 and 30 * m or 0)
		if t > s.nextBreath then
			s.nextBreath = t + 1.4
			fx:emit("breath", 4)
		end
	end,

	onLand = function(fx)
		fx:emit("snow", 18)
	end,

	decor = {
		every = 1.3,
		life = 3,
		variants = 2,
		max = 30,
		build = function(b, v)
			-- escarcha: un copito de cubitos en el suelo
			b:bone("frost", "root", CF(v == 1 and -0.22 or 0.2, 0.505, 0) * A(0, v * 25, 0))
			b:pixels("frost", CFrame.fromMatrix(V(), V(1, 0, 0), V(0, 0, -1)), 0.025, {
				"..#.#..",
				"#..#..#",
				".#.#.#.",
				"..###..",
				".#.#.#.",
				"#..#..#",
				"..#.#..",
			}, { ["#"] = { "#dff4ff", "Neon" } }, ".", 0.01)
		end,
		animate = function(p, age, seed, fx)
			local g = clamp(age / 0.25, 0, 1)
			fx:stretch("frost", V(g, 1, g))
		end,
	},
}
