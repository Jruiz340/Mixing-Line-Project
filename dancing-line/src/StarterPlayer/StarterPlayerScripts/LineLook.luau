--[[
	LineLook
	Lo que se ve encima de la linea y detras de ella, armado en 3D a partir
	de los diseños puestos (Skins): la ESTELA (una cinta de luz y/o
	particulas), el ADORNO de la cabeza y TU AVATAR, que con el diseño de
	linea "avatar" corre EN LUGAR de la linea (los tramos no se ven; ver
	Skins.apply) con los pies en el suelo.

	Lo usan el juego (LineClient, siguiendo a la punta de la linea) y la
	vista previa de la tienda (SkinShop). La vista previa es un
	ViewportFrame, y ahi Roblox no dibuja ni particulas ni cintas (Trail):
	con `viewport = true` las dos se imitan con piezas pequeñas que nacen,
	se mueven y se apagan, para que en la tienda se vea la estela de verdad.

	    local look = LineLook.new(parent, {
	        line = skin, trail = skin, head = skin,
	        figure = skin?,            -- un personaje 3D (LineSkins) en la punta
	        theme = theme, scale = 1, viewport = false,
	        runnerTemplate = Model?,   -- el avatar del jugador (ver LobbyService)
	        lineHeight = 2.8,          -- alto de la linea (a esta escala)
	    })
	    look:update(pos, dir, air)     -- pos: el centro de la punta
	    look:destroy()

	No guarda nada ni habla con el servidor: solo pinta.
]]

local Players = game:GetService("Players")
local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Skins = require(Modules:WaitForChild("Skins"))
local Scenery = require(Modules:WaitForChild("Scenery"))
-- Los personajes 3D (03/11/2026): se cargan la primera vez que hacen falta.
local LineSkins = nil
local function lineSkins()
	if not LineSkins then
		LineSkins = require(Modules:WaitForChild("LineSkins"))
	end
	return LineSkins
end

local LineLook = {}
LineLook.__index = LineLook

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local GOLD = rgb(255, 200, 70)

-- Una pieza suelta del adorno, sin fisica y sin sombra.
local function piece(model, size, cf, color, material, shape)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	if shape then
		p.Shape = shape
	end
	p.Size = size
	p.CFrame = cf
	p.Color = color
	-- (12/11/2026) sin neón en adornos ni chispas (efectos de luz fuera)
	if material == Enum.Material.Neon then
		material = Enum.Material.SmoothPlastic
	end
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = model
	return p
end

--[[
	LOS ADORNOS. Cada uno se arma a escala 1 (la linea mide 2.8) alrededor
	de su pivote, y dice como se mueve:
	  spin   cuanto gira sobre si mismo (vueltas por segundo, en radianes)
	  float  si flota encima de la punta (si no, se lleva PUESTO: va pegado
	         a la cabeza y mira hacia donde va la linea)
	  flap   si aletea (las alas)
]]
local DECOS = {}

--[[
	Rehechos el 03/11/2026 (el dueño: "unos muy pequeños, otros no se ven").
	Todos de CUBITOS (voxel, como los personajes) y medidos contra la punta
	de la línea, que es un cubo de 2.8: su centro es el origen, la cara de
	arriba está en y = 1.4 y la de delante (hacia donde va) en z = -1.4.
	  - Los PUESTOS (float = false) se arman alrededor del cubo: un sombrero
	    se apoya en y = 1.4.
	  - Los que FLOTAN se arman alrededor de su centro, que va 1.4 por
	    encima de la cara de arriba (LineLook:update): miden ~2.
	`blink`: la pieza "Blink" parpadea (la antena).
]]
local INK = rgb(34, 32, 40)
local BRASS = rgb(222, 170, 64)
local CREAM = rgb(244, 236, 220)

-- Un cubito: centro (x, y, z) y medidas (sx, sy, sz).
local function vox(m, x, y, z, sx, sy, sz, color, material)
	return piece(m, Vector3.new(sx, sy, sz), CFrame.new(x, y, z), color, material)
end

-- Una figura plana de cubitos a partir de un dibujo: cada fila es un texto,
-- "#" pone un cubito de `size` (las filas de arriba a abajo). El centro del
-- dibujo queda en el origen; `depth` es el grosor.
local function pixels(m, rows, size, depth, colors, material, z)
	local h, w = #rows, #rows[1]
	for r, row in ipairs(rows) do
		for c = 1, w do
			local ch = string.sub(row, c, c)
			local color = colors[ch]
			if color then
				vox(m, (c - (w + 1) / 2) * size, ((h + 1) / 2 - r) * size, z or 0, size, size, depth, color, material)
			end
		end
	end
end

DECOS.nota = { spin = 0, sway = true, float = true, build = function(m)
	pixels(m, {
		"....##..",
		"....###.",
		"....#.##",
		"....#..#",
		"....#...",
		"....#...",
		".####...",
		"#####...",
		"####....",
	}, 0.32, 0.4, { ["#"] = BRASS }, Enum.Material.SmoothPlastic)
end }

-- (12/11/2026, "mejora el diseño de los adornos") con volumen: cara
-- dorada clara delante, borde ámbar detrás y un brillo de píxel.
DECOS.estrella = { spin = 1.4, float = true, build = function(m)
	pixels(m, {
		"...o...",
		"..ooo..",
		"ooooooo",
		".ooooo.",
		"..ooo..",
		".oo.oo.",
		"oo...oo",
	}, 0.36, 0.28, { o = rgb(255, 200, 70) }, Enum.Material.SmoothPlastic, -0.08)
	pixels(m, {
		"...o...",
		"..ooo..",
		"ooooooo",
		".ooooo.",
		"..ooo..",
		".oo.oo.",
		"oo...oo",
	}, 0.36, 0.2, { o = rgb(206, 132, 34) }, Enum.Material.SmoothPlastic, 0.18)
	vox(m, -0.18, 0.5, -0.24, 0.2, 0.2, 0.05, rgb(255, 246, 210))
	vox(m, 0, 0.14, -0.24, 0.12, 0.12, 0.05, rgb(255, 236, 170))
end }

DECOS.gema = { spin = 1.8, float = true, build = function(m)
	-- Un diamante de pisos: cuadrados girados 45° que crecen y menguan.
	local sizes = { 0.5, 1.25, 1.9, 2.15, 1.5, 0.85, 0.35 }
	local colors = { rgb(200, 245, 255), rgb(150, 225, 255), rgb(110, 205, 250), rgb(90, 190, 245), rgb(70, 160, 230), rgb(55, 135, 210), rgb(45, 110, 190) }
	for i, s in ipairs(sizes) do
		local p = piece(m, Vector3.new(s, 0.36, s), CFrame.new(0, 1.3 - i * 0.36, 0) * CFrame.Angles(0, math.rad(45), 0), colors[i], Enum.Material.Glass)
		p.Transparency = 0.1
	end
	vox(m, 0, 0.15, 0, 0.7, 0.7, 0.7, rgb(220, 250, 255), Enum.Material.Neon)
end }

DECOS.vinilo = { spin = 3, float = true, build = function(m)
	local tilt = CFrame.Angles(math.rad(70), 0, 0)
	local disc = piece(m, Vector3.new(0.18, 2.3, 2.3), tilt * CFrame.Angles(0, 0, math.rad(90)), rgb(20, 20, 24), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
	disc.Reflectance = 0.15
	piece(m, Vector3.new(0.2, 0.9, 0.9), tilt * CFrame.Angles(0, 0, math.rad(90)), rgb(150, 30, 50), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
	piece(m, Vector3.new(0.22, 0.16, 0.16), tilt * CFrame.Angles(0, 0, math.rad(90)), CREAM, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
	-- Un surco brillante.
	piece(m, Vector3.new(0.19, 1.7, 1.7), tilt * CFrame.Angles(0, 0, math.rad(90)), rgb(60, 60, 70), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder).Transparency = 0.6
end }

DECOS.halo = { spin = 1, float = true, build = function(m)
	for k = 0, 15 do
		local a = k * math.pi / 8
		piece(m, Vector3.new(0.42, 0.26, 0.42), CFrame.new(math.cos(a) * 1.35, -0.3, math.sin(a) * 1.35) * CFrame.Angles(0, -a, 0),
			rgb(255, 232, 150), Enum.Material.Neon)
	end
end }

DECOS.pez = { spin = 0, sway = true, float = true, build = function(m)
	local o, w, k = rgb(255, 128, 40), CREAM, INK
	pixels(m, {
		"..ooo....",
		".ooooo.o.",
		"okwooowoo",
		"ooowoowoo",
		".ooooo.o.",
		"..ooo....",
	}, 0.36, 0.6, { o = o, w = w, k = k }, Enum.Material.SmoothPlastic)
end }

-- PUESTOS ------------------------------------------------------------

-- (12/11/2026) el sombrero de copa, con ala de dos pisos, copa que se
-- abre un poco hacia arriba, cinta de raso con su hebilla de latón y un
-- reflejo de seda en la copa.
DECOS.copa = { float = false, build = function(m)
	local felt, felt2, satin = INK, rgb(52, 50, 62), rgb(150, 28, 44)
	vox(m, 0, 1.46, 0, 2.9, 0.14, 2.9, felt2)
	vox(m, 0, 1.56, 0, 2.6, 0.12, 2.6, felt)
	vox(m, 0, 1.98, 0, 1.86, 0.7, 1.86, felt)
	vox(m, 0, 2.6, 0, 1.92, 0.6, 1.92, felt)
	vox(m, 0, 3.12, 0, 1.98, 0.5, 1.98, felt)
	vox(m, 0, 3.4, 0, 2.02, 0.08, 2.02, felt2)
	vox(m, 0, 1.86, 0, 1.92, 0.36, 1.92, satin)
	vox(m, -0.55, 1.86, -0.98, 0.42, 0.42, 0.06, BRASS)
	vox(m, -0.55, 1.86, -1.0, 0.22, 0.22, 0.04, satin)
	-- el reflejo de la seda
	vox(m, 0.55, 2.6, -0.97, 0.16, 1.1, 0.04, rgb(78, 76, 92))
end }

-- (12/11/2026) el vaquero: ala ancha que sube por los lados en escalera,
-- copa con el pellizco delante y la hendidura arriba, cinta trenzada con
-- tres tachuelas de latón y el borde del ala cosido.
DECOS.vaquero = { float = false, build = function(m)
	local leather, light, dark = rgb(146, 96, 56), rgb(174, 120, 74), rgb(86, 54, 30)
	vox(m, 0, 1.5, 0, 2.6, 0.18, 3.2, leather)
	for _, side in ipairs({ -1, 1 }) do
		vox(m, side * 1.45, 1.6, 0, 0.32, 0.22, 3.0, leather)
		vox(m, side * 1.68, 1.76, 0, 0.26, 0.24, 2.7, leather)
		vox(m, side * 1.84, 1.95, 0, 0.2, 0.22, 2.3, light)
	end
	vox(m, 0, 1.42, -1.62, 2.5, 0.06, 0.06, light) -- la costura del ala
	vox(m, 0, 2.15, 0.1, 1.9, 0.95, 2.2, leather)
	vox(m, 0, 2.7, 0.2, 1.7, 0.3, 1.9, leather)
	vox(m, 0, 2.86, 0.25, 0.3, 0.06, 1.3, dark) -- la hendidura de arriba
	for _, side in ipairs({ -1, 1 }) do
		vox(m, side * 0.42, 2.55, -0.86, 0.36, 0.5, 0.12, dark) -- el pellizco
	end
	vox(m, 0, 1.78, 0.1, 1.96, 0.3, 2.26, dark)
	for _, x in ipairs({ -0.6, 0, 0.6 }) do
		vox(m, x, 1.78, -1.03, 0.16, 0.16, 0.06, BRASS)
	end
end }

DECOS.auriculares = { float = false, build = function(m)
	local band, cup = rgb(44, 42, 52), rgb(232, 87, 74)
	-- La diadema de cubitos, de lado a lado por encima.
	local arc = { { -1.65, 0.9 }, { -1.55, 1.45 }, { -1.25, 1.85 }, { -0.75, 2.05 }, { -0.25, 2.12 }, { 0.25, 2.12 }, { 0.75, 2.05 }, { 1.25, 1.85 }, { 1.55, 1.45 }, { 1.65, 0.9 } }
	for _, p in ipairs(arc) do
		vox(m, p[1], p[2], 0, 0.42, 0.42, 0.5, band)
	end
	for _, side in ipairs({ -1, 1 }) do
		vox(m, side * 1.62, 0.15, 0, 0.5, 1.3, 1.3, cup)
		vox(m, side * 1.9, 0.15, 0, 0.12, 0.8, 0.8, band)
		vox(m, side * 1.48, 0.15, 0, 0.26, 1.1, 1.1, rgb(60, 58, 70))
	end
end }

-- (12/11/2026) gafas de sol con montura de latón, cristales ahumados de
-- dos tonos (más oscuros arriba), puente doble, reflejo de píxel y patillas.
DECOS.gafas = { float = false, build = function(m)
	local z = -1.48
	local y = 0.55
	for _, side in ipairs({ -1, 1 }) do
		local x = side * 0.72
		vox(m, x, y + 0.36, z, 1.06, 0.1, 0.1, BRASS)
		vox(m, x, y - 0.38, z, 0.86, 0.08, 0.1, BRASS)
		vox(m, x + side * 0.53, y, z, 0.08, 0.8, 0.1, BRASS)
		vox(m, x - side * 0.48, y + 0.05, z, 0.08, 0.6, 0.1, BRASS)
		vox(m, x, y + 0.16, z + 0.02, 0.96, 0.38, 0.06, rgb(30, 34, 44))
		vox(m, x, y - 0.18, z + 0.02, 0.8, 0.32, 0.06, rgb(52, 70, 84))
		vox(m, x - side * 0.22, y + 0.2, z - 0.03, 0.16, 0.16, 0.03, rgb(236, 240, 248))
		vox(m, side * 1.44, y + 0.3, -0.72, 0.1, 0.14, 1.5, BRASS)
	end
	vox(m, 0, y + 0.36, z, 0.4, 0.08, 0.1, BRASS)
	vox(m, 0, y + 0.18, z, 0.3, 0.06, 0.1, BRASS)
end }

DECOS.orejas = { float = false, build = function(m)
	-- Oscuras con el interior rosa: se ven sobre cualquier color de línea.
	local color, inner = INK, rgb(255, 150, 170)
	for _, side in ipairs({ -1, 1 }) do
		local x = side * 0.85
		vox(m, x, 1.7, 0.2, 1.2, 0.6, 0.6, color)
		vox(m, x, 2.25, 0.2, 0.9, 0.55, 0.6, color)
		vox(m, x, 2.75, 0.2, 0.56, 0.5, 0.6, color)
		vox(m, x, 3.15, 0.2, 0.26, 0.34, 0.6, color)
		vox(m, x, 2.0, -0.13, 0.64, 0.6, 0.06, inner)
		vox(m, x, 2.45, -0.13, 0.36, 0.4, 0.06, inner)
	end
end }

DECOS.flor = { float = false, build = function(m)
	local petal, center = rgb(245, 244, 240), rgb(255, 196, 50)
	vox(m, 0.5, 1.75, 0, 0.26, 0.7, 0.26, rgb(70, 140, 60))
	vox(m, 0.85, 1.7, 0, 0.5, 0.18, 0.36, rgb(90, 170, 70))
	local y = 2.35
	vox(m, 0.5, y, 0, 0.62, 0.5, 0.62, center)
	for _, d in ipairs({ { 0.66, 0 }, { -0.66, 0 }, { 0, 0.66 }, { 0, -0.66 } }) do
		vox(m, 0.5 + d[1], y, d[2], 0.66, 0.34, 0.66, petal)
	end
	for _, d in ipairs({ { 0.48, 0.48 }, { -0.48, 0.48 }, { 0.48, -0.48 }, { -0.48, -0.48 } }) do
		vox(m, 0.5 + d[1], y - 0.06, d[2], 0.46, 0.28, 0.46, rgb(250, 196, 208))
	end
end }

DECOS.antena = { float = false, blink = true, build = function(m)
	vox(m, 0, 1.55, 0, 1.0, 0.3, 1.0, rgb(110, 116, 128), Enum.Material.Metal)
	vox(m, 0, 2.5, 0, 0.24, 1.7, 0.24, rgb(150, 156, 168), Enum.Material.Metal)
	vox(m, 0, 2.2, 0, 0.5, 0.12, 0.5, rgb(110, 116, 128), Enum.Material.Metal)
	local bulb = vox(m, 0, 3.55, 0, 0.62, 0.62, 0.62, rgb(255, 70, 70), Enum.Material.Neon)
	bulb.Name = "Blink"
end }

-- Las alas: cada una un Model ("LeftWing"/"RightWing") que aletea sobre su
-- bisagra, al lado del cubo (x = ±1.4).
local function buildWings(m, feather, tip, material)
	for _, side in ipairs({ -1, 1 }) do
		local wing = Instance.new("Model")
		wing.Name = side < 0 and "LeftWing" or "RightWing"
		-- Plumas en escalera (largas arriba, cortas abajo), levantadas 25°
		-- desde la bisagra y en un plano de canto hacia atrás, para que se
		-- vean desde la cámara de detrás.
		local hinge = CFrame.new(side * 1.45, 0.9, 0.5) * CFrame.Angles(0, 0, side * math.rad(25))
		local rows = { { 3.0, 0.75 }, { 2.6, 0.3 }, { 2.1, -0.15 }, { 1.5, -0.6 } }
		for i, r in ipairs(rows) do
			local len, y = r[1], r[2]
			piece(wing, Vector3.new(len, 0.42, 0.36), hinge * CFrame.new(side * len / 2, y, 0), feather, material)
			piece(wing, Vector3.new(0.42, 0.42, 0.4), hinge * CFrame.new(side * (len - 0.21), y, 0), i <= 2 and tip or feather, material)
		end
		piece(wing, Vector3.new(0.4, 0.42, 0.38), hinge * CFrame.new(side * 3.25, 1.15, 0), tip, material)
		wing.Parent = m
	end
end

DECOS.alas = { float = false, flap = true, build = function(m)
	buildWings(m, rgb(248, 248, 252), rgb(214, 218, 230), Enum.Material.SmoothPlastic)
end }

DECOS.alasoro = { float = false, flap = true, build = function(m)
	buildWings(m, rgb(236, 180, 60), rgb(255, 236, 150), Enum.Material.Foil)
	for _, wing in ipairs(m:GetChildren()) do
		for _, p in ipairs(wing:GetChildren()) do
			p.Reflectance = 0.2
		end
	end
end }

local function crown(m, gemColors)
	-- Un aro cuadrado de cubitos con puntas en las esquinas y en medio,
	-- casi del ancho de la punta.
	local y, r = 1.75, 1.2
	for _, s in ipairs({ { 0, -r, 2.7, 0.3 }, { 0, r, 2.7, 0.3 }, { -r, 0, 0.3, 2.7 }, { r, 0, 0.3, 2.7 } }) do
		vox(m, s[1], y, s[2], s[3], 0.7, s[4], BRASS, Enum.Material.Foil)
	end
	local k = 0
	for _, x in ipairs({ -1, 0, 1 }) do
		for _, z in ipairs({ -1, 0, 1 }) do
			if x ~= 0 or z ~= 0 then
				k += 1
				local corner = x ~= 0 and z ~= 0
				vox(m, x * r, y + 0.62, z * r, 0.46, corner and 0.66 or 0.5, 0.46, BRASS, Enum.Material.Foil)
				if corner then
					vox(m, x * r, y + 1.1, z * r, 0.28, 0.3, 0.28, BRASS, Enum.Material.Foil)
				else
					vox(m, x * (r + 0.1), y, z * (r + 0.1), 0.34, 0.34, 0.34, gemColors[k % #gemColors + 1], Enum.Material.Neon)
				end
			end
		end
	end
end

DECOS.corona = { float = false, build = function(m)
	crown(m, { rgb(220, 40, 70), rgb(60, 140, 255) })
end }

-- PREMIUM: la corona con un diamante celeste que gira encima.
DECOS.coronadiamante = { float = false, build = function(m)
	crown(m, { rgb(120, 220, 255), rgb(255, 120, 190) })
	local gem = { 0.4, 0.95, 1.2, 0.8, 0.35 }
	for i, s in ipairs(gem) do
		piece(m, Vector3.new(s, 0.28, s), CFrame.new(0, 3.75 - i * 0.26, 0) * CFrame.Angles(0, math.rad(45), 0), rgb(150, 230, 255), Enum.Material.Neon)
	end
end }

-- Retirados (03/11/2026): se dibujan como su reemplazo, por si alguien
-- los tuviera puestos antes de cargar la cartera nueva.
DECOS.cubo = DECOS.gema
DECOS.orbita = DECOS.estrella
DECOS.gorro = DECOS.copa

-- (14/11/2026) LOS 102 ADORNOS NUEVOS (LineDecosExtra): se añaden aquí,
-- con las mismas piezas. Si algo fallara, el juego sigue con los de siempre.
do
	local ok, err = pcall(function()
		require(script.Parent:WaitForChild("LineDecosExtra"))(DECOS, vox, piece, pixels, rgb, INK, BRASS, CREAM)
	end)
	if not ok then
		warn("[LineLook] adornos nuevos: " .. tostring(err))
	end
	-- (18/11/2026) LOS DE PAGO, rehechos y nuevos (LineDecosPremium):
	-- sustituyen alasoro y coronadiamante y añaden los cinco de Robux.
	local okP, errP = pcall(function()
		require(script.Parent:WaitForChild("LineDecosPremium"))(DECOS, vox, piece, pixels, rgb, INK, BRASS, CREAM)
	end)
	if not okP then
		warn("[LineLook] adornos de pago: " .. tostring(errP))
	end
end

-- Arma el adorno; devuelve el Model y su definicion (o nil).
local function buildDeco(parent, skin, color, scale)
	local def = skin and skin.deco and DECOS[skin.deco]
	if not def then
		return nil
	end
	local model = Instance.new("Model")
	model.Name = "HeadDeco"
	def.build(model, color or rgb(240, 82, 66))
	model.WorldPivot = CFrame.new()
	if scale ~= 1 then
		model:ScaleTo(scale)
	end
	model.Parent = parent
	return model, def
end
LineLook.DECOS = DECOS

----------------------------------------------------------------------
-- La estela de verdad (en el mundo)
----------------------------------------------------------------------

local function colorSequence(colors)
	if #colors == 1 then
		return ColorSequence.new(colors[1])
	end
	local keys = {}
	for i, c in ipairs(colors) do
		table.insert(keys, ColorSequenceKeypoint.new((i - 1) / (#colors - 1), c))
	end
	return ColorSequence.new(keys)
end

local function ribbonColors(ribbon)
	return ribbon.rainbow and Skins.RAINBOW or ribbon.colors or { rgb(255, 255, 255) }
end

local function buildEmitter(holder, fx, scale)
	local e = Instance.new("ParticleEmitter")
	e.Texture = Skins.TEXTURES[fx.texture] or Skins.TEXTURES.sparkle
	e.Rate = fx.rate
	e.Lifetime = NumberRange.new(fx.life[1], fx.life[2])
	e.Speed = NumberRange.new(fx.speed[1] * scale, fx.speed[2] * scale)
	e.Size = NumberSequence.new(fx.size[1] * scale, fx.size[2] * scale)
	e.SpreadAngle = Vector2.new(fx.spread, fx.spread)
	e.Acceleration = (fx.accel or Vector3.zero) * scale
	e.LightEmission = 0 -- (12/11/2026) sin brillo
	e.Transparency = NumberSequence.new(fx.fade or 0.1, 1)
	e.Rotation = NumberRange.new(0, 360)
	e.RotSpeed = NumberRange.new(-90, 90)
	e.Color = fx.rainbow and colorSequence(Skins.RAINBOW) or ColorSequence.new(fx.color)
	e.Parent = holder
	return e
end

----------------------------------------------------------------------
-- La estela imitada (en un ViewportFrame no hay particulas ni cintas)
----------------------------------------------------------------------

-- Una direccion al azar dentro de un cono de `spread` grados hacia arriba.
local function randomDir(rng, spread)
	local v = Vector3.new(rng:NextNumber(-1, 1), rng:NextNumber(-1, 1), rng:NextNumber(-1, 1))
	if v.Magnitude < 1e-3 then
		v = Vector3.yAxis
	end
	v = v.Unit
	local k = math.clamp(spread / 180, 0, 1)
	return (Vector3.yAxis:Lerp(v, k)).Unit
end

----------------------------------------------------------------------
-- Tu avatar
----------------------------------------------------------------------

-- Animaciones de Roblox de correr y de saltar, por tipo de cuerpo.
local RUN = { R15 = "rbxassetid://507767714", R6 = "rbxassetid://180426354" }
local JUMP = { R15 = "rbxassetid://507765000", R6 = "rbxassetid://125750702" }

--[[
	Prepara una copia del avatar para correr: solo la raiz anclada (el
	esqueleto cuelga de ella y la animacion lo mueve; si se anclara todo,
	el cuerpo saldria descosido), sin choques ni estado de fisica. Devuelve
	el modelo, cuanto hay de la raiz a los pies y lo que mide.
]]
local function prepareRunner(template, parent, scale)
	local model = template:Clone()
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local root = model:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root then
		model:Destroy()
		return nil
	end
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.EvaluateStateMachine = false
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = d == root
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			d.Massless = d ~= root
		elseif d:IsA("Script") or d:IsA("LocalScript") then
			d:Destroy()
		end
	end
	-- De la raiz a los pies, a escala 1: del propio avatar, no de su caja
	-- (los accesorios la estiran: ver Scenery.rootHeight). La caja solo da
	-- lo que mide, para poner el adorno encima de la cabeza.
	local _, size = model:GetBoundingBox()
	local hip = Scenery.rootHeight(humanoid, root)
	local height = size.Y
	if scale ~= 1 then
		model:ScaleTo(scale)
	end
	model.Parent = parent
	local rig = humanoid.RigType == Enum.HumanoidRigType.R6 and "R6" or "R15"
	local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoid)
	local tracks = {}
	pcall(function()
		for name, ids in pairs({ run = RUN, jump = JUMP }) do
			local anim = Instance.new("Animation")
			anim.AnimationId = ids[rig]
			tracks[name] = animator:LoadAnimation(anim)
			tracks[name].Looped = name == "run"
		end
		tracks.run:Play(0)
	end)
	return { model = model, root = root, hip = hip * scale, height = height * scale, tracks = tracks }
end

-- El noob de bloques, por si no hay avatar: mueve brazos y piernas a mano.
local function prepareNoob(parent, scale)
	local model = Scenery.noob(parent)
	local scaleBy = scale * 0.8
	model:ScaleTo(scaleBy)
	local rest = {}
	for _, p in ipairs(model:GetChildren()) do
		if p:IsA("BasePart") then
			rest[p] = model.WorldPivot:ToObjectSpace(p.CFrame)
		end
	end
	return { model = model, noob = true, rest = rest, hip = 0, height = 5.2 * scaleBy, scale = scaleBy }
end

----------------------------------------------------------------------
-- El conjunto
----------------------------------------------------------------------

function LineLook.new(parent, opts)
	local self = setmetatable({}, LineLook)
	opts = opts or {}
	self.parent = parent
	self.scale = opts.scale or 1
	self.viewport = opts.viewport == true
	self.lineHeight = opts.lineHeight or 2.8 * self.scale
	self.folder = Instance.new("Folder")
	self.folder.Name = "LineLook"
	self.folder.Parent = parent
	self.clock = os.clock()
	self.rng = Random.new()

	local scale = self.scale
	local lineColor = Skins.lineColor(opts.line, opts.theme, 1)

	--[[
		EL PERSONAJE 3D (LineSkins): ES la linea, como "Tu avatar". Va en
		la punta con su propia estela plana y sus huellas, y los tramos de
		la linea no se ven (styleSegment los esconde; siguen existiendo
		para la camara y la logica). Con uno puesto no se arman ni la
		estela, ni el adorno, ni el avatar. Su escala es el ancho de la
		linea.
	]]
	local figure = opts.figure
	if figure and figure.figure then
		-- Más grande que la línea (opts.figureScale, Config.figureScale).
		self.figureWidth = scale * 2.8 * (opts.figureScale or 1)
		self.steady = Skins.FIGURE_STEADY and Skins.FIGURE_STEADY[figure.figure] == true
		local ok, inst = pcall(function()
			return lineSkins().create(figure.figure, {
				parent = self.folder, scale = self.figureWidth,
				decor = not self.viewport and opts.decor ~= false,
				estela = not self.viewport,
			})
		end)
		if ok then
			self.figure = inst
			self.figureId = figure.figure
			-- La huella: un cuadrado tenue en el suelo, del ancho de la LÍNEA,
			-- que dice dónde está el choque aunque el personaje sea grande.
			if not self.viewport and (opts.figureScale or 1) > 1.05 then
				local tint = Color3.new(1, 1, 1)
				pcall(function()
					tint = lineSkins().lineStyle(figure.figure).color
				end)
				local w = scale * 2.8
				local pad = Instance.new("Model")
				pad.Name = "Huella"
				for i, spec in ipairs({ { 0, w / 2, w, 0.16 }, { 0, -w / 2, w, 0.16 }, { w / 2, 0, 0.16, w }, { -w / 2, 0, 0.16, w } }) do
					local bar = piece(pad, Vector3.new(spec[3], 0.06, spec[4]), CFrame.new(spec[1], 0, spec[2]), tint, Enum.Material.Neon)
					bar.Name = "Bar" .. i
					bar.Transparency = 0.35
				end
				local fill = piece(pad, Vector3.new(w, 0.04, w), CFrame.new(), tint, Enum.Material.Neon)
				fill.Name = "Fill"
				fill.Transparency = 0.85
				pad.Parent = self.folder
				self.footprint = pad
				self.footprintParts = {}
				for _, p in ipairs(pad:GetChildren()) do
					self.footprintParts[p] = p.CFrame
				end
			end
			return self
		end
		warn("[LineLook] no se pudo armar el personaje " .. tostring(figure.figure) .. ": " .. tostring(inst))
	end

	-- La estela: QUITADAS del juego el 03/11/2026 (no se veían); todas
	-- están retiradas, así que no se arma ninguna.
	local trail = opts.trail
	if trail and trail.retired then
		trail = nil
	end
	self.fx = trail and trail.fx and Skins.FX[trail.fx] or nil
	self.ribbon = trail and trail.ribbon or nil
	if not self.viewport then
		local holder = Instance.new("Part")
		holder.Name = "LineFx"
		holder.Anchored = true
		holder.CanCollide = false
		holder.CanQuery = false
		holder.CanTouch = false
		holder.Transparency = 1
		holder.Size = Vector3.new(0.4, 0.4, 0.4)
		holder.Parent = self.folder
		self.holder = holder
		if self.fx then
			buildEmitter(holder, self.fx, scale)
		end
		if self.ribbon then
			-- Una cinta plana sobre la linea, que se desvanece detras.
			local width = (self.ribbon.width or 1) * scale
			local top = self.lineHeight / 2 + 0.12 * scale
			local a0 = Instance.new("Attachment")
			a0.Position = Vector3.new(-width / 2, top, 0)
			a0.Parent = holder
			local a1 = Instance.new("Attachment")
			a1.Position = Vector3.new(width / 2, top, 0)
			a1.Parent = holder
			local t = Instance.new("Trail")
			t.Attachment0 = a0
			t.Attachment1 = a1
			t.Color = colorSequence(ribbonColors(self.ribbon))
			t.Transparency = NumberSequence.new(self.ribbon.transparency or 0.15, 1)
			t.Lifetime = self.ribbon.life or 0.4
			t.LightEmission = 0 -- (12/11/2026) sin brillo
			t.MinLength = 0.05
			t.FaceCamera = false
			t.WidthScale = NumberSequence.new(1, 0.35)
			t.Parent = holder
		end
		-- La luz: la de la estela, o la de la linea si brilla.
		-- (12/11/2026) sin luz: la de la estela y la de la línea "que brilla" fuera
		local light = nil
		if light then
			local l = Instance.new("PointLight")
			l.Color = light
			l.Range = 12 * scale
			l.Brightness = 1.4
			l.Parent = holder
		end
	else
		self.sparks = {}
		self.sparkClock = 0
		self.history = {}
		self.ribbonParts = {}
	end

	-- Tu avatar, en lugar de la linea.
	if opts.line and opts.line.avatar then
		local ok, runner = pcall(function()
			return opts.runnerTemplate and prepareRunner(opts.runnerTemplate, self.folder, scale) or nil
		end)
		self.runner = ok and runner or prepareNoob(self.folder, scale / 0.8)
	end

	-- El adorno de la cabeza.
	self.deco, self.decoDef = buildDeco(self.folder, opts.head, lineColor, scale)
	-- Las alas: cada pieza con su sitio de reposo respecto al adorno, para
	-- girarla sobre su bisagra cada frame.
	if self.deco and self.decoDef.blink then
		self.blink = self.deco:FindFirstChild("Blink", true)
	end
	if self.deco and self.decoDef.flap then
		self.wings = {}
		for _, wing in ipairs(self.deco:GetChildren()) do
			if wing:IsA("Model") then
				local side = wing.Name == "LeftWing" and -1 or 1
				for _, p in ipairs(wing:GetChildren()) do
					table.insert(self.wings, { part = p, side = side, rest = p.CFrame })
				end
			end
		end
	end
	-- (18/11/2026) los adornos con animación propia (LineDecosPremium): el
	-- sitio de reposo de cada pieza respecto al adorno, a escala 1 (los
	-- adornos se dibujan y se animan a escala 1)
	if self.deco and self.decoDef.animate then
		self.animRest = {}
		for _, p in ipairs(self.deco:GetDescendants()) do
			if p:IsA("BasePart") then
				local c = p.CFrame
				table.insert(self.animRest, { part = p, rest = c - c.Position + c.Position / scale })
			end
		end
	end
	return self
end

-- Las chispas imitadas de la vista previa: nacen en la punta y se apagan.
function LineLook:stepSparks(pos, dt)
	local fx = self.fx
	local scale = self.scale
	if fx then
		self.sparkClock += dt * math.min(fx.rate, 45)
		while self.sparkClock >= 1 do
			self.sparkClock -= 1
			if #self.sparks < 60 then
				local p = Instance.new("Part")
				p.Anchored = true
				p.CanCollide = false
				p.CastShadow = false
				p.Shape = Enum.PartType.Ball
				p.Material = Enum.Material.SmoothPlastic
				p.Color = fx.rainbow and Skins.RAINBOW[self.rng:NextInteger(1, #Skins.RAINBOW)] or fx.color
				p.Parent = self.folder
				local speed = self.rng:NextNumber(fx.speed[1], fx.speed[2]) * scale
				table.insert(self.sparks, {
					part = p, at = pos, vel = randomDir(self.rng, fx.spread) * speed,
					age = 0, life = self.rng:NextNumber(fx.life[1], fx.life[2]),
				})
			end
		end
	end
	for i = #self.sparks, 1, -1 do
		local s = self.sparks[i]
		s.age += dt
		local k = s.age / s.life
		if k >= 1 then
			s.part:Destroy()
			table.remove(self.sparks, i)
		else
			s.vel += (fx and fx.accel or Vector3.zero) * scale * dt
			s.at += s.vel * dt
			local size = math.max(((fx and fx.size[1] or 0.4) * (1 - k) + (fx and fx.size[2] or 0) * k) * scale * 0.6, 0.05)
			s.part.Size = Vector3.new(size, size, size)
			s.part.CFrame = CFrame.new(s.at)
			s.part.Transparency = math.clamp((fx and fx.fade or 0.1) + k * 0.9, 0, 1)
		end
	end
end

-- La cinta imitada: tramos planos entre las ultimas posiciones de la punta.
function LineLook:stepRibbon(pos, dir)
	local ribbon = self.ribbon
	if not ribbon then
		return
	end
	local now = os.clock()
	local life = ribbon.life or 0.4
	local top = pos + Vector3.new(0, self.lineHeight / 2 + 0.12 * self.scale, 0)
	table.insert(self.history, { at = top, t = now })
	while #self.history > 2 and now - self.history[1].t > life do
		table.remove(self.history, 1)
	end
	local colors = ribbonColors(ribbon)
	local width = (ribbon.width or 1) * self.scale
	local n = #self.history - 1
	for i = 1, math.max(n, #self.ribbonParts) do
		local part = self.ribbonParts[i]
		if i > n then
			if part then
				part.Transparency = 1
			end
		else
			if not part then
				part = Instance.new("Part")
				part.Anchored = true
				part.CanCollide = false
				part.CastShadow = false
				part.Material = Enum.Material.SmoothPlastic
				part.Parent = self.folder
				self.ribbonParts[i] = part
			end
			local a, b = self.history[i], self.history[i + 1]
			local len = (b.at - a.at).Magnitude
			local age = math.clamp((now - a.t) / life, 0, 1)
			if len < 1e-3 then
				part.Transparency = 1
			else
				part.Size = Vector3.new(width * (1 - age * 0.65), 0.05, len + 0.02)
				part.CFrame = CFrame.lookAt((a.at + b.at) / 2, b.at)
				part.Color = colors[math.clamp(math.floor(age * #colors) + 1, 1, #colors)]
				part.Transparency = math.clamp((ribbon.transparency or 0.15) + age, 0, 1)
			end
		end
	end
end

--[[
	Cada frame: pos es el centro de la punta de la linea, dir hacia donde va
	y air si va volando (el avatar salta en vez de correr).
]]
function LineLook:update(pos, dir, air)
	local now = os.clock()
	local dt = math.clamp(now - (self.last or now), 0, 0.1)
	self.last = now
	dir = (dir and dir.Magnitude > 0.01) and Vector3.new(dir.X, 0, dir.Z).Unit or Vector3.new(1, 0, 0)
	local facing = CFrame.lookAt(pos, pos + dir)
	local scale = self.scale
	local top = pos + Vector3.new(0, self.lineHeight / 2, 0)

	-- El personaje 3D: apoyado en el suelo que pisa la linea (su centro a
	-- medio ancho propio por encima). Los "quietos" miran siempre igual.
	if self.figure then
		local width = self.figureWidth or scale * 2.8
		local floor = pos.Y - self.lineHeight / 2
		local center = Vector3.new(pos.X, floor + width / 2, pos.Z)
		local look = dir
		if self.steady then
			self.steadyDir = self.steadyDir or dir
			look = self.steadyDir
		end
		self.lastCF = CFrame.lookAt(center, center + look)
		self.figure:update(dt, self.lastCF, { direction = look, airborne = air == true, speed = self.showcaseSpeed })
		if self.footprint then
			local base = CFrame.lookAt(Vector3.new(pos.X, floor + 0.05, pos.Z), Vector3.new(pos.X, floor + 0.05, pos.Z) + dir)
			local parts = {}
			local cfs = {}
			for p, rel in pairs(self.footprintParts) do
				table.insert(parts, p)
				table.insert(cfs, base * rel)
			end
			if self.parent and self.parent:IsDescendantOf(workspace) then
				workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
			else
				for i, p in ipairs(parts) do
					p.CFrame = cfs[i]
				end
			end
		end
		return
	end

	if self.holder then
		self.holder.CFrame = facing
	elseif self.viewport then
		self:stepSparks(pos, dt)
		self:stepRibbon(pos, dir)
	end

	-- El avatar: en lugar de la linea, con los pies en el suelo que pisa
	-- la linea, mirando hacia donde va.
	local runner = self.runner
	if runner then
		top = pos - Vector3.new(0, self.lineHeight / 2, 0)
		if runner.noob then
			local t = now * 10
			local base = CFrame.lookAt(top, top + dir)
			runner.model:PivotTo(base)
			for part, rest in pairs(runner.rest) do
				local swing = 0
				if part.Name == "LeftLeg" or part.Name == "RightArm" then
					swing = math.sin(t) * 0.7
				elseif part.Name == "RightLeg" or part.Name == "LeftArm" then
					swing = -math.sin(t) * 0.7
				end
				if air then
					swing = part.Name:find("Arm") and math.rad(150) or math.rad(20)
				end
				local pivotY = (part.Name:find("Leg") and 2 or 4) * runner.scale
				part.CFrame = base * CFrame.new(rest.Position.X, pivotY, 0) * CFrame.Angles(swing, 0, 0)
					* CFrame.new(0, rest.Position.Y - pivotY, rest.Position.Z) * rest.Rotation
			end
		else
			runner.model:PivotTo(CFrame.lookAt(top + Vector3.new(0, runner.hip, 0), top + Vector3.new(0, runner.hip, 0) + dir))
			local tracks = runner.tracks
			if tracks.run and tracks.jump then
				if air and not runner.jumping then
					runner.jumping = true
					tracks.run:Stop(0.1)
					tracks.jump:Play(0.1)
				elseif not air and runner.jumping then
					runner.jumping = false
					tracks.jump:Stop(0.1)
					tracks.run:Play(0.1)
				end
			end
		end
	end

	-- El adorno.
	local deco, def = self.deco, self.decoDef
	if deco and def then
		local t = now - self.clock
		local above = runner and (runner.hip + runner.height * 0.55) or 0
		local cf
		if def.float or runner then
			local bob = math.sin(t * 3) * 0.15 * scale
			cf = CFrame.new(top + Vector3.new(0, above + 1.9 * scale + bob, 0))
			if def.sway then
				cf *= CFrame.Angles(0, 0, math.sin(t * 4) * 0.35)
			end
			cf *= CFrame.Angles(0, t * (def.spin or 0) + (def.spin == 0 and math.atan2(-dir.X, -dir.Z) or 0), 0)
		else
			-- Puesto en la cabeza: va pegado y mira hacia donde va.
			cf = CFrame.lookAt(pos + Vector3.new(0, (def.offset or 0) * scale, 0), pos + Vector3.new(0, (def.offset or 0) * scale, 0) + dir)
			if def.spin and def.spin > 0 then
				cf *= CFrame.Angles(0, t * def.spin, 0)
			end
		end
		deco:PivotTo(cf)
		if self.blink then
			self.blink.Transparency = (t % 1.2 < 0.7) and 0 or 0.75
		end
		if self.animRest then
			local ok, moved = pcall(def.animate, self.animRest, t)
			if ok and moved then
				for part, rel in pairs(moved) do
					part.CFrame = cf * (rel - rel.Position + rel.Position * scale)
				end
			end
		end
		if self.wings then
			local flap = math.sin(t * 8) * 0.5
			for _, w in ipairs(self.wings) do
				local hinge = CFrame.new(w.side * 1.45 * scale, 0.9 * scale, 0.5 * scale)
				w.part.CFrame = cf * hinge * CFrame.Angles(0, 0, w.side * flap) * hinge:Inverse() * w.rest
			end
		end
	end
end

--[[
	Con un personaje 3D no hay linea: el personaje ES la linea (03/11/2026,
	"la skin es la linea, como con la skin del personaje"). Los tramos y el
	cubo que vuela en los saltos existen pero no se ven; lo que queda
	detras es la estela plana del personaje y sus huellas.
]]
function LineLook:styleSegment(part)
	if self.figure then
		part.Transparency = 1
	end
end

-- Al chocar o caer: el personaje estalla. Al seguir (checkpoint): vuelve.
function LineLook:die()
	if self.figure then
		pcall(self.figure.die, self.figure)
		--[[
			El juego deja de mover la punta al morir, pero los pedazos del
			personaje tienen que seguir volando: aqui se siguen animando un
			rato por su cuenta (hasta que se rehaga la escena o pasen 3 s).
		]]
		if self.deathConn then
			self.deathConn:Disconnect()
		end
		local started = os.clock()
		local last = started
		local ok, conn = pcall(function()
			return game:GetService("RunService").Heartbeat:Connect(function()
			local now = os.clock()
			if not self.figure or now - started > 3 then
				if self.deathConn then
					self.deathConn:Disconnect()
					self.deathConn = nil
				end
				return
			end
			pcall(self.figure.update, self.figure, math.min(now - last, 0.1), self.lastCF or CFrame.new())
			last = now
			end)
		end)
		self.deathConn = ok and conn or nil
	end
end
function LineLook:revive()
	if self.deathConn then
		self.deathConn:Disconnect()
		self.deathConn = nil
	end
	if self.figure then
		pcall(self.figure.revive, self.figure)
	end
end

-- Al girar la linea (el personaje reacciona: se inclina, escupe fuego...).
function LineLook:turned(sign)
	if self.figure then
		pcall(self.figure.notifyTurn, self.figure, sign)
	end
end

function LineLook:destroy()
	if self.deathConn then
		self.deathConn:Disconnect()
		self.deathConn = nil
	end
	if self.figure then
		pcall(self.figure.destroy, self.figure)
		self.figure = nil
	end
	if self.folder then
		self.folder:Destroy()
		self.folder = nil
	end
	self.sparks = {}
end

--[[
	El avatar del jugador para correr. Lo arma el servidor al entrar (ver
	LobbyService) en DancingLine.Runners, con el UserId de nombre. Puede
	tardar un poco o no estar (Studio sin acceso a la API): entonces nil, y
	LineLook pone el noob de bloques.
]]
function LineLook.runnerTemplate(userId, wait)
	local folder = Modules:FindFirstChild("Runners") or (wait and Modules:WaitForChild("Runners", wait))
	if not folder then
		return nil
	end
	local name = tostring(userId or (Players.LocalPlayer and Players.LocalPlayer.UserId))
	return folder:FindFirstChild(name) or (wait and folder:WaitForChild(name, wait)) or nil
end

return LineLook
