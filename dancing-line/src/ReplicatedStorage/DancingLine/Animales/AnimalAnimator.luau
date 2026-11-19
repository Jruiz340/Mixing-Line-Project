--[[
	AnimalAnimator (ModuleScript, CLIENTE)  ->  ReplicatedStorage/Animales/AnimalAnimator          · Mixing Line · pack de animaciones v1
	Reproduce los clips horneados de Clips/<especie> sobre el rig v2 de ConstruirAnimal escribiendo Motor6D.Transform
	en RunService.PreSimulation (sin Animator ni subidas de animaciones).

	Capas (de abajo a arriba):
	  1. BASE      bucle de locomoción / reposo (idle, caminar, trotar, correr, girar_*, echado, dormir…) con fundido cruzado
	               y ritmo ajustado a la velocidad real (velocidad del clip × ritmo = velocidad de la Raiz).
	  2. ACCION    clip puntual o en bucle encima de la base (feliz, comer_mano, echarse…). Sustituye SOLO los canales que toca,
	               con peso que entra y sale; encadena meta.siguiente (echarse -> echado).
	  3. ADITIVA   clips con meta.aditivo (menear_cola, jadear, rumiar, abanicar_orejas, cola_viva): se suman.
	  4. PROCEDURAL respiración, mirar (muelle crítico, yaw ±60 / pitch -30..+20), muelles de cola/orejas/alas por aceleración,
	               inclinación en curvas, parpadeo (escala de ojo_*/brillo_*), gestos al azar, rodar (rodadora/bolas).
	Gestor: LOD por distancia a la cámara (60 / 30 / 10 Hz / congelado), mueve todas las Raiz con workspace:BulkMoveTo.
	Cerebro autónomo opcional (pasear dentro de un área con semilla, idles aleatorios, idle→sentado→echado→dormir,
	despierta si un jugador se acerca). El servidor solo manda semilla + área.

	Uso mínimo:
	  local AA = require(ReplicatedStorage.Animales.AnimalAnimator)
	  local g = AA.gestor()                         -- conecta PreSimulation una vez
	  local a = g:agregar(modelo)                   -- modelo de ConstruirAnimal.construir
	  a:mover(cframeRaiz, velocidad, velGiroGrados) -- cada frame desde tu IA (o a:cerebro(area, semilla))
	  a:accion("feliz")                             -- reacción puntual
	Ver PLAN_ANIMACIONES.md.
]]
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local AA = {}
AA.__index = AA

local CLIPS_FOLDER: Instance = script.Parent:WaitForChild("Clips")

-- mismo orden que pack/_gen/anim_core.py EASES (índices 1..19 en los datos)
AA.EASES = { "Linear", "Constant", "Sine.InOut", "Sine.In", "Sine.Out", "Quad.InOut", "Quad.In", "Quad.Out",
	"Cubic.InOut", "Cubic.In", "Cubic.Out", "Quart.InOut", "Quart.In", "Quart.Out",
	"Back.InOut", "Back.In", "Back.Out", "Elastic.Out", "Bounce.Out" }

local CANALES = { "rx", "ry", "rz", "px", "py", "pz" }
local ORDEN = { "body", "neck", "head", "earL", "earR", "jaw", "jawL", "jawR", "tail", "tail2", "wingL", "wingR", "leg1", "leg2", "leg3", "leg4",
	-- (18/11/2026) golems (GolemsData): brazos, piernas, segundo par de brazos y criaturas
	"armL", "armR", "legL", "legR", "arm2L", "arm2R", "crit1", "crit2", "crit3", "crit4",
	-- (18/11/2026) personajes humanoides (PersonajesData): el pelo y las mariquitas
	"hair", "bugHair", "bug1", "bug2", "bug3", "bugSide" }
local PI = math.pi
local rad = math.rad
local clamp = math.clamp

-- LOD (studs a la cámara -> intervalo de actualización)
AA.LOD = { { 35, 0 }, { 70, 1 / 30 }, { 140, 1 / 10 } } -- más lejos: congelado
AA.DESPERTAR_RADIO = 12
AA.MIRAR_RADIO = 16

------------------------------------------------------------------ easing (fórmulas de TweenService:GetValue)
local function bounceOut(a)
	local n1, d1 = 7.5625, 2.75
	if a < 1 / d1 then
		return n1 * a * a
	elseif a < 2 / d1 then
		a -= 1.5 / d1
		return n1 * a * a + 0.75
	elseif a < 2.5 / d1 then
		a -= 2.25 / d1
		return n1 * a * a + 0.9375
	end
	a -= 2.625 / d1
	return n1 * a * a + 0.984375
end

local function potIO(a, n)
	if a < 0.5 then
		return 2 ^ (n - 1) * a ^ n
	end
	return 1 - (-2 * a + 2) ^ n / 2
end

local function ease(e: number, a: number): number
	if a <= 0 then return 0 end
	if a >= 1 then return 1 end
	if e == 1 then return a
	elseif e == 2 then return 0
	elseif e == 3 then return -(math.cos(PI * a) - 1) / 2
	elseif e == 4 then return 1 - math.cos(a * PI / 2)
	elseif e == 5 then return math.sin(a * PI / 2)
	elseif e == 6 then return potIO(a, 2)
	elseif e == 7 then return a * a
	elseif e == 8 then return 1 - (1 - a) ^ 2
	elseif e == 9 then return potIO(a, 3)
	elseif e == 10 then return a ^ 3
	elseif e == 11 then return 1 - (1 - a) ^ 3
	elseif e == 12 then return potIO(a, 4)
	elseif e == 13 then return a ^ 4
	elseif e == 14 then return 1 - (1 - a) ^ 4
	end
	local c1 = 1.70158
	local c3 = c1 + 1
	if e == 15 then
		local c2 = c1 * 1.525
		if a < 0.5 then
			return ((2 * a) ^ 2 * ((c2 + 1) * 2 * a - c2)) / 2
		end
		return ((2 * a - 2) ^ 2 * ((c2 + 1) * (a * 2 - 2) + c2) + 2) / 2
	elseif e == 16 then return c3 * a ^ 3 - c1 * a ^ 2
	elseif e == 17 then return 1 + c3 * (a - 1) ^ 3 + c1 * (a - 1) ^ 2
	elseif e == 18 then return 2 ^ (-10 * a) * math.sin((a * 10 - 0.75) * (2 * PI / 3)) + 1
	elseif e == 19 then return bounceOut(a)
	end
	return a
end
AA.ease = ease

------------------------------------------------------------------ carga de clips
-- clip = { nombre, dur, bucle, capa, meta, pistas = { {g, ci, t, v, e}... } }
local cache: { [string]: any } = {}

function AA.datos(especie: string): any
	local d = cache[especie]
	if d then return d end
	local mod = CLIPS_FOLDER:FindFirstChild(especie)
	assert(mod, "[AnimalAnimator] faltan clips de " .. especie)
	local src = require(mod :: ModuleScript) :: any
	local clips = {}
	for nombre, c in src.clips do
		if type(c) == "table" then
			local pistas = {}
			for g, chs in c.pistas do
				for ci, ch in CANALES do
					local tr = chs[ch]
					if tr then
						table.insert(pistas, { g = g, ci = ci, t = tr.t, v = tr.v, e = tr.e, n = #tr.t })
					end
				end
			end
			clips[nombre] = { nombre = nombre, dur = c.dur, bucle = c.bucle, capa = c.capa, meta = c.meta or {}, pistas = pistas }
		end
	end
	for nombre, c in src.clips do -- alias: ["idle"] = "flotar"
		if type(c) == "string" then clips[nombre] = clips[c] end
	end
	d = { especie = especie, arquetipo = src.arquetipo, ts = src.escalaTiempo or 1, idles = src.idles or {}, clips = clips }
	cache[especie] = d
	return d
end

local function valor(p, u: number, bucle: boolean): number
	local t, v, n = p.t, p.v, p.n
	if n == 1 then return v[1] end
	local t0, tl = t[1], t[n]
	if bucle then
		u = u % 1
		if u < t0 or u >= tl then
			local span = (1 - tl) + t0
			local a = if span > 1e-9 then ((u - tl) % 1) / span else 0
			local e = if p.e then p.e[n] else 1
			return v[n] + (v[1] - v[n]) * ease(e, a)
		end
	else
		if u <= t0 then return v[1] end
		if u >= tl then return v[n] end
	end
	local lo, hi = 1, n
	while hi - lo > 1 do
		local m = (lo + hi) // 2
		if t[m] <= u then lo = m else hi = m end
	end
	local a = (u - t[lo]) / (t[hi] - t[lo])
	local e = if p.e then p.e[lo] else 1
	return v[lo] + (v[hi] - v[lo]) * ease(e, a)
end
AA.valor = valor

-- suma w * clip(u) en pose (pose[g][ci]); si mascara, marca los canales tocados
local function acumular(pose, clip, u: number, w: number, mascara)
	for _, p in clip.pistas do
		local arr = pose[p.g]
		if arr then
			arr[p.ci] += w * valor(p, u, clip.bucle)
			if mascara then mascara[p.g][p.ci] = true end
		end
	end
end

------------------------------------------------------------------ muelles
local function muelle(w: number, z: number)
	return { x = 0, v = 0, w = w, z = z }
end
local function paso(m, obj: number, dt: number): number
	local a = m.w * m.w * (obj - m.x) - 2 * m.z * m.w * m.v
	m.v += a * dt
	m.x += m.v * dt
	return m.x
end

------------------------------------------------------------------ animador de un modelo
local RESPIRA = { dormir = "dormido", dormirse = "dormido", correr = "rapido", trotar = "rapido", montado_galope = "rapido", volar = "rapido" }
local LOCO = { idle = true, caminar = true, trotar = true, correr = true, girar_izq = true, girar_der = true }

function AA.nuevo(modelo: Model, opciones: any?)
	opciones = opciones or {}
	local especie = modelo:GetAttribute("Especie") :: string
	local self = setmetatable({}, AA)
	self.modelo = modelo
	self.raiz = modelo.PrimaryPart :: BasePart
	self.especie = especie
	self.d = AA.datos(especie)
	self.rng = Random.new(opciones.semilla or (#especie * 7919 + math.floor(os.clock() * 1000) % 1000))
	self.motores = {}
	self.pose, self.mascara, self.tmp = {}, {}, {}
	self.grupos = {}
	for _, g in ORDEN do
		local m = modelo:FindFirstChild("Motor_" .. g, true)
		if m then
			self.motores[g] = m
			table.insert(self.grupos, g)
			self.pose[g] = { 0, 0, 0, 0, 0, 0 }
			self.mascara[g] = { false, false, false, false, false, false }
			self.tmp[g] = { 0, 0, 0, 0, 0, 0 }
		end
	end
	local H = 2
	pcall(function() H = modelo:GetExtentsSize().Y end)
	self.H = H
	-- ojos para el parpadeo
	self.ojos = {}
	for _, p in modelo:GetDescendants() do
		if p:IsA("BasePart") and (p.Name:match("^ojo") or p.Name:match("^brillo")) then
			table.insert(self.ojos, { p = p, s = p.Size })
		end
	end
	-- estado
	self.base = { c = self.d.clips.idle, t = 0, ritmo = 1 }
	self.basePrev = nil
	self.fundido, self.fundidoT = 0.3, 1
	self.acc = nil -- { c, t, ritmo, peso, saliendo, fundido }
	self.aditivos = {} -- nombre -> { c, t, peso, objetivo }
	self.velocidad, self.giro = 0, 0
	-- (Mixing Line) el tamaño al que se construyó: los clips van en studs del modelo base
	self.esc = (modelo:GetAttribute("Escala") :: number?) or 1
	self.cf = self.raiz.CFrame
	self.mirarA = nil :: Vector3?
	self.rodado = 0
	-- procedural
	self.t = 0
	self.fase = self.rng:NextNumber()
	self.m = {
		tail_rx = muelle(12, 0.35), tail_ry = muelle(12, 0.35), tail2_rx = muelle(12, 0.35), tail2_ry = muelle(12, 0.35),
		earL = muelle(12, 0.35), earR = muelle(12, 0.35), wingL = muelle(12, 0.35), wingR = muelle(12, 0.35),
		bank = muelle(6, 1), lookY = muelle(9, 1), lookP = muelle(9, 1), wLook = muelle(4, 1),
	}
	self.prevPy, self.prevV = 0, 0
	self.parpadeo = self.rng:NextNumber(1.5, 4)
	self.gesto = self.rng:NextNumber(2, 5)
	self.cerrado = false
	self.acumDt = 0
	return self
end

-- cambia el clip base con fundido cruzado
function AA:base_(nombre: string, fundido: number?)
	local c = self.d.clips[nombre]
	if not c or c == self.base.c then return end
	self.basePrev = self.base
	self.base = { c = c, t = 0, ritmo = 1 }
	-- arranca en la misma fase de ciclo si ambos son marchas (evita saltos de pies)
	if self.basePrev and self.basePrev.c.meta.velocidad and c.meta.velocidad then
		self.base.t = (self.basePrev.t / self.basePrev.c.dur) * c.dur
	end
	self.fundido, self.fundidoT = fundido or 0.3, 0
end

-- reproduce una acción encima de la base. op: { fundido, ritmo, bucle (forzar), alTerminar(fn) }
function AA:accion(nombre: string, op: any?)
	op = op or {}
	local c = self.d.clips[nombre]
	if not c then return false end
	if c.meta.aditivo then
		self:aditivo(nombre, 1)
		return true
	end
	self.acc = { c = c, t = 0, ritmo = op.ritmo or 1, peso = (self.acc and self.acc.peso) or 0, saliendo = false,
		fundido = op.fundido or 0.2, alTerminar = op.alTerminar, mantener = op.mantener }
	-- (Mixing Line) "dormido" solo mientras duerme: se quitaba únicamente en
	-- el cerebro autónomo, y con la IA de LobbyFauna se quedaba puesto (andaba
	-- con los ojos cerrados)
	self.dormido = (nombre == "dormir" or nombre == "dormirse") and self.dormido or false
	return true
end

function AA:detenerAccion(fundido: number?)
	self.dormido = false
	if self.acc then
		self.acc.saliendo = true
		self.acc.fundido = fundido or 0.25
	end
end

function AA:aditivo(nombre: string, peso: number)
	local c = self.d.clips[nombre]
	if not c then return end
	local a = self.aditivos[nombre]
	if not a then
		a = { c = c, t = 0, peso = 0, objetivo = peso }
		self.aditivos[nombre] = a
	end
	a.objetivo = peso
end

function AA:tiene(nombre: string): boolean
	return self.d.clips[nombre] ~= nil
end

-- baile sincronizado: bpm de la canción; el clip 'bailar' dura 2 tiempos a 120 bpm
function AA:bailar(bpm: number?)
	local c = self.d.clips.bailar
	if not c then return end
	local b = c.meta.bpm or 120
	self:accion("bailar", { ritmo = (bpm or b) / b, mantener = true })
end

-- la IA externa (LobbyFauna) dice dónde está y a qué velocidad va; el animador elige y ajusta la marcha
function AA:mover(cf: CFrame, velocidad: number, giroGradosSeg: number?)
	self.cf = cf
	-- (Mixing Line) en studs del modelo base: un animal el doble de grande da
	-- pasos el doble de largos, así no patina
	self.velocidad = velocidad / (self.esc or 1)
	self.giro = giroGradosSeg or 0
end

function AA:mirar(punto: Vector3?)
	self.mirarA = punto
end

-- elige la base según la velocidad (marchas con ritmo ajustado: no patinan hasta ×2)
function AA:elegirBase()
	local cl = self.d.clips
	if self.estadoReposo then return end
	local v = self.velocidad
	local montado = self.montado
	local walk = cl[montado and "montado_caminar" or "caminar"]
	local trot = cl[montado and "montado_trote" or "trotar"]
	local run = cl[montado and "montado_galope" or "correr"]
	local vw = walk and walk.meta.velocidad or 1
	if v < 0.15 then
		if math.abs(self.giro) > 25 and cl.girar_izq then
			self:base_(self.giro > 0 and "girar_izq" or "girar_der", 0.25)
			self.base.ritmo = clamp(math.abs(self.giro) / math.max(1, math.abs(self.base.c.meta.giro or 60)), 0.5, 1.6)
		else
			self:base_(self.medio == "agua" and cl.flotar and "flotar" or "idle", 0.35)
			self.base.ritmo = 1
		end
		return
	end
	local c = walk
	if run and v > vw * 1.6 then
		local vt = trot and trot.meta.velocidad or 0
		c = (trot and v < (vt + (run.meta.velocidad or vt)) * 0.5) and trot or run
	end
	if self.medio == "agua" and cl.nadar then c = cl.nadar end
	if self.medio == "aire" and cl.volar then c = (self.planear and cl.planear) or cl.volar end
	if c then
		self:base_(c.nombre, 0.3)
		local vc = c.meta.velocidad
		self.base.ritmo = if vc and vc > 0 then clamp(v / vc, 0.5, 2) else 1
	end
end

------------------------------------------------------------------ evaluación
function AA:evaluar(dt: number)
	local pose, mask = self.pose, self.mascara
	for _, g in self.grupos do
		local a, m = pose[g], mask[g]
		for i = 1, 6 do a[i] = 0; m[i] = false end
	end
	-- 1. base (+ fundido cruzado)
	local b = self.base
	b.t += dt * b.ritmo
	local wB = 1
	if self.basePrev and self.fundidoT < self.fundido then
		self.fundidoT += dt
		local x = clamp(self.fundidoT / self.fundido, 0, 1)
		wB = x * x * (3 - 2 * x)
		local p = self.basePrev
		p.t += dt * p.ritmo
		acumular(pose, p.c, p.t / p.c.dur, 1 - wB, nil)
	else
		self.basePrev = nil
	end
	acumular(pose, b.c, b.t / b.c.dur, wB, nil)
	-- 2. acción
	local ac = self.acc
	if ac then
		ac.t += dt * ac.ritmo
		local c = ac.c
		local u = ac.t / c.dur
		if not c.bucle and u >= 1 and not ac.saliendo then
			local sig = c.meta.siguiente
			if sig and self.d.clips[sig] and not LOCO[sig] then
				local nueva = self.d.clips[sig]
				self.acc = { c = nueva, t = 0, ritmo = 1, peso = ac.peso, saliendo = false, fundido = 0.15, alTerminar = ac.alTerminar, mantener = true }
				ac = self.acc
				c, u = nueva, 0
				if sig == "dormir" then self.dormido = true end
			elseif not ac.mantener then
				ac.saliendo = true
				ac.fundido = 0.25
			end
		end
		if ac.saliendo then
			ac.peso -= dt / ac.fundido
		else
			ac.peso = math.min(1, ac.peso + dt / ac.fundido)
		end
		if ac.peso <= 0 then
			local f = ac.alTerminar
			self.acc = nil
			if f then task.spawn(f) end
		else
			local tmp = self.tmp
			for _, g in self.grupos do
				local t_ = tmp[g]
				for i = 1, 6 do t_[i] = 0 end
			end
			acumular(tmp, c, if c.bucle then u else math.min(u, 1), 1, mask)
			local w = ac.peso
			w = w * w * (3 - 2 * w)
			for _, g in self.grupos do
				local a, t_, m = pose[g], tmp[g], mask[g]
				for i = 1, 6 do
					if m[i] then a[i] += (t_[i] - a[i]) * w end
				end
			end
		end
	end
	-- 3. aditivos
	for nombre, a in self.aditivos do
		a.peso += clamp(a.objetivo - a.peso, -dt * 4, dt * 4)
		a.t += dt
		if a.peso <= 0.001 and a.objetivo <= 0 then
			self.aditivos[nombre] = nil
		else
			acumular(pose, a.c, a.t / a.c.dur, a.peso, nil)
		end
	end
end

------------------------------------------------------------------ capa procedural (misma lógica que pack/_gen/secuencia.py)
function AA:procedural(dt: number)
	local pose = self.pose
	local nombreBase = self.acc and self.acc.c.nombre or self.base.c.nombre
	local st = RESPIRA[nombreBase] or (self.dormido and "dormido") or "normal"
	self.t += dt
	local function suma(g, i, v)
		local a = pose[g]
		if a then a[i] += v end
	end
	if self.especie ~= "rodadora" then
		local T = clamp(2.7 * self.d.ts, 1.1, 4) * (if st == "dormido" then 1.6 elseif st == "rapido" then 0.45 else 1)
		local A = math.min(0.03, 0.006 * self.H) * (if st == "dormido" then 1.7 elseif st == "rapido" then 1.3 else 1)
		local ph = 2 * PI * (self.t / T + self.fase)
		suma("body", 5, A * math.sin(ph))
		suma("body", 1, 0.5 * math.sin(ph - 0.3))
		suma(pose.neck and "neck" or "head", 1, -0.6 * math.sin(ph - 0.9))
	end
	-- aceleración vertical del cuerpo -> muelles
	local py = pose.body and pose.body[5] or 0
	local v = (py - self.prevPy) / math.max(dt, 1e-4)
	local acc = clamp((v - self.prevV) / math.max(dt, 1e-4), -60, 60)
	self.prevPy, self.prevV = py, v
	self.gesto -= dt
	if self.gesto <= 0 then
		self.gesto = self.rng:NextNumber(2, 7)
		local ks = { "earL", "earR", "tail_ry", "earL" }
		local k = ks[self.rng:NextInteger(1, 4)]
		self.m[k].v += (self.rng:NextNumber() < 0.5 and -1 or 1) * self.rng:NextNumber(250, 420)
	end
	local m, yr = self.m, self.giro
	suma("tail", 1, paso(m.tail_rx, -0.35 * acc, dt))
	suma("tail", 2, paso(m.tail_ry, -0.06 * yr, dt))
	suma("tail2", 2, paso(m.tail2_ry, m.tail_ry.x * 1.2 - 0.05 * yr, dt))
	suma("tail2", 1, paso(m.tail2_rx, -0.25 * acc, dt))
	suma("earL", 3, paso(m.earL, -0.25 * acc, dt))
	suma("earR", 3, paso(m.earR, 0.25 * acc, dt))
	suma("wingL", 3, paso(m.wingL, 0.15 * acc, dt))
	suma("wingR", 3, paso(m.wingR, -0.15 * acc, dt))
	local lat = rad(yr) * self.velocidad
	suma("body", 3, paso(m.bank, clamp(math.deg(math.atan(lat / 30)), -12, 12), dt))
	-- mirar
	local quiere = self.mirarA ~= nil and not self.dormido and pose.head ~= nil and self.especie ~= "rodadora"
	local peso = if quiere then (if self.velocidad > 0.3 then 0.25 else 1) else 0
	if self.acc and self.acc.c.capa == "accion" and not self.acc.c.nombre:match("^mirar") then peso *= 0.3 end
	local w = paso(m.wLook, peso, dt)
	local yaw, pit = 0, 0
	if quiere then
		local hp = self.motores.head.Part1.Position
		local d = self.cf:VectorToObjectSpace((self.mirarA :: Vector3) - hp)
		yaw = clamp(math.deg(math.atan2(-d.X, -d.Z)), -60, 60)
		pit = clamp(math.deg(math.atan2(d.Y, math.sqrt(d.X * d.X + d.Z * d.Z))), -30, 20)
	end
	local ly, lp = paso(m.lookY, yaw * w, dt), paso(m.lookP, pit * w, dt)
	if pose.neck then
		suma("neck", 2, ly * 0.4); suma("head", 2, ly * 0.6)
	else
		suma("head", 2, ly)
	end
	suma("head", 1, lp)
	-- rodar (rodadora, erizo/armadillo en bola)
	local r = self.base.c.meta.rodar
	if r then
		self.rodado += self.velocidad * dt / r
		suma("body", 1, -math.deg(self.rodado))
	end
	-- parpadeo
	self.parpadeo -= dt
	local cerrar = self.dormido or self.parpadeo < 0.12
	if self.parpadeo <= 0 then self.parpadeo = self.rng:NextNumber(3, 6) end
	if cerrar ~= self.cerrado then
		self.cerrado = cerrar
		for _, o in self.ojos do
			o.p.Size = if cerrar then Vector3.new(o.s.X, o.s.Y * 0.15, o.s.Z) else o.s
		end
	end
end

function AA:escribir()
	for g, mo in self.motores do
		local a = self.pose[g]
		local e = self.esc or 1
		mo.Transform = CFrame.new(a[4] * e, a[5] * e, a[6] * e) * CFrame.fromEulerAnglesXYZ(rad(a[1]), rad(a[2]), rad(a[3]))
	end
end

function AA:paso(dt: number, conProcedural: boolean)
	if self.cerebroOn then self:pensar(dt) end
	self:elegirBase()
	self:evaluar(dt)
	if conProcedural then
		self:procedural(dt)
	elseif self.cerrado and not self.dormido then
		-- (Mixing Line) de lejos no se parpadea: si se alejó con los ojos
		-- cerrados, se le abren (si no, se quedaban casi invisibles hasta
		-- tenerlo delante)
		self.cerrado = false
		for _, o in self.ojos do
			o.p.Size = o.s
		end
	end
	self:escribir()
end

------------------------------------------------------------------ cerebro autónomo (test place / animales sin IA propia)
-- area = { centro = Vector3, radio = number, medio = "tierra"|"agua"|"aire" }
function AA:cerebro(area: any, semilla: number)
	self.cerebroOn = true
	self.area = area
	self.medio = area.medio
	self.rng = Random.new(semilla)
	self.yaw = self.rng:NextNumber(0, 2 * PI)
	local ang, r = self.rng:NextNumber(0, 2 * PI), math.sqrt(self.rng:NextNumber()) * area.radio
	self.pos = area.centro + Vector3.new(math.cos(ang) * r, 0, math.sin(ang) * r)
	self.plan = "idle"
	self.planHasta = self.rng:NextNumber(2, 6)
	self.quieto = 0
	self.proxIdle = self.rng:NextNumber(4, 9)
	self.estadoReposo = nil
end

local function jugadorCerca(pos: Vector3): (Vector3?, number)
	local best, bd = nil, math.huge
	for _, pl in Players:GetPlayers() do
		local ch = pl.Character
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart") :: BasePart?
		if hrp then
			local d = (hrp.Position - pos).Magnitude
			if d < bd then best, bd = hrp.Position, d end
		end
	end
	return best, bd
end

function AA:reposo(paso_: string)
	-- idle -> sentarse/echarse -> dormirse ; y vuelta
	self.estadoReposo = paso_
	self:accion(paso_, { mantener = true })
end

function AA:pensar(dt: number)
	local cl = self.d.clips
	self.planHasta -= dt
	local jp, jd = jugadorCerca(self.pos)
	self:mirar(if jd < AA.MIRAR_RADIO then jp else nil)
	-- despertar si alguien se acerca
	if self.estadoReposo and jd < AA.DESPERTAR_RADIO then
		local fin = if self.dormido then "despertar" elseif self.estadoReposo == "sentarse" then "levantarse_sentado" else "levantarse"
		self.dormido = false
		if self.estadoReposo ~= "despertando" then
			self.estadoReposo = "despertando"
			self:accion(fin, { alTerminar = function()
				if cl.levantarse and fin == "despertar" then
					self:accion("levantarse", { alTerminar = function() self.estadoReposo = nil end })
				else
					self.estadoReposo = nil
				end
			end })
		end
		return
	end
	if self.estadoReposo then
		-- avanza la escalera de descanso
		self.quieto += dt
		if self.estadoReposo == "sentarse" and self.quieto > 10 and cl.echarse then
			self.quieto = 0; self:reposo("echarse")
		elseif self.estadoReposo == "echarse" and self.quieto > 14 and cl.dormirse then
			self.quieto = 0; self:reposo("dormirse")
		end
		self.velocidad = 0
	elseif self.plan == "idle" then
		self.velocidad, self.giro = 0, 0
		self.quieto += dt
		self.proxIdle -= dt
		if self.proxIdle <= 0 and not self.acc then
			local pool = self.d.idles
			if #pool > 0 then
				local n = pool[self.rng:NextInteger(1, #pool)]
				if n == self.ultimoIdle and #pool > 1 then n = pool[(table.find(pool, n) :: number) % #pool + 1] end
				self.ultimoIdle = n
				self:accion(n)
			end
			self.proxIdle = self.rng:NextNumber(4, 10)
		end
		if self.quieto > 18 and jd > AA.DESPERTAR_RADIO * 1.5 and self.rng:NextNumber() < dt * 0.05 then
			self.quieto = 0
			self:reposo(if cl.sentarse and self.rng:NextNumber() < 0.6 then "sentarse" else "echarse")
		elseif self.planHasta <= 0 then
			local ang, r = self.rng:NextNumber(0, 2 * PI), math.sqrt(self.rng:NextNumber()) * self.area.radio
			self.meta = self.area.centro + Vector3.new(math.cos(ang) * r, 0, math.sin(ang) * r)
			self.plan = "ir"
			local walk = cl.caminar and cl.caminar.meta.velocidad or 1
			local run = cl.correr and cl.correr.meta.velocidad or walk
			self.velObj = if self.rng:NextNumber() < 0.2 then run else walk
			self.quieto = 0
		end
	else -- ir
		local d = self.meta - self.pos
		d = Vector3.new(d.X, 0, d.Z)
		if d.Magnitude < 0.6 then
			self.plan = "idle"
			self.planHasta = self.rng:NextNumber(4, 12)
		else
			local deseado = math.atan2(-d.X, -d.Z)
			local diff = (deseado - self.yaw + PI) % (2 * PI) - PI
			local maxG = rad(if self.d.arquetipo == "montura" then 70 else 140)
			local g = clamp(diff, -maxG * dt, maxG * dt)
			self.yaw += g
			self.giro = math.deg(g / math.max(dt, 1e-4))
			local alineado = math.abs(diff) < rad(35)
			local objetivo = if alineado then self.velObj else 0
			self.velocidad += clamp(objetivo - self.velocidad, -dt * 6, dt * 4)
			local fwd = Vector3.new(-math.sin(self.yaw), 0, -math.cos(self.yaw))
			self.pos += fwd * self.velocidad * dt
		end
	end
	local y = self.area.centro.Y
	self.cf = CFrame.new(self.pos.X, y, self.pos.Z) * CFrame.Angles(0, self.yaw, 0)
end

------------------------------------------------------------------ gestor (PreSimulation + LOD + BulkMoveTo)
local Gestor = {}
Gestor.__index = Gestor

function AA.gestor()
	local g = setmetatable({ lista = {}, partes = {}, cfs = {} }, Gestor)
	g.con = RunService.PreSimulation:Connect(function(dt)
		g:paso(math.min(dt, 0.1))
	end)
	return g
end

function Gestor:agregar(modelo: Model, opciones: any?)
	local a = AA.nuevo(modelo, opciones)
	table.insert(self.lista, a)
	return a
end

function Gestor:quitar(a)
	local i = table.find(self.lista, a)
	if i then table.remove(self.lista, i) end
end

function Gestor:paso(dt: number)
	local cam = workspace.CurrentCamera
	local ojo = cam and cam.CFrame.Position or Vector3.zero
	local partes, cfs = self.partes, self.cfs
	table.clear(partes); table.clear(cfs)
	for _, a in self.lista do
		local d = (a.cf.Position - ojo).Magnitude
		local intervalo = nil
		for _, l in AA.LOD do
			if d < l[1] then intervalo = l[2]; break end
		end
		if intervalo then
			a.acumDt += dt
			if a.acumDt >= intervalo then
				local paso_ = a.acumDt
				a.acumDt = 0
				a:paso(paso_, d < AA.LOD[2][1])
				if a.raiz.CFrame ~= a.cf then
					table.insert(partes, a.raiz)
					table.insert(cfs, a.cf)
				end
			end
		elseif a.cerebroOn then
			a:pensar(dt) -- congelado: sigue pensando (posición) sin animar
		end
	end
	if #partes > 0 then
		workspace:BulkMoveTo(partes, cfs, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

function Gestor:destruir()
	if self.con then self.con:Disconnect() end
	self.lista = {}
end

------------------------------------------------------------------ población desde semilla + área (lo único que manda el servidor)
-- especies = { {"vaca", 4}, {"gallina", 2} }, area = { centro, radio, medio }
function AA.poblar(gestor, especies: { any }, semilla: number, area: any, carpeta: Instance)
	local CA = require(script.Parent:WaitForChild("ConstruirAnimal")) :: any
	local out = {}
	local k = 0
	for _, e in especies do
		for _ = 1, e[2] do
			k += 1
			local m = CA.construir(e[1], CFrame.new(area.centro), carpeta)
			local a = gestor:agregar(m, { semilla = semilla * 131 + k })
			local ar = area
			local hv = m:GetAttribute("HoverHeight") :: number?
			local sw = m:GetAttribute("SwimDepth") :: number?
			if hv then ar = { centro = area.centro + Vector3.new(0, hv, 0), radio = area.radio, medio = "aire" } end
			if sw then ar = { centro = area.centro - Vector3.new(0, sw, 0), radio = area.radio, medio = "agua" } end
			a:cerebro(ar, semilla * 7 + k)
			table.insert(out, a)
		end
	end
	return out
end

------------------------------------------------------------------ mapa de acciones de LobbyFauna -> clips (ver PLAN)
AA.ACCIONES_LOBBY = {
	sit = { "sentarse", "echarse" }, lie = { "echarse" }, sleep = { "dormirse", "echarse" }, eat = { "comer" },
	howl = { "aullar", "rugir", "balar" }, roll = { "revolcarse", "rodar_espalda", "idle_sacudir" }, stand = { "pararse", "vigilar", "encabritarse" },
	sniff = { "idle_olfatear", "hozar", "comer" }, peck = { "comer" }, chew = { "rumiar", "comer" }, spray = { "trompeta" },
	clap = { "aplaudir", "feliz" }, roar = { "rugir", "trompeta" }, scratch = { "idle_rascarse", "idle_rascar", "idle_sacudir" },
	jump = { "feliz" }, pounce = { "abalanzarse", "feliz" }, pushup = { "flexiones" }, flap = { "idle_aletear", "idle_revoloteo" },
	flapEars = { "abanicar_orejas", "idle_orejas" }, look = { "idle_mirar", "mirar_jugador" },
}
function AA:accionLobby(kind: string): boolean
	for _, n in AA.ACCIONES_LOBBY[kind] or {} do
		if self.d.clips[n] then
			return self:accion(n, { mantener = (kind == "sit" or kind == "lie" or kind == "sleep") })
		end
	end
	return false
end

return AA
