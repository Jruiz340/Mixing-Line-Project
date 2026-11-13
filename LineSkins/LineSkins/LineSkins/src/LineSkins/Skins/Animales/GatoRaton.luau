--!nonstrict
-- Gato y Ratón (estilo vóxel): un gato atigrado de bloques persigue a un
-- ratoncito que huye con un queso. El gato salta con la pata estirada, el
-- ratón mira hacia atrás asustado y va dejando migas de queso.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local grid, stamp = Builder.grid, Builder.stamp
local sin, cos, abs, clamp = math.sin, math.cos, math.abs, math.clamp

local PX = 0.04 -- gato
local MX = 0.03 -- ratón

local PAL = {
	O = { "#f0943a", "Fabric" }, o = { "#c96a1e", "Fabric" }, C = { "#fff3e2", "Fabric" },
	g = "#6fd04a", k = "#141414", p = "#f59aab", W = "#ffffff", m = "#7a4a3a",
	G = { "#a3a6ae", "Fabric" }, L = { "#d5d7dc", "Fabric" }, P = "#f59aab",
	Y = "#ffd23f", y = "#e3ac1c", S = "#8fd3ff",
}

-- rayas atigradas para el lomo (visto desde arriba, el frente arriba)
local function stripesTop(w, h)
	local rows = grid(w, h, "O")
	for y = 2, h - 1, 3 do
		rows[y] = "o" .. string.rep("o", w - 2) .. "o"
		if y + 1 <= h then
			stamp(rows, 1, y + 1, "o")
			stamp(rows, w, y + 1, "o")
		end
	end
	return rows
end
local function stripesSide(w, h)
	local rows = grid(w, h, "O")
	for x = 2, w - 1, 3 do
		for y = 1, h - 3 do
			Builder.setPx(rows, x, y, "o")
		end
	end
	rows[h] = string.rep("C", w)
	rows[h - 1] = "C" .. string.rep("O", w - 2) .. "C"
	return rows
end

return {
	id = "gato_raton",
	name = "Gato y Ratón",
	theme = "Animales",
	rarity = "Legendaria",
	description = "Un gato atigrado de bloques persigue a un ratoncito que huye con su queso. ¿Lo alcanzará algún día?",
	line = { color = "#f29a3a", material = "SmoothPlastic" },
	estela = { color = { "#f6b06a", "#f29a3a" }, width = 0.55, life = 0.9 },

	build = function(b)
		-- GATO ---------------------------------------------------------
		local catY = -0.5 + 6 * PX + 3 * PX
		b:bone("cat", "root", V(0, catY, 0.22))
		b:bone("head", "cat", V(0, 2.5 * PX, -8.5 * PX))
		b:bone("legFL", "cat", V(-1.5 * PX, -3 * PX, -5.5 * PX))
		b:bone("legFR", "cat", V(1.5 * PX, -3 * PX, -5.5 * PX))
		b:bone("legBL", "cat", V(-1.5 * PX, -3 * PX, 5.5 * PX))
		b:bone("legBR", "cat", V(1.5 * PX, -3 * PX, 5.5 * PX))
		b:bone("tail1", "cat", V(0, 2.5 * PX, 7 * PX))
		b:bone("tail2", "tail1", V(0, 0, 4 * PX))
		b:bone("tail3", "tail2", V(0, 0, 4 * PX))

		b:pixelBox("cat", V(0, 0, 0), V(6, 6, 14), PX, PAL, "O", {
			top = stripesTop(6, 14),
			left = stripesSide(14, 6),
			front = { "OOOOOO", "OOOOOO", "OOOOOO", "OCCCCO", "OCCCCO", "CCCCCC" },
			back = { "OOOOOO", "OoooOO", "OOOOOO", "OOOOOO", "OOOOOO", "CCCCCC" },
			bottom = grid(6, 14, "C"),
		})
		-- cabeza
		b:pixelBox("head", V(0, 0, 0), V(6, 5, 5), PX, PAL, "O", {
			front = {
				"OoOOoO",
				"gkOOkg",
				"OOOOOO",
				"OCppCO",
				"OCCCCO",
			},
			left = { "OoOOO", "OOOoO", "OOOOO", "CCOOO", "CCOOO" },
			top = { "OoOoOO", "OoOoOO", "OOOOOO", "OOOOOO", "OOOOOO" },
			back = grid(6, 5, "O"),
		})
		-- hocico y orejas
		b:pixelBox("head", V(0, -1.5 * PX, -3 * PX), V(4, 2, 1), PX, PAL, "C", { front = { "CppC", "CmmC" } })
		for _, sx in ipairs({ -1, 1 }) do
			b:pixelBox("head", V(sx * 2 * PX, 3 * PX, 0.5 * PX), V(2, 1, 1), PX, PAL, "O", { front = { "pp" } })
			b:pixelBox("head", V(sx * 2.25 * PX, 3.75 * PX, 0.5 * PX), V(1.5, 0.5, 1), PX, PAL, "O")
			-- bigotes
			for k = 0, 1 do
				b:box("head", V(4 * PX, 0.012, 0.012), CF(sx * 3.6 * PX, (-1.2 - k * 0.8) * PX, -3.2 * PX) * A(0, sx * 10, sx * (k == 0 and 8 or -8)), "#ffffff", "SmoothPlastic")
			end
		end
		-- patas
		local legFace = { "OO", "OO", "OO", "OO", "CC", "CC" }
		for _, n in ipairs({ "legFL", "legFR", "legBL", "legBR" }) do
			b:pixelBox(n, V(0, -3 * PX, 0), V(2, 6, 2), PX, PAL, "O", { front = legFace, back = legFace, left = legFace, right = legFace, bottom = { "pp", "pp" } })
		end
		-- cola en tres tramos
		b:pixelBox("tail1", V(0, 0, 2 * PX), V(1, 1, 4), PX, PAL, "O", { top = { "O", "o", "O", "o" } })
		b:pixelBox("tail2", V(0, 0, 2 * PX), V(1, 1, 4), PX, PAL, "O", { top = { "O", "o", "O", "o" } })
		b:pixelBox("tail3", V(0, 0, 2 * PX), V(1, 1, 4), PX, PAL, "o", { top = { "o", "O", "o", "C" } })

		-- RATÓN --------------------------------------------------------
		local mouseY = -0.5 + 1 * MX + 2 * MX
		b:bone("mouse", "root", V(0, mouseY, -0.72))
		b:bone("mhead", "mouse", V(0, 0.5 * MX, -4.5 * MX))
		b:bone("mlegsF", "mouse", V(0, -2 * MX, -1.5 * MX))
		b:bone("mlegsB", "mouse", V(0, -2 * MX, 1.5 * MX))
		b:bone("mtail1", "mouse", V(0, -1 * MX, 3 * MX))
		b:bone("mtail2", "mtail1", V(0, 0, 4 * MX))
		b:bone("cheese", "mouse", V(0, 3.5 * MX, 0))

		b:pixelBox("mouse", V(0, 0, 0), V(4, 4, 6), MX, PAL, "G", {
			left = { "GGGGGG", "GGGGGG", "LGGGGG", "LLLLLL" },
			bottom = grid(4, 6, "L"),
			back = { "GGGG", "GGGG", "GGGG", "LLLL" },
		})
		b:pixelBox("mhead", V(0, 0, 0), V(4, 3, 3), MX, PAL, "G", {
			front = { "kGGk", "GGGG", "LPPL" },
			left = { "kGG", "GGG", "LGG" },
		})
		b:pixelBox("mhead", V(0, -0.5 * MX, -2 * MX), V(2, 2, 1), MX, PAL, "L", { front = { "LL", "PP" } })
		for _, sx in ipairs({ -1, 1 }) do
			b:pixelBox("mhead", V(sx * 2 * MX, 2.5 * MX, 0.5 * MX), V(2, 2, 0.5), MX, PAL, "G", { front = { "PP", "PP" } })
			b:box("mhead", V(3 * MX, 0.008, 0.008), CF(sx * 2.4 * MX, -0.8 * MX, -2.4 * MX) * A(0, sx * 15, 0), "#5a5a5a", "SmoothPlastic")
		end
		-- gotita de sudor
		b:collect("sweat", function()
			b:pixelBox("mhead", V(2.6 * MX, 1.8 * MX, -1 * MX), V(0.8, 1.2, 0.8), MX, PAL, "S")
		end)
		for _, sx in ipairs({ -1, 1 }) do
			b:pixelBox("mlegsF", V(sx * 1.5 * MX, -0.5 * MX, 0), V(1, 1, 1), MX, PAL, "P")
			b:pixelBox("mlegsB", V(sx * 1.5 * MX, -0.5 * MX, 0), V(1, 1, 1.5), MX, PAL, "P")
		end
		b:pixelBox("mtail1", V(0, 0, 2 * MX), V(0.6, 0.6, 4), MX, PAL, "P")
		b:pixelBox("mtail2", V(0, 0, 2 * MX), V(0.5, 0.5, 4), MX, PAL, "P")
		-- queso escalonado con agujeros
		b:pixelBox("cheese", V(0, 0, 0), V(5, 2, 4), MX, PAL, "Y", {
			front = { "YyYYY", "YYYyY" }, left = { "YYyY", "yYYY" }, top = { "YYYYY", "YYyYY", "YYYYY", "yYYYY" },
		})
		b:pixelBox("cheese", V(-0.5 * MX, 1.5 * MX, 0.5 * MX), V(4, 1, 3), MX, PAL, "Y", { top = { "YYyY", "YYYY", "yYYY" } })
		b:pixelBox("cheese", V(-1 * MX, 2.5 * MX, 1 * MX), V(3, 1, 2), MX, PAL, "Y")

		b:collect("dust", function()
			b:emitter("root", CF(0, -0.48, 0.3), "dust", { Color = "#e8d9c0" })
		end)
		b:collect("crumbs", function()
			b:emitter("cheese", CF(0, 0, 0.05), "ember", { Rate = 0, Color = { "#ffd23f", "#e3ac1c" }, LightEmission = 0, Acceleration = { 0, -5, 0 }, Speed = { 0.4, 0.9 }, Size = { 0.04, 0.03 } })
		end)
	end,

	init = function(fx, s)
		s.stepSide = 0
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		local air = clamp(s.airT * 5, 0, 1)
		-- ciclo de persecución: el gato se acerca, salta, y el ratón escapa
		local cyc = (t % 4) / 4
		local pounce = (cyc > 0.7 and cyc < 0.9) and sin((cyc - 0.7) / 0.2 * math.pi) or 0
		local escape = (cyc > 0.72 and cyc < 0.95) and sin((cyc - 0.72) / 0.23 * math.pi) or 0
		local gap = sin(t * 0.9) * 0.06

		-- gato: trote de bloques
		local ph = s.dist / 1.2 * math.pi * 2
		local amp = 40 * m * (1 - air)
		p.cat = CF(0, abs(sin(ph)) * 0.04 * m + pounce * 0.14, -pounce * 0.14 - gap) * A(-pounce * 14, 0, -s.lean * 14)
		p.head = A(pounce * 12 + sin(t * 1.5) * 3, s.lean * 15 + sin(t * 0.7) * 8 * (1 - m), 0)
		p.legFL = A(sin(ph) * amp - pounce * 75, 0, 0)
		p.legFR = A(-sin(ph) * amp - pounce * 45, 0, 0)
		p.legBL = A(-sin(ph) * amp + pounce * 35, 0, 0)
		p.legBR = A(sin(ph) * amp + pounce * 35, 0, 0)
		p.tail1 = A(-35 + sin(t * 3) * 8, sin(t * 2.5) * 15 - s.lean * 10, 0)
		p.tail2 = A(-25 + sin(t * 3 - 0.6) * 10, sin(t * 2.5 - 0.6) * 15, 0)
		p.tail3 = A(-25 + sin(t * 3 - 1.2) * 12, sin(t * 2.5 - 1.2) * 15, 0)

		-- ratón: carrerita frenética, mira atrás y salta cuando el gato ataca
		local mph = s.dist / 0.45 * math.pi * 2 + t * 6 * (1 - m)
		local lookBack = (cyc > 0.55 and cyc < 0.72) and sin((cyc - 0.55) / 0.17 * math.pi) or 0
		p.mouse = CF(sin(t * 2.3) * 0.05, abs(sin(mph)) * 0.02 + escape * 0.18, -escape * 0.14 + gap * 0.5) * A(-escape * 12, sin(t * 2.3) * 10 - s.lean * 10, -s.lean * 12)
		p.mhead = A(sin(mph * 0.5) * 4, lookBack * 110 + s.lean * 10, 0)
		p.mlegsF = A(sin(mph) * 45, 0, 0)
		p.mlegsB = A(-sin(mph) * 45, 0, 0)
		p.mtail1 = A(15 + sin(t * 12) * 12 + escape * 25, sin(t * 9) * 25, 0)
		p.mtail2 = A(-20 + sin(t * 12 - 1) * 15, sin(t * 9 - 1) * 30, 0)
		p.cheese = A(sin(mph) * 6, 0, sin(mph * 0.5) * 8)
		fx:alpha("sweat", (lookBack > 0.2 or escape > 0.1) and 0 or 1)

		local side = sin(ph) > 0 and 1 or -1
		if m > 0.3 and side ~= s.stepSide then
			s.stepSide = side
			fx:emit("dust", 2)
		end
	end,

	onTurn = function(fx)
		fx:emit("crumbs", 6)
	end,

	decor = {
		every = 1.2,
		life = 3,
		variants = 2,
		max = 20,
		build = function(b, v)
			b:bone("c", "root", CF(v == 1 and -0.2 or 0.22, 0.515, 0) * A(0, v * 70, 0))
			b:pixelBox("c", V(0, 0, 0), V(2, 1, 2), 0.03, PAL, "Y", { top = { "Yy", "YY" } })
			b:pixelBox("c", V(0.05, -0.005, 0.03), V(1, 0.7, 1), 0.03, PAL, "y")
		end,
		animate = function(p, age, seed, fx)
			local g = clamp(age / 0.25, 0, 1)
			p.c = CF(0, (1 - g) * 0.2, 0)
		end,
	},
}
