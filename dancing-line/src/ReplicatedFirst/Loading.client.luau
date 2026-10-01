--[[
	Loading
	La primera pantalla que ve quien entra. Vive en ReplicatedFirst porque es
	lo unico que Roblox manda al cliente ANTES de que llegue el resto del
	juego: por eso no puede depender de UI.luau ni de Config, y trae sus
	colores escritos aqui (los del cielo del lobby: menta arriba, durazno
	abajo, para que la salida no cambie de color).

	Que hace: quita la pantalla de carga de Roblox y pone la suya:
	  - un cielo en degradado con discos que derivan detras;
	  - la linea del juego dibujandose sola en zigzag, con su cabeza por
	    delante, recogiendo diamantes que estallan al pasar; al terminar se
	    desprende y cae, como en el juego, y vuelve a empezar;
	  - el titulo entrando letra por letra con rebote;
	  - un consejo que rota y la barra con la carga real de assets.
	Espera a que el juego este listo (LineClient marca el atributo
	DancingLineReady al armar el lobby) y se retira en un barrido hacia
	arriba. Se muestra al menos MIN_SECONDS aunque todo cargue al instante:
	una pantalla que parpadea medio segundo se siente como un fallo.
]]

local ReplicatedFirst = game:GetService("ReplicatedFirst")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")
local RunService = game:GetService("RunService")

ReplicatedFirst:RemoveDefaultLoadingScreen()

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local MIN_SECONDS = 3.2
local MAX_SECONDS = 30

local SKY_TOP = Color3.fromRGB(214, 240, 232)
local SKY_BOTTOM = Color3.fromRGB(255, 224, 206)
local DISC = Color3.fromRGB(255, 255, 255)
local LINE = Color3.fromRGB(240, 82, 66)
local GEM = Color3.fromRGB(255, 200, 70)
local INK = Color3.fromRGB(34, 58, 72)
local INK_SOFT = Color3.fromRGB(92, 116, 132)
local BAR = Color3.fromRGB(255, 255, 255)

local TIPS = {
	"Toca al ritmo de la música para girar.",
	"Los diamantes están siempre sobre la ruta: síguela y los recoges todos.",
	"Girar nunca mata. Lo que mata es caerse o chocar.",
	"G enciende o apaga la guía de giros.",
	"La mejor corrida de cada nivel corre a tu lado como fantasma.",
	"En un campo abierto puedes tomar otro camino y llegar vivo.",
	"Crea tu propio nivel en la estación Comunidad y compártelo con un código.",
	"Cruza el umbral de un portal para elegir mundo.",
}

local rng = Random.new(os.clock() * 1000)

local function tween(object, seconds, props, style, direction)
	local t = TweenService:Create(object, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

local function corner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
	return c
end

----------------------------------------------------------------------
-- Escenario

local gui = Instance.new("ScreenGui")
gui.Name = "DancingLineLoading"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local root = Instance.new("Frame")
root.Name = "Root"
root.BackgroundColor3 = Color3.new(1, 1, 1)
root.BorderSizePixel = 0
root.Size = UDim2.new(1, 0, 1, 0)
root.Parent = gui

local sky = Instance.new("UIGradient")
sky.Rotation = 90
sky.Color = ColorSequence.new(SKY_TOP, SKY_BOTTOM)
sky.Parent = root

-- Discos blancos muy translucidos que derivan: el mismo fondo que respira
-- en el inicio del juego.
local backdrop = Instance.new("Frame")
backdrop.BackgroundTransparency = 1
backdrop.Size = UDim2.new(1, 0, 1, 0)
backdrop.ClipsDescendants = true
backdrop.Parent = root

for _ = 1, 6 do
	local disc = Instance.new("Frame")
	disc.BorderSizePixel = 0
	local size = rng:NextInteger(220, 520)
	disc.Size = UDim2.new(0, size, 0, size)
	disc.AnchorPoint = Vector2.new(0.5, 0.5)
	disc.Position = UDim2.new(rng:NextNumber(0, 1), 0, rng:NextNumber(0, 1), 0)
	disc.BackgroundColor3 = DISC
	disc.BackgroundTransparency = 0.7
	disc.Parent = backdrop
	corner(disc, size / 2)
	task.spawn(function()
		while disc.Parent do
			local goal = UDim2.new(rng:NextNumber(-0.1, 1.1), 0, rng:NextNumber(-0.1, 1.1), 0)
			local t = tween(disc, rng:NextNumber(10, 18), { Position = goal }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			t.Completed:Wait()
		end
	end)
end

local center = Instance.new("Frame")
center.Name = "Center"
center.BackgroundTransparency = 1
center.AnchorPoint = Vector2.new(0.5, 0.5)
center.Position = UDim2.new(0.5, 0, 0.47, 0)
center.Size = UDim2.new(0, 460, 0, 360)
center.Parent = root

local scale = Instance.new("UIScale")
scale.Parent = center
local function fit()
	scale.Scale = math.clamp(math.min(root.AbsoluteSize.Y / 680, root.AbsoluteSize.X / 560), 0.55, 1.15)
end
root:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
fit()

----------------------------------------------------------------------
-- La linea

local lineBox = Instance.new("Frame")
lineBox.Name = "Line"
lineBox.BackgroundTransparency = 1
lineBox.AnchorPoint = Vector2.new(0.5, 0)
lineBox.Position = UDim2.new(0.5, 0, 0, 0)
lineBox.Size = UDim2.new(0, 300, 0, 160)
lineBox.Parent = center

local THICK = 14
-- Cada paso: direccion (1 = derecha, 2 = abajo) y largo en pixeles.
local STEPS = {
	{ 1, 64 }, { 2, 36 }, { 1, 44 }, { 2, 58 }, { 1, 86 }, { 2, 30 }, { 1, 56 },
}
-- Diamantes: en que paso y a que fraccion del tramo estan.
local GEMS = { { 1, 0.6 }, { 3, 0.5 }, { 5, 0.35 }, { 5, 0.8 }, { 7, 0.5 } }

local pieces = {}

local function clearLine()
	for _, p in ipairs(pieces) do
		p:Destroy()
	end
	pieces = {}
end

local function piece(class)
	local f = Instance.new(class or "Frame")
	f.BorderSizePixel = 0
	f.Parent = lineBox
	table.insert(pieces, f)
	return f
end

local function gemAt(x, y)
	local holder = piece()
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Size = UDim2.new(0, 18, 0, 18)
	holder.Position = UDim2.new(0, x, 0, y)
	local g = Instance.new("Frame")
	g.BorderSizePixel = 0
	g.AnchorPoint = Vector2.new(0.5, 0.5)
	g.Position = UDim2.new(0.5, 0, 0.5, 0)
	g.Size = UDim2.new(0, 11, 0, 11)
	g.Rotation = 45
	g.BackgroundColor3 = GEM
	g.Parent = holder
	corner(g, 2)
	-- Flota.
	task.spawn(function()
		while holder.Parent do
			tween(g, 0.7, { Position = UDim2.new(0.5, 0, 0.5, -3) }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut).Completed:Wait()
			if not holder.Parent then return end
			tween(g, 0.7, { Position = UDim2.new(0.5, 0, 0.5, 3) }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut).Completed:Wait()
		end
	end)
	return holder
end

-- Estallido: seis chispas que salen del punto y se apagan.
local function burst(x, y, color)
	for i = 1, 6 do
		local spark = piece()
		spark.AnchorPoint = Vector2.new(0.5, 0.5)
		spark.Size = UDim2.new(0, 5, 0, 5)
		spark.Position = UDim2.new(0, x, 0, y)
		spark.BackgroundColor3 = color
		corner(spark, 3)
		local a = (i / 6) * math.pi * 2 + rng:NextNumber(-0.3, 0.3)
		local d = rng:NextNumber(16, 30)
		tween(spark, 0.45, {
			Position = UDim2.new(0, x + math.cos(a) * d, 0, y + math.sin(a) * d),
			BackgroundTransparency = 1,
			Size = UDim2.new(0, 1, 0, 1),
		})
		task.delay(0.5, function()
			spark:Destroy()
		end)
	end
end

--[[
	Dibuja la linea una vez: la cabeza (un cubo mas claro) va por delante
	y cada tramo crece detras de ella; la regla de esquina de siempre (el
	tramo que termina se queda con la esquina). Al pasar por un diamante,
	estalla. Devuelve los tramos, para dejarlos caer despues.
]]
local function drawLine()
	clearLine()

	-- Primero los diamantes, para que la linea pase por encima.
	local gems = {}
	do
		local x, y = 0, 0
		for i, step in ipairs(STEPS) do
			local dir, length = step[1], step[2]
			for _, g in ipairs(GEMS) do
				if g[1] == i then
					local gx = x + THICK / 2 + (dir == 1 and length * g[2] or 0)
					local gy = y + THICK / 2 + (dir == 2 and length * g[2] or 0)
					table.insert(gems, { holder = gemAt(gx, gy), x = gx, y = gy, taken = false })
				end
			end
			if dir == 1 then x += length else y += length end
		end
	end

	local head = piece()
	head.Size = UDim2.new(0, THICK, 0, THICK)
	head.BackgroundColor3 = Color3.new(1, 1, 1):Lerp(LINE, 0.55)
	head.ZIndex = 3
	corner(head, 3)

	local segments = {}
	local x, y = 0, 0
	for i, step in ipairs(STEPS) do
		local dir, length = step[1], step[2]
		local seg = piece()
		seg.BackgroundColor3 = LINE
		seg.Position = UDim2.new(0, x, 0, y)
		seg.Size = UDim2.new(0, THICK, 0, THICK)
		seg.ZIndex = 2
		corner(seg, 3)
		segments[i] = seg

		local duration = length / 230
		local goal = dir == 1 and UDim2.new(0, length + THICK, 0, THICK) or UDim2.new(0, THICK, 0, length + THICK)
		local t0 = os.clock()
		local startX, startY = x, y
		while os.clock() - t0 < duration do
			if not gui.Parent then return segments end
			local k = math.clamp((os.clock() - t0) / duration, 0, 1)
			local along = length * k
			if dir == 1 then
				seg.Size = UDim2.new(0, along + THICK, 0, THICK)
				head.Position = UDim2.new(0, startX + along, 0, startY)
			else
				seg.Size = UDim2.new(0, THICK, 0, along + THICK)
				head.Position = UDim2.new(0, startX, 0, startY + along)
			end
			-- Recoger diamantes que quedaron detras de la cabeza.
			local hx, hy = head.Position.X.Offset + THICK / 2, head.Position.Y.Offset + THICK / 2
			for _, g in ipairs(gems) do
				if not g.taken and (hx - g.x) ^ 2 + (hy - g.y) ^ 2 < 10 * 10 then
					g.taken = true
					burst(g.x, g.y, GEM)
					g.holder:Destroy()
				end
			end
			RunService.RenderStepped:Wait()
		end
		seg.Size = goal
		if dir == 1 then x += length else y += length end
		head.Position = UDim2.new(0, x, 0, y)
		-- Chispas de esquina, como al girar.
		if i < #STEPS then
			burst(x + THICK / 2, y + THICK / 2, LINE)
		end
	end
	return segments, head
end

task.spawn(function()
	while gui.Parent do
		local segments, head = drawLine()
		if not gui.Parent then return end
		task.wait(0.6)
		-- Se desprende y cae, tramo a tramo, como al morir.
		if head then
			tween(head, 0.5, { Position = head.Position + UDim2.new(0, 10, 0, 90), Rotation = 40, BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		end
		for i = #segments, 1, -1 do
			local seg = segments[i]
			if seg and seg.Parent then
				tween(seg, 0.55, { Position = seg.Position + UDim2.new(0, 0, 0, 80), Rotation = rng:NextNumber(-25, 25), BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			end
			task.wait(0.05)
		end
		task.wait(0.6)
	end
end)

----------------------------------------------------------------------
-- Titulo, consejo, barra

local titleRow = Instance.new("Frame")
titleRow.BackgroundTransparency = 1
titleRow.Size = UDim2.new(1, 0, 0, 70)
titleRow.Position = UDim2.new(0, 0, 0, 178)
titleRow.Parent = center
local titleLayout = Instance.new("UIListLayout")
titleLayout.FillDirection = Enum.FillDirection.Horizontal
titleLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
titleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
titleLayout.SortOrder = Enum.SortOrder.LayoutOrder
titleLayout.Padding = UDim.new(0, 1)
titleLayout.Parent = titleRow

-- Letra por letra, cada una con su rebote, escalonadas.
local letters = {}
for i, ch in ipairs(string.split("Dancing Line", "")) do
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.FredokaOne
	l.TextSize = 58
	l.TextColor3 = INK
	l.Text = ch
	l.LayoutOrder = i
	l.AutomaticSize = Enum.AutomaticSize.X
	l.Size = UDim2.new(0, ch == " " and 16 or 0, 1, 0)
	l.TextTransparency = 1
	l.Parent = titleRow
	local s = Instance.new("UIScale")
	s.Scale = 0.4
	s.Parent = l
	letters[i] = { label = l, scale = s }
end
task.spawn(function()
	task.wait(0.25)
	for _, letter in ipairs(letters) do
		tween(letter.label, 0.3, { TextTransparency = 0 })
		tween(letter.scale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
		task.wait(0.045)
	end
end)

local tip = Instance.new("TextLabel")
tip.BackgroundTransparency = 1
tip.Font = Enum.Font.GothamMedium
tip.TextSize = 15
tip.TextColor3 = INK_SOFT
tip.TextWrapped = true
tip.TextTransparency = 1
tip.Text = TIPS[rng:NextInteger(1, #TIPS)]
tip.Size = UDim2.new(1, 0, 0, 44)
tip.Position = UDim2.new(0, 0, 0, 256)
tip.Parent = center
task.delay(0.9, function()
	tween(tip, 0.5, { TextTransparency = 0 })
end)

local bar = Instance.new("Frame")
bar.BackgroundColor3 = BAR
bar.BackgroundTransparency = 0.45
bar.BorderSizePixel = 0
bar.AnchorPoint = Vector2.new(0.5, 0)
bar.Position = UDim2.new(0.5, 0, 0, 318)
bar.Size = UDim2.new(0, 0, 0, 7)
bar.Parent = center
corner(bar, 4)
tween(bar, 0.6, { Size = UDim2.new(0, 240, 0, 7) }, Enum.EasingStyle.Quart)

local fill = Instance.new("Frame")
fill.BackgroundColor3 = LINE
fill.BorderSizePixel = 0
fill.Size = UDim2.new(0, 0, 1, 0)
fill.Parent = bar
corner(fill, 4)

local percent = Instance.new("TextLabel")
percent.BackgroundTransparency = 1
percent.Font = Enum.Font.GothamBold
percent.TextSize = 13
percent.TextColor3 = INK_SOFT
percent.Text = ""
percent.Size = UDim2.new(1, 0, 0, 18)
percent.Position = UDim2.new(0, 0, 0, 332)
percent.Parent = center

----------------------------------------------------------------------
-- Espera

-- Un consejo distinto cada pocos segundos, por si la carga se alarga.
task.spawn(function()
	local i = rng:NextInteger(1, #TIPS)
	while gui.Parent do
		task.wait(4.5)
		if not gui.Parent then return end
		i = (i % #TIPS) + 1
		tween(tip, 0.25, { TextTransparency = 1 }).Completed:Wait()
		tip.Text = TIPS[i]
		tween(tip, 0.3, { TextTransparency = 0 })
	end
end)

local t0 = os.clock()
local initialQueue = math.max(ContentProvider.RequestQueueSize, 1)
local shown = 0

-- La barra mezcla cuanto queda en la cola de assets y cuanto tiempo minimo
-- falta, y solo llega al final cuando el juego avisa que esta listo. Sube
-- suavizada, para que no de saltos.
local function progress()
	local queue = ContentProvider.RequestQueueSize
	local assets = 1 - math.clamp(queue / initialQueue, 0, 1)
	local time = math.clamp((os.clock() - t0) / MIN_SECONDS, 0, 1)
	local ready = player:GetAttribute("DancingLineReady") == true and 1 or 0.88
	return math.min(assets * 0.5 + time * 0.5, ready)
end

while true do
	local target = progress()
	shown = shown + (target - shown) * 0.08
	fill.Size = UDim2.new(shown, 0, 1, 0)
	percent.Text = string.format("%d%%", math.floor(shown * 100))

	local elapsed = os.clock() - t0
	local ready = game:IsLoaded() and player:GetAttribute("DancingLineReady") == true
	if (ready and elapsed >= MIN_SECONDS) or elapsed >= MAX_SECONDS then
		break
	end
	RunService.RenderStepped:Wait()
end

tween(fill, 0.3, { Size = UDim2.new(1, 0, 1, 0) })
percent.Text = "100%"
task.wait(0.35)

-- Salida: el contenido se encoge y se apaga, y despues el cielo entero
-- se va barriendo hacia arriba y descubre el lobby.
tween(scale, 0.4, { Scale = scale.Scale * 0.9 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
for _, obj in ipairs(center:GetDescendants()) do
	if obj:IsA("TextLabel") then
		tween(obj, 0.3, { TextTransparency = 1 })
	elseif obj:IsA("Frame") then
		tween(obj, 0.3, { BackgroundTransparency = 1 })
	end
end
task.wait(0.35)
local out = tween(root, 0.75, { Position = UDim2.new(0, 0, -1, 0) }, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut)
out.Completed:Wait()
gui:Destroy()
