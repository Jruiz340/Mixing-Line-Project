--!nonstrict
--[[
	LineSkins / Runtime
	-------------------
	Instancia viva de una skin: construye el modelo, anima los huesos cada
	frame, suaviza los giros de 90°, deja decoraciones en el camino y hace la
	animación de muerte (la skin se rompe en pedazos).

	Uso típico (LocalScript):
		local skin = LineSkins.create("oso_explorador", { parent = workspace, scale = 1 })
		RunService.RenderStepped:Connect(function(dt)
			skin:update(dt, cabezaDeLaLinea.CFrame)
		end)
]]

local Builder = require(script.Parent.Builder)

local CF = CFrame.new
local V3 = Vector3.new
local exp, abs, clamp = math.exp, math.abs, math.clamp
local MOVE_MODE = Enum.BulkMoveMode.FireCFrameChanged

local function wrap(a)
	a = (a + math.pi) % (2 * math.pi)
	return a - math.pi
end

local function smooth(k, dt)
	return 1 - exp(-k * dt)
end

---------------------------------------------------------------- Rig

local Rig = {}
Rig.__index = Rig

function Rig.new(b, debug)
	local self = setmetatable({}, Rig)
	self.bones = b.bones
	self.boneIndex = b.boneIndex
	self.parts = b.parts
	self.refs = b.refs
	self.pose = {}
	self.stretch = {}
	self.world = table.create(#b.bones)
	self.stretchIdx = {}
	self.partList = table.create(#b.parts)
	self.cfList = table.create(#b.parts)
	self.debug = debug
	for i, rec in ipairs(b.parts) do
		self.partList[i] = rec.inst
	end
	return self
end

function Rig:solve(rootCF, scale)
	local bones, world, pose = self.bones, self.world, self.pose
	if self.debug then
		for name in pairs(pose) do
			assert(self.boneIndex[name], "pose: hueso inexistente '" .. tostring(name) .. "'")
		end
		for name in pairs(self.stretch) do
			assert(self.boneIndex[name], "stretch: hueso inexistente '" .. tostring(name) .. "'")
		end
	end
	for i = 1, #bones do
		local bone = bones[i]
		local parentCF = bone.parent == 0 and rootCF or world[bone.parent]
		local w = parentCF * bone.rest
		local p = pose[bone.name]
		if p then
			if scale ~= 1 then
				p = CF(p.Position * scale) * p.Rotation
			end
			w = w * p
		end
		world[i] = w
	end
	local sIdx = self.stretchIdx
	table.clear(sIdx)
	for name, v in pairs(self.stretch) do
		sIdx[self.boneIndex[name]] = v
	end
	local parts, cfList = self.parts, self.cfList
	for j = 1, #parts do
		local rec = parts[j]
		local st = sIdx[rec.bone]
		if st then
			local sx = (rec.ax * st).Magnitude
			local sy = (rec.ay * st).Magnitude
			local sz = (rec.az * st).Magnitude
			local size
			if rec.shape == "Ball" then
				local u = (sx + sy + sz) / 3
				size = rec.size * u
			else
				size = V3(rec.size.X * sx, rec.size.Y * sy, rec.size.Z * sz)
			end
			local cur = rec.cur
			if not cur or abs(cur.X - size.X) + abs(cur.Y - size.Y) + abs(cur.Z - size.Z) > 1e-4 then
				rec.inst.Size = size
				rec.cur = size
			end
			cfList[j] = world[rec.bone] * (CF(rec.pos * st) * rec.rot)
		else
			if rec.cur then
				rec.inst.Size = rec.size
				rec.cur = nil
			end
			cfList[j] = world[rec.bone] * rec.cf
		end
	end
	if not self.bulk then
		-- fuera de un mundo (sin WorldRoot): asignación directa
		local list = self.partList
		for j = 1, #list do
			list[j].CFrame = cfList[j]
		end
	else
		-- workspace o el WorldModel de una vitrina (03/11/2026: antes la
		-- vitrina movía pieza a pieza y la tienda se trababa en el móvil)
		self.bulk:BulkMoveTo(self.partList, cfList, MOVE_MODE)
	end
end

---------------------------------------------------------------- FX

--[[ Objeto `fx` que recibe animate(pose, t, s, fx):
	fx:stretch(hueso, Vector3)   -> estira/aplasta las piezas de ese hueso
	fx:alpha(ref, transparencia) -> cambia transparencia de piezas
	fx:color(ref, Color3|"#hex") -> cambia color
	fx:emit(ref, n)              -> ráfaga de partículas
	fx:rate(ref, r)              -> partículas por segundo
	fx:light(ref, brillo)        -> brillo de luces
	fx:enable(ref, bool)         -> activa/desactiva emisores, luces, trails ]]
local Fx = {}
Fx.__index = Fx

function Fx.new(rig)
	return setmetatable({ rig = rig }, Fx)
end

function Fx:_list(ref)
	local list = self.rig.refs[ref]
	if not list and self.rig.debug then
		error("fx: referencia inexistente '" .. tostring(ref) .. "'")
	end
	return list
end

function Fx:stretch(bone, v)
	self.rig.stretch[bone] = v
end

function Fx:alpha(ref, a)
	local list = self:_list(ref)
	if not list then
		return
	end
	for _, o in ipairs(list) do
		if o:IsA("BasePart") and abs(o.Transparency - a) > 0.002 then
			o.Transparency = a
		end
	end
end

function Fx:color(ref, c)
	c = Builder.col(c)
	local list = self:_list(ref)
	if not list then
		return
	end
	for _, o in ipairs(list) do
		if o:IsA("BasePart") then
			o.Color = c
		elseif o:IsA("PointLight") then
			o.Color = c
		end
	end
end

function Fx:emit(ref, n)
	local list = self:_list(ref)
	if not list then
		return
	end
	for _, o in ipairs(list) do
		if o:IsA("ParticleEmitter") then
			o:Emit(n)
		end
	end
end

function Fx:rate(ref, r)
	local list = self:_list(ref)
	if not list then
		return
	end
	for _, o in ipairs(list) do
		if o:IsA("ParticleEmitter") and o.Rate ~= r then
			o.Rate = r
		end
	end
end

function Fx:light(ref, brightness)
	local list = self:_list(ref)
	if not list then
		return
	end
	for _, o in ipairs(list) do
		if o:IsA("PointLight") then
			o.Brightness = brightness
		end
	end
end

function Fx:enable(ref, on)
	local list = self:_list(ref)
	if not list then
		return
	end
	for _, o in ipairs(list) do
		if o:IsA("ParticleEmitter") or o:IsA("PointLight") or o:IsA("Trail") then
			if o.Enabled ~= on then
				o.Enabled = on
			end
		end
	end
end

---------------------------------------------------------------- Runtime

local Runtime = {}
Runtime.__index = Runtime
Runtime.Rig = Rig
Runtime.Fx = Fx

local DEFAULT_LINE = { color = "#ffffff", material = "SmoothPlastic", transparency = 0, reflectance = 0 }

--[[ opts:
	parent        Instance donde va el modelo (por defecto workspace)
	scale         ancho de la línea en studs (por defecto 1)
	turnSpeed     velocidad del giro visual suavizado (por defecto 22)
	refSpeed      velocidad (studs/s) a la que la skin "corre a tope" (por defecto 8 * scale)
	animPace      ritmo máximo de los ciclos de paso, en anchos de línea por segundo
	              (por defecto 3.2). Aunque la línea vaya muy rápido, las patas,
	              saltos y aleteos no pasan de este ritmo: se ven suaves, no frenéticos.
	animTime      velocidad del reloj de las animaciones (por defecto 0.8)
	decor         false para no dejar decoraciones en el camino
	maxDecor      decoraciones vivas simultáneas (por defecto 24)
	debug         true = valida nombres de huesos/refs (lento, solo para pruebas) ]]
function Runtime.new(def, opts)
	opts = opts or {}
	local self = setmetatable({}, Runtime)
	self.def = def
	self.opts = opts
	self.scale = opts.scale or 1
	local model = Instance.new("Model")
	model.Name = "LineSkin_" .. def.id
	self.model = model

	local b = Builder.new(self.scale, model)
	def.build(b)
	-- emisor genérico para la explosión al morir
	local line = def.line or DEFAULT_LINE
	-- estela plana sobre el suelo (sustituye al bloque clásico del rastro).
	-- Nace transparente y en punta detrás del personaje (sin corte recto),
	-- se vuelve visible enseguida y se desvanece al final. Es tenue a
	-- propósito para que se luzcan las huellas y partículas de cada skin.
	if def.estela ~= false and opts.estela ~= false then
		local e = def.estela or {}
		-- (12/11/2026) la estela no brilla nunca (efectos de luz fuera)
		local glow = false
		local op = e.opacity or 0.42 -- opacidad máxima (0 = invisible, 1 = sólida)
		local tr = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.08, 1 - op * 0.6),
			NumberSequenceKeypoint.new(0.22, 1 - op),
			NumberSequenceKeypoint.new(0.6, 1 - op * 0.7),
			NumberSequenceKeypoint.new(1, 1),
		})
		local ws = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.15),
			NumberSequenceKeypoint.new(0.2, 1),
			NumberSequenceKeypoint.new(0.7, 0.7),
			NumberSequenceKeypoint.new(1, 0.25),
		})
		b:collect("__estela", function()
			b:ribbon("root", CF(0, -0.488, 0.35), e.width or 0.55, {
				Lifetime = e.life or 0.9,
				Color = e.color or line.color,
				Transparency = tr,
				WidthScale = ws,
				LightEmission = glow and 0.5 or 0,
				LightInfluence = glow and 0.3 or 1,
			})
		end)
	end

	b:collect("__burst", function()
		b:emitter("root", CF(), "burst", { Color = { line.color, def.burstColor or line.color } })
	end)
	self.rig = Rig.new(b, opts.debug)
	self.fx = Fx.new(self.rig)
	self.partCount = b.count

	self.state = {
		t = 0,
		dt = 0,
		speed = 0,
		move = 0,
		dist = 0,
		turn = 0,
		turnDir = 1,
		turns = 0,
		lean = 0,
		air = false,
		airT = 0,
		landT = 10,
		dead = false,
		scale = self.scale,
	}
	self.decorDist = 0
	self.decorCount = 0
	self.decorLive = {}
	self.decorPool = {}
	self.decorFolder = nil

	model.Parent = opts.parent or workspace
	self.rig.bulk = model:FindFirstAncestorWhichIsA("WorldRoot") or false
	-- pose inicial para que no aparezca en el origen
	if def.init then
		def.init(self.fx, self.state)
	end
	return self
end

--[[ Llamar una vez por frame.
	headCF : CFrame de la cabeza de la línea (posición = centro del cubo de la línea)
	input  : tabla opcional
		direction  Vector3  dirección de avance (si no, se deduce del movimiento)
		speed      number   studs/s forzados (para vitrinas / tienda)
		airborne   boolean  si la línea está cayendo / en el aire ]]
function Runtime:update(dt, headCF, input)
	input = input or {}
	dt = clamp(dt, 0, 0.1)
	local s = self.state
	local scale = self.scale
	local pos = headCF.Position
	local last = self.lastPos or pos
	local delta = pos - last
	self.lastPos = pos
	local flat = V3(delta.X, 0, delta.Z)
	local flatLen = flat.Magnitude
	if flatLen > 12 * scale then -- teletransporte / respawn
		flat = V3()
		flatLen = 0
		delta = V3()
	end

	-- dirección
	local dir = input.direction
	if not dir then
		if flatLen > 1e-3 * scale then
			dir = flat / flatLen
		else
			dir = self.lastDir
			if not dir then
				local lv = headCF.LookVector
				dir = V3(lv.X, 0, lv.Z)
				if dir.Magnitude < 1e-3 then
					dir = V3(0, 0, -1)
				end
				dir = dir.Unit
			end
		end
	end
	self.lastDir = dir
	local targetYaw = math.atan2(-dir.X, -dir.Z)
	if self.targetYaw then
		local d = wrap(targetYaw - self.targetYaw)
		if abs(d) > 0.35 then
			s.turns += 1
			-- La reacción de giro (inclinarse, escupir fuego...) va APAGADA:
			-- con giros rápidos saturaba (el dueño, 03/11/2026). Solo correr,
			-- caer y el impulso. Se enciende con opts.turnReact = true.
			if self.opts.turnReact then
				s.turn = 1
				s.turnDir = d > 0 and 1 or -1
				if self.def.onTurn and not s.dead then
					self.def.onTurn(self.fx, s)
				end
			end
		end
	end
	self.targetYaw = targetYaw
	local yaw = self.yaw or targetYaw
	yaw += wrap(targetYaw - yaw) * smooth(self.opts.turnSpeed or 22, dt)
	self.yaw = yaw

	-- velocidad y distancia (en espacio unidad)
	local spd
	if input.speed then
		spd = input.speed / scale
	else
		spd = dt > 0 and (flatLen / scale) / dt or 0
	end
	s.speed += (spd - s.speed) * smooth(10, dt)
	local ref = (self.opts.refSpeed or 8 * scale) / scale
	s.move += (clamp(s.speed / ref, 0, 1) - s.move) * smooth(8, dt)
	-- distancia "de animación": crece con la velocidad pero con un tope suave,
	-- así los ciclos de paso no se aceleran de forma exagerada
	local pace = self.opts.animPace or 3.2
	s.dist += (spd * pace / (spd + pace)) * dt
	s.groundDist = (s.groundDist or 0) + spd * dt

	-- aire / aterrizaje
	local vy = dt > 0 and (delta.Y / scale) / dt or 0
	local air = input.airborne
	if air == nil then
		air = vy < -3
	end
	if air then
		s.airT += dt
	else
		if s.air then
			s.landT = 0
			if self.def.onLand and not s.dead then
				self.def.onLand(self.fx, s)
			end
		end
		s.airT = 0
		s.landT += dt
	end
	s.air = air

	s.turn = math.max(0, s.turn - dt * 3)
	s.lean += (s.turnDir * s.turn - s.lean) * smooth(12, dt)
	s.t += dt * (self.opts.animTime or 0.8)
	s.dt = dt

	local rootCF = CF(pos) * CFrame.Angles(0, yaw, 0)
	self.rootCF = rootCF
	if s.dead then
		self:_stepDeath(dt)
	elseif self.visible ~= false then
		local rig = self.rig
		table.clear(rig.pose)
		table.clear(rig.stretch)
		self.def.animate(rig.pose, s.t, s, self.fx)
		rig:solve(rootCF, scale)
	end

	if self.def.decor and self.opts.decor ~= false and not s.dead then
		self.decorDist += spd * dt
		if self.decorDist >= self.def.decor.every then
			self.decorDist = 0
			self:_dropDecor(rootCF)
		end
	end
	self:_stepDecor(dt)
end

-- Forzar una reacción de giro (opcional; los giros se detectan solos).
function Runtime:notifyTurn(dirSign)
	if not self.opts.turnReact then
		return -- apagada (ver update)
	end
	local s = self.state
	s.turn = 1
	s.turnDir = dirSign or s.turnDir
	if self.def.onTurn then
		self.def.onTurn(self.fx, s)
	end
end

---------------------------------------------------------------- decoraciones

function Runtime:_dropDecor(rootCF)
	local decor = self.def.decor
	self.decorCount += 1
	local variants = decor.variants or 1
	local v = (self.decorCount - 1) % variants + 1
	local maxLive = self.opts.maxDecor or decor.max or 24
	if not self.decorFolder then
		local f = Instance.new("Folder")
		f.Name = "LineSkinDecor_" .. self.def.id
		f.Parent = self.model.Parent
		self.decorFolder = f
	end
	local pool = self.decorPool[v]
	if not pool then
		pool = {}
		self.decorPool[v] = pool
	end
	local item
	-- reciclar una decoración libre de esa variante
	for _, it in ipairs(pool) do
		if not it.live then
			item = it
			break
		end
	end
	if not item then
		if #self.decorLive >= maxLive then
			-- reciclar la más vieja de la misma variante
			local oldest
			for _, it in ipairs(pool) do
				if not oldest or it.age > oldest.age then
					oldest = it
				end
			end
			item = oldest
		end
	end
	if not item then
		local b = Builder.new(self.scale, self.decorFolder)
		decor.build(b, v, self.decorCount)
		item = { rig = Rig.new(b, self.opts.debug), variant = v, age = 0, live = false }
		item.rig.bulk = self.rig.bulk
		item.fx = Fx.new(item.rig)
		table.insert(pool, item)
	end
	if not item.live then
		table.insert(self.decorLive, item)
	end
	item.live = true
	item.age = 0
	item.seed = self.decorCount
	-- las decoraciones se diseñan con y = +0.5 como superficie; se bajan al suelo (y = -0.5)
	item.cf = rootCF * CF(0, -(self.def.decor.lift or 1) * self.scale, 0)
	for _, rec in ipairs(item.rig.parts) do
		if not rec.hidden then
			rec.inst.Transparency = rec.alpha
		end
	end
	self:_poseDecor(item)
end

function Runtime:_poseDecor(item)
	local decor = self.def.decor
	local rig = item.rig
	table.clear(rig.pose)
	table.clear(rig.stretch)
	if decor.animate then
		decor.animate(rig.pose, item.age, item.seed, item.fx)
	end
	rig:solve(item.cf, self.scale)
end

function Runtime:_stepDecor(dt)
	local live = self.decorLive
	if #live == 0 then
		return
	end
	local decor = self.def.decor
	local life = decor.life or 3
	local fadeStart = life * 0.6
	for i = #live, 1, -1 do
		local item = live[i]
		item.age += dt
		if item.age >= life then
			item.live = false
			for _, rec in ipairs(item.rig.parts) do
				rec.inst.Transparency = 1
			end
			table.remove(live, i)
		else
			if decor.animate then
				self:_poseDecor(item)
			end
			if item.age > fadeStart then
				local f = (item.age - fadeStart) / (life - fadeStart)
				for _, rec in ipairs(item.rig.parts) do
					if not rec.hidden then
						rec.inst.Transparency = rec.alpha + (1 - rec.alpha) * f
					end
				end
			end
		end
	end
end

---------------------------------------------------------------- muerte

-- La skin estalla en pedazos (para cuando la línea choca o cae).
function Runtime:die()
	local s = self.state
	if s.dead then
		return
	end
	s.dead = true
	s.deathT = 0
	local rng = Random.new()
	local center = self.rootCF and self.rootCF.Position or V3()
	self.shards = {}
	for i, rec in ipairs(self.rig.parts) do
		if not rec.hidden then
			local cf = self.rig.cfList[i] or rec.inst.CFrame
			local away = cf.Position - center
			if away.Magnitude < 1e-3 then
				away = V3(rng:NextNumber(-1, 1), 0.5, rng:NextNumber(-1, 1))
			end
			local vel = away.Unit * rng:NextNumber(4, 10) * self.scale + V3(0, rng:NextNumber(4, 9) * self.scale, 0)
			local axis = V3(rng:NextNumber(-1, 1), rng:NextNumber(-1, 1), rng:NextNumber(-1, 1))
			if axis.Magnitude < 0.01 then
				axis = V3(0, 1, 0)
			end
			self.shards[#self.shards + 1] = {
				i = i,
				cf = cf,
				vel = vel,
				axis = axis.Unit,
				spin = rng:NextNumber(4, 14),
				a0 = rec.inst.Transparency,
			}
		end
	end
	for _, list in pairs(self.rig.refs) do
		for _, o in ipairs(list) do
			if o:IsA("ParticleEmitter") or o:IsA("Trail") then
				o.Enabled = false
			end
		end
	end
	self.fx:emit("__burst", 40)
	if self.def.onDeath then
		self.def.onDeath(self.fx, s)
	end
end

function Runtime:_stepDeath(dt)
	local s = self.state
	s.deathT += dt
	local g = 28 * self.scale
	local parts, cfs = {}, {}
	local fade = clamp((s.deathT - 0.35) / 0.9, 0, 1)
	for k, sh in ipairs(self.shards) do
		sh.vel -= V3(0, g * dt, 0)
		sh.vel *= (1 - math.min(dt * 1.5, 0.5))
		sh.cf = (sh.cf + sh.vel * dt) * CFrame.fromAxisAngle(sh.axis, sh.spin * dt)
		local rec = self.rig.parts[sh.i]
		parts[k] = rec.inst
		cfs[k] = sh.cf
		local a = sh.a0 + (1 - sh.a0) * fade
		if abs(rec.inst.Transparency - a) > 0.01 then
			rec.inst.Transparency = a
		end
	end
	if #parts > 0 then
		if not self.rig.bulk then
			for k = 1, #parts do
				parts[k].CFrame = cfs[k]
			end
		else
			self.rig.bulk:BulkMoveTo(parts, cfs, MOVE_MODE)
		end
	end
end

-- Recompone la skin tras morir (por ejemplo al reiniciar el nivel).
function Runtime:revive()
	local s = self.state
	s.dead = false
	s.deathT = 0
	self.shards = nil
	for _, rec in ipairs(self.rig.parts) do
		rec.inst.Transparency = rec.alpha
		if rec.cur then
			rec.inst.Size = rec.size
			rec.cur = nil
		end
	end
	for name, list in pairs(self.rig.refs) do
		if name ~= "__burst" then
			for _, o in ipairs(list) do
				if o:IsA("ParticleEmitter") then
					o.Enabled = true
				elseif o:IsA("Trail") then
					o:Clear() -- evita una raya larga al reaparecer en otro sitio
					o.Enabled = true
				end
			end
		end
	end
	self.yaw = nil
	self.targetYaw = nil
	self.lastPos = nil
	self.lastDir = nil
	if self.def.init then
		self.def.init(self.fx, s)
	end
end

---------------------------------------------------------------- utilidades

-- Aplica el estilo de la línea de esta skin a un segmento del rastro.
function Runtime:styleSegment(part)
	local line = self.def.line or DEFAULT_LINE
	part.Color = Builder.col(line.color)
	part.Material = Enum.Material[line.material or "SmoothPlastic"]
	part.Transparency = line.transparency or 0
	part.Reflectance = line.reflectance or 0
end

function Runtime:setVisible(on)
	self.visible = on
	self.model.Parent = on and (self.opts.parent or workspace) or nil
	if on then
		self.rig.bulk = self.model:FindFirstAncestorWhichIsA("WorldRoot") or false
	end
	if self.decorFolder then
		self.decorFolder.Parent = on and self.model.Parent or nil
	end
end

function Runtime:destroy()
	if self.decorFolder then
		self.decorFolder:Destroy()
	end
	self.model:Destroy()
end

return Runtime
