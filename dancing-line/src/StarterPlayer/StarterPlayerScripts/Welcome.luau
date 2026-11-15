--[[
	LA BIENVENIDA

	(15/11/2026) El dueño: "cuando sale tu nombre grande en la pantalla se
	me hace innecesario, no agrega nada; mejor un efecto en pantalla no tan
	abusivo para cuando ya entres". Antes (03/11/2026) era una entrada de
	cine: franjas negras, "B I E N V E N I D O" y tu nombre en letras
	enormes durante 4,5 s.

	Ahora es un detalle de dos segundos que no tapa nada ni pide tocar:
	  - una luz cálida de oro se enciende en los bordes de la pantalla y se
	    apaga despacio (como al entrar en la cabaña con la fogata);
	  - abajo, la línea coral traza un zigzag corto, late una vez en la
	    punta y se desvanece.
	Una vez por sesión, cuando se retira la pantalla de carga (LineClient
	espera el atributo LoadingDone). Se puede jugar mientras tanto.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Welcome = {}
Welcome.SECONDS = 2.2

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end
local GOLD = rgb(226, 176, 74)
local LINE = rgb(232, 87, 74)

local function tween(object, seconds, goal, style, direction)
	local t = TweenService:Create(object, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out), goal)
	t:Play()
	return t
end

local function frame(parent, props)
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	f.BackgroundColor3 = props.color or GOLD
	f.BackgroundTransparency = props.alpha or 0
	f.Size = props.size or UDim2.new(1, 0, 1, 0)
	f.Position = props.pos or UDim2.new(0, 0, 0, 0)
	f.AnchorPoint = props.anchor or Vector2.zero
	f.ZIndex = props.z or 1
	f.Name = props.name or "Frame"
	f.Active = false
	if props.radius then
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, props.radius)
		c.Parent = f
	end
	f.Parent = parent
	return f
end

-- El nombre a mostrar (el de Roblox si no hay otro), sin pasarse de largo.
-- (ya no sale en pantalla; lo usan otras partes)
function Welcome.nameOf(player)
	local name = (player and (player.DisplayName ~= "" and player.DisplayName or player.Name)) or "jugador"
	if utf8.len(name) and utf8.len(name) > 18 then
		name = string.sub(name, 1, utf8.offset(name, 18) - 1) .. "…"
	end
	return string.upper(name)
end

function Welcome.show(playerGui, sounds)
	local _ = Players
	local gui = Instance.new("ScreenGui")
	gui.Name = "Welcome"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 90
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = playerGui

	-- La luz de oro en los bordes: dos capas (de lado a lado y de arriba
	-- abajo), claras en el borde y vacías en el centro.
	local glows = {}
	for _, rotation in ipairs({ 0, 90 }) do
		local g = frame(gui, { name = "Glow", alpha = 1, z = 1 })
		local grad = Instance.new("UIGradient")
		grad.Rotation = rotation
		grad.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.55),
			NumberSequenceKeypoint.new(0.18, 0.92),
			NumberSequenceKeypoint.new(0.5, 1),
			NumberSequenceKeypoint.new(0.82, 0.92),
			NumberSequenceKeypoint.new(1, 0.55),
		})
		grad.Parent = g
		table.insert(glows, g)
	end

	-- La línea, abajo al centro (encima del botón JUGAR), en un lienzo que
	-- se escala.
	local W, H = 520, 80
	local center = frame(gui, { name = "Line", alpha = 1, size = UDim2.new(0, W, 0, H), pos = UDim2.new(0.5, 0, 0.76, 0), anchor = Vector2.new(0.5, 0.5), z = 2 })
	local scale = Instance.new("UIScale")
	scale.Parent = center
	local function fit()
		local s = gui.AbsoluteSize
		if s.X > 0 then
			scale.Scale = math.clamp(s.X / 1400, 0.5, 1.2)
		end
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	fit()
	local PATH = { Vector2.new(30, 50), Vector2.new(150, 50), Vector2.new(175, 30), Vector2.new(345, 30), Vector2.new(370, 50), Vector2.new(490, 50) }
	local segs = {}
	for i = 1, #PATH - 1 do
		segs[i] = frame(center, { name = "Seg", color = LINE, size = UDim2.new(0, 0, 0, 5), anchor = Vector2.new(0.5, 0.5), z = 2, radius = 2 })
		segs[i].Visible = false
	end
	local head = frame(center, { name = "Head", color = LINE, size = UDim2.new(0, 11, 0, 11), anchor = Vector2.new(0.5, 0.5), pos = UDim2.new(0, PATH[1].X, 0, PATH[1].Y), z = 3, radius = 2 })
	head.BackgroundTransparency = 1

	task.spawn(function()
		if sounds and sounds.welcome then
			pcall(function()
				sounds.welcome.Volume = math.min(sounds.welcome.Volume, 0.35)
				sounds.welcome:Play()
			end)
		end
		for _, g in ipairs(glows) do
			tween(g, 0.45, { BackgroundTransparency = 0.25 })
		end
		task.wait(0.25)
		-- la línea se traza
		head.BackgroundTransparency = 0
		local total, lens = 0, {}
		for i = 1, #PATH - 1 do
			lens[i] = (PATH[i + 1] - PATH[i]).Magnitude
			total += lens[i]
		end
		local t0, DRAW = os.clock(), 0.8
		while gui.Parent do
			local d = math.clamp((os.clock() - t0) / DRAW, 0, 1)
			d = 1 - (1 - d) ^ 3
			local dist, acc, at = d * total, 0, PATH[1]
			for i, seg in ipairs(segs) do
				local a, b = PATH[i], PATH[i + 1]
				local along = math.clamp(dist - acc, 0, lens[i])
				seg.Visible = along > 0
				if along > 0 then
					local p = a:Lerp(b, along / lens[i])
					local mid, dv = (a + p) / 2, p - a
					seg.Size = UDim2.new(0, dv.Magnitude + 5, 0, 5)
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
		-- un latido en la punta
		local ring = frame(center, { name = "Pulse", alpha = 1, size = UDim2.new(0, 11, 0, 11), pos = head.Position, anchor = Vector2.new(0.5, 0.5), z = 2, radius = 3 })
		local s = Instance.new("UIStroke")
		s.Color = LINE
		s.Thickness = 2
		s.Parent = ring
		tween(ring, 0.6, { Size = UDim2.new(0, 46, 0, 46) })
		tween(s, 0.6, { Transparency = 1 })
		-- y todo se apaga despacio
		for _, g in ipairs(glows) do
			tween(g, 1.1, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine)
		end
		for _, f in ipairs(center:GetChildren()) do
			if f:IsA("Frame") and f ~= ring then
				tween(f, 0.9, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine)
			end
		end
		task.wait(1.2)
		gui:Destroy()
	end)
	return gui
end

return Welcome
