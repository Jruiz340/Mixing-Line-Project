--[[
	Timeline
	La linea de tiempo: el cursor de la cancion, donde esta la linea en ese
	segundo (Track), la pose del escenario en ese instante (Stage), la
	camara del juego (GameCamera) y la niebla del taller.

	Parte del editor (ver Editor/init.luau).
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local World = require(Modules:WaitForChild("World"))
local Theme = require(Modules:WaitForChild("Theme"))
local Stage = require(Modules:WaitForChild("Stage"))
local Track = require(Modules:WaitForChild("Track"))
local GameCamera = require(Modules:WaitForChild("GameCamera"))
local Config = require(Modules:WaitForChild("Config"))

local Catalog = require(script.Parent:WaitForChild("Catalog"))
local themed = Catalog.themed

local Timeline = {}

-- El estado del editor abierto (nil si esta cerrado); lo pone init.
local S = nil
function Timeline.bind(state)
	S = state
end

----------------------------------------------------------------------
-- Linea de tiempo: el cursor de la cancion, el marcador y la pose del
-- escenario en ese instante
----------------------------------------------------------------------

-- Donde esta la cabeza de la linea (y hacia donde va) en el segundo t,
-- siguiendo la ruta del nivel como la sigue el juego (Track).
local function positionAt(t)
	if not S.track then
		-- Sin ruta todavia: el primer tramo siempre sale hacia +X.
		return Vector3.zero, World.directionFor(1)
	end
	return Track.positionAt(S.track, t)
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
	if not S.holdPose and not S.pose then
		if S.stageDirty then
			S.stageDirty = false
			S.stage = Stage.attach(S.scene)
		end
		-- Las de Area avanzan con la cabeza de la linea (la de la ruta).
		Stage.update(S.stage, S.time, beatSeconds(), (positionAt(S.time)))
	end
	local pos = positionAt(S.time)
	S.marker.CFrame = CFrame.new(pos.X, S.surface + Config.lineHeight / 2, pos.Z)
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
	local Lighting = game:GetService("Lighting")
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if S.gameCam then
		-- Tal cual la deja el tema (Theme.apply pone niebla, luz y cielo).
		Theme.apply(S.theme or themed(Config.defaultTheme))
	else
		Lighting.FogStart = 600
		Lighting.FogEnd = 6000
		if atmosphere then
			atmosphere.Density = 0.08
			atmosphere.Haze = 0
		end
	end
end

-- Donde estaria la cabeza de la linea en t, como la pone el juego.
local function headAt(t)
	return Track.head((positionAt(t)))
end

-- La camara del juego en S.time: la misma de LineClient (GameCamera), con
-- las claves de camara del escenario.
local function gameCameraCFrame()
	return GameCamera.at(S.level, S.stage, S.time, headAt(S.time))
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
	local cf, fov = GameCamera.at(S.level, S.stage, S.time, headAt(S.time))
	local viewport = workspace.CurrentCamera.ViewportSize
	local aspect = viewport.X / math.max(viewport.Y, 1)
	local halfH = math.tan(math.rad(fov / 2))
	local halfW = halfH * aspect
	local ground = (S.surface or 0) + 0.15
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

-- El giro anterior (-1) o siguiente (+1) respecto al cursor.
local function jumpCorner(direction)
	local times = S.times or {}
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
-- La linea de tiempo dura lo mas largo: la ruta o la cancion. La cancion
-- dice su largo cuando termina de cargar, asi que se mira cada frame.
local function refreshDuration()
	local song = S.sound and S.sound.TimeLength or 0
	local total = math.max(S.routeDuration or 0, song)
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
Timeline.beatSeconds = beatSeconds
Timeline.neutral = neutral
Timeline.poseScene = poseScene
Timeline.applyFog = applyFog
Timeline.headAt = headAt
Timeline.gameCameraCFrame = gameCameraCFrame
Timeline.drawPlayerView = drawPlayerView
Timeline.setTime = setTime
Timeline.setPlaying = setPlaying
Timeline.jumpCorner = jumpCorner
Timeline.tickClock = tickClock
Timeline.refreshDuration = refreshDuration

return Timeline
