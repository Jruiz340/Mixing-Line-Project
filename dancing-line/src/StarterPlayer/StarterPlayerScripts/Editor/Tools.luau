--[[
	Tools
	LAS HERRAMIENTAS DE ZONA (13/11/2026; fase 4 de PLAN_EDITOR.md, lo mejor
	de WorldEdit de Minecraft: trabajar sobre lo elegido con órdenes
	rápidas). Una ventana en el hueco del Esquema y del Inspector:

	  REEMPLAZAR  un color por otro, o un material por otro, en lo elegido
	              o en todo el nivel (//replace). El color "de" sale de lo
	              elegido con el cuentagotas del botón.
	  APILAR      N copias de lo elegido, cada una desplazada X/Y/Z de la
	              anterior (//stack): escaleras, diagonales, filas en alto.
	  RELLENAR    la primera pieza elegida es la baldosa y lo demás marca el
	              área: se cubre con copias a su paso (suelos enteros).
	  DISPERSAR   N copias de lo elegido repartidas en un radio, cada una
	              con su giro (decorado: rocas, pinos…). Con SEMILLA: la
	              misma semilla da siempre el mismo reparto (cámbiala para
	              otro), y nada se pone solo: lo pide quien construye.

	Las copias son piezas de verdad (LevelData.objectToData / buildObject,
	como Organizar) y todo es un solo Ctrl+Z.

	Parte del editor (ver Editor/init.luau): Tools.build(S, UI, deps) desde
	Interface; S.toggleTools la abre y la cierra.
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local LevelData = require(Modules:WaitForChild("LevelData"))

local Tools = {}

local MAX_COPIES = 400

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
local function num(text, default)
	local v = tonumber((string.gsub(text or "", ",", ".")))
	return v or default
end

function Tools.build(S, UI, deps)
	local Selection, History, Arrange = deps.Selection, deps.History, deps.Arrange

	--------------------------------------------------------------------
	-- Las órdenes
	--------------------------------------------------------------------
	local function choose(list)
		S.selected = {}
		for _, obj in ipairs(list) do
			S.selected[obj] = true
		end
		Selection.refreshHighlights()
		if S.onSelectionChanged then
			S.onSelectionChanged()
		end
	end

	-- Copias de `list` colocadas por `place(copy, i)` (la copia nace donde el original).
	local function copies(list, n, place)
		local data = {}
		for _, obj in ipairs(list) do
			local d = LevelData.objectToData(obj)
			if d then
				table.insert(data, { d = d, pivot = Selection.pivotOf(obj) })
			end
		end
		if #data == 0 then
			return {}
		end
		n = math.min(n, math.floor(MAX_COPIES / #data))
		local made = {}
		for i = 1, n do
			for _, item in ipairs(data) do
				local copy = LevelData.buildObject(item.d, S.scene)
				if copy then
					Selection.setPivot(copy, place(item.pivot, i))
					table.insert(made, copy)
				end
			end
		end
		return made
	end

	local function partsIn(scope)
		local out = {}
		if scope == "all" then
			for _, d in ipairs(S.scene:GetDescendants()) do
				if d:IsA("BasePart") then
					table.insert(out, d)
				end
			end
		else
			for _, obj in ipairs(Selection.selectedList()) do
				for _, p in ipairs(Selection.partsOf(obj)) do
					table.insert(out, p)
				end
			end
		end
		return out
	end

	function Tools.replaceColor(from, to, scope)
		local parts = partsIn(scope)
		local fromHex = hexOf(from)
		local hits = {}
		for _, p in ipairs(parts) do
			if hexOf(p.Color) == fromHex then
				table.insert(hits, p)
			end
		end
		if #hits == 0 then
			return 0
		end
		History.snapshot()
		for _, p in ipairs(hits) do
			p.Color = to
			p:SetAttribute("Channel", nil)
			local obj = Selection.objectOf(p)
			if obj and obj ~= p then
				obj:SetAttribute("Channel", nil)
			end
		end
		return #hits
	end

	function Tools.replaceMaterial(from, to, scope)
		local hits = {}
		for _, p in ipairs(partsIn(scope)) do
			if p.Material.Name == from then
				table.insert(hits, p)
			end
		end
		if #hits == 0 then
			return 0
		end
		History.snapshot()
		for _, p in ipairs(hits) do
			p.Material = Enum.Material[to]
		end
		return #hits
	end

	function Tools.stack(count, offset)
		local list = Selection.selectedList()
		if #list == 0 then
			return 0
		end
		History.snapshot()
		local made = copies(list, math.clamp(math.floor(count), 1, MAX_COPIES), function(pivot, i)
			return pivot + offset * i
		end)
		local all = table.clone(list)
		for _, c in ipairs(made) do
			table.insert(all, c)
		end
		choose(all)
		return #made
	end

	function Tools.fill(gap)
		local list = Selection.selectedList()
		if #list < 2 then
			return 0
		end
		-- la baldosa: la primera que se eligió (si sigue elegida), si no la más pequeña
		local tile = (S.firstPicked and S.selected[S.firstPicked]) and S.firstPicked or nil
		if not tile then
			local best = math.huge
			for _, obj in ipairs(list) do
				local a, b = Arrange.boundsOf(obj)
				local v = (b - a).X * (b - a).Z
				if v < best then
					best, tile = v, obj
				end
			end
		end
		local tlo, thi = Arrange.boundsOf(tile)
		local size = thi - tlo
		local lo, hi = Arrange.boundsOfAll(list)
		local stepX, stepZ = size.X + (gap or 0), size.Z + (gap or 0)
		if stepX < 0.2 or stepZ < 0.2 then
			return 0
		end
		local base = Selection.pivotOf(tile)
		local origin = Vector3.new(tlo.X, 0, tlo.Z)
		local nx = math.max(1, math.floor((hi.X - lo.X + 0.01) / stepX))
		local nz = math.max(1, math.floor((hi.Z - lo.Z + 0.01) / stepZ))
		-- las casillas, desde la esquina de la baldosa hacia el área
		local cells = {}
		local startX = origin.X - math.floor((origin.X - lo.X) / stepX + 0.01) * stepX
		local startZ = origin.Z - math.floor((origin.Z - lo.Z) / stepZ + 0.01) * stepZ
		for i = 0, nx - 1 do
			for k = 0, nz - 1 do
				local x, z = startX + i * stepX, startZ + k * stepZ
				if math.abs(x - origin.X) > 0.05 or math.abs(z - origin.Z) > 0.05 then
					table.insert(cells, Vector3.new(x - origin.X, 0, z - origin.Z))
				end
			end
		end
		if #cells == 0 then
			return 0
		end
		History.snapshot()
		local made = copies({ tile }, #cells, function(pivot, i)
			return pivot + cells[i]
		end)
		local _ = base
		local all = { tile }
		for _, c in ipairs(made) do
			table.insert(all, c)
		end
		choose(all)
		return #made
	end

	function Tools.scatter(count, radius, seed)
		local list = Selection.selectedList()
		if #list == 0 then
			return 0
		end
		local lo, hi = Arrange.boundsOfAll(list)
		local center = (lo + hi) / 2
		local rng = Random.new(math.floor(seed or 1))
		local spots = {}
		local tries = 0
		local minGap = math.max(hi.X - lo.X, hi.Z - lo.Z) * 0.9
		while #spots < count and tries < count * 30 do
			tries += 1
			local a = rng:NextNumber() * math.pi * 2
			local r = math.sqrt(rng:NextNumber()) * radius
			local p = Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
			local ok = p.Magnitude > minGap
			for _, q in ipairs(spots) do
				if (q.at - p).Magnitude < minGap then
					ok = false
					break
				end
			end
			if ok then
				table.insert(spots, { at = p, yaw = rng:NextNumber() * math.pi * 2 })
			end
		end
		if #spots == 0 then
			return 0
		end
		History.snapshot()
		local made = copies(list, #spots, function(pivot, i)
			local s = spots[i]
			local rel = pivot.Position - center
			local turned = CFrame.Angles(0, s.yaw, 0)
			local pos = center + s.at + turned:VectorToWorldSpace(rel)
			return CFrame.new(pos) * turned * (pivot - pivot.Position)
		end)
		choose(made)
		return #made
	end

	--------------------------------------------------------------------
	-- La ventana
	--------------------------------------------------------------------
	local panel = UI.panel(S.gui, {
		name = "Tools", size = deps.size, position = deps.position,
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
	local order = 0
	local function o()
		order += 1
		return order
	end
	local function row(h)
		local f = Instance.new("Frame")
		f.BackgroundTransparency = 1
		f.Size = UDim2.new(1, -6, 0, h or 26)
		f.LayoutOrder = o()
		f.Parent = scroll
		UI.list(f, 4, true)
		return f
	end
	local function label(parent, text, w)
		return UI.text(parent, { text = text, size = 11, tone = "inkDim", align = "Left", width = UDim2.new(0, w, 1, 0) })
	end
	local function field(parent, text, w, placeholder)
		local b = UI.textBox(parent, { text = text, width = UDim2.new(0, w, 1, 0), size = 12, radius = 6, placeholder = placeholder or "" })
		b.TextXAlignment = Enum.TextXAlignment.Center
		return b
	end
	local function say(n, done, none)
		if n > 0 then
			S.status(string.format(done, n), "success")
		else
			S.status(none, "inkSoft")
		end
	end

	local head = Instance.new("Frame")
	head.BackgroundTransparency = 1
	head.Size = UDim2.new(1, -6, 0, 18)
	head.LayoutOrder = o()
	head.Parent = scroll
	UI.section(head, { text = "Herramientas de zona", height = 18 })
	local close = UI.button(head, { text = "✕", size = 12, width = UDim2.new(0, 22, 0, 18), radius = 6, role = "ghost", onClick = function()
		S.toggleTools(false)
	end })
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.new(1, 0, 0, 0)
	UI.text(scroll, { text = "Trabajan sobre lo elegido. Todo se deshace con Ctrl+Z.", size = 11, tone = "inkDim", order = o(), height = 30, align = "Left", wrap = true })

	-- REEMPLAZAR COLOR
	UI.section(scroll, { text = "Reemplazar color", order = o(), height = 14 })
	local r1 = row()
	label(r1, "De", 22)
	local fromBox = field(r1, "", 92, "#hex")
	local pick = UI.button(r1, { text = "Cuentagotas", size = 11, width = UDim2.new(1, -122, 1, 0), radius = 6, onClick = function()
		local first = Selection.selectedList()[1]
		local p = first and (first:IsA("BasePart") and first or first:FindFirstChildWhichIsA("BasePart", true))
		if p then
			fromBox.Text = hexOf(p.Color)
		else
			S.status("Elige una pieza con el color que quieres cambiar.", "inkSoft")
		end
	end })
	local _ = pick
	local r2 = row()
	label(r2, "Por", 22)
	local toBox = field(r2, "", 92, "#hex")
	local function doReplace(scope)
		local from, to = parseColor(fromBox.Text), parseColor(toBox.Text)
		if not (from and to) then
			S.status("Escribe los dos colores (#d9a441 o 217,164,65).", "inkSoft")
			return
		end
		say(Tools.replaceColor(from, to, scope), "Color cambiado en %d partes.", "No hay partes de ese color ahí.")
	end
	UI.button(r2, { text = "En lo elegido", size = 11, width = UDim2.new(0.5, -60, 1, 0), radius = 6, onClick = function()
		doReplace("selection")
	end })
	UI.button(r2, { text = "En todo", size = 11, width = UDim2.new(0.5, -60, 1, 0), radius = 6, onClick = function()
		doReplace("all")
	end })

	-- REEMPLAZAR MATERIAL
	UI.section(scroll, { text = "Reemplazar material", order = o(), height = 14 })
	local mats = deps.Catalog.MATERIALS or {}
	local NAMES = { SmoothPlastic = "Liso", Neon = "Neón", Glass = "Cristal", Wood = "Madera", Marble = "Mármol", Ice = "Hielo", Metal = "Metal", Grass = "Hierba", Sand = "Arena", Slate = "Pizarra" }
	local function nameOf(m)
		return NAMES[m] or m
	end
	local matFrom, matTo = 1, 2
	local r3 = row()
	local fromMat, toMat
	fromMat = UI.button(r3, { text = nameOf(mats[matFrom] or ""), size = 11, width = UDim2.new(0.5, -16, 1, 0), radius = 6, onClick = function()
		matFrom = matFrom % #mats + 1
		fromMat.Text = nameOf(mats[matFrom])
	end })
	label(r3, " por", 24)
	toMat = UI.button(r3, { text = nameOf(mats[matTo] or ""), size = 11, width = UDim2.new(0.5, -16, 1, 0), radius = 6, onClick = function()
		matTo = matTo % #mats + 1
		toMat.Text = nameOf(mats[matTo])
	end })
	if S.tip then
		S.tip(fromMat, "Toca para cambiar el material que se busca")
		S.tip(toMat, "Toca para cambiar el material que se pone")
	end
	local r4 = row()
	for i, scope in ipairs({ { "selection", "En lo elegido" }, { "all", "En todo" } }) do
		UI.button(r4, { text = scope[2], size = 11, order = i, width = UDim2.new(0.5, -2, 1, 0), radius = 6, onClick = function()
			say(Tools.replaceMaterial(mats[matFrom], mats[matTo], scope[1]), "Material cambiado en %d partes.", "No hay partes de ese material ahí.")
		end })
	end

	-- APILAR
	UI.section(scroll, { text = "Apilar", order = o(), height = 14 })
	local r5 = row()
	label(r5, "Copias", 46)
	local countBox = field(r5, "5", 40)
	label(r5, "  cada", 36)
	local ox = field(r5, "2", 34, "x")
	local oy = field(r5, "1", 34, "y")
	local oz = field(r5, "0", 34, "z")
	UI.button(scroll, { text = "Apilar lo elegido", size = 12, order = o(), height = 28, radius = 8, role = "primary", onClick = function()
		local off = Vector3.new(num(ox.Text, 0), num(oy.Text, 0), num(oz.Text, 0))
		if off.Magnitude < 0.01 then
			S.status("Pon un desplazamiento (x, y o z) distinto de 0.", "inkSoft")
			return
		end
		say(Tools.stack(num(countBox.Text, 1), off), "%d copias apiladas (quedan elegidas con el original).", "Elige algo para apilar.")
	end })

	-- RELLENAR
	UI.section(scroll, { text = "Rellenar", order = o(), height = 14 })
	UI.text(scroll, { text = "Elige primero la baldosa y luego algo en la esquina opuesta del área.", size = 11, tone = "inkDim", order = o(), height = 28, wrap = true, align = "Left" })
	local r6 = row()
	label(r6, "Hueco", 46)
	local gapBox = field(r6, "0", 40)
	UI.button(r6, { text = "Rellenar el área", size = 12, width = UDim2.new(1, -94, 1, 0), radius = 8, role = "primary", onClick = function()
		say(Tools.fill(num(gapBox.Text, 0)), "%d baldosas puestas.", "Elige la baldosa y algo en la esquina opuesta (dos piezas o más).")
	end })

	-- DISPERSAR
	UI.section(scroll, { text = "Dispersar decorado", order = o(), height = 14 })
	local r7 = row()
	label(r7, "Copias", 46)
	local scCount = field(r7, "8", 36)
	label(r7, " radio", 36)
	local scRadius = field(r7, "20", 36)
	label(r7, " semilla", 46)
	local scSeed = field(r7, "1", 34)
	UI.button(scroll, { text = "Dispersar lo elegido", size = 12, order = o(), height = 28, radius = 8, role = "primary", onClick = function()
		say(Tools.scatter(math.clamp(math.floor(num(scCount.Text, 8)), 1, 200), math.clamp(num(scRadius.Text, 20), 2, 400), num(scSeed.Text, 1)),
			"%d copias repartidas (cambia la semilla para otro reparto).", "Elige algo para dispersar (o agranda el radio).")
	end })

	S.toggleTools = function(on)
		if on == nil then
			on = not panel.Visible
		end
		panel.Visible = on
		if deps.onToggle then
			deps.onToggle(on)
		end
	end
	return panel
end

return Tools
