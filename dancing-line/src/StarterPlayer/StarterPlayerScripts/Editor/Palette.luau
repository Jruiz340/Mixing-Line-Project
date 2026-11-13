--[[
	Palette
	EL BUSCADOR DE ACCIONES (12/11/2026; el dueño: "mejora las funciones,
	botones, funcionalidad, crea cosas nuevas, tienes libertad").

	Ctrl+K (o el botón ⌘ de la barra de arriba) abre una caja:
	escribes lo que quieres hacer ("duplicar", "rejilla", "cámara",
	"girar"...) y sale la lista de acciones que encajan, con su descripción
	(la misma que al pasar el ratón); Enter o un clic la hace. Las flechas
	mueven la elección y Esc cierra. Sin escribir nada, salen las últimas
	que usaste.

	No hay una lista de acciones aparte que mantener: el buscador recorre
	los botones del editor que tienen algo que hacer (UI.actions, que
	rellena UI.button) y su descripción (S.tips, que rellena tip en
	Interface). Un botón nuevo sale solo en el buscador.

	Parte del editor (ver Editor/init.luau): Palette.build(S, UI) desde
	Interface, y S.openPalette lo abre.
]]

local UserInputService = game:GetService("UserInputService")

local Palette = {}

local MAX_ROWS = 9
local RECENT = 6

-- Para buscar: minúsculas y sin tildes.
local function plain(s)
	s = string.lower(s or "")
	for a, b in pairs({ ["á"] = "a", ["é"] = "e", ["í"] = "i", ["ó"] = "o", ["ú"] = "u", ["ñ"] = "n", ["ü"] = "u" }) do
		s = string.gsub(s, a, b)
	end
	return s
end

local function labelOf(button)
	local t = button.Text or ""
	t = string.gsub(t, "\n", " ")
	t = string.gsub(t, "^%s+", "")
	return t
end

function Palette.build(S, UI)
	local recent = {}
	local rows = {}
	local results = {}
	local chosen = 1

	local overlay = Instance.new("TextButton")
	overlay.Name = "PaletteShade"
	overlay.Text = ""
	overlay.AutoButtonColor = false
	overlay.BackgroundColor3 = Color3.new(0, 0, 0)
	overlay.BackgroundTransparency = 0.5
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.ZIndex = 70
	overlay.Visible = false
	overlay.Parent = S.gui

	local panel = UI.panel(overlay, {
		name = "Palette", size = UDim2.new(0, 540, 0, 0), position = UDim2.new(0.5, 0, 0, 110),
		anchor = Vector2.new(0.5, 0), padding = 12, paddingX = 12, radius = 14,
	})
	panel.AutomaticSize = Enum.AutomaticSize.Y
	panel.ZIndex = 71
	UI.list(panel, 8)
	UI.section(panel, { text = "Buscar una acción", order = 1, height = 16 })
	local box = UI.textBox(panel, { name = "PaletteSearch", height = 40, size = 16, radius = 10, placeholder = "Escribe: duplicar, rejilla, cámara, probar…" })
	box.LayoutOrder = 2
	box.TextXAlignment = Enum.TextXAlignment.Left
	UI.pad(box, 0, 12)
	local list = Instance.new("Frame")
	list.BackgroundTransparency = 1
	list.Size = UDim2.new(1, 0, 0, 0)
	list.AutomaticSize = Enum.AutomaticSize.Y
	list.LayoutOrder = 3
	list.Parent = panel
	UI.list(list, 3)
	UI.text(panel, { text = "Flechas: elegir   ·   Enter: hacer   ·   Esc: cerrar", size = 11, tone = "inkDim", order = 4, height = 16 })
	-- todo por encima de la sombra, con capas globales o por hermanos
	local function raise(root)
		for _, d in ipairs(root:GetDescendants()) do
			if d:IsA("GuiObject") and d.ZIndex < 72 then
				d.ZIndex = 72
			end
		end
	end
	raise(panel)

	-- Las acciones de ahora: los botones del editor con algo que hacer.
	local function collect()
		local out = {}
		local seen = {}
		for _, d in ipairs(S.gui:GetDescendants()) do
			if d:IsA("GuiButton") and UI.actions[d] and not d:IsDescendantOf(overlay) then
				local label = labelOf(d)
				local desc = (S.tips and S.tips[d]) or ""
				if label ~= "" or desc ~= "" then
					local key = label .. "|" .. desc
					if not seen[key] then
						seen[key] = true
						table.insert(out, { button = d, label = label ~= "" and label or desc, desc = label ~= "" and desc or "", key = key })
					end
				end
			end
		end
		return out
	end

	local function render()
		for _, r in ipairs(rows) do
			r:Destroy()
		end
		rows = {}
		for i, item in ipairs(results) do
			local row = UI.button(list, {
				text = "", size = 13, order = i, height = 40, radius = 9, role = "choice",
				onClick = function()
					Palette.run(item)
				end,
			})
			row.ZIndex = 72
			UI.setActive(row, i == chosen)
			local name = UI.text(row, { text = item.label, size = 14, font = UI.font.bold, align = "Left", position = UDim2.new(0, 12, 0, 3), width = UDim2.new(1, -24, 0, 18) })
			name.ZIndex = 73
			if i == chosen then
				name.TextColor3 = UI.color.accentInk
			end
			local desc = UI.text(row, { text = item.desc, size = 11, tone = i == chosen and "accentInk" or "inkDim", align = "Left", position = UDim2.new(0, 12, 0, 21), width = UDim2.new(1, -24, 0, 15) })
			desc.TextTruncate = Enum.TextTruncate.AtEnd
			desc.ZIndex = 73
			name.TextTruncate = Enum.TextTruncate.AtEnd
			table.insert(rows, row)
		end
		if #results == 0 then
			local none = UI.text(list, { text = "Nada encaja. Prueba con otra palabra.", size = 12, tone = "inkDim", order = 1, height = 30 })
			none.ZIndex = 72
			table.insert(rows, none)
		end
		for _, r in ipairs(rows) do
			for _, d in ipairs(r:GetDescendants()) do
				if d:IsA("GuiObject") and d.ZIndex < 73 then
					d.ZIndex = 73
				end
			end
		end
	end

	local function search()
		local q = plain(box.Text)
		local all = collect()
		results = {}
		if q == "" then
			-- sin escribir: las últimas que usaste, y luego las de siempre
			for _, key in ipairs(recent) do
				for _, item in ipairs(all) do
					if item.key == key then
						table.insert(results, item)
					end
				end
			end
			for _, item in ipairs(all) do
				if #results >= MAX_ROWS then
					break
				end
				if not table.find(recent, item.key) then
					table.insert(results, item)
				end
			end
		else
			local scored = {}
			for _, item in ipairs(all) do
				local l, d = plain(item.label), plain(item.desc)
				local score = nil
				if string.sub(l, 1, #q) == q then
					score = 0
				elseif string.find(l, q, 1, true) then
					score = 1
				elseif string.find(d, q, 1, true) then
					score = 2
				end
				if score then
					table.insert(scored, { item = item, score = score })
				end
			end
			table.sort(scored, function(a, b)
				if a.score ~= b.score then
					return a.score < b.score
				end
				return #a.item.label < #b.item.label
			end)
			for i = 1, math.min(MAX_ROWS, #scored) do
				table.insert(results, scored[i].item)
			end
		end
		chosen = math.clamp(chosen, 1, math.max(#results, 1))
		render()
	end

	function Palette.close()
		overlay.Visible = false
		box:ReleaseFocus()
	end

	function Palette.run(item)
		Palette.close()
		local fn = item and UI.actions[item.button]
		if not fn then
			return
		end
		local i = table.find(recent, item.key)
		if i then
			table.remove(recent, i)
		end
		table.insert(recent, 1, item.key)
		while #recent > RECENT do
			table.remove(recent)
		end
		local ok, err = pcall(fn)
		if not ok then
			S.status("No se pudo: " .. tostring(err), "danger")
		end
	end

	function Palette.open()
		box.Text = ""
		chosen = 1
		overlay.Visible = true
		search()
		task.defer(function()
			box:CaptureFocus()
		end)
	end

	box:GetPropertyChangedSignal("Text"):Connect(function()
		if overlay.Visible then
			chosen = 1
			search()
		end
	end)
	box.FocusLost:Connect(function(enter)
		if enter and overlay.Visible then
			Palette.run(results[chosen])
		end
	end)
	overlay.MouseButton1Click:Connect(Palette.close)
	table.insert(S.connections, UserInputService.InputBegan:Connect(function(input)
		if not overlay.Visible then
			return
		end
		if input.KeyCode == Enum.KeyCode.Down then
			chosen = math.min(chosen + 1, math.max(#results, 1))
			render()
		elseif input.KeyCode == Enum.KeyCode.Up then
			chosen = math.max(chosen - 1, 1)
			render()
		elseif input.KeyCode == Enum.KeyCode.Escape then
			Palette.close()
		end
	end))

	S.openPalette = Palette.open
	S.closePalette = function()
		if overlay.Visible then
			Palette.close()
			return true
		end
		return false
	end
	return Palette
end

return Palette
