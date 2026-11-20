--[[
	CombaJuego (ModuleScript, CLIENTE) · La Comba de los Golems — controlador de partida.
	Sustituye a BALDOSAS LOCAS dentro de LobbyMinigames: mismo id "tiles", misma posición (Lobby.minigameAt("tiles")),
	mismo cobro (ClaimMinigame -> Minigames.claimGame: espera de 30 s y tope diario de 200 notas intactos; el servidor
	además recorta el score con CombaServidor.scoreMaximo).

	  local Comba = require(ReplicatedStorage.Minijuegos.Comba.CombaJuego)
	  local juego = Comba.nuevo({
	      zona = zonaModel, settings = settings,                          -- settings.offset de Calibrate (latencia de audio)
	      claim = function(score) claim("tiles", score, "LA COMBA DE LOS GOLEMS") end,
	      sonar = function(clave) ... end,                                 -- SonidosCombaConfig.JUEGO[clave]
	      musica = function(clave, velocidad) ... end,                     -- clave nil = parar; velocidad = PlaybackSpeed
	      ui = controladorUI,                                              -- construye CombaUIConfig.Pantallas (ver métodos abajo)
	      alTerminar = function() self.current = nil end,
	  })
	  juego:abrirMenu()      -- al acercarse / pisar la alfombra (el servidor apunta al pisar PadEntrada)
	  juego:unirse()         -- botón "¡Me apunto!"
	  juego:salir()          -- botón X / alejarse

	Métodos que usa del controlador de UI (ctx.ui):
	  mostrar(pantalla, datos) / ocultar(pantalla) · pantalla: "menu" | "reglas" | "cuenta" | "hud" | "eliminado" | "resultados"
	  anim(id, claveAnim, datos?) · cola(lista, queda, record) · compas(tipos[8], activa) · supervivientes(vivos, total)
	  dial(saltos, segmentos 0..8, bpm) · aviso("silencio" | "doble" | "tempo" | nil, datos?)
	El salto es el NATIVO de Roblox (Espacio, A del mando o el botón de salto del móvil): no hay botón propio.
]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local base = script.Parent
local RC = require((base:FindFirstChild("RitmoCore") or (base.Parent :: Instance):WaitForChild("RitmoCore")) :: ModuleScript)  -- común a los 5 juegos
local P = require(base:WaitForChild("CombaPatrones"))
local VFX = require(base:WaitForChild("VFXComba"))
local CZ = require(base:WaitForChild("ConstruirZonaComba"))
local Animales = ReplicatedStorage:WaitForChild("DancingLine"):WaitForChild("Animales")  -- (Mixing Line) todo vive en DancingLine
local PC = require(Animales:WaitForChild("PersonajesComba") :: ModuleScript) :: any

local C = {}
C.__index = C
C.EVAL_HZ = 15              -- juicio local (respuesta inmediata); el servidor manda
C.ANUNCIO_DOBLE = 2         -- golpes de antelación del cartel "¡Doble tiempo!"
C.ANUNCIO_SILENCIO = 1      -- golpes de antelación del aviso de silencio (cuenta roja + tic)

function C.nuevo(ctx: any)
	local self = setmetatable({}, C)
	self.ctx = ctx
	self.zona = ctx.zona
	self.yo = Players.LocalPlayer
	self.offset = math.clamp(ctx.settings and ctx.settings.offset or 0, 0, 0.3)
	self.conexiones = {}
	self.remoto = base:WaitForChild("CombaRemoto") :: RemoteEvent
	self.flujo = RC.Flujo.nuevo({
		menu = function() self:_menu() end,
		reglas = function() self:_ui("mostrar", "reglas") end,
		cuenta = function() end,          -- lo conduce el evento "inicio" del servidor
		juego = function() self:_ui("mostrar", "hud") end,
		resultados = function() end,
		salir = function(_, estado) self:_ui("ocultar", estado) end,
	})
	self:prepararPersonajes()
	self.cuerda = VFX.crearCuerda(self.zona)
	VFX.moverCuerda(self.cuerda, math.pi * 0.15)
	table.insert(self.conexiones, CZ.animarPendulos(self.zona, function() return if self.reloj then self.reloj:ahora() else os.clock() end,
		function() return if self.golpe then self.golpe.bpm else 100 end))
	table.insert(self.conexiones, self.remoto.OnClientEvent:Connect(function(tipo, datos) self:_red(tipo, datos) end))
	self.remoto:FireServer("estado")
	return self
end

function C:_ui(metodo: string, ...)
	local ui = self.ctx.ui
	if ui and ui[metodo] then ui[metodo](ui, ...) end
end
function C:_sonar(clave: string) if self.ctx.sonar then self.ctx.sonar(clave) end end
local function movil(): boolean return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled end

-- Personajes (una vez por zona): los dos golems en sus pedestales, Pita junto a la campana, Tito en la entrada.
function C:prepararPersonajes()
	if self.golems then return end
	local function cf(nombre)
		local a = CZ.ancla(self.zona, nombre)
		return if a then a.WorldCFrame else CFrame.new()
	end
	-- (Mixing Line, 19/11/2026, el dueño: "el golem gordo no está bien ubicado")
	-- su ancla estaba 1,85 studs fuera del centro de la tapa del pedestal y le
	-- quedaban los pies colgando del borde: se pone en el centro de la tapa
	local cfIzq = cf("PuntoGolem_Izq")
	local tapa = self.zona:FindFirstChild("Pedestal_Izq_Tapa", true)
	if tapa and tapa:IsA("BasePart") then
		cfIzq = cfIzq - cfIzq.Position + Vector3.new(tapa.Position.X, cfIzq.Position.Y, tapa.Position.Z)
	end
	local gI, aI = PC.crearGolem("cabrestante", cfIzq, self.zona)
	local gD, aD = PC.crearGolem("campanario", cf("PuntoGolem_Der"), self.zona)
	self.golems = { cabrestante = aI, campanario = aD }
	self.modelos = { cabrestante = gI, campanario = gD }
	self.pita, self.animPita = PC.crear("pita_cuentasaltos", cf("PuntoNPC_Arbitro"), self.zona)
	self.tito, self.animTito = PC.crear("tito_cordel", cf("PuntoNPC_Animador_Entrada"), self.zona)
	for _, a in self.golems do if a then a:base_("esperar", 0.2) end end
end

function C:_golems(fn: (any, string) -> ())
	for quien, a in self.golems or {} do if a then fn(a, quien) end end
end

-------------------------------------------------------------------------------- menú / cola
function C:_menu()
	if self.tito then PC.decir(self.tito, "tito_cordel", "invitar") end
	if self.animTito then self.animTito:accion("presentar") end
	self:_ui("mostrar", "menu", { cola = self.cola or {}, queda = self.queda, record = self.record })
end

function C:abrirMenu()
	local e = self.flujo.estado
	if e == "inactivo" or e == "resultados" then self.flujo:ir("menu") end
end
function C:verReglas() if self.flujo.estado == "menu" then self.flujo:ir("reglas") end end
function C:volverMenu() if self.flujo.estado == "reglas" then self.flujo:ir("menu") end end
function C:unirse()
	self.remoto:FireServer("unirse")
	VFX.disparar(self.zona, "entrada", { sonar = self.ctx.sonar })
end

-------------------------------------------------------------------------------- red
function C:_red(tipo: string, d: any)
	if tipo == "cola" then
		self.cola, self.queda, self.record = d.jugadores, d.queda, d.record
		self:_ui("cola", d.jugadores, d.queda, d.record)
	elseif tipo == "estado" then
		self.record = d.record
		if d.estado == "juego" and d.semilla then self:_espectar(d.semilla, d.t0, d.total, #d.vivos) end
	elseif tipo == "inicio" then
		self:_inicio(d)
	elseif tipo == "eliminado" then
		self:_eliminado(d)
	elseif tipo == "fin" then
		self:_fin(d)
	elseif tipo == "espera" then
		if self.flujo.estado == "inactivo" then return end
	end
end

-- alinea un RitmoCore.Reloj con el t0 del servidor (GetServerTimeNow es común a todos)
local function relojDesde(t0: number)
	local r = RC.Reloj.nuevo(P.BPM_INICIO)
	r:iniciar(t0 - workspace:GetServerTimeNow())
	return r
end

function C:_inicio(d: any)
	self.plan = P.generar(d.semilla)
	self.reloj = relojDesde(d.t0)
	self.total, self.vivos = #d.jugadores, #d.jugadores
	self.juego = false
	for _, j in d.jugadores do if j.id == self.yo.UserId then self.juego = true end end
	self.misSaltos, self.est, self.eliminado = {}, nil, false
	self.iGolpe, self.iPase = 0, 1
	CZ.marcador(self.zona, self.vivos, self.total)
	self:_ui("supervivientes", self.vivos, self.total)   -- (Mixing Line) "12 / 12 en pie" desde el principio
	self:_ui("vidas", P.VIDAS)
	self:_bucle()
	if not self.juego then return end
	-- jugador: intro de cámara (~4.6 s) y 3-2-1 al compás que acaba 1 tiempo antes de t0 (como RC.cuentaAtras)
	local e = self.flujo.estado
	if e == "reglas" then self.flujo:ir("menu")
	elseif e ~= "menu" then self.flujo.estado = "inactivo"; self.flujo:ir("menu") end
	self.flujo:ir("cuenta")
	self:_ui("mostrar", "cuenta")
	local cam = workspace.CurrentCamera
	if self.pita then PC.decir(self.pita, "pita_cuentasaltos", if self.total == 1 then "solo" else "bienvenida") end
	if self.tito then PC.decir(self.tito, "tito_cordel", "presentar") end
	VFX.recorrido(cam, self.zona, if movil() then "intro_movil" else "intro", function()
		VFX.recorrido(cam, self.zona, if movil() then "juego_movil" else "juego")
	end)
	self:_prepararSalto()
	task.spawn(function()
		local beat = 60 / P.BPM_INICIO
		for n = 3, 0, -1 do
			local tPaso = -(n + 1) * beat
			while self.reloj:ahora() < tPaso do task.wait() end
			self:_sonar(if n == 0 then "cuenta_ya" else "cuenta_" .. n)
			if n > 0 then self:_sonar("pita_contar") end
			if self.animPita and n == 3 then self.animPita:accion("cuenta_atras") end
			self:_ui("anim", "cuenta_numero", "cuenta_golpe", { texto = if n == 0 then "¡YA!" else tostring(n) })
		end
		self:_sonar("silbato_corto")
		if self.flujo.estado == "cuenta" then self.flujo:ir("juego") end
	end)
end

-- entra a mitad de ronda: sólo mira (cuerda, golems y marcador al compás)
function C:_espectar(semilla: number, t0: number, total: number, vivos: number)
	self.plan = P.generar(semilla)
	self.reloj = relojDesde(t0)
	self.total, self.vivos, self.juego = total, vivos, false
	self.iGolpe, self.iPase = 0, 1
	CZ.marcador(self.zona, vivos, total)
	self:_bucle()
end

-------------------------------------------------------------------------------- salto del jugador
function C:_humanoide(): Humanoid?
	local ch = self.yo.Character
	return ch and ch:FindFirstChildOfClass("Humanoid")
end

function C:_prepararSalto()
	local hum = self:_humanoide()
	if not hum then return end
	hum.UseJumpPower = false
	hum.JumpHeight = P.alturaSalto(P.BPM_INICIO, workspace.Gravity)
	if self.conSalto then self.conSalto:Disconnect() end
	-- el instante del DESPEGUE real (no el de la tecla): StateChanged -> Jumping
	self.conSalto = hum.StateChanged:Connect(function(_, nuevo)
		if nuevo == Enum.HumanoidStateType.Jumping then self:_salto() end
	end)
end

function C:_salto()
	if not (self.juego and not self.eliminado and self.reloj) then return end
	local t = self.reloj:ahora() - self.offset           -- lo que el jugador CREYÓ oír (igual que RC.Juez)
	if t < -0.5 then return end
	table.insert(self.misSaltos, t)
	self.remoto:FireServer("salto", t)
	local raiz = self.yo.Character and self.yo.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if raiz then VFX.disparar(self.zona, "salto", { pos = raiz.Position - Vector3.new(0, 3, 0), sonar = self.ctx.sonar }) end
end

-------------------------------------------------------------------------------- bucle por frame
function C:_bucle()
	if self.conBucle then self.conBucle:Disconnect() end
	local ultimaEval = 0
	self.conBucle = RunService.RenderStepped:Connect(function()
		if not (self.plan and self.reloj) then return end
		local t = self.reloj:ahora()
		local plan = self.plan
		local i = P.golpeEn(plan, t)
		local g = plan.golpes[math.min(i, #plan.golpes)]
		VFX.moverCuerda(self.cuerda, P.angulo(plan, t), { silencio = g.tipo == "silencio" and t > g.t - g.beat * 0.6 })
		-- golpes que acaban de pasar
		while self.iGolpe < #plan.golpes and plan.golpes[self.iGolpe + 1].t <= t do
			self.iGolpe += 1
			self:_alGolpe(plan.golpes[self.iGolpe])
		end
		-- pases de la cuerda por el suelo (tiza + golpe)
		while plan.pases[self.iPase] and plan.pases[self.iPase].t <= t do
			if t > -0.1 then VFX.disparar(self.zona, "cuerda_suelo", { sonar = self.ctx.sonar }) end
			self.iPase += 1
		end
		-- juicio local (rápido); el servidor confirma con "eliminado"
		if self.juego and not self.eliminado and t - ultimaEval > 1 / C.EVAL_HZ and t > 0 then
			ultimaEval = t
			self:_evaluar(t)
		end
		if t > plan.duracion + 3 then self.conBucle:Disconnect(); self.conBucle = nil end
	end)
end

function C:_alGolpe(g: any)
	local plan = self.plan
	self.golpe = g
	local sig = plan.golpes[g.i + 1]
	-- HUD
	local h = P.fraseHUD(plan, g.t + 1e-4)
	self:_ui("compas", h.tipos, h.activa)
	-- golems: giro al bpm (con la fase del reloj), pausa en silencios
	if g.tipo == "silencio" then
		self:_golems(function(a) PC.silencio(a, g.bpm) end)
	elseif g.i == 1 or g.tempoSube or plan.golpes[g.i - 1].tipo == "silencio" then
		local bpm = if g.tempoSube and sig then sig.bpm else g.bpm
		self:_golems(function(a) PC.girar(a, bpm, P.fase(plan, g.t)) end)
		if self.ctx.musica then
			local SC = ReplicatedStorage:FindFirstChild("SonidosCombaConfig", true)
			if SC then local clave, vel = (require(SC :: ModuleScript) :: any).musicaPara(bpm); self.ctx.musica(clave, vel) end
		end
	end
	-- silencio que viene: aviso un golpe antes; al llegar, corte de música
	if sig and sig.tipo == "silencio" then
		self:_sonar("silencio_tic")
	end
	if g.tipo == "silencio" then
		VFX.disparar(self.zona, "silencio_inicio", { sonar = self.ctx.sonar, cuerda = self.cuerda,
			ui = function(a) self:_ui("anim", "aviso", a) end })
		self:_ui("aviso", "silencio")
		if self.ctx.musica then self.ctx.musica(nil) end
		if self.animPita then self.animPita:accion("silencio_aviso") end
		if self.pita and math.random() < 0.35 then PC.decir(self.pita, "pita_cuentasaltos", "silencio") end
		if math.random() < 0.5 and self.golems and self.golems.campanario then self:_sonar("badajo_chist") end
	elseif plan.golpes[g.i - 1] and plan.golpes[g.i - 1].tipo == "silencio" then
		VFX.disparar(self.zona, "silencio_fin", { sonar = self.ctx.sonar })
		self:_ui("aviso", nil)
	end
	-- doble tiempo: cartel C.ANUNCIO_DOBLE golpes antes del primero de una tanda
	local adelante = plan.golpes[g.i + C.ANUNCIO_DOBLE]
	if adelante and adelante.tipo == "doble" and plan.golpes[g.i + C.ANUNCIO_DOBLE - 1].tipo ~= "doble" then
		VFX.disparar(self.zona, "doble_tiempo", { sonar = self.ctx.sonar, cuerda = self.cuerda })
		self:_ui("aviso", "doble", { bpm = g.bpm })
		if self.pita then PC.decir(self.pita, "pita_cuentasaltos", "doble") end
	end
	if g.tempoSube and sig then
		VFX.disparar(self.zona, "tempo_sube", { sonar = self.ctx.sonar, cuerda = self.cuerda, ui = function(a) self:_ui("anim", "dial", a) end })
		self:_ui("aviso", "tempo", { bpm = sig.bpm })
		if self.pita then PC.decir(self.pita, "pita_cuentasaltos", "tempo", { b = sig.bpm }) end
		local hum = self:_humanoide()
		if hum and self.juego and not self.eliminado then hum.JumpHeight = P.alturaSalto(sig.bpm, workspace.Gravity) end
	end
	-- dial: saltos y segmentos hacia el siguiente cambio de tempo
	local mios = if self.est then self.est.saltos else 0
	local saltos = if self.juego then mios else g.saltoN
	self:_ui("dial", saltos, g.saltoN % P.SALTOS_POR_TEMPO, if g.tempoSube and sig then sig.bpm else g.bpm)
end

function C:_evaluar(t: number)
	local antes = self.est
	local est = P.evaluar(self.plan, self.misSaltos, t, RC)
	self.est = est
	-- destellos de los saltos recién juzgados
	local raiz = self.yo.Character and self.yo.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if raiz and (not antes or est.perfectos > antes.perfectos) and est.perfectos > 0 then
		VFX.disparar(self.zona, "salto_perfecto", { pos = raiz.Position - Vector3.new(0, 3, 0), sonar = self.ctx.sonar,
			ui = function(a) self:_ui("anim", "dial_valor", a) end })
	end
	if est.racha > 0 and est.racha % 16 == 0 and (not antes or antes.racha ~= est.racha) then
		self:_sonar("racha")
		if self.pita then PC.decir(self.pita, "pita_cuentasaltos", "racha", { s = est.racha }) end
	end
	-- (Mixing Line) un tropiezo que no te echa: te quita una vida
	if not est.eliminado and est.tropiezos > (antes and antes.tropiezos or 0) then
		self:_sonar("tropiezo")
		VFX.disparar(self.zona, "tropiezo_otro", { pos = raiz and raiz.Position - Vector3.new(0, 3, 0), sonar = self.ctx.sonar })
		self:_ui("vidas", est.vidas, true)
		if self.pita and est.ultimoTropiezo and est.ultimoTropiezo.causa == "silencio" then PC.decir(self.pita, "pita_cuentasaltos", "silencio") end
	end
	if est.eliminado and not self.eliminado then self:_caer(est.eliminado.causa) end
end

-- el jugador local se enreda: aviso inmediato (el servidor lo confirma con "eliminado")
function C:_caer(causa: string)
	self.eliminado = true
	self.remoto:FireServer("caida")
	local raiz = self.yo.Character and self.yo.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	VFX.disparar(self.zona, "tropiezo", { pos = raiz and raiz.Position - Vector3.new(0, 3, 0), camara = workspace.CurrentCamera,
		sonar = self.ctx.sonar, golems = self.golems, ui = function(a) self:_ui("anim", "eliminado", a) end })
	self:_sonar(if math.random() < 0.5 then "molinete_carcajada" else "badajo_risita")
	VFX.recorrido(workspace.CurrentCamera, self.zona, "eliminado")
	self:_ui("mostrar", "eliminado", { saltos = self.est and self.est.saltos or 0, causa = causa, quedan = math.max(0, self.vivos - 1), total = self.total })
	local hum = self:_humanoide()
	if hum then hum:ChangeState(Enum.HumanoidStateType.FallingDown) end
end

function C:_eliminado(d: any)
	self.vivos = math.max(0, (self.vivos or 1) - 1)
	CZ.marcador(self.zona, self.vivos, self.total or self.vivos)
	CZ.tocarCampana(1.4)
	VFX.disparar(self.zona, "campana", { sonar = self.ctx.sonar })
	self:_ui("supervivientes", self.vivos, self.total)
	if d.id == self.yo.UserId then
		if not self.eliminado then self:_caer(d.causa) end   -- el servidor lo vio antes que nosotros
	else
		local pl = Players:GetPlayerByUserId(d.id)
		local raiz = pl and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		VFX.disparar(self.zona, "tropiezo_otro", { pos = raiz and raiz.Position - Vector3.new(0, 3, 0), sonar = self.ctx.sonar, golems = self.golems })
		if self.juego and not self.eliminado then VFX.disparar(self.zona, "superviviente", { sonar = self.ctx.sonar, golems = self.golems }) end
	end
	if self.animPita then self.animPita:accion("reaccion_eliminado") end
	self:_sonar("pita_fuera")
	if self.pita then PC.decir(self.pita, "pita_cuentasaltos", "eliminado", { n = d.nombre }) end
	if self.tito and math.random() < 0.6 then PC.decir(self.tito, "tito_cordel", "eliminado") end
	if self.vivos > 1 and self.pita and self.vivos <= 4 then
		task.delay(1.2, function() PC.decir(self.pita, "pita_cuentasaltos", "quedan", { q = self.vivos, t = self.total }) end)
	end
end

function C:_fin(d: any)
	if self.conBucle then self.conBucle:Disconnect(); self.conBucle = nil end
	if self.conSalto then self.conSalto:Disconnect(); self.conSalto = nil end
	if self.ctx.musica then self.ctx.musica(nil) end
	self.record = d.record
	self:_golems(function(a) a:base_("esperar", 0.3) end)
	VFX.moverCuerda(self.cuerda, math.pi * 0.15, { silencio = false })
	local yo
	for _, c in d.clasificacion do if c.id == self.yo.UserId then yo = c end end
	local nombres = {}
	for _, id in d.ganadores do
		for _, c in d.clasificacion do if c.id == id then table.insert(nombres, c.nombre) end end
	end
	local g = table.concat(nombres, " y ")
	if self.pita then
		PC.decir(self.pita, "pita_cuentasaltos", if d.nuevoRecord then "record" else "ganador", { g = g, s = d.record.saltos })
	end
	if not yo then return end   -- espectador: sólo ve la celebración
	local raiz = self.yo.Character and self.yo.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if yo.ganador then
		VFX.recorrido(workspace.CurrentCamera, self.zona, "victoria")
		VFX.disparar(self.zona, "victoria", { pos = raiz and raiz.Position, sonar = self.ctx.sonar, golems = self.golems })
		if self.animTito then self.animTito:accion("celebrar_ganador") end
	else
		self:_sonar("resultado_suave")
		if self.animTito then self.animTito:accion("animar") end
	end
	if self.flujo.estado ~= "juego" then self.flujo.estado = "juego" end
	self.flujo:ir("resultados")
	self:_ui("mostrar", "resultados", { clasificacion = d.clasificacion, yo = yo, ganadores = nombres, record = d.record, nuevoRecord = d.nuevoRecord, est = self.est, total = #d.clasificacion })
	self:_sonar("sello_rango")
	if self.ctx.claim and yo.score > 0 then self.ctx.claim(yo.score) end    -- "tiles": el servidor recorta a scoreMaximo y a cap 24
	task.delay(4.5, function()
		if self.flujo.estado == "resultados" then workspace.CurrentCamera.CameraType = Enum.CameraType.Custom end
	end)
end

function C:otraVez()
	-- otra ronda: volver a la cola (se entra pisando el círculo/alfombra antes del 3-2-1)
	if self.flujo.estado == "resultados" then self.flujo:ir("menu"); self:unirse() end
end

function C:salir()
	self.remoto:FireServer("salir")
	if self.conSalto then self.conSalto:Disconnect(); self.conSalto = nil end
	local e = self.flujo.estado
	if e ~= "inactivo" then self.flujo.estado = "resultados"; self.flujo:ir("inactivo") end
	workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	if self.ctx.musica then self.ctx.musica(nil) end
	if self.ctx.alTerminar then self.ctx.alTerminar() end
end

function C:destruir()
	self:salir()
	if self.conBucle then self.conBucle:Disconnect() end
	for _, c in self.conexiones do c:Disconnect() end
	VFX.destruirCuerda(self.cuerda)
end

return C
