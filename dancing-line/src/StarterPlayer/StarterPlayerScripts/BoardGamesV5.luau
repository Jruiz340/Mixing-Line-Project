--[[
	LA PANTALLA DEL TABLERO v5 (19/11/2026): el paquete tablero-v5 + fichas-v5
	de Grok (assets/grok/juegos-mesa-v5, ids en KitV4/IdsMesaV5). Aquí está
	todo lo que DIBUJA (panel de nogal, cabecera de pergamino, tarjetas de
	los dos jugadores con retrato, medallón VS, barra de turno con reloj,
	marco y fondo del tablero, botones de oro/pergamino/madera con icono,
	cinta de ayuda, sprites de las fichas y la tarjeta del final);
	BoardGamesUI sigue con la lógica (qué se pinta y qué se manda).

	Medidas: las de TableroConfig (panel de 840x1032 a 1x) por K. Las
	imágenes son @2x: SliceScale = 0.5 · K (y entre ESCALA si se achicó
	para subirla).
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local I = require(Modules:WaitForChild("KitV4"):WaitForChild("IdsMesaV5"))

local V5 = {}
V5.I = I
local K = 0.7
V5.K = K
V5.PANEL = Vector2.new(840 * K, 1032 * K)
-- el hueco del tablero (TableroConfig: tablero en 152,324 de 536; casillas a 30 del borde)
V5.TABLERO_CENTRO = Vector2.new(420 * K, 592 * K)
V5.TABLERO_MAX = 476 * K

local NUNITO = "rbxasset://fonts/families/Nunito.json"
local TINTA = Color3.fromRGB(58, 40, 27)
local TINTA_SUAVE = Color3.fromRGB(104, 78, 56)
local CREMA = Color3.fromRGB(239, 227, 200)
local GRIS = Color3.fromRGB(120, 110, 96)
V5.TINTA, V5.CREMA = TINTA, CREMA

local function U(x, y)
	return UDim2.fromOffset(x * K, y * K)
end

-- una imagen del paquete en (x, y, w, h) a 1x; slice = SliceCenter @2x del PNG original
function V5.img(parent, id, x, y, w, h, slice, z)
	local im = Instance.new("ImageLabel")
	im.Name = id
	im.BackgroundTransparency = 1
	im.Image = I[id] or ""
	im.Position, im.Size = U(x, y), U(w, h)
	if slice then
		local e = I.ESCALA[id] or 1
		im.ScaleType = Enum.ScaleType.Slice
		im.SliceCenter = Rect.new(slice[1] * e, slice[2] * e, slice[3] * e, slice[4] * e)
		im.SliceScale = 0.5 * K / e
	else
		im.ScaleType = Enum.ScaleType.Fit
	end
	im.ZIndex = z or 1
	im.Parent = parent
	return im
end

function V5.texto(parent, t, x, y, w, h, tam, col, peso, alin, z)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.FontFace = Font.new(NUNITO, peso or Enum.FontWeight.ExtraBold)
	l.Text = t or ""
	l.TextSize = tam
	l.TextColor3 = col or TINTA
	l.TextWrapped = true
	l.TextXAlignment = alin == "izq" and Enum.TextXAlignment.Left or alin == "der" and Enum.TextXAlignment.Right or Enum.TextXAlignment.Center
	l.Position, l.Size = U(x, y), U(w, h)
	l.ZIndex = z or 3
	l.Parent = parent
	return l
end

-- coloca un TextLabel que ya existe (los de BoardGamesUI) en su sitio nuevo
local function recolocar(l, parent, x, y, w, h, tam, col, alin, z)
	l.Parent = parent
	l.AnchorPoint = Vector2.zero
	l.Position, l.Size = U(x, y), U(w, h)
	l.TextSize = tam
	l.TextColor3 = col
	l.TextXAlignment = alin == "izq" and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center
	l.TextYAlignment = Enum.TextYAlignment.Center
	l.ZIndex = z or 3
end

-- una tarjeta de jugador (lado "izq" o "der", como en la maqueta)
local function tarjeta(panel, lado)
	local f = Instance.new("Frame")
	f.Name = "Tarjeta_" .. lado
	f.BackgroundTransparency = 1
	f.Position, f.Size = U(lado == "izq" and 40 or 432, 140), U(368, 112)
	f.Parent = panel
	local t = { frame = f }
	V5.img(f, "tarjeta_jugador", -20, -20, 408, 152, { 104, 104, 712, 200 }, 1)
	t.brillo = V5.img(f, "tarjeta_jugador_turno", -20, -20, 408, 152, { 100, 100, 716, 204 }, 2)
	t.brillo.Visible = false
	local rx = lado == "izq" and 7 or 263
	V5.img(f, "retrato_fondo", rx, 7, 98, 98, nil, 3)
	t.retrato = V5.img(f, "retrato_fondo", rx + 15, 22, 68, 68, nil, 4)
	t.retrato.Name = "Retrato"
	t.retrato.Image = ""
	local rc = Instance.new("UICorner")
	rc.CornerRadius = UDim.new(1, 0)
	rc.Parent = t.retrato
	V5.img(f, "retrato_marco", rx, 7, 98, 98, nil, 5)
	local placa = V5.img(f, "placa_nombre", lado == "izq" and 102 or 50, 10, 216, 56, { 48, 48, 384, 64 }, 3)
	t.nombre = V5.texto(placa, "", 20, 8, 176, 38, 22 * K + 2, TINTA, Enum.FontWeight.ExtraBold, nil, 4)
	t.nombre.TextScaled = true
	local hx = lado == "izq" and 106.4 or 218.4
	V5.img(f, "hueco_ficha", hx, 62.4, 43.2, 43.2, nil, 3)
	t.ficha = V5.img(f, "hueco_ficha", hx - 0.4, 62, 44, 44, nil, 4)
	t.ficha.Name = "Ficha"
	t.ficha.Image = ""
	t.dato = V5.texto(f, "", lado == "izq" and 156 or 62, 68, 150, 32, 19 * K + 3, CREMA, Enum.FontWeight.Bold, lado, 3)
	return t
end

--[[
	Arma el panel: devuelve las piezas que BoardGamesUI va rellenando.
	labels = { title, who, status, hint } (los TextLabel de siempre: se
	recolocan en la cabecera, la barra de turno y la cinta).
]]
function V5.armar(panel, labels)
	local r = {}
	V5.img(panel, "panel_tablero", -26, -26, 892, 1084, { 208, 208, 656, 656 }, 0)
	local cab = V5.img(panel, "cabecera_pergamino", 26, 6, 788, 132, { 100, 100, 796, 164 }, 1)
	recolocar(labels.title, cab, 34, 22, 720, 54, 46 * K, TINTA, nil, 3)
	labels.title.FontFace = Font.new(NUNITO, Enum.FontWeight.Heavy)
	recolocar(labels.who, cab, 34, 74, 720, 30, 21 * K + 1, TINTA_SUAVE, nil, 3)
	r.izq = tarjeta(panel, "izq")
	r.der = tarjeta(panel, "der")
	local vs = V5.img(panel, "medallon_vs", 382, 158, 76, 76, nil, 6)
	V5.texto(vs, "VS", 8, 8, 60, 58, 20 * K + 2, CREMA, Enum.FontWeight.Heavy, nil, 7)
	-- la barra de turno con su reloj
	local turno = Instance.new("Frame")
	turno.Name = "Turno"
	turno.BackgroundTransparency = 1
	turno.Position, turno.Size = U(40, 268), U(760, 52)
	turno.Parent = panel
	r.turno = turno
	local pista = V5.img(turno, "turno_pista", 58, 2, 708, 50, { 42, 36, 582, 40 }, 1)
	r.relleno = V5.img(pista, "turno_relleno", 0, 0, 708, 50, { 42, 36, 582, 40 }, 2)
	r.rellenoAncho = 708 * K
	recolocar(labels.status, turno, 88, 8, 660, 38, 19 * K + 5, TINTA, "izq", 4)
	local esfera = V5.img(turno, "reloj_esfera", -9.62, -9.62, 71.25, 71.25, nil, 5)
	r.arco = V5.img(esfera, "reloj_arco_100", 0, 0, 71.25, 71.25, nil, 6)
	r.segundos = V5.texto(esfera, "", 5.62, 5.62, 60, 58, 22 * K + 2, CREMA, Enum.FontWeight.Heavy, nil, 7)
	-- el separador y la cinta de ayuda
	V5.img(panel, "separador_laton", 114, 859, 612, 36, nil, 1)
	local cinta = V5.img(panel, "cinta_info", 70, 964, 700, 64, { 104, 62, 696, 66 }, 1)
	recolocar(labels.hint, cinta, 44, 6, 612, 50, 15 * K + 7, TINTA, nil, 3)
	labels.hint.TextWrapped = true
	labels.hint.TextScaled = false
	-- el marco y el fondo del tablero (se ajustan a cada juego)
	r.fondo = Instance.new("ImageLabel")
	r.fondo.Name = "FondoTablero"
	r.fondo.BackgroundTransparency = 1
	r.fondo.ScaleType = Enum.ScaleType.Tile
	r.fondo.ZIndex = 1
	r.fondo.Parent = panel
	r.marco = Instance.new("ImageLabel")
	r.marco.Name = "MarcoTablero"
	r.marco.BackgroundTransparency = 1
	r.marco.ScaleType = Enum.ScaleType.Slice
	r.marco.ZIndex = 4
	r.marco.Parent = panel
	return r
end

-- el marco y el fondo alrededor del tablero (board: el Frame de casillas)
local MARCO = {
	mancala = "marco_tablero_mancala",
	serpientes = "marco_tablero_serpientes",
}
local FONDO = {
	reversi = "fondo_fieltro_verde",
	go = "fondo_madera_clara",
	gomoku = "fondo_madera_clara",
	ajedrez = "fondo_madera_oscura",
	damas = "fondo_madera_oscura",
	cuatro = "fondo_madera_oscura",
	tres = "fondo_pergamino",
	ultimate = "fondo_pergamino",
	serpientes = "fondo_pergamino",
	mancala = "fondo_madera_media",
}
function V5.marco(r, board, game)
	local pos, size = board.AbsolutePosition, board.AbsoluteSize
	-- en unidades del panel (sin la escala de UI.fit): Position y Size del board
	local p = board.Position
	local w, h = board.Size.X.Offset, board.Size.Y.Offset
	local cx, cy = p.X.Offset, p.Y.Offset
	local x0, y0 = cx - w * board.AnchorPoint.X, cy - board.AnchorPoint.Y * h
	local borde = 52 * K
	local id = MARCO[game] or "marco_tablero_cuadrado"
	local e = I.ESCALA[id] or 1
	r.marco.Image = I[id] or ""
	if id == "marco_tablero_mancala" then
		r.marco.SliceCenter = Rect.new(140 * e, 140 * e, 1068 * e, 408 * e)
	else
		r.marco.SliceCenter = Rect.new(140 * e, 140 * e, 548 * e, 548 * e)
	end
	r.marco.SliceScale = 0.5 * K / e
	r.marco.Position = UDim2.fromOffset(x0 - borde, y0 - borde)
	r.marco.Size = UDim2.fromOffset(w + borde * 2, h + borde * 2)
	local f = FONDO[game] or "fondo_madera_media"
	r.fondo.Image = I[f] or ""
	r.fondo.TileSize = UDim2.fromOffset(256 * K, 256 * K)
	r.fondo.Position = UDim2.fromOffset(x0 - 2, y0 - 2)
	r.fondo.Size = UDim2.fromOffset(w + 4, h + 4)
	local _ = pos and size
end

-- un botón con su estilo (oro / pergamino / madera) y su icono
local ESTILO = {
	oro = { "boton_oro_normal", "boton_oro_presionado", "boton_oro_hover", TINTA, "_tinta" },
	pergamino = { "boton_pergamino_normal", "boton_pergamino_presionado", "boton_pergamino_hover", TINTA, "_tinta" },
	madera = { "boton_madera_normal", "boton_madera_presionado", "boton_madera_hover", CREMA, "_crema" },
}
function V5.boton(parent, nombre, texto, estilo, icono, ancho, fn, click)
	local s = ESTILO[estilo] or ESTILO.pergamino
	local b = Instance.new("ImageButton")
	b.Name = nombre
	b.BackgroundTransparency = 1
	b.AutoButtonColor = false
	b.Image = I[s[1]] or ""
	b.PressedImage = I[s[2]] or ""
	b.HoverImage = I[s[3]] or ""
	b.ScaleType = Enum.ScaleType.Slice
	b.SliceCenter = Rect.new(88, 88, 464, 108)
	b.SliceScale = 0.5 * K
	b.Size = UDim2.fromOffset((ancho or 276) * K, 108 * K)
	b.Parent = parent
	local fila = Instance.new("Frame")
	fila.BackgroundTransparency = 1
	fila.AnchorPoint = Vector2.new(0.5, 0.5)
	fila.Position = UDim2.fromScale(0.5, 0.47)
	fila.Size = UDim2.new(1, -40 * K, 0, 40 * K)
	fila.Parent = b
	local lista = Instance.new("UIListLayout")
	lista.FillDirection = Enum.FillDirection.Horizontal
	lista.HorizontalAlignment = Enum.HorizontalAlignment.Center
	lista.VerticalAlignment = Enum.VerticalAlignment.Center
	lista.Padding = UDim.new(0, 8 * K)
	lista.Parent = fila
	if icono then
		local ic = Instance.new("ImageLabel")
		ic.BackgroundTransparency = 1
		ic.Image = I["icono_" .. icono .. s[5]] or ""
		ic.Size = UDim2.fromOffset(30 * K, 30 * K)
		ic.ZIndex = 3
		ic.Parent = fila
	end
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.FontFace = Font.new(NUNITO, Enum.FontWeight.ExtraBold)
	t.Text = texto
	t.TextSize = 21.6 * K + 3
	t.TextColor3 = s[4]
	t.AutomaticSize = Enum.AutomaticSize.X
	t.Size = UDim2.fromOffset(0, 40 * K)
	t.ZIndex = 3
	t.Parent = fila
	b.Activated:Connect(function()
		if click then
			pcall(click)
		end
		fn()
	end)
	return b
end

--[[
	La ficha de cada juego como sprite (fichas-v5): id de la imagen y su
	ancho en casillas (el cuerpo queda centrado; la sombra sobresale).
	info = J.ver(...) para los juegos nuevos; v = valor de la casilla para
	los de siempre. nil = no hay sprite (se queda como estaba).
]]
local ANCHO = {
	go_piedra_negra = 1.233, go_piedra_blanca = 1.258, hex_ficha_roja = 1.21, hex_ficha_azul = 1.21,
	reversi_oscura = 1.254, reversi_clara = 1.247, dama_clara = 1.203, dama_oscura = 1.197,
	dama_clara_rey = 1.203, dama_oscura_rey = 1.197, avance_peon_claro = 1.613, avance_peon_oscuro = 1.607,
	canto_claro = 1.273, canto_oscuro = 1.287, tablut_atacante = 1.54, tablut_defensor = 1.546,
	tablut_rey = 1.283, zorro = 1.276, oca = 1.284, nim_palito = 1.465, ataxx_gema_verde = 1.453,
	ataxx_gema_morada = 1.508, marca_x = 1.566, marca_o = 1.318, serpientes_peon_claro = 1.783,
	serpientes_peon_oscuro = 1.775, mancala_hoyo = 1.24,
}
V5.ANCHO = ANCHO
-- lado 1 / lado 2 de cada juego (por sus nombres: claras, negras, rojas...)
local POR_LADO = {
	gomoku = { "go_piedra_negra", "go_piedra_blanca" },
	go = { "go_piedra_negra", "go_piedra_blanca" },
	hex = { "hex_ficha_roja", "hex_ficha_azul" },
	hasami = { "dama_clara", "dama_oscura" },
	alquerque = { "dama_clara", "dama_oscura" },
	avance = { "avance_peon_claro", "avance_peon_oscuro" },
	clobber = { "canto_oscuro", "canto_claro" },
	konane = { "canto_oscuro", "canto_claro" },
	tablut = { "tablut_atacante", "tablut_defensor" },
	ataxx = { "ataxx_gema_verde", "ataxx_gema_morada" },
	ultimate = { "marca_x", "marca_o" },
	serpientes = { "serpientes_peon_claro", "serpientes_peon_oscuro" },
	reversi = { "reversi_clara", "reversi_oscura" },
	damas = { "dama_clara", "dama_oscura" },
	tres = { "marca_x", "marca_o" },
}
V5.POR_LADO = POR_LADO
function V5.ficha(game, v, info)
	if info then
		local f = info.forma
		if f == "zorro" then
			return "zorro"
		elseif f == "ganso" then
			return "oca"
		elseif f == "palito" then
			return "nim_palito"
		elseif f == "semillas" or info.dos then
			return nil
		end
		local par = POR_LADO[game]
		if game == "tablut" and info.rey then
			return "tablut_rey"
		end
		if par and info.lado then
			return par[info.lado]
		end
		return nil
	end
	if v == nil then
		return nil
	end
	if game == "reversi" or game == "tres" then
		return POR_LADO[game][v]
	elseif game == "damas" and type(v) == "table" then
		return POR_LADO.damas[v.s] .. (v.king and "_rey" or "")
	end
	return nil
end

-- la ficha de cada lado para la tarjeta del jugador
function V5.fichaDeLado(game, lado)
	local par = POR_LADO[game]
	if game == "zorro" then
		return lado == 1 and "oca" or "zorro"
	end
	return par and par[lado] or nil
end

-- el retrato: tu cabeza (o la del otro si está en el servidor) o la máquina
function V5.retrato(img, nombre, esMaquina)
	if esMaquina then
		img.Image = I.icono_maquina_crema or ""
		img.ScaleType = Enum.ScaleType.Fit
		return
	end
	for _, p in ipairs(Players:GetPlayers()) do
		if p.DisplayName == nombre or p.Name == nombre then
			img.Image = "rbxthumb://type=AvatarHeadShot&id=" .. p.UserId .. "&w=150&h=150"
			img.ScaleType = Enum.ScaleType.Crop
			return
		end
	end
	img.Image = ""
end

-- el reloj de turno: arco por pasos de 10 % y la barra que se vacía
function V5.reloj(r, segundos, total)
	local frac = total > 0 and math.clamp(segundos / total, 0, 1) or 0
	local paso = math.clamp(math.floor(frac * 10 + 0.5) * 10, 0, 100)
	r.arco.Image = I[string.format("reloj_arco_%03d", paso)] or ""
	r.segundos.Text = tostring(math.max(0, math.floor(segundos)))
	r.relleno.Size = UDim2.fromOffset(math.max(42 * K, r.rellenoAncho * frac), 50 * K)
	r.relleno.Visible = frac > 0
end

-- el brillo de turno: late despacio en la tarjeta de quien juega
function V5.brillo(t, on)
	t.brillo.Visible = on
	if on and not t.latido then
		t.latido = TweenService:Create(t.brillo, TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { ImageTransparency = 0.45 })
		t.brillo.ImageTransparency = 0.15
		t.latido:Play()
	end
end

--[[
	La tarjeta del final (victoria / derrota / empate) sobre el tablero:
	velo, tarjeta de pergamino, cinta con el título, trofeo o sello y la frase.
	Se cierra tocándola.
]]
function V5.final(panel)
	local f = Instance.new("TextButton")
	f.Name = "Final"
	f.Text = ""
	f.AutoButtonColor = false
	f.BackgroundColor3 = Color3.new(0, 0, 0)
	f.BackgroundTransparency = 0.45
	f.Position, f.Size = U(30, 260), U(780, 600)
	f.ZIndex = 30
	f.Visible = false
	f.Parent = panel
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 12)
	c.Parent = f
	local tarjeta = V5.img(f, "final_tarjeta", 150, 70, 480, 470, { 168, 168, 568, 568 }, 31)
	local destello = V5.img(f, "final_destello", 240, 100, 300, 300, nil, 32)
	local trofeo = V5.img(f, "final_trofeo_laton", 310, 130, 160, 240, nil, 33)
	local sello = V5.img(f, "final_sello_oscuro", 300, 150, 180, 180, nil, 33)
	local cinta = V5.img(f, "final_cinta_victoria", 110, 40, 560, 110, nil, 34)
	local titulo = V5.texto(cinta, "", 60, 18, 440, 60, 34 * K + 4, CREMA, Enum.FontWeight.Heavy, nil, 35)
	local frase = V5.texto(f, "", 190, 390, 400, 90, 22 * K + 3, TINTA, Enum.FontWeight.ExtraBold, nil, 34)
	local pista = V5.texto(f, "Toca para ver el tablero", 190, 480, 400, 30, 14 * K + 3, TINTA_SUAVE, Enum.FontWeight.Bold, nil, 34)
	local giro = nil
	f.Activated:Connect(function()
		f.Visible = false
	end)
	local api = {}
	function api.mostrar(tipo, texto)
		destello.Visible = tipo == "victoria"
		trofeo.Visible = tipo == "victoria"
		sello.Visible = tipo ~= "victoria"
		sello.Image = I[tipo == "empate" and "final_sello_verde" or "final_sello_oscuro"] or ""
		cinta.Image = I["final_cinta_" .. tipo] or ""
		titulo.Text = tipo == "victoria" and "¡VICTORIA!" or tipo == "empate" and "EMPATE" or "DERROTA"
		frase.Text = texto or ""
		f.Visible = true
		-- la tarjeta cae con un rebote; el destello gira lento
		tarjeta.Position = U(150, 40)
		TweenService:Create(tarjeta, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = U(150, 70) }):Play()
		if giro then
			giro:Cancel()
		end
		destello.Rotation = 0
		giro = TweenService:Create(destello, TweenInfo.new(12, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1), { Rotation = 360 })
		giro:Play()
	end
	function api.ocultar()
		f.Visible = false
	end
	api.frame = f
	local _ = pista
	return api
end

-- (19/11/2026) EL AUTÓMATA (automata-v5): su cara según el ánimo
V5.ANIMO = {
	neutral = "automata_retrato_neutral",
	pensando = "automata_retrato_pensando",
	contento = "automata_retrato_contento",
	sorpresa = "automata_retrato_sorpresa",
	triste = "automata_retrato_triste",
}
function V5.automata(img, animo)
	img.Image = I[V5.ANIMO[animo] or V5.ANIMO.neutral] or ""
	img.ScaleType = Enum.ScaleType.Crop
end

-- sus globos sobre su tarjeta: normal, grito ("¡Tu turno!") y pensando
-- (tres puntos que se mueven). Cola a la izquierda, como en la maqueta.
local GLOBO = {
	normal = { "globo_normal_izq", { 124, 70, 350, 130 }, 236, 120 },
	grito = { "globo_grito_izq", { 112, 96, 264, 126 }, 186, 126 },
	pensando = { "globo_pensando_izq", { 112, 72, 228, 86 }, 150, 105 },
}
function V5.globo(tarjeta)
	local g = Instance.new("ImageLabel")
	g.Name = "GloboMaquina"
	g.BackgroundTransparency = 1
	g.ScaleType = Enum.ScaleType.Slice
	g.ZIndex = 12
	g.Visible = false
	g.Parent = tarjeta.frame
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.FontFace = Font.new(NUNITO, Enum.FontWeight.Heavy)
	t.TextColor3 = TINTA
	t.TextScaled = true
	t.TextWrapped = true
	t.Position = UDim2.new(0, 24 * K, 0, 16 * K)
	t.Size = UDim2.new(1, -48 * K, 1, -48 * K)
	t.ZIndex = 13
	t.Parent = g
	local tope = Instance.new("UITextSizeConstraint")
	tope.MaxTextSize = 18
	tope.Parent = t
	local puntos = V5.img(g, "puntos_pensando_1", 0, 0, 68, 28, nil, 13)
	puntos.AnchorPoint = Vector2.new(0.5, 0.5)
	puntos.Position = UDim2.fromScale(0.55, 0.42)
	local api = {}
	local turno, pensando = 0, false
	local function poner(tipo)
		local d = GLOBO[tipo]
		g.Image = I[d[1]] or ""
		g.SliceCenter = Rect.new(d[2][1], d[2][2], d[2][3], d[2][4])
		g.SliceScale = 0.5 * K
		g.Position = U(150, -d[4] + 18)
		g.Size = U(d[3], d[4])
	end
	function api.decir(tipo, texto, dur)
		pensando = false
		turno += 1
		local mio = turno
		poner(tipo)
		t.Text = texto
		t.Visible = true
		puntos.Visible = false
		g.Visible = true
		g.ImageTransparency = 1
		TweenService:Create(g, TweenInfo.new(0.18), { ImageTransparency = 0 }):Play()
		task.delay(dur or 2, function()
			if turno == mio and not pensando then
				g.Visible = false
			end
		end)
	end
	function api.pensar(on)
		if on == pensando then
			return
		end
		pensando = on
		turno += 1
		if on then
			poner("pensando")
			t.Visible = false
			puntos.Visible = true
			g.Visible = true
			task.spawn(function()
				local k = 1
				while pensando do
					puntos.Image = I["puntos_pensando_" .. k] or ""
					k = k % 3 + 1
					task.wait(0.25)
				end
			end)
		else
			g.Visible = false
		end
	end
	function api.ocultar()
		pensando = false
		turno += 1
		g.Visible = false
	end
	return api
end

-- (19/11/2026) marcas-v5: una marca sobre una casilla (última jugada, brillo
-- de la ficha elegida), dentro de su sitio de la capa de fichas
function V5.marca(parent, id, escala, z)
	local m = Instance.new("ImageLabel")
	m.Name = id
	m.BackgroundTransparency = 1
	m.Image = I[id] or ""
	m.ScaleType = Enum.ScaleType.Fit
	m.AnchorPoint = Vector2.new(0.5, 0.5)
	m.Position = UDim2.fromScale(0.5, 0.5)
	m.Size = UDim2.fromScale(escala, escala)
	m.ZIndex = z or 0
	m.Visible = false
	m.Parent = parent
	return m
end

return V5
