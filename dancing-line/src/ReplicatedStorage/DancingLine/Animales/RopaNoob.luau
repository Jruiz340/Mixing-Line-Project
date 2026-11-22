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
	paja = { mesh = "rbxassetid://89463354126910", tex = "rbxassetid://74829652000710", ms = { 1.92, 1.00, 1.93 }, size = { 2.5, 1.3, 2.5 }, y = 5.45 },
	safari = { mesh = "rbxassetid://102648517366442", tex = "rbxassetid://123591929494925", ms = { 2.20, 1.00, 2.20 }, size = { 2.35, 1.07, 2.35 }, y = 5.4 },
	vaquero = { mesh = "rbxassetid://134989764111195", tex = "rbxassetid://78827174456879", ms = { 2.17, 1.12, 2.40 }, size = { 2.4, 1.24, 2.65 }, y = 5.45 },
	plano = { mesh = "rbxassetid://126311195077969", tex = "rbxassetid://71857732962001", ms = { 1.92, 0.90, 1.97 }, size = { 2.45, 1.0, 2.5 }, y = 5.4 },
	lana = { mesh = "rbxassetid://79818226490987", tex = "rbxassetid://81884793275312", ms = { 0.82, 1.40, 0.82 }, size = { 1.45, 1.3, 1.45 }, y = 5.2 },
	conico = { mesh = "rbxassetid://80997573323747", tex = "rbxassetid://73590213615606", ms = { 1.83, 1.00, 1.83 }, size = { 2.8, 1.05, 2.8 }, y = 5.45 },
	orejeras = { mesh = "rbxassetid://125895759017690", tex = "rbxassetid://74369803655706", ms = { 1.45, 1.60, 1.33 }, size = { 1.6, 1.7, 1.5 }, y = 5.0 },
	fez = { mesh = "rbxassetid://108767421365464", tex = "rbxassetid://109507031417543", ms = { 1.20, 0.79, 1.20 }, size = { 1.0, 0.66, 1.0 }, y = 5.35 },
	gorra = { mesh = "rbxassetid://109571874103927", tex = "rbxassetid://120495190032415", ms = { 0.89, 0.90, 1.24 }, size = { 1.45, 0.85, 2.0 }, y = 5.2, z = -0.25 },
	panuelo = { mesh = "rbxassetid://77920874643774", tex = "rbxassetid://115762003610362", ms = { 0.65, 1.00, 0.74 }, size = { 1.45, 0.95, 1.55 }, y = 5.05 },
	casco = { mesh = "rbxassetid://96082178810451", tex = "rbxassetid://100385451190170", ms = { 1.30, 1.20, 1.29 }, size = { 1.95, 1.4, 1.95 }, y = 5.3 },
	turbante = { mesh = "rbxassetid://135816540064152", tex = "rbxassetid://114507395445306", ms = { 1.57, 1.20, 1.55 }, size = { 1.6, 1.15, 1.6 }, y = 5.25 },
	orejerasRedondas = { mesh = "rbxassetid://103569201844889", tex = "rbxassetid://77430884796350", ms = { 1.82, 1.60, 0.93 }, size = { 1.75, 1.5, 0.9 }, y = 4.85 },
}

-- Las plantillas subidas (camisa y pantalón de cada traje): zona -> { { shirt, pants }, ... }
R.IDS = {
	granja = {
		{ shirt = "rbxassetid://79378301192639", pants = "rbxassetid://129876951987622" },
		{ shirt = "rbxassetid://74432651436763", pants = "rbxassetid://87888320434710" },
		{ shirt = "rbxassetid://113810140037806", pants = "rbxassetid://89198598544659" },
		{ shirt = "rbxassetid://101646479572422", pants = "rbxassetid://137524882740865" },
		{ shirt = "rbxassetid://73429043673543", pants = "rbxassetid://113376808632525" },
	},
	otono = {
		{ shirt = "rbxassetid://81928484841739", pants = "rbxassetid://83414295502091" },
		{ shirt = "rbxassetid://104838232880944", pants = "rbxassetid://88075757829881" },
		{ shirt = "rbxassetid://105415886590050", pants = "rbxassetid://86669777900540" },
		{ shirt = "rbxassetid://109846139958339", pants = "rbxassetid://72492026501590" },
		{ shirt = "rbxassetid://94312670863050", pants = "rbxassetid://127799764522924" },
	},
	bambu = {
		{ shirt = "rbxassetid://115461476895742", pants = "rbxassetid://90366883955796" },
		{ shirt = "rbxassetid://90274657599623", pants = "rbxassetid://105505586572288" },
		{ shirt = "rbxassetid://99244195069606", pants = "rbxassetid://73030566751776" },
		{ shirt = "rbxassetid://74319420630961", pants = "rbxassetid://113171337688545" },
		{ shirt = "rbxassetid://95061127065729", pants = "rbxassetid://118723017098673" },
	},
	selva = {
		{ shirt = "rbxassetid://75407677048635", pants = "rbxassetid://72907925661730" },
		{ shirt = "rbxassetid://135498118324353", pants = "rbxassetid://102815404233530" },
		{ shirt = "rbxassetid://81689248604406", pants = "rbxassetid://83920484365026" },
		{ shirt = "rbxassetid://94840785095517", pants = "rbxassetid://105491214683310" },
		{ shirt = "rbxassetid://106244629595020", pants = "rbxassetid://93733303380005" },
	},
	oeste = {
		{ shirt = "rbxassetid://109266172763502", pants = "rbxassetid://73302492990945" },
		{ shirt = "rbxassetid://134209680574209", pants = "rbxassetid://99763994950575" },
		{ shirt = "rbxassetid://99890535920462", pants = "rbxassetid://124867448811298" },
		{ shirt = "rbxassetid://78504298182495", pants = "rbxassetid://74851281838621" },
		{ shirt = "rbxassetid://77473366303468", pants = "rbxassetid://75931772533749" },
	},
	desierto = {
		{ shirt = "rbxassetid://94796710092734", pants = "rbxassetid://88713991681797" },
		{ shirt = "rbxassetid://79483050245979", pants = "rbxassetid://89738155016081" },
		{ shirt = "rbxassetid://113250871787330", pants = "rbxassetid://118844324575734" },
		{ shirt = "rbxassetid://88192646531428", pants = "rbxassetid://94545980634652" },
		{ shirt = "rbxassetid://105977466534669", pants = "rbxassetid://136623564695255" },
	},
	sabana = {
		{ shirt = "rbxassetid://72510230938402", pants = "rbxassetid://120514402263145" },
		{ shirt = "rbxassetid://79879710568307", pants = "rbxassetid://99971054337264" },
		{ shirt = "rbxassetid://112266521378658", pants = "rbxassetid://113376808632525" },
		{ shirt = "rbxassetid://96179722108260", pants = "rbxassetid://120736130835760" },
		{ shirt = "rbxassetid://96181569357220", pants = "rbxassetid://132685299101620" },
	},
	invierno = {
		{ shirt = "rbxassetid://88330612068153", pants = "rbxassetid://84400161111467" },
		{ shirt = "rbxassetid://92233223734310", pants = "rbxassetid://80405528941706" },
		{ shirt = "rbxassetid://89008699555667", pants = "rbxassetid://116043646825358" },
		{ shirt = "rbxassetid://83277752781909", pants = "rbxassetid://127577905893637" },
		{ shirt = "rbxassetid://80357298129601", pants = "rbxassetid://74698048993875" },
	},
}

return R
