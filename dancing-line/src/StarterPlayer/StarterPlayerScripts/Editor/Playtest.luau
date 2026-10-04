--[[
	Playtest
	Probar SIN salir del editor, como en Geometry Dash: la interfaz se
	esconde (queda una barra con Detener), la camara pasa a la del juego y
	juegas desde el segundo del cursor con lo que hay ahora mismo en la
	escena (sin guardar). Clic, toque, Espacio o ↑ giran; Esc para.

	Se juzga igual que en el juego (World: salirse del terreno, chocar con
	un obstaculo o con un solido del escenario). Al morir o terminar, el
	editor vuelve tal como estaba con el cursor un poco antes de donde
	moriste, la camara mirando ahi, y la linea que hiciste se queda
	dibujada (y una marca roja donde moriste) para ver que paso. Esa linea
	se borra en la proxima prueba o al salir del editor.

	No cuenta como corrida, no da notas ni verifica: para eso esta Probar,
	que juega en el juego de verdad. La velocidad de prueba (1x / 0.75x /
	0.5x) vale tambien aqui.

	Parte del editor (ver Editor/init.luau).
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Chart = require(Modules:WaitForChild("Chart"))
local World = require(Modules:WaitForChild("World"))
local Stage = require(Modules:WaitForChild("Stage"))
local Track = require(Modules:WaitForChild("Track"))
local Theme = require(Modules:WaitForChild("Theme"))
local GameCamera = require(Modules:WaitForChild("GameCamera"))
local LevelData = require(Modules:WaitForChild("LevelData"))
local Config = require(Modules:WaitForChild("Config"))
local UI = require(script.Parent.Parent:WaitForChild("UI"))

local Timeline = require(script.Parent:WaitForChild("Timeline"))
local FreeCamera = require(script.Parent:WaitForChild("FreeCamera"))
local Actions = require(script.Parent:WaitForChild("Actions"))

local camera = workspace.CurrentCamera

local Playtest = {}

local S = nil
function Playtest.bind(state)
	S = state
end

local run = nil

function Playtest.isRunning()
	return run ~= nil
end

--[[
	A que altura se dibuja la linea. Ya no es una constante: los impulsos la
	dejan en plataformas mas altas o mas bajas (ver World.baseYAt), y la
	estela tiene que quedarse donde esta el suelo, no a ras del cero.
]]
local function lineY(t)
	local base = run and World.baseYAt(run.world.jumps, t or run.lastT or 0) or 0
	return (S.surface or 0) + base + Config.lineHeight / 2
end

-- Un tramo nuevo de la linea, con la misma regla de esquina del juego: el
-- que termina se queda con el cubo de la esquina y el nuevo arranca detras.
local function newSegment(at, dir, first)
	local half = Config.lineWidth / 2
	run.segStart = first and (at - dir * half) or (at + dir * half)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.Material = Enum.Material.SmoothPlastic
	p.Color = run.color
	p.Size = Vector3.new(Config.lineWidth, Config.lineHeight, Config.lineWidth)
	p.CFrame = CFrame.new(at.X, lineY(), at.Z)
	p.Parent = run.folder
	run.seg = p
end

local function updateSegment(pos)
	local dir = run.dir
	local half = Config.lineWidth / 2
	local front = pos + dir * half
	local len = math.max((front - run.segStart):Dot(dir), 0.05)
	local mid = run.segStart + dir * (len / 2)
	local w, h = Config.lineWidth, Config.lineHeight
	run.seg.Size = math.abs(dir.X) > 0.5 and Vector3.new(len, h, w) or Vector3.new(w, h, len)
	run.seg.CFrame = CFrame.new(mid.X, lineY(), mid.Z)
end

--[[
	EL VUELO (impulsos). Como en el original: al pasar por un impulso sale
	volando SOLO EL CUBO —la estela se queda donde despegó— y al aterrizar
	el camino sigue creciendo desde ahí, normal.
]]
local function flyer()
	if not run.flyer then
		local p = Instance.new("Part")
		p.Name = "Flyer"
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.Material = Enum.Material.SmoothPlastic
		p.Color = run.color
		p.Size = Vector3.new(Config.lineWidth, Config.lineHeight, Config.lineWidth)
		p.Parent = run.folder
		run.flyer = p
	end
	return run.flyer
end

local function updateFlight(pos, t)
	local volando = World.jumpAt(run.world.jumps, t) ~= nil
	if volando and not run.flying then
		-- Despega: el tramo de suelo se queda como estaba.
		run.flying = true
	elseif not volando and run.flying then
		-- Aterriza: desde aqui el camino sigue creciendo, y a la altura
		-- donde lo haya dejado el impulso (puede ser una plataforma).
		run.flying = false
		run.segStart = pos
		newSegment(pos, run.dir, true)
		if run.flyer then
			run.flyer.Transparency = 1
		end
	end
	if volando then
		local p = flyer()
		p.Transparency = 0
		-- La altura entera (suelo de salida, suelo de llegada y el arco).
		local y = (S.surface or 0) + World.lineYAt(run.world.jumps, t) + Config.lineHeight / 2
		p.CFrame = CFrame.new(pos.X, y, pos.Z)
	end
	return volando
end

local function positionAt(t)
	return run.anchor + run.dir * run.speed * (t - run.anchorTime)
end

local function clockNow()
	local t = run.from + (os.clock() - run.clock) * run.rate
	-- La cancion manda cuando ya suena: el reloj local cubre el arranque.
	local sound = S.sound
	if sound and sound.IsPlaying and sound.TimePosition > 0 and math.abs(sound.TimePosition - t) > 0.06 then
		run.from, run.clock = sound.TimePosition, os.clock()
		t = sound.TimePosition
	end
	return t
end

-- Lo de la interfaz del editor se esconde (y se recuerda como estaba).
local function hideEditor()
	run.hidden = {}
	for _, child in ipairs(S.gui:GetChildren()) do
		if child:IsA("GuiObject") and child.Visible then
			child.Visible = false
			table.insert(run.hidden, child)
		end
	end
	if S.grid and S.grid.Parent then
		run.gridParent = S.grid.Parent
		S.grid.Parent = nil
	end
	if S.marker then
		run.markerTransparency = S.marker.Transparency
		S.marker.Transparency = 1
	end
	if S.ghost then
		S.ghost.Parent = nil
	end
end

local function showEditor()
	for _, child in ipairs(run.hidden or {}) do
		if child.Parent then
			child.Visible = true
		end
	end
	if run.gridParent and S.grid then
		S.grid.Parent = run.gridParent
	end
	if S.marker and run.markerTransparency then
		S.marker.Transparency = run.markerTransparency
	end
end

-- La barra de la prueba: que se hace, la precision del ultimo giro y
-- Detener.
local function buildBar()
	local bar = UI.panel(S.gui, {
		name = "PlaytestBar", size = UDim2.new(0, 520, 0, 46), position = UDim2.new(0.5, 0, 0, 14),
		anchor = Vector2.new(0.5, 0), radius = 23, padding = 6, paddingX = 10, transparency = 0.04,
	})
	bar.ZIndex = 40
	UI.list(bar, 8, true)
	local info = UI.text(bar, { text = "Probando · clic, toque o Espacio para girar · Esc para parar", size = 13, font = UI.font.bold, order = 1, width = UDim2.new(1, -110, 1, 0), align = "Left" })
	info.ZIndex = 41
	local stop = UI.button(bar, { name = "StopPlaytest", text = "Detener", size = 13, order = 2, width = UDim2.new(0, 96, 1, 0), radius = 17, role = "primary", onClick = function()
		Playtest.stop("detenida")
	end })
	stop.ZIndex = 41
	run.bar, run.info = bar, info
end

--[[
	Empezar en `from` (segundos). Toma la escena tal como esta ahora
	(Actions.collectData), sin guardar.
]]
function Playtest.start(from)
	if run then
		return
	end
	if S.playing then
		Timeline.setPlaying(false)
	end
	if S.lastPlaytest then
		S.lastPlaytest:Destroy()
		S.lastPlaytest = nil
	end
	local data = Actions.collectData()
	local level = LevelData.toLevel(data, S.id or "editor")
	-- Un id propio y una marca de tiempo nueva: el juez rehace el
	-- escenario con lo de ahora (Stage guarda en cache por id y fecha).
	level.dataId = "editor-playtest"
	level.scene.meta.updated = os.clock()
	local ok, times = pcall(Chart.build, level)
	if not ok or #times == 0 then
		S.status("Para probar hace falta al menos un giro (modo Ritmo).", "danger")
		return
	end
	local speed = Chart.speed(level)
	local world = World.of(level, times, speed, "editor-playtest")
	local theme = Theme.get(level)

	--[[
		En MAPA LIBRE el camino no da suelo, asi que un nivel sin piezas de
		suelo en el arranque mata en el segundo 0. Caerse sin saber por que
		parece un fallo del juego; decirlo antes convierte el fallo en una
		tarea. No se impide probar: a lo mejor lo que se quiere mirar esta
		mas adelante y se arranca con Probar aqui.
	]]
	if World.isFreeform(level) and (from or 0) < 0.05 and not World.contains(world.rects, 0, 0) then
		S.status("Mapa libre sin suelo en el INICIO: la línea se cae en el segundo 0. Pon una losa «Suelo» ahí.", "danger")
	end

	from = math.clamp(from or 0, 0, times[#times])
	run = {
		level = level, times = times, speed = speed, world = world, theme = theme,
		color = theme.trail, from = from, start = from, clock = os.clock(), rate = S.testSpeed or 1,
		anchor = Vector3.zero, anchorTime = 0, dir = World.directionFor(1, level.spins), nextTurn = 1, turns = {},
	}
	run.folder = Instance.new("Folder")
	run.folder.Name = "EditorPlaytest"
	run.folder.Parent = workspace

	-- Arrancar en `from`: lo anterior se recorre por la ruta ideal.
	newSegment(run.anchor, run.dir, true)
	local corners = world.corners
	while run.nextTurn <= #times and times[run.nextTurn] <= from do
		local corner = corners[run.nextTurn]
		updateSegment(corner)
		table.insert(run.turns, times[run.nextTurn])
		run.anchor = corner
		run.anchorTime = times[run.nextTurn]
		run.nextTurn += 1
		run.dir = World.directionFor(run.nextTurn, run.level.spins)
		newSegment(corner, run.dir, false)
	end
	updateSegment(positionAt(from))

	hideEditor()
	buildBar()
	S.playtest = true
	S.time = from
	Theme.apply(theme)
	if S.sound then
		S.sound.PlaybackSpeed = run.rate
		S.sound.TimePosition = from
		S.sound:Play()
	end
	run.clock = os.clock()
end

--[[
	EN EL AIRE NO SE GIRA. Mientras el impulso tiene al cubo volando, tocar no
	hace nada: ya estas en el aire, y lo que decide donde caes es de donde
	saltaste. Igual que en el juego (ver LineClient.handleInput).
]]
local function turn()
	if run and run.flying then
		return
	end
	local t = clockNow()
	local pos = positionAt(t)
	updateSegment(pos)
	-- Hacia donde sale: lo decide el suelo de esta esquina, igual que en el
	-- juego y en el juez del servidor (ver World.turnInto).
	local nuevo = World.turnInto(run.world.rects, pos, run.dir, run.level.spins,
		run.nextTurn, World.baseYAt(run.world.jumps, t))
	run.anchor = pos
	run.anchorTime = t
	run.nextTurn += 1
	run.dir = nuevo
	newSegment(pos, run.dir, false)
	table.insert(run.turns, t)
	-- Precision contra el giro de la ruta mas cercano.
	local nearest
	for _, target in ipairs(run.times) do
		if not nearest or math.abs(t - target) < math.abs(t - nearest) then
			nearest = target
		end
	end
	if nearest and math.abs(t - nearest) <= 0.3 then
		run.info.Text = string.format("Giro %d · %+d ms · Esc para parar", #run.turns, (t - nearest) * 1000)
	end
end

--[[
	Terminar: why = "te saliste", "chocaste", "completado" o "detenida".
	El editor vuelve; la linea de la prueba se queda dibujada.
]]
function Playtest.stop(why)
	if not run then
		return
	end
	local r = run
	local t = math.max(clockNow(), r.start)
	local pos = positionAt(t)
	if S.sound then
		S.sound:Pause()
		S.sound.PlaybackSpeed = 1
	end
	if r.bar then
		r.bar:Destroy()
	end
	showEditor()
	run = nil
	S.playtest = false

	-- Lo que se logro, contado como en el juego (lo de antes del inicio
	-- no cuenta).
	local last = r.times[#r.times]
	local percent = math.floor(math.clamp(t / math.max(last, 0.01), 0, 1) * 100 + 0.5)
	local diamonds = World.collected(r.world, r.turns, t, r.start > 0 and r.start or nil)
	local crowns = World.collected(r.world, r.turns, t, r.start > 0 and r.start or nil, r.world.crowns)
	local summary = string.format("%d%% · %d diamante%s", percent, diamonds, diamonds == 1 and "" or "s")
	if #(r.world.crowns or {}) > 0 then
		summary ..= string.format(" · %d/%d coronas", crowns, #r.world.crowns)
	end
	if why == "completado" then
		S.status("¡Completado! " .. summary .. ". (Probar lo juega de verdad y lo verifica.)", "success")
	elseif why == "detenida" then
		S.status(string.format("Prueba detenida en %.2f s · %s", t, summary), "inkSoft")
	else
		S.status(string.format("Moriste en %.2f s (%s) · %s", t, why, summary), "danger")
		-- La marca de donde moriste.
		local mark = Instance.new("Part")
		mark.Name = "DeathMark"
		mark.Shape = Enum.PartType.Ball
		mark.Anchored = true
		mark.CanCollide = false
		mark.CanQuery = false
		mark.Material = Enum.Material.Neon
		mark.Color = Color3.fromRGB(255, 70, 80)
		mark.Size = Vector3.new(2.4, 2.4, 2.4)
		mark.CFrame = CFrame.new(pos.X, lineY() + 1.2, pos.Z)
		mark.Parent = r.folder
	end
	S.lastPlaytest = r.folder
	--[[
		De vuelta en el editor, un poco antes de donde paso.

		La camara se PLANTA donde toca en vez de dejar que el bucle la
		arrastre desde donde estaba: venia de seguir a la linea (pegada y
		mirando como en el juego) y, al volver, el viaje hasta la vista
		libre pasaba por donde no hay nada. Con la niebla del juego aun
		puesta, eso se veia como una pantalla en blanco.
	]]
	camera.FieldOfView = 60
	Timeline.setTime(math.max(t - 1, 0))
	S.cam.target = Vector3.new(pos.X, S.surface or 0, pos.Z)
	S.gameCam = false
	if S.gameCamButton then
		UI.setActive(S.gameCamButton, false)
	end
	camera.CFrame = FreeCamera.cameraCFrame()
	Timeline.applyFog()
end

-- Cada frame mientras se prueba (desde Input.step).
function Playtest.step(dt)
	if not run then
		return
	end
	local t = clockNow()
	S.time = t
	-- lineY() lo necesita para saber a que altura va la linea ahora.
	run.lastT = t
	Timeline.poseScene()
	local pos = positionAt(t)

	local world = run.world
	-- Volando: solo avanza el cubo por el aire; la estela espera al suelo.
	local volando = updateFlight(pos, t)
	if not volando then
		updateSegment(pos)
	end

	local radius = Config.lineWidth / 2
	-- A que altura va la linea: el suelo donde la dejo el ultimo impulso.
	local y = World.baseYAt(world.jumps, t)
	if t >= run.times[#run.times] + World.TAIL_SECONDS * 0.9 then
		Playtest.stop("completado")
		return
	elseif volando then
		-- En el aire no hay suelo que pisar ni con que chocar (World.check
		-- juzga igual, asi que probar y jugar dan el mismo veredicto).
	elseif not World.standing(world.rects, pos.X, pos.Z, y) then
		Playtest.stop("te saliste")
		return
	elseif World.blocked(world.obstacles, pos.X, pos.Z, radius)
		or (world.solids and Stage.blockedAt(world.solids, pos.X, pos.Z, radius, t, y)) then
		Playtest.stop("chocaste")
		return
	end

	local goal, fov = GameCamera.at(run.level, S.stage, t, Track.head(pos) + Vector3.new(0, y, 0))
	camera.FieldOfView = fov
	camera.CFrame = camera.CFrame:Lerp(goal, 1 - 0.65 ^ ((dt or 1 / 60) * 60))
end

-- Lo que llega del teclado, el raton o el dedo mientras se prueba.
function Playtest.input(input, processed)
	if not run then
		return
	end
	local kind = input.UserInputType
	if kind == Enum.UserInputType.Keyboard then
		local key = input.KeyCode
		if key == Enum.KeyCode.Escape or key == Enum.KeyCode.P then
			Playtest.stop("detenida")
		elseif key == Enum.KeyCode.Space or key == Enum.KeyCode.Up or key == Enum.KeyCode.W then
			turn()
		end
	elseif (kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch) and not processed then
		turn()
	end
end

return Playtest
