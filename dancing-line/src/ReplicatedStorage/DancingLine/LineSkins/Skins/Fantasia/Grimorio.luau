--!nonstrict
-- Grimorio Arcano: un libro de hechizos que vuela abierto pasando páginas
-- solo, sobre un círculo mágico de runas que gira. Deja runas flotando.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local sin, cos, clamp = math.sin, math.cos, math.clamp

local LEATHER = "#5b2a6e"
local LEATHER_D = "#3e1a4d"
local GOLD = "#e8c25a"
local PAGE = "#f3e7c9"
local PAGE_D = "#e2d2ab"
local INK = "#4a3a5a"
local MAGIC = "#b48cff"
local MAGIC2 = "#7cf5ff"
local FLIPS = 3

local function textLines(b, bone, x0, x1, y, z0, z1, n)
	for i = 0, n - 1 do
		local z = z0 + (z1 - z0) * i / (n - 1)
		local len = (i % 3 == 2) and 0.6 or 1
		b:box(bone, V(math.abs(x1 - x0) * len, 0.003, 0.008), CF((x0 + x1) / 2 - (x1 - x0) * (1 - len) / 2, y, z), "#8a7a8f", "SmoothPlastic")
	end
end

local function glyph(b, bone, cf, s, col, alpha)
	b:ring(bone, cf, s, s * 0.18, 7, col, "Neon", alpha)
	b:rod(bone, cf * V(-s * 0.7, 0, 0), cf * V(s * 0.7, 0, 0), s * 0.16, col, "Neon", alpha)
	b:rod(bone, cf * V(0, 0, -s * 0.9), cf * V(0, 0, s * 0.5), s * 0.16, col, "Neon", alpha)
	b:rod(bone, cf * V(-s * 0.4, 0, s * 0.5), cf * V(s * 0.4, 0, s * 0.5), s * 0.16, col, "Neon", alpha)
end

return {
	id = "grimorio_arcano",
	name = "Grimorio Arcano",
	theme = "Fantasía",
	rarity = "Épica",
	description = "Un libro de hechizos que vuela pasando páginas solo sobre un círculo de runas.",
	line = { color = "#6c4ad8", material = "SmoothPlastic" },

	build = function(b)
		b:bone("book", "root", CF(0, 0.2, 0) * A(-12, 0, 0))
		b:bone("coverL", "book", A(0, 0, -14))
		b:bone("coverR", "book", A(0, 0, 14))
		for i = 1, FLIPS do
			b:bone("flip" .. i, "book", V(0, 0.05, 0))
			b:bone("flip" .. i .. "b", "flip" .. i, V(0.19, 0, 0))
		end
		b:bone("ribbon", "book", V(0.03, 0.04, 0.3))
		b:bone("ribbon2", "ribbon", V(0, -0.14, 0.03))
		b:bone("circle", "root", V(0, -0.42, 0))
		b:bone("circle2", "circle", CF())

		-- tapas de cuero con esquinas de oro
		for _, sx in ipairs({ -1, 1 }) do
			local c = sx < 0 and "coverL" or "coverR"
			b:box(c, V(0.44, 0.04, 0.66), CF(sx * 0.22, 0, 0), LEATHER, "Leather")
			-- marco dorado repujado (cara exterior)
			b:ring(c, CF(sx * 0.22, -0.025, 0), 0.16, 0.018, 16, GOLD, "Metal")
			b:crystal(c, V(sx * 0.22, -0.025, 0), V(0, -1, 0), 0.05, 0.02, 0.035, 6, sx < 0 and "#c23bd8" or "#3bd8c5", "Glass", 0)
			for _, z in ipairs({ -1, 1 }) do
				local corner = V(sx * 0.42, 0, z * 0.31)
				b:wedge(c, V(0.05, 0.05, 0.06), CF(corner) * A(0, sx * z > 0 and 180 or 0, 0) * A(0, 45 * sx * z, 0), GOLD, "Metal")
				b:box(c, V(0.07, 0.055, 0.025), CF(corner - V(sx * 0.02, 0, z * 0.015)), GOLD, "Metal")
				b:box(c, V(0.025, 0.055, 0.07), CF(corner - V(sx * 0.0, 0, z * 0.02)), GOLD, "Metal")
			end
			-- bloque de páginas
			b:box(c, V(0.4, 0.07, 0.6), CF(sx * 0.205, 0.05, 0), PAGE_D, "SmoothPlastic")
			b:box(c, V(0.39, 0.012, 0.59), CF(sx * 0.205, 0.088, 0), PAGE, "SmoothPlastic")
			textLines(b, c, sx * 0.05, sx * 0.36, 0.096, -0.22, 0.22, 8)
			-- broche
			b:box(c, V(0.08, 0.03, 0.06), CF(sx * 0.46, 0.0, 0), GOLD, "Metal")
		end
		-- dibujo mágico en la página izquierda
		glyph(b, "coverL", CF(-0.2, 0.1, 0.1), 0.07, MAGIC, 0.1)
		-- lomo
		b:cyl("book", 0.66, 0.08, CF(0, -0.01, 0) * A(0, 90, 0), LEATHER_D, "Leather")
		for _, z in ipairs({ -0.22, -0.07, 0.07, 0.22 }) do
			b:ring("book", CF(0, -0.01, z) * A(90, 0, 0), 0.042, 0.014, 10, GOLD, "Metal")
		end
		-- páginas que se pasan solas (cada una con dos mitades para curvarse)
		for i = 1, FLIPS do
			local a, bb = "flip" .. i, "flip" .. i .. "b"
			b:box(a, V(0.19, 0.008, 0.57), CF(0.095, 0, 0), PAGE, "SmoothPlastic")
			b:box(bb, V(0.19, 0.008, 0.57), CF(0.095, 0, 0), PAGE, "SmoothPlastic")
			textLines(b, a, 0.03, 0.18, 0.006, -0.2, 0.2, 5)
			textLines(b, bb, 0.0, 0.16, 0.006, -0.2, 0.2, 5)
		end
		-- cinta marcapáginas
		b:box("ribbon", V(0.03, 0.15, 0.006), CF(0, -0.07, 0), "#d8314a", "Fabric")
		b:box("ribbon2", V(0.03, 0.12, 0.006), CF(0, -0.06, 0), "#d8314a", "Fabric")
		b:wedge("ribbon2", V(0.03, 0.03, 0.006), CF(0, -0.13, 0) * A(0, 0, 180), "#d8314a", "Fabric")

		-- círculo mágico
		b:collect("circle", function()
			b:ring("circle", CF(), 0.46, 0.022, 36, MAGIC, "Neon", 0.15)
			b:ring("circle", CF(), 0.36, 0.015, 30, MAGIC, "Neon", 0.25)
			for i = 0, 7 do
				local a = math.rad(i * 45 + 22.5)
				glyph(b, "circle", CF(math.cos(a) * 0.41, 0, math.sin(a) * 0.41) * A(0, -math.deg(a) + 90, 0), 0.03, MAGIC2, 0.15)
			end
			-- hexagrama
			local pts = {}
			for i = 0, 5 do
				local a = math.rad(i * 60)
				pts[i + 1] = V(math.cos(a) * 0.35, 0, math.sin(a) * 0.35)
			end
			for i = 1, 6 do
				b:rod("circle2", pts[i], pts[(i + 1) % 6 + 1], 0.012, MAGIC, "Neon", 0.25)
			end
			b:ring("circle2", CF(), 0.12, 0.012, 16, MAGIC2, "Neon", 0.2)
		end)
		b:collect("glow", function()
			b:light("book", V(0, 0.2, 0), MAGIC, 9, 1.6)
		end)
		b:collect("magic", function()
			b:emitter("book", CF(0, 0.12, 0), "sparkle", {
				Rate = 14, Color = { MAGIC, MAGIC2, GOLD }, Speed = { 0.3, 0.9 }, SpreadAngle = { 30, 30 },
				Acceleration = { 0, 0.6, 0 }, Size = { 0.12, 0.08, 0 },
			})
		end)
		b:collect("spell", function()
			b:emitter("book", CF(0, 0.12, 0), "sparkle", { Rate = 0, Color = { MAGIC2, MAGIC }, Speed = { 2, 4 }, Size = { 0.2, 0 } })
		end)
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		local bob = sin(t * 2) * 0.05
		p.book = CF(0, bob, 0) * A(sin(t * 1.4) * 4 - 6 * m, sin(t * 0.7) * 8, -s.lean * 22 + sin(t * 1.1) * 3)
		local open = sin(t * 2.4) * 4
		p.coverL = A(0, 0, -open)
		p.coverR = A(0, 0, open)
		local speed = 0.9 + m * 0.8
		for i = 1, FLIPS do
			local ph = ((t * speed + i / FLIPS) % 1)
			local e = ph < 0.6 and (1 - cos(ph / 0.6 * math.pi)) / 2 or 1
			local ang = 14 + e * 152
			p["flip" .. i] = A(0, 0, ang)
			p["flip" .. i .. "b"] = A(0, 0, -sin(e * math.pi) * 35)
		end
		p.ribbon = A(-20 * m + sin(t * 3) * 10, 0, sin(t * 2.2) * 8)
		p.ribbon2 = A(-15 * m + sin(t * 3 - 1) * 15, 0, 0)
		p.circle = CF(0, bob * 0.5, 0) * A(0, t * 35, 0)
		p.circle2 = A(0, -t * 70, 0)
		local pulse = 0.5 + 0.5 * sin(t * 3)
		fx:alpha("circle", 0.1 + pulse * 0.35)
		fx:light("glow", 1 + pulse)
	end,

	onTurn = function(fx)
		fx:emit("spell", 14)
	end,

	decor = {
		every = 1.1,
		life = 2.4,
		variants = 3,
		max = 24,
		build = function(b, v)
			b:bone("g", "root", V(({ -0.25, 0.25, 0 })[v], 0.62, 0))
			glyph(b, "g", A(90, v * 30, 0), 0.07, v == 2 and MAGIC2 or MAGIC, 0.1)
		end,
		animate = function(p, age, seed, fx)
			p.g = CF(0, age * 0.3, 0) * A(0, age * 60, 0)
			local g = clamp(age / 0.2, 0, 1)
			fx:stretch("g", V(g, g, g))
		end,
	},
}
