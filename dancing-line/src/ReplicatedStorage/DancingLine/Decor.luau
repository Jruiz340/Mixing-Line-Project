--[[
	Decor
	Biblioteca de disenos 3D para Mixing Line: 106 disenos en 11
	categorias (arboles, plantas, flores, desierto, rocas y cristales,
	paisaje, cielo, musica, objetos, luces y fiesta, fantasia).

	====================================================================
	PARA EL CLAUDE QUE LO INTEGRE (leer primero)
	====================================================================
	Lo escribio otra sesion en la nube, SIN Studio. Esta comprobado asi:
	  - compila (luau-compile) y no da errores al construir: cada diseno
	    con 6 semillas, y con detail 1 y 3, escala 0.3 y 3, paleta noche,
	    desierto, una paleta propia y tint (Lune + @lune/roblox);
	  - se vio en un visor 3D (three.js) que imita las formas de Roblox:
	    las cunas, los triangulos y las proporciones salen bien.
	  NO se ha visto en Studio: al integrarlo, colocar unos cuantos y
	  mirar (sobre todo los triangulos: pinos, montanas, rocas).

	1) Copiar este archivo a
	       dancing-line/src/ReplicatedStorage/DancingLine/Decor.luau
	   (Rojo ya mapea esa carpeta: no hay que tocar default.project.json).
	   No depende de ningun otro modulo ni servicio.

	2) Catalogo del editor (Editor/Catalog.luau). Cada item ya tiene el
	   formato que el catalogo usa: { id, label, size, build } con
	   build(model, at, rng, theme), igual que Scenery.tree; Actions y
	   Thumbs lo llaman tal cual. Agregar las categorias antes de "keys"
	   (al final de Catalog.luau, antes de Catalog.CATEGORIES = ...):
	       local Decor = require(Modules:WaitForChild("Decor"))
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
	   (o, si la barra se llena, solo Decor.ONE_CATEGORY: todo en una).
	   Los ids no chocan con los del catalogo actual. El editor guarda las
	   partes en el nivel (LevelData): Block, Ball, Cylinder y Wedge, tamano
	   minimo 0.05 (aqui tambien), posiciones con 3 decimales: todo entra.

	3) Paisaje de los niveles (opcional): Scenery puede sembrar con
	   Decor.scatter(parent, centro, radio, Decor.BIOMES.bosque, n, semilla,
	   { clear = zonas del camino, groundAt = function(pos) ... }) o
	   construir uno suelto con Decor.build(id, model, at, opts).

	4) Costo: cada item trae `parts` (promedio con detail 2). Los pesados:
	   isla_flotante ~220, cordillera ~200, colina ~140, abeto ~130,
	   volcan ~120. Un nivel admite 6000 partes (LevelData.MAX_PARTS):
	   para fondos lejanos usar detail = 1 (mas o menos la mitad).

	5) Prueba sugerida (Tests/Decor.spec.luau):
	       local Decor = require(game:GetService("ReplicatedStorage")
	           :WaitForChild("DancingLine"):WaitForChild("Decor"))
	       return function(t)
	           t.test("cada diseno se construye y es solo decorado", function()
	               for _, id in ipairs(Decor.list()) do
	                   for seed = 1, 3 do
	                       local m = Instance.new("Model")
	                       local n = Decor.build(id, m, CFrame.new(), { seed = seed })
	                       t.ok(n > 0, id)
	                       for _, p in ipairs(m:GetChildren()) do
	                           t.ok(p.Anchored and not p.CanCollide, id)
	                       end
	                   end
	               end
	           end)
	           t.test("misma semilla, mismo diseno", function()
	               local a, b = Instance.new("Model"), Instance.new("Model")
	               Decor.build("roble", a, CFrame.new(), { seed = 5 })
	               Decor.build("roble", b, CFrame.new(), { seed = 5 })
	               t.eq(#a:GetChildren(), #b:GetChildren())
	           end)
	       end

	====================================================================
	COMO ESTA HECHO
	====================================================================
	Todo se arma con las piezas basicas de Roblox: Part (bloque, bola,
	cilindro) y WedgePart (cuna). Nada de mallas, imagenes ni assets
	subidos. Eso tiene tres ventajas:
	  - LevelData ya sabe guardar esas formas, asi que cualquier diseno
	    puesto en el editor se guarda en el nivel tal cual;
	  - funciona igual en PC, movil, tableta y consola;
	  - todo es parametrico: tamano, semilla, paleta y opciones propias.
	Las formas "low poly" (conos, montanas, rocas facetadas, hojas) se
	hacen con TRIANGULOS: cada triangulo son dos cunas finas (la tecnica
	de triangulos 3D de EgoMoose; la cuna de Roblox es alta atras, +Z, y
	baja hacia el frente, -Z). Cuesta 2 partes por triangulo.

	VARIEDAD (lo importante)
	Ningun diseno sale igual dos veces: cada uno sortea alturas, grosores,
	inclinaciones, numero de ramas/hojas/petalos y matiza cada color. Con
	la misma semilla sale siempre el mismo (para que un nivel no cambie
	entre intentos). Ademas, cada diseno acepta opciones (opts):
	  scale    numero, 1 = tamano normal (0.3 chiquito ... 3 gigante)
	  seed     numero: misma semilla, mismo diseno exacto
	  yaw      grados de giro (sin esto, gira al azar)
	  palette  nombre de paleta ("bosque", "otono", "sakura", "nieve",
	           "desierto", "noche", "cueva", "pastel", "tropical") o una
	           tabla propia { leaf = {Color3...}, ... }. Sin esto, se
	           deduce del tema del nivel (theme.props). Los disenos con
	           color propio (cerezo rosa, cactus verde, calabaza naranja...)
	           solo cambian si se pide una paleta a proposito.
	  detail   1 = pocas partes (fondo, movil), 2 = normal, 3 = rico
	  glow     true: lo que puede brillar usa Neon (noche y cueva ya lo
	           traen encendido)
	  tint     Color3: tine todo el diseno hacia ese color (tintAmount,
	           0..1, cuanto; 0.35 por defecto). Para un bosque de noche,
	           un rincon mas calido, etc.
	  ...y las propias de cada diseno (en Decor.CATEGORIES, `options` dice
	  cuales acepta: height, count, snow, fruit, length, float, kind...).

	USO SUELTO
	  local tree = Decor.spawn("roble", workspace, CFrame.new(0, 0, 0), { scale = 1.4, seed = 7 })
	  --    devuelve un Model con su pivote en el suelo, al centro, y los
	  --    atributos Decor, DecorSeed y DecorScale (para rehacerlo igual).
	  --    Para cambiarle el tamano despues: tree:ScaleTo(0.6)
	  Decor.scatter(workspace, CFrame.new(0, 0, 0), 60, Decor.BIOMES.bosque, 40, 123)
	  --    (centro, radio, mezcla {id = peso}, cuantos, semilla). Mezclas:
	  --    bosque, prado, otono, sakura, nieve, desierto, tropical, noche,
	  --    cueva, pastel, musica, fiesta. Decor.BIOME_PALETTE da la paleta.

	Todas las partes salen Anchored, CanCollide = false y CanTouch = false
	(son decorado; si alguno debe chocar, el editor ya tiene Solid). El
	"frente" de los disenos que tienen frente (nota, girasol, altavoz,
	casita, metronomo...) mira a -Z local (LookVector).

	====================================================================
	COMO HACER UN DISENO NUEVO
	====================================================================
	Una funcion f(c, o) y una linea entry(...) en el catalogo de abajo.
	`c` coloca partes en coordenadas LOCALES (studs a escala 1, suelo en
	y = 0, centro en x = z = 0); el escalado, el giro y la posicion los
	pone el. `o` son las opciones. Lo que ofrece `c`:
	  c:block(cf, size, color, mat)      bloque
	  c:ball(pos, d, color, mat)         bola
	  c:cyl(cf, alto, d, color, mat)     cilindro de pie (eje Y de cf)
	  c:disc(pos, d, alto, color, mat)   disco plano
	  c:coin(cf, d, grosor, color, mat)  disco de canto (mira a Z de cf)
	  c:rod(a, b, d, color)              cilindro de a a b (ramas, tallos)
	  c:beam(a, b, ancho, alto, color)   viga de a a b
	  c:wedge(cf, size, color)           cuna
	  c:tri(a, b, c, color, mat, grosor) triangulo (2 cunas)
	  c:quad(a, b, c, d, color)          cuadrilatero (2 triangulos)
	  c:cone(base, eje, r, alto, lados, color, opts)   cono facetado
	  c:blob(centro, radios, abollado, colorFn, opts)  bola facetada
	  c:radial(centro, anillos, lados, colorFn, opts)  montana/colina
	  c:shard(base, dir, largo, ancho, color, mat)     cristal
	  c:sub(cf, escala, opts)            otro diseno dentro de este
	  c:col("leaf")  un color de la paleta (leaf, leafDark, trunk, grass,
	                 flower, rock, rockDark, moss, snow, ice, sand, water,
	                 crystal, wood, metal, roof, wall, accent, glow, candy,
	                 dirt, fruit, mushroom, cactus, stone, marble...)
	  c:own("sakura", "leaf")  color de una paleta fija (salvo pedido)
	  c:n(a, b)  c:i(a, b)  c:chance(p)  c:pick(lista)   azar con semilla
	  c.detail, c.glow, c.noShadow = true (para lo chiquito: pasto, flores)
	  flat(angulo, radio, y) y outward(angulo): ayudas para anillos.
]]

local Decor = {}

Decor.VERSION = 1

local SMOOTH = Enum.Material.SmoothPlastic
local NEON = Enum.Material.Neon
local GLASS = Enum.Material.Glass
local TAU = math.pi * 2
local MIN_SIZE = 0.05
local UP = Vector3.new(0, 1, 0)

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

----------------------------------------------------------------------
-- Color
----------------------------------------------------------------------

-- Un color parecido: corre un poco el tono, la saturacion y el brillo.
local function vary(color, rng, amount)
	if not amount or amount <= 0 then
		return color
	end
	local h, s, v = color:ToHSV()
	h = (h + rng:NextNumber(-amount, amount) * 0.1) % 1
	s = math.clamp(s + rng:NextNumber(-amount, amount) * 0.6, 0, 1)
	v = math.clamp(v + rng:NextNumber(-amount, amount), 0, 1)
	return Color3.fromHSV(h, s, v)
end

-- k > 0 aclara hacia blanco, k < 0 oscurece hacia negro.
local function shade(color, k)
	if k >= 0 then
		return Color3.new(color.R + (1 - color.R) * k, color.G + (1 - color.G) * k, color.B + (1 - color.B) * k)
	end
	k = -k
	return Color3.new(color.R * (1 - k), color.G * (1 - k), color.B * (1 - k))
end

local function mix(a, b, t)
	return Color3.new(a.R + (b.R - a.R) * t, a.G + (b.G - a.G) * t, a.B + (b.B - a.B) * t)
end

Decor.vary = vary
Decor.shade = shade
Decor.mix = mix

----------------------------------------------------------------------
-- Paletas
----------------------------------------------------------------------

--[[
	Cada paleta es una tabla de listas de colores. Un diseno pide un
	"rol" (leaf, trunk, rock...) y sale uno de la lista, matizado. Las
	paletas heredan de BASE lo que no definen.
]]
local BASE = {
	leaf = { rgb(104, 186, 84), rgb(126, 200, 92), rgb(88, 170, 80), rgb(146, 210, 98) },
	leafDark = { rgb(62, 136, 76), rgb(74, 150, 82), rgb(54, 120, 72) },
	trunk = { rgb(122, 82, 52), rgb(138, 94, 58), rgb(108, 72, 48) },
	deadwood = { rgb(126, 108, 98), rgb(108, 94, 88), rgb(142, 122, 106) },
	grass = { rgb(112, 194, 82), rgb(136, 208, 92), rgb(96, 174, 72) },
	flower = { rgb(255, 132, 168), rgb(255, 222, 96), rgb(250, 250, 255), rgb(96, 200, 255), rgb(196, 150, 255), rgb(255, 150, 110) },
	rock = { rgb(152, 158, 174), rgb(134, 140, 158), rgb(170, 174, 186) },
	rockDark = { rgb(106, 110, 126), rgb(94, 98, 114) },
	moss = { rgb(112, 178, 86), rgb(94, 162, 78) },
	snow = { rgb(246, 249, 255), rgb(232, 240, 252) },
	ice = { rgb(176, 222, 246), rgb(150, 206, 238), rgb(198, 232, 250) },
	sand = { rgb(238, 202, 126), rgb(228, 188, 110) },
	sandstone = { rgb(228, 152, 94), rgb(210, 130, 80), rgb(242, 184, 122), rgb(198, 114, 72) },
	water = { rgb(92, 188, 232), rgb(118, 204, 240) },
	crystal = { rgb(120, 220, 255), rgb(190, 150, 255), rgb(255, 150, 210) },
	wood = { rgb(198, 144, 92), rgb(178, 126, 80), rgb(214, 162, 108) },
	woodLight = { rgb(232, 196, 146), rgb(240, 208, 160) },
	metal = { rgb(72, 76, 94), rgb(88, 92, 110) },
	roof = { rgb(222, 94, 80), rgb(94, 128, 192), rgb(238, 152, 72), rgb(120, 170, 110) },
	wall = { rgb(252, 242, 224), rgb(246, 228, 202), rgb(236, 244, 252), rgb(255, 230, 230) },
	accent = { rgb(240, 82, 66), rgb(255, 200, 70), rgb(90, 200, 220), rgb(196, 150, 255), rgb(255, 132, 168) },
	glow = { rgb(255, 214, 120), rgb(255, 236, 170) },
	candy = { rgb(255, 154, 176), rgb(159, 216, 255), rgb(199, 166, 255), rgb(255, 212, 122), rgb(124, 207, 188), rgb(255, 179, 138) },
	dirt = { rgb(146, 104, 72), rgb(124, 88, 62) },
	fruit = { rgb(232, 76, 70), rgb(255, 160, 60), rgb(255, 214, 80) },
	mushroom = { rgb(232, 72, 62), rgb(176, 120, 82), rgb(240, 150, 70) },
	cactus = { rgb(104, 166, 96), rgb(88, 150, 86), rgb(124, 180, 106) },
	palm = { rgb(70, 176, 88), rgb(92, 192, 96), rgb(56, 156, 84) },
	succulent = { rgb(142, 194, 172), rgb(122, 178, 152), rgb(172, 204, 162) },
	stone = { rgb(196, 196, 204), rgb(178, 180, 190) },
	marble = { rgb(240, 236, 228), rgb(226, 220, 212) },
	snowy = false, -- montanas con nieve por defecto
}

local function palette(over)
	return setmetatable(over, { __index = BASE })
end

local PALETTES = {
	bosque = palette({}),
	otono = palette({
		leaf = { rgb(238, 140, 58), rgb(224, 98, 62), rgb(246, 188, 74), rgb(206, 76, 60) },
		leafDark = { rgb(182, 78, 54), rgb(198, 100, 50) },
		grass = { rgb(182, 184, 92), rgb(164, 170, 82), rgb(196, 176, 96) },
		flower = { rgb(255, 150, 60), rgb(232, 80, 70), rgb(255, 214, 90), rgb(250, 244, 230) },
		moss = { rgb(160, 160, 80) },
	}),
	sakura = palette({
		leaf = { rgb(255, 184, 208), rgb(250, 162, 194), rgb(255, 208, 224), rgb(244, 148, 188) },
		leafDark = { rgb(228, 130, 170), rgb(238, 150, 184) },
		trunk = { rgb(94, 66, 64), rgb(80, 58, 58) },
		grass = { rgb(150, 208, 112), rgb(170, 216, 124) },
		flower = { rgb(255, 196, 216), rgb(250, 250, 255), rgb(255, 160, 196) },
	}),
	nieve = palette({
		leaf = { rgb(62, 122, 100), rgb(74, 136, 108), rgb(54, 108, 92) },
		leafDark = { rgb(46, 98, 84), rgb(56, 110, 92) },
		grass = { rgb(214, 230, 244), rgb(198, 220, 240), rgb(170, 206, 186) },
		rock = { rgb(162, 174, 198), rgb(142, 154, 182), rgb(180, 190, 210) },
		flower = { rgb(196, 228, 255), rgb(250, 250, 255) },
		trunk = { rgb(112, 84, 66), rgb(96, 74, 60) },
		moss = { rgb(240, 246, 255) },
		snowy = true,
	}),
	desierto = palette({
		leaf = { rgb(150, 172, 82), rgb(126, 158, 74) },
		leafDark = { rgb(110, 140, 70) },
		grass = { rgb(204, 190, 104), rgb(186, 172, 92) },
		rock = { rgb(228, 152, 94), rgb(210, 130, 80), rgb(242, 184, 122) },
		rockDark = { rgb(186, 106, 68), rgb(170, 96, 64) },
		flower = { rgb(255, 120, 150), rgb(255, 200, 90), rgb(250, 248, 236) },
		trunk = { rgb(150, 112, 80), rgb(132, 98, 70) },
		moss = { rgb(196, 170, 96) },
	}),
	noche = palette({
		leaf = { rgb(56, 80, 140), rgb(72, 62, 150), rgb(44, 104, 132) },
		leafDark = { rgb(36, 52, 100), rgb(48, 42, 104) },
		trunk = { rgb(64, 52, 78), rgb(54, 44, 68) },
		grass = { rgb(48, 90, 120), rgb(62, 74, 136) },
		flower = { rgb(90, 230, 255), rgb(255, 120, 200), rgb(200, 160, 255) },
		rock = { rgb(66, 64, 104), rgb(82, 78, 124) },
		rockDark = { rgb(46, 44, 76) },
		crystal = { rgb(90, 230, 255), rgb(255, 90, 190), rgb(170, 120, 255) },
		glow = { rgb(120, 230, 255), rgb(255, 140, 220), rgb(255, 226, 140) },
		water = { rgb(40, 92, 164), rgb(56, 110, 180) },
		moss = { rgb(60, 120, 140) },
		snow = { rgb(210, 220, 255) },
		mushroom = { rgb(90, 230, 255), rgb(255, 120, 200) },
		glowy = true,
	}),
	cueva = palette({
		rock = { rgb(86, 60, 106), rgb(72, 50, 92), rgb(102, 72, 122) },
		rockDark = { rgb(56, 38, 72), rgb(64, 44, 80) },
		crystal = { rgb(255, 150, 70), rgb(255, 196, 92), rgb(170, 120, 255) },
		leaf = { rgb(122, 92, 152), rgb(92, 142, 122) },
		leafDark = { rgb(84, 64, 112) },
		grass = { rgb(92, 72, 112), rgb(110, 84, 130) },
		flower = { rgb(255, 170, 90), rgb(180, 140, 255) },
		glow = { rgb(255, 170, 90), rgb(255, 210, 120) },
		mushroom = { rgb(255, 150, 70), rgb(180, 130, 255) },
		moss = { rgb(110, 90, 140) },
		glowy = true,
	}),
	pastel = palette({
		leaf = { rgb(255, 154, 176), rgb(159, 216, 255), rgb(199, 166, 255), rgb(255, 212, 122), rgb(124, 207, 188) },
		leafDark = { rgb(236, 130, 160), rgb(130, 190, 236), rgb(170, 140, 236) },
		trunk = { rgb(250, 250, 255), rgb(236, 232, 250) },
		grass = { rgb(172, 228, 202), rgb(200, 238, 216) },
		rock = { rgb(222, 228, 246), rgb(204, 210, 238) },
		rockDark = { rgb(186, 192, 226) },
		flower = { rgb(255, 154, 176), rgb(159, 216, 255), rgb(199, 166, 255), rgb(255, 212, 122) },
		accent = { rgb(255, 154, 176), rgb(159, 216, 255), rgb(199, 166, 255), rgb(255, 212, 122), rgb(124, 207, 188) },
	}),
	tropical = palette({
		leaf = { rgb(48, 172, 98), rgb(72, 192, 92), rgb(38, 152, 92) },
		leafDark = { rgb(30, 126, 82) },
		trunk = { rgb(192, 152, 102), rgb(172, 132, 88) },
		flower = { rgb(255, 92, 122), rgb(255, 172, 62), rgb(255, 232, 92), rgb(255, 120, 200) },
		water = { rgb(64, 212, 222), rgb(90, 226, 230) },
		grass = { rgb(96, 200, 96), rgb(120, 214, 100) },
	}),
}
PALETTES.caramelo = PALETTES.pastel
PALETTES.invierno = PALETTES.nieve
PALETTES.primavera = PALETTES.bosque

Decor.PALETTES = PALETTES
Decor.BASE_PALETTE = BASE

-- El tema de un nivel (Config.themes[x]) dice su paleta por `props`.
local PALETTE_OF_PROPS = {
	bosque = "bosque",
	cristales = "noche",
	cueva = "cueva",
	desierto = "desierto",
	tutorial = "pastel",
}

local function paletteFor(theme, wanted)
	if typeof(wanted) == "table" then
		return palette(table.clone(wanted)), true
	end
	if typeof(wanted) == "string" and PALETTES[wanted] then
		return PALETTES[wanted], true
	end
	local fromTheme = theme and PALETTE_OF_PROPS[theme.props]
	return PALETTES[fromTheme or "bosque"], false
end

----------------------------------------------------------------------
-- Geometria
----------------------------------------------------------------------

-- Una CFrame escalada: la posicion se multiplica, el giro no.
local function scaled(cf, s)
	return CFrame.new(cf.Position * s) * (cf - cf.Position)
end

-- Una CFrame en `pos` con su eje X apuntando a `dir` (y su Y lo mas
-- hacia arriba posible). Sirve para cilindros y vigas entre dos puntos.
local function along(pos, dir)
	local x = dir.Unit
	local ref = math.abs(x.Y) < 0.99 and UP or Vector3.new(1, 0, 0)
	local z = x:Cross(ref).Unit
	local y = z:Cross(x).Unit
	return CFrame.fromMatrix(pos, x, y, z)
end

-- Dos vectores perpendiculares a `dir` (para anillos alrededor de un eje).
local function perpendiculars(dir)
	local ref = math.abs(dir.Y) < 0.99 and UP or Vector3.new(1, 0, 0)
	local u = dir:Cross(ref).Unit
	local v = dir:Cross(u).Unit
	return u, v
end

-- Un giro sobre Y que deja el LookVector (-Z) mirando hacia el angulo `a`
-- (medido en el plano XZ, como cos/sin). Para petalos, raices, tablas...
local function outward(a)
	return CFrame.Angles(0, -a - math.pi / 2, 0)
end

local function flat(a, r, y)
	return Vector3.new(math.cos(a) * r, y or 0, math.sin(a) * r)
end

Decor.along = along
Decor.outward = outward

-- Icosaedro (20 caras) y octaedro (8): la base de rocas, copas y nubes.
local PHI = (1 + math.sqrt(5)) / 2
local ICO_V = {
	{ -1, PHI, 0 }, { 1, PHI, 0 }, { -1, -PHI, 0 }, { 1, -PHI, 0 },
	{ 0, -1, PHI }, { 0, 1, PHI }, { 0, -1, -PHI }, { 0, 1, -PHI },
	{ PHI, 0, -1 }, { PHI, 0, 1 }, { -PHI, 0, -1 }, { -PHI, 0, 1 },
}
local ICO_F = {
	{ 1, 12, 6 }, { 1, 6, 2 }, { 1, 2, 8 }, { 1, 8, 11 }, { 1, 11, 12 },
	{ 2, 6, 10 }, { 6, 12, 5 }, { 12, 11, 3 }, { 11, 8, 7 }, { 8, 2, 9 },
	{ 4, 10, 5 }, { 4, 5, 3 }, { 4, 3, 7 }, { 4, 7, 9 }, { 4, 9, 10 },
	{ 5, 10, 6 }, { 3, 5, 12 }, { 7, 3, 11 }, { 9, 7, 8 }, { 10, 9, 2 },
}
local OCT_V = { { 1, 0, 0 }, { -1, 0, 0 }, { 0, 1, 0 }, { 0, -1, 0 }, { 0, 0, 1 }, { 0, 0, -1 } }
local OCT_F = {
	{ 3, 1, 5 }, { 3, 5, 2 }, { 3, 2, 6 }, { 3, 6, 1 },
	{ 4, 5, 1 }, { 4, 2, 5 }, { 4, 6, 2 }, { 4, 1, 6 },
}

----------------------------------------------------------------------
-- El constructor (ctx): coloca partes relativas al punto de apoyo
----------------------------------------------------------------------

--[[
	Cada diseno recibe un ctx `c` y sus opciones `o`. Todas las medidas
	son locales, en studs a escala 1, con el suelo en y = 0 y el centro del
	diseno en x = z = 0: el ctx se encarga de escalar, girar y llevarlo a
	su sitio.
]]
local Ctx = {}
Ctx.__index = Ctx

local function newCtx(model, at, rng, theme, opts)
	opts = opts or {}
	if opts.seed then
		rng = Random.new(opts.seed)
	end
	rng = rng or Random.new()
	local origin
	if typeof(at) == "CFrame" then
		origin = at
	else
		origin = CFrame.new(at or Vector3.new())
	end
	local yaw = opts.yaw and math.rad(opts.yaw) or rng:NextNumber(0, TAU)
	local pal, explicit = paletteFor(theme, opts.palette)
	return setmetatable({
		model = model,
		base = origin * CFrame.Angles(0, yaw, 0),
		s = math.max(opts.scale or opts.size or 1, 0.05),
		rng = rng,
		pal = pal,
		explicit = explicit,
		theme = theme,
		detail = math.clamp(opts.detail or 2, 1, 3),
		opts = opts,
		glow = opts.glow == true or (opts.glow == nil and pal.glowy == true),
		tint = typeof(opts.tint) == "Color3" and opts.tint or nil,
		tintAmount = math.clamp(opts.tintAmount or 0.35, 0, 1),
		stats = { parts = 0 },
		noShadow = false,
	}, Ctx)
end

-- Un ctx hijo: otro diseno dentro de este (un arbol sobre una isla).
function Ctx:sub(cf, scale, opts)
	local child = setmetatable({}, Ctx)
	for key, value in pairs(self) do
		child[key] = value
	end
	child.base = self.base * scaled(cf or CFrame.new(), self.s)
	child.s = self.s * (scale or 1)
	child.opts = opts or {}
	child.noShadow = false
	return child
end

function Ctx:n(a, b)
	return self.rng:NextNumber(a, b)
end

function Ctx:i(a, b)
	return self.rng:NextInteger(a, b)
end

function Ctx:chance(p)
	return self.rng:NextNumber() < p
end

function Ctx:pick(list)
	return list[self.rng:NextInteger(1, #list)]
end

-- Un color del rol `key` de la paleta, matizado.
function Ctx:col(key, amount)
	local list = self.pal[key] or BASE[key]
	return vary(list[self.rng:NextInteger(1, #list)], self.rng, amount or 0.05)
end

--[[
	Un color de un rol en la paleta PROPIA del diseno (`biome`), salvo que
	quien lo pone haya pedido otra paleta. Asi un cerezo es rosa y un
	cactus es verde en cualquier nivel, pero se pueden repintar.
]]
function Ctx:own(biome, key, amount)
	if self.explicit then
		return self:col(key, amount)
	end
	local list = PALETTES[biome][key]
	return vary(list[self.rng:NextInteger(1, #list)], self.rng, amount or 0.05)
end

function Ctx:part(class, cf, size, color, material, shape)
	local p = Instance.new(class)
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	-- opts.voxel (el lobby, 03/11/2026): bolas y cilindros salen cajas,
	-- como los personajes y los animales de cubitos. El editor de niveles
	-- no lo pasa: sus decorados siguen igual.
	local cluster = false
	if shape and self.opts.voxel and (shape == Enum.PartType.Ball or shape == Enum.PartType.Cylinder) then
		-- Una bola grande (copas, arbustos) sale como un RACIMO de cubos
		-- de varios tamaños y tonos (04/11/2026: un solo cubo enorme y liso
		-- se veía tonto); las pequeñas, un cubo.
		cluster = shape == Enum.PartType.Ball and size.X * self.s >= 3
		shape = nil
	end
	if cluster then
		local d = size.X
		self:part(class, cf, Vector3.new(d, d, d) * 0.74, color, material)
		-- (tres cubos alrededor: más se pasaba de piezas)
		local offsets = {
			Vector3.new(0.3, 0.06, 0.14), Vector3.new(-0.26, -0.04, -0.16), Vector3.new(0.04, 0.3, -0.04),
		}
		local first
		for i, o in ipairs(offsets) do
			local k = (i % 3) * 0.05
			local sub = self:part(class, cf * CFrame.new(o * d) * CFrame.Angles(0, (i * 0.7) % 1.2, 0), Vector3.new(d, d, d) * (0.46 + k), shade(color, (i % 2 == 0) and 0.06 or -0.05), material)
			first = first or sub
		end
		return first
	end
	if shape then
		p.Shape = shape
	end
	p.Material = material or SMOOTH
	if self.tint then
		color = mix(color, self.tint, self.tintAmount)
	end
	p.Color = color
	local s = self.s
	p.Size = Vector3.new(math.max(size.X * s, MIN_SIZE), math.max(size.Y * s, MIN_SIZE), math.max(size.Z * s, MIN_SIZE))
	p.CFrame = self.base * scaled(cf, s)
	-- (21/11/2026) en el lobby (voxel), cada pieza un pelín de otro tamaño
	-- (unas centésimas de stud, no se nota): los cubos iguales de las
	-- calabazas, los cerezos o los cactus tenían caras en el mismo plano y
	-- PARPADEABAN (con milésimas no bastaba: la tarjeta no las distingue)
	if self.opts.voxel then
		self.jit = (self.jit or 0) % 9 + 1
		local m = math.min(p.Size.X, p.Size.Y, p.Size.Z)
		local extra = m >= 1 and 0.03 or (m >= 0.4 and 0.012 or 0)
		p.Size += Vector3.one * (self.jit * extra)
	end
	if self.noShadow then
		p.CastShadow = false
	end
	if material == GLASS then
		p.Transparency = 0.2
	end
	p.Parent = self.model
	self.stats.parts += 1
	return p
end

function Ctx:block(cf, size, color, material)
	return self:part("Part", cf, size, color, material)
end

function Ctx:ball(pos, d, color, material)
	return self:part("Part", CFrame.new(pos), Vector3.new(d, d, d), color, material, Enum.PartType.Ball)
end

-- Cilindro de pie (su eje es el Y de `cf`).
function Ctx:cyl(cf, height, d, color, material)
	return self:part("Part", cf * CFrame.Angles(0, 0, math.pi / 2), Vector3.new(height, d, d), color, material, Enum.PartType.Cylinder)
end

-- Disco plano apoyado en el suelo local de `pos`... centrado en pos.
function Ctx:disc(pos, d, h, color, material)
	return self:cyl(CFrame.new(pos), h, d, color, material)
end

-- Disco de canto (como una moneda de pie) mirando hacia Z de `cf`.
function Ctx:coin(cf, d, thick, color, material)
	return self:part("Part", cf * CFrame.Angles(0, math.pi / 2, 0), Vector3.new(thick, d, d), color, material, Enum.PartType.Cylinder)
end

-- Cilindro de `a` a `b` (ramas, tallos). `extra` lo alarga por los dos
-- lados para que dos tramos seguidos no dejen hueco en la union.
function Ctx:rod(a, b, d, color, material, extra)
	local dir = b - a
	local len = dir.Magnitude
	if len < 1e-4 then
		return nil
	end
	extra = extra or d * 0.35
	return self:part("Part", along((a + b) / 2, dir), Vector3.new(len + extra, d, d), color, material, Enum.PartType.Cylinder)
end

-- Viga (bloque) de `a` a `b`: ancho w (lado) y alto h.
function Ctx:beam(a, b, w, h, color, material)
	local dir = b - a
	local len = dir.Magnitude
	if len < 1e-4 then
		return nil
	end
	return self:part("Part", along((a + b) / 2, dir), Vector3.new(len, h or w, w), color, material)
end

function Ctx:wedge(cf, size, color, material)
	return self:part("WedgePart", cf, size, color, material)
end

-- Un triangulo a, b, c (dos cunas finas). El grosor sale a los dos lados.
function Ctx:tri(a, b, c, color, material, thick)
	local ab, ac, bc = b - a, c - a, c - b
	local abd, acd, bcd = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
	if abd > acd and abd > bcd then
		c, a = a, c
	elseif acd > bcd and acd > abd then
		a, b = b, a
	end
	ab, ac, bc = b - a, c - a, c - b
	local normal = ac:Cross(ab)
	if normal.Magnitude < 1e-6 or bc.Magnitude < 1e-6 then
		return
	end
	local right = normal.Unit
	local up = bc:Cross(right).Unit
	local back = bc.Unit
	local height = math.abs(ab:Dot(up))
	local t = thick or 0.1
	self:wedge(CFrame.fromMatrix((a + b) / 2, right, up, back), Vector3.new(t, height, math.abs(ab:Dot(back))), color, material)
	self:wedge(CFrame.fromMatrix((a + c) / 2, -right, up, -back), Vector3.new(t, height, math.abs(ac:Dot(back))), color, material)
end

function Ctx:quad(a, b, c, d, color, material, thick)
	self:tri(a, b, c, color, material, thick)
	self:tri(a, c, d, color, material, thick)
end

--[[
	Cono facetado: base en `base`, eje `dir` (unitario), radio, alto y
	numero de lados. color: Color3 (se matiza por cara) o function(i).
	o: { yaw, jitter (radio), vary, mat, thick, closed (tapa la base),
	     tip (desvio de la punta) }. Devuelve el anillo y la punta.
]]
function Ctx:cone(base, dir, radius, height, sides, color, o)
	o = o or {}
	local u, v = perpendiculars(dir)
	local yaw = o.yaw or self:n(0, TAU)
	local ring = {}
	for i = 1, sides do
		local a = yaw + (i - 1) / sides * TAU
		local r = radius * (1 + (o.jitter and self:n(-o.jitter, o.jitter) or 0))
		ring[i] = base + (u * math.cos(a) + v * math.sin(a)) * r
	end
	local apex = base + dir * height + (o.tip or Vector3.new())
	for i = 1, sides do
		local col = typeof(color) == "function" and color(i) or vary(color, self.rng, o.vary or 0.035)
		self:tri(apex, ring[i], ring[i % sides + 1], col, o.mat, o.thick)
	end
	if o.closed then
		local col = o.capColor or (typeof(color) == "function" and color(0) or color)
		for i = 2, sides - 1 do
			self:tri(ring[1], ring[i], ring[i + 1], col, o.mat, o.thick)
		end
	end
	return ring, apex
end

--[[
	Bola facetada (roca, copa, nube): un icosaedro (o un octaedro con
	o.low) deformado. radii: Vector3 de radios. jitter: cuanto se abolla.
	colorFn(centroDeCara, normalHaciaAfuera) -> Color3 (y, si quiere, un
	Material como segundo valor).
	o: { floor = y (aplasta lo de abajo: base plana), ceil = y (aplasta lo
	     de arriba: cima plana), tumble (gira al azar en los tres ejes, para
	     que no se note el icosaedro), low, mat, thick }
]]
function Ctx:blob(center, radii, jitter, colorFn, o)
	o = o or {}
	local verts, faces = ICO_V, ICO_F
	if o.low then
		verts, faces = OCT_V, OCT_F
	end
	local turn = CFrame.Angles(o.tumble and self:n(0, TAU) or 0, self:n(0, TAU), o.tumble and self:n(0, TAU) or 0)
	local pts = {}
	for i, v in ipairs(verts) do
		local p = turn:VectorToWorldSpace(Vector3.new(v[1], v[2], v[3]).Unit * (1 + self:n(-jitter, jitter)))
		p = center + Vector3.new(p.X * radii.X, p.Y * radii.Y, p.Z * radii.Z)
		if o.floor and p.Y < o.floor then
			p = Vector3.new(p.X, o.floor, p.Z)
		end
		if o.ceil and p.Y > o.ceil then
			p = Vector3.new(p.X, o.ceil, p.Z)
		end
		pts[i] = p
	end
	for _, f in ipairs(faces) do
		local a, b, cc = pts[f[1]], pts[f[2]], pts[f[3]]
		-- Las caras que quedaron enteras en el suelo no se ven: fuera.
		if o.floor and a.Y <= o.floor and b.Y <= o.floor and cc.Y <= o.floor then
			continue
		end
		local fc = (a + b + cc) / 3
		local n = (b - a):Cross(cc - a)
		if n.Magnitude < 1e-6 then
			continue
		end
		n = n.Unit
		if n:Dot(fc - center) < 0 then
			n = -n
		end
		local col, mat = colorFn(fc, n)
		self:tri(a, b, cc, col, mat or o.mat, o.thick)
	end
	return pts
end

--[[
	Malla radial (montanas, colinas, islas, volcanes): anillos de vertices
	alrededor del eje Y, de arriba a abajo. Cada anillo { r, h, j = jitter
	de radio, jh = jitter de alto, ja = jitter de angulo, dx, dz (si r = 0,
	desvio del punto) }. colorFn(centro, normal, indiceDeAnillo) -> Color3
	(y, si quiere, un Material).
	o: { mid = alto del centro de referencia para las normales, mat, thick }
	Devuelve las filas de vertices (para colocar cosas encima).
]]
function Ctx:radial(center, rings, sides, colorFn, o)
	o = o or {}
	local yaw = self:n(0, TAU)
	local rows = {}
	for k, ring in ipairs(rings) do
		local r, h = ring[1], ring[2]
		if r <= 0 then
			rows[k] = { center + Vector3.new(ring.dx or 0, h, ring.dz or 0) }
		else
			local row = {}
			for i = 1, sides do
				local a = yaw + (i - 1 + self:n(-0.22, 0.22) * (ring.ja or 1)) / sides * TAU
				local rr = r * (1 + self:n(-(ring.j or 0), ring.j or 0))
				local hh = h + self:n(-(ring.jh or 0), ring.jh or 0)
				row[i] = center + Vector3.new(math.cos(a) * rr, hh, math.sin(a) * rr)
			end
			rows[k] = row
		end
	end
	local mid = center + Vector3.new(0, o.mid or 0, 0)
	local function face(a, b, cc, k)
		local n = (b - a):Cross(cc - a)
		if n.Magnitude < 1e-6 then
			return
		end
		local fc = (a + b + cc) / 3
		n = n.Unit
		if n:Dot(fc - mid) < 0 then
			n = -n
		end
		local col, mat = colorFn(fc, n, k)
		self:tri(a, b, cc, col, mat or o.mat, o.thick)
	end
	for k = 1, #rows - 1 do
		local A, B = rows[k], rows[k + 1]
		if #A == 1 and #B == 1 then
			continue
		end
		for i = 1, sides do
			local j = i % sides + 1
			if #A == 1 then
				face(A[1], B[i], B[j], k)
			elseif #B == 1 then
				face(A[i], A[j], B[1], k)
			else
				face(A[i], B[i], B[j], k)
				face(A[i], B[j], A[j], k)
			end
		end
	end
	return rows
end

-- Cristal: prisma cuadrado con punta piramidal, de `base` hacia `dir`.
function Ctx:shard(base, dir, len, w, color, material)
	dir = dir.Unit
	local body = len * 0.72
	local cf = along(base + dir * (body / 2), dir)
	self:part("Part", cf, Vector3.new(body, w, w), color, material)
	local top = base + dir * body
	local y, z = cf.YVector * (w / 2), cf.ZVector * (w / 2)
	local corners = { top + y + z, top - y + z, top - y - z, top + y - z }
	local apex = base + dir * len
	local tip = shade(color, 0.12)
	for i = 1, 4 do
		self:tri(apex, corners[i], corners[i % 4 + 1], tip, material, math.min(w * 0.12, 0.12))
	end
end

----------------------------------------------------------------------
-- ARBOLES
----------------------------------------------------------------------

-- Frutas pequenas sobre la superficie de unas copas (bolas: {pos, d}).
local function fruitsOn(c, crowns, count, color)
	for _ = 1, count do
		local crown = crowns[c:i(1, #crowns)]
		local a = c:n(0, TAU)
		local lift = c:n(-0.35, 0.55)
		local dir = Vector3.new(math.cos(a) * math.sqrt(1 - lift * lift), lift, math.sin(a) * math.sqrt(1 - lift * lift))
		c:ball(crown[1] + dir * crown[2] * 0.47, c:n(0.65, 0.95), vary(color, c.rng, 0.05))
	end
end

-- Roble de copa redonda: tronco con base ancha, dos o tres ramas y una
-- copa de bolas (una grande arriba y una al final de cada rama).
-- opts: height, fruit (true o Color3), leaves (Color3)
local function roble(c, o)
	local h = o.height or c:n(4.2, 6.2)
	local d = c:n(1.1, 1.5)
	local bark = c:col("trunk")
	c:cyl(CFrame.new(0, h / 2, 0), h, d, bark)
	c:cyl(CFrame.new(0, 0.3, 0), 0.6, d * 1.5, shade(bark, -0.08))
	local crowns = {}
	local branches = c:i(2, 3)
	local a0 = c:n(0, TAU)
	for i = 1, branches do
		local a = a0 + i / branches * TAU + c:n(-0.4, 0.4)
		local r = c:n(1.7, 2.5)
		local tip = flat(a, r, h + c:n(0.6, 1.6))
		c:rod(Vector3.new(0, h * c:n(0.62, 0.82), 0), tip, d * 0.55, bark)
		local size = c:n(3.8, 5.2)
		table.insert(crowns, { tip + Vector3.new(0, size * 0.18, 0), size })
	end
	local main = c:n(5.8, 7.4)
	table.insert(crowns, { Vector3.new(c:n(-0.4, 0.4), h + main * 0.45, c:n(-0.4, 0.4)), main })
	if c.detail >= 2 then
		local top = c:n(3, 4)
		table.insert(crowns, { crowns[#crowns][1] + Vector3.new(c:n(-0.8, 0.8), main * 0.42, c:n(-0.8, 0.8)), top })
	end
	local leaf = o.leaves or c:col("leaf", 0.03)
	for i, crown in ipairs(crowns) do
		-- Las bolas de abajo, un poco mas oscuras: da volumen.
		local k = crown[1].Y < h + main * 0.3 and -0.1 or 0.02 * i
		c:ball(crown[1], crown[2], vary(shade(leaf, k), c.rng, 0.03))
	end
	if o.fruit then
		local color = typeof(o.fruit) == "Color3" and o.fruit or c:col("fruit", 0.02)
		fruitsOn(c, crowns, c.detail >= 2 and c:i(6, 10) or 4, color)
	end
end

--[[
	Las FORMAS del pino (04/11/2026, el lobby campamento: "crea variantes
	de pinos para que no todo se vea igual"). Sin `form` sale el de
	siempre. esbelto = abeto alto y angosto de muchos pisos; ancho = bajo y
	tupido; joven = pequeño; copa = pino piñonero (aparte, pinoCopa).
	`leaf` cambia el verde de las ramas.
]]
local PINE_FORMS = {
	esbelto = { tiers = { 4, 5 }, radius = { 2.2, 2.8 }, height = { 13, 16 } },
	ancho = { tiers = { 3, 3 }, radius = { 4.6, 5.4 }, height = { 8, 10 } },
	joven = { tiers = { 2, 3 }, radius = { 2.2, 2.8 }, height = { 5, 6.5 }, trunk = { 0.8, 1.2 } },
}

-- Pino piñonero: tronco alto y algo torcido, copa plana y ancha en dos
-- pisos, como una sombrilla.
local function pinoCopa(c, o)
	local trunkH = c:n(6, 8)
	local bark = c:col("trunk")
	local lean = Vector3.new(c:n(-0.8, 0.8), trunkH, c:n(-0.8, 0.8))
	c:rod(Vector3.zero, lean * 0.55, c:n(0.9, 1.1), bark)
	c:rod(lean * 0.55, lean, 0.8, bark)
	local leaf = o.leaf or c:col("leafDark", 0.03)
	local sides = c.detail >= 2 and 7 or 5
	local r = c:n(4.6, 5.6)
	c:cone(lean - Vector3.new(0, 0.8, 0), UP, r, 2.4, sides, shade(leaf, -0.06), { yaw = c:n(0, TAU) })
	c:cone(lean + Vector3.new(c:n(-0.6, 0.6), 0.9, c:n(-0.6, 0.6)), UP, r * 0.7, 2, sides, leaf, { yaw = c:n(0, TAU) })
end

-- Pino: conos facetados en pisos, del ancho al angosto. Con nieve: cada
-- piso lleva su gorro blanco. opts: tiers, snow, height, form, leaf
local function pino(c, o)
	if o.form == "copa" then
		return pinoCopa(c, o)
	end
	local f = PINE_FORMS[o.form or ""]
	local tiers = o.tiers or (f and c:i(f.tiers[1], f.tiers[2])) or c:i(3, 4)
	local trunkH = f and f.trunk and c:n(f.trunk[1], f.trunk[2]) or c:n(1.4, 2.2)
	c:cyl(CFrame.new(0, (trunkH + 1) / 2, 0), trunkH + 1, c:n(0.8, 1.1), c:col("trunk"))
	local radius = f and c:n(f.radius[1], f.radius[2]) or c:n(3.4, 4.3)
	local tierH = (o.height or (f and c:n(f.height[1], f.height[2])) or c:n(9, 12)) / (tiers * 0.62 + 0.5)
	local sides = c.detail >= 2 and 7 or 5
	local leaf = o.leaf or c:col("leafDark", 0.03)
	local snow = o.snow
	if snow == nil then
		snow = c.pal.snowy == true
	end
	local white = c:col("snow", 0.02)
	local y = trunkH
	for k = 1, tiers do
		local f = 1 - (k - 1) / (tiers + 0.4)
		local r = radius * f
		local hk = tierH * (1 - (k - 1) * 0.1)
		local yaw = c:n(0, TAU)
		local col = vary(shade(leaf, (k - 1) * 0.05), c.rng, 0.02)
		c:cone(Vector3.new(0, y, 0), UP, r, hk, sides, col, { yaw = yaw, jitter = snow and 0 or 0.08 })
		if snow then
			-- El gorro cubre la parte de arriba de cada piso; el piso de
			-- encima tapa su punta, asi que se ve una franja de nieve sobre
			-- el borde verde, como ramas cargadas.
			local part = 0.64
			c:cone(Vector3.new(0, y + hk * (1 - part), 0), UP, r * part * 1.08, hk * part + 0.05, sides, white, { yaw = yaw })
		end
		y += hk * 0.58
	end
end

-- Abeto nevado: un pino con nieve siempre.
local function abeto(c, o)
	local copy = table.clone(o)
	copy.snow = true
	copy.tiers = copy.tiers or c:i(4, 5)
	pino(c, copy)
end

-- Cipres: alto y angosto, con forma de llama (dos conos unidos por el
-- anillo mas ancho, abajo de la mitad). opts: height
local function cipres(c, o)
	local h = o.height or c:n(8.5, 11.5)
	c:cyl(CFrame.new(0, 0.7, 0), 1.4, 0.6, c:col("trunk"))
	local r = c:n(1.7, 2.2)
	local leaf = c:col("leafDark", 0.03)
	local belly = 1 + h * c:n(0.24, 0.32)
	local sides = c.detail >= 2 and 7 or 5
	local yaw = c:n(0, TAU)
	local tip = Vector3.new(c:n(-0.3, 0.3), 0, c:n(-0.3, 0.3))
	c:cone(Vector3.new(0, belly, 0), -UP, r, belly - 0.9, sides, shade(leaf, -0.06), { yaw = yaw })
	c:cone(Vector3.new(0, belly, 0), UP, r, h - belly, sides, leaf, { yaw = yaw, tip = tip })
	if c.detail >= 3 then
		local r2 = r * 0.82
		c:cone(Vector3.new(0, belly + 0.4, 0), UP, r2, (h - belly) * 0.96, sides, shade(leaf, 0.06), { yaw = yaw + math.pi / sides, tip = tip })
	end
end

-- Abedul: tronco blanco con marcas oscuras, delgado, y una copa alta
-- de bolas verde claro (ovalada, como los abedules de verdad).
local function abedul(c, o)
	local h = o.height or c:n(7.5, 10.5)
	local white = vary(rgb(236, 232, 224), c.rng, 0.02)
	c:cyl(CFrame.new(0, h / 2, 0), h, 0.75, white)
	local dark = rgb(54, 50, 52)
	for _ = 1, (c.detail >= 2 and c:i(6, 9) or 4) do
		local a = c:n(0, TAU)
		c:block(CFrame.new(flat(a, 0.36, c:n(0.6, h - 1.5))) * outward(a), Vector3.new(c:n(0.25, 0.5), c:n(0.1, 0.18), 0.08), dark)
	end
	for _ = 1, 2 do
		local a = c:n(0, TAU)
		local from = Vector3.new(0, h * c:n(0.55, 0.75), 0)
		c:rod(from, from + flat(a, c:n(1, 1.5), c:n(0.9, 1.4)), 0.22, white)
	end
	local leaf = shade(c:col("leaf", 0.03), 0.12)
	local n = c.detail >= 2 and c:i(5, 7) or 3
	for k = 1, n do
		local t = (k - 1) / math.max(n - 1, 1)
		local d = c:n(2.2, 3) * (1 - math.abs(t - 0.4) * 0.55)
		local pos = Vector3.new(c:n(-0.9, 0.9), h - 1.4 + t * 4.4, c:n(-0.9, 0.9))
		c:ball(pos, d, vary(shade(leaf, t * 0.08 - 0.04), c.rng, 0.04))
	end
end

-- Sauce lloron: tronco grueso, cupula ancha que cae por los bordes y
-- una cortina de tiras colgando casi hasta el suelo.
local function sauce(c, o)
	local h = o.height or c:n(4.2, 5.2)
	local bark = c:col("trunk")
	c:cyl(CFrame.new(0, h / 2, 0), h, 1.5, bark)
	c:cyl(CFrame.new(0, 0.3, 0), 0.6, 2.2, shade(bark, -0.08))
	local leaf = shade(c:col("leaf", 0.03), 0.04)
	local top = Vector3.new(0, h + 1.6, 0)
	c:ball(top, c:n(5.6, 6.4), leaf)
	local ring = c.detail >= 2 and 7 or 5
	local a0 = c:n(0, TAU)
	for i = 1, ring do
		local a = a0 + i / ring * TAU
		c:ball(top + flat(a, 2.5, -0.9), c:n(3, 3.6), vary(shade(leaf, -0.05), c.rng, 0.03))
	end
	local strands = c.detail >= 3 and 26 or (c.detail == 2 and 18 or 10)
	for i = 1, strands do
		local a = a0 + i / strands * TAU + c:n(-0.08, 0.08)
		local r = c:n(3, 3.7)
		local start = top + flat(a, r, -1.4)
		local tip = flat(a, r + c:n(0.3, 0.8), c:n(0.6, 1.8))
		c:beam(start, tip, c:n(0.55, 0.8), 0.28, vary(i % 2 == 0 and leaf or shade(leaf, -0.1), c.rng, 0.03))
	end
end

-- Palmera: tronco curvo por anillos, hojas largas que caen (cada hoja
-- son cuatro triangulos) y cocos. opts: height, leaves (cuantas)
local function palmera(c, o)
	local h = o.height or c:n(8.5, 11.5)
	local lean = c:n(1.2, 3.2)
	local la = c:n(0, TAU)
	local segs = c.detail >= 2 and 7 or 4
	local barkA, barkB = c:own("tropical", "trunk", 0.02), nil
	barkB = shade(barkA, -0.12)
	local prev = Vector3.new()
	for i = 1, segs do
		local t = i / segs
		local p = Vector3.new(math.cos(la) * lean * t * t, h * t, math.sin(la) * lean * t * t)
		c:rod(prev, p, 1.15 - 0.4 * t, i % 2 == 0 and barkA or barkB, nil, 0.25)
		prev = p
	end
	local top = prev
	local leaves = o.leaves or c:i(6, 8)
	local a0 = c:n(0, TAU)
	for i = 1, leaves do
		local a = a0 + i / leaves * TAU + c:n(-0.18, 0.18)
		local dir = flat(a, 1)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local len = c:n(4.6, 6.2)
		local p1 = top + dir * len * 0.48 + Vector3.new(0, c:n(0.6, 1.3), 0)
		local p2 = top + dir * len + Vector3.new(0, -c:n(1.4, 2.8), 0)
		local w = c:n(1.05, 1.45)
		local l1 = p1 + side * w - Vector3.new(0, 0.35, 0)
		local r1 = p1 - side * w - Vector3.new(0, 0.35, 0)
		local col = c:own("tropical", "leaf", 0.04)
		c:tri(top, p1, l1, col)
		c:tri(p1, p2, l1, col)
		local col2 = shade(col, -0.1)
		c:tri(top, p1, r1, col2)
		c:tri(p1, p2, r1, col2)
	end
	c:ball(top, 1.1, shade(barkA, -0.2))
	for _ = 1, c:i(2, 4) do
		local a = c:n(0, TAU)
		c:ball(top + flat(a, 0.55, -0.55), 0.8, vary(rgb(120, 86, 54), c.rng, 0.05))
	end
end

-- Cerezo (sakura): tronco oscuro torcido, ramas abiertas con racimos de
-- flores rosas, y petalos caidos en el suelo.
local function cerezo(c, o)
	local bark = c:own("sakura", "trunk", 0.03)
	local h = o.height or c:n(3.2, 4.4)
	local mid = Vector3.new(c:n(-0.5, 0.5), h, c:n(-0.5, 0.5))
	c:rod(Vector3.new(), mid, 1.1, bark)
	c:cyl(CFrame.new(0, 0.25, 0), 0.5, 1.6, shade(bark, -0.1))
	local branches = c:i(3, 4)
	local a0 = c:n(0, TAU)
	local clusters = {}
	for i = 1, branches do
		local a = a0 + i / branches * TAU + c:n(-0.3, 0.3)
		local tip = mid + flat(a, c:n(2.2, 3.3), c:n(1.6, 2.8))
		c:rod(mid, tip, 0.55, bark)
		table.insert(clusters, tip)
	end
	table.insert(clusters, mid + Vector3.new(0, c:n(3, 3.8), 0))
	for _, at in ipairs(clusters) do
		local n = c.detail >= 2 and 3 or 2
		for k = 1, n do
			local d = c:n(2.4, 3.4)
			local off = k == 1 and Vector3.new(0, 0.4, 0) or Vector3.new(c:n(-1.1, 1.1), c:n(-0.2, 0.9), c:n(-1.1, 1.1))
			c:ball(at + off, d, c:own("sakura", "leaf", 0.03))
		end
	end
	if c.detail >= 2 then
		c.noShadow = true
		for _ = 1, c:i(8, 14) do
			local a, r = c:n(0, TAU), c:n(0.8, 4.5)
			c:block(CFrame.new(flat(a, r, 0.03)) * CFrame.Angles(0, c:n(0, TAU), 0), Vector3.new(0.32, 0.05, 0.22), c:own("sakura", "leaf", 0.05))
		end
		c.noShadow = false
	end
end

-- Arbol low poly: tronco que se ahorquilla y copa facetada (un
-- icosaedro abollado y girado), cada cara de un verde un poco distinto,
-- con un bulto mas chico al lado para romper la silueta.
local function arbolFacetas(c, o)
	local h = o.height or c:n(3.8, 5.2)
	local bark = c:col("trunk")
	c:cyl(CFrame.new(0, h / 2, 0), h, c:n(0.9, 1.2), bark)
	local fork = Vector3.new(0, h * 0.7, 0)
	local side = c:n(0, TAU)
	c:rod(fork, fork + flat(side, 1.3, 1.6), 0.5, bark)
	local r = c:n(3.1, 3.9)
	local leaf = c:col("leaf", 0.03)
	local center = Vector3.new(0, h + r * 0.62, 0)
	local function faces(_, n)
		-- Las caras que miran arriba, mas claras: luz de mediodia.
		return vary(shade(leaf, n.Y * 0.1), c.rng, 0.04)
	end
	c:blob(center, Vector3.new(r, r * c:n(0.85, 1.05), r), 0.2, faces, { low = c.detail <= 1, tumble = true })
	if c.detail >= 2 then
		local r2 = r * c:n(0.5, 0.62)
		c:blob(center + flat(side, r * 0.72, -r * 0.2), Vector3.new(r2, r2 * 0.9, r2), 0.15, faces, { low = c.detail == 2, tumble = true })
	end
end

-- Arbol de cubos (voxel): tronco de bloque y copa redondeada de cubos
-- en capas (abajo sin algunas esquinas, en medio lleno, arriba en cruz).
local function arbolCubos(c, o)
	local h = o.height or c:n(3.6, 5)
	local bark = c:col("trunk")
	c:block(CFrame.new(0, h / 2, 0), Vector3.new(1.4, h, 1.4), bark)
	local cube = c:n(2, 2.4)
	local leaf = c:col("leaf", 0.03)
	local cubes = {}
	local function put(x, y, z, k)
		local p = Vector3.new(x * cube, h + cube * (y - 0.5), z * cube)
		c:block(CFrame.new(p), Vector3.new(cube, cube, cube), vary(shade(leaf, k), c.rng, 0.06))
		table.insert(cubes, p)
	end
	for x = -1, 1 do
		for z = -1, 1 do
			local corner = x ~= 0 and z ~= 0
			local edge = (x == 0) ~= (z == 0)
			if not (corner and c:chance(0.5)) then
				put(x, 1, z, -0.08)
			end
			put(x, 2, z, 0)
			if not corner and not (edge and c:chance(0.25)) then
				put(x, 3, z, 0.08)
			end
		end
	end
	if c:chance(0.6) then
		put(0, 4, 0, 0.14)
	end
	if o.fruit or c:chance(0.3) then
		local fruit = c:col("fruit", 0.03)
		for _ = 1, c:i(3, 5) do
			local p = cubes[c:i(1, #cubes)]
			local dir = flat(c:pick({ 0, math.pi / 2, math.pi, math.pi * 1.5 }), 1)
			c:block(CFrame.new(p + dir * (cube * 0.55) + Vector3.new(0, c:n(-0.4, 0.4), 0)), Vector3.new(0.6, 0.6, 0.6), fruit)
		end
	end
end

-- Arbol seco: ramas que se abren en dos o tres, cada vez mas finas.
local function arbolSeco(c, o)
	local bark = c:col("deadwood", 0.03)
	local function branch(from, dir, len, d, depth)
		local to = from + dir * len
		c:rod(from, to, d, bark)
		if depth <= 0 then
			return
		end
		local n = depth >= 2 and c:i(2, 3) or 2
		local a0 = c:n(0, TAU)
		for i = 1, n do
			local a = a0 + i / n * TAU + c:n(-0.5, 0.5)
			local tilt = c:n(0.4, 0.8)
			local nd = (dir * math.cos(tilt) + flat(a, math.sin(tilt)) + Vector3.new(0, 0.2, 0)).Unit
			branch(to, nd, len * c:n(0.55, 0.72), d * 0.62, depth - 1)
		end
	end
	local depth = c.detail >= 2 and 3 or 2
	local lean = Vector3.new(c:n(-0.12, 0.12), 1, c:n(-0.12, 0.12)).Unit
	branch(Vector3.new(), lean, o.height or c:n(4, 5.5), c:n(0.9, 1.2), depth)
	c:cyl(CFrame.new(0, 0.25, 0), 0.5, 1.7, shade(bark, -0.1))
end

-- Baobab: tronco enorme y panzon, ramas cortas arriba y copas planas.
local function baobab(c, o)
	local h = o.height or c:n(6, 8)
	local bark = vary(rgb(176, 146, 124), c.rng, 0.04)
	local d = c:n(3.4, 4.2)
	c:cyl(CFrame.new(0, h / 2, 0), h, d, bark)
	c:cyl(CFrame.new(0, 0.6, 0), 1.2, d * 1.28, shade(bark, -0.06))
	c:cyl(CFrame.new(0, h * 0.45, 0), h * 0.35, d * 1.08, shade(bark, 0.04))
	local leaf = c:col("leaf", 0.03)
	local n = c:i(4, 6)
	local a0 = c:n(0, TAU)
	for i = 1, n do
		local a = a0 + i / n * TAU + c:n(-0.25, 0.25)
		local from = Vector3.new(0, h - 0.4, 0) + flat(a, d * 0.25)
		local tip = flat(a, c:n(2.4, 3.4), h + c:n(1.6, 3))
		c:rod(from, tip, c:n(0.7, 0.95), bark)
		local w = c:n(3.2, 4.4)
		c:disc(tip + Vector3.new(0, 0.3, 0), w, 0.9, vary(leaf, c.rng, 0.04))
		c:disc(tip + Vector3.new(0, 0.85, 0), w * 0.66, 0.6, vary(shade(leaf, 0.08), c.rng, 0.04))
	end
end

-- Arbol de viento (pino japones, bonsai): tronco en zigzag inclinado y
-- copas planas como nubes, en varios niveles.
local function arbolViento(c, o)
	local bark = c:col("trunk")
	local leaf = c:col("leafDark", 0.03)
	local dir = flat(c:n(0, TAU), 1)
	local p0 = Vector3.new()
	local p1 = Vector3.new(0, c:n(2.4, 3.2), 0) + dir * c:n(-0.6, 0.2)
	local p2 = p1 + dir * c:n(1.8, 2.6) + Vector3.new(0, c:n(1.4, 2), 0)
	local p3 = p2 - dir * c:n(1.2, 1.8) + Vector3.new(0, c:n(1.8, 2.4), 0)
	c:rod(p0, p1, 1.15, bark)
	c:rod(p1, p2, 0.9, bark)
	c:rod(p2, p3, 0.7, bark)
	local side = p1 + Vector3.new(0, 0.6, 0)
	local sideTip = side - dir * c:n(2.4, 3) + Vector3.new(0, 0.6, 0)
	c:rod(side, sideTip, 0.5, bark)
	local function pad(at, w)
		c:disc(at, w, 0.9, vary(leaf, c.rng, 0.04))
		c:disc(at + Vector3.new(c:n(-0.3, 0.3), 0.6, c:n(-0.3, 0.3)), w * 0.68, 0.7, vary(shade(leaf, 0.1), c.rng, 0.04))
	end
	pad(p2 + dir * 0.8 + Vector3.new(0, 0.3, 0), c:n(3.6, 4.6))
	pad(p3 + Vector3.new(0, 0.3, 0), c:n(3.2, 4))
	pad(sideTip + Vector3.new(0, 0.2, 0), c:n(2.6, 3.2))
end

-- Arbol de caramelo: palo a rayas, copa redonda de color dulce con un
-- anillo de bolitas de otro color. opts: colors = {Color3, Color3}
local function arbolCaramelo(c, o)
	local h = o.height or c:n(4.5, 6)
	local a = c:own("pastel", "candy", 0.02)
	local b = c:own("pastel", "candy", 0.02)
	local white = rgb(252, 250, 255)
	local segs = math.floor(h / 0.7)
	for i = 1, segs do
		c:cyl(CFrame.new(0, (i - 0.5) * (h / segs), 0), h / segs, 0.7, i % 2 == 0 and white or a)
	end
	local d = c:n(4.4, 5.6)
	local center = Vector3.new(0, h + d * 0.42, 0)
	c:ball(center, d, b)
	local n = c.detail >= 2 and 12 or 8
	for i = 1, n do
		c:ball(center + flat(i / n * TAU, d * 0.5), d * 0.2, i % 2 == 0 and white or a)
	end
	c:ball(center + Vector3.new(0, d * 0.52, 0), d * 0.22, a)
end

-- Piruleta gigante: disco de canto con anillos de colores (un remolino
-- de diana) sobre un palito.
local function piruleta(c, o)
	local h = o.height or c:n(3.5, 5)
	c:cyl(CFrame.new(0, h / 2, 0), h, 0.4, rgb(252, 250, 255))
	local d = c:n(3.6, 4.6)
	local cf = CFrame.new(0, h + d / 2 - 0.2, 0)
	local a = c:own("pastel", "candy", 0.02)
	local b = c:own("pastel", "candy", 0.02)
	local rings = c.detail >= 2 and 5 or 3
	for i = 0, rings - 1 do
		local k = 1 - i / rings
		c:coin(cf, d * k, 0.6 + i * 0.05, i % 2 == 0 and a or (i % 4 == 1 and rgb(252, 250, 255) or b))
	end
end

-- Seta gigante: tallo crema, sombrero facetado de color con lunares
-- blancos y laminas debajo. Brilla con glow (noche, cueva).
local function setaGigante(c, o)
	local h = o.height or c:n(4.5, 6.5)
	local cream = vary(rgb(246, 236, 214), c.rng, 0.02)
	c:cyl(CFrame.new(0, h / 2, 0), h, c:n(1.4, 1.8), cream)
	c:ball(Vector3.new(0, 0.7, 0), 2.2, cream)
	local r = c:n(3.4, 4.4)
	local cap = c:col("mushroom", 0.03)
	local mat = c.glow and NEON or SMOOTH
	c:disc(Vector3.new(0, h, 0), r * 1.9, 0.35, vary(rgb(232, 210, 186), c.rng, 0.02))
	local sides = c.detail >= 2 and 9 or 6
	local capH = c:n(2, 2.8)
	local ring, apex = c:cone(Vector3.new(0, h, 0), UP, r, capH, sides, cap, { mat = mat })
	local spots = c.detail >= 2 and c:i(5, 8) or 3
	for _ = 1, spots do
		local i = c:i(1, sides)
		local p = (apex + ring[i] + ring[i % sides + 1]) / 3
		p = p + (ring[i] + ring[i % sides + 1] - apex * 2) * c:n(-0.15, 0.15)
		c:ball(p, c:n(0.6, 1), rgb(252, 252, 255), c.glow and NEON or SMOOTH)
	end
end

-- Arbol de cristal: tronco oscuro que se abre en ramas, y racimos de
-- cristales en las puntas. Con glow, los cristales son neon.
local function arbolCristal(c, o)
	local h = o.height or c:n(3.5, 4.5)
	local bark = c:col("rockDark", 0.03)
	local top = Vector3.new(c:n(-0.3, 0.3), h, c:n(-0.3, 0.3))
	c:rod(Vector3.new(), top, 0.8, bark)
	c:cyl(CFrame.new(0, 0.25, 0), 0.5, 1.3, shade(bark, -0.1))
	local col = c:col("crystal", 0.02)
	local mat = c.glow and NEON or GLASS
	local ends = { top + Vector3.new(0, 0.4, 0) }
	local branches = c.detail >= 2 and 3 or 2
	local a0 = c:n(0, TAU)
	for i = 1, branches do
		local a = a0 + i / branches * TAU + c:n(-0.3, 0.3)
		local tip = top + flat(a, c:n(1.6, 2.4), c:n(0.8, 1.6))
		c:rod(top - Vector3.new(0, 0.4, 0), tip, 0.4, bark)
		table.insert(ends, tip)
	end
	for k, at in ipairs(ends) do
		local n = k == 1 and (c.detail >= 2 and 3 or 2) or 2
		for i = 1, n do
			local a = c:n(0, TAU)
			local tilt = (k == 1 and i == 1) and 0.05 or c:n(0.25, 0.8)
			local dir = Vector3.new(math.cos(a) * math.sin(tilt), math.cos(tilt), math.sin(a) * math.sin(tilt))
			local len = (k == 1 and i == 1) and c:n(3.4, 4.4) or c:n(1.6, 2.8)
			c:shard(at - dir * 0.3, dir, len, len * c:n(0.24, 0.3), vary(col, c.rng, 0.04), mat)
		end
	end
end

-- Bambu: canas verdes con nudos y hojitas, en grupo.
local function bambu(c, o)
	local n = o.count or (c.detail >= 2 and c:i(5, 7) or 3)
	local green = c:own("bosque", "cactus", 0.03)
	for _ = 1, n do
		local base = flat(c:n(0, TAU), c:n(0, 1.3))
		local h = c:n(6, 10)
		local lean = Vector3.new(c:n(-0.08, 0.08), 1, c:n(-0.08, 0.08)).Unit
		local col = vary(shade(green, 0.08), c.rng, 0.05)
		local top = base + lean * h
		c:rod(base, top, 0.55, col)
		local nodes = math.floor(h / 1.6)
		for k = 1, nodes do
			local p = base + lean * (k * 1.6)
			c:cyl(CFrame.new(p) * CFrame.Angles(lean.Z, 0, -lean.X), 0.16, 0.68, shade(col, -0.15))
			if c.detail >= 2 and k >= nodes - 2 and c:chance(0.7) then
				local a = c:n(0, TAU)
				c:tri(p, p + flat(a, 1.4, 0.5), p + flat(a + 0.35, 0.9, 0.1), vary(c:own("bosque", "leaf", 0.03), c.rng, 0.03))
			end
		end
	end
end

----------------------------------------------------------------------
-- PLANTAS
----------------------------------------------------------------------

-- Una hoja de pasto: un triangulo (una cuna fina) que se abre hacia
-- afuera desde la base.
local function blade(c, at, a, h, w, lean, color)
	c:wedge(CFrame.new(at) * outward(a) * CFrame.Angles(-lean, 0, 0) * CFrame.new(0, h / 2, 0), Vector3.new(0.08, h, w), color)
end

-- Mata de pasto. opts: count, height
local function pasto(c, o)
	c.noShadow = true
	local n = o.count or (c.detail >= 3 and c:i(14, 18) or (c.detail == 2 and c:i(9, 13) or c:i(5, 7)))
	local hmax = o.height or c:n(1.1, 1.9)
	local base = c:col("grass", 0.03)
	for _ = 1, n do
		local a = c:n(0, TAU)
		local at = flat(a, c:n(0, 0.65))
		local col = vary(shade(base, c:n(-0.08, 0.1)), c.rng, 0.03)
		blade(c, at, a + c:n(-0.6, 0.6), hmax * c:n(0.5, 1), c:n(0.22, 0.34), c:n(0.08, 0.38), col)
	end
end

-- Espigas: pasto alto con cabezas doradas (trigo, avena).
local function espigas(c, o)
	c.noShadow = true
	local grass = c:col("grass", 0.03)
	local head = vary(rgb(234, 198, 112), c.rng, 0.04)
	for _ = 1, (c.detail >= 2 and c:i(6, 9) or 4) do
		local a = c:n(0, TAU)
		blade(c, flat(a, c:n(0, 0.5)), a, c:n(1.2, 2), c:n(0.22, 0.3), c:n(0.1, 0.35), vary(grass, c.rng, 0.04))
	end
	for _ = 1, (c.detail >= 2 and c:i(6, 10) or 4) do
		local a = c:n(0, TAU)
		local base = flat(a, c:n(0, 0.6))
		local top = base + flat(a, c:n(0.2, 0.8), c:n(2.4, 3.4))
		c:beam(base, top, 0.08, 0.08, shade(head, -0.2))
		local dir = (top - base).Unit
		c:beam(top, top + dir * 0.75, 0.24, 0.2, vary(head, c.rng, 0.04))
	end
end

-- Arbusto: bolas juntas de verdes distintos; a veces con bayas o flores.
-- opts: berries (true/false), flowers (true/false)
local function arbusto(c, o)
	local leaf = c:col("leaf", 0.03)
	local main = c:n(2.6, 3.4)
	c:ball(Vector3.new(0, main * 0.36, 0), main, leaf)
	local balls = { { Vector3.new(0, main * 0.36, 0), main } }
	for _ = 1, (c.detail >= 2 and c:i(3, 5) or 2) do
		local d = c:n(1.7, 2.5)
		local p = flat(c:n(0, TAU), c:n(0.9, 1.5), d * 0.34)
		c:ball(p, d, vary(shade(leaf, c:n(-0.12, 0.06)), c.rng, 0.03))
		table.insert(balls, { p, d })
	end
	local extra = o.berries
	if extra == nil then
		extra = c:chance(0.4)
	end
	if extra then
		local color = o.flowers and c:col("flower", 0.03) or c:col("fruit", 0.03)
		fruitsOn(c, balls, c.detail >= 2 and c:i(6, 10) or 4, color)
	end
end

-- Arbusto facetado: bulto low poly redondeado, con base plana.
local function arbustoFacetas(c, o)
	local leaf = c:col("leaf", 0.03)
	local r = c:n(1.8, 2.5)
	local function faces(_, n)
		return vary(shade(leaf, n.Y * 0.14 - 0.1), c.rng, 0.07)
	end
	c:blob(Vector3.new(0, r * 0.45, 0), Vector3.new(r, r * 0.85, r * c:n(0.8, 1)), 0.2, faces, { floor = 0, low = c.detail <= 1, tumble = true })
	if c.detail >= 2 and c:chance(0.6) then
		local r2 = r * c:n(0.5, 0.65)
		c:blob(flat(c:n(0, TAU), r * 0.85, r2 * 0.35), Vector3.new(r2, r2 * 0.85, r2), 0.18, faces, { floor = 0, low = true, tumble = true })
	end
end

--[[
	Seto (rehecho el 12/11/2026; el dueño: "mejora esos arbustos feos que
	solo son un rectángulo"). Antes, una caja verde con el lomo redondo.
	Ahora, voxel como el campamento: un alma oscura sin huecos, un zócalo de
	tierra y encima MATAS de cubos de varios verdes, cada una con su alto,
	un pelín girada y a veces con un brote encima; flores de cubitos.
	opts: length, flowers
]]
local function seto(c, o)
	local len = o.length or c:n(6, 10)
	local leaf = c:col("leafDark", 0.03)
	c:block(CFrame.new(0, 1, 0), Vector3.new(math.max(len - 0.4, 0.5), 2, 1.5), shade(leaf, -0.1))
	c:block(CFrame.new(0, 0.15, 0), Vector3.new(len, 0.3, 2.2), c:col("dirt", 0.03))
	local n = math.max(2, math.floor(len / 1.7 + 0.5))
	local step = len / n
	local tops = {}
	for i = 1, n do
		local x = -len / 2 + step * (i - 0.5) + c:n(-0.15, 0.15)
		local h = c:n(2.2, 2.9)
		local w = math.min(step * c:n(1.05, 1.3), len)
		c:block(CFrame.new(x, h / 2 + 0.1, c:n(-0.1, 0.1)) * CFrame.Angles(0, math.rad(c:n(-7, 7)), 0),
			Vector3.new(w, h, c:n(1.95, 2.3)), vary(shade(leaf, c:n(-0.07, 0.09)), c.rng, 0.04))
		table.insert(tops, { x = x, h = h })
		if c.detail >= 2 and c:chance(0.5) then
			local s = c:n(0.9, 1.3)
			c:block(CFrame.new(x + c:n(-0.4, 0.4), h + s * 0.3, c:n(-0.3, 0.3)) * CFrame.Angles(0, math.rad(c:n(0, 45)), 0),
				Vector3.new(s, s * 0.7, s), vary(shade(leaf, 0.11), c.rng, 0.04))
		end
	end
	if c.detail >= 2 and (o.flowers or c:chance(0.4)) then
		local col = c:col("flower", 0.02)
		for _ = 1, c:i(4, 8) do
			local side = c:pick({ -1, 1 })
			local t = tops[c:i(1, #tops)]
			c:block(CFrame.new(t.x + c:n(-0.6, 0.6), c:n(1, t.h - 0.3), side * 1.12) * CFrame.Angles(0, math.rad(45), 0), Vector3.new(0.34, 0.34, 0.34), col)
		end
	end
end

-- Topiario: maceta, tallo y una, dos o tres bolas recortadas.
local function topiario(c, o)
	local pot = vary(rgb(210, 112, 74), c.rng, 0.03)
	c:cyl(CFrame.new(0, 0.8, 0), 1.6, 2, pot)
	c:cyl(CFrame.new(0, 1.65, 0), 0.4, 2.35, shade(pot, 0.08))
	c:disc(Vector3.new(0, 1.82, 0), 1.9, 0.1, c:col("dirt", 0.03))
	local leaf = c:col("leafDark", 0.03)
	local balls = o.balls or c:i(1, 3)
	local y = 1.8
	c:cyl(CFrame.new(0, y + balls * 1.3, 0), balls * 2.6, 0.3, c:col("trunk"))
	for k = 1, balls do
		local d = 2.6 - (k - 1) * 0.5
		y += d * 0.5 + (k == 1 and 1.2 or 0.3)
		c:ball(Vector3.new(0, y, 0), d, vary(shade(leaf, (k - 1) * 0.05), c.rng, 0.03))
		y += d * 0.5
	end
end

-- Una margarita (tallo, petalos alrededor, centro amarillo).
local function daisy(c, at, h, petal)
	c:cyl(CFrame.new(at + Vector3.new(0, h / 2, 0)), h, 0.12, c:col("leafDark", 0.03))
	local head = at + Vector3.new(0, h, 0)
	local n = c.detail >= 2 and 9 or 6
	local a0 = c:n(0, TAU)
	for i = 1, n do
		local a = a0 + i / n * TAU
		c:block(CFrame.new(head) * outward(a) * CFrame.Angles(math.rad(14), 0, 0) * CFrame.new(0, 0, -0.27), Vector3.new(0.17, 0.05, 0.48), vary(petal, c.rng, 0.02))
	end
	c:ball(head + Vector3.new(0, 0.05, 0), 0.32, vary(rgb(255, 204, 60), c.rng, 0.03))
end

-- Margaritas: un manojo de 3 a 5. opts: count, color
local function margaritas(c, o)
	c.noShadow = true
	local petal = o.color or (c:chance(0.6) and rgb(252, 252, 255) or c:col("flower", 0.02))
	for _ = 1, (o.count or c:i(3, 5)) do
		daisy(c, flat(c:n(0, TAU), c:n(0, 0.9)), c:n(0.8, 1.5), petal)
	end
	for _ = 1, 3 do
		local a = c:n(0, TAU)
		blade(c, flat(a, 0.2), a, c:n(0.5, 0.8), 0.3, 0.6, c:col("grass", 0.04))
	end
end

-- Tulipanes: tallo, dos hojas largas y la copa de tres petalos.
local function tulipanes(c, o)
	c.noShadow = true
	local colors = { c:col("flower", 0.02), c:col("flower", 0.02) }
	for _ = 1, (o.count or c:i(3, 6)) do
		local at = flat(c:n(0, TAU), c:n(0, 1))
		local h = c:n(1.3, 2)
		local stem = c:col("leafDark", 0.03)
		c:cyl(CFrame.new(at + Vector3.new(0, h / 2, 0)), h, 0.13, stem)
		local a = c:n(0, TAU)
		blade(c, at, a, h * 0.6, 0.34, 0.28, shade(stem, 0.08))
		blade(c, at, a + math.pi, h * 0.5, 0.3, 0.32, shade(stem, 0.08))
		local head = at + Vector3.new(0, h + 0.15, 0)
		local col = c:pick(colors)
		for i = 1, 5 do
			local pa = a + i / 5 * TAU
			c:block(CFrame.new(head) * outward(pa) * CFrame.Angles(math.rad(-9), 0, 0) * CFrame.new(0, 0, -0.17), Vector3.new(0.3, 0.68, 0.09), vary(col, c.rng, 0.03))
		end
		c:ball(head + Vector3.new(0, -0.1, 0), 0.38, shade(col, -0.18))
	end
end

-- Girasol: tallo alto, hojas anchas y la flor mirando al frente (-Z).
local function girasol(c, o)
	local h = o.height or c:n(3, 4.2)
	local stem = c:col("leafDark", 0.03)
	local mid = Vector3.new(c:n(-0.2, 0.2), h * 0.55, c:n(-0.2, 0.2))
	local top = Vector3.new(0, h, -0.2)
	c:rod(Vector3.new(), mid, 0.26, stem)
	c:rod(mid, top, 0.24, stem)
	for i = 1, 2 do
		local y = h * (0.3 + i * 0.18)
		local a = (i == 1 and 0 or math.pi) + c:n(-0.4, 0.4)
		local p = Vector3.new(0, y, 0)
		local tip = p + flat(a, 1.3, 0.2)
		local side = flat(a + math.pi / 2, 0.45)
		local leaf = vary(shade(stem, 0.08), c.rng, 0.03)
		c:tri(p, tip, (p + tip) / 2 + side + Vector3.new(0, 0.2, 0), leaf)
		c:tri(p, tip, (p + tip) / 2 - side + Vector3.new(0, 0.2, 0), shade(leaf, -0.06))
	end
	local face = CFrame.new(top) * CFrame.Angles(math.rad(-c:n(8, 22)), 0, 0)
	c:coin(face * CFrame.new(0, 0, 0.1), 1.8, 0.16, shade(stem, 0.1))
	local petal = vary(rgb(255, 204, 48), c.rng, 0.03)
	local n = c.detail >= 2 and 14 or 9
	for i = 1, n do
		c:block(face * CFrame.Angles(0, 0, i / n * TAU) * CFrame.new(0, 1, 0), Vector3.new(0.38, 0.7, 0.07), vary(petal, c.rng, 0.03))
	end
	c:coin(face * CFrame.new(0, 0, -0.05), 1.3, 0.3, vary(rgb(110, 70, 40), c.rng, 0.03))
end

-- Parche de flores: muchas flores chiquitas de dos o tres colores.
local function flores(c, o)
	c.noShadow = true
	local colors = {}
	for k = 1, c:i(2, 3) do
		colors[k] = c:col("flower", 0.02)
	end
	local stem = c:col("leafDark", 0.03)
	local radius = o.radius or c:n(1.8, 2.6)
	for _ = 1, (o.count or (c.detail >= 2 and c:i(12, 18) or 7)) do
		local at = flat(c:n(0, TAU), math.sqrt(c:n(0, 1)) * radius)
		local h = c:n(0.4, 0.9)
		c:block(CFrame.new(at + Vector3.new(0, h / 2, 0)), Vector3.new(0.08, h, 0.08), stem)
		local col = vary(c:pick(colors), c.rng, 0.03)
		if c:chance(0.5) then
			c:ball(at + Vector3.new(0, h, 0), 0.34, col)
		else
			c:block(CFrame.new(at + Vector3.new(0, h, 0)) * CFrame.Angles(0, c:n(0, TAU), 0), Vector3.new(0.42, 0.12, 0.42), col)
		end
	end
end

-- Helecho: hojas largas que suben en arco y caen, cada una con
-- foliolos a los lados que se achican hacia la punta.
local function helecho(c, o)
	c.noShadow = true
	local leaf = shade(c:col("leafDark", 0.03), 0.06)
	local fronds = c.detail >= 3 and 9 or (c.detail == 2 and 7 or 5)
	local pairs_ = c.detail >= 2 and 5 or 3
	for i = 1, fronds do
		local a = i / fronds * TAU + c:n(-0.2, 0.2)
		local dir = flat(a, 1)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local len = c:n(2, 2.8)
		local rise = c:n(2, 2.8)
		local function at(s)
			return dir * (len * s) + Vector3.new(0, rise * (s * 1.8 - s * s * 1.3), 0)
		end
		local col = vary(shade(leaf, c:n(-0.05, 0.08)), c.rng, 0.03)
		for k = 1, pairs_ do
			local s = (k - 0.2) / pairs_
			local p = at(s)
			local t = (at(math.min(s + 0.05, 1)) - p).Unit
			local ll = 1.05 * (1 - s * 0.6)
			c:beam(p, p + side * ll + t * 0.35 + Vector3.new(0, 0.05, 0), 0.3, 0.05, col)
			c:beam(p, p - side * ll + t * 0.35 + Vector3.new(0, 0.05, 0), 0.3, 0.05, col)
		end
		c:beam(at(0), at(0.5), 0.12, 0.1, shade(col, -0.1))
		c:beam(at(0.5), at(1), 0.1, 0.08, shade(col, -0.1))
	end
end

-- Juncos y totoras: tallos altos, algunos con la cabeza cafe.
local function juncos(c, o)
	c.noShadow = true
	local green = c:col("leafDark", 0.03)
	local brown = vary(rgb(122, 78, 48), c.rng, 0.04)
	for _ = 1, (o.count or (c.detail >= 2 and c:i(6, 9) or 4)) do
		local base = flat(c:n(0, TAU), c:n(0, 0.8))
		local top = base + Vector3.new(c:n(-0.4, 0.4), c:n(2.8, 4.3), c:n(-0.4, 0.4))
		c:rod(base, top, 0.1, vary(green, c.rng, 0.04))
		if c:chance(0.6) then
			local dir = (top - base).Unit
			c:rod(top - dir * 1.3, top - dir * 0.4, 0.34, brown)
		end
	end
	for _ = 1, 4 do
		local a = c:n(0, TAU)
		blade(c, flat(a, 0.3), a, c:n(2.2, 3.2), 0.3, c:n(0.1, 0.3), shade(green, 0.06))
	end
end

-- Hongos: grupito de setas de sombrero facetado (con detail 1, de
-- discos), algunas con lunares. opts: count, glow
local function hongos(c, o)
	local glow = c.glow
	local count = o.count or c:i(2, 4)
	for k = 1, count do
		local at = k == 1 and Vector3.new() or flat(c:n(0, TAU), c:n(0.8, 1.3))
		local s = k == 1 and c:n(1, 1.3) or c:n(0.55, 0.9)
		local h = c:n(0.8, 1.1) * s
		local stem = vary(rgb(246, 236, 214), c.rng, 0.03)
		c:cyl(CFrame.new(at + Vector3.new(0, h / 2, 0)) * CFrame.Angles(c:n(-0.12, 0.12), 0, c:n(-0.12, 0.12)), h, 0.42 * s, stem)
		local cap = c:col("mushroom", 0.03)
		local mat = glow and NEON or SMOOTH
		local base = at + Vector3.new(0, h, 0)
		c:disc(base, 1.45 * s, 0.1 * s, shade(stem, -0.06))
		if c.detail >= 2 then
			local sides = k == 1 and 6 or 5
			local ring, apex = c:cone(base, UP, 0.78 * s, 0.72 * s, sides, cap, { mat = mat })
			if k == 1 then
				for i = 1, 2 do
					local j = (i * 3) % sides + 1
					local p = (apex + ring[j] + ring[j % sides + 1]) / 3
					c:ball(p, 0.2 * s, rgb(252, 252, 255), mat)
				end
			end
		else
			c:disc(base + Vector3.new(0, 0.12 * s, 0), 1.35 * s, 0.26 * s, cap, mat)
			c:disc(base + Vector3.new(0, 0.34 * s, 0), 0.8 * s, 0.24 * s, shade(cap, 0.06), mat)
		end
	end
end

-- Hojas caidas por el suelo (otono por defecto).
local function hojas(c, o)
	c.noShadow = true
	local radius = o.radius or c:n(2, 3)
	for _ = 1, (o.count or (c.detail >= 2 and c:i(14, 22) or 8)) do
		local at = flat(c:n(0, TAU), math.sqrt(c:n(0, 1)) * radius, 0.04)
		c:block(CFrame.new(at) * CFrame.Angles(c:n(-0.15, 0.15), c:n(0, TAU), c:n(-0.15, 0.15)), Vector3.new(0.5, 0.05, 0.3), c:own("otono", "leaf", 0.05))
	end
end

-- Monton de hojas: un monticulo facetado y hojas sueltas encima.
local function montonHojas(c, o)
	local base = c:own("otono", "leaf", 0.03)
	local r = c:n(1.5, 2.2)
	c:blob(Vector3.new(0, 0, 0), Vector3.new(r, r * 0.55, r), 0.15, function()
		return c:own("otono", "leaf", 0.05)
	end, { floor = 0, low = c.detail <= 1 })
	local copy = table.clone(o)
	copy.radius = r * 1.5
	copy.count = c.detail >= 2 and 10 or 5
	hojas(c, copy)
	if c:chance(0.5) then
		c:ball(Vector3.new(0, r * 0.5, 0), 0.4, shade(base, 0.1))
	end
end

-- Nenufares: hojas redondas flotando y una flor de loto.
local function nenufar(c, o)
	c.noShadow = true
	local green = c:own("bosque", "leaf", 0.03)
	local pads = o.count or c:i(2, 4)
	local flowerAt
	for i = 1, pads do
		local at = flat(c:n(0, TAU), i == 1 and 0 or c:n(1.4, 2.4), 0.05)
		local d = c:n(1.4, 2.4)
		c:disc(at, d, 0.08, vary(green, c.rng, 0.04))
		flowerAt = flowerAt or at
	end
	local petal = c:own("sakura", "flower", 0.02)
	local head = flowerAt + Vector3.new(0, 0.1, 0)
	for ring = 1, 2 do
		local n = ring == 1 and 8 or 6
		local tilt = ring == 1 and 28 or 56
		local a0 = c:n(0, TAU)
		for i = 1, n do
			local a = a0 + i / n * TAU
			c:block(CFrame.new(head) * outward(a) * CFrame.Angles(math.rad(tilt), 0, 0) * CFrame.new(0, 0, -0.34), Vector3.new(0.34, 0.06, 0.74) * (ring == 1 and 1 or 0.78), vary(shade(petal, (ring - 1) * 0.1), c.rng, 0.02))
		end
	end
	c:ball(head + Vector3.new(0, 0.14, 0), 0.34, rgb(255, 210, 70))
end

-- Lavanda: mata gris verdosa con varitas moradas.
local function lavanda(c, o)
	c.noShadow = true
	local sage = vary(rgb(132, 158, 126), c.rng, 0.04)
	c:ball(Vector3.new(0, 0.35, 0), 1.5, sage)
	c:ball(flat(c:n(0, TAU), 0.5, 0.3), 1.2, shade(sage, -0.06))
	local purple = c.explicit and c:col("flower", 0.03) or vary(rgb(150, 112, 214), c.rng, 0.04)
	for _ = 1, (c.detail >= 2 and c:i(12, 18) or 7) do
		local a = c:n(0, TAU)
		local base = flat(a, c:n(0, 0.45), 0.4)
		local top = base + flat(a, c:n(0.2, 0.7), c:n(1.4, 2.2))
		c:beam(base, top, 0.06, 0.06, sage)
		local dir = (top - base).Unit
		c:beam(top, top + dir * 0.6, 0.18, 0.18, vary(purple, c.rng, 0.04))
	end
end

-- Suculenta (roseta): tres coronas de hojas carnosas abiertas. opts: pot
local function suculenta(c, o)
	local y0 = 0
	if o.pot then
		local pot = vary(rgb(210, 112, 74), c.rng, 0.03)
		c:cyl(CFrame.new(0, 0.5, 0), 1, 1.8, pot)
		c:cyl(CFrame.new(0, 1.05, 0), 0.26, 2, shade(pot, 0.08))
		c:disc(Vector3.new(0, 1.05, 0), 1.7, 0.18, c:col("dirt", 0.03))
		y0 = 1
	end
	local green = c:own("bosque", "succulent", 0.03)
	local layers = { { 8, 1.25, 62 }, { 6, 0.95, 42 }, { 4, 0.65, 22 } }
	for li, layer in ipairs(layers) do
		local a0 = c:n(0, TAU)
		local col = shade(green, (li - 1) * 0.07)
		for i = 1, layer[1] do
			local a = a0 + i / layer[1] * TAU
			local len = layer[2] * c:n(0.9, 1.1)
			c:wedge(CFrame.new(0, y0 + 0.1 + (li - 1) * 0.12, 0) * outward(a) * CFrame.Angles(math.rad(layer[3]), 0, 0) * CFrame.new(0, 0.16, -len / 2), Vector3.new(0.48, 0.32, len), vary(col, c.rng, 0.03))
		end
	end
end

----------------------------------------------------------------------
-- CACTUS (desierto)
----------------------------------------------------------------------

-- Saguaro: cuerpo alto con costillas, brazos que suben y flor arriba.
local function saguaro(c, o)
	local h = o.height or c:n(5.5, 8)
	local green = c:own("desierto", "cactus", 0.03)
	local d = c:n(1.5, 1.9)
	c:cyl(CFrame.new(0, h / 2, 0), h, d, green)
	c:ball(Vector3.new(0, h, 0), d, green)
	if c.detail >= 2 then
		for i = 1, 6 do
			local a = i / 6 * TAU
			c:block(CFrame.new(flat(a, d * 0.45, h / 2)) * outward(a), Vector3.new(0.14, h * 0.96, 0.18), shade(green, -0.1))
		end
	end
	local arms = o.arms or c:i(1, 3)
	local a0 = c:n(0, TAU)
	for i = 1, arms do
		local a = a0 + i * (TAU / math.max(arms, 2)) + c:n(-0.3, 0.3)
		local y = h * c:n(0.35, 0.6)
		local out = c:n(1.4, 2)
		local up = c:n(1.6, 2.8)
		local ad = d * 0.68
		local elbow = flat(a, out, y)
		c:rod(Vector3.new(0, y, 0), elbow, ad, green)
		c:ball(elbow, ad, green)
		c:rod(elbow, elbow + Vector3.new(0, up, 0), ad, green)
		c:ball(elbow + Vector3.new(0, up, 0), ad, green)
	end
	if o.flower or c:chance(0.4) then
		c:ball(Vector3.new(0, h + d * 0.48, 0), 0.5, c:own("desierto", "flower", 0.03))
	end
end

-- Nopal: pencas redondas de canto, una sobre otra, con tunas rosas.
local function nopal(c, o)
	local green = c:own("desierto", "cactus", 0.03)
	local pads = {}
	local function pad(cf, d)
		c:coin(cf, d, 0.45, vary(green, c.rng, 0.04))
		table.insert(pads, { cf, d })
	end
	local base = CFrame.new(0, 1.2, 0) * CFrame.Angles(0, c:n(0, TAU), 0)
	pad(base, 2.6)
	local tiers = c.detail >= 2 and 2 or 1
	local current = { { base, 2.6 } }
	for _ = 1, tiers do
		local nextTier = {}
		for _, p in ipairs(current) do
			for _ = 1, c:i(1, 2) do
				local tilt = c:n(-0.6, 0.6)
				local d = p[2] * c:n(0.7, 0.85)
				local cf = p[1] * CFrame.Angles(0, c:n(-0.5, 0.5), tilt) * CFrame.new(0, p[2] * 0.42 + d * 0.38, 0)
				pad(cf, d)
				table.insert(nextTier, { cf, d })
			end
		end
		current = nextTier
	end
	local fruit = vary(rgb(232, 72, 128), c.rng, 0.04)
	for _ = 1, c:i(2, 5) do
		local p = pads[c:i(1, #pads)]
		local cf = p[1] * CFrame.Angles(0, 0, c:n(-0.9, 0.9)) * CFrame.new(0, p[2] * 0.5, 0)
		c:ball(cf.Position, 0.42, fruit)
	end
end

-- Cactus bola (biznaga): esferas con costillas y una corona de flores.
local function cactusBola(c, o)
	local green = c:own("desierto", "cactus", 0.03)
	for k = 1, (o.count or c:i(1, 3)) do
		local d = k == 1 and c:n(2.2, 2.8) or c:n(1.2, 1.8)
		local at = k == 1 and Vector3.new() or flat(c:n(0, TAU), c:n(1.5, 2))
		local center = at + Vector3.new(0, d * 0.4, 0)
		c:ball(center, d, vary(green, c.rng, 0.03))
		if c.detail >= 2 then
			for i = 1, 6 do
				local a = i / 6 * TAU
				c:block(CFrame.new(center + flat(a, d * 0.42)) * outward(a), Vector3.new(0.1, d * 0.7, 0.16), shade(green, -0.12))
			end
		end
		local petal = c:own("desierto", "flower", 0.03)
		for i = 1, 5 do
			c:block(CFrame.new(center + Vector3.new(0, d * 0.5, 0)) * outward(i / 5 * TAU) * CFrame.Angles(math.rad(35), 0, 0) * CFrame.new(0, 0, -0.18), Vector3.new(0.2, 0.06, 0.36), petal)
		end
	end
end

----------------------------------------------------------------------
-- ROCAS
----------------------------------------------------------------------

-- Roca facetada con base plana; con musgo, las caras de arriba verdes.
-- opts: radius, moss (true/false)
local function roca(c, o)
	local r = o.radius or c:n(1.4, 3)
	local squash = c:n(0.65, 1)
	local moss = o.moss
	if moss == nil then
		moss = c:chance(0.3)
	end
	local rock = c:col("rock", 0.03)
	local green = c:col("moss", 0.03)
	c:blob(Vector3.new(0, r * squash * 0.42, 0), Vector3.new(r * c:n(0.9, 1.2), r * squash, r * c:n(0.8, 1.05)), 0.2, function(_, n)
		if moss and n.Y > 0.62 and c:chance(0.85) then
			return vary(green, c.rng, 0.04)
		end
		return vary(shade(rock, n.Y * 0.08), c.rng, 0.04)
	end, { floor = 0, low = c.detail <= 1, tumble = true })
end

-- Piedritas sueltas: cada una son dos bloques chatos cruzados (asi sale
-- una piedra de ocho lados, sin aristas de dado).
local function piedras(c, o)
	for _ = 1, (o.count or (c.detail >= 2 and c:i(4, 7) or 3)) do
		local s = c:n(0.4, 1.2)
		local at = flat(c:n(0, TAU), c:n(0, 2), s * 0.2)
		local col = c:col("rock", 0.05)
		local turn = CFrame.new(at) * CFrame.Angles(c:n(-0.15, 0.15), c:n(0, TAU), c:n(-0.15, 0.15))
		c:block(turn, Vector3.new(s, s * 0.42, s * 0.75), col)
		if c.detail >= 2 or s > 0.8 then
			c:block(turn * CFrame.new(0, s * 0.06, 0) * CFrame.Angles(0, math.pi / 4, 0), Vector3.new(s * 0.82, s * 0.44, s * 0.62), vary(col, c.rng, 0.02))
		end
	end
end

-- Piedras apiladas (cairn): discos que se achican, un poco chuecos.
local function cairn(c, o)
	local y = 0
	local n = o.count or c:i(4, 6)
	local rock = c:col("rock", 0.03)
	for k = 1, n do
		local d = 2.2 * (1 - (k - 1) / (n + 1)) * c:n(0.85, 1.12)
		local h = c:n(0.45, 0.75)
		local cf = CFrame.new(c:n(-0.15, 0.15), y + h / 2, c:n(-0.15, 0.15)) * CFrame.Angles(c:n(-0.1, 0.1), c:n(0, TAU), c:n(-0.1, 0.1))
		c:cyl(cf, h, d, vary(shade(rock, c:n(-0.08, 0.06)), c.rng, 0.03))
		y += h * 0.9
	end
end

-- Pilar de roca (hoodoo): capas de arenisca de ocho lados (dos bloques
-- girados por capa), cuello delgado y sombrero ancho.
local function pilarRoca(c, o)
	local h = o.height or c:n(7, 11)
	local layers = c.detail >= 2 and c:i(5, 7) or 4
	local y = 0
	for k = 1, layers do
		local t = k / layers
		local w
		if k == layers then
			w = c:n(2.8, 3.4)
		else
			w = 3.2 - 1.5 * math.sin(t * math.pi * 0.85) + c:n(-0.2, 0.2)
		end
		local lh = h / layers * c:n(0.85, 1.15)
		local col = c:own("desierto", k % 2 == 0 and "rock" or "rockDark", 0.04)
		local yaw = c:n(0, TAU)
		local at = Vector3.new(c:n(-0.15, 0.15), y + lh / 2, c:n(-0.15, 0.15))
		c:block(CFrame.new(at) * CFrame.Angles(0, yaw, 0), Vector3.new(w, lh, w * c:n(0.85, 1)), col)
		if c.detail >= 2 then
			c:block(CFrame.new(at) * CFrame.Angles(0, yaw + math.pi / 4, 0), Vector3.new(w * 0.92, lh * 0.98, w * c:n(0.8, 0.95)), vary(col, c.rng, 0.02))
		end
		y += lh * 0.98
	end
end

-- Arco de roca natural: dos pilares y un arco de bloques. opts: span
local function arcoRoca(c, o)
	local span = o.span or c:n(7, 10)
	local ph = c:n(4, 6)
	local R = span / 2
	for _, side in ipairs({ -1, 1 }) do
		local y = 0
		for k = 1, 3 do
			local lh = ph / 3
			local w = 2.6 - k * 0.15 + c:n(-0.2, 0.2)
			c:block(CFrame.new(side * R + c:n(-0.15, 0.15), y + lh / 2, c:n(-0.2, 0.2)) * CFrame.Angles(0, c:n(-0.3, 0.3), 0), Vector3.new(w, lh * 1.05, 2.4), c:own("desierto", "rock", 0.04))
			y += lh
		end
	end
	local segs = c.detail >= 2 and 9 or 6
	local step = math.pi / segs
	for i = 0, segs - 1 do
		local th = (i + 0.5) * step
		local thick = c:n(1.7, 2.3)
		local pos = Vector3.new(math.cos(th) * R, ph + math.sin(th) * R * 0.85, 0)
		local len = 2 * R * math.sin(step / 2) * 1.25
		c:block(CFrame.new(pos) * CFrame.Angles(0, 0, th + math.pi / 2), Vector3.new(len, thick, 2.2 + c:n(-0.2, 0.2)), c:own("desierto", i % 2 == 0 and "rock" or "rockDark", 0.04))
	end
end

-- Racimo de cristales sobre una piedra. opts: count, glow
local function cristales(c, o)
	local col = c:col("crystal", 0.02)
	local mat = c.glow and NEON or GLASS
	c:blob(Vector3.new(0, 0.2, 0), Vector3.new(1.5, 0.7, 1.4), 0.15, function()
		return c:col("rockDark", 0.04)
	end, { floor = 0, low = true })
	local n = o.count or (c.detail >= 2 and c:i(5, 7) or 3)
	for i = 1, n do
		local a = c:n(0, TAU)
		local tilt = i == 1 and c:n(0, 0.1) or c:n(0.3, 0.75)
		local dir = Vector3.new(math.cos(a) * math.sin(tilt), math.cos(tilt), math.sin(a) * math.sin(tilt))
		local len = i == 1 and c:n(4, 5.5) or c:n(1.6, 3.4)
		c:shard(flat(a, i == 1 and 0 or 0.4, -0.3), dir, len, len * c:n(0.24, 0.32), vary(col, c.rng, 0.04), mat)
	end
end

-- Estalagmita: conos facetados de piedra (con hang = true cuelgan del
-- techo: estalactitas, con la base en y = 0 hacia abajo).
local function estalagmita(c, o)
	local down = o.hang == true
	local dir = down and -UP or UP
	local rock = c:col("rock", 0.03)
	local n = c.detail >= 2 and c:i(2, 4) or 1
	for k = 1, n do
		local main = k == 1
		local r = main and c:n(1.3, 1.9) or c:n(0.6, 1.1)
		local h = main and c:n(5, 8) or c:n(2, 4)
		local at = main and Vector3.new() or flat(c:n(0, TAU), c:n(1.4, 2.2))
		c:cone(at, dir, r, h, 6, function()
			return vary(shade(rock, c:n(-0.06, 0.08)), c.rng, 0.03)
		end, { jitter = 0.12, tip = Vector3.new(c:n(-0.2, 0.2), 0, c:n(-0.2, 0.2)) })
	end
end

local function estalactita(c, o)
	local copy = table.clone(o)
	copy.hang = true
	estalagmita(c, copy)
end

----------------------------------------------------------------------
-- PAISAJE
----------------------------------------------------------------------

-- Montana facetada: pico, dos anillos de laderas y la base. Con nieve
-- arriba (snow), roca en medio y pasto abajo (green = true).
-- opts: radius, height, snow, green
local function montana(c, o)
	local R = o.radius or c:n(13, 19)
	local H = o.height or R * c:n(0.95, 1.35)
	local snow = o.snow
	if snow == nil then
		snow = c.pal.snowy == true or c:chance(0.6)
	end
	local green = o.green
	if green == nil then
		green = c:chance(0.5)
	end
	local sides = c.detail >= 3 and 10 or (c.detail == 2 and 8 or 6)
	local rings = {
		{ 0, H, dx = c:n(-0.15, 0.15) * R, dz = c:n(-0.15, 0.15) * R },
		{ R * 0.28, H * 0.72, j = 0.2, jh = H * 0.06 },
		{ R * 0.6, H * 0.38, j = 0.15, jh = H * 0.05 },
		{ R, 0, j = 0.08 },
	}
	if c.detail <= 1 then
		table.remove(rings, 2)
	end
	local rock, dark = c:col("rock", 0.03), c:col("rockDark", 0.03)
	local white, grass = c:col("snow", 0.01), shade(c:col("grass", 0.03), -0.12)
	local line = c:n(0.55, 0.66)
	c:radial(Vector3.new(), rings, sides, function(fc, n)
		local t = fc.Y / H
		if snow and t > line then
			return vary(white, c.rng, 0.02)
		end
		if green and t < 0.25 then
			return vary(grass, c.rng, 0.04)
		end
		return vary(n.Y > 0.55 and rock or dark, c.rng, 0.04)
	end, { thick = 0.2 })
end

-- Cordillera: varias montanas en fila, la del medio la mas alta.
-- opts: count
local function cordillera(c, o)
	local n = o.count or c:i(3, 4)
	local x = 0
	local peaks = {}
	for i = 1, n do
		local center = (n + 1) / 2
		local k = 1 - math.abs(i - center) / n
		local R = c:n(10, 14) * (0.7 + k * 0.5)
		peaks[i] = { x = x, R = R, H = R * c:n(1, 1.3) * (0.75 + k * 0.4) }
		x += R * 1.15
	end
	local shift = x / 2 - peaks[n].R * 0.55
	local snow = o.snow
	if snow == nil then
		snow = c.pal.snowy == true or c:chance(0.6)
	end
	for i, p in ipairs(peaks) do
		local sub = c:sub(CFrame.new(p.x - shift, 0, c:n(-3, 3)), 1, { radius = p.R, height = p.H, snow = snow, green = o.green })
		sub.detail = (i == 1 or i == n) and 1 or c.detail
		montana(sub, sub.opts)
	end
end

-- Colina: domo suave de pasto, con matas y flores arriba (decor =
-- false para dejarla limpia). opts: radius, height, decor
local function colina(c, o)
	local R = o.radius or c:n(9, 14)
	local H = o.height or R * c:n(0.32, 0.45)
	local grass = c:col("grass", 0.03)
	c:radial(Vector3.new(), {
		{ 0, H },
		{ R * 0.4, H * 0.86, j = 0.1, jh = H * 0.04 },
		{ R * 0.75, H * 0.45, j = 0.1, jh = H * 0.05 },
		{ R, 0, j = 0.06 },
	}, c.detail >= 2 and 9 or 6, function(_, n)
		return vary(shade(grass, (n.Y - 0.8) * 0.18), c.rng, 0.035)
	end, { thick = 0.15 })
	if o.decor ~= false and c.detail >= 2 then
		for k = 1, c:i(2, 4) do
			local r = R * c:n(0, 0.32)
			local at = flat(c:n(0, TAU), r, H * (1 - 0.35 * r / R) - 0.2)
			local sub = c:sub(CFrame.new(at), c:n(0.7, 1))
			if k == 1 and c:chance(0.5) then
				flores(sub, sub.opts)
			else
				pasto(sub, sub.opts)
			end
		end
	end
end

-- Meseta: capas de arenisca (cada capa, tres bloques girados) con la
-- cima plana y rocas caidas al pie. opts: width, height
local function meseta(c, o)
	local w = o.width or c:n(10, 14)
	local layers = c:i(3, 4)
	local H = o.height or c:n(7, 10)
	local y = 0
	for k = 1, layers do
		local lh = H / layers * c:n(0.85, 1.15)
		local lw = w * (1 - (k - 1) * 0.08)
		local col = c:own("desierto", k % 2 == 0 and "rockDark" or "rock", 0.04)
		local yaw0 = c:n(0, TAU)
		for b = 1, 3 do
			c:block(CFrame.new(c:n(-0.4, 0.4), y + lh / 2, c:n(-0.4, 0.4)) * CFrame.Angles(0, yaw0 + b * 0.62, 0), Vector3.new(lw * c:n(0.78, 0.95), lh, lw * c:n(0.6, 0.8)), vary(col, c.rng, 0.02))
		end
		y += lh
	end
	if c.detail >= 2 then
		for _ = 1, c:i(2, 4) do
			local s = c:n(1, 2)
			c:block(CFrame.new(flat(c:n(0, TAU), w * 0.62, s * 0.4)) * CFrame.Angles(c:n(-0.3, 0.3), c:n(0, TAU), c:n(-0.3, 0.3)), Vector3.new(s, s * 0.8, s), c:own("desierto", "rock", 0.05))
		end
	end
end

-- Volcan: cono con crater de lava, rios de lava por las aristas y humo.
local function volcan(c, o)
	local R = o.radius or c:n(12, 16)
	local H = o.height or R * c:n(0.8, 1)
	local rock = vary(rgb(84, 70, 76), c.rng, 0.04)
	local lava = vary(rgb(255, 120, 40), c.rng, 0.03)
	local sides = c.detail >= 2 and 8 or 6
	local rows = c:radial(Vector3.new(), {
		{ 0, H * 0.82 },
		{ R * 0.2, H, j = 0.1, jh = H * 0.03 },
		{ R * 0.5, H * 0.56, j = 0.14, jh = H * 0.05 },
		{ R * 0.8, H * 0.2, j = 0.1, jh = H * 0.03 },
		{ R, 0, j = 0.06 },
	}, sides, function(_, n, k)
		if k == 1 then
			return lava, NEON
		end
		return vary(shade(rock, n.Y * 0.12), c.rng, 0.04)
	end, { thick = 0.2 })
	for _, i in ipairs({ 1, math.floor(sides / 2) + 1 }) do
		local lift = Vector3.new(0, 0.25, 0)
		local p = rows[2][i] + lift
		for k = 3, (c.detail >= 2 and 5 or 4) do
			local q = rows[k][i] + lift
			c:beam(p, q, 0.7, 0.25, lava, NEON)
			p = q
		end
	end
	c:disc(Vector3.new(0, H * 0.84, 0), R * 0.3, 0.15, lava, NEON)
	if o.smoke ~= false then
		for k = 1, (c.detail >= 2 and 4 or 2) do
			local b = c:ball(Vector3.new(c:n(-1, 1), H + 1.5 + k * 2.2, c:n(-1, 1)), 2 + k * 0.9, vary(rgb(150, 146, 156), c.rng, 0.05))
			b.Transparency = 0.15 + k * 0.08
			b.CastShadow = false
		end
	end
end

-- Isla flotante: pasto arriba, borde de tierra, roca colgando en punta,
-- y un arbolito. opts: float (altura), radius, tree (false para no)
local function islaFlotante(c, o)
	local R = o.radius or c:n(5, 7)
	local y = o.float or c:n(6, 9)
	local grass, dirt, rock = c:col("grass", 0.03), c:col("dirt", 0.03), c:col("rock", 0.03)
	local center = Vector3.new(0, y, 0)
	local sides = c.detail >= 2 and 8 or 6
	c:radial(center, {
		{ 0, 0.4 },
		{ R * 0.7, 0.3, j = 0.08 },
		{ R, 0, j = 0.06 },
		{ R * 0.92, -1.1, j = 0.08 },
		{ R * 0.55, -R * 0.75, j = 0.15, jh = 0.4 },
		{ 0, -R * 1.5, dx = c:n(-0.6, 0.6), dz = c:n(-0.6, 0.6) },
	}, sides, function(_, n, k)
		if k <= 2 then
			return vary(grass, c.rng, 0.03)
		elseif k == 3 then
			return vary(dirt, c.rng, 0.03)
		end
		return vary(shade(rock, -0.05 + n.Y * 0.1), c.rng, 0.04)
	end, { mid = y - R * 0.3, thick = 0.15 })
	for _ = 1, (c.detail >= 2 and c:i(2, 3) or 1) do
		local at = center + flat(c:n(0, TAU), R * c:n(0.3, 0.6), -R * c:n(0.9, 1.1))
		c:cone(at, -UP, c:n(0.5, 0.9), c:n(1.2, 2.2), 5, function()
			return vary(rock, c.rng, 0.04)
		end)
	end
	if o.tree ~= false then
		local sub = c:sub(CFrame.new(center + flat(c:n(0, TAU), R * 0.3, 0.3)), c:n(0.4, 0.55))
		local kinds = { roble, pino, arbolFacetas }
		kinds[c:i(1, #kinds)](sub, sub.opts)
	end
	if c.detail >= 2 then
		for _ = 1, c:i(2, 4) do
			local sub = c:sub(CFrame.new(center + flat(c:n(0, TAU), R * c:n(0.4, 0.8), 0.3)), 0.6)
			pasto(sub, sub.opts)
		end
	end
end

-- Duna: cresta curva, ladera suave a un lado y empinada al otro.
-- opts: length
local function duna(c, o)
	local L = o.length or c:n(16, 24)
	local W = c:n(8, 11)
	local sand = c:own("desierto", "sand", 0.02)
	local n = c.detail >= 2 and 4 or 3
	local crest, front, back = {}, {}, {}
	for i = 0, n do
		local t = i / n
		local x = -L / 2 + L * t
		local hump = math.sin(t * math.pi)
		local z = math.sin(t * math.pi * 1.4) * 1.6
		local h = (2.2 + hump * c:n(1.6, 2.6)) * (0.35 + 0.65 * hump)
		crest[i] = Vector3.new(x, (i == 0 or i == n) and 0.15 or h, z)
		front[i] = Vector3.new(x * 1.05, 0, z - W * 0.62 * (0.4 + 0.6 * hump))
		back[i] = Vector3.new(x * 1.02, 0, z + W * 0.3 * (0.4 + 0.6 * hump))
	end
	for i = 0, n - 1 do
		local light, darkC = vary(shade(sand, 0.05), c.rng, 0.02), vary(shade(sand, -0.08), c.rng, 0.02)
		c:quad(crest[i], crest[i + 1], front[i + 1], front[i], light, nil, 0.15)
		c:quad(crest[i], back[i], back[i + 1], crest[i + 1], darkC, nil, 0.15)
	end
end

-- Iceberg (o glaciar chico): bloque de hielo facetado de cima plana,
-- caras de arriba blancas y de los lados celestes, con trocitos.
local function iceberg(c, o)
	local R = o.radius or c:n(3.5, 5.5)
	local H = c:n(4, 6.5)
	local snow, ice = c:col("snow", 0.01), c:col("ice", 0.03)
	local function faces(_, n)
		if n.Y > 0.55 then
			return vary(snow, c.rng, 0.02)
		end
		return vary(shade(ice, n.Y * 0.1), c.rng, 0.04)
	end
	c:blob(Vector3.new(0, H * 0.4, 0), Vector3.new(R, H * 0.85, R * c:n(0.7, 0.95)), 0.22, faces, { floor = 0, ceil = H, tumble = true })
	for _ = 1, (c.detail >= 2 and c:i(2, 3) or 1) do
		local r = c:n(0.6, 1.2)
		c:blob(flat(c:n(0, TAU), R * c:n(1.2, 1.6), r * 0.25), Vector3.new(r, r * 0.8, r), 0.2, faces, { floor = 0, ceil = r * 0.7, low = true, tumble = true })
	end
end

-- Estanque: agua en un anillo de piedras, nenufares y juncos en la
-- orilla. opts: radius
local function estanque(c, o)
	local R = o.radius or c:n(3.5, 5)
	local water = c:col("water", 0.02)
	local pond = c:disc(Vector3.new(0, 0.1, 0), R * 2, 0.2, water)
	pond.Transparency = 0.15
	local stones = c.detail >= 2 and 14 or 8
	for i = 1, stones do
		local a = i / stones * TAU + c:n(-0.1, 0.1)
		local s = c:n(0.8, 1.4)
		c:block(CFrame.new(flat(a, R + 0.2, s * 0.25)) * outward(a) * CFrame.Angles(c:n(-0.2, 0.2), c:n(-0.3, 0.3), 0), Vector3.new(s * 1.2, s * 0.6, s), c:col("rock", 0.05))
	end
	local lily = c:sub(CFrame.new(flat(c:n(0, TAU), R * 0.35, 0.15)), 0.8)
	nenufar(lily, lily.opts)
	if c.detail >= 2 then
		local reeds = c:sub(CFrame.new(flat(c:n(0, TAU), R * 0.85)), 0.8)
		juncos(reeds, reeds.opts)
	end
end

-- Cascada: pared de roca, cortina de agua, espuma y poza.
-- opts: height
local function cascada(c, o)
	local H = o.height or c:n(8, 11)
	local w = c:n(7, 9)
	local rock = c:col("rock", 0.03)
	for k = 1, 3 do
		local bw = w * c:n(0.8, 1.05)
		c:block(CFrame.new(c:n(-0.6, 0.6), H * (k - 0.5) / 3, 1.5 + c:n(-0.3, 0.3)) * CFrame.Angles(0, c:n(-0.12, 0.12), 0), Vector3.new(bw, H / 3 + 0.3, 3.4 - k * 0.2), vary(shade(rock, (k - 2) * 0.05), c.rng, 0.03))
	end
	for _, side in ipairs({ -1, 1 }) do
		c:block(CFrame.new(side * w * 0.55, H * 0.45, 0.8) * CFrame.Angles(0, c:n(-0.3, 0.3), 0), Vector3.new(2.2, H * 0.9, 2.6), c:col("rockDark", 0.04))
	end
	local water = c:col("water", 0.02)
	local foam = rgb(240, 250, 255)
	local fw = w * 0.42
	local grass = c:col("grass", 0.03)
	c:block(CFrame.new(0, H + 0.2, 1.6), Vector3.new(w * 0.95, 0.4, 3.2), grass)
	for _, side in ipairs({ -1, 1 }) do
		c:ball(Vector3.new(side * w * c:n(0.3, 0.42), H + 0.6, c:n(1.2, 2.4)), c:n(1.4, 2), vary(c:col("leaf", 0.03), c.rng, 0.03))
	end
	c:block(CFrame.new(0, H + 0.42, 1.2), Vector3.new(fw, 0.12, 3), water)
	local sheets = c.detail >= 2 and 3 or 2
	for k = 1, sheets do
		local x = (k - (sheets + 1) / 2) * fw / sheets
		local sheet = c:block(CFrame.new(x, (H + 0.48) / 2, -0.35 - k * 0.04), Vector3.new(fw / sheets * 1.05, H + 0.48, 0.3), vary(water, c.rng, 0.04))
		sheet.Transparency = 0.1
	end
	for k = 1, (c.detail >= 2 and 3 or 1) do
		c:block(CFrame.new(c:n(-fw / 2, fw / 2), H * 0.5, -0.56), Vector3.new(0.18, H * c:n(0.5, 0.9), 0.08), foam, NEON)
	end
	local pool = c:disc(Vector3.new(0, 0.1, -2.6), w * 0.9, 0.2, water)
	pool.Transparency = 0.15
	for _ = 1, (c.detail >= 2 and 6 or 3) do
		c:ball(Vector3.new(c:n(-fw / 2, fw / 2), c:n(0.2, 0.6), c:n(-1.6, -0.6)), c:n(0.8, 1.5), foam)
	end
end

----------------------------------------------------------------------
-- CIELO
----------------------------------------------------------------------

-- Nube esponjosa: una fila de bolas abajo y bolas mas grandes arriba.
-- opts: float (altura), glow (neon como las del editor), length
local function nube(c, o)
	local y = o.float or 6
	local n = o.length or (c.detail >= 2 and c:i(4, 6) or 3)
	local white = c:col("snow", 0.01)
	local mat = c.glow and NEON or SMOOTH
	local span = n * 1.9
	for i = 1, n do
		local x = -span / 2 + (i - 0.5) * span / n
		local d = c:n(2.6, 3.6)
		c:ball(Vector3.new(x, y + d * 0.3, c:n(-0.5, 0.5)), d, vary(shade(white, -0.04), c.rng, 0.01), mat).CastShadow = false
	end
	for _ = 1, math.max(1, math.floor(n / 2)) do
		local d = c:n(3.8, 5)
		c:ball(Vector3.new(c:n(-span * 0.25, span * 0.25), y + d * 0.55, c:n(-0.4, 0.4)), d, white, mat).CastShadow = false
	end
end

-- Nube low poly: un bulto facetado grande y dos chicos.
local function nubeFacetas(c, o)
	local y = o.float or 6
	local white = c:col("snow", 0.01)
	local function faces(_, n)
		return vary(shade(white, n.Y * 0.04 - 0.06), c.rng, 0.01)
	end
	local r = c:n(2.6, 3.2)
	c:blob(Vector3.new(0, y + 0.5, 0), Vector3.new(r * 1.25, r * 0.72, r), 0.15, faces, { low = c.detail <= 1, tumble = true })
	for _, side in ipairs({ -1, 1 }) do
		local r2 = c:n(1.5, 2.1)
		c:blob(Vector3.new(side * r * c:n(1, 1.3), y, c:n(-0.5, 0.5)), Vector3.new(r2 * 1.2, r2 * 0.75, r2), 0.15, faces, { low = c.detail <= 2, tumble = true })
	end
end

local RAINBOW = {
	rgb(240, 82, 82), rgb(255, 160, 64), rgb(255, 220, 80),
	rgb(110, 210, 110), rgb(80, 170, 240), rgb(160, 110, 230),
}

-- Arcoiris: bandas en semicirculo con nubes en los pies.
-- opts: radius, pastel (true: colores suaves)
local function arcoiris(c, o)
	local R = o.radius or c:n(8, 11)
	local band = 0.75
	local segs = c.detail >= 2 and 12 or 8
	local step = math.pi / segs
	for b, color in ipairs(RAINBOW) do
		local r = R - (b - 1) * band
		local col = (o.pastel or c.pal == PALETTES.pastel) and shade(color, 0.35) or color
		for i = 0, segs - 1 do
			local th = (i + 0.5) * step
			local len = 2 * r * math.sin(step / 2) * 1.08
			c:block(CFrame.new(math.cos(th) * r, math.sin(th) * r, 0) * CFrame.Angles(0, 0, th + math.pi / 2), Vector3.new(len, band, 0.5), col)
		end
	end
	local mid = R - band * 2.5
	for _, side in ipairs({ -1, 1 }) do
		local sub = c:sub(CFrame.new(side * mid, -1.2, 0), 0.65, { float = 0, length = 3 })
		nube(sub, sub.opts)
	end
end

-- Estrella de cinco puntas con volumen (punta adelante y atras).
-- opts: float, glow (por defecto si)
local function estrella(c, o)
	local y = o.float or 4
	local R, r = 2, 0.85
	local center = Vector3.new(0, y, 0)
	local tilt = CFrame.Angles(0, 0, c:n(-0.3, 0.3))
	local rim = {}
	for i = 0, 9 do
		local a = math.pi / 2 + i * math.pi / 5
		local rr = i % 2 == 0 and R or r
		rim[i + 1] = center + tilt:VectorToWorldSpace(Vector3.new(math.cos(a) * rr, math.sin(a) * rr, 0))
	end
	local gold = vary(rgb(255, 208, 72), c.rng, 0.02)
	local mat = (o.glow ~= false) and NEON or SMOOTH
	local front, back = center + Vector3.new(0, 0, -0.6), center + Vector3.new(0, 0, 0.6)
	for i = 1, 10 do
		local a, b = rim[i], rim[i % 10 + 1]
		c:tri(front, a, b, i % 2 == 0 and gold or shade(gold, 0.15), mat, 0.06)
		c:tri(back, a, b, i % 2 == 0 and shade(gold, -0.1) or gold, mat, 0.06)
	end
end

-- Globo aerostatico: bola con franjas, falda, cuerdas y canasta.
-- opts: float
local function globo(c, o)
	local y = o.float or c:n(9, 13)
	local d = c:n(5.5, 7)
	local r = d / 2
	local center = Vector3.new(0, y, 0)
	local a, b = c:col("accent", 0.03), c:col("candy", 0.02)
	c:ball(center, d, a)
	for k, off in ipairs({ -r * 0.55, 0, r * 0.55 }) do
		local dd = 2 * math.sqrt(r * r - off * off) + 0.12
		c:disc(center + Vector3.new(0, off, 0), dd, r * 0.18, k % 2 == 0 and rgb(252, 250, 245) or b)
	end
	local ring = c:cone(center - Vector3.new(0, r * 0.75, 0), -UP, r * 0.62, r * 0.95, 8, shade(a, -0.1), { yaw = 0 })
	local basketTop = center - Vector3.new(0, r * 0.75 + r * 0.95 + 1.2, 0)
	local wood = c:col("wood", 0.03)
	c:block(CFrame.new(basketTop - Vector3.new(0, 0.5, 0)), Vector3.new(1.5, 1, 1.5), wood)
	c:block(CFrame.new(basketTop), Vector3.new(1.65, 0.18, 1.65), shade(wood, -0.15))
	for i = 1, 4 do
		local corner = basketTop + Vector3.new((i <= 2 and 0.7 or -0.7), 0, (i % 2 == 0 and 0.7 or -0.7))
		c:rod(ring[(i - 1) * 2 + 1], corner, 0.08, rgb(90, 80, 70))
	end
	c:ball(basketTop + Vector3.new(0, 0.6, 0), 0.5, rgb(255, 170, 60), NEON)
end

----------------------------------------------------------------------
-- MUSICA (el tema del juego)
----------------------------------------------------------------------

-- Nota musical flotante, vista de frente (desde -Z): la plica a la
-- derecha de la cabeza y la bandera hacia la derecha, como en una
-- partitura. opts: kind ("negra", "corchea", "semicorchea", "doble"),
-- color, float, glow
local function nota(c, o)
	local kind = o.kind or c:pick({ "negra", "corchea", "corchea", "semicorchea", "doble" })
	local col = o.color or c:col("accent", 0.03)
	local mat = c.glow and NEON or SMOOTH
	local y = o.float or 1.2
	-- Visto de frente, la derecha de quien mira es -X local.
	local function head(x)
		local cf = CFrame.new(x, y + 0.75, 0) * CFrame.Angles(0, 0, math.rad(-24))
		c:coin(cf * CFrame.new(-0.18, 0, 0), 1.25, 0.55, col, mat)
		c:coin(cf * CFrame.new(0.18, 0, 0), 1.25, 0.55, col, mat)
	end
	local stemH = 4
	local function stem(x)
		c:block(CFrame.new(x - 0.62, y + 0.9 + stemH / 2, 0), Vector3.new(0.26, stemH, 0.26), col, mat)
		return Vector3.new(x - 0.62, y + 0.9 + stemH, 0)
	end
	local function flag(top)
		c:tri(top, top - Vector3.new(0, 1.1, 0), top + Vector3.new(-1.15, -2.1, 0), col, mat, 0.26)
	end
	head(0)
	local top = stem(0)
	if kind == "corchea" then
		flag(top)
	elseif kind == "semicorchea" then
		flag(top)
		flag(top - Vector3.new(0, 0.95, 0))
	elseif kind == "doble" then
		head(-2.4)
		local top2 = stem(-2.4)
		c:beam(top + Vector3.new(0.13, -0.25, 0), top2 + Vector3.new(-0.13, -0.25, 0), 0.26, 0.55, col, mat)
	end
end

-- Altavoz: caja oscura con woofer, tweeter y aros de color. Mira a -Z.
local function altavoz(c, o)
	local w, h, d = c:n(2.6, 3.2), c:n(4, 5), 2.4
	local box = c:col("metal", 0.03)
	local ring = c:col("accent", 0.02)
	local mat = c.glow and NEON or SMOOTH
	c:block(CFrame.new(0, h / 2 + 0.25, 0), Vector3.new(w, h, d), box)
	for _, x in ipairs({ -1, 1 }) do
		for _, z in ipairs({ -1, 1 }) do
			c:block(CFrame.new(x * (w / 2 - 0.3), 0.12, z * (d / 2 - 0.3)), Vector3.new(0.4, 0.25, 0.4), shade(box, -0.3))
		end
	end
	local front = -d / 2
	local wy = 0.25 + h * 0.36
	local wd = w * 0.82
	c:coin(CFrame.new(0, wy, front - 0.04), wd, 0.12, ring, mat)
	c:coin(CFrame.new(0, wy, front - 0.08), wd * 0.82, 0.12, shade(box, -0.25))
	c:coin(CFrame.new(0, wy, front - 0.12), wd * 0.5, 0.1, shade(box, 0.12))
	c:ball(Vector3.new(0, wy, front - 0.05), wd * 0.24, shade(box, -0.1))
	local ty = 0.25 + h * 0.8
	c:coin(CFrame.new(0, ty, front - 0.04), w * 0.36, 0.12, ring, mat)
	c:ball(Vector3.new(0, ty, front - 0.02), w * 0.2, shade(box, 0.2))
	c:block(CFrame.new(0, 0.25 + h - 0.08, front - 0.02), Vector3.new(w, 0.16, 0.06), ring, mat)
end

-- Disco de vinilo de pie en su base (con flat = true, acostado).
local function vinilo(c, o)
	local d = c:n(4.4, 5.4)
	local label = c:col("accent", 0.02)
	local black = rgb(26, 26, 32)
	local cf
	if o.flat then
		cf = CFrame.new(0, 0.2, 0) * CFrame.Angles(math.pi / 2, 0, 0)
	else
		cf = CFrame.new(0, d / 2 + 0.35, 0)
		c:block(CFrame.new(0, 0.2, 0), Vector3.new(d * 0.45, 0.4, 1.2), rgb(60, 62, 76))
	end
	c:coin(cf, d, 0.2, black)
	if c.detail >= 2 then
		c:coin(cf, d * 0.88, 0.22, rgb(44, 44, 54))
		c:coin(cf, d * 0.74, 0.24, black)
		c:coin(cf, d * 0.6, 0.26, rgb(40, 40, 50))
	end
	c:coin(cf, d * 0.36, 0.28, label)
	c:coin(cf, d * 0.08, 0.3, rgb(20, 20, 24))
end

-- Teclado de piano (una octava). opts: keys (blancas), stairs (cada
-- tecla un escalon), rainbow (teclas blancas de colores)
local function teclas(c, o)
	local n = o.keys or 8
	local white, black = rgb(246, 246, 250), rgb(30, 30, 38)
	local blackAfter = { [1] = true, [2] = true, [4] = true, [5] = true, [6] = true }
	local x0 = -(n - 1) * 1.08 / 2
	for i = 1, n do
		local y = o.stairs and (i - 1) * 0.5 or 0
		local col = o.rainbow and shade(RAINBOW[(i - 1) % #RAINBOW + 1], 0.35) or white
		-- En escalera, cada tecla es un bloque macizo hasta el suelo.
		c:block(CFrame.new(x0 + (i - 1) * 1.08, (y + 0.5) / 2, 0), Vector3.new(1, y + 0.5, 4), col)
		local inOctave = (i - 1) % 7 + 1
		if blackAfter[inOctave] and i < n then
			c:block(CFrame.new(x0 + (i - 0.5) * 1.08, y + 0.6 + (o.stairs and 0.25 or 0), 0.8), Vector3.new(0.6, 0.5, 2.4), black)
		end
	end
end

-- Ecualizador: columnas de bloques que suben, de verde a rojo (o con
-- los colores de la paleta). opts: bars, max, glow
local function ecualizador(c, o)
	local bars = o.bars or (c.detail >= 2 and 7 or 5)
	local maxH = o.max or 8
	local low, mid, high = rgb(90, 220, 120), rgb(255, 214, 80), rgb(240, 82, 66)
	if c.pal == PALETTES.pastel or c.pal == PALETTES.noche then
		low, mid, high = c:col("accent", 0), c:col("accent", 0), c:col("accent", 0)
	end
	local mat = c.glow and NEON or SMOOTH
	local x0 = -(bars - 1) * 1.25 / 2
	for i = 1, bars do
		local t = (i - 1) / math.max(bars - 1, 1)
		local count = math.max(1, math.floor(maxH * (0.35 + 0.65 * math.sin(t * math.pi) * c:n(0.5, 1))))
		for k = 1, count do
			local f = k / maxH
			local col = f < 0.5 and mix(low, mid, f * 2) or mix(mid, high, (f - 0.5) * 2)
			c:block(CFrame.new(x0 + (i - 1) * 1.25, (k - 0.5) * 0.72, 0), Vector3.new(1, 0.58, 1), col, mat)
		end
	end
end

-- Metronomo de madera: piramide truncada, frente con pendulo y peso.
local function metronomo(c, o)
	local wood = c:col("wood", 0.03)
	local hb, ht, H = 1.5, 0.55, 5
	local yb = 0.5
	c:block(CFrame.new(0, 0.25, 0), Vector3.new(3.6, 0.5, 3.6), shade(wood, -0.15))
	local b = { Vector3.new(-hb, yb, -hb), Vector3.new(hb, yb, -hb), Vector3.new(hb, yb, hb), Vector3.new(-hb, yb, hb) }
	local t = { Vector3.new(-ht, yb + H, -ht), Vector3.new(ht, yb + H, -ht), Vector3.new(ht, yb + H, ht), Vector3.new(-ht, yb + H, ht) }
	for i = 1, 4 do
		local j = i % 4 + 1
		c:quad(b[i], b[j], t[j], t[i], vary(shade(wood, i == 1 and 0.06 or -0.04), c.rng, 0.02), nil, 0.12)
	end
	c:quad(t[1], t[2], t[3], t[4], shade(wood, 0.1), nil, 0.12)
	-- El pendulo cuelga del frente (-Z), inclinado como en pleno tic.
	local slope = (hb - ht) / H
	local pivot = Vector3.new(0, yb + 1, -hb + slope * 1 - 0.12)
	local angle = math.rad(c:n(-24, 24))
	local dir = Vector3.new(math.sin(angle), math.cos(angle), -slope).Unit
	local tip = pivot + dir * 4.2
	c:beam(pivot, tip, 0.14, 0.14, rgb(200, 204, 214))
	c:block(along(pivot + dir * 3, dir), Vector3.new(0.55, 0.5, 0.25), rgb(220, 186, 90))
	c:ball(pivot, 0.3, rgb(200, 204, 214))
end

-- Audifonos gigantes, de pie sobre sus almohadillas.
local function auriculares(c, o)
	local band = c:col("metal", 0.03)
	local accent = c:col("accent", 0.02)
	local R = 2.2
	local base = 1.1
	local segs = c.detail >= 2 and 9 or 6
	local step = math.pi / segs
	for i = 0, segs - 1 do
		local th = (i + 0.5) * step
		c:block(CFrame.new(math.cos(th) * R, base + math.sin(th) * R * 1.1, 0) * CFrame.Angles(0, 0, th + math.pi / 2), Vector3.new(2 * R * math.sin(step / 2) * 1.2, 0.35, 0.8), band)
	end
	for _, side in ipairs({ -1, 1 }) do
		local cf = CFrame.new(side * R, base, 0) * CFrame.Angles(0, math.pi / 2, 0)
		c:coin(cf, 2, 0.8, accent)
		c:coin(cf * CFrame.new(0, 0, side * 0.5), 1.7, 0.4, shade(band, -0.2))
	end
end

-- Microfono de pie, de los antiguos.
local function microfono(c, o)
	local metal = rgb(196, 200, 212)
	local dark = c:col("metal", 0.03)
	c:disc(Vector3.new(0, 0.15, 0), 2, 0.3, dark)
	c:cyl(CFrame.new(0, 2.2, 0), 4, 0.18, metal)
	local head = Vector3.new(0, 4.9, -0.2)
	c:block(CFrame.new(0, 4.25, -0.08) * CFrame.Angles(math.rad(-20), 0, 0), Vector3.new(0.5, 0.6, 0.3), dark)
	c:ball(head, 1.5, metal)
	c:disc(head, 1.55, 0.25, c:col("accent", 0.02))
end

----------------------------------------------------------------------
-- OBJETOS (parque, pueblo, campamento)
----------------------------------------------------------------------

-- Valla. opts: length, style ("tablas" blanca, "rustica" de troncos)
local function valla(c, o)
	local len = o.length or c:n(6, 10)
	local style = o.style or c:pick({ "tablas", "rustica" })
	if style == "tablas" then
		local paint = c.explicit and c:col("wall", 0.02) or vary(rgb(250, 248, 242), c.rng, 0.02)
		local n = math.max(2, math.floor(len / 0.75))
		for i = 0, n do
			local x = -len / 2 + i * len / n
			local h = c:n(2, 2.15)
			c:block(CFrame.new(x, h / 2, 0), Vector3.new(0.5, h, 0.15), paint)
			c:block(CFrame.new(x, h, 0) * CFrame.Angles(0, 0, math.pi / 4), Vector3.new(0.35, 0.35, 0.15), paint)
		end
		for _, y in ipairs({ 0.6, 1.5 }) do
			c:block(CFrame.new(0, y, 0.15), Vector3.new(len + 0.4, 0.3, 0.12), shade(paint, -0.06))
		end
	else
		local wood = c:col("wood", 0.03)
		local posts = math.max(2, math.floor(len / 2.4) + 1)
		local pts = {}
		for i = 0, posts - 1 do
			local x = -len / 2 + i * len / (posts - 1)
			local h = c:n(2.2, 2.6)
			c:cyl(CFrame.new(x, h / 2, 0) * CFrame.Angles(c:n(-0.05, 0.05), 0, c:n(-0.05, 0.05)), h, 0.42, shade(wood, -0.08))
			pts[i + 1] = x
		end
		for i = 1, posts - 1 do
			for _, y in ipairs({ 0.9, 1.8 }) do
				c:rod(Vector3.new(pts[i], y + c:n(-0.1, 0.1), 0.05), Vector3.new(pts[i + 1], y + c:n(-0.1, 0.1), 0.05), 0.24, vary(wood, c.rng, 0.04))
			end
		end
	end
end

-- Farol. opts: style ("clasico", "japones", "moderno")
local function farol(c, o)
	local style = o.style or c:pick({ "clasico", "japones", "moderno" })
	local light = c:col("glow", 0.02)
	if style == "japones" then
		local stone = c:col("stone", 0.03)
		c:cyl(CFrame.new(0, 0.3, 0), 0.6, 2.2, shade(stone, -0.05))
		c:cyl(CFrame.new(0, 1.5, 0), 1.9, 0.85, stone)
		c:block(CFrame.new(0, 2.65, 0), Vector3.new(1.8, 0.4, 1.8), stone)
		c:block(CFrame.new(0, 3.35, 0), Vector3.new(1.2, 1, 1.2), shade(stone, 0.04))
		for _, a in ipairs({ 0, math.pi / 2 }) do
			c:block(CFrame.new(0, 3.35, 0) * CFrame.Angles(0, a, 0), Vector3.new(0.6, 0.55, 1.26), light, NEON)
		end
		c:cone(Vector3.new(0, 3.85, 0), UP, 1.55, 0.95, 6, shade(stone, -0.08), { yaw = 0 })
		c:ball(Vector3.new(0, 4.85, 0), 0.5, stone)
	elseif style == "moderno" then
		local metal = c:col("metal", 0.03)
		local h = c:n(7, 9)
		c:cyl(CFrame.new(0, h / 2, 0), h, 0.32, metal)
		c:beam(Vector3.new(0, h, 0), Vector3.new(0, h + 0.2, -1.8), 0.25, 0.25, metal)
		c:block(CFrame.new(0, h + 0.15, -2.2), Vector3.new(1, 0.25, 1.6), metal)
		c:block(CFrame.new(0, h - 0.02, -2.2), Vector3.new(0.8, 0.08, 1.3), light, NEON)
	else
		local metal = c:col("metal", 0.03)
		local h = c:n(6, 7.5)
		c:cyl(CFrame.new(0, 0.4, 0), 0.8, 1.1, metal)
		c:cyl(CFrame.new(0, h / 2, 0), h, 0.32, metal)
		c:block(CFrame.new(0, h + 0.1, 0), Vector3.new(0.9, 0.2, 0.9), metal)
		c:block(CFrame.new(0, h + 0.75, 0), Vector3.new(0.75, 1.1, 0.75), light, NEON)
		c:cone(Vector3.new(0, h + 1.3, 0), UP, 0.75, 0.6, 4, metal, { yaw = math.pi / 4 })
		c:ball(Vector3.new(0, h + 2, 0), 0.25, metal)
	end
end

-- Banca de parque: tablas, respaldo y patas de hierro. Mira a -Z.
local function banca(c, o)
	local wood = c:col("wood", 0.03)
	local metal = c:col("metal", 0.03)
	local w = o.length or c:n(4.5, 5.5)
	for i = 0, 2 do
		c:block(CFrame.new(0, 1.6, -0.55 + i * 0.5), Vector3.new(w, 0.18, 0.42), vary(wood, c.rng, 0.03))
	end
	for i = 0, 1 do
		c:block(CFrame.new(0, 2.3 + i * 0.55, 0.62 + i * 0.1) * CFrame.Angles(math.rad(-12), 0, 0), Vector3.new(w, 0.4, 0.14), vary(wood, c.rng, 0.03))
	end
	for _, side in ipairs({ -1, 1 }) do
		local x = side * (w / 2 - 0.4)
		c:block(CFrame.new(x, 0.75, -0.5), Vector3.new(0.2, 1.5, 0.2), metal)
		c:block(CFrame.new(x, 1.5, 0.5) * CFrame.Angles(math.rad(-10), 0, 0), Vector3.new(0.2, 3, 0.2), metal)
		c:block(CFrame.new(x, 1.48, 0), Vector3.new(0.2, 0.16, 1.4), metal)
		c:block(CFrame.new(x, 2.1, -0.25), Vector3.new(0.24, 0.16, 1.2), metal)
	end
end

-- Casita: paredes, techo a dos aguas con alero, puerta, ventanas que
-- brillan de noche y chimenea. Mira a -Z. opts: smoke
local function casita(c, o)
	local w, d, wh = c:n(6, 8), c:n(5, 6.5), c:n(4, 5)
	local wall = c:col("wall", 0.02)
	local roof = c:col("roof", 0.03)
	local trim = shade(wall, -0.2)
	c:block(CFrame.new(0, 0.2, 0), Vector3.new(w + 0.4, 0.4, d + 0.4), c:col("stone", 0.03))
	c:block(CFrame.new(0, wh / 2 + 0.3, 0), Vector3.new(w, wh, d), wall)
	local rh = c:n(2.4, 3.2)
	local over = 0.6
	for _, k in ipairs({ -1, 1 }) do
		c:wedge(CFrame.new(0, wh + 0.3 + rh / 2, k * (d / 2 + over) / 2) * CFrame.Angles(0, k == 1 and math.pi or 0, 0), Vector3.new(w + over * 2, rh, d / 2 + over), roof)
		c:wedge(CFrame.new(0, wh + 0.3 + rh * 0.45, k * d / 4) * CFrame.Angles(0, k == 1 and math.pi or 0, 0), Vector3.new(w - 0.1, rh * 0.9, d / 2), wall)
	end
	local front = -d / 2 - 0.06
	local door = vary(rgb(150, 98, 64), c.rng, 0.05)
	c:block(CFrame.new(c:n(-0.6, 0.6), 1.5, front), Vector3.new(1.4, 2.4, 0.15), door)
	local night = c.glow
	local glass = night and c:col("glow", 0.02) or vary(rgb(150, 210, 240), c.rng, 0.03)
	for _, side in ipairs({ -1, 1 }) do
		local x = side * w * 0.3
		c:block(CFrame.new(x, wh * 0.62, front), Vector3.new(1.5, 1.5, 0.12), trim)
		c:block(CFrame.new(x, wh * 0.62, front - 0.04), Vector3.new(1.15, 1.15, 0.12), glass, night and NEON or SMOOTH)
	end
	local cx = w * 0.28
	c:block(CFrame.new(cx, wh + rh * 0.75, d * 0.18), Vector3.new(0.9, rh * 1.2, 0.9), c:col("stone", 0.03))
	if o.smoke or (o.smoke == nil and c.detail >= 3) then
		for k = 1, 3 do
			local b = c:ball(Vector3.new(cx + k * 0.3, wh + rh * 1.4 + k * 1.1, d * 0.18), 0.7 + k * 0.4, rgb(230, 230, 236))
			b.Transparency = 0.2 + k * 0.1
			b.CastShadow = false
		end
	end
end

-- Molino de viento: torre en tres cuerpos, techo conico y aspas.
local function molino(c, o)
	local wall = c:col("wall", 0.02)
	local roof = c:col("roof", 0.03)
	local wood = c:col("wood", 0.03)
	local y = 0
	for k = 1, 3 do
		local d = 4.6 - k * 0.55
		c:cyl(CFrame.new(0, y + 1.3, 0), 2.6, d, k % 2 == 0 and shade(wall, -0.04) or wall)
		c:cyl(CFrame.new(0, y + 2.6, 0), 0.2, d + 0.2, shade(wall, -0.2))
		y += 2.6
	end
	c:cone(Vector3.new(0, y, 0), UP, 1.9, 2.2, 8, roof, { yaw = 0 })
	c:block(CFrame.new(0, 1, -2.05), Vector3.new(1.1, 2, 0.2), shade(wood, -0.15))
	local hub = Vector3.new(0, y - 0.4, -1.7)
	c:ball(hub, 0.8, shade(wood, -0.2))
	local spin = c:n(0, math.pi / 2)
	for i = 1, 4 do
		local frame = CFrame.new(hub) * CFrame.Angles(0, 0, spin + i * math.pi / 2)
		c:block(frame * CFrame.new(0, 2.6, -0.1), Vector3.new(0.22, 5.2, 0.18), wood)
		c:block(frame * CFrame.new(0.55, 3, -0.14), Vector3.new(1, 3.6, 0.08), vary(rgb(250, 246, 236), c.rng, 0.02))
	end
end

-- Faro: torre a rayas, balcon, linterna que brilla y techo.
local function faro(c, o)
	local a = vary(rgb(232, 72, 66), c.rng, 0.03)
	local b = rgb(250, 250, 252)
	c:blob(Vector3.new(0, 0.3, 0), Vector3.new(3.2, 1.2, 3), 0.18, function()
		return c:col("rock", 0.04)
	end, { floor = 0, low = c.detail <= 1 })
	local bands = 5
	local y = 0.8
	for k = 1, bands do
		local d = 3.6 - (k - 1) * 0.28
		c:cyl(CFrame.new(0, y + 0.9, 0), 1.8, d, k % 2 == 0 and b or a)
		y += 1.8
	end
	c:block(CFrame.new(0, 1.8, -1.72), Vector3.new(0.9, 1.6, 0.2), rgb(70, 60, 60))
	c:disc(Vector3.new(0, y + 0.15, 0), 3.4, 0.3, shade(a, -0.25))
	c:cyl(CFrame.new(0, y + 1.1, 0), 1.6, 1.9, c:col("glow", 0.02), NEON)
	c:cone(Vector3.new(0, y + 1.9, 0), UP, 1.4, 1.3, 8, a, { yaw = 0 })
	c:ball(Vector3.new(0, y + 3.3, 0), 0.4, shade(a, -0.2))
end

-- Pozo: brocal de piedra, agua, postes, techito y balde.
local function pozo(c, o)
	local stone = c:col("stone", 0.03)
	local wood = c:col("wood", 0.03)
	c:cyl(CFrame.new(0, 0.8, 0), 1.6, 3.4, stone)
	c:cyl(CFrame.new(0, 1.65, 0), 0.3, 3.7, shade(stone, 0.08))
	c:disc(Vector3.new(0, 1.68, 0), 2.6, 0.06, shade(c:col("water", 0.02), -0.3))
	for _, side in ipairs({ -1, 1 }) do
		c:block(CFrame.new(side * 1.55, 2.6, 0), Vector3.new(0.3, 2.8, 0.3), wood)
	end
	local roof = c:col("roof", 0.03)
	for _, k in ipairs({ -1, 1 }) do
		c:wedge(CFrame.new(0, 4.5, k * 0.7) * CFrame.Angles(0, k == 1 and math.pi or 0, 0), Vector3.new(4, 1.3, 1.4), roof)
	end
	c:part("Part", CFrame.new(0, 3.4, 0), Vector3.new(3.1, 0.25, 0.25), shade(wood, -0.15), nil, Enum.PartType.Cylinder)
	c:block(CFrame.new(0.4, 2.95, 0), Vector3.new(0.05, 0.9, 0.05), rgb(90, 80, 70))
	c:cyl(CFrame.new(0.4, 2.3, 0), 0.6, 0.6, shade(wood, -0.25))
end

-- Torii (portal japones).
local function torii(c, o)
	local red = vary(rgb(222, 64, 52), c.rng, 0.03)
	local black = rgb(42, 38, 42)
	local span, h = c:n(6, 7), c:n(6.5, 7.5)
	for _, side in ipairs({ -1, 1 }) do
		c:cyl(CFrame.new(side * span / 2, h / 2, 0), h, 0.75, red)
		c:cyl(CFrame.new(side * span / 2, 0.3, 0), 0.6, 0.95, black)
	end
	c:block(CFrame.new(0, h * 0.78, 0), Vector3.new(span + 1.2, 0.45, 0.45), red)
	c:block(CFrame.new(0, h - 0.05, 0), Vector3.new(span + 1.6, 0.45, 0.6), red)
	c:block(CFrame.new(0, h + 0.4, 0), Vector3.new(span + 1.4, 0.45, 0.8), black)
	for _, side in ipairs({ -1, 1 }) do
		c:block(CFrame.new(side * (span / 2 + 1.2), h + 0.58, 0) * CFrame.Angles(0, 0, side * math.rad(12)), Vector3.new(1.4, 0.45, 0.8), black)
	end
	c:block(CFrame.new(0, h * 0.89, 0), Vector3.new(0.5, h * 0.18, 0.3), black)
end

-- Tronco caido: cilindro acostado con anillos en las puntas, musgo y
-- unas setas.
local function tronco(c, o)
	local len = o.length or c:n(5, 7)
	local d = c:n(1.3, 1.8)
	local bark = c:col("trunk", 0.03)
	local cf = CFrame.new(0, d / 2 * 0.92, 0) * CFrame.Angles(0, 0, c:n(-0.04, 0.04))
	c:part("Part", cf, Vector3.new(len, d, d), bark, nil, Enum.PartType.Cylinder)
	local light = c:col("woodLight", 0.02)
	for _, side in ipairs({ -1, 1 }) do
		c:part("Part", cf * CFrame.new(side * len / 2, 0, 0), Vector3.new(0.06, d * 0.86, d * 0.86), light, nil, Enum.PartType.Cylinder)
		c:part("Part", cf * CFrame.new(side * (len / 2 + 0.02), 0, 0), Vector3.new(0.06, d * 0.45, d * 0.45), shade(light, -0.12), nil, Enum.PartType.Cylinder)
	end
	local moss = c:col("moss", 0.03)
	for _ = 1, (c.detail >= 2 and 3 or 1) do
		c:ball(Vector3.new(c:n(-len * 0.35, len * 0.35), d * 0.85, c:n(-0.2, 0.2)), c:n(0.8, 1.3), vary(moss, c.rng, 0.04))
	end
	local stub = Vector3.new(c:n(-len * 0.3, len * 0.3), d * 0.6, 0)
	c:rod(stub, stub + Vector3.new(0, 0.5, -d * 0.6), 0.4, bark)
	if c.detail >= 2 then
		local sub = c:sub(CFrame.new(len * 0.3, 0, -d * 0.6), 0.45, { count = 2 })
		hongos(sub, sub.opts)
	end
end

-- Tocon: tronco cortado con anillos arriba y raices.
local function tocon(c, o)
	local d = c:n(1.9, 2.6)
	local h = c:n(1, 1.8)
	local bark = c:col("trunk", 0.03)
	c:cyl(CFrame.new(0, h / 2, 0), h, d, bark)
	local light = c:col("woodLight", 0.02)
	c:disc(Vector3.new(0, h + 0.02, 0), d * 0.88, 0.06, light)
	c:disc(Vector3.new(0, h + 0.04, 0), d * 0.55, 0.06, shade(light, -0.1))
	c:disc(Vector3.new(0, h + 0.06, 0), d * 0.2, 0.06, shade(light, -0.18))
	local roots = c.detail >= 2 and 5 or 3
	local a0 = c:n(0, TAU)
	for i = 1, roots do
		local a = a0 + i / roots * TAU
		local len = c:n(0.6, 1)
		c:wedge(CFrame.new(flat(a, d * 0.42 + len / 2, 0.27)) * outward(a), Vector3.new(0.45, 0.55, len), shade(bark, -0.05))
	end
end

-- Letrero con flechas. Las flechas apuntan hacia lados distintos.
local function letrero(c, o)
	local wood = c:col("wood", 0.03)
	local h = c:n(3.6, 4.4)
	c:block(CFrame.new(0, h / 2, 0), Vector3.new(0.4, h, 0.4), shade(wood, -0.1))
	local n = o.count or c:i(1, 3)
	for k = 1, n do
		local y = h - 0.5 - (k - 1) * 0.95
		local yaw = c:n(-0.6, 0.6) + (k % 2 == 0 and math.pi or 0)
		local frame = CFrame.new(0, y, 0) * CFrame.Angles(0, yaw, 0)
		local paint = k == 1 and wood or c:col(c:chance(0.5) and "wood" or "accent", 0.03)
		c:block(frame * CFrame.new(1.1, 0, 0), Vector3.new(2.2, 0.7, 0.16), paint)
		local tip = frame * CFrame.new(2.2, 0, 0)
		c:tri(tip.Position + tip.UpVector * 0.55, tip.Position - tip.UpVector * 0.55, (tip * CFrame.new(0.7, 0, 0)).Position, paint, nil, 0.16)
	end
end

-- Columna griega (entera o rota, con trozos caidos). opts: broken
local function columna(c, o)
	local marble = c:col("marble", 0.02)
	local broken = o.broken
	if broken == nil then
		broken = c:chance(0.5)
	end
	local h = broken and c:n(2.2, 4.5) or c:n(6, 7.5)
	c:block(CFrame.new(0, 0.25, 0), Vector3.new(2.6, 0.5, 2.6), shade(marble, -0.06))
	c:cyl(CFrame.new(0, 0.6, 0), 0.3, 2.2, marble)
	c:cyl(CFrame.new(0, 0.7 + h / 2, 0), h, 1.7, marble)
	if c.detail >= 2 then
		for i = 1, 8 do
			local a = i / 8 * TAU
			c:block(CFrame.new(flat(a, 0.82, 0.7 + h / 2)) * outward(a), Vector3.new(0.16, h * 0.98, 0.12), shade(marble, -0.08))
		end
	end
	if broken then
		c:cyl(CFrame.new(0, 0.7 + h + 0.25, 0) * CFrame.Angles(c:n(-0.25, 0.25), 0, c:n(-0.25, 0.25)), 0.5, 1.6, shade(marble, -0.04))
		local drum = CFrame.new(flat(c:n(0, TAU), 2.6, 0.85)) * CFrame.Angles(0, c:n(0, TAU), 0)
		c:part("Part", drum, Vector3.new(1.6, 1.7, 1.7), marble, nil, Enum.PartType.Cylinder)
		for _ = 1, 3 do
			local s = c:n(0.3, 0.6)
			c:block(CFrame.new(flat(c:n(0, TAU), c:n(1.4, 2.2), s / 2)) * CFrame.Angles(c:n(0, 1), c:n(0, TAU), 0), Vector3.new(s, s, s), shade(marble, -0.05))
		end
	else
		c:cyl(CFrame.new(0, 0.7 + h + 0.15, 0), 0.3, 2, marble)
		c:block(CFrame.new(0, 0.7 + h + 0.55, 0), Vector3.new(2.5, 0.5, 2.5), shade(marble, -0.04))
	end
end

-- Tienda de campana: dos cunas y la puerta oscura en triangulo.
local function tienda(c, o)
	local w, h, L = c:n(3.6, 4.4), c:n(2.6, 3.2), c:n(4, 5)
	local cloth = c:col("accent", 0.03)
	c:wedge(CFrame.new(-w / 4, h / 2, 0) * CFrame.Angles(0, math.pi / 2, 0), Vector3.new(L, h, w / 2), cloth)
	c:wedge(CFrame.new(w / 4, h / 2, 0) * CFrame.Angles(0, -math.pi / 2, 0), Vector3.new(L, h, w / 2), shade(cloth, -0.1))
	local z = -L / 2 - 0.08
	c:tri(Vector3.new(-w * 0.28, 0.02, z), Vector3.new(w * 0.28, 0.02, z), Vector3.new(0, h * 0.78, z), rgb(52, 44, 50), nil, 0.1)
	c:rod(Vector3.new(0, h - 0.2, -L / 2), Vector3.new(0, h + 0.5, -L / 2 - 0.2), 0.12, rgb(120, 96, 70))
end

-- Fogata: piedras en ronda, lenos en cono y llamas de neon.
local function fogata(c, o)
	local stones = c.detail >= 2 and 9 or 6
	for i = 1, stones do
		local a = i / stones * TAU
		c:block(CFrame.new(flat(a, 1.3, 0.2)) * outward(a) * CFrame.Angles(c:n(-0.2, 0.2), c:n(-0.3, 0.3), 0), Vector3.new(0.7, 0.45, 0.55), c:col("rock", 0.05))
	end
	local wood = c:col("trunk", 0.03)
	for i = 1, 4 do
		local a = i / 4 * TAU + c:n(-0.2, 0.2)
		c:rod(flat(a, 1, 0.15), Vector3.new(0, 1.3, 0), 0.3, wood)
	end
	local flames = { rgb(255, 92, 40), rgb(255, 160, 50), rgb(255, 226, 110) }
	for k, col in ipairs(flames) do
		local r = 0.75 - (k - 1) * 0.18
		c:cone(Vector3.new(c:n(-0.1, 0.1), 0.2, c:n(-0.1, 0.1)), UP, r, 1.6 + (k - 1) * 0.35, 4, col, { mat = NEON, tip = Vector3.new(c:n(-0.2, 0.2), 0, c:n(-0.2, 0.2)) })
	end
end

-- Calabaza: gajos (bolas en ronda), centro, tallo y una hoja.
-- opts: count
local function calabaza(c, o)
	for k = 1, (o.count or c:i(1, 3)) do
		local s = k == 1 and c:n(1, 1.3) or c:n(0.6, 0.85)
		local at = k == 1 and Vector3.new() or flat(c:n(0, TAU), c:n(1.6, 2.2))
		local col = c.explicit and c:col("fruit", 0.03) or vary(c:pick({ rgb(246, 140, 44), rgb(246, 140, 44), rgb(250, 196, 70), rgb(236, 232, 214) }), c.rng, 0.03)
		local lobes = c.detail >= 2 and 7 or 5
		for i = 1, lobes do
			c:ball(at + flat(i / lobes * TAU, 0.42 * s, 0.62 * s), 1.25 * s, vary(col, c.rng, 0.02))
		end
		c:ball(at + Vector3.new(0, 0.66 * s, 0), 1.3 * s, shade(col, -0.05))
		local top = at + Vector3.new(0, 1.25 * s, 0)
		c:rod(top - Vector3.new(0, 0.1, 0), top + Vector3.new(0.15, 0.45, 0) * s, 0.22 * s, rgb(110, 120, 60))
		local la = c:n(0, TAU)
		c:tri(top, top + flat(la, 0.9 * s, -0.1), top + flat(la + 0.6, 0.6 * s, 0.05), rgb(96, 150, 70))
	end
end

-- Muneco de nieve: tres bolas, ojos, nariz de zanahoria, botones,
-- bufanda, sombrero y brazos de rama.
local function muneco(c, o)
	local white = c:own("nieve", "snow", 0.01)
	local sizes = { c:n(3, 3.4), c:n(2.2, 2.6), c:n(1.6, 1.9) }
	local y = 0
	local centers = {}
	for k, d in ipairs(sizes) do
		y += d * (k == 1 and 0.45 or 0.42)
		centers[k] = Vector3.new(0, y, 0)
		c:ball(centers[k], d, white)
		y += d * 0.42
	end
	local head, hd = centers[3], sizes[3]
	local black = rgb(30, 30, 36)
	for _, side in ipairs({ -1, 1 }) do
		c:ball(head + Vector3.new(side * 0.28, 0.18, -hd * 0.44), 0.18, black)
	end
	c:cone(head + Vector3.new(0, 0, -hd * 0.42), Vector3.new(0, -0.1, -1).Unit, 0.18, 1, 4, rgb(255, 136, 40))
	for k = 1, 3 do
		c:ball(centers[2] + Vector3.new(0, 0.55 - k * 0.42, -sizes[2] * 0.47), 0.2, black)
	end
	local scarf = c:col("accent", 0.03)
	c:disc(head - Vector3.new(0, hd * 0.44, 0), hd * 0.95, 0.32, scarf)
	c:block(CFrame.new(head + Vector3.new(0.4, -hd * 0.62, -hd * 0.38)) * CFrame.Angles(0, 0, 0.2), Vector3.new(0.35, 0.8, 0.12), scarf)
	c:disc(head + Vector3.new(0, hd * 0.45, 0), hd * 0.95, 0.12, black)
	c:cyl(CFrame.new(head + Vector3.new(0, hd * 0.45 + 0.5, 0)), 1, hd * 0.6, black)
	local wood = c:col("deadwood", 0.03)
	for _, side in ipairs({ -1, 1 }) do
		local from = centers[2] + Vector3.new(side * sizes[2] * 0.4, 0.2, 0)
		local to = from + Vector3.new(side * 1.6, 1, 0)
		c:rod(from, to, 0.14, wood)
		c:rod(to - Vector3.new(side * 0.4, 0.25, 0), to + Vector3.new(0, 0.4, 0.2), 0.1, wood)
	end
end

-- Muro de piedra seca: hileras de piedras de largos distintos, un poco
-- desalineadas; a veces con musgo arriba. opts: length, rows
local function muroPiedra(c, o)
	local len = o.length or c:n(6, 10)
	local rows = o.rows or c:i(2, 3)
	local y = 0
	for row = 1, rows do
		local hgt = c:n(0.7, 0.95)
		local x = -len / 2 + (row % 2 == 0 and c:n(-0.5, 0) or 0)
		while x < len / 2 - 0.2 do
			local w = math.min(c:n(0.9, 1.7), len / 2 - x)
			c:block(CFrame.new(x + w / 2, y + hgt / 2, c:n(-0.06, 0.06)) * CFrame.Angles(c:n(-0.04, 0.04), c:n(-0.08, 0.08), c:n(-0.05, 0.05)), Vector3.new(w * 0.95, hgt * 0.94, c:n(1.1, 1.3) - row * 0.05), c:col(c:chance(0.5) and "stone" or "rock", 0.06))
			x += w
		end
		y += hgt
	end
	if c.detail >= 2 and c:chance(0.5) then
		local moss = c:col("moss", 0.03)
		for _ = 1, c:i(2, 4) do
			c:block(CFrame.new(c:n(-len / 2 + 0.6, len / 2 - 0.6), y + 0.08, 0), Vector3.new(c:n(0.8, 1.6), 0.2, 1.1), vary(moss, c.rng, 0.04))
		end
	end
end

-- Puente de madera en arco: tablones, postes y barandas. opts: length
local function puenteMadera(c, o)
	local len = o.length or c:n(9, 12)
	local w = c:n(3, 3.6)
	local rise = c:n(1.2, 2)
	local planks = c.detail >= 2 and 12 or 8
	local wood = c:col("wood", 0.03)
	local function at(t)
		return Vector3.new(-len / 2 + len * t, 0.35 + rise * math.sin(t * math.pi), 0)
	end
	for i = 0, planks - 1 do
		c:beam(at(i / planks), at((i + 1) / planks), w, 0.3, vary(wood, c.rng, 0.04))
	end
	local dark = shade(wood, -0.2)
	for _, side in ipairs({ -1, 1 }) do
		local prev
		for k = 0, 4 do
			local p = at(k / 4) + Vector3.new(0, 0, side * (w / 2 - 0.15))
			c:block(CFrame.new(p + Vector3.new(0, 0.7, 0)), Vector3.new(0.3, 1.5, 0.3), dark)
			local top = p + Vector3.new(0, 1.4, 0)
			if prev then
				c:beam(prev, top, 0.2, 0.2, dark)
			end
			prev = top
		end
	end
end

-- Barquito de vela para estanques y lagos (se apoya en el agua).
local function barco(c, o)
	local L, W = c:n(4, 5.5), c:n(1.8, 2.2)
	local hull = c.explicit and c:col("accent", 0.03) or vary(c:pick({ rgb(232, 86, 72), rgb(70, 130, 200), rgb(250, 248, 240) }), c.rng, 0.03)
	local deck = c:col("woodLight", 0.02)
	c:block(CFrame.new(0, 0.45, 0.15 * L), Vector3.new(W, 0.9, L * 0.7), hull)
	c:block(CFrame.new(0, 0.45, -L * 0.2) * CFrame.Angles(0, math.pi / 4, 0), Vector3.new(W * 0.71, 0.9, W * 0.71), hull)
	c:block(CFrame.new(0, 0.92, 0.15 * L), Vector3.new(W * 0.8, 0.06, L * 0.62), deck)
	local mastH = c:n(4, 5)
	local mast = Vector3.new(0, 0.9, -0.05 * L)
	c:rod(mast, mast + Vector3.new(0, mastH, 0), 0.2, shade(deck, -0.3))
	local sail = vary(rgb(252, 250, 244), c.rng, 0.02)
	c:tri(mast + Vector3.new(0, mastH * 0.95, 0.05), mast + Vector3.new(0, 1.1, 0.05), mast + Vector3.new(0, 1.1, L * 0.6), sail, nil, 0.08)
	c:tri(mast + Vector3.new(0, mastH * 0.8, -0.05), mast + Vector3.new(0, 1.3, -0.05), mast + Vector3.new(0, 1.3, -L * 0.42), shade(sail, -0.05), nil, 0.08)
	c:block(CFrame.new(mast + Vector3.new(0, mastH + 0.25, 0.3)), Vector3.new(0.05, 0.4, 0.6), c:col("accent", 0.02))
end

----------------------------------------------------------------------
-- LUCES (noche, fiesta)
----------------------------------------------------------------------

-- Luciernagas: puntitos de luz flotando. opts: count, radius
local function luciernagas(c, o)
	c.noShadow = true
	local col = c.explicit and c:col("glow", 0.02) or vary(rgb(222, 255, 120), c.rng, 0.03)
	for _ = 1, (o.count or (c.detail >= 2 and c:i(8, 12) or 5)) do
		c:ball(flat(c:n(0, TAU), math.sqrt(c:n(0, 1)) * (o.radius or 3), c:n(0.8, 4)), c:n(0.18, 0.3), vary(col, c.rng, 0.02), NEON)
	end
end

-- Guirnalda de foquitos de colores colgada entre dos postes.
-- opts: length, colors = {Color3...}
local function guirnalda(c, o)
	local len = o.length or c:n(8, 12)
	local h = c:n(4.5, 5.5)
	local wood = c:col("wood", 0.03)
	for _, side in ipairs({ -1, 1 }) do
		c:cyl(CFrame.new(side * len / 2, h / 2, 0), h, 0.3, wood)
		c:ball(Vector3.new(side * len / 2, h + 0.1, 0), 0.4, shade(wood, -0.15))
	end
	local colors = o.colors or { rgb(255, 214, 120), rgb(255, 120, 160), rgb(120, 220, 255), rgb(160, 255, 140), rgb(200, 150, 255) }
	local sag = c:n(0.8, 1.4)
	local segs = c.detail >= 2 and 10 or 6
	local wire = rgb(50, 50, 60)
	local prev
	for i = 0, segs do
		local t = i / segs
		local p = Vector3.new(-len / 2 + len * t, h - 0.2 - sag * 4 * t * (1 - t), 0)
		if prev then
			c:beam(prev, p, 0.06, 0.06, wire)
		end
		if i > 0 and i < segs then
			c:ball(p - Vector3.new(0, 0.28, 0), 0.4, colors[(i - 1) % #colors + 1], NEON).CastShadow = false
		end
		prev = p
	end
end

-- Bola de disco colgando: icosaedro de espejitos (caras grises de
-- distinto brillo y unas pocas blancas que destellan). opts: float
local function bolaDisco(c, o)
	local y = o.float or 7
	local r = c:n(1.5, 2)
	c:beam(Vector3.new(0, y + r * 0.9, 0), Vector3.new(0, y + r + 3, 0), 0.08, 0.08, rgb(60, 62, 70))
	local tones = { rgb(214, 218, 230), rgb(176, 182, 200), rgb(140, 146, 166) }
	c:blob(Vector3.new(0, y, 0), Vector3.new(r, r, r), 0, function()
		if c:chance(0.18) then
			return rgb(255, 255, 255), NEON
		end
		return tones[c:i(1, #tones)]
	end, { tumble = true })
end

----------------------------------------------------------------------
-- CATALOGO
----------------------------------------------------------------------

local ITEMS = {}

--[[
	Un item del catalogo. fn es el diseno; preset son opciones que trae
	puestas (las de quien lo coloca ganan). size es la caja aproximada a
	escala 1 (para el editor y para no encimarlos al sembrar). parts es el
	costo aproximado en partes con detail = 2. options documenta lo que
	acepta, ademas de las generales (scale, seed, yaw, palette, detail,
	glow).
]]
local function entry(id, label, fn, preset, size, parts, options)
	local it = {
		id = id,
		label = label,
		size = size,
		parts = parts,
		options = options,
		preset = preset,
	}
	function it.build(model, at, rng, theme, opts)
		local merged = {}
		for k, v in pairs(preset or {}) do
			merged[k] = v
		end
		for k, v in pairs(opts or {}) do
			merged[k] = v
		end
		local c = newCtx(model, at, rng, theme or merged.theme, merged)
		fn(c, c.opts)
		return c.stats.parts
	end
	ITEMS[id] = it
	return it
end

local V = Vector3.new

Decor.CATEGORIES = {
	{ id = "d_arboles", label = "Árboles", items = {
		entry("roble", "Roble", roble, nil, V(9, 14, 9), 9, "height, fruit, leaves"),
		entry("roble_frutal", "Árbol frutal", roble, { fruit = true }, V(9, 14, 9), 18, "height, fruit (Color3)"),
		entry("arbol_otono", "Árbol de otoño", roble, { palette = "otono" }, V(9, 14, 9), 9, "height"),
		entry("pino", "Pino", pino, nil, V(9, 12, 9), 52, "tiers, height, snow, form, leaf"),
		entry("abeto", "Abeto nevado", abeto, nil, V(9, 11, 9), 132, "tiers, height"),
		entry("cipres", "Ciprés", cipres, nil, V(5, 11, 5), 29, "height"),
		entry("abedul", "Abedul", abedul, nil, V(5, 14, 4), 17, "height"),
		entry("sauce", "Sauce llorón", sauce, nil, V(9, 10, 9), 28, "height"),
		entry("palmera", "Palmera", palmera, nil, V(12, 13, 12), 65, "height, leaves"),
		entry("cerezo", "Cerezo (sakura)", cerezo, nil, V(10, 11, 9), 29, "height"),
		entry("arbol_facetas", "Árbol low poly", arbolFacetas, nil, V(9, 11, 8), 58, "height"),
		entry("arbol_cubos", "Árbol de cubos", arbolCubos, nil, V(8, 14, 8), 24, "height, fruit"),
		entry("arbol_seco", "Árbol seco", arbolSeco, nil, V(7, 13, 9), 23, "height"),
		entry("baobab", "Baobab", baobab, nil, V(10, 12, 10), 17, "height"),
		entry("arbol_viento", "Árbol de viento (bonsái)", arbolViento, nil, V(10, 9, 10), 10, ""),
		entry("bambu", "Bambú", bambu, nil, V(5, 11, 5), 57, "count"),
	} },
	{ id = "d_plantas", label = "Plantas", items = {
		entry("pasto", "Pasto", pasto, nil, V(2, 2, 2), 11, "count, height"),
		entry("pasto_alto", "Pasto alto", pasto, { height = 3, count = 12 }, V(3, 4, 3), 12, "count, height"),
		entry("espigas", "Espigas (trigo)", espigas, nil, V(3, 5, 3), 24, ""),
		entry("arbusto", "Arbusto", arbusto, nil, V(5, 4, 5), 7, "berries, flowers"),
		entry("arbusto_flores", "Arbusto con flores", arbusto, { berries = true, flowers = true }, V(6, 4, 5), 15, ""),
		entry("arbusto_facetas", "Arbusto low poly", arbustoFacetas, nil, V(6, 5, 6), 51, ""),
		entry("seto", "Seto", seto, nil, V(9, 4, 2), 2, "length, flowers"),
		entry("topiario", "Topiario en maceta", topiario, nil, V(3, 10, 3), 6, "balls (1-3)"),
		entry("helecho", "Helecho", helecho, nil, V(6, 2, 7), 84, ""),
		entry("juncos", "Juncos", juncos, nil, V(2, 5, 3), 16, "count"),
		entry("hongos", "Hongos", hongos, nil, V(3, 3, 4), 40, "count, glow"),
		entry("hojas", "Hojas caídas", hojas, nil, V(6, 1, 6), 17, "count, radius"),
		entry("monton_hojas", "Montón de hojas", montonHojas, nil, V(6, 2, 5), 35, ""),
		entry("lavanda", "Lavanda", lavanda, nil, V(3, 4, 3), 30, ""),
		entry("suculenta", "Suculenta", suculenta, nil, V(2, 2, 2), 18, "pot"),
		entry("suculenta_maceta", "Suculenta en maceta", suculenta, { pot = true }, V(2, 3, 2), 21, ""),
		entry("nenufar", "Nenúfares", nenufar, nil, V(6, 1, 5), 18, "count"),
	} },
	{ id = "d_flores", label = "Flores", items = {
		entry("flores", "Flores", flores, nil, V(5, 2, 4), 29, "count, radius"),
		entry("margaritas", "Margaritas", margaritas, nil, V(3, 2, 3), 43, "count, color"),
		entry("tulipanes", "Tulipanes", tulipanes, nil, V(3, 3, 3), 39, "count"),
		entry("girasol", "Girasol", girasol, nil, V(3, 6, 2), 26, "height"),
	} },
	{ id = "d_desierto", label = "Desierto", items = {
		entry("saguaro", "Cactus saguaro", saguaro, nil, V(5, 9, 5), 16, "height, arms, flower"),
		entry("nopal", "Nopal", nopal, nil, V(4, 6, 5), 8, ""),
		entry("cactus_bola", "Cactus bola", cactusBola, nil, V(5, 4, 4), 24, "count"),
		entry("pilar_roca", "Pilar de roca", pilarRoca, nil, V(5, 10, 5), 11, "height"),
		entry("arco_roca", "Arco de roca", arcoRoca, nil, V(13, 11, 4), 15, "span"),
		entry("meseta", "Meseta", meseta, nil, V(16, 11, 17), 13, "width, height"),
		entry("duna", "Duna", duna, nil, V(25, 9, 14), 32, "length"),
	} },
	{ id = "d_rocas", label = "Rocas y cristales", items = {
		entry("roca", "Roca", roca, nil, V(6, 5, 6), 37, "radius, moss"),
		entry("roca_musgo", "Roca con musgo", roca, { moss = true }, V(6, 5, 6), 37, "radius"),
		entry("piedras", "Piedritas", piedras, nil, V(5, 1, 4), 11, "count"),
		entry("cairn", "Piedras apiladas", cairn, nil, V(4, 4, 4), 5, "count"),
		entry("cristales", "Cristales", cristales, nil, V(4, 6, 5), 73, "count, glow"),
		entry("estalagmita", "Estalagmita", estalagmita, nil, V(6, 9, 6), 36, ""),
		entry("estalactita", "Estalactita (cuelga)", estalactita, nil, V(6, 9, 6), 36, ""),
		entry("iceberg", "Iceberg", iceberg, nil, V(15, 10, 16), 80, "radius"),
	} },
	{ id = "d_paisaje", label = "Paisaje", items = {
		entry("montana", "Montaña", montana, nil, V(42, 28, 41), 80, "radius, height, snow, green"),
		entry("montana_nevada", "Montaña nevada", montana, { snow = true }, V(41, 28, 40), 80, "radius, height"),
		entry("cordillera", "Cordillera", cordillera, nil, V(72, 26, 42), 205, "count, snow"),
		entry("colina", "Colina", colina, nil, V(29, 8, 29), 136, "radius, height"),
		entry("volcan", "Volcán", volcan, nil, V(33, 30, 33), 123, "radius, height, smoke"),
		entry("isla_flotante", "Isla flotante", islaFlotante, nil, V(15, 17, 15), 221, "float, radius, tree"),
		entry("estanque", "Estanque", estanque, nil, V(11, 4, 11), 50, "radius"),
		entry("cascada", "Cascada", cascada, nil, V(13, 13, 11), 22, "height"),
	} },
	{ id = "d_cielo", label = "Cielo", items = {
		entry("nube", "Nube", nube, nil, V(13, 12, 6), 7, "float, length, glow"),
		entry("nube_facetas", "Nube low poly", nubeFacetas, nil, V(13, 10, 8), 72, "float"),
		entry("arcoiris", "Arcoíris", arcoiris, nil, V(22, 13, 4), 80, "radius, pastel"),
		entry("estrella", "Estrella", estrella, nil, V(4, 7, 2), 40, "float, glow"),
		entry("globo", "Globo aerostático", globo, nil, V(8, 15, 8), 27, "float"),
	} },
	{ id = "d_musica", label = "Música", items = {
		entry("nota", "Nota musical", nota, nil, V(3, 7, 1), 5, "kind, color, float, glow"),
		entry("nota_doble", "Notas dobles", nota, { kind = "doble" }, V(5, 7, 1), 7, "color, float, glow"),
		entry("altavoz", "Altavoz", altavoz, nil, V(4, 6, 3), 12, "glow"),
		entry("vinilo", "Disco de vinilo", vinilo, nil, V(6, 6, 2), 7, "flat"),
		entry("teclas", "Teclado de piano", teclas, nil, V(9, 1, 4), 13, "keys, stairs, rainbow"),
		entry("teclas_escalera", "Escalera de piano", teclas, { stairs = true, rainbow = true }, V(9, 4, 4), 13, "keys"),
		entry("ecualizador", "Ecualizador", ecualizador, nil, V(9, 5, 1), 31, "bars, max, glow"),
		entry("metronomo", "Metrónomo", metronomo, nil, V(7, 7, 7), 24, ""),
		entry("auriculares", "Audífonos", auriculares, nil, V(6, 4, 2), 13, ""),
		entry("microfono", "Micrófono", microfono, nil, V(2, 6, 2), 5, ""),
	} },
	{ id = "d_objetos", label = "Objetos", items = {
		entry("valla_blanca", "Valla blanca", valla, { style = "tablas" }, V(10, 3, 1), 25, "length"),
		entry("valla_rustica", "Valla rústica", valla, { style = "rustica" }, V(10, 3, 1), 10, "length"),
		entry("farol", "Farol", farol, { style = "clasico" }, V(2, 10, 2), 13, ""),
		entry("farol_japones", "Farol japonés", farol, { style = "japones" }, V(3, 6, 4), 19, ""),
		entry("farol_moderno", "Farol moderno", farol, { style = "moderno" }, V(1, 9, 4), 4, ""),
		entry("banca", "Banca", banca, nil, V(6, 4, 2), 13, "length"),
		entry("casita", "Casita", casita, nil, V(9, 10, 8), 12, "smoke"),
		entry("molino", "Molino", molino, nil, V(10, 13, 5), 32, ""),
		entry("faro", "Faro", faro, nil, V(9, 14, 8), 61, ""),
		entry("pozo", "Pozo", pozo, nil, V(4, 6, 4), 10, ""),
		entry("torii", "Torii", torii, nil, V(11, 9, 1), 10, ""),
		entry("tronco", "Tronco caído", tronco, nil, V(7, 3, 3), 37, "length"),
		entry("tocon", "Tocón", tocon, nil, V(4, 2, 4), 9, ""),
		entry("letrero", "Letrero", letrero, nil, V(6, 5, 3), 9, "count"),
		entry("columna", "Columna", columna, nil, V(6, 9, 6), 15, "broken"),
		entry("tienda", "Tienda de campaña", tienda, nil, V(5, 5, 6), 5, ""),
		entry("fogata", "Fogata", fogata, nil, V(4, 3, 4), 37, ""),
		entry("calabaza", "Calabazas", calabaza, nil, V(4, 3, 4), 22, "count"),
		entry("muneco_nieve", "Muñeco de nieve", muneco, nil, V(6, 8, 4), 24, ""),
		entry("muro_piedra", "Muro de piedra", muroPiedra, nil, V(10, 3, 2), 17, "length, rows"),
		entry("puente_madera", "Puente de madera", puenteMadera, nil, V(12, 4, 4), 30, "length"),
		entry("barco", "Barquito de vela", barco, nil, V(3, 7, 6), 9, ""),
	} },
	{ id = "d_luces", label = "Luces y fiesta", items = {
		entry("luciernagas", "Luciérnagas", luciernagas, nil, V(6, 5, 6), 10, "count, radius"),
		entry("guirnalda", "Guirnalda de luces", guirnalda, nil, V(12, 6, 1), 23, "length, colors"),
		entry("bola_disco", "Bola de disco", bolaDisco, nil, V(5, 12, 5), 41, "float"),
		entry("farol_noche", "Farol (noche)", farol, { style = "japones", glow = true }, V(3, 6, 4), 19, ""),
		entry("hongos_brillantes", "Hongos brillantes", hongos, { glow = true }, V(3, 3, 4), 40, "count"),
	} },
	{ id = "d_fantasia", label = "Fantasía", items = {
		entry("arbol_caramelo", "Árbol de caramelo", arbolCaramelo, nil, V(7, 12, 7), 21, "height"),
		entry("piruleta", "Piruleta gigante", piruleta, nil, V(5, 9, 1), 6, "height"),
		entry("seta_gigante", "Seta gigante", setaGigante, nil, V(10, 10, 10), 27, "height, glow"),
		entry("arbol_cristal", "Árbol de cristal", arbolCristal, nil, V(7, 9, 6), 86, "height, glow"),
	} },
}

Decor.ITEMS = ITEMS

--[[
	Si la barra de categorias del editor se llena, todo junto en una sola
	categoria "Decorado" (con el mismo formato).
]]
local everything = {}
for _, category in ipairs(Decor.CATEGORIES) do
	for _, it in ipairs(category.items) do
		table.insert(everything, it)
	end
end
Decor.ONE_CATEGORY = { id = "decorado", label = "Decorado", items = everything }

----------------------------------------------------------------------
-- USO SUELTO
----------------------------------------------------------------------

-- Construye un diseno dentro de `model` (como lo hace el catalogo).
function Decor.build(id, model, at, opts)
	local it = ITEMS[id]
	assert(it, "Decor: no existe el diseno " .. tostring(id))
	return it.build(model, at, nil, opts and opts.theme, opts)
end

--[[
	Crea un Model con el diseno y lo deja en `parent`. at: CFrame o
	Vector3 (el punto del suelo donde se apoya). El Model guarda Decor,
	DecorSeed y DecorScale para poder rehacerlo igual.
]]
function Decor.spawn(id, parent, at, opts)
	local it = ITEMS[id]
	assert(it, "Decor: no existe el diseno " .. tostring(id))
	opts = table.clone(opts or {})
	opts.seed = opts.seed or math.random(1, 1073741823)
	local origin = typeof(at) == "CFrame" and at or CFrame.new(at or Vector3.new())
	local model = Instance.new("Model")
	model.Name = it.label
	it.build(model, origin, nil, opts.theme, opts)
	model:SetAttribute("Decor", id)
	model:SetAttribute("DecorSeed", opts.seed)
	model:SetAttribute("DecorScale", opts.scale or 1)
	pcall(function()
		model.WorldPivot = origin
	end)
	model.Parent = parent
	return model
end

--[[
	Mezclas listas para sembrar ({ id = peso }) y la paleta que va con
	cada una.
]]
Decor.BIOMES = {
	bosque = { roble = 3, pino = 2, arbol_facetas = 2, abedul = 1, arbusto = 4, pasto = 10, flores = 3, margaritas = 2, roca = 2, roca_musgo = 1, helecho = 2, hongos = 1, tocon = 1 },
	prado = { pasto = 12, pasto_alto = 3, flores = 6, margaritas = 3, tulipanes = 2, arbusto = 2, roca = 1, espigas = 3 },
	otono = { arbol_otono = 4, roble = 1, hojas = 4, monton_hojas = 2, calabaza = 1, hongos = 2, pasto = 4, tocon = 1 },
	sakura = { cerezo = 4, arbol_viento = 1, arbusto = 2, pasto = 6, flores = 3, roca = 1, farol_japones = 1 },
	nieve = { abeto = 5, pino = 2, roca = 2, piedras = 1, arbol_seco = 1, muneco_nieve = 0.3 },
	desierto = { saguaro = 3, nopal = 2, cactus_bola = 3, roca = 2, piedras = 3, pilar_roca = 1, espigas = 1, arbol_seco = 0.5 },
	tropical = { palmera = 5, arbusto_flores = 2, flores = 2, roca = 1, pasto = 4, helecho = 2 },
	noche = { arbol_cristal = 2, cristales = 3, seta_gigante = 1, hongos_brillantes = 3, luciernagas = 2, pasto = 5, roca = 2 },
	cueva = { estalagmita = 4, cristales = 3, hongos = 3, roca = 3, piedras = 2 },
	pastel = { arbol_caramelo = 3, piruleta = 2, arbol_cubos = 2, arbusto = 2, flores = 3, topiario = 1 },
	musica = { nota = 4, nota_doble = 2, altavoz = 1, vinilo = 1, ecualizador = 1, microfono = 0.5 },
	fiesta = { guirnalda = 1, luciernagas = 2, nota = 2, altavoz = 1, farol_noche = 1 },
}

Decor.BIOME_PALETTE = {
	otono = "otono", sakura = "sakura", nieve = "nieve", desierto = "desierto",
	tropical = "tropical", noche = "noche", cueva = "cueva", pastel = "pastel",
}

--[[
	Siembra `count` disenos al azar (segun los pesos de `mix`) dentro de
	un circulo de `radius` alrededor de `center` (CFrame o Vector3), sin
	encimarlos. Con la misma semilla, el mismo resultado.
	opts: las de siempre (scale, palette, detail, theme...) para todos, y
	  groundAt = function(Vector3) -> Vector3  para apoyar cada uno en el
	  suelo real (por ejemplo con un Raycast hacia abajo).
	  clear = { {Vector3, radio}, ... } zonas que hay que dejar libres
	  (el camino de la linea, por ejemplo).
	Devuelve la lista de Models.
]]
function Decor.scatter(parent, center, radius, mix, count, seed, opts)
	opts = opts or {}
	local rng = Random.new(seed or 1)
	local cf = typeof(center) == "CFrame" and center or CFrame.new(center or Vector3.new())
	local list, total = {}, 0
	for id, weight in pairs(mix) do
		if ITEMS[id] and weight > 0 then
			table.insert(list, { id, weight })
		end
	end
	-- pairs no tiene orden fijo: se ordena para que la semilla mande.
	table.sort(list, function(a, b)
		return a[1] < b[1]
	end)
	for _, e in ipairs(list) do
		total += e[2]
	end
	local placed, models = {}, {}
	if total <= 0 then
		return models
	end
	local tries = 0
	while #models < count and tries < count * 15 do
		tries += 1
		local r = rng:NextNumber(0, total)
		local id = list[#list][1]
		for _, e in ipairs(list) do
			r -= e[2]
			if r <= 0 then
				id = e[1]
				break
			end
		end
		local it = ITEMS[id]
		local scale = (opts.scale or 1) * rng:NextNumber(0.75, 1.25)
		local foot = math.max(it.size.X, it.size.Z) * 0.42 * scale
		local a, d = rng:NextNumber(0, TAU), math.sqrt(rng:NextNumber()) * radius
		local pos = cf:PointToWorldSpace(Vector3.new(math.cos(a) * d, 0, math.sin(a) * d))
		local free = true
		for _, p in ipairs(placed) do
			if (p[1] - pos).Magnitude < p[2] + foot then
				free = false
				break
			end
		end
		for _, zone in ipairs(opts.clear or {}) do
			if (Vector3.new(zone[1].X, pos.Y, zone[1].Z) - pos).Magnitude < zone[2] + foot then
				free = false
				break
			end
		end
		if free then
			table.insert(placed, { pos, foot })
			local o2 = table.clone(opts)
			o2.groundAt, o2.clear = nil, nil
			o2.seed = rng:NextInteger(1, 1073741823)
			o2.scale = scale
			local at = opts.groundAt and opts.groundAt(pos) or pos
			table.insert(models, Decor.spawn(id, parent, CFrame.new(at), o2))
		end
	end
	return models
end

-- Todos los ids, en el orden del catalogo.
function Decor.list()
	local out = {}
	for _, category in ipairs(Decor.CATEGORIES) do
		for _, it in ipairs(category.items) do
			table.insert(out, it.id)
		end
	end
	return out
end

return Decor
