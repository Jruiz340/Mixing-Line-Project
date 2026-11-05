--[[
	Catalog
	El catalogo de piezas (categorias, estructuras parametricas, prefabs),
	los materiales, los pasos de rejilla y las animaciones de Stage con su
	nombre para la gente. Datos y constructores: no toca el estado.

	Parte del editor (ver Editor/init.luau).
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Scenery = require(Modules:WaitForChild("Scenery"))
local Config = require(Modules:WaitForChild("Config"))

local Catalog = {}

----------------------------------------------------------------------
-- Catalogo de piezas basicas (E2). Cada pieza: forma, tamano por defecto
-- y como se apoya (la base queda sobre la capa).
----------------------------------------------------------------------

--[[
	Una pieza es: una parte (shape + size), o un constructor de varias
	partes (build(model, at, rng, theme), con los mismos constructores que
	siembran el paisaje de los niveles), o un prefab (un Model guardado en
	ReplicatedStorage.Prefabs desde Studio). Las de varias partes se
	colocan como un Model, que se mueve y se anima entero.
]]

local function themed(worldId)
	return Config.themes[worldId]
end

-- Nube estatica: tres bloques blancos que emiten un poco.
local function cloud(model, at, rng)
	local white = Color3.fromRGB(226, 234, 240)
	local w = rng:NextNumber(10, 16)
	Scenery.block(model, at + Vector3.new(0, 6, 0), Vector3.new(w, 3.6, w * 0.55), white, 0, Enum.Material.Neon).CastShadow = false
	Scenery.block(model, at + Vector3.new(w * 0.28, 7.8, 0.4), Vector3.new(w * 0.5, 3.4, w * 0.42), white, 0, Enum.Material.Neon).CastShadow = false
	Scenery.block(model, at + Vector3.new(-w * 0.25, 7.3, -0.3), Vector3.new(w * 0.42, 3, w * 0.38), white, 0, Enum.Material.Neon).CastShadow = false
end

local function pyramid(model, at, rng, theme)
	local s = rng:NextNumber(8, 12)
	local color = Scenery.tint(theme.ground, -0.1)
	for _, k in ipairs({ -1, 1 }) do
		local wedge = Instance.new("WedgePart")
		wedge.Anchored = true
		wedge.CanCollide = false
		wedge.Material = Enum.Material.SmoothPlastic
		wedge.Color = color
		wedge.Size = Vector3.new(s, s * 0.8, s / 2)
		wedge.CFrame = CFrame.new(at + Vector3.new(0, s * 0.4, k * s / 4)) * CFrame.Angles(0, k == 1 and math.pi or 0, 0)
		wedge.Parent = model
	end
end

-- Estructuras: parametrizadas para no armarlas bloque a bloque.
local function stairs(model, at, _, theme)
	for i = 0, 5 do
		Scenery.block(model, at + Vector3.new(i * 2, 0.5 + i * 1, 0), Vector3.new(2, 1 + i * 2, 4), theme.path)
	end
end

local function arch(model, at, _, theme)
	Scenery.block(model, at + Vector3.new(-4, 5, 0), Vector3.new(2, 10, 2), theme.trail)
	Scenery.block(model, at + Vector3.new(4, 5, 0), Vector3.new(2, 10, 2), theme.trail)
	Scenery.block(model, at + Vector3.new(0, 10.5, 0), Vector3.new(10, 1.5, 2), theme.trail)
end

local function bridge(model, at, _, theme)
	local deck = Scenery.block(model, at + Vector3.new(0, 0.5, 0), Vector3.new(14, 1, 6), theme.path)
	deck:SetAttribute("Floor", true)
	Scenery.block(model, at + Vector3.new(0, 1.6, 3.2), Vector3.new(14, 1.2, 0.4), theme.edge)
	Scenery.block(model, at + Vector3.new(0, 1.6, -3.2), Vector3.new(14, 1.2, 0.4), theme.edge)
end

local function tunnel(model, at, _, theme)
	Scenery.block(model, at + Vector3.new(0, 4, 4.5), Vector3.new(10, 8, 1), theme.edge)
	Scenery.block(model, at + Vector3.new(0, 4, -4.5), Vector3.new(10, 8, 1), theme.edge)
	Scenery.block(model, at + Vector3.new(0, 8.5, 0), Vector3.new(10, 1, 10), theme.edge)
end

--[[
	EL FINAL DEL NIVEL, como en el original: la linea se mete por un tunel
	largo, como si la montana se abriera. Es decorado: el nivel se acaba
	donde pongas la META (dentro del tunel, por ejemplo). Nada se pone solo.

	Mira hacia +X; con R se gira a donde haga falta. Trae su propio suelo
	marcado "Suelo", para que la linea lo pueda recorrer.

	El truco de la profundidad no son 300 piezas: cada tramo del tunel es un
	poco mas oscuro que el anterior, asi que el fondo se pierde solo. Y para
	que al entrar se apague la luz (lo que en el original hace que parezca
	que te tragan), se pone una "Clave de cielo" en el segundo en que la
	linea entra: no hace falta nada nuevo, las piezas ya se combinan.
]]
local TUNNEL_LENGTH = 84
local TUNNEL_SECTIONS = 7

local function finalTunnel(model, at, _, theme)
	local width = Config.pathWidth + 6
	local height = 13
	local rock = Scenery.tint(theme.ground, -0.12)
	local deep = Scenery.tint(theme.edge, -0.1)
	local step = TUNNEL_LENGTH / TUNNEL_SECTIONS

	--[[
		El suelo del tunel. Va 0.75 por debajo de la capa para no quedar a
		la misma altura que otro suelo puesto a ras: dos caras iguales a la
		misma altura parpadean. Su cara de arriba queda justo en la capa,
		que es donde la pisa la linea.
	]]
	local floor = Scenery.block(model, at + Vector3.new(TUNNEL_LENGTH / 2, -0.75, 0),
		Vector3.new(TUNNEL_LENGTH, 1.5, width), theme.path)
	floor:SetAttribute("Floor", true)

	for i = 0, TUNNEL_SECTIONS - 1 do
		local k = i / math.max(TUNNEL_SECTIONS - 1, 1)
		local tone = rock:Lerp(deep, k)
		local mid = at + Vector3.new(step * (i + 0.5), 0, 0)
		for _, side in ipairs({ -1, 1 }) do
			Scenery.block(model, mid + Vector3.new(0, height / 2, side * (width / 2 + 1)),
				Vector3.new(step, height, 2), tone)
		end
		Scenery.block(model, mid + Vector3.new(0, height + 0.75, 0),
			Vector3.new(step, 1.5, width + 4), tone)
		-- Un nervio cada dos tramos: los anillos del tubo del original.
		if i % 2 == 1 then
			local rib = Scenery.tint(tone, -0.06)
			for _, side in ipairs({ -1, 1 }) do
				Scenery.block(model, mid + Vector3.new(0, height / 2, side * (width / 2 + 2.2)),
					Vector3.new(1.4, height + 1, 1.2), rib)
			end
			Scenery.block(model, mid + Vector3.new(0, height + 1.6, 0),
				Vector3.new(1.4, 1.2, width + 6), rib)
		end
	end
	-- La boca: el marco de piedra por el que entra, un poco mas grueso.
	local frame = Scenery.tint(theme.ground, -0.04)
	for _, side in ipairs({ -1, 1 }) do
		Scenery.block(model, at + Vector3.new(1, height / 2 + 1, side * (width / 2 + 3)),
			Vector3.new(4, height + 4, 4), frame)
	end
	Scenery.block(model, at + Vector3.new(1, height + 3, 0),
		Vector3.new(4, 4, width + 10), frame)
end

--[[
	La montana abriendose: la pared de roca con el hueco. Se pone pegada a
	la boca del tunel cuando se quiere que parezca que el tunel entra en
	algo, y no un tubo en el aire.
]]
local function mountainMouth(model, at, rng, theme)
	local width = Config.pathWidth + 12
	local height = 15
	local rock = Scenery.tint(theme.ground, -0.08)
	local span = rng:NextNumber(46, 60)
	local tall = rng:NextNumber(34, 46)
	-- Los dos costados y el dintel; el hueco queda en medio.
	for _, side in ipairs({ -1, 1 }) do
		local w = (span - width) / 2
		Scenery.block(model, at + Vector3.new(0, tall / 2, side * (width + w) / 2),
			Vector3.new(7, tall, w), rock)
	end
	Scenery.block(model, at + Vector3.new(0, (tall + height) / 2, 0),
		Vector3.new(7, tall - height, width), rock)
	-- Dos cunas arriba para que la pared no acabe en un corte recto.
	for _, side in ipairs({ -1, 1 }) do
		local wedge = Instance.new("WedgePart")
		wedge.Anchored = true
		wedge.CanCollide = false
		wedge.CastShadow = false
		wedge.Material = Enum.Material.Slate
		wedge.Color = Scenery.tint(rock, -0.04)
		wedge.Size = Vector3.new(7, rng:NextNumber(8, 16), span / 2)
		wedge.CFrame = CFrame.new(at + Vector3.new(0, tall + wedge.Size.Y / 2, side * span / 4))
			* CFrame.Angles(0, side == 1 and math.pi or 0, 0)
		wedge.Parent = model
	end
end

local function column(model, at, _, theme)
	local p = Scenery.block(model, at + Vector3.new(0, 6, 0), Vector3.new(12, 3, 3), theme.path)
	p.Shape = Enum.PartType.Cylinder
	p.CFrame = CFrame.new(at + Vector3.new(0, 6, 0)) * CFrame.Angles(0, 0, math.rad(90))
	Scenery.block(model, at + Vector3.new(0, 0.4, 0), Vector3.new(4, 0.8, 4), theme.pathAlt)
	Scenery.block(model, at + Vector3.new(0, 12.4, 0), Vector3.new(4, 0.8, 4), theme.pathAlt)
end

----------------------------------------------------------------------
-- PRIMITIVOS (10/10/2026), como los de Theme Park Tycoon 2: muchas
-- variantes de las formas básicas (cubo, cuña, cuña de esquina,
-- cilindro, esfera) en tamaños, orientaciones e inclinaciones listas, y
-- formas compuestas (pirámide, tejado, prismas de 6 y 8 caras, tubos en
-- T y en X, codos, aros, arcos y curvas) hechas juntando básicas. Todo se
-- pinta con el color y el material elegidos, y se guarda como cualquier
-- otra pieza (las compuestas, como grupo).
--
-- Un primitivo simple puede traer `rot` = { x, y, z } en grados: su giro
-- propio (un cilindro de pie, un disco tumbado, una viga inclinada). Se
-- aplica DESPUÉS del giro con Q/E, así que la inclinación gira con él.
--
-- Medido en Studio: la cuña (WedgePart) sube hacia +Z (alta atrás, baja
-- delante), y la cuña de esquina (CornerWedgePart) tiene la punta en la
-- esquina (+X, -Z). El cilindro va a lo largo de X.
----------------------------------------------------------------------

-- La parte de Roblox de cada forma.
local function newPart(shape)
	local part
	if shape == "Wedge" then
		part = Instance.new("WedgePart")
	elseif shape == "CornerWedge" then
		part = Instance.new("CornerWedgePart")
	else
		part = Instance.new("Part")
		part.Shape = Enum.PartType[shape or "Block"] or Enum.PartType.Block
	end
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	return part
end

-- El giro propio de una pieza (rot en grados), o ninguno.
local function pieceRot(piece)
	local r = piece and piece.rot
	if not r then
		return CFrame.new()
	end
	return CFrame.Angles(math.rad(r[1] or 0), math.rad(r[2] or 0), math.rad(r[3] or 0))
end

-- La caja que ocupa una pieza ya girada (sin el giro de Q/E): para
-- apoyarla en la capa y para la huella del cursor.
local function footprint(piece)
	local s = piece.size
	if not piece.rot then
		return s
	end
	local r = pieceRot(piece)
	local x, y, z = r.XVector, r.YVector, r.ZVector
	return Vector3.new(
		math.abs(x.X) * s.X + math.abs(y.X) * s.Y + math.abs(z.X) * s.Z,
		math.abs(x.Y) * s.X + math.abs(y.Y) * s.Y + math.abs(z.Y) * s.Z,
		math.abs(x.Z) * s.X + math.abs(y.Z) * s.Y + math.abs(z.Z) * s.Z
	)
end

-- Las piezas compuestas salen en gris claro; al colocarlas se pintan con
-- el color y el material elegidos (paint = true, ver Actions).
local PRIM_GREY = Color3.fromRGB(230, 232, 240)
local function prim(model, shape, size, cf)
	local part = newPart(shape)
	part.Anchored = true
	part.CanCollide = false
	part.Material = Enum.Material.SmoothPlastic
	part.Color = PRIM_GREY
	part.Size = size
	part.CFrame = cf
	part.Parent = model
	return part
end

-- Pirámide de base cuadrada: cuatro cuñas de esquina con la punta al centro.
local function pyramidOf(side, height)
	return function(model, at)
		local q = side / 4
		-- Cuadrante -> giro para que la punta (+X, -Z) mire al centro.
		for _, c in ipairs({ { -1, 1, 0 }, { 1, 1, 90 }, { 1, -1, 180 }, { -1, -1, 270 } }) do
			prim(model, "CornerWedge", Vector3.new(side / 2, height, side / 2),
				CFrame.new(at + Vector3.new(c[1] * q, height / 2, c[2] * q)) * CFrame.Angles(0, math.rad(c[3]), 0))
		end
	end
end

-- Tejado a dos aguas (un prisma triangular): dos cuñas espalda con espalda.
local function roofOf(length, height, depth)
	return function(model, at)
		local half = depth / 2
		prim(model, "Wedge", Vector3.new(length, height, half), CFrame.new(at + Vector3.new(0, height / 2, -half / 2)))
		prim(model, "Wedge", Vector3.new(length, height, half),
			CFrame.new(at + Vector3.new(0, height / 2, half / 2)) * CFrame.Angles(0, math.pi, 0))
	end
end

--[[
	Prismas de N caras con bloques: un hexágono regular de lado a es la
	union de tres rectangulos a x a·√3 girados 0, 60 y 120 grados (cada
	esquina de cada rectangulo es un vertice del hexagono); un octogono
	de ancho W, la de cuatro rectangulos W x W(√2-1) girados de 45 en 45.
]]
local function hexPrismOf(side, height)
	return function(model, at)
		for k = 0, 2 do
			prim(model, "Block", Vector3.new(side, height, side * math.sqrt(3)),
				CFrame.new(at + Vector3.new(0, height / 2, 0)) * CFrame.Angles(0, math.rad(60 * k), 0))
		end
	end
end
local function octPrismOf(width, height)
	return function(model, at)
		local s = width * (math.sqrt(2) - 1)
		for k = 0, 3 do
			prim(model, "Block", Vector3.new(width, height, s),
				CFrame.new(at + Vector3.new(0, height / 2, 0)) * CFrame.Angles(0, math.rad(45 * k), 0))
		end
	end
end

-- Tubos: un cilindro a lo largo de X, de Z o de pie, por su centro.
local AXIS = {
	x = CFrame.new(),
	z = CFrame.Angles(0, math.pi / 2, 0),
	y = CFrame.Angles(0, 0, math.pi / 2),
}
local function tube(model, center, axis, length, d)
	return prim(model, "Cylinder", Vector3.new(length, d, d), CFrame.new(center) * AXIS[axis])
end

local function tubeT(model, at)
	tube(model, at + Vector3.new(0, 1, 0), "x", 12, 2)
	tube(model, at + Vector3.new(0, 1, 3), "z", 6, 2)
end
local function tubeX(model, at)
	tube(model, at + Vector3.new(0, 1, 0), "x", 12, 2)
	tube(model, at + Vector3.new(0, 1, 0), "z", 12, 2)
end
local function tubeL(model, at)
	tube(model, at + Vector3.new(3, 1, 0), "x", 6, 2)
	tube(model, at + Vector3.new(0, 1, 3), "z", 6, 2)
	prim(model, "Ball", Vector3.new(2, 2, 2), CFrame.new(at + Vector3.new(0, 1, 0)))
end
local function tubeCorner(model, at)
	tube(model, at + Vector3.new(3, 1, 0), "x", 6, 2)
	tube(model, at + Vector3.new(0, 1, 3), "z", 6, 2)
	tube(model, at + Vector3.new(0, 4, 0), "y", 6, 2)
	prim(model, "Ball", Vector3.new(2, 2, 2), CFrame.new(at + Vector3.new(0, 1, 0)))
end
local function tube6(model, at)
	tube(model, at + Vector3.new(0, 6, 0), "x", 12, 2)
	tube(model, at + Vector3.new(0, 6, 0), "z", 12, 2)
	tube(model, at + Vector3.new(0, 6, 0), "y", 12, 2)
	prim(model, "Ball", Vector3.new(2.6, 2.6, 2.6), CFrame.new(at + Vector3.new(0, 6, 0)))
end

--[[
	Curvas: tramos rectos a lo largo de un arco, con una bola en cada
	union para que no se vean grietas. `from`/`to` en grados.
	  plano "xz": tumbada en el suelo (un aro, una curva de tubo)
	  plano "xy": de pie (un aro por el que pasar)
]]
local function arcOf(radius, d, from, to, segments, plane, joints)
	return function(model, at)
		local a0, a1 = math.rad(from), math.rad(to)
		local stepA = (a1 - a0) / segments
		local chord = 2 * radius * math.sin(math.abs(stepA) / 2)
		-- De pie: el aro entero se apoya por abajo; medio aro, por sus puntas.
		local lift = (plane == "xy" and math.abs(to - from) >= 359.9) and (radius + d / 2) or d / 2
		local function point(a)
			if plane == "xy" then
				return at + Vector3.new(radius * math.cos(a), lift + radius * math.sin(a), 0)
			end
			return at + Vector3.new(radius * math.cos(a), lift, radius * math.sin(a))
		end
		for i = 0, segments - 1 do
			local a = a0 + stepA * (i + 0.5)
			local mid = (point(a0 + stepA * i) + point(a0 + stepA * (i + 1))) / 2
			local turn = plane == "xy" and CFrame.Angles(0, 0, a + math.pi / 2) or CFrame.Angles(0, -(a + math.pi / 2), 0)
			prim(model, "Cylinder", Vector3.new(chord + 0.05, d, d), CFrame.new(mid) * turn)
		end
		if joints then
			for i = 0, segments do
				local full = math.abs(to - from) >= 359.9
				if not (full and i == segments) then
					prim(model, "Ball", Vector3.new(d, d, d), CFrame.new(point(a0 + stepA * i)))
				end
			end
		end
	end
end

-- Arco de piedra: bloques a lo largo de medio círculo, de pie.
local function stoneArchOf(radius, thick, depth, segments)
	return function(model, at)
		local stepA = math.pi / segments
		local chord = 2 * radius * math.sin(stepA / 2) + 0.15
		for i = 0, segments - 1 do
			local a = stepA * (i + 0.5)
			local mid = at + Vector3.new(radius * math.cos(a), radius * math.sin(a), 0)
			prim(model, "Block", Vector3.new(chord, thick, depth), CFrame.new(mid) * CFrame.Angles(0, 0, a + math.pi / 2))
		end
	end
end

-- Curva de suelo o de muro: un cuarto de anillo de bloques.
local function curveOf(radius, width, height, segments)
	return function(model, at)
		local stepA = (math.pi / 2) / segments
		local chord = 2 * (radius + width / 2) * math.sin(stepA / 2) + 0.1
		for i = 0, segments - 1 do
			local a = stepA * (i + 0.5)
			local mid = at + Vector3.new(radius * math.cos(a), height / 2, radius * math.sin(a))
			prim(model, "Block", Vector3.new(chord, height, width), CFrame.new(mid) * CFrame.Angles(0, -(a + math.pi / 2), 0))
		end
	end
end

local V = Vector3.new
-- Un primitivo simple: forma, tamaño y, si hace falta, su giro propio.
local function P(id, label, shape, size, rot)
	return { id = id, label = label, shape = shape, size = size, rot = rot, prim = true }
end
-- Un primitivo compuesto (se pinta del color elegido al colocarlo).
local function B(id, label, size, build)
	return { id = id, label = label, size = size, build = build, paint = true, prim = true }
end
local UP = { 0, 0, 90 } -- de pie (los cilindros van a lo largo de X)

local PRIMITIVE_CATEGORIES = {
	{ id = "primCubos", label = "Cubos", items = {
		P("pCube2", "Cubo 2", "Block", V(2, 2, 2)),
		P("pCube4", "Cubo 4", "Block", V(4, 4, 4)),
		P("pCube8", "Cubo 8", "Block", V(8, 8, 8)),
		P("pBlockLong", "Bloque largo", "Block", V(4, 4, 12)),
		P("pTile", "Baldosa", "Block", V(2, 0.4, 2)),
		P("pPlate", "Placa", "Block", V(4, 0.4, 4)),
		P("pSlabBig", "Losa grande", "Block", V(8, 1, 8)),
		P("pStep", "Escalón", "Block", V(4, 1, 2)),
		P("pWallLow", "Muro bajo", "Block", V(8, 3, 1)),
		P("pWallTall", "Muro alto", "Block", V(4, 12, 1)),
		P("pWallLong", "Muro largo", "Block", V(16, 4, 1)),
		P("pPanel", "Panel fino", "Block", V(8, 8, 0.4)),
		P("pBeam", "Viga", "Block", V(12, 1, 1)),
		P("pBeamThick", "Viga gruesa", "Block", V(12, 2, 2)),
		P("pBar", "Barra", "Block", V(8, 0.5, 0.5)),
		P("pPost", "Poste", "Block", V(1, 8, 1)),
		P("pPostThin", "Poste fino", "Block", V(0.5, 10, 0.5)),
		P("pPillarBig", "Pilar grueso", "Block", V(4, 16, 4)),
	} },
	{ id = "primCunas", label = "Cuñas", items = {
		P("pRamp", "Rampa", "Wedge", V(4, 4, 6)),
		P("pRampSoft", "Rampa suave", "Wedge", V(4, 2, 10)),
		P("pRampSteep", "Rampa empinada", "Wedge", V(4, 8, 3)),
		P("pRampWide", "Rampa ancha", "Wedge", V(12, 4, 8)),
		P("pWedgeSmall", "Cuña pequeña", "Wedge", V(2, 2, 2)),
		P("pWedgeFlat", "Cuña plana", "Wedge", V(4, 1, 4)),
		P("pWedgeLong", "Cuña larga", "Wedge", V(2, 2, 12)),
		P("pWedgePanel", "Triángulo de pared", "Wedge", V(0.6, 8, 8)),
		P("pRampUnder", "Rampa del revés", "Wedge", V(4, 4, 6), { 0, 0, 180 }),
		P("pCorner", "Cuña de esquina", "CornerWedge", V(4, 4, 4)),
		P("pCornerFlat", "Esquina plana", "CornerWedge", V(4, 1, 4)),
		P("pCornerTall", "Esquina alta", "CornerWedge", V(2, 8, 2)),
		B("pRoof", "Tejado", V(8, 4, 8), roofOf(8, 4, 8)),
		B("pRoofLong", "Tejado largo", V(16, 4, 8), roofOf(16, 4, 8)),
		B("pRoofSteep", "Tejado empinado", V(6, 6, 6), roofOf(6, 6, 6)),
		B("pPyramid", "Pirámide", V(8, 8, 8), pyramidOf(8, 8)),
		B("pPyramidLow", "Pirámide baja", V(12, 4, 12), pyramidOf(12, 4)),
		B("pSpire", "Aguja", V(2, 10, 2), pyramidOf(2, 10)),
	} },
	{ id = "primRedondos", label = "Redondos", items = {
		P("pBall2", "Esfera 2", "Ball", V(2, 2, 2)),
		P("pBall4", "Esfera 4", "Ball", V(4, 4, 4)),
		P("pBall8", "Esfera 8", "Ball", V(8, 8, 8)),
		P("pBall16", "Esfera gigante", "Ball", V(16, 16, 16)),
		P("pCylUp", "Cilindro", "Cylinder", V(4, 4, 4), UP),
		P("pColumnRound", "Columna redonda", "Cylinder", V(12, 3, 3), UP),
		P("pPoleRound", "Poste redondo", "Cylinder", V(10, 1, 1), UP),
		P("pRod", "Varilla", "Cylinder", V(10, 0.4, 0.4), UP),
		P("pDisc", "Disco", "Cylinder", V(0.6, 6, 6), UP),
		P("pRoundPlatform", "Plataforma redonda", "Cylinder", V(1, 14, 14), UP),
		P("pCoin", "Moneda", "Cylinder", V(0.4, 2, 2)),
		P("pWheel", "Rueda", "Cylinder", V(1.5, 6, 6)),
		P("pTube", "Tubo", "Cylinder", V(12, 2, 2)),
		P("pTubeThick", "Tubo grueso", "Cylinder", V(12, 4, 4)),
		B("pHex", "Prisma hexagonal", V(8, 4, 7), hexPrismOf(4, 4)),
		B("pHexSlab", "Losa hexagonal", V(12, 1, 10.4), hexPrismOf(6, 1)),
		B("pOct", "Prisma octogonal", V(6, 6, 6), octPrismOf(6, 6)),
		B("pOctColumn", "Columna octogonal", V(4, 14, 4), octPrismOf(4, 14)),
	} },
	{ id = "primUniones", label = "Tubos y curvas", items = {
		B("pTubeT", "Tubo en T", V(12, 2, 8), tubeT),
		B("pTubeX", "Tubo en X", V(12, 2, 12), tubeX),
		B("pTubeL", "Codo", V(7, 2, 7), tubeL),
		B("pTubeCorner", "Esquina de 3", V(7, 7, 7), tubeCorner),
		B("pTube6", "Cruce de 6", V(12, 12, 12), tube6),
		B("pRing", "Aro tumbado", V(14, 1.4, 14), arcOf(6, 1.4, 0, 360, 16, "xz", true)),
		B("pHoop", "Aro de pie", V(14, 14, 1.4), arcOf(6, 1.4, 0, 360, 16, "xy", true)),
		B("pQuarterTube", "Curva de tubo", V(8, 2, 8), arcOf(6, 2, 0, 90, 6, "xz", true)),
		B("pHalfHoop", "Medio aro", V(14, 8, 1.4), arcOf(6, 1.4, 0, 180, 8, "xy", true)),
		B("pStoneArch", "Arco redondo", V(14, 8, 2), stoneArchOf(6, 1.2, 2, 10)),
		B("pCurveFloor", "Curva de suelo", V(12, 1, 12), curveOf(8, 6, 1, 8)),
		B("pCurveWall", "Curva de muro", V(10, 6, 10), curveOf(9, 1, 6, 8)),
	} },
	{ id = "primInclinados", label = "Inclinados", items = {
		P("pSlantBeam30", "Viga a 30°", "Block", V(1, 1, 12), { 30, 0, 0 }),
		P("pSlantBeam45", "Viga a 45°", "Block", V(1, 1, 12), { 45, 0, 0 }),
		P("pSlantPost", "Poste inclinado", "Block", V(1, 10, 1), { 0, 0, 20 }),
		P("pSlantSlab", "Losa inclinada", "Block", V(4, 1, 8), { 15, 0, 0 }),
		P("pSlantPlate", "Placa a 30°", "Block", V(8, 0.4, 8), { 30, 0, 0 }),
		P("pSlantWall", "Muro inclinado", "Block", V(8, 6, 1), { 20, 0, 0 }),
		P("pCubeEdge", "Cubo de canto", "Block", V(4, 4, 4), { 0, 0, 45 }),
		-- La diagonal del cubo, de pie: Z 45° y luego X -35.26° (atan 1/√2).
		P("pCubeTip", "Cubo de punta", "Block", V(4, 4, 4), { -35.26, 0, 45 }),
		P("pSlantCyl", "Cilindro inclinado", "Cylinder", V(12, 2, 2), { 0, 0, 45 }),
		P("pSlantRod", "Varilla inclinada", "Cylinder", V(10, 0.5, 0.5), { 0, 0, 60 }),
		P("pTiltDisc", "Disco inclinado", "Cylinder", V(0.6, 6, 6), { 0, 0, 60 }),
		P("pSlantRamp", "Rampa ladeada", "Wedge", V(4, 4, 6), { 0, 0, 20 }),
	} },
}

local CATEGORIES = {
	{ id = "basicos", label = "Básicos", items = {
		{ id = "block", label = "Bloque", shape = "Block", size = Vector3.new(4, 4, 4) },
		{ id = "slab", label = "Losa", shape = "Block", size = Vector3.new(4, 1, 4) },
		{ id = "wall", label = "Muro", shape = "Block", size = Vector3.new(8, 6, 1) },
		{ id = "pillar", label = "Pilar", shape = "Block", size = Vector3.new(2, 10, 2) },
		{ id = "wedge", label = "Rampa", shape = "Wedge", size = Vector3.new(4, 4, 6) },
		{ id = "cylinder", label = "Cilindro", shape = "Cylinder", size = Vector3.new(4, 4, 4) },
		{ id = "ball", label = "Esfera", shape = "Ball", size = Vector3.new(4, 4, 4) },
		{ id = "floor", label = "Suelo (se pisa)", shape = "Block", size = Vector3.new(6, 1, 6), floor = true },
		{ id = "spike", label = "Pincho (mata)", shape = "Wedge", size = Vector3.new(2, 3, 2), solid = true },
		{ id = "gem", label = "Gema", shape = "Block", size = Vector3.new(1.5, 1.5, 1.5), material = "Neon", tilt = true },
	} },
	{ id = "estructuras", label = "Estructuras", items = {
		{ id = "stairs", label = "Escalera", build = stairs, size = Vector3.new(12, 12, 4) },
		{ id = "arch", label = "Arco", build = arch, size = Vector3.new(10, 11, 2) },
		{ id = "bridge", label = "Puente", build = bridge, size = Vector3.new(14, 2, 6) },
		{ id = "tunnel", label = "Túnel", build = tunnel, size = Vector3.new(10, 9, 10) },
		{ id = "column", label = "Columna", build = column, size = Vector3.new(4, 13, 4) },
		-- El final del nivel (ver finalTunnel): el tunel largo por el que
		-- sale la linea (la META la pones tu), y la pared de roca con el hueco.
		{ id = "finalTunnel", label = "Túnel final", build = finalTunnel, size = Vector3.new(TUNNEL_LENGTH, 18, Config.pathWidth + 16) },
		{ id = "mountainMouth", label = "Boca de montaña", build = mountainMouth, size = Vector3.new(7, 46, 60) },
	} },
	{ id = "bosque", label = "Bosque", world = "bosque", items = {
		{ id = "tree", label = "Árbol", size = Vector3.new(8, 12, 8), build = function(m, at, rng, theme) Scenery.tree(m, at, rng, theme, nil) end },
		{ id = "fruitTree", label = "Árbol con fruta", size = Vector3.new(9, 13, 9), build = function(m, at, rng, theme) Scenery.tree(m, at, rng, theme, Color3.fromRGB(232, 76, 70)) end },
		{ id = "bush", label = "Mata", size = Vector3.new(4, 3, 4), build = Scenery.bush },
		{ id = "flowers", label = "Flores", size = Vector3.new(4, 1, 4), build = Scenery.flowers },
		{ id = "lamp", label = "Farola", size = Vector3.new(2, 14, 2), build = function(m, at) Scenery.lamp(m, at) end },
		{ id = "bench", label = "Banca", size = Vector3.new(5, 3, 2), build = function(m, at) Scenery.bench(m, at, 0) end },
		{ id = "cloud", label = "Nube", size = Vector3.new(14, 10, 8), build = cloud },
	} },
	{ id = "noche", label = "Noche", world = "noche", items = {
		{ id = "crystal", label = "Cristal", size = Vector3.new(3, 10, 3), build = Scenery.prop },
		{ id = "cloudN", label = "Nube", size = Vector3.new(14, 10, 8), build = cloud },
	} },
	{ id = "cueva", label = "Cueva", world = "cueva", items = {
		{ id = "caveProp", label = "Cristal / roca", size = Vector3.new(6, 8, 6), build = Scenery.prop },
	} },
	{ id = "desierto", label = "Desierto", world = "desierto", items = {
		{ id = "desertProp", label = "Pilar / mata", size = Vector3.new(4, 14, 4), build = Scenery.prop },
		{ id = "pyramid", label = "Pirámide", size = Vector3.new(12, 10, 12), build = pyramid },
	} },
	-- Marcadores: no se ven en el juego, solo dicen "en este segundo la
	-- camara / el cielo cambian a esto" (claves de Stage).
	{ id = "keys", label = "Marcadores", items = {
		--[[
			LO QUE HACE EL NIVEL (ver Run y el README, "EL MODELO NUEVO"). No
			hay camino: la línea sale del INICIO (hacia su cara frontal; R la
			gira), se gana tocando una META, y gira cuando el jugador toca. Un
			GIRO no gira solo: si el jugador toca dentro de su caja (de toque)
			o en su tramo de la canción (de momento), el giro va a su lado en
			vez de alternar. Ninguno de estos se ve en el juego.
		]]
		{ id = "start", label = "Inicio", shape = "Block", size = Vector3.new(4, 1, 4), key = "Start", material = "Neon" },
		{ id = "finish", label = "Meta", shape = "Block", size = Vector3.new(6, 2, 6), key = "Finish", material = "Neon" },
		{ id = "turnRight", label = "Giro de toque →", shape = "Block", size = Vector3.new(6, 1, 6), key = "TurnHere", side = 1, material = "Neon" },
		{ id = "turnLeft", label = "Giro de toque ←", shape = "Block", size = Vector3.new(6, 1, 6), key = "TurnHere", side = -1, material = "Neon" },
		{ id = "turnWhenRight", label = "Giro de momento →", shape = "Ball", size = Vector3.new(2, 2, 2), key = "TurnWhen", side = 1, material = "Neon" },
		{ id = "turnWhenLeft", label = "Giro de momento ←", shape = "Ball", size = Vector3.new(2, 2, 2), key = "TurnWhen", side = -1, material = "Neon" },
		{ id = "speedHere", label = "Velocidad (al pisar)", shape = "Block", size = Vector3.new(4, 1, 4), key = "SpeedHere", material = "Neon" },
		{ id = "speedWhen", label = "Velocidad (en el segundo)", shape = "Ball", size = Vector3.new(2, 2, 2), key = "SpeedWhen", material = "Neon" },
		{ id = "cameraKey", label = "Clave de cámara", shape = "Ball", size = Vector3.new(3, 3, 3), key = "CameraKey", material = "Neon" },
		{ id = "skyKey", label = "Clave de cielo", shape = "Ball", size = Vector3.new(3, 3, 3), key = "SkyKey", material = "Neon" },
		{ id = "trigger", label = "Trigger (grupo)", shape = "Block", size = Vector3.new(3, 3, 3), key = "Trigger", material = "Neon" },
		-- E4: el volumen de la pieza es de donde salen las particulas.
		{ id = "emitter", label = "Partículas", shape = "Block", size = Vector3.new(6, 2, 6), key = "Emit", material = "Neon" },
		{ id = "sfx", label = "Sonido", shape = "Ball", size = Vector3.new(2, 2, 2), key = "Sfx", material = "Neon" },
		-- Un texto en pantalla desde el segundo del cursor (para ensenar,
		-- contar algo o avisar de lo que viene).
		{ id = "text", label = "Texto", shape = "Block", size = Vector3.new(4, 1, 2), key = "Text", material = "Neon" },
		-- Lo que se recoge al pasar: un diamante, una corona (hasta 3; tambien
		-- es checkpoint) y una caja checkpoint (con corazon: desde ahi se puede
		-- continuar). Solo existen los que pongas: nada se genera solo.
		{ id = "diamond", label = "Diamante", shape = "Block", size = Vector3.new(1.6, 1.6, 1.6), key = "Diamond", material = "Neon" },
		{ id = "crown", label = "Corona", shape = "Cylinder", size = Vector3.new(0.6, 2.2, 2.2), key = "Crown", material = "Neon" },
		{ id = "checkpoint", label = "Checkpoint", shape = "Block", size = Vector3.new(3, 3, 3), key = "Checkpoint", material = "Glass" },
		--[[
			IMPULSO. Al pisarlo la linea sale lanzada hacia arriba (Rise:
			cuanto sube) y desde ahi cae como una piedra, con su velocidad, y
			se queda en lo primero que encuentre: una plataforma alta, otra mas
			baja, o el vacio. Es lo que permite ir de pilar en pilar. A
			diferencia de los demas marcadores, en el juego SI se ve.
		]]
		{ id = "jump", label = "Impulso", shape = "Cylinder", size = Vector3.new(0.6, 3.4, 3.4), key = "Jump", material = "Neon" },
	} },
	{ id = "prefabs", label = "Mis prefabs", dynamic = true, items = {} },
}

-- Los primitivos, justo despues de Basicos (ver PRIMITIVE_CATEGORIES).
for i, category in ipairs(PRIMITIVE_CATEGORIES) do
	table.insert(CATEGORIES, 1 + i, category)
end

--[[
	DECORADO (Decor.luau): 106 diseños en 11 categorías, hechos solo con
	piezas básicas de Roblox, así que el editor los guarda en el nivel como
	cualquier otra cosa. Sus items ya vienen con el formato del catálogo
	({ id, label, size, build }), por eso entran tal cual.

	Van antes de "Marcadores", que es donde acaba lo de construir y empieza
	lo de señalar. La fila de pestañas se desplaza (ver Interface), así que
	caben todas.

	Ojo con el coste: la isla flotante, la cordillera y el volcán pasan de
	las 100 partes cada uno, y un nivel admite 6000 (LevelData.MAX_PARTS).
	Para el fondo, `detail = 1` los deja a la mitad.
]]
do
	local ok, Decor = pcall(function()
		return require(game:GetService("ReplicatedStorage"):WaitForChild("DancingLine"):WaitForChild("Decor"))
	end)
	if ok and Decor and Decor.CATEGORIES then
		local at = #CATEGORIES + 1
		for i, category in ipairs(CATEGORIES) do
			if category.id == "keys" then
				at = i
				break
			end
		end
		for i, category in ipairs(Decor.CATEGORIES) do
			table.insert(CATEGORIES, at + i - 1, category)
		end
	elseif not ok then
		warn("[Editor] no se pudo cargar el decorado: " .. tostring(Decor))
	end
end
--[[
	VALLE (05/11/2026): el arte nuevo de los niveles (MANUAL de niveles, "La
	dirección de arte"), las MISMAS formas que usa el kit de niveles: salen
	de Shapes.luau, que las describe una sola vez. Más tres piezas que hacen
	la ambientación: la meseta (césped que se pisa y tierra sólida), el
	panel de FONDO (Backdrop: el juego lo pinta del color del cielo de cada
	momento) y el impulso ya puesto en una losa.
]]
do
	local ok, Shapes = pcall(function()
		return require(game:GetService("ReplicatedStorage"):WaitForChild("DancingLine"):WaitForChild("Shapes"))
	end)
	if ok and Shapes and Shapes.EDITOR_ITEMS then
		local function C(c)
			return Color3.fromRGB(c[1], c[2], c[3])
		end
		local function build(list)
			return function(model, at, rng)
				local rnd = function()
					return rng and rng:NextNumber() or math.random()
				end
				for _, q in ipairs(list(rnd)) do
					local part = newPart(q.shape or "Block")
					part.Name = q.n or "Pieza"
					part.Anchored = true
					part.CanCollide = false
					-- (q.m: un material propio, p. ej. "Neon" en una ventana)
					part.Material = (q.m and Enum.Material[q.m]) or Enum.Material.SmoothPlastic
					part.Color = C(q.c)
					part.Size = q.s
					local r = q.r or { 0, 0, 0 }
					part.CFrame = CFrame.new(at + q.p) * CFrame.Angles(math.rad(r[1]), math.rad(r[2]), math.rad(r[3]))
					part.Parent = model
				end
			end
		end
		local items = {}
		for _, item in ipairs(Shapes.EDITOR_ITEMS) do
			table.insert(items, { id = item.id, label = item.label, size = item.size, build = build(item.shape) })
		end
		-- La meseta: 14 x 14, césped que se pisa (1,8) y tierra sólida debajo.
		table.insert(items, { id = "valleMesa", label = "Meseta (se pisa)", size = Vector3.new(14, 20, 14), build = function(model, at)
			local cap = newPart("Block")
			cap.Name = "Meseta"; cap.Anchored = true; cap.CanCollide = false; cap.Material = Enum.Material.SmoothPlastic
			cap.Color = Color3.fromRGB(150, 212, 120); cap.Size = Vector3.new(14, 1.8, 14)
			cap.CFrame = CFrame.new(at + Vector3.new(0, 19.1, 0)); cap:SetAttribute("Floor", true); cap.Parent = model
			local body = newPart("Block")
			body.Name = "MesetaLadera"; body.Anchored = true; body.CanCollide = false; body.Material = Enum.Material.SmoothPlastic
			body.Color = Color3.fromRGB(240, 176, 144); body.Size = Vector3.new(14, 18.2, 14)
			body.CFrame = CFrame.new(at + Vector3.new(0, 9.1, 0)); body:SetAttribute("Solid", true); body.Parent = model
		end })
		-- El panel de fondo: grande y lejos, toma el color del cielo.
		table.insert(items, { id = "valleBackdrop", label = "Fondo (color del cielo)", size = Vector3.new(400, 200, 2), build = function(model, at)
			local wall = newPart("Block")
			wall.Name = "Fondo"; wall.Anchored = true; wall.CanCollide = false; wall.CastShadow = false
			wall.Material = Enum.Material.SmoothPlastic; wall.Color = Color3.fromRGB(252, 208, 174)
			wall.Size = Vector3.new(400, 200, 2); wall.CFrame = CFrame.new(at + Vector3.new(0, 100, 0))
			wall:SetAttribute("Backdrop", true); wall.Parent = model
		end })
		-- antes de "Marcadores" (donde acaba lo de construir), como Decor
		local at = #CATEGORIES
		for i, category in ipairs(CATEGORIES) do
			if category.id == "keys" then
				at = i
				break
			end
		end
		table.insert(CATEGORIES, at, { id = "valle", label = "Valle", items = items })
		-- y "Dunas" (el desierto del segundo nivel), justo detrás
		if Shapes.EDITOR_DESERT then
			local dunes = {}
			for _, item in ipairs(Shapes.EDITOR_DESERT) do
				table.insert(dunes, { id = item.id, label = item.label, size = item.size, build = build(item.shape) })
			end
			table.insert(CATEGORIES, at + 1, { id = "dunas", label = "Dunas", items = dunes })
		end
		-- y "Nieve" (el tercer nivel), detrás
		if Shapes.EDITOR_SNOW then
			local snow = {}
			for _, item in ipairs(Shapes.EDITOR_SNOW) do
				table.insert(snow, { id = item.id, label = item.label, size = item.size, build = build(item.shape) })
			end
			table.insert(CATEGORIES, at + 2, { id = "nieve", label = "Nieve", items = snow })
		end
	elseif not ok then
		warn("[Editor] no se pudieron cargar las formas del valle: " .. tostring(Shapes))
	end
end

-- Prefabs: Models guardados en ReplicatedStorage.Prefabs (desde Studio,
-- con el plugin). Se leen cada vez que se abre la categoria.
local function prefabItems()
	local folder = game:GetService("ReplicatedStorage"):FindFirstChild("Prefabs")
	local items = {}
	if folder then
		for _, model in ipairs(folder:GetChildren()) do
			if model:IsA("Model") then
				local _, size = model:GetBoundingBox()
				table.insert(items, { id = "prefab:" .. model.Name, label = model.Name, prefab = model, size = size })
			end
		end
	end
	table.sort(items, function(a, b) return a.label < b.label end)
	return items
end

local function findItem(id)
	for _, category in ipairs(CATEGORIES) do
		local items = category.dynamic and prefabItems() or category.items
		for _, item in ipairs(items) do
			if item.id == id then
				item.world = item.world or category.world
				return item, category
			end
		end
	end
	return nil
end

local MATERIALS = { "SmoothPlastic", "Neon", "Glass", "Wood", "Marble", "Ice", "Metal", "Grass", "Sand", "Slate" }

-- Pasos de rejilla, de fino a grueso. Los dos primeros son para rematar
-- detalles (encajar una pieza con otra); 2 y 4 para montar deprisa.
local GRID_STEPS = { 0.1, 0.25, 0.5, 1, 2, 4 }

-- Animaciones de Stage con su nombre para la gente; nil = sin animacion.
local ANIMS = {
	{ id = nil, label = "Ninguna" },
	{ id = "rise", label = "Sube" },
	{ id = "drop", label = "Cae" },
	{ id = "appear", label = "Aparece" },
	{ id = "vanish", label = "Se esfuma" },
	{ id = "slide", label = "Desliza" },
	{ id = "grow", label = "Crece" },
	{ id = "spin", label = "Gira" },
	{ id = "pulse", label = "Late" },
	{ id = "bob", label = "Flota" },
	-- E3: se suman en orden (ver Stage).
	{ id = "move", label = "Mover" },
	{ id = "turn", label = "Rotar" },
	{ id = "scale", label = "Escalar" },
	{ id = "fade", label = "Fundir" },
	{ id = "tint", label = "Color" },
	{ id = "key", label = "Clave" },
}
local EASINGS = { { "out", "suave al final" }, { "in", "suave al inicio" }, { "inout", "suave ambos" }, { "back", "con rebote" }, { "linear", "lineal" } }
-- Los atributos que viajan con una animacion; se limpian al quitarla.
local ANIM_ATTRS = { "Anim", "At", "Duration", "Easing", "From", "Speed", "Amplitude", "Move", "Turn", "Scale", "Fade", "Tint", "Area", "Spread" }
local SLIDE_DISTANCE = 20

Catalog.themed = themed
Catalog.cloud = cloud
Catalog.pyramid = pyramid
Catalog.stairs = stairs
Catalog.arch = arch
Catalog.bridge = bridge
Catalog.tunnel = tunnel
Catalog.column = column
Catalog.newPart = newPart
Catalog.pieceRot = pieceRot
Catalog.footprint = footprint
Catalog.PRIMITIVE_CATEGORIES = PRIMITIVE_CATEGORIES
Catalog.CATEGORIES = CATEGORIES
Catalog.prefabItems = prefabItems
Catalog.findItem = findItem
Catalog.MATERIALS = MATERIALS
Catalog.GRID_STEPS = GRID_STEPS
Catalog.ANIMS = ANIMS
Catalog.EASINGS = EASINGS
Catalog.ANIM_ATTRS = ANIM_ATTRS
Catalog.SLIDE_DISTANCE = SLIDE_DISTANCE

return Catalog
