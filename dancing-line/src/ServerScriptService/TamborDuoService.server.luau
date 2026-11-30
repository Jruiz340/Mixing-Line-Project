--[[
	TamborDuoService (19/11/2026): el MODO DÚO del Tambor del Compás (el
	dueño: "debe quedar el modo dúo activo").

	El servidor solo junta a dos y les pasa lo del otro; cada cliente juega
	su partida igual que en Solo (TamborJuego), con las MISMAS frases (misma
	semilla) y el MISMO tiempo 0 (hora del servidor, GetServerTimeNow):
	  - "buscar": te apuntas. Si ya esperaba otro (cerca de la zona), os
	    empareja: a cada uno le llega "empieza" { semilla, t0, lado, rival }.
	    Lado 1 toca en PuntoJugador; lado 2 en PuntoJugador2 (el tambor del
	    golem, que pasa a árbitro a un lado). Si no, "esperando".
	  - "cancelar": dejas de esperar.
	  - "golpe" PUM|TAC: se le pasa al otro (lo ve y lo oye en su tambor).
	  - "puntos" n: tus puntos al acabar cada frase, para el otro.
	  - "fin" n: tus puntos finales, para el otro.
	  - "salir": se acaba el dúo; al otro le llega "rival_salio".
	Los premios no pasan por aquí: cada uno cobra sus frases con
	ClaimMinigame("tambor"), con la espera y el tope de siempre.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))
local Remotes = Modules:WaitForChild("Remotes")

local remote = Remotes:FindFirstChild("TamborDuo")
if not remote then
	remote = Instance.new("RemoteEvent")
	remote.Name = "TamborDuo"
	remote.Parent = Remotes
end

local CERCA = 70 -- studs del centro de la zona para poder apuntarse
local ADELANTO = 7.5 -- segundos hasta el tiempo 0 (cámara + 3-2-1 + margen de red)
local MAX_GOLPES_SEG = 16

local espera = nil -- el jugador que espera pareja
local salaDe = {} -- [player] = sala { a, b }
local golpes = {} -- [player] = { t, n } para frenar a quien mande de más

local function cerca(player)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then
		return false
	end
	local ok, c = pcall(Lobby.minigameAt, "tambor")
	if not ok then
		return false
	end
	local d = Vector3.new(root.Position.X - c.X, 0, root.Position.Z - c.Z).Magnitude
	-- (29/11/2026) en la Caverna: también la altura
	return d <= CERCA and math.abs(root.Position.Y - c.Y) <= 40
end

local function rivalDe(player)
	local s = salaDe[player]
	if not s then
		return nil
	end
	return s.a == player and s.b or s.a
end

local function salir(player)
	if espera == player then
		espera = nil
	end
	local otro = rivalDe(player)
	local s = salaDe[player]
	if s then
		salaDe[s.a] = nil
		salaDe[s.b] = nil
	end
	if otro and otro.Parent then
		remote:FireClient(otro, "rival_salio")
	end
	golpes[player] = nil
end

remote.OnServerEvent:Connect(function(player, que, valor)
	if typeof(que) ~= "string" then
		return
	end
	if que == "buscar" then
		if salaDe[player] then
			return
		end
		if not cerca(player) then
			remote:FireClient(player, "lejos")
			return
		end
		if espera and espera ~= player and espera.Parent and cerca(espera) and not salaDe[espera] then
			local a, b = espera, player
			espera = nil
			local s = { a = a, b = b }
			salaDe[a], salaDe[b] = s, s
			local semilla = Random.new():NextInteger(1, 2 ^ 30)
			local t0 = workspace:GetServerTimeNow() + ADELANTO
			remote:FireClient(a, "empieza", { semilla = semilla, t0 = t0, lado = 1, rival = b.DisplayName })
			remote:FireClient(b, "empieza", { semilla = semilla, t0 = t0, lado = 2, rival = a.DisplayName })
		else
			espera = player
			remote:FireClient(player, "esperando")
		end
	elseif que == "cancelar" then
		if espera == player then
			espera = nil
		end
	elseif que == "golpe" then
		if valor ~= "PUM" and valor ~= "TAC" then
			return
		end
		local otro = rivalDe(player)
		if not otro then
			return
		end
		local g = golpes[player]
		local ahora = os.clock()
		if not g or ahora - g.t > 1 then
			g = { t = ahora, n = 0 }
			golpes[player] = g
		end
		g.n += 1
		if g.n <= MAX_GOLPES_SEG then
			remote:FireClient(otro, "rival_golpe", valor)
		end
	elseif que == "puntos" or que == "fin" then
		local otro = rivalDe(player)
		if otro and typeof(valor) == "number" and valor == valor then
			remote:FireClient(otro, que == "fin" and "rival_fin" or "rival_puntos", math.clamp(math.floor(valor), 0, 10 ^ 7))
		end
	elseif que == "salir" then
		salir(player)
	end
end)

Players.PlayerRemoving:Connect(salir)
