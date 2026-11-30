--[[
	MinijuegoTambor (19/11/2026): EL TAMBOR DEL COMPÁS en el parque (minijuego
	1 de 5 del dueño; paquete en assets/minijuegos/1-tambor). Une las piezas:
	  - la zona (la construye Lobby: "Zona_TamborCompas", en Lobby.MINIGAMES.tambor),
	  - el golem Metrónomo, la Maestra Celestina y Don Garzón (PersonajesTambor,
	    solo en este cliente, con sus voces de GolemSonidos),
	  - la partida (Minijuegos/Tambor/TamborJuego: menú -> 3-2-1 -> 12 frases ->
	    resultados), la pantalla (TamborUI) y los efectos (VFXTambor),
	  - los sonidos del juego (SonidosTamborConfig.JUEGO, en hojas de audio),
	  - el premio: ClaimMinigame("tambor", frases superadas) -> 2 notas por
	    frase, con la espera y el tope del día de Minigames.
	Se abre al pisar la entrada (PadEntrada) y se cierra al irse lejos o con X.
]]
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))
local Carpeta = Modules:WaitForChild("Minijuegos"):WaitForChild("Tambor")

local M = {}

local ENTRADA_RADIO = 5 -- studs desde el centro de PadEntrada para abrir el menú
local LEJOS = 60 -- studs desde el centro de la zona para cerrar

function M.start(ctx)
	local self = {}
	local player = Players.LocalPlayer
	local TJ = require(Carpeta:WaitForChild("TamborJuego"))
	local CZ = require(Carpeta:WaitForChild("ConstruirZonaTambor"))
	local SC = require(Carpeta:WaitForChild("SonidosTamborConfig"))
	local TUI = require(script.Parent:WaitForChild("TamborUI"))
	local claimRemote = Modules:WaitForChild("Remotes"):WaitForChild("ClaimMinigame", 10)
	-- (19/11/2026) el modo Dúo: TamborDuoService empareja y pasa lo del otro
	local duoRemote = Modules.Remotes:WaitForChild("TamborDuo", 10)
	local buscando = false
	local function duoEnviar(que, valor)
		if duoRemote then
			duoRemote:FireServer(que, valor)
		end
	end
	local centro = Lobby.minigameAt("tambor")
	local zona, juego, ui
	local fueraDelPad = true
	local abierto = false
	local guardado = nil -- velocidad y salto del personaje mientras juega

	-- LOS SONIDOS DEL JUEGO (2D, desde las hojas de audio)
	local grupo = SoundService:FindFirstChild("Minijuegos") or Instance.new("SoundGroup")
	grupo.Name = "Minijuegos"
	grupo.Volume = 0.8
	grupo.Parent = SoundService
	local bucles = {}
	local pool = {}
	local enOrden = {}
	local rng = Random.new()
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
		return s, tonumber(dur) or 3
	end
	local function sonar(clave)
		local e = SC.JUEGO[clave]
		if not e then
			return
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
			return
		end
		if e.bucle then
			if bucles[clave] then
				return
			end
			local s = sonido(id)
			s.Looped = true
			s.Volume = 0.35
			s:Play()
			bucles[clave] = s
			return
		end
		-- (19/11/2026, el dueño: "no se escucha bien") cada sonido se crea UNA
		-- vez (4 copias, para golpes seguidos) y se reutiliza: antes se creaba
		-- uno nuevo en cada golpe y podía sonar tarde mientras cargaba
		local p = pool[id]
		if not p then
			p = { i = 0 }
			for k = 1, 4 do
				p[k] = sonido(id)
			end
			pool[id] = p
		end
		p.i = p.i % 4 + 1
		local s = p[p.i]
		s.Volume = clave == "metronomo_tic" and 0.3 or (clave == "pum" or clave == "tac") and 1 or e.bus == "ui" and 0.5 or e.bus == "voz" and 0.6 or 0.75
		local ini = id:match("|([%d%.]+)|")
		s.TimePosition = tonumber(ini) or 0
		s:Play()
	end
	-- las hojas de audio, cargadas antes de jugar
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
	local function callarBucles()
		for k, s in pairs(bucles) do
			s:Destroy()
			bucles[k] = nil
		end
	end

	--[[
		(19/11/2026, visto con Play) Mientras está abierto, fuera la interfaz
		de la plaza (pastillas, JUGAR, ofertas, ruleta: todo en LobbyHUD), que
		se quedaba encima del menú y del juego. Si algo la vuelve a enseñar,
		se esconde otra vez.
	]]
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

	--[[
		(19/11/2026, visto con Play) Tu personaje está entre la cámara y el
		golem: mientras tocas se ve medio transparente y sin el nombre encima
		(solo en tu pantalla), para ver al Maestro y su tambor.
	]]
	local fantasma = nil
	local function transparentar(on)
		local char = player.Character
		if on then
			if fantasma or not char then
				return
			end
			fantasma = { guis = {} }
			for _, d in char:GetDescendants() do
				if d:IsA("BillboardGui") and d.Enabled then
					d.Enabled = false
					table.insert(fantasma.guis, d)
				end
			end
			fantasma.con = game:GetService("RunService").RenderStepped:Connect(function()
				local c = player.Character
				if not c then
					return
				end
				for _, d in c:GetDescendants() do
					if d:IsA("BasePart") or d:IsA("Decal") then
						d.LocalTransparencyModifier = 0.7
					end
				end
			end)
		elseif fantasma then
			fantasma.con:Disconnect()
			for _, g in fantasma.guis do
				if g.Parent then
					g.Enabled = true
				end
			end
			fantasma = nil
			if char then
				for _, d in char:GetDescendants() do
					if d:IsA("BasePart") or d:IsA("Decal") then
						d.LocalTransparencyModifier = 0
					end
				end
			end
		end
	end

	-- el jugador, quieto en su sitio delante del tambor mientras toca
	local function plantar(on, punto)
		transparentar(on)
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not (hum and root) then
			return
		end
		if on then
			if not guardado then
				guardado = { ws = hum.WalkSpeed, jp = hum.JumpPower, jh = hum.JumpHeight }
			end
			hum.WalkSpeed, hum.JumpPower, hum.JumpHeight = 0, 0, 0
			local a = zona and CZ.ancla(zona, punto or "PuntoJugador")
			if a then
				root.CFrame = a.WorldCFrame + Vector3.new(0, 3, 0)
			end
		elseif guardado then
			hum.WalkSpeed, hum.JumpPower, hum.JumpHeight = guardado.ws, guardado.jp, guardado.jh
			guardado = nil
		end
	end

	local function premio(score)
		if not claimRemote then
			return
		end
		task.spawn(function()
			local ok, res = pcall(function()
				return claimRemote:InvokeServer("tambor", score)
			end)
			if not ui then
				return
			end
			if ok and type(res) == "table" and res.ok and (res.reward or 0) > 0 then
				ui:texto("premio", string.format("+%d notas", res.reward))
				if ctx.toast then
					ctx.toast(string.format("El Tambor del Compás · +%d notas", res.reward))
				end
			elseif ok and type(res) == "table" and res.why == "espera" then
				ui:texto("premio", string.format("Premio otra vez en %d s", math.ceil(res.wait or 0)))
			elseif ok and type(res) == "table" and res.why == "tope" then
				ui:texto("premio", "Ya tienes el tope de notas de hoy")
			else
				ui:texto("premio", score > 0 and "" or "Supera alguna frase para ganar notas")
			end
		end)
	end

	local function cerrar()
		abierto = false
		if buscando or duoRemote then
			buscando = false
			duoEnviar("salir")
		end
		callarBucles()
		plantar(false)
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
		zona = zona or workspace:FindFirstChild("Zona_TamborCompas", true)
		if not (zona and zona:FindFirstChild("Anclas") and zona:FindFirstChild("PadEntrada", true)) then
			return false
		end
		precargar()
		ui = TUI.nuevo(ctx.gui)
		juego = TJ.nuevo({
			zona = zona,
			gui = ctx.gui,
			-- (19/11/2026) del retraso calibrado de los niveles, como mucho
			-- 0,05 s: aquí se sigue sobre todo a la vista (el aro y las luces) y
			-- un retraso grande hacía que los toques a tiempo contaran como fallos
			settings = { offset = math.min(ctx.offset and ctx.offset() or 0, 0.05) },
			sonar = sonar,
			ui = ui,
			claim = premio,
			alTerminar = cerrar,
			duo = {
				golpe = function(g)
					duoEnviar("golpe", g)
				end,
				puntos = function(n)
					duoEnviar("puntos", n)
				end,
				fin = function(n)
					duoEnviar("fin", n)
				end,
			},
		})
		local function marcarModo(duo)
			ui:img("modo_solo", duo and "boton_modo_normal" or "boton_modo_seleccionado")
			ui:img("modo_duo", duo and "boton_modo_seleccionado" or "boton_modo_normal")
		end
		ui:al("modo_solo", function()
			sonar("ui_click")
			juego:elegirModo("solo")
			marcarModo(false)
			if buscando then
				buscando = false
				duoEnviar("cancelar")
			end
			ui:texto("premio_hoy", "Hasta 24 notas por partida (2 por frase)")
		end)
		if duoRemote then
			duoRemote.OnClientEvent:Connect(function(que, valor)
				if not juego then
					return
				end
				if que == "esperando" then
					ui:texto("premio_hoy", "Esperando a otro jugador que elija Dúo…")
				elseif que == "lejos" then
					buscando = false
					if ctx.toast then
						ctx.toast("Acércate al tambor para tocar en dúo")
					end
				elseif que == "empieza" and type(valor) == "table" then
					if not abierto or juego.flujo.estado ~= "menu" then
						duoEnviar("salir")
						return
					end
					buscando = false
					plantar(true, valor.lado == 2 and "PuntoJugador2" or "PuntoJugador")
					if ctx.toast then
						ctx.toast("Dúo con " .. tostring(valor.rival) .. ": ¡a ver quién toca mejor!")
					end
					juego:empezarDuo(valor)
				elseif que == "rival_golpe" then
					juego:golpeRival(valor)
				elseif que == "rival_puntos" and type(valor) == "number" then
					juego:puntosRival(valor)
				elseif que == "rival_fin" and type(valor) == "number" then
					juego:puntosRival(valor, true)
				elseif que == "rival_salio" then
					juego:rivalSalio()
					if ctx.toast then
						ctx.toast("Tu pareja dejó el dúo")
					end
				end
			end)
		end
		-- los botones de la pantalla
		ui:al("boton_jugar", function()
			sonar("ui_click")
			if juego.modo == "duo" then
				if not buscando then
					buscando = true
					ui:texto("premio_hoy", "Buscando pareja…")
					duoEnviar("buscar")
				end
				return
			end
			plantar(true)
			juego:empezar()
		end)
		ui:al("boton_reglas", function()
			sonar("ui_click")
			juego.flujo:ir("reglas")
		end)
		ui:al("boton_entendido", function()
			sonar("ui_click")
			juego.flujo:ir("menu")
		end)
		ui:al("modo_duo", function()
			sonar("ui_click")
			juego:elegirModo("duo")
			marcarModo(true)
			ui:texto("premio_hoy", "Elige ¡A tocar! y espera a otro jugador")
		end)
		ui:al("boton_cerrar", function()
			juego:salir()
		end)
		ui:al("boton_salir", function()
			juego:salir()
		end)
		ui:al("boton_salir_res", function()
			juego:salir()
		end)
		ui:al("boton_otra", function()
			sonar("ui_click")
			if juego.duo then
				-- en el dúo se vuelve al menú para buscar pareja otra vez
				duoEnviar("salir")
				plantar(false)
				juego:otraVez()
				return
			end
			plantar(true)
			juego:otraVez()
		end)
		-- PUM y TAC táctiles: al apretar (no al soltar) para no perder tiempo
		ui:al("boton_pum:abajo", function()
			juego:tocar("PUM")
		end)
		ui:al("boton_tac:abajo", function()
			juego:tocar("TAC")
		end)
		-- los personajes, sus voces y los péndulos de adorno
		pcall(function()
			juego:prepararPersonajes()
			local Animales = Modules:WaitForChild("Animales")
			local GS = require(Animales:WaitForChild("Sonidos"):WaitForChild("GolemSonidos"))
			SC.fusionar(require(Animales.Sonidos:WaitForChild("GolemSonidosConfig")))
			if juego.golem then
				GS.agregar(juego.golem, juego.animGolem, "metronomo")
			end
			if juego.maestra then
				GS.agregar(juego.maestra, juego.animMaestra, "maestra_celestina")
			end
			if juego.garzon then
				GS.agregar(juego.garzon, juego.animGarzon, "don_garzon")
			end
		end)
		pcall(CZ.animarPendulos, zona)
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
		if abierto then
			-- se fue lejos andando (o lo movieron): se cierra y cobra lo que lleve
			if flat > LEJOS and juego.flujo.estado ~= "juego" and juego.flujo.estado ~= "cuenta" then
				juego:salir()
			end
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
				sonar("ambiente_escenario")
				juego:abrirMenu()
			end
		elseif d > ENTRADA_RADIO + 3 then
			fueraDelPad = true
		end
	end

	-- desde fuera (abrir niveles, la casa...): se deja la partida
	function self.stop()
		if juego and abierto then
			juego:salir()
		end
	end

	return self
end

return M
