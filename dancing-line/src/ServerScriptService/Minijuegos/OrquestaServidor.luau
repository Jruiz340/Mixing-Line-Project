--[[
	OrquestaServidor (ModuleScript, SERVIDOR) · La Orquesta del Granero — atril (un director), público, validación y pago.
	Sustituye a LLUVIA DE NOTAS (id de recompensa "notes": rate 1, cap 40, cooldown 30 — NO hace falta tocar Minigames.GAMES).
	Va en ServerScriptService.Minijuegos:

	  local OrquestaServidor = require(ServerScriptService.Minijuegos.OrquestaServidor)
	  OrquestaServidor.iniciar(zonaModel)       -- zona construida por ConstruirZonaOrquesta (centro = Lobby.minigameAt("notes"))

	  -- ProgressService (claimMinigame), en lugar de la validación de Lluvia de Notas (ver IMPLEMENTACION.md):
	  if id == "notes" then score = math.min(score, OrquestaServidor.scoreMaximo(player)) end

	Red (un RemoteEvent ReplicatedStorage.Minijuegos.Orquesta.OrquestaRemoto):
	  cliente -> servidor: "empezar", {eleccion = {Izq=..}, amplia} | "bajar" | "gesto", sec, tToque | "palmada", tToque | "estado"
	  servidor -> clientes: "atril", {director, nombre, pieza, menuHasta}     (alguien ocupa / libera el atril)
	                      | "inicio", {director, nombre, pieza, t0, eleccion, amplia}
	                      | "entrada", {i, tipo, nivel, armonia}              (todos: la orquesta reacciona; el director ya lo juzgó en local)
	                      | "ovacion", {valor 0..1, llena, recien}
	                      | "fin", {res = {precision, rango, puntos, ...}, scores = {[userId] = n}, ovacionLlena}
	                      | "estado", instantánea (al entrar a mitad)
	Reloj común: workspace:GetServerTimeNow(). El cliente manda tToque = GetServerTimeNow() - settings.offset (latencia de audio).
	El servidor juzga con la MISMA OrquestaLogica (resultado autoritativo) y sólo da por perdida una entrada tras L.GRACIA (0,3 s).
]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local carpeta = ReplicatedStorage:WaitForChild("DancingLine"):WaitForChild("Minijuegos"):WaitForChild("Orquesta")  -- (Mixing Line)
local L = require(carpeta:WaitForChild("OrquestaLogica"))

local OS = {}
OS.DISTANCIA_MAX = 45          -- studs desde el centro de la zona (público y director)
OS.MENU_S = 30                 -- s para elegir músicos y pulsar «¡A dirigir!» tras subir al atril
OS.INTRO = 2.5                 -- s de plano de presentación (Maese Fuelle da el la)
OS.CUENTA_GOLPES = 4           -- «y uno, y dos, y tres, y…» al tempo de la pieza
OS.GESTOS_POR_SEGUNDO = 10
OS.PAGABLE_S = 180
OS.ESPERA_TRAS_FIN = 6         -- s de saludo antes de liberar el atril

local zona: Model? = nil
local remoto: RemoteEvent? = nil
local atril: BasePart? = nil
local prompt: ProximityPrompt? = nil
local director: Player? = nil
local menuHasta = 0
local partida: any = nil          -- {pieza, P, d (Director), ov (Ovacion), t0, eleccion, amplia, publico = {[userId]=true}}
local pagables: { [number]: { score: number, hasta: number } } = {}
local cubeta: { [number]: { n: number, desde: number } } = {}
local guardado: { [Player]: { ws: number, jp: number } } = {}

local function ahora(): number return workspace:GetServerTimeNow() end
local function centro(): Vector3 return if zona and zona.PrimaryPart then zona.PrimaryPart.Position else Vector3.zero end
local function cerca(p: Player): boolean
	local ch = p.Character
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart") :: BasePart?
	return hrp ~= nil and (hrp.Position - centro()).Magnitude <= OS.DISTANCIA_MAX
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
	return c.n <= OS.GESTOS_POR_SEGUNDO
end

-- congela / suelta al director en el atril (sin teletransportes bruscos: PivotTo al ancla y WalkSpeed 0)
local function fijar(p: Player, si: boolean)
	local ch = p.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	if not (ch and hum) then return end
	if si then
		guardado[p] = { ws = hum.WalkSpeed, jp = hum.JumpPower }
		local A = zona and zona:FindFirstChild("Anclas")
		local a = A and A:FindFirstChild("PuntoAtril") :: Attachment?
		if a then ch:PivotTo(a.WorldCFrame + Vector3.new(0, 3, 0)) end
		hum.WalkSpeed = 0; hum.JumpPower = 0
	else
		local g = guardado[p]
		if g then hum.WalkSpeed = g.ws; hum.JumpPower = g.jp end
		guardado[p] = nil
	end
end

local function liberar()
	if director then fijar(director, false) end
	director = nil; partida = nil; menuHasta = 0
	if prompt then prompt.Enabled = true end
	enviar(nil, "atril", { director = nil })
end

function OS.piezaHoy(): number return L.piezaDelDia(ahora()) end

local function subir(p: Player)
	if director or not cerca(p) then return end
	director = p
	menuHasta = ahora() + OS.MENU_S
	if prompt then prompt.Enabled = false end
	enviar(nil, "atril", { director = p.UserId, nombre = p.DisplayName, pieza = OS.piezaHoy(), menuHasta = menuHasta,
		bravos = p:GetAttribute("OrquestaBravos") or 0 })
end

local function empezar(p: Player, datos: any)
	if p ~= director or partida then return end
	local bravos = tonumber(p:GetAttribute("OrquestaBravos")) or 0
	local eleccion = L.validarEleccion(type(datos) == "table" and datos.eleccion or nil, bravos)
	local amplia = type(datos) == "table" and datos.amplia == true
	local id = OS.piezaHoy()
	local P = L.partitura(id)
	local t0 = ahora() + OS.INTRO + OS.CUENTA_GOLPES * P.beat
	partida = { pieza = id, P = P, d = L.Director.nuevo(id, amplia), ov = L.Ovacion.nuevo(P.bpm), t0 = t0, eleccion = eleccion,
		amplia = amplia, publico = {} }
	fijar(p, true)
	enviar(nil, "inicio", { director = p.UserId, nombre = p.DisplayName, pieza = id, t0 = t0, eleccion = eleccion, amplia = amplia })
end

local function emitirOvacion(frac: number, recien: boolean)
	enviar(nil, "ovacion", { valor = frac, llena = partida and partida.ov.llena or false, recien = recien })
end

local function gesto(p: Player, sec: any, tToque: any)
	if p ~= director or not partida or type(sec) ~= "string" or not L.DIR[sec] or type(tToque) ~= "number" then return end
	if not limite(p) then return end
	local tn = ahora()
	if tToque > tn + 0.05 or tToque < tn - 0.5 then tToque = math.clamp(tToque, tn - 0.5, tn) end   -- nada del futuro, máx. 0,5 s tarde
	local r = partida.d:gesto(sec, tToque - partida.t0)
	if r.tipo == "vacio" then return end
	enviar(nil, "entrada", { i = r.entrada, tipo = r.tipo, nivel = r.nivel, armonia = r.armonia })
	if r.tipo == "perfecto" then
		local frac, recien = partida.ov:perfecto()
		emitirOvacion(frac, recien)
	end
end

local function palmada(p: Player, tToque: any)
	if not partida or p == director or type(tToque) ~= "number" or not cerca(p) then return end
	if not limite(p) then return end
	local tn = ahora()
	tToque = math.clamp(tToque, tn - 0.5, tn + 0.05)
	local t = tToque - partida.t0
	if t < 0 or t > partida.P.duracion then return end
	partida.publico[p.UserId] = true
	local buena, frac, recien = partida.ov:palmada(p.UserId, t)
	if buena ~= nil then emitirOvacion(frac, recien) end
end

local function terminar()
	local pt = partida
	if not pt then return end
	local llena = pt.ov.llena
	local res = pt.d:resultado(llena)
	local scores: { [number]: number } = {}
	local hasta = ahora() + OS.PAGABLE_S
	if director then
		scores[director.UserId] = res.score
		pagables[director.UserId] = { score = res.score, hasta = hasta }
		if res.rango == "Bravo" then director:SetAttribute("OrquestaBravos", (tonumber(director:GetAttribute("OrquestaBravos")) or 0) + 1) end
	end
	for uid in pt.publico do
		local pl = Players:GetPlayerByUserId(uid)
		if pl and cerca(pl) then
			local s = L.scorePublico(pt.ov.buenas[uid] or 0, llena)
			scores[uid] = s
			pagables[uid] = { score = s, hasta = hasta }
		end
	end
	res.cuenta = nil
	enviar(nil, "fin", { res = res, scores = scores, ovacionLlena = llena, director = director and director.UserId })
	partida = nil
	task.delay(OS.ESPERA_TRAS_FIN, function() if not partida then liberar() end end)
end

local function paso()
	local tn = ahora()
	if director and not partida and menuHasta > 0 and tn > menuHasta then liberar(); return end
	if director and not director.Parent then liberar(); return end
	local pt = partida
	if not pt then return end
	local t = tn - pt.t0
	for _, r in pt.d:caducar(t, L.GRACIA) do
		enviar(nil, "entrada", { i = r.entrada, tipo = r.tipo, nivel = r.nivel, armonia = r.armonia })
	end
	if t > pt.P.duracion + L.GRACIA + 0.5 then terminar() end
end

function OS.scoreMaximo(p: Player): number
	local e = pagables[p.UserId]
	if not e or ahora() > e.hasta then return 0 end
	pagables[p.UserId] = nil          -- un cobro por partida
	return e.score
end

function OS.estado(): any
	return { director = director and director.UserId, nombre = director and director.DisplayName, pieza = OS.piezaHoy(),
		partida = partida and { pieza = partida.pieza, t0 = partida.t0, eleccion = partida.eleccion, amplia = partida.amplia,
			ovacion = partida.ov:fraccion(), llena = partida.ov.llena } or nil }
end

function OS.iniciar(z: Model)
	zona = z
	local f = carpeta:FindFirstChild("OrquestaRemoto") :: RemoteEvent?
	if not f then f = Instance.new("RemoteEvent"); (f :: RemoteEvent).Name = "OrquestaRemoto"; (f :: RemoteEvent).Parent = carpeta end
	remoto = f
	atril = z:FindFirstChild("Atril_Base", true) :: BasePart?
	if atril then
		local pp = Instance.new("ProximityPrompt")
		pp.ActionText = "Dirigir"; pp.ObjectText = "Atril del director"; pp.HoldDuration = 0.3; pp.MaxActivationDistance = 9
		pp.RequiresLineOfSight = false; pp.Parent = atril
		pp.Triggered:Connect(subir)
		prompt = pp
	end
	(remoto :: RemoteEvent).OnServerEvent:Connect(function(p: Player, tipo: any, a: any, b: any)
		if tipo == "empezar" then empezar(p, a)
		elseif tipo == "gesto" then gesto(p, a, b)
		elseif tipo == "palmada" then palmada(p, a)
		elseif tipo == "bajar" then if p == director then liberar() end
		elseif tipo == "estado" then enviar(p, "estado", OS.estado()) end
	end)
	Players.PlayerRemoving:Connect(function(p)
		pagables[p.UserId] = nil; cubeta[p.UserId] = nil
		if p == director then liberar() end
	end)
	RunService.Heartbeat:Connect(paso)
end

-- para pruebas: inyecta la zona sin RemoteEvent
OS._L = L
return OS
