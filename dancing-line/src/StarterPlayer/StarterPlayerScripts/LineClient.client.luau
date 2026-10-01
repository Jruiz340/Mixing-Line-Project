--[[
	LineClient
	Todo el juego corre en el cliente. En un juego de precision, mandar cada
	toque al servidor y esperar respuesta agrega latencia que arruina la sensacion.
	El servidor valida el RESULTADO final (ver ProgressService), no el movimiento.

	LA DECISION IMPORTANTE DE ESTE ARCHIVO:
	la posicion de la linea NO se acumula frame a frame. Se calcula desde el
	tiempo de la cancion. Si hay un tiron de lag, la linea se recoloca donde
	deberia estar en vez de quedarse atras para siempre.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ContentProvider = game:GetService("ContentProvider")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Config = require(Modules:WaitForChild("Config"))

local Chart = require(Modules:WaitForChild("Chart"))
local PathBuilder = require(Modules:WaitForChild("PathBuilder"))
local Theme = require(Modules:WaitForChild("Theme"))
local Scenery = require(Modules:WaitForChild("Scenery"))
local Stage = require(Modules:WaitForChild("Stage"))
local World = require(Modules:WaitForChild("World"))
local Lobby = require(Modules:WaitForChild("Lobby"))
local LevelEditor = require(script.Parent:WaitForChild("LevelEditor"))
local LevelData = require(Modules:WaitForChild("LevelData"))
local EditorHome = require(script.Parent:WaitForChild("EditorHome"))
local Editor = require(script.Parent:WaitForChild("Editor"))

local Remotes = Modules:WaitForChild("Remotes")
local reportRun = Remotes:WaitForChild("ReportRun")
local getProgress = Remotes:WaitForChild("GetProgress")
local getGhost = Remotes:WaitForChild("GetGhost")
local addCommunityLevel = Remotes:WaitForChild("AddCommunityLevel")
local getCommunityLevels = Remotes:WaitForChild("GetCommunityLevels")
local setSettings = Remotes:WaitForChild("SetSettings")
local setPresence = Remotes:WaitForChild("SetPresence")
-- Los del editor de niveles, en una tabla (ver el limite de locales).
local editorRemotes = {
	save = Remotes:WaitForChild("EditorSave"),
	list = Remotes:WaitForChild("EditorList"),
	load = Remotes:WaitForChild("EditorLoad"),
	delete = Remotes:WaitForChild("EditorDelete"),
	official = Remotes:WaitForChild("EditorOfficial"),
	officials = Remotes:WaitForChild("GetOfficialLevels"),
	history = Remotes:WaitForChild("EditorHistory"),
	restore = Remotes:WaitForChild("EditorRestore"),
}
local isEditor = Config.editors[Players.LocalPlayer.UserId] == true

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- El camino siempre avanza sobre la diagonal +X +Z.
local LOOK_DIR = Vector3.new(1, 0, 1).Unit

----------------------------------------------------------------------
-- Interfaz
----------------------------------------------------------------------

local UI = require(script.Parent:WaitForChild("UI"))

local gui = Instance.new("ScreenGui")
gui.Name = "DancingLineHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
-- Sibling: cada elemento se dibuja encima de su padre, y el ZIndex solo
-- ordena entre hermanos. En Global, un panel con ZIndex alto tapa a sus
-- propios textos (ZIndex 1) y se ve como un cuadro vacio.
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

--[[
	Luau admite como mucho 200 variables locales por ambito, y este archivo
	ya se paso una vez ("Out of local registers"). Por eso los elementos de
	interfaz que van juntos viven en tablas (hud, results, chips, gems, sfx)
	y no como locales sueltos: una tabla cuesta un solo registro.
]]

-- HUD de partida: nombre del nivel y porcentaje grande arriba a la izquierda,
-- y una barra fina pegada al borde superior que se llena con la cancion.
local hud = {}
hud.frame = Instance.new("Frame")
hud.frame.Name = "HUD"
hud.frame.BackgroundTransparency = 1
hud.frame.Size = UDim2.new(0, 360, 0, 110)
hud.frame.Position = UDim2.new(0, 28, 0, 20)
hud.frame.Parent = gui

hud.levelName = UI.text(hud.frame, {
	size = 15, font = UI.font.bold, tone = "inkSoft", align = "Left",
	position = UDim2.new(0, 0, 0, 0), height = 22,
})
hud.progress = UI.text(hud.frame, {
	size = 48, font = UI.font.display, align = "Left",
	position = UDim2.new(0, 0, 0, 18), height = 56,
})
hud.progress.TextStrokeTransparency = 0.8

-- Diamantes: los diez en fila debajo del porcentaje, que se van llenando,
-- y el conteo al lado. La misma gema de la tarjeta de resultados.
hud.diamond = Instance.new("Frame")
hud.diamond.Name = "Diamonds"
hud.diamond.BackgroundTransparency = 1
hud.diamond.Size = UDim2.new(0, 200, 0, 20)
hud.diamond.Position = UDim2.new(0, 0, 0, 78)
hud.diamond.Visible = false
hud.diamond.Parent = hud.frame
UI.list(hud.diamond, 2, true)
hud.gems = {}
for i = 1, World.DIAMONDS do
	hud.gems[i] = UI.diamond(hud.diamond, 18, i)
end
hud.diamondLabel = UI.text(hud.frame, {
	size = 14, font = UI.font.bold, tone = "inkSoft", align = "Left",
	position = UDim2.new(0, 206, 0, 78), height = 20, width = UDim2.new(0, 60, 0, 20),
})

-- Lectura de precision: cuantos milisegundos antes o despues del beat cayo el giro.
hud.timing = UI.text(hud.frame, {
	size = 14, font = UI.font.bold, align = "Left",
	position = UDim2.new(0, 262, 0, 78), height = 20, width = UDim2.new(0, 90, 0, 20),
})

hud.bar = Instance.new("Frame")
hud.bar.Name = "ProgressBar"
hud.bar.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
hud.bar.BackgroundTransparency = 0.72
hud.bar.BorderSizePixel = 0
hud.bar.Size = UDim2.new(1, 0, 0, 5)
hud.bar.Visible = false
hud.bar.Parent = gui

hud.fill = Instance.new("Frame")
hud.fill.Name = "Fill"
UI.bind(hud.fill, function(p)
	hud.fill.BackgroundColor3 = p.accent
end)
hud.fill.BorderSizePixel = 0
hud.fill.Size = UDim2.new(0, 0, 1, 0)
hud.fill.Parent = hud.bar

-- Guia: el interruptor vive en el HUD, arriba a la derecha, porque es una
-- decision que se toma mirando el nivel, no desde un menu de ajustes.
hud.guideButton = UI.button(gui, {
	name = "GuideToggle", text = "", size = 14, height = 36,
	width = UDim2.new(0, 150, 0, 36), radius = 18,
})
hud.guideButton.AnchorPoint = Vector2.new(1, 0)
hud.guideButton.Position = UDim2.new(1, -24, 0, 24)
hud.guideButton.Visible = false

-- Pausa: un boton redondo al lado de la guia (y la tecla P).
hud.pauseButton = UI.button(gui, {
	name = "Pause", text = "II", size = 16, font = UI.font.display,
	width = UDim2.new(0, 40, 0, 36), radius = 18,
})
hud.pauseButton.AnchorPoint = Vector2.new(1, 0)
hud.pauseButton.Position = UDim2.new(1, -182, 0, 24)
hud.pauseButton.Visible = false

--[[
	El menu de pausa: la musica se detiene y la linea se queda donde esta.
	Trae los ajustes que se tocan mientras se juega (musica y guia) y las
	tres salidas: seguir, reintentar, menu. Al seguir hay una cuenta corta
	para recuperar el ritmo antes de que la cancion arranque.
]]
local pauseUI: { [string]: any } = {}
pauseUI.dim = Instance.new("Frame")
pauseUI.dim.Name = "PauseDim"
pauseUI.dim.BackgroundColor3 = Color3.new(0, 0, 0)
pauseUI.dim.BackgroundTransparency = 0.45
pauseUI.dim.BorderSizePixel = 0
pauseUI.dim.Size = UDim2.new(1, 0, 1, 0)
pauseUI.dim.Visible = false
pauseUI.dim.ZIndex = 30
pauseUI.dim.Parent = gui

pauseUI.card = UI.panel(pauseUI.dim, {
	name = "Pause", size = UDim2.new(0, 400, 0, 0), position = UDim2.new(0.5, 0, 0.5, 0),
	padding = 26, paddingX = 30,
})
pauseUI.card.AutomaticSize = Enum.AutomaticSize.Y
UI.list(pauseUI.card, 10)
UI.text(pauseUI.card, { text = "Pausa", size = 30, font = UI.font.display, order = 1, height = 40 })
pauseUI.level = UI.text(pauseUI.card, { size = 14, font = UI.font.bold, tone = "inkSoft", order = 2, height = 20 })
pauseUI.musicLabel = UI.text(pauseUI.card, { text = "Música", size = 13, font = UI.font.bold, tone = "inkDim", align = "Left", order = 3, height = 18 })
-- pauseUI.music se crea al final, cuando ya existe la funcion que aplica el ajuste.
pauseUI.guide = UI.button(pauseUI.card, { name = "Guide", text = "", size = 14, order = 5, height = 40 })
pauseUI.resume = UI.button(pauseUI.card, { name = "Resume", text = "Continuar", size = 17, role = "primary", order = 6, height = 48 })
pauseUI.row = Instance.new("Frame")
pauseUI.row.BackgroundTransparency = 1
pauseUI.row.Size = UDim2.new(1, 0, 0, 42)
pauseUI.row.LayoutOrder = 7
pauseUI.row.Parent = pauseUI.card
UI.list(pauseUI.row, 10, true).HorizontalAlignment = Enum.HorizontalAlignment.Center
pauseUI.retry = UI.button(pauseUI.row, { name = "Retry", text = "Reintentar", size = 15, width = UDim2.new(0.5, -5, 1, 0), order = 1 })
pauseUI.menu = UI.button(pauseUI.row, { name = "Menu", text = "Menú", size = 15, width = UDim2.new(0.5, -5, 1, 0), order = 2 })

-- Telon: un fundido del color del tema al pasar del inicio al nivel, para
-- que el cambio de mundo no sea un corte seco.
hud.curtain = Instance.new("Frame")
hud.curtain.Name = "Curtain"
hud.curtain.BorderSizePixel = 0
hud.curtain.Size = UDim2.new(1, 0, 1, 0)
hud.curtain.BackgroundTransparency = 1
hud.curtain.ZIndex = 50
hud.curtain.Parent = gui

local function fade(to, seconds)
	local tween = TweenService:Create(hud.curtain, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundTransparency = to,
	})
	tween:Play()
	return tween
end

-- Cuenta atras: un numero enorme en el centro que aparece con rebote.
hud.countdown = UI.text(gui, {
	size = 128, font = UI.font.display,
	anchor = Vector2.new(0.5, 0.5), position = UDim2.new(0.5, 0, 0.42, 0),
	width = UDim2.new(0, 320, 0, 150),
})
hud.countdown.TextStrokeTransparency = 0.7

-- Tarjeta de estado: "listo", "fallaste", "completado". Crece con su
-- contenido y muestra botones solo cuando hay algo que decidir.
hud.statusCard = UI.panel(gui, {
	name = "StatusCard",
	size = UDim2.new(0, 400, 0, 0),
	position = UDim2.new(0.5, 0, 0.46, 0),
	padding = 22, paddingX = 26, visible = false,
})
hud.statusCard.AutomaticSize = Enum.AutomaticSize.Y
UI.list(hud.statusCard, 8)

hud.statusLabel = UI.text(hud.statusCard, {
	size = 30, font = UI.font.display, order = 1, height = 40,
})
hud.hintLabel = UI.text(hud.statusCard, {
	size = 15, tone = "inkSoft", order = 2, height = 22, wrap = true,
})

--[[
	Tarjeta de resultados: lo que se ve al morir o al ganar, despues de un
	respiro. El porcentaje enorme es el dato principal (es lo que el jugador
	siente que consiguio); debajo, los diez diamantes encendidos uno a uno,
	y su mejor marca guardada. Los botones viven aqui y no en la tarjeta de
	estado: "listo" no tiene decision que tomar, esta si.
]]
local results = {}
results.card = UI.panel(gui, {
	name = "Results",
	size = UDim2.new(0, 440, 0, 0),
	position = UDim2.new(0.5, 0, 0.5, 0),
	padding = 26, paddingX = 30, visible = false,
})
results.card.AutomaticSize = Enum.AutomaticSize.Y
UI.list(results.card, 6)

results.title = UI.text(results.card, {
	size = 30, font = UI.font.display, order = 1, height = 40,
})
results.level = UI.text(results.card, {
	size = 14, font = UI.font.bold, tone = "inkSoft", order = 2, height = 20,
})
results.percent = UI.text(results.card, {
	size = 84, font = UI.font.display, tone = "accent", order = 3, height = 96,
})

results.diamondRow = Instance.new("Frame")
results.diamondRow.Name = "Diamonds"
results.diamondRow.BackgroundTransparency = 1
results.diamondRow.Size = UDim2.new(1, 0, 0, 28)
results.diamondRow.LayoutOrder = 4
results.diamondRow.Parent = results.card
UI.list(results.diamondRow, 4, true).HorizontalAlignment = Enum.HorizontalAlignment.Center

results.gems = {}
for i = 1, World.DIAMONDS do
	results.gems[i] = UI.diamond(results.diamondRow, 28, i)
end

results.diamondsLabel = UI.text(results.card, {
	size = 14, font = UI.font.bold, tone = "inkSoft", order = 5, height = 20,
})
results.best = UI.text(results.card, {
	size = 13, tone = "inkDim", order = 6, height = 18,
})

-- Un poco de aire entre los datos y los botones.
results.spacer = Instance.new("Frame")
results.spacer.Name = "Spacer"
results.spacer.BackgroundTransparency = 1
results.spacer.Size = UDim2.new(1, 0, 0, 6)
results.spacer.LayoutOrder = 7
results.spacer.Parent = results.card

results.actions = Instance.new("Frame")
results.actions.Name = "Actions"
results.actions.BackgroundTransparency = 1
results.actions.Size = UDim2.new(1, 0, 0, 48)
results.actions.LayoutOrder = 8
results.actions.Parent = results.card
UI.list(results.actions, 10, true).HorizontalAlignment = Enum.HorizontalAlignment.Center

-- Se conectan al final del archivo, cuando startRun y showMenu ya existen.
results.retry = UI.button(results.actions, {
	name = "Retry", text = "Reintentar", width = UDim2.new(0.5, -5, 1, 0),
	role = "primary", order = 1,
})
-- Solo cuando se esta probando desde el editor: vuelve a el, donde estaba.
results.toEditor = UI.button(results.actions, {
	name = "Editor", text = "Editor", width = UDim2.new(1 / 3, -7, 1, 0), order = 2,
})
results.toEditor.Visible = false
results.menu = UI.button(results.actions, {
	name = "Menu", text = "Menú", width = UDim2.new(0.5, -5, 1, 0), order = 3,
})
-- De donde se vino a probar: { id, data, view }. nil si no se esta probando.
results.editorReturn = nil

----------------------------------------------------------------------
-- Pantalla de inicio
----------------------------------------------------------------------

--[[
	Inspirada en la del original: una maqueta 3D del nivel en el centro y
	pestanas abajo. Adaptada a Roblox: arriba estas tu (avatar, nombre) y
	cuantos hay en el servidor; "Records" muestra quien tiene la mejor
	corrida de cada nivel, que es la parte social que ya tenemos.

	El fondo es un color liso que cambia con el nivel elegido: el tema del
	nivel tine la pantalla antes de entrar, como en el original.
]]

-- Progreso guardado en el servidor: {[levelId] = { done, best, diamonds }}.
-- Se pide una vez al entrar y se actualiza localmente al terminar cada
-- corrida, para no repetir el viaje. Los registros viejos eran `true`.
local progress = {}

local function progressOf(levelId)
	local raw = progress[levelId]
	if raw == true then
		return { done = true, best = 1, diamonds = 0 }
	elseif typeof(raw) == "table" then
		return {
			done = raw.done == true,
			best = typeof(raw.best) == "number" and raw.best or 0,
			diamonds = typeof(raw.diamonds) == "number" and raw.diamonds or 0,
		}
	end
	return { done = false, best = 0, diamonds = 0 }
end

-- El cliente adelanta lo que el servidor va a guardar, para que el inicio
-- lo muestre ya; si el servidor rechaza la corrida, la proxima carga del
-- menu (GetProgress) lo corrige solo.
local function recordRun(levelId, fraction, diamonds, finished)
	local entry = progressOf(levelId)
	entry.done = entry.done or finished
	entry.best = math.max(entry.best, fraction)
	entry.diamonds = math.max(entry.diamonds, diamonds)
	progress[levelId] = entry
	return entry
end

-- Ajustes del jugador, guardados en el servidor junto al progreso.
-- guide: flechas en cada giro de la ruta. Viene encendida: la guia es
-- para aprender, y apagarla es la decision de quien ya no la necesita.
local settings = { guide = true, music = 0.8 }

-- Todos los niveles jugables, en el orden del carrusel: primero los del
-- juego, despues los de la comunidad. authors solo tiene los de la comunidad.
local levelOrder = {}
local levelAuthors = {}
local selectedIndex = 1

-- El mundo elegido en el lobby (un tema): el carrusel solo muestra los
-- niveles que transcurren ahi. nil = todos, para llegar desde Records o
-- desde una tarjeta de la comunidad.
local worldFilter = nil

local function shown()
	if not worldFilter then
		return levelOrder
	end
	local list = {}
	for _, id in ipairs(levelOrder) do
		local lvl = Chart.getLevel(id)
		if (lvl.theme or Config.defaultTheme) == worldFilter then
			table.insert(list, id)
		end
	end
	return list
end

-- Mejor corrida por nivel, tal como la devuelve GetGhost. false = ya se
-- pregunto y no hay.
local bestRuns = {}

local homeFrame = Instance.new("Frame")
homeFrame.Name = "Home"
homeFrame.BackgroundColor3 = Config.themes[Config.defaultTheme].fog
homeFrame.BorderSizePixel = 0
homeFrame.Size = UDim2.new(1, 0, 1, 0)
homeFrame.Visible = false
homeFrame.Parent = gui

-- Un degradado vertical suave para que el color liso no se vea plano-muerto.
local homeShade = Instance.new("UIGradient")
homeShade.Rotation = 90
homeShade.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(210, 210, 210))
homeShade.Parent = homeFrame

--[[
	Vida de fondo: unos discos grandes, muy translucidos, apenas mas claros
	que el fondo, que derivan despacio detras de todo. Es lo que separa un
	fondo liso de una pantalla que respira; cuesta seis frames.
]]
local backdrop = Instance.new("Frame")
backdrop.Name = "Backdrop"
backdrop.BackgroundTransparency = 1
backdrop.Size = UDim2.new(1, 0, 1, 0)
backdrop.ClipsDescendants = true
backdrop.Parent = homeFrame

local driftRng = Random.new(7)
for i = 1, 6 do
	local disc = Instance.new("Frame")
	disc.Name = "Disc" .. i
	disc.BorderSizePixel = 0
	local size = driftRng:NextInteger(180, 420)
	disc.Size = UDim2.new(0, size, 0, size)
	disc.AnchorPoint = Vector2.new(0.5, 0.5)
	disc.Position = UDim2.new(driftRng:NextNumber(0, 1), 0, driftRng:NextNumber(0, 1), 0)
	disc.BackgroundTransparency = 0.82
	disc.Parent = backdrop
	UI.corner(disc, size / 2)
	-- Solo del color del panel, nunca del acento: un acento al 15% sobre el
	-- fondo se vuelve un tono sucio que no esta en el tema.
	UI.bind(disc, function(p)
		disc.BackgroundColor3 = p.panelHover
	end)

	task.spawn(function()
		while disc.Parent do
			local goal = UDim2.new(driftRng:NextNumber(-0.1, 1.1), 0, driftRng:NextNumber(-0.1, 1.1), 0)
			local tween = TweenService:Create(disc, TweenInfo.new(driftRng:NextNumber(14, 24), Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Position = goal })
			tween:Play()
			tween.Completed:Wait()
		end
	end)
end

----------------------------------------------------------------------
-- Barra superior: quien eres y cuantos estan

local topBar = Instance.new("Frame")
topBar.Name = "TopBar"
topBar.BackgroundTransparency = 1
topBar.Size = UDim2.new(1, -48, 0, 56)
topBar.Position = UDim2.new(0, 24, 0, 18)
topBar.Parent = homeFrame

local avatar = Instance.new("ImageLabel")
avatar.Name = "Avatar"
avatar.BackgroundTransparency = 0.2
avatar.BorderSizePixel = 0
avatar.Size = UDim2.new(0, 48, 0, 48)
avatar.Position = UDim2.new(0, 0, 0, 4)
avatar.Parent = topBar
UI.corner(avatar, 24)
UI.stroke(avatar, nil, 2, 0.6)
UI.bind(avatar, function(p)
	avatar.BackgroundColor3 = p.panel
end)

local nameLabel = UI.text(topBar, {
	text = player.DisplayName, size = 18, font = UI.font.display, align = "Left",
	width = UDim2.new(0, 260, 0, 26), position = UDim2.new(0, 60, 0, 6),
})
local playersLabel = UI.text(topBar, {
	size = 13, font = UI.font.bold, tone = "inkSoft", align = "Left",
	width = UDim2.new(0, 260, 0, 18), position = UDim2.new(0, 60, 0, 32),
})

local function refreshPlayersLabel()
	local count = #Players:GetPlayers()
	playersLabel.Text = count == 1 and "solo tu en el servidor" or (count .. " jugando en este servidor")
end
refreshPlayersLabel()
Players.PlayerAdded:Connect(refreshPlayersLabel)
Players.PlayerRemoving:Connect(refreshPlayersLabel)

task.spawn(function()
	local ok, image = pcall(function()
		return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
	end)
	if ok and image then
		avatar.Image = image
	end
end)

----------------------------------------------------------------------
-- Escenario central: aqui vive el contenido de cada pestana

local stage = Instance.new("Frame")
stage.Name = "Stage"
stage.BackgroundTransparency = 1
stage.Size = UDim2.new(1, 0, 1, -170)
stage.Position = UDim2.new(0, 0, 0, 84)
stage.Parent = homeFrame

local tabs = {}

local function tabPanel(name)
	local panel = Instance.new("Frame")
	panel.Name = name
	panel.BackgroundTransparency = 1
	panel.Size = UDim2.new(1, 0, 1, 0)
	panel.Visible = false
	panel.Parent = stage
	tabs[name] = panel
	return panel
end

----------------------------------------------------------------------
-- Pestana Niveles: la maqueta y el boton de jugar

local levelsTab = tabPanel("niveles")

-- Todo el contenido de la pestana vive en un lienzo de tamano fijo que se
-- escala entero segun el alto de la pantalla. Asi el boton de jugar nunca
-- queda debajo de la barra de pestanas en una ventana baja.
local levelsCanvas = Instance.new("Frame")
levelsCanvas.Name = "Canvas"
levelsCanvas.BackgroundTransparency = 1
levelsCanvas.Size = UDim2.new(0, 900, 0, 500)
levelsCanvas.AnchorPoint = Vector2.new(0.5, 0)
levelsCanvas.Position = UDim2.new(0.5, 0, 0, 0)
levelsCanvas.Parent = levelsTab

local levelsScale = Instance.new("UIScale")
levelsScale.Parent = levelsCanvas

local function fitLevelsCanvas()
	local room = stage.AbsoluteSize.Y
	levelsScale.Scale = math.clamp(room / 500, 0.55, 1)
end
stage:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitLevelsCanvas)

-- La maqueta: el arranque del nivel construido de verdad, con su escenario,
-- girando despacio. No es una imagen: es el mismo generador del juego.
local diorama = Instance.new("ViewportFrame")
diorama.Name = "Diorama"
diorama.BackgroundTransparency = 1
diorama.Size = UDim2.new(0, 640, 0, 300)
diorama.Position = UDim2.new(0.5, 0, 0, 0)
diorama.AnchorPoint = Vector2.new(0.5, 0)
diorama.Ambient = Color3.fromRGB(150, 150, 160)
diorama.LightColor = Color3.fromRGB(255, 250, 240)
diorama.LightDirection = Vector3.new(-1, -2, -0.6)
diorama.Parent = levelsCanvas

local dioramaCamera = Instance.new("Camera")
dioramaCamera.FieldOfView = 40
dioramaCamera.Parent = diorama
diorama.CurrentCamera = dioramaCamera

local dioramaCenter, dioramaRadius = Vector3.new(), 60

-- Sombra elipsoidal bajo la maqueta, para que se lea apoyada y no pegada.
local dioramaShadow = Instance.new("Frame")
dioramaShadow.Name = "Shadow"
dioramaShadow.BorderSizePixel = 0
dioramaShadow.Size = UDim2.new(0, 420, 0, 36)
dioramaShadow.AnchorPoint = Vector2.new(0.5, 0.5)
dioramaShadow.Position = UDim2.new(0.5, 0, 0, 286)
dioramaShadow.BackgroundColor3 = Color3.new(0, 0, 0)
dioramaShadow.BackgroundTransparency = 0.88
dioramaShadow.ZIndex = 0
dioramaShadow.Parent = levelsCanvas
UI.corner(dioramaShadow, 18)
diorama.ZIndex = 2

--[[
	Fila de fichas: datos del nivel que se leen de un vistazo antes de
	entrar. Salen de los datos del nivel, no se escriben a mano: cuantos
	giros por minuto tiene (dificultad), cuanto dura, en que lugar pasa.
]]
local chipRow = Instance.new("Frame")
chipRow.Name = "Chips"
chipRow.BackgroundTransparency = 1
chipRow.Size = UDim2.new(1, 0, 0, 26)
chipRow.Position = UDim2.new(0, 0, 0, 304)
chipRow.Parent = levelsCanvas
UI.list(chipRow, 8, true).HorizontalAlignment = Enum.HorizontalAlignment.Center

local function chip(order, tone)
	local f = UI.panel(chipRow, {
		size = UDim2.new(0, 0, 1, 0), order = order, radius = 13, tone = tone or "panelSoft",
		anchor = Vector2.new(0, 0), position = UDim2.new(), transparency = 0,
	})
	f.AutomaticSize = Enum.AutomaticSize.X
	UI.pad(f, 0, 12)
	local label = UI.text(f, {
		size = 12, font = UI.font.bold, tone = tone == "accent" and "accentInk" or "ink",
		width = UDim2.new(0, 0, 1, 0),
	})
	label.AutomaticSize = Enum.AutomaticSize.X
	return f, label
end

local chips = {}
chips.numberChip, chips.numberLabel = chip(1)
chips.placeChip, chips.placeLabel = chip(2)
chips.lengthChip, chips.lengthLabel = chip(3)
chips.difficultyChip, chips.difficultyLabel = chip(4)
chips.bestChip, chips.bestLabel = chip(5)
chips.doneChip, chips.doneLabel = chip(6, "accent")

local levelTitle = UI.text(levelsCanvas, {
	size = 36, font = UI.font.display, height = 44, tone = "accent",
	width = UDim2.new(1, 0, 0, 44), position = UDim2.new(0, 0, 0, 334),
})

-- Quien dejo la mejor corrida: su cara y su nombre, no solo un numero.
local bestRow = Instance.new("Frame")
bestRow.Name = "BestRun"
bestRow.BackgroundTransparency = 1
bestRow.Size = UDim2.new(1, 0, 0, 26)
bestRow.Position = UDim2.new(0, 0, 0, 380)
bestRow.Parent = levelsCanvas
UI.list(bestRow, 8, true).HorizontalAlignment = Enum.HorizontalAlignment.Center

local bestAvatar = Instance.new("ImageLabel")
bestAvatar.Name = "Avatar"
bestAvatar.BackgroundTransparency = 1
bestAvatar.Size = UDim2.new(0, 26, 0, 26)
bestAvatar.LayoutOrder = 1
bestAvatar.Visible = false
bestAvatar.Parent = bestRow
UI.corner(bestAvatar, 13)
UI.bind(bestAvatar, function(p)
	bestAvatar.BackgroundColor3 = p.panelSoft
end)

local bestRunLabel = UI.text(bestRow, {
	size = 14, font = UI.font.bold, tone = "inkSoft", order = 2,
	width = UDim2.new(0, 0, 1, 0),
})
bestRunLabel.AutomaticSize = Enum.AutomaticSize.X

-- Caras de quienes tienen records, por userId. Se piden una vez.
local faces = {}
local function faceFor(userId, image)
	if not userId then
		image.Visible = false
		return
	end
	if faces[userId] then
		image.Image = faces[userId]
		image.Visible = true
		return
	end
	image.Visible = false
	task.spawn(function()
		local ok, content = pcall(function()
			return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
		end)
		if ok and content then
			faces[userId] = content
			image.Image = content
			image.Visible = true
		end
	end)
end

local playButton = UI.button(levelsCanvas, {
	name = "Play", text = "JUGAR", size = 22, font = UI.font.display,
	role = "primary", width = UDim2.new(0, 220, 0, 58), radius = 29,
})
playButton.AnchorPoint = Vector2.new(0.5, 0)
playButton.Position = UDim2.new(0.5, 0, 0, 412)

local function arrow(text, x, name)
	local b = UI.button(levelsCanvas, {
		name = name, text = text, size = 26, font = UI.font.display,
		width = UDim2.new(0, 52, 0, 52), radius = 26,
	})
	b.AnchorPoint = Vector2.new(0.5, 0.5)
	b.Position = UDim2.new(0.5, x, 0, 150)
	return b
end
local prevButton = arrow("‹", -370, "Prev")
local nextButton = arrow("›", 370, "Next")

local dots = Instance.new("Frame")
dots.BackgroundTransparency = 1
dots.Size = UDim2.new(1, 0, 0, 10)
dots.Position = UDim2.new(0, 0, 0, 476)
dots.Parent = levelsCanvas
UI.list(dots, 6, true).HorizontalAlignment = Enum.HorizontalAlignment.Center

local function refreshDots()
	for _, child in ipairs(dots:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
	for i = 1, #shown() do
		local dot = Instance.new("Frame")
		dot.BorderSizePixel = 0
		dot.Size = UDim2.new(0, i == selectedIndex and 22 or 8, 0, 8)
		dot.BackgroundColor3 = UI.color.ink
		dot.BackgroundTransparency = i == selectedIndex and 0 or 0.55
		dot.LayoutOrder = i
		dot.Parent = dots
		UI.corner(dot, 4)
	end
end

-- Cuantos giros se muestran en la maqueta. Los suficientes para ver el
-- zigzag y el tema; el nivel entero seria un hilo diminuto.
local DIORAMA_TURNS = 9

local function buildDiorama(levelId)
	for _, child in ipairs(diorama:GetChildren()) do
		if not child:IsA("Camera") then
			child:Destroy()
		end
	end

	local lvl = Chart.getLevel(levelId)
	local times = Chart.build(lvl)
	local previewTurns = {}
	for i = 1, math.min(DIORAMA_TURNS, #times) do
		previewTurns[i] = times[i]
	end

	local preview = {
		bpm = lvl.bpm,
		studsPerBeat = lvl.studsPerBeat,
		firstBeatOffset = lvl.firstBeatOffset,
		theme = lvl.theme,
		fieldWidth = lvl.fieldWidth,
		turns = previewTurns,
	}

	local _, corners, _segments, previewTimes, previewSpeed = PathBuilder.build(diorama, preview)
	local previewTheme = Theme.get(lvl)
	local previewWorld = World.of(preview, previewTimes, previewSpeed)
	Scenery.build(diorama, preview, previewWorld, previewTheme, nil, { margin = 26, thickness = 12, noSky = true })
	if settings.guide then
		PathBuilder.buildGuide(diorama, corners, previewTheme, World.isField(preview) and PathBuilder.FIELD_ROUTE_HEIGHT or 0)
	end

	-- Un tramo de linea al principio, para que la maqueta muestre de que
	-- color es la linea de este nivel.
	local sample = Instance.new("Part")
	sample.Anchored = true
	sample.CanCollide = false
	sample.Material = Enum.Material.SmoothPlastic
	sample.Color = previewTheme.trail
	sample.Size = Vector3.new(previewTurns[1] and math.min(corners[1].X, 26) or 12, Config.lineHeight, Config.lineWidth)
	sample.Position = Vector3.new(sample.Size.X / 2, Config.lineHeight / 2, 0)
	sample.Parent = diorama

	local minX, maxX, minZ, maxZ = 0, 0, 0, 0
	for _, c in ipairs(corners) do
		minX, maxX = math.min(minX, c.X), math.max(maxX, c.X)
		minZ, maxZ = math.min(minZ, c.Z), math.max(maxZ, c.Z)
	end
	dioramaCenter = Vector3.new((minX + maxX) / 2, 0, (minZ + maxZ) / 2)
	dioramaRadius = math.max(maxX - minX, maxZ - minZ) * 0.9 + 70
end

-- Aparte porque los niveles de la comunidad llegan despues del inicio y
-- cambian el total sin que haga falta rearmar la maqueta.
local function refreshNumberChip()
	local levelId = shown()[selectedIndex]
	if not levelId then
		return
	end
	chips.numberLabel.Text = levelAuthors[levelId] and ("de " .. levelAuthors[levelId])
		or string.format("NIVEL %d / %d", selectedIndex, #shown())
end

local function refreshStage()
	local levelId = shown()[selectedIndex]
	if not levelId then
		return
	end

	local lvl = Chart.getLevel(levelId)
	local levelTheme = Theme.get(lvl)

	-- Toda la pantalla se tine con el nivel: fondo, paneles, botones y
	-- tinta salen del mismo tema (ver UI.paletteFor).
	homeFrame.BackgroundColor3 = levelTheme.fog
	UI.setTheme(levelTheme)

	levelTitle.Text = lvl.name

	local lvlTimes = Chart.build(lvl)
	local seconds = (lvlTimes[#lvlTimes] or 0) + World.TAIL_SECONDS
	local perMinute = #lvlTimes / math.max(seconds / 60, 0.1)

	local themeName = select(2, Theme.get(lvl))
	refreshNumberChip()
	chips.placeLabel.Text = themeName:sub(1, 1):upper() .. themeName:sub(2)
	chips.lengthLabel.Text = string.format("%d:%02d", math.floor(seconds / 60), math.floor(seconds % 60))
	chips.difficultyLabel.Text = World.isField(lvl) and "Campo abierto"
		or (perMinute < 70 and "Fácil" or perMinute < 120 and "Media" or "Difícil")
	-- La ficha de progreso: completado con sus diamantes, o hasta donde se
	-- llego. Sin intentos no hay ficha.
	local entry = progressOf(levelId)
	if entry.done then
		chips.doneChip.Visible = true
		chips.doneLabel.Text = entry.diamonds >= World.DIAMONDS and "★ perfecto"
			or string.format("✓ completado  ·  %d / %d", entry.diamonds, World.DIAMONDS)
		chips.bestChip.Visible = false
	elseif entry.best > 0 then
		chips.doneChip.Visible = false
		chips.bestChip.Visible = true
		chips.bestLabel.Text = string.format("mejor %d%%  ·  %d / %d",
			math.floor(entry.best * 100), entry.diamonds, World.DIAMONDS)
	else
		chips.doneChip.Visible = false
		chips.bestChip.Visible = false
	end

	buildDiorama(levelId)
	refreshDots()

	-- La mejor corrida es la parte social: quien dejo el fantasma que vas a
	-- correr al lado. Se pide una vez por nivel.
	local cached = bestRuns[levelId]
	if cached == nil then
		bestRunLabel.Text = ""
		faceFor(nil, bestAvatar)
		task.spawn(function()
			local ok, run = pcall(function()
				return getGhost:InvokeServer(levelId)
			end)
			bestRuns[levelId] = (ok and run) or false
			if shown()[selectedIndex] == levelId then
				refreshStage()
			end
		end)
	elseif cached then
		bestRunLabel.Text = string.format("Mejor corrida: %s  ·  %.0f ms", cached.name, cached.accuracy * 1000)
		faceFor(cached.userId, bestAvatar)
	else
		bestRunLabel.Text = "Nadie la ha completado todavía. ¿Serás el primero?"
		faceFor(nil, bestAvatar)
	end
end

local function selectLevel(delta)
	if #shown() == 0 then
		return
	end
	selectedIndex = ((selectedIndex - 1 + delta) % #shown()) + 1
	refreshStage()
	UI.pop(diorama, 1.06)
end

prevButton.MouseButton1Click:Connect(function() selectLevel(-1) end)
nextButton.MouseButton1Click:Connect(function() selectLevel(1) end)

-- La maqueta gira despacio mientras el inicio esta visible.
RunService.RenderStepped:Connect(function()
	if not homeFrame.Visible or not levelsTab.Visible then
		return
	end
	local angle = os.clock() * 0.25
	local eye = dioramaCenter + Vector3.new(math.cos(angle) * dioramaRadius, dioramaRadius * 0.75, math.sin(angle) * dioramaRadius)
	dioramaCamera.CFrame = CFrame.lookAt(eye, dioramaCenter)
end)

----------------------------------------------------------------------
-- Pestana Comunidad: agregar por codigo, crear, y la lista de los tuyos

local communityTab = tabPanel("comunidad")

local menuFrame = Instance.new("ScrollingFrame")
menuFrame.Name = "MenuFrame"
menuFrame.AnchorPoint = Vector2.new(0.5, 0)
menuFrame.Position = UDim2.new(0.5, 0, 0, 0)
menuFrame.Size = UDim2.new(0, 420, 1, 0)
menuFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
menuFrame.CanvasSize = UDim2.new()
menuFrame.ScrollingDirection = Enum.ScrollingDirection.Y
menuFrame.ScrollBarThickness = 5
menuFrame.BackgroundTransparency = 0.06
menuFrame.BorderSizePixel = 0
menuFrame.Parent = communityTab
UI.corner(menuFrame, 18)
UI.stroke(menuFrame)
UI.pad(menuFrame, 22, 22)
UI.list(menuFrame, 8)
UI.bind(menuFrame, function(p)
	menuFrame.BackgroundColor3 = p.panel
	menuFrame.ScrollBarImageColor3 = p.accent
end)

----------------------------------------------------------------------
-- Pestana Records: la mejor corrida de cada nivel

local recordsTab = tabPanel("records")

local recordsList = Instance.new("ScrollingFrame")
recordsList.AnchorPoint = Vector2.new(0.5, 0)
recordsList.Position = UDim2.new(0.5, 0, 0, 0)
recordsList.Size = UDim2.new(0, 420, 1, 0)
recordsList.AutomaticCanvasSize = Enum.AutomaticSize.Y
recordsList.CanvasSize = UDim2.new()
recordsList.ScrollingDirection = Enum.ScrollingDirection.Y
recordsList.ScrollBarThickness = 5
recordsList.BackgroundTransparency = 0.06
UI.bind(recordsList, function(p)
	recordsList.BackgroundColor3 = p.panel
	recordsList.ScrollBarImageColor3 = p.accent
end)
recordsList.BorderSizePixel = 0
recordsList.Parent = recordsTab
UI.corner(recordsList, 18)
UI.stroke(recordsList)
UI.pad(recordsList, 22, 22)
UI.list(recordsList, 8)

local function refreshRecords()
	for _, child in ipairs(recordsList:GetChildren()) do
		if child:IsA("TextLabel") or child:IsA("Frame") then
			child:Destroy()
		end
	end

	UI.text(recordsList, {
		text = "RÉCORDS", size = 26, font = UI.font.display, tone = "accent", order = 0, height = 34,
	})
	UI.text(recordsList, {
		text = "La corrida más precisa de cada nivel", size = 13, tone = "inkDim", order = 1, height = 20,
	})

	for i, levelId in ipairs(levelOrder) do
		local lvl = Chart.getLevel(levelId)
		local row = UI.panel(recordsList, {
			name = levelId, size = UDim2.new(1, 0, 0, 52), order = i + 1,
			tone = "panelSoft", transparency = 0, radius = 12,
			anchor = Vector2.new(0, 0), position = UDim2.new(),
		})
		local run = bestRuns[levelId]

		local face = Instance.new("ImageLabel")
		face.BackgroundTransparency = 1
		face.Size = UDim2.new(0, 30, 0, 30)
		face.Position = UDim2.new(0, 11, 0.5, -15)
		face.Parent = row
		UI.corner(face, 15)
		faceFor(run and run.userId, face)

		UI.text(row, {
			text = lvl.name, size = 16, font = UI.font.bold, align = "Left",
			width = UDim2.new(0.5, 0, 1, 0), position = UDim2.new(0, 52, 0, 0),
		})
		local right = UI.text(row, {
			text = run and string.format("%s  ·  %.0f ms", run.name, run.accuracy * 1000) or "—",
			size = 14, tone = run and "ink" or "inkDim", align = "Right",
			width = UDim2.new(0.5, -16, 1, 0), position = UDim2.new(0.5, 0, 0, 0),
		})
		right.TextTruncate = Enum.TextTruncate.AtEnd

		if run == nil then
			task.spawn(function()
				local ok, fetched = pcall(function()
					return getGhost:InvokeServer(levelId)
				end)
				bestRuns[levelId] = (ok and fetched) or false
				if recordsTab.Visible then
					refreshRecords()
				end
			end)
		end
	end
end

----------------------------------------------------------------------
-- Pestana Perfil

local profileTab = tabPanel("perfil")

-- La pestana del editor solo existe para las cuentas con permiso; se arma
-- al final, cuando ya existen loadLevel y compania.
local editorTab = isEditor and tabPanel("editor") or nil
local editorHome = nil

local profileCard = UI.panel(profileTab, {
	size = UDim2.new(0, 420, 0, 0), position = UDim2.new(0.5, 0, 0, 0),
	anchor = Vector2.new(0.5, 0), padding = 26, paddingX = 26,
})
profileCard.AutomaticSize = Enum.AutomaticSize.Y
UI.list(profileCard, 10)

local profileAvatar = avatar:Clone()
profileAvatar.Size = UDim2.new(0, 96, 0, 96)
profileAvatar.LayoutOrder = 0
profileAvatar:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, 48)
profileAvatar.Parent = profileCard
UI.text(profileCard, { text = player.DisplayName, size = 26, font = UI.font.display, order = 1, height = 34 })
UI.text(profileCard, { text = "@" .. player.Name, size = 13, tone = "inkDim", order = 2, height = 18 })
local profileStats = UI.text(profileCard, { size = 15, tone = "inkSoft", order = 3, height = 24 })

-- El mismo interruptor de la guia que hay en el HUD, para que se descubra
-- desde el inicio. Se conecta al final, cuando toggleGuide ya existe.
local profileGuideButton = UI.button(profileCard, {
	name = "GuideToggle", text = "", size = 15, order = 4, height = 44,
})
UI.text(profileCard, { text = "Música", size = 13, font = UI.font.bold, tone = "inkDim", align = "Left", order = 5, height = 18 })
local profileMusic -- se crea al final, junto al de pausa

local function refreshProfile()
	profileAvatar.Image = avatar.Image
	local done, total, gems = 0, #levelOrder, 0
	for _, levelId in ipairs(levelOrder) do
		local entry = progressOf(levelId)
		if entry.done then
			done += 1
		end
		gems += entry.diamonds
	end
	profileStats.Text = string.format("%d de %d niveles completados   ·   %d diamantes", done, total, gems)
end

----------------------------------------------------------------------
-- Barra de pestanas

local navBar = UI.panel(homeFrame, {
	name = "Nav", size = UDim2.new(0, isEditor and 650 or 520, 0, 64),
	position = UDim2.new(0.5, 0, 1, -22), anchor = Vector2.new(0.5, 1),
	padding = 6, paddingX = 8, radius = 20,
})
UI.list(navBar, 6, true).HorizontalAlignment = Enum.HorizontalAlignment.Center

local navButtons = {}

local function showTab(name)
	for tabName, panel in pairs(tabs) do
		local show = tabName == name
		if show and not panel.Visible then
			UI.enter(panel, 16)
		end
		panel.Visible = show
	end
	for tabName, button in pairs(navButtons) do
		UI.setActive(button, tabName == name)
	end
	if name == "records" then
		refreshRecords()
	elseif name == "perfil" then
		refreshProfile()
	elseif name == "editor" and editorHome then
		editorHome.refresh()
	end
end

for i, tab in ipairs({
	{ id = "niveles", text = "Niveles" },
	{ id = "comunidad", text = "Comunidad" },
	{ id = "records", text = "Récords" },
	{ id = "perfil", text = "Perfil" },
	{ id = "editor", text = "Editor", editorOnly = true },
}) do
	if tab.editorOnly and not isEditor then
		continue
	end
	navButtons[tab.id] = UI.button(navBar, {
		name = tab.id, text = tab.text, size = 15, order = i,
		width = UDim2.new(0, 120, 1, 0), role = "tab", radius = 14,
		onClick = function()
			showTab(tab.id)
		end,
	})
end

----------------------------------------------------------------------
-- Alta de niveles en el inicio

local function registerLevel(id, author)
	for _, existing in ipairs(levelOrder) do
		if existing == id then
			return
		end
	end
	table.insert(levelOrder, id)
	if author then
		levelAuthors[id] = author
	end
end

----------------------------------------------------------------------
-- Estado
----------------------------------------------------------------------

-- dying: la caida se esta viendo y todavia no hay tarjeta; el input se
-- ignora para que un toque nervioso no reinicie antes de ver que paso.
local state = "loading" -- loading | menu | editor | ready | countdown | playing | dying | dead | won
local sound, lobbyTrack
local level, currentLevelId
local pathModel, trailFolder, headPart, sceneryModel, guideModel
-- El escenario con autoria del nivel (Stage.build), si lo tiene.
local stageData
-- Segundo desde el que arranca la partida en modo previsualizacion.
local previewStart = nil
-- Diamantes del nivel: el modelo, las partes por indice y cuales se
-- recogieron ya en esta corrida.
local gems: { [string]: any } = { collected = {}, count = 0 }
-- Sonidos de sistema: recoger, chocar, caer.
local sfx: { [string]: any } = {}
-- Todo lo del lobby (interfaz, modelo, vida) en una tabla, por el limite
-- de locales.
local lobbyUI: { [string]: any } = {}
-- (el volumen de la musica sale de Config.musicVolume por settings.music)
-- Sacudida de camara al chocar: amplitud que decae sola en step().
local shake = 0
local shakeRng = Random.new()

----------------------------------------------------------------------
-- Musica
----------------------------------------------------------------------

-- Volumen efectivo de la musica de un nivel: la base por el ajuste.
function sfx.musicVolume()
	return Config.musicVolume * settings.music
end

-- Aplica el ajuste de musica a lo que este sonando ahora mismo.
function sfx.applyMusic()
	if sound and state == "playing" then
		sound.Volume = sfx.musicVolume()
	end
	if lobbyTrack then
		lobbyTrack.Volume = Config.lobbyMusicVolume * settings.music
	end
	if pauseUI.music then
		pauseUI.music:Set(settings.music)
	end
	if profileMusic then
		profileMusic:Set(settings.music)
	end
end

-- La musica de la plaza entra y sale en fundido; suena en el lobby y en
-- el menu, y se apaga al cargar un nivel.
function sfx.lobbyMusic(on)
	if not lobbyTrack then
		return
	end
	local target = on and (Config.lobbyMusicVolume * settings.music) or 0
	if on and not lobbyTrack.IsPlaying then
		lobbyTrack.Volume = 0
		lobbyTrack:Play()
	end
	local tween = TweenService:Create(lobbyTrack, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Volume = target })
	tween:Play()
	if not on then
		tween.Completed:Connect(function()
			if lobbyTrack.Volume <= 0.001 then
				lobbyTrack:Stop()
			end
		end)
	end
end
local theme = Config.themes[Config.defaultTheme]
local times, speed
-- El mundo del nivel como datos (World.of): terreno y obstaculos. Es lo
-- que decide si la linea sigue viva en cada frame.
local world
local anchorPos, anchorTime, direction, nextTurn
local trailPart
local baseClock, baseMusic, clockStarted
local metroIndex, metroSound

-- Los instantes en que el jugador giro de verdad (no los del nivel).
-- Es lo que se reporta al ganar, y si es la mejor corrida se vuelve el
-- fantasma que vera el proximo jugador.
local runTurns = {}

-- Mejor corrida guardada de este nivel: { turns, corners, name }.
local ghost, ghostCursor, ghostPart

local function musicTime()
	if not clockStarted then
		return 0
	end
	return baseMusic + (os.clock() - baseClock)
end

----------------------------------------------------------------------
-- Construccion de la escena
----------------------------------------------------------------------

local function clearScene()
	if pathModel then pathModel:Destroy() end
	if trailFolder then trailFolder:Destroy() end
	if headPart then headPart:Destroy() end
	if ghostPart then ghostPart:Destroy() end
	if sceneryModel then sceneryModel:Destroy() end
	if stageData then
		Stage.destroy(stageData)
		stageData = nil
	end
	if guideModel then guideModel:Destroy() end
	if gems.model then gems.model:Destroy() end
	pathModel, trailFolder, headPart, trailPart, ghostPart, sceneryModel, guideModel =
		nil, nil, nil, nil, nil, nil, nil
	gems.model, gems.parts, gems.collected, gems.count = nil, nil, {}, 0
end

----------------------------------------------------------------------
-- Diamantes
----------------------------------------------------------------------

local function refreshDiamondLabel()
	hud.diamondLabel.Text = string.format("%d / %d", gems.count or 0, World.DIAMONDS)
end

local function buildDiamonds()
	if gems.model then
		gems.model:Destroy()
	end
	local surface = World.isField(level) and PathBuilder.FIELD_ROUTE_HEIGHT or 0
	gems.model, gems.parts = PathBuilder.buildDiamonds(workspace, world.diamonds, theme, surface)
	gems.collected, gems.count = {}, 0
	hud.diamond.Visible = true
	for i = 1, World.DIAMONDS do
		hud.gems[i]:SetAttribute("Filled", false)
		UI.refresh(hud.gems[i].Gem)
	end
	refreshDiamondLabel()
end

-- Giran y flotan. Es un solo bucle por frame para los diez, en el mismo
-- paso que mueve la linea.
local function animateDiamonds()
	if not gems.parts then
		return
	end
	local now = os.clock()
	local surface = World.isField(level) and PathBuilder.FIELD_ROUTE_HEIGHT or 0
	local y = PathBuilder.diamondHeight(surface)
	for i, part in ipairs(gems.parts) do
		if not gems.collected[i] then
			local d = world.diamonds[i]
			local bob = math.sin(now * 2.2 + i) * 0.25
			part.CFrame = CFrame.new(d.x, y + bob, d.z)
				* CFrame.Angles(0, now * 1.6 + i, 0)
				* PathBuilder.DIAMOND_TILT
		end
	end
end

local spawnBurst -- definido mas abajo, con la linea

-- La cabeza paso por encima: la gema estalla en particulas de su color,
-- suena una nota (mas aguda por cada diamante, para que la serie se oiga
-- subir) y el contador del HUD rebota.
local function collectDiamonds(x, z)
	if not gems.parts then
		return
	end
	local reach = World.DIAMOND_REACH
	for i, d in ipairs(world.diamonds) do
		if not gems.collected[i] and (x - d.x) ^ 2 + (z - d.z) ^ 2 <= reach * reach then
			gems.collected[i] = true
			gems.count += 1
			local part = gems.parts[i]
			spawnBurst(part.Position, theme.corner, 18)
			part:Destroy()
			if sfx.collect then
				sfx.collect.PlaybackSpeed = 1 + gems.count * 0.06
				sfx.collect:Play()
			end
			UI.setFilled(hud.gems[gems.count], true)
			refreshDiamondLabel()
			UI.pop(hud.diamondLabel, 1.4)
		end
	end
end

-- La guia es una capa aparte del camino, para poder encenderla y apagarla
-- en cualquier momento sin rearmar la escena.
local function refreshGuide()
	if guideModel then
		guideModel:Destroy()
		guideModel = nil
	end
	if settings.guide and world and pathModel then
		local surface = World.isField(level) and PathBuilder.FIELD_ROUTE_HEIGHT or 0
		guideModel = PathBuilder.buildGuide(workspace, world.corners, theme, surface)
	end
end

local function refreshGuideButton()
	hud.guideButton.Text = settings.guide and "Guía: activada  (G)" or "Guía: apagada  (G)"
	hud.guideButton.TextColor3 = settings.guide and UI.color.ink or UI.color.inkDim
	profileGuideButton.Text = settings.guide
		and "Guía de giros: activada   ·   tocar para apagar"
		or "Guía de giros: apagada   ·   tocar para activar"
	pauseUI.guide.Text = profileGuideButton.Text
end

local function toggleGuide()
	settings.guide = not settings.guide
	refreshGuide()
	refreshGuideButton()
	if homeFrame.Visible and shown()[selectedIndex] then
		buildDiorama(shown()[selectedIndex])
	end
	setSettings:FireServer(settings)
end

--[[
	La linea. Cada tramo es una parte que crece desde la esquina anterior
	hasta donde esta la cabeza; el frente plano de ese tramo ES la cabeza.
	Mate y no neon: en el original la linea es el color mas saturado de la
	escena, pero es pintura, no luz.
]]
local function linePart()
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Color = theme.trail
	p.Parent = trailFolder
	return p
end

--[[
	Un tramo nuevo. La geometria de la esquina: el tramo que TERMINA se queda
	con el cubo completo de la esquina (llega hasta la cara exterior), y el
	que EMPIEZA arranca justo detras de esa cara. Dos cajas que se tocan, sin
	pieza de union y sin solaparse: antes convivian tres cajas en la esquina
	y se veian atravesarse.

	segmentStart es donde empieza a dibujarse este tramo; anchorPos sigue
	siendo el eje matematico del giro y no se toca.
]]
local segmentStart

local function newTrailPart(at, dir, first)
	local half = Config.lineWidth / 2
	segmentStart = first and (at - dir * half) or (at + dir * half)

	local p = linePart()
	p.Size = Vector3.new(Config.lineWidth, Config.lineHeight, Config.lineWidth)
	p.Position = Vector3.new(at.X, Config.lineHeight / 2, at.Z)
	return p
end

-- Estallido de particulas de un solo golpe. Se limpia solo via Debris,
-- para no tener que llevar registro de partes sueltas por ahi.
function spawnBurst(pos, color, count)
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.Transparency = 1
	part.Size = Vector3.new(0.2, 0.2, 0.2)
	part.Position = pos
	part.Parent = workspace

	local emitter = Instance.new("ParticleEmitter")
	emitter.Color = ColorSequence.new(color)
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.6),
		NumberSequenceKeypoint.new(1, 0),
	})
	emitter.Lifetime = NumberRange.new(0.3, 0.6)
	emitter.Speed = NumberRange.new(8, 16)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Rate = 0
	emitter.Parent = part

	emitter:Emit(count)
	Debris:AddItem(part, 1.5)
end

-- La cara frontal va media anchura por delante del eje: la cabeza es un
-- cubo centrado en la posicion, no una cara.
local function updateTrail(headPos)
	if not trailPart then return end
	local half = Config.lineWidth / 2
	local front = headPos + direction * half
	local delta = front - segmentStart
	local len = math.max(delta:Dot(direction), 0.05)
	local mid = segmentStart + direction * (len / 2)
	local w, h = Config.lineWidth, Config.lineHeight
	if math.abs(direction.X) > 0.5 then
		trailPart.Size = Vector3.new(len, h, w)
	else
		trailPart.Size = Vector3.new(w, h, len)
	end
	trailPart.Position = Vector3.new(mid.X, h / 2, mid.Z)
end

----------------------------------------------------------------------
-- Fantasma
----------------------------------------------------------------------

--[[
	Una corrida entera cabe en su lista de instantes de giro: la posicion
	sale de la misma formula que la del jugador (posicion = f(tiempo de la
	cancion, giros)). Por eso el fantasma no necesita que nadie transmita
	posiciones por la red, y por eso va perfectamente sincronizado aunque
	se haya grabado hace meses: los dos corren contra la misma cancion.
]]

local function ghostCornersFor(turns, ghostSpeed)
	-- El indice 0 es el origen, para que el tramo i siempre empiece en i-1.
	local corners = { [0] = Vector3.new(0, 0, 0) }
	local previous = 0

	for i, t in ipairs(turns) do
		corners[i] = corners[i - 1] + PathBuilder.directionFor(i) * ghostSpeed * (t - previous)
		previous = t
	end

	return corners
end

local function fetchGhost(levelId)
	task.spawn(function()
		local ok, run = pcall(function()
			return getGhost:InvokeServer(levelId)
		end)

		-- Si el jugador ya se fue a otro nivel mientras llegaba, se descarta.
		if not ok or typeof(run) ~= "table" or currentLevelId ~= levelId then
			return
		end

		ghost = {
			turns = run.turns,
			name = run.name,
			corners = ghostCornersFor(run.turns, Chart.speed(level)),
		}
	end)
end

local function ensureGhostPart()
	if ghostPart then
		return
	end

	local p = Instance.new("Part")
	p.Name = "Ghost"
	p.Anchored = true
	p.CanCollide = false
	p.Material = Enum.Material.Neon
	p.Color = Config.colors.ghost
	p.Transparency = Config.ghostTransparency
	p.Size = Vector3.new(Config.lineWidth, Config.lineHeight, Config.lineWidth)
	p.Position = Vector3.new(0, Config.lineHeight / 2, 0)
	p.Parent = workspace

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.new(0, 160, 0, 24)
	billboard.StudsOffset = Vector3.new(0, 2.5, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = p

	local tag = Instance.new("TextLabel")
	tag.BackgroundTransparency = 1
	tag.Size = UDim2.new(1, 0, 1, 0)
	tag.Font = Enum.Font.GothamBold
	tag.TextSize = 14
	tag.TextColor3 = Config.colors.ghost
	tag.TextStrokeTransparency = 0.6
	tag.Text = ghost.name or "fantasma"
	tag.Parent = billboard

	ghostPart = p
end

local function updateGhost(t)
	if not Config.showGhost or not ghost then
		return
	end

	ensureGhostPart()

	-- El cursor solo avanza, igual que el tiempo de la cancion.
	while ghostCursor <= #ghost.turns and t >= ghost.turns[ghostCursor] do
		ghostCursor += 1
	end

	local segment = ghostCursor
	local startTime = (segment > 1) and ghost.turns[segment - 1] or 0
	local pos = ghost.corners[segment - 1]
		+ PathBuilder.directionFor(segment) * speed * (t - startTime)

	ghostPart.Position = Vector3.new(pos.X, Config.lineHeight / 2, pos.Z)
end

----------------------------------------------------------------------
-- Ciclo de juego
----------------------------------------------------------------------

-- La tarjeta de estado solo existe cuando hay algo que decir ("listo",
-- un aviso); con texto vacio se va. Lo que tiene decision (morir, ganar)
-- va en la tarjeta de resultados.
local function setStatus(main, hint)
	hud.statusLabel.Text = main or ""
	hud.hintLabel.Text = hint or ""
	hud.hintLabel.Visible = (hint or "") ~= ""

	local visible = hud.statusLabel.Text ~= "" or hud.hintLabel.Text ~= ""
	if visible and not hud.statusCard.Visible then
		UI.pop(hud.statusCard, 1.08)
	end
	hud.statusCard.Visible = visible
end

-- Cada vez que se pide mostrar resultados el token cambia: si en la
-- espera el jugador se fue al menu o reinicio, la tarjeta vieja no llega.
local resultToken = 0

local function hideResults()
	resultToken += 1
	results.card.Visible = false
end

--[[
	La tarjeta de resultados, animada: el porcentaje cuenta desde cero
	hasta el numero real, y los diamantes se encienden uno a uno detras.
	Cuenta lo que importa en el orden en que importa: cuanto recorriste,
	cuanto recogiste, y tu mejor marca para saber si valio la pena.
]]
-- Que tan cerca de la ruta fue la corrida: la desviacion promedio de cada
-- giro contra el instante del nivel, si se siguio la ruta giro a giro. Es
-- el mismo numero que mide el servidor para el fantasma.
local function runAccuracy()
	if #runTurns ~= #times then
		return nil
	end
	local total = 0
	for i, t in ipairs(runTurns) do
		local diff = math.abs(t - times[i])
		if diff > Config.hitWindow then
			return nil
		end
		total += diff
	end
	return total / #times
end

local function showResults(finished, fraction, diamonds, reason)
	resultToken += 1
	local token = resultToken

	-- La marca anterior, para decir si esta corrida la supero.
	local entry = progressOf(currentLevelId)
	local improved = fraction > entry.best or diamonds > entry.diamonds
	recordRun(currentLevelId, fraction, diamonds, finished)
	local perfect = finished and diamonds >= World.DIAMONDS

	results.title.TextColor3 = finished and UI.color.success or UI.color.danger
	results.title.Text = perfect and "¡Perfecto!" or (finished and "¡Nivel completado!" or "Fallaste")
	results.level.Text = reason and string.format("%s   ·   %s", level.name, reason) or level.name
	results.percent.Text = "0%"
	results.diamondsLabel.Text = ""
	results.best.Text = ""
	for i = 1, World.DIAMONDS do
		UI.setFilled(results.gems[i], false)
	end

	local percent = math.floor(fraction * 100 + 0.5)
	local accuracy = finished and runAccuracy()

	-- Probando desde el editor hay tres salidas; si no, dos.
	local testing = results.editorReturn ~= nil
	results.toEditor.Visible = testing
	local w = testing and UDim2.new(1 / 3, -7, 1, 0) or UDim2.new(0.5, -5, 1, 0)
	results.retry.Size = w
	results.menu.Size = w
	results.toEditor.Size = w

	results.card.Visible = true
	UI.pop(results.card, 1.08)

	task.spawn(function()
		-- El porcentaje sube en medio segundo, suavizando al final.
		local t0 = os.clock()
		local duration = 0.55
		while os.clock() - t0 < duration do
			if token ~= resultToken then return end
			local k = math.clamp((os.clock() - t0) / duration, 0, 1)
			k = 1 - (1 - k) ^ 3
			results.percent.Text = string.format("%d%%", math.floor(percent * k))
			RunService.RenderStepped:Wait()
		end
		results.percent.Text = string.format("%d%%", percent)
		if percent == 100 then
			UI.pop(results.percent, 1.25)
		end

		for i = 1, diamonds do
			if token ~= resultToken then return end
			UI.setFilled(results.gems[i], true)
			if sfx.collect then
				sfx.collect.PlaybackSpeed = 1 + i * 0.06
				sfx.collect:Play()
			end
			task.wait(0.07)
		end
		if token ~= resultToken then return end

		results.diamondsLabel.Text = diamonds >= World.DIAMONDS and "todos los diamantes"
			or string.format("%d de %d diamantes", diamonds, World.DIAMONDS)

		local parts = {}
		if accuracy then
			table.insert(parts, string.format("precisión %.0f ms", accuracy * 1000))
		elseif finished then
			table.insert(parts, "por tu propio camino")
		end
		if improved and (entry.best > 0 or entry.diamonds > 0) then
			table.insert(parts, "¡nueva mejor marca!")
		elseif entry.done then
			table.insert(parts, string.format("tu mejor: completado  ·  %d diamantes", entry.diamonds))
		elseif entry.best > 0 then
			table.insert(parts, string.format("tu mejor: %d%%  ·  %d diamantes", math.floor(entry.best * 100), entry.diamonds))
		end
		results.best.Text = table.concat(parts, "     ")
	end)
end

--[[
	Caida al vacio, como en el original: el tramo que iba creciendo se
	desprende, se le enciende la fisica y cae rotando fuera del camino. Es
	el UNICO momento en que la linea toca la fisica; el movimiento normal es
	matematico y esto se limita a soltar un bloque que ya no importa. El
	resto de la linea queda como registro de hasta donde llegaste.

	Chocar y caer se ven distinto: al chocar el tramo rebota hacia atras y
	la camara se sacude; al caer se desliza por el borde y se hunde.
]]
local function playDeathAnimation(crashed)
	if not headPart or not trailPart then return end

	spawnBurst(headPart.Position, Config.colors.danger, Config.deathBurstCount)
	spawnBurst(headPart.Position, theme.trail, Config.deathBurstCount)

	local falling = trailPart
	trailPart = nil
	falling.Color = Config.colors.danger
	falling.Anchored = false
	falling.CanCollide = false
	if crashed then
		shake = 1
		falling.AssemblyLinearVelocity = -direction * speed * 0.5 + Vector3.new(0, 9, 0)
		falling.AssemblyAngularVelocity = Vector3.new(direction.Z * 10, 3, -direction.X * 10)
		if sfx.crash then sfx.crash:Play() end
	else
		falling.AssemblyLinearVelocity = direction * speed * 0.6 + Vector3.new(0, 4, 0)
		falling.AssemblyAngularVelocity = Vector3.new(direction.Z * 6, 0, -direction.X * 6)
		if sfx.fall then sfx.fall:Play() end
	end
	Debris:AddItem(falling, 4)
end

-- La musica no se corta: se apaga en un tercio de segundo, que es lo que
-- tarda el bloque en salir de pantalla.
local function fadeOutMusic()
	local tween = TweenService:Create(sound, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Volume = 0 })
	tween:Play()
	tween.Completed:Connect(function()
		if state ~= "playing" then
			sound:Stop()
		end
	end)
end

--[[
	Morir en dos tiempos: primero se ve la caida (dying) con el HUD todavia
	puesto, y despues de deathHoldSeconds entra la tarjeta. La corrida se
	reporta igual que una completada: el servidor puede guardar el
	porcentaje y los diamantes aunque no se llegara al final.
]]
local function die(reason, crashed)
	if state ~= "playing" then return end
	state = "dying"
	local elapsed = musicTime()
	clockStarted = false
	fadeOutMusic()
	playDeathAnimation(crashed)

	local fraction = math.clamp(elapsed / times[#times], 0, 1)
	local diamonds = gems.count
	-- Una vista previa desde el segundo X no es una corrida: no se reporta.
	if not previewStart then
		reportRun:FireServer(currentLevelId, elapsed, runTurns, false)
	end

	local token = resultToken + 1
	resultToken = token
	task.delay(Config.deathHoldSeconds, function()
		if state ~= "dying" or token ~= resultToken then return end
		state = "dead"
		showResults(false, fraction, diamonds, reason)
	end)
end

--[[
	Gana el cliente, pero lo que queda guardado depende de que el servidor
	acepte la corrida (ver ProgressService). Al ganar la linea se queda
	quieta al final del camino, estalla en su propio color y, tras un
	respiro, entra la tarjeta.
]]
local function win(elapsed)
	state = "won"
	clockStarted = false
	fadeOutMusic()
	if headPart then
		spawnBurst(headPart.Position, theme.trail, Config.deathBurstCount)
		spawnBurst(headPart.Position, theme.corner, Config.deathBurstCount)
	end

	if currentLevelId then
		-- La mejor corrida pudo cambiar: que el inicio la vuelva a pedir.
		bestRuns[currentLevelId] = nil
	end

	-- Los giros reales van con el reporte: son la prueba de la corrida y,
	-- si es la mejor, el fantasma que vera el proximo jugador. Una vista
	-- previa desde el segundo X no cuenta.
	if not previewStart then
		reportRun:FireServer(currentLevelId, elapsed, runTurns, true)
	end

	local diamonds = gems.count
	local token = resultToken + 1
	resultToken = token
	task.delay(Config.winHoldSeconds, function()
		if state ~= "won" or token ~= resultToken then return end
		showResults(true, 1, diamonds, nil)
	end)
end

-- Deja lista la escena (camino, cabeza, marcadores) sin arrancar musica ni
-- reloj, para que la cuenta atras muestre el nivel quieto antes de jugar.
local function buildScene()
	clearScene()

	trailFolder = Instance.new("Folder")
	trailFolder.Name = "Trail"
	trailFolder.Parent = workspace

	theme = Theme.get(level)
	Theme.apply(theme)

	local model, _corners, _segments, chartTimes, chartSpeed = PathBuilder.build(workspace, level)
	pathModel = model
	times = chartTimes
	speed = chartSpeed

	-- El mismo mundo que va a juzgar la partida arma el paisaje: lo que se
	-- ve es lo que se pisa.
	world = World.of(level, times, speed, currentLevelId)
	sceneryModel = Scenery.build(workspace, level, world, theme, times)
	stageData = Stage.build(workspace, level, currentLevelId)
	refreshGuide()
	buildDiamonds()

	headPart = Instance.new("Part")
	-- Invisible a proposito: el frente de la cinta es la cabeza. Esto solo
	-- existe para que la camara y el fantasma tengan un punto que seguir.
	headPart.Name = "Head"
	headPart.Anchored = true
	headPart.CanCollide = false
	headPart.Transparency = 1
	headPart.Size = Vector3.new(Config.headSize, Config.headSize, Config.headSize)
	headPart.Position = Vector3.new(0, Config.headSize / 2, 0)
	headPart.Parent = workspace

	anchorPos = Vector3.new(0, 0, 0)
	anchorTime = 0
	direction = PathBuilder.directionFor(1)
	nextTurn = 1
	metroIndex = 1
	trailPart = newTrailPart(anchorPos, direction, true)
	runTurns = {}

	--[[
		Previsualizacion desde un segundo dado (el plugin de Studio lo pide
		por atributos del Workspace): la linea arranca donde estaria en ese
		instante, con el tramo recorrido ya dibujado, y la cancion empieza
		ahi. Sirve para revisar un pasaje sin jugar el nivel entero.
	]]
	if previewStart and previewStart > 0 then
		local corners = world.corners
		while nextTurn <= #times and times[nextTurn] <= previewStart do
			local corner = corners[nextTurn]
			updateTrail(corner)
			table.insert(runTurns, times[nextTurn])
			anchorPos = corner
			anchorTime = times[nextTurn]
			nextTurn += 1
			direction = PathBuilder.directionFor(nextTurn)
			trailPart = newTrailPart(corner, direction, false)
		end
		metroIndex = nextTurn
		local pos = anchorPos + direction * speed * (previewStart - anchorTime)
		headPart.Position = Vector3.new(pos.X, Config.lineHeight / 2, pos.Z)
		updateTrail(pos)
		if stageData then
			Stage.update(stageData, previewStart, level.bpm and (60 / level.bpm) or nil)
		end
	end

	ghostCursor = 1
	if Config.showGhost and not ghost then
		fetchGhost(currentLevelId)
	end

	clockStarted = false
	hud.timing.Text = ""
end

local function beginPlaying()
	state = "playing"
	setStatus("", "")
	hud.countdown.Text = ""
	hud.bar.Visible = true
	hud.fill.Size = UDim2.new(0, 0, 1, 0)

	sound.Volume = sfx.musicVolume()
	sound.TimePosition = previewStart or 0
	sound:Play()

	-- El reloj arranca cuando el audio realmente empieza a sonar,
	-- no cuando pedimos que suene.
	task.spawn(function()
		local t0 = os.clock()
		while state == "playing" and not clockStarted do
			if sound.IsPlaying and sound.TimePosition > 0 then
				baseMusic = sound.TimePosition
				baseClock = os.clock()
				clockStarted = true
			elseif os.clock() - t0 > 5 then
				setStatus("El audio no se pudo reproducir", "Revisa el audioId del nivel")
				state = "dead"
				return
			end
			RunService.Heartbeat:Wait()
		end
	end)
end

-- Cuenta atras antes de jugar: da tiempo a leer el tramo inicial del camino
-- y a soltar el toque de "empezar" antes de que la musica ya vaya corriendo.
local function startRun()
	buildScene()
	state = "countdown"
	setStatus("", "")
	hideResults()
	hud.statusLabel.TextColor3 = UI.color.ink
	hud.countdown.TextColor3 = theme.trail

	task.spawn(function()
		for i = Config.countdownSeconds, 1, -1 do
			if state ~= "countdown" then return end
			hud.countdown.Text = tostring(i)
			UI.pop(hud.countdown, 1.6)
			task.wait(1)
		end
		if state == "countdown" then
			beginPlaying()
		end
	end)
end

----------------------------------------------------------------------
-- Pausa
----------------------------------------------------------------------

--[[
	Pausar detiene la cancion y el reloj; la linea se queda donde esta. Al
	reanudar hay una cuenta corta (3-2-1, mas rapida que la de inicio) y
	el reloj se vuelve a anclar a la posicion real del audio, que es la
	misma regla de siempre: manda la cancion, no el tiempo acumulado.
]]
function pauseUI.pauseGame()
	if state ~= "playing" then
		return
	end
	state = "paused"
	sound:Pause()
	clockStarted = false
	pauseUI.level.Text = level.name
	pauseUI.music:Set(settings.music)
	refreshGuideButton()
	pauseUI.dim.Visible = true
	UI.enter(pauseUI.card, 24)
end

function pauseUI.resumeGame()
	if state ~= "paused" then
		return
	end
	pauseUI.dim.Visible = false
	state = "resuming"
	hud.countdown.TextColor3 = theme.trail
	task.spawn(function()
		for i = 3, 1, -1 do
			if state ~= "resuming" then return end
			hud.countdown.Text = tostring(i)
			UI.pop(hud.countdown, 1.5)
			task.wait(0.55)
		end
		if state ~= "resuming" then return end
		hud.countdown.Text = ""
		state = "playing"
		sound.Volume = sfx.musicVolume()
		sound:Resume()
		baseMusic = sound.TimePosition
		baseClock = os.clock()
		clockStarted = true
	end)
end

-- Salir de la pausa hacia otro sitio: se cierra el panel y se corta la
-- cancion sin fundido, porque ya estaba parada.
function pauseUI.leavePause()
	pauseUI.dim.Visible = false
	sound:Stop()
	state = "dead"
end

local function showMenu()
	clearScene()
	state = "menu"
	results.editorReturn = nil
	-- Una prueba desde el segundo X del editor termina aqui; lo que se
	-- juegue desde el menu arranca desde el principio.
	previewStart = nil
	hud.guideButton.Visible = false
	hud.pauseButton.Visible = false
	pauseUI.dim.Visible = false
	sfx.lobbyMusic(true)
	setStatus("", "")
	hideResults()
	hud.countdown.Text = ""
	hud.progress.Text = ""
	hud.levelName.Text = ""
	hud.timing.Text = ""
	hud.diamondLabel.Text = ""
	hud.diamond.Visible = false
	hud.bar.Visible = false
	shake = 0
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = CFrame.lookAt(Config.cameraOffset, LOOK_DIR * Config.cameraLookAhead)
	lobbyUI.frame.Visible = false

	-- Si se viene de jugar un nivel, el inicio queda parado en ese nivel.
	for i, id in ipairs(shown()) do
		if id == currentLevelId then
			selectedIndex = i
		end
	end

	homeFrame.Visible = true
	showTab("niveles")
	fitLevelsCanvas()
	refreshStage()
	UI.pop(diorama, 1.06)
end

local function hideMenu()
	homeFrame.Visible = false
	hud.guideButton.Visible = true
	hud.pauseButton.Visible = true
	refreshGuideButton()
	-- El HUD entra deslizandose desde arriba.
	UI.slideIn(hud.frame, UDim2.new(0, 0, 0, -70))
	UI.slideIn(hud.guideButton, UDim2.new(0, 0, 0, -70))
	UI.slideIn(hud.pauseButton, UDim2.new(0, 0, 0, -70))
end

-- Solo cambia el SoundId del Sound persistente y precarga; no crea uno
-- nuevo por nivel, asi que cambiar de nivel no deja sonidos huerfanos.
local function loadLevel(id)
	currentLevelId = id
	level = Chart.getLevel(id)

	-- El fantasma pertenece a un nivel: al cambiar hay que soltarlo, o se
	-- dibujaria el del nivel anterior hasta que llegue el nuevo.
	ghost = nil

	state = "loading"
	hideResults()
	hud.statusLabel.TextColor3 = UI.color.ink
	hud.levelName.Text = level.name
	setStatus("", "")

	-- Jugando eres la linea: el avatar se va de la plaza.
	camera.CameraType = Enum.CameraType.Scriptable
	setPresence:FireServer("playing")
	sfx.lobbyMusic(false)

	sound.SoundId = level.audioId

	task.spawn(function()
		-- El telon baja del color del nivel, se cambia de mundo detras, y
		-- vuelve a subir ya con el nivel armado.
		hud.curtain.BackgroundColor3 = Theme.get(level).fog
		fade(0, 0.25).Completed:Wait()
		hideMenu()

		pcall(function()
			ContentProvider:PreloadAsync({ sound })
		end)
		-- Un nivel del editor llega ligero (sin escenario); el escenario se
		-- pide al ir a jugarlo, una vez, y queda en la tabla del nivel.
		if level.dataId and typeof(level.scene) ~= "table" then
			local ok, data = pcall(function()
				return editorRemotes.load:InvokeServer(level.dataId)
			end)
			if ok and typeof(data) == "table" then
				level.scene = data
			end
		end
		if state == "loading" then
			-- El mundo se arma ya, para que el nivel se vea detras del aviso
			-- y no una pantalla negra. startRun lo vuelve a armar limpio.
			buildScene()
			state = "ready"
			setStatus(level.name, "Toca para empezar   ·   M vuelve al menú")
		end
		fade(1, 0.5)
	end)
end

----------------------------------------------------------------------
-- Lobby
----------------------------------------------------------------------

--[[
	En la plaza eres tu avatar, con la camara normal de Roblox. Cruzar el
	umbral de un portal abre la seleccion de niveles de ese mundo (la
	pantalla de inicio, filtrada). Al salir de un nivel se vuelve a la
	seleccion, y desde ahi "Lobby" te deja de nuevo al pie del portal.

	La geometria la arma el servidor (todos caminan sobre lo mismo); aqui
	se arma solo lo que se mueve y lo que se lee: mariposas, nubes, el
	diamante del monumento y los tableros de records de cada portal.
]]

-- Lo poco de interfaz que hay en la plaza: un consejo arriba y, abajo a
-- la derecha, las pestanas que no dependen de un mundo.
lobbyUI.frame = Instance.new("Frame")
lobbyUI.frame.Name = "LobbyHUD"
lobbyUI.frame.BackgroundTransparency = 1
lobbyUI.frame.Size = UDim2.new(1, 0, 1, 0)
lobbyUI.frame.Visible = false
lobbyUI.frame.Parent = gui

lobbyUI.hint = UI.text(lobbyUI.frame, {
	text = "Camina hasta un portal para elegir mundo", size = 16, font = UI.font.bold,
	tone = "inkSoft", anchor = Vector2.new(0.5, 0), position = UDim2.new(0.5, 0, 0, 26),
	width = UDim2.new(0, 520, 0, 24),
})
lobbyUI.hint.TextStrokeTransparency = 0.7

lobbyUI.players = UI.text(lobbyUI.frame, {
	size = 13, font = UI.font.bold, tone = "inkSoft", align = "Left",
	position = UDim2.new(0, 28, 0, 22), width = UDim2.new(0, 300, 0, 20),
})
lobbyUI.players.TextStrokeTransparency = 0.7

lobbyUI.nav = UI.panel(lobbyUI.frame, {
	name = "Nav", size = UDim2.new(0, isEditor and 520 or 400, 0, 56),
	position = UDim2.new(1, -24, 1, -22), anchor = Vector2.new(1, 1),
	padding = 6, paddingX = 8, radius = 18,
})
UI.list(lobbyUI.nav, 6, true).HorizontalAlignment = Enum.HorizontalAlignment.Right

lobbyUI.toast = UI.panel(lobbyUI.frame, {
	name = "Toast", size = UDim2.new(0, 360, 0, 0), position = UDim2.new(0.5, 0, 0, 70),
	anchor = Vector2.new(0.5, 0), padding = 12, paddingX = 18, radius = 14, visible = false,
})
lobbyUI.toast.AutomaticSize = Enum.AutomaticSize.Y
lobbyUI.toastLabel = UI.text(lobbyUI.toast, { size = 14, font = UI.font.bold, height = 20, wrap = true })
lobbyUI.toastUntil = 0

-- El boton de volver a la plaza, en la barra superior del inicio.
lobbyUI.back = UI.button(topBar, {
	name = "ToLobby", text = "‹  Lobby", size = 15, width = UDim2.new(0, 120, 0, 40), radius = 20,
})
lobbyUI.back.AnchorPoint = Vector2.new(1, 0)
lobbyUI.back.Position = UDim2.new(1, 0, 0, 8)

function lobbyUI.lobbyToast(text)
	lobbyUI.toastLabel.Text = text
	lobbyUI.toast.Visible = true
	UI.pop(lobbyUI.toast, 1.06)
	lobbyUI.toastUntil = os.clock() + 2.4
end

--[[
	Estacion Musica: al acercarse al piano se abre un panel con las
	canciones de los niveles y un boton para escuchar un trozo de cada una.
	La previsualizacion usa el mismo Sound de los niveles (que en la plaza
	esta libre); la musica de la plaza baja mientras tanto y vuelve al
	cerrar o al alejarse.
]]
lobbyUI.music = UI.panel(lobbyUI.frame, {
	name = "MusicPanel", size = UDim2.new(0, 360, 0, 0), position = UDim2.new(1, -24, 0.5, 0),
	anchor = Vector2.new(1, 0.5), padding = 20, paddingX = 22, visible = false,
})
lobbyUI.music.AutomaticSize = Enum.AutomaticSize.Y
UI.list(lobbyUI.music, 8)
UI.text(lobbyUI.music, { text = "MÚSICA", size = 24, font = UI.font.display, tone = "accent", order = 0, height = 30 })
UI.text(lobbyUI.music, { text = "Escucha un trozo de cada canción", size = 13, tone = "inkDim", order = 1, height = 18 })
lobbyUI.musicRows = {}
lobbyUI.previewing = nil

function lobbyUI.stopPreview()
	if lobbyUI.previewing then
		sound:Stop()
		lobbyUI.previewing = nil
		sfx.lobbyMusic(true)
		for _, row in pairs(lobbyUI.musicRows) do
			row.Text = row:GetAttribute("Label")
		end
	end
end

function lobbyUI.previewSong(levelId)
	local lvl = Chart.getLevel(levelId)
	if lobbyUI.previewing == levelId then
		lobbyUI.stopPreview()
		return
	end
	lobbyUI.stopPreview()
	lobbyUI.previewing = levelId
	sfx.lobbyMusic(false)
	sound.SoundId = lvl.audioId
	sound.Volume = sfx.musicVolume()
	-- Un trozo del medio, que es donde la cancion ya arranco.
	sound.TimePosition = 12
	sound:Play()
	local row = lobbyUI.musicRows[levelId]
	if row then
		row.Text = "■  " .. lvl.name .. "   ·   sonando"
	end
	task.delay(18, function()
		if lobbyUI.previewing == levelId then
			lobbyUI.stopPreview()
		end
	end)
end

function lobbyUI.refreshMusicPanel()
	for _, row in pairs(lobbyUI.musicRows) do
		row:Destroy()
	end
	lobbyUI.musicRows = {}
	for i, id in ipairs(levelOrder) do
		local lvl = Chart.getLevel(id)
		local label = "▶  " .. lvl.name
		local row = UI.button(lobbyUI.music, {
			name = id, text = label, size = 15, order = 10 + i, height = 42,
			onClick = function()
				lobbyUI.previewSong(id)
			end,
		})
		row:SetAttribute("Label", label)
		lobbyUI.musicRows[id] = row
	end
	if not lobbyUI.musicClose then
		lobbyUI.musicClose = UI.button(lobbyUI.music, {
			name = "Close", text = "Cerrar", size = 14, order = 999, height = 38, role = "ghost",
			onClick = function()
				lobbyUI.stopPreview()
				lobbyUI.music.Visible = false
			end,
		})
	end
end

function lobbyUI.openMusic()
	lobbyUI.refreshMusicPanel()
	lobbyUI.music.Visible = true
	UI.enter(lobbyUI.music, 20)
end

function lobbyUI.closeMusic()
	if lobbyUI.music.Visible then
		lobbyUI.stopPreview()
		lobbyUI.music.Visible = false
	end
end

-- El modelo del servidor y, encima, la vida que arma este cliente.
lobbyUI.model = nil
lobbyUI.life = nil

--[[
	Tableros: cada portal tiene un tablon donde se listan los niveles de su
	mundo con quien dejo la mejor corrida. Se escriben desde aqui porque la
	informacion es la misma que ya pide el inicio (GetGhost), cacheada en
	bestRuns.
]]
-- Escribe una cara de tablero: titulo y una fila por nivel con quien dejo
-- la mejor corrida. Los datos son los mismos que ya pide el inicio
-- (GetGhost), cacheados en bestRuns; lo que falte se pide y se repinta.
function lobbyUI.writeBoard(board, face, title, levels, pixelsPerStud)
	local surface = nil
	for _, child in ipairs(board:GetChildren()) do
		if child:IsA("SurfaceGui") and child.Face == face then
			surface = child
		end
	end
	if not surface then
		surface = Instance.new("SurfaceGui")
		surface.Face = face
		surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		surface.PixelsPerStud = pixelsPerStud or 40
		surface.LightInfluence = 0
		surface.Parent = board
		UI.pad(surface, 14, 18)
		UI.list(surface, 4)
	end
	for _, child in ipairs(surface:GetChildren()) do
		if child:IsA("TextLabel") or child:IsA("Frame") then
			child:Destroy()
		end
	end

	UI.text(surface, {
		text = title, size = 24, font = UI.font.display, color = Color3.fromRGB(110, 232, 255), order = 0, height = 30,
	})
	if #levels == 0 then
		UI.text(surface, {
			text = "próximamente", size = 15, color = Color3.fromRGB(200, 214, 224), align = "Left", height = 20, order = 1,
		})
		return
	end
	for i, id in ipairs(levels) do
		local lvl = Chart.getLevel(id)
		local run = bestRuns[id]
		if run == nil then
			task.spawn(function()
				local ok, fetched = pcall(function()
					return getGhost:InvokeServer(id)
				end)
				bestRuns[id] = (ok and fetched) or false
				if state == "lobby" then
					lobbyUI.refreshBoards()
				end
			end)
		end
		-- Una fila: la cara de quien tiene el record, el nivel y su marca.
		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1
		row.Size = UDim2.new(1, 0, 0, 24)
		row.LayoutOrder = i
		row.Parent = surface
		local faceImage = Instance.new("ImageLabel")
		faceImage.BackgroundColor3 = Color3.fromRGB(60, 88, 104)
		faceImage.BorderSizePixel = 0
		faceImage.Size = UDim2.new(0, 22, 0, 22)
		faceImage.Position = UDim2.new(0, 0, 0, 1)
		faceImage.Parent = row
		UI.corner(faceImage, 11)
		faceFor(run and run.userId, faceImage)
		faceImage.Visible = true
		local text = UI.text(row, {
			text = run and string.format("%s   ·   %s   ·   %.0f ms", lvl.name, run.name, run.accuracy * 1000)
				or string.format("%s   ·   —", lvl.name),
			size = 15, font = UI.font.bold, color = Color3.fromRGB(255, 255, 255), align = "Left",
			width = UDim2.new(1, -30, 1, 0), position = UDim2.new(0, 30, 0, 0),
		})
		text.TextTruncate = Enum.TextTruncate.AtEnd
	end
end

function lobbyUI.refreshBoards()
	if not lobbyUI.model then
		return
	end
	-- El tablero central: todos los niveles, por las dos caras.
	local central = lobbyUI.model:FindFirstChild("RecordsBoard")
	if central then
		lobbyUI.writeBoard(central, Enum.NormalId.Front, "RÉCORDS", levelOrder, 34)
		lobbyUI.writeBoard(central, Enum.NormalId.Back, "RÉCORDS", levelOrder, 34)
	end
	-- El de cada portal: solo los niveles de su mundo.
	for _, group in ipairs(lobbyUI.model:GetChildren()) do
		local worldId = group:GetAttribute("World")
		local board = worldId and group:FindFirstChild("Board")
		if board then
			local levels = {}
			for _, id in ipairs(levelOrder) do
				local lvl = Chart.getLevel(id)
				if (lvl.theme or Config.defaultTheme) == worldId then
					table.insert(levels, id)
				end
			end
			lobbyUI.writeBoard(board, Enum.NormalId.Front, "RÉCORDS", levels, 40)
		end
	end
end

function lobbyUI.refreshLobbyPlayers()
	local count = #Players:GetPlayers()
	lobbyUI.players.Text = count == 1 and "solo tú en la plaza" or (count .. " en la plaza")
end

-- Un cambio de pantalla detras del telon: baja del color dado, se hace
-- el cambio, y vuelve a subir. Para que ninguna transicion sea un corte.
function lobbyUI.withCurtain(color, fn)
	hud.curtain.BackgroundColor3 = color
	fade(0, 0.22).Completed:Wait()
	fn()
	fade(1, 0.45)
end

-- Entrar (o volver) a la plaza. worldId dice de que portal se vuelve.
local function enterLobby(worldId)
	clearScene()
	hideResults()
	setStatus("", "")
	homeFrame.Visible = false
	hud.guideButton.Visible = false
	hud.pauseButton.Visible = false
	pauseUI.dim.Visible = false
	sfx.lobbyMusic(true)
	hud.progress.Text = ""
	hud.levelName.Text = ""
	hud.timing.Text = ""
	hud.diamondLabel.Text = ""
	hud.diamond.Visible = false
	hud.bar.Visible = false
	hud.countdown.Text = ""
	state = "lobby"
	lobbyUI.previewing = nil
	lobbyUI.music.Visible = false
	lobbyUI.triggerLock = nil

	Theme.apply(Lobby.theme)
	UI.setTheme(Lobby.theme)
	lobbyUI.frame.Visible = true
	lobbyUI.refreshLobbyPlayers()

	-- La camara vuelve a ser la normal de Roblox, siguiendo al avatar.
	camera.CameraType = Enum.CameraType.Custom
	setPresence:FireServer("lobby", worldId)

	task.spawn(function()
		if not lobbyUI.model then
			lobbyUI.model = workspace:WaitForChild("Lobby", 20)
		end
		if lobbyUI.model and not lobbyUI.life then
			lobbyUI.life = Lobby.buildLife(workspace, lobbyUI.model)
		end
		lobbyUI.refreshBoards()

		local character = player.Character or player.CharacterAdded:Wait()
		local humanoid = character:WaitForChild("Humanoid", 5)
		if humanoid then
			-- Un poco mas rapido que el estandar: el hub es amplio.
			humanoid.WalkSpeed = 20
			camera.CameraSubject = humanoid
		end
	end)
end

-- Cruzar un portal: la seleccion de niveles de ese mundo.
local function openWorld(worldId)
	lobbyUI.stopPreview()
	worldFilter = worldId
	selectedIndex = 1
	local list = shown()
	if #list == 0 then
		lobbyUI.lobbyToast("Este mundo aún no tiene niveles")
		return
	end
	-- El avatar se queda quieto detras del menu.
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.WalkSpeed = 0
	end
	currentLevelId = nil
	lobbyUI.withCurtain(Lobby.theme.fog, showMenu)
end

-- Las pestanas que no son de un mundo (comunidad, records, perfil) se
-- abren sin filtro.
local function openHome(tab)
	lobbyUI.stopPreview()
	worldFilter = nil
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.WalkSpeed = 0
	end
	lobbyUI.withCurtain(Lobby.theme.fog, function()
		showMenu()
		showTab(tab)
	end)
end

for i, tab in ipairs({
	{ id = "comunidad", text = "Comunidad" },
	{ id = "records", text = "Récords" },
	{ id = "perfil", text = "Perfil" },
	{ id = "editor", text = "Editor", editorOnly = true },
}) do
	if tab.editorOnly and not isEditor then
		continue
	end
	UI.button(lobbyUI.nav, {
		name = tab.id, text = tab.text, size = 14, order = i,
		width = UDim2.new(0, 118, 1, 0), radius = 12,
		onClick = function()
			if state == "lobby" then
				openHome(tab.id)
			end
		end,
	})
end

lobbyUI.back.MouseButton1Click:Connect(function()
	if state == "menu" then
		local world = worldFilter
		lobbyUI.withCurtain(Lobby.theme.fog, function()
			enterLobby(world)
		end)
	end
end)

-- Cada frame en la plaza: si el avatar esta en el umbral de un portal,
-- se abre ese mundo. El toast de "proximamente" se apaga solo.
local function stepLobby()
	if lobbyUI.toast.Visible and os.clock() > lobbyUI.toastUntil then
		lobbyUI.toast.Visible = false
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	-- Al volver del menu el avatar sigue parado en el mismo umbral: ese
	-- disparador queda bloqueado hasta que se sale de el.
	local inside = nil
	for _, trigger in ipairs(Lobby.triggers()) do
		if (root.Position - trigger.center).Magnitude < trigger.reach then
			inside = trigger
			break
		end
	end
	if not inside then
		lobbyUI.triggerLock = nil
		lobbyUI.closeMusic()
		return
	end
	if lobbyUI.triggerLock == inside.id then
		return
	end
	lobbyUI.triggerLock = inside.id

	if inside.kind == "community" then
		openHome("comunidad")
		return
	elseif inside.kind == "music" then
		lobbyUI.openMusic()
		return
	end

	worldFilter = inside.id
	if #shown() == 0 then
		local label = inside.id
		for _, world in ipairs(Lobby.WORLDS) do
			if world.id == inside.id then
				label = world.label
			end
		end
		lobbyUI.lobbyToast(label .. ": este mundo aún no tiene niveles")
		worldFilter = nil
	else
		openWorld(inside.id)
	end
end

--[[
	Tarjeta de nivel. A la izquierda una muestra con los tres colores del
	tema (suelo, camino, linea): es lo que le da a cada nivel una cara antes
	de jugarlo, como la imagen de la tarjeta en el original. A la derecha el
	check de completado.
]]
-- Tarjeta de un nivel de la comunidad en la pestana Comunidad. La muestra
-- de la izquierda lleva los tres colores del tema (fondo, camino, linea).
local communityOrder = 100

local function addCommunityCard(id, lvl, author)
	communityOrder += 1

	local card = UI.button(menuFrame, {
		name = id, order = communityOrder, height = 58, text = "",
		onClick = function()
			-- Un nivel de la comunidad puede ser de cualquier mundo: se quita
			-- el filtro para que aparezca.
			worldFilter = nil
			for i, existing in ipairs(shown()) do
				if existing == id then
					selectedIndex = i
				end
			end
			showTab("niveles")
			refreshStage()
		end,
	})

	local swatch = Instance.new("Frame")
	swatch.BackgroundTransparency = 1
	swatch.Size = UDim2.new(0, 14, 1, -16)
	swatch.Position = UDim2.new(0, 12, 0, 8)
	swatch.Parent = card
	UI.list(swatch, 2)

	local levelTheme = Theme.get(lvl)
	for i, color in ipairs({ levelTheme.fog, levelTheme.path, levelTheme.trail }) do
		local strip = Instance.new("Frame")
		strip.BackgroundColor3 = color
		strip.BorderSizePixel = 0
		strip.Size = UDim2.new(1, 0, 1 / 3, -2)
		strip.LayoutOrder = i
		strip.Parent = swatch
		UI.corner(strip, 3)
	end

	local name = UI.text(card, {
		text = lvl.name, size = 17, font = UI.font.bold, align = "Left",
		width = UDim2.new(1, -70, 0, 22), position = UDim2.new(0, 38, 0, 9),
	})
	name.TextTruncate = Enum.TextTruncate.AtEnd
	UI.text(card, {
		text = author or "", size = 13, tone = "inkDim", align = "Left",
		width = UDim2.new(1, -70, 0, 18), position = UDim2.new(0, 38, 0, 31),
	})
end

local function addCommunityButton(entry)
	for _, existing in ipairs(levelOrder) do
		if existing == entry.code then
			return
		end
	end

	Chart.register(entry.code, entry.level)
	registerLevel(entry.code, entry.author)
	addCommunityCard(entry.code, entry.level, entry.author)
	refreshDots()
	refreshNumberChip()
end

-- Abre el editor encima del juego. Mientras esta abierto el estado es
-- "editor", asi que handleInput y step() se quedan quietos: el editor tiene
-- sus propias teclas y su propia camara.
local function openEditor(level)
	hideMenu()
	hud.guideButton.Visible = false
	hud.pauseButton.Visible = false
	clearScene()
	state = "editor"
	setStatus("", "")
	hideResults()
	lobbyUI.frame.Visible = false
	camera.CameraType = Enum.CameraType.Scriptable
	setPresence:FireServer("playing")
	hud.progress.Text = ""
	hud.timing.Text = ""
	hud.diamondLabel.Text = ""
	hud.diamond.Visible = false

	LevelEditor.start({
		level = level,
		onExit = showMenu,
		onPublished = function(code, published)
			addCommunityButton({ code = code, level = published, author = player.DisplayName })
		end,
	})
end

--[[
	El editor completo (Editor.luau), solo para cuentas con permiso. Mientras
	esta abierto el estado es "editing": handleInput y step() no hacen nada
	y el editor lleva su camara, su input y su interfaz. Al salir vuelve al
	inicio en la pestana Editor; "Probar" guarda y juega el nivel.
]]
local function openLevelEditor(id, data, view)
	hideMenu()
	hud.guideButton.Visible = false
	hud.pauseButton.Visible = false
	clearScene()
	state = "editing"
	setStatus("", "")
	hideResults()
	results.editorReturn = nil
	lobbyUI.frame.Visible = false
	hud.bar.Visible = false
	camera.CameraType = Enum.CameraType.Scriptable
	setPresence:FireServer("playing")
	hud.progress.Text = ""
	hud.levelName.Text = ""
	hud.timing.Text = ""
	hud.diamondLabel.Text = ""
	hud.diamond.Visible = false
	sfx.lobbyMusic(false)

	local ctx = {
		id = id,
		data = data,
		view = view,
		remotes = editorRemotes,
		onExit = function()
			Editor.stop()
			camera.FieldOfView = Config.cameraFov
			showMenu()
			showTab("editor")
		end,
		onPlay = function(savedId, savedData, startAt)
			-- Se recuerda de donde se vino, para que la tarjeta de resultados
			-- ofrezca volver al editor en el mismo sitio.
			results.editorReturn = { id = savedId, data = savedData, view = Editor.view() }
			Editor.stop()
			camera.FieldOfView = Config.cameraFov
			-- "Probar aqui": la corrida arranca en el segundo del cursor, como
			-- la vista previa del plugin (no cuenta como corrida real).
			previewStart = (typeof(startAt) == "number" and startAt > 0.05) and startAt or nil
			local lvl = LevelData.toLevel(savedData, savedId)
			Chart.register(savedId, lvl)
			registerLevel(savedId)
			worldFilter = nil
			for i, existing in ipairs(levelOrder) do
				if existing == savedId then
					selectedIndex = i
				end
			end
			state = "menu"
			loadLevel(savedId)
		end,
	}
	--[[
		Si el editor no llega a arrancar (un fallo dentro de start), antes
		quedaba a medias y en silencio: la pantalla se veia pero nada
		respondia. Ahora se cierra lo que haya quedado, se vuelve al menu y
		se dice qué pasó, con el error completo en la consola.
	]]
	local ok, err = pcall(Editor.start, ctx)
	if not ok then
		warn("[Editor] no pudo abrir: " .. tostring(err))
		pcall(Editor.stop)
		camera.FieldOfView = Config.cameraFov
		showMenu()
		showTab("editor")
		setStatus("El editor no pudo abrir", tostring(err):match("[^:]+$") or "mira la consola")
	end
end

local function buildMenu()
	for _, id in ipairs(Chart.listLevels()) do
		registerLevel(id)
	end

	UI.text(menuFrame, {
		text = "COMUNIDAD", size = 26, font = UI.font.display, tone = "accent", order = 0, height = 34,
	})
	UI.text(menuFrame, {
		text = "Niveles hechos por jugadores. Agrega uno con su código o crea el tuyo.",
		size = 13, tone = "inkDim", order = 1, height = 36, wrap = true,
	})

	local codeBox = UI.textBox(menuFrame, {
		name = "CodeBox", order = 2, height = 40, placeholder = "código de un nivel",
	})
	local codeStatus = UI.text(menuFrame, {
		size = 13, tone = "inkDim", order = 4, height = 18,
	})
	local addButton = UI.button(menuFrame, {
		name = "AddCode", order = 3, height = 40, size = 15,
		text = "Agregar con código",
	})

	addButton.MouseButton1Click:Connect(function()
		local code = codeBox.Text
		if #code == 0 then
			return
		end

		codeStatus.Text = "buscando..."
		addButton.Active = false

		local ok, result = pcall(function()
			return addCommunityLevel:InvokeServer(code)
		end)

		addButton.Active = true

		if not ok or typeof(result) ~= "table" then
			codeStatus.Text = "no se pudo consultar el código"
			return
		end

		if not result.ok then
			codeStatus.Text = result.error or "no se pudo agregar"
			return
		end

		addCommunityButton(result)
		codeBox.Text = ""
		codeStatus.Text = "agregado: " .. result.level.name
	end)

	UI.button(menuFrame, {
		name = "CreateLevel", order = 5, height = 48, size = 17,
		text = "Crear un nivel", role = "primary",
		onClick = function()
			openEditor(nil)
		end,
	})

	UI.text(menuFrame, {
		text = "TUS NIVELES", size = 12, font = UI.font.bold, tone = "inkDim",
		align = "Left", order = 99, height = 30,
	})
end

--[[
	Girar nunca mata por si mismo: la linea gira donde esta y sigue. Lo que
	mata es lo que pasa despues (step): salirse del terreno o chocar. Un
	giro a destiempo en un pasillo deja la linea corrida y se cae unos
	frames despues, que es como se muere en el original.
]]
local function turn()
	local t = musicTime()

	-- La linea gira exactamente donde esta el jugador en ese instante.
	local pos = anchorPos + direction * speed * (t - anchorTime)
	-- El tramo que termina se cierra con la esquina completa, y el nuevo
	-- arranca detras de esa cara (ver newTrailPart).
	updateTrail(pos)
	anchorPos = pos
	anchorTime = t
	nextTurn += 1
	direction = PathBuilder.directionFor(nextTurn)
	trailPart = newTrailPart(pos, direction, false)
	table.insert(runTurns, t)
	spawnBurst(Vector3.new(pos.X, Config.lineHeight / 2, pos.Z), theme.corner, Config.turnBurstCount)

	-- Lectura de precision contra el giro de la ruta mas cercano. Lejos de
	-- cualquiera no se dice nada: el jugador esta yendo por su cuenta.
	if Config.showTiming then
		local nearest
		for _, target in ipairs(times) do
			if not nearest or math.abs(t - target) < math.abs(t - nearest) then
				nearest = target
			end
		end
		local diff = nearest and (t - nearest)
		if diff and math.abs(diff) <= Config.hitWindow * 2 then
			hud.timing.Text = string.format("%+d ms", diff * 1000)
			hud.timing.TextColor3 = (math.abs(diff) < 0.06)
				and Color3.fromRGB(120, 255, 160)
				or Color3.fromRGB(255, 220, 120)
		else
			hud.timing.Text = ""
		end
	end
end

local function handleInput()
	if state == "ready" then
		startRun()
	elseif state == "playing" then
		turn()
	elseif state == "dead" or state == "won" then
		startRun()
	end
end

----------------------------------------------------------------------
-- Actualizacion por frame
----------------------------------------------------------------------

local function step()
	if headPart then
		local headPos = headPart.Position

		if state == "playing" and clockStarted then
			-- Resincronizacion: la cancion manda, el reloj local solo suaviza.
			local real = sound.TimePosition
			local predicted = musicTime()
			if sound.IsPlaying and math.abs(real - predicted) > 0.05 then
				baseMusic = real
				baseClock = os.clock()
			end

			local t = musicTime()

			if Config.metronome and metroSound then
				while metroIndex <= #times and t >= times[metroIndex] do
					metroSound:Play()
					metroIndex += 1
				end
			end

			if Config.autoPlay and nextTurn <= #times and t >= times[nextTurn] then
				turn()
			end

			local pos = anchorPos + direction * speed * (t - anchorTime)
			headPos = Vector3.new(pos.X, Config.lineHeight / 2, pos.Z)
			headPart.Position = headPos
			updateTrail(pos)
			updateGhost(t)

			-- Se gana por llegar viva al final de la cancion, por la ruta que
			-- sea. Se muere por lo que le pasa a la linea, no por el reloj.
			collectDiamonds(pos.X, pos.Z)

			if t >= times[#times] + World.TAIL_SECONDS * 0.9 then
				win(t)
			elseif not World.contains(world.rects, pos.X, pos.Z) then
				die("te saliste del terreno", false)
			elseif World.blocked(world.obstacles, pos.X, pos.Z, Config.lineWidth / 2) then
				die("chocaste", true)
			elseif world.solids and Stage.blockedAt(world.solids, pos.X, pos.Z, Config.lineWidth / 2, t) then
				die("chocaste", true)
			end

			-- El escenario con autoria se coloca como debe verse en t.
			if stageData then
				Stage.update(stageData, t, level.bpm and (60 / level.bpm) or nil)
				Stage.sky(stageData, t, theme.fog, theme.ambient)
			end

			-- En porcentaje y no en giros: dice cuanto falta de la CANCION,
			-- que es lo que el jugador siente, y sirve igual en un nivel de
			-- cuatro giros que en uno de doscientos.
			local fraction = math.clamp(t / times[#times], 0, 1)
			hud.progress.Text = string.format("%d%%", math.floor(fraction * 100))
			hud.fill.Size = UDim2.new(fraction, 0, 1, 0)
		end

		-- La camara no apunta a la cabeza sino a un punto POR DELANTE de ella,
		-- sobre la diagonal que sigue el camino. Asi la linea queda abajo en
		-- pantalla y el espacio se gasta mostrando lo que viene.
		local lookAhead = Config.cameraLookAhead
		local offset = (level and World.isField(level)) and Config.fieldCameraOffset or Config.cameraOffset
		local fov = Config.cameraFov
		-- Las claves de camara del escenario mandan sobre los valores base.
		if stageData and #stageData.cameraKeys > 0 then
			offset, lookAhead, fov = Stage.camera(stageData, musicTime(), offset, lookAhead, fov)
			if math.abs(camera.FieldOfView - fov) > 0.05 then
				camera.FieldOfView = fov
			end
		end
		local aim = headPos + LOOK_DIR * lookAhead
		local goal = CFrame.lookAt(headPos + offset, aim)
		local smooth = camera.CFrame:Lerp(goal, Config.cameraSmoothing)

		-- Golpe de camara al chocar: un temblor que se apaga en unos
		-- frames. Es un desplazamiento encima del suavizado, no lo altera.
		if shake > 0.01 then
			smooth = smooth * CFrame.new(
				shakeRng:NextNumber(-1, 1) * shake * 0.9,
				shakeRng:NextNumber(-1, 1) * shake * 0.6,
				0
			)
			shake *= 0.86
		else
			shake = 0
		end
		camera.CFrame = smooth
	end

	if state == "ready" or state == "countdown" or state == "playing" then
		animateDiamonds()
	end
	if state == "lobby" then
		stepLobby()
	end
end

----------------------------------------------------------------------
-- Arranque
----------------------------------------------------------------------

camera.CameraType = Enum.CameraType.Scriptable
camera.FieldOfView = Config.cameraFov
camera.CFrame = CFrame.lookAt(Config.cameraOffset, LOOK_DIR * Config.cameraLookAhead)

sound = Instance.new("Sound")
sound.Name = "Track"
sound.Volume = sfx.musicVolume()
sound.Parent = camera

local function systemSound(id, volume)
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = volume
	s.Parent = camera
	return s
end
sfx.collect = systemSound(Config.sounds.collect, 0.45)
sfx.crash = systemSound(Config.sounds.crash, 0.7)
sfx.fall = systemSound(Config.sounds.fall, 0.6)
UI.sounds.click = systemSound(Config.sounds.click, 0.18)
UI.sounds.click.PlaybackSpeed = 1.7

-- La musica de la plaza: en bucle, bajita, entra y sale en fundido.
if Config.lobbyMusic ~= "" then
	lobbyTrack = Instance.new("Sound")
	lobbyTrack.Name = "LobbyTrack"
	lobbyTrack.SoundId = Config.lobbyMusic
	lobbyTrack.Looped = true
	lobbyTrack.Volume = 0
	lobbyTrack.Parent = camera
end

if Config.metronome then
	metroSound = Instance.new("Sound")
	metroSound.SoundId = "rbxasset://sounds/electronicpingshort.wav"
	metroSound.Volume = 0.8
	metroSound.Parent = camera
end

-- Los botones de la tarjeta se conectan aqui y no donde se crean, porque
-- startRun y showMenu se definen mas abajo que la interfaz.
results.retry.MouseButton1Click:Connect(function()
	if state == "dead" or state == "won" then
		startRun()
	end
end)
results.menu.MouseButton1Click:Connect(function()
	if state == "dead" or state == "won" or state == "ready" then
		showMenu()
	end
end)
results.toEditor.MouseButton1Click:Connect(function()
	local back = results.editorReturn
	if back and (state == "dead" or state == "won") then
		results.editorReturn = nil
		openLevelEditor(back.id, back.data, back.view)
	end
end)
hud.guideButton.MouseButton1Click:Connect(toggleGuide)
profileGuideButton.MouseButton1Click:Connect(toggleGuide)
pauseUI.guide.MouseButton1Click:Connect(toggleGuide)
hud.pauseButton.MouseButton1Click:Connect(pauseUI.pauseGame)
pauseUI.resume.MouseButton1Click:Connect(pauseUI.resumeGame)
pauseUI.retry.MouseButton1Click:Connect(function()
	if state == "paused" then
		pauseUI.leavePause()
		startRun()
	end
end)
pauseUI.menu.MouseButton1Click:Connect(function()
	if state == "paused" then
		pauseUI.leavePause()
		showMenu()
	end
end)

-- El ajuste de musica se aplica al instante y se guarda un rato despues
-- del ultimo cambio (el servidor ya espacia las escrituras).
local function onMusicChanged(value)
	settings.music = value
	sfx.applyMusic()
	setSettings:FireServer(settings)
end
pauseUI.music = UI.slider(pauseUI.card, { name = "Music", order = 4, value = settings.music, onChange = onMusicChanged })
profileMusic = UI.slider(profileCard, { name = "Music", order = 6, value = settings.music, onChange = onMusicChanged })
playButton.MouseButton1Click:Connect(function()
	local id = shown()[selectedIndex]
	if state == "menu" and id then
		loadLevel(id)
	end
end)

-- Sin aviso de "conectando": la pantalla de carga cubre este momento.

task.spawn(function()
	local ok, result = pcall(function()
		return getProgress:InvokeServer()
	end)
	if ok and typeof(result) == "table" then
		progress = result
		if typeof(result._settings) == "table" then
			if typeof(result._settings.guide) == "boolean" then
				settings.guide = result._settings.guide
			end
			if typeof(result._settings.music) == "number" then
				settings.music = math.clamp(result._settings.music, 0, 1)
			end
		end
		sfx.applyMusic()
	end
	refreshGuideButton()

	buildMenu()

	--[[
		Niveles oficiales del editor: llegan ligeros (sin escenario) y se
		registran como niveles del juego, detras de los de archivo. Se puede
		volver a pedir (al marcar o quitar oficiales) sin rearmar nada.
	]]
	local function refreshOfficials()
		local ok, list = pcall(function()
			return editorRemotes.officials:InvokeServer()
		end)
		if not ok or typeof(list) ~= "table" then
			return
		end
		local seen = {}
		for _, entry in ipairs(list) do
			if typeof(entry) == "table" and typeof(entry.id) == "string" and typeof(entry.level) == "table" then
				seen[entry.id] = true
				local existing = nil
				pcall(function()
					existing = Chart.getLevel(entry.id)
				end)
				-- Se conserva el escenario ya cargado si el nivel no cambio.
				if existing and typeof(existing.scene) == "table" and existing.scene.meta
					and existing.scene.meta.updated == entry.level.updated then
					entry.level.scene = existing.scene
				end
				Chart.register(entry.id, entry.level)
				registerLevel(entry.id)
			end
		end
		-- Los que dejaron de ser oficiales salen del carrusel.
		for i = #levelOrder, 1, -1 do
			local id = levelOrder[i]
			local lvl = nil
			pcall(function()
				lvl = Chart.getLevel(id)
			end)
			if lvl and lvl.official and not seen[id] then
				table.remove(levelOrder, i)
				Chart.unregister(id)
			end
		end
		if homeFrame.Visible then
			selectedIndex = math.clamp(selectedIndex, 1, math.max(#shown(), 1))
			refreshStage()
		end
	end
	refreshOfficials()

	if editorTab then
		editorHome = EditorHome.build(editorTab, {
			UI = UI, Config = Config, Chart = Chart, LevelData = LevelData,
			remotes = editorRemotes,
			template = function()
				local id = shown()[selectedIndex]
				return id and Chart.getLevel(id) or nil
			end,
			play = function(id, lvl)
				Chart.register(id, lvl)
				registerLevel(id)
				worldFilter = nil
				for i, existing in ipairs(levelOrder) do
					if existing == id then
						selectedIndex = i
					end
				end
				loadLevel(id)
			end,
			onOfficialsChanged = refreshOfficials,
			edit = openLevelEditor,
		})
	end

	if Config.editorMode then
		-- Atajo de desarrollo: entrar directo al editor partiendo de un nivel
		-- que ya existe, para re-marcarlo. Un jugador llega al editor por el
		-- boton del menu, que empieza en blanco.
		openEditor(Chart.getLevel(Config.currentLevel))
	elseif typeof(workspace:GetAttribute("DL_PreviewLevel")) == "string"
		and workspace:GetAttribute("DL_PreviewLevel") ~= "" then
		-- Previsualizacion pedida desde el plugin de Studio: directo al nivel,
		-- desde el segundo indicado, girando sola si se pidio. Reintentar
		-- vuelve al mismo segundo, para iterar sobre un pasaje.
		local id = workspace:GetAttribute("DL_PreviewLevel")
		previewStart = tonumber(workspace:GetAttribute("DL_PreviewStart")) or 0
		Config.autoPlay = workspace:GetAttribute("DL_PreviewAuto") == true
		local ok = pcall(Chart.getLevel, id)
		if ok then
			registerLevel(id)
			camera.CameraType = Enum.CameraType.Scriptable
			loadLevel(id)
			-- Sin "toca para empezar": arranca sola al terminar de cargar.
			task.spawn(function()
				repeat
					task.wait(0.1)
				until state ~= "loading"
				if state == "ready" then
					startRun()
				end
			end)
		else
			enterLobby(nil)
		end
	else
		enterLobby(nil)
	end

	-- La pantalla de carga (ReplicatedFirst/Loading) espera esta senal para
	-- retirarse: detras ya hay un menu armado, no una pantalla negra.
	player:SetAttribute("DancingLineReady", true)

	-- Los niveles de la comunidad que este jugador ya se guardo. Llegan
	-- despues del menu a proposito: el menu no tiene por que esperarlos.
	local gotLevels, mine = pcall(function()
		return getCommunityLevels:InvokeServer()
	end)
	if gotLevels and typeof(mine) == "table" then
		for _, entry in ipairs(mine) do
			if typeof(entry) == "table" and typeof(entry.level) == "table" then
				addCommunityButton(entry)
			end
		end
	end
end)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end

	if input.KeyCode == Enum.KeyCode.M
		and (state == "ready" or state == "dead" or state == "won") then
		showMenu()
		return
	end

	if input.KeyCode == Enum.KeyCode.G and hud.guideButton.Visible then
		toggleGuide()
		return
	end

	if input.KeyCode == Enum.KeyCode.P then
		if state == "playing" then
			pauseUI.pauseGame()
		elseif state == "paused" then
			pauseUI.resumeGame()
		end
		return
	end

	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
		or input.KeyCode == Enum.KeyCode.Space
		or input.KeyCode == Enum.KeyCode.ButtonA
		or input.KeyCode == Enum.KeyCode.R then
		handleInput()
	end
end)

RunService.RenderStepped:Connect(step)
