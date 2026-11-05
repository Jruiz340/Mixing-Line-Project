--[[
	MapTool — el MAPEADOR del dueño (06/11/2026). Solo lo ve y lo usa él.

	El dueño: "construye una herramienta que solo pueda usar yo, en mi menú,
	donde me pondrás música sugerida y yo voy a mapear el nivel; me pondrás
	solo un camino infinito plano y la línea básica donde yo me encargo de
	mapear, para que sepas dónde estarán los giros que yo digo, y tú te
	encargas de todo el resto. Yo guardo lo que mapee, para que luego tú
	abras ese archivo y veas el mapeo y hagas todo el trabajo de decorado".

	Cómo va:
	  1. Elegir canción (las sugeridas de Config.mapperSongs, o cualquier id),
	     ponerle nombre al mapeo y la velocidad de la línea.
	  2. MAPEAR: suena la canción y la línea avanza sola por un suelo plano
	     sin fin; cada toque (clic, toque, espacio) es un GIRO y se apunta su
	     segundo. Con teclas (o los botones de abajo) se marcan momentos:
	       J = aquí un SALTO, C = aquí una CAÍDA, M = un MOMENTO especial
	       (algo grande en el fondo, un cambio de escena...).
	     Lo que no se toca (un silencio de 5 s) no tiene por qué ser una recta:
	     de eso se encarga quien hace el nivel (caídas, vuelos, animaciones).
	  3. GUARDAR: va al servidor (OwnerService, DataStore MixingLine_Mapeos_v1)
	     y se enseña el texto del mapeo para copiarlo, por si acaso.

	Claude lo lee con tools/levels/studio/leer_mapeo.luau y hace el nivel con
	el kit (Kit.tapsFromSeconds).

	ctx = { Run, GameCamera, Config, Remotes, offset(), onEnter(), onExit() }
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local MapTool = {}

local ORIGIN = Vector3.new(0, 3000, 0)
local INK = Color3.fromRGB(250, 246, 240)
local PANEL = Color3.fromRGB(24, 22, 32)
local GOLD = Color3.fromRGB(255, 205, 90)
local LINE = Color3.fromRGB(236, 84, 72)

local function corner(o, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 10)
	c.Parent = o
end

local function label(parent, txt, size, pos, dims, bold)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Font = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium
	l.TextColor3 = INK
	l.TextSize = size or 16
	l.Text = txt
	l.Position = pos or UDim2.new()
	l.Size = dims or UDim2.new(1, 0, 0, 24)
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextWrapped = true
	l.Parent = parent
	return l
end

local function button(parent, txt, pos, dims, color)
	local b = Instance.new("TextButton")
	b.AutoButtonColor = true
	b.Font = Enum.Font.GothamBold
	b.TextSize = 16
	b.Text = txt
	b.TextColor3 = color and PANEL or INK
	b.BackgroundColor3 = color or Color3.fromRGB(56, 52, 72)
	b.Position = pos
	b.Size = dims
	b.Parent = parent
	corner(b, 10)
	return b
end

local function box(parent, placeholder, pos, dims)
	local t = Instance.new("TextBox")
	t.ClearTextOnFocus = false
	t.Font = Enum.Font.GothamMedium
	t.TextSize = 16
	t.Text = ""
	t.PlaceholderText = placeholder
	t.TextColor3 = INK
	t.PlaceholderColor3 = Color3.fromRGB(150, 146, 170)
	t.BackgroundColor3 = Color3.fromRGB(44, 40, 58)
	t.Position = pos
	t.Size = dims
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.Parent = parent
	corner(t, 8)
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 10)
	pad.Parent = t
	return t
end

function MapTool.build(ctx)
	local player = Players.LocalPlayer
	local Run, GameCamera, Config = ctx.Run, ctx.GameCamera, ctx.Config
	local gui = Instance.new("ScreenGui")
	gui.Name = "DL_MapTool"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 50
	gui.IgnoreGuiInset = true
	gui.Enabled = false
	gui.Parent = player:WaitForChild("PlayerGui")

	local api = {}
	local session = nil -- la sesión de mapeo en curso
	local chosen = nil -- la canción elegida { id, name }
	local speedChoice = 30

	------------------------------------------------------------------
	-- 1. Elegir
	------------------------------------------------------------------
	local menu = Instance.new("Frame")
	menu.AnchorPoint = Vector2.new(0.5, 0.5)
	menu.Position = UDim2.fromScale(0.5, 0.5)
	menu.Size = UDim2.new(0.92, 0, 0.88, 0)
	menu.BackgroundColor3 = PANEL
	menu.BackgroundTransparency = 0.05
	menu.Parent = gui
	corner(menu, 18)
	local cap = Instance.new("UISizeConstraint")
	cap.MaxSize = Vector2.new(720, 620)
	cap.Parent = menu
	local pad = Instance.new("UIPadding")
	for _, k in ipairs({ "PaddingLeft", "PaddingRight", "PaddingTop", "PaddingBottom" }) do
		pad[k] = UDim.new(0, 18)
	end
	pad.Parent = menu

	label(menu, "Mapear un nivel", 24, UDim2.new(), UDim2.new(1, -120, 0, 32), true)
	label(menu, "Elige la canción, mapea los giros tocando al ritmo y guárdalo. Del decorado, las caídas, los saltos y todo lo demás me encargo yo.", 14, UDim2.fromOffset(0, 36), UDim2.new(1, 0, 0, 40))
	local close = button(menu, "Salir", UDim2.new(1, -96, 0, 0), UDim2.fromOffset(96, 34))

	label(menu, "Canciones sugeridas (movidas, de pulso firme)", 15, UDim2.fromOffset(0, 84), UDim2.new(1, 0, 0, 22), true)
	local list = Instance.new("ScrollingFrame")
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.Position = UDim2.fromOffset(0, 110)
	list.Size = UDim2.new(1, 0, 1, -330)
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.new()
	list.ScrollBarThickness = 5
	list.Parent = menu
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.Parent = list

	local idBox = box(menu, "…o pega el id de cualquier canción", UDim2.new(0, 0, 1, -210), UDim2.new(1, 0, 0, 36))
	local nameBox = box(menu, "Nombre del mapeo (p. ej. Nivel 4 - Desierto)", UDim2.new(0, 0, 1, -166), UDim2.new(1, 0, 0, 36))
	local speedLabel = label(menu, "Velocidad de la línea: 30 studs/s", 14, UDim2.new(0, 0, 1, -122), UDim2.new(0.6, 0, 0, 30))
	local slower = button(menu, "−", UDim2.new(0.62, 0, 1, -124), UDim2.fromOffset(40, 32))
	local faster = button(menu, "+", UDim2.new(0.62, 48, 1, -124), UDim2.fromOffset(40, 32))
	local start = button(menu, "Empezar a mapear", UDim2.new(0, 0, 1, -76), UDim2.new(0.5, -6, 0, 46), GOLD)
	local mine = button(menu, "Mis mapeos", UDim2.new(0.5, 6, 1, -76), UDim2.new(0.5, -6, 0, 46))
	local status = label(menu, "", 13, UDim2.new(0, 0, 1, -24), UDim2.new(1, 0, 0, 22))

	local songButtons = {}
	local function pick(song)
		chosen = song
		idBox.Text = song.id
		for _, b in ipairs(songButtons) do
			b.BackgroundColor3 = (b.Name == song.id) and Color3.fromRGB(96, 84, 40) or Color3.fromRGB(44, 40, 58)
		end
	end
	for i, song in ipairs(Config.mapperSongs or {}) do
		local b = Instance.new("TextButton")
		b.Name = song.id
		b.LayoutOrder = i
		b.AutoButtonColor = true
		b.BackgroundColor3 = Color3.fromRGB(44, 40, 58)
		b.Size = UDim2.new(1, -8, 0, 42)
		b.Font = Enum.Font.GothamMedium
		b.TextSize = 15
		b.TextColor3 = INK
		b.TextXAlignment = Enum.TextXAlignment.Left
		b.Text = "   " .. song.name .. (song.note and ("   ·   " .. song.note) or "")
		b.Parent = list
		corner(b, 8)
		table.insert(songButtons, b)
		b.MouseButton1Click:Connect(function()
			pick(song)
		end)
	end
	local function setSpeed(v)
		speedChoice = math.clamp(v, 24, 40)
		speedLabel.Text = string.format("Velocidad de la línea: %d studs/s", speedChoice)
	end
	slower.MouseButton1Click:Connect(function()
		setSpeed(speedChoice - 2)
	end)
	faster.MouseButton1Click:Connect(function()
		setSpeed(speedChoice + 2)
	end)

	------------------------------------------------------------------
	-- 2. Mapear
	------------------------------------------------------------------
	local hud = Instance.new("Frame")
	hud.BackgroundTransparency = 1
	hud.Size = UDim2.fromScale(1, 1)
	hud.Visible = false
	hud.Parent = gui
	local info = label(hud, "", 18, UDim2.fromOffset(20, 18), UDim2.new(0.6, 0, 0, 26), true)
	local legend = label(hud, "Toca / clic / espacio = GIRAR      J = salto      C = caída      M = momento", 14, UDim2.fromOffset(20, 48), UDim2.new(0.8, 0, 0, 22))
	local stopB = button(hud, "Terminar y guardar", UDim2.new(1, -230, 0, 16), UDim2.fromOffset(210, 40), GOLD)
	local again = button(hud, "Reiniciar", UDim2.new(1, -230, 0, 64), UDim2.fromOffset(100, 36))
	local quit = button(hud, "Salir", UDim2.new(1, -120, 0, 64), UDim2.fromOffset(100, 36))
	local markRow = Instance.new("Frame")
	markRow.BackgroundTransparency = 1
	markRow.AnchorPoint = Vector2.new(1, 1)
	markRow.Position = UDim2.new(1, -16, 1, -16)
	markRow.Size = UDim2.fromOffset(330, 52)
	markRow.Parent = hud
	local jumpB = button(markRow, "Salto", UDim2.fromOffset(0, 0), UDim2.fromOffset(100, 52))
	local fallB = button(markRow, "Caída", UDim2.fromOffset(110, 0), UDim2.fromOffset(100, 52))
	local momentB = button(markRow, "Momento", UDim2.fromOffset(220, 0), UDim2.fromOffset(110, 52))
	local flash = label(hud, "", 30, UDim2.new(0.5, -150, 0.3, 0), UDim2.fromOffset(300, 40), true)
	flash.TextXAlignment = Enum.TextXAlignment.Center
	flash.TextColor3 = GOLD

	-- 3. Guardado
	local saved = Instance.new("Frame")
	saved.AnchorPoint = Vector2.new(0.5, 0.5)
	saved.Position = UDim2.fromScale(0.5, 0.5)
	saved.Size = UDim2.new(0.9, 0, 0, 300)
	saved.BackgroundColor3 = PANEL
	saved.Visible = false
	saved.Parent = gui
	corner(saved, 16)
	local savedCap = Instance.new("UISizeConstraint")
	savedCap.MaxSize = Vector2.new(640, 300)
	savedCap.Parent = saved
	local savedTitle = label(saved, "", 20, UDim2.fromOffset(18, 14), UDim2.new(1, -36, 0, 28), true)
	local jsonBox = box(saved, "", UDim2.fromOffset(18, 52), UDim2.new(1, -36, 0, 170))
	jsonBox.TextWrapped = true
	jsonBox.TextYAlignment = Enum.TextYAlignment.Top
	jsonBox.TextSize = 11
	jsonBox.MultiLine = true
	local savedOk = button(saved, "Volver", UDim2.new(1, -118, 1, -56), UDim2.fromOffset(100, 40), GOLD)

	------------------------------------------------------------------
	-- La escena: suelo sin fin, la línea, la cámara
	------------------------------------------------------------------
	local function part(size, color, material)
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Size = size
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		return p
	end

	local function clearScene()
		if session then
			if session.conn then
				session.conn:Disconnect()
			end
			if session.folder then
				session.folder:Destroy()
			end
			if session.sound then
				session.sound:Destroy()
			end
		end
	end

	local function musicTime()
		local s = session
		local real = s.sound.TimePosition
		local predicted = s.baseMusic + (os.clock() - s.baseClock)
		if math.abs(real - predicted) > 0.05 then
			s.baseMusic, s.baseClock = real, os.clock()
			predicted = real
		end
		return predicted
	end

	local function flashText(t)
		flash.Text = t
		task.delay(0.6, function()
			if flash.Text == t then
				flash.Text = ""
			end
		end)
	end

	local function startMapping()
		clearScene()
		local id = idBox.Text:gsub("%D", "")
		if id == "" then
			status.Text = "Elige una canción o pega un id."
			return
		end
		local name = nameBox.Text ~= "" and nameBox.Text or ("Mapeo " .. os.date("%d-%m %H:%M"))
		nameBox.Text = name
		local folder = Instance.new("Folder")
		folder.Name = "DL_Mapeo"
		folder.Parent = workspace
		local floor = part(Vector3.new(1024, 1, 1024), Color3.fromRGB(238, 234, 246), Enum.Material.SmoothPlastic)
		floor.Parent = folder
		local head = part(Vector3.new(Config.lineWidth, Config.lineHeight, Config.lineWidth), LINE, Enum.Material.Neon)
		head.Parent = folder
		local speed = speedChoice
		local world = {
			start = { x = 0, z = 0, y = 1, dir = Vector3.new(1, 0, 0) },
			finishes = {}, speed = speed,
			floors = { { x0 = -1e6, x1 = 1e6, z0 = -1e6, z1 = 1e6, y = 0, y0 = -1 } },
			solids = {}, turns = {}, turnTimes = {}, boosts = {}, jumps = {}, times = {},
			diamonds = {}, crowns = {}, hearts = {}, deathY = -1000,
		}
		local sound = Instance.new("Sound")
		sound.SoundId = "rbxassetid://" .. id
		sound.Volume = 0.8
		sound.Parent = workspace.CurrentCamera
		session = {
			id = id, name = name, songName = chosen and chosen.id == id and chosen.name or ("id " .. id),
			folder = folder, floor = floor, head = head, sound = sound, speed = speed,
			s = Run.new(world), taps = {}, marks = {}, segments = {}, drawn = 0,
			baseMusic = 0, baseClock = os.clock(), started = false,
		}
		menu.Visible = false
		saved.Visible = false
		hud.Visible = true
		info.Text = "Cargando la canción…"
		local camera = workspace.CurrentCamera
		camera.CameraType = Enum.CameraType.Scriptable
		task.spawn(function()
			local t0 = os.clock()
			while not sound.IsLoaded and os.clock() - t0 < 10 do
				task.wait(0.1)
			end
			if session == nil or session.sound ~= sound then
				return
			end
			task.wait(0.8)
			sound:Play()
			session.baseMusic, session.baseClock = 0, os.clock()
			session.started = true
		end)
		local function segment(a, b)
			local w, h = Config.lineWidth, Config.lineHeight
			local d = b - a
			local len = math.max(d.Magnitude, 0.05)
			local p = session.segments[#session.segments]
			local mid = (a + b) / 2
			p.Size = math.abs(d.X) >= math.abs(d.Z) and Vector3.new(len + w, h, w) or Vector3.new(w, h, len + w)
			p.Position = ORIGIN + Vector3.new(mid.X, h / 2, mid.Z)
		end
		local function newSegment()
			local p = part(Vector3.new(1, 1, 1), LINE, Enum.Material.SmoothPlastic)
			p.Parent = folder
			table.insert(session.segments, p)
		end
		newSegment()
		session.corner = Vector3.new(0, 0, 0)
		session.conn = RunService.RenderStepped:Connect(function()
			local se = session
			if not se or not se.started then
				return
			end
			local t = musicTime()
			Run.advance(se.s, t, se.taps)
			local pos = se.s.pos
			-- un tramo nuevo en cada giro
			local path = se.s.path
			for k = se.drawn + 1, #path do
				if path[k].kind == "turn" then
					segment(se.corner, path[k].pos)
					se.corner = path[k].pos
					newSegment()
				end
			end
			se.drawn = #path
			segment(se.corner, pos)
			se.head.Position = ORIGIN + Vector3.new(pos.X, Config.lineHeight / 2, pos.Z)
			se.floor.Position = ORIGIN + Vector3.new(math.floor(pos.X / 64) * 64, -0.5, math.floor(pos.Z / 64) * 64)
			local goal = GameCamera.frame(se.head.Position, Config.cameraOffset, Config.cameraLookAhead, 0, GameCamera.diagonal(se.s.dir, se.s.side))
			camera.CFrame = camera.CFrame:Lerp(goal, 0.15)
			info.Text = string.format("%s   ·   %d:%04.1f   ·   %d giros   ·   %d marcas", se.name, math.floor(t / 60), t % 60, #se.taps, #se.marks)
			if se.sound.TimeLength > 0 and t >= se.sound.TimeLength - 0.05 then
				api.finish()
			end
		end)
	end

	local function tap()
		local se = session
		if not se or not se.started then
			return
		end
		local t = musicTime() - (ctx.offset and ctx.offset() or 0)
		if #se.taps > 0 and t <= se.taps[#se.taps] + 0.04 then
			return
		end
		table.insert(se.taps, math.max(t, se.s.t + 0.001))
	end
	local function mark(kind, text)
		local se = session
		if not se or not se.started then
			return
		end
		table.insert(se.marks, { t = musicTime(), kind = kind })
		flashText(text)
	end

	function api.finish()
		local se = session
		if not se or se.finishing then
			return
		end
		se.finishing = true
		local length = se.sound.TimePosition
		se.sound:Stop()
		if se.conn then
			se.conn:Disconnect()
			se.conn = nil
		end
		hud.Visible = false
		saved.Visible = true
		savedTitle.Text = "Guardando…"
		jsonBox.Text = ""
		local data = { name = se.name, audioId = se.id, songName = se.songName, speed = se.speed, length = length, taps = se.taps, marks = se.marks }
		task.spawn(function()
			local ok, result = pcall(function()
				return ctx.Remotes:WaitForChild("MapSave"):InvokeServer(data)
			end)
			if ok and typeof(result) == "table" and result.ok then
				savedTitle.Text = string.format("Guardado: \"%s\" (%d giros). Ya lo puedo abrir.", se.name, #se.taps)
				jsonBox.Text = result.json or ""
			else
				savedTitle.Text = "No se pudo guardar en el servidor: copia este texto y pásamelo."
				jsonBox.Text = HttpService:JSONEncode(data)
			end
		end)
	end

	function api.open()
		gui.Enabled = true
		menu.Visible = true
		hud.Visible = false
		saved.Visible = false
		status.Text = ""
		if ctx.onEnter then
			ctx.onEnter()
		end
	end
	function api.close()
		clearScene()
		session = nil
		gui.Enabled = false
		if ctx.onExit then
			ctx.onExit()
		end
	end
	function api.isOpen()
		return gui.Enabled
	end

	start.MouseButton1Click:Connect(startMapping)
	again.MouseButton1Click:Connect(startMapping)
	stopB.MouseButton1Click:Connect(function()
		api.finish()
	end)
	quit.MouseButton1Click:Connect(api.close)
	close.MouseButton1Click:Connect(api.close)
	savedOk.MouseButton1Click:Connect(function()
		clearScene()
		session = nil
		saved.Visible = false
		menu.Visible = true
	end)
	jumpB.MouseButton1Click:Connect(function()
		mark("salto", "SALTO")
	end)
	fallB.MouseButton1Click:Connect(function()
		mark("caida", "CAÍDA")
	end)
	momentB.MouseButton1Click:Connect(function()
		mark("momento", "MOMENTO")
	end)
	mine.MouseButton1Click:Connect(function()
		status.Text = "Buscando…"
		task.spawn(function()
			local ok, items = pcall(function()
				return ctx.Remotes:WaitForChild("MapList"):InvokeServer()
			end)
			if ok and typeof(items) == "table" and #items > 0 then
				local names = {}
				for _, it in ipairs(items) do
					table.insert(names, string.format("%s (%d giros)", it.name or it.key, it.taps or 0))
				end
				status.Text = "Guardados: " .. table.concat(names, " · ")
			else
				status.Text = "Todavía no hay mapeos guardados."
			end
		end)
	end)

	UserInputService.InputBegan:Connect(function(input, processed)
		if not gui.Enabled or not hud.Visible or processed then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
			or input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.ButtonA then
			tap()
		elseif input.KeyCode == Enum.KeyCode.J then
			mark("salto", "SALTO")
		elseif input.KeyCode == Enum.KeyCode.C then
			mark("caida", "CAÍDA")
		elseif input.KeyCode == Enum.KeyCode.M then
			mark("momento", "MOMENTO")
		end
	end)

	return api
end

return MapTool
