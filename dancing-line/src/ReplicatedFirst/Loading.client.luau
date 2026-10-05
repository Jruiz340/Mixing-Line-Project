--[[
	Loading
	La primera pantalla que ve quien entra (la de la maqueta aprobada, ver
	README, Fase V). Vive en ReplicatedFirst porque es lo unico que Roblox
	manda al cliente ANTES de que llegue el resto del juego: por eso no
	puede depender de UI.luau ni de Config, y trae sus colores aqui.

	Que hay, de arriba abajo, sobre un lienzo de 1280 x 720 que se escala a
	cualquier pantalla (telefono, tableta, PC, consola):
	  - el logo de Mixing Line (letras gordas con contorno y relieve, la
	    linea en zigzag que llega a "LINE" y el diamante), latiendo;
	  - el camino del juego en isometrico, con la linea avanzando por el,
	    recogiendo diamantes que estallan, hasta la corona del final; luego
	    se desprende y cae, como al morir, y vuelve a empezar;
	  - el porcentaje con lo que se esta cargando ("Afinando la musica...")
	    y los cuatro pasos reales: Mundo, Musica, Escenario, Jugadores;
	  - abajo, un consejo que rota.
	Detras, el cielo en degradado con discos que derivan y cubos de colores
	flotando. Si el jugador tiene el modo oscuro (el servidor pone el
	atributo DarkMode al cargar sus ajustes), todo pasa a la paleta de
	noche al momento.

	Espera a que el juego este listo (LineClient marca DancingLineReady al
	armar el lobby) y se retira en un barrido hacia arriba. Se muestra al
	menos MIN_SECONDS: una pantalla que parpadea medio segundo se siente
	como un fallo.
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
local W, H = 1280, 720

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

-- Colores fijos (iguales de dia y de noche) y las dos paletas.
local LINE = rgb(240, 82, 66)
local LINE_DARK = rgb(150, 42, 32)
local GOLD = rgb(255, 200, 70)
local OUTLINE = rgb(42, 40, 56)
local PALETTES = {
	light = {
		top = rgb(214, 240, 232), bottom = rgb(255, 224, 206), disc = 0.68,
		panel = rgb(255, 255, 255), ink = rgb(42, 40, 56), inkSoft = rgb(85, 82, 107),
		edge = rgb(42, 40, 56), tile = rgb(255, 255, 255), side = rgb(79, 168, 147),
		tipBg = rgb(42, 40, 56),
	},
	dark = {
		top = rgb(23, 22, 43), bottom = rgb(53, 38, 76), disc = 0.95,
		panel = rgb(42, 40, 66), ink = rgb(244, 241, 250), inkSoft = rgb(189, 183, 211),
		edge = rgb(11, 10, 20), tile = rgb(74, 70, 112), side = rgb(30, 138, 126),
		tipBg = rgb(15, 14, 28),
	},
}

local TIPS = {
	"Gira con el golpe de la música, no con la vista.",
	"Los diamantes están sobre la ruta: síguela y los recoges todos.",
	"Girar nunca mata. Lo que mata es caerse o chocar.",
	"Las cajas con corazón son checkpoints: al morir puedes seguir desde ahí.",
	"Al continuar desde un checkpoint pierdes lo que habías recogido.",
	"Hay tres coronas en cada nivel. ¿Las encuentras todas?",
	"La mejor corrida de cada nivel corre a tu lado como fantasma.",
	"Cada partida te da notas para la tienda de líneas.",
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

local function stroke(parent, thickness, color)
	local s = Instance.new("UIStroke")
	s.Thickness = thickness
	s.Color = color or OUTLINE
	s.LineJoinMode = Enum.LineJoinMode.Round
	s.Parent = parent
	return s
end

local function frame(parent, props)
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	for k, v in pairs(props or {}) do
		f[k] = v
	end
	f.Parent = parent
	return f
end

local function label(parent, props)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.FredokaOne
	for k, v in pairs(props or {}) do
		l[k] = v
	end
	l.Parent = parent
	return l
end

----------------------------------------------------------------------
-- Paleta: cada elemento que cambia de dia a noche se registra aqui.

local themed = {}
local palette = PALETTES.light
local function paint(object, role, property)
	table.insert(themed, { object = object, role = role, property = property })
	object[property] = palette[role]
end
local function applyPalette(dark, animate)
	palette = dark and PALETTES.dark or PALETTES.light
	for _, entry in ipairs(themed) do
		if entry.object.Parent then
			if animate then
				tween(entry.object, 0.5, { [entry.property] = palette[entry.role] })
			else
				entry.object[entry.property] = palette[entry.role]
			end
		end
	end
end

----------------------------------------------------------------------
-- Escenario

local gui = Instance.new("ScreenGui")
gui.Name = "MixingLineLoading"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local root = frame(gui, { Name = "Root", BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.new(1, 0, 1, 0) })
local sky = Instance.new("UIGradient")
sky.Rotation = 90
sky.Parent = root
local function paintSky()
	sky.Color = ColorSequence.new(palette.top, palette.bottom)
end
paintSky()

-- Discos blancos muy translucidos que derivan, y estrellas de noche.
local backdrop = frame(root, { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), ClipsDescendants = true })
local discs = {}
for _ = 1, 6 do
	local size = rng:NextInteger(260, 560)
	local disc = frame(backdrop, {
		Size = UDim2.new(0, size, 0, size), AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(rng:NextNumber(0, 1), 0, rng:NextNumber(0, 1), 0),
		BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = palette.disc,
	})
	corner(disc, size / 2)
	table.insert(discs, disc)
	task.spawn(function()
		while disc.Parent do
			local goal = UDim2.new(rng:NextNumber(-0.1, 1.1), 0, rng:NextNumber(-0.1, 1.1), 0)
			tween(disc, rng:NextNumber(10, 18), { Position = goal }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut).Completed:Wait()
		end
	end)
end
local stars = frame(backdrop, { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0.65, 0), Visible = false })
for i = 1, 40 do
	local star = frame(stars, {
		Size = UDim2.new(0, 3, 0, 3), BackgroundColor3 = Color3.new(1, 1, 1),
		Position = UDim2.new(((i * 137) % 1000) / 1000, 0, ((i * 89) % 1000) / 1000, 0),
	})
	corner(star, 2)
	task.spawn(function()
		task.wait(i * 0.07)
		while star.Parent do
			tween(star, 0.7, { BackgroundTransparency = 0.7 }, Enum.EasingStyle.Sine).Completed:Wait()
			tween(star, 0.7, { BackgroundTransparency = 0 }, Enum.EasingStyle.Sine).Completed:Wait()
		end
	end)
end

-- El lienzo de 1280 x 720, escalado para caber entero en la pantalla.
local canvas = frame(root, {
	Name = "Canvas", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, W, 0, H),
})
local scale = Instance.new("UIScale")
scale.Parent = canvas
local function fit()
	local size = root.AbsoluteSize
	scale.Scale = math.clamp(math.min(size.X / W, size.Y / H), 0.35, 1.6)
end
root:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
fit()

-- Cubos de colores que flotan y giran despacio (dos tonos, como caras).
local CUBES = {
	{ 70, 90, 54, rgb(255, 154, 176) }, { 1130, 70, 64, rgb(159, 216, 255) }, { 1180, 520, 48, rgb(199, 166, 255) },
	{ 60, 470, 60, rgb(255, 212, 122) }, { 300, 40, 34, rgb(124, 207, 188) }, { 1040, 600, 40, rgb(255, 179, 138) },
	{ 1010, 230, 30, rgb(184, 233, 134) }, { 200, 300, 28, rgb(159, 216, 255) },
}
for i, c in ipairs(CUBES) do
	local cube = frame(canvas, {
		Position = UDim2.new(0, c[1], 0, c[2]), Size = UDim2.new(0, c[3] * 0.8, 0, c[3] * 0.8),
		BackgroundColor3 = c[4], Rotation = 45,
	})
	corner(cube, 6)
	local shade = Instance.new("UIGradient")
	shade.Rotation = 45
	shade.Color = ColorSequence.new(c[4]:Lerp(Color3.new(1, 1, 1), 0.35), c[4]:Lerp(Color3.new(0, 0, 0), 0.15))
	shade.Parent = cube
	task.spawn(function()
		task.wait(i * 0.3)
		while cube.Parent do
			tween(cube, 2.5, { Position = UDim2.new(0, c[1], 0, c[2] - 14), Rotation = 53 }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut).Completed:Wait()
			tween(cube, 2.5, { Position = UDim2.new(0, c[1], 0, c[2]), Rotation = 45 }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut).Completed:Wait()
		end
	end)
end

----------------------------------------------------------------------
-- Barras giradas: el zigzag isometrico del camino y de la linea.

-- Una barra de a hacia b, de grosor thick, alargada lo justo en los dos
-- extremos para que dos barras seguidas formen un inglete limpio.
local MITER = math.tan(math.rad(30))
local function bar(parent, a, b, thick, color, z)
	local d = b - a
	local length = d.Magnitude + thick * MITER
	local mid = (a + b) / 2
	return frame(parent, {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, mid.X, 0, mid.Y),
		Size = UDim2.new(0, length, 0, thick), Rotation = math.deg(math.atan2(d.Y, d.X)),
		BackgroundColor3 = color, ZIndex = z or 1,
	})
end

-- Una barra que crece de a hacia b (k de 0 a 1).
local function growBar(piece, a, b, thick, k)
	local p = a:Lerp(b, k)
	local d = p - a
	local length = d.Magnitude + thick * MITER
	local mid = (a + p) / 2
	piece.Position = UDim2.new(0, mid.X, 0, mid.Y)
	piece.Size = UDim2.new(0, length, 0, thick)
end

----------------------------------------------------------------------
-- El logo

local logo = frame(canvas, {
	Name = "Logo", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 26), Size = UDim2.new(0, 640, 0, 250),
})
local logoScale = Instance.new("UIScale")
logoScale.Scale = 0.84
logoScale.Parent = logo

do
	local zig = { Vector2.new(30, 176), Vector2.new(84, 207), Vector2.new(138, 176), Vector2.new(184, 202), Vector2.new(232, 175) }
	for i = 1, #zig - 1 do
		bar(logo, zig[i] + Vector2.new(0, 9), zig[i + 1] + Vector2.new(0, 9), 22, LINE_DARK, 1)
	end
	for i = 1, #zig - 1 do
		bar(logo, zig[i], zig[i + 1], 22, LINE, 2)
	end
	local head = frame(logo, {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, zig[#zig].X, 0, zig[#zig].Y),
		Size = UDim2.new(0, 24, 0, 24), BackgroundColor3 = LINE, ZIndex = 3,
	})
	stroke(head, 3, LINE_DARK)

	-- Letras: relieve (copia oscura un poco mas abajo) + letra con contorno.
	local function word(text, x, y, size, color, depth)
		for pass = 1, 2 do
			local l = label(logo, {
				Text = text, TextSize = size, TextXAlignment = Enum.TextXAlignment.Left,
				Position = UDim2.new(0, x, 0, y + (pass == 1 and depth or 0)), Size = UDim2.new(0, 600, 0, size),
				TextColor3 = pass == 1 and OUTLINE or color, ZIndex = pass == 1 and 4 or 5,
			})
			stroke(l, 6, OUTLINE)
		end
	end
	word("MIXING", 30, 22, 104, Color3.new(1, 1, 1), 9)
	word("LINE", 262, 146, 86, LINE, 8)

	-- El diamante: un rombo dorado con contorno y una cara mas clara.
	local gem = frame(logo, {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 578, 0, 150),
		Size = UDim2.new(0, 56, 0, 56), Rotation = 45, BackgroundColor3 = GOLD, ZIndex = 6,
	})
	corner(gem, 6)
	stroke(gem, 5, OUTLINE)
	local face = Instance.new("UIGradient")
	face.Rotation = 90
	face.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, rgb(255, 226, 154)), ColorSequenceKeypoint.new(0.5, rgb(255, 226, 154)),
		ColorSequenceKeypoint.new(0.51, GOLD), ColorSequenceKeypoint.new(1, GOLD),
	})
	face.Parent = gem
end

-- El logo late suave mientras carga.
task.spawn(function()
	while logo.Parent do
		tween(logoScale, 1.2, { Scale = 0.86 }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut).Completed:Wait()
		tween(logoScale, 1.2, { Scale = 0.82 }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut).Completed:Wait()
	end
end)

----------------------------------------------------------------------
-- El camino y la linea que lo recorre

local SEGS = { 90, 60, 110, 70, 80, 120, 60, 90, 70 }
local PATH = {}
do
	local x, y, up = 0, 0, false
	PATH[1] = Vector2.new(x, y)
	for i, length in ipairs(SEGS) do
		x += length * 0.866
		y += length * 0.5 * (up and -1 or 1)
		PATH[i + 1] = Vector2.new(x, y)
		up = not up
	end
	-- Encuadre: el punto mas alto deja sitio a los diamantes de encima.
	local top = math.huge
	for _, p in ipairs(PATH) do
		top = math.min(top, p.Y)
	end
	for i, p in ipairs(PATH) do
		PATH[i] = Vector2.new(p.X + 30, p.Y - top + 80)
	end
end
local pathWidth = PATH[#PATH].X + 40

local track = frame(canvas, {
	Name = "Track", BackgroundTransparency = 1,
	Position = UDim2.new(0, (W - pathWidth) / 2, 0, 248), Size = UDim2.new(0, pathWidth, 0, 220),
})
for i = 1, #PATH - 1 do
	paint(bar(track, PATH[i] + Vector2.new(0, 12), PATH[i + 1] + Vector2.new(0, 12), 34, palette.side, 1), "side", "BackgroundColor3")
end
for i = 1, #PATH - 1 do
	paint(bar(track, PATH[i], PATH[i + 1], 34, palette.tile, 2), "tile", "BackgroundColor3")
end
-- Corona al final del camino.
do
	-- Hecha de piezas (no de un simbolo de fuente): banda y tres puntas.
	local last = PATH[#PATH]
	local crown = frame(track, {
		BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0, last.X, 0, last.Y - 26), Size = UDim2.new(0, 40, 0, 34), ZIndex = 6,
	})
	for k = 0, 2 do
		local spike = frame(crown, {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 6 + k * 14, 0, 12 - (k == 1 and 4 or 0)),
			Size = UDim2.new(0, 12, 0, 12), Rotation = 45, BackgroundColor3 = GOLD, ZIndex = 6,
		})
		stroke(spike, 2.5, OUTLINE)
	end
	local band = frame(crown, { Position = UDim2.new(0, 0, 0, 14), Size = UDim2.new(1, 0, 0, 18), BackgroundColor3 = GOLD, ZIndex = 7 })
	corner(band, 3)
	stroke(band, 2.5, OUTLINE)
end

-- Diamantes: en que tramo y a que fraccion estan (encima del camino).
local GEMS = { { 2, 1 }, { 4, 1 }, { 6, 1 }, { 8, 1 } }
local pieces = {}

local function burst(at, color)
	for i = 1, 7 do
		local spark = frame(track, {
			AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, 6, 0, 6),
			Position = UDim2.new(0, at.X, 0, at.Y), BackgroundColor3 = color, ZIndex = 7,
		})
		corner(spark, 3)
		local a = (i / 7) * math.pi * 2 + rng:NextNumber(-0.3, 0.3)
		local d = rng:NextNumber(18, 34)
		tween(spark, 0.45, {
			Position = UDim2.new(0, at.X + math.cos(a) * d, 0, at.Y + math.sin(a) * d),
			BackgroundTransparency = 1, Size = UDim2.new(0, 1, 0, 1),
		})
		task.delay(0.5, function()
			spark:Destroy()
		end)
	end
end

local function gemAt(at)
	local g = frame(track, {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, at.X, 0, at.Y),
		Size = UDim2.new(0, 20, 0, 20), Rotation = 45, BackgroundColor3 = GOLD, ZIndex = 6,
	})
	corner(g, 3)
	stroke(g, 2.5, OUTLINE)
	table.insert(pieces, g)
	task.spawn(function()
		while g.Parent do
			tween(g, 0.7, { Position = UDim2.new(0, at.X, 0, at.Y - 5) }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut).Completed:Wait()
			if not g.Parent then return end
			tween(g, 0.7, { Position = UDim2.new(0, at.X, 0, at.Y + 3) }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut).Completed:Wait()
		end
	end)
	return g
end

-- Una pasada: la linea crece tramo a tramo con su cabeza delante, recoge
-- los diamantes y al final se desprende y cae.
local function run()
	for _, p in ipairs(pieces) do
		p:Destroy()
	end
	pieces = {}
	local gems = {}
	for _, spec in ipairs(GEMS) do
		local at = PATH[spec[1] + 1] - Vector2.new(0, 46)
		table.insert(gems, { piece = gemAt(at), at = at, point = PATH[spec[1] + 1], taken = false })
	end
	local head = frame(track, {
		AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, 20, 0, 20), BackgroundColor3 = LINE, ZIndex = 5,
		Position = UDim2.new(0, PATH[1].X, 0, PATH[1].Y),
	})
	stroke(head, 3, LINE_DARK)
	table.insert(pieces, head)

	local segments = {}
	for i = 1, #PATH - 1 do
		local a, b = PATH[i], PATH[i + 1]
		local under = bar(track, a + Vector2.new(0, 4), a + Vector2.new(0, 4), 14, LINE_DARK, 3)
		local seg = bar(track, a, a, 14, LINE, 4)
		under.Rotation = math.deg(math.atan2((b - a).Y, (b - a).X))
		seg.Rotation = under.Rotation
		table.insert(pieces, under)
		table.insert(pieces, seg)
		table.insert(segments, under)
		table.insert(segments, seg)
		local duration = (b - a).Magnitude / 210
		local t0 = os.clock()
		while true do
			if not gui.Parent then return end
			local k = math.clamp((os.clock() - t0) / duration, 0, 1)
			growBar(seg, a, b, 14, k)
			growBar(under, a + Vector2.new(0, 4), b + Vector2.new(0, 4), 14, k)
			local p = a:Lerp(b, k)
			head.Position = UDim2.new(0, p.X, 0, p.Y)
			for _, g in ipairs(gems) do
				if not g.taken and (p - g.point).Magnitude < 8 then
					g.taken = true
					burst(g.at, GOLD)
					g.piece:Destroy()
				end
			end
			if k >= 1 then
				break
			end
			RunService.RenderStepped:Wait()
		end
	end
	burst(PATH[#PATH] - Vector2.new(0, 40), GOLD)
	task.wait(0.7)
	-- Se desprende y cae, de la cabeza hacia atras, como al morir.
	tween(head, 0.5, { Position = head.Position + UDim2.new(0, 10, 0, 90), Rotation = 40, BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	for i = #segments, 1, -1 do
		local seg = segments[i]
		tween(seg, 0.55, { Position = seg.Position + UDim2.new(0, 0, 0, 80), Rotation = seg.Rotation + rng:NextNumber(-25, 25), BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		if i % 2 == 1 then
			task.wait(0.05)
		end
	end
	task.wait(0.8)
end

task.spawn(function()
	while gui.Parent do
		run()
	end
end)

----------------------------------------------------------------------
-- Porcentaje, pasos y consejo

local infoTop = 248 + 220 + 4
local percentRow = frame(canvas, {
	BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, infoTop), Size = UDim2.new(0, 700, 0, 60),
})
local percentList = Instance.new("UIListLayout")
percentList.FillDirection = Enum.FillDirection.Horizontal
percentList.HorizontalAlignment = Enum.HorizontalAlignment.Center
percentList.VerticalAlignment = Enum.VerticalAlignment.Bottom
percentList.Padding = UDim.new(0, 14)
percentList.SortOrder = Enum.SortOrder.LayoutOrder
percentList.Parent = percentRow
local percent = label(percentRow, { Text = "0%", TextSize = 54, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 0, 60), LayoutOrder = 1 })
paint(percent, "ink", "TextColor3")
local doing = label(percentRow, {
	Text = "Preparando el mundo…", TextSize = 22, AutomaticSize = Enum.AutomaticSize.X,
	Size = UDim2.new(0, 0, 0, 44), LayoutOrder = 2, TextYAlignment = Enum.TextYAlignment.Bottom,
})
paint(doing, "inkSoft", "TextColor3")
task.spawn(function()
	while doing.Parent do
		tween(doing, 0.7, { TextTransparency = 0.5 }, Enum.EasingStyle.Sine).Completed:Wait()
		tween(doing, 0.7, { TextTransparency = 0 }, Enum.EasingStyle.Sine).Completed:Wait()
	end
end)

-- La pastilla con los cuatro pasos.
local pill = frame(canvas, {
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, infoTop + 72),
	Size = UDim2.new(0, 0, 0, 46), AutomaticSize = Enum.AutomaticSize.X,
})
paint(pill, "panel", "BackgroundColor3")
corner(pill, 23)
paint(stroke(pill, 3, palette.edge), "edge", "Color")
local pillPad = Instance.new("UIPadding")
pillPad.PaddingLeft = UDim.new(0, 22)
pillPad.PaddingRight = UDim.new(0, 22)
pillPad.Parent = pill
local pillList = Instance.new("UIListLayout")
pillList.FillDirection = Enum.FillDirection.Horizontal
pillList.VerticalAlignment = Enum.VerticalAlignment.Center
pillList.Padding = UDim.new(0, 24)
pillList.SortOrder = Enum.SortOrder.LayoutOrder
pillList.Parent = pill

local STEP_NAMES = { "Mundo", "Música", "Escenario", "Jugadores" }
local DOING = { "Preparando el mundo…", "Afinando la música…", "Montando el escenario…", "Buscando jugadores…" }
local steps = {}
for i, name in ipairs(STEP_NAMES) do
	local row = frame(pill, { BackgroundTransparency = 1, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = i })
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.Padding = UDim.new(0, 8)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = row
	local mark = frame(row, { Size = UDim2.new(0, 20, 0, 20), BackgroundTransparency = 1, LayoutOrder = 1 })
	corner(mark, 10)
	local ring = stroke(mark, 3, palette.inkSoft)
	-- La palomita, con dos barras blancas.
	local check = frame(mark, { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Visible = false })
	frame(check, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 7, 0, 11), Size = UDim2.new(0, 7, 0, 3), Rotation = 45, BackgroundColor3 = Color3.new(1, 1, 1) })
	frame(check, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 12, 0, 9), Size = UDim2.new(0, 11, 0, 3), Rotation = -50, BackgroundColor3 = Color3.new(1, 1, 1) })
	local text = label(row, { Text = name, TextSize = 17, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0), LayoutOrder = 2 })
	paint(text, "inkSoft", "TextColor3")
	steps[i] = { mark = mark, ring = ring, check = check, text = text, state = "wait" }
end

local spinners = {}
local function setStep(i, state)
	local s = steps[i]
	if s.state == state then
		return
	end
	s.state = state
	if state == "ok" then
		s.mark.BackgroundTransparency = 0
		s.mark.BackgroundColor3 = rgb(46, 156, 130)
		s.ring.Color = rgb(46, 156, 130)
		s.check.Visible = true
		if spinners[i] then
			spinners[i]:Destroy()
			spinners[i] = nil
		end
		s.text.TextColor3 = palette.ink
		local pop = Instance.new("UIScale")
		pop.Scale = 1.5
		pop.Parent = s.mark
		tween(pop, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	elseif state == "now" then
		s.ring.Color = LINE
		s.text.TextColor3 = palette.ink
		local gradient = Instance.new("UIGradient")
		gradient.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.7, 0), NumberSequenceKeypoint.new(0.75, 1), NumberSequenceKeypoint.new(1, 1) })
		gradient.Parent = s.ring
		spinners[i] = gradient
		doing.Text = DOING[i]
	end
end

-- Los consejos: una pastilla oscura con la etiqueta CONSEJO.
local tipBox = frame(canvas, {
	AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -22),
	Size = UDim2.new(0, 0, 0, 44), AutomaticSize = Enum.AutomaticSize.X,
})
paint(tipBox, "tipBg", "BackgroundColor3")
corner(tipBox, 16)
local tipPad = Instance.new("UIPadding")
tipPad.PaddingLeft = UDim.new(0, 16)
tipPad.PaddingRight = UDim.new(0, 18)
tipPad.Parent = tipBox
local tipList = Instance.new("UIListLayout")
tipList.FillDirection = Enum.FillDirection.Horizontal
tipList.VerticalAlignment = Enum.VerticalAlignment.Center
tipList.Padding = UDim.new(0, 12)
tipList.SortOrder = Enum.SortOrder.LayoutOrder
tipList.Parent = tipBox
local badge = label(tipBox, {
	Text = "CONSEJO", TextSize = 14, TextColor3 = OUTLINE, BackgroundTransparency = 0, BackgroundColor3 = GOLD,
	Size = UDim2.new(0, 84, 0, 26), LayoutOrder = 1,
})
corner(badge, 8)
local tip = label(tipBox, {
	Text = TIPS[rng:NextInteger(1, #TIPS)], Font = Enum.Font.GothamMedium, TextSize = 16, TextColor3 = Color3.new(1, 1, 1),
	AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0), LayoutOrder = 2,
})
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

----------------------------------------------------------------------
-- Modo oscuro: lo decide el atributo DarkMode (lo pone el servidor al
-- cargar los ajustes del jugador; puede llegar en mitad de la carga).

local function syncDark(animate)
	local dark = player:GetAttribute("DarkMode") == true
	applyPalette(dark, animate)
	paintSky()
	stars.Visible = dark
	for _, disc in ipairs(discs) do
		disc.BackgroundTransparency = palette.disc
	end
	for _, s in ipairs(steps) do
		s.text.TextColor3 = s.state == "wait" and palette.inkSoft or palette.ink
		if s.state == "wait" then
			s.ring.Color = palette.inkSoft
		end
	end
end
syncDark(false)
player:GetAttributeChangedSignal("DarkMode"):Connect(function()
	syncDark(true)
end)

----------------------------------------------------------------------
-- Espera

local t0 = os.clock()
local initialQueue = math.max(ContentProvider.RequestQueueSize, 1)
local shown = 0

-- El porcentaje mezcla cuanto queda en la cola de assets y cuanto tiempo
-- minimo falta, y solo llega al final cuando el juego avisa que esta
-- listo. Sube suavizado, para que no de saltos.
local function progress()
	local queue = ContentProvider.RequestQueueSize
	local assets = 1 - math.clamp(queue / initialQueue, 0, 1)
	local time = math.clamp((os.clock() - t0) / MIN_SECONDS, 0, 1)
	local ready = player:GetAttribute("DancingLineReady") == true and 1 or 0.88
	return math.min(assets * 0.5 + time * 0.5, ready)
end

local spin = 0
setStep(1, "now")
while true do
	local target = progress()
	shown = shown + (target - shown) * 0.08
	percent.Text = string.format("%d%%", math.floor(shown * 100))

	-- Los pasos, de verdad: el mundo cargado, la cola de assets vacia, el
	-- lobby armado; los jugadores, en cuanto hay lobby.
	local elapsed = os.clock() - t0
	local ready = player:GetAttribute("DancingLineReady") == true
	if game:IsLoaded() and elapsed > 0.6 then
		setStep(1, "ok")
		setStep(2, "now")
	end
	if steps[1].state == "ok" and ContentProvider.RequestQueueSize == 0 and elapsed > 1.4 then
		setStep(2, "ok")
		setStep(3, "now")
	end
	if steps[2].state == "ok" and ready then
		setStep(3, "ok")
		setStep(4, "now")
	end
	spin = (spin + 6) % 360
	for _, g in pairs(spinners) do
		g.Rotation = spin
	end

	if (ready and game:IsLoaded() and elapsed >= MIN_SECONDS) or elapsed >= MAX_SECONDS then
		break
	end
	RunService.RenderStepped:Wait()
end

for i = 1, #steps do
	setStep(i, "ok")
end
percent.Text = "100%"
doing.Text = "¡Listo!"
task.wait(0.45)

-- Salida: el contenido se encoge y se apaga, y despues el cielo entero se
-- va barriendo hacia arriba y descubre el lobby.
tween(scale, 0.4, { Scale = scale.Scale * 0.92 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
for _, obj in ipairs(canvas:GetDescendants()) do
	if obj:IsA("TextLabel") then
		tween(obj, 0.3, { TextTransparency = 1, BackgroundTransparency = 1 })
	elseif obj:IsA("Frame") then
		tween(obj, 0.3, { BackgroundTransparency = 1 })
	elseif obj:IsA("UIStroke") then
		tween(obj, 0.3, { Transparency = 1 })
	end
end
task.wait(0.35)
tween(root, 0.75, { Position = UDim2.new(0, 0, -1, 0) }, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut).Completed:Wait()
gui:Destroy()
-- La bienvenida (Welcome, en LineClient) espera esta senal para salir.
player:SetAttribute("LoadingDone", true)
