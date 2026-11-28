--[[
	OrquestaJuego (ModuleScript, CLIENTE) · La Orquesta del Granero — controlador de partida (director y público).
	Sustituye a LLUVIA DE NOTAS dentro de LobbyMinigames: mismo id de cobro "notes", misma posición (Lobby.minigameAt("notes")).

	  local Orquesta = require(ReplicatedStorage.Minijuegos.Orquesta.OrquestaJuego)
	  local juego = Orquesta.nuevo({
	      zona = zonaModel, settings = settings,                      -- settings.offset de Calibrate (latencia de audio, 0..0,3 s)
	      claim = function(score) claim("notes", score, "LA ORQUESTA DEL GRANERO") end,
	      sonar = function(clave, velocidad) ... end,                 -- SonidosOrquestaConfig.JUEGO[clave] (velocidad = PlaybackSpeed opcional)
	      musica = function(clave, velocidad, desde) ... end,         -- clave nil = parar; desde = segundos ya transcurridos (entrar a mitad)
	      ui = controladorUI,                                          -- construye OrquestaUIConfig.Pantallas (métodos abajo)
	      alTerminar = function() ... end,
	  })
	  juego:empezar(eleccion, amplia) · juego:gesto("Izq") · juego:palmada() · juego:bajar() · juego:verReglas() · juego:volverMenu() · juego:destruir()

	El atril se ocupa con el ProximityPrompt «Dirigir» (lo crea el servidor): el servidor avisa "atril" y este cliente abre el menú
	si el director soy yo. Los demás jugadores cerca de la zona son PÚBLICO: ven el HUD de palmas y llenan el Ovaciómetro.

	Métodos que usa del controlador de UI (ctx.ui):
	  mostrar(pantalla, datos) / ocultar(pantalla) · pantalla: "menu" | "reglas" | "cuenta" | "hud" | "publico" | "resultados"
	      menu = { pieza = {id, nombre, bpm}, musicos = { {especie, familia, bravos, libre} }, eleccion, bravos, menuHasta }
	  cuenta(n)                         4,3,2,1 al tempo de la pieza; 0 = ¡ya!
	  pulso(fuerte, golpe)              cada tiempo (fuerte = primer tiempo del compás) → late la batuta / la rosa
	  aviso(sec)                        la flecha de la rosa de esa sección se ilumina UN tiempo antes de su entrada
	  juicio(tipo, sec)                 perfecto | bien | justo | desafinado | fallo | vacio
	  armonia(cadena, nivel)            cadena de entradas seguidas y nivel 0..4 (x1 · x1,25 · x1,5 · x1,75 · x2)
	  ovacion(frac, llena)              0..1 · llena = +10 % de notas para todos
	  progreso(frac, restante)          de la pieza (0..1) y segundos que quedan
	  palmada(buena)                    sólo público: true a tiempo / false a destiempo (respuesta local inmediata)
	  director(nombre | nil)            quién dirige (cartel del atril para el público)
	  resultados({ rango, precision, puntos, cadenaMax, nivelMax, cuenta, score, ovacionLlena, soyDirector, pieza })

	Controles del DIRECTOR (se da la entrada hacia la sección que el animal anuncia):
	  PC: A/← = izquierda (verde, ◄) · W/↑ = arriba (ámbar, ▲) · D/→ = derecha (azul, ►) · S/↓ = abajo (rosa, ▼) · mando: cruceta.
	  Móvil: DESLIZAR en cualquier parte de la pantalla hacia la sección (se dispara al cruzar el umbral, sin esperar a soltar)
	  o tocar las 4 flechas de la rosa del HUD (llaman a juego:gesto(sec)). Durante la pieza se ocultan joystick y salto nativos
	  (el director está fijo en el atril) y se restauran SIEMPRE al acabar. Las esquinas inferiores no llevan UI.
	PÚBLICO: botón PALMAS del HUD (centro abajo, fuera de las esquinas), tecla C o botón X del mando. El público sigue andando.

	Juicio: el director se juzga EN LOCAL con OrquestaLogica (respuesta inmediata) y el servidor repite el juicio con la misma lógica;
	las notas que se cobran son las del servidor ("fin").
]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local base = script.Parent
local L = require(base:WaitForChild("OrquestaLogica"))
local VFX = require(base:WaitForChild("VFXOrquesta"))
local CZ = require(base:WaitForChild("ConstruirZonaOrquesta"))
-- (Mixing Line) los personajes viven en ReplicatedStorage.DancingLine.Animales
local carpetaAnimales = ReplicatedStorage:WaitForChild("DancingLine"):WaitForChild("Animales")
local modPO = base:FindFirstChild("PersonajesOrquesta") or carpetaAnimales:WaitForChild("PersonajesOrquesta")
local PO = if modPO then require(modPO :: ModuleScript) :: any else nil
local modS = base:FindFirstChild("SonidosOrquestaConfig")
local S = if modS then require(modS :: ModuleScript) :: any else nil

local C = {}
C.__index = C
C.UMBRAL_DESLIZ = 0.045      -- fracción del lado corto de la pantalla para reconocer un deslizamiento
C.FRANJA_HUD = 0.14          -- toques que EMPIEZAN en el 14 % superior no son gestos (barra de ovación / progreso)

local TECLAS: { [Enum.KeyCode]: string } = {
	[Enum.KeyCode.A] = "Izq", [Enum.KeyCode.Left] = "Izq", [Enum.KeyCode.DPadLeft] = "Izq",
	[Enum.KeyCode.W] = "Arr", [Enum.KeyCode.Up] = "Arr", [Enum.KeyCode.DPadUp] = "Arr",
	[Enum.KeyCode.D] = "Der", [Enum.KeyCode.Right] = "Der", [Enum.KeyCode.DPadRight] = "Der",
	[Enum.KeyCode.S] = "Aba", [Enum.KeyCode.Down] = "Aba", [Enum.KeyCode.DPadDown] = "Aba",
}
local TECLAS_PALMA: { [Enum.KeyCode]: boolean } = { [Enum.KeyCode.C] = true, [Enum.KeyCode.ButtonX] = true }

local function movil(): boolean return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled end

function C.nuevo(ctx: any)
	local self = setmetatable({}, C)
	self.ctx = ctx
	self.zona = ctx.zona
	self.yo = Players.LocalPlayer
	self.offset = math.clamp(ctx.settings and ctx.settings.offset or 0, 0, 0.3)
	self.conexiones = {}
	self.estado = "inactivo"      -- inactivo | menu | reglas | cuenta | juego | publico | resultados
	self.remoto = base:WaitForChild("OrquestaRemoto") :: RemoteEvent
	self.toques = {} :: { [InputObject]: any }
	self:prepararPersonajes()
	table.insert(self.conexiones, self.remoto.OnClientEvent:Connect(function(tipo, datos) self:_red(tipo, datos) end))
	table.insert(self.conexiones, UserInputService.InputBegan:Connect(function(i, gp) self:_entradaComienza(i, gp) end))
	table.insert(self.conexiones, UserInputService.InputChanged:Connect(function(i) self:_entradaCambia(i) end))
	table.insert(self.conexiones, UserInputService.InputEnded:Connect(function(i) self.toques[i] = nil end))
	self.remoto:FireServer("estado")
	return self
end

function C:_ui(metodo: string, ...)
	local ui = self.ctx.ui
	if ui and ui[metodo] then ui[metodo](ui, ...) end
end
function C:_sonar(clave: string, velocidad: number?) if self.ctx.sonar then self.ctx.sonar(clave, velocidad) end end
function C:_ahora(): number return workspace:GetServerTimeNow() end
function C:_ir(estado: string, datos: any?)
	if self.estado ~= "inactivo" and self.estado ~= estado then self:_ui("ocultar", self.estado) end
	self.estado = estado
	if estado ~= "inactivo" then self:_ui("mostrar", estado, datos) end
end

-------------------------------------------------------------------------------- personajes
function C:prepararPersonajes()
	if self.fuelle or not PO then return end
	local function cf(nombre)
		local a = CZ.ancla(self.zona, nombre)
		return if a then a.WorldCFrame else CFrame.new()
	end
	self.fuelle, self.animFuelle = PO.crearGolem(cf("PuntoGolem"), self.zona)
	self.remigio, self.animRemigio = PO.crear("remigio_pajares", cf("PuntoNPC_Acomodador"), self.zona)
	self.lula, self.animLula = PO.crear("lula_clavijas", cf("PuntoNPC_Afinadora"), self.zona)
	if self.animFuelle then self.animFuelle:base_("esperar", 0.2) end
	VFX.sentarMusicos(self.zona, L.POR_DEFECTO)
end

function C:_decir(quien: string, situacion: string, datos: any?)
	if not PO then return end
	-- (Mixing Line) mientras dirige, los bocadillos le taparían la orquesta y la rosa
	if self.soyDirector and (self.estado == "cuenta" or self.estado == "hud") then return end
	local m = if quien == "remigio_pajares" then self.remigio elseif quien == "lula_clavijas" then self.lula else self.fuelle
	if m then PO.decir(m, quien, situacion, datos) end
end

-------------------------------------------------------------------------------- menú del atril (sólo el director)
function C:_menu(datos: any)
	local bravos = datos.bravos or 0
	local libres = {}
	for _, m in L.MUSICOS do
		table.insert(libres, { especie = m.especie, familia = m.familia, bravos = m.bravos, libre = bravos >= m.bravos })
	end
	local pz = L.PIEZAS[datos.pieza]
	self.eleccion = self.eleccion or table.clone(L.POR_DEFECTO)
	self:_decir("fuelle", "saludo")
	if self.animFuelle then self.animFuelle:accion("dar_la") end
	self:_ir("menu", { pieza = { id = pz.id, nombre = pz.nombre, bpm = pz.bpm }, musicos = libres, eleccion = self.eleccion,
		bravos = bravos, menuHasta = datos.menuHasta })
end
function C:elegir(sec: string, especie: string)   -- desde el menú: cambia el animal de una sección (vista previa en las gradas)
	if self.estado ~= "menu" or not L.DIR[sec] then return end
	self.eleccion = self.eleccion or table.clone(L.POR_DEFECTO)
	self.eleccion[sec] = especie
	VFX.sentarMusicos(self.zona, self.eleccion)
	self:_sonar("ui_click")
end
function C:verReglas() if self.estado == "menu" then self:_ir("reglas") end end
function C:volverMenu() if self.estado == "reglas" and self.datosMenu then self:_menu(self.datosMenu) end end
function C:empezar(eleccion: any?, amplia: boolean?)
	if self.estado ~= "menu" and self.estado ~= "reglas" then return end
	self.remoto:FireServer("empezar", { eleccion = eleccion or self.eleccion, amplia = amplia == true })
	self:_sonar("ui_click")
end
function C:bajar()
	self.remoto:FireServer("bajar")
	self:_terminarLocal()
	self:_ir("inactivo")
	if self.ctx.alTerminar then self.ctx.alTerminar() end
end

-------------------------------------------------------------------------------- red
function C:_red(tipo: string, d: any)
	if tipo == "atril" then
		self.directorId = d.director
		self:_ui("director", d.nombre)
		if d.director == self.yo.UserId then
			self.datosMenu = d
			self:_menu(d)
		elseif not d.director then
			if self.estado == "menu" or self.estado == "reglas" then self:_ir("inactivo") end
			VFX.sentarMusicos(self.zona, L.POR_DEFECTO)
			self:_decir("fuelle", "esperar", { p = L.PIEZAS[L.piezaDelDia(self:_ahora())].nombre })
		end
	elseif tipo == "inicio" then
		self:_iniciar(d)
	elseif tipo == "estado" then
		self.directorId = d.director
		self:_ui("director", d.nombre)
		if d.partida and self:_ahora() < d.partida.t0 + L.partitura(d.partida.pieza).duracion then
			self:_iniciar({ director = d.director, nombre = d.nombre, pieza = d.partida.pieza, t0 = d.partida.t0,
				eleccion = d.partida.eleccion, amplia = d.partida.amplia })
			self:_ui("ovacion", d.partida.ovacion or 0, d.partida.llena == true)
			CZ.ovacion(self.zona, d.partida.ovacion or 0)
		end
	elseif tipo == "entrada" then
		self:_entradaServidor(d)
	elseif tipo == "ovacion" then
		self:_ui("ovacion", d.valor, d.llena)
		VFX.ovacion(self.zona, d.valor, d.recien, { sonar = self.ctx.sonar })
		if d.recien then
			self:_decir("remigio_pajares", "ovacion_llena")
			if self.animRemigio then self.animRemigio:accion("emocionarse") end
		end
	elseif tipo == "fin" then
		self:_fin(d)
	end
end

-------------------------------------------------------------------------------- partida
-- (Mixing Line) el público lejano no se entera: ni HUD, ni cámara, ni música
function C:dejarDeMirar()
	if self.soyDirector or self.estado == "inactivo" then return end
	self:_terminarLocal()
	self:_ir("inactivo")
	self.P = nil
	if self.ctx.alTerminar then self.ctx.alTerminar() end
end

function C:_iniciar(d: any)
	if d.director ~= self.yo.UserId and self.ctx.cerca and not self.ctx.cerca() then
		self.soyDirector = false
		return
	end
	for _, m in { self.fuelle, self.remigio, self.lula } do
		if m and PO and PO.callar then PO.callar(m) end
	end
	local P = L.partitura(d.pieza)
	self.P = P
	self.t0 = d.t0
	self.soyDirector = d.director == self.yo.UserId
	self.eleccion = d.eleccion
	self.dir = if self.soyDirector then L.Director.nuevo(d.pieza, d.amplia) else nil
	self.ovLocal = L.Ovacion.nuevo(P.bpm)   -- sólo para la respuesta inmediata de mis palmas
	self.iAviso = 1
	self.ultimoGolpe = -math.huge
	self.ultimaCuenta = nil
	self.ovacionLocal = 0
	self.musicaSonando = false
	self.resultadoLocal = nil
	VFX.sentarMusicos(self.zona, d.eleccion)
	CZ.ovacion(self.zona, 0)
	self:_ui("ovacion", 0, false)

	local tn = self:_ahora()
	local tIntro = (self.t0 - 4 * P.beat) - tn         -- s hasta la cuenta atrás
	if tIntro > 0.5 then
		VFX.recorrido(self.zona, if movil() then "intro_movil" else "intro", tIntro)
		self:_decir("fuelle", "la")
		if self.animFuelle then self.animFuelle:accion("dar_la") end
		if self.animLula then self.animLula:accion("golpear_diapason") end
	else
		self:_camaraJuego()
	end
	if self.soyDirector then
		self:_ir("cuenta")
		if movil() then
			if self.touchAntes == nil then self.touchAntes = GuiService.TouchControlsEnabled end
			GuiService.TouchControlsEnabled = false
		end
	else
		self:_ir("publico")
		self:_decir("remigio_pajares", "publico")
		if self.animRemigio then self.animRemigio:accion("dirigir_aplauso") end
	end
	if self.cPaso then self.cPaso:Disconnect() end
	self.cPaso = RunService.RenderStepped:Connect(function() self:_paso() end)
end

function C:_camaraJuego()
	if self.soyDirector then
		VFX.camara(self.zona, if movil() then "Camara_Juego_Movil" else "Camara_Juego", 0.8)
	else
		VFX.camara(self.zona, nil, 0.6)     -- el público conserva su cámara (puede andar y mirar)
	end
end

-- cada frame: cuenta, pulso, avisos (un tiempo antes), fallos locales, progreso, final
function C:_paso()
	local P = self.P
	if not P then return end
	local t = self:_ahora() - self.t0              -- tiempo visual / sonoro (s desde el golpe 0)
	local g = t / P.beat
	-- cuenta atrás: golpes -4..-1 → 4,3,2,1; golpe 0 → ¡ya!
	if g >= -4 and g < 0.5 then
		local n = if g < 0 then -math.floor(g) else 0
		if n ~= self.ultimaCuenta then
			self.ultimaCuenta = n
			self:_ui("cuenta", n)
			if n > 0 then self:_sonar("cuenta_" .. (5 - n)) end
			if n == 4 then
				self:_camaraJuego()
				self:_decir("fuelle", "cuenta")
				if self.animFuelle and PO then PO.cuentaAtras(self.animFuelle, P.bpm) end
			end
			if n == 0 then
				VFX.disparar(self.zona, "inicio", { sonar = self.ctx.sonar })
				if self.soyDirector then self:_ir("hud") end
				if self.animFuelle and PO then PO.dirigir(self.animFuelle, P.bpm, 0) end
			end
		end
	end
	-- música (una vez; si entro a mitad, desde donde vaya)
	if not self.musicaSonando and t >= 0 and t < P.duracion then
		self.musicaSonando = true
		if self.ctx.musica then self.ctx.musica(P.pieza.musica, 1, t) end
	end
	-- pulso
	local gEntero = math.floor(g)
	if gEntero ~= self.ultimoGolpe and g >= 0 and t < P.duracion then
		self.ultimoGolpe = gEntero
		self:_ui("pulso", gEntero % 4 == 0, gEntero)
	end
	-- avisos un tiempo antes
	local E = P.entradas
	while self.iAviso <= #E and E[self.iAviso].aviso <= g do
		local e = E[self.iAviso]
		self.iAviso += 1
		if g - e.aviso < 0.5 then
			VFX.aviso(self.zona, e.sec, P.beat, { sonar = self.ctx.sonar })
			self:_ui("aviso", e.sec)
			if self.animFuelle and PO then PO.darEntrada(self.animFuelle, e.sec, P.bpm) end   -- Maese Fuelle señala con la batuta
		end
	end
	-- fallos locales del director (sin gracia: la respuesta es inmediata; el servidor espera 0,3 s más)
	if self.dir then
		for _, r in self.dir:caducar(t - self.offset, 0) do self:_mostrarJuicio(r) end
	end
	self:_ui("progreso", math.clamp(t / P.duracion, 0, 1), math.max(0, P.duracion - t))
	-- final local (el servidor manda "fin" ~0,8 s después; si no llega, se muestra el resultado local)
	if t > P.duracion + 0.2 and not self.resultadoLocal then
		self.resultadoLocal = if self.dir then self.dir:resultado(self.ovLocalLlena) else { rango = "Aplausos" }
		if self.ctx.musica then self.ctx.musica(nil) end
		local mio = self.t0
		task.delay(3, function()
			if self.t0 == mio and self.estado ~= "resultados" and self.estado ~= "inactivo" then
				self:_fin({ res = self.resultadoLocal, scores = {}, ovacionLlena = false, local_ = true })
			end
		end)
	end
end

-------------------------------------------------------------------------------- juicio
function C:_mostrarJuicio(r: any)
	if r.tipo == "vacio" then
		self:_ui("juicio", "vacio", nil)
		self:_sonar("gesto_vacio")
		return
	end
	local fam = L.familia((self.eleccion and self.eleccion[r.sec]) or L.POR_DEFECTO[r.sec])
	VFX.entrada(self.zona, r.sec, r.tipo, { sonar = self.ctx.sonar, mio = true })
	if r.tipo == "perfecto" or r.tipo == "bien" or r.tipo == "justo" then
		local vel = if S then S.velocidadNota(fam, r.nota) else 1
		self:_sonar("nota_" .. fam, vel)
	end
	self:_ui("juicio", r.tipo, r.sec)
	local nivelAntes = self.nivelVisto or 0
	self.nivelVisto = r.nivel or 0
	self:_ui("armonia", r.armonia or 0, r.nivel or 0)
	if (r.nivel or 0) > nivelAntes then
		VFX.armonia(self.zona, r.nivel, { sonar = self.ctx.sonar })
		if r.nivel >= 3 then self:_decir("fuelle", "armonia", { a = r.nivel }) end
	elseif nivelAntes > 0 and (r.nivel or 0) == 0 then
		VFX.armonia(self.zona, 0, { sonar = self.ctx.sonar })
	end
	if r.tipo == "perfecto" and (r.armonia or 0) % 8 == 0 then self:_decir("lula_clavijas", "perfecta") end
	if r.tipo == "fallo" and math.random() < 0.25 then self:_decir("lula_clavijas", "fallo", { e = L.NOMBRE_SECCION[r.sec] }) end
end

-- el servidor confirma cada entrada a todos: el público ve y oye a la orquesta (el director ya lo vio en local)
function C:_entradaServidor(d: any)
	if self.soyDirector or not self.P then return end
	local e = self.P.entradas[d.i]
	if not e then return end
	self:_mostrarJuicio({ tipo = d.tipo, sec = e.sec, nota = e.nota, armonia = d.armonia, nivel = d.nivel })
end

-------------------------------------------------------------------------------- entrada
function C:gesto(sec: string)
	if not (self.dir and self.P and L.DIR[sec]) then return end
	local tToque = self:_ahora() - self.offset
	local t = tToque - self.t0
	if t < -self.P.beat or t > self.P.duracion + 0.5 then return end
	VFX.batuta(self.zona, sec, { sonar = self.ctx.sonar })
	self.remoto:FireServer("gesto", sec, tToque)
	local r = self.dir:gesto(sec, t)
	self:_mostrarJuicio(r)
	if r.tipo == "perfecto" then
		local _, recien = self.ovLocal:perfecto()
		if recien then self.ovLocalLlena = true end
	end
end

function C:palmada()
	if self.soyDirector or not self.P then return end
	local tToque = self:_ahora() - self.offset
	local t = tToque - self.t0
	if t < 0 or t > self.P.duracion then return end
	local buena = self.ovLocal:palmada("yo", t)
	if buena == nil then return end            -- demasiado seguidas
	self.remoto:FireServer("palmada", tToque)
	self:_ui("palmada", buena)
	VFX.palmada(self.zona, { sonar = self.ctx.sonar })
end

function C:_entradaComienza(i: InputObject, gp: boolean)
	if self.estado == "inactivo" then return end
	if i.UserInputType == Enum.UserInputType.Keyboard or i.UserInputType == Enum.UserInputType.Gamepad1 then
		if gp then return end
		local sec = TECLAS[i.KeyCode]
		if sec and self.dir then self:gesto(sec); return end
		if TECLAS_PALMA[i.KeyCode] and not self.soyDirector then self:palmada() end
	elseif i.UserInputType == Enum.UserInputType.Touch and self.dir and not gp then
		local vp = workspace.CurrentCamera.ViewportSize
		if i.Position.Y < vp.Y * C.FRANJA_HUD then return end
		self.toques[i] = { origen = Vector2.new(i.Position.X, i.Position.Y), hecho = false }
	end
end

-- deslizamiento: se reconoce al cruzar el umbral (no al soltar) para que la entrada caiga en el tiempo
function C:_entradaCambia(i: InputObject)
	local tq = self.toques[i]
	if not tq or tq.hecho then return end
	local vp = workspace.CurrentCamera.ViewportSize
	local d = Vector2.new(i.Position.X, i.Position.Y) - tq.origen
	local sec = L.direccionDe(d.X, d.Y, math.min(vp.X, vp.Y) * C.UMBRAL_DESLIZ)   -- pantalla: y+ = abajo
	if sec then
		tq.hecho = true
		self:gesto(sec)
	end
end

-------------------------------------------------------------------------------- final
function C:_fin(d: any)
	if self.estado == "resultados" or not self.P then return end
	local res = d.res or {}
	local soyDirector = self.soyDirector
	if soyDirector and self.dir then
		local loc = self.dir:resultado(d.ovacionLlena)
		res.cuenta = loc.cuenta                  -- el desglose de mi pantalla (el servidor no lo manda)
	end
	-- (Mixing Line) por la red, una tabla con claves de número sueltas llega
	-- con las claves en texto: se mira de las dos formas (si no, no se cobraba)
	local score = d.scores and (d.scores[self.yo.UserId] or d.scores[tostring(self.yo.UserId)])
	if score and score > 0 and self.ctx.claim then self.ctx.claim(score) end
	VFX.final(self.zona, res.rango or "Aplausos", { sonar = self.ctx.sonar })
	VFX.recorrido(self.zona, "final", 3.4)
	local rango = res.rango or "Aplausos"
	if PO and self.animFuelle then PO.rango(self.animFuelle, rango) end
	self:_decir("fuelle", if rango == "Bravo" then "bravo" elseif rango == "Aplausos" then "aplausos" else "silencio", { n = self.yo.DisplayName })
	if rango == "Bravo" then
		self:_decir("remigio_pajares", "bravo")
		if self.animRemigio then self.animRemigio:accion("emocionarse") end
		if self.animLula then self.animLula:accion("saltitos") end
	elseif rango == "Silencio" then
		self:_decir("remigio_pajares", "silencio")
	end
	self:_terminarLocal(true)
	self:_ir("resultados", { rango = rango, precision = res.precision, puntos = res.puntos, cadenaMax = res.cadenaMax,
		nivelMax = res.nivelMax, cuenta = res.cuenta, score = score or 0, ovacionLlena = d.ovacionLlena == true,
		soyDirector = soyDirector, pieza = self.P.pieza.nombre })
end

function C:cerrarResultados()
	if self.estado ~= "resultados" then return end
	VFX.camara(self.zona, nil, 0.6)
	self:_ir("inactivo")
	self.P = nil
	if self.ctx.alTerminar then self.ctx.alTerminar() end
end

-------------------------------------------------------------------------------- limpieza
function C:_restaurarTouch()
	if self.touchAntes ~= nil then GuiService.TouchControlsEnabled = self.touchAntes; self.touchAntes = nil end
end
function C:_terminarLocal(conservarCamara: boolean?)
	self:_restaurarTouch()
	if self.cPaso then self.cPaso:Disconnect(); self.cPaso = nil end
	if self.ctx.musica then self.ctx.musica(nil) end
	if not conservarCamara then VFX.camara(self.zona, nil, 0.6) end
	if self.animFuelle then self.animFuelle:base_("esperar", 0.3) end
	table.clear(self.toques)
	self.dir = nil
	self.nivelVisto = 0
	self.ovLocalLlena = false
end

function C:destruir()
	self:_terminarLocal()
	for _, c in self.conexiones do c:Disconnect() end
	self.conexiones = {}
	VFX.limpiar(self.zona)
end

return C
