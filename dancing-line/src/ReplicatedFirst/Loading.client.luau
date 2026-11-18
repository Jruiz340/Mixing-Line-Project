--[[
	Loading (rehecha el 03/11/2026, el gran rediseño)
	La primera pantalla que ve quien entra. Vive en ReplicatedFirst porque es
	lo único que Roblox manda al cliente ANTES del resto del juego: no puede
	depender de UI.luau ni de Config, y trae sus colores aquí.

	1. EL AVISO DE LUCES FUERTES (fotosensibilidad): sobre negro, se ve unos
	   segundos, se desvanece (o se salta tocando) y deja ver la carga.
	2. LA CARGA, de noche y elegante: un valle de montañas de cubitos en tres
	   capas que derivan despacio, niebla, estrellas que titilan; la línea
	   coral traza su zigzag recogiendo diamantes dorados; el logo MIXING LINE
	   en letras crema con contorno de latón; abajo una barra fina dorada, lo
	   que se está cargando y un consejo que rota.
	3. NO SE SALTA SOLA: cuando todo está listo, la barra se cambia por el
	   botón ENTRAR (que late). Se entra tocando la pantalla, con clic, con
	   una tecla o con el mando. Entonces se desvanece y avisa a la
	   bienvenida (atributo LoadingDone).

	Espera a que el juego esté listo (LineClient pone DancingLineReady al
	armar el lobby), al menos MIN_SECONDS. Si pasa MAX_SECONDS, se puede
	entrar igual.

	BACKGROUND: el fondo pintado (la imagen A1 del encargo a Grok) cuando se
	suba; con "" se usa el valle dibujado aquí.
]]

local ReplicatedFirst = game:GetService("ReplicatedFirst")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

ReplicatedFirst:RemoveDefaultLoadingScreen()

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local MIN_SECONDS = 3.5
local MAX_SECONDS = 30
local WARNING_SECONDS = 3.4
local BACKGROUND = ""
local W, H = 1280, 720

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

-- La paleta del rediseño (ver PLAN_DE_TRABAJO.md).
local NIGHT = rgb(27, 30, 43)
local NIGHT_DEEP = rgb(13, 15, 23)
local CREAM = rgb(242, 234, 216)
local CREAM_SOFT = rgb(176, 170, 160)
local BRASS = rgb(217, 164, 65)
local LINE = rgb(232, 87, 74)
local MOUNTAINS = { rgb(38, 42, 66), rgb(29, 32, 52), rgb(20, 22, 36) }

local TITLE_FONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy)
local BODY_FONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Medium)
local BOLD_FONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)

local function tween(object, seconds, goal, style, direction)
	local t = TweenService:Create(object, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out), goal)
	t:Play()
	return t
end

local function frame(parent, props)
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	f.BackgroundColor3 = props.color or NIGHT
	f.BackgroundTransparency = props.alpha or 0
	f.Size = props.size or UDim2.new(1, 0, 1, 0)
	f.Position = props.pos or UDim2.new(0, 0, 0, 0)
	f.AnchorPoint = props.anchor or Vector2.zero
	f.Rotation = props.rotation or 0
	f.ZIndex = props.z or 1
	f.Name = props.name or "Frame"
	if props.radius then
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, props.radius)
		c.Parent = f
	end
	f.Parent = parent
	return f
end

local function text(parent, value, props)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Text = value
	l.FontFace = props.font or BODY_FONT
	l.TextSize = props.size or 18
	l.TextColor3 = props.color or CREAM
	l.TextTransparency = props.alpha or 0
	l.TextWrapped = props.wrap == true
	l.TextXAlignment = props.align or Enum.TextXAlignment.Center
	l.Size = props.box or UDim2.new(1, 0, 0, (props.size or 18) + 8)
	l.Position = props.pos or UDim2.new(0, 0, 0, 0)
	l.AnchorPoint = props.anchor or Vector2.zero
	l.ZIndex = props.z or 5
	l.Parent = parent
	return l
end

local function stroke(parent, color, thickness, alpha)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.Transparency = alpha or 0
	s.Parent = parent
	return s
end

-- Separa las letras con espacios finos (Roblox no tiene interletrado).
local function spaced(s)
	local out = {}
	for _, cp in utf8.codes(s) do
		table.insert(out, utf8.char(cp))
	end
	return table.concat(out, " ")
end

local gui = Instance.new("ScreenGui")
gui.Name = "LoadingScreen"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

----------------------------------------------------------------------
-- El fondo: noche, estrellas, montañas de cubitos, niebla
----------------------------------------------------------------------

local root = frame(gui, { name = "Root", color = NIGHT })
local sky = Instance.new("UIGradient")
sky.Rotation = 90
sky.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, rgb(22, 25, 40)),
	ColorSequenceKeypoint.new(0.55, rgb(38, 34, 54)),
	ColorSequenceKeypoint.new(1, NIGHT_DEEP),
})
sky.Parent = root

if BACKGROUND ~= "" then
	local art = Instance.new("ImageLabel")
	art.Name = "Art"
	art.BackgroundTransparency = 1
	art.Image = BACKGROUND
	art.ScaleType = Enum.ScaleType.Crop
	art.Size = UDim2.new(1, 0, 1, 0)
	art.ZIndex = 1
	art.Parent = root
	ContentProvider:PreloadAsync({ art })
end

-- Un brillo cálido en el horizonte, detrás de las montañas.
local glow = frame(root, { name = "Horizon", color = rgb(232, 120, 90), size = UDim2.new(1.2, 0, 0.5, 0), pos = UDim2.new(0.5, 0, 0.62, 0), anchor = Vector2.new(0.5, 0.5), z = 1 })
local glowFade = Instance.new("UIGradient")
glowFade.Rotation = 90
glowFade.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.8), NumberSequenceKeypoint.new(1, 1),
})
glowFade.Parent = glow

local stars = {}
do
	local rng = Random.new(7)
	for i = 1, 70 do
		local s = rng:NextInteger(1, 3)
		local star = frame(root, { name = "Star", color = CREAM, size = UDim2.new(0, s, 0, s), pos = UDim2.new(rng:NextNumber(), 0, rng:NextNumber() * 0.55, 0), z = 1 })
		stars[i] = { f = star, phase = rng:NextNumber() * 6.28, speed = rng:NextNumber(0.6, 2.2), base = rng:NextNumber(0.2, 0.6) }
	end
end

-- Tres capas de montañas de cubitos. Cada una mide DOS pantallas (el
-- dibujo se repite) y deriva hacia la izquierda; al llegar a la mitad
-- vuelve al principio sin que se note.
local layers = {}
do
	local COLS = 56
	local specs = {
		{ color = MOUNTAINS[1], base = 0.6, peak = 0.22, speed = 0.006, seed = 1 },
		{ color = MOUNTAINS[2], base = 0.68, peak = 0.2, speed = 0.011, seed = 2 },
		{ color = MOUNTAINS[3], base = 0.78, peak = 0.16, speed = 0.018, seed = 3 },
	}
	for li, spec in ipairs(specs) do
		local layer = frame(root, { name = "Mountains" .. li, alpha = 1, size = UDim2.new(2, 0, 1, 0), z = 1 + li })
		-- Picos en pirámide: cada uno con su sitio, ancho y altura; la
		-- montaña en cada columna es el pico más alto que la cubre. El
		-- dibujo se repite cada COLS columnas (para la deriva sin cortes).
		local rng = Random.new(spec.seed * 31)
		local peaks = {}
		for _ = 1, 6 do
			table.insert(peaks, { x = rng:NextNumber() * COLS, w = rng:NextNumber(5, 11), h = rng:NextNumber(0.45, 1) })
		end
		local function heightAt(c)
			local x = c % COLS
			local h = 0.08
			for _, p in ipairs(peaks) do
				for _, shift in ipairs({ -COLS, 0, COLS }) do
					h = math.max(h, p.h * (1 - math.abs(x - p.x - shift) / p.w))
				end
			end
			-- en escalones, como vóxeles
			return math.floor(math.clamp(h, 0, 1) * 12 + 0.5) / 12
		end
		for c = 0, COLS * 2 - 1 do
			local h = spec.peak * heightAt(c)
			local top = spec.base - h
			local col = frame(layer, { name = "Col", color = spec.color, size = UDim2.new(1 / (COLS * 2) + 0.0008, 0, 1 - top, 0), pos = UDim2.new(c / (COLS * 2), 0, top, 0), z = 1 + li })
			-- un borde de nieve en las cumbres altas de la capa lejana
			if li <= 2 and h > spec.peak * 0.8 then
				frame(col, { name = "Snow", color = rgb(150, 156, 190), size = UDim2.new(1, 0, 0, 3), z = 1 + li })
			end
		end
		layers[li] = { f = layer, speed = spec.speed, x = 0 }
	end
end

-- Niebla entre capas.
for i, y in ipairs({ 0.66, 0.76 }) do
	local fog = frame(root, { name = "Fog" .. i, color = rgb(120, 116, 150), size = UDim2.new(1, 0, 0.14, 0), pos = UDim2.new(0, 0, y, 0), z = 2 + i })
	local fade = Instance.new("UIGradient")
	fade.Rotation = 90
	fade.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.82), NumberSequenceKeypoint.new(1, 1) })
	fade.Parent = fog
end

-- El suelo de delante y su borde.
frame(root, { name = "Ground", color = NIGHT_DEEP, size = UDim2.new(1, 0, 0.18, 0), pos = UDim2.new(0, 0, 0.82, 0), z = 5 })

----------------------------------------------------------------------
-- El lienzo de 1280 x 720 (se escala a cualquier pantalla)
----------------------------------------------------------------------

local canvas = frame(root, { name = "Canvas", alpha = 1, size = UDim2.new(0, W, 0, H), pos = UDim2.new(0.5, 0, 0.5, 0), anchor = Vector2.new(0.5, 0.5), z = 6 })
local scale = Instance.new("UIScale")
scale.Parent = canvas
local function fit()
	local size = root.AbsoluteSize
	if size.X > 0 then
		scale.Scale = math.min(size.X / W, size.Y / H)
	end
end
root:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
fit()

-- El logo.
local logo = frame(canvas, { name = "Logo", alpha = 1, size = UDim2.new(0, 900, 0, 200), pos = UDim2.new(0.5, 0, 0, 120), anchor = Vector2.new(0.5, 0), z = 7 })
local title = text(logo, "MIXING LINE", { font = TITLE_FONT, size = 104, color = CREAM, box = UDim2.new(1, 0, 0, 120), z = 9 })
stroke(title, BRASS, 3)
local shadow = text(logo, "MIXING LINE", { font = TITLE_FONT, size = 104, color = rgb(10, 10, 16), alpha = 0.35, box = UDim2.new(1, 0, 0, 120), pos = UDim2.new(0, 4, 0, 6), z = 8 })
shadow.Name = "Shadow"
-- la línea en zigzag bajo las letras
do
	local pts = { { 170, 132 }, { 330, 132 }, { 360, 150 }, { 560, 150 }, { 590, 132 }, { 730, 132 } }
	for i = 1, #pts - 1 do
		local a, b = pts[i], pts[i + 1]
		local dx, dy = b[1] - a[1], b[2] - a[2]
		local len = math.sqrt(dx * dx + dy * dy)
		frame(logo, { name = "Zig", color = LINE, size = UDim2.new(0, len + 6, 0, 6), pos = UDim2.new(0, (a[1] + b[1]) / 2, 0, (a[2] + b[2]) / 2), anchor = Vector2.new(0.5, 0.5), rotation = math.deg(math.atan2(dy, dx)), z = 8, radius = 3 })
	end
	local head = frame(logo, { name = "Head", color = LINE, size = UDim2.new(0, 14, 0, 14), pos = UDim2.new(0, 736, 0, 132), anchor = Vector2.new(0.5, 0.5), z = 8, radius = 2 })
	stroke(head, rgb(255, 170, 150), 2, 0.3)
end
local tagline = text(logo, spaced("UN JUEGO DE RITMO"), { font = BOLD_FONT, size = 15, color = BRASS, pos = UDim2.new(0, 0, 0, 168), z = 9 })
tagline.Name = "Tagline"

----------------------------------------------------------------------
-- La línea que traza su zigzag sobre el valle
----------------------------------------------------------------------

--[[
	(12/11/2026) El dueño: "la pantalla de inicio después del aviso está mal
	hecha, la línea y los diamantes no van bien". Antes la línea iba en
	diagonales de pendiente desigual, los tramos no casaban en las esquinas
	y los diamantes flotaban por encima y se iban cuando la línea pasaba por
	debajo. Ahora, como en el juego: un CAMINO de losas claro, la línea
	avanza por los dos ejes isométricos (giros de 90° del mundo), las
	esquinas casan (una junta redonda en cada vértice), la cabeza es un cubo
	con su cara de arriba, y los diamantes están SOBRE el camino, flotan, y
	estallan en chispas justo cuando la línea llega a ellos.
]]
local ISO = Vector2.new(1, 0.5).Unit -- un eje isométrico (2:1)
local PATH = {}
do
	local rng = Random.new(11)
	local p = Vector2.new(-80, 520)
	PATH[1] = p
	local up = true
	while p.X < W + 100 do
		local run = rng:NextInteger(3, 6) * 26
		-- sin salirse de la franja del valle
		-- (por encima de la barra de carga y sus textos, que empiezan en ~585)
		if p.Y - run * ISO.Y < 452 then
			up = false
		elseif p.Y + run * ISO.Y > 556 then
			up = true
		end
		p += Vector2.new(ISO.X, up and -ISO.Y or ISO.Y) * run
		table.insert(PATH, p)
		up = not up
	end
end
local pathLen = {}
local totalLen = 0
for i = 1, #PATH - 1 do
	pathLen[i] = (PATH[i + 1] - PATH[i]).Magnitude
	totalLen += pathLen[i]
end
local LINE_W, ROAD_W = 12, 30
local lineLayer = frame(canvas, { name = "Line", alpha = 1, z = 6 })
-- el camino: losas claras con un borde más oscuro, y juntas redondas
local function bar(parent, a, b, width, color, z, alpha)
	local mid, d = (a + b) / 2, b - a
	return frame(parent, { name = "Bar", color = color, alpha = alpha or 0, size = UDim2.new(0, d.Magnitude, 0, width), pos = UDim2.new(0, mid.X, 0, mid.Y), anchor = Vector2.new(0.5, 0.5), rotation = math.deg(math.atan2(d.Y, d.X)), z = z })
end
local function joint(parent, at, width, color, z, alpha)
	return frame(parent, { name = "Joint", color = color, alpha = alpha or 0, size = UDim2.new(0, width, 0, width), pos = UDim2.new(0, at.X, 0, at.Y), anchor = Vector2.new(0.5, 0.5), z = z, radius = width })
end
-- en tres pasadas (sombra, borde, losa), para que ningún borde pise una losa
for i = 1, #PATH - 1 do
	bar(lineLayer, PATH[i] + Vector2.new(0, 5), PATH[i + 1] + Vector2.new(0, 5), ROAD_W, rgb(10, 11, 18), 6, 0.45)
end
for i = 1, #PATH - 1 do
	bar(lineLayer, PATH[i], PATH[i + 1], ROAD_W + 4, rgb(120, 110, 132), 6)
	joint(lineLayer, PATH[i], ROAD_W + 4, rgb(120, 110, 132), 6)
end
for i = 1, #PATH - 1 do
	bar(lineLayer, PATH[i], PATH[i + 1], ROAD_W, rgb(196, 186, 204), 6)
	joint(lineLayer, PATH[i], ROAD_W, rgb(196, 186, 204), 6)
end
-- la línea (cada tramo se estira hasta la cabeza) y sus juntas
local segments, joints = {}, {}
for i = 1, #PATH - 1 do
	segments[i] = frame(lineLayer, { name = "Seg" .. i, color = LINE, size = UDim2.new(0, 0, 0, LINE_W), anchor = Vector2.new(0.5, 0.5), z = 7 })
	segments[i].Visible = false
	joints[i] = joint(lineLayer, PATH[i], LINE_W, LINE, 7)
	joints[i].Visible = false
end
-- la cabeza: un cubo con su cara de arriba más clara
local headShadow = frame(lineLayer, { name = "HeadShadow", color = rgb(10, 11, 18), alpha = 0.55, size = UDim2.new(0, 22, 0, 10), anchor = Vector2.new(0.5, 0.5), z = 7, radius = 6 })
local headBox = frame(lineLayer, { name = "Head", color = rgb(196, 70, 58), size = UDim2.new(0, 20, 0, 20), anchor = Vector2.new(0.5, 0.5), z = 8, radius = 3 })
local headTop = frame(headBox, { name = "Top", color = rgb(255, 140, 120), size = UDim2.new(1, 0, 0.42, 0), z = 9, radius = 3 })
stroke(headBox, rgb(120, 36, 30), 1.5, 0.1)

-- Los diamantes, SOBRE el camino (a una distancia del recorrido).
local diamonds = {}
do
	local acc = 0
	for i = 1, #PATH - 1 do
		if i % 2 == 0 then
			local dist = acc + pathLen[i] * 0.55
			local at = PATH[i]:Lerp(PATH[i + 1], 0.55)
			local shadow = frame(lineLayer, { name = "GemShadow", color = rgb(10, 11, 18), alpha = 0.6, size = UDim2.new(0, 16, 0, 6), pos = UDim2.new(0, at.X, 0, at.Y + 4), anchor = Vector2.new(0.5, 0.5), z = 8, radius = 4 })
			local d = frame(lineLayer, { name = "Diamond", color = BRASS, size = UDim2.new(0, 16, 0, 16), pos = UDim2.new(0, at.X, 0, at.Y - 16), anchor = Vector2.new(0.5, 0.5), rotation = 45, z = 9, radius = 2 })
			local g = Instance.new("UIGradient")
			g.Rotation = -45
			g.Color = ColorSequence.new(rgb(255, 236, 170), rgb(196, 132, 40))
			g.Parent = d
			local edge = stroke(d, rgb(255, 240, 190), 1.5, 0.2)
			table.insert(diamonds, { f = d, edge = edge, shadow = shadow, at = at, dist = dist, taken = false, phase = i })
		end
		acc += pathLen[i]
	end
end
-- las chispas de recoger un diamante
local function burst(at)
	for k = 1, 7 do
		local a = k / 7 * math.pi * 2
		local s = frame(lineLayer, { name = "Spark", color = rgb(255, 226, 150), size = UDim2.new(0, 6, 0, 6), pos = UDim2.new(0, at.X, 0, at.Y), anchor = Vector2.new(0.5, 0.5), rotation = 45, z = 10 })
		local to = at + Vector2.new(math.cos(a), math.sin(a)) * 30
		tween(s, 0.45, { Position = UDim2.new(0, to.X, 0, to.Y), BackgroundTransparency = 1, Size = UDim2.new(0, 2, 0, 2) })
		task.delay(0.5, function()
			s:Destroy()
		end)
	end
end

local function pointAt(dist)
	local acc = 0
	for i = 1, #PATH - 1 do
		if dist <= acc + pathLen[i] then
			local t = (dist - acc) / pathLen[i]
			return PATH[i]:Lerp(PATH[i + 1], t), i, t
		end
		acc += pathLen[i]
	end
	return PATH[#PATH], #PATH - 1, 1
end

local function drawLine(dist, alpha)
	local head, index, t = pointAt(dist)
	for i, seg in ipairs(segments) do
		local a, b = PATH[i], PATH[i + 1]
		local on = i < index or (i == index and t > 0)
		if i == index then
			b = a:Lerp(b, t)
		end
		seg.Visible = on
		joints[i].Visible = on
		if on then
			local mid, d = (a + b) / 2, b - a
			seg.Size = UDim2.new(0, d.Magnitude, 0, LINE_W)
			seg.Position = UDim2.new(0, mid.X, 0, mid.Y)
			seg.Rotation = math.deg(math.atan2(d.Y, d.X))
			seg.BackgroundTransparency = alpha
			joints[i].BackgroundTransparency = alpha
		end
	end
	headBox.Position = UDim2.new(0, head.X, 0, head.Y - 6)
	headShadow.Position = UDim2.new(0, head.X, 0, head.Y + 4)
	headBox.BackgroundTransparency = alpha
	headTop.BackgroundTransparency = alpha
	headShadow.BackgroundTransparency = 0.55 + alpha * 0.45
	return head
end

----------------------------------------------------------------------
-- Abajo: la barra, lo que se carga, el consejo, y el botón ENTRAR
----------------------------------------------------------------------

local bottom = frame(canvas, { name = "Bottom", alpha = 1, size = UDim2.new(0, 560, 0, 120), pos = UDim2.new(0.5, 0, 0, 640), anchor = Vector2.new(0.5, 0.5), z = 9 })
local track = frame(bottom, { name = "Track", color = rgb(255, 255, 255), alpha = 0.88, size = UDim2.new(1, 0, 0, 4), pos = UDim2.new(0, 0, 0, 30), z = 9, radius = 2 })
local fill = frame(track, { name = "Fill", color = BRASS, size = UDim2.new(0, 0, 1, 0), z = 10, radius = 2 })
local doing = text(bottom, "Preparando el escenario", { font = BOLD_FONT, size = 15, color = CREAM, align = Enum.TextXAlignment.Left, box = UDim2.new(0.7, 0, 0, 22), z = 10 })
local percent = text(bottom, "0%", { font = BOLD_FONT, size = 15, color = BRASS, align = Enum.TextXAlignment.Right, box = UDim2.new(0.3, 0, 0, 22), pos = UDim2.new(0.7, 0, 0, 0), z = 10 })
local TIPS = {
	"Toca al ritmo: cada toque gira la línea noventa grados.",
	"En el aire no se gira. Espera a tocar suelo.",
	"Los diamantes y las coronas suben tu nota del nivel.",
	"Si mueres, puedes continuar desde la última caja con corazón.",
	"Calibra el ritmo de tu dispositivo en Perfil si notas retraso.",
	"Con el editor puedes crear tus propios niveles y compartirlos.",
	"Las notas que ganas jugando compran líneas, adornos y personajes.",
}
local tip = text(bottom, TIPS[math.random(1, #TIPS)], { font = BODY_FONT, size = 15, color = CREAM_SOFT, box = UDim2.new(1.4, 0, 0, 22), pos = UDim2.new(0.5, 0, 0, 52), anchor = Vector2.new(0.5, 0), z = 10 })

-- El botón ENTRAR (aparece cuando todo está listo).
local enter = Instance.new("TextButton")
enter.Name = "Enter"
enter.AutoButtonColor = false
enter.Text = spaced("ENTRAR")
enter.FontFace = TITLE_FONT
enter.TextSize = 26
enter.TextColor3 = CREAM
enter.BackgroundColor3 = LINE
enter.BackgroundTransparency = 1
enter.TextTransparency = 1
enter.Size = UDim2.new(0, 260, 0, 58)
enter.Position = UDim2.new(0.5, 0, 0, 14)
enter.AnchorPoint = Vector2.new(0.5, 0)
enter.ZIndex = 11
enter.Visible = false
enter.Parent = bottom
local enterCorner = Instance.new("UICorner")
enterCorner.CornerRadius = UDim.new(0, 6)
enterCorner.Parent = enter
local enterStroke = stroke(enter, BRASS, 2, 1)
local enterHint = text(bottom, "Toca la pantalla, haz clic o pulsa cualquier botón", { font = BODY_FONT, size = 14, color = CREAM_SOFT, alpha = 1, pos = UDim2.new(0, 0, 0, 82), z = 10 })

----------------------------------------------------------------------
-- El aviso de luces fuertes, encima de todo
----------------------------------------------------------------------

local warning = frame(gui, { name = "Warning", color = rgb(6, 6, 10), z = 50 })
local warnBox = frame(warning, { name = "Box", alpha = 1, size = UDim2.new(0, 760, 0, 330), pos = UDim2.new(0.5, 0, 0.5, 0), anchor = Vector2.new(0.5, 0.5), z = 51 })
local warnScale = Instance.new("UIScale")
warnScale.Parent = warnBox
local function fitWarning()
	local size = warning.AbsoluteSize
	if size.X > 0 then
		warnScale.Scale = math.clamp(math.min(size.X / 860, size.Y / 420), 0.45, 1.4)
	end
end
warning:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitWarning)
fitWarning()
-- el símbolo: un rombo de latón con una exclamación
local mark = frame(warnBox, { name = "Mark", alpha = 1, size = UDim2.new(0, 64, 0, 64), pos = UDim2.new(0.5, 0, 0, 22), anchor = Vector2.new(0.5, 0), rotation = 45, z = 52, radius = 8 })
local markStroke = stroke(mark, BRASS, 3, 0)
local markText = text(warnBox, "!", { font = TITLE_FONT, size = 40, color = BRASS, box = UDim2.new(0, 64, 0, 64), pos = UDim2.new(0.5, 0, 0, 22), anchor = Vector2.new(0.5, 0), z = 53 })
local warnTitle = text(warnBox, spaced("AVISO DE FOTOSENSIBILIDAD"), { font = BOLD_FONT, size = 20, color = CREAM, pos = UDim2.new(0, 0, 0, 122), z = 52 })
local warnBody = text(warnBox, "Algunos niveles tienen luces intermitentes, destellos y movimientos rápidos. Si tú o alguien de tu familia tiene epilepsia o es sensible a la luz, consulta con un médico antes de jugar. Si notas mareo, molestias en la vista o cualquier malestar, deja de jugar.", {
	font = BODY_FONT, size = 17, color = CREAM_SOFT, wrap = true, box = UDim2.new(0.86, 0, 0, 100), pos = UDim2.new(0.5, 0, 0, 160), anchor = Vector2.new(0.5, 0), z = 52,
})
local warnParts = { warnTitle, warnBody, markText }
for _, l in ipairs(warnParts) do
	l.TextTransparency = 1
end
markStroke.Transparency = 1

-- Aparece, se queda y se va (o se salta tocando).
local skipped = false
local skipConn = UserInputService.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
		or input.UserInputType == Enum.UserInputType.Keyboard or input.UserInputType == Enum.UserInputType.Gamepad1 then
		skipped = true
	end
end)
task.spawn(function()
	for _, l in ipairs(warnParts) do
		tween(l, 0.6, { TextTransparency = 0 })
	end
	tween(markStroke, 0.6, { Transparency = 0 })
	local t = os.clock()
	while os.clock() - t < WARNING_SECONDS and not skipped do
		task.wait(0.05)
	end
	skipConn:Disconnect()
	for _, l in ipairs(warnParts) do
		tween(l, 0.5, { TextTransparency = 1 })
	end
	tween(markStroke, 0.5, { Transparency = 1 })
	task.wait(0.35)
	tween(warning, 0.7, { BackgroundTransparency = 1 }).Completed:Wait()
	warning:Destroy()
end)

----------------------------------------------------------------------
-- El bucle: anima el valle y la línea, y sigue la carga
----------------------------------------------------------------------

----------------------------------------------------------------------
-- (18/11/2026) LA CARGA v5 (diseño de Grok, paquete carga v5): bosque de
-- noche con luciérnagas, el logo nuevo, el aviso de los audífonos, el cubo
-- con audífonos latiendo a 120 BPM, la barra de madera y pergamino que se
-- destapa con la cabeza roja de la línea, el % en "Mixing Rótulo" (crema)
-- y los consejos de TIPS. Al acabar, la barra deja sitio al único botón
-- claro, ENTRAR. Encima de la de antes (que queda de respaldo si KitV4 no
-- llega). Los fondos van en 2x2 trozos (horizontal y vertical).
----------------------------------------------------------------------

local v4 = nil
task.spawn(function()
	local ok, err = pcall(function()
		local RS = game:GetService("ReplicatedStorage")
		local dl = RS:WaitForChild("DancingLine", 25)
		local kit = dl and dl:WaitForChild("KitV4", 10)
		if not kit then
			return
		end
		local I = require(kit:WaitForChild("IdsV5"))
		local BT = require(kit:WaitForChild("BitmapText"))
		local NUNITO = "rbxasset://fonts/families/Nunito.json"

		-- precargar lo que se ve primero
		local pre = {}
		for _, k in ipairs({ "c_fondo_00", "c_fondo_01", "c_fondo_10", "c_fondo_11", "c_fondo_vertical_00", "c_fondo_vertical_01",
			"c_fondo_vertical_10", "c_fondo_vertical_11", "c_logo", "c_emblema", "c_brillo_emblema", "c_emblema_sombra",
			"c_barra_marco", "c_barra_relleno", "c_barra_cabeza", "c_aviso_burbuja", "c_aviso_cola", "c_icono_audifonos",
			"c_luciernaga", "r_boton_principal_normal" }) do
			if I[k] then
				table.insert(pre, I[k])
			end
		end
		pcall(function()
			ContentProvider:PreloadAsync(pre)
		end)

		local layer = Instance.new("Frame")
		layer.Name = "V4"
		layer.BackgroundColor3 = rgb(27, 30, 43)
		layer.BorderSizePixel = 0
		layer.Size = UDim2.fromScale(1, 1)
		layer.ZIndex = 30
		layer.ClipsDescendants = true
		layer.Parent = gui

		-- el fondo, 2x2 trozos, siempre cubriendo (vertical si la pantalla está de pie)
		local bg = Instance.new("Frame")
		bg.Name = "Fondo"
		bg.BackgroundTransparency = 1
		bg.AnchorPoint = Vector2.new(0.5, 0.5)
		bg.Position = UDim2.fromScale(0.5, 0.5)
		bg.Parent = layer
		local piezas = {}
		for f = 0, 1 do
			for c = 0, 1 do
				local im = Instance.new("ImageLabel")
				im.Name = string.format("Pieza_%d%d", f, c)
				im.BackgroundTransparency = 1
				im.Size = UDim2.new(0.5, 1, 0.5, 1)
				im.Position = UDim2.fromScale(c / 2, f / 2)
				im.Parent = bg
				piezas[f * 2 + c + 1] = { im = im, f = f, c = c }
			end
		end
		local function cover()
			local s = layer.AbsoluteSize
			if s.X <= 0 then
				return
			end
			local vertical = s.Y > s.X
			local w, h = vertical and 1080 or 1920, vertical and 1920 or 1080
			for _, p in ipairs(piezas) do
				p.im.Image = I[string.format(vertical and "c_fondo_vertical_%d%d" or "c_fondo_%d%d", p.f, p.c)] or ""
			end
			local k = math.max(s.X / w, s.Y / h)
			bg.Size = UDim2.fromOffset(math.ceil(w * k), math.ceil(h * k))
		end
		layer:GetPropertyChangedSignal("AbsoluteSize"):Connect(cover)
		cover()

		-- luciérnagas: cada una con su fase, todas desde un solo RenderStepped
		local bichos = {}
		local rnd = Random.new()
		for i = 1, 22 do
			local im = Instance.new("ImageLabel")
			im.Name = "Luciernaga"
			im.BackgroundTransparency = 1
			im.Image = I.c_luciernaga or ""
			local t = rnd:NextNumber(24, 56)
			im.Size = UDim2.fromOffset(t, t)
			im.AnchorPoint = Vector2.new(0.5, 0.5)
			im.ZIndex = 2
			im.Parent = layer
			bichos[i] = {
				im = im, x = rnd:NextNumber(0.03, 0.97), y = rnd:NextNumber(0.35, 0.95),
				dx = rnd:NextNumber(8, 26), dy = rnd:NextNumber(6, 18), v = rnd:NextNumber(0.6, 1.4), fase = rnd:NextNumber(0, 6.28),
			}
		end

		-- lo demás, en un marco de diseño 1920x1080 escalado
		local marco = Instance.new("Frame")
		marco.Name = "Marco"
		marco.BackgroundTransparency = 1
		marco.AnchorPoint = Vector2.new(0.5, 0.5)
		marco.Position = UDim2.fromScale(0.5, 0.5)
		marco.Size = UDim2.fromOffset(1920, 1080)
		marco.ZIndex = 3
		marco.Parent = layer
		local escala = Instance.new("UIScale")
		escala.Parent = marco
		local function ajustar()
			local s = layer.AbsoluteSize
			if s.X > 0 then
				escala.Scale = math.min(s.X / 1920, s.Y / 1080)
			end
		end
		layer:GetPropertyChangedSignal("AbsoluteSize"):Connect(ajustar)
		ajustar()
		local function img(nombre, key, x, y, w, h, z, slice)
			local im = Instance.new("ImageLabel")
			im.Name = nombre
			im.BackgroundTransparency = 1
			im.Image = I[key] or ""
			im.AnchorPoint = Vector2.new(0.5, 0.5)
			im.Position = UDim2.fromOffset(x, y)
			im.Size = UDim2.fromOffset(w, h)
			im.ZIndex = z or 4
			if slice then
				im.ScaleType = Enum.ScaleType.Slice
				im.SliceCenter = slice[1]
				im.SliceScale = slice[2] or 1
			else
				im.ScaleType = Enum.ScaleType.Fit
			end
			im.Parent = marco
			return im
		end
		local function texto(nombre, s, x, y, w, h, tam, peso, col, alin)
			local t = Instance.new("TextLabel")
			t.Name = nombre
			t.BackgroundTransparency = 1
			t.Text = s
			t.FontFace = Font.new(NUNITO, peso)
			t.TextSize = tam
			t.TextColor3 = col
			t.TextXAlignment = alin or Enum.TextXAlignment.Center
			t.AnchorPoint = Vector2.new(0.5, 0.5)
			t.Position = UDim2.fromOffset(x, y)
			t.Size = UDim2.fromOffset(w, h)
			t.TextWrapped = true
			t.ZIndex = 6
			t.Parent = marco
			return t
		end

		img("Logo", "c_logo", 960, 157, 960, 113, 5)
		local burbuja = img("Aviso", "c_aviso_burbuja", 960, 330, 1000, 92, 5, { Rect.new(52, 52, 852, 64), 0.8 })
		img("AvisoCola", "c_aviso_cola", 960, 385, 40, 22, 5)
		img("Audifonos", "c_icono_audifonos", 488, 330, 46, 46, 6)
		texto("AvisoTexto", "Mixing Line es un juego de música: ponte audífonos para vivirlo mejor.", 985, 330, 900, 60, 30,
			Enum.FontWeight.SemiBold, rgb(242, 234, 216))
		local _ = burbuja
		local brillo = img("Brillo", "c_brillo_emblema", 960, 555, 640, 640, 3)
		local sombra = img("Sombra", "c_emblema_sombra", 960, 708, 300, 60, 4)
		local emblema = img("Emblema", "c_emblema", 960, 555, 318, 300, 5)
		local paso = texto("Paso", "Preparando el mundo…", 760, 732, 520, 34, 24, Enum.FontWeight.SemiBold, rgb(201, 187, 164), Enum.TextXAlignment.Left)
		local consejo = texto("Consejo", "", 960, 872, 1100, 40, 24, Enum.FontWeight.Medium, rgb(191, 179, 162))

		-- la barra: el relleno se destapa (no se estira) y la cabeza roja tapa el corte
		local barW, barH = 900, 74
		local barra = Instance.new("Frame")
		barra.Name = "Barra"
		barra.BackgroundTransparency = 1
		barra.AnchorPoint = Vector2.new(0.5, 0.5)
		barra.Position = UDim2.fromOffset(960, 790)
		barra.Size = UDim2.fromOffset(barW, barH)
		barra.ZIndex = 5
		barra.Parent = marco
		local sc = barW / 1020
		local marcoBarra = Instance.new("ImageLabel")
		marcoBarra.Name = "BarraMarco"
		marcoBarra.BackgroundTransparency = 1
		marcoBarra.Image = I.c_barra_marco or ""
		marcoBarra.ScaleType = Enum.ScaleType.Slice
		marcoBarra.SliceCenter = Rect.new(50, 16, 970, 68)
		marcoBarra.SliceScale = sc
		marcoBarra.Size = UDim2.fromScale(1, 1)
		marcoBarra.ZIndex = 5
		marcoBarra.Parent = barra
		local clip = Instance.new("Frame")
		clip.Name = "Clip"
		clip.BackgroundTransparency = 1
		clip.ClipsDescendants = true
		clip.Size = UDim2.fromScale(0, 1)
		clip.ZIndex = 6
		clip.Parent = barra
		local relleno = Instance.new("ImageLabel")
		relleno.Name = "Relleno"
		relleno.BackgroundTransparency = 1
		relleno.Image = I.c_barra_relleno or ""
		relleno.ScaleType = Enum.ScaleType.Slice
		relleno.SliceCenter = Rect.new(50, 18, 970, 66)
		relleno.SliceScale = sc
		relleno.Size = UDim2.fromOffset(barW, barH)
		relleno.ZIndex = 6
		relleno.Parent = clip
		local cabeza = Instance.new("ImageLabel")
		cabeza.Name = "Cabeza"
		cabeza.BackgroundTransparency = 1
		cabeza.Image = I.c_barra_cabeza or ""
		cabeza.AnchorPoint = Vector2.new(0.5, 0.5)
		cabeza.Size = UDim2.fromOffset(48, 48)
		cabeza.ZIndex = 8
		cabeza.Parent = barra
		local pct = BT.crear(barra, "0 %", { alto = 34, estilo = "crema", alin = "centro", pos = UDim2.fromOffset(barW / 2, barH / 2 - 2) })
		pct.ZIndex = 9
		local INI, FIN = 22 / 1020, 1 - 22 / 1020
		local mostrado = 0

		-- el pulso (120 BPM), el vaivén, las luciérnagas y el brillo
		local t0 = os.clock()
		local con
		con = RunService.RenderStepped:Connect(function()
			if not layer.Parent then
				con:Disconnect()
				return
			end
			local t = os.clock() - t0
			local fase = (t % 0.5) / 0.5
			local golpe = fase < 0.5 and (1 + 0.035 * (1 - fase * 2)) or 1
			local bob = math.sin(t / 4 * math.pi * 2) * 10
			emblema.Size = UDim2.fromOffset(318 * golpe, 300 * golpe)
			emblema.Position = UDim2.fromOffset(960, 555 + bob)
			sombra.Size = UDim2.fromOffset(300 * (1 - bob / 120), 60)
			brillo.ImageTransparency = 0.5 + math.sin(t * 1.3) * 0.1
			local c = 48 * (fase < 0.3 and (1 + 0.18 * (1 - fase / 0.3)) or 1)
			cabeza.Size = UDim2.fromOffset(c, c)
			local s = layer.AbsoluteSize
			for _, b in ipairs(bichos) do
				b.im.Position = UDim2.new(b.x, math.sin(t * b.v * 0.6 + b.fase) * b.dx, b.y, math.cos(t * b.v * 0.45 + b.fase) * b.dy)
				b.im.ImageTransparency = 1 - (0.35 + 0.65 * (0.5 + 0.5 * math.sin(b.fase + t * b.v * 2.1)))
			end
			local _ = s
		end)

		local api = {}
		function api.set(frac, textoPaso, textoConsejo)
			frac = math.clamp(frac, 0, 1)
			mostrado += (frac - mostrado) * 0.25
			local x = INI + (FIN - INI) * mostrado
			clip.Size = UDim2.new(x, 0, 1, 0)
			cabeza.Position = UDim2.new(x, 0, 0.5, 0)
			local nuevoPct = string.format("%d %%", math.floor(frac * 100 + 0.5))
			if nuevoPct ~= pct.Name then
				BT.cambiar(pct, nuevoPct)
			end
			paso.Text = textoPaso == "Todo listo" and "¡Listo!" or (textoPaso .. "…")
			if textoConsejo and consejo.Text ~= textoConsejo then
				consejo.Text = textoConsejo
			end
		end
		function api.ready(textoConsejo, onEnter)
			barra.Visible = false
			paso.Visible = false
			consejo.Text = textoConsejo or consejo.Text
			local boton = Instance.new("ImageButton")
			boton.Name = "Boton_Entrar"
			boton.BackgroundTransparency = 1
			boton.Image = I.r_boton_principal_normal or ""
			boton.PressedImage = I.r_boton_principal_presionado or ""
			boton.ScaleType = Enum.ScaleType.Slice
			boton.SliceCenter = Rect.new(52, 52, 464, 114)
			boton.SliceScale = 0.8
			boton.AnchorPoint = Vector2.new(0.5, 0.5)
			boton.Position = UDim2.fromOffset(960, 790)
			boton.Size = UDim2.fromOffset(440, 130)
			boton.ZIndex = 8
			local lista = Instance.new("Frame")
			lista.Name = "CargaLista"
			lista.BackgroundTransparency = 1
			lista.Size = UDim2.fromScale(1, 1)
			lista.ZIndex = 8
			lista.Parent = marco
			boton.Parent = lista
			local etq = BT.crear(boton, "ENTRAR", { alto = 50, estilo = "tinta", alin = "centro", pos = UDim2.fromOffset(220, 63) })
			etq.ZIndex = 9
			local esc = Instance.new("UIScale")
			esc.Parent = boton
			esc.Scale = 0.85
			TweenService:Create(esc, TweenInfo.new(0.4, Enum.EasingStyle.Back), { Scale = 1 }):Play()
			boton.Activated:Connect(onEnter)
		end
		api.layer = layer
		root.Visible = false
		v4 = api
	end)
	if not ok then
		warn("[Carga v5] " .. tostring(err))
	end
end)

local t0 = os.clock()
local initialQueue = math.max(ContentProvider.RequestQueueSize, 1)
local shown = 0
local lineDist = 0
local lineAlpha = 0
local tipClock = os.clock()

local function progress()
	local queue = ContentProvider.RequestQueueSize
	local assets = 1 - math.clamp(queue / initialQueue, 0, 1)
	local time = math.clamp((os.clock() - t0) / MIN_SECONDS, 0, 1)
	local ready = player:GetAttribute("DancingLineReady") == true and 1 or 0.9
	return math.min(assets * 0.5 + time * 0.5, ready)
end

local function statusText(elapsed, ready)
	if ready then
		return "Llamando a los demás"
	elseif ContentProvider.RequestQueueSize == 0 and elapsed > 1.4 then
		return "Montando el escenario"
	elseif game:IsLoaded() then
		return "Afinando la música"
	end
	return "Preparando el mundo"
end

local loaded = false
local entered = false
local conn
conn = RunService.RenderStepped:Connect(function(dt)
	local now = os.clock()
	-- estrellas
	for _, s in ipairs(stars) do
		s.f.BackgroundTransparency = s.base + (1 - s.base) * (0.5 + 0.5 * math.sin(now * s.speed + s.phase)) * 0.8
	end
	-- montañas que derivan
	for _, l in ipairs(layers) do
		l.x = (l.x + l.speed * dt) % 1
		l.f.Position = UDim2.new(-l.x, 0, 0, 0)
	end
	-- la línea: avanza, recoge diamantes, se desvanece al final y vuelve
	lineDist += dt * 260
	if lineDist > totalLen + 140 then
		lineAlpha = math.min(1, lineAlpha + dt * 2.5)
		if lineAlpha >= 1 then
			lineDist = 0
			lineAlpha = 0
			for _, d in ipairs(diamonds) do
				d.taken = false
				d.f.Size = UDim2.new(0, 16, 0, 16)
				d.f.BackgroundTransparency = 0
				d.edge.Transparency = 0.2
				d.shadow.BackgroundTransparency = 0.6
			end
		end
	end
	drawLine(math.min(lineDist, totalLen), lineAlpha)
	for _, d in ipairs(diamonds) do
		if not d.taken then
			-- flota sobre el camino y gira un poco
			local bob = math.sin(now * 2.4 + d.phase) * 3
			d.f.Position = UDim2.new(0, d.at.X, 0, d.at.Y - 18 + bob)
			d.f.Rotation = 45 + math.sin(now * 1.7 + d.phase) * 8
			if lineDist >= d.dist then
				-- la línea llega: estalla
				d.taken = true
				tween(d.f, 0.3, { Size = UDim2.new(0, 30, 0, 30), BackgroundTransparency = 1 })
				tween(d.edge, 0.3, { Transparency = 1 })
				tween(d.shadow, 0.3, { BackgroundTransparency = 1 })
				burst(d.at - Vector2.new(0, 18))
			end
		end
	end
	-- el botón ENTRAR late
	if enter.Visible then
		local k = 0.5 + 0.5 * math.sin(now * 3.2)
		enter.BackgroundTransparency = 0.05 + k * 0.1
		enterStroke.Transparency = k * 0.6
	end
	-- consejo que rota
	if not loaded and now - tipClock > 4.5 then
		tipClock = now
		tip.Text = TIPS[math.random(1, #TIPS)]
	end
end)

-- La carga.
while true do
	local target = progress()
	shown += (target - shown) * 0.08
	fill.Size = UDim2.new(shown, 0, 1, 0)
	percent.Text = string.format("%d%%", math.floor(shown * 100))
	local elapsed = os.clock() - t0
	local ready = player:GetAttribute("DancingLineReady") == true
	doing.Text = statusText(elapsed, ready)
	if v4 then
		pcall(v4.set, shown, doing.Text, tip.Text)
	end
	if (ready and game:IsLoaded() and elapsed >= MIN_SECONDS) or elapsed >= MAX_SECONDS then
		break
	end
	RunService.RenderStepped:Wait()
end
fill.Size = UDim2.new(1, 0, 1, 0)
percent.Text = "100%"
doing.Text = "Todo listo"
loaded = true
if v4 then
	pcall(v4.set, 1, "Todo listo", tip.Text)
end
task.wait(0.4)

-- La barra se va y entra el botón.
for _, l in ipairs({ doing, percent, tip }) do
	tween(l, 0.35, { TextTransparency = 1 })
end
tween(track, 0.35, { BackgroundTransparency = 1 })
tween(fill, 0.35, { BackgroundTransparency = 1 })
task.wait(0.3)
enter.Visible = true
enter.Size = UDim2.new(0, 220, 0, 50)
tween(enter, 0.5, { TextTransparency = 0, BackgroundTransparency = 0.05, Size = UDim2.new(0, 260, 0, 58) }, Enum.EasingStyle.Back)
tween(enterHint, 0.5, { TextTransparency = 0.2 })
if UserInputService.GamepadEnabled then
	enterHint.Text = "Pulsa A para entrar"
end

-- Esperar a que el jugador entre (cualquier toque, clic, tecla o botón).
local function go()
	entered = true
end
-- (18/11/2026) la carga v5 se arma aparte: si llega tarde (la carga ya
-- acabó), se pone al día aquí abajo, en el bucle de esperar
local v5listo = v4 ~= nil
if v4 then
	pcall(v4.ready, tip.Text, go)
end
enter.Activated:Connect(go)
local inputConn = UserInputService.InputBegan:Connect(function(input)
	local kind = input.UserInputType
	if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.Keyboard
		or (kind == Enum.UserInputType.Gamepad1 and (input.KeyCode == Enum.KeyCode.ButtonA or input.KeyCode == Enum.KeyCode.ButtonStart)) then
		go()
	end
end)
while not entered do
	if v4 and not v5listo then
		v5listo = true
		pcall(v4.set, 1, "Todo listo", tip.Text)
		pcall(v4.ready, tip.Text, go)
	end
	task.wait()
end
inputConn:Disconnect()

-- Salida: el botón se aprieta y todo se desvanece a negro y descubre el lobby.
tween(enter, 0.12, { Size = UDim2.new(0, 240, 0, 52) })
task.wait(0.12)
local veil = frame(gui, { name = "Veil", color = NIGHT_DEEP, alpha = 1, z = 60 })
tween(veil, 0.45, { BackgroundTransparency = 0 }).Completed:Wait()
conn:Disconnect()
root:Destroy()
if v4 and v4.layer then
	v4.layer:Destroy()
end
tween(veil, 0.8, { BackgroundTransparency = 1 }).Completed:Wait()
gui:Destroy()
-- La bienvenida (Welcome, en LineClient) espera esta señal para salir.
player:SetAttribute("LoadingDone", true)
