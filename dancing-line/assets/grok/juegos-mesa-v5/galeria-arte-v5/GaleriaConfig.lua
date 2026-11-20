--[[
	GaleriaConfig (ModuleScript) · galeria-arte-v5 · Mixing Line
	Arte de las paredes de la Galería de Juegos. Cada elemento: { t, p, r = {x, y, w, h}, id, anim } (+ png, studs).
	- Muro de ejemplo (previews/e3_muro_galeria.jpg): r en píxeles de esa maqueta de 1920x1080; studs = tamaño sugerido en el mundo (ancho, alto).
	- En Roblox: Part fina (0,2 studs) con Decal / SurfaceGui en la cara frontal. Cuadros 1024x1024 YA enmarcados; si prefieres marco 3D, usa lienzo_* (sin marco).
	- Estandartes 512x1536 con fondo transparente (cuélgalos de la viga; la barra de latón y las borlas ya están pintadas).
	- Carteles 768x1024 (la cinta inferior queda vacía por si quieres un rótulo con tu letra).
]]
local Config = {}
Config.Cuadros = {
	{ juego = "cinco_en_linea", cuadro = "cuadro_cinco_en_linea", lienzo = "lienzo_cinco_en_linea" },
	{ juego = "hex", cuadro = "cuadro_hex", lienzo = "lienzo_hex" },
	{ juego = "tres_en_raya", cuadro = "cuadro_tres_en_raya", lienzo = "lienzo_tres_en_raya" },
	{ juego = "go", cuadro = "cuadro_go", lienzo = "lienzo_go" },
	{ juego = "mancala", cuadro = "cuadro_mancala", lienzo = "lienzo_mancala" },
	{ juego = "nim", cuadro = "cuadro_nim", lienzo = "lienzo_nim" },
	{ juego = "zorro_ocas", cuadro = "cuadro_zorro_ocas", lienzo = "lienzo_zorro_ocas" },
	{ juego = "hasami", cuadro = "cuadro_hasami", lienzo = "lienzo_hasami" },
	{ juego = "avance", cuadro = "cuadro_avance", lienzo = "lienzo_avance" },
	{ juego = "clobber", cuadro = "cuadro_clobber", lienzo = "lienzo_clobber" },
	{ juego = "konane", cuadro = "cuadro_konane", lienzo = "lienzo_konane" },
	{ juego = "alquerque", cuadro = "cuadro_alquerque", lienzo = "lienzo_alquerque" },
	{ juego = "tablut", cuadro = "cuadro_tablut", lienzo = "lienzo_tablut" },
	{ juego = "ataxx", cuadro = "cuadro_ataxx", lienzo = "lienzo_ataxx" },
	{ juego = "serpientes", cuadro = "cuadro_serpientes", lienzo = "lienzo_serpientes" },
}
Config.Estandartes = { entrada = "estandarte_entrada", fondo = "estandarte_fondo" }
Config.Carteles = { "cartel_dados", "cartel_trofeo", "cartel_automata" }
Config.Muro = {
		{ t = "Frame", p = nil, r = {x = 0, y = 0, w = 1920, h = 1080}, id = "muro_galeria", anim = nil },
		{ t = "ImageLabel", p = "muro_galeria", r = {x = 239, y = 300, w = 340, h = 340}, id = "cuadro_go", anim = nil, png = "cuadro_go", studs = {6, 6} },
		{ t = "ImageLabel", p = "muro_galeria", r = {x = 792, y = 300, w = 340, h = 340}, id = "cuadro_zorro_ocas", anim = nil, png = "cuadro_zorro_ocas", studs = {6, 6} },
		{ t = "ImageLabel", p = "muro_galeria", r = {x = 1341, y = 300, w = 340, h = 340}, id = "cuadro_hex", anim = nil, png = "cuadro_hex", studs = {6, 6} },
		{ t = "ImageLabel", p = "muro_galeria", r = {x = 603, y = 112, w = 164, h = 492}, id = "estandarte_entrada", anim = nil, png = "estandarte_entrada", studs = {3, 9} },
		{ t = "ImageLabel", p = "muro_galeria", r = {x = 1154, y = 112, w = 164, h = 492}, id = "estandarte_fondo", anim = nil, png = "estandarte_fondo", studs = {3, 9} },
		{ t = "ImageLabel", p = "muro_galeria", r = {x = 343, y = 690, w = 132, h = 176}, id = "cartel_dados", anim = nil, png = "cartel_dados", studs = {2.50, 3.30} },
		{ t = "ImageLabel", p = "muro_galeria", r = {x = 896, y = 690, w = 132, h = 176}, id = "cartel_automata", anim = nil, png = "cartel_automata", studs = {2.50, 3.30} },
		{ t = "ImageLabel", p = "muro_galeria", r = {x = 1445, y = 690, w = 132, h = 176}, id = "cartel_trofeo", anim = nil, png = "cartel_trofeo", studs = {2.50, 3.30} },
}
return Config
