--[[
	MenuArt (13/11/2026) — FASE 9 del plan del editor: EL MENÚ PRINCIPAL.

	El dueño: "mejora brutalmente y rediseña el menú donde sale perfil,
	niveles y eso; algo llamativo, bonito y bien trabajado", y al revisar
	con Play: "además de encontrar fallos, es rediseñar o mejorar
	notablemente el arte de cada interfaz". Antes: fondo gris lila con
	discos que flotaban, pestañas de colores sueltos, y el Perfil se metía
	debajo de la barra en pantallas bajas.

	Ahora el menú es la SALA DE MEZCLAS de la cabaña, de noche, en nogal y
	latón (lo que le gusta: Ofertas, Donar, la tarjeta del lobby):
	- Fondo vivo: pared de tablas de nogal con vetas, una luz cálida que cae
	  de arriba, LA LÍNEA del juego trazando su zigzag sobre su camino (se
	  dibuja, llega, se apaga y vuelve), chispas de latón que suben como
	  luciérnagas y un ecualizador que late al pie. Todo tenue: el contenido
	  manda. Solo se anima con el menú a la vista.
	- Tu placa arriba a la izquierda (cara con aro de latón, nombre) y
	  "Plaza" en latón.
	- La barra de pestañas es una consola: teclas de nogal, la elegida
	  encendida en latón con su piloto.
	- El escenario mide justo el hueco entre la placa y la consola: nada
	  queda debajo de la barra (el Perfil, además, se desplaza).

	MenuArt.dress(home, deps) se llama una vez desde LineClient, cuando ya
	existen la barra de arriba, las pestañas y el botón Plaza. Deja
	home.paintNav(tab) para que showTab encienda la tecla elegida.
]]

local RunService = game:GetService("RunService")

local MenuArt = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local WALNUT, WALNUT_D = rgb(66, 45, 31), rgb(36, 24, 17)
local BRASS, BRASS_L = rgb(217, 164, 65), rgb(255, 214, 120)
local CREAM, LINE, ROAD = rgb(242, 234, 216), rgb(232, 87, 74), rgb(12, 8, 6)
local BASE = rgb(30, 21, 16)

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

local function fadeY(p, top, bottom)
	return new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new(top, bottom),
	}, p)
end

-- Fija el color de un trazo aunque estuviera atado al tema (UI.bind).
local function brassStroke(UI, s, transparency, thickness)
	if not s then
		return
	end
	UI.bind(s, function()
		s.Color = BRASS
		s.Transparency = transparency or 0.4
		s.Thickness = thickness or s.Thickness
	end)
end

----------------------------------------------------------------------
-- El fondo
----------------------------------------------------------------------

local function buildBackdrop(home)
	local root = home.homeFrame
	-- Lo de antes (discos que flotaban) se apaga; el color de fondo lo
	-- sigue poniendo el nivel elegido (tenido hacia el nogal, ver onTheme).
	home.backdrop.Visible = false
	root.BackgroundColor3 = BASE
	home.homeShade.Color = ColorSequence.new(rgb(255, 255, 255), rgb(120, 120, 120))

	local art = new("Frame", {
		Name = "MenuArt", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
		ZIndex = 0, ClipsDescendants = true,
	}, root)

	-- La luz cálida que cae de arriba (una lámpara sobre la mesa).
	local lamp = new("Frame", {
		Name = "Lamp", BorderSizePixel = 0, BackgroundColor3 = rgb(255, 196, 120),
		BackgroundTransparency = 0, Size = UDim2.new(1, 0, 0.55, 0), ZIndex = 0,
	}, art)
	new("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.86),
			NumberSequenceKeypoint.new(0.5, 0.95),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, lamp)

	-- Las tablas: juntas horizontales con su filo de luz, y vetas sueltas.
	local planks = new("Frame", { Name = "Planks", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 0 }, art)
	for i = 1, 7 do
		local y = i / 8
		new("Frame", {
			Name = "Seam", BorderSizePixel = 0, BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 0.55,
			Position = UDim2.new(0, 0, y, 0), Size = UDim2.new(1, 0, 0, 2), ZIndex = 0,
		}, planks)
		new("Frame", {
			Name = "Edge", BorderSizePixel = 0, BackgroundColor3 = rgb(255, 222, 180), BackgroundTransparency = 0.93,
			Position = UDim2.new(0, 0, y, 2), Size = UDim2.new(1, 0, 0, 1), ZIndex = 0,
		}, planks)
	end
	local grain = Random.new(13)
	for _ = 1, 26 do
		local streak = new("Frame", {
			Name = "Grain", BorderSizePixel = 0, BackgroundColor3 = rgb(255, 222, 180),
			BackgroundTransparency = grain:NextNumber(0.95, 0.975),
			Position = UDim2.new(grain:NextNumber(-0.1, 0.9), 0, grain:NextNumber(0, 1), 0),
			Size = UDim2.new(grain:NextNumber(0.08, 0.3), 0, 0, 1), ZIndex = 0,
		}, planks)
		new("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, streak)
	end

	-- La línea y su camino, en su capa (se rehacen al cambiar el tamaño).
	local track = new("Frame", { Name = "Track", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 0 }, art)
	-- El ecualizador al pie.
	local eq = new("Frame", { Name = "Equalizer", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 0 }, art)
	-- Las chispas.
	local sparksLayer = new("Frame", { Name = "Sparks", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 0 }, art)

	-- Viñeta: los bordes más oscuros, para centrar la mirada.
	for _, v in ipairs({
		{ UDim2.new(0, 0, 0, 0), UDim2.new(0.22, 0, 1, 0), 0 },
		{ UDim2.new(0.78, 0, 0, 0), UDim2.new(0.22, 0, 1, 0), 180 },
		{ UDim2.new(0, 0, 0.8, 0), UDim2.new(1, 0, 0.2, 0), 270 },
	}) do
		local f = new("Frame", {
			Name = "Vignette", BorderSizePixel = 0, BackgroundColor3 = rgb(0, 0, 0),
			Position = v[1], Size = v[2], ZIndex = 0,
		}, art)
		new("UIGradient", { Rotation = v[3], Transparency = NumberSequence.new(0.45, 1) }, f)
	end

	------------------------------------------------------------------
	-- La línea: puntos en zigzag a 45°, de borde a borde
	------------------------------------------------------------------
	local line = { segs = {}, road = {}, points = {}, lengths = {}, total = 0, t = 0 }
	local head = new("Frame", {
		Name = "Head", BorderSizePixel = 0, BackgroundColor3 = LINE, AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(13, 13), ZIndex = 0,
	}, track)
	new("UIStroke", { Color = rgb(255, 196, 160), Thickness = 1, Transparency = 0.5 }, head)

	local function layoutLine()
		for _, f in ipairs(line.segs) do
			f:Destroy()
		end
		for _, f in ipairs(line.road) do
			f:Destroy()
		end
		table.clear(line.segs)
		table.clear(line.road)
		table.clear(line.points)
		table.clear(line.lengths)
		local size = art.AbsoluteSize
		if size.X < 10 or size.Y < 10 then
			return
		end
		-- Escalones de 45°: cada tramo avanza `step` en x y sube o baja lo
		-- mismo; la altura sale de la pantalla (cabe en un móvil apaisado).
		local amp = math.clamp(size.Y * 0.09, 26, 70)
		local baseY = size.Y * 0.66
		local x, up = -amp * 2, true
		local y = baseY + amp / 2
		table.insert(line.points, Vector2.new(x, y))
		local rng = Random.new(5)
		while x < size.X + amp * 2 do
			-- cuánto cabe hacia donde va, sin salir de su franja; si cabe
			-- poco, gira antes (siempre a 45°, como la línea del juego)
			local room = up and (y - (baseY - amp)) or ((baseY + amp) - y)
			if room < amp * 0.6 then
				up = not up
				room = up and (y - (baseY - amp)) or ((baseY + amp) - y)
			end
			local run = room * rng:NextNumber(0.55, 1)
			x += run
			y += up and -run or run
			table.insert(line.points, Vector2.new(x, y))
			up = not up
		end
		line.total = 0
		for i = 1, #line.points - 1 do
			local a, b = line.points[i], line.points[i + 1]
			local d = b - a
			local len = d.Magnitude
			line.lengths[i] = len
			line.total += len
			local mid = (a + b) / 2
			local angle = math.deg(math.atan2(d.Y, d.X))
			-- El camino: una franja oscura y ancha bajo la línea.
			local road = new("Frame", {
				Name = "Road", BorderSizePixel = 0, BackgroundColor3 = ROAD, BackgroundTransparency = 0.86,
				AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(mid.X, mid.Y),
				Size = UDim2.fromOffset(len + 18, 18), Rotation = angle, ZIndex = 0,
			}, track)
			table.insert(line.road, road)
			local seg = new("Frame", {
				Name = "Seg", BorderSizePixel = 0, BackgroundColor3 = LINE, BackgroundTransparency = 0.25,
				AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(0, 9), Rotation = angle, ZIndex = 0,
			}, track)
			table.insert(line.segs, seg)
		end
		line.t = 0
	end
	art:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutLine)
	task.defer(layoutLine)

	-- Avanza la línea: se dibuja tramo a tramo; al llegar, espera y se
	-- desvanece, y vuelve a empezar.
	local SPEED, HOLD, FADE = 90, 1.6, 1.2
	local function stepLine(dt)
		if line.total <= 0 then
			return
		end
		line.t += dt
		local drawTime = line.total / SPEED
		local alpha = 0
		local dist = line.t * SPEED
		if line.t > drawTime + HOLD then
			alpha = math.clamp((line.t - drawTime - HOLD) / FADE, 0, 1)
			if alpha >= 1 then
				line.t = 0
				dist = 0
				alpha = 0
			end
		end
		dist = math.min(dist, line.total)
		local acc = 0
		local headAt = line.points[1]
		for i, seg in ipairs(line.segs) do
			local a, b = line.points[i], line.points[i + 1]
			local len = line.lengths[i]
			local shown = math.clamp(dist - acc, 0, len)
			if shown > 0 then
				local dir = (b - a) / len
				local tip = a + dir * shown
				local mid = (a + tip) / 2
				seg.Position = UDim2.fromOffset(mid.X, mid.Y)
				-- +9: el tramo pisa la esquina, como la línea del juego
				seg.Size = UDim2.fromOffset(shown + 9, 9)
				seg.Visible = true
				if shown < len then
					headAt = tip
				else
					headAt = b
				end
			else
				seg.Visible = false
			end
			seg.BackgroundTransparency = 0.25 + 0.75 * alpha
			acc += len
		end
		head.Position = UDim2.fromOffset(headAt.X, headAt.Y)
		head.BackgroundTransparency = alpha
		head.Visible = dist > 0
	end

	------------------------------------------------------------------
	-- El ecualizador
	------------------------------------------------------------------
	local bars = {}
	local BARS = 34
	for i = 1, BARS do
		local b = new("Frame", {
			Name = "Bar", BorderSizePixel = 0, BackgroundColor3 = BRASS, BackgroundTransparency = 0.68,
			AnchorPoint = Vector2.new(0, 1), ZIndex = 0,
		}, eq)
		fadeY(b, 1, 0.1)
		bars[i] = { frame = b, h = 0, goal = 0 }
	end
	local beatAt, nextGoal = 0, 0
	local eqRng = Random.new(21)
	local function stepEq(dt, now)
		local size = art.AbsoluteSize
		local w = size.X / BARS
		local maxH = math.clamp(size.Y * 0.16, 40, 130)
		if now >= nextGoal then
			nextGoal = now + 0.16
			local beat = now - beatAt > 0.5
			if beat then
				beatAt = now
			end
			for i, bar in ipairs(bars) do
				-- más alto en el centro, como una canción con graves
				local shape = 0.55 + 0.45 * math.sin(math.pi * i / (BARS + 1))
				bar.goal = (eqRng:NextNumber(0.15, beat and 1 or 0.7)) * shape
			end
		end
		for i, bar in ipairs(bars) do
			bar.h += (bar.goal - bar.h) * math.min(1, dt * 9)
			bar.frame.Position = UDim2.fromOffset((i - 1) * w + 2, size.Y)
			bar.frame.Size = UDim2.fromOffset(math.max(2, w - 4), math.floor(bar.h * maxH))
		end
	end

	------------------------------------------------------------------
	-- Las chispas (luciérnagas de latón)
	------------------------------------------------------------------
	local sparks = {}
	local sparkRng = Random.new(3)
	local function resetSpark(s, anywhere)
		s.x = sparkRng:NextNumber(0, 1)
		s.y = anywhere and sparkRng:NextNumber(0, 1) or 1.05
		s.speed = sparkRng:NextNumber(0.025, 0.06)
		s.sway = sparkRng:NextNumber(0, math.pi * 2)
		s.flicker = sparkRng:NextNumber(1.5, 3.5)
		local side = sparkRng:NextInteger(2, 4)
		s.frame.Size = UDim2.fromOffset(side, side)
	end
	for _ = 1, 18 do
		local f = new("Frame", {
			Name = "Spark", BorderSizePixel = 0, BackgroundColor3 = BRASS_L, AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 0,
		}, sparksLayer)
		local s = { frame = f }
		resetSpark(s, true)
		table.insert(sparks, s)
	end
	local function stepSparks(dt, now)
		for _, s in ipairs(sparks) do
			s.y -= s.speed * dt
			if s.y < -0.05 then
				resetSpark(s, false)
			end
			local x = s.x + math.sin(now * 0.6 + s.sway) * 0.012
			s.frame.Position = UDim2.fromScale(x, s.y)
			s.frame.BackgroundTransparency = 0.35 + 0.5 * (0.5 + 0.5 * math.sin(now * s.flicker + s.sway))
		end
	end

	-- Solo se anima con el menú a la vista.
	RunService.RenderStepped:Connect(function(dt)
		if not root.Visible then
			return
		end
		local now = os.clock()
		stepLine(dt)
		stepEq(dt, now)
		stepSparks(dt, now)
	end)

	return art
end

----------------------------------------------------------------------
-- Arriba: tu placa y "Plaza"
----------------------------------------------------------------------

local function dressTopBar(home, UI, back)
	local bar = home.topBar
	local plaque = new("Frame", {
		Name = "Plaque", BackgroundColor3 = WALNUT, BorderSizePixel = 0,
		Position = UDim2.new(0, -6, 0, -2), Size = UDim2.new(0, 300, 0, 60), ZIndex = 0,
	}, bar)
	corner(plaque, 30)
	new("UIStroke", { Color = BRASS, Thickness = 1.5, Transparency = 0.1 }, plaque)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(255, 236, 214), rgb(150, 132, 120)) }, plaque)
	brassStroke(UI, home.avatar:FindFirstChildOfClass("UIStroke"), 0, 2)
	home.nameLabel.TextColor3 = CREAM
	-- La placa mide lo que su texto.
	local function fit()
		local w = math.max(home.nameLabel.TextBounds.X, home.playersLabel.TextBounds.X)
		-- 60 hasta el texto + el texto + aire a la derecha
		plaque.Size = UDim2.new(0, math.clamp(w + 60 + 40, 180, 440), 0, 60)
	end
	home.nameLabel:GetPropertyChangedSignal("TextBounds"):Connect(fit)
	home.playersLabel:GetPropertyChangedSignal("TextBounds"):Connect(fit)
	fit()
	if back then
		UI.retint(back, "butter")
	end
	-- Los botones de Roblox (menú, chat, micro) viven arriba a la izquierda
	-- y tapaban la placa: va justo a su derecha (GuiService.TopbarInset es
	-- el hueco que dejan libre; el HUD ignora el inset, así que son las
	-- mismas coordenadas).
	local GuiService = game:GetService("GuiService")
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
-- La consola de pestañas
----------------------------------------------------------------------

local function dressNav(home, UI)
	local bar = home.navBar
	UI.bind(bar, function()
		bar.BackgroundColor3 = WALNUT_D
		bar.BackgroundTransparency = 0.02
	end)
	brassStroke(UI, bar:FindFirstChildOfClass("UIStroke"), 0.25, 1.5)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(255, 230, 200), rgb(130, 120, 110)) }, bar)

	local leds = {}
	for id, button in pairs(home.navButtons) do
		local led = new("Frame", {
			Name = "Led", BorderSizePixel = 0, BackgroundColor3 = BRASS_L, AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, 5), Size = UDim2.new(0.42, 0, 0, 3), Visible = false, ZIndex = 3,
		}, button)
		corner(led, 2)
		new("UIStroke", { Color = BRASS, Thickness = 2, Transparency = 0.55 }, led)
		leds[id] = led
		UI.retint(button, "walnut")
	end

	function home.paintNav(name)
		for id, button in pairs(home.navButtons) do
			local on = id == name
			UI.retint(button, on and "butter" or "walnut")
			if leds[id] then
				leds[id].Visible = on
			end
		end
	end
end

----------------------------------------------------------------------
-- El escenario entre la placa y la consola
----------------------------------------------------------------------

local function fitStage(home)
	local root = home.homeFrame
	local function fit()
		local rootY = root.AbsolutePosition.Y
		local top = home.topBar.AbsolutePosition.Y + home.topBar.AbsoluteSize.Y - rootY + 12
		local navTop = home.navBar.AbsolutePosition.Y - rootY
		if root.AbsoluteSize.Y < 10 or navTop <= top then
			return
		end
		local h = math.max(140, navTop - 14 - top)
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
		brassStroke(UI, home.profileAvatar:FindFirstChildOfClass("UIStroke"), 0, 3)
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
			Name = "Poster", BackgroundColor3 = lit and rgb(70, 48, 33) or rgb(50, 35, 25),
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5 + (k - 2) * 0.31, 0, 0.5, 0),
			Size = UDim2.new(0, 132, 0, lit and 126 or 108), Rotation = (k - 2) * 5, ZIndex = lit and 3 or 2,
		}, marquee)
		corner(c, 12)
		new("UIStroke", { Color = BRASS, Thickness = lit and 2 or 1.2, Transparency = lit and 0.1 or 0.6 }, c)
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
			TextColor3 = lit and BRASS_L or rgb(170, 150, 128), Text = lit and "TU NIVEL AQUÍ" or "PRÓXIMAMENTE",
			Size = UDim2.new(1, 0, 0, 16), Position = UDim2.new(0, 0, 1, -24), ZIndex = c.ZIndex,
		}, c)
	end
	UI.text(f, {
		text = "Crea tu nivel en el Editor, verifícalo y envíalo a revisión: los aprobados se publican aquí para todos.",
		size = 14, tone = "inkSoft", order = 3, height = 44, wrap = true,
	})
	if home.navButtons and home.navButtons.editor then
		UI.tile(f, {
			name = "ToEditor", icon = "🛠️", text = "Crear en el Editor", tint = "butter", layout = "row", order = 4,
			width = UDim2.new(1, 0, 0, 54), radius = 16, textSize = 19, iconSize = 20, shine = false,
			onClick = function()
				home.showTab("editor")
			end,
		})
	end
end

local function dressTabs(home, UI)
	-- Paneles más anchos (cabe más: nombres largos de los récords) y
	-- opacos (la línea del fondo no se transparenta detrás del texto).
	for _, panel in ipairs({ home.menuFrame, home.recordsList }) do
		if panel then
			panel.Size = UDim2.new(1, -32, 1, 0)
			new("UISizeConstraint", { MaxSize = Vector2.new(640, math.huge) }, panel)
			panel.BackgroundTransparency = 0
		end
	end
	if home.profileCard then
		home.profileCard.BackgroundTransparency = 0
	end
	profileColumns(home, UI)
	communityArt(home, UI)
	-- El Perfil crecía hacia abajo sin límite y quedaba bajo la barra.
	if home.profileCard and home.profileTab then
		local scroll = new("ScrollingFrame", {
			Name = "ProfileScroll", BackgroundTransparency = 1, BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 5, ScrollBarImageColor3 = BRASS,
		}, home.profileTab)
		new("UIPadding", { PaddingBottom = UDim.new(0, 10) }, scroll)
		home.profileCard.Parent = scroll
	end
	-- Los paneles grandes de cada pestaña llevan filo de latón.
	local function edge(panel)
		if panel then
			brassStroke(UI, panel:FindFirstChildOfClass("UIStroke"), 0.45, 1.5)
			-- opaco: la línea del fondo no pasa por detrás del texto
			if panel:IsA("GuiObject") and panel.BackgroundTransparency < 0.5 then
				panel.BackgroundTransparency = 0
			end
		end
	end
	edge(home.menuFrame)
	edge(home.recordsList)
	edge(home.profileCard)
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
