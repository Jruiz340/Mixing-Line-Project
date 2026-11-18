--[[
	Vitrina3D (18/11/2026) — LO QUE SE VENDE SE VE TAL CUAL ES.

	El dueño: "todo lo que vendemos, sea premium o no, debe tener su
	previsualización: en la tienda premium tenemos una imagen semejante, mas
	no es lo mismo; si no ponemos lo mismo estaríamos estafando a la gente".

	Cambia un dibujo de la tienda (un ImageLabel de la maqueta) por una
	vista 3D del objeto DE VERDAD, armada con el mismo LineLook que lo pinta
	al jugar: la punta de la línea con el adorno puesto (con su animación)
	o un tramo de la línea en zigzag con su material. La cámara gira
	despacio alrededor.

	    Vitrina3D.sobre(imageLabel, { head = "auradorada" })
	    Vitrina3D.sobre(imageLabel, { line = "nebulosa" })
	    Vitrina3D.sobre(imageLabel, { ciclo = { {head="coronadiamante"}, {head="alasoro"}, {line="nebulosa"} } })

	El dibujo se queda (invisible) para que las animaciones de entrada y
	los botones sigan igual; la vista va dentro de él. Una sola conexión
	anima todas las vitrinas vivas y se suelta sola cuando desaparecen.
]]

local RunService = game:GetService("RunService")
local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Skins = require(Modules:WaitForChild("Skins"))
local LineLook = require(script.Parent:WaitForChild("LineLook"))

local Vitrina3D = {}

local vivas = {}
local conexion = nil

local DEFAULT_LINE = "zafiro"

local function parte(padre, size, cf)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Size = size
	p.CFrame = cf
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = padre
	return p
end

-- Arma la escena de una vista (`v`) para `item` ({ head } o { line }).
local function armar(v, item)
	if v.look then
		pcall(v.look.destroy, v.look)
		v.look = nil
	end
	v.world:ClearAllChildren()
	local lineSkin = item.line and Skins.byId(item.line) or Skins.byId(DEFAULT_LINE) or Skins.LIST[1]
	if item.head then
		-- la punta de la línea con el adorno puesto (sin tramo: que se vea
		-- el adorno, que es lo que se compra)
		local head = parte(v.world, Vector3.new(2.8, 2.8, 2.8), CFrame.new(0, 0, 0))
		Skins.apply(head, lineSkin, nil, 1)
		local ok, look = pcall(LineLook.new, v.world, { line = lineSkin, head = Skins.byId(item.head), viewport = true, scale = 1, lineHeight = 2.8 })
		v.look = ok and look or nil
		if not ok then
			warn("[Vitrina3D] " .. tostring(item.head) .. ": " .. tostring(look))
		end
		v.foco = Vector3.new(0, item.focoY or 1.4, 0)
		v.dist = item.dist or 13
		v.alto = item.alto or 0.32
	else
		-- un zigzag de la línea: así se ven sus colores tramo a tramo
		local pts = { Vector3.new(-6, 0, 4), Vector3.new(-2, 0, 4), Vector3.new(-2, 0, -1), Vector3.new(3, 0, -1), Vector3.new(3, 0, -5), Vector3.new(7, 0, -5) }
		for i = 1, #pts - 1 do
			local a, b = pts[i], pts[i + 1]
			local len = (b - a).Magnitude + 2.8
			local seg = parte(v.world, Vector3.new(2.8, 2.8, len), CFrame.lookAt((a + b) / 2, b))
			Skins.apply(seg, lineSkin, nil, i)
		end
		v.foco = Vector3.new(0.5, 0, -0.5)
		v.dist = item.dist or 19
		v.alto = 0.75
	end
	v.item = item
end

local function paso()
	local t = os.clock()
	local quedan = 0
	for v in pairs(vivas) do
		if not v.vf:IsDescendantOf(game) then
			if v.look then
				pcall(v.look.destroy, v.look)
			end
			vivas[v] = nil
		else
			quedan += 1
			if v.ciclo and t - v.desde > (v.cada or 3.2) then
				v.k = v.k % #v.ciclo + 1
				v.desde = t
				armar(v, v.ciclo[v.k])
			end
			-- gira alrededor; con `mira` se queda mirando un lado y se mece
			local a = v.mira and (v.mira + math.sin((t - v.t0) * 0.9) * (v.oscila or 0.7)) or ((t - v.t0) * 0.55 + (v.fase or 0))
			local d = v.dist
			local pos = v.foco + Vector3.new(math.sin(a) * d, d * v.alto, math.cos(a) * d)
			v.cam.CFrame = CFrame.lookAt(pos, v.foco)
			if v.look then
				pcall(v.look.update, v.look, Vector3.new(0, 0, 0), Vector3.new(0, 0, -1), false)
			end
		end
	end
	if quedan == 0 and conexion then
		conexion:Disconnect()
		conexion = nil
	end
end

--[[
	Pone la vista 3D dentro de `imagen` (y esconde el dibujo). `spec`:
	{ head = id } | { line = id } | { ciclo = { item, ... }, cada = s },
	y opcional `dist` (más lejos = más pequeño).
]]
function Vitrina3D.sobre(imagen, spec)
	if not imagen or not spec then
		return nil
	end
	if imagen:IsA("ImageLabel") or imagen:IsA("ImageButton") then
		imagen.ImageTransparency = 1
	end
	local vf = Instance.new("ViewportFrame")
	vf.Name = "Vitrina3D"
	vf.BackgroundTransparency = 1
	-- un poco más grande que el dibujo (los adornos sobresalen)
	local k = spec.agrandar or 1
	vf.AnchorPoint = Vector2.new(0.5, 0.5)
	vf.Position = UDim2.fromScale(0.5, 0.5)
	vf.Size = UDim2.fromScale(k, k)
	vf.Ambient = Color3.fromRGB(150, 140, 130)
	vf.LightColor = Color3.fromRGB(255, 236, 210)
	vf.LightDirection = Vector3.new(-0.4, -1, -0.6)
	vf.ZIndex = imagen.ZIndex
	vf.Parent = imagen
	local world = Instance.new("WorldModel")
	world.Parent = vf
	local cam = Instance.new("Camera")
	cam.FieldOfView = 34
	cam.Parent = vf
	vf.CurrentCamera = cam
	local v = { vf = vf, world = world, cam = cam, t0 = os.clock(), fase = spec.fase or math.random() * 6, mira = spec.mira, oscila = spec.oscila }
	if spec.ciclo then
		v.ciclo, v.k, v.cada, v.desde = spec.ciclo, 1, spec.cada, os.clock()
		armar(v, spec.ciclo[1])
	else
		armar(v, spec)
	end
	vivas[v] = true
	if not conexion then
		conexion = RunService.RenderStepped:Connect(paso)
	end
	return v
end

--[[
	(18/11/2026) TU PERSONAJE, de frente, meciéndose despacio (la página de
	Títulos de la Premium enseñaba un muñeco de la maqueta "de camisa roja";
	el título se ve sobre TU avatar). Sale del avatar que arma el servidor
	(DancingLine.Runners) o, si aún no está, de Roblox.
]]
function Vitrina3D.avatar(imagen, userId)
	-- La foto de cuerpo entero que hace Roblox de TU avatar (un modelo
	-- clonado sin física se desarma: las articulaciones nuevas no se
	-- colocan solas en un ViewportFrame).
	if not imagen then
		return nil
	end
	task.spawn(function()
		local ok, url = pcall(function()
			return game:GetService("Players"):GetUserThumbnailAsync(userId, Enum.ThumbnailType.AvatarThumbnail, Enum.ThumbnailSize.Size420x420)
		end)
		if ok and url and imagen.Parent then
			imagen.Image = url
			imagen.ImageTransparency = 0
			imagen.ScaleType = Enum.ScaleType.Fit
		end
	end)
	return imagen
end

return Vitrina3D
