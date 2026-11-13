--[[
	Actions
	Lo que se le hace al escenario: colocar, borrar, mover, rotar, escalar,
	pintar, animar, copiar y pegar; y guardar. Toda accion que cambia el
	escenario hace antes su foto (History.snapshot).

	Parte del editor (ver Editor/init.luau).
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local PathBuilder = require(Modules:WaitForChild("PathBuilder"))
local LevelData = require(Modules:WaitForChild("LevelData"))
local GameCamera = require(Modules:WaitForChild("GameCamera"))
local Config = require(Modules:WaitForChild("Config"))
local Review = require(Modules:WaitForChild("Review"))

local Common = require(script.Parent:WaitForChild("Common"))
local Catalog = require(script.Parent:WaitForChild("Catalog"))
local Timeline = require(script.Parent:WaitForChild("Timeline"))
local Selection = require(script.Parent:WaitForChild("Selection"))
local History = require(script.Parent:WaitForChild("History"))
local deepCopy = Common.deepCopy
local snap = Common.snap
local ANIM_ATTRS = Catalog.ANIM_ATTRS
local themed = Catalog.themed
local neutral = Timeline.neutral
local partsOf = Selection.partsOf
local pivotOf = Selection.pivotOf
local refreshHighlights = Selection.refreshHighlights
local selectObject = Selection.selectObject
local selectedList = Selection.selectedList
local setPivot = Selection.setPivot
local serialize = History.serialize
local snapshot = History.snapshot

local Actions = {}

-- El estado del editor abierto (nil si esta cerrado); lo pone init.
local S = nil
function Actions.bind(state)
	S = state
end

----------------------------------------------------------------------
-- Acciones
----------------------------------------------------------------------

-- Donde se apoya lo que se coloca: encima de la pieza que hay bajo el
-- mouse (si su cara mira hacia arriba) o en la capa.
local function baseAt(onPlane, hit)
	if hit and hit.Normal.Y > 0.7 then
		return Vector3.new(hit.Position.X, hit.Position.Y, hit.Position.Z)
	end
	return onPlane
end

--[[
	EL PARPADEO AL SUPERPONER (z-fighting).

	Dos caras EXACTAMENTE en el mismo plano hacen que la tarjeta grafica no
	sepa cual va delante, y a cada frame gana una: eso es el rayado que se
	ve al apoyar una pieza justo encima de otra o al encajarlas a ras.

	No hay forma de decirle a Roblox "esta va delante", asi que se hace lo
	que hacen los motores: separarlas un pelo. SEPARACION es lo bastante
	grande para que el dibujado las distinga y lo bastante pequena para que
	nadie la vea ni cambie donde se pisa (el juez usa cajas, no milimetros).
]]
local SEPARACION = 0.004

-- Cuantas piezas hay ya apoyadas en esta altura, para ir separandolas.
local function liftAt(y)
	local n = 0
	for _, obj in ipairs(S.scene:GetChildren()) do
		local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart")
		if part then
			local bottom = part.CFrame.Position.Y - part.Size.Y / 2
			if math.abs(bottom - y) < SEPARACION * 8 then
				n += 1
			end
		end
	end
	return n * SEPARACION
end

--[[
	`keepStep`: no abrir un paso de deshacer nuevo ni elegir lo colocado.
	Lo usa el pintar arrastrando (ver Input.step): toda la pasada tiene que
	caber en UN paso, asi que el paso se abre una vez al empezar a arrastrar
	y estas piezas se van sumando a el (History anota como nuevas las que
	aparecieron mientras el paso estaba abierto).
]]
-- La velocidad de salida del nivel (studs/s), de su tempo. Un trigger de
-- velocidad nace un 50 % más rápido: se nota y es fácil de ajustar.
local function speedOf(meta)
	return (meta.studsPerBeat or 12) * (meta.bpm or 120) / 60
end

local function placePiece(at, keepStep)
	local piece = S.piece
	if not piece then
		return
	end
	if not keepStep then
		-- Poner una SALIDA quita la de antes (solo hay una): la vieja entra
		-- en este paso para que Ctrl+Z la devuelva.
		local touched = {}
		if piece.key == "Start" then
			for _, other in ipairs(S.scene:GetChildren()) do
				if other:IsA("BasePart") and other:GetAttribute("Start") == true then
					table.insert(touched, other)
				end
			end
		end
		snapshot(touched)
	end
	local x, z = snap(at.X, S.step), snap(at.Z, S.step)
	-- Un pelo por encima de lo que ya hay a esta altura: ver SEPARACION.
	local y = at.Y + liftAt(at.Y)
	local yaw = CFrame.Angles(0, math.rad(S.yaw), 0)
	local placed

	if piece.shape then
		local size = piece.size
		local part = Catalog.newPart(piece.shape)
		part.Name = piece.label
		part.Anchored = true
		part.CanCollide = false
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		part.Size = size
		local tilt = piece.tilt and PathBuilder.DIAMOND_TILT or CFrame.new()
		-- Un primitivo girado (de pie, inclinado) se apoya por lo que de
		-- verdad ocupa en alto, no por su tamano sin girar.
		local half = Catalog.footprint(piece).Y / 2
		part.CFrame = CFrame.new(x, y + half + (piece.tilt and 0.4 or 0), z) * yaw * tilt * Catalog.pieceRot(piece)
		part.Color = S.color
		part.Material = Enum.Material[piece.material or S.material]
		if piece.floor then
			part:SetAttribute("Floor", true)
		end
		if piece.solid then
			part:SetAttribute("Solid", true)
		end
		if piece.key then
			-- Una clave nace en el segundo del cursor con los valores que el
			-- juego usa por defecto: cambiarla es ajustar a partir de ahi.
			part.Transparency = 0.35
			part.CanQuery = true
			local theme = S.theme or themed(Config.defaultTheme)
			--[[
				Solo las cosas que pasan EN UN SEGUNDO de la canción nacen con
				el del cursor (At). Lo que actúa al PISARLO (salida, meta,
				triggers de giro y velocidad, impulso) y lo que se recoge no
				tiene segundo: tiene sitio.
			]]
			local bySpot = {
				Diamond = true, Checkpoint = true, Crown = true, Jump = true,
				Start = true, Finish = true, TurnHere = true, SpeedHere = true,
			}
			if not bySpot[piece.key] then
				part:SetAttribute("At", math.floor(S.time * 100 + 0.5) / 100)
			end
			if piece.key == "Jump" then
				-- Al pisarlo la linea sale lanzada hacia arriba y cae como
				-- una piedra donde le toque (ver Run). Rise: cuanto sube.
				part:SetAttribute("Jump", true)
				part:SetAttribute("Rise", 14)
				part.Color = Color3.fromRGB(120, 220, 255)
			elseif piece.key == "Start" then
				-- La SALIDA. Solo hay una: poner otra mueve la de antes (la
				-- vieja se quita en el mismo paso de deshacer). Sale hacia
				-- su cara frontal; con R se gira (la flecha lo enseña).
				for _, other in ipairs(S.scene:GetDescendants()) do
					if other:IsA("BasePart") and other:GetAttribute("Start") == true then
						other:Destroy()
					end
				end
				part:SetAttribute("Start", true)
				part.Color = Color3.fromRGB(120, 230, 160)
			elseif piece.key == "Finish" then
				-- Una META: tocarla es ganar. Puede haber varias (un nivel
				-- con dos rutas puede acabar en dos sitios).
				part:SetAttribute("Finish", true)
				part.Color = Color3.fromRGB(255, 196, 92)
			elseif piece.key == "TurnHere" then
				-- Su caja es la zona de toque: si el jugador toca con la
				-- linea dentro, gira a este lado (1 derecha, -1 izquierda,
				-- respecto a hacia donde va). No gira solo (ver Run.sideFor).
				part:SetAttribute("TurnHere", piece.side or 1)
				part.Color = Color3.fromRGB(150, 205, 255)
			elseif piece.key == "TurnWhen" then
				-- Lo mismo por tiempo: tocar entre su segundo (At, el del
				-- cursor) y medio segundo despues gira a este lado.
				part:SetAttribute("TurnWhen", piece.side or 1)
				part:SetAttribute("Duration", 0.5)
				part.Color = Color3.fromRGB(150, 205, 255)
			elseif piece.key == "SpeedHere" then
				-- Al pisarlo, la linea pasa a ir a esta velocidad (studs/s).
				part:SetAttribute("SpeedHere", math.floor(speedOf(S.data.meta) * 1.5 + 0.5))
				part.Color = Color3.fromRGB(150, 205, 255)
			elseif piece.key == "SpeedWhen" then
				-- En su segundo (At, el del cursor) la linea pasa a ir a esta
				-- velocidad, este donde este.
				part:SetAttribute("SpeedWhen", math.floor(speedOf(S.data.meta) * 1.5 + 0.5))
				part.Color = Color3.fromRGB(150, 205, 255)
			elseif piece.key == "Diamond" then
				part:SetAttribute("Diamond", true)
				part.Color = theme.corner or Config.colors.corner
			elseif piece.key == "Crown" then
				part:SetAttribute("Crown", true)
				part.Color = PathBuilder.CROWN_COLOR
			elseif piece.key == "Checkpoint" then
				part:SetAttribute("Checkpoint", true)
				part.Color = PathBuilder.HEART_COLOR
			elseif piece.key == "Trigger" then
				-- Apunta al ultimo grupo usado; la animacion se elige en Editar.
				part.Color = theme.trail or Config.colors.trail
				part:SetAttribute("Target", S.group or 1)
			elseif piece.key == "CameraKey" then
				part:SetAttribute(piece.key, true)
				part:SetAttribute("Blend", 1.5)
				part.Color = theme.corner or Config.colors.corner
				local offset, lookAhead, fov = GameCamera.base(LevelData.toLevel(S.data, S.id))
				part:SetAttribute("Offset", offset)
				part:SetAttribute("LookAhead", lookAhead)
				part:SetAttribute("Fov", fov)
			elseif piece.key == "Emit" then
				-- Particulas: chispas durante dos segundos desde el cursor.
				part.Color = theme.trail or Config.colors.trail
				part:SetAttribute("Emit", "sparks")
				part:SetAttribute("Duration", 2)
			elseif piece.key == "Text" then
				part.Color = theme.corner or Config.colors.corner
				part:SetAttribute("Text", "Escribe aquí tu texto")
				part:SetAttribute("Duration", 3)
			elseif piece.key == "Sfx" then
				part.Color = theme.corner or Config.colors.corner
				part:SetAttribute("Sfx", "collect")
				part:SetAttribute("Volume", 0.8)
			else
				part:SetAttribute(piece.key, true)
				part:SetAttribute("Blend", 1.5)
				part.Color = theme.fog
				part:SetAttribute("Fog", theme.fog)
				part:SetAttribute("Ambient", theme.ambient)
			end
		end
		part.Parent = S.scene
		placed = part
	elseif piece.build then
		-- Un prop de varias partes: se construye en su sitio con el tema de
		-- su mundo (o el del nivel) y una semilla propia, y se gira entero.
		local model = Instance.new("Model")
		model.Name = piece.label
		local theme = (piece.world and themed(piece.world)) or S.theme or themed(Config.defaultTheme)
		local seed = math.floor(x * 7 + z * 13 + S.layer * 3) + #S.scene:GetChildren()
		piece.build(model, Vector3.new(x, y, z), Random.new(seed), theme)
		-- Los primitivos compuestos salen del color y material elegidos.
		if piece.paint then
			for _, d in ipairs(model:GetDescendants()) do
				if d:IsA("BasePart") then
					d.Color = S.color
					d.Material = Enum.Material[S.material] or Enum.Material.SmoothPlastic
				end
			end
		end
		model.WorldPivot = CFrame.new(x, y, z)
		model:PivotTo(CFrame.new(x, y, z) * yaw)
		model.Parent = S.scene
		placed = model
	elseif piece.copy then
		-- Una copia del cuentagotas (Input.copyPiece): la plantilla con su
		-- base apoyada en la capa y el giro de Q/E encima del suyo.
		local clone = piece.copy:Clone()
		local target = CFrame.new(x, y, z) * yaw * (piece.rel or CFrame.new())
		if clone:IsA("BasePart") then
			clone.CFrame = target
		else
			clone:PivotTo(target)
		end
		clone.Parent = S.scene
		for _, d in ipairs(clone:IsA("BasePart") and { clone } or clone:GetDescendants()) do
			if d:IsA("BasePart") and S.markJudged then
				S.markJudged(d)
			end
		end
		placed = clone
	elseif piece.prefab then
		-- Por referencia (ver LevelData.clonePrefab): el pivote esta en la
		-- base, asi que apoyarlo es ponerlo en la altura elegida.
		local clone = LevelData.clonePrefab(piece.prefab.Name)
		if clone then
			clone:PivotTo(CFrame.new(x, y, z) * yaw)
			clone.Parent = S.scene
			placed = clone
		end
	end
	if placed and not keepStep then
		selectObject(placed, false)
	end
end

local function deleteSelection()
	local list = selectedList()
	if #list == 0 then
		return
	end
	snapshot()
	for _, obj in ipairs(list) do
		obj:Destroy()
	end
	S.selected = {}
	refreshHighlights()
end

local function moveSelection(delta)
	local list = selectedList()
	if #list == 0 then
		return
	end
	snapshot()
	for _, obj in ipairs(list) do
		setPivot(obj, pivotOf(obj) + delta)
	end
end

local function rotateSelection(axis, degrees)
	local list = selectedList()
	if #list == 0 then
		return
	end
	snapshot()
	local rotation = axis == "y" and CFrame.Angles(0, math.rad(degrees), 0) or CFrame.Angles(math.rad(degrees), 0, 0)
	for _, obj in ipairs(list) do
		local pivot = pivotOf(obj)
		setPivot(obj, CFrame.new(pivot.Position) * rotation * (pivot - pivot.Position))
	end
end

local function scaleSelection(axis, delta)
	local list = selectedList()
	if #list == 0 then
		return
	end
	snapshot()
	for _, obj in ipairs(list) do
		if obj:IsA("BasePart") then
			local s = obj.Size
			local nx = axis == "x" and math.max(s.X + delta, 0.2) or s.X
			local ny = axis == "y" and math.max(s.Y + delta, 0.2) or s.Y
			local nz = axis == "z" and math.max(s.Z + delta, 0.2) or s.Z
			-- Crece hacia arriba en Y (la base se queda en su sitio).
			local lift = axis == "y" and (ny - s.Y) / 2 or 0
			obj.Size = Vector3.new(nx, ny, nz)
			obj.CFrame = obj.CFrame * CFrame.new(0, lift, 0)
		end
	end
end

--[[
	VALORES EXACTOS. Los botones de arriba mueven "un paso" y van bien para
	tantear, pero para que dos piezas queden al milimetro hace falta
	escribir el numero. Estas tres ponen el valor pedido en un eje:

	  pos   la pieza se planta en esa coordenada
	  size  ese lado mide eso (la base no se mueve: crece hacia arriba)
	  rot   ese es su angulo, no un giro relativo

	Con varias piezas elegidas se aplica a todas (util para alinearlas en
	un eje de una vez).
]]
local AXES = { x = 1, y = 2, z = 3 }

local function setExactPosition(axis, value)
	local list = selectedList()
	if #list == 0 or not AXES[axis] then
		return false
	end
	snapshot()
	for _, obj in ipairs(list) do
		local pivot = pivotOf(obj)
		local p = pivot.Position
		local nuevo = Vector3.new(
			axis == "x" and value or p.X,
			axis == "y" and value or p.Y,
			axis == "z" and value or p.Z
		)
		setPivot(obj, CFrame.new(nuevo) * (pivot - p))
	end
	return true
end

local function setExactSize(axis, value)
	local list = selectedList()
	if #list == 0 or not AXES[axis] then
		return false
	end
	value = math.max(value, 0.2)
	snapshot()
	for _, obj in ipairs(list) do
		if obj:IsA("BasePart") then
			local s = obj.Size
			local nuevo = Vector3.new(
				axis == "x" and value or s.X,
				axis == "y" and value or s.Y,
				axis == "z" and value or s.Z
			)
			-- Al cambiar el alto, la base se queda donde estaba.
			local lift = axis == "y" and (nuevo.Y - s.Y) / 2 or 0
			obj.Size = nuevo
			obj.CFrame = obj.CFrame * CFrame.new(0, lift, 0)
		end
	end
	return true
end

local function setExactRotation(axis, degrees)
	local list = selectedList()
	if #list == 0 or not AXES[axis] then
		return false
	end
	snapshot()
	for _, obj in ipairs(list) do
		local pivot = pivotOf(obj)
		local x, y, z = pivot:ToEulerAnglesYXZ()
		local nuevo = CFrame.fromEulerAnglesYXZ(
			axis == "x" and math.rad(degrees) or x,
			axis == "y" and math.rad(degrees) or y,
			axis == "z" and math.rad(degrees) or z
		)
		setPivot(obj, CFrame.new(pivot.Position) * nuevo)
	end
	return true
end

local function paintSelection(color, material)
	local list = selectedList()
	if #list == 0 then
		return
	end
	snapshot()
	for _, obj in ipairs(list) do
		-- Pintar a mano saca la pieza de su canal de color: si no, al
		-- reconstruir el nivel volveria al color del canal.
		if color then
			obj:SetAttribute("Channel", nil)
		end
		for _, part in ipairs(partsOf(obj)) do
			if color then
				part.Color = color
				part:SetAttribute("Channel", nil)
			end
			if material then
				part.Material = Enum.Material[material]
			end
		end
	end
end

----------------------------------------------------------------------
-- Animar: los atributos de Stage sobre los objetos elegidos. Van en el
-- objeto entero (la parte suelta o el Model), que es lo que Stage anima.
----------------------------------------------------------------------

local function setAnimation(animId)
	local list = selectedList()
	if #list == 0 then
		return
	end
	snapshot()
	for _, obj in ipairs(list) do
		if animId then
			obj:SetAttribute("Anim", animId)
			-- Sin instante propio, ocurre donde esta el cursor: pones el
			-- cursor en el momento y eliges la animacion.
			if obj:GetAttribute("At") == nil then
				obj:SetAttribute("At", math.floor(S.time * 100 + 0.5) / 100)
			end
			-- Las transformaciones nacen con un valor que se ve (luego se ajusta).
			if animId == "move" and obj:GetAttribute("Move") == nil then
				obj:SetAttribute("Move", Vector3.new(0, 4, 0))
			elseif animId == "turn" and obj:GetAttribute("Turn") == nil then
				obj:SetAttribute("Turn", Vector3.new(0, 90, 0))
			elseif animId == "scale" and obj:GetAttribute("Scale") == nil then
				obj:SetAttribute("Scale", 1.5)
			elseif animId == "fade" and obj:GetAttribute("Fade") == nil then
				obj:SetAttribute("Fade", 1)
			elseif animId == "tint" and obj:GetAttribute("Tint") == nil then
				obj:SetAttribute("Tint", S.color)
			end
		else
			for _, name in ipairs(ANIM_ATTRS) do
				obj:SetAttribute(name, nil)
			end
		end
	end
	if S.onSelectionChanged then
		S.onSelectionChanged()
	end
end

local function setAnimAttr(name, value)
	local list = selectedList()
	if #list == 0 then
		return
	end
	snapshot()
	for _, obj in ipairs(list) do
		obj:SetAttribute(name, value)
	end
	if S.onSelectionChanged then
		S.onSelectionChanged()
	end
end

--[[
	Copiar y pegar ESTADO, como en Geometry Dash: todo lo que dice como se
	comporta una pieza (sus atributos: animaciones, grupos, canal, solido o
	suelo, lo que hace un marcador) y su color y material, sin moverla ni
	cambiarle la forma. Para dar a diez piezas la misma animacion de golpe.
	No se copia su identidad (EditorId) ni que prefab es.
]]
local STATE_SKIP = { [Common.EDITOR_ID] = true, Prefab = true }

local function copyState()
	local first = selectedList()[1]
	if not first then
		return false
	end
	local attrs = {}
	for key, value in pairs(first:GetAttributes()) do
		if not STATE_SKIP[key] then
			attrs[key] = value
		end
	end
	local part = first:IsA("BasePart") and first or first:FindFirstChildWhichIsA("BasePart", true)
	S.stateClipboard = { attrs = attrs, color = part and part.Color, material = part and part.Material }
	return true
end

local function pasteState()
	local state = S.stateClipboard
	local list = selectedList()
	if not state or #list == 0 then
		return false
	end
	snapshot()
	for _, obj in ipairs(list) do
		for key in pairs(obj:GetAttributes()) do
			if not STATE_SKIP[key] then
				obj:SetAttribute(key, nil)
			end
		end
		for key, value in pairs(state.attrs) do
			obj:SetAttribute(key, value)
		end
		if state.color then
			for _, part in ipairs(partsOf(obj)) do
				part.Color = state.color
				part.Material = state.material
			end
		end
	end
	if S.reapplyLayers then
		S.reapplyLayers()
	end
	if S.onSelectionChanged then
		S.onSelectionChanged()
	end
	return true
end

local function copySelection()
	local list = selectedList()
	if #list == 0 then
		return
	end
	neutral()
	local holder = Instance.new("Model")
	for _, obj in ipairs(list) do
		obj:Clone().Parent = holder
	end
	S.clipboard = LevelData.objectsFromModel(holder)
	holder:Destroy()
end

local function paste()
	if not S.clipboard or #S.clipboard == 0 then
		return
	end
	snapshot()
	local built = LevelData.buildModel({ objects = S.clipboard }, "Paste")
	S.selected = {}
	for _, obj in ipairs(built:GetChildren()) do
		setPivot(obj, pivotOf(obj) + Vector3.new(S.step, 0, S.step))
		obj.Parent = S.scene
		S.selected[obj] = true
	end
	built:Destroy()
	refreshHighlights()
end

----------------------------------------------------------------------
-- Guardar y probar
----------------------------------------------------------------------

local function collectData()
	local data = deepCopy(S.data)
	data.objects = serialize()
	data.meta.updated = os.time()
	return data
end

local function save(status)
	local data = collectData()
	--[[
		NO GUARDAR SI SE VAN A PERDER PARTES.

		`LevelData.sanitize` corta en MAX_PARTES y las que sobran las tira
		SIN DECIR NADA: guardabas, parecia que todo iba bien, y el nivel
		volvia con trozos menos. Eso no es un tope, es perder trabajo. Aqui
		se para antes, se dice cuanto sobra, y nada se toca: el nivel sigue
		entero en pantalla para que puedas borrar lo que quieras.
	]]
	local parts, objects = Review.count(data)
	if parts > LevelData.MAX_PARTS or objects > LevelData.MAX_OBJECTS then
		if status then
			status(string.format(
				"NO se ha guardado: %d partes y %d objetos, y el tope es %d y %d. Se perderían las que sobran. Mira «Revisar».",
				parts, objects, LevelData.MAX_PARTS, LevelData.MAX_OBJECTS), "danger")
		end
		return false
	end
	local ok, result = pcall(function()
		return S.ctx.remotes.save:InvokeServer(S.id, data)
	end)
	if ok and typeof(result) == "table" and result.ok then
		S.id = result.id
		S.data = data
		S.dirty = false
		S.savedAt = os.time()
		if status then
			status("Guardado.", "success")
		end
		return true
	end
	if status then
		status((ok and typeof(result) == "table" and result.error) or "No se pudo guardar.", "danger")
	end
	return false
end

Actions.baseAt = baseAt
Actions.placePiece = placePiece
Actions.deleteSelection = deleteSelection
Actions.moveSelection = moveSelection
Actions.rotateSelection = rotateSelection
Actions.scaleSelection = scaleSelection
Actions.setExactPosition = setExactPosition
Actions.setExactSize = setExactSize
Actions.setExactRotation = setExactRotation
Actions.paintSelection = paintSelection
Actions.setAnimation = setAnimation
Actions.setAnimAttr = setAnimAttr
Actions.copySelection = copySelection
Actions.copyState = copyState
Actions.pasteState = pasteState
Actions.paste = paste
Actions.collectData = collectData
Actions.save = save

return Actions
