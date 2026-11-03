--!nonstrict
-- Teseracto: tres cubos de luz anidados que giran en ejes distintos, con caras
-- de cristal, vértices brillantes y un núcleo que late. Deja cubos fantasma.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local sin, cos, clamp = math.sin, math.cos, math.clamp

local C1 = "#ff3fd0"
local C2 = "#3fe8ff"
local C3 = "#fff38a"

local function wireCube(b, bone, size, d, col, faceCol, faceAlpha, cornerD)
	local h = size / 2
	local corners = {}
	for x = -1, 1, 2 do
		for y = -1, 1, 2 do
			for z = -1, 1, 2 do
				corners[#corners + 1] = V(x, y, z) * h
			end
		end
	end
	for i = 1, 8 do
		for j = i + 1, 8 do
			local diff = corners[i] - corners[j]
			if math.abs(diff.Magnitude - size) < 1e-4 then
				b:rod(bone, corners[i], corners[j], d, col, "Neon")
			end
		end
		b:ball(bone, cornerD, corners[i], "#ffffff", "Neon")
	end
	if faceCol then
		b:box(bone, V(size, size, size) * 0.98, CF(), faceCol, "Glass", faceAlpha)
	end
end

return {
	id = "teseracto",
	name = "Teseracto",
	theme = "Abstractas",
	rarity = "Legendaria",
	description = "Tres cubos de luz anidados que giran en dimensiones distintas alrededor de un núcleo.",
	line = { color = "#b44dff", material = "Neon" },

	build = function(b)
		b:bone("float", "root", V(0, 0.18, 0))
		b:bone("outer", "float", CF())
		b:bone("middle", "float", CF())
		b:bone("inner", "float", CF())
		b:bone("orbit", "float", CF())

		wireCube(b, "outer", 0.78, 0.035, C1, "#ff9ff0", 0.88, 0.07)
		-- marcas de esquina tipo "brackets"
		for x = -1, 1, 2 do
			for y = -1, 1, 2 do
				for z = -1, 1, 2 do
					local c = V(x, y, z) * 0.39
					b:rod("outer", c, c - V(x * 0.12, 0, 0), 0.05, "#ffffff", "Neon", 0.2)
					b:rod("outer", c, c - V(0, y * 0.12, 0), 0.05, "#ffffff", "Neon", 0.2)
					b:rod("outer", c, c - V(0, 0, z * 0.12), 0.05, "#ffffff", "Neon", 0.2)
				end
			end
		end
		wireCube(b, "middle", 0.5, 0.03, C2, "#a6f6ff", 0.82, 0.055)
		b:collect("core", function()
			wireCube(b, "inner", 0.24, 0.025, C3, nil, nil, 0.04)
			b:box("inner", V(0.18, 0.18, 0.18), CF(), C3, "Neon", 0.15)
		end)
		b:ball("inner", 0.34, V(), "#ffffff", "Neon", 0.85)
		-- pequeños cubos en órbita
		for i = 0, 3 do
			local a = math.rad(i * 90)
			b:box("orbit", V(0.07, 0.07, 0.07), CF(math.cos(a) * 0.62, sin(i) * 0.1, math.sin(a) * 0.62) * A(45, 45, 0), i % 2 == 0 and C1 or C2, "Neon")
		end
		b:collect("light", function()
			b:light("float", V(), C1, 9, 1.8)
		end)
		b:collect("burst", function()
			b:emitter("float", CF(), "burst", { Color = { C1, C2 }, Speed = { 2, 4 } })
		end)
		b:emitter("float", CF(), "sparkle", { Rate = 6, Color = { C1, C2, C3 }, Speed = { 0.4, 0.9 }, Size = { 0.12, 0 } })
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		local boost = 1 + m * 0.6 + s.turn * 2
		p.float = CF(0, sin(t * 1.8) * 0.05, 0) * A(-8 * m, 0, -s.lean * 20)
		p.outer = A(t * 22 * boost, t * 30 * boost, 0)
		p.middle = A(-t * 45 * boost, 0, t * 38 * boost)
		p.inner = A(t * 70, t * 90, t * 50)
		p.orbit = A(0, -t * 60, sin(t) * 10)
		local beat = math.exp(-((t * 1.6) % 1) * 5)
		fx:stretch("inner", V(1, 1, 1) * (0.9 + beat * 0.3))
		fx:stretch("middle", V(1, 1, 1) * (1 + beat * 0.05))
		fx:light("light", 1.2 + beat * 1.6)
	end,

	onTurn = function(fx)
		fx:emit("burst", 14)
	end,

	decor = {
		every = 1.0,
		life = 1.6,
		variants = 2,
		max = 16,
		build = function(b, v)
			b:bone("c", "root", V(0, 0.75, 0))
			wireCube(b, "c", 0.3, 0.02, v == 1 and C1 or C2, nil, nil, 0.03)
		end,
		animate = function(p, age, seed, fx)
			p.c = CF(0, age * 0.2, 0) * A(age * 90, age * 120, 0)
			local g = 1 + age * 0.5
			fx:stretch("c", V(g, g, g))
		end,
	},
}
