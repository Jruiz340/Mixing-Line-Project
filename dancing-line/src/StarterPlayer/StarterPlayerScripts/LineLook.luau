--[[
	LineLook
	Lo que se ve encima de la linea y detras de ella, armado en 3D a partir
	de los diseños puestos (Skins): la ESTELA (una cinta de luz y/o
	particulas), el ADORNO de la cabeza y TU AVATAR, que con el diseño de
	linea "avatar" corre EN LUGAR de la linea (los tramos no se ven; ver
	Skins.apply) con los pies en el suelo.

	Lo usan el juego (LineClient, siguiendo a la punta de la linea) y la
	vista previa de la tienda (SkinShop). La vista previa es un
	ViewportFrame, y ahi Roblox no dibuja ni particulas ni cintas (Trail):
	con `viewport = true` las dos se imitan con piezas pequeñas que nacen,
	se mueven y se apagan, para que en la tienda se vea la estela de verdad.

	    local look = LineLook.new(parent, {
	        line = skin, trail = skin, head = skin,
	        figure = skin?,            -- un personaje 3D (LineSkins) en la punta
	        theme = theme, scale = 1, viewport = false,
	        runnerTemplate = Model?,   -- el avatar del jugador (ver LobbyService)
	        lineHeight = 2.8,          -- alto de la linea (a esta escala)
	    })
	    look:update(pos, dir, air)     -- pos: el centro de la punta
	    look:destroy()

	No guarda nada ni habla con el servidor: solo pinta.
]]

local Players = game:GetService("Players")
local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Skins = require(Modules:WaitForChild("Skins"))
local Scenery = require(Modules:WaitForChild("Scenery"))
-- Los personajes 3D (03/11/2026): se cargan la primera vez que hacen falta.
local LineSkins = nil
local function lineSkins()
	if not LineSkins then
		LineSkins = require(Modules:WaitForChild("LineSkins"))
	end
	return LineSkins
end

local LineLook = {}
LineLook.__index = LineLook

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local GOLD = rgb(255, 200, 70)

-- Una pieza suelta del adorno, sin fisica y sin sombra.
local function piece(model, size, cf, color, material, shape)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	if shape then
		p.Shape = shape
	end
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = model
	return p
end

--[[
	LOS ADORNOS. Cada uno se arma a escala 1 (la linea mide 2.8) alrededor
	de su pivote, y dice como se mueve:
	  spin   cuanto gira sobre si mismo (vueltas por segundo, en radianes)
	  float  si flota encima de la punta (si no, se lleva PUESTO: va pegado
	         a la cabeza y mira hacia donde va la linea)
	  flap   si aletea (las alas)
]]
local DECOS = {}

DECOS.cubo = { spin = 2.2, float = true, build = function(m, color)
	piece(m, Vector3.new(0.9, 0.9, 0.9), CFrame.Angles(math.rad(45), 0, math.rad(35)), color, Enum.Material.SmoothPlastic)
	piece(m, Vector3.new(1.05, 1.05, 1.05), CFrame.Angles(math.rad(45), 0, math.rad(35)), color, Enum.Material.ForceField)
end }

DECOS.gema = { spin = 2.2, float = true, build = function(m)
	piece(m, Vector3.new(0.8, 0.8, 0.8), CFrame.Angles(math.rad(45), 0, math.rad(45)), GOLD, Enum.Material.Neon)
	piece(m, Vector3.new(0.5, 1.3, 0.5), CFrame.Angles(0, math.rad(45), 0), rgb(255, 236, 160), Enum.Material.Neon).Transparency = 0.5
end }

DECOS.halo = { spin = 1.2, float = true, build = function(m)
	-- Un aro: doce cuentas de luz en circulo, plano.
	for k = 0, 11 do
		local a = k * math.pi / 6
		piece(m, Vector3.new(0.3, 0.18, 0.5), CFrame.new(math.cos(a) * 0.85, 0, math.sin(a) * 0.85) * CFrame.Angles(0, -a, 0),
			rgb(255, 245, 190), Enum.Material.Neon)
	end
end }

DECOS.corona = { spin = 0.8, float = true, build = function(m)
	piece(m, Vector3.new(1.2, 0.35, 1.2), CFrame.new(0, -0.2, 0), GOLD, Enum.Material.Foil)
	for k = 0, 4 do
		local a = k * math.pi * 2 / 5
		piece(m, Vector3.new(0.28, 0.5, 0.28), CFrame.new(math.cos(a) * 0.45, 0.17, math.sin(a) * 0.45) * CFrame.Angles(math.rad(45), a, 0), GOLD, Enum.Material.Foil)
		piece(m, Vector3.new(0.16, 0.16, 0.16), CFrame.new(math.cos(a) * 0.45, 0.48, math.sin(a) * 0.45), rgb(255, 80, 120), Enum.Material.Neon, Enum.PartType.Ball)
	end
end }

DECOS.nota = { spin = 0, sway = true, float = true, build = function(m)
	local pink = rgb(255, 90, 170)
	-- Una corchea: la cabeza ovalada, el palo y la banderita.
	piece(m, Vector3.new(0.7, 0.5, 0.45), CFrame.new(-0.2, -0.45, 0) * CFrame.Angles(0, 0, math.rad(-20)), pink, Enum.Material.Neon)
	piece(m, Vector3.new(0.14, 1.2, 0.14), CFrame.new(0.1, 0.15, 0), pink, Enum.Material.Neon)
	piece(m, Vector3.new(0.5, 0.14, 0.14), CFrame.new(0.32, 0.62, 0) * CFrame.Angles(0, 0, math.rad(-30)), pink, Enum.Material.Neon)
end }

DECOS.orbita = { spin = 4, float = true, build = function(m)
	piece(m, Vector3.new(0.35, 0.35, 0.35), CFrame.new(), rgb(255, 255, 255), Enum.Material.Neon, Enum.PartType.Ball)
	local colors = { rgb(90, 200, 255), rgb(255, 110, 180), rgb(255, 220, 90) }
	for k = 0, 2 do
		local a = k * math.pi * 2 / 3
		piece(m, Vector3.new(0.3, 0.3, 0.3), CFrame.new(math.cos(a) * 1.1, math.sin(a * 2) * 0.25, math.sin(a) * 1.1),
			colors[k + 1], Enum.Material.Neon, Enum.PartType.Ball)
	end
end }

DECOS.estrella = { spin = 1.6, float = true, build = function(m)
	-- Dos cuadrados planos, uno girado 45 grados: una estrella de ocho
	-- puntas que se ve de canto y de frente al girar.
	piece(m, Vector3.new(0.9, 0.9, 0.18), CFrame.new(), GOLD, Enum.Material.Neon)
	piece(m, Vector3.new(0.9, 0.9, 0.18), CFrame.Angles(0, 0, math.rad(45)), GOLD, Enum.Material.Neon)
	piece(m, Vector3.new(0.4, 0.4, 0.22), CFrame.Angles(0, 0, math.rad(45)), rgb(255, 250, 220), Enum.Material.Neon)
end }

DECOS.auriculares = { spin = 0, float = false, offset = 0, build = function(m)
	-- Puestos sobre la punta (que mide 2.8): diadema por arriba y dos
	-- cascos a los lados, mirando hacia donde va la linea.
	local band = rgb(40, 42, 56)
	local cup = rgb(255, 90, 140)
	for k = -3, 3 do
		local a = k * math.pi / 8
		piece(m, Vector3.new(0.35, 0.28, 0.5), CFrame.new(math.sin(a) * 1.65, 1.45 + math.cos(a) * 0.35, 0) * CFrame.Angles(0, 0, -a), band)
	end
	for _, side in ipairs({ -1, 1 }) do
		piece(m, Vector3.new(0.45, 1.1, 1.1), CFrame.new(side * 1.6, 0.4, 0) * CFrame.Angles(0, 0, math.rad(90)), cup, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
		piece(m, Vector3.new(0.12, 0.7, 0.7), CFrame.new(side * 1.85, 0.4, 0) * CFrame.Angles(0, 0, math.rad(90)), rgb(255, 255, 255), Enum.Material.Neon, Enum.PartType.Cylinder)
	end
end }

DECOS.gorro = { spin = 0.6, float = false, offset = 1.4, build = function(m)
	-- Un cono de fiesta a pisos (rayas) con una borla arriba.
	local colors = { rgb(255, 90, 140), rgb(255, 230, 90), rgb(90, 200, 255), rgb(255, 90, 140) }
	for k = 0, 3 do
		local d = 1.3 - k * 0.3
		piece(m, Vector3.new(0.38, d, d), CFrame.new(0, 0.19 + k * 0.38, 0) * CFrame.Angles(0, 0, math.rad(90)), colors[k + 1], Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
	end
	piece(m, Vector3.new(0.4, 0.4, 0.4), CFrame.new(0, 1.7, 0), rgb(255, 255, 255), Enum.Material.Neon, Enum.PartType.Ball)
end }

DECOS.alas = { spin = 0, float = false, offset = 0.4, flap = true, build = function(m)
	local white = rgb(250, 250, 255)
	for _, side in ipairs({ -1, 1 }) do
		local wing = Instance.new("Model")
		wing.Name = side < 0 and "LeftWing" or "RightWing"
		for k = 0, 2 do
			piece(wing, Vector3.new(1.6 - k * 0.35, 0.12, 0.55), CFrame.new(side * (1.5 + (1.6 - k * 0.35) / 2), -k * 0.32, 0.3 + k * 0.1), white, Enum.Material.SmoothPlastic)
		end
		wing.Parent = m
	end
end }

-- PREMIUM: una corona de oro con un aro de cristal y un diamante celeste
-- que gira encima.
DECOS.coronadiamante = { spin = 1, float = true, build = function(m)
	piece(m, Vector3.new(0.35, 1.3, 1.3), CFrame.new(0, -0.25, 0) * CFrame.Angles(0, 0, math.rad(90)), GOLD, Enum.Material.Foil, Enum.PartType.Cylinder)
	for k = 0, 5 do
		local a = k * math.pi * 2 / 6
		piece(m, Vector3.new(0.26, 0.55, 0.26), CFrame.new(math.cos(a) * 0.5, 0.15, math.sin(a) * 0.5) * CFrame.Angles(math.rad(45), a, 0), GOLD, Enum.Material.Foil)
		piece(m, Vector3.new(0.17, 0.17, 0.17), CFrame.new(math.cos(a) * 0.5, 0.48, math.sin(a) * 0.5), k % 2 == 0 and rgb(255, 120, 190) or rgb(120, 220, 255), Enum.Material.Neon, Enum.PartType.Ball)
	end
	piece(m, Vector3.new(0.6, 0.6, 0.6), CFrame.new(0, 0.85, 0) * CFrame.Angles(math.rad(45), 0, math.rad(45)), rgb(150, 230, 255), Enum.Material.Neon)
	piece(m, Vector3.new(0.75, 0.75, 0.75), CFrame.new(0, 0.85, 0) * CFrame.Angles(math.rad(45), 0, math.rad(45)), rgb(220, 245, 255), Enum.Material.ForceField)
end }

-- DEL LAGO: un pececito naranja que nada en el aire, meneando la cola.
DECOS.pez = { spin = 0, sway = true, float = true, build = function(m)
	local orange = rgb(255, 150, 70)
	piece(m, Vector3.new(1.1, 0.7, 0.45), CFrame.new(), orange, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	piece(m, Vector3.new(0.12, 0.6, 0.6), CFrame.new(-0.62, 0, 0) * CFrame.Angles(math.rad(45), 0, 0), rgb(255, 196, 90))
	piece(m, Vector3.new(0.4, 0.12, 0.3), CFrame.new(0.05, 0.38, 0) * CFrame.Angles(0, 0, math.rad(-15)), rgb(255, 196, 90))
	for _, side in ipairs({ -1, 1 }) do
		piece(m, Vector3.new(0.16, 0.16, 0.08), CFrame.new(0.32, 0.1, side * 0.22), rgb(255, 255, 255), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
		piece(m, Vector3.new(0.08, 0.08, 0.06), CFrame.new(0.36, 0.1, side * 0.26), rgb(30, 30, 40), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	end
	-- Dos burbujitas.
	piece(m, Vector3.new(0.18, 0.18, 0.18), CFrame.new(0.7, 0.45, 0), rgb(200, 240, 255), Enum.Material.ForceField, Enum.PartType.Ball)
	piece(m, Vector3.new(0.12, 0.12, 0.12), CFrame.new(0.85, 0.75, 0), rgb(200, 240, 255), Enum.Material.ForceField, Enum.PartType.Ball)
end }

-- Arma el adorno; devuelve el Model y su definicion (o nil).
local function buildDeco(parent, skin, color, scale)
	local def = skin and skin.deco and DECOS[skin.deco]
	if not def then
		return nil
	end
	local model = Instance.new("Model")
	model.Name = "HeadDeco"
	def.build(model, color or rgb(240, 82, 66))
	model.WorldPivot = CFrame.new()
	if scale ~= 1 then
		model:ScaleTo(scale)
	end
	model.Parent = parent
	return model, def
end
LineLook.DECOS = DECOS

----------------------------------------------------------------------
-- La estela de verdad (en el mundo)
----------------------------------------------------------------------

local function colorSequence(colors)
	if #colors == 1 then
		return ColorSequence.new(colors[1])
	end
	local keys = {}
	for i, c in ipairs(colors) do
		table.insert(keys, ColorSequenceKeypoint.new((i - 1) / (#colors - 1), c))
	end
	return ColorSequence.new(keys)
end

local function ribbonColors(ribbon)
	return ribbon.rainbow and Skins.RAINBOW or ribbon.colors or { rgb(255, 255, 255) }
end

local function buildEmitter(holder, fx, scale)
	local e = Instance.new("ParticleEmitter")
	e.Texture = Skins.TEXTURES[fx.texture] or Skins.TEXTURES.sparkle
	e.Rate = fx.rate
	e.Lifetime = NumberRange.new(fx.life[1], fx.life[2])
	e.Speed = NumberRange.new(fx.speed[1] * scale, fx.speed[2] * scale)
	e.Size = NumberSequence.new(fx.size[1] * scale, fx.size[2] * scale)
	e.SpreadAngle = Vector2.new(fx.spread, fx.spread)
	e.Acceleration = (fx.accel or Vector3.zero) * scale
	e.LightEmission = fx.light and 0.9 or 0.4
	e.Transparency = NumberSequence.new(fx.fade or 0.1, 1)
	e.Rotation = NumberRange.new(0, 360)
	e.RotSpeed = NumberRange.new(-90, 90)
	e.Color = fx.rainbow and colorSequence(Skins.RAINBOW) or ColorSequence.new(fx.color)
	e.Parent = holder
	return e
end

----------------------------------------------------------------------
-- La estela imitada (en un ViewportFrame no hay particulas ni cintas)
----------------------------------------------------------------------

-- Una direccion al azar dentro de un cono de `spread` grados hacia arriba.
local function randomDir(rng, spread)
	local v = Vector3.new(rng:NextNumber(-1, 1), rng:NextNumber(-1, 1), rng:NextNumber(-1, 1))
	if v.Magnitude < 1e-3 then
		v = Vector3.yAxis
	end
	v = v.Unit
	local k = math.clamp(spread / 180, 0, 1)
	return (Vector3.yAxis:Lerp(v, k)).Unit
end

----------------------------------------------------------------------
-- Tu avatar
----------------------------------------------------------------------

-- Animaciones de Roblox de correr y de saltar, por tipo de cuerpo.
local RUN = { R15 = "rbxassetid://507767714", R6 = "rbxassetid://180426354" }
local JUMP = { R15 = "rbxassetid://507765000", R6 = "rbxassetid://125750702" }

--[[
	Prepara una copia del avatar para correr: solo la raiz anclada (el
	esqueleto cuelga de ella y la animacion lo mueve; si se anclara todo,
	el cuerpo saldria descosido), sin choques ni estado de fisica. Devuelve
	el modelo, cuanto hay de la raiz a los pies y lo que mide.
]]
local function prepareRunner(template, parent, scale)
	local model = template:Clone()
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local root = model:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root then
		model:Destroy()
		return nil
	end
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.EvaluateStateMachine = false
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = d == root
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			d.Massless = d ~= root
		elseif d:IsA("Script") or d:IsA("LocalScript") then
			d:Destroy()
		end
	end
	-- De la raiz a los pies, a escala 1: del propio avatar, no de su caja
	-- (los accesorios la estiran: ver Scenery.rootHeight). La caja solo da
	-- lo que mide, para poner el adorno encima de la cabeza.
	local _, size = model:GetBoundingBox()
	local hip = Scenery.rootHeight(humanoid, root)
	local height = size.Y
	if scale ~= 1 then
		model:ScaleTo(scale)
	end
	model.Parent = parent
	local rig = humanoid.RigType == Enum.HumanoidRigType.R6 and "R6" or "R15"
	local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoid)
	local tracks = {}
	pcall(function()
		for name, ids in pairs({ run = RUN, jump = JUMP }) do
			local anim = Instance.new("Animation")
			anim.AnimationId = ids[rig]
			tracks[name] = animator:LoadAnimation(anim)
			tracks[name].Looped = name == "run"
		end
		tracks.run:Play(0)
	end)
	return { model = model, root = root, hip = hip * scale, height = height * scale, tracks = tracks }
end

-- El noob de bloques, por si no hay avatar: mueve brazos y piernas a mano.
local function prepareNoob(parent, scale)
	local model = Scenery.noob(parent)
	local scaleBy = scale * 0.8
	model:ScaleTo(scaleBy)
	local rest = {}
	for _, p in ipairs(model:GetChildren()) do
		if p:IsA("BasePart") then
			rest[p] = model.WorldPivot:ToObjectSpace(p.CFrame)
		end
	end
	return { model = model, noob = true, rest = rest, hip = 0, height = 5.2 * scaleBy, scale = scaleBy }
end

----------------------------------------------------------------------
-- El conjunto
----------------------------------------------------------------------

function LineLook.new(parent, opts)
	local self = setmetatable({}, LineLook)
	opts = opts or {}
	self.parent = parent
	self.scale = opts.scale or 1
	self.viewport = opts.viewport == true
	self.lineHeight = opts.lineHeight or 2.8 * self.scale
	self.folder = Instance.new("Folder")
	self.folder.Name = "LineLook"
	self.folder.Parent = parent
	self.clock = os.clock()
	self.rng = Random.new()

	local scale = self.scale
	local lineColor = Skins.lineColor(opts.line, opts.theme, 1)

	--[[
		EL PERSONAJE 3D (LineSkins): ES la linea, como "Tu avatar". Va en
		la punta con su propia estela plana y sus huellas, y los tramos de
		la linea no se ven (styleSegment los esconde; siguen existiendo
		para la camara y la logica). Con uno puesto no se arman ni la
		estela, ni el adorno, ni el avatar. Su escala es el ancho de la
		linea.
	]]
	local figure = opts.figure
	if figure and figure.figure then
		-- Más grande que la línea (opts.figureScale, Config.figureScale).
		self.figureWidth = scale * 2.8 * (opts.figureScale or 1)
		self.steady = Skins.FIGURE_STEADY and Skins.FIGURE_STEADY[figure.figure] == true
		local ok, inst = pcall(function()
			return lineSkins().create(figure.figure, {
				parent = self.folder, scale = self.figureWidth,
				decor = not self.viewport and opts.decor ~= false,
				estela = not self.viewport,
			})
		end)
		if ok then
			self.figure = inst
			self.figureId = figure.figure
			-- La huella: un cuadrado tenue en el suelo, del ancho de la LÍNEA,
			-- que dice dónde está el choque aunque el personaje sea grande.
			if not self.viewport and (opts.figureScale or 1) > 1.05 then
				local tint = Color3.new(1, 1, 1)
				pcall(function()
					tint = lineSkins().lineStyle(figure.figure).color
				end)
				local w = scale * 2.8
				local pad = Instance.new("Model")
				pad.Name = "Huella"
				for i, spec in ipairs({ { 0, w / 2, w, 0.16 }, { 0, -w / 2, w, 0.16 }, { w / 2, 0, 0.16, w }, { -w / 2, 0, 0.16, w } }) do
					local bar = piece(pad, Vector3.new(spec[3], 0.06, spec[4]), CFrame.new(spec[1], 0, spec[2]), tint, Enum.Material.Neon)
					bar.Name = "Bar" .. i
					bar.Transparency = 0.35
				end
				local fill = piece(pad, Vector3.new(w, 0.04, w), CFrame.new(), tint, Enum.Material.Neon)
				fill.Name = "Fill"
				fill.Transparency = 0.85
				pad.Parent = self.folder
				self.footprint = pad
				self.footprintParts = {}
				for _, p in ipairs(pad:GetChildren()) do
					self.footprintParts[p] = p.CFrame
				end
			end
			return self
		end
		warn("[LineLook] no se pudo armar el personaje " .. tostring(figure.figure) .. ": " .. tostring(inst))
	end

	-- La estela.
	local trail = opts.trail
	self.fx = trail and trail.fx and Skins.FX[trail.fx] or nil
	self.ribbon = trail and trail.ribbon or nil
	if not self.viewport then
		local holder = Instance.new("Part")
		holder.Name = "LineFx"
		holder.Anchored = true
		holder.CanCollide = false
		holder.CanQuery = false
		holder.CanTouch = false
		holder.Transparency = 1
		holder.Size = Vector3.new(0.4, 0.4, 0.4)
		holder.Parent = self.folder
		self.holder = holder
		if self.fx then
			buildEmitter(holder, self.fx, scale)
		end
		if self.ribbon then
			-- Una cinta plana sobre la linea, que se desvanece detras.
			local width = (self.ribbon.width or 1) * scale
			local top = self.lineHeight / 2 + 0.12 * scale
			local a0 = Instance.new("Attachment")
			a0.Position = Vector3.new(-width / 2, top, 0)
			a0.Parent = holder
			local a1 = Instance.new("Attachment")
			a1.Position = Vector3.new(width / 2, top, 0)
			a1.Parent = holder
			local t = Instance.new("Trail")
			t.Attachment0 = a0
			t.Attachment1 = a1
			t.Color = colorSequence(ribbonColors(self.ribbon))
			t.Transparency = NumberSequence.new(self.ribbon.transparency or 0.15, 1)
			t.Lifetime = self.ribbon.life or 0.4
			t.LightEmission = self.ribbon.light or 0.5
			t.MinLength = 0.05
			t.FaceCamera = false
			t.WidthScale = NumberSequence.new(1, 0.35)
			t.Parent = holder
		end
		-- La luz: la de la estela, o la de la linea si brilla.
		local light = (self.fx and self.fx.light) or (opts.line and opts.line.glow)
		if light then
			local l = Instance.new("PointLight")
			l.Color = light
			l.Range = 12 * scale
			l.Brightness = 1.4
			l.Parent = holder
		end
	else
		self.sparks = {}
		self.sparkClock = 0
		self.history = {}
		self.ribbonParts = {}
	end

	-- Tu avatar, en lugar de la linea.
	if opts.line and opts.line.avatar then
		local ok, runner = pcall(function()
			return opts.runnerTemplate and prepareRunner(opts.runnerTemplate, self.folder, scale) or nil
		end)
		self.runner = ok and runner or prepareNoob(self.folder, scale / 0.8)
	end

	-- El adorno de la cabeza.
	self.deco, self.decoDef = buildDeco(self.folder, opts.head, lineColor, scale)
	-- Las alas: cada pieza con su sitio de reposo respecto al adorno, para
	-- girarla sobre su bisagra cada frame.
	if self.deco and self.decoDef.flap then
		self.wings = {}
		for _, wing in ipairs(self.deco:GetChildren()) do
			if wing:IsA("Model") then
				local side = wing.Name == "LeftWing" and -1 or 1
				for _, p in ipairs(wing:GetChildren()) do
					table.insert(self.wings, { part = p, side = side, rest = p.CFrame })
				end
			end
		end
	end
	return self
end

-- Las chispas imitadas de la vista previa: nacen en la punta y se apagan.
function LineLook:stepSparks(pos, dt)
	local fx = self.fx
	local scale = self.scale
	if fx then
		self.sparkClock += dt * math.min(fx.rate, 45)
		while self.sparkClock >= 1 do
			self.sparkClock -= 1
			if #self.sparks < 60 then
				local p = Instance.new("Part")
				p.Anchored = true
				p.CanCollide = false
				p.CastShadow = false
				p.Shape = Enum.PartType.Ball
				p.Material = Enum.Material.Neon
				p.Color = fx.rainbow and Skins.RAINBOW[self.rng:NextInteger(1, #Skins.RAINBOW)] or fx.color
				p.Parent = self.folder
				local speed = self.rng:NextNumber(fx.speed[1], fx.speed[2]) * scale
				table.insert(self.sparks, {
					part = p, at = pos, vel = randomDir(self.rng, fx.spread) * speed,
					age = 0, life = self.rng:NextNumber(fx.life[1], fx.life[2]),
				})
			end
		end
	end
	for i = #self.sparks, 1, -1 do
		local s = self.sparks[i]
		s.age += dt
		local k = s.age / s.life
		if k >= 1 then
			s.part:Destroy()
			table.remove(self.sparks, i)
		else
			s.vel += (fx and fx.accel or Vector3.zero) * scale * dt
			s.at += s.vel * dt
			local size = math.max(((fx and fx.size[1] or 0.4) * (1 - k) + (fx and fx.size[2] or 0) * k) * scale * 0.6, 0.05)
			s.part.Size = Vector3.new(size, size, size)
			s.part.CFrame = CFrame.new(s.at)
			s.part.Transparency = math.clamp((fx and fx.fade or 0.1) + k * 0.9, 0, 1)
		end
	end
end

-- La cinta imitada: tramos planos entre las ultimas posiciones de la punta.
function LineLook:stepRibbon(pos, dir)
	local ribbon = self.ribbon
	if not ribbon then
		return
	end
	local now = os.clock()
	local life = ribbon.life or 0.4
	local top = pos + Vector3.new(0, self.lineHeight / 2 + 0.12 * self.scale, 0)
	table.insert(self.history, { at = top, t = now })
	while #self.history > 2 and now - self.history[1].t > life do
		table.remove(self.history, 1)
	end
	local colors = ribbonColors(ribbon)
	local width = (ribbon.width or 1) * self.scale
	local n = #self.history - 1
	for i = 1, math.max(n, #self.ribbonParts) do
		local part = self.ribbonParts[i]
		if i > n then
			if part then
				part.Transparency = 1
			end
		else
			if not part then
				part = Instance.new("Part")
				part.Anchored = true
				part.CanCollide = false
				part.CastShadow = false
				part.Material = Enum.Material.Neon
				part.Parent = self.folder
				self.ribbonParts[i] = part
			end
			local a, b = self.history[i], self.history[i + 1]
			local len = (b.at - a.at).Magnitude
			local age = math.clamp((now - a.t) / life, 0, 1)
			if len < 1e-3 then
				part.Transparency = 1
			else
				part.Size = Vector3.new(width * (1 - age * 0.65), 0.05, len + 0.02)
				part.CFrame = CFrame.lookAt((a.at + b.at) / 2, b.at)
				part.Color = colors[math.clamp(math.floor(age * #colors) + 1, 1, #colors)]
				part.Transparency = math.clamp((ribbon.transparency or 0.15) + age, 0, 1)
			end
		end
	end
end

--[[
	Cada frame: pos es el centro de la punta de la linea, dir hacia donde va
	y air si va volando (el avatar salta en vez de correr).
]]
function LineLook:update(pos, dir, air)
	local now = os.clock()
	local dt = math.clamp(now - (self.last or now), 0, 0.1)
	self.last = now
	dir = (dir and dir.Magnitude > 0.01) and Vector3.new(dir.X, 0, dir.Z).Unit or Vector3.new(1, 0, 0)
	local facing = CFrame.lookAt(pos, pos + dir)
	local scale = self.scale
	local top = pos + Vector3.new(0, self.lineHeight / 2, 0)

	-- El personaje 3D: apoyado en el suelo que pisa la linea (su centro a
	-- medio ancho propio por encima). Los "quietos" miran siempre igual.
	if self.figure then
		local width = self.figureWidth or scale * 2.8
		local floor = pos.Y - self.lineHeight / 2
		local center = Vector3.new(pos.X, floor + width / 2, pos.Z)
		local look = dir
		if self.steady then
			self.steadyDir = self.steadyDir or dir
			look = self.steadyDir
		end
		self.lastCF = CFrame.lookAt(center, center + look)
		self.figure:update(dt, self.lastCF, { direction = look, airborne = air == true, speed = self.showcaseSpeed })
		if self.footprint then
			local base = CFrame.lookAt(Vector3.new(pos.X, floor + 0.05, pos.Z), Vector3.new(pos.X, floor + 0.05, pos.Z) + dir)
			local parts = {}
			local cfs = {}
			for p, rel in pairs(self.footprintParts) do
				table.insert(parts, p)
				table.insert(cfs, base * rel)
			end
			if self.parent and self.parent:IsDescendantOf(workspace) then
				workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
			else
				for i, p in ipairs(parts) do
					p.CFrame = cfs[i]
				end
			end
		end
		return
	end

	if self.holder then
		self.holder.CFrame = facing
	elseif self.viewport then
		self:stepSparks(pos, dt)
		self:stepRibbon(pos, dir)
	end

	-- El avatar: en lugar de la linea, con los pies en el suelo que pisa
	-- la linea, mirando hacia donde va.
	local runner = self.runner
	if runner then
		top = pos - Vector3.new(0, self.lineHeight / 2, 0)
		if runner.noob then
			local t = now * 10
			local base = CFrame.lookAt(top, top + dir)
			runner.model:PivotTo(base)
			for part, rest in pairs(runner.rest) do
				local swing = 0
				if part.Name == "LeftLeg" or part.Name == "RightArm" then
					swing = math.sin(t) * 0.7
				elseif part.Name == "RightLeg" or part.Name == "LeftArm" then
					swing = -math.sin(t) * 0.7
				end
				if air then
					swing = part.Name:find("Arm") and math.rad(150) or math.rad(20)
				end
				local pivotY = (part.Name:find("Leg") and 2 or 4) * runner.scale
				part.CFrame = base * CFrame.new(rest.Position.X, pivotY, 0) * CFrame.Angles(swing, 0, 0)
					* CFrame.new(0, rest.Position.Y - pivotY, rest.Position.Z) * rest.Rotation
			end
		else
			runner.model:PivotTo(CFrame.lookAt(top + Vector3.new(0, runner.hip, 0), top + Vector3.new(0, runner.hip, 0) + dir))
			local tracks = runner.tracks
			if tracks.run and tracks.jump then
				if air and not runner.jumping then
					runner.jumping = true
					tracks.run:Stop(0.1)
					tracks.jump:Play(0.1)
				elseif not air and runner.jumping then
					runner.jumping = false
					tracks.jump:Stop(0.1)
					tracks.run:Play(0.1)
				end
			end
		end
	end

	-- El adorno.
	local deco, def = self.deco, self.decoDef
	if deco and def then
		local t = now - self.clock
		local above = runner and (runner.hip + runner.height * 0.55) or 0
		local cf
		if def.float or runner then
			local bob = math.sin(t * 3) * 0.15 * scale
			cf = CFrame.new(top + Vector3.new(0, above + 1.4 * scale + bob, 0))
			if def.sway then
				cf *= CFrame.Angles(0, 0, math.sin(t * 4) * 0.35)
			end
			cf *= CFrame.Angles(0, t * (def.spin or 0) + (def.spin == 0 and math.atan2(-dir.X, -dir.Z) or 0), 0)
		else
			-- Puesto en la cabeza: va pegado y mira hacia donde va.
			cf = CFrame.lookAt(pos + Vector3.new(0, (def.offset or 0) * scale, 0), pos + Vector3.new(0, (def.offset or 0) * scale, 0) + dir)
			if def.spin and def.spin > 0 then
				cf *= CFrame.Angles(0, t * def.spin, 0)
			end
		end
		deco:PivotTo(cf)
		if self.wings then
			local flap = math.sin(t * 8) * 0.5
			for _, w in ipairs(self.wings) do
				local hinge = CFrame.new(w.side * 1.4 * scale, 0, 0)
				w.part.CFrame = cf * hinge * CFrame.Angles(0, 0, w.side * flap) * hinge:Inverse() * w.rest
			end
		end
	end
end

--[[
	Con un personaje 3D no hay linea: el personaje ES la linea (03/11/2026,
	"la skin es la linea, como con la skin del personaje"). Los tramos y el
	cubo que vuela en los saltos existen pero no se ven; lo que queda
	detras es la estela plana del personaje y sus huellas.
]]
function LineLook:styleSegment(part)
	if self.figure then
		part.Transparency = 1
	end
end

-- Al chocar o caer: el personaje estalla. Al seguir (checkpoint): vuelve.
function LineLook:die()
	if self.figure then
		pcall(self.figure.die, self.figure)
		--[[
			El juego deja de mover la punta al morir, pero los pedazos del
			personaje tienen que seguir volando: aqui se siguen animando un
			rato por su cuenta (hasta que se rehaga la escena o pasen 3 s).
		]]
		if self.deathConn then
			self.deathConn:Disconnect()
		end
		local started = os.clock()
		local last = started
		local ok, conn = pcall(function()
			return game:GetService("RunService").Heartbeat:Connect(function()
			local now = os.clock()
			if not self.figure or now - started > 3 then
				if self.deathConn then
					self.deathConn:Disconnect()
					self.deathConn = nil
				end
				return
			end
			pcall(self.figure.update, self.figure, math.min(now - last, 0.1), self.lastCF or CFrame.new())
			last = now
			end)
		end)
		self.deathConn = ok and conn or nil
	end
end
function LineLook:revive()
	if self.deathConn then
		self.deathConn:Disconnect()
		self.deathConn = nil
	end
	if self.figure then
		pcall(self.figure.revive, self.figure)
	end
end

-- Al girar la linea (el personaje reacciona: se inclina, escupe fuego...).
function LineLook:turned(sign)
	if self.figure then
		pcall(self.figure.notifyTurn, self.figure, sign)
	end
end

function LineLook:destroy()
	if self.deathConn then
		self.deathConn:Disconnect()
		self.deathConn = nil
	end
	if self.figure then
		pcall(self.figure.destroy, self.figure)
		self.figure = nil
	end
	if self.folder then
		self.folder:Destroy()
		self.folder = nil
	end
	self.sparks = {}
end

--[[
	El avatar del jugador para correr. Lo arma el servidor al entrar (ver
	LobbyService) en DancingLine.Runners, con el UserId de nombre. Puede
	tardar un poco o no estar (Studio sin acceso a la API): entonces nil, y
	LineLook pone el noob de bloques.
]]
function LineLook.runnerTemplate(userId, wait)
	local folder = Modules:FindFirstChild("Runners") or (wait and Modules:WaitForChild("Runners", wait))
	if not folder then
		return nil
	end
	local name = tostring(userId or (Players.LocalPlayer and Players.LocalPlayer.UserId))
	return folder:FindFirstChild(name) or (wait and folder:WaitForChild(name, wait)) or nil
end

return LineLook
