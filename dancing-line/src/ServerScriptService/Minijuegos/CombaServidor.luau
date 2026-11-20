--[[
	CombaServidor (ModuleScript, SERVIDOR) · La Comba de los Golems — cola, rondas y validación.
	Va en ServerScriptService (junto a Minigames). Lo arranca el código que hoy construye «Baldosas Locas»:

	  local CombaServidor = require(ServerScriptService.Minijuegos.CombaServidor)
	  CombaServidor.iniciar(zonaModel)                -- zona construida por ConstruirZonaComba (mismo marco que "tiles")

	  -- en Minigames.claimGame, antes de pagar (id "tiles" = la comba; espera de 30 s y tope diario de 200 intactos):
	  if gameId == "tiles" then score = math.min(score, CombaServidor.scoreMaximo(player)) end

	Red (un solo RemoteEvent ReplicatedStorage.Minijuegos.Comba.CombaRemoto):
	  cliente -> servidor: "unirse" | "salir" | "salto", despegue (s desde t0, sin offset) | "caida"
	  servidor -> clientes: "cola", {jugadores, queda, record} | "inicio", {semilla, t0, jugadores} | "eliminado", {...}
	                        | "fin", {clasificacion, ganadores, record, nuevoRecord} | "espera" | "estado", instantanea (al entrar)
	Reloj común: workspace:GetServerTimeNow() (el cliente lo usa para alinear su RitmoCore.Reloj con t0).
]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local carpeta = ReplicatedStorage:WaitForChild("DancingLine"):WaitForChild("Minijuegos"):WaitForChild("Comba")  -- (Mixing Line)
local P = require(carpeta:WaitForChild("CombaPatrones"))
local Ronda = require(script.Parent:WaitForChild("CombaRonda"))

local CS = {}
CS.DISTANCIA_MAX = 45          -- studs desde el centro de la zona (igual que la comprobación de claimGame)
CS.HZ = 10

local ronda: any = nil
local zona: Model? = nil
local remoto: RemoteEvent? = nil
local estadoHumanoide: { [Player]: any } = {}

local function ahora(): number return workspace:GetServerTimeNow() end

local function cerca(pl: Player): boolean
	local ch = pl.Character
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not (hrp and zona and zona.PrimaryPart) then return false end
	return (hrp.Position - zona.PrimaryPart.Position).Magnitude <= CS.DISTANCIA_MAX
end

local function porId(id: number): Player? return Players:GetPlayerByUserId(id) end

local function enviarCola()
	if not remoto then return end
	local lista = {}
	for _, c in ronda.cola do table.insert(lista, { id = c.id, nombre = c.nombre }) end
	remoto:FireAllClients("cola", { jugadores = lista, queda = ronda:quedaCola(ahora()), record = ronda.record })
end

-- coloca a cada jugador en su sitio de salto, sin andar (el salto lo controla el cliente con JumpHeight)
local function colocar(pl: Player, k: number)
	local ch = pl.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not (hum and hrp and zona) then return end
	estadoHumanoide[pl] = { WalkSpeed = hum.WalkSpeed, UseJumpPower = hum.UseJumpPower, JumpHeight = hum.JumpHeight, JumpPower = hum.JumpPower }
	local a = (zona :: any).Anclas:FindFirstChild(("PuntoSalto_%02d"):format(k)) :: Attachment
	ch:PivotTo(a.WorldCFrame * CFrame.new(0, hum.HipHeight + hrp.Size.Y / 2, 0))
	hum.WalkSpeed = 0
	hum.UseJumpPower = false
	hum.JumpHeight = P.alturaSalto(P.BPM_INICIO, workspace.Gravity)
	pl:SetAttribute("CombaSitio", k)
end

local function soltar(pl: Player)
	local ch = pl.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	local e = estadoHumanoide[pl]
	if hum and e then
		hum.WalkSpeed = e.WalkSpeed; hum.UseJumpPower = e.UseJumpPower; hum.JumpHeight = e.JumpHeight; hum.JumpPower = e.JumpPower
	end
	estadoHumanoide[pl] = nil
	pl:SetAttribute("CombaSitio", nil)
end

local function procesar(eventos: { any })
	if not remoto then return end
	for _, e in eventos do
		if e.tipo == "inicio" then
			for k, j in e.jugadores do
				local pl = porId(j.id)
				if pl then colocar(pl, k) end
			end
			remoto:FireAllClients("inicio", e)
		elseif e.tipo == "eliminado" then
			local pl = porId(e.id)
			if pl then soltar(pl) end
			remoto:FireAllClients("eliminado", e)
		elseif e.tipo == "fin" then
			for _, c in e.clasificacion do local pl = porId(c.id); if pl then soltar(pl) end end
			remoto:FireAllClients("fin", e)
		elseif e.tipo == "espera" then
			remoto:FireAllClients("espera", {})
			enviarCola()
		end
	end
end

function CS.iniciar(z: Model)
	zona = z
	ronda = Ronda.nuevo(function() return Random.new():NextInteger(1, 2 ^ 30) end)
	local r = carpeta:FindFirstChild("CombaRemoto") :: RemoteEvent?
	if not r then
		local nuevo = Instance.new("RemoteEvent"); nuevo.Name = "CombaRemoto"; nuevo.Parent = carpeta; r = nuevo
	end
	remoto = r
	local rem = r :: RemoteEvent

	local function unirse(pl: Player)
		if not cerca(pl) then return end
		local ok = ronda:unirse(pl.UserId, pl.DisplayName, ahora())
		if ok then enviarCola() end
	end

	-- pisar la alfombra de entrada = apuntarse (además del botón "¡Me apunto!")
	local pad = z:FindFirstChild("PadEntrada", true) :: BasePart?
	if pad then
		pad.Touched:Connect(function(hit)
			local pl = Players:GetPlayerFromCharacter(hit.Parent)
			if pl and ronda.estado == "espera" then unirse(pl) end
		end)
	end

	rem.OnServerEvent:Connect(function(pl: Player, accion: any, dato: any)
		if accion == "unirse" then
			unirse(pl)
		elseif accion == "salir" then
			ronda:salir(pl.UserId, ahora()); soltar(pl); enviarCola()
		elseif accion == "salto" and typeof(dato) == "number" and dato == dato then
			ronda:salto(pl.UserId, dato, ahora())
		elseif accion == "caida" then
			ronda:caida(pl.UserId, ahora())
		elseif accion == "estado" then
			rem:FireClient(pl, "estado", ronda:instantanea(ahora()))
		end
	end)

	Players.PlayerRemoving:Connect(function(pl)
		ronda:salir(pl.UserId, ahora()); estadoHumanoide[pl] = nil; enviarCola()
	end)

	local acum, ultimaCola = 0, 0
	RunService.Heartbeat:Connect(function(dt)
		acum += dt
		if acum < 1 / CS.HZ then return end
		acum = 0
		procesar(ronda:actualizar(ahora()))
		-- refresco de la cuenta atrás de la cola cada segundo
		if ronda.estado == "espera" and #ronda.cola > 0 and os.clock() - ultimaCola > 1 then ultimaCola = os.clock(); enviarCola() end
		-- quien se aleja de la zona en plena ronda, abandona
		if ronda.estado == "juego" then
			for id, j in ronda.jugadores do
				local pl = porId(id)
				if j.vivo and (not pl or not cerca(pl)) then ronda:salir(id, ahora()) end
			end
		end
	end)
end

function CS.scoreMaximo(pl: Player): number
	return if ronda then ronda:scoreMaximo(pl.UserId) else 0
end

function CS.record(): any return if ronda then ronda.record else nil end

return CS
