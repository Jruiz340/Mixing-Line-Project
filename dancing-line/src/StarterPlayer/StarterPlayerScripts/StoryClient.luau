--[[
	StoryClient (13/11/2026) — EL PRÓLOGO, fase D de PLAN_HISTORIA_Y_ECONOMIA.md.

	La primera vez que alguien entra (y cuando lo pide desde Perfil):
	  1. LA CINEMÁTICA (≈ 60 s, se puede saltar): la MESA DE MEZCLAS, una
	     consola gigante de nogal y latón flotando en la noche, con cuatro
	     canales; sobre cada uno flota la isla de su mundo (las portadas de
	     LevelCovers). Los faders suben y cada mundo se enciende; llega el
	     Silencio (una bruma de cubos grises) y los apaga uno a uno, y el
	     color se va; queda una chispa en el fader maestro; la chispa es la
	     Línea, que traza su zigzag sobre la consola y le devuelve el color a
	     la primavera; y aparece la Afinadora.
	  2. EL RECORRIDO por el campamento (Story.TOUR): la cámara va a cada
	     sitio y la Afinadora lo cuenta en una frase, con su retrato.
	  3. El premio (StoryDone: 100 notas y un corazón, una sola vez).

	Cada jugador ve su propia historia (todo es local, como los animales).
	Las reglas de estilo: nogal y latón, vóxel, nada infantil; una frase por
	plano; todo se puede saltar.

	StoryClient.play(deps)  deps = { UI, gui, setHud(on), music(on),
	                                restoreLobby(), onDone() }
	StoryClient.buildAfinadora(parent) -> Model
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local Story = require(Modules:WaitForChild("Story"))
local LevelCovers = require(Modules:WaitForChild("LevelCovers"))
local Theme = require(Modules:WaitForChild("Theme"))

local StoryClient = {}

local player = Players.LocalPlayer

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end
local WALNUT, WALNUT_D, WALNUT_L = rgb(88, 60, 40), rgb(46, 31, 22), rgb(120, 84, 56)
local BRASS, BRASS_L = rgb(217, 164, 65), rgb(255, 214, 120)
local CREAM = rgb(242, 234, 216)
local LINE = rgb(232, 87, 74)
local GREY = rgb(150, 150, 158)
local TITLE_FONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy)
local BODY_FONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold)

-- La escena va lejos de todo (el lobby está en -9000, los niveles en 0).
local ORIGIN = Vector3.new(7000, 400, 7000)

local function tween(object, seconds, goal, style, direction)
	local t = TweenService:Create(object, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.InOut), goal)
	t:Play()
	return t
end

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

local function box(parent, size, cf, color, material, extra)
	local p = new("Part", {
		Anchored = true, CanCollide = false, CanQuery = false, CastShadow = false,
		Size = size, CFrame = typeof(cf) == "Vector3" and CFrame.new(cf) or cf, Color = color,
		Material = material or Enum.Material.SmoothPlastic,
		TopSurface = Enum.SurfaceType.Smooth, BottomSurface = Enum.SurfaceType.Smooth,
	}, parent)
	if extra then
		for k, v in pairs(extra) do
			(p :: any)[k] = v
		end
	end
	return p
end

----------------------------------------------------------------------
-- LA AFINADORA (vóxel)
----------------------------------------------------------------------

--[[
	La vieja técnica de sonido del campamento: pelo canoso recogido en un
	moño, gafas redondas, auriculares de latón y nogal al cuello y en la
	cabeza, jersey burdeos, delantal de nogal con bolsillo de latón, botas.
	De cubos, como los personajes de la tienda. Mide ≈ 5,6 studs; su base
	(PrimaryPart "Root") está en los pies.
]]
function StoryClient.buildAfinadora(parent)
	local m = new("Model", { Name = "Afinadora" })
	local root = box(m, Vector3.new(2, 0.2, 1.2), Vector3.new(0, 0.1, 0), rgb(0, 0, 0), nil, { Transparency = 1, Name = "Root" })
	m.PrimaryPart = root
	local skin, hair = rgb(232, 190, 160), rgb(214, 210, 204)
	local sweater, trousers, boots = rgb(146, 52, 66), rgb(70, 58, 64), rgb(52, 36, 28)
	local function part(name, size, pos, color, mat)
		local p = box(m, size, Vector3.new(pos[1], pos[2], pos[3]), color, mat)
		p.Name = name
		return p
	end
	-- piernas y botas
	part("BootL", Vector3.new(0.85, 0.5, 1.1), { -0.48, 0.25, -0.05 }, boots)
	part("BootR", Vector3.new(0.85, 0.5, 1.1), { 0.48, 0.25, -0.05 }, boots)
	part("LegL", Vector3.new(0.75, 1.5, 0.75), { -0.48, 1.25, 0 }, trousers)
	part("LegR", Vector3.new(0.75, 1.5, 0.75), { 0.48, 1.25, 0 }, trousers)
	-- cuerpo y delantal
	part("Torso", Vector3.new(2, 2, 1.1), { 0, 3, 0 }, sweater)
	part("Apron", Vector3.new(1.6, 2.4, 0.12), { 0, 2.55, -0.6 }, WALNUT_L, Enum.Material.WoodPlanks)
	part("ApronStrap", Vector3.new(1.7, 0.18, 1.15), { 0, 3.75, 0 }, WALNUT)
	part("Pocket", Vector3.new(0.7, 0.45, 0.06), { 0, 2.2, -0.68 }, BRASS, Enum.Material.Metal)
	-- brazos (uno un poco adelantado, como explicando)
	part("ArmL", Vector3.new(0.65, 1.9, 0.65), { -1.33, 2.95, 0 }, sweater)
	part("HandL", Vector3.new(0.6, 0.5, 0.6), { -1.33, 1.8, 0 }, skin)
	local armR = box(m, Vector3.new(0.65, 1.9, 0.65), CFrame.new(1.33, 3.05, -0.25) * CFrame.Angles(math.rad(-25), 0, 0), sweater)
	armR.Name = "ArmR"
	box(m, Vector3.new(0.6, 0.5, 0.6), CFrame.new(1.33, 2.0, -0.7), skin).Name = "HandR"
	-- cabeza
	part("Head", Vector3.new(1.6, 1.6, 1.5), { 0, 4.85, 0 }, skin)
	part("Hair", Vector3.new(1.72, 0.55, 1.62), { 0, 5.72, 0.02 }, hair)
	part("HairBack", Vector3.new(1.72, 1.1, 0.4), { 0, 5.15, 0.68 }, hair)
	part("Bun", Vector3.new(0.75, 0.7, 0.75), { 0, 6.2, 0.45 }, hair)
	-- ojos y gafas redondas (dos aros de latón)
	part("EyeL", Vector3.new(0.2, 0.22, 0.05), { -0.36, 4.95, -0.76 }, rgb(40, 30, 30))
	part("EyeR", Vector3.new(0.2, 0.22, 0.05), { 0.36, 4.95, -0.76 }, rgb(40, 30, 30))
	for _, x in ipairs({ -0.36, 0.36 }) do
		local ring = new("Part", {
			Shape = Enum.PartType.Cylinder, Anchored = true, CanCollide = false, CanQuery = false, CastShadow = false,
			Size = Vector3.new(0.06, 0.55, 0.55), Color = BRASS, Material = Enum.Material.Metal, Transparency = 0.15,
			CFrame = CFrame.new(x, 4.95, -0.79) * CFrame.Angles(0, math.rad(90), 0), Name = "Glass",
		}, m)
		ring.Parent = m
	end
	part("Bridge", Vector3.new(0.2, 0.06, 0.05), { 0, 4.98, -0.8 }, BRASS, Enum.Material.Metal)
	part("Smile", Vector3.new(0.5, 0.08, 0.05), { 0, 4.45, -0.76 }, rgb(150, 70, 70))
	-- los auriculares: diadema de latón y cascos de nogal
	part("PhonesBand", Vector3.new(1.9, 0.2, 0.3), { 0, 5.95, -0.05 }, BRASS, Enum.Material.Metal)
	part("PhonesSideL", Vector3.new(0.2, 0.7, 0.3), { -0.95, 5.55, -0.05 }, BRASS, Enum.Material.Metal)
	part("PhonesSideR", Vector3.new(0.2, 0.7, 0.3), { 0.95, 5.55, -0.05 }, BRASS, Enum.Material.Metal)
	part("CupL", Vector3.new(0.35, 0.8, 0.8), { -0.95, 4.95, 0 }, WALNUT, Enum.Material.WoodPlanks)
	part("CupR", Vector3.new(0.35, 0.8, 0.8), { 0.95, 4.95, 0 }, WALNUT, Enum.Material.WoodPlanks)
	m.Parent = parent
	return m
end

-- Que respire: sube y baja un pelín y mueve la cabeza (devuelve parar()).
local function breathe(model, base)
	local alive = true
	local conn
	conn = RunService.RenderStepped:Connect(function()
		if not alive or not model.Parent then
			conn:Disconnect()
			return
		end
		local t = os.clock()
		model:PivotTo(base * CFrame.new(0, math.sin(t * 1.6) * 0.06, 0) * CFrame.Angles(0, math.sin(t * 0.5) * 0.05, 0))
	end)
	return function()
		alive = false
	end
end

----------------------------------------------------------------------
-- La interfaz de la historia: franjas de cine, subtítulos, diálogo
----------------------------------------------------------------------

local function buildOverlay(UI)
	local gui = new("ScreenGui", {
		Name = "StoryGui", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 40,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, player:WaitForChild("PlayerGui"))
	local o = { gui = gui }
	o.fade = new("Frame", { Name = "Fade", BackgroundColor3 = rgb(0, 0, 0), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 50 }, gui)
	o.top = new("Frame", { Name = "BarTop", BackgroundColor3 = rgb(0, 0, 0), Size = UDim2.new(1, 0, 0, 0), ZIndex = 20 }, gui)
	o.bottom = new("Frame", { Name = "BarBottom", BackgroundColor3 = rgb(0, 0, 0), AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 0), ZIndex = 20 }, gui)
	-- los subtítulos, sobre la franja de abajo
	o.speaker = new("TextLabel", {
		Name = "Speaker", BackgroundTransparency = 1, FontFace = TITLE_FONT, TextSize = 15, TextColor3 = BRASS,
		Text = "", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -64), Size = UDim2.new(0.8, 0, 0, 20), ZIndex = 22,
	}, gui)
	o.subtitle = new("TextLabel", {
		Name = "Subtitle", BackgroundTransparency = 1, FontFace = BODY_FONT, TextSize = 22, TextColor3 = CREAM,
		TextWrapped = true, Text = "", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -18),
		Size = UDim2.new(0.8, 0, 0, 48), ZIndex = 22,
	}, gui)
	new("UITextSizeConstraint", { MaxTextSize = 22, MinTextSize = 14 }, o.subtitle)
	o.subtitle.TextScaled = true
	-- saltar
	o.skip = new("TextButton", {
		Name = "Skip", AutoButtonColor = false, BackgroundColor3 = WALNUT_D, BackgroundTransparency = 0.15,
		FontFace = TITLE_FONT, TextSize = 14, TextColor3 = CREAM, Text = "Saltar",
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 70), Size = UDim2.fromOffset(96, 34), ZIndex = 30,
	}, gui)
	new("UICorner", { CornerRadius = UDim.new(0, 10) }, o.skip)
	new("UIStroke", { Color = BRASS, Thickness = 1.2, Transparency = 0.3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o.skip)

	-- EL DIÁLOGO del recorrido: retrato de la Afinadora, su nombre, la frase
	-- y "Siguiente" (latón). Nogal y latón, como Ofertas y Donar.
	local dlg = new("Frame", {
		Name = "Dialog", BackgroundColor3 = WALNUT, AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -24), Size = UDim2.fromOffset(640, 150), Visible = false, ZIndex = 30,
	}, gui)
	new("UICorner", { CornerRadius = UDim.new(0, 20) }, dlg)
	new("UIStroke", { Color = BRASS, Thickness = 2.5 }, dlg)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(255, 236, 214), rgb(150, 132, 120)) }, dlg)
	if UI and UI.fit then
		UI.fit(dlg, 760, 520, 0.55, 1)
	end
	local portrait = new("ViewportFrame", {
		Name = "Portrait", BackgroundColor3 = rgb(30, 22, 16), Position = UDim2.fromOffset(16, 16), Size = UDim2.fromOffset(118, 118),
		Ambient = rgb(190, 180, 180), LightColor = rgb(255, 240, 220), LightDirection = Vector3.new(-0.4, -0.6, -1), ZIndex = 31,
	}, dlg)
	new("UICorner", { CornerRadius = UDim.new(0, 14) }, portrait)
	new("UIStroke", { Color = BRASS, Thickness = 2 }, portrait)
	local face = StoryClient.buildAfinadora(portrait)
	face:PivotTo(CFrame.new(0, 0, 0) * CFrame.Angles(0, math.rad(180), 0))
	local cam = new("Camera", { FieldOfView = 30 }, portrait)
	cam.CFrame = CFrame.lookAt(Vector3.new(0.6, 5.1, 5.4), Vector3.new(0, 4.9, 0))
	portrait.CurrentCamera = cam
	o.dlgName = new("TextLabel", {
		BackgroundTransparency = 1, FontFace = TITLE_FONT, TextSize = 16, TextColor3 = BRASS_L, Text = string.upper(Story.GUIDE_NAME),
		TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(152, 16), Size = UDim2.new(1, -170, 0, 20), ZIndex = 31,
	}, dlg)
	o.dlgText = new("TextLabel", {
		BackgroundTransparency = 1, FontFace = BODY_FONT, TextSize = 18, TextColor3 = CREAM, Text = "", TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
		Position = UDim2.fromOffset(152, 42), Size = UDim2.new(1, -170, 0, 60), ZIndex = 31,
	}, dlg)
	o.next = new("TextButton", {
		Name = "Next", AutoButtonColor = false, BackgroundColor3 = BRASS, FontFace = TITLE_FONT, TextSize = 16,
		TextColor3 = rgb(48, 30, 10), Text = "Siguiente", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -14),
		Size = UDim2.fromOffset(140, 36), ZIndex = 31,
	}, dlg)
	new("UICorner", { CornerRadius = UDim.new(0, 12) }, o.next)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(BRASS_L, BRASS) }, o.next)
	o.dlgStep = new("TextLabel", {
		BackgroundTransparency = 1, FontFace = BODY_FONT, TextSize = 12, TextColor3 = rgb(196, 182, 160), Text = "",
		TextXAlignment = Enum.TextXAlignment.Left, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 152, 1, -20),
		Size = UDim2.fromOffset(200, 16), ZIndex = 31,
	}, dlg)
	o.dialog = dlg
	-- un aro de latón que late sobre el botón que se señala (p. ej. JUGAR)
	o.ring = new("Frame", { Name = "Ring", BackgroundTransparency = 1, Visible = false, ZIndex = 29 }, gui)
	new("UICorner", { CornerRadius = UDim.new(0, 26) }, o.ring)
	new("UIStroke", { Color = BRASS_L, Thickness = 4 }, o.ring)
	return o
end

-- Escribe una frase poco a poco (máquina de escribir).
local function typeText(label, text, seconds)
	label.Text = text
	label.MaxVisibleGraphemes = 0
	local total = utf8.len(text) or #text
	local t0 = os.clock()
	task.spawn(function()
		while label.Parent and label.Text == text do
			local k = math.clamp((os.clock() - t0) / (seconds or 1.2), 0, 1)
			label.MaxVisibleGraphemes = math.floor(total * k)
			if k >= 1 then
				label.MaxVisibleGraphemes = -1
				break
			end
			task.wait()
		end
	end)
end

----------------------------------------------------------------------
-- LA ESCENA: la mesa de mezclas en la noche
----------------------------------------------------------------------

local CHANNEL_GAP = 26
local function channelX(i)
	return (i - 2.5) * CHANNEL_GAP - 12
end

local function buildScene()
	local s = { channels = {} }
	local folder = new("Folder", { Name = "StoryPrologue" }, workspace)
	s.folder = folder
	local O = ORIGIN
	-- el cielo: estrellas de cubitos
	local rng = Random.new(9)
	for _ = 1, 90 do
		local dir = Vector3.new(rng:NextNumber(-1, 1), rng:NextNumber(-0.1, 1), rng:NextNumber(-1, 1)).Unit
		box(folder, Vector3.one * rng:NextNumber(0.5, 1.4), O + dir * rng:NextNumber(220, 320), rgb(255, 244, 220), Enum.Material.Neon)
	end
	-- LA CONSOLA: losa de nogal con filo de latón y su frente inclinado
	local W, D = 140, 54
	box(folder, Vector3.new(W, 5, D), O + Vector3.new(0, -2.5, 0), WALNUT, Enum.Material.WoodPlanks)
	box(folder, Vector3.new(W + 1, 0.5, D + 1), O + Vector3.new(0, 0.1, 0), WALNUT_D, Enum.Material.WoodPlanks)
	box(folder, Vector3.new(W + 1.6, 0.6, 0.6), O + Vector3.new(0, 0.4, -D / 2 - 0.4), BRASS, Enum.Material.Metal)
	box(folder, Vector3.new(W + 1.6, 0.6, 0.6), O + Vector3.new(0, 0.4, D / 2 + 0.4), BRASS, Enum.Material.Metal)
	box(folder, Vector3.new(W, 7, 3), CFrame.new(O + Vector3.new(0, -6, -D / 2 - 1)) * CFrame.Angles(math.rad(-25), 0, 0), WALNUT_D, Enum.Material.WoodPlanks)
	-- patas que se pierden en la oscuridad
	for _, x in ipairs({ -W / 2 + 6, W / 2 - 6 }) do
		for _, z in ipairs({ -D / 2 + 6, D / 2 - 6 }) do
			box(folder, Vector3.new(4, 60, 4), O + Vector3.new(x, -35, z), WALNUT_D, Enum.Material.WoodPlanks)
		end
	end
	-- LOS CUATRO CANALES
	for i, ch in ipairs(Story.CHANNELS) do
		local x = channelX(i)
		local c = { def = ch, leds = {} }
		local color = rgb(ch.color[1], ch.color[2], ch.color[3])
		c.color = color
		-- la ranura del fader y su perilla de latón
		box(folder, Vector3.new(2.2, 0.3, 30), O + Vector3.new(x, 0.45, 4), rgb(20, 14, 10))
		c.knobLow = O + Vector3.new(x, 1.3, 16)
		c.knobHigh = O + Vector3.new(x, 1.3, -8)
		c.knob = box(folder, Vector3.new(5, 1.6, 2.6), c.knobLow, BRASS, Enum.Material.Metal)
		-- los pilotos (una columna que se enciende)
		for k = 1, 8 do
			local led = box(folder, Vector3.new(1.4, 0.5, 1.4), O + Vector3.new(x + 5, 0.45, 18 - k * 3.2), rgb(40, 34, 30), Enum.Material.SmoothPlastic)
			c.leds[k] = led
		end
		-- su nombre en el frente, en latón
		local plate = box(folder, Vector3.new(16, 2.4, 0.3), CFrame.new(O + Vector3.new(x, -4.6, -D / 2 - 2.4)) * CFrame.Angles(math.rad(-25), 0, 0), WALNUT_D)
		local sg = new("SurfaceGui", { Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 40, LightInfluence = 0 }, plate)
		new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), FontFace = TITLE_FONT, TextScaled = true, TextColor3 = BRASS_L, Text = ch.label }, sg)
		-- LA ISLA de su mundo, flotando encima (la portada, en pequeño)
		local island = new("Model", { Name = "Island_" .. ch.id })
		local level = { theme = ch.cover, world = ch.id }
		pcall(function()
			LevelCovers.build(island, level, (Theme.get(level)))
		end)
		-- fuera el sol y las nubes de la portada: aquí el cielo es la noche
		for _, d in ipairs(island:GetDescendants()) do
			if d:IsA("BasePart") and (d.Name == "Sky" or (d:IsA("Part") and d.Shape == Enum.PartType.Cylinder and d.Size.X < 0.5)) then
				d:Destroy()
			end
		end
		island.Parent = folder
		pcall(function()
			island:ScaleTo(0.3)
		end)
		c.islandAt = O + Vector3.new(x, 24, -6)
		island:PivotTo(CFrame.new(c.islandAt))
		c.island = island
		-- su luz
		local anchor = box(folder, Vector3.new(1, 1, 1), c.islandAt + Vector3.new(0, 6, -6), color, nil, { Transparency = 1 })
		c.light = new("PointLight", { Color = Color3.new(1, 1, 1):Lerp(color, 0.35), Range = 24, Brightness = 0, Shadows = false }, anchor)
		-- los colores de verdad, para apagarlos y devolverlos
		c.colors = {}
		for _, d in ipairs(island:GetDescendants()) do
			if d:IsA("BasePart") then
				c.colors[d] = d.Color
			end
		end
		s.channels[i] = c
	end
	-- LAS LÁMPARAS: luz cálida sobre la consola (si no, la noche se lo come todo)
	for k = -2, 2 do
		local lamp = box(folder, Vector3.new(1, 1, 1), O + Vector3.new(k * 30, 9, 12), rgb(0, 0, 0), nil, { Transparency = 1 })
		new("PointLight", { Color = rgb(255, 214, 170), Range = 26, Brightness = 1.1, Shadows = false }, lamp)
	end
	-- EL MAESTRO: al final a la derecha, con su perilla roja
	s.masterX = channelX(4) + CHANNEL_GAP + 6
	box(folder, Vector3.new(2.6, 0.3, 30), O + Vector3.new(s.masterX, 0.45, 4), rgb(20, 14, 10))
	s.masterKnob = box(folder, Vector3.new(6, 1.8, 3), O + Vector3.new(s.masterX, 1.4, 6), rgb(140, 46, 40), Enum.Material.Metal)
	-- LA CHISPA (invisible hasta su plano)
	s.spark = box(folder, Vector3.new(1.4, 1.4, 1.4), O + Vector3.new(s.masterX, 3.2, 6), LINE, Enum.Material.Neon, { Transparency = 1 })
	s.sparkLight = new("PointLight", { Color = LINE, Range = 14, Brightness = 0, Shadows = false }, s.spark)
	-- EL SILENCIO: una bruma de cubos grises, fuera por la izquierda
	s.fog = {}
	for k = 1, 46 do
		local size = rng:NextNumber(3, 9)
		local p = box(folder, Vector3.one * size, O + Vector3.new(-W / 2 - 60 - rng:NextNumber(0, 30), rng:NextNumber(-6, 34), rng:NextNumber(-D / 2, D / 2)), rgb(118, 118, 128), nil, { Transparency = 1 })
		s.fog[k] = { part = p, offset = rng:NextNumber(0, 40), y = p.Position.Y, z = p.Position.Z, wobble = rng:NextNumber(0, 6) }
	end
	-- LA AFINADORA, al lado del maestro (aparece en su plano)
	s.guide = StoryClient.buildAfinadora(folder)
	-- su luz, como un farol en la mano (que se le vea la cara)
	new("PointLight", { Color = rgb(255, 222, 180), Range = 14, Brightness = 2, Shadows = false }, s.guide:FindFirstChild("HandR"))
	s.guideAt = CFrame.new(O + Vector3.new(s.masterX + 14, 0.3, -12)) * CFrame.Angles(0, math.rad(200), 0)
	s.guide:PivotTo(s.guideAt + Vector3.new(0, -12, 0))
	for _, d in ipairs(s.guide:GetDescendants()) do
		if d:IsA("BasePart") and d.Name ~= "Root" then
			d:SetAttribute("Alpha", d.Transparency)
		end
	end
	return s
end

-- Pinta una isla entre su color y el gris del Silencio (k = 0 color, 1 gris).
local function greyIsland(c, k, seconds)
	for part, color in pairs(c.colors) do
		if part.Parent then
			local goal = color:Lerp(GREY:Lerp(Color3.new(0, 0, 0), 0.25), k)
			if seconds and seconds > 0 then
				tween(part, seconds, { Color = goal })
			else
				part.Color = goal
			end
		end
	end
end

local function setLeds(c, n, color)
	for k, led in ipairs(c.leds) do
		local on = k <= n
		led.Material = on and Enum.Material.Neon or Enum.Material.SmoothPlastic
		led.Color = on and (k >= 7 and LINE or color) or rgb(40, 34, 30)
	end
end

----------------------------------------------------------------------
-- La cinemática
----------------------------------------------------------------------

local function saveLighting()
	local saved = {
		Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient, ClockTime = Lighting.ClockTime,
		FogColor = Lighting.FogColor, FogStart = Lighting.FogStart, FogEnd = Lighting.FogEnd, Brightness = Lighting.Brightness,
	}
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmosphere then
		saved.atmosphere = atmosphere
		saved.atmosParent = atmosphere.Parent
		atmosphere.Parent = nil
	end
	return saved
end

local function restoreLighting(saved)
	for k, v in pairs(saved) do
		if k ~= "atmosphere" and k ~= "atmosParent" then
			(Lighting :: any)[k] = v
		end
	end
	if saved.atmosphere then
		saved.atmosphere.Parent = saved.atmosParent
	end
end

local function cinematic(o, deps, skipped)
	local camera = workspace.CurrentCamera
	local s = buildScene()
	local O = ORIGIN
	local saved = saveLighting()
	Lighting.ClockTime = 0
	Lighting.Ambient = rgb(128, 118, 132)
	Lighting.OutdoorAmbient = rgb(130, 120, 140)
	Lighting.Brightness = 2
	Lighting.FogColor = rgb(10, 8, 16)
	Lighting.FogStart = 200
	Lighting.FogEnd = 900
	local cc = new("ColorCorrectionEffect", { Name = "StoryGrade", Saturation = 0, Contrast = 0.05, TintColor = rgb(255, 246, 236) }, Lighting)
	-- empiezan apagados
	for _, c in ipairs(s.channels) do
		greyIsland(c, 0.85)
		setLeds(c, 0, c.color)
	end
	-- la música (la de Primera Luz, suave)
	local music = new("Sound", { SoundId = "rbxassetid://9045830879", Volume = 0, Looped = false }, workspace)
	music:Play()
	tween(music, 3, { Volume = 0.45 }, Enum.EasingStyle.Linear)

	camera.CameraType = Enum.CameraType.Scriptable
	local function shot(from, to, look, lookTo, seconds)
		camera.CFrame = CFrame.lookAt(from, look)
		local v = new("CFrameValue", { Value = CFrame.lookAt(from, look) })
		local conn = v.Changed:Connect(function(cf)
			camera.CFrame = cf
		end)
		local t = tween(v, seconds, { Value = CFrame.lookAt(to, lookTo or look) }, Enum.EasingStyle.Sine)
		t.Completed:Connect(function()
			conn:Disconnect()
			v:Destroy()
		end)
		return t
	end
	-- espera que se corta si se salta
	local function hold(seconds)
		local t0 = os.clock()
		while os.clock() - t0 < seconds do
			if skipped() then
				return false
			end
			task.wait(0.05)
		end
		return true
	end
	-- el Silencio avanza de izquierda a derecha (x de la bruma, de 0 a 1)
	local fogT = -1
	local fogConn = RunService.RenderStepped:Connect(function()
		if fogT < 0 then
			return
		end
		local t = os.clock()
		for _, f in ipairs(s.fog) do
			local x = -140 / 2 - 60 + fogT * 260 - f.offset
			f.part.Position = O + Vector3.new(x, f.y + math.sin(t * 0.8 + f.wobble) * 1.5, f.z)
		end
	end)

	local beats = {}
	beats.open = function(sec)
		shot(O + Vector3.new(-26, 66, -100), O + Vector3.new(-8, 38, -68), O + Vector3.new(0, 14, 0), O + Vector3.new(0, 16, 0), sec)
		tween(o.fade, 2.5, { BackgroundTransparency = 1 })
	end
	beats.channels = function(sec)
		local first, last = channelX(1), channelX(4)
		shot(O + Vector3.new(first - 6, 26, -36), O + Vector3.new(last + 6, 26, -36), O + Vector3.new(first, 22, -6), O + Vector3.new(last, 22, -6), sec)
		for i, c in ipairs(s.channels) do
			task.delay((i - 1) * (sec / 4.4), function()
				tween(c.knob, 1.2, { Position = c.knobHigh }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				greyIsland(c, 0, 1.2)
				tween(c.light, 1.2, { Brightness = 2.2 })
				for k = 1, 8 do
					task.delay(k * 0.08, function()
						setLeds(c, k, c.color)
					end)
				end
			end)
		end
	end
	beats.silence = function(sec)
		shot(O + Vector3.new(-86, 30, -52), O + Vector3.new(-48, 34, -74), O + Vector3.new(0, 14, 0), O + Vector3.new(10, 14, 0), sec)
		for _, f in ipairs(s.fog) do
			tween(f.part, 1.5, { Transparency = 0.25 })
		end
		fogT = 0
		local v = new("NumberValue", { Value = 0 })
		v.Changed:Connect(function(x)
			fogT = x
		end)
		tween(v, sec, { Value = 1.15 }, Enum.EasingStyle.Linear)
		tween(cc, sec, { Saturation = -0.35 }, Enum.EasingStyle.Linear)
		for i, c in ipairs(s.channels) do
			task.delay(sec * (0.12 + (i - 1) * 0.2), function()
				tween(c.knob, 0.6, { Position = c.knobLow }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
				greyIsland(c, 1, 1.4)
				tween(c.light, 1, { Brightness = 0 })
				setLeds(c, 0, c.color)
			end)
		end
		tween(music, sec, { Volume = 0.08 }, Enum.EasingStyle.Linear)
	end
	beats.spark = function(sec)
		local at = s.spark.Position
		shot(at + Vector3.new(-16, 9, -20), at + Vector3.new(-8, 5, -11), at, at, sec)
		for _, f in ipairs(s.fog) do
			tween(f.part, 2, { Transparency = 1 })
		end
		task.delay(1.2, function()
			s.spark.Transparency = 0
			tween(s.sparkLight, 0.6, { Brightness = 3 })
			-- late
			for k = 1, 4 do
				task.delay(k * 1.1, function()
					s.spark.Size = Vector3.one * 2
					tween(s.spark, 0.5, { Size = Vector3.one * 1.4 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				end)
			end
		end)
		tween(music, sec, { Volume = 0.35 }, Enum.EasingStyle.Linear)
	end
	beats.line = function(sec)
		-- la Línea sale del maestro y cruza la consola en zigzag a 90°,
		-- girando con el pulso, y devuelve el color a la primavera
		tween(cc, sec, { Saturation = 0 }, Enum.EasingStyle.Linear)
		local y = 1.4
		local points = {}
		local x, z = s.masterX, 6
		local O2 = O + Vector3.new(0, y, 0)
		table.insert(points, O2 + Vector3.new(x, 0, z))
		local legs = { { 0, -14 }, { -26, 0 }, { 0, 12 }, { -24, 0 }, { 0, -16 }, { -26, 0 }, { 0, 14 }, { -28, 0 } }
		for _, leg in ipairs(legs) do
			x += leg[1]
			z += leg[2]
			table.insert(points, O2 + Vector3.new(x, 0, z))
		end
		local total = 0
		for k = 1, #points - 1 do
			total += (points[k + 1] - points[k]).Magnitude
		end
		local speed = total / (sec - 1.5)
		local head = s.spark
		local segs = {}
		for k = 1, #points - 1 do
			segs[k] = box(s.folder, Vector3.new(0.1, 0.1, 0.1), O - Vector3.new(0, 80, 0), LINE, Enum.Material.SmoothPlastic)
		end
		local t0 = os.clock()
		local springDone = false
		local conn
		conn = RunService.RenderStepped:Connect(function()
			local d = (os.clock() - t0) * speed
			local acc = 0
			local at = points[1]
			for k = 1, #points - 1 do
				local a, b = points[k], points[k + 1]
				local len = (b - a).Magnitude
				local shown = math.clamp(d - acc, 0, len)
				local dir = (b - a).Unit
				if shown > 0 then
					local tip = a + dir * shown
					local cf = CFrame.lookAt((a + tip) / 2, tip + dir * 0.01)
					segs[k].CFrame = cf
					segs[k].Size = Vector3.new(1.6, 1.6, shown + 1.6)
					at = tip
				end
				acc += len
			end
			head.Position = at + Vector3.new(0, 0.3, 0)
			-- la cámara la sigue como en el juego, desde arriba en diagonal
			camera.CFrame = CFrame.lookAt(at + Vector3.new(16, 22, -22), at)
			-- al pasar por la primavera, vuelve su color
			if not springDone and at.X < O.X + channelX(1) + 8 then
				springDone = true
				local c = s.channels[1]
				greyIsland(c, 0, 1.5)
				tween(c.light, 1.5, { Brightness = 2.5 })
				tween(c.knob, 1, { Position = c.knobHigh }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				setLeds(c, 8, c.color)
			end
			if d >= total or skipped() then
				conn:Disconnect()
			end
		end)
		tween(music, 2, { Volume = 0.5 })
	end
	beats.guide = function(sec)
		-- la Afinadora sube desde la sombra junto al maestro
		local stop = breathe(s.guide, s.guideAt)
		s.guide:PivotTo(s.guideAt)
		local headAt = (s.guideAt * CFrame.new(0, 4.9, 0)).Position
		local front = (s.guideAt * CFrame.new(0, 0, -1)).Position - s.guideAt.Position
		shot(headAt + front * 14 + Vector3.new(4, 1, 0), headAt + front * 8 + Vector3.new(2, 0.5, 0), headAt, headAt, sec)
		task.delay(sec, stop)
	end
	beats.close = function(sec)
		tween(o.fade, sec * 0.8, { BackgroundTransparency = 0 })
		tween(music, sec, { Volume = 0 })
	end

	-- las franjas de cine entran
	o.fade.BackgroundTransparency = 0
	tween(o.top, 0.8, { Size = UDim2.new(1, 0, 0.11, 0) })
	tween(o.bottom, 0.8, { Size = UDim2.new(1, 0, 0.11, 0) })
	local step = 1
	for _, shotDef in ipairs(Story.PROLOGUE) do
		if skipped() then
			break
		end
		if deps.funnel then
			deps.funnel(step, "prologo-" .. shotDef.beat)
		end
		step += 1
		o.speaker.Text = shotDef.speaker and string.upper(shotDef.speaker) or ""
		typeText(o.subtitle, shotDef.text, math.min(2.2, #shotDef.text / 30))
		local ok, err = pcall(beats[shotDef.beat], shotDef.seconds)
		if not ok then
			warn("[StoryClient] plano " .. shotDef.beat .. ": " .. tostring(err))
		end
		if not hold(shotDef.seconds) then
			break
		end
	end
	-- recoger todo
	o.fade.BackgroundTransparency = 0
	fogConn:Disconnect()
	music:Destroy()
	cc:Destroy()
	s.folder:Destroy()
	restoreLighting(saved)
	o.subtitle.Text = ""
	o.speaker.Text = ""
	tween(o.top, 0.5, { Size = UDim2.new(1, 0, 0, 0) })
	tween(o.bottom, 0.5, { Size = UDim2.new(1, 0, 0, 0) })
	return step
end

----------------------------------------------------------------------
-- El recorrido por el campamento
----------------------------------------------------------------------

local function findTarget(name)
	local lobby = workspace:FindFirstChild("Lobby")
	local inst = lobby and lobby:FindFirstChild(name, true)
	if not inst then
		return nil
	end
	if inst:IsA("BasePart") then
		return inst.Position, inst.Size
	end
	if inst:IsA("Model") then
		local cf, size = inst:GetBoundingBox()
		return cf.Position, size
	end
	return nil
end

local function tour(o, deps, skippedTour, firstStep)
	local camera = workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Scriptable
	local plazaAt = findTarget("Plaza") or Vector3.new(-9000, 5, -9000)
	-- la Afinadora espera en la plaza, junto a ti
	local guide = StoryClient.buildAfinadora(workspace)
	local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local base = hrp and hrp.CFrame or CFrame.new(plazaAt)
	local guideAt = CFrame.lookAt((base * CFrame.new(4, -2.8, -6)).Position, base.Position * Vector3.new(1, 0, 1) + Vector3.new(0, (base * CFrame.new(4, -2.8, -6)).Y, 0))
	guide:PivotTo(guideAt)
	local stopBreath = breathe(guide, guideAt)

	o.dialog.Visible = true
	if deps.UI and deps.UI.pop then
		deps.UI.pop(o.dialog, 1.04)
	end
	local advance = false
	local nextConn = o.next.MouseButton1Click:Connect(function()
		if deps.UI and deps.UI.click then
			deps.UI.click()
		end
		advance = true
	end)
	local function moveCamera(target, size, first)
		local dist = math.clamp(((size and size.Magnitude) or 30) * 0.9, 26, 80)
		local fromDir = (target - plazaAt) * Vector3.new(1, 0, 1)
		if fromDir.Magnitude < 1 then
			fromDir = Vector3.new(0, 0, 1)
		end
		-- desde la plaza hacia el sitio, un poco por encima
		local eye = target - fromDir.Unit * dist + Vector3.new(0, dist * 0.55, 0)
		if first then
			eye = target + Vector3.new(-30, 36, 40)
		end
		local v = new("CFrameValue", { Value = camera.CFrame })
		local conn = v.Changed:Connect(function(cf)
			camera.CFrame = cf
		end)
		local t = tween(v, 1.4, { Value = CFrame.lookAt(eye, target) }, Enum.EasingStyle.Sine)
		t.Completed:Wait()
		conn:Disconnect()
		v:Destroy()
	end
	local step = firstStep
	for i, stop in ipairs(Story.TOUR) do
		if skippedTour() then
			break
		end
		if deps.funnel then
			deps.funnel(step, "recorrido-" .. stop.id)
		end
		step += 1
		local target, size = findTarget(stop.find)
		if stop.find == "Plaza" and i == 1 then
			target = plazaAt
		end
		o.ring.Visible = false
		if target then
			moveCamera(target, size, i == 1)
		end
		-- un botón señalado (JUGAR): el HUD se ve en estas paradas
		if stop.ui and deps.uiTarget then
			local b = deps.uiTarget(stop.ui)
			if deps.setHud then
				deps.setHud(true)
			end
			if b then
				local pad = 10
				local inset = game:GetService("GuiService"):GetGuiInset().Y
				o.ring.Position = UDim2.fromOffset(b.AbsolutePosition.X - pad, b.AbsolutePosition.Y - pad + inset)
				o.ring.Size = UDim2.fromOffset(b.AbsoluteSize.X + pad * 2, b.AbsoluteSize.Y + pad * 2)
				o.ring.Visible = true
			end
		elseif deps.setHud then
			deps.setHud(false)
		end
		o.dlgStep.Text = string.format("%d de %d", i, #Story.TOUR)
		o.next.Text = i == #Story.TOUR and "¡A jugar!" or "Siguiente"
		typeText(o.dlgText, stop.text, 1.1)
		advance = false
		while not advance and not skippedTour() do
			if o.ring.Visible then
				local k = 0.5 + 0.5 * math.sin(os.clock() * 5)
				o.ring.UIStroke.Transparency = 0.1 + k * 0.5
			end
			task.wait(0.03)
		end
	end
	nextConn:Disconnect()
	o.dialog.Visible = false
	o.ring.Visible = false
	stopBreath()
	-- ella se queda en la plaza (tu Afinadora): hablarle repite el recorrido
	guide.Name = "AfinadoraPlaza"
	local prompt = new("ProximityPrompt", {
		ActionText = "Hablar", ObjectText = Story.GUIDE_NAME, HoldDuration = 0, MaxActivationDistance = 12, RequiresLineOfSight = false,
	}, guide:FindFirstChild("Torso"))
	prompt.Triggered:Connect(function()
		if deps.replay then
			deps.replay()
		end
	end)
	breathe(guide, guideAt)
	camera.CameraType = Enum.CameraType.Custom
	return step
end

----------------------------------------------------------------------
-- Todo junto
----------------------------------------------------------------------

local running = false

--[[
	deps: UI, setHud(on), music(on), restoreLobby(), uiTarget(name) ->
	GuiObject, funnel(step, name), onDone(reward), replay(),
	tourOnly (true: sin cinemática, solo el recorrido).
]]
function StoryClient.play(deps)
	if running then
		return
	end
	running = true
	local o = buildOverlay(deps.UI)
	local skipCine, skipTour = false, false
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	local walk, jump = humanoid and humanoid.WalkSpeed, humanoid and humanoid.JumpPower
	if humanoid then
		humanoid.WalkSpeed = 0
		humanoid.JumpPower = 0
	end
	if deps.setHud then
		deps.setHud(false)
	end
	if deps.music then
		deps.music(false)
	end
	local inTour = false
	o.skip.MouseButton1Click:Connect(function()
		if inTour then
			skipTour = true
		else
			skipCine = true
		end
	end)
	-- quitar las de la anterior Afinadora de la plaza (si se repite)
	local old = workspace:FindFirstChild("AfinadoraPlaza")
	if old then
		old:Destroy()
	end

	local ok, err = pcall(function()
		local step = 1
		if not deps.tourOnly then
			step = cinematic(o, deps, function()
				return skipCine
			end)
		end
		-- de vuelta al campamento
		if deps.restoreLobby then
			deps.restoreLobby()
		end
		if deps.music then
			deps.music(true)
		end
		tween(o.fade, 1.2, { BackgroundTransparency = 1 })
		inTour = true
		o.skip.Text = "Saltar"
		tour(o, deps, function()
			return skipTour
		end, step)
	end)
	if not ok then
		warn("[StoryClient] " .. tostring(err))
	end
	-- recoger y premiar
	workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	if humanoid then
		humanoid.WalkSpeed = walk or 16
		humanoid.JumpPower = jump or 50
	end
	if deps.setHud then
		deps.setHud(true)
	end
	o.gui:Destroy()
	running = false
	local reward
	-- si algo falló, no se marca como visto: se verá la próxima vez
	if not ok then
		if deps.onDone then
			deps.onDone(nil, true)
		end
		return
	end
	pcall(function()
		local r = Modules:WaitForChild("Remotes"):WaitForChild("StoryDone"):InvokeServer()
		reward = typeof(r) == "table" and r.reward or nil
	end)
	if deps.onDone then
		deps.onDone(reward)
	end
end

function StoryClient.isRunning()
	return running
end

return StoryClient
