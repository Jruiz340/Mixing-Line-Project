--[[
	Scenery
	El lugar donde pasa el nivel: el suelo y las cosas que lo acompanan.

	Se deriva de los MISMOS datos que juzgan la partida (World): en un
	pasillo, un suelo infinito bajo el camino con cosas sembradas a los
	lados; en un campo, la meseta exacta que se puede pisar, los arboles con
	los que de verdad se choca, y encima todo lo que le da vida y no se
	toca: flores, matas, mariposas, nubes.

	La siembra es aleatoria pero con semilla fija: si cambiara en cada intento,
	el nivel se sentiria otro cada vez que reinicias, y peor, moveria las
	referencias visuales que uno usa para anticipar los giros.
]]

local RunService = game:GetService("RunService")

local Config = require(script.Parent.Config)
local World = require(script.Parent.World)

local Scenery = {}

-- Pasillo: la superficie del suelo queda debajo del borde del camino, para
-- que el camino se lea como una cinta apoyada encima y no como parte del piso.
local GROUND_TOP = -1.4
local GROUND_THICKNESS = 6

-- Campo: la meseta es el suelo que se pisa, con la linea encima. Es gruesa
-- para que el borde se lea como un acantilado y la caida asuste.
local FIELD_TOP = 0
local FIELD_THICKNESS = 9

-- A que distancia del centro del camino se siembra en un pasillo. El minimo
-- deja pasillo libre: un arbol encima del camino tapa el giro que viene.
local NEAR = 12
local FAR = 34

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

	local connection
	connection = RunService.Heartbeat:Connect(function()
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

----------------------------------------------------------------------
-- Suelo
----------------------------------------------------------------------

local function bounds(corners)
	local minX, maxX, minZ, maxZ = 0, 0, 0, 0
	for _, corner in ipairs(corners) do
		minX = math.min(minX, corner.X)
		maxX = math.max(maxX, corner.X)
		minZ = math.min(minZ, corner.Z)
		maxZ = math.max(maxZ, corner.Z)
	end
	return minX, maxX, minZ, maxZ
end

-- Pasillo: un suelo que se extiende hasta perderse (o una losa recortada,
-- en el diorama del menu).
local function corridorGround(model, corners, theme, margin, thickness)
	local minX, maxX, minZ, maxZ = bounds(corners)
	local ground = Instance.new("Part")
	ground.Name = "Ground"
	ground.Anchored = true
	ground.CanCollide = false
	ground.Material = Enum.Material.SmoothPlastic
	ground.Color = theme.ground
	ground.TopSurface = Enum.SurfaceType.Smooth
	ground.Size = Vector3.new((maxX - minX) + margin * 2, thickness, (maxZ - minZ) + margin * 2)
	ground.Position = Vector3.new((minX + maxX) / 2, GROUND_TOP - thickness / 2, (minZ + maxZ) / 2)
	ground.Parent = model
end

--[[
	Campo: la meseta es la union exacta de los rectangulos pisables de World.
	Se dibuja por filas de celdas, uniendo filas iguales en una sola losa,
	para que ninguna losa se solape con otra (dos caras iguales a la misma
	altura parpadean) y para que lo que se ve sea exactamente lo que se pisa.
]]
local function plateau(model, rects, theme)
	local cell = World.CELL
	local minX, maxX, minZ, maxZ = math.huge, -math.huge, math.huge, -math.huge
	for _, r in ipairs(rects) do
		minX, maxX = math.min(minX, r.x0), math.max(maxX, r.x1)
		minZ, maxZ = math.min(minZ, r.z0), math.max(maxZ, r.z1)
	end

	local function runsFor(z)
		local spans = {}
		for _, r in ipairs(rects) do
			if z >= r.z0 and z + cell <= r.z1 then
				table.insert(spans, { r.x0, r.x1 })
			end
		end
		table.sort(spans, function(a, b)
			return a[1] < b[1]
		end)
		local runs = {}
		for _, span in ipairs(spans) do
			local last = runs[#runs]
			if last and span[1] <= last[2] then
				last[2] = math.max(last[2], span[2])
			else
				table.insert(runs, { span[1], span[2] })
			end
		end
		return runs
	end

	local function signature(runs)
		local parts = {}
		for i, run in ipairs(runs) do
			parts[i] = run[1] .. ":" .. run[2]
		end
		return table.concat(parts, ",")
	end

	local function flush(runs, zStart, zEnd)
		for _, run in ipairs(runs) do
			local slab = Instance.new("Part")
			slab.Name = "Field"
			slab.Anchored = true
			slab.CanCollide = false
			slab.Material = Enum.Material.SmoothPlastic
			slab.Color = theme.ground
			slab.TopSurface = Enum.SurfaceType.Smooth
			slab.BottomSurface = Enum.SurfaceType.Smooth
			slab.Size = Vector3.new(run[2] - run[1], FIELD_THICKNESS, zEnd - zStart)
			slab.Position = Vector3.new((run[1] + run[2]) / 2, FIELD_TOP - FIELD_THICKNESS / 2, (zStart + zEnd) / 2)
			slab.Parent = model
		end
	end

	local current, currentSig, stripStart = nil, nil, minZ
	for z = minZ, maxZ - cell, cell do
		local runs = runsFor(z)
		local sig = signature(runs)
		if sig ~= currentSig then
			if current and #current > 0 then
				flush(current, stripStart, z)
			end
			current, currentSig, stripStart = runs, sig, z
		end
	end
	if current and #current > 0 then
		flush(current, stripStart, maxZ)
	end
end

----------------------------------------------------------------------

-- Donde esta la linea en el instante t, andando por las esquinas.
local function positionAt(corners, times, t)
	local previousPos, previousTime = Vector3.new(0, 0, 0), 0
	for i, corner in ipairs(corners) do
		if t <= times[i] then
			local span = times[i] - previousTime
			local alpha = span > 0 and (t - previousTime) / span or 0
			return previousPos:Lerp(corner, alpha), i
		end
		previousPos, previousTime = corner, times[i]
	end
	return corners[#corners], #corners
end

--[[
	El progreso escrito en el suelo cada 10%, como en el original: un letrero
	plano al lado del camino, del color de la linea. No es interfaz, es parte
	del lugar; por eso vive aqui y no en el HUD.
]]
local function paintProgress(model, corners, times, theme, surface)
	local total = times[#times]
	if not total or total <= 0 then
		return
	end

	for percent = 10, 90, 10 do
		local at, segment = positionAt(corners, times, total * percent / 100)
		local sideways = (segment % 2 == 1) and Vector3.new(0, 0, 1) or Vector3.new(1, 0, 0)
		local side = (segment % 2 == 0) and -1 or 1
		local position = Vector3.new(at.X, surface + 0.08, at.Z) + sideways * (side * 9)

		local sign = Instance.new("Part")
		sign.Name = string.format("Progress%02d", percent)
		sign.Anchored = true
		sign.CanCollide = false
		sign.CastShadow = false
		sign.Transparency = 1
		sign.Size = Vector3.new(9, 0.1, 5)
		-- Girado para que se lea al pasar, con la camara mirando la diagonal.
		sign.CFrame = CFrame.new(position) * CFrame.Angles(0, math.rad(-45), 0)
		sign.Parent = model

		local face = Instance.new("SurfaceGui")
		face.Face = Enum.NormalId.Top
		face.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		face.PixelsPerStud = 40
		face.Parent = sign

		local text = Instance.new("TextLabel")
		text.BackgroundTransparency = 1
		text.Size = UDim2.new(1, 0, 1, 0)
		text.Font = Enum.Font.FredokaOne
		text.TextScaled = true
		text.TextColor3 = theme.trail
		text.TextTransparency = 0.15
		text.Text = percent .. "%"
		text.Parent = face
	end
end

----------------------------------------------------------------------
-- Campo: lo que crece sobre la meseta
----------------------------------------------------------------------

-- Un punto al azar sobre la meseta, a mas de `clear` studs de la ruta y
-- fuera de los arboles. nil si no encontro sitio en pocos intentos.
local function spotOnField(rng, world, clear)
	for _ = 1, 8 do
		local r = world.rects[rng:NextInteger(1, #world.rects)]
		local x, z = rng:NextNumber(r.x0 + 1, r.x1 - 1), rng:NextNumber(r.z0 + 1, r.z1 - 1)
		if World.distanceToRoute(world.route or world.corners, x, z) > clear
			and not World.blocked(world.obstacles, x, z, 3) then
			return Vector3.new(x, FIELD_TOP, z)
		end
	end
	return nil
end

local fieldBuilders = {}

-- Un prado: arboles frutales (los obstaculos), matas, flores de colores,
-- mariposas y nubes. Naturaleza por todos lados, no en fila a un costado.
function fieldBuilders.bosque(model, items, world, rng, theme, area)
	local fruit = Color3.fromRGB(232, 76, 70)
	for _, o in ipairs(world.obstacles) do
		tree(model, Vector3.new(o.x, FIELD_TOP, o.z), rng, theme, fruit)
	end

	for _ = 1, math.floor(area / 520) do
		local at = spotOnField(rng, world, Config.pathWidth * 0.9)
		if at then
			bush(model, at, rng, theme)
		end
	end

	for _ = 1, math.floor(area / 160) do
		local at = spotOnField(rng, world, Config.pathWidth * 0.75)
		if at then
			flowers(model, at, rng, theme)
		end
	end

	local gold = theme.corner
	for _ = 1, math.clamp(math.floor(area / 900), 4, 16) do
		local at = spotOnField(rng, world, 0)
		if at then
			butterfly(model, items, at + Vector3.new(0, rng:NextNumber(3, 6), 0), rng, gold)
		end
	end
end

-- Cualquier otro tema: los obstaculos son lo que ese tema siembra al lado
-- del pasillo, y la meseta queda limpia.
local function genericField(model, items, world, rng, theme)
	local build = builders[theme.props] or builders.cristales
	for _, o in ipairs(world.obstacles) do
		build(model, Vector3.new(o.x, FIELD_TOP, o.z), rng, theme)
	end
end

----------------------------------------------------------------------

--[[
	level  : el nivel (para saber si es pasillo o campo)
	world  : World.of(level, ...) con esquinas, rectangulos y obstaculos
	times  : instantes de las esquinas, para pintar el progreso (opcional)
	options: margin y thickness del suelo de pasillo (el diorama recorta)
]]
function Scenery.build(parent, level, world, theme, times, options)
	options = options or {}

	local model = Instance.new("Model")
	model.Name = "Scenery"

	local rng = Random.new(World.seed(times or {}))
	local items = {}
	local corners = world.corners

	--[[
		MAPA LIBRE: aqui el paisaje no pone nada. El suelo, el decorado y los
		limites los pone quien construye el nivel, pieza a pieza. Si Scenery
		siguiera pintando la losa del pasillo, se veria un suelo por el que
		no se puede andar (World.walkable no lo cuenta), que es la peor
		mentira que puede contar un nivel.
	]]
	if World.isFreeform(level) then
		model.Parent = parent
		return model
	end

	if World.isField(level) then
		plateau(model, world.rects, theme)

		local area = 0
		for _, r in ipairs(world.rects) do
			area += (r.x1 - r.x0) * (r.z1 - r.z0)
		end
		-- Los rectangulos se solapan mucho; el area real es bastante menor.
		area *= 0.45

		local build = fieldBuilders[theme.props] or genericField
		build(model, items, world, rng, theme, area)

		if not options.noSky then
			local minX, maxX, minZ, maxZ = bounds(corners)
			for _ = 1, math.clamp(math.floor(area / 4000), 3, 9) do
				cloud(model, items, rng, minX - 80, maxX + 80, rng:NextNumber(minZ - 60, maxZ + 60), rng:NextNumber(34, 52))
			end
		end

		if times then
			paintProgress(model, corners, times, theme, FIELD_TOP)
		end
	else
		corridorGround(model, corners, theme, options.margin or 260, options.thickness or GROUND_THICKNESS)

		local build = builders[theme.props] or builders.cristales
		local margin = options.margin or 260
		for i, corner in ipairs(corners) do
			-- El camino alterna +X y +Z, asi que lo perpendicular alterna igual.
			local sideways = (i % 2 == 1) and Vector3.new(0, 0, 1) or Vector3.new(1, 0, 0)
			local side = (i % 2 == 0) and 1 or -1
			-- En la losa recortada los objetos no pueden quedar en el aire.
			local distance = rng:NextNumber(NEAR, math.min(FAR, margin - 6))

			local at = Vector3.new(corner.X, GROUND_TOP, corner.Z)
				+ sideways * (distance * side)
				-- Un poco de corrimiento a lo largo para que no queden en fila.
				+ (sideways == Vector3.new(0, 0, 1) and Vector3.new(1, 0, 0) or Vector3.new(0, 0, 1))
					* rng:NextNumber(-14, 14)

			build(model, at, rng, theme)
		end

		if times then
			paintProgress(model, corners, times, theme, GROUND_TOP)
		end
	end

	model.Parent = parent
	animate(model, items)
	return model
end

----------------------------------------------------------------------
-- Piezas sueltas, para que el lobby se arme con el mismo vocabulario
-- que los niveles: los mismos arboles, cristales, mariposas y nubes.
----------------------------------------------------------------------

Scenery.block = block
Scenery.tint = tint
Scenery.tree = tree
Scenery.lamp = lamp
Scenery.bench = bench
Scenery.bush = bush
Scenery.flowers = flowers
Scenery.butterfly = butterfly
Scenery.cloud = cloud
Scenery.animate = animate

-- Un objeto del paisaje de un tema en un punto dado.
function Scenery.prop(model, at, rng, theme)
	local build = builders[theme.props] or builders.cristales
	build(model, at, rng, theme)
end

return Scenery
