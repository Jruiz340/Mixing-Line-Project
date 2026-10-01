--[[
	Dancing Line Tools
	Plugin de Studio para construir niveles con autoria. Studio ya sabe
	mover, escalar y colorear; este plugin pone lo que Studio no sabe: por
	donde va la linea y cuando, y como se ata lo construido a la musica.

	Pestanas:
	  Ruta     elegir nivel, dibujar la ruta con tiempos y beats, abrir y
	           guardar el escenario del nivel.
	  Tiempo   el cursor: en que segundo estas, donde esta la linea,
	           escuchar desde ahi, mirar con la camara del juego.
	  Objeto   atar la seleccion a la musica (animacion, segundo, curva,
	           solido, suelo) y previsualizarla.
	  Camara   claves de camara por tiempo.
	  Cielo    claves de color de fondo y luz por tiempo.
	  Probar   entrar al juego directo al nivel desde un segundo.
	  Ayuda    el flujo de trabajo, paso a paso.

	Se compila con Rojo (plugin.project.json) a la carpeta de plugins
	locales de Studio; Studio lo recarga solo al cambiar el archivo.
]]

local Widgets = require(script.Widgets)
local State = require(script.State)
local Route = require(script.Route)
local Cursor = require(script.Cursor)
local Objects = require(script.Objects)
local Keys = require(script.Keys)
local Preview = require(script.Preview)
local Export = require(script.Export)

local toolbar = plugin:CreateToolbar("Dancing Line")
local button = toolbar:CreateButton("DancingLineTools", "Herramientas para construir niveles", "rbxassetid://4458901886", "Herramientas")

local widget = plugin:CreateDockWidgetPluginGui("DancingLineTools", DockWidgetPluginGuiInfo.new(
	Enum.InitialDockState.Right, false, false, 360, 620, 300, 400
))
widget.Title = "Dancing Line Tools"
widget.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local root = Instance.new("Frame")
root.BackgroundColor3 = Widgets.color.bg
root.BorderSizePixel = 0
root.Size = UDim2.new(1, 0, 1, 0)
root.Parent = widget

-- Barra de pestanas arriba; el contenido de cada una en un scroll.
-- Ocho pestanas en dos filas de cuatro: en una sola fila no caben con
-- nombre legible.
local TAB_ROWS, TAB_COLUMNS, TAB_HEIGHT = 2, 4, 30
local tabBar = Instance.new("Frame")
tabBar.BackgroundColor3 = Widgets.color.panel
tabBar.BorderSizePixel = 0
tabBar.Size = UDim2.new(1, 0, 0, TAB_ROWS * TAB_HEIGHT)
tabBar.Parent = root
local tabLayout = Instance.new("UIGridLayout")
tabLayout.CellSize = UDim2.new(1 / TAB_COLUMNS, 0, 0, TAB_HEIGHT)
tabLayout.CellPadding = UDim2.new(0, 0, 0, 0)
tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabLayout.Parent = tabBar

local content = Instance.new("Frame")
content.BackgroundTransparency = 1
content.Position = UDim2.new(0, 0, 0, TAB_ROWS * TAB_HEIGHT)
content.Size = UDim2.new(1, 0, 1, -TAB_ROWS * TAB_HEIGHT)
content.Parent = root

local pages = {}
local tabButtons = {}

local function showPage(id)
	for pageId, page in pairs(pages) do
		page.Visible = pageId == id
	end
	for pageId, b in pairs(tabButtons) do
		b.BackgroundColor3 = pageId == id and Widgets.color.bg or Widgets.color.panel
		b.TextColor3 = pageId == id and Widgets.color.accent or Widgets.color.inkDim
	end
end

local TABS = {
	{ "ruta", "Ruta" }, { "tiempo", "Tiempo" }, { "objeto", "Objeto" },
	{ "camara", "Cámara" }, { "cielo", "Cielo" }, { "probar", "Probar" }, { "editor", "Editor" }, { "ayuda", "?" },
}

for i, tab in ipairs(TABS) do
	local b = Instance.new("TextButton")
	b.AutoButtonColor = false
	b.BorderSizePixel = 0
	b.Font = Enum.Font.GothamBold
	b.TextSize = 13
	b.Text = tab[2]
	b.LayoutOrder = i
	b.Parent = tabBar
	b.MouseButton1Click:Connect(function()
		showPage(tab[1])
	end)
	tabButtons[tab[1]] = b

	local page = Widgets.scroll(content)
	page.Visible = false
	pages[tab[1]] = page
end

-- Si Rojo no esta conectado, se dice en cada pestana en vez de fallar.
local mods, problem = State.modules()

local function guarded(page, build)
	if not mods then
		local col = Widgets.column(page, 8, 10)
		Widgets.title(col, "Dancing Line Tools")
		Widgets.label(col, problem or "No encuentro el juego.", { wrap = true, color = Widgets.color.warn })
		Widgets.hint(col, "Conecta Rojo y vuelve a abrir el plugin (cierra y abre la ventana).")
		return
	end
	local ok, err = pcall(build, page)
	if not ok then
		local col = Widgets.column(page, 8, 10)
		Widgets.label(col, "Esta pestana fallo al armarse:", { color = Widgets.color.danger })
		Widgets.label(col, tostring(err), { wrap = true, size = 12 })
	end
end

guarded(pages.ruta, Route.tab)
guarded(pages.tiempo, Cursor.tab)
guarded(pages.objeto, Objects.tab)
guarded(pages.camara, Keys.cameraTab)
guarded(pages.cielo, Keys.skyTab)
guarded(pages.probar, Preview.tab)
guarded(pages.editor, Export.tab)

do
	local col = Widgets.column(pages.ayuda, 8, 10)
	Widgets.title(col, "Como se construye un nivel")
	Widgets.hint(col, [[
1. GIROS. Dentro del juego, con el editor de tap (pestaña Comunidad → Crear un nivel, o editorMode en Config), marca los giros al ritmo y pega la tabla en un archivo de Levels/. Rojo lo trae a Studio.

2. RUTA. Aquí, en Ruta: elige el nivel y "Dibujar ruta". Verás el camino, el segundo de cada esquina, una marca por beat y los diamantes. "Abrir escenario para editar" crea el Model del nivel en el Workspace.

3. CONSTRUIR. Con las herramientas normales de Studio (Mover, Escalar, Rotar, Color), pon tus bloques, árboles, edificios, lo que quieras, dentro del Model del escenario. Usa Models para agrupar cosas que se mueven juntas.

4. TIEMPO. En Tiempo, arrastra el cursor o escucha desde un segundo: el cubo blanco te dice dónde está la línea en ese instante. Deja el cursor en el momento en que quieras que algo pase.

5. ATAR A LA MÚSICA. Selecciona un objeto, ve a Objeto, elige la animación (sube, cae, aparece, gira, late...), "= tiempo del cursor", "Pegar al beat", y "Aplicar". "Previsualizar" te lo muestra en Studio. Marca Sólido si debe matar, Suelo si se puede pisar.

6. CÁMARA Y CIELO. Mueve la cámara de Studio a donde te guste, ve a Cámara, "+ Nueva clave", "Usar la vista actual de Studio", "Guardar clave". En Cielo, elige colores de fondo y luz para un momento (el drop).

7. PROBAR. En Probar, "Preparar previsualización" y Play: entras directo al nivel desde el segundo del cursor. Reintentar vuelve al mismo punto.

8. GUARDAR. "Guardar escenario" (o dale a Play: se guarda solo) y Ctrl+S para guardar el place. Commitea el .rbxl cuando cambie un escenario.
]])
	Widgets.separator(col)
	Widgets.title(col, "Atributos que escribe el plugin")
	Widgets.hint(col, "Anim, At, Duration, Easing, From, Speed, Amplitude, Solid, Floor; CameraKey (At, Offset, LookAhead, Fov, Blend); SkyKey (At, Fog, Ambient, Blend). Están documentados en Stage.luau. Puedes editarlos también a mano en el panel de Propiedades → Atributos.")
end

showPage("ruta")

button.Click:Connect(function()
	widget.Enabled = not widget.Enabled
end)
widget:GetPropertyChangedSignal("Enabled"):Connect(function()
	button:SetActive(widget.Enabled)
end)

plugin.Unloading:Connect(function()
	Cursor.clear()
end)
