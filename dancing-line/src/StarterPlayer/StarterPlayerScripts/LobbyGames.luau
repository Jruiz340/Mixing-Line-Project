--[[
	LOS MINIJUEGOS DE LA PLAZA, del lado del cliente (05/10/2026).

	LineClient le pasa cada disparador que se pisa (handle) y cada frame en
	la plaza (step). Aqui viven:
	  - LA TORRE DEL RITMO: al pisar la salida empieza un cronometro arriba
	    al centro; al llegar a la meta se le pide el premio al servidor
	    (ClaimParkour) y se celebra con una tarjeta, confeti y fanfarria;
	    la nube "Bajar" te deja otra vez en la salida.
	  - la tarjeta de premio (LobbyGames.celebrate), que usan todos.
	Lo que se gana lo decide el servidor (Minigames); aqui solo se muestra.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))
local Minigames = require(Modules:WaitForChild("Minigames"))
local UI = require(script.Parent:WaitForChild("UI"))

local LobbyGames = {}

local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")

--[[
	LA PESCA, del lado del cliente. Al pisar la alfombrilla de la punta del
	muelle aparece el panel de pesca abajo. "Lanzar": tu personaje mira al
	agua, saca una caña (solo la ves tu), el corcho vuela en arco hasta el
	agua y se queda meciendose. Cuando pica (lo decide el servidor) se hunde,
	salpica, y aparece la barra: una aguja va y viene y hay que tocar
	"¡TIRA!" (o Espacio / E / el boton A) con la aguja en la zona verde.
	Lo que sale lo decide el servidor (FishReel) y se celebra con la
	tarjeta de premio. Alejarse del muelle lo recoge todo.
]]
local function startFishing(ctx, games)
	local player = Players.LocalPlayer
	local remotes = Modules:WaitForChild("Remotes")
	local fishCast = remotes:WaitForChild("FishCast", 10)
	local fishReel = remotes:WaitForChild("FishReel", 10)
	local sounds = ctx.sounds or {}
	local spot = Lobby.fishSpot()
	local water = Lobby.fishWater()
	local fishing = { state = "off" }

	-- El panel: a la DERECHA, a media altura (07/10/2026: en el centro
	-- tapaba el lago y el corcho; el dueño lo queria a un lado).
	local panel = Instance.new("Frame")
	panel.Name = "FishingPanel"
	panel.AnchorPoint = Vector2.new(1, 0.5)
	panel.Position = UDim2.new(1, -18, 0.46, 0)
	panel.Size = UDim2.new(0, 330, 0, 176)
	panel.BackgroundColor3 = Color3.new(1, 1, 1)
	panel.Visible = false
	panel.Parent = ctx.gui
	UI.corner(panel, 26)
	UI.stroke(panel, UI.pastel.sky.lip, 3, 0)
	do
		local g = Instance.new("UIGradient")
		g.Rotation = 90
		g.Color = ColorSequence.new(Color3.new(1, 1, 1), UI.pastel.sky.top)
		g.Parent = panel
	end
	UI.fit(panel, 1280, 720, 0.6, 1)
	local function label(text, size, y, color)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Font = UI.font.display
		l.Text = text
		l.TextSize = size
		l.TextColor3 = color or UI.pastel.sky.lip -- (12/11/2026) sobre blanco: oscura
		l.Position = UDim2.new(0, 0, 0, y)
		l.Size = UDim2.new(1, 0, 0, size + 6)
		l.Parent = panel
		return l
	end
	label("🎣 Pesca en el lago", 22, 10)
	local status = label("", 15, 40, UI.pastel.sky.lip:Lerp(Color3.new(1, 1, 1), 0.2))
	status.Font = UI.font.bold

	-- La barra de tirar: zona verde y aguja.
	local bar = Instance.new("Frame")
	bar.Name = "Bar"
	bar.AnchorPoint = Vector2.new(0.5, 0)
	bar.Position = UDim2.new(0.5, 0, 0, 66)
	bar.Size = UDim2.new(1, -48, 0, 22)
	bar.BackgroundColor3 = Color3.fromRGB(226, 232, 246)
	bar.Visible = false
	bar.Parent = panel
	UI.corner(bar, 11)
	local zone = Instance.new("Frame")
	zone.Name = "Zone"
	zone.BackgroundColor3 = UI.pastel.mint.fill
	zone.Size = UDim2.new(0.22, 0, 1, 0)
	zone.Parent = bar
	UI.corner(zone, 11)
	UI.stroke(zone, UI.pastel.mint.lip, 2, 0)
	local needle = Instance.new("Frame")
	needle.Name = "Needle"
	needle.AnchorPoint = Vector2.new(0.5, 0.5)
	needle.BackgroundColor3 = UI.pastel.coral.lip
	needle.Size = UDim2.new(0, 8, 1, 10)
	needle.Position = UDim2.new(0, 0, 0.5, 0)
	needle.Parent = bar
	UI.corner(needle, 4)

	local button = UI.tile(panel, {
		name = "Cast", icon = "🎣", text = "Lanzar", tint = "sky", layout = "row",
		width = UDim2.new(0, 200, 0, 58), radius = 22, textSize = 22, iconSize = 22,
	})
	button.AnchorPoint = Vector2.new(0.5, 1)
	button.Position = UDim2.new(0.5, 0, 1, -12)

	-- Lo de 3D: la cana, el corcho y el hilo.
	local gear = {}
	local function clearGear()
		for _, thing in pairs(gear) do
			if typeof(thing) == "Instance" then
				thing:Destroy()
			end
		end
		gear = {}
	end
	local function makeRod(character)
		local hand = character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
		if not hand then
			return nil
		end
		local rod = Instance.new("Model")
		rod.Name = "FishingRod"
		local function rodPart(size, offset, color, material)
			local p = Instance.new("Part")
			p.Size = size
			p.Color = color
			p.Material = material or Enum.Material.SmoothPlastic
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			p.Massless = true
			p.CastShadow = false
			p.CFrame = hand.CFrame * offset
			p.Parent = rod
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = hand
			weld.Part1 = p
			weld.Parent = p
			return p
		end
		-- El mango en la mano y la vara inclinada hacia delante y arriba.
		local grip = CFrame.new(0, -hand.Size.Y / 2, 0) * CFrame.Angles(math.rad(-50), 0, 0)
		rodPart(Vector3.new(0.35, 1.4, 0.35), grip, Color3.fromRGB(70, 60, 90))
		local stick = rodPart(Vector3.new(0.16, 6, 0.16), grip * CFrame.new(0, 3.6, 0), Color3.fromRGB(255, 184, 208))
		rodPart(Vector3.new(0.5, 0.5, 0.5), grip * CFrame.new(0.3, 0.3, 0), Color3.fromRGB(255, 228, 140), Enum.Material.Foil).Shape = Enum.PartType.Ball
		local tip = Instance.new("Attachment")
		tip.Name = "Tip"
		tip.Position = Vector3.new(0, 3, 0)
		tip.Parent = stick
		rod.Parent = character
		return rod, tip
	end
	local function makeBobber(at)
		local bobber = Instance.new("Part")
		bobber.Name = "Bobber"
		bobber.Shape = Enum.PartType.Ball
		bobber.Size = Vector3.new(0.7, 0.7, 0.7)
		bobber.Color = Color3.fromRGB(255, 96, 110)
		bobber.Anchored = true
		bobber.CanCollide = false
		bobber.CanQuery = false
		bobber.CanTouch = false
		bobber.CFrame = CFrame.new(at)
		bobber.Parent = workspace
		local cap = Instance.new("Part")
		cap.Shape = Enum.PartType.Ball
		cap.Size = Vector3.new(0.5, 0.5, 0.5)
		cap.Color = Color3.new(1, 1, 1)
		cap.Anchored = true
		cap.CanCollide = false
		cap.CanQuery = false
		cap.CanTouch = false
		cap.Parent = bobber
		local a = Instance.new("Attachment")
		a.Name = "Line"
		a.Position = Vector3.new(0, 0.3, 0)
		a.Parent = bobber
		return bobber, cap, a
	end
	local function splash(at, count)
		local holder = Instance.new("Part")
		holder.Anchored = true
		holder.CanCollide = false
		holder.CanQuery = false
		holder.CanTouch = false
		holder.Transparency = 1
		holder.Size = Vector3.new(0.2, 0.2, 0.2)
		holder.CFrame = CFrame.new(at)
		holder.Parent = workspace
		local p = Instance.new("ParticleEmitter")
		p.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		p.Color = ColorSequence.new(Color3.fromRGB(200, 240, 255))
		p.Size = NumberSequence.new(0.5, 0)
		p.Lifetime = NumberRange.new(0.4, 0.8)
		p.Speed = NumberRange.new(6, 10)
		p.SpreadAngle = Vector2.new(40, 40)
		p.Acceleration = Vector3.new(0, -30, 0)
		p.EmissionDirection = Enum.NormalId.Top
		p.Rate = 0
		p.Parent = holder
		p:Emit(count or 18)
		Debris:AddItem(holder, 1.5)
		if sounds.splash then
			sounds.splash:Play()
		end
	end

	local function humanoidOf()
		local character = player.Character
		return character, character and character:FindFirstChildOfClass("Humanoid"), character and character:FindFirstChild("HumanoidRootPart")
	end

	--[[
		(16/11/2026) LA PESCA v4 (MinijuegosV4.hud "Pesca", diseño de Grok):
		la barra de arriba con los peces de esta sesión, el tiempo que queda
		para tirar mientras pica, el estado, la aguja y la zona dorada DE
		VERDAD y el sello "¡PICÓ!". El botón grande tira (aquí se toca, no se
		mantiene) y Salir recoge. Sin "captura %": este juego no la tiene.
		El panel de antes queda escondido (su lógica sigue). Si KitV4 falla,
		el panel de antes.
	]]
	local v4 = { peces = 0 }
	local MJ = nil
	pcall(function()
		MJ = require(Modules:WaitForChild("KitV4"):WaitForChild("MinijuegosV4"))
	end)
	local ESTADO = { ready = "Anzuelo listo", casting = "Lanzando…", waiting = "Esperando…", bite = "¡Picó!", reeling = "Recogiendo…" }
	local stop
	function v4.state(texto)
		local h = v4.h
		if not h then
			return
		end
		pcall(function()
			h.texto("Estado", ESTADO[fishing.state] or "")
			if v4.lbl then
				v4.lbl.Text = ({ ready = "Toca para lanzar", casting = "Lanzando…", waiting = "Espera a que pique", bite = "¡Toca para tirar!", reeling = "Recogiendo…" })[fishing.state] or ""
			end
			if texto then
				h.texto("Pista", texto)
			end
			local biting = fishing.state == "bite"
			for _, id in ipairs({ "PanelTension", "Tension", "Tension_Zona", "Tension_Aguja" }) do
				h.visible(id, biting)
			end
			if not biting then
				h.texto("Valor_Tiempo", "—")
			end
		end)
	end
	function v4.open()
		if not MJ or v4.h then
			return
		end
		local ok, h = pcall(MJ.hud, LobbyGames.v4Layer(), "Pesca", {
			salir = function()
				stop()
			end,
			recoger = function(down)
				if down and fishing.press then
					fishing.press()
				end
			end,
		})
		if not ok or not h then
			return
		end
		v4.h = h
		pcall(function()
			h.visible("Captura", false)
			h.visible("Captura_Valor", false)
			h.texto("Valor_Peces", tostring(v4.peces))
		end)
		pcall(function()
			for _, o in ipairs(LobbyGames.v4Layer():GetDescendants()) do
				if o:IsA("TextLabel") and o.Text == "Mantén para recoger" then
					v4.lbl = o
				end
			end
		end)
		panel.Visible = false
	end
	function v4.close()
		if v4.h then
			pcall(v4.h.cerrar)
			v4.h = nil
		end
	end

	local function setStatus(text)
		status.Text = text
		v4.state(text)
	end

	stop = function()
		v4.close()
		fishing.state = "off"
		fishing.token = nil
		clearGear()
		bar.Visible = false
		panel.Visible = false
		local _, humanoid = humanoidOf()
		if humanoid and fishing.walk then
			humanoid.WalkSpeed = fishing.walk
		end
		fishing.walk = nil
	end

	local function ready()
		fishing.state = "ready"
		fishing.token = nil
		bar.Visible = false
		-- Entre lance y lance se puede caminar (y alejarse para dejarlo).
		local _, humanoid = humanoidOf()
		if humanoid and fishing.walk then
			humanoid.WalkSpeed = fishing.walk
		end
		fishing.walk = nil
		UI.retint(button, "sky")
		UI.setTileText(button, "Lanzar", "🎣")
		local luck = (player:GetAttribute("BoostLuck") or 0) - workspace:GetServerTimeNow()
		setStatus(luck > 0 and "🍀 Suerte x3 activa · ¡lanza!" or "Toca Lanzar y espera a que pique")
	end

	function fishing.open()
		if fishing.state ~= "off" then
			return
		end
		panel.Visible = true
		UI.pop(panel, 0.6)
		ready()
		v4.open()
		v4.state(status.Text)
	end

	local function cast()
		local character, humanoid, root = humanoidOf()
		if not root or not fishCast then
			return
		end
		fishing.state = "casting"
		setStatus("Lanzando…")
		-- Mirar al agua, quieto.
		root.CFrame = CFrame.lookAt(root.Position, Vector3.new(water.X, root.Position.Y, water.Z))
		if humanoid and not fishing.walk then
			fishing.walk = humanoid.WalkSpeed
			humanoid.WalkSpeed = 0
		end
		clearGear()
		local rod, tip = makeRod(character)
		gear.rod = rod
		local ok, result = pcall(function()
			return fishCast:InvokeServer()
		end)
		if not ok or typeof(result) ~= "table" or not result.ok or fishing.state ~= "casting" then
			ready()
			clearGear()
			return
		end
		fishing.token = result.token
		local from = tip and tip.WorldPosition or (root.Position + Vector3.new(0, 3, 0))
		local bobber, cap, lineEnd = makeBobber(from)
		gear.bobber = bobber
		if tip then
			local beam = Instance.new("Beam")
			beam.Attachment0 = tip
			beam.Attachment1 = lineEnd
			beam.Width0, beam.Width1 = 0.06, 0.06
			beam.Color = ColorSequence.new(Color3.new(1, 1, 1))
			beam.FaceCamera = true
			beam.CurveSize0 = -1
			beam.Parent = bobber
		end
		-- El vuelo en arco hasta el agua.
		local t0 = os.clock()
		while os.clock() - t0 < 0.6 and bobber.Parent do
			local k = (os.clock() - t0) / 0.6
			local p = from:Lerp(water, k) + Vector3.new(0, math.sin(k * math.pi) * 6, 0)
			bobber.CFrame = CFrame.new(p)
			cap.CFrame = bobber.CFrame * CFrame.new(0, 0.3, 0)
			RunService.RenderStepped:Wait()
		end
		if fishing.state ~= "casting" then
			return
		end
		splash(water, 10)
		fishing.state = "waiting"
		setStatus("Esperando que pique…")
		UI.setTileText(button, "Esperando", "⏳")
		UI.retint(button, "cloud")
		local biteAt = os.clock() + result.bite
		-- Se mece mientras espera; al picar se hunde y salpica.
		while fishing.state == "waiting" and os.clock() < biteAt and bobber.Parent do
			local y = math.sin(os.clock() * 3) * 0.12
			bobber.CFrame = CFrame.new(water + Vector3.new(0, y, 0))
			cap.CFrame = bobber.CFrame * CFrame.new(0, 0.3, 0)
			RunService.RenderStepped:Wait()
		end
		if fishing.state ~= "waiting" then
			return
		end
		fishing.state = "bite"
		splash(water, 24)
		setStatus(v4.h and "¡PICA! Tira con la aguja en lo dorado" or "¡PICA! Toca con la aguja en lo verde")
		if v4.h then
			pcall(v4.h.pica, true)
		end
		UI.setTileText(button, "¡TIRA!", "⚡")
		UI.retint(button, "coral")
		UI.pop(button, 1.25)
		bar.Visible = true
		-- La zona verde: ancha (era muy dificil), y mas con suerte.
		local luck = (player:GetAttribute("BoostLuck") or 0) - workspace:GetServerTimeNow() > 0
		local width = luck and 0.5 or 0.38
		fishing.tries = 3
		local start = math.random() * (0.9 - width) + 0.05
		zone.Size = UDim2.new(width, 0, 1, 0)
		zone.Position = UDim2.new(start, 0, 0, 0)
		fishing.zone = { start, start + width }
		fishing.biteStart = os.clock()
		while fishing.state == "bite" and bobber.Parent do
			local elapsed = os.clock() - fishing.biteStart
			if elapsed > Minigames.WINDOW then
				fishing.state = "reeling"
				fishing.reel(false)
				return
			end
			-- La aguja va y viene, tranquila.
			local speed = 0.75
			local x = (math.sin(elapsed * speed * math.pi) + 1) / 2
			needle.Position = UDim2.new(x, 0, 0.5, 0)
			fishing.needle = x
			if v4.h then
				pcall(v4.h.tension, x, fishing.zone[1], fishing.zone[2])
				pcall(v4.h.tiempo, math.max(0, Minigames.WINDOW - elapsed))
			end
			local dip = -0.35 + math.sin(os.clock() * 18) * 0.12
			bobber.CFrame = CFrame.new(water + Vector3.new(0, dip, 0))
			cap.CFrame = bobber.CFrame * CFrame.new(0, 0.3, 0)
			RunService.RenderStepped:Wait()
		end
	end

	function fishing.reel(hit)
		local token = fishing.token
		fishing.token = nil
		bar.Visible = false
		if v4.h then
			pcall(v4.h.pica, false)
		end
		if sounds.reel then
			sounds.reel:Play()
		end
		task.spawn(function()
			local ok, result = pcall(function()
				return fishReel:InvokeServer(token, hit)
			end)
			clearGear()
			if fishing.state == "off" then
				return
			end
			if ok and typeof(result) == "table" and result.ok then
				v4.peces += 1
				if v4.h then
					pcall(v4.h.texto, "Valor_Peces", tostring(v4.peces))
				end
				local subtitle = result.rarity or ""
				if result.duplicate then
					subtitle = "Ya lo tenías: ¡cofre de notas!"
				elseif result.skin then
					subtitle = "¡Diseño nuevo! Póntelo en la tienda"
				elseif result.title then
					subtitle = "¡Título nuevo! Llévalo desde Premium"
				end
				LobbyGames.celebrate(ctx, {
					icon = result.icon, title = result.name, subtitle = subtitle,
					notas = (result.notas or 0) > 0 and result.notas or nil,
					tint = (result.skin or result.title) and "lilac" or "sky",
				})
			else
				ctx.toast(hit and "¡Se escapó por poco!" or "¡Se escapó! Toca cuando la aguja esté en lo verde")
			end
			task.wait(0.4)
			if fishing.state ~= "off" then
				ready()
			end
		end)
	end

	local function press()
		if fishing.state == "ready" then
			task.spawn(cast)
		elseif fishing.state == "bite" then
			local x = fishing.needle or 0
			local hit = x >= fishing.zone[1] - 0.03 and x <= fishing.zone[2] + 0.03
			if hit then
				fishing.state = "reeling"
				UI.pop(zone, 1.3)
				fishing.reel(true)
			else
				-- Fallar no lo espanta: hay tres intentos mientras pica.
				fishing.tries = (fishing.tries or 1) - 1
				if fishing.tries <= 0 then
					fishing.state = "reeling"
					fishing.reel(false)
				else
					setStatus(string.format("¡Casi! Te quedan %d intentos", fishing.tries))
					UI.pop(bar, 1.08)
				end
			end
		end
	end
	fishing.press = press
	button.MouseButton1Click:Connect(press)
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed or fishing.state == "off" then
			return
		end
		if input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.ButtonA then
			press()
		end
	end)

	function fishing.step(root)
		if fishing.state == "off" then
			return
		end
		local offset = root.Position - spot
		if Vector2.new(offset.X, offset.Z).Magnitude > 8 then
			stop()
		end
	end

	-- Si se sale de la plaza (a un nivel), se recoge todo.
	function fishing.stop()
		if fishing.state ~= "off" then
			stop()
		end
	end

	games.fishing = fishing
	return fishing
end

local function tween(object, seconds, goal, style, direction)
	local t = TweenService:Create(object, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out), goal)
	t:Play()
	return t
end

--[[
	ctx: { gui (ScreenGui), toast(text), sounds = { reward, fanfare } }
]]
function LobbyGames.start(ctx)
	local self = { ctx = ctx, player = Players.LocalPlayer }
	local remotes = Modules:WaitForChild("Remotes")
	self.claimParkour = remotes:WaitForChild("ClaimParkour", 10)

	-- El cronometro de la torre: una pastilla lila arriba al centro.
	local timer = Instance.new("Frame")
	timer.Name = "ParkourTimer"
	timer.AnchorPoint = Vector2.new(0.5, 0)
	timer.Position = UDim2.new(0.5, 0, 0, 52)
	timer.Size = UDim2.new(0, 170, 0, 44)
	timer.BackgroundColor3 = UI.pastel.lilac.fill
	timer.Visible = false
	timer.Parent = ctx.gui
	UI.corner(timer, 22)
	UI.stroke(timer, UI.pastel.lilac.lip, 3, 0)
	UI.fit(timer, 1280, 720, 0.7, 1)
	local timerLabel = Instance.new("TextLabel")
	timerLabel.BackgroundTransparency = 1
	timerLabel.Size = UDim2.new(1, 0, 1, 0)
	timerLabel.Font = UI.font.display
	timerLabel.TextSize = 24
	timerLabel.TextColor3 = UI.pastel.lilac.ink
	timerLabel.Text = "⏱ 0:00.0"
	timerLabel.Parent = timer
	self.timer, self.timerLabel = timer, timerLabel
	self.startedAt = nil

	local towerCenter = Lobby.at(Lobby.PARKOUR.at[1], Lobby.PARKOUR.at[2], 0)

	local function clockOf(seconds)
		return string.format("%d:%04.1f", seconds // 60, seconds % 60)
	end

	local fishing = startFishing(ctx, self)
	-- Los cuatro minijuegos del parque (Eco del Ritmo, Baldosas Locas,
	-- Laberinto, Lluvia de Notas).
	local minis = require(script.Parent:WaitForChild("LobbyMinigames")).start({
		gui = ctx.gui,
		toast = ctx.toast,
		celebrate = function(info)
			LobbyGames.celebrate(ctx, info)
		end,
	})
	self.minis = minis

	function self.step(root)
		fishing.step(root)
		minis.step(root.Position)
		if not self.startedAt then
			return
		end
		-- Lejos de la torre, el cronometro se apaga solo.
		local flat = (root.Position - towerCenter) * Vector3.new(1, 0, 1)
		if flat.Magnitude > 60 then
			self.startedAt = nil
			timer.Visible = false
			return
		end
		timerLabel.Text = "⏱ " .. clockOf(os.clock() - self.startedAt)
	end

	function self.leave()
		-- Nada: el cronometro sigue mientras se sube.
	end

	function self.handle(trigger)
		if minis.handle(trigger) then
			return true
		end
		if trigger.kind == "fish" then
			fishing.open()
			return true
		elseif trigger.kind == "parkourStart" then
			self.startedAt = os.clock()
			timer.Visible = true
			UI.pop(timer, 1.2)
			return true
		elseif trigger.kind == "parkourDown" then
			local character = self.player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if root then
				root.AssemblyLinearVelocity = Vector3.zero
				character:PivotTo(Lobby.parkourStart())
			end
			self.startedAt = nil
			timer.Visible = false
			return true
		elseif trigger.kind == "parkour" then
			local seconds = self.startedAt and (os.clock() - self.startedAt) or nil
			self.startedAt = nil
			timer.Visible = false
			task.spawn(function()
				if not self.claimParkour then
					return
				end
				local ok, result = pcall(function()
					return self.claimParkour:InvokeServer()
				end)
				if not ok or typeof(result) ~= "table" then
					return
				end
				local time = seconds and ("Tiempo: " .. clockOf(seconds)) or "¡Lo lograste!"
				if result.ok then
					LobbyGames.celebrate(ctx, {
						icon = "🏆",
						title = result.first and "¡PRIMERA CIMA!" or "¡CIMA!",
						subtitle = time,
						notas = result.reward,
					})
				elseif result.wait then
					ctx.toast(string.format("¡Cima! %s · el próximo premio en %s", time, Minigames.clock(result.wait)))
				end
			end)
			return true
		end
		return false
	end

	return self
end

--[[
	LA TARJETA DE PREMIO: aparece arriba al centro con rebote, con su icono
	grande, un titulo, una linea y las notas contando hacia arriba ("+30 ♪"),
	mientras cae confeti y suena la fanfarria. Se va sola.
	info: { icon, title, subtitle, notas?, tint? }
]]
-- (16/11/2026) La capa de las pantallas v4 de Grok (una para todas).
function LobbyGames.v4Layer()
	local pg = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
	local layer = pg:FindFirstChild("PantallasV4")
	if not layer then
		layer = Instance.new("ScreenGui")
		layer.Name = "PantallasV4"
		layer.IgnoreGuiInset = true
		layer.ResetOnSpawn = false
		layer.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		layer.DisplayOrder = 25
		layer.Parent = pg
	end
	return layer
end

--[[
	(16/11/2026) CELEBRACIONES v4 (el diseño de Grok, CelebracionesV4): la
	tarjeta de premio con foco, el objeto, su cinta y "Toca para continuar".
	El tipo sale de lo que se celebra: título nuevo (morado), algo tuyo
	(línea, pase: oro), minijuego o juego de mesa (verde)… Si algo falla,
	sigue la tarjeta de antes.
]]
local function celebrateV4(ctx, info)
	local Cel = require(game:GetService("ReplicatedStorage"):WaitForChild("DancingLine"):WaitForChild("KitV4"):WaitForChild("CelebracionesV4"))
	local title = tostring(info.title or "")
	local kind = "Minijuego"
	if info.chest then
		kind = "Cofre"
	elseif info.daily then
		kind = "Desafio"
	elseif title:find("TÍTULO") or (info.subtitle and tostring(info.subtitle):find("Título")) then
		kind = "Titulo"
	elseif title:find("TUYO") or info.skin then
		kind = "Linea"
	end
	local sub = info.subtitle and tostring(info.subtitle) or ""
	if (info.notas or 0) > 0 then
		sub = sub ~= "" and (sub .. "  ·  +" .. info.notas .. " notas") or ("+" .. info.notas .. " notas")
	end
	Cel.recompensa(LobbyGames.v4Layer(), kind, { titulo = title, sub = sub, racha = info.racha })
	local sounds = ctx.sounds or {}
	if sounds.fanfare then
		sounds.fanfare:Play()
	end
	if sounds.reward then
		task.delay(0.25, function()
			sounds.reward:Play()
		end)
	end
end

function LobbyGames.celebrate(ctx, info)
	if pcall(celebrateV4, ctx, info) then
		return nil
	end
	local tint = UI.pastel[info.tint or "butter"]
	local card = Instance.new("Frame")
	card.Name = "Reward"
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.new(0.5, 0, 0.32, 0)
	card.Size = UDim2.new(0, 360, 0, 190)
	card.BackgroundColor3 = Color3.new(1, 1, 1)
	card.Parent = ctx.gui
	UI.corner(card, 28)
	UI.stroke(card, tint.lip, 4, 0)
	local fill = Instance.new("UIGradient")
	fill.Rotation = 90
	fill.Color = ColorSequence.new(tint.top, tint.fill)
	fill.Parent = card
	UI.shine(card, 1.6, 28)
	local fit = UI.fit(card, 1100, 640, 0.6, 1)

	local function label(text, size, y, color)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Font = UI.font.display
		l.Text = text
		l.TextSize = size
		l.TextColor3 = color or tint.ink
		l.AnchorPoint = Vector2.new(0.5, 0)
		l.Position = UDim2.new(0.5, 0, 0, y)
		l.Size = UDim2.new(1, -20, 0, size + 6)
		l.Parent = card
		return l
	end
	local icon = label(info.icon or "♪", 54, -34)
	label(info.title or "", 30, 30)
	label(info.subtitle or "", 18, 70, tint.ink:Lerp(Color3.new(1, 1, 1), 0.25))
	local amount = label("", 40, 108)
	if info.notas then
		task.spawn(function()
			local n = info.notas
			local steps = math.min(n, 24)
			for i = 1, steps do
				amount.Text = string.format("+%d ♪", math.floor(n * i / steps))
				task.wait(0.03)
			end
			amount.Text = string.format("+%d ♪", n)
			UI.pop(amount, 1.4)
		end)
	end
	-- La manita del icono se mece.
	task.spawn(function()
		for _ = 1, 6 do
			tween(icon, 0.25, { Rotation = 12 }, Enum.EasingStyle.Sine).Completed:Wait()
			tween(icon, 0.25, { Rotation = -12 }, Enum.EasingStyle.Sine).Completed:Wait()
		end
	end)

	-- Confeti desde la tarjeta.
	local tints = { "pink", "mint", "sky", "lilac", "butter", "peach" }
	local rng = Random.new()
	for i = 1, 36 do
		local bit = Instance.new("Frame")
		bit.BorderSizePixel = 0
		bit.BackgroundColor3 = UI.pastel[tints[(i - 1) % #tints + 1]].fill
		bit.Size = UDim2.new(0, rng:NextInteger(7, 12), 0, rng:NextInteger(10, 16))
		bit.AnchorPoint = Vector2.new(0.5, 0.5)
		bit.Position = UDim2.new(0.5, 0, 0.32, 0)
		bit.Rotation = rng:NextNumber(0, 360)
		bit.Parent = ctx.gui
		local a = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(0.15, 0.45)
		tween(bit, rng:NextNumber(1.2, 2), {
			Position = UDim2.new(0.5 + math.cos(a) * r, 0, 0.32 + math.sin(a) * r * 0.9 + 0.25, 0),
			Rotation = bit.Rotation + rng:NextNumber(-360, 360),
			BackgroundTransparency = 1,
		}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		task.delay(2.2, function()
			bit:Destroy()
		end)
	end

	local sounds = ctx.sounds or {}
	if sounds.fanfare then
		sounds.fanfare:Play()
	end
	if sounds.reward then
		task.delay(0.25, function()
			sounds.reward:Play()
		end)
	end
	UI.pop(card, 0.3)
	task.delay(3.4, function()
		tween(fit, 0.25, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In).Completed:Wait()
		card:Destroy()
	end)
	return card
end

return LobbyGames
