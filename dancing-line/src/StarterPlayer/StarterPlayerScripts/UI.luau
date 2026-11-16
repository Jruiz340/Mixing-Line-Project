--[[
	UI
	El vocabulario visual del juego, en un solo lugar: fuentes, colores,
	esquinas, bordes y los tres o cuatro tipos de elemento que se repiten.

	Existe para que el menu, el HUD y el editor se vean como el mismo juego
	sin copiar veinte lineas de propiedades cada vez, y para que cambiar la
	fuente o el radio de esquina sea tocar un numero.
]]

local TweenService = game:GetService("TweenService")

local UI = {}

-- Los iconos propios (ReplicatedStorage/DancingLine/Icons): el emoji de una
-- pastilla se cambia por su dibujo. Se busca al usarlo, por si no está.
local iconsModule: any = nil
function UI.icons()
	if iconsModule == nil then
		local folder = game:GetService("ReplicatedStorage"):FindFirstChild("DancingLine")
		local m = folder and folder:FindFirstChild("Icons")
		iconsModule = m and require(m) or false
	end
	return iconsModule
end

-- Titulos en Gotham Black (03/11/2026: la Fredoka redondeada se veia
-- infantil); Gotham para leer.
UI.font = {
	display = Enum.Font.GothamBlack,
	bold = Enum.Font.GothamBold,
	body = Enum.Font.GothamMedium,
}

--[[
	La paleta ACTUAL. No es fija: sale del tema del nivel elegido (ver
	UI.setTheme), asi que un panel sobre el prado es verde palido y sobre la
	cueva es violeta oscuro, en vez de un negro que no pertenece a ningun
	sitio. La tabla se muta en el lugar: lo que lea UI.color.x al crearse
	un elemento tiene el color de ese momento, y lo que quiera seguir el
	tema se registra con UI.bind.
]]
UI.color = {
	bg = Color3.fromRGB(12, 12, 28),
	ink = Color3.fromRGB(255, 255, 255),
	inkSoft = Color3.fromRGB(214, 220, 236),
	inkDim = Color3.fromRGB(150, 158, 184),
	panel = Color3.fromRGB(30, 30, 50),
	panelSoft = Color3.fromRGB(44, 44, 68),
	panelHover = Color3.fromRGB(62, 62, 92),
	accent = Color3.fromRGB(255, 74, 120),
	accentInk = Color3.fromRGB(255, 255, 255),
	accentHover = Color3.fromRGB(255, 110, 150),
	success = Color3.fromRGB(120, 235, 160),
	danger = Color3.fromRGB(255, 96, 110),
}

UI.radius = 16

local function luminance(color)
	return 0.2126 * color.R + 0.7152 * color.G + 0.0722 * color.B
end

-- Tinta que se lee sobre un fondo dado: oscura sobre claro, clara sobre
-- oscuro. El inicio cambia de fondo con cada tema, asi que esto decide el
-- color de todo el texto que esta directamente sobre el.
function UI.inkFor(background)
	if luminance(background) > 0.55 then
		return Color3.fromRGB(28, 30, 48), Color3.fromRGB(70, 74, 100)
	end
	return Color3.fromRGB(255, 255, 255), Color3.fromRGB(214, 220, 236)
end

--[[
	La paleta que le corresponde a un tema. La regla: todo sale del color
	de fondo (fog) y del color de la linea (trail). Sobre un fondo claro los
	paneles son el fondo aclarado hacia blanco, como vidrio esmerilado;
	sobre uno oscuro son el fondo apenas mas claro. El acento es la linea:
	el unico color que grita, y grita lo mismo en el juego que en el menu.
]]
-- Modo oscuro (ajuste del jugador): el fondo del tema se hunde hacia la
-- noche y, como todo sale de el, paneles y tinta lo siguen solos.
UI.dark = false
UI.NIGHT = Color3.fromRGB(23, 22, 43)

function UI.paletteFor(theme)
	--[[
		El gran rediseño (03/11/2026): los menus ya no son vidrio blanco
		sobre los niveles claros ("blanco saturado que no deja ver nada",
		"muy infantil"). Siempre oscuros y calidos, con el tono del mundo, y
		el acento es la linea tal cual (sin aclarar a pastel).
	]]
	--[[
		FASE 9 (13/11/2026): UN SOLO ESTILO, NOGAL Y LATÓN. El dueño, al
		revisar las interfaces con Play: "además de encontrar fallos, es
		rediseñar o mejorar notablemente el arte de cada interfaz"; lo que le
		gusta (Ofertas, Donar, la tarjeta del lobby) es nogal y latón. Los
		menús ya no salen del gris lila del nivel: son nogal de noche con un
		toque (8 %) del color del mundo elegido, tinta crema y el LATÓN de
		acento (lo elegido, la acción principal, los filos).
	]]
	local walnut = Color3.fromRGB(30, 21, 16)
	local bg = walnut:Lerp(theme.fog, UI.dark and 0.04 or 0.08)
	if UI.dark then
		bg = bg:Lerp(Color3.new(0, 0, 0), 0.25)
	end
	local light = false
	local white = Color3.new(1, 1, 1)
	-- (14/11/2026) los tonos del paquete ui-juego del dueño: texto crema
	-- (#F4E6CC / #C4AE90) y el oro (#E2B04A)
	local ink, inkSoft = Color3.fromRGB(244, 230, 204), Color3.fromRGB(196, 174, 144)
	local pastelAccent = Color3.fromRGB(226, 176, 74)
	local accentInk = Color3.fromRGB(36, 24, 10)

	return {
		bg = bg,
		ink = ink,
		inkSoft = inkSoft,
		inkDim = ink:Lerp(bg, light and 0.45 or 0.42),
		-- Los paneles son nogal un poco mas claro (no gris): se aclara hacia
		-- la madera, no hacia el blanco.
		panel = bg:Lerp(Color3.fromRGB(92, 64, 44), 0.42),
		panelSoft = bg:Lerp(Color3.fromRGB(112, 80, 54), 0.5),
		panelHover = bg:Lerp(Color3.fromRGB(140, 100, 66), 0.6),
		-- El acento es la linea, pero en PASTEL: aclarado hacia blanco para
		-- que los menus se vean suaves y alegres, no chillones.
		accent = pastelAccent,
		accentInk = accentInk,
		accentHover = Color3.fromRGB(240, 192, 98),
		-- Sobre claro, verde y rojo profundos; sobre oscuro, luminosos.
		success = light and Color3.fromRGB(30, 140, 78) or Color3.fromRGB(120, 235, 160),
		danger = light and Color3.fromRGB(196, 40, 52) or Color3.fromRGB(255, 96, 110),
	}
end

-- Todo lo que quiera seguir el tema: { [instancia] = function(palette) }.
-- Claves debiles: un elemento destruido se olvida solo.
-- (16/11/2026) tabla NORMAL, no de claves débiles: en Roblox Lua puede soltar la
-- clave de una instancia viva; se limpia al destruirse la instancia.
local bound = {}

function UI.bind(instance, apply)
	if bound[instance] == nil and typeof(instance) == "Instance" then
		instance.Destroying:Connect(function()
			bound[instance] = nil
		end)
	end
	bound[instance] = apply
	apply(UI.color)
end

-- Vuelve a aplicar la paleta a un solo elemento (tras cambiar su estado).
function UI.refresh(instance)
	local apply = bound[instance]
	if apply then
		apply(UI.color)
	end
end

function UI.setActive(button, active)
	button:SetAttribute("Active", active)
	UI.refresh(button)
end

--[[
	LA PIEL DEL EDITOR.

	El juego pinta sus menus con los colores del nivel (`paletteFor`), y
	esta bien: ahi el menu forma parte del sitio. Pero una HERRAMIENTA no
	es un sitio: si sigue al tema, con un nivel claro se vuelve una pared
	de blanco que cansa la vista y se come lo que estas construyendo.

	Asi que el editor tiene piel propia, oscura y neutra, como cualquier
	herramienta seria (y como Geometry Dash): gris azulado profundo, nada
	de blanco grande, y un solo acento vivo para lo que esta elegido. El
	mundo, que es lo que importa, destaca contra ella.
]]
--[[
	La piel del editor (10/10/2026, "dale un mejor color a la interfaz"):
	antes era gris azulado apagado con acento azul. Ahora es noche violeta
	(el cielo de los niveles) con acento turquesa (el de las herramientas
	de Theme Park Tycoon 2): se lee bien, no compite con el rojo de la
	linea ni con el dorado de los diamantes, y lo activo salta a la vista.
]]
--[[
	(12/11/2026) LA PIEL DEL TALLER. El dueño: "haz una mejora gigantesca al
	modo editor, mejora la UI y sus colores y composición, quiero algo
	completo, profesional y agradable de usar". La noche violeta con
	turquesa era de otro juego. Ahora el editor es el TALLER del campamento
	de noche: carbón cálido (nogal casi negro) en tres alturas, letra crema,
	y UN solo acento, el latón (lo elegido, la acción principal, los
	bordes finos); verde para lo bueno y rojo teja para lo malo. Sobrio
	como una herramienta y de la misma familia que el resto del juego.
	Las piezas (panel, botón, caja, sección) se ven más finas con esta piel:
	borde de latón de un pelo, sin rebotes de juguete (ver UI.panel,
	UI.button, UI.textBox y UI.section).
]]
UI.editorPalette = {
	bg = Color3.fromRGB(18, 16, 15),
	ink = Color3.fromRGB(242, 234, 216),
	inkSoft = Color3.fromRGB(206, 194, 174),
	inkDim = Color3.fromRGB(146, 134, 118),
	panel = Color3.fromRGB(33, 29, 27),
	panelSoft = Color3.fromRGB(48, 42, 38),
	panelHover = Color3.fromRGB(66, 58, 51),
	accent = Color3.fromRGB(217, 164, 65),
	accentInk = Color3.fromRGB(36, 24, 10),
	accentHover = Color3.fromRGB(240, 192, 98),
	success = Color3.fromRGB(132, 204, 146),
	danger = Color3.fromRGB(232, 104, 88),
}

local function repaint()
	for instance, apply in pairs(bound) do
		if instance.Parent then
			apply(UI.color)
		end
	end
end

function UI.setTheme(theme)
	UI.lastTheme = theme
	-- Con el editor abierto manda su piel: el tema del nivel cambia el
	-- mundo, no la herramienta.
	if UI.editorSkin then
		return
	end
	local palette = UI.paletteFor(theme)
	for key, value in pairs(palette) do
		UI.color[key] = value
	end
	repaint()
end

-- Enciende la piel del editor (al abrirlo) o la quita (al salir).
function UI.setEditorSkin(on)
	UI.editorSkin = on == true
	local palette = UI.editorSkin and UI.editorPalette
		or (UI.lastTheme and UI.paletteFor(UI.lastTheme))
	if not palette then
		return
	end
	for key, value in pairs(palette) do
		UI.color[key] = value
	end
	repaint()
end

-- Enciende o apaga el modo oscuro y repinta todo con el ultimo tema.
function UI.setDark(on)
	UI.dark = on == true
	if UI.lastTheme then
		UI.setTheme(UI.lastTheme)
	end
end

function UI.corner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or UI.radius)
	c.Parent = parent
	return c
end

-- Sin color fijo, el borde es la tinta del tema muy transparente: un filo
-- que separa el panel del fondo sin dibujar una caja.
function UI.stroke(parent, color, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Thickness = thickness or 1.5
	s.Transparency = transparency or 0.85
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	if color then
		s.Color = color
	else
		UI.bind(s, function(p)
			s.Color = p.ink
		end)
	end
	return s
end

function UI.pad(parent, vertical, horizontal)
	local p = Instance.new("UIPadding")
	p.PaddingTop = UDim.new(0, vertical)
	p.PaddingBottom = UDim.new(0, vertical)
	p.PaddingLeft = UDim.new(0, horizontal or vertical)
	p.PaddingRight = UDim.new(0, horizontal or vertical)
	p.Parent = parent
	return p
end

function UI.list(parent, gap, horizontal)
	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, gap or 8)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical
	-- Una lista vertical que se centra dentro de un ScrollingFrame desborda
	-- por arriba y esa parte queda fuera del alcance del scroll.
	l.VerticalAlignment = horizontal and Enum.VerticalAlignment.Center or Enum.VerticalAlignment.Top
	l.Parent = parent
	return l
end

--[[
	props: text, size (px), font, color, align ("Left"|"Center"|"Right"),
	       width (UDim2 o nil = ancho completo), height (px), order,
	       tone ("ink"|"inkSoft"|"inkDim"|"accent"|"success"|"danger"):
	       color que sigue al tema; color fijo si se pasa `color`.
]]
function UI.text(parent, props)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = props.width or UDim2.new(1, 0, 0, props.height or (props.size or 16) + 8)
	if props.position then
		l.Position = props.position
	end
	if props.anchor then
		l.AnchorPoint = props.anchor
	end
	l.Font = props.font or UI.font.body
	l.TextSize = props.size or 16
	l.TextColor3 = props.color or UI.color.ink
	l.TextXAlignment = Enum.TextXAlignment[props.align or "Center"]
	l.TextYAlignment = Enum.TextYAlignment.Center
	l.TextWrapped = props.wrap or false
	l.Text = props.text or ""
	l.LayoutOrder = props.order or 0
	l.RichText = props.rich or false
	l.Parent = parent
	if not props.color then
		local tone = props.tone or "ink"
		UI.bind(l, function(p)
			l.TextColor3 = p[tone]
		end)
	end
	return l
end

function UI.panel(parent, props)
	local f = Instance.new("Frame")
	f.Name = props.name or "Panel"
	f.BackgroundColor3 = props.color or UI.color.panel
	f.BackgroundTransparency = props.transparency or 0.06
	f.BorderSizePixel = 0
	f.Size = props.size or UDim2.new(0, 340, 0, 100)
	f.Position = props.position or UDim2.new(0.5, 0, 0.5, 0)
	f.AnchorPoint = props.anchor or Vector2.new(0.5, 0.5)
	f.Visible = props.visible ~= false
	f.LayoutOrder = props.order or 0
	f.Parent = parent
	UI.corner(f, props.radius)
	if UI.editorSkin then
		-- el taller: un borde de latón de un pelo y una luz cálida arriba
		local edge = UI.stroke(f, nil, 1, 0.72)
		UI.bind(edge, function(p)
			edge.Color = p.accent
		end)
	else
		UI.stroke(f)
	end
	if props.flat ~= true then
		local shade = Instance.new("UIGradient")
		shade.Name = "Shade"
		shade.Rotation = 90
		shade.Color = UI.editorSkin and ColorSequence.new(Color3.fromRGB(255, 246, 232), Color3.fromRGB(206, 198, 190))
			or ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(230, 230, 238))
		shade.Parent = f
	end
	if props.padding then
		UI.pad(f, props.padding, props.paddingX)
	end
	if not props.color then
		local tone = props.tone or "panel"
		UI.bind(f, function(p)
			f.BackgroundColor3 = p[tone]
		end)
	end
	return f
end

--[[
	Boton con estado: se aclara al pasar el mouse y se hunde al presionar.
	props: text, size, font, width, height, order, onClick, y el color de
	dos maneras:
	  role = "primary" (relleno de acento, para LA accion de la pantalla)
	       | "soft"    (panel suave, para todo lo demas)      <- por defecto
	       | "ghost"   (sin fondo, solo texto)
	       | "tab"     (pestana: acento si tiene el atributo Active, si no
	                    solo texto; se cambia con UI.setActive)
	  o bien fill / color / hover fijos, que no siguen al tema.
]]
-- (12/11/2026) lo que hace cada botón, para el buscador de acciones del
-- editor (Editor/Palette) y el HUD v3: { [botón] = onClick }.
-- (16/11/2026) ARREGLO: eran claves DÉBILES y en Roblox Lua puede soltar
-- la clave de un botón aunque el botón siga en pantalla: al pasar el
-- recolector, los botones del HUD v3 (Logros, Récords, Tienda...) se
-- quedaban sin acción y no hacían nada (en el móvil casi siempre). Ahora
-- son normales y cada una se borra cuando su botón se destruye.
UI.actions = {}
function UI.setAction(b, fn)
	UI.actions[b] = fn
	b.Destroying:Connect(function()
		UI.actions[b] = nil
	end)
end

function UI.button(parent, props)
	local b = Instance.new("TextButton")
	b.Name = props.name or "Button"
	b.AutoButtonColor = false
	b.BorderSizePixel = 0
	b.Size = props.width or UDim2.new(1, 0, 0, props.height or 46)
	b.Font = props.font or UI.font.bold
	b.TextSize = props.size or 17
	b.Text = props.text or ""
	b.LayoutOrder = props.order or 0
	b.Parent = parent
	UI.corner(b, props.radius or 12)
	local edge = UI.stroke(b, nil, 1, UI.editorSkin and 0.94 or 0.9)
	local skin = UI.editorSkin

	local base, hover
	local quick = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	if props.tint and UI.pastel[props.tint] then
		local t = UI.pastel[props.tint]
		props.fill, props.hover, props.color = t.fill, t.top, t.ink
		b.Font = props.font or UI.font.display
	end
	if props.fill or props.color then
		base = props.fill or UI.color.panelSoft
		hover = props.hover or UI.color.panelHover
		b.BackgroundColor3 = base
		b.TextColor3 = props.color or UI.color.ink
	else
		local role = props.role or "soft"
		UI.bind(b, function(p)
			if role == "primary" then
				base, hover = p.accent, p.accentHover
				b.TextColor3 = p.accentInk
			elseif role == "ghost" then
				base, hover = p.panelSoft, p.panelSoft
				b.TextColor3 = p.inkSoft
			elseif role == "tab" then
				local active = b:GetAttribute("Active") == true
				base, hover = p.accent, p.accentHover
				b.TextColor3 = active and p.accentInk or p.inkSoft
				b.BackgroundTransparency = active and 0 or 1
				-- Sin fondo tampoco hay borde: si no, las inactivas son cajas vacias.
				local stroke = b:FindFirstChildOfClass("UIStroke")
				if stroke then
					stroke.Transparency = active and 0.9 or 1
				end
			elseif role == "choice" then
				-- Opcion de un grupo: fondo suave siempre visible, y en acento
				-- cuando esta elegida (atributo Active).
				local active = b:GetAttribute("Active") == true
				base = active and p.accent or p.panelSoft
				hover = active and p.accentHover or p.panelHover
				b.TextColor3 = active and p.accentInk or p.ink
				if skin then
					-- (taller) lo elegido, además, con su filo claro
					edge.Color = active and p.accentHover or p.ink
					edge.Transparency = active and 0.2 or 0.94
				end
			else
				base, hover = p.panelSoft, p.panelHover
				b.TextColor3 = p.ink
			end
			b.BackgroundColor3 = base
			if role ~= "tab" then
				b.BackgroundTransparency = role == "ghost" and 1 or 0
			end
		end)
	end

	b.MouseEnter:Connect(function()
		TweenService:Create(b, quick, { BackgroundColor3 = hover }):Play()
	end)
	b.MouseLeave:Connect(function()
		TweenService:Create(b, quick, { BackgroundColor3 = base }):Play()
	end)
	-- Se hunde al apretar y rebota al soltar (UI.juice), con sonido.
	-- (en el taller, más sobrio: una herramienta no rebota como un juguete)
	UI.juice(b, { hover = props.hoverScale or (skin and 1.015 or 1.04), press = skin and 0.97 or 0.94 })
	b.MouseButton1Click:Connect(UI.click)

	if props.onClick then
		b.MouseButton1Click:Connect(props.onClick)
		UI.setAction(b, props.onClick)
	end
	return b
end

--[[
	(12/11/2026) Una CABECERA DE SECCIÓN, como en las herramientas serias:
	el título en versalitas espaciadas y, a su lado, un filo de latón que
	llena el ancho. props: text, order, height (18).
]]
-- El texto de una cabecera: versalitas espaciadas ("ANIMACIÓN" -> "A N I M A C I Ó N").
function UI.sectionCaps(text)
	local spaced = {}
	local upper = string.upper(text or "")
	for a, b in pairs({ ["á"] = "Á", ["é"] = "É", ["í"] = "Í", ["ó"] = "Ó", ["ú"] = "Ú", ["ñ"] = "Ñ" }) do
		upper = string.gsub(upper, a, b)
	end
	for _, cp in utf8.codes(upper) do
		table.insert(spaced, utf8.char(cp))
	end
	return table.concat(spaced, " ")
end

function UI.section(parent, props)
	local row = Instance.new("Frame")
	row.Name = props.name or "Section"
	row.BackgroundTransparency = 1
	row.Size = UDim2.new(1, 0, 0, props.height or 18)
	row.LayoutOrder = props.order or 0
	row.Parent = parent
	local label = UI.text(row, { text = UI.sectionCaps(props.text), size = 10, font = UI.font.bold, tone = "accent", align = "Left", width = UDim2.new(0, 0, 1, 0) })
	label.AutomaticSize = Enum.AutomaticSize.X
	local line = Instance.new("Frame")
	line.Name = "Rule"
	line.BorderSizePixel = 0
	line.AnchorPoint = Vector2.new(1, 0.5)
	line.Position = UDim2.new(1, 0, 0.5, 0)
	line.Size = UDim2.new(1, -8, 0, 1)
	line.Parent = row
	UI.bind(line, function(p)
		line.BackgroundColor3 = p.accent
		line.BackgroundTransparency = 0.7
	end)
	-- el filo empieza donde acaba el título (TextBounds: sin la escala)
	local function fit()
		line.Size = UDim2.new(1, -(label.TextBounds.X + 8), 0, 1)
	end
	label:GetPropertyChangedSignal("TextBounds"):Connect(fit)
	fit()
	return row, label
end

function UI.textBox(parent, props)
	local t = Instance.new("TextBox")
	t.Name = props.name or "TextBox"
	t.BackgroundColor3 = props.fill or Color3.fromRGB(9, 10, 20)
	t.BorderSizePixel = 0
	t.Size = props.width or UDim2.new(1, 0, 0, props.height or 40)
	if props.position then
		t.Position = props.position
	end
	t.Font = props.font or UI.font.bold
	t.TextSize = props.size or 16
	t.PlaceholderText = props.placeholder or ""
	t.Text = props.text or ""
	t.ClearTextOnFocus = false
	t.LayoutOrder = props.order or 0
	t.Parent = parent
	UI.corner(t, props.radius or 12)
	local stroke = UI.stroke(t, Color3.new(), 1, UI.editorSkin and 0.75 or 0.6)
	-- La caja se hunde un paso mas que el panel: es un hueco donde escribir.
	UI.bind(t, function(p)
		t.BackgroundColor3 = props.fill or p.bg:Lerp(p.panel, 0.5)
		t.TextColor3 = props.color or p.ink
		t.PlaceholderColor3 = p.inkDim
		stroke.Color = p.accent
	end)
	return t
end

--[[
	Sonidos de interfaz. El cliente los registra una vez (UI.sounds.click);
	cada boton los toca al pulsarse. Si no hay ninguno registrado, silencio.
]]
UI.sounds = {}

function UI.click()
	local s = UI.sounds.click
	if s then
		s:Play()
	end
end

-- Un tic suave al pasar el raton (o el mando) por encima. Con freno: pasar
-- rapido por una fila de botones no es una ametralladora.
UI.lastHover = 0
function UI.hover()
	local s = UI.sounds.hover
	if s and os.clock() - UI.lastHover > 0.07 then
		UI.lastHover = os.clock()
		s:Play()
	end
end

-- Un "pop" al abrir un panel o una ventana.
function UI.whoosh()
	local s = UI.sounds.open
	if s then
		s:Play()
	end
end

--[[
	LA PASTELERIA: los colores de los botones grandes del juego. Cada tinte
	trae su relleno, un tono mas claro arriba (el brillo), el "labio" (el
	canto oscuro de abajo que hace que el boton parezca una pastilla que se
	puede apretar) y la tinta para escribir encima, del mismo color pero
	profundo, que se lee sin gritar. No siguen al tema: un boton menta es
	menta de dia y de noche, y asi cada boton se reconoce por su color.
]]
local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end
--[[
	LOS COLORES DE LAS PASTILLAS. Se llaman "pastel" por historia, pero el
	03/11/2026 (el gran rediseño: "muy infantil") pasaron a tonos sobrios y
	calidos, con los mismos nombres para no tocar a nadie: pink = burdeos,
	peach = terracota, butter = laton, mint = verde azulado, sky = azul
	hondo, lilac = ciruela, coral = el coral de la linea, cloud = carbon.
	Tinta crema (salvo el laton, que lleva tinta oscura).
]]
local CREAM = rgb(246, 238, 222)
UI.pastel = {
	pink = { fill = rgb(150, 50, 70), top = rgb(178, 74, 92), lip = rgb(96, 26, 42), ink = CREAM },
	peach = { fill = rgb(184, 100, 58), top = rgb(206, 128, 84), lip = rgb(120, 58, 28), ink = CREAM },
	butter = { fill = rgb(214, 160, 62), top = rgb(234, 190, 102), lip = rgb(146, 100, 28), ink = rgb(44, 30, 10) },
	mint = { fill = rgb(40, 128, 112), top = rgb(62, 154, 136), lip = rgb(20, 82, 72), ink = CREAM },
	sky = { fill = rgb(48, 86, 142), top = rgb(72, 112, 170), lip = rgb(26, 50, 94), ink = CREAM },
	lilac = { fill = rgb(96, 72, 140), top = rgb(120, 96, 166), lip = rgb(58, 40, 94), ink = CREAM },
	coral = { fill = rgb(214, 80, 66), top = rgb(232, 108, 92), lip = rgb(140, 40, 32), ink = CREAM },
	cloud = { fill = rgb(56, 52, 64), top = rgb(74, 70, 84), lip = rgb(30, 28, 36), ink = CREAM },
	-- (13/11/2026, fase 9) nogal: las teclas apagadas del menú principal
	walnut = { fill = rgb(62, 43, 30), top = rgb(84, 59, 41), lip = rgb(34, 23, 16), ink = rgb(222, 208, 184) },
}

-- Solo con raton (o mando) se "pasa por encima": en una pantalla tactil el
-- dedo no sale del boton al soltar y el boton se quedaria grande.
local UserInputService = game:GetService("UserInputService")
local function canHover()
	return UserInputService.MouseEnabled or UserInputService.GamepadEnabled
end

--[[
	EL REBOTE (juice): todo boton crece un poco al pasar por encima (con su
	tic), se encoge al apretarlo y vuelve con un rebote de goma al soltar.
	Usa el UIScale del boton (el mismo que usan UI.pop y UI.enter). En el
	editor no crece ni suena al pasar: es una herramienta con cien botones;
	solo el apreton.
	opts: hover (escala al pasar), press (escala apretado), silent.
]]
function UI.juice(button, opts)
	opts = opts or {}
	local scale = button:FindFirstChildOfClass("UIScale")
	if not scale then
		scale = Instance.new("UIScale")
		scale.Parent = button
	end
	local hovering = false
	local function to(value, seconds, style)
		TweenService:Create(scale, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = value }):Play()
	end
	local function enter()
		if UI.editorSkin or not canHover() then
			return
		end
		hovering = true
		to(opts.hover or 1.06, 0.2, Enum.EasingStyle.Back)
		if not opts.silent then
			UI.hover()
		end
	end
	local function leave()
		hovering = false
		to(1, 0.18)
	end
	button.MouseEnter:Connect(enter)
	button.MouseLeave:Connect(leave)
	button.SelectionGained:Connect(enter)
	button.SelectionLost:Connect(leave)
	button.MouseButton1Down:Connect(function()
		to(opts.press or 0.92, 0.07)
	end)
	button.MouseButton1Up:Connect(function()
		to(hovering and (opts.hover or 1.06) or 1, 0.35, Enum.EasingStyle.Back)
	end)
	return scale
end

--[[
	EL BRILLO QUE PASA: una franja de luz blanca que cruza el boton en
	diagonal cada pocos segundos, como en las tiendas de los juegos. Es un
	marco blanco del tamano del boton (con sus mismas esquinas, asi no se
	sale) cuya transparencia es un degradado con una franja estrecha; se
	mueve el degradado, no el marco.
]]
function UI.shine(object, every, radius)
	local glow = Instance.new("Frame")
	glow.Name = "Shine"
	glow.BackgroundColor3 = Color3.new(1, 1, 1)
	glow.BorderSizePixel = 0
	glow.Size = UDim2.new(1, 0, 1, 0)
	glow.Parent = object
	UI.corner(glow, radius or UI.radius)
	local g = Instance.new("UIGradient")
	g.Rotation = 20
	g.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.42, 1),
		NumberSequenceKeypoint.new(0.5, 0.45),
		NumberSequenceKeypoint.new(0.58, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	g.Offset = Vector2.new(-1, 0)
	g.Parent = glow
	task.spawn(function()
		task.wait(math.random() * (every or 4))
		while glow.Parent do
			g.Offset = Vector2.new(-1, 0)
			local tween = TweenService:Create(g, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Offset = Vector2.new(1, 0) })
			tween:Play()
			tween.Completed:Wait()
			task.wait(every or 4)
		end
	end)
	return glow
end

--[[
	LA PASTILLA: el boton grande del juego (los de la plaza, JUGAR, la
	tienda). Un canto oscuro abajo ("labio") y encima la cara de color con
	su degradado, un brillo fijo arriba y el brillo que pasa. Al apretar la
	cara baja hasta el labio: se SIENTE que se aprieta.
	props: name, icon (emoji grande), text (etiqueta), tint (de UI.pastel),
	       width (UDim2), order, onClick, layout ("tile": icono arriba y
	       texto abajo | "row": icono y texto en fila), iconSize, textSize,
	       radius, shine (true por defecto), pulse (un aro que late, para LA
	       accion de la pantalla).
	Devuelve el boton; la cara es boton.Face y la etiqueta boton.Face.Label.
]]
UI.LIP = 5
function UI.tile(parent, props)
	local tint = UI.pastel[props.tint or "cloud"] or UI.pastel.cloud
	local radius = props.radius or 18
	local b = Instance.new("TextButton")
	b.Name = props.name or "Tile"
	b.Text = ""
	b.AutoButtonColor = false
	b.BorderSizePixel = 0
	b.BackgroundColor3 = tint.lip
	b.Size = props.width or UDim2.new(0, 76, 0, 80)
	b.LayoutOrder = props.order or 0
	b.Parent = parent
	UI.corner(b, radius)

	local face = Instance.new("Frame")
	face.Name = "Face"
	face.BorderSizePixel = 0
	face.BackgroundColor3 = Color3.new(1, 1, 1)
	face.Size = UDim2.new(1, 0, 1, -UI.LIP)
	face.Parent = b
	UI.corner(face, radius)
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color = ColorSequence.new(tint.top, tint.fill)
	gradient.Parent = face
	UI.stroke(face, Color3.new(1, 1, 1), 1.5, 0.82)

	-- El brillo fijo: una media luna blanca arriba que se desvanece.
	local gloss = Instance.new("Frame")
	gloss.Name = "Gloss"
	gloss.BackgroundColor3 = Color3.new(1, 1, 1)
	gloss.BackgroundTransparency = 0.88
	gloss.BorderSizePixel = 0
	gloss.Position = UDim2.new(0, 5, 0, 3)
	gloss.Size = UDim2.new(1, -10, 0.36, 0)
	gloss.Parent = face
	UI.corner(gloss, math.max(4, radius - 5))
	local fade = Instance.new("UIGradient")
	fade.Rotation = 90
	fade.Transparency = NumberSequence.new(0.2, 1)
	fade.Parent = gloss

	if props.shine ~= false then
		UI.shine(face, props.shineEvery or 5, radius)
	end

	local row = props.layout == "row"
	local hasText = props.text ~= nil and props.text ~= ""
	local iconSize = props.iconSize or (row and 26 or 30)
	if props.icon then
		local icon = Instance.new("TextLabel")
		icon.Name = "Icon"
		icon.BackgroundTransparency = 1
		icon.Font = UI.font.display
		icon.Text = props.icon
		icon.TextColor3 = tint.ink
		icon.TextSize = iconSize
		if row and hasText then
			icon.AnchorPoint = Vector2.new(0, 0.5)
			icon.Size = UDim2.new(0, iconSize + 8, 1, 0)
			icon.Position = UDim2.new(0, 14, 0.5, 0)
		elseif row or not hasText then
			icon.AnchorPoint = Vector2.new(0.5, 0.5)
			icon.Size = UDim2.new(1, 0, 1, 0)
			icon.Position = UDim2.new(0.5, 0, 0.5, 0)
		else
			icon.AnchorPoint = Vector2.new(0.5, 0.5)
			icon.Size = UDim2.new(1, 0, 0, iconSize + 6)
			icon.Position = UDim2.new(0.5, 0, 0.4, 0)
		end
		icon.Parent = face
		if UI.icons() then
			UI.icons().swap(icon)
		end
	end
	if hasText then
		local label = Instance.new("TextLabel")
		label.Name = "Label"
		label.BackgroundTransparency = 1
		label.Font = props.font or UI.font.display
		label.Text = props.text
		label.TextColor3 = tint.ink
		label.TextSize = props.textSize or (row and 22 or 14)
		if row then
			local left = props.icon and (iconSize + 22) or 0
			label.Position = UDim2.new(0, left, 0, 0)
			label.Size = UDim2.new(1, -left - (props.icon and 14 or 0), 1, 0)
			label.TextXAlignment = props.icon and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center
		else
			label.AnchorPoint = Vector2.new(0.5, 1)
			label.Position = UDim2.new(0.5, 0, 1, -5)
			label.Size = UDim2.new(1, -4, 0, (props.textSize or 14) + 4)
		end
		label.Parent = face
	end

	-- Apretar: la cara baja hasta el labio, y todo el boton rebota.
	local up, down = UDim2.new(0, 0, 0, 0), UDim2.new(0, 0, 0, UI.LIP - 1)
	b.MouseButton1Down:Connect(function()
		TweenService:Create(face, TweenInfo.new(0.06), { Position = down }):Play()
	end)
	local function release()
		TweenService:Create(face, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = up }):Play()
	end
	b.MouseButton1Up:Connect(release)
	b.MouseLeave:Connect(release)
	UI.juice(b, { hover = props.hoverScale or 1.07, press = 0.93 })
	b.MouseButton1Click:Connect(UI.click)
	if props.onClick then
		b.MouseButton1Click:Connect(props.onClick)
		-- (15/11/2026) lo que hace la pastilla, para el HUD v3 (HudV3 la llama por su nombre)
		UI.setAction(b, props.onClick)
	end

	if props.pulse then
		UI.pulse(b, radius)
	end
	return b
end

-- Cambia el color de una pastilla ya hecha (p. ej. la pestana elegida).
function UI.retint(tile, tintName)
	-- (14/11/2026) las pastillas vestidas con el paquete ui-juego (UISkin)
	-- se quedan con su pieza: el color lo lleva el dibujo
	if tile:GetAttribute("SkinKind") then
		-- (las pestañas vestidas sí quieren saber si están elegidas)
		tile:SetAttribute("SkinOn", tintName ~= "walnut" and tintName ~= "cloud")
		return
	end
	local tint = UI.pastel[tintName] or UI.pastel.cloud
	tile.BackgroundColor3 = tint.lip
	local face = tile:FindFirstChild("Face")
	if face then
		local gradient = face:FindFirstChildOfClass("UIGradient")
		if gradient then
			gradient.Color = ColorSequence.new(tint.top, tint.fill)
		end
		for _, name in ipairs({ "Icon", "Label" }) do
			local l = face:FindFirstChild(name)
			if l then
				l.TextColor3 = tint.ink
			end
		end
	end
end

-- Cambia el texto de una pastilla ya hecha.
function UI.setTileText(tile, text, icon)
	local face = tile:FindFirstChild("Face")
	-- (la etiqueta puede ir dentro de una fila, si la vistió UISkin)
	local label = face and face:FindFirstChild("Label", true)
	if label and text then
		label.Text = text
	end
	if face and face:FindFirstChild("Icon") and icon then
		face.Icon.Text = icon
		if UI.icons() then
			UI.icons().swap(face.Icon)
		end
	end
end

-- Un aro blanco que sale del boton y se desvanece, una y otra vez: "tocame".
function UI.pulse(object, radius)
	local ring = Instance.new("Frame")
	ring.Name = "Pulse"
	ring.BackgroundTransparency = 1
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Position = UDim2.new(0.5, 0, 0.5, 0)
	ring.Size = UDim2.new(1, 0, 1, 0)
	ring.Parent = object
	local base = radius or UI.radius
	local corner = UI.corner(ring, base)
	local stroke = UI.stroke(ring, Color3.new(1, 1, 1), 3, 0.2)
	task.spawn(function()
		while ring.Parent do
			ring.Size = UDim2.new(1, 0, 1, 0)
			stroke.Transparency = 0.15
			corner.CornerRadius = UDim.new(0, base)
			local info = TweenInfo.new(1.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			TweenService:Create(ring, info, { Size = UDim2.new(1, 26, 1, 26) }):Play()
			TweenService:Create(corner, info, { CornerRadius = UDim.new(0, base + 13) }):Play()
			local fadeOut = TweenService:Create(stroke, info, { Transparency = 1 })
			fadeOut:Play()
			fadeOut.Completed:Wait()
			task.wait(0.5)
		end
	end)
	return ring
end

-- Un globito rojo con un numero o un "!" en la esquina de un boton. Sin
-- texto se esconde.
function UI.badge(button, text)
	local dot = button:FindFirstChild("Badge")
	if not dot then
		dot = Instance.new("TextLabel")
		dot.Name = "Badge"
		dot.AnchorPoint = Vector2.new(0.5, 0.5)
		dot.Position = UDim2.new(1, -6, 0, 6)
		dot.Size = UDim2.new(0, 22, 0, 22)
		dot.AutomaticSize = Enum.AutomaticSize.X
		dot.BackgroundColor3 = Color3.fromRGB(255, 86, 110)
		dot.TextColor3 = Color3.new(1, 1, 1)
		dot.Font = UI.font.display
		dot.TextSize = 14
		dot.Parent = button
		UI.corner(dot, 11)
		UI.stroke(dot, Color3.new(1, 1, 1), 2, 0)
		UI.pad(dot, 0, 6)
	end
	dot.Text = text or ""
	dot.Visible = text ~= nil and text ~= ""
	return dot
end

--[[
	PARA CUALQUIER PANTALLA: un grupo de botones se disena para un tamano
	(w x h, en pixeles de PC) y aqui se escala entero para que quepa en la
	pantalla que haya: un movil acostado, una tableta, una tele con mando.
	Nunca crece mas de `max` ni baja de `min` (para que se pueda tocar).
	Usa un UIScale llamado "Fit": no se pone en un boton (ese UIScale es el
	del rebote), sino en el marco que los agrupa.
]]
function UI.fit(object, w, h, min, max)
	local scale = Instance.new("UIScale")
	scale.Name = "Fit"
	scale.Parent = object
	local function apply()
		local camera = workspace.CurrentCamera
		if not camera then
			return
		end
		local view = camera.ViewportSize
		if view.X < 1 or view.Y < 1 then
			return
		end
		local value = math.clamp(math.min(view.X / w, view.Y / h), min or 0.55, max or 1)
		scale:SetAttribute("Base", value)
		scale.Scale = value
	end
	apply()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(apply)
	end
	return scale
end

--[[
	Deslizador horizontal: una pista con un relleno y una perilla que sigue
	al dedo o al mouse mientras se arrastra. props: value (0..1), order,
	height, onChange(value). Sigue al tema: pista en panel suave, relleno y
	perilla en acento.
]]
function UI.slider(parent, props)
	local holder = Instance.new("Frame")
	holder.Name = props.name or "Slider"
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.new(1, 0, 0, props.height or 28)
	holder.LayoutOrder = props.order or 0
	holder.Parent = parent

	local track = Instance.new("TextButton")
	track.Name = "Track"
	track.Text = ""
	track.AutoButtonColor = false
	track.BorderSizePixel = 0
	track.AnchorPoint = Vector2.new(0, 0.5)
	track.Position = UDim2.new(0, 0, 0.5, 0)
	track.Size = UDim2.new(1, 0, 0, 8)
	track.Parent = holder
	UI.corner(track, 4)

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.BorderSizePixel = 0
	fill.Size = UDim2.new(props.value or 0.5, 0, 1, 0)
	fill.Parent = track
	UI.corner(fill, 4)

	local knob = Instance.new("Frame")
	knob.Name = "Knob"
	knob.BorderSizePixel = 0
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Size = UDim2.new(0, 22, 0, 22)
	knob.Position = UDim2.new(props.value or 0.5, 0, 0.5, 0)
	knob.Parent = track
	UI.corner(knob, 11)
	UI.stroke(knob, nil, 2, 0.7)

	UI.bind(track, function(p)
		track.BackgroundColor3 = p.panelSoft
		fill.BackgroundColor3 = p.accent
		knob.BackgroundColor3 = p.accent
	end)

	local value = props.value or 0.5
	local dragging = false

	local function setFrom(x)
		local rel = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		value = rel
		fill.Size = UDim2.new(rel, 0, 1, 0)
		knob.Position = UDim2.new(rel, 0, 0.5, 0)
		if props.onChange then
			props.onChange(rel)
		end
	end

	track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			setFrom(input.Position.X)
		end
	end)
	track.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	-- El arrastre se sigue fuera de la pista; esas conexiones se sueltan
	-- con el deslizador (el editor crea y destruye los suyos cada vez).
	local moved = game:GetService("UserInputService").InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			setFrom(input.Position.X)
		end
	end)
	local released = game:GetService("UserInputService").InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	holder.Destroying:Connect(function()
		moved:Disconnect()
		released:Disconnect()
	end)

	-- Un Frame no admite metodos propios: el deslizador se devuelve como
	-- un objeto aparte que envuelve al Frame.
	local slider = { frame = holder }
	function slider:Set(v)
		value = math.clamp(v, 0, 1)
		fill.Size = UDim2.new(value, 0, 1, 0)
		knob.Position = UDim2.new(value, 0, 0.5, 0)
	end
	function slider:Get()
		return value
	end
	return slider
end

--[[
	Entrada de una pantalla: aparece desde un poco mas abajo y sin opacidad,
	en un cuarto de segundo. Para paneles y tarjetas; el HUD entra con
	UI.slideIn desde arriba.
]]
-- El UIScale que se anima: el "Fit" (UI.fit) si lo hay, volviendo a su
-- tamano de pantalla; si no, el del objeto (o uno nuevo), volviendo a 1.
local function animScale(object)
	local fit = object:FindFirstChild("Fit")
	if fit and fit:IsA("UIScale") then
		return fit, fit:GetAttribute("Base") or 1
	end
	local scale = object:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	scale.Parent = object
	return scale, 1
end

function UI.enter(object, offsetY)
	local target = object.Position
	object.Position = target + UDim2.new(0, 0, 0, offsetY or 18)
	local scale, base = animScale(object)
	scale.Scale = 0.96 * base
	TweenService:Create(object, TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Position = target }):Play()
	TweenService:Create(scale, TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Scale = base }):Play()
end

function UI.slideIn(object, from, seconds)
	local target = object.Position
	object.Position = target + from
	TweenService:Create(object, TweenInfo.new(seconds or 0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Position = target }):Play()
end

--[[
	Un diamante de interfaz: un cuadrado girado 45 grados. Lleno (atributo
	Filled) se pinta del acento, vacio del panel suave: la misma gema que
	flota en el nivel, dicha en dos dimensiones. Con UI.setFilled se
	enciende uno a uno en la tarjeta de resultados.
]]
function UI.diamond(parent, size, order)
	local holder = Instance.new("Frame")
	holder.Name = "Diamond"
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.new(0, size, 0, size)
	holder.LayoutOrder = order or 0
	holder.Parent = parent

	local gem = Instance.new("Frame")
	gem.Name = "Gem"
	gem.BorderSizePixel = 0
	gem.AnchorPoint = Vector2.new(0.5, 0.5)
	gem.Position = UDim2.new(0.5, 0, 0.5, 0)
	gem.Size = UDim2.new(0, size * 0.68, 0, size * 0.68)
	gem.Rotation = 45
	gem.Parent = holder
	UI.corner(gem, math.max(2, size * 0.12))
	UI.bind(gem, function(p)
		local filled = holder:GetAttribute("Filled") == true
		gem.BackgroundColor3 = filled and p.accent or p.panelSoft
		gem.BackgroundTransparency = filled and 0 or 0.25
	end)
	return holder
end

function UI.setFilled(diamond, filled)
	diamond:SetAttribute("Filled", filled)
	UI.refresh(diamond.Gem)
	if filled then
		UI.pop(diamond.Gem, 1.7)
	end
end

-- Aparece con un pequeno rebote. Para numeros de cuenta atras y tarjetas.
function UI.pop(object, from)
	local scale, base = animScale(object)
	scale.Scale = (from or 1.25) * base
	TweenService:Create(scale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Scale = base,
	}):Play()
end

return UI
