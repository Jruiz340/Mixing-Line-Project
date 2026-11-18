--[[
	Walk — construir andando (o volando) con tu personaje (10/10/2026)

	La idea es la de Theme Park Tycoon 2: no manejas una cámara suelta,
	vas TÚ por tu nivel. Caminas hasta donde quieres poner algo, lo miras
	desde donde quieras solo moviéndote, alejas la cámara con la rueda o
	pellizcando (hasta muy lejos) y sigues construyendo. Y, a diferencia de
	TPT2, con el botón Volar subes y bajas sin molestias.

	Tres formas de moverse (S.view):
	  "walk"  caminar: WASD / palanca del móvil / mando, Espacio salta.
	          Shift corre. Las piezas del nivel se pisan.
	  "fly"   volar: lo mismo, y Espacio sube, Ctrl baja (en el móvil, el
	          botón de saltar sube y ▼ baja; en el mando, R2 y L2). Shift
	          va más rápido. (Q y E siguen girando la pieza.)
	  "free"  la cámara libre de siempre (orbitar, WASD mueve la cámara);
	          el personaje se queda quieto donde lo dejaste.

	Cómo funciona por dentro:
	  - El servidor te da el personaje al abrir el editor (presencia
	    "editing", ver LobbyService) junto al origen, sobre un suelo
	    invisible y persistente (EditorFloor) que hay bajo el lienzo del
	    taller: andes por donde andes, no te caes al vacío.
	  - Las piezas del nivel NUNCA guardan la colisión (LevelData las crea
	    sin chocar: la línea no usa física, usa Run). Aquí, solo mientras
	    editas y en tu pantalla, se vuelven sólidas para que puedas
	    caminar por encima; los marcadores (diamantes, triggers, claves...)
	    siguen atravesables.
	  - Volar ancla el cuerpo y lo mueve a mano cada frame: sin pelear con
	    la física, igual en PC, móvil y mando (Humanoid.MoveDirection ya
	    trae la dirección de cualquier control).
	  - Los demás jugadores que editan su propio nivel están en el mismo
	    sitio: en tu pantalla se esconden y no chocan contigo.
	  - Al probar dentro del editor (P) el personaje se esconde y se queda
	    quieto; al volver, sigue donde estaba.

	Parte del editor (ver Editor/init.luau).
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Stage = require(Modules:WaitForChild("Stage"))
local camera = workspace.CurrentCamera

local Walk = {}

-- El estado del editor abierto (nil si esta cerrado); lo pone init.
local S = nil
function Walk.bind(state)
	S = state
end

local player = Players.LocalPlayer

Walk.WALK_SPEED = 24
Walk.RUN_SPEED = 42
Walk.FLY_SPEED = 48
Walk.FLY_FAST = 130
-- Hasta dónde se aleja la cámara con la rueda o pellizcando: lejos, para
-- ver un trozo grande del nivel sin dejar de ser tú.
Walk.MAX_ZOOM = 600
-- Por debajo de esto (te caíste de algo raro) vuelves arriba.
Walk.RESCUE_Y = -60

local function body()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return character, humanoid, root
end
Walk.body = body

function Walk.isBody()
	return S ~= nil and (S.view == "walk" or S.view == "fly")
end

local function shiftHeld()
	return UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
end

----------------------------------------------------------------------
-- Dónde poner el cuerpo
----------------------------------------------------------------------

-- Lo más alto que hay en (x, z): una pieza del nivel o el suelo del taller.
local function groundAt(p)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	local list = { S.scene }
	local floor = workspace:FindFirstChild("EditorFloor")
	if floor then
		table.insert(list, floor)
	end
	params.FilterDescendantsInstances = list
	local hit = workspace:Raycast(Vector3.new(p.X, p.Y + 400, p.Z), Vector3.new(0, -900, 0), params)
	return hit and hit.Position.Y or -2
end

-- De pie en (x, z), mirando hacia donde mira la cámara del editor.
local function standAt(p)
	local y = groundAt(p) + 3.2
	local c = S.cam
	local look = -Vector3.new(math.sin(c.yaw), 0, math.cos(c.yaw))
	local at = Vector3.new(p.X, y, p.Z)
	return CFrame.lookAt(at, at + look)
end
Walk.standAt = standAt

local function placeBody(p)
	local character, _, root = body()
	if not character or not root then
		return
	end
	character:PivotTo(standAt(p))
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
end

----------------------------------------------------------------------
-- Las piezas se pisan (solo aquí y solo mientras editas)
----------------------------------------------------------------------

-- Los marcadores (diamantes, triggers, claves...) se atraviesan siempre.
local function isMarker(part)
	return Stage.isMarker(part)
end

function Walk.syncCollision()
	if not S or not S.scene then
		return
	end
	local solid = Walk.isBody()
	for _, d in ipairs(S.scene:GetDescendants()) do
		if d:IsA("BasePart") then
			local want = solid and d.Transparency < 0.95 and not isMarker(d)
			if d.CanCollide ~= want then
				d.CanCollide = want
			end
		end
	end
end

----------------------------------------------------------------------
-- Los demás, fuera de tu pantalla
----------------------------------------------------------------------

--[[
	(18/11/2026) El dueño: "cuando entran más de dos personas al editor
	pueden toparse y uno ve al otro; cada editor es privado". Antes solo se
	escondían las piezas del cuerpo: se quedaban a la vista la cara (Decal),
	el nombre (Humanoid), las etiquetas, partículas, luces y sonidos. Ahora
	se esconde TODO lo del otro, en cuanto aparece (no cada medio segundo),
	y el servidor además los pone en un grupo de colisión que no choca
	consigo mismo (LobbyService, "EditorPrivado").
]]
local function hideOne(d)
	if S.hiddenOthers[d] then
		return
	end
	if d:IsA("BasePart") then
		S.hiddenOthers[d] = { collide = d.CanCollide, query = d.CanQuery, touch = d.CanTouch }
		d.LocalTransparencyModifier = 1
		d.CanCollide = false
		d.CanQuery = false
		d.CanTouch = false
	elseif d:IsA("Decal") or d:IsA("Texture") then
		S.hiddenOthers[d] = { transparency = d.Transparency }
		d.Transparency = 1
	elseif d:IsA("LayerCollector") or d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Light") or d:IsA("Fire") or d:IsA("Smoke") or d:IsA("Sparkles") then
		S.hiddenOthers[d] = { enabled = d.Enabled }
		d.Enabled = false
	elseif d:IsA("Sound") then
		S.hiddenOthers[d] = { volume = d.Volume }
		d.Volume = 0
	elseif d:IsA("Humanoid") then
		S.hiddenOthers[d] = { display = d.DisplayDistanceType }
		d.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end
end

local function hideCharacter(character)
	if not (S and S.hiddenOthers) then
		return
	end
	for _, d in ipairs(character:GetDescendants()) do
		pcall(hideOne, d)
	end
	table.insert(S.hideConns, character.DescendantAdded:Connect(function(d)
		if S and S.hiddenOthers then
			pcall(hideOne, d)
		end
	end))
end

local function watchPlayer(other)
	if other == player then
		return
	end
	if other.Character then
		hideCharacter(other.Character)
	end
	table.insert(S.hideConns, other.CharacterAdded:Connect(function(character)
		hideCharacter(character)
	end))
end

local function hideOthers()
	if S.hiddenOthers then
		-- ya vigilando: por si algo se escapó, otra pasada
		for _, other in ipairs(Players:GetPlayers()) do
			if other ~= player and other.Character then
				for _, d in ipairs(other.Character:GetDescendants()) do
					pcall(hideOne, d)
				end
			end
		end
		return
	end
	S.hiddenOthers = {}
	S.hideConns = {}
	for _, other in ipairs(Players:GetPlayers()) do
		watchPlayer(other)
	end
	table.insert(S.hideConns, Players.PlayerAdded:Connect(watchPlayer))
end

local function showOthers()
	for _, c in ipairs(S.hideConns or {}) do
		c:Disconnect()
	end
	S.hideConns = nil
	for d, was in pairs(S.hiddenOthers or {}) do
		pcall(function()
			if d:IsA("BasePart") then
				d.LocalTransparencyModifier = 0
				d.CanCollide = was.collide
				d.CanQuery = was.query
				d.CanTouch = was.touch
			elseif was.transparency ~= nil then
				d.Transparency = was.transparency
			elseif was.volume ~= nil then
				d.Volume = was.volume
			elseif was.display ~= nil then
				d.DisplayDistanceType = was.display
			else
				d.Enabled = was.enabled
			end
		end)
	end
	S.hiddenOthers = nil
end

----------------------------------------------------------------------
-- Cambiar de forma de moverse
----------------------------------------------------------------------

--[[
	Los controles de Roblox (la palanca del movil, WASD): con tu cuerpo
	encendidos; con la camara libre apagados, que si no la palanca se queda
	en pantalla sin hacer nada.
]]
local function setControls(on)
	pcall(function()
		local module = player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule", 2)
		if module then
			local controls = require(module):GetControls()
			if on then
				controls:Enable()
			else
				controls:Disable()
			end
		end
	end)
end

local function applyCamera()
	local _, humanoid = body()
	if Walk.isBody() then
		if humanoid and camera.CameraSubject ~= humanoid then
			camera.CameraSubject = humanoid
		end
		if camera.CameraType ~= Enum.CameraType.Custom then
			camera.CameraType = Enum.CameraType.Custom
		end
	elseif camera.CameraType ~= Enum.CameraType.Scriptable then
		camera.CameraType = Enum.CameraType.Scriptable
	end
end

function Walk.setView(view)
	if view ~= "walk" and view ~= "fly" and view ~= "free" then
		view = "walk"
	end
	local before = S.view
	S.view = view
	S.flyVelocity = Vector3.zero
	local _, _, root = body()
	if root then
		root.Anchored = view ~= "walk"
		-- De la cámara libre a tu cuerpo: apareces donde estabas mirando.
		if before == "free" and view ~= "free" and S.cam then
			local here = root.CFrame.Position
			local flat = Vector3.new(here.X - S.cam.target.X, 0, here.Z - S.cam.target.Z)
			if flat.Magnitude > 40 then
				placeBody(S.cam.target)
			end
		end
	end
	applyCamera()
	setControls(view ~= "free")
	Walk.syncCollision()
	if S.onViewChanged then
		S.onViewChanged()
	end
	if S.status then
		S.status(({
			walk = "Caminando: WASD o la palanca, Espacio salta, la rueda aleja la cámara.",
			fly = "Volando: Espacio sube, Ctrl baja (en el móvil: saltar sube, ▼ baja). J para dejar de volar.",
			free = "Cámara libre: tu personaje se queda donde está.",
		})[view], "inkSoft")
	end
end

----------------------------------------------------------------------
-- Abrir, cada frame, cerrar
----------------------------------------------------------------------

local function attach(character)
	if not S then
		return
	end
	local root = character:WaitForChild("HumanoidRootPart", 10)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if not S or not root or not humanoid then
		return
	end
	S.zoomBefore = S.zoomBefore or { player.CameraMaxZoomDistance, player.CameraMinZoomDistance }
	player.CameraMaxZoomDistance = Walk.MAX_ZOOM
	-- Aparece en el nivel, no en el origen pelado.
	placeBody(S.cam and S.cam.target or Vector3.zero)
	humanoid.WalkSpeed = Walk.WALK_SPEED
	root.Anchored = S.view ~= "walk"
	applyCamera()
	setControls(S.view ~= "free")
	Walk.syncCollision()
end

function Walk.open()
	S.view = S.view or "walk"
	S.flyVelocity = Vector3.zero
	S.walkClock = 0
	table.insert(S.connections, player.CharacterAdded:Connect(function(character)
		task.spawn(attach, character)
	end))
	if player.Character then
		task.spawn(attach, player.Character)
	end
	hideOthers()
	applyCamera()
end

--[[
	Mientras se prueba dentro del editor (Playtest) el frame es de la
	prueba: el cuerpo se esconde y se queda quieto, y vuelve al acabar.
]]
function Walk.hold(on)
	if not S or (S.walkHeld == true) == (on == true) then
		return
	end
	S.walkHeld = on == true
	local character, _, root = body()
	if character then
		for _, d in ipairs(character:GetDescendants()) do
			if d:IsA("BasePart") or d:IsA("Decal") then
				d.LocalTransparencyModifier = on and 1 or 0
			end
		end
	end
	if root then
		root.Anchored = on or S.view ~= "walk"
	end
	if not on then
		applyCamera()
	end
end

-- Cada frame (Input.step). Devuelve true si la cámara es la de tu cuerpo.
function Walk.step(dt)
	if not S then
		return false
	end
	S.walkClock = (S.walkClock or 0) + dt
	-- Lo que cambia poco, dos veces por segundo: piezas nuevas que pisar y
	-- jugadores que acaban de llegar.
	if S.walkClock > 0.5 then
		S.walkClock = 0
		Walk.syncCollision()
		hideOthers()
	end
	if not Walk.isBody() then
		local _, _, root = body()
		if root and not root.Anchored then
			root.Anchored = true
		end
		return false
	end
	if S.gameCam then
		-- "Ver lo que vera el jugador" mueve la cámara a mano (Input.step).
		if camera.CameraType ~= Enum.CameraType.Scriptable then
			camera.CameraType = Enum.CameraType.Scriptable
		end
		return false
	end
	applyCamera()
	local _, humanoid, root = body()
	if not humanoid or not root then
		return true
	end
	local fast = shiftHeld()
	if S.view == "fly" then
		if not root.Anchored then
			root.Anchored = true
		end
		local up = 0
		if not S.typing then
			if humanoid.Jump or UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.ButtonR2) then
				up += 1
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
				or UserInputService:IsKeyDown(Enum.KeyCode.ButtonL2) or S.flyDown then
				up -= 1
			end
		end
		local move = humanoid.MoveDirection
		local goal = Vector3.new(move.X, up, move.Z) * (fast and Walk.FLY_FAST or Walk.FLY_SPEED)
		-- Arranca y frena suave, no a golpes.
		S.flyVelocity = S.flyVelocity:Lerp(goal, 1 - 0.002 ^ dt)
		local here = root.CFrame.Position
		local nextAt = here + S.flyVelocity * dt
		nextAt = Vector3.new(nextAt.X, math.clamp(nextAt.Y, Walk.RESCUE_Y + 10, 3000), nextAt.Z)
		local look = camera.CFrame.LookVector
		local flat = Vector3.new(look.X, 0, look.Z)
		if flat.Magnitude < 0.05 then
			flat = root.CFrame.LookVector
		end
		root.CFrame = CFrame.lookAt(nextAt, nextAt + flat.Unit)
	else
		if root.Anchored then
			root.Anchored = false
		end
		humanoid.WalkSpeed = fast and Walk.RUN_SPEED or Walk.WALK_SPEED
		if root.CFrame.Position.Y < Walk.RESCUE_Y then
			placeBody(S.cam.target)
		end
	end
	--[[
		La cámara libre recuerda lo que miras con tu cuerpo: si cambias a
		"Cámara" (o pulsas G), arranca desde aquí y no desde otro sitio.
	]]
	local c = S.cam
	local focus = camera.Focus.Position
	local offset = camera.CFrame.Position - focus
	c.target = root.CFrame.Position
	if offset.Magnitude > 0.5 then
		local dir = offset.Unit
		c.distance = math.clamp(offset.Magnitude, 8, Walk.MAX_ZOOM)
		c.pitch = math.clamp(math.asin(dir.Y), math.rad(5), math.rad(89))
		c.yaw = math.atan2(dir.X, dir.Z)
	end
	return true
end

function Walk.close()
	if not S then
		return
	end
	showOthers()
	local character, humanoid, root = body()
	if character then
		for _, d in ipairs(character:GetDescendants()) do
			if d:IsA("BasePart") or d:IsA("Decal") then
				d.LocalTransparencyModifier = 0
			end
		end
	end
	if root then
		root.Anchored = false
	end
	if humanoid then
		humanoid.WalkSpeed = 16
	end
	setControls(true)
	if S.zoomBefore then
		player.CameraMaxZoomDistance = S.zoomBefore[1]
		player.CameraMinZoomDistance = S.zoomBefore[2]
		S.zoomBefore = nil
	end
	-- Las piezas del nivel vuelven a no chocar (como las guarda LevelData).
	local was = S.view
	S.view = "free"
	Walk.syncCollision()
	S.view = was
end

return Walk
