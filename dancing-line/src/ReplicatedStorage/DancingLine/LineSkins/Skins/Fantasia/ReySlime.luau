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

-- Estilo vóxel (03/11/2026): rehecho a cubitos como Morita.
local PX = 0.035
local PAL = {
	K = "#10301a", -- ojos
	X = "#ffffff",
	m = "#1c4a24", -- boca
	T = "#ff8fa0", -- lengua
	P = "#ff9fb0", -- mejillas
	G = GOLD,
	g = GOLD_D,
	R = "#e3234f", -- rubí
	U = "#3fa0ff", -- zafiro
	V = { VELVET, "Fabric" },
	v = { VELVET_D, "Fabric" },
	E = { ERMINE, "Fabric" },
	e = "#1a1a1a",
}
-- una capa de gelatina translúcida
local function goo(b, center, size, color, alpha)
	b:box("jelly", size * PX, CF(center * PX), color or GOO, "Glass", alpha or 0.28)
end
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
		b:bone("cape", "blob", V(0, 0.48, 0.24))
		b:bone("cape2", "cape", V(0, -0.22, 0.03))
		b:bone("loot", "blob", V(0, 0.25, 0.02))

		-- el cuerpo: gelatina escalonada como una pirámide de cubos blanda
		goo(b, V(0, 3, 0), V(20, 6, 19))
		goo(b, V(0, 9, 0), V(18.6, 6, 17.6))
		goo(b, V(0, 13.8, 0), V(16, 3.6, 15))
		goo(b, V(0, 16.6, 0), V(11, 2, 10))
		-- un núcleo más oscuro dentro y un charquito a los pies
		goo(b, V(0, 7, 0), V(13, 9, 12), GOO_D, 0.55)
		goo(b, V(0, 0.4, 0), V(22, 0.8, 21), GOO_D, 0.4)
		-- brillos de la gelatina
		b:box("jelly", V(3, 1.6, 0.4) * PX, CF(-5.5 * PX, 14.5 * PX, -7.6 * PX), "#eaffef", "Neon", 0.2)
		b:box("jelly", V(1.2, 1.2, 0.4) * PX, CF(-2.6 * PX, 15.3 * PX, -7.6 * PX), "#eaffef", "Neon", 0.2)
		b:box("jelly", V(0.4, 3, 2.4) * PX, CF(-9.5 * PX, 10 * PX, -3 * PX), "#eaffef", "Neon", 0.35)
		-- gotas que escurren por los lados
		for k = 0, 5 do
			local a = k * math.pi / 3
			local x, z = math.cos(a) * 9.6, math.sin(a) * 9.2
			goo(b, V(x, 5.4 - (k % 2) * 1.4, z), V(1.6, 3 + (k % 2) * 1.6, 1.6), GOO_D, 0.35)
		end

		-- la cara: ojos enormes con brillo, sonrisa y mejillas
		for _, sx in ipairs({ -1, 1 }) do
			b:pixelBox("face", V(sx * 3.6 * PX, 0.8 * PX, 0), V(3, 4.2, 0.5), PX, PAL, "K")
			b:pixelBox("face", V(sx * 3.6 * PX - 0.6 * PX, 1.9 * PX, -0.35 * PX), V(1.2, 1.2, 0.1), PX, PAL, "X")
			b:pixelBox("face", V(sx * 3.6 * PX + 0.7 * PX, -0.4 * PX, -0.35 * PX), V(0.6, 0.6, 0.1), PX, PAL, "X")
			b:pixelBox("face", V(sx * 6.6 * PX, -2 * PX, 0), V(2.2, 1, 0.3), PX, PAL, "P")
		end
		b:pixels("face", CF(0, -3 * PX, -0.1 * PX), PX, {
			"m.....m",
			".mmmmm.",
			"..mTm..",
		}, PAL, ".", 0.4 * PX)

		-- tesoros tragados que giran dentro
		b:pixelBox("loot", V(-2.5 * PX, 1 * PX, 0), V(3, 3, 0.9), PX, PAL, "G", { front = { "GgG", "gGg", "GgG" } })
		b:box("loot", V(2.2, 2.2, 2.2) * PX, CF(3 * PX, -1.5 * PX, 1 * PX) * A(45, 45, 0), "#e3234f", "Glass", 0.1)
		b:pixelBox("loot", V(0.5 * PX, -3.5 * PX, -1 * PX), V(2, 0.8, 2), PX, PAL, "G")
		b:box("loot", V(1.6, 1.6, 1.6) * PX, CF(-1 * PX, 3.6 * PX, 1.5 * PX) * A(45, 0, 45), "#3fa0ff", "Glass", 0.1)

		-- corona de oro de cubitos con joyas
		b:pixelBox("crown", V(0, 1.2 * PX, 0), V(9, 2.4, 9), PX, PAL, "G", {
			front = { "GRGGUGGRG", "ggggggggg" }, back = { "GUGGRGGUG", "ggggggggg" },
			left = { "GRGGUGGRG", "ggggggggg" }, right = { "GUGGRGGUG", "ggggggggg" },
		})
		for _, x in ipairs({ -1, 0, 1 }) do
			for _, z in ipairs({ -1, 0, 1 }) do
				if x ~= 0 or z ~= 0 then
					local corner = x ~= 0 and z ~= 0
					b:pixelBox("crown", V(x * 3.8 * PX, (corner and 3.8 or 3.2) * PX, z * 3.8 * PX), V(1.4, corner and 2.8 or 1.6, 1.4), PX, PAL, "G")
					if corner then
						b:pixelBox("crown", V(x * 3.8 * PX, 5.6 * PX, z * 3.8 * PX), V(0.8, 0.8, 0.8), PX, PAL, "R")
					end
				end
			end
		end

		-- capa real de terciopelo con cuello de armiño
		b:pixelBox("cape", V(0, 0.6 * PX, 0), V(15, 1.8, 2.4), PX, PAL, "E", {
			top = { "EEeEEEEeEEEEeEE", "EEEEEeEEEEeEEEE" }, back = { "EEeEEEEeEEEEeEE", "EEEEEeEEEEeEEEE" },
		})
		b:pixelBox("cape", V(0, -3.6 * PX, 0.6 * PX), V(15, 6.6, 0.8), PX, PAL, "V", { back = { "VVVVVVVVVVVVVVV", "VVvVVVVVVVVVvVV", "VVVVVVVVVVVVVVV", "VVVVVVvVVVVVVVV", "VVVVVVVVVVVVVVV", "VvVVVVVVVVVVVvV" } })
		b:pixelBox("cape2", V(0, -3 * PX, 0), V(16, 6, 0.8), PX, PAL, "V", { back = { "VVVVVVVVVVVVVVVV", "VVVvVVVVVVVVvVVV", "VVVVVVVVVVVVVVVV", "VVVVVVVvVVVVVVVV", "VVVVVVVVVVVVVVVV", "VVVVVVVVVVVVVVVV" } })
		b:pixelBox("cape2", V(0, -6.4 * PX, 0), V(16.4, 0.8, 1), PX, PAL, "G")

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
