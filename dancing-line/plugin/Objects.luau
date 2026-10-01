--[[
	Objects
	La pestana "Objeto": lo que hace la seleccion actual cuando suena la
	cancion. Elige una animacion, dile en que segundo (o toma el del
	cursor), cuanto dura y con que curva; marca si mata o si se pisa. Los
	valores se escriben como atributos en cada objeto seleccionado, que es
	exactamente lo que el juego lee (ver Stage.luau). "Previsualizar" mueve
	el objeto en Studio como se vera en el juego.
]]

local ChangeHistoryService = game:GetService("ChangeHistoryService")
local Selection = game:GetService("Selection")
local RunService = game:GetService("RunService")

local State = require(script.Parent.State)
local Widgets = require(script.Parent.Widgets)

local Objects = {}

local ANIMS = {
	{ "none", "Ninguna" },
	{ "rise", "Sube del suelo" },
	{ "drop", "Cae" },
	{ "appear", "Aparece" },
	{ "vanish", "Desaparece" },
	{ "slide", "Llega deslizando" },
	{ "grow", "Crece" },
	{ "spin", "Gira" },
	{ "pulse", "Late con el beat" },
	{ "bob", "Flota" },
}

local DESCRIPTIONS = {
	none = "Sin animacion: el objeto esta quieto todo el nivel.",
	rise = "Antes del segundo At esta bajo el suelo; en At sube hasta su sitio durante Duration.",
	drop = "Esta en su sitio hasta At; entonces cae girando y se desvanece.",
	appear = "Invisible hasta At; se materializa durante Duration.",
	vanish = "Visible hasta At; se desvanece durante Duration.",
	slide = "Llega desde el desplazamiento From (en studs) hasta su sitio, empezando en At.",
	grow = "Crece desde nada hasta su tamano, empezando en At.",
	spin = "Desde At gira sobre si mismo a Speed radianes por segundo.",
	pulse = "Desde At late una vez por beat (necesita bpm en el nivel).",
	bob = "Desde At sube y baja Amplitude studs, a Speed.",
}

local EASINGS = {
	{ "out", "Suave al final" },
	{ "in", "Suave al inicio" },
	{ "inout", "Suave ambos" },
	{ "back", "Con rebote" },
	{ "linear", "Lineal" },
}

-- La seleccion que cuenta: partes y models (no scripts ni carpetas).
local function targets()
	local list = {}
	for _, obj in ipairs(Selection:Get()) do
		if obj:IsA("BasePart") or obj:IsA("Model") then
			table.insert(list, obj)
		end
	end
	return list
end

function Objects.tab(parent)
	local col = Widgets.column(parent, 8, 10)
	Widgets.title(col, "La seleccion")
	local selected = Widgets.label(col, "Nada seleccionado.", { wrap = true, size = 12, color = Widgets.color.inkDim })
	Widgets.hint(col, "Selecciona una parte o un Model en el Workspace. Un Model con animacion se mueve entero.")

	-- Los valores que se van a escribir.
	local values = { Anim = "none", At = 0, Duration = 0.6, Easing = "out", From = Vector3.new(0, 0, -20), Speed = 1, Amplitude = 1, Solid = false, Floor = false }

	Widgets.separator(col)
	Widgets.title(col, "Animacion")
	local description = Widgets.hint(col, DESCRIPTIONS.none)
	local setAnim = Widgets.options(col, ANIMS, function(id)
		values.Anim = id
		description.Text = DESCRIPTIONS[id]
	end, 2)
	setAnim("none")

	local atBox = Widgets.number(col, "Segundo (At)", 0, function(n) values.At = n end)
	local atRow = Widgets.row(col, 4, 26)
	Widgets.button(atRow, "= tiempo del cursor", function()
		values.At = State.time
		atBox.Text = string.format("%.2f", values.At)
	end, { width = UDim2.new(0.5, -2, 1, 0), size = 12 })
	Widgets.button(atRow, "Pegar al beat", function()
		values.At = State.snap(values.At)
		atBox.Text = string.format("%.2f", values.At)
	end, { width = UDim2.new(0.5, -2, 1, 0), size = 12 })

	local durationBox = Widgets.number(col, "Duracion (s)", 0.6, function(n) values.Duration = n end)
	Widgets.label(col, "Curva", { size = 12, color = Widgets.color.inkDim })
	local setEasing = Widgets.options(col, EASINGS, function(id) values.Easing = id end, 3)
	setEasing("out")

	Widgets.label(col, "Solo para algunas animaciones:", { size = 12, color = Widgets.color.inkDim })
	local fromRow = Widgets.row(col, 4, 30)
	Widgets.label(fromRow, "From x y z", { width = UDim2.new(0, 90, 1, 0) })
	local fx = Widgets.textBox(fromRow, "x", { width = UDim2.new(0, 50, 1, 0), text = "0" })
	local fy = Widgets.textBox(fromRow, "y", { width = UDim2.new(0, 50, 1, 0), text = "0" })
	local fz = Widgets.textBox(fromRow, "z", { width = UDim2.new(0, 50, 1, 0), text = "-20" })
	local function readFrom()
		values.From = Vector3.new(tonumber(fx.Text) or 0, tonumber(fy.Text) or 0, tonumber(fz.Text) or 0)
	end
	fx.FocusLost:Connect(readFrom)
	fy.FocusLost:Connect(readFrom)
	fz.FocusLost:Connect(readFrom)
	local speedBox = Widgets.number(col, "Speed", 1, function(n) values.Speed = n end)
	local amplitudeBox = Widgets.number(col, "Amplitude", 1, function(n) values.Amplitude = n end)

	Widgets.separator(col)
	Widgets.title(col, "Para el juez")
	Widgets.hint(col, "Solido: chocar con el mata (una caja en el plano del suelo). Suelo: la linea puede ir por encima sin caerse. Lo demas es decoracion.")
	local setSolid = Widgets.toggle(col, "Solido (mata al chocar)", false, function(v) values.Solid = v end)
	local setFloor = Widgets.toggle(col, "Suelo (se puede pisar)", false, function(v) values.Floor = v end)

	Widgets.separator(col)
	local status = Widgets.status(col)

	local function apply()
		local list = targets()
		if #list == 0 then
			status("Selecciona algo primero.", "warn")
			return
		end
		for _, obj in ipairs(list) do
			if values.Anim == "none" then
				obj:SetAttribute("Anim", nil)
			else
				obj:SetAttribute("Anim", values.Anim)
			end
			obj:SetAttribute("At", values.At)
			obj:SetAttribute("Duration", values.Duration)
			obj:SetAttribute("Easing", values.Easing)
			obj:SetAttribute("From", values.Anim == "slide" and values.From or nil)
			obj:SetAttribute("Speed", (values.Anim == "spin" or values.Anim == "bob") and values.Speed or nil)
			obj:SetAttribute("Amplitude", values.Anim == "bob" and values.Amplitude or nil)
			if obj:IsA("BasePart") then
				obj:SetAttribute("Solid", values.Solid or nil)
				obj:SetAttribute("Floor", values.Floor or nil)
			end
		end
		ChangeHistoryService:SetWaypoint("Dancing Line: atar a la musica")
		status(string.format("Aplicado a %d objeto(s).", #list), "ok")
	end

	Widgets.button(col, "Aplicar a la seleccion", apply, { primary = true })

	-- Leer lo que ya tiene el primer objeto seleccionado, para editarlo.
	local function readSelection()
		local list = targets()
		if #list == 0 then
			selected.Text = "Nada seleccionado."
			return
		end
		local names = {}
		for i, obj in ipairs(list) do
			if i <= 4 then
				table.insert(names, obj.Name)
			end
		end
		selected.Text = string.format("%d objeto(s): %s%s", #list, table.concat(names, ", "), #list > 4 and "…" or "")

		local first = list[1]
		local anim = first:GetAttribute("Anim") or "none"
		values.Anim = anim
		setAnim(anim)
		description.Text = DESCRIPTIONS[anim] or DESCRIPTIONS.none
		values.At = tonumber(first:GetAttribute("At")) or 0
		atBox.Text = string.format("%.2f", values.At)
		values.Duration = tonumber(first:GetAttribute("Duration")) or 0.6
		durationBox.Text = tostring(values.Duration)
		values.Easing = first:GetAttribute("Easing") or "out"
		setEasing(values.Easing)
		local from = first:GetAttribute("From")
		if typeof(from) == "Vector3" then
			values.From = from
			fx.Text, fy.Text, fz.Text = tostring(from.X), tostring(from.Y), tostring(from.Z)
		end
		values.Speed = tonumber(first:GetAttribute("Speed")) or 1
		values.Amplitude = tonumber(first:GetAttribute("Amplitude")) or 1
		speedBox.Text = tostring(values.Speed)
		amplitudeBox.Text = tostring(values.Amplitude)
		values.Solid = first:GetAttribute("Solid") == true
		values.Floor = first:GetAttribute("Floor") == true
		setSolid(values.Solid)
		setFloor(values.Floor)
	end
	Selection.SelectionChanged:Connect(readSelection)
	readSelection()

	Widgets.separator(col)
	Widgets.title(col, "Previsualizar")
	Widgets.hint(col, "Mueve la seleccion en Studio tal como se vera en el juego, desde un segundo antes de At hasta que termina, y la deja como estaba.")
	local previewing = false
	Widgets.button(col, "▶ Previsualizar la animacion", function()
		if previewing then
			return
		end
		local list = targets()
		local _, _, _, mods = State.level()
		if #list == 0 or not mods then
			status("Selecciona algo (y elige un nivel).", "warn")
			return
		end
		-- Se aplica primero, para previsualizar lo que se ve en el panel.
		apply()
		local holder = Instance.new("Model")
		holder.Name = "DL_PreviewHolder"
		-- Stage.attach recorre hijos: se envuelve la seleccion sin moverla.
		local originalParents = {}
		for _, obj in ipairs(list) do
			originalParents[obj] = obj.Parent
			obj.Parent = holder
		end
		holder.Parent = workspace
		local stage = mods.Stage.attach(holder)
		local beat = State.beat()
		local from = values.At - 1
		local continuous = values.Anim == "spin" or values.Anim == "pulse" or values.Anim == "bob"
		local until_ = values.At + math.max(values.Duration, 0.5) + (continuous and 3 or 1)
		previewing = true
		task.spawn(function()
			local t0 = os.clock()
			while previewing and os.clock() - t0 < (until_ - from) do
				mods.Stage.update(stage, from + (os.clock() - t0), beat)
				RunService.Heartbeat:Wait()
			end
			mods.Stage.reset(stage)
			for obj, parentObj in pairs(originalParents) do
				obj.Parent = parentObj
			end
			holder:Destroy()
			previewing = false
			Selection:Set(list)
		end)
	end)
end

return Objects
