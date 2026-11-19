--[[
	DomoCielosService
	La palanca del domo: un cielo GLOBAL para todo el servidor. Quien tira la palanca cambia el cielo de todos.

	Lo que hace el servidor (y nada más):
	  - arma la palanca (o usa la que ya haya en workspace con el nombre de Config.palanca.nombre);
	  - guarda el cielo actual en atributos de ReplicatedStorage.DancingLine.DomoCielosEstado:
	      Cielo (id), Indice (número), Cambio (contador: sube con cada tirón), Hora (GetServerTimeNow del tirón),
	      Jugador (nombre de quien tiró, para un mensajito si se quiere);
	  - aplica el enfriamiento global y un límite por jugador.
	Todo lo visible (luz, skybox, paneles, música, animación de la palanca) lo hace cada cliente en
	DomoCielosCliente: lo animado nunca viaja por la red (como el resto del lobby).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local Carpeta = Modules:WaitForChild("DomoCielos")
local Config = require(Carpeta:WaitForChild("Config"))
local Logica = require(Carpeta:WaitForChild("Logica"))
local Palanca = require(Carpeta:WaitForChild("Palanca"))

-- Revisión de la Config al arrancar: los errores se avisan; lo pendiente (ids sin poner) solo una vez y bajito.
do
	local r = Logica.revisar(Config)
	for _, e in r.errores do
		warn("[DomoCielos] Config: " .. e)
	end
	if #r.pendientes > 0 then
		print(string.format("[DomoCielos] %d cosas pendientes en la Config (ids de skybox/música/texturas). Ver PLAN_DOMO.md.", #r.pendientes))
	end
end

local estado = Modules:FindFirstChild("DomoCielosEstado")
if not estado then
	estado = Instance.new("Configuration")
	estado.Name = "DomoCielosEstado"
	estado.Parent = Modules
end

local indice = Logica.indice(Config.cielos, Config.cieloInicial) or 1
local function publicar(jugador)
	local c = Config.cielos[indice]
	estado:SetAttribute("Indice", indice)
	estado:SetAttribute("Cielo", c.id)
	estado:SetAttribute("Hora", workspace:GetServerTimeNow())
	estado:SetAttribute("Jugador", jugador and jugador.Name or "")
	estado:SetAttribute("Cambio", (estado:GetAttribute("Cambio") or 0) + (jugador and 1 or 0))
end
publicar(nil)

----------------------------------------------------------------------
-- La palanca
----------------------------------------------------------------------

local function dondePonerla()
	if typeof(Config.palanca.cframe) == "CFrame" then
		return Config.palanca.cframe
	end
	-- Junto a la plaza, mirando a su centro. Lobby.at viene del módulo del lobby (rejilla de U studs).
	local ok, Lobby = pcall(require, Modules:WaitForChild("Lobby"))
	if ok and Lobby and Lobby.at then
		local g = Config.palanca.rejilla
		local pos = Lobby.at(g[1], g[2], 0)
		local centro = Lobby.at(20, 20, 0)
		return CFrame.lookAt(pos, Vector3.new(centro.X, pos.Y, centro.Z))
	end
	return CFrame.new(0, 0, 0)
end

local function prepararPrompt(model)
	local prompt = model:FindFirstChild("Prompt", true)
	if not prompt then
		prompt = Instance.new("ProximityPrompt")
		prompt.Name = "Prompt"
		prompt.Parent = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
	end
	prompt.ActionText = Config.palanca.textoAccion
	prompt.ObjectText = Config.palanca.textoObjeto
	prompt.MaxActivationDistance = Config.palanca.distancia
	prompt.HoldDuration = Config.palanca.mantener
	prompt.RequiresLineOfSight = false
	return prompt
end

local model = workspace:FindFirstChild(Config.palanca.nombre, true)
if not model then
	-- Se espera a la plaza (la arma LobbyService) para colgar la palanca dentro de ella.
	local lobby = workspace:FindFirstChild("Lobby") or workspace:WaitForChild("Lobby", 30)
	model = Palanca.construir(dondePonerla(), lobby or workspace)
	model.Name = Config.palanca.nombre
	-- (18/11/2026, visto en Studio) a su tamaño quedaba bajita al lado del avatar
	pcall(function()
		model:ScaleTo(1.4)
	end)
end
local prompt = prepararPrompt(model)

local ultimo = -math.huge
local porJugador: { [Player]: number } = {}

local function enfriamientoRestante()
	return math.max(0, Config.palanca.enfriamiento - (os.clock() - ultimo))
end

--[[
	(18/11/2026, el dueño: "que el jugador pueda elegir cuál poner, y no como
	ahora que solo es en orden") Tirar de la palanca abre en el cliente el
	tablero de los cielos (SelectorCielos); el que elige llega aquí. El
	servidor mira que esté junto a la palanca, las esperas (global y por
	jugador) y que el cielo exista; si vale, lo pone para todos.
]]
local remotos = Modules:WaitForChild("Remotes")
local elegir = remotos:FindFirstChild("DomoElegir")
if not elegir then
	elegir = Instance.new("RemoteFunction")
	elegir.Name = "DomoElegir"
	elegir.Parent = remotos
end
elegir.OnServerInvoke = function(jugador, i)
	if typeof(i) ~= "number" or i ~= i or not Config.cielos[math.floor(i)] then
		return { ok = false, motivo = "ese cielo no existe" }
	end
	i = math.floor(i)
	local raiz = jugador.Character and jugador.Character:FindFirstChild("HumanoidRootPart")
	local pivote = model:GetPivot().Position
	if not raiz or (raiz.Position - pivote).Magnitude > Config.palanca.distancia + 8 then
		return { ok = false, motivo = "acércate a la palanca" }
	end
	local ahora = os.clock()
	if ahora - (porJugador[jugador] or -math.huge) < Config.palanca.porJugador then
		return { ok = false, motivo = "espera un momento" }
	end
	if enfriamientoRestante() > 0 then
		return { ok = false, motivo = "el cielo está cambiando", espera = enfriamientoRestante() }
	end
	if i == indice then
		return { ok = false, motivo = "ese cielo ya está puesto" }
	end
	porJugador[jugador] = ahora
	ultimo = ahora
	indice = i
	publicar(jugador)
	-- Mientras dura el enfriamiento, la palanca no se puede tirar.
	prompt.Enabled = false
	task.delay(Config.palanca.enfriamiento, function()
		prompt.Enabled = true
	end)
	return { ok = true }
end

Players.PlayerRemoving:Connect(function(jugador)
	porJugador[jugador] = nil
end)
