--!nonstrict
-- Pareja de Gala (estilo vóxel): él con traje oscuro, camisa negra, pelo
-- oscuro, barba corta y una sonrisa enorme; ella con sombrero negro de ala
-- plana y cadena dorada, aretes de aro, cruz al cuello, blazer blanco largo,
-- top cruzado vino metalizado, pantalón ancho de satín vino y plataformas.
-- Van cogidos de la mano. Cuando están quietos bailan despacio y, de vez en
-- cuando (y en los giros), él la hace dar una vuelta.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local grid, stamp = Builder.grid, Builder.stamp
local sin, cos, abs, clamp, exp = math.sin, math.cos, math.abs, math.clamp, math.exp

local PX = 0.036 -- tamaño de un "píxel" de los personajes
local EPX = 0.02 -- píxel fino (aretes, cruz)
local SEP = 0.29 -- separación de cada uno respecto al centro de la línea

local PAL = {
	-- él
	S = "#d29a7c", s = "#b98064", n = "#bd8467", f = "#dc9282", N = "#3b2418",
	I = "#6f645c", i = "#8e837a",
	H = "#2a1c14", h = "#3d2a1e",
	D = "#2c1f18", d = "#47322a",
	E = "#f4f0ea", K = "#1a120d",
	W = "#f7f3ea", m = "#6b2a24",
	J = { "#252a46", "Fabric" }, j = { "#1b1f36", "Fabric" }, l = { "#323a62", "Fabric" },
	k = { "#141219", "Fabric" }, o = "#5a5d70", b = "#9a2c2c",
	P = { "#222641", "Fabric" }, p = { "#1a1d33", "Fabric" },
	Z = "#0f0e13", z = "#3b3947",
	-- ella
	L = "#dca585", c = "#c48b6d", q = "#dd8f84", M = "#b65a66", e = "#1f120d", B = "#3a2016",
	r = "#3a2418", R = "#56362a",
	T = "#151318", t = "#29252e", G = { "#d8b65c", "Metal" }, g = { "#a8893c", "Metal" },
	O = { "#efe3bd", "Metal" }, y = { "#e3c25e", "Metal" },
	A = "#f4f1eb", a = "#dcd6cd", w = "#c9c2b8",
	X = { "#8e1f45", "Foil" }, x = { "#b8406a", "Foil" },
	U = "#86203f", u = "#a83a5e", v = "#6a1430",
}

---------------------------------------------------------------- él

local function hisHead()
	return {
		front = {
			"HHhHHHHhHH",
			"HHHHHHHHHH",
			"HSSSSSSSSH",
			"SHHhSShHHS",
			"SSSSSSSSSS",
			"SfSSnnSSfS",
			"DSSnnnnSSD",
			"DDDdDDdDDD",
			"DDmWWWWmDD",
			"DDDdIIdDDD",
		},
		left = {
			"HHHHHHHHH",
			"HHHHHHHHH",
			"SSSHHHHHH",
			"SSSSHHHHH",
			"SSSSSHHHH",
			"SSSSSHHHH",
			"DSSSSdHHH",
			"DDDDDdHHH",
			"DDDDDDdHh",
			"IDDDDDSSS",
		},
		back = {
			"HHhHHHHhHH",
			"HHHHHHHHHH",
			"HhHHHHHHhH",
			"HHHHhHHHHH",
			"HHHHHHHHHH",
			"HHhHHHHhHH",
			"HHHHHHHHHH",
			"hHHHHHHHHh",
			"SSSSSSSSSS",
			"SsSSSSSSsS",
		},
		top = {
			"HhHHHHHHhH",
			"HHHHhHHHHH",
			"HHHHHHHhHH",
			"HhHHHHHHHH",
			"HHHHHhHHHH",
			"HHhHHHHHhH",
			"HHHHHHHHHH",
			"HHHhHHhHHH",
			"HHHHHHHHHH",
		},
		bottom = grid(10, 9, "S"),
	}
end

local function hisBody()
	local front = {
		"JJkSSSSkJJ",
		"JlkkSSkklJ",
		"JllkkkkllJ",
		"JJllkkllJJ",
		"JJJlkklJJJ",
		"JJJJkkJJJJ",
		"JJJJoJJJJJ",
		"JJJJJJJJJJ",
		"JjjJoJJjjJ",
		"JJJJJJJJJJ",
		"jJJJkkJJJj",
	}
	local back = grid(10, 11, "J")
	stamp(back, 1, 1, "JJJkkkkJJJ")
	for y = 2, 11 do
		stamp(back, 5, y, "j")
	end
	stamp(back, 5, 10, "jj")
	stamp(back, 5, 11, "jj")
	local side = grid(6, 11, "J")
	for y = 1, 11 do
		stamp(side, 6, y, "j")
	end
	stamp(side, 1, 1, "JJkkJJ")
	stamp(side, 2, 9, "jjj")
	local top = {
		"JJJkSSkJJJ",
		"JJJkSSkJJJ",
		"JJJkkkkJJJ",
		"JJJJJJJJJJ",
		"JJJJJJJJJJ",
		"JJJJJJJJJJ",
	}
	return { front = front, back = back, left = side, right = side, top = top }
end

local function hisArm(bracelet)
	local function face(shade)
		local f = grid(3, 11, "J")
		if shade then
			for y = 1, 8 do
				stamp(f, 3, y, "j")
			end
		end
		stamp(f, 1, 4, "jJj")
		stamp(f, 1, 9, bracelet and "kbk" or "kkk")
		stamp(f, 1, 10, "SSS")
		stamp(f, 1, 11, "SsS")
		return f
	end
	return { front = face(false), back = face(true), left = face(false), right = face(true), top = grid(3, 3, "J"), bottom = grid(3, 3, "S") }
end

local function hisLeg()
	local function face(crease)
		local f = grid(4, 11, "P")
		if crease then
			for y = 1, 8 do
				stamp(f, crease, y, "p")
			end
		end
		stamp(f, 1, 9, "pppp")
		stamp(f, 1, 10, "ZZZZ")
		stamp(f, 1, 11, "ZzZZ")
		return f
	end
	return { front = face(2), back = face(3), left = face(nil), right = face(nil), bottom = grid(4, 4, "Z") }
end

---------------------------------------------------------------- ella

local function herHead()
	return {
		front = {
			"rrrrrrrrr",
			"rLLLLLLLr",
			"rBBBLBBBr",
			"rLLLLLLLr",
			"rLLLLLLLr",
			"LcLLcLLcL",
			"LqMLLLMqL",
			"LLLMMMLLL",
			"cLLLLLLLc",
		},
		left = {
			"rrrrrrrr",
			"LLrrrrrr",
			"LLLrrRrr",
			"LLLLrrrr",
			"LLLLrrRr",
			"LLLLcLrr",
			"LLLLLLrr",
			"LLLLLLLr",
			"cLLLLLLL",
		},
		back = {
			"rrrrrrrrr",
			"rrRrrrRrr",
			"rrrrRrrrr",
			"rRrrrrrRr",
			"rrrrrrrrr",
			"rrrRrRrrr",
			"rrrrrrrrr",
			"LLrrrrrLL",
			"LLLLLLLLL",
		},
		top = grid(9, 8, "r"),
		bottom = grid(9, 8, "L"),
	}
end

local function herBody()
	local front = {
		"AALLLLLAA",
		"AaXLLLXaA",
		"AaXLLLXaA",
		"AaXXLXXaA",
		"AaxXXXxaA",
		"AaXXxXXaA",
		"AaLLLLLaA",
		"AavvvvvaA",
		"AaUuUUUaA",
		"AaUUUuUaA",
	}
	local back = grid(9, 10, "A")
	for y = 2, 10 do
		stamp(back, 5, y, "a")
	end
	stamp(back, 1, 7, "aAAAAAAAa")
	local side = grid(5, 10, "A")
	for y = 1, 10 do
		stamp(side, 5, y, "a")
	end
	stamp(side, 3, 7, "w")
	local top = {
		"AALLLLLAA",
		"AALLLLLAA",
		"AALLLLLAA",
		"AAAAAAAAA",
		"AAAAAAAAA",
	}
	return { front = front, back = back, left = side, right = side, top = top }
end

local function herArm(ring)
	local function face(shade, outer)
		local f = grid(3, 10, "A")
		if shade then
			for y = 1, 7 do
				stamp(f, 3, y, "a")
			end
		end
		stamp(f, 1, 5, "aAa")
		stamp(f, 1, 8, "waw")
		stamp(f, 1, 9, "LLL")
		stamp(f, 1, 10, (ring and outer) and "LyL" or "LcL")
		return f
	end
	return { front = face(false, true), back = face(true, false), left = face(false, true), right = face(true, true), top = grid(3, 3, "A"), bottom = grid(3, 3, "L") }
end

local function satin(w, h, seed)
	local f = grid(w, h, "U")
	for y = 1, h do
		for x = 1, w do
			local hsh = bit32.bxor(x * 73 + seed * 31, y * 151 + seed * 17) % 11
			if (x + seed) % 3 == 0 and hsh < 7 then
				stamp(f, x, y, "u")
			elseif hsh == 0 then
				stamp(f, x, y, "v")
			end
		end
	end
	return f
end

local function hatCrown(w)
	local band = {}
	for x = 1, w do
		band[x] = x % 2 == 1 and "G" or "g"
	end
	local f = grid(w, 4, "T")
	stamp(f, 2, 1, "t")
	stamp(f, w - 1, 2, "t")
	stamp(f, 1, 3, table.concat(band))
	return f
end

---------------------------------------------------------------- skin

return {
	id = "pareja_gala",
	name = "Pareja de Gala",
	theme = "Personajes",
	rarity = "Legendaria",
	description = "Él de traje oscuro y barba con su gran sonrisa; ella con sombrero de ala plana, aretes de aro, blazer blanco y satín vino. Van de la mano, bailan cuando se detienen y en los giros él la hace dar una vuelta.",
	line = { color = "#8e1f45", material = "SmoothPlastic" },
	estela = { color = { "#b8406a", "#d8b65c" }, width = 0.9, opacity = 0.42 },

	build = function(b)
		local hip = -0.5 + 11 * PX

		------------------------------------------------ él (a la derecha de la pareja = +X)
		b:bone("him", "root", V(SEP, 0, 0))
		b:bone("mBody", "him", V(0, hip, 0))
		b:bone("mHead", "mBody", V(0, 11 * PX, 0))
		b:bone("mEyes", "mHead", V(0, 5 * PX, -4.5 * PX))
		b:bone("mArmL", "mBody", V(-6.5 * PX, 10 * PX, 0))
		b:bone("mArmR", "mBody", V(6.5 * PX, 10 * PX, 0))
		b:bone("mLegL", "him", V(-2.5 * PX, hip, 0))
		b:bone("mLegR", "him", V(2.5 * PX, hip, 0))

		local leg = hisLeg()
		for _, n in ipairs({ "mLegL", "mLegR" }) do
			b:pixelBox(n, V(0, -5.5 * PX, 0), V(4, 11, 4), PX, PAL, "P", leg)
			-- punta del zapato y brillo
			b:pixelBox(n, V(0, -10.3 * PX, -2.6 * PX), V(4, 1.4, 1.4), PX, PAL, "Z", { top = { "zZZz" } })
			-- dobladillo del pantalón
			b:pixelBox(n, V(0, -8.6 * PX, 0), V(4.3, 0.6, 4.3), PX, PAL, "p")
		end

		b:pixelBox("mBody", V(0, 5.5 * PX, 0), V(10, 11, 6), PX, PAL, "J", hisBody())
		-- solapas en relieve y cuello de la camisa
		b:pixelBox("mBody", V(-2.2 * PX, 7.5 * PX, -3.15 * PX), V(1.2, 4, 0.4), PX, PAL, "l")
		b:pixelBox("mBody", V(2.2 * PX, 7.5 * PX, -3.15 * PX), V(1.2, 4, 0.4), PX, PAL, "l")
		b:pixelBox("mBody", V(-1.6 * PX, 10.6 * PX, -2.8 * PX), V(1.4, 0.8, 1), PX, PAL, "k")
		b:pixelBox("mBody", V(1.6 * PX, 10.6 * PX, -2.8 * PX), V(1.4, 0.8, 1), PX, PAL, "k")
		-- hombreras
		b:pixelBox("mBody", V(-4.6 * PX, 10.6 * PX, 0), V(1.6, 0.8, 6.2), PX, PAL, "J")
		b:pixelBox("mBody", V(4.6 * PX, 10.6 * PX, 0), V(1.6, 0.8, 6.2), PX, PAL, "J")

		-- cabeza
		b:pixelBox("mHead", V(0, 5 * PX, 0), V(10, 10, 9), PX, PAL, "S", hisHead())
		-- copete con volumen
		b:pixelBox("mHead", V(0, 10.5 * PX, -0.3 * PX), V(10.4, 1.2, 9.4), PX, PAL, "H", {
			front = { "HhHHhHHHhH" }, top = { "HHhHHHHhHH", "HHHHhHHHHH", "HhHHHHhHHH", "HHHHHHHHHH", "HHHhHHHHhH", "HHHHHHHHHH", "HhHHHhHHHH", "HHHHHHHHHH", "HHHHhHHHHH" },
		})
		b:pixelBox("mHead", V(-2 * PX, 11.4 * PX, -1.5 * PX), V(5, 0.8, 4), PX, PAL, "h")
		-- orejas, nariz, bigote y barba en relieve
		b:pixelBox("mHead", V(-5.4 * PX, 5 * PX, 0.5 * PX), V(0.8, 2, 1.2), PX, PAL, "s")
		b:pixelBox("mHead", V(5.4 * PX, 5 * PX, 0.5 * PX), V(0.8, 2, 1.2), PX, PAL, "s")
		b:pixelBox("mHead", V(0, 4.2 * PX, -4.85 * PX), V(2.4, 2, 0.8), PX, PAL, "S", { bottom = { "nn" }, front = { "SS", "nn" } })
		b:pixelBox("mHead", V(0, 2.55 * PX, -4.75 * PX), V(7, 0.7, 0.5), PX, PAL, "D")
		b:pixelBox("mHead", V(0, -0.5 * PX, -2.6 * PX), V(8, 1, 4), PX, PAL, "D", { front = { "DdDIiDdD" }, bottom = { "DDdIIdDD", "DDDiIDDD", "DdDDDDdD", "DDDDDDDD" } })
		-- ojos (capa aparte para poder parpadear): sonrisa con ojos achinados
		b:pixels("mEyes", CFrame.fromMatrix(V(), V(-1, 0, 0), V(0, 1, 0)), PX, {
			".KKK..KKK.",
			".ENE..ENE.",
		}, PAL, ".", 0.25 * PX)

		-- brazos (manilla roja en la mano derecha)
		b:pixelBox("mArmL", V(0, -4.5 * PX, 0), V(3, 11, 3), PX, PAL, "J", hisArm(false))
		b:pixelBox("mArmR", V(0, -4.5 * PX, 0), V(3, 11, 3), PX, PAL, "J", hisArm(true))

		------------------------------------------------ ella (a la izquierda = -X)
		b:bone("her", "root", V(-SEP, 0, 0))
		b:bone("wBody", "her", V(0, hip, 0))
		b:bone("wCoat", "wBody", V(0, 0, 0))
		b:bone("wHead", "wBody", V(0, 10 * PX, 0))
		b:bone("wEyes", "wHead", V(0, 5 * PX, -4 * PX))
		b:bone("wHat", "wHead", V(0, 8 * PX, 0))
		b:bone("wEarL", "wHead", V(-4.6 * PX, 3.4 * PX, 0.4 * PX))
		b:bone("wEarR", "wHead", V(4.6 * PX, 3.4 * PX, 0.4 * PX))
		b:bone("wArmL", "wBody", V(-6 * PX, 9 * PX, 0))
		b:bone("wArmR", "wBody", V(6 * PX, 9 * PX, 0))
		b:bone("wLegL", "her", V(-2.5 * PX, hip, 0))
		b:bone("wLegR", "her", V(2.5 * PX, hip, 0))

		-- pantalón ancho de satín con bota acampanada y plataformas negras
		for i, n in ipairs({ "wLegL", "wLegR" }) do
			b:pixelBox(n, V(0, -3 * PX, 0), V(4, 6, 4), PX, PAL, "U", {
				front = satin(4, 6, i), back = satin(4, 6, i + 2), left = satin(4, 6, i + 4), right = satin(4, 6, i + 6),
			})
			b:pixelBox(n, V(0, -8 * PX, 0), V(5, 4, 5), PX, PAL, "U", {
				front = { "UuUvU", "uUUvU", "UuUUv", "vvvvv" }, back = satin(5, 4, i + 8), left = { "UUuUv", "UuUUv", "uUUvU", "vvvvv" },
			})
			b:pixelBox(n, V(0, -10.5 * PX, -0.4 * PX), V(4, 1, 4.4), PX, PAL, "T", { front = { "tTTt" } })
			b:pixelBox(n, V(0, -10.5 * PX, -2.9 * PX), V(3, 1, 1), PX, PAL, "T", { top = { "tTt" } })
		end

		-- torso: blazer blanco abierto, top vino, ombligo al aire y pretina alta
		b:pixelBox("wBody", V(0, 5 * PX, 0), V(9, 10, 5), PX, PAL, "A", herBody())
		-- cadenita con cruz dorada (píxel fino)
		b:pixels("wBody", CFrame.fromMatrix(V(0, 7.6 * PX, -2.5 * PX), V(-1, 0, 0), V(0, 1, 0)), EPX, {
			"y...y",
			".y.y.",
			"..y..",
			".yyy.",
			"..y..",
			"..y..",
		}, PAL, ".", 0.5 * EPX)
		-- solapas del blazer
		b:pixelBox("wBody", V(-2.9 * PX, 7.2 * PX, -2.65 * PX), V(1, 5, 0.4), PX, PAL, "a")
		b:pixelBox("wBody", V(2.9 * PX, 7.2 * PX, -2.65 * PX), V(1, 5, 0.4), PX, PAL, "a")
		-- faldones largos del blazer (abiertos por delante)
		b:pixelBox("wCoat", V(0, -3 * PX, 0.1 * PX), V(10, 6, 6), PX, PAL, "A", {
			front = { "AaUuUUUUaA", "AaUUuUUUaA", "AaUUUUuUaA", "AaUuUUUUaA", "AaUUUuUUaA", "AwvvvvvvwA" },
			left = { "AAAAAa", "AAAAAa", "AAAAAa", "AAaAAa", "AAAAAa", "wwwwww" },
			back = { "AAAAaAAAAA", "AAAAaAAAAA", "AAAAaAAAAA", "AAAAaaAAAA", "AAAA..AAAA", "wwww..wwww" },
		})

		-- cabeza
		b:pixelBox("wHead", V(0, 4.5 * PX, 0), V(9, 9, 8), PX, PAL, "L", herHead())
		-- moño bajo y mechón suelto
		b:pixelBox("wHead", V(0, 2.5 * PX, 4.8 * PX), V(4, 3, 1.6), PX, PAL, "r", { back = { "rRrr", "RrrR", "rrRr" }, top = { "rRrR", "Rrrr" } })
		b:pixelBox("wHead", V(-4.75 * PX, 3 * PX, 1.6 * PX), V(0.6, 5, 1), PX, PAL, "r", { left = { "R", "r", "r", "R", "r" } })
		-- nariz
		b:pixelBox("wHead", V(0, 3.4 * PX, -4.25 * PX), V(1.2, 1.8, 0.5), PX, PAL, "L", { bottom = { "c" }, front = { "L", "c" } })
		-- ojos con pestañas (capa aparte para parpadear)
		b:pixels("wEyes", CFrame.fromMatrix(V(), V(-1, 0, 0), V(0, 1, 0)), PX, {
			".eee.eee.",
			".ENE.ENE.",
		}, PAL, ".", 0.25 * PX)

		-- sombrero de ala plana con cadena dorada
		b:pixelBox("wHat", V(0, 0, 0), V(15, 1, 14), PX, PAL, "T", {
			top = {
				"TTTTTTTTTTTTTTT",
				"TTTtTTTTTTTtTTT",
				"TTTTTTTTTTTTTTT",
				"TTTTTTTTTTTTTTT",
				"TTtTTTTTTTTTtTT",
				"TTTTTTTTTTTTTTT",
				"TTTTTTTTTTTTTTT",
				"TTTTTTTTTTTTTTT",
				"TTTTTTTTTTTTTTT",
				"TTtTTTTTTTTTtTT",
				"TTTTTTTTTTTTTTT",
				"TTTTTTTTTTTTTTT",
				"TTTtTTTTTTTtTTT",
				"TTTTTTTTTTTTTTT",
			},
			front = { "tTTTTTTTTTTTTTt" },
			left = { "tTTTTTTTTTTTTt" },
		})
		b:pixelBox("wHat", V(0, 2.5 * PX, 0), V(10, 4, 9), PX, PAL, "T", {
			front = hatCrown(10), back = hatCrown(10), left = hatCrown(9),
			top = { "TTTTTTTTTT", "TTTTTTTTTT", "TTTtttTTTT", "TTttttttTT", "TTTttttTTT", "TTttttttTT", "TTTtttTTTT", "TTTTTTTTTT", "TTTTTTTTTT" },
		})

		-- aretes de aro grandes (girados para verse de frente y de lado)
		local hoop = {
			"..O..",
			".OyO.",
			"O...O",
			"y...y",
			"O...O",
			"y...y",
			".OyO.",
		}
		b:pixels("wEarL", CFrame.fromMatrix(V(0, -3.5 * EPX, 0), V(-0.5, 0, 0.866), V(0, 1, 0)), EPX, hoop, PAL, ".", 0.7 * EPX)
		b:pixels("wEarR", CFrame.fromMatrix(V(0, -3.5 * EPX, 0), V(-0.5, 0, -0.866), V(0, 1, 0)), EPX, hoop, PAL, ".", 0.7 * EPX)

		-- brazos: mangas blancas con puño de vuelo, anillo en la mano izquierda
		b:pixelBox("wArmL", V(0, -4 * PX, 0), V(3, 10, 3), PX, PAL, "A", herArm(true))
		b:pixelBox("wArmR", V(0, -4 * PX, 0), V(3, 10, 3), PX, PAL, "A", herArm(false))
		for _, n in ipairs({ "wArmL", "wArmR" }) do
			b:pixelBox(n, V(0, -6.6 * PX, 0), V(3.6, 0.8, 3.6), PX, PAL, "A", { front = { "AaAa" }, left = { "aAaA" } })
		end

		------------------------------------------------ efectos
		b:collect("hearts", function()
			b:emitter("root", CF(0, 0.05, -0.05), "sparkle", {
				Rate = 0, Color = { "#ff5f8f", "#ffc0d4" }, Size = { 0.16, 0.12, 0 }, Speed = { 0.4, 0.8 },
				SpreadAngle = { 20, 20 }, Acceleration = { 0, 0.6, 0 }, Lifetime = { 1, 1.4 }, LightEmission = 0.4,
			})
		end)
		b:collect("glitter", function()
			b:emitter("wBody", CF(0, 4 * PX, 0), "sparkle", {
				Rate = 0, Color = { "#d8b65c", "#ff9cc4" }, Size = { 0.1, 0.07, 0 }, Speed = { 0.6, 1.2 },
				SpreadAngle = { 180, 30 }, Lifetime = { 0.5, 0.9 }, LightEmission = 0.8, Drag = 3,
			})
		end)
		b:collect("dust", function()
			b:emitter("root", CF(0, -0.48, 0.12), "dust", { Color = "#d9cbb6", Size = { 0.16, 0.36 } })
		end)
	end,

	init = function(fx, s)
		s.step = 0
		s.nextHeart = 2.5
		s.twirlT = -10
		s.nextTwirl = 1
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		local air = clamp(s.airT * 5, 0, 1)
		local ph = s.dist / 1.0 * math.pi * 2
		local sw = sin(ph)
		local sw2 = sin(ph + 0.25) -- ella va un pelito desfasada
		local amp = 34 * m * (1 - air)

		-- quietos: se miran un poco y bailan despacio
		local d = clamp(1 - m * 2.5, 0, 1)
		d = d * d * (3 - 2 * d)
		if d > 0.8 and t > s.nextTwirl and t - s.twirlT > 2 then
			s.twirlT = t
			s.nextTwirl = t + 7
			fx:emit("glitter", 10)
		end
		local tw = clamp((t - s.twirlT) / 1.3, 0, 1)
		local spin = 360 * tw * tw * (3 - 2 * tw)
		local raise = sin(tw * math.pi)
		raise = raise * raise * (3 - 2 * raise)

		local beat = t * 1.7
		local sway = sin(beat) * d
		local face = 20 * d * (1 - raise)
		p.him = CF(sway * 0.02, 0, 0) * A(0, face, 0)
		p.her = CF(sway * 0.02, 0, 0) * A(0, -face + spin, 0)

		-- cuerpos: rebote al caminar, balanceo de baile, inclinación en los giros
		local bob = abs(cos(ph)) * 0.018 * m
		p.mBody = CF(0, bob, 0) * A(-3 * m, 0, -s.lean * 10 + sway * 4)
		p.wBody = CF(0, abs(cos(ph + 0.25)) * 0.018 * m, 0) * A(-2 * m, 0, -s.lean * 10 + sway * 4)
		p.wCoat = A(6 * m + abs(sw2) * 4 * m, 0, 0)

		-- piernas
		p.mLegL = A(sw * amp, 0, 0)
		p.mLegR = A(-sw * amp, 0, 0)
		p.wLegL = A(sw2 * amp * 0.85, 0, 0)
		p.wLegR = A(-sw2 * amp * 0.85, 0, 0)
		-- en el baile van dando pasitos de lado
		local step = sin(beat) * 8 * d
		p.mLegL = p.mLegL * A(0, 0, -step - 3 * d)
		p.mLegR = p.mLegR * A(0, 0, -step + 3 * d)
		p.wLegL = p.wLegL * A(0, 0, -step - 3 * d)
		p.wLegR = p.wLegR * A(0, 0, -step + 3 * d)

		-- brazos sueltos (él derecho, ella izquierdo)
		p.mArmR = A(-sw * amp * 0.8 - 30 * air - 8 * d, 0, 6 + 35 * air + 6 * d)
		p.wArmL = A(-sw2 * amp * 0.7 - 30 * air, 0, -6 - 35 * air - 4 * d)
		-- manos tomadas: se balancean juntas y en la vuelta suben sobre ella
		local joint = sw * 14 * m
		p.mArmL = A(joint - 4 * d - raise * 160, 0, -8.5 - raise * 30 - 10 * air)
		p.wArmR = A(joint - 4 * d - raise * 168, 0, 12 + raise * 8 + 10 * air)

		-- cabezas: él sonríe y la mira; ella le devuelve la mirada
		local look = (sin(t * 0.6) * 0.5 + 0.5) * (1 - m * 0.5)
		p.mHead = A(sin(t * 1.3) * 2 + 3 * m + abs(sin(t * 3.1)) * 2 * d, 14 * look + s.lean * 14, -sway * 4)
		p.wHead = A(sin(t * 1.1 + 1) * 2 + 2 * m, -12 * look + s.lean * 14, -sway * 4 + 4 * d)
		p.wHat = A(-2 + sin(ph * 2) * 2 * m, 0, 4 + sin(t * 1.2) * 1.5 - raise * 6)
		-- aretes que se mecen
		local swing = sin(ph * 2) * 10 * m + sin(t * 2.2) * 5 + raise * 25
		p.wEarL = A(swing * 0.5, 0, -swing * 0.6 - s.lean * 15)
		p.wEarR = A(swing * 0.5, 0, swing * 0.6 - s.lean * 15)

		-- parpadeo
		fx:stretch("mEyes", V(1, (t % 3.7) < 0.13 and 0.15 or 1, 1))
		fx:stretch("wEyes", V(1, ((t + 1.6) % 4.3) < 0.13 and 0.15 or 1, 1))
		local land = exp(-s.landT * 9)
		fx:stretch("mBody", V(1 + land * 0.06, 1 - land * 0.08, 1 + land * 0.06))
		fx:stretch("wBody", V(1 + land * 0.06, 1 - land * 0.08, 1 + land * 0.06))

		if t > s.nextHeart then
			s.nextHeart = t + 4
			fx:emit("hearts", 2)
		end
		local st = math.floor(ph / math.pi)
		if m > 0.3 and st ~= s.step then
			s.step = st
			fx:emit("dust", 2)
		end
	end,

	onTurn = function(fx, s)
		fx:emit("hearts", 2)
		if s.t - s.twirlT > 2.2 then
			s.twirlT = s.t
			fx:emit("glitter", 12)
		end
	end,

	onLand = function(fx)
		fx:emit("dust", 10)
	end,

	-- pétalos y flores que van quedando en el suelo
	decor = {
		every = 0.9,
		life = 3.6,
		variants = 3,
		max = 30,
		build = function(b, v)
			local x = ({ -0.2, 0.22, 0.02 })[v]
			b:bone("fl", "root", CF(x, 0.505, 0) * A(0, v * 40, 0))
			local art = ({
				{ -- rosa amarilla
					".YYY.",
					"YyYyY",
					"YYoYY",
					"YyYyY",
					".YgY.",
					"..g..",
				},
				{ -- hortensia blanca
					".W.W.",
					"WwWwW",
					".WwW.",
					"WwWwW",
					".W.W.",
				},
				{ -- pétalos vino
					"X...",
					"XX.x",
					"...x",
					".X..",
				},
			})[v]
			local pal = {
				Y = "#f2d44c", y = "#d9b02a", o = "#c4891c", g = "#4e8a3a",
				W = "#f6f4ee", w = "#dad8d0",
				X = "#9a2448", x = "#c24a70",
			}
			b:pixels("fl", CFrame.fromMatrix(V(), V(1, 0, 0), V(0, 0, -1)), 0.03, art, pal, ".", 0.012)
		end,
		animate = function(p, age, seed, fx)
			local g = clamp(age / 0.15, 0, 1)
			fx:stretch("fl", V(g, 1, g))
		end,
	},
}
