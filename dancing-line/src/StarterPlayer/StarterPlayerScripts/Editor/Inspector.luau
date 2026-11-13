--[[
	Inspector
	EL INSPECTOR DE PROPIEDADES (13/11/2026; fase 3 de PLAN_EDITOR.md, como
	el Properties de Roblox Studio o el "Edit Group" de Geometry Dash).

	Todo lo de lo elegido en un sitio, junto a la columna derecha (en el
	hueco del Esquema: abrir uno cierra el otro):
	  POSICIÓN · TAMAÑO · GIRO   tres campos X Y Z (rojo, verde, azul) que
	                             se escriben o se ARRASTRAN: se pulsa el
	                             nombre del eje y se arrastra a los lados
	                             (a pasos de la rejilla; giro de 15 en 15)
	  COLOR    el código (#d9a441 o 217,164,65) y los colores que ya usa el
	           nivel, en muestras (los más usados primero)
	  MATERIAL una ficha por material
	  SE COMPORTA   Sólido, Suelo y el número de grupo
	Con varias piezas, lo que no coincide sale "—" y escribir lo pone en
	todas. Todo pasa por las mismas funciones que los botones (Actions:
	setExactPosition/Size/Rotation, paintSelection, setAnimAttr), así que
	todo se deshace con Ctrl+Z.

	Parte del editor (ver Editor/init.luau): Inspector.build(S, UI, deps)
	desde Interface; S.toggleInspector lo abre y lo cierra.
]]

local UserInputService = game:GetService("UserInputService")

local Inspector = {}

local AXIS_COLORS = { Color3.fromRGB(226, 98, 82), Color3.fromRGB(122, 196, 110), Color3.fromRGB(92, 150, 230) }
local AXES = { "x", "y", "z" }

local function round(v, step)
	step = step or 0.01
	return math.floor(v / step + 0.5) * step
end
local function fmt(v)
	if v == nil then
		return "—"
	end
	local s = string.format("%.2f", v)
	s = string.gsub(s, "%.?0+$", "")
	if s == "-0" then
		s = "0"
	end
	return s
end
local function parse(text)
	text = string.gsub(text or "", ",", ".")
	return tonumber(text)
end
local function hexOf(c)
	return string.format("#%02x%02x%02x", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end
local function parseColor(text)
	text = string.gsub(text or "", "%s", "")
	local hex = string.match(text, "^#?(%x%x%x%x%x%x)$")
	if hex then
		return Color3.fromRGB(tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16))
	end
	local r, g, b = string.match(text, "^(%d+)[,;](%d+)[,;](%d+)$")
	if r then
		return Color3.fromRGB(math.clamp(tonumber(r), 0, 255), math.clamp(tonumber(g), 0, 255), math.clamp(tonumber(b), 0, 255))
	end
	return nil
end

function Inspector.build(S, UI, deps)
	local Actions, Selection, Catalog = deps.Actions, deps.Selection, deps.Catalog
	local fields = {}
	local swatchRow, materialButtons = nil, {}
	local lastSig = ""
	local dragging = nil

	local panel = UI.panel(S.gui, {
		name = "Inspector", size = deps.size, position = deps.position,
		anchor = Vector2.new(1, 0), padding = 10, paddingX = 10, radius = 12, visible = false,
	})
	panel.ZIndex = 30
	local scroll = Instance.new("ScrollingFrame")
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.Size = UDim2.fromScale(1, 1)
	scroll.CanvasSize = UDim2.new()
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ScrollBarThickness = 5
	scroll.Parent = panel
	UI.bind(scroll, function(p)
		scroll.ScrollBarImageColor3 = p.accent
	end)
	UI.list(scroll, 6)
	UI.pad(scroll, 0, 2)

	local order = 0
	local function nextOrder()
		order += 1
		return order
	end

	local head = Instance.new("Frame")
	head.BackgroundTransparency = 1
	head.Size = UDim2.new(1, -6, 0, 18)
	head.LayoutOrder = nextOrder()
	head.Parent = scroll
	UI.section(head, { text = "Propiedades", height = 18 })
	local close = UI.button(head, { text = "✕", size = 12, width = UDim2.new(0, 22, 0, 18), radius = 6, role = "ghost", onClick = function()
		S.toggleInspector(false)
	end })
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.new(1, 0, 0, 0)
	local summary = UI.text(scroll, { text = "", size = 12, font = UI.font.bold, order = nextOrder(), height = 18, align = "Left" })
	local body = Instance.new("Frame")
	body.BackgroundTransparency = 1
	body.Size = UDim2.new(1, -6, 0, 0)
	body.AutomaticSize = Enum.AutomaticSize.Y
	body.LayoutOrder = nextOrder()
	body.Parent = scroll
	UI.list(body, 6)
	local empty = UI.text(scroll, { text = "Elige algo en el mundo o en el Esquema para ver y cambiar sus propiedades.", size = 12, tone = "inkDim", order = nextOrder(), height = 60, wrap = true, align = "Left" })

	-- Una fila de tres campos X Y Z con su nombre de eje que se arrastra.
	local function vectorRow(title, kind, step)
		UI.section(body, { text = title, order = nextOrder(), height = 14 })
		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1
		row.Size = UDim2.new(1, 0, 0, 26)
		row.LayoutOrder = nextOrder()
		row.Parent = body
		UI.list(row, 4, true)
		fields[kind] = {}
		for i, axis in ipairs(AXES) do
			local cell = Instance.new("Frame")
			cell.BackgroundTransparency = 1
			cell.Size = UDim2.new(1 / 3, -3, 1, 0)
			cell.LayoutOrder = i
			cell.Parent = row
			local grip = Instance.new("TextButton")
			grip.Name = "Grip"
			grip.AutoButtonColor = false
			grip.Text = string.upper(axis)
			grip.Font = UI.font.display
			grip.TextSize = 11
			grip.TextColor3 = Color3.new(1, 1, 1)
			grip.BackgroundColor3 = AXIS_COLORS[i]
			grip.Size = UDim2.new(0, 18, 1, 0)
			grip.Parent = cell
			UI.corner(grip, 6)
			local box = UI.textBox(cell, { width = UDim2.new(1, -20, 1, 0), size = 12, radius = 6, placeholder = "—" })
			box.Position = UDim2.new(0, 20, 0, 0)
			box.TextXAlignment = Enum.TextXAlignment.Center
			fields[kind][axis] = box
			if S.tip then
				S.tip(grip, "Arrastra a los lados para cambiar " .. string.lower(title) .. " en " .. string.upper(axis) .. " (o escribe el número)")
			end
			local function apply(v)
				if v == nil then
					return
				end
				if kind == "pos" then
					Actions.setExactPosition(axis, v)
				elseif kind == "size" then
					Actions.setExactSize(axis, v)
				else
					Actions.setExactRotation(axis, v)
				end
				if S.onSelectionChanged then
					S.onSelectionChanged()
				end
				lastSig = ""
			end
			box.FocusLost:Connect(function()
				apply(parse(box.Text))
			end)
			-- arrastrar el nombre del eje: el valor cambia en la caja y se
			-- aplica una sola vez al soltar (un solo Ctrl+Z)
			grip.MouseButton1Down:Connect(function()
				local start = parse(box.Text)
				if not start then
					return
				end
				dragging = { box = box, start = start, x = UserInputService:GetMouseLocation().X, step = step(), value = start, apply = apply }
			end)
		end
	end

	vectorRow("Posición", "pos", function()
		return S.step or 1
	end)
	vectorRow("Tamaño", "size", function()
		return math.max(S.step or 1, 0.1)
	end)
	vectorRow("Giro", "rot", function()
		return 15
	end)

	table.insert(S.connections, UserInputService.InputChanged:Connect(function(input)
		if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
			local dx = UserInputService:GetMouseLocation().X - dragging.x
			dragging.value = dragging.start + math.floor(dx / 6) * dragging.step
			dragging.box.Text = fmt(round(dragging.value))
		end
	end))
	table.insert(S.connections, UserInputService.InputEnded:Connect(function(input)
		if dragging and input.UserInputType == Enum.UserInputType.MouseButton1 then
			local d = dragging
			dragging = nil
			if d.value ~= d.start then
				d.apply(round(d.value))
			end
		end
	end))

	-- COLOR
	UI.section(body, { text = "Color", order = nextOrder(), height = 14 })
	local colorRow = Instance.new("Frame")
	colorRow.BackgroundTransparency = 1
	colorRow.Size = UDim2.new(1, 0, 0, 26)
	colorRow.LayoutOrder = nextOrder()
	colorRow.Parent = body
	local current = Instance.new("Frame")
	current.BorderSizePixel = 0
	current.Size = UDim2.new(0, 26, 0, 26)
	current.Parent = colorRow
	UI.corner(current, 6)
	UI.stroke(current, nil, 1, 0.6)
	local hexBox = UI.textBox(colorRow, { width = UDim2.new(1, -32, 1, 0), size = 12, radius = 6, placeholder = "#d9a441  o  217,164,65" })
	hexBox.Position = UDim2.new(0, 32, 0, 0)
	hexBox.FocusLost:Connect(function()
		local c = parseColor(hexBox.Text)
		if c then
			Actions.paintSelection(c, nil)
			S.color = c
			lastSig = ""
		else
			S.status("Escribe el color como #d9a441 o 217,164,65.", "inkSoft")
		end
	end)
	swatchRow = Instance.new("Frame")
	swatchRow.BackgroundTransparency = 1
	swatchRow.Size = UDim2.new(1, 0, 0, 22)
	swatchRow.LayoutOrder = nextOrder()
	swatchRow.Parent = body
	UI.list(swatchRow, 4, true)
	local function usedColors()
		local counts, list = {}, {}
		if not S.scene then
			return list
		end
		for _, d in ipairs(S.scene:GetDescendants()) do
			if d:IsA("BasePart") and d.Transparency < 1 then
				local key = hexOf(d.Color)
				if not counts[key] then
					counts[key] = { color = d.Color, n = 0 }
					table.insert(list, counts[key])
				end
				counts[key].n += 1
			end
		end
		table.sort(list, function(a, b)
			return a.n > b.n
		end)
		return list
	end
	local function buildSwatches()
		for _, c in ipairs(swatchRow:GetChildren()) do
			if c:IsA("GuiObject") then
				c:Destroy()
			end
		end
		for i, item in ipairs(usedColors()) do
			if i > 10 then
				break
			end
			local b = Instance.new("TextButton")
			b.Text = ""
			b.AutoButtonColor = false
			b.BackgroundColor3 = item.color
			b.Size = UDim2.new(0, 22, 0, 22)
			b.LayoutOrder = i
			b.Parent = swatchRow
			UI.corner(b, 5)
			UI.stroke(b, nil, 1, 0.7)
			if S.tip then
				S.tip(b, string.format("%s · usado en %d piezas", hexOf(item.color), item.n))
			end
			b.MouseButton1Click:Connect(function()
				Actions.paintSelection(item.color, nil)
				S.color = item.color
				lastSig = ""
			end)
		end
	end

	-- MATERIAL
	UI.section(body, { text = "Material", order = nextOrder(), height = 14 })
	local matGrid = Instance.new("Frame")
	matGrid.BackgroundTransparency = 1
	matGrid.LayoutOrder = nextOrder()
	matGrid.Parent = body
	local layout = Instance.new("UIGridLayout")
	layout.CellSize = UDim2.new(1 / 3, -4, 0, 24)
	layout.CellPadding = UDim2.new(0, 4, 0, 4)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = matGrid
	local NAMES = { SmoothPlastic = "Liso", Neon = "Neón", Glass = "Cristal", Wood = "Madera", Marble = "Mármol", Ice = "Hielo", Metal = "Metal", Grass = "Hierba", Sand = "Arena", Slate = "Pizarra" }
	local mats = Catalog.MATERIALS or {}
	matGrid.Size = UDim2.new(1, 0, 0, math.ceil(#mats / 3) * 28)
	for i, m in ipairs(mats) do
		materialButtons[m] = UI.button(matGrid, { text = NAMES[m] or m, size = 11, order = i, radius = 6, role = "choice", onClick = function()
			Actions.paintSelection(nil, m)
			lastSig = ""
		end })
	end

	-- SE COMPORTA
	UI.section(body, { text = "Se comporta", order = nextOrder(), height = 14 })
	local flags = Instance.new("Frame")
	flags.BackgroundTransparency = 1
	flags.Size = UDim2.new(1, 0, 0, 26)
	flags.LayoutOrder = nextOrder()
	flags.Parent = body
	UI.list(flags, 4, true)
	local solidButton, floorButton
	solidButton = UI.button(flags, { text = "Sólido", size = 11, order = 1, width = UDim2.new(0.34, -3, 1, 0), radius = 6, role = "choice", onClick = function()
		Actions.setAnimAttr("Solid", solidButton:GetAttribute("Active") ~= true or nil)
		lastSig = ""
	end })
	floorButton = UI.button(flags, { text = "Suelo", size = 11, order = 2, width = UDim2.new(0.33, -3, 1, 0), radius = 6, role = "choice", onClick = function()
		Actions.setAnimAttr("Floor", floorButton:GetAttribute("Active") ~= true or nil)
		lastSig = ""
	end })
	local groupBox = UI.textBox(flags, { width = UDim2.new(0.33, 0, 1, 0), size = 11, radius = 6, placeholder = "grupo" })
	groupBox.LayoutOrder = 3
	groupBox.FocusLost:Connect(function()
		local v = parse(groupBox.Text)
		v = v and math.clamp(math.floor(v), 0, 9999)
		if v then
			Actions.setAnimAttr("Group", v > 0 and v or nil)
			if v > 0 then
				S.group = v
			end
			lastSig = ""
		end
	end)
	if S.tip then
		S.tip(solidButton, "Chocar con esto mata (lo juzga el juego igual que el servidor)")
		S.tip(floorButton, "Se puede andar por encima")
		S.tip(groupBox, "Número de grupo (0 lo quita): lo usan los triggers")
	end

	--------------------------------------------------------------------
	-- Rellenar con lo elegido
	--------------------------------------------------------------------
	local function same(list, get)
		local first = get(list[1])
		for i = 2, #list do
			local v = get(list[i])
			if v ~= first then
				return nil
			end
		end
		return first
	end

	local function refresh()
		local list = Selection.selectedList()
		body.Visible = #list > 0
		empty.Visible = #list == 0
		if #list == 0 then
			summary.Text = "Nada elegido"
			return
		end
		summary.Text = #list == 1 and ("1 pieza: " .. list[1].Name) or (#list .. " piezas")
		local focused = UserInputService:GetFocusedTextBox()
		for i, axis in ipairs(AXES) do
			local function setText(box, v)
				if box ~= focused and not (dragging and dragging.box == box) then
					box.Text = fmt(v and round(v))
				end
			end
			setText(fields.pos[axis], same(list, function(o)
				return round(Selection.pivotOf(o).Position[string.upper(axis)])
			end))
			setText(fields.size[axis], same(list, function(o)
				return o:IsA("BasePart") and round(o.Size[string.upper(axis)]) or nil
			end))
			setText(fields.rot[axis], same(list, function(o)
				local e = { Selection.pivotOf(o):ToEulerAnglesYXZ() }
				return round(math.deg(e[i]), 0.5)
			end))
		end
		local function partOf(o)
			return o:IsA("BasePart") and o or o:FindFirstChildWhichIsA("BasePart", true)
		end
		local color = same(list, function(o)
			local p = partOf(o)
			return p and hexOf(p.Color) or nil
		end)
		current.BackgroundColor3 = color and parseColor(color) or Color3.fromRGB(80, 80, 80)
		if hexBox ~= focused then
			hexBox.Text = color or "—"
		end
		local material = same(list, function(o)
			local p = partOf(o)
			return p and p.Material.Name or nil
		end)
		for m, b in pairs(materialButtons) do
			UI.setActive(b, m == material)
		end
		UI.setActive(solidButton, same(list, function(o)
			return o:GetAttribute("Solid") == true
		end) == true)
		UI.setActive(floorButton, same(list, function(o)
			return o:GetAttribute("Floor") == true
		end) == true)
		if groupBox ~= focused then
			local g = same(list, function(o)
				return o:GetAttribute("Group") or 0
			end)
			groupBox.Text = g == nil and "—" or (g == 0 and "" or tostring(g))
		end
	end

	local function signature()
		local list = Selection.selectedList()
		local parts = { tostring(#list) }
		for i, o in ipairs(list) do
			if i > 6 then
				break
			end
			local pv = Selection.pivotOf(o)
			local p = o:IsA("BasePart") and o or o:FindFirstChildWhichIsA("BasePart", true)
			table.insert(parts, string.format("%s%.2f%.2f%.2f%s%s%s", o.Name, pv.X, pv.Y, pv.Z, p and tostring(p.Size) or "", p and hexOf(p.Color) or "", p and p.Material.Name or ""))
			table.insert(parts, tostring(o:GetAttribute("Solid")) .. tostring(o:GetAttribute("Floor")) .. tostring(o:GetAttribute("Group")))
		end
		return table.concat(parts, "|")
	end

	local swatchClock = 0
	task.spawn(function()
		while panel.Parent do
			if panel.Visible then
				local sig = signature()
				if sig ~= lastSig then
					lastSig = sig
					refresh()
				end
				if os.clock() - swatchClock > 3 then
					swatchClock = os.clock()
					buildSwatches()
				end
			end
			task.wait(0.25)
		end
	end)

	S.toggleInspector = function(on)
		if on == nil then
			on = not panel.Visible
		end
		panel.Visible = on
		lastSig = ""
		swatchClock = 0
		if deps.onToggle then
			deps.onToggle(on)
		end
	end
	return panel
end

return Inspector
