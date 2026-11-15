--[[
	PistaWorlds (14/11/2026) — LOS PLANETAS DE LAS PISTAS.

	Cada Pista (Pistas.luau) es un planeta: una isla flotante de vóxeles con
	su paisaje, en la familia de color de su mundo, y en el centro un ESTRADO
	donde se planta su Guardián Mayor. Sin camino ni línea (eso es de las
	portadas de los niveles, LevelCovers, de donde salen las piezas: KIT).
	Los usan el prólogo (H3) y el mapa del Pentagrama (H4).

	  PistaWorlds.build(parent, pistaId) -> { guardianAt, radius, color, parts }
	      guardianAt: dónde pisa el guardián (local; la isla está centrada en
	      el origen con la cara de arriba en y = 0)

	Todo es determinista (la misma semilla por Pista).
]]

local Modules = script.Parent
local LevelCovers = require(Modules:WaitForChild("LevelCovers"))
local K = LevelCovers.KIT

local PistaWorlds = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

PistaWorlds.RECIPES = {
	primavera = { seed = 11, ground = rgb(150, 206, 176), earth = rgb(196, 150, 128), rock = rgb(150, 126, 140) },
	desierto = { seed = 23, ground = rgb(246, 214, 150), earth = rgb(226, 160, 110), rock = rgb(196, 128, 100) },
	invierno = { seed = 41, ground = rgb(240, 244, 255), earth = rgb(178, 186, 226), rock = rgb(136, 140, 190) },
	volcan = { seed = 53, ground = rgb(214, 196, 220), earth = rgb(160, 120, 150), rock = rgb(110, 84, 110) },
	selva = { seed = 67, ground = rgb(92, 168, 120), earth = rgb(150, 112, 84), rock = rgb(96, 100, 92) },
	bosque = { seed = 71, ground = rgb(214, 164, 104), earth = rgb(160, 108, 80), rock = rgb(120, 92, 96) },
	orbita = { seed = 83, ground = rgb(196, 200, 216), earth = rgb(150, 150, 176), rock = rgb(104, 104, 130) },
}

-- El estrado del guardián: piedra con canto de latón, en el centro.
local function dais(b, color)
	b.box(Vector3.new(14, 1, 14), Vector3.new(0, 0.5, 2), color)
	b.box(Vector3.new(14.4, 0.3, 14.4), Vector3.new(0, 1.1, 2), rgb(217, 164, 65))
	b.box(Vector3.new(12, 0.3, 12), Vector3.new(0, 1.3, 2), color:Lerp(Color3.new(1, 1, 1), 0.15))
	return Vector3.new(0, 1.45, 2)
end

-- Un árbol de copa redonda (pisos de cajas), para la selva y el bosque.
local function roundTree(b, x, z, h, leaf, trunk)
	b.box(Vector3.new(1.2, h * 0.5, 1.2), Vector3.new(x, h * 0.25, z), trunk or rgb(120, 84, 64))
	for k = 0, 2 do
		local w = h * (0.5 - math.abs(k - 1) * 0.14)
		b.box(Vector3.new(w, h * 0.18, w), CFrame.new(x, h * (0.52 + k * 0.17), z) * CFrame.Angles(0, math.rad(k * 30), 0), leaf:Lerp(Color3.new(1, 1, 1), k * 0.06))
	end
end

local BUILD = {}

BUILD.primavera = function(b, rng, r)
	local lake = { x = 16, z = -12, w = 14, d = 12 }
	K.island(b, rng, r, { lake })
	b.box(Vector3.new(lake.w + 2, 1.6, lake.d + 2), Vector3.new(lake.x, -1.6, lake.z), rgb(120, 196, 232))
	for _, p in ipairs({ { -24, 8, 9 }, { 18, -22, 7 }, { -26, -6, 6 }, { 14, -24, 8 }, { 26, 8, 7 }, { 22, 18, 9 }, { -24, 20, 7 } }) do
		K.pine(b, p[1], p[2], p[3], rgb(84, 156, 120), false)
	end
	-- el cerezo de Lira, junto al estrado
	roundTree(b, 12, 12, 10, rgb(246, 176, 196))
	-- flores de colores
	for _ = 1, 26 do
		local a, d = rng:NextNumber(0, math.pi * 2), rng:NextNumber(8, 28)
		b.box(Vector3.new(0.8, 0.8, 0.8), Vector3.new(math.cos(a) * d, 0.5, math.sin(a) * d), ({ rgb(246, 196, 96), rgb(240, 150, 170), rgb(170, 150, 220), rgb(250, 250, 240) })[rng:NextInteger(1, 4)])
	end
	return dais(b, rgb(186, 196, 180))
end

BUILD.desierto = function(b, rng, r)
	K.island(b, rng, r)
	for k = 0, 5 do
		local s = 14 - k * 2.2
		b.box(Vector3.new(s, 2, s), Vector3.new(18, 1 + k * 2, 18), K.vary(rgb(236, 178, 116), rng, 0.04))
	end
	K.dune(b, Vector3.new(24, 0, -2), 12, rgb(240, 196, 128))
	K.dune(b, Vector3.new(22, 0, -10), 9, rgb(240, 196, 128))
	K.dune(b, Vector3.new(-22, 0, 16), 8, rgb(244, 204, 140))
	b.box(Vector3.new(9, 0.4, 7), Vector3.new(10, 0.3, -22), rgb(96, 200, 210))
	K.palm(b, 7, -24, 8, rng)
	K.palm(b, 13, -20, 7, rng)
	K.cactus(b, -8, 22, 4)
	K.cactus(b, 24, 2, 5)
	return dais(b, rgb(214, 170, 120))
end

BUILD.invierno = function(b, rng, r)
	local lake = { x = -14, z = -14, w = 14, d = 12 }
	K.island(b, rng, r, { lake })
	b.box(Vector3.new(lake.w + 2, 1.6, lake.d + 2), Vector3.new(lake.x, -1.4, lake.z), rgb(196, 226, 250), { material = Enum.Material.Ice })
	for _, c in ipairs({ { 20, -20, 9, 12 }, { 24, -12, 6, -18 }, { 16, -26, 5, 25 }, { -24, 18, 6, -10 } }) do
		b.box(Vector3.new(2, c[3], 2), CFrame.new(c[1], c[3] / 2 - 0.5, c[2]) * CFrame.Angles(math.rad(c[4]), math.rad(45), math.rad(c[4] * 0.5)), rgb(170, 206, 255), { transparency = 0.15 })
	end
	for _, p in ipairs({ { -26, 2, 7 }, { 10, 26, 8 }, { 26, 8, 7 }, { 20, 22, 8 }, { -20, 22, 6 } }) do
		K.pine(b, p[1], p[2], p[3], rgb(70, 120, 120), true)
	end
	for k = 0, 3 do
		local s = 8 - k * 1.8
		b.box(Vector3.new(s, 1.5, s), Vector3.new(16, 0.75 + k * 1.5, 14), rgb(248, 250, 255):Lerp(rgb(200, 210, 240), k * 0.05))
	end
	return dais(b, rgb(206, 214, 236))
end

BUILD.volcan = function(b, rng, r)
	K.island(b, rng, r)
	local stone = rgb(150, 112, 140)
	for k = 0, 6 do
		local s = 20 - k * 2.6
		b.box(Vector3.new(s, 3, s), CFrame.new(16, 1.5 + k * 3, -16) * CFrame.Angles(0, math.rad(k % 2 == 0 and 0 or 45), 0), K.vary(stone, rng, 0.05))
	end
	b.box(Vector3.new(4, 1, 4), Vector3.new(16, 22.3, -16), rgb(255, 120, 90), { material = Enum.Material.Neon })
	local lava = rgb(255, 118, 92)
	b.box(Vector3.new(2.4, 0.6, 20), Vector3.new(12, 0.55, 8), lava, { material = Enum.Material.Neon })
	b.box(Vector3.new(16, 0.6, 2.4), Vector3.new(-14, 0.55, 16), lava, { material = Enum.Material.Neon })
	for _, o in ipairs({ { Vector3.new(-20, 0, 18), 3.4 }, { Vector3.new(22, 0, 12), 2.6 }, { Vector3.new(-24, 0, 4), 2.4 } }) do
		b.box(Vector3.new(o[2], o[2] * 1.5, o[2]), CFrame.new(o[1] + Vector3.new(0, o[2] * 0.7, 0)) * CFrame.Angles(math.rad(10), math.rad(30), 0), rgb(92, 72, 104))
	end
	return dais(b, rgb(132, 104, 124))
end

BUILD.selva = function(b, rng, r)
	local river = { x = 18, z = 0, w = 8, d = 60 }
	K.island(b, rng, r, { river })
	b.box(Vector3.new(river.w + 2, 1.6, 50), Vector3.new(river.x, -1.5, river.z), rgb(70, 190, 180))
	for _, p in ipairs({ { -22, 14, 13 }, { -26, 2, 11 }, { -10, 24, 14 }, { 6, 24, 12 }, { -16, 22, 10 }, { 28, -18, 11 } }) do
		roundTree(b, p[1], p[2], p[3], rgb(52, 140, 84), rgb(104, 76, 56))
	end
	-- bambú y hojas grandes
	for _ = 1, 9 do
		local x, z, h = rng:NextNumber(-28, -14), rng:NextNumber(4, 18), rng:NextNumber(7, 12)
		b.box(Vector3.new(0.6, h, 0.6), Vector3.new(x, h / 2, z), rgb(150, 196, 96))
	end
	for _ = 1, 8 do
		local a, d = rng:NextNumber(0, math.pi * 2), rng:NextNumber(10, 26)
		b.box(Vector3.new(3, 0.3, 1.6), CFrame.new(math.cos(a) * d, 0.8, math.sin(a) * d) * CFrame.Angles(math.rad(15), a, 0), rgb(70, 160, 96))
	end
	return dais(b, rgb(120, 150, 120))
end

BUILD.bosque = function(b, rng, r)
	K.island(b, rng, r)
	local leaves = { rgb(226, 120, 64), rgb(240, 176, 72), rgb(196, 84, 64), rgb(232, 150, 80) }
	for i, p in ipairs({ { -22, 14, 11 }, { -26, 2, 9 }, { -4, 28, 12 }, { 24, -16, 10 }, { 22, 14, 11 }, { 4, 26, 9 }, { -18, 24, 10 } }) do
		roundTree(b, p[1], p[2], p[3], leaves[(i - 1) % #leaves + 1], rgb(96, 66, 52))
	end
	-- setas que brillan
	for _ = 1, 10 do
		local a, d = rng:NextNumber(0, math.pi * 2), rng:NextNumber(9, 27)
		local at = Vector3.new(math.cos(a) * d, 0, math.sin(a) * d)
		b.box(Vector3.new(0.5, 1, 0.5), at + Vector3.new(0, 0.5, 0), rgb(240, 230, 214))
		b.box(Vector3.new(1.6, 0.6, 1.6), at + Vector3.new(0, 1.2, 0), rgb(170, 140, 230), { material = Enum.Material.Neon })
	end
	-- hojas caídas
	for _ = 1, 30 do
		local a, d = rng:NextNumber(0, math.pi * 2), rng:NextNumber(6, 30)
		b.box(Vector3.new(0.9, 0.15, 0.9), Vector3.new(math.cos(a) * d, 0.15, math.sin(a) * d), leaves[rng:NextInteger(1, #leaves)])
	end
	return dais(b, rgb(170, 140, 120))
end

BUILD.orbita = function(b, rng, r)
	K.island(b, rng, r)
	-- cristales y rocas que flotan
	for _, c in ipairs({ { -20, 18, 8 }, { 22, -14, 10 }, { -24, 14, 6 }, { 18, 20, 7 } }) do
		b.box(Vector3.new(2.4, c[3], 2.4), CFrame.new(c[1], c[3] / 2, c[2]) * CFrame.Angles(math.rad(12), math.rad(45), 0), rgb(200, 190, 250), { transparency = 0.1 })
	end
	for _ = 1, 10 do
		local a, d = rng:NextNumber(0, math.pi * 2), rng:NextNumber(30, 46)
		b.box(Vector3.one * rng:NextNumber(1.5, 4), Vector3.new(math.cos(a) * d, rng:NextNumber(-6, 14), math.sin(a) * d), rgb(130, 130, 156))
	end
	-- el anillo (como el de un planeta), de cajas
	for k = 0, 35 do
		local a = k / 36 * math.pi * 2
		b.box(Vector3.new(6, 0.4, 2), CFrame.new(math.cos(a) * 44, -4, math.sin(a) * 44) * CFrame.Angles(0, -a, 0), rgb(226, 214, 240):Lerp(rgb(170, 160, 210), (k % 3) / 3))
	end
	-- una antena parabólica
	b.box(Vector3.new(1, 8, 1), Vector3.new(-4, 4, 24), rgb(210, 214, 226))
	b.box(Vector3.new(7, 0.6, 7), CFrame.new(-4, 8.5, 24) * CFrame.Angles(math.rad(35), 0, 0), rgb(236, 238, 246))
	return dais(b, rgb(176, 180, 200))
end

function PistaWorlds.build(parent, pistaId)
	local recipe = PistaWorlds.RECIPES[pistaId]
	if not recipe or not BUILD[pistaId] then
		return nil
	end
	local b = K.newBuilder(parent)
	local rng = Random.new(recipe.seed)
	local guardianAt = BUILD[pistaId](b, rng, recipe)
	return { guardianAt = guardianAt, radius = LevelCovers.RADIUS, parts = b.count }
end

return PistaWorlds
