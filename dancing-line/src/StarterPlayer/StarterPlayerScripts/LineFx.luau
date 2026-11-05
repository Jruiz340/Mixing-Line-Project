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
-- La plataforma de salida (v2, 06/11/2026: el dueño, "la plataforma no se
-- ve bien animada ni bonita")
----------------------------------------------------------------------

-- Un octógono: dos bloques iguales, uno girado 45°.
local function octo(model, size, color, material, name)
	local a = fxPart(Enum.PartType.Block, size, color, material, model)
	local b = fxPart(Enum.PartType.Block, size, color, material, model)
	a.Name, b.Name = name, name
	return { a, b }
end

local function easeInOutQuint(k)
	if k < 0.5 then
		return 16 * k ^ 5
	end
	return 1 - ((-2 * k + 2) ^ 5) / 2
end

--[[
	args = { at (Vector3: el punto del suelo de la salida), color, rim,
	parts (lo que va encima: la cabeza y el primer tramo), onMove(dy) }.
	Devuelve { lower(onDone), sink(), destroy(), down, busy }.

	Un PEDESTAL: la losa octogonal del color del camino con un aro de luz
	del color de la línea, debajo una columna escalonada que se estrecha y
	se pierde en la bruma, y cuatro luces que giran alrededor. Mientras
	espera, flota y el aro respira. Al bajar: despacio y suave (1,5 s), las
	luces se enroscan hacia dentro y, al tocar el suelo, polvo y destello.
]]
LineFx.RAISE = 14
function LineFx.platform(args)
	local RAISE = LineFx.RAISE
	local model = Instance.new("Model")
	model.Name = "DL_StartPlatform"
	local stone = args.color
	local dark = stone:Lerp(Color3.new(0, 0, 0), 0.18)
	local rimColor = args.rim
	local slab = octo(model, Vector3.new(6.6, 1.1, 6.6), stone, Enum.Material.SmoothPlastic, "Losa")
	local rim = octo(model, Vector3.new(7.2, 0.28, 7.2), rimColor, Enum.Material.Neon, "Aro")
	local tiers = {}
	for k, w in ipairs({ 5.4, 4.4, 3.4 }) do
		tiers[k] = octo(model, Vector3.new(w, 3.2, w), (k % 2 == 1) and dark or stone, Enum.Material.SmoothPlastic, "Columna")
	end
	local shaft = octo(model, Vector3.new(2.4, 60, 2.4), dark, Enum.Material.SmoothPlastic, "Fuste")
	local orbs = {}
	for k = 1, 4 do
		local o = fxPart(Enum.PartType.Block, Vector3.new(0.55, 0.55, 0.55), rimColor:Lerp(Color3.new(1, 1, 1), 0.4), Enum.Material.Neon, model)
		o.Name = "Luz"
		orbs[k] = o
	end
	local glow = Instance.new("PointLight")
	glow.Color = rimColor
	glow.Range = 16
	glow.Brightness = 1.4
	glow.Parent = slab[1]
	model.Parent = workspace

	local base = args.at
	local tracked = {}
	for _, p in ipairs(args.parts or {}) do
		if p and p.Parent then
			table.insert(tracked, { part = p, cf = p.CFrame })
		end
	end
	local api = { down = false, busy = false }
	local dy, orbit, orbitR, bobOn = RAISE, 0, 5, true
	local t0 = os.clock()
	local function place()
		local bob = bobOn and math.sin((os.clock() - t0) * 2) * 0.22 or 0
		local y = dy + bob
		local function oct(list, h)
			list[1].CFrame = CFrame.new(base + Vector3.new(0, y + h, 0))
			list[2].CFrame = CFrame.new(base + Vector3.new(0, y + h, 0)) * CFrame.Angles(0, math.rad(45), 0)
		end
		oct(slab, -0.57)
		oct(rim, -1.2)
		oct(tiers[1], -2.9)
		oct(tiers[2], -6.1)
		oct(tiers[3], -9.3)
		oct(shaft, -40.9)
		for k, o in ipairs(orbs) do
			local a = orbit + k * math.pi / 2
			o.CFrame = CFrame.new(base + Vector3.new(math.cos(a) * orbitR, y + 0.6 + math.sin(a * 2) * 0.3, math.sin(a) * orbitR)) * CFrame.Angles(a, a * 1.3, 0)
		end
		for _, t in ipairs(tracked) do
			if t.part.Parent then
				t.part.CFrame = t.cf + Vector3.new(0, y, 0)
			end
		end
		if args.onMove then
			args.onMove(y)
		end
	end
	-- la respiración mientras espera: flota, el aro late, las luces giran
	local idle = RunService.Heartbeat:Connect(function(step)
		orbit += step * 1.4
		local pulse = 0.5 + 0.5 * math.sin((os.clock() - t0) * 3)
		for _, r in ipairs(rim) do
			r.Transparency = 0.05 + 0.25 * pulse
		end
		glow.Brightness = 1 + 0.8 * pulse
		if not api.busy then
			place()
		end
	end)
	place()

	function api.lower(onDone)
		if api.busy or api.down then
			return
		end
		api.busy = true
		local from = dy
		local start = os.clock()
		local DURATION = 1.5
		local conn
		conn = RunService.Heartbeat:Connect(function()
			local k = math.clamp((os.clock() - start) / DURATION, 0, 1)
			dy = from * (1 - easeInOutQuint(k))
			orbitR = 5 - 2.2 * k
			bobOn = k < 0.15
			place()
			if k >= 1 then
				conn:Disconnect()
				dy, bobOn = 0, false
				place()
				api.busy, api.down = false, true
				LineFx.land(base, stone, rimColor, true)
				if onDone then
					onDone()
				end
			end
		end)
	end
	-- Al empezar: las luces suben y se apagan; el pedestal se hunde despacio.
	function api.sink()
		if idle then
			idle:Disconnect()
			idle = nil
		end
		for k, o in ipairs(orbs) do
			TweenService:Create(o, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				CFrame = o.CFrame + Vector3.new(0, 6 + k, 0), Transparency = 1, Size = Vector3.new(0.1, 0.1, 0.1),
			}):Play()
		end
		for _, p in ipairs(model:GetChildren()) do
			if p:IsA("BasePart") and p.Name ~= "Luz" then
				TweenService:Create(p, TweenInfo.new(1.1, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
					CFrame = p.CFrame - Vector3.new(0, 18, 0), Transparency = 1,
				}):Play()
			end
		end
		Debris:AddItem(model, 1.3)
	end
	function api.destroy()
		if idle then
			idle:Disconnect()
			idle = nil
		end
		model:Destroy()
	end
	return api
end

return LineFx
