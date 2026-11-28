--[[
	DueloJuego (ModuleScript, CLIENTE) · Duelo de Líneas — controlador de partida (esqueleto completo, listo para conectar la UI).
	Sustituye al LABERINTO dentro de LobbyMinigames: mismo id de cobro "maze", misma posición (Lobby.minigameAt("maze")).

	  local Duelo = require(ReplicatedStorage.Minijuegos.Duelo.DueloJuego)
	  local juego = Duelo.nuevo({
	      zona = zonaModel, settings = settings,                     -- settings.offset de Calibrate (latencia de audio)
	      claim = function(score) claim("maze", score, "DUELO DE LÍNEAS") end,
	      sonar = function(clave) ... end,                            -- SonidosDueloConfig.JUEGO[clave]
	      musica = function(clave, velocidad) ... end,                -- clave nil = parar; velocidad = PlaybackSpeed
	      ui = controladorUI,                                         -- construye DueloUIConfig.Pantallas (métodos abajo)
	      skinDe = function(userId) return nil end,                   -- opcional: skin de línea del jugador (LineSkins) -> estilo VFX
	      alTerminar = function() self.current = nil end,
	  })
	  juego:abrirMenu() · juego:unirse() · juego:salir() · juego:bots(activo, cuantos)

	Métodos que usa del controlador de UI (ctx.ui):
	  mostrar(pantalla, datos) / ocultar(pantalla) · pantalla: "menu" | "reglas" | "cuenta" | "hud" | "eliminado" | "resultados"
	  cola(lista, queda, bots, cuantos, record) · tarjetas({ {slot, nombre, vivo, dorados, rondas, yo, bot} }) · cuenta(n) (3,2,1,0=¡ya!)
	  pulso(fuerte, fase) · giroEncolado(giro|nil, dorado) · aviso("dorado"|"choque"|"tempo"|"ronda"|nil, datos) · ronda(n, total)
	  tiempo(segundosRestantes) · resultados({clasificacion, yo, score, rango, dorados, record})

	Controles: PC A / ← = izquierda, D / → = derecha (también Q/E, mando: cruceta / L1-R1).
	Móvil: tocar la MITAD izquierda / derecha de la pantalla (los chevrones del HUD lo indican a media altura).
	Durante la ronda se ocultan el joystick y el botón de salto nativos (GuiService.TouchControlsEnabled = false) porque el
	avatar está quieto en su palco; se restauran SIEMPRE al acabar / salir. Las esquinas inferiores no llevan UI en ningún caso.

	Predicción: el estado CONFIRMADO lo manda el servidor tiempo a tiempo ("paso"). Para que el giro se vea en el tiempo justo
	(sin esperar 0,3 s + ping), el cliente pinta una PREDICCIÓN = confirmado + mis giros pendientes + rivales en recto.
	Si un rival giró, la corrección es de una casilla y se dibuja al llegar el paso. Los choques sólo se muestran confirmados.
]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local base = script.Parent
local RC = require((base:FindFirstChild("RitmoCore") or (base.Parent :: Instance):WaitForChild("RitmoCore")) :: ModuleScript)
local L = require(base:WaitForChild("DueloLogica"))
local VFX = require(base:WaitForChild("VFXDuelo"))
local CZ = require(base:WaitForChild("ConstruirZonaDuelo"))
local Animales = ReplicatedStorage:WaitForChild("DancingLine"):WaitForChild("Animales")  -- (Mixing Line) todo vive en DancingLine
local PD = require(Animales:WaitForChild("PersonajesDuelo") :: ModuleScript) :: any

local C = {}
C.__index = C
C.FRANJA_HUD = 0.18         -- toques en el 18 % superior de la pantalla no giran (tarjetas de jugador)

function C.nuevo(ctx: any)
	local self = setmetatable({}, C)
	self.ctx = ctx
	self.zona = ctx.zona
	self.yo = Players.LocalPlayer
	self.offset = math.clamp(ctx.settings and ctx.settings.offset or 0, 0, 0.3)
	self.conexiones = {}
	self.misGiros = {} :: { [number]: any }     -- golpe -> {giro, dorado}
	self.lineas = {} :: { [number]: any }       -- slot -> línea VFX
	self.remoto = base:WaitForChild("DueloRemoto") :: RemoteEvent
	self.flujo = RC.Flujo.nuevo({
		menu = function() self:_menu() end,
		reglas = function() self:_ui("mostrar", "reglas") end,
		cuenta = function() end,
		juego = function() self:_ui("mostrar", "hud") end,
		resultados = function() end,
		salir = function(_, estado) self:_ui("ocultar", estado) end,
	})
	self:prepararPersonajes()
	VFX.prepararNotas(self.zona)
	table.insert(self.conexiones, CZ.animarMetronomo(self.zona, function() return self:_ahora() end,
		function() return if self.ronda then L.bpmDe(math.max(0, self.ronda.golpe)) else L.BPM_INICIO end))
	table.insert(self.conexiones, self.remoto.OnClientEvent:Connect(function(tipo, datos) self:_red(tipo, datos) end))
	table.insert(self.conexiones, self.zona:GetAttributeChangedSignal("DueloBots"):Connect(function()
		CZ.palancaBots(self.zona, self.zona:GetAttribute("DueloBots") == true)
	end))
	CZ.palancaBots(self.zona, self.zona:GetAttribute("DueloBots") ~= false)
	self.remoto:FireServer("estado")
	return self
end

function C:_ui(metodo: string, ...)
	local ui = self.ctx.ui
	if ui and ui[metodo] then ui[metodo](ui, ...) end
end
function C:_sonar(clave: string) if self.ctx.sonar then self.ctx.sonar(clave) end end
function C:_ahora(): number return workspace:GetServerTimeNow() end
local function movil(): boolean return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled end

-------------------------------------------------------------------------------- personajes
function C:prepararPersonajes()
	if self.agujas then return end
	local function cf(nombre)
		local a = CZ.ancla(self.zona, nombre)
		return if a then a.WorldCFrame else CFrame.new()
	end
	self.agujas, self.animAgujas = PD.crearGolem(cf("PuntoGolem"), self.zona)
	self.paco, self.animPaco = PD.crear("paco_bocina", cf("PuntoNPC_Comentarista"), self.zona)
	self.tomasa, self.animTomasa = PD.crear("tomasa_remaches", cf("PuntoNPC_Mecanica"), self.zona)
	if self.animAgujas then self.animAgujas:base_("esperar", 0.2) end
end

-- (Mixing Line, 28/11/2026) durante la ronda los bocadillos tapaban las flechas de
-- girar (y en el móvil, media pantalla): en juego solo hablan al acabar la ronda
local HABLAN_EN_RONDA = { ronda = true, entre_rondas = true, ganador = true, perdedor = true }
function C:_decir(quien: string, situacion: string, datos: any?)
	local e = self.flujo and self.flujo.estado
	if (e == "juego" or e == "cuenta") and not HABLAN_EN_RONDA[situacion] then return end
	local m = if quien == "paco_bocina" then self.paco elseif quien == "tomasa_remaches" then self.tomasa else self.agujas
	if m then PD.decir(m, quien, situacion, datos) end
end

-------------------------------------------------------------------------------- menú / cola
function C:_menu()
	self:_decir("paco_bocina", "bienvenida")
	if self.animPaco then self.animPaco:accion("presentar") end
	self:_ui("mostrar", "menu", { cola = self.cola or {}, queda = self.queda, bots = self.botsActivo, cuantos = self.cuantos, record = self.record })
end
function C:abrirMenu()
	local e = self.flujo.estado
	if e == "inactivo" or e == "resultados" then self.flujo:ir("menu") end
end
function C:verReglas() if self.flujo.estado == "menu" then self.flujo:ir("reglas") end end
function C:volverMenu() if self.flujo.estado == "reglas" then self.flujo:ir("menu") end end
function C:unirse()
	self.remoto:FireServer("unirse")
	self:_sonar("unirse")
	VFX.disparar(self.zona, "entrada", { sonar = self.ctx.sonar })
end
function C:bots(activo: boolean, cuantos: number?)
	self.remoto:FireServer("bots", activo, cuantos or self.cuantos or 1)
	self:_sonar(if activo then "palanca_bots_on" else "palanca_bots_off")
end
function C:salir()
	self.remoto:FireServer("salir")
	self:_terminarLocal()
	self.flujo:ir("inactivo")
	if self.ctx.alTerminar then self.ctx.alTerminar() end
end

-------------------------------------------------------------------------------- red
function C:_red(tipo: string, d: any)
	if tipo == "cola" then
		self.cola, self.queda, self.botsActivo, self.cuantos, self.record = d.jugadores, d.queda, d.bots, d.cuantos, d.record
		self:_ui("cola", d.jugadores, d.queda, d.bots, d.cuantos, d.record)
	elseif tipo == "estado" then
		self.record, self.botsActivo, self.cuantos = d.record, d.bots, d.cuantos
		if d.instantanea then self:_espectar(d) end
	elseif tipo == "inicio" then self:_inicio(d)
	elseif tipo == "paso" then self:_paso(d)
	elseif tipo == "eco" then self:_eco(d)
	elseif tipo == "rondaFin" then self:_rondaFin(d)
	elseif tipo == "fin" then self:_fin(d)
	end
end

-- estilo visual de la línea de cada hueco: color/forma del hueco + skin del jugador si la tiene (ctx.skinDe)
function C:_estilo(j: any): any
	local skin = if j.id > 0 and self.ctx.skinDe then self.ctx.skinDe(j.id) else nil
	return VFX.estilo(j.slot, skin)
end

function C:_inicio(d: any)
	self:_limpiarLineas()
	self.partida = d
	self.misGiros = {}
	self.miSlot = nil
	for _, j in d.jugadores do if j.id == self.yo.UserId then self.miSlot = j.slot end end
	self.ronda = L.Ronda.nuevo(d.jugadores, d.semillaRonda, d.t0)
	for _, j in d.jugadores do
		self.lineas[j.slot] = VFX.crearLinea(self.zona, j.slot, self:_estilo(j), j.id == self.yo.UserId)
	end
	VFX.notas(self.zona, self.ronda.notas)
	-- (Mixing Line) los bocadillos del menú no se quedan tapando la pista
	for _, m in { self.agujas, self.paco, self.tomasa } do
		if m and PD.callar then PD.callar(m) end
	end
	-- (Mixing Line) de la ronda 2 en adelante ya se está en "juego" y RitmoCore no
	-- deja volver a "cuenta" (avisaba "transición no válida"): se queda en juego
	if self.flujo.estado ~= "juego" then self.flujo:ir("cuenta") end
	self:_tarjetas()
	self:_ui("ronda", d.ronda, L.RONDAS_MAX)
	-- intro: recorrido de cámara (sólo en la primera ronda) y presentación
	local intro = d.t0 - self:_ahora() - 4 * 60 / L.BPM_INICIO
	if d.ronda == 1 then
		VFX.recorrido(self.zona, "intro", math.max(0.5, intro))
		self:_decir("paco_bocina", "reglas")
		if self.animAgujas then self.animAgujas:accion("agitar_bandera") end
	end
	-- cuenta atrás alineada con t0 (4 tiempos a 100 bpm: 3, 2, 1, ¡ya!)
	task.delay(math.max(0, intro), function()
		if self.ronda == nil then return end
		self:_camaraJuego()
		if self.animAgujas then PD.cuentaAtras(self.animAgujas, L.BPM_INICIO) end
		if self.animPaco then self.animPaco:accion("cuenta_atras") end
		self:_ui("mostrar", "cuenta")
		for n = 3, 0, -1 do
			self:_ui("cuenta", n)
			self:_sonar(if n == 0 then "cuenta_ya" else "cuenta_" .. n)
			if n == 0 then break end
			task.wait(60 / L.BPM_INICIO)
		end
		self:_ui("ocultar", "cuenta")
		if self.flujo.estado ~= "juego" then self.flujo:ir("juego") end
		self:_ui("mostrar", "hud")
		self:_entrarJuego()
	end)
end

-- control táctil/teclado sólo mientras dura la ronda
function C:_entrarJuego()
	if self.miSlot and movil() then
		self.touchAntes = GuiService.TouchControlsEnabled
		GuiService.TouchControlsEnabled = false
	end
	self:_conectarEntrada()
	self:_conectarCompas()
	local clave, vel = "musica_100", 1
	self.ctx.musica = self.ctx.musica or function() end
	self.ctx.musica(clave, vel)
	self.bpmSonando = 100
end

function C:_conectarEntrada()
	if self.cEntrada then return end
	self.cEntrada = UserInputService.InputBegan:Connect(function(input, procesado)
		if procesado or not self.miSlot then return end
		local k = input.KeyCode
		if k == Enum.KeyCode.A or k == Enum.KeyCode.Left or k == Enum.KeyCode.Q or k == Enum.KeyCode.DPadLeft or k == Enum.KeyCode.ButtonL1 then
			self:girar(-1)
		elseif k == Enum.KeyCode.D or k == Enum.KeyCode.Right or k == Enum.KeyCode.E or k == Enum.KeyCode.DPadRight or k == Enum.KeyCode.ButtonR1 then
			self:girar(1)
		elseif input.UserInputType == Enum.UserInputType.Touch then
			local vp = (workspace.CurrentCamera :: Camera).ViewportSize
			if input.Position.Y < vp.Y * C.FRANJA_HUD then return end
			self:girar(if input.Position.X < vp.X / 2 then -1 else 1)
		end
	end)
end

-- un toque: se encola para el siguiente tiempo (predicción local + aviso al servidor con el instante del toque)
function C:girar(giro: number)
	local r = self.ronda
	if not (r and self.miSlot) or r.fin or self.flujo.estado ~= "juego" then return end
	local ln = r.lineas[self.miSlot]
	if not ln or not ln.vivo then return end
	local t = self:_ahora() - self.offset
	local b, dorado = r:golpeObjetivo(t)
	local golpeVisto = math.floor(r:golpeAhora(self:_ahora()))
	b = math.max(b, golpeVisto + (if dorado then 0 else 1))
	local pend = 0
	for g in self.misGiros do if g > golpeVisto then pend += 1 end end
	if pend >= L.MAX_COLA then return end
	while self.misGiros[b] do b += 1; dorado = false end
	self.misGiros[b] = { giro = giro, dorado = dorado }
	self.remoto:FireServer("giro", giro, t)
	self:_sonar("giro_encolado")
	self:_ui("giroEncolado", giro, dorado)
	self:_repredecir()
end

function C:_eco(d: any)
	-- el servidor confirma a qué tiempo fue el giro: si difiere de la predicción, se recoloca
	for g, v in self.misGiros do
		if v.giro == d.giro and g ~= d.golpe and math.abs(g - d.golpe) <= 2 and not self.misGiros[d.golpe] then
			self.misGiros[g] = nil; break
		end
	end
	self.misGiros[d.golpe] = { giro = d.giro, dorado = d.dorado }
	self:_repredecir()
end

-- PREDICCIÓN: copia del confirmado + mis giros + rivales rectos hasta el tiempo que ya pasó en el reloj
function C:_repredecir()
	local r = self.ronda
	if not r then return end
	local hasta = math.floor(r:golpeAhora(self:_ahora()))
	local p = L.Ronda.desde(r:instantanea())
	if self.miSlot then
		for g, v in self.misGiros do if g > p.golpe then p:fijarGiro(self.miSlot, g, v.giro, v.dorado) end end
	end
	local pasos = 0
	while p.golpe < hasta and not p.fin and pasos < 4 do
		local paso = p:avanzar(); pasos += 1
		-- en la predicción NADIE muere (los choques se pintan sólo confirmados): se para en la casilla anterior
		if paso and #paso.eliminados > 0 then break end
	end
	for s, linea in self.lineas do
		local ln = p.lineas[s]
		if ln then VFX.sincronizar(linea, ln.celdas, ln.dorados, ln.dir) end
	end
	self.pred = p
end

function C:_paso(d: any)
	local r = self.ronda
	if not r or d.golpe ~= r.golpe + 1 then
		self.remoto:FireServer("estado"); return   -- nos saltamos un paso: pedir instantánea
	end
	for _, g in d.giros do r:fijarGiro(g.s, d.golpe, g.g, g.d) end
	local paso = r:avanzar()
	for g in self.misGiros do if g <= d.golpe then self.misGiros[g] = nil end end
	-- giros confirmados: sonido y destello dorado
	for _, g in d.giros do
		local slot = g.s
		local ln = r.lineas[slot]
		if ln and ln.vivo then
			if g.d then
				VFX.disparar(self.zona, "giro_dorado", { linea = self.lineas[slot], sonar = if slot == self.miSlot then self.ctx.sonar else nil })
				if slot == self.miSlot then
					self:_ui("aviso", "dorado", { n = ln.girosDorados })
					if ln.girosDorados % 3 == 0 then self:_decir("paco_bocina", "giro_dorado", { n = ln.nombre }) end
					if self.animAgujas and math.random() < 0.4 then self.animAgujas:accion("silbato") end
				end
			elseif slot == self.miSlot then self:_sonar("giro") end
		end
	end
	for _, k in d.notasCogidas do VFX.disparar(self.zona, "nota", { celda = k, sonar = self.ctx.sonar }) end
	VFX.notas(self.zona, r.notas)
	for n, s in d.eliminados do self:_choque(s, d.causas[n]) end
	if #d.eliminados >= 2 then self:_decir("paco_bocina", "choque_doble") end
	-- cambio de tempo (cada 32 tiempos)
	local bpm = L.bpmDe(d.golpe)
	if bpm ~= self.bpmSonando and self.ctx.musica then
		self.bpmSonando = bpm
		local Son = base:FindFirstChild("SonidosDueloConfig")
		local clave, vel = "musica_100", bpm / 100
		if Son then clave, vel = (require(Son :: ModuleScript) :: any).musicaPara(bpm) end
		self.ctx.musica(clave, vel)
		self:_sonar("tempo_sube"); self:_ui("aviso", "tempo", { b = bpm })
		self:_decir("paco_bocina", "tempo", { b = bpm })
	end
	self:_tarjetas()
	self:_repredecir()
	if paso and paso.fin and d.ganador then
		local j = r.lineas[d.ganador]
		self:_decir("paco_bocina", "ronda", { r = self.partida and self.partida.ronda or 1, g = j and j.nombre or "?" })
	end
end

function C:_choque(slot: number, causa: string?)
	local r = self.ronda
	local ln = r and r.lineas[slot]
	if not ln then return end
	local linea = self.lineas[slot]
	VFX.sincronizar(linea, ln.celdas, ln.dorados, ln.dir)
	VFX.disparar(self.zona, "choque", { linea = linea, causa = causa, sonar = self.ctx.sonar, mio = slot == self.miSlot })
	self:_decir("paco_bocina", "choque", { n = ln.nombre })
	if self.animAgujas then self.animAgujas:accion("reaccion_choque") end
	if self.animTomasa and math.random() < 0.5 then self.animTomasa:accion("refunfunar") end
	if slot == self.miSlot then
		self:_restaurarTouch()
		self:_ui("mostrar", "eliminado", { puesto = #r:vivos() + 1, dorados = ln.girosDorados, puntos = ln.puntos, causa = causa })
		VFX.camara(self.zona, "Camara_Espectador", 1.2)
	end
end

function C:_rondaFin(d: any)
	if self.partida then self.partida.marcador = d.marcador end
	self:_tarjetas()
	self:_ui("aviso", "ronda", d)
	if self.animTomasa then
		task.delay(1.0, function() if self.animTomasa then self.animTomasa:accion("pintar_linea") end end)
		self:_decir("tomasa_remaches", "entre_rondas")
	end
	if d.ganador and self.animAgujas and self.ronda then
		local ln = self.ronda.lineas[d.ganador]
		if ln and self.agujas then PD.senalarGanador(self.animAgujas, self.agujas, CZ.celdaMundo(self.zona, ln.i, ln.j)) end
	end
	task.delay(2.5, function() self:_limpiarLineas() end)
	self:_ui("ocultar", "eliminado")
end

function C:_fin(d: any)
	self:_restaurarTouch()
	self:_desconectar()
	if self.ctx.musica then self.ctx.musica(nil) end
	self.flujo:ir("resultados")
	local yo
	for _, j in d.clasificacion do if j.id == self.yo.UserId then yo = j end end
	local ganador = d.clasificacion[1]
	if ganador then self:_decir("paco_bocina", "ganador", { g = ganador.nombre, d = ganador.girosDorados }) end
	if self.animPaco then self.animPaco:accion("megafono_grito") end
	if self.animTomasa then self.animTomasa:accion("vitorear") end
	VFX.disparar(self.zona, "victoria", { sonar = self.ctx.sonar })
	VFX.recorrido(self.zona, "podio", 4.0)
	local score = yo and d.scores[tostring(self.yo.UserId)] or nil
	self:_ui("mostrar", "resultados", { clasificacion = d.clasificacion, yo = yo, score = score, rango = yo and L.rango(yo.puntos),
		dorados = yo and yo.girosDorados, record = d.record, nuevoRecord = d.nuevoRecord })
	if yo and yo.puesto ~= 1 then self:_decir("tomasa_remaches", "perdedor") end
	if score and self.ctx.claim then self.ctx.claim(score) end
	self.ronda, self.pred = nil, nil
end

-- entra a mitad (o tras perder un paso): reconstruye desde la instantánea del servidor
function C:_espectar(d: any)
	local inst = d.instantanea
	if not inst then return end
	self.ronda = L.Ronda.desde(inst)
	self:_limpiarLineas()
	for _, l in inst.lineas do
		local j = { id = l.id, slot = l.slot }
		self.lineas[l.slot] = VFX.crearLinea(self.zona, l.slot, self:_estilo(j), l.id == self.yo.UserId)
	end
	self:_repredecir()
	self:_conectarCompas()
end

-------------------------------------------------------------------------------- compás (pulso visual y sonoro)
function C:_conectarCompas()
	if self.cCompas then return end
	local ultimo = -1
	self.cCompas = RunService.RenderStepped:Connect(function()
		local r = self.ronda
		if not r then return end
		local ahora = self:_ahora()
		local g = r:golpeAhora(ahora)
		local entero = math.floor(g)
		self:_ui("pulso", false, g - entero)        -- el anillo se cierra hacia el siguiente tiempo
		if entero > ultimo and entero >= 1 then
			ultimo = entero
			local fuerte = entero % 4 == 0
			self:_sonar(if fuerte then "pulso_acento" else "pulso_tic")
			self:_ui("pulso", true, 0)
			CZ.pulso(self.zona, fuerte)
			self:_repredecir()                       -- la predicción avanza una casilla
			local restante = L.RONDA_MAX_S - L.segundosHasta(entero)
			self:_ui("tiempo", math.max(0, restante))
		end
		-- cabezas: deslizamiento suave dentro del tiempo
		local frac = math.clamp(g - entero, 0, 1)
		for _, linea in self.lineas do VFX.interpolar(linea, frac) end
	end)
end

function C:_camaraJuego()
	VFX.camara(self.zona, if movil() then "Camara_Juego_Movil" else "Camara_Juego", 0.8)
end

function C:_tarjetas()
	local r = self.ronda
	if not r then return end
	local lista = {}
	local marc = {}
	for _, m in (self.partida and self.partida.marcador) or {} do marc[m.slot] = m end
	for _, s in r.orden do
		local ln = r.lineas[s]
		table.insert(lista, { slot = s, nombre = ln.nombre, vivo = ln.vivo, dorados = ln.girosDorados, puntos = ln.puntos,
			rondas = marc[s] and marc[s].rondas or 0, yo = s == self.miSlot, bot = ln.bot })
		CZ.marcador(self.zona, s, { rondas = marc[s] and marc[s].rondas or 0, vivo = ln.vivo, activo = true })
	end
	self:_ui("tarjetas", lista)
end

-------------------------------------------------------------------------------- limpieza
function C:_restaurarTouch()
	if self.touchAntes ~= nil then GuiService.TouchControlsEnabled = self.touchAntes; self.touchAntes = nil end
end
function C:_desconectar()
	if self.cEntrada then self.cEntrada:Disconnect(); self.cEntrada = nil end
	if self.cCompas then self.cCompas:Disconnect(); self.cCompas = nil end
end
function C:_limpiarLineas()
	for _, linea in self.lineas do VFX.destruirLinea(linea) end
	self.lineas = {}
end
function C:_terminarLocal()
	self:_restaurarTouch()
	self:_desconectar()
	self:_limpiarLineas()
	if self.ctx.musica then self.ctx.musica(nil) end
	VFX.camara(self.zona, nil, 0.6)
	self.ronda, self.pred = nil, nil
end

function C:destruir()
	self:_terminarLocal()
	for _, c in self.conexiones do c:Disconnect() end
	self.conexiones = {}
end

return C
