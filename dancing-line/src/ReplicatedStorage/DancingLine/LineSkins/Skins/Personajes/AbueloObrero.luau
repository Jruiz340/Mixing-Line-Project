--!nonstrict
-- Abuelo Obrero (estilo vóxel): el abuelo maestro de obra hecho de bloques
-- con texturas pixeladas y proporciones chibi (cabeza grande, piernas cortas):
-- gorra con escudo, canas, bigote blanco, camisa a cuadros, reloj, balde de
-- mezcla en una mano y palustre en la otra. Deja una estela de cemento.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local grid, stamp = Builder.grid, Builder.stamp
local sin, cos, abs, clamp, exp = math.sin, math.cos, math.abs, math.clamp, math.exp

local PX = 0.045 -- tamaño de un "píxel" del personaje
local IPX = 0.032 -- píxel de las herramientas

local PAL = {
	S = "#d9a07e", s = "#c48a6a", N = "#bf7d62", P = "#e48a7c",
	C = "#1e2230", B = "#141823", E = "#f2f2f2", e = "#3f7fd0",
	H = "#cfcfca", h = "#b4b4ae", G = "#bdbdb7", W = "#f5f5f0", K = "#3a2a1e",
	M = "#f2f2ee", m = "#8a4a3a",
	T = { "#2fb0b8", "Fabric" }, t = { "#2496a0", "Fabric" }, A = { "#273a6e", "Fabric" },
	R = { "#a5344c", "Fabric" }, X = { "#5a2a4a", "Fabric" }, w = { "#86d6da", "Fabric" }, b = "#f4f4f0",
	Q = { "#4b3b2d", "Fabric" }, q = { "#3e3024", "Fabric" }, L = "#2a201a", l = "#c9ced4",
	Z = { "#8c8b86", "Fabric" }, z = "#d8d6cf", g = { "#c9ced4", "Metal" }, k = "#222222", y = { "#e6c45a", "Metal" },
	U = { "#55585d", "Rubber" }, u = { "#6c7076", "Rubber" }, c = { "#a3a19a", "Concrete" }, O = { "#8d8b84", "Concrete" },
	Y = "#e8c22a", F = { "#c7ccd2", "Metal" },
}

-- cuadros escoceses en píxeles
local function plaid(w, h, off)
	local rows = {}
	for y = 1, h do
		local r = {}
		for x = 1, w do
			local v = (x + off) % 4 == 1
			local hz = (y + off) % 4 == 3
			local ch = "T"
			if v and hz then
				ch = "X"
			elseif v then
				ch = "A"
			elseif hz then
				ch = "R"
			elseif (y % 4 == 1) and ((x + off) % 4 == 3) then
				ch = "w"
			end
			r[x] = ch
		end
		rows[y] = table.concat(r)
	end
	return rows
end

local function headFaces()
	return {
		front = {
			"CCCCEECCCC",
			"CCCCeeCCCC",
			"HGGGSSGGGH",
			"HSWKSSKWSH",
			"SSSSNNSSSS",
			"SPSMNNMSPS",
			"SSMMMMMMSS",
			"SSMMmmMMSS",
			"SsSSSSSSsS",
		},
		left = {
			"CCCCCCCCC",
			"CCCCCCCCC",
			"SSHHHHHHH",
			"SSSsHHHHH",
			"SSSsHHHHH",
			"SSSShHHHH",
			"SSSSShHHH",
			"SSSSSShHH",
			"SSSSSSSSS",
		},
		back = {
			"CCCCCCCCCC",
			"CCCCCCCCCC",
			"HHHHHHHHHH",
			"HhHHHHHHhH",
			"HHHHHHHHHH",
			"HHhHHHHhHH",
			"HHHHHHHHHH",
			"hHHHHHHHHh",
			"SSSSSSSSSS",
		},
		top = {
			"CCCCCCCCCC",
			"CCCCCCCCCC",
			"CCCCCCCCCC",
			"CCCCBBCCCC",
			"CCCCBBCCCC",
			"CCCCCCCCCC",
			"CCCCCCCCCC",
			"CCCCCCCCCC",
			"CCCCCCCCCC",
		},
		bottom = grid(10, 9, "S"),
	}
end

local function bodyFaces()
	local front = plaid(9, 10, 0)
	stamp(front, 3, 1, "tSSSt")
	stamp(front, 4, 2, "tSt")
	for _, yb in ipairs({ 3, 5, 7 }) do
		stamp(front, 5, yb, "b")
	end
	stamp(front, 6, 3, "AAA")
	stamp(front, 6, 4, "ttt")
	stamp(front, 1, 9, "ttttttttt")
	stamp(front, 1, 10, "LLLLlLLLL")
	local back = plaid(9, 10, 1)
	stamp(back, 1, 10, "LLLLLLLLL")
	local side = plaid(6, 10, 2)
	stamp(side, 1, 10, "LLLLLL")
	return { front = front, back = back, left = side, right = side, top = plaid(9, 6, 0) }
end

local function armFaces(watch, ring)
	local function face(off, outer)
		local f = plaid(3, 9, off)
		stamp(f, 1, 7, "ttt")
		stamp(f, 1, 8, "SSS")
		stamp(f, 1, 9, "SsS")
		if watch and outer then
			stamp(f, 1, 7, "gkg")
		elseif watch then
			stamp(f, 1, 7, "ggg")
		end
		if ring and outer then
			stamp(f, 2, 9, "y")
		end
		return f
	end
	return { front = face(1, true), back = face(3, false), left = face(2, true), right = face(0, true), top = plaid(3, 3, 1), bottom = grid(3, 3, "S") }
end

local function legFaces()
	local function face(seam)
		local f = grid(4, 8, "Q")
		for y = 1, 5 do
			stamp(f, seam, y, "q")
		end
		stamp(f, 1, 6, "qqqq")
		stamp(f, 1, 7, "ZZZZ")
		stamp(f, 1, 8, "zzzz")
		return f
	end
	local front = face(4)
	stamp(front, 2, 7, "ll")
	return { front = front, back = face(1), left = face(1), right = face(4), bottom = grid(4, 4, "z") }
end

return {
	id = "abuelo_obrero",
	name = "Abuelo Obrero",
	theme = "Personajes",
	rarity = "Legendaria",
	description = "El abuelo maestro de obra en estilo de bloques: gorra, bigote, camisa a cuadros, balde de mezcla y palustre. Deja una estela de cemento.",
	line = { color = "#a3a19a", material = "Concrete" },
	estela = { color = { "#b4b2aa", "#8d8b84" }, width = 0.62, life = 1.2 },

	build = function(b)
		-- proporciones propias: piernas 8 px, torso 10 px, cabeza 9 px (alto total ~1.2)
		local hip = -0.5 + 8 * PX
		b:bone("body", "root", V(0, hip, 0))
		b:bone("head", "body", V(0, 10 * PX, 0))
		b:bone("legL", "root", V(-2 * PX, hip, 0))
		b:bone("legR", "root", V(2 * PX, hip, 0))
		b:bone("armL", "body", V(-6 * PX, 9 * PX, 0))
		b:bone("armR", "body", V(6 * PX, 9 * PX, 0))
		b:bone("bucket", "armL", V(0, -8 * PX, 0))
		b:bone("trowel", "armR", V(0, -8 * PX, -1 * PX))

		-- piernas
		local lf = legFaces()
		b:pixelBox("legL", V(0, -4 * PX, 0), V(4, 8, 4), PX, PAL, "Q", lf)
		b:pixelBox("legR", V(0, -4 * PX, 0), V(4, 8, 4), PX, PAL, "Q", lf)

		-- torso
		b:pixelBox("body", V(0, 5 * PX, 0), V(9, 10, 6), PX, PAL, "T", bodyFaces())

		-- cabeza + visera de la gorra
		b:pixelBox("head", V(0, 4.5 * PX, 0), V(10, 9, 9), PX, PAL, "S", headFaces())
		b:pixelBox("head", V(0, 6.5 * PX, -6 * PX), V(10, 1, 3), PX, PAL, "B")
		-- orejas y bigote en relieve
		b:pixelBox("head", V(-5.5 * PX, 4 * PX, 0.5 * PX), V(1, 2, 1), PX, PAL, "s")
		b:pixelBox("head", V(5.5 * PX, 4 * PX, 0.5 * PX), V(1, 2, 1), PX, PAL, "s")
		b:pixelBox("head", V(0, 2.5 * PX, -4.75 * PX), V(6, 1, 0.5), PX, PAL, "M")

		-- brazos (reloj en la izquierda, anillo en la derecha)
		b:pixelBox("armL", V(0, -3.5 * PX, 0), V(3, 9, 3), PX, PAL, "T", armFaces(true, false))
		b:pixelBox("armR", V(0, -3.5 * PX, 0), V(3, 9, 3), PX, PAL, "T", armFaces(false, true))

		-- balde de mezcla (bloques escalonados)
		local function layer(y, size, top)
			b:pixelBox("bucket", V(0, y * IPX, 0), V(size, 1, size), IPX, PAL, "U", top and { top = top } or nil)
		end
		local cement = grid(7, 7, "c")
		stamp(cement, 2, 2, "O.....")
		stamp(cement, 5, 3, "OO")
		stamp(cement, 3, 5, "O")
		stamp(cement, 6, 6, "O")
		layer(-3.5, 7, cement)
		layer(-4.5, 7)
		layer(-5.5, 6)
		layer(-6.5, 6)
		layer(-7.5, 5)
		layer(-8.5, 5)
		-- borde claro
		b:pixelBox("bucket", V(0, -3.1 * IPX, 3.25 * IPX), V(7, 0.4, 0.5), IPX, PAL, "u")
		b:pixelBox("bucket", V(0, -3.1 * IPX, -3.25 * IPX), V(7, 0.4, 0.5), IPX, PAL, "u")
		-- manchas de cemento por fuera
		b:pixelBox("bucket", V(-3.55 * IPX, -5 * IPX, 1 * IPX), V(0.2, 2, 2), IPX, PAL, "c")
		b:pixelBox("bucket", V(3.05 * IPX, -7 * IPX, -1 * IPX), V(0.2, 1, 2), IPX, PAL, "c")
		-- asa metálica
		b:pixelBox("bucket", V(-3.5 * IPX, -1.5 * IPX, 0), V(0.5, 4, 0.5), IPX, PAL, "g")
		b:pixelBox("bucket", V(3.5 * IPX, -1.5 * IPX, 0), V(0.5, 4, 0.5), IPX, PAL, "g")
		b:pixelBox("bucket", V(0, 0.5 * IPX, 0), V(7.5, 0.5, 0.5), IPX, PAL, "g")

		-- palustre: mango, virola y hoja triangular pixelada
		b:pixelBox("trowel", V(0, 0, 0), V(1.2, 1.2, 5), IPX, PAL, "Y", { back = { "k" } })
		b:pixelBox("trowel", V(0, 0, -3 * IPX), V(1, 1, 1), IPX, PAL, "F")
		b:pixelBox("trowel", V(0, -1 * IPX, -3.5 * IPX), V(0.6, 2, 0.6), IPX, PAL, "F")
		local blade = {
			"...F...",
			"...F...",
			"..FFF..",
			"..FcF..",
			".FcccF.",
			".FFcFF.",
			"FFFFFFF",
		}
		-- la hoja va acostada, con la punta hacia adelante
		b:pixels("trowel", CFrame.fromMatrix(V(0, -2.2 * IPX, -7.5 * IPX), V(1, 0, 0), V(0, 0, -1)), IPX, blade, PAL, ".", IPX * 0.35)

		b:collect("dust", function()
			b:emitter("root", CF(0, -0.48, 0.12), "dust", { Color = "#cfccc2" })
		end)
		b:collect("drip", function()
			b:emitter("bucket", CF(0, -9 * IPX, 0) * A(180, 0, 0), "bubble", {
				Rate = 0, Color = "#a3a19a", Speed = { 0.4, 0.8 }, Size = { 0.06, 0.04 }, Acceleration = { 0, -6, 0 },
				LightEmission = 0, Transparency = { 0, 0.2, 1 }, Lifetime = { 0.3, 0.5 },
			})
		end)
	end,

	init = function(fx, s)
		s.stepSide = 0
		s.waveT = -10
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		local ph = s.dist / 0.95 * math.pi * 2
		local sw = sin(ph)
		local air = clamp(s.airT * 5, 0, 1)
		-- caminado de bloques: brazos y piernas rígidos que se balancean
		local amp = 40 * m * (1 - air)
		p.legL = A(sw * amp, 0, 0)
		p.legR = A(-sw * amp, 0, 0)
		p.body = CF(0, abs(cos(ph)) * 0.02 * m, 0) * A(-4 * m, 0, -s.lean * 10)
		p.head = A(sin(t * 1.4) * 3 + 2 * m, s.lean * 18 + sin(t * 0.5) * 15 * (1 - m), 0)
		-- el brazo del balde se mueve poco (pesa) y se abre al caer
		p.armL = A(-sw * 14 * m - 30 * air, 0, -6 - 40 * air)
		p.bucket = A(sw * 12 * m + sin(t * 2) * 3, 0, sin(t * 1.6) * 4 + s.lean * 15)
		-- brazo del palustre: de vez en cuando saluda
		local wave = t - s.waveT
		local up = wave < 1.4 and sin(clamp(wave / 1.4, 0, 1) * math.pi) or 0
		p.armR = A(sw * amp * 0.8 - up * 160 - 30 * air - 15, 0, 6 + 40 * air + up * 10 + sin(t * 10) * 8 * up)
		p.trowel = A(10, 0, 0)
		local land = exp(-s.landT * 9)
		fx:stretch("body", V(1 + land * 0.08, 1 - land * 0.1, 1 + land * 0.08))
		local side = sw > 0 and 1 or -1
		if m > 0.3 and side ~= s.stepSide then
			s.stepSide = side
			fx:emit("dust", 3)
			if side > 0 then
				fx:emit("drip", 1)
			end
		end
	end,

	onTurn = function(fx, s)
		s.waveT = s.t
		fx:emit("drip", 3)
	end,

	onLand = function(fx)
		fx:emit("dust", 12)
		fx:emit("drip", 4)
	end,

	decor = {
		every = 1.1,
		life = 3.4,
		variants = 3,
		max = 28,
		build = function(b, v)
			b:bone("splat", "root", CF(({ -0.24, 0.2, -0.02 })[v], 0.505, 0) * A(0, v * 50, 0))
			local splat = ({
				{ ".cc.", "cccc", "cOcc", ".cc." },
				{ "cc..", "cccO", ".ccc", "..c." },
				{ ".c.c", "cccc", "cOc.", ".cc." },
			})[v]
			b:pixels("splat", CFrame.fromMatrix(V(), V(1, 0, 0), V(0, 0, -1)), 0.06, splat, PAL, ".", 0.025)
		end,
		animate = function(p, age, seed, fx)
			local g = clamp(age / 0.12, 0, 1)
			fx:stretch("splat", V(g, 1, g))
		end,
	},
}
