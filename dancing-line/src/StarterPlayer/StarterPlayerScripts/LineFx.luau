--[[
	LineFx — los efectos de la partida que NO son la simulación (06/11/2026).
	Lo pidió el dueño tras jugar los tres niveles, mirando el original:

	  - AL ATERRIZAR: "que cuando la línea planee y caiga haya una animación
	    trabajada o se vea el efecto de polvo de que cayó" → LineFx.land:
	    un anillo que se abre a ras del suelo y bolitas de polvo que salen.
	  - LAS CORONAS: "cuando agarras una, va una luz e ilumina también el
	    sprite de la corona que está en el nivel" → LineFx.lightEmblem: una
	    luz vuela de la corona a su SELLO (la corona dibujada en el suelo,
	    ver LevelData.paintEmblem) y lo enciende. LineFx.resetEmblems los
	    apaga al volver a empezar.
	  - LA SALIDA: "tu línea está en una plataforma, le das click y la
	    plataforma baja y estás donde empieza el nivel, y con otro click ya
	    empieza" → LineFx.platform.

	Solo crea partes de efecto (anclados, sin choque) y las limpia solo.
]]

local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local LineFx = {}

local function fxPart(shape, size, color, material, parent)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Shape = shape or Enum.PartType.Block
	p.Size = size
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent or workspace
	return p
end

local function lerpColor(a, b, k)
	return a:Lerp(b, k)
end

----------------------------------------------------------------------
-- Al aterrizar
----------------------------------------------------------------------

--[[
	pos: el punto del suelo donde cae (la cara de arriba); dust: el color
	del polvo (claro); accent: el del anillo (el de la línea). big: una
	caída larga levanta más.
]]
function LineFx.land(pos, dust, accent, big)
	local k = big and 1.4 or 1
	-- el anillo: un cilindro fino tumbado que se abre y se apaga
	local ring = fxPart(Enum.PartType.Cylinder, Vector3.new(0.15, 2, 2), accent, Enum.Material.Neon)
	ring.Transparency = 0.25
	ring.CFrame = CFrame.new(pos + Vector3.new(0, 0.08, 0)) * CFrame.Angles(0, 0, math.rad(90))
	TweenService:Create(ring, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.15, 11 * k, 11 * k), Transparency = 1,
	}):Play()
	Debris:AddItem(ring, 0.6)
	-- el polvo: bolitas que salen a ras del suelo, suben un poco y se deshacen
	local n = big and 12 or 9
	for i = 1, n do
		local a = (i / n) * math.pi * 2 + math.random() * 0.4
		local out = Vector3.new(math.cos(a), 0, math.sin(a))
		local d = (0.9 + math.random() * 0.5) * k
		local puff = fxPart(Enum.PartType.Ball, Vector3.new(d, d, d), lerpColor(dust, Color3.new(1, 1, 1), 0.35))
		puff.Transparency = 0.15
		puff.Position = pos + out * 0.8 + Vector3.new(0, d * 0.35, 0)
		local reach = (2.6 + math.random() * 1.6) * k
		TweenService:Create(puff, TweenInfo.new(0.55 + math.random() * 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = pos + out * reach + Vector3.new(0, 0.6 + math.random() * 0.8, 0),
			Size = Vector3.new(d * 1.8, d * 1.8, d * 1.8), Transparency = 1,
		}):Play()
		Debris:AddItem(puff, 0.9)
	end
end

----------------------------------------------------------------------
-- Las coronas y sus sellos
----------------------------------------------------------------------

local DIM = Color3.fromRGB(60, 56, 80)

local function emblemsIn(root)
	local list = {}
	if not root then
		return list
	end
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("BasePart") and d:GetAttribute("Emblem") ~= nil then
			table.insert(list, d)
		end
	end
	return list
end

-- Apaga todos los sellos (al armar el nivel o volver a empezar).
function LineFx.resetEmblems(root)
	for _, part in ipairs(emblemsIn(root)) do
		local gui = part:FindFirstChild("DL_Emblem")
		local img = gui and gui:FindFirstChild("Crown")
		if img then
			img.ImageColor3 = DIM
			img.ImageTransparency = 0.55
		end
		local glow = part:FindFirstChild("DL_Glow")
		if glow then
			glow:Destroy()
		end
	end
end

-- Enciende el sello de una corona ya, sin vuelo (al continuar desde un
-- checkpoint, las que ya se tenían).
local function lightNow(part, gold)
	local gui = part:FindFirstChild("DL_Emblem")
	local img = gui and gui:FindFirstChild("Crown")
	if img then
		TweenService:Create(img, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			ImageColor3 = Color3.new(1, 1, 1), ImageTransparency = 0,
		}):Play()
	end
	if not part:FindFirstChild("DL_Glow") then
		local light = Instance.new("PointLight")
		light.Name = "DL_Glow"
		light.Color = gold
		light.Range = math.max(part.Size.X, part.Size.Z) * 0.9
		light.Brightness = 2
		light.Parent = part
	end
end

local function nearestEmblem(root, crownPos)
	local best, bestD = nil, 6
	for _, part in ipairs(emblemsIn(root)) do
		local at = part:GetAttribute("Emblem")
		if typeof(at) == "Vector3" then
			local d = (Vector3.new(at.X, 0, at.Z) - Vector3.new(crownPos.X, 0, crownPos.Z)).Magnitude
			if d < bestD then
				best, bestD = part, d
			end
		end
	end
	return best
end

--[[
	La luz de la corona: una bola dorada que sale de donde estaba la corona,
	hace un arco y cae sobre su sello, que se enciende con un destello.
	instant: encenderlo sin vuelo.
]]
function LineFx.lightEmblem(root, crownPos, gold, instant)
	gold = gold or Color3.fromRGB(255, 205, 70)
	local part = nearestEmblem(root, crownPos)
	if not part then
		return false
	end
	if instant then
		lightNow(part, gold)
		return true
	end
	local from = crownPos + Vector3.new(0, 1.5, 0)
	local to = part.Position + Vector3.new(0, 1, 0)
	local orb = fxPart(Enum.PartType.Ball, Vector3.new(1.6, 1.6, 1.6), gold, Enum.Material.Neon)
	orb.Position = from
	local light = Instance.new("PointLight")
	light.Color = gold
	light.Range = 14
	light.Brightness = 3
	light.Parent = orb
	local peak = math.max((to - from).Magnitude * 0.35, 8)
	local t0 = os.clock()
	local DURATION = 0.9
	local conn
	conn = RunService.Heartbeat:Connect(function()
		local k = math.clamp((os.clock() - t0) / DURATION, 0, 1)
		local e = 1 - (1 - k) * (1 - k)
		local p = from:Lerp(to, e) + Vector3.new(0, math.sin(math.pi * e) * peak, 0)
		orb.Position = p
		-- una estela de chispitas detrás
		if math.random() < 0.6 then
			local spark = fxPart(Enum.PartType.Ball, Vector3.new(0.6, 0.6, 0.6), gold, Enum.Material.Neon)
			spark.Position = p
			TweenService:Create(spark, TweenInfo.new(0.4), { Size = Vector3.new(0.05, 0.05, 0.05), Transparency = 1 }):Play()
			Debris:AddItem(spark, 0.45)
		end
		if k >= 1 then
			conn:Disconnect()
			orb:Destroy()
			lightNow(part, gold)
			LineFx.land(part.Position + Vector3.new(0, 0.1, 0), gold, gold, true)
		end
	end)
	return true
end

----------------------------------------------------------------------
-- La plataforma de salida
----------------------------------------------------------------------

local function easeOutBack(k)
	local c1, c3 = 1.4, 2.4
	return 1 + c3 * (k - 1) ^ 3 + c1 * (k - 1) ^ 2
end

--[[
	args = { at (Vector3: el punto del suelo de la salida), color, rim,
	parts (lo que va encima: la cabeza y el primer tramo), onMove(dy) }.
	Devuelve { lower(onDone), sink(), destroy() }. Empieza ARRIBA: RAISE
	studs por encima, con un poste que baja hasta el vacío.
]]
LineFx.RAISE = 16
function LineFx.platform(args)
	local RAISE = LineFx.RAISE
	local model = Instance.new("Model")
	model.Name = "DL_StartPlatform"
	local top = fxPart(Enum.PartType.Block, Vector3.new(7, 1.2, 7), args.color, Enum.Material.SmoothPlastic, model)
	local rim = fxPart(Enum.PartType.Block, Vector3.new(7.6, 0.3, 7.6), args.rim, Enum.Material.Neon, model)
	local post = fxPart(Enum.PartType.Block, Vector3.new(3, 40, 3), lerpColor(args.color, Color3.new(0, 0, 0), 0.25), Enum.Material.SmoothPlastic, model)
	model.Parent = workspace
	local base = args.at
	local tracked = {}
	for _, p in ipairs(args.parts or {}) do
		if p and p.Parent then
			table.insert(tracked, { part = p, cf = p.CFrame })
		end
	end
	local function setOffset(dy)
		top.CFrame = CFrame.new(base + Vector3.new(0, dy - 0.6 - 0.02, 0))
		rim.CFrame = CFrame.new(base + Vector3.new(0, dy - 1.25, 0))
		post.CFrame = CFrame.new(base + Vector3.new(0, dy - 1.2 - 20, 0))
		for _, t in ipairs(tracked) do
			if t.part.Parent then
				t.part.CFrame = t.cf + Vector3.new(0, dy, 0)
			end
		end
		if args.onMove then
			args.onMove(dy)
		end
	end
	setOffset(RAISE)
	local api = { down = false, busy = false }
	function api.lower(onDone)
		if api.busy or api.down then
			return
		end
		api.busy = true
		local t0 = os.clock()
		local DURATION = 1.1
		local conn
		conn = RunService.Heartbeat:Connect(function()
			local k = math.clamp((os.clock() - t0) / DURATION, 0, 1)
			setOffset(RAISE * (1 - easeOutBack(k)))
			if k >= 1 then
				conn:Disconnect()
				setOffset(0)
				api.busy, api.down = false, true
				LineFx.land(base, args.color, args.rim, true)
				if onDone then
					onDone()
				end
			end
		end)
	end
	-- Al empezar: la plataforma se hunde y se va (la línea sigue en su suelo).
	function api.sink()
		for _, p in ipairs({ top, rim, post }) do
			TweenService:Create(p, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				CFrame = p.CFrame - Vector3.new(0, 14, 0), Transparency = 1,
			}):Play()
		end
		Debris:AddItem(model, 0.8)
	end
	function api.destroy()
		model:Destroy()
	end
	return api
end

return LineFx
