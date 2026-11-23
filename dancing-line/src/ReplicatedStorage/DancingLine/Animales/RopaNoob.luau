--[[
	RopaNoob (21/11/2026): LOS 40 TRAJES DE LOS NOOBS (8 zonas x 5), en datos.

	El dueño: "la ropa de los noobs es muy sencilla y los sombreros no se ven
	bien, no se ve nada orgánico y bien trabajado". Antes eran cajas de color
	pegadas al cuerpo y sombreros de bloques. Ahora:
	  - la ROPA es ropa de Roblox de verdad (Shirt y Pants sobre un cuerpo R6),
	    dibujada para cada traje por tools/noobs/ropa.ps1 a partir de estos
	    datos: tela con textura, sombras, costuras, cuadros, peto, chaleco,
	    botones, bolsillos, faja, kimono, abrigo acolchado, botas...;
	  - los SOMBREROS son mallas 3D generadas en Studio (SOMBREROS, con su
	    malla, su textura, su tamaño y dónde se ponen).
	Lo usan LobbyFauna (el cuerpo) y el dibujante (lune run
	tools/noobs/ropa_json.luau escribe el JSON que lee ropa.ps1).

	Cada traje:
	  c      color de la camisa          a   color de acento (cuadros, peto...)
	  p      color del pantalón          s   "largo" o "corto" (mangas)
	  pat    "liso" | "cuadros" | "rayas"
	  over   lo que se dibuja encima de la camisa: "peto", "chaleco",
	         "botones", "bolsillos", "cuello", "faja", "kimono", "parka",
	         "poncho", "bufanda", "tirantes"
	  pover  lo del pantalón: "botas", "cinturon", "bolsillos", "rodilleras",
	         "tunica" (el pantalón del color de la camisa, como una túnica)
	  mano   color de la mano (manoplas); si no, la piel amarilla del noob
	  hat    el sombrero (clave de SOMBREROS); tint: su tinte (opcional)
	  e3d    piezas 3D aparte: "mochila", "prismaticos", "bufanda"
	  shirt, pants: los rbxassetid de las plantillas ya subidas (IDS, abajo)
]]
local R = {}

R.PIEL = { 245, 205, 48 }

R.ZONAS = {
	granja = {
		{ c = { 176, 72, 60 }, a = { 112, 40, 36 }, p = { 62, 92, 140 }, s = "largo", pat = "cuadros", over = { "peto" }, pover = { "botas" }, hat = "paja" },
		{ c = { 220, 190, 92 }, a = { 120, 88, 60 }, p = { 110, 84, 60 }, s = "corto", pat = "liso", over = { "botones", "cuello" }, pover = { "cinturon", "botas" }, hat = "gorra", tint = { 176, 72, 60 } },
		{ c = { 96, 132, 82 }, a = { 62, 92, 140 }, p = { 62, 92, 140 }, s = "largo", pat = "cuadros", over = { "tirantes" }, pover = { "botas", "rodilleras" }, hat = "panuelo", tint = { 176, 72, 60 } },
		{ c = { 226, 220, 206 }, a = { 104, 110, 70 }, p = { 104, 110, 70 }, s = "corto", pat = "liso", over = { "peto" }, pover = { "botas" }, hat = "paja" },
		{ c = { 74, 104, 150 }, a = { 40, 56, 90 }, p = { 110, 84, 60 }, s = "largo", pat = "cuadros", over = { "bolsillos" }, pover = { "cinturon", "botas" }, hat = "gorra", tint = { 220, 190, 92 } },
	},
	otono = {
		{ c = { 168, 58, 48 }, a = { 60, 30, 30 }, p = { 96, 78, 60 }, s = "largo", pat = "cuadros", over = { "botones" }, pover = { "botas", "cinturon" }, hat = "lana", tint = { 90, 130, 96 } },
		{ c = { 74, 112, 74 }, a = { 34, 50, 36 }, p = { 84, 70, 56 }, s = "largo", pat = "cuadros", over = { "chaleco" }, pover = { "botas" }, hat = "orejeras" },
		{ c = { 70, 92, 140 }, a = { 36, 44, 70 }, p = { 96, 78, 60 }, s = "largo", pat = "cuadros", over = { "bolsillos" }, pover = { "botas", "rodilleras" }, hat = "gorra", tint = { 214, 150, 60 } },
		{ c = { 130, 92, 62 }, a = { 176, 120, 60 }, p = { 70, 64, 58 }, s = "largo", pat = "liso", over = { "chaleco", "cuello" }, pover = { "botas" }, hat = "lana", tint = { 176, 70, 56 } },
		{ c = { 214, 126, 54 }, a = { 110, 60, 36 }, p = { 84, 70, 56 }, s = "largo", pat = "rayas", over = { "bufanda" }, pover = { "botas" }, hat = "orejeras", tint = { 150, 120, 100 } },
	},
	bambu = {
		{ c = { 58, 66, 108 }, a = { 232, 226, 210 }, p = { 48, 48, 58 }, s = "largo", pat = "liso", over = { "kimono", "faja" }, pover = { "tunica" }, hat = "conico" },
		{ c = { 150, 56, 50 }, a = { 40, 38, 42 }, p = { 48, 48, 58 }, s = "largo", pat = "liso", over = { "kimono", "faja" }, pover = { "tunica" }, hat = "conico", tint = { 200, 170, 120 } },
		{ c = { 88, 116, 90 }, a = { 226, 214, 180 }, p = { 56, 60, 56 }, s = "largo", pat = "rayas", over = { "kimono", "faja" }, pover = {}, hat = "panuelo", tint = { 232, 226, 210 } },
		{ c = { 120, 116, 112 }, a = { 150, 56, 50 }, p = { 48, 48, 58 }, s = "largo", pat = "liso", over = { "kimono", "faja" }, pover = { "tunica" }, hat = "conico" },
		{ c = { 206, 170, 96 }, a = { 58, 66, 108 }, p = { 70, 56, 46 }, s = "largo", pat = "liso", over = { "kimono", "faja" }, pover = {}, hat = "panuelo", tint = { 58, 66, 108 } },
	},
	selva = {
		{ c = { 176, 156, 104 }, a = { 110, 86, 58 }, p = { 110, 112, 74 }, s = "corto", pat = "liso", over = { "bolsillos", "botones" }, pover = { "botas", "bolsillos" }, hat = "safari", e3d = { "mochila" } },
		{ c = { 110, 120, 76 }, a = { 84, 66, 48 }, p = { 150, 132, 92 }, s = "corto", pat = "liso", over = { "bolsillos", "cuello" }, pover = { "botas" }, hat = "panuelo", tint = { 110, 120, 76 } },
		{ c = { 226, 222, 206 }, a = { 96, 74, 52 }, p = { 110, 112, 74 }, s = "largo", pat = "liso", over = { "botones", "tirantes" }, pover = { "botas", "bolsillos" }, hat = "safari", e3d = { "mochila" } },
		{ c = { 196, 170, 120 }, a = { 150, 70, 50 }, p = { 84, 90, 62 }, s = "corto", pat = "liso", over = { "bolsillos" }, pover = { "botas" }, hat = "gorra", tint = { 110, 120, 76 } },
		{ c = { 84, 118, 84 }, a = { 110, 86, 58 }, p = { 150, 132, 92 }, s = "corto", pat = "liso", over = { "bolsillos", "botones" }, pover = { "botas", "rodilleras" }, hat = "safari", e3d = { "mochila" } },
	},
	oeste = {
		{ c = { 222, 214, 196 }, a = { 112, 76, 50 }, p = { 62, 84, 126 }, s = "largo", pat = "liso", over = { "chaleco", "bufanda" }, pover = { "cinturon", "botas" }, hat = "vaquero" },
		{ c = { 110, 140, 176 }, a = { 40, 36, 36 }, p = { 70, 60, 54 }, s = "largo", pat = "liso", over = { "chaleco", "botones" }, pover = { "cinturon", "botas" }, hat = "plano" },
		{ c = { 176, 64, 54 }, a = { 226, 214, 190 }, p = { 62, 84, 126 }, s = "largo", pat = "liso", over = { "poncho" }, pover = { "botas" }, hat = "vaquero", tint = { 200, 176, 130 } },
		{ c = { 214, 200, 160 }, a = { 96, 120, 90 }, p = { 110, 84, 60 }, s = "largo", pat = "cuadros", over = { "botones", "bufanda" }, pover = { "cinturon", "botas" }, hat = "vaquero", tint = { 150, 112, 70 } },
		{ c = { 226, 220, 206 }, a = { 160, 70, 50 }, p = { 70, 60, 54 }, s = "largo", pat = "rayas", over = { "chaleco" }, pover = { "cinturon", "botas" }, hat = "plano", tint = { 90, 64, 50 } },
	},
	desierto = {
		{ c = { 222, 206, 172 }, a = { 150, 70, 50 }, p = { 210, 194, 160 }, s = "largo", pat = "liso", over = { "faja", "cuello" }, pover = { "tunica" }, hat = "turbante" },
		{ c = { 240, 236, 226 }, a = { 70, 96, 140 }, p = { 226, 222, 210 }, s = "largo", pat = "liso", over = { "faja" }, pover = { "tunica" }, hat = "turbante", tint = { 240, 236, 226 } },
		{ c = { 54, 70, 110 }, a = { 214, 190, 120 }, p = { 46, 56, 84 }, s = "largo", pat = "liso", over = { "faja", "cuello" }, pover = { "tunica" }, hat = "turbante", tint = { 90, 110, 160 } },
		{ c = { 176, 104, 70 }, a = { 222, 206, 172 }, p = { 196, 176, 140 }, s = "largo", pat = "rayas", over = { "faja" }, pover = { "tunica" }, hat = "fez" },
		{ c = { 150, 140, 96 }, a = { 110, 76, 50 }, p = { 196, 176, 140 }, s = "largo", pat = "liso", over = { "faja", "botones" }, pover = { "tunica" }, hat = "turbante", tint = { 236, 230, 214 } },
	},
	sabana = {
		{ c = { 150, 146, 98 }, a = { 90, 66, 44 }, p = { 126, 100, 70 }, s = "corto", pat = "liso", over = { "bolsillos", "botones" }, pover = { "cinturon", "botas" }, hat = "casco", e3d = { "prismaticos" } },
		{ c = { 110, 116, 76 }, a = { 70, 54, 40 }, p = { 176, 156, 110 }, s = "corto", pat = "liso", over = { "bolsillos", "cuello" }, pover = { "cinturon", "botas" }, hat = "safari" },
		{ c = { 196, 176, 130 }, a = { 140, 70, 50 }, p = { 110, 84, 60 }, s = "largo", pat = "liso", over = { "chaleco", "bolsillos" }, pover = { "botas" }, hat = "casco", e3d = { "prismaticos" } },
		{ c = { 226, 222, 206 }, a = { 90, 66, 44 }, p = { 126, 100, 70 }, s = "corto", pat = "liso", over = { "bolsillos", "tirantes" }, pover = { "cinturon", "botas" }, hat = "safari" },
		{ c = { 176, 120, 70 }, a = { 70, 54, 40 }, p = { 110, 116, 76 }, s = "corto", pat = "liso", over = { "bolsillos", "botones" }, pover = { "botas", "rodilleras" }, hat = "gorra", tint = { 110, 116, 76 } },
	},
	invierno = {
		{ c = { 200, 96, 62 }, a = { 232, 196, 80 }, p = { 70, 74, 84 }, s = "largo", pat = "liso", over = { "parka", "bufanda" }, pover = { "botas" }, mano = { 70, 90, 120 }, hat = "lana", tint = { 70, 100, 140 } },
		{ c = { 176, 52, 50 }, a = { 236, 232, 224 }, p = { 60, 62, 70 }, s = "largo", pat = "liso", over = { "parka" }, pover = { "botas" }, mano = { 40, 40, 44 }, hat = "orejerasRedondas", tint = { 236, 232, 224 } },
		{ c = { 66, 104, 160 }, a = { 200, 96, 62 }, p = { 70, 74, 84 }, s = "largo", pat = "liso", over = { "parka", "bufanda" }, pover = { "botas" }, mano = { 200, 96, 62 }, hat = "orejeras", tint = { 236, 232, 224 } },
		{ c = { 76, 120, 90 }, a = { 232, 196, 80 }, p = { 60, 62, 70 }, s = "largo", pat = "liso", over = { "parka" }, pover = { "botas" }, mano = { 176, 52, 50 }, hat = "lana", tint = { 176, 52, 50 } },
		{ c = { 120, 90, 150 }, a = { 120, 200, 200 }, p = { 70, 74, 84 }, s = "largo", pat = "liso", over = { "parka", "bufanda" }, pover = { "botas" }, mano = { 236, 232, 224 }, hat = "orejerasRedondas", tint = { 120, 200, 200 } },
	},
}

-- Los sombreros (mallas 3D generadas en Studio el 21/11/2026): la malla, la
-- textura, su tamaño original (MeshSize), el ancho al que se pone y dónde
-- (altura del centro sobre los pies del noob; z: hacia atrás) y si hay que
-- girarlo (grados en Y) para que mire al frente. Los rellena el paso de las
-- mallas; si falta alguno, el noob va sin sombrero.
R.SOMBREROS = {
	paja = { mesh = "rbxassetid://89463354126910", tex = "rbxassetid://74829652000710", ms = { 1.92, 1.00, 1.93 }, size = { 2.5, 1.3, 2.5 }, y = 5.33 },
	safari = { mesh = "rbxassetid://102648517366442", tex = "rbxassetid://123591929494925", ms = { 2.20, 1.00, 2.20 }, size = { 2.35, 1.07, 2.35 }, y = 5.24 },
	vaquero = { mesh = "rbxassetid://134989764111195", tex = "rbxassetid://78827174456879", ms = { 2.17, 1.12, 2.40 }, size = { 2.4, 1.24, 2.65 }, y = 5.33 },
	plano = { mesh = "rbxassetid://126311195077969", tex = "rbxassetid://71857732962001", ms = { 1.92, 0.90, 1.97 }, size = { 2.45, 1.0, 2.5 }, y = 5.2 },
	lana = { mesh = "rbxassetid://79818226490987", tex = "rbxassetid://81884793275312", ms = { 0.82, 1.40, 0.82 }, size = { 1.45, 1.3, 1.45 }, y = 5.2 },
	conico = { mesh = "rbxassetid://80997573323747", tex = "rbxassetid://73590213615606", ms = { 1.83, 1.00, 1.83 }, size = { 2.8, 1.05, 2.8 }, y = 5.3 },
	orejeras = { mesh = "rbxassetid://125895759017690", tex = "rbxassetid://74369803655706", ms = { 1.45, 1.60, 1.33 }, size = { 1.6, 1.7, 1.5 }, y = 5.0 },
	fez = { mesh = "rbxassetid://108767421365464", tex = "rbxassetid://109507031417543", ms = { 1.20, 0.79, 1.20 }, size = { 1.0, 0.66, 1.0 }, y = 5.2 },
	gorra = { mesh = "rbxassetid://109571874103927", tex = "rbxassetid://120495190032415", ms = { 0.89, 0.90, 1.24 }, size = { 1.45, 0.85, 2.0 }, y = 5.2, z = -0.2, rot = 180 },
	panuelo = { mesh = "rbxassetid://77920874643774", tex = "rbxassetid://115762003610362", ms = { 0.65, 1.00, 0.74 }, size = { 1.6, 1.05, 1.7 }, y = 4.88 },
	casco = { mesh = "rbxassetid://96082178810451", tex = "rbxassetid://100385451190170", ms = { 1.30, 1.20, 1.29 }, size = { 1.95, 1.4, 1.95 }, y = 5.3 },
	turbante = { mesh = "rbxassetid://135816540064152", tex = "rbxassetid://114507395445306", ms = { 1.57, 1.20, 1.55 }, size = { 1.6, 1.15, 1.6 }, y = 5.25 },
	-- (22/11/2026) 19 sombreros nuevos, generados en Studio para la variedad
	-- de cada zona (el dueño: "20-25 variables de sombreros y accesorios")
	bombin = { mesh = "rbxassetid://125833321965349", tex = "rbxassetid://138106495704573", ms = { 1.71, 1.10, 1.47 }, size = { 1.8, 1.15, 1.75 }, y = 5.295 },
	boina = { mesh = "rbxassetid://110632789174871", tex = "rbxassetid://137022047236778", ms = { 1.32, 0.80, 0.82 }, size = { 1.6, 0.7, 1.55 }, y = 5.200 },
	gorraPlana = { mesh = "rbxassetid://137688817726690", tex = "rbxassetid://87460936478558", ms = { 1.33, 0.80, 1.51 }, size = { 1.45, 0.75, 1.75 }, y = 5.175 },
	pescador = { mesh = "rbxassetid://99440822552521", tex = "rbxassetid://71313863391548", ms = { 1.79, 1.00, 1.80 }, size = { 2, 1, 2 }, y = 5.150 },
	minero = { mesh = "rbxassetid://80822609921085", tex = "rbxassetid://111590071854994", ms = { 1.25, 1.20, 1.00 }, size = { 1.6, 1.25, 1.75 }, y = 5.375 },
	cocinero = { mesh = "rbxassetid://118077472603769", tex = "rbxassetid://95475697509825", ms = { 1.69, 1.80, 1.69 }, size = { 1.45, 1.7, 1.45 }, y = 5.600 },
	chistera = { mesh = "rbxassetid://86855378748279", tex = "rbxassetid://140089516742077", ms = { 2.00, 1.59, 2.00 }, size = { 1.7, 1.5, 1.7 }, y = 5.550 },
	kufiya = { mesh = "rbxassetid://119838720146507", tex = "rbxassetid://73743631012043", ms = { 1.37, 1.70, 1.09 }, size = { 1.75, 1.95, 1.55 }, y = 4.925, rot = 180 },
	kufi = { mesh = "rbxassetid://112864572861346", tex = "rbxassetid://127663377944403", ms = { 1.04, 0.80, 1.05 }, size = { 1.4, 0.75, 1.4 }, y = 5.175 },
	jardinero = { mesh = "rbxassetid://130854912922320", tex = "rbxassetid://85998459018635", ms = { 2.17, 1.00, 2.16 }, size = { 2.7, 1, 2.7 }, y = 5.200 },
	cazador = { mesh = "rbxassetid://110820186002576", tex = "rbxassetid://122470424973243", ms = { 1.03, 1.10, 1.30 }, size = { 1.45, 1.2, 1.8 }, y = 5.250 },
	borla = { mesh = "rbxassetid://76146392738997", tex = "rbxassetid://101332049695083", ms = { 1.44, 1.63, 1.44 }, size = { 1.45, 1.6, 1.45 }, y = 5.350 },
	gaucho = { mesh = "rbxassetid://105089780164217", tex = "rbxassetid://117986208936904", ms = { 1.07, 1.00, 1.09 }, size = { 2.4, 1.05, 2.4 }, y = 5.125 },
	canotier = { mesh = "rbxassetid://113445629118311", tex = "rbxassetid://130581389943990", ms = { 1.60, 0.80, 1.60 }, size = { 2.1, 0.75, 2.1 }, y = 5.125 },
	cinta = { mesh = "rbxassetid://73113599472403", tex = "rbxassetid://83653828810623", ms = { 0.58, 0.50, 0.56 }, size = { 1.45, 0.45, 1.45 }, y = 4.775 },
	trampero = { mesh = "rbxassetid://78853966239918", tex = "rbxassetid://94139051686943", ms = { 1.00, 1.30, 1.35 }, size = { 1.5, 1.4, 1.95 }, y = 5.250 },
	sheriff = { mesh = "rbxassetid://91503012160409", tex = "rbxassetid://109362600425605", ms = { 2.00, 1.20, 1.94 }, size = { 2.6, 1.25, 2.5 }, y = 5.375 },
	palma = { mesh = "rbxassetid://71560312222452", tex = "rbxassetid://127574821306333", ms = { 1.81, 1.00, 1.81 }, size = { 2.4, 1.1, 2.4 }, y = 5.250 },
	gele = { mesh = "rbxassetid://128448740175904", tex = "rbxassetid://80456909789547", ms = { 1.04, 1.30, 0.80 }, size = { 1.55, 1.6, 1.4 }, y = 5.450 },
	orejerasRedondas = { mesh = "rbxassetid://103569201844889", tex = "rbxassetid://77430884796350", ms = { 1.82, 1.60, 0.93 }, size = { 1.75, 1.5, 0.9 }, y = 4.85 },
}

-- (22/11/2026) las plantillas de los 20 trajes de cada zona están en
-- RopaNoobTrajes (las genera tools/noobs/; los 5 de arriba son los 5 primeros)

--[[
	(22/11/2026) LOS LOOKS: sombrero + tinte + accesorios. El dueño: "la
	variación de los noobs está mal ejecutada... la idea es que haya variación
	tanto en sombreros como en accesorios que tengan ellos, como unos
	cinturones, o que algunos noobs estén con expresiones diferentes,
	conservando la sonrisa feliz... al menos 20-25 variables bien ejecutadas
	de sombreros y accesorios por sección".
	  - 32 SOMBREROS (arriba; 19 nuevos generados en Studio el 22/11);
	  - ACCESORIOS de piezas, pegados al torso, a la cabeza o al sombrero:
	    cinturón, cinturón de herramientas, faja, bandolera con bolso,
	    cartuchera, bufanda, collar, collar de cuentas, delantal, pañuelo al
	    cuello, placa, cadena de reloj, cantimplora, gafas, gafas de sol,
	    pluma y flor en el sombrero;
	  - 24 LOOKS por zona (R.LOOKS[zona]), cada uno con su sombrero, su tinte
	    y uno o dos accesorios de su zona, en los colores de la zona. Se
	    eligen aparte del traje: con 20 trajes x 24 looks no hay dos iguales.
	  - CARAS: la expresión según lo que hacen (siempre sonriendo).
	Las piezas: rol "torso" (en el cuerpo: y=3 es el centro del torso, -z
	delante), "head" (en la cabeza, centro y=4.5) o "hat" (relativo al
	sombrero: w, h son su ancho y su alto).
]]
local V3 = Vector3.new
local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end
local M = Enum.Material
local FIJOS = {
	cuero = { rgb(96, 66, 44), M.Fabric }, cueroOscuro = { rgb(64, 44, 32), M.Fabric },
	metal = { rgb(150, 146, 140), M.Metal }, oro = { rgb(200, 160, 80), M.Metal },
	crema = { rgb(230, 220, 200), M.Fabric }, vidrio = { rgb(190, 220, 230), M.Glass },
	oscuro = { rgb(30, 30, 34), M.Glass }, montura = { rgb(50, 40, 34), M.Metal },
	amarillo = { rgb(240, 200, 80), M.SmoothPlastic },
}
R.FIJOS = FIJOS
local CF, A = CFrame.new, CFrame.Angles
local function hatCf(x, y, z, rot)
	-- (lo de "hat" se calcula con el tamaño del sombrero al vestir)
	return { hat = true, x = x, y = y, z = z, rot = rot }
end
R.ACCESORIOS = {
	cinturon = {
		{ "torso", V3(2.06, 0.28, 1.06), CF(0, 2.2, 0), "cuero" },
		{ "torso", V3(0.42, 0.34, 0.08), CF(0, 2.2, -0.55), "oro" },
	},
	cinturonHerramientas = {
		{ "torso", V3(2.06, 0.3, 1.06), CF(0, 2.2, 0), "cuero" },
		{ "torso", V3(0.45, 0.55, 0.3), CF(0.72, 1.98, -0.55), "cueroOscuro" },
		{ "torso", V3(0.12, 0.75, 0.12), CF(-0.65, 1.95, -0.58), "cuero" },
		{ "torso", V3(0.42, 0.2, 0.2), CF(-0.65, 2.36, -0.6), "metal" },
	},
	faja = {
		{ "torso", V3(2.07, 0.46, 1.07), CF(0, 2.22, 0), "acc", M.Fabric },
		{ "torso", V3(0.34, 0.75, 0.1), CF(0.62, 1.85, -0.56), "acc", M.Fabric },
	},
	bandolera = {
		{ "torso", V3(0.28, 2.7, 1.08), CF(0, 3, 0) * A(0, 0, 0.74), "cuero" },
		{ "torso", V3(0.8, 0.7, 0.42), CF(1.02, 2.15, -0.05), "acc", M.Fabric },
		{ "torso", V3(0.82, 0.25, 0.44), CF(1.02, 2.5, -0.05), "cuero" },
	},
	cartuchera = {
		{ "torso", V3(0.34, 2.7, 1.08), CF(0, 3, 0) * A(0, 0, -0.74), "cueroOscuro" },
		{ "torso", V3(0.13, 0.28, 0.08), CF(-0.42, 3.42, -0.58) * A(0, 0, -0.74), "oro" },
		{ "torso", V3(0.13, 0.28, 0.08), CF(-0.14, 3.13, -0.58) * A(0, 0, -0.74), "oro" },
		{ "torso", V3(0.13, 0.28, 0.08), CF(0.14, 2.87, -0.58) * A(0, 0, -0.74), "oro" },
		{ "torso", V3(0.13, 0.28, 0.08), CF(0.42, 2.58, -0.58) * A(0, 0, -0.74), "oro" },
	},
	bufanda = {
		{ "torso", V3(1.4, 0.42, 1.2), CF(0, 4.02, 0), "acc", M.Fabric },
		{ "torso", V3(0.4, 1.05, 0.14), CF(0.38, 3.48, -0.6), "acc", M.Fabric },
		{ "torso", V3(0.4, 0.8, 0.14), CF(0.68, 3.6, -0.58) * A(0, 0, 0.2), "acc2", M.Fabric },
	},
	collar = {
		{ "torso", V3(1.0, 0.09, 0.06), CF(0, 3.86, -0.53), "oro" },
		{ "torso", V3(0.26, 0.26, 0.26), CF(0, 3.62, -0.55), "acc", M.SmoothPlastic, "bola" },
	},
	collarCuentas = {
		{ "torso", V3(0.14, 1.7, 1.7), CF(0, 3.98, 0) * A(0, 0, math.pi / 2), "acc", M.SmoothPlastic, "cil" },
		{ "torso", V3(0.12, 1.45, 1.45), CF(0, 3.86, 0) * A(0, 0, math.pi / 2), "acc2", M.SmoothPlastic, "cil" },
	},
	delantal = {
		{ "torso", V3(1.6, 1.75, 0.06), CF(0, 2.55, -0.54), "crema" },
		{ "torso", V3(0.8, 0.45, 0.07), CF(0, 2.2, -0.58), "acc", M.Fabric },
		{ "torso", V3(1.0, 0.12, 0.06), CF(0, 3.88, -0.53), "crema" },
	},
	panueloCuello = {
		{ "torso", V3(0.85, 0.85, 0.08), CF(0, 3.72, -0.55) * A(0, 0, math.pi / 4), "acc", M.Fabric },
		{ "torso", V3(1.32, 0.26, 1.14), CF(0, 3.96, 0), "acc", M.Fabric },
	},
	placa = {
		{ "torso", V3(0.38, 0.38, 0.06), CF(0.5, 3.4, -0.54) * A(0, 0, math.pi / 4), "oro" },
		{ "torso", V3(0.38, 0.38, 0.06), CF(0.5, 3.4, -0.545), "oro" },
	},
	cadena = {
		{ "torso", V3(0.75, 0.06, 0.05), CF(-0.32, 2.75, -0.53) * A(0, 0, 0.3), "oro" },
		{ "torso", V3(0.22, 0.22, 0.12), CF(-0.68, 2.62, -0.55), "oro", M.Metal, "bola" },
	},
	cantimplora = {
		{ "torso", V3(0.32, 0.8, 0.8), CF(-1.07, 2.35, 0.05), "metal", M.Metal, "cil" },
		{ "torso", V3(0.16, 0.2, 0.16), CF(-1.07, 2.83, 0.05), "cueroOscuro" },
		{ "torso", V3(0.16, 2.6, 1.08), CF(0, 3, 0) * A(0, 0, -0.7), "cuero" },
	},
	gafas = {
		{ "head", V3(0.42, 0.34, 0.05), CF(-0.3, 4.64, -0.63), "montura" },
		{ "head", V3(0.42, 0.34, 0.05), CF(0.3, 4.64, -0.63), "montura" },
		{ "head", V3(0.32, 0.25, 0.04), CF(-0.3, 4.64, -0.66), "vidrio" },
		{ "head", V3(0.32, 0.25, 0.04), CF(0.3, 4.64, -0.66), "vidrio" },
		{ "head", V3(0.22, 0.06, 0.05), CF(0, 4.68, -0.64), "montura" },
	},
	gafasSol = {
		{ "head", V3(0.44, 0.3, 0.05), CF(-0.3, 4.64, -0.64), "oscuro" },
		{ "head", V3(0.44, 0.3, 0.05), CF(0.3, 4.64, -0.64), "oscuro" },
		{ "head", V3(1.25, 0.07, 0.05), CF(0, 4.78, -0.64), "montura" },
	},
	pluma = {
		{ "hat", V3(0.12, 1.0, 0.32), hatCf(0.42, 0.2, 0.12, -0.5), "acc", M.Fabric },
	},
	flor = {
		{ "hat", V3(0.42, 0.42, 0.42), hatCf(0.36, -0.22, -0.28, 0), "acc", M.SmoothPlastic, "bola" },
		{ "hat", V3(0.2, 0.2, 0.2), hatCf(0.36, -0.22, -0.48, 0), "amarillo", M.SmoothPlastic, "bola" },
	},
}
-- los sombreros con ala o copa donde cabe una pluma o una flor
R.CON_CINTA = { paja = true, safari = true, vaquero = true, plano = true, conico = false, gorra = false, casco = true, bombin = true,
	pescador = true, chistera = true, jardinero = true, gaucho = true, canotier = true, sheriff = true, palma = true, cazador = true, boina = true }

-- POR ZONA: los sombreros, los accesorios y los colores
local POR_ZONA = {
	granja = { s = { "paja", "gorra", "panuelo", "jardinero", "canotier", "boina", "gorraPlana", "pescador" },
		a = { "cinturon", "delantal", "panueloCuello", "bandolera", "flor", "pluma", "cantimplora", "cinturonHerramientas" },
		c = { { 176, 72, 60 }, { 74, 104, 150 }, { 220, 190, 92 }, { 96, 132, 82 }, { 226, 220, 206 }, { 150, 100, 160 } } },
	otono = { s = { "lana", "orejeras", "cazador", "borla", "gorraPlana", "trampero", "bombin", "pescador" },
		a = { "bufanda", "cinturon", "bandolera", "cantimplora", "pluma", "gafas", "cinturonHerramientas" },
		c = { { 168, 58, 48 }, { 200, 120, 50 }, { 90, 130, 96 }, { 120, 80, 50 }, { 220, 180, 80 }, { 140, 90, 120 } } },
	bambu = { s = { "conico", "cinta", "cocinero", "boina", "pescador", "panuelo", "jardinero", "canotier" },
		a = { "faja", "delantal", "collar", "bandolera", "gafas", "flor", "cadena" },
		c = { { 150, 60, 48 }, { 70, 90, 110 }, { 240, 196, 206 }, { 110, 150, 90 }, { 232, 224, 206 }, { 200, 150, 70 } } },
	selva = { s = { "safari", "casco", "palma", "panuelo", "cinta", "pescador", "minero", "cazador" },
		a = { "bandolera", "cantimplora", "collarCuentas", "cinturonHerramientas", "gafas", "pluma", "faja" },
		c = { { 200, 120, 50 }, { 80, 120, 70 }, { 160, 80, 160 }, { 240, 200, 60 }, { 214, 74, 62 }, { 70, 130, 140 } } },
	oeste = { s = { "vaquero", "sheriff", "gaucho", "bombin", "chistera", "minero", "panuelo", "plano" },
		a = { "cartuchera", "placa", "panueloCuello", "cinturon", "cadena", "pluma", "gafasSol", "bandolera" },
		c = { { 150, 70, 50 }, { 180, 140, 90 }, { 90, 60, 40 }, { 200, 160, 90 }, { 120, 40, 40 }, { 70, 90, 110 } } },
	desierto = { s = { "turbante", "fez", "kufiya", "kufi", "safari", "gele", "cinta", "plano" },
		a = { "faja", "collar", "bandolera", "cantimplora", "gafasSol", "cadena", "panueloCuello" },
		c = { { 170, 60, 50 }, { 60, 100, 130 }, { 220, 140, 40 }, { 240, 220, 160 }, { 120, 140, 70 }, { 150, 90, 50 } } },
	sabana = { s = { "safari", "gele", "kufi", "casco", "palma", "cinta", "pescador", "plano" },
		a = { "collarCuentas", "faja", "bandolera", "cantimplora", "gafas", "pluma", "collar" },
		c = { { 180, 110, 50 }, { 170, 70, 50 }, { 60, 120, 130 }, { 230, 210, 140 }, { 200, 80, 40 }, { 90, 110, 60 } } },
	invierno = { s = { "orejeras", "lana", "borla", "trampero", "orejerasRedondas", "gorraPlana", "cazador", "bombin" },
		a = { "bufanda", "cinturon", "gafas", "bandolera", "cantimplora", "collar", "cinturonHerramientas" },
		c = { { 200, 80, 60 }, { 60, 90, 120 }, { 230, 220, 200 }, { 110, 80, 60 }, { 150, 60, 50 }, { 90, 130, 110 } } },
}
R.POR_ZONA = POR_ZONA
R.N_LOOKS = 24
-- Los 24 looks de cada zona: cada sombrero tres veces (sin tinte, con un
-- tinte de la zona y con otro), con uno o dos accesorios que van rotando.
R.LOOKS = {}
for zona, Z in pairs(POR_ZONA) do
	local lista = {}
	for i = 1, R.N_LOOKS do
		local s = Z.s[(i - 1) % #Z.s + 1]
		local vuelta = (i - 1) // #Z.s -- 0, 1, 2
		local acc = {}
		local a1 = Z.a[(i * 3 + vuelta) % #Z.a + 1]
		local a2 = Z.a[(i * 5 + 2) % #Z.a + 1]
		local function vale(a)
			if (a == "pluma" or a == "flor") and not R.CON_CINTA[s] then
				return false
			end
			return true
		end
		if i % 5 ~= 0 and vale(a1) then
			table.insert(acc, a1)
		end
		if (i % 3 == 0 or i % 4 == 1) and a2 ~= a1 and vale(a2) then
			table.insert(acc, a2)
		end
		table.insert(lista, {
			hat = s,
			tint = vuelta > 0 and Z.c[(i + vuelta) % #Z.c + 1] or nil,
			acc = acc,
			c1 = Z.c[(i * 2) % #Z.c + 1],
			c2 = Z.c[(i * 2 + 3) % #Z.c + 1],
		})
	end
	R.LOOKS[zona] = lista
end

-- LAS CARAS (expresiones, todas con sonrisa) y cuál va con cada movimiento
R.CARA_NORMAL = "rbxassetid://144080495"
R.CARAS = {
	gusto = "rbxassetid://103356826477583", concentrado = "rbxassetid://134471063448913",
	risa = "rbxassetid://110611363803368", guino = "rbxassetid://137227168600998",
	sonrojado = "rbxassetid://118066769014642", esfuerzo = "rbxassetid://84287698319166",
	sonador = "rbxassetid://138421987827593", carcajada = "rbxassetid://96607986397306",
}
R.CARA_CLIP = {}
for cara, clips in pairs({
	gusto = { "dance", "guitar", "drum", "taichi", "meditate", "drink", "marshmallow" },
	concentrado = { "hammer", "chop", "icepick", "pick", "hoe", "rake", "sweep", "shovel", "machete", "paint", "sketch", "map", "excavar", "seed", "water", "stir", "lasso", "pan", "milk", "shear", "brush" },
	risa = { "talk", "snowball", "wave" },
	guino = { "photo", "point", "shoot" },
	sonrojado = { "pet", "feed", "eggs", "fetch" },
	esfuerzo = { "push", "carry_saco", "carry_tablones", "carry_lena", "carry_cubos", "carry_jarra" },
	sonador = { "read", "fish", "sit", "binoculars" },
	carcajada = { "ride", "skate", "laugh" },
}) do
	for _, c in ipairs(clips) do
		R.CARA_CLIP[c] = cara
	end
end

return R
