--!nonstrict
-- Oso Polar con Gafas: un oso blanco grandote que camina a cuatro patas con
-- paso pesado, gafas redondas que brillan y bufanda a rayas. Deja huellas en la nieve.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local sin, cos, abs, clamp, exp = math.sin, math.cos, math.abs, math.clamp, math.exp

local FUR = "#f5f3ec"
local FUR_S = "#dedbd0"
local FUR_D = "#c9c5b8"
local NOSE = "#24232a"
local FRAME = "#2b2b33"
local LENS = "#9fd8ff"
local SCARF = "#3f6fd8"
local SCARF_L = "#f2f2f2"

-- Estilo vóxel (03/11/2026): rehecho a cubitos como Morita.
local PX = 0.035
local grid, setPx = Builder.grid, Builder.setPx
local PAL = {
	F = { "#f5f3ec", "Fabric" }, -- pelaje
	f = { "#e2ded2", "Fabric" },
	d = { "#cdc8ba", "Fabric" },
	H = { "#fffdf7", "Fabric" },
	M = { "#ebe6d8", "Fabric" }, -- hocico
	N = "#24232a", -- nariz
	n = "#46444e",
	K = "#18171c",
	X = "#ffffff",
	B = "#6b5e52", -- almohadillas
	Q = "#2b2b33", -- montura
	G = { "#9fd8ff", "Glass" }, -- cristal
	S = { "#3f6fd8", "Fabric" }, -- bufanda
	s = { "#2c52a8", "Fabric" },
	L = { "#f2f2f2", "Fabric" },
	E = "#e9808f",
}
local function hash(x, y, s)
	return bit32.bxor(x * 73856093, y * 19349663, s * 83492791)
end
local function fur(w, h, seed, base)
	base = base or "F"
	local rows = grid(w, h, base)
	for y = 1, h do
		for x = 1, w do
			local wave = (x * 2 + y + seed) % 6
			local r = hash(x, y, seed) % 10
			local ch
			if wave == 0 and r < 6 then
				ch = "f"
			elseif r == 8 then
				ch = "H"
			elseif r == 2 and wave == 3 then
				ch = "d"
			end
			if ch and ch ~= base then
				setPx(rows, x, y, ch)
			end
		end
	end
	return rows
end
-- bufanda a rayas anchas azul y blanco
local function stripes(w, h, vertical)
	local rows = grid(w, h, "S")
	for y = 1, h do
		for x = 1, w do
			local k = vertical and y or x
			if k % 4 == 1 or k % 4 == 2 then
				setPx(rows, x, y, "L")
			elseif (x + y) % 3 == 0 then
				setPx(rows, x, y, "s")
			end
		end
	end
	return rows
end
return {
	id = "oso_polar",
	name = "Oso Polar con Gafas",
	theme = "Animales",
	rarity = "Épica",
	description = "Un oso polar grandote y tranquilo con gafas redondas y bufanda a rayas que camina sobre la nieve.",
	line = { color = "#cfe9f7", material = "Snow" },
	estela = { color = { "#ffffff", "#cfe9f7" }, width = 0.62, life = 1.0 },

	build = function(b)
		b:bone("body", "root", V(0, -0.02, 0.04))
		b:bone("head", "body", V(0, 0.12, -0.42))
		b:bone("eyeL", "head", V(-0.085, 0.06, -0.165))
		b:bone("eyeR", "head", V(0.085, 0.06, -0.165))
		b:bone("glasses", "head", V(0, 0.06, -0.19))
		b:bone("legFL", "body", V(-0.15, -0.12, -0.24))
		b:bone("legFR", "body", V(0.15, -0.12, -0.24))
		b:bone("legBL", "body", V(-0.16, -0.1, 0.22))
		b:bone("legBR", "body", V(0.16, -0.1, 0.22))
		b:bone("scarf", "body", V(0.2, -0.07, -0.38))

		-- cuerpo grandote, con el lomo y los hombros marcados
		b:pixelBox("body", V(0, 0, 0), V(14, 12, 22), PX, PAL, "F", {
			left = fur(22, 12, 1), right = fur(22, 12, 2), top = fur(14, 22, 3), back = fur(14, 12, 4), front = fur(14, 12, 5),
			bottom = fur(14, 22, 6, "f"),
		})
		b:pixelBox("body", V(0, 6.5 * PX, -4 * PX), V(11, 1, 9), PX, PAL, "F", { top = fur(11, 9, 7) }) -- joroba de los hombros
		b:pixelBox("body", V(0, 6.3 * PX, 5 * PX), V(10, 0.6, 9), PX, PAL, "F")
		-- colita
		b:pixelBox("body", V(0, 3 * PX, 11.6 * PX), V(3, 3, 1.4), PX, PAL, "H")
		-- mechones bajo la barriga
		for k = 0, 5 do
			for _, sx in ipairs({ -1, 1 }) do
				b:pixelBox("body", V(sx * (5.6 - (k % 2) * 0.8) * PX, -6.4 * PX, (-7 + k * 2.8) * PX), V(1.4, 1, 1.4), PX, PAL, k % 2 == 0 and "f" or "F")
			end
		end

		-- bufanda a rayas: vuelta al cuello, nudo y la punta que cuelga (hueso scarf)
		b:pixelBox("body", V(0, -2.6 * PX, -10.4 * PX), V(15, 3.4, 3.4), PX, PAL, "S", {
			front = stripes(15, 3), left = stripes(3, 3), right = stripes(3, 3), top = stripes(15, 3), back = stripes(15, 3),
		})
		b:pixelBox("scarf", V(0, -1.6 * PX, 0), V(3, 4.4, 1.2), PX, PAL, "S", { front = stripes(3, 4, true), back = stripes(3, 4, true) })
		b:pixelBox("scarf", V(0, -4.2 * PX, 0), V(3, 1, 1.2), PX, PAL, "L", { front = { "L.L" } })

		-- cabeza ancha
		b:pixelBox("head", V(0, 0.6 * PX, 0), V(11, 10, 9), PX, PAL, "F", {
			top = fur(11, 9, 11), back = fur(11, 10, 12), left = fur(9, 10, 13), right = fur(9, 10, 14),
			front = {
				"FFFFFFFFFFF",
				"FFFFFFFFFFF",
				"FFFFFFFFFFF",
				"FFFFFFFFFFF",
				"FFFFFFFFFFF",
				"fFFFFFFFFFf",
				"FFFFFFFFFFF",
				"FFFFFFFFFFF",
				"fFFFFFFFFFf",
				"ffFFFFFFFff",
			},
		})
		-- mejillas
		for _, sx in ipairs({ -1, 1 }) do
			b:pixelBox("head", V(sx * 5.8 * PX, -1.6 * PX, 0.5 * PX), V(1, 4, 5), PX, PAL, "F", { left = fur(5, 4, 15) })
		end
		-- hocico y nariz grande
		b:pixelBox("head", V(0, -2.2 * PX, -5.8 * PX), V(6, 4.4, 3.4), PX, PAL, "M", {
			front = { "MMMMMM", "MMMMMM", "MMfMMM", "fMMMMf" },
			top = { "MMMMMM", "MfMMMM", "MMMMMM" },
		})
		b:pixelBox("head", V(0, -0.8 * PX, -7.7 * PX), V(3, 1.8, 0.8), PX, PAL, "N", { front = { "nNN", "NNN" } })
		b:pixelBox("head", V(-0.6 * PX, -0.3 * PX, -8.15 * PX), V(0.6, 0.4, 0.1), PX, PAL, "X")
		b:pixelBox("head", V(0, -2.9 * PX, -7.55 * PX), V(0.4, 1.2, 0.1), PX, PAL, "N")
		b:pixelBox("head", V(0, -3.6 * PX, -7.55 * PX), V(2, 0.4, 0.1), PX, PAL, "N")
		-- orejitas redondas (cuadradas)
		for _, sx in ipairs({ -1, 1 }) do
			b:pixelBox("head", V(sx * 4.2 * PX, 6.6 * PX, 1 * PX), V(3, 3, 1.6), PX, PAL, "F", { front = { "FfF", "fdf", "FfF" } })
		end

		-- ojitos pequeños negros con brillo (parpadean)
		for _, n in ipairs({ "eyeL", "eyeR" }) do
			local sx = n == "eyeL" and -1 or 1
			b:pixelBox(n, V(0, 0, 0), V(1.4, 1.6, 0.3), PX, PAL, "K")
			b:pixelBox(n, V(-sx * 0.3 * PX, 0.4 * PX, -0.2 * PX), V(0.5, 0.5, 0.1), PX, PAL, "X")
		end

		-- gafas redondas de píxel: aros de montura con cristal
		for _, sx in ipairs({ -1, 1 }) do
			b:pixels("glasses", CF(sx * 2.45 * PX, 0, 0), PX * 0.9, {
				".QQQ.",
				"QGGGQ",
				"QGGGQ",
				"QGGGQ",
				".QQQ.",
			}, PAL, ".", 0.4 * PX)
			b:collect("glint", function()
				b:pixelBox("glasses", V(sx * 2.45 * PX - 0.7 * PX, 0.7 * PX, -0.4 * PX), V(1.2, 0.5, 0.1), PX, PAL, "X")
			end)
			-- patillas hasta las orejas
			b:pixelBox("glasses", V(sx * 5.2 * PX, 0.4 * PX, 3 * PX), V(0.4, 0.4, 6.2), PX, PAL, "Q")
		end
		b:pixelBox("glasses", V(0, 0.5 * PX, 0), V(0.9, 0.4, 0.4), PX, PAL, "Q")

		-- patas gruesas con almohadillas
		for _, n in ipairs({ "legFL", "legFR", "legBL", "legBR" }) do
			local back = n == "legBL" or n == "legBR"
			b:pixelBox(n, V(0, -4.2 * PX, back and 0.4 * PX or 0), V(4.6, 9, back and 5.4 or 4.6), PX, PAL, "F", {
				front = fur(5, 9, 20), left = fur(5, 9, 21), right = fur(5, 9, 22), back = fur(5, 9, 23),
			})
			b:pixelBox(n, V(0, -9.2 * PX, back and 0 or -0.6 * PX), V(5.2, 1.6, 5.8), PX, PAL, "F", { front = { "FfFfF", "FFFFF" } })
			b:pixelBox(n, V(0, -10.05 * PX, back and 0 or -0.6 * PX), V(3.6, 0.1, 4), PX, PAL, "B")
			for k = -1, 1 do
				b:pixelBox(n, V(k * 1.6 * PX, -9.6 * PX, (back and -2.9 or -3.5) * PX), V(1, 0.8, 0.3), PX, PAL, "d")
			end
		end

		b:collect("snow", function()
			b:emitter("root", CF(0, -0.47, 0.3) * A(-40, 0, 0), "snow", {
				Rate = 0, Speed = { 0.5, 1.2 }, SpreadAngle = { 45, 25 }, Acceleration = { 0, -2.5, 0 }, Lifetime = { 0.4, 0.8 },
			})
		end)
		b:collect("breath", function()
			b:emitter("head", CF(0, -0.02, -0.3) * A(-90, 0, 0), "smoke", {
				Rate = 0, Color = "#ffffff", Size = { 0.06, 0.18 }, Transparency = { 0.45, 1 }, Lifetime = { 0.4, 0.6 }, Speed = { 0.3, 0.5 },
			})
		end)
	end,


	init = function(fx, s)
		s.nextBreath = 1.2
		s.step = 0
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		-- paso de cuatro tiempos, pesado
		local ph = s.dist / 1.5 * math.pi * 2
		local air = clamp(s.airT * 5, 0, 1)
		local amp = 32 * m * (1 - air)
		p.legFL = CF(0, math.max(0, sin(ph)) * 0.05 * m, 0) * A(sin(ph) * amp, 0, 0)
		p.legBR = CF(0, math.max(0, sin(ph + 0.4)) * 0.05 * m, 0) * A(sin(ph + 0.4) * amp, 0, 0)
		p.legFR = CF(0, math.max(0, sin(ph + math.pi)) * 0.05 * m, 0) * A(sin(ph + math.pi) * amp, 0, 0)
		p.legBL = CF(0, math.max(0, sin(ph + math.pi + 0.4)) * 0.05 * m, 0) * A(sin(ph + math.pi + 0.4) * amp, 0, 0)
		-- balanceo de lado a lado típico del oso
		local sway = sin(ph)
		p.body = CF(0, abs(cos(ph)) * 0.025 * m, 0) * A(-air * 10, sway * 4 * m, sway * 4 * m - s.lean * 14)
		p.head = A(sin(ph * 2) * 3 * m + sin(t * 1.3) * 3, -sway * 8 * m + s.lean * 18 + sin(t * 0.6) * 10 * (1 - m), 0)
		p.glasses = CF(0, sin(ph * 2) * 0.004 * m, 0)
		p.scarf = A(-15 * m + sin(t * 10) * 8 * m, 30 + sin(t * 7) * 12 * m, 0)
		local blink = (t % 3.6) < 0.13 and 0.12 or 1
		fx:stretch("eyeL", V(1, blink, 1))
		fx:stretch("eyeR", V(1, blink, 1))
		local land = exp(-s.landT * 9)
		fx:stretch("body", V(1 + land * 0.12, 1 - land * 0.16, 1))
		fx:alpha("glint", 0.15 + 0.75 * (0.5 + 0.5 * sin(t * 1.7)))
		local step = math.floor(ph / math.pi)
		if m > 0.3 and step ~= s.step then
			s.step = step
			fx:emit("snow", 4)
		end
		if t > s.nextBreath then
			s.nextBreath = t + 1.6
			fx:emit("breath", 4)
		end
	end,

	onLand = function(fx)
		fx:emit("snow", 16)
	end,

	decor = {
		every = 0.75,
		life = 3.5,
		variants = 2,
		max = 40,
		build = function(b, v)
			local x = v == 1 and -0.22 or 0.22
			local col = "#bcd8e8"
			local cf = CF(x, 0.505, 0) * A(0, v == 1 and 6 or -6, 0)
			b:ellipsoid("root", V(0.24, 0.02, 0.22), cf * CF(0, 0, 0.03), col, "SmoothPlastic", 0.15)
			for i = -1.5, 1.5 do
				b:ellipsoid("root", V(0.06, 0.02, 0.07), cf * CF(i * 0.065, 0, -0.11 + abs(i) * 0.02), col, "SmoothPlastic", 0.15)
			end
		end,
	},
}
