--[[
	Skins
	Los diseños de la linea y las NOTAS, la moneda que se gana jugando. Es
	datos y reglas, sin interfaz: lo usan el servidor (que guarda la
	cartera, cobra y da notas) y el cliente (que pinta la linea, la tienda y
	el selector; lo que se arma en 3D vive en LineLook). Ver README, "La
	tienda".

	Cuatro partes que se llevan a la vez (Skins.SLOTS):
	  figure  un PERSONAJE 3D en la punta (LineSkins, 03/11/2026)
	  line    como se ve la linea: color, material, rayas, brillo... o TU
	          AVATAR: con el diseño "avatar" (Robux) no hay linea, corre tu
	          personaje de Roblox en su lugar
	  trail   la estela que deja la punta: una cinta de luz y/o particulas
	  head    un adorno que flota sobre la punta

	Como se consigue cada diseño:
	  - price: se compra con notas en la tienda;
	  - unlock: se gana por un logro; no se gasta nada, se "reclama";
	  - robux: de pago con Robux (un GamePass: Config.avatarPassId).
	La Clasica es de todos y usa el color de la linea de cada mundo.

	Las cuentas de Config.editors (el dueño) tienen TODO desbloqueado, para
	poder probarlo (Skins.isTester): no se guarda en su cartera, se mira
	cada vez, asi que quitarse de la lista lo deja como cualquiera.

	La cartera, en el registro del jugador (ProgressService):
	  _wallet = { notas = n, skins = { [id] = true }, equipped, trail, head, runner }
]]

local Config = require(script.Parent.Config)
-- (14/11/2026) los personajes 3D son los GUARDIANES de las Pistas: hasta
-- liberarlos no se venden (PLAN_MUNDOS_Y_GUARDIANES.md)
local Pistas = require(script.Parent.Pistas)

local Skins = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

Skins.DEFAULT = "clasica"

--[[
	LINEAS. color: el de la linea (sin color = el del mundo). palette: un
	color por tramo, en rayas. rainbow: el arcoiris tramo a tramo.
	material: un material de Roblox ("Ice", "Foil", "ForceField"...); neon:
	luz pura. transparency, reflectance: como se ve a traves y cuanto
	refleja. glow: una luz que lleva la punta. burst: el color de las
	chispas al girar.

	ESTELAS. ribbon: una cinta de luz detras de la punta (Trail de Roblox):
	{ colors, width, life, light, transparency }. fx: particulas (ver
	Skins.FX). Pueden llevar las dos.

	CABEZAS. deco: el adorno (ver LineLook, que lo arma).
]]
Skins.LIST = {
	-- LINEAS -------------------------------------------------------
	--[[
		El catálogo rehecho el 03/11/2026 (el dueño: "mal hechas, mala
		organización, deberían ser más baratas: son recolores"). Ordenadas
		por FAMILIA (Skins.LINE_FAMILIES; en la tienda salen en ese orden y
		la familia se ve en la ficha), todas baratas, y cada una distinta de
		verdad: sin la textura de campo de fuerza, que casi no se veía.
		  palette  colores que se turnan tramo a tramo (rayas)
		  gradient colores por los que pasa poco a poco (degradado), en
		           `period` tramos
	]]
	{ id = "clasica", name = "Clásica", desc = "El color de cada mundo", tab = "lineas", family = "Clásicas" },
	{ id = "carbon", name = "Carbón", desc = "Negro mate, sobria y elegante", tab = "lineas", family = "Clásicas",
		color = rgb(40, 40, 48), burst = rgb(200, 200, 210), price = 150 },
	{ id = "marfil", name = "Marfil", desc = "Blanco cálido, como una tecla de piano", tab = "lineas", family = "Clásicas",
		color = rgb(242, 234, 216), burst = rgb(255, 250, 235), price = 150 },
	{ id = "rubi", name = "Rubí", desc = "Rojo profundo", tab = "lineas", family = "Clásicas",
		color = rgb(178, 28, 52), burst = rgb(255, 150, 160), price = 150 },
	{ id = "zafiro", name = "Zafiro", desc = "Azul profundo", tab = "lineas", family = "Clásicas",
		color = rgb(32, 72, 170), burst = rgb(150, 190, 255), price = 150 },
	{ id = "jade", name = "Jade", desc = "Verde piedra", tab = "lineas", family = "Clásicas",
		color = rgb(28, 140, 104), burst = rgb(160, 240, 205), price = 150 },
	{ id = "ambar", name = "Ámbar", desc = "Naranja miel", tab = "lineas", family = "Clásicas",
		color = rgb(232, 140, 32), burst = rgb(255, 220, 150), price = 150 },
	{ id = "menta", name = "Menta", desc = "Verde agua suave", tab = "lineas", family = "Clásicas",
		color = rgb(110, 200, 178), burst = rgb(230, 255, 248), price = 150 },
	{ id = "lavanda", name = "Lavanda", desc = "Violeta suave", tab = "lineas", family = "Clásicas",
		color = rgb(150, 124, 214), burst = rgb(225, 210, 255), price = 150 },

	{ id = "neon", name = "Neón Rosa", desc = "Luz pura, rosa fosforito", tab = "lineas", family = "Neón",
		color = rgb(255, 74, 200), neon = true, glow = rgb(255, 90, 210), price = 300 },
	{ id = "neoncian", name = "Neón Cian", desc = "Luz pura, azul eléctrico", tab = "lineas", family = "Neón",
		color = rgb(40, 220, 255), neon = true, glow = rgb(80, 220, 255), price = 300 },
	{ id = "pixel", name = "Neón Lima", desc = "Luz pura, verde de los juegos de antes", tab = "lineas", family = "Neón",
		color = rgb(120, 255, 80), neon = true, glow = rgb(140, 255, 100), price = 300 },
	{ id = "neonvioleta", name = "Neón Violeta", desc = "Luz pura, violeta", tab = "lineas", family = "Neón",
		color = rgb(150, 80, 255), neon = true, glow = rgb(160, 110, 255), price = 300 },
	{ id = "neonsol", name = "Neón Sol", desc = "Luz pura, amarillo dorado", tab = "lineas", family = "Neón",
		color = rgb(255, 196, 40), neon = true, glow = rgb(255, 200, 80), price = 300 },

	{ id = "oro", name = "Oro", desc = "Lámina de oro que brilla", tab = "lineas", family = "Metales y piedra",
		color = rgb(240, 180, 50), material = "Foil", reflectance = 0.2, glow = rgb(255, 210, 110), burst = rgb(255, 240, 170), price = 450 },
	{ id = "plata", name = "Plata", desc = "Metal pulido", tab = "lineas", family = "Metales y piedra",
		color = rgb(200, 205, 214), material = "Metal", reflectance = 0.25, burst = rgb(240, 245, 255), price = 400 },
	{ id = "cobre", name = "Cobre", desc = "Metal rojizo, como un tubo de órgano", tab = "lineas", family = "Metales y piedra",
		color = rgb(190, 104, 60), material = "Metal", reflectance = 0.15, burst = rgb(255, 190, 150), price = 400 },
	{ id = "placa", name = "Acero", desc = "Placa de metal, para los duros", tab = "lineas", family = "Metales y piedra",
		color = rgb(150, 156, 168), material = "DiamondPlate", reflectance = 0.1, burst = rgb(230, 235, 245), price = 400 },
	{ id = "marmol", name = "Mármol", desc = "Piedra blanca de museo", tab = "lineas", family = "Metales y piedra",
		color = rgb(240, 238, 232), material = "Marble", burst = rgb(255, 255, 255), price = 400 },
	{ id = "nogal", name = "Nogal", desc = "Madera oscura, como un violín", tab = "lineas", family = "Metales y piedra",
		color = rgb(120, 74, 44), material = "WoodPlanks", burst = rgb(230, 190, 140), price = 400 },
	{ id = "pizarra", name = "Pizarra", desc = "Piedra gris oscura", tab = "lineas", family = "Metales y piedra",
		color = rgb(70, 74, 82), material = "Slate", burst = rgb(210, 215, 225), price = 400 },

	{ id = "hielo", name = "Hielo", desc = "Hielo de verdad", tab = "lineas", family = "Cristal",
		color = rgb(150, 215, 255), material = "Ice", reflectance = 0.15, glow = rgb(170, 225, 255), burst = rgb(225, 248, 255), price = 500 },
	{ id = "cristal", name = "Cristal", desc = "Se ve el suelo a través", tab = "lineas", family = "Cristal",
		color = rgb(191, 243, 255), material = "Glass", transparency = 0.3, reflectance = 0.35, glow = rgb(200, 245, 255), price = 500 },
	{ id = "obsidiana", name = "Obsidiana", desc = "Cristal negro que refleja", tab = "lineas", family = "Cristal",
		color = rgb(30, 26, 40), material = "Glass", transparency = 0.1, reflectance = 0.4, burst = rgb(190, 170, 255), price = 500 },
	{ id = "fantasma", name = "Fantasma", desc = "Casi invisible: ¿te atreves?", tab = "lineas", family = "Cristal",
		color = rgb(235, 240, 255), material = "Glass", transparency = 0.6, glow = rgb(220, 230, 255), price = 600 },

	{ id = "caramelo", name = "Caramelo", desc = "Rojo y blanco, tramo a tramo", tab = "lineas", family = "Rayas",
		palette = { rgb(220, 50, 64), rgb(250, 248, 244) }, burst = rgb(255, 200, 205), price = 250 },
	{ id = "teclas", name = "Teclas", desc = "Blanco y negro, como un piano", tab = "lineas", family = "Rayas",
		palette = { rgb(245, 242, 234), rgb(30, 30, 36) }, burst = rgb(255, 255, 255), price = 250 },
	{ id = "abeja", name = "Abeja", desc = "Amarillo y negro", tab = "lineas", family = "Rayas",
		palette = { rgb(255, 200, 40), rgb(36, 32, 30) }, burst = rgb(255, 230, 140), price = 250 },
	{ id = "noche", name = "Medianoche", desc = "Azul noche y violeta", tab = "lineas", family = "Rayas",
		palette = { rgb(40, 40, 100), rgb(100, 80, 200) }, burst = rgb(190, 175, 255), price = 250 },
	{ id = "chicle", name = "Chicle", desc = "Rosa y celeste", tab = "lineas", family = "Rayas",
		palette = { rgb(255, 140, 190), rgb(130, 200, 255) }, burst = rgb(255, 230, 245), price = 250 },

	{ id = "atardecer", name = "Atardecer", desc = "De naranja a rosa y a violeta", tab = "lineas", family = "Degradados",
		gradient = { rgb(255, 160, 50), rgb(250, 80, 120), rgb(140, 70, 200) }, period = 12, burst = rgb(255, 210, 180), price = 450 },
	{ id = "oceano", name = "Océano", desc = "Del turquesa al azul hondo", tab = "lineas", family = "Degradados",
		gradient = { rgb(60, 220, 200), rgb(40, 130, 220), rgb(30, 50, 140) }, period = 12, burst = rgb(190, 240, 255), price = 450 },
	{ id = "bosque", name = "Bosque", desc = "Del verde musgo al dorado", tab = "lineas", family = "Degradados",
		gradient = { rgb(40, 110, 60), rgb(120, 170, 60), rgb(230, 190, 70) }, period = 12, burst = rgb(230, 255, 190), price = 450 },
	{ id = "galaxia", name = "Galaxia", desc = "Violeta, azul y rosa, como el espacio", tab = "lineas", family = "Degradados",
		gradient = { rgb(90, 50, 170), rgb(50, 100, 220), rgb(220, 80, 200) }, period = 12, neon = true, glow = rgb(170, 110, 255), burst = rgb(255, 255, 255), price = 600 },
	{ id = "arcoiris", name = "Arcoíris", desc = "Todos los colores, poco a poco", tab = "lineas", family = "Degradados",
		rainbow = true, neon = true, glow = rgb(255, 255, 255), price = 700 },

	{ id = "lava", name = "Lava", desc = "Logro: Ritmo puro", tab = "especiales", family = "De logro",
		color = rgb(255, 110, 20), material = "CrackedLava", glow = rgb(255, 120, 30), burst = rgb(255, 200, 80),
		unlock = { kind = "achievement", id = "ritmo-puro" } },
	{ id = "estrellas", name = "Estrellas", desc = "Logro: Ahorrador", tab = "especiales", family = "De logro",
		gradient = { rgb(60, 50, 160), rgb(139, 123, 255), rgb(255, 230, 160) }, period = 10, neon = true, glow = rgb(170, 160, 255), burst = rgb(255, 255, 255),
		unlock = { kind = "achievement", id = "ahorrador" } },
	{ id = "aurora", name = "Aurora", desc = "Logro: Maratonista", tab = "especiales", family = "De logro",
		gradient = { rgb(60, 255, 170), rgb(60, 180, 255), rgb(170, 90, 255) }, period = 14, neon = true, glow = rgb(120, 255, 210), burst = rgb(220, 255, 240),
		unlock = { kind = "achievement", id = "maratonista" } },

	-- RETIRADAS (03/11/2026): ya no se venden ni se ven en la tienda. Quien
	-- las tenía recibe `replacedBy` (Skins.wallet).
	{ id = "electrica", name = "Eléctrica", retired = true, replacedBy = "neoncian", tab = "lineas", color = rgb(80, 220, 255), neon = true, price = 300 },
	{ id = "toxica", name = "Tóxica", retired = true, replacedBy = "pixel", tab = "lineas", color = rgb(140, 255, 60), neon = true, price = 300 },

	-- ESTELAS: QUITADAS (03/11/2026, "no se ven, quitemos los efectos").
	-- Quedan las fichas para no romper lo guardado, pero no se venden, no
	-- salen en la tienda y LineLook no las arma.
	{ id = "sinestela", kind = "trail", name = "Sin estela", desc = "Solo la línea", tab = "estelas", retired = true },
	{ id = "cinta", kind = "trail", name = "Cinta", tab = "estelas", retired = true, price = 300 },
	{ id = "humo", kind = "trail", name = "Humo", tab = "estelas", retired = true, price = 400 },
	{ id = "chispas", kind = "trail", name = "Chispas", tab = "estelas", retired = true, price = 500 },
	{ id = "nieve", kind = "trail", name = "Nieve", tab = "estelas", retired = true, price = 600 },
	{ id = "burbujas", kind = "trail", name = "Burbujas", tab = "estelas", retired = true, price = 700 },
	{ id = "rayos", kind = "trail", name = "Rayos", tab = "estelas", retired = true, price = 1100 },
	{ id = "fuego", kind = "trail", name = "Fuego", tab = "estelas", retired = true, price = 1300 },
	{ id = "estelaarcoiris", kind = "trail", name = "Arcoíris", tab = "estelas", retired = true, price = 1800 },
	{ id = "confeti", kind = "trail", name = "Confeti", tab = "estelas", retired = true, replacedBy = "vinilo", unlock = { kind = "achievement", id = "perfecto" } },
	{ id = "polvo", kind = "trail", name = "Polvo de estrellas", tab = "estelas", retired = true, replacedBy = "aurora", unlock = { kind = "achievement", id = "maratonista" } },

	-- ADORNOS -------------------------------------------------------
	--[[
		Rehechos el 03/11/2026 ("unos muy pequeños, otros no se ven"): de
		cubitos (voxel, como los personajes), del tamaño de la línea, puestos
		SOBRE la punta o flotando justo encima. Ver LineLook, DECOS.
	]]
	{ id = "sincabeza", kind = "head", name = "Sin adorno", desc = "Solo la línea", tab = "cabezas" },
	{ id = "nota", kind = "head", name = "Corchea", desc = "Una nota musical que flota y se mece", tab = "cabezas", deco = "nota", price = 250 },
	{ id = "estrella", kind = "head", name = "Estrella", desc = "Una estrella dorada que gira", tab = "cabezas", deco = "estrella", price = 250 },
	{ id = "gema", kind = "head", name = "Diamante", desc = "Un diamante como los del nivel", tab = "cabezas", deco = "gema", price = 300 },
	{ id = "gafas", kind = "head", name = "Gafas de sol", desc = "Gafas de píxel, para los que van sobrados", tab = "cabezas", deco = "gafas", price = 300 },
	{ id = "orejas", kind = "head", name = "Orejas de gato", desc = "Dos orejitas puntiagudas", tab = "cabezas", deco = "orejas", price = 300 },
	{ id = "flor", kind = "head", name = "Flor", desc = "Una flor de cinco pétalos", tab = "cabezas", deco = "flor", price = 300 },
	{ id = "antena", kind = "head", name = "Antena", desc = "Con luz que parpadea", tab = "cabezas", deco = "antena", price = 350 },
	{ id = "auriculares", kind = "head", name = "Auriculares", desc = "Para escuchar la canción mejor", tab = "cabezas", deco = "auriculares", price = 400 },
	{ id = "copa", kind = "head", name = "Sombrero de copa", desc = "Elegante, con cinta roja", tab = "cabezas", deco = "copa", price = 450 },
	{ id = "vaquero", kind = "head", name = "Sombrero vaquero", desc = "Cuero y cinta, para el lejano oeste", tab = "cabezas", deco = "vaquero", price = 450 },
	{ id = "alas", kind = "head", name = "Alas", desc = "Dos alas blancas que aletean", tab = "cabezas", deco = "alas", price = 700 },
	{ id = "halo", kind = "head", name = "Halo", desc = "Logro: Con estilo", tab = "cabezas", deco = "halo",
		unlock = { kind = "achievement", id = "estiloso" } },
	{ id = "corona", kind = "head", name = "Corona", desc = "Logro: Realeza", tab = "cabezas", deco = "corona",
		unlock = { kind = "achievement", id = "rey" } },
	{ id = "vinilo", kind = "head", name = "Vinilo", desc = "Logro: Perfecto", tab = "cabezas", deco = "vinilo",
		unlock = { kind = "achievement", id = "perfecto" } },
	-- Retirados: los cambia por uno parecido.
	{ id = "cubo", kind = "head", name = "Cubo", retired = true, replacedBy = "gema", tab = "cabezas", price = 400 },
	{ id = "orbita", kind = "head", name = "Órbita", retired = true, replacedBy = "estrella", tab = "cabezas", price = 800 },
	{ id = "gorro", kind = "head", name = "Gorro de fiesta", retired = true, replacedBy = "copa", tab = "cabezas", price = 1400 },

	-- TU AVATAR: un diseño de linea que la REEMPLAZA. Los tramos de la
	-- linea se vuelven invisibles (Skins.apply) y corre tu personaje
	-- (LineLook). `color` es el de las chispas y los estallidos.
	{ id = "avatar", name = "Tu avatar", desc = "Tu personaje de Roblox ES la línea: corre en su lugar", tab = "especiales",
		avatar = true, color = rgb(255, 110, 146), robux = Config.avatarPrice or 199 },

	-- EL PACK PREMIUM (Robux, ver Premium): tres piezas que solo trae el
	-- pase `pack`. `pass` dice que pase las da.
	-- (18/11/2026, segunda vuelta) el dueño: "su textura está bugueada y es
	-- demasiado simple". Fuera el cristal (fallaba en los tramos): cada
	-- tramo es un trozo de nebulosa (magenta, violeta, turquesa, oro) con
	-- un CIELO DE ESTRELLAS encima, en todas sus caras (`stars`).
	{ id = "nebulosa", name = "Nebulosa", desc = "Premium: cada tramo, un trozo de nebulosa con su cielo de estrellas", tab = "especiales",
		palette = { rgb(206, 72, 170), rgb(112, 72, 214), rgb(44, 160, 196), rgb(222, 162, 74) }, stars = true, reflectance = 0.06,
		glow = rgb(220, 170, 255), burst = rgb(255, 255, 255), robux = (Config.premium or {}).packPrice or 249, pass = "pack" },
	{ id = "cometa", kind = "trail", name = "Cometa", tab = "especiales", retired = true, replacedBy = "alasoro",
		robux = (Config.premium or {}).packPrice or 249, pass = "pack" },
	-- (18/11/2026) rehechas (LineDecosPremium): el dueño, "se ven terribles"
	{ id = "alasoro", kind = "head", name = "Alas de oro", desc = "Premium: alas de oro pulido, tres filas de plumas y un zafiro en cada hombro", tab = "especiales",
		deco = "alasoro", robux = (Config.premium or {}).packPrice or 249, pass = "pack" },
	{ id = "coronadiamante", kind = "head", name = "Corona de diamante", desc = "Premium: corona de oro con perlas, gemas y terciopelo, y un diamante que flota y gira", tab = "especiales",
		deco = "coronadiamante", robux = (Config.premium or {}).packPrice or 249, pass = "pack" },
	-- (18/11/2026) LOS ACCESORIOS DE ROBUX, cada uno con su pase (Premium.PASSES)
	{ id = "auradorada", kind = "head", name = "Aura dorada", desc = "Tres anillos de oro que orbitan tu línea y motas de oro que suben", tab = "especiales",
		deco = "auradorada", robux = 179, pass = "aura" },
	{ id = "haloluz", kind = "head", name = "Halo de luz", desc = "Un halo de oro pulido con cuentas de cristal que brillan por turnos", tab = "especiales",
		deco = "haloluz", robux = 129, pass = "halo" },
	{ id = "capareal", kind = "head", name = "Capa real", desc = "Terciopelo granate con ribete de oro y cuello de armiño que ondea al correr", tab = "especiales",
		deco = "capareal", robux = 199, pass = "capa" },
	{ id = "gafasestrella", kind = "head", name = "Gafas estrella", desc = "Gafas de estrella con montura de oro y cristal ahumado, con su destello", tab = "especiales",
		deco = "gafasestrella", robux = 99, pass = "gafas" },
	{ id = "estelanotas", kind = "head", name = "Estela de notas", desc = "Seis notas de oro que giran a tu alrededor al ritmo y dejan tu canción", tab = "especiales",
		deco = "estelanotas", robux = 149, pass = "notas" },

	-- DEL LAGO: solo sale pescando, con poca suerte (Minigames.fish).
	{ id = "pez", kind = "head", name = "Pececito", desc = "Sale pescando en el lago (¡muy raro!)", tab = "especiales",
		deco = "pez", fish = true, unlock = { kind = "fish" } },

	-- PERSONAJES 3D: el que no lleva ninguno.
	{ id = "sinfigura", kind = "figure", name = "Sin personaje", desc = "Solo la línea", tab = "figuras" },
}

--[[
	LOS PERSONAJES 3D (03/11/2026): las 36 skins del paquete LineSkins
	(ReplicatedStorage.DancingLine.LineSkins), modelos 3D animados que van
	en la punta de la linea con su propia estela y sus huellas. Son una
	cuarta parte (slot "figure"): con uno puesto, la linea se pinta con sus
	colores y el adorno y la estela normales se apagan (LineLook).

	Aqui solo van sus datos (id, nombre, tema, rareza y precio), para que
	el servidor pueda cobrar y validar sin cargar los modelos; la prueba
	LineSkins.spec comprueba que coinciden con el paquete. Precio por
	rareza (Skins.FIGURE_PRICE).
]]
Skins.FIGURE_PRICE = { Rara = 2500, ["Épica"] = 4000, Legendaria = 6500 }
--[[
	Las que NO giran con la línea (03/11/2026): formas que ya se mueven
	solas (espirales, órbitas, anillos). Girarlas 90° en cada toque se
	veía trabado; van siempre mirando igual y su estela sigue el camino.
]]
Skins.FIGURE_STEADY = {
	teseracto = true, helice_adn = true, galaxia_espiral = true, ecualizador = true, giroscopio = true,
	nucleo_atomico = true, copo_nieve = true,
}
Skins.FIGURE_THEMES = { "Animales", "Personajes", "Naturaleza", "Fantasía", "Sci-Fi", "Abstractas" }
Skins.FIGURES = {
	{ "oso_explorador", "Osito Explorador", "Animales", "Rara", "Un osito con sombrero y mochila que no para de explorar" },
	{ "zorro_artico", "Zorro Ártico", "Animales", "Épica", "Blanco como la nieve, con bufanda turquesa" },
	{ "pinguino_tobogan", "Pingüino Tobogán", "Animales", "Rara", "Se tira de barriga con su gorro de invierno" },
	{ "colibri_esmeralda", "Colibrí Esmeralda", "Animales", "Épica", "Aletea tan rápido que casi no se ve" },
	{ "rana_saltarina", "Rana Saltarina", "Animales", "Rara", "Salta de tramo en tramo, croac" },
	{ "oso_polar", "Oso Polar con Gafas", "Animales", "Épica", "Un sabio del hielo con sus gafas redondas" },
	{ "chiva_patinadora", "Chiva Patinadora", "Animales", "Legendaria", "Una cabra con patines que no se cae nunca" },
	{ "gato_raton", "Gato y Ratón", "Animales", "Legendaria", "El gato persigue al ratón... sin alcanzarlo" },
	{ "chiguiro_zen", "Chigüiro Zen", "Animales", "Épica", "Tranquilo, con una mandarina en la cabeza" },
	{ "tucan", "Tucán", "Animales", "Épica", "Un pico de todos los colores" },
	{ "ajolote", "Ajolote", "Animales", "Épica", "Rosa, sonriente y con branquias de colores" },
	{ "t_rex", "T-Rex", "Animales", "Legendaria", "Bracitos cortos, rugido enorme" },
	{ "morita", "Morita", "Personajes", "Legendaria", "La perrita del creador del juego, con su pelota de tenis" },
	{ "pareja_gala", "Pareja de Gala", "Personajes", "Legendaria", "Bailan cogidos de la mano y dan la vuelta en cada giro" },
	{ "abuelo_obrero", "Abuelo Obrero", "Personajes", "Legendaria", "Trabajador de toda la vida, deja cemento a su paso" },
	{ "astronauta", "Astronauta", "Personajes", "Legendaria", "Directo desde el espacio, casco y todo" },
	{ "flor_cerezo", "Flor de Cerezo", "Naturaleza", "Épica", "Pétalos rosas que se quedan en el camino" },
	{ "bellota_surfista", "Bellota Surfista", "Naturaleza", "Rara", "Surfea sobre una hoja de arce" },
	{ "geoda_amatista", "Geoda de Amatista", "Naturaleza", "Legendaria", "Cristales violetas que brillan" },
	{ "copo_nieve", "Copo de Nieve", "Naturaleza", "Épica", "Un copo perfecto que gira y gira" },
	{ "seta_luminosa", "Seta Luminosa", "Naturaleza", "Épica", "Brilla en la oscuridad del bosque" },
	{ "dragon_bebe", "Dragón Bebé", "Fantasía", "Legendaria", "Pequeño pero escupe fuego en los giros" },
	{ "fenix", "Fénix", "Fantasía", "Legendaria", "Un pájaro de fuego que renace" },
	{ "fantasmita", "Fantasmita", "Fantasía", "Épica", "Asusta poquito y lleva su farol" },
	{ "rey_slime", "Rey Slime", "Fantasía", "Legendaria", "Gelatinoso, verde y con corona" },
	{ "grimorio_arcano", "Grimorio Arcano", "Fantasía", "Épica", "Un libro de hechizos que pasa sus páginas" },
	{ "platillo_volador", "Platillo Volador", "Sci-Fi", "Épica", "Un marcianito al volante" },
	{ "cohete_retro", "Cohete Retro", "Sci-Fi", "Rara", "Como en las pelis de antes" },
	{ "robot_monociclo", "Robot Monociclo", "Sci-Fi", "Épica", "Un robot que va sobre una sola rueda" },
	{ "nucleo_atomico", "Núcleo Atómico", "Sci-Fi", "Épica", "Electrones que giran sin parar" },
	{ "sonda_satelite", "Sonda Satélite", "Sci-Fi", "Rara", "Con sus paneles solares abiertos" },
	{ "teseracto", "Teseracto", "Abstractas", "Legendaria", "Un cubo dentro de otro cubo, en cuatro dimensiones" },
	{ "helice_adn", "Hélice de ADN", "Abstractas", "Épica", "La espiral de la vida, en colores" },
	{ "galaxia_espiral", "Galaxia Espiral", "Abstractas", "Legendaria", "Estrellas girando alrededor de un sol" },
	{ "ecualizador", "Ecualizador", "Abstractas", "Épica", "Barras que bailan al ritmo de la música" },
	{ "giroscopio", "Giroscopio", "Abstractas", "Legendaria", "Anillos de oro que giran en todas direcciones" },
}
for _, f in ipairs(Skins.FIGURES) do
	table.insert(Skins.LIST, {
		id = f[1], kind = "figure", figure = f[1], name = f[2], theme = f[3], figureRarity = f[4],
		desc = f[5], tab = "figuras", price = Skins.FIGURE_PRICE[f[4]],
	})
end
-- (14/11/2026) los 102 adornos nuevos (SkinsAdornos; su dibujo, en
-- LineDecosExtra del cliente)
for _, f in ipairs(require(script.Parent.SkinsAdornos)) do
	table.insert(Skins.LIST, f)
end

local function figuresOf(rarity)
	local out = {}
	for _, s in ipairs(Skins.LIST) do
		if s.figure and (rarity == nil or s.figureRarity == rarity) then
			table.insert(out, s)
		end
	end
	return out
end

function Skins.today()
	return math.floor(os.time() / 86400)
end

-- El personaje destacado del día: uno legendario que cambia cada día. La
-- tienda (su portada) y la plataforma del centro de la tienda del lobby
-- enseñan el mismo.
function Skins.featuredFigure(day)
	local legends = figuresOf("Legendaria")
	return legends[((day or Skins.today()) * 7) % math.max(#legends, 1) + 1]
end

--[[
	Los de las vitrinas de la tienda del lobby (8): Morita y la Pareja de
	Gala siempre (son de la familia del creador), y seis más que cambian
	cada día, sin repetir el destacado.
]]
Skins.SHOWCASE_ALWAYS = { "morita", "pareja_gala" }
function Skins.showcaseFigures(day)
	day = day or Skins.today()
	local featured = Skins.featuredFigure(day)
	local out, seen = {}, { [featured and featured.id or ""] = true }
	for _, id in ipairs(Skins.SHOWCASE_ALWAYS) do
		local s = Skins.byId(id)
		if s and not seen[id] then
			seen[id] = true
			table.insert(out, s)
		end
	end
	local all = figuresOf(nil)
	local k = 0
	while #out < 8 and k < #all * 3 do
		k += 1
		local s = all[(day * 13 + k * 5) % #all + 1]
		if not seen[s.id] then
			seen[s.id] = true
			table.insert(out, s)
		end
	end
	return out
end

-- Las familias de líneas, en el orden en que salen en la tienda.
Skins.LINE_FAMILIES = { "Clásicas", "Neón", "Metales y piedra", "Cristal", "Rayas", "Degradados", "De logro" }

-- Si un diseño se ve en la tienda (los retirados no).
function Skins.visible(skin)
	return skin ~= nil and not skin.retired
end

Skins.TABS = {
	{ id = "todo", label = "Todo" }, { id = "figuras", label = "Personajes 3D" }, { id = "lineas", label = "Líneas" },
	{ id = "estelas", label = "Estelas" }, { id = "cabezas", label = "Cabezas" }, { id = "especiales", label = "Especiales" },
}

-- Que se puede llevar a la vez: una pieza de cada parte, la gratis de
-- cada una, donde se guarda en la cartera y el atributo del jugador que
-- la dice.
Skins.SLOTS = {
	line = { field = "equipped", default = "clasica", attribute = "Skin" },
	trail = { field = "trail", default = "sinestela", attribute = "Trail" },
	head = { field = "head", default = "sincabeza", attribute = "Head" },
	-- Un personaje 3D (LineSkins) en la punta de la linea.
	figure = { field = "figure", default = "sinfigura", attribute = "Figure" },
}

function Skins.kindOf(skin)
	return (skin and skin.kind) or "line"
end

local byId = {}
for _, skin in ipairs(Skins.LIST) do
	byId[skin.id] = skin
end

function Skins.byId(id)
	return byId[id]
end

--[[
	La rareza de un diseño (solo para la tienda: el color del borde de su
	ficha). Sale del precio; los de logro son "especial" y los de Robux
	"premium".
]]
Skins.RARITY = {
	gratis = { label = "Gratis", color = rgb(170, 178, 196) },
	comun = { label = "Común", color = rgb(140, 200, 170) },
	rara = { label = "Rara", color = rgb(90, 170, 255) },
	epica = { label = "Épica", color = rgb(176, 110, 255) },
	legendaria = { label = "Legendaria", color = rgb(255, 176, 50) },
	especial = { label = "De logro", color = rgb(255, 110, 150) },
	premium = { label = "Premium", color = rgb(255, 214, 80) },
	lago = { label = "Del lago", color = rgb(90, 200, 230) },
}
function Skins.rarity(skin)
	if not skin then
		return "gratis"
	elseif skin.figureRarity then
		-- Los personajes 3D traen su rareza del paquete.
		return ({ Rara = "rara", ["Épica"] = "epica", Legendaria = "legendaria" })[skin.figureRarity] or "rara"
	elseif skin.fish then
		return "lago"
	elseif skin.robux then
		return "premium"
	elseif skin.unlock then
		return "especial"
	elseif not skin.price then
		return "gratis"
	elseif skin.price <= 200 then
		return "comun"
	elseif skin.price <= 350 then
		return "rara"
	elseif skin.price <= 500 then
		return "epica"
	end
	return "legendaria"
end

-- Las cuentas que lo tienen todo (para probar): las del editor.
function Skins.isTester(userId)
	return typeof(userId) == "number" and Config.editors[userId] == true
end

----------------------------------------------------------------------
-- Cartera y logros
----------------------------------------------------------------------

-- Una cartera limpia a partir de lo guardado (o de nada).
function Skins.wallet(raw)
	local w = { notas = 0, skins = {} }
	for _, slot in pairs(Skins.SLOTS) do
		w[slot.field] = slot.default
	end
	if typeof(raw) ~= "table" then
		return w
	end
	if typeof(raw.notas) == "number" and raw.notas == raw.notas then
		w.notas = math.clamp(math.floor(raw.notas), 0, 1e9)
	end
	if typeof(raw.skins) == "table" then
		for id, owned in pairs(raw.skins) do
			if owned == true and byId[id] then
				w.skins[id] = true
				-- Retirado: se cambia por su reemplazo (03/11/2026).
				local new = byId[id].replacedBy
				if new and byId[new] then
					w.skins[new] = true
				end
			end
		end
	end
	for kind, slot in pairs(Skins.SLOTS) do
		local id = raw[slot.field]
		if typeof(id) == "string" and byId[id] and Skins.kindOf(byId[id]) == kind then
			w[slot.field] = id
		end
	end
	-- Lo puesto retirado: su reemplazo si es de la misma parte (y lo tiene);
	-- si no, lo de por defecto.
	for kind, slot in pairs(Skins.SLOTS) do
		local skin = byId[w[slot.field]]
		if skin and skin.retired and skin.id ~= slot.default then
			local new = skin.replacedBy and byId[skin.replacedBy]
			w[slot.field] = slot.default
			-- Solo si el reemplazo es de la misma parte (una estela retirada
			-- no se pone un adorno sola).
			if new and not new.retired and Skins.kindOf(new) == kind and w.skins[new.id] then
				w[slot.field] = new.id
			end
		end
	end
	return w
end

--[[
	Lo que cuenta para los logros, a partir del progreso del jugador y de
	los niveles de cada mundo ({ [mundo] = { ids } }):
	{ crowns = total de coronas, worlds = { [mundo] = true si completo todos } }
]]
function Skins.stats(progress, levelsByWorld)
	-- freed: los guardianes liberados (Pistas.freed)
	local stats = { crowns = 0, worlds = {}, achievements = {}, freed = Pistas.freed(progress) }
	if progress and typeof(progress._achievements) == "table" then
		stats.achievements = progress._achievements
	end
	for id, entry in pairs(progress or {}) do
		if typeof(entry) == "table" and typeof(id) == "string" and id:sub(1, 1) ~= "_" then
			stats.crowns += typeof(entry.crowns) == "number" and entry.crowns or 0
		end
	end
	for world, ids in pairs(levelsByWorld or {}) do
		local all = #ids > 0
		for _, id in ipairs(ids) do
			local entry = progress and progress[id]
			local done = entry == true or (typeof(entry) == "table" and entry.done == true)
			if not done then
				all = false
			end
		end
		stats.worlds[world] = all
	end
	return stats
end

function Skins.unlocked(skin, stats)
	local u = skin and skin.unlock
	if not u or not stats then
		return false
	end
	if u.kind == "world" then
		return stats.worlds[u.id] == true
	elseif u.kind == "crowns" then
		return stats.crowns >= u.count
	elseif u.kind == "achievement" then
		return stats.achievements ~= nil and stats.achievements[u.id] == true
	end
	return false
end

-- (14/11/2026) Si es un guardián que el Silencio aún tiene enmudecido: en la
-- tienda sale en silueta gris y no se vende. Lo que ya era tuyo no cambia.
function Skins.guardianLocked(skin, stats)
	return skin ~= nil and Pistas.locked(skin.id, stats and stats.freed)
end

-- Si el diseño es del jugador (para usarlo). userId: para las cuentas que
-- lo tienen todo (Skins.isTester).
function Skins.owns(wallet, skin, stats, userId)
	if not skin then
		return false
	end
	local slot = Skins.SLOTS[Skins.kindOf(skin)]
	if skin.id == Skins.DEFAULT or (slot and skin.id == slot.default) then
		return true
	end
	if Skins.isTester(userId) then
		return true
	end
	if wallet.skins[skin.id] then
		return true
	end
	return skin.unlock ~= nil and Skins.unlocked(skin, stats)
end

--[[
	Comprar (o reclamar, si es de logro). Devuelve la cartera nueva (no
	toca la que recibe) o nil y el motivo. La usa el servidor; el cliente
	la usa solo para saber que boton mostrar. Lo de Robux no se compra
	aqui: lo da el servidor al ver el GamePass (ProgressService).
]]
-- `price` (12/11/2026): el precio de oferta, si lo hay (Offers.notasPrice;
-- lo pasa el servidor, nunca el cliente).
function Skins.buy(wallet, id, stats, price)
	local skin = byId[id]
	if not skin then
		return nil, "no existe"
	end
	if skin.retired then
		return nil, "ya no se vende"
	end
	if skin.robux then
		return nil, "es de Robux"
	end
	local slot = Skins.SLOTS[Skins.kindOf(skin)]
	if wallet.skins[id] or id == Skins.DEFAULT or (slot and id == slot.default) then
		return nil, "ya es tuya"
	end
	if Skins.guardianLocked(skin, stats) then
		return nil, "Sigue enmudecido: libéralo en su Pista"
	end
	local out = table.clone(wallet)
	out.skins = table.clone(wallet.skins)
	if skin.unlock then
		if not Skins.unlocked(skin, stats) then
			return nil, skin.desc
		end
	elseif skin.price then
		local cost = price or skin.price
		if wallet.notas < cost then
			return nil, "te faltan notas"
		end
		out.notas -= cost
	else
		return nil, "no se vende"
	end
	out.skins[id] = true
	return out
end

--[[
	Cuantas notas da una corrida aceptada. Completar paga mas; morir paga
	por lo recorrido. Diamantes y coronas suman. Ninguna corrida da mucho:
	se juntan jugando, no repitiendo el primer segundo.
]]
function Skins.reward(finished, fraction, diamonds, crowns)
	diamonds = diamonds or 0
	crowns = crowns or 0
	if finished then
		return 20 + 3 * diamonds + 6 * crowns
	end
	return math.floor(math.clamp(fraction or 0, 0, 1) * 12) + 2 * diamonds + 4 * crowns
end

----------------------------------------------------------------------
-- Como se ve la linea
----------------------------------------------------------------------

-- El color del tramo numero `index` de la linea (theme: el del mundo).
function Skins.lineColor(skin, theme, index)
	if skin and skin.rainbow then
		return Color3.fromHSV(((index or 0) * 0.085) % 1, 0.72, 1)
	end
	if skin and skin.palette then
		return skin.palette[((index or 1) - 1) % #skin.palette + 1]
	end
	if skin and skin.gradient then
		-- Ida y vuelta por los colores, poco a poco, en `period` tramos.
		local colors = skin.gradient
		local period = skin.period or 12
		local t = (((index or 1) - 1) % (period * 2)) / period
		if t > 1 then
			t = 2 - t
		end
		local x = t * (#colors - 1)
		local i = math.clamp(math.floor(x) + 1, 1, #colors - 1)
		return colors[i]:Lerp(colors[i + 1], x - (i - 1))
	end
	return (skin and skin.color) or (theme and theme.trail) or rgb(240, 82, 66)
end

-- Pinta un tramo de la linea.
function Skins.apply(part, skin, theme, index)
	part.Color = Skins.lineColor(skin, theme, index)
	-- (12/11/2026) las líneas "neón" ya no brillan (afectaban el juego): mate
	if skin and skin.neon then
		part.Material = Enum.Material.SmoothPlastic
	elseif skin and skin.material then
		part.Material = Enum.Material[skin.material]
	else
		part.Material = Enum.Material.SmoothPlastic
	end
	-- Con el avatar no hay linea: los tramos existen (la camara y la
	-- estela los siguen) pero no se ven.
	part.Transparency = (skin and skin.avatar) and 1 or (skin and skin.transparency) or 0
	part.Reflectance = (skin and skin.reflectance) or 0
	-- (18/11/2026) las líneas con cielo de estrellas (Nebulosa): una
	-- textura en cada cara; se quitan al poner otra línea en la misma pieza
	for _, ch in ipairs(part:GetChildren()) do
		if ch.Name == "SkinEstrellas" then
			ch:Destroy()
		end
	end
	if skin and skin.stars then
		for _, face in ipairs({ Enum.NormalId.Top, Enum.NormalId.Left, Enum.NormalId.Right, Enum.NormalId.Front, Enum.NormalId.Back }) do
			local t = Instance.new("Texture")
			t.Name = "SkinEstrellas"
			t.Texture = Skins.STAR_TEXTURE
			t.Face = face
			t.StudsPerTileU = 9
			t.StudsPerTileV = 9
			t.Transparency = 0.4
			t.Parent = part
		end
	end
end
-- Un cielo de estrellas (dl-assets-v2, Tex_Espacio_Estrellas, subido el 18/11/2026).
Skins.STAR_TEXTURE = "rbxassetid://118321700670332"

-- El color de las chispas al girar.
function Skins.burstColor(skin, theme, index)
	return (skin and skin.burst) or Skins.lineColor(skin, theme, index)
end

----------------------------------------------------------------------
-- Las particulas de las estelas (LineLook las arma)
----------------------------------------------------------------------

Skins.TEXTURES = {
	sparkle = "rbxasset://textures/particles/sparkles_main.dds",
	fire = "rbxasset://textures/particles/fire_main.dds",
	smoke = "rbxasset://textures/particles/smoke_main.dds",
	glow = "rbxasset://textures/particles/forcefield_glow_main.dds",
}

--[[
	Como es cada estela de particulas: textura, cuantas por segundo, cuanto
	viven, a que velocidad salen, tamano (al nacer y al morir), color (o
	arcoiris), dispersion, aceleracion (la gravedad o lo que suba) y una luz
	si brilla.
]]
Skins.FX = {
	chispas = { texture = "sparkle", rate = 40, life = { 0.4, 0.8 }, speed = { 2, 5 }, size = { 0.5, 0 }, color = rgb(255, 220, 110), spread = 180, light = rgb(255, 200, 90) },
	nieve = { texture = "sparkle", rate = 30, life = { 1.5, 2.5 }, speed = { 0.5, 1.5 }, size = { 0.35, 0.2 }, color = rgb(255, 255, 255), spread = 180, accel = Vector3.new(0, -4, 0) },
	humo = { texture = "smoke", rate = 18, life = { 0.8, 1.4 }, speed = { 0.5, 1.5 }, size = { 1.2, 2.6 }, color = rgb(200, 204, 214), spread = 40, accel = Vector3.new(0, 2, 0), fade = 0.4 },
	burbujas = { texture = "glow", rate = 14, life = { 1.2, 2 }, speed = { 0.5, 1.5 }, size = { 0.5, 0.9 }, color = rgb(160, 225, 255), spread = 60, accel = Vector3.new(0, 3, 0), fade = 0.3 },
	rayos = { texture = "sparkle", rate = 70, life = { 0.12, 0.3 }, speed = { 6, 12 }, size = { 0.6, 0 }, color = rgb(140, 230, 255), spread = 180, light = rgb(120, 200, 255) },
	fuego = { texture = "fire", rate = 50, life = { 0.3, 0.6 }, speed = { 1, 3 }, size = { 1.5, 0.2 }, color = rgb(255, 140, 40), spread = 25, accel = Vector3.new(0, 8, 0), light = rgb(255, 150, 60) },
	confeti = { texture = "sparkle", rate = 45, life = { 0.8, 1.4 }, speed = { 4, 8 }, size = { 0.45, 0.3 }, color = rgb(255, 120, 200), spread = 90, accel = Vector3.new(0, -14, 0), rainbow = true },
	polvo = { texture = "sparkle", rate = 50, life = { 1, 2 }, speed = { 0.2, 1 }, size = { 0.4, 0 }, color = rgb(200, 180, 255), spread = 180, light = rgb(170, 140, 255) },
	estelar = { texture = "sparkle", rate = 60, life = { 0.8, 1.6 }, speed = { 1, 3 }, size = { 0.6, 0 }, color = rgb(255, 230, 160), spread = 180, rainbow = true, light = rgb(255, 210, 230) },
}

-- Los colores del arcoiris, para estelas y fichas.
Skins.RAINBOW = { rgb(255, 80, 80), rgb(255, 170, 60), rgb(255, 230, 80), rgb(80, 220, 140), rgb(90, 170, 255), rgb(170, 110, 255) }

return Skins
