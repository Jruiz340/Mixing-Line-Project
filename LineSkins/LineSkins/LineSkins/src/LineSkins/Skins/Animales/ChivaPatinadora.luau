--!nonstrict
-- Chiva Patinadora (estilo vóxel): chivita de bloques con lana pixelada,
-- cuernos escalonados, barbita y cencerro, patinando sobre cuatro patines
-- rosados. Deja una estela vino tinto y corazones pixelados.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local grid, stamp = Builder.grid, Builder.stamp
local sin, cos, abs, clamp, exp = math.sin, math.cos, math.abs, math.clamp, math.exp

local PX = 0.04

local PAL = {
	W = { "#f6f1e6", "Fabric" }, w = { "#e2dccd", "Fabric" }, c = { "#efe4cf", "Fabric" },
	F = "#e9dcc6", f = "#d9c8ab", n = "#c9767f", m = "#8a5a52", p = "#f0a9b0",
	Y = "#e8b830", K = "#1a1a1a", h = "#b7a487", j = "#9e8b6e", k = "#4a3b33",
	P = "#ff7eb6", r = "#e0559a", L = "#ffffff", s = { "#c9c9d1", "Metal" },
	G = { "#e8b830", "Metal" }, g = { "#c9971f", "Metal" }, C = "#d23b5a",
	H = "#ff5c9a", I = "#ffffff",
}

-- lana con motas (determinista)
local function wool(w, h, seed)
	local rows = grid(w, h, "W")
	for y = 1, h do
		for x = 1, w do
			local v = bit32.bxor(x * 73856093, y * 19349663, seed * 83492791) % 11
			if v == 0 or v == 5 then
				Builder.setPx(rows, x, y, "w")
			elseif v == 8 then
				Builder.setPx(rows, x, y, "c")
			end
		end
	end
	return rows
end

local function skate(b, bone, y0)
	-- bota rosada
	local bootSide = { "LLLLL", "PPPPP" }
	b:pixelBox(bone, V(0, y0 - 1 * PX, -0.5 * PX), V(4, 2, 5), PX, PAL, "P", {
		front = { "LLLL", "rPPr" },
		left = bootSide,
		back = { "LLLL", "PPPP" },
		top = { "LLLL", "LrrL", "LrrL", "LLLL", "LLLL" },
	})
	-- cordones
	b:pixelBox(bone, V(0, y0 - 0.5 * PX, -3.05 * PX), V(2, 1, 0.1), PX, PAL, "L")
	-- placa y ruedas
	b:pixelBox(bone, V(0, y0 - 2.25 * PX, -0.5 * PX), V(3, 0.5, 6), PX, PAL, "s")
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			b:pixelBox(bone, V(sx * 1.75 * PX, y0 - 3.5 * PX, (sz * 2 - 0.5) * PX), V(1, 2, 2), PX, PAL, "L", { left = { "rr", "rr" }, right = { "rr", "rr" } })
		end
	end
	-- freno
	b:pixelBox(bone, V(0, y0 - 3 * PX, -3.6 * PX), V(1.5, 1.5, 1.2), PX, PAL, "r")
end

return {
	id = "chiva_patinadora",
	name = "Chiva Patinadora",
	theme = "Animales",
	rarity = "Legendaria",
	description = "Una chivita de bloques con lana pixelada que patina en patines rosados y deja una estela vino tinto.",
	line = { color = "#6b1630", material = "SmoothPlastic" },
	estela = { color = { "#9c2a4d", "#6b1630" }, width = 0.58, life = 1.1 },

	build = function(b)
		-- patas 5 px + bota 2 px + placa 0.5 px + ruedas 2 px = 9.5 px hasta el suelo
		local bodyY = -0.5 + 9.5 * PX + 4.5 * PX
		b:bone("body", "root", V(0, bodyY, 0.06))
		b:bone("head", "body", V(0, 3 * PX, -10 * PX))
		b:bone("earL", "head", V(-3 * PX, 1.5 * PX, 1 * PX))
		b:bone("earR", "head", V(3 * PX, 1.5 * PX, 1 * PX))
		b:bone("beard", "head", V(0, -3 * PX, -4.5 * PX))
		b:bone("bell", "body", V(0, -3.5 * PX, -8.5 * PX))
		b:bone("tail", "body", V(0, 3.5 * PX, 8 * PX))
		b:bone("legFL", "body", V(-3 * PX, -4.5 * PX, -6 * PX))
		b:bone("legFR", "body", V(3 * PX, -4.5 * PX, -6 * PX))
		b:bone("legBL", "body", V(-3 * PX, -4.5 * PX, 6 * PX))
		b:bone("legBR", "body", V(3 * PX, -4.5 * PX, 6 * PX))

		-- cuerpo de lana
		b:pixelBox("body", V(0, 0, 0), V(10, 9, 16), PX, PAL, "W", {
			front = wool(10, 9, 1), back = wool(10, 9, 2), left = wool(16, 9, 3), right = wool(16, 9, 4), top = wool(10, 16, 5),
			bottom = grid(10, 16, "c"),
		})
		-- collar rosado y cencerro
		b:pixelBox("body", V(0, 1 * PX, -8.1 * PX), V(8, 1, 0.3), PX, PAL, "C")
		b:pixelBox("bell", V(0, 0, 0), V(2, 2, 2), PX, PAL, "G", { front = { "GG", "gg" } })
		b:pixelBox("bell", V(0, 1.25 * PX, 0), V(1, 0.5, 1), PX, PAL, "g")
		-- colita
		b:pixelBox("tail", V(0, 0.5 * PX, 0.5 * PX), V(2, 3, 1), PX, PAL, "W", { back = { "WW", "Ww", "cc" } })

		-- cabeza
		b:pixelBox("head", V(0, 0, 0), V(6, 6, 7), PX, PAL, "F", {
			front = {
				"ffFFff",
				"FFFFFF",
				"YKFFKY",
				"FFFFFF",
				"FFFFFF",
				"FFFFFF",
			},
			left = {
				"FFFFfff",
				"FFFFFFF",
				"KYFFFFF",
				"FFFFFFF",
				"FFFFFff",
				"FFFFFFF",
			},
			top = {
				"FWWWWF",
				"FWwWWF",
				"FWWwWF",
				"FFWWFF",
				"FFFFFF",
				"FFFFFF",
				"FFFFFF",
			},
		})
		-- copete de lana
		b:pixelBox("head", V(0, 3.5 * PX, -1 * PX), V(4, 1, 3), PX, PAL, "W", { front = { "WwWW" } })
		-- hocico
		b:pixelBox("head", V(0, -1.5 * PX, -4.5 * PX), V(4, 3, 2), PX, PAL, "F", {
			front = { "FFFF", "nFFn", "FmmF" },
			top = { "FppF", "FFFF" },
		})
		-- cuernos escalonados hacia atrás
		for _, sx in ipairs({ -1, 1 }) do
			b:pixelBox("head", V(sx * 2 * PX, 3.5 * PX, 0.5 * PX), V(1.5, 2, 1.5), PX, PAL, "h", { front = { "jj", "hh" } })
			b:pixelBox("head", V(sx * 2.25 * PX, 5 * PX, 1.75 * PX), V(1.5, 1.5, 1.5), PX, PAL, "h")
			b:pixelBox("head", V(sx * 2.5 * PX, 5.25 * PX, 3.25 * PX), V(1.25, 1.25, 1.75), PX, PAL, "j")
			b:pixelBox("head", V(sx * 2.6 * PX, 4.6 * PX, 4.4 * PX), V(1, 1.25, 1), PX, PAL, "h")
		end
		-- orejas
		b:pixelBox("earL", V(-1.5 * PX, 0, 0), V(3, 1, 2), PX, PAL, "F", { bottom = { "ppp", "ppp" } })
		b:pixelBox("earR", V(1.5 * PX, 0, 0), V(3, 1, 2), PX, PAL, "F", { bottom = { "ppp", "ppp" } })
		-- barbita
		b:pixelBox("beard", V(0, -1 * PX, 0), V(2, 3, 1), PX, PAL, "W", { front = { "WW", "Ww", "wW" } })

		-- patas con pezuña y patín
		local legFace = { "FFF", "FFF", "fFf", "FFF", "kkk" }
		for _, n in ipairs({ "legFL", "legFR", "legBL", "legBR" }) do
			b:pixelBox(n, V(0, -2.5 * PX, 0), V(3, 5, 3), PX, PAL, "F", { front = legFace, back = legFace, left = legFace, right = legFace })
			skate(b, n, -5 * PX)
		end

		b:collect("sparkle", function()
			b:emitter("root", CF(0, -0.45, 0.2), "sparkle", { Rate = 0, Color = { "#ff7eb6", "#ffffff" }, Size = { 0.1, 0 }, Speed = { 0.4, 1 }, SpreadAngle = { 60, 60 } })
		end)
	end,

	init = function(fx, s)
		s.push = 0
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		local air = clamp(s.airT * 5, 0, 1)
		-- impulsos alternos de patinaje: un lado empuja hacia afuera y atrás
		local ph = s.dist / 2.6 * math.pi * 2
		local pl = math.max(0, sin(ph))
		local pr = math.max(0, -sin(ph))
		p.legFL = A(-pl * 20 * m - air * 25, 0, -pl * 18 * m)
		p.legBL = A(-pl * 30 * m + air * 25, 0, -pl * 24 * m)
		p.legFR = A(-pr * 20 * m - air * 25, 0, pr * 18 * m)
		p.legBR = A(-pr * 30 * m + air * 25, 0, pr * 24 * m)
		local sway = sin(ph)
		p.body = CF(sway * 0.03 * m, abs(sway) * 0.015 * m, 0) * A(-4 * m, sway * 8 * m, sway * 7 * m - s.lean * 20)
		p.head = A(sin(t * 2) * 4 - 4 * m, -sway * 10 * m + s.lean * 18 + sin(t * 0.9) * 15 * (1 - m), sin(t * 1.4) * 5)
		p.earL = A(0, 0, -15 - sin(t * 9) * 12 * m - s.turn * 30)
		p.earR = A(0, 0, 15 + sin(t * 9 + 1) * 12 * m + s.turn * 30)
		p.beard = A(sin(t * 8) * 8 * m + 12 * m, 0, 0)
		p.bell = A(sin(t * 7) * 18 * m + sway * 15, 0, sin(t * 6) * 15)
		p.tail = A(-15 + sin(t * 14) * 25, 0, sin(t * 11) * 15)
		local land = exp(-s.landT * 9)
		fx:stretch("body", V(1 + land * 0.12, 1 - land * 0.15, 1))
		local push = sin(ph) > 0 and 1 or -1
		if m > 0.3 and push ~= s.push then
			s.push = push
			fx:emit("sparkle", 4)
		end
	end,

	onTurn = function(fx)
		fx:emit("sparkle", 10)
	end,

	decor = {
		every = 1.3,
		life = 2.2,
		variants = 2,
		max = 16,
		build = function(b, v)
			b:bone("h", "root", V(v == 1 and -0.3 or 0.3, 0.62, 0.2))
			local heart = {
				".HH.HH.",
				"HIHHHHH",
				"HHHHHHH",
				".HHHHH.",
				"..HHH..",
				"...H...",
			}
			b:pixels("h", CF(), 0.035, heart, PAL, ".", 0.035)
		end,
		animate = function(p, age, seed, fx)
			p.h = CF(math.sin(age * 4 + seed) * 0.05, age * 0.35, 0) * A(0, age * 120, 0)
			local g = clamp(age / 0.2, 0, 1)
			fx:stretch("h", V(g, g, g))
		end,
	},
}
