--[[
	Gizmo
	Mover, girar y cambiar el tamano con el raton (Fase 2), con las
	flechas y los aros de Roblox (Handles y ArcHandles).

	  move    flechas en los ejes del mundo sobre la caja de la seleccion;
	          avanza a pasos de rejilla
	  rotate  aros alrededor del centro de la seleccion; de 15 en 15 grados
	  resize  flechas en las caras de UNA parte (en sus ejes): la cara
	          contraria se queda quieta; a pasos de rejilla

	Un arrastre entero es un solo paso de historial (snapshot al pulsar).
	Mientras dura, el escenario se queda en su pose base (S.holdPose, ver
	Timeline.poseScene): si la linea de tiempo lo animara a la vez,
	pisaria lo que se arrastra. Y mientras el raton esta sobre una flecha
	(S.gizmoHover) el clic es del gizmo, no del mundo (ver Input).

	Parte del editor (ver Editor/init.luau).
]]

local Common = require(script.Parent:WaitForChild("Common"))
local Selection = require(script.Parent:WaitForChild("Selection"))
local History = require(script.Parent:WaitForChild("History"))
local Arrange = require(script.Parent:WaitForChild("Arrange"))
local snap = Common.snap
local pivotOf = Selection.pivotOf
local selectedList = Selection.selectedList
local setPivot = Selection.setPivot
local snapshot = History.snapshot
local boundsOfAll = Arrange.boundsOfAll

local Gizmo = {}

-- El estado del editor abierto (nil si esta cerrado); lo pone init.
local S = nil
function Gizmo.bind(state)
	S = state
end

Gizmo.ROTATE_STEP = 15
local COLOR = Color3.fromRGB(110, 232, 255)
-- Cada cuantos frames se recoloca el gizmo cuando no se arrastra.
local REFRESH_FRAMES = 6

----------------------------------------------------------------------
-- La caja que sostiene las flechas
----------------------------------------------------------------------

-- Una parte invisible del tamano de la seleccion: las flechas de mover y
-- los aros de girar se apoyan en ella (Handles necesita una parte, y la
-- seleccion puede ser varias, o Models).
local function proxy()
	if S.gizmoProxy and S.gizmoProxy.Parent then
		return S.gizmoProxy
	end
	local p = Instance.new("Part")
	p.Name = "GizmoProxy"
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Transparency = 1
	p.Parent = S.grid
	S.gizmoProxy = p
	return p
end

local function fitProxy(list)
	local lo, hi = boundsOfAll(list)
	local size = hi - lo
	local p = proxy()
	p.Size = Vector3.new(math.max(size.X, 0.5), math.max(size.Y, 0.5), math.max(size.Z, 0.5))
	p.CFrame = CFrame.new((lo + hi) / 2)
end

----------------------------------------------------------------------
-- Arrastrar
----------------------------------------------------------------------

local function begin()
	local list = selectedList()
	if #list == 0 or S.gizmoDrag then
		return
	end
	-- Con el dedo no hay "pasar por encima": Input mira cuando se agarro
	-- una flecha para no tomar ese mismo toque como un toque en el mundo.
	S.gizmoPressedAt = os.clock()
	-- La foto (y la pose base) antes de tocar nada.
	snapshot(list)
	S.holdPose = true
	fitProxy(list)
	local starts = {}
	for i, obj in ipairs(list) do
		starts[i] = {
			obj = obj,
			pivot = pivotOf(obj),
			size = obj:IsA("BasePart") and obj.Size or nil,
			cframe = obj:IsA("BasePart") and obj.CFrame or nil,
		}
	end
	S.gizmoDrag = { starts = starts, proxy = proxy().CFrame }
end

local function finish()
	if not S or not S.gizmoDrag then
		return
	end
	S.gizmoDrag = nil
	-- El paso de historial queda abierto: se cierra solo con la siguiente
	-- accion o al deshacer. El frame siguiente el escenario se registra en
	-- su pose nueva.
	S.holdPose = false
	if S.onSelectionChanged then
		S.onSelectionChanged()
	end
end

-- distance: studs desde que se pulso, a lo largo de la cara.
local function dragMove(face, distance)
	local drag = S.gizmoDrag
	if not drag then
		return
	end
	local delta = Vector3.fromNormalId(face) * snap(distance, S.step)
	for _, s in ipairs(drag.starts) do
		if s.obj.Parent then
			setPivot(s.obj, s.pivot + delta)
		end
	end
	proxy().CFrame = drag.proxy + delta
end

-- angle: radianes desde que se pulso, alrededor del eje.
local function dragRotate(axis, angle)
	local drag = S.gizmoDrag
	if not drag then
		return
	end
	local degrees = snap(math.deg(angle), Gizmo.ROTATE_STEP)
	local rotation = CFrame.fromAxisAngle(Vector3.fromAxis(axis), math.rad(degrees))
	local center = drag.proxy.Position
	for _, s in ipairs(drag.starts) do
		if s.obj.Parent then
			local p = s.pivot
			local position = center + rotation:VectorToWorldSpace(p.Position - center)
			setPivot(s.obj, CFrame.new(position) * rotation * (p - p.Position))
		end
	end
end

-- Una sola parte: crece o encoge por la cara que se arrastra y la
-- contraria no se mueve.
local function dragResize(face, distance)
	local drag = S.gizmoDrag
	local s = drag and drag.starts[1]
	if not s or not s.size or not s.obj.Parent then
		return
	end
	local n = Vector3.fromNormalId(face)
	local along = Vector3.new(math.abs(n.X), math.abs(n.Y), math.abs(n.Z))
	local current = along.X * s.size.X + along.Y * s.size.Y + along.Z * s.size.Z
	local d = math.max(snap(distance, S.step), 0.2 - current)
	s.obj.Size = s.size + along * d
	s.obj.CFrame = s.cframe * CFrame.new(n * (d / 2))
end

----------------------------------------------------------------------
-- Las flechas
----------------------------------------------------------------------

local function destroyHandles()
	for _, h in ipairs(S.gizmoHandles or {}) do
		h:Destroy()
	end
	S.gizmoHandles = {}
	S.gizmoHover = false
end

local function build(mode)
	destroyHandles()
	S.gizmoBuilt = mode
	if not mode then
		return
	end
	local h
	if mode == "rotate" then
		h = Instance.new("ArcHandles")
		h.MouseDrag:Connect(function(axis, angle)
			dragRotate(axis, angle)
		end)
	else
		h = Instance.new("Handles")
		h.Style = mode == "resize" and Enum.HandlesStyle.Resize or Enum.HandlesStyle.Movement
		h.MouseDrag:Connect(function(face, distance)
			if mode == "resize" then
				dragResize(face, distance)
			else
				dragMove(face, distance)
			end
		end)
	end
	if mode ~= "rotate" then
		h.Color3 = COLOR
	end
	h.Adornee = proxy()
	h.MouseEnter:Connect(function()
		S.gizmoHover = true
	end)
	h.MouseLeave:Connect(function()
		S.gizmoHover = false
	end)
	h.MouseButton1Down:Connect(begin)
	h.MouseButton1Up:Connect(finish)
	h.Parent = S.gui
	table.insert(S.gizmoHandles, h)
end

-- Que gizmo toca ahora: solo en Editar, con algo elegido y con la camara
-- libre; el de tamano, solo con una parte suelta.
local function wanted()
	if S.mode ~= "edit" or S.gameCam or not S.gizmo then
		return nil, nil
	end
	local list = selectedList()
	if #list == 0 then
		return nil, nil
	end
	if S.gizmo == "resize" and not (#list == 1 and list[1]:IsA("BasePart")) then
		return nil, nil
	end
	return S.gizmo, list
end

-- Cada frame (desde Input.step): pone, quita o recoloca el gizmo.
local function update()
	local mode, list = wanted()
	if mode ~= S.gizmoBuilt then
		build(mode)
		S.gizmoFrame = 0
	end
	if not mode or S.gizmoDrag then
		return
	end
	S.gizmoFrame = (S.gizmoFrame or 0) + 1
	if S.gizmoFrame % REFRESH_FRAMES ~= 1 then
		return
	end
	if mode == "resize" then
		S.gizmoHandles[1].Adornee = list[1]
	else
		S.gizmoHandles[1].Adornee = proxy()
		fitProxy(list)
	end
end

-- Cambia el gizmo (nil = ninguno).
local function setMode(mode)
	S.gizmo = mode
	S.gizmoFrame = 0
end

Gizmo.update = update
Gizmo.setMode = setMode
Gizmo.finish = finish
-- Para las pruebas: lo que hace un arrastre, sin flechas de verdad.
Gizmo.begin = begin
Gizmo.dragMove = dragMove
Gizmo.dragRotate = dragRotate
Gizmo.dragResize = dragResize

return Gizmo
