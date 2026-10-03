--[[
	Interface
	La interfaz del editor (buildUI). Ver el dibujo de abajo.

	Parte del editor (ver Editor/init.luau).
]]

local Players = game:GetService("Players")
local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local LevelData = require(Modules:WaitForChild("LevelData"))
local EditorAccess = require(Modules:WaitForChild("EditorAccess"))
local Groups = require(Modules:WaitForChild("Groups"))
local GameCamera = require(Modules:WaitForChild("GameCamera"))
local World = require(Modules:WaitForChild("World"))
local Review = require(Modules:WaitForChild("Review"))
local Config = require(Modules:WaitForChild("Config"))
local UI = require(script.Parent.Parent:WaitForChild("UI"))
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local Common = require(script.Parent:WaitForChild("Common"))
local Catalog = require(script.Parent:WaitForChild("Catalog"))
local Workshop = require(script.Parent:WaitForChild("Workshop"))
local Scene = require(script.Parent:WaitForChild("Scene"))
local Timeline = require(script.Parent:WaitForChild("Timeline"))
local FreeCamera = require(script.Parent:WaitForChild("FreeCamera"))
local Selection = require(script.Parent:WaitForChild("Selection"))
local History = require(script.Parent:WaitForChild("History"))
local Actions = require(script.Parent:WaitForChild("Actions"))
local Arrange = require(script.Parent:WaitForChild("Arrange"))
local Gizmo = require(script.Parent:WaitForChild("Gizmo"))
local Help = require(script.Parent:WaitForChild("Help"))
local Rhythm = require(script.Parent:WaitForChild("Rhythm"))
local Layers = require(script.Parent:WaitForChild("Layers"))
local Channels = require(script.Parent:WaitForChild("Channels"))
local Motion = require(script.Parent:WaitForChild("Motion"))
local Thumbs = require(script.Parent:WaitForChild("Thumbs"))
local Tour = require(script.Parent:WaitForChild("Tour"))
local Playtest = require(script.Parent:WaitForChild("Playtest"))
local UserInputService = game:GetService("UserInputService")
local COL_W = Common.COL_W
local DOCK_H = Common.DOCK_H
local MARGIN = Common.MARGIN
local TIMELINE_H = Common.TIMELINE_H
local TOP_H = Common.TOP_H
local parseNumber = Common.parseNumber
local ANIMS = Catalog.ANIMS
local CATEGORIES = Catalog.CATEGORIES
local EASINGS = Catalog.EASINGS
local GRID_STEPS = Catalog.GRID_STEPS
local MATERIALS = Catalog.MATERIALS
local SLIDE_DISTANCE = Catalog.SLIDE_DISTANCE
local prefabItems = Catalog.prefabItems
local themed = Catalog.themed
local buildRoute = Scene.buildRoute
local rebuildScene = Scene.rebuildScene
local applyFog = Timeline.applyFog
local headAt = Timeline.headAt
local jumpCorner = Timeline.jumpCorner
local setPlaying = Timeline.setPlaying
local setTime = Timeline.setTime
local focusOn = FreeCamera.focusOn
local frameLevel = FreeCamera.frameLevel
local clearSelection = Selection.clearSelection
local partsOf = Selection.partsOf
local pivotOf = Selection.pivotOf
local refreshHighlights = Selection.refreshHighlights
local selectGroup = Selection.selectGroup
local selectedList = Selection.selectedList
local redo = History.redo
local snapshot = History.snapshot
local undo = History.undo
local collectData = Actions.collectData
local copySelection = Actions.copySelection
local deleteSelection = Actions.deleteSelection
local moveSelection = Actions.moveSelection
local paintSelection = Actions.paintSelection
local paste = Actions.paste
local rotateSelection = Actions.rotateSelection
local save = Actions.save
local scaleSelection = Actions.scaleSelection
local setAnimAttr = Actions.setAnimAttr
local setAnimation = Actions.setAnimation

local Interface = {}

-- El estado del editor abierto (nil si esta cerrado); lo pone init.
local S = nil
function Interface.bind(state)
	S = state
end

----------------------------------------------------------------------
-- Interfaz
----------------------------------------------------------------------

--[[
	La interfaz (organizacion de Geometry Dash, acabado de Dancing Line):

	  +--------------------------------------------------------------+
	  | Deshacer Rehacer        [nombre]      Guardar Probar Aqui Salir|  barra superior
	  +------+---------------------------------------------+----------+
	  |Constr|                                             | Copiar   |
	  |Editar|              (el mundo)                     | Pegar    |  columnas
	  |Borrar|                                             | Duplicar |
	  |------|                                             | Borrar   |
	  |Rejill|                                             | Soltar   |
	  |Capa  |   [> |< >| 0.00 s ====o======= ir a  Cam ]  |          |  linea de tiempo
	  |Paisaj|   [ pestanas ...................... info  ] |          |  dock: pestanas
	  |      |   [ fichas / paginas de la pestana         ] |          |  dock: contenido
	  +------+---------------------------------------------+----------+

	Todo vive en la tabla `ui` (limite de 200 locales por funcion). Las
	medidas (TOP_H, COL_W, DOCK_H, TIMELINE_H, MARGIN) estan arriba, con
	las constantes: la camara las necesita para encuadrar en el hueco.
]]
local function buildUI()
	local gui = Instance.new("ScreenGui")
	gui.Name = "DancingLineEditor"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 20
	gui.Parent = player:WaitForChild("PlayerGui")
	S.gui = gui
	local ui: { [string]: any } = {}
	S.ui = ui

	-- En pantallas pequenas (tablet, movil) toda la interfaz se encoge a la
	-- vez. Las medidas de Common siguen siendo las de 1280 x 720; lo que
	-- tapa la interfaz se multiplica por S.uiScale (FreeCamera). Nunca
	-- menos de 0.75: mas chico ya no se lee ni se acierta con el dedo.
	ui.scale = Instance.new("UIScale")
	ui.scale.Parent = gui
	local function fitScale()
		local viewport = camera.ViewportSize
		local s = math.clamp(math.min(viewport.X / 1280, viewport.Y / 720), 0.75, 1)
		ui.scale.Scale = s
		S.uiScale = s
	end
	fitScale()

	--[[
		Descripciones al pasar el raton: que hace cada boton y su atajo,
		como en Geometry Dash. tip(objeto, texto). La pastilla sigue al
		raton y nunca se sale de la pantalla.
	]]
	ui.tooltip = UI.panel(gui, { name = "Tooltip", size = UDim2.new(0, 0, 0, 26), anchor = Vector2.new(0, 0), radius = 8, visible = false, transparency = 0 })
	ui.tooltip.AutomaticSize = Enum.AutomaticSize.X
	ui.tooltip.ZIndex = 60
	UI.pad(ui.tooltip, 0, 10)
	local tooltipLabel = UI.text(ui.tooltip, { size = 12, font = UI.font.bold, height = 26, width = UDim2.new(0, 0, 1, 0) })
	tooltipLabel.AutomaticSize = Enum.AutomaticSize.X
	tooltipLabel.ZIndex = 61
	local function placeTooltip()
		local k = S.uiScale or 1
		local mouse = UserInputService:GetMouseLocation() / k
		local screen = gui.AbsoluteSize / k
		local w = ui.tooltip.AbsoluteSize.X / k
		ui.tooltip.Position = UDim2.new(0, math.min(mouse.X + 14, screen.X - w - 8), 0, math.min(mouse.Y + 18, screen.Y - 34))
	end
	local function tip(obj, text)
		obj.MouseEnter:Connect(function()
			if Tour.isRunning() then
				return
			end
			tooltipLabel.Text = text
			ui.tooltip.Visible = true
			placeTooltip()
		end)
		obj.MouseMoved:Connect(placeTooltip)
		obj.MouseLeave:Connect(function()
			ui.tooltip.Visible = false
		end)
		return obj
	end
	S.tip = tip
	table.insert(S.connections, camera:GetPropertyChangedSignal("ViewportSize"):Connect(fitScale))

	-- El rectangulo de la seleccion por barrido.
	ui.marquee = Instance.new("Frame")
	ui.marquee.Name = "Marquee"
	ui.marquee.BackgroundColor3 = Color3.fromRGB(110, 232, 255)
	ui.marquee.BackgroundTransparency = 0.8
	ui.marquee.BorderSizePixel = 0
	ui.marquee.Visible = false
	ui.marquee.ZIndex = 5
	ui.marquee.Parent = gui
	UI.stroke(ui.marquee, Color3.fromRGB(110, 232, 255), 1.5, 0.2)

	------------------------------------------------------------------
	-- Piezas de interfaz reutilizadas (fichas, columnas, filas)
	------------------------------------------------------------------

	-- Un contenedor transparente con lista (vertical u horizontal).
	local function box(parent, order, size, horizontal, gap)
		local f = Instance.new("Frame")
		f.BackgroundTransparency = 1
		f.Size = size
		f.LayoutOrder = order or 0
		f.Parent = parent
		UI.list(f, gap or 4, horizontal)
		return f
	end

	-- Una ficha (boton de rejilla), como las de GD: texto corto, fondo suave.
	local function tile(parent, text, order, onClick, role)
		return UI.button(parent, { text = text, size = 12, order = order, role = role or "choice", radius = 10, onClick = onClick })
	end

	-- Una rejilla de fichas de `columns` columnas y `rows` filas.
	local function grid(parent, order, columns, rows, cellH, width)
		local f = Instance.new("Frame")
		f.BackgroundTransparency = 1
		f.Size = UDim2.new(width and 0 or 1, width or 0, 0, rows * cellH + (rows - 1) * 4)
		f.LayoutOrder = order
		f.Parent = parent
		local layout = Instance.new("UIGridLayout")
		layout.CellSize = UDim2.new(1 / columns, -4, 0, cellH)
		layout.CellPadding = UDim2.new(0, 4, 0, 4)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = f
		return f
	end

	-- Una columna del dock: lista vertical de ancho fijo con titulo.
	local function column(parent, order, width, title)
		local c = box(parent, order, UDim2.new(0, width, 1, 0), false, 4)
		if title then
			UI.text(c, { text = title, size = 11, tone = "inkDim", order = 0, height = 14, align = "Left" })
		end
		return c
	end

	-- Fila "etiqueta + caja numerica + boton opcional". Los numeros
	-- aceptan coma; Group/Target son enteros (0 quita).
	local function numberRow(parent, order, label, attr, extraLabel, extra)
		local row = box(parent, order, UDim2.new(1, 0, 0, 26), true, 4)
		UI.text(row, { text = label, size = 11, tone = "inkDim", order = 1, width = UDim2.new(0, 60, 1, 0), align = "Left" })
		local input = UI.textBox(row, { name = attr, width = UDim2.new(0, 58, 1, 0), size = 12, radius = 8, placeholder = "0" })
		input.LayoutOrder = 2
		input.FocusLost:Connect(function()
			local v = parseNumber(input.Text)
			if v and (attr == "Group" or attr == "Target") then
				v = math.clamp(math.floor(v), 0, 9999)
				if v > 0 then
					S.group = v
				end
				if #selectedList() > 0 then
					setAnimAttr(attr, v > 0 and v or nil)
				end
			elseif v then
				setAnimAttr(attr, v)
			elseif S.onSelectionChanged then
				S.onSelectionChanged()
			end
		end)
		if extra then
			UI.button(row, { text = extraLabel, size = 11, order = 3, width = UDim2.new(1, -126, 1, 0), radius = 8, onClick = extra })
		end
		return row, input
	end

	local function rgb(c)
		if typeof(c) ~= "Color3" then
			return "tema"
		end
		return string.format("%d, %d, %d", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
	end

	------------------------------------------------------------------
	-- Barra superior
	------------------------------------------------------------------
	ui.top = UI.panel(gui, {
		name = "Top", size = UDim2.new(1, -MARGIN * 2, 0, TOP_H), position = UDim2.new(0.5, 0, 0, MARGIN),
		anchor = Vector2.new(0.5, 0), padding = 5, paddingX = 8, radius = 12,
	})
	-- Los botones de Roblox (menu, chat, microfono) viven arriba a la
	-- izquierda y el editor ignora el inset: lo nuestro empieza despues de
	-- ellos para que no quede nada debajo.
	local robloxBar = game:GetService("GuiService"):GetGuiInset().Y > 0 and 200 or 0
	local topLeft = box(ui.top, 1, UDim2.new(0, 288, 1, 0), true, 5)
	topLeft.Position = UDim2.new(0, robloxBar, 0, 0)
	topLeft.Position = UDim2.new(0, 0, 0, 0)
	local topRight = box(ui.top, 2, UDim2.new(0, 392, 1, 0), true, 5)
	topRight.AnchorPoint = Vector2.new(1, 0)
	topRight.Position = UDim2.new(1, 0, 0, 0)
	tip(UI.button(topLeft, { name = "Undo", text = "Deshacer", size = 12, order = 1, width = UDim2.new(0, 90, 1, 0), radius = 9, onClick = undo }), "Deshacer el último paso (Ctrl+Z)")
	tip(UI.button(topLeft, { name = "Redo", text = "Rehacer", size = 12, order = 2, width = UDim2.new(0, 90, 1, 0), radius = 9, onClick = redo }), "Rehacer (Ctrl+Y)")
	-- La ayuda (Editor/Help): primeros pasos y todos los controles.
	tip(UI.button(topLeft, { name = "HelpButton", text = "?", size = 13, order = 3, width = UDim2.new(0, 31, 1, 0), radius = 9, onClick = function()
		ui.help.Visible = not ui.help.Visible
	end }), "Todos los atajos y controles")
	-- La guia paso a paso (Editor/Tour): solo cuando se pide.
	tip(UI.button(topLeft, { name = "GuideButton", text = "Guía", size = 12, order = 4, width = UDim2.new(0, 56, 1, 0), radius = 9, role = "primary", onClick = function()
		ui.help.Visible = false
		Tour.start(UI)
	end }), "Guía paso a paso: te enseña todas las herramientas")
	-- El Revisor (ver Review y el panel de abajo).
	tip(UI.button(topLeft, { name = "ReviewButton", text = "Revisar", size = 12, order = 5, width = UDim2.new(0, 72, 1, 0), radius = 9, onClick = function()
		ui.help.Visible = false
		ui.review.Visible = true
		S.runReview()
	end }), "Todo lo que está mal o es sospechoso en el nivel, antes de publicarlo")
	ui.help = UI.panel(gui, {
		name = "Help", size = UDim2.new(0, 520, 0, 420), position = UDim2.new(0.5, 0, 0.5, 0),
		anchor = Vector2.new(0.5, 0.5), padding = 12, paddingX = 14, radius = 14, visible = false,
	})
	UI.list(ui.help, 8)
	UI.text(ui.help, { text = "Cómo se usa el editor", size = 15, font = UI.font.bold, order = 1, height = 22 })
	local helpScroll = Instance.new("ScrollingFrame")
	helpScroll.BackgroundTransparency = 1
	helpScroll.BorderSizePixel = 0
	helpScroll.Size = UDim2.new(1, 0, 1, -72)
	helpScroll.CanvasSize = UDim2.new()
	helpScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	helpScroll.ScrollBarThickness = 4
	helpScroll.LayoutOrder = 2
	helpScroll.Parent = ui.help
	UI.list(helpScroll, 4)
	local helpOrder = 0
	for _, section in ipairs(Help) do
		helpOrder += 1
		UI.text(helpScroll, { text = section.title, size = 13, font = UI.font.bold, order = helpOrder, height = 20, align = "Left" })
		for _, line in ipairs(section.lines) do
			helpOrder += 1
			local label = UI.text(helpScroll, { text = line, size = 11, tone = "inkSoft", order = helpOrder, height = 0, wrap = true, align = "Left" })
			label.Size = UDim2.new(1, -8, 0, 0)
			label.AutomaticSize = Enum.AutomaticSize.Y
		end
	end
	UI.button(ui.help, { text = "Cerrar", size = 12, order = 3, height = 30, radius = 9, onClick = function()
		ui.help.Visible = false
	end })

	--[[
		EL REVISOR (ver Review). Un sitio donde enterarse de todo lo que
		está mal antes de publicar, en vez de descubrirlo probando veinte
		veces. Cada problema es un botón: lleva el cursor al segundo y la
		cámara al sitio, que es la mitad del trabajo de arreglarlo.

		Lo importante: el Revisor no inventa reglas sobre si un nivel se
		puede jugar. Hace correr la ruta por el MISMO juez que juzga la
		partida, así que no puede contradecir al servidor.
	]]
	ui.review = UI.panel(gui, {
		name = "Review", size = UDim2.new(0, 560, 0, 430), position = UDim2.new(0.5, 0, 0.5, 0),
		anchor = Vector2.new(0.5, 0.5), padding = 12, paddingX = 14, radius = 14, visible = false,
	})
	UI.list(ui.review, 8)
	UI.text(ui.review, { text = "Revisar el nivel", size = 15, font = UI.font.bold, order = 1, height = 22 })
	ui.reviewSummary = UI.text(ui.review, { size = 12, tone = "inkSoft", order = 2, height = 18 })
	local reviewScroll = Instance.new("ScrollingFrame")
	reviewScroll.BackgroundTransparency = 1
	reviewScroll.BorderSizePixel = 0
	reviewScroll.Size = UDim2.new(1, 0, 1, -94)
	reviewScroll.CanvasSize = UDim2.new()
	reviewScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	reviewScroll.ScrollBarThickness = 4
	reviewScroll.LayoutOrder = 3
	reviewScroll.Parent = ui.review
	UI.list(reviewScroll, 6)

	local REVIEW_TONE = {
		error = Color3.fromRGB(255, 110, 120),
		warn = Color3.fromRGB(255, 196, 92),
		info = Color3.fromRGB(150, 196, 230),
	}
	local REVIEW_MARK = { error = "✖", warn = "⚠", info = "•" }

	S.runReview = function()
		for _, child in ipairs(reviewScroll:GetChildren()) do
			if not child:IsA("UIListLayout") then
				child:Destroy()
			end
		end
		local ok, problems = pcall(Review.check, collectData(), S.id or "review")
		if not ok then
			ui.reviewSummary.Text = "El Revisor falló: " .. tostring(problems)
			return nil
		end
		local text, tone = Review.summary(problems)
		ui.reviewSummary.Text = text
		ui.reviewSummary.TextColor3 = tone == "danger" and REVIEW_TONE.error
			or (tone == "success" and Color3.fromRGB(120, 230, 160) or REVIEW_TONE.warn)
		for i, problem in ipairs(problems) do
			local row = UI.button(reviewScroll, {
				text = "", size = 11, order = i, height = 0, radius = 9, role = "ghost",
				onClick = function()
					--[[
						Ir al problema: el cursor al segundo y la camara al
						sitio. Un problema sin sitio (el presupuesto de
						partes, por ejemplo) no mueve nada.
					]]
					if problem.at then
						setTime(math.max(problem.at, 0))
					end
					if problem.where then
						FreeCamera.focusOn(problem.where)
					end
					if problem.at or problem.where then
						ui.review.Visible = false
					end
				end,
			})
			row.Size = UDim2.new(1, -8, 0, 0)
			row.AutomaticSize = Enum.AutomaticSize.Y
			row.TextXAlignment = Enum.TextXAlignment.Left
			row.TextWrapped = true
			row.TextColor3 = REVIEW_TONE[problem.kind] or REVIEW_TONE.info
			local ir = (problem.at or problem.where) and "   →  ir ahí" or ""
			row.Text = string.format("%s  %s%s", REVIEW_MARK[problem.kind] or "•", problem.text, ir)
			UI.pad(row, 6, 8)
		end
		return problems
	end

	local reviewRow = box(ui.review, 4, UDim2.new(1, 0, 0, 30), true, 6)
	UI.button(reviewRow, { text = "Volver a revisar", size = 12, order = 1, width = UDim2.new(0.5, -3, 1, 0), radius = 9, onClick = function()
		S.runReview()
	end })
	UI.button(reviewRow, { text = "Cerrar", size = 12, order = 2, width = UDim2.new(0.5, -3, 1, 0), radius = 9, onClick = function()
		ui.review.Visible = false
	end })

	ui.nameBox = UI.textBox(ui.top, { name = "LevelName", text = S.data.meta.name, width = UDim2.new(0, 220, 1, 0), size = 14, radius = 9 })
	ui.nameBox.AnchorPoint = Vector2.new(0.5, 0)
	ui.nameBox.Position = UDim2.new(0.5, 0, 0, 0)
	ui.nameBox.TextXAlignment = Enum.TextXAlignment.Center
	ui.nameBox.FocusLost:Connect(function()
		if #ui.nameBox.Text > 0 then
			S.data.meta.name = ui.nameBox.Text:sub(1, LevelData.MAX_NAME)
			S.dirty = true
		end
	end)

	-- Vista previa del texto en pantalla (marcadores Text), arriba al centro.
	ui.textPreview = UI.panel(gui, { name = "TextPreview", size = UDim2.new(0, 0, 0, 44), position = UDim2.new(0.5, 0, 0, 70), anchor = Vector2.new(0.5, 0), radius = 22, visible = false })
	ui.textPreview.AutomaticSize = Enum.AutomaticSize.X
	UI.pad(ui.textPreview, 0, 20)
	ui.textPreviewLabel = UI.text(ui.textPreview, { size = 18, font = UI.font.display, height = 44, width = UDim2.new(0, 0, 1, 0) })
	ui.textPreviewLabel.AutomaticSize = Enum.AutomaticSize.X

	ui.status = UI.text(gui, {
		size = 12, font = UI.font.bold, tone = "inkSoft", align = "Left",
		position = UDim2.new(0, MARGIN + COL_W + 12, 0, MARGIN + TOP_H + 4), width = UDim2.new(0, 600, 0, 18),
	})
	ui.status.TextStrokeTransparency = 0.7
	local function status(text, tone)
		ui.status.Text = text or ""
		UI.bind(ui.status, function(p) ui.status.TextColor3 = p[tone or "inkSoft"] end)
	end
	S.status = status

	-- Una accion que necesita algo elegido lo dice en vez de no hacer nada.
	local function needs(n, what)
		if #selectedList() < n then
			status(string.format("%s necesita %s.", what, n == 1 and "algo elegido" or (tostring(n) .. " piezas elegidas o más")), "inkSoft")
			return false
		end
		return true
	end

	tip(UI.button(topRight, { name = "Save", text = "Guardar", size = 12, order = 1, width = UDim2.new(0, 78, 1, 0), radius = 9, role = "primary", onClick = function() save(status) end }), "Guardar el nivel (Ctrl+S)")
	--[[
		Probar guarda antes. Si no se puede guardar (por ejemplo, la espera
		entre guardados de un jugador) pero el nivel ya existe, se prueba
		igual con lo que hay ahora, sin guardarlo: el editor recuerda al
		volver que quedan cambios sin guardar (view.dirty). Un nivel nuevo
		necesita guardarse una vez para tener id.
	]]
	--[[
		Probar en el juego de verdad: antes pasa el Revisor, y si hay ERRORES
		no se sale. No es por mandón: un nivel cuya propia ruta no llega al
		final no se arregla jugándolo veinte veces, y este botón además
		guarda y puede dejar el nivel verificado. Los avisos no frenan nada.

		"Probar aquí" (P, dentro del editor) sigue libre: ése es el camino
		rápido para mirar qué pasa, y es justo lo que hace falta cuando algo
		está roto.
	]]
	local function playTest(from)
		local problems = S.runReview and S.runReview()
		if problems and Review.blocking(problems) > 0 then
			ui.review.Visible = true
			status(select(1, Review.summary(problems)) .. " · mira el Revisor", "danger")
			return
		end
		if save(status) then
			S.ctx.onPlay(S.id, S.data, from, S.testSpeed)
		elseif S.id then
			S.ctx.onPlay(S.id, collectData(), from, S.testSpeed)
		end
	end
	-- P prueba, Shift+P prueba aqui (Input).
	S.playTest = playTest
	tip(UI.button(topRight, { name = "Play", text = "Probar", size = 12, order = 2, width = UDim2.new(0, 66, 1, 0), radius = 9, onClick = function()
		playTest(nil)
	end }), "Jugar desde el principio (guarda antes)")
	-- Probar desde el segundo del cursor: la linea arranca ahi y no cuenta.
	-- Probar aqui: dentro del editor, sin salir, desde el cursor
	-- (Editor/Playtest). Lo que hay en la escena ahora, sin guardar.
	tip(UI.button(topRight, { name = "PlayHere", text = "Probar aquí", size = 12, order = 3, width = UDim2.new(0, 92, 1, 0), radius = 9, onClick = function()
		Playtest.start(S.time)
	end }), "Jugar aquí mismo desde el cursor, sin salir del editor (P; Shift+P desde el principio)")
	-- Velocidad de la prueba: 1x, 0.75x, 0.5x (lento para practicar un
	-- pasaje; no cuenta como corrida ni verifica el nivel).
	S.testSpeed = S.testSpeed or 1
	local speedButton
	speedButton = UI.button(topRight, { name = "Speed", text = string.format("%.2gx", S.testSpeed), size = 12, order = 4, width = UDim2.new(0, 52, 1, 0), radius = 9, onClick = function()
		S.testSpeed = S.testSpeed == 1 and 0.75 or (S.testSpeed == 0.75 and 0.5 or 1)
		speedButton.Text = string.format("%.2gx", S.testSpeed)
		status(S.testSpeed == 1 and "Probar a velocidad normal." or string.format("Probar a %.2gx: más lento, no cuenta ni verifica.", S.testSpeed), "inkSoft")
	end })
	ui.exitButton = UI.button(topRight, { name = "Exit", text = "Salir", size = 12, order = 5, width = UDim2.new(0, 60, 1, 0), radius = 9, role = "ghost", onClick = function()
		if S.dirty then
			if S.exitArmed then
				S.ctx.onExit()
			else
				S.exitArmed = true
				status("Hay cambios sin guardar: Guardar, o Salir otra vez para descartar.", "danger")
				task.delay(5, function() if S then S.exitArmed = false end end)
			end
		else
			S.ctx.onExit()
		end
	end })
	tip(speedButton, "Velocidad de la prueba: 1x, 0.75x, 0.5x (lento no cuenta)")
	tip(ui.exitButton, "Volver al menú")

	------------------------------------------------------------------
	-- Columna izquierda: modos y vista
	------------------------------------------------------------------
	ui.left = UI.panel(gui, {
		name = "Left", size = UDim2.new(0, COL_W, 1, -(MARGIN * 3 + TOP_H)), position = UDim2.new(0, MARGIN, 0, MARGIN * 2 + TOP_H),
		anchor = Vector2.new(0, 0), padding = 8, paddingX = 8, radius = 12,
	})
	UI.list(ui.left, 6)
	ui.modeButtons = {}
	for i, mode in ipairs({ { "route", "Camino" }, { "build", "Construir" }, { "edit", "Editar" }, { "delete", "Borrar" }, { "rhythm", "Ritmo" } }) do
		ui.modeButtons[mode[1]] = tip(UI.button(ui.left, {
			name = "Mode_" .. mode[1], text = mode[2], size = 13, order = i, height = 36, role = "choice", radius = 10,
			onClick = function() S.setMode(mode[1]) end,
		}), ({
			route = "Camino (5): pinta la ruta a mano, clic a clic",
			build = "Construir (1): coloca piezas del catálogo",
			edit = "Editar (2): elige y cambia lo que ya está",
			delete = "Borrar (3): toca una pieza para quitarla",
			rhythm = "Ritmo (4): marca los giros con la música",
		})[mode[1]])
	end
	-- Girar la pieza antes de colocarla (Q/E con teclado).
	S.turnPiece = function(degrees)
		S.yaw = (S.yaw + degrees) % 360
		S.status(string.format("La pieza se colocará girada %d°.", S.yaw), "inkSoft")
	end
	ui.turnPieceButton = UI.button(ui.left, { name = "TurnPiece", text = "↻ Girar pieza", size = 12, order = 5, height = 28, radius = 9, onClick = function()
		S.turnPiece(90)
	end })
	ui.hint = UI.text(ui.left, { size = 11, tone = "inkDim", order = 6, height = 72, wrap = true, align = "Left" })
	ui.hint.TextYAlignment = Enum.TextYAlignment.Top
	ui.hint.LineHeight = 1.25
	UI.text(ui.left, { text = "Vista", size = 11, tone = "inkDim", order = 7, height = 14, align = "Left" }).Name = "ViewLabel"
	tip(ui.turnPieceButton, "Girar la pieza antes de colocarla (Q / E)")
	-- Cuanto sube o baja la capa de una vez: nunca menos de medio stud,
	-- aunque la rejilla este en 0.1 para rematar detalles.
	S.layerStep = function()
		return math.max(S.step, 0.5)
	end
	-- El siguiente paso de rejilla. Tambien con la tecla X, para no tener
	-- que bajar el raton al dock cada vez que se afina algo.
	S.nextStep = function()
		local i = table.find(GRID_STEPS, S.step) or 3
		S.step = GRID_STEPS[(i % #GRID_STEPS) + 1]
		ui.stepButton.Text = "Rejilla " .. tostring(S.step)
		status("Rejilla de " .. tostring(S.step) .. " studs.", "inkSoft")
	end
	ui.stepButton = UI.button(ui.left, { text = "Rejilla 2", size = 12, order = 8, height = 28, radius = 9, onClick = function()
		S.nextStep()
	end })
	local layerRow = box(ui.left, 9, UDim2.new(1, 0, 0, 28), true, 4)
	--[[
		La capa de construccion (la altura del plano): botones y [ ].

		La capa NO se mueve con el paso de rejilla: con la rejilla fina
		(0.1) subir de 0.1 en 0.1 no se nota y parece que el boton esta
		roto. Sube de medio stud para arriba, y el valor se redondea para
		no arrastrar decimales (0.1 + 0.1 + 0.1 no es exactamente 0.3).
	]]
	S.setLayer = function(value)
		S.layer = math.floor(value * 100 + 0.5) / 100
		local entero = math.abs(S.layer - math.floor(S.layer + 0.5)) < 1e-6
		ui.layerLabel.Text = entero and string.format("Capa %d", S.layer) or string.format("Capa %.2f", S.layer)
	end
	-- La capa, a la altura de lo que señala el raton (boton "Capa aquí" o C).
	S.layerHere = function()
		local onPlane, hit = FreeCamera.pick()
		if hit and hit.Normal.Y > 0.7 then
			S.setLayer(hit.Position.Y)
			status(string.format("Capa a %s: la altura de lo que señalas.", tostring(S.layer)), "success")
		elseif onPlane then
			S.setLayer(0)
			status("Capa a 0: no hay nada bajo el ratón, así que al suelo.", "inkSoft")
		end
	end
	tip(UI.button(layerRow, { text = "▼", size = 12, order = 1, width = UDim2.new(0, 26, 1, 0), radius = 9, onClick = function()
		S.setLayer(S.layer - S.layerStep())
	end }), "Bajar la capa de construcción ( [ )")
	ui.layerLabel = UI.text(layerRow, { text = "Capa 0", size = 11, order = 2, width = UDim2.new(1, -60, 1, 0) })
	tip(UI.button(layerRow, { text = "▲", size = 12, order = 3, width = UDim2.new(0, 26, 1, 0), radius = 9, onClick = function()
		S.setLayer(S.layer + S.layerStep())
	end }), "Subir la capa de construcción ( ] )")
	--[[
		LA ALTURA SE SEÑALA, NO SE ESCRIBE. Lo mejor del sistema de
		construccion de Theme Park Tycoon 2 no es su rejilla: es que para
		construir a la altura de algo apuntas a ese algo. Subir con ▲▼ hasta
		la altura de una pieza que ya esta puesta es contar a ciegas; esto
		pone la capa en la cara que estas señalando, de una.
	]]
	ui.layerHereButton = tip(UI.button(ui.left, {
		name = "LayerHere", text = "Capa aquí (C)", size = 12, order = 9.2, height = 28, radius = 9,
		onClick = function() S.layerHere() end,
	}), "Pone la capa a la altura de la cara que señala el ratón (tecla C)")
	--[[
		Las ayudas de la ruta (flechas de giro, diamantes y el segundo de
		cada esquina) y las zonas del 10%. Vienen apagadas: mientras se
		construye se plantan encima del nivel y no se pueden quitar a mano,
		porque son parte de la ruta y no piezas.
	]]
	ui.guidesButton = UI.button(ui.left, { name = "GuidesButton", text = "Ayudas", size = 12, order = 9.5, height = 28, radius = 9, role = "choice", onClick = function()
		S.showGuides = not S.showGuides
		UI.setActive(ui.guidesButton, S.showGuides)
		buildRoute()
	end })
	tip(ui.guidesButton, "Flechas de giro, diamantes y el segundo de cada esquina")
	UI.setActive(ui.guidesButton, S.showGuides)
	--[[
		VER LOS CRUCES. Desde que el lado del giro lo decide el suelo
		(World.turnInto), un nivel puede tener rutas de verdad, pero había que
		construirlas a ciegas. Esto marca el camino con lo que pasaría si el
		jugador tocara en cada punto: cian la ruta normal, magenta un ramal
		hacia el otro lado, rojo que ahí doblar mata.
	]]
	ui.forksButton = UI.button(ui.left, { name = "ForksButton", text = "Cruces", size = 12, order = 9.65, height = 28, radius = 9, role = "choice", onClick = function()
		S.showForks = not S.showForks
		UI.setActive(ui.forksButton, S.showForks)
		buildRoute()
		applyFog()
		if not S.showForks then
			status("Cruces apagados.", "inkSoft")
		end
	end })
	tip(ui.forksButton, "Marca el camino con lo que pasaría al doblar en cada punto: cian la ruta normal, magenta un ramal, rojo que ahí se muere")
	UI.setActive(ui.forksButton, S.showForks)
	S.onForksCounted = function(libres, ramales, muertos)
		if not S.showForks then
			return
		end
		if ramales > 0 then
			status(string.format("Cruces: %d puntos llevan a un ramal (magenta), %d siguen la ruta (cian), %d matan (rojo).",
				ramales, libres, muertos), "success")
		else
			status(string.format("Cruces: ningún ramal todavía. %d puntos siguen la ruta (cian) y %d matan (rojo). Cuelga suelo a un lado del camino para abrir una ruta alternativa.",
				libres, muertos), "inkSoft")
		end
	end
	ui.zonesButton = UI.button(ui.left, { name = "ZonesButton", text = "Zonas 10%", size = 12, order = 9.7, height = 28, radius = 9, role = "choice", onClick = function()
		S.showZones = not S.showZones
		UI.setActive(ui.zonesButton, S.showZones)
		buildRoute()
	end })
	tip(ui.zonesButton, "Parte el camino en franjas de color cada 10% de la canción")
	UI.setActive(ui.zonesButton, S.showZones)
	--[[
		El TALLER: el lienzo de baldosas que no se acaba y su clima (ver
		Workshop). No son parte del nivel: solo cambian como se trabaja, y
		no se guardan con el.
	]]
	--[[
		La rejilla de antes (las lineas de neon y el plano). Ahora viene
		APAGADA: el cursor es la huella de la pieza y el palo que dice a que
		altura (ver Scene.updateCursor), que es lo que de verdad hace falta.
		La rejilla sigue aqui para quien la quiera para alinear a ojo.
	]]
	ui.planeButton = UI.button(ui.left, {
		name = "PlaneButton", text = "Rejilla", size = 12, order = 9.75, height = 28, radius = 9, role = "choice",
		onClick = function()
			S.showPlane = not S.showPlane
			UI.setActive(ui.planeButton, S.showPlane)
		end,
	})
	tip(ui.planeButton, "Las líneas y el plano de la capa (antes salían siempre)")
	UI.setActive(ui.planeButton, S.showPlane == true)

	local shopRow = grid(ui.left, 9.8, 2, 1, 28)
	ui.canvasButton = tip(tile(shopRow, "Lienzo", 1, function()
		S.showCanvas = S.showCanvas == false
		UI.setActive(ui.canvasButton, S.showCanvas)
		status(S.showCanvas and "Lienzo puesto." or "Lienzo quitado.", "inkSoft")
	end, "choice"), "El suelo de baldosas del taller, que no se acaba (no es parte del nivel)")
	ui.canvasButton.Name = "CanvasButton"
	UI.setActive(ui.canvasButton, S.showCanvas ~= false)
	ui.weatherButton = tip(tile(shopRow, Workshop.describeWeather(S.weather), 2, function()
		ui.weatherButton.Text = Workshop.nextWeather()
		UI.setActive(ui.weatherButton, S.weather ~= "nada")
	end, "choice"), "Nieve o motas en el taller: solo decorado, no sale en la partida")
	ui.weatherButton.Name = "WeatherButton"
	UI.setActive(ui.weatherButton, S.weather ~= "nada")
	ui.sceneryButton = UI.button(ui.left, { name = "SceneryButton", text = "Paisaje", size = 12, order = 10, height = 28, radius = 9, role = "choice", onClick = function()
		S.showScenery = not S.showScenery
		UI.setActive(ui.sceneryButton, S.showScenery)
		buildRoute()
		-- buildRoute pone la niebla del tema; la del taller vuelve aqui.
		applyFog()
	end })
	UI.setActive(ui.sceneryButton, S.showScenery)
	tip(ui.stepButton, "Paso de la rejilla al mover y colocar")
	-- Seguir la linea: mientras suena la cancion, la camara va con ella.
	ui.followButton = tip(UI.button(ui.left, { name = "FollowButton", text = "Seguir línea", size = 12, order = 11, height = 28, radius = 9, role = "choice", onClick = function()
		S.setFollow(not S.follow)
	end }), "La cámara sigue a la línea mientras suena la canción (L)")
	S.setFollow = function(on)
		S.follow = on == true
		UI.setActive(ui.followButton, S.follow)
		status(S.follow and "La cámara sigue a la línea al reproducir." or "Cámara libre.", "inkSoft")
	end
	UI.setActive(ui.followButton, S.follow == true)
	-- Vista jugador: el contorno de lo que vera la camara del juego.
	ui.playerViewButton = tip(UI.button(ui.left, { name = "PlayerViewButton", text = "Vista jugador", size = 12, order = 12, height = 28, radius = 9, role = "choice", onClick = function()
		S.setPlayerView(not S.playerView)
	end }), "Marca en el suelo lo que verá el jugador en este segundo (V)")
	S.setPlayerView = function(on)
		S.playerView = on == true
		UI.setActive(ui.playerViewButton, S.playerView)
	end
	UI.setActive(ui.playerViewButton, S.playerView == true)
	tip(ui.sceneryButton, "Mostrar u ocultar el paisaje del tema")

	------------------------------------------------------------------
	-- Columna derecha: acciones sobre la seleccion
	------------------------------------------------------------------
	ui.right = UI.panel(gui, {
		name = "Right", size = UDim2.new(0, COL_W, 1, -(MARGIN * 3 + TOP_H)), position = UDim2.new(1, -MARGIN, 0, MARGIN * 2 + TOP_H),
		anchor = Vector2.new(1, 0), padding = 8, paddingX = 8, radius = 12,
	})
	UI.list(ui.right, 6)
	UI.text(ui.right, { text = "Selección", size = 11, tone = "inkDim", order = 0, height = 14, align = "Left" })
	for i, action in ipairs({
		{ "Copiar", copySelection },
		{ "Pegar", paste },
		{ "Duplicar", function() copySelection() paste() end },
		{ "Borrar", deleteSelection },
		{ "Soltar", clearSelection },
		{ "Centrar (F)", function()
			local list = selectedList()
			if #list > 0 then focusOn(pivotOf(list[1]).Position) end
		end },
		{ "Ver todo (G)", frameLevel },
		{ "Copiar estado", function()
			if Actions.copyState() then
				status("Estado copiado: elige otras piezas y pulsa Pegar estado.", "success")
			else
				status("Elige una pieza para copiar su estado.", "inkSoft")
			end
		end },
		{ "Pegar estado", function()
			if Actions.pasteState() then
				status("Estado pegado (Ctrl+Z lo deshace).", "success")
			else
				status(S.stateClipboard and "Elige las piezas donde pegarlo." or "Primero copia el estado de una pieza.", "inkSoft")
			end
		end },
	}) do
		local b = UI.button(ui.right, { text = action[1], size = 12, order = i, height = 30, radius = 9, onClick = action[2] })
		local tips = {
			Copiar = "Copiar lo elegido (Ctrl+C)", Pegar = "Pegar (Ctrl+V)", Duplicar = "Copiar y pegar a la vez",
			Borrar = "Borrar lo elegido (Supr)", Soltar = "Dejar de elegir (Esc)",
			["Copiar estado"] = "Copiar cómo se comporta la pieza: animaciones, grupos, color (Ctrl+Shift+C)",
			["Pegar estado"] = "Dar ese comportamiento a lo elegido, sin moverlo (Ctrl+Shift+V)",
		}
		if tips[action[1]] then
			tip(b, tips[action[1]])
		end
	end
	-- Para pantallas sin teclado: lo que hacen Shift y el barrido del raton.
	ui.addButton = UI.button(ui.right, { text = "Sumar (Shift)", size = 12, order = 10, height = 30, radius = 9, role = "choice", onClick = function()
		S.addMode = not S.addMode
		UI.setActive(ui.addButton, S.addMode == true)
	end })
	ui.sweepButton = UI.button(ui.right, { text = "Barrer", size = 12, order = 11, height = 30, radius = 9, role = "choice", onClick = function()
		S.sweepMode = not S.sweepMode
		UI.setActive(ui.sweepButton, S.sweepMode == true)
		if S.sweepMode then
			status("Barrer: arrastra el dedo sobre el vacío para elegir lo que quede dentro.", "inkSoft")
		end
	end })
	ui.selectionLabel = UI.text(ui.right, { size = 10, tone = "inkDim", order = 20, height = 60, wrap = true, align = "Left" })
	ui.selectionLabel.TextYAlignment = Enum.TextYAlignment.Top

	--[[
		Copias de seguridad: cada guardado aparta la version anterior en el
		servidor. Aqui se listan y se abre una; abrirla no pisa nada, carga
		esa version en el editor y decides tu si la guardas.
	]]
	-- Cuantas piezas hay y cuantas caben (los topes de EditorAccess: los
	-- de un jugador son menores que los de un dueno).
	ui.countLabel = UI.text(ui.right, { size = 10, tone = "inkDim", order = 22, height = 14, align = "Left" })
	local pieceLimit = EditorAccess.limits(player.UserId).objects
	S.refreshCount = function()
		local n = 0
		for _, obj in ipairs(S.scene:GetChildren()) do
			if obj:IsA("BasePart") or obj:IsA("Model") then
				n += 1
			end
		end
		ui.countLabel.Text = string.format("Piezas: %d / %d", n, pieceLimit)
		UI.bind(ui.countLabel, function(p) ui.countLabel.TextColor3 = n > pieceLimit and p.danger or p.inkDim end)
	end
	UI.button(ui.right, { text = "Copias…", size = 12, order = 21, height = 30, radius = 9, onClick = function()
		S.showBackups()
	end })

	ui.backups = UI.panel(gui, {
		name = "Backups", size = UDim2.new(0, 360, 0, 260), position = UDim2.new(0.5, 0, 0.5, 0),
		anchor = Vector2.new(0.5, 0.5), padding = 12, paddingX = 14, radius = 14, visible = false,
	})
	UI.list(ui.backups, 8)
	UI.text(ui.backups, { text = "Copias de seguridad", size = 15, font = UI.font.bold, order = 1, height = 22 })
	UI.text(ui.backups, {
		text = "Cada vez que guardas, la versión anterior se aparta aquí. Abrir una no borra nada: la carga y decides si la guardas.",
		size = 11, tone = "inkDim", order = 2, height = 46, wrap = true,
	})
	ui.backupList = Instance.new("ScrollingFrame")
	ui.backupList.BackgroundTransparency = 1
	ui.backupList.BorderSizePixel = 0
	ui.backupList.Size = UDim2.new(1, 0, 1, -110)
	ui.backupList.CanvasSize = UDim2.new()
	ui.backupList.AutomaticCanvasSize = Enum.AutomaticSize.Y
	ui.backupList.ScrollBarThickness = 4
	ui.backupList.LayoutOrder = 3
	ui.backupList.Parent = ui.backups
	UI.list(ui.backupList, 4)
	UI.button(ui.backups, { text = "Cerrar", size = 12, order = 4, height = 30, radius = 9, onClick = function()
		ui.backups.Visible = false
	end })

	S.showBackups = function()
		ui.backups.Visible = true
		for _, c in ipairs(ui.backupList:GetChildren()) do
			if not c:IsA("UIListLayout") then
				c:Destroy()
			end
		end
		UI.text(ui.backupList, { text = "Buscando…", size = 11, tone = "inkDim", height = 20, align = "Left" })
		task.spawn(function()
			local ok, copies = pcall(function()
				return S.ctx.remotes.history:InvokeServer(S.id)
			end)
			if not S or not ui.backups.Visible then
				return
			end
			for _, c in ipairs(ui.backupList:GetChildren()) do
				if not c:IsA("UIListLayout") then
					c:Destroy()
				end
			end
			if not ok or typeof(copies) ~= "table" or #copies == 0 then
				UI.text(ui.backupList, {
					text = "Todavía no hay copias: se crean al guardar sobre un nivel ya guardado.",
					size = 11, tone = "inkDim", height = 40, wrap = true, align = "Left",
				})
				return
			end
			for i, copy in ipairs(copies) do
				local row = box(ui.backupList, i, UDim2.new(1, 0, 0, 30), true, 6)
				UI.text(row, {
					text = string.format("%s · %d piezas", os.date("%d/%m %H:%M", copy.at or 0), copy.objects or 0),
					size = 11, order = 1, width = UDim2.new(1, -86, 1, 0), align = "Left",
				})
				UI.button(row, { text = "Abrir", size = 11, order = 2, width = UDim2.new(0, 80, 1, 0), radius = 8, onClick = function()
					local gotOk, data = pcall(function()
						return S.ctx.remotes.restore:InvokeServer(S.id, copy.slot)
					end)
					if not gotOk or typeof(data) ~= "table" then
						S.status("No se pudo abrir esa copia.", "danger")
						return
					end
					-- Se abre como un cambio mas: deshacer vuelve a lo de antes
					-- (objetos y giros).
					snapshot(S.scene:GetChildren(), true)
					local turnsBefore = S.data.turns
					S.data.objects = data.objects or {}
					S.data.turns = data.turns or S.data.turns
					rebuildScene()
					-- Otros giros son otra ruta: se vuelve a dibujar.
					if S.data.turns ~= turnsBefore then
						buildRoute()
						applyFog()
					end
					refreshHighlights()
					S.dirty = true
					ui.backups.Visible = false
					S.status("Copia abierta. Guarda si quieres quedarte con ella (Ctrl+Z la descarta).", "success")
				end })
			end
		end)
	end

	------------------------------------------------------------------
	-- Dock inferior: pestanas + contenido de la pestana
	------------------------------------------------------------------
	local dockW = UDim2.new(1, -(MARGIN * 4 + COL_W * 2), 0, DOCK_H)
	ui.dock = UI.panel(gui, {
		name = "Dock", size = dockW, position = UDim2.new(0.5, 0, 1, -MARGIN),
		anchor = Vector2.new(0.5, 1), padding = 6, paddingX = 10, radius = 12,
	})
	UI.list(ui.dock, 6)
	--[[
		La fila de pestanas se DESPLAZA en horizontal: con el catalogo de
		decorado son mas de veinte y, en una fila fija, las ultimas se
		salian de la pantalla sin forma de llegar a ellas.
	]]
	ui.tabs = Instance.new("ScrollingFrame")
	ui.tabs.Name = "Tabs"
	ui.tabs.BackgroundTransparency = 1
	ui.tabs.BorderSizePixel = 0
	ui.tabs.Size = UDim2.new(1, 0, 0, 30)
	ui.tabs.CanvasSize = UDim2.new()
	ui.tabs.AutomaticCanvasSize = Enum.AutomaticSize.X
	ui.tabs.ScrollingDirection = Enum.ScrollingDirection.X
	ui.tabs.ScrollBarThickness = 3
	ui.tabs.LayoutOrder = 1
	ui.tabs.Parent = ui.dock
	UI.bind(ui.tabs, function(p) ui.tabs.ScrollBarImageColor3 = p.accent end)
	UI.list(ui.tabs, 4, true)
	ui.pageHolder = box(ui.dock, 2, UDim2.new(1, 0, 1, -36), false, 0)
	ui.pageHolder.Name = "PageHolder"
	ui.tabButtons = {}
	ui.pages = {}

	-- Una pagina del dock: una fila de columnas.
	-- Una pagina del dock: una fila de columnas que se desplaza en
	-- horizontal si no cabe (pantallas estrechas, paginas con muchas
	-- columnas como Animar).
	local function page(name)
		local p = Instance.new("ScrollingFrame")
		p.Name = name
		p.BackgroundTransparency = 1
		p.BorderSizePixel = 0
		p.Size = UDim2.new(1, 0, 1, 0)
		p.CanvasSize = UDim2.new()
		p.AutomaticCanvasSize = Enum.AutomaticSize.X
		p.ScrollingDirection = Enum.ScrollingDirection.X
		p.ScrollBarThickness = 4
		p.VerticalScrollBarInset = Enum.ScrollBarInset.None
		p.HorizontalScrollBarInset = Enum.ScrollBarInset.ScrollBar
		p.Visible = false
		p.Parent = ui.pageHolder
		UI.list(p, 14, true)
		UI.bind(p, function(pal) p.ScrollBarImageColor3 = pal.accent end)
		ui.pages[name] = p
		return p
	end

	local function showPage(name)
		S.page = name
		-- Se recuerda por modo, para volver a la misma pestana.
		if name:sub(1, 4) == "cat:" then
			S.category = name:sub(5)
		elseif name ~= "delete" then
			S.editPage = name
		end
		for id, b in pairs(ui.tabButtons) do
			UI.setActive(b, id == name)
		end
		for id, p in pairs(ui.pages) do
			p.Visible = id == name
		end
	end
	S.showPage = showPage

	-- Las pestanas cambian con el modo: categorias al construir, paneles al editar.
	local function setTabs(list)
		for _, b in pairs(ui.tabButtons) do
			b:Destroy()
		end
		ui.tabButtons = {}
		for i, tab in ipairs(list) do
			ui.tabButtons[tab[1]] = UI.button(ui.tabs, {
				name = "Tab_" .. tab[1], text = tab[2], size = 11, order = i, width = UDim2.new(0, tab[3] or 92, 1, 0), role = "tab", radius = 8,
				onClick = function() showPage(tab[1]) end,
			})
		end
	end

	---------------- Paginas de CONSTRUIR: una por categoria ----------------
	ui.pieceButtons = {}
	local function setPiece(piece)
		S.piece = piece
		for id, b in pairs(ui.pieceButtons) do
			UI.setActive(b, id == piece.id)
		end
	end
	S.setPiece = setPiece

	local buildTabs = {}
	for _, category in ipairs(CATEGORIES) do
		local p = page("cat:" .. category.id)
		local items = category.dynamic and prefabItems() or category.items
		local scroll = Instance.new("ScrollingFrame")
		scroll.BackgroundTransparency = 1
		scroll.BorderSizePixel = 0
		scroll.Size = UDim2.new(1, 0, 1, 0)
		scroll.CanvasSize = UDim2.new()
		scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		scroll.ScrollBarThickness = 4
		scroll.ScrollingDirection = Enum.ScrollingDirection.Y
		scroll.Parent = p
		UI.bind(scroll, function(pal) scroll.ScrollBarImageColor3 = pal.accent end)
		local layout = Instance.new("UIGridLayout")
		layout.CellSize = UDim2.new(1 / 6, -4, 0, 30)
		layout.CellPadding = UDim2.new(0, 4, 0, 4)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = scroll
		if #items == 0 then
			UI.text(p, { text = "Sin prefabs. Guárdalos desde el plugin de Studio (Ruta → Guardar selección como prefab).", size = 11, tone = "inkDim", wrap = true })
		end
		for i, piece in ipairs(items) do
			piece.world = piece.world or category.world
			ui.pieceButtons[piece.id] = tile(scroll, piece.label, i, function() setPiece(piece) end)
			-- Su miniatura (si no se puede construir, la ficha queda solo con texto).
			pcall(Thumbs.attach, ui.pieceButtons[piece.id], piece, S.theme)
		end
		table.insert(buildTabs, { "cat:" .. category.id, category.label, category.tabWidth })
	end

	---------------- Paginas de EDITAR ----------------
	-- Transformar: mover, rotar, tamano.
	local pt = page("transform")
	local moveCol = column(pt, 1, 200, "Mover (un paso de rejilla)")
	local moveGrid = grid(moveCol, 1, 3, 2, 30)
	for i, m in ipairs({
		{ "−X", Vector3.new(-1, 0, 0) }, { "▲ subir", Vector3.new(0, 1, 0) }, { "+X", Vector3.new(1, 0, 0) },
		{ "−Z", Vector3.new(0, 0, -1) }, { "▼ bajar", Vector3.new(0, -1, 0) }, { "+Z", Vector3.new(0, 0, 1) },
	}) do
		tile(moveGrid, m[1], i, function() moveSelection(m[2] * S.step) end, "soft")
	end
	local rotCol = column(pt, 2, 150, "Rotar")
	local rotGrid = grid(rotCol, 1, 2, 2, 30)
	tile(rotGrid, "↻ 90°", 1, function() rotateSelection("y", 90) end, "soft")
	tile(rotGrid, "↻ 15°", 2, function() rotateSelection("y", 15) end, "soft")
	tile(rotGrid, "↺ 15°", 3, function() rotateSelection("y", -15) end, "soft")
	tile(rotGrid, "Volcar", 4, function() rotateSelection("x", 90) end, "soft")
	local sizeCol = column(pt, 3, 230, "Tamaño (un paso de rejilla)")
	local sizeGrid = grid(sizeCol, 1, 3, 2, 30)
	for i, s in ipairs({
		{ "ancho +", "x", 1 }, { "alto +", "y", 1 }, { "largo +", "z", 1 },
		{ "ancho −", "x", -1 }, { "alto −", "y", -1 }, { "largo −", "z", -1 },
	}) do
		tile(sizeGrid, s[1], i, function() scaleSelection(s[2], s[3] * S.step) end, "soft")
	end
	--[[
		VALORES EXACTOS. Los botones de arriba van bien para tantear, pero
		para dejar dos piezas al milimetro hace falta escribir el numero.
		Tres filas (sitio, tamano, giro) con una caja por eje: se escribe,
		Enter, y la seleccion entera va a ese valor. Las cajas ensenan lo
		que hay cuando se elige una pieza.
	]]
	local exactCol = column(pt, 4, 250, "Valores exactos")
	ui.exactBoxes = {}
	local function exactRow(order, label, kind, apply)
		local row = box(exactCol, order, UDim2.new(1, 0, 0, 26), true, 4)
		UI.text(row, { text = label, size = 11, tone = "inkDim", order = 1, width = UDim2.new(0, 46, 1, 0), align = "Left" })
		for i, axis in ipairs({ "x", "y", "z" }) do
			local input = UI.textBox(row, {
				name = kind .. axis, width = UDim2.new(0, 58, 1, 0), size = 12, radius = 8, placeholder = string.upper(axis),
			})
			input.LayoutOrder = i + 1
			ui.exactBoxes[kind .. axis] = input
			input.FocusLost:Connect(function()
				local v = parseNumber(input.Text)
				if v then
					apply(axis, v)
				end
				if S.onSelectionChanged then
					S.onSelectionChanged()
				end
			end)
		end
	end
	exactRow(1, "Sitio", "pos", Actions.setExactPosition)
	exactRow(2, "Tamaño", "size", Actions.setExactSize)
	exactRow(3, "Giro°", "rot", Actions.setExactRotation)
	UI.text(exactCol, {
		text = "Escribe y pulsa Enter. Con varias piezas elegidas, todas van a ese valor (sirve para alinearlas).",
		size = 10, tone = "inkDim", order = 4, height = 28, wrap = true, align = "Left",
	})

	local judgeCol = column(pt, 5, 150, "Para el juez")
	local function toggleAttr(name)
		local list = selectedList()
		if #list == 0 then
			status("Elige antes una pieza.", "inkSoft")
			return
		end
		snapshot()
		local first = list[1]:IsA("BasePart") and list[1] or partsOf(list[1])[1]
		local value = not (first and first:GetAttribute(name) == true)
		local n = 0
		for _, obj in ipairs(list) do
			for _, part in ipairs(partsOf(obj)) do
				part:SetAttribute(name, value or nil)
				-- Se ve al momento: borde rojo si mata, verde si se pisa.
				Scene.markJudged(part)
				n += 1
			end
		end
		-- Dicho con todas las letras: "sólido" sin mas no se nota al mirar
		-- la pieza, y asi se sabe que quedo marcada y cuantas partes.
		local que = name == "Solid" and "mata al chocar" or "se puede pisar"
		status(string.format("%d pieza%s: %s %s.", n, n == 1 and "" or "s", value and "ahora" or "ya no", que), value and "success" or "inkSoft")
		if S.onSelectionChanged then S.onSelectionChanged() end
	end
	ui.solidButton = UI.button(judgeCol, { text = "Sólido (mata)", size = 12, order = 1, height = 30, radius = 10, role = "choice", onClick = function() toggleAttr("Solid") end })
	ui.floorButton = UI.button(judgeCol, { text = "Suelo (se pisa)", size = 12, order = 2, height = 30, radius = 10, role = "choice", onClick = function() toggleAttr("Floor") end })
	-- Con el raton: el gizmo que aparece sobre la seleccion (ver Gizmo).
	local gizmoCol = column(pt, 6, 150, "Con el ratón")
	local gizmoGrid = grid(gizmoCol, 1, 2, 2, 30)
	ui.gizmoButtons = {}
	local function setGizmo(mode)
		Gizmo.setMode(mode)
		for id, b in pairs(ui.gizmoButtons) do
			UI.setActive(b, id == (mode or "none"))
		end
	end
	for i, g in ipairs({ { "move", "Mover" }, { "rotate", "Girar" }, { "resize", "Tamaño" }, { "none", "Nada" } }) do
		ui.gizmoButtons[g[1]] = tile(gizmoGrid, g[2], i, function() setGizmo(g[1] ~= "none" and g[1] or false) end)
	end
	setGizmo(S.gizmo)

	-- Animar: que hace con la musica (piezas y triggers).
	local pa = page("anim")
	local animCol = column(pa, 1, 440, "Animación con la música")
	ui.animLabel = animCol:FindFirstChildOfClass("TextLabel")
	local animGrid = grid(animCol, 1, 8, 2, 26)
	ui.animButtons = {}
	for i, anim in ipairs(ANIMS) do
		ui.animButtons[anim.id or "none"] = tile(animGrid, anim.label, i, function() setAnimation(anim.id) end)
	end
	ui.animInfo = UI.text(animCol, { size = 11, tone = "inkDim", order = 2, height = 16, align = "Left" })
	local whenCol = column(pa, 2, 230, "Cuándo")
	ui.atRow, ui.atBox = numberRow(whenCol, 1, "Segundo", "At", "Usar el cursor", function()
		setAnimAttr("At", math.floor(S.time * 100 + 0.5) / 100)
	end)
	ui.durationRow, ui.durationBox = numberRow(whenCol, 2, "Dura (s)", "Duration", "Ver", function()
		local first = selectedList()[1]
		local at = first and tonumber(first:GetAttribute("At")) or S.time
		setTime(math.max(at - 1, 0))
		setPlaying(true)
	end)
	ui.easingRow = box(whenCol, 3, UDim2.new(1, 0, 0, 26), true, 4)
	UI.text(ui.easingRow, { text = "Suaviza", size = 11, tone = "inkDim", order = 1, width = UDim2.new(0, 60, 1, 0), align = "Left" })
	ui.easingButton = UI.button(ui.easingRow, { text = "suave al final", size = 11, order = 2, width = UDim2.new(1, -64, 1, 0), radius = 8, onClick = function()
		local first = selectedList()[1]
		local current = first and first:GetAttribute("Easing") or "out"
		local index = 1
		for i, e in ipairs(EASINGS) do
			if e[1] == current then index = i end
		end
		setAnimAttr("Easing", EASINGS[(index % #EASINGS) + 1][1])
	end })
	local extraCol = column(pa, 3, 230, "Detalles")
	ui.extraLabel = extraCol:FindFirstChildOfClass("TextLabel")
	ui.fromLabel = UI.text(extraCol, { text = "Llega desde (desliza)", size = 11, tone = "inkDim", order = 1, height = 14, align = "Left" })
	ui.fromRow = grid(extraCol, 2, 6, 1, 26)
	for i, choice in ipairs({
		{ "−X", Vector3.new(-1, 0, 0) }, { "+X", Vector3.new(1, 0, 0) },
		{ "−Z", Vector3.new(0, 0, -1) }, { "+Z", Vector3.new(0, 0, 1) },
		{ "arriba", Vector3.new(0, 1, 0) }, { "abajo", Vector3.new(0, -1, 0) },
	}) do
		tile(ui.fromRow, choice[1], i, function() setAnimAttr("From", choice[2] * SLIDE_DISTANCE) end, "soft")
	end
	ui.speedRow, ui.speedBox = numberRow(extraCol, 3, "Velocidad", "Speed")
	ui.amplitudeRow, ui.amplitudeBox = numberRow(extraCol, 4, "Amplitud", "Amplitude")
	-- E3: cuanto mueve, gira, escala, funde o tine (y las claves).
	local function vectorRow(parent, order, label, attr)
		local row = box(parent, order, UDim2.new(1, 0, 0, 26), true, 4)
		UI.text(row, { text = label, size = 11, tone = "inkDim", order = 1, width = UDim2.new(0, 60, 1, 0), align = "Left" })
		local input = UI.textBox(row, { name = attr, width = UDim2.new(1, -64, 1, 0), size = 12, radius = 8, placeholder = "x, y, z" })
		input.LayoutOrder = 2
		input.FocusLost:Connect(function()
			-- Tres numeros (con punto decimal), separados por comas o espacios.
			local nums = {}
			for n in input.Text:gmatch("%-?%d*%.?%d+") do
				table.insert(nums, tonumber(n))
			end
			if #nums == 3 then
				setAnimAttr(attr, Vector3.new(nums[1], nums[2], nums[3]))
			elseif S.onSelectionChanged then
				S.onSelectionChanged()
			end
		end)
		return row, input
	end
	ui.moveRow, ui.moveBox = vectorRow(extraCol, 5, "Mover", "Move")
	ui.turnRow, ui.turnBox = vectorRow(extraCol, 6, "Rotar °", "Turn")
	ui.scaleRow, ui.scaleBox = numberRow(extraCol, 7, "Escala ×", "Scale")
	ui.fadeRow, ui.fadeBox = numberRow(extraCol, 8, "Fundir a", "Fade")
	ui.tintButton = UI.button(extraCol, { text = "Color = el elegido", size = 11, order = 9, height = 26, radius = 8, onClick = function()
		setAnimAttr("Tint", S.color)
	end })

	-- Por cercania (Area): avanza con la distancia de la linea, no con el reloj.
	local areaCol = column(pa, 4, 170, "Por cercanía")
	ui.areaRow, ui.areaBox = numberRow(areaCol, 1, "Radio", "Area")
	ui.spreadRow, ui.spreadBox = numberRow(areaCol, 2, "Suave", "Spread")
	UI.text(areaCol, { text = "Con radio, la animación ocurre cuando la línea se acerca (0 = por el segundo).", size = 10, tone = "inkDim", order = 3, height = 40, wrap = true, align = "Left" })

	-- Grabar claves (Motion): posar, mover y guardar.
	local keyRecCol = column(pa, 5, 170, "Clave desde la vista")
	UI.button(keyRecCol, { text = "Posar", size = 12, order = 1, height = 26, radius = 8, onClick = function()
		if needs(1, "Posar") and Motion.poseStart() then
			status("Mueve y gira lo elegido a como debe estar en este segundo; luego Guardar clave.", "inkSoft")
		end
	end })
	UI.button(keyRecCol, { text = "Guardar clave", size = 12, order = 2, height = 26, radius = 8, role = "primary", onClick = function()
		local trigger, why = Motion.poseSave(1)
		if trigger then
			status(string.format("Clave en %.2f s para el grupo %d (Ctrl+Z la quita).", S.time, trigger:GetAttribute("Target")), "success")
		else
			status("No hay clave: " .. tostring(why) .. ".", "inkSoft")
		end
	end })
	UI.button(keyRecCol, { text = "Cancelar", size = 12, order = 3, height = 26, radius = 8, onClick = function()
		Motion.poseCancel()
	end })

	-- Grupo y trigger.
	local pg = page("group")
	local groupCol = column(pg, 1, 260, "Grupo de la selección")
	ui.groupLabel = groupCol:FindFirstChildOfClass("TextLabel")
	ui.groupRow, ui.groupBox = numberRow(groupCol, 1, "Grupo nº", "Group", "Elegir el grupo", function()
		local n = parseNumber(ui.groupBox.Text)
		if n and n > 0 then
			S.group = math.floor(n)
			selectGroup(math.floor(n))
		end
	end)
	-- Hasta nueve grupos mas por pieza (ver Groups): "3, 7, 12".
	local moreRow = box(groupCol, 2, UDim2.new(1, 0, 0, 26), true, 4)
	ui.moreGroupsRow = moreRow
	UI.text(moreRow, { text = "Más grupos", size = 11, tone = "inkDim", order = 1, width = UDim2.new(0, 60, 1, 0), align = "Left" })
	ui.moreGroupsBox = UI.textBox(moreRow, { name = "Groups", width = UDim2.new(1, -64, 1, 0), size = 12, radius = 8, placeholder = "3, 7, 12" })
	ui.moreGroupsBox.LayoutOrder = 2
	ui.moreGroupsBox.FocusLost:Connect(function()
		local first = selectedList()[1]
		local list = Groups.clean(ui.moreGroupsBox.Text, first and first:GetAttribute("Group"))
		if #selectedList() > 0 then
			setAnimAttr("Groups", #list > 0 and Groups.format(list) or nil)
		end
	end)
	UI.text(groupCol, { text = "Un número (1..9999). Las piezas del mismo grupo se eligen juntas y reciben los triggers que apunten a él. Una pieza puede estar en hasta 10.", size = 10, tone = "inkDim", order = 3, height = 40, wrap = true, align = "Left" })
	local triggerCol = column(pg, 2, 300, "Trigger")
	ui.targetRow, ui.targetBox = numberRow(triggerCol, 1, "Grupo →", "Target")
	ui.keyLabel = UI.text(triggerCol, { size = 11, tone = "inkDim", order = 2, height = 30, wrap = true, align = "Left" })
	UI.text(triggerCol, { text = "Coloca un Trigger (categoría Marcadores) en el segundo del cursor; en Animar eliges qué hace con su grupo.", size = 10, tone = "inkDim", order = 3, height = 40, wrap = true, align = "Left" })

	-- Clave de camara / cielo.
	local pk = page("key")
	local keyCol = column(pk, 1, 200, "Clave")
	ui.keyInfo = UI.text(keyCol, { size = 11, tone = "inkDim", order = 1, height = 30, wrap = true, align = "Left" })
	ui.blendRow, ui.blendBox = numberRow(keyCol, 2, "Fundido", "Blend")
	local camCol = column(pk, 2, 210, "Cámara")
	ui.camLabel = camCol:FindFirstChildOfClass("TextLabel")
	ui.lookRow, ui.lookBox = numberRow(camCol, 1, "Mira", "LookAhead")
	ui.fovRow, ui.fovBox = numberRow(camCol, 2, "Ángulo", "Fov")
	ui.offsetInfo = UI.text(camCol, { size = 10, tone = "inkDim", order = 3, height = 14, align = "Left" })
	local camCol2 = column(pk, 3, 220, "Dónde está la cámara")
	ui.camLabel2 = camCol2:FindFirstChildOfClass("TextLabel")
	local function nudgeOffset(fn)
		local first = selectedList()[1]
		local offset = first and first:GetAttribute("Offset")
		if typeof(offset) ~= "Vector3" then
			offset = GameCamera.base(S.level)
		end
		setAnimAttr("Offset", fn(offset))
	end
	ui.offsetRow1 = UI.button(camCol2, { text = "Tomar de la vista del editor", size = 11, order = 1, height = 26, radius = 8, onClick = function()
		local first = selectedList()[1]
		if not first or S.gameCam then
			return
		end
		local at = tonumber(first:GetAttribute("At")) or S.time
		setAnimAttr("Offset", camera.CFrame.Position - headAt(at))
	end })
	ui.offsetRow2 = grid(camCol2, 2, 4, 1, 26)
	for i, nudge in ipairs({
		{ "alta", function(o) return o + Vector3.new(0, 4, 0) end },
		{ "baja", function(o) return Vector3.new(o.X, math.max(o.Y - 4, 2), o.Z) end },
		{ "lejos", function(o) return Vector3.new(o.X * 1.15, o.Y, o.Z * 1.15) end },
		{ "cerca", function(o) return Vector3.new(o.X * 0.87, o.Y, o.Z * 0.87) end },
	}) do
		tile(ui.offsetRow2, nudge[1], i, function() nudgeOffset(nudge[2]) end, "soft")
	end
	local skyCol = column(pk, 4, 200, "Cielo")
	ui.skyLabel = skyCol:FindFirstChildOfClass("TextLabel")
	ui.skyRow = grid(skyCol, 1, 2, 1, 26)
	tile(ui.skyRow, "Fondo = color", 1, function() setAnimAttr("Fog", S.color) end, "soft")
	tile(ui.skyRow, "Luz = color", 2, function() setAnimAttr("Ambient", S.color) end, "soft")
	ui.skyInfo = UI.text(skyCol, { size = 10, tone = "inkDim", order = 2, height = 14, align = "Left" })
	-- E4: la camara se inclina y tiembla; el cielo trae post-proceso.
	local shakeCol = column(pk, 5, 180, "Movimiento de cámara")
	ui.shakeLabel = shakeCol:FindFirstChildOfClass("TextLabel")
	ui.rollRow, ui.rollBox = numberRow(shakeCol, 1, "Inclinar °", "Roll")
	ui.shakeRow, ui.shakeBox = numberRow(shakeCol, 2, "Temblor", "Shake")
	local postCol = column(pk, 6, 360, "Efectos de imagen (cielo)")
	ui.postLabel = postCol:FindFirstChildOfClass("TextLabel")
	ui.postGrid = grid(postCol, 1, 2, 3, 26)
	ui.postBoxes = {}
	for i, field in ipairs({
		{ "Bloom", "Brillo neón" }, { "Blur", "Desenfoque" }, { "Saturation", "Saturación" },
		{ "Contrast", "Contraste" }, { "Brightness", "Luz" },
	}) do
		local row, input = numberRow(ui.postGrid, i, field[2], field[1])
		row.Size = UDim2.new(1, 0, 1, 0)
		ui.postBoxes[field[1]] = input
	end
	tile(ui.postGrid, "Tono = color", 6, function() setAnimAttr("Tint", S.color) end, "soft")

	-- Particulas: el efecto, cuantas y cuanto dura (desde el segundo At).
	local emitCol = column(pk, 7, 260, "Partículas")
	ui.emitLabel = emitCol:FindFirstChildOfClass("TextLabel")
	ui.emitGrid = grid(emitCol, 1, 3, 2, 24)
	ui.emitButtons = {}
	for i, preset in ipairs({ { "sparks", "Chispas" }, { "rain", "Lluvia" }, { "dust", "Polvo" }, { "petals", "Pétalos" }, { "snow", "Nieve" }, { "confetti", "Confeti" } }) do
		ui.emitButtons[preset[1]] = tile(ui.emitGrid, preset[2], i, function() setAnimAttr("Emit", preset[1]) end)
	end
	ui.rateRow, ui.rateBox = numberRow(emitCol, 2, "Por seg.", "Rate")
	ui.emitDurationRow, ui.emitDurationBox = numberRow(emitCol, 3, "Dura (s)", "Duration")

	-- Sonido: uno del juego o el numero de un audio, al pasar por At.
	local sfxCol = column(pk, 8, 240, "Sonido")
	ui.sfxLabel = sfxCol:FindFirstChildOfClass("TextLabel")
	ui.sfxGrid = grid(sfxCol, 1, 3, 1, 24)
	for i, preset in ipairs({ { "collect", "Ping" }, { "crash", "Golpe" }, { "fall", "Caída" } }) do
		tile(ui.sfxGrid, preset[2], i, function() setAnimAttr("Sfx", preset[1]) end)
	end
	ui.sfxIdRow = box(sfxCol, 2, UDim2.new(1, 0, 0, 24), true, 4)
	UI.text(ui.sfxIdRow, { text = "Audio nº", size = 11, tone = "inkDim", order = 1, width = UDim2.new(0, 60, 1, 0), align = "Left" })
	ui.sfxIdBox = UI.textBox(ui.sfxIdRow, { name = "Sfx", width = UDim2.new(1, -64, 1, 0), size = 12, radius = 8, placeholder = "rbxassetid o número" })
	ui.sfxIdBox.LayoutOrder = 2
	ui.sfxIdBox.FocusLost:Connect(function()
		local digits = ui.sfxIdBox.Text:match("(%d+)")
		if digits then
			setAnimAttr("Sfx", digits)
		end
	end)
	ui.volumeRow, ui.volumeBox = numberRow(sfxCol, 3, "Volumen", "Volume")

	--[[
		IMPULSO: la linea salta al pasar por encima. No hay que activarlo
		(no es un boton): se dispara solo cuando la linea llega a donde
		esta puesto, igual que un diamante se recoge al pasar. Lo unico que
		se ajusta es cuanto sube y cuanto dura el vuelo.
	]]
	local jumpCol = column(pk, 9, 260, "Impulso")
	ui.jumpLabel = jumpCol:FindFirstChildOfClass("TextLabel")
	ui.jumpInfo = UI.text(jumpCol, {
		text = "Salta solo al pasar la línea por aquí. Mientras vuela no hay suelo ni obstáculos.",
		size = 10, tone = "inkDim", order = 1, height = 30, wrap = true, align = "Left",
	})
	ui.heightRow, ui.heightBox = numberRow(jumpCol, 2, "Sube", "Height", "Ver", function()
		-- Saltar desde un poco antes, para verlo entero.
		local first = selectedList()[1]
		if first then
			local at = World.routeTime(S.track and S.track.corners or {}, S.times or {}, S.speed or 1, first.CFrame.Position.X, first.CFrame.Position.Z)
			setTime(math.max((at or S.time) - 1, 0))
			setPlaying(true)
		end
	end)
	ui.spanRow, ui.spanBox = numberRow(jumpCol, 3, "Dura (s)", "Span")
	--[[
		"CAE A": la altura en la que el impulso DEJA la línea, y donde se
		queda hasta el siguiente impulso. Es lo que hace que se pueda
		aterrizar encima de una plataforma puesta en el aire; con 0 vuelve al
		suelo de siempre.

		El botón busca la plataforma por ti: mira qué suelo hay donde va a
		caer el cubo y pone esa altura. Se guarda en el nivel como un número
		porque el juez no puede adivinar —el sitio donde cae depende de los
		giros del jugador, así que si lo adivinara, el servidor podría elegir
		otra plataforma y el veredicto dejaría de ser el mismo.
	]]
	ui.landRow, ui.landBox = numberRow(jumpCol, 4, "Cae a", "Land", "Buscar suelo", function()
		local n, alto = Actions.findLanding()
		if not n then
			status("Pon una pieza marcada «Suelo» donde tiene que caer el cubo y vuelve a darle.", "danger")
		else
			status(string.format("Cae a %.2f: la plataforma que hay donde aterriza.", alto), "success")
		end
	end)

	-- Texto en pantalla: lo que dice y cuanto dura (desde el segundo At).
	local textCol = column(pk, 10, 260, "Texto en pantalla")
	ui.textLabel = textCol:FindFirstChildOfClass("TextLabel")
	ui.textBox = UI.textBox(textCol, { name = "Text", width = UDim2.new(1, 0, 0, 48), size = 12, radius = 8, placeholder = "Lo que verá el jugador" })
	ui.textBox.LayoutOrder = 1
	ui.textBox.TextWrapped = true
	ui.textBox.ClearTextOnFocus = false
	ui.textBox.FocusLost:Connect(function()
		local text = ui.textBox.Text:gsub("%s+", " "):sub(1, LevelData.MAX_TEXT)
		if #text > 0 then
			setAnimAttr("Text", text)
		end
	end)
	ui.textDurationRow, ui.textDurationBox = numberRow(textCol, 2, "Dura (s)", "Duration")

	-- Estilo: color y material (aplica a lo nuevo y, en Editar, a la seleccion).
	local ps = page("style")
	local colorCol = column(ps, 1, 300, "Color")
	local swatches = grid(colorCol, 1, 12, 2, 20)
	local colors = {}
	local t = S.theme or themed(Config.defaultTheme)
	for _, key in ipairs({ "ground", "path", "pathAlt", "edge", "trail", "corner", "fog" }) do
		if t[key] then
			table.insert(colors, t[key])
		end
	end
	for _, c in ipairs({
		Color3.fromRGB(242, 244, 248), Color3.fromRGB(216, 222, 232), Color3.fromRGB(120, 130, 150), Color3.fromRGB(40, 44, 60),
		Color3.fromRGB(240, 82, 66), Color3.fromRGB(255, 150, 80), Color3.fromRGB(255, 208, 96), Color3.fromRGB(122, 196, 92),
		Color3.fromRGB(70, 205, 190), Color3.fromRGB(90, 160, 255), Color3.fromRGB(160, 120, 240), Color3.fromRGB(255, 120, 150),
		Color3.fromRGB(122, 82, 52), Color3.fromRGB(196, 142, 90), Color3.fromRGB(28, 26, 52), Color3.fromRGB(64, 42, 78),
		Color3.fromRGB(255, 255, 255),
	}) do
		table.insert(colors, c)
	end
	local function setColor(color)
		S.color = color
		ui.colorBox.Text = rgb(color)
		ui.colorPreview.BackgroundColor3 = color
		if S.mode == "edit" then
			paintSelection(color, nil)
		end
	end
	for i, color in ipairs(colors) do
		local b = Instance.new("TextButton")
		b.Text = ""
		b.BorderSizePixel = 0
		b.BackgroundColor3 = color
		b.LayoutOrder = i
		b.Parent = swatches
		UI.corner(b, 5)
		b.MouseButton1Click:Connect(function() setColor(color) end)
	end
	local colorRow = box(colorCol, 2, UDim2.new(1, 0, 0, 26), true, 4)
	ui.colorPreview = Instance.new("Frame")
	ui.colorPreview.BorderSizePixel = 0
	ui.colorPreview.Size = UDim2.new(0, 26, 1, 0)
	ui.colorPreview.LayoutOrder = 1
	ui.colorPreview.BackgroundColor3 = S.color
	ui.colorPreview.Parent = colorRow
	UI.corner(ui.colorPreview, 8)
	ui.colorBox = UI.textBox(colorRow, { name = "Color", text = rgb(S.color), width = UDim2.new(0, 120, 1, 0), size = 12, radius = 8, placeholder = "r, g, b" })
	ui.colorBox.LayoutOrder = 2
	ui.colorBox.FocusLost:Connect(function()
		local r, g, b = ui.colorBox.Text:match("(%d+)%D+(%d+)%D+(%d+)")
		if r then
			setColor(Color3.fromRGB(math.clamp(tonumber(r) or 0, 0, 255), math.clamp(tonumber(g) or 0, 0, 255), math.clamp(tonumber(b) or 0, 0, 255)))
		end
	end)
	-- Canales de color (Channels): piezas que comparten un color del nivel.
	local channelCol = column(ps, 3, 250, "Canal de color")
	local channelGrid = grid(channelCol, 1, Channels.COUNT, 1, 24)
	ui.channelButtons = {}
	S.channel = S.channel or 1
	local function paintChannelButtons()
		for id, b in pairs(ui.channelButtons) do
			local color = Channels.color(id)
			b.BackgroundColor3 = color or Color3.fromRGB(90, 96, 110)
			b.Text = tostring(id)
			b.TextColor3 = (color and (color.R + color.G + color.B) / 3 > 0.55) and Color3.new(0, 0, 0) or Color3.new(1, 1, 1)
			if b:FindFirstChildOfClass("UIStroke") then
				b:FindFirstChildOfClass("UIStroke").Enabled = id == S.channel
			end
		end
	end
	for id = 1, Channels.COUNT do
		local b = Instance.new("TextButton")
		b.BorderSizePixel = 0
		b.Font = UI.font.bold
		b.TextSize = 12
		b.LayoutOrder = id
		b.Parent = channelGrid
		UI.corner(b, 6)
		UI.stroke(b, Color3.new(1, 1, 1), 2, 0)
		b.MouseButton1Click:Connect(function()
			S.channel = id
			paintChannelButtons()
		end)
		ui.channelButtons[id] = b
	end
	S.onChannelsChanged = paintChannelButtons
	paintChannelButtons()
	local channelActions = grid(channelCol, 2, 2, 3, 22)
	tile(channelActions, "Al canal", 1, function()
		if needs(1, "Poner en un canal") then
			Channels.assign(S.channel)
			paintChannelButtons()
			status(string.format("En el canal %d: cambiar su color cambia todas sus piezas.", S.channel), "success")
		end
	end, "soft")
	tile(channelActions, "Canal = color", 2, function()
		local n = Channels.setColor(S.channel, S.color)
		status(string.format("Canal %d con el color elegido (%d pieza%s).", S.channel, n, n == 1 and "" or "s"), "success")
	end, "soft")
	tile(channelActions, "Elegir canal", 3, function() Channels.selectMembers(S.channel) end, "soft")
	tile(channelActions, "Sacar del canal", 4, function()
		if needs(1, "Sacar del canal") then Channels.clear() end
	end, "soft")
	tile(channelActions, "Cambio de color aquí", 5, function()
		Channels.colorTrigger(S.channel, S.color, 0.5)
		status(string.format("En %.2f s el canal %d pasa al color elegido.", S.time, S.channel), "success")
	end, "soft")

	local materialCol = column(ps, 2, 330, "Material")
	local materialGrid = grid(materialCol, 1, 5, 2, 26)
	ui.materialButtons = {}
	local function setMaterial(name)
		S.material = name
		for id, b in pairs(ui.materialButtons) do
			UI.setActive(b, id == name)
		end
		if S.mode == "edit" then
			paintSelection(nil, name)
		end
	end
	for i, name in ipairs(MATERIALS) do
		ui.materialButtons[name] = tile(materialGrid, name, i, function() setMaterial(name) end)
	end
	-- Organizar: repetir, alinear, repartir, reflejar y elegir (Arrange).
	-- Todo se deshace con Ctrl+Z, como cualquier otra accion.
	local po = page("arrange")
	local repeatCol = column(po, 1, 200, "Repetir la selección")
	local countRow = box(repeatCol, 1, UDim2.new(1, 0, 0, 26), true, 4)
	UI.text(countRow, { text = "Copias", size = 11, tone = "inkDim", order = 1, width = UDim2.new(0, 46, 1, 0), align = "Left" })
	ui.copiesBox = UI.textBox(countRow, { name = "Copies", text = "3", width = UDim2.new(0, 40, 1, 0), size = 12, radius = 8, placeholder = "3" })
	ui.copiesBox.LayoutOrder = 2
	UI.text(countRow, { text = "hueco", size = 11, tone = "inkDim", order = 3, width = UDim2.new(0, 40, 1, 0), align = "Right" })
	ui.gapBox = UI.textBox(countRow, { name = "Gap", text = "0", width = UDim2.new(0, 40, 1, 0), size = 12, radius = 8, placeholder = "0" })
	ui.gapBox.LayoutOrder = 4
	local function copies()
		return math.clamp(math.floor(parseNumber(ui.copiesBox.Text) or 3), 1, 12)
	end
	local function gap()
		return parseNumber(ui.gapBox.Text) or 0
	end
	local repeatGrid = grid(repeatCol, 2, 3, 2, 26)
	for i, d in ipairs({
		{ "+X", "+x" }, { "+Z", "+z" }, { "▲ arriba", "+y" },
		{ "−X", "-x" }, { "−Z", "-z" }, { "Rejilla", "grid" },
	}) do
		tile(repeatGrid, d[1], i, function()
			if not needs(1, "Repetir") then return end
			local n = copies()
			if d[2] == "grid" then
				Arrange.repeatGrid(n, n, gap())
				status(string.format("Rejilla de %d × %d (en X y Z).", n, n), "success")
			else
				Arrange.repeatRow(d[2], n, gap())
				status(string.format("%d copia%s en fila.", n, n == 1 and "" or "s"), "success")
			end
		end, "soft")
	end
	UI.text(repeatCol, { text = "Cada copia queda pegada a la anterior (más el hueco). La rejilla usa Copias × Copias.", size = 10, tone = "inkDim", order = 3, height = 28, wrap = true, align = "Left" })

	local alignCol = column(po, 2, 180, "Alinear")
	local alignGrid = grid(alignCol, 1, 3, 3, 26)
	for i, a in ipairs({
		{ "X ←", "x", "min" }, { "X ·", "x", "center" }, { "X →", "x", "max" },
		{ "abajo", "y", "min" }, { "Y ·", "y", "center" }, { "arriba", "y", "max" },
		{ "Z ←", "z", "min" }, { "Z ·", "z", "center" }, { "Z →", "z", "max" },
	}) do
		tile(alignGrid, a[1], i, function()
			if needs(2, "Alinear") then
				Arrange.align(a[2], a[3])
			end
		end, "soft")
	end

	local shapeCol = column(po, 3, 170, "Repartir y reflejar")
	local shapeGrid = grid(shapeCol, 1, 2, 2, 26)
	tile(shapeGrid, "Repartir X", 1, function() if needs(3, "Repartir") then Arrange.distribute("x") end end, "soft")
	tile(shapeGrid, "Repartir Z", 2, function() if needs(3, "Repartir") then Arrange.distribute("z") end end, "soft")
	tile(shapeGrid, "Espejo X", 3, function() if needs(1, "Reflejar") then Arrange.mirror("x") end end, "soft")
	tile(shapeGrid, "Espejo Z", 4, function() if needs(1, "Reflejar") then Arrange.mirror("z") end end, "soft")
	UI.text(shapeCol, { text = "Repartir deja huecos iguales; los extremos no se mueven.", size = 10, tone = "inkDim", order = 2, height = 28, wrap = true, align = "Left" })

	local pickCol = column(po, 4, 150, "Elegir")
	local pickGrid = grid(pickCol, 1, 1, 3, 26)
	tile(pickGrid, "Todo", 1, function() Arrange.selectAll() end, "soft")
	tile(pickGrid, "Invertir", 2, function() Arrange.invert() end, "soft")
	tile(pickGrid, "Iguales (mismo nombre)", 3, function()
		if needs(1, "Elegir iguales") then Arrange.selectSimilar() end
	end, "soft")

	-- La ruta: llevar la seleccion a la linea (encima o al lado) en el
	-- segundo del cursor, o vestir el camino entero con ella.
	local routeCol = column(po, 5, 200, "Con la ruta (en el cursor)")
	local routeGrid = grid(routeCol, 1, 3, 1, 26)
	for i, r in ipairs({ { "← lado", -1 }, { "Encima", false }, { "lado →", 1 } }) do
		tile(routeGrid, r[1], i, function()
			if needs(1, "Llevar a la línea") then
				Arrange.toLine(r[2] or nil, gap())
				status(string.format("A la línea en el segundo %.2f.", S.time), "success")
			end
		end, "soft")
	end
	local spacingRow = box(routeCol, 2, UDim2.new(1, 0, 0, 24), true, 4)
	UI.text(spacingRow, { text = "Vestir cada", size = 11, tone = "inkDim", order = 1, width = UDim2.new(0, 70, 1, 0), align = "Left" })
	ui.spacingBox = UI.textBox(spacingRow, { name = "Spacing", text = "12", width = UDim2.new(0, 44, 1, 0), size = 12, radius = 8, placeholder = "12" })
	ui.spacingBox.LayoutOrder = 2
	UI.text(spacingRow, { text = "studs", size = 11, tone = "inkDim", order = 3, width = UDim2.new(0, 40, 1, 0), align = "Left" })
	local dressGrid = grid(routeCol, 3, 3, 1, 26)
	for i, d in ipairs({ { "Vestir ←", -1 }, { "Ambos", 0 }, { "Vestir →", 1 } }) do
		tile(dressGrid, d[1], i, function()
			if not needs(1, "Vestir la ruta") then return end
			local spacing = math.max(parseNumber(ui.spacingBox.Text) or 12, 2)
			local n = Arrange.dressRoute(spacing, d[2], gap())
			status(n > 0 and string.format("%d copias a lo largo de la ruta (Ctrl+Z las quita).", n) or "No cupo ninguna copia.", n > 0 and "success" or "inkSoft")
		end, "soft")
	end

	-- Capas (Layers): ocultar, aislar y bloquear mientras se trabaja.
	local pl = page("layers")
	local hideCol = column(pl, 1, 220, "Ver")
	local hideGrid = grid(hideCol, 1, 3, 1, 28)
	tile(hideGrid, "Ocultar", 1, function()
		if needs(1, "Ocultar") then Layers.hide() end
	end, "soft")
	tile(hideGrid, "Aislar", 2, function()
		if needs(1, "Aislar") then Layers.isolate() end
	end, "soft")
	tile(hideGrid, "Ver todo", 3, function() Layers.showAll() end, "soft")
	UI.text(hideCol, { text = "Aislar deja a la vista solo lo elegido. Lo oculto no se puede tocar.", size = 10, tone = "inkDim", order = 2, height = 28, wrap = true, align = "Left" })
	local lockCol = column(pl, 2, 200, "Bloquear")
	local lockGrid = grid(lockCol, 1, 2, 1, 28)
	tile(lockGrid, "Bloquear", 1, function()
		if needs(1, "Bloquear") then Layers.lock() end
	end, "soft")
	tile(lockGrid, "Desbloquear", 2, function() Layers.unlockAll() end, "soft")
	UI.text(lockCol, { text = "Lo bloqueado se ve, pero los clics lo atraviesan (el suelo, un fondo grande...).", size = 10, tone = "inkDim", order = 2, height = 28, wrap = true, align = "Left" })
	local layerInfoCol = column(pl, 3, 220, "Ahora")
	ui.layersInfo = UI.text(layerInfoCol, { size = 11, tone = "inkSoft", order = 1, height = 30, wrap = true, align = "Left" })
	UI.text(layerInfoCol, { text = "Es solo para trabajar: no se guarda en el nivel y quien juega lo ve todo.", size = 10, tone = "inkDim", order = 2, height = 28, wrap = true, align = "Left" })
	S.onLayersChanged = function()
		local hidden, locked = Layers.counts()
		ui.layersInfo.Text = string.format("%d oculta%s · %d bloqueada%s", hidden, hidden == 1 and "" or "s", locked, locked == 1 and "" or "s")
	end
	S.onLayersChanged()

	local editTabs = {
		{ "transform", "Transformar", 96 }, { "arrange", "Organizar", 88 }, { "anim", "Animar", 72 },
		{ "group", "Grupo y trigger", 108 }, { "key", "Cámara y cielo", 104 }, { "style", "Color y material", 112 },
		{ "layers", "Capas", 64 },
	}

	--[[
		Pagina de CAMINO (Editor/Draw): pintar la ruta a mano. Un nivel
		nuevo es un lienzo en blanco; aqui se traza el camino clic a clic,
		y de cada tramo sale su segundo (largo / velocidad). Cuando el
		camino ya esta, en Ritmo se afinan los tiempos contra la cancion.
	]]
	local proute = page("route")
	local routeCol = column(proute, 1, 300, "Pintar el camino")
	UI.text(routeCol, {
		text = "Clic en el suelo: ahí dobla la línea. El largo del tramo marca el segundo del giro, y el lado del clic decide hacia dónde sigue.",
		size = 11, tone = "inkDim", order = 1, height = 52, wrap = true,
	})
	ui.routeInfo = UI.text(routeCol, { size = 12, order = 2, height = 34, wrap = true, align = "Left" })
	local routeRow = grid(routeCol, 3, 2, 1, 28)
	tip(tile(routeRow, "Deshacer trazo", 1, function()
		S.drawPop()
	end, "soft"), "Quita el último giro pintado (Retroceso)")
	tip(tile(routeRow, "Borrar camino", 2, function()
		S.drawClear()
	end, "soft"), "Deja el camino en blanco otra vez")
	local routeHelp = column(proute, 2, 300, "Cómo queda el ritmo")
	UI.text(routeHelp, {
		text = "La línea va a velocidad fija, así que un tramo largo es un giro tardío. Si quieres que los giros caigan justo en la música, píntalo primero y luego usa «Cuadrar todos» en Ritmo.",
		size = 11, tone = "inkDim", order = 1, height = 70, wrap = true,
	})

	--[[
		EL SUELO DEL NIVEL: pasillo o mapa libre (ver Rhythm.setFreeform).
		Aqui solo esta el boton y lo que dice; la decision la guarda el nivel
		(meta.freeform) y la respetan el juez, el camino y el paisaje.
	]]
	local worldCol = column(proute, 3, 280, "El suelo del nivel")
	ui.freeformButton = UI.button(worldCol, {
		name = "FreeformButton", text = "Mapa libre", size = 12, order = 1, height = 30, radius = 10, role = "choice",
		onClick = function()
			if Rhythm.setFreeform(S.data.meta.freeform ~= true) then
				status(S.data.meta.freeform
					and "Mapa libre: el camino ya no es suelo. Pon el terreno con piezas marcadas «Suelo»."
					or "Pasillo: el camino vuelve a ser el suelo.", "success")
			end
		end,
	})
	tip(ui.freeformButton, "El camino deja de ser suelo: lo pones tú con piezas (explanadas, islas, pilares)")
	ui.freeformInfo = UI.text(worldCol, { size = 11, tone = "inkDim", order = 2, height = 92, wrap = true, align = "Left" })
	S.refreshFreeform = function()
		local on = S.data.meta.freeform == true
		UI.setActive(ui.freeformButton, on)
		if on and S.startHasFloor == false then
			-- El fallo que mas va a pasar en mapa libre, dicho antes de probar.
			ui.freeformInfo.Text = "⚠ MAPA LIBRE SIN SUELO EN EL ARRANQUE. La línea sale del punto INICIO y ahí no hay ninguna pieza marcada «Suelo»: se caerá en el segundo 0. Pon una losa en el inicio (pieza «Suelo (se pisa)») o marca «Suelo» en lo que ya tengas."
			ui.freeformInfo.TextColor3 = Color3.fromRGB(255, 196, 92)
		else
			ui.freeformInfo.Text = on
				and "MAPA LIBRE. El jugador no ve el camino: lo ves solo tú, translúcido, como plano de trabajo. El suelo son las piezas marcadas «Suelo», así que caben explanadas anchas, islas o un nivel de solo pilares."
				or "PASILLO (lo normal). La cinta del camino es el suelo y fuera de ella se cae. Bueno para niveles de seguir el ritmo sin perderse."
			ui.freeformInfo.TextColor3 = UI.color.inkDim
		end
	end
	S.refreshFreeform()

	---------------- Pagina de RITMO (Editor/Rhythm) ----------------
	local pr = page("rhythm")
	local markCol = column(pr, 1, 200, "Giros")
	UI.button(markCol, { text = "Marcar giro (M)", size = 12, order = 1, height = 30, radius = 10, role = "primary", onClick = function()
		if not Rhythm.mark() then
			status("Ahí ya hay un giro (o el segundo no vale).", "inkSoft")
		end
	end })
	UI.button(markCol, { text = "Quitar el de aquí (Supr)", size = 12, order = 2, height = 28, radius = 10, onClick = function()
		if not Rhythm.removeNear() then
			status("No hay ningún giro cerca del cursor.", "inkSoft")
		end
	end })
	--[[
		Giros libres: por defecto la linea alterna un giro a cada lado. Con
		esto, el giro de aqui dobla al MISMO lado que el anterior, y la ruta
		deja de avanzar siempre en diagonal.
	]]
	UI.button(markCol, { text = "Girar al otro lado (J)", size = 12, order = 3, height = 28, radius = 10, onClick = function()
		if not Rhythm.flipTurn() then
			status("Pon el cursor cerca de un giro para cambiarlo de lado.", "inkSoft")
		end
	end })
	-- Marcas de golpe: un punto de la musica que no es un giro.
	local beatRow = grid(markCol, 4, 2, 1, 26)
	tip(tile(beatRow, "Golpe (K)", 1, function()
		status(Rhythm.markBeat() and "Golpe marcado (no es un giro)." or "Ahí ya hay una marca de golpe.", "inkSoft")
	end, "soft"), "Marca un golpe que NO es un giro, para atar animaciones a la música")
	tip(tile(beatRow, "Quitar golpe", 2, function()
		status(Rhythm.removeBeat() and "Marca de golpe quitada." or "No hay marca de golpe cerca.", "inkSoft")
	end, "soft"), "Quita la marca de golpe más cercana al cursor (Shift+K)")
	-- Detectar golpes: escucha la cancion y marca sola donde golpea.
	local autoRow = grid(markCol, 5, 2, 1, 26)
	tip(tile(autoRow, "Detectar golpes", 1, function()
		if Rhythm.startDetect() then
			status("Escuchando la canción… para con Espacio cuando quieras (o deja que acabe).", "inkSoft")
		else
			status("Primero pon la canción (Canción → Poner).", "danger")
		end
	end, "soft"), "Escucha la canción desde el cursor y marca sola los golpes (marcas verdes)")
	tip(tile(autoRow, "Golpes → giros", 2, function()
		local added = Rhythm.beatsToTurns()
		status(added > 0 and string.format("%d golpes convertidos en giros (Ctrl+Z lo deshace).", added) or "No hay marcas de golpe nuevas que convertir.", "inkSoft")
	end, "soft"), "Convierte las marcas de golpe en giros de la línea")
	local nudgeRow = grid(markCol, 3, 2, 1, 26)
	tile(nudgeRow, "◀ 0.01 s", 1, function() Rhythm.nudgeNear(-0.01) end, "soft")
	tile(nudgeRow, "0.01 s ▶", 2, function() Rhythm.nudgeNear(0.01) end, "soft")

	local tempoCol = column(pr, 2, 210, "Tempo")
	ui.tempoBoxes = {}
	for i, field in ipairs({ { "bpm", "BPM" }, { "firstBeatOffset", "Desfase (s)" }, { "studsPerBeat", "Studs / beat" } }) do
		local row = box(tempoCol, i, UDim2.new(1, 0, 0, 24), true, 4)
		UI.text(row, { text = field[2], size = 11, tone = "inkDim", order = 1, width = UDim2.new(0, 80, 1, 0), align = "Left" })
		local input = UI.textBox(row, { name = field[1], width = UDim2.new(1, -84, 1, 0), size = 12, radius = 8 })
		input.LayoutOrder = 2
		input.FocusLost:Connect(function()
			local v = parseNumber(input.Text)
			if v then
				Rhythm.setTempo(field[1], v)
			end
			input.Text = tostring(S.data.meta[field[1]] or "")
		end)
		ui.tempoBoxes[field[1]] = input
	end
	-- Pintar el camino (modo Camino): las acciones viven en Rhythm, que es
	-- quien sabe cambiar la lista de giros y redibujar la ruta.
	S.drawAt = function(point)
		Rhythm.drawAt(point)
		if S.onRouteChanged then
			S.onRouteChanged()
		end
	end
	S.drawPop = function()
		Rhythm.drawPop()
		if S.onRouteChanged then
			S.onRouteChanged()
		end
	end
	S.drawClear = function()
		Rhythm.drawClear()
		if S.onRouteChanged then
			S.onRouteChanged()
		end
	end
	S.onRouteChanged = function()
		local n = #S.data.turns
		local fin = S.data.turns[n]
		ui.routeInfo.Text = n == 0
			and "Camino en blanco: pincha en el suelo para el primer giro."
			or string.format("%d giro%s · el camino dura %.1f s", n, n == 1 and "" or "s", (fin or 0) + 2)
	end

	local tapRow = box(tempoCol, 4, UDim2.new(1, 0, 0, 26), true, 4)
	S.taps = {}
	S.tapTempo = function()
		local bpm = Rhythm.tap(S.taps, os.clock())
		S.measuredBpm = bpm
		ui.tapLabel.Text = bpm and string.format("≈ %.1f bpm", bpm) or string.format("toca %d veces…", math.max(Rhythm.TAP_MIN - #S.taps, 1))
	end
	UI.button(tapRow, { text = "Tap (B)", size = 12, order = 1, width = UDim2.new(0, 64, 1, 0), radius = 8, onClick = function() S.tapTempo() end })
	ui.tapLabel = UI.text(tapRow, { text = "tap tempo", size = 11, tone = "inkDim", order = 2, width = UDim2.new(1, -124, 1, 0) })
	UI.button(tapRow, { text = "Usar", size = 11, order = 3, width = UDim2.new(0, 48, 1, 0), radius = 8, onClick = function()
		if S.measuredBpm then
			Rhythm.setTempo("bpm", math.floor(S.measuredBpm * 10 + 0.5) / 10)
		end
	end })

	local quantCol = column(pr, 3, 190, "Cuantizar al marcar")
	local quantGrid = grid(quantCol, 1, 4, 1, 26)
	ui.quantButtons = {}
	local function setSub(sub)
		S.rhythmSub = sub
		for id, b in pairs(ui.quantButtons) do
			UI.setActive(b, id == sub)
		end
	end
	for i, choice in ipairs({ { 0, "No" }, { 1, "1" }, { 2, "½" }, { 4, "¼" } }) do
		ui.quantButtons[choice[1]] = tile(quantGrid, choice[2], i, function() setSub(choice[1]) end)
	end
	setSub(S.rhythmSub or 2)
	UI.button(quantCol, { text = "Cuantizar todos", size = 12, order = 2, height = 28, radius = 10, onClick = function()
		local merged = Rhythm.quantizeAllTurns()
		status(merged > 0 and string.format("Cuantizados; %d giro(s) caían encima de otro y se fundieron.", merged) or "Cuantizados.", "success")
	end })
	ui.metronomeButton = UI.button(quantCol, { text = "Metrónomo", size = 12, order = 3, height = 28, radius = 10, role = "choice", onClick = function()
		S.metronome = not S.metronome
		UI.setActive(ui.metronomeButton, S.metronome == true)
	end })
	S.metronomeSound = Instance.new("Sound")
	S.metronomeSound.Name = "Metronome"
	S.metronomeSound.SoundId = Config.sounds.click
	S.metronomeSound.Volume = 0.6
	S.metronomeSound.Parent = S.grid

	-- La cancion: el numero del audio subido a Roblox (Creator Hub).
	local songCol = column(pr, 0, 220, "Canción")
	local songRow = box(songCol, 1, UDim2.new(1, 0, 0, 26), true, 4)
	ui.songBox = UI.textBox(songRow, { name = "Song", width = UDim2.new(1, -60, 1, 0), size = 12, radius = 8, placeholder = "número del audio" })
	ui.songBox.LayoutOrder = 1
	ui.songBox.Text = (S.data.meta.audioId or ""):match("(%d+)") or ""
	UI.button(songRow, { text = "Poner", size = 11, order = 2, width = UDim2.new(0, 54, 1, 0), radius = 8, role = "primary", onClick = function()
		if Rhythm.setSong(ui.songBox.Text) then
			status(S.data.meta.audioId ~= "" and "Canción puesta. Espacio la reproduce." or "Canción quitada.", "success")
		end
		ui.songBox.Text = (S.data.meta.audioId or ""):match("(%d+)") or ""
	end })
	ui.songInfo = UI.text(songCol, { size = 11, tone = "inkSoft", order = 2, height = 30, wrap = true, align = "Left" })
	-- Lo que dice la cancion de si misma: cargando, su largo, o que no carga
	-- (sin permiso para este juego, o numero equivocado).
	S.songInfo = function()
		local sound = S.sound
		if not sound then
			ui.songInfo.Text = "Sin canción: pega el número del audio y pulsa Poner."
		elseif sound.TimeLength > 0 then
			local len = sound.TimeLength
			ui.songInfo.Text = string.format("Dura %d:%02d. Marca los giros tocando al ritmo.", math.floor(len / 60), math.floor(len % 60))
		elseif sound.IsLoaded then
			ui.songInfo.Text = "No suena: ¿el audio tiene permiso para este juego?"
		else
			ui.songInfo.Text = "Cargando la canción…"
		end
	end

	local infoCol = column(pr, 4, 240, "El nivel")
	ui.rhythmInfo = UI.text(infoCol, { size = 11, tone = "inkSoft", order = 1, height = 30, wrap = true, align = "Left" })
	ui.rhythmWarn = UI.text(infoCol, { size = 11, tone = "danger", order = 2, height = 30, wrap = true, align = "Left" })
	local infoGrid = grid(infoCol, 3, 2, 1, 26)
	tile(infoGrid, "Ir al aviso", 1, function()
		local crowded = Rhythm.crowded(S.data.turns)
		if #crowded > 0 then
			setTime(S.data.turns[crowded[1]])
		end
	end, "soft")
	tile(infoGrid, "Borrar todos", 2, function()
		if S.clearArmed then
			S.clearArmed = false
			Rhythm.clearAll()
			status("Giros borrados (Ctrl+Z los devuelve).", "inkSoft")
		else
			S.clearArmed = true
			status("Pulsa Borrar todos otra vez para quitar todos los giros.", "danger")
			task.delay(4, function() if S then S.clearArmed = false end end)
		end
	end, "soft")

	-- Borrar: solo una explicacion.
	local pd = page("delete")
	UI.text(pd, { text = "Clic sobre una pieza para borrarla. Con Editar puedes elegir varias y pulsar Borrar (o Supr).", size = 12, tone = "inkDim", wrap = true, width = UDim2.new(1, 0, 1, 0), align = "Left" })

	------------------------------------------------------------------
	-- Modo
	------------------------------------------------------------------
	local function setMode(mode)
		S.mode = mode
		ui.turnPieceButton.Visible = mode == "build"
		for id, b in pairs(ui.modeButtons) do
			UI.setActive(b, id == mode)
		end
		ui.hint.Text = mode == "build" and "Clic en el suelo coloca la pieza elegida. Q/E la giran. Shift+clic elige."
			or mode == "edit" and "Clic elige (Shift suma, arrastre en vacío barre). Flechas mueven, R rota, Supr borra."
			or mode == "rhythm" and "Espacio reproduce. Toca el mundo o pulsa M en cada golpe: es un giro. Supr quita el más cercano."
			or mode == "route" and "Clic en el suelo: ahí dobla la línea. El largo del tramo es el tiempo. Retroceso deshace el último."
			or "Clic sobre una pieza para borrarla."
		if mode == "route" then
			setTabs({})
			showPage("route")
		elseif mode == "build" then
			setTabs(buildTabs)
			local pageId = "cat:" .. (S.category or CATEGORIES[1].id)
			showPage(ui.pages[pageId] and pageId or buildTabs[1][1])
		elseif mode == "edit" then
			setTabs(editTabs)
			showPage(ui.pages[S.editPage or "transform"] and (S.editPage or "transform") or "transform")
		elseif mode == "rhythm" then
			setTabs({})
			showPage("rhythm")
			if S.onRhythmChanged then
				S.onRhythmChanged()
			end
		else
			setTabs({})
			showPage("delete")
		end
	end
	S.setMode = setMode

	------------------------------------------------------------------
	-- Linea de tiempo (sobre el dock)
	------------------------------------------------------------------
	ui.timeline = UI.panel(gui, {
		name = "Timeline", size = UDim2.new(1, -(MARGIN * 4 + COL_W * 2), 0, TIMELINE_H), position = UDim2.new(0.5, 0, 1, -(MARGIN + DOCK_H + 6)),
		anchor = Vector2.new(0.5, 1), padding = 4, paddingX = 8, radius = 12,
	})
	UI.list(ui.timeline, 6, true)
	ui.playButton = tip(UI.button(ui.timeline, { text = "▶", size = 13, order = 1, width = UDim2.new(0, 36, 1, 0), radius = 9, role = "primary", onClick = function()
		setPlaying(not S.playing)
	end }), "Reproducir / pausar la canción (Espacio)")
	tip(UI.button(ui.timeline, { text = "|◀", size = 11, order = 2, width = UDim2.new(0, 30, 1, 0), radius = 9, onClick = function() jumpCorner(-1) end }), "Giro anterior ( , )")
	tip(UI.button(ui.timeline, { text = "▶|", size = 11, order = 3, width = UDim2.new(0, 30, 1, 0), radius = 9, onClick = function() jumpCorner(1) end }), "Giro siguiente ( . )")
	ui.timeLabel = UI.text(ui.timeline, { text = "0.00 s", size = 12, font = UI.font.bold, order = 4, width = UDim2.new(0, 110, 1, 0), align = "Left" })
	ui.timeSlider = UI.slider(ui.timeline, { value = 0, onChange = function(rel)
		setTime(rel * (S.duration or 0), true)
	end })
	-- El ancho que queda tras los botones fijos y sus separaciones: si se
	-- añade uno nuevo hay que descontarlo aqui, o el ultimo se sale del
	-- panel y queda debajo de la columna derecha (no se puede pulsar).
	ui.timeSlider.frame.Size = UDim2.new(1, -(36 + 30 + 30 + 110 + 60 + 88 + 30 + 6 * 7), 1, 0)
	ui.timeSlider.frame.LayoutOrder = 5
	-- Dos marcas sobre la pista: donde empieza y termina lo seleccionado.
	local track = ui.timeSlider.frame:FindFirstChild("Track")
	local function mark(name)
		local m = Instance.new("Frame")
		m.Name = name
		m.AnchorPoint = Vector2.new(0.5, 0.5)
		m.Size = UDim2.new(0, 4, 0, 16)
		m.Position = UDim2.new(0, 0, 0.5, 0)
		m.BorderSizePixel = 0
		m.Visible = false
		m.ZIndex = 3
		m.Parent = track
		UI.corner(m, 2)
		UI.bind(m, function(p) m.BackgroundColor3 = p.ink end)
		return m
	end
	local startMark, endMark = mark("AnimStart"), mark("AnimEnd")
	ui.updateAnimMarks = function(startAt, endAt)
		local duration = math.max(S.duration or 0, 0.01)
		startMark.Visible = startAt ~= nil
		endMark.Visible = endAt ~= nil
		if startAt then
			startMark.Position = UDim2.new(math.clamp(startAt / duration, 0, 1), 0, 0.5, 0)
		end
		if endAt then
			endMark.Position = UDim2.new(math.clamp(endAt / duration, 0, 1), 0, 0.5, 0)
		end
	end
	ui.timeBox = UI.textBox(ui.timeline, { name = "GoTo", width = UDim2.new(0, 60, 1, 0), size = 11, radius = 9, placeholder = "ir a s" })
	ui.timeBox.LayoutOrder = 6
	ui.timeBox.FocusLost:Connect(function()
		local v = parseNumber(ui.timeBox.Text)
		if v then
			setTime(v)
		end
		ui.timeBox.Text = ""
	end)
	ui.gameCamButton = UI.button(ui.timeline, { name = "GameCam", text = "Cám. juego", size = 11, order = 7, width = UDim2.new(0, 88, 1, 0), radius = 9, role = "choice", onClick = function()
		S.gameCam = not S.gameCam
		UI.setActive(ui.gameCamButton, S.gameCam)
		applyFog()
		if not S.gameCam then
			camera.FieldOfView = 60
			S.cam.target = headAt(S.time)
		end
	end })
	UI.setActive(ui.gameCamButton, S.gameCam == true)
	tip(ui.gameCamButton, "Ver con la cámara del juego en este segundo")
	-- Playtest lo apaga al terminar una prueba (ver Playtest.stop).
	S.gameCamButton = ui.gameCamButton
	-- Plegar el dock: en pantallas bajas el catalogo se come el mundo.
	S.setDockHidden = function(hidden)
		S.dockHidden = hidden
		ui.dock.Visible = not hidden
		ui.dockButton.Text = hidden and "▲" or "▼"
		ui.timeline.Position = hidden and UDim2.new(0.5, 0, 1, -MARGIN) or UDim2.new(0.5, 0, 1, -(MARGIN + DOCK_H + 6))
	end
	ui.dockButton = UI.button(ui.timeline, { name = "DockToggle", text = "▼", size = 12, order = 8, width = UDim2.new(0, 30, 1, 0), radius = 9, onClick = function()
		S.setDockHidden(not S.dockHidden)
	end })
	tip(ui.dockButton, "Plegar o abrir el panel de abajo (H)")
	-- En una pantalla baja (movil apaisado) el dock se come el mundo: se
	-- empieza plegado.
	S.setDockHidden(camera.ViewportSize.Y < 560)

	--[[
		Los giros sobre la pista de la linea de tiempo (siempre) y la
		rejilla de beats (solo en Ritmo). Con muchos, se dibuja uno de cada
		k: la pista mide pocos cientos de pixeles.
	]]
	local ticks = Instance.new("Frame")
	ticks.Name = "Ticks"
	ticks.BackgroundTransparency = 1
	ticks.Size = UDim2.new(1, 0, 1, 0)
	ticks.ZIndex = 2
	ticks.Parent = track
	local function tick(at, width, height, transparency, tone)
		local duration = math.max(S.duration or 0, 0.01)
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.new(math.clamp(at / duration, 0, 1), 0, 0.5, 0)
		f.Size = UDim2.new(0, width, height, 0)
		f.BorderSizePixel = 0
		f.BackgroundTransparency = transparency
		f.ZIndex = 2
		f.Parent = ticks
		UI.bind(f, function(p) f.BackgroundColor3 = p[tone] end)
	end
	--[[
		En Ritmo cada giro de la pista se puede arrastrar: una agarradera
		invisible un poco mas ancha que la marca. Arrastrar mueve el giro
		(cuantizado si esta encendido) y el cursor con el; soltar redibuja
		la ruta. Todo el arrastre es un solo Ctrl+Z.
	]]
	local dragConn, endConn = nil, nil
	local function dragHandle(index, at)
		local duration = math.max(S.duration or 0, 0.01)
		local h = Instance.new("TextButton")
		h.Name = "TurnHandle"
		h.Text = ""
		h.AutoButtonColor = false
		h.BackgroundTransparency = 1
		h.AnchorPoint = Vector2.new(0.5, 0.5)
		h.Position = UDim2.new(math.clamp(at / duration, 0, 1), 0, 0.5, 0)
		h.Size = UDim2.new(0, 12, 1, 6)
		h.ZIndex = 4
		h.Parent = ticks
		h.MouseButton1Down:Connect(function()
			if dragConn then
				return
			end
			setPlaying(false)
			S.turnDragging = index
			local first = true
			dragConn = game:GetService("RunService").RenderStepped:Connect(function()
				local mouse = UserInputService:GetMouseLocation()
				local rel = math.clamp((mouse.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
				local t = rel * duration
				if Rhythm.dragTurn(index, t, first) then
					first = false
					h.Position = UDim2.new(math.clamp(S.data.turns[index] / duration, 0, 1), 0, 0.5, 0)
					status(string.format("Giro %d en %.2f s", index, S.data.turns[index]), "inkSoft")
				end
			end)
			endConn = UserInputService.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					if dragConn then
						dragConn:Disconnect()
						dragConn = nil
					end
					if endConn then
						endConn:Disconnect()
						endConn = nil
					end
					Rhythm.endDrag()
					S.drawTicks()
				end
			end)
		end)
		tip(h, "Arrastra para mover este giro")
	end
	S.drawTicks = function()
		ticks:ClearAllChildren()
		local meta = S.data.meta
		if S.mode == "rhythm" then
			local beats = Rhythm.beats(S.duration or 0, meta.bpm, meta.firstBeatOffset)
			local every = math.max(1, math.ceil(#beats / 300))
			for i = 1, #beats, every do
				tick(beats[i], 1, 0.35, 0.55, "inkDim")
			end
		end
		-- Las marcas de golpe (no son giros): doradas, mas bajas.
		for _, b in ipairs(meta.beats or {}) do
			tick(b, 3, 0.45, 0, "success")
		end
		local turns = S.data.turns or {}
		local every = math.max(1, math.ceil(#turns / 400))
		for i = 1, #turns, every do
			tick(turns[i], 2, 0.7, 0, "accent")
			if S.mode == "rhythm" and every == 1 then
				dragHandle(i, turns[i])
			end
		end
	end

	-- Cuando cambia el ritmo: las cajas, la informacion, los avisos y las marcas.
	S.onRhythmChanged = function()
		if S.songInfo then
			S.songInfo()
		end
		local meta = S.data.meta
		for key, input in pairs(ui.tempoBoxes) do
			input.Text = tostring(meta[key] or "")
		end
		local turns = S.data.turns or {}
		local text = string.format("%d giro%s", #turns, #turns == 1 and "" or "s")
		local beat = Rhythm.beatLength(meta.bpm)
		if #turns >= 2 and beat then
			local gap = turns[#turns] - turns[#turns - 1]
			text ..= string.format(" · último intervalo %.2f s (%.2f beats)", gap, gap / beat)
		elseif #turns == 0 then
			text ..= " · el nivel es una recta: marca el primero"
		end
		ui.rhythmInfo.Text = text
		-- Deshacer puede cambiar si el nivel es mapa libre: el boton lo dice.
		if S.refreshFreeform then
			S.refreshFreeform()
		end
		local crowded = Rhythm.crowded(turns)
		ui.rhythmWarn.Text = #crowded > 0
			and string.format("⚠ %d giro%s a menos de %.2f s del anterior: difícil de tocar.", #crowded, #crowded == 1 and "" or "s", Rhythm.CROWDED)
			or ""
		S.drawTicks()
	end

	S.onTimeChanged = function(fromSlider)
		ui.timeLabel.Text = string.format("%.2f / %.1f s", S.time, S.duration or 0)
		if not fromSlider then
			ui.timeSlider:Set((S.duration or 0) > 0 and S.time / S.duration or 0)
		end
		ui.playButton.Text = S.playing and "❚❚" or "▶"
		-- El texto en pantalla que toca en este segundo, como lo vera el
		-- jugador (marcadores Text de la escena).
		local current, start = nil, -math.huge
		if S.scene then
			for _, part in ipairs(S.scene:GetDescendants()) do
				local text = part:IsA("BasePart") and part:GetAttribute("Text")
				if typeof(text) == "string" then
					local at = tonumber(part:GetAttribute("At")) or 0
					local d = tonumber(part:GetAttribute("Duration")) or 3
					if at <= S.time and S.time < at + d and at > start then
						current, start = text, at
					end
				end
			end
		end
		ui.textPreview.Visible = current ~= nil
		ui.textPreviewLabel.Text = current or ""
	end

	------------------------------------------------------------------
	-- Que se ve cuando cambia la seleccion
	------------------------------------------------------------------
	S.onSelectionChanged = function()
		S.refreshCount()
		local list = selectedList()
		local first = list[1]

		--[[
			Las cajas de valores exactos ensenan lo que tiene la pieza
			elegida (la primera, si hay varias). Vacias cuando no hay nada:
			mas honesto que ensenar ceros que no son de nadie.
		]]
		if ui.exactBoxes then
			local pivot = first and (first:IsA("Model") and first:GetPivot() or first.CFrame)
			local size = (first and first:IsA("BasePart")) and first.Size or nil
			local rx, ry, rz = 0, 0, 0
			if pivot then
				rx, ry, rz = pivot:ToEulerAnglesYXZ()
			end
			local function escribe(name, value)
				local caja = ui.exactBoxes[name]
				if caja and not caja:IsFocused() then
					caja.Text = value and string.format("%.2f", value) or ""
				end
			end
			escribe("posx", pivot and pivot.Position.X)
			escribe("posy", pivot and pivot.Position.Y)
			escribe("posz", pivot and pivot.Position.Z)
			escribe("sizex", size and size.X)
			escribe("sizey", size and size.Y)
			escribe("sizez", size and size.Z)
			escribe("rotx", pivot and math.deg(rx))
			escribe("roty", pivot and math.deg(ry))
			escribe("rotz", pivot and math.deg(rz))
		end
		local kind = first and ((first:GetAttribute("CameraKey") == true and "camera")
			or (first:GetAttribute("SkyKey") == true and "sky")
			or (first:GetAttribute("Emit") ~= nil and "emit")
			or (first:GetAttribute("Sfx") ~= nil and "sfx")
			or (first:GetAttribute("Text") ~= nil and "text")
			or (first:GetAttribute("Jump") == true and "jump")
			or (first:GetAttribute("Target") ~= nil and "trigger")) or nil
		local isKey = kind == "camera" or kind == "sky" or kind == "emit" or kind == "sfx" or kind == "text" or kind == "jump"
		local anim = (first and not isKey) and first:GetAttribute("Anim") or nil
		local animated = anim ~= nil
		local continuous = anim == "spin" or anim == "pulse" or anim == "bob"
		local at = first and tonumber(first:GetAttribute("At")) or 0
		local duration = first and tonumber(first:GetAttribute("Duration")) or 0.6
		local blend = first and tonumber(first:GetAttribute("Blend")) or 1.5

		-- Animar.
		ui.animLabel.Text = kind == "trigger" and "Qué hace el trigger con su grupo" or "Animación con la música"
		for id, b in pairs(ui.animButtons) do
			UI.setActive(b, (anim or "none") == id)
		end
		ui.atRow.Visible = animated or kind ~= nil
		ui.durationRow.Visible = animated and not continuous
		ui.easingRow.Visible = animated and not continuous
		ui.fromLabel.Visible = anim == "slide"
		ui.fromRow.Visible = anim == "slide"
		ui.speedRow.Visible = anim == "spin" or anim == "bob"
		ui.amplitudeRow.Visible = anim == "bob"
		ui.moveRow.Visible = anim == "move" or anim == "key"
		ui.turnRow.Visible = anim == "turn" or anim == "key"
		ui.scaleRow.Visible = anim == "scale" or anim == "key"
		ui.fadeRow.Visible = anim == "fade"
		ui.tintButton.Visible = anim == "tint"
		ui.animInfo.Visible = animated
		ui.extraLabel.Visible = anim == "slide" or anim == "spin" or anim == "bob"
			or anim == "move" or anim == "turn" or anim == "scale" or anim == "fade" or anim == "tint" or anim == "key"
		-- Grupo y trigger.
		ui.groupRow.Visible = kind == nil
		ui.moreGroupsRow.Visible = kind == nil
		ui.targetRow.Visible = kind == "trigger"
		ui.keyLabel.Visible = kind == "trigger"
		-- Clave.
		ui.blendRow.Visible = kind == "camera" or kind == "sky"
		ui.camLabel.Visible = kind == "camera"
		ui.lookRow.Visible = kind == "camera"
		ui.fovRow.Visible = kind == "camera"
		ui.offsetInfo.Visible = kind == "camera"
		ui.camLabel2.Visible = kind == "camera"
		ui.offsetRow1.Visible = kind == "camera"
		ui.offsetRow2.Visible = kind == "camera"
		ui.skyLabel.Visible = kind == "sky"
		ui.skyRow.Visible = kind == "sky"
		ui.skyInfo.Visible = kind == "sky"
		ui.shakeLabel.Visible = kind == "camera"
		ui.rollRow.Visible = kind == "camera"
		ui.shakeRow.Visible = kind == "camera"
		ui.postLabel.Visible = kind == "sky"
		ui.postGrid.Visible = kind == "sky"
		ui.emitLabel.Visible = kind == "emit"
		ui.emitGrid.Visible = kind == "emit"
		ui.rateRow.Visible = kind == "emit"
		ui.emitDurationRow.Visible = kind == "emit"
		ui.sfxLabel.Visible = kind == "sfx"
		ui.sfxGrid.Visible = kind == "sfx"
		ui.sfxIdRow.Visible = kind == "sfx"
		ui.volumeRow.Visible = kind == "sfx"
		ui.textLabel.Visible = kind == "text"
		ui.textBox.Visible = kind == "text"
		ui.textDurationRow.Visible = kind == "text"
		ui.jumpLabel.Visible = kind == "jump"
		ui.jumpInfo.Visible = kind == "jump"
		ui.heightRow.Visible = kind == "jump"
		ui.spanRow.Visible = kind == "jump"
		ui.landRow.Visible = kind == "jump"
		ui.keyInfo.Text = isKey and "" or "Elige un marcador (clave de cámara o de cielo, partículas, sonido, texto, impulso) para ajustarlo aquí."

		-- Las cajas ensenan lo que Stage va a usar, con sus valores por defecto.
		if first then
			ui.atBox.Text = tostring(at)
			ui.durationBox.Text = tostring(duration)
			ui.blendBox.Text = tostring(blend)
			ui.speedBox.Text = tostring(first:GetAttribute("Speed") or 1)
			ui.amplitudeBox.Text = tostring(first:GetAttribute("Amplitude") or 1)
			local function vec(v)
				return typeof(v) == "Vector3" and string.format("%g, %g, %g", v.X, v.Y, v.Z) or ""
			end
			ui.moveBox.Text = vec(first:GetAttribute("Move"))
			ui.turnBox.Text = vec(first:GetAttribute("Turn"))
			ui.scaleBox.Text = tostring(first:GetAttribute("Scale") or 1)
			ui.fadeBox.Text = tostring(first:GetAttribute("Fade") or 1)
			ui.areaBox.Text = tostring(first:GetAttribute("Area") or 0)
			ui.spreadBox.Text = tostring(first:GetAttribute("Spread") or "")
			ui.lookBox.Text = tostring(first:GetAttribute("LookAhead") or Config.cameraLookAhead)
			ui.fovBox.Text = tostring(first:GetAttribute("Fov") or Config.cameraFov)
			ui.rollBox.Text = tostring(first:GetAttribute("Roll") or 0)
			local emit = first:GetAttribute("Emit")
			for id, b in pairs(ui.emitButtons) do
				UI.setActive(b, id == emit)
			end
			ui.rateBox.Text = tostring(first:GetAttribute("Rate") or "")
			ui.emitDurationBox.Text = tostring(first:GetAttribute("Duration") or "")
			local sfx = first:GetAttribute("Sfx")
			ui.sfxIdBox.Text = (typeof(sfx) == "string" and sfx:match("^%d+$")) and sfx or ""
			ui.volumeBox.Text = tostring(first:GetAttribute("Volume") or 0.8)
			ui.textBox.Text = tostring(first:GetAttribute("Text") or "")
			ui.textDurationBox.Text = tostring(first:GetAttribute("Duration") or 3)
			ui.heightBox.Text = tostring(first:GetAttribute("Height") or 14)
			ui.spanBox.Text = tostring(first:GetAttribute("Span") or 1.2)
			ui.shakeBox.Text = tostring(first:GetAttribute("Shake") or 0)
			for key, input in pairs(ui.postBoxes) do
				local v = first:GetAttribute(key)
				input.Text = v ~= nil and tostring(v) or ""
			end
			ui.groupBox.Text = tostring(first:GetAttribute("Group") or "")
			ui.moreGroupsBox.Text = Groups.format(Groups.clean(first:GetAttribute("Groups"), first:GetAttribute("Group"))):gsub(",", ", ")
			ui.targetBox.Text = tostring(first:GetAttribute("Target") or "")
			local easing = first:GetAttribute("Easing") or "out"
			for _, e in ipairs(EASINGS) do
				if e[1] == easing then ui.easingButton.Text = e[2] end
			end
		end
		local startAt, endAt = nil, nil
		if kind == "trigger" then
			local target = tonumber(first:GetAttribute("Target")) or 0
			local members = 0
			for _, obj in ipairs(S.scene:GetChildren()) do
				if Groups.has(obj, target) then
					members += 1
				end
			end
			ui.keyLabel.Text = string.format("Apunta al grupo %d (%d pieza%s)%s", target, members, members == 1 and "" or "s",
				animated and "" or " · elige en Animar qué hace")
		end
		if animated then
			startAt, endAt = at, (not continuous) and at + duration or nil
			-- Una clave viaja ANTES de su segundo: llega en At.
			if anim == "key" then
				startAt, endAt = math.max(at - duration, 0), at
			end
			ui.animInfo.Text = continuous and string.format("Desde el segundo %.2f de la canción", at)
				or string.format("Empieza en %.2f s · termina en %.2f s", at, at + duration)
		elseif kind == "camera" then
			startAt, endAt = at, at + blend
			ui.keyInfo.Text = string.format("Cámara · cambia en %.2f s, fundido %.1f s", at, blend)
			local offset = first:GetAttribute("Offset")
			ui.offsetInfo.Text = typeof(offset) == "Vector3"
				and string.format("A %.0f, %.0f, %.0f de la línea", offset.X, offset.Y, offset.Z)
				or "Donde la pone el juego"
		elseif kind == "sky" then
			startAt, endAt = at, at + blend
			ui.keyInfo.Text = string.format("Cielo · cambia en %.2f s, fundido %.1f s", at, blend)
			ui.skyInfo.Text = string.format("Fondo %s · luz %s", rgb(first:GetAttribute("Fog")), rgb(first:GetAttribute("Ambient")))
		elseif kind == "emit" then
			local d = tonumber(first:GetAttribute("Duration"))
			startAt, endAt = at, d and at + d or nil
			ui.keyInfo.Text = d and string.format("Partículas · de %.2f a %.2f s", at, at + d) or string.format("Partículas · desde %.2f s hasta el final", at)
		elseif kind == "text" then
			local d = tonumber(first:GetAttribute("Duration")) or 3
			startAt, endAt = at, at + d
			ui.keyInfo.Text = string.format("Texto · de %.2f a %.2f s", at, at + d)
		elseif kind == "sfx" then
			startAt = at
			ui.keyInfo.Text = string.format("Sonido · suena en %.2f s (al reproducir)", at)
		elseif kind == "jump" then
			--[[
				Un impulso no tiene "segundo propio": salta cuando la linea
				llega hasta el, igual que un diamante se recoge al pasar.
				Aqui se dice en que segundo cae eso, que es lo que hace
				falta saber para colocarlo con la musica.
			]]
			local p = first.CFrame.Position
			local cuando = S.track and World.routeTime(S.track.corners, S.times or {}, S.speed or 1, p.X, p.Z) or nil
			local sube = tonumber(first:GetAttribute("Height")) or 14
			local dura = tonumber(first:GetAttribute("Span")) or 1.2
			local cae = tonumber(first:GetAttribute("Land")) or 0
			local donde = cae ~= 0 and string.format(", cae a %.1f", cae) or ", cae al suelo"
			if cuando then
				startAt, endAt = cuando, cuando + dura
				ui.keyInfo.Text = string.format("Impulso · salta al pasar, sobre el segundo %.2f · sube %.0f, vuela %.1f s%s", cuando, sube, dura, donde)
			else
				ui.keyInfo.Text = string.format("Impulso · salta al pasar la línea · sube %.0f, vuela %.1f s%s", sube, dura, donde)
			end
		end
		if ui.updateAnimMarks then
			ui.updateAnimMarks(startAt, endAt)
		end

		-- La pestana que toca: una clave se ajusta en "Cámara y cielo".
		if S.mode == "edit" and isKey and S.page ~= "key" then
			showPage("key")
		elseif S.mode == "edit" and not isKey and S.page == "key" and first then
			showPage(kind == "trigger" and "anim" or "transform")
		end

		if #list == 0 then
			ui.selectionLabel.Text = "Nada seleccionado"
			UI.setActive(ui.solidButton, false)
			UI.setActive(ui.floorButton, false)
			return
		end
		local part = first:IsA("BasePart") and first or partsOf(first)[1]
		local solid = part and part:GetAttribute("Solid") == true
		local floor = part and part:GetAttribute("Floor") == true
		UI.setActive(ui.solidButton, solid)
		UI.setActive(ui.floorButton, floor)
		local flags = {}
		if solid then table.insert(flags, "sólido") end
		if floor then table.insert(flags, "suelo") end
		if anim then table.insert(flags, "animado") end
		local size = part and string.format("%.1f × %.1f × %.1f", part.Size.X, part.Size.Y, part.Size.Z) or ""
		ui.selectionLabel.Text = string.format("%d elegido(s)\n%s\n%s\n%s", #list, first.Name, size, table.concat(flags, ", "))
	end

	-- Lo que se ve arranca de lo que se recuerda (al volver de probar).
	ui.stepButton.Text = "Rejilla " .. tostring(S.step)
	-- Por setLayer, para que el numero salga limpio tambien al reabrir.
	S.setLayer(S.layer)
	setMaterial(S.material)
	if S.piece and ui.pieceButtons[S.piece.id] then
		UI.setActive(ui.pieceButtons[S.piece.id], true)
	elseif not S.piece then
		setPiece(CATEGORIES[1].items[1])
	end
	setMode(S.mode or "build")
	S.onRhythmChanged()
	S.onTimeChanged()
	S.onSelectionChanged()
end

Interface.buildUI = buildUI

return Interface
