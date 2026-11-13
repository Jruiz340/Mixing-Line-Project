--!nonstrict
-- Sonda Satélite: sonda espacial con aislante dorado, antena parabólica que
-- escanea, paneles solares que siguen al sol y propulsores que corrigen el rumbo.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local sin, cos, clamp = math.sin, math.cos, math.clamp

local FOIL = "#e0b24a"
local FOIL_D = "#b98a2a"
local FOIL_L = "#f3d27a"
local FRAME = "#c8d0d8"
local CELL = "#1f3f8f"
local CELL_L = "#3a6fd8"
local WHITE = "#eef1f4"

local function panel(b, bone, sx)
	-- brazo
	b:rod(bone, V(0, 0, 0), V(sx * 0.12, 0, 0), 0.03, FRAME, "Metal")
	b:cyl(bone, 0.04, 0.06, CF(sx * 0.12, 0, 0), "#7b8590", "Metal")
	-- panel 4 x 2 celdas con marco
	local x0 = sx * 0.15
	local w, h = 0.11, 0.13
	for i = 0, 3 do
		for j = 0, 1 do
			local cx = x0 + sx * (w / 2 + i * (w + 0.01))
			local cz = (j - 0.5) * (h + 0.01)
			b:box(bone, V(w, 0.015, h), CF(cx, 0, cz), (i + j) % 2 == 0 and CELL or CELL_L, "Glass", 0.05)
			b:box(bone, V(w * 0.9, 0.017, 0.006), CF(cx, 0, cz), "#8fb4ff", "SmoothPlastic", 0.3)
		end
	end
	local len = 4 * (w + 0.01)
	b:box(bone, V(len + 0.02, 0.025, 0.012), CF(x0 + sx * len / 2, 0, h + 0.012), FRAME, "Metal")
	b:box(bone, V(len + 0.02, 0.025, 0.012), CF(x0 + sx * len / 2, 0, -h - 0.012), FRAME, "Metal")
	b:box(bone, V(len + 0.02, 0.025, 0.012), CF(x0 + sx * len / 2, 0, 0), FRAME, "Metal")
	for i = 0, 4 do
		b:box(bone, V(0.012, 0.025, 2 * h + 0.04), CF(x0 + sx * i * (w + 0.01), 0, 0), FRAME, "Metal")
	end
end

return {
	id = "sonda_satelite",
	name = "Sonda Satélite",
	theme = "Sci-Fi",
	rarity = "Rara",
	description = "Una sonda espacial con aislante dorado, antena que escanea y paneles que siguen al sol.",
	line = { color = "#2b5fa8", material = "Foil" },

	build = function(b)
		b:bone("probe", "root", V(0, 0.15, 0))
		b:bone("panelL", "probe", V(-0.17, 0, 0.02))
		b:bone("panelR", "probe", V(0.17, 0, 0.02))
		b:bone("dish", "probe", V(0, 0.2, -0.02))
		b:bone("boom", "probe", V(0, -0.17, 0.08))

		-- cuerpo con aislante dorado arrugado
		b:box("probe", V(0.32, 0.3, 0.36), CF(), FOIL, "Foil")
		for i = 0, 13 do
			local face = i % 4
			local px = (i * 0.37 % 1 - 0.5) * 0.24
			local py = (i * 0.61 % 1 - 0.5) * 0.22
			local cf
			if face == 0 then
				cf = CF(px, py, -0.181)
			elseif face == 1 then
				cf = CF(0.161, py, px)
			elseif face == 2 then
				cf = CF(-0.161, py, px)
			else
				cf = CF(px, py, 0.181)
			end
			b:box("probe", V(0.07, 0.05, 0.07) * (0.6 + (i % 3) * 0.3), cf * A(i * 17, i * 31, i * 13), i % 2 == 0 and FOIL_D or FOIL_L, "Foil")
		end
		-- placas de radiador blancas
		b:box("probe", V(0.34, 0.035, 0.38), CF(0, 0.16, 0), WHITE, "SmoothPlastic")
		b:box("probe", V(0.34, 0.035, 0.38), CF(0, -0.16, 0), WHITE, "SmoothPlastic")
		for k = -2, 2 do
			b:box("probe", V(0.012, 0.04, 0.36), CF(k * 0.06, 0.165, 0), "#c9ced4", "SmoothPlastic")
		end
		-- instrumentos: cámara y sensor estelar
		b:cyl("probe", 0.08, 0.1, CF(0.06, -0.04, -0.21) * A(0, 90, 0), "#3a414b", "Metal")
		b:disc("probe", V(0.06, -0.04, -0.252), V(0, 0, -1), 0.07, 0.01, "#5ad8ff", "Glass", 0.1)
		b:box("probe", V(0.06, 0.06, 0.06), CF(-0.08, 0.05, -0.2), "#3a414b", "Metal")
		b:disc("probe", V(-0.08, 0.05, -0.232), V(0, 0, -1), 0.04, 0.01, "#ff5a5a", "Neon")
		-- propulsores en las esquinas
		for _, sx in ipairs({ -1, 1 }) do
			for _, sz in ipairs({ -1, 1 }) do
				local base = V(sx * 0.17, -0.12, sz * 0.19)
				b:cone("probe", base + V(sx * 0.05, 0, sz * 0.03), base, 0.025, 6, "#7b8590", "Metal", 0, false)
			end
		end
		b:collect("thrust", function()
			b:emitter("probe", CF(0.22, -0.12, 0.22) * A(0, 0, -90), "smoke", { Rate = 0, Color = "#e6f3ff", Size = { 0.05, 0.15 }, Speed = { 1, 1.5 }, Lifetime = { 0.3, 0.5 } })
			b:emitter("probe", CF(-0.22, -0.12, 0.22) * A(0, 0, 90), "smoke", { Rate = 0, Color = "#e6f3ff", Size = { 0.05, 0.15 }, Speed = { 1, 1.5 }, Lifetime = { 0.3, 0.5 } })
		end)

		-- paneles solares
		panel(b, "panelL", -1)
		panel(b, "panelR", 1)

		-- antena parabólica
		b:cyl("dish", 0.06, 0.05, CF(0, 0, 0) * A(0, 0, 90), "#7b8590", "Metal")
		local rimPts, midPts = {}, {}
		for k = 0, 13 do
			local a = math.rad(k * 360 / 14)
			rimPts[k + 1] = V(math.cos(a) * 0.2, 0.12, math.sin(a) * 0.2)
			midPts[k + 1] = V(math.cos(a) * 0.11, 0.07, math.sin(a) * 0.11)
		end
		for k = 1, 14 do
			local n = k % 14 + 1
			b:quad("dish", midPts[k], midPts[n], rimPts[n], rimPts[k], k % 2 == 0 and WHITE or "#dfe4ea", "SmoothPlastic", 0, 0.012)
			b:tri("dish", V(0, 0.045, 0), midPts[k], midPts[n], "#d3d9e0", "SmoothPlastic", 0, 0.012)
		end
		b:ring("dish", CF(0, 0.12, 0), 0.2, 0.015, 14, FRAME, "Metal")
		for k = 0, 2 do
			local a = math.rad(k * 120)
			b:rod("dish", V(math.cos(a) * 0.19, 0.12, math.sin(a) * 0.19), V(0, 0.27, 0), 0.01, FRAME, "Metal")
		end
		b:cyl("dish", 0.05, 0.035, CF(0, 0.27, 0) * A(0, 0, 90), "#7b8590", "Metal")

		-- mástil con luz que parpadea
		b:rod("boom", V(0, 0, 0), V(0, -0.2, 0.18), 0.015, FRAME, "Metal")
		b:rod("boom", V(0, -0.1, 0.09), V(0.08, -0.12, 0.12), 0.01, FRAME, "Metal")
		b:collect("beacon", function()
			b:ball("boom", 0.04, V(0, -0.2, 0.18), "#ff3a3a", "Neon")
		end)

		b:collect("signal", function()
			b:emitter("dish", CF(0, 0.28, 0), "sparkle", { Rate = 4, Color = { "#7fd4ff", "#ffffff" }, Speed = { 0.6, 1 }, SpreadAngle = { 10, 10 }, Size = { 0.1, 0 } })
		end)
	end,

	init = function(fx, s)
		s.nextThrust = 1.5
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		p.probe = CF(0, sin(t * 1.6) * 0.04, 0) * A(sin(t * 0.7) * 6 - 6 * m, sin(t * 0.5) * 10, sin(t * 0.9) * 8 - s.lean * 25)
		local track = sin(t * 0.6) * 40
		p.panelL = A(track, 0, 0)
		p.panelR = A(track, 0, 0)
		p.dish = A(-20 + sin(t * 1.1) * 15, t * 45, 0) * A(-25, 0, 0)
		fx:alpha("beacon", (t % 1.2) < 0.15 and 0 or 0.85)
		if t > s.nextThrust then
			s.nextThrust = t + 1.8
			fx:emit("thrust", 4)
		end
	end,

	onTurn = function(fx)
		fx:emit("thrust", 8)
	end,

	decor = {
		every = 0.7,
		life = 1.8,
		variants = 3,
		max = 30,
		build = function(b, v)
			b:bone("bit", "root", V(({ -0.25, 0.25, 0 })[v], 0.62, 0))
			local col = ({ "#5ad8ff", "#7cff6b", "#ffd84d" })[v]
			b:box("bit", V(0.07, 0.07, 0.07), CF(), col, "Neon", 0.2)
			b:box("bit", V(0.09, 0.09, 0.09), CF(), col, "Glass", 0.7)
		end,
		animate = function(p, age, seed, fx)
			p.bit = CF(0, age * 0.4, 0) * A(age * 120, age * 200, 0)
			local g = clamp(age / 0.2, 0, 1)
			fx:stretch("bit", V(g, g, g))
		end,
	},
}
