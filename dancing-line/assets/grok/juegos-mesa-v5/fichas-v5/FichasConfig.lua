--[[
	FichasConfig (ModuleScript) · fichas-v5 · Mixing Line
	Sprites cenitales 512x512 (X/O grandes 1024, almacén 512x1024), transparentes, sombra de contacto suave, luz arriba-izquierda.
	Cada pieza: { t, p, r = {x, y, w, h}, id, anim, png }.
	- p = juego (Frame lógico). r está en UNIDADES DE CASILLA: coloca el ImageLabel en
	  Position = celda.Position + (r.x, r.y) * tamCasilla y Size = (r.w, r.h) * tamCasilla. Así el cuerpo de la pieza queda centrado
	  y ocupa la fracción correcta de la casilla (la sombra sobresale un poco, a propósito).
	- Semillas de mancala: r en unidades de HOYO (ponlas dispersas dentro). X/O grandes: unidades de SUBTABLERO.
	- Insignia de pila: r en unidades de casilla, céntrala en la esquina inferior derecha de la celda; el número lo escribes tú.
	- anim: giro (reversi: oscura → giro_1 → giro_2 → giro_3 → clara, 40 ms por fotograma), tirar (dado: alterna caras al azar 6-8 veces y frena),
	  coronar, sellar, aparecer (escala 0.6 → 1 con rebote).
]]
local Config = {}
Config.Piezas = {
		{ t = "Frame", p = nil, r = {x = 0, y = 0, w = 1, h = 1}, id = "go_cinco", anim = nil, nombre = "Go y cinco en línea" },
		{ t = "ImageLabel", p = "go_cinco", r = {x = -0.120, y = -0.124, w = 1.233, h = 1.233}, id = "go_piedra_negra", anim = nil, png = "png/go_piedra_negra.png" },
		{ t = "ImageLabel", p = "go_cinco", r = {x = -0.128, y = -0.128, w = 1.258, h = 1.258}, id = "go_piedra_blanca", anim = nil, png = "png/go_piedra_blanca.png" },
		{ t = "Frame", p = nil, r = {x = 0, y = 0, w = 1, h = 1}, id = "hex", anim = nil, nombre = "Hex" },
		{ t = "ImageLabel", p = "hex", r = {x = -0.108, y = -0.108, w = 1.210, h = 1.210}, id = "hex_ficha_roja", anim = nil, png = "png/hex_ficha_roja.png" },
		{ t = "ImageLabel", p = "hex", r = {x = -0.108, y = -0.108, w = 1.210, h = 1.210}, id = "hex_ficha_azul", anim = nil, png = "png/hex_ficha_azul.png" },
		{ t = "Frame", p = nil, r = {x = 0, y = 0, w = 1, h = 1}, id = "reversi", anim = nil, nombre = "Reversi" },
		{ t = "ImageLabel", p = "reversi", r = {x = -0.126, y = -0.127, w = 1.254, h = 1.254}, id = "reversi_oscura", anim = "giro", png = "png/reversi_oscura.png" },
		{ t = "ImageLabel", p = "reversi", r = {x = -0.125, y = -0.126, w = 1.247, h = 1.247}, id = "reversi_clara", anim = "giro", png = "png/reversi_clara.png" },
		{ t = "ImageLabel", p = "reversi", r = {x = -0.128, y = -0.130, w = 1.258, h = 1.258}, id = "reversi_giro_1", anim = "giro", png = "png/reversi_giro_1.png" },
		{ t = "ImageLabel", p = "reversi", r = {x = -0.128, y = -0.159, w = 1.258, h = 1.258}, id = "reversi_giro_2", anim = "giro", png = "png/reversi_giro_2.png" },
		{ t = "ImageLabel", p = "reversi", r = {x = -0.122, y = -0.143, w = 1.223, h = 1.223}, id = "reversi_giro_3", anim = "giro", png = "png/reversi_giro_3.png" },
		{ t = "Frame", p = nil, r = {x = 0, y = 0, w = 1, h = 1}, id = "damas", anim = nil, nombre = "Damas, alquerque y hasami" },
		{ t = "ImageLabel", p = "damas", r = {x = -0.103, y = -0.105, w = 1.203, h = 1.203}, id = "dama_clara", anim = nil, png = "png/dama_clara.png" },
		{ t = "ImageLabel", p = "damas", r = {x = -0.103, y = -0.104, w = 1.197, h = 1.197}, id = "dama_oscura", anim = nil, png = "png/dama_oscura.png" },
		{ t = "ImageLabel", p = "damas", r = {x = -0.103, y = -0.105, w = 1.203, h = 1.203}, id = "dama_clara_rey", anim = "coronar", png = "png/dama_clara_rey.png" },
		{ t = "ImageLabel", p = "damas", r = {x = -0.103, y = -0.104, w = 1.197, h = 1.197}, id = "dama_oscura_rey", anim = "coronar", png = "png/dama_oscura_rey.png" },
		{ t = "Frame", p = nil, r = {x = 0, y = 0, w = 1, h = 1}, id = "avance", anim = nil, nombre = "Avance (breakthrough)" },
		{ t = "ImageLabel", p = "avance", r = {x = -0.306, y = -0.306, w = 1.613, h = 1.613}, id = "avance_peon_claro", anim = nil, png = "png/avance_peon_claro.png" },
		{ t = "ImageLabel", p = "avance", r = {x = -0.304, y = -0.305, w = 1.607, h = 1.607}, id = "avance_peon_oscuro", anim = nil, png = "png/avance_peon_oscuro.png" },
		{ t = "Frame", p = nil, r = {x = 0, y = 0, w = 1, h = 1}, id = "clobber_konane", anim = nil, nombre = "Clobber y konane" },
		{ t = "ImageLabel", p = "clobber_konane", r = {x = -0.147, y = -0.136, w = 1.273, h = 1.273}, id = "canto_claro", anim = nil, png = "png/canto_claro.png" },
		{ t = "ImageLabel", p = "clobber_konane", r = {x = -0.135, y = -0.146, w = 1.287, h = 1.287}, id = "canto_oscuro", anim = nil, png = "png/canto_oscuro.png" },
		{ t = "Frame", p = nil, r = {x = 0, y = 0, w = 1, h = 1}, id = "tablut", anim = nil, nombre = "Tablut" },
		{ t = "ImageLabel", p = "tablut", r = {x = -0.270, y = -0.271, w = 1.540, h = 1.540}, id = "tablut_atacante", anim = nil, png = "png/tablut_atacante.png" },
		{ t = "ImageLabel", p = "tablut", r = {x = -0.273, y = -0.273, w = 1.546, h = 1.546}, id = "tablut_defensor", anim = nil, png = "png/tablut_defensor.png" },
		{ t = "ImageLabel", p = "tablut", r = {x = -0.142, y = -0.142, w = 1.283, h = 1.283}, id = "tablut_rey", anim = nil, png = "png/tablut_rey.png" },
		{ t = "Frame", p = nil, r = {x = 0, y = 0, w = 1, h = 1}, id = "zorro_ocas", anim = nil, nombre = "El zorro y las ocas" },
		{ t = "ImageLabel", p = "zorro_ocas", r = {x = -0.139, y = -0.141, w = 1.276, h = 1.276}, id = "zorro", anim = nil, png = "png/zorro.png" },
		{ t = "ImageLabel", p = "zorro_ocas", r = {x = -0.144, y = -0.144, w = 1.284, h = 1.284}, id = "oca", anim = nil, png = "png/oca.png" },
		{ t = "Frame", p = nil, r = {x = 0, y = 0, w = 1, h = 1}, id = "nim", anim = nil, nombre = "Nim" },
		{ t = "ImageLabel", p = "nim", r = {x = -0.215, y = -0.257, w = 1.465, h = 1.465}, id = "nim_palito", anim = nil, png = "png/nim_palito.png" },
		{ t = "Frame", p = nil, r = {x = 0, y = 0, w = 1, h = 1}, id = "mancala", anim = nil, nombre = "Mancala" },
		{ t = "ImageLabel", p = "mancala", r = {x = 0.268, y = 0.266, w = 0.464, h = 0.464}, id = "semilla_ambar", anim = nil, png = "png/semilla_ambar.png" },
		{ t = "ImageLabel", p = "mancala", r = {x = 0.269, y = 0.267, w = 0.462, h = 0.462}, id = "semilla_verde", anim = nil, png = "png/semilla_verde.png" },
		{ t = "ImageLabel", p = "mancala", r = {x = 0.269, y = 0.267, w = 0.462, h = 0.462}, id = "semilla_azul", anim = nil, png = "png/semilla_azul.png" },
		{ t = "ImageLabel", p = "mancala", r = {x = 0.269, y = 0.268, w = 0.460, h = 0.460}, id = "semilla_rubi", anim = nil, png = "png/semilla_rubi.png" },
		{ t = "ImageLabel", p = "mancala", r = {x = -0.123, y = -0.126, w = 1.240, h = 1.240}, id = "mancala_hoyo", anim = nil, png = "png/mancala_hoyo.png" },
		{ t = "ImageLabel", p = "mancala", r = {x = 0.219, y = -0.062, w = 0.559, h = 1.118}, id = "mancala_almacen", anim = nil, png = "png/mancala_almacen.png" },
		{ t = "Frame", p = nil, r = {x = 0, y = 0, w = 1, h = 1}, id = "ataxx", anim = nil, nombre = "Ataxx" },
		{ t = "ImageLabel", p = "ataxx", r = {x = -0.241, y = -0.220, w = 1.453, h = 1.453}, id = "ataxx_gema_verde", anim = nil, png = "png/ataxx_gema_verde.png" },
		{ t = "ImageLabel", p = "ataxx", r = {x = -0.276, y = -0.245, w = 1.508, h = 1.508}, id = "ataxx_gema_morada", anim = nil, png = "png/ataxx_gema_morada.png" },
		{ t = "Frame", p = nil, r = {x = 0, y = 0, w = 1, h = 1}, id = "tres_en_raya", anim = nil, nombre = "Tres en raya gigante" },
		{ t = "ImageLabel", p = "tres_en_raya", r = {x = -0.283, y = -0.286, w = 1.566, h = 1.566}, id = "marca_x", anim = nil, png = "png/marca_x.png" },
		{ t = "ImageLabel", p = "tres_en_raya", r = {x = -0.159, y = -0.159, w = 1.318, h = 1.318}, id = "marca_o", anim = nil, png = "png/marca_o.png" },
		{ t = "ImageLabel", p = "tres_en_raya", r = {x = -0.426, y = -0.429, w = 1.851, h = 1.851}, id = "marca_x_grande", anim = "sellar", png = "png/marca_x_grande.png" },
		{ t = "ImageLabel", p = "tres_en_raya", r = {x = -0.277, y = -0.277, w = 1.555, h = 1.555}, id = "marca_o_grande", anim = "sellar", png = "png/marca_o_grande.png" },
		{ t = "Frame", p = nil, r = {x = 0, y = 0, w = 1, h = 1}, id = "serpientes", anim = nil, nombre = "Serpientes y escaleras" },
		{ t = "ImageLabel", p = "serpientes", r = {x = -0.391, y = -0.391, w = 1.783, h = 1.783}, id = "serpientes_peon_claro", anim = nil, png = "png/serpientes_peon_claro.png" },
		{ t = "ImageLabel", p = "serpientes", r = {x = -0.389, y = -0.389, w = 1.775, h = 1.775}, id = "serpientes_peon_oscuro", anim = nil, png = "png/serpientes_peon_oscuro.png" },
		{ t = "ImageLabel", p = "serpientes", r = {x = -0.379, y = -0.393, w = 1.761, h = 1.761}, id = "dado_1", anim = "tirar", png = "png/dado_1.png" },
		{ t = "ImageLabel", p = "serpientes", r = {x = -0.379, y = -0.374, w = 1.747, h = 1.747}, id = "dado_2", anim = "tirar", png = "png/dado_2.png" },
		{ t = "ImageLabel", p = "serpientes", r = {x = -0.367, y = -0.379, w = 1.734, h = 1.734}, id = "dado_3", anim = "tirar", png = "png/dado_3.png" },
		{ t = "ImageLabel", p = "serpientes", r = {x = -0.415, y = -0.415, w = 1.820, h = 1.820}, id = "dado_4", anim = "tirar", png = "png/dado_4.png" },
		{ t = "ImageLabel", p = "serpientes", r = {x = -0.348, y = -0.360, w = 1.700, h = 1.700}, id = "dado_5", anim = "tirar", png = "png/dado_5.png" },
		{ t = "ImageLabel", p = "serpientes", r = {x = -0.393, y = -0.388, w = 1.775, h = 1.775}, id = "dado_6", anim = "tirar", png = "png/dado_6.png" },
		{ t = "Frame", p = nil, r = {x = 0, y = 0, w = 1, h = 1}, id = "comun", anim = nil, nombre = "Común" },
		{ t = "ImageLabel", p = "comun", r = {x = 0.174, y = 0.174, w = 0.652, h = 0.652}, id = "insignia_pila", anim = "aparecer", png = "png/insignia_pila.png" },
}
return Config
