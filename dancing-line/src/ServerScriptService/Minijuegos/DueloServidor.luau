--[[
	DueloServidor (ModuleScript, SERVIDOR) · Duelo de Líneas — cola, relleno con bots, rondas al compás y validación.
	Sustituye al LABERINTO (id de recompensa "maze"). Va en ServerScriptService.Minijuegos (junto a DueloBot):

	  local DueloServidor = require(ServerScriptService.Minijuegos.DueloServidor)
	  DueloServidor.iniciar(zonaModel)          -- zona construida por ConstruirZonaDuelo (centro = Lobby.minigameAt("maze"))

	  -- ProgressService (claimMinigame), en lugar de la comprobación del laberinto (ver IMPLEMENTACION.md):
	  if id == "maze" then score = math.min(score, DueloServidor.scoreMaximo(player)) end

	Red (un solo RemoteEvent ReplicatedStorage.Minijuegos.Duelo.DueloRemoto):
	  cliente -> servidor: "unirse" | "salir" | "bots", activo:boolean, cuantos:1..3 | "giro", giro(-1|1), tToque | "estado"
	  servidor -> clientes: "cola", {jugadores, queda, bots, cuantos, record}
	                      | "inicio", {semilla, jugadores (con slot), ronda, t0, marcador}
	                      | "paso", {golpe, giros = { {s, g, d} }, eliminados, causas (causas[n] ↔ eliminados[n]), notasNuevas, notasCogidas, fin, ganador, causaFin}
	                      | "eco", {golpe, giro, dorado}  (sólo al que tocó: confirma a qué tiempo fue su giro)
	                      | "rondaFin", {ronda, ganador, marcador, siguienteT0?} | "fin", {clasificacion, scores, record, nuevoRecord}
	                      | "estado", instantánea (al entrar a mitad)
	Reloj común: workspace:GetServerTimeNow(). El cliente manda tToque = GetServerTimeNow() - settings.offset (latencia de audio).
	Justo con lag: el servidor resuelve el tiempo b en T(b) + DueloLogica.GRACIA (0,30 s) y coloca cada giro en el tiempo
	que corresponde a CUÁNDO se tocó (validado: nada «del futuro», máx. 0,5 s de retraso), no a cuándo llegó.
]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local carpeta = ReplicatedStorage:WaitForChild("DancingLine"):WaitForChild("Minijuegos"):WaitForChild("Duelo")  -- (Mixing Line) todo vive en DancingLine
local L = require(carpeta:WaitForChild("DueloLogica"))
local Bot = require(script.Parent:WaitForChild("DueloBot"))
Bot.L = L

local DS = {}
DS.DISTANCIA_MAX = 50        -- studs desde el centro de la zona (igual que el reach de claimMinigame para "maze")
DS.ESPERA = 15               -- s de cola desde el primer apuntado (3 s si se llena con 4)
DS.ESPERA_LLENA = 3
DS.INTRO = 3.0               -- s de plano de presentación antes de la cuenta
DS.CUENTA_GOLPES = 4         -- 3-2-1-¡ya! a 100 bpm
DS.ENTRE_RONDAS = 4.5        -- Tomasa borra la pista
DS.GIROS_POR_SEGUNDO = 8     -- límite de mensajes "giro" por jugador
DS.PAGABLE_S = 180           -- s durante los que se puede cobrar la partida

local zona: Model? = nil
local remoto: RemoteEvent? = nil
local cola: { any } = {}                       -- {id, nombre, desde}
local colaDesde: number? = nil
local bots = { activo = true, cuantos = 1 }     -- palanca del pabellón + cuántos bots quiere quien juega solo
local partida: any = nil
local estado = "espera"                         -- espera | intro | juego | entreRondas
local siguienteT0 = 0
local slotDe: { [number]: number } = {}         -- userId -> slot
local rngBots: any = nil
local pagable: { [number]: { score: number, hasta: number } } = {}
local record: any = nil                         -- {nombre, puntos}
local guardado: { [Player]: any } = {}
local limite: { [number]: { n: number, t: number } } = {}

local function ahora(): number return workspace:GetServerTimeNow() end
local function porId(id: number): Player? return if id > 0 then Players:GetPlayerByUserId(id) else nil end

local function cerca(pl: Player): boolean
	local ch = pl.Character
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not (hrp and zona and zona.PrimaryPart) then return false end
	-- (29/11/2026) en la Caverna: también la altura
	return ((hrp.Position - zona.PrimaryPart.Position) * Vector3.new(1, 0, 1)).Magnitude <= DS.DISTANCIA_MAX
		and math.abs(hrp.Position.Y - zona.PrimaryPart.Position.Y) <= 40
end

local function enviar(tipo: string, datos: any) if remoto then remoto:FireAllClients(tipo, datos) end end

local function enviarCola()
	local lista = {}
	for _, c in cola do table.insert(lista, { id = c.id, nombre = c.nombre }) end
	local queda = if colaDesde then math.max(0, (colaDesde + (if #cola >= 4 then DS.ESPERA_LLENA else DS.ESPERA)) - ahora()) else nil
	enviar("cola", { jugadores = lista, queda = queda, bots = bots.activo, cuantos = bots.cuantos, record = record })
end

-- coloca al humano en su palco (mirando la pista) y lo deja quieto mientras dirige su línea
local function colocar(pl: Player, slot: number)
	local ch = pl.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart") :: BasePart?
	local a = zona and (zona :: any).Anclas:FindFirstChild("PuntoJugador_" .. slot) :: Attachment?
	if not (hum and hrp and a) then return end
	guardado[pl] = guardado[pl] or { WalkSpeed = hum.WalkSpeed, JumpHeight = hum.JumpHeight, JumpPower = hum.JumpPower, AutoRotate = hum.AutoRotate }
	ch:PivotTo(a.WorldCFrame * CFrame.new(0, hum.HipHeight + hrp.Size.Y / 2, 0))
	hum.WalkSpeed = 0; hum.JumpHeight = 0; hum.JumpPower = 0; hum.AutoRotate = false
	pl:SetAttribute("DueloSlot", slot)
end

local function soltar(pl: Player)
	local ch = pl.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	local e = guardado[pl]
	if hum and e then hum.WalkSpeed = e.WalkSpeed; hum.JumpHeight = e.JumpHeight; hum.JumpPower = e.JumpPower; hum.AutoRotate = e.AutoRotate end
	guardado[pl] = nil
	pl:SetAttribute("DueloSlot", nil)
end

local function marcador(): any
	local m = {}
	for _, j in partida.jugadores do
		table.insert(m, { id = j.id, nombre = j.nombre, slot = j.slot, bot = j.bot, rondas = j.rondas, puntos = j.puntos, girosDorados = j.girosDorados })
	end
	return m
end

-------------------------------------------------------------------------------- partida
local function empezarRonda()
	local t0 = ahora() + DS.INTRO + DS.CUENTA_GOLPES * 60 / L.BPM_INICIO
	local ronda = partida:nuevaRonda(t0)
	estado = "juego"
	for _, j in partida.jugadores do
		local pl = porId(j.id)
		if pl then colocar(pl, j.slot) end
	end
	enviar("inicio", { semilla = partida.semilla, semillaRonda = partida.semillaRonda, jugadores = partida.jugadores, ronda = partida.numRonda, t0 = ronda.t0, marcador = marcador(),
		notas = ronda:instantanea().notas })
end

local function empezarPartida()
	local jugadores = {}
	for _, c in cola do
		local pl = porId(c.id)
		if pl and cerca(pl) and #jugadores < 4 then table.insert(jugadores, { id = c.id, nombre = c.nombre }) end
	end
	cola, colaDesde = {}, nil
	if #jugadores == 0 then estado = "espera"; enviarCola(); return end
	-- relleno con bots: siempre al menos 1 rival; con la palanca en ON, hasta humanos + cuantos (máx. 4)
	local objetivo = #jugadores
	if bots.activo then objetivo = math.min(4, math.max(2, #jugadores + (if #jugadores == 1 then bots.cuantos else 0)))
	elseif #jugadores == 1 then objetivo = 2 end
	local nivel = "normal"
	local semilla = Random.new():NextInteger(1, 2 ^ 30)
	rngBots = L.Rng.nuevo(semilla + 1)
	local n = 0
	while #jugadores < objetivo do
		n += 1
		table.insert(jugadores, { id = -n, nombre = Bot.NOMBRES[(semilla + n) % #Bot.NOMBRES + 1], bot = true, nivel = nivel })
	end
	partida = L.Partida.nuevo(jugadores, semilla)
	slotDe = {}
	for _, j in partida.jugadores do if j.id > 0 then slotDe[j.id] = j.slot end end
	empezarRonda()
end

local function terminarPartida()
	local cl = partida:clasificacion()
	local scores = {}
	local nuevoRecord = false
	for _, j in cl do
		if j.id > 0 then
			local s = L.scoreRecompensa(j.puntos, j.puesto == 1)
			scores[tostring(j.id)] = s
			pagable[j.id] = { score = s, hasta = os.clock() + DS.PAGABLE_S }
			if not record or j.puntos > record.puntos then record = { nombre = j.nombre, puntos = j.puntos }; nuevoRecord = true end
		end
	end
	for _, j in partida.jugadores do local pl = porId(j.id); if pl then soltar(pl) end end
	enviar("fin", { clasificacion = cl, scores = scores, record = record, nuevoRecord = nuevoRecord })
	partida, estado, slotDe = nil, "espera", {}
	enviarCola()
end

-- resuelve todos los tiempos vencidos (T(b) + GRACIA <= ahora)
local function resolver()
	local ronda = partida and partida.ronda
	if not ronda or ronda.fin then return end
	while not ronda.fin and ahora() >= ronda:tiempoDe(ronda.golpe + 1) + L.GRACIA do
		local b = ronda.golpe + 1
		-- bots: deciden con el estado ya resuelto (no ven los giros pendientes de los humanos)
		for _, s in ronda.orden do
			local ln = ronda.lineas[s]
			if ln.vivo and ln.bot then
				local giro, dorado = Bot.decidir(ronda, s, ln.nivel, rngBots)
				if giro ~= 0 then ronda:fijarGiro(s, b, giro, dorado) end
			end
		end
		local giros = {}
		for _, s in ronda.orden do
			local g = ronda.lineas[s].vivo and ronda.lineas[s].cola[b]
			if g then table.insert(giros, { s = s, g = g.giro, d = g.dorado }) end   -- LISTAS (no tablas dispersas): viajan bien por RemoteEvent
		end
		local paso = ronda:avanzar()
		local causas = {}
		for _, s in paso.eliminados do table.insert(causas, paso.causas[s] or "linea") end   -- causas[n] corresponde a eliminados[n]
		enviar("paso", { golpe = b, giros = giros, eliminados = paso.eliminados, causas = causas, notasNuevas = paso.notasNuevas,
			notasCogidas = paso.notasCogidas, fin = paso.fin, ganador = paso.ganador, causaFin = paso.causaFin })
		for _, s in paso.eliminados do
			local j = partida:jugadorDeSlot(s)
			local pl = j and porId(j.id)
			if pl then pl:SetAttribute("DueloVivo", false) end
		end
	end
	if ronda.fin then
		local termino = partida:cerrarRonda()
		if termino then
			task.delay(2.0, terminarPartida)
			estado = "cerrando"
		else
			estado = "entreRondas"
			siguienteT0 = ahora() + DS.ENTRE_RONDAS
			enviar("rondaFin", { ronda = partida.numRonda, ganador = ronda.ganador, causa = ronda.causaFin, marcador = marcador() })
		end
	end
end

-------------------------------------------------------------------------------- arranque
function DS.iniciar(z: Model)
	zona = z
	local r = carpeta:FindFirstChild("DueloRemoto") :: RemoteEvent?
	if not r then local nuevo = Instance.new("RemoteEvent"); nuevo.Name = "DueloRemoto"; nuevo.Parent = carpeta; r = nuevo end
	remoto = r
	local rem = r :: RemoteEvent

	local function unirse(pl: Player)
		if estado ~= "espera" or not cerca(pl) or #cola >= 4 then return end
		for _, c in cola do if c.id == pl.UserId then return end end
		table.insert(cola, { id = pl.UserId, nombre = pl.DisplayName, desde = ahora() })
		colaDesde = colaDesde or ahora()
		enviarCola()
	end
	local function salir(pl: Player)
		for n, c in cola do if c.id == pl.UserId then table.remove(cola, n); break end end
		if #cola == 0 then colaDesde = nil end
		local s = slotDe[pl.UserId]
		if s and partida and partida.ronda then partida.ronda:retirar(s) end
		slotDe[pl.UserId] = nil
		soltar(pl)
		enviarCola()
	end

	-- marcas de cola del pabellón (PadEntrada_1..4) = apuntarse
	for _, d in z:GetDescendants() do
		if d:IsA("BasePart") and d.Name:match("^PadEntrada_") then
			d.Touched:Connect(function(hit)
				local pl = Players:GetPlayerFromCharacter(hit.Parent)
				if pl then unirse(pl) end
			end)
		end
	end
	-- palanca de bots (ProximityPrompt en Palanca_Sensor)
	local sensor = z:FindFirstChild("Palanca_Sensor", true) :: BasePart?
	if sensor then
		local pp = Instance.new("ProximityPrompt")
		pp.ActionText = "Bots"; pp.ObjectText = "Relleno"; pp.HoldDuration = 0; pp.MaxActivationDistance = 8
		pp.Parent = sensor
		pp.Triggered:Connect(function(pl)
			if estado ~= "espera" or not cerca(pl) then return end
			bots.activo = not bots.activo
			pl:SetAttribute("DueloBots", bots.activo)
			z:SetAttribute("DueloBots", bots.activo)   -- los clientes llaman a ConstruirZonaDuelo.palancaBots
			enviarCola()
		end)
	end
	z:SetAttribute("DueloBots", bots.activo)

	rem.OnServerEvent:Connect(function(pl: Player, accion: any, a: any, b: any)
		if accion == "unirse" then unirse(pl)
		elseif accion == "salir" then salir(pl)
		elseif accion == "bots" then
			if estado == "espera" and typeof(a) == "boolean" and cerca(pl) then
				bots.activo = a
				if typeof(b) == "number" and b == b then bots.cuantos = math.clamp(math.floor(b), 1, 3) end
				z:SetAttribute("DueloBots", bots.activo)
				enviarCola()
			end
		elseif accion == "giro" then
			if typeof(a) ~= "number" or (a ~= 1 and a ~= -1) or typeof(b) ~= "number" or b ~= b then return end
			local s = slotDe[pl.UserId]
			local ronda = partida and partida.ronda
			if not (s and ronda) or ronda.fin then return end
			-- límite de mensajes
			local lim = limite[pl.UserId] or { n = 0, t = os.clock() }
			if os.clock() - lim.t > 1 then lim.n, lim.t = 0, os.clock() end
			lim.n += 1; limite[pl.UserId] = lim
			if lim.n > DS.GIROS_POR_SEGUNDO then return end
			-- validar el instante del toque: nada del futuro; retraso máximo RETRASO_MAX (si no, cuenta como hecho al llegar)
			local llegada = ahora()
			local t, sinDorado = b, false
			if t > llegada + L.ANTICIPO_MAX then t = llegada; sinDorado = true end
			if t < llegada - L.RETRASO_MAX then t = llegada; sinDorado = true end
			if t < ronda.t0 - 1 then return end
			local golpe, dorado = ronda:girar(s, a, t, sinDorado)
			if golpe then rem:FireClient(pl, "eco", { golpe = golpe, giro = a, dorado = dorado }) end
		elseif accion == "estado" then
			local ronda = partida and partida.ronda
			rem:FireClient(pl, "estado", { estado = estado, record = record, bots = bots.activo, cuantos = bots.cuantos,
				partida = if partida then { jugadores = partida.jugadores, ronda = partida.numRonda, marcador = marcador() } else nil,
				instantanea = if ronda then ronda:instantanea() else nil })
		end
	end)

	Players.PlayerRemoving:Connect(function(pl)
		salir(pl); guardado[pl] = nil; limite[pl.UserId] = nil
	end)

	local acum, ultimaCola = 0, 0
	RunService.Heartbeat:Connect(function(dt)
		if estado == "juego" then resolver() end
		acum += dt
		if acum < 0.2 then return end
		acum = 0
		if estado == "espera" and colaDesde then
			-- quita a quien se alejó; arranca al vencer la espera
			for n = #cola, 1, -1 do local pl = porId(cola[n].id); if not pl or not cerca(pl) then table.remove(cola, n) end end
			if #cola == 0 then colaDesde = nil; enviarCola()
			elseif ahora() >= colaDesde + (if #cola >= 4 then DS.ESPERA_LLENA else DS.ESPERA) then
				estado = "intro"; empezarPartida()
			elseif os.clock() - ultimaCola > 1 then ultimaCola = os.clock(); enviarCola() end
		elseif estado == "entreRondas" and ahora() >= siguienteT0 then
			empezarRonda()
		elseif estado == "juego" and partida and partida.ronda then
			-- quien se aleja de la zona o se va en plena ronda, abandona (su línea se queda en la pista)
			for id, s in slotDe do
				local pl = porId(id)
				if (not pl or not cerca(pl)) and partida.ronda.lineas[s].vivo then partida.ronda:retirar(s) end
			end
		end
	end)
end

-- tope de score cobrable para "maze" (lo usa ProgressService antes de Minigames.claimGame)
function DS.scoreMaximo(pl: Player): number
	local p = pagable[pl.UserId]
	if not p or os.clock() > p.hasta then return 0 end
	return p.score
end

-- tras cobrar (opcional): evita reutilizar la misma partida si la espera de 600 s se cambiara
function DS.consumir(pl: Player) pagable[pl.UserId] = nil end

function DS.record(): any return record end

return DS
