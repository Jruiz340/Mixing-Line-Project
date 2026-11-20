--[[
	TamborJuego (ModuleScript, CLIENTE) · El Tambor del Compás — controlador de partida (ESQUELETO listo para completar).
	Sustituye a ECO DEL RITMO (simon) dentro de LobbyMinigames: mismo id "simon", misma posición (Lobby.minigameAt("simon")),
	mismo cobro (ClaimMinigame -> Minigames.claimGame: espera de 30 s y tope diario de 200 notas intactos).

	  local Tambor = require(ReplicatedStorage.Minijuegos.Tambor.TamborJuego)
	  local juego = Tambor.nuevo({
	      zona = zonaModel, gui = ctx.gui, settings = settings,           -- settings.offset de Calibrate
	      claim = function(score) claim("simon", score, "EL TAMBOR DEL COMPÁS") end,
	      sonar = function(clave) ... end,                                 -- SonidosTamborConfig.JUEGO[clave]
	      ui = controladorUI,                                              -- construye TamborUIConfig.Pantallas
	      alTerminar = function() self.current = nil end,
	  })
	  juego:abrirMenu()      -- al pisar PadEntrada
	  juego:salir()          -- botón X / alejarse (cobra lo que lleve)

	Ritmo de una frase (100 bpm, 1 golpe = 0.6 s): 4 golpes ESCUCHA (el golem toca) + 4 golpes TU TURNO (eco) = 4.8 s.
	12 frases ≈ 58 s + cuenta. Fiebre tras 4 frases perfectas seguidas (x2), se pierde al fallar una frase.
]]
local UserInputService = game:GetService("UserInputService")

local base = script.Parent
local RC = require((base:FindFirstChild("RitmoCore") or (base.Parent :: Instance):WaitForChild("RitmoCore")) :: ModuleScript)  -- común a los 5 juegos
local Frases = require(base:WaitForChild("TamborFrases"))
local VFX = require(base:WaitForChild("VFXTambor"))
-- PersonajesTambor vive junto a ConstruirAnimal/AnimalAnimator (ReplicatedStorage.Animales, ver RegistroRitmo)
-- (Mixing Line) los Animales están en ReplicatedStorage.DancingLine
local Animales = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine"):WaitForChild("Animales")
local PT = require(Animales:WaitForChild("PersonajesTambor") :: ModuleScript) :: any

local T = {}
T.__index = T
T.BPM = 100
T.GOLPES_ESCUCHA = 4
T.GOLPES_ECO = 4
T.TECLAS = { [Enum.KeyCode.F] = "PUM", [Enum.KeyCode.J] = "TAC", [Enum.KeyCode.ButtonX] = "PUM", [Enum.KeyCode.ButtonB] = "TAC" }

function T.nuevo(ctx: any)
	local self = setmetatable({}, T)
	self.ctx = ctx
	self.zona = ctx.zona
	self.reloj = RC.Reloj.nuevo(T.BPM)
	self.juez = RC.Juez.nuevo(ctx.settings and ctx.settings.offset or 0)
	self.modo = "solo"
	self.conexiones = {}
	self.flujo = RC.Flujo.nuevo({
		menu = function() self:_menu() end,
		reglas = function() if ctx.ui then ctx.ui:mostrar("reglas") end end,
		cuenta = function() self:_cuenta() end,
		juego = function() self:_jugar() end,
		resultados = function() self:_resultados() end,
		salir = function(_, estado) if ctx.ui then ctx.ui:ocultar(estado) end end,
	})
	return self
end

-- Personajes (una vez por zona): golem en su tambor, maestra en el atril, garzón en la entrada.
function T:prepararPersonajes()
	if self.golem then return end
	local function cf(nombre)
		local a = self.zona:FindFirstChild("Anclas") and self.zona.Anclas:FindFirstChild(nombre)
		return a and a.WorldCFrame or CFrame.new()
	end
	self.golem, self.animGolem = PT.crearGolem(cf("PuntoNPC_Golem"), self.zona)
	self.maestra, self.animMaestra = PT.crear("maestra_celestina", cf("PuntoNPC_Maestra"), self.zona)
	self.garzon, self.animGarzon = PT.crear("don_garzon", cf("PuntoNPC_Presentador"), self.zona)
end

-- AnimalAnimator: clips en bucle van como base (base_), los de un golpe como acción (accion)
local BUCLES = { escuchar = true, esperar = true, celebrar_fiebre = true, marcar_pulso = true, aplaudir = true, idle = true }
local function reproducir(anim: any, clip: string)
	if not anim then return end
	if BUCLES[clip] then anim:base_(clip, 0.2) else anim:accion(clip) end
end

function T:_menu()
	self:prepararPersonajes()
	if self.garzon then PT.decir(self.garzon, "don_garzon", "invitar") end
	reproducir(self.animGarzon, "presentar")
	if self.ctx.ui then self.ctx.ui:mostrar("menu", { modo = self.modo }) end
end

function T:abrirMenu() if self.flujo.estado == "inactivo" or self.flujo.estado == "resultados" then self.flujo:ir("menu") end end
function T:elegirModo(m: string) self.modo = m end
function T:empezar()
	self.duo = nil
	self:_colocarDuo(false)
	self.flujo:ir("cuenta")
end

--[[
	(Mixing Line, 19/11/2026) EL DÚO. info = { semilla, t0 (hora del servidor
	del tiempo 0), lado (1|2), rival (nombre) }. Las frases salen de la misma
	semilla y el tiempo 0 es el mismo para los dos. El lado 2 toca en el
	tambor del golem (PuntoJugador2) y el golem pasa a árbitro, a un lado.
	ctx.duo = { golpe = fn(golpe), puntos = fn(n), fin = fn(n) } avisa al otro.
]]
function T:empezarDuo(info: any)
	self.modo = "duo"
	self.duo = { semilla = info.semilla, t0 = info.t0, lado = info.lado, rival = info.rival or "Rival", rivalPuntos = 0 }
	self:_colocarDuo(true)
	self.flujo:ir("cuenta")
end

function T:_colocarDuo(on: boolean)
	if not (self.zona and self.animGolem) then return end
	local a = self.zona:FindFirstChild("Anclas") and self.zona.Anclas:FindFirstChild(if on then "PuntoNPC_Golem_Lado" else "PuntoNPC_Golem")
	if a then pcall(function() self.animGolem:mover(a.WorldCFrame, 0) end) end
end

-- Quién soy en los efectos: el lado 2 toca en el tambor del Maestro.
function T:_quien(): string
	return if self.duo and self.duo.lado == 2 then "Maestro" else "Jugador"
end

-- Lo que hizo el otro jugador en el dúo
function T:golpeRival(golpe: string)
	if self.flujo.estado ~= "juego" or not self.duo then return end
	VFX.disparar(self.zona, "golpe_rival", { golpe = golpe, quien = if self.duo.lado == 2 then "Jugador" else "Maestro", sonar = self.ctx.sonar })
end
function T:puntosRival(n: number, final: boolean?)
	if not self.duo then return end
	self.duo.rivalPuntos = n
	if final then self.duo.rivalFin = true end
	self:_textoDuo()
end
function T:_textoDuo()
	local d = self.duo
	if not (d and self.ctx.ui) then return end
	if self.flujo.estado == "juego" then
		self.ctx.ui:texto("frase_contador", string.format("Frase %d / 12 · %s %d", math.max(self.nFrase or 1, 1), d.rival, d.rivalPuntos))
	elseif self.flujo.estado == "resultados" and self.marcador then
		local mios = self.marcador.puntos
		local titulo = if not d.rivalFin and not d.rivalSalio then "ESPERANDO A " .. string.upper(d.rival) .. "…"
			elseif mios > d.rivalPuntos or d.rivalSalio then "¡GANASTE EL DUELO!"
			elseif mios < d.rivalPuntos then "GANÓ " .. string.upper(d.rival)
			else "¡EMPATE!"
		self.ctx.ui:texto("resultado_titulo", titulo)
		self.ctx.ui:texto("sello_nombre", string.format("Tú %d · %s %d", mios, d.rival, d.rivalPuntos))
	end
end
function T:rivalSalio()
	if not self.duo then return end
	self.duo.rivalSalio = true
	self:_textoDuo()
end

function T:_cuenta()
	local cam = workspace.CurrentCamera
	local movil = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	VFX.recorrido(cam, self.zona, if self.modo == "duo" then "duo" elseif movil then "intro_movil" else "intro", function()
		if self.ctx.ui then self.ctx.ui:mostrar("cuenta") end
		reproducir(self.animMaestra, "contar_entrada")
		RC.cuentaAtras(self.reloj, function(n)
			if self.ctx.sonar then
				self.ctx.sonar(if n == 0 then "cuenta_ya" else "cuenta_" .. n)
				self.ctx.sonar("maestra_contar")
			end
			if self.ctx.ui then self.ctx.ui:anim("cuenta_numero", "cuenta_golpe", { texto = if n == 0 then "¡YA!" else tostring(n) }) end
			if n == 0 then self.flujo:ir("juego") end
		end, nil, if self.duo then self.duo.t0 - workspace:GetServerTimeNow() else nil)
	end)
end

function T:_jugar()
	self.marcador = RC.Marcador.nuevo()
	self.nFrase = 0
	self.rng = if self.duo then Random.new(self.duo.semilla) else Random.new()
	if self.ctx.ui then self.ctx.ui:mostrar("hud") end
	table.insert(self.conexiones, UserInputService.InputBegan:Connect(function(input, procesado)
		if procesado then return end
		local g = T.TECLAS[input.KeyCode]
		if g then self:tocar(g) end
	end))
	-- (los botones táctiles de la UI llaman a juego:tocar("PUM"/"TAC") en InputBegan, no en Activated, para no perder ~50 ms)
	task.spawn(function() self:_bucleFrases() end)
end

-- Bucle principal: cada frase arranca en un golpe múltiplo de 8.
function T:_bucleFrases()
	local beat = self.reloj.beat
	for n = 1, Frases.TOTAL do
		if self.flujo.estado ~= "juego" then return end
		self.nFrase = n
		local fr = Frases.frase(n, self.rng)
		local inicio = (n - 1) * (T.GOLPES_ESCUCHA + T.GOLPES_ECO)          -- en golpes
		-- ESCUCHA: el golem toca. Se programan los golpes en el reloj (el clip se adelanta PT.IMPACTO para caer a tiempo).
		if self.ctx.ui then self.ctx.ui:frase(Frases.cuentas(fr), "escucha", n) end
		if self.duo then self:_textoDuo() end                                        -- (dúo) los puntos del otro
		if self.garzon and n % 4 == 1 then PT.decir(self.garzon, "don_garzon", "frase", { p = n }) end
		for _, g in fr.golpes do
			local t = (inicio + g.t) * beat
			local clip = if g.golpe == "PUM" then "golpe_pum" else "golpe_tac"
			task.delay(math.max(0, t - self.reloj:ahora() - (PT.IMPACTO[clip] or 0)), function() reproducir(self.animGolem, clip) end)
			task.delay(math.max(0, t - self.reloj:ahora()), function()
				VFX.disparar(self.zona, "golpe_maestro", { golpe = g.golpe, quien = "Maestro", sonar = self.ctx.sonar })
			end)
		end
		-- TU TURNO: golpes pendientes para el juez
		local ecoIni = inicio + T.GOLPES_ESCUCHA
		while self.reloj:tiempo() < ecoIni - 0.25 do task.wait() end
		reproducir(self.animGolem, "escuchar")
		if self.ctx.ui then self.ctx.ui:turno(true) end
		self.pendientes = {}
		for _, g in fr.golpes do table.insert(self.pendientes, { t = (ecoIni + g.t) * beat, golpe = g.golpe }) end
		self.fraseOk, self.frasePerfecta = true, true
		local fin = (ecoIni + T.GOLPES_ECO) * beat
		while self.reloj:ahora() < fin + RC.MAX_VENTANA do
			for _, g in self.juez:caducados(self.reloj:ahora(), self.pendientes) do self:_resultado(g, { tipo = "fallo", puntos = 0, error = 0 }) end
			task.wait()
		end
		self.pendientes = nil
		if self.ctx.ui then self.ctx.ui:turno(false) end
		local cambio = self.marcador:frase(self.fraseOk, self.frasePerfecta)
		if self.duo then
			if self.ctx.duo then self.ctx.duo.puntos(self.marcador.puntos) end
			self:_textoDuo()
		end
		if self.fraseOk then VFX.disparar(self.zona, "frase_completa", { sonar = self.ctx.sonar, golem = self.animGolem }) end
		if cambio == "fiebre_on" then
			VFX.disparar(self.zona, "fiebre_on", { camara = workspace.CurrentCamera, sonar = self.ctx.sonar, golem = self.animGolem })
			if self.maestra then PT.decir(self.maestra, "maestra_celestina", "fiebre") end
		elseif cambio == "fiebre_off" then
			VFX.fiebre(self.zona, false)
		end
	end
	self.flujo:ir("resultados")
end

-- Input del jugador (teclado, mando o botón táctil)
function T:tocar(golpe: string)
	if self.flujo.estado ~= "juego" then return end
	local ahora = self.reloj:ahora()
	if self.ctx.sonar then self.ctx.sonar(string.lower(golpe)) end                         -- respuesta inmediata
	if self.duo and self.ctx.duo then self.ctx.duo.golpe(golpe) end
	if self.ctx.ui then self.ctx.ui:anim("boton_" .. string.lower(golpe), "golpe_boton") end
	if not self.pendientes then return end                                                    -- tocar durante ESCUCHA no penaliza
	local _, g = self.juez:emparejar(ahora, self.pendientes)
	if not g then return end
	local res = self.juez:juzgar(ahora, g.t)
	if g.golpe ~= golpe then res = { tipo = "fallo", puntos = 0, error = res.error } end     -- golpe equivocado
	g.hecho = true
	self:_resultado(g, res)
end

function T:_resultado(g: any, res: any)
	local pts = self.marcador:golpe(res)
	if res.tipo ~= "perfecto" then self.frasePerfecta = false end
	if res.tipo == "fallo" then self.fraseOk = false end
	local ev = ({ perfecto = "golpe_perfecto", bien = "golpe_bien", justo = "golpe_justo", fallo = "fallo" })[res.tipo]
	VFX.disparar(self.zona, ev, { golpe = g.golpe, quien = self:_quien(), camara = workspace.CurrentCamera, sonar = self.ctx.sonar,
		ui = function(a) if self.ctx.ui then self.ctx.ui:anim("juicio", a, { tipo = res.tipo }) end end,
		golem = if res.tipo == "fallo" then self.animGolem else nil })
	if self.ctx.ui then self.ctx.ui:marcador(self.marcador, pts) end
end

function T:_resultados()
	for _, c in self.conexiones do c:Disconnect() end
	self.conexiones = {}
	VFX.fiebre(self.zona, false)
	local m = self.marcador
	local rango = m:rango()
	VFX.recorrido(workspace.CurrentCamera, self.zona, "outro")
	if rango == "S" or rango == "A" then
		VFX.disparar(self.zona, "victoria", { sonar = self.ctx.sonar, golem = self.animGolem })
		reproducir(self.animMaestra, "vitorear")
	else
		reproducir(self.animMaestra, "animar")
		if self.ctx.sonar then self.ctx.sonar("resultado_suave") end
	end
	if self.golem then PT.decir(self.golem, "golem_metronomo", if rango == "S" or rango == "A" then "victoria" else "decepcion") end
	if self.garzon then PT.decir(self.garzon, "don_garzon", "resultado", { p = m.puntos, r = rango }) end
	if self.ctx.ui then self.ctx.ui:mostrar("resultados", { marcador = m, rango = rango }) end
	if self.duo then
		if self.ctx.duo then self.ctx.duo.fin(m.puntos) end
		self:_textoDuo()
	end
	if self.ctx.claim then self.ctx.claim(RC.scoreServidor(m)) end                         -- 0..12 frases -> 2 notas/frase (cap 12)
end

-- (en el dúo, "Otra vez" vuelve al menú: hay que buscar pareja otra vez)
function T:otraVez()
	if self.duo then
		self.duo = nil
		self:_colocarDuo(false)
		self.flujo:ir("menu")
		return
	end
	self.flujo:ir("cuenta")
end

function T:salir()
	local e = self.flujo.estado
	if e == "juego" and self.marcador and self.ctx.claim then self.ctx.claim(RC.scoreServidor(self.marcador)) end
	for _, c in self.conexiones do c:Disconnect() end
	self.conexiones = {}
	VFX.fiebre(self.zona, false)
	if e ~= "inactivo" then self.flujo.estado = "resultados"; self.flujo:ir("inactivo") end
	self.duo = nil
	self:_colocarDuo(false)
	workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	if self.ctx.alTerminar then self.ctx.alTerminar() end
end

return T
