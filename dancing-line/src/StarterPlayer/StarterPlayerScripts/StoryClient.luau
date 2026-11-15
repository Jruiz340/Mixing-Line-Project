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
-- (14/11/2026, H3) las Pistas, sus planetas y el reloj del ritmo
local Pistas = require(Modules:WaitForChild("Pistas"))
local PistaWorlds = require(Modules:WaitForChild("PistaWorlds"))
local Beat = require(Modules:WaitForChild("Beat"))
local UserInputService = game:GetService("UserInputService")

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
--[[
	(13/11/2026, tercera vuelta: "hay que mejorar los sonidos") EL DISEÑO DE
	SONIDO del prólogo: efectos de las librerías gratuitas oficiales de
	Roblox (Pro Sound Effects y APM Music), comprobados en Studio.
	  bed      zumbido grave del vacío bajo la Mesa (bucle)
	  choir    coro oscuro: Coda y el Silencio
	  musicbox la canción de Lira: una caja de música (que se frena al morir)
	  chimes   campanillas: un canal que se enciende
	  slide    el fader arrastrado sobre la madera
	  boom     el golpe del fader maestro al fondo; sub, el temblor
	  inhale   un soplo al revés: el Silencio toma aire
	  wind     el viento del Silencio (bucle)
	  heart    el latido de la chispa (bucle, 96 por minuto)
	  step     un paso sobre la madera
	  whoosh   el corte de cámara
]]
local AUDIO = {
	bed = "rbxassetid://9112795463",
	choir = "rbxassetid://9125602882",
	musicbox = "rbxassetid://9043210085",
	chimes = "rbxassetid://9119447936",
	slide = "rbxassetid://9119199370",
	boom = "rbxassetid://9125404320",
	sub = "rbxassetid://9126009571",
	inhale = "rbxassetid://9120699200",
	wind = "rbxassetid://9119462099",
	heart = "rbxassetid://9043365842",
	step = "rbxassetid://9120880067",
	whoosh = "rbxassetid://9126228631",
	-- (14/11) la palanca del Gran Fader: metal que se arrastra
	lever = "rbxassetid://9125690552",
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
	(13/11/2026, tercera vuelta: "hay que mejorar la calidad de animación")
	EL ESQUELETO, ahora con RODILLAS y CODOS:
	  raíz ─ cintura ─ cuello
	       │         ├ hombro ─ codo        (brazo y antebrazo + mano)
	       │         └ falda               (el faldón del abrigo / el delantal)
	       └ cadera ─ rodilla               (muslo y espinilla + bota)
	Las medidas: cadera a 2 del suelo; muslo 0,8; espinilla con bota 1,2.
	Al andar la rodilla se dobla en el paso, la cadera gira contra los
	hombros, los codos se doblan con el balanceo y el faldón se queda atrás;
	quieto, respira y reparte el peso; arrodillado, una rodilla en el suelo.
]]
local THIGH = 0.8

-- Las piernas y los brazos (comunes a los dos personajes).
local function limbs(add, cloth, boots, sleeve, skin, armW)
	for _, side in ipairs({ { "L", "hipL", "kneeL" }, { "R", "hipR", "kneeR" } }) do
		add(side[2], "Thigh" .. side[1], Vector3.new(0.74, 0.86, 0.74), { 0, -0.42, 0 }, cloth)
		add(side[3], "Shin" .. side[1], Vector3.new(0.7, 0.8, 0.7), { 0, -0.38, 0 }, cloth)
		add(side[3], "Boot" .. side[1], Vector3.new(0.84, 0.44, 1.08), { 0, -0.98, -0.08 }, boots)
	end
	for _, side in ipairs({ { "L", "shL", "elbowL" }, { "R", "shR", "elbowR" } }) do
		add(side[2], "Arm" .. side[1], Vector3.new(armW, 1.02, armW), { 0, -0.45, 0 }, sleeve)
		add(side[3], "Forearm" .. side[1], Vector3.new(armW - 0.04, 0.92, armW - 0.04), { 0, -0.42, 0 }, sleeve)
		add(side[3], "Hand" .. side[1], Vector3.new(0.56, 0.5, 0.56), { 0, -1.04, 0 }, skin)
	end
end

--[[
	CODA, el Gran Mezclador (LORE.md, "Coda, más a fondo"; GUION_PROLOGO.md).
	ANTES: abrigo azul noche de faldones, chaleco verde azulado, pañuelo
	granate, barba corta, los auriculares de latón al cuello (regalo de Aria)
	y su batuta. DESPUÉS (el Director del Silencio): el mismo cuerpo sin
	color, capucha con pico y la cara en sombra con dos ojos pálidos, los
	auriculares rotos, la batuta partida, y cubos grises que le caen de los
	hombros como ceniza (`aura`).
]]
local CODA_SKIN, CODA_SHADOW = rgb(198, 162, 138), rgb(62, 60, 68)
-- (14/11/2026, GUION_PROLOGO.md) Coda tiene dos aspectos: "before" (el
-- alumno brillante y el padre) y "after" (el Director del Silencio). Cada
-- pieza guarda sus dos colores; algunas solo existen en uno de los dos.
local function buildCoda(self, m, add)
	self.looks = {}
	local function dual(part, before, after, only)
		self.looks[part] = { before = before, after = after, only = only }
		return part
	end
	local NAVY, NAVY_D = rgb(40, 52, 88), rgb(26, 34, 62)
	local ASH, ASH_D = rgb(86, 88, 98), rgb(56, 58, 68)
	local HAIR = rgb(54, 42, 36)
	limbs(add, rgb(30, 32, 42), rgb(22, 22, 28), NAVY, CODA_SKIN, 0.66)
	for _, name in ipairs({ "ThighL", "ThighR", "ShinL", "ShinR" }) do
		dual(m:FindFirstChild(name), rgb(30, 32, 42), rgb(48, 48, 56))
	end
	for _, name in ipairs({ "ArmL", "ArmR", "ForearmL", "ForearmR" }) do
		dual(m:FindFirstChild(name), NAVY, ASH)
	end
	for _, name in ipairs({ "HandL", "HandR" }) do
		dual(m:FindFirstChild(name), CODA_SKIN, rgb(150, 146, 150))
	end
	-- el abrigo de faldones, abierto, con chaleco, camisa y pañuelo
	dual(add("waist", "Torso", Vector3.new(2.1, 2.2, 1.15), { 0, 1.05, 0 }, NAVY), NAVY, ASH)
	dual(add("waist", "Vest", Vector3.new(1.0, 1.55, 0.08), { 0, 1.1, -0.6 }, rgb(34, 86, 90)), rgb(34, 86, 90), ASH_D)
	for i = 1, 3 do
		dual(add("waist", "Button" .. i, Vector3.new(0.16, 0.16, 0.06), { 0, 0.5 + i * 0.36, -0.66 }, BRASS, Enum.Material.Metal), BRASS, rgb(118, 114, 108))
	end
	dual(add("waist", "Shirt", Vector3.new(0.9, 0.42, 0.1), { 0, 1.92, -0.62 }, rgb(232, 226, 212)), rgb(232, 226, 212), rgb(138, 138, 144))
	dual(add("waist", "Cravat", Vector3.new(0.34, 0.5, 0.1), { 0, 1.62, -0.67 }, rgb(124, 36, 46)), rgb(124, 36, 46), rgb(70, 68, 76))
	dual(add("waist", "LapelL", Vector3.new(0.34, 1.4, 0.1), { -0.58, 1.3, -0.61 }, NAVY_D), NAVY_D, ASH_D)
	dual(add("waist", "LapelR", Vector3.new(0.34, 1.4, 0.1), { 0.58, 1.3, -0.61 }, NAVY_D), NAVY_D, ASH_D)
	dual(add("waist", "Collar", Vector3.new(2.2, 0.5, 1.25), { 0, 2.05, 0.1 }, NAVY_D), NAVY_D, ASH_D)
	-- los faldones: dos lados delante y dos colas detrás (ondean al andar)
	dual(add("skirt", "SkirtL", Vector3.new(0.9, 1.5, 1.2), { -0.62, -1.0, 0.02 }, NAVY), NAVY, ASH)
	dual(add("skirt", "SkirtR", Vector3.new(0.9, 1.5, 1.2), { 0.62, -1.0, 0.02 }, NAVY), NAVY, ASH)
	dual(add("skirt", "TailL", Vector3.new(0.95, 2.1, 0.22), { -0.5, -1.25, 0.56 }, NAVY_D), NAVY_D, ASH_D)
	dual(add("skirt", "TailR", Vector3.new(0.95, 2.1, 0.22), { 0.5, -1.25, 0.56 }, NAVY_D), NAVY_D, ASH_D)
	-- los auriculares de latón al cuello (el regalo de Aria); después, rotos
	dual(add("waist", "PhonesNeck", Vector3.new(1.9, 0.22, 0.3), { 0, 2.32, 0.35 }, BRASS, Enum.Material.Metal), BRASS, rgb(108, 102, 94))
	dual(add("waist", "PhoneCupL", Vector3.new(0.36, 0.72, 0.72), { -1.0, 2.12, -0.05 }, WALNUT, Enum.Material.WoodPlanks), WALNUT, rgb(58, 54, 52))
	dual(add("waist", "PhoneCupR", Vector3.new(0.36, 0.72, 0.72), { 1.0, 2.12, -0.05 }, WALNUT, Enum.Material.WoodPlanks), WALNUT, rgb(58, 54, 52))
	dual(add("waist", "PhoneCrack", Vector3.new(0.4, 0.08, 0.76), { 1.0, 2.2, -0.05 }, rgb(26, 26, 30), nil, CFrame.Angles(math.rad(25), 0, 0)), rgb(26, 26, 30), rgb(26, 26, 30), "after")
	-- la batuta: entera antes, partida después
	dual(add("elbowR", "BatonGrip", Vector3.new(0.18, 0.18, 0.42), { 0, -1.12, -0.12 }, BRASS, Enum.Material.Metal), BRASS, rgb(108, 102, 94))
	dual(add("elbowR", "Baton", Vector3.new(0.11, 0.11, 2.0), { 0, -1.12, -1.3 }, rgb(236, 230, 214)), rgb(236, 230, 214), rgb(236, 230, 214), "before")
	dual(add("elbowR", "BatonBroken", Vector3.new(0.11, 0.11, 0.9), { 0, -1.12, -0.75 }, rgb(200, 196, 188)), rgb(200, 196, 188), rgb(200, 196, 188), "after")
	-- la cabeza: cara, barba corta, cejas, pelo
	self.head = dual(add("neck", "Head", Vector3.new(1.55, 1.55, 1.45), { 0, 0.8, 0 }, CODA_SKIN), CODA_SKIN, CODA_SHADOW)
	self.eyes = {
		add("neck", "EyeL", Vector3.new(0.22, 0.13, 0.05), { -0.34, 0.86, -0.74 }, rgb(40, 32, 30)),
		add("neck", "EyeR", Vector3.new(0.22, 0.13, 0.05), { 0.34, 0.86, -0.74 }, rgb(40, 32, 30)),
	}
	self.eyeOpen = Vector3.new(0.22, 0.13, 0.05)
	dual(add("neck", "Brows", Vector3.new(1.0, 0.12, 0.05), { 0, 1.1, -0.74 }, rgb(44, 34, 30)), rgb(44, 34, 30), rgb(50, 50, 56))
	dual(add("neck", "Beard", Vector3.new(1.3, 0.48, 0.12), { 0, 0.3, -0.72 }, HAIR), HAIR, rgb(96, 96, 102))
	dual(add("neck", "Moustache", Vector3.new(0.62, 0.12, 0.06), { 0, 0.56, -0.77 }, HAIR), HAIR, rgb(96, 96, 102))
	self.mouth = add("neck", "Mouth", Vector3.new(0.45, 0.06, 0.05), { 0, 0.43, -0.8 }, rgb(70, 40, 38))
	dual(add("neck", "HairTop", Vector3.new(1.66, 0.42, 1.55), { 0, 1.68, 0.03 }, HAIR), HAIR, HAIR, "before")
	dual(add("neck", "HairBack", Vector3.new(1.66, 1.0, 0.36), { 0, 1.15, 0.6 }, HAIR), HAIR, HAIR, "before")
	dual(add("neck", "HairSide", Vector3.new(1.7, 0.55, 1.1), { 0, 1.3, 0.2 }, rgb(62, 50, 44)), rgb(62, 50, 44), rgb(62, 50, 44), "before")
	-- la capucha (después): con pico detrás, y la cara en sombra
	for _, h in ipairs({
		{ "HoodTop", Vector3.new(1.95, 0.48, 1.85), { 0, 1.78, 0.04 } },
		{ "HoodL", Vector3.new(0.26, 1.75, 1.85), { -0.94, 0.86, 0.04 } },
		{ "HoodR", Vector3.new(0.26, 1.75, 1.85), { 0.94, 0.86, 0.04 } },
		{ "HoodBack", Vector3.new(1.95, 1.75, 0.3), { 0, 0.86, 0.88 } },
		{ "HoodBrim", Vector3.new(1.95, 0.34, 0.4), { 0, 1.52, -0.86 } },
	}) do
		dual(add("neck", h[1], h[2], h[3], ASH_D), ASH_D, ASH_D, "after")
	end
	dual(add("neck", "HoodPeak", Vector3.new(0.7, 0.5, 0.8), { 0, 1.95, 0.85 }, ASH_D, nil, CFrame.Angles(math.rad(-35), 0, 0)), ASH_D, ASH_D, "after")
	-- antes, la capucha caída sobre la espalda
	dual(add("waist", "HoodDown", Vector3.new(1.9, 0.6, 0.7), { 0, 2.1, 0.66 }, NAVY_D), NAVY_D, ASH_D, "before")
	self.kind = "coda"
end

function StoryClient.newAfinadora(parent, kind)
	local self = setmetatable({}, Rig)
	local m = new("Model", { Name = kind == "coda" and "Coda" or "Afinadora" })
	self.model = m
	self.parts = {}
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
		self.speed = 4
	else
		local skin, hair = rgb(226, 184, 156), rgb(184, 178, 174)
		local sweater, trousers, boots = rgb(146, 52, 66), rgb(70, 58, 64), rgb(52, 36, 28)
		limbs(add, trousers, boots, sweater, skin, 0.64)
		-- cuerpo y delantal: el peto en la cintura, el faldón cuelga y ondea
		add("waist", "Torso", Vector3.new(2, 2, 1.1), { 0, 1, 0 }, sweater)
		add("waist", "Apron", Vector3.new(1.6, 1.3, 0.12), { 0, 1.1, -0.6 }, WALNUT_L, Enum.Material.WoodPlanks)
		add("skirt", "ApronSkirt", Vector3.new(1.6, 1.25, 0.12), { 0, -0.37, -0.6 }, WALNUT_L, Enum.Material.WoodPlanks)
		add("waist", "ApronStrap", Vector3.new(1.7, 0.18, 1.15), { 0, 1.75, 0 }, WALNUT)
		add("skirt", "Pocket", Vector3.new(0.7, 0.45, 0.06), { 0, -0.25, -0.68 }, BRASS, Enum.Material.Metal)
		add("skirt", "Tuner", Vector3.new(0.18, 0.55, 0.1), { 0.25, -0.05, -0.7 }, BRASS_L, Enum.Material.Metal)
		-- cabeza (del cuello)
		self.head = add("neck", "Head", Vector3.new(1.6, 1.6, 1.5), { 0, 0.8, 0 }, skin)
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
		add("neck", "Brows", Vector3.new(0.95, 0.08, 0.05), { 0, 1.2, -0.76 }, rgb(170, 160, 156))
		self.mouth = add("neck", "Mouth", Vector3.new(0.5, 0.08, 0.05), { 0, 0.42, -0.76 }, rgb(150, 70, 70))
		add("neck", "PhonesBand", Vector3.new(1.9, 0.2, 0.3), { 0, 1.95, -0.05 }, BRASS, Enum.Material.Metal)
		add("neck", "PhonesSideL", Vector3.new(0.2, 0.7, 0.3), { -0.95, 1.55, -0.05 }, BRASS, Enum.Material.Metal)
		add("neck", "PhonesSideR", Vector3.new(0.2, 0.7, 0.3), { 0.95, 1.55, -0.05 }, BRASS, Enum.Material.Metal)
		add("neck", "CupL", Vector3.new(0.35, 0.8, 0.8), { -0.95, 0.95, 0 }, WALNUT, Enum.Material.WoodPlanks)
		add("neck", "CupR", Vector3.new(0.35, 0.8, 0.8), { 0.95, 0.95, 0 }, WALNUT, Enum.Material.WoodPlanks)
		self.speed = 6
	end
	self.root = CFrame.new()
	self.pose = {
		legL = 0, legR = 0, kneeL = 0, kneeR = 0, bob = 0, torso = 0, twist = 0, roll = 0, crouch = 0, skirt = 0,
		armL = CFrame.identity, armR = CFrame.identity, elbowL = 0.15, elbowR = 0.15, headYaw = 0, headPitch = 0, headRoll = 0,
	}
	self.phase = 0
	self.lastFoot = 0
	self.talking = false
	self.blinkAt = os.clock() + 2
	self.mouthAt = 0
	self.crouch = 0
	m.Parent = parent
	if kind == "coda" then
		self:setLook("after")
	end
	self:apply()
	return self
end

-- Coda: "before" (antes del Fundido) o "after" (el Director del Silencio).
function Rig:setLook(state)
	if self.kind ~= "coda" then
		return
	end
	self.look = state
	local after = state == "after"
	for part, l in pairs(self.looks) do
		part.Color = after and l.after or l.before
		if l.only then
			part.Transparency = l.only == state and 0 or 1
		end
	end
	for _, eye in ipairs(self.eyes) do
		eye.Material = after and Enum.Material.Neon or Enum.Material.SmoothPlastic
		eye.Color = after and rgb(176, 188, 210) or rgb(40, 32, 30)
	end
	self.aura = after
end

-- (compatibilidad) capucha subida = el Silencio
function Rig:setHood(up)
	self:setLook(up and "after" or "before")
end

-- Coloca al personaje (pies en `cf`).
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

-- Mira a un punto o a una pieza (que puede moverse).
function Rig:lookAt(pos)
	self.lookTarget = pos
end

-- Señala (o agarra, con `bothHands`) un punto o una pieza.
function Rig:pointAt(pos)
	self.pointTarget = pos
end

function Rig:talk(on)
	self.talking = on
end

-- 0 de pie, 1 de rodillas (una rodilla en el suelo).
function Rig:setCrouch(k)
	self.crouch = k
end

local function targetOf(t, offset)
	if typeof(t) == "Instance" then
		return t.Parent and (t :: BasePart).Position + (offset or Vector3.zero) or nil
	end
	return t
end

function Rig:update(dt)
	local t = os.clock()
	local P = self.pose
	-- el Silencio se le cae de los hombros como ceniza: cubitos grises que
	-- suben y se deshacen (también congelado: el Silencio no se para)
	if self.aura and self.model.Parent then
		self.auraClock = (self.auraClock or 0) + dt
		while self.auraClock > 0.13 do
			self.auraClock -= 0.13
			local size = 0.18 + math.random() * 0.32
			local at = (self.root * CFrame.new((math.random() - 0.5) * 2.4, 3.2 + math.random() * 1.6, (math.random() - 0.5) * 1.2)).Position
			local cube = box(self.model.Parent, Vector3.one * size, CFrame.new(at) * CFrame.Angles(math.random() * 3, math.random() * 3, 0), rgb(110, 110, 120), nil, { Transparency = 0.25 })
			tween(cube, 1.6, { CFrame = CFrame.new(at + Vector3.new((math.random() - 0.5) * 1.5, 2 + math.random() * 2, (math.random() - 0.5) * 1.5)) * CFrame.Angles(math.random() * 3, math.random() * 3, 0), Transparency = 1, Size = Vector3.one * size * 0.4 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			task.delay(1.7, function()
				cube:Destroy()
			end)
		end
	end
	if self.frozen then
		return
	end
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
			-- arranca y frena con suavidad (los primeros y últimos pasos)
			self.walkSpeed = math.min(self.speed, (self.walkSpeed or 0) + dt * self.speed * 2.5, to.Magnitude * 2.2 + 0.6)
			local stepLen = math.min(to.Magnitude, self.walkSpeed * dt)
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
	if not walking then
		self.walkSpeed = 0
	end
	local pace = walking and math.clamp(self.walkSpeed / math.max(self.speed, 0.1), 0.35, 1) or 0
	if walking then
		self.phase += dt * self.walkSpeed * 1.5
		-- un paso cada vez que el seno cambia de signo: suena
		local foot = math.sin(self.phase) >= 0 and 1 or -1
		if foot ~= self.lastFoot then
			self.lastFoot = foot
			if self.onStep then
				task.spawn(self.onStep, self, foot)
			end
		end
	end
	local k = math.min(1, dt * 10)
	local c = self.crouch
	local swing = walking and math.sin(self.phase) * 0.55 * pace or 0
	local lift = walking and math.cos(self.phase) * pace or 0

	-- las piernas: la que avanza dobla la rodilla; de rodillas, la izquierda
	-- planta el pie y la derecha apoya la rodilla en el suelo
	P.legL = lerp(P.legL, swing + c * 1.57, k)
	P.legR = lerp(P.legR, -swing + c * 0.2, k)
	P.kneeL = lerp(P.kneeL, -math.max(0, lift) * 0.8 - c * 1.57, k)
	P.kneeR = lerp(P.kneeR, -math.max(0, -lift) * 0.8 - c * 1.4, k)
	P.bob = walking and (math.abs(math.sin(self.phase)) * 0.1 * pace) or math.sin(t * 1.6) * 0.025
	P.crouch = lerp(P.crouch, c, math.min(1, dt * 4))
	-- el tronco: respira, se inclina al agacharse, gira contra las piernas
	-- y reparte el peso de un pie a otro cuando está quieto
	local breathe = math.sin(t * 1.7) * 0.018
	P.torso = lerp(P.torso, c * 0.32 + breathe + (walking and 0.05 * pace or 0) + (self.talking and math.sin(t * 2.2) * 0.035 or 0), k)
	P.twist = lerp(P.twist, swing * 0.18, k)
	P.roll = lerp(P.roll, walking and math.sin(self.phase) * 0.03 * pace or math.sin(t * 0.8) * 0.025, math.min(1, dt * 4))
	-- el faldón: se queda atrás al andar y cae sobre los muslos al agacharse
	local skirt = walking and (-0.14 * pace + math.sin(self.phase * 2) * 0.05) or math.sin(t * 1.3) * 0.02
	P.skirt = lerp(P.skirt, skirt + c * 0.75, math.min(1, dt * 5))

	-- los brazos (hombro + codo): balanceo al andar, gestos al hablar,
	-- alcanzar al agacharse, señalar o agarrar con el brazo recto
	local armL = CFrame.Angles(-swing * 0.85 + breathe, 0, math.rad(-6))
	local armR = CFrame.Angles(swing * 0.85 + breathe, 0, math.rad(6))
	local elbowL = 0.18 + math.max(0, swing) * 0.7
	local elbowR = 0.18 + math.max(0, -swing) * 0.7
	if self.talking and not walking then
		armR = CFrame.Angles(math.rad(42 + math.sin(t * 3.1) * 14), 0, math.rad(16 + math.sin(t * 2.3) * 9))
		elbowR = 0.95 + math.sin(t * 2.7) * 0.3
		armL = CFrame.Angles(math.rad(14 + math.sin(t * 2.6 + 1) * 7), 0, math.rad(-10))
		elbowL = 0.75 + math.sin(t * 2.1 + 2) * 0.15
	end
	if c > 0.3 then
		armR = CFrame.Angles(math.rad(62), 0, math.rad(8))
		elbowR = 0.35
		armL = CFrame.Angles(math.rad(25), 0, math.rad(-12))
		elbowL = 0.9
	end
	local pointAt = targetOf(self.pointTarget, self.gripOffset)
	if pointAt then
		local drop = P.crouch * 0.8
		local shoulder = (self.root * CFrame.new(1.33, 3.85 - drop, 0)).Position
		armR = CFrame.fromRotationBetweenVectors(Vector3.new(0, -1, 0), self.root:VectorToObjectSpace((pointAt - shoulder).Unit))
		elbowR = 0.05
		if self.bothHands then
			local shoulderL = (self.root * CFrame.new(-1.33, 3.85 - drop, 0)).Position
			armL = CFrame.fromRotationBetweenVectors(Vector3.new(0, -1, 0), self.root:VectorToObjectSpace((pointAt - shoulderL).Unit))
			elbowL = 0.05
		end
	end
	P.armL = P.armL:Lerp(armL, k)
	P.armR = P.armR:Lerp(armR, math.min(1, dt * 6))
	P.elbowL = lerp(P.elbowL, elbowL, k)
	P.elbowR = lerp(P.elbowR, elbowR, math.min(1, dt * 6))

	-- la cabeza mira a lo que le interesa (con algo de retraso, como un
	-- cuello de verdad); al hablar asiente y la ladea un poco
	local yaw, pitch = math.sin(t * 0.45) * 0.1, 0
	local lookAt = targetOf(self.lookTarget)
	if lookAt then
		local headAt = (self.root * CFrame.new(0, 4.9, 0)).Position
		local d = self.root:VectorToObjectSpace((lookAt - headAt).Unit)
		yaw = math.clamp(math.atan2(-d.X, -d.Z), -0.9, 0.9)
		pitch = math.clamp(math.asin(math.clamp(d.Y, -1, 1)), -0.6, 0.45)
	end
	if self.talking then
		pitch += math.sin(t * 6.5) * 0.04
	end
	P.headYaw = lerp(P.headYaw, yaw - P.twist * 0.6, math.min(1, dt * 4))
	P.headPitch = lerp(P.headPitch, pitch - P.torso * 0.5, math.min(1, dt * 4))
	P.headRoll = lerp(P.headRoll, self.talking and math.sin(t * 1.9) * 0.05 or 0, math.min(1, dt * 3))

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
	local lowered = self.root * CFrame.new(0, P.bob - P.crouch * 0.8, 0)
	local waist = lowered * CFrame.new(0, 2, 0) * CFrame.Angles(-P.torso, P.twist, P.roll)
	local hipL = lowered * CFrame.new(-0.48, 2, 0) * CFrame.Angles(P.legL, 0, 0)
	local hipR = lowered * CFrame.new(0.48, 2, 0) * CFrame.Angles(P.legR, 0, 0)
	local shL = waist * CFrame.new(-1.33, 1.85, 0) * P.armL
	local shR = waist * CFrame.new(1.33, 1.85, 0) * P.armR
	local joints = {
		root = self.root,
		waist = waist,
		skirt = waist * CFrame.new(0, 0.45, 0) * CFrame.Angles(P.skirt, 0, 0),
		hipL = hipL,
		hipR = hipR,
		kneeL = hipL * CFrame.new(0, -THIGH, 0) * CFrame.Angles(P.kneeL, 0, 0),
		kneeR = hipR * CFrame.new(0, -THIGH, 0) * CFrame.Angles(P.kneeR, 0, 0),
		shL = shL,
		shR = shR,
		elbowL = shL * CFrame.new(0, -0.95, 0) * CFrame.Angles(P.elbowL, 0, 0),
		elbowR = shR * CFrame.new(0, -0.95, 0) * CFrame.Angles(P.elbowR, 0, 0),
		neck = waist * CFrame.new(0, 2.05, 0) * CFrame.Angles(P.headPitch, P.headYaw, P.headRoll),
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
	--[[
		(16/11/2026) LOS DIÁLOGOS v4 (diseño de Grok, dialogos-v4): solo se
		VISTE lo de siempre (el prólogo está aprobado y no se toca su
		lógica): la caja es el pergamino enmarcado, el nombre va en la placa
		de latón, las franjas de cine llevan su textura y los subtítulos una
		sombra suave detrás. El retrato sigue siendo Coda en 3D que habla.
	]]
	pcall(function()
		local IMG = {
			caja = "rbxassetid://112334353101153", placa = "rbxassetid://87721814191988",
			franja = "rbxassetid://121899885026804", sombra = "rbxassetid://71509163409728",
		}
		for i, bar in ipairs({ o.top, o.bottom }) do
			bar.BackgroundTransparency = 1
			new("ImageLabel", {
				Name = "Franja", BackgroundTransparency = 1, Image = IMG.franja, ScaleType = Enum.ScaleType.Stretch,
				Size = UDim2.fromScale(1, 1), Rotation = i == 2 and 180 or 0, ZIndex = 20,
			}, bar)
		end
		local shade = new("ImageLabel", {
			Name = "SubtitleShade", BackgroundTransparency = 1, Image = IMG.sombra, ImageTransparency = 0.2,
			ScaleType = Enum.ScaleType.Stretch, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 0),
			Size = UDim2.new(1, 0, 0, 170), ZIndex = 21, Visible = false,
		}, gui)
		o.subtitle:GetPropertyChangedSignal("Text"):Connect(function()
			shade.Visible = o.subtitle.Text ~= ""
		end)
		for _, c in ipairs(dlg:GetChildren()) do
			if c:IsA("UICorner") or c:IsA("UIStroke") or c:IsA("UIGradient") then
				c:Destroy()
			end
		end
		dlg.BackgroundTransparency = 1
		new("ImageLabel", {
			Name = "Caja", BackgroundTransparency = 1, Image = IMG.caja, ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(37, 37, 987, 198), SliceScale = 0.6, Size = UDim2.fromScale(1, 1), ZIndex = 30,
		}, dlg)
		new("ImageLabel", {
			Name = "Placa", BackgroundTransparency = 1, Image = IMG.placa, ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(30, 30, 334, 70), SliceScale = 0.45, Position = UDim2.fromOffset(144, 10),
			Size = UDim2.fromOffset(180, 32), ZIndex = 31,
		}, dlg)
		o.dlgName.Position = UDim2.fromOffset(144, 10)
		o.dlgName.Size = UDim2.fromOffset(180, 32)
		o.dlgName.TextXAlignment = Enum.TextXAlignment.Center
		o.dlgName.TextColor3 = rgb(42, 29, 21)
		o.dlgName.ZIndex = 32
		o.dlgText.Position = UDim2.fromOffset(152, 48)
		o.dlgText.TextColor3 = rgb(58, 36, 20)
		o.dlgStep.TextColor3 = rgb(122, 84, 50)
	end)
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

--[[
	EL MUNDO ALREDEDOR DE LA MESA (13/11/2026, tercera vuelta: "mejorar el
	entorno"). Todo vive en el bucle de la cinemática:
	  - LA PARTITURA: un pentagrama gigante que cruza el cielo detrás de las
	    islas, con notas que fluyen por él (la canción del mundo). El
	    Silencio la congela: las notas se paran, se vuelven grises y caen.
	  - polvo en el aire, que brilla bajo las lámparas, y un HAZ de luz bajo
	    cada lámpara (cuelgan de varillas que se pierden en la oscuridad);
	  - un VÚMETRO de aguja por canal, en el borde de la mesa;
	  - CABLES que cuelgan bajo la consola hacia el vacío;
	  - dos ALTAVOCES enormes en la penumbra, cuyo cono late con la música.
]]
local function staffPoint(x, line)
	-- detrás de las islas, visto desde la cámara (que mira hacia +Z)
	return ORIGIN + Vector3.new(x, 46 + math.sin(x / 45) * 6 + line * 1.5, 95 + math.cos(x / 60) * 10)
end

local function decorate(s, folder)
	local O = ORIGIN
	local rng = Random.new(21)
	-- la Partitura
	s.staff = {}
	for line = 0, 4 do
		local x = -180
		while x < 220 do
			local a, b = staffPoint(x, line), staffPoint(x + 10, line)
			local seg = box(folder, Vector3.new(0.2, 0.2, (b - a).Magnitude + 0.2), CFrame.lookAt((a + b) / 2, b), rgb(255, 238, 200), Enum.Material.Neon, { Transparency = 0.45 })
			table.insert(s.staff, { part = seg, x = x })
			x += 10
		end
	end
	s.notes = {}
	for k = 1, 30 do
		local color = rgb(255, 226, 160)
		local head = box(folder, Vector3.new(1.6, 1.1, 0.5), CFrame.new(), color, Enum.Material.Neon, { Transparency = 0.1 })
		local stem = box(folder, Vector3.new(0.22, 3.4, 0.22), CFrame.new(), color, Enum.Material.Neon, { Transparency = 0.1 })
		local flag = k % 3 == 0 and box(folder, Vector3.new(0.9, 0.3, 0.2), CFrame.new(), color, Enum.Material.Neon, { Transparency = 0.1 }) or nil
		table.insert(s.notes, {
			head = head, stem = stem, flag = flag, u = rng:NextNumber(), line = rng:NextInteger(-1, 9) * 0.5,
			phase = rng:NextNumber(0, 6), fall = nil,
		})
	end
	s.scoreSpeed = 11
	-- el polvo en el aire
	local dust = box(folder, Vector3.new(W + 20, 26, D + 20), O + Vector3.new(0, 13, 0), rgb(0, 0, 0), nil, { Transparency = 1 })
	s.dust = new("ParticleEmitter", {
		Texture = SPARKLE, Color = ColorSequence.new(rgb(255, 230, 190)), Rate = 26, Lifetime = NumberRange.new(6, 10),
		Speed = NumberRange.new(0.1, 0.5), SpreadAngle = Vector2.new(180, 180), LightEmission = 0.5, LightInfluence = 0.6,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.2, 0.16), NumberSequenceKeypoint.new(1, 0) }),
		Transparency = NumberSequence.new(0.25), Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
		Acceleration = Vector3.new(0.2, 0.05, 0),
	}, dust)
	-- lámparas colgantes con su haz de luz
	s.beams = {}
	for k = -2, 2 do
		local at = O + Vector3.new(k * 30, 9, 12)
		box(folder, Vector3.new(0.2, 40, 0.2), at + Vector3.new(0, 20.6, 0), rgb(40, 30, 24), Enum.Material.Metal)
		box(folder, Vector3.new(2.6, 0.5, 2.6), at + Vector3.new(0, 0.7, 0), BRASS, Enum.Material.Metal)
		box(folder, Vector3.new(1.6, 0.6, 1.6), at + Vector3.new(0, 1.2, 0), BRASS_L, Enum.Material.Metal)
		box(folder, Vector3.new(1.2, 0.2, 1.2), at + Vector3.new(0, 0.38, 0), rgb(255, 230, 180), Enum.Material.Neon)
		local holder = box(folder, Vector3.new(0.2, 0.2, 0.2), at, rgb(0, 0, 0), nil, { Transparency = 1 })
		local a0 = new("Attachment", { Position = Vector3.new(0, 0.2, 0), Orientation = Vector3.new(0, 0, 90) }, holder)
		local a1 = new("Attachment", { Position = Vector3.new(0, -8.6, 0), Orientation = Vector3.new(0, 0, 90) }, holder)
		local beam = new("Beam", {
			Attachment0 = a0, Attachment1 = a1, Width0 = 1.4, Width1 = 10, FaceCamera = true, LightEmission = 1, LightInfluence = 0,
			Color = ColorSequence.new(rgb(255, 222, 170)), Segments = 1,
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.78), NumberSequenceKeypoint.new(1, 0.97) }),
		}, holder)
		table.insert(s.beams, beam)
	end
	-- un vúmetro de aguja por canal, en el borde de la mesa (mirando a -Z)
	for i, c in ipairs(s.channels) do
		local x = channelX(i)
		-- (la cara -Z mira a la cámara, que está a -Z; inclinado hacia atrás;
		-- la derecha del que mira es -X: allí la zona roja)
		local tilt = CFrame.new(O + Vector3.new(x - 6, TOP + 1.7, -D / 2 + 2.6)) * CFrame.Angles(math.rad(18), 0, 0)
		box(folder, Vector3.new(5.2, 3.2, 0.6), tilt * CFrame.new(0, 0, 0.25), WALNUT_D, Enum.Material.WoodPlanks)
		box(folder, Vector3.new(5.4, 0.25, 0.7), tilt * CFrame.new(0, 1.6, 0.2), BRASS, Enum.Material.Metal)
		local face = box(folder, Vector3.new(4.5, 2.5, 0.1), tilt * CFrame.new(0, 0, -0.08), rgb(236, 222, 186), Enum.Material.SmoothPlastic)
		-- la zona roja del final de la escala
		box(folder, Vector3.new(1.1, 0.25, 0.04), tilt * CFrame.new(-1.45, 0.75, -0.15) * CFrame.Angles(0, 0, math.rad(28)), rgb(196, 70, 58))
		local needle = box(folder, Vector3.new(0.1, 2.0, 0.05), CFrame.new(), rgb(40, 30, 26))
		c.vu = { needle = needle, pivot = tilt * CFrame.new(0, -1.15, -0.18), angle = -0.95 }
		-- (sin luz propia: cuatro luces más costaban fotogramas y no se notaban)
		face.Material = Enum.Material.Neon
		face.Color = rgb(150, 138, 112)
	end
	-- cables que cuelgan bajo la consola
	for _ = 1, 9 do
		local z = rng:NextNumber() < 0.5 and -D / 2 + 3 or D / 2 - 3
		local x1 = rng:NextNumber(-W / 2 + 4, W / 2 - 20)
		local a = O + Vector3.new(x1, -5.4, z)
		local b = O + Vector3.new(x1 + rng:NextNumber(8, 22), -5.4, z + rng:NextNumber(-4, 4))
		local sag = rng:NextNumber(5, 14)
		local color = ({ rgb(28, 24, 22), rgb(60, 26, 24), rgb(30, 34, 44) })[rng:NextInteger(1, 3)]
		local prev = a
		for n = 1, 12 do
			local t = n / 12
			local p = a:Lerp(b, t) - Vector3.new(0, sag * 4 * t * (1 - t), 0)
			box(folder, Vector3.new(0.35, 0.35, (p - prev).Magnitude + 0.3), CFrame.lookAt((p + prev) / 2, p), color)
			prev = p
		end
	end
	-- dos altavoces enormes en la penumbra, mirando a la mesa
	s.woofers = {}
	for _, side in ipairs({ -1, 1 }) do
		local at = O + Vector3.new(side * (W / 2 + 34), 6, -30)
		local cf = CFrame.lookAt(at, O + Vector3.new(0, 6, 10))
		box(folder, Vector3.new(15, 30, 10), cf, WALNUT_D, Enum.Material.WoodPlanks)
		box(folder, Vector3.new(15.6, 0.8, 10.6), cf * CFrame.new(0, 15.2, 0), BRASS, Enum.Material.Metal)
		for _, y in ipairs({ 7.5, -5 }) do
			local size = y > 0 and 7 or 10
			local ring = new("Part", {
				Shape = Enum.PartType.Cylinder, Anchored = true, CanCollide = false, CanQuery = false, CastShadow = false,
				Size = Vector3.new(0.5, size + 1, size + 1), Color = BRASS, Material = Enum.Material.Metal,
				CFrame = cf * CFrame.new(0, y, -5.1) * CFrame.Angles(0, math.rad(90), 0),
			}, folder)
			local cone = new("Part", {
				Shape = Enum.PartType.Cylinder, Anchored = true, CanCollide = false, CanQuery = false, CastShadow = false,
				Size = Vector3.new(0.6, size, size), Color = rgb(34, 30, 30), Material = Enum.Material.SmoothPlastic,
				CFrame = ring.CFrame * CFrame.new(-0.2, 0, 0),
			}, folder)
			box(folder, Vector3.new(0.7, size * 0.3, size * 0.3), cone.CFrame * CFrame.new(-0.2, 0, 0), rgb(60, 52, 48))
			table.insert(s.woofers, { part = cone, base = cone.CFrame })
		end
		new("PointLight", { Color = rgb(255, 196, 140), Range = 34, Brightness = 0.7, Shadows = false }, box(folder, Vector3.one, cf * CFrame.new(0, 0, -12), rgb(0, 0, 0), nil, { Transparency = 1 }))
	end
end

--[[
	EL UNIVERSO (14/11/2026, fase H3 de PLAN_MUNDOS_Y_GUARDIANES.md): detrás
	de la Mesa Mayor (el Núcleo) salen los cinco hilos de luz del PENTAGRAMA
	y, a lo largo de ellos, las siete PISTAS: planetas (PistaWorlds) con su
	Guardián Mayor en su estrado. Por los hilos viajan las Notas hacia el
	Núcleo. Todo late con el reloj del ritmo (Beat).
]]
local PISTA_SCALE = 0.75
local GUARD_SCALE = 10
local GS = GUARD_SCALE / 2.4 -- (las distancias de cámara a un guardián)
local GUARD_FACE = Vector3.new(-0.55, 0, -1).Unit
local function pistaAt(k)
	return ORIGIN + Vector3.new(math.sin(k * 1.3) * 70, 34 + k * 18, D / 2 + 60 + k * 125)
end
-- Un punto de los hilos: u de 0 (el Núcleo) a 1 (la última Pista).
local function alongThread(s, u, line)
	local d = math.clamp(u, 0, 1) * s.threadTotal
	local P = s.threadPoints
	for k = 1, #P - 1 do
		local len = s.threadLens[k]
		if d <= len or k == #P - 1 then
			return P[k]:Lerp(P[k + 1], math.clamp(d / math.max(len, 1e-3), 0, 1)) + Vector3.new(0, (line or 0) * 1.6, 0)
		end
		d -= len
	end
	return P[#P]
end
local function buildCosmos(s, folder)
	s.pistas = {}
	local points = { ORIGIN + Vector3.new(0, 8, D / 2 + 4) }
	local LineSkins = nil
	pcall(function()
		LineSkins = require(Modules:WaitForChild("LineSkins"))
	end)
	for k, p in ipairs(Pistas.LIST) do
		local at = pistaAt(k)
		local model = new("Model", { Name = "Pista_" .. p.id })
		local info = PistaWorlds.build(model, p.id)
		model.WorldPivot = CFrame.identity
		model.Parent = folder
		pcall(function()
			model:ScaleTo(PISTA_SCALE)
		end)
		model:PivotTo(CFrame.new(at))
		local root = box(folder, Vector3.one, CFrame.new(at), rgb(0, 0, 0), nil, { Transparency = 1, Name = "PistaRoot" })
		local colors, neon = {}, {}
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") then
				d.Anchored = false
				d.CanCollide, d.CanQuery, d.CanTouch, d.Massless = false, false, false, true
				new("WeldConstraint", { Part0 = root, Part1 = d }, d)
				colors[d] = d.Color
				if d.Material == Enum.Material.Neon then
					table.insert(neon, d)
				end
			end
		end
		local light = new("PointLight", { Color = Color3.new(1, 1, 1):Lerp(p.color, 0.45), Range = 50, Brightness = 1.4, Shadows = false }, root)
		local motes = emitter(root, {
			Texture = SPARKLE, Color = ColorSequence.new(p.color:Lerp(Color3.new(1, 1, 1), 0.4)), Rate = 0,
			Lifetime = NumberRange.new(1.5, 3), Speed = NumberRange.new(3, 8), SpreadAngle = Vector2.new(180, 180),
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(1, 0) }),
			LightEmission = 0.9, Acceleration = Vector3.new(0, 2, 0),
		})
		local dais = ((info and info.guardianAt) or Vector3.new(0, 1.45, 2)) * PISTA_SCALE
		local fig = nil
		if LineSkins then
			pcall(function()
				fig = LineSkins.create(p.mayor, { parent = folder, scale = GUARD_SCALE, decor = false, estela = false })
			end)
		end
		s.pistas[k] = {
			def = p, k = k, at = at, root = root, model = model, colors = colors, neon = neon,
			light = light, baseLight = 1.4, lit = true, motes = motes, dais = dais, fig = fig, face = GUARD_FACE,
		}
		table.insert(points, at + Vector3.new(0, -3, 0))
	end
	-- EL PENTAGRAMA: cinco hilos de luz del Núcleo a la última Pista
	s.threads = {}
	s.threadPoints, s.threadLens, s.threadTotal = points, {}, 0
	for k = 1, #points - 1 do
		s.threadLens[k] = (points[k + 1] - points[k]).Magnitude
		s.threadTotal += s.threadLens[k]
	end
	for line = -2, 2 do
		for k = 1, #points - 1 do
			local a = points[k] + Vector3.new(0, line * 1.6, 0)
			local b = points[k + 1] + Vector3.new(0, line * 1.6, 0)
			local part = box(folder, Vector3.new(0.35, 0.35, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), rgb(255, 232, 190), Enum.Material.Neon, { Transparency = 0.5 })
			table.insert(s.threads, { part = part, k = k, line = line })
		end
	end
	s.threadsAlive = true
	-- las Notas que viajan por los hilos hacia el Núcleo
	s.runners = {}
	for i = 1, 28 do
		local part = box(folder, Vector3.one * 1.1, points[1], rgb(255, 240, 210), Enum.Material.Neon)
		table.insert(s.runners, { part = part, u = i / 28, line = (i % 5) - 2, speed = 0.03 + (i % 3) * 0.006, alive = true })
	end
end

-- Una Pista entre su color y el gris (k = 0 color, 1 gris).
local GREY_PISTA = rgb(126, 126, 136)
local function greyPista(e, k)
	for part, color in pairs(e.colors) do
		if part.Parent then
			part.Color = color:Lerp(GREY_PISTA, k)
		end
	end
	for _, part in ipairs(e.neon) do
		part.Material = k > 0.5 and Enum.Material.SmoothPlastic or Enum.Material.Neon
	end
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
		-- (H3) lejos, detrás de las Pistas: el cielo de todo el universo
		local p = box(folder, Vector3.one * rng:NextNumber(5, 12), O + Vector3.new(0, 0, 450) + dir * rng:NextNumber(1800, 2400), rgb(255, 244, 220), Enum.Material.Neon)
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
		-- (14/11/2026, H3) los mundos ya no flotan sobre la Mesa: son las
		-- Pistas, planetas a lo largo del Pentagrama (buildCosmos)
		c.islandAt = O + Vector3.new(x, 24, -6)
		c.colors = {}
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
		-- el tiempo que se desata cuando el mundo se desequilibra (Coda
		-- subiendo a Lira): arena en el desierto, ventisca en la nieve, humo
		-- en el volcán. La primavera (el canal de Lira) no: se satura.
		local weather = ({
			nil,
			{ SMOKE, rgb(222, 176, 118), Vector3.new(16, -1, 0), NumberRange.new(6, 12), 3, 0.55 },
			{ SPARKLE, rgb(240, 246, 255), Vector3.new(8, -8, 0), NumberRange.new(4, 8), 0.45, 0.1 },
			{ SMOKE, rgb(60, 52, 52), Vector3.new(1, 5, 0), NumberRange.new(1, 3), 4, 0.5 },
		})[i]
		if weather then
			c.weather = emitter(anchor, {
				Texture = weather[1], Color = ColorSequence.new(weather[2]), Rate = 0, Lifetime = NumberRange.new(1.5, 3),
				Speed = weather[4], SpreadAngle = Vector2.new(70, 70), Acceleration = weather[3], Rotation = NumberRange.new(0, 360),
				Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, weather[5] * 0.6), NumberSequenceKeypoint.new(1, weather[5]) }),
				Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, weather[6]), NumberSequenceKeypoint.new(1, 1) }),
				Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
			})
			anchor.Size = Vector3.new(12, 4, 10)
		end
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
	--[[
		EL GRAN FADER (14/11, GUION_PROLOGO.md): una palanca de latón que baja
		por una ranura vertical, en su atril de nogal al final de la Mesa. Coda
		la agarra con las dos manos delante del pecho y la baja doblando las
		rodillas (se lee mucho mejor que arrastrar un fader por el suelo).
	]]
	local gx, gz = W / 2 - 6, -6
	s.grandAt = O + Vector3.new(gx, TOP, gz)
	box(folder, Vector3.new(3.4, 6.4, 3.4), O + Vector3.new(gx, TOP + 3.2, gz), WALNUT_D, Enum.Material.WoodPlanks)
	box(folder, Vector3.new(3.8, 0.5, 3.8), O + Vector3.new(gx, TOP + 6.55, gz), BRASS, Enum.Material.Metal)
	box(folder, Vector3.new(3.8, 0.4, 3.8), O + Vector3.new(gx, TOP + 0.2, gz), BRASS, Enum.Material.Metal)
	box(folder, Vector3.new(0.1, 5, 2.6), O + Vector3.new(gx - 1.72, TOP + 3.6, gz), rgb(232, 220, 188))
	box(folder, Vector3.new(0.12, 4.2, 0.36), O + Vector3.new(gx - 1.76, TOP + 3.75, gz), rgb(20, 14, 10))
	for k = 0, 8 do
		box(folder, Vector3.new(0.12, 0.08, k % 4 == 0 and 0.8 or 0.45), O + Vector3.new(gx - 1.78, TOP + 1.75 + k * 0.5, gz + 0.7), rgb(70, 50, 34))
	end
	s.grandTop = O + Vector3.new(gx - 2.3, TOP + 5.6, gz)
	s.grandBottom = O + Vector3.new(gx - 2.3, TOP + 2.0, gz)
	s.grandHandle = box(folder, Vector3.new(1.0, 0.6, 2.6), s.grandTop, rgb(46, 38, 34), Enum.Material.Metal)
	s.grandTrim = {
		{ part = box(folder, Vector3.new(1.05, 0.22, 2.65), s.grandTop, LINE, Enum.Material.Neon), off = CFrame.new(0, 0.2, 0) },
		{ part = box(folder, Vector3.new(0.5, 0.4, 0.4), s.grandTop, BRASS, Enum.Material.Metal), off = CFrame.new(0.6, 0, 0) },
	}
	s.grandLight = new("PointLight", { Color = rgb(255, 110, 90), Range = 9, Brightness = 0.9, Shadows = false }, s.grandHandle)
	local plate = box(folder, Vector3.new(0.1, 0.6, 2.4), O + Vector3.new(gx - 1.74, TOP + 6.0, gz), BRASS, Enum.Material.Metal)
	local pg = new("SurfaceGui", { Face = Enum.NormalId.Left, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 50, LightInfluence = 0.4 }, plate)
	new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), FontFace = TITLE_FONT, TextScaled = true, TextColor3 = rgb(60, 40, 22), Text = "MAESTRO" }, pg)
	-- CODA, a la izquierda del maestro, y LIRA delante de él: solo una luz
	-- cálida que canta (LORE.md: nunca se le ve la cara)
	s.coda = StoryClient.newAfinadora(folder, "coda")
	s.codaAt = O + Vector3.new(s.masterX - 9, TOP, 2)
	s.coda:place(CFrame.lookAt(s.codaAt, s.codaAt + Vector3.new(1, 0, 0)))
	new("PointLight", { Color = rgb(190, 200, 230), Range = 12, Brightness = 1.2, Shadows = false }, s.coda.model:FindFirstChild("Torso"))
	-- (14/11) Lira canta sobre SU canal, el de la Melodía (el 1), delante de
	-- su padre: él se pone detrás del fader, ella flota a su derecha
	s.liraAt = O + Vector3.new(channelX(1) + 4.5, TOP + 6, -9)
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
	decorate(s, folder)
	buildCosmos(s, folder)
	-- LA AFINADORA, a oscuras en la esquina de delante a la derecha (encima)
	s.guide = StoryClient.newAfinadora(folder)
	s.guideStart = O + Vector3.new(56, TOP, -22)
	-- el punto que sigue la batuta de Coda cuando dirige a Lira
	s.conductTarget = box(folder, Vector3.new(0.2, 0.2, 0.2), O, rgb(0, 0, 0), nil, { Transparency = 1 })
	s.guide:place(CFrame.lookAt(s.guideStart, s.guideStart + Vector3.new(1, 0, 0.6)))
	new("PointLight", { Color = rgb(255, 222, 180), Range = 12, Brightness = 0.55, Shadows = false }, s.guide.model:FindFirstChild("HandL"))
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

-- (c.clip: el canal saturado, todos los pilotos en rojo; c.ledLevel guarda
-- lo pintado para no repintar cada fotograma)
local function setLeds(c, n)
	c.ledLevel, c.ledClip = n, c.clip
	for k, led in ipairs(c.leds) do
		local on = k <= n
		led.Material = on and Enum.Material.Neon or Enum.Material.SmoothPlastic
		led.Color = on and ((c.clip or k >= 7) and LINE or c.color) or rgb(40, 34, 30)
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
	-- (H3) mediodía SIN sol: de noche Roblox oscurece el cielo y la nebulosa no se ve
	Lighting.ClockTime = 12
	Lighting.Ambient = rgb(104, 96, 110)
	Lighting.OutdoorAmbient = rgb(100, 92, 110)
	Lighting.Brightness = 0
	Lighting.FogColor = rgb(10, 8, 16)
	Lighting.FogStart = 200
	Lighting.FogEnd = 900
	local cc = new("ColorCorrectionEffect", { Name = "StoryGrade", Saturation = 0, Contrast = 0.08, TintColor = rgb(255, 246, 236) }, Lighting)
	local bloom = new("BloomEffect", { Name = "StoryBloom", Intensity = 0.3, Size = 18, Threshold = 1.6 }, Lighting)
	local dof = new("DepthOfFieldEffect", { Name = "StoryFocus", FarIntensity = 0, NearIntensity = 0, InFocusRadius = 12, FocusDistance = 60 }, Lighting)
	for _, c in ipairs(s.channels) do
		setLeds(c, 0)
	end
	-- (H3) la Partitura vieja sobre la Mesa no sale: el Pentagrama de las
	-- Pistas ya es la partitura del universo (dos a la vez confundían)
	for _, seg in ipairs(s.staff or {}) do
		seg.part.Transparency = 1
	end
	for _, n in ipairs(s.notes or {}) do
		for _, p in ipairs({ n.head, n.stem, n.flag }) do
			p.Transparency = 1
		end
	end
	-- Lira y Coda no salen hasta su plano
	s.lira.Transparency, s.liraHalo.Transparency, s.liraLight.Brightness, s.liraFx.Rate = 1, 1, 0, 0
	s.coda.model.Parent = nil

	------------------------------------------------------------------
	-- EL SONIDO (tercera vuelta): todo pasa por una "sala" con reverberación;
	-- la música tiene un ecualizador para AHOGARLA cuando llega el Silencio.
	------------------------------------------------------------------
	local group = new("SoundGroup", { Name = "StoryMix", Volume = 1 }, game:GetService("SoundService"))
	new("ReverbSoundEffect", { DecayTime = 2.4, Density = 0.85, Diffusion = 0.9, WetLevel = -9, DryLevel = 0 }, group)
	local sounds = {}
	-- `keep`: no se borra solo (bucles y la música)
	local function play(id, volume, speed, looped, keep)
		local snd = new("Sound", { SoundId = id, Volume = volume or 0.5, PlaybackSpeed = speed or 1, Looped = looped == true, SoundGroup = group }, workspace)
		table.insert(sounds, snd)
		snd:Play()
		if not keep then
			task.delay(12, function()
				if snd.Parent then
					snd:Destroy()
				end
			end)
		end
		return snd
	end
	local function fadeTo(snd, seconds, volume)
		if snd and snd.Parent then
			tween(snd, seconds, { Volume = volume }, Enum.EasingStyle.Linear)
		end
	end
	-- (14/11/2026, H3) la música del prólogo: elegida por su forma (empieza
	-- con asombro, crece, y tiene un pico para el primer toque); empieza
	-- parada y la arranca el bucle de planos, para que los cortes caigan a
	-- tiempo. El reloj del ritmo la sigue (y luego vuelve a la plaza).
	local M = Story.PROLOGUE_MUSIC
	local music = play(M.id, M.volume, 1, false, true)
	music:Stop()
	music.TimePosition = M.start
	local eq = new("EqualizerSoundEffect", { HighGain = 0, MidGain = 0, LowGain = 0, Priority = 1 }, music)
	local beatBefore = Beat.state().sound
	Beat.register(M.id, M.bpm, M.first, nil, M.mode)
	Beat.follow(music)
	local bed = play(AUDIO.bed, 0, 1, true, true)
	fadeTo(bed, 4, 0.22)
	local choir, wind, heart, musicbox = nil, nil, nil, nil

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
	-- el latido de la chispa: lo marca el SONIDO del latido (su volumen
	-- real en cada momento), así la imagen late exactamente con él
	local peak, beatHigh = 1, false
	local function pulse()
		s.spark.Size = Vector3.one * 2.2
		tween(s.spark, 0.45, { Size = Vector3.one * (s.pulseSize or 1.4) }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		s.sparkFx:Emit(10)
		s.sparkLight.Brightness = 4.5
		tween(s.sparkLight, 0.45, { Brightness = 2.6 })
		shake = math.max(shake, 0.005)
	end
	local fogT = -1
	s.liraAmp, s.haloScale, s.boxSpeed, s.unrest = 1, 1, 1, 0
	-- EL CONGELADO del Fundido: las partículas se paran en el aire
	local function freezeParticles(on)
		for _, d in ipairs(s.folder:GetDescendants()) do
			if d:IsA("ParticleEmitter") then
				d.TimeScale = on and 0 or 1
			end
		end
	end
	local loop = RunService.RenderStepped:Connect(function(dt)
		local t = os.clock()
		local frozen = s.frozen
		-- la cámara (congelada, ni el pulso de la mano)
		local cf = follow and follow(dt) or base.Value
		local hand = frozen and CFrame.identity
			or CFrame.Angles(math.noise(t * 0.35, 1) * 0.012, math.noise(t * 0.3, 2) * 0.016, math.noise(t * 0.25, 3) * 0.008)
		local jolt = shake > 0 and CFrame.Angles((math.random() - 0.5) * shake, (math.random() - 0.5) * shake, 0) or CFrame.identity
		shake = math.max(0, shake - dt * 0.12)
		camera.CFrame = cf * hand * jolt
		if focusOn then
			dof.FocusDistance = (camera.CFrame.Position - focusOn).Magnitude
		end
		if not frozen then
			-- las estrellas titilan
			for _, st in ipairs(s.stars) do
				st.part.Transparency = 0.2 + 0.6 * (0.5 + 0.5 * math.sin(t * 1.7 + st.phase))
			end
			-- las islas flotan y se mecen (y tiemblan si el mundo se
			-- desequilibra); pilotos y agujas de los canales vivos bailan
			for i, c in ipairs(s.channels) do
				local bobY = math.sin(t * 0.7 + i * 1.3) * 0.7
				local jitter = Vector3.zero
				if s.unrest > 0 and i > 1 then
					jitter = Vector3.new(math.noise(t * 9, i), math.noise(t * 8, i, 2), math.noise(t * 9, i, 3)) * s.unrest * 1.2
				end
				if c.root then
					c.root.CFrame = CFrame.new(c.islandAt + Vector3.new(0, bobY, 0) + jitter)
						* CFrame.Angles(0, math.sin(t * 0.25 + i) * 0.08, math.sin(t * 0.4 + i) * 0.02 + jitter.X * 0.03)
				end
				local level = 0.5 + 0.5 * math.noise(t * 2.4, i * 3.1)
				if c.lit then
					local n = c.clip and 8 or 3 + math.floor(5 * level + 0.5)
					if c.ledLevel ~= n or c.clip ~= c.ledClip then
						setLeds(c, n)
					end
				end
				if c.vu then
					local goal = c.clip and 0.95 + math.sin(t * 40) * 0.04 or (c.lit and (-0.55 + level * 1.4) or -0.95)
					c.vu.angle = lerp(c.vu.angle, goal, math.min(1, dt * (c.lit and 9 or 3)))
					c.vu.needle.CFrame = c.vu.pivot * CFrame.Angles(0, 0, c.vu.angle) * CFrame.new(0, 1.0, 0)
				end
			end
			-- (H3) LAS PISTAS: flotan, laten con la música, y su guardián vive
			-- (y salta en los golpes cuando le toca tocar)
			local bs = Beat.state()
			for _, e in ipairs(s.pistas or {}) do
				if not e.still then
					e.root.CFrame = CFrame.new(e.at + Vector3.new(0, math.sin(t * 0.6 + e.k * 1.7) * 1.2, 0))
				end
				if e.lit then
					e.light.Brightness = e.baseLight * (1 + bs.pulse * 0.7)
				end
				if e.fig and not e.encased then
					local hop = s.playing == e.k and bs.pulse * 1.4 or 0
					local pos = (e.root.CFrame * CFrame.new(e.dais)).Position + Vector3.new(0, hop, 0)
					pcall(e.fig.update, e.fig, dt, CFrame.lookAt(pos, pos + e.face), { direction = e.face })
				end
			end
			if s.threadsAlive then
				for _, th in ipairs(s.threads or {}) do
					if not th.dead then
						th.part.Transparency = 0.55 - bs.pulse * 0.35
					end
				end
			end
			for _, r in ipairs(s.runners or {}) do
				if r.alive then
					r.u = (r.u - dt * r.speed) % 1
					r.part.Position = alongThread(s, r.u, r.line)
				end
			end
			-- las perillas del fondo giran despacio
			for _, kb in ipairs(s.knobs) do
				local a = math.sin(t * kb.speed + kb.phase) * 1.2
				kb.knob.CFrame = kb.base * CFrame.Angles(a, 0, 0)
				kb.mark.CFrame = kb.knob.CFrame * CFrame.new(0.55, 0, 0.6)
			end
			-- los altavoces: el cono late con la música
			local loud = math.clamp(music.PlaybackLoudness / 500, 0, 1)
			for _, w in ipairs(s.woofers) do
				w.part.CFrame = w.base * CFrame.new(loud * 0.5, 0, 0)
			end
		end
		-- LA PARTITURA: las notas fluyen por el pentagrama (o caen)
		for _, n in ipairs(s.notes) do
			local p
			if n.fall then
				n.vy -= dt * 14
				n.pos += Vector3.new(0, n.vy * dt, 0)
				n.spin += dt * n.spinSpeed
				p = n.pos
			elseif not frozen then
				n.u = (n.u + dt * s.scoreSpeed / 400) % 1
				p = staffPoint(-180 + n.u * 400, n.line) + Vector3.new(0, math.sin(t * 1.3 + n.phase) * 0.15, 0)
				n.pos, n.spin = p, 0
			end
			if p then
				local cfN = CFrame.new(p) * CFrame.Angles(n.spin, 0, math.rad(22) + n.spin * 0.6)
				n.head.CFrame = cfN
				n.stem.CFrame = cfN * CFrame.new(0.72, 1.75, 0)
				if n.flag then
					n.flag.CFrame = cfN * CFrame.new(1.15, 3.1, 0) * CFrame.Angles(0, 0, math.rad(-30))
				end
			end
		end
		-- (H3) EL APAGÓN: la bruma del Silencio corre por el Pentagrama, del
		-- Núcleo a la última Pista
		if s.wave then
			local front = alongThread(s, s.wave.u, 0)
			for i, f in ipairs(s.fog) do
				local back = alongThread(s, math.max(0, s.wave.u - (i % 13) * 0.012), (i % 5) - 2)
				f.part.CFrame = CFrame.new(back + Vector3.new(math.sin(t * 0.8 + f.wobble) * 4, math.cos(t * 0.7 + f.wobble) * 3, math.sin(t * 0.5 + i) * 4))
					* CFrame.Angles(t * f.spin, t * f.spin * 0.7, 0)
			end
			s.fogFront.Position = front
		end
		-- el Silencio nace en el Gran Fader (donde estaba Coda) y rueda hacia
		-- la izquierda, tragándose los canales
		if fogT >= 0 then
			local front = s.masterX + 10 - fogT * 280
			for _, f in ipairs(s.fog) do
				local x = front + f.offset
				f.part.CFrame = CFrame.new(Vector3.new(O.X + x, f.y + math.sin(t * 0.8 + f.wobble) * 1.5, f.z))
					* CFrame.Angles(t * f.spin, t * f.spin * 0.7, 0)
			end
			s.fogFront.Position = O + Vector3.new(front, 8, 0)
		end
		-- LIRA: gira alrededor de su padre (liraOrbit), parpadea cuando se
		-- apaga (liraFlicker) y su halo respira; congelada, se queda quieta
		if not frozen and s.lira.Transparency < 1 then
			if s.liraOrbit then
				s.lira.Position = s.liraBase + Vector3.new(math.sin(t * 0.9) * 1.4 * s.liraAmp, math.sin(t * 1.7) * 0.45 * s.liraAmp, math.cos(t * 0.9) * 0.9 * s.liraAmp)
			end
			if s.liraFlicker then
				local k = 0.5 + 0.5 * math.noise(t * 7, 5)
				s.liraLight.Brightness = (0.3 + 1.6 * k) * s.liraFlicker
				s.lira.Transparency = math.clamp(0.55 - k * 0.6 + (1 - s.liraFlicker) * 0.4, 0, 0.9)
			end
		end
		if s.liraHalo.Transparency < 1 then
			s.liraHalo.Position = s.lira.Position
			if not frozen then
				s.liraHalo.Size = Vector3.one * (2.6 + math.sin(t * 3.4) * 0.35) * s.haloScale
			end
		end
		-- la batuta de Coda dirige: su mano sigue un ocho en el aire
		if s.conduct and not frozen then
			local g = s.coda
			local head = (g.root * CFrame.new(0, 4.6, 0)).Position
			local fwd, right = g.root.LookVector, g.root.RightVector
			s.conductTarget.Position = head + fwd * 2.4 + right * (0.9 + math.sin(t * 2.6) * 0.9) + Vector3.new(0, math.sin(t * 5.2) * 0.45 - 0.4, 0)
		end
		-- la caja de música se tuerce (cuando ella se apaga)
		if s.boxWobble and musicbox and musicbox.Parent then
			musicbox.PlaybackSpeed = s.boxSpeed - 0.06 * (0.5 + 0.5 * math.sin(t * 6.3)) - 0.04 * math.noise(t * 3, 9)
		end
		if s.spark.Transparency < 1 then
			s.sparkHalo.Position = s.spark.Position
			s.sparkHalo.Size = Vector3.one * (2.6 + math.sin(t * 3.4) * 0.35)
		end
		if heart and heart.Parent and s.pulseOn then
			local L = heart.PlaybackLoudness
			peak = math.max(peak * 0.995, L, 1)
			if not beatHigh and L > peak * 0.55 then
				beatHigh = true
				pulse()
			elseif beatHigh and L < peak * 0.3 then
				beatHigh = false
			end
		end
		for _, trim in ipairs(s.masterTrim) do
			trim.part.CFrame = s.masterKnob.CFrame * trim.off
		end
		for _, trim in ipairs(s.grandTrim) do
			trim.part.CFrame = s.grandHandle.CFrame * trim.off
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
		shot(look(O + Vector3.new(-30, 70, -110), O + Vector3.new(0, 18, 20)), look(O + Vector3.new(-8, 36, -66), O + Vector3.new(0, 18, 10)), sec)
		tween(o.fade, 2.5, { BackgroundTransparency = 1 })
	end
	beats.channels = function(sec)
		local first, last = channelX(1), channelX(4)
		shot(look(O + Vector3.new(first - 8, 26, -34), O + Vector3.new(first, 22, -6)), look(O + Vector3.new(last + 8, 28, -36), O + Vector3.new(last, 22, -6)), sec)
		focusOn = nil
		for i, c in ipairs(s.channels) do
			task.delay((i - 1) * (sec / 4.6) + 0.4, function()
				lightChannel(c, true)
				play(AUDIO.chimes, 0.22, 0.8 + i * 0.1)
			end)
		end
		tween(music, sec, { Volume = 0.5 }, Enum.EasingStyle.Linear)
	end
	-- EL MAESTRO Y EL ALUMNO (plano nuevo, tercera vuelta): un recuerdo
	-- cálido. Coda, joven y sin capucha, ajusta el fader de los graves; Aria
	-- se lo señala, él lo baja y lo vuelve a subir en su sitio, la isla
	-- brilla, y ella le pone la mano en el hombro. Él la mira.
	beats.mentor = function(sec)
		local c = s.channels[4]
		local knob = c.knob
		local g, a = s.coda, s.guide
		g.model.Parent, a.model.Parent = s.folder, s.folder
		g:setHood(false)
		if not o.codaStop then
			o.codaStop = g:run()
		end
		o.ariaStop = a:run()
		local kx, ky, kz = knob.Position.X, knob.Position.Y, knob.Position.Z
		-- de pie a 3,4 del fader, que solo se mueve ±1,5 (un ajuste fino):
		-- así nunca se le mete debajo
		local cp = Vector3.new(kx, O.Y + TOP, kz + 3.4)
		g:place(CFrame.lookAt(cp, cp - Vector3.new(0, 0, 1)))
		g.crouch, g.pose.crouch = 0.3, 0.3
		g.gripOffset = Vector3.new(0, 0.9, 1.0)
		g:pointAt(knob)
		g:lookAt(knob)
		local ap = cp + Vector3.new(3.4, 0, 1.4)
		a:place(CFrame.lookAt(ap, Vector3.new(kx, ap.Y, kz)))
		a:lookAt(knob)
		a.gripOffset = nil
		a:pointAt(knob.Position + Vector3.new(0, 1, 0))
		local mid = cp + Vector3.new(1.7, 4.4, 0)
		shot(look(mid + Vector3.new(3, 1.8, -15), mid + Vector3.new(0, 0.4, 0)), look(mid + Vector3.new(1.4, 1.2, -10.5), mid + Vector3.new(0, 0.2, 0)), sec, Enum.EasingStyle.Sine)
		focusOn = mid
		tween(dof, 1.2, { FarIntensity = 0.45, NearIntensity = 0.15 })
		-- el color cálido del recuerdo
		tween(cc, 1.5, { TintColor = rgb(255, 226, 192), Saturation = -0.06 })
		task.delay(sec * 0.16, function()
			play(AUDIO.slide, 0.22, 1.15)
			tween(knob, 1.0, { Position = Vector3.new(kx, ky, kz + 1.5) }, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
		end)
		task.delay(sec * 0.34, function()
			a:pointAt(nil)
			a:lookAt(g.head)
		end)
		task.delay(sec * 0.42, function()
			play(AUDIO.slide, 0.22, 0.95)
			tween(knob, 1.3, { Position = Vector3.new(kx, ky, kz - 1.5) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			task.delay(1.2, function()
				-- la isla de los graves brilla: lo ha hecho bien
				tween(c.light, 0.3, { Brightness = 2.2 })
				task.delay(0.6, function()
					tween(c.light, 1.2, { Brightness = 0.9 })
				end)
				c.motes:Emit(40)
				play(AUDIO.chimes, 0.35, 1)
			end)
		end)
		task.delay(sec * 0.68, function()
			-- la mano de ella en su hombro; él la mira
			g:pointAt(nil)
			g.crouch = 0
			a.gripOffset = Vector3.new(0, 0.35, 0)
			a:pointAt(g.model:FindFirstChild("ArmR"))
			a:lookAt(g.head)
			g:lookAt(a.head)
		end)
	end
	-- Lo que queda de la voz de Lira (1 entera, 0 apagada): su parpadeo, su
	-- halo, cuánto gira y lo rápido que suena la caja de música
	local function liraFade(x)
		s.liraFlicker = x
		s.haloScale = 0.5 + 0.5 * x
		s.liraAmp = x
		s.boxSpeed = 0.62 + 0.38 * x
	end
	local function tweenLira(to, seconds)
		local v = new("NumberValue", { Value = s.liraFlicker or 1 })
		v.Changed:Connect(liraFade)
		tween(v, seconds, { Value = to }, Enum.EasingStyle.Linear)
	end
	local function hideAria()
		local a = s.guide
		if o.ariaStop then
			o.ariaStop()
			o.ariaStop = nil
		end
		a:pointAt(nil)
		a:lookAt(nil)
		a.gripOffset, a.backwards = nil, false
		a.model.Parent = nil
	end

	-- LIRA (plano 4): la luz baja de su isla, la de la Melodía, y gira
	-- alrededor de su padre, que la dirige con la batuta. Recuerdo cálido.
	beats.lira = function(sec)
		local g = s.coda
		hideAria()
		g.model.Parent = s.folder
		if not o.codaStop then
			o.codaStop = g:run()
		end
		g:setLook("before")
		local c1 = s.channels[1]
		local k1 = c1.knob.Position
		s.cp1 = Vector3.new(k1.X, O.Y + TOP, k1.Z + 3.4)
		g:place(CFrame.lookAt(s.cp1, s.cp1 - Vector3.new(0, 0, 1)))
		g.crouch, g.pose.crouch = 0, 0
		g.gripOffset, g.bothHands, g.backwards = nil, false, false
		s.conduct = true
		g:pointAt(s.conductTarget)
		g:lookAt(s.lira)
		-- ella baja de su isla
		s.liraBase = s.liraAt
		s.lira.Position = c1.islandAt + Vector3.new(0, -3, 0)
		s.lira.Transparency = 0
		s.liraHalo.Transparency = 0.86
		s.liraFx.Rate = 7
		tween(s.liraLight, 1.2, { Brightness = 1.6 })
		tween(s.lira, 2, { Position = s.liraAt }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
		task.delay(2, function()
			s.liraOrbit = true
		end)
		-- los dos, de tres cuartos, y la cámara se acerca despacio
		local mid = s.cp1 + Vector3.new(2.2, 5.2, -2.2)
		shot(look(s.cp1 + Vector3.new(9, 7, -16), mid), look(s.cp1 + Vector3.new(5.5, 5.6, -11.5), mid), sec, Enum.EasingStyle.Sine)
		focusOn = mid
		tween(dof, 1.2, { FarIntensity = 0.45, NearIntensity = 0.15 })
		tween(cc, 1.5, { TintColor = rgb(255, 222, 186), Saturation = -0.04 })
		fadeTo(music, 2, 0.12)
		musicbox = play(AUDIO.musicbox, 0, 1, true, true)
		fadeTo(musicbox, 1.5, 0.6)
		-- canta: cada nota suelta un anillo de voz
		s.singing = true
		task.spawn(function()
			local k = 0
			while s.singing and s.lira.Parent do
				k += 1
				if not s.liraFlicker then
					tween(s.liraLight, 0.45, { Brightness = 2.2 }, Enum.EasingStyle.Sine)
				end
				local ring = new("Part", {
					Shape = Enum.PartType.Cylinder, Anchored = true, CanCollide = false, CanQuery = false, CastShadow = false,
					Size = Vector3.new(0.08, 1.4, 1.4), Material = Enum.Material.Neon, Color = rgb(255, 214, 160), Transparency = 0.2 + (1 - (s.liraFlicker or 1)) * 0.6,
					CFrame = CFrame.new(s.lira.Position) * CFrame.Angles(0, math.rad(90 * (k % 2)), 0),
				}, s.folder)
				tween(ring, 1.4, { Size = Vector3.new(0.08, 7, 7) * (s.liraFlicker or 1), Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				task.wait(0.45)
				if not s.liraFlicker then
					tween(s.liraLight, 0.45, { Brightness = 1.3 }, Enum.EasingStyle.Sine)
				end
				task.wait(0.45 + (1 - (s.liraFlicker or 1)) * 0.6)
			end
		end)
	end
	-- SU VOZ SE APAGA (plano 5): ella parpadea y se encoge; él agarra el fader
	-- y lo empuja por encima del tope (pilotos en rojo); las otras islas
	-- tiemblan y pierden el color: arena, ventisca, humo. La cámara empieza en
	-- sus manos y sube hasta ver el mundo romperse.
	beats.fading = function(sec)
		local g = s.coda
		local c1 = s.channels[1]
		local knob = c1.knob
		local kp = knob.Position
		s.conduct = false
		g.gripOffset, g.bothHands = Vector3.new(0, 0.9, 1.0), true
		g:pointAt(knob)
		g.crouch = 0.35
		g:lookAt(s.lira)
		liraFade(1)
		s.boxWobble = true
		tweenLira(0.45, sec)
		fadeTo(musicbox, sec, 0.4)
		tween(cc, sec, { TintColor = rgb(228, 232, 250), Saturation = -0.18 })
		shot(look(kp + Vector3.new(4, 3, -7), kp + Vector3.new(0, 2.5, 2)), look(s.cp1 + Vector3.new(16, 10, -52), s.cp1 + Vector3.new(20, 15, 0)), sec, Enum.EasingStyle.Quad)
		focusOn = nil
		tween(dof, 1, { FarIntensity = 0.12, NearIntensity = 0 })
		task.delay(sec * 0.15, function()
			-- la empuja más allá del tope, inclinándose sobre ella
			play(AUDIO.slide, 0.5, 0.8)
			g.speed = 2
			g.backwards = false
			g:walkTo(s.cp1 - Vector3.new(0, 0, 2.6))
			tween(knob, 1.3, { Position = Vector3.new(kp.X, kp.Y, kp.Z - 2.6) }, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
			task.delay(1.3, function()
				c1.clip = true
				tween(c1.light, 0.4, { Brightness = 2.6 })
				play(AUDIO.sub, 0.5, 0.9)
				shake = 0.015
				local u = new("NumberValue", { Value = 0 })
				u.Changed:Connect(function(x)
					s.unrest = x
				end)
				tween(u, 2.5, { Value = 1 }, Enum.EasingStyle.Quad)
				for i = 2, 4 do
					local c = s.channels[i]
					greyIsland(c, 0.45, 3)
					tween(c.light, 2, { Brightness = 0.35 })
					if c.weather then
						c.weather.Rate = 70
					end
					c.lit = false
					setLeds(c, 2)
				end
				wind = play(AUDIO.wind, 0, 0.8, true, true)
				fadeTo(wind, 3, 0.3)
			end)
		end)
	end
	-- LA SÚPLICA (plano 6): Aria llega y le pone la mano en el hombro.
	-- "Ninguna canción es eterna, Coda. Déjala terminar." Él aparta la cara;
	-- ella suelta y da un paso atrás.
	beats.plea = function(sec)
		local g, a = s.coda, s.guide
		local cpos = g.root.Position
		a.model.Parent = s.folder
		if not o.ariaStop then
			o.ariaStop = a:run()
		end
		local from = cpos + Vector3.new(7, 0, 3.5)
		a:place(CFrame.lookAt(from, cpos))
		a:pointAt(nil)
		a.gripOffset, a.backwards = nil, false
		a.speed = 3.2
		a:lookAt(g.head)
		a:talk(true)
		a:walkTo(cpos + Vector3.new(2.6, 0, 0.9), function()
			a:face(cpos + Vector3.new(0, 0, -2))
			a.gripOffset = Vector3.new(0, 0.35, 0)
			a:pointAt(g.model:FindFirstChild("ArmR"))
		end)
		task.delay(sec * 0.55, function()
			a:talk(false)
		end)
		task.delay(sec * 0.62, function()
			-- él aparta la cara; ella suelta y retrocede, con la cabeza baja
			g:lookAt(cpos + Vector3.new(-6, 4, -2))
			play(AUDIO.step, 0.35, 0.6)
			a:pointAt(nil)
			a.backwards, a.speed = true, 1.6
			a:walkTo(cpos + Vector3.new(4.2, 0, 2))
			task.delay(1.2, function()
				a.backwards = false
				a:lookAt(cpos + Vector3.new(2, 0, -3))
			end)
		end)
		local mid = cpos + Vector3.new(1.4, 4.6, 0)
		shot(look(mid + Vector3.new(2.5, 0.8, -13), mid), look(mid + Vector3.new(1.5, 0.4, -9.5), mid), sec, Enum.EasingStyle.Sine)
		focusOn = mid
		tween(dof, 1, { FarIntensity = 0.5, NearIntensity = 0.2 })
		fadeTo(musicbox, sec, 0.22)
		tweenLira(0.22, sec)
	end
	-- EL FUNDIDO (plano 7): corte al Gran Fader. Coda dice su frase, se sube
	-- la capucha (y se le va el color), agarra la palanca con las dos manos y
	-- la baja despacio doblando las rodillas. Abajo, TODO SE CONGELA: las
	-- partículas en el aire, las notas, las islas; la música se corta en seco.
	-- Solo la última nota de Lira cuelga, roja.
	beats.fade = function(sec)
		local g = s.coda
		play(AUDIO.whoosh, 0.25, 0.8)
		hideAria()
		local stand = s.grandAt - Vector3.new(4.2, 0, 0)
		g.walkTarget, g.backwards = nil, false
		g:place(CFrame.lookAt(stand, stand + Vector3.new(1, 0, 0)))
		g.crouch, g.pose.crouch = 0, 0
		g.bothHands, g.gripOffset = false, nil
		g:pointAt(nil)
		g:lookAt(s.grandHandle)
		g:setLook("before")
		tween(cc, 0.8, { TintColor = rgb(214, 224, 255), Saturation = -0.22 })
		if not choir then
			choir = play(AUDIO.choir, 0, 1, true, true)
		end
		fadeTo(choir, 2, 0.3)
		fadeTo(music, 1.5, 0.05)
		local function head()
			return (g.root * CFrame.new(0, 4.4, 0)).Position
		end
		local h0 = head()
		-- de tres cuartos, desde abajo: la luz roja de la palanca en su cara
		-- (de tres cuartos por delante: él mira a +X, la palanca; la cámara
		-- se pone a su izquierda y por delante, sin chocar con el atril)
		shot(look(h0 + Vector3.new(5.5, -1.3, -5.2), h0), look(h0 + Vector3.new(4.4, -1.0, -4.2), h0), sec * 0.45, Enum.EasingStyle.Sine)
		focusOn = h0
		tween(dof, 0.8, { FarIntensity = 0.5, NearIntensity = 0.25 })
		g:talk(true)
		task.delay(sec * 0.2, function()
			g:talk(false)
		end)
		-- se sube la capucha: la mano a la nuca, y el color se le va
		task.delay(sec * 0.12, function()
			g:pointAt((g.root * CFrame.new(0.4, 6.8, 0.8)).Position)
			task.delay(0.55, function()
				g:setLook("after")
				play(AUDIO.inhale, 0.3, 1.3)
				for _ = 1, 12 do
					local size = 0.3 + math.random() * 0.5
					local at = head() + Vector3.new((math.random() - 0.5) * 2, (math.random() - 0.5) * 1.5, (math.random() - 0.5) * 2)
					local cube = box(s.folder, Vector3.one * size, at, rgb(118, 118, 128), nil, { Transparency = 0.2 })
					tween(cube, 1.2, { CFrame = CFrame.new(at + Vector3.new(0, 1.5 + math.random() * 2, 0)) * CFrame.Angles(math.random() * 3, math.random() * 3, 0), Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				end
				g:pointAt(nil)
			end)
		end)
		-- agarra la palanca
		task.delay(sec * 0.25, function()
			g.gripOffset, g.bothHands = Vector3.new(-0.5, 0.25, 0), true
			g:pointAt(s.grandHandle)
			g:lookAt(s.grandHandle)
		end)
		-- y la baja, despacio, doblando las rodillas
		local pullAt, pullFor = sec * 0.33, sec * 0.36
		task.delay(pullAt, function()
			play(AUDIO.lever, 0.65, 0.5)
			tween(s.grandHandle, pullFor, { Position = s.grandBottom }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			tween(s.masterKnob, pullFor, { Position = s.masterLow }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			local cv = new("NumberValue", { Value = 0 })
			cv.Changed:Connect(function(x)
				g.crouch = x
			end)
			tween(cv, pullFor, { Value = 0.6 }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			tweenLira(0.06, pullFor)
			fadeTo(musicbox, pullFor, 0.12)
			for _, c in ipairs(s.channels) do
				tween(c.light, pullFor, { Brightness = 0.3 })
			end
			-- plano lateral de cuerpo entero: él, doblándose, y la palanca que
			-- baja por su ranura (se lee la acción de un vistazo)
			task.delay(pullFor * 0.4, function()
				local mid = (g.root.Position + Vector3.new(0, 2.6, 0)):Lerp(s.grandHandle.Position, 0.45)
				shot(look(mid + Vector3.new(-1.5, 1.2, -11), mid), look(mid + Vector3.new(-1.2, 0.6, -9.5), mid + Vector3.new(0, -0.4, 0)), pullFor * 0.6, Enum.EasingStyle.Linear)
				focusOn = mid
			end)
		end)
		-- EL CONGELADO
		task.delay(pullAt + pullFor, function()
			play(AUDIO.boom, 0.9, 0.8)
			play(AUDIO.sub, 0.9, 0.55)
			music.Volume = 0
			if musicbox then
				musicbox:Stop()
			end
			if wind then
				wind.Volume = 0
			end
			if choir then
				choir.Volume = 0
			end
			fadeTo(bed, 0.2, 0.3)
			s.frozen = true
			s.boxWobble = false
			s.singing = false
			freezeParticles(true)
			g.frozen = true
			for _, c in ipairs(s.channels) do
				c.lit, c.clip = false, false
				setLeds(c, 0)
			end
			-- la última nota de Lira: roja, colgando en el aire
			s.lira.Transparency, s.lira.Color, s.lira.Size = 0, LINE, Vector3.one * 1.5
			s.liraHalo.Color, s.liraHalo.Transparency, s.liraHalo.Size = rgb(255, 120, 100), 0.7, Vector3.one * 4.5
			s.liraLight.Color, s.liraLight.Brightness, s.liraLight.Range = LINE, 4, 18
			s.noteAt = s.lira.Position
			cc.Saturation, cc.TintColor = -0.7, rgb(230, 234, 245)
			dof.FarIntensity, dof.NearIntensity = 0, 0
			focusOn = nil
			-- plano quieto desde el atril: Coda agachado en primer término y,
			-- detrás, toda la Mesa congelada con la nota roja al fondo
			local st = g.root.Position
			local at = st + Vector3.new(-24, 4.5, 6)
			shot(look(st + Vector3.new(2.5, 5.2, -10.5), at), look(st + Vector3.new(2.2, 5.1, -10.2), at), 3, Enum.EasingStyle.Linear)
		end)
	end
	-- EL SILENCIO (plano 8): el hielo se rompe y el Silencio sale de Coda;
	-- él se queda dentro, casi transparente, solo dos ojos pálidos. La bruma
	-- rueda por la Mesa; las notas de la Partitura caen. El mundo sigue
	-- parado (solo se mueve el Silencio).
	beats.silence = function(sec)
		local g = s.coda
		local h = (g.root * CFrame.new(0, 4.4, 0)).Position
		shot(look(h + Vector3.new(4.5, 0.6, -6.5), h), look(O + Vector3.new(-40, 30, -70), O + Vector3.new(10, 14, 0)), sec, Enum.EasingStyle.Quad)
		focusOn = h
		tween(dof, 0.6, { FarIntensity = 0.4, NearIntensity = 0 })
		play(AUDIO.inhale, 0.6, 0.8)
		s.unrest = 0
		local burst = 0.9
		task.delay(burst, function()
			focusOn = nil
			tween(dof, 1.5, { FarIntensity = 0.05 })
			play(AUDIO.boom, 0.6, 0.6)
			shake = 0.03
			if not wind then
				wind = play(AUDIO.wind, 0, 0.7, true, true)
			end
			fadeTo(wind, 1, 0.45)
			fadeTo(choir, 2, 0.45)
			fadeTo(bed, sec, 0.4)
			freezeParticles(false)
			s.dust.Color = ColorSequence.new(rgb(150, 150, 160))
			s.dust.Rate = 6
			-- el estallido: cubos que salen de él
			for _ = 1, 30 do
				local size = math.random() * 1.6 + 0.6
				local cube = box(s.folder, Vector3.one * size, h + Vector3.new(math.random() * 2 - 1, math.random() * 4 - 3, math.random() * 2 - 1), rgb(118, 118, 128), nil, { Transparency = 0.2 })
				local dir = Vector3.new(math.random() * 2 - 1, math.random() * 1.2, math.random() * 2 - 1).Unit
				tween(cube, 2.4, { CFrame = CFrame.new(cube.Position + dir * (8 + math.random() * 10)) * CFrame.Angles(math.random() * 3, math.random() * 3, 0), Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			end
			-- él se queda dentro: casi transparente, los ojos encendidos
			for _, e in ipairs(g.parts) do
				if not table.find(g.eyes, e.part) and e.part.Transparency < 1 then
					tween(e.part, 1.6, { Transparency = 0.8, Color = rgb(110, 110, 120) })
				end
			end
			for _, eye in ipairs(g.eyes) do
				tween(eye, 1, { Color = rgb(210, 222, 245) })
			end
			s.smoke.Rate = 0
			s.fogFront.Position = h
			s.smoke:Emit(14)
			for _, f in ipairs(s.fog) do
				tween(f.part, 1.5, { Transparency = 0.2 })
			end
			s.smoke.Rate = 14
			fogT = 0
			local rollFor = sec - burst
			local v = new("NumberValue", { Value = 0 })
			v.Changed:Connect(function(x)
				fogT = x
			end)
			tween(v, rollFor, { Value = 1.2 }, Enum.EasingStyle.Linear)
			tween(cc, rollFor, { Saturation = -0.45 }, Enum.EasingStyle.Linear)
			-- cada cosa se apaga cuando la bruma le llega: islas, haces de
			-- luz, pentagrama y notas (que se vuelven grises y caen)
			local fogSpeed = 280 * 1.2 / rollFor
			local function reachOf(x)
				return math.max(0, (s.masterX + 10 - x) / fogSpeed)
			end
			for _, c in ipairs(s.channels) do
				task.delay(reachOf(channelX(c.index)), function()
					lightChannel(c, false)
					if c.weather then
						c.weather.Rate = 0
					end
					play(AUDIO.sub, 0.35, 0.75)
					shake = 0.012
				end)
			end
			for _, seg in ipairs(s.staff) do
				task.delay(reachOf(seg.x), function()
					tween(seg.part, 1.2, { Color = rgb(110, 110, 120), Transparency = 0.88 })
				end)
			end
			for _, n in ipairs(s.notes) do
				task.delay(reachOf(-180 + n.u * 400) + math.random() * 0.4, function()
					if n.fall then
						return
					end
					n.fall, n.vy, n.spinSpeed = true, math.random() * 2, (math.random() - 0.5) * 3
					for _, p in ipairs({ n.head, n.stem, n.flag }) do
						p.Material = Enum.Material.SmoothPlastic
						tween(p, 0.6, { Color = rgb(120, 120, 130) })
						tween(p, 2.8, { Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
					end
				end)
			end
			for k, beam in ipairs(s.beams) do
				task.delay(reachOf((k - 3) * 30), function()
					beam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.93), NumberSequenceKeypoint.new(1, 1) })
				end)
			end
		end)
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
		fadeTo(wind, 3, 0)
		fadeTo(choir, 3, 0.06)
		fadeTo(bed, 3, 0.18)
		task.delay(1.1, function()
			-- la última nota de Lira, roja, cae despacio sobre la mesa... y late
			s.spark.Position = s.noteAt or s.liraAt
			s.spark.Transparency = 0
			s.lira.Transparency, s.liraHalo.Transparency, s.liraLight.Brightness = 1, 1, 0
			tween(s.sparkHalo, 0.8, { Transparency = 0.86 })
			tween(s.spark, 1.2, { Position = s.sparkRest }, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out)
			tween(s.sparkLight, 0.6, { Brightness = 2.6 })
			task.delay(1.0, function()
				play(AUDIO.chimes, 0.16, 1.6)
			end)
			heart = play(AUDIO.heart, 0, 1, true, true)
			fadeTo(heart, 1.5, 0.75)
			s.pulseOn = true
		end)
		tween(eq, sec, { HighGain = -12, MidGain = -4 })
		tween(music, sec, { Volume = 0.2 }, Enum.EasingStyle.Linear)
	end
	beats.line = function(sec)
		tween(cc, sec * 0.7, { Saturation = 0, TintColor = rgb(255, 246, 236) }, Enum.EasingStyle.Linear)
		tween(dof, 1, { FarIntensity = 0.25, NearIntensity = 0 })
		tween(eq, 2, { HighGain = 0, MidGain = 0 })
		fadeTo(heart, 3, 0.3)
		fadeTo(choir, 2, 0)
		local y = 1.4
		local points = {}
		local x, z = s.sparkRest.X - O.X, s.sparkRest.Z - O.Z
		local O2 = O + Vector3.new(0, y, 0)
		table.insert(points, O2 + Vector3.new(x, 0, z))
		-- (14/11) sale del canal de Lira y cruza la Mesa hacia el Gran Fader,
		-- sin pisar ningún fader (los tramos verticales caen entre canales)
		for _, leg in ipairs({ { 0, 8 }, { 26, 0 }, { 0, -12 }, { 26, 0 }, { 0, 19 }, { 26, 0 }, { 0, -10 }, { 11, 0 } }) do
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
		s.pulseSize = 1.6
		s.sparkFx.Rate = 20
		local segs = {}
		for k = 1, #points - 1 do
			segs[k] = box(s.folder, Vector3.new(0.1, 0.1, 0.1), O - Vector3.new(0, 80, 0), LINE)
		end
		local start = os.clock()
		local turned = 1
		local springDone = false
		-- (baja, por debajo de las islas, y mirando un poco por delante)
		follow = function()
			local at = head.Position
			return CFrame.lookAt(at + Vector3.new(-6, 10, -19), at + Vector3.new(5, 0, 2))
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
				-- cada giro: anillo de luz, una campanilla y un golpe de cámara
				if d >= acc + len and k >= turned and k < #points - 1 then
					turned = k + 1
					local ring = new("Part", {
						Shape = Enum.PartType.Cylinder, Anchored = true, CanCollide = false, CanQuery = false, CastShadow = false,
						Size = Vector3.new(0.2, 2, 2), Material = Enum.Material.Neon, Color = rgb(255, 170, 150),
						CFrame = CFrame.new(b) * CFrame.Angles(0, 0, math.rad(90)),
					}, s.folder)
					tween(ring, 0.6, { Size = Vector3.new(0.2, 9, 9), Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
					sfx(SOUND.ping, 0.18, 0.8 + (k % 3) * 0.1)
					play(AUDIO.chimes, 0.08, 1.2 + (k % 4) * 0.08)
					shake = 0.008
				end
				acc += len
			end
			head.Position = at + Vector3.new(0, 0.3, 0)
			-- en el primer giro vuelve la Melodía (el canal de Lira) y el
			-- mundo deja de estar congelado
			if not springDone and turned >= 2 then
				springDone = true
				s.frozen = false
				lightChannel(s.channels[1], true, 1.5)
				play(AUDIO.chimes, 0.4, 1)
				-- la Partitura vuelve a sonar, un poco: un tramo del pentagrama
				-- se enciende y unas pocas notas rojas echan a andar
				for _, seg in ipairs(s.staff) do
					if seg.x < channelX(1) + 40 then
						tween(seg.part, 1.5, { Color = rgb(255, 214, 190), Transparency = 0.55 })
					end
				end
				for k = 1, 6 do
					local n = s.notes[k]
					n.fall = nil
					n.u = (channelX(1) - 40 + k * 9 + 180) / 400
					for _, p in ipairs({ n.head, n.stem, n.flag }) do
						p.Material = Enum.Material.Neon
						p.Color = rgb(255, 150, 130)
						tween(p, 1.2, { Transparency = 0.15 })
					end
				end
				s.scoreSpeed = 3
				s.dust.Color = ColorSequence.new(rgb(255, 230, 190))
				s.dust.Rate = 16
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
		g:place(CFrame.lookAt(s.guideStart, s.guideStart + Vector3.new(1, 0, 0.6)))
		g:pointAt(nil)
		g.gripOffset = nil
		local stop = g:run()
		local lineAt = s.lineEnd or (O + Vector3.new(-45, 1.4, 2))
		-- (la Línea acaba a la izquierda del canal 1: nada tapa el primer plano)
		local stand = Vector3.new(lineAt.X - 4, O.Y + TOP, lineAt.Z - 6)
		g.speed = 5
		g.onStep = function()
			play(AUDIO.step, 0.22, 0.95 + math.random() * 0.2)
		end
		-- hacia dónde hablará: hacia donde está ahora la cámara que la sigue
		-- (el primer plano se pone justo ahí, así nunca sale de espaldas)
		local talkDir = nil
		g:lookAt(lineAt)
		g:walkTo(stand, function()
			g.onStep = nil
			g:face(lineAt)
			g:setCrouch(1)
			play(AUDIO.step, 0.3, 0.8)
			task.wait(1.6)
			g:setCrouch(0)
			task.wait(0.4)
			-- a cámara
			local p = g.root.Position
			local cam = talkDir and (p + talkDir * 20) or workspace.CurrentCamera.CFrame.Position
			g:face(cam)
			g:lookAt(Vector3.new(cam.X, p.Y + 4.6, cam.Z))
		end)
		follow = function()
			local p = g.root.Position
			return CFrame.lookAt(p + Vector3.new(-10, 8, -15), p + Vector3.new(0, 3.4, 0))
		end
		focusOn = g.root.Position
		tween(dof, 1, { FarIntensity = 0.6, NearIntensity = 0.3 })
		fadeTo(heart, 4, 0.12)
		task.delay(sec * 0.45, function()
			-- primer plano: la cara mientras habla (se gira hacia aquí)
			local headAt = (g.root * CFrame.new(0, 4.9, 0)).Position
			local front = (workspace.CurrentCamera.CFrame.Position - g.root.Position) * Vector3.new(1, 0, 1)
			front = front.Magnitude > 0 and front.Unit or Vector3.new(0, 0, -1)
			talkDir = front
			g:face(g.root.Position + front * 20)
			g:lookAt(headAt + front * 20)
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
		for _, snd in ipairs({ music, bed, heart, choir, wind }) do
			fadeTo(snd, sec, 0)
		end
	end

	--[[
		EL PRÓLOGO NUEVO (14/11/2026, fase H3 de PLAN_MUNDOS_Y_GUARDIANES.md,
		8.3): el universo que baila, la orquesta de los guardianes, el Núcleo,
		el Fundido, el apagón por el Pentagrama, la caída de la Nota y el
		PRIMER TOQUE del jugador, que devuelve el color. Mostrar, no contar:
		casi sin frases. Los planos de antes (mentor, lira, fading, plea…)
		quedan para los RECUERDOS que se desbloquearán Pista a Pista.
	]]
	local function guardianPos(e)
		return (e.root.CFrame * CFrame.new(e.dais)).Position
	end
	local function flatRight(f)
		return Vector3.new(-f.Z, 0, f.X)
	end
	local GH = 4.6 -- a qué altura se mira al guardián
	-- (H3) el cielo con estrellas de verdad mientras dure el prólogo
	local otherSkies = {}
	for _, sky in ipairs(Lighting:GetChildren()) do
		if sky:IsA("Sky") then
			table.insert(otherSkies, sky)
			sky.Parent = nil
		end
	end
	-- (un cielo de espacio con nebulosa: imágenes de un skybox público de la
	-- Creator Store; solo las imágenes, el modelo traía scripts y se borró)
	-- (nebulosa oscura azulada, comparada con Play contra un cielo realista)
	local SKY = "http://www.roblox.com/asset/?id="
	local starSky = new("Sky", {
		Name = "StorySky", StarCount = 3000, CelestialBodiesShown = false,
		SkyboxBk = SKY .. "15876639664", SkyboxDn = SKY .. "15876640889", SkyboxFt = SKY .. "15876642239",
		SkyboxLf = SKY .. "15876643594", SkyboxRt = SKY .. "15876651657", SkyboxUp = SKY .. "15876652801",
	}, Lighting)
	beats.cosmos = function(sec)
		tween(o.fade, math.min(4, sec * 0.5), { BackgroundTransparency = 1 })
		-- sin niebla: el cielo con estrellas se ve (la niebla clásica lo tapa)
		Lighting.FogStart, Lighting.FogEnd = 0, 100000
		s.coda.model.Parent = nil
		local p2, mid = s.pistas[2].at, s.pistas[4].at
		-- desde el Núcleo, a lo largo del Pentagrama (las Pistas en fila, la
		-- primera muy cerca); la cámara se abre de lado hasta verlas todas
		shot(look(O + Vector3.new(-40, 40, 40), p2 + Vector3.new(0, -6, 0)), look(mid + Vector3.new(-300, 70, -150), mid + Vector3.new(0, 0, 60)), sec, Enum.EasingStyle.Sine)
		tween(dof, 1, { FarIntensity = 0, NearIntensity = 0 })
	end
	beats.orchestra = function(sec)
		-- un plano por Pista; cada guardián suma su luz (y la cámara lo rodea)
		local share = { 1.2, 1.2, 1.2, 1.2, 0.8, 0.8, 0.6 }
		local total = 0
		for _, v in ipairs(share) do
			total += v
		end
		local at = 0
		for k, v in ipairs(share) do
			local len = sec * v / total
			task.delay(at, function()
				if skipped() then
					return
				end
				local e = s.pistas[k]
				s.playing = k
				local gp = guardianPos(e) + Vector3.new(0, GH, 0)
				local f, r = e.face, flatRight(e.face)
				local side = k % 2 == 0 and 1 or -1
				shot(look(gp + f * 26 + r * 10 * side + Vector3.new(0, 8, 0), gp), look(gp + f * 18 + r * 4 * side + Vector3.new(0, 5, 0), gp + Vector3.new(0, 0.5, 0)), len + 0.3, Enum.EasingStyle.Sine)
				focusOn = gp
				tween(dof, 0.4, { FarIntensity = 0.35, NearIntensity = 0 })
				e.motes:Emit(26)
				e.light.Brightness = 4
				play(AUDIO.chimes, 0.07, 0.8 + k * 0.08)
			end)
			at += len
		end
	end
	beats.nucleo = function(sec)
		s.playing = nil
		focusOn = nil
		local g = s.coda
		g.model.Parent = s.folder
		local stand = s.grandAt - Vector3.new(4.2, 0, 0)
		g.walkTarget, g.backwards = nil, false
		g:place(CFrame.lookAt(stand, stand + Vector3.new(1, 0, 0)))
		g.crouch, g.pose.crouch = 0, 0
		g.bothHands, g.gripOffset = false, nil
		g:pointAt(nil)
		g:lookAt(s.grandHandle)
		g:setLook("after")
		-- la música se tuerce (desafina) y se oscurece
		tween(music, sec, { PlaybackSpeed = 0.9 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		tween(eq, sec, { HighGain = -10, MidGain = -3 })
		choir = choir or play(AUDIO.choir, 0, 1, true, true)
		fadeTo(choir, sec, 0.32)
		tween(cc, sec, { TintColor = rgb(214, 224, 255), Saturation = -0.2 })
		-- 1) de espaldas, la Mesa y la palanca; 2) la mano en la palanca;
		-- 3) los ojos
		-- desde el lado del Pentagrama: los hilos salen de la Mesa hacia la
		-- cámara y, al fondo, la figura con capucha en el Gran Fader
		shot(look(O + Vector3.new(30, 34, 95), s.grandAt + Vector3.new(-6, 2, 0)), look(O + Vector3.new(44, 22, 62), s.grandAt + Vector3.new(-4, 3, 0)), sec * 0.4, Enum.EasingStyle.Sine)
		task.delay(sec * 0.4, function()
			g.gripOffset, g.bothHands = Vector3.new(-0.5, 0.25, 0), true
			g:pointAt(s.grandHandle)
			play(AUDIO.step, 0.25, 0.8)
			local hp = s.grandHandle.Position
			shot(look(hp + Vector3.new(-4, 2.2, -5.5), hp), look(hp + Vector3.new(-3.2, 1.8, -4.4), hp), sec * 0.3, Enum.EasingStyle.Sine)
			focusOn = hp
			tween(dof, 0.4, { FarIntensity = 0.5, NearIntensity = 0.2 })
		end)
		task.delay(sec * 0.7, function()
			local h = (g.root * CFrame.new(0, 4.4, 0)).Position
			-- (entre él y el atril: antes la cámara se metía en el atril)
			shot(look(h + Vector3.new(1.6, 0.2, -2.6), h), look(h + Vector3.new(1.3, 0.1, -2.1), h), sec * 0.3, Enum.EasingStyle.Linear)
			focusOn = h
		end)
	end
	beats.fundido = function(sec)
		local g = s.coda
		play(AUDIO.lever, 0.7, 0.6)
		local pullFor = math.min(0.7, sec * 0.2)
		tween(s.grandHandle, pullFor, { Position = s.grandBottom }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		tween(s.masterKnob, pullFor, { Position = s.masterLow }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		local cv = new("NumberValue", { Value = 0 }, s.folder)
		cv.Changed:Connect(function(x)
			g.crouch = x
		end)
		tween(cv, pullFor, { Value = 0.6 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		local mid = (g.root.Position + Vector3.new(0, 2.6, 0)):Lerp(s.grandHandle.Position, 0.45)
		shot(look(mid + Vector3.new(-1.5, 1.2, -11), mid), look(mid + Vector3.new(-1.3, 0.9, -10), mid), pullFor, Enum.EasingStyle.Linear)
		focusOn = mid
		task.delay(pullFor, function()
			-- EL CONGELADO: silencio total
			play(AUDIO.boom, 0.9, 0.8)
			play(AUDIO.sub, 0.9, 0.55)
			music:Pause()
			music.Volume = 0
			if choir then
				choir.Volume = 0
			end
			fadeTo(bed, 0.2, 0.3)
			s.frozen = true
			freezeParticles(true)
			g.frozen = true
			cc.Saturation, cc.TintColor = -0.6, rgb(230, 234, 245)
			dof.FarIntensity, dof.NearIntensity = 0, 0
			focusOn = nil
			-- y, quieto, todo el Pentagrama colgando del Núcleo
			task.delay(sec * 0.35, function()
				local mid4 = s.pistas[3].at
				shot(look(O + Vector3.new(40, 22, -24), mid4), look(O + Vector3.new(38, 22, -22), mid4), sec, Enum.EasingStyle.Linear)
			end)
		end)
	end
	beats.apagon = function(sec)
		-- el Silencio sale del Núcleo y apaga las Pistas, una a una
		local g = s.coda
		g.model.Parent = nil
		freezeParticles(false)
		wind = wind or play(AUDIO.wind, 0, 0.7, true, true)
		fadeTo(wind, 1, 0.45)
		play(AUDIO.inhale, 0.6, 0.8)
		for _, f in ipairs(s.fog) do
			tween(f.part, 1, { Transparency = 0.15 })
		end
		s.smoke.Rate = 14
		s.threadsAlive = false
		for _, r in ipairs(s.runners) do
			r.alive = false
			tween(r.part, 1, { Transparency = 1 })
		end
		s.wave = { u = 0 }
		local v = new("NumberValue", { Value = 0 }, s.folder)
		v.Changed:Connect(function(x)
			s.wave.u = x
		end)
		local runFor = sec * 0.9
		tween(v, runFor, { Value = 1.04 }, Enum.EasingStyle.Linear)
		-- la cámara corre al lado de la bruma
		follow = function()
			local front = alongThread(s, s.wave.u, 0)
			return CFrame.lookAt(front + Vector3.new(-95, 40, -10), front + Vector3.new(0, 0, 30))
		end
		local cum = 0
		for k, e in ipairs(s.pistas) do
			cum += s.threadLens[k]
			task.delay(runFor * (cum / s.threadTotal) / 1.04, function()
				if skipped() then
					return
				end
				play(AUDIO.sub, 0.4, 0.7 + k * 0.03)
				shake = 0.012
				-- apagada, pero que se lea: una luz fría y tenue
				e.lit = false
				tween(e.light, 0.6, { Brightness = 0.45, Color = rgb(170, 186, 230) })
				for _, kk in ipairs({ 0.35, 0.65, 0.88 }) do
					task.delay(kk * 0.5, function()
						greyPista(e, kk)
					end)
				end
				-- el guardián, encerrado en cubos grises
				e.encased = true
				local gp = guardianPos(e)
				if e.fig and e.fig.model then
					for _, d in ipairs(e.fig.model:GetDescendants()) do
						if d:IsA("BasePart") then
							local c = d.Color
							local l = 0.3 * c.R + 0.59 * c.G + 0.11 * c.B
							d.Color = Color3.new(0.3 + l * 0.35, 0.3 + l * 0.35, 0.32 + l * 0.36)
							d.Material = Enum.Material.SmoothPlastic
							if d:IsA("MeshPart") then
								d.TextureID = ""
							end
						end
					end
				end
				for _ = 1, 16 do
					local size = (0.5 + math.random() * 0.6) * GUARD_SCALE * 0.12
					local at = gp + Vector3.new((math.random() - 0.5) * 1.6, math.random() * 1.8, (math.random() - 0.5) * 1.6) * GUARD_SCALE * 0.25
					local cube = box(s.folder, Vector3.one * 0.1, at, rgb(118, 118, 128), nil, { Transparency = 0.1 })
					tween(cube, 0.5, { Size = Vector3.one * size, CFrame = CFrame.new(at) * CFrame.Angles(math.random() * 3, math.random() * 3, 0) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				end
				for _, th in ipairs(s.threads) do
					if th.k == k then
						th.dead = true
						tween(th.part, 0.6, { Color = rgb(96, 96, 106), Transparency = 0.85 })
					end
				end
			end)
		end
	end
	beats.caida = function(sec)
		-- una sola Nota no se apaga: se suelta del hilo y cae a la Primavera
		follow = nil
		s.wave = nil
		for _, f in ipairs(s.fog) do
			tween(f.part, 2, { Transparency = 1 })
		end
		s.smoke.Rate = 0
		fadeTo(wind, sec, 0.2)
		local e1 = s.pistas[1]
		e1.still = true
		e1.root.CFrame = CFrame.new(e1.at)
		local from = alongThread(s, 0.04, 0) + Vector3.new(0, 4, 0)
		-- en el prado, delante del estrado (no encima)
		local land = (e1.root.CFrame * CFrame.new(Vector3.new(-13, 0.35, -5) * PISTA_SCALE)).Position + Vector3.new(0, 0.8, 0)
		s.sparkRest = land
		s.spark.Size = Vector3.one * 1.2
		s.spark.Position = from
		s.spark.Transparency = 0
		s.sparkHalo.Transparency = 0.8
		s.sparkLight.Brightness = 3
		s.sparkFx.Rate = 12
		play(AUDIO.whoosh, 0.3, 0.7)
		local v = new("NumberValue", { Value = 0 }, s.folder)
		local ctrl = from:Lerp(land, 0.5) + Vector3.new(-30, 40, 0)
		v.Changed:Connect(function(x)
			local a, b = from:Lerp(ctrl, x), ctrl:Lerp(land, x)
			s.spark.Position = a:Lerp(b, x)
		end)
		tween(v, sec * 0.85, { Value = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		follow = function()
			local p = s.spark.Position
			return CFrame.lookAt(p + Vector3.new(-16, 9, -14), p + Vector3.new(0, -2, 0))
		end
		task.delay(sec * 0.85, function()
			follow = nil
			play(AUDIO.thump or SOUND.thump, 0.5, 0.8)
			s.sparkFx.Rate = 0
			s.sparkFx:Emit(30)
			shake = 0.02
		end)
	end
	beats.sola = function(sec)
		-- la Nota, sola en el valle gris; late. Espera al jugador.
		local at = s.sparkRest
		shot(look(at + Vector3.new(-9, 4.5, -8), at), look(at + Vector3.new(-6, 2.6, -5.5), at), sec, Enum.EasingStyle.Sine)
		focusOn = at
		tween(dof, 1.2, { FarIntensity = 0.55, NearIntensity = 0.15 })
		heart = heart or play(AUDIO.heart, 0, 1, true, true)
		fadeTo(heart, 1.2, 0.7)
		s.pulseOn = true
		task.delay(sec * 0.55, function()
			if skipped() then
				return
			end
			local hint = new("TextLabel", {
				Name = "TapHint", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.7), Size = UDim2.new(0.4, 0, 0, 56), FontFace = TITLE_FONT,
				TextScaled = true, TextColor3 = CREAM, TextTransparency = 1, Text = "TOCA", ZIndex = 30,
			}, o.gui)
			tween(hint, 1.2, { TextTransparency = 0.15 })
			s.tapHint = hint
		end)
	end
	beats.color = function(sec)
		-- EL PRIMER TOQUE: la canción vuelve en su pico y el color brota
		if s.tapHint then
			local hint = s.tapHint
			tween(hint, 0.2, { TextTransparency = 1 })
			task.delay(0.3, function()
				hint:Destroy()
			end)
		end
		s.pulseOn = false
		fadeTo(heart, 0.5, 0)
		fadeTo(wind, 0.5, 0)
		music.PlaybackSpeed = 1
		eq.HighGain, eq.MidGain = 0, 0
		music:Play()
		music.TimePosition = M.resume
		music.Volume = M.volume
		play(AUDIO.chimes, 0.3, 1.2)
		play(AUDIO.boom, 0.35, 1.3)
		shake = 0.02
		-- el mundo vuelve a moverse
		s.frozen = false
		freezeParticles(false)
		tween(cc, 1.4, { Saturation = 0.08, TintColor = rgb(255, 246, 236) })
		tween(dof, 1, { FarIntensity = 0.2, NearIntensity = 0 })
		local e1 = s.pistas[1]
		local land = s.sparkRest
		-- el color corre por la Primavera desde la Nota
		for part, color in pairs(e1.colors) do
			if part.Parent then
				local d = (part.Position - land).Magnitude
				task.delay(d / 22, function()
					part.Color = color
				end)
			end
		end
		task.delay(0.8, function()
			for _, p in ipairs(e1.neon) do
				p.Material = Enum.Material.Neon
			end
		end)
		e1.lit = true
		e1.baseLight = 1.1
		e1.light.Color = Color3.new(1, 1, 1):Lerp(e1.def.color, 0.45)
		e1.light.Brightness = 1.8
		e1.motes:Emit(40)
		-- el hilo de la Primavera al Núcleo vuelve a brillar (débil)
		for _, th in ipairs(s.threads) do
			if th.k == 1 then
				th.dead = false
				tween(th.part, 2, { Color = rgb(255, 232, 190), Transparency = 0.6 })
			end
		end
		-- LA LÍNEA: la Nota se pone en marcha y gira con el pulso
		-- (por el prado, alejándose del estrado; un giro cada dos golpes)
		local legs = { Vector3.new(0, 0, -1), Vector3.new(1, 0, 0), Vector3.new(0, 0, -1), Vector3.new(1, 0, 0) }
		local beatLen = 60 / M.bpm
		local speed = 3.4 / beatLen
		local pos = land
		task.spawn(function()
			for i, dir in ipairs(legs) do
				if skipped() then
					return
				end
				local seg = box(s.folder, Vector3.new(1.2, 1.2, 1.2), pos, LINE, Enum.Material.Neon)
				local start = pos
				local t0 = os.clock()
				while os.clock() - t0 < beatLen * 2 do
					local d = (os.clock() - t0) * speed
					pos = start + dir * d
					seg.Size = Vector3.new(1.2, 1.2, 1.2) + Vector3.new(math.abs(dir.X), 0, math.abs(dir.Z)) * d
					seg.Position = (start + pos) / 2
					s.spark.Position = pos
					task.wait()
				end
				play(AUDIO.chimes, 0.12, 1 + i * 0.1)
				s.sparkFx:Emit(12)
			end
		end)
		follow = function()
			local p = s.spark.Position
			return CFrame.lookAt(p + Vector3.new(-9, 7, 13), p + Vector3.new(2, 0, -6))
		end
		-- y la cámara se aleja: la Primavera de color entre las Pistas grises
		task.delay(sec * 0.45, function()
			follow = nil
			local p = e1.at
			shot(look(p + Vector3.new(-30, 16, -34), p), look(p + Vector3.new(-120, 70, -110), s.pistas[3].at), sec * 0.55, Enum.EasingStyle.Sine)
			focusOn = nil
			tween(dof, 1, { FarIntensity = 0 })
		end)
		-- el título, en el pico
		task.delay(sec * 0.6, function()
			local title = new("TextLabel", {
				Name = "Title", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.new(0.7, 0, 0.16, 0), FontFace = TITLE_FONT,
				TextScaled = true, TextColor3 = CREAM, TextTransparency = 1, Text = "MIXING LINE", ZIndex = 30,
			}, o.gui)
			tween(title, 1.2, { TextTransparency = 0 })
			task.delay(sec * 0.4 + 1.5, function()
				title:Destroy()
			end)
		end)
	end

	o.fade.BackgroundTransparency = 0
	tween(o.top, 0.8, { Size = UDim2.new(1, 0, 0.11, 0) })
	tween(o.bottom, 0.8, { Size = UDim2.new(1, 0, 0.11, 0) })
	local step = 1
	-- (H3) la música arranca con el primer plano, y los planos siguen un
	-- horario fijo (sin ir sumando retrasos), salvo la espera del toque
	do
		local waited = os.clock()
		while not music.IsLoaded and os.clock() - waited < 5 do
			task.wait(0.05)
		end
		music:Play()
		music.TimePosition = M.start
	end
	local due = os.clock()
	-- (para revisar planos con capturas en Studio: el atributo StorySlow del
	-- jugador alarga cada plano; los jugadores nunca lo tienen)
	local slow = math.clamp(tonumber(player:GetAttribute("StorySlow")) or 1, 1, 8)
	local tapConn = UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		local t = input.UserInputType
		if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch or input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.ButtonA then
			s.tapped = true
		end
	end)
	for _, shotDef in ipairs(Story.PROLOGUE) do
		if skipped() then
			break
		end
		if deps.funnel then
			deps.funnel(step, "prologo-" .. shotDef.beat)
		end
		step += 1
		-- (para revisarla: en qué plano va, como atributo del jugador)
		player:SetAttribute("StoryBeat", shotDef.beat)
		local ok, err = pcall(beats[shotDef.beat], shotDef.seconds * slow)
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
		due += shotDef.seconds * slow
		local cut = false
		while os.clock() < due do
			if skipped() then
				cut = true
				break
			end
			task.wait(0.03)
		end
		if cut then
			break
		end
		-- (H3) la Nota espera al jugador (como mucho 14 s)
		if shotDef.waitTap then
			s.tapped = false
			local t0 = os.clock()
			while not s.tapped and os.clock() - t0 < 14 and not skipped() do
				task.wait(0.03)
			end
			if skipped() then
				break
			end
			due = os.clock()
		end
	end
	tapConn:Disconnect()
	Beat.follow(beatBefore)
	starSky:Destroy()
	for _, sky in ipairs(otherSkies) do
		sky.Parent = Lighting
	end
	o.fade.BackgroundTransparency = 0
	loop:Disconnect()
	for _, snd in ipairs(sounds) do
		snd:Destroy()
	end
	group:Destroy()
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
