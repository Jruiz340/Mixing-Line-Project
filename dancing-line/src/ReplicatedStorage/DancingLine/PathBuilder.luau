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
-- (12/11/2026) el dueño: "aumenta el tamaño de las coronas y diamantes en el
-- gameplay, ya que son algo pequeños": todo lo que se recoge, 1,5 veces
PathBuilder.PICKUP_SCALE = 1.5
PathBuilder.DIAMOND_TILT = CFrame.Angles(math.rad(45), 0, math.rad(35.264))

function PathBuilder.diamondHeight(surface)
	return (surface or 0) + Config.lineHeight + 1.4
end

--[[
	(06/11/2026) El dueño: "mejora el diseño de los diamantes y de las
	coronas". Las piezas salen de pirámides de cuñas de esquina (las mismas de
	Shapes): una GEMA TALLADA (corona corta arriba, pabellón alto abajo, un
	corazón de luz dentro) y una CORONA de verdad (aro de ocho caras, cinco
	puntas con su perla y una joya delante). Cada una es un Model con su
	pivote en el centro: el cliente las mueve con PivotTo.
]]
local function pyramidInto(model, center, base, w, h, color, material, yaw, flip)
	local half = w / 4
	for k = 0, 3 do
		local deg = k * 90 + (yaw or 0)
		local ry = math.rad(deg)
		local off = Vector3.new(-half * math.cos(ry) + half * math.sin(ry), h / 2, half * math.sin(ry) + half * math.cos(ry))
		local p = Instance.new("CornerWedgePart")
		p.Name = "Faceta"
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Material = material or Enum.Material.SmoothPlastic
		p.Color = color
		p.Size = Vector3.new(w / 2, h, w / 2)
		local local_ = CFrame.new(base + off) * CFrame.Angles(0, ry, 0)
		if flip then
			local_ = CFrame.Angles(math.pi, 0, 0) * local_
		end
		p.CFrame = center * local_
		p.Parent = model
	end
end

--[[
	(11/11/2026) EL DIAMANTE Y LA CORONA, DE VERDAD. El dueño: "quiero que
	mejores el diseño 3D de la corona y los diamantes, mejóralos mucho".
	Antes eran pirámides y bloques; ahora son mallas hechas con el generador
	de Studio (ReplicatedStorage.Prefabs.diamante y .corona; sus ids, en
	tools/levels/modelos/modelos.json). Si el prefab no está (pruebas fuera
	de Studio, un place sin ellos), se arma el de piezas de antes.
	Devuelve el modelo con un núcleo invisible que lleva la luz.
]]
local function fromPrefab(name, width, lightColor, range)
	local folder = game:GetService("ReplicatedStorage"):FindFirstChild("Prefabs")
	local source = folder and folder:FindFirstChild(name)
	if not source or not source:IsA("Model") then
		return nil
	end
	local ok, model = pcall(function()
		local clone = source:Clone()
		for _, d in ipairs(clone:GetDescendants()) do
			if d:IsA("BasePart") then
				d.Anchored = true
				d.CanCollide = false
				d.CanQuery = false
				d.CanTouch = false
				d.CastShadow = false
			end
		end
		local cf, size = clone:GetBoundingBox()
		-- (12/11/2026) una sola malla (la corona y el diamante v2): su propio
		-- tamaño; la caja del modelo sale más ancha si la malla va girada
		local only = nil
		for _, d in ipairs(clone:GetDescendants()) do
			if d:IsA("BasePart") then
				only = (only == nil) and d or false
			end
		end
		if only then
			size = only.Size
		end
		clone:ScaleTo(width / math.max(size.X, size.Z, 0.01))
		cf = clone:GetBoundingBox()
		local core = Instance.new("Part")
		core.Name = "Core"
		core.Anchored = true
		core.CanCollide = false
		core.CanQuery = false
		core.CanTouch = false
		core.CastShadow = false
		core.Transparency = 1
		core.Size = Vector3.new(0.2, 0.2, 0.2)
		core.CFrame = CFrame.new(cf.Position)
		core.Parent = clone
		local glow = Instance.new("PointLight")
		glow.Color = lightColor
		glow.Range = range
		glow.Brightness = 1.3
		glow.Parent = core
		clone.PrimaryPart = core
		clone.WorldPivot = core.CFrame
		return clone
	end)
	return ok and model or nil
end

function PathBuilder.gemModel(color, size)
	local s = (size or PathBuilder.DIAMOND_SIZE) * PathBuilder.PICKUP_SCALE
	local nice = fromPrefab("diamante", s * 2, color, 9)
	if nice then
		return nice
	end
	local model = Instance.new("Model")
	local center = CFrame.new()
	local light = color:Lerp(Color3.new(1, 1, 1), 0.45)
	-- la corona (arriba, corta y clara) y el pabellón (abajo, alto)
	pyramidInto(model, center, Vector3.new(0, 0, 0), s * 1.25, s * 0.45, light, Enum.Material.Neon, 45)
	pyramidInto(model, center, Vector3.new(0, 0, 0), s * 1.25, s * 0.95, color, Enum.Material.SmoothPlastic, 45, true)
	local core = Instance.new("Part")
	core.Name = "Core"
	core.Shape = Enum.PartType.Ball
	core.Anchored = true
	core.CanCollide = false
	core.CastShadow = false
	core.Material = Enum.Material.Neon
	core.Color = light
	core.Transparency = 0.2
	core.Size = Vector3.new(s * 0.55, s * 0.55, s * 0.55)
	core.CFrame = center
	core.Parent = model
	local glow = Instance.new("PointLight")
	glow.Color = color
	glow.Range = 7
	glow.Brightness = 1.2
	glow.Parent = core
	model.PrimaryPart = core
	return model
end

function PathBuilder.buildDiamonds(parent, diamonds, theme, surface)
	local model = Instance.new("Model")
	model.Name = "Diamonds"

	local parts = {}
	local y = PathBuilder.diamondHeight(surface)
	for i, d in ipairs(diamonds) do
		local gem = PathBuilder.gemModel(theme.corner)
		gem.Name = string.format("Diamond%02d", i)
		-- Uno puesto a mano flota donde se puso (puede estar en alto).
		gem:PivotTo(CFrame.new(d.x, d.y or y, d.z))
		gem.Parent = model
		parts[i] = gem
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
		local y = c.y or PathBuilder.diamondHeight(surface)
		local center = CFrame.new(c.x, y, c.z)
		local nice = fromPrefab("corona", 2.9 * PathBuilder.PICKUP_SCALE, PathBuilder.CROWN_COLOR, 12)
		if nice then
			nice.Name = string.format("Crown%02d", i)
			nice:PivotTo(center)
			nice.Parent = model
			parts[i] = nice
			continue
		end
		local crown = Instance.new("Model")
		crown.Name = string.format("Crown%02d", i)
		local gold = PathBuilder.CROWN_COLOR
		local deep = gold:Lerp(Color3.fromRGB(200, 120, 40), 0.45)
		local function piece(name, shape, size, cf, color, material)
			local p = Instance.new("Part")
			p.Name = name
			p.Shape = shape or Enum.PartType.Block
			p.Anchored = true
			p.CanCollide = false
			p.CanQuery = false
			p.CastShadow = false
			p.Material = material or Enum.Material.SmoothPlastic
			p.Color = color
			p.Size = size
			p.CFrame = center * cf
			p.Parent = crown
			return p
		end
		-- el aro: ocho caras (bloques girados), con un filo claro arriba
		local R = 1.15
		for k = 0, 7 do
			local a = k * math.pi / 4
			piece("Aro", nil, Vector3.new(0.95, 0.75, 0.22), CFrame.Angles(0, a, 0) * CFrame.new(0, -0.35, -R), (k % 2 == 0) and gold or deep)
			piece("Filo", nil, Vector3.new(0.98, 0.12, 0.26), CFrame.Angles(0, a, 0) * CFrame.new(0, 0.05, -R), gold:Lerp(Color3.new(1, 1, 1), 0.4), Enum.Material.Neon)
		end
		-- cinco puntas (pirámides finas) con su perla
		for k = 0, 4 do
			local a = k * math.pi * 2 / 5
			local at = CFrame.Angles(0, a, 0) * CFrame.new(0, 0.05, -R * 0.98)
			pyramidInto(crown, center * at, Vector3.new(0, 0, 0), 0.62, 1.05, gold, Enum.Material.SmoothPlastic, 0)
			piece("Perla", Enum.PartType.Ball, Vector3.new(0.34, 0.34, 0.34), at * CFrame.new(0, 1.12, 0), Color3.fromRGB(255, 250, 236), Enum.Material.Neon)
		end
		-- la joya de delante y el brillo de dentro
		piece("Joya", nil, Vector3.new(0.42, 0.42, 0.18), CFrame.new(0, -0.35, -R - 0.14) * CFrame.Angles(0, 0, math.rad(45)), Color3.fromRGB(236, 84, 110), Enum.Material.Neon)
		local core = piece("Brillo", Enum.PartType.Ball, Vector3.new(0.6, 0.6, 0.6), CFrame.new(0, -0.2, 0), gold, Enum.Material.Neon)
		core.Transparency = 0.35
		local glow = Instance.new("PointLight")
		glow.Color = gold
		glow.Range = 10
		glow.Brightness = 1.6
		glow.Parent = core
		crown.PrimaryPart = core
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
