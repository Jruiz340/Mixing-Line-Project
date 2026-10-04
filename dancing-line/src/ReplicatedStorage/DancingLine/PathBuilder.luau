--[[
	PathBuilder
	Lo que el juego dibuja con su propia forma en el sitio que puso el autor:
	los diamantes, las coronas y las cajas con corazón (en el editor son
	marcadores sencillos; en el juego se ven así), y las flechas de la guía.

	(El nombre viene de cuando esto construía el camino a partir de una lista
	de segundos de giro. Ya no hay camino: ver Run y el README, "EL MODELO
	NUEVO".)
]]

local Config = require(script.Parent.Config)

local PathBuilder = {}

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
	LA GUÍA: una flecha plana en el suelo en cada punto donde gira la
	solución del nivel, apuntando hacia donde sale. Dice DÓNDE tocar (cuando
	la línea llega a la flecha) y hacia dónde va a salir. `points` son puntos
	del trazo de una simulación ({ pos, y, dir }, ver Run).
]]
function PathBuilder.buildArrows(parent, points, theme)
	local model = Instance.new("Model")
	model.Name = "Guide"
	local armLength = 3.2
	for i, point in ipairs(points) do
		-- lookAt apunta el -Z local hacia el objetivo: la flecha mira a -Z.
		local at = Vector3.new(point.pos.X, (point.y or 0) + 0.1, point.pos.Z)
		local base = CFrame.lookAt(at, at + point.dir)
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
