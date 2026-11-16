--[[
	LOS MINIJUEGOS DEL PARQUE, del lado del cliente (06/10/2026; rehechos
	el 07/10/2026 porque el dueño los vio pequeños y confusos). Los
	construye Lobby (Lobby.MINIGAMES) y los premios los decide el servidor
	(ClaimMinigame, Minigames.claimGame). Aqui: el juego, las luces, los
	sonidos, la pantalla de cada juego y un marcador arriba al centro.

	Pisar el circulo de salida abre una TARJETA (a la derecha) que explica
	el juego en tres frases y dice el premio, con "¡Empezar!" (o E / A del
	mando). Al empezar, cuenta atras 3-2-1. Arriba, el marcador con un
	boton para salir.

	  ECO DEL RITMO (simon): las cuatro baldosas (cada una con su color, su
	    simbolo y su nota) se encienden en serie; repitela pisandolas en el
	    mismo orden. Cada ronda, una mas. Fallar acaba la partida. La
	    pantalla del fondo dice "MIRA" o "¡TU TURNO!".
	  BALDOSAS LOCAS (tiles): 20 rondas; se enciende una baldosa y hay que
	    pisarla antes de que se apague (se pone roja cuando le queda poco),
	    cada vez mas rapido.
	  LABERINTO (maze): al cruzar la entrada empieza el reloj (y el servidor
	    apunta la hora: ver Minigames.mazeTimeOk); llega al cofre del centro,
	    sigue el haz de luz. Al llegar, te saca a la entrada.
	  LLUVIA DE NOTAS (notes): 30 segundos; caen notas doradas en la
	    pradera, cada una con su sombra en el suelo donde va a caer;
	    atrapalas. Las de arcoiris valen 3.
	Alejarse del juego lo deja (y cobra lo que llevaras).
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))
local Minigames = require(Modules:WaitForChild("Minigames"))
local UI = require(script.Parent:WaitForChild("UI"))

local LobbyMinigames = {}

-- (04/11/2026) coral, latón, verde azulado y ciruela, como en Lobby.luau;
-- encendidas, el mismo tono más vivo.
local PAD_COLORS = { Color3.fromRGB(184, 84, 70), Color3.fromRGB(196, 150, 70), Color3.fromRGB(52, 128, 110), Color3.fromRGB(110, 80, 150) }
local PAD_LIT = { Color3.fromRGB(255, 130, 100), Color3.fromRGB(255, 210, 110), Color3.fromRGB(90, 220, 180), Color3.fromRGB(180, 130, 255) }
local PAD_PITCH = { 1, 1.26, 1.5, 1.78 }

-- Lo que dice la tarjeta de cada juego.
LobbyMinigames.INFO = {
	simon = {
		icon = "🎵", title = "ECO DEL RITMO", tint = "lilac",
		how = "1. Mira y escucha: las baldosas se encienden en orden.\n2. Luego písalas en el MISMO orden.\n3. Cada ronda hay una más. ¡Si fallas, se acaba!",
		prize = "Premio: 2 notas por ronda superada",
	},
	tiles = {
		icon = "⚡", title = "BALDOSAS LOCAS", tint = "butter",
		how = "1. Se enciende UNA baldosa amarilla.\n2. Corre y písala antes de que se apague (se pone roja al final).\n3. Son 20 rondas, cada vez más rápido.",
		prize = "Premio: 1 nota cada 2 aciertos",
	},
	notes = {
		icon = "♪", title = "LLUVIA DE NOTAS", tint = "peach",
		how = "1. Durante 30 segundos caen notas del cielo.\n2. Ponte sobre la SOMBRA donde va a caer cada una.\n3. Las de arcoíris valen 3.",
		prize = "Premio: 1 nota por cada nota atrapada",
	},
}

local function flat(v)
	return Vector3.new(v.X, 0, v.Z)
end

function LobbyMinigames.start(ctx)
	local player = Players.LocalPlayer
	local remotes = Modules:WaitForChild("Remotes")
	local claimRemote = remotes:WaitForChild("ClaimMinigame", 10)
	local self = { current = nil, offer = nil }

	----------------------------------------------------------------
	-- El marcador: una pastilla arriba al centro, con boton de salir.

	local hud = Instance.new("Frame")
	hud.Name = "MinigameHud"
	hud.AnchorPoint = Vector2.new(0.5, 0)
	hud.Position = UDim2.new(0.5, 0, 0, 52)
	hud.Size = UDim2.new(0, 420, 0, 66)
	hud.BackgroundColor3 = Color3.new(1, 1, 1)
	hud.Visible = false
	hud.Parent = ctx.gui
	UI.corner(hud, 24)
	UI.stroke(hud, UI.pastel.lilac.lip, 3, 0)
	UI.fit(hud, 1280, 720, 0.65, 1)
	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Font = UI.font.display
	title.TextSize = 21
	title.TextColor3 = UI.pastel.lilac.lip -- (12/11/2026) sobre blanco: oscura
	title.Position = UDim2.new(0, 16, 0, 6)
	title.Size = UDim2.new(1, -80, 0, 26)
	title.Parent = hud
	local info = Instance.new("TextLabel")
	info.BackgroundTransparency = 1
	info.Font = UI.font.bold
	info.TextSize = 16
	info.TextColor3 = UI.pastel.lilac.lip
	info.Position = UDim2.new(0, 16, 0, 34)
	info.Size = UDim2.new(1, -80, 0, 24)
	info.Parent = hud
	local quit = UI.tile(hud, { name = "Quit", icon = "✕", iconSize = 20, tint = "coral", width = UDim2.new(0, 46, 0, 48), radius = 18, shine = false })
	quit.AnchorPoint = Vector2.new(1, 0.5)
	quit.Position = UDim2.new(1, -10, 0.5, -2)

	-- La cuenta atras: un numero enorme en el centro.
	local big = Instance.new("TextLabel")
	big.Name = "Countdown"
	big.BackgroundTransparency = 1
	big.AnchorPoint = Vector2.new(0.5, 0.5)
	big.Position = UDim2.new(0.5, 0, 0.38, 0)
	big.Size = UDim2.new(0, 300, 0, 160)
	big.Font = UI.font.display
	big.TextSize = 120
	big.TextColor3 = Color3.new(1, 1, 1)
	big.TextStrokeTransparency = 0.2
	big.Visible = false
	big.Parent = ctx.gui

	-- (16/11/2026) LA BARRA v4 DURANTE LA PARTIDA (MinijuegosV4.hud) para el
	-- Eco del ritmo, las Baldosas y el laberinto: lee el estado real de
	-- cada juego cada vez que se llama a show(). Los rótulos de la maqueta
	-- que no son nuestros se cambian (Baldosas no tiene reloj; el laberinto
	-- cuenta hacia arriba y no hay vidas en el Eco).
	local MJ, MJP = nil, nil
	pcall(function()
		local kit = Modules:WaitForChild("KitV4", 5)
		MJ = require(kit:WaitForChild("MinijuegosV4"))
		MJP = require(kit:WaitForChild("PantallaV4"))
	end)
	local V4GAME = { simon = "Simon", tiles = "Baldosas", maze = "Laberinto" }
	local function v4layer()
		return require(script.Parent:WaitForChild("LobbyGames")).v4Layer()
	end
	local games -- los juegos (se llena más abajo)
	local v4hud, v4hudGame = nil, nil
	local SHAPES = { "circulo", "triangulo", "cuadrado", "rombo" }
	local function showV4()
		local id = self.current
		local juego = id and V4GAME[id]
		if not (MJ and juego) then
			return false
		end
		if v4hudGame ~= id or not v4hud then
			local ok, h = pcall(MJ.hud, v4layer(), juego, {
				salir = function()
					self.stop()
				end,
			})
			if not ok or not h then
				return false
			end
			v4hud, v4hudGame = h, id
			pcall(function()
				if id == "simon" then
					h.vidas(0, 0)
				elseif id == "tiles" then
					h.cambiar("PUNTOS", "ACIERTOS")
					h.cambiar("TIEMPO", "RONDA")
					h.cambiar("Pisa las baldosas con estrella", "Pisa la baldosa que se enciende")
				elseif id == "maze" then
					h.cambiar("QUEDA", "TIEMPO")
					h.cambiar("Busca la bandera de salida", "Llega al cofre del centro")
					h.cambiar("Salida", "")
					h.visible("Tiempo", false)
					h.visible("Tiempo_Relleno", false)
				end
			end)
		end
		local h = v4hud
		if not games then
			return true
		end
		pcall(function()
			if id == "simon" then
				local formas = {}
				for k, p in ipairs(games.simon.seq or {}) do
					if k <= 7 then
						formas[k] = SHAPES[p] or "circulo"
					end
				end
				h.secuencia(formas, games.simon.phase == "input" and math.max(0, (games.simon.pos or 1) - 1) or 0)
				h.texto("Valor_Ronda", tostring(games.simon.round or 0))
				h.turno(games.simon.phase == "input")
			elseif id == "tiles" then
				h.texto("Valor_Puntos", string.format("%d", games.tiles.hits or 0))
				h.texto("Valor_Tiempo", string.format("%d/20", games.tiles.round or 0))
				h.visible("Racha", (games.tiles.streak or 0) >= 3)
				h.textoEn("Racha", string.format("x%d", games.tiles.streak or 0))
			end
		end)
		return true
	end

	local function show(t, i)
		if showV4() then
			hud.Visible = false
			return
		end
		hud.Visible = true
		title.Text = t
		info.Text = i or ""
	end
	local function hide()
		if v4hud then
			pcall(v4hud.cerrar)
			v4hud, v4hudGame = nil, nil
		end
		hud.Visible = false
	end

	-- La pantalla grande de cada juego (si ya llego con el streaming).
	local function screen(name, text)
		local lobby = workspace:FindFirstChild("Lobby")
		local part = lobby and lobby:FindFirstChild(name, true)
		local gui = part and part:FindFirstChild("Screen")
		local label = gui and gui:FindFirstChildOfClass("TextLabel")
		if label then
			label.Text = text
		end
	end

	-- Un sonido de nota, con su tono.
	local note = Instance.new("Sound")
	note.SoundId = "rbxasset://sounds/electronicpingshort.wav"
	note.Volume = 0.45
	note.Parent = workspace.CurrentCamera
	local function ping(pitch)
		local s = note:Clone()
		s.PlaybackSpeed = pitch or 1
		s.Parent = note.Parent
		s:Play()
		task.delay(1.5, function()
			s:Destroy()
		end)
	end

	-- Las piezas del juego que esten en el mapa (con streaming, si llegaron).
	local function partNamed(name)
		local lobby = workspace:FindFirstChild("Lobby")
		return lobby and lobby:FindFirstChild(name, true)
	end

	--[[
		(16/11/2026) LOS MINIJUEGOS v4 (diseño de Grok, MinijuegosV4): la
		tarjeta "Cómo se juega" de madera, la cuenta 3-2-1 y la pantalla de
		ganar/perder, para el Eco del ritmo (Simon), las Baldosas locas y el
		laberinto. Los números son los de verdad: lo que hiciste y el premio
		que da el servidor (si no da, no sale). La lluvia de notas sigue con
		lo de antes (no tiene diseño v4). Si KitV4 falla, todo sigue como antes.
	]]
	-- (games se declara arriba, junto a la barra v4, y se llena más abajo)

	-- Cobrar al servidor y celebrar. `v4`: lo que dice la pantalla de
	-- resultado (rotulo, valor, gana, mejor, record).
	local function claim(id, score, label, v4)
		if not claimRemote then
			return
		end
		local quiet = self.quiet
		self.quiet = false
		task.spawn(function()
			local ok, result = pcall(function()
				return claimRemote:InvokeServer(id, score)
			end)
			if not ok or typeof(result) ~= "table" then
				return
			end
			if MJ and V4GAME[id] and v4 and not quiet then
				local shown = pcall(MJ.resultado, v4layer(), V4GAME[id], {
					gana = v4.gana ~= false,
					resumen = label,
					rotulo = v4.rotulo,
					valor = v4.valor,
					mejor = v4.mejor,
					record = v4.record,
					premio = result.ok and (result.reward or 0) or 0,
				}, {
					otraVez = function()
						if id ~= "maze" and self.current == nil and games and games[id] then
							games[id].start()
						end
					end,
					salir = function() end,
				})
				if shown then
					if result.why == "espera" and result.wait then
						ctx.toast("El próximo premio de este juego, en " .. Minigames.clock(result.wait))
					elseif result.why == "tope" then
						ctx.toast("Hoy ya ganaste el máximo en los minijuegos. ¡Mañana más!")
					end
					return
				end
			end
			if result.ok and (result.reward or 0) > 0 then
				ctx.celebrate({ icon = "🎮", title = label, subtitle = string.format("%d puntos", score), notas = result.reward, tint = "lilac" })
			elseif result.ok then
				ctx.toast(label .. string.format(" · %d puntos (sin premio: hoy ya ganaste mucho)", score))
			elseif result.why == "espera" and result.wait then
				ctx.toast(string.format("%s · %d puntos · el próximo premio en %s", label, score, Minigames.clock(result.wait)))
			elseif result.why == "tope" then
				ctx.toast("Hoy ya ganaste el máximo en los minijuegos. ¡Mañana más!")
			end
		end)
	end

	-- 3, 2, 1, ¡YA! y luego `fn` (si nadie lo cancelo).
	local function countdown(id, fn)
		self.current = id
		if MJ and V4GAME[id] then
			-- la cuenta cierra la barra: se vuelve a abrir al empezar
			v4hud, v4hudGame = nil, nil
			local ok = pcall(MJ.cuenta, v4layer(), V4GAME[id], function()
				ping(1.6)
				if self.current == id then
					fn()
				end
			end)
			if ok then
				return
			end
		end
		task.spawn(function()
			for _, s in ipairs({ "3", "2", "1", "¡YA!" }) do
				if self.current ~= id then
					big.Visible = false
					return
				end
				big.Text = s
				big.Visible = true
				big.TextTransparency = 0
				big.Size = UDim2.new(0, 360, 0, 190)
				TweenService:Create(big, TweenInfo.new(0.7, Enum.EasingStyle.Quad), { Size = UDim2.new(0, 260, 0, 140), TextTransparency = 0.3 }):Play()
				ping(s == "¡YA!" and 1.6 or 1)
				task.wait(0.75)
			end
			big.Visible = false
			if self.current == id then
				fn()
			end
		end)
	end

	----------------------------------------------------------------
	-- ECO DEL RITMO

	local simon = {}
	local function lightPad(i, on)
		local pad = partNamed("SimonPad" .. i)
		if pad then
			pad.Color = on and PAD_LIT[i] or PAD_COLORS[i]
			pad.Material = on and Enum.Material.Neon or Enum.Material.SmoothPlastic
		end
	end
	local function flashPad(i, seconds)
		lightPad(i, true)
		ping(PAD_PITCH[i])
		task.delay(seconds or 0.4, function()
			lightPad(i, false)
		end)
	end
	function simon.start()
		simon.seq, simon.pos, simon.round = {}, 1, 0
		simon.pads = Lobby.simonPads()
		simon.onPad = nil
		simon.phase = "wait"
		show("🎵 ECO DEL RITMO", "¡Prepárate!")
		countdown("simon", simon.next)
	end
	function simon.next()
		simon.round += 1
		table.insert(simon.seq, math.random(1, 4))
		simon.pos = 1
		simon.phase = "show"
		show("🎵 ECO DEL RITMO", string.format("Ronda %d · 👀 ¡mira y escucha!", simon.round))
		screen("SimonScreen", "👀 MIRA")
		task.spawn(function()
			task.wait(0.9)
			for _, i in ipairs(simon.seq) do
				if self.current ~= "simon" then
					return
				end
				flashPad(i, 0.45)
				task.wait(math.max(0.36, 0.7 - simon.round * 0.02))
			end
			if self.current == "simon" then
				simon.phase = "input"
				show("🎵 ECO DEL RITMO", string.format("Ronda %d · 👟 ¡tu turno! (0/%d)", simon.round, #simon.seq))
				screen("SimonScreen", "¡TU TURNO!")
			end
		end)
	end
	function simon.finish()
		local score = math.max(0, (simon.round or 1) - 1)
		self.current = nil
		hide()
		for i = 1, 4 do
			lightPad(i, false)
		end
		screen("SimonScreen", string.format("RÉCORD: %d", score))
		claim("simon", score, "Eco del ritmo", { gana = score > 0, rotulo = "Rondas", valor = tostring(score) })
	end
	function simon.step(pos)
		if (flat(pos) - flat(Lobby.minigameAt("simon"))).Magnitude > Lobby.GAME_SIZE.simon.leave then
			simon.finish()
			return
		end
		if simon.phase ~= "input" then
			return
		end
		local half = Lobby.GAME_SIZE.simon.pad / 2 - 0.2
		local on = nil
		for i, c in ipairs(simon.pads) do
			local d = flat(pos) - flat(c)
			if math.abs(d.X) < half and math.abs(d.Z) < half then
				on = i
			end
		end
		if on ~= simon.onPad then
			simon.onPad = on
			if on then
				if on == simon.seq[simon.pos] then
					flashPad(on, 0.3)
					simon.pos += 1
					show("🎵 ECO DEL RITMO", string.format("Ronda %d · 👟 ¡tu turno! (%d/%d)", simon.round, simon.pos - 1, #simon.seq))
					if simon.pos > #simon.seq then
						simon.phase = "wait"
						show("🎵 ECO DEL RITMO", string.format("✅ ¡Bien! Ronda %d superada", simon.round))
						screen("SimonScreen", "✅ ¡BIEN!")
						task.delay(1, function()
							if self.current == "simon" then
								simon.next()
							end
						end)
					end
				else
					ping(0.5)
					show("🎵 ECO DEL RITMO", "❌ ¡Ups! Esa no era")
					screen("SimonScreen", "❌ ¡UPS!")
					lightPad(simon.seq[simon.pos], true)
					simon.phase = "over"
					task.delay(1.2, simon.finish)
				end
			end
		end
	end

	----------------------------------------------------------------
	-- BALDOSAS LOCAS

	local tiles = {}
	local function lightTile(i, color)
		local tile = partNamed("Tile" .. i)
		if tile then
			tile.Color = color or Color3.fromRGB(236, 226, 206)
			tile.Material = color and Enum.Material.Neon or Enum.Material.SmoothPlastic
		end
	end
	function tiles.start()
		tiles.pads = Lobby.tilePads()
		tiles.round, tiles.hits, tiles.lit, tiles.streak = 0, 0, nil, 0
		show("⚡ BALDOSAS LOCAS", "¡Prepárate!")
		countdown("tiles", tiles.next)
	end
	function tiles.next()
		if tiles.lit then
			lightTile(tiles.lit, nil)
		end
		tiles.round += 1
		if tiles.round > 20 then
			tiles.finish()
			return
		end
		local pick
		repeat
			pick = math.random(1, #tiles.pads)
		until pick ~= tiles.lit
		tiles.lit = pick
		tiles.t0 = os.clock()
		tiles.span = math.max(0.9, 2.3 - tiles.round * 0.07)
		lightTile(pick, Color3.fromRGB(255, 200, 40))
		show("⚡ BALDOSAS LOCAS", string.format("Ronda %d/20 · aciertos %d%s", tiles.round, tiles.hits, tiles.streak >= 3 and ("  ·  🔥 x" .. tiles.streak) or ""))
		screen("TilesScreen", string.format("%d / 20", tiles.hits))
	end
	function tiles.finish()
		if tiles.lit then
			lightTile(tiles.lit, nil)
		end
		self.current = nil
		hide()
		screen("TilesScreen", string.format("ACIERTOS: %d", tiles.hits or 0))
		claim("tiles", tiles.hits or 0, "Baldosas locas", { gana = (tiles.hits or 0) > 0, rotulo = "Aciertos", valor = string.format("%d / 20", tiles.hits or 0) })
	end
	function tiles.step(pos)
		if (flat(pos) - flat(Lobby.minigameAt("tiles"))).Magnitude > Lobby.GAME_SIZE.tiles.leave then
			tiles.finish()
			return
		end
		if not tiles.lit then
			return
		end
		local c = tiles.pads[tiles.lit]
		local d = flat(pos) - flat(c)
		local half = Lobby.GAME_SIZE.tiles.tile / 2 + 0.4
		local left = (tiles.t0 + tiles.span) - os.clock()
		if math.abs(d.X) < half and math.abs(d.Z) < half then
			tiles.hits += 1
			tiles.streak += 1
			ping(1.4 + math.min(tiles.streak, 8) * 0.05)
			lightTile(tiles.lit, Color3.fromRGB(60, 220, 140))
			local done = tiles.lit
			tiles.lit = nil
			task.delay(0.25, function()
				lightTile(done, nil)
				if self.current == "tiles" then
					tiles.next()
				end
			end)
		elseif left <= 0 then
			ping(0.6)
			tiles.streak = 0
			lightTile(tiles.lit, nil)
			tiles.lit = nil
			task.delay(0.25, function()
				if self.current == "tiles" then
					tiles.next()
				end
			end)
		elseif left < tiles.span * 0.35 then
			-- Le queda poco: se pone roja.
			lightTile(tiles.lit, Color3.fromRGB(255, 90, 70))
		end
	end

	----------------------------------------------------------------
	-- EL LABERINTO

	local maze = {}
	local function clockOf(s)
		return string.format("%d:%04.1f", s // 60, s % 60)
	end
	--[[
		Dentro del laberinto la cámara va cerca (04/11/2026): así no se
		puede subir por encima de los setos para ver el camino. Al salir o
		llegar al cofre vuelve a como estaba.
	]]
	function maze.lockCamera(on)
		if on and not maze.savedZoom then
			maze.savedZoom = player.CameraMaxZoomDistance
			player.CameraMaxZoomDistance = 7
		elseif not on and maze.savedZoom then
			player.CameraMaxZoomDistance = maze.savedZoom
			maze.savedZoom = nil
		end
	end
	function maze.start()
		maze.t0 = os.clock()
		self.current = "maze"
		maze.lockCamera(true)
		show("🌿 LABERINTO", "¡Llega al cofre del centro! Sin pistas: solo tu memoria")
		if claimRemote then
			task.spawn(pcall, function()
				claimRemote:InvokeServer("mazeStart")
			end)
		end
	end
	function maze.step(pos)
		local half = Lobby.MAZE.cells * Lobby.MAZE.size / 2
		if (flat(pos) - flat(Lobby.minigameAt("maze"))).Magnitude > half * 1.5 + 12 then
			self.current = nil
			maze.lockCamera(false)
			hide()
			return
		end
		info.Text = "⏱ " .. clockOf(os.clock() - maze.t0) .. "   ·   busca el cofre del centro"
		if v4hud and v4hudGame == "maze" then
			pcall(v4hud.texto, "Valor_Tiempo", clockOf(os.clock() - maze.t0))
		end
	end
	function maze.goal()
		local time = maze.t0 and (os.clock() - maze.t0) or nil
		self.current = nil
		maze.lockCamera(false)
		hide()
		local v4 = { gana = true, rotulo = "Tiempo", valor = time and clockOf(time) or "—" }
		if time then
			local best = player:GetAttribute("MazeBest")
			if not best or time < best then
				player:SetAttribute("MazeBest", time)
				v4.record = best ~= nil
			end
			v4.mejor = clockOf(player:GetAttribute("MazeBest"))
		end
		claim("maze", 1, "LABERINTO" .. (time and (" · " .. clockOf(time)) or ""), v4)
		-- Y fuera: a la entrada, mirando al sendero.
		task.delay(2.5, function()
			local character = player.Character
			if character and character.Parent then
				local at = Lobby.mazeEntry() + Vector3.new(0, 4, 0)
				local out = (Lobby.gameFrame("maze") * CFrame.new(0, 0, 100)).Position
				character:PivotTo(CFrame.lookAt(at, Vector3.new(out.X, at.Y, out.Z)))
			end
		end)
	end

	----------------------------------------------------------------
	-- LLUVIA DE NOTAS

	local notes = {}
	local RAINBOW = { Color3.fromRGB(255, 90, 120), Color3.fromRGB(255, 200, 60), Color3.fromRGB(90, 220, 140), Color3.fromRGB(90, 160, 255), Color3.fromRGB(200, 120, 255) }
	local function makeNote(at, rainbow)
		local m = Instance.new("Model")
		m.Name = "FallingNote"
		local gold = Color3.fromRGB(255, 206, 84)
		local function p(size, offset, shape, color)
			local part = Instance.new("Part")
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = false
			part.Material = Enum.Material.Neon
			part.Color = color or gold
			part.Size = size
			if shape then
				part.Shape = shape
			end
			part:SetAttribute("Offset", offset)
			part.Parent = m
			return part
		end
		local scale = rainbow and 1.5 or 1.2
		p(Vector3.new(1.1, 1.1, 1.1) * scale, Vector3.new(-0.35, -0.6, 0) * scale, Enum.PartType.Ball, rainbow and RAINBOW[1])
		p(Vector3.new(0.22, 1.8, 0.22) * scale, Vector3.new(0.15, 0.3, 0) * scale, nil, rainbow and RAINBOW[3])
		p(Vector3.new(0.8, 0.25, 0.22) * scale, Vector3.new(0.5, 1.05, 0) * scale, nil, rainbow and RAINBOW[5])
		-- La sombra donde va a caer: un circulo que se oscurece al bajar.
		local shadow = Instance.new("Part")
		shadow.Name = "Shadow"
		shadow.Anchored = true
		shadow.CanCollide = false
		shadow.CanQuery = false
		shadow.CanTouch = false
		shadow.CastShadow = false
		shadow.Shape = Enum.PartType.Cylinder
		shadow.Material = Enum.Material.SmoothPlastic
		shadow.Color = rainbow and Color3.fromRGB(160, 90, 220) or Color3.fromRGB(70, 60, 40)
		shadow.Size = Vector3.new(0.1, 5, 5)
		shadow.Transparency = 0.8
		shadow.CFrame = CFrame.new(at.X, Lobby.GRASS_TOP + 0.12, at.Z) * CFrame.Angles(0, 0, math.rad(90))
		shadow.Parent = m
		m.Parent = workspace
		return { model = m, at = at, born = os.clock(), rainbow = rainbow, shadow = shadow }
	end
	local function placeNote(n, now)
		local age = now - n.born
		local y = math.max(n.at.Y + 2.5, n.at.Y + 26 - age * 22)
		local cf = CFrame.new(n.at.X, y + math.sin(now * 3) * 0.2, n.at.Z) * CFrame.Angles(0, now * 2, 0)
		for i, part in ipairs(n.model:GetChildren()) do
			if part ~= n.shadow then
				part.CFrame = cf * CFrame.new(part:GetAttribute("Offset"))
				if n.rainbow then
					part.Color = RAINBOW[(math.floor(now * 6) + i) % #RAINBOW + 1]
				end
			end
		end
		n.shadow.Transparency = math.clamp(0.85 - age * 0.45, 0.35, 0.85)
	end
	function notes.start()
		notes.list, notes.count = {}, 0
		show("♪ LLUVIA DE NOTAS", "¡Prepárate!")
		countdown("notes", function()
			notes.t0 = os.clock()
			notes.nextAt = os.clock()
			notes.running = true
		end)
		notes.running = false
	end
	function notes.finish()
		for _, n in ipairs(notes.list or {}) do
			n.model:Destroy()
		end
		notes.list = {}
		notes.running = false
		self.current = nil
		hide()
		screen("NotesScreen", string.format("NOTAS: %d", notes.count or 0))
		claim("notes", notes.count or 0, "LLUVIA DE NOTAS")
	end
	function notes.step(pos)
		local g = Lobby.GAME_SIZE.notes
		local now = os.clock()
		local center = Lobby.minigameAt("notes")
		if (flat(pos) - flat(center)).Magnitude > g.leave then
			notes.finish()
			return
		end
		if not notes.running then
			return
		end
		if now - notes.t0 > 30 then
			notes.finish()
			return
		end
		show("♪ LLUVIA DE NOTAS", string.format("Notas: %d   ·   ⏱ %d s", notes.count, math.ceil(30 - (now - notes.t0))))
		screen("NotesScreen", string.format("♪ %d", notes.count))
		if now >= notes.nextAt then
			notes.nextAt = now + 0.5
			-- Cerca de ti mas a menudo, para que siempre haya alguna a mano.
			local base = math.random() < 0.5 and flat(pos) + Vector3.new(0, center.Y, 0) or center
			local a, r = math.random() * math.pi * 2, math.sqrt(math.random()) * (base == center and g.rain or 14)
			local at = base + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
			if (flat(at) - flat(center)).Magnitude > g.rain then
				at = center + (flat(at) - flat(center)).Unit * g.rain
			end
			table.insert(notes.list, makeNote(Vector3.new(at.X, center.Y, at.Z), math.random() < 0.1))
		end
		for i = #notes.list, 1, -1 do
			local n = notes.list[i]
			placeNote(n, now)
			local d = flat(pos) - flat(n.at)
			local landed = now - n.born > 0.75
			if landed and d.Magnitude < 3.6 then
				notes.count += n.rainbow and 3 or 1
				ping(n.rainbow and 2 or (1.2 + (notes.count % 5) * 0.1))
				n.model:Destroy()
				table.remove(notes.list, i)
			elseif now - n.born > 5 then
				n.model:Destroy()
				table.remove(notes.list, i)
			end
		end
	end

	----------------------------------------------------------------
	-- La tarjeta "Como se juega" (a la derecha, no tapa el juego).

	local card = Instance.new("Frame")
	card.Name = "MinigameCard"
	card.AnchorPoint = Vector2.new(1, 0.5)
	card.Position = UDim2.new(1, -18, 0.5, 0)
	card.Size = UDim2.new(0, 360, 0, 250)
	card.BackgroundColor3 = Color3.new(1, 1, 1)
	card.Visible = false
	card.Parent = ctx.gui
	UI.corner(card, 24)
	local cardStroke = UI.stroke(card, UI.pastel.lilac.lip, 3, 0)
	UI.fit(card, 1280, 720, 0.6, 1)
	local cardTitle = Instance.new("TextLabel")
	cardTitle.BackgroundTransparency = 1
	cardTitle.Font = UI.font.display
	cardTitle.TextSize = 24
	cardTitle.Position = UDim2.new(0, 18, 0, 12)
	cardTitle.Size = UDim2.new(1, -36, 0, 30)
	cardTitle.TextXAlignment = Enum.TextXAlignment.Left
	cardTitle.Parent = card
	local cardHow = Instance.new("TextLabel")
	cardHow.BackgroundTransparency = 1
	cardHow.Font = UI.font.bold
	cardHow.TextSize = 15
	cardHow.TextWrapped = true
	cardHow.TextXAlignment = Enum.TextXAlignment.Left
	cardHow.TextYAlignment = Enum.TextYAlignment.Top
	cardHow.Position = UDim2.new(0, 18, 0, 48)
	cardHow.Size = UDim2.new(1, -36, 0, 98)
	cardHow.Parent = card
	local cardPrize = Instance.new("TextLabel")
	cardPrize.BackgroundTransparency = 1
	cardPrize.Font = UI.font.bold
	cardPrize.TextSize = 14
	cardPrize.TextXAlignment = Enum.TextXAlignment.Left
	cardPrize.Position = UDim2.new(0, 18, 0, 148)
	cardPrize.Size = UDim2.new(1, -36, 0, 20)
	cardPrize.Parent = card
	local go = UI.tile(card, { name = "Go", icon = "▶", text = "¡Empezar!", tint = "mint", layout = "row", width = UDim2.new(0, 200, 0, 58), radius = 22, textSize = 22, iconSize = 20 })
	go.AnchorPoint = Vector2.new(0, 1)
	go.Position = UDim2.new(0, 18, 1, -14)
	local nope = UI.tile(card, { name = "No", icon = "✕", tint = "cloud", width = UDim2.new(0, 58, 0, 58), radius = 22, iconSize = 20, shine = false })
	nope.AnchorPoint = Vector2.new(1, 1)
	nope.Position = UDim2.new(1, -18, 1, -14)

	games = { simon = simon, tiles = tiles, maze = maze, notes = notes }

	local begin
	local function closeCard()
		card.Visible = false
		self.offer = nil
		if self.v4card then
			self.v4card = false
			pcall(MJ.cerrar)
		end
	end
	-- La tarjeta v4: el título y la nota de abajo, con lo nuestro.
	local function openCardV4(id, data)
		if not (MJ and MJP and V4GAME[id] and id ~= "maze") then
			return false
		end
		local ok, h = pcall(MJ.comoJugar, v4layer(), V4GAME[id], {}, {
			empezar = function()
				self.v4card = false
				begin()
			end,
			cerrar = function()
				self.v4card = false
				closeCard()
			end,
		})
		if not ok or not h then
			return false
		end
		pcall(function()
			-- el título nuestro es más largo que "Simón": más ancho permitido
			local o = h.mapa.Titulo
			local BT = require(Modules.KitV4.BitmapText)
			if o then
				BT.cambiar(o, data.title, { alto = 62, estilo = "oro", alin = "centro", maxAncho = 560, pos = o.Position })
			end
			for _, o in ipairs(h.marco:GetDescendants()) do
				if o:IsA("TextLabel") and (o.Text:find("^Cada pad") or o.Text:find("^Encendida")) then
					o.Text = data.prize
				end
			end
		end)
		self.v4card = true
		return true
	end
	local function openCard(id)
		local data = LobbyMinigames.INFO[id]
		if not data then
			return
		end
		self.offer = id
		if openCardV4(id, data) then
			return
		end
		local t = UI.pastel[data.tint]
		cardTitle.Text = data.icon .. "  " .. data.title
		-- (12/11/2026) la tarjeta es blanca: letra oscura (lip), no la crema
		cardTitle.TextColor3 = t.lip
		cardHow.Text = data.how
		cardHow.TextColor3 = t.lip
		cardPrize.Text = "🎁 " .. data.prize
		cardPrize.TextColor3 = t.lip:Lerp(Color3.new(1, 1, 1), 0.2)
		cardStroke.Color = t.lip
		card.Visible = true
		UI.pop(card, 0.85)
	end
	begin = function()
		local id = self.offer
		closeCard()
		if id and self.current == nil and games[id] then
			games[id].start()
		end
	end
	go.MouseButton1Click:Connect(begin)
	nope.MouseButton1Click:Connect(closeCard)
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed or not card.Visible then
			return
		end
		if input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.ButtonA then
			begin()
		elseif input.KeyCode == Enum.KeyCode.ButtonB then
			closeCard()
		end
	end)

	function self.handle(trigger)
		local kind = trigger.kind
		if kind == "mazeStart" then
			if self.current == nil then
				maze.start()
			elseif self.current == "maze" then
				-- Volver a cruzar la entrada reinicia el reloj.
				maze.start()
			end
			return true
		elseif kind == "maze" then
			if self.current == "maze" then
				maze.goal()
			elseif self.current == nil then
				ctx.toast("🌿 Entra por la entrada del laberinto para que cuente el tiempo.")
			end
			return true
		elseif games[kind] then
			if self.current == nil and self.offer ~= kind then
				openCard(kind)
			end
			return true
		end
		return false
	end

	function self.step(rootPosition)
		-- La tarjeta se cierra sola si te alejas del circulo.
		if self.offer then
			local leave = (Lobby.GAME_SIZE[self.offer] or {}).leave or 30
			if (flat(rootPosition) - flat(Lobby.minigameAt(self.offer))).Magnitude > leave + 10 then
				closeCard()
			end
		end
		if self.current and games[self.current] then
			games[self.current].step(rootPosition)
		end
	end

	-- Al salir de la plaza (a un nivel), o con la X, se deja lo que se este jugando.
	function self.stop()
		closeCard()
		big.Visible = false
		self.quiet = true
		if MJ then
			pcall(MJ.cerrar)
		end
		if self.current == "simon" then
			simon.finish()
		elseif self.current == "tiles" then
			tiles.finish()
		elseif self.current == "notes" then
			notes.finish()
		elseif self.current == "maze" then
			self.current = nil
			maze.lockCamera(false)
			hide()
		end
		self.quiet = false
	end
	quit.MouseButton1Click:Connect(self.stop)

	return self
end

return LobbyMinigames
