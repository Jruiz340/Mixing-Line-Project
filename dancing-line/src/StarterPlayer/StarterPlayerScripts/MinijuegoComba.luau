--[[
	MinijuegoComba (19/11/2026): LA COMBA DE LOS GOLEMS en el parque (minijuego
	2 de 5 del dueño; paquete en assets/minijuegos/2-comba). Une las piezas:
	  - la zona (la construye Lobby: "Zona_CombaGolems", en Lobby.MINIGAMES.comba),
	  - la partida del cliente (Minijuegos/Comba/CombaJuego: menú y cola -> 3-2-1
	    -> ronda saltando la cuerda -> eliminado/espectador -> resultados), con
	    Tío Molinete, Doña Badajo, Pita y Tito (PersonajesComba) y sus voces,
	  - la pantalla (CombaUI) y los sonidos y la música (SonidosCombaConfig, en
	    hojas de audio),
	  - el premio: ClaimMinigame("comba", score) (el servidor lo recorta con lo
	    que vio saltar, CombaServidor.scoreMaximo).
	La cola y las rondas las lleva el servidor (CombaService): de 1 a 12.
	Se abre al acercarte a la alfombra de entrada; se cierra con X o al irte.
]]
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))

local M = {}

local ENTRADA_RADIO = 6 -- studs desde el centro de PadEntrada para abrir el menú
local LEJOS = 60 -- studs desde el centro de la zona para cerrar

function M.start(ctx)
	local self = {}
	local player = Players.LocalPlayer
	local Carpeta = Modules:WaitForChild("Minijuegos"):WaitForChild("Comba")
	local SC = require(Carpeta:WaitForChild("SonidosCombaConfig"))
	local CUI = require(script.Parent:WaitForChild("CombaUI"))
	local claimRemote = Modules:WaitForChild("Remotes"):WaitForChild("ClaimMinigame", 10)
	local centro = Lobby.minigameAt("comba")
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
				return claimRemote:InvokeServer("comba", score)
			end)
			if not ui then
				return
			end
			if ok and type(res) == "table" and res.ok and (res.reward or 0) > 0 then
				ui:texto("premio", string.format("+%d notas", res.reward))
				if ctx.toast then
					ctx.toast(string.format("La Comba de los Golems · +%d notas", res.reward))
				end
			elseif ok and type(res) == "table" and res.why == "espera" then
				ui:texto("premio", string.format("Premio otra vez en %d s", math.ceil(res.wait or 0)))
			elseif ok and type(res) == "table" and res.why == "tope" then
				ui:texto("premio", "Ya tienes el tope de notas de hoy")
			end
		end)
	end

	--[[
		(19/11/2026, el dueño: "mi personaje es invisible cuando salto; lo ideal
		es que la skin se vea, y los demás, difuminados para no distraernos pero
		saber que hay gente jugando") La cámara de Roblox desvanece tu personaje
		cuando la tiene cerca (al saltar hacia ella). Mientras está abierta la
		comba: tú, siempre visible; los demás jugadores cerca de la zona, medio
		transparentes (solo en tu pantalla).
	]]
	local RunService = game:GetService("RunService")
	local visibleOn = false
	local function transparencia(char, k)
		for _, d in char:GetDescendants() do
			if d:IsA("BasePart") or d:IsA("Decal") then
				d.LocalTransparencyModifier = k
			end
		end
	end
	local function visibilidad(on)
		if on == visibleOn then
			return
		end
		visibleOn = on
		if on then
			RunService:BindToRenderStep("CombaVisibilidad", Enum.RenderPriority.Camera.Value + 1, function()
				for _, pl in Players:GetPlayers() do
					local ch = pl.Character
					local r = ch and ch:FindFirstChild("HumanoidRootPart")
					if r then
						if pl == player then
							transparencia(ch, 0)
						else
							local d = Vector3.new(r.Position.X - centro.X, 0, r.Position.Z - centro.Z).Magnitude
							transparencia(ch, d < 40 and 0.6 or 0)
						end
					end
				end
			end)
		else
			RunService:UnbindFromRenderStep("CombaVisibilidad")
			for _, pl in Players:GetPlayers() do
				if pl ~= player and pl.Character then
					transparencia(pl.Character, 0)
				end
			end
		end
	end

	local function cerrar()
		abierto = false
		visibilidad(false)
		callarBucles()
		velarPlaza(false)
		if ui then
			ui:cerrarTodo()
		end
		workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	end

	-- prepara la zona (cuando está cargada cerca) y la partida, una vez
	local function asegurar()
		if juego then
			return true
		end
		if preparando then
			return false
		end
		zona = zona or workspace:FindFirstChild("Zona_CombaGolems", true)
		if not (zona and zona:FindFirstChild("Anclas") and zona:FindFirstChild("PadEntrada", true)) then
			return false
		end
		if not Modules.Minijuegos.Comba:FindFirstChild("CombaRemoto") then
			return false -- el servidor aún no la arrancó
		end
		preparando = true
		precargar()
		local CJ = require(Carpeta:WaitForChild("CombaJuego"))
		ui = CUI.nuevo(ctx.gui)
		local ok, err = pcall(function()
			juego = CJ.nuevo({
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
			warn("[MinijuegoComba] " .. tostring(err))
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
		ui:al("boton_otra", function()
			sonar("ui_click")
			juego:otraVez()
		end)
		ui:al("boton_salir_res", function()
			sonar("ui_click")
			juego:salir()
		end)
		-- las voces de los golems y de Pita y Tito
		pcall(function()
			local Animales = Modules:WaitForChild("Animales")
			local GS = require(Animales:WaitForChild("Sonidos"):WaitForChild("GolemSonidos"))
			SC.fusionar(require(Animales.Sonidos:WaitForChild("GolemSonidosConfig")))
			for nombre, a in juego.golems or {} do
				local m = juego.modelos and juego.modelos[nombre]
				if m and a then
					GS.agregar(m, a, nombre)
				end
			end
			if juego.pita then
				GS.agregar(juego.pita, juego.animPita, "pita_cuentasaltos")
			end
			if juego.tito then
				GS.agregar(juego.tito, juego.animTito, "tito_cordel")
			end
		end)
		return true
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
		-- la ronda empezó contigo dentro (te apuntaste pisando la alfombra)
		if e == "cuenta" or e == "juego" then
			abierto = true
			velarPlaza(true)
			visibilidad(true)
			return
		end
		local pad = zona:FindFirstChild("PadEntrada", true)
		if not pad then
			return
		end
		local d = Vector3.new(pos.X - pad.Position.X, 0, pos.Z - pad.Position.Z).Magnitude
		if d < ENTRADA_RADIO then
			if fueraDelPad then
				fueraDelPad = false
				abierto = true
				velarPlaza(true)
				visibilidad(true)
				sonar("ambiente")
				juego:abrirMenu()
			end
		elseif d > ENTRADA_RADIO + 3 then
			fueraDelPad = true
		end
	end

	-- desde fuera (abrir niveles, la casa...): se deja la comba
	function self.stop()
		if juego and abierto then
			juego:salir()
		end
	end

	return self
end

return M
