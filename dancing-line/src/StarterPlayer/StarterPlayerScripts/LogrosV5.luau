--[[
	LogrosV5 (18/11/2026) — LA SALA DE TROFEOS.

	El dueño: "cuando entro a logros desde la página principal, el menú
	está reciclado con el de la tienda y se ve realmente mal: hay que
	diseñar uno nuevo". Antes era la cabaña de la tienda en modo "logros".

	Arte de la cabaña (el mismo de los menús v3 y la Premium): pared de
	tablones, el cartel colgado, placas de madera con filo de oro, medallas
	de bronce, plata y oro (según el premio), el trofeo, el candado de los
	secretos y el sello verde de "HECHO". Rótulos con la fuente del juego
	(BitmapText): crema; latón solo en el recuento (es un récord).

	    LogrosV5.abrir({ lista = fn() -> { { def, done, cur, goal } } })
	    LogrosV5.cerrar()
]]

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local ContextActionService = game:GetService("ContextActionService")
local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local KitV4 = Modules:WaitForChild("KitV4")
local I = require(KitV4:WaitForChild("IdsV5"))
local BT = require(KitV4:WaitForChild("BitmapText"))
local Skins = require(Modules:WaitForChild("Skins"))
local J = require(Modules:WaitForChild("UIv3"):WaitForChild("JuegoConfig"))
local IMG = J.Imagenes or {}

local LogrosV5 = {}

local NUNITO = "rbxasset://fonts/families/Nunito.json"
local CREMA, NEUTRO, NEUTRO2 = Color3.fromHex("#EFE3C8"), Color3.fromHex("#CBBFA9"), Color3.fromHex("#8F8574")
local ORO, VERDE, TINTA = Color3.fromHex("#E2B04A"), Color3.fromHex("#7CC36A"), Color3.fromHex("#2A1D15")

local abierto = nil

local function tw(o, t, props)
	local x = TweenService:Create(o, TweenInfo.new(t, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
	x:Play()
	return x
end

local function img(padre, imagen, x, y, w, h, z, ancla)
	local o = Instance.new("ImageLabel")
	o.BackgroundTransparency = 1
	o.Image = imagen or ""
	o.ScaleType = Enum.ScaleType.Fit
	o.AnchorPoint = ancla or Vector2.new(0.5, 0.5)
	o.Position = UDim2.fromOffset(x, y)
	o.Size = UDim2.fromOffset(w, h)
	o.ZIndex = z or 3
	o.Parent = padre
	return o
end

local function texto(padre, s, x, y, w, h, tam, peso, col, alin, z)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Text = s
	t.FontFace = Font.new(NUNITO, peso or Enum.FontWeight.SemiBold)
	t.TextSize = tam
	t.TextColor3 = col or NEUTRO
	t.TextXAlignment = alin or Enum.TextXAlignment.Left
	t.TextYAlignment = Enum.TextYAlignment.Center
	t.Position = UDim2.fromOffset(x, y)
	t.Size = UDim2.fromOffset(w, h)
	t.TextWrapped = true
	t.ZIndex = z or 4
	t.Parent = padre
	return t
end

local function miles(n)
	local s = tostring(math.floor(n or 0)):reverse():gsub("(%d%d%d)", "%1 "):reverse()
	return (s:gsub("^ ", ""))
end

-- La medalla de un logro: por lo que da (oro los grandes).
local function medalla(def)
	local r = def.reward or 0
	if r >= 300 then
		return IMG.arte_medalla_oro
	elseif r >= 150 then
		return IMG.arte_medalla_plata
	end
	return IMG.arte_medalla_bronce
end

local function boton(padre, base, x, y, w, h, z, alPulsar)
	local b = Instance.new("ImageButton")
	b.BackgroundTransparency = 1
	b.Image = I[base .. "_normal"] or ""
	b.PressedImage = I[base .. "_presionado"] or ""
	b.ScaleType = Enum.ScaleType.Fit
	b.AnchorPoint = Vector2.new(0.5, 0.5)
	b.Position = UDim2.fromOffset(x, y)
	b.Size = UDim2.fromOffset(w, h)
	b.ZIndex = z or 5
	b.Parent = padre
	b.Activated:Connect(alPulsar)
	return b
end

function LogrosV5.cerrar()
	local a = abierto
	if not a then
		return
	end
	abierto = nil
	pcall(function()
		ContextActionService:UnbindAction("CerrarLogrosV5")
	end)
	tw(a.blur, 0.2, { Size = 0 })
	task.delay(0.22, function()
		a.blur:Destroy()
	end)
	a.gui:Destroy()
	if a.alCerrar then
		a.alCerrar()
	end
end

function LogrosV5.abierto()
	return abierto ~= nil
end

function LogrosV5.abrir(deps)
	if abierto then
		return
	end
	deps = deps or {}
	local player = Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name = "LogrosV5"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 30
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = player:WaitForChild("PlayerGui")
	local blur = Instance.new("BlurEffect")
	blur.Name = "LogrosV5Blur"
	blur.Size = 0
	blur.Parent = Lighting
	tw(blur, 0.3, { Size = 14 })
	abierto = { gui = gui, blur = blur, alCerrar = deps.alCerrar }

	-- el fondo: oscuro y la pared de tablones, apenas
	local velo = Instance.new("Frame")
	velo.BackgroundColor3 = Color3.fromHex("#0E0B09")
	velo.BackgroundTransparency = 0.12
	velo.BorderSizePixel = 0
	velo.Size = UDim2.fromScale(1, 1)
	velo.Active = true
	velo.Parent = gui
	local pared = Instance.new("ImageLabel")
	pared.BackgroundTransparency = 1
	pared.Image = IMG.pared or ""
	pared.ScaleType = Enum.ScaleType.Tile
	pared.TileSize = UDim2.fromOffset(512, 512)
	pared.ImageTransparency = 0.55
	pared.Size = UDim2.fromScale(1, 1)
	pared.Parent = velo

	local m = Instance.new("Frame")
	m.Name = "Marco"
	m.BackgroundTransparency = 1
	m.AnchorPoint = Vector2.new(0.5, 0.5)
	m.Position = UDim2.fromScale(0.5, 0.5)
	m.Size = UDim2.fromOffset(1920, 1080)
	m.Parent = gui
	local esc = Instance.new("UIScale")
	esc.Parent = m
	local function ajustar()
		local s = gui.AbsoluteSize
		if s.X > 0 then
			esc.Scale = math.min(s.X / 1920, s.Y / 1080)
		end
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(ajustar)
	ajustar()

	-- el cartel colgado y cerrar
	img(m, IMG.arte_cartel, 960, 114, 397, 228, 3)
	local titulo = BT.crear(m, "LOGROS", { alto = 46, estilo = "crema", alin = "centro", pos = UDim2.fromOffset(960, 150), maxAncho = 300 })
	titulo.ZIndex = 4
	local cerrarB = boton(m, "p_disco_cerrar", 1810, 100, 104, 104, 6, LogrosV5.cerrar)
	cerrarB.Name = "Cerrar"
	ContextActionService:BindAction("CerrarLogrosV5", function(_, estado)
		if estado == Enum.UserInputState.Begin then
			LogrosV5.cerrar()
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.KeyCode.ButtonB)

	local lista = deps.lista and deps.lista() or {}
	local hechos, notasGanadas = 0, 0
	for _, a in ipairs(lista) do
		if a.done then
			hechos += 1
			notasGanadas += a.def.reward or 0
		end
	end

	-- LA COLUMNA: el trofeo y cuántos llevas
	img(m, IMG.arte_trofeo, 330, 370, 230, 264, 3)
	local cuenta = BT.crear(m, string.format("%d / %d", hechos, #lista), { alto = 62, estilo = "laton", alin = "centro", pos = UDim2.fromOffset(330, 560), maxAncho = 380 })
	cuenta.ZIndex = 4
	texto(m, "logros conseguidos", 130, 600, 400, 34, 26, Enum.FontWeight.SemiBold, NEUTRO, Enum.TextXAlignment.Center)
	local BW, BH = 360, 34
	img(m, I.r_progreso_marco, 330, 660, BW, BH, 4).ScaleType = Enum.ScaleType.Stretch
	local clip = Instance.new("Frame")
	clip.BackgroundTransparency = 1
	clip.ClipsDescendants = true
	clip.AnchorPoint = Vector2.new(0, 0.5)
	clip.Position = UDim2.fromOffset(330 - BW / 2, 660)
	clip.Size = UDim2.fromOffset(0, BH)
	clip.ZIndex = 5
	clip.Parent = m
	local relleno = img(clip, I.r_progreso_relleno, BW / 2, BH / 2, BW, BH, 5)
	relleno.ScaleType = Enum.ScaleType.Stretch
	local INI, FIN = 22 / 540, 1 - 22 / 540
	local f = #lista > 0 and (INI + (FIN - INI) * hechos / #lista) or 0
	tw(clip, 0.6, { Size = UDim2.fromOffset(BW * f, BH) })
	texto(m, "♪ " .. miles(notasGanadas) .. " ganadas con logros", 130, 700, 400, 34, 24, Enum.FontWeight.Bold, ORO, Enum.TextXAlignment.Center)

	-- los filtros
	local filtro = "todos"
	local pills = {}
	local pintarLista
	for k, fdef in ipairs({ { "todos", "Todos" }, { "curso", "En curso" }, { "hechos", "Conseguidos" } }) do
		local b = Instance.new("ImageButton")
		b.Name = "Filtro_" .. fdef[1]
		b.BackgroundTransparency = 1
		b.ScaleType = Enum.ScaleType.Stretch
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.Position = UDim2.fromOffset(330, 790 + (k - 1) * 82)
		b.Size = UDim2.fromOffset(330, 66)
		b.ZIndex = 5
		b.Parent = m
		local l = texto(b, fdef[2], 0, 0, 330, 66, 28, Enum.FontWeight.Bold, CREMA, Enum.TextXAlignment.Center, 6)
		l.Size = UDim2.fromScale(1, 1)
		pills[fdef[1]] = { b = b, l = l }
		b.Activated:Connect(function()
			filtro = fdef[1]
			pintarLista()
		end)
	end

	-- LA LISTA: placas de madera en dos columnas
	local sc = Instance.new("ScrollingFrame")
	sc.Name = "Lista"
	sc.BackgroundTransparency = 1
	sc.BorderSizePixel = 0
	sc.Position = UDim2.fromOffset(600, 250)
	sc.Size = UDim2.fromOffset(1270, 790)
	sc.CanvasSize = UDim2.new()
	sc.AutomaticCanvasSize = Enum.AutomaticSize.Y
	sc.ScrollBarThickness = 10
	sc.ScrollBarImageColor3 = ORO
	sc.ScrollingDirection = Enum.ScrollingDirection.Y
	sc.ZIndex = 4
	sc.Parent = m
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 6)
	pad.PaddingLeft = UDim.new(0, 6)
	pad.Parent = sc
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromOffset(615, 168)
	grid.CellPadding = UDim2.fromOffset(18, 16)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = sc

	local function tarjeta(a, orden)
		local def = a.def
		local oculto = def.secret and not a.done
		local c = Instance.new("ImageLabel")
		c.Name = def.id
		c.BackgroundTransparency = 1
		c.Image = IMG.placa_peq or ""
		c.ScaleType = Enum.ScaleType.Slice
		c.SliceCenter = Rect.new(34, 34, 274, 114)
		c.SliceScale = 0.7
		c.ImageColor3 = a.done and Color3.new(1, 1, 1) or Color3.fromRGB(196, 188, 178)
		c.LayoutOrder = orden
		c.ZIndex = 4
		c.Parent = sc
		-- la medalla (apagada si aún no; candado si es secreto)
		local med = img(c, oculto and IMG.arte_candado or medalla(def), 78, 84, 104, 122, 5)
		if not a.done and not oculto then
			med.ImageColor3 = Color3.fromRGB(120, 112, 104)
			med.ImageTransparency = 0.15
		end
		texto(c, oculto and "Logro secreto" or def.name, 146, 20, 330, 34, 28, Enum.FontWeight.Bold, a.done and CREMA or Color3.fromHex("#E6D9BE"), nil, 5)
		texto(c, oculto and "¿Qué será? Explora el parque, sus animales y sus secretos." or def.desc, 146, 54, 440, 48, 20, Enum.FontWeight.SemiBold, NEUTRO, nil, 5)
		-- el premio
		local premio = "♪ " .. miles(def.reward or 0)
		local skin = def.skin and Skins.byId(def.skin)
		texto(c, premio, 455, 18, 140, 34, 26, Enum.FontWeight.Bold, ORO, Enum.TextXAlignment.Right, 5)
		if skin then
			texto(c, "+ " .. skin.name, 395, 46, 200, 24, 18, Enum.FontWeight.SemiBold, ORO, Enum.TextXAlignment.Right, 5)
		end
		if a.done then
			local sello = img(c, IMG.sello_tinta_verde, 540, 112, 96, 96, 6)
			sello.Rotation = -12
			local st = texto(sello, "HECHO", 0, 0, 96, 96, 20, Enum.FontWeight.Heavy, VERDE, Enum.TextXAlignment.Center, 7)
			st.Size = UDim2.fromScale(1, 1)
			texto(c, "¡Conseguido!", 146, 112, 300, 30, 22, Enum.FontWeight.Bold, VERDE, nil, 5)
		else
			-- la barra de progreso
			local track = Instance.new("Frame")
			track.BackgroundColor3 = Color3.fromHex("#1B130D")
			track.BorderSizePixel = 0
			track.Position = UDim2.fromOffset(146, 118)
			track.Size = UDim2.fromOffset(310, 16)
			track.ZIndex = 5
			track.Parent = c
			local cr = Instance.new("UICorner")
			cr.CornerRadius = UDim.new(1, 0)
			cr.Parent = track
			local fill = Instance.new("Frame")
			fill.BackgroundColor3 = ORO
			fill.BorderSizePixel = 0
			fill.Size = UDim2.fromScale(a.goal > 0 and math.clamp(a.cur / a.goal, 0, 1) or 0, 1)
			fill.ZIndex = 6
			fill.Parent = track
			local cr2 = cr:Clone()
			cr2.Parent = fill
			texto(c, oculto and "?" or string.format("%s / %s", miles(a.cur), miles(a.goal)), 466, 110, 130, 32, 22, Enum.FontWeight.Bold, NEUTRO, Enum.TextXAlignment.Right, 5)
		end
	end

	pintarLista = function()
		for k, p in pairs(pills) do
			local on = k == filtro
			p.b.Image = on and (I.p_pestana_activa or "") or (I.p_selector_fondo or "")
			p.l.TextColor3 = on and TINTA or CREMA
		end
		for _, ch in ipairs(sc:GetChildren()) do
			if ch:IsA("GuiObject") then
				ch:Destroy()
			end
		end
		-- en curso primero (los más cerca de cumplirse arriba), luego los
		-- hechos y al final los secretos que faltan
		local items = {}
		for i, a in ipairs(lista) do
			local quiere = filtro == "todos" or (filtro == "hechos" and a.done) or (filtro == "curso" and not a.done)
			if quiere then
				local oculto = a.def.secret and not a.done
				local pct = a.goal > 0 and a.cur / a.goal or 0
				local peso = oculto and 3000 or (a.done and 2000 or math.floor((1 - pct) * 1000))
				table.insert(items, { a = a, orden = peso * 100 + i })
			end
		end
		table.sort(items, function(x, y)
			return x.orden < y.orden
		end)
		for k, it in ipairs(items) do
			tarjeta(it.a, k)
		end
		sc.CanvasPosition = Vector2.zero
	end
	pintarLista()
end

return LogrosV5
