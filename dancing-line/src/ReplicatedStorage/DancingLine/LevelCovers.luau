--[[
	LevelCovers (13/11/2026) — LAS PORTADAS DE LOS NIVELES.

	El dueño: "la isla de previsualización de cada nivel no debe ser una
	captura literal del gameplay, sino una isla ilustrativa del arte y
	concepto del nivel, es como la portada de un videojuego". Antes la
	pantalla de niveles recortaba un trozo del nivel de verdad y lo ponía
	sobre una losa: se veía como una foto del juego, girando y cortada.

	Ahora cada mundo tiene su PORTADA compuesta a mano: una ISLA FLOTANTE de
	vóxeles (tierra que se estrecha hacia abajo en escalones, rocas que
	cuelgan), con lo que cuenta ese nivel en pocas formas grandes y en su
	familia de color (la dirección de arte de los niveles: pastel vivo, una
	familia por escena), y encima EL CAMINO del juego (rectángulos elevados
	que giran a 90°) con LA LÍNEA recorriéndolo, sus diamantes y la corona
	en la meta. Detrás, el sol o la luna. La pantalla le pone el cielo del
	nivel en degradado y un marco de latón, y la cámara no gira: se mece.

	  LevelCovers.recipeFor(level)  "alba" | "ambar" | "caravana" |
	                                "escarcha" | "fragua" | nil
	  LevelCovers.build(parent, level, theme) -> info
	      info = { center, radius, yaw, sky = { top, bottom }, parts }

	Todo es determinista (misma semilla por receta): la portada es siempre
	la misma. Las coordenadas son locales: la isla está centrada en el
	origen con la cara de arriba en y = 0. La cámara mira desde `yaw`.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LevelCovers = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

-- Desde dónde mira la cámara (radianes en el plano XZ): de frente y un
-- poco a la izquierda. El sol va al otro lado, detrás de la isla.
LevelCovers.YAW = math.rad(222)
LevelCovers.RADIUS = 34

--[[
	Las recetas: la paleta y el cielo de cada una. Cada familia de color
	sale del tema del nivel (Config.themes) y del arte de su mundo.
]]
local RECIPES = {
	-- PRIMERA LUZ: el valle al alba. Verde menta, lago, mesetas con su
	-- cascada, pinos, y el sol que sale en coral sobre la lavanda.
	alba = {
		seed = 11,
		ground = rgb(150, 206, 176),
		earth = rgb(196, 150, 128),
		rock = rgb(150, 126, 140),
		sky = { top = rgb(255, 196, 172), bottom = rgb(206, 198, 240) },
		sun = rgb(255, 170, 130),
	},
	-- RUTA DE ÁMBAR: el desierto de mediodía. Dunas de miel, pirámide
	-- escalonada, palmeras del oasis, cactus y el camello de la caravana.
	ambar = {
		seed = 23,
		ground = rgb(246, 214, 150),
		earth = rgb(226, 160, 110),
		rock = rgb(196, 128, 100),
		sky = { top = rgb(255, 232, 196), bottom = rgb(252, 196, 150) },
		sun = rgb(255, 246, 220),
	},
	-- LAS PRÁCTICAS DE ÁMBAR: el campamento de la caravana al atardecer.
	caravana = {
		seed = 37,
		ground = rgb(240, 200, 140),
		earth = rgb(214, 146, 104),
		rock = rgb(176, 112, 96),
		sky = { top = rgb(255, 186, 150), bottom = rgb(246, 150, 140) },
		sun = rgb(255, 220, 160),
	},
	-- SENDA DE ESCARCHA: la nieve lila. Lago helado, cristales de hielo,
	-- pinos nevados, un iglú y la luna.
	escarcha = {
		seed = 41,
		ground = rgb(240, 244, 255),
		earth = rgb(178, 186, 226),
		rock = rgb(136, 140, 190),
		sky = { top = rgb(176, 186, 240), bottom = rgb(226, 230, 252) },
		sun = rgb(250, 250, 255),
	},
	-- LA FRAGUA: el volcán al atardecer. Roca lila, ríos de lava coral,
	-- obsidiana y brasas que suben.
	fragua = {
		seed = 53,
		ground = rgb(214, 196, 220),
		earth = rgb(160, 120, 150),
		rock = rgb(110, 84, 110),
		sky = { top = rgb(250, 160, 150), bottom = rgb(250, 206, 186) },
		sun = rgb(255, 196, 150),
	},
}
LevelCovers.RECIPES = RECIPES

function LevelCovers.recipeFor(level)
	if typeof(level) ~= "table" then
		return nil
	end
	-- Quien hace un nivel puede elegir la portada (level.cover.style).
	local cover = level.cover
	if typeof(cover) == "table" and typeof(cover.style) == "string" and RECIPES[cover.style] then
		return cover.style
	end
	if RECIPES[level.theme or ""] then
		return level.theme
	end
	if level.world == "desierto" then
		return "caravana"
	end
	return nil
end

----------------------------------------------------------------------
-- Piezas
----------------------------------------------------------------------

local function newBuilder(parent)
	local b = { parent = parent, count = 0 }
	function b.box(size, cf, color, props)
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide = false
		p.CastShadow = false
		p.Material = (props and props.material) or Enum.Material.SmoothPlastic
		p.Color = color
		p.Size = size
		p.CFrame = typeof(cf) == "Vector3" and CFrame.new(cf) or cf
		if props and props.transparency then
			p.Transparency = props.transparency
		end
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = b.parent
		b.count += 1
		return p
	end
	function b.wedge(size, cf, color)
		local p = Instance.new("WedgePart")
		p.Anchored = true
		p.CanCollide = false
		p.CastShadow = false
		p.Material = Enum.Material.SmoothPlastic
		p.Color = color
		p.Size = size
		p.CFrame = cf
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = b.parent
		b.count += 1
		return p
	end
	function b.disc(diameter, cf, color)
		local p = Instance.new("Part")
		p.Shape = Enum.PartType.Cylinder
		p.Anchored = true
		p.CanCollide = false
		p.CastShadow = false
		p.Material = Enum.Material.Neon
		p.Color = color
		p.Size = Vector3.new(0.4, diameter, diameter)
		p.CFrame = cf
		p.Parent = b.parent
		b.count += 1
		return p
	end
	return b
end

local function vary(color, rng, amount)
	local k = rng:NextNumber(-amount, amount)
	if k >= 0 then
		return color:Lerp(Color3.new(1, 1, 1), k)
	end
	return color:Lerp(Color3.new(0, 0, 0), -k)
end

--[[
	LA ISLA: una rejilla de baldosas de 6 x 6 dentro de un círculo con el
	borde mordido (ruido), y debajo capas que se estrechan: tierra, tierra
	más honda, roca, y unas rocas que cuelgan. `holes` deja huecos arriba
	(un lago se mete en la isla).
]]
local TILE = 6
local function island(b, rng, recipe, holes)
	local R = LevelCovers.RADIUS
	local cells = math.ceil(R / TILE) + 1
	local function inside(x, z, radius)
		local d = math.sqrt(x * x + z * z)
		-- borde mordido, pero estable (la misma semilla)
		local bite = math.noise(x * 0.09, z * 0.09, recipe.seed) * 7
		return d + bite < radius
	end
	local layers = {
		{ radius = R, top = 0, depth = 2.4, color = recipe.ground, vary = 0.05 },
		{ radius = R * 0.93, top = -2.4, depth = 4, color = recipe.earth, vary = 0.06 },
		{ radius = R * 0.76, top = -6.4, depth = 5, color = recipe.earth:Lerp(recipe.rock, 0.5), vary = 0.06 },
		{ radius = R * 0.55, top = -11.4, depth = 6, color = recipe.rock, vary = 0.07 },
		{ radius = R * 0.3, top = -17.4, depth = 6, color = recipe.rock:Lerp(Color3.new(0, 0, 0), 0.15), vary = 0.05 },
	}
	for li, layer in ipairs(layers) do
		for i = -cells, cells do
			for j = -cells, cells do
				local x, z = i * TILE, j * TILE
				if inside(x, z, layer.radius) then
					local skip = false
					if li == 1 and holes then
						for _, h in ipairs(holes) do
							if math.abs(x - h.x) < h.w / 2 and math.abs(z - h.z) < h.d / 2 then
								skip = true
							end
						end
					end
					if not skip then
						-- cada baldosa con su altura y su tono: vóxel, no losa
						local extra = li == 1 and 0 or rng:NextNumber(0, 1.5)
						local depth = layer.depth + extra
						b.box(
							Vector3.new(TILE, depth, TILE),
							Vector3.new(x, layer.top - depth / 2 + (li == 1 and rng:NextNumber(0, 0.25) or 0), z),
							vary(layer.color, rng, layer.vary)
						)
					end
				end
			end
		end
	end
	-- Rocas que cuelgan, para que flote.
	for _ = 1, 5 do
		local a = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(0, R * 0.25)
		local h = rng:NextNumber(4, 9)
		b.box(Vector3.new(3, h, 3), Vector3.new(math.cos(a) * r, -23.4 - h / 2, math.sin(a) * r), recipe.rock:Lerp(Color3.new(0, 0, 0), 0.25))
	end
end

-- Un pino de vóxel: tronco y tres pisos girados 45° alternando.
local function pine(b, x, z, h, green, snow)
	b.box(Vector3.new(1, h * 0.28, 1), Vector3.new(x, h * 0.14, z), rgb(120, 84, 64))
	for k = 0, 2 do
		local w = h * (0.62 - k * 0.17)
		local y = h * (0.32 + k * 0.22)
		local cf = CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(k % 2 == 0 and 0 or 45), 0)
		b.box(Vector3.new(w, h * 0.24, w), cf, green:Lerp(Color3.new(1, 1, 1), k * 0.05))
		if snow then
			b.box(Vector3.new(w * 0.8, h * 0.06, w * 0.8), cf * CFrame.new(0, h * 0.13, 0), rgb(250, 252, 255))
		end
	end
end

-- Una palmera: tronco en cuatro tramos que se inclinan y hojas planas.
local function palm(b, x, z, h, rng)
	local lean = rng:NextNumber(-0.35, 0.35)
	local px, py = x, 0
	for k = 1, 4 do
		local seg = h / 4
		local cf = CFrame.new(px + lean * k * 0.6, py + seg / 2, z) * CFrame.Angles(0, 0, -lean * 0.25)
		b.box(Vector3.new(1.1 - k * 0.1, seg, 1.1 - k * 0.1), cf, rgb(176, 124, 84):Lerp(rgb(214, 170, 120), k / 4))
		py += seg
	end
	local top = Vector3.new(px + lean * 2.4, h, z)
	for k = 0, 5 do
		local cf = CFrame.new(top) * CFrame.Angles(0, math.rad(k * 60), 0) * CFrame.Angles(math.rad(-22), 0, 0) * CFrame.new(0, 0, -2.2)
		b.box(Vector3.new(1.4, 0.3, 4.8), cf, k % 2 == 0 and rgb(96, 176, 120) or rgb(120, 196, 136))
	end
end

-- Un cactus de vóxel con dos brazos.
local function cactus(b, x, z, h)
	local green = rgb(110, 176, 118)
	b.box(Vector3.new(1.4, h, 1.4), Vector3.new(x, h / 2, z), green)
	b.box(Vector3.new(1.6, 0.6, 1.6), Vector3.new(x, h + 0.2, z), rgb(255, 160, 170))
	b.box(Vector3.new(1.6, 0.9, 0.9), Vector3.new(x - 1.4, h * 0.45, z), green)
	b.box(Vector3.new(0.9, h * 0.3, 0.9), Vector3.new(x - 1.9, h * 0.6, z), green)
	b.box(Vector3.new(1.6, 0.9, 0.9), Vector3.new(x + 1.4, h * 0.6, z), green)
	b.box(Vector3.new(0.9, h * 0.25, 0.9), Vector3.new(x + 1.9, h * 0.73, z), green)
end

-- Un modelo de Prefabs (los del dueño), escalado a una altura, si existe.
local function prefab(b, name, height, cf)
	local folder = ReplicatedStorage:FindFirstChild("Prefabs")
	local src = folder and folder:FindFirstChild(name)
	if not (src and src:IsA("Model")) then
		return nil
	end
	local m = src:Clone()
	local ok = pcall(function()
		local _, size = m:GetBoundingBox()
		if size.Y > 0 then
			m:ScaleTo(m:GetScale() * height / size.Y)
		end
		-- con su giro, y luego apoyado: la base de su caja sobre cf
		m:PivotTo(cf)
		local box, size2 = m:GetBoundingBox()
		local bottom = box.Position.Y - size2.Y / 2
		m:PivotTo(m:GetPivot() + Vector3.new(cf.X - box.Position.X, cf.Y - bottom, cf.Z - box.Position.Z))
	end)
	if not ok then
		m:Destroy()
		return nil
	end
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
		end
	end
	m.Parent = b.parent
	b.count += 1
	return m
end

----------------------------------------------------------------------
-- El camino y la línea (igual en todas)
----------------------------------------------------------------------

--[[
	El camino elevado del juego: rectángulos de 5 de ancho a 1,2 sobre la
	isla, girando a 90°. La línea cubre los primeros `drawn` tramos (más uno
	a medias) con su cabeza. Devuelve el final (para la corona) y los puntos
	donde van los diamantes.
]]
local function pathAndLine(b, points, theme, drawn, partial)
	local W, H = 5, 1.4
	local pathColor = theme.path or rgb(250, 246, 236)
	local edge = theme.pathAlt or pathColor:Lerp(Color3.new(0, 0, 0), 0.08)
	local trail = theme.trail or rgb(232, 87, 74)
	local function segment(a, c, width, height, y, color)
		local d = c - a
		local len = d.Magnitude
		local mid = (a + c) / 2
		local alongX = math.abs(d.X) > math.abs(d.Z)
		local size = alongX and Vector3.new(len + width, height, width) or Vector3.new(width, height, len + width)
		return b.box(size, Vector3.new(mid.X, y, mid.Z), color)
	end
	for i = 1, #points - 1 do
		local a, c = points[i], points[i + 1]
		-- un filo un pelo más ancho y oscuro debajo: el camino se lee
		segment(a, c, W + 0.6, 0.5, H - 0.6, edge)
		segment(a, c, W, H, H / 2 + 0.05, i % 2 == 0 and edge:Lerp(pathColor, 0.5) or pathColor)
	end
	-- La línea.
	local headAt = points[1]
	for i = 1, math.min(drawn + 1, #points - 1) do
		local a, c = points[i], points[i + 1]
		if i == drawn + 1 then
			c = a:Lerp(c, partial or 0.5)
		end
		segment(a, c, 2, 1.4, H + 0.7, trail)
		headAt = c
	end
	b.box(Vector3.new(2.6, 2, 2.6), Vector3.new(headAt.X, H + 1, headAt.Z), trail:Lerp(Color3.new(1, 1, 1), 0.15))
	return points[#points], headAt
end

--[[
	La corona de la meta, de vóxeles (la del juego lleva una textura que un
	ViewportFrame no pinta y salía como un bloque blanco): aro dorado, cinco
	puntas, gema roja, sobre una peana del color del camino.
]]
local function voxelCrown(b, at, theme)
	local gold, goldL = rgb(242, 186, 64), rgb(255, 222, 120)
	local base = Vector3.new(at.X, 1.4, at.Z)
	b.box(Vector3.new(4, 1, 4), base + Vector3.new(0, 0.5, 0), (theme.path or rgb(250, 246, 236)):Lerp(Color3.new(0, 0, 0), 0.05))
	local c = base + Vector3.new(0, 3.6, 0)
	b.box(Vector3.new(3.4, 1, 3.4), c, gold)
	b.box(Vector3.new(3.6, 0.3, 3.6), c + Vector3.new(0, -0.45, 0), goldL)
	for _, o in ipairs({ { 1.3, 1.3 }, { -1.3, 1.3 }, { 1.3, -1.3 }, { -1.3, -1.3 } }) do
		b.box(Vector3.new(0.7, 1.3, 0.7), c + Vector3.new(o[1], 1.1, o[2]), gold)
		b.box(Vector3.new(0.5, 0.5, 0.5), c + Vector3.new(o[1], 1.95, o[2]), goldL)
	end
	b.box(Vector3.new(0.8, 1.9, 0.8), c + Vector3.new(0, 1.4, 0), gold)
	b.box(Vector3.new(0.9, 0.9, 0.9), CFrame.new(c + Vector3.new(0, 0, 1.75)) * CFrame.Angles(0, 0, math.rad(45)), rgb(226, 64, 80))
end

local function pickups(b, theme, gems, crownAt)
	local PathBuilder = require(ReplicatedStorage:WaitForChild("DancingLine"):WaitForChild("PathBuilder"))
	pcall(function()
		PathBuilder.buildDiamonds(b.parent, gems, theme, 0)
	end)
	if crownAt then
		voxelCrown(b, crownAt, theme)
	end
end

local function v(x, z)
	return Vector3.new(x, 0, z)
end

-- El sol (o la luna) al fondo, detrás de la isla vista desde la cámara.
local function sky(b, recipe, height, size)
	local away = Vector3.new(-math.cos(LevelCovers.YAW), 0, -math.sin(LevelCovers.YAW))
	local at = away * 95 + Vector3.new(0, (height or 16) - 22, 0)
	b.disc(size or 30, CFrame.lookAt(at, at - away) * CFrame.Angles(0, math.rad(90), 0), recipe.sun)
	-- y su halo
	local halo = b.disc((size or 30) * 1.5, CFrame.lookAt(at - away * 2, at - away * 3) * CFrame.Angles(0, math.rad(90), 0), recipe.sun)
	halo.Transparency = 0.75
end

--[[
	Un sitio DETRÁS de la isla visto desde la cámara: `dist` hacia el fondo,
	`side` a la derecha (+) o a la izquierda (-) de la pantalla, `up` de
	alto. (13/11/2026: una nube puesta a mano en coordenadas salió delante
	de la cámara y tapaba la isla como un bloque blanco.)
]]
local function behind(side, up, dist)
	local away = Vector3.new(-math.cos(LevelCovers.YAW), 0, -math.sin(LevelCovers.YAW))
	local right = Vector3.new(-away.Z, 0, away.X)
	return away * dist + right * side + Vector3.new(0, up, 0)
end

-- Nubes de vóxel (dos o tres cajas blancas apiladas).
local function cloud(b, at, scale, color)
	b.box(Vector3.new(10, 2.4, 5) * scale, at, color).Name = "Sky"
	b.box(Vector3.new(6, 2.4, 4) * scale, at + Vector3.new(-1.5, 2, 0) * scale, color).Name = "Sky"
	b.box(Vector3.new(5, 2, 4) * scale, at + Vector3.new(3, 1.2, 0.5) * scale, color).Name = "Sky"
end

----------------------------------------------------------------------
-- Las portadas
----------------------------------------------------------------------

local BUILD = {}

BUILD.alba = function(b, rng, recipe, theme)
	-- el lago se mete en la isla (atrás a la derecha)
	local lake = { x = 15, z = -12, w = 16, d = 14 }
	island(b, rng, recipe, { lake })
	b.box(Vector3.new(lake.w + 2, 1.6, lake.d + 2), Vector3.new(lake.x, -1.6, lake.z), rgb(120, 196, 232), { transparency = 0.05 })
	b.box(Vector3.new(lake.w - 4, 0.2, 2), Vector3.new(lake.x - 1, -0.7, lake.z + 2), rgb(200, 236, 250))
	-- la meseta en tres pisos, con su cascada al lago
	local mesa = rgb(232, 168, 140)
	for k, s in ipairs({ { 14, 4 }, { 11, 4 }, { 8, 3 } }) do
		local y = (k - 1) * 4
		b.box(Vector3.new(s[1], s[2], s[1] - 2), Vector3.new(20, y + s[2] / 2, -24), vary(mesa, rng, 0.04))
		b.box(Vector3.new(s[1] + 0.2, 0.6, s[1] - 1.8), Vector3.new(20, y + s[2], -24), recipe.ground)
	end
	b.box(Vector3.new(2.2, 10, 0.6), Vector3.new(16.5, 5, -18.4), rgb(176, 226, 248), { material = Enum.Material.Neon, transparency = 0.15 })
	-- pinos en grupos
	for _, p in ipairs({ { -22, -16, 9 }, { -18, -22, 7 }, { -26, -6, 6 }, { 4, -26, 8 }, { -2, -22, 6 }, { 26, 8, 7 }, { 22, 16, 9 }, { -24, 18, 7 } }) do
		pine(b, p[1], p[2], p[3], rgb(84, 156, 120), false)
	end
	-- el camino: de delante a la izquierda hacia la meseta
	local points = { v(-26, 22), v(-12, 22), v(-12, 8), v(4, 8), v(4, -6), v(-6, -6), v(-6, -16) }
	local finish = pathAndLine(b, points, theme, 3, 0.6)
	pickups(b, theme, { { x = -12, y = 5, z = 15 }, { x = 4, y = 5, z = 1 }, { x = -1, y = 5, z = -6 } }, finish)
	sky(b, recipe, 10, 34)
	cloud(b, behind(-34, 4, 55), 1.2, rgb(255, 236, 240))
	cloud(b, behind(30, 10, 60), 0.9, rgb(255, 236, 240))
end

--[[
	Colocar en el ESPACIO DE LA CÁMARA (13/11/2026, tras verlas con Play: una
	duna puesta en coordenadas tapaba el camino por delante): `d` hacia el
	fondo (+) o hacia delante (-), `r` a la derecha (+) o a la izquierda (-)
	de la pantalla. La regla de la portada: lo ALTO va al fondo; delante,
	solo lo bajo, para que el camino y la línea se lean siempre.
]]
local function place(d, r)
	local away = Vector3.new(-math.cos(LevelCovers.YAW), 0, -math.sin(LevelCovers.YAW))
	local right = Vector3.new(-away.Z, 0, away.X)
	return away * d + right * r
end

-- Una duna de vóxeles: tres lomos que se estrechan, más claros arriba.
local function dune(b, at, w, color)
	local yaw = CFrame.Angles(0, math.rad(30), 0)
	for k = 0, 2 do
		local s = 1 - k * 0.3
		b.box(Vector3.new(w * s, 1.3, w * 0.6 * s), CFrame.new(at + Vector3.new(0, 0.65 + k * 1.3, 0)) * yaw, color:Lerp(Color3.new(1, 1, 1), k * 0.08))
	end
end

-- Una tienda de lona en A: dos paños inclinados, la cumbrera y la entrada.
local function tent(b, at, yawDeg, canvas)
	local base = CFrame.new(at) * CFrame.Angles(0, math.rad(yawDeg), 0)
	for _, side in ipairs({ -1, 1 }) do
		local cf = base * CFrame.new(side * 1.9, 2.4, 0) * CFrame.Angles(0, 0, math.rad(side * 40))
		b.box(Vector3.new(0.4, 6, 8), cf, side < 0 and canvas or canvas:Lerp(Color3.new(0, 0, 0), 0.12))
	end
	b.box(Vector3.new(0.6, 0.6, 8.6), base * CFrame.new(0, 4.7, 0), rgb(150, 104, 70))
	b.box(Vector3.new(1.6, 2.6, 0.3), base * CFrame.new(0, 1.3, 4), rgb(80, 56, 44))
end

BUILD.ambar = function(b, rng, recipe, theme)
	island(b, rng, recipe)
	-- la pirámide escalonada al fondo a la izquierda
	local pyramid = place(18, -16)
	for k = 0, 5 do
		local s = 16 - k * 2.6
		b.box(Vector3.new(s, 2.2, s), pyramid + Vector3.new(0, 1.1 + k * 2.2, 0), vary(rgb(236, 178, 116), rng, 0.04))
	end
	-- dunas al fondo a la derecha y una baja delante
	dune(b, place(20, 14), 12, rgb(240, 196, 128))
	dune(b, place(6, 28), 9, rgb(240, 196, 128))
	-- y delante, bajas (el primer plano no queda vacío)
	dune(b, place(-22, -4), 7, rgb(244, 204, 140))
	dune(b, place(-16, 22), 6, rgb(244, 204, 140))
	-- el oasis: agua y palmeras, a la izquierda
	local oasis = place(-4, -24)
	b.box(Vector3.new(10, 0.4, 8), oasis + Vector3.new(0, 0.3, 0), rgb(96, 200, 210))
	palm(b, oasis.X - 3, oasis.Z - 2, 9, rng)
	palm(b, oasis.X + 3, oasis.Z + 1, 7, rng)
	palm(b, oasis.X - 2, oasis.Z + 3, 8, rng)
	local c1, c2 = place(-20, 12), place(14, 26)
	cactus(b, c1.X, c1.Z, 4)
	cactus(b, c2.X, c2.Z, 5)
	-- el camello de la caravana (si el place tiene el modelo), al fondo
	prefab(b, "camello", 6, CFrame.new(place(22, 4)) * CFrame.Angles(0, math.rad(200), 0))
	local points = { v(-24, 24), v(-10, 24), v(-10, 10), v(6, 10), v(6, -4), v(-2, -4), v(-2, -14), v(8, -14) }
	local finish = pathAndLine(b, points, theme, 4, 0.5)
	pickups(b, theme, { { x = -10, y = 5, z = 17 }, { x = 6, y = 5, z = 3 }, { x = -2, y = 5, z = -9 } }, finish)
	sky(b, recipe, 6, 30)
end

BUILD.caravana = function(b, rng, recipe, theme)
	island(b, rng, recipe)
	-- el campamento al fondo: tres tiendas de lona, la hoguera y fardos
	tent(b, place(20, -10), 20, rgb(250, 236, 214))
	tent(b, place(26, 8), -10, rgb(226, 110, 96))
	tent(b, place(12, -24), 40, rgb(250, 236, 214))
	local fire = place(10, -2)
	b.box(Vector3.new(2.4, 0.6, 2.4), fire + Vector3.new(0, 0.3, 0), rgb(120, 96, 90))
	b.box(Vector3.new(1, 2, 1), fire + Vector3.new(0, 1.4, 0), rgb(255, 150, 90), { material = Enum.Material.Neon })
	for k = 0, 2 do
		local f = place(4 + k * 1.6, -16 + k)
		b.box(Vector3.new(2, 1.6, 1.6), f + Vector3.new(0, 0.8, 0), rgb(196, 140, 96))
	end
	-- los camellos, delante a la izquierda (bajos: no tapan el camino)
	prefab(b, "camello", 6, CFrame.new(place(-12, -14)) * CFrame.Angles(0, math.rad(150), 0))
	prefab(b, "camello", 5, CFrame.new(place(-4, -24)) * CFrame.Angles(0, math.rad(170), 0))
	local p1, c1 = place(14, 24), place(-18, 16)
	palm(b, p1.X, p1.Z, 8, rng)
	cactus(b, c1.X, c1.Z, 4)
	dune(b, place(24, 22), 9, rgb(236, 190, 128))
	dune(b, place(-24, 6), 7, rgb(240, 198, 136))
	local points = { v(-26, 24), v(-8, 24), v(-8, 12), v(10, 12), v(10, 0), v(-4, 0), v(-4, -6) }
	local finish = pathAndLine(b, points, theme, 3, 0.4)
	pickups(b, theme, { { x = -8, y = 5, z = 18 }, { x = 10, y = 5, z = 6 } }, finish)
	sky(b, recipe, 4, 34)
end

BUILD.escarcha = function(b, rng, recipe, theme)
	local lake = { x = -14, z = -12, w = 16, d = 14 }
	island(b, rng, recipe, { lake })
	b.box(Vector3.new(lake.w + 2, 1.6, lake.d + 2), Vector3.new(lake.x, -1.4, lake.z), rgb(196, 226, 250), { material = Enum.Material.Ice, transparency = 0.05 })
	-- cristales de hielo
	for _, c in ipairs({ { 20, -20, 9, 12 }, { 24, -14, 6, -18 }, { 16, -26, 5, 25 }, { -24, 18, 6, -10 } }) do
		b.box(Vector3.new(2, c[3], 2), CFrame.new(c[1], c[3] / 2 - 0.5, c[2]) * CFrame.Angles(math.rad(c[4]), math.rad(45), math.rad(c[4] * 0.5)), rgb(170, 206, 255), { transparency = 0.15 })
	end
	-- pinos nevados
	for _, p in ipairs({ { -24, -24, 8 }, { -28, -4, 7 }, { 2, -26, 8 }, { 26, 6, 7 }, { 20, 20, 8 }, { -26, 10, 6 } }) do
		pine(b, p[1], p[2], p[3], rgb(70, 120, 120), true)
	end
	-- el iglú
	for k = 0, 3 do
		local s = 9 - k * 2
		b.box(Vector3.new(s, 1.6, s), Vector3.new(16, 0.8 + k * 1.6, 14), rgb(248, 250, 255):Lerp(rgb(200, 210, 240), k * 0.05))
	end
	b.box(Vector3.new(2, 2.4, 1.2), Vector3.new(16, 1.2, 9.4), rgb(110, 120, 170))
	-- copos
	for _ = 1, 14 do
		b.box(Vector3.new(0.5, 0.5, 0.5), Vector3.new(rng:NextNumber(-30, 30), rng:NextNumber(6, 22), rng:NextNumber(-30, 30)), rgb(255, 255, 255))
	end
	local points = { v(-28, 26), v(-14, 26), v(-14, 12), v(2, 12), v(2, -2), v(10, -2), v(10, -12) }
	local finish = pathAndLine(b, points, theme, 3, 0.7)
	pickups(b, theme, { { x = -14, y = 5, z = 19 }, { x = 2, y = 5, z = 5 } }, finish)
	sky(b, recipe, 24, 22)
end

BUILD.fragua = function(b, rng, recipe, theme)
	island(b, rng, recipe)
	-- el volcán: pisos girados que se estrechan, cráter de lava
	local stone = rgb(150, 112, 140)
	for k = 0, 6 do
		local s = 22 - k * 2.8
		local cf = CFrame.new(14, 1.5 + k * 3, -16) * CFrame.Angles(0, math.rad(k % 2 == 0 and 0 or 45), 0)
		b.box(Vector3.new(s, 3, s), cf, vary(stone, rng, 0.05))
	end
	b.box(Vector3.new(4, 1, 4), Vector3.new(14, 22.3, -16), rgb(255, 120, 90), { material = Enum.Material.Neon })
	-- ríos de lava bajando y cruzando
	local lava = rgb(255, 118, 92)
	b.box(Vector3.new(2.4, 0.6, 14), CFrame.new(10, 8, -10) * CFrame.Angles(math.rad(-40), 0, 0), lava, { material = Enum.Material.Neon })
	-- los ríos van POR ENCIMA de las baldosas (antes se hundían en ellas)
	b.box(Vector3.new(2.4, 0.6, 22), Vector3.new(6, 0.55, 6), lava, { material = Enum.Material.Neon })
	b.box(Vector3.new(16, 0.6, 2.4), Vector3.new(-2, 0.55, 16), lava, { material = Enum.Material.Neon })
	-- un charco de lava delante, bajo (el primer plano no queda vacío)
	b.box(Vector3.new(7, 0.6, 5), CFrame.new(place(-22, 2) + Vector3.new(0, 0.55, 0)) * CFrame.Angles(0, math.rad(20), 0), lava, { material = Enum.Material.Neon })
	-- obsidiana: pocas, pequeñas y al fondo (delante tapaban el camino)
	for _, o in ipairs({ { place(16, 20), 3.4 }, { place(22, 8), 2.6 }, { place(-20, -18), 2.4 } }) do
		b.box(Vector3.new(o[2], o[2] * 1.5, o[2]), CFrame.new(o[1] + Vector3.new(0, o[2] * 0.7, 0)) * CFrame.Angles(math.rad(10), math.rad(30), 0), rgb(92, 72, 104))
	end
	-- brasas
	for _ = 1, 16 do
		b.box(Vector3.new(0.6, 0.6, 0.6), Vector3.new(rng:NextNumber(-8, 30), rng:NextNumber(10, 30), rng:NextNumber(-30, 0)), rgb(255, 170, 110), { material = Enum.Material.Neon })
	end
	local points = { v(-26, 24), v(-12, 24), v(-12, 10), v(-24, 10), v(-24, -4), v(-6, -4), v(-6, -14) }
	local finish = pathAndLine(b, points, theme, 4, 0.4)
	pickups(b, theme, { { x = -12, y = 5, z = 17 }, { x = -24, y = 5, z = 3 }, { x = -15, y = 5, z = -4 } }, finish)
	sky(b, recipe, 12, 32)
end

-- (14/11/2026) las piezas, para los planetas de las Pistas (PistaWorlds)
LevelCovers.KIT = {
	newBuilder = newBuilder, vary = vary, island = island, pine = pine, palm = palm, cactus = cactus,
	dune = dune, tent = tent, prefab = prefab, cloud = cloud, place = place,
}

function LevelCovers.build(parent, level, theme)
	local name = LevelCovers.recipeFor(level)
	local recipe = name and RECIPES[name]
	if not recipe then
		return nil
	end
	local b = newBuilder(parent)
	local rng = Random.new(recipe.seed)
	BUILD[name](b, rng, recipe, theme or {})
	return {
		recipe = name,
		center = Vector3.new(0, -5, 0),
		radius = LevelCovers.RADIUS,
		yaw = LevelCovers.YAW,
		sky = recipe.sky,
		parts = b.count,
	}
end

return LevelCovers
