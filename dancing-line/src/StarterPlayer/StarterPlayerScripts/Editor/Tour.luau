--[[
	Tour
	La guia paso a paso del editor (boton "Guía" arriba). No sale sola:
	solo cuando se pide. Recorre todas las herramientas en orden: oscurece
	la pantalla menos lo que explica, lo marca con un borde que late y pone
	al lado una tarjeta con que es y como se usa, con Atras / Siguiente /
	Salir (y las flechas del teclado). Algunos pasos cambian de modo o de
	pestana para ensenar lo que hay dentro; al salir, el editor vuelve al
	modo en que estaba.

	Los pasos son datos (STEPS): el objetivo se busca por Name dentro del
	ScreenGui del editor (Interface nombra lo que la guia necesita), asi
	que si un boton se mueve, la guia lo sigue encontrando. Un paso sin
	objetivo sale en el centro.

	Parte del editor (ver Editor/init.luau).
]]

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Tour = {}

local S = nil
function Tour.bind(state)
	S = state
end

--[[
	{ target = Name, lista de Names (se marca la caja que los cubre a
	  todos) o nil, title, text, prepare = function(S) o nil }
	prepare corre antes de mostrar el paso (cambiar de modo o pestana).
]]
Tour.STEPS = {
	{ title = "Bienvenido al editor",
		text = "Esta guía te enseña todas las herramientas, una por una. Usa Siguiente y Atrás (o las flechas ← →). Puedes salir cuando quieras y volver con el botón Guía." },
	{ target = { "Undo", "Redo" }, title = "Deshacer y rehacer",
		text = "Todo se deshace: cada acción es un paso. Ctrl+Z deshace y Ctrl+Y rehace." },
	{ target = "LevelName", title = "El nombre del nivel",
		text = "Toca aquí para cambiarle el nombre. Se guarda con el nivel." },
	{ target = "Save", title = "Guardar",
		text = "Guarda el nivel en tu cuenta (Ctrl+S). Cada guardado aparta la versión anterior en Copias, por si quieres volver atrás." },
	{ target = "Play", title = "Probar",
		text = "Juega el nivel desde el principio. Si lo completas desde el inicio queda verificado: solo así se puede hacer oficial." },
	{ target = "PlayHere", title = "Probar aquí",
		text = "Juega aquí mismo, sin salir del editor, desde el INICIO y con lo que hay ahora (sin guardar). Clic o Espacio giran, Esc para. Al morir vuelves al editor justo antes de ese punto y tu línea queda dibujada con una marca roja. Atajo: P (Shift+P sigue desde el último checkpoint)." },
	{ target = "Speed", title = "Velocidad de prueba",
		text = "1x, 0.75x o 0.5x: prueba más despacio para practicar un pasaje difícil. A menos de 1x no cuenta ni verifica." },
	{ target = "Exit", title = "Salir",
		text = "Vuelve al menú. Si hay cambios sin guardar te avisa antes." },
	{ target = { "Mode_build", "Mode_rhythm" }, title = "Las herramientas",
		text = "🧱 Poner (1) coloca piezas. ✋ Mano (2) elige y cambia lo que ya está: encima sale una barra con ↻ ▼ ▲, la altura, los pasos, ✕ y ✓. 💧 copia el color de una pieza y 🖌 pinta tocando. 🗑 Borrar (3). 🎵 Ritmo (4): la canción y sus golpes." },
	{ target = "Tabs", title = "Construir: el catálogo",
		prepare = function(st) st.setMode("build") end,
		text = "Cada pestaña es una categoría: básicos, estructuras, cada mundo, marcadores y tus prefabs. Elige una pieza y toca el mundo para colocarla." },
	{ target = "Tab_cat:keys", title = "Marcadores",
		prepare = function(st) st.setMode("build") st.showPage("cat:keys") end,
		text = "Lo que manda en el nivel, y todo lo pones tú: INICIO (la flecha dice hacia dónde sale la línea), META (se gana al pisarla), GIRO (de toque o de momento: si el jugador toca dentro de su caja o en su tramo, gira a su lado), VELOCIDAD (al pisar o en un segundo), impulso, diamante, corona y checkpoint. También cámara, cielo, trigger, partículas, sonido y texto. Al jugar no se ven." },
	{ target = "LayerHere", title = "La altura se señala",
		text = "El contorno que sigue al ratón es la huella de la pieza, y el palo que baja dice a qué altura está. Para construir a la altura de algo que ya está puesto, apunta a su cara y pulsa C (o este botón): la capa salta ahí. Y si mantienes pulsado y arrastras, pintas una pieza en cada celda: un suelo entero de una pasada, y un solo deshacer." },
	{ target = "TurnPiece", title = "Girar la pieza",
		prepare = function(st) st.setMode("build") end,
		text = "Gira la pieza antes de colocarla (Q / E con teclado)." },
	{ target = { "ViewLabel", "PlayerViewButton" }, title = "La vista",
		text = "Rejilla: el paso al mover y colocar. Capa ▼▲ (o [ ]): a qué altura se construye. Seguir línea (L): la cámara va con la línea mientras suena. Vista jugador (V): marca en el suelo lo que verá quien juegue." },
	{ target = "Mode_edit", title = "Editar",
		prepare = function(st) st.setMode("edit") end,
		text = "Toca una pieza para elegirla. Shift + clic suma o quita. Arrastrar sobre el vacío barre y elige todo lo que quede dentro." },
	{ target = "Right", title = "Lo elegido",
		text = "Copiar, pegar, duplicar, borrar, soltar y centrar la cámara. En pantallas táctiles, Sumar y Barrer hacen lo de Shift y el arrastre." },
	-- (13/11/2026) lo nuevo del editor (PLAN_EDITOR.md, fases 1 a 7)
	{ target = "OutlineButton", title = "El esquema",
		text = "Todo lo que hay en tu nivel, ordenado: inicio y meta, marcadores, suelo, sólidos y decorado. Con buscador y filtros; el ojo oculta una pieza en el editor y el candado evita elegirla sin querer. Doble clic la encuadra." },
	{ target = "InspectorButton", title = "Propiedades",
		text = "Todo de lo elegido en un sitio: posición, tamaño y giro (escribe el número o arrastra la letra del eje), el color con su código y los colores de tu nivel, el material, Sólido, Suelo y grupo." },
	{ target = "ToolsButton", title = "Herramientas de zona",
		text = "Como WorldEdit: reemplazar un color o un material (en lo elegido o en todo el nivel), apilar copias desplazadas, rellenar un área desde la primera pieza elegida y dispersar decorado con una semilla. Todo se deshace." },
	{ target = "PaletteButton", title = "Buscar una acción",
		text = "Ctrl+K o este botón: escribe lo que quieres hacer (duplicar, rejilla, cámara…) y Enter. Encuentra cualquier botón del editor. Y un clic derecho rápido abre el menú circular con lo de siempre." },
	{ target = "Tab_transform", title = "Transformar",
		prepare = function(st) st.setMode("edit") st.showPage("transform") end,
		text = "Mover, girar y cambiar el tamaño con números o con las flechas que aparecen sobre la pieza. Aquí también decides si es Sólido (mata) o Suelo (se pisa)." },
	{ target = "Tab_arrange", title = "Organizar",
		prepare = function(st) st.setMode("edit") st.showPage("arrange") end,
		text = "Repetir en fila o en rejilla, alinear, repartir, espejo, elegir iguales y \"A la línea\": lleva la pieza a donde pasó la línea (en tu última prueba con P) en el segundo del cursor." },
	{ target = "Tab_anim", title = "Animar",
		prepare = function(st) st.setMode("edit") st.showPage("anim") end,
		text = "Pon el cursor en el golpe de la música y elige qué hace la pieza: aparecer, caer, subir, girar, latir, moverse, cambiar de color… También poses: mueve la pieza y guarda dónde está en ese segundo." },
	{ target = "Tab_group", title = "Grupos y triggers",
		prepare = function(st) st.setMode("edit") st.showPage("group") end,
		text = "Un grupo (número) une piezas. Un trigger anima a todo su grupo a la vez, como en Geometry Dash. Los canales cambian el color de muchas piezas juntas." },
	{ target = "Tab_key", title = "Marcador",
		prepare = function(st) st.setMode("edit") st.showPage("key") end,
		text = "Ajusta el marcador que elijas: el lado de un giro y su tramo, la velocidad, cuánto sube un impulso; zoom, giro y temblor de la cámara; color del cielo; partículas, sonidos y textos en pantalla." },
	{ target = "Tab_style", title = "Color y material",
		prepare = function(st) st.setMode("edit") st.showPage("style") end,
		text = "El color y el material de lo nuevo y de lo elegido." },
	{ target = "Tab_layers", title = "Capas",
		prepare = function(st) st.setMode("edit") st.showPage("layers") end,
		text = "Oculta o bloquea capas para trabajar sin tocar el resto del nivel." },
	{ title = "Cómo se mueve la línea",
		text = "No hay camino marcado. La línea sale del INICIO y avanza sola; cada toque del jugador la gira 90°, un lado y luego el otro. Mientras haya suelo debajo (piezas marcadas «Suelo») sigue; sin suelo cae con la gravedad y, si no aterriza en nada, muere. En el aire tocar no gira. Se gana pisando la META." },
	{ target = { "CanvasButton", "WeatherButton" }, title = "El taller",
		text = "El suelo de baldosas que no se acaba y el clima (nieve o motas) son del taller, no del nivel: no se guardan y no salen en la partida. Están para ver dónde estás mientras construyes." },
	{ target = "Mode_rhythm", title = "Ritmo",
		prepare = function(st) st.setMode("rhythm") end,
		text = "La música del nivel. Pon la canción (número del audio), dale a Espacio y marca los golpes (clic, toque o M): son tu guía para poner giros, cambios de velocidad y animaciones justo en el ritmo." },
	{ target = "PageHolder", title = "Las herramientas de ritmo",
		prepare = function(st) st.setMode("rhythm") end,
		text = "Canción, marcar y quitar golpes, ajustarlos 0.01 s, detectarlos solos, cuadrarlos al tempo, BPM y desfase, tap tempo (B) y metrónomo. Studs/beat × BPM da la velocidad a la que sale la línea." },
	{ target = "Timeline", title = "La línea de tiempo",
		text = "Es la canción. ▶ reproduce (Espacio), |◀ ▶| saltan de marca en marca, la barra mueve el cursor. Verde: tus marcas de golpe. Color: los giros de tu última prueba. Arriba, un puntito por animación (azul: cámara y cielo); abajo, en rojo y naranja, donde los toques van muy seguidos." },
	{ target = "LoopAB", title = "Bucle A–B",
		text = "Un toque marca el principio en el cursor, otro el final, y ese tramo se repite solo al reproducir: para afinar una parte sin volver al inicio. Otro toque lo quita." },
	{ target = "GameCam", title = "Cámara del juego",
		text = "Mira el nivel con la misma cámara que verá quien juegue, en ese segundo." },
	{ target = "DockToggle", title = "Plegar el panel",
		text = "Pliega el panel de abajo para ver más mundo (H)." },
	{ title = "La cámara",
		text = "WASD mueve, I / O sube y baja, Shift acelera, Q / E gira. La rueda acerca hacia donde apunta el ratón. Clic derecho orbita, botón central desplaza. F encuadra lo elegido (o doble clic en una pieza), G muestra todo el nivel. Con el dedo: uno orbita, dos desplazan, pellizcar acerca." },
	{ title = "Atajos que ahorran tiempo",
		text = "Ctrl+D duplica, Ctrl+A elige todo. Flechas mueven lo elegido (Shift ×4, Alt fino). P prueba aquí desde el INICIO, Shift+P desde el último checkpoint. , y . saltan de marca en marca (con Shift, de beat en beat). Inicio y Fin van al principio y al final. Ctrl+Shift+1..4 guarda una posición de cámara y Ctrl+1..4 vuelve a ella." },
	{ target = "ReviewButton", title = "Revisar",
		text = "Antes de publicar, esto te dice todo lo que está mal: cuántas partes llevas de las 6000 que caben, si falta el INICIO o la META, si la salida no tiene suelo, giros puestos en el aire… Cada problema es un botón que te lleva al sitio, y la X (o Esc) lo cierra. Mira el nivel con los ojos del MISMO juez que juzga la partida." },
	{ target = "HelpButton", title = "Ayuda",
		text = "La chuleta con todos los atajos. Y si pasas el ratón por encima de un botón, te dice qué hace." },
	{ target = "GuideButton", title = "¡Listo!",
		text = "Esa es la guía. Vuelve a abrirla aquí cuando quieras. Ahora, a crear." },
}

local ui = nil
local index = 0
local conn = nil
local inputConn = nil
local modeBefore = nil

local function find(name)
	if not name or not S or not S.gui then
		return nil
	end
	local obj = S.gui:FindFirstChild(name, true)
	if obj and obj:IsA("GuiObject") and obj.Visible and obj.AbsoluteSize.X > 0 then
		return obj
	end
	return nil
end

-- Cuatro paneles oscuros alrededor del hueco, el marco que late y la
-- tarjeta. Se colocan cada frame: si la interfaz se mueve, la guia sigue.
local function build(UI)
	local holder = Instance.new("Frame")
	holder.Name = "Tour"
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.new(1, 0, 1, 0)
	holder.ZIndex = 50
	holder.Parent = S.gui
	local shades = {}
	for i = 1, 4 do
		local f = Instance.new("Frame")
		f.BorderSizePixel = 0
		f.BackgroundColor3 = Color3.new(0, 0, 0)
		f.BackgroundTransparency = 0.45
		f.ZIndex = 50
		f.Active = true
		f.Parent = holder
		shades[i] = f
	end
	local ring = Instance.new("Frame")
	ring.BackgroundTransparency = 1
	ring.ZIndex = 51
	ring.Parent = holder
	UI.corner(ring, 10)
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 3
	stroke.Parent = ring
	UI.bind(stroke, function(p) stroke.Color = p.accent end)

	local card = UI.panel(holder, { name = "TourCard", size = UDim2.new(0, 340, 0, 0), anchor = Vector2.new(0, 0), padding = 14, paddingX = 16, radius = 14, transparency = 0 })
	card.AutomaticSize = Enum.AutomaticSize.Y
	card.ZIndex = 52
	UI.list(card, 8)
	local count = UI.text(card, { size = 11, font = UI.font.bold, tone = "inkDim", order = 1, height = 14, align = "Left" })
	local title = UI.text(card, { size = 18, font = UI.font.display, tone = "accent", order = 2, height = 24, align = "Left" })
	local body = UI.text(card, { size = 13, tone = "inkSoft", order = 3, height = 0, wrap = true, align = "Left" })
	body.AutomaticSize = Enum.AutomaticSize.Y
	body.Size = UDim2.new(1, 0, 0, 0)
	local row = Instance.new("Frame")
	row.BackgroundTransparency = 1
	row.Size = UDim2.new(1, 0, 0, 32)
	row.LayoutOrder = 4
	row.Parent = card
	UI.list(row, 6, true)
	local exit = UI.button(row, { text = "Salir", size = 12, order = 1, width = UDim2.new(0, 70, 1, 0), radius = 9, role = "ghost" })
	local back = UI.button(row, { text = "‹ Atrás", size = 12, order = 2, width = UDim2.new(0, 96, 1, 0), radius = 9 })
	local nextButton = UI.button(row, { text = "Siguiente ›", size = 12, order = 3, width = UDim2.new(0, 120, 1, 0), radius = 9, role = "primary" })
	for _, obj in ipairs(card:GetDescendants()) do
		if obj:IsA("GuiObject") then
			obj.ZIndex = 53
		end
	end
	return { holder = holder, shades = shades, ring = ring, card = card, count = count, title = title, body = body, back = back, nextButton = nextButton, exit = exit }
end

local function layout()
	if not ui then
		return
	end
	local step = Tour.STEPS[index]
	-- El ScreenGui del editor lleva un UIScale: las medidas de pantalla
	-- (Absolute*) son pixeles reales y los Offset, pixeles "virtuales".
	local k = S.uiScale or 1
	local screen = S.gui.AbsoluteSize / k
	local names = step and step.target
	if typeof(names) == "string" then
		names = { names }
	end
	local target = nil
	local pad = 6
	local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
	for _, name in ipairs(names or {}) do
		local obj = find(name)
		if obj then
			target = obj
			local p, s = obj.AbsolutePosition / k, obj.AbsoluteSize / k
			x0, y0 = math.min(x0, p.X - pad), math.min(y0, p.Y - pad)
			x1, y1 = math.max(x1, p.X + s.X + pad), math.max(y1, p.Y + s.Y + pad)
		end
	end
	if target then
		-- (la caja ya cubre todos los objetivos)
	else
		x0, y0, x1, y1 = screen.X / 2, screen.Y / 2, screen.X / 2, screen.Y / 2
	end
	local sh = ui.shades
	sh[1].Position, sh[1].Size = UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, math.max(y0, 0))
	sh[2].Position, sh[2].Size = UDim2.new(0, 0, 0, y1), UDim2.new(1, 0, 1, -y1)
	sh[3].Position, sh[3].Size = UDim2.new(0, 0, 0, y0), UDim2.new(0, math.max(x0, 0), 0, y1 - y0)
	sh[4].Position, sh[4].Size = UDim2.new(0, x1, 0, y0), UDim2.new(1, -x1, 0, y1 - y0)
	ui.ring.Visible = target ~= nil
	ui.ring.Position = UDim2.new(0, x0, 0, y0)
	ui.ring.Size = UDim2.new(0, x1 - x0, 0, y1 - y0)
	ui.ring:FindFirstChildOfClass("UIStroke").Transparency = 0.2 + math.sin(os.clock() * 5) * 0.2

	-- La tarjeta: debajo del objetivo si cabe, si no encima; sin objetivo,
	-- en el centro. Siempre dentro de la pantalla.
	local cw, ch = ui.card.AbsoluteSize.X / k, math.max(ui.card.AbsoluteSize.Y / k, 120)
	local cx, cy
	if target then
		cx = (x0 + x1) / 2 - cw / 2
		cy = y1 + 12
		if cy + ch > screen.Y - 8 then
			cy = y0 - ch - 12
		end
		if cy < 8 then
			-- Ni arriba ni abajo: al lado.
			cy = math.clamp((y0 + y1) / 2 - ch / 2, 8, screen.Y - ch - 8)
			cx = x1 + 12
			if cx + cw > screen.X - 8 then
				cx = x0 - cw - 12
			end
		end
	else
		cx, cy = screen.X / 2 - cw / 2, screen.Y / 2 - ch / 2
	end
	ui.card.Position = UDim2.new(0, math.clamp(cx, 8, math.max(8, screen.X - cw - 8)), 0, math.clamp(cy, 8, math.max(8, screen.Y - ch - 8)))
end

local function show(i)
	index = math.clamp(i, 1, #Tour.STEPS)
	local step = Tour.STEPS[index]
	if step.prepare then
		pcall(step.prepare, S)
	end
	ui.count.Text = string.format("Paso %d de %d", index, #Tour.STEPS)
	ui.title.Text = step.title
	ui.body.Text = step.text
	ui.back.Visible = index > 1
	ui.nextButton.Text = index == #Tour.STEPS and "Terminar" or "Siguiente ›"
	layout()
end

function Tour.stop(closing)
	if conn then
		conn:Disconnect()
		conn = nil
	end
	if inputConn then
		inputConn:Disconnect()
		inputConn = nil
	end
	if ui then
		ui.holder:Destroy()
		ui = nil
	end
	if S then
		S.tourRunning = false
	end
	if not closing and S and modeBefore and S.setMode then
		S.setMode(modeBefore)
	end
	modeBefore = nil
end

function Tour.isRunning()
	return ui ~= nil
end

function Tour.start(UI)
	Tour.stop()
	modeBefore = S.mode
	S.tourRunning = true
	ui = build(UI)
	ui.nextButton.MouseButton1Click:Connect(function()
		if index >= #Tour.STEPS then
			Tour.stop()
		else
			show(index + 1)
		end
	end)
	ui.back.MouseButton1Click:Connect(function()
		show(index - 1)
	end)
	ui.exit.MouseButton1Click:Connect(Tour.stop)
	conn = RunService.RenderStepped:Connect(layout)
	inputConn = UserInputService.InputBegan:Connect(function(input)
		if not ui then
			return
		end
		if input.KeyCode == Enum.KeyCode.Right or input.KeyCode == Enum.KeyCode.Return then
			if index >= #Tour.STEPS then
				Tour.stop()
			else
				show(index + 1)
			end
		elseif input.KeyCode == Enum.KeyCode.Left then
			show(index - 1)
		elseif input.KeyCode == Enum.KeyCode.Escape then
			Tour.stop()
		end
	end)
	show(1)
end

return Tour
