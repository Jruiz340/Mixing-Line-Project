--[[
	LinePicker — elegir la línea y sus accesorios EN LA PLATAFORMA, antes de
	jugar (06/11/2026). El dueño: "cuando le des a Línea en esa parte antes
	de iniciar, que no mande al catálogo; que te muestre las líneas y
	accesorios que tienes y lo puedas cambiar estando en la plataforma y
	viendo lo que tienes, para saber cómo quieres jugar de forma más
	dinámica".

	Un panel abajo con cuatro pestañas (Línea, Estela, Adorno, Personaje) y
	SOLO lo que tienes. Al tocar uno se pone al momento y la línea de la
	plataforma cambia delante de ti (ctx.onChange). La tienda sigue en el
	menú; aquí no se compra nada.

	ctx = { Skins, wallet(), stats(), userId, theme(), equip(id), onChange() }
]]

local LinePicker = {}

local TABS = {
	{ kind = "line", label = "Línea" },
	{ kind = "trail", label = "Estela" },
	{ kind = "head", label = "Adorno" },
	{ kind = "figure", label = "Personaje" },
}

local INK = Color3.fromRGB(250, 246, 240)
local PANEL = Color3.fromRGB(26, 24, 34)
local GOLD = Color3.fromRGB(255, 205, 90)

-- (en las pruebas de Lune los botones no tienen eventos: no romper por eso)
local function onClick(button, fn)
	pcall(function()
		button.MouseButton1Click:Connect(fn)
	end)
end

local function corner(parent, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 10)
	c.Parent = parent
	return c
end

local function text(parent, props)
	local l = Instance.new(props.button and "TextButton" or "TextLabel")
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamMedium
	l.TextColor3 = props.color or INK
	l.TextSize = props.size or 16
	l.Text = props.text or ""
	l.Size = props.dims or UDim2.fromScale(1, 1)
	l.Position = props.pos or UDim2.new()
	l.AnchorPoint = props.anchor or Vector2.zero
	l.TextWrapped = true
	-- (06/11: AutoButtonColor solo existe en los botones: en un texto rompía
	-- todo el panel y en el celular no salía nada)
	if props.button then
		l.AutoButtonColor = false
	end
	l.Parent = parent
	return l
end

function LinePicker.build(gui, ctx)
	local Skins = ctx.Skins
	local root = Instance.new("Frame")
	root.Name = "LinePicker"
	root.AnchorPoint = Vector2.new(0.5, 1)
	root.Position = UDim2.new(0.5, 0, 1, -16)
	root.Size = UDim2.new(0.94, 0, 0, 210)
	root.BackgroundColor3 = PANEL
	root.BackgroundTransparency = 0.12
	root.Visible = false
	root.ZIndex = 20
	root.Parent = gui
	corner(root, 16)
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(820, 210)
	limit.Parent = root

	local title = text(root, { text = "Tu línea", size = 18, dims = UDim2.new(0, 160, 0, 30), pos = UDim2.fromOffset(18, 10) })
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Font = Enum.Font.GothamBold

	local done = text(root, { button = true, text = "Listo", size = 16, dims = UDim2.fromOffset(92, 32), pos = UDim2.new(1, -14, 0, 10), anchor = Vector2.new(1, 0), color = PANEL })
	done.BackgroundTransparency = 0
	done.BackgroundColor3 = GOLD
	done.Font = Enum.Font.GothamBold
	corner(done, 10)

	local tabsRow = Instance.new("Frame")
	tabsRow.BackgroundTransparency = 1
	tabsRow.Position = UDim2.fromOffset(18, 46)
	tabsRow.Size = UDim2.new(1, -36, 0, 30)
	tabsRow.Parent = root
	local tabLayout = Instance.new("UIListLayout")
	tabLayout.FillDirection = Enum.FillDirection.Horizontal
	tabLayout.Padding = UDim.new(0, 8)
	tabLayout.Parent = tabsRow

	local strip = Instance.new("ScrollingFrame")
	strip.BackgroundTransparency = 1
	strip.BorderSizePixel = 0
	strip.Position = UDim2.fromOffset(14, 84)
	strip.Size = UDim2.new(1, -28, 0, 116)
	strip.ScrollingDirection = Enum.ScrollingDirection.X
	strip.ScrollBarThickness = 4
	strip.AutomaticCanvasSize = Enum.AutomaticSize.X
	strip.CanvasSize = UDim2.new()
	strip.Parent = root
	local stripLayout = Instance.new("UIListLayout")
	stripLayout.FillDirection = Enum.FillDirection.Horizontal
	stripLayout.Padding = UDim.new(0, 10)
	stripLayout.SortOrder = Enum.SortOrder.LayoutOrder
	stripLayout.Parent = strip

	local api = {}
	local current = "line"
	local tabButtons = {}

	local function owned(kind)
		local list = {}
		local wallet, stats = ctx.wallet(), ctx.stats()
		for _, skin in ipairs(Skins.LIST) do
			if Skins.kindOf(skin) == kind and Skins.owns(wallet, skin, stats, ctx.userId) then
				local slot = Skins.SLOTS[kind]
				-- (lo retirado solo si lo llevas puesto: no llenar de cosas viejas)
				if not skin.retired or wallet[slot.field] == skin.id or skin.id == slot.default then
					table.insert(list, skin)
				end
			end
		end
		return list
	end

	local function worn(kind)
		local slot = Skins.SLOTS[kind]
		return ctx.wallet()[slot.field] or slot.default
	end

	local render
	local function card(skin, order, kind)
		local b = Instance.new("TextButton")
		b.Name = skin.id
		b.LayoutOrder = order
		b.Text = ""
		b.AutoButtonColor = false
		b.BackgroundColor3 = Color3.fromRGB(44, 40, 56)
		b.Size = UDim2.fromOffset(96, 108)
		b.Parent = strip
		corner(b, 12)
		local stroke = Instance.new("UIStroke")
		stroke.Thickness = 2.5
		stroke.Color = GOLD
		stroke.Transparency = (worn(kind) == skin.id) and 0 or 1
		stroke.Parent = b
		local sw = Instance.new("Frame")
		sw.AnchorPoint = Vector2.new(0.5, 0)
		sw.Position = UDim2.new(0.5, 0, 0, 10)
		sw.Size = UDim2.fromOffset(54, 54)
		local color = skin.color or skin.burst
		if not color then
			local ok, c = pcall(function()
				return Skins.lineColor(skin, ctx.theme(), 1)
			end)
			color = ok and typeof(c) == "Color3" and c or ctx.theme().trail
		end
		sw.BackgroundColor3 = color
		sw.Parent = b
		corner(sw, kind == "line" and 6 or 27)
		if kind ~= "line" and kind ~= "trail" then
			local initial = text(sw, { text = string.sub(skin.name or "?", 1, 1), size = 22, color = Color3.new(1, 1, 1) })
			initial.Font = Enum.Font.GothamBold
		end
		local name = text(b, { text = skin.name or skin.id, size = 12, dims = UDim2.new(1, -8, 0, 32), pos = UDim2.new(0.5, 0, 0, 70), anchor = Vector2.new(0.5, 0) })
		name.TextTruncate = Enum.TextTruncate.AtEnd
		onClick(b, function()
			if worn(kind) == skin.id then
				return
			end
			ctx.equip(skin.id)
			if ctx.onChange then
				ctx.onChange()
			end
			render()
		end)
	end

	render = function()
		for _, c in ipairs(strip:GetChildren()) do
			if c:IsA("GuiObject") then
				c:Destroy()
			end
		end
		for i, skin in ipairs(owned(current)) do
			card(skin, i, current)
		end
		for kind, tb in pairs(tabButtons) do
			local on = kind == current
			tb.BackgroundColor3 = on and GOLD or Color3.fromRGB(52, 48, 66)
			tb.TextColor3 = on and PANEL or INK
		end
	end

	for _, tab in ipairs(TABS) do
		local tb = text(tabsRow, { button = true, text = tab.label, size = 14, dims = UDim2.fromOffset(104, 30) })
		tb.BackgroundTransparency = 0
		tb.Font = Enum.Font.GothamBold
		corner(tb, 15)
		tabButtons[tab.kind] = tb
		onClick(tb, function()
			current = tab.kind
			render()
		end)
	end

	function api.open()
		render()
		root.Visible = true
		if ctx.onOpen then
			ctx.onOpen()
		end
	end
	function api.close()
		if not root.Visible then
			return
		end
		root.Visible = false
		if ctx.onClose then
			ctx.onClose()
		end
	end
	function api.isOpen()
		return root.Visible
	end
	onClick(done, api.close)
	api.frame = root
	return api
end

return LinePicker
