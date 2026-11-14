--[[
	StoryClient — EL PRÓLOGO de "La Gran Mezcla" (fase D de
	PLAN_HISTORIA_Y_ECONOMIA.md). Segunda versión (13/11/2026), tras el
	dueño: "falta demasiado a nivel de detalle y cine… estás volando, no le
	hiciste animaciones detalladas y vivas, haz todo mejor".

	Lo que cambió respecto al borrador:
	  - LA AFINADORA es un muñeco ARTICULADO (caderas, hombros, cuello) con
	    su controlador: camina hasta un punto (piernas y brazos que se
	    balancean, el cuerpo que sube y baja), gira despacio, mira a lo que
	    le interesa, parpadea, mueve la boca al hablar, gesticula, señala y
	    se agacha. Y SIEMPRE está apoyada: en la consola o, en la plaza,
	    sobre el suelo que encuentra un rayo (antes flotaba fuera del borde).
	  - EL MUNDO VIVE en cada plano: las islas flotan y se mecen; al
	    encenderse sueltan chispas de su color; los pilotos bailan como un
	    vúmetro con la música; el Silencio rueda (cubos que giran) y deja
	    humo; la chispa late con un golpe sordo; la Línea echa chispas,
	    hace un anillo de luz y un clic en cada giro y la cámara tiembla.
	  - CÁMARA DE CINE: cada plano es una base suave (con su ritmo) más un
	    vaivén leve de cámara en mano y temblores puntuales; profundidad de
	    campo en los primeros planos; la Afinadora entra caminando por la
	    consola, se agacha junto a la Línea y luego habla a cámara.
	  - SONIDO: clics de fader, el soplo del Silencio, el latido, los giros.
	  - EL RECORRIDO: ella habla de verdad (boca, gestos), mira y SEÑALA
	    cada sitio, y su retrato del diálogo también habla.

	StoryClient.play(deps)  deps = { UI, setHud(on), music(on),
	  restoreLobby(), uiTarget(name), funnel(step, name), replay(),
	  onDone(reward, failed), tourOnly }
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
local Config = require(Modules:WaitForChild("Config"))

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

local ORIGIN = Vector3.new(7000, 400, 7000)
local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"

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

-- Un sonido de una vez (si el id no existe, no pasa nada).
local function sfx(id, volume, speed)
	if not id then
		return
	end
	local s = new("Sound", { SoundId = id, Volume = volume or 0.5, PlaybackSpeed = speed or 1 }, workspace)
	s:Play()
	task.delay(5, function()
		s:Destroy()
	end)
end
local SOUND = {
	click = Config.sounds and Config.sounds.uiClick,
	ping = Config.sounds and Config.sounds.collect,
	thump = Config.sounds and Config.sounds.crash,
	-- (swoosh.wav no está aprobado en Roblox: la caída, grave)
	whoosh = Config.sounds and Config.sounds.fall,
}

local function lerp(a, b, k)
	return a + (b - a) * k
end

----------------------------------------------------------------------
-- LA AFINADORA, articulada
----------------------------------------------------------------------

--[[
	Un muñeco de cubos con sus articulaciones: las piezas cuelgan de una
	articulación (raíz, cintura, caderas, hombros, cuello) con su posición
	de reposo, y cada fotograma se calculan desde la pose. La raíz está en
	los pies y mira a -Z (su frente).
]]
local Rig = {}
Rig.__index = Rig

--[[
	CODA, el Gran Mezclador (LORE.md): el mismo esqueleto, pero alto en su
	abrigo largo gris de bruma, la capucha caída sobre la cara, los ojos
	apagados y una batuta de director partida en la mano.
]]
local function buildCoda(self, m, add)
	local coat, coatD, shadow = rgb(66, 68, 80), rgb(44, 46, 56), rgb(70, 66, 72)
	for _, side in ipairs({ { "L", "hipL" }, { "R", "hipR" } }) do
		add(side[2], "Leg" .. side[1], Vector3.new(0.7, 1.5, 0.7), { 0, -0.75, 0 }, rgb(36, 36, 44))
		add(side[2], "Boot" .. side[1], Vector3.new(0.8, 0.5, 1.05), { 0, -1.75, -0.05 }, rgb(24, 24, 30))
	end
	add("waist", "Torso", Vector3.new(2.1, 2.2, 1.15), { 0, 1.05, 0 }, coat)
	add("waist", "CoatSkirt", Vector3.new(2.2, 1.7, 1.25), { 0, -0.75, 0.05 }, coatD)
	add("waist", "Collar", Vector3.new(2.3, 0.5, 1.3), { 0, 2.0, 0.05 }, coatD)
	add("waist", "Clasp", Vector3.new(0.35, 0.35, 0.08), { 0, 1.7, -0.62 }, BRASS, Enum.Material.Metal)
	for _, side in ipairs({ { "L", "shL" }, { "R", "shR" } }) do
		add(side[2], "Arm" .. side[1], Vector3.new(0.7, 2.0, 0.7), { 0, -0.9, 0 }, coat)
		add(side[2], "Hand" .. side[1], Vector3.new(0.55, 0.5, 0.55), { 0, -2.05, 0 }, rgb(200, 186, 176))
	end
	-- la batuta partida, en la mano derecha
	add("shR", "Baton", Vector3.new(0.12, 0.12, 1.6), { 0, -2.15, -0.75 }, rgb(230, 224, 210))
	add("shR", "BatonTip", Vector3.new(0.14, 0.14, 0.5), { 0.15, -2.3, -1.75 }, rgb(230, 224, 210), nil, CFrame.Angles(math.rad(20), math.rad(25), 0))
	add("neck", "Head", Vector3.new(1.55, 1.55, 1.45), { 0, 0.8, 0 }, shadow)
	self.eyes = {
		add("neck", "EyeL", Vector3.new(0.22, 0.12, 0.05), { -0.34, 0.85, -0.74 }, rgb(170, 180, 200), Enum.Material.Neon),
		add("neck", "EyeR", Vector3.new(0.22, 0.12, 0.05), { 0.34, 0.85, -0.74 }, rgb(170, 180, 200), Enum.Material.Neon),
	}
	self.eyeOpen = Vector3.new(0.22, 0.12, 0.05)
	self.mouth = add("neck", "Mouth", Vector3.new(0.45, 0.06, 0.05), { 0, 0.4, -0.74 }, rgb(40, 38, 46))
	-- la capucha: arriba, a los lados y detrás, un pelo por delante de la cara
	add("neck", "HoodTop", Vector3.new(1.9, 0.45, 1.8), { 0, 1.75, 0.02 }, coatD)
	add("neck", "HoodL", Vector3.new(0.25, 1.7, 1.8), { -0.92, 0.85, 0.02 }, coatD)
	add("neck", "HoodR", Vector3.new(0.25, 1.7, 1.8), { 0.92, 0.85, 0.02 }, coatD)
	add("neck", "HoodBack", Vector3.new(1.9, 1.7, 0.3), { 0, 0.85, 0.85 }, coatD)
	add("neck", "HoodBrim", Vector3.new(1.9, 0.3, 0.35), { 0, 1.5, -0.85 }, coat)
end

function StoryClient.newAfinadora(parent, kind)
	local self = setmetatable({}, Rig)
	local m = new("Model", { Name = kind == "coda" and "Coda" or "Afinadora" })
	self.model = m
	self.parts = {}
	local skin, hair = rgb(232, 190, 160), rgb(206, 202, 198)
	local sweater, trousers, boots = rgb(146, 52, 66), rgb(70, 58, 64), rgb(52, 36, 28)
	local function add(joint, name, size, off, color, material, rot)
		local p = box(m, size, CFrame.new(), color, material)
		p.Name = name
		table.insert(self.parts, { part = p, joint = joint, off = CFrame.new(off[1], off[2], off[3]) * (rot or CFrame.identity) })
		return p
	end
	local root = add("root", "Root", Vector3.new(2, 0.2, 1.2), { 0, 0.1, 0 }, rgb(0, 0, 0))
	root.Transparency = 1
	m.PrimaryPart = root
	if kind == "coda" then
		buildCoda(self, m, add)
		self.root = CFrame.new()
		self.pose = {
			legL = 0, legR = 0, bob = 0, torso = 0, crouch = 0,
			armL = CFrame.identity, armR = CFrame.identity, headYaw = 0, headPitch = 0,
		}
		self.speed = 4
		self.phase = 0
		self.talking = false
		self.blinkAt = os.clock() + 3
		self.mouthAt = 0
		self.crouch = 0
		m.Parent = parent
		self:apply()
		return self
	end
	-- piernas (de la cadera hacia abajo) y botas
	for _, side in ipairs({ { "L", "hipL" }, { "R", "hipR" } }) do
		add(side[2], "Leg" .. side[1], Vector3.new(0.75, 1.5, 0.75), { 0, -0.75, 0 }, trousers)
		add(side[2], "Boot" .. side[1], Vector3.new(0.85, 0.5, 1.1), { 0, -1.75, -0.05 }, boots)
	end
	-- cuerpo y delantal (de la cintura)
	add("waist", "Torso", Vector3.new(2, 2, 1.1), { 0, 1, 0 }, sweater)
	add("waist", "Apron", Vector3.new(1.6, 2.4, 0.12), { 0, 0.55, -0.6 }, WALNUT_L, Enum.Material.WoodPlanks)
	add("waist", "ApronStrap", Vector3.new(1.7, 0.18, 1.15), { 0, 1.75, 0 }, WALNUT)
	add("waist", "Pocket", Vector3.new(0.7, 0.45, 0.06), { 0, 0.2, -0.68 }, BRASS, Enum.Material.Metal)
	-- brazos (del hombro) y manos
	for _, side in ipairs({ { "L", "shL" }, { "R", "shR" } }) do
		add(side[2], "Arm" .. side[1], Vector3.new(0.65, 1.9, 0.65), { 0, -0.85, 0 }, sweater)
		add(side[2], "Hand" .. side[1], Vector3.new(0.6, 0.5, 0.6), { 0, -2.0, 0 }, skin)
	end
	-- cabeza (del cuello)
	add("neck", "Head", Vector3.new(1.6, 1.6, 1.5), { 0, 0.8, 0 }, skin)
	add("neck", "Hair", Vector3.new(1.72, 0.55, 1.62), { 0, 1.67, 0.02 }, hair)
	add("neck", "HairBack", Vector3.new(1.72, 1.1, 0.4), { 0, 1.1, 0.68 }, hair)
	add("neck", "Bun", Vector3.new(0.75, 0.7, 0.75), { 0, 2.15, 0.45 }, hair)
	self.eyes = {
		add("neck", "EyeL", Vector3.new(0.2, 0.22, 0.05), { -0.36, 0.9, -0.76 }, rgb(40, 30, 30)),
		add("neck", "EyeR", Vector3.new(0.2, 0.22, 0.05), { 0.36, 0.9, -0.76 }, rgb(40, 30, 30)),
	}
	for _, x in ipairs({ -0.36, 0.36 }) do
		local ring = add("neck", "Glass", Vector3.new(0.06, 0.55, 0.55), { x, 0.9, -0.79 }, BRASS, Enum.Material.Metal, CFrame.Angles(0, math.rad(90), 0))
		ring.Shape = Enum.PartType.Cylinder
		ring.Transparency = 0.15
	end
	add("neck", "Bridge", Vector3.new(0.2, 0.06, 0.05), { 0, 0.93, -0.8 }, BRASS, Enum.Material.Metal)
	self.mouth = add("neck", "Mouth", Vector3.new(0.5, 0.08, 0.05), { 0, 0.42, -0.76 }, rgb(150, 70, 70))
	add("neck", "PhonesBand", Vector3.new(1.9, 0.2, 0.3), { 0, 1.95, -0.05 }, BRASS, Enum.Material.Metal)
	add("neck", "PhonesSideL", Vector3.new(0.2, 0.7, 0.3), { -0.95, 1.55, -0.05 }, BRASS, Enum.Material.Metal)
	add("neck", "PhonesSideR", Vector3.new(0.2, 0.7, 0.3), { 0.95, 1.55, -0.05 }, BRASS, Enum.Material.Metal)
	add("neck", "CupL", Vector3.new(0.35, 0.8, 0.8), { -0.95, 0.95, 0 }, WALNUT, Enum.Material.WoodPlanks)
	add("neck", "CupR", Vector3.new(0.35, 0.8, 0.8), { 0.95, 0.95, 0 }, WALNUT, Enum.Material.WoodPlanks)

	self.root = CFrame.new()
	self.pose = {
		legL = 0, legR = 0, bob = 0, torso = 0, crouch = 0,
		armL = CFrame.identity, armR = CFrame.identity, headYaw = 0, headPitch = 0,
	}
	self.speed = 6
	self.phase = 0
	self.talking = false
	self.blinkAt = os.clock() + 2
	self.mouthAt = 0
	self.crouch = 0
	m.Parent = parent
	self:apply()
	return self
end

-- Coloca a la Afinadora (pies en `cf`).
function Rig:place(cf)
	self.root = cf
	self:apply()
end

-- Camina hasta `pos` (en el suelo); `done` al llegar.
function Rig:walkTo(pos, done)
	self.walkTarget = pos
	self.onArrive = done
end

function Rig:face(pos)
	self.faceTarget = pos
end

function Rig:lookAt(pos)
	self.lookTarget = pos
end

function Rig:pointAt(pos)
	self.pointTarget = pos
end

function Rig:talk(on)
	self.talking = on
end

function Rig:setCrouch(k)
	self.crouch = k
end

function Rig:update(dt)
	local t = os.clock()
	local P = self.pose
	local walking = false
	if self.walkTarget then
		local pos = self.root.Position
		local to = (self.walkTarget - pos) * Vector3.new(1, 0, 1)
		if to.Magnitude < 0.15 then
			self.walkTarget = nil
			local f = self.onArrive
			self.onArrive = nil
			if f then
				task.spawn(f)
			end
		else
			local dir = to.Unit
			local stepLen = math.min(to.Magnitude, self.speed * dt)
			-- `backwards`: anda de espaldas (tirando de algo que tiene delante)
			local look = self.root.LookVector:Lerp(self.backwards and -dir or dir, math.min(1, dt * 7))
			local p = pos + dir * stepLen
			self.root = CFrame.lookAt(p, p + Vector3.new(look.X, 0, look.Z))
			walking = true
		end
	elseif self.faceTarget then
		local to = (self.faceTarget - self.root.Position) * Vector3.new(1, 0, 1)
		if to.Magnitude > 0.1 then
			local look = self.root.LookVector:Lerp(to.Unit, math.min(1, dt * 4))
			self.root = CFrame.lookAt(self.root.Position, self.root.Position + Vector3.new(look.X, 0, look.Z))
		end
	end
	if walking then
		self.phase += dt * self.speed * 1.5
	end
	local k = math.min(1, dt * 10)
	local swing = walking and math.sin(self.phase) * 0.6 or 0
	P.legL = lerp(P.legL, swing + self.crouch * 0.9, k)
	P.legR = lerp(P.legR, -swing + self.crouch * 0.5, k)
	P.bob = walking and math.abs(math.sin(self.phase)) * 0.14 or math.sin(t * 1.6) * 0.03
	P.crouch = lerp(P.crouch, self.crouch, math.min(1, dt * 4))
	P.torso = lerp(P.torso, self.crouch * 0.45 + (self.talking and math.sin(t * 2.2) * 0.04 or 0), k)

	-- los brazos: al andar se balancean; al hablar, la derecha gesticula;
	-- al señalar, apunta; agachada, alcanza
	local armL = CFrame.Angles(-swing * 0.7, 0, math.rad(-5))
	local armR = CFrame.Angles(swing * 0.7, 0, math.rad(5))
	if self.talking and not walking then
		armR = CFrame.Angles(math.rad(55 + math.sin(t * 3.1) * 14), 0, math.rad(14 + math.sin(t * 2.3) * 10))
		armL = CFrame.Angles(math.rad(18 + math.sin(t * 2.6 + 1) * 8), 0, math.rad(-8))
	end
	if self.crouch > 0.3 then
		armR = CFrame.Angles(math.rad(70), 0, math.rad(6))
	end
	-- señalar o agarrar: el blanco puede ser un punto o una pieza que se
	-- mueve; con `bothHands`, las dos manos (para tirar del fader)
	local pointAt = self.pointTarget
	if typeof(pointAt) == "Instance" then
		pointAt = pointAt.Parent and (pointAt :: BasePart).Position + (self.gripOffset or Vector3.zero) or nil
	end
	if pointAt then
		local shoulder = (self.root * CFrame.new(1.33, 3.85 - P.crouch * 0.7, 0)).Position
		local dir = self.root:VectorToObjectSpace((pointAt - shoulder).Unit)
		armR = CFrame.fromRotationBetweenVectors(Vector3.new(0, -1, 0), dir)
		if self.bothHands then
			local shoulderL = (self.root * CFrame.new(-1.33, 3.85 - P.crouch * 0.7, 0)).Position
			local dirL = self.root:VectorToObjectSpace((pointAt - shoulderL).Unit)
			armL = CFrame.fromRotationBetweenVectors(Vector3.new(0, -1, 0), dirL)
		end
	end
	P.armL = P.armL:Lerp(armL, k)
	P.armR = P.armR:Lerp(armR, math.min(1, dt * 6))

	-- la cabeza mira a lo que le interesa; al hablar asiente un poco
	local yaw, pitch = math.sin(t * 0.45) * 0.12, 0
	local lookAt = self.lookTarget
	if typeof(lookAt) == "Instance" then
		lookAt = lookAt.Parent and (lookAt :: BasePart).Position or nil
	end
	if lookAt then
		local headAt = (self.root * CFrame.new(0, 4.9, 0)).Position
		local d = self.root:VectorToObjectSpace((lookAt - headAt).Unit)
		yaw = math.clamp(math.atan2(-d.X, -d.Z), -0.9, 0.9)
		pitch = math.clamp(math.asin(math.clamp(d.Y, -1, 1)), -0.5, 0.45)
	end
	if self.talking then
		pitch += math.sin(t * 6.5) * 0.04
	end
	P.headYaw = lerp(P.headYaw, yaw, math.min(1, dt * 5))
	P.headPitch = lerp(P.headPitch, pitch, math.min(1, dt * 5))

	-- parpadear
	if t >= self.blinkAt then
		local open = self.eyeOpen or Vector3.new(0.2, 0.22, 0.05)
		for _, e in ipairs(self.eyes) do
			e.Size = Vector3.new(open.X, 0.04, open.Z)
		end
		if t >= self.blinkAt + 0.12 then
			for _, e in ipairs(self.eyes) do
				e.Size = open
			end
			self.blinkAt = t + 2.5 + math.random() * 3
		end
	end
	-- la boca al hablar: sílabas
	if self.talking then
		if t >= self.mouthAt then
			self.mouthAt = t + 0.07 + math.random() * 0.06
			self.mouth.Size = Vector3.new(0.5 - math.random() * 0.15, 0.08 + math.random() * 0.24, 0.05)
		end
	else
		self.mouth.Size = Vector3.new(0.5, 0.08, 0.05)
	end
	self:apply()
end

function Rig:apply()
	local P = self.pose
	local root = self.root * CFrame.new(0, P.bob - P.crouch * 0.7, 0)
	local waist = root * CFrame.new(0, 2, 0) * CFrame.Angles(-P.torso, 0, 0)
	local joints = {
		root = self.root,
		waist = waist,
		hipL = root * CFrame.new(-0.48, 2, 0) * CFrame.Angles(P.legL, 0, 0),
		hipR = root * CFrame.new(0.48, 2, 0) * CFrame.Angles(P.legR, 0, 0),
		shL = waist * CFrame.new(-1.33, 1.85, 0) * P.armL,
		shR = waist * CFrame.new(1.33, 1.85, 0) * P.armR,
		neck = waist * CFrame.new(0, 2.05, 0) * CFrame.Angles(P.headPitch, P.headYaw, 0),
	}
	for _, e in ipairs(self.parts) do
		e.part.CFrame = joints[e.joint] * e.off
	end
end

-- Que viva sola: un bucle que la anima mientras exista (devuelve parar()).
function Rig:run()
	local conn
	conn = RunService.RenderStepped:Connect(function(dt)
		if not self.model.Parent then
			conn:Disconnect()
			return
		end
		self:update(dt)
	end)
	return function()
		conn:Disconnect()
	end
end

-- Compatibilidad: un modelo quieto (lo usan otros, p. ej. vistas previas).
function StoryClient.buildAfinadora(parent)
	return StoryClient.newAfinadora(parent).model
end

----------------------------------------------------------------------
-- La interfaz: franjas de cine, subtítulos, diálogo con retrato vivo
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
	o.speaker = new("TextLabel", {
		Name = "Speaker", BackgroundTransparency = 1, FontFace = TITLE_FONT, TextSize = 15, TextColor3 = BRASS,
		Text = "", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -64), Size = UDim2.new(0.8, 0, 0, 20), ZIndex = 22,
	}, gui)
	o.subtitle = new("TextLabel", {
		Name = "Subtitle", BackgroundTransparency = 1, FontFace = BODY_FONT, TextSize = 22, TextColor3 = CREAM,
		TextWrapped = true, Text = "", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -18),
		Size = UDim2.new(0.8, 0, 0, 48), ZIndex = 22, TextScaled = true,
	}, gui)
	new("UITextSizeConstraint", { MaxTextSize = 22, MinTextSize = 14 }, o.subtitle)
	o.skip = new("TextButton", {
		Name = "Skip", AutoButtonColor = false, BackgroundColor3 = WALNUT_D, BackgroundTransparency = 0.15,
		FontFace = TITLE_FONT, TextSize = 14, TextColor3 = CREAM, Text = "Saltar",
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 70), Size = UDim2.fromOffset(96, 34), ZIndex = 30,
	}, gui)
	new("UICorner", { CornerRadius = UDim.new(0, 10) }, o.skip)
	new("UIStroke", { Color = BRASS, Thickness = 1.2, Transparency = 0.3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o.skip)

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
	-- el retrato también habla y parpadea
	o.face = StoryClient.newAfinadora(portrait)
	o.face:place(CFrame.Angles(0, math.rad(180), 0))
	local cam = new("Camera", { FieldOfView = 30 }, portrait)
	cam.CFrame = CFrame.lookAt(Vector3.new(0.6, 5.1, 5.4), Vector3.new(0, 4.9, 0))
	portrait.CurrentCamera = cam
	o.faceStop = o.face:run()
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
	o.ring = new("Frame", { Name = "Ring", BackgroundTransparency = 1, Visible = false, ZIndex = 29 }, gui)
	new("UICorner", { CornerRadius = UDim.new(0, 26) }, o.ring)
	new("UIStroke", { Color = BRASS_L, Thickness = 4 }, o.ring)
	return o
end

-- Escribe una frase poco a poco; `talking` (opcional) habla mientras tanto.
local function typeText(label, text, seconds, talkers)
	label.Text = text
	label.MaxVisibleGraphemes = 0
	local total = utf8.len(text) or #text
	local t0 = os.clock()
	for _, r in ipairs(talkers or {}) do
		r:talk(true)
	end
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
		-- sigue hablando un momento después de que sale la frase
		task.wait(0.5)
		for _, r in ipairs(talkers or {}) do
			r:talk(false)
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
local W, D = 140, 54
local TOP = 0.35 -- la cara de arriba de la consola (sobre ORIGIN)

local function emitter(parent, props)
	return new("ParticleEmitter", props, parent)
end

local function buildScene()
	local s = { channels = {}, rings = {} }
	local folder = new("Folder", { Name = "StoryPrologue" }, workspace)
	s.folder = folder
	local O = ORIGIN
	local rng = Random.new(9)
	-- estrellas de cubitos, algunas que titilan
	s.stars = {}
	for k = 1, 110 do
		local dir = Vector3.new(rng:NextNumber(-1, 1), rng:NextNumber(-0.05, 1), rng:NextNumber(-1, 1)).Unit
		local p = box(folder, Vector3.one * rng:NextNumber(0.5, 1.5), O + dir * rng:NextNumber(220, 320), rgb(255, 244, 220), Enum.Material.Neon)
		if k % 3 == 0 then
			table.insert(s.stars, { part = p, phase = rng:NextNumber(0, 6) })
		end
	end
	-- LA CONSOLA
	box(folder, Vector3.new(W, 5, D), O + Vector3.new(0, -2.5, 0), WALNUT, Enum.Material.WoodPlanks)
	box(folder, Vector3.new(W + 1, 0.5, D + 1), O + Vector3.new(0, 0.1, 0), WALNUT_D, Enum.Material.WoodPlanks)
	for _, z in ipairs({ -D / 2 - 0.4, D / 2 + 0.4 }) do
		box(folder, Vector3.new(W + 1.6, 0.6, 0.6), O + Vector3.new(0, 0.4, z), BRASS, Enum.Material.Metal)
	end
	box(folder, Vector3.new(W, 7, 3), CFrame.new(O + Vector3.new(0, -6, -D / 2 - 1)) * CFrame.Angles(math.rad(-25), 0, 0), WALNUT_D, Enum.Material.WoodPlanks)
	for _, x in ipairs({ -W / 2 + 6, W / 2 - 6 }) do
		for _, z in ipairs({ -D / 2 + 6, D / 2 - 6 }) do
			box(folder, Vector3.new(4, 60, 4), O + Vector3.new(x, -35, z), WALNUT_D, Enum.Material.WoodPlanks)
		end
	end
	-- perillas giratorias en fila al fondo (decoran y giran con la música)
	s.knobs = {}
	for k = 0, 17 do
		local x = -W / 2 + 8 + k * 7.4
		local knob = new("Part", {
			Shape = Enum.PartType.Cylinder, Anchored = true, CanCollide = false, CanQuery = false, CastShadow = false,
			Size = Vector3.new(1, 2.2, 2.2), Color = k % 4 == 0 and BRASS or rgb(60, 42, 30), Material = Enum.Material.Metal,
			CFrame = CFrame.new(O + Vector3.new(x, 0.8, 21)) * CFrame.Angles(0, 0, math.rad(90)),
		}, folder)
		local mark = box(folder, Vector3.new(0.3, 0.2, 1), knob.CFrame * CFrame.new(0.55, 0, 0.6), BRASS_L, Enum.Material.Neon)
		table.insert(s.knobs, { knob = knob, mark = mark, base = knob.CFrame, speed = rng:NextNumber(0.3, 1.2), phase = rng:NextNumber(0, 6) })
	end
	-- lámparas bajas sobre la consola
	for k = -2, 2 do
		local lamp = box(folder, Vector3.new(1, 1, 1), O + Vector3.new(k * 30, 9, 12), rgb(0, 0, 0), nil, { Transparency = 1 })
		new("PointLight", { Color = rgb(255, 214, 170), Range = 26, Brightness = 1.1, Shadows = false }, lamp)
	end
	-- LOS CUATRO CANALES
	for i, ch in ipairs(Story.CHANNELS) do
		local x = channelX(i)
		local c = { def = ch, leds = {}, level = 0, lit = false, index = i }
		local color = rgb(ch.color[1], ch.color[2], ch.color[3])
		c.color = color
		box(folder, Vector3.new(2.2, 0.3, 30), O + Vector3.new(x, 0.45, 4), rgb(20, 14, 10))
		c.knobLow = O + Vector3.new(x, 1.3, 16)
		c.knobHigh = O + Vector3.new(x, 1.3, -8)
		c.knob = box(folder, Vector3.new(5, 1.6, 2.6), c.knobLow, BRASS, Enum.Material.Metal)
		for k = 1, 8 do
			c.leds[k] = box(folder, Vector3.new(1.4, 0.5, 1.4), O + Vector3.new(x + 5, 0.45, 18 - k * 3.2), rgb(40, 34, 30))
		end
		local plate = box(folder, Vector3.new(16, 2.4, 0.3), CFrame.new(O + Vector3.new(x, -4.6, -D / 2 - 2.4)) * CFrame.Angles(math.rad(-25), 0, 0), WALNUT_D)
		local sg = new("SurfaceGui", { Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 40, LightInfluence = 0 }, plate)
		c.label = new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), FontFace = TITLE_FONT, TextScaled = true, TextColor3 = rgb(90, 70, 50), Text = ch.label }, sg)
		-- la isla
		local island = new("Model", { Name = "Island_" .. ch.id })
		local level = { theme = ch.cover, world = ch.id }
		pcall(function()
			LevelCovers.build(island, level, (Theme.get(level)))
		end)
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
		c.colors = {}
		for _, d in ipairs(island:GetDescendants()) do
			if d:IsA("BasePart") then
				c.colors[d] = d.Color
			end
		end
		-- su luz y sus chispas
		local anchor = box(folder, Vector3.new(1, 1, 1), c.islandAt + Vector3.new(0, 2, 0), color, nil, { Transparency = 1 })
		c.anchor = anchor
		c.light = new("PointLight", { Color = Color3.new(1, 1, 1):Lerp(color, 0.35), Range = 24, Brightness = 0, Shadows = false }, anchor)
		c.motes = emitter(anchor, {
			Texture = SPARKLE, Color = ColorSequence.new(color:Lerp(Color3.new(1, 1, 1), 0.4)), Rate = 0,
			Lifetime = NumberRange.new(2, 3.5), Speed = NumberRange.new(1, 3), SpreadAngle = Vector2.new(60, 60),
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 0) }),
			LightEmission = 0.8, Acceleration = Vector3.new(0, 1.5, 0),
		})
		s.channels[i] = c
	end
	-- EL MAESTRO
	s.masterX = channelX(4) + CHANNEL_GAP + 6
	box(folder, Vector3.new(2.6, 0.3, 30), O + Vector3.new(s.masterX, 0.45, 4), rgb(20, 14, 10))
	-- el fader maestro empieza ARRIBA: Coda lo baja en su plano
	s.masterHigh = O + Vector3.new(s.masterX, 1.4, -8)
	s.masterLow = O + Vector3.new(s.masterX, 1.4, 16)
	-- el tapón del maestro: metal oscuro con la raya roja de la Línea y
	-- canto de latón (la raya y el canto le siguen en el bucle)
	s.masterKnob = box(folder, Vector3.new(6, 1.8, 3), s.masterHigh, rgb(46, 38, 34), Enum.Material.Metal)
	s.masterTrim = {
		{ part = box(folder, Vector3.new(6.1, 0.3, 0.45), s.masterHigh, LINE, Enum.Material.Neon), off = CFrame.new(0, 0.8, 0) },
		{ part = box(folder, Vector3.new(6.2, 0.25, 3.1), s.masterHigh, BRASS, Enum.Material.Metal), off = CFrame.new(0, -0.6, 0) },
	}
	-- CODA, a la izquierda del maestro, y LIRA delante de él: solo una luz
	-- cálida que canta (LORE.md: nunca se le ve la cara)
	s.coda = StoryClient.newAfinadora(folder, "coda")
	s.codaAt = O + Vector3.new(s.masterX - 9, TOP, 2)
	s.coda:place(CFrame.lookAt(s.codaAt, s.codaAt + Vector3.new(1, 0, 0)))
	new("PointLight", { Color = rgb(190, 200, 230), Range = 12, Brightness = 1.2, Shadows = false }, s.coda.model:FindFirstChild("Torso"))
	s.liraAt = O + Vector3.new(s.masterX - 5.4, TOP + 4.4, 2)
	s.lira = new("Part", {
		Shape = Enum.PartType.Ball, Anchored = true, CanCollide = false, CanQuery = false, CastShadow = false,
		Size = Vector3.one * 1.1, Color = rgb(255, 214, 150), Material = Enum.Material.Neon, Position = s.liraAt,
	}, folder)
	s.liraHalo = new("Part", {
		Shape = Enum.PartType.Ball, Anchored = true, CanCollide = false, CanQuery = false, CastShadow = false,
		Size = Vector3.one * 2.6, Color = rgb(255, 196, 130), Material = Enum.Material.Neon, Transparency = 0.86, Position = s.liraAt,
	}, folder)
	s.liraLight = new("PointLight", { Color = rgb(255, 214, 150), Range = 14, Brightness = 1.6, Shadows = false }, s.lira)
	s.liraFx = emitter(s.lira, {
		Texture = SPARKLE, Color = ColorSequence.new(rgb(255, 226, 170)), Rate = 7, Lifetime = NumberRange.new(1.5, 2.6),
		Speed = NumberRange.new(0.4, 1.1), SpreadAngle = Vector2.new(180, 180), LightEmission = 1, Acceleration = Vector3.new(0, 1.2, 0),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0) }),
	})
	-- LA CHISPA: nace donde se apagó Lira y cae a la mesa
	s.sparkRest = Vector3.new(s.liraAt.X, O.Y + 3.2, s.liraAt.Z)
	s.spark = box(folder, Vector3.new(1.4, 1.4, 1.4), s.liraAt, LINE, Enum.Material.Neon, { Transparency = 1 })
	-- el mismo halo que tenía Lira, ahora rojo: la pista para el final
	s.sparkHalo = new("Part", {
		Shape = Enum.PartType.Ball, Anchored = true, CanCollide = false, CanQuery = false, CastShadow = false,
		Size = Vector3.one * 2.6, Color = rgb(255, 120, 100), Material = Enum.Material.Neon, Transparency = 1, Position = s.liraAt,
	}, folder)
	s.sparkLight = new("PointLight", { Color = LINE, Range = 16, Brightness = 0, Shadows = false }, s.spark)
	s.sparkFx = emitter(s.spark, {
		Texture = SPARKLE, Color = ColorSequence.new(rgb(255, 150, 120)), Rate = 0, Lifetime = NumberRange.new(0.4, 0.9),
		Speed = NumberRange.new(3, 7), SpreadAngle = Vector2.new(180, 180), LightEmission = 1,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) }),
	})
	-- EL SILENCIO: bruma de cubos que ruedan, y su humo
	s.fog = {}
	for k = 1, 52 do
		local size = rng:NextNumber(3, 9)
		local p = box(folder, Vector3.one * size, O + Vector3.new(-W / 2 - 80, rng:NextNumber(-6, 34), rng:NextNumber(-D / 2, D / 2)), rgb(118, 118, 128), nil, { Transparency = 1 })
		s.fog[k] = { part = p, offset = rng:NextNumber(0, 46), y = p.Position.Y, z = p.Position.Z, wobble = rng:NextNumber(0, 6), spin = rng:NextNumber(-0.8, 0.8) }
	end
	s.fogFront = box(folder, Vector3.new(2, 2, 2), O + Vector3.new(-W / 2 - 80, 8, 0), rgb(0, 0, 0), nil, { Transparency = 1 })
	s.smoke = emitter(s.fogFront, {
		Texture = SMOKE, Color = ColorSequence.new(rgb(120, 120, 130)), Rate = 0, Lifetime = NumberRange.new(3, 5),
		Speed = NumberRange.new(2, 5), SpreadAngle = Vector2.new(40, 180), Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-20, 20), Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 8), NumberSequenceKeypoint.new(1, 18) }),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 1) }),
		EmissionDirection = Enum.NormalId.Left,
	})
	-- LA AFINADORA, a oscuras en el borde izquierdo de la consola (encima)
	s.guide = StoryClient.newAfinadora(folder)
	s.guideStart = O + Vector3.new(-64, TOP, -20)
	s.guide:place(CFrame.lookAt(s.guideStart, s.guideStart + Vector3.new(1, 0, 0.6)))
	new("PointLight", { Color = rgb(255, 222, 180), Range = 14, Brightness = 0.9, Shadows = false }, s.guide.model:FindFirstChild("HandL"))
	s.guide.model.Parent = nil
	return s
end

-- Pinta una isla entre su color y el gris (k = 0 color, 1 gris).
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

local function setLeds(c, n)
	for k, led in ipairs(c.leds) do
		local on = k <= n
		led.Material = on and Enum.Material.Neon or Enum.Material.SmoothPlastic
		led.Color = on and (k >= 7 and LINE or c.color) or rgb(40, 34, 30)
	end
end

-- Enciende o apaga un canal entero (fader, isla, luz, chispas, nombre).
local function lightChannel(c, on, seconds)
	c.lit = on
	seconds = seconds or 1.2
	if on then
		tween(c.knob, seconds, { Position = c.knobHigh }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		greyIsland(c, 0, seconds)
		tween(c.light, seconds, { Brightness = 0.9 })
		c.motes.Rate = 8
		tween(c.label, seconds, { TextColor3 = BRASS_L })
		sfx(SOUND.click, 0.5, 0.9 + c.index * 0.05)
	else
		tween(c.knob, 0.6, { Position = c.knobLow }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		greyIsland(c, 1, 1.4)
		tween(c.light, 1, { Brightness = 0 })
		c.motes.Rate = 0
		tween(c.label, 1, { TextColor3 = rgb(90, 70, 50) })
		setLeds(c, 0)
		sfx(SOUND.click, 0.4, 0.6)
	end
end

----------------------------------------------------------------------
-- La cinemática
----------------------------------------------------------------------

local function saveLighting()
	local saved = {
		Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient, ClockTime = Lighting.ClockTime,
		FogColor = Lighting.FogColor, FogStart = Lighting.FogStart, FogEnd = Lighting.FogEnd, Brightness = Lighting.Brightness,
		effects = {},
	}
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmosphere then
		saved.atmosphere = atmosphere
		atmosphere.Parent = nil
	end
	for _, e in ipairs(Lighting:GetChildren()) do
		if e:IsA("PostEffect") then
			saved.effects[e] = e.Enabled
			e.Enabled = false
		end
	end
	return saved
end

local function restoreLighting(saved)
	for _, k in ipairs({ "Ambient", "OutdoorAmbient", "ClockTime", "FogColor", "FogStart", "FogEnd", "Brightness" }) do
		(Lighting :: any)[k] = saved[k]
	end
	if saved.atmosphere then
		saved.atmosphere.Parent = Lighting
	end
	for e, enabled in pairs(saved.effects) do
		if e.Parent then
			e.Enabled = enabled
		end
	end
end

local function cinematic(o, deps, skipped)
	local camera = workspace.CurrentCamera
	local s = buildScene()
	local O = ORIGIN
	local saved = saveLighting()
	Lighting.ClockTime = 0
	Lighting.Ambient = rgb(104, 96, 110)
	Lighting.OutdoorAmbient = rgb(100, 92, 110)
	Lighting.Brightness = 1.4
	Lighting.FogColor = rgb(10, 8, 16)
	Lighting.FogStart = 200
	Lighting.FogEnd = 900
	local cc = new("ColorCorrectionEffect", { Name = "StoryGrade", Saturation = 0, Contrast = 0.08, TintColor = rgb(255, 246, 236) }, Lighting)
	local bloom = new("BloomEffect", { Name = "StoryBloom", Intensity = 0.3, Size = 18, Threshold = 1.6 }, Lighting)
	local dof = new("DepthOfFieldEffect", { Name = "StoryFocus", FarIntensity = 0, NearIntensity = 0, InFocusRadius = 12, FocusDistance = 60 }, Lighting)
	for _, c in ipairs(s.channels) do
		greyIsland(c, 0.85)
		setLeds(c, 0)
	end
	local music = new("Sound", { SoundId = "rbxassetid://9045830879", Volume = 0, Looped = false }, workspace)
	music:Play()
	tween(music, 3, { Volume = 0.45 }, Enum.EasingStyle.Linear)

	-- LA CÁMARA: una base (que tweenean los planos o sigue algo) más el
	-- vaivén de cámara en mano y los temblores.
	camera.CameraType = Enum.CameraType.Scriptable
	local base = new("CFrameValue", { Value = CFrame.lookAt(O + Vector3.new(-26, 66, -100), O + Vector3.new(0, 14, 0)) })
	local follow = nil -- function(dt) -> CFrame (si sigue algo)
	local shake = 0
	local focusOn = nil -- Vector3 a enfocar (profundidad de campo)
	local function shot(fromCF, toCF, seconds, style)
		follow = nil
		base.Value = fromCF
		tween(base, seconds, { Value = toCF }, style or Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	end
	local function look(from, at)
		return CFrame.lookAt(from, at)
	end
	local fogT = -1
	local t0 = os.clock()
	local loop = RunService.RenderStepped:Connect(function(dt)
		local t = os.clock()
		-- la cámara
		local cf = follow and follow(dt) or base.Value
		local hand = CFrame.Angles(math.noise(t * 0.35, 1) * 0.012, math.noise(t * 0.3, 2) * 0.016, math.noise(t * 0.25, 3) * 0.008)
		local jolt = shake > 0 and CFrame.Angles((math.random() - 0.5) * shake, (math.random() - 0.5) * shake, 0) or CFrame.identity
		shake = math.max(0, shake - dt * 0.12)
		camera.CFrame = cf * hand * jolt
		if focusOn then
			dof.FocusDistance = (camera.CFrame.Position - focusOn).Magnitude
		end
		-- las estrellas titilan
		for _, st in ipairs(s.stars) do
			st.part.Transparency = 0.2 + 0.6 * (0.5 + 0.5 * math.sin(t * 1.7 + st.phase))
		end
		-- las islas flotan y se mecen; los pilotos de los canales vivos bailan
		for i, c in ipairs(s.channels) do
			local bobY = math.sin(t * 0.7 + i * 1.3) * 0.7
			c.island:PivotTo(CFrame.new(c.islandAt + Vector3.new(0, bobY, 0)) * CFrame.Angles(0, math.sin(t * 0.25 + i) * 0.08, math.sin(t * 0.4 + i) * 0.02))
			if c.lit then
				local level = 3 + math.floor(5 * (0.5 + 0.5 * math.noise(t * 2.4, i * 3.1)) + 0.5)
				setLeds(c, level)
			end
		end
		-- las perillas del fondo giran despacio
		for _, kb in ipairs(s.knobs) do
			local a = math.sin(t * kb.speed + kb.phase) * 1.2
			kb.knob.CFrame = kb.base * CFrame.Angles(a, 0, 0)
			kb.mark.CFrame = kb.knob.CFrame * CFrame.new(0.55, 0, 0.6)
		end
		-- el Silencio nace en el maestro (donde se deshizo Coda) y rueda
		-- hacia la izquierda, tragándose los canales
		if fogT >= 0 then
			local front = s.masterX + 10 - fogT * 280
			for _, f in ipairs(s.fog) do
				local x = front + f.offset
				f.part.CFrame = CFrame.new(Vector3.new(O.X + x, f.y + math.sin(t * 0.8 + f.wobble) * 1.5, f.z))
					* CFrame.Angles(t * f.spin, t * f.spin * 0.7, 0)
			end
			s.fogFront.Position = O + Vector3.new(front, 8, 0)
		end
		-- Lira respira: su halo late (y el de la chispa, igual)
		if s.liraHalo.Parent and s.liraHalo.Transparency < 1 then
			s.liraHalo.Size = Vector3.one * (2.6 + math.sin(t * 3.4) * 0.35)
		end
		if s.spark.Transparency < 1 then
			s.sparkHalo.Position = s.spark.Position
			s.sparkHalo.Size = Vector3.one * (2.6 + math.sin(t * 3.4) * 0.35)
		end
		for _, trim in ipairs(s.masterTrim) do
			trim.part.CFrame = s.masterKnob.CFrame * trim.off
		end
	end)
	local function hold(seconds)
		local start = os.clock()
		while os.clock() - start < seconds do
			if skipped() then
				return false
			end
			task.wait(0.05)
		end
		return true
	end

	local beats = {}
	beats.open = function(sec)
		shot(look(O + Vector3.new(-26, 66, -100), O + Vector3.new(0, 14, 0)), look(O + Vector3.new(-8, 36, -66), O + Vector3.new(0, 16, 0)), sec)
		tween(o.fade, 2.5, { BackgroundTransparency = 1 })
	end
	beats.channels = function(sec)
		local first, last = channelX(1), channelX(4)
		shot(look(O + Vector3.new(first - 8, 26, -34), O + Vector3.new(first, 22, -6)), look(O + Vector3.new(last + 8, 28, -36), O + Vector3.new(last, 22, -6)), sec)
		focusOn = nil
		for i, c in ipairs(s.channels) do
			task.delay((i - 1) * (sec / 4.6) + 0.4, function()
				lightChannel(c, true)
			end)
		end
		tween(music, sec, { Volume = 0.55 }, Enum.EasingStyle.Linear)
	end
	-- CODA Y LIRA: de perfil, él a la izquierda y la luz que canta delante;
	-- cada nota suelta un anillo. Él tiende la mano, la luz se apaga y Coda
	-- cae de rodillas con la mano todavía tendida.
	beats.coda = function(sec)
		local g = s.coda
		local stop = g:run()
		o.codaStop = stop
		g:lookAt(s.lira)
		-- tres cuartos de frente: se le ve la cara y la luz entre los dos
		local mid = s.codaAt + Vector3.new(1.8, 4.5, 0)
		shot(look(s.codaAt + Vector3.new(8.5, 5.6, 11), mid), look(s.codaAt + Vector3.new(6.2, 5, 7.6), mid + Vector3.new(0, -0.2, 0)), sec, Enum.EasingStyle.Quad)
		focusOn = mid
		tween(dof, 1.5, { FarIntensity = 0.5, NearIntensity = 0.2 })
		tween(music, sec, { Volume = 0.3 }, Enum.EasingStyle.Linear)
		-- canta: la luz late y cada nota suelta un anillo de voz
		local singing = true
		task.spawn(function()
			local k = 0
			while singing and s.lira.Parent do
				k += 1
				tween(s.liraLight, 0.45, { Brightness = 2.4 }, Enum.EasingStyle.Sine)
				local ring = new("Part", {
					Shape = Enum.PartType.Cylinder, Anchored = true, CanCollide = false, CanQuery = false, CastShadow = false,
					Size = Vector3.new(0.08, 1.4, 1.4), Material = Enum.Material.Neon, Color = rgb(255, 214, 160), Transparency = 0.2,
					CFrame = CFrame.new(s.liraAt) * CFrame.Angles(0, math.rad(90 * (k % 2)), 0),
				}, s.folder)
				tween(ring, 1.4, { Size = Vector3.new(0.08, 7, 7), Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				sfx(SOUND.ping, 0.12, 1.1 + ({ 0, 0.12, 0.25, 0.12 })[k % 4 + 1])
				task.wait(0.45)
				tween(s.liraLight, 0.45, { Brightness = 1.3 }, Enum.EasingStyle.Sine)
				task.wait(0.45)
			end
		end)
		task.delay(sec * 0.3, function()
			g:pointAt(s.liraAt)
		end)
		task.delay(sec * 0.55, function()
			-- se apaga: la última nota se queda colgando y se va
			singing = false
			s.liraFx:Emit(30)
			s.liraFx.Rate = 0
			tween(s.lira, 2.4, { Transparency = 1, Size = Vector3.one * 0.25 }, Enum.EasingStyle.Sine)
			tween(s.liraHalo, 1.6, { Transparency = 1 }, Enum.EasingStyle.Sine)
			tween(s.liraLight, 2.4, { Brightness = 0 })
			tween(music, 2.4, { Volume = 0.12 }, Enum.EasingStyle.Linear)
			sfx(SOUND.ping, 0.25, 0.55)
		end)
		task.delay(sec * 0.72, function()
			-- de rodillas, la mano aún tendida hacia donde estaba
			g:pointAt(nil)
			g:setCrouch(1)
			g:lookAt(s.liraAt - Vector3.new(0, 3.5, 0))
			sfx(SOUND.thump, 0.35, 0.5)
		end)
	end
	-- EL FUNDIDO, en tres planos: (1) de frente, tras el fader maestro, dice
	-- su frase con las manos en él; (2) lo arrastra hacia sí en dos tirones,
	-- andando de espaldas, y a cada tirón los canales se apagan; (3) se
	-- deshace en bruma gris, y de ella nace el Silencio.
	beats.fade = function(sec)
		local g = s.coda
		local knob = s.masterKnob
		local GRIP = 2.6 -- de pie a 2,6 studs del centro del fader
		local function standAt(z)
			return Vector3.new(knob.Position.X, s.codaAt.Y, z + GRIP)
		end
		-- (1) corte: de pie tras el fader, mirándolo
		g.crouch, g.pose.crouch = 0.45, 0.45
		local p0 = standAt(knob.Position.Z)
		g:place(CFrame.lookAt(p0, p0 - Vector3.new(0, 0, 1)))
		g.gripOffset = Vector3.new(0, 0.9, 1.5)
		g.bothHands = true
		g:pointAt(knob)
		g:lookAt(nil)
		g:face(nil)
		local head = function()
			return (g.root * CFrame.new(0, 4.4, 0)).Position
		end
		local h0 = head()
		shot(look(h0 + Vector3.new(4.5, -1.2, -9), h0), look(h0 + Vector3.new(3, -0.9, -6.5), h0), sec * 0.28, Enum.EasingStyle.Sine)
		focusOn = h0
		tween(dof, 1, { FarIntensity = 0.45, NearIntensity = 0.25 })
		tween(music, sec * 0.3, { Volume = 0.1 }, Enum.EasingStyle.Linear)
		g:talk(true)
		task.delay(sec * 0.22, function()
			g:talk(false)
		end)
		-- (2) los dos tirones; la cámara le sigue de frente
		local function tug(toZ, seconds, final)
			local goal = Vector3.new(knob.Position.X, knob.Position.Y, toZ)
			g.speed = math.abs(toZ - knob.Position.Z) / seconds
			g.backwards = true
			g:walkTo(standAt(toZ))
			tween(knob, seconds, { Position = goal }, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
			sfx(SOUND.whoosh, 0.35, 0.5)
			task.delay(seconds, function()
				sfx(SOUND.thump, final and 0.9 or 0.6, final and 0.32 or 0.42)
				shake = final and 0.045 or 0.02
				for i, c in ipairs(s.channels) do
					if final then
						c.lit = false
						setLeds(c, 0)
						tween(c.light, 0.25, { Brightness = 0.25 })
						c.motes.Rate = 0
					elseif i % 2 == 0 then
						-- el primer tirón: la mitad de los pilotos parpadea y cae
						c.lit = false
						setLeds(c, 1)
						tween(c.light, 0.3, { Brightness = 0.5 })
						task.delay(0.5, function()
							c.lit = true
						end)
					end
				end
				if final then
					tween(music, 0.5, { Volume = 0.015 })
					for _, e in ipairs(g.eyes) do
						tween(e, 0.8, { Color = rgb(60, 62, 72) })
					end
				end
			end)
		end
		task.delay(sec * 0.28, function()
			follow = function()
				local h = head()
				return CFrame.lookAt(h + Vector3.new(3.2, -0.6, -7.2), h + Vector3.new(0, -0.6, 0))
			end
			focusOn = nil
			tug(knob.Position.Z + 8, 1.3, false)
			task.delay(1.9, function()
				tug(s.masterLow.Z, 2.2, true)
			end)
		end)
		task.delay(sec * 0.74, function()
			-- (3) se deshace: su cuerpo se vuelve bruma de cubos que se esparce
			local h = head()
			shot(look(h + Vector3.new(3.2, -0.6, -7.2), h), look(h + Vector3.new(7, 3, -16), h), sec * 0.26, Enum.EasingStyle.Quad)
			g:pointAt(nil)
			g.bothHands = false
			local at = g.root.Position + Vector3.new(0, 3, 0)
			for _ = 1, 26 do
				local size = math.random() * 1.6 + 0.6
				local cube = box(s.folder, Vector3.one * size, at + Vector3.new(math.random() * 2 - 1, math.random() * 4 - 2, math.random() * 2 - 1), rgb(118, 118, 128), nil, { Transparency = 0.2 })
				local dir = Vector3.new(math.random() * 2 - 1, math.random() * 1.2, math.random() * 2 - 1).Unit
				tween(cube, 2.4, { CFrame = CFrame.new(cube.Position + dir * (8 + math.random() * 10)) * CFrame.Angles(math.random() * 3, math.random() * 3, 0), Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			end
			for _, d in ipairs(g.model:GetDescendants()) do
				if d:IsA("BasePart") and d.Transparency < 1 then
					tween(d, 1.6, { Transparency = 1, Color = rgb(120, 120, 130) })
				end
			end
			s.smoke.Rate = 0
			s.fogFront.Position = at
			s.smoke:Emit(12)
		end)
	end
	beats.silence = function(sec)
		shot(look(O + Vector3.new(-86, 26, -52), O + Vector3.new(0, 14, 0)) * CFrame.Angles(0, 0, math.rad(-6)), look(O + Vector3.new(-46, 32, -76), O + Vector3.new(10, 14, 0)) * CFrame.Angles(0, 0, math.rad(4)), sec)
		sfx(SOUND.whoosh, 0.8, 0.6)
		focusOn = nil
		dof.FarIntensity, dof.NearIntensity, dof.FocusDistance = 0.08, 0, 70
		for _, f in ipairs(s.fog) do
			tween(f.part, 1.5, { Transparency = 0.2 })
		end
		s.smoke.Rate = 14
		fogT = 0
		local v = new("NumberValue", { Value = 0 })
		v.Changed:Connect(function(x)
			fogT = x
		end)
		tween(v, sec, { Value = 1.2 }, Enum.EasingStyle.Linear)
		tween(cc, sec, { Saturation = -0.35 }, Enum.EasingStyle.Linear)
		-- cada canal se apaga justo cuando la bruma le llega (del maestro
		-- hacia la izquierda: los graves primero, la melodía al final)
		local fogSpeed = 280 * 1.2 / sec
		for _, c in ipairs(s.channels) do
			local reach = (s.masterX + 10 - channelX(c.index)) / fogSpeed
			task.delay(reach, function()
				lightChannel(c, false)
				shake = 0.012
			end)
		end
		tween(music, sec, { Volume = 0.06 }, Enum.EasingStyle.Linear)
	end
	beats.spark = function(sec)
		local at = s.sparkRest
		shot(look(at + Vector3.new(-18, 10, -22), at), look(at + Vector3.new(-7, 4, -9), at), sec, Enum.EasingStyle.Quad)
		focusOn = at
		tween(dof, 1.5, { FarIntensity = 0.55, NearIntensity = 0.2 })
		for _, f in ipairs(s.fog) do
			tween(f.part, 2.5, { Transparency = 1 })
		end
		s.smoke.Rate = 0
		task.delay(1.1, function()
			-- la última nota de Lira, roja, cae despacio sobre la mesa
			s.spark.Position = s.liraAt
			s.spark.Transparency = 0
			tween(s.sparkHalo, 0.8, { Transparency = 0.86 })
			tween(s.spark, 1.2, { Position = s.sparkRest }, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out)
			tween(s.sparkLight, 0.6, { Brightness = 3 })
			for k = 1, 5 do
				task.delay(k * 1.05, function()
					-- el latido: crece, suelta chispas y suena sordo
					s.spark.Size = Vector3.one * 2.1
					tween(s.spark, 0.5, { Size = Vector3.one * 1.4 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
					s.sparkFx:Emit(12)
					sfx(SOUND.thump, 0.5, 0.45)
					shake = 0.006
				end)
			end
		end)
		tween(music, sec, { Volume = 0.35 }, Enum.EasingStyle.Linear)
	end
	beats.line = function(sec)
		tween(cc, sec * 0.7, { Saturation = 0 }, Enum.EasingStyle.Linear)
		tween(dof, 1, { FarIntensity = 0.25, NearIntensity = 0 })
		local y = 1.4
		local points = {}
		local x, z = s.sparkRest.X - O.X, s.sparkRest.Z - O.Z
		local O2 = O + Vector3.new(0, y, 0)
		table.insert(points, O2 + Vector3.new(x, 0, z))
		for _, leg in ipairs({ { 0, -14 }, { -26, 0 }, { 0, 12 }, { -24, 0 }, { 0, -16 }, { -26, 0 }, { 0, 14 }, { -38, 0 } }) do
			x += leg[1]
			z += leg[2]
			table.insert(points, O2 + Vector3.new(x, 0, z))
		end
		s.lineEnd = points[#points]
		local total = 0
		for k = 1, #points - 1 do
			total += (points[k + 1] - points[k]).Magnitude
		end
		local speed = total / (sec - 1.5)
		local head = s.spark
		head.Size = Vector3.one * 1.6
		s.sparkFx.Rate = 20
		local segs = {}
		for k = 1, #points - 1 do
			segs[k] = box(s.folder, Vector3.new(0.1, 0.1, 0.1), O - Vector3.new(0, 80, 0), LINE)
		end
		local start = os.clock()
		local turned = 1
		local springDone = false
		follow = function()
			local at = head.Position
			return CFrame.lookAt(at + Vector3.new(16, 20, -20), at)
		end
		focusOn = nil
		local conn
		conn = RunService.RenderStepped:Connect(function()
			local d = (os.clock() - start) * speed
			local acc = 0
			local at = points[1]
			for k = 1, #points - 1 do
				local a, b = points[k], points[k + 1]
				local len = (b - a).Magnitude
				local shown = math.clamp(d - acc, 0, len)
				local dir = (b - a).Unit
				if shown > 0 then
					local tip = a + dir * shown
					segs[k].CFrame = CFrame.lookAt((a + tip) / 2, tip + dir * 0.01)
					segs[k].Size = Vector3.new(1.6, 1.6, shown + 1.6)
					at = tip
				end
				-- cada giro: anillo de luz, clic y un golpe de cámara
				if d >= acc + len and k >= turned and k < #points - 1 then
					turned = k + 1
					local ring = new("Part", {
						Shape = Enum.PartType.Cylinder, Anchored = true, CanCollide = false, CanQuery = false, CastShadow = false,
						Size = Vector3.new(0.2, 2, 2), Material = Enum.Material.Neon, Color = rgb(255, 170, 150),
						CFrame = CFrame.new(b) * CFrame.Angles(0, 0, math.rad(90)),
					}, s.folder)
					tween(ring, 0.6, { Size = Vector3.new(0.2, 9, 9), Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
					sfx(SOUND.ping, 0.35, 0.8 + (k % 3) * 0.1)
					shake = 0.008
				end
				acc += len
			end
			head.Position = at + Vector3.new(0, 0.3, 0)
			if not springDone and at.X < O.X + channelX(1) + 8 then
				springDone = true
				lightChannel(s.channels[1], true, 1.5)
			end
			if d >= total or skipped() then
				s.sparkFx.Rate = 4
				conn:Disconnect()
			end
		end)
		tween(music, 2, { Volume = 0.5 })
	end
	beats.guide = function(sec)
		-- la Afinadora sale de la oscuridad caminando por la consola hasta
		-- la Línea, se agacha a mirarla, se levanta y habla a cámara
		local g = s.guide
		g.model.Parent = s.folder
		local stop = g:run()
		local lineAt = s.lineEnd or (O + Vector3.new(-45, 1.4, 2))
		-- (la Línea acaba a la izquierda del canal 1: nada tapa el primer plano)
		local stand = Vector3.new(lineAt.X - 4, O.Y + TOP, lineAt.Z - 6)
		g.speed = 5
		g:lookAt(lineAt)
		g:walkTo(stand, function()
			g:face(lineAt)
			g:setCrouch(1)
			task.wait(1.6)
			g:setCrouch(0)
			task.wait(0.4)
			-- a cámara
			local cam = workspace.CurrentCamera.CFrame.Position
			g:face(cam)
			g:lookAt(cam)
		end)
		follow = function()
			local p = g.root.Position
			return CFrame.lookAt(p + Vector3.new(-10, 8, -15), p + Vector3.new(0, 3.4, 0))
		end
		focusOn = g.root.Position
		tween(dof, 1, { FarIntensity = 0.6, NearIntensity = 0.3 })
		task.delay(sec * 0.45, function()
			-- primer plano: la cara mientras habla
			local headAt = (g.root * CFrame.new(0, 4.9, 0)).Position
			local front = (g.root.LookVector * Vector3.new(1, 0, 1))
			front = front.Magnitude > 0 and front.Unit or Vector3.new(0, 0, -1)
			local fromCF = look(headAt + front * 13 + Vector3.new(3, 1.5, 0), headAt)
			local toCF = look(headAt + front * 8 + Vector3.new(1.6, 0.6, 0), headAt)
			shot(fromCF, toCF, sec * 0.55, Enum.EasingStyle.Quad)
			focusOn = headAt
		end)
		o.guideRig = g
		task.delay(sec + 0.5, stop)
	end
	beats.close = function(sec)
		tween(o.fade, sec * 0.8, { BackgroundTransparency = 0 })
		tween(music, sec, { Volume = 0 })
	end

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
		local ok, err = pcall(beats[shotDef.beat], shotDef.seconds)
		if not ok then
			warn("[StoryClient] plano " .. shotDef.beat .. ": " .. tostring(err))
		end
		-- en el plano de la Afinadora, la frase (y su nombre) van cuando ya
		-- habla a cámara; mientras, se va la frase anterior
		local delayText = shotDef.beat == "guide" and shotDef.seconds * 0.45 or 0
		if delayText > 0 then
			o.speaker.Text = ""
			o.subtitle.Text = ""
		end
		task.delay(delayText, function()
			if not skipped() then
				o.speaker.Text = shotDef.speaker and string.upper(shotDef.speaker) or ""
				typeText(o.subtitle, shotDef.text, math.min(2.4, #shotDef.text / 28), o.guideRig and { o.guideRig } or nil)
			end
		end)
		if not hold(shotDef.seconds) then
			break
		end
	end
	o.fade.BackgroundTransparency = 0
	loop:Disconnect()
	music:Destroy()
	cc:Destroy()
	bloom:Destroy()
	dof:Destroy()
	base:Destroy()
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

-- El suelo bajo un punto (para que nadie flote).
local function groundAt(pos, ignore)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore or {}
	local hit = workspace:Raycast(pos + Vector3.new(0, 20, 0), Vector3.new(0, -80, 0), params)
	return hit and hit.Position or pos
end

local function tour(o, deps, skippedTour, firstStep)
	local camera = workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Scriptable
	local plazaAt = findTarget("Plaza") or Vector3.new(-9000, 5, -9000)
	local guide = StoryClient.newAfinadora(workspace)
	guide.model.Name = "AfinadoraPlaza"
	local stopGuide = guide:run()
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local me = hrp and hrp.Position or plazaAt
	-- de pie a unos pasos de ti, en el suelo de verdad, mirándote
	local spot = hrp and (hrp.CFrame * CFrame.new(4, 0, -6)).Position or (plazaAt + Vector3.new(4, 0, -6))
	spot = groundAt(spot, { guide.model, char })
	guide:place(CFrame.lookAt(spot, Vector3.new(me.X, spot.Y, me.Z)))
	guide:lookAt(me + Vector3.new(0, 1.5, 0))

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
		local eye = target - fromDir.Unit * dist + Vector3.new(0, dist * 0.55, 0)
		if first then
			eye = target + Vector3.new(-30, 36, 40)
		end
		local v = new("CFrameValue", { Value = camera.CFrame })
		local conn = v.Changed:Connect(function(cf)
			camera.CFrame = cf
		end)
		local t = tween(v, 1.6, { Value = CFrame.lookAt(eye, target) }, Enum.EasingStyle.Sine)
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
		-- ella se gira y señala hacia el sitio (no en la plaza misma)
		if target and stop.find ~= "Plaza" then
			guide:face(target)
			guide:lookAt(target)
			guide:pointAt(target + Vector3.new(0, 4, 0))
		else
			guide:pointAt(nil)
			guide:face(me)
			guide:lookAt(me + Vector3.new(0, 1.5, 0))
		end
		if target then
			moveCamera(target, size, i == 1)
		end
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
		-- habla ella en la plaza y su retrato
		typeText(o.dlgText, stop.text, math.min(2.6, #stop.text / 30), { guide, o.face })
		-- deja de señalar al cabo de un momento
		task.delay(2.2, function()
			if guide.pointTarget then
				guide:pointAt(nil)
			end
		end)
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
	guide:pointAt(nil)
	guide:talk(false)
	-- se queda en la plaza: hablarle repite el recorrido
	local prompt = new("ProximityPrompt", {
		ActionText = "Hablar", ObjectText = Story.GUIDE_NAME, HoldDuration = 0, MaxActivationDistance = 12, RequiresLineOfSight = false,
	}, guide.model:FindFirstChild("Torso"))
	prompt.Triggered:Connect(function()
		if deps.replay then
			deps.replay()
		end
	end)
	-- mira a quien pasa cerca
	task.spawn(function()
		while guide.model.Parent do
			local c = player.Character
			local r = c and c:FindFirstChild("HumanoidRootPart")
			if r and (r.Position - guide.root.Position).Magnitude < 24 then
				guide:lookAt(r.Position + Vector3.new(0, 1.5, 0))
			else
				guide:lookAt(nil)
			end
			task.wait(0.3)
		end
	end)
	camera.CameraType = Enum.CameraType.Custom
	o.guideStop = stopGuide
	return step
end

----------------------------------------------------------------------
-- Todo junto
----------------------------------------------------------------------

local running = false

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
		if deps.restoreLobby then
			deps.restoreLobby()
		end
		if deps.music then
			deps.music(true)
		end
		tween(o.fade, 1.2, { BackgroundTransparency = 1 })
		inTour = true
		tour(o, deps, function()
			return skipTour
		end, step)
	end)
	if not ok then
		warn("[StoryClient] " .. tostring(err))
	end
	workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	if humanoid then
		humanoid.WalkSpeed = walk or 16
		humanoid.JumpPower = jump or 50
	end
	if deps.setHud then
		deps.setHud(true)
	end
	if o.faceStop then
		o.faceStop()
	end
	o.gui:Destroy()
	running = false
	if not ok then
		if deps.onDone then
			deps.onDone(nil, true)
		end
		return
	end
	local reward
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
