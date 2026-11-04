--!nonstrict
-- Colibrí Esmeralda: colibrí iridiscente que vuela suspendido sobre la línea
-- batiendo las alas a toda velocidad. Va dejando florecitas por el camino.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local sin, cos, abs, clamp = math.sin, math.cos, math.abs, math.clamp

local GREEN = "#17a873"
local GREEN_L = "#3fe0a6"
local BELLY = "#d9efd2"
local RUBY = "#e3234f"
local RUBY_L = "#ff6a8c"
local DARK = "#1a2a26"
local WING = "#4f6f73"

local function wing(b, bone, sx)
	-- plumas primarias (largas) y secundarias (cortas) en abanico
	local root = V(0, 0, 0)
	for i = 0, 6 do
		local a = math.rad(-8 + i * 13)
		local len = 0.48 - i * 0.045
		local dir = V(sx * math.cos(a), 0.0, math.sin(a))
		local tip = root + dir * len + V(0, 0.02 - i * 0.004, 0)
		local side = V(-dir.Z, 0, dir.X) * sx
		local w = 0.045
		local col = i < 3 and WING or Builder.shade(GREEN, -0.2)
		b:tri(bone, root + side * w * 0.4, tip, root - side * w * 0.6 + dir * 0.06, col, "SmoothPlastic", 0.05, 0.012)
		b:tri(bone, root + side * w * 0.4, root + dir * (len * 0.7) + side * w, tip, Builder.shade(col, 0.1), "SmoothPlastic", 0.05, 0.012)
	end
	-- cubiertas (plumas de arriba, verdes)
	for i = 0, 3 do
		local a = math.rad(5 + i * 16)
		local dir = V(sx * math.cos(a), 0, math.sin(a))
		b:tri(bone, V(0, 0.012, 0), dir * 0.2 + V(0, 0.012, 0), dir * 0.1 + V(0, 0.012, 0.06), GREEN_L, "Foil", 0, 0.015)
	end
	b:ellipsoid(bone, V(0.14, 0.04, 0.1), CF(sx * 0.05, 0.01, 0.02), GREEN, "Foil")
	-- "borrón" de movimiento: da sensación de aleteo ultrarrápido
	b:collect("blur", function()
		b:ellipsoid(bone, V(0.62, 0.012, 0.36), CF(sx * 0.27, 0, 0.12), "#cfe7ea", "Glass", 0.82)
	end)
end

-- Estilo vóxel (03/11/2026): rehecho a cubitos como Morita.
local PX = 0.03
local vgrid, vset = Builder.grid, Builder.setPx
local VPAL = {
	G = { "#17a873", "Foil" }, -- verde esmeralda iridiscente
	g = { "#0f7f57", "Foil" },
	L = { "#3fe0a6", "Foil" },
	W = "#d9efd2", -- pecho
	w = "#c2dcb9",
	R = { "#e3234f", "Foil" }, -- gorguera rubí
	r = { "#ff6a8c", "Foil" },
	D = "#4a5652", -- pico, patas
	K = "#101414",
	X = "#ffffff",
	F = { "#4f6f73", "SmoothPlastic" }, -- plumas del ala
	f = { "#6f9396", "SmoothPlastic" },
	T = "#f3f3f3",
}
local function vhash(x, y, s)
	return bit32.bxor(x * 73856093, y * 19349663, s * 83492791)
end
-- plumaje con destellos
local function shimmer(w, h, seed)
	local rows = vgrid(w, h, "G")
	for y = 1, h do
		for x = 1, w do
			local r = vhash(x, y, seed) % 7
			if r == 0 then
				vset(rows, x, y, "L")
			elseif r == 3 then
				vset(rows, x, y, "g")
			end
		end
	end
	return rows
end
local function voxWing(b, bone, sx)
	-- plumas en escalera, del hombro hacia fuera y hacia atrás
	b:pixelBox(bone, V(sx * 3.2 * PX, 0, 0.6 * PX), V(6, 0.8, 4), PX, VPAL, "G", { top = shimmer(6, 4, 31) })
	b:pixelBox(bone, V(sx * 7.6 * PX, 0, 1.2 * PX), V(4, 0.7, 3.4), PX, VPAL, "F", { top = { "FfFf", "fFfF", "FfFf" } })
	b:pixelBox(bone, V(sx * 10.6 * PX, 0, 1.8 * PX), V(3, 0.6, 2.4), PX, VPAL, "f")
	b:pixelBox(bone, V(sx * 12.6 * PX, 0, 2.4 * PX), V(1.6, 0.5, 1.6), PX, VPAL, "F")
	-- "borrón" de movimiento: da sensación de aleteo ultrarrápido
	b:collect("blur", function()
		b:box(bone, V(0.62, 0.012, 0.36), CF(sx * 0.27, 0, 0.12), "#cfe7ea", "Glass", 0.82)
	end)
end
return {
	id = "colibri_esmeralda",
	name = "Colibrí Esmeralda",
	theme = "Animales",
	rarity = "Épica",
	description = "Un colibrí iridiscente que flota sobre la línea y siembra florecitas a su paso.",
	line = { color = "#2fbf8f", material = "SmoothPlastic" },

	build = function(b)
		b:bone("body", "root", CF(0, 0.32, 0.02) * A(-28, 0, 0))
		b:bone("head", "body", CF(0, 0.12, -0.13) * A(25, 0, 0))
		b:bone("wingL", "body", V(-0.07, 0.07, -0.04))
		b:bone("wingR", "body", V(0.07, 0.07, -0.04))
		b:bone("tail", "body", V(0, -0.08, 0.17))
		b:bone("feet", "body", V(0, -0.1, -0.02))

		-- cuerpo: verde esmeralda por encima, pecho claro
		b:pixelBox("body", V(0, 0, 0.5 * PX), V(6, 6, 10), PX, VPAL, "G", {
			top = shimmer(6, 10, 1), left = shimmer(10, 6, 2), right = shimmer(10, 6, 3), back = shimmer(6, 6, 4),
			bottom = vgrid(6, 10, "W"), front = { "GGGGGG", "GGGGGG", "GWWWWG", "WWWWWW", "WwWWwW", "WWWWWW" },
		})
		b:pixelBox("body", V(0, -2.4 * PX, -0.5 * PX), V(5, 1.6, 7), PX, VPAL, "W", { bottom = { "WwWwW", "wWwWw", "WwWwW", "wWwWw", "WwWwW", "wWwWw", "WwWwW" } })

		-- cabeza con la gorguera rubí bajo el pico
		b:pixelBox("head", V(0, 0.6 * PX, -0.5 * PX), V(5.4, 5, 5.4), PX, VPAL, "G", {
			top = shimmer(5, 5, 5), left = shimmer(5, 5, 6), right = shimmer(5, 5, 7), back = shimmer(5, 5, 8),
			front = { "GGGGG", "GGGGG", "GGGGG", "GGGGG", "GRrRG" },
		})
		b:pixelBox("head", V(0, -2.1 * PX, -1.6 * PX), V(4, 0.8, 2.6), PX, VPAL, "R", { bottom = { "RrRr", "rRrR", "RrRr" } })
		-- pico largo y fino
		b:pixelBox("head", V(0, -0.2 * PX, -6.6 * PX), V(0.9, 0.9, 7), PX, VPAL, "D")
		b:pixelBox("head", V(0, -0.35 * PX, -10.3 * PX), V(0.6, 0.6, 1), PX, VPAL, "K")
		-- ojos a los lados, con su brillo y la mancha blanca detrás
		for _, sx in ipairs({ -1, 1 }) do
			b:pixelBox("head", V(sx * 2.75 * PX, 1 * PX, -1.2 * PX), V(0.3, 1.6, 1.6), PX, VPAL, "K")
			b:pixelBox("head", V(sx * 2.92 * PX, 1.4 * PX, -1.6 * PX), V(0.1, 0.6, 0.6), PX, VPAL, "X")
			b:pixelBox("head", V(sx * 2.8 * PX, 1 * PX, 0.6 * PX), V(0.2, 0.6, 1), PX, VPAL, "X")
		end

		-- alas
		voxWing(b, "wingL", -1)
		voxWing(b, "wingR", 1)

		-- cola en abanico con puntas blancas
		b:pixelBox("tail", V(0, 0, 2.4 * PX), V(4, 0.7, 4.6), PX, VPAL, "g", { top = { "gGGg", "GgGG", "ggGg", "gggg" } })
		b:pixelBox("tail", V(0, 0, 5.2 * PX), V(5, 0.6, 1.2), PX, VPAL, "D")
		for _, sx in ipairs({ -1, 1 }) do
			b:pixelBox("tail", V(sx * 2.2 * PX, 0, 5.6 * PX), V(1.2, 0.6, 1.4), PX, VPAL, "T")
		end

		-- patitas
		for _, sx in ipairs({ -1, 1 }) do
			b:pixelBox("feet", V(sx * 1 * PX, -0.6 * PX, 0), V(0.6, 1.2, 0.6), PX, VPAL, "D")
			b:pixelBox("feet", V(sx * 1 * PX, -1.2 * PX, -0.4 * PX), V(0.6, 0.4, 1.2), PX, VPAL, "D")
		end

		b:collect("glitter", function()
			b:emitter("body", CF(0, 0, 0.1), "sparkle", { Rate = 6, Color = { GREEN_L, RUBY_L }, Size = { 0.08, 0.05, 0 }, Speed = { 0.1, 0.4 } })
		end)
		b:ribbon("tail", CF(0, 0, 0.15) * A(0, 0, 90), 0.05, {
			Lifetime = 0.35, Color = { GREEN_L, RUBY_L }, Transparency = { 0.3, 1 }, LightEmission = 0.8,
		})
	end,


	animate = function(p, t, s, fx)
		local m = s.move
		local f = t * 52
		local hover = sin(t * 3.2) * 0.04
		local dart = sin(t * 0.9) * sin(t * 2.3)
		p.body = CF(0, hover, 0) * A(-12 * m + sin(t * 1.3) * 4, dart * 10 - s.lean * 15, -s.lean * 30 + sin(t * 1.9) * 4)
		p.head = A(sin(t * 2.1) * 6, dart * 18 + s.lean * 20, 0)
		p.tail = A(sin(t * 4) * 8 + 10 * m, sin(t * 2.7) * 6, 0)
		-- aleteo en forma de ocho
		local up = sin(f) * 70
		local sweep = cos(f) * 30
		p.wingL = A(sweep * 0.3, -sweep, -up)
		p.wingR = A(sweep * 0.3, sweep, up)
		fx:alpha("blur", 0.8 + 0.08 * sin(t * 37))
	end,

	decor = {
		every = 1.2,
		life = 3.2,
		variants = 3,
		max = 30,
		build = function(b, v)
			local cols = { "#ff7aa8", "#ffd23f", "#b48cff" }
			local x = ({ -0.22, 0.2, -0.05 })[v]
			b:bone("flower", "root", CF(x, 0.51, 0) * Builder.A(0, v * 33, 0))
			for i = 0, 4 do
				local a = math.rad(i * 72)
				b:ellipsoid("flower", V(0.07, 0.02, 0.12), CF(math.cos(a) * 0.06, 0, math.sin(a) * 0.06) * Builder.A(0, -math.deg(a) + 90, 0), cols[v], "SmoothPlastic")
			end
			b:ball("flower", 0.05, V(0, 0.01, 0), "#fff4b0", "Neon")
			b:tri("flower", V(0, 0, 0.04), V(0.03, 0, 0.16), V(-0.03, 0, 0.14), "#4fae5a", "SmoothPlastic", 0, 0.01)
		end,
		animate = function(p, age, seed, fx)
			local g = clamp(age / 0.25, 0, 1)
			local pop = g < 1 and (1 + sin(g * math.pi) * 0.3) * g or 1
			fx:stretch("flower", V(pop, 1, pop))
			p.flower = Builder.A(0, age * 30, 0)
		end,
	},
}
