--[[
	QuickBar — la barra junto a la pieza, como en Theme Park Tycoon 2
	(10/10/2026)

	En TPT2, al poner algo, al lado de la pieza salen ↻ ✗ ✓ y abajo una
	fila con subir, bajar, la altura y los pasos; todo a mano, sin teclas,
	que es lo que lo hace tan comodo en el movil. Aqui igual: cuando hay
	algo elegido (y al poner una pieza, la pieza puesta queda elegida),
	encima de ella flota una barra:

	  ↻        girar lo elegido (lo que diga el paso de giro)
	  ▼ ▲      bajar / subir (medio stud o el paso de la rejilla)
	  "2.5 m"  a que altura esta su base
	  ⇔ 2      el paso de la rejilla al mover y colocar (como X)
	  90°      cuanto gira cada vez: 90, 45, 15 o 5 (tambien R y Q/E)
	  Se pisa  la linea la puede pisar (el Suelo de siempre)
	  ✕        quitarlo
	  ✓        listo: soltar la seleccion

	La barra sigue a la pieza en pantalla y no se sale de ella; si la
	pieza queda detras de la camara, se queda arriba al centro. Con el
	raton sale con la Mano; con el dedo, tambien al poner.

	Parte del editor (ver Editor/init.luau).
]]

local camera = workspace.CurrentCamera

local UI = require(script.Parent.Parent:WaitForChild("UI"))
local Common = require(script.Parent:WaitForChild("Common"))
local Selection = require(script.Parent:WaitForChild("Selection"))
local Actions = require(script.Parent:WaitForChild("Actions"))

local MARGIN = Common.MARGIN
local TOP_H = Common.TOP_H

local QuickBar = {}

-- El estado del editor abierto (nil si esta cerrado); lo pone init.
local S = nil
function QuickBar.bind(state)
	S = state
end

-- Cuanto gira cada vez (grados), de grueso a fino.
QuickBar.ROT_STEPS = { 90, 45, 15, 5 }

-- Las herramientas, con su icono (la columna izquierda, ver Interface).
QuickBar.TOOLS = {
	{ "build", "🧱", "Poner", "Poner piezas del catálogo (1)" },
	{ "edit", "✋", "Mano", "Elegir, mover y cambiar lo que ya está (2)" },
	{ "pick", "💧", "Copiar", "Cuentagotas: toca una pieza y copias su color y material" },
	{ "paint", "🖌", "Pintar", "Pincel: toca piezas y se pintan con el color y material elegidos" },
	{ "delete", "🗑", "Borrar", "Toca una pieza para quitarla (3)" },
	{ "rhythm", "🎵", "Ritmo", "La canción, el tempo y las marcas de golpe (4)" },
}

function QuickBar.rotStep()
	return S and S.rotStep or 90
end

function QuickBar.nextRot()
	local i = table.find(QuickBar.ROT_STEPS, QuickBar.rotStep()) or 1
	S.rotStep = QuickBar.ROT_STEPS[(i % #QuickBar.ROT_STEPS) + 1]
	if S.status then
		S.status(string.format("Cada giro: %d°.", S.rotStep), "inkSoft")
	end
	QuickBar.refresh()
end

-- La base (lo mas bajo) de un objeto del escenario.
local function bottomOf(obj)
	local low = math.huge
	for _, part in ipairs(Selection.partsOf(obj)) do
		local cf, s = part.CFrame, part.Size / 2
		-- Lo que baja la caja girada desde su centro.
		local down = math.abs(cf.XVector.Y) * s.X + math.abs(cf.YVector.Y) * s.Y + math.abs(cf.ZVector.Y) * s.Z
		low = math.min(low, cf.Position.Y - down)
	end
	return low
end
QuickBar.bottomOf = bottomOf

local function topOf(obj)
	local high = -math.huge
	for _, part in ipairs(Selection.partsOf(obj)) do
		local cf, s = part.CFrame, part.Size / 2
		local up = math.abs(cf.XVector.Y) * s.X + math.abs(cf.YVector.Y) * s.Y + math.abs(cf.ZVector.Y) * s.Z
		high = math.max(high, cf.Position.Y + up)
	end
	return high
end

----------------------------------------------------------------------
-- Construir la barra (lo llama Interface.buildUI)
----------------------------------------------------------------------

function QuickBar.build(ui, gui, tip)
	tip = tip or function(obj)
		return obj
	end
	local bar = UI.panel(gui, {
		name = "PieceBar", size = UDim2.new(0, 0, 0, 44), position = UDim2.new(0.5, 0, 0, 120),
		anchor = Vector2.new(0.5, 1), padding = 4, paddingX = 5, radius = 12, visible = false,
	})
	bar.AutomaticSize = Enum.AutomaticSize.X
	bar.ZIndex = 30
	UI.list(bar, 4, true)
	local function button(name, text, order, width, onClick, hint, role)
		local b = UI.button(bar, {
			name = name, text = text, size = 15, order = order, width = UDim2.new(0, width, 1, 0),
			radius = 9, role = role, onClick = onClick,
		})
		tip(b, hint)
		return b
	end
	ui.pbTurn = button("Turn", "↻", 1, 38, function()
		Actions.rotateSelection("y", QuickBar.rotStep())
	end, "Girar lo elegido (R)")
	ui.pbDown = button("Down", "▼", 2, 38, function()
		Actions.moveSelection(Vector3.new(0, -S.layerStep(), 0))
	end, "Bajar (Av Pág)")
	ui.pbUp = button("Up", "▲", 3, 38, function()
		Actions.moveSelection(Vector3.new(0, S.layerStep(), 0))
	end, "Subir (Re Pág)")
	ui.pbHeight = UI.text(bar, { text = "0 m", size = 12, order = 4, width = UDim2.new(0, 54, 1, 0) })
	tip(ui.pbHeight, "A qué altura está su base")
	ui.pbStep = button("Step", "⇔ 2", 5, 52, function()
		S.nextStep()
		QuickBar.refresh()
	end, "Paso al mover y colocar (X)")
	ui.pbRot = button("RotStep", "90°", 6, 48, function()
		QuickBar.nextRot()
	end, "Cuánto gira cada vez: 90, 45, 15 o 5 grados")
	ui.pbFloor = button("Floor", "Se pisa", 7, 66, function()
		if S.toggleAttr then
			S.toggleAttr("Floor")
		end
		QuickBar.refresh()
	end, "La línea puede pisarla (Suelo)", "choice")
	ui.pbDelete = button("Delete", "✕", 8, 38, function()
		Actions.deleteSelection()
	end, "Quitar lo elegido (Supr)")
	ui.pbDone = button("Done", "✓", 9, 38, function()
		Selection.clearSelection()
	end, "Listo: soltar la selección (Esc)", "primary")
	ui.pieceBar = bar
	QuickBar.refresh()
end

-- Lo que la barra dice (pasos, Se pisa): al cambiar la seleccion o un paso.
function QuickBar.refresh()
	local ui = S and S.ui
	if not ui or not ui.pieceBar then
		return
	end
	ui.pbStep.Text = "⇔ " .. tostring(S.step)
	ui.pbRot.Text = string.format("%d°", QuickBar.rotStep())
	local list = Selection.selectedList()
	local first = list[1] and Selection.partsOf(list[1])[1]
	UI.setActive(ui.pbFloor, first ~= nil and first:GetAttribute("Floor") == true)
end

----------------------------------------------------------------------
-- Cada frame: seguir a lo elegido
----------------------------------------------------------------------

function QuickBar.update()
	local ui = S and S.ui
	local bar = ui and ui.pieceBar
	if not bar then
		return
	end
	local list = Selection.selectedList()
	--[[
		Poniendo piezas con el raton, la barra saltaria encima de cada pieza
		recien puesta y taparia el sitio del siguiente clic: ahi sale solo
		con el dedo (que es como en TPT2: pones, ajustas, ✓). Con la Mano
		(Editar), siempre.
	]]
	local show = #list > 0 and S.mode ~= "rhythm" and not S.tourRunning
		and (S.mode ~= "build" or S.lastTouch == true)
	if not show then
		bar.Visible = false
		return
	end
	-- Encima de lo elegido (del primero; con varios, del centro de todos).
	local sum, top, low = Vector3.zero, -math.huge, math.huge
	for _, obj in ipairs(list) do
		sum += Selection.pivotOf(obj).Position
		top = math.max(top, topOf(obj))
		low = math.min(low, bottomOf(obj))
	end
	local center = sum / #list
	ui.pbHeight.Text = string.format("%s m", (math.abs(low) < 0.05) and "0" or string.format("%.1f", low))
	local k = S.uiScale or 1
	local screen = camera.ViewportSize / k
	local point, onScreen = camera:WorldToViewportPoint(Vector3.new(center.X, top + 1.5, center.Z))
	local w = bar.AbsoluteSize.X / k
	local x, y
	if onScreen and point.Z > 0 then
		x = math.clamp(point.X / k, w / 2 + 8, screen.X - w / 2 - 8)
		-- Que no tape la barra de arriba ni quede bajo la de abajo.
		y = math.clamp(point.Y / k - 24, MARGIN * 3 + TOP_H + 40 + 44, screen.Y - 220)
	else
		x, y = screen.X / 2, MARGIN * 3 + TOP_H + 40 + 44
	end
	bar.Position = UDim2.new(0, x, 0, y)
	bar.Visible = true
end

return QuickBar
