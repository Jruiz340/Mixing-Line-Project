--[[
	CampanasJuego (ModuleScript, CLIENTE) · La Campanería — controlador de partida cooperativa (6 campanas, 1 jugador = 1 campana).
	Recompensa NUEVA "campanas" (claro nuevo del lobby, Lobby.minigameAt("campanas")). Ver IMPLEMENTACION.md.

	  local Campanas = require(ReplicatedStorage.Minijuegos.Campanas.CampanasJuego)
	  local juego = Campanas.nuevo({
	      zona = zonaModel, settings = settings,                      -- settings.offset de Calibrate (latencia de audio, 0..0,3 s)
	      claim = function(score) claim("campanas", score, "LA CAMPANERÍA") end,
	      sonar = function(clave, velocidad) ... end,                 -- SonidosCampanasConfig.JUEGO[clave]
	      bucle = function(clave, activo) ... end,                    -- opcional: sonidos en bucle (campana_i_sostenida)
	      musica = function(clave, velocidad, desde) ... end,         -- clave nil = parar; desde = segundos ya transcurridos
	      ui = controladorUI,                                          -- construye CampanasUIConfig.Pantallas (métodos abajo)
	      alTerminar = function() ... end,
	  })
	  juego:tanir() · juego:soltar() · juego:salir() · juego:cerrarResultados() · juego:destruir()

	Para unirse basta PISAR un círculo (el servidor lo detecta): no hay menú. Durante la espera se ve quién tiene cada campana.
	Los que no tienen campana son PÚBLICO: ven y oyen el repique, pero no juegan ni cobran.

	Métodos que usa del controlador de UI (ctx.ui):
	  mostrar(pantalla, datos) / ocultar(pantalla) · pantalla: "espera" | "cuenta" | "hud" | "resultados"
	      espera = { campanas = {[1..6] = userId|0}, hasta, cancion = {id, nombre, bpm}, miCampana | nil }
	  campanas(tabla, miCampana)        quién toca cada campana (retratos del HUD; 0 = autómata)
	  cuenta(n)                         4,3,2,1 al tempo de la canción; 0 = ¡ya!
	  pulso(fuerte, golpe)              cada tiempo → late la campanita del HUD
	  proxima(dGolpes, sostenida)       tiempos que faltan para MI próxima nota (anillo que se cierra) · nil = no hay
	  juicio(tipo, campana)             perfecto | bien | justo | fallo | vacio | sostenida | soltada
	  sostener(activo)                  mantener pulsado: barra de la nota larga
	  frase(f, estado, armonia)         "perfecta" | "rota" · armonia 0..1 (frases perfectas / total)
	  progreso(frac, restante)
	  resultados({ rango, precision, armonia, score, cuenta, cancion, miCampana, humanos })

	Controles (una sola acción: TAÑER; las notas largas se mantienen):
	  PC: Espacio o clic izquierdo · mando: botón A / X · Móvil: botón TAÑE del HUD (centro abajo, fuera de las esquinas) o tocar
	  en cualquier parte de la mitad inferior. Durante la canción se ocultan joystick y salto nativos (el campanero está fijo en su
	  círculo) y se restauran SIEMPRE al acabar.

	Juicio: mi campana se juzga EN LOCAL con CampanasLogica (respuesta inmediata) y el servidor repite el juicio; las notas que se
	cobran son las del servidor ("fin"). Las campanas libres las toca un autómata de latón: su resultado sale de L.bot(semilla, i),
	igual en todos los clientes y en el servidor, sin red.
]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local base = script.Parent
local L = require(base:WaitForChild("CampanasLogica"))
local VFX = require(base:WaitForChild("VFXCampanas"))
local CZ = require(base:WaitForChild("ConstruirZonaCampanas"))
-- (Mixing Line) los personajes viven en ReplicatedStorage.DancingLine.Animales
local carpetaAnimales = ReplicatedStorage:WaitForChild("DancingLine"):WaitForChild("Animales")
local modPC = base:FindFirstChild("PersonajesCampanas") or carpetaAnimales:WaitForChild("PersonajesCampanas")
local PC = if modPC then require(modPC :: ModuleScript) :: any else nil

local C = {}
C.__index = C
C.FRANJA_TOQUE = 0.45        -- en móvil, un toque que empieza en el 45 % inferior de la pantalla también tañe

local TECLAS: { [Enum.KeyCode]: boolean } = {
	[Enum.KeyCode.Space] = true, [Enum.KeyCode.ButtonA] = true, [Enum.KeyCode.ButtonX] = true,
}
local NOMBRE_NOTA = { "Do", "Re", "Mi", "Sol", "La", "Do agudo" }

local function movil(): boolean return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled end

function C.nuevo(ctx: any)
	local self = setmetatable({}, C)
	self.ctx = ctx
	self.zona = ctx.zona
	self.yo = Players.LocalPlayer
	self.offset = math.clamp(ctx.settings and ctx.settings.offset or 0, 0, 0.3)
	self.conexiones = {}
	self.estado = "inactivo"      -- inactivo | espera | cuenta | hud | resultados
	self.remoto = base:WaitForChild("CampanasRemoto") :: RemoteEvent
	self.pulsando = {} :: { [any]: boolean }
	self.campanas = { 0, 0, 0, 0, 0, 0 }
	self:prepararPersonajes()
	table.insert(self.conexiones, self.remoto.OnClientEvent:Connect(function(tipo, datos) self:_red(tipo, datos) end))
	table.insert(self.conexiones, UserInputService.InputBegan:Connect(function(i, gp) self:_entradaComienza(i, gp) end))
	table.insert(self.conexiones, UserInputService.InputEnded:Connect(function(i) self:_entradaTermina(i) end))
	self.remoto:FireServer("estado")
	return self
end

function C:_ui(metodo: string, ...)
	local ui = self.ctx.ui
	if ui and ui[metodo] then ui[metodo](ui, ...) end
end
function C:_sonar(clave: string, velocidad: number?) if self.ctx.sonar then self.ctx.sonar(clave, velocidad) end end
function C:_bucle(clave: string, activo: boolean) if self.ctx.bucle then self.ctx.bucle(clave, activo) end end
function C:_ahora(): number return workspace:GetServerTimeNow() end
function C:_ir(estado: string, datos: any?)
	if self.estado ~= "inactivo" and self.estado ~= estado then self:_ui("ocultar", self.estado) end
	self.estado = estado
	if estado ~= "inactivo" then self:_ui("mostrar", estado, datos) end
end
local function datosCancion(id: number): any
	local cn = L.CANCIONES[id]
	return { id = id, nombre = cn.nombre, bpm = cn.bpm }
end

-------------------------------------------------------------------------------- personajes
function C:prepararPersonajes()
	if self.crisol or not PC then return end
	local function cf(nombre)
		local a = CZ.ancla(self.zona, nombre)
		return if a then a.WorldCFrame else CFrame.new()
	end
	self.crisol, self.animCrisol = PC.crearGolem(cf("PuntoGolem"), self.zona)
	self.adelina, self.animAdelina = PC.crear("adelina_repiques", cf("PuntoNPC_Campanera"), self.zona)
	self.gaspar, self.animGaspar = PC.crear("gaspar_cigueno", cf("PuntoNPC_Cartero"), self.zona)
	if self.animCrisol then self.animCrisol:base_("esperar", 0.2) end
end

function C:_decir(quien: string, situacion: string, datos: any?)
	if not PC then return end
	-- (Mixing Line) mientras tocas, los bocadillos taparían los raíles y la campana
	if self.miCampana and (self.estado == "cuenta" or self.estado == "hud") then return end
	local m = if quien == "adelina_repiques" then self.adelina elseif quien == "gaspar_cigueno" then self.gaspar else self.crisol
	if m then PC.decir(m, quien, situacion, datos) end
end

function C:_miCampana(tabla: { number }): number?
	for c = 1, L.N_CAMPANAS do if tabla[c] == self.yo.UserId then return c end end
	return nil
end

-------------------------------------------------------------------------------- red
function C:_red(tipo: string, d: any)
	if tipo == "espera" then
		self:_espera(d)
	elseif tipo == "inicio" then
		self:_iniciar(d)
	elseif tipo == "estado" then
		if d.partida and self:_ahora() < d.partida.t0 + L.partitura(d.partida.cancion).duracion then
			self:_iniciar({ campanas = d.campanas, cancion = d.partida.cancion, semilla = d.partida.semilla, t0 = d.partida.t0,
				armonia = d.partida.armonia })
		else
			self:_espera(d)
		end
	elseif tipo == "nota" then
		self:_notaServidor(d)
	elseif tipo == "frase" then
		self:_frase(d)
	elseif tipo == "fin" then
		self:_fin(d)
	end
end

function C:_espera(d: any)
	if self.P then return end                     -- en partida: la espera de la siguiente llega al acabar
	local antes = self.miCampana
	self.campanas = d.campanas or self.campanas
	self.miCampana = self:_miCampana(self.campanas)
	VFX.circulos(self.zona, self.campanas, self.yo.UserId, false)
	self:_ui("campanas", self.campanas, self.miCampana)
	if self.miCampana and not antes then
		self:_sonar("pisar_circulo")
		self:_decir("golem_fundidor", "saludo")
	end
	local hay = false
	for c = 1, L.N_CAMPANAS do if self.campanas[c] ~= 0 then hay = true end end
	-- (Mixing Line) si sigues en tu círculo, la siguiente espera empieza sola: los
	-- resultados se quedan hasta que los cierras (antes los tapaba la espera)
	if self.estado == "resultados" then return end
	if self.miCampana and (d.hasta or 0) > 0 then
		self:_ir("espera", { campanas = self.campanas, hasta = d.hasta, cancion = datosCancion(d.cancion or 1), miCampana = self.miCampana })
	elseif self.estado == "espera" then
		self:_ir("inactivo")
	end
	if not hay then self:_decir("golem_fundidor", "esperar", { c = L.CANCIONES[d.cancion or 1].nombre }) end
end

function C:salir()
	self.remoto:FireServer("salir")
	if self.estado == "espera" then self:_ir("inactivo") end
	-- (Mixing Line) si la canción ya empezaba (cuenta o juego), también fuera:
	-- tu campana pasa al autómata
	if self.estado == "cuenta" or self.estado == "hud" then
		self:_terminarLocal()
		self:_ir("inactivo")
		self.P = nil
		self.miCampana = nil
		if self.ctx.alTerminar then self.ctx.alTerminar() end
	end
end

-------------------------------------------------------------------------------- partida
-- (Mixing Line) el público lejano no se entera: ni música, ni sonidos, ni efectos
function C:dejarDeMirar()
	if self.miCampana or not self.P then return end
	self:_terminarLocal()
	self:_ir("inactivo")
	self.P = nil
	VFX.limpiar(self.zona)
end

function C:_iniciar(d: any)
	if not self:_miCampana(d.campanas or {}) and self.ctx.cerca and not self.ctx.cerca() then
		self.campanas = d.campanas or self.campanas
		return
	end
	local P = L.partitura(d.cancion)
	self.P = P
	self.t0 = d.t0
	self.semilla = d.semilla
	self.campanas = d.campanas
	self.miCampana = self:_miCampana(d.campanas)
	-- (Mixing Line) por la red, una tabla con claves de número sueltas llega
	-- con las claves en texto: se mira de las dos formas
	local amplia = d.amplia and (d.amplia[self.yo.UserId] or d.amplia[tostring(self.yo.UserId)])
	self.cc = if self.miCampana then L.Campanero.nuevo(d.cancion, self.miCampana, amplia) else nil
	self.idxBot = {} :: { [number]: number }
	self.resueltas = {} :: { [number]: boolean }
	self.armonia = d.armonia or 0
	self.ultimoGolpe = -math.huge
	self.ultimaCuenta = nil
	self.musicaSonando = false
	self.resultadoLocal = nil
	self.sosteniendo = false
	self.iSenal = 1
	VFX.circulos(self.zona, self.campanas, self.yo.UserId, true)
	self:_ui("campanas", self.campanas, self.miCampana)
	local humanos = 0
	for c = 1, L.N_CAMPANAS do if self.campanas[c] ~= 0 then humanos += 1 end end
	VFX.disparar(self.zona, "automata", { campana = 1, sonar = self.ctx.sonar })
	VFX.horno(self.zona, 0.5)

	local tn = self:_ahora()
	local tIntro = (self.t0 - 4 * P.beat) - tn
	if self.miCampana then
		if tIntro > 0.5 then
			VFX.recorrido(self.zona, if movil() then "intro_movil" else "intro", tIntro)
		else
			self:_camaraJuego()
		end
		self:_ir("cuenta")
		if movil() then
			if self.touchAntes == nil then self.touchAntes = GuiService.TouchControlsEnabled end
			GuiService.TouchControlsEnabled = false
		end
	end
	if tIntro > 0.5 then
		VFX.disparar(self.zona, "partitura", { sonar = self.ctx.sonar })
		self:_decir("gaspar_cigueno", "partitura", { h = humanos })
		if self.animGaspar then self.animGaspar:accion("repartir") end
		self:_decir("golem_fundidor", "nota", { b = NOMBRE_NOTA[self.miCampana or 1] })
		if self.animCrisol then self.animCrisol:accion("tararear") end
	end
	if self.cPaso then self.cPaso:Disconnect() end
	self.cPaso = RunService.RenderStepped:Connect(function() self:_paso() end)
end

function C:_camaraJuego()
	if self.miCampana then VFX.camara(self.zona, if movil() then "Camara_Juego_Movil" else "Camara_Juego", 0.8) end
end

-- cada frame: cuenta, pulso, raíles, autómatas, fallos locales, progreso, final
function C:_paso()
	local P = self.P
	if not P then return end
	local t = self:_ahora() - self.t0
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
				self:_decir("golem_fundidor", "cuenta")
				if self.animCrisol and PC then PC.cuentaAtras(self.animCrisol, P.bpm) end
				if self.animAdelina and PC then PC.dindon(self.animAdelina, P.bpm, 0) end
			end
			if n == 0 then
				VFX.disparar(self.zona, "inicio", { sonar = self.ctx.sonar })
				if self.miCampana then self:_ir("hud") end
				if self.animCrisol and PC then PC.martillar(self.animCrisol, P.bpm, 0) end
				if self.animAdelina and PC then PC.soga(self.animAdelina, P.bpm, 0) end
				if self.animGaspar and PC then PC.crotorear(self.animGaspar, P.bpm, 0) end
			end
		end
	end
	if not self.musicaSonando and t >= 0 and t < P.duracion then
		self.musicaSonando = true
		if self.ctx.musica then self.ctx.musica(P.cancion.musica, 1, t) end
	end
	-- pulso
	local gEntero = math.floor(g)
	if gEntero ~= self.ultimoGolpe and g >= 0 and t < P.duracion then
		self.ultimoGolpe = gEntero
		self:_ui("pulso", gEntero % 4 == 0, gEntero)
	end
	-- raíles de luz
	VFX.rieles(self.zona, P, g, self.resueltas)
	-- Tío Crisol señala la campana de la próxima nota humana (un tiempo antes)
	local N = P.notas
	while self.iSenal <= #N and N[self.iSenal].g - 1 <= g do
		local n = N[self.iSenal]
		self.iSenal += 1
		if g - (n.g - 1) < 0.5 and self.campanas[n.campana] ~= 0 and n.g - (self.ultimaSenal or -9) >= 1 then
			self.ultimaSenal = n.g
			if self.animCrisol and PC then PC.senalar(self.animCrisol, n.campana, P.bpm) end
		end
	end
	-- autómatas (campanas libres): resultado determinista con la semilla
	for c = 1, L.N_CAMPANAS do
		if self.campanas[c] == 0 then
			local notas = P.porCampana[c]
			local k = self.idxBot[c] or 1
			while k <= #notas and notas[k].g <= g do
				local n = notas[k]
				if g - n.g < 1 then
					local tipo = L.bot(self.semilla, n.i, n.sostenida)
					VFX.tanido(self.zona, c, tipo, { automata = true, sonar = self.ctx.sonar })
				end
				self.resueltas[n.i] = true
				k += 1
			end
			self.idxBot[c] = k
		end
	end
	-- mi próxima nota (anillo del HUD) y fallos locales (sin gracia)
	if self.cc then
		for _, r in self.cc:caducar(t - self.offset, 0) do self:_mostrarJuicio(r) end
		local prox = nil
		for _, n in P.porCampana[self.miCampana] do
			if n.g + 0.3 >= g and not self.resueltas[n.i] then prox = n; break end
		end
		if prox then self:_ui("proxima", prox.g - g, prox.sostenida) else self:_ui("proxima", nil, false) end
		if self.sosteniendo and self.notaSostenida and g > self.notaSostenida.g + self.notaSostenida.dur + 0.3 then self:soltar() end
	end
	self:_ui("progreso", math.clamp(t / P.duracion, 0, 1), math.max(0, P.duracion - t))
	-- final local (el servidor manda "fin" ~0,8 s después; si no llega, resultado local)
	if t > P.duracion + 0.2 and not self.resultadoLocal then
		self.resultadoLocal = if self.cc then self.cc:resultado() else { precision = 0 }
		if self.ctx.musica then self.ctx.musica(nil) end
		local mio = self.t0
		task.delay(3, function()
			if self.t0 == mio and self.P and self.estado ~= "resultados" then
				local r = self.resultadoLocal
				self:_fin({ rango = L.rangoDe(r.precision or 0), precision = r.precision or 0, armonia = self.armonia, scores = {}, local_ = true })
			end
		end)
	end
end

-------------------------------------------------------------------------------- juicio
function C:_mostrarJuicio(r: any)
	if r.tipo == "vacio" then
		self:_ui("juicio", "vacio", self.miCampana)
		self:_sonar("tano_vacio")
		return
	end
	if r.tipo == "sostenida" or r.tipo == "soltada" then
		self:_ui("juicio", r.tipo, self.miCampana)
		return
	end
	if r.nota then self.resueltas[r.nota] = true end
	VFX.tanido(self.zona, r.campana, r.tipo, { sonar = self.ctx.sonar, mio = true })
	self:_ui("juicio", r.tipo, r.campana)
	if r.tipo == "fallo" and math.random() < 0.3 then
		self:_decir(if math.random() < 0.5 then "adelina_repiques" else "golem_fundidor", "fallo")
	end
	if r.tipo ~= "fallo" and r.sostenida then
		self.notaSostenida = self.P.notas[r.nota]
		if self.sosteniendo then
			VFX.sostener(self.zona, r.campana, true)
			self:_bucle("campana_" .. r.campana .. "_sostenida", true)
			self:_ui("sostener", true)
		end
	end
end

-- el servidor confirma cada nota humana a todos: los demás la ven y la oyen (yo ya la vi en local)
function C:_notaServidor(d: any)
	if not self.P or d.c == self.miCampana then return end
	if self.resueltas[d.i] then return end
	self.resueltas[d.i] = true
	VFX.tanido(self.zona, d.c, d.tipo, { sonar = self.ctx.sonar })
end

function C:_frase(d: any)
	if not self.P then return end
	self.armonia = d.armonia or self.armonia
	VFX.frase(self.zona, d.estado, { sonar = self.ctx.sonar })
	self:_ui("frase", d.f, d.estado, self.armonia)
	if d.estado == "perfecta" then
		VFX.horno(self.zona, 1)
		if self.animCrisol and PC then PC.armonia(self.animCrisol) end
		if math.random() < 0.35 then
			local q = ({ "golem_fundidor", "adelina_repiques", "gaspar_cigueno" })[math.random(1, 3)]
			self:_decir(q, "armonia")
		end
	else
		VFX.horno(self.zona, 0.45)
	end
	if self.P.bpm < 90 and d.f == 3 then self:_decir("gaspar_cigueno", "nostalgia") end
	if self.P.cancion.id == 1 and d.f == 2 then self:_decir("adelina_repiques", "boda") end
end

-------------------------------------------------------------------------------- entrada
function C:tanir()
	if not (self.cc and self.P) then return end
	local tToque = self:_ahora() - self.offset
	local t = tToque - self.t0
	if t < -self.P.beat or t > self.P.duracion + 0.5 then return end
	self.sosteniendo = true
	self.remoto:FireServer("tanir", tToque)
	self:_mostrarJuicio(self.cc:tanir(t))
end

function C:soltar()
	if not self.sosteniendo then return end
	self.sosteniendo = false
	if self.miCampana then
		VFX.sostener(self.zona, self.miCampana, false)
		self:_bucle("campana_" .. self.miCampana .. "_sostenida", false)
	end
	self:_ui("sostener", false)
	if not (self.cc and self.P) then return end
	local tToque = self:_ahora() - self.offset
	self.remoto:FireServer("soltar", tToque)
	local r = self.cc:soltar(tToque - self.t0)
	self.notaSostenida = nil
	if r then self:_mostrarJuicio(r) end
end

function C:_entradaComienza(i: InputObject, gp: boolean)
	if not self.cc then return end
	if gp then return end                                   -- el botón TAÑE del HUD llama a juego:tanir() directamente
	local tipo = i.UserInputType
	local valido = false
	if (tipo == Enum.UserInputType.Keyboard or tipo == Enum.UserInputType.Gamepad1) and TECLAS[i.KeyCode] then
		valido = true
	elseif tipo == Enum.UserInputType.MouseButton1 then
		valido = true
	elseif tipo == Enum.UserInputType.Touch then
		local vp = workspace.CurrentCamera.ViewportSize
		valido = i.Position.Y >= vp.Y * (1 - C.FRANJA_TOQUE)
	end
	if valido then
		self.pulsando[i] = true
		self:tanir()
	end
end

function C:_entradaTermina(i: InputObject)
	if not self.pulsando[i] then return end
	self.pulsando[i] = nil
	if next(self.pulsando) == nil then self:soltar() end
end

-------------------------------------------------------------------------------- final
function C:_fin(d: any)
	if self.estado == "resultados" or not self.P then return end
	local rango = d.rango or "Aplausos"
	local miCampana = self.miCampana
	local loc = if self.cc then self.cc:resultado() else nil
	-- (Mixing Line) claves en texto por la red (si no, no se cobraba)
	local score = d.scores and (d.scores[self.yo.UserId] or d.scores[tostring(self.yo.UserId)])
	local miRes = d.resultados and miCampana and (d.resultados[miCampana] or d.resultados[tostring(miCampana)])
	if score and score > 0 and self.ctx.claim then self.ctx.claim(score) end
	VFX.final(self.zona, rango, { sonar = self.ctx.sonar })
	if miCampana then VFX.recorrido(self.zona, "final", 3.4) end
	if PC and self.animCrisol then PC.rango(self.animCrisol, rango) end
	self:_decir("golem_fundidor", if rango == "Repique" then "bravo" elseif rango == "Aplausos" then "aplausos" else "silencio",
		{ n = self.yo.DisplayName })
	if rango == "Repique" then
		self:_decir("adelina_repiques", "bravo")
		if self.animGaspar then self.animGaspar:accion("aletear") end
	elseif rango == "Silencio" then
		self:_decir("adelina_repiques", "silencio")
		if self.animGaspar then self.animGaspar:accion("suspirar") end
	end
	local humanos = 0
	for c = 1, L.N_CAMPANAS do if self.campanas[c] ~= 0 then humanos += 1 end end
	local cancion = datosCancion(self.P.id)
	self:_terminarLocal(true)
	if miCampana then
		self:_ir("resultados", { rango = rango, precision = (miRes and miRes.precision)
			or (loc and loc.precision) or 0, armonia = d.armonia or 0, score = score or 0, cuenta = loc and loc.cuenta,
			cancion = cancion, miCampana = miCampana, humanos = humanos, precisionEquipo = d.precision or 0 })
	else
		self:_ir("inactivo")
	end
	self.P = nil
	task.delay(6, function()
		if not self.P then VFX.limpiar(self.zona) end
	end)
end

function C:cerrarResultados()
	if self.estado ~= "resultados" then return end
	VFX.camara(self.zona, nil, 0.6)
	self:_ir("inactivo")
	if self.ctx.alTerminar then self.ctx.alTerminar() end
	-- (Mixing Line) y si ya hay otra espera (sigues en el círculo), que se vea
	self.remoto:FireServer("estado")
end

-------------------------------------------------------------------------------- limpieza
function C:_restaurarTouch()
	if self.touchAntes ~= nil then GuiService.TouchControlsEnabled = self.touchAntes; self.touchAntes = nil end
end
function C:_terminarLocal(conservarCamara: boolean?)
	self:_restaurarTouch()
	if self.cPaso then self.cPaso:Disconnect(); self.cPaso = nil end
	if self.ctx.musica then self.ctx.musica(nil) end
	if self.miCampana then
		VFX.sostener(self.zona, self.miCampana, false)
		self:_bucle("campana_" .. self.miCampana .. "_sostenida", false)
	end
	if not conservarCamara then VFX.camara(self.zona, nil, 0.6) end
	CZ.apagarRieles(self.zona)
	if self.animCrisol then self.animCrisol:base_("esperar", 0.3) end
	if self.animAdelina and PC then PC.pulso(self.animAdelina, 100, "idle") end
	if self.animGaspar and PC then PC.pulso(self.animGaspar, 100, "idle") end
	table.clear(self.pulsando)
	self.sosteniendo = false
	self.cc = nil
end

function C:destruir()
	self:_terminarLocal()
	self.P = nil
	for _, c in self.conexiones do c:Disconnect() end
	self.conexiones = {}
	VFX.limpiar(self.zona)
end

return C
