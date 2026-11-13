--!nonstrict
-- Robot Monociclo: robotito de chapa que rueda sobre una sola rueda, mantiene
-- el equilibrio con los brazos, expresa emociones en su pantalla y echa vapor.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local sin, cos, clamp, exp = math.sin, math.cos, math.clamp, math.exp

local BODY = "#f2b632"
local BODY_D = "#c88d18"
local STEEL = "#9aa3ad"
local DARK = "#2d333b"
local SCREEN = "#0f1a1f"
local FACE = "#41f0ff"
local WHEEL_R = 0.2

return {
	id = "robot_monociclo",
	name = "Robot Monociclo",
	theme = "Sci-Fi",
	rarity = "Épica",
	description = "Un robotito de chapa que rueda en monociclo, hace equilibrio y muestra caritas en su pantalla.",
	line = { color = "#3c4654", material = "DiamondPlate" },

	build = function(b)
		b:bone("wheel", "root", V(0, WHEEL_R - 0.5, 0))
		b:bone("body", "root", V(0, -0.1, 0))
		b:bone("head", "body", V(0, 0.36, 0))
		b:bone("face", "head", V(0, 0.0, -0.16))
		b:bone("antenna", "head", V(0.06, 0.13, 0.02))
		b:bone("armL", "body", V(-0.24, 0.17, 0))
		b:bone("armR", "body", V(0.24, 0.17, 0))
		b:bone("foreL", "armL", V(-0.02, -0.15, 0))
		b:bone("foreR", "armR", V(0.02, -0.15, 0))

		-- rueda
		b:ring("wheel", CF() * A(0, 0, 90), WHEEL_R - 0.04, 0.09, 20, DARK, "Rubber")
		for i = 0, 11 do
			local a = math.rad(i * 30)
			b:box("wheel", V(0.1, 0.03, 0.04), CF(0, math.cos(a) * (WHEEL_R - 0.005), math.sin(a) * (WHEEL_R - 0.005)) * A(-math.deg(a), 0, 0), "#1c2026", "Rubber")
		end
		b:disc("wheel", V(0, 0, 0), V(1, 0, 0), 0.26, 0.06, STEEL, "Metal")
		for i = 0, 4 do
			local a = math.rad(i * 72)
			b:rod("wheel", V(0, 0, 0), V(0, math.cos(a) * 0.13, math.sin(a) * 0.13), 0.025, "#c9d1d9", "Metal")
		end
		b:disc("wheel", V(0.035, 0, 0), V(1, 0, 0), 0.08, 0.02, BODY, "Metal")
		b:disc("wheel", V(-0.035, 0, 0), V(-1, 0, 0), 0.08, 0.02, BODY, "Metal")

		-- horquilla
		for _, sx in ipairs({ -1, 1 }) do
			b:rod("body", V(sx * 0.07, -0.1, 0), V(sx * 0.07, -0.2, 0), 0.03, STEEL, "Metal")
			b:ball("body", 0.045, V(sx * 0.07, -0.2, 0), DARK, "Metal")
		end
		b:box("body", V(0.18, 0.05, 0.08), CF(0, -0.08, 0), DARK, "Metal")

		-- cuerpo (lata con bordes)
		b:box("body", V(0.42, 0.34, 0.32), CF(0, 0.12, 0), BODY, "Metal")
		b:box("body", V(0.44, 0.04, 0.34), CF(0, 0.29, 0), BODY_D, "Metal")
		b:box("body", V(0.44, 0.04, 0.34), CF(0, -0.05, 0), BODY_D, "Metal")
		for _, sx in ipairs({ -1, 1 }) do
			for _, sz in ipairs({ -1, 1 }) do
				b:cyl("body", 0.36, 0.05, CF(sx * 0.21, 0.12, sz * 0.16) * A(0, 0, 90), BODY_D, "Metal")
			end
		end
		-- panel del pecho
		b:box("body", V(0.26, 0.18, 0.02), CF(0, 0.12, -0.165), "#d9dde2", "Metal")
		b:collect("chest", function()
			for i = 0, 2 do
				b:box("body", V(0.05, 0.03, 0.02), CF(-0.07 + i * 0.07, 0.17, -0.178), ({ "#ff4d4d", "#ffd84d", "#4dff88" })[i + 1], "Neon")
			end
		end)
		b:disc("body", V(-0.06, 0.08, -0.178), V(0, 0, -1), 0.07, 0.015, DARK, "Metal")
		b:box("body", V(0.012, 0.05, 0.01), CF(-0.06, 0.08, -0.188) * A(0, 0, 35), "#ff4d4d", "Neon")
		for k = 0, 2 do
			b:box("body", V(0.06, 0.012, 0.01), CF(0.05, 0.1 - k * 0.025, -0.18), DARK, "Metal")
		end
		-- tornillos
		for _, p in ipairs({ V(-0.11, 0.2, -0.177), V(0.11, 0.2, -0.177), V(-0.11, 0.04, -0.177), V(0.11, 0.04, -0.177) }) do
			b:disc("body", p, V(0, 0, -1), 0.025, 0.012, STEEL, "Metal")
		end
		-- mochila con chimenea de vapor
		b:box("body", V(0.24, 0.22, 0.1), CF(0, 0.13, 0.2), "#b0b8c2", "Metal")
		b:cyl("body", 0.2, 0.06, CF(0.08, 0.3, 0.2) * A(0, 0, 90), DARK, "Metal")
		b:cyl("body", 0.03, 0.08, CF(0.08, 0.4, 0.2) * A(0, 0, 90), STEEL, "Metal")
		for i = 0, 3 do
			b:box("body", V(0.2, 0.012, 0.01), CF(-0.0, 0.07 + i * 0.035, 0.252), DARK, "Metal")
		end

		-- cuello y cabeza-pantalla
		b:cyl("body", 0.08, 0.1, CF(0, 0.33, 0) * A(0, 0, 90), STEEL, "Metal")
		b:box("head", V(0.36, 0.24, 0.28), CF(0, 0.06, 0), BODY, "Metal")
		b:box("head", V(0.3, 0.18, 0.02), CF(0, 0.06, -0.145), SCREEN, "Glass")
		for _, sx in ipairs({ -1, 1 }) do
			b:cyl("head", 0.05, 0.1, CF(sx * 0.2, 0.06, 0), "#c88d18", "Metal")
			b:cyl("head", 0.03, 0.05, CF(sx * 0.235, 0.06, 0), "#ff6a3a", "Neon")
		end
		-- cara en pantalla (ojos y boca de neón)
		b:bone("eyeL", "face", V(-0.07, 0.08, 0))
		b:bone("eyeR", "face", V(0.07, 0.08, 0))
		b:box("eyeL", V(0.06, 0.07, 0.01), CF(0, 0, -0.002), FACE, "Neon")
		b:box("eyeR", V(0.06, 0.07, 0.01), CF(0, 0, -0.002), FACE, "Neon")
		b:box("eyeL", V(0.02, 0.02, 0.012), CF(0.012, 0.015, -0.004), "#e8ffff", "Neon")
		b:box("eyeR", V(0.02, 0.02, 0.012), CF(0.012, 0.015, -0.004), "#e8ffff", "Neon")
		b:collect("mouth", function()
			for i = -2, 2 do
				b:box("face", V(0.022, 0.018, 0.01), CF(i * 0.022, 0.02 - (2 - math.abs(i)) * 0.008 + 0.018, -0.002), FACE, "Neon")
			end
		end)
		-- antena
		b:rod("antenna", V(0, 0, 0), V(0, 0.12, 0), 0.015, STEEL, "Metal")
		b:ring("antenna", CF(0, 0.05, 0), 0.025, 0.01, 8, STEEL, "Metal")
		b:collect("bulb", function()
			b:ball("antenna", 0.05, V(0, 0.14, 0), "#ff3a3a", "Neon")
		end)

		-- brazos con pinzas
		for _, sx in ipairs({ -1, 1 }) do
			local arm = sx < 0 and "armL" or "armR"
			local fore = sx < 0 and "foreL" or "foreR"
			b:ball(arm, 0.08, V(0, 0, 0), BODY_D, "Metal")
			b:rod(arm, V(0, 0, 0), V(sx * -0.02, -0.15, 0), 0.04, STEEL, "Metal")
			b:ball(fore, 0.05, V(0, 0, 0), DARK, "Metal")
			b:rod(fore, V(0, 0, 0), V(0, -0.12, -0.02), 0.035, STEEL, "Metal")
			b:box(fore, V(0.06, 0.03, 0.05), CF(0, -0.13, -0.02), DARK, "Metal")
			b:wedge(fore, V(0.015, 0.06, 0.03), CF(-0.02, -0.17, -0.02) * A(0, 0, 0), BODY, "Metal")
			b:wedge(fore, V(0.015, 0.06, 0.03), CF(0.02, -0.17, -0.02) * A(0, 180, 0), BODY, "Metal")
		end

		b:collect("steam", function()
			b:emitter("body", CF(0.08, 0.42, 0.2), "smoke", { Rate = 4, Color = "#ffffff", Size = { 0.08, 0.25 }, Speed = { 0.4, 0.8 } })
		end)
		b:collect("sparks", function()
			b:emitter("wheel", CF(0, -WHEEL_R + 0.02, 0.05) * A(-60, 0, 0), "ember", {
				Rate = 0, Speed = { 1, 2.5 }, Color = { "#ffe27a", "#ff8a2a" }, Acceleration = { 0, -4, 0 }, Lifetime = { 0.2, 0.45 },
			})
		end)
	end,

	init = function(fx, s)
		s.mood = 0
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		local roll = -s.dist / WHEEL_R
		p.wheel = A(0, 0, -s.lean * 10) * CFrame.Angles(roll, 0, 0)
		-- se inclina hacia adelante al acelerar y se tambalea para equilibrarse
		local wob = sin(t * 3.1) * 4 + sin(t * 5.3) * 2
		p.body = CF(0, sin(t * 6) * 0.008 * m, 0) * A(-12 * m + wob * 0.5, 0, wob - s.lean * 22)
		p.head = A(sin(t * 1.6) * 5, sin(t * 0.8) * 15 * (1 - m) + s.lean * 25, -wob * 0.6)
		p.antenna = A(sin(t * 7) * 15 + 20 * m, 0, sin(t * 6) * 15)
		p.armL = A(sin(t * 2) * 15, 0, -50 - wob * 4 + s.lean * 35)
		p.armR = A(-sin(t * 2) * 15, 0, 50 - wob * 4 + s.lean * 35)
		p.foreL = A(-30 + sin(t * 3) * 10, 0, 0)
		p.foreR = A(-30 - sin(t * 3) * 10, 0, 0)
		-- pantalla: parpadeo y emociones (feliz normal, sorpresa al girar)
		local blink = (t % 3) < 0.1 and 0.15 or 1
		local surprise = s.turn
		fx:stretch("eyeL", V(1 + surprise * 0.3, blink * (1 + surprise * 0.5), 1))
		fx:stretch("eyeR", V(1 + surprise * 0.3, blink * (1 + surprise * 0.5), 1))
		p.eyeL = CF(sin(t * 0.8) * 0.01, 0, 0)
		p.eyeR = CF(sin(t * 0.8) * 0.01, 0, 0)
		fx:alpha("bulb", (t % 1) < 0.5 and 0 or 0.7)
		fx:alpha("chest", (t * 4 % 1) < 0.5 and 0 or 0.4)
	end,

	onTurn = function(fx)
		fx:emit("sparks", 14)
	end,

	decor = {
		every = 0.55,
		life = 2.4,
		variants = 1,
		max = 30,
		build = function(b, v)
			b:bone("tr", "root", V(0, 0.505, 0))
			for _, z in ipairs({ -0.08, 0.08 }) do
				b:wedge("tr", V(0.07, 0.01, 0.05), CF(-0.035, 0, z) * A(0, 30, 0), "#1c2026", "Rubber", 0.2)
				b:wedge("tr", V(0.07, 0.01, 0.05), CF(0.035, 0, z) * A(0, -30, 0), "#1c2026", "Rubber", 0.2)
			end
		end,
	},
}
