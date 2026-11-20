--[[
	MarcasConfig (ModuleScript) · marcas-v5 · Mixing Line
	Marcas que se dibujan sobre una casilla. Cada elemento: { t, p, r = {x, y, w, h}, id, anim } (+ png, z, slice).
	- r en píxeles 1x RELATIVO a la casilla de referencia de 64x64: todas las marcas ocupan la casilla entera; escálalas con la casilla real
	  (UDim2.fromScale(1, 1)). Los PNG son 256x256, transparentes.
	- z: "debajo_ficha" (seleccion, escuadras) o "encima_ficha" (puntos, aros). Solo una marca de "última jugada" por tablero.
	- subtablero: 9-slice (SliceCenter 64,64,192,192 · SliceScale 1) estirado sobre los 3x3 del subtablero ganado; encima marca_x_grande / marca_o_grande (fichas-v5).
	- bordes_hex: misma caja que marco_tablero_hex de tablero-v5 (805x516 en 1x); va encima del marco y debajo de las casillas.
	  Bandas sueltas banda_hex_roja / banda_hex_azul: 9-slice horizontal (SliceCenter 24,0,488,40) por si montas el rombo a otro tamaño (Rotation = ángulo del borde: 0° arriba/abajo, 60° izquierda/derecha).
	- anim: aparecer = fundido 0,15 s; latido = escala 0,9↔1,0 cada 1,2 s; respirar = transparencia 0,15↔0,45 cada 1,6 s.
]]
local Config = {}
Config.CasillaRef = 64
Config.Casilla = {
		{ t = "Frame", p = nil, r = {x = 0, y = 0, w = 64, h = 64}, id = "casilla", anim = nil },
		{ t = "ImageLabel", p = "casilla", r = {x = 0, y = 0, w = 64, h = 64}, id = "seleccion", anim = "respirar", png = "seleccion_brillo", z = "debajo_ficha" },
		{ t = "ImageLabel", p = "casilla", r = {x = 0, y = 0, w = 64, h = 64}, id = "ultimo_movimiento", anim = "aparecer", png = "ultimo_movimiento_esquinas", z = "debajo_ficha" },
		{ t = "ImageLabel", p = "casilla", r = {x = 0, y = 0, w = 64, h = 64}, id = "ultimo_movimiento_aro", anim = "aparecer", png = "ultimo_movimiento_aro", z = "encima_ficha" },
		{ t = "ImageLabel", p = "casilla", r = {x = 0, y = 0, w = 64, h = 64}, id = "jugada_legal", anim = "latido", png = "jugada_legal_punto", z = "encima_ficha" },
		{ t = "ImageLabel", p = "casilla", r = {x = 0, y = 0, w = 64, h = 64}, id = "jugada_captura", anim = "latido", png = "jugada_captura_aro", z = "encima_ficha" },
		{ t = "ImageLabel", p = "casilla", r = {x = 0, y = 0, w = 64, h = 64}, id = "jugada_captura_pequeno", anim = "latido", png = "jugada_captura_aro_pequeno", z = "encima_ficha" },
}
Config.Subtablero = {
		{ t = "Frame", p = nil, r = {x = 0, y = 0, w = 192, h = 192}, id = "subtablero", anim = nil },
		{ t = "ImageLabel", p = "subtablero", r = {x = 0, y = 0, w = 192, h = 192}, id = "subtablero_ganado", anim = "aparecer", png = "subtablero_ganado_claro", slice = {64, 64, 192, 192}, z = "encima_fichas" },
}
Config.Hex = {
		{ t = "Frame", p = nil, r = {x = 0, y = 0, w = 805, h = 516}, id = "marco_tablero_hex", anim = nil },
		{ t = "ImageLabel", p = "marco_tablero_hex", r = {x = 0, y = 0, w = 805, h = 516}, id = "bordes_hex", anim = nil, png = "bordes_hex_superpuesto", z = "entre_marco_y_casillas" },
	bandas = { roja = "banda_hex_roja", azul = "banda_hex_azul", roja_lados = {"arriba", "abajo"}, azul_lados = {"izquierda", "derecha"} },
}
return Config
