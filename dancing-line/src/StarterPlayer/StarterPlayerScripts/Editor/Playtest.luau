--[[
	Playtest
	Probar SIN salir del editor, como en Geometry Dash: la interfaz se
	esconde (queda una barra con Detener), la cámara pasa a la del juego y
	juegas con lo que hay ahora mismo en la escena (sin guardar). Clic,
	toque, Espacio o ↑ giran; Esc para.

	Corre la MISMA simulación que el juego y el juez del servidor (Run, con
	el mundo de World.forRun): lo que pase aquí es lo que pasará jugando.
	Sale de la marca de INICIO; con Shift+P sigue desde el último checkpoint
	al que llegó la prueba anterior (como "Continuar"), para no repetir un
	nivel largo entero cada vez que se ajusta el final.

	Al acabar, el editor vuelve como estaba, la línea que hiciste se queda
	dibujada (con una marca roja si moriste) y el recorrido queda GRABADO en
	S.lastRun: el marcador de la línea de tiempo, "Cam. juego", "Vista
	jugador" y "Seguir línea" lo siguen, porque ya no hay ruta que diga dónde
	está la línea en cada segundo. Se borra en la próxima prueba o al salir.

	No cuenta como corrida, no da notas ni verifica: para eso está Probar,
	que juega en el juego de verdad. La velocidad de prueba (1x / 0.75x /
	0.5x) vale también aquí.

	Parte del editor (ver Editor/init.luau).
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local World = require(Modules:WaitForChild("World"))
local Run = require(Modules:WaitForChild("Run"))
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

-- Cuántas muestras del recorrido se graban como mucho (una por frame).
local MAX_SAMPLES = 40000

function Playtest.isRunning()
	return run ~= nil
end

local function headY(y)
	return (y or 0) + Config.lineHeight / 2 + Config.lineHover
end

----------------------------------------------------------------------
-- La estela (la misma regla de esquina que el juego)
----------------------------------------------------------------------

local function linePart()
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.Material = Enum.Material.SmoothPlastic
	p.Color = run.color
	p.Size = Vector3.new(Config.lineWidth, Config.lineHeight, Config.lineWidth)
	p.Parent = run.folder
	return p
end

local function newTrail(at, dir, y, first)
	local half = Config.lineWidth / 2
	local p = linePart()
	p.CFrame = CFrame.new(at.X, headY(y), at.Z)
	run.trail = { part = p, start = first and (at - dir * half) or (at + dir * half), dir = dir, y = y }
end

local function growTrail(pos)
	local tr = run.trail
	if not tr then
		return
	end
	local half = Config.lineWidth / 2
	local len = math.max((pos + tr.dir * half - tr.start):Dot(tr.dir), 0.05)
	local mid = tr.start + tr.dir * (len / 2)
	local w, h = Config.lineWidth, Config.lineHeight
	tr.part.Size = math.abs(tr.dir.X) > 0.5 and Vector3.new(len, h, w) or Vector3.new(w, h, len)
	tr.part.CFrame = CFrame.new(mid.X, headY(tr.y), mid.Z)
end

-- Lo que hizo la simulación desde el último frame (ver LineClient.syncTrail).
local function syncTrail(s)
	for k = run.drawn + 1, #s.path do
		local p = s.path[k]
		-- (12/11/2026) un desnivel pequeño no cambia la altura dibujada (ver LineClient)
		local y = p.y
		if run.trail and math.abs((y or 0) - run.trail.y) < Config.lineStepMin then
			y = run.trail.y
		end
		if p.kind == "turn" then
			growTrail(p.pos)
			newTrail(p.pos, p.dir, y, false)
			if p.source == "tap" then
				table.insert(run.turns, p.t)
			end
		elseif p.kind == "step" and y ~= (run.trail and run.trail.y) then
			growTrail(p.pos)
			newTrail(p.pos, p.dir, y, false)
		elseif p.kind == "air" then
			growTrail(p.pos)
			run.trail = nil
		elseif p.kind == "land" then
			newTrail(p.pos, p.dir, p.y, true)
			if run.flyer then
				run.flyer.Transparency = 1
			end
		end
	end
	run.drawn = #s.path
	if s.air then
		if not run.flyer then
			run.flyer = linePart()
			run.flyer.Name = "Flyer"
		end
		run.flyer.Transparency = 0
		run.flyer.CFrame = CFrame.new(s.pos.X, headY(s.y), s.pos.Z)
	else
		growTrail(s.pos)
	end
end

----------------------------------------------------------------------
-- El reloj
----------------------------------------------------------------------

local function clockNow()
	local t = run.from + (os.clock() - run.clock) * run.rate
	-- La canción manda cuando ya suena: el reloj local cubre el arranque.
	local sound = S.sound
	if sound and sound.IsPlaying and sound.TimePosition > 0 and math.abs(sound.TimePosition - t) > 0.06 then
		run.from, run.clock = sound.TimePosition, os.clock()
		t = sound.TimePosition
	end
	return t
end

----------------------------------------------------------------------
-- La interfaz mientras se prueba
----------------------------------------------------------------------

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
end

-- La barra de la prueba: qué se hace, el ritmo del último toque y Detener.
local function buildBar(text)
	local bar = UI.panel(S.gui, {
		name = "PlaytestBar", size = UDim2.new(0, 560, 0, 46), position = UDim2.new(0.5, 0, 0, 14),
		anchor = Vector2.new(0.5, 0), radius = 23, padding = 6, paddingX = 10, transparency = 0.04,
	})
	bar.ZIndex = 40
	UI.list(bar, 8, true)
	local info = UI.text(bar, { text = text, size = 13, font = UI.font.bold, order = 1, width = UDim2.new(1, -110, 1, 0), align = "Left" })
	info.ZIndex = 41
	local stop = UI.button(bar, { name = "StopPlaytest", text = "Detener", size = 13, order = 2, width = UDim2.new(0, 96, 1, 0), radius = 17, role = "primary", onClick = function()
		Playtest.stop()
	end })
	stop.ZIndex = 41
	run.bar, run.info = bar, info
end

----------------------------------------------------------------------
-- Empezar, tocar, terminar
----------------------------------------------------------------------

--[[
	Empezar. Toma la escena tal como está ahora (Actions.collectData), sin
	guardar. `fromCheckpoint`: seguir desde el último checkpoint al que llegó
	la prueba anterior, con los toques que la llevaron hasta él.
]]
function Playtest.start(fromCheckpoint)
	if run then
		return
	end
	if S.playing then
		Timeline.setPlaying(false)
	end
	local previous = S.lastRun
	if S.lastPlaytest then
		S.lastPlaytest:Destroy()
		S.lastPlaytest = nil
	end
	local data = Actions.collectData()
	local level = LevelData.toLevel(data, S.id or "editor")
	-- Un id propio y una marca de tiempo nueva: el juez rehace el
	-- escenario con lo de ahora (Stage guarda en caché por id y fecha).
	level.dataId = "editor-playtest"
	level.scene.meta = table.clone(level.scene.meta)
	level.scene.meta.updated = os.clock()
	local world = World.forRun(level, "editor-playtest")
	local theme = Theme.get(level)

	if world.starts == 0 then
		S.status("Falta la marca de INICIO: ponla (Marcadores → Inicio) para que la línea sepa de dónde sale.", "danger")
		return
	end

	local s, taps, text
	local resume = fromCheckpoint and previous and previous.checkpoint
	if resume then
		-- Como "Continuar" en el juego: la foto del checkpoint, y los toques
		-- que llevaron hasta él (ver Run.advance).
		s = Run.restore(resume.snap)
		taps = {}
		for _, tap in ipairs(previous.taps) do
			if tap <= resume.t then
				table.insert(taps, tap)
			end
		end
		text = string.format("Probando desde el checkpoint (%.1f s) · clic, toque o Espacio · Esc para", resume.t)
	else
		s = Run.new(world)
		taps = {}
		text = (fromCheckpoint and "Aún no hay checkpoint al que volver: desde el INICIO" or "Probando desde el INICIO")
			.. " · clic, toque o Espacio para girar · Esc para parar"
	end

	run = {
		level = level, world = world, theme = theme, s = s, taps = taps,
		color = theme.trail, from = s.t, start = s.t, clock = os.clock(), rate = S.testSpeed or 1,
		drawn = #s.path, turns = {},
		points = {}, checkpoint = resume or nil,
	}
	run.folder = Instance.new("Folder")
	run.folder.Name = "EditorPlaytest"
	run.folder.Parent = workspace
	if s.air then
		syncTrail(s)
	else
		newTrail(s.pos, s.dir, s.y, true)
	end

	hideEditor()
	buildBar(text)
	S.playtest = true
	S.time = s.t
	Theme.apply(theme)
	if S.sound then
		S.sound.PlaybackSpeed = run.rate
		S.sound.TimePosition = s.t
		S.sound:Play()
	end
	run.clock = os.clock()
end

--[[
	EL TOQUE: apunta el segundo y la simulación lo aplica en su paso, igual
	que en el juego. En el aire no se apunta (no giraría).
]]
local function turn()
	local s = run.s
	if s.over or s.air then
		return
	end
	local t = math.max(clockNow(), s.t + 1e-6)
	local last = run.taps[#run.taps]
	if last then
		t = math.max(t, last + 1e-4)
	end
	table.insert(run.taps, t)
	local offset = Run.beatOffset(t, run.level.bpm, run.level.firstBeatOffset)
	if offset then
		run.info.Text = string.format("Toque %d · %+d ms del golpe · Esc para parar", #run.taps, offset * 1000)
	end
end

local REASONS = { caida = "te caíste", choque = "chocaste" }

--[[
	Terminar (al morir, ganar o con Detener). El editor vuelve; la línea de
	la prueba se queda dibujada y su recorrido grabado en S.lastRun.
]]
function Playtest.stop()
	if not run then
		return
	end
	local r = run
	local s = r.s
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

	-- Lo que se logró, contado como en el juego.
	local function count(list)
		local n = 0
		for _, t in pairs(list) do
			if t > r.start + 1e-6 or r.start == 0 then
				n += 1
			end
		end
		return n
	end
	local diamonds = count(s.got.diamonds)
	local pieces = {}
	if #r.world.diamonds > 0 then
		table.insert(pieces, string.format("%d/%d diamantes", diamonds, #r.world.diamonds))
	end
	if #r.world.crowns > 0 then
		table.insert(pieces, string.format("%d/%d coronas", count(s.got.crowns), #r.world.crowns))
	end
	local summary = #pieces > 0 and (" · " .. table.concat(pieces, " · ")) or ""
	if s.over == "meta" then
		S.status(string.format("¡Meta en %.2f s!%s (Probar lo juega de verdad y lo verifica.)", s.t, summary), "success")
	elseif s.over then
		S.status(string.format("%s en el segundo %.2f%s", (REASONS[s.over] or s.over):gsub("^%l", string.upper), s.t, summary), "danger")
		local mark = Instance.new("Part")
		mark.Name = "DeathMark"
		mark.Shape = Enum.PartType.Ball
		mark.Anchored = true
		mark.CanCollide = false
		mark.CanQuery = false
		mark.Material = Enum.Material.Neon
		mark.Color = Color3.fromRGB(255, 70, 80)
		mark.Size = Vector3.new(2.4, 2.4, 2.4)
		mark.CFrame = CFrame.new(s.pos.X, headY(s.y) + 1.2, s.pos.Z)
		mark.Parent = r.folder
	else
		S.status(string.format("Prueba detenida en %.2f s%s", s.t, summary), "inkSoft")
	end
	S.lastPlaytest = r.folder

	-- El recorrido, para la línea de tiempo (ver Timeline.positionAt).
	S.lastRun = {
		points = r.points,
		duration = s.t,
		turns = r.turns,
		taps = r.taps,
		-- Desde donde seguir con Shift+P: el último checkpoint de ESTA
		-- prueba, o el que ya traía si no pasó por ninguno nuevo.
		checkpoint = s.checkpoints[#s.checkpoints] or r.checkpoint,
	}
	Timeline.refreshDuration()
	-- Los giros de esta prueba salen en la pista y en la info de Ritmo.
	if S.onRhythmChanged then
		S.onRhythmChanged()
	end

	--[[
		De vuelta en el editor, un poco antes de donde pasó. La cámara se
		PLANTA donde toca en vez de dejar que el bucle la arrastre desde la
		del juego: el viaje pasaba por donde no hay nada y, con la niebla del
		juego aún puesta, se veía en blanco.
	]]
	camera.FieldOfView = 60
	Timeline.setTime(math.max(s.t - 1, 0))
	S.cam.target = Vector3.new(s.pos.X, s.y, s.pos.Z)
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
	local s = run.s
	local t = clockNow()
	Run.advance(s, t, run.taps)
	S.time = s.t
	Timeline.poseScene()
	syncTrail(s)

	if #run.points < MAX_SAMPLES then
		table.insert(run.points, { t = s.t, pos = Vector3.new(s.pos.X, s.y, s.pos.Z), dir = s.dir, side = s.side })
	end

	if s.over then
		Playtest.stop()
		return
	end

	local look = GameCamera.diagonal(s.dir, s.side)
	local goal, fov = GameCamera.at(run.level, S.stage, s.t, Vector3.new(s.pos.X, headY(s.y), s.pos.Z), look)
	camera.FieldOfView = fov
	camera.CFrame = camera.CFrame:Lerp(goal, 1 - 0.65 ^ ((dt or 1 / 60) * 60))
end

-- Lo que llega del teclado, el ratón o el dedo mientras se prueba.
function Playtest.input(input, processed)
	if not run then
		return
	end
	local kind = input.UserInputType
	if kind == Enum.UserInputType.Keyboard then
		local key = input.KeyCode
		if key == Enum.KeyCode.Escape or key == Enum.KeyCode.P then
			Playtest.stop()
		elseif key == Enum.KeyCode.Space or key == Enum.KeyCode.Up or key == Enum.KeyCode.W then
			turn()
		end
	elseif (kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch) and not processed then
		turn()
	end
end

return Playtest
