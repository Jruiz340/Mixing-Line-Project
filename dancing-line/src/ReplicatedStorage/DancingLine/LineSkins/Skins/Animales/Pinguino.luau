--!nonstrict
-- Pingüino Tobogán: pingüino deslizándose de panza con gorro de lana y
-- gafas de esquí. Rema con las aletas, patalea y levanta polvo de hielo.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local sin, cos, abs, clamp, exp = math.sin, math.cos, math.abs, math.clamp, math.exp

local BLACK = "#22262e"
local BLACK_L = "#343b47"
local BELLY = "#f7f6f1"
local ORANGE = "#ff9a1f"
local ORANGE_D = "#e0700f"
local HAT = "#e0393e"
local HAT_L = "#f4f1ea"
local GOGGLE = "#3fc7e8"

-- Estilo vóxel (03/11/2026): rehecho a cubitos como Morita.
local PX = 0.035
local grid, setPx = Builder.grid, Builder.setPx
local PAL = {
	K = "#22262e", -- negro
	k = "#343b47", -- negro con brillo
	W = "#f7f6f1", -- panza
	w = "#e4e2da",
	Y = "#fbe3a0", -- pecho amarillento
	O = "#ff9a1f", -- pico y patas
	o = "#e0700f",
	R = { "#d8343a", "Fabric" }, -- gorro
	r = { "#b42a30", "Fabric" },
	C = { "#f4f1ea", "Fabric" }, -- vuelta y pompón
	c = { "#ddd8cc", "Fabric" },
	D = "#2f2f3a", -- correa de las gafas
	G = { "#3fc7e8", "Glass" }, -- cristal
	X = "#ffffff",
	P = "#ffb0b8", -- mejillas
}
local function hash(x, y, s)
	return bit32.bxor(x * 73856093, y * 19349663, s * 83492791)
end
-- negro con brillos sueltos (plumas)
local function feathers(w, h, seed)
	local rows = grid(w, h, "K")
	for y = 1, h do
		for x = 1, w do
			if (x + y * 2 + seed) % 6 == 0 and hash(x, y, seed) % 3 == 0 then
				setPx(rows, x, y, "k")
			end
		end
	end
	return rows
end
-- tejido del gorro: canalé vertical
local function rib(w, h)
	local rows = grid(w, h, "R")
	for y = 1, h do
		for x = 1, w do
			if x % 2 == 0 then
				setPx(rows, x, y, "r")
			end
		end
	end
	return rows
end
-- costado: negro arriba, panza blanca abajo con una curva
local function side(w, h)
	local rows = grid(w, h, "K")
	for x = 1, w do
		local cut = h - 3 - ((x > 3 and x < w - 2) and 1 or 0)
		for y = cut + 1, h do
			setPx(rows, x, y, "W")
		end
	end
	return rows
end
return {
	id = "pinguino_tobogan",
	name = "Pingüino Tobogán",
	theme = "Animales",
	rarity = "Rara",
	description = "Se desliza de panza a toda velocidad con su gorro de lana y gafas de esquí.",
	line = { color = "#e4f4ff", material = "Glacier" },

	build = function(b)
		b:bone("body", "root", V(0, -0.27, 0.04))
		b:bone("head", "body", V(0, 0.16, -0.36))
		b:bone("eyeL", "head", V(-0.075, 0.06, -0.19))
		b:bone("eyeR", "head", V(0.075, 0.06, -0.19))
		b:bone("pom", "head", V(0, 0.29, 0.06))
		b:bone("finL", "body", V(-0.19, 0.04, -0.12))
		b:bone("finR", "body", V(0.19, 0.04, -0.12))
		b:bone("footL", "body", V(-0.08, -0.06, 0.4))
		b:bone("footR", "body", V(0.08, -0.06, 0.4))
		b:bone("tail", "body", V(0, 0.02, 0.43))

		-- cuerpo tumbado de panza (trineo)
		b:pixelBox("body", V(0, 0, 0), V(11, 8, 22), PX, PAL, "K", {
			top = feathers(11, 22, 1), back = feathers(11, 8, 2), left = side(22, 8), right = side(22, 8),
			bottom = grid(11, 22, "W"), front = { "KKKKKKKKKKK", "KKKKKKKKKKK", "KWWWWWWWWWK", "WWWWWWWWWWW", "WWWWWWWWWWW", "WWWWWWWWWWW", "WWWWWWWWWWW", "WWWWWWWWWWW" },
		})
		-- lomo un poco más alto, y la panza blanca que asoma por debajo
		b:pixelBox("body", V(0, 4.4 * PX, 1 * PX), V(8, 1, 17), PX, PAL, "K", { top = feathers(8, 17, 3) })
		b:pixelBox("body", V(0, -4.3 * PX, -1 * PX), V(9, 1, 18), PX, PAL, "W", { bottom = grid(9, 18, "w") })
		-- pecho amarillento bajo el cuello
		b:pixelBox("body", V(0, -1.4 * PX, -11.3 * PX), V(7, 4, 1), PX, PAL, "Y")
		-- colita
		b:pixelBox("tail", V(0, 0, 1 * PX), V(4, 1.2, 3), PX, PAL, "K")
		b:pixelBox("tail", V(0, 0, 2.8 * PX), V(2.4, 1, 1.4), PX, PAL, "k")

		-- cabeza con la cara blanca
		b:pixelBox("head", V(0, 1.4 * PX, -1 * PX), V(10, 9, 9), PX, PAL, "K", {
			front = {
				"KKKKKKKKKK",
				"KKKKKKKKKK",
				"KKKKKKKKKK",
				"KWWWKKWWWK",
				"WWWWWWWWWW",
				"WWWWWWWWWW",
				"KWWWWWWWWK",
				"KKWWWWWWKK",
				"KKKWWWWKKK",
			},
			left = feathers(9, 9, 4), right = feathers(9, 9, 5), back = feathers(10, 9, 6),
		})
		-- pico naranja en dos piezas
		b:pixelBox("head", V(0, -0.4 * PX, -6.8 * PX), V(3.2, 1.4, 3.6), PX, PAL, "O", { top = { "OoO", "OOO", "OOO" } })
		b:pixelBox("head", V(0, -1.5 * PX, -6.4 * PX), V(2.6, 0.9, 2.8), PX, PAL, "o")
		-- mejillas rosadas
		for _, sx in ipairs({ -1, 1 }) do
			b:pixelBox("head", V(sx * 3.4 * PX, -1.4 * PX, -5.56 * PX), V(1.6, 1, 0.1), PX, PAL, "P")
		end

		-- ojos (hueso propio para parpadear)
		for _, n in ipairs({ "eyeL", "eyeR" }) do
			local sx = n == "eyeL" and -1 or 1
			b:pixelBox(n, V(0, 0, -0.2 * PX), V(1.8, 2.2, 0.3), PX, PAL, "K")
			b:pixelBox(n, V(-sx * 0.35 * PX, 0.5 * PX, -0.4 * PX), V(0.6, 0.6, 0.1), PX, PAL, "X")
		end

		-- gafas de esquí sobre la frente: correa alrededor y dos cristales
		b:pixelBox("head", V(0, 3.9 * PX, -1 * PX), V(10.4, 1.4, 9.4), PX, PAL, "D")
		for _, sx in ipairs({ -1, 1 }) do
			b:pixelBox("head", V(sx * 2.3 * PX, 4 * PX, -5.9 * PX), V(3.8, 2.4, 0.6), PX, PAL, "C")
			b:pixelBox("head", V(sx * 2.3 * PX, 4 * PX, -6.15 * PX), V(3, 1.6, 0.3), PX, PAL, "G")
			b:pixelBox("head", V(sx * 2.3 * PX - 0.7 * PX, 4.4 * PX, -6.35 * PX), V(0.6, 0.5, 0.1), PX, PAL, "X")
		end

		-- gorro de lana: vuelta crema, cuerpo rojo de canalé y la cúpula
		b:pixelBox("head", V(0, 5.6 * PX, -0.8 * PX), V(10.8, 1.8, 9.8), PX, PAL, "C", {
			front = { "CcCcCcCcCcC", "cCcCcCcCcCc" }, left = { "CcCcCcCcCc", "cCcCcCcCcC" }, back = { "CcCcCcCcCcC", "cCcCcCcCcCc" },
		})
		b:pixelBox("head", V(0, 7.6 * PX, -0.6 * PX), V(10, 2.4, 9), PX, PAL, "R", { front = rib(10, 2), left = rib(9, 2), back = rib(10, 2), right = rib(9, 2) })
		b:pixelBox("head", V(0, 9.2 * PX, -0.3 * PX), V(7.6, 1, 6.8), PX, PAL, "R", { top = rib(8, 7) })
		b:pixelBox("head", V(0, 9.9 * PX, 0), V(4.6, 0.6, 4), PX, PAL, "r")

		-- pompón (se mueve solo)
		b:pixelBox("pom", V(0, 0.4 * PX, 0), V(3.2, 3, 3.2), PX, PAL, "C", {
			front = { "CcC", "cCc", "CcC" }, left = { "cCc", "CcC", "cCc" }, top = { "CcC", "cCc", "CcC" },
		})
		for k = 0, 3 do
			local a = k * math.pi / 2
			b:pixelBox("pom", V(math.cos(a) * 1.7 * PX, (0.6 + (k % 2) * 0.6) * PX, math.sin(a) * 1.7 * PX), V(1, 1, 1), PX, PAL, k % 2 == 0 and "c" or "C")
		end

		-- aletas: planchas negras con el envés blanco
		for _, n in ipairs({ "finL", "finR" }) do
			local sx = n == "finL" and -1 or 1
			-- aleta ancha que se estrecha hacia la punta (no un palo)
			b:pixelBox(n, V(sx * 2.6 * PX, 0, 1 * PX), V(5, 1.2, 6), PX, PAL, "K", { bottom = grid(5, 6, "W"), top = feathers(5, 6, 7) })
			b:pixelBox(n, V(sx * 6.2 * PX, -0.05 * PX, 1.8 * PX), V(2.6, 1.05, 4.4), PX, PAL, "K", { bottom = grid(3, 4, "W") })
			b:pixelBox(n, V(sx * 8.2 * PX, -0.1 * PX, 2.4 * PX), V(1.6, 0.9, 2.6), PX, PAL, "k")
		end

		-- patas palmeadas, con los tres dedos marcados
		for _, n in ipairs({ "footL", "footR" }) do
			b:pixelBox(n, V(0, -0.4 * PX, 1 * PX), V(1.6, 1.2, 2), PX, PAL, "o")
			b:pixelBox(n, V(0, -0.9 * PX, 3.4 * PX), V(3.6, 0.7, 3.2), PX, PAL, "O", { top = { "O.O.O", "OOOOO", "OOOOO" } })
			for k = -1, 1 do
				b:pixelBox(n, V(k * 1.3 * PX, -0.8 * PX, 5.2 * PX), V(0.9, 0.8, 0.8), PX, PAL, "o")
			end
		end

		b:collect("spray", function()
			b:emitter("root", CF(0, -0.47, -0.38) * A(-70, 0, 0), "snow", {
				Rate = 25, Speed = { 1, 2.2 }, SpreadAngle = { 50, 20 }, Acceleration = { 0, -3, 0 }, Lifetime = { 0.3, 0.6 }, Size = { 0.1, 0.04 },
			})
		end)
		b:collect("splash", function()
			b:emitter("root", CF(0, -0.45, 0), "snow", {
				Rate = 0, Speed = { 1.5, 3 }, SpreadAngle = { 80, 80 }, Acceleration = { 0, -4, 0 }, Lifetime = { 0.4, 0.7 },
			})
		end)
	end,


	animate = function(p, t, s, fx)
		local m = s.move
		local air = clamp(s.airT * 5, 0, 1)
		local land = exp(-s.landT * 9)
		p.body = CF(0, land * -0.03 + air * 0.05, 0) * A(sin(t * 3) * 1.5 - 10 * air, sin(t * 2.2) * 3, sin(t * 3.3) * 4 - s.lean * 22)
		p.head = A(sin(t * 1.7) * 4 + 6 * air, sin(t * 1.1) * 12 * (1 - s.turn) + s.lean * 25, sin(t * 2) * 4)
		p.pom = A(sin(t * 7) * 15, 0, sin(t * 6) * 18 + s.lean * 25)

		-- remar con las aletas cada cierto tiempo; aletear en el aire
		local stroke = sin(t * 5)
		local paddle = clamp(stroke, 0, 1) * 35 * m
		local flap = sin(t * 30) * 45 * air
		p.finL = A(0, -paddle, -10 + flap - 15 * air)
		p.finR = A(0, paddle, 10 - flap + 15 * air)

		p.footL = A(sin(t * 11) * 25 * m + 10, 0, 0)
		p.footR = A(sin(t * 11 + math.pi) * 25 * m + 10, 0, 0)
		p.tail = A(0, sin(t * 8) * 12, 0)

		local blink = (t % 3) < 0.12 and 0.12 or 1
		fx:stretch("eyeL", V(1, blink, 1))
		fx:stretch("eyeR", V(1, blink, 1))
		fx:stretch("body", V(1 + land * 0.15, 1 - land * 0.2, 1 + land * 0.05))
		fx:rate("spray", s.air and 0 or 40 * m)
	end,

	onLand = function(fx)
		fx:emit("splash", 20)
	end,

	decor = {
		every = 1.1,
		life = 2.6,
		variants = 3,
		max = 30,
		build = function(b, v)
			local x = ({ -0.25, 0.05, 0.28 })[v]
			b:bone("chip", "root", CF(x, 0.52, 0) * Builder.A(0, v * 40, 0))
			b:crystal("chip", V(0, -0.02, 0), V(0.2, 1, 0.1), 0.035, 0.05, 0.04, 5, "#cdefff", "Glass", 0.15)
			b:crystal("chip", V(0.05, -0.02, 0.03), V(-0.3, 1, 0.2), 0.022, 0.03, 0.03, 5, "#e8f8ff", "Glass", 0.15)
		end,
		animate = function(p, age, seed, fx)
			local g = clamp(age / 0.2, 0, 1)
			fx:stretch("chip", V(1, g, 1))
		end,
	},
}
