--[[
	Widgets
	Los pocos elementos de interfaz que usa el plugin, con el look del
	juego (placa oscura, acento cian, texto blanco). Todo se apila en
	columnas con UIListLayout, para no pelear con posiciones.
]]

local Widgets = {}

Widgets.color = {
	bg = Color3.fromRGB(30, 46, 58),
	panel = Color3.fromRGB(40, 62, 76),
	panelSoft = Color3.fromRGB(52, 78, 94),
	ink = Color3.fromRGB(240, 246, 250),
	inkDim = Color3.fromRGB(160, 186, 200),
	accent = Color3.fromRGB(110, 232, 255),
	accentInk = Color3.fromRGB(20, 40, 52),
	warn = Color3.fromRGB(255, 200, 96),
	danger = Color3.fromRGB(255, 110, 120),
	ok = Color3.fromRGB(120, 235, 160),
}

local function corner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 8)
	c.Parent = parent
end

function Widgets.column(parent, gap, padding)
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.new(1, 0, 0, 0)
	frame.AutomaticSize = Enum.AutomaticSize.Y
	frame.Parent = parent
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, gap or 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = frame
	if padding then
		local p = Instance.new("UIPadding")
		p.PaddingTop = UDim.new(0, padding)
		p.PaddingBottom = UDim.new(0, padding)
		p.PaddingLeft = UDim.new(0, padding)
		p.PaddingRight = UDim.new(0, padding)
		p.Parent = frame
	end
	return frame
end

function Widgets.row(parent, gap, height)
	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.new(1, 0, 0, height or 30)
	frame.Parent = parent
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.Padding = UDim.new(0, gap or 6)
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = frame
	return frame
end

function Widgets.scroll(parent)
	local scroll = Instance.new("ScrollingFrame")
	scroll.BackgroundColor3 = Widgets.color.bg
	scroll.BorderSizePixel = 0
	scroll.Size = UDim2.new(1, 0, 1, 0)
	scroll.CanvasSize = UDim2.new()
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ScrollBarThickness = 6
	scroll.ScrollBarImageColor3 = Widgets.color.accent
	scroll.Parent = parent
	return scroll
end

function Widgets.title(parent, text)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.new(1, 0, 0, 26)
	l.Font = Enum.Font.GothamBold
	l.TextSize = 16
	l.TextColor3 = Widgets.color.accent
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Text = text
	l.Parent = parent
	return l
end

function Widgets.label(parent, text, opts)
	opts = opts or {}
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = opts.width or UDim2.new(1, 0, 0, opts.height or 20)
	l.AutomaticSize = opts.wrap and Enum.AutomaticSize.Y or Enum.AutomaticSize.None
	l.Font = opts.bold and Enum.Font.GothamBold or Enum.Font.Gotham
	l.TextSize = opts.size or 13
	l.TextColor3 = opts.color or Widgets.color.ink
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextWrapped = opts.wrap or false
	l.Text = text
	l.Parent = parent
	return l
end

function Widgets.hint(parent, text)
	return Widgets.label(parent, text, { color = Widgets.color.inkDim, wrap = true, size = 12 })
end

function Widgets.button(parent, text, onClick, opts)
	opts = opts or {}
	local b = Instance.new("TextButton")
	b.AutoButtonColor = true
	b.BorderSizePixel = 0
	b.Size = opts.width or UDim2.new(1, 0, 0, opts.height or 32)
	b.Font = Enum.Font.GothamBold
	b.TextSize = opts.size or 13
	b.Text = text
	b.TextWrapped = true
	b.BackgroundColor3 = opts.primary and Widgets.color.accent or (opts.danger and Widgets.color.danger or Widgets.color.panelSoft)
	b.TextColor3 = (opts.primary or opts.danger) and Widgets.color.accentInk or Widgets.color.ink
	b.Parent = parent
	corner(b, 8)
	if onClick then
		b.MouseButton1Click:Connect(function()
			local ok, err = pcall(onClick)
			if not ok then
				warn("[Dancing Line Tools] " .. tostring(err))
			end
		end)
	end
	return b
end

-- Un boton que puede estar "elegido" (para grupos de opciones).
function Widgets.setChosen(button, chosen)
	button.BackgroundColor3 = chosen and Widgets.color.accent or Widgets.color.panelSoft
	button.TextColor3 = chosen and Widgets.color.accentInk or Widgets.color.ink
end

-- Grupo de opciones: una rejilla de botones donde solo uno queda elegido.
-- options: { {id, text}, ... }; onPick(id). Devuelve set(id).
function Widgets.options(parent, options, onPick, columns)
	columns = columns or 3
	-- La altura se calcula a mano: AutomaticSize no respeta una UIGridLayout
	-- y los botones quedaban encima de lo que seguia.
	local rows = math.ceil(#options / columns)
	local grid = Instance.new("Frame")
	grid.BackgroundTransparency = 1
	grid.Size = UDim2.new(1, 0, 0, rows * 28 + math.max(rows - 1, 0) * 4)
	grid.Parent = parent
	local layout = Instance.new("UIGridLayout")
	layout.CellPadding = UDim2.new(0, 4, 0, 4)
	layout.CellSize = UDim2.new(1 / columns, -4, 0, 28)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = grid

	local buttons = {}
	local current = nil
	local function set(id)
		current = id
		for optionId, b in pairs(buttons) do
			Widgets.setChosen(b, optionId == id)
		end
	end
	for i, option in ipairs(options) do
		local b = Widgets.button(grid, option[2], function()
			set(option[1])
			if onPick then
				onPick(option[1])
			end
		end, { size = 12 })
		b.LayoutOrder = i
		buttons[option[1]] = b
	end
	return set, function() return current end
end

function Widgets.textBox(parent, placeholder, opts)
	opts = opts or {}
	local t = Instance.new("TextBox")
	t.BorderSizePixel = 0
	t.Size = opts.width or UDim2.new(1, 0, 0, 30)
	t.Font = Enum.Font.Gotham
	t.TextSize = 13
	t.BackgroundColor3 = Widgets.color.panel
	t.TextColor3 = Widgets.color.ink
	t.PlaceholderColor3 = Widgets.color.inkDim
	t.PlaceholderText = placeholder or ""
	t.Text = opts.text or ""
	t.ClearTextOnFocus = false
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.Parent = parent
	corner(t, 6)
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 8)
	pad.Parent = t
	return t
end

-- Campo numerico con etiqueta: "Etiqueta [ 12.5 ]". onChange(number).
function Widgets.number(parent, labelText, value, onChange, opts)
	opts = opts or {}
	local row = Widgets.row(parent, 6, 30)
	Widgets.label(row, labelText, { width = UDim2.new(0, opts.labelWidth or 90, 1, 0) })
	local box = Widgets.textBox(row, "", { width = UDim2.new(1, -(opts.labelWidth or 90) - 6, 1, 0), text = tostring(value or 0) })
	box.FocusLost:Connect(function()
		local n = tonumber(box.Text)
		if n then
			if onChange then
				onChange(n)
			end
		else
			box.Text = tostring(value or 0)
		end
	end)
	return box
end

function Widgets.toggle(parent, labelText, value, onChange)
	local b
	local function paint()
		b.Text = (value and "☑  " or "☐  ") .. labelText
		Widgets.setChosen(b, value)
	end
	b = Widgets.button(parent, "", function()
		value = not value
		paint()
		if onChange then
			onChange(value)
		end
	end)
	b.TextXAlignment = Enum.TextXAlignment.Left
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 8)
	pad.Parent = b
	paint()
	return function(v)
		value = v
		paint()
	end
end

function Widgets.separator(parent)
	local f = Instance.new("Frame")
	f.BackgroundColor3 = Widgets.color.panelSoft
	f.BorderSizePixel = 0
	f.Size = UDim2.new(1, 0, 0, 1)
	f.Parent = parent
	return f
end

-- Un aviso de estado que se puede repintar (info / ok / warn / danger).
function Widgets.status(parent)
	local l = Widgets.label(parent, "", { wrap = true, size = 12 })
	return function(text, kind)
		l.Text = text or ""
		l.TextColor3 = kind == "ok" and Widgets.color.ok
			or kind == "warn" and Widgets.color.warn
			or kind == "danger" and Widgets.color.danger
			or Widgets.color.inkDim
	end
end

return Widgets
