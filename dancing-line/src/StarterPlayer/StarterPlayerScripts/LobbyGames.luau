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
	--[[
		(18/11/2026, el dueño: "mejora el diseño de la caña, está bien fea")
		LA CAÑA NUEVA, a juego con el campamento (nogal y latón): mango de
		corcho con remate de latón, portacarrete, carrete de latón con su
		manivela, vara de nogal en tres tramos que se afinan, anillas de
		latón por donde pasa el hilo y la puntera oscura.
	]]
	local function makeRod(character)
		local hand = character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
		if not hand then
			return nil
		end
		local rod = Instance.new("Model")
		rod.Name = "FishingRod"
		local CORCHO, NOGAL, NOGAL2, LATON, PUNTA = Color3.fromRGB(196, 158, 112), Color3.fromRGB(107, 68, 41), Color3.fromRGB(84, 52, 32), Color3.fromRGB(196, 150, 70), Color3.fromRGB(46, 36, 30)
		local function rodPart(size, offset, color, material, shape)
			local p = Instance.new("Part")
			p.Size = size
			p.Color = color
			p.Material = material or Enum.Material.SmoothPlastic
			if shape then
				p.Shape = shape
			end
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			p.Massless = true
			p.CastShadow = false
			p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
			p.CFrame = hand.CFrame * offset
			p.Parent = rod
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = hand
			weld.Part1 = p
			weld.Parent = p
			return p
		end
		-- el eje de la caña: sale de la mano hacia delante y arriba (Y local = a lo largo)
		local grip = CFrame.new(0, -hand.Size.Y / 2, 0) * CFrame.Angles(math.rad(-50), 0, 0)
		local CIL = CFrame.Angles(0, 0, math.rad(90)) -- los cilindros de Roblox van a lo largo de X
		-- mango: remate, corcho, anillo
		rodPart(Vector3.new(0.18, 0.36, 0.36), grip * CFrame.new(0, -0.95, 0) * CIL, LATON, Enum.Material.Metal, Enum.PartType.Cylinder)
		rodPart(Vector3.new(1.6, 0.32, 0.32), grip * CFrame.new(0, -0.1, 0) * CIL, CORCHO, Enum.Material.Sand, Enum.PartType.Cylinder)
		rodPart(Vector3.new(0.12, 0.36, 0.36), grip * CFrame.new(0, 0.72, 0) * CIL, LATON, Enum.Material.Metal, Enum.PartType.Cylinder)
		-- portacarrete y carrete (por debajo de la vara, con su manivela)
		rodPart(Vector3.new(0.5, 0.26, 0.26), grip * CFrame.new(0, 1.05, 0) * CIL, NOGAL2, Enum.Material.Wood, Enum.PartType.Cylinder)
		local carrete = grip * CFrame.new(0, 1.05, 0.34)
		rodPart(Vector3.new(0.08, 0.16, 0.34), grip * CFrame.new(0, 1.05, 0.2), LATON, Enum.Material.Metal)
		rodPart(Vector3.new(0.26, 0.5, 0.5), carrete * CFrame.Angles(0, math.rad(90), 0) * CIL, LATON, Enum.Material.Metal, Enum.PartType.Cylinder)
		rodPart(Vector3.new(0.28, 0.32, 0.32), carrete * CFrame.Angles(0, math.rad(90), 0) * CIL, Color3.fromRGB(232, 226, 210), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
		rodPart(Vector3.new(0.06, 0.06, 0.32), carrete * CFrame.new(0.2, 0, 0.12), LATON, Enum.Material.Metal)
		rodPart(Vector3.new(0.12, 0.12, 0.12), carrete * CFrame.new(0.24, 0, 0.28), NOGAL2, Enum.Material.Wood, Enum.PartType.Ball)
		-- la vara: tres tramos que se afinan, con anillas
		local tramos = {
			{ largo = 2.2, grueso = 0.2, color = NOGAL },
			{ largo = 2.2, grueso = 0.15, color = NOGAL },
			{ largo = 2, grueso = 0.1, color = NOGAL2 },
		}
		local y = 1.3
		local stick
		for i, t in ipairs(tramos) do
			stick = rodPart(Vector3.new(t.largo, t.grueso, t.grueso), grip * CFrame.new(0, y + t.largo / 2, 0) * CIL, t.color, Enum.Material.Wood, Enum.PartType.Cylinder)
			-- la unión de latón y una anilla por tramo
			rodPart(Vector3.new(0.1, t.grueso + 0.06, t.grueso + 0.06), grip * CFrame.new(0, y + t.largo, 0) * CIL, LATON, Enum.Material.Metal, Enum.PartType.Cylinder)
			rodPart(Vector3.new(0.05, 0.16, 0.16), grip * CFrame.new(0, y + t.largo * 0.55, 0.14) * CFrame.Angles(math.rad(90), 0, 0) * CIL, LATON, Enum.Material.Metal, Enum.PartType.Cylinder)
			y += t.largo
			local _ = i
		end
		-- la puntera
		local punta = rodPart(Vector3.new(0.5, 0.07, 0.07), grip * CFrame.new(0, y + 0.25, 0) * CIL, PUNTA, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
		local tip = Instance.new("Attachment")
		tip.Name = "Tip"
		tip.Position = Vector3.new(0.25, 0, 0) -- (en la puntera, a lo largo de su X)
		tip.Parent = punta
		local _ = stick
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
	local ESTADO = { ready = "Anzuelo listo", charging = "Cargando…", casting = "Lanzando…", waiting = "Esperando…", bite = "¡Picó!", hooking = "¡Clavado!", fighting = "¡Peleando!", reeling = "Recogiendo…" }
	local stop
	function v4.state(texto)
		local h = v4.h
		if not h then
			return
		end
		pcall(function()
			h.texto("Estado", ESTADO[fishing.state] or "")
			if v4.lbl then
				v4.lbl.Text = ({ ready = "Mantén y suelta", charging = "Suelta para lanzar", casting = "Lanzando…", waiting = "Espera a que pique", bite = "¡Tira ya!", hooking = "¡Clavado!", fighting = "Mantén para tensar", reeling = "Recogiendo…" })[fishing.state] or ""
			end
			if texto then
				h.texto("Pista", texto)
			end
			-- la barra de tensión: al cargar el lanzamiento y en la pelea
			local barra = fishing.state == "charging" or fishing.state == "fighting"
			for _, id in ipairs({ "PanelTension", "Tension", "Tension_Zona", "Tension_Aguja" }) do
				h.visible(id, barra)
			end
			if fishing.state ~= "fighting" then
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
				if fishing.hold then
					fishing.hold(down)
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
		if fishing.abrirLibroBoton then
			fishing.abrirLibroBoton(false)
		end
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

	--[[
		(18/11/2026) LA PESCA NUEVA (reglas en Pesca): un solo botón que se
		MANTIENE (el grande de la barra, Espacio, E o A):
		  listo     mantener = cargar la fuerza (sube y baja); soltar = lanzar
		  esperando tirar en un amago asusta al pez
		  picó      tirar a tiempo (Pesca.REACCION) = clavar
		  pelea     mantener = tensar, soltar = aflojar; la aguja sobre la
		            zona dorada (el pez) sube la captura; a tope, se rompe
	]]
	local Pesca = require(Modules:WaitForChild("Pesca"))
	local fishHook = remotes:WaitForChild("FishHook", 10)
	local apretando = false
	local pelea = nil

	local function ready()
		fishing.state = "ready"
		fishing.token = nil
		pelea = nil
		bar.Visible = false
		local _, humanoid = humanoidOf()
		if humanoid and fishing.walk then
			humanoid.WalkSpeed = fishing.walk
		end
		fishing.walk = nil
		UI.retint(button, "sky")
		UI.setTileText(button, "Mantén", "🎣")
		if v4.h then
			pcall(v4.h.visible, "Captura", false)
			pcall(v4.h.visible, "Captura_Valor", false)
			pcall(v4.h.cambiar, "Mantén la aguja en la zona dorada", "Suelta en lo dorado: lanzamiento perfecto")
		end
		local luck = (player:GetAttribute("BoostLuck") or 0) - workspace:GetServerTimeNow()
		setStatus(luck > 0 and "Suerte activa · mantén para cargar y suelta para lanzar" or "Mantén para cargar y suelta para lanzar")
	end

	function fishing.open()
		if fishing.state ~= "off" then
			return
		end
		panel.Visible = true
		UI.pop(panel, 0.6)
		v4.open()
		ready()
		v4.state(status.Text)
		if fishing.abrirLibroBoton then
			fishing.abrirLibroBoton(true)
		end
	end

	-- quieto, mirando al agua y con la caña en la mano
	local function prepararse()
		local character, humanoid, root = humanoidOf()
		if not root then
			return nil
		end
		root.CFrame = CFrame.lookAt(root.Position, Vector3.new(water.X, root.Position.Y, water.Z))
		if humanoid and not fishing.walk then
			fishing.walk = humanoid.WalkSpeed
			humanoid.WalkSpeed = 0
		end
		if not gear.rod then
			local rod, tip = makeRod(character)
			gear.rod, gear.tip = rod, tip
		end
		return root
	end

	-- 1) CARGAR: la fuerza sube y baja mientras se mantiene
	local function cargar()
		if not prepararse() then
			return
		end
		fishing.state = "charging"
		setStatus("Suelta en la franja dorada")
		local t0 = os.clock()
		while fishing.state == "charging" do
			local t = os.clock() - t0
			local fuerza = 1 - math.abs(((t / 0.8) % 2) - 1)
			fishing.fuerza = fuerza
			if v4.h then
				pcall(v4.h.tension, fuerza, Pesca.DULCE[1], Pesca.DULCE[2])
			end
			RunService.RenderStepped:Wait()
		end
	end

	-- 2) LANZAR y ESPERAR
	local function lanzar(fuerza)
		local root = prepararse()
		if not root or not fishCast then
			ready()
			return
		end
		fishing.state = "casting"
		local perfecto = fuerza >= Pesca.DULCE[1] and fuerza <= Pesca.DULCE[2]
		setStatus(perfecto and "¡Lanzamiento perfecto!" or (fuerza > 0.6 and "¡Buen lanzamiento!" or "Lanzamiento corto"))
		local ok, result = pcall(function()
			return fishCast:InvokeServer(fuerza)
		end)
		if not ok or typeof(result) ~= "table" or not result.ok or fishing.state ~= "casting" then
			ready()
			return
		end
		fishing.token = result.token
		-- más fuerza, más lejos (sin salirse del lago)
		local dir = (water - spot) * Vector3.new(1, 0, 1)
		dir = dir.Magnitude > 0.1 and dir.Unit or Vector3.new(0, 0, -1)
		local destino = water + dir * ((fuerza - 0.5) * 8)
		local tip = gear.tip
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
		local t0 = os.clock()
		local vuelo = 0.5 + 0.3 * fuerza
		while os.clock() - t0 < vuelo and bobber.Parent do
			local k = (os.clock() - t0) / vuelo
			local p = from:Lerp(destino, k) + Vector3.new(0, math.sin(k * math.pi) * (4 + 5 * fuerza), 0)
			bobber.CFrame = CFrame.new(p)
			cap.CFrame = bobber.CFrame * CFrame.new(0, 0.3, 0)
			RunService.RenderStepped:Wait()
		end
		if fishing.state ~= "casting" then
			return
		end
		splash(destino, perfecto and 18 or 10)
		fishing.agua = destino
		fishing.state = "waiting"
		setStatus("Espera… no tires en los amagos")
		UI.setTileText(button, "Espera", "⏳")
		UI.retint(button, "cloud")
		local mordida = os.clock() + result.bite
		-- los amagos: unos tironcitos antes de la picada de verdad
		local amagos = {}
		for _ = 1, math.random(1, 3) do
			local a = os.clock() + math.random() * math.max(0.5, result.bite - 1.2) + 0.6
			if a < mordida - 0.6 then
				table.insert(amagos, a)
			end
		end
		while fishing.state == "waiting" and os.clock() < mordida and bobber.Parent do
			local y = math.sin(os.clock() * 3) * 0.12
			for _, a in amagos do
				local d = os.clock() - a
				if d > 0 and d < 0.35 then
					y -= 0.25 * math.sin(d / 0.35 * math.pi)
				end
			end
			bobber.CFrame = CFrame.new(destino + Vector3.new(0, y, 0))
			cap.CFrame = bobber.CFrame * CFrame.new(0, 0.3, 0)
			RunService.RenderStepped:Wait()
		end
		if fishing.state ~= "waiting" then
			return
		end
		-- 3) ¡PICÓ!
		fishing.state = "bite"
		splash(destino, 24)
		setStatus("¡PICÓ! ¡Tira ya!")
		if v4.h then
			pcall(v4.h.pica, true)
		end
		UI.setTileText(button, "¡TIRA!", "⚡")
		UI.retint(button, "coral")
		UI.pop(button, 1.25)
		local fin = os.clock() + Pesca.REACCION
		while fishing.state == "bite" and os.clock() < fin and bobber.Parent do
			local dip = -0.4 + math.sin(os.clock() * 18) * 0.12
			bobber.CFrame = CFrame.new(destino + Vector3.new(0, dip, 0))
			cap.CFrame = bobber.CFrame * CFrame.new(0, 0.3, 0)
			RunService.RenderStepped:Wait()
		end
		if fishing.state == "bite" then
			fishing.state = "reeling"
			fishing.reel(false, "tarde")
		end
	end

	-- 4) LA PELEA
	local function pelear()
		local token = fishing.token
		fishing.state = "hooking"
		if v4.h then
			pcall(v4.h.pica, false)
		end
		local ok, r = pcall(function()
			return fishHook:InvokeServer(token)
		end)
		if not ok or typeof(r) ~= "table" or not r.ok or fishing.state ~= "hooking" then
			fishing.state = "reeling"
			fishing.reel(false, "tarde")
			return
		end
		pelea = Pesca.pelea(r.dif, r.semilla)
		fishing.state = "fighting"
		UI.setTileText(button, "Mantén", "🎣")
		UI.retint(button, "mint")
		setStatus(r.dif >= 4 and "¡Algo grande tira fuerte!" or "¡Enganchado! Mantén la aguja sobre el pez")
		if v4.h then
			pcall(v4.h.visible, "Captura", true)
			pcall(v4.h.visible, "Captura_Valor", true)
			pcall(v4.h.cambiar, "Suelta en lo dorado: lanzamiento perfecto", "Mantén la aguja en la zona dorada")
		end
		bar.Visible = true
		local bobber, cap = gear.bobber, gear.bobber and gear.bobber:FindFirstChildOfClass("Part")
		local agua = fishing.agua or water
		local ultimo = os.clock()
		local avisado = false
		while fishing.state == "fighting" and pelea do
			RunService.RenderStepped:Wait()
			local ahora = os.clock()
			local dt = math.min(ahora - ultimo, 0.1)
			ultimo = ahora
			local _, dentro = Pesca.paso(pelea, dt, apretando)
			local ancho = Pesca.anchoZona(pelea.dif)
			if v4.h then
				pcall(v4.h.tension, pelea.aguja, pelea.zona - ancho / 2, pelea.zona + ancho / 2)
				pcall(v4.h.captura, pelea.captura)
				pcall(v4.h.tiempo, math.max(0, Pesca.PELEA_MAX - pelea.t))
			end
			zone.Size = UDim2.new(ancho, 0, 1, 0)
			zone.Position = UDim2.new(pelea.zona - ancho / 2, 0, 0, 0)
			needle.Position = UDim2.new(pelea.aguja, 0, 0.5, 0)
			if pelea.tope > 0.35 and not avisado then
				avisado = true
				setStatus("¡Cuidado, el hilo! Afloja")
			elseif pelea.tope == 0 and avisado then
				avisado = false
				setStatus(dentro and "¡Bien! Sigue así" or "Mantén la aguja sobre el pez")
			end
			if bobber and bobber.Parent then
				-- el corcho se revuelve hacia donde tira el pez
				local lado = (pelea.zona - 0.5) * 3
				local p = agua + Vector3.new(lado, -0.3 + math.sin(ahora * 14) * 0.15, 0)
				bobber.CFrame = CFrame.new(p)
				if cap then
					cap.CFrame = bobber.CFrame * CFrame.new(0, 0.3, 0)
				end
			end
			if pelea.fin then
				break
			end
		end
		if not pelea or fishing.state ~= "fighting" then
			return
		end
		local fin = pelea.fin
		fishing.state = "reeling"
		if fin == "ok" then
			splash(agua, 20)
			fishing.reel(true)
		else
			fishing.reel(false, fin)
		end
	end

	function fishing.reel(hit, porQue)
		local token = fishing.token
		fishing.token = nil
		bar.Visible = false
		if v4.h then
			pcall(v4.h.pica, false)
		end
		if sounds.reel and hit then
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
			if hit and ok and typeof(result) == "table" and result.ok then
				v4.peces += 1
				if v4.h then
					pcall(v4.h.texto, "Valor_Peces", tostring(v4.peces))
				end
				local talla = result.talla and string.format("%s cm", tostring(result.talla)) or ""
				local subtitle = (result.rarity or "") .. (talla ~= "" and (" · " .. talla) or "")
				if result.duplicate then
					subtitle = "Ya lo tenías: ¡cofre de notas!"
				elseif result.skin then
					subtitle = "¡Diseño nuevo! Póntelo en la tienda"
				elseif result.title then
					subtitle = "¡Título nuevo! Llévalo desde Premium"
				elseif result.record then
					subtitle = "¡RÉCORD! " .. talla
				elseif result.nuevo then
					subtitle = "¡Nuevo en tu libro! " .. talla
				end
				LobbyGames.celebrate(ctx, {
					icon = result.icon, title = result.name, subtitle = subtitle,
					notas = (result.notas or 0) > 0 and result.notas or nil,
					tint = (result.skin or result.title or result.record) and "lilac" or "sky",
				})
			else
				ctx.toast(({
					rompe = "¡Se rompió el hilo! No lo tenses tanto",
					tarde = "¡Se escapó! Tira justo cuando se hunda",
					pronto = "¡Muy pronto! Lo asustaste con un amago",
				})[porQue or ""] or "¡Se escapó! Mantén la aguja sobre el pez")
			end
			task.wait(0.4)
			if fishing.state ~= "off" then
				ready()
			end
		end)
	end

	-- el botón: lo que hace al apretar y al soltar
	local function hold(down)
		apretando = down
		local s = fishing.state
		if down then
			if s == "ready" then
				task.spawn(cargar)
			elseif s == "waiting" then
				-- un amago: se asusta
				fishing.state = "reeling"
				fishing.reel(false, "pronto")
			elseif s == "bite" then
				task.spawn(pelear)
			end
		else
			if s == "charging" then
				fishing.state = "casting"
				local f = fishing.fuerza or 0.5
				task.spawn(lanzar, f)
			end
		end
	end
	fishing.hold = hold
	fishing.press = function()
		hold(true)
	end
	button.MouseButton1Down:Connect(function()
		hold(true)
	end)
	button.MouseButton1Up:Connect(function()
		hold(false)
	end)
	local TECLAS = { [Enum.KeyCode.Space] = true, [Enum.KeyCode.E] = true, [Enum.KeyCode.ButtonA] = true }
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed or fishing.state == "off" then
			return
		end
		if TECLAS[input.KeyCode] then
			hold(true)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if fishing.state == "off" then
			return
		end
		if TECLAS[input.KeyCode] then
			hold(false)
		end
	end)

	--[[
		El LIBRO DE PECES (LibroPeces): un disco de madera bajo "Salir"
		mientras se pesca. Al empezar, un aviso con el pez del día.
	]]
	local libroGui = nil
	function fishing.abrirLibroBoton(on)
		if libroGui then
			libroGui:Destroy()
			libroGui = nil
		end
		if not on then
			pcall(function()
				require(script.Parent:WaitForChild("LibroPeces")).cerrar()
			end)
			return
		end
		local MJC = require(Modules:WaitForChild("KitV4"):WaitForChild("MinijuegosV4Config"))
		local g = Instance.new("ScreenGui")
		g.Name = "PescaLibro"
		g.IgnoreGuiInset = true
		g.ResetOnSpawn = false
		g.DisplayOrder = 26
		g.Parent = player:WaitForChild("PlayerGui")
		libroGui = g
		local b = Instance.new("ImageButton")
		b.Name = "Boton_Libro"
		b.BackgroundTransparency = 1
		b.Image = MJC.Imagenes.boton_disco or ""
		b.AnchorPoint = Vector2.new(1, 0)
		b.Size = UDim2.fromOffset(96, 96)
		b.Parent = g
		local ic = Instance.new("ImageLabel")
		ic.BackgroundTransparency = 1
		ic.Image = MJC.Imagenes.ic_historia or MJC.Imagenes.ic_pez or ""
		ic.ImageColor3 = Color3.fromHex("#F4E6CC")
		ic.AnchorPoint = Vector2.new(0.5, 0.5)
		ic.Position = UDim2.fromScale(0.5, 0.5)
		ic.Size = UDim2.fromScale(0.42, 0.42)
		ic.Parent = b
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Text = "Libro"
		t.FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Bold)
		t.TextSize = 19
		t.TextColor3 = Color3.fromHex("#F4E6CC")
		t.TextStrokeColor3 = Color3.fromHex("#120C08")
		t.TextStrokeTransparency = 0.2
		t.AnchorPoint = Vector2.new(0.5, 0)
		t.Position = UDim2.new(0.5, 0, 1, 0)
		t.Size = UDim2.fromOffset(100, 24)
		t.Parent = b
		local esc = Instance.new("UIScale")
		esc.Parent = b
		local function colocar()
			local cam = workspace.CurrentCamera
			local v = cam and cam.ViewportSize or Vector2.new(1920, 1080)
			local k = math.min(v.X / 1920, v.Y / 1080)
			esc.Scale = math.max(k, 0.55)
			-- a la izquierda de "Salir" (más abajo tapaba las Ofertas)
			b.Position = UDim2.fromOffset(v.X - 140 * k, 34 * k)
		end
		colocar()
		b.Activated:Connect(function()
			pcall(function()
				require(script.Parent:WaitForChild("LibroPeces")).abrir(LobbyGames.v4Layer())
			end)
		end)
		-- el pez del día, al empezar
		task.spawn(function()
			local ok, libro = pcall(function()
				return remotes:WaitForChild("FishBook", 5):InvokeServer()
			end)
			if ok and typeof(libro) == "table" and libro.delDia and libroGui == g then
				for _, f in ipairs(Minigames.FISH) do
					if f.id == libro.delDia then
						ctx.toast("Pez del día: " .. f.name .. " (paga el doble)" .. (libro.noche and " · de noche pican los nocturnos" or ""))
					end
				end
			end
		end)
	end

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
	-- (18/11/2026) la torre que sigue subiendo: lo que se mueve y los puestos
	pcall(function()
		self.torre = require(script.Parent:WaitForChild("TorreParkour")).start(ctx.gui)
	end)
	-- (19/11/2026) los minijuegos del parque (LobbyMinigames) se quitaron;
	-- los nuevos del dueño, uno por módulo: EL TAMBOR DEL COMPÁS
	pcall(function()
		self.tambor = require(script.Parent:WaitForChild("MinijuegoTambor")).start({
			gui = ctx.gui,
			toast = ctx.toast,
			offset = ctx.offset,
		})
	end)

	-- (19/11/2026) el segundo: LA COMBA DE LOS GOLEMS
	pcall(function()
		self.comba = require(script.Parent:WaitForChild("MinijuegoComba")).start({
			gui = ctx.gui,
			toast = ctx.toast,
			offset = ctx.offset,
		})
	end)

	-- (28/11/2026) el tercero: EL DUELO DE LÍNEAS
	pcall(function()
		self.duelo = require(script.Parent:WaitForChild("MinijuegoDuelo")).start({
			gui = ctx.gui,
			toast = ctx.toast,
			offset = ctx.offset,
		})
	end)

	-- (28/11/2026) el cuarto: LA ORQUESTA DEL GRANERO
	pcall(function()
		self.orquesta = require(script.Parent:WaitForChild("MinijuegoOrquesta")).start({
			gui = ctx.gui,
			toast = ctx.toast,
			offset = ctx.offset,
		})
	end)

	-- (28/11/2026) el quinto: LA CAMPANERÍA
	pcall(function()
		self.campanas = require(script.Parent:WaitForChild("MinijuegoCampanas")).start({
			gui = ctx.gui,
			toast = ctx.toast,
			offset = ctx.offset,
		})
	end)

	function self.step(root)
		fishing.step(root)
		if self.orquesta then
			self.orquesta.step(root)
		end
		if self.campanas then
			self.campanas.step(root)
		end
		if self.tambor then
			self.tambor.step(root)
		end
		if self.comba then
			self.comba.step(root)
		end
		if self.duelo then
			self.duelo.step(root)
		end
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
		elseif trigger.kind == "parkour" or trigger.kind == "parkourPuesto" then
			--[[
				(18/11/2026) LOS PUESTOS de la torre (TorreArriba): el 1 es el
				disco de siempre; el 10, la cumbre. Se guarda dónde vuelves y el
				servidor paga por subir (mucho la primera vez, algo cada día).
			]]
			local n = trigger.kind == "parkour" and 1 or (tonumber(trigger.id) or 1)
			if self.torre then
				self.torre.marcar(n, trigger.part and trigger.part.Position or trigger.center)
			end
			local TA = require(Modules:WaitForChild("TorreArriba"))
			local cumbre = n == #TA.TRAMOS + 1
			local seconds = self.startedAt and (os.clock() - self.startedAt) or nil
			if cumbre then
				self.startedAt = nil
				timer.Visible = false
			end
			task.spawn(function()
				if not self.claimParkour then
					return
				end
				local ok, result = pcall(function()
					return self.claimParkour:InvokeServer(n)
				end)
				if not ok or typeof(result) ~= "table" or not result.ok then
					return
				end
				local tramo = TA.TRAMOS[n - 1]
				if (result.reward or 0) > 0 then
					local time = seconds and ("Tiempo: " .. clockOf(seconds)) or nil
					LobbyGames.celebrate(ctx, {
						icon = "🏆",
						title = cumbre and (result.first and "¡PRIMERA CUMBRE!" or "¡LA CUMBRE!")
							or string.format("PUESTO %d", n),
						subtitle = (cumbre and time) or (result.primera and "¡Más alto que nunca!" or (tramo and tramo.nombre or "La torre")),
						notas = result.reward,
					})
				else
					ctx.toast(string.format("Puesto %d guardado%s", n, tramo and (" · " .. tramo.nombre) or ""))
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
