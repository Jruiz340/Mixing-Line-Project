--[[
	EditorHome
	La pestana "Editor" del inicio, para quien puede editar (EditorAccess):
	la lista de tus niveles del editor, con jugar, marcar como oficial (en
	un mundo), borrar, y crear uno nuevo a partir de un nivel existente
	como plantilla. Es la puerta al editor completo; el construir en si
	llega en fases siguientes (ver README, Bloque 2).

	Es un modulo aparte para no cargar a LineClient de locales: recibe lo
	que necesita en `ctx` y no sabe nada del resto del juego.

	ENVIAR (06/10/2026): un jugador envia un nivel suyo verificado al dueño
	para que lo revise, eligiendo la dificultad que cree que tiene (ver
	Submissions). La ficha dice como va: en revision, aceptado (con sus
	estrellas) o no aceptado (con la nota del dueño).
]]

local Players = game:GetService("Players")

local EditorHome = {}

local WORLD_LABELS = {
	bosque = "Bosque", noche = "Noche", cueva = "Cueva", desierto = "Desierto",
	primavera = "Montañas y primavera", nieve = "Nieve",
}

--[[
	ctx:
	  UI, Config, Chart, LevelData, Submissions
	  remotes: { save, list, load, delete, official, share, import, submit }
	  play(id, level)         -- registra y carga un nivel del editor
	  template()              -- el nivel elegido en el carrusel (tabla) o nil
	  onOfficialsChanged()    -- para que el inicio y el lobby se repinten
	  canMarkOfficial         -- false: sin el boton de oficial (jugadores)
]]
function EditorHome.build(parent, ctx)
	local UI = ctx.UI
	local player = Players.LocalPlayer

	local frame = Instance.new("ScrollingFrame")
	frame.Name = "EditorList"
	frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.Position = UDim2.new(0.5, 0, 0, 0)
	frame.Size = UDim2.new(0, 520, 1, 0)
	frame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	frame.CanvasSize = UDim2.new()
	frame.ScrollingDirection = Enum.ScrollingDirection.Y
	frame.ScrollBarThickness = 5
	frame.BackgroundTransparency = 0.06
	frame.BorderSizePixel = 0
	frame.Parent = parent
	UI.corner(frame, 18)
	UI.stroke(frame)
	UI.pad(frame, 22, 22)
	UI.list(frame, 8)
	UI.bind(frame, function(p)
		frame.BackgroundColor3 = p.panel
		frame.ScrollBarImageColor3 = p.accent
	end)

	UI.text(frame, { text = "EDITOR", size = 26, font = UI.font.display, tone = "accent", order = 0, height = 34 })
	UI.text(frame, {
		text = "Tus niveles del editor. Se guardan como datos en el servidor: desde Studio o desde el juego publicado.",
		size = 13, tone = "inkDim", order = 1, height = 36, wrap = true,
	})

	local status = UI.text(frame, { size = 13, tone = "inkSoft", order = 2, height = 20, wrap = true })

	--[[
		Un nivel nuevo nace EN BLANCO: sin giros y sin nada construido, para
		trazar el camino donde y cuando se quiera. Copiar otro nivel para
		partir de el sigue estando, pero como segunda opcion y dicho claro.
	]]
	local newButton = UI.button(frame, {
		name = "New", text = "Nivel nuevo (lienzo en blanco)", size = 15, role = "primary", order = 3, height = 44,
	})
	local copyButton = UI.button(frame, {
		name = "Copy", text = "…o empezar copiando el nivel elegido", size = 13, order = 4, height = 32,
	})

	-- Abrir el nivel que otro compartio: escribes su codigo y te llega una
	-- copia a tu lista.
	local importRow = Instance.new("Frame")
	importRow.Name = "Import"
	importRow.BackgroundTransparency = 1
	importRow.Size = UDim2.new(1, 0, 0, 40)
	importRow.LayoutOrder = 4
	importRow.Parent = frame
	UI.list(importRow, 6, true)
	local codeBox = Instance.new("TextBox")
	codeBox.Name = "Code"
	codeBox.Size = UDim2.new(0.6, -3, 1, 0)
	codeBox.PlaceholderText = "Código de un amigo (ABC-123)"
	codeBox.Text = ""
	codeBox.ClearTextOnFocus = false
	codeBox.Font = UI.font.bold
	codeBox.TextSize = 15
	codeBox.LayoutOrder = 1
	codeBox.Parent = importRow
	UI.corner(codeBox, 10)
	UI.stroke(codeBox)
	UI.bind(codeBox, function(p)
		codeBox.BackgroundColor3 = p.panelSoft
		codeBox.TextColor3 = p.ink
		codeBox.PlaceholderColor3 = p.inkDim
	end)
	local importButton = UI.button(importRow, {
		name = "ImportButton", text = "Abrir código", size = 14, order = 2,
		width = UDim2.new(0.4, -3, 1, 0), radius = 10,
	})

	local listHolder = Instance.new("Frame")
	listHolder.BackgroundTransparency = 1
	listHolder.Size = UDim2.new(1, 0, 0, 0)
	listHolder.AutomaticSize = Enum.AutomaticSize.Y
	listHolder.LayoutOrder = 10
	listHolder.Parent = frame
	UI.list(listHolder, 8)

	local entries = {}

	local function setStatus(text, tone)
		status.Text = text or ""
		UI.bind(status, function(p)
			status.TextColor3 = p[tone or "inkSoft"]
		end)
	end

	local refresh

	local function card(entry, order)
		local c = UI.panel(listHolder, {
			name = entry.id, size = UDim2.new(1, 0, 0, 0), order = order,
			tone = "panelSoft", transparency = 0, radius = 12,
			anchor = Vector2.new(0, 0), position = UDim2.new(), padding = 12, paddingX = 14,
		})
		c.AutomaticSize = Enum.AutomaticSize.Y
		UI.list(c, 6)

		local title = UI.text(c, {
			text = entry.name .. (entry.official and ("   ·   OFICIAL (" .. (WORLD_LABELS[entry.official] or tostring(entry.official)) .. ")") or ""),
			size = 16, font = UI.font.bold, align = "Left", order = 1, height = 22,
		})
		title.TextTruncate = Enum.TextTruncate.AtEnd
		UI.text(c, {
			text = entry.updated and os.date("guardado %d/%m/%Y %H:%M", entry.updated) or "",
			size = 12, tone = "inkDim", align = "Left", order = 2, height = 16,
		})
		-- Como va su envio a revision.
		local reviewText = ctx.Submissions and ctx.Submissions.label(entry.review)
		if reviewText then
			local tone = entry.review.status == "accepted" and "success" or entry.review.status == "rejected" and "danger" or "accent"
			UI.text(c, { text = reviewText, size = 13, font = UI.font.bold, tone = tone, align = "Left", order = 3, height = 18, wrap = true })
		end

		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1
		row.Size = UDim2.new(1, 0, 0, 36)
		row.LayoutOrder = 4
		row.Parent = c
		UI.list(row, 6, true)

		-- Elegir la dificultad al enviar: una fila que se abre debajo.
		local choose = Instance.new("Frame")
		choose.Name = "Difficulty"
		choose.BackgroundTransparency = 1
		choose.Size = UDim2.new(1, 0, 0, 0)
		choose.AutomaticSize = Enum.AutomaticSize.Y
		choose.LayoutOrder = 5
		choose.Visible = false
		choose.Parent = c
		UI.list(choose, 6)

		local function load()
			setStatus("Cargando " .. entry.name .. "...")
			local ok, data = pcall(function()
				return ctx.remotes.load:InvokeServer(entry.id)
			end)
			if not ok or typeof(data) ~= "table" then
				setStatus("No se pudo cargar el nivel.", "danger")
				return nil
			end
			return data
		end
		UI.button(row, {
			name = "Edit", text = "Editar", size = 13, width = UDim2.new(0.18, -5, 1, 0), radius = 10, role = "primary",
			onClick = function()
				local data = load()
				if data then
					ctx.edit(entry.id, data)
				end
			end,
		})
		UI.button(row, {
			name = "Play", text = "Jugar", size = 13, width = UDim2.new(0.16, -5, 1, 0), radius = 10,
			onClick = function()
				local data = load()
				if data then
					ctx.play(entry.id, ctx.LevelData.toLevel(data, entry.id))
				end
			end,
		})
		local officialButton = UI.button(row, {
			name = "Official", text = entry.official and "Quitar oficial" or "Hacer oficial", size = 13,
			width = UDim2.new(0.3, -5, 1, 0), radius = 10,
			onClick = function()
				local ok, result = pcall(function()
					return ctx.remotes.official:InvokeServer(entry.id, not entry.official, nil)
				end)
				if ok and typeof(result) == "table" and result.ok then
					setStatus(entry.official and "Quitado de oficiales." or "Ahora es oficial: aparece en Niveles y en su portal.", "success")
					if ctx.onOfficialsChanged then
						ctx.onOfficialsChanged()
					end
					refresh()
				else
					setStatus((ok and typeof(result) == "table" and result.error) or "No se pudo cambiar.", "danger")
				end
			end,
		})
		officialButton.Visible = ctx.canMarkOfficial ~= false

		-- Enviar a revision (los jugadores; el dueño lo hace oficial directo).
		local pending = entry.review and entry.review.status == "pending"
		local accepted = entry.review and entry.review.status == "accepted"
		local submitButton = UI.button(row, {
			name = "Submit", text = pending and "En revisión" or "Enviar", size = 13,
			width = UDim2.new(0.3, -5, 1, 0), radius = 10, role = "primary",
			onClick = function()
				choose.Visible = not choose.Visible
			end,
		})
		submitButton.Visible = ctx.canMarkOfficial == false and ctx.remotes.submit ~= nil and not entry.official and not accepted
		if submitButton.Visible then
			UI.text(choose, {
				text = pending and "¿Cambiar la dificultad, o retirarlo de la revisión?"
					or "¿Qué dificultad crees que tiene? (Tiene que estar completado desde el INICIO.)",
				size = 13, tone = "inkSoft", align = "Left", order = 1, height = 18, wrap = true,
			})
			local picks = Instance.new("Frame")
			picks.BackgroundTransparency = 1
			picks.Size = UDim2.new(1, 0, 0, 34)
			picks.LayoutOrder = 2
			picks.Parent = choose
			UI.list(picks, 5, true)
			local function send(difficulty)
				setStatus(difficulty == "cancel" and "Retirando..." or "Enviando " .. entry.name .. "...")
				local ok, result = pcall(function()
					return ctx.remotes.submit:InvokeServer(entry.id, difficulty)
				end)
				if ok and typeof(result) == "table" and result.ok then
					setStatus(difficulty == "cancel" and "Retirado de la revisión."
						or "¡Enviado! El dueño del juego lo jugará y te dirá qué le parece.", "success")
					refresh()
				else
					setStatus((ok and typeof(result) == "table" and result.error) or "No se pudo enviar.", "danger")
				end
			end
			for i, d in ipairs(ctx.Submissions.DIFFICULTIES) do
				UI.button(picks, {
					name = d.id, text = d.icon .. " " .. d.text, size = 12, order = i, radius = 10,
					tint = d.tint, width = UDim2.new(0.2, -4, 1, 0),
					onClick = function()
						send(d.id)
					end,
				})
			end
			if pending then
				UI.button(choose, {
					name = "Cancel", text = "Retirar de la revisión", size = 12, order = 3, height = 30, radius = 10, role = "ghost",
					onClick = function()
						send("cancel")
					end,
				})
			end
		end
		UI.button(row, {
			name = "Share", text = "Código", size = 13, width = UDim2.new(0.18, -5, 1, 0), radius = 10,
			onClick = function()
				setStatus("Creando el código...")
				local ok, result = pcall(function()
					return ctx.remotes.share:InvokeServer(entry.id)
				end)
				if ok and typeof(result) == "table" and result.ok then
					local pretty = ctx.ShareCode.pretty(result.code)
					setStatus("Código de " .. entry.name .. ": " .. pretty .. "  ·  compártelo; reciben una copia de lo que tienes guardado ahora.", "success")
					codeBox.Text = pretty
				else
					setStatus((ok and typeof(result) == "table" and result.error) or "No se pudo crear el código.", "danger")
				end
			end,
		})
		UI.button(row, {
			name = "Delete", text = "Borrar", size = 13, width = UDim2.new(0.18, -5, 1, 0), radius = 10, role = "ghost",
			onClick = function()
				-- Dos toques: el primero pide confirmar.
				if c:GetAttribute("Confirm") ~= true then
					c:SetAttribute("Confirm", true)
					setStatus("Toca Borrar otra vez para confirmar: " .. entry.name, "danger")
					task.delay(4, function()
						if c.Parent then
							c:SetAttribute("Confirm", nil)
						end
					end)
					return
				end
				local ok, result = pcall(function()
					return ctx.remotes.delete:InvokeServer(entry.id)
				end)
				if ok and typeof(result) == "table" and result.ok then
					setStatus("Borrado.", "success")
					if ctx.onOfficialsChanged then
						ctx.onOfficialsChanged()
					end
					refresh()
				else
					setStatus("No se pudo borrar.", "danger")
				end
			end,
		})
	end

	function refresh()
		for _, child in ipairs(listHolder:GetChildren()) do
			if child:IsA("Frame") then
				child:Destroy()
			end
		end
		local ok, list = pcall(function()
			return ctx.remotes.list:InvokeServer()
		end)
		entries = (ok and typeof(list) == "table") and list or {}
		if #entries == 0 then
			UI.text(listHolder, { text = "Todavia no tienes niveles. Crea uno a partir del nivel elegido en el carrusel, o exporta uno desde el plugin de Studio.", size = 13, tone = "inkDim", wrap = true, height = 40 })
		end
		for i, entry in ipairs(entries) do
			card(entry, i)
		end
	end

	local function crear(data)
		setStatus("Guardando...")
		local ok, result = pcall(function()
			return ctx.remotes.save:InvokeServer(nil, data)
		end)
		if ok and typeof(result) == "table" and result.ok then
			setStatus("Creado: " .. data.meta.name, "success")
			refresh()
		else
			setStatus((ok and typeof(result) == "table" and result.error) or "No se pudo guardar.", "danger")
		end
	end

	newButton.MouseButton1Click:Connect(function()
		-- Sin plantilla: ni una pieza. El INICIO, la META y el suelo se ponen dentro.
		crear(ctx.LevelData.new(nil, { userId = player.UserId, name = player.DisplayName }))
	end)

	copyButton.MouseButton1Click:Connect(function()
		local template = ctx.template()
		if not template then
			setStatus("Elige antes un nivel en el carrusel de Niveles.", "inkSoft")
			return
		end
		crear(ctx.LevelData.new({
			name = (template.name or "Nivel") .. " (copia)",
			theme = template.theme,
			audioId = template.audioId,
			bpm = template.bpm,
			firstBeatOffset = template.firstBeatOffset,
			studsPerBeat = template.studsPerBeat,
			-- Sus piezas (el Tutorial es piezas: suelo, INICIO, META...).
			objects = typeof(template.scene) == "table" and template.scene.objects or nil,
		}, { userId = player.UserId, name = player.DisplayName }))
	end)

	importButton.MouseButton1Click:Connect(function()
		local code = ctx.ShareCode.normalize(codeBox.Text)
		if not code then
			setStatus("Escribe un código de 6 letras y números (sin O ni I).", "danger")
			return
		end
		setStatus("Buscando " .. ctx.ShareCode.pretty(code) .. "...")
		local ok, result = pcall(function()
			return ctx.remotes.import:InvokeServer(code)
		end)
		if ok and typeof(result) == "table" and result.ok then
			setStatus("Listo: " .. (result.name or "el nivel") .. " está en tu lista.", "success")
			codeBox.Text = ""
			refresh()
		else
			setStatus((ok and typeof(result) == "table" and result.error) or "No se pudo abrir el código.", "danger")
		end
	end)

	return { frame = frame, refresh = refresh }
end

return EditorHome
