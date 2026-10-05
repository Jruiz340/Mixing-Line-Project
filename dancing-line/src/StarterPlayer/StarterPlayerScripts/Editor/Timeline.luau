--[[
	Timeline
	La linea de tiempo: el cursor de la cancion, la pose del escenario en ese
	instante (Stage), donde estaria la linea (el marcador), la camara del
	juego (GameCamera) y la niebla del taller.

	DONDE ESTA LA LINEA EN UN SEGUNDO. Antes lo decia la ruta del nivel. Ya
	no hay ruta (ver Run y el README, "EL MODELO NUEVO"): la linea va por
	donde la lleve quien juega. Asi que el marcador sigue LA ULTIMA PRUEBA
	("Probar aqui", que graba su recorrido en S.lastRun), y sin prueba se
	queda en la salida. Con eso funcionan "Vista jugador", "Cam. juego",
	"Seguir linea" y las animaciones de Area, que necesitan saber donde esta
	la cabeza.

	Parte del editor (ver Editor/init.luau).
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Theme = require(Modules:WaitForChild("Theme"))
local Stage = require(Modules:WaitForChild("Stage"))
local GameCamera = require(Modules:WaitForChild("GameCamera"))
local Config = require(Modules:WaitForChild("Config"))

local Catalog = require(script.Parent:WaitForChild("Catalog"))
local Workshop = require(script.Parent:WaitForChild("Workshop"))
local Scene = require(script.Parent:WaitForChild("Scene"))
local themed = Catalog.themed

local Timeline = {}

-- El estado del editor abierto (nil si esta cerrado); lo pone init.
local S = nil
function Timeline.bind(state)
	S = state
end

----------------------------------------------------------------------
-- Donde esta la linea
----------------------------------------------------------------------

local X = Vector3.new(1, 0, 0)

--[[
	La salida del nivel: donde esta la marca de INICIO (sobre el suelo en que
	se apoya) y hacia donde mira. Se busca como mucho dos veces por segundo:
	recorrer la escena en cada frame costaria con niveles grandes.
]]
local function startPoint()
	local now = os.clock()
	local cached = S.startCache
	if cached and now - cached.at < 0.5 then
		return cached.pos, cached.dir
	end
	local pos, dir = Vector3.zero, X
	for _, d in ipairs(S.scene and S.scene:GetDescendants() or {}) do
		if d:IsA("BasePart") and d:GetAttribute("Start") == true then
			local look = d.CFrame.LookVector
			dir = math.abs(look.X) > math.abs(look.Z)
				and Vector3.new(look.X > 0 and 1 or -1, 0, 0)
				or Vector3.new(0, 0, look.Z > 0 and 1 or -1)
			local p = d.CFrame.Position
			pos = Vector3.new(p.X, p.Y - d.Size.Y / 2, p.Z)
			break
		end
	end
	S.startCache = { at = now, pos = pos, dir = dir }
	return pos, dir
end

--[[
	Donde esta la linea en el segundo t (sobre el suelo en que va), hacia
	donde va y a que lado la mandaria el proximo toque. De la ultima prueba,
	interpolando entre sus muestras; sin prueba, la salida.
]]
local function positionAt(t)
	local run = S.lastRun
	local points = run and run.points
	if not points or #points == 0 then
		local pos, dir = startPoint()
		return pos, dir, 1
	end
	if t <= points[1].t then
		local p = points[1]
		return p.pos, p.dir, p.side
	end
	local last = points[#points]
	if t >= last.t then
		return last.pos, last.dir, last.side
	end
	-- Busqueda binaria: la prueba puede tener miles de muestras.
	local lo, hi = 1, #points
	while hi - lo > 1 do
		local mid = (lo + hi) // 2
		if points[mid].t <= t then
			lo = mid
		else
			hi = mid
		end
	end
	local a, b = points[lo], points[hi]
	local k = (b.t > a.t) and (t - a.t) / (b.t - a.t) or 0
	return a.pos:Lerp(b.pos, k), a.dir, a.side
end

--[[
	El primer segundo en que la linea de la ultima prueba paso por `pos`
	(a menos de `reach` studs en planta), o nil si no paso o aun no se ha
	probado. Sirve para "ir a cuando la linea llega a esta pieza".
]]
local function timeAt(pos, reach)
	local points = S.lastRun and S.lastRun.points
	if not points then
		return nil
	end
	reach = reach or 4
	for i = 1, #points - 1 do
		local a, b = points[i], points[i + 1]
		local ab = Vector3.new(b.pos.X - a.pos.X, 0, b.pos.Z - a.pos.Z)
		local ap = Vector3.new(pos.X - a.pos.X, 0, pos.Z - a.pos.Z)
		local len2 = ab:Dot(ab)
		local k = len2 > 0 and math.clamp(ap:Dot(ab) / len2, 0, 1) or 0
		if (ap - ab * k).Magnitude <= reach then
			return a.t + (b.t - a.t) * k
		end
	end
	return nil
end

-- El centro de la linea en t (lo que sigue la camara).
local function headAt(t)
	local pos = positionAt(t)
	return pos + Vector3.new(0, Config.lineHeight / 2, 0)
end

local function beatSeconds()
	local bpm = tonumber(S.data.meta.bpm)
	return bpm and bpm > 0 and 60 / bpm or nil
end

-- Devuelve el escenario a su pose base. Se llama antes de editar o de
-- derivar datos de las instancias; el proximo frame vuelve a registrar.
local function neutral()
	if S.stage then
		Stage.reset(S.stage)
		S.stage = nil
	end
	S.stageDirty = true
end

-- Coloca el escenario y el marcador en S.time (cada frame).
local function poseScene()
	-- Mientras se arrastra un gizmo el escenario se queda en su pose base:
	-- registrarlo y animarlo a la vez que se mueve pisaria lo que se mueve
	-- (Stage escribe cada frame la pose que registro). Al soltar, el frame
	-- siguiente lo vuelve a registrar.
	-- Lo mismo mientras se posa una clave (Motion): se posa desde la base.
	local pos = positionAt(S.time)
	if not S.holdPose and not S.pose then
		if S.stageDirty then
			S.stageDirty = false
			S.stage = Stage.attach(S.scene)
			-- Lo que cambio se ve: etiquetas de marcadores, bordes de suelo y solido.
			Scene.refreshJudgeMarks()
		end
		-- Las de Area avanzan con la cabeza de la linea.
		Stage.update(S.stage, S.time, beatSeconds(), pos)
	end
	S.marker.CFrame = CFrame.new(pos.X, pos.Y + Config.lineHeight / 2, pos.Z)
	-- Las claves de cielo se ven en el editor igual que en el juego; si se
	-- quitan todas, el cielo vuelve al del tema.
	local theme = S.theme or themed(Config.defaultTheme)
	if not S.stage then
		return
	end
	if #S.stage.skyKeys > 0 then
		Stage.sky(S.stage, S.time, theme.fog, theme.ambient)
		S.skyApplied = true
	elseif S.skyApplied then
		S.skyApplied = false
		Theme.apply(theme)
	end
end

--[[
	La niebla del tema esta pensada para la camara del juego, que va pegada
	a la linea: en el editor, que mira desde lejos, lo taparia todo. Con la
	camara libre se aleja (taller) y con "Cam. juego" vuelve la del tema,
	que es la que vera quien juegue.
]]
local function applyFog()
	if S.gameCam then
		-- Tal cual la deja el tema (Theme.apply pone niebla, luz y cielo).
		Theme.apply(S.theme or themed(Config.defaultTheme))
	else
		-- La luz del taller (ver Workshop): neutra, lejana, y lo bastante
		-- corta para que la plaza no se asome por el horizonte.
		Workshop.applyLook()
	end
end

-- La camara del juego en S.time: la misma de LineClient (GameCamera), con
-- las claves de camara del escenario y la diagonal por la que va la linea.
local function gameCameraCFrame()
	local _, dir, side = positionAt(S.time)
	return GameCamera.at(S.level, S.stage, S.time, headAt(S.time), GameCamera.diagonal(dir, side))
end

--[[
	Lo que vera el jugador (boton "Vista jugador" o V): el contorno, sobre
	el suelo, de lo que abarca la camara del juego en el segundo del
	cursor. Cuatro barras de neon donde los bordes de esa camara tocan el
	suelo; si un borde mira por encima del horizonte, la barra llega hasta
	lejos. Asi se coloca lo que se tiene que ver (o esconder) sin cambiar
	de camara.
]]
local VIEW_FAR = 420
local function drawPlayerView()
	local folder = S.playerViewFolder
	if not S.playerView then
		if folder then
			folder:Destroy()
			S.playerViewFolder = nil
		end
		return
	end
	if not folder or not folder.Parent then
		folder = Instance.new("Folder")
		folder.Name = "PlayerView"
		folder.Parent = S.grid
		S.playerViewFolder = folder
		for i = 1, 4 do
			local bar = Instance.new("Part")
			bar.Name = "Edge" .. i
			bar.Anchored = true
			bar.CanCollide = false
			bar.CanQuery = false
			bar.CastShadow = false
			bar.Material = Enum.Material.Neon
			bar.Color = Color3.fromRGB(255, 210, 80)
			bar.Parent = folder
		end
	end
	local cf, fov = gameCameraCFrame()
	local viewport = workspace.CurrentCamera.ViewportSize
	local aspect = viewport.X / math.max(viewport.Y, 1)
	local halfH = math.tan(math.rad(fov / 2))
	local halfW = halfH * aspect
	local ground = positionAt(S.time).Y + 0.15
	local points = {}
	for i, corner in ipairs({ { -1, 1 }, { 1, 1 }, { 1, -1 }, { -1, -1 } }) do
		local dir = cf:VectorToWorldSpace(Vector3.new(corner[1] * halfW, corner[2] * halfH, -1)).Unit
		local origin = cf.Position
		local hit
		if dir.Y < -0.001 then
			local t = (ground - origin.Y) / dir.Y
			hit = origin + dir * math.min(t, VIEW_FAR)
		else
			hit = origin + dir * VIEW_FAR
		end
		points[i] = Vector3.new(hit.X, ground, hit.Z)
	end
	for i = 1, 4 do
		local a, b = points[i], points[i % 4 + 1]
		local bar = folder:FindFirstChild("Edge" .. i)
		local len = (b - a).Magnitude
		if bar and len > 0.01 then
			bar.Size = Vector3.new(0.5, 0.2, len)
			bar.CFrame = CFrame.lookAt((a + b) / 2, b)
		end
	end
end

local function setTime(t, fromSlider)
	S.time = math.clamp(t, 0, math.max(S.duration or 0, 0.01))
	if S.sound and S.playing then
		S.sound.TimePosition = S.time
		S.playStart, S.playClock = S.time, os.clock()
	end
	if S.onTimeChanged then
		S.onTimeChanged(fromSlider)
	end
end

local function setPlaying(on)
	if on == (S.playing == true) then
		return
	end
	if on and S.time >= (S.duration or 0) - 0.05 then
		setTime(0)
	end
	S.playing = on
	S.playStart, S.playClock = S.time, os.clock()
	if S.sound then
		if on then
			S.sound.TimePosition = S.time
			S.sound:Play()
		else
			S.sound:Pause()
		end
	end
	if S.onTimeChanged then
		S.onTimeChanged()
	end
end

--[[
	La marca anterior (-1) o siguiente (+1) respecto al cursor: las marcas
	de golpe del nivel y los giros de la última prueba, que son los momentos
	en que pasa algo. Sin ninguna, el principio o el final.
]]
local function jumpMark(direction)
	local times = {}
	for _, t in ipairs(S.data.meta.beats or {}) do
		table.insert(times, t)
	end
	for _, t in ipairs((S.lastRun and S.lastRun.turns) or {}) do
		table.insert(times, t)
	end
	table.sort(times)
	local target = direction > 0 and (S.duration or 0) or 0
	if direction > 0 then
		for _, t in ipairs(times) do
			if t > S.time + 0.01 then
				target = t
				break
			end
		end
	else
		for _, t in ipairs(times) do
			if t < S.time - 0.01 then
				target = t
			end
		end
	end
	setTime(target)
end

-- Avanza el reloj mientras suena: la cancion manda, el reloj local cubre
-- los frames en que el sonido aun no reporta posicion (o no hay audio).
-- La linea de tiempo dura lo mas largo: la cancion, la ultima prueba o
-- Scene.MIN_DURATION. La cancion dice su largo cuando termina de cargar,
-- asi que se mira cada frame.
local function refreshDuration()
	local song = S.sound and S.sound.TimeLength or 0
	local run = S.lastRun and S.lastRun.duration or 0
	local total = math.max(song, run, Scene.MIN_DURATION)
	if total ~= S.duration then
		S.duration = total
		if S.onTimeChanged then
			S.onTimeChanged()
		end
		if S.drawTicks then
			S.drawTicks()
		end
	end
end

local function tickClock()
	refreshDuration()
	if not S.playing then
		return
	end
	local t = S.playStart + (os.clock() - S.playClock)
	local sound = S.sound
	if sound and sound.IsPlaying and sound.TimePosition > 0 then
		t = sound.TimePosition
	end
	if t >= (S.duration or 0) then
		S.time = S.duration or 0
		setPlaying(false)
		return
	end
	S.time = t
	if S.onTimeChanged then
		S.onTimeChanged()
	end
end

Timeline.positionAt = positionAt
Timeline.timeAt = timeAt
Timeline.beatSeconds = beatSeconds
Timeline.neutral = neutral
Timeline.poseScene = poseScene
Timeline.applyFog = applyFog
Timeline.headAt = headAt
Timeline.gameCameraCFrame = gameCameraCFrame
Timeline.drawPlayerView = drawPlayerView
Timeline.setTime = setTime
Timeline.setPlaying = setPlaying
Timeline.jumpMark = jumpMark
Timeline.startPoint = startPoint
Timeline.tickClock = tickClock
Timeline.refreshDuration = refreshDuration

return Timeline
