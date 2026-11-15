--[[
	MenuArt (13/11/2026) — FASE 9 del plan del editor: EL MENÚ PRINCIPAL.

	El dueño: "mejora brutalmente y rediseña el menú donde sale perfil,
	niveles y eso; algo llamativo, bonito y bien trabajado", y al revisar
	con Play: "además de encontrar fallos, es rediseñar o mejorar
	notablemente el arte de cada interfaz".

	(14/11/2026) EL PAQUETE "ui-juego" DEL DUEÑO: mandó el diseño de cada
	pantalla del menú (assets/ui-juego/mockups) con sus piezas, y aquí se
	adapta con UISkin:
	- Fondo: su `fondo_menu` (cálido y oscuro), una luz que cae de arriba y
	  chispas de oro que suben despacio. El contenido manda.
	- Arriba al CENTRO, tu chip (cara con aro de oro, nombre, cuántos hay);
	  a la derecha "Plaza", botón secundario con su casa.
	- Cada pestaña dentro del PANEL PRINCIPAL (el único con filete dorado
	  y tachuelas).
	- Abajo, la BARRA DE PESTAÑAS con iconos de línea: la elegida, en su
	  pieza clara con el texto en oro y su indicador debajo.
	- El escenario mide justo el hueco entre el chip y la barra (el Perfil,
	  además, se desplaza).

	MenuArt.dress(home, deps) se llama una vez desde LineClient, cuando ya
	existen la barra de arriba, las pestañas y el botón Plaza. Deja
	home.paintNav(tab) para que showTab encienda la pestaña elegida.
]]

local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")

local UISkin = require(script.Parent:WaitForChild("UISkin"))
local C = UISkin.C

local MenuArt = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local GOLD, GOLD_L = C.oro, rgb(255, 214, 120)
local LINE = rgb(232, 87, 74)

local function new(class, props, parent)
	local i = Instance.new(class)
	for k, v in pairs(props) do
		(i :: any)[k] = v
	end
	if parent then
		i.Parent = parent
	end
	return i
end

local function corner(p, r)
	return new("UICorner", { CornerRadius = UDim.new(0, r) }, p)
end

-- Fija el color de un trazo aunque estuviera atado al tema (UI.bind).
local function goldStroke(UI, s, transparency, thickness)
	if not s then
		return
	end
	UI.bind(s, function()
		s.Color = GOLD
		s.Transparency = transparency or 0.4
		s.Thickness = thickness or s.Thickness
	end)
end

-- Quita a un panel su fondo, su trazo y su degradado (lo viste una pieza).
local function bare(UI, panel)
	UI.bind(panel, function(p)
		panel.BackgroundTransparency = 1
		if panel:IsA("ScrollingFrame") then
			panel.ScrollBarImageColor3 = GOLD
		end
		local _ = p
	end)
	for _, c in ipairs(panel:GetChildren()) do
		if c:IsA("UIStroke") then
			c.Enabled = false
		elseif c:IsA("UIGradient") then
			c:Destroy()
		end
	end
end

----------------------------------------------------------------------
-- El fondo
----------------------------------------------------------------------

local function buildBackdrop(home)
	local root = home.homeFrame
	home.backdrop.Visible = false
	root.BackgroundColor3 = C.fondo
	home.homeShade.Color = ColorSequence.new(rgb(255, 255, 255), rgb(120, 120, 120))

	local art = new("Frame", {
		Name = "MenuArt", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
		ZIndex = 0, ClipsDescendants = true,
	}, root)
	-- El fondo del paquete (cálido, con su viñeta).
	local bg = new("ImageLabel", { Name = "Fondo", Size = UDim2.fromScale(1, 1), ZIndex = 0 }, art)
	UISkin.apply(bg, "fondo_menu")

	-- Una luz que cae de arriba, sobre el panel.
	local lamp = new("Frame", {
		Name = "Lamp", BorderSizePixel = 0, BackgroundColor3 = rgb(255, 196, 120),
		Size = UDim2.new(1, 0, 0.6, 0), ZIndex = 0,
	}, art)
	new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.9),
			NumberSequenceKeypoint.new(0.5, 0.96),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, lamp)

	-- Las chispas de oro (luciérnagas), muy tenues.
	local sparksLayer = new("Frame", { Name = "Sparks", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 0 }, art)
	local sparks = {}
	local rng = Random.new(3)
	local function resetSpark(s, anywhere)
		s.x = rng:NextNumber(0, 1)
		s.y = anywhere and rng:NextNumber(0, 1) or 1.05
		s.speed = rng:NextNumber(0.02, 0.05)
		s.sway = rng:NextNumber(0, math.pi * 2)
		s.flicker = rng:NextNumber(1.5, 3.5)
		local side = rng:NextInteger(2, 4)
		s.frame.Size = UDim2.fromOffset(side, side)
	end
	for _ = 1, 16 do
		local f = new("Frame", {
			Name = "Spark", BorderSizePixel = 0, BackgroundColor3 = GOLD_L, AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 0,
		}, sparksLayer)
		corner(f, 2)
		local s = { frame = f }
		resetSpark(s, true)
		table.insert(sparks, s)
	end
	RunService.RenderStepped:Connect(function(dt)
		if not root.Visible then
			return
		end
		local now = os.clock()
		for _, s in ipairs(sparks) do
			s.y -= s.speed * dt
			if s.y < -0.05 then
				resetSpark(s, false)
			end
			s.frame.Position = UDim2.fromScale(s.x + math.sin(now * 0.6 + s.sway) * 0.012, s.y)
			s.frame.BackgroundTransparency = 0.45 + 0.45 * (0.5 + 0.5 * math.sin(now * s.flicker + s.sway))
		end
	end)
	return art
end

----------------------------------------------------------------------
-- Arriba: tu chip al centro y "Plaza" a la derecha
----------------------------------------------------------------------

local function dressTopBar(home, UI, back)
	local bar = home.topBar
	local chip = new("Frame", {
		Name = "Chip", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, -2), Size = UDim2.new(0, 260, 0, 60), ZIndex = 1,
	}, bar)
	UISkin.image(chip, "hud_pildora", { name = "Skin", z = 0 })
	home.avatar.Parent = chip
	home.avatar.Position = UDim2.new(0, 7, 0.5, 0)
	home.avatar.AnchorPoint = Vector2.new(0, 0.5)
	home.avatar.Size = UDim2.fromOffset(46, 46)
	home.avatar.ZIndex = 2
	UI.bind(home.avatar, function()
		home.avatar.BackgroundColor3 = C.superficie3
		home.avatar.BackgroundTransparency = 0
	end)
	goldStroke(UI, home.avatar:FindFirstChildOfClass("UIStroke"), 0, 2)
	for _, l in ipairs({ home.nameLabel, home.playersLabel }) do
		l.Parent = chip
		l.ZIndex = 2
	end
	home.nameLabel.FontFace = UISkin.TITLE
	home.nameLabel.TextSize = 20
	home.nameLabel.Position = UDim2.new(0, 64, 0, 8)
	home.nameLabel.Size = UDim2.new(1, -72, 0, 24)
	home.playersLabel.FontFace = UISkin.BODY
	home.playersLabel.TextSize = 15
	home.playersLabel.Position = UDim2.new(0, 64, 0, 32)
	home.playersLabel.Size = UDim2.new(1, -72, 0, 18)
	UI.bind(home.nameLabel, function()
		home.nameLabel.TextColor3 = C.texto1
	end)
	UI.bind(home.playersLabel, function()
		home.playersLabel.TextColor3 = C.texto2
	end)
	-- "solo tu en el servidor" -> con mayúscula, como en la maqueta
	local function capital()
		local t = home.playersLabel.Text
		local first = t:sub(1, 1)
		if first:match("%l") then
			home.playersLabel.Text = first:upper() .. t:sub(2)
		end
	end
	home.playersLabel:GetPropertyChangedSignal("Text"):Connect(capital)
	capital()
	-- El chip mide lo que su texto.
	local function fit()
		local w = math.max(home.nameLabel.TextBounds.X, home.playersLabel.TextBounds.X)
		chip.Size = UDim2.new(0, math.clamp(w + 64 + 28, 200, 420), 0, 60)
	end
	home.nameLabel:GetPropertyChangedSignal("TextBounds"):Connect(fit)
	home.playersLabel:GetPropertyChangedSignal("TextBounds"):Connect(fit)
	fit()
	-- en una pantalla baja (un móvil acostado) el chip se encoge, como la barra
	UI.fit(chip, 620, 600, 0.55, 1)

	if back then
		-- "Plaza" va en su hueco, que es el que se encoge (el botón ya
		-- lleva el UIScale de su rebote)
		local slot = new("Frame", {
			Name = "PlazaSlot", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(150, 54),
		}, bar)
		UI.fit(slot, 620, 600, 0.55, 1)
		back.Parent = slot
		back.AnchorPoint = Vector2.new(0, 0)
		back.Position = UDim2.new(0, 0, 0, 0)
		back.Size = UDim2.fromScale(1, 1)
		UISkin.skinTile(back, "secundario", "casa")
	end
	-- Los botones de Roblox (menú, chat, micro) viven arriba a la izquierda:
	-- la barra empieza a su derecha (GuiService.TopbarInset es el hueco que
	-- dejan libre; el HUD ignora el inset, así que son las mismas coordenadas).
	local function place()
		local inset = GuiService.TopbarInset
		local shift = inset.Width > 0 and math.max(0, inset.Min.X - 12) or 0
		bar.Position = UDim2.new(0, 24 + shift, 0, 18)
		bar.Size = UDim2.new(1, -48 - shift, 0, 56)
	end
	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(place)
	place()
end

----------------------------------------------------------------------
-- La barra de pestañas
----------------------------------------------------------------------

local TAB_ICON = { niveles = "niveles", comunidad = "comunidad", records = "records", perfil = "perfil", editor = "editor" }

local function dressNav(home, UI)
	local bar = home.navBar
	bare(UI, bar)
	bar.Size = UDim2.new(bar.Size.X.Scale, bar.Size.X.Offset, 0, 76)
	-- (la barra lleva un UIListLayout: la pieza va detrás, fuera de ella)
	UISkin.frame(bar, "barra_pestanas", { name = "NavSkin", z = 0, follow = true })

	local parts = {}
	for id, button in pairs(home.navButtons) do
		button.BackgroundTransparency = 1
		local face = button:FindFirstChild("Face")
		if face then
			face.BackgroundTransparency = 1
			face.Size = UDim2.fromScale(1, 1)
			for _, c in ipairs(face:GetChildren()) do
				if c:IsA("UIGradient") or c:IsA("UIStroke") or c.Name == "Gloss" or c.Name == "Shine" then
					c:Destroy()
				end
			end
			local emoji = face:FindFirstChild("Icon")
			if emoji then
				emoji.Visible = false
				emoji.Name = "OldIcon"
			end
			local sel = UISkin.image(face, "pestana_seleccionada", { name = "Selected", z = 0 })
			sel.Visible = false
			local icon = UISkin.icon(face, TAB_ICON[id] or "niveles", {
				name = "IconImg", size = 24, position = UDim2.new(0.5, 0, 0, 9), anchor = Vector2.new(0.5, 0), z = 2,
			})
			local label = face:FindFirstChild("Label")
			if label then
				label.FontFace = UISkin.TITLE
				label.TextSize = 16
				label.AnchorPoint = Vector2.new(0.5, 1)
				label.Position = UDim2.new(0.5, 0, 1, -11)
				label.Size = UDim2.new(1, -4, 0, 18)
				label.TextXAlignment = Enum.TextXAlignment.Center
				label.ZIndex = 2
			end
			local ind = new("ImageLabel", {
				Name = "Indicator", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -4),
				Size = UDim2.fromOffset(26, 4), ZIndex = 3, Visible = false,
			}, face)
			UISkin.apply(ind, "indicador_pestana")
			parts[id] = { sel = sel, icon = icon, label = label, ind = ind }
		end
	end

	function home.paintNav(name)
		for id, p in pairs(parts) do
			local on = id == name
			local color = on and C.oro or C.texto2
			p.sel.Visible = on
			p.ind.Visible = on
			p.icon.ImageColor3 = color
			if p.label then
				p.label.TextColor3 = color
			end
		end
	end
end

----------------------------------------------------------------------
-- El escenario entre el chip y la barra
----------------------------------------------------------------------

local function fitStage(home)
	local root = home.homeFrame
	local function fit()
		local rootY = root.AbsolutePosition.Y
		local top = home.topBar.AbsolutePosition.Y + home.topBar.AbsoluteSize.Y - rootY + 22
		local navTop = home.navBar.AbsolutePosition.Y - rootY
		if root.AbsoluteSize.Y < 10 or navTop <= top then
			return
		end
		local h = math.max(140, navTop - 24 - top)
		home.stage.Position = UDim2.new(0, 0, 0, top)
		home.stage.Size = UDim2.new(1, 0, 0, h)
	end
	local function soon()
		task.defer(fit)
	end
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(soon)
	root:GetPropertyChangedSignal("Visible"):Connect(soon)
	home.navBar:GetPropertyChangedSignal("AbsolutePosition"):Connect(soon)
	home.navBar:GetPropertyChangedSignal("AbsoluteSize"):Connect(soon)
	soon()
end
----------------------------------------------------------------------
-- Las pestañas: filo de latón y el Perfil que se desplaza
----------------------------------------------------------------------

-- El Perfil en DOS COLUMNAS (antes una torre estrecha que en un móvil
-- apaisado había que desplazar para ver casi todo): a la izquierda quién
-- eres (cara con aro de latón, nombre, @, tu avance); a la derecha tus
-- cifras y los ajustes, con sus cabeceras.
local function profileColumns(home, UI)
	local card = home.profileCard
	if not card then
		return
	end
	card.Size = UDim2.new(1, -32, 0, 0)
	new("UISizeConstraint", { MaxSize = Vector2.new(880, math.huge) }, card)
	local list = card:FindFirstChildOfClass("UIListLayout")
	if list then
		list.FillDirection = Enum.FillDirection.Horizontal
		list.Padding = UDim.new(0, 26)
		list.VerticalAlignment = Enum.VerticalAlignment.Top
	end
	local left = new("Frame", {
		Name = "Who", BackgroundTransparency = 1, Size = UDim2.new(0, 230, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 0,
	})
	new("UIListLayout", {
		Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
	}, left)
	local right = new("Frame", {
		Name = "Numbers", BackgroundTransparency = 1, Size = UDim2.new(1, -256, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1,
	})
	new("UIListLayout", { Padding = UDim.new(0, 9), SortOrder = Enum.SortOrder.LayoutOrder }, right)
	UI.section(right, { text = "Tus cifras", order = 1, height = 16 })
	UI.section(right, { text = "Ajustes", order = 3, height = 22 })

	local function place(child)
		if not child:IsA("GuiObject") or child == left or child == right then
			return
		end
		if child == home.profileAvatar or child == home.profileStats
			or (child:IsA("TextLabel") and child.LayoutOrder <= 2) then
			child.Parent = left
		else
			child.Parent = right
		end
	end
	for _, c in ipairs(card:GetChildren()) do
		place(c)
	end
	left.Parent = card
	right.Parent = card
	card.ChildAdded:Connect(function(c)
		task.defer(place, c)
	end)

	if home.profileNumbers then
		home.profileNumbers.LayoutOrder = 2
		-- cuatro por fila: las ocho cifras en dos filas y los ajustes a la vista
		local grid = home.profileNumbers:FindFirstChildOfClass("UIGridLayout")
		if grid then
			grid.CellSize = UDim2.new(0.25, -6, 0, 52)
		end
	end
	if home.profileAvatar then
		home.profileAvatar.Size = UDim2.new(0, 120, 0, 120)
		local c = home.profileAvatar:FindFirstChildOfClass("UICorner")
		if c then
			c.CornerRadius = UDim.new(0, 60)
		end
		goldStroke(UI, home.profileAvatar:FindFirstChildOfClass("UIStroke"), 0, 3)
	end
	if home.profileStats then
		home.profileStats.TextWrapped = true
		home.profileStats.Size = UDim2.new(1, 0, 0, 44)
	end
end

-- Comunidad, mientras no haya niveles de jugadores: no un panel vacío,
-- sino la sala que espera (tres carteles de nivel, el del centro
-- encendido) y el camino para llenarla: crear en el Editor.
local function communityArt(home, UI)
	local f = home.menuFrame
	if not f then
		return
	end
	local marquee = new("Frame", { Name = "Marquee", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 138), LayoutOrder = 2 }, f)
	for k = 1, 3 do
		local lit = k == 2
		local c = new("Frame", {
			Name = "Poster", BackgroundColor3 = lit and C.superficie3 or C.superficie2,
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5 + (k - 2) * 0.31, 0, 0.5, 0),
			Size = UDim2.new(0, 132, 0, lit and 126 or 108), Rotation = (k - 2) * 5, ZIndex = lit and 3 or 2,
		}, marquee)
		corner(c, 12)
		new("UIStroke", { Color = GOLD, Thickness = lit and 2 or 1.2, Transparency = lit and 0.1 or 0.6 }, c)
		new("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(255, 236, 214), rgb(150, 132, 120)) }, c)
		-- un camino en zigzag en el cartel
		local x, y, up = 14, 70, true
		for s = 1, 4 do
			local run = 24
			local nx, ny = x + run, y + (up and -run or run)
			new("Frame", {
				Name = "Path", BorderSizePixel = 0, BackgroundColor3 = lit and LINE or rgb(140, 110, 90),
				AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset((x + nx) / 2, (y + ny) / 2),
				Size = UDim2.fromOffset(run * 1.414 + 5, 5), Rotation = up and -45 or 45, ZIndex = c.ZIndex,
			}, c)
			x, y, up = nx, ny, not up
			if s == 4 and lit then
				new("Frame", {
					Name = "Head", BorderSizePixel = 0, BackgroundColor3 = LINE, AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(9, 9), ZIndex = c.ZIndex,
				}, c)
			end
		end
		new("TextLabel", {
			BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 11,
			TextColor3 = lit and GOLD_L or rgb(170, 150, 128), Text = lit and "TU NIVEL AQUÍ" or "PRÓXIMAMENTE",
			Size = UDim2.new(1, 0, 0, 16), Position = UDim2.new(0, 0, 1, -24), ZIndex = c.ZIndex,
		}, c)
	end
	UI.text(f, {
		text = "Crea tu nivel en el Editor, verifícalo y envíalo a revisión: los aprobados se publican aquí para todos.",
		size = 14, tone = "inkSoft", order = 3, height = 44, wrap = true,
	})
	if home.navButtons and home.navButtons.editor then
		local toEditor = UI.tile(f, {
			name = "ToEditor", icon = "🛠️", text = "Crear en el Editor", tint = "butter", layout = "row", order = 4,
			width = UDim2.new(1, 0, 0, 54), radius = 16, textSize = 19, iconSize = 20, shine = false,
			onClick = function()
				home.showTab("editor")
			end,
		})
		UISkin.skinTile(toEditor, "secundario", "editor")
	end
end

local function dressTabs(home, UI)
	-- Comunidad y Récords: listas más anchas, sin su fondo, dentro del
	-- panel principal del paquete (filete dorado y tachuelas).
	for _, panel in ipairs({ home.menuFrame, home.recordsList }) do
		if panel then
			panel.Size = UDim2.new(1, -40, 1, -8)
			panel.Position = UDim2.new(0.5, 0, 0, 4)
			new("UISizeConstraint", { MaxSize = Vector2.new(720, math.huge) }, panel)
			bare(UI, panel)
			local pad = panel:FindFirstChildOfClass("UIPadding")
			if pad then
				pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 34), UDim.new(0, 34)
				pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 28), UDim.new(0, 28)
			end
			UISkin.frame(panel, "panel_principal", { z = 0 })
		end
	end
	profileColumns(home, UI)
	communityArt(home, UI)
	-- El Perfil crecía hacia abajo sin límite y quedaba bajo la barra.
	if home.profileCard and home.profileTab then
		local scroll = new("ScrollingFrame", {
			Name = "ProfileScroll", BackgroundTransparency = 1, BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 5, ScrollBarImageColor3 = GOLD,
		}, home.profileTab)
		-- aire arriba y abajo para la sombra del panel
		new("UIPadding", { PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 18) }, scroll)
		home.profileCard.Parent = scroll
		bare(UI, home.profileCard)
		local pad = home.profileCard:FindFirstChildOfClass("UIPadding")
		if pad then
			pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 36), UDim.new(0, 36)
			pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 30), UDim.new(0, 30)
		end
		UISkin.frame(home.profileCard, "panel_principal", { z = 0 })
	end
	-- El Editor (sus paneles los arma EditorHome): filo de oro.
	local function edge(panel)
		if panel then
			goldStroke(UI, panel:FindFirstChildOfClass("UIStroke"), 0.45, 1.5)
		end
	end
	if home.editorTab then
		for _, child in ipairs(home.editorTab:GetChildren()) do
			if child:IsA("GuiObject") then
				edge(child)
			end
		end
		home.editorTab.ChildAdded:Connect(function(child)
			if child:IsA("GuiObject") then
				task.defer(edge, child)
			end
		end)
	end
end

function MenuArt.dress(home, deps)
	local UI = deps.UI
	buildBackdrop(home)
	dressTopBar(home, UI, deps.back)
	dressNav(home, UI)
	fitStage(home)
	dressTabs(home, UI)
end

return MenuArt
