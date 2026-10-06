--[[
	LOS MINIJUEGOS DEL PARQUE, del lado del cliente (06/10/2026). Los
	construye Lobby (Lobby.MINIGAMES) y los premios los decide el servidor
	(ClaimMinigame, Minigames.claimGame). Aqui: el juego, las luces, los
	sonidos y un marcador arriba al centro.

	  ECO DEL RITMO (simon): pisa el circulo de salida. Las cuatro baldosas
	    se encienden en una serie, cada una con su nota; repitela pisandolas
	    en el mismo orden. Cada ronda, una mas. Fallar acaba la partida.
	  BALDOSAS LOCAS (tiles): 20 rondas; se enciende una baldosa y hay que
	    pisarla antes de que se apague, cada vez mas rapido.
	  LABERINTO (maze): al entrar empieza el reloj; llega al cofre del
	    centro.
	  LLUVIA DE NOTAS (notes): 30 segundos; caen notas doradas en la
	    pradera, atrapa todas las que puedas.
	Alejarse del juego lo deja (y cobra lo que llevaras).
]]

local Players = game:GetService("Players")

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))
local Minigames = require(Modules:WaitForChild("Minigames"))
local UI = require(script.Parent:WaitForChild("UI"))

local LobbyMinigames = {}

local PAD_COLORS = { Color3.fromRGB(255, 184, 208), Color3.fromRGB(158, 232, 196), Color3.fromRGB(160, 212, 255), Color3.fromRGB(255, 228, 140) }
local PAD_LIT = { Color3.fromRGB(255, 90, 160), Color3.fromRGB(60, 220, 140), Color3.fromRGB(70, 160, 255), Color3.fromRGB(255, 200, 40) }
local PAD_PITCH = { 1, 1.26, 1.5, 1.78 }

local function flat(v)
	return Vector3.new(v.X, 0, v.Z)
end

function LobbyMinigames.start(ctx)
	local player = Players.LocalPlayer
	local remotes = Modules:WaitForChild("Remotes")
	local claimRemote = remotes:WaitForChild("ClaimMinigame", 10)
	local self = { current = nil }

	-- El marcador: una pastilla arriba al centro.
	local hud = Instance.new("Frame")
	hud.Name = "MinigameHud"
	hud.AnchorPoint = Vector2.new(0.5, 0)
	hud.Position = UDim2.new(0.5, 0, 0, 52)
	hud.Size = UDim2.new(0, 360, 0, 62)
	hud.BackgroundColor3 = Color3.new(1, 1, 1)
	hud.Visible = false
	hud.Parent = ctx.gui
	UI.corner(hud, 24)
	UI.stroke(hud, UI.pastel.lilac.lip, 3, 0)
	UI.fit(hud, 1280, 720, 0.65, 1)
	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Font = UI.font.display
	title.TextSize = 20
	title.TextColor3 = UI.pastel.lilac.ink
	title.Position = UDim2.new(0, 0, 0, 6)
	title.Size = UDim2.new(1, 0, 0, 24)
	title.Parent = hud
	local info = Instance.new("TextLabel")
	info.BackgroundTransparency = 1
	info.Font = UI.font.bold
	info.TextSize = 15
	info.TextColor3 = UI.pastel.lilac.ink
	info.Position = UDim2.new(0, 0, 0, 32)
	info.Size = UDim2.new(1, 0, 0, 22)
	info.Parent = hud
	local function show(t, i)
		hud.Visible = true
		title.Text = t
		info.Text = i or ""
	end
	local function hide()
		hud.Visible = false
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

	local function rootPos()
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		return root and root.Position
	end

	-- Cobrar al servidor y celebrar.
	local function claim(id, score, label)
		if not claimRemote then
			return
		end
		task.spawn(function()
			local ok, result = pcall(function()
				return claimRemote:InvokeServer(id, score)
			end)
			if not ok or typeof(result) ~= "table" then
				return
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
		self.current = "simon"
		simon.next()
	end
	function simon.next()
		simon.round += 1
		table.insert(simon.seq, math.random(1, 4))
		simon.pos = 1
		simon.phase = "show"
		show("🎵 ECO DEL RITMO", string.format("Ronda %d · ¡mira y escucha!", simon.round))
		task.spawn(function()
			task.wait(0.8)
			for _, i in ipairs(simon.seq) do
				if self.current ~= "simon" then
					return
				end
				flashPad(i, 0.42)
				task.wait(math.max(0.32, 0.62 - simon.round * 0.02))
			end
			if self.current == "simon" then
				simon.phase = "input"
				show("🎵 ECO DEL RITMO", string.format("Ronda %d · ¡tu turno! (%d pasos)", simon.round, #simon.seq))
			end
		end)
	end
	function simon.finish()
		local score = math.max(0, simon.round - 1)
		self.current = nil
		hide()
		for i = 1, 4 do
			lightPad(i, false)
		end
		claim("simon", score, "ECO DEL RITMO")
	end
	function simon.step(pos)
		if (flat(pos) - flat(Lobby.minigameAt("simon"))).Magnitude > 22 then
			simon.finish()
			return
		end
		if simon.phase ~= "input" then
			return
		end
		local on = nil
		for i, c in ipairs(simon.pads) do
			local d = flat(pos) - flat(c)
			if math.abs(d.X) < 3.6 and math.abs(d.Z) < 3.6 then
				on = i
			end
		end
		if on ~= simon.onPad then
			simon.onPad = on
			if on then
				if on == simon.seq[simon.pos] then
					flashPad(on, 0.3)
					simon.pos += 1
					if simon.pos > #simon.seq then
						simon.phase = "wait"
						show("🎵 ECO DEL RITMO", string.format("¡Bien! Ronda %d superada", simon.round))
						task.delay(0.9, function()
							if self.current == "simon" then
								simon.next()
							end
						end)
					end
				else
					ping(0.5)
					show("🎵 ECO DEL RITMO", "¡Ups! Esa no era")
					simon.phase = "over"
					task.delay(1, simon.finish)
				end
			end
		end
	end

	----------------------------------------------------------------
	-- BALDOSAS LOCAS

	local tiles = {}
	local function lightTile(i, on)
		local tile = partNamed("Tile" .. i)
		if tile then
			tile.Color = on and Color3.fromRGB(255, 200, 40) or Color3.fromRGB(252, 252, 255)
			tile.Material = on and Enum.Material.Neon or Enum.Material.SmoothPlastic
		end
	end
	function tiles.start()
		tiles.pads = Lobby.tilePads()
		tiles.round, tiles.hits, tiles.lit = 0, 0, nil
		self.current = "tiles"
		tiles.next()
	end
	function tiles.next()
		if tiles.lit then
			lightTile(tiles.lit, false)
		end
		tiles.round += 1
		if tiles.round > 20 then
			tiles.finish()
			return
		end
		local pick
		repeat
			pick = math.random(1, 16)
		until pick ~= tiles.lit
		tiles.lit = pick
		tiles.until_ = os.clock() + math.max(0.75, 1.9 - tiles.round * 0.06)
		lightTile(pick, true)
		show("⚡ BALDOSAS LOCAS", string.format("Ronda %d/20 · aciertos %d", tiles.round, tiles.hits))
	end
	function tiles.finish()
		if tiles.lit then
			lightTile(tiles.lit, false)
		end
		self.current = nil
		hide()
		claim("tiles", tiles.hits, "BALDOSAS LOCAS")
	end
	function tiles.step(pos)
		if (flat(pos) - flat(Lobby.minigameAt("tiles"))).Magnitude > 22 then
			tiles.finish()
			return
		end
		if not tiles.lit then
			return
		end
		local c = tiles.pads[tiles.lit]
		local d = flat(pos) - flat(c)
		if math.abs(d.X) < 2.1 and math.abs(d.Z) < 2.1 then
			tiles.hits += 1
			ping(1.5)
			lightTile(tiles.lit, false)
			tiles.lit = nil
			task.delay(0.25, function()
				if self.current == "tiles" then
					tiles.next()
				end
			end)
		elseif os.clock() > tiles.until_ then
			ping(0.6)
			lightTile(tiles.lit, false)
			tiles.lit = nil
			task.delay(0.25, function()
				if self.current == "tiles" then
					tiles.next()
				end
			end)
		end
	end

	----------------------------------------------------------------
	-- EL LABERINTO

	local maze = {}
	local function clockOf(s)
		return string.format("%d:%04.1f", s // 60, s % 60)
	end
	function maze.start()
		maze.t0 = os.clock()
		self.current = "maze"
		show("🌿 LABERINTO", "¡Llega al cofre del centro!")
	end
	function maze.step(pos)
		if (flat(pos) - flat(Lobby.minigameAt("maze"))).Magnitude > 45 then
			self.current = nil
			hide()
			return
		end
		info.Text = "⏱ " .. clockOf(os.clock() - maze.t0)
	end
	function maze.goal()
		local time = maze.t0 and (os.clock() - maze.t0) or nil
		self.current = nil
		hide()
		claim("maze", 1, "LABERINTO" .. (time and (" · " .. clockOf(time)) or ""))
	end

	----------------------------------------------------------------
	-- LLUVIA DE NOTAS

	local notes = {}
	local function makeNote(at)
		local m = Instance.new("Model")
		m.Name = "FallingNote"
		local gold = Color3.fromRGB(255, 206, 84)
		local function p(size, offset, shape)
			local part = Instance.new("Part")
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = false
			part.Material = Enum.Material.Neon
			part.Color = gold
			part.Size = size
			if shape then
				part.Shape = shape
			end
			part:SetAttribute("Offset", offset)
			part.Parent = m
			return part
		end
		p(Vector3.new(1.1, 1.1, 1.1), Vector3.new(-0.35, -0.6, 0), Enum.PartType.Ball)
		p(Vector3.new(0.22, 1.8, 0.22), Vector3.new(0.15, 0.3, 0))
		p(Vector3.new(0.8, 0.25, 0.22), Vector3.new(0.5, 1.05, 0))
		m.Parent = workspace
		return { model = m, at = at, born = os.clock() }
	end
	local function placeNote(n, now)
		local age = now - n.born
		local y = math.max(n.at.Y + 2.5, n.at.Y + 22 - age * 30)
		local cf = CFrame.new(n.at.X, y + math.sin(now * 3) * 0.2, n.at.Z) * CFrame.Angles(0, now * 2, 0)
		for _, part in ipairs(n.model:GetChildren()) do
			part.CFrame = cf * CFrame.new(part:GetAttribute("Offset"))
		end
	end
	function notes.start()
		notes.list, notes.count = {}, 0
		notes.t0 = os.clock()
		notes.nextAt = os.clock()
		self.current = "notes"
	end
	function notes.finish()
		for _, n in ipairs(notes.list) do
			n.model:Destroy()
		end
		notes.list = {}
		self.current = nil
		hide()
		claim("notes", notes.count, "LLUVIA DE NOTAS")
	end
	function notes.step(pos)
		local now = os.clock()
		local center = Lobby.minigameAt("notes")
		if (flat(pos) - flat(center)).Magnitude > 32 or now - notes.t0 > 30 then
			notes.finish()
			return
		end
		show("♪ LLUVIA DE NOTAS", string.format("Notas: %d   ·   ⏱ %d s", notes.count, math.ceil(30 - (now - notes.t0))))
		if now >= notes.nextAt then
			notes.nextAt = now + 0.55
			local a, r = math.random() * math.pi * 2, math.sqrt(math.random()) * 19
			table.insert(notes.list, makeNote(center + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)))
		end
		for i = #notes.list, 1, -1 do
			local n = notes.list[i]
			placeNote(n, now)
			local d = flat(pos) - flat(n.at)
			local landed = now - n.born > 0.6
			if landed and d.Magnitude < 3.4 then
				notes.count += 1
				ping(1.2 + (notes.count % 5) * 0.1)
				n.model:Destroy()
				table.remove(notes.list, i)
			elseif now - n.born > 4.5 then
				n.model:Destroy()
				table.remove(notes.list, i)
			end
		end
	end

	----------------------------------------------------------------

	local games = { simon = simon, tiles = tiles, maze = maze, notes = notes }

	function self.handle(trigger)
		local kind = trigger.kind
		if kind == "mazeStart" then
			if self.current == nil or self.current == "maze" then
				maze.start()
			end
			return true
		elseif kind == "maze" then
			if self.current == "maze" or self.current == nil then
				maze.goal()
			end
			return true
		elseif games[kind] then
			if self.current == nil then
				games[kind].start()
			end
			return true
		end
		return false
	end

	function self.step(rootPosition)
		if self.current and games[self.current] then
			games[self.current].step(rootPosition)
		end
	end

	-- Al salir de la plaza (a un nivel), se deja lo que se este jugando.
	function self.stop()
		if self.current == "simon" then
			simon.finish()
		elseif self.current == "tiles" then
			tiles.finish()
		elseif self.current == "notes" then
			notes.finish()
		elseif self.current == "maze" then
			self.current = nil
			hide()
		end
	end

	return self
end

return LobbyMinigames
