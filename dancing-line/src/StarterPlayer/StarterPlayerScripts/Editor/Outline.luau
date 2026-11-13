--[[
	Outline
	EL ESQUEMA DEL NIVEL (12/11/2026; fase 2 de PLAN_EDITOR.md, como el
	Explorer de Roblox Studio o el Outliner de Blender).

	Una ventana con TODO lo que hay en el nivel, agrupado:
	  Inicio y meta · Marcadores (giros, velocidades, cámara, cielo, textos,
	  coronas, sonidos, triggers…) · Suelo · Sólidos · Decorado
	Cada fila: el color de la pieza, su nombre, lo que es (y su grupo, y si
	está animada), un OJO para ocultarla en el editor y un CANDADO para que
	no se elija sin querer (Layers: es de la sesión, no se guarda). Un clic
	la elige (Shift o Ctrl suma), doble clic la encuadra.

	Arriba: un buscador (por nombre, tipo o número de grupo) y filtros
	(Todo, Elegido, Animado, Oculto). Con muchos objetos se dibujan los
	primeros MAX_ROWS y se dice cuántos más hay: el buscador los encuentra.
	Se refresca solo mientras está abierto (cada medio segundo mira si el
	nivel o la selección cambiaron).

	Parte del editor (ver Editor/init.luau): Outline.build(S, UI, deps)
	desde Interface; S.toggleOutline lo abre y lo cierra.
]]

local UserInputService = game:GetService("UserInputService")

local Outline = {}

local MAX_ROWS = 150
local KINDS = {
	{ id = "ends", label = "Inicio y meta" },
	{ id = "marks", label = "Marcadores" },
	{ id = "floor", label = "Suelo" },
	{ id = "solid", label = "Sólidos" },
	{ id = "decor", label = "Decorado" },
}
local MARK_ATTRS = { "CameraKey", "SkyKey", "Text", "Emit", "Sfx", "Crown", "Checkpoint", "Diamond", "SpeedWhen", "TurnHere", "TurnWhen", "Boost", "Jump", "Target" }
local MARK_NAMES = {
	CameraKey = "cámara", SkyKey = "cielo", Text = "texto", Emit = "partículas", Sfx = "sonido", Crown = "corona",
	Checkpoint = "punto de control", Diamond = "diamante", SpeedWhen = "velocidad", TurnHere = "giro", TurnWhen = "giro",
	Boost = "impulso", Jump = "salto", Target = "trigger",
}

local function plain(s)
	s = string.lower(s or "")
	for a, b in pairs({ ["á"] = "a", ["é"] = "e", ["í"] = "i", ["ó"] = "o", ["ú"] = "u", ["ñ"] = "n" }) do
		s = string.gsub(s, a, b)
	end
	return s
end

-- Qué es una pieza (para agruparla) y lo que se dice de ella.
local function kindOf(obj)
	if obj:GetAttribute("Start") or obj:GetAttribute("Finish") then
		return "ends", obj:GetAttribute("Start") and "inicio" or "meta"
	end
	for _, a in ipairs(MARK_ATTRS) do
		if obj:GetAttribute(a) ~= nil then
			return "marks", MARK_NAMES[a] or string.lower(a)
		end
	end
	local first = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
	local floor = obj:GetAttribute("Floor") or (first and first:GetAttribute("Floor"))
	local solid = obj:GetAttribute("Solid") or (first and first:GetAttribute("Solid"))
	if floor then
		return "floor", "suelo"
	elseif solid then
		return "solid", "sólido"
	end
	return "decor", obj:IsA("Model") and "modelo" or "pieza"
end

function Outline.build(S, UI, deps)
	local Layers, Selection, focusOn = deps.Layers, deps.Selection, deps.focusOn
	local filter, query = "all", ""
	local collapsed = {}
	local lastSig = ""
	local rows = {}

	local panel = UI.panel(S.gui, {
		name = "Outline", size = deps.size, position = deps.position,
		anchor = Vector2.new(1, 0), padding = 10, paddingX = 10, radius = 12, visible = false,
	})
	panel.ZIndex = 30
	UI.list(panel, 6)
	local head = Instance.new("Frame")
	head.BackgroundTransparency = 1
	head.Size = UDim2.new(1, 0, 0, 18)
	head.LayoutOrder = 1
	head.Parent = panel
	local _, headLabel = UI.section(head, { text = "Esquema", order = 1, height = 18 })
	local close = UI.button(head, { name = "OutlineClose", text = "✕", size = 12, width = UDim2.new(0, 22, 0, 18), radius = 6, role = "ghost", onClick = function()
		S.toggleOutline(false)
	end })
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.new(1, 0, 0, 0)
	local _ = headLabel

	local search = UI.textBox(panel, { name = "OutlineSearch", height = 28, size = 12, radius = 8, placeholder = "Buscar: nombre, tipo o grupo…" })
	search.LayoutOrder = 2
	search.TextXAlignment = Enum.TextXAlignment.Left
	UI.pad(search, 0, 8)

	local chips = Instance.new("Frame")
	chips.BackgroundTransparency = 1
	chips.Size = UDim2.new(1, 0, 0, 22)
	chips.LayoutOrder = 3
	chips.Parent = panel
	UI.list(chips, 4, true)
	local chipButtons = {}
	for i, f in ipairs({ { "all", "Todo" }, { "selected", "Elegido" }, { "anim", "Animado" }, { "hidden", "Oculto" } }) do
		chipButtons[f[1]] = UI.button(chips, { text = f[2], size = 11, order = i, width = UDim2.new(0.25, -3, 1, 0), radius = 7, role = "choice", onClick = function()
			filter = f[1]
			for id, b in pairs(chipButtons) do
				UI.setActive(b, id == filter)
			end
			lastSig = ""
		end })
	end
	UI.setActive(chipButtons.all, true)

	local count = UI.text(panel, { text = "", size = 11, tone = "inkDim", order = 4, height = 14, align = "Left" })

	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "OutlineList"
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.Size = UDim2.new(1, 0, 1, -110)
	scroll.CanvasSize = UDim2.new()
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ScrollBarThickness = 5
	scroll.LayoutOrder = 5
	scroll.Parent = panel
	UI.bind(scroll, function(p)
		scroll.ScrollBarImageColor3 = p.accent
	end)
	UI.list(scroll, 2)

	local function isHidden(obj)
		local id = obj:GetAttribute(deps.EDITOR_ID)
		return id ~= nil and S.hiddenIds ~= nil and S.hiddenIds[id] == true
	end
	local function isLocked(obj)
		local id = obj:GetAttribute(deps.EDITOR_ID)
		return id ~= nil and S.lockedIds ~= nil and S.lockedIds[id] == true
	end

	local function colorOf(obj)
		local p = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
		return p and p.Color or Color3.fromRGB(200, 200, 200)
	end

	-- Los iconos, dibujados con piezas (la fuente no tiene ojo ni candado).
	local function bit(parent, size, pos, round, color, alpha)
		local f = Instance.new("Frame")
		f.BorderSizePixel = 0
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Size = size
		f.Position = pos
		f.BackgroundColor3 = color
		f.BackgroundTransparency = alpha or 0
		f.Parent = parent
		if round then
			UI.corner(f, round)
		end
		return f
	end
	local function drawEye(b, open, ink)
		local white = bit(b, UDim2.new(0, 14, 0, 8), UDim2.fromScale(0.5, 0.5), 4, ink, open and 0 or 0.55)
		bit(white, UDim2.new(0, 5, 0, 5), UDim2.fromScale(0.5, 0.5), 3, Color3.fromRGB(33, 29, 27))
		if not open then
			local slash = bit(b, UDim2.new(0, 16, 0, 2), UDim2.fromScale(0.5, 0.5), nil, ink)
			slash.Rotation = -35
		end
	end
	local function drawLock(b, locked, ink)
		bit(b, UDim2.new(0, 10, 0, 7), UDim2.new(0.5, 0, 0.5, 3), 2, ink, locked and 0 or 0.45)
		local shackle = bit(b, UDim2.new(0, 7, 0, 7), UDim2.new(0.5, locked and 0 or 3, 0.5, locked and -3 or -5), 4, ink, 1)
		local st = Instance.new("UIStroke")
		st.Color = ink
		st.Thickness = 1.6
		st.Transparency = locked and 0 or 0.45
		st.Parent = shackle
	end
	local function iconButton(parent, kind, on, onClick, tipText)
		local b = UI.button(parent, { text = "", size = 11, width = UDim2.new(0, 22, 0, 22), radius = 6, role = "choice", onClick = onClick })
		local ink = UI.color.ink
		if kind == "lock" then
			UI.setActive(b, on)
			drawLock(b, on, on and UI.color.accentInk or ink)
		else
			drawEye(b, on, ink)
		end
		if S.tip then
			S.tip(b, tipText)
		end
		return b
	end

	local function row(obj, kind, what, order)
		local selected = S.selected and S.selected[obj] == true
		local r = UI.button(scroll, { text = "", size = 11, order = order, height = 30, radius = 7, role = "choice" })
		UI.setActive(r, selected)
		local swatch = Instance.new("Frame")
		swatch.BorderSizePixel = 0
		swatch.BackgroundColor3 = colorOf(obj)
		swatch.Size = UDim2.new(0, 12, 0, 12)
		swatch.Position = UDim2.new(0, 8, 0.5, -6)
		swatch.Parent = r
		UI.corner(swatch, 3)
		local group = obj:GetAttribute("g") or obj:GetAttribute("Group")
		local anim = obj:GetAttribute("Anim")
		local name = UI.text(r, { text = obj.Name, size = 12, font = UI.font.bold, align = "Left", position = UDim2.new(0, 26, 0, 1), width = UDim2.new(1, -94, 0, 16) })
		name.TextTruncate = Enum.TextTruncate.AtEnd
		local sub = what .. (group and ("  ·  grupo " .. tostring(group)) or "") .. (anim and ("  ·  " .. string.lower(tostring(anim))) or "")
		local subLabel = UI.text(r, { text = sub, size = 10, tone = selected and "accentInk" or "inkDim", align = "Left", position = UDim2.new(0, 26, 0, 15), width = UDim2.new(1, -94, 0, 13) })
		subLabel.TextTruncate = Enum.TextTruncate.AtEnd
		if selected then
			name.TextColor3 = UI.color.accentInk
		end
		if isHidden(obj) or isLocked(obj) then
			name.TextTransparency = 0.45
		end
		local eye = iconButton(r, "eye", not isHidden(obj), function()
			Layers.setHidden(obj, not isHidden(obj))
			lastSig = ""
		end, "Ocultar o mostrar en el editor (no cambia el nivel)")
		eye.AnchorPoint = Vector2.new(1, 0.5)
		eye.Position = UDim2.new(1, -38, 0.5, 0)
		local lock = iconButton(r, "lock", isLocked(obj), function()
			Layers.setLocked(obj, not isLocked(obj))
			lastSig = ""
		end, "Bloquear: se ve, pero no se elige sin querer")
		lock.AnchorPoint = Vector2.new(1, 0.5)
		lock.Position = UDim2.new(1, -12, 0.5, 0)
		local lastClick = 0
		r.MouseButton1Click:Connect(function()
			if isHidden(obj) or isLocked(obj) then
				S.status("Está oculta o bloqueada: quítale el ojo o el candado para elegirla.", "inkSoft")
				return
			end
			local add = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
			Selection.selectObject(obj, add)
			if S.onSelectionChanged then
				S.onSelectionChanged()
			end
			-- doble clic: encuadrarla
			if os.clock() - lastClick < 0.35 then
				focusOn(Selection.pivotOf(obj).Position)
			end
			lastClick = os.clock()
			lastSig = ""
		end)
		table.insert(rows, r)
		return r
	end

	local function header(kind, n, order)
		local h = UI.button(scroll, { text = "", size = 11, order = order, height = 22, radius = 6, role = "ghost", onClick = function()
			collapsed[kind.id] = not collapsed[kind.id]
			lastSig = ""
		end })
		UI.text(h, { text = (collapsed[kind.id] and "+  " or "–  ") .. kind.label .. "  (" .. n .. ")", size = 11, font = UI.font.bold, tone = "accent", align = "Left", position = UDim2.new(0, 4, 0, 0), width = UDim2.new(1, -8, 1, 0) })
		table.insert(rows, h)
	end

	local function refresh()
		for _, r in ipairs(rows) do
			r:Destroy()
		end
		rows = {}
		if not S.scene then
			return
		end
		local q = plain(query)
		local buckets = {}
		for _, k in ipairs(KINDS) do
			buckets[k.id] = {}
		end
		local total, shown = 0, 0
		for _, obj in ipairs(S.scene:GetChildren()) do
			if obj:IsA("BasePart") or obj:IsA("Model") then
				total += 1
				local kind, what = kindOf(obj)
				local group = obj:GetAttribute("g") or obj:GetAttribute("Group")
				local ok = true
				if filter == "selected" then
					ok = S.selected and S.selected[obj] == true
				elseif filter == "anim" then
					ok = obj:GetAttribute("Anim") ~= nil
				elseif filter == "hidden" then
					ok = isHidden(obj) or isLocked(obj)
				end
				if ok and q ~= "" then
					local hay = plain(obj.Name .. " " .. what .. " " .. (group and ("grupo " .. tostring(group)) or ""))
					ok = string.find(hay, q, 1, true) ~= nil
				end
				if ok then
					table.insert(buckets[kind], { obj = obj, what = what })
				end
			end
		end
		local order = 0
		for _, kind in ipairs(KINDS) do
			local list = buckets[kind.id]
			if #list > 0 then
				order += 1
				header(kind, #list, order)
				if not collapsed[kind.id] then
					table.sort(list, function(a, b)
						return a.obj.Name < b.obj.Name
					end)
					for _, item in ipairs(list) do
						if shown >= MAX_ROWS then
							break
						end
						order += 1
						shown += 1
						row(item.obj, kind.id, item.what, order)
					end
				end
			end
		end
		local more = 0
		for _, kind in ipairs(KINDS) do
			if not collapsed[kind.id] then
				more += #buckets[kind.id]
			end
		end
		more -= shown
		count.Text = string.format("%d objetos en el nivel%s", total, more > 0 and string.format("  ·  %d más: usa el buscador", more) or "")
	end

	-- Una firma barata de lo que se ve: si cambia, se redibuja.
	local function signature()
		local n = S.scene and #S.scene:GetChildren() or 0
		local sel = ""
		local k = 0
		for obj in pairs(S.selected or {}) do
			k += 1
			if k <= 8 then
				sel ..= tostring(obj:GetAttribute(deps.EDITOR_ID) or obj.Name) .. ","
			end
		end
		sel ..= tostring(k)
		local h, l = 0, 0
		for _ in pairs(S.hiddenIds or {}) do
			h += 1
		end
		for _ in pairs(S.lockedIds or {}) do
			l += 1
		end
		return table.concat({ tostring(S.scene), n, sel, h, l, filter, query }, "|")
	end

	search:GetPropertyChangedSignal("Text"):Connect(function()
		query = search.Text
		lastSig = ""
	end)

	task.spawn(function()
		while panel.Parent do
			if panel.Visible then
				local sig = signature()
				if sig ~= lastSig then
					lastSig = sig
					refresh()
				end
			end
			task.wait(0.5)
		end
	end)

	S.toggleOutline = function(on)
		if on == nil then
			on = not panel.Visible
		end
		panel.Visible = on
		lastSig = ""
		if deps.onToggle then
			deps.onToggle(on)
		end
	end
	return panel
end

return Outline
