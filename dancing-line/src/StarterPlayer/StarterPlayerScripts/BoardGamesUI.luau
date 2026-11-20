--[[
	EL TABLERO EN PANTALLA del club de juegos de mesa (07/10/2026). Sale a
	la DERECHA cuando te sientas en una mesa (no tapa el centro) y se va al
	levantarte. Las reglas las sabe el servidor (BoardService): aqui se
	pinta lo que manda (BoardUpdate, el tablero como texto y tus jugadas
	legales) y se le piden las jugadas (BoardAction).

	  - Tres en raya: toca una casilla.
	  - 4 en linea: toca cualquier casilla de la columna.
	  - Damas y ajedrez: toca tu ficha (se marcan sus destinos con un
	    punto) y luego adonde va. En damas, si tienes que seguir comiendo,
	    la ficha ya sale elegida.
	Cada uno ve el tablero desde su lado (las negras, con su fila abajo).
	Botones: "🤖 Contra la máquina" mientras esperas, "🏳️ Rendirse"
	durante la partida y "🔁 Otra" al acabar. Saltar te levanta.
]]

local Players = game:GetService("Players")

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local BoardGames = require(Modules:WaitForChild("BoardGames"))
-- (19/11/2026) el dibujo v5 de Grok (tablero-v5 + fichas-v5)
local V5 = require(script.Parent:WaitForChild("BoardGamesV5"))

local BoardGamesUI = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

--[[
	Las piezas de ajedrez en pantalla: una ficha redonda (blanca o negra)
	con la inicial en español. (07/10/2026: con los simbolos de ajedrez
	unicode algunas piezas no salian en la letra de Roblox y el peon salia
	como emoji, negro para los dos.)
]]
local LETTER = { K = "R", Q = "D", R = "T", B = "A", N = "C", P = "P" }
local TOKEN = { rgb(250, 246, 236), rgb(52, 48, 66) }
local TOKEN_INK = { rgb(52, 48, 66), rgb(250, 246, 236) }
local SIDE_COLOR = {
	ajedrez = { rgb(255, 255, 255), rgb(40, 36, 52) },
	damas = { rgb(240, 70, 80), rgb(46, 44, 58) },
	cuatro = { rgb(240, 70, 80), rgb(255, 210, 60) },
	tres = { rgb(255, 110, 160), rgb(80, 160, 255) },
	reversi = { rgb(240, 234, 220), rgb(34, 30, 36) },
}
local SIDE_NAME = {
	ajedrez = { "blancas", "negras" },
	damas = { "claras", "oscuras" },
	cuatro = { "rojas", "amarillas" },
	tres = { "X", "O" },
	reversi = { "blancas", "negras" },
}
-- (18/11/2026) el club remodelado: la pantalla con el estilo v5 (madera,
-- pergamino, Nunito y Mixing Rótulo); las damas en madera como en la mesa
SIDE_COLOR.damas = { rgb(232, 212, 172), rgb(92, 60, 40) }
-- (18/11/2026) los quince juegos nuevos de la Galería (JuegosMesa)
local J = BoardGames.J
for _, d in ipairs(J.ORDEN) do
	SIDE_COLOR[d.id] = { rgb(d.colores[1][1], d.colores[1][2], d.colores[1][3]), rgb(d.colores[2][1], d.colores[2][2], d.colores[2][3]) }
	SIDE_NAME[d.id] = d.nombres
end
local function c3(t, def)
	return t and rgb(t[1], t[2], t[3]) or def
end
local NUNITO = "rbxasset://fonts/families/Nunito.json"
local CREMA, NEUTRO = rgb(239, 227, 200), rgb(203, 191, 169)

function BoardGamesUI.start(ctx)
	local UI = ctx.UI
	local remotes = Modules:WaitForChild("Remotes")
	local action = remotes:WaitForChild("BoardAction", 20)
	local update = remotes:WaitForChild("BoardUpdate", 20)
	if not action or not update then
		return nil
	end
	local self = { data = nil, selected = nil }

	local panel = Instance.new("Frame")
	panel.Name = "BoardPanel"
	panel.AnchorPoint = Vector2.new(1, 0.5)
	panel.Position = UDim2.new(1, -18, 0.5, 0)
	-- (19/11/2026) el panel v5: 840x1032 de la maqueta de Grok, por V5.K
	panel.Size = UDim2.fromOffset(V5.PANEL.X, V5.PANEL.Y)
	panel.BackgroundTransparency = 1
	panel.Visible = false
	panel.Parent = ctx.gui
	UI.fit(panel, 1280, 790, 0.45, 1)
	-- el tablón de madera v5 de fondo
	do
		local I = require(Modules:WaitForChild("KitV4"):WaitForChild("IdsV5"))
		local fondo = Instance.new("ImageLabel")
		fondo.Name = "Fondo"
		fondo.BackgroundTransparency = 1
		fondo.Image = I.p_tablero or ""
		fondo.ScaleType = Enum.ScaleType.Slice
		fondo.SliceCenter = Rect.new(46, 46, 978, 568)
		fondo.SliceScale = 0.5
		fondo.Size = UDim2.fromScale(1, 1)
		fondo.ZIndex = 0
		fondo.Parent = panel
		fondo.Visible = false -- (19/11/2026) ahora el nogal del panel v5
		self.I = I
	end

	local function label(text, size, y, h, color, font)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.FontFace = Font.new(NUNITO, font == UI.font.display and Enum.FontWeight.ExtraBold or Enum.FontWeight.Bold)
		l.Text = text
		l.TextSize = size
		l.TextColor3 = color or CREMA
		l.TextWrapped = true
		l.Position = UDim2.new(0, 16, 0, y)
		l.Size = UDim2.new(1, -32, 0, h)
		l.Parent = panel
		return l
	end
	local title = label("", 26, 14, 30, CREMA, UI.font.display)
	local who = label("", 15, 44, 22, NEUTRO)
	local status = label("", 17, 66, 24, rgb(232, 196, 120))

	local board = Instance.new("Frame")
	board.Name = "Board"
	board.AnchorPoint = Vector2.new(0.5, 0.5)
	board.Position = UDim2.fromOffset(V5.TABLERO_CENTRO.X, V5.TABLERO_CENTRO.Y)
	board.Size = UDim2.new(0, 300, 0, 300)
	board.BackgroundColor3 = rgb(120, 84, 60)
	board.BackgroundTransparency = 1
	board.ZIndex = 2
	board.Parent = panel

	local buttons = Instance.new("Frame")
	buttons.BackgroundTransparency = 1
	-- (19/11/2026) la fila de botones de la maqueta v5 (y = 870)
	buttons.AnchorPoint = Vector2.new(0.5, 0)
	buttons.Position = UDim2.new(0.5, 0, 0, 870 * V5.K)
	buttons.Size = UDim2.new(1, -20, 0, 108 * V5.K)
	buttons.ZIndex = 5
	buttons.Parent = panel
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.Padding = UDim.new(0, -12 * V5.K)
	list.Parent = buttons
	local function ask(what, arg)
		local data = self.data
		if not data then
			return
		end
		task.spawn(function()
			local ok, result = pcall(function()
				return action:InvokeServer(data.table, what, arg)
			end)
			if ok and typeof(result) == "table" and not result.ok and result.error then
				ctx.toast(result.error)
			end
		end)
	end
	-- botones de madera v5 (el claro, de pergamino, para lo principal)
	-- (19/11/2026) los botones v5: oro solo para "Contra la máquina",
	-- madera para Rendirse y pergamino para lo demás, cada uno con su icono
	local ESTILO_BOTON = {
		Bot = { "oro", "maquina", 340 },
		Resign = { "madera", "bandera", 276 },
		Again = { "pergamino", "reiniciar", 300 },
		Pass = { "pergamino", "pasar", 276 },
		Dice = { "pergamino", "dado", 300 },
	}
	local function boton(nombre, texto, _ancho, _claro, fn)
		local e = ESTILO_BOTON[nombre] or { "pergamino", nil, 276 }
		return V5.boton(buttons, nombre, texto, e[1], e[2], e[3], fn, UI.click)
	end
	local botButton = boton("Bot", "Contra la máquina", 250, true, function()
		ask("bot")
	end)
	local resignButton = boton("Resign", "Rendirse", 170, false, function()
		ask("resign")
	end)
	local againButton = boton("Again", "Otra partida", 200, true, function()
		ask("again")
	end)
	-- (18/11/2026) el go se puede pasar; en serpientes se tira el dado
	local passButton = boton("Pass", "Pasar", 140, false, function()
		ask("move", { pasar = true })
	end)
	local diceButton = boton("Dice", "Tirar el dado", 200, true, function()
		ask("move", { tirar = true })
	end)
	passButton.Visible, diceButton.Visible = false, false
	local hint = label("Salta para levantarte (a media partida es rendirse).", 12, 0, 18, NEUTRO)
	hint.AnchorPoint = Vector2.new(0, 1)
	hint.Position = UDim2.new(0, 16, 1, -10)
	-- (19/11/2026) el panel v5: nogal, cabecera de pergamino, tarjetas de los
	-- dos jugadores, barra de turno con reloj, cinta de ayuda, marco del
	-- tablero y la tarjeta del final (BoardGamesV5)
	local v5 = V5.armar(panel, { title = title, who = who, status = status, hint = hint })
	local finalV5 = V5.final(panel)
	local globoV5 = V5.globo(v5.der)

	----------------------------------------------------------------
	-- (18/11/2026) CÓMO SE JUEGA (el dueño: "debe haber un mini tutorial o
	-- nota que diga cómo se juegan los juegos"). Una hoja de pergamino sobre
	-- el tablero con la meta, los pasos, cómo se gana y qué tocar
	-- (`ComoSeJuega.luau`). Sale sola la primera vez que te sientas en cada
	-- juego (en esta visita) y siempre con el disco "?" de arriba.
	local Como = require(Modules:WaitForChild("ComoSeJuega"))
	local TINTA, TINTA_SUAVE = rgb(58, 38, 24), rgb(112, 84, 58)
	local vistos = {}
	local hoja = Instance.new("Frame")
	hoja.Name = "ComoSeJuega"
	hoja.AnchorPoint = Vector2.new(0.5, 0)
	hoja.Position = UDim2.new(0.5, 0, 0, 262 * V5.K)
	hoja.Size = UDim2.new(1, -60 * V5.K, 0, 600 * V5.K)
	hoja.BackgroundColor3 = rgb(241, 229, 202)
	hoja.ZIndex = 20
	hoja.Visible = false
	hoja.Active = true
	hoja.Parent = panel
	UI.corner(hoja, 12)
	do
		local borde = Instance.new("UIStroke")
		borde.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		borde.Color = rgb(150, 108, 62)
		borde.Thickness = 3
		borde.Parent = hoja
		local brillo = Instance.new("UIGradient")
		brillo.Rotation = 90
		brillo.Color = ColorSequence.new(rgb(255, 255, 255), rgb(222, 206, 172))
		brillo.Parent = hoja
	end
	local function texto(padre, t, tam, col, peso, alto)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.FontFace = Font.new(NUNITO, peso or Enum.FontWeight.Bold)
		l.Text = t
		l.TextSize = tam
		l.TextColor3 = col or TINTA
		l.TextWrapped = true
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.TextYAlignment = Enum.TextYAlignment.Top
		l.Size = UDim2.new(1, 0, 0, alto or 0)
		l.AutomaticSize = alto and Enum.AutomaticSize.None or Enum.AutomaticSize.Y
		l.ZIndex = 21
		l.Parent = padre
		return l
	end
	local hojaTitulo = texto(hoja, "Cómo se juega", 28, TINTA, Enum.FontWeight.ExtraBold, 30)
	hojaTitulo.Position = UDim2.new(0, 18, 0, 12)
	hojaTitulo.Size = UDim2.new(1, -36, 0, 30)
	local hojaJuego = texto(hoja, "", 17, TINTA_SUAVE, Enum.FontWeight.Bold, 18)
	hojaJuego.Position = UDim2.new(0, 18, 0, 40)
	hojaJuego.Size = UDim2.new(1, -36, 0, 18)
	local raya = Instance.new("Frame")
	raya.BackgroundColor3 = rgb(196, 160, 104)
	raya.BorderSizePixel = 0
	raya.Position = UDim2.new(0, 18, 0, 62)
	raya.Size = UDim2.new(1, -36, 0, 2)
	raya.ZIndex = 21
	raya.Parent = hoja
	local cuerpo = Instance.new("ScrollingFrame")
	cuerpo.BackgroundTransparency = 1
	cuerpo.BorderSizePixel = 0
	cuerpo.Position = UDim2.new(0, 18, 0, 70)
	cuerpo.Size = UDim2.new(1, -30, 1, -136)
	cuerpo.CanvasSize = UDim2.new(0, 0, 0, 0)
	cuerpo.AutomaticCanvasSize = Enum.AutomaticSize.Y
	cuerpo.ScrollBarThickness = 4
	cuerpo.ScrollBarImageColor3 = rgb(150, 108, 62)
	cuerpo.ZIndex = 21
	cuerpo.Parent = hoja
	local lista = Instance.new("UIListLayout")
	lista.Padding = UDim.new(0, 9)
	lista.SortOrder = Enum.SortOrder.LayoutOrder
	lista.Parent = cuerpo
	local cerrarHoja = Instance.new("ImageButton")
	cerrarHoja.Name = "Entendido"
	cerrarHoja.BackgroundTransparency = 1
	cerrarHoja.AutoButtonColor = false
	cerrarHoja.Image = self.I.r_boton_principal_normal or ""
	cerrarHoja.ScaleType = Enum.ScaleType.Slice
	cerrarHoja.SliceCenter = Rect.new(52, 52, 464, 114)
	cerrarHoja.SliceScale = 0.32
	cerrarHoja.AnchorPoint = Vector2.new(0.5, 1)
	cerrarHoja.Position = UDim2.new(0.5, 0, 1, -12)
	cerrarHoja.Size = UDim2.new(0, 190, 0, 48)
	cerrarHoja.ZIndex = 22
	cerrarHoja.Parent = hoja
	do
		local t = texto(cerrarHoja, "¡A jugar!", 18, rgb(42, 29, 21), Enum.FontWeight.ExtraBold, 48)
		t.Size = UDim2.fromScale(1, 1)
		t.TextXAlignment = Enum.TextXAlignment.Center
		t.TextYAlignment = Enum.TextYAlignment.Center
		t.ZIndex = 23
	end
	cerrarHoja.Activated:Connect(function()
		pcall(UI.click)
		hoja.Visible = false
	end)
	local function mostrarComo(game)
		local c = Como[game]
		if not c then
			return
		end
		for _, x in ipairs(cuerpo:GetChildren()) do
			if x:IsA("GuiObject") then
				x:Destroy()
			end
		end
		local g = BoardGames.BY_ID[game]
		hojaJuego.Text = g and g.name or ""
		local n = 0
		local function linea(t, tam, col, peso)
			n += 1
			local l = texto(cuerpo, t, tam, col, peso)
			l.LayoutOrder = n
			l.Size = UDim2.new(1, -8, 0, 0)
			return l
		end
		-- (letra grande: el panel se ve a ~0,57 en un portátil)
		linea(c.meta, 22, TINTA, Enum.FontWeight.ExtraBold)
		for i, p in ipairs(c.pasos) do
			linea(i .. ".  " .. p, 19, TINTA, Enum.FontWeight.SemiBold)
		end
		linea("Cómo se gana", 18, rgb(150, 96, 40), Enum.FontWeight.ExtraBold)
		linea(c.gana, 19, TINTA, Enum.FontWeight.SemiBold)
		linea("En la pantalla", 18, rgb(150, 96, 40), Enum.FontWeight.ExtraBold)
		linea(c.toca, 19, TINTA_SUAVE, Enum.FontWeight.SemiBold)
		cuerpo.CanvasPosition = Vector2.zero
		hoja.Visible = true
	end
	self.comoSeJuega = mostrarComo
	-- el disco "?" de arriba a la derecha: abre (o cierra) la hoja
	local disco = Instance.new("ImageButton")
	disco.Name = "ComoSeJuegaBoton"
	disco.BackgroundTransparency = 1
	disco.AutoButtonColor = false
	disco.Image = self.I.p_disco_pergamino_normal or ""
	disco.AnchorPoint = Vector2.new(1, 0)
	disco.Position = UDim2.new(1, -14, 0, 12)
	disco.Size = UDim2.new(0, 40, 0, 40)
	disco.ZIndex = 5
	disco.Parent = panel
	do
		local t = texto(disco, "?", 22, TINTA, Enum.FontWeight.ExtraBold, 40)
		t.Size = UDim2.fromScale(1, 1)
		t.TextXAlignment = Enum.TextXAlignment.Center
		t.TextYAlignment = Enum.TextYAlignment.Center
		t.ZIndex = 6
	end
	disco.Activated:Connect(function()
		pcall(UI.click)
		if hoja.Visible then
			hoja.Visible = false
		elseif self.data then
			mostrarComo(self.data.game)
		end
	end)

	----------------------------------------------------------------
	-- Pintar

	local cells = {}
	local ganFrames = {} -- (18/11/2026) tres en raya gigante: velo de cada tablero pequeño ganado
	local layoutKey = nil
	local timeLeftAt, timeLeft = 0, 0

	local function screenToBoard(data, sr, sc, rows, cols)
		-- sr, sc: fila y columna en pantalla (1 arriba, 1 a la izquierda).
		local flip = data.you == 2 and data.game ~= "cuatro"
		local r = flip and sr or rows - sr + 1
		local c = flip and cols - sc + 1 or sc
		return r, c
	end

	local function movesFrom(data, r, c)
		local out = {}
		for _, m in ipairs(data.legal or {}) do
			if m.fr == r and m.fc == c then
				table.insert(out, m)
			end
		end
		return out
	end

	local paint

	local function onCell(r, c)
		local data = self.data
		if not data or not data.legal or data.over then
			return
		end
		local jd = J.DEFS[data.game]
		if jd and jd.tipo == "dado" then
			return
		end
		if data.game == "tres" or data.game == "reversi" or (jd and jd.tipo == "poner") then
			ask("move", { r = r, c = c })
		elseif data.game == "cuatro" then
			ask("move", { c = c })
		else
			local sel = self.selected
			if sel then
				for _, m in ipairs(movesFrom(data, sel.r, sel.c)) do
					if m.tr == r and m.tc == c then
						self.selected = nil
						ask("move", { fr = m.fr, fc = m.fc, tr = m.tr, tc = m.tc })
						return
					end
				end
			end
			if #movesFrom(data, r, c) > 0 then
				self.selected = { r = r, c = c }
			else
				self.selected = nil
			end
			paint()
		end
	end

	local function build(data)
		local g = BoardGames.BY_ID[data.game]
		local key = data.game .. ":" .. tostring(data.you)
		if key == layoutKey then
			return
		end
		layoutKey = key
		for _, child in ipairs(board:GetChildren()) do
			child:Destroy()
		end
		cells = {}
		ganFrames = {}
		local jd = J.DEFS[data.game]
		local hexCols = (jd and jd.hex) and (g.rows - 1) / 2 or 0
		-- (19/11/2026) el hueco del tablero v5 (los largos, como el mancala, más anchos)
		local size = math.floor(math.min(680 * V5.K / (g.cols + hexCols), V5.TABLERO_MAX / g.rows))
		board.Size = UDim2.new(0, size * (g.cols + hexCols) + 8, 0, size * g.rows + 8)
		board.BackgroundColor3 = jd and c3(jd.tablero.fondo, rgb(92, 66, 46)) or data.game == "cuatro" and rgb(74, 52, 36) or data.game == "tres" and rgb(239, 227, 200)
			or data.game == "reversi" and rgb(16, 52, 32) or rgb(120, 84, 60)
		-- (19/11/2026) v5: el marco de nogal y latón y el fondo (madera,
		-- fieltro, pergamino) alrededor; las fichas, como imágenes, en una
		-- capa encima de todas las casillas
		board.BackgroundTransparency = 1
		V5.marco(v5, board, data.game)
		local capa = Instance.new("Frame")
		capa.Name = "Fichas"
		capa.BackgroundTransparency = 1
		capa.Size = UDim2.fromScale(1, 1)
		capa.ZIndex = 8
		capa.Parent = board
		for sr = 1, g.rows do
			for sc = 1, g.cols do
				local r, c = screenToBoard(data, sr, sc, g.rows, g.cols)
				local b = Instance.new("TextButton")
				b.Name = "Cell"
				b.AutoButtonColor = false
				b.Text = ""
				b.BorderSizePixel = 0
				-- (el Hex: cada fila de la pantalla, media casilla más a la derecha)
				local dx = hexCols > 0 and (g.rows - sr) * size / 2 or 0
				b.Position = UDim2.new(0, 4 + (sc - 1) * size + dx, 0, 4 + (sr - 1) * size)
				b.Size = UDim2.new(0, size, 0, size)
				b.Parent = board
				local sitio = Instance.new("Frame")
				sitio.BackgroundTransparency = 1
				sitio.Position, sitio.Size = b.Position, b.Size
				sitio.Parent = capa
				local spr = Instance.new("ImageLabel")
				spr.Name = "Sprite"
				spr.BackgroundTransparency = 1
				spr.AnchorPoint = Vector2.new(0.5, 0.5)
				spr.Position = UDim2.fromScale(0.5, 0.5)
				spr.ScaleType = Enum.ScaleType.Fit
				spr.Visible = false
				spr.ZIndex = 2
				spr.Parent = sitio
				-- (19/11/2026) marcas-v5: la última jugada (escuadras de latón; un
				-- aro en el go, el cinco en línea y el Hex) y el brillo de la
				-- ficha elegida, debajo de la ficha
				local enCruces = jd and (jd.hex or (jd.tablero.lineas and not jd.tablero.diagonales and not jd.valida))
				local ultima = V5.marca(sitio, enCruces and "ultimo_movimiento_aro" or "ultimo_movimiento_esquinas", enCruces and 1.15 or 1, 1)
				local brillo = V5.marca(sitio, "seleccion_brillo", 1.45, 1)
				if jd then
					local kind = J.casilla(data.game, r, c)
					if not kind then
						b.BackgroundTransparency = 1
						b.Active = false
					else
						local tb = jd.tablero
						b.BackgroundColor3 = kind == "b" and c3(tb.b, c3(tb.a)) or kind == "e" and c3(tb.e, rgb(168, 128, 60)) or c3(tb.a)
						local stroke = Instance.new("UIStroke")
						stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
						stroke.Color = c3(tb.fondo, rgb(92, 66, 46))
						stroke.Thickness = 1
						stroke.Parent = b
						if jd.hex or jd.ficha == "semillas" then
							local rc = Instance.new("UICorner")
							rc.CornerRadius = UDim.new(jd.hex and 0.35 or 0.5, 0)
							rc.Parent = b
						end
						-- (18/11/2026) el Hex: los bordes de cada uno, de su color
						-- (rojas arriba y abajo, azules a los lados)
						if jd.hex then
							local function banda(pos, tam, col)
								local f = Instance.new("Frame")
								f.Name = "Borde"
								f.BackgroundColor3 = col
								f.BorderSizePixel = 0
								f.Position = pos
								f.Size = tam
								f.ZIndex = 0
								local fc = Instance.new("UICorner")
								fc.CornerRadius = UDim.new(1, 0)
								fc.Parent = f
								f.Parent = b
							end
							local rojo, azul = c3(jd.colores[1]), c3(jd.colores[2])
							if sr == 1 then
								banda(UDim2.new(0.12, 0, -0.16, 0), UDim2.new(0.76, 0, 0.12, 0), rojo)
							end
							if sr == g.rows then
								banda(UDim2.new(0.12, 0, 1.04, 0), UDim2.new(0.76, 0, 0.12, 0), rojo)
							end
							if sc == 1 then
								banda(UDim2.new(-0.16, 0, 0.12, 0), UDim2.new(0.12, 0, 0.76, 0), azul)
							end
							if sc == g.cols then
								banda(UDim2.new(1.04, 0, 0.12, 0), UDim2.new(0.12, 0, 0.76, 0), azul)
							end
						end
						-- (18/11/2026) tres en raya gigante: un velo por tablero
						-- pequeño (se enciende cuando alguien lo gana)
						if tb.separa and (sr - 1) % tb.separa == 0 and (sc - 1) % tb.separa == 0 then
							local n = tb.separa
							local s = math.floor((r - 1) / n) * n + math.floor((c - 1) / n) + 1
							local v = Instance.new("Frame")
							v.Name = "Ganado" .. s
							v.BorderSizePixel = 0
							v.BackgroundTransparency = 1
							v.Position = UDim2.new(0, 4 + (sc - 1) * size, 0, 4 + (sr - 1) * size)
							v.Size = UDim2.new(0, size * n, 0, size * n)
							v.ZIndex = 6
							v.Active = false
							local vc = Instance.new("UICorner")
							vc.CornerRadius = UDim.new(0.08, 0)
							vc.Parent = v
							local vg = Instance.new("TextLabel")
							vg.Name = "Marca"
							vg.BackgroundTransparency = 1
							vg.AnchorPoint = Vector2.new(0.5, 0.5)
							vg.Position = UDim2.new(0.5, 0, 0.5, 0)
							vg.Size = UDim2.new(0.86, 0, 0.86, 0)
							vg.FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Heavy)
							vg.TextScaled = true
							vg.Text = ""
							vg.TextStrokeColor3 = rgb(40, 28, 20)
							vg.TextStrokeTransparency = 0.35
							vg.ZIndex = 7
							vg.Parent = v
							v.Parent = board
							ganFrames[s] = v
						end
						-- el tres en raya gigante: los nueve tableros, separados
						if tb.separa and c % tb.separa == 0 and c < g.cols then
							local sep = Instance.new("Frame")
							sep.BackgroundColor3 = rgb(217, 164, 65)
							sep.BorderSizePixel = 0
							sep.AnchorPoint = Vector2.new(0.5, 0)
							sep.Position = UDim2.new(data.you == 2 and 0 or 1, 0, 0, 0)
							sep.Size = UDim2.new(0, 3, 1, 0)
							sep.ZIndex = 4
							sep.Parent = b
						end
						if tb.separa and r % tb.separa == 0 and r < g.rows then
							local sep = Instance.new("Frame")
							sep.BackgroundColor3 = rgb(217, 164, 65)
							sep.BorderSizePixel = 0
							sep.AnchorPoint = Vector2.new(0, 0.5)
							sep.Position = UDim2.new(0, 0, data.you == 2 and 1 or 0, 0)
							sep.Size = UDim2.new(1, 0, 0, 3)
							sep.ZIndex = 4
							sep.Parent = b
						end
					end
				elseif data.game == "tres" then
					b.BackgroundColor3 = rgb(239, 227, 200)
					local stroke = Instance.new("UIStroke")
					stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					stroke.Color = rgb(122, 92, 52)
					stroke.Thickness = 3
					stroke.Parent = b
				elseif data.game == "cuatro" then
					b.BackgroundTransparency = 1
				elseif data.game == "reversi" then
					b.BackgroundColor3 = rgb(36, 110, 66)
					local stroke = Instance.new("UIStroke")
					stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					stroke.Color = rgb(16, 52, 32)
					stroke.Thickness = 1
					stroke.Parent = b
				else
					b.BackgroundColor3 = (r + c) % 2 == 0 and rgb(120, 84, 60) or rgb(246, 232, 204)
				end
				-- (19/11/2026) v5: las casillas dejan ver la madera o el fieltro
				-- de debajo; el go y el cinco en línea, con su rejilla de tinta;
				-- el Hex, con casillas de arce; el mancala, con hoyos tallados
				if b.BackgroundTransparency < 1 then
					b.BackgroundTransparency = 0.35
				end
				if jd and J.casilla(data.game, r, c) then
					local tb5 = jd.tablero
					local img5, esc5 = nil, 1
					if tb5.lineas and not tb5.diagonales and not jd.valida then
						img5 = "rejilla_go_madera"
					elseif jd.hex then
						img5, esc5 = "casilla_hex_clara", 1.1
					elseif jd.ficha == "semillas" then
						img5, esc5 = "mancala_hoyo", 1.24
					end
					if img5 and V5.I[img5] then
						b.BackgroundTransparency = 1
						local st = b:FindFirstChildOfClass("UIStroke")
						if st then
							st.Thickness = 0
						end
						local fondo5 = Instance.new("ImageLabel")
						fondo5.Name = "Fondo5"
						fondo5.BackgroundTransparency = 1
						fondo5.Image = V5.I[img5]
						fondo5.ScaleType = img5 == "rejilla_go_madera" and Enum.ScaleType.Stretch or Enum.ScaleType.Fit
						fondo5.AnchorPoint = Vector2.new(0.5, 0.5)
						fondo5.Position = UDim2.fromScale(0.5, 0.5)
						fondo5.Size = UDim2.fromScale(esc5, img5 == "casilla_hex_clara" and 1.25 or esc5)
						fondo5.ZIndex = 0
						fondo5.Parent = b
					end
				end
				-- La ficha: un circulo (o una letra de ajedrez).
				local piece = Instance.new("Frame")
				piece.Name = "Piece"
				piece.AnchorPoint = Vector2.new(0.5, 0.5)
				piece.Position = UDim2.new(0.5, 0, 0.5, 0)
				piece.Size = UDim2.new(0.78, 0, 0.78, 0)
				piece.BorderSizePixel = 0
				piece.Parent = b
				local round = Instance.new("UICorner")
				round.CornerRadius = UDim.new(1, 0)
				round.Parent = piece
				local rim = Instance.new("UIStroke")
				rim.Name = "Rim"
				rim.Thickness = 0
				rim.Parent = piece
				local glyph = Instance.new("TextLabel")
				glyph.Name = "Glyph"
				glyph.BackgroundTransparency = 1
				glyph.AnchorPoint = Vector2.new(0.5, 0.5)
				glyph.Position = UDim2.new(0.5, 0, 0.5, 0)
				glyph.Size = UDim2.new(0.6, 0, 0.6, 0)
				glyph.Font = Enum.Font.GothamBlack
				glyph.TextScaled = true
				glyph.Text = ""
				glyph.ZIndex = 2
				glyph.Parent = b
				local dot = Instance.new("Frame")
				dot.Name = "Dot"
				dot.AnchorPoint = Vector2.new(0.5, 0.5)
				dot.Position = UDim2.new(0.5, 0, 0.5, 0)
				dot.Size = UDim2.new(0.32, 0, 0.32, 0)
				dot.BackgroundColor3 = rgb(120, 230, 150)
				dot.BorderSizePixel = 0
				dot.ZIndex = 3
				dot.Visible = false
				dot.Parent = b
				-- (19/11/2026) marcas-v5: el punto crema con contorno
				dot.BackgroundTransparency = 1
				local punto = Instance.new("ImageLabel")
				punto.Name = "Punto"
				punto.BackgroundTransparency = 1
				punto.Image = V5.I.jugada_legal_punto or ""
				punto.AnchorPoint = Vector2.new(0.5, 0.5)
				punto.Position = UDim2.fromScale(0.5, 0.5)
				punto.Size = UDim2.fromScale(3.1, 3.1)
				punto.ZIndex = 3
				punto.Parent = dot
				local dr = Instance.new("UICorner")
				dr.CornerRadius = UDim.new(1, 0)
				dr.Parent = dot
				local mark = Instance.new("UIStroke")
				mark.Name = "Mark"
				mark.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				mark.Thickness = 0
				mark.Parent = b
				b.MouseButton1Click:Connect(function()
					onCell(r, c)
				end)
				cells[r .. "," .. c] = { button = b, piece = piece, glyph = glyph, dot = dot, mark = mark, r = r, c = c, spr = spr, ultima = ultima, brillo = brillo }
			end
		end
	end

	function paint()
		local data = self.data
		if not data then
			return
		end
		build(data)
		local g = BoardGames.BY_ID[data.game]
		local cellsOf = BoardGames.decode(data.game, data.text)
		local colors = SIDE_COLOR[data.game]
		-- (18/11/2026) tres en raya gigante: X u O grande en cada tablero ganado
		for s, v in pairs(ganFrames) do
			local gnr = data.gan and data.gan[s] or 0
			local marca = v:FindFirstChild("Marca")
			if gnr == 1 or gnr == 2 then
				v.BackgroundColor3 = colors[gnr]
				v.BackgroundTransparency = 0.62
				marca.Text = gnr == 1 and "X" or "O"
				marca.TextColor3 = colors[gnr]:Lerp(Color3.new(1, 1, 1), 0.15)
			elseif gnr == 3 then
				v.BackgroundColor3 = rgb(120, 110, 100)
				v.BackgroundTransparency = 0.6
				marca.Text = ""
			else
				v.BackgroundTransparency = 1
				marca.Text = ""
			end
			-- (19/11/2026) v5: la X o la O grande de latón / crema
			local grande = v:FindFirstChild("Grande")
			if not grande then
				grande = Instance.new("ImageLabel")
				grande.Name = "Grande"
				grande.BackgroundTransparency = 1
				grande.AnchorPoint = Vector2.new(0.5, 0.5)
				grande.Position = UDim2.fromScale(0.5, 0.5)
				grande.Size = UDim2.fromScale(1.7, 1.7)
				grande.ScaleType = Enum.ScaleType.Fit
				grande.ZIndex = 8
				grande.Parent = v
			end
			local gid = gnr == 1 and "marca_x_grande" or gnr == 2 and "marca_o_grande" or nil
			grande.Image = gid and V5.I[gid] or ""
			grande.Visible = gid ~= nil
			if gid then
				marca.Text = ""
			end
			-- (19/11/2026) marcas-v5: el velo del subtablero ganado (tinte oscuro
			-- sobre el pergamino)
			local velo = v:FindFirstChild("Velo")
			if not velo then
				velo = Instance.new("ImageLabel")
				velo.Name = "Velo"
				velo.BackgroundTransparency = 1
				velo.Image = V5.I.subtablero_ganado_oscuro or ""
				velo.ScaleType = Enum.ScaleType.Slice
				velo.SliceCenter = Rect.new(64, 64, 192, 192)
				velo.SliceScale = 0.25
				velo.Size = UDim2.fromScale(1, 1)
				velo.ZIndex = 7
				velo.Parent = v
			end
			velo.Visible = gnr ~= 0
			velo.ImageTransparency = gnr == 3 and 0.4 or 0
			v.BackgroundTransparency = 1
		end
		-- En damas, si hay que seguir comiendo, la ficha ya va elegida.
		if data.chain and data.legal then
			self.selected = { r = data.chain.r, c = data.chain.c }
		end
		local targets = {}
		if self.selected then
			for _, m in ipairs(movesFrom(data, self.selected.r, self.selected.c)) do
				targets[m.tr .. "," .. m.tc] = true
			end
		end
		local playable = {}
		for _, m in ipairs(data.legal or {}) do
			if m.fr then
				playable[m.fr .. "," .. m.fc] = true
			end
		end
		local kingInCheck = nil
		for r = 1, g.rows do
			for c = 1, g.cols do
				local cell = cells[r .. "," .. c]
				local v = cellsOf[r][c]
				cell.glyph.Text = ""
				cell.glyph.TextStrokeTransparency = 1
				cell.piece.Visible = false
				local rim = cell.piece:FindFirstChild("Rim")
				if rim then
					rim.Thickness = 0
				end
				local jd = J.DEFS[data.game]
				if jd then
					-- (18/11/2026) las fichas de los juegos nuevos
					local info = v ~= nil and J.ver(data.game, v) or nil
					cell.dot.Visible = false
					cell.piece.Size = UDim2.new(0.78, 0, 0.78, 0)
					cell.glyph.Size = UDim2.new(0.6, 0, 0.6, 0)
					-- (18/11/2026) los adornos del zorro y del ganso, apagados
					for _, adorno in ipairs(cell.piece:GetChildren()) do
						if adorno:GetAttribute("Adorno") then
							adorno.Visible = false
						end
					end
					local pc = cell.piece:FindFirstChildOfClass("UICorner")
					if pc then
						pc.CornerRadius = UDim.new(1, 0)
					end
					if info then
						local forma = info.forma
						if forma == "marca" then
							cell.glyph.Text = info.lado == 1 and "X" or "O"
							cell.glyph.TextColor3 = colors[info.lado]
							cell.glyph.Size = UDim2.new(0.86, 0, 0.86, 0)
						elseif forma == "zorro" or forma == "ganso" then
							-- (18/11/2026) el zorro con orejas, hocico y nariz; el ganso, con su pico
							cell.piece.Visible = true
							cell.piece.BackgroundColor3 = colors[info.lado] or rgb(200, 200, 200)
							if rim then
								rim.Thickness = 2
								rim.Color = (colors[info.lado] or rgb(200, 200, 200)):Lerp(Color3.new(0, 0, 0), 0.45)
							end
							local function adorno(nombre, pos, tam, col, redondo, giro)
								local a = cell.piece:FindFirstChild(nombre)
								if not a then
									a = Instance.new("Frame")
									a.Name = nombre
									a:SetAttribute("Adorno", true)
									a.AnchorPoint = Vector2.new(0.5, 0.5)
									a.BorderSizePixel = 0
									a.ZIndex = 2
									if redondo then
										local ac = Instance.new("UICorner")
										ac.CornerRadius = UDim.new(1, 0)
										ac.Parent = a
									end
									a.Parent = cell.piece
								end
								a.Position, a.Size, a.BackgroundColor3, a.Rotation = pos, tam, col, giro or 0
								a.Visible = true
							end
							if forma == "zorro" then
								local rojizo = colors[info.lado] or rgb(210, 108, 46)
								adorno("OrejaI", UDim2.new(0.2, 0, 0.1, 0), UDim2.new(0.3, 0, 0.3, 0), rojizo:Lerp(Color3.new(0, 0, 0), 0.2), false, 45)
								adorno("OrejaD", UDim2.new(0.8, 0, 0.1, 0), UDim2.new(0.3, 0, 0.3, 0), rojizo:Lerp(Color3.new(0, 0, 0), 0.2), false, 45)
								adorno("Hocico", UDim2.new(0.5, 0, 0.7, 0), UDim2.new(0.46, 0, 0.36, 0), rgb(244, 236, 222), true)
								adorno("Nariz", UDim2.new(0.5, 0, 0.6, 0), UDim2.new(0.14, 0, 0.12, 0), rgb(40, 30, 26), true)
								adorno("OjoI", UDim2.new(0.34, 0, 0.42, 0), UDim2.new(0.09, 0, 0.09, 0), rgb(40, 30, 26), true)
								adorno("OjoD", UDim2.new(0.66, 0, 0.42, 0), UDim2.new(0.09, 0, 0.09, 0), rgb(40, 30, 26), true)
							else
								adorno("Pico", UDim2.new(0.5, 0, 0.62, 0), UDim2.new(0.22, 0, 0.14, 0), rgb(232, 150, 52), true)
								adorno("OjoI", UDim2.new(0.36, 0, 0.42, 0), UDim2.new(0.08, 0, 0.08, 0), rgb(40, 30, 26), true)
								adorno("OjoD", UDim2.new(0.64, 0, 0.42, 0), UDim2.new(0.08, 0, 0.08, 0), rgb(40, 30, 26), true)
							end
						elseif forma == "semillas" then
							cell.glyph.Text = tostring(info.n or 0)
							cell.glyph.TextColor3 = rgb(239, 227, 200)
							cell.glyph.TextStrokeColor3 = rgb(40, 28, 20)
							cell.glyph.TextStrokeTransparency = 0.2
						elseif forma == "palito" then
							cell.piece.Visible = true
							cell.piece.Size = UDim2.new(0.18, 0, 0.82, 0)
							cell.piece.BackgroundColor3 = rgb(222, 186, 124)
							if pc then
								pc.CornerRadius = UDim.new(0.3, 0)
							end
						elseif info.dos then
							cell.piece.Visible = true
							cell.piece.BackgroundColor3 = colors[1]
							cell.glyph.Text = "2"
							cell.glyph.TextColor3 = rgb(255, 255, 255)
						else
							cell.piece.Visible = true
							cell.piece.BackgroundColor3 = colors[info.lado] or rgb(200, 200, 200)
							if rim and colors[info.lado] then
								rim.Thickness = 2
								rim.Color = colors[info.lado]:Lerp(Color3.new(0, 0, 0), 0.45)
							end
							if info.rey or forma == "rey" then
								cell.glyph.Text = "R"
								cell.glyph.TextColor3 = rgb(255, 214, 90)
								cell.glyph.TextStrokeColor3 = rgb(60, 40, 20)
								cell.glyph.TextStrokeTransparency = 0.3
							end
						end
					end
					-- donde puedes poner, solo en los que lo piden (mancala,
					-- tres en raya gigante): en el go o el hex, todo el tablero
					-- lleno de puntos estorbaba
					if jd.tipo == "poner" and data.legal and jd.puntos then
						for _, m in ipairs(data.legal) do
							if m.r == r and m.c == c then
								-- pequeño y en la esquina: no tapa las semillas ni la marca
								cell.dot.Position = UDim2.new(0.82, 0, 0.18, 0)
								cell.dot.Size = UDim2.new(0.24, 0, 0.24, 0)
								cell.dot.Visible = true
								break
							end
						end
					end
				elseif data.game == "cuatro" then
					cell.piece.Visible = true
					cell.piece.BackgroundColor3 = v and colors[v] or rgb(40, 28, 20)
				elseif data.game == "reversi" then
					if v then
						cell.piece.Visible = true
						cell.piece.BackgroundColor3 = colors[v]
						if rim then
							rim.Thickness = 2
							rim.Color = colors[3 - v]
						end
					end
				elseif data.game == "tres" then
					if v then
						cell.glyph.Text = v == 1 and "X" or "O"
						cell.glyph.TextColor3 = colors[v]
					end
				elseif data.game == "damas" then
					if v then
						cell.piece.Visible = true
						cell.piece.BackgroundColor3 = colors[v.s]
						if v.king then
							-- La dama: una "D" dorada encima.
							cell.glyph.Text = "D"
							cell.glyph.TextColor3 = rgb(255, 214, 90)
							cell.glyph.TextStrokeColor3 = rgb(60, 40, 20)
							cell.glyph.TextStrokeTransparency = 0.3
						end
					end
				else
					if v then
						cell.piece.Visible = true
						cell.piece.BackgroundColor3 = TOKEN[v.s]
						if rim then
							rim.Thickness = 2
							rim.Color = TOKEN_INK[v.s]
						end
						cell.glyph.Text = LETTER[v.p]
						cell.glyph.TextColor3 = TOKEN_INK[v.s]
						if v.p == "K" and data.check and v.s == data.turn then
							kingInCheck = cell
						end
					end
				end
				-- (19/11/2026) v5: la ficha como imagen (fichas-v5 de Grok)
				do
					local info5 = J.DEFS[data.game] and v ~= nil and J.ver(data.game, v) or nil
					local id5 = V5.ficha(data.game, v, info5)
					local img5 = id5 and V5.I[id5]
					if img5 then
						cell.spr.Image = img5
						local a = V5.ANCHO[id5] or 1.2
						cell.spr.Size = UDim2.fromScale(a, a)
						cell.spr.Visible = true
						cell.piece.Visible = false
						cell.glyph.Text = ""
					else
						cell.spr.Visible = false
					end
				end
				if not J.DEFS[data.game] or J.DEFS[data.game].tipo ~= "poner" then
					cell.dot.Visible = targets[r .. "," .. c] == true
				end
				-- en el Reversi, un punto donde puedes poner
				if data.game == "reversi" and data.legal and not v then
					for _, m in ipairs(data.legal) do
						if m.r == r and m.c == c then
							cell.dot.Visible = true
							break
						end
					end
				end
				-- Bordes: la ultima jugada (dorado), la elegida (verde),
				-- las que puedes mover (verde suave), el rey en jaque (rojo).
				local stroke, color = 0, rgb(239, 227, 200)
				local last = data.last
				-- (19/11/2026) marcas-v5: la última jugada con escuadras de latón,
				-- la ficha elegida con su brillo y las que puedes mover, con un
				-- filete crema fino
				cell.ultima.Visible = last ~= nil and ((last.r == r and last.c == c) or (last.fr == r and last.fc == c)) or false
				if playable[r .. "," .. c] then
					stroke, color = 1.5, rgb(239, 227, 200)
				end
				local elegida = (self.selected and self.selected.r == r and self.selected.c == c) and true or false
				cell.brillo.Visible = elegida
				if elegida then
					stroke = 0
				end
				cell.mark.Thickness = stroke
				cell.mark.Color = color
			end
		end
		if kingInCheck then
			kingInCheck.mark.Thickness = 4
			kingInCheck.mark.Color = rgb(255, 70, 70)
		end

		-- En ajedrez, que quiere decir cada letra.
		hint.Text = data.game == "ajedrez" and "R rey · D dama · T torre · A alfil · C caballo · P peón"
			or "Salta para levantarte (a media partida es rendirse)."
		-- (18/11/2026) los juegos nuevos: cómo se juega y lo que llevan
		local jdef = J.DEFS[data.game]
		hint.Size = UDim2.new(1, -32, 0, jdef and 34 or 18)
		hint.TextSize = jdef and 11 or 12
		if jdef then
			hint.Text = (data.info and (tostring(data.info) .. "   ·   ") or "") .. (jdef.ayuda or "")
			local hayPasar, hayDado = false, false
			for _, m in ipairs(data.legal or {}) do
				if m.pasar then
					hayPasar = true
				elseif m.tirar then
					hayDado = true
				end
			end
			passButton.Visible = hayPasar and data.over == nil
			diceButton.Visible = hayDado and data.over == nil
		else
			passButton.Visible, diceButton.Visible = false, false
		end
		local names = data.names or {}
		local you = data.you
		local mine, theirs = SIDE_NAME[data.game][you], SIDE_NAME[data.game][3 - you]
		title.Text = string.upper(BoardGames.BY_ID[data.game].name)
		-- en el Reversi, cuántas lleva cada uno
		if data.game == "reversi" then
			local a, b = BoardGames.reversiCount(cellsOf)
			hint.Text = string.format("Blancas %d · Negras %d   ·   Encierra fichas del otro para voltearlas", a, b)
		end
		who.Text = string.format("Tú (%s)  vs  %s (%s)", mine, names[3 - you] ~= "" and names[3 - you] or "…", theirs)
		-- (19/11/2026) v5: las tarjetas de los dos jugadores y el reloj
		do
			local izq, der = v5.izq, v5.der
			izq.nombre.Text = "Tú"
			der.nombre.Text = data.bot and "Máquina" or (names[3 - you] ~= "" and names[3 - you] or "Esperando…")
			V5.retrato(izq.retrato, Players.LocalPlayer.DisplayName, false)
			if data.bot then
				-- (19/11/2026) el autómata: piensa en su turno, se alegra si gana
				-- y se pone triste si pierde
				local animo = "neutral"
				if data.over then
					animo = data.over.winner == you and "triste" or data.over.winner == 0 and "neutral" or "contento"
				elseif not data.waiting and data.turn ~= you then
					animo = "pensando"
				end
				V5.automata(der.retrato, animo)
			else
				V5.retrato(der.retrato, names[3 - you] or "", false)
			end
			local fi, fd = V5.fichaDeLado(data.game, you), V5.fichaDeLado(data.game, 3 - you)
			izq.ficha.Image = fi and V5.I[fi] or ""
			der.ficha.Image = fd and V5.I[fd] or ""
			local function mayus(s)
				s = tostring(s or "")
				return s:sub(1, 1):upper() .. s:sub(2)
			end
			izq.dato.Text = mayus(mine)
			der.dato.Text = mayus(theirs)
			local jugando = not data.over and not data.waiting
			V5.brillo(izq, jugando and data.turn == you)
			V5.brillo(der, jugando and data.turn ~= you)
			local total = BoardGames.BY_ID[data.game].turnTime or 60
			local quedan = jugando and math.max(0, timeLeft - math.floor(os.clock() - timeLeftAt)) or (data.over and 0 or total)
			V5.reloj(v5, quedan, total)
		end
		botButton.Visible = data.waiting == true or (data.over ~= nil and not data.bot and names[3 - you] == "")
		resignButton.Visible = data.waiting ~= true and data.over == nil
		againButton.Visible = data.over ~= nil and (data.bot or names[3 - you] ~= "")
		if data.waiting then
			status.Text = "Esperando a otro jugador… o juega contra la máquina"
		elseif data.over then
			local w = data.over.winner
			local why = data.over.why and (" · " .. data.over.why) or ""
			status.Text = (w == 0 and "Tablas" or w == you and "¡Ganaste!" or "Perdiste") .. why
		elseif data.turn == you then
			status.Text = (data.check and "¡Jaque! " or "") .. string.format("Tu turno · %d s", math.max(0, timeLeft - math.floor(os.clock() - timeLeftAt)))
		else
			status.Text = (data.check and "¡Jaque! " or "") .. string.format("Turno de %s · %d s", names[3 - you] or "…", math.max(0, timeLeft - math.floor(os.clock() - timeLeftAt)))
		end
	end

	update.OnClientEvent:Connect(function(data)
		if typeof(data) ~= "table" then
			return
		end
		if data.prize ~= nil then
			if data.prize > 0 then
				ctx.celebrate({ icon = "♟️", title = data.label or "¡Victoria!", subtitle = "Club de juegos de mesa", notas = data.prize, tint = "lilac" })
			elseif data.why == "espera" and data.wait then
				ctx.toast(string.format("%s · el próximo premio de la mesa en %d s", data.label or "", math.ceil(data.wait)))
			end
			return
		end
		if data.closed then
			if self.data and self.data.table == data.table then
				self.data = nil
				self.selected = nil
				panel.Visible = false
			end
			return
		end
		if not self.data or self.data.table ~= data.table or self.data.text ~= data.text then
			self.selected = nil
		end
		local otraMesa = not self.data or self.data.table ~= data.table
		local yaAcabo = not otraMesa and self.data.over ~= nil
		local previo = self.data
		self.data = data
		timeLeft, timeLeftAt = data.timeLeft or 0, os.clock()
		panel.Visible = true
		paint()
		-- (19/11/2026) v5: la tarjeta del final (victoria, derrota o empate)
		if data.over and not yaAcabo then
			local w = data.over.winner
			local why = tostring(data.over.why or "")
			finalV5.mostrar(w == 0 and "empate" or w == data.you and "victoria" or "derrota", why:sub(1, 1):upper() .. why:sub(2))
		elseif not data.over then
			finalV5.ocultar()
		end
		-- (19/11/2026) el autómata habla (solo contra la máquina)
		if data.bot then
			if data.over and not yaAcabo then
				local w = data.over.winner
				globoV5.decir("normal", w == data.you and "¡Bien jugado!" or w == 0 and "¡Empate!" or "¡Te gané!", 3)
			elseif not data.over then
				local nueva = otraMesa or previo == nil or previo.over ~= nil or previo.waiting == true
				if nueva then
					globoV5.decir("normal", "¿Jugamos?", 2)
				elseif data.turn == data.you and previo.turn ~= data.you and math.random() < 0.35 then
					globoV5.decir("grito", "¡Tu turno!", 1.6)
				end
				if data.turn ~= data.you then
					globoV5.pensar(true)
				else
					globoV5.pensar(false)
				end
			end
		else
			globoV5.ocultar()
		end
		-- (18/11/2026) la primera vez en cada juego, la hoja de cómo se juega
		if otraMesa then
			hoja.Visible = false
		end
		if not vistos[data.game] and not data.over then
			vistos[data.game] = true
			mostrarComo(data.game)
		end
	end)

	-- El reloj del turno, una vez por segundo.
	task.spawn(function()
		while true do
			task.wait(1)
			if panel.Visible and self.data and not self.data.over and not self.data.waiting then
				paint()
			end
		end
	end)

	-- Si te levantas sin que el servidor avise (por si acaso), se cierra.
	local function watch(character)
		local humanoid = character:WaitForChild("Humanoid", 10)
		if humanoid then
			humanoid:GetPropertyChangedSignal("SeatPart"):Connect(function()
				if not humanoid.SeatPart then
					panel.Visible = false
					self.data = nil
				end
			end)
		end
	end
	local player = Players.LocalPlayer
	if player.Character then
		task.spawn(watch, player.Character)
	end
	player.CharacterAdded:Connect(watch)

	-- (18/11/2026) la estatua del caballo del club gira despacio (solo se ve aquí)
	task.spawn(function()
		local est
		local base
		local buscado = 0
		game:GetService("RunService").RenderStepped:Connect(function()
			if not (est and est.Parent) then
				-- buscarla cuesta: como mucho cada 2 s
				if os.clock() - buscado < 2 then
					return
				end
				buscado = os.clock()
				est = workspace:FindFirstChild("ClubEstatua", true)
				-- girar alrededor del eje del pedestal (el pivote del modelo no sirve)
				local ped = est and est:FindFirstChild("Pedestal")
				if not ped then
					est = nil
					return
				end
				base = CFrame.new(ped.Position)
			end
			local giro = os.clock() * 0.35
			local caballo = {}
			for _, p in ipairs(est:GetChildren()) do
				if p:IsA("BasePart") and p.Name:sub(1, 7) == "Caballo" then
					if not p:GetAttribute("Ofs") then
						p:SetAttribute("Ofs", base:ToObjectSpace(p.CFrame))
					end
					table.insert(caballo, p)
				end
			end
			for _, p in ipairs(caballo) do
				p.CFrame = base * CFrame.Angles(0, giro, 0) * p:GetAttribute("Ofs")
			end
		end)
	end)

	function self.setActive(on)
		if not on then
			panel.Visible = false
		end
	end

	return self
end

return BoardGamesUI
