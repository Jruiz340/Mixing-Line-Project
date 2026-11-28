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
local Run = require(Modules:WaitForChild("Run"))
local Stage = require(Modules:WaitForChild("Stage"))
local World = require(Modules:WaitForChild("World"))
local Lobby = require(Modules:WaitForChild("Lobby"))
local LevelData = require(Modules:WaitForChild("LevelData"))
local EditorHome = require(script.Parent:WaitForChild("EditorHome"))
local Editor = require(script.Parent:WaitForChild("Editor"))

local Remotes = Modules:WaitForChild("Remotes")
local reportRun = Remotes:WaitForChild("ReportRun")
local getProgress = Remotes:WaitForChild("GetProgress")
local getGhost = Remotes:WaitForChild("GetGhost")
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
	share = Remotes:WaitForChild("EditorShare"),
	import = Remotes:WaitForChild("EditorImport"),
	-- Enviar a revision (lo crea EditorService si el proyecto no lo trae).
	submit = Remotes:WaitForChild("EditorSubmit"),
}
-- Quien ve la pestana del editor (ver EditorAccess: los duenos, y todos si
-- Config.editorOpen). El servidor lo vuelve a comprobar en cada remoto.
local isEditor = require(Modules:WaitForChild("EditorAccess")).canEdit(Players.LocalPlayer.UserId)

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- La camara del juego: la misma formula que usan el editor y el plugin.
local GameCamera = require(Modules:WaitForChild("GameCamera"))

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
-- (16/11/2026) Por encima de los controles táctiles de Roblox (TouchGui, el
-- joystick que ocupa la parte de abajo a la izquierda): en el móvil los
-- botones de la plaza de esa zona (Logros, Récords, Comunidad, Perfil...)
-- no respondían, solo la Tienda, que está más arriba.
gui.DisplayOrder = 1
gui.Parent = player:WaitForChild("PlayerGui")
-- Los iconos propios: todo emoji suelto de la interfaz (de cualquier
-- pantalla, ahora y después) se cambia por su dibujo. Ver Icons.luau.
require(Modules:WaitForChild("Icons")).watch(player:WaitForChild("PlayerGui"))

--[[
	Luau admite como mucho 200 variables locales por ambito, y este archivo
	ya se paso una vez ("Out of local registers"). Por eso los elementos de
	interfaz que van juntos viven en tablas (hud, results, chips, gems, sfx)
	y no como locales sueltos: una tabla cuesta un solo registro.
]]

-- HUD de partida: nombre del nivel y porcentaje grande arriba a la izquierda,
-- y una barra fina pegada al borde superior que se llena con la cancion.
local hud = {}
-- La entrada al nivel y los resultados, como en el original (PlayScreens).
hud.screens = require(script.Parent:WaitForChild("PlayScreens"))
hud.frame = Instance.new("Frame")
hud.frame.Name = "HUD"
hud.frame.BackgroundTransparency = 1
hud.frame.Size = UDim2.new(0, 360, 0, 110)
hud.frame.Position = UDim2.new(0, 28, 0, 20)
hud.frame.Parent = gui
-- (05/11/2026) Jugando NO se enseña nada, como en el original: ni nombre,
-- ni porcentaje, ni gemas, ni milisegundos (el dueño: "exceso de
-- información"). Los textos se siguen escribiendo, pero no se ven; lo que
-- cuenta sale al final, en los resultados.
hud.frame.Visible = false

hud.levelName = UI.text(hud.frame, {
	size = 15, font = UI.font.bold, tone = "inkSoft", align = "Left",
	position = UDim2.new(0, 0, 0, 0), height = 22,
})
hud.progress = UI.text(hud.frame, {
	size = 48, font = UI.font.display, align = "Left",
	position = UDim2.new(0, 0, 0, 18), height = 56,
})
hud.progress.TextStrokeTransparency = 0.8

--[[
	Diamantes: una gema por cada diamante del nivel, en fila debajo del
	porcentaje, que se van llenando, y el conteo al lado. Cada nivel trae los
	que puso su autor, así que la fila se arma al cargar el nivel (ver
	gemRow). Con muchos, la fila se queda en GEM_ROW y manda el número.
]]
local GEM_ROW = 20
local function gemRow(parent, size)
	local row = { parent = parent, size = size, icons = {} }
	function row.set(n)
		for _, icon in ipairs(row.icons) do
			icon:Destroy()
		end
		row.icons = {}
		for i = 1, math.min(n, GEM_ROW) do
			row.icons[i] = UI.diamond(parent, size, i)
		end
	end
	function row.fill(i)
		local icon = row.icons[i]
		if icon then
			UI.setFilled(icon, true)
		end
	end
	return row
end

hud.diamond = Instance.new("Frame")
hud.diamond.Name = "Diamonds"
hud.diamond.BackgroundTransparency = 1
hud.diamond.Size = UDim2.new(0, 0, 0, 20)
hud.diamond.AutomaticSize = Enum.AutomaticSize.X
hud.diamond.Position = UDim2.new(0, 0, 0, 78)
hud.diamond.Visible = false
hud.diamond.Parent = hud.frame
UI.list(hud.diamond, 2, true)
hud.gemRow = gemRow(hud.diamond, 18)
function hud.setGems(n)
	hud.gemRow.set(n)
	-- El conteo va justo detrás de la fila, sea del largo que sea, y la
	-- lectura del ritmo detrás del conteo.
	local x = math.min(n, GEM_ROW) * 20 + 6
	hud.diamondLabel.Position = UDim2.new(0, x, 0, 78)
	hud.timing.Position = UDim2.new(0, n > 0 and x + 64 or 0, 0, 78)
end
hud.fillGem = function(i)
	hud.gemRow.fill(i)
end
hud.diamondLabel = UI.text(hud.frame, {
	size = 14, font = UI.font.bold, tone = "inkSoft", align = "Left",
	position = UDim2.new(0, 206, 0, 78), height = 20, width = UDim2.new(0, 60, 0, 20),
})

-- Textos en pantalla (tutorial y marcadores Text del editor): una
-- pastilla arriba al centro que entra con un rebote.
-- (05/11/2026) Texto fino sobre el mundo, sin pastilla: que acompañe, no tape.
hud.hint = hud.screens.label(gui, {
	name = "Hint", font = hud.screens.LIGHT, textSize = 26, size = UDim2.new(1, -40, 0, 40),
	pos = UDim2.new(0.5, 0, 0.2, 0), anchor = Vector2.new(0.5, 0.5), stroke = 0.55,
})
hud.hint.TextWrapped = true
hud.hint.Visible = false
hud.texts = {}
hud.hintShown = nil
function hud.showHint(t)
	local current = Stage.textAt(hud.texts, t)
	if current ~= hud.hintShown then
		hud.hintShown = current
		hud.hint.Visible = current ~= nil
		if current then
			hud.hint.Text = current.text
			hud.hint.TextTransparency = 1
			TweenService:Create(hud.hint, TweenInfo.new(0.45), { TextTransparency = 0 }):Play()
		end
	end
end

-- Coronas recogidas (World.CROWNS), debajo de los diamantes.
hud.crownLabel = UI.text(hud.frame, {
	size = 14, font = UI.font.bold, tone = "inkSoft", align = "Left",
	position = UDim2.new(0, 0, 0, 100), height = 20, width = UDim2.new(0, 200, 0, 20),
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

--[[
	Guia: el interruptor vive en Perfil, y se decide ANTES de empezar.

	Antes estaba en el HUD y se podia encender a medio nivel. Eso convertia
	la guia en un botin de emergencia: en cuanto un pasaje costaba, se
	encendia, y el nivel ya no era el mismo nivel. Ahora es una decision que
	se toma en el menu, como la dificultad: entras con guia o sin ella.
]]

-- Pausa: un boton redondo arriba a la derecha (y la tecla P).
-- (05/11/2026) Fino y de contorno, como todo lo que se ve jugando.
hud.pauseButton = hud.screens.button(gui, {
	name = "Pause", text = "II", textSize = 15, size = UDim2.fromOffset(42, 42), radius = 8,
	pos = UDim2.new(1, -18, 0, 18), anchor = Vector2.new(1, 0),
})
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
UI.fit(pauseUI.card, 900, 620, 0.6, 1)
UI.list(pauseUI.card, 10)
UI.text(pauseUI.card, { text = "Pausa", size = 30, font = UI.font.display, order = 1, height = 40 })
pauseUI.level = UI.text(pauseUI.card, { size = 14, font = UI.font.bold, tone = "inkSoft", order = 2, height = 20 })
pauseUI.musicLabel = UI.text(pauseUI.card, { text = "Música", size = 13, font = UI.font.bold, tone = "inkDim", align = "Left", order = 3, height = 18 })
-- pauseUI.music se crea al final, cuando ya existe la funcion que aplica el ajuste.
-- La guia solo dice como entraste: cambiarla a medio nivel seria otro nivel.
pauseUI.guide = UI.text(pauseUI.card, { text = "", size = 13, tone = "inkDim", order = 5, height = 34, wrap = true })
pauseUI.resume = UI.button(pauseUI.card, { name = "Resume", text = "Continuar", size = 19, tint = "mint", order = 6, height = 48 })
pauseUI.row = Instance.new("Frame")
pauseUI.row.BackgroundTransparency = 1
pauseUI.row.Size = UDim2.new(1, 0, 0, 42)
pauseUI.row.LayoutOrder = 7
pauseUI.row.Parent = pauseUI.card
UI.list(pauseUI.row, 10, true).HorizontalAlignment = Enum.HorizontalAlignment.Center
pauseUI.retry = UI.button(pauseUI.row, { name = "Retry", text = "Reintentar", size = 15, width = UDim2.new(0.5, -5, 1, 0), order = 1, tint = "peach" })
pauseUI.menu = UI.button(pauseUI.row, { name = "Menu", text = "Menú", size = 15, width = UDim2.new(0.5, -5, 1, 0), order = 2, tint = "cloud" })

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
-- (05/11/2026) Ya no es una tarjeta: el mundo oscurecido detrás, el nombre,
-- las coronas, el porcentaje con su barra, los diamantes y botones de
-- contorno, como en el original (PlayScreens.results arma los campos de
-- siempre: card, title, level, percent, setGems, fillGem, diamondsLabel,
-- best, retry, toEditor, continue, menu; y setCrowns, setBar).
hud.screens.results(gui, results)
-- El ultimo checkpoint pasado en esta corrida (una entrada de
-- s.checkpoints de Run: { t, kind, index, snap }).
results.checkpoint = nil
-- Al continuar: { snap, taps } (la foto del checkpoint y los toques de la
-- corrida que llego a el). nil si se empieza desde la salida.
results.resume = nil
results.crowns = 0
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
		return { done = true, best = 1, diamonds = 0, crowns = 0 }
	elseif typeof(raw) == "table" then
		return {
			done = raw.done == true,
			best = typeof(raw.best) == "number" and raw.best or 0,
			diamonds = typeof(raw.diamonds) == "number" and raw.diamonds or 0,
			crowns = typeof(raw.crowns) == "number" and raw.crowns or 0,
		}
	end
	return { done = false, best = 0, diamonds = 0, crowns = 0 }
end

-- El cliente adelanta lo que el servidor va a guardar, para que el inicio
-- lo muestre ya; si el servidor rechaza la corrida, la proxima carga del
-- menu (GetProgress) lo corrige solo.
local function recordRun(levelId, fraction, diamonds, finished, crowns)
	local entry = progressOf(levelId)
	entry.done = entry.done or finished
	entry.best = math.max(entry.best, fraction)
	entry.diamonds = math.max(entry.diamonds, diamonds)
	entry.crowns = math.max(entry.crowns, crowns or 0)
	progress[levelId] = entry
	return entry
end

-- Ajustes del jugador, guardados en el servidor junto al progreso.
-- guide: flechas en cada giro de la ruta. Viene encendida: la guia es
-- para aprender, y apagarla es la decision de quien ya no la necesita.
-- (18/11/2026) + gráficos de los Ajustes v5: sombras off/soft/sharp, resplandor, FPS
local settings = { guide = true, music = 0.8, dark = false, offset = 0, shadows = "soft", bloom = true, fps = false, calidad = "auto" }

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
	-- (14/11/2026, H4) "pista:<id>": los niveles de esa Pista, en su orden
	if string.sub(worldFilter, 1, 6) == "pista:" then
		local Pistas = require(Modules:WaitForChild("Pistas"))
		local p = Pistas.byId(string.sub(worldFilter, 7))
		local list = {}
		for _, id in ipairs(p and Pistas.levelsOf(p) or {}) do
			if table.find(levelOrder, id) then
				table.insert(list, id)
			end
		end
		return list
	end
	local list = {}
	for _, id in ipairs(levelOrder) do
		local lvl = Chart.getLevel(id)
		if (lvl.world or lvl.theme or Config.defaultTheme) == worldFilter then
			table.insert(list, id)
		end
	end
	return list
end

-- Mejor corrida por nivel, tal como la devuelve GetGhost. false = ya se
-- pregunto y no hay.
local bestRuns = {}

-- La pantalla de inicio (paneles, pestanas, maqueta, records, perfil) en una
-- tabla: son muchas piezas y el chunk principal solo admite 200 locales.
local home = {}

-- Las lineas y las notas (Skins); la pantalla para elegirlas y comprarlas
-- (SkinShop) se arma mas abajo, cuando hay gui.
home.Skins = require(Modules:WaitForChild("Skins"))
home.wallet = home.Skins.wallet(nil)
-- La linea que se lleva puesta. La cartera local manda (al elegir una se
-- usa al instante); el servidor la confirma por el atributo Skin.
function home.skin()
	return home.Skins.byId(home.wallet.equipped) or home.Skins.byId(home.Skins.DEFAULT)
end
-- Las tres partes que se llevan (linea, estela, cabeza): la cartera local
-- manda y el servidor confirma por atributos (Skin, Trail, Head).
for _, slot in pairs(home.Skins.SLOTS) do
	home.wallet[slot.field] = player:GetAttribute(slot.attribute) or home.wallet[slot.field]
	player:GetAttributeChangedSignal(slot.attribute):Connect(function()
		home.wallet[slot.field] = player:GetAttribute(slot.attribute) or home.wallet[slot.field]
	end)
end
function home.worn(kind)
	local slot = home.Skins.SLOTS[kind]
	return home.Skins.byId(home.wallet[slot.field]) or home.Skins.byId(slot.default)
end

--[[
	La estela, el adorno de la cabeza y tu avatar (si es tu diseño de
	linea) siguen a la punta (LineLook): se arman con la escena y se mueven
	cada frame.
]]
home.LineLook = require(script.Parent:WaitForChild("LineLook"))
function home.buildFx(lineTheme)
	home.clearFx()
	-- El personaje 3D (LineSkins), si llevas uno: ES la linea. Sus destellos
	-- (girar, chocar, ganar) salen de su color.
	local figure = home.worn("figure")
	home.figureTint = nil
	if figure and figure.figure then
		pcall(function()
			home.figureTint = require(Modules:WaitForChild("LineSkins")).lineStyle(figure.figure).color
		end)
	end
	home.look = home.LineLook.new(workspace, {
		line = home.skin(), trail = home.worn("trail"), head = home.worn("head"),
		figure = (figure and figure.figure) and figure or nil, figureScale = Config.figureScale,
		theme = lineTheme, lineHeight = Config.lineHeight, scale = Config.lineWidth / 2.8,
		runnerTemplate = home.LineLook.runnerTemplate(player.UserId),
	})
end
function home.clearFx()
	if home.look then
		home.look:destroy()
		home.look = nil
	end
end
function home.updateFx(pos, dir, air)
	if home.look then
		home.look:update(pos, dir, air)
	end
end

home.homeFrame = Instance.new("Frame")
home.homeFrame.Name = "Home"
home.homeFrame.BackgroundColor3 = Config.themes[Config.defaultTheme].fog
home.homeFrame.BorderSizePixel = 0
home.homeFrame.Size = UDim2.new(1, 0, 1, 0)
home.homeFrame.Visible = false
home.homeFrame.Parent = gui

-- Un degradado vertical suave para que el color liso no se vea plano-muerto.
home.homeShade = Instance.new("UIGradient")
home.homeShade.Rotation = 90
home.homeShade.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(210, 210, 210))
home.homeShade.Parent = home.homeFrame

--[[
	Vida de fondo: unos discos grandes, muy translucidos, apenas mas claros
	que el fondo, que derivan despacio detras de todo. Es lo que separa un
	fondo liso de una pantalla que respira; cuesta seis frames.
]]
home.backdrop = Instance.new("Frame")
home.backdrop.Name = "Backdrop"
home.backdrop.BackgroundTransparency = 1
home.backdrop.Size = UDim2.new(1, 0, 1, 0)
home.backdrop.ClipsDescendants = true
home.backdrop.Parent = home.homeFrame

home.driftRng = Random.new(7)
for i = 1, 6 do
	local disc = Instance.new("Frame")
	disc.Name = "Disc" .. i
	disc.BorderSizePixel = 0
	local size = home.driftRng:NextInteger(180, 420)
	disc.Size = UDim2.new(0, size, 0, size)
	disc.AnchorPoint = Vector2.new(0.5, 0.5)
	disc.Position = UDim2.new(home.driftRng:NextNumber(0, 1), 0, home.driftRng:NextNumber(0, 1), 0)
	disc.BackgroundTransparency = 0.8
	disc.Parent = home.backdrop
	UI.corner(disc, size / 2)
	-- (05/11/2026) Luces muy tenues, no manchas pastel: la pantalla de
	-- niveles es de cabana de noche (nada infantil).
	disc.BackgroundColor3 = Color3.fromRGB(255, 236, 200)
	disc.BackgroundTransparency = 0.955

	task.spawn(function()
		while disc.Parent do
			local goal = UDim2.new(home.driftRng:NextNumber(-0.1, 1.1), 0, home.driftRng:NextNumber(-0.1, 1.1), 0)
			local tween = TweenService:Create(disc, TweenInfo.new(home.driftRng:NextNumber(14, 24), Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Position = goal })
			tween:Play()
			tween.Completed:Wait()
		end
	end)
end

----------------------------------------------------------------------
-- Barra superior: quien eres y cuantos estan

home.topBar = Instance.new("Frame")
home.topBar.Name = "TopBar"
home.topBar.BackgroundTransparency = 1
home.topBar.Size = UDim2.new(1, -48, 0, 56)
home.topBar.Position = UDim2.new(0, 24, 0, 18)
home.topBar.Parent = home.homeFrame

home.avatar = Instance.new("ImageLabel")
home.avatar.Name = "Avatar"
home.avatar.BackgroundTransparency = 0.2
home.avatar.BorderSizePixel = 0
home.avatar.Size = UDim2.new(0, 48, 0, 48)
home.avatar.Position = UDim2.new(0, 0, 0, 4)
home.avatar.Parent = home.topBar
UI.corner(home.avatar, 24)
UI.stroke(home.avatar, nil, 2, 0.6)
UI.bind(home.avatar, function(p)
	home.avatar.BackgroundColor3 = p.panel
end)

home.nameLabel = UI.text(home.topBar, {
	text = player.DisplayName, size = 18, font = UI.font.display, align = "Left",
	width = UDim2.new(0, 260, 0, 26), position = UDim2.new(0, 60, 0, 6),
})
home.playersLabel = UI.text(home.topBar, {
	size = 13, font = UI.font.bold, tone = "inkSoft", align = "Left",
	width = UDim2.new(0, 260, 0, 18), position = UDim2.new(0, 60, 0, 32),
})

function home.refreshPlayersLabel()
	local count = #Players:GetPlayers()
	home.playersLabel.Text = count == 1 and "Solo tú en el servidor" or (count .. " jugando en este servidor")
end
home.refreshPlayersLabel()
Players.PlayerAdded:Connect(home.refreshPlayersLabel)
Players.PlayerRemoving:Connect(home.refreshPlayersLabel)

task.spawn(function()
	local ok, image = pcall(function()
		return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
	end)
	if ok and image then
		home.avatar.Image = image
	end
end)

----------------------------------------------------------------------
-- Escenario central: aqui vive el contenido de cada pestana

home.stage = Instance.new("Frame")
home.stage.Name = "Stage"
home.stage.BackgroundTransparency = 1
home.stage.Size = UDim2.new(1, 0, 1, -170)
home.stage.Position = UDim2.new(0, 0, 0, 84)
home.stage.Parent = home.homeFrame

home.tabs = {}

function home.tabPanel(name)
	local panel = Instance.new("Frame")
	panel.Name = name
	panel.BackgroundTransparency = 1
	panel.Size = UDim2.new(1, 0, 1, 0)
	panel.Visible = false
	panel.Parent = home.stage
	home.tabs[name] = panel
	return panel
end

----------------------------------------------------------------------
-- Pestana Niveles: la pantalla de niveles (LevelSelect.luau, 05/11/2026:
-- maqueta del nivel sobre su isla, ficha con nombre, frase, dificultad,
-- duracion, ritmo, tu marca, diamantes, coronas, record y creditos).
-- Aqui solo se le pasa lo que necesita saber del juego.

home.levelsTab = home.tabPanel("niveles")

-- Caras de quienes tienen records, por userId. Se piden una vez.
home.faces = {}
function home.faceFor(userId, image)
	if not userId then
		image.Visible = false
		return
	end
	if home.faces[userId] then
		image.Image = home.faces[userId]
		image.Visible = true
		return
	end
	image.Visible = false
	task.spawn(function()
		local ok, content = pcall(function()
			return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
		end)
		if ok and content then
			home.faces[userId] = content
			image.Image = content
			image.Visible = true
		end
	end)
end

-- La mejor corrida de cada nivel se pide una vez (bestRuns: nil = sin
-- pedir, false = nadie). ghostAsked evita pedirla dos veces a la vez.
home.ghostAsked = {}
home.levelSelect = require(script.Parent:WaitForChild("LevelSelect")).build(home.levelsTab, {
	UI = UI,
	levels = function()
		return shown()
	end,
	index = function()
		return selectedIndex
	end,
	setIndex = function(i)
		selectedIndex = i
	end,
	progressOf = progressOf,
	bestRun = function(id)
		local cached = bestRuns[id]
		if cached == nil and not home.ghostAsked[id] then
			home.ghostAsked[id] = true
			task.spawn(function()
				local ok, run = pcall(function()
					return getGhost:InvokeServer(id)
				end)
				home.ghostAsked[id] = nil
				bestRuns[id] = (ok and run) or false
				if shown()[selectedIndex] == id and home.homeFrame.Visible then
					home.levelSelect.refresh()
				end
			end)
		end
		return cached
	end,
	authorOf = function(id)
		return levelAuthors[id]
	end,
	worldLabel = function(worldId)
		for _, w in ipairs(Lobby.WORLDS) do
			if w.id == worldId then
				return w.label
			end
		end
		return nil
	end,
	onTheme = function(levelTheme)
		-- El fondo se tine con el nivel elegido (oscurecido: la ficha es de
		-- cabana de noche y tiene que leerse).
		-- (fase 9) Nogal de noche con un toque del mundo elegido.
		home.homeFrame.BackgroundColor3 = levelTheme.fog:Lerp(Color3.fromRGB(26, 18, 13), 0.86)
		UI.setTheme(levelTheme)
	end,
	isActive = function()
		return home.inMenu ~= nil and home.inMenu() and home.homeFrame.Visible and home.levelsTab.Visible
	end,
	onPlay = function()
		if home.onPlay then
			home.onPlay()
		end
	end,
	faceFor = function(userId, image)
		home.faceFor(userId, image)
	end,
	-- (14/11/2026, H4) el mapa de las Pistas
	pista = function()
		return (worldFilter and string.sub(worldFilter, 1, 6) == "pista:") and string.sub(worldFilter, 7) or nil
	end,
	setPista = function(id)
		worldFilter = id and ("pista:" .. id) or nil
		selectedIndex = 1
	end,
	pistaOpen = function(id)
		if home.Skins.isTester(player.UserId) then
			return true
		end
		return require(Modules:WaitForChild("Pistas")).open(progress, id)
	end,
	buyPista = function(id)
		local ok, result = pcall(function()
			return Remotes:WaitForChild("BuyPista"):InvokeServer(id)
		end)
		if ok and typeof(result) == "table" and result.ok then
			progress._pistas = result.pistas
			home.wallet.notas = result.notas
		end
		return ok and result or nil
	end,
	fastPass = function(kind)
		local fast = Config.fastPass or {}
		local productId = fast[kind] or 0
		if productId ~= 0 then
			pcall(function()
				game:GetService("MarketplaceService"):PromptProductPurchase(player, productId)
			end)
		end
	end,
})
home.playButton = home.levelSelect.playButton
home.lineButton = home.levelSelect.lineButton
home.guideButton = home.levelSelect.guideButton
home.diorama = home.levelSelect.diorama
function home.refreshStage()
	home.levelSelect.refresh()
end
function home.fitLevelsCanvas()
	home.levelSelect.fit()
end
function home.buildDiorama(levelId)
	home.levelSelect.buildDiorama(levelId)
end

----------------------------------------------------------------------
-- Pestana Comunidad: agregar por codigo, crear, y la lista de los tuyos

home.communityTab = home.tabPanel("comunidad")

home.menuFrame = Instance.new("ScrollingFrame")
home.menuFrame.Name = "MenuFrame"
home.menuFrame.AnchorPoint = Vector2.new(0.5, 0)
home.menuFrame.Position = UDim2.new(0.5, 0, 0, 0)
home.menuFrame.Size = UDim2.new(0, 420, 1, 0)
home.menuFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
home.menuFrame.CanvasSize = UDim2.new()
home.menuFrame.ScrollingDirection = Enum.ScrollingDirection.Y
home.menuFrame.ScrollBarThickness = 5
home.menuFrame.BackgroundTransparency = 0.06
home.menuFrame.BorderSizePixel = 0
home.menuFrame.Parent = home.communityTab
UI.corner(home.menuFrame, 18)
UI.stroke(home.menuFrame)
UI.pad(home.menuFrame, 22, 22)
UI.list(home.menuFrame, 8)
UI.bind(home.menuFrame, function(p)
	home.menuFrame.BackgroundColor3 = p.panel
	home.menuFrame.ScrollBarImageColor3 = p.accent
end)

----------------------------------------------------------------------
-- Pestana Records: la mejor corrida de cada nivel

home.recordsTab = home.tabPanel("records")

home.recordsList = Instance.new("ScrollingFrame")
home.recordsList.AnchorPoint = Vector2.new(0.5, 0)
home.recordsList.Position = UDim2.new(0.5, 0, 0, 0)
home.recordsList.Size = UDim2.new(0, 420, 1, 0)
home.recordsList.AutomaticCanvasSize = Enum.AutomaticSize.Y
home.recordsList.CanvasSize = UDim2.new()
home.recordsList.ScrollingDirection = Enum.ScrollingDirection.Y
home.recordsList.ScrollBarThickness = 5
home.recordsList.BackgroundTransparency = 0.06
UI.bind(home.recordsList, function(p)
	home.recordsList.BackgroundColor3 = p.panel
	home.recordsList.ScrollBarImageColor3 = p.accent
end)
home.recordsList.BorderSizePixel = 0
home.recordsList.Parent = home.recordsTab
UI.corner(home.recordsList, 18)
UI.stroke(home.recordsList)
UI.pad(home.recordsList, 22, 22)
UI.list(home.recordsList, 8)

function home.refreshRecords()
	for _, child in ipairs(home.recordsList:GetChildren()) do
		if child:IsA("TextLabel") or child:IsA("Frame") then
			child:Destroy()
		end
	end

	UI.text(home.recordsList, {
		text = "RÉCORDS", size = 26, font = UI.font.display, tone = "accent", order = 0, height = 34,
	})
	UI.text(home.recordsList, {
		text = "La corrida más precisa de cada nivel", size = 13, tone = "inkDim", order = 1, height = 20,
	})

	for i, levelId in ipairs(levelOrder) do
		local lvl = Chart.getLevel(levelId)
		local row = UI.panel(home.recordsList, {
			name = levelId, size = UDim2.new(1, 0, 0, 54), order = i + 1,
			tone = "panelSoft", transparency = 0, radius = 12,
			anchor = Vector2.new(0, 0), position = UDim2.new(),
		})
		local run = bestRuns[levelId]

		-- (fase 9, 13/11/2026) Cada fila es una ENTRADA DE CONCIERTO: el
		-- talón de latón con el número, la línea de puntos del corte, la cara
		-- de quien tiene el récord, el nivel y su precisión en latón.
		home.recordStub = home.recordStub or function(parent, n)
			local stub = Instance.new("Frame")
			stub.Name = "Stub"
			stub.BorderSizePixel = 0
			stub.BackgroundColor3 = Color3.fromRGB(217, 164, 65)
			stub.Size = UDim2.new(0, 48, 1, 0)
			stub.Parent = parent
			UI.corner(stub, 12)
			local g = Instance.new("UIGradient")
			g.Rotation = 90
			g.Color = ColorSequence.new(Color3.fromRGB(255, 226, 150), Color3.fromRGB(200, 146, 52))
			g.Parent = stub
			UI.text(stub, { text = string.format("%02d", n), size = 19, font = UI.font.display, color = Color3.fromRGB(48, 32, 12), width = UDim2.new(1, 0, 1, 0) })
			for d = 0, 5 do
				local dot = Instance.new("Frame")
				dot.Name = "Cut"
				dot.BorderSizePixel = 0
				dot.BackgroundColor3 = Color3.fromRGB(217, 164, 65)
				dot.BackgroundTransparency = 0.45
				dot.Size = UDim2.new(0, 2, 0, 4)
				dot.Position = UDim2.new(0, 55, 0, 5 + d * 8)
				dot.Parent = parent
			end
		end
		home.recordStub(row, i)

		local face = Instance.new("ImageLabel")
		face.BackgroundTransparency = 1
		face.Size = UDim2.new(0, 32, 0, 32)
		face.Position = UDim2.new(0, 66, 0.5, -16)
		face.Parent = row
		UI.corner(face, 16)
		UI.stroke(face, Color3.fromRGB(217, 164, 65), 1.5, 0.3)
		home.faceFor(run and run.userId, face)

		UI.text(row, {
			text = lvl.name, size = 16, font = UI.font.display, align = "Left",
			width = UDim2.new(0.42, -110, 1, 0), position = UDim2.new(0, 110, 0, 0),
		}).TextTruncate = Enum.TextTruncate.AtEnd
		local right = UI.text(row, {
			text = run and string.format('%s   <font color="#D9A441"><b>%.0f ms</b></font>', run.name, run.accuracy * 1000) or "Sin récord todavía",
			size = 14, tone = run and "inkSoft" or "inkDim", align = "Right", rich = true,
			width = UDim2.new(0.58, -18, 1, 0), position = UDim2.new(0.42, 0, 0, 0),
		})
		right.TextTruncate = Enum.TextTruncate.AtEnd

		if run == nil then
			task.spawn(function()
				local ok, fetched = pcall(function()
					return getGhost:InvokeServer(levelId)
				end)
				bestRuns[levelId] = (ok and fetched) or false
				if home.recordsTab.Visible then
					home.refreshRecords()
				end
			end)
		end
	end
end

----------------------------------------------------------------------
-- Pestana Perfil

home.profileTab = home.tabPanel("perfil")

-- La pestana del editor solo existe para las cuentas con permiso; se arma
-- al final, cuando ya existen loadLevel y compania.
home.editorTab = isEditor and home.tabPanel("editor") or nil
home.editorHome = nil

home.profileCard = UI.panel(home.profileTab, {
	size = UDim2.new(0, 420, 0, 0), position = UDim2.new(0.5, 0, 0, 0),
	anchor = Vector2.new(0.5, 0), padding = 26, paddingX = 26,
})
home.profileCard.AutomaticSize = Enum.AutomaticSize.Y
UI.list(home.profileCard, 10)

home.profileAvatar = home.avatar:Clone()
home.profileAvatar.Size = UDim2.new(0, 96, 0, 96)
home.profileAvatar.LayoutOrder = 0
home.profileAvatar:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, 48)
home.profileAvatar.Parent = home.profileCard
UI.text(home.profileCard, { text = player.DisplayName, size = 26, font = UI.font.display, order = 1, height = 34 })
UI.text(home.profileCard, { text = "@" .. player.Name, size = 13, tone = "inkDim", order = 2, height = 18 })
home.profileStats = UI.text(home.profileCard, { size = 15, tone = "inkSoft", order = 3, height = 24 })
-- Las cifras de toda tu vida en el juego (lo que lleva el servidor en
-- _stats), en dos columnas.
home.profileNumbers = Instance.new("Frame")
home.profileNumbers.Name = "Numbers"
home.profileNumbers.BackgroundTransparency = 1
home.profileNumbers.Size = UDim2.new(1, 0, 0, 0)
home.profileNumbers.AutomaticSize = Enum.AutomaticSize.Y
home.profileNumbers.LayoutOrder = 3
home.profileNumbers.Parent = home.profileCard
do
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(0.5, -4, 0, 46)
	grid.CellPadding = UDim2.new(0, 8, 0, 6)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = home.profileNumbers
end

-- El mismo interruptor de la guia que hay en el HUD, para que se descubra
-- desde el inicio. Se conecta al final, cuando toggleGuide ya existe.
home.profileGuideButton = UI.button(home.profileCard, {
	name = "GuideToggle", text = "", size = 15, order = 4, height = 44,
})
UI.text(home.profileCard, { text = "Música", size = 13, font = UI.font.bold, tone = "inkDim", align = "Left", order = 5, height = 18 })
-- Calibrar el retraso del dispositivo (Calibrate; se conecta al final).
home.profileCalibrateButton = UI.button(home.profileCard, {
	name = "CalibrateButton", text = "Calibrar ritmo", size = 15, order = 8, height = 44,
})
function home.refreshCalibrate()
	home.profileCalibrateButton.Text = string.format("Calibrar ritmo   ·   retraso %d ms", math.floor((settings.offset or 0) * 1000 + 0.5))
end
home.refreshCalibrate()
-- Modo oscuro: menus oscuros y el lobby de noche (se conecta al final).
home.profileDarkButton = UI.button(home.profileCard, {
	name = "DarkToggle", text = "", size = 15, order = 7, height = 44,
})
home.profileMusic = nil -- se crea al final, junto al de pausa

function home.refreshProfile()
	home.profileAvatar.Image = home.avatar.Image
	local done, total, gems = 0, #levelOrder, 0
	for _, levelId in ipairs(levelOrder) do
		local entry = progressOf(levelId)
		if entry.done then
			done += 1
		end
		gems += entry.diamonds
	end
	home.profileStats.Text = string.format("%d de %d niveles completados   ·   %d diamantes", done, total, gems)
	home.renderNumbers()
	-- Las cifras cambian en cada partida y el servidor es quien las lleva:
	-- se piden al dia y se repinta.
	task.spawn(function()
		local ok, result = pcall(function()
			return getProgress:InvokeServer()
		end)
		if ok and typeof(result) == "table" then
			progress = result
			home.renderNumbers()
		end
	end)
end

function home.renderNumbers()
	local Achievements = require(Modules:WaitForChild("Achievements"))
	local data = table.clone(progress)
	data._wallet = home.wallet
	local st = Achievements.stats(data, Config.currentLevel)
	local unlocked = 0
	for _, def in ipairs(Achievements.LIST) do
		if typeof(progress._achievements) == "table" and progress._achievements[def.id] == true then
			unlocked += 1
		end
	end
	local daily = typeof(progress._daily) == "table" and progress._daily or {}
	for _, child in ipairs(home.profileNumbers:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	for i, cell in ipairs({
		{ "🎮 Partidas", st.runs },
		{ "🏁 Completadas", st.finishes },
		{ "💥 Caídas", st.deaths },
		{ "👑 Coronas", st.crowns },
		{ "♪ Notas ganadas", st.notasEarned },
		{ "🏅 Logros", string.format("%d / %d", unlocked, #Achievements.LIST) },
		{ "🔥 Racha del cofre", typeof(daily.streak) == "number" and daily.streak or 0 },
		{ "⭐ Puntos de fama", Achievements.fame(st) },
	}) do
		local box = UI.panel(home.profileNumbers, {
			size = UDim2.new(1, 0, 1, 0), order = i, tone = "panelSoft", transparency = 0, radius = 10,
			anchor = Vector2.new(0, 0), position = UDim2.new(), padding = 4, paddingX = 10,
		})
		UI.text(box, { text = cell[1], size = 11, font = UI.font.bold, tone = "inkDim", align = "Left", height = 16 })
		local value = UI.text(box, { text = tostring(cell[2]), size = 18, font = UI.font.display, align = "Left", height = 22 })
		value.Position = UDim2.new(0, 0, 0, 16)
	end
end

----------------------------------------------------------------------
-- Barra de pestanas

home.navBar = UI.panel(home.homeFrame, {
	name = "Nav", size = UDim2.new(0, isEditor and 700 or 566, 0, 70),
	position = UDim2.new(0.5, 0, 1, -18), anchor = Vector2.new(0.5, 1),
	padding = 7, paddingX = 9, radius = 26,
})
UI.list(home.navBar, 8, true).HorizontalAlignment = Enum.HorizontalAlignment.Center
-- En un movil la barra entera se encoge para caber (ver UI.fit).
UI.fit(home.navBar, isEditor and 760 or 620, 600, 0.55, 1)
home.TAB_TINT = { niveles = "mint", comunidad = "sky", records = "butter", perfil = "peach", editor = "coral" }

home.navButtons = {}

function home.showTab(name)
	for tabName, panel in pairs(home.tabs) do
		local show = tabName == name
		if show and not panel.Visible then
			UI.enter(panel, 16)
		end
		panel.Visible = show
	end
	-- (fase 9) MenuArt enciende la tecla elegida de la consola en latón.
	if home.paintNav then
		home.paintNav(name)
	else
		for tabName, button in pairs(home.navButtons) do
			UI.retint(button, tabName == name and home.TAB_TINT[tabName] or "cloud")
		end
	end
	if name == "records" then
		home.refreshRecords()
	elseif name == "perfil" then
		home.refreshProfile()
	elseif name == "editor" and home.editorHome then
		home.editorHome.refresh()
	end
end

for i, tab in ipairs({
	{ id = "niveles", text = "Niveles", icon = "🎵" },
	{ id = "comunidad", text = "Comunidad", icon = "🌍" },
	{ id = "records", text = "Récords", icon = "📊" },
	{ id = "perfil", text = "Perfil", icon = "😊" },
	{ id = "editor", text = "Editor", icon = "🛠️", editorOnly = true },
}) do
	if tab.editorOnly and not isEditor then
		continue
	end
	home.navButtons[tab.id] = UI.tile(home.navBar, {
		name = tab.id, text = tab.text, icon = tab.icon, layout = "row", order = i,
		width = UDim2.new(0, 130, 1, 0), radius = 18, textSize = #tab.text > 7 and 15 or 17, iconSize = 18,
		tint = "cloud", shine = false,
		onClick = function()
			home.showTab(tab.id)
		end,
	})
end

----------------------------------------------------------------------
-- Alta de niveles en el inicio

function home.registerLevel(id, author)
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
local trailFolder, headPart, guideModel
-- El escenario con autoria del nivel (Stage.build), si lo tiene.
local stageData
-- Lo que se recoge, dibujado: los modelos y sus partes por indice.
local gems: { [string]: any } = {}
-- Sonidos de sistema: recoger, chocar, caer.
local sfx: { [string]: any } = {}
-- (18/11/2026) LOS CIELOS DE LA CÚPULA (DomoCielos, paquete de Grok): la
-- palanca de la plaza cambia el cielo para todos; aquí solo los enganches.
pcall(function()
	sfx.domo = require(script.Parent:WaitForChild("DomoCielosCliente"))
	sfx.domo.tema(function()
		return Lobby.themeFor(settings.dark)
	end)
	-- (18/11/2026) cada cielo trae su música: la lista de la plaza se
	-- apaga mientras suena la del cielo y vuelve con "El campamento".
	sfx.domo.alCambiarMusica = function(propia, fundido)
		if not lobbyTrack or not lobbyTrack.IsPlaying then
			return
		end
		local target = propia and 0 or Config.lobbyMusicVolume * settings.music
		TweenService:Create(lobbyTrack, TweenInfo.new(fundido or 1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Volume = target }):Play()
	end
end)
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
		lobbyTrack.Volume = (sfx.domo and sfx.domo.tieneMusica()) and 0 or Config.lobbyMusicVolume * settings.music
	end
	if sfx.domo then
		sfx.domo.volumen(Config.lobbyMusicVolume * settings.music)
	end
	if pauseUI.music then
		pauseUI.music:Set(settings.music)
	end
	if home.profileMusic then
		home.profileMusic:Set(settings.music)
	end
end

-- La musica de la plaza entra y sale en fundido; suena en el lobby y en
-- el menu, y se apaga al cargar un nivel.
function sfx.lobbyMusic(on)
	if sfx.domo then
		pcall(sfx.domo.lobby, on)
	end
	if not lobbyTrack then
		return
	end
	local target = on and (Config.lobbyMusicVolume * settings.music) or 0
	-- si el cielo de la cúpula trae su música, la lista de la plaza calla
	if on and sfx.domo and sfx.domo.tieneMusica() then
		target = 0
	end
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
local baseClock, baseMusic, clockStarted
local metroSound

--[[
	LA CORRIDA. Dónde está la línea y qué le pasa lo decide la simulación
	(Run): aquí solo se le pasa el segundo de la canción y los toques, y se
	dibuja lo que hizo. El servidor repite exactamente lo mismo con los mismos
	toques (ver ProgressService), así que lo que se ve es lo que se juzga.

	  play.world   el mundo del nivel (World.forRun)
	  play.s       la simulación (Run.new, o Run.restore al continuar)
	  play.taps    los segundos en que el jugador tocó; al continuar empieza
	               con los de la corrida que llegó al checkpoint
	  play.from    el segundo del checkpoint desde el que se continúa, o nil
	  play.length  lo que dura el nivel (para el porcentaje), o nil
	  play.drawn   cuántos puntos del trazo de la simulación ya se dibujaron
	  play.trail   el tramo de estela que crece: { part, start, dir, y }
	  play.flyer   el cubo que vuela (impulsos y caídas)
	  play.got     lo recogido que ya se celebró
	  play.checks  cuántos checkpoints ya se celebraron
	  play.ghostData / play.ghost   el fantasma: sus toques, y su simulación
	  play.beat    el último golpe que sonó en el metrónomo
]]
local play = { taps = {}, got = { diamonds = {}, crowns = {} }, drawn = 0, checks = 0 }
-- (06/11/2026) Los efectos de la partida: polvo al aterrizar, la luz de las
-- coronas a su sello, la plataforma de salida (ver LineFx). play.outro: la
-- línea que sigue por el túnel al ganar; play.platform: la plataforma.
play.fx = require(script.Parent:WaitForChild("LineFx"))

local function musicTime()
	if not clockStarted then
		return 0
	end
	-- Probar lento (editor): la cancion suena mas despacio y el reloj de
	-- la cancion avanza igual de despacio.
	return baseMusic + (os.clock() - baseClock) * (results.speed or 1)
end

----------------------------------------------------------------------
-- Construccion de la escena
----------------------------------------------------------------------

local function clearScene()
	home.clearFx()
	hud.texts = {}
	hud.showHint(-1)
	if trailFolder then trailFolder:Destroy() end
	if headPart then headPart:Destroy() end
	if play.ghost and play.ghost.part then play.ghost.part:Destroy() end
	if stageData then
		Stage.destroy(stageData)
		stageData = nil
	end
	if play.guia then
		pcall(play.guia.destruir, play.guia)
		play.guia = nil
	end
	if guideModel then guideModel:Destroy() end
	if gems.model then gems.model:Destroy() end
	if gems.crowns then gems.crowns:Destroy() end
	if gems.checks then gems.checks:Destroy() end
	if play.platform then
		play.platform.destroy()
		play.platform = nil
	end
	play.outro, play.airT = nil, nil
	trailFolder, headPart, guideModel = nil, nil, nil
	-- El tramo que crecía y el cubo volador vivían en trailFolder.
	play.trail, play.flyer, play.ghost = nil, nil, nil
	gems.model, gems.parts = nil, nil
	gems.crowns, gems.crownParts = nil, nil
	gems.checks, gems.checkParts = nil, nil
end

----------------------------------------------------------------------
-- Lo que se recoge: diamantes, coronas y cajas con corazón
----------------------------------------------------------------------

--[[
	Cada nivel trae lo que puso su autor (puede no tener ningún diamante, o
	cuarenta). Lo recogido lo decide la simulación; aquí solo se celebra.

	Lo recogido EN ESTA CORRIDA: al continuar desde un checkpoint, solo cuenta
	lo de después (lo de antes "se perdió al morir"), igual que en el juez.
]]
local function gotNow(list)
	local n = 0
	for _, t in pairs(list or {}) do
		if not play.from or t > play.from + 1e-6 then
			n += 1
		end
	end
	return n
end

local function refreshDiamondLabel()
	local total = play.world and #play.world.diamonds or 0
	local got = play.s and gotNow(play.s.got.diamonds) or 0
	hud.diamondLabel.Text = total > 0 and string.format("%d / %d", got, total) or ""
end

local function refreshCrownLabel()
	local total = play.world and #play.world.crowns or 0
	local got = play.s and gotNow(play.s.got.crowns) or 0
	hud.crownLabel.Text = total > 0 and string.format("coronas %d / %d", got, total) or ""
end

local function buildDiamonds()
	local world = play.world
	gems.model, gems.parts = PathBuilder.buildDiamonds(workspace, world.diamonds, theme, 0)
	gems.crowns, gems.crownParts = PathBuilder.buildCrowns(workspace, world.crowns, 0)
	gems.checks, gems.checkParts = PathBuilder.buildCheckpoints(workspace, world.hearts, 0)
	play.got = { diamonds = {}, crowns = {} }
	play.checks = 0
	hud.setGems(#world.diamonds)
	hud.diamond.Visible = #world.diamonds > 0
	refreshDiamondLabel()
	refreshCrownLabel()
end

-- Una caja con corazón ya pasada se queda con el color del nivel: se ve de
-- un vistazo hasta dónde se guardó.
local function markCheckpoint(i)
	local box = gems.checkParts and gems.checkParts[i]
	if not box then
		return
	end
	for _, piece in ipairs(box:GetChildren()) do
		if piece:IsA("BasePart") and piece.Name ~= "Box" then
			piece.Color = theme.corner
		end
	end
end

--[[
	Al continuar, lo que la corrida de antes ya había recogido no está (sin
	fiesta: ya se celebró entonces) y los checkpoints de antes ya pasaron.
]]
local function skipCollected()
	local s = play.s
	for i in pairs(s.got.diamonds) do
		play.got.diamonds[i] = true
		local part = gems.parts and gems.parts[i]
		if part then
			part:Destroy()
		end
	end
	for i in pairs(s.got.crowns) do
		play.got.crowns[i] = true
		local crown = gems.crownParts and gems.crownParts[i]
		if crown then
			-- (06/11/2026) su sello ya encendido (se tenía antes del checkpoint)
			play.fx.lightEmblem(stageData and stageData.model, crown:GetPivot().Position, PathBuilder.CROWN_COLOR, true)
			crown:Destroy()
		end
	end
	for _, c in ipairs(s.checkpoints) do
		if c.kind == "heart" then
			markCheckpoint(c.index)
		end
	end
	play.checks = #s.checkpoints
	results.checkpoint = s.checkpoints[#s.checkpoints]
end

-- Giran y flotan. Un solo bucle por frame, en el mismo paso que mueve la
-- línea.
local function animateDiamonds()
	if not gems.parts or not play.world then
		return
	end
	local now = os.clock()
	-- (06/11/2026) gemas talladas y coronas de verdad (Models): giran y flotan
	for i, part in ipairs(gems.parts) do
		if not play.got.diamonds[i] and part.Parent then
			local d = play.world.diamonds[i]
			local bob = math.sin(now * 2.2 + i) * 0.25
			part:PivotTo(CFrame.new(d.x, (d.y or PathBuilder.diamondHeight(0)) + bob, d.z) * CFrame.Angles(0, now * 1.6 + i, 0))
		end
	end
	for i, crown in ipairs(gems.crownParts or {}) do
		local c = play.world.crowns and play.world.crowns[i]
		if c and crown.Parent and not play.got.crowns[i] then
			local bob = math.sin(now * 1.8 + i) * 0.3
			crown:PivotTo(CFrame.new(c.x, (c.y or PathBuilder.diamondHeight(0)) + bob, c.z) * CFrame.Angles(0, now * 0.9 + i, 0))
		end
	end
end

local spawnBurst -- definido mas abajo, con la linea

--[[
	Lo que la simulación recogió desde el último frame: la gema estalla en
	partículas de su color, suena una nota (más aguda por cada diamante, para
	que la serie se oiga subir) y el contador del HUD rebota. Las coronas,
	con más fiesta. Las cajas con corazón se encienden y pasan a ser desde
	donde se puede continuar.
]]
local function syncPickups()
	local s = play.s
	for i in pairs(s.got.diamonds) do
		if not play.got.diamonds[i] then
			play.got.diamonds[i] = true
			local part = gems.parts and gems.parts[i]
			if part then
				spawnBurst(part:GetPivot().Position, theme.corner, 18)
				part:Destroy()
			end
			local count = gotNow(s.got.diamonds)
			if sfx.collect then
				sfx.collect.PlaybackSpeed = 1 + count * 0.06
				sfx.collect:Play()
			end
			hud.fillGem(count)
			refreshDiamondLabel()
			UI.pop(hud.diamondLabel, 1.4)
		end
	end
	for i in pairs(s.got.crowns) do
		if not play.got.crowns[i] then
			play.got.crowns[i] = true
			local crown = gems.crownParts and gems.crownParts[i]
			if crown then
				spawnBurst(crown:GetPivot().Position, PathBuilder.CROWN_COLOR, 26)
				-- (06/11/2026) como en el original: una luz va de la corona a
				-- su sello en el nivel y lo enciende
				play.fx.lightEmblem(stageData and stageData.model, crown:GetPivot().Position, PathBuilder.CROWN_COLOR)
				crown:Destroy()
			end
			if sfx.collect then
				sfx.collect.PlaybackSpeed = 0.8
				sfx.collect:Play()
			end
			refreshCrownLabel()
			UI.pop(hud.crownLabel, 1.5)
		end
	end
	for k = play.checks + 1, #s.checkpoints do
		local c = s.checkpoints[k]
		results.checkpoint = c
		if c.kind == "heart" then
			local box = gems.checkParts and gems.checkParts[c.index]
			if box then
				spawnBurst(box:GetPivot().Position, PathBuilder.HEART_COLOR, 16)
			end
			markCheckpoint(c.index)
		end
	end
	play.checks = #s.checkpoints
end

--[[
	LA GUÍA: flechas en el suelo donde gira la SOLUCIÓN del nivel (los toques
	con los que lo completó su autor al verificarlo). No se inventa nada: sin
	solución (un nivel sin verificar) no hay guía, porque no hay forma honesta
	de saber dónde se gira. Se decide antes de jugar (Perfil) y no se toca a
	media corrida.
]]
local function refreshGuide()
	if play.guia then
		pcall(play.guia.destruir, play.guia)
		play.guia = nil
	end
	if guideModel then
		guideModel:Destroy()
		guideModel = nil
	end
	if not (settings.guide and play.world and level and level.solution) then
		return
	end
	local world, lvl = play.world, level
	local function build()
		if play.world ~= world or level ~= lvl or not settings.guide or guideModel then
			return
		end
		--[[
			(18/11/2026) LA LÍNEA GUÍA NUEVA (paquete "linea-guia" del dueño,
			LineaGuia + LineaGuiaConfig): un trazo punteado de latón por la
			ruta de la solución y un recuadro de esquinas en los próximos
			giros, que se vuelve oro al acertar. Sustituye a las flechas
			(PathBuilder.buildArrows). Mismos datos: la solución del nivel.
		]]
		local okG, made = pcall(function()
			local LineaGuia = require(Modules:WaitForChild("LineaGuia"))
			local ruta = LineaGuia.rutaDesdeNivel(Run, play.world, level.solution, play.length)
			if not ruta then
				return nil
			end
			local g = LineaGuia.new(workspace, { tema = level.world or level.theme, nivel = currentLevelId, activa = true })
			g:construir(ruta, play.from or 0)
			return g
		end)
		if okG and made then
			play.guia = made
			guideModel = made.carpeta
			return
		end
		-- si algo fallara, las flechas de siempre
		local ok, s = pcall(Run.play, play.world, level.solution, (play.length or 600) + 5)
		if not ok then
			return
		end
		local points = {}
		for _, p in ipairs(s.path) do
			if p.kind == "turn" and p.source == "tap" then
				table.insert(points, p)
			end
		end
		guideModel = PathBuilder.buildArrows(workspace, points, theme)
	end
	--[[
		(13/11/2026) LA GUÍA CUESTA (Economy): en los niveles del juego se
		pide al servidor. Gratis en el de aprender y en tus 3 primeros intentos
		de cada nivel; luego un pase de 10 min por ♪10 (o tenerla siempre por
		♪150). Si no alcanza, esta partida va sin guía. Las pruebas del editor
		no pagan.
	]]
	local official = currentLevelId and table.find(levelOrder, currentLevelId) and not results.editorReturn
	if not (official and lobbyUI.economy) then
		build()
		return
	end
	local levelId = currentLevelId
	task.spawn(function()
		local ok, r = pcall(function()
			return Remotes:WaitForChild("UseGuide"):InvokeServer(levelId)
		end)
		if not (ok and typeof(r) == "table") then
			build()
			return
		end
		if r.ok then
			build()
			if r.how == "paid" then
				lobbyUI.hearts.flash(string.format("Guía: pase de 10 min en este nivel · ♪%d", r.price or 0))
			elseif r.how == "free" and r.freeLeft then
				lobbyUI.hearts.flash(r.freeLeft > 0 and string.format("Guía gratis · te quedan %d intentos así", r.freeLeft)
					or "Guía gratis (la última): luego ♪10 cada 10 min")
			end
		else
			lobbyUI.hearts.flash(string.format("Sin guía esta vez: cuesta ♪%d y te faltan notas", r.need or 10))
		end
	end)
end

local function refreshGuideButton()
	home.profileGuideButton.Text = settings.guide
		and "Guía de giros: activada   ·   tocar para apagar"
		or "Guía de giros: apagada   ·   tocar para activar"
	pauseUI.guide.Text = (settings.guide and "Guía de giros: activada" or "Guía de giros: apagada")
		.. "   ·   se cambia antes de empezar (botón Guía)"
	UI.setTileText(home.guideButton, settings.guide and "Guía: sí" or "Guía: no")
	UI.retint(home.guideButton, settings.guide and "mint" or "walnut")
	if hud.intro then
		hud.intro.setGuide(settings.guide)
	end
end

-- Modo oscuro: repinta los menus y, si se esta en el lobby, pone la noche.
function home.applyDark()
	UI.setDark(settings.dark)
	home.profileDarkButton.Text = settings.dark
		and "Modo oscuro: activado   ·   tocar para apagar"
		or "Modo oscuro: apagado   ·   tocar para activar"
	if state == "lobby" then
		Theme.apply(Lobby.themeFor(settings.dark))
		UI.setTheme(Lobby.themeFor(settings.dark))
		if sfx.domo then
			sfx.domo.reaplicar()
		end
	end
end

local function toggleGuide()
	settings.guide = not settings.guide
	refreshGuide()
	refreshGuideButton()
	if home.homeFrame.Visible and shown()[selectedIndex] then
		home.buildDiorama(shown()[selectedIndex])
	end
	setSettings:FireServer(settings)
end

----------------------------------------------------------------------
-- La línea
----------------------------------------------------------------------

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
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	-- La linea puesta (Skins): la Clasica es el color del mundo.
	home.segments = (home.segments or 0) + 1
	home.Skins.apply(p, home.skin(), theme, home.segments)
	-- Con un personaje 3D no hay linea: el tramo no se ve (LineLook).
	if home.look then
		home.look:styleSegment(p)
	end
	p.Parent = trailFolder
	return p
end

-- El centro de la línea, a la altura del suelo `y` en el que va apoyada.
local function headY(y)
	return (y or 0) + Config.lineHeight / 2 + Config.lineHover
end

--[[
	Un tramo nuevo que sale de `at` hacia `dir`, apoyado a la altura `y`.

	La geometría de la esquina: el tramo que TERMINA se queda con el cubo
	completo de la esquina (llega hasta la cara exterior), y el que EMPIEZA
	arranca justo detrás de esa cara. Dos cajas que se tocan, sin pieza de
	unión y sin solaparse. `first` (al salir o al aterrizar): no hay esquina
	detrás, el tramo arranca detrás de la cabeza.
]]
local function newTrail(at, dir, y, first)
	local half = Config.lineWidth / 2
	local p = linePart()
	p.Size = Vector3.new(Config.lineWidth, Config.lineHeight, Config.lineWidth)
	p.Position = Vector3.new(at.X, headY(y), at.Z)
	play.trail = { part = p, start = first and (at - dir * half) or (at + dir * half), dir = dir, y = y }
end

-- Estira el tramo que crece hasta la cabeza en `pos`. La cara frontal va
-- media anchura por delante: la cabeza es un cubo centrado, no una cara.
local function growTrail(pos)
	local tr = play.trail
	if not tr then
		return
	end
	local half = Config.lineWidth / 2
	local front = pos + tr.dir * half
	local len = math.max((front - tr.start):Dot(tr.dir), 0.05)
	local mid = tr.start + tr.dir * (len / 2)
	local w, h = Config.lineWidth, Config.lineHeight
	tr.part.Size = math.abs(tr.dir.X) > 0.5 and Vector3.new(len, h, w) or Vector3.new(w, h, len)
	tr.part.Position = Vector3.new(mid.X, headY(tr.y), mid.Z)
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

--[[
	EN EL AIRE (un impulso, o caer por un borde) se mueve SOLO EL CUBO: la
	estela se queda plantada donde despegó y, al aterrizar, vuelve a crecer
	desde ahí. Es lo del original, y es lo que deja leer un salto.
]]
local function flyer()
	if not play.flyer or not play.flyer.Parent then
		local p = linePart()
		p.Name = "Flyer"
		p.Size = Vector3.new(Config.lineWidth, Config.lineHeight, Config.lineWidth)
		play.flyer = p
	end
	return play.flyer
end

-- El color del estallido al girar: el acento del nivel, o el de la línea
-- puesta si tiene uno propio.
local function turnBurstColor()
	if home.figureTint then
		return home.figureTint
	end
	local skin = home.skin()
	return skin.id == home.Skins.DEFAULT and theme.corner or home.Skins.burstColor(skin, theme, home.segments)
end

--[[
	Dibuja lo que la simulación hizo desde el último frame. Cada punto nuevo
	de su trazo (ver Run, `path`) cierra o abre un tramo de estela: un giro
	cierra el tramo en la esquina y abre el siguiente; despegar lo cierra y
	suelta el cubo; aterrizar abre uno nuevo a la altura nueva. Después, el
	tramo que crece llega hasta la cabeza, o el cubo se pone donde vuela.
	Como el trazo es el de la simulación, la estela es exactamente el
	recorrido que se juzga.

	`s` puede ser otra simulación (la de antes del checkpoint al continuar).
]]
local function syncTrail(s, quiet)
	local path = s.path
	for k = play.drawn + 1, #path do
		local p = path[k]
		-- (12/11/2026) un desnivel pequeño no cambia la altura dibujada
		-- (Config.lineStepMin): la línea sigue a la que llevaba
		local y = p.y
		if play.trail and math.abs((y or 0) - play.trail.y) < Config.lineStepMin then
			y = play.trail.y
		end
		if p.kind == "turn" then
			growTrail(p.pos)
			newTrail(p.pos, p.dir, y, false)
			if not quiet then
				spawnBurst(Vector3.new(p.pos.X, headY(p.y), p.pos.Z), turnBurstColor(), Config.turnBurstCount)
				-- (18/11/2026) la guía nueva: el recuadro del giro se vuelve oro
				if play.guia and p.source == "tap" then
					pcall(play.guia.alGirar, play.guia, p)
				end
			end
		elseif p.kind == "step" and y ~= (play.trail and play.trail.y) then
			-- (11/11/2026) un escalón: la estela sigue a la altura nueva
			growTrail(p.pos)
			newTrail(p.pos, p.dir, y, false)
		elseif p.kind == "air" then
			growTrail(p.pos)
			play.trail = nil
			play.airT = p.t
		elseif p.kind == "land" then
			newTrail(p.pos, p.dir, p.y, true)
			if play.flyer then
				play.flyer.Transparency = 1
			end
			if not quiet then
				-- (06/11/2026) el polvo de la caída: más si fue un vuelo largo
				local long = play.airT ~= nil and p.t ~= nil and (p.t - play.airT) > 0.5
				play.fx.land(Vector3.new(p.pos.X, p.y or 0, p.pos.Z), theme.path or theme.ground, theme.trail, long)
				spawnBurst(Vector3.new(p.pos.X, headY(p.y), p.pos.Z), theme.trail, 6)
			end
			play.airT = nil
		end
	end
	play.drawn = #path
	if s.air then
		local cube = flyer()
		-- Con un personaje 3D o tu avatar no hay cubo: vuela el personaje.
		local hidden = (home.look ~= nil and home.look.figure ~= nil) or home.skin().avatar == true
		cube.Transparency = hidden and 1 or 0
		-- (11/11/2026) en el aire el cubo va DERECHO, sin girar. El 06/11 se le
		-- puso una vuelta hacia delante; el dueño: "el cubo cuando está en el
		-- aire o planea hace giros, arregla eso".
		cube.CFrame = CFrame.new(Vector3.new(s.pos.X, headY(s.y), s.pos.Z))
	else
		growTrail(s.pos)
	end
end

----------------------------------------------------------------------
-- Fantasma
----------------------------------------------------------------------

--[[
	EL FANTASMA es la mejor corrida guardada de este nivel (la más precisa al
	ritmo; ver ProgressService), y llega como sus toques. Aquí corre en su
	propia simulación, junto a la del jugador y con el mismo reloj: como la
	simulación es la misma, hace exactamente el recorrido que hizo, sin que
	nadie transmita posiciones, aunque se haya grabado hace meses.
]]
local function fetchGhost(levelId)
	task.spawn(function()
		local ok, run = pcall(function()
			return getGhost:InvokeServer(levelId)
		end)
		-- Si el jugador ya se fue a otro nivel mientras llegaba, se descarta.
		if not ok or typeof(run) ~= "table" or currentLevelId ~= levelId or not Run.validTaps(run.taps) then
			return
		end
		play.ghostData = { taps = run.taps, name = run.name }
	end)
end

local function ghostPart(name)
	local p = Instance.new("Part")
	p.Name = "Ghost"
	p.Anchored = true
	p.CanCollide = false
	p.Material = Enum.Material.Neon
	p.Color = Config.colors.ghost
	p.Transparency = Config.ghostTransparency
	p.Size = Vector3.new(Config.lineWidth, Config.lineHeight, Config.lineWidth)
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
	tag.Text = name or "fantasma"
	tag.Parent = billboard
	return p
end

local function updateGhost(t)
	local data = play.ghostData
	if not Config.showGhost or not data or not play.world then
		return
	end
	local g = play.ghost
	if not g then
		g = { s = Run.new(play.world), part = ghostPart(data.name) }
		play.ghost = g
	end
	Run.advance(g.s, t, data.taps)
	g.part.Position = Vector3.new(g.s.pos.X, headY(g.s.y), g.s.pos.Z)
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
	if results.v4close then
		results.v4close()
	end
end

--[[
	Lo preciso que fue la corrida AL RITMO: a cuánto del golpe de la canción
	cayeron, de media, los toques que giraron (ver Run.accuracy). Es el mismo
	número que mide el servidor para el fantasma y el logro de precisión.
]]
local function runAccuracy()
	if not play.s then
		return nil
	end
	return Run.accuracy(play.s.hits, level.bpm, level.firstBeatOffset)
end

--[[
	La tarjeta de resultados, animada: el porcentaje cuenta desde cero
	hasta el numero real, y los diamantes se encienden uno a uno detras.
	Cuenta lo que importa en el orden en que importa: cuanto recorriste,
	cuanto recogiste, y tu mejor marca para saber si valio la pena.
]]
local function showResults(finished, fraction, diamonds, reason)
	hud.showHint(-1)
	resultToken += 1
	local token = resultToken

	-- La marca anterior, para decir si esta corrida la supero. Probar
	-- lento (editor) no cuenta; continuar desde un checkpoint si.
	local counts = not results.speed
	local crowns = results.crowns or 0
	local total = play.world and #play.world.diamonds or 0
	local crownTotal = play.world and #play.world.crowns or 0
	local entry = progressOf(currentLevelId)
	local improved = counts and (fraction > entry.best or diamonds > entry.diamonds or crowns > entry.crowns)
	if counts then
		recordRun(currentLevelId, fraction, diamonds, finished, crowns)
	end
	local perfect = finished and total > 0 and diamonds >= total

	-- Arriba, en pequeño, cómo acabó; debajo, el nombre del nivel.
	results.title.TextColor3 = finished and Color3.fromRGB(232, 196, 120) or Color3.fromRGB(222, 216, 204)
	local how = perfect and "PERFECTO" or (finished and "NIVEL COMPLETADO" or "FIN DEL INTENTO")
	results.title.Text = reason and string.format("%s   ·   %s", how, string.upper(reason)) or how
	results.level.Text = level.name
	results.percent.Text = "0%"
	results.diamondsLabel.Text = ""
	results.best.Text = ""
	results.setGems(total)
	results.setCrowns(crowns, crownTotal)
	results.setBar(fraction)

	local percent = math.floor(fraction * 100 + 0.5)
	local accuracy = finished and runAccuracy()

	-- Reintentar y Menu siempre; Editor si se esta probando desde el
	-- editor; Continuar si se murio con un checkpoint atras.
	local testing = results.editorReturn ~= nil
	results.toEditor.Visible = testing
	local canContinue = not finished and results.checkpoint ~= nil
	results.continue.Visible = canContinue
	-- (13/11/2026) Continuar cuesta un corazón (gratis en el nivel de
	-- aprender): el botón lo dice antes de tocarlo.
	if canContinue and lobbyUI.economy then
		local left = player:GetAttribute("Hearts") or lobbyUI.economy.HEART_START
		results.continue.Text = lobbyUI.economy.isLearning(currentLevelId) and "Continuar (gratis)"
			or (left > 0 and string.format("Continuar (te quedan %d)", left) or "Continuar")
	end
	results.retry.Text = play.from and "Desde el inicio" or "Reintentar"
	-- Botones cuadrados de contorno, del mismo tamaño (los centra la fila).
	local w = UDim2.fromOffset(96, 84)
	results.retry.Size = w
	results.menu.Size = w
	results.toEditor.Size = w
	results.continue.Size = w

	-- (16/11/2026) RESULTADOS v4 (el diseño de Grok, ResultadosV4): con los
	-- datos de esta corrida. Probando desde el editor sigue la tarjeta de
	-- antes (tiene el botón "Editor").
	if not testing and results.v4 then
		local cp = results.checkpoint
		local cpFrac = cp and play.length and play.length > 0 and math.clamp((cp.t or 0) / play.length, 0, 1) or nil
		local learning = lobbyUI.economy and lobbyUI.economy.isLearning(currentLevelId)
		results.v4({
			nivel = level.name, pct = percent, coronas = crowns, diamantes = diamonds, total = total,
			ms = accuracy and math.floor(accuracy * 1000 + 0.5) or nil,
			notas = counts and home.Skins.reward(finished, fraction, diamonds, crowns) or 0,
			record = improved and (entry.best > 0 or entry.diamonds > 0) or false,
			bandera = canContinue and cpFrac and math.floor(cpFrac * 100) or nil,
			coste = learning and 0 or 1,
			corazones = learning and 1 or (player:GetAttribute("Hearts") or 0),
		})
		return
	end
	-- El mundo se oscurece despacio detrás.
	results.card.BackgroundTransparency = 1
	results.card.Visible = true
	TweenService:Create(results.card, TweenInfo.new(0.4), { BackgroundTransparency = 0.38 }):Play()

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
			results.fillGem(i)
			if sfx.collect then
				sfx.collect.PlaybackSpeed = 1 + i * 0.06
				sfx.collect:Play()
			end
			task.wait(0.07)
		end
		if token ~= resultToken then return end

		local pieces = {}
		if total > 0 then
			table.insert(pieces, diamonds >= total and "todos los diamantes"
				or string.format("%d de %d diamantes", diamonds, total))
		end
		if crownTotal > 0 then
			table.insert(pieces, string.format("%d de %d coronas", crowns, crownTotal))
		end
		if play.from then
			table.insert(pieces, "desde checkpoint")
		end
		results.diamondsLabel.Text = table.concat(pieces, "   ·   ")

		local parts = {}
		if accuracy then
			table.insert(parts, string.format("ritmo: %.0f ms del golpe", accuracy * 1000))
		end
		if improved and (entry.best > 0 or entry.diamonds > 0) then
			table.insert(parts, "¡nueva mejor marca!")
		elseif entry.done then
			table.insert(parts, total > 0 and string.format("tu mejor: completado  ·  %d diamantes", entry.diamonds)
				or "tu mejor: completado")
		elseif entry.best > 0 then
			table.insert(parts, string.format("tu mejor: %d%%", math.floor(entry.best * 100)))
		end
		-- Las notas que da la corrida (las cuenta el servidor; aqui se
		-- adelanta la misma cuenta para mostrarla).
		if counts then
			local earned = home.Skins.reward(finished, fraction, diamonds, crowns)
			if earned > 0 then
				table.insert(parts, string.format("+%d notas", earned))
			end
		end
		results.best.Text = table.concat(parts, "     ")
	end)
end

--[[
	El final de la corrida, como en el original. Al CHOCAR el tramo que iba
	creciendo se desprende, rebota hacia atrás y la cámara se sacude. Al
	CAER la línea ya está cayendo (la simulación la deja caer hasta que sale
	del nivel): el cubo se suelta del todo y se pierde abajo. Es el ÚNICO
	momento en que la línea toca la física de Roblox; el movimiento normal
	es el de la simulación y esto solo suelta un bloque que ya no importa.
]]
local function playDeathAnimation(crashed)
	local s = play.s
	if not s or not headPart then return end
	local dir, speed = s.dir, s.speed

	spawnBurst(headPart.Position, Config.colors.danger, Config.deathBurstCount)
	spawnBurst(headPart.Position, home.figureTint or home.Skins.lineColor(home.skin(), theme, home.segments), Config.deathBurstCount)
	-- El personaje 3D estalla en pedazos (LineLook).
	if home.look then
		home.look:die()
	end

	local falling = (play.flyer and play.flyer.Transparency < 1 and play.flyer) or (play.trail and play.trail.part)
	play.trail, play.flyer = nil, nil
	if not falling then
		return
	end
	falling.Color = Config.colors.danger
	falling.Anchored = false
	falling.CanCollide = false
	if crashed then
		shake = 1
		falling.AssemblyLinearVelocity = -dir * speed * 0.5 + Vector3.new(0, 9, 0)
		falling.AssemblyAngularVelocity = Vector3.new(dir.Z * 10, 3, -dir.X * 10)
		if sfx.crash then sfx.crash:Play() end
	else
		falling.AssemblyLinearVelocity = dir * speed * 0.6 + Vector3.new(0, s.vy, 0)
		falling.AssemblyAngularVelocity = Vector3.new(dir.Z * 6, 0, -dir.X * 6)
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

-- Hasta dónde se llegó: de lo que dura el nivel, o de lo que dura la
-- canción si el nivel no lo dice (uno sin verificar todavía).
local function fractionAt(t)
	local length = play.length
	if not length and sound.TimeLength > 0 then
		length = sound.TimeLength
	end
	if not length or length <= 0 then
		return 0
	end
	return math.clamp(t / length, 0, 1)
end

--[[
	La corrida se reporta igual termine como termine: los segundos de los
	toques son la prueba, y el servidor la repite entera (ver
	ProgressService). Al continuar van los toques de la corrida que llegó al
	checkpoint más los de esta, y el segundo del checkpoint. Probar lento
	(editor) no se reporta: no es una corrida de verdad.
]]
local function report(elapsed, finished)
	if results.speed then
		return
	end
	reportRun:FireServer(currentLevelId, elapsed, play.taps, finished, play.from)
end

--[[
	Morir en dos tiempos: primero se ve el final (dying) con el HUD todavia
	puesto, y despues de deathHoldSeconds entra la tarjeta.
]]
local function die(reason, crashed)
	if state ~= "playing" then return end
	state = "dying"
	hud.showHint(-1)
	local elapsed = play.s.t
	clockStarted = false
	fadeOutMusic()
	playDeathAnimation(crashed)

	-- Ni la caída ni el choque llegan al 100 %: eso es solo la meta.
	local fraction = math.min(fractionAt(elapsed), 0.99)
	local diamonds = gotNow(play.s.got.diamonds)
	results.crowns = gotNow(play.s.got.crowns)
	report(elapsed, false)

	local token = resultToken + 1
	resultToken = token
	task.delay(Config.deathHoldSeconds, function()
		if state ~= "dying" or token ~= resultToken then return end
		state = "dead"
		showResults(false, fraction, diamonds, reason)
	end)
end

--[[
	Ganar es tocar una marca de final. Gana el cliente, pero lo que queda
	guardado depende de que el servidor llegue a lo mismo repitiendo la
	corrida. La linea se queda quieta, estalla en su propio color y, tras un
	respiro, entra la tarjeta.
]]
local function win(elapsed)
	state = "won"
	clockStarted = false
	fadeOutMusic()
	--[[
		(06/11/2026) Como en el original, la línea NO se para en la meta:
		sigue recto por el túnel del final y se va (ver step, play.outro). La
		cámara la sigue un momento y la deja irse.
	]]
	local s = play.s
	if s then
		play.outro = { clock = os.clock(), pos = s.pos, dir = s.dir, speed = math.max(s.speed or 20, 20), y = s.y or 0, t = s.t }
	end

	if currentLevelId then
		-- La mejor corrida pudo cambiar: que el inicio la vuelva a pedir.
		bestRuns[currentLevelId] = nil
	end
	report(elapsed, true)

	local diamonds = gotNow(play.s.got.diamonds)
	results.crowns = gotNow(play.s.got.crowns)
	local token = resultToken + 1
	resultToken = token
	task.delay(Config.winHoldSeconds, function()
		if state ~= "won" or token ~= resultToken then return end
		-- Completar desde el inicio un nivel que se prueba desde el editor lo
		-- verifica en el servidor (ver EditorStore): ya puede ser oficial.
		local verified = results.editorReturn ~= nil and not play.from and not results.speed
		showResults(true, 1, diamonds, verified and "verificado" or nil)
	end)
end

--[[
	Deja lista la escena (el nivel, la línea en la salida, lo que se recoge)
	sin arrancar música ni reloj, para que la cuenta atrás muestre el nivel
	quieto antes de jugar.

	Al CONTINUAR (results.resume) la corrida sigue desde la foto exacta del
	checkpoint (Run.restore). Antes se repite la corrida que llegó hasta él,
	solo para dibujar su estela: así se ve el camino que ya se hizo, y es
	exactamente el que el servidor rehará con esos toques.
]]
local function buildScene()
	clearScene()

	trailFolder = Instance.new("Folder")
	trailFolder.Name = "Trail"
	trailFolder.Parent = workspace

	theme = Theme.get(level)
	Theme.apply(theme)

	-- (05/11/2026) El mundo del juez se arma una vez por nivel: con el
	-- terreno como suelo son miles de piezas (~1 s) y reintentar no puede
	-- dar un tirón. Run no lo cambia (solo guarda en él sus índices).
	if play.worldOf ~= level or play.worldScene ~= level.scene or play.worldId ~= currentLevelId then
		play.world = World.forRun(level, currentLevelId)
		play.worldOf, play.worldScene, play.worldId = level, level.scene, currentLevelId
	end
	play.length = World.lengthOf(level)
	stageData = Stage.build(workspace, level, currentLevelId)
	hud.texts = Stage.texts(level, currentLevelId)
	hud.showHint(-1)
	home.segments = 0
	play.drawn = 0
	play.beat = nil

	local resume = results.resume
	if resume then
		-- La estela de lo ya recorrido, repitiendo la corrida hasta el
		-- checkpoint (sin estallidos: eso ya pasó).
		local before = Run.new(play.world)
		newTrail(before.pos, before.dir, before.y, true)
		play.drawn = 1
		Run.advance(before, resume.snap.t, resume.taps)
		syncTrail(before, true)
		play.s = Run.restore(resume.snap)
		play.taps = table.clone(resume.taps)
		play.from = resume.snap.t
		-- La foto empieza su propio trazo en el checkpoint.
		play.drawn = #play.s.path
	else
		play.s = Run.new(play.world)
		play.taps = {}
		play.from = nil
		newTrail(play.s.pos, play.s.dir, play.s.y, true)
		play.drawn = #play.s.path
		-- Atajo de desarrollo: que el nivel se juegue solo con su solución.
		if Config.autoPlay and level.solution then
			play.taps = table.clone(level.solution)
		end
	end

	buildDiamonds()
	if resume then
		skipCollected()
	else
		results.checkpoint = nil
	end
	refreshGuide()

	local s = play.s
	headPart = Instance.new("Part")
	-- Invisible a proposito: el frente de la estela es la cabeza. Esto solo
	-- existe para que la camara y los efectos tengan un punto que seguir.
	headPart.Name = "Head"
	headPart.Anchored = true
	headPart.CanCollide = false
	headPart.Transparency = 1
	headPart.Size = Vector3.new(Config.headSize, Config.headSize, Config.headSize)
	headPart.Position = Vector3.new(s.pos.X, headY(s.y), s.pos.Z)
	headPart.Parent = workspace
	home.buildFx(theme)
	-- Lo que ya estaba dibujado (el primer tramo, el cubo) antes de armar al
	-- personaje: con uno puesto, tampoco se ve.
	if home.look and trailFolder then
		for _, p in ipairs(trailFolder:GetChildren()) do
			if p:IsA("BasePart") then
				home.look:styleSegment(p)
			end
		end
	end
	home.updateFx(headPart.Position, s.dir, s.air)

	-- La cámara ya mira a la salida: la cuenta atrás enseña lo que viene.
	local offset, lookAhead, fov = GameCamera.params(level, stageData, s.t)
	camera.FieldOfView = fov
	camera.CFrame = GameCamera.frame(headPart.Position, offset, lookAhead, 0, GameCamera.diagonal(s.dir, s.side))

	if Config.showGhost and not play.ghostData then
		fetchGhost(currentLevelId)
	end

	clockStarted = false
	hud.timing.Text = ""
	refreshDiamondLabel()
	refreshCrownLabel()
end

local function beginPlaying()
	state = "playing"
	setStatus("", "")
	hud.countdown.Text = ""
	hud.bar.Visible = false -- (05/11/2026) sin barra jugando
	hud.pauseButton.Visible = true
	hud.fill.Size = UDim2.new(0, 0, 1, 0)

	sound.Volume = sfx.musicVolume()
	-- Al continuar, la canción sigue desde el segundo del checkpoint.
	sound.TimePosition = play.s and play.s.t or 0
	sound.PlaybackSpeed = results.speed or 1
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
--
-- (05/11/2026) Como en el original: desde la entrada ("toca para jugar")
-- la canción empieza AL TOCAR, sin cuenta atrás (el escenario ya está
-- armado: no se vuelve a armar, que se notaría un tirón). La cuenta queda
-- solo para CONTINUAR desde un checkpoint, que empieza a media canción.
local function startRun()
	local fresh = state == "ready"
	if not fresh then
		buildScene()
	end
	if hud.intro then
		hud.intro.hide()
	end
	state = "countdown"
	setStatus("", "")
	hideResults()
	hud.statusLabel.TextColor3 = UI.color.ink
	hud.countdown.TextColor3 = theme.trail
	if not results.resume then
		beginPlaying()
		return
	end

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
	-- (18/11/2026) la pausa v5 (PausaV5), antes la v4 (ResultadosV4.pausa)
	if pauseUI.v4 then
		pauseUI.v4()
		return
	end
	pauseUI.dim.Visible = true
	UI.enter(pauseUI.card, 24)
end

function pauseUI.resumeGame()
	if state ~= "paused" then
		return
	end
	pauseUI.dim.Visible = false
	if results.v4close then
		results.v4close()
	end
	state = "resuming"
	hud.countdown.TextColor3 = theme.trail
	local function seguir()
		if state ~= "resuming" then return end
		hud.countdown.Text = ""
		state = "playing"
		sound.Volume = sfx.musicVolume()
		sound:Resume()
		baseMusic = sound.TimePosition
		baseClock = os.clock()
		clockStarted = true
	end
	-- (18/11/2026) la cuenta v5: aro de madera, arco rojo y 3-2-1 del rótulo
	if pauseUI.p5 then
		pauseUI.p5.cerrar()
		pauseUI.p5.cuenta(results.v4gui, 0.55, seguir)
		return
	end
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
	if results.v4close then
		results.v4close()
	end
	if pauseUI.p5 then
		pauseUI.p5.cerrar()
	end
	sound:Stop()
	state = "dead"
end

local function showMenu()
	clearScene()
	state = "menu"
	if hud.intro then
		hud.intro.close()
	end
	results.editorReturn = nil
	-- Lo que se juegue desde el menu arranca desde la salida, a velocidad
	-- normal.
	results.resume = nil
	results.speed = nil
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
	hud.crownLabel.Text = ""
	hud.diamond.Visible = false
	hud.bar.Visible = false
	shake = 0
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = GameCamera.frame(Vector3.zero, Config.cameraOffset, Config.cameraLookAhead)
	lobbyUI.frame.Visible = false

	-- Si se viene de jugar un nivel, el inicio queda parado en ese nivel.
	for i, id in ipairs(shown()) do
		if id == currentLevelId then
			selectedIndex = i
		end
	end

	home.homeFrame.Visible = true
	home.showTab("niveles")
	home.fitLevelsCanvas()
	home.refreshStage()
	UI.pop(home.diorama, 1.06)
end

local function hideMenu()
	home.homeFrame.Visible = false
	-- La pausa sale al empezar (beginPlaying); el HUD ya no se enseña.
	hud.pauseButton.Visible = false
	refreshGuideButton()
end

-- Solo cambia el SoundId del Sound persistente y precarga; no crea uno
-- nuevo por nivel, asi que cambiar de nivel no deja sonidos huerfanos.
local function loadLevel(id)
	if lobbyUI.owner then
		lobbyUI.owner.leaveLobby() -- (deja de volar al ir a jugar)
	end
	currentLevelId = id
	level = Chart.getLevel(id)

	-- El fantasma pertenece a un nivel: al cambiar hay que soltarlo, o se
	-- dibujaria el del nivel anterior hasta que llegue el nuevo.
	play.ghostData = nil
	-- Jugando, los amigos de la plaza no estan (ni sus nombres), ni la vida.
	if lobbyUI.npcs and lobbyUI.npcs.setActive then
		lobbyUI.npcs.setActive(false)
	end
	if lobbyUI.animalTasks then
		lobbyUI.animalTasks.stop()
	end
	if lobbyUI.life2 then
		lobbyUI.life2.setActive(false)
	end
	if lobbyUI.showcase then
		lobbyUI.showcase.setActive(false)
	end

	state = "loading"
	hideResults()
	hud.statusLabel.TextColor3 = UI.color.ink
	hud.levelName.Text = level.name
	results.resume = nil
	setStatus("", "")

	-- Jugando eres la linea: el avatar se va de la plaza.
	camera.CameraType = Enum.CameraType.Scriptable
	setPresence:FireServer("playing")
	sfx.lobbyMusic(false)

	-- (12/11/2026) un audioId con solo el número no sonaba: se le pone el prefijo
	sound.SoundId = string.match(level.audioId or "", "^%d+$") and "rbxassetid://" .. level.audioId or level.audioId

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
			setStatus("", "")
			if hud.intro then
				hud.intro.show()
			end
			hud.raisePlatform()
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
	text = "Explora el parque, o toca JUGAR", size = 16, font = UI.font.display,
	color = Color3.new(1, 1, 1), anchor = Vector2.new(0.5, 0), position = UDim2.new(0.5, 0, 0, 18),
	width = UDim2.new(0, 520, 0, 24),
})
lobbyUI.hint.TextStrokeTransparency = 0.55

--[[
	LA INTERFAZ DE LA PLAZA (rediseno 05/10/2026), pensada para cualquier
	pantalla: cada grupo se disena a tamano de PC y UI.fit lo encoge entero
	en un movil o una tableta.
	- Arriba a la izquierda, TU TARJETA: tu cara, tu nombre, tus notas (con
	  un "+" que lleva a la tienda premium) y cuantos hay en la plaza.
	- A la izquierda, en el centro, la REJILLA de pastillas pastel con
	  icono: Tienda, Premium, Logros, Récords, Comunidad, Perfil (y Editor).
	  En el movil no choca con el joystick (abajo) ni con el salto.
	- Abajo al centro, JUGAR, grande y latiendo, y al lado Bailar.
]]
lobbyUI.card = Instance.new("Frame")
lobbyUI.card.Name = "PlayerCard"
-- Nogal con filo de laton, como Ofertas (13/11/2026: era blanca y, desde
-- que la tinta de UI.pastel es crema, tu nombre no se leia).
lobbyUI.card.BackgroundColor3 = Color3.fromRGB(66, 42, 26)
lobbyUI.card.BackgroundTransparency = 0.04
lobbyUI.card.BorderSizePixel = 0
lobbyUI.card.Size = UDim2.new(0, 268, 0, 82)
lobbyUI.card.Position = UDim2.new(0, 16, 0, 62)
lobbyUI.card.Parent = lobbyUI.frame
UI.corner(lobbyUI.card, 41)
UI.stroke(lobbyUI.card, Color3.fromRGB(217, 164, 65), 2, 0)
-- UIScale encoge hacia el punto de anclaje: la tarjeta queda pegada a su
-- esquina en cualquier pantalla.
UI.fit(lobbyUI.card, 1280, 720, 0.6, 1)
do
	local g = Instance.new("UIGradient")
	g.Rotation = 90
	g.Color = ColorSequence.new(Color3.fromRGB(255, 236, 214), Color3.fromRGB(150, 130, 120))
	g.Parent = lobbyUI.card
end
lobbyUI.face = home.avatar:Clone()
lobbyUI.face.Size = UDim2.new(0, 58, 0, 58)
lobbyUI.face.Position = UDim2.new(0, 8, 0.5, 0)
lobbyUI.face.AnchorPoint = Vector2.new(0, 0.5)
lobbyUI.face:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, 29)
lobbyUI.face.BackgroundColor3 = UI.pastel.lilac.fill
lobbyUI.face.BackgroundTransparency = 0
lobbyUI.face.Parent = lobbyUI.card
home.avatar:GetPropertyChangedSignal("Image"):Connect(function()
	lobbyUI.face.Image = home.avatar.Image
end)
UI.text(lobbyUI.card, {
	text = player.DisplayName, size = 19, font = UI.font.display, align = "Left",
	color = Color3.fromRGB(246, 238, 222), position = UDim2.new(0, 76, 0, 5), width = UDim2.new(1, -86, 0, 24),
}).TextTruncate = Enum.TextTruncate.AtEnd
-- Tu titulo (Titles), pequeno y de su color, debajo del nombre.
lobbyUI.titleLabel = UI.text(lobbyUI.card, {
	text = "", size = 13, font = UI.font.display, align = "Left", color = Color3.fromRGB(255, 214, 120),
	position = UDim2.new(0, 77, 0, 27), width = UDim2.new(1, -90, 0, 15),
})
function lobbyUI.refreshTitle()
	local Titles = require(Modules:WaitForChild("Titles"))
	local title = Titles.byId(player:GetAttribute("Title") or "")
	lobbyUI.titleLabel.Text = title and title.text or "sin título · tienda Premium"
	lobbyUI.titleLabel.TextColor3 = title and (title.color or title.gradient[1]) or Color3.fromRGB(190, 170, 140)
end
lobbyUI.refreshTitle()
player:GetAttributeChangedSignal("Title"):Connect(lobbyUI.refreshTitle)
-- Tus notas, en una pastilla amarilla; el "+" abre la tienda premium.
lobbyUI.notasPill = Instance.new("Frame")
lobbyUI.notasPill.Name = "Notas"
lobbyUI.notasPill.BackgroundColor3 = UI.pastel.butter.fill
lobbyUI.notasPill.BorderSizePixel = 0
lobbyUI.notasPill.Size = UDim2.new(0, 112, 0, 28)
lobbyUI.notasPill.Position = UDim2.new(0, 74, 0, 46)
lobbyUI.notasPill.Parent = lobbyUI.card
UI.corner(lobbyUI.notasPill, 14)
UI.stroke(lobbyUI.notasPill, UI.pastel.butter.lip, 2, 0)
lobbyUI.notas = UI.text(lobbyUI.notasPill, {
	text = "♪ 0", size = 16, font = UI.font.display, align = "Left", color = UI.pastel.butter.ink,
	position = UDim2.new(0, 10, 0, 0), width = UDim2.new(1, -40, 1, 0),
})
lobbyUI.notasPlus = UI.tile(lobbyUI.notasPill, {
	name = "More", icon = "+", iconSize = 18, tint = "mint", radius = 11, shine = false,
	width = UDim2.new(0, 24, 0, 26), hoverScale = 1.15,
	onClick = function()
		if lobbyUI.openPremium then
			lobbyUI.openPremium("notas")
		end
	end,
})
lobbyUI.notasPlus.AnchorPoint = Vector2.new(1, 0.5)
lobbyUI.notasPlus.Position = UDim2.new(1, -1, 0.5, 0)
lobbyUI.players = UI.text(lobbyUI.card, {
	size = 12, font = UI.font.bold, align = "Left", color = Color3.fromRGB(214, 196, 168),
	position = UDim2.new(0, 192, 0, 48), width = UDim2.new(1, -198, 0, 24),
})
lobbyUI.players.TextWrapped = true
-- (13/11/2026) LOS CORAZONES (Economy): su pastilla en tu tarjeta, junto a
-- las notas (ocupa el sitio de "cuántos hay en la plaza", que ya dice el
-- menú). Tocarla abre el puesto de corazones (HeartsUI).
lobbyUI.economy = require(Modules:WaitForChild("Economy"))
lobbyUI.hearts = require(script.Parent:WaitForChild("HeartsUI"))
lobbyUI.hearts.setup({ UI = UI, gui = gui })
-- (18/11/2026) aviso al ganar un cubo (el servidor deja "CuboGanado")
player:GetAttributeChangedSignal("CuboGanado"):Connect(function()
	local raw = tostring(player:GetAttribute("CuboGanado") or "")
	local _, n, why = raw:match("^([^:]*):(%d+):(.*)$")
	if n then
		local texto = why:find("pista") and "¡Pista completa!" or "¡Nivel perfecto!"
		pcall(lobbyUI.hearts.flash, string.format("%s +%s cubo · tienes %d", texto, n, player:GetAttribute("Cubos") or 0))
	end
end)
lobbyUI.players.Visible = false
lobbyUI.heartsPill = lobbyUI.hearts.pill(lobbyUI.card, {
	position = UDim2.new(0, 192, 0, 46), size = UDim2.fromOffset(66, 28),
})

-- La rejilla de pastillas, a la izquierda.
lobbyUI.nav = Instance.new("Frame")
lobbyUI.nav.Name = "Nav"
lobbyUI.nav.BackgroundTransparency = 1
-- Va JUSTO DEBAJO de la tarjeta y mide lo que ocupan sus filas
-- (lobbyUI.layoutNav, al final de las pastillas): antes iba centrada en un
-- marco fijo de 4 filas y, con las 10 del dueño o en pantallas bajas
-- (movil apaisado), se salia por arriba y tapaba la tarjeta (13/11/2026).
lobbyUI.nav.Position = UDim2.new(0, 16, 0, 156)
lobbyUI.nav.Size = UDim2.new(0, 176, 0, 380)
lobbyUI.nav.Parent = lobbyUI.frame
do
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(0, 80, 0, 84)
	grid.CellPadding = UDim2.new(0, 12, 0, 10)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.VerticalAlignment = Enum.VerticalAlignment.Top
	grid.Parent = lobbyUI.nav
end
lobbyUI.navFit = UI.fit(lobbyUI.nav, 1280, 760, 0.6, 1)

-- JUGAR y Bailar, abajo al centro.
lobbyUI.bottom = Instance.new("Frame")
lobbyUI.bottom.Name = "Bottom"
lobbyUI.bottom.BackgroundTransparency = 1
lobbyUI.bottom.AnchorPoint = Vector2.new(0.5, 1)
lobbyUI.bottom.Position = UDim2.new(0.5, 0, 1, -18)
lobbyUI.bottom.Size = UDim2.new(0, 360, 0, 84)
lobbyUI.bottom.Parent = lobbyUI.frame
UI.list(lobbyUI.bottom, 14, true).HorizontalAlignment = Enum.HorizontalAlignment.Center
UI.fit(lobbyUI.bottom, 1280, 720, 0.6, 1)

-- Al entrar a la plaza las pastillas aparecen una tras otra con rebote.
function lobbyUI.popIn()
	local i = 0
	for _, group in ipairs({ lobbyUI.nav, lobbyUI.bottom }) do
		for _, tile in ipairs(group:GetChildren()) do
			if tile:IsA("GuiButton") then
				i += 1
				local scale = tile:FindFirstChildOfClass("UIScale")
				if scale then
					scale.Scale = 0
					task.delay(0.05 * i, function()
						TweenService:Create(scale, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
					end)
				end
			end
		end
	end
	UI.slideIn(lobbyUI.card, UDim2.new(0, -320, 0, 0), 0.45)
end

lobbyUI.toast = UI.panel(lobbyUI.frame, {
	name = "Toast", size = UDim2.new(0, 360, 0, 0), position = UDim2.new(0.5, 0, 0, 70),
	anchor = Vector2.new(0.5, 0), padding = 12, paddingX = 18, radius = 14, visible = false,
})
lobbyUI.toast.AutomaticSize = Enum.AutomaticSize.Y
lobbyUI.toastLabel = UI.text(lobbyUI.toast, { size = 14, font = UI.font.bold, height = 20, wrap = true })
lobbyUI.toastUntil = 0

-- El boton de volver a la plaza, en la barra superior del inicio.
lobbyUI.back = UI.tile(home.topBar, {
	name = "ToLobby", icon = "🏠", text = "Plaza", tint = "lilac", layout = "row",
	width = UDim2.new(0, 132, 0, 48), radius = 20, textSize = 18, iconSize = 18, shine = false,
})
lobbyUI.back.AnchorPoint = Vector2.new(1, 0)
lobbyUI.back.Position = UDim2.new(1, 0, 0, 8)

-- FASE 9 (13/11/2026): el menú principal en nogal y latón, con fondo vivo
-- (MenuArt: la línea en zigzag, chispas, ecualizador), placa, consola de
-- pestañas y el escenario medido entre la placa y la consola.
require(script.Parent:WaitForChild("MenuArt")).dress(home, { UI = UI, back = lobbyUI.back })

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
UI.fit(lobbyUI.music, 1100, 640, 0.6, 1)
UI.list(lobbyUI.music, 8)
UI.text(lobbyUI.music, { text = "MÚSICA", size = 24, font = UI.font.display, tone = "accent", order = 0, height = 30 })
UI.text(lobbyUI.music, { text = "Escucha un trozo de cada canción", size = 13, tone = "inkDim", order = 1, height = 18 })
lobbyUI.musicRows = {}
lobbyUI.previewing = nil

-- (12/11/2026) Las OFERTAS por tiempo, a la derecha (OffersUI + Offers).
pcall(function()
	lobbyUI.offers = require(script.Parent:WaitForChild("OffersUI")).start(lobbyUI.frame, {
		UI = UI,
		Skins = home.Skins,
		Offers = require(Modules:WaitForChild("Offers")),
		owns = function(skin)
			return home.Skins.owns(home.wallet, skin, nil, player.UserId)
		end,
		bought = function(result)
			if typeof(result.skins) == "table" then
				home.wallet.skins = result.skins
			end
			if typeof(result.notas) == "number" then
				home.wallet.notas = result.notas
			end
		end,
		toast = function(text)
			lobbyUI.lobbyToast(text)
		end,
		avoid = { lobbyUI.music },
		bpm = Lobby.BEAT_BPM,
		-- (15/11/2026, ofertas v2) el "+" del saldo, el ticket del regalo
		-- diario (el cofre diario de verdad) y el tema para las fotos 3D
		openPremium = function(tab)
			if lobbyUI.openPremium then
				lobbyUI.openPremium(tab)
			end
		end,
		openChest = function()
			lobbyUI.openChest()
		end,
		theme = function()
			return UI.lastTheme or Lobby.theme
		end,
	})
end)

--[[
	PRUEBA TU CANCIÓN (06/10/2026): en el escenario, cualquiera pega el
	numero de un audio de Roblox y lo escucha entero (con su barra y su
	tiempo), para probar canciones antes de usarlas en el editor. Suena
	solo para quien lo pone. Si el audio no es publico (o no existe), lo
	dice.
]]
lobbyUI.tryBox = UI.textBox(lobbyUI.music, {
	name = "SongId", placeholder = "Pega el ID de tu canción", order = 2, height = 40, size = 15,
})
lobbyUI.tryRow = Instance.new("Frame")
lobbyUI.tryRow.BackgroundTransparency = 1
lobbyUI.tryRow.Size = UDim2.new(1, 0, 0, 44)
lobbyUI.tryRow.LayoutOrder = 3
lobbyUI.tryRow.Parent = lobbyUI.music
UI.list(lobbyUI.tryRow, 8, true)
lobbyUI.tryStatus = UI.text(lobbyUI.music, { text = "", size = 13, font = UI.font.bold, tone = "inkSoft", order = 5, height = 18 })
lobbyUI.tryBar = Instance.new("Frame")
lobbyUI.tryBar.Size = UDim2.new(1, 0, 0, 8)
lobbyUI.tryBar.LayoutOrder = 4
lobbyUI.tryBar.BackgroundColor3 = UI.pastel.cloud.lip
lobbyUI.tryBar.Visible = false
lobbyUI.tryBar.Parent = lobbyUI.music
UI.corner(lobbyUI.tryBar, 4)
lobbyUI.tryFill = Instance.new("Frame")
lobbyUI.tryFill.Size = UDim2.new(0, 0, 1, 0)
lobbyUI.tryFill.BackgroundColor3 = UI.pastel.mint.lip
lobbyUI.tryFill.Parent = lobbyUI.tryBar
UI.corner(lobbyUI.tryFill, 4)
function lobbyUI.tryClock(s)
	s = math.max(0, math.floor(s))
	return string.format("%d:%02d", s // 60, s % 60)
end
function lobbyUI.trySong()
	local digits = (lobbyUI.tryBox.Text or ""):match("(%d%d%d%d+)")
	if not digits then
		lobbyUI.tryStatus.Text = "Escribe solo el número del audio (ej. 1839128813)"
		return
	end
	lobbyUI.stopPreview()
	lobbyUI.previewing = "custom"
	sfx.lobbyMusic(false)
	sound.SoundId = "rbxassetid://" .. digits
	sound.Volume = sfx.musicVolume()
	sound.PlaybackSpeed = 1
	sound.TimePosition = 0
	sound:Play()
	lobbyUI.tryStatus.Text = "Cargando…"
	lobbyUI.tryBar.Visible = true
	task.spawn(function()
		local t0 = os.clock()
		while lobbyUI.previewing == "custom" and not sound.IsLoaded and os.clock() - t0 < 8 do
			task.wait(0.1)
		end
		if lobbyUI.previewing ~= "custom" then
			return
		end
		if not sound.IsLoaded or sound.TimeLength <= 0 then
			lobbyUI.tryStatus.Text = "No se pudo cargar: ¿el audio es público?"
			lobbyUI.stopPreview()
			return
		end
		while lobbyUI.previewing == "custom" and sound.IsPlaying do
			local len = sound.TimeLength
			lobbyUI.tryFill.Size = UDim2.new(math.clamp(sound.TimePosition / len, 0, 1), 0, 1, 0)
			lobbyUI.tryStatus.Text = string.format("♪ Sonando   %s / %s", lobbyUI.tryClock(sound.TimePosition), lobbyUI.tryClock(len))
			task.wait(0.2)
		end
		if lobbyUI.previewing == "custom" then
			lobbyUI.stopPreview()
			lobbyUI.tryStatus.Text = "Terminó. ¿Otra?"
		end
	end)
end
UI.tile(lobbyUI.tryRow, {
	name = "TryPlay", icon = "▶", text = "Escuchar", tint = "mint", layout = "row", order = 1,
	width = UDim2.new(0.5, -4, 1, 0), radius = 16, textSize = 17, iconSize = 16, shine = false,
	onClick = lobbyUI.trySong,
})
UI.tile(lobbyUI.tryRow, {
	name = "TryStop", icon = "■", text = "Parar", tint = "coral", layout = "row", order = 2,
	width = UDim2.new(0.5, -4, 1, 0), radius = 16, textSize = 17, iconSize = 14, shine = false,
	onClick = function()
		if lobbyUI.previewing == "custom" then
			lobbyUI.stopPreview()
			lobbyUI.tryStatus.Text = "Parada"
		end
	end,
})
lobbyUI.tryBox.FocusLost:Connect(function(enter)
	if enter then
		lobbyUI.trySong()
	end
end)
UI.text(lobbyUI.music, { text = "Canciones del juego", size = 13, font = UI.font.bold, tone = "inkDim", order = 6, height = 22 })

function lobbyUI.stopPreview()
	if lobbyUI.previewing then
		sound:Stop()
		lobbyUI.previewing = nil
		sfx.lobbyMusic(true)
		if lobbyUI.tryBar then
			lobbyUI.tryBar.Visible = false
		end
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
	sound.SoundId = string.match(lvl.audioId or "", "^%d+$") and "rbxassetid://" .. lvl.audioId or lvl.audioId
	sound.Volume = sfx.musicVolume()
	-- Un trozo del medio, que es donde la cancion ya arranco.
	sound.PlaybackSpeed = 1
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
		home.faceFor(run and run.userId, faceImage)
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
	-- El de cada sala de mundo: solo los niveles de su mundo.
	for _, group in ipairs(lobbyUI.model:GetChildren()) do
		local worldId = group:GetAttribute("World")
		local board = worldId and group:FindFirstChild("Board")
		if board then
			local levels = {}
			for _, id in ipairs(levelOrder) do
				local lvl = Chart.getLevel(id)
				if (lvl.world or lvl.theme or Config.defaultTheme) == worldId then
					table.insert(levels, id)
				end
			end
			lobbyUI.writeBoard(board, Enum.NormalId.Front, "RÉCORDS", levels, 40)
		end
		if worldId then
			lobbyUI.pedestalSigns(group)
			-- (18/11/2026) con StreamingEnabled la placa puede llegar después:
			-- la del monolito "EMPIEZA AQUÍ" se quedaba en blanco.
			lobbyUI.signWatch = lobbyUI.signWatch or {}
			if not lobbyUI.signWatch[group] then
				lobbyUI.signWatch[group] = group.ChildAdded:Connect(function(child)
					if child.Name == "PedestalTop" then
						task.defer(lobbyUI.pedestalSigns, group)
					end
				end)
			end
		end
	end
end

--[[
	El letrero de cada pedestal: el nombre del nivel y tu marca (completado,
	porcentaje o nada), sobre la maqueta. Se rehace con cada cambio de
	progreso; uno sin nivel dice "pronto".
]]
function lobbyUI.pedestalSigns(group)
	for _, top in ipairs(group:GetChildren()) do
		if top.Name == "PedestalTop" then
			local levelId = top:GetAttribute("LevelId")
			local billboard = top:FindFirstChild("PedestalSign")
			if not billboard and top:GetAttribute("Plaque") then
				-- (12/11/2026) la placa de latón del monolito de la fogata: el
				-- nombre y la marca, grabados en la piedra (no un globo)
				billboard = Instance.new("SurfaceGui")
				billboard.Name = "PedestalSign"
				billboard.Face = Enum.NormalId.Front
				billboard.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
				billboard.PixelsPerStud = 50
				billboard.LightInfluence = 0.4
				billboard.MaxDistance = 150
				billboard.Parent = top
				local plate = Instance.new("Frame")
				plate.Name = "Plate"
				plate.BackgroundTransparency = 1
				plate.Size = UDim2.fromScale(1, 1)
				plate.Parent = billboard
				for _, spec in ipairs({ { "Title", 0.06, 0.52, UI.font.display, Color3.fromRGB(44, 30, 14) }, { "Mark", 0.6, 0.32, UI.font.bold, Color3.fromRGB(74, 46, 28) } }) do
					local l = Instance.new("TextLabel")
					l.Name = spec[1]
					l.BackgroundTransparency = 1
					l.Position = UDim2.fromScale(0.05, spec[2])
					l.Size = UDim2.fromScale(0.9, spec[3])
					l.Font = spec[4]
					l.TextScaled = true
					l.TextColor3 = spec[5]
					l.Parent = plate
				end
			end
			if not billboard then
				billboard = Instance.new("BillboardGui")
				billboard.Name = "PedestalSign"
				billboard.Size = UDim2.new(0, 128, 0, 44)
				billboard.StudsOffset = Vector3.new(0, 5.5, 0)
				billboard.MaxDistance = 90
				billboard.Parent = top
				local plate = Instance.new("Frame")
				plate.Name = "Plate"
				plate.BackgroundColor3 = Color3.fromRGB(34, 58, 72)
				plate.BackgroundTransparency = 0.06
				plate.Size = UDim2.new(1, 0, 1, 0)
				plate.Parent = billboard
				UI.corner(plate, 12)
				local stroke = Instance.new("UIStroke")
				stroke.Color = Color3.fromRGB(110, 232, 255)
				stroke.Thickness = 2.5
				stroke.Parent = plate
				UI.text(plate, { text = "", size = 15, font = UI.font.display, color = Color3.fromRGB(255, 255, 255), height = 20, position = UDim2.new(0, 0, 0, 4) }).Name = "Title"
				UI.text(plate, { text = "", size = 11, font = UI.font.bold, color = Color3.fromRGB(255, 200, 70), height = 16, position = UDim2.new(0, 0, 0, 24) }).Name = "Mark"
			end
			local plate = billboard.Plate
			local ok, lvl = pcall(Chart.getLevel, levelId)
			if levelId and ok then
				local entry = progressOf(levelId)
				plate.Title.Text = lvl.name
				plate.Mark.Text = entry.done and string.format("completado · %d/10", entry.diamonds)
					or (entry.best > 0 and string.format("%d%%", math.floor(entry.best * 100)) or "nuevo")
			else
				plate.Title.Text = "Pronto"
				plate.Mark.Text = "nivel nuevo en camino"
			end
		end
	end
end

function lobbyUI.refreshLobbyPlayers()
	local count = #Players:GetPlayers()
	local notas = player:GetAttribute("Notas") or home.wallet.notas or 0
	lobbyUI.players.Text = count == 1 and "solo tú aquí" or (count .. " en la plaza")
	lobbyUI.notas.Text = "♪ " .. tostring(notas)
end
player:GetAttributeChangedSignal("Notas"):Connect(function()
	lobbyUI.refreshLobbyPlayers()
end)

-- Un cambio de pantalla detras del telon: baja del color dado, se hace
-- el cambio, y vuelve a subir. Para que ninguna transicion sea un corte.
function lobbyUI.withCurtain(color, fn)
	hud.curtain.BackgroundColor3 = color
	fade(0, 0.22).Completed:Wait()
	fn()
	fade(1, 0.45)
end

-- Entrar (o volver) a la plaza. worldId dice de que portal se vuelve.
--[[
	(13/11/2026) EL CAMPAMENTO HERIDO (CampRestore, Story.campStage, LORE.md
	§6): el lobby se ve como lo dejó el Silencio y se cura con cada canal
	recuperado. Si desde la última vez recuperaste alguno, se cura delante
	de ti (después del prólogo, nunca durante).
]]
function lobbyUI.campUpdate()
	if not lobbyUI.model or state ~= "lobby" then
		return
	end
	local Story = require(Modules:WaitForChild("Story"))
	if not lobbyUI.camp then
		lobbyUI.camp = require(script.Parent:WaitForChild("CampRestore")).start(lobbyUI.model)
	end
	local story = typeof(progress._story) == "table" and progress._story or {}
	local stage = Story.campStage(progress)
	-- (14/11/2026) el Campamento late con la música; más cuanto más curado
	if not lobbyUI.pulse then
		lobbyUI.pulse = require(script.Parent:WaitForChild("LobbyPulse")).start(lobbyUI.model)
	end
	lobbyUI.pulse.setLife(stage)
	local seen = math.clamp(tonumber(story.camp) or 0, 0, stage)
	lobbyUI.campCalls = (lobbyUI.campCalls or 0) + 1
	if stage > seen and story.prologue == true and not lobbyUI.campBusy then
		lobbyUI.campBusy = true
		lobbyUI.camp.set(seen)
		task.spawn(function()
			-- que se vea: después de la carga y del letrero de bienvenida
			local waited = 0
			while player:GetAttribute("LoadingDone") ~= true and waited < 900 do
				waited += task.wait(0.5)
			end
			task.wait(lobbyUI.campCalls <= 1 and 8 or 2.5)
			if state ~= "lobby" then
				lobbyUI.campBusy = false
				return
			end
			-- solo cuenta como visto cuando de verdad se cura delante de ti
			story.camp = stage
			progress._story = story
			Remotes:WaitForChild("CampSeen"):FireServer(stage)
			lobbyUI.camp.celebrate(seen, stage, { toast = lobbyUI.lobbyToast, sound = sfx.reward, steps = Story.CAMP_STEPS })
			lobbyUI.campBusy = false
		end)
	elseif not lobbyUI.campBusy then
		lobbyUI.camp.set(stage)
	end
end

local function enterLobby(worldId)
	clearScene()
	-- Los amigos vuelven a pasear (se quitaron al ir a jugar), y la vida.
	if lobbyUI.npcs and lobbyUI.npcs.setActive then
		lobbyUI.npcs.setActive(true)
	end
	if lobbyUI.life2 then
		lobbyUI.life2.setActive(true)
	end
	hideResults()
	setStatus("", "")
	home.homeFrame.Visible = false
	hud.pauseButton.Visible = false
	pauseUI.dim.Visible = false
	sfx.lobbyMusic(true)
	hud.progress.Text = ""
	hud.levelName.Text = ""
	hud.timing.Text = ""
	hud.diamondLabel.Text = ""
	hud.crownLabel.Text = ""
	hud.diamond.Visible = false
	hud.bar.Visible = false
	hud.countdown.Text = ""
	state = "lobby"
	lobbyUI.previewing = nil
	lobbyUI.music.Visible = false
	-- Al volver a la plaza (por ejemplo, cerrando con Esc el menu que abrio
	-- un circulo), el circulo donde sigues de pie NO se vuelve a abrir: hay
	-- que salir de el primero. Antes se reabria sin parar (07/10/2026).
	lobbyUI.triggerLock = nil
	lobbyUI.holdTriggers = true

	Theme.apply(Lobby.themeFor(settings.dark))
	UI.setTheme(Lobby.themeFor(settings.dark))
	if sfx.domo then
		sfx.domo.reaplicar()
	end
	lobbyUI.frame.Visible = true
	lobbyUI.refreshLobbyPlayers()
	lobbyUI.popIn()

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
		-- (13/11/2026) el Campamento herido que se cura
		local okCamp, whyCamp = pcall(lobbyUI.campUpdate)
		if not okCamp then
			warn("CampRestore: " .. tostring(whyCamp))
		end
		-- (12/11/2026) los faroles de la racha del cofre
		if lobbyUI.model then
			task.spawn(function()
				local okDaily, info = pcall(function()
					return Remotes:WaitForChild("GetDaily"):InvokeServer()
				end)
				if okDaily and typeof(info) == "table" then
					pcall(lobbyUI.chestStreak, info.streak, info.chestReady)
				end
			end)
		end
		-- Los amigos que pasean por el parque (LobbyNPCs): una sola vez.
		-- (15/11/2026: quitados por el dueño, Config.friendNPCs)
		if lobbyUI.model and not lobbyUI.npcs and Config.friendNPCs then
			lobbyUI.npcs = require(script.Parent:WaitForChild("LobbyNPCs")).start()
		end
		-- La vida del parque (cesped que se mece, hojas, viento, animales).
		if lobbyUI.model and not lobbyUI.life2 then
			lobbyUI.life2 = require(script.Parent:WaitForChild("LobbyLife")).start(lobbyUI.model)
			-- Las puertas de las zonas (se abren al acercarte).
			pcall(function()
				lobbyUI.gates = require(script.Parent:WaitForChild("LobbyGates")).start()
			end)
			-- Los eventos con animales (robar un pollito, la miel de la osa...)
			-- y lo que se puede hacer con cada uno (el menu de Interactuar).
			if lobbyUI.life2.fauna then
				local okEvents, why = pcall(function()
					local animalCtx = {
						fauna = lobbyUI.life2.fauna, UI = UI, gui = gui, toast = lobbyUI.lobbyToast,
						celebrate = function(info)
							require(script.Parent:WaitForChild("LobbyGames")).celebrate({
								gui = gui, sounds = { reward = sfx.reward, fanfare = sfx.fanfare },
							}, info)
						end,
					}
					animalCtx.events = require(script.Parent:WaitForChild("AnimalEventsClient")).start(animalCtx)
					lobbyUI.animalTasks = require(script.Parent:WaitForChild("AnimalTasksClient")).start(animalCtx)
				end)
				if not okEvents then
					warn("AnimalEventsClient: " .. tostring(why))
				end
			end
		end
		-- La galeria del Taller: las maquetas de tus ultimos niveles (se
		-- refresca al volver a la plaza, como mucho cada 30 s).
		-- La tienda del lobby: personajes en las vitrinas, el destacado del
		-- día y la pasarela de líneas (ShopShowcase, 03/11/2026).
		if not lobbyUI.shopShowcase then
			local okShop, why = pcall(function()
				lobbyUI.shopShowcase = require(script.Parent:WaitForChild("ShopShowcase")).start({
					openShop = function(id)
						if state == "lobby" and not home.shop.isOpen() then
							lobbyUI.openShop(id)
						end
					end,
					owns = function(skin)
						return home.Skins.owns(home.wallet, skin, nil, player.UserId)
					end,
					wallet = function()
						return home.wallet
					end,
				})
			end)
			if not okShop then
				warn("ShopShowcase: " .. tostring(why))
			end
		end
		if not lobbyUI.showcase then
			lobbyUI.showcase = require(script.Parent:WaitForChild("WorkshopShowcase")).start()
		else
			lobbyUI.showcase.setActive(true)
			lobbyUI.showcase.refresh()
		end
		-- El Profe Noob de la Academia del Editor: una sola vez.
		if lobbyUI.model and not lobbyUI.tutorStarted then
			lobbyUI.tutorStarted = true
			task.spawn(function()
				lobbyUI.tutor = require(script.Parent:WaitForChild("EditorTutor")).start({
					gui = gui,
					canEdit = isEditor,
					setHud = function(on)
						lobbyUI.frame.Visible = on and state == "lobby"
					end,
					freeze = function(on)
						local character = player.Character
						local humanoid = character and character:FindFirstChildOfClass("Humanoid")
						if humanoid then
							humanoid.WalkSpeed = on and 0 or 20
						end
					end,
					inLobby = function()
						return state == "lobby"
					end,
					celebrate = function(info)
						require(script.Parent:WaitForChild("LobbyGames")).celebrate({
							gui = gui, sounds = { reward = sfx.reward, fanfare = sfx.fanfare },
						}, info)
					end,
				})
			end)
		end
		-- Los minijuegos (la Torre del Ritmo...): una sola vez.
		if lobbyUI.model and not lobbyUI.games then
			lobbyUI.games = require(script.Parent:WaitForChild("LobbyGames")).start({
				gui = gui,
				toast = lobbyUI.lobbyToast,
				sounds = { reward = sfx.reward, fanfare = sfx.fanfare, splash = sfx.splash, reel = sfx.reel },
				-- (19/11/2026) el Tambor del Compás juzga con el retraso calibrado
				offset = function()
					return settings.offset or 0
				end,
			})
		end
		-- El club de juegos de mesa: el tablero en pantalla al sentarse.
		if not lobbyUI.boardUI then
			lobbyUI.boardUI = true
			task.spawn(function()
				lobbyUI.boardUI = require(script.Parent:WaitForChild("BoardGamesUI")).start({
					UI = UI, gui = gui, toast = lobbyUI.lobbyToast,
					celebrate = function(info)
						require(script.Parent:WaitForChild("LobbyGames")).celebrate({
							gui = gui, sounds = { reward = sfx.reward, fanfare = sfx.fanfare },
						}, info)
					end,
				}) or true
			end)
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

-- Pisar el circulo de un pedestal (o cruzar a un mundo): la seleccion de
-- niveles de ese mundo, parada en ese nivel si se dice cual.
local function openWorld(worldId, levelId)
	lobbyUI.stopPreview()
	-- Si estaba pescando (o en un minijuego), se deja.
	if lobbyUI.games then
		lobbyUI.games.fishing.stop()
		if lobbyUI.games.tambor then
			lobbyUI.games.tambor.stop()
		end
		if lobbyUI.games.comba then
			lobbyUI.games.comba.stop()
		end
		if lobbyUI.games.duelo then
			lobbyUI.games.duelo.stop()
		end
	end
	worldFilter = worldId
	selectedIndex = 1
	local list = shown()
	for i, id in ipairs(list) do
		if id == levelId then
			selectedIndex = i
		end
	end
	if #list == 0 then
		local label = "Este mundo"
		for _, w in ipairs(Lobby.WORLDS) do
			if w.id == worldId then
				label = w.label
			end
		end
		lobbyUI.lobbyToast(label .. ": ¡pronto llegan sus niveles!")
		return
	end
	-- El avatar se queda quieto detras del menu.
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.WalkSpeed = 0
	end
	currentLevelId = nil
	lobbyUI.withCurtain(Lobby.themeFor(settings.dark).fog, showMenu)
end

-- Las pestanas que no son de un mundo (comunidad, records, perfil) se
-- abren sin filtro.
local function openHome(tab)
	lobbyUI.stopPreview()
	if lobbyUI.games then
		lobbyUI.games.fishing.stop()
		if lobbyUI.games.tambor then
			lobbyUI.games.tambor.stop()
		end
		if lobbyUI.games.comba then
			lobbyUI.games.comba.stop()
		end
		if lobbyUI.games.duelo then
			lobbyUI.games.duelo.stop()
		end
	end
	worldFilter = nil
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.WalkSpeed = 0
	end
	lobbyUI.withCurtain(Lobby.themeFor(settings.dark).fog, function()
		showMenu()
		home.showTab(tab)
	end)
end

-- La tienda de lineas, desde el mostrador o desde la barra. El avatar se
-- queda quieto mientras esta abierta.
-- `select`: el diseño que la tienda enseña al abrir (las vitrinas del lobby).
function lobbyUI.openShop(select)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.WalkSpeed = 0
	end
	home.shop.onClose = function()
		if humanoid and humanoid.Parent and state == "lobby" then
			humanoid.WalkSpeed = 20
		end
	end
	home.shop.open("shop", { select = select })
end
-- La tienda Premium, desde su pastilla, el "+" de las notas o la tienda
-- normal (Titulos). El avatar se queda quieto mientras esta abierta.
function lobbyUI.openPremium(tab)
	if (state ~= "lobby" and state ~= "menu") or not home.premium or home.premium.isOpen() then
		return
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid and state == "lobby" then
		humanoid.WalkSpeed = 0
	end
	home.premium.onClose = function()
		if humanoid and humanoid.Parent and state == "lobby" then
			humanoid.WalkSpeed = 20
		end
	end
	home.premium.open(tab)
end
UI.tile(lobbyUI.nav, {
	name = "Shop", icon = "🛍️", text = "Tienda", tint = "pink", order = 1,
	onClick = function()
		if state == "lobby" and not home.shop.isOpen() then
			lobbyUI.openShop()
		end
	end,
})
lobbyUI.premiumTile = UI.tile(lobbyUI.nav, {
	name = "Premium", icon = "💎", text = "Premium", tint = "butter", order = 2,
	onClick = function()
		if state == "lobby" and lobbyUI.openPremium then
			lobbyUI.openPremium()
		end
	end,
})
-- (18/11/2026) LOS LOGROS, en su propia pantalla (LogrosV5, la sala de
-- trofeos): antes era la tienda en modo "logros" ("se ve realmente mal").
function home.listaLogros()
	local Achievements = require(Modules:WaitForChild("Achievements"))
	local data = table.clone(progress)
	data._wallet = home.wallet
	local st = Achievements.stats(data, Config.currentLevel)
	local done = typeof(progress._achievements) == "table" and progress._achievements or {}
	local list = {}
	for _, def in ipairs(Achievements.LIST) do
		local cur, goal = Achievements.progress(def, st)
		table.insert(list, { def = def, done = done[def.id] == true, cur = cur, goal = goal })
	end
	return list
end
UI.tile(lobbyUI.nav, {
	name = "Achievements", icon = "🏆", text = "Logros", tint = "lilac", order = 3,
	onClick = function()
		if state == "lobby" and not home.shop.isOpen() then
			local LogrosV5 = require(script.Parent:WaitForChild("LogrosV5"))
			LogrosV5.abrir({ lista = home.listaLogros })
		end
	end,
})
for i, tab in ipairs({
	{ id = "records", icon = "📊", text = "Récords", tint = "sky" },
	{ id = "comunidad", icon = "🌍", text = "Comunidad", tint = "mint" },
	{ id = "perfil", icon = "😊", text = "Perfil", tint = "peach" },
	{ id = "editor", icon = "🛠️", text = "Editor", tint = "coral", editorOnly = true },
}) do
	if tab.editorOnly and not isEditor then
		continue
	end
	UI.tile(lobbyUI.nav, {
		name = tab.id, icon = tab.icon, text = tab.text, tint = tab.tint, order = 3 + i,
		textSize = #tab.text > 7 and 12 or 14,
		onClick = function()
			if state == "lobby" then
				openHome(tab.id)
			end
		end,
	})
end
-- REVISAR (solo el dueño): los niveles que envian los jugadores (ReviewPanel).
if require(Modules:WaitForChild("EditorAccess")).canMarkOfficial(Players.LocalPlayer.UserId) then
	UI.tile(lobbyUI.nav, {
		name = "Review", icon = "📋", text = "Revisar", tint = "sky", order = 9, textSize = 13,
		onClick = function()
			if state ~= "lobby" then
				return
			end
			lobbyUI.review = lobbyUI.review or require(script.Parent:WaitForChild("ReviewPanel")).build(gui, {
				UI = UI, LevelData = LevelData,
				play = function(id, lvl)
					if home.playEditorLevel then
						home.playEditorLevel(id, lvl)
					end
				end,
			})
			if not lobbyUI.review.isOpen() then
				lobbyUI.review.open()
			end
		end,
	})
end

--[[
	(06/11/2026) LAS HERRAMIENTAS DEL DUEÑO (solo él las ve; el servidor
	comprueba que es él: OwnerService).
	  MAPEAR: mapea los giros de un nivel nuevo con una canción en un camino
	  plano sin fin y lo guarda para que Claude haga el resto (MapTool).
	  DUEÑO: volar y correr por la plaza, y sacar jugadores (OwnerPanel).
]]
if require(Modules:WaitForChild("EditorAccess")).isOwner(Players.LocalPlayer.UserId) then
	UI.tile(lobbyUI.nav, {
		name = "Mapear", icon = "🎵", text = "Mapear", tint = "lilac", order = 10, textSize = 13,
		onClick = function()
			if state ~= "lobby" then
				return
			end
			lobbyUI.mapper = lobbyUI.mapper or require(script.Parent:WaitForChild("MapTool")).build({
				Run = Run, GameCamera = GameCamera, Config = Config, Remotes = Remotes,
				offset = function()
					return settings.offset or 0
				end,
				onEnter = function()
					state = "mapper"
					lobbyUI.frame.Visible = false
					sfx.lobbyMusic(false)
					local char = player.Character
					local root = char and char:FindFirstChild("HumanoidRootPart")
					if root then
						root.Anchored = true
					end
				end,
				onExit = function()
					local char = player.Character
					local root = char and char:FindFirstChild("HumanoidRootPart")
					if root then
						root.Anchored = false
					end
					enterLobby(nil)
				end,
			})
			if lobbyUI.owner then
				lobbyUI.owner.leaveLobby()
			end
			lobbyUI.mapper.open()
		end,
	})
	UI.tile(lobbyUI.nav, {
		name = "Owner", icon = "🛠", text = "Dueño", tint = "peach", order = 11, textSize = 13,
		onClick = function()
			if state ~= "lobby" then
				return
			end
			lobbyUI.owner = lobbyUI.owner or require(script.Parent:WaitForChild("OwnerPanel")).build({ Remotes = Remotes })
			lobbyUI.owner.toggle()
		end,
	})
end

-- La rejilla, debajo de la tarjeta: alto = sus filas; si no cabe hasta el
-- borde de abajo, encoge (nunca mas grande que su UI.fit).
function lobbyUI.layoutNav()
	local n = 0
	for _, c in lobbyUI.nav:GetChildren() do
		if c:IsA("GuiObject") and c.Visible then
			n += 1
		end
	end
	local rows = math.max(1, math.ceil(n / 2))
	local h = rows * 84 + (rows - 1) * 10
	lobbyUI.nav.Size = UDim2.new(0, 176, 0, h)
	local cardFit = lobbyUI.card:FindFirstChild("Fit")
	local cardScale = cardFit and cardFit.Scale or 1
	local top = lobbyUI.card.Position.Y.Offset + 82 * cardScale + 10
	lobbyUI.nav.Position = UDim2.new(0, 16, 0, top)
	local frameH = lobbyUI.frame.AbsoluteSize.Y
	if frameH < 1 then
		return
	end
	-- lo que hay desde la tarjeta hasta el borde de abajo (con margen)
	local avail = frameH - (lobbyUI.card.AbsolutePosition.Y - lobbyUI.frame.AbsolutePosition.Y)
		- 82 * cardScale - 10 - 16
	local base = math.clamp(math.min(workspace.CurrentCamera.ViewportSize.X / 1280, workspace.CurrentCamera.ViewportSize.Y / 760), 0.45, 1)
	local s = math.clamp(math.min(base, avail / h), 0.4, 1)
	lobbyUI.navFit:SetAttribute("Base", s)
	lobbyUI.navFit.Scale = s
end
task.defer(lobbyUI.layoutNav)
lobbyUI.nav.ChildAdded:Connect(function()
	task.defer(lobbyUI.layoutNav)
end)
lobbyUI.frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	task.defer(lobbyUI.layoutNav)
end)

-- JUGAR, siempre a mano: no hace falta caminar hasta una sala.
lobbyUI.play = UI.tile(lobbyUI.bottom, {
	name = "Play", icon = "▶", text = "JUGAR", tint = "mint", layout = "row", order = 1,
	width = UDim2.new(0, 230, 0, 78), radius = 26, textSize = 32, iconSize = 30, pulse = true, hoverScale = 1.05,
	onClick = function()
		if state == "lobby" then
			openHome("niveles")
		end
	end,
})

-- (El boton de Bailar se quito el 06/10/2026: Roblox ya trae sus emotes.)

-- (15/11/2026) El HUD del lobby con el paquete ui-juego (MenuArt.dressLobby).
require(script.Parent:WaitForChild("MenuArt")).dressLobby(lobbyUI, UI)
-- (15/11/2026) Y encima, el HUD v3 del dueño (HudV3): usa lo de arriba por dentro.
pcall(function()
	require(script.Parent:WaitForChild("HudV3")).start(lobbyUI, { UI = UI })
end)
--[[
	(21/11/2026) El dueño: "ese botón de ajustes debe ir arriba, en una
	esquina bien ubicado, no entrar hasta el perfil". La rueda de los Ajustes
	v5 (madera y latón, como los discos de cerrar y atrás), arriba a la
	derecha de la plaza; abre los Ajustes en Gráficos (la calidad).
]]
pcall(function()
	local I = require(Modules:WaitForChild("KitV4"):WaitForChild("IdsV5"))
	local b = Instance.new("ImageButton")
	b.Name = "Boton_Ajustes"
	b.BackgroundTransparency = 1
	b.AutoButtonColor = false
	b.Image = I.p_disco_ajustes_normal
	b.ScaleType = Enum.ScaleType.Fit
	b.AnchorPoint = Vector2.new(1, 0)
	b.Position = UDim2.new(1, -14, 0, 14)
	b.Size = UDim2.fromOffset(54, 54)
	b.ZIndex = 20
	local s = Instance.new("UIScale")
	s.Parent = b
	local function ajustar()
		local cam = workspace.CurrentCamera
		local v = cam and cam.ViewportSize or Vector2.new(1280, 720)
		s.Scale = math.clamp(math.min(v.X / 1280, v.Y / 720), 0.8, 1.3)
	end
	ajustar()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(ajustar)
	end
	b.Parent = lobbyUI.frame
	b.MouseButton1Down:Connect(function()
		b.Image = I.p_disco_ajustes_presionado
	end)
	b.MouseButton1Up:Connect(function()
		b.Image = I.p_disco_ajustes_normal
	end)
	b.MouseLeave:Connect(function()
		b.Image = I.p_disco_ajustes_normal
	end)
	b.Activated:Connect(function()
		pcall(UI.click)
		if pauseUI.ajustes then
			pauseUI.ajustes("graficos")
		end
	end)
end)

lobbyUI.back.MouseButton1Click:Connect(function()
	if state == "menu" then
		local world = worldFilter
		lobbyUI.withCurtain(Lobby.themeFor(settings.dark).fog, function()
			enterLobby(world)
		end)
	end
end)

--[[
	(13/11/2026) EL PRÓLOGO DE LA HISTORIA (StoryClient, fase D): la
	cinemática de la mesa de mezclas y el recorrido con la Afinadora. La
	primera vez sale solo (en vez de la bienvenida); luego, desde Perfil
	("Ver el prólogo") o hablándole a la Afinadora en la plaza (solo el
	recorrido).
]]
function lobbyUI.playStory(tourOnly)
	if state ~= "lobby" then
		return
	end
	task.spawn(function()
		require(script.Parent:WaitForChild("StoryClient")).play({
			UI = UI,
			tourOnly = tourOnly,
			setHud = function(on)
				lobbyUI.frame.Visible = on
			end,
			music = sfx.lobbyMusic,
			restoreLobby = function()
				Theme.apply(Lobby.themeFor(settings.dark))
				if sfx.domo then
					sfx.domo.reaplicar()
				end
			end,
			uiTarget = function(name)
				return name == "Play" and lobbyUI.play or nil
			end,
			funnel = function(step, name)
				Remotes:WaitForChild("StoryStep"):FireServer(step, name)
			end,
			replay = function()
				lobbyUI.playStory(true)
			end,
			onDone = function(reward, failed)
				if failed then
					return
				end
				local camp = typeof(progress._story) == "table" and progress._story.camp or 0
				progress._story = { prologue = true, rewarded = true, camp = camp }
				pcall(lobbyUI.campUpdate)
				if reward and lobbyUI.hearts then
					lobbyUI.hearts.flash(string.format("Para el viaje: +%d notas y +%d corazón", reward.notas or 0, reward.hearts or 0))
				end
			end,
		})
	end)
end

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
	--[[
		La lista de disparadores es VIVA: con StreamingEnabled el mapa llega
		por partes (lo lejano, despues), asi que una lista hecha al entrar no
		tenia el muelle de pescar ni la torre (la pesca "no servia"). Se
		apunta cada disparador que llega y se quita el que se va.
	]]
	-- (13/11/2026) sin lobby armado todavía, nada que mirar (daba "pairs nil"
	-- en cada fotograma si se llegaba aquí sin modelo)
	if not lobbyUI.model then
		return
	end
	if lobbyUI.triggersFor ~= lobbyUI.model then
		lobbyUI.triggersFor = lobbyUI.model
		lobbyUI.triggerMap = {}
		for _, conn in ipairs(lobbyUI.triggerConns or {}) do
			conn:Disconnect()
		end
		local function add(part)
			local trigger = Lobby.triggerOf(part)
			if trigger then
				lobbyUI.triggerMap[part] = trigger
			end
		end
		for _, part in ipairs(lobbyUI.model:GetDescendants()) do
			add(part)
		end
		lobbyUI.triggerConns = {
			lobbyUI.model.DescendantAdded:Connect(add),
			lobbyUI.model.DescendantRemoving:Connect(function(part)
				lobbyUI.triggerMap[part] = nil
			end),
		}
	end
	lobbyUI.triggers = {}
	for _, trigger in pairs(lobbyUI.triggerMap) do
		table.insert(lobbyUI.triggers, trigger)
	end
	for _, trigger in ipairs(lobbyUI.triggers) do
		if (root.Position - trigger.center).Magnitude < trigger.reach then
			inside = trigger
			break
		end
	end
	if lobbyUI.games then
		lobbyUI.games.step(root)
	end
	if not inside then
		lobbyUI.triggerLock = nil
		lobbyUI.holdTriggers = nil
		lobbyUI.closeMusic()
		return
	end
	if lobbyUI.holdTriggers then
		lobbyUI.triggerLock = inside.id
		return
	end
	if lobbyUI.triggerLock == inside.id then
		return
	end
	lobbyUI.triggerLock = inside.id
	-- Los de los minijuegos (torre, pesca...) los atiende LobbyGames.
	if lobbyUI.games and lobbyUI.games.handle(inside) then
		return
	end

	if inside.kind == "community" then
		openHome("comunidad")
		return
	elseif inside.kind == "music" then
		lobbyUI.openMusic()
		return
	elseif inside.kind == "shop" then
		lobbyUI.openShop()
		return
	elseif inside.kind == "daily" then
		lobbyUI.openDaily()
		return
	elseif inside.kind == "chest" then
		lobbyUI.openChest()
		return
	elseif inside.kind == "level" and inside.world then
		openWorld(inside.world, inside.levelId)
	elseif inside.kind == "portal" and inside.world then
		-- Un portal de la zona de los mundos: los niveles de su mundo.
		openWorld(inside.world, nil)
	end
end

--[[
	El editor completo (Editor.luau), solo para cuentas con permiso. Mientras
	esta abierto el estado es "editing": handleInput y step() no hacen nada
	y el editor lleva su camara, su input y su interfaz. Al salir vuelve al
	inicio en la pestana Editor; "Probar" guarda y juega el nivel.
]]
local function openLevelEditor(id, data, view)
	hideMenu()
	hud.pauseButton.Visible = false
	clearScene()
	state = "editing"
	setStatus("", "")
	hideResults()
	results.editorReturn = nil
	lobbyUI.frame.Visible = false
	hud.bar.Visible = false
	camera.CameraType = Enum.CameraType.Scriptable
	-- Al editor se va CON tu personaje (Editor/Walk): el servidor lo pone
	-- junto al nivel en vez de quitarlo.
	setPresence:FireServer("editing")
	hud.progress.Text = ""
	hud.levelName.Text = ""
	hud.timing.Text = ""
	hud.diamondLabel.Text = ""
	hud.crownLabel.Text = ""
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
			home.showTab("editor")
		end,
		onPlay = function(savedId, savedData, _startAt, speed)
			-- Se recuerda de donde se vino, para que la tarjeta de resultados
			-- ofrezca volver al editor en el mismo sitio.
			results.editorReturn = { id = savedId, data = savedData, view = Editor.view() }
			Editor.stop()
			camera.FieldOfView = Config.cameraFov
			-- Probar en el juego es desde la SALIDA: sin camino no hay forma
			-- de saber dónde estaría la línea en un segundo cualquiera. Para
			-- mirar un trozo concreto está "Probar aquí" dentro del editor.
			local lvl = LevelData.toLevel(savedData, savedId)
			Chart.register(savedId, lvl)
			home.registerLevel(savedId)
			worldFilter = nil
			for i, existing in ipairs(levelOrder) do
				if existing == savedId then
					selectedIndex = i
				end
			end
			state = "menu"
			-- Probar lento: 0.75 o 0.5 (no cuenta ni verifica).
			results.speed = (typeof(speed) == "number" and speed < 1) and math.max(speed, 0.25) or nil
			loadLevel(savedId)
			if results.speed then
				hud.levelName.Text = string.format("%s   ·   %.2gx", level.name, results.speed)
			end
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
		home.showTab("editor")
		setStatus("El editor no pudo abrir", tostring(err):match("[^:]+$") or "mira la consola")
	end
end

local function buildMenu()
	for _, id in ipairs(Chart.listLevels()) do
		home.registerLevel(id)
	end

	--[[
		LA COMUNIDAD. Aquí estaba el sistema de antes: códigos de seis letras
		que guardaban listas de segundos de giro, y "Crear un nivel" abría el
		editor de toques viejo. Con el modelo nuevo (un nivel es piezas, no
		una lista de giros) no podía funcionar, así que se retiró el
		04/10/2026 en vez de dejar una función rota. Los niveles nuevos se
		hacen en el Editor, se comparten con su código desde ahí, y los
		oficiales salen en la lista de niveles. Cuando el editor se abra a
		todos, aquí irán los niveles de los jugadores.
	]]
	UI.text(home.menuFrame, {
		text = "COMUNIDAD", size = 26, font = UI.font.display, tone = "accent", order = 0, height = 34,
	})
	UI.text(home.menuFrame, {
		text = "La sala de los niveles de los jugadores abre pronto.",
		size = 14, tone = "inkSoft", order = 1, height = 44, wrap = true,
	})
end

--[[
	EL TOQUE. No gira la línea aquí: apunta el segundo en que el jugador tocó,
	y la simulación lo aplica en su paso (Run.advance), exactamente igual que
	lo hará el servidor al repetir la corrida con la misma lista. Así el
	toque cae en el mismo paso en los dos, haya ido el frame como haya ido.

	El segundo es el de la canción menos el retraso calibrado del dispositivo
	(Calibrate): cuenta cuando el jugador OYÓ el golpe, no cuando le llegó. No
	puede quedar antes de donde va ya la simulación (no se gira en el pasado)
	ni repetir el de antes (el juez exige orden estricto).

	En el aire no se apunta nada: la simulación lo ignoraría igual, y no
	ensuciar la lista es más claro.
]]
local function turn()
	local s = play.s
	if not s or s.over or s.air then
		return
	end
	-- Jugando sola con su solución (atajo de desarrollo), los toques no van.
	if Config.autoPlay and level.solution then
		return
	end
	local t = musicTime() - (settings.offset or 0)
	t = math.max(t, s.t + 1e-6)
	local last = play.taps[#play.taps]
	if last then
		t = math.max(t, last + 1e-4)
	end
	table.insert(play.taps, t)

	-- Lectura del ritmo: a cuántos milisegundos del golpe de la canción.
	if Config.showTiming then
		local offset = Run.beatOffset(t, level.bpm, level.firstBeatOffset)
		if offset and math.abs(offset) <= Config.hitWindow then
			hud.timing.Text = string.format("%+d ms", offset * 1000)
			hud.timing.TextColor3 = (math.abs(offset) < 0.06)
				and Color3.fromRGB(120, 255, 160)
				or Color3.fromRGB(255, 220, 120)
		else
			hud.timing.Text = ""
		end
	end
end

local function handleInput()
	if state == "ready" and home.picker and home.picker.isOpen() then
		return -- (eligiendo línea: el toque no baja la plataforma)
	end
	if state == "ready" then
		--[[
			(06/11/2026) Como en el original: la línea espera en una plataforma
			alta; el primer toque la BAJA hasta la salida y el segundo empieza.
		]]
		local platform = play.platform
		if platform and not platform.down then
			platform.lower()
			return
		end
		if platform and platform.busy then
			return
		end
		if platform then
			platform.sink()
			play.platform = nil
		end
		startRun()
	elseif state == "playing" then
		turn()
	end
	-- (05/11/2026) Muerto o ganado, un toque suelto no hace nada: se
	-- decide con los botones (si no, el toque de ritmo que venías dando
	-- se saltaba los resultados).
end

----------------------------------------------------------------------
-- Actualizacion por frame
----------------------------------------------------------------------

-- El metrónomo (ajuste de desarrollo): un clic en cada golpe de la canción.
local function metronome(t)
	if not Config.metronome or not metroSound or not level.bpm or level.bpm <= 0 then
		return
	end
	local beat = math.floor((t - (level.firstBeatOffset or 0)) / (60 / level.bpm))
	if play.beat and beat > play.beat then
		metroSound:Play()
	end
	play.beat = beat
end

local function step()
	-- (16/11/2026) el estado del cliente, a la vista (para depurar: "lobby", "menu"...)
	if player:GetAttribute("UIState") ~= state then
		player:SetAttribute("UIState", state)
	end
	if headPart then
		local headPos = headPart.Position
		local s = play.s

		-- (06/11/2026) lo lejano delante y lo que ya quedó atrás sale del
		-- mundo (Stage.cull): ni se dibuja ni se anima
		if stageData and s and os.clock() - (play.cullAt or 0) > 0.2 then
			play.cullAt = os.clock()
			local at = (state == "won" and play.outro) and play.outro.pos or headPart.Position
			Stage.cull(stageData, at, play.look or GameCamera.diagonal(s.dir, s.side))
		end

		if state == "playing" and clockStarted and s then
			-- Resincronizacion: la cancion manda, el reloj local solo suaviza.
			local real = sound.TimePosition
			local predicted = musicTime()
			if sound.IsPlaying and math.abs(real - predicted) > 0.05 then
				baseMusic = real
				baseClock = os.clock()
			end

			local t = musicTime()
			metronome(t)

			-- La simulación hasta el segundo de ahora, con los toques.
			Run.advance(s, t, play.taps)
			syncTrail(s, false)
			if play.guia then
				play.guia:actualizar(s.t)
			end
			syncPickups()
			updateGhost(t)

			-- (la altura DIBUJADA: un desnivel pequeño no mueve cámara ni personaje)
			headPos = Vector3.new(s.pos.X, headY((not s.air and play.trail) and play.trail.y or s.y), s.pos.Z)
			headPart.Position = headPos
			home.updateFx(headPos, s.dir, s.air)
			hud.showHint(t)

			if s.over == "meta" then
				win(s.t)
			elseif s.over == "caida" then
				die("te caíste", false)
			elseif s.over == "choque" then
				die("chocaste", true)
			end

			-- El escenario con autoria se coloca como debe verse en t. La
			-- cabeza de la linea decide las animaciones de Area.
			if stageData then
				Stage.update(stageData, t, level.bpm and (60 / level.bpm) or nil, s.pos)
				Stage.sky(stageData, t, theme.fog, theme.ambient)
			end

			local fraction = fractionAt(s.t)
			hud.progress.Text = string.format("%d%%", math.floor(fraction * 100))
			hud.fill.Size = UDim2.new(fraction, 0, 1, 0)
		end

		-- (06/11/2026) ANTES DE EMPEZAR el nivel ya está como en el segundo
		-- 0: el camino de la salida formado y lo cercano en su sitio (el
		-- dueño: "se ve el mapa desnudo y al empezar sale todo, antinatural")
		if state == "ready" and stageData and s then
			Stage.update(stageData, s.t, level.bpm and (60 / level.bpm) or nil, s.pos)
			Stage.sky(stageData, s.t, theme.fog, theme.ambient)
		end

		-- (06/11/2026) EL FINAL: tras la meta la línea sigue sola por el
		-- túnel unos segundos; la cámara la acompaña hasta la boca (dentro se
		-- metería en la montaña) y la ve irse.
		local outro = play.outro
		if state == "won" and outro and s then
			local since = os.clock() - outro.clock
			if since < 7 then
				local pos = outro.pos + outro.dir * (outro.speed * since)
				growTrail(pos)
				headPart.Position = Vector3.new(pos.X, headY(outro.y), pos.Z)
				home.updateFx(headPart.Position, outro.dir, false)
				if stageData then
					-- (la cabeza "quieta" en la meta: lo que se forma por cercanía no se
					-- deshace detrás de la línea mientras la cámara mira; 06/11/2026)
					Stage.update(stageData, outro.t + since, level.bpm and (60 / level.bpm) or nil, outro.pos)
				end
			end
			local follow = outro.pos + outro.dir * math.min(outro.speed * since, 8)
			headPos = Vector3.new(follow.X, headY(outro.y), follow.Z)
		end

		--[[
			La camara no apunta a la cabeza sino a un punto POR DELANTE de
			ella, sobre la diagonal por la que va la linea (ver GameCamera):
			con toques normales no cambia; cuando un trigger rompe el zigzag,
			gira, y el suavizado lo hace suave. Las claves de camara del
			escenario mandan sobre los valores base.
		]]
		local look = s and GameCamera.diagonal(s.dir, s.side) or nil
		--[[
			(05/11/2026) Con un CAMBIO DE RUMBO (dos giros al mismo lado) la
			diagonal salta 90°: la cámara la sigue despacio (~0,6 s), no de
			golpe. Fuera de la partida, directa.
		]]
		if look then
			local now = os.clock()
			local dt = math.min(now - (play.lookClock or now), 0.1)
			play.lookClock = now
			if play.look and state == "playing" then
				local blended = play.look:Lerp(look, 1 - math.exp(-dt * 5))
				if blended.Magnitude > 1e-3 then
					look = blended.Unit
				end
			end
			play.look = look
		end
		local offset, lookAhead, fov, roll, keyShake = GameCamera.params(level, stageData, musicTime())
		if stageData and #stageData.cameraKeys > 0 and math.abs(camera.FieldOfView - fov) > 0.05 then
			camera.FieldOfView = fov
		end
		local goal = GameCamera.frame(headPos, offset, lookAhead, roll, look)
		-- El temblor de las claves va despues del suavizado (si no, se lo
		-- comeria), igual que el golpe al chocar.
		local smooth = camera.CFrame:Lerp(goal, Config.cameraSmoothing) * GameCamera.shakeAt(musicTime(), keyShake)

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
camera.CFrame = GameCamera.frame(Vector3.zero, Config.cameraOffset, Config.cameraLookAhead)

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
-- (06/11/2026) Sin sonido al recoger ni al morir: el dueño, "quita ese
-- sonido feo al morir y al recoger un diamante y corona" (sfx.collect,
-- sfx.crash y sfx.fall quedan en nil; todo lo que los usa lo comprueba).
-- Los de la interfaz: el clic, el tic al pasar por encima y el pop al abrir.
UI.sounds.click = systemSound(Config.sounds.uiClick or Config.sounds.click, 0.35)
UI.sounds.hover = systemSound(Config.sounds.uiHover, 0.18)
UI.sounds.open = systemSound(Config.sounds.uiOpen, 0.3)
sfx.reward = systemSound(Config.sounds.reward, 0.5)
sfx.fanfare = systemSound(Config.sounds.fanfare, 0.5)
sfx.welcome = systemSound(Config.sounds.welcome, 0.55)
sfx.splash = systemSound(Config.sounds.splash, 0.45)
sfx.reel = systemSound(Config.sounds.reel, 0.4)

--[[
	La musica de la plaza: bajita, entra y sale en fundido. Es una lista
	barajada que se encadena (al acabar una suena la siguiente) y vuelve a
	barajarse al dar la vuelta, para que no canse. Un solo id de toda la
	vida tambien vale.
]]
do
	local lista = Config.lobbyMusic
	if typeof(lista) == "string" then
		lista = lista ~= "" and { lista } or {}
	end
	if typeof(lista) == "table" and #lista > 0 then
		local orden = table.clone(lista)
		for i = #orden, 2, -1 do
			local j = math.random(i)
			orden[i], orden[j] = orden[j], orden[i]
		end
		local siguiente = 1
		lobbyTrack = Instance.new("Sound")
		lobbyTrack.Name = "LobbyTrack"
		lobbyTrack.SoundId = orden[siguiente]
		lobbyTrack.Looped = #orden == 1
		lobbyTrack.Volume = 0
		lobbyTrack.Parent = camera
		-- (14/11/2026) el reloj del ritmo sigue la música de la plaza: el
		-- Campamento late con ella (LobbyPulse)
		require(Modules:WaitForChild("Beat")).follow(lobbyTrack)
		if #orden > 1 then
			lobbyTrack.Ended:Connect(function()
				siguiente += 1
				if siguiente > #orden then
					siguiente = 1
					for i = #orden, 2, -1 do
						local j = math.random(i)
						orden[i], orden[j] = orden[j], orden[i]
					end
				end
				lobbyTrack.SoundId = orden[siguiente]
				-- Solo sigue sonando si la plaza es donde esta el jugador.
				if lobbyTrack.Volume > 0.001 then
					lobbyTrack:Play()
				end
			end)
		end
	end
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
		-- Despues de continuar, reintentar es empezar de cero.
		if results.resume then
			results.resume = nil
			hud.levelName.Text = level.name
		end
		hud.toReady()
	end
end)
results.menu.MouseButton1Click:Connect(function()
	if state == "dead" or state == "won" or state == "ready" then
		showMenu()
	end
end)
-- Seguir desde el checkpoint, ya con el permiso del servidor (UseHeart).
function lobbyUI.continueRun()
	local c = results.checkpoint
	if state ~= "dead" or not c then
		return
	end
	--[[
		CONTINUAR: la corrida sigue desde la foto exacta del checkpoint. Van
		con ella los toques de la corrida que llegó hasta él (los que cayeron
		antes de ese paso): repetidos desde el principio pasan por el mismo
		checkpoint, y así el servidor puede rehacerse él solo el punto de
		partida (ver Run.judge).
	]]
	local prefix = {}
	for _, tap in ipairs(play.taps) do
		if tap <= c.t then
			table.insert(prefix, tap)
		end
	end
	results.resume = { snap = c.snap, taps = prefix }
	hud.levelName.Text = level.name .. "   ·   desde checkpoint"
	startRun()
end

--[[
	(13/11/2026) CONTINUAR CUESTA UN CORAZÓN (Economy). Se pide al servidor:
	gratis en el nivel de aprender, un corazón si hay, o el de cortesía del
	día si no hay ni corazones ni notas para uno. Si hace falta comprar,
	se abre el puesto de corazones y, al comprar, sigue solo.
]]
function lobbyUI.askContinue()
	if state ~= "dead" or not results.checkpoint then
		return
	end
	local ok, result = pcall(function()
		return Remotes:WaitForChild("UseHeart"):InvokeServer(currentLevelId)
	end)
	if ok and typeof(result) == "table" and result.ok then
		lobbyUI.pendingContinue = false
		if result.how == "heart" then
			lobbyUI.hearts.flash(string.format("Un corazón menos · te quedan %d", result.hearts or 0))
		elseif result.how == "courtesy" then
			lobbyUI.hearts.flash("Este va de regalo: vuelve mañana por más corazones")
		end
		lobbyUI.continueRun()
		return
	end
	lobbyUI.pendingContinue = true
	lobbyUI.hearts.open("No te quedan corazones. Compra uno y sigues desde el checkpoint, o reintenta desde el inicio.")
end
results.continue.MouseButton1Click:Connect(lobbyUI.askContinue)
lobbyUI.hearts.onBought(function()
	if lobbyUI.pendingContinue and state == "dead" then
		lobbyUI.pendingContinue = false
		lobbyUI.hearts.close()
		lobbyUI.askContinue()
	end
end)
results.toEditor.MouseButton1Click:Connect(function()
	local back = results.editorReturn
	if back and (state == "dead" or state == "won") then
		results.editorReturn = nil
		openLevelEditor(back.id, back.data, back.view)
	end
end)
home.profileGuideButton.MouseButton1Click:Connect(toggleGuide)
home.guideButton.MouseButton1Click:Connect(toggleGuide)
home.calibrate = require(script.Parent:WaitForChild("Calibrate")).build(gui, {
	UI = UI,
	clickSound = Config.sounds.click,
	onDone = function(offset)
		settings.offset = offset
		home.refreshCalibrate()
		setSettings:FireServer(settings)
	end,
})
-- (13/11/2026) Ver otra vez el prólogo de la historia: a la plaza y empieza.
home.profileStoryButton = UI.button(home.profileCard, {
	name = "StoryReplay", text = "Ver el prólogo de la historia", size = 15, order = 9, height = 44,
})
home.profileStoryButton.MouseButton1Click:Connect(function()
	if state == "menu" then
		local world = worldFilter
		lobbyUI.withCurtain(Lobby.themeFor(settings.dark).fog, function()
			enterLobby(world)
			task.delay(0.8, function()
				lobbyUI.playStory(false)
			end)
		end)
	end
end)

home.profileCalibrateButton.MouseButton1Click:Connect(function()
	home.calibrate.open()
end)
home.profileDarkButton.MouseButton1Click:Connect(function()
	settings.dark = not settings.dark
	home.applyDark()
	setSettings:FireServer(settings)
end)
hud.pauseButton.MouseButton1Click:Connect(pauseUI.pauseGame)
pauseUI.resume.MouseButton1Click:Connect(pauseUI.resumeGame)
pauseUI.retry.MouseButton1Click:Connect(function()
	if state == "paused" then
		pauseUI.leavePause()
		hud.toReady()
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
-- (18/11/2026) el panel de calibrar ENCIMA de lo que esté abierto (menú v3
-- o Ajustes v5), en su propia capa con velo; alFin cuando se cierra
function home.calibrarEncima(order, alFin)
	local panel = home.calibrate.panel
	local pg = player:WaitForChild("PlayerGui")
	local layer = pg:FindFirstChild("CalibrarV3")
	if not layer then
		layer = Instance.new("ScreenGui")
		layer.Name = "CalibrarV3"
		layer.IgnoreGuiInset = true
		layer.ResetOnSpawn = false
		layer.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		local velo = Instance.new("Frame")
		velo.Name = "Velo"
		velo.BackgroundColor3 = Color3.fromRGB(12, 8, 5)
		velo.BackgroundTransparency = 0.45
		velo.BorderSizePixel = 0
		velo.Size = UDim2.fromScale(1, 1)
		velo.Parent = layer
		layer.Parent = pg
	end
	layer.DisplayOrder = order
	local home0 = panel and panel.Parent
	if panel then
		panel.Parent = layer
	end
	layer.Enabled = true
	home.calibrate.open()
	task.spawn(function()
		task.wait(0.4)
		while home.calibrate.isOpen and home.calibrate.isOpen() do
			task.wait(0.25)
		end
		layer.Enabled = false
		if panel and home0 then
			panel.Parent = home0
		end
		if alFin then
			alFin()
		end
	end)
end
--[[
	(16/11/2026) FIN DE NIVEL Y PAUSA v4: el diseño de Grok (KitV4,
	ResultadosV4), en su propia capa (PantallasV4). Hacen lo mismo que los
	botones de antes: Reintentar, Continuar (corazón), Menú y, al completar,
	SIGUIENTE NIVEL (el siguiente de la lista de niveles).
]]
do
	local R = require(Modules:WaitForChild("KitV4"):WaitForChild("ResultadosV4"))
	local layer = Instance.new("ScreenGui")
	layer.Name = "PantallasV4"
	layer.IgnoreGuiInset = true
	layer.ResetOnSpawn = false
	layer.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	layer.DisplayOrder = 25
	layer.Parent = player:WaitForChild("PlayerGui")
	results.v4gui = layer
	function results.v4close()
		R.cerrar()
	end
	function results.v4(data)
		R.mostrar(layer, data, function(action)
			if action == "Reintentar" then
				if state == "dead" or state == "won" then
					if results.resume then
						results.resume = nil
						hud.levelName.Text = level.name
					end
					hud.toReady()
				end
			elseif action == "Continuar" then
				lobbyUI.askContinue()
			elseif action == "Siguiente" then
				showMenu()
				local list = shown()
				if selectedIndex < #list then
					selectedIndex += 1
					pcall(home.levelSelect.refresh)
				end
			else
				if state == "dead" or state == "won" or state == "ready" then
					showMenu()
				end
			end
		end)
	end
	--[[
		(18/11/2026) PAUSA y AJUSTES v5 (PausaV5, paquete "pausa y ajustes" de
		Grok). Los Ajustes salen en su propia capa, encima de todo (la pausa o
		el menú v3), y solo traen lo que funciona de verdad.
	]]
	local P5 = require(Modules:WaitForChild("KitV4"):WaitForChild("PausaV5"))
	pauseUI.p5 = P5
	-- (21/11/2026) la calidad gráfica, ya desde el principio (AUTO hasta que
	-- lleguen los ajustes guardados; un jugador nuevo no trae ninguno)
	task.defer(function()
		pcall(P5.aplicarGraficos, settings)
	end)
	local ajustesGui = Instance.new("ScreenGui")
	ajustesGui.Name = "AjustesV5"
	ajustesGui.IgnoreGuiInset = true
	ajustesGui.ResetOnSpawn = false
	ajustesGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	ajustesGui.DisplayOrder = 60
	ajustesGui.Parent = player:WaitForChild("PlayerGui")
	-- (18/11/2026) LA RULETA DEL RITMO (RuletaV5 + Ruleta): su botón en la
	-- plaza, debajo de las Ofertas; se abre en la capa de las pantallas v4
	-- (así el HUD de la plaza se aparta mientras está abierta).
	pcall(function()
		local RV = require(Modules:WaitForChild("KitV4"):WaitForChild("RuletaV5"))
		local botonRuleta
		botonRuleta = RV.botonPlaza(lobbyUI.frame, function()
			if state ~= "lobby" or RV.abierto() then
				return
			end
			RV.abrir(layer, {
				alCerrar = function()
					botonRuleta.refrescar()
				end,
				alGanar = function()
					botonRuleta.refrescar()
				end,
			})
		end)
		pauseUI.ruleta = RV
		lobbyUI.frame:GetPropertyChangedSignal("Visible"):Connect(function()
			if lobbyUI.frame.Visible then
				botonRuleta.refrescar()
			elseif RV.abierto() then
				RV.cerrar()
			end
		end)
	end)
	function pauseUI.ajustes(pestana, alCerrar)
		P5.ajustes(ajustesGui, {
			pestana = pestana,
			alCerrar = alCerrar,
			get = function(k)
				return settings[k]
			end,
			set = function(k, v)
				if k == "music" then
					onMusicChanged(v)
					return
				elseif k == "guide" then
					if settings.guide ~= v then
						toggleGuide()
					end
					return
				elseif k == "dark" then
					settings.dark = v == true
					home.applyDark()
				elseif k == "offset" then
					settings.offset = math.clamp(v, 0, 0.3)
					home.refreshCalibrate()
				elseif k == "shadows" or k == "bloom" or k == "fps" or k == "calidad" then
					settings[k] = v
					P5.aplicarGraficos(settings)
				else
					return
				end
				setSettings:FireServer(settings)
			end,
			calibrar = function()
				home.calibrarEncima(ajustesGui.DisplayOrder + 2, function()
					if P5.abierto("ajustes") then
						pauseUI.ajustes("juego", alCerrar)
					end
				end)
			end,
			prologo = state == "menu" and function()
				local world = worldFilter
				lobbyUI.withCurtain(Lobby.themeFor(settings.dark).fog, function()
					enterLobby(world)
					task.delay(0.8, function()
						lobbyUI.playStory(false)
					end)
				end)
			end or nil,
		})
	end
	function pauseUI.v4()
		local frac = (play.s and play.length and play.length > 0) and math.clamp(play.s.t / play.length, 0, 1) or 0
		local function contar(lista)
			local n = 0
			for _, t in pairs(lista or {}) do
				if not play.from or t > play.from + 1e-6 then
					n += 1
				end
			end
			return n
		end
		local got = play.s and play.s.got or {}
		local marcas = {}
		if play.length and play.length > 0 then
			for _, t in pairs(got.crowns or {}) do
				if not play.from or t > play.from + 1e-6 then
					table.insert(marcas, t / play.length)
				end
			end
		end
		P5.pausa(layer, {
			marcas = marcas,
			nivel = level.name,
			cancion = level.subtitle or "",
			pct = math.floor(frac * 100),
			coronas = contar(got.crowns),
			diamantes = contar(got.diamonds),
			total = play.world and #play.world.diamonds or 0,
		}, {
			continuar = function()
				pauseUI.resumeGame()
			end,
			reiniciar = function()
				if state == "paused" then
					pauseUI.leavePause()
					hud.toReady()
				end
			end,
			ajustes = function()
				pauseUI.ajustes("audio")
			end,
			salir = function()
				if state == "paused" then
					pauseUI.leavePause()
					showMenu()
				end
			end,
		})
	end
	-- la pausa v4 de antes (ya no se usa; se queda por si hay que volver)
	function pauseUI.v4viejo()
		local frac = (play.s and play.length and play.length > 0) and math.clamp(play.s.t / play.length, 0, 1) or 0
		R.pausa(layer, { nivel = level.name, pct = math.floor(frac * 100), guia = settings.guide, musica = settings.music }, function(action, value)
			if action == "Reanudar" then
				pauseUI.resumeGame()
			elseif action == "Reiniciar" then
				if state == "paused" then
					pauseUI.leavePause()
					hud.toReady()
				end
			elseif action == "Salir" then
				if state == "paused" then
					pauseUI.leavePause()
					showMenu()
				end
			elseif action == "Guia" then
				if settings.guide ~= value then
					toggleGuide()
				end
			elseif action == "Musica" then
				onMusicChanged(value)
				pauseUI.music:Set(value)
			end
		end)
	end
end
home.profileMusic = UI.slider(home.profileCard, { name = "Music", order = 6, value = settings.music, onChange = onMusicChanged })
-- (05/11/2026) Jugar el elegido: el boton, y Enter / A en la pantalla de
-- niveles (LevelSelect llama a home.onPlay y pregunta home.inMenu).
function home.inMenu()
	return state == "menu"
end
function home.onPlay()
	local id = shown()[selectedIndex]
	if state == "menu" and id then
		loadLevel(id)
	end
end
home.playButton.MouseButton1Click:Connect(home.onPlay)

-- (05/11/2026) La ENTRADA al nivel, como en el original (PlayScreens):
-- el mundo, Guía y Línea, "toca para jugar" y volver.
hud.intro = hud.screens.intro(gui, {
	guideOn = function()
		return settings.guide
	end,
	onGuide = function()
		if state == "ready" then
			toggleGuide()
		end
	end,
	onLine = function()
		-- (06/11/2026) no a la tienda: lo que tienes, aquí en la plataforma
		-- (LinePicker); la línea cambia delante de ti
		if state == "ready" then
			home.openPicker()
		end
	end,
	onBack = function()
		if state == "ready" then
			showMenu()
		end
	end,
})
-- Volver a la entrada del nivel (reintentar): el mundo armado de nuevo y
-- "toca para jugar".
-- Ponerse un diseño (lo mismo que la tienda: la cartera local y el servidor).
function home.equipSkin(id)
	local skin = home.Skins.byId(id)
	if skin then
		home.wallet[home.Skins.SLOTS[home.Skins.kindOf(skin)].field] = id
	end
	Remotes:WaitForChild("EquipSkin"):FireServer(id)
end
-- La línea de la plataforma con lo que se acaba de poner: los tramos
-- dibujados, la estela, el adorno y el personaje.
function home.restyleLine()
	if not trailFolder then
		return
	end
	home.segments = 0
	for _, p in ipairs(trailFolder:GetChildren()) do
		if p:IsA("BasePart") then
			home.segments += 1
			home.Skins.apply(p, home.skin(), theme, home.segments)
		end
	end
	home.buildFx(theme)
	if home.look then
		for _, p in ipairs(trailFolder:GetChildren()) do
			if p:IsA("BasePart") then
				home.look:styleSegment(p)
			end
		end
	end
	if headPart and play.s then
		home.updateFx(headPart.Position, play.s.dir, false)
	end
end
function home.openPicker()
	if not home.picker then
		home.picker = require(script.Parent:WaitForChild("LinePicker")).build(gui, {
			Skins = home.Skins,
			userId = player.UserId,
			wallet = function()
				return home.wallet
			end,
			stats = function()
				local levelsByWorld = {}
				for _, world in ipairs(Lobby.WORLDS) do
					levelsByWorld[world.id] = Lobby.levelsOf(world.id)
				end
				return home.Skins.stats(progress, levelsByWorld)
			end,
			theme = function()
				return theme
			end,
			equip = home.equipSkin,
			onChange = home.restyleLine,
			onOpen = function()
				hud.intro.frame.Visible = false
			end,
			onClose = function()
				if state == "ready" then
					hud.intro.frame.Visible = true
				end
			end,
		})
	end
	home.picker.open()
end

function hud.toReady()
	hideResults()
	buildScene()
	state = "ready"
	setStatus("", "")
	hud.intro.show()
	hud.raisePlatform()
end

--[[
	(06/11/2026) La plataforma de salida: la línea (la cabeza y su primer
	tramo) empieza ARRIBA sobre una plataforma; el primer toque la baja (ver
	handleInput). Al continuar desde un checkpoint no hay plataforma.
]]
function hud.raisePlatform()
	if results.resume or not play.s or not headPart then
		return
	end
	if play.platform then
		play.platform.destroy()
	end
	local s = play.s
	local parts = { headPart }
	if play.trail and play.trail.part then
		table.insert(parts, play.trail.part)
	end
	play.platform = play.fx.platform({
		at = Vector3.new(s.pos.X, s.y or 0, s.pos.Z),
		color = theme.path or Color3.fromRGB(250, 246, 240),
		rim = theme.trail,
		parts = parts,
		onMove = function()
			home.updateFx(headPart.Position, s.dir, false)
		end,
	})
end

-- La pantalla de lineas: elegir antes de jugar, y la tienda.
home.shop = require(script.Parent:WaitForChild("SkinShop")).build(gui, {
	UI = UI,
	Skins = home.Skins,
	openTitles = function()
		if lobbyUI.openPremium then
			lobbyUI.openPremium("titulos")
		end
	end,
	-- (14/11/2026) el "+" de las notas de la tienda (la cabaña)
	openNotas = function()
		if lobbyUI.openPremium then
			lobbyUI.openPremium("notas")
		end
	end,
	wallet = function()
		return home.wallet
	end,
	stats = function()
		local levelsByWorld = {}
		for _, world in ipairs(Lobby.WORLDS) do
			levelsByWorld[world.id] = Lobby.levelsOf(world.id)
		end
		return home.Skins.stats(progress, levelsByWorld)
	end,
	buy = function(id)
		local ok, result = pcall(function()
			return Remotes:WaitForChild("BuySkin"):InvokeServer(id)
		end)
		if ok and typeof(result) == "table" and result.ok then
			home.wallet.notas = result.notas
			home.wallet.skins = result.skins
			return result
		end
		return ok and result or { ok = false, error = "sin conexión" }
	end,
	equip = function(id)
		local skin = home.Skins.byId(id)
		if skin then
			home.wallet[home.Skins.SLOTS[home.Skins.kindOf(skin)].field] = id
		end
		Remotes:WaitForChild("EquipSkin"):FireServer(id)
	end,
	achievements = function()
		local Achievements = require(Modules:WaitForChild("Achievements"))
		local data = table.clone(progress)
		data._wallet = home.wallet
		local st = Achievements.stats(data, Config.currentLevel)
		local done = typeof(progress._achievements) == "table" and progress._achievements or {}
		local list = {}
		for _, def in ipairs(Achievements.LIST) do
			local cur, goal = Achievements.progress(def, st)
			table.insert(list, { def = def, done = done[def.id] == true, cur = cur, goal = goal })
		end
		return list
	end,
	theme = function()
		return UI.lastTheme or Lobby.theme
	end,
})
-- La tienda Premium (Robux): potenciadores, accesorios, titulos y notas.
-- (15/11/2026) la tienda Premium v3 del dueño (escaparate ilustrado); la
-- de antes (PremiumShop.luau) se borró el 19/11/2026
home.premium = require(script.Parent:WaitForChild("PremiumShopV3")).build(gui, {
	UI = UI,
	Skins = home.Skins,
	toast = function(text)
		lobbyUI.lobbyToast(text)
	end,
	wallet = function()
		return home.wallet
	end,
	equip = function(id)
		local skin = home.Skins.byId(id)
		if skin then
			home.wallet[home.Skins.SLOTS[home.Skins.kindOf(skin)].field] = id
		end
		Remotes:WaitForChild("EquipSkin"):FireServer(id)
	end,
	celebrate = function(info)
		require(script.Parent:WaitForChild("LobbyGames")).celebrate({
			gui = gui, sounds = { reward = sfx.reward, fanfare = sfx.fanfare },
		}, info)
	end,
})
--[[
	Logro desbloqueado (lo avisa el servidor): una pastilla dorada arriba
	que entra con rebote, dice el logro y lo que da, y se va sola.
]]
home.achievementToast = UI.panel(gui, {
	name = "AchievementToast", size = UDim2.new(0, 0, 0, 64), position = UDim2.new(0.5, 0, 0, 150),
	anchor = Vector2.new(0.5, 0), radius = 20, visible = false, color = Color3.fromRGB(255, 214, 102), transparency = 0,
})
home.achievementToast.AutomaticSize = Enum.AutomaticSize.X
home.achievementToast.ZIndex = 30
UI.pad(home.achievementToast, 8, 22)
UI.list(home.achievementToast, 0)
home.achievementTitle = UI.text(home.achievementToast, { text = "", size = 20, font = UI.font.display, color = Color3.fromRGB(42, 40, 56), height = 26, order = 1, width = UDim2.new(0, 0, 0, 26) })
home.achievementTitle.AutomaticSize = Enum.AutomaticSize.X
home.achievementSub = UI.text(home.achievementToast, { text = "", size = 13, font = UI.font.bold, color = Color3.fromRGB(80, 60, 30), height = 18, order = 2, width = UDim2.new(0, 0, 0, 18) })
home.achievementSub.AutomaticSize = Enum.AutomaticSize.X
home.achievementQueue = {}
-- Celebrar algo (un logro, el desafio del dia, el cofre): la pastilla
-- dorada, en cola si llegan varios.
function home.celebrate(info)
	if typeof(info) ~= "table" then
		return
	end
	-- Lo que se sabe aqui (para la lista de logros y los diseños ganados).
	progress._achievements = typeof(progress._achievements) == "table" and progress._achievements or {}
	if typeof(info.id) == "string" and not info.daily then
		progress._achievements[info.id] = true
	end
	if typeof(info.skin) == "string" then
		home.wallet.skins[info.skin] = true
	end
	-- (16/11/2026) CELEBRACIONES v4: el logro es un banner arriba (en cola,
	-- no tapa el juego); el cofre y el desafío, su tarjeta de premio.
	local shownV4 = pcall(function()
		local Cel = require(Modules:WaitForChild("KitV4"):WaitForChild("CelebracionesV4"))
		local layer = require(script.Parent:WaitForChild("LobbyGames")).v4Layer()
		if info.chest then
			Cel.recompensa(layer, "Cofre", { titulo = string.format("+%d notas", info.reward or 0), sub = tostring(info.name), racha = info.streak })
		elseif info.daily then
			Cel.recompensa(layer, "Desafio", { titulo = tostring(info.name), sub = string.format("+%d notas", info.reward or 0) })
		else
			Cel.logro(layer, { nombre = tostring(info.name), notas = (info.reward or 0) > 0 and info.reward or nil })
		end
	end)
	if shownV4 then
		if sfx.collect then
			sfx.collect.PlaybackSpeed = 1.4
			sfx.collect:Play()
		end
		return
	end
	table.insert(home.achievementQueue, info)
	if #home.achievementQueue > 1 then
		return
	end
	task.spawn(function()
		while #home.achievementQueue > 0 do
			local a = home.achievementQueue[1]
			local extra = a.skin and home.Skins.byId(a.skin) and (" + " .. home.Skins.byId(a.skin).name) or ""
			home.achievementTitle.Text = (a.daily and "⭐  " or a.chest and "🎁  " or "🏆  Logro: ") .. tostring(a.name)
			home.achievementSub.Text = string.format("+%d notas%s", a.reward or 0, extra)
			home.achievementToast.Visible = true
			UI.pop(home.achievementToast, 1.3)
			if sfx.collect then
				sfx.collect.PlaybackSpeed = 1.4
				sfx.collect:Play()
			end
			task.wait(3.6)
			home.achievementToast.Visible = false
			task.wait(0.25)
			table.remove(home.achievementQueue, 1)
		end
	end)
end
Remotes:WaitForChild("AchievementUnlocked").OnClientEvent:Connect(home.celebrate)

--[[
	Lo diario en la plaza: el cofre (junto al tocadiscos) y el panel del
	desafio (sala Desafio). Los datos los da el servidor (GetDaily).
]]
-- La tapa del cofre se abre (gira sobre su bisagra), salen monedas
-- doradas volando, y al rato se cierra.
function lobbyUI.animateChest()
	local lid = lobbyUI.model and lobbyUI.model:FindFirstChild("ChestLid", true)
	local hinge = lid and lid:FindFirstChild("ChestHinge")
	if not hinge then
		return
	end
	local pieces = {}
	for _, p in ipairs(lid:GetChildren()) do
		if p:IsA("BasePart") then
			table.insert(pieces, { part = p, rel = hinge.CFrame:ToObjectSpace(p.CFrame) })
		end
	end
	local base = hinge.CFrame
	task.spawn(function()
		local function setAngle(a)
			local cf = base * CFrame.Angles(a, 0, 0)
			for _, piece in ipairs(pieces) do
				piece.part.CFrame = cf * piece.rel
			end
		end
		for k = 1, 15 do
			setAngle(-math.rad(105) * (k / 15))
			task.wait(1 / 30)
		end
		-- Monedas que saltan.
		local origin = base.Position + Vector3.new(0, 1, 0)
		for i = 1, 14 do
			local coin = Instance.new("Part")
			coin.Shape = Enum.PartType.Cylinder
			coin.Size = Vector3.new(0.15, 0.8, 0.8)
			coin.Color = Color3.fromRGB(255, 206, 70)
			coin.Material = Enum.Material.Neon
			coin.Anchored = true
			coin.CanCollide = false
			coin.CanQuery = false
			coin.CastShadow = false
			coin.Parent = workspace
			local a = i / 14 * math.pi * 2
			local v = Vector3.new(math.cos(a) * 6, 18 + (i % 3) * 3, math.sin(a) * 6)
			task.spawn(function()
				local t0 = os.clock()
				while os.clock() - t0 < 1.4 do
					local t = os.clock() - t0
					coin.CFrame = CFrame.new(origin + v * t + Vector3.new(0, -30 * t * t, 0)) * CFrame.Angles(0, t * 12, math.rad(90))
					coin.Transparency = math.clamp((t - 0.9) * 2, 0, 1)
					task.wait()
				end
				coin:Destroy()
			end)
		end
		task.wait(3)
		for k = 15, 0, -1 do
			setAngle(-math.rad(105) * (k / 15))
			task.wait(1 / 30)
		end
	end)
end

--[[
	(12/11/2026) La racha, a la vista: los siete faroles detrás del cofre
	(StreakLamp, atributo Day) se encienden según los días de racha (una
	semana llena enciende los siete) y la placa de la basa la dice. `ready`:
	si el cofre de hoy está por abrir (los destellos solo entonces).
]]
function lobbyUI.chestStreak(streak, ready)
	local model = lobbyUI.model
	if not model then
		return
	end
	streak = tonumber(streak) or 0
	local lit = streak == 0 and 0 or ((streak - 1) % 7 + 1)
	for _, part in ipairs(model:GetDescendants()) do
		if part.Name == "StreakLamp" and part:IsA("BasePart") then
			local on = (part:GetAttribute("Day") or 99) <= lit
			part.Material = on and Enum.Material.Neon or Enum.Material.Glass
			part.Color = on and Color3.fromRGB(255, 190, 110) or Color3.fromRGB(92, 74, 56)
			local light = part:FindFirstChildOfClass("PointLight")
			if light then
				light.Enabled = on
			end
		elseif part.Name == "ChestPlateGui" then
			local label = part:FindFirstChild("Streak")
			if label then
				label.Text = streak == 0 and "racha · empieza hoy" or string.format("racha · %d día%s", streak, streak == 1 and "" or "s")
			end
		elseif part.Name == "ChestSparkles" then
			part.Enabled = ready ~= false
		end
	end
end

function lobbyUI.openChest()
	local ok, result = pcall(function()
		return Remotes:WaitForChild("ClaimChest"):InvokeServer()
	end)
	if ok and typeof(result) == "table" then
		pcall(lobbyUI.chestStreak, result.streak, false)
	end
	if ok and typeof(result) == "table" and result.ok then
		lobbyUI.animateChest()
		home.celebrate({ chest = true, streak = result.streak, name = string.format("Día %d de tu racha", result.streak), reward = result.reward })
	elseif ok and typeof(result) == "table" then
		lobbyUI.lobbyToast(string.format("Ya abriste el cofre hoy (racha de %d). ¡Vuelve mañana!", result.streak or 0))
	end
end

-- (16/11/2026) La regla del desafío, corta, para el sello rojo del diario v4
-- (las frases de Daily.RULES no caben): "SIN CONTINUAR", "14 DIAMANTES",
-- "3 CORONAS", "7+ DIAMANTES".
function lobbyUI.shortRule(rule)
	rule = tostring(rule or "")
	local n = rule:match("(%d+) diamantes")
	if rule:find("sin continuar") then
		return "SIN CONTINUAR"
	elseif rule:find("al menos") and n then
		return n .. "+ DIAMANTES"
	elseif n then
		return n .. " DIAMANTES"
	elseif rule:find("coronas") then
		return (rule:match("(%d+) coronas") or "3") .. " CORONAS"
	end
	return string.upper(rule)
end

function lobbyUI.openDaily()
	local ok, info = pcall(function()
		return Remotes:WaitForChild("GetDaily"):InvokeServer()
	end)
	if not ok or typeof(info) ~= "table" or not info.levelId then
		lobbyUI.lobbyToast("Hoy no hay desafío")
		return
	end
	-- (16/11/2026) EL DIARIO v4 (diseño de Grok, DiarioV4): el desafío de
	-- hoy, el top 5 de hoy y el cofre con su racha, con los datos de
	-- GetDaily. Si falla, sigue el panel de antes.
	local shownV4 = pcall(function()
		local KitV4 = Modules:WaitForChild("KitV4")
		local Diario = require(KitV4:WaitForChild("DiarioV4"))
		local Daily = require(Modules:WaitForChild("Daily"))
		local top = {}
		for _, r in ipairs(info.top or {}) do
			table.insert(top, { nombre = r.name or "?", marca = string.format("%d pts", r.score or 0) })
		end
		local layer = require(script.Parent:WaitForChild("LobbyGames")).v4Layer()
		pcall(lobbyUI.chestStreak, info.streak, info.chestReady)
		Diario.abrir(layer, {
			desafio = {
				nivel = info.levelName or "", n = "", regla = lobbyUI.shortRule(info.rule),
				premio = info.done and 0 or (info.reward or 0),
				mejor = info.myBest and string.format("%d pts", info.myBest) or nil,
			},
			top = top,
			yo = player.DisplayName,
			racha = info.streak or 0,
			cofreListo = info.chestReady == true,
			finDelDia = (Daily.day() + 1) * 86400,
			regalos = Daily.CHEST,
		}, {
			jugar = function()
				Diario.cerrar()
				local okLevel, lvl = pcall(Chart.getLevel, info.levelId)
				if okLevel and state == "lobby" then
					openWorld(lvl.world or lvl.theme or Config.defaultTheme, info.levelId)
				end
			end,
			abrirCofre = function()
				Diario.cerrar()
				lobbyUI.openChest()
			end,
			nuevoDia = function()
				task.delay(1, lobbyUI.openDaily)
			end,
		})
	end)
	if shownV4 then
		return
	end
	if not lobbyUI.daily then
		local panel = UI.panel(gui, { name = "DailyPanel", size = UDim2.new(0, 420, 0, 0), anchor = Vector2.new(0.5, 0.5), position = UDim2.new(0.5, 0, 0.5, 0), padding = 18, paddingX = 22, radius = 22, transparency = 0 })
		panel.AutomaticSize = Enum.AutomaticSize.Y
		panel.ZIndex = 25
		UI.list(panel, 8)
		UI.text(panel, { text = "DESAFÍO DIARIO", size = 26, font = UI.font.display, tone = "accent", order = 1, height = 32 })
		local level = UI.text(panel, { size = 20, font = UI.font.display, order = 2, height = 26 })
		local rule = UI.text(panel, { size = 15, font = UI.font.bold, tone = "inkSoft", order = 3, height = 40, wrap = true })
		local reward = UI.text(panel, { size = 15, font = UI.font.bold, tone = "success", order = 4, height = 22 })
		local chest = UI.text(panel, { size = 13, tone = "inkDim", order = 5, height = 34, wrap = true })
		-- La tabla de hoy: los 5 mejores y tus puntos.
		local board = UI.text(panel, { size = 14, font = UI.font.bold, tone = "ink", order = 6, height = 0, wrap = true, align = "Left" })
		board.AutomaticSize = Enum.AutomaticSize.Y
		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1
		row.Size = UDim2.new(1, 0, 0, 46)
		row.LayoutOrder = 7
		row.Parent = panel
		UI.list(row, 10, true)
		local play = UI.button(row, { text = "Jugar", size = 18, font = UI.font.display, role = "primary", order = 1, width = UDim2.new(0.5, -5, 1, 0), radius = 16 })
		UI.button(row, { text = "Cerrar", size = 16, order = 2, width = UDim2.new(0.5, -5, 1, 0), radius = 16, onClick = function()
			panel.Visible = false
		end })
		lobbyUI.daily = { panel = panel, level = level, rule = rule, reward = reward, chest = chest, play = play, board = board }
		play.MouseButton1Click:Connect(function()
			panel.Visible = false
			local id = lobbyUI.daily.levelId
			local okLevel, lvl = pcall(Chart.getLevel, id)
			if okLevel and state == "lobby" then
				openWorld(lvl.world or lvl.theme or Config.defaultTheme, id)
			end
		end)
	end
	pcall(lobbyUI.chestStreak, info.streak, info.chestReady)
	local d = lobbyUI.daily
	d.levelId = info.levelId
	d.level.Text = info.levelName
	d.rule.Text = info.rule
	d.reward.Text = info.done and "✓ Cumplido hoy · vuelve mañana por otro" or string.format("Premio: ♪ %d notas", info.reward or 0)
	d.chest.Text = info.chestReady and string.format("🎁 El cofre de la plaza te espera (♪ %d, racha %d).", info.chestReward or 0, info.streak or 0)
		or string.format("🎁 Cofre abierto hoy · racha de %d día%s.", info.streak or 0, info.streak == 1 and "" or "s")
	local lines = { "🏆 Los mejores de hoy" }
	local medals = { "🥇", "🥈", "🥉", "4.", "5." }
	for i, r in ipairs(info.top or {}) do
		table.insert(lines, string.format("%s  %s  ·  %d", medals[i] or (i .. "."), r.me and (r.name .. " (tú)") or r.name, r.score or 0))
	end
	if #lines == 1 then
		table.insert(lines, "Nadie todavía. ¡Sé el primero!")
	end
	if info.myBest then
		table.insert(lines, string.format("Tus mejores puntos hoy: %d", info.myBest))
	end
	table.insert(lines, "Puntos: diamantes ×10, coronas ×30 y hasta 100 por precisión.")
	d.board.Text = table.concat(lines, "\n")
	d.panel.Visible = true
	UI.pop(d.panel, 1.06)
end

home.lineButton.MouseButton1Click:Connect(function()
	local id = shown()[selectedIndex]
	if state == "menu" and id then
		home.shop.onClose = nil
		home.shop.open("pick", {
			subtitle = Chart.getLevel(id).name,
			onPlay = function()
				if state == "menu" then
					loadLevel(id)
				end
			end,
		})
	end
end)

-- Sin aviso de "conectando": la pantalla de carga cubre este momento.

task.spawn(function()
	local ok, result = pcall(function()
		return getProgress:InvokeServer()
	end)
	if ok and typeof(result) == "table" then
		progress = result
		home.wallet = home.Skins.wallet(result._wallet)
		if typeof(result._settings) == "table" then
			if typeof(result._settings.guide) == "boolean" then
				settings.guide = result._settings.guide
			end
			if typeof(result._settings.music) == "number" then
				settings.music = math.clamp(result._settings.music, 0, 1)
			end
			if typeof(result._settings.offset) == "number" then
				settings.offset = math.clamp(result._settings.offset, 0, 0.3)
				home.refreshCalibrate()
			end
			if typeof(result._settings.dark) == "boolean" then
				settings.dark = result._settings.dark
				home.applyDark()
			end
			local s0 = result._settings
			if s0.shadows == "off" or s0.shadows == "soft" or s0.shadows == "sharp" then
				settings.shadows = s0.shadows
			end
			if typeof(s0.bloom) == "boolean" then
				settings.bloom = s0.bloom
			end
			if typeof(s0.fps) == "boolean" then
				settings.fps = s0.fps
			end
			if s0.calidad == "auto" or s0.calidad == "baja" or s0.calidad == "media" or s0.calidad == "alta" then
				settings.calidad = s0.calidad
			end
			if pauseUI.p5 then
				pauseUI.p5.aplicarGraficos(settings)
			end
		end
		sfx.applyMusic()
	end
	refreshGuideButton()
	home.applyDark()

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
				home.registerLevel(entry.id)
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
		if home.homeFrame.Visible then
			selectedIndex = math.clamp(selectedIndex, 1, math.max(#shown(), 1))
			home.refreshStage()
		end
	end
	refreshOfficials()

	-- Jugar un nivel del editor (la lista del editor y el panel Revisar).
	function home.playEditorLevel(id, lvl)
		Chart.register(id, lvl)
		home.registerLevel(id)
		worldFilter = nil
		for i, existing in ipairs(levelOrder) do
			if existing == id then
				selectedIndex = i
			end
		end
		loadLevel(id)
	end

	if home.editorTab then
		home.editorHome = EditorHome.build(home.editorTab, {
			UI = UI, Config = Config, Chart = Chart, LevelData = LevelData,
			ShareCode = require(Modules:WaitForChild("ShareCode")),
			Submissions = require(Modules:WaitForChild("Submissions")),
			remotes = editorRemotes,
			-- Lo oficial es solo de los duenos (el servidor tambien lo mira).
			canMarkOfficial = require(Modules:WaitForChild("EditorAccess")).canMarkOfficial(Players.LocalPlayer.UserId),
			template = function()
				local id = shown()[selectedIndex]
				return id and Chart.getLevel(id) or nil
			end,
			play = home.playEditorLevel,
			onOfficialsChanged = refreshOfficials,
			edit = openLevelEditor,
		})
	end

	--[[
		(16/11/2026) LOS MENÚS v3 del dueño (MenusV3: Niveles, Récords,
		Comunidad, Perfil y Editor como escenario ilustrado), ENCIMA del
		menú de siempre: home.showTab los abre; al irse del menú (jugar, la
		plaza, el editor) se cierran. Lo que no tienen (Pistas, abrir un
		código, enviar a revisión, calibrar...) lleva al de siempre en esa
		pestaña (home.v3Off hasta que se sale del menú).
	]]
	pcall(function()
		home.v3 = require(script.Parent:WaitForChild("MenusV3")).build({
			Chart = Chart, LevelData = LevelData, remotes = editorRemotes,
			ShareCode = require(Modules:WaitForChild("ShareCode")),
			isEditor = home.editorTab ~= nil,
			canMarkOfficial = require(Modules:WaitForChild("EditorAccess")).canMarkOfficial(Players.LocalPlayer.UserId),
			levels = function()
				return shown()
			end,
			index = function()
				return selectedIndex
			end,
			setIndex = function(i)
				selectedIndex = i
				pcall(home.levelSelect.refresh)
			end,
			progressOf = progressOf,
			lengthOf = function(lvl)
				return World.lengthOf(lvl)
			end,
			authorOf = function(id)
				return levelAuthors[id]
			end,
			worldLabel = function(worldId)
				for _, w in ipairs(Lobby.WORLDS) do
					if w.id == worldId then
						return w.label
					end
				end
				return nil
			end,
			bestRun = function(id, onLoaded)
				local cached = bestRuns[id]
				if cached == nil and home.ghostAsked[id] and onLoaded then
					-- ya lo está pidiendo el menú de siempre: avisar cuando llegue
					task.spawn(function()
						local t0 = os.clock()
						while bestRuns[id] == nil and os.clock() - t0 < 15 do
							task.wait(0.25)
						end
						if bestRuns[id] ~= nil then
							onLoaded()
						end
					end)
				elseif cached == nil and not home.ghostAsked[id] then
					home.ghostAsked[id] = true
					task.spawn(function()
						local ok, run = pcall(function()
							return getGhost:InvokeServer(id)
						end)
						home.ghostAsked[id] = nil
						bestRuns[id] = (ok and run) or false
						if onLoaded then
							onLoaded()
						end
					end)
				end
				return cached
			end,
			locked = function(id)
				if shown()[selectedIndex] ~= id then
					return false
				end
				pcall(home.levelSelect.refresh)
				return home.levelSelect.locked == true
			end,
			play = function()
				home.onPlay()
			end,
			guideOn = function()
				return settings.guide == true
			end,
			toggleGuide = function()
				toggleGuide()
			end,
			music = function()
				return settings.music or 0
			end,
			setMusic = function(v)
				onMusicChanged(v)
				pcall(function()
					pauseUI.music:Set(v)
				end)
				pcall(function()
					home.profileMusic:Set(v)
				end)
			end,
			openLine = function(g)
				g.Enabled = false
				home.openPicker()
				task.spawn(function()
					task.wait(0.4)
					while home.picker and home.picker.isOpen() do
						task.wait(0.25)
					end
					if home.homeFrame.Visible and not home.v3Off then
						g.Enabled = true
					end
				end)
			end,
			plaza = function()
				if state == "menu" then
					local world = worldFilter
					lobbyUI.withCurtain(Lobby.themeFor(settings.dark).fog, function()
						enterLobby(world)
					end)
				end
			end,
			openOld = function(tab)
				home.v3Off = true
				home.showTab(tab)
			end,
			-- Las Pistas (Niveles v3): lo mismo que el mapa de LevelSelect
			pista = function()
				return (worldFilter and string.sub(worldFilter, 1, 6) == "pista:") and string.sub(worldFilter, 7) or nil
			end,
			setPista = function(id)
				worldFilter = id and ("pista:" .. id) or nil
				selectedIndex = 1
				pcall(home.levelSelect.refresh)
			end,
			pistaOpen = function(id)
				if home.Skins.isTester(player.UserId) then
					return true
				end
				return require(Modules:WaitForChild("Pistas")).open(progress, id)
			end,
			buyPista = function(id)
				local ok, result = pcall(function()
					return Remotes:WaitForChild("BuyPista"):InvokeServer(id)
				end)
				if ok and typeof(result) == "table" and result.ok then
					progress._pistas = result.pistas
					home.wallet.notas = result.notas
				end
				return ok and result or nil
			end,
			-- (18/11/2026) los cubos: un intento de un nivel de una Pista cerrada
			cubes = function()
				return player:GetAttribute("Cubos") or 0
			end,
			cubePrice = function()
				return require(Modules:WaitForChild("Economy")).CUBE_PRICE
			end,
			useCube = function(id)
				local ok, result = pcall(function()
					return Remotes:WaitForChild("UseCube"):InvokeServer(id)
				end)
				return ok and result or nil
			end,
			buyCube = function()
				local ok, result = pcall(function()
					return Remotes:WaitForChild("BuyCube"):InvokeServer()
				end)
				if ok and typeof(result) == "table" and result.ok then
					home.wallet.notas = result.notas
				end
				return ok and result or nil
			end,
			fastPass = function(kind)
				local fast = Config.fastPass or {}
				local productId = fast[kind] or 0
				if productId == 0 then
					return false
				end
				pcall(function()
					game:GetService("MarketplaceService"):PromptProductPurchase(player, productId)
				end)
				return true
			end,
			-- Más ajustes (Perfil v3)
			offsetMs = function()
				return math.floor((settings.offset or 0) * 1000 + 0.5)
			end,
			darkOn = function()
				return settings.dark == true
			end,
			toggleDark = function()
				settings.dark = not settings.dark
				home.applyDark()
				setSettings:FireServer(settings)
			end,
			calibrate = function(g)
				-- el panel de calibrar sale ENCIMA del menú v3 (en su propia
				-- capa), con un velo: detrás se sigue viendo el diseño nuevo
				home.calibrarEncima((g.DisplayOrder or 10) + 2)
			end,
			-- (18/11/2026) "Más ajustes" abre los Ajustes v5
			ajustesV5 = function(alCerrar)
				pauseUI.ajustes("audio", alCerrar)
			end,
			story = function()
				if state == "menu" then
					local world = worldFilter
					lobbyUI.withCurtain(Lobby.themeFor(settings.dark).fog, function()
						enterLobby(world)
						task.delay(0.8, function()
							lobbyUI.playStory(false)
						end)
					end)
				end
			end,
			edit = openLevelEditor,
			playEditor = home.playEditorLevel,
			onOfficialsChanged = refreshOfficials,
			refreshProgress = function()
				local ok, result = pcall(function()
					return getProgress:InvokeServer()
				end)
				if ok and typeof(result) == "table" then
					progress = result
				end
			end,
			profile = function()
				local Achievements = require(Modules:WaitForChild("Achievements"))
				local data = table.clone(progress)
				data._wallet = home.wallet
				local st = Achievements.stats(data, Config.currentLevel)
				local unlocked = 0
				for _, def in ipairs(Achievements.LIST) do
					if typeof(progress._achievements) == "table" and progress._achievements[def.id] == true then
						unlocked += 1
					end
				end
				local done, gems = 0, 0
				for _, levelId in ipairs(levelOrder) do
					local entry = progressOf(levelId)
					if entry.done then
						done += 1
					end
					gems += entry.diamonds
				end
				local daily = typeof(progress._daily) == "table" and progress._daily or {}
				local t = require(Modules:WaitForChild("Titles")).byId(player:GetAttribute("Title") or "")
				local titulo = t and t.text or "Sin título"
				titulo = titulo:gsub("[^%w%sáéíóúñÁÉÍÓÚÑ]", ""):gsub("^%s+", ""):gsub("%s+$", "")
				return {
					logros = string.format("%d/%d", unlocked, #Achievements.LIST),
					coronas = st.crowns or 0, diamantes = gems, fama = Achievements.fame(st),
					partidas = st.runs or 0, completadas = st.finishes or 0, caidas = st.deaths or 0,
					notas = st.notasEarned or 0, titulo = titulo,
					hechos = done, total = #levelOrder,
					racha = typeof(daily.streak) == "number" and daily.streak or 0,
				}
			end,
		})
		home.showTabOld = home.showTab
		function home.showTab(name)
			home.showTabOld(name)
			if home.v3 and not home.v3Off and home.homeFrame.Visible then
				home.v3.open(name)
			end
		end
		home.homeFrame:GetPropertyChangedSignal("Visible"):Connect(function()
			if not home.homeFrame.Visible then
				home.v3Off = false
				home.v3.close()
			end
		end)
	end)

	-- Siempre se empieza en la plaza. (Aqui habia dos atajos de desarrollo
	-- del modelo viejo: abrir el editor de toques con un nivel, y la vista
	-- previa que pedia el plugin de Studio desde un segundo de la ruta. Los
	-- dos dependian de la ruta y se retiraron con ella.)
	enterLobby(nil)

	-- La pantalla de carga (ReplicatedFirst/Loading) espera esta senal para
	-- retirarse: detras ya hay un menu armado, no una pantalla negra.
	player:SetAttribute("DancingLineReady", true)

	-- La bienvenida: cuando la pantalla de carga se retira, tu personaje te
	-- saluda con un letrero (Welcome). Una vez por sesion.
	task.spawn(function()
		local waited = 0
		-- la carga ya no se salta sola (botón ENTRAR): se espera lo que haga falta
		while player:GetAttribute("LoadingDone") ~= true and waited < 900 do
			waited += task.wait(0.2)
		end
		if state == "lobby" then
			-- (13/11/2026) La primera vez, el prólogo de la historia en vez de
			-- la bienvenida (ver lobbyUI.playStory).
			local story = typeof(progress._story) == "table" and progress._story or nil
			if not (story and story.prologue == true) then
				lobbyUI.playStory(false)
			else
				require(script.Parent:WaitForChild("Welcome")).show(player:WaitForChild("PlayerGui"), { welcome = sfx.welcome })
			end
		end
	end)
end)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end

	if input.KeyCode == Enum.KeyCode.M
		and (state == "ready" or state == "dead" or state == "won") then
		showMenu()
		return
	end

	-- G enciende o apaga la guia, pero solo desde el menu: jugando no se toca.
	if input.KeyCode == Enum.KeyCode.G and home.homeFrame.Visible then
		toggleGuide()
		return
	end

	-- En la plaza: X del mando abre Jugar.
	if state == "lobby" then
		if input.KeyCode == Enum.KeyCode.ButtonX then
			openHome("niveles")
			return
		end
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
