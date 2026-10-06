--[[
	Editor
	El editor de niveles dentro del juego (Bloque 2, E2): la version 3D del
	editor de Geometry Dash, adaptada a la linea. Camara libre, rejilla y
	capas de altura, catalogo de piezas basicas, colocar, seleccionar, mover,
	rotar, escalar, propiedades, borrar, deshacer/rehacer, copiar/pegar,
	guardar y probar.

	Como funciona por dentro: el nivel (LevelData) se construye como un Model
	en el Workspace y TODO se edita sobre las instancias; los datos se
	vuelven a derivar de las instancias al guardar (LevelData.objectsFromModel)
	y en cada punto de deshacer (una foto de los datos). Asi no hay que
	mantener sincronizados datos e instancias a mano, y los atributos de
	Stage (animaciones, solido, suelo...) viajan solos.

	La linea de tiempo (E4): abajo hay un cursor de tiempo con la cancion.
	Un marcador ensena donde esta la linea en ese segundo y el escenario se
	coloca como se veria entonces (Stage.update sobre las mismas
	instancias). Antes de cualquier edicion o foto, todo vuelve a su pose
	neutra (Stage.reset) y despues se vuelve a registrar: asi lo que se
	edita y lo que se guarda es siempre la pose base, nunca la animada.

	Se abre con Editor.start(ctx) y se cierra con Editor.stop(). Mientras
	esta abierto, el juego (LineClient) esta en estado "editing" y no toca
	nada: el editor tiene su propia camara, su propio input y su interfaz.

	Las partes (una por responsabilidad; cada una solo usa las de arriba):
	  Common      medidas de la interfaz, aviso de errores, utilidades
	  Catalog     piezas, materiales, animaciones con su nombre
	  Workshop    el taller: lienzo infinito, su luz y su clima
	  Scene       el nivel (tema, duracion), escenario, etiquetas, rejilla
	  Timeline    cursor de la cancion, pose del escenario, camara del juego
	  FreeCamera  camara libre y raycast del mouse
	  Selection   objetos, pivotes y seleccion
	  History     deshacer / rehacer
	  Actions     colocar, transformar, pintar, animar, copiar, guardar
	  Rhythm      la cancion, el tempo, las marcas de golpe, metronomo
	  Layers      ocultar, aislar y bloquear piezas (solo en la sesion)
	  Channels    canales de color: cambiar un color cambia todas sus piezas
	  Motion      grabar fotogramas clave (posar y guardar)
	  Arrange     repetir, alinear, repartir, reflejar, elegir, a la linea
	  Gizmo       mover, girar y cambiar el tamano con el raton
	  Tour        la guia paso a paso (boton Guia): marca cada herramienta
	  Playtest    probar dentro del editor, sin salir (como Geometry Dash)
	  Walk        construir andando o volando con tu personaje (como TPT2)
	  QuickBar    la barra junto a la pieza: ↻ ▼ ▲ altura pasos Se pisa ✕ ✓
	  Interface   la interfaz (buildUI)
	  Input       el frame, el teclado y el raton
	  init        (este archivo) abrir y cerrar

	El estado del editor abierto es una sola tabla, S. Al abrir, init se la
	da a cada parte (bind) y al cerrar se la quita; asi todas ven el mismo
	estado sin pasarlo de mano en mano.

	Controles:
	  (Con tu personaje, que es como se abre: WASD o la palanca te mueven,
	  Espacio salta, Shift corre, clic derecho gira la camara y la rueda la
	  aleja mucho. J vuela: Espacio sube, Ctrl baja. Las teclas de camara
	  de abajo valen en "Camara" libre; G la pone y encuadra el nivel.)
	  Clic izquierdo      colocar (Construir) / seleccionar (Editar) / borrar (Borrar)
	  Arrastrar          al construir, pinta una pieza por celda (un solo deshacer)
	  C                   la capa salta a la cara que señala el raton
	  X                   el siguiente paso de rejilla
	  Y (mantenida)       borrar sin cambiar de modo
	  Shift + clic        sumar a la seleccion
	  Clic derecho + mover  orbitar la camara
	  Rueda               acercar / alejar
	  W A S D             desplazar la camara      Q / E  girar 45 grados
	  I / O               subir / bajar la camara  Shift  mas rapido
	  Flechas             mover la seleccion un paso     Re Pag / Av Pag  subir / bajar
	  R                   rotar 90 grados               T  volcar 90 grados
	  Supr                borrar la seleccion           F  centrar en la seleccion
	  Ctrl+Z / Ctrl+Y     deshacer / rehacer            Ctrl+C / Ctrl+V  copiar / pegar
	  Ctrl+S              guardar                       Esc  soltar la seleccion
	  Espacio             reproducir / pausar la cancion desde el cursor
	  , / .               cursor a la marca anterior / siguiente
	  P / Shift+P         probar aqui desde el INICIO / desde el ultimo checkpoint
	  G                   ver el nivel entero          H    plegar el dock
]]

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Config = require(Modules:WaitForChild("Config"))
local UI = require(script.Parent:WaitForChild("UI"))
local camera = workspace.CurrentCamera

-- Las partes del editor, en el orden en que se apoyan unas en otras.
local Common = require(script:WaitForChild("Common"))
local Catalog = require(script:WaitForChild("Catalog"))
local Workshop = require(script:WaitForChild("Workshop"))
local Scene = require(script:WaitForChild("Scene"))
local Timeline = require(script:WaitForChild("Timeline"))
local FreeCamera = require(script:WaitForChild("FreeCamera"))
local Selection = require(script:WaitForChild("Selection"))
local History = require(script:WaitForChild("History"))
local Actions = require(script:WaitForChild("Actions"))
local Rhythm = require(script:WaitForChild("Rhythm"))
local Layers = require(script:WaitForChild("Layers"))
local Channels = require(script:WaitForChild("Channels"))
local Motion = require(script:WaitForChild("Motion"))
local Arrange = require(script:WaitForChild("Arrange"))
local Gizmo = require(script:WaitForChild("Gizmo"))
local Tour = require(script:WaitForChild("Tour"))
local Playtest = require(script:WaitForChild("Playtest"))
local Walk = require(script:WaitForChild("Walk"))
local QuickBar = require(script:WaitForChild("QuickBar"))
local Interface = require(script:WaitForChild("Interface"))
local Input = require(script:WaitForChild("Input"))

local deepCopy = Common.deepCopy
local guard = Common.guard
local findItem = Catalog.findItem
local buildGrid = Scene.buildGrid
local buildLevel = Scene.buildLevel
local rebuildScene = Scene.rebuildScene
local applyFog = Timeline.applyFog
local setTime = Timeline.setTime
local frameLevel = FreeCamera.frameLevel
local collectData = Actions.collectData
local save = Actions.save
local buildUI = Interface.buildUI
local onInputBegan = Input.onInputBegan
local onInputChanged = Input.onInputChanged
local onInputEnded = Input.onInputEnded
local step = Input.step

local Editor = {}

-- Lo copiado sobrevive a cerrar el editor: se puede pegar en otro nivel.
local lastClipboard = nil

local S = nil

-- Cada parte del editor ve el mismo estado: se lo damos al abrir y se
-- lo quitamos al cerrar.
local function bindAll(state)
	Common.bind(state)
	Workshop.bind(state)
	Scene.bind(state)
	Timeline.bind(state)
	FreeCamera.bind(state)
	Selection.bind(state)
	History.bind(state)
	Actions.bind(state)
	Rhythm.bind(state)
	Layers.bind(state)
	Channels.bind(state)
	Motion.bind(state)
	Arrange.bind(state)
	Gizmo.bind(state)
	Tour.bind(state)
	Playtest.bind(state)
	Walk.bind(state)
	QuickBar.bind(state)
	Interface.bind(state)
	Input.bind(state)
end

----------------------------------------------------------------------
-- Abrir y cerrar
----------------------------------------------------------------------

--[[
	ctx: { id, data, remotes = { save }, onExit(), onPlay(id, data),
	       view = lo que devolvio Editor.view() al cerrar, para volver al
	       mismo sitio (camara, capa, rejilla, pieza, modo) despues de probar }
]]
function Editor.start(ctx)
	if S then
		Editor.stop()
	end
	local view = ctx.view or {}
	S = {
		ctx = ctx,
		id = ctx.id,
		data = deepCopy(ctx.data),
		-- "route" (pintar el camino) ya no existe: quien volvia de ahi entra a Construir.
		mode = (view.mode and view.mode ~= "route") and view.mode or "build",
		step = view.step or 2,
		layer = view.layer or 0,
		yaw = view.yaw or 0,
		color = view.color or Color3.fromRGB(242, 244, 248),
		material = view.material or "SmoothPlastic",
		piece = nil,
		selected = {},
		boxes = {},
		undo = {},
		redo = {},
		clipboard = view.clipboard or lastClipboard,
		-- Al volver de probar sin poder guardar, siguen habiendo cambios.
		dirty = view.dirty == true,
		-- Lo que recorrio la linea en la ultima prueba (ver Playtest): sigue
		-- ahi al volver de probar en el juego.
		lastRun = view.lastRun,
		cam = view.cam and deepCopy(view.cam) or { target = Vector3.new(20, 0, 20), yaw = math.rad(225), pitch = math.rad(40), distance = 70 },
		connections = {},
		time = view.time or 0,
		playing = false,
		stageDirty = true,
		-- El gizmo de Editar: "move", "rotate", "resize" o false (ninguno).
		gizmo = view.gizmo == nil and "move" or view.gizmo,
		-- Ritmo: a que se pegan las marcas (0 no, 1 beat, 2 medio, 4 cuarto).
		rhythmSub = view.rhythmSub or 2,
		-- Ctrl+Shift+1..4: posiciones de camara guardadas.
		camSlots = view.camSlots and deepCopy(view.camSlots) or {},
		follow = view.follow == true,
		playerView = view.playerView == true,
		-- El taller: el lienzo de baldosas y el clima (ver Workshop). No son
		-- parte del nivel, solo de como se trabaja.
		showCanvas = view.showCanvas ~= false,
		weather = view.weather or "nada",
		-- La rejilla de lineas de antes: apagada. El cursor es la huella de
		-- la pieza (ver Scene.updateCursor).
		showPlane = view.showPlane == true,
		-- Como te mueves: con tu personaje ("walk"/"fly") o con la camara
		-- libre ("free"). Se abre andando, como en Theme Park Tycoon 2.
		view = view.view or "walk",
		-- Cuanto gira cada vez (QuickBar): 90, 45, 15 o 5 grados.
		rotStep = view.rotStep or 90,
	}
	bindAll(S)
	S.setView = Walk.setView
	-- Las copias del cuentagotas se marcan al ponerlas (Actions).
	S.markJudged = Scene.markJudged
	S.reapplyLayers = Layers.apply
	-- Scene la necesita al montar el nivel (Theme.apply deja la niebla
	-- del juego); se pasa asi para no atar Scene a Timeline.
	S.applyFog = applyFog
	if view.pieceId then
		S.piece = findItem(view.pieceId)
	end
	S.category = view.category
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = 60

	-- La cancion del nivel, para la linea de tiempo (si el nivel tiene).
	S.musicVolume = Config.musicVolume
	Rhythm.setSong(S.data.meta.audioId, true)

	-- La herramienta tiene piel propia (oscura y neutra): si siguiera al
	-- tema del nivel, con un nivel claro seria una pared de blanco.
	UI.setEditorSkin(true)

	-- El taller va PRIMERO: apaga la plaza y pone su luz antes de que se vea
	-- nada, asi no se asoma el lobby ni medio frame.
	Workshop.open()
	buildLevel()
	rebuildScene()
	buildGrid()
	buildUI()
	setTime(S.time)
	applyFog()
	-- Sin vista guardada, se abre viendo el nivel entero: nadie quiere
	-- empezar mirando un descampado.
	if not view.cam then
		frameLevel()
	end
	-- Tu personaje (lo pone el servidor al entrar, ver LobbyService) aparece
	-- en el nivel, donde mira la camara.
	Walk.open()

	-- Todo lo que corre por evento va envuelto: un fallo en un frame no
	-- puede dejar la herramienta muerta sin decir nada.
	table.insert(S.connections, RunService.RenderStepped:Connect(guard("el dibujado", step)))
	table.insert(S.connections, UserInputService.InputBegan:Connect(guard("una acción", onInputBegan)))
	table.insert(S.connections, UserInputService.InputChanged:Connect(guard("el ratón", onInputChanged)))
	table.insert(S.connections, UserInputService.InputEnded:Connect(guard("soltar el ratón", onInputEnded)))

	-- Autoguardado cada dos minutos si hay cambios.
	table.insert(S.connections, task.spawn(function()
		while S do
			task.wait(120)
			if S and S.dirty then
				save(S.status)
			end
		end
	end))
end

function Editor.stop()
	if not S then
		return
	end
	for _, c in ipairs(S.connections) do
		if typeof(c) == "RBXScriptConnection" then
			c:Disconnect()
		elseif typeof(c) == "thread" then
			pcall(task.cancel, c)
		end
	end
	if S.sound then S.sound:Destroy() end
	Walk.close()
	-- Devuelve la plaza como estaba y se lleva el lienzo y el clima.
	Workshop.close()
	if S.scene then S.scene:Destroy() end
	if S.grid then S.grid:Destroy() end
	Tour.stop(true)
	Playtest.stop("detenida")
	if S.lastPlaytest then
		S.lastPlaytest:Destroy()
		S.lastPlaytest = nil
	end
	if S.gui then S.gui:Destroy() end
	lastClipboard = S.clipboard
	S = nil
	bindAll(nil)
	-- Al salir, los menus del juego vuelven a los colores del nivel.
	UI.setEditorSkin(false)
end

function Editor.isOpen()
	return S ~= nil
end

-- Donde estabas: para reabrir el editor en el mismo sitio tras probar.
function Editor.view()
	if not S then
		return nil
	end
	return {
		cam = deepCopy(S.cam),
		mode = S.mode,
		step = S.step,
		layer = S.layer,
		yaw = S.yaw,
		color = S.color,
		material = S.material,
		pieceId = S.piece and S.piece.id or nil,
		category = S.category,
		lastRun = S.lastRun,
		clipboard = S.clipboard,
		time = S.time,
		gizmo = S.gizmo or false,
		dirty = S.dirty == true,
		rhythmSub = S.rhythmSub,
		camSlots = S.camSlots and deepCopy(S.camSlots) or nil,
		follow = S.follow,
		playerView = S.playerView,
		showCanvas = S.showCanvas,
		weather = S.weather,
		showPlane = S.showPlane,
		view = S.view,
		rotStep = S.rotStep,
	}
end

-- Que datos tiene ahora mismo (para probar sin cerrar).
function Editor.currentData()
	return S and collectData() or nil
end

return Editor
