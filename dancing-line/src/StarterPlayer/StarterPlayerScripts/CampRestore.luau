--[[
	CampRestore (13/11/2026) — EL CAMPAMENTO HERIDO QUE SE CURA.

	Idea del dueño: "que las estructuras estén medio dañadas al principio
	por el lore, y que a medida que avanzas en niveles le vas dando más vida
	al lobby hasta el estado original. No algo masivo, sino esos detalles
	que le dan vida al juego". En el lore (LORE.md §6) el Silencio también
	alcanzó el Campamento de los Mezcladores, y cada canal que la Línea
	recupera le devuelve algo (Story.CAMP_LEVELS, Story.campStage):

	  etapa 0  la fogata de la plaza casi apagada, cinco farolas fundidas
	           (y una que parpadea), tablas caídas frente al taller y el
	           pabellón, la fuente seca y ocho manchas de BRUMA del Silencio
	           (cubos grises que respiran) pegadas a los edificios;
	  etapa 1  (la Melodía) vuelve el fuego y se encienden las farolas;
	  etapa 2  (el Ritmo) se recogen las tablas;
	  etapa 3  (la Armonía) la fuente vuelve a correr;
	  cada etapa se lleva dos manchas de bruma; en la 4 no queda ninguna.

	Es del CLIENTE: cada jugador ve su propio Campamento (como los animales),
	y no se toca nada del servidor. Lo del lobby (fogata, farolas, fuente)
	se cambia guardando lo de antes en atributos de la pieza ("CampOrig_*"),
	y se vuelve a mirar cada pocos segundos por si el streaming trajo piezas
	nuevas. La bruma y las tablas son piezas propias en Workspace.CampScars.

	CampRestore.start(lobby) -> { set(stage), celebrate(from, to, opts) }
	  celebrate: cura etapa a etapa con efectos; opts = { toast(text),
	  sound(), steps = Story.CAMP_STEPS }.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local CampRestore = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end
local GREY, GREY_D = rgb(84, 86, 98), rgb(56, 58, 70)
local PLANK, PLANK_D = rgb(112, 76, 48), rgb(84, 56, 36)
local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"

-- Donde se pega la bruma, en el orden en que se va (las dos últimas, la
-- tienda y el templo, son las que más se ven: se van al final).
local MIST_SITES = { "Room_tienda", "Room_fama", "Room_taller", "Room_desafio", "Room_baile", "DonorCabin", "Garden_fuente", "BoardClub" }
-- Frente a qué edificios caen las tablas.
local PLANK_SITES = { "Room_taller", "Room_desafio" }
-- Qué farolas de la plaza se funden (por su ángulo alrededor de la fogata)
-- y cuál parpadea.
local DEAD_LAMPS = { [0] = true, [2] = true, [3] = true, [5] = true, [7] = true }
local FLICKER_LAMP = 1

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do
		o[k] = v
	end
	o.Parent = parent
	return o
end
local function tween(o, seconds, goal, style, dir)
	local t = TweenService:Create(o, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), goal)
	t:Play()
	return t
end

----------------------------------------------------------------------
-- Herir y curar piezas del lobby, guardando lo de antes en atributos
----------------------------------------------------------------------

local function hurt(inst, props)
	if inst:GetAttribute("CampHurt") then
		return
	end
	for k, v in pairs(props) do
		local before = (inst :: any)[k]
		if typeof(before) == "EnumItem" then
			inst:SetAttribute("CampOrigEnum_" .. k, before.Name)
		else
			inst:SetAttribute("CampOrig_" .. k, before)
		end
		(inst :: any)[k] = v
	end
	inst:SetAttribute("CampHurt", true)
end

local function heal(inst, seconds)
	if not inst:GetAttribute("CampHurt") then
		return
	end
	local goal = {}
	for name, value in pairs(inst:GetAttributes()) do
		local k = string.match(name, "^CampOrig_(.+)$")
		if k then
			if seconds and (typeof(value) == "number" or typeof(value) == "Color3") then
				goal[k] = value
			else
				(inst :: any)[k] = value
			end
			inst:SetAttribute(name, nil)
		end
		local e = string.match(name, "^CampOrigEnum_(.+)$")
		if e then
			pcall(function()
				(inst :: any)[e] = (Enum :: any)[e][value]
			end)
			inst:SetAttribute(name, nil)
		end
	end
	if next(goal) then
		tween(inst, seconds, goal, Enum.EasingStyle.Sine)
	end
	inst:SetAttribute("CampHurt", nil)
end

----------------------------------------------------------------------

function CampRestore.start(lobby)
	local player = Players.LocalPlayer
	local folder = workspace:FindFirstChild("CampScars") or new("Folder", { Name = "CampScars" }, workspace)
	folder:ClearAllChildren()
	local plaza = lobby:FindFirstChild("Plaza")
	local center = plaza and plaza:GetPivot().Position or lobby:GetPivot().Position
	local rng = Random.new(1307)
	local stage = 4
	local api = {}

	-- El suelo bajo un punto (sin contar la bruma ni los personajes).
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	-- (Se lanza desde un poco por encima de la plaza; lo que esté más alto
	-- que el suelo, como un alero o una barandilla, se salta.)
	local function groundAt(pos)
		local skip = { folder, player.Character }
		for _ = 1, 6 do
			params.FilterDescendantsInstances = skip
			local hit = workspace:Raycast(Vector3.new(pos.X, center.Y + 14, pos.Z), Vector3.new(0, -60, 0), params)
			if not hit then
				break
			end
			if hit.Position.Y <= center.Y + 2.5 and hit.Normal.Y > 0.6 then
				return hit.Position
			end
			table.insert(skip, hit.Instance)
		end
		return Vector3.new(pos.X, center.Y - 4.9, pos.Z)
	end

	-- La cara de un edificio que mira a la plaza, a ras de suelo. Con
	-- `corner` (1 o -1), en una de sus esquinas (no en la entrada).
	local function frontOf(model, corner)
		local cf, size = model:GetBoundingBox()
		local flat = (center - cf.Position) * Vector3.new(1, 0, 1)
		local dir = flat.Magnitude > 0.1 and flat.Unit or Vector3.new(0, 0, 1)
		-- la caja en ejes del mundo (algún modelo tiene el pivote girado)
		local ex = math.abs(cf.RightVector.X) * size.X + math.abs(cf.UpVector.X) * size.Y + math.abs(cf.LookVector.X) * size.Z
		local ez = math.abs(cf.RightVector.Z) * size.X + math.abs(cf.UpVector.Z) * size.Y + math.abs(cf.LookVector.Z) * size.Z
		local function reach(v)
			return math.min(ex / 2 / math.max(math.abs(v.X), 1e-3), ez / 2 / math.max(math.abs(v.Z), 1e-3))
		end
		local side = dir:Cross(Vector3.yAxis)
		local base = cf.Position + dir * (reach(dir) - 1.2)
		if corner then
			base += side * corner * math.max(0, reach(side) - 3.5)
		end
		return groundAt(base), dir
	end

	------------------------------------------------------------------
	-- La bruma del Silencio: un racimo de cubos grises que respiran
	------------------------------------------------------------------
	local mist = {}
	local function buildMist(i, siteName)
		local model = lobby:FindFirstChild(siteName)
		if not model then
			return
		end
		local at, dir = frontOf(model, i % 2 == 0 and 1 or -1)
		local side = dir:Cross(Vector3.yAxis)
		local group = new("Folder", { Name = "Mist_" .. siteName }, folder)
		local cubes = {}
		-- trepa por la pared como moho: abajo, cubos más grandes y juntos;
		-- arriba, sueltos y pequeños
		for k = 1, rng:NextInteger(12, 15) do
			local up = rng:NextNumber() ^ 1.6
			local size = 1.9 - up * 1.3 + rng:NextNumber(-0.2, 0.2)
			local pos = at + side * rng:NextNumber(-2.8, 2.8) * (1 - up * 0.5) + dir * rng:NextNumber(-0.3, 0.9)
				+ Vector3.new(0, size / 2 + up * 5.5, 0)
			local p = new("Part", {
				Name = "Mist", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false,
				Size = Vector3.one * size, Material = Enum.Material.SmoothPlastic, Color = GREY:Lerp(GREY_D, rng:NextNumber()),
				Transparency = 0.25 + up * 0.35, CFrame = CFrame.new(pos) * CFrame.Angles(rng:NextNumber(0, 6), rng:NextNumber(0, 6), 0),
			}, group)
			table.insert(cubes, { part = p, base = p.CFrame, phase = rng:NextNumber(0, 6.28), spin = rng:NextNumber(-0.25, 0.25), alpha = p.Transparency })
		end
		-- la mancha: el suelo pierde el color bajo la bruma
		local stain = new("Part", {
			Name = "MistStain", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false,
			Size = Vector3.new(7.5, 0.06, 3.2), Material = Enum.Material.SmoothPlastic, Color = GREY_D, Transparency = 0.4,
			CFrame = CFrame.lookAt(at + Vector3.new(0, 0.05, 0) + dir * 0.4, at + Vector3.new(0, 0.05, 0) + dir * 0.4 + side),
		}, group)
		local wisp = new("Part", { Name = "Wisp", Anchored = true, CanCollide = false, CanQuery = false, Transparency = 1, Size = Vector3.one, Position = at + Vector3.new(0, 1, 0) + dir * 0.4 }, group)
		new("ParticleEmitter", {
			Texture = SMOKE, Color = ColorSequence.new(GREY_D), Rate = 4, Lifetime = NumberRange.new(3, 5),
			Speed = NumberRange.new(0.4, 1), SpreadAngle = Vector2.new(30, 30), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-12, 12),
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2), NumberSequenceKeypoint.new(1, 4.5) }),
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 1) }),
			Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
		}, wisp)
		wisp.Size = Vector3.new(5, 1, 1.5)
		mist[i] = { group = group, cubes = cubes, stain = stain, wisp = wisp, at = at }
	end

	local function cureMist(m, animated)
		if not m or not m.group.Parent then
			return
		end
		if not animated then
			m.group:Destroy()
			return
		end
		m.dying = true
		local burst = new("ParticleEmitter", {
			Texture = SPARKLE, Color = ColorSequence.new(rgb(255, 222, 160)), Rate = 0, Lifetime = NumberRange.new(0.8, 1.6),
			Speed = NumberRange.new(2, 6), SpreadAngle = Vector2.new(180, 180), LightEmission = 1,
			Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) }),
		}, m.wisp)
		burst:Emit(40)
		m.wisp:FindFirstChildOfClass("ParticleEmitter").Rate = 0
		for k, c in ipairs(m.cubes) do
			task.delay(k * 0.06, function()
				tween(c.part, 1.4, { CFrame = c.part.CFrame + Vector3.new(0, 5 + k * 0.3, 0), Transparency = 1, Size = c.part.Size * 0.4 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			end)
		end
		tween(m.stain, 1.8, { Transparency = 1 })
		task.delay(2.6, function()
			m.group:Destroy()
		end)
	end

	------------------------------------------------------------------
	-- Las tablas caídas
	------------------------------------------------------------------
	local planks = nil
	local function buildPlanks()
		local group = new("Folder", { Name = "FallenPlanks" }, folder)
		for _, siteName in ipairs(PLANK_SITES) do
			local model = lobby:FindFirstChild(siteName)
			if model then
				local at, dir = frontOf(model)
				local side = dir:Cross(Vector3.yAxis)
				-- dos en el suelo, cruzadas
				for k = 1, 2 do
					local p = at + dir * (2.2 + k * 0.9) + side * (k == 1 and -2.2 or 1.6)
					new("Part", {
						Name = "Plank", Anchored = true, CanCollide = false, CanQuery = false, CastShadow = true,
						Size = Vector3.new(0.9, 0.3, 5), Material = Enum.Material.WoodPlanks, Color = k == 1 and PLANK or PLANK_D,
						CFrame = CFrame.new(groundAt(p) + Vector3.new(0, 0.15, 0)) * CFrame.Angles(0, rng:NextNumber(0.3, 2.8), math.rad(k * 4)),
					}, group)
				end
				-- y una apoyada contra la pared
				local foot = groundAt(at + dir * 1.7 + side * 4)
				local v = (-dir * 1.5 + Vector3.new(0, 4.6, 0)).Unit
				local mid = foot + v * 2.5
				new("Part", {
					Name = "Plank", Anchored = true, CanCollide = false, CanQuery = false, CastShadow = true,
					Size = Vector3.new(0.9, 0.3, 5), Material = Enum.Material.WoodPlanks, Color = PLANK,
					CFrame = CFrame.lookAt(mid, mid + v) * CFrame.Angles(0, 0, math.rad(8)),
				}, group)
			end
		end
		planks = group
	end
	local function curePlanks(animated)
		if not planks then
			return
		end
		local group = planks
		planks = nil
		if not animated then
			group:Destroy()
			return
		end
		for k, p in ipairs(group:GetChildren()) do
			if p:IsA("BasePart") then
				task.delay(k * 0.12, function()
					tween(p, 0.9, { CFrame = p.CFrame + Vector3.new(0, 3, 0), Transparency = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
				end)
			end
		end
		task.delay(2, function()
			group:Destroy()
		end)
	end

	------------------------------------------------------------------
	-- Lo del lobby: fogata, farolas, fuente (con atributos)
	------------------------------------------------------------------
	local fireSmoke = nil
	local function fireParts()
		local out = {}
		if plaza then
			for _, c in ipairs(plaza:GetChildren()) do
				if c.Name == "FireCore" and c:IsA("BasePart") then
					table.insert(out, c)
				end
			end
		end
		return out
	end
	local function lampBin(lamp)
		local d = lamp.Position - center
		local a = math.atan2(d.Z, d.X)
		return math.floor((a + math.pi) / (2 * math.pi) * 8) % 8
	end
	local function plazaLamps()
		local out = {}
		if plaza then
			for _, c in ipairs(plaza:GetChildren()) do
				if c.Name == "PlazaLamp" and c:IsA("BasePart") then
					table.insert(out, c)
				end
			end
		end
		return out
	end
	local function fountainBits()
		local garden = lobby:FindFirstChild("Garden_fuente")
		local water, emitters = {}, {}
		if garden then
			for _, d in ipairs(garden:GetDescendants()) do
				if d.Name == "Water" and d:IsA("BasePart") then
					table.insert(water, d)
				elseif d:IsA("ParticleEmitter") and d.Parent and d.Parent.Name == "Spout" then
					table.insert(emitters, d)
				end
			end
		end
		return water, emitters
	end

	local function setFire(hurtIt, animated)
		for _, core in ipairs(fireParts()) do
			local fire = core:FindFirstChildOfClass("Fire")
			local light = core:FindFirstChildOfClass("PointLight")
			if hurtIt then
				hurt(core, { Transparency = math.max(core.Transparency, 0.7), Color = rgb(120, 58, 30) })
				if fire then
					hurt(fire, { Size = 1.6, Heat = 2 })
				end
				if light then
					hurt(light, { Brightness = light.Brightness * 0.22 })
				end
			else
				heal(core, animated and 1.6)
				if fire then
					heal(fire, animated and 1.6)
				end
				if light then
					local was = light:GetAttribute("CampOrig_Brightness")
					heal(light, nil)
					if animated and was then
						-- la llamarada: sube de golpe y se asienta
						light.Brightness = was * 3
						tween(light, 1.8, { Brightness = was }, Enum.EasingStyle.Sine)
					end
				end
			end
		end
		if hurtIt and not fireSmoke then
			local ash = plaza and plaza:FindFirstChild("FireAsh")
			if ash then
				fireSmoke = new("ParticleEmitter", {
					Name = "CampSmoke", Texture = SMOKE, Color = ColorSequence.new(rgb(70, 66, 64)), Rate = 4, Lifetime = NumberRange.new(3, 5),
					Speed = NumberRange.new(1.5, 3), SpreadAngle = Vector2.new(12, 12), Rotation = NumberRange.new(0, 360),
					Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.2), NumberSequenceKeypoint.new(1, 4) }),
					Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) }),
				}, ash)
			end
		elseif not hurtIt and fireSmoke then
			local smoke = fireSmoke
			fireSmoke = nil
			if animated then
				smoke.Rate = 0
				local core = fireParts()[1]
				if core then
					local burst = new("ParticleEmitter", {
						Texture = SPARKLE, Color = ColorSequence.new(rgb(255, 190, 110)), Rate = 0, Lifetime = NumberRange.new(0.8, 1.8),
						Speed = NumberRange.new(6, 12), SpreadAngle = Vector2.new(35, 35), LightEmission = 1, Acceleration = Vector3.new(0, -4, 0),
						Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 0) }),
					}, core)
					burst:Emit(60)
					task.delay(2.5, function()
						burst:Destroy()
					end)
				end
				task.delay(5, function()
					smoke:Destroy()
				end)
			else
				smoke:Destroy()
			end
		end
	end

	local function setLamps(hurtIt, animated)
		local lamps = plazaLamps()
		table.sort(lamps, function(a, b)
			return lampBin(a) < lampBin(b)
		end)
		local k = 0
		for _, lamp in ipairs(lamps) do
			local bin = lampBin(lamp)
			if DEAD_LAMPS[bin] or bin == FLICKER_LAMP then
				local light = lamp:FindFirstChildOfClass("PointLight")
				if hurtIt and DEAD_LAMPS[bin] then
					hurt(lamp, { Material = Enum.Material.SmoothPlastic, Color = rgb(84, 78, 70) })
					if light then
						hurt(light, { Enabled = false })
					end
				elseif not hurtIt then
					k += 1
					local function on()
						heal(lamp, nil)
						if bin == FLICKER_LAMP then
							-- (la que parpadeaba pudo quedarse apagada)
							lamp.Material = Enum.Material.Neon
						end
						if light then
							heal(light, nil)
							light.Enabled = true
						end
					end
					if animated then
						task.delay(0.6 + k * 0.25, on)
					else
						on()
					end
				end
			end
		end
	end

	local function setFountain(hurtIt, animated)
		local water, emitters = fountainBits()
		for _, w in ipairs(water) do
			if hurtIt then
				hurt(w, { Transparency = 1 })
			else
				heal(w, animated and 2)
			end
		end
		for _, e in ipairs(emitters) do
			if hurtIt then
				hurt(e, { Enabled = false })
			else
				heal(e, nil)
			end
		end
	end

	------------------------------------------------------------------
	-- Pintar una etapa (sin efectos) y curar con efectos
	------------------------------------------------------------------
	local function mistCount(s)
		return math.max(0, (4 - s) * 2)
	end

	function api.set(s)
		stage = math.clamp(math.floor(s or 0), 0, 4)
		setFire(stage < 1, false)
		setLamps(stage < 1, false)
		setFountain(stage < 3, false)
		if stage < 2 and not planks then
			buildPlanks()
		elseif stage >= 2 then
			curePlanks(false)
		end
		for i, site in ipairs(MIST_SITES) do
			if i <= mistCount(stage) then
				if not (mist[i] and mist[i].group.Parent) then
					buildMist(i, site)
				end
			else
				cureMist(mist[i], false)
				mist[i] = nil
			end
		end
	end

	-- Cura de `from` a `to`, etapa a etapa, con su frase y sus efectos.
	function api.celebrate(from, to, opts)
		opts = opts or {}
		api.set(from)
		for s = from + 1, to do
			stage = s
			if opts.toast and opts.steps and opts.steps[s] then
				opts.toast(opts.steps[s])
			end
			if opts.sound then
				pcall(opts.sound)
			end
			if s == 1 then
				setFire(false, true)
				setLamps(false, true)
			elseif s == 2 then
				curePlanks(true)
			elseif s == 3 then
				setFountain(false, true)
			end
			for i = mistCount(s) + 1, mistCount(s - 1) do
				cureMist(mist[i], true)
				mist[i] = nil
			end
			if s < to then
				task.wait(3.6)
			end
		end
	end

	-- La vida: la bruma respira y la farola rota parpadea. Cada 3 s se
	-- vuelve a pintar la etapa (el streaming puede traer piezas nuevas).
	local clock = 0
	local conn
	conn = RunService.Heartbeat:Connect(function(dt)
		if not folder.Parent then
			conn:Disconnect()
			return
		end
		local t = os.clock()
		for _, m in pairs(mist) do
			if not m.dying and m.group.Parent then
				for _, c in ipairs(m.cubes) do
					c.part.CFrame = c.base * CFrame.new(0, math.sin(t * 0.7 + c.phase) * 0.22, 0) * CFrame.Angles(0, t * c.spin, 0)
				end
			end
		end
		if stage < 1 and math.random() < dt * 2.5 then
			for _, lamp in ipairs(plazaLamps()) do
				if lampBin(lamp) == FLICKER_LAMP then
					local light = lamp:FindFirstChildOfClass("PointLight")
					local off = math.random() < 0.5
					lamp.Material = off and Enum.Material.SmoothPlastic or Enum.Material.Neon
					if light then
						light.Enabled = not off
					end
				end
			end
		end
		clock += dt
		if clock > 3 then
			clock = 0
			setFire(stage < 1, false)
			setLamps(stage < 1, false)
			setFountain(stage < 3, false)
		end
	end)

	return api
end

return CampRestore
