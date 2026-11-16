--[[
	Calibrate
	Calibrar el retraso del dispositivo (Perfil → "Calibrar ritmo"). Cada
	equipo tarda distinto en hacer sonar el audio (mas en movil y con
	audifonos Bluetooth): el jugador oye el golpe tarde y gira tarde. Aqui
	suena un metronomo, el jugador toca en cada golpe, y la mediana de lo
	tarde que toca es su retraso (settings.offset, en segundos). LineClient
	lo resta al girar: el giro cuenta en el instante en que el jugador
	CREYO que sonaba el golpe.

	Modulo aparte para no cargar a LineClient: build(gui, ctx) con
	ctx = { UI, clickSound, onDone(offset) }.
]]

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Calibrate = {}

Calibrate.BEAT = 0.6 -- 100 bpm
Calibrate.LEAD = 4 -- golpes para entrar en ritmo (no cuentan)
Calibrate.COUNT = 12 -- golpes en total
Calibrate.MAX = 0.3 -- mas de esto no es retraso: es no haber tocado al ritmo

--[[
	El retraso a partir de los toques y los golpes (instantes en el mismo
	reloj): para cada toque, lo que se aleja del golpe mas cercano; la
	mediana (un toque suelto muy malo no la mueve). Nunca negativo.
	nil si hay muy pocos toques.
]]
function Calibrate.offsetFrom(taps, beats)
	local diffs = {}
	for _, tap in ipairs(taps) do
		local best = nil
		for _, beat in ipairs(beats) do
			local d = tap - beat
			if not best or math.abs(d) < math.abs(best) then
				best = d
			end
		end
		if best and math.abs(best) <= Calibrate.MAX then
			table.insert(diffs, best)
		end
	end
	if #diffs < 4 then
		return nil
	end
	table.sort(diffs)
	local mid = #diffs / 2
	local median = #diffs % 2 == 1 and diffs[math.ceil(mid)] or (diffs[mid] + diffs[mid + 1]) / 2
	return math.clamp(median, 0, Calibrate.MAX)
end

function Calibrate.build(gui, ctx)
	local UI = ctx.UI
	local self = {}

	local panel = UI.panel(gui, { name = "Calibrate", size = UDim2.new(0, 420, 0, 0), anchor = Vector2.new(0.5, 0.5), position = UDim2.new(0.5, 0, 0.5, 0), padding = 18, paddingX = 22, radius = 22, transparency = 0, visible = false })
	panel.AutomaticSize = Enum.AutomaticSize.Y
	panel.ZIndex = 26
	UI.list(panel, 10)
	UI.text(panel, { text = "CALIBRAR RITMO", size = 24, font = UI.font.display, tone = "accent", order = 1, height = 30 })
	local info = UI.text(panel, { text = "", size = 14, font = UI.font.bold, tone = "inkSoft", order = 2, height = 54, wrap = true })
	local pad = UI.button(panel, { text = "Toca aquí en cada golpe", size = 20, font = UI.font.display, role = "primary", order = 3, height = 96, radius = 22 })
	local row = Instance.new("Frame")
	row.BackgroundTransparency = 1
	row.Size = UDim2.new(1, 0, 0, 40)
	row.LayoutOrder = 4
	row.Parent = panel
	UI.list(row, 8, true)
	local again = UI.button(row, { text = "Otra vez", size = 14, order = 1, width = UDim2.new(1 / 3, -6, 1, 0), radius = 14 })
	local reset = UI.button(row, { text = "Sin retraso", size = 14, order = 2, width = UDim2.new(1 / 3, -6, 1, 0), radius = 14 })
	local close = UI.button(row, { text = "Cerrar", size = 14, order = 3, width = UDim2.new(1 / 3, -6, 1, 0), radius = 14, role = "ghost" })

	local click = Instance.new("Sound")
	click.SoundId = ctx.clickSound
	click.Volume = 0.8
	click.Parent = panel

	local session = nil
	local inputConn = nil

	local function tap()
		if session and session.running then
			table.insert(session.taps, os.clock())
			UI.pop(pad, 0.94)
		end
	end

	local function run()
		session = { taps = {}, beats = {}, running = true }
		local s = session
		info.Text = "Escucha y toca el botón (o Espacio) justo en cada golpe. Los primeros 4 son para entrar en ritmo."
		local start = os.clock() + 0.8
		task.spawn(function()
			for i = 1, Calibrate.COUNT do
				local at = start + (i - 1) * Calibrate.BEAT
				while os.clock() < at do
					if session ~= s then
						return
					end
					RunService.Heartbeat:Wait()
				end
				click:Play()
				if i > Calibrate.LEAD then
					table.insert(s.beats, at)
				end
				pad.Text = i <= Calibrate.LEAD and string.format("Prepárate… %d", Calibrate.LEAD - i + 1) or string.format("¡Toca! %d / %d", i - Calibrate.LEAD, Calibrate.COUNT - Calibrate.LEAD)
			end
			task.wait(Calibrate.BEAT)
			if session ~= s then
				return
			end
			s.running = false
			-- Solo cuentan los toques desde el primer golpe que cuenta.
			local taps = {}
			for _, t in ipairs(s.taps) do
				if t >= s.beats[1] - Calibrate.MAX then
					table.insert(taps, t)
				end
			end
			local offset = Calibrate.offsetFrom(taps, s.beats)
			if offset then
				info.Text = string.format("Tu retraso: %d ms. Ya está aplicado: tus giros cuentan cuando de verdad sonó el golpe.", math.floor(offset * 1000 + 0.5))
				ctx.onDone(offset)
			else
				info.Text = "No hubo suficientes toques al ritmo. Pulsa \"Otra vez\"."
			end
			pad.Text = "Toca aquí en cada golpe"
		end)
	end

	pad.MouseButton1Down:Connect(tap)
	again.MouseButton1Click:Connect(run)
	reset.MouseButton1Click:Connect(function()
		session = nil
		ctx.onDone(0)
		info.Text = "Sin retraso (0 ms)."
	end)

	function self.open()
		panel.Visible = true
		UI.pop(panel, 1.06)
		if not inputConn then
			inputConn = UserInputService.InputBegan:Connect(function(input, processed)
				if not processed and input.KeyCode == Enum.KeyCode.Space then
					tap()
				end
			end)
		end
		run()
	end

	function self.close()
		session = nil
		panel.Visible = false
		if inputConn then
			inputConn:Disconnect()
			inputConn = nil
		end
	end
	close.MouseButton1Click:Connect(self.close)

	function self.isOpen()
		return panel.Visible
	end
	-- (16/11/2026) el marco, para que el menú v3 lo saque a su capa
	self.panel = panel

	return self
end

return Calibrate
