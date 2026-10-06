--[[
	EL PANEL REVISAR (06/10/2026): solo para el dueño (Config.editors), con
	el boton "📋 Revisar" del lobby. Las reglas estan en Submissions y el
	trabajo de verdad en EditorService (ReviewList, ReviewDecide): aqui solo
	se ensena y se pide.

	Tres pestanas:
	  📨 Enviados   la cola, del mas viejo al mas nuevo. En cada nivel:
	                Jugar (lo abre como cualquier nivel del editor), las
	                ESTRELLAS (1 a 5), la DIFICULTAD final (llega marcada la
	                del autor), el MUNDO donde ira, "Diario" (si entra al
	                desafio diario), una nota para el autor, y Aceptar
	                (pasa a oficial) o Rechazar.
	  ⭐ Oficiales  los oficiales: marcar o quitar "Diario" y cambiar sus
	                estrellas. Si ninguno es Diario, el desafio usa todos.
	  🗂️ Decididos  las ultimas decisiones, para acordarse.
	Se cierra con la X, Esc o B.
]]

local UserInputService = game:GetService("UserInputService")

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Submissions = require(Modules:WaitForChild("Submissions"))
local Lobby = require(Modules:WaitForChild("Lobby"))

local ReviewPanel = {}

local W, H = 1060, 680
local BG = Color3.fromRGB(24, 30, 52)
local CARD = Color3.fromRGB(38, 46, 76)
local INK = Color3.fromRGB(255, 255, 255)
local INK_SOFT = Color3.fromRGB(190, 200, 230)
local WARN = Color3.fromRGB(255, 196, 92)

local TABS = {
	{ id = "pending", icon = "📨", text = "Enviados", tint = "sky" },
	{ id = "officials", icon = "⭐", text = "Oficiales", tint = "butter" },
	{ id = "done", icon = "🗂️", text = "Decididos", tint = "lilac" },
}

local function label(parent, text, size, color, order, height)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamBold
	l.Text = text
	l.TextSize = size
	l.TextColor3 = color or INK
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextWrapped = true
	l.Size = UDim2.new(1, 0, 0, height or size + 6)
	l.LayoutOrder = order or 0
	l.Parent = parent
	return l
end

local function row(parent, order, height)
	local f = Instance.new("Frame")
	f.BackgroundTransparency = 1
	f.Size = UDim2.new(1, 0, 0, height or 34)
	f.LayoutOrder = order
	f.Parent = parent
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.Padding = UDim.new(0, 6)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = f
	return f
end

-- Una opcion de un grupo: brilla con borde blanco cuando esta elegida.
local function setOn(button, on)
	button.BackgroundTransparency = on and 0 or 0.6
	local stroke = button:FindFirstChild("OnStroke")
	if not stroke then
		stroke = Instance.new("UIStroke")
		stroke.Name = "OnStroke"
		stroke.Color = INK
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Parent = button
	end
	stroke.Thickness = on and 3 or 0
	stroke.Transparency = on and 0 or 1
end

local function clock(seconds)
	seconds = math.max(0, math.floor(tonumber(seconds) or 0))
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

local function worldName(id)
	for _, w in ipairs(Lobby.WORLDS) do
		if w.id == id then
			return w.label
		end
	end
	return id or "?"
end

--[[
	ctx: { UI, LevelData, play(id, level), toast(text) }
]]
function ReviewPanel.build(gui, ctx)
	local UI = ctx.UI
	local remotes = Modules:WaitForChild("Remotes")
	local self: any = { tab = "pending", data = nil }

	local overlay = Instance.new("Frame")
	overlay.Name = "ReviewPanel"
	overlay.Size = UDim2.new(1, 0, 1, 0)
	overlay.BackgroundColor3 = Color3.new(0, 0, 0)
	overlay.BackgroundTransparency = 0.35
	overlay.BorderSizePixel = 0
	overlay.Visible = false
	overlay.ZIndex = 25
	overlay.Parent = gui

	local canvas = Instance.new("Frame")
	canvas.AnchorPoint = Vector2.new(0.5, 0.5)
	canvas.Position = UDim2.new(0.5, 0, 0.5, 0)
	canvas.Size = UDim2.new(0, W, 0, H)
	canvas.BackgroundColor3 = BG
	canvas.BorderSizePixel = 0
	canvas.Parent = overlay
	UI.corner(canvas, 26)
	UI.stroke(canvas, Color3.fromRGB(110, 130, 200), 3, 0.2)
	local scale = Instance.new("UIScale")
	scale.Name = "Fit"
	scale.Parent = canvas
	local function fit()
		local size = overlay.AbsoluteSize
		if size.X > 0 then
			local value = math.clamp(math.min(size.X / (W + 40), size.Y / (H + 40)), 0.4, 1.3)
			scale:SetAttribute("Base", value)
			scale.Scale = value
		end
	end
	overlay:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)

	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Font = UI.font.display
	title.Text = "📋 REVISAR NIVELES"
	title.TextSize = 34
	title.TextColor3 = INK
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Position = UDim2.new(0, 28, 0, 18)
	title.Size = UDim2.new(0, 600, 0, 42)
	title.Parent = canvas
	local status = Instance.new("TextLabel")
	status.BackgroundTransparency = 1
	status.Font = Enum.Font.GothamBold
	status.Text = "Los niveles que te envían los jugadores."
	status.TextSize = 15
	status.TextColor3 = INK_SOFT
	status.TextXAlignment = Enum.TextXAlignment.Left
	status.Position = UDim2.new(0, 30, 0, 62)
	status.Size = UDim2.new(0, 760, 0, 20)
	status.Parent = canvas
	local function setStatus(text, color)
		status.Text = text
		status.TextColor3 = color or INK_SOFT
	end

	local close = UI.tile(canvas, { name = "Close", icon = "✕", iconSize = 26, tint = "coral", width = UDim2.new(0, 56, 0, 58), radius = 28, shine = false })
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.new(1, -22, 0, 16)

	-- Las pestanas, en fila bajo el titulo.
	local tabsRow = row(canvas, 0, 48)
	tabsRow.Position = UDim2.new(0, 28, 0, 94)
	tabsRow.Size = UDim2.new(1, -56, 0, 48)
	local tabButtons = {}

	local list = Instance.new("ScrollingFrame")
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.Position = UDim2.new(0, 28, 0, 154)
	list.Size = UDim2.new(1, -56, 1, -172)
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.new()
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.ScrollBarThickness = 6
	list.ScrollBarImageColor3 = Color3.fromRGB(150, 170, 240)
	list.Parent = canvas
	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 10)
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Parent = list

	local render

	local function card(order)
		local c = Instance.new("Frame")
		c.BackgroundColor3 = CARD
		c.BorderSizePixel = 0
		c.Size = UDim2.new(1, -10, 0, 0)
		c.AutomaticSize = Enum.AutomaticSize.Y
		c.LayoutOrder = order
		c.Parent = list
		UI.corner(c, 16)
		local pad = Instance.new("UIPadding")
		pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 12), UDim.new(0, 12)
		pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 16), UDim.new(0, 16)
		pad.Parent = c
		local layout = Instance.new("UIListLayout")
		layout.Padding = UDim.new(0, 6)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = c
		return c
	end

	local function chip(parent, text, tint, order, width, onClick)
		return UI.button(parent, {
			name = "Chip", text = text, size = 14, order = order, radius = 10, tint = tint,
			width = UDim2.new(0, width or 110, 1, 0), onClick = onClick,
		})
	end

	-- Una fila de opciones donde solo una va elegida. Devuelve get().
	local function choices(parent, order, caption, options, initial)
		local r = row(parent, order, 32)
		local cap = label(r, caption, 14, INK_SOFT, 0, 32)
		cap.Size = UDim2.new(0, 110, 1, 0)
		local value = initial
		local buttons = {}
		for i, o in ipairs(options) do
			buttons[o.id] = chip(r, o.text, o.tint, i, o.width, function()
				value = o.id
				for id, b in pairs(buttons) do
					setOn(b, id == value)
				end
			end)
		end
		for id, b in pairs(buttons) do
			setOn(b, id == value)
		end
		return function()
			return value
		end
	end

	local function difficultyOptions()
		local out = {}
		for _, d in ipairs(Submissions.DIFFICULTIES) do
			table.insert(out, { id = d.id, text = d.icon .. " " .. d.text, tint = d.tint, width = 118 })
		end
		return out
	end

	local function starOptions()
		local out = {}
		for i = 1, 5 do
			table.insert(out, { id = i, text = string.rep("★", i), tint = "butter", width = 30 + i * 16 })
		end
		return out
	end

	local function decide(id, decision, okText)
		setStatus("Guardando...")
		local ok, result = pcall(function()
			return remotes:WaitForChild("ReviewDecide"):InvokeServer(id, decision)
		end)
		if ok and typeof(result) == "table" and result.ok then
			setStatus(okText, Color3.fromRGB(140, 240, 170))
			self.fetch()
		else
			setStatus((ok and typeof(result) == "table" and result.error) or "No se pudo.", Color3.fromRGB(255, 120, 130))
		end
	end

	local function playLevel(id, name)
		setStatus("Cargando " .. (name or "el nivel") .. "...")
		local ok, data = pcall(function()
			return remotes:WaitForChild("EditorLoad"):InvokeServer(id)
		end)
		if not ok or typeof(data) ~= "table" then
			setStatus("No se pudo cargar.", Color3.fromRGB(255, 120, 130))
			return
		end
		self.close()
		ctx.play(id, ctx.LevelData.toLevel(data, id))
	end

	local function pendingCard(e, order)
		local c = card(order)
		label(c, e.name or "Nivel", 22, INK, 1, 28)
		local d = Submissions.difficulty(e.difficulty)
		local info = string.format("de %s  ·  enviado %s  ·  el autor dice: %s", e.author or "?",
			e.at and os.date("%d/%m %H:%M", e.at) or "?", d and (d.icon .. " " .. d.text) or "?")
		if e.length then
			info ..= "  ·  dura " .. clock(e.length)
		end
		label(c, info, 14, INK_SOFT, 2, 18)
		if e.missing then
			label(c, "⚠ El autor borró este nivel. Recházalo para quitarlo de la cola.", 14, WARN, 3, 18)
		elseif not e.verified then
			label(c, "⚠ Lo cambió después de completarlo: no se puede aceptar hasta que lo vuelva a verificar.", 14, WARN, 3, 18)
		elseif e.changed then
			label(c, "⚠ Lo cambió después de enviarlo (lo que juegas es lo nuevo).", 14, WARN, 3, 18)
		end

		local actions = row(c, 4, 40)
		if not e.missing then
			chip(actions, "▶ Jugar", "mint", 1, 120, function()
				playLevel(e.id, e.name)
			end)
		end
		local getStars = choices(c, 5, "Estrellas", starOptions(), nil)
		local getDifficulty = choices(c, 6, "Dificultad", difficultyOptions(), e.difficulty)
		local worlds = {}
		for _, w in ipairs(Lobby.WORLDS) do
			table.insert(worlds, { id = w.id, text = w.label, tint = "sky", width = 190 })
		end
		local initialWorld = Lobby.WORLDS[1].id
		for _, w in ipairs(Lobby.WORLDS) do
			if w.id == e.theme then
				initialWorld = w.id
			end
		end
		local getWorld = choices(c, 7, "Mundo", worlds, initialWorld)
		local getDaily = choices(c, 8, "Diario", {
			{ id = true, text = "📅 Sí, al desafío diario", tint = "peach", width = 210 },
			{ id = false, text = "No", tint = "cloud", width = 80 },
		}, false)

		local note = Instance.new("TextBox")
		note.Size = UDim2.new(1, 0, 0, 34)
		note.LayoutOrder = 9
		note.BackgroundColor3 = BG
		note.TextColor3 = INK
		note.PlaceholderColor3 = INK_SOFT
		note.PlaceholderText = "Nota para el autor (opcional): qué te gustó o qué mejorar"
		note.Text = ""
		note.ClearTextOnFocus = false
		note.Font = Enum.Font.GothamBold
		note.TextSize = 14
		note.TextXAlignment = Enum.TextXAlignment.Left
		note.Parent = c
		UI.corner(note, 10)
		UI.pad(note, 0, 10)

		local final = row(c, 10, 44)
		chip(final, "✅ Aceptar", "mint", 1, 170, function()
			if not getStars() then
				setStatus("Ponle de 1 a 5 estrellas antes de aceptarlo.", WARN)
				return
			end
			decide(e.id, {
				action = "accept", stars = getStars(), difficulty = getDifficulty(), world = getWorld(),
				daily = getDaily() == true, note = note.Text,
			}, "¡Aceptado! Ya es oficial en " .. worldName(getWorld()) .. ".")
		end)
		chip(final, "❌ Rechazar", "coral", 2, 170, function()
			decide(e.id, { action = "reject", stars = getStars() or 0, note = note.Text }, "Rechazado. El autor verá tu nota.")
		end)
	end

	local function officialCard(o, order)
		local c = card(order)
		local d = Submissions.difficulty(o.difficulty)
		label(c, (o.daily and "📅 " or "") .. (o.name or o.id), 20, INK, 1, 26)
		label(c, string.format("%s  ·  %s  ·  %s%s", worldName(o.world), o.stars and Submissions.starText(o.stars) or "sin estrellas",
			d and (d.icon .. " " .. d.text) or "sin dificultad", o.author and ("  ·  de " .. o.author) or ""), 14, INK_SOFT, 2, 18)
		local r = row(c, 3, 40)
		chip(r, o.daily and "📅 Quitar del diario" or "📅 Poner en el diario", o.daily and "cloud" or "peach", 1, 210, function()
			decide(o.id, { action = "daily", on = not o.daily }, o.daily and "Fuera del desafío diario." or "Entra en el desafío diario (desde mañana en todos los servidores).")
		end)
		chip(r, "▶ Jugar", "mint", 2, 110, function()
			playLevel(o.id, o.name)
		end)
		local getStars = choices(c, 4, "Estrellas", starOptions(), o.stars)
		local getDifficulty = choices(c, 5, "Dificultad", difficultyOptions(), o.difficulty)
		local save = row(c, 6, 36)
		chip(save, "Guardar nota", "lilac", 1, 160, function()
			decide(o.id, { action = "rate", stars = getStars(), difficulty = getDifficulty() }, "Nota guardada.")
		end)
	end

	local function doneCard(e, order)
		local c = card(order)
		local d = Submissions.difficulty(e.final or e.difficulty)
		label(c, (e.status == "accepted" and "✅ " or "❌ ") .. (e.name or "Nivel"), 18, INK, 1, 24)
		label(c, string.format("de %s  ·  %s  ·  %s  ·  %s", e.author or "?", Submissions.starText(e.stars),
			d and (d.icon .. " " .. d.text) or "?", e.decidedAt and os.date("%d/%m %H:%M", e.decidedAt) or ""), 14, INK_SOFT, 2, 18)
		if e.note and e.note ~= "" then
			label(c, "Nota: " .. e.note, 14, INK_SOFT, 3, 18)
		end
	end

	function render(tab)
		self.tab = tab
		for id, b in pairs(tabButtons) do
			setOn(b, id == tab)
		end
		for _, child in ipairs(list:GetChildren()) do
			if child:IsA("Frame") or child:IsA("TextLabel") then
				child:Destroy()
			end
		end
		local data = self.data
		if not data then
			label(list, "Cargando...", 18, INK_SOFT, 1, 30)
			return
		end
		local items = data[tab] or {}
		if #items == 0 then
			label(list, tab == "pending" and "No hay niveles esperando. ¡Todo revisado!"
				or tab == "officials" and "Todavía no hay niveles oficiales del editor."
				or "Aún no has decidido ninguno.", 18, INK_SOFT, 1, 30)
		end
		for i, item in ipairs(items) do
			if tab == "pending" then
				pendingCard(item, i)
			elseif tab == "officials" then
				officialCard(item, i)
			else
				doneCard(item, i)
			end
		end
		if tab == "pending" and (data.more or 0) > 0 then
			label(list, string.format("…y %d más detrás (decide estos primero).", data.more), 15, INK_SOFT, 999, 22)
		end
	end

	for i, t in ipairs(TABS) do
		tabButtons[t.id] = chip(tabsRow, t.icon .. " " .. t.text, t.tint, i, 170, function()
			render(t.id)
		end)
	end

	function self.fetch()
		task.spawn(function()
			local ok, data = pcall(function()
				return remotes:WaitForChild("ReviewList"):InvokeServer()
			end)
			self.data = ok and typeof(data) == "table" and data or { pending = {}, officials = {}, done = {} }
			local n = #(self.data.pending or {}) + (self.data.more or 0)
			tabButtons.pending.Text = string.format("📨 Enviados (%d)", n)
			if overlay.Visible then
				render(self.tab)
			end
		end)
	end

	function self.open()
		overlay.Visible = true
		fit()
		UI.whoosh()
		UI.pop(canvas, 0.92)
		self.data = nil
		render(self.tab)
		self.fetch()
	end

	function self.close()
		overlay.Visible = false
		if self.onClose then
			self.onClose()
		end
	end

	function self.isOpen()
		return overlay.Visible
	end

	close.MouseButton1Click:Connect(function()
		self.close()
	end)
	UserInputService.InputBegan:Connect(function(input, processed)
		if overlay.Visible and not processed and (input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB) then
			self.close()
		end
	end)

	return self
end

return ReviewPanel
