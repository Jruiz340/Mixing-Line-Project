--[[
	LA BIENVENIDA (rehecha el 03/11/2026, el gran rediseño)

	Antes tu avatar saludaba con la mano sobre confeti pastel; el dueño la
	quería "más cool, acorde al juego". Ahora es una entrada de cine, como
	el comienzo de un concierto:
	  - entran dos franjas negras arriba y abajo (formato de cine) y la
	    pantalla se oscurece un poco hacia los bordes;
	  - "B I E N V E N I D O" en latón, y tu nombre en letras grandes crema
	    que se descubren de izquierda a derecha;
	  - debajo, la línea coral traza su zigzag y en la punta laten tres
	    pulsos al ritmo del sonido (un remate acústico, no infantil);
	  - a los ~4,5 s (o al tocar) todo se desvanece y las franjas se van.
	Una vez por sesión, cuando se retira la pantalla de carga (LineClient
	espera el atributo LoadingDone).
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Welcome = {}
Welcome.SECONDS = 4.5

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end
local CREAM = rgb(242, 234, 216)
local BRASS = rgb(217, 164, 65)
local LINE = rgb(232, 87, 74)
local INK = rgb(8, 8, 12)
local TITLE_FONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy)
local BOLD_FONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)

local function tween(object, seconds, goal, style, direction)
	local t = TweenService:Create(object, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out), goal)
	t:Play()
	return t
end

local function frame(parent, props)
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	f.BackgroundColor3 = props.color or INK
	f.BackgroundTransparency = props.alpha or 0
	f.Size = props.size or UDim2.new(1, 0, 1, 0)
	f.Position = props.pos or UDim2.new(0, 0, 0, 0)
	f.AnchorPoint = props.anchor or Vector2.zero
	f.Rotation = props.rotation or 0
	f.ZIndex = props.z or 1
	f.Name = props.name or "Frame"
	if props.radius then
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, props.radius)
		c.Parent = f
	end
	f.Parent = parent
	return f
end

local function spaced(s)
	local out = {}
	for _, cp in utf8.codes(s) do
		table.insert(out, utf8.char(cp))
	end
	return table.concat(out, " ")
end

-- El nombre a mostrar (el de Roblox si no hay otro), sin pasarse de largo.
function Welcome.nameOf(player)
	local name = (player and (player.DisplayName ~= "" and player.DisplayName or player.Name)) or "jugador"
	if utf8.len(name) and utf8.len(name) > 18 then
		name = string.sub(name, 1, utf8.offset(name, 18) - 1) .. "…"
	end
	return string.upper(name)
end

function Welcome.show(playerGui, sounds)
	local player = Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name = "Welcome"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 90
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = playerGui

	-- El oscurecido hacia los bordes.
	local shade = frame(gui, { name = "Shade", alpha = 1, z = 1 })
	local vignette = Instance.new("UIGradient")
	vignette.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(0.5, 0.75), NumberSequenceKeypoint.new(1, 0.35),
	})
	vignette.Parent = shade

	-- Las franjas de cine.
	local top = frame(gui, { name = "BarTop", size = UDim2.new(1, 0, 0.12, 0), pos = UDim2.new(0, 0, -0.12, 0), z = 3 })
	local bottom = frame(gui, { name = "BarBottom", size = UDim2.new(1, 0, 0.12, 0), pos = UDim2.new(0, 0, 1, 0), z = 3 })

	-- El centro, en un lienzo que se escala.
	local W, H = 900, 300
	local center = frame(gui, { name = "Center", alpha = 1, size = UDim2.new(0, W, 0, H), pos = UDim2.new(0.5, 0, 0.5, 0), anchor = Vector2.new(0.5, 0.5), z = 4 })
	local scale = Instance.new("UIScale")
	scale.Parent = center
	local function fit()
		local s = gui.AbsoluteSize
		if s.X > 0 then
			scale.Scale = math.clamp(math.min(s.X / (W + 80), s.Y / (H + 200)), 0.4, 1.4)
		end
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()

	local hello = Instance.new("TextLabel")
	hello.Name = "Hello"
	hello.BackgroundTransparency = 1
	hello.FontFace = BOLD_FONT
	hello.Text = spaced("BIENVENIDO")
	hello.TextSize = 20
	hello.TextColor3 = BRASS
	hello.TextTransparency = 1
	hello.Size = UDim2.new(1, 0, 0, 26)
	hello.Position = UDim2.new(0, 0, 0, 40)
	hello.ZIndex = 5
	hello.Parent = center

	-- El nombre se descubre con una "ventana" que se ensancha desde el centro.
	local reveal = frame(center, { name = "Reveal", alpha = 1, size = UDim2.new(0, 0, 0, 110), pos = UDim2.new(0.5, 0, 0, 74), anchor = Vector2.new(0.5, 0), z = 5 })
	reveal.ClipsDescendants = true
	local name = Instance.new("TextLabel")
	name.Name = "Name"
	name.BackgroundTransparency = 1
	name.FontFace = TITLE_FONT
	name.Text = Welcome.nameOf(player)
	name.TextSize = 84
	name.TextColor3 = CREAM
	name.Size = UDim2.new(0, W, 1, 0)
	name.Position = UDim2.new(0.5, 0, 0, 0)
	name.AnchorPoint = Vector2.new(0.5, 0)
	name.ZIndex = 6
	name.Parent = reveal
	local nameStroke = Instance.new("UIStroke")
	nameStroke.Color = BRASS
	nameStroke.Thickness = 2
	nameStroke.Parent = name

	-- La línea que traza su zigzag bajo el nombre, y su punta.
	local PATH = { Vector2.new(170, 220), Vector2.new(330, 220), Vector2.new(360, 240), Vector2.new(540, 240), Vector2.new(570, 220), Vector2.new(730, 220) }
	local segs = {}
	for i = 1, #PATH - 1 do
		segs[i] = frame(center, { name = "Seg", color = LINE, size = UDim2.new(0, 0, 0, 7), anchor = Vector2.new(0.5, 0.5), z = 5, radius = 3 })
		segs[i].Visible = false
	end
	local head = frame(center, { name = "Head", color = LINE, size = UDim2.new(0, 16, 0, 16), anchor = Vector2.new(0.5, 0.5), pos = UDim2.new(0, PATH[1].X, 0, PATH[1].Y), z = 6, radius = 2 })
	head.BackgroundTransparency = 1

	local closing = false
	local function close()
		if closing then
			return
		end
		closing = true
		for _, l in ipairs({ hello, name }) do
			tween(l, 0.4, { TextTransparency = 1 })
		end
		tween(nameStroke, 0.4, { Transparency = 1 })
		for _, f in ipairs(center:GetDescendants()) do
			if f:IsA("Frame") and f.Name ~= "Reveal" then
				tween(f, 0.4, { BackgroundTransparency = 1 })
			end
		end
		tween(shade, 0.6, { BackgroundTransparency = 1 })
		tween(top, 0.6, { Position = UDim2.new(0, 0, -0.12, 0) }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
		tween(bottom, 0.6, { Position = UDim2.new(0, 0, 1, 0) }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
		task.delay(0.7, function()
			gui:Destroy()
		end)
	end

	local tapConn = UserInputService.InputBegan:Connect(function(input)
		local kind = input.UserInputType
		if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.Keyboard
			or (kind == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.ButtonA) then
			close()
		end
	end)
	gui.Destroying:Connect(function()
		tapConn:Disconnect()
	end)

	-- La secuencia.
	task.spawn(function()
		if sounds and sounds.welcome then
			pcall(function()
				sounds.welcome:Play()
			end)
		end
		tween(shade, 0.5, { BackgroundTransparency = 0 })
		tween(top, 0.55, { Position = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Quart)
		tween(bottom, 0.55, { Position = UDim2.new(0, 0, 0.88, 0) }, Enum.EasingStyle.Quart)
		task.wait(0.3)
		tween(hello, 0.6, { TextTransparency = 0 })
		tween(reveal, 0.9, { Size = UDim2.new(0, W, 0, 110) }, Enum.EasingStyle.Quart)
		task.wait(0.35)
		-- la línea se traza
		head.BackgroundTransparency = 0
		local total = 0
		local lens = {}
		for i = 1, #PATH - 1 do
			lens[i] = (PATH[i + 1] - PATH[i]).Magnitude
			total += lens[i]
		end
		local t0 = os.clock()
		local DRAW = 0.9
		while not closing do
			local d = math.clamp((os.clock() - t0) / DRAW, 0, 1)
			d = 1 - (1 - d) ^ 3
			local dist = d * total
			local acc = 0
			local at = PATH[1]
			for i, seg in ipairs(segs) do
				local a, b = PATH[i], PATH[i + 1]
				local along = math.clamp(dist - acc, 0, lens[i])
				seg.Visible = along > 0
				if along > 0 then
					local p = a:Lerp(b, along / lens[i])
					local mid = (a + p) / 2
					local dv = p - a
					seg.Size = UDim2.new(0, dv.Magnitude + 7, 0, 7)
					seg.Position = UDim2.new(0, mid.X, 0, mid.Y)
					seg.Rotation = math.deg(math.atan2(dv.Y, dv.X))
					at = p
				end
				acc += lens[i]
			end
			head.Position = UDim2.new(0, at.X, 0, at.Y)
			if d >= 1 then
				break
			end
			task.wait()
		end
		-- tres pulsos en la punta, al ritmo
		for _ = 1, 3 do
			if closing then
				break
			end
			local ring = frame(center, { name = "Pulse", alpha = 1, size = UDim2.new(0, 16, 0, 16), pos = head.Position, anchor = Vector2.new(0.5, 0.5), z = 5, radius = 4 })
			local s = Instance.new("UIStroke")
			s.Color = LINE
			s.Thickness = 2
			s.Parent = ring
			tween(ring, 0.6, { Size = UDim2.new(0, 70, 0, 70) })
			tween(s, 0.6, { Transparency = 1 })
			tween(head, 0.08, { Size = UDim2.new(0, 22, 0, 22) }).Completed:Connect(function()
				tween(head, 0.2, { Size = UDim2.new(0, 16, 0, 16) })
			end)
			task.wait(0.48)
		end
		task.wait(math.max(0, Welcome.SECONDS - 2.8))
		close()
	end)
	return gui
end

return Welcome
