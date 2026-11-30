--[[
	MinijuegoDuelo (28/11/2026): EL DUELO DE LÍNEAS en el parque (minijuego 3
	de 5 del dueño; paquete en assets/minijuegos/3-duelo). Une las piezas:
	  - la zona (la construye Lobby: "Zona_DueloLineas", en Lobby.MINIGAMES.duelo,
	    el prado donde estuvo la Lluvia de Notas),
	  - la partida del cliente (Minijuegos/Duelo/DueloJuego: menú y cola -> 3-2-1
	    -> ronda girando al compás -> fuera/espectador -> al mejor de 3 ->
	    resultados), con Don Agujas, Paco Bocina y Tomasa Remaches
	    (PersonajesDuelo) y sus voces,
	  - la pantalla (DueloUI) y los sonidos y la música (SonidosDueloConfig, en
	    hojas de audio),
	  - el premio: ClaimMinigame("duelo", score) (el servidor lo recorta con lo
	    que vio, DueloServidor.scoreMaximo).
	La cola y las rondas las lleva el servidor (DueloService): de 1 a 4 líneas,
	con autómatas de relleno. Te apuntas pisando una de las 4 marcas de la
	entrada o con "¡A la pista!"; se cierra con X o al irte.
]]
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))

local M = {}

local ENTRADA_RADIO = 7 -- studs desde una marca de la entrada para abrir el menú
local LEJOS = 72 -- studs desde el centro de la zona para cerrar

function M.start(ctx)
	local self = {}
	local player = Players.LocalPlayer
	local Carpeta = Modules:WaitForChild("Minijuegos"):WaitForChild("Duelo")
	local SC = require(Carpeta:WaitForChild("SonidosDueloConfig"))
	local DUI = require(script.Parent:WaitForChild("DueloUI"))
	local claimRemote = Modules:WaitForChild("Remotes"):WaitForChild("ClaimMinigame", 10)
	local centro = Lobby.minigameAt("duelo")
	local zona, juego, ui
	local fueraDelPad = true
	local abierto = false
	local preparando = false

	-- LOS SONIDOS (2D, desde las hojas de audio; cada uno se crea una vez)
	local grupo = SoundService:FindFirstChild("Minijuegos") or Instance.new("SoundGroup")
	grupo.Name = "Minijuegos"
	grupo.Volume = 0.8
	grupo.Parent = SoundService
	local bucles, pool, enOrden = {}, {}, {}
	local rng = Random.new()
	local musicaActual = nil
	local function sonido(id)
		local base, ini, dur = id:match("^([^|]+)|([%d%.]+)|([%d%.]+)$")
		local s = Instance.new("Sound")
		s.SoundId = base or id
		if ini then
			s.PlaybackRegionsEnabled = true
			s.PlaybackRegion = NumberRange.new(tonumber(ini), tonumber(ini) + tonumber(dur))
			s.LoopRegion = s.PlaybackRegion
			s.TimePosition = tonumber(ini)
		end
		s.SoundGroup = grupo
		s.Parent = SoundService
		return s
	end
	local function idDe(clave)
		local e = SC.JUEGO[clave]
		if not e then
			return nil, nil
		end
		local ruta
		if e.enOrden then
			enOrden[clave] = (enOrden[clave] or 0) % #e.rutas + 1
			ruta = e.rutas[enOrden[clave]]
		else
			ruta = e.rutas[rng:NextInteger(1, #e.rutas)]
		end
		local id = SC.IDS[ruta]
		if not id or id == "" then
			return nil, e
		end
		return id, e
	end
	local function sonar(clave)
		local id, e = idDe(clave)
		if not id then
			return
		end
		if e.bucle then
			if bucles[clave] then
				return
			end
			local s = sonido(id)
			s.Looped = true
			s.Volume = e.bus == "ambiente" and 0.3 or 0.4
			s:Play()
			bucles[clave] = s
			return
		end
		local p = pool[id]
		if not p then
			p = { i = 0 }
			for k = 1, 3 do
				p[k] = sonido(id)
			end
			pool[id] = p
		end
		p.i = p.i % 3 + 1
		local s = p[p.i]
		s.Volume = e.bus == "ui" and 0.5 or e.bus == "voz" and 0.6 or e.bus == "ambiente" and 0.45 or 0.8
		s.TimePosition = tonumber(id:match("|([%d%.]+)|")) or 0
		s:Play()
	end
	-- la música de la ronda: un bucle por tempo, acelerado al bpm exacto
	local function musica(clave, velocidad)
		if musicaActual then
			musicaActual:Destroy()
			musicaActual = nil
		end
		if not clave then
			return
		end
		local id = idDe(clave)
		if not id then
			return
		end
		local s = sonido(id)
		s.Looped = true
		s.Volume = 0.4
		s.PlaybackSpeed = velocidad or 1
		s:Play()
		musicaActual = s
	end
	local function callarBucles()
		for k, s in pairs(bucles) do
			s:Destroy()
			bucles[k] = nil
		end
		musica(nil)
	end
	local precargado = false
	local function precargar()
		if precargado then
			return
		end
		precargado = true
		task.spawn(function()
			local vistas, lista = {}, {}
			for _, v in pairs(SC.IDS) do
				local base = tostring(v):match("^([^|]+)")
				if base and not vistas[base] then
					vistas[base] = true
					local s = Instance.new("Sound")
					s.SoundId = base
					table.insert(lista, s)
				end
			end
			pcall(function()
				game:GetService("ContentProvider"):PreloadAsync(lista)
			end)
		end)
	end

	-- mientras está abierto, fuera la interfaz de la plaza (como en el Tambor)
	local velo = nil
	local function velarPlaza(on)
		local hud = ctx.gui and ctx.gui:FindFirstChild("LobbyHUD")
		if not hud then
			return
		end
		if on then
			if velo then
				return
			end
			velo = { antes = hud.Visible }
			hud.Visible = false
			velo.con = hud:GetPropertyChangedSignal("Visible"):Connect(function()
				if hud.Visible then
					velo.antes = true
					hud.Visible = false
				end
			end)
		elseif velo then
			velo.con:Disconnect()
			hud.Visible = velo.antes
			velo = nil
		end
	end

	local function premio(score)
		if not claimRemote then
			return
		end
		task.spawn(function()
			local ok, res = pcall(function()
				return claimRemote:InvokeServer("duelo", score)
			end)
			if not ui then
				return
			end
			if ok and type(res) == "table" and res.ok and (res.reward or 0) > 0 then
				ui:texto("premio", string.format("+%d notas", res.reward))
				if ctx.toast then
					ctx.toast(string.format("Duelo de Líneas · +%d notas", res.reward))
				end
			elseif ok and type(res) == "table" and res.why == "espera" then
				ui:texto("premio", string.format("Premio otra vez en %d s", math.ceil(res.wait or 0)))
			elseif ok and type(res) == "table" and res.why == "tope" then
				ui:texto("premio", "Ya tienes el tope de notas de hoy")
			end
		end)
	end

	local function cerrar()
		abierto = false
		callarBucles()
		velarPlaza(false)
		if ui then
			ui:cerrarTodo()
		end
		workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	end

	local function marcas()
		local lista = {}
		if zona then
			for _, d in zona:GetDescendants() do
				if d:IsA("BasePart") and d.Name:match("^PadEntrada_") then
					table.insert(lista, d)
				end
			end
		end
		return lista
	end
	local pads = {}

	-- prepara la zona (cuando está cargada cerca) y la partida, una vez
	local function asegurar()
		if juego then
			return true
		end
		if preparando then
			return false
		end
		zona = zona or workspace:FindFirstChild("Zona_DueloLineas", true)
		if not (zona and zona:FindFirstChild("Anclas") and zona:FindFirstChild("PadEntrada_1", true)) then
			return false
		end
		if not Carpeta:FindFirstChild("DueloRemoto") then
			return false -- el servidor aún no lo arrancó
		end
		preparando = true
		precargar()
		pads = marcas()
		local DJ = require(Carpeta:WaitForChild("DueloJuego"))
		ui = DUI.nuevo(ctx.gui)
		local ok, err = pcall(function()
			juego = DJ.nuevo({
				zona = zona,
				-- del retraso calibrado, como mucho 0,05 s (como en el Tambor)
				settings = { offset = math.min(ctx.offset and ctx.offset() or 0, 0.05) },
				sonar = sonar,
				musica = musica,
				ui = ui,
				claim = premio,
				alTerminar = cerrar,
			})
		end)
		preparando = false
		if not ok then
			warn("[MinijuegoDuelo] " .. tostring(err))
			return false
		end
		ui:al("boton_cerrar", function()
			sonar("ui_click")
			juego:salir()
		end)
		ui:al("boton_reglas", function()
			sonar("ui_click")
			juego:verReglas()
		end)
		ui:al("boton_entendido", function()
			sonar("ui_click")
			juego:volverMenu()
		end)
		ui:al("boton_unirse", function()
			sonar("ui_click")
			juego:unirse()
		end)
		ui:al("bots", function()
			juego:bots(not ui.botsActivo)
		end)
		ui:al("boton_otra", function()
			-- la revancha: de vuelta a la cola, ya apuntado
			sonar("ui_click")
			juego:abrirMenu()
			juego:unirse()
		end)
		ui:al("boton_salir_res", function()
			sonar("ui_click")
			juego:salir()
		end)
		-- las voces de Don Agujas, Paco Bocina y Tomasa Remaches
		pcall(function()
			local Animales = Modules:WaitForChild("Animales")
			local GS = require(Animales:WaitForChild("Sonidos"):WaitForChild("GolemSonidos"))
			SC.fusionar(require(Animales.Sonidos:WaitForChild("GolemSonidosConfig")))
			if juego.agujas then
				GS.agregar(juego.agujas, juego.animAgujas, "guardagujas")
			end
			if juego.paco then
				GS.agregar(juego.paco, juego.animPaco, "paco_bocina")
			end
			if juego.tomasa then
				GS.agregar(juego.tomasa, juego.animTomasa, "tomasa_remaches")
			end
		end)
		return true
	end

	local function abrir()
		abierto = true
		velarPlaza(true)
		sonar("ambiente")
	end

	function self.step(root)
		local pos = root.Position
		local flat = Vector3.new(pos.X - centro.X, 0, pos.Z - centro.Z).Magnitude
		-- (29/11/2026) la zona está en la Caverna: quien pasa por encima, por
		-- el parque, no está cerca (ni al revés)
		if math.abs(pos.Y - centro.Y) > 40 then
			flat = math.huge
		end
		if flat > LEJOS + 20 and not abierto then
			return
		end
		if not asegurar() then
			return
		end
		local e = juego.flujo.estado
		if abierto then
			-- se fue lejos andando: se cierra (y sale de la cola)
			if flat > LEJOS and e ~= "juego" and e ~= "cuenta" then
				juego:salir()
			end
			return
		end
		-- la ronda empezó contigo dentro (te apuntaste pisando una marca)
		if e == "cuenta" or e == "juego" then
			abrir()
			return
		end
		local cerca = false
		for _, pad in pads do
			if pad.Parent then
				local d = Vector3.new(pos.X - pad.Position.X, 0, pos.Z - pad.Position.Z).Magnitude
				if d < ENTRADA_RADIO then
					cerca = true
				end
			end
		end
		if cerca then
			if fueraDelPad then
				fueraDelPad = false
				abrir()
				juego:abrirMenu()
			end
		else
			fueraDelPad = true
		end
	end

	-- desde fuera (abrir niveles, la casa...): se deja el duelo
	function self.stop()
		if juego and abierto then
			juego:salir()
		end
	end

	return self
end

return M
