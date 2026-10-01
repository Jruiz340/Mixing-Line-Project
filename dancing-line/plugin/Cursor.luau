--[[
	Cursor
	La pestana "Tiempo": un cursor que recorre la cancion. Dice en que
	segundo estas, en que beat, y pone un marcador donde esta la linea en
	ese instante. Se puede escuchar la cancion desde ahi y ver el marcador
	moverse con ella, o mirar desde donde estaria la camara del juego.

	El tiempo del cursor lo usan las demas pestanas ("= tiempo del cursor")
	para no escribir segundos a mano.
]]

local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local State = require(script.Parent.State)
local Widgets = require(script.Parent.Widgets)

local Cursor = {}

local LOOK_DIR = Vector3.new(1, 0, 1).Unit

local marker = nil
local sound = nil
local playing = false
local followCamera = false

local function ensureMarker()
	if marker and marker.Parent then
		return marker
	end
	marker = Instance.new("Part")
	marker.Name = "DL_Cursor"
	marker.Anchored = true
	marker.CanCollide = false
	marker.Material = Enum.Material.Neon
	marker.Color = Color3.fromRGB(255, 255, 255)
	marker.Size = Vector3.new(2.8, 2.8, 2.8)
	marker.Parent = workspace
	local light = Instance.new("PointLight")
	light.Brightness = 2
	light.Range = 14
	light.Color = Color3.fromRGB(110, 232, 255)
	light.Parent = marker
	return marker
end

function Cursor.clear()
	if marker then
		marker:Destroy()
		marker = nil
	end
	Cursor.stop()
end

-- La camara del juego en t: el mismo offset y mirada que usa el cliente.
function Cursor.gameCameraAt(t)
	local level, _, _, mods = State.level()
	if not level then
		return nil
	end
	local pos = State.positionAt(t)
	local head = Vector3.new(pos.X, mods.Config.lineHeight / 2, pos.Z)
	local offset = mods.World.isField(level) and mods.Config.fieldCameraOffset or mods.Config.cameraOffset
	return CFrame.lookAt(head + offset, head + LOOK_DIR * mods.Config.cameraLookAhead), mods.Config.cameraFov
end

function Cursor.place(t)
	local level, _, _, mods = State.level()
	if not level then
		return
	end
	local pos = State.positionAt(t)
	local m = ensureMarker()
	local surface = mods.World.isField(level) and mods.PathBuilder.FIELD_ROUTE_HEIGHT or 0
	m.CFrame = CFrame.new(pos.X, surface + mods.Config.lineHeight / 2, pos.Z)
	if followCamera then
		local cf, fov = Cursor.gameCameraAt(t)
		if cf then
			workspace.CurrentCamera.CFrame = cf
			workspace.CurrentCamera.FieldOfView = fov
		end
	end
end

function Cursor.stop()
	playing = false
	if sound then
		sound:Stop()
	end
end

-- Reproduce la cancion del nivel desde t y mueve el cursor con ella.
function Cursor.play(t, seconds, onTick)
	local level = State.level()
	if not level then
		return
	end
	if not sound then
		sound = Instance.new("Sound")
		sound.Name = "DL_Preview"
		sound.Volume = 0.6
		sound.Parent = SoundService
	end
	Cursor.stop()
	sound.SoundId = level.audioId
	sound.TimePosition = t
	sound:Play()
	playing = true
	local t0 = os.clock()
	task.spawn(function()
		while playing and sound.IsPlaying and os.clock() - t0 < (seconds or 10) do
			local now = sound.TimePosition
			State.set("time", now)
			Cursor.place(now)
			if onTick then
				onTick(now)
			end
			RunService.Heartbeat:Wait()
		end
		if playing then
			Cursor.stop()
		end
	end)
end

function Cursor.tab(parent)
	local col = Widgets.column(parent, 8, 10)
	Widgets.title(col, "Cursor de tiempo")
	Widgets.hint(col, "Arrastra o escribe el segundo. El cubo blanco es donde esta la linea en ese instante; las demas pestanas pueden tomar este tiempo.")

	local readout = Widgets.label(col, "t = 0.00 s", { bold = true, size = 15 })
	local detail = Widgets.label(col, "", { color = Widgets.color.inkDim, size = 12, wrap = true })

	-- El deslizador: una pista con un boton que se arrastra.
	local track = Instance.new("TextButton")
	track.Text = ""
	track.AutoButtonColor = false
	track.BorderSizePixel = 0
	track.BackgroundColor3 = Widgets.color.panel
	track.Size = UDim2.new(1, 0, 0, 22)
	track.Parent = col
	local fill = Instance.new("Frame")
	fill.BorderSizePixel = 0
	fill.BackgroundColor3 = Widgets.color.accent
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.Parent = track

	local box
	local function paint()
		local t = State.time
		local duration = math.max(State.duration(), 0.01)
		fill.Size = UDim2.new(math.clamp(t / duration, 0, 1), 0, 1, 0)
		readout.Text = string.format("t = %.2f s", t)
		local beat, offset = State.beat()
		local level, times = State.level()
		local parts = {}
		if beat then
			table.insert(parts, string.format("beat %d", math.floor((t - offset) / beat) + 1))
		end
		if level then
			local next = nil
			for i, tt in ipairs(times) do
				if tt >= t then
					next = i
					break
				end
			end
			if next then
				table.insert(parts, string.format("giro #%d en %.2f s", next, times[next] - t))
			else
				table.insert(parts, "despues del ultimo giro")
			end
		end
		detail.Text = table.concat(parts, "  ·  ")
		if box and not box:IsFocused() then
			box.Text = string.format("%.2f", t)
		end
	end

	local function setTime(t)
		t = math.clamp(t, 0, State.duration())
		State.set("time", t)
		Cursor.place(t)
		paint()
	end

	local dragging = false
	local function fromX(x)
		local rel = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		setTime(rel * State.duration())
	end
	track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			Cursor.stop()
			fromX(input.Position.X)
		end
	end)
	track.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)
	track.InputChanged:Connect(function(input)
		if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
			fromX(input.Position.X)
		end
	end)

	local row = Widgets.row(col, 6, 30)
	Widgets.label(row, "Segundo", { width = UDim2.new(0, 60, 1, 0) })
	box = Widgets.textBox(row, "0.00", { width = UDim2.new(0, 90, 1, 0), text = "0.00" })
	box.FocusLost:Connect(function()
		local n = tonumber(box.Text)
		if n then
			setTime(n)
		else
			paint()
		end
	end)
	Widgets.button(row, "Pegar al beat", function()
		setTime(State.snap(State.time))
	end, { width = UDim2.new(1, -162, 1, 0), size = 12 })

	local steps = Widgets.row(col, 4, 28)
	for _, step in ipairs({ { "-1 s", -1 }, { "-beat", "beat-" }, { "+beat", "beat+" }, { "+1 s", 1 } }) do
		Widgets.button(steps, step[1], function()
			local beat = State.beat() or 0.5
			local delta = step[2] == "beat-" and -beat or (step[2] == "beat+" and beat or step[2])
			setTime(State.time + delta)
		end, { width = UDim2.new(0.25, -3, 1, 0), size = 12 })
	end

	Widgets.separator(col)
	local play = Widgets.row(col, 6, 32)
	Widgets.button(play, "▶ Escuchar desde aqui (10 s)", function()
		Cursor.play(State.time, 10, paint)
	end, { width = UDim2.new(0.7, -3, 1, 0), primary = true })
	Widgets.button(play, "■ Parar", function()
		Cursor.stop()
		paint()
	end, { width = UDim2.new(0.3, -3, 1, 0) })

	Widgets.toggle(col, "La camara de Studio sigue al cursor (vista del juego)", false, function(v)
		followCamera = v
		Cursor.place(State.time)
	end)
	Widgets.button(col, "Mirar desde la camara del juego ahora", function()
		local cf, fov = Cursor.gameCameraAt(State.time)
		if cf then
			workspace.CurrentCamera.CFrame = cf
			workspace.CurrentCamera.FieldOfView = fov
		end
	end, { height = 28, size = 12 })
	Widgets.button(col, "Quitar el cursor del Workspace", function()
		Cursor.clear()
	end, { height = 26, size = 12 })

	State.onChange(function(field)
		if field == "levelId" then
			paint()
		elseif field == "time" then
			paint()
		end
	end)
	paint()
end

return Cursor
