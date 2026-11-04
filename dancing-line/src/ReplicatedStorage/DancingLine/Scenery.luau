--[[
	Scenery
	El vocabulario del decorado: bloques, arboles, farolas, matas, flores,
	cristales, mariposas y nubes. Lo usan el catalogo del editor (Catalog) y
	la plaza (Lobby), para que todo se arme con las mismas piezas.

	Antes tambien sembraba el paisaje de cada nivel alrededor del camino.
	Desde EL MODELO NUEVO no hay camino (ver el README): lo que rodea un
	nivel lo pone su autor, a mano, como todo lo demas. Nada se genera solo.
]]

local RunService = game:GetService("RunService")

local Scenery = {}

local function block(model, position, size, color, yaw, material)
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.Size = size
	part.Material = material or Enum.Material.SmoothPlastic
	part.Color = color
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.CFrame = CFrame.new(position) * CFrame.Angles(0, math.rad(yaw or 0), 0)
	part.Parent = model
	return part
end

local function tint(color, amount)
	return Color3.new(
		math.clamp(color.R + amount, 0, 1),
		math.clamp(color.G + amount, 0, 1),
		math.clamp(color.B + amount, 0, 1)
	)
end

----------------------------------------------------------------------
-- Lo que se siembra al lado de un pasillo, por tema
----------------------------------------------------------------------

local builders = {}

-- Arbol de bloques: tronco y dos copas giradas. La copa sale del verde del
-- SUELO oscurecido y no del color de la linea, para que el arbol sea parte
-- del lugar y la linea siga siendo lo unico de su color. Con fruta: cubitos
-- de color sobre la copa, como los arboles de la referencia.
local function tree(model, at, rng, theme, fruit)
	local height = rng:NextNumber(5, 8)
	local yaw = rng:NextNumber(0, 90)
	block(model, at + Vector3.new(0, height / 2, 0), Vector3.new(1.5, height, 1.5), Color3.fromRGB(122, 82, 52))

	local leaf = tint(theme.ground, rng:NextNumber(-0.22, -0.12))
	local crown
	if rng:NextNumber() < 0.45 then
		-- Copa redonda, como la del arbol frutal de la referencia.
		local size = rng:NextNumber(6.5, 9)
		crown = block(model, at + Vector3.new(0, height + size * 0.38, 0), Vector3.new(size, size, size), leaf)
		crown.Shape = Enum.PartType.Ball
	else
		crown = block(model, at + Vector3.new(0, height + 2, 0), Vector3.new(8, 4, 8), leaf, yaw)
		block(model, at + Vector3.new(0, height + 4.8, 0), Vector3.new(5.2, 3.2, 5.2), tint(leaf, 0.06), yaw + 25)
	end

	if fruit then
		local radius = crown.Size.X / 2
		for _ = 1, rng:NextInteger(4, 7) do
			local angle = rng:NextNumber(0, math.pi * 2)
			local lift = rng:NextNumber(-0.2, 0.5)
			local offset = Vector3.new(math.cos(angle) * radius * 0.92, lift * radius, math.sin(angle) * radius * 0.92)
			block(model, crown.CFrame.Position + offset, Vector3.new(1.1, 1.1, 1.1), fruit, rng:NextNumber(0, 90))
		end
	end
end

-- Farola de parque: poste delgado y un globo pequeno, mate. La luz de
-- verdad la pone el ambiente; un neon grande aqui se veia de feria.
local function lamp(model, at)
	block(model, at + Vector3.new(0, 6, 0), Vector3.new(0.7, 12, 0.7), Color3.fromRGB(60, 64, 80))
	local globe = block(model, at + Vector3.new(0, 12.6, 0), Vector3.new(1.6, 1.6, 1.6), Color3.fromRGB(250, 236, 190))
	globe.Shape = Enum.PartType.Ball
end

-- Banca: dos tablas y patas, como las de las capturas. Mira hacia -Z
-- local: el respaldo queda detras segun el yaw.
local function bench(model, at, yaw)
	local base = CFrame.new(at) * CFrame.Angles(0, math.rad(yaw), 0)
	local wood = Color3.fromRGB(196, 142, 90)
	block(model, at, Vector3.new(5, 0.5, 1.6), wood).CFrame = base * CFrame.new(0, 1.6, 0)
	block(model, at, Vector3.new(5, 1.4, 0.4), wood).CFrame = base * CFrame.new(0, 2.6, -0.7)
	block(model, at, Vector3.new(4.2, 1.4, 1.2), Color3.fromRGB(88, 92, 108)).CFrame = base * CFrame.new(0, 0.7, 0)
end

-- Mata baja del color del suelo oscurecido.
local function bush(model, at, rng, theme)
	local w = rng:NextNumber(2.4, 4.2)
	block(model, at + Vector3.new(0, w * 0.32, 0), Vector3.new(w, w * 0.64, w * 0.9), tint(theme.ground, -0.14), rng:NextNumber(0, 90))
end

local PETALS = {
	Color3.fromRGB(96, 214, 255),
	Color3.fromRGB(255, 222, 96),
	Color3.fromRGB(255, 132, 168),
	Color3.fromRGB(250, 250, 255),
}

-- Un manojo de dos a cuatro flores de un color, con su tallo.
local function flowers(model, at, rng, theme)
	local color = PETALS[rng:NextInteger(1, #PETALS)]
	for _ = 1, rng:NextInteger(2, 4) do
		local off = Vector3.new(rng:NextNumber(-1.6, 1.6), 0, rng:NextNumber(-1.6, 1.6))
		block(model, at + off + Vector3.new(0, 0.45, 0), Vector3.new(0.14, 0.9, 0.14), tint(theme.ground, -0.18)).CastShadow = false
		local bloom = block(model, at + off + Vector3.new(0, 0.98, 0), Vector3.new(0.62, 0.22, 0.62), color, rng:NextNumber(0, 90))
		bloom.CastShadow = false
	end
end

-- Arboles angulares y farolas, como un parque.
function builders.bosque(model, at, rng, theme)
	local roll = rng:NextNumber()
	if roll < 0.22 then
		lamp(model, at)
	elseif roll < 0.34 then
		bench(model, at, rng:NextNumber(0, 180))
	else
		tree(model, at, rng, theme, nil)
	end
end

-- Cristales que brillan y piedras: una cueva.
function builders.cueva(model, at, rng, theme)
	if rng:NextNumber() < 0.45 then
		local height = rng:NextNumber(5, 11)
		block(model, at + Vector3.new(0, height / 2, 0), Vector3.new(2.4, height, 2.4),
			theme.corner, rng:NextNumber(0, 90), Enum.Material.Neon)
		return
	end

	local size = rng:NextNumber(5, 11)
	block(model, at + Vector3.new(0, size * 0.35, 0), Vector3.new(size, size * 0.8, size),
		tint(theme.ground, rng:NextNumber(-0.05, 0.08)), rng:NextNumber(0, 90))
end

-- Pilares y matas: un desierto abierto.
function builders.desierto(model, at, rng, theme)
	if rng:NextNumber() < 0.35 then
		local height = rng:NextNumber(12, 22)
		block(model, at + Vector3.new(0, height / 2, 0), Vector3.new(4, height, 4),
			tint(theme.ground, -0.12), rng:NextNumber(0, 45))
		return
	end

	local height = rng:NextNumber(4, 8)
	block(model, at + Vector3.new(0, height / 2, 0), Vector3.new(3, height, 3),
		theme.corner, rng:NextNumber(0, 90))
end

-- Nieve: abetos de tres pisos con la punta nevada, y bolas de nieve.
function builders.nieve(model, at, rng, _theme)
	if rng:NextNumber() < 0.3 then
		local d = rng:NextNumber(2, 4)
		local ball = block(model, at + Vector3.new(0, d / 2, 0), Vector3.new(d, d, d), Color3.fromRGB(246, 249, 255))
		ball.Shape = Enum.PartType.Ball
		return
	end
	local h = rng:NextNumber(8, 14)
	block(model, at + Vector3.new(0, 1, 0), Vector3.new(1, 2, 1), Color3.fromRGB(110, 82, 64))
	for k = 0, 2 do
		local w = (3 - k) * 2.2
		block(model, at + Vector3.new(0, 2 + k * h / 4, 0), Vector3.new(w, h / 4, w), Color3.fromRGB(62, 122, 100), rng:NextNumber(0, 90))
		block(model, at + Vector3.new(0, 2 + k * h / 4 + h / 8, 0), Vector3.new(w * 0.8, 0.5, w * 0.8), Color3.fromRGB(246, 249, 255), rng:NextNumber(0, 90))
	end
end

-- Tutorial: cubos de colores apilados y pizarras con flechas, como una
-- sala de practica.
local TUTORIAL_COLORS = {
	Color3.fromRGB(255, 154, 176), Color3.fromRGB(159, 216, 255), Color3.fromRGB(199, 166, 255),
	Color3.fromRGB(255, 212, 122), Color3.fromRGB(124, 207, 188),
}
function builders.tutorial(model, at, rng, _theme)
	local color = TUTORIAL_COLORS[rng:NextInteger(1, #TUTORIAL_COLORS)]
	if rng:NextNumber() < 0.3 then
		-- Una pizarra: tablero blanco con una flecha de color.
		local yaw = rng:NextNumber(0, 360)
		local base = CFrame.new(at) * CFrame.Angles(0, math.rad(yaw), 0)
		local board = block(model, at, Vector3.new(6, 4, 0.4), Color3.fromRGB(250, 250, 255))
		board.CFrame = base * CFrame.new(0, 4.2, 0)
		local stick = block(model, at, Vector3.new(0.5, 2.4, 0.5), Color3.fromRGB(148, 156, 214))
		stick.CFrame = base * CFrame.new(0, 1.2, 0)
		local shaft = block(model, at, Vector3.new(2.6, 0.7, 0.2), color)
		shaft.CFrame = base * CFrame.new(-0.5, 4.2, -0.25)
		local tip = block(model, at, Vector3.new(1.3, 1.3, 0.2), color)
		tip.CFrame = base * CFrame.new(0.9, 4.2, -0.25) * CFrame.Angles(0, 0, math.rad(45))
		return
	end
	local size = rng:NextNumber(2.5, 4.5)
	block(model, at + Vector3.new(0, size / 2, 0), Vector3.new(size, size, size), color, rng:NextNumber(0, 90))
	if rng:NextNumber() < 0.5 then
		local s2 = size * 0.6
		block(model, at + Vector3.new(0, size + s2 / 2, 0), Vector3.new(s2, s2, s2),
			TUTORIAL_COLORS[rng:NextInteger(1, #TUTORIAL_COLORS)], rng:NextNumber(0, 90))
	end
end

-- Tema por defecto: cristales neon sobre suelo oscuro.
function builders.cristales(model, at, rng, theme)
	local height = rng:NextNumber(4, 12)
	local color = rng:NextNumber() < 0.5 and theme.corner or theme.trail
	block(model, at + Vector3.new(0, height / 2, 0), Vector3.new(2.2, height, 2.2),
		color, rng:NextNumber(0, 90), Enum.Material.Neon)
end

----------------------------------------------------------------------
-- Vida: cosas que se mueven
----------------------------------------------------------------------

--[[
	Lo animado se registra en una lista por escena y un solo Heartbeat las
	mueve todas; se desconecta solo cuando la escena se destruye. El tiempo
	es el reloj de pared y no el de la cancion: el paisaje vive aunque la
	partida no haya empezado, y no tiene por que ir al ritmo.
]]
local function animate(model, items)
	if #items == 0 then
		return
	end

	-- Fuera de Roblox (las pruebas con Lune) no hay Heartbeat: cada cosa se
	-- mueve una vez, para que las pruebas pasen tambien por su codigo.
	local ok, heartbeat = pcall(function()
		return RunService.Heartbeat
	end)
	if not ok or not heartbeat then
		for _, item in ipairs(items) do
			item.update(1)
		end
		return
	end
	local connection
	connection = heartbeat:Connect(function()
		local now = os.clock()
		for _, item in ipairs(items) do
			item.update(now)
		end
	end)
	model.Destroying:Connect(function()
		connection:Disconnect()
	end)
end

-- Mariposa: un cuerpo y dos alas que baten, volando en un circulo bajo
-- con un vaiven de altura. Es el detalle que mas vida da por menos partes.
local function butterfly(model, items, base, rng, color)
	local body = block(model, base, Vector3.new(0.22, 0.22, 0.9), Color3.fromRGB(60, 44, 40))
	body.CastShadow = false
	local wings = {}
	for k = 1, 2 do
		local wing = block(model, base, Vector3.new(1.1, 0.05, 0.85), color)
		wing.CastShadow = false
		wings[k] = wing
	end

	local radius = rng:NextNumber(3, 7)
	local speed = rng:NextNumber(0.5, 0.9) * (rng:NextNumber() < 0.5 and -1 or 1)
	local phase = rng:NextNumber(0, math.pi * 2)
	local flapRate = rng:NextNumber(11, 15)

	table.insert(items, {
		update = function(now)
			local a = now * speed + phase
			local pos = base + Vector3.new(math.cos(a) * radius, 1.2 + math.sin(a * 2.3) * 1.1, math.sin(a) * radius)
			local ahead = base + Vector3.new(math.cos(a + 0.05 * math.sign(speed)) * radius, pos.Y - base.Y, math.sin(a + 0.05 * math.sign(speed)) * radius)
			local cf = CFrame.lookAt(pos, ahead)
			body.CFrame = cf
			local flap = math.sin(now * flapRate) * 1.05
			for k = 1, 2 do
				local side = (k == 1) and -1 or 1
				wings[k].CFrame = cf * CFrame.Angles(0, 0, side * flap) * CFrame.new(side * 0.62, 0, 0)
			end
		end,
	})
end

-- Nube: tres bloques blancos que derivan despacio y vuelven por el otro lado.
local function cloud(model, items, rng, minX, maxX, z, y)
	local group = Instance.new("Model")
	group.Name = "Cloud"
	group.Parent = model
	local white = Color3.fromRGB(226, 234, 240)
	local w = rng:NextNumber(10, 18)
	local origin = Vector3.new(rng:NextNumber(minX, maxX), y, z)
	-- Neon apenas: vistas desde abajo, las nubes mate salen grises. Un
	-- blanco que emite un poco se lee como nube de dibujo animado.
	block(group, origin, Vector3.new(w, 3.6, w * 0.55), white, 0, Enum.Material.Neon).CastShadow = false
	block(group, origin + Vector3.new(w * 0.28, 1.8, 0.4), Vector3.new(w * 0.5, 3.4, w * 0.42), white, 0, Enum.Material.Neon).CastShadow = false
	block(group, origin + Vector3.new(-w * 0.25, 1.3, -0.3), Vector3.new(w * 0.42, 3, w * 0.38), white, 0, Enum.Material.Neon).CastShadow = false

	local drift = rng:NextNumber(1.2, 2.4)
	local start = os.clock()
	local span = maxX - minX
	table.insert(items, {
		update = function(now)
			local x = minX + ((origin.X - minX) + (now - start) * drift) % span
			group:PivotTo(CFrame.new(x, y, z))
		end,
	})
end

--[[
	Un NOOB clasico de Roblox hecho de bloques (cabeza y brazos amarillos,
	torso azul, piernas verdes), de pie, con el pivote a ras del suelo entre
	los pies y mirando a -Z. Es el respaldo cuando no se puede cargar un
	avatar de verdad (en Studio sin acceso a la API, por ejemplo): el
	tendero de la tienda y "tu avatar corriendo" lo usan.

	Las partes van ancladas y con nombre (Head, Torso, LeftArm, RightArm,
	LeftLeg, RightLeg) para que quien lo use pueda moverlas a mano.
]]
local NOOB_YELLOW = Color3.fromRGB(245, 205, 48)
local NOOB_BLUE = Color3.fromRGB(13, 105, 172)
local NOOB_GREEN = Color3.fromRGB(161, 196, 140)
local function noob(parent)
	local model = Instance.new("Model")
	model.Name = "Noob"
	local function piece(name, size, at, color)
		local p = block(model, at, size, color)
		p.Name = name
		p.CanCollide = false
		return p
	end
	piece("LeftLeg", Vector3.new(1, 2, 1), Vector3.new(-0.5, 1, 0), NOOB_GREEN)
	piece("RightLeg", Vector3.new(1, 2, 1), Vector3.new(0.5, 1, 0), NOOB_GREEN)
	piece("Torso", Vector3.new(2, 2, 1), Vector3.new(0, 3, 0), NOOB_BLUE)
	piece("LeftArm", Vector3.new(1, 2, 1), Vector3.new(-1.5, 3, 0), NOOB_YELLOW)
	piece("RightArm", Vector3.new(1, 2, 1), Vector3.new(1.5, 3, 0), NOOB_YELLOW)
	local head = piece("Head", Vector3.new(1.2, 1.2, 1.2), Vector3.new(0, 4.6, 0), NOOB_YELLOW)
	-- La cara: dos ojos y una sonrisa, en una calcomania de texto.
	local face = Instance.new("SurfaceGui")
	face.Face = Enum.NormalId.Front
	face.CanvasSize = Vector2.new(100, 100)
	face.Parent = head
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Text = "• ‿ •"
	label.TextScaled = true
	label.Font = Enum.Font.GothamBlack
	label.TextColor3 = Color3.fromRGB(30, 30, 30)
	label.Parent = face
	model.WorldPivot = CFrame.new()
	model.Parent = parent
	return model
end

--[[
	A que altura va la raiz (HumanoidRootPart) de un avatar sobre el suelo que
	pisa. Se saca del propio Humanoid y NO de la caja que ocupa el modelo: los
	accesorios (alas, colas, faldas largas) estiran la caja, y los munecos
	flotaban o se hundian (lo vio el dueno, 05/10/2026). En R15 la raiz va a
	HipHeight del suelo mas media raiz; en R6 HipHeight es 0 y las piernas
	miden 2.
]]
local function rootHeight(humanoid, root)
	local half = root.Size.Y / 2
	if humanoid.RigType == Enum.HumanoidRigType.R6 then
		return half + 2
	end
	return humanoid.HipHeight + half
end

Scenery.block = block
Scenery.rootHeight = rootHeight
Scenery.tint = tint
Scenery.tree = tree
Scenery.lamp = lamp
Scenery.bench = bench
Scenery.bush = bush
Scenery.flowers = flowers
Scenery.butterfly = butterfly
Scenery.cloud = cloud
Scenery.animate = animate
Scenery.noob = noob

-- Un objeto del paisaje de un tema en un punto dado.
function Scenery.prop(model, at, rng, theme)
	local build = builders[theme.props] or builders.cristales
	build(model, at, rng, theme)
end

return Scenery
