--[[
	CampanasServidor (ModuleScript, SERVIDOR) · La Campanería — círculos de las 6 campanas, autómatas de latón, validación y pago.
	Recompensa NUEVA "campanas" (rate 1, cap 30, cooldown 30): hay que añadirla a Minigames.GAMES y a Lobby.MINIGAMES (ver IMPLEMENTACION.md).
	Va en ServerScriptService.Minijuegos:

	  local CampanasServidor = require(ServerScriptService.Minijuegos.CampanasServidor)
	  CampanasServidor.iniciar(zonaModel)       -- zona construida por ConstruirZonaCampanas (Game_campanas, centro = Lobby.minigameAt("campanas"))

	  -- ProgressService (claimMinigame):
	  if id == "campanas" then score = math.min(tonumber(score) or 0, CampanasServidor.scoreMaximo(player)) end

	Flujo: el primer jugador que pisa un círculo abre la espera (ESPERA_S = 15 s; 3 s si ya están las 6 campanas cogidas). Al acabar la
	espera empieza la canción del día; las campanas libres las toca un autómata de latón, determinista con la semilla de la partida
	(todos los clientes reproducen sus aciertos sin red). Si un jugador se va a mitad, su campana pasa al autómata.

	Red (un RemoteEvent ReplicatedStorage.Minijuegos.Campanas.CampanasRemoto):
	  cliente -> servidor: "tanir", tToque | "soltar", tToque | "salir" | "estado"
	  servidor -> clientes: "espera", {campanas = {[1..6] = userId|0}, hasta, cancion}
	                      | "inicio", {campanas, cancion, semilla, t0, amplia = {[userId]=true}}
	                      | "nota", {c, i, tipo}                 (resultado autoritativo de una campana humana; los demás lo pintan)
	                      | "frase", {f, estado = "perfecta"|"rota", armonia}
	                      | "fin", {rango, precision, armonia, scores = {[userId] = n}, campanas, resultados}
	                      | "estado", instantánea (al entrar a mitad)
	Reloj común: workspace:GetServerTimeNow(). El cliente manda tToque = GetServerTimeNow() - offset de latencia de audio.
]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local carpeta = ReplicatedStorage:WaitForChild("DancingLine"):WaitForChild("Minijuegos"):WaitForChild("Campanas")  -- (Mixing Line)
local L = require(carpeta:WaitForChild("CampanasLogica"))

local CS = {}
CS.DISTANCIA_MAX = 45          -- studs desde el centro de la zona
CS.RADIO_CIRCULO = 2.0         -- studs (los círculos miden 4 de diámetro)
CS.ESPERA_S = 15
CS.ESPERA_LLENO_S = 3
CS.INTRO = 3.0                 -- plano de presentación: Gaspar reparte la partitura, Tío Crisol tararea
CS.CUENTA_GOLPES = 4
CS.TOQUES_POR_SEGUNDO = 14
CS.PAGABLE_S = 180
CS.ESPERA_TRAS_FIN = 6

local zona: Model? = nil
local remoto: RemoteEvent? = nil
local sensores: { [number]: BasePart } = {}
local puntos: { [number]: Attachment } = {}
local ocupantes: { [number]: Player? } = {}          -- campana -> jugador (espera y partida)
local esperaHasta = 0
local partida: any = nil       -- {id, P, t0, semilla, humanos = {[c] = Campanero}, bots = {[c] = desde_t}, idxBot = {[c]=k}, coro, jugadores = {[userId] = c}}
local pagables: { [number]: { score: number, hasta: number } } = {}
local cubeta: { [number]: { n: number, desde: number } } = {}
local guardado: { [Player]: { ws: number, jp: number } } = {}

local function ahora(): number return workspace:GetServerTimeNow() end
local function centro(): Vector3 return if zona and zona.PrimaryPart then zona.PrimaryPart.Position else Vector3.zero end
local function hrpDe(p: Player): BasePart?
	local ch = p.Character
	return ch and ch:FindFirstChild("HumanoidRootPart") :: BasePart?
end
local function cerca(p: Player): boolean
	local h = hrpDe(p)
	return h ~= nil and (h.Position - centro()).Magnitude <= CS.DISTANCIA_MAX
end
local function enviar(p: Player?, ...)
	if not remoto then return end
	if p then remoto:FireClient(p, ...) else remoto:FireAllClients(...) end
end
local function limite(p: Player): boolean
	local t = os.clock()
	local c = cubeta[p.UserId]
	if not c or t - c.desde >= 1 then c = { n = 0, desde = t }; cubeta[p.UserId] = c end
	c.n += 1
	return c.n <= CS.TOQUES_POR_SEGUNDO
end
local function campanaDe(p: Player): number?
	for c = 1, L.N_CAMPANAS do if ocupantes[c] == p then return c end end
	return nil
end
local function tablaCampanas(): { number }
	local t = {}
	for c = 1, L.N_CAMPANAS do t[c] = if ocupantes[c] then (ocupantes[c] :: Player).UserId else 0 end
	return t
end

-- congela al campanero en su punto, mirando hacia fuera (al público), sin teletransportes bruscos
local function fijar(p: Player, c: number?, si: boolean)
	local ch = p.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	if not (ch and hum) then return end
	if si then
		if not guardado[p] then guardado[p] = { ws = hum.WalkSpeed, jp = hum.JumpPower } end
		local a = c and puntos[c]
		if a then ch:PivotTo(a.WorldCFrame + Vector3.new(0, 3, 0)) end
		hum.WalkSpeed = 0; hum.JumpPower = 0
	else
		local g = guardado[p]
		if g then hum.WalkSpeed = g.ws; hum.JumpPower = g.jp end
		guardado[p] = nil
	end
end

function CS.cancionHoy(): number return L.cancionDelDia(ahora()) end

local function emitirEspera()
	enviar(nil, "espera", { campanas = tablaCampanas(), hasta = esperaHasta, cancion = CS.cancionHoy() })
end

-- ¿quién está pisando cada círculo? (sólo fuera de partida)
local function revisarCirculos()
	local cambio = false
	for c = 1, L.N_CAMPANAS do
		local o = ocupantes[c]
		local s = sensores[c]
		if o then
			local h = hrpDe(o)
			if not (o.Parent and h and s and (Vector3.new(h.Position.X, s.Position.Y, h.Position.Z) - s.Position).Magnitude <= CS.RADIO_CIRCULO + 0.6) then
				ocupantes[c] = nil; cambio = true
			end
		end
	end
	for _, p in Players:GetPlayers() do
		if not campanaDe(p) then
			local h = hrpDe(p)
			if h then
				for c = 1, L.N_CAMPANAS do
					local s = sensores[c]
					if not ocupantes[c] and s and (Vector3.new(h.Position.X, s.Position.Y, h.Position.Z) - s.Position).Magnitude <= CS.RADIO_CIRCULO
						and math.abs(h.Position.Y - s.Position.Y) < 6 then
						ocupantes[c] = p; cambio = true
						break
					end
				end
			end
		end
	end
	local n = 0
	for c = 1, L.N_CAMPANAS do if ocupantes[c] then n += 1 end end
	if n == 0 then
		if esperaHasta ~= 0 then esperaHasta = 0; cambio = true end
	elseif esperaHasta == 0 then
		esperaHasta = ahora() + CS.ESPERA_S; cambio = true
	end
	if n == L.N_CAMPANAS and esperaHasta > ahora() + CS.ESPERA_LLENO_S then esperaHasta = ahora() + CS.ESPERA_LLENO_S; cambio = true end
	if cambio then emitirEspera() end
end

local function empezar()
	local id = CS.cancionHoy()
	local P = L.partitura(id)
	local semilla = math.random(1, 2 ^ 30)
	local t0 = ahora() + CS.INTRO + CS.CUENTA_GOLPES * P.beat
	local humanos, bots, jug, amplia = {}, {}, {}, {}
	for c = 1, L.N_CAMPANAS do
		local p = ocupantes[c]
		if p then
			local am = p:GetAttribute("RitmoVentanaAmplia") == true
			humanos[c] = L.Campanero.nuevo(id, c, am)
			jug[p.UserId] = c
			if am then amplia[p.UserId] = true end
			fijar(p, c, true)
		else
			bots[c] = -math.huge
		end
	end
	partida = { id = id, P = P, t0 = t0, semilla = semilla, humanos = humanos, bots = bots, idxBot = {}, coro = L.Coro.nuevo(id), jugadores = jug,
		ausentes = {} }
	esperaHasta = 0
	enviar(nil, "inicio", { campanas = tablaCampanas(), cancion = id, semilla = semilla, t0 = t0, amplia = amplia })
end

local function anotarCoro(i: number, tipo: string)
	local pt = partida
	if not pt then return end
	local e = pt.coro:anotar(i, tipo)
	if e then
		local f = pt.P.notas[i].frase
		enviar(nil, "frase", { f = f, estado = e, armonia = pt.coro:armonia() })
	end
end

local function emitirResultados(lista: { any })
	for _, r in lista do
		if r.nota and (r.tipo == "perfecto" or r.tipo == "bien" or r.tipo == "justo" or r.tipo == "fallo") then
			enviar(nil, "nota", { c = r.campana, i = r.nota, tipo = r.tipo })
			anotarCoro(r.nota, r.tipo)
		end
	end
end

local function tanir(p: Player, tToque: any, soltar: boolean)
	local pt = partida
	if not pt or type(tToque) ~= "number" or tToque ~= tToque then return end
	local c = pt.jugadores[p.UserId]
	local cc = c and pt.humanos[c]
	if not cc or not limite(p) then return end
	local tn = ahora()
	tToque = math.clamp(tToque, tn - 0.5, tn + 0.05)        -- nada del futuro, máx. 0,5 s tarde
	local t = tToque - pt.t0
	if soltar then cc:soltar(t); return end
	local r = cc:tanir(t)
	if r.tipo ~= "vacio" then emitirResultados({ r }) end
end

-- el jugador se va (o sale): su campana pasa al autómata desde ya
local function abandonar(p: Player)
	local pt = partida
	if pt then
		local c = pt.jugadores[p.UserId]
		if c then
			pt.jugadores[p.UserId] = nil
			pt.ausentes[c] = pt.humanos[c]
			pt.humanos[c] = nil
			pt.bots[c] = ahora() - pt.t0
		end
	end
	local c2 = campanaDe(p)
	if c2 then ocupantes[c2] = nil end
	fijar(p, nil, false)
	if not pt then emitirEspera() end
end

local function terminar()
	local pt = partida
	if not pt then return end
	local resultados = {}
	local lista = {}
	for c, cc in pt.humanos do
		local r = cc:resultado(); r.cuenta = nil
		resultados[c] = r
		table.insert(lista, r)
	end
	local ph = L.precisionHumana(lista)
	local arm = pt.coro:armonia()
	local eq = L.scoreEquipo(ph, arm)
	local rango = L.rangoDe(ph)
	local scores: { [number]: number } = {}
	local hasta = ahora() + CS.PAGABLE_S
	for uid, c in pt.jugadores do
		local pl = Players:GetPlayerByUserId(uid)
		if pl and cerca(pl) then
			local s = L.scoreJugador(eq, resultados[c] and resultados[c].precision or 0)
			scores[uid] = s
			pagables[uid] = { score = s, hasta = hasta }
			if rango == "Repique" then pl:SetAttribute("CampanasRepiques", (tonumber(pl:GetAttribute("CampanasRepiques")) or 0) + 1) end
		end
	end
	enviar(nil, "fin", { rango = rango, precision = ph, armonia = arm, scores = scores, campanas = tablaCampanas(), resultados = resultados,
		cancion = pt.id })
	partida = nil
	task.delay(CS.ESPERA_TRAS_FIN, function()
		if partida then return end
		for c = 1, L.N_CAMPANAS do
			local p = ocupantes[c]
			if p then fijar(p, nil, false) end
			ocupantes[c] = nil
		end
		emitirEspera()
	end)
end

local acumulado = 0
local function paso(dt: number)
	local pt = partida
	if not pt then
		acumulado += dt
		if acumulado >= 0.2 then acumulado = 0; revisarCirculos() end
		if esperaHasta > 0 and ahora() >= esperaHasta then empezar() end
		return
	end
	local t = ahora() - pt.t0
	for _, cc in pt.humanos do emitirResultados(cc:caducar(t, L.GRACIA)) end
	-- autómatas: resuelven cada nota de su campana en su tiempo (resultado determinista, igual que en los clientes)
	for c, desde in pt.bots do
		local notas = pt.P.porCampana[c]
		local k = pt.idxBot[c] or 1
		while k <= #notas and notas[k].g * pt.P.beat <= t do
			local n = notas[k]
			if n.g * pt.P.beat >= desde then
				local tipo = L.bot(pt.semilla, n.i, n.sostenida)
				anotarCoro(n.i, tipo)
			elseif not pt.coro.resueltas[n.i] then
				anotarCoro(n.i, "fallo")          -- nota del jugador que se fue y que nadie tocó
			end
			k += 1
		end
		pt.idxBot[c] = k
	end
	if t > pt.P.duracion + L.GRACIA + 0.5 then terminar() end
end

function CS.scoreMaximo(p: Player): number
	local e = pagables[p.UserId]
	if not e or ahora() > e.hasta then return 0 end
	pagables[p.UserId] = nil          -- un cobro por partida
	return e.score
end

function CS.estado(): any
	return { campanas = tablaCampanas(), hasta = esperaHasta, cancion = CS.cancionHoy(),
		partida = partida and { cancion = partida.id, t0 = partida.t0, semilla = partida.semilla, armonia = partida.coro:armonia(),
			estados = partida.coro.estado } or nil }
end

function CS.iniciar(z: Model)
	zona = z
	local f = carpeta:FindFirstChild("CampanasRemoto") :: RemoteEvent?
	if not f then f = Instance.new("RemoteEvent"); (f :: RemoteEvent).Name = "CampanasRemoto"; (f :: RemoteEvent).Parent = carpeta end
	remoto = f
	local A = z:FindFirstChild("Anclas")
	for c = 1, L.N_CAMPANAS do
		sensores[c] = z:FindFirstChild("Circulo_Sensor_" .. c, true) :: BasePart
		puntos[c] = A and A:FindFirstChild("PuntoCampana_" .. c) :: Attachment
	end
	(remoto :: RemoteEvent).OnServerEvent:Connect(function(p: Player, tipo: any, a: any)
		if tipo == "tanir" then tanir(p, a, false)
		elseif tipo == "soltar" then tanir(p, a, true)
		elseif tipo == "salir" then abandonar(p)
		elseif tipo == "estado" then enviar(p, "estado", CS.estado()) end
	end)
	Players.PlayerRemoving:Connect(function(p)
		pagables[p.UserId] = nil; cubeta[p.UserId] = nil
		abandonar(p)
		guardado[p] = nil
	end)
	RunService.Heartbeat:Connect(paso)
end

CS._L = L
return CS
