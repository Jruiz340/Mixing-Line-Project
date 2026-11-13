--[[
	Input
	Lo que corre por evento: el frame (camara, reloj, pieza fantasma,
	barrido), el teclado, el raton y la pantalla tactil.

	Todo punto de pantalla va en las coordenadas de GetMouseLocation (con
	la franja de arriba de Roblox incluida); los de un dedo se convierten
	(viewportOf). Asi el raton y el dedo llegan a lo mismo: clickAt.

	Parte del editor (ver Editor/init.luau).
]]

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local Common = require(script.Parent:WaitForChild("Common"))
local Workshop = require(script.Parent:WaitForChild("Workshop"))
local Scene = require(script.Parent:WaitForChild("Scene"))
local Timeline = require(script.Parent:WaitForChild("Timeline"))
local FreeCamera = require(script.Parent:WaitForChild("FreeCamera"))
local Selection = require(script.Parent:WaitForChild("Selection"))
local History = require(script.Parent:WaitForChild("History"))
local Actions = require(script.Parent:WaitForChild("Actions"))
local Arrange = require(script.Parent:WaitForChild("Arrange"))
local Playtest = require(script.Parent:WaitForChild("Playtest"))
local Gizmo = require(script.Parent:WaitForChild("Gizmo"))
local Touch = require(script.Parent:WaitForChild("Touch"))
local Rhythm = require(script.Parent:WaitForChild("Rhythm"))
local Walk = require(script.Parent:WaitForChild("Walk"))
local Catalog = require(script.Parent:WaitForChild("Catalog"))
local QuickBar = require(script.Parent:WaitForChild("QuickBar"))
local Stage = require(game:GetService("ReplicatedStorage"):WaitForChild("DancingLine"):WaitForChild("Stage"))
local MAX_ZOOM = Common.MAX_ZOOM
local snap = Common.snap
local updateGrid = Scene.updateGrid
local gameCameraCFrame = Timeline.gameCameraCFrame
local jumpMark = Timeline.jumpMark
local poseScene = Timeline.poseScene
local setPlaying = Timeline.setPlaying
local tickClock = Timeline.tickClock
local cameraCFrame = FreeCamera.cameraCFrame
local frameLevel = FreeCamera.frameLevel
local pick = FreeCamera.pick
local clearSelection = Selection.clearSelection
local objectOf = Selection.objectOf
local pivotOf = Selection.pivotOf
local refreshHighlights = Selection.refreshHighlights
local selectObject = Selection.selectObject
local selectedList = Selection.selectedList
local redo = History.redo
local snapshot = History.snapshot
local undo = History.undo
local baseAt = Actions.baseAt
local copySelection = Actions.copySelection
local deleteSelection = Actions.deleteSelection
local moveSelection = Actions.moveSelection
local paste = Actions.paste
local placePiece = Actions.placePiece
local rotateSelection = Actions.rotateSelection
local save = Actions.save

local Input = {}

-- Cuantas piezas como mucho por pasada al pintar arrastrando: muchas si es
-- una sola parte (losas, bloques), pocas si es un diseno del catalogo, que
-- puede traer doscientas partes cada uno.
local PAINT_MAX_SIMPLE = 120
local PAINT_MAX_PROP = 20
-- Hasta que el raton no se mueve esto (en pixeles), un clic es un clic y no
-- un arrastre. Nadie hace clic sin moverse un poco.
local DRAG_ARM = 10

-- El estado del editor abierto (nil si esta cerrado); lo pone init.
local S = nil
function Input.bind(state)
	S = state
end

----------------------------------------------------------------------
-- Fantasma y actualizacion por frame
----------------------------------------------------------------------

--[[
	EL FANTASMA (mejorado el 10/10/2026): con una pieza elegida, al pasar
	el raton se ve la pieza que pondrias, donde la pondrias: con su forma,
	su giro, el color y el material elegidos, medio transparente y con un
	contorno claro para que se lea sobre cualquier fondo. Antes las piezas
	de varias partes (decorado, piramides, tubos, arcos, copias) eran solo
	una caja: ahora son la pieza de verdad.
]]
local GHOST_ALPHA = 0.45

local function ghostOutline(adornee)
	if not S.ghostOutline then
		local box = Instance.new("SelectionBox")
		box.Name = "GhostOutline"
		box.LineThickness = 0.06
		box.SurfaceTransparency = 1
		box.Color3 = Color3.fromRGB(110, 240, 225)
		box.Parent = S.grid
		S.ghostOutline = box
	end
	S.ghostOutline.Adornee = adornee
	S.ghostOutline.Visible = adornee ~= nil
end

-- La pieza de varias partes (o la copia del cuentagotas), transparente.
local function ghostModelOf(piece)
	local model = Instance.new("Model")
	model.Name = "GhostModel"
	if piece.copy then
		local c = piece.copy:Clone()
		c.Parent = model
		model.WorldPivot = c:GetPivot()
	elseif piece.build then
		pcall(piece.build, model, Vector3.zero, Random.new(7), S.theme or {})
		model.WorldPivot = CFrame.new()
	elseif piece.prefab then
		local c = piece.prefab:Clone()
		c.Parent = model
		model.WorldPivot = c:GetPivot()
	end
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			d.CastShadow = false
			d.Transparency = math.max(d.Transparency, GHOST_ALPHA)
			if piece.paint then
				d.Color = S.color
				d.Material = Enum.Material[S.material] or d.Material
			end
		elseif d:IsA("ParticleEmitter") or d:IsA("Light") or d:IsA("LayerCollector") or d:IsA("Beam") or d:IsA("Trail") then
			d.Enabled = false
		elseif d:IsA("BaseScript") or d:IsA("ProximityPrompt") or d:IsA("Sound") then
			d:Destroy()
		end
	end
	return model
end

local function hideGhost()
	if S.ghost then S.ghost.Transparency = 1 end
	if S.ghostModel and S.ghostModel.Parent then S.ghostModel.Parent = nil end
	if S.ghostOutline then S.ghostOutline.Visible = false end
end

local function ensureGhost()
	local piece = S.piece
	if not piece then
		hideGhost()
		return
	end
	if piece.shape then
		if S.ghostModel and S.ghostModel.Parent then S.ghostModel.Parent = nil end
		local shape = piece.shape
		if not S.ghost or S.ghostShape ~= shape then
			if S.ghost then S.ghost:Destroy() end
			local g = Catalog.newPart(shape)
			g.Anchored = true
			g.CanCollide = false
			g.CanQuery = false
			g.CastShadow = false
			g.Transparency = GHOST_ALPHA
			g.Parent = S.grid
			S.ghost = g
			-- shape, no piece.shape: con nil la comparacion de arriba fallaba
			-- en cada frame (se destruia y creaba un fantasma 60 veces por
			-- segundo).
			S.ghostShape = shape
		end
		S.ghost.Size = piece.size
		S.ghost.Color = S.color
		S.ghost.Material = (piece.material and Enum.Material[piece.material]) or Enum.Material[S.material] or Enum.Material.SmoothPlastic
		ghostOutline(S.ghost)
	else
		if S.ghost then S.ghost.Transparency = 1 end
		local tint = piece.paint and (tostring(S.color) .. S.material) or ""
		if not S.ghostModel or S.ghostFor ~= piece or S.ghostTint ~= tint then
			if S.ghostModel then S.ghostModel:Destroy() end
			S.ghostModel = ghostModelOf(piece)
			S.ghostFor = piece
			S.ghostTint = tint
		end
		if S.ghostModel.Parent ~= S.grid then
			S.ghostModel.Parent = S.grid
		end
		ghostOutline(S.ghostModel)
	end
end

--[[
	Una pieza "copia" para el cuentagotas: la plantilla (un clon del
	objeto) y donde va su pivote respecto a su base (el centro de abajo).
	Se coloca apoyando esa base en la capa, con el giro de Q/E encima del
	que ya traia (ver Actions.placePiece).
]]
function Input.copyPiece(obj)
	if not obj then
		return nil
	end
	local parts = Selection.partsOf(obj)
	if #parts == 0 then
		return nil
	end
	for _, part in ipairs(parts) do
		if Stage.isMarker(part) then
			return nil
		end
	end
	local pivot = Selection.pivotOf(obj)
	local lo = Vector3.new(math.huge, math.huge, math.huge)
	local hi = -lo
	for _, part in ipairs(parts) do
		local cf, s = part.CFrame, part.Size / 2
		local ext = Vector3.new(
			math.abs(cf.XVector.X) * s.X + math.abs(cf.YVector.X) * s.Y + math.abs(cf.ZVector.X) * s.Z,
			math.abs(cf.XVector.Y) * s.X + math.abs(cf.YVector.Y) * s.Y + math.abs(cf.ZVector.Y) * s.Z,
			math.abs(cf.XVector.Z) * s.X + math.abs(cf.YVector.Z) * s.Y + math.abs(cf.ZVector.Z) * s.Z
		)
		lo = lo:Min(cf.Position - ext)
		hi = hi:Max(cf.Position + ext)
	end
	local baseAtBottom = CFrame.new(pivot.Position.X, lo.Y, pivot.Position.Z)
	local template = obj:Clone()
	-- Fuera lo que el editor cuelga dentro de las piezas (marcas de
	-- "mata/se pisa", etiquetas): apuntan a la original.
	for _, d in ipairs(template:GetDescendants()) do
		if d.Name == "JudgeMark" or d.Name == "EditorLabel" or d.Name == "EditorArrow" then
			d:Destroy()
		end
	end
	return {
		id = "copy",
		label = "Copia: " .. obj.Name,
		copy = template,
		rel = baseAtBottom:Inverse() * pivot,
		size = hi - lo,
	}
end

local function step(frameDt)
	if not S then return end
	-- Probando dentro del editor: el frame es de la prueba.
	if Playtest.isRunning() then
		-- Tu personaje se esconde y espera quieto mientras corre la prueba.
		Walk.hold(true)
		Playtest.step(frameDt)
		return
	end
	Walk.hold(false)
	-- Camara: teclado para desplazar. Con el tiempo REAL del frame: a 30 o
	-- a 144 fps la camara va igual de rapido y se suaviza igual.
	local dt = math.clamp(typeof(frameDt) == "number" and frameDt or 1 / 60, 1 / 240, 1 / 15)
	local smooth = 1 - 0.65 ^ (dt * 60)
	local c = S.cam
	local forward = Vector3.new(math.sin(c.yaw), 0, math.cos(c.yaw))
	local right = Vector3.new(forward.Z, 0, -forward.X)
	local speed = c.distance * 0.9 * dt
	-- Con Ctrl apretado las letras son atajos (Ctrl+S, Ctrl+D...), no camara.
	local ctrlHeld = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
	-- Con tu personaje (caminar o volar) la camara es la suya: WASD lo
	-- mueve a el, no a la camara (ver Walk).
	local body = Walk.step(dt)
	if not body and not S.typing and not ctrlHeld then
		-- Shift acelera; I/O suben y bajan la camara (el punto que mira).
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift) then
			speed *= 3
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then c.target -= forward * speed end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then c.target += forward * speed end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then c.target -= right * speed end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then c.target += right * speed end
		if UserInputService:IsKeyDown(Enum.KeyCode.I) then c.target += Vector3.new(0, speed, 0) end
		if UserInputService:IsKeyDown(Enum.KeyCode.O) then c.target -= Vector3.new(0, speed, 0) end
	end
	-- La linea de tiempo: el reloj avanza si suena, y el escenario y el
	-- marcador se colocan en ese instante.
	tickClock()
	poseScene()

	if S.gameCam then
		-- Ver lo que vera el jugador en este segundo.
		local goal, fov = gameCameraCFrame()
		camera.FieldOfView = fov
		camera.CFrame = camera.CFrame:Lerp(goal, smooth)
	elseif not body then
		-- Seguir la linea: mientras suena, la camara va con la cabeza.
		if S.follow and S.playing then
			c.target = c.target:Lerp(Timeline.headAt(S.time), math.min(1, smooth * 1.5))
		end
		camera.CFrame = camera.CFrame:Lerp(cameraCFrame(), smooth)
	end

	-- El taller sigue a la camara: el lienzo se rellena por delante y el
	-- clima cae donde estas mirando (ver Workshop).
	Workshop.update(c.target)
	-- La barra junto a lo elegido (↻ ▼ ▲ altura... ✕ ✓) lo sigue en pantalla.
	QuickBar.update()

	local onPlane, hit = pick()
	local overUI = S.overUI
	updateGrid(onPlane)
	local base = baseAt(onPlane, hit)
	-- Con el dedo no hay "pasar por encima": el fantasma solo estorbaria.
	local showGhost = S.mode == "build" and base and not overUI and S.piece and not S.lastTouch
		and not S.quickDelete
	if showGhost then
		ensureGhost()
		-- Con su giro propio (cilindro de pie, viga inclinada...), apoyado
		-- por lo que ocupa de verdad en alto. Las de varias partes son una
		-- caja de su tamano.
		local x, z = snap(base.X, S.step), snap(base.Z, S.step)
		local yawCF = CFrame.Angles(0, math.rad(S.yaw), 0)
		if S.piece.shape then
			local fp = Catalog.footprint(S.piece)
			S.ghost.CFrame = CFrame.new(x, base.Y + fp.Y / 2, z) * yawCF * Catalog.pieceRot(S.piece)
			S.ghost.Transparency = GHOST_ALPHA
		elseif S.ghostModel then
			-- Igual que la colocara Actions.placePiece: apoyada en la base.
			S.ghostModel:PivotTo(CFrame.new(x, base.Y, z) * yawCF * (S.piece.rel or CFrame.new()))
		end
	else
		hideGhost()
	end
	-- La huella de lo que vas a colocar y el palo que dice a que altura
	-- (ver Scene.updateCursor).
	Scene.updateCursor(showGhost and base or nil, showGhost and Catalog.footprint(S.piece) or nil, S.yaw)

	--[[
		PINTAR PIEZAS ARRASTRANDO. Mantener pulsado y mover coloca una pieza
		en cada celda nueva por la que pasas, como se tiran los caminos en
		Theme Park Tycoon 2. Un suelo de veinte losas eran veinte clics; esto
		es uno. Todas caen en el MISMO paso de deshacer: Ctrl+Z quita la
		pasada entera, que es como uno lo piensa.
	]]
	if S.painting and S.mode == "build" and S.piece and base and not overUI then
		--[[
			DOS FRENOS, porque sin ellos un clic normal soltaba un monton de
			piezas:

			1. Hasta que el raton no se ha movido DRAG_ARM pixeles, esto no
			   es un arrastre, es un clic con pulso humano. Un clic coloca
			   UNA pieza y punto.
			2. Y cuando ya es un arrastre, la siguiente pieza no entra hasta
			   haberse alejado lo que MIDE la pieza. Antes bastaba con
			   cambiar de celda de rejilla, y con la rejilla fina (0,1) mover
			   el raton un pixel ya era otra celda: salian cien piezas
			   encimadas. Lo que se quiere al arrastrar es una fila de piezas
			   pegadas una detras de otra, no un monton en el mismo sitio.
		]]
		if not S.paintArmed then
			local from = S.paintFrom
			local now = UserInputService:GetMouseLocation()
			S.paintArmed = from ~= nil and (now - from).Magnitude >= DRAG_ARM
		end
	end
	if S.painting and S.paintArmed and S.mode == "build" and S.piece and base and not overUI then
		local cx, cz = snap(base.X, S.step), snap(base.Z, S.step)
		local size = Catalog.footprint(S.piece)
		local hueco = math.max(S.step, math.min(size.X, size.Z) * 0.85)
		local last = S.paintedAt
		if not last or (Vector3.new(cx, base.Y, cz) - last).Magnitude >= hueco then
			--[[
				Un tope por pasada. Arrastrando se pintan piezas tan rapido
				como se mueve el raton, y una pieza de catalogo puede traer
				200 partes: sin tope, un barrido distraido se come el nivel
				(LevelData.MAX_PARTS) y se lleva los fps por delante. Las
				piezas de una sola parte aguantan muchas mas.
			]]
			local tope = S.piece.shape and PAINT_MAX_SIMPLE or PAINT_MAX_PROP
			if (S.paintedCount or 0) + 1 >= tope then
				S.painting = false
				S.status(string.format("Tope de %d piezas por pasada: suelta y vuelve a arrastrar.", tope), "inkSoft")
			else
				S.paintedAt = Vector3.new(cx, base.Y, cz)
				placePiece(base, true)
				S.paintedCount = (S.paintedCount or 0) + 1
			end
		end
	end
	S.hover = hit and objectOf(hit.Instance) or nil
	-- Lo que vas a tocar, antes de tocarlo: un contorno fino sobre la pieza
	-- bajo el raton (blanco al editar, rojo al borrar). Con el dedo no hay
	-- "pasar por encima".
	local borrando = S.mode == "delete" or S.quickDelete == true
	local showHover = S.hover and not overUI and not S.lastTouch and not S.gizmoHover
		and (S.mode == "edit" or borrando) and not S.selected[S.hover]
	if showHover then
		if not S.hoverBox or not S.hoverBox.Parent then
			S.hoverBox = Instance.new("SelectionBox")
			S.hoverBox.Name = "Hover"
			S.hoverBox.LineThickness = 0.04
			S.hoverBox.SurfaceTransparency = 1
			S.hoverBox.Parent = S.grid
		end
		S.hoverBox.Color3 = borrando and Color3.fromRGB(255, 80, 90) or Color3.fromRGB(255, 255, 255)
		S.hoverBox.Adornee = S.hover
	elseif S.hoverBox then
		S.hoverBox.Adornee = nil
	end
	Gizmo.update()
	Rhythm.update()
	Timeline.drawPlayerView()

	-- Seleccion por barrido: el rectangulo sigue al mouse (o al dedo). El
	-- marco vive dentro de la interfaz escalada: se divide por la escala.
	if S.marquee then
		local now = S.marquee.now or UserInputService:GetMouseLocation()
		local a, b = S.marquee.start, now
		local x0, y0 = math.min(a.X, b.X), math.min(a.Y, b.Y)
		local scale = S.uiScale or 1
		S.ui.marquee.Position = UDim2.new(0, x0 / scale, 0, y0 / scale)
		S.ui.marquee.Size = UDim2.new(0, math.abs(a.X - b.X) / scale, 0, math.abs(a.Y - b.Y) / scale)
		S.ui.marquee.Visible = (a - b).Magnitude > 6
	end
end

-- Cierra el barrido: selecciona lo que cae dentro del rectangulo (por el
-- punto del pivote en pantalla). Un barrido diminuto es un clic en vacio.
local function finishMarquee(add, at)
	local m = S.marquee
	S.marquee = nil
	S.ui.marquee.Visible = false
	if not m then
		return
	end
	local a, b = m.start, at or m.now or UserInputService:GetMouseLocation()
	if (a - b).Magnitude <= 6 then
		if not add then
			clearSelection()
		end
		return
	end
	local x0, x1 = math.min(a.X, b.X), math.max(a.X, b.X)
	local y0, y1 = math.min(a.Y, b.Y), math.max(a.Y, b.Y)
	if not add then
		S.selected = {}
	end
	for _, obj in ipairs(S.scene:GetChildren()) do
		local point, onScreen = camera:WorldToViewportPoint(pivotOf(obj).Position)
		if onScreen and point.X >= x0 and point.X <= x1 and point.Y >= y0 and point.Y <= y1 and Selection.pickable(obj) then
			S.selected[obj] = true
		end
	end
	refreshHighlights()
end

----------------------------------------------------------------------
-- Input
----------------------------------------------------------------------

local function isOverUI(at)
	local pos = at or UserInputService:GetMouseLocation()
	local objects = player.PlayerGui:GetGuiObjectsAtPosition(pos.X, pos.Y - 0)
	for _, obj in ipairs(objects) do
		if obj:IsDescendantOf(S.gui) and obj.Visible then
			return true
		end
	end
	return false
end

-- Un dedo en las coordenadas de GetMouseLocation (InputObject.Position no
-- cuenta la franja de arriba de Roblox).
local function viewportOf(input)
	local inset = GuiService:GetGuiInset()
	return Vector2.new(input.Position.X + inset.X, input.Position.Y + inset.Y)
end

----------------------------------------------------------------------
-- La camara a mano (raton y dedos usan las mismas)
----------------------------------------------------------------------

local function orbit(delta)
	S.cam.yaw -= delta.X * 0.006
	S.cam.pitch = math.clamp(S.cam.pitch + delta.Y * 0.005, math.rad(8), math.rad(85))
end

local function pan(delta)
	local c = S.cam
	local forward = Vector3.new(math.sin(c.yaw), 0, math.cos(c.yaw))
	local right = Vector3.new(forward.Z, 0, -forward.X)
	local k = c.distance * 0.0016
	c.target += right * (-delta.X * k) + forward * (delta.Y * k)
end

-- factor < 1 acerca, > 1 aleja. Hacia el raton: el punto bajo el cursor
-- se queda bajo el cursor (como en los editores 3D), en vez de acercarse
-- siempre al centro.
local function zoom(factor)
	local before = S.cam.distance
	S.cam.distance = math.clamp(S.cam.distance * factor, 8, MAX_ZOOM)
	local real = S.cam.distance / before
	if real ~= 1 and not S.gameCam then
		local onPlane, hit = pick()
		local point = (hit and hit.Position) or onPlane
		if point and (point - S.cam.target).Magnitude < S.cam.distance * 6 then
			S.cam.target = point + (S.cam.target - point) * real
		end
	end
end

-- Encuadrar lo elegido (F): el centro y la distancia justa para verlo
-- entero. Sin nada elegido, el nivel entero.
local function frameSelection()
	local list = selectedList()
	if #list == 0 then
		frameLevel()
		return
	end
	local lo, hi = Arrange.boundsOfAll(list)
	S.cam.target = (lo + hi) / 2
	S.cam.distance = math.clamp((hi - lo).Magnitude * 1.6 + 14, 14, MAX_ZOOM)
end

----------------------------------------------------------------------
-- Clic (o toque) en el mundo
----------------------------------------------------------------------

--[[
	Lo que hace un clic en `at` segun el modo. add: sumar a la seleccion
	(Shift, o el boton "Sumar" en pantallas sin teclado). Devuelve true si
	en Editar cayo en vacio (ahi el raton empieza un barrido).
]]
local function clickAt(at, add)
	if S.mode == "rhythm" then
		-- En Ritmo, tocar el mundo es marcar un golpe en el segundo de ahora.
		Rhythm.markBeat()
		return false
	end
	local onPlane, hit = pick(at)
	--[[
		Y mantenida borra, sin cambiar de modo (ver la tecla Y en
		onInputBegan). Va antes que todo lo demas: mientras la tienes
		apretada, el raton es una goma de borrar y nada mas.
	]]
	if S.quickDelete then
		if hit then
			local obj = objectOf(hit.Instance)
			snapshot({ obj })
			obj:Destroy()
			refreshHighlights()
		end
		return false
	end
	if S.mode == "build" then
		if hit and add then
			selectObject(objectOf(hit.Instance), false)
		else
			local base = baseAt(onPlane, hit)
			if base then
				placePiece(base)
			end
		end
	elseif S.mode == "edit" then
		if hit then
			local obj = objectOf(hit.Instance)
			-- Doble clic sobre una pieza: la elige y la encuadra.
			local now = os.clock()
			if not add and S.lastClickObj == obj and now - (S.lastClickAt or 0) < 0.35 then
				selectObject(obj, false)
				frameSelection()
				S.lastClickObj = nil
				return false
			end
			S.lastClickObj, S.lastClickAt = obj, now
			if add and S.selected[obj] then
				S.selected[obj] = nil
				refreshHighlights()
			else
				selectObject(obj, add)
			end
		else
			return true
		end
	elseif S.mode == "delete" then
		if hit then
			local obj = objectOf(hit.Instance)
			snapshot({ obj })
			obj:Destroy()
			refreshHighlights()
		end
	elseif S.mode == "pick" then
		--[[
			💧 El cuentagotas: copia el color y el material de lo que tocas.
			Y, como en Theme Park Tycoon 2, tambien LA PIEZA: vuelves a
			Poner con una copia exacta (tamano, giro, color, animaciones)
			para seguir poniendo iguales. Desde el pincel solo copia el
			color, y vuelve a pintar. Los marcadores (salida, meta,
			diamantes...) no se copian como pieza.
		]]
		if hit and hit.Instance:IsA("BasePart") then
			local part = hit.Instance
			if S.setColor then S.setColor(part.Color) end
			if S.setMaterial then S.setMaterial(part.Material.Name) end
			local back = (S.pickBack and S.pickBack ~= "pick") and S.pickBack or "build"
			local obj = objectOf(part)
			local copy = back ~= "paint" and Input.copyPiece(obj)
			if copy then
				S.setPiece(copy)
				back = "build"
				S.status(string.format("💧 Copiada la pieza «%s»: ahora pones copias iguales. Q/E la giran.", obj.Name), "success")
			else
				S.status(string.format("💧 Copiado: color %d, %d, %d y %s.", math.floor(part.Color.R * 255 + 0.5),
					math.floor(part.Color.G * 255 + 0.5), math.floor(part.Color.B * 255 + 0.5), part.Material.Name), "success")
			end
			S.setMode(back)
		end
	elseif S.mode == "paint" then
		-- 🖌 El pincel: lo que tocas toma el color y el material elegidos
		-- (la pieza entera, con todas sus partes). Ctrl+Z lo deshace.
		if hit then
			local obj = objectOf(hit.Instance)
			snapshot({ obj })
			for _, part in ipairs(Selection.partsOf(obj)) do
				part.Color = S.color
				part.Material = Enum.Material[S.material] or part.Material
			end
		end
	end
	return false
end

local function shiftHeld()
	return UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
end

----------------------------------------------------------------------
-- Pantalla tactil
----------------------------------------------------------------------

-- Si el gizmo acaba de agarrar el dedo, ese toque no es del mundo.
local function gizmoBusy()
	return S.gizmoDrag ~= nil or (S.gizmoPressedAt ~= nil and os.clock() - S.gizmoPressedAt < 0.5)
end

local function gestures()
	if S.gestures then
		return S.gestures
	end
	S.gestures = Touch.new({
		onTap = function(at)
			if S.marquee then
				S.marquee = nil
				S.ui.marquee.Visible = false
			end
			if gizmoBusy() then
				return
			end
			clickAt(at, S.addMode == true and S.mode == "edit")
		end,
		onDrag = function(delta)
			if S.gizmoDrag then
				return
			end
			if S.marquee then
				S.marquee.now = (S.marquee.now or S.marquee.start) + delta
			else
				orbit(delta)
			end
		end,
		onDragEnd = function(at)
			if S.marquee then
				finishMarquee(S.marquee.add, at)
			end
		end,
		onPan = function(delta)
			if not S.gizmoDrag then
				pan(delta)
			end
		end,
		onPinch = function(factor)
			zoom(1 / factor)
		end,
	})
	return S.gestures
end

local function touchBegan(input, processed)
	local at = viewportOf(input)
	S.lastTouch = true
	if processed or isOverUI(at) then
		return
	end
	local g = gestures()
	-- "Barrer" encendido: en Editar, un dedo sobre el vacio dibuja el
	-- rectangulo en vez de orbitar (si resulta ser un toque, es un toque).
	if S.sweepMode and S.mode == "edit" and not g:active() then
		local _, hit = pick(at)
		if not hit then
			S.marquee = { start = at, now = at, add = S.addMode == true }
		end
	end
	g:began(input, at, os.clock())
end

local function touchMoved(input)
	if S.gestures then
		S.gestures:moved(input, viewportOf(input))
	end
end

local function touchEnded(input)
	if S.gestures then
		S.gestures:ended(input, viewportOf(input), os.clock())
	end
	Gizmo.finish()
end

----------------------------------------------------------------------
-- Raton y teclado
----------------------------------------------------------------------

local function onInputBegan(input, processed)
	if not S then return end
	if Playtest.isRunning() then
		Playtest.input(input, processed)
		return
	end
	-- Con la guia abierta, las teclas son de la guia (flechas, Esc).
	if S.tourRunning and input.UserInputType == Enum.UserInputType.Keyboard then return end
	S.typing = UserInputService:GetFocusedTextBox() ~= nil
	if input.UserInputType == Enum.UserInputType.Touch then
		touchBegan(input, processed)
		return
	end
	S.overUI = isOverUI()

	-- (13/11/2026) un clic derecho RÁPIDO abre el menú circular (Editor/Pie):
	-- se apunta cuándo y dónde empezó; al soltar se decide.
	if input.UserInputType == Enum.UserInputType.MouseButton2 and not S.overUI then
		S.rightDown = { at = UserInputService:GetMouseLocation(), t = os.clock() }
	end
	-- Con tu personaje, el clic derecho y la rueda son de la camara de
	-- Roblox (girar alrededor de ti y alejar), no de la camara libre.
	if Walk.isBody() and (input.UserInputType == Enum.UserInputType.MouseButton2
		or input.UserInputType == Enum.UserInputType.MouseButton3) then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		S.orbiting = true
		S.lastMouse = UserInputService:GetMouseLocation()
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton3 then
		S.panning = true
		S.lastMouse = UserInputService:GetMouseLocation()
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		S.lastTouch = false
		-- Sobre una flecha del gizmo el clic es del gizmo, no del mundo.
		if S.overUI or processed or S.gizmoHover then
			return
		end
		-- "Sumar" (para pantallas sin Shift) solo cuenta al editar: al
		-- construir, un clic siempre coloca.
		local add = shiftHeld() or (S.addMode == true and S.mode == "edit")
		--[[
			Al construir, mantener pulsado pinta: el primer clic coloca una
			pieza y abre el paso de deshacer, y desde ahi cada celda nueva
			por la que pases suma otra al MISMO paso (ver Input.step).
		]]
		--[[
			Los MARCADORES (diamantes, triggers, impulsos, claves de camara)
			no se pintan arrastrando: se ponen uno a uno y a conciencia.
			Veinte triggers de un barrido no es un atajo, es un estropicio.
		]]
		if S.mode == "build" and S.piece and not S.piece.key and not add and not S.quickDelete then
			local onPlane, hit = pick()
			local base = baseAt(onPlane, hit)
			if base then
				S.painting = true
				S.paintArmed = false
				S.paintFrom = UserInputService:GetMouseLocation()
				S.paintedCount = 0
				S.paintedAt = Vector3.new(snap(base.X, S.step), base.Y, snap(base.Z, S.step))
				placePiece(base)
				return
			end
		end
		if clickAt(nil, add) then
			-- En vacio empieza un barrido; al soltar se decide si fue un
			-- clic (soltar la seleccion) o un rectangulo.
			S.marquee = { start = UserInputService:GetMouseLocation(), add = add }
		end
		return
	end

	if S.typing or processed then
		return
	end
	local ctrl = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
	local key = input.KeyCode
	-- Teclas propias de Ritmo (las demas siguen valiendo).
	if S.mode == "rhythm" and not ctrl then
		if key == Enum.KeyCode.M or key == Enum.KeyCode.Return then
			if not Rhythm.markBeat() then
				S.status("Ahí ya hay una marca de golpe.", "inkSoft")
			end
			return
		elseif key == Enum.KeyCode.Delete or key == Enum.KeyCode.Backspace then
			if not Rhythm.removeBeat() then
				S.status("No hay ninguna marca de golpe cerca del cursor.", "inkSoft")
			end
			return
		elseif key == Enum.KeyCode.B then
			S.tapTempo()
			return
		end
	end
	-- K marca un golpe (no un giro), en cualquier modo; Shift+K quita el
	-- mas cercano.
	if key == Enum.KeyCode.K and not ctrl then
		local shiftK = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
		if shiftK then
			S.status(Rhythm.removeBeat() and "Marca de golpe quitada." or "No hay marca de golpe cerca del cursor.", "inkSoft")
		else
			S.status(Rhythm.markBeat() and "Golpe marcado." or "Ahí ya hay una marca de golpe.", "inkSoft")
		end
		return
	end
	--[[
		TRES TECLAS DEL RATON, tomadas de Theme Park Tycoon 2, donde la
		altura y el paso se cambian sin soltar el raton ni bajar al menu:

		  C  la capa salta a la cara que estas señalando. En TPT2 esto es
		     "set plane lock to selection" y es lo que hace que construir en
		     altura no sea contar a ciegas con flechitas.
		  X  el siguiente paso de rejilla (su [J]).
		  Y  mantenida, borra; al soltarla vuelves a lo que estabas (su
		     "remove mode [Y] hold"). Cambiar de modo para quitar una pieza
		     y volver es el viaje que mas se repite.
	]]
	if not ctrl and key == Enum.KeyCode.C then
		if S.layerHere then
			S.layerHere()
		end
		return
	end
	if not ctrl and key == Enum.KeyCode.X then
		if S.nextStep then
			S.nextStep()
		end
		return
	end
	if not ctrl and key == Enum.KeyCode.Y then
		S.quickDelete = true
		return
	end
	local shift = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
	if ctrl and shift and key == Enum.KeyCode.C then
		S.status(Actions.copyState() and "Estado copiado." or "Elige una pieza para copiar su estado.", "inkSoft")
	elseif ctrl and shift and key == Enum.KeyCode.V then
		S.status(Actions.pasteState() and "Estado pegado." or "Nada que pegar.", "inkSoft")
	elseif ctrl and (key == Enum.KeyCode.One or key == Enum.KeyCode.Two or key == Enum.KeyCode.Three or key == Enum.KeyCode.Four) then
		--[[
			Posiciones de camara: Ctrl+Shift+1..4 guarda donde miras, Ctrl+1..4
			vuelve ahi. Para saltar entre zonas de un nivel largo. Se
			recuerdan mientras el editor siga abierto (y en la vista al
			probar y volver).
		]]
		local slot = ({ [Enum.KeyCode.One] = 1, [Enum.KeyCode.Two] = 2, [Enum.KeyCode.Three] = 3, [Enum.KeyCode.Four] = 4 })[key]
		S.camSlots = S.camSlots or {}
		if shift then
			local c = S.cam
			S.camSlots[slot] = { target = c.target, yaw = c.yaw, pitch = c.pitch, distance = c.distance }
			S.status(string.format("Cámara %d guardada (Ctrl+%d para volver).", slot, slot), "success")
		elseif S.camSlots[slot] then
			local saved = S.camSlots[slot]
			S.cam.target, S.cam.yaw, S.cam.pitch, S.cam.distance = saved.target, saved.yaw, saved.pitch, saved.distance
			S.status(string.format("Cámara %d.", slot), "inkSoft")
		else
			S.status(string.format("No hay cámara %d: Ctrl+Shift+%d guarda la de ahora.", slot, slot), "inkSoft")
		end
	elseif ctrl and key == Enum.KeyCode.K then
		-- (12/11/2026) el buscador de acciones (Editor/Palette)
		if S.openPalette then
			S.openPalette()
		end
	elseif ctrl and key == Enum.KeyCode.D then
		copySelection()
		paste()
	elseif ctrl and key == Enum.KeyCode.A then
		Arrange.selectAll()
	elseif ctrl and key == Enum.KeyCode.Z then undo()
	elseif ctrl and key == Enum.KeyCode.Y then redo()
	elseif ctrl and key == Enum.KeyCode.C then copySelection()
	elseif ctrl and key == Enum.KeyCode.V then paste()
	elseif ctrl and key == Enum.KeyCode.S then save(S.status)
	elseif key == Enum.KeyCode.Delete or key == Enum.KeyCode.Backspace then deleteSelection()
	elseif key == Enum.KeyCode.Escape then
		-- Esc cierra primero lo que este abierto encima (Revisor, Ayuda...);
		-- si no hay nada, suelta la seleccion.
		if not (S.closePanels and S.closePanels()) then
			clearSelection()
		end
	elseif key == Enum.KeyCode.Q then
		if S.mode == "build" then S.turnPiece(S.rotStep or 90) else S.cam.yaw += math.rad(45) end
	elseif key == Enum.KeyCode.E then
		if S.mode == "build" then S.turnPiece(-(S.rotStep or 90)) else S.cam.yaw -= math.rad(45) end
	elseif key == Enum.KeyCode.R then rotateSelection("y", S.rotStep or 90)
	elseif key == Enum.KeyCode.T then rotateSelection("x", 90)
	elseif key == Enum.KeyCode.F then frameSelection()
	elseif key == Enum.KeyCode.J then
		-- Volar / dejar de volar (desde la camara libre, a volar).
		S.setView(S.view == "fly" and "walk" or "fly")
	elseif (key == Enum.KeyCode.Left or key == Enum.KeyCode.Right or key == Enum.KeyCode.Up or key == Enum.KeyCode.Down)
		and Walk.isBody() then
		-- Con tu personaje las flechas lo mueven a el (como en cualquier
		-- juego); las piezas se mueven con el gizmo o Re Pag / Av Pag.
		return
	elseif key == Enum.KeyCode.Left or key == Enum.KeyCode.Right or key == Enum.KeyCode.Up or key == Enum.KeyCode.Down
		or key == Enum.KeyCode.PageUp or key == Enum.KeyCode.PageDown then
		-- Shift: pasos de 4 rejillas; Alt: de media (ajuste fino).
		local alt = UserInputService:IsKeyDown(Enum.KeyCode.LeftAlt) or UserInputService:IsKeyDown(Enum.KeyCode.RightAlt)
		local d = S.step * (shift and 4 or (alt and 0.5 or 1))
		local delta = ({
			[Enum.KeyCode.Left] = Vector3.new(-d, 0, 0), [Enum.KeyCode.Right] = Vector3.new(d, 0, 0),
			[Enum.KeyCode.Up] = Vector3.new(0, 0, -d), [Enum.KeyCode.Down] = Vector3.new(0, 0, d),
			[Enum.KeyCode.PageUp] = Vector3.new(0, d, 0), [Enum.KeyCode.PageDown] = Vector3.new(0, -d, 0),
		})[key]
		moveSelection(delta)
	elseif key == Enum.KeyCode.LeftBracket then
		if S.setLayer then S.setLayer(S.layer - S.layerStep()) end
	elseif key == Enum.KeyCode.RightBracket then
		if S.setLayer then S.setLayer(S.layer + S.layerStep()) end
	elseif key == Enum.KeyCode.P then
		-- P: probar aqui dentro del editor desde el INICIO; Shift+P, desde
		-- el ultimo checkpoint de la prueba anterior.
		if S.closePanels then S.closePanels() end
		Playtest.start(shift)
	elseif key == Enum.KeyCode.L then
		if S.setFollow then S.setFollow(not S.follow) end
	elseif key == Enum.KeyCode.V and not ctrl then
		if S.setPlayerView then S.setPlayerView(not S.playerView) end
	elseif key == Enum.KeyCode.Home then
		Timeline.setTime(0)
	elseif key == Enum.KeyCode.End then
		Timeline.setTime(S.duration or 0)
	elseif key == Enum.KeyCode.One then S.setMode("build")
	elseif key == Enum.KeyCode.Two then S.setMode("edit")
	elseif key == Enum.KeyCode.Three then S.setMode("delete")
	elseif key == Enum.KeyCode.Four then S.setMode("rhythm")
	elseif key == Enum.KeyCode.G then
		-- Ver el nivel entero es cosa de la camara libre: se cambia a ella.
		if Walk.isBody() then
			S.setView("free")
		end
		frameLevel()
	elseif key == Enum.KeyCode.H then
		-- Tab no sirve: Roblox lo reserva para su propia interfaz.
		S.setDockHidden(not S.dockHidden)
	elseif key == Enum.KeyCode.Space then
		-- Con tu personaje, Espacio salta (o sube volando): la cancion se
		-- toca con su boton.
		if not Walk.isBody() then
			setPlaying(not S.playing)
		end
	elseif ctrl and (key == Enum.KeyCode.Comma or key == Enum.KeyCode.Period) then
		-- Ctrl + , . saltan entre marcas de golpe.
		local target = Rhythm.beatNeighbor(key == Enum.KeyCode.Comma and -1 or 1)
		if target then
			Timeline.setTime(target)
		end
	elseif key == Enum.KeyCode.Comma or key == Enum.KeyCode.Period then
		-- , y . saltan de marca en marca (golpes y giros de la ultima
		-- prueba); con Shift, de beat en beat.
		local dir = key == Enum.KeyCode.Comma and -1 or 1
		local beat = shift and S.data.meta.bpm and 60 / S.data.meta.bpm
		if beat then
			local offset = S.data.meta.firstBeatOffset or 0
			local index = math.floor((S.time - offset) / beat + 0.5) + dir
			Timeline.setTime(math.clamp(offset + index * beat, 0, S.duration or math.huge))
		else
			jumpMark(dir)
		end
	end
end

local function onInputChanged(input)
	if not S then return end
	if input.UserInputType == Enum.UserInputType.Touch then
		touchMoved(input)
	elseif input.UserInputType == Enum.UserInputType.MouseMovement then
		S.lastTouch = false
		S.overUI = isOverUI()
		if S.orbiting or S.panning then
			local now = UserInputService:GetMouseLocation()
			local delta = now - (S.lastMouse or now)
			S.lastMouse = now
			if S.orbiting then
				orbit(delta)
			else
				pan(delta)
			end
		end
	elseif input.UserInputType == Enum.UserInputType.MouseWheel and not Walk.isBody() then
		zoom(input.Position.Z > 0 and 0.85 or 1.18)
	end
end

local function onInputEnded(input)
	if not S then return end
	-- Soltar Y vuelve a lo que estabas haciendo (ver la tecla Y arriba).
	if input.KeyCode == Enum.KeyCode.Y then
		S.quickDelete = nil
	end
	if input.UserInputType == Enum.UserInputType.Touch then
		touchEnded(input)
	elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
		S.orbiting = false
		-- (13/11/2026) clic derecho rápido y quieto: el menú circular
		local down = S.rightDown
		S.rightDown = nil
		if down and S.openPie and os.clock() - down.t < 0.28 then
			local now = UserInputService:GetMouseLocation()
			if (now - down.at).Magnitude < 6 then
				S.openPie(now)
			end
		end
	elseif input.UserInputType == Enum.UserInputType.MouseButton3 then
		S.panning = false
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
		-- Soltar en cualquier sitio termina el arrastre del gizmo (las
		-- flechas no siempre se enteran si el raton se sale de ellas).
		Gizmo.finish()
		if S.painting then
			local n = (S.paintedCount or 0) + 1
			S.painting = false
			S.paintArmed = nil
			S.paintFrom = nil
			S.paintedAt = nil
			S.paintedCount = nil
			if n > 1 then
				S.status(string.format("%d piezas de una pasada (Ctrl+Z las quita todas).", n), "success")
			end
		end
		if S.marquee then
			finishMarquee(S.marquee.add)
		end
	end
end

Input.ensureGhost = ensureGhost
Input.step = step
Input.finishMarquee = finishMarquee
Input.isOverUI = isOverUI
Input.clickAt = clickAt
Input.orbit = orbit
Input.pan = pan
Input.zoom = zoom
Input.onInputBegan = onInputBegan
Input.onInputChanged = onInputChanged
Input.onInputEnded = onInputEnded

return Input
