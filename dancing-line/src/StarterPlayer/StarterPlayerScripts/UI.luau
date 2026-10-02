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

-- Redondeada y gorda para titulos, como la del original; Gotham para leer.
UI.font = {
	display = Enum.Font.FredokaOne,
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

UI.radius = 14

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
	local bg = theme.fog
	if UI.dark then
		bg = bg:Lerp(UI.NIGHT, 0.86)
	end
	local light = luminance(bg) > 0.55
	local white = Color3.new(1, 1, 1)
	local ink, inkSoft = UI.inkFor(bg)
	local accentInk = UI.inkFor(theme.trail)

	return {
		bg = bg,
		ink = ink,
		inkSoft = inkSoft,
		inkDim = ink:Lerp(bg, light and 0.45 or 0.5),
		panel = bg:Lerp(white, light and 0.5 or 0.1),
		panelSoft = bg:Lerp(white, light and 0.32 or 0.17),
		panelHover = bg:Lerp(white, light and 0.72 or 0.27),
		accent = theme.trail,
		accentInk = accentInk,
		accentHover = theme.trail:Lerp(white, 0.16),
		-- Sobre claro, verde y rojo profundos; sobre oscuro, luminosos.
		success = light and Color3.fromRGB(30, 140, 78) or Color3.fromRGB(120, 235, 160),
		danger = light and Color3.fromRGB(196, 40, 52) or Color3.fromRGB(255, 96, 110),
	}
end

-- Todo lo que quiera seguir el tema: { [instancia] = function(palette) }.
-- Claves debiles: un elemento destruido se olvida solo.
local bound = setmetatable({}, { __mode = "k" })

function UI.bind(instance, apply)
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
UI.editorPalette = {
	bg = Color3.fromRGB(16, 18, 26),
	ink = Color3.fromRGB(232, 236, 245),
	inkSoft = Color3.fromRGB(176, 184, 203),
	inkDim = Color3.fromRGB(122, 132, 156),
	panel = Color3.fromRGB(28, 31, 42),
	panelSoft = Color3.fromRGB(40, 44, 58),
	panelHover = Color3.fromRGB(56, 62, 80),
	accent = Color3.fromRGB(86, 180, 255),
	accentInk = Color3.fromRGB(9, 14, 24),
	accentHover = Color3.fromRGB(128, 202, 255),
	success = Color3.fromRGB(108, 226, 158),
	danger = Color3.fromRGB(255, 108, 120),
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
	UI.stroke(f)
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
	UI.stroke(b, nil, 1, 0.9)

	local base, hover
	local quick = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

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
	b.MouseButton1Down:Connect(function()
		b.Size = b.Size - UDim2.new(0, 0, 0, 2)
	end)
	b.MouseButton1Up:Connect(function()
		b.Size = b.Size + UDim2.new(0, 0, 0, 2)
	end)
	b.MouseButton1Click:Connect(UI.click)

	if props.onClick then
		b.MouseButton1Click:Connect(props.onClick)
	end
	return b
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
	local stroke = UI.stroke(t, Color3.new(), 1, 0.6)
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
function UI.enter(object, offsetY)
	local target = object.Position
	object.Position = target + UDim2.new(0, 0, 0, offsetY or 18)
	local scale = object:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	scale.Scale = 0.96
	scale.Parent = object
	TweenService:Create(object, TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Position = target }):Play()
	TweenService:Create(scale, TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Scale = 1 }):Play()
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
	local scale = object:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	scale.Scale = from or 1.25
	scale.Parent = object
	TweenService:Create(scale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Scale = 1,
	}):Play()
end

return UI
