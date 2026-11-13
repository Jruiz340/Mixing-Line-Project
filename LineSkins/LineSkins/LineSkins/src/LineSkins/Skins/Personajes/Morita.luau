--!nonstrict
-- Morita (estilo vóxel): una cocker spaniel dorada de pelaje rizado, orejas
-- largas y onduladas, ojitos dulces y pañoleta rosada. Trota feliz moviendo
-- la colita y las orejas; cuando se queda quieta se echa mirando hacia arriba
-- con su pelota de tenis al lado. Deja huellitas y corazones.
-- Hecha con cariño en memoria de Morita.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local grid, stamp, setPx = Builder.grid, Builder.stamp, Builder.setPx
local sin, cos, abs, clamp, exp = math.sin, math.cos, math.abs, math.clamp, math.exp

local PX = 0.035

local PAL = {
	B = { "#9a4a1c", "Fabric" }, -- pelaje cobrizo rojizo
	b = { "#7c3614", "Fabric" }, -- sombra de los rizos
	l = { "#b8622c", "Fabric" }, -- brillo de los rizos
	L = { "#d08a4c", "Fabric" }, -- puntas doradas de los rizos
	d = { "#5e260c", "Fabric" }, -- rizo profundo
	F = "#9e4b1d", -- pelo liso de la cara
	f = "#86401a", -- sombra de la cara
	M = "#a8541f", -- hocico
	E = "#3a1a0c", -- iris café oscuro
	K = "#140a06", -- pupila
	N = "#3a221c", -- nariz (café hígado)
	n = "#5a3a30",
	W = "#ffffff",
	T = "#f08a9c", -- lengua
	t = "#d86a80",
	m = "#4a2010", -- boca
	P = { "#f3b6d8", "Fabric" }, -- pañoleta rosada clara
	p = { "#e0408a", "Fabric" }, -- borde fucsia
	R = "#ff8fc2", r = "#e85a9c", -- moñitos
	Y = "#d8e86a", y = "#f4f7d8", -- pelota de tenis
}

local function hash(x, y, s)
	return bit32.bxor(x * 73856093, y * 19349663, s * 83492791)
end

-- pelo rizado: ondas diagonales + motas, para que se vea esponjoso
local function curls(w, h, seed, light)
	local rows = grid(w, h, light and "l" or "B")
	for y = 1, h do
		for x = 1, w do
			local wave = (x + math.floor(y / 2) + seed) % 4
			local r = hash(x, y, seed) % 7
			local ch
			if wave == 0 then
				ch = light and "L" or "l"
			elseif wave == 2 and r < 2 then
				ch = light and "B" or "b"
			elseif r == 5 and wave == 3 then
				ch = light and "L" or "d"
			end
			if ch then
				setPx(rows, x, y, ch)
			end
		end
	end
	return rows
end

-- mechones que cuelgan (flecos): rayas verticales irregulares
local function fringe(w, h, seed)
	local rows = grid(w, h, "l")
	for x = 1, w do
		local col = (hash(x, 0, seed) % 3 == 0) and "L" or ((x % 2 == 0) and "B" or "l")
		local len = h - (hash(x, 1, seed) % 2)
		for y = 1, len do
			setPx(rows, x, y, col)
		end
		if len < h then
			setPx(rows, x, h, ".")
		end
	end
	return rows
end

local function ear(b, sx, n1, n2, n3)
	-- oreja larguísima en tres tramos que nace alto en la cabeza:
	-- arriba pelo ondulado cobrizo, abajo rizos que se aclaran hasta dorado
	b:pixelBox(n1, V(sx * 1 * PX, -2 * PX, 0), V(2.5, 5, 5), PX, PAL, "B", {
		left = curls(5, 5, 11), right = curls(5, 5, 12), front = curls(3, 5, 13), back = curls(3, 5, 14),
	})
	b:pixelBox(n2, V(sx * 1.3 * PX, -2.5 * PX, 0.2 * PX), V(3, 5, 5.5), PX, PAL, "B", {
		left = curls(6, 5, 15), right = curls(6, 5, 16), front = curls(3, 5, 17), back = curls(3, 5, 18),
	})
	b:pixelBox(n3, V(sx * 1.5 * PX, -2.5 * PX, 0.4 * PX), V(3.4, 5, 6), PX, PAL, "l", {
		left = curls(6, 5, 19, true), right = curls(6, 5, 20, true), front = curls(3, 5, 21, true), back = curls(3, 5, 22, true),
	})
	-- puntas rizadas doradas que cuelgan
	for k = 0, 4 do
		local z = (-2.2 + k * 1.2) * PX
		local yy = (-5.4 - (k % 2) * 0.7) * PX
		b:pixelBox(n3, V(sx * (1.3 + (k % 2) * 0.4) * PX, yy, z), V(2.2, 1, 1.1), PX, PAL, k % 2 == 0 and "L" or "l")
	end
	-- rizos en relieve por fuera
	for k = 0, 2 do
		b:pixelBox(n1, V(sx * 2.4 * PX, (-1 - k * 1.5) * PX, (-1 + k) * PX), V(0.6, 1.2, 1.6), PX, PAL, k % 2 == 0 and "l" or "b")
		b:pixelBox(n2, V(sx * 2.9 * PX, (-1 - k * 1.5) * PX, (1 - k) * PX), V(0.6, 1.2, 1.6), PX, PAL, k % 2 == 0 and "L" or "l")
		b:pixelBox(n3, V(sx * 3.3 * PX, (-1 - k * 1.5) * PX, (-1 + k) * PX), V(0.6, 1.2, 1.6), PX, PAL, k % 2 == 0 and "L" or "l")
	end
	-- moñito rosado
	b:collect("bows", function()
		b:pixelBox(n1, V(sx * 2.45 * PX, -0.8 * PX, -0.6 * PX), V(0.5, 0.8, 0.8), PX, PAL, "r")
		b:pixelBox(n1, V(sx * 2.4 * PX, -0.6 * PX, -1.5 * PX), V(0.4, 1.4, 1.1), PX, PAL, "R")
		b:pixelBox(n1, V(sx * 2.4 * PX, -0.6 * PX, 0.3 * PX), V(0.4, 1.4, 1.1), PX, PAL, "R")
	end)
end

return {
	id = "morita",
	name = "Morita",
	theme = "Personajes",
	rarity = "Legendaria",
	description = "Morita, una cocker spaniel cobriza de orejas largas y rizadas, moñitos y pañoleta rosada. Trota feliz y deja corazones a su paso.",
	line = { color = "#b8622c", material = "SmoothPlastic" },
	estela = { color = { "#f3b6d8", "#c4703a" }, width = 0.55, life = 1.1, opacity = 0.45 },

	build = function(b)
		local bodyY = -0.5 + 6 * PX + 4 * PX
		b:bone("body", "root", V(0, bodyY, 0.12))
		b:bone("head", "body", V(0, 4.5 * PX, -8.5 * PX))
		b:bone("eyes", "head", V(0, 1.5 * PX, -3.65 * PX))
		b:bone("earL", "head", V(-4 * PX, 3.6 * PX, 0.8 * PX))
		b:bone("earR", "head", V(4 * PX, 3.6 * PX, 0.8 * PX))
		b:bone("ear2L", "earL", V(0, -4.5 * PX, 0))
		b:bone("ear2R", "earR", V(0, -4.5 * PX, 0))
		b:bone("ear3L", "ear2L", V(0, -4.5 * PX, 0))
		b:bone("ear3R", "ear2R", V(0, -4.5 * PX, 0))
		b:bone("tongue", "head", V(0, -3.2 * PX, -6 * PX))
		b:bone("bandana", "body", V(0, -1 * PX, -8.95 * PX))
		b:bone("tail", "body", V(0, 3 * PX, 7.5 * PX))
		b:bone("tail2", "tail", V(0, 0, 3.2 * PX))
		b:bone("tail3", "tail2", V(0, 0, 3.2 * PX))
		b:bone("legFL", "body", V(-2.75 * PX, -4 * PX, -5.5 * PX))
		b:bone("legFR", "body", V(2.75 * PX, -4 * PX, -5.5 * PX))
		b:bone("legBL", "body", V(-2.75 * PX, -4 * PX, 5 * PX))
		b:bone("legBR", "body", V(2.75 * PX, -4 * PX, 5 * PX))
		b:bone("ball", "root", V(0.24, -0.5 + 1.25 * PX, -0.42))

		-- cuerpo con rizos
		b:pixelBox("body", V(0, 0, 0), V(9, 8, 15), PX, PAL, "B", {
			left = curls(15, 8, 1), right = curls(15, 8, 2), top = curls(9, 15, 3), back = curls(9, 8, 4),
			front = curls(9, 8, 5), bottom = grid(9, 15, "L"),
		})
		-- lomo un poco más alto y redondeado
		b:pixelBox("body", V(0, 4.5 * PX, 1 * PX), V(7, 1, 12), PX, PAL, "B", { top = curls(7, 12, 6), left = curls(12, 1, 7) })
		-- pechera esponjosa
		b:pixelBox("body", V(0, -0.5 * PX, -8 * PX), V(7, 6, 2), PX, PAL, "l", { front = curls(7, 6, 8, true), left = curls(2, 6, 9, true) })
		-- flecos largos bajo la barriga (típicos del cocker)
		b:pixelBox("body", V(0, -5 * PX, 0.5 * PX), V(7.5, 2, 11), PX, PAL, "l", {
			left = fringe(11, 2, 1), right = fringe(11, 2, 2), front = fringe(7, 2, 3), back = fringe(7, 2, 4),
		})
		for k = 0, 5 do
			local z = (-4.5 + k * 1.8) * PX
			for _, sx in ipairs({ -1, 1 }) do
				b:pixelBox("body", V(sx * (2.8 - (k % 2) * 0.6) * PX, -6.4 * PX, z), V(1, 0.8, 1), PX, PAL, k % 2 == 0 and "L" or "l")
			end
		end

		-- cabeza
		b:pixelBox("head", V(0, 1 * PX, 0), V(8, 7, 7), PX, PAL, "F", {
			front = {
				"FFFFFFFF",
				"FfFFFFfF",
				"FFFFFFFF",
				"FFFFFFFF",
				"FFFFFFFF",
				"fFFFFFFf",
				"FFFFFFFF",
			},
			left = { "FFFFFFF", "FFFfFFF", "FFFFFFF", "FFFFFfF", "FFFFFFF", "FfFFFFF", "FFFFFFF" },
			right = { "FFFFFFF", "FFFfFFF", "FFFFFFF", "FfFFFFF", "FFFFFFF", "FFFFFfF", "FFFFFFF" },
			top = curls(8, 7, 22), back = curls(8, 7, 23),
		}, nil)
		-- copete rizado (la cabeza abovedada del cocker)
		b:pixelBox("head", V(0, 5 * PX, 0.5 * PX), V(6, 1, 5), PX, PAL, "l", { top = curls(6, 5, 24, true), front = { "lLlLlL" } })
		b:pixelBox("head", V(0, 5.8 * PX, 0.8 * PX), V(3.5, 0.6, 3), PX, PAL, "L")
		-- hocico dorado claro
		b:pixelBox("head", V(0, -1.5 * PX, -5 * PX), V(5, 4, 4.5), PX, PAL, "M", {
			front = {
				"MMMMM",
				"MMMMM",
				"MMmMM",
				"mmMmm",
			},
			left = { "MMMMM", "MMMMf", "MMMff", "mmmff" },
			top = { "MfMMM", "MMMMM", "MMMfM", "MMMMM", "MMMMM" },
		})
		-- nariz con brillo
		b:pixelBox("head", V(0, 0.2 * PX, -7.4 * PX), V(2.8, 1.8, 1.2), PX, PAL, "N", { front = { "NNN", "nNn" }, top = { "NnN", "NNN" } })
		b:pixelBox("head", V(-0.6 * PX, 0.75 * PX, -8.05 * PX), V(0.6, 0.4, 0.1), PX, PAL, "W")
		-- labios caídos a los lados
		b:pixelBox("head", V(-2.2 * PX, -3.3 * PX, -5 * PX), V(1, 1.4, 3.5), PX, PAL, "f")
		b:pixelBox("head", V(2.2 * PX, -3.3 * PX, -5 * PX), V(1, 1.4, 3.5), PX, PAL, "f")
		-- cejas marcadas (le dan esa mirada dulce)
		b:pixelBox("head", V(-2 * PX, 3.6 * PX, -3.4 * PX), V(2.6, 0.8, 0.8), PX, PAL, "F")
		b:pixelBox("head", V(2 * PX, 3.6 * PX, -3.4 * PX), V(2.6, 0.8, 0.8), PX, PAL, "F")

		-- ojos grandes y dulces (hueso propio para parpadear)
		for _, sx in ipairs({ -1, 1 }) do
			b:pixelBox("eyes", V(sx * 2 * PX, 0, 0), V(2.6, 2.6, 0.3), PX, PAL, "E")
			b:pixelBox("eyes", V(sx * 2 * PX, -0.1 * PX, -0.15 * PX), V(1.5, 1.6, 0.1), PX, PAL, "K")
			b:pixelBox("eyes", V(sx * 2 * PX - sx * 0.45 * PX, 0.55 * PX, -0.25 * PX), V(0.8, 0.8, 0.1), PX, PAL, "W")
			b:pixelBox("eyes", V(sx * 2 * PX + sx * 0.55 * PX, -0.65 * PX, -0.25 * PX), V(0.35, 0.35, 0.1), PX, PAL, "W")
			-- párpado de abajo, un poquito caído
			b:pixelBox("eyes", V(sx * 2.2 * PX, -1.45 * PX, -0.05 * PX), V(2.2, 0.35, 0.2), PX, PAL, "f")
		end

		-- orejas
		ear(b, -1, "earL", "ear2L", "ear3L")
		ear(b, 1, "earR", "ear2R", "ear3R")

		-- lengüita (sale al jadear)
		b:collect("tongue", function()
			b:pixelBox("tongue", V(0, -0.3 * PX, -0.6 * PX), V(1.8, 0.5, 2.2), PX, PAL, "T", { top = { "TtT", "TTT" } })
			b:pixelBox("tongue", V(0, -1.1 * PX, -1.6 * PX), V(1.6, 1.4, 0.5), PX, PAL, "T", { front = { "TtT", "TTT" } })
		end)

		-- pañoleta rosada con estampado
		b:pixelBox("body", V(0, 2.5 * PX, -7.2 * PX), V(8, 1.4, 3.5), PX, PAL, "P", { front = { "PPPPPPPP" }, top = { "pppppppp", "PPPPPPPP", "PPPPPPPP" } })
		b:pixels("bandana", A(-12, 0, 0) * A(0, 180, 0), PX, {
			"pPPPPPPPp",
			"pPPPPPPPp",
			".pPPPPPp.",
			".pPPPPPp.",
			"..pPPPp..",
			"...pPp...",
			"....p....",
		}, PAL, ".", 0.5 * PX)

		-- patas delanteras con flecos
		for _, n in ipairs({ "legFL", "legFR" }) do
			b:pixelBox(n, V(0, -3 * PX, 0), V(3, 6, 3), PX, PAL, "B", {
				front = curls(3, 6, 30), left = curls(3, 6, 31), right = curls(3, 6, 32), back = curls(3, 6, 33),
			})
			b:pixelBox(n, V(0, -2.8 * PX, 1.9 * PX), V(2.4, 4.5, 1.2), PX, PAL, "l", { back = fringe(2, 4, 5) })
			b:pixelBox(n, V(0, -5.6 * PX, -0.4 * PX), V(3.4, 1, 3.8), PX, PAL, "L", { top = { "L.L", "LLL", "LLL" }, front = { "LbLbL" } })
		end
		-- patas traseras
		for _, n in ipairs({ "legBL", "legBR" }) do
			b:pixelBox(n, V(0, -1 * PX, 0.5 * PX), V(3.5, 4, 4), PX, PAL, "B", { left = curls(4, 4, 34), right = curls(4, 4, 35), back = curls(3, 4, 36) })
			b:pixelBox(n, V(0, -4.3 * PX, 0.8 * PX), V(3, 3, 3), PX, PAL, "B", { left = curls(3, 3, 37), back = fringe(3, 3, 6) })
			b:pixelBox(n, V(0, -1.5 * PX, 2.8 * PX), V(2.6, 3.5, 1), PX, PAL, "l", { back = fringe(3, 3, 7) })
			b:pixelBox(n, V(0, -5.6 * PX, 0.4 * PX), V(3.4, 1, 3.8), PX, PAL, "L", { top = { "L.L", "LLL", "LLL" } })
		end
		-- colita larga, emplumada y rizada (tres tramos, como las orejas)
		b:pixelBox("tail", V(0, 0, 1.6 * PX), V(2.2, 2.2, 3.4), PX, PAL, "B", { top = curls(2, 3, 40), left = curls(3, 2, 41) })
		b:pixelBox("tail", V(0, -1.6 * PX, 1.8 * PX), V(2, 1.4, 3), PX, PAL, "l", { left = fringe(3, 1, 42), right = fringe(3, 1, 43) })
		b:pixelBox("tail2", V(0, 0, 1.6 * PX), V(2.6, 2.6, 3.4), PX, PAL, "B", { top = curls(3, 3, 44), left = curls(3, 3, 45), right = curls(3, 3, 46) })
		b:pixelBox("tail2", V(0, -2 * PX, 1.8 * PX), V(2.4, 1.8, 3.2), PX, PAL, "l", { left = fringe(3, 2, 47), right = fringe(3, 2, 48), back = fringe(2, 2, 49) })
		b:pixelBox("tail3", V(0, 0, 1.6 * PX), V(3, 3, 3.4), PX, PAL, "l", { top = curls(3, 3, 50, true), left = curls(3, 3, 51, true), right = curls(3, 3, 52, true), back = curls(3, 3, 53, true) })
		b:pixelBox("tail3", V(0, -2.2 * PX, 1.6 * PX), V(2.6, 1.8, 3), PX, PAL, "L", { left = fringe(3, 2, 54), right = fringe(3, 2, 55) })
		-- rizos sueltos en la punta
		for k = 0, 3 do
			b:pixelBox("tail3", V(((k % 2) - 0.5) * 1.6 * PX, (0.8 - k * 0.9) * PX, (3.6 + (k % 2) * 0.5) * PX), V(1.2, 1.1, 1.1), PX, PAL, k % 2 == 0 and "L" or "l")
		end
		for k = 0, 2 do
			b:pixelBox("tail2", V(((k % 2) - 0.5) * 2.8 * PX, (-0.5 - k * 0.6) * PX, (0.8 + k * 1.2) * PX), V(0.6, 1.2, 1.2), PX, PAL, k % 2 == 0 and "L" or "l")
		end

		-- pelota de tenis (aparece cuando se echa a descansar)
		b:collect("ball", function()
			b:pixelBox("ball", V(0, 0, 0), V(2.5, 2.5, 2.5), PX, PAL, "Y", {
				front = { "YYY", "yYy", "YYY" }, left = { "YYy", "YyY", "yYY" }, top = { "yYY", "YyY", "YYy" },
			})
		end)

		b:collect("hearts", function()
			b:emitter("head", CF(0, 7 * PX, 0), "sparkle", {
				Rate = 0, Color = { "#ff6fb0", "#ffc0dc" }, Size = { 0.16, 0.12, 0 }, Speed = { 0.4, 0.8 },
				SpreadAngle = { 25, 25 }, Acceleration = { 0, 0.6, 0 }, Lifetime = { 1, 1.4 }, LightEmission = 0.4,
			})
		end)
		b:collect("dust", function()
			b:emitter("root", CF(0, -0.48, 0.3), "dust", { Color = "#e6d2b4" })
		end)
	end,

	init = function(fx, s)
		s.step = 0
		s.nextHeart = 2
		s.tiltT = 0
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		local air = clamp(s.airT * 5, 0, 1)
		-- trote alegre
		local ph = s.dist / 1.0 * math.pi * 2
		local sw = sin(ph)
		local amp = 38 * m * (1 - air)
		-- echada (cuando está quieta): como en su foto, mirando hacia arriba
		local lie = clamp(1 - m * 2.5, 0, 1)
		lie = lie * lie * (3 - 2 * lie)

		local bob = abs(sin(ph)) * 0.03 * m
		p.body = CF(0, bob - lie * 5 * PX, 0) * A(-3 * m - air * 8 + lie * 2, 0, -s.lean * 12)

		p.legFL = A(sw * amp - lie * 85, 0, -lie * 4)
		p.legFR = A(-sw * amp - lie * 85, 0, lie * 4)
		p.legBL = A(-sw * amp - lie * 75, 0, -lie * 8)
		p.legBR = A(sw * amp - lie * 75, 0, lie * 8)

		-- cabeza: en reposo la inclina con ternura de vez en cuando
		local tilt = sin(t * 0.45) * 0.5 + 0.5
		p.head = A(-lie * 18 + sin(t * 1.3) * 3 + sin(ph * 2) * 3 * m, s.lean * 15 + lie * 8 + sin(t * 0.5) * 6 * (1 - m), lie * (8 + tilt * 10) + sin(t * 0.9) * 2)

		-- orejas: se balancean con el trote y con retraso en la punta
		local flap = sin(ph * 2) * 5 * m
		p.earL = A(-5 * m + flap * 0.5, 0, -2 - flap - s.lean * 6 + lie * 3)
		p.earR = A(-5 * m + flap * 0.5, 0, 2 + flap - s.lean * 6 - lie * 3)
		local lag = sin(ph * 2 - 0.8) * 7 * m
		p.ear2L = A(-6 * m, 0, -lag - 1)
		p.ear2R = A(-6 * m, 0, lag + 1)
		local lag2 = sin(ph * 2 - 1.6) * 8 * m
		p.ear3L = A(-5 * m + lie * 10, 0, -lag2 - 1)
		p.ear3R = A(-5 * m + lie * 10, 0, lag2 + 1)

		-- colita: mueve rápido de felicidad
		-- colita: la lleva alegre hacia arriba y la mueve, las puntas con retraso
		local wf = t * (11 + 3 * m)
		p.tail = A(-28 + 22 * lie, sin(wf) * (22 + 8 * m), 0)
		p.tail2 = A(8 + 6 * lie, sin(wf - 0.7) * 18, 0)
		p.tail3 = A(14 + 6 * lie, sin(wf - 1.4) * 22, 0)
		p.bandana = A(sin(ph) * 6 * m - 8 * m + sin(t * 2) * 2, 0, sin(t * 1.5) * 3)

		-- jadeo al correr
		local pant = (m > 0.4 or (t % 9) < 4) and 1 or 0
		p.tongue = CF(0, -sin(t * 9) * 0.004 * pant, 0) * A(10 * pant, 0, 0)
		fx:alpha("tongue", pant > 0 and 0 or 1)
		-- pelota solo cuando descansa
		fx:alpha("ball", lie > 0.6 and 0 or 1)
		p.ball = A(0, t * 15, 0)

		local blink = (t % 3.6) < 0.13 and 0.12 or 1
		fx:stretch("eyes", V(1, blink, 1))
		local land = exp(-s.landT * 9)
		fx:stretch("body", V(1 + land * 0.08, 1 - land * 0.1, 1))

		-- corazoncitos de vez en cuando
		if t > s.nextHeart then
			s.nextHeart = t + 3.5
			fx:emit("hearts", 2)
		end
		local step = math.floor(ph / math.pi)
		if m > 0.3 and step ~= s.step then
			s.step = step
			fx:emit("dust", 2)
		end
	end,

	onTurn = function(fx)
		fx:emit("hearts", 3)
	end,

	onLand = function(fx)
		fx:emit("dust", 10)
	end,

	decor = {
		every = 0.8,
		life = 3.6,
		variants = 2,
		max = 36,
		build = function(b, v)
			local x = v == 1 and -0.13 or 0.13
			b:bone("pw", "root", CF(x, 0.505, 0) * A(0, v == 1 and 6 or -6, 0))
			local paw = {
				".D.D.",
				"D.D.D",
				".....",
				".DDD.",
				"DDDDD",
				".DDD.",
			}
			b:pixels("pw", CFrame.fromMatrix(V(), V(1, 0, 0), V(0, 0, -1)), 0.03, paw, { D = "#8a4a24" }, ".", 0.01)
		end,
	},
}
