--[[
	UISkin (14/11/2026) — EL PAQUETE "ui-juego" DEL DUEÑO, en el juego.

	El dueño mandó un sistema de diseño entero (assets/ui-juego/:
	diseno-ui-juego.md, piezas PNG, iconos de línea y maquetas de cada
	pantalla) "para mejorar algunas que tenemos. Adaptarlas lo mejor
	posible". Las piezas están subidas a Roblox (ids abajo y en
	assets/ui-juego/ids_roblox.json). Este módulo las reparte:

	  UISkin.image(parent, pieza, props)  una pieza (con su recorte 9-slice
	      y su sombra, que sobresale `pad` por cada lado, como en UIKit)
	  UISkin.icon(parent, nombre, props)  un icono de línea (se tiñe)
	  UISkin.skinTile(tile, tipo, icono)  viste una pastilla de UI.tile
	      con un botón del paquete: "primario" (oro, UNO por pantalla),
	      "secundario", "fantasma" o "destructivo"
	  UISkin.frame(target, pieza)         pone una pieza DETRÁS de un panel
	      que ya existe (le sigue el tamaño y la posición)

	Reglas del paquete (diseno-ui-juego.md): fondo cálido oscuro, un solo
	botón primario dorado por pantalla, el filete dorado solo en el panel
	principal, textos en crema, títulos en Fredoka.

	Las piezas están dibujadas para una pantalla de 1920x1080 a tamaño
	real; los menús del juego van a la mitad (K), así que los recortes y
	las sombras se escalan con K.
]]

local UISkin = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

-- La escala de las piezas en el juego (los menús van a la mitad de la maqueta).
UISkin.K = 0.5

UISkin.C = {
	fondo = rgb(20, 14, 10),
	superficie1 = rgb(42, 29, 21),
	superficie2 = rgb(54, 38, 28),
	superficie3 = rgb(70, 50, 42),
	linea = rgb(90, 68, 52),
	texto1 = rgb(244, 230, 204),
	texto2 = rgb(196, 174, 144),
	texto3 = rgb(140, 120, 100),
	oro = rgb(226, 176, 74),
	oroOscuro = rgb(168, 122, 34),
	verde = rgb(94, 154, 75),
	rojo = rgb(208, 87, 74),
	tinta = rgb(42, 29, 21), -- el texto sobre el oro
}

UISkin.TITLE = Font.fromEnum(Enum.Font.FredokaOne)
UISkin.BODY = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Medium)
UISkin.BODY_BOLD = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold)

local IDS = {
	fondo_menu = 80839264267544, panel_principal = 112475779784569, hud_panel = 95095058537940,
	hud_pildora = 96256159852649, tarjeta = 124794300233922, tarjeta_seleccionada = 74192380146725,
	tarjeta_punteada = 108333507017033, tarjeta_dato = 129231812687974, pozo = 109882776129655,
	fila_lista = 102959226598100, fila_lista_presionado = 136934829659993, menu_flotante = 77424441666084,
	separador = 89270119389232,
	barra_pestanas = 122360468510401, pestana_seleccionada = 137634049903124,
	pestana_presionada = 78508211873514, indicador_pestana = 79331050028129,
	boton_primario = 72141102415935, boton_primario_presionado = 140001397593988,
	boton_secundario = 131117161801644, boton_secundario_presionado = 135375182461263,
	boton_primario_desactivado = 131919067506165, boton_secundario_desactivado = 131919067506165,
	boton_destructivo_desactivado = 131919067506165,
	boton_destructivo = 132839138157440, boton_destructivo_presionado = 135443693430693,
	boton_fantasma = 132766381718867, boton_fantasma_presionado = 135943147918043,
	boton_fantasma_desactivado = 79929782912145,
	boton_icono = 123569068083483, boton_icono_presionado = 89039517977302,
	boton_circular = 122832323751877, boton_circular_presionado = 140287190333641,
	avatar_aro = 78798369453122, avatar_vacio = 96736970922088,
	campo_texto = 104283394608368, campo_texto_enfocado = 72731447773518,
	chip_neutro = 87388113624825, chip_exito = 117347193672088, chip_oro = 112548800109706,
	chip_oro_lleno = 114433661132120,
	insignia_rango_1 = 74149455124328, insignia_rango_2 = 122879642077763,
	insignia_rango_3 = 90079930042745, insignia_rango_n = 127132198605159,
	marco_icono = 129177339400408, slot_robux = 138002786964890,
	progreso_pista = 116445439196432, progreso_relleno = 72969694219235,
	progreso_relleno_verde = 106308963690984, slider_pista = 118229477552290,
	slider_relleno = 130262595904877, slider_perilla = 118139882292476,
	toggle_pista_off = 110194786878673, toggle_pista_on = 93295595135966, toggle_perilla = 71423534772247,
}

local ICONS = {
	niveles = 101970245939732, comunidad = 84107646743552, records = 76721156731195, perfil = 124069723082274,
	editor = 109982227610361, casa = 122309294666087, jugar = 135071399442795, tienda = 122834200608651,
	premium = 104301418175989, logros = 86881801891371, creador = 79074317044353, revisar = 107097322306496,
	mapear = 84770117415686, dueno = 136486169621991,
	chevron_izq = 76002581126623, chevron_der = 94720861200664, chevron_arriba = 73947837704203,
	chevron_abajo = 100109264419402, cerrar = 103834479509756, check = 97546982362791, mas = 107077391655052,
	mas_opciones = 72301570981117, buscar = 81372614923875, copiar = 85428740274196, codigo = 72014781505492,
	papelera = 86231944395256, candado = 123605173738437, info = 105718197852647,
	guia = 107237541592995, linea = 83850559495857, estrella = 133442851522253, estrella_vacia = 91887482657084,
	diamante = 93630528077282, corona = 124004592137535, nota = 110211231927469, corazon = 81626779000138,
	cofre = 137839093912551, fama = 121858919525306, partidas = 130431118197182, caida = 92505513146375,
	fuego = 95275509898977, rayo = 119390407405502, reloj = 71921642720599, regalo = 90722508629825,
	bandera = 112068140723309, proximamente = 134978401504145, persona_sola = 108770423539305,
	musica = 98595573265288, volumen = 102141829603824, gafas = 86395775314097, neon = 74042252253727,
	acero = 109854214792799, etiqueta = 123105598831537,
}

--[[
	Cómo se estira cada pieza: el recorte (sobre el PNG subido), la sombra
	que sobresale (pad, en px de la maqueta) y `k`, cuánto se encogió el PNG
	al subirlo (máx. 1024 px de ancho): panel_principal y fila_lista.
]]
local PIECES = {
	panel_principal = { slice = Rect.new(41, 41, 983, 487), pad = 24, k = 0.6882 },
	hud_panel = { slice = Rect.new(42, 42, 438, 630), pad = 16 },
	hud_pildora = { slice = Rect.new(54, 51, 298, 53), pad = 16 },
	tarjeta = { slice = Rect.new(22, 22, 386, 226), pad = 4 },
	tarjeta_seleccionada = { slice = Rect.new(22, 22, 386, 226), pad = 4 },
	tarjeta_punteada = { slice = Rect.new(22, 22, 386, 226), pad = 4 },
	pozo = { slice = Rect.new(22, 22, 386, 226), pad = 4 },
	tarjeta_dato = { slice = Rect.new(22, 22, 282, 98), pad = 4 },
	fila_lista = { slice = Rect.new(16, 16, 1007, 67), pad = 4, k = 0.7485 },
	fila_lista_presionado = { slice = Rect.new(16, 16, 1007, 67), pad = 4, k = 0.7485 },
	menu_flotante = { slice = Rect.new(34, 34, 358, 278), pad = 16 },
	barra_pestanas = { slice = Rect.new(50, 50, 942, 110), pad = 16 },
	pestana_seleccionada = { slice = Rect.new(30, 30, 154, 82), pad = 4 },
	pestana_presionada = { slice = Rect.new(30, 30, 154, 82), pad = 4 },
	indicador_pestana = { slice = Rect.new(5, 2, 43, 4), pad = 0 },
	campo_texto = { slice = Rect.new(22, 22, 626, 74), pad = 4 },
	campo_texto_enfocado = { slice = Rect.new(22, 22, 626, 74), pad = 4 },
	chip_neutro = { slice = Rect.new(24, 21, 100, 23), pad = 2 },
	chip_exito = { slice = Rect.new(24, 21, 100, 23), pad = 2 },
	chip_oro = { slice = Rect.new(24, 21, 100, 23), pad = 2 },
	chip_oro_lleno = { slice = Rect.new(24, 21, 100, 23), pad = 2 },
	marco_icono = { slice = Rect.new(24, 24, 68, 68), pad = 2 },
	progreso_pista = { slice = Rect.new(10, 7, 390, 9), pad = 0 },
	progreso_relleno = { slice = Rect.new(10, 7, 390, 9), pad = 0 },
	progreso_relleno_verde = { slice = Rect.new(10, 7, 390, 9), pad = 0 },
	slider_pista = { slice = Rect.new(10, 7, 390, 9), pad = 0 },
	slider_relleno = { slice = Rect.new(10, 7, 390, 9), pad = 0 },
	toggle_pista_off = { slice = Rect.new(34, 31, 70, 33), pad = 4 },
	toggle_pista_on = { slice = Rect.new(34, 31, 70, 33), pad = 4 },
}
for _, kind in ipairs({ "primario", "secundario", "destructivo" }) do
	for _, suffix in ipairs({ "", "_presionado", "_desactivado" }) do
		PIECES["boton_" .. kind .. suffix] = { slice = Rect.new(44, 44, 388, 100), pad = 16 }
	end
end
for _, suffix in ipairs({ "", "_presionado", "_desactivado" }) do
	PIECES["boton_fantasma" .. suffix] = { slice = Rect.new(38, 38, 394, 106), pad = 16 }
end
for _, suffix in ipairs({ "", "_presionado" }) do
	PIECES["boton_icono" .. suffix] = { slice = Rect.new(42, 42, 118, 118), pad = 16 }
	PIECES["boton_circular" .. suffix] = { slice = Rect.new(47, 47, 49, 49), pad = 16 }
end
for _, n in ipairs({ "1", "2", "3", "n" }) do
	PIECES["insignia_rango_" .. n] = { slice = Rect.new(22, 22, 58, 58), pad = 4 }
end

function UISkin.id(name)
	local n = IDS[name]
	return n and ("rbxassetid://" .. n) or ""
end

function UISkin.iconId(name)
	local n = ICONS[name]
	return n and ("rbxassetid://" .. n) or ""
end

function UISkin.has(name)
	return IDS[name] ~= nil
end

-- La sombra que sobresale de una pieza, en px de pantalla.
function UISkin.pad(name, scale)
	local info = PIECES[name]
	return info and math.floor(info.pad * (scale or UISkin.K) + 0.5) or 0
end

-- Pone la imagen y el recorte de una pieza en una ImageLabel ya hecha.
function UISkin.apply(img, name, scale)
	local info = PIECES[name]
	img.Image = UISkin.id(name)
	img.BackgroundTransparency = 1
	if info then
		img.ScaleType = Enum.ScaleType.Slice
		img.SliceCenter = info.slice
		img.SliceScale = (scale or UISkin.K) / (info.k or 1)
	elseif name == "fondo_menu" then
		img.ScaleType = Enum.ScaleType.Crop
	else
		img.ScaleType = Enum.ScaleType.Fit
	end
end

--[[
	Una pieza que cubre a su padre entero, con su sombra por fuera.
	props: name, z, scale, color (ImageColor3), transparency, inset (px
	hacia dentro, además de la sombra).
]]
function UISkin.image(parent, name, props)
	props = props or {}
	local img = Instance.new("ImageLabel")
	img.Name = props.name or name
	img.BorderSizePixel = 0
	UISkin.apply(img, name, props.scale)
	local pad = (props.fill == false) and 0 or UISkin.pad(name, props.scale)
	local inset = props.inset or 0
	img.Position = UDim2.new(0, -pad + inset, 0, -pad + inset)
	img.Size = UDim2.new(1, 2 * (pad - inset), 1, 2 * (pad - inset))
	img.ZIndex = props.z or 0
	if props.color then
		img.ImageColor3 = props.color
	end
	if props.transparency then
		img.ImageTransparency = props.transparency
	end
	img.Parent = parent
	return img
end

-- Un icono de línea del paquete. props: size, position, anchor, color, z.
function UISkin.icon(parent, name, props)
	props = props or {}
	local i = Instance.new("ImageLabel")
	i.Name = props.name or ("ic_" .. name)
	i.BackgroundTransparency = 1
	i.Image = UISkin.iconId(name)
	i.ImageColor3 = props.color or UISkin.C.texto1
	i.ScaleType = Enum.ScaleType.Fit
	local s = props.size or 22
	i.Size = typeof(s) == "UDim2" and s or UDim2.fromOffset(s, s)
	i.Position = props.position or UDim2.fromScale(0.5, 0.5)
	i.AnchorPoint = props.anchor or Vector2.new(0.5, 0.5)
	i.ZIndex = props.z or 2
	i.Parent = parent
	return i
end

local INK = {
	primario = UISkin.C.tinta,
	secundario = UISkin.C.texto1,
	fantasma = UISkin.C.texto1,
	destructivo = UISkin.C.texto1,
}

--[[
	Viste una pastilla de UI.tile con un botón del paquete. Se queda con su
	tamaño, su texto y lo que hace al pulsar; cambia el dibujo (y al
	apretar pasa a la pieza "presionado"). `icon` es un icono del paquete
	(sustituye al emoji). Devuelve la pastilla.
]]
function UISkin.skinTile(tile, kind, icon)
	kind = kind or "secundario"
	local face = tile:FindFirstChild("Face")
	if not face then
		return tile
	end
	tile.BackgroundTransparency = 1
	face.BackgroundTransparency = 1
	face.Size = UDim2.fromScale(1, 1)
	for _, c in ipairs(face:GetChildren()) do
		if c:IsA("UIGradient") or c:IsA("UIStroke") or c.Name == "Gloss" or c.Name == "Shine" then
			c:Destroy()
		end
	end
	local old = face:FindFirstChild("Skin")
	if old then
		old:Destroy()
	end
	-- la pieza, del grueso que pide la altura del botón
	local th = tile.Size.Y.Offset > 0 and tile.Size.Y.Offset or tile.AbsoluteSize.Y
	local scale = math.clamp((th > 0 and th or 56) / 112, 0.25, UISkin.K)
	local skin = UISkin.image(face, "boton_" .. kind, { name = "Skin", z = 0, scale = scale })
	tile:SetAttribute("SkinKind", kind)
	local ink = INK[kind] or UISkin.C.texto1
	local label = face:FindFirstChild("Label")
	if label then
		label.FontFace = UISkin.TITLE
		label.TextColor3 = ink
		label.ZIndex = 2
	end
	local emoji = face:FindFirstChild("Icon")
	if icon then
		if emoji then
			emoji.Visible = false
			emoji.Name = "OldIcon"
		end
		-- del alto de diseño (el de pantalla ya va encogido por UI.fit)
		local h = tile.Size.Y.Offset > 0 and tile.Size.Y.Offset or tile.AbsoluteSize.Y
		local size = math.clamp(math.floor(h * 0.4), 14, 32)
		if label then
			-- el icono junto al texto, los dos centrados (una fila que se
			-- centra sola: vale también dentro de un UIScale)
			local row = Instance.new("Frame")
			row.Name = "Row"
			row.BackgroundTransparency = 1
			row.Size = UDim2.fromScale(1, 1)
			row.ZIndex = 2
			row.Parent = face
			local list = Instance.new("UIListLayout")
			list.FillDirection = Enum.FillDirection.Horizontal
			list.HorizontalAlignment = Enum.HorizontalAlignment.Center
			list.VerticalAlignment = Enum.VerticalAlignment.Center
			list.SortOrder = Enum.SortOrder.LayoutOrder
			list.Padding = UDim.new(0, math.floor(size * 0.4))
			list.Parent = row
			local img = UISkin.icon(row, icon, { name = "IconImg", size = size, color = ink, z = 2 })
			img.LayoutOrder = 1
			label.Parent = row
			label.LayoutOrder = 2
			label.AutomaticSize = Enum.AutomaticSize.X
			label.Size = UDim2.new(0, 0, 1, 0)
			label.Position = UDim2.new()
			label.AnchorPoint = Vector2.new()
			label.TextXAlignment = Enum.TextXAlignment.Center
		else
			UISkin.icon(face, icon, { name = "IconImg", size = size, color = ink, z = 2 })
		end
	elseif emoji then
		emoji.TextColor3 = ink
		emoji.ZIndex = 2
	end
	-- el aro de "tócame" (UI.pulse), en oro
	local pulse = tile:FindFirstChild("Pulse")
	local ring = pulse and pulse:FindFirstChildOfClass("UIStroke")
	if ring then
		ring.Color = UISkin.C.oro
	end
	local base = "boton_" .. kind
	tile.MouseButton1Down:Connect(function()
		if UISkin.has(base .. "_presionado") then
			skin.Image = UISkin.id(base .. "_presionado")
		end
	end)
	local function up()
		skin.Image = UISkin.id(base)
	end
	tile.MouseButton1Up:Connect(up)
	tile.MouseLeave:Connect(up)
	return tile
end

--[[
	Viste una pestaña de una barra lateral (una pastilla de UI.tile en fila,
	icono y nombre): sin fondo; la elegida, en la pieza clara de pestaña
	con el texto y el icono en oro (como la barra del menú). Quien la usa
	sigue llamando a UI.retint: el color "walnut"/"cloud" es "no elegida".
]]
function UISkin.railTab(tile, icon)
	local face = tile:FindFirstChild("Face")
	if not face or tile:GetAttribute("SkinKind") then
		return tile
	end
	tile:SetAttribute("SkinKind", "pestana")
	tile.BackgroundTransparency = 1
	face.BackgroundTransparency = 1
	face.Size = UDim2.fromScale(1, 1)
	for _, c in ipairs(face:GetChildren()) do
		if c:IsA("UIGradient") or c:IsA("UIStroke") or c.Name == "Gloss" or c.Name == "Shine" then
			c:Destroy()
		end
	end
	local sel = UISkin.image(face, "pestana_seleccionada", { name = "Selected", z = 0 })
	sel.Visible = false
	local emoji = face:FindFirstChild("Icon")
	if emoji then
		emoji.Visible = false
		emoji.Name = "OldIcon"
	end
	local h = tile.Size.Y.Offset > 0 and tile.Size.Y.Offset or 56
	local img = UISkin.icon(face, icon, {
		name = "IconImg", size = math.floor(h * 0.36), position = UDim2.new(0, 18, 0.5, 0), anchor = Vector2.new(0, 0.5), z = 2,
	})
	local label = face:FindFirstChild("Label")
	if label then
		label.FontFace = UISkin.TITLE
		label.ZIndex = 2
	end
	local function paint()
		local on = tile:GetAttribute("SkinOn") == true
		sel.Visible = on
		local color = on and UISkin.C.oro or UISkin.C.texto2
		img.ImageColor3 = color
		if label then
			label.TextColor3 = color
		end
	end
	tile:GetAttributeChangedSignal("SkinOn"):Connect(paint)
	paint()
	return tile
end

--[[
	Viste una pastilla CUADRADA de UI.tile (dibujo arriba, nombre abajo,
	como las del lobby) con el botón de icono del paquete: oscuro, el icono
	de línea y el nombre en crema. `color` tiñe el icono (oro en Premium).
]]
function UISkin.iconTile(tile, icon, color)
	local face = tile:FindFirstChild("Face")
	if not face or tile:GetAttribute("SkinKind") then
		return tile
	end
	tile:SetAttribute("SkinKind", "icono")
	tile.BackgroundTransparency = 1
	face.BackgroundTransparency = 1
	face.Size = UDim2.fromScale(1, 1)
	for _, c in ipairs(face:GetChildren()) do
		if c:IsA("UIGradient") or c:IsA("UIStroke") or c.Name == "Gloss" or c.Name == "Shine" then
			c:Destroy()
		end
	end
	local skin = UISkin.image(face, "boton_icono", { name = "Skin", z = 0 })
	local emoji = face:FindFirstChild("Icon")
	if emoji then
		emoji.Visible = false
		emoji.Name = "OldIcon"
	end
	UISkin.icon(face, icon, {
		name = "IconImg", size = UDim2.fromScale(0.38, 0.38), position = UDim2.fromScale(0.5, 0.4),
		color = color or UISkin.C.texto1, z = 2,
	}).SizeConstraint = Enum.SizeConstraint.RelativeYY
	local label = face:FindFirstChild("Label")
	if label then
		label.FontFace = UISkin.TITLE
		label.TextColor3 = UISkin.C.texto1
		label.ZIndex = 2
	end
	tile.MouseButton1Down:Connect(function()
		skin.Image = UISkin.id("boton_icono_presionado")
	end)
	local function up()
		skin.Image = UISkin.id("boton_icono")
	end
	tile.MouseButton1Up:Connect(up)
	tile.MouseLeave:Connect(up)
	return tile
end

--[[
	Viste un botón de UI.button (un TextButton con su texto) con una pieza
	del paquete. El texto pasa a una etiqueta encima de la pieza (si no, la
	pieza lo taparía) y sigue al del botón. El tamaño de la pieza se ajusta
	a la altura del botón (los pequeños de las fichas llevan la pieza más
	fina). `UI` es el módulo UI (para que el tema no le vuelva a poner fondo).
]]
function UISkin.skinButton(UI, b, kind)
	if b:GetAttribute("SkinKind") or b:FindFirstChild("Face") then
		return b
	end
	kind = kind or "secundario"
	b:SetAttribute("SkinKind", kind)
	local h = b.Size.Y.Offset > 0 and b.Size.Y.Offset or b.AbsoluteSize.Y
	local scale = math.clamp((h > 0 and h or 44) / 112, 0.25, UISkin.K)
	local base = "boton_" .. kind
	local skin = UISkin.image(b, base, { name = "Skin", z = b.ZIndex, scale = scale })
	local label = Instance.new("TextLabel")
	label.Name = "SkinLabel"
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(1, -8, 1, 0)
	label.Position = UDim2.fromOffset(4, 0)
	label.FontFace = UISkin.TITLE
	label.TextSize = b.TextSize
	label.TextColor3 = INK[kind] or UISkin.C.texto1
	label.TextWrapped = b.TextWrapped
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.ZIndex = b.ZIndex + 1
	label.Text = b.Text
	label.Parent = b
	b:GetPropertyChangedSignal("Text"):Connect(function()
		label.Text = b.Text
	end)
	local stroke = b:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke.Enabled = false
	end
	if UI then
		UI.bind(b, function()
			b.BackgroundTransparency = 1
			b.TextTransparency = 1
		end)
	else
		b.BackgroundTransparency = 1
		b.TextTransparency = 1
	end
	b.MouseButton1Down:Connect(function()
		if UISkin.has(base .. "_presionado") then
			skin.Image = UISkin.id(base .. "_presionado")
		end
	end)
	local function up()
		skin.Image = UISkin.id(base)
	end
	b.MouseButton1Up:Connect(up)
	b.MouseLeave:Connect(up)
	return b
end

--[[
	Viste todos los botones de UI.button que haya (y que vayan llegando)
	dentro de `root`. `kindFor(botón)` dice qué pieza lleva cada uno
	(secundario si no dice nada).
]]
function UISkin.dressButtons(UI, root, kindFor)
	local function try(d)
		if d:IsA("TextButton") and not d:GetAttribute("SkinKind") and not d:FindFirstChild("Face") then
			local kind = kindFor and kindFor(d) or "secundario"
			if kind ~= "skip" then
				UISkin.skinButton(UI, d, kind)
			end
		end
	end
	for _, d in ipairs(root:GetDescendants()) do
		try(d)
	end
	root.DescendantAdded:Connect(function(d)
		if d:IsA("TextButton") then
			task.defer(try, d)
		end
	end)
end

--[[
	Pone una pieza DETRÁS de un panel que ya existe (p. ej. una lista que
	se desplaza, donde no se puede meter dentro): va en el mismo padre y le
	sigue la posición y el tamaño. `margin` agranda el marco por fuera.
]]
function UISkin.frame(target, name, props)
	props = props or {}
	local parent = target.Parent
	local img = Instance.new("ImageLabel")
	img.Name = props.name or ("Skin_" .. target.Name)
	UISkin.apply(img, name, props.scale)
	img.ZIndex = props.z or math.max(0, target.ZIndex - 1)
	img.Active = false
	local pad = UISkin.pad(name, props.scale) + (props.margin or 0)
	local function sync()
		if not img.Parent or not target.Parent then
			return
		end
		local p = img.Parent :: GuiObject
		local base = p.AbsolutePosition
		if p:IsA("ScrollingFrame") then
			base -= p.CanvasPosition
		end
		local at = target.AbsolutePosition - base
		img.Position = UDim2.fromOffset(at.X - pad, at.Y - pad)
		img.Size = UDim2.fromOffset(target.AbsoluteSize.X + 2 * pad, target.AbsoluteSize.Y + 2 * pad)
		img.Visible = target.Visible
		-- si el panel va encogido (UI.fit), el borde de la pieza también
		if props.follow and target.Size.Y.Offset > 0 then
			local info = PIECES[name]
			local ratio = target.AbsoluteSize.Y / target.Size.Y.Offset
			img.SliceScale = (props.scale or UISkin.K) / (info and info.k or 1) * ratio
		end
	end
	img.Parent = parent
	target:GetPropertyChangedSignal("AbsolutePosition"):Connect(sync)
	target:GetPropertyChangedSignal("AbsoluteSize"):Connect(sync)
	target:GetPropertyChangedSignal("Visible"):Connect(sync)
	if parent:IsA("GuiObject") then
		parent:GetPropertyChangedSignal("AbsolutePosition"):Connect(sync)
	end
	task.defer(sync)
	return img
end

return UISkin
