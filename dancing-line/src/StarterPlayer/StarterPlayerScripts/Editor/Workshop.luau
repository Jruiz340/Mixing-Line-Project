--[[
	Workshop — el Taller

	La zona de trabajo del editor. Hace tres cosas, y ninguna es parte del
	nivel: todo vive en su propia carpeta (EditorWorkshop), el raton no lo
	ve (FreeCamera.pick solo mira S.scene) y al cerrar el editor desaparece.

	1. EL LIENZO. Un suelo de baldosas que no se acaba. No es una placa: son
	   baldosas que aparecen y se tiran alrededor de donde mira la camara, y
	   se desvanecen hacia los bordes, asi que no hay orilla que delate el
	   tamano. Si te vas 5000 studs a construir, alli sigue habiendo suelo
	   donde apoyar la vista.

	   Las baldosas van a 2 studs por debajo del cero. En un nivel de
	   pasillo el suelo del paisaje (Scenery, de -1.4 para abajo) las tapa,
	   asi que el lienzo solo se ve donde NO hay nivel: justo cuando hace
	   falta. En mapa libre, que no tiene suelo regalado, se ve entero.

	2. SU PROPIA LUZ. El taller no se ve como un nivel: niebla neutra y
	   lejana, para mirar desde lejos sin que todo se vuelva blanco, pero no
	   infinita, para que la plaza (que esta a unos 12700 studs del origen) no se
	   asome por el horizonte. Y por si acaso, mientras se edita la plaza se
	   apaga en esta pantalla: nadie mas la ve apagada, porque esto es solo
	   dibujado del cliente.

	3. EL CLIMA DEL TALLER. Nieve o motas de polvo que caen alrededor de la
	   camara. Decorado puro, no se guarda en el nivel y no sale en la
	   partida; esta para que construir no sea mirar un vacio negro.

	Parte del editor (ver Editor/init.luau).
]]

local Lighting = game:GetService("Lighting")

local Workshop = {}

-- El estado del editor abierto (nil si esta cerrado); lo pone init.
local S = nil
function Workshop.bind(state)
	S = state
end

----------------------------------------------------------------------
-- El lienzo
----------------------------------------------------------------------

local TILE = 80 -- lado de cada baldosa, en studs
local RINGS = 7 -- cuantos anillos de baldosas alrededor del centro
-- 2 studs por debajo del cero: debajo del borde del camino (-0.45) y
-- dentro del suelo del paisaje, que lo tapa cuando lo hay.
local CANVAS_Y = -2
-- Violeta noche, a juego con la piel del editor (UI.editorPalette).
local TILE_A = Color3.fromRGB(40, 36, 72)
local TILE_B = Color3.fromRGB(31, 28, 57)

-- Como se desvanece una baldosa segun lo lejos que este del centro: el
-- anillo de fuera es del todo invisible, asi que el lienzo no tiene orilla.
local function fadeFor(ring)
	local k = math.clamp(ring / RINGS, 0, 1)
	return math.clamp(0.55 + 0.45 * k ^ 1.4, 0, 1)
end

local function newTile(gx, gz, ring)
	local part = Instance.new("Part")
	part.Name = string.format("Tile_%d_%d", gx, gz)
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	-- El hueco de 0.8 entre baldosas hace de rejilla sin costar nada.
	part.Size = Vector3.new(TILE - 0.8, 0.2, TILE - 0.8)
	part.Position = Vector3.new(gx * TILE + TILE / 2, CANVAS_Y, gz * TILE + TILE / 2)
	part.Color = ((gx + gz) % 2 == 0) and TILE_A or TILE_B
	part.Transparency = fadeFor(ring)
	return part
end

--[[
	Pone las baldosas que faltan alrededor de (cx, cz) y tira las que ya
	quedaron lejos. Solo se hace cuando la camara cambia de baldosa, no en
	cada frame: moverse 80 studs es lo que cuesta una tanda.
]]
local function fill(cx, cz)
	local tiles = S.canvasTiles
	local keep = {}
	for gx = cx - RINGS, cx + RINGS do
		for gz = cz - RINGS, cz + RINGS do
			local ring = math.max(math.abs(gx - cx), math.abs(gz - cz))
			local fade = fadeFor(ring)
			if fade < 1 then
				local key = gx .. "," .. gz
				keep[key] = true
				local part = tiles[key]
				if not part then
					part = newTile(gx, gz, ring)
					part.Parent = S.canvas
					tiles[key] = part
				elseif math.abs(part.Transparency - fade) > 0.01 then
					-- La misma baldosa, pero ahora mas cerca o mas lejos.
					part.Transparency = fade
				end
			end
		end
	end
	for key, part in pairs(tiles) do
		if not keep[key] then
			part:Destroy()
			tiles[key] = nil
		end
	end
end

----------------------------------------------------------------------
-- El clima del taller (decorado, no entra en el nivel)
----------------------------------------------------------------------

Workshop.WEATHERS = { "nada", "nieve", "polvo" }

local function describeWeather(kind)
	if kind == "nieve" then
		return "Nieve"
	elseif kind == "polvo" then
		return "Motas"
	end
	return "Sin clima"
end

local function buildWeather()
	if S.weatherPart then
		S.weatherPart:Destroy()
		S.weatherPart = nil
	end
	local kind = S.weather
	if kind ~= "nieve" and kind ~= "polvo" then
		return
	end
	local part = Instance.new("Part")
	part.Name = "Weather"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Size = Vector3.new(1, 1, 1)
	part.Parent = S.canvas
	S.weatherPart = part

	local emitter = Instance.new("ParticleEmitter")
	emitter.Parent = part
	-- Un cuadrado grande sobre la camara, cayendo despacio: lo que se ve es
	-- una cortina de copos, no un chorro saliendo de un punto.
	emitter.Shape = Enum.ParticleEmitterShape.Box
	emitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	emitter.EmissionDirection = Enum.NormalId.Bottom
	emitter.LightEmission = 0.35
	emitter.LockedToPart = false
	if kind == "nieve" then
		emitter.Size = NumberSequence.new(0.5)
		emitter.Color = ColorSequence.new(Color3.fromRGB(236, 244, 255))
		emitter.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.15, 0.25),
			NumberSequenceKeypoint.new(0.85, 0.3),
			NumberSequenceKeypoint.new(1, 1),
		})
		emitter.Rate = 90
		emitter.Lifetime = NumberRange.new(5, 8)
		emitter.Speed = NumberRange.new(10, 18)
		emitter.Drag = 1.2
		emitter.Rotation = NumberRange.new(0, 360)
		emitter.RotSpeed = NumberRange.new(-40, 40)
	else
		emitter.Size = NumberSequence.new(0.28)
		emitter.Color = ColorSequence.new(Color3.fromRGB(150, 196, 230))
		emitter.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.3, 0.55),
			NumberSequenceKeypoint.new(0.7, 0.55),
			NumberSequenceKeypoint.new(1, 1),
		})
		emitter.Rate = 55
		emitter.Lifetime = NumberRange.new(6, 10)
		emitter.Speed = NumberRange.new(1, 4)
		emitter.Drag = 2
	end
	emitter.SpreadAngle = Vector2.new(18, 18)
	S.weatherEmitter = emitter
end

-- El siguiente clima de la lista (el boton del dock).
function Workshop.nextWeather()
	local list = Workshop.WEATHERS
	local at = 1
	for i, kind in ipairs(list) do
		if kind == S.weather then
			at = i
		end
	end
	S.weather = list[(at % #list) + 1]
	buildWeather()
	return describeWeather(S.weather)
end

Workshop.describeWeather = describeWeather

----------------------------------------------------------------------
-- La luz del taller
----------------------------------------------------------------------

--[[
	La niebla del tema esta pensada para la camara del juego, pegada a la
	linea: desde lejos lo taparia todo de blanco. La del taller empieza
	lejos y acaba a 4500 studs: con la camara muy alejada (o volando alto)
	se ve un nivel largo entero, y la plaza (a unos 12700 del origen desde
	el 10/10/2026, con su borde a unos 12000) sigue sin asomar.
]]
Workshop.FOG_END = 4500

function Workshop.applyLook()
	Lighting.FogColor = Color3.fromRGB(24, 21, 44)
	Lighting.FogStart = 700
	Lighting.FogEnd = Workshop.FOG_END
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmosphere then
		atmosphere.Density = 0.08
		atmosphere.Haze = 0
	end
end

----------------------------------------------------------------------
-- La plaza, apagada mientras se construye
----------------------------------------------------------------------

--[[
	No se borra ni se mueve: eso pelearia con el servidor, que es quien la
	puso. Se apaga SOLO EN ESTA PANTALLA (LocalTransparencyModifier y los
	Enabled de luces, particulas y carteles), se apunta lo que se apago, y
	al cerrar el editor vuelve exactamente como estaba.
]]
local function hideLobby()
	local lobby = workspace:FindFirstChild("Lobby")
	if not lobby then
		return
	end
	local hidden = {}
	for _, d in ipairs(lobby:GetDescendants()) do
		if d:IsA("BasePart") then
			d.LocalTransparencyModifier = 1
			table.insert(hidden, d)
		elseif d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail")
			or d:IsA("Light") or d:IsA("LayerCollector") then
			if d.Enabled then
				d.Enabled = false
				table.insert(hidden, d)
			end
		end
	end
	S.lobbyHidden = hidden
end

local function showLobby()
	for _, d in ipairs(S.lobbyHidden or {}) do
		-- Puede haber desaparecido mientras editabas (el servidor rehace el
		-- podio cada 5 minutos): pcall y a otra cosa.
		pcall(function()
			if d:IsA("BasePart") then
				d.LocalTransparencyModifier = 0
			else
				d.Enabled = true
			end
		end)
	end
	S.lobbyHidden = nil
end

----------------------------------------------------------------------
-- Abrir, seguir a la camara, cerrar
----------------------------------------------------------------------

function Workshop.open()
	Workshop.close()
	local folder = Instance.new("Folder")
	folder.Name = "EditorWorkshop"
	folder.Parent = workspace
	S.canvas = folder
	S.canvasTiles = {}
	S.canvasAt = nil
	buildWeather()
	hideLobby()
	Workshop.applyLook()
end

-- Cada frame, con el punto que mira la camara. Lo barato primero: si no ha
-- cambiado de baldosa, no hay nada que hacer.
function Workshop.update(target)
	if not S.canvas then
		return
	end
	if S.weatherPart then
		S.weatherPart.Position = target + Vector3.new(0, 70, 0)
		if S.weatherEmitter then
			-- La cortina de copos abarca lo que se ve: con la camara lejos,
			-- mas ancha, para que no se note de donde salen.
			local span = math.clamp((S.cam and S.cam.distance or 70) * 2, 80, 600)
			S.weatherPart.Size = Vector3.new(span, 4, span)
		end
	end
	if S.showCanvas == false then
		if next(S.canvasTiles) then
			for key, part in pairs(S.canvasTiles) do
				part:Destroy()
				S.canvasTiles[key] = nil
			end
			S.canvasAt = nil
		end
		return
	end
	local cx = math.floor(target.X / TILE)
	local cz = math.floor(target.Z / TILE)
	local at = S.canvasAt
	if at and at[1] == cx and at[2] == cz then
		return
	end
	S.canvasAt = { cx, cz }
	fill(cx, cz)
end

function Workshop.close()
	if not S then
		return
	end
	if S.canvas then
		S.canvas:Destroy()
	end
	S.canvas = nil
	S.canvasTiles = nil
	S.canvasAt = nil
	S.weatherPart = nil
	S.weatherEmitter = nil
	showLobby()
end

Workshop.TILE = TILE
Workshop.RINGS = RINGS
Workshop.CANVAS_Y = CANVAS_Y
Workshop.fadeFor = fadeFor

return Workshop
