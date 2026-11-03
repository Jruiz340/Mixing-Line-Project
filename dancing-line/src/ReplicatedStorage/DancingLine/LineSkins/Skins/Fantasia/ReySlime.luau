--!nonstrict
-- Rey Slime: un slime gelatinoso con corona de oro y joyas, capa real de
-- terciopelo y tesoros tragados flotando dentro. Rebota y deja charcos.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local sin, cos, clamp, abs = math.sin, math.cos, math.clamp, math.abs

local GOO = "#5fe36a"
local GOO_D = "#2fae4a"
local GOLD = "#f5c542"
local GOLD_D = "#c9971f"
local VELVET = "#b3203a"
local VELVET_D = "#7d1428"
local ERMINE = "#fbf8f0"
local STRIDE = 1.2

return {
	id = "rey_slime",
	name = "Rey Slime",
	theme = "Fantasía",
	rarity = "Legendaria",
	description = "Su majestad gelatinosa: rebota con corona y capa real, y se tragó un par de tesoros.",
	line = { color = "#5fe36a", material = "Glass", transparency = 0.25 },

	build = function(b)
		b:bone("blob", "root", V(0, -0.5, 0))
		b:bone("jelly", "blob", CF())
		b:bone("face", "blob", V(0, 0.3, -0.33))
		b:bone("crown", "blob", V(0, 0.62, 0.02))
		b:bone("cape", "blob", V(0, 0.48, 0.2))
		b:bone("cape2", "cape", V(0, -0.22, 0.06))
		b:bone("loot", "blob", V(0, 0.25, 0.02))

		-- cuerpo de gelatina (capas)
		b:ellipsoid("jelly", V(0.84, 0.66, 0.8), CF(0, 0.31, 0), GOO, "Glass", 0.35)
		b:ellipsoid("jelly", V(0.62, 0.46, 0.6), CF(0, 0.26, 0), GOO_D, "SmoothPlastic", 0.55)
		b:ellipsoid("jelly", V(1.0, 0.12, 0.96), CF(0, 0.05, 0), GOO, "Glass", 0.3)
		-- brillos especulares
		b:ellipsoid("jelly", V(0.16, 0.08, 0.06), CF(-0.2, 0.52, -0.25) * A(20, 30, 20), "#ffffff", "Neon", 0.2)
		b:ball("jelly", 0.05, V(-0.08, 0.58, -0.25), "#ffffff", "Neon", 0.25)
		-- burbujas internas
		for i = 0, 8 do
			local a = i * 2.4
			local r = 0.12 + (i % 3) * 0.06
			b:ball("jelly", 0.04 + (i % 3) * 0.02, V(math.cos(a) * r, 0.16 + (i % 4) * 0.08, math.sin(a) * r), "#d6ffd8", "Glass", 0.4)
		end
		-- tesoros tragados: moneda, llave y hueso de pez
		b:cyl("loot", 0.025, 0.12, CF(0.14, 0, 0.1) * A(0, 30, 70), GOLD, "Metal", 0.2)
		b:ring("loot", CF(-0.14, 0.05, 0.08) * A(90, 20, 0), 0.04, 0.018, 10, "#b8c0c8", "Metal", 0.2)
		b:rod("loot", V(-0.14, 0.01, 0.08), V(-0.14, -0.15, 0.06), 0.022, "#b8c0c8", "Metal", 0.2)
		b:box("loot", V(0.05, 0.022, 0.022), CF(-0.115, -0.12, 0.065), "#b8c0c8", "Metal", 0.2)
		b:box("loot", V(0.04, 0.022, 0.022), CF(-0.12, -0.08, 0.065), "#b8c0c8", "Metal", 0.2)
		b:rod("loot", V(0.0, -0.12, -0.08), V(0.0, -0.12, 0.12), 0.015, "#e8e8e0", "SmoothPlastic", 0.25)
		for k = 0, 3 do
			local z = -0.04 + k * 0.045
			b:rod("loot", V(-0.05, -0.1, z), V(0.05, -0.14, z), 0.01, "#e8e8e0", "SmoothPlastic", 0.25)
		end

		-- cara
		b:ellipsoid("face", V(0.1, 0.15, 0.05), CF(-0.11, 0.04, 0), "#123a1a", "SmoothPlastic")
		b:ellipsoid("face", V(0.1, 0.15, 0.05), CF(0.11, 0.04, 0), "#123a1a", "SmoothPlastic")
		b:ball("face", 0.04, V(-0.125, 0.08, -0.03), "#ffffff", "Neon")
		b:ball("face", 0.04, V(0.095, 0.08, -0.03), "#ffffff", "Neon")
		local smile = {}
		for i = 0, 8 do
			local a = math.rad(195 + i * 18.75)
			smile[#smile + 1] = V(math.cos(a) * 0.09, -0.08 + math.sin(a) * 0.05, -0.01)
		end
		b:tube("face", smile, 0.02, "#123a1a", "SmoothPlastic")
		b:disc("face", V(-0.2, -0.05, 0.03), V(-0.5, 0, -1), 0.08, 0.01, "#ff8fa8", "SmoothPlastic", 0.2)
		b:disc("face", V(0.2, -0.05, 0.03), V(0.5, 0, -1), 0.08, 0.01, "#ff8fa8", "SmoothPlastic", 0.2)

		-- corona
		b:cyl("crown", 0.1, 0.36, CF(0, 0, 0) * A(0, 0, 90), GOLD, "Metal")
		b:ring("crown", CF(0, -0.045, 0), 0.18, 0.03, 18, GOLD_D, "Metal")
		b:ring("crown", CF(0, 0.045, 0), 0.18, 0.025, 18, GOLD_D, "Metal")
		local gems = { "#e8304a", "#3a7bff", "#2fd07a", "#a64dff", "#3a7bff" }
		for i = 0, 4 do
			local a = math.rad(i * 72 - 90)
			local base = V(math.cos(a) * 0.17, 0.05, math.sin(a) * 0.17)
			local tip = V(math.cos(a) * 0.17, 0.2, math.sin(a) * 0.17)
			local side = V(-math.sin(a), 0, math.cos(a)) * 0.07
			b:tri("crown", base + side, base - side, tip, GOLD, "Metal", 0, 0.03)
			b:ball("crown", 0.05, tip, GOLD_D, "Metal")
			b:ball("crown", 0.04, V(math.cos(a) * 0.185, 0.0, math.sin(a) * 0.185), gems[i + 1], "Glass", 0.05)
		end
		b:crystal("crown", V(0, 0.0, -0.185), V(0, 0, -1), 0.035, 0.02, 0.025, 6, "#e8304a", "Glass", 0, 0.02)

		-- capa real
		local function capeSeg(bone, w0, w1, h, col)
			b:quad(bone, V(-w0, 0, 0), V(w0, 0, 0), V(w1, -h, 0.04), V(-w1, -h, 0.04), col, "Fabric", 0, 0.03)
		end
		capeSeg("cape", 0.28, 0.33, 0.24, VELVET)
		capeSeg("cape2", 0.33, 0.38, 0.22, VELVET_D)
		b:ring("cape", CF(0, 0.02, -0.15) * A(-10, 0, 0), 0.23, 0.08, 18, ERMINE, "Fabric", 0, 25, 155)
		for i = -2, 2 do
			b:ball("cape2", 0.05, V(i * 0.08, -0.23, 0.045), ERMINE, "Fabric")
			b:box("cape2", V(0.015, 0.03, 0.015), CF(i * 0.08, -0.23, 0.02), "#1a1a1a", "SmoothPlastic")
		end
		b:box("cape", V(0.02, 0.04, 0.02), CF(-0.15, -0.02, 0.0), "#1a1a1a", "SmoothPlastic")
		b:box("cape", V(0.02, 0.04, 0.02), CF(0.15, -0.02, 0.0), "#1a1a1a", "SmoothPlastic")

		b:collect("drip", function()
			b:emitter("blob", CF(0, 0.05, 0), "bubble", { Rate = 4, Color = GOO, Speed = { 0.2, 0.5 }, Size = { 0.06, 0.1 }, Acceleration = { 0, 0.3, 0 } })
		end)
		b:collect("splat", function()
			b:emitter("blob", CF(0, 0.05, 0), "bubble", {
				Rate = 0, Color = GOO, Speed = { 1.5, 3 }, SpreadAngle = { 75, 75 }, Size = { 0.12, 0.05 },
				Acceleration = { 0, -6, 0 }, Lifetime = { 0.4, 0.7 }, Transparency = { 0.2, 1 },
			})
		end)
	end,

	init = function(fx, s)
		s.lastHop = 0
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		local ph = (s.dist % STRIDE) / STRIDE
		local hop = math.floor(s.dist / STRIDE)
		local up = sin(ph * math.pi)
		local h = up * 0.3 * m
		local contact = (1 - up) * m
		-- gelatina: aplasta al tocar el suelo, se estira en el aire, y tiembla
		local wob = sin(t * 14) * 0.03 + sin(t * 9) * 0.02
		local sy = 1 - contact * 0.28 + up * 0.18 * m + wob
		local sxz = 1 + contact * 0.22 - up * 0.08 * m - wob * 0.5
		p.blob = CF(0, h, 0) * A(-8 * m * up, 0, -s.lean * 15)
		fx:stretch("jelly", V(sxz, sy, sxz))
		p.face = CF(0, (sy - 1) * 0.3, -(sxz - 1) * 0.3)
		p.loot = CF(0, (sy - 1) * 0.25, 0) * A(t * 20, t * 35, 0)
		p.crown = CF(0, (sy - 1) * 0.62, 0) * A(sin(t * 7) * 4 * m - up * 6 * m, 0, sin(t * 5) * 5 + s.lean * 10)
		p.cape = CF(0, (sy - 1) * 0.45, (sxz - 1) * 0.2) * A(-15 * m - up * 25 * m + sin(t * 8) * 6 * m, 0, 0)
		p.cape2 = A(-10 * m - up * 20 * m + sin(t * 9 - 1) * 10 * m, 0, sin(t * 5) * 4)
		fx:stretch("face", V(sxz, sy, 1))
		if m > 0.2 and hop ~= s.lastHop then
			s.lastHop = hop
			fx:emit("splat", 10)
		end
	end,

	onLand = function(fx)
		fx:emit("splat", 20)
	end,

	decor = {
		every = STRIDE,
		life = 2.6,
		variants = 1,
		max = 14,
		build = function(b, v)
			b:bone("pud", "root", V(0, 0.5, 0.05))
			b:ellipsoid("pud", V(0.52, 0.04, 0.46), CF(0, 0, 0), GOO, "Glass", 0.3)
			b:ellipsoid("pud", V(0.3, 0.05, 0.26), CF(0.03, 0.005, 0.02), GOO_D, "Glass", 0.35)
			for i = 0, 4 do
				local a = i * 1.3
				b:ball("pud", 0.06 + (i % 2) * 0.03, V(math.cos(a) * 0.33, 0.01, math.sin(a) * 0.3), GOO, "Glass", 0.3)
			end
		end,
		animate = function(p, age, seed, fx)
			local g = clamp(age / 0.15, 0, 1)
			local shrink = clamp(1 - (age - 0.6) / 2, 0.2, 1)
			fx:stretch("pud", V(g * shrink, 1, g * shrink))
		end,
	},
}
