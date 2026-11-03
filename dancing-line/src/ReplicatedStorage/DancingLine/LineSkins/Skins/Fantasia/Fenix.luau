--!nonstrict
-- Fénix (estilo vóxel): ave de fuego hecha de bloques, con plumas en láminas
-- que brillan como brasas, cresta de llamas que parpadea y tres plumas de cola
-- con ojos dorados. Deja llamitas pixeladas en el suelo.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local grid, stamp = Builder.grid, Builder.stamp
local sin, cos, clamp = math.sin, math.cos, math.clamp

local PX = 0.04

local PAL = {
	R = "#d8321a", r = "#a8180e", O = "#ff7a1a", G = "#ffc23a", K = "#2a0a05", W = "#ffffff",
	Y = { "#fff07a", "Neon" }, N = { "#ff9a2a", "Neon" }, F = { "#ffcf3a", "Neon" }, E = { "#ff5a1a", "Neon" },
	B = { "#e8a020", "Metal" }, b = { "#b07a10", "Metal" },
}

-- lámina de pluma con degradado (raíz roja, punta de fuego)
local function feather(b, bone, cf, len, w, tipNeon)
	local seg = len / 3
	b:box(bone, V(w, 0.6 * PX, seg), cf * CF(0, 0, seg * 0.5), PAL.R, "SmoothPlastic")
	b:box(bone, V(w, 0.6 * PX, seg), cf * CF(0, 0, seg * 1.5), PAL.O, "SmoothPlastic")
	if tipNeon then
		b:box(bone, V(w, 0.6 * PX, seg), cf * CF(0, 0, seg * 2.5), PAL.Y[1], "Neon")
	else
		b:box(bone, V(w, 0.6 * PX, seg), cf * CF(0, 0, seg * 2.5), PAL.G, "SmoothPlastic")
	end
end

return {
	id = "fenix",
	name = "Fénix",
	theme = "Fantasía",
	rarity = "Legendaria",
	description = "El ave de fuego hecha de bloques: alas de plumas ardientes, cresta de llamas y estela de brasas.",
	line = { color = "#ff7a1a", material = "Neon" },
	burstColor = "#fff07a",
	estela = { color = { "#fff07a", "#ff7a1a", "#d8321a" }, width = 0.55, life = 0.9, glow = true },

	build = function(b)
		b:bone("body", "root", CF(0, 0.3, 0.05) * A(-12, 0, 0))
		b:bone("head", "body", CF(0, 3.5 * PX, -5.5 * PX) * A(12, 0, 0))
		b:bone("crest", "head", V(0, 2.5 * PX, 0.5 * PX))
		b:bone("wingL", "body", V(-3 * PX, 1.5 * PX, -1.5 * PX))
		b:bone("wingR", "body", V(3 * PX, 1.5 * PX, -1.5 * PX))
		b:bone("outerL", "wingL", V(-7 * PX, 0, 0))
		b:bone("outerR", "wingR", V(7 * PX, 0, 0))
		b:bone("tail", "body", V(0, -1 * PX, 4.5 * PX))
		b:bone("plume1", "tail", A(0, -14, 0))
		b:bone("plume2", "tail", CF())
		b:bone("plume3", "tail", A(0, 14, 0))

		-- cuerpo con plumas escamadas
		local chest = grid(6, 6, "O")
		for y = 1, 6 do
			for x = 1, 6 do
				if (x + y) % 2 == 0 then
					Builder.setPx(chest, x, y, y <= 2 and "G" or "N")
				end
			end
		end
		local side = { "rrrrrrrrr", "RRRRRRRRR", "RRrRRRrRR", "RRRRRRRRR", "OOOOOOOOO", "OGOGOGOGO" }
		b:pixelBox("body", V(0, 0, 0), V(6, 6, 9), PX, PAL, "R", {
			front = chest, left = side, back = { "rrrrrr", "RRRRRR", "RrRRrR", "RRRRRR", "OOOOOO", "OOOOOO" },
			top = { "rRrRrR", "RRRRRR", "rRrRrR", "RRRRRR", "rRrRrR", "RRRRRR", "rRrRrR", "RRRRRR", "rRrRrR" },
			bottom = grid(6, 9, "O"),
		})
		-- cabeza
		b:pixelBox("head", V(0, 0, 0), V(5, 5, 5), PX, PAL, "R", {
			front = { "RrRrR", "GKRKG", "RRRRR", "ROOOR", "RRRRR" },
			left = { "RrRRR", "GGKRR", "RRRRR", "OORRR", "RRRRR" },
			top = { "RrRrR", "RRRRR", "RrRrR", "RRRRR", "RRRRR" },
		})
		-- pico escalonado
		b:pixelBox("head", V(0, -0.5 * PX, -3 * PX), V(2, 2, 1), PX, PAL, "B")
		b:pixelBox("head", V(0, -0.75 * PX, -4 * PX), V(1.5, 1.5, 1), PX, PAL, "B")
		b:pixelBox("head", V(0, -1.25 * PX, -4.75 * PX), V(1, 1, 0.5), PX, PAL, "b")
		-- cresta de llamas (columnas de neón)
		b:collect("crest", function()
			local cols = { { -1.5, 2, "N" }, { -0.5, 3.5, "Y" }, { 0.5, 3, "F" }, { 1.5, 2.5, "Y" }, { 0, 4.5, "E" } }
			for i, c in ipairs(cols) do
				b:pixelBox("crest", V(c[1] * PX, c[2] / 2 * PX, (i % 2) * 0.8 * PX), V(1, c[2], 1), PX, PAL, c[3])
			end
		end)

		-- alas: brazo + cobertoras + primarias en abanico
		for _, sx in ipairs({ -1, 1 }) do
			local inner = sx < 0 and "wingL" or "wingR"
			local outer = sx < 0 and "outerL" or "outerR"
			b:pixelBox(inner, V(sx * 3.5 * PX, 0, 0), V(7, 1.5, 4), PX, PAL, "R", { top = { "rRrRrRr", "RRRRRRR", "OOOOOOO", "GOGOGOG" } })
			for k = 0, 3 do
				feather(b, inner, CF(sx * (1 + k * 1.7) * PX, -0.4 * PX, 1.5 * PX), 6 * PX + k * 0.3 * PX, 1.6 * PX, false)
			end
			b:pixelBox(outer, V(sx * 1.5 * PX, 0, 0), V(3, 1.2, 3), PX, PAL, "R", { top = { "RrR", "OOO", "GGG" } })
			for k = 0, 5 do
				local ang = sx * (-35 + k * 14)
				feather(b, outer, CF(sx * 2 * PX, -0.2 * PX, 0.5 * PX) * A(0, ang + 90 * sx, 0), (10 - k * 0.8) * PX, 1.4 * PX, true)
			end
		end

		-- cola: tres plumas largas con ojo dorado
		for i, pl in ipairs({ "plume1", "plume2", "plume3" }) do
			local len = i == 2 and 5 or 4
			for k = 0, len - 1 do
				local col = k < 2 and PAL.R or PAL.O
				b:box(pl, V(1.2 * PX, 0.6 * PX, 3 * PX), CF(0, -k * 0.5 * PX, (1.5 + k * 3) * PX), col, "SmoothPlastic")
			end
			local tip = V(0, -len * 0.5 * PX, (len * 3 + 1.5) * PX)
			b:pixels(pl, CFrame.fromMatrix(tip, V(1, 0, 0), V(0, 0, -1)), PX, {
				".FFF.",
				"FFEFF",
				"FEKEF",
				"FFEFF",
				".FFF.",
			}, PAL, ".", 0.7 * PX, "Neon")
		end

		b:collect("flames", function()
			b:emitter("body", CF(0, 2 * PX, 1 * PX), "fire", { Rate = 22, Size = { 0.25, 0.15, 0 }, Speed = { 0.4, 1 }, Lifetime = { 0.3, 0.5 } })
			b:emitter("body", CF(0, 0, 3 * PX), "ember", { Rate = 10 })
		end)
		b:collect("glow", function()
			b:light("body", V(0, 0.1, 0), "#ff8a2a", 10, 2.2)
		end)
		b:collect("nova", function()
			b:emitter("body", CF(), "fire", { Rate = 0, Speed = { 3, 5 }, SpreadAngle = { 180, 180 }, Size = { 0.3, 0 }, Lifetime = { 0.3, 0.5 } })
		end)
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		local f = t * 5.2
		local flap = sin(f)
		p.body = CF(0, -flap * 0.06 + sin(t * 1.4) * 0.03, 0) * A(flap * 4 - 6 * m, 0, -s.lean * 28)
		p.head = A(sin(t * 1.6) * 5 - flap * 3, s.lean * 20, 0)
		p.crest = A(sin(t * 9) * 6 - 10 * m, 0, sin(t * 7) * 6)
		p.wingL = A(0, -cos(f) * 10, -flap * 42 + 8)
		p.wingR = A(0, cos(f) * 10, flap * 42 - 8)
		local lag = sin(f - 1)
		p.outerL = A(0, 0, -lag * 26)
		p.outerR = A(0, 0, lag * 26)
		p.tail = A(-flap * 5 + 8 * m, -s.lean * 15, 0)
		p.plume1 = A(sin(t * 3) * 8, -14 + sin(t * 2.3) * 8, 0)
		p.plume2 = A(sin(t * 3 - 0.8) * 9, sin(t * 2.3 - 0.6) * 6, 0)
		p.plume3 = A(sin(t * 3 - 1.6) * 8, 14 + sin(t * 2.3 - 1.2) * 8, 0)
		-- la cresta crepita
		fx:stretch("crest", V(1, 0.85 + 0.15 * sin(t * 17) + 0.1 * sin(t * 29), 1))
		fx:light("glow", 1.8 + sin(t * 13) * 0.4 + sin(t * 7) * 0.3)
	end,

	onTurn = function(fx)
		fx:emit("nova", 14)
	end,

	decor = {
		every = 1.0,
		life = 2.2,
		variants = 3,
		max = 24,
		build = function(b, v)
			b:bone("fl", "root", V(({ -0.25, 0.22, 0 })[v], 0.5, 0))
			local flame = {
				"..Y..",
				".YYF.",
				".FYFN",
				"NFYFN",
				"NNFNN",
			}
			local p = 0.035
			for k = 0, 1 do
				b:pixels("fl", A(0, k * 90 + v * 20, 0) * CF(0, 2.5 * p, 0), p, flame, PAL, ".", p * 0.6, "Neon")
			end
		end,
		animate = function(p, age, seed, fx)
			local flick = 0.75 + 0.25 * math.sin(age * 23 + seed) + 0.1 * math.sin(age * 41)
			local fade = clamp(1 - age / 2.2, 0, 1)
			fx:stretch("fl", V(1, flick * (0.3 + 0.7 * fade), 1))
		end,
	},
}
