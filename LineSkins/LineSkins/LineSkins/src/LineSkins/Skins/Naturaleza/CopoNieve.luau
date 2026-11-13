--!nonstrict
-- Copo de Nieve: un copo cristalino de seis brazos ramificados que gira
-- sobre la línea con un halo de escarcha. Deja copitos al caer.
local V, CF = Vector3.new, CFrame.new
local Builder = require(script.Parent.Parent.Parent.Builder)
local A = Builder.A
local sin, cos, clamp = math.sin, math.cos, math.clamp

local ICE = "#d8f2ff"
local ICE_D = "#9fd6f2"
local GLOW = "#8fe1ff"

-- Brazo de copo a lo largo de +X en el plano XZ (local del hueso).
local function arm(b, bone, ang, len, d, detail)
	local cf = A(0, ang, 0)
	local function P(x, z)
		return cf * V(x, 0, z)
	end
	b:rod(bone, P(0.06, 0), P(len, 0), d, ICE, "Ice")
	b:rod(bone, P(0.06, 0) + V(0, d * 0.45, 0), P(len * 0.95, 0) + V(0, d * 0.45, 0), d * 0.35, GLOW, "Neon", 0.35)
	-- ramas en pares (decrecientes)
	local branches = { { 0.36, 0.17 }, { 0.58, 0.14 }, { 0.78, 0.09 } }
	for i, br in ipairs(branches) do
		local base = len * br[1]
		local l = len * br[2] * 1.6
		for _, s in ipairs({ -1, 1 }) do
			local tip = P(base + l * 0.5, s * l * 0.866)
			b:rod(bone, P(base, 0), tip, d * 0.7, ICE, "Ice")
			if detail and i == 1 then
				-- sub-ramitas
				local mid = P(base, 0):Lerp(tip, 0.55)
				b:rod(bone, mid, mid + (cf * V(0.05, 0, s * 0.0)) + (cf * V(0.02, 0, s * 0.05)), d * 0.45, ICE_D, "Ice")
			end
			b:ball(bone, d * 0.9, tip, "#ffffff", "Ice")
		end
	end
	-- placa hexagonal en la punta
	local tipC = P(len + 0.04, 0)
	local pts = {}
	for k = 0, 5 do
		local a = math.rad(k * 60)
		pts[#pts + 1] = tipC + cf * V(math.cos(a) * 0.055, 0, math.sin(a) * 0.055)
	end
	b:fan(bone, tipC, pts, ICE_D, "Glass", 0.15, 0.02)
	b:ball(bone, 0.03, tipC + V(0, 0.012, 0), "#ffffff", "Neon")
	-- diamante intermedio
	local dm = P(len * 0.47, 0)
	b:tri(bone, dm + cf * V(-0.05, 0, 0), dm + cf * V(0, 0, 0.035), dm + cf * V(0.05, 0, 0), ICE_D, "Glass", 0.2, 0.02)
	b:tri(bone, dm + cf * V(-0.05, 0, 0), dm + cf * V(0, 0, -0.035), dm + cf * V(0.05, 0, 0), ICE_D, "Glass", 0.2, 0.02)
end

return {
	id = "copo_nieve",
	name = "Copo de Nieve",
	theme = "Naturaleza",
	rarity = "Épica",
	description = "Un copo de nieve cristalino de seis brazos que gira con un halo de escarcha.",
	line = { color = "#d4eefc", material = "Ice" },

	build = function(b)
		b:bone("float", "root", V(0, 0.15, 0))
		b:bone("flake", "float", A(55, 0, 0))
		b:bone("halo", "float", CF())
		-- seis brazos
		for i = 0, 5 do
			arm(b, "flake", i * 60, 0.5, 0.045, true)
		end
		-- pequeños brazos secundarios entre los principales
		for i = 0, 5 do
			local cf = A(0, i * 60 + 30, 0)
			b:rod("flake", cf * V(0.05, 0, 0), cf * V(0.2, 0, 0), 0.025, ICE_D, "Ice")
			b:ball("flake", 0.035, cf * V(0.2, 0, 0), "#ffffff", "Ice")
		end
		-- centro: hexágono doble con núcleo brillante
		local hex, hex2 = {}, {}
		for k = 0, 5 do
			local a = math.rad(k * 60)
			hex[#hex + 1] = V(math.cos(a) * 0.14, 0, math.sin(a) * 0.14)
			hex2[#hex2 + 1] = V(math.cos(a + math.rad(30)) * 0.09, 0.02, math.sin(a + math.rad(30)) * 0.09)
		end
		b:fan("flake", V(0, 0, 0), hex, ICE_D, "Glass", 0.1, 0.03)
		b:fan("flake", V(0, 0.02, 0), hex2, "#ffffff", "Ice", 0, 0.02)
		for k = 1, 6 do
			b:rod("flake", hex[k], hex[k % 6 + 1], 0.02, ICE, "Ice")
		end
		b:collect("core", function()
			b:ball("flake", 0.08, V(0, 0.02, 0), GLOW, "Neon", 0.1)
		end)
		-- halo de escarcha
		b:ring("halo", CF(0, -0.05, 0) * A(55, 0, 0), 0.68, 0.015, 32, GLOW, "Neon", 0.55)
		for i = 0, 11 do
			local a = math.rad(i * 30)
			b:ball("halo", 0.04, A(55, 0, 0) * V(math.cos(a) * 0.68, -0.05, math.sin(a) * 0.68), "#ffffff", "Neon", 0.2)
		end
		b:light("float", V(0, 0, 0), GLOW, 7, 1.2)
		b:collect("snow", function()
			b:emitter("float", CF(), "snow", { Rate = 10, Speed = { 0.3, 0.8 }, Lifetime = { 0.8, 1.4 } })
		end)
		b:collect("burst", function()
			b:emitter("float", CF(), "snow", { Rate = 0, Speed = { 2, 3.5 }, Lifetime = { 0.5, 0.9 }, Size = { 0.15, 0.05 } })
		end)
	end,

	animate = function(p, t, s, fx)
		local m = s.move
		p.float = CF(0, sin(t * 1.8) * 0.05, 0) * A(-6 * m, 0, -s.lean * 25)
		p.flake = A(0, s.dist * 40 + t * 30, 0)
		p.halo = A(0, -t * 20, 0)
		local pulse = 0.5 + 0.5 * sin(t * 2.6)
		fx:stretch("halo", V(1, 1, 1) * (0.95 + pulse * 0.08))
		fx:alpha("core", 0.05 + pulse * 0.3)
	end,

	onTurn = function(fx)
		fx:emit("burst", 14)
	end,

	decor = {
		every = 0.8,
		life = 3,
		variants = 3,
		max = 30,
		build = function(b, v)
			b:bone("f", "root", V(({ -0.28, 0.05, 0.26 })[v], 0.51, 0))
			local r = ({ 0.08, 0.06, 0.07 })[v]
			for i = 0, 5 do
				local cf = A(0, i * 60, 0)
				b:rod("f", V(), cf * V(r, 0, 0), 0.012, "#ffffff", "Ice")
				b:rod("f", cf * V(r * 0.55, 0, 0), cf * V(r * 0.8, 0, r * 0.25), 0.008, "#ffffff", "Ice")
				b:rod("f", cf * V(r * 0.55, 0, 0), cf * V(r * 0.8, 0, -r * 0.25), 0.008, "#ffffff", "Ice")
			end
		end,
		animate = function(p, age, seed, fx)
			local fall = clamp(1 - age / 0.8, 0, 1)
			p.f = CF(sin(age * 5 + seed) * 0.1 * fall, fall * 0.8, 0) * A(sin(age * 4) * 40 * fall, age * 90, 0)
		end,
	},
}
