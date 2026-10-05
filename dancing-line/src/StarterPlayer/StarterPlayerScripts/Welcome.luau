--[[
	LA BIENVENIDA (05/10/2026)

	Al entrar al juego, justo cuando se retira la pantalla de carga: la
	pantalla se oscurece un poco, gira un halo de colores pastel, cae
	confeti, y en el centro aparece TU PROPIO PERSONAJE (una copia de tu
	avatar en un ViewportFrame con WorldModel, para que pueda animarse)
	saludandote con la mano. Debajo, un letrero de cinta rosa con "¡Hola,
	<tu nombre>!" que entra letra a letra con rebote, y un boton "¡A
	jugar!" que late. Se va solo a los diez segundos o al tocar el boton.

	Solo una vez por sesion (la primera vez que se entra a la plaza). Si el
	avatar no carga a tiempo, se usa la foto de tu cara.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local UI = require(script.Parent:WaitForChild("UI"))

local Welcome = {}

-- Los saludos de Roblox: el emote de R15 y la animacion clasica de R6.
Welcome.WAVE = { R15 = "rbxassetid://507770239", R6 = "rbxassetid://128777973" }
Welcome.SECONDS = 10

local function tween(object, seconds, goal, style, direction)
	local t = TweenService:Create(object, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out), goal)
	t:Play()
	return t
end

-- Una copia quieta de tu personaje, sin scripts, con la raiz anclada (los
-- Motor6D siguen animando). nil si no hay personaje a tiempo.
function Welcome.avatarCopy(player)
	local character = player.Character
	for _ = 1, 60 do
		character = player.Character
		if character and character:FindFirstChildOfClass("Humanoid") and character:FindFirstChild("HumanoidRootPart") then
			break
		end
		task.wait(0.1)
	end
	if not character then
		return nil
	end
	-- La ropa y los accesorios llegan un poco despues que el cuerpo.
	for _ = 1, 40 do
		if player:HasAppearanceLoaded() then
			break
		end
		task.wait(0.1)
	end
	local was = character.Archivable
	character.Archivable = true
	local ok, copy = pcall(function()
		return character:Clone()
	end)
	character.Archivable = was
	if not ok or not copy then
		return nil
	end
	for _, d in ipairs(copy:GetDescendants()) do
		if d:IsA("BaseScript") or d:IsA("Sound") or d:IsA("ForceField") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = false
			d.CanCollide = false
		end
	end
	local root = copy:FindFirstChild("HumanoidRootPart")
	if root then
		root.Anchored = true
		root.Transparency = 1
	end
	local humanoid = copy:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		if not humanoid:FindFirstChildOfClass("Animator") then
			Instance.new("Animator").Parent = humanoid
		end
	end
	return copy
end

-- Confeti pastel que cae girando por toda la pantalla.
local function confetti(parent, count)
	local tints = { "pink", "mint", "sky", "lilac", "butter", "peach" }
	local rng = Random.new()
	for i = 1, count do
		local bit = Instance.new("Frame")
		bit.Name = "Confetti"
		bit.BorderSizePixel = 0
		bit.BackgroundColor3 = UI.pastel[tints[(i - 1) % #tints + 1]].fill
		bit.Size = UDim2.new(0, rng:NextInteger(8, 14), 0, rng:NextInteger(12, 20))
		bit.AnchorPoint = Vector2.new(0.5, 0.5)
		local x = rng:NextNumber(0, 1)
		bit.Position = UDim2.new(x, 0, -0.05, 0)
		bit.Rotation = rng:NextNumber(0, 360)
		bit.Parent = parent
		UI.corner(bit, 3)
		local seconds = rng:NextNumber(2.6, 4.6)
		task.delay(rng:NextNumber(0, 1.6), function()
			tween(bit, seconds, {
				Position = UDim2.new(x + rng:NextNumber(-0.12, 0.12), 0, 1.08, 0),
				Rotation = bit.Rotation + rng:NextNumber(-540, 540),
			}, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
		end)
	end
end

-- El letrero: una cinta rosa con sus dos colas dobladas y el texto que
-- entra letra a letra.
local function banner(parent, text)
	local holder = Instance.new("Frame")
	holder.Name = "Banner"
	holder.BackgroundTransparency = 1
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Size = UDim2.new(0, 560, 0, 92)
	holder.Parent = parent

	local pink = UI.pastel.pink
	-- Las colas: dos rombos del canto, detras y a los lados.
	for _, side in ipairs({ -1, 1 }) do
		local tail = Instance.new("Frame")
		tail.Name = "Tail"
		tail.BorderSizePixel = 0
		tail.BackgroundColor3 = pink.lip
		tail.AnchorPoint = Vector2.new(0.5, 0.5)
		tail.Size = UDim2.new(0, 110, 0, 70)
		tail.Position = UDim2.new(0.5, side * 270, 0.5, 16)
		tail.Parent = holder
		UI.corner(tail, 10)
		-- El corte en V de la punta: un cuadrado girado del color de fondo
		-- no sirve sobre un fondo que cambia; se hace con un degradado
		-- de transparencia en la punta.
		local g = Instance.new("UIGradient")
		g.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, side < 0 and 1 or 0),
			NumberSequenceKeypoint.new(0.18, 0),
			NumberSequenceKeypoint.new(0.82, 0),
			NumberSequenceKeypoint.new(1, side < 0 and 0 or 1),
		})
		g.Parent = tail
	end
	-- La cinta del centro, con su labio y su brillo.
	local band = Instance.new("Frame")
	band.Name = "Band"
	band.BorderSizePixel = 0
	band.BackgroundColor3 = pink.lip
	band.AnchorPoint = Vector2.new(0.5, 0.5)
	band.Position = UDim2.new(0.5, 0, 0.5, 0)
	band.Size = UDim2.new(1, 0, 1, 0)
	band.Parent = holder
	UI.corner(band, 22)
	local face = Instance.new("Frame")
	face.Name = "Face"
	face.BorderSizePixel = 0
	face.BackgroundColor3 = Color3.new(1, 1, 1)
	face.Size = UDim2.new(1, 0, 1, -7)
	face.Parent = band
	UI.corner(face, 22)
	local fill = Instance.new("UIGradient")
	fill.Rotation = 90
	fill.Color = ColorSequence.new(pink.top, pink.fill)
	fill.Parent = face
	UI.stroke(face, Color3.new(1, 1, 1), 3, 0.3)
	UI.shine(face, 2.5, 22)

	-- Las letras: cada una su TextLabel, para que entren de una en una.
	local row = Instance.new("Frame")
	row.Name = "Letters"
	row.BackgroundTransparency = 1
	row.Size = UDim2.new(1, -40, 1, 0)
	row.Position = UDim2.new(0, 20, 0, 0)
	row.Parent = face
	local list = UI.list(row, 0, true)
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	local letters = {}
	local size = utf8.len(text) and utf8.len(text) > 20 and 30 or 40
	local i = 0
	for _, code in utf8.codes(text) do
		i += 1
		local ch = utf8.char(code)
		local l = Instance.new("TextLabel")
		l.Name = "L" .. i
		l.BackgroundTransparency = 1
		l.Font = UI.font.display
		l.Text = ch
		l.TextSize = size
		l.TextColor3 = Color3.new(1, 1, 1)
		l.TextTransparency = 1
		l.Size = UDim2.new(0, 0, 1, 0)
		l.AutomaticSize = Enum.AutomaticSize.X
		l.LayoutOrder = i
		l.Parent = row
		local edge = Instance.new("UIStroke")
		edge.Color = pink.ink
		edge.Thickness = 3
		edge.Transparency = 1
		edge.Parent = l
		local scale = Instance.new("UIScale")
		scale.Scale = 0.2
		scale.Parent = l
		table.insert(letters, { label = l, edge = edge, scale = scale })
	end
	return holder, letters
end

--[[
	Muestra la bienvenida. `parentGui` es el PlayerGui. Devuelve cuando se
	cierra. No hace nada si ya se mostro en esta sesion.
]]
function Welcome.show(playerGui, sounds)
	if Welcome.shown then
		return
	end
	Welcome.shown = true
	local player = Players.LocalPlayer

	local gui = Instance.new("ScreenGui")
	gui.Name = "Welcome"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 50
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = playerGui

	local dim = Instance.new("TextButton")
	dim.Name = "Dim"
	dim.Text = ""
	dim.AutoButtonColor = false
	dim.BorderSizePixel = 0
	dim.BackgroundColor3 = Color3.fromRGB(30, 22, 52)
	dim.BackgroundTransparency = 1
	dim.Size = UDim2.new(1, 0, 1, 0)
	dim.Parent = gui
	tween(dim, 0.5, { BackgroundTransparency = 0.4 })

	-- Todo lo del centro, en un lienzo de 640x620 que se encoge en el movil.
	local canvas = Instance.new("Frame")
	canvas.Name = "Canvas"
	canvas.BackgroundTransparency = 1
	canvas.AnchorPoint = Vector2.new(0.5, 0.5)
	canvas.Position = UDim2.new(0.5, 0, 0.5, 0)
	canvas.Size = UDim2.new(0, 640, 0, 620)
	canvas.Parent = gui
	UI.fit(canvas, 700, 680, 0.5, 1)

	-- El halo: un disco con un degradado pastel que gira despacio.
	local halo = Instance.new("Frame")
	halo.Name = "Halo"
	halo.BorderSizePixel = 0
	halo.BackgroundColor3 = Color3.new(1, 1, 1)
	halo.BackgroundTransparency = 0.25
	halo.AnchorPoint = Vector2.new(0.5, 0.5)
	halo.Position = UDim2.new(0.5, 0, 0, 220)
	halo.Size = UDim2.new(0, 0, 0, 0)
	halo.Parent = canvas
	UI.corner(halo, 220)
	local swirl = Instance.new("UIGradient")
	swirl.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, UI.pastel.pink.fill),
		ColorSequenceKeypoint.new(0.25, UI.pastel.butter.fill),
		ColorSequenceKeypoint.new(0.5, UI.pastel.mint.fill),
		ColorSequenceKeypoint.new(0.75, UI.pastel.sky.fill),
		ColorSequenceKeypoint.new(1, UI.pastel.lilac.fill),
	})
	swirl.Parent = halo
	UI.stroke(halo, Color3.new(1, 1, 1), 6, 0.2)
	tween(halo, 0.7, { Size = UDim2.new(0, 400, 0, 400) }, Enum.EasingStyle.Back)
	local spin = RunService.RenderStepped:Connect(function(dt)
		swirl.Rotation = (swirl.Rotation + dt * 40) % 360
	end)

	-- El escenario del personaje.
	local view = Instance.new("ViewportFrame")
	view.Name = "Avatar"
	view.BackgroundTransparency = 1
	view.AnchorPoint = Vector2.new(0.5, 0.5)
	view.Position = UDim2.new(0.5, 0, 0, 220)
	view.Size = UDim2.new(0, 420, 0, 420)
	view.Ambient = Color3.fromRGB(190, 186, 210)
	view.LightColor = Color3.fromRGB(255, 248, 236)
	view.LightDirection = Vector3.new(-0.4, -1, 0.6)
	view.Parent = canvas
	local viewScale = Instance.new("UIScale")
	viewScale.Scale = 0
	viewScale.Parent = view

	-- Una manita que saluda junto al personaje.
	local hand = Instance.new("TextLabel")
	hand.Name = "Hand"
	hand.BackgroundTransparency = 1
	hand.Text = "👋"
	hand.TextSize = 54
	hand.Font = UI.font.display
	hand.AnchorPoint = Vector2.new(0.5, 0.5)
	hand.Position = UDim2.new(0.5, 150, 0, 110)
	hand.Size = UDim2.new(0, 70, 0, 70)
	hand.TextTransparency = 1
	hand.Parent = canvas

	local title, letters = banner(canvas, "¡Hola, " .. player.DisplayName .. "!")
	title.Position = UDim2.new(0.5, 0, 0, 456)
	local titleScale = Instance.new("UIScale")
	titleScale.Scale = 0
	titleScale.Parent = title

	local subtitle = Instance.new("TextLabel")
	subtitle.Name = "Subtitle"
	subtitle.BackgroundTransparency = 1
	subtitle.Font = UI.font.display
	subtitle.Text = "Te damos la bienvenida a Mixing Line ♪"
	subtitle.TextSize = 22
	subtitle.TextColor3 = Color3.new(1, 1, 1)
	subtitle.TextTransparency = 1
	subtitle.AnchorPoint = Vector2.new(0.5, 0)
	subtitle.Position = UDim2.new(0.5, 0, 0, 512)
	subtitle.Size = UDim2.new(1, 0, 0, 28)
	subtitle.Parent = canvas
	local subEdge = Instance.new("UIStroke")
	subEdge.Color = Color3.fromRGB(60, 40, 100)
	subEdge.Thickness = 2
	subEdge.Transparency = 1
	subEdge.Parent = subtitle

	local closing = false
	local function close()
		if closing then
			return
		end
		closing = true
		tween(canvas, 0.35, { Position = UDim2.new(0.5, 0, 0.45, 0) }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		for _, d in ipairs(canvas:GetDescendants()) do
			if d:IsA("TextLabel") then
				tween(d, 0.3, { TextTransparency = 1 })
			elseif d:IsA("Frame") or d:IsA("TextButton") then
				tween(d, 0.3, { BackgroundTransparency = 1 })
			elseif d:IsA("ViewportFrame") then
				tween(d, 0.3, { ImageTransparency = 1 })
			elseif d:IsA("UIStroke") then
				tween(d, 0.3, { Transparency = 1 })
			end
		end
		tween(dim, 0.45, { BackgroundTransparency = 1 }).Completed:Wait()
		spin:Disconnect()
		gui:Destroy()
	end

	local go = UI.tile(canvas, {
		name = "Go", icon = "▶", text = "¡A jugar!", tint = "mint", layout = "row",
		width = UDim2.new(0, 220, 0, 66), radius = 24, textSize = 26, iconSize = 24, pulse = true,
		onClick = close,
	})
	go.AnchorPoint = Vector2.new(0.5, 0)
	go.Position = UDim2.new(0.5, 0, 0, 552)
	go.Visible = false
	dim.MouseButton1Click:Connect(close)

	confetti(gui, 46)
	if sounds and sounds.welcome then
		sounds.welcome:Play()
	end

	-- El personaje: aparece de un salto y saluda.
	task.spawn(function()
		local copy = Welcome.avatarCopy(player)
		if closing then
			return
		end
		if copy then
			local world = Instance.new("WorldModel")
			world.Parent = view
			copy:PivotTo(CFrame.new(0, 0, 0))
			copy.Parent = world
			local cf, size = copy:GetBoundingBox()
			local camera = Instance.new("Camera")
			camera.FieldOfView = 30
			local center = cf.Position + Vector3.new(0, size.Y * 0.06, 0)
			local distance = size.Y / (2 * math.tan(math.rad(15))) * 1.25
			-- El personaje mira a -Z: la camara se pone delante, un poco de lado.
			camera.CFrame = CFrame.lookAt(center + Vector3.new(distance * 0.22, size.Y * 0.08, -distance), center)
			camera.Parent = view
			view.CurrentCamera = camera
			local humanoid = copy:FindFirstChildOfClass("Humanoid")
			local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
			if animator then
				local animation = Instance.new("Animation")
				animation.AnimationId = humanoid.RigType == Enum.HumanoidRigType.R6 and Welcome.WAVE.R6 or Welcome.WAVE.R15
				local ok, track = pcall(function()
					return animator:LoadAnimation(animation)
				end)
				if ok and track then
					track.Looped = true
					track:Play(0.2)
				end
			end
		else
			-- Sin personaje a tiempo: tu cara, en grande.
			local face = Instance.new("ImageLabel")
			face.BackgroundTransparency = 1
			face.AnchorPoint = Vector2.new(0.5, 0.5)
			face.Position = UDim2.new(0.5, 0, 0.5, 0)
			face.Size = UDim2.new(0, 260, 0, 260)
			face.Parent = view
			pcall(function()
				face.Image = Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.AvatarBust, Enum.ThumbnailSize.Size420x420)
			end)
		end
		tween(viewScale, 0.6, { Scale = 1 }, Enum.EasingStyle.Back)
		tween(hand, 0.4, { TextTransparency = 0 })
		-- La manita se mece mientras dura.
		task.spawn(function()
			while hand.Parent and not closing do
				tween(hand, 0.3, { Rotation = 22 }, Enum.EasingStyle.Sine).Completed:Wait()
				tween(hand, 0.3, { Rotation = -14 }, Enum.EasingStyle.Sine).Completed:Wait()
			end
		end)
	end)

	-- El letrero, y sus letras una a una.
	task.wait(0.45)
	tween(titleScale, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
	task.wait(0.2)
	for _, letter in ipairs(letters) do
		if closing then
			break
		end
		tween(letter.label, 0.15, { TextTransparency = 0 })
		tween(letter.edge, 0.15, { Transparency = 0.2 })
		tween(letter.scale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
		task.wait(0.045)
	end
	tween(subtitle, 0.4, { TextTransparency = 0 })
	tween(subEdge, 0.4, { Transparency = 0.4 })
	task.wait(0.3)
	if not closing then
		go.Visible = true
		UI.pop(go, 0.3)
	end

	task.delay(Welcome.SECONDS, close)
end

return Welcome
