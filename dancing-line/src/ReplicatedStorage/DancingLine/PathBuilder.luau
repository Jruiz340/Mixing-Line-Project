--[[
	PathBuilder
	Construye la geometria del camino a partir de los tiempos del chart.
	Como usa exactamente los mismos datos que el jugador tiene que seguir,
	el camino y el ritmo no se pueden desalinear: son la misma fuente.

	En un nivel de pasillo el camino ES el terreno: una cinta clara con borde
	oscuro flotando sobre el suelo. En un nivel de campo (ver World) el
	terreno es la meseta que arma Scenery, y el camino es solo una franja
	pintada encima: la ruta sugerida, como el surco claro del original.
]]

local Config = require(script.Parent.Config)
local Chart = require(script.Parent.Chart)
local Theme = require(script.Parent.Theme)
local World = require(script.Parent.World)

local PathBuilder = {}

local DIR_A = Vector3.new(1, 0, 0)

PathBuilder.directionFor = World.directionFor

-- Grosor de la franja de ruta en un campo: apenas sobresale del pasto.
PathBuilder.FIELD_ROUTE_HEIGHT = 0.16

local function flat(parent, name, color, size, cframe, material)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CastShadow = false
	part.Material = material or Enum.Material.SmoothPlastic
	part.Color = color
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Size = size
	part.CFrame = cframe
	part.Parent = parent
	return part
end

--[[
	Devuelve:
	  model    : Model con todos los tramos
	  corners  : posiciones donde ocurre cada giro
	  segments : { dir, length, startPos, startTime, endTime }
	  times    : instantes de giro
	  speed    : studs por segundo
]]
--[[
	`guide`: dibujar la cinta aunque el nivel sea de MAPA LIBRE. En mapa
	libre el camino no se pinta en el mundo (el jugador tiene un mapa
	abierto, no un pasillo que seguir), pero el editor sí necesita verlo
	para trabajar, y el jugador puede pedirlo antes de empezar.
]]
function PathBuilder.build(parent, level, guide)
	local times = Chart.build(level)
	local speed = Chart.speed(level)
	local theme = Theme.get(level)
	local field = World.isField(level)
	--[[
		En MAPA LIBRE la cinta no es suelo, es una referencia. Y por eso no
		se dibuja como una cinta: se dibuja como una RAYA FINA por el medio.

		Con la cinta entera, aunque fuera translúcida, el ojo seguía leyendo
		"el nivel es este pasillo" y la libertad no se sentía. Una raya de
		dos studs dice lo que tiene que decir —por aquí va a pasar la línea y
		aquí dobla— sin pintar un pasillo que no existe.
	]]
	local freeform = World.isFreeform(level)
	local draw = (not freeform) or guide == true
	local GUIDE_WIDTH = 2

	local model = Instance.new("Model")
	model.Name = "Path"

	local segments = {}
	local corners = {}
	local pos = Vector3.new(0, 0, 0)
	local prevTime = 0

	-- En el campo la ruta es una franja apenas mas clara que el pasto,
	-- pintada al ras; en el pasillo es una cinta con su propio grosor.
	local routeColor = field and (theme.route or theme.ground:Lerp(Color3.new(1, 1, 1), 0.22)) or theme.path
	local routeAlt = field and routeColor or theme.pathAlt
	local height = field and PathBuilder.FIELD_ROUTE_HEIGHT or Config.pathHeight
	local top = field and PathBuilder.FIELD_ROUTE_HEIGHT or 0

	local spins = level.spins
	for i = 1, #times do
		local dir = World.directionFor(i, spins)
		local dt = times[i] - prevTime
		local length = speed * dt

		-- Misma regla que la linea: cada tramo se queda con la esquina en la
		-- que termina y el siguiente arranca detras de ella. Asi las
		-- esquinas quedan cerradas sin que dos tramos compartan superficie
		-- (dos caras iguales a la misma altura parpadean).
		local half = Config.pathWidth / 2
		local startOffset = (i == 1) and -half or half
		local len = math.max(length + half - startOffset, 0.1)
		-- A lo largo del eje por el que va el tramo. Se mira el EJE y no si
		-- la direccion es DIR_A: con giros libres tambien puede ir en -X o
		-- -Z, y comparando con DIR_A esos tramos salian girados.
		local alongX = math.abs(dir.X) > 0.5
		local width = freeform and GUIDE_WIDTH or Config.pathWidth
		local size = alongX
			and Vector3.new(len, height, width)
			or Vector3.new(width, height, len)

		local mid = pos + dir * (startOffset + len / 2)
		local part = draw and flat(model, string.format("Seg%02d", i),
			(i % 2 == 0) and routeAlt or routeColor, size,
			CFrame.new(mid.X, top - height / 2, mid.Z)) or nil
		if part and freeform then
			-- Guía, no suelo: se ve a través y no proyecta sombra.
			part.Transparency = 0.35
			part.Material = Enum.Material.Neon
			part.CastShadow = false
		end

		if part and not field and not freeform then
			-- Borde oscuro un poco mas ancho y mas abajo.
			-- Es lo que hace que el camino se lea contra el vacio.
			local edge = part:Clone()
			edge.Name = string.format("Edge%02d", i)
			edge.Color = theme.edge
			edge.Size = part.Size + Vector3.new(1.1, 0, 1.1)
			edge.CFrame = part.CFrame - Vector3.new(0, 0.45, 0)
			edge.Parent = model
		end

		segments[i] = {
			dir = dir,
			length = length,
			startPos = pos,
			startTime = prevTime,
			endTime = times[i],
		}

		pos = pos + dir * length
		corners[i] = pos
		prevTime = times[i]
	end

	-- tramo final para que la linea no muera en el vacio al terminar
	local lastDir = World.directionFor(#times + 1, spins)
	local half = Config.pathWidth / 2
	local tailLen = speed * World.TAIL_SECONDS - half
	local tailWidth = freeform and GUIDE_WIDTH or Config.pathWidth
	local tailSize = (math.abs(lastDir.X) > 0.5)
		and Vector3.new(tailLen, height, tailWidth)
		or Vector3.new(tailWidth, height, tailLen)
	local tailMid = pos + lastDir * (half + tailLen / 2)
	if draw then
		local finish = flat(model, "Finish", theme.trail, tailSize,
			CFrame.new(tailMid.X, top - height / 2, tailMid.Z), Enum.Material.Neon)
		if freeform then
			finish.Transparency = 0.35
			finish.CastShadow = false
		end
	end

	model.Parent = parent

	return model, corners, segments, times, speed
end

--[[
	La guia: una flecha plana en cada esquina apuntando hacia donde sigue la
	ruta. Dice DONDE tocar (cuando la linea llega a la flecha) y hacia donde
	va a salir. Es una capa aparte para poder encenderla y apagarla; sin
	ella el nivel se lee solo por el terreno y la musica, como el original
	sin guias.
]]
function PathBuilder.buildGuide(parent, corners, theme, surface)
	local model = Instance.new("Model")
	model.Name = "Guide"

	local y = (surface or 0) + 0.1
	local armLength = 3.2
	for i, corner in ipairs(corners) do
		local outDir = World.directionFor(i + 1, spins)
		-- lookAt apunta el -Z local hacia el objetivo: la flecha mira a -Z.
		local at = Vector3.new(corner.X, y, corner.Z)
		local base = CFrame.lookAt(at, at + outDir)
		local tip = Vector3.new(0, 0, -1.4)
		for _, k in ipairs({ -1, 1 }) do
			local back = Vector3.new(k * 0.7071, 0, 0.7071)
			local center = tip + back * (armLength / 2)
			flat(model, string.format("Arrow%02d", i), theme.corner,
				Vector3.new(0.8, 0.14, armLength),
				base * CFrame.new(center) * CFrame.Angles(0, math.rad(k * 45), 0))
		end
	end

	model.Parent = parent
	return model
end

--[[
	Diamantes: un cubo apoyado en un vertice, que a escala low-poly se lee
	como una gema, del color de acento del tema (el mismo de las esquinas).
	Flotan sobre la ruta a la altura de la linea, para que se vea que la
	linea los atraviesa al recogerlos. Devuelve el modelo y las partes por
	indice, para que el cliente pueda quitar cada una al recogerla.

	No giran aqui: la animacion la lleva quien construye la escena, en el
	mismo paso de frame que mueve todo lo demas.
]]
PathBuilder.DIAMOND_SIZE = 1.5
PathBuilder.DIAMOND_TILT = CFrame.Angles(math.rad(45), 0, math.rad(35.264))

function PathBuilder.diamondHeight(surface)
	return (surface or 0) + Config.lineHeight + 0.9
end

function PathBuilder.buildDiamonds(parent, diamonds, theme, surface)
	local model = Instance.new("Model")
	model.Name = "Diamonds"

	local parts = {}
	local y = PathBuilder.diamondHeight(surface)
	local size = PathBuilder.DIAMOND_SIZE
	for i, d in ipairs(diamonds) do
		local part = Instance.new("Part")
		part.Name = string.format("Diamond%02d", i)
		part.Anchored = true
		part.CanCollide = false
		part.CastShadow = false
		part.Material = Enum.Material.Neon
		part.Color = theme.corner
		part.Size = Vector3.new(size, size, size)
		-- Uno puesto a mano flota donde se puso (puede estar en alto).
		part.CFrame = CFrame.new(d.x, d.y or y, d.z) * PathBuilder.DIAMOND_TILT
		part.Parent = model
		parts[i] = part
	end

	model.Parent = parent
	return model, parts
end

--[[
	Las coronas (checkpoints, E5): un aro dorado con cinco puntas, flotando
	donde se puso el marcador. En modo practica se reaparece en la ultima
	por la que se paso.
]]
PathBuilder.CROWN_COLOR = Color3.fromRGB(255, 205, 70)

function PathBuilder.buildCrowns(parent, checkpoints, surface)
	local model = Instance.new("Model")
	model.Name = "Crowns"
	local parts = {}
	for i, c in ipairs(checkpoints) do
		local crown = Instance.new("Model")
		crown.Name = string.format("Crown%02d", i)
		local y = c.y or PathBuilder.diamondHeight(surface)
		local center = Vector3.new(c.x, y, c.z)
		local band = Instance.new("Part")
		band.Name = "Band"
		band.Shape = Enum.PartType.Cylinder
		band.Anchored = true
		band.CanCollide = false
		band.CastShadow = false
		band.Material = Enum.Material.Neon
		band.Color = PathBuilder.CROWN_COLOR
		band.Size = Vector3.new(0.5, 2.2, 2.2)
		band.CFrame = CFrame.new(center) * CFrame.Angles(0, 0, math.rad(90))
		band.Parent = crown
		for k = 0, 4 do
			local angle = k * math.pi * 2 / 5
			local spike = Instance.new("WedgePart")
			spike.Name = "Spike"
			spike.Anchored = true
			spike.CanCollide = false
			spike.CastShadow = false
			spike.Material = Enum.Material.Neon
			spike.Color = PathBuilder.CROWN_COLOR
			spike.Size = Vector3.new(0.3, 0.8, 0.5)
			spike.CFrame = CFrame.new(center) * CFrame.Angles(0, angle, 0) * CFrame.new(0, 0.6, -0.95)
			spike.Parent = crown
		end
		crown.Parent = model
		parts[i] = crown
	end
	model.Parent = parent
	return model, parts
end

--[[
	Las cajas checkpoint: un cubo blanco translucido con un corazon rojo
	dentro, de cara a la camara (que mira por la diagonal +X +Z). Solo las
	que no son coronas: las coronas ya se ven como coronas.
	Devuelve model, parts (por indice de checkpoints; nil en las coronas).
]]
PathBuilder.HEART_COLOR = Color3.fromRGB(240, 70, 90)

function PathBuilder.buildCheckpoints(parent, checkpoints, surface)
	local model = Instance.new("Model")
	model.Name = "Checkpoints"
	local parts = {}
	local facing = CFrame.Angles(0, math.rad(-135), 0)
	for i, c in ipairs(checkpoints) do
		if c.kind ~= "crown" then
			local box = Instance.new("Model")
			box.Name = string.format("Checkpoint%02d", i)
			local y = (c.y or PathBuilder.diamondHeight(surface)) + 0.4
			local center = CFrame.new(c.x, y, c.z) * facing
			local shell = Instance.new("Part")
			shell.Name = "Box"
			shell.Anchored = true
			shell.CanCollide = false
			shell.CanQuery = false
			shell.CastShadow = false
			shell.Material = Enum.Material.Glass
			shell.Color = Color3.new(1, 1, 1)
			shell.Transparency = 0.45
			shell.Size = Vector3.new(3, 3, 3)
			shell.CFrame = center
			shell.Parent = box
			-- El corazon: un cuadrado girado 45 grados y dos bolas arriba.
			local s = 1.1
			local function piece(name, shape, size, cf)
				local p = Instance.new("Part")
				p.Name = name
				p.Shape = shape
				p.Anchored = true
				p.CanCollide = false
				p.CanQuery = false
				p.CastShadow = false
				p.Material = Enum.Material.Neon
				p.Color = PathBuilder.HEART_COLOR
				p.Size = size
				p.CFrame = center * cf
				p.Parent = box
			end
			local h = s / (2 * math.sqrt(2))
			piece("Heart", Enum.PartType.Block, Vector3.new(s, s, 0.5), CFrame.new(0, -0.15, 0) * CFrame.Angles(0, 0, math.rad(45)))
			piece("Lobe", Enum.PartType.Ball, Vector3.new(s, s, s), CFrame.new(-h, h - 0.15, 0))
			piece("Lobe", Enum.PartType.Ball, Vector3.new(s, s, s), CFrame.new(h, h - 0.15, 0))
			box.Parent = model
			parts[i] = box
		end
	end
	model.Parent = parent
	return model, parts
end

return PathBuilder
