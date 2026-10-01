--[[
	Arrange
	Herramientas para construir de verdad (Fase 2): repetir en fila y en
	rejilla, alinear, repartir, reflejar, elegir (todo, invertir, iguales) y
	llevar la seleccion a la linea en el segundo del cursor.

	Todas trabajan sobre la seleccion y, si cambian el escenario, hacen
	antes su paso de historial (snapshot): se deshacen con Ctrl+Z. Las
	cajas son las del mundo (alineadas a los ejes) y se leen siempre desde
	la pose base (neutral), nunca desde la animada.

	Posiciones con CFrame.Position y no con part.Position: es lo mismo en
	Roblox y asi las pruebas corren tambien fuera de Studio (Lune).

	Parte del editor (ver Editor/init.luau).
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local LevelData = require(Modules:WaitForChild("LevelData"))
local Config = require(Modules:WaitForChild("Config"))
local World = require(Modules:WaitForChild("World"))
local Track = require(Modules:WaitForChild("Track"))

local Timeline = require(script.Parent:WaitForChild("Timeline"))
local Selection = require(script.Parent:WaitForChild("Selection"))
local History = require(script.Parent:WaitForChild("History"))
local neutral = Timeline.neutral
local positionAt = Timeline.positionAt
local partsOf = Selection.partsOf
local pivotOf = Selection.pivotOf
local refreshHighlights = Selection.refreshHighlights
local selectedList = Selection.selectedList
local setPivot = Selection.setPivot
local snapshot = History.snapshot

local Arrange = {}

-- El estado del editor abierto (nil si esta cerrado); lo pone init.
local S = nil
function Arrange.bind(state)
	S = state
end

-- Cuantas copias como mucho de una vez (una rejilla de 12 x 12).
Arrange.MAX_COPIES = 144

local AXES = { x = Vector3.xAxis, y = Vector3.yAxis, z = Vector3.zAxis }
local function component(v, axis)
	return axis == "x" and v.X or axis == "y" and v.Y or v.Z
end

----------------------------------------------------------------------
-- Cajas
----------------------------------------------------------------------

-- La caja del mundo (min, max) de un objeto: la parte suelta o todas las
-- partes de un Model, con sus giros.
local function boundsOf(obj)
	local lo = Vector3.new(math.huge, math.huge, math.huge)
	local hi = -lo
	for _, part in ipairs(partsOf(obj)) do
		local half = part.Size / 2
		for _, sx in ipairs({ -1, 1 }) do
			for _, sy in ipairs({ -1, 1 }) do
				for _, sz in ipairs({ -1, 1 }) do
					local p = part.CFrame:PointToWorldSpace(Vector3.new(half.X * sx, half.Y * sy, half.Z * sz))
					lo = Vector3.new(math.min(lo.X, p.X), math.min(lo.Y, p.Y), math.min(lo.Z, p.Z))
					hi = Vector3.new(math.max(hi.X, p.X), math.max(hi.Y, p.Y), math.max(hi.Z, p.Z))
				end
			end
		end
	end
	if lo.X == math.huge then
		local at = pivotOf(obj).Position
		return at, at
	end
	return lo, hi
end

-- La caja de toda la seleccion.
local function boundsOfAll(list)
	local lo = Vector3.new(math.huge, math.huge, math.huge)
	local hi = -lo
	for _, obj in ipairs(list) do
		local a, b = boundsOf(obj)
		lo = Vector3.new(math.min(lo.X, a.X), math.min(lo.Y, a.Y), math.min(lo.Z, a.Z))
		hi = Vector3.new(math.max(hi.X, b.X), math.max(hi.Y, b.Y), math.max(hi.Z, b.Z))
	end
	return lo, hi
end

local function choose(list)
	S.selected = {}
	for _, obj in ipairs(list) do
		S.selected[obj] = true
	end
	refreshHighlights()
end

----------------------------------------------------------------------
-- Repetir
----------------------------------------------------------------------

--[[
	Copias de la seleccion desplazadas por `offsets` (una copia por cada
	desplazamiento). Se elige todo (lo original y las copias), para poder
	mover la fila entera.
]]
local function copiesAt(offsets)
	local list = selectedList()
	if #list == 0 or #offsets == 0 then
		return 0
	end
	snapshot()
	local data = {}
	for _, obj in ipairs(list) do
		local d = LevelData.objectToData(obj)
		if d then
			table.insert(data, d)
		end
	end
	local all = table.clone(list)
	for _, offset in ipairs(offsets) do
		for _, d in ipairs(data) do
			local copy = LevelData.buildObject(d, S.scene)
			if copy then
				setPivot(copy, pivotOf(copy) + offset)
				table.insert(all, copy)
			end
		end
	end
	choose(all)
	return #offsets
end

--[[
	Repite la seleccion `count` veces en fila hacia `direction` (un eje con
	signo: "+x", "-x", "+z", "-z", "+y", "-y"). Cada copia queda pegada a la
	anterior (el paso es el tamano de la seleccion en ese eje) mas `gap`.
]]
local function repeatRow(direction, count, gap)
	local list = selectedList()
	if #list == 0 then
		return 0
	end
	neutral()
	local sign = direction:sub(1, 1) == "-" and -1 or 1
	local axis = direction:sub(2, 2)
	local lo, hi = boundsOfAll(list)
	local stride = component(hi - lo, axis) + (gap or 0)
	count = math.clamp(math.floor(count or 1), 1, Arrange.MAX_COPIES)
	local offsets = {}
	for i = 1, count do
		table.insert(offsets, AXES[axis] * (sign * stride * i))
	end
	return copiesAt(offsets)
end

-- Repite la seleccion en una rejilla de columns x rows sobre el suelo
-- (X y Z), con la seleccion en la esquina de menor X y menor Z.
local function repeatGrid(columns, rows, gap)
	local list = selectedList()
	if #list == 0 then
		return 0
	end
	neutral()
	columns = math.max(math.floor(columns or 1), 1)
	rows = math.max(math.floor(rows or 1), 1)
	if columns * rows - 1 > Arrange.MAX_COPIES then
		return 0
	end
	local lo, hi = boundsOfAll(list)
	local size = hi - lo
	local dx, dz = size.X + (gap or 0), size.Z + (gap or 0)
	local offsets = {}
	for c = 0, columns - 1 do
		for r = 0, rows - 1 do
			if c > 0 or r > 0 then
				table.insert(offsets, Vector3.new(dx * c, 0, dz * r))
			end
		end
	end
	return copiesAt(offsets)
end

----------------------------------------------------------------------
-- Alinear y repartir
----------------------------------------------------------------------

--[[
	Alinea la seleccion en un eje: "min" lleva el borde menor de cada objeto
	al menor de todos, "max" el mayor al mayor, "center" cada centro al
	centro de todo.
]]
local function align(axis, mode)
	local list = selectedList()
	if #list < 2 then
		return false
	end
	snapshot()
	local lo, hi = boundsOfAll(list)
	local target = mode == "min" and component(lo, axis)
		or mode == "max" and component(hi, axis)
		or (component(lo, axis) + component(hi, axis)) / 2
	for _, obj in ipairs(list) do
		local a, b = boundsOf(obj)
		local current = mode == "min" and component(a, axis)
			or mode == "max" and component(b, axis)
			or (component(a, axis) + component(b, axis)) / 2
		setPivot(obj, pivotOf(obj) + AXES[axis] * (target - current))
	end
	return true
end

--[[
	Reparte la seleccion en un eje con huecos iguales entre objetos: el
	primero y el ultimo se quedan donde estan y los de en medio se colocan
	entre ellos, en el orden en que ya estaban.
]]
local function distribute(axis)
	local list = selectedList()
	if #list < 3 then
		return false
	end
	snapshot()
	local items = {}
	for _, obj in ipairs(list) do
		local a, b = boundsOf(obj)
		table.insert(items, { obj = obj, lo = component(a, axis), size = component(b - a, axis) })
	end
	table.sort(items, function(p, q) return p.lo + p.size / 2 < q.lo + q.size / 2 end)
	local first, last = items[1], items[#items]
	local span = (last.lo + last.size) - first.lo
	local sizes = 0
	for _, item in ipairs(items) do
		sizes += item.size
	end
	local gap = (span - sizes) / (#items - 1)
	local cursor = first.lo + first.size + gap
	for i = 2, #items - 1 do
		local item = items[i]
		setPivot(item.obj, pivotOf(item.obj) + AXES[axis] * (cursor - item.lo))
		cursor += item.size + gap
	end
	return true
end

----------------------------------------------------------------------
-- Reflejar
----------------------------------------------------------------------

-- El reflejo de un CFrame en el plano axis = center: la posicion se
-- refleja y el giro pasa a M R M (M = la reflexion), que es un giro de
-- verdad (no invierte la pieza). Para piezas simetricas en su eje local
-- (bloques, rampas, cilindros, esferas) es exactamente su imagen.
local function mirrorCFrame(cf, axis, center)
	local m = axis == "x" and Vector3.new(-1, 1, 1) or Vector3.new(1, 1, -1)
	local p = cf.Position
	local position = axis == "x" and Vector3.new(2 * center - p.X, p.Y, p.Z) or Vector3.new(p.X, p.Y, 2 * center - p.Z)
	local function flip(v)
		return Vector3.new(v.X * m.X, v.Y * m.Y, v.Z * m.Z)
	end
	-- Columnas de R: los ejes locales en el mundo. M R M = M * (R * M).
	local x, y, z = cf.XVector, cf.YVector, cf.ZVector
	local mx, my, mz = flip(x) * m.X, flip(y) * m.Y, flip(z) * m.Z
	return CFrame.fromMatrix(position, mx, my, mz)
end

--[[
	Refleja la seleccion como en un espejo, en el plano que pasa por su
	centro (perpendicular a X o a Z). Un Model se refleja parte por parte
	(una escalera sube hacia el otro lado); un prefab, que se guarda solo
	por su pivote, se refleja entero.
]]
local function mirror(axis)
	local list = selectedList()
	if #list == 0 then
		return false
	end
	snapshot()
	local lo, hi = boundsOfAll(list)
	local center = (component(lo, axis) + component(hi, axis)) / 2
	for _, obj in ipairs(list) do
		if obj:IsA("Model") and typeof(obj:GetAttribute("Prefab")) ~= "string" then
			local pivot = obj:GetPivot()
			for _, part in ipairs(partsOf(obj)) do
				part.CFrame = mirrorCFrame(part.CFrame, axis, center)
			end
			if not obj.PrimaryPart then
				obj.WorldPivot = mirrorCFrame(pivot, axis, center)
			end
		else
			setPivot(obj, mirrorCFrame(pivotOf(obj), axis, center))
		end
	end
	return true
end

----------------------------------------------------------------------
-- Elegir y llevar a la linea
----------------------------------------------------------------------

-- Lo que se puede elegir (lo oculto o bloqueado no: ver Layers).
local function objects()
	local list = {}
	for _, obj in ipairs(S.scene:GetChildren()) do
		if (obj:IsA("BasePart") or obj:IsA("Model")) and Selection.pickable(obj) then
			table.insert(list, obj)
		end
	end
	return list
end

local function selectAll()
	choose(objects())
end

-- Lo que no estaba elegido pasa a estarlo, y al reves.
local function invert()
	local chosen = {}
	for _, obj in ipairs(selectedList()) do
		chosen[obj] = true
	end
	local list = {}
	for _, obj in ipairs(objects()) do
		if not chosen[obj] then
			table.insert(list, obj)
		end
	end
	choose(list)
end

-- Todo lo que se llama como lo elegido (las piezas del catalogo se llaman
-- como su ficha: "Bloque", "Árbol", "Pincho (mata)"...).
local function selectSimilar()
	local names = {}
	for _, obj in ipairs(selectedList()) do
		names[obj.Name] = true
	end
	if next(names) == nil then
		return
	end
	local list = {}
	for _, obj in ipairs(objects()) do
		if names[obj.Name] then
			table.insert(list, obj)
		end
	end
	choose(list)
end

-- A la derecha de quien va por la linea en direccion dir (en XZ).
local function rightOf(dir)
	return dir:Cross(Vector3.yAxis)
end

-- Cuanto hay que apartarse del centro de la ruta para que algo de este
-- ancho quede justo al lado del camino (sin pisarlo), mas `gap`.
local function besideDistance(halfWidth, gap)
	return Config.pathWidth / 2 + halfWidth + (gap or 0)
end

--[[
	Lleva la seleccion a donde pasa la linea en el segundo del cursor (su
	centro en X y Z; la altura no cambia). Es el "pegado a la ruta": pones
	el cursor en el golpe de la musica y el obstaculo queda justo ahi.
	side: nil = encima de la linea; -1 / 1 = justo al lado izquierdo /
	derecho del camino (mirando hacia donde va la linea), mas gap studs.
]]
local function toLine(side, gap)
	local list = selectedList()
	if #list == 0 then
		return false
	end
	snapshot()
	local lo, hi = boundsOfAll(list)
	local center = (lo + hi) / 2
	local at, dir = positionAt(S.time)
	if side then
		local right = rightOf(dir)
		local size = hi - lo
		-- El ancho que cuenta es el que queda de lado respecto a la linea.
		local half = math.abs(right.X) * size.X / 2 + math.abs(right.Z) * size.Z / 2
		at += right * (side * besideDistance(half, gap))
	end
	local delta = Vector3.new(at.X - center.X, 0, at.Z - center.Z)
	for _, obj in ipairs(list) do
		setPivot(obj, pivotOf(obj) + delta)
	end
	return true
end

--[[
	Vestir la ruta (el "auto-build" de GD, a la manera de Dancing Line):
	la seleccion es la plantilla y se repite a lo largo del camino cada
	`spacing` studs, a un lado (side -1 / 1) o a los dos (side 0), justo al
	lado del camino mas `gap`. Entre los segundos `from` y `to` (nil = toda
	la ruta, con la cola final). Las copias giran con el tramo: la
	plantilla se piensa para un tramo que va en +X. Donde una copia pisaria
	el camino (en las esquinas) no se pone. Devuelve cuantas puso.
]]
Arrange.MAX_DRESS = 600
local function dressRoute(spacing, side, gap, from, to)
	local list = selectedList()
	if #list == 0 or not S.track or not spacing or spacing <= 0 then
		return 0
	end
	neutral()
	local track = S.track
	local speed = track.speed
	if not speed or speed <= 0 then
		return 0
	end
	local times = track.times
	local finish = (times[#times] or 0) + World.TAIL_SECONDS
	from = math.max(from or 0, 0)
	to = math.min(to or finish, finish)
	if to <= from then
		return 0
	end

	local lo, hi = boundsOfAll(list)
	local size = hi - lo
	local center = (lo + hi) / 2
	-- La plantilla pensada para un tramo en +X: lo que sobresale hacia el
	-- lado es su ancho en Z.
	local half = size.Z / 2
	local reach = besideDistance(half, gap)
	-- La ruta entera (con la cola) para saber si una copia pisa el camino.
	local route = table.clone(track.corners)
	route[#times + 1] = (track.corners[#times] or Vector3.zero) + World.directionFor(#times + 1, track.spins) * speed * World.TAIL_SECONDS
	local clearance = Config.pathWidth / 2 + half - 0.01

	local data = {}
	for _, obj in ipairs(list) do
		local d = LevelData.objectToData(obj)
		if d then
			table.insert(data, { data = d, offset = pivotOf(obj).Position - center })
		end
	end
	if #data == 0 then
		return 0
	end

	snapshot()
	local sides = side == 0 and { -1, 1 } or { side }
	local placed = {}
	local step = spacing / speed
	local t = from
	while t <= to + 1e-6 and #placed < Arrange.MAX_DRESS do
		local at, dir = Track.positionAt(track, t)
		local right = rightOf(dir)
		-- Un tramo en +Z es la plantilla girada 90 grados.
		local yaw = dir.Z ~= 0 and CFrame.Angles(0, math.rad(-90), 0) or CFrame.new()
		for _, s in ipairs(sides) do
			local spot = at + right * (s * reach)
			if World.distanceToRoute(route, spot.X, spot.Z) >= clearance then
				for _, item in ipairs(data) do
					local copy = LevelData.buildObject(item.data, S.scene)
					if copy then
						local pivot = pivotOf(copy)
						local rotation = yaw * (pivot - pivot.Position)
						local offset = yaw:VectorToWorldSpace(item.offset)
						setPivot(copy, CFrame.new(Vector3.new(spot.X, center.Y, spot.Z) + offset) * rotation)
						table.insert(placed, copy)
					end
				end
			end
		end
		t += step
	end
	choose(placed)
	return #placed
end

Arrange.boundsOf = boundsOf
Arrange.boundsOfAll = boundsOfAll
Arrange.repeatRow = repeatRow
Arrange.repeatGrid = repeatGrid
Arrange.align = align
Arrange.distribute = distribute
Arrange.mirrorCFrame = mirrorCFrame
Arrange.mirror = mirror
Arrange.selectAll = selectAll
Arrange.invert = invert
Arrange.selectSimilar = selectSimilar
Arrange.toLine = toLine
Arrange.dressRoute = dressRoute
Arrange.rightOf = rightOf

return Arrange
