--[[
	FreeCamera
	La camara libre del editor (orbita, distancia, encuadrar el nivel) y
	el raycast del mouse sobre la capa y el escenario.

	Parte del editor (ver Editor/init.luau).
]]

local UserInputService = game:GetService("UserInputService")
local camera = workspace.CurrentCamera

local Common = require(script.Parent:WaitForChild("Common"))
local DOCK_H = Common.DOCK_H
local MARGIN = Common.MARGIN
local MAX_ZOOM = Common.MAX_ZOOM
local TIMELINE_H = Common.TIMELINE_H
local TOP_H = Common.TOP_H

local FreeCamera = {}

-- El estado del editor abierto (nil si esta cerrado); lo pone init.
local S = nil
function FreeCamera.bind(state)
	S = state
end

----------------------------------------------------------------------
-- Camara libre
----------------------------------------------------------------------

--[[
	La interfaz tapa franjas de la pantalla (la barra de arriba, y abajo la
	linea de tiempo con el dock). El centro OPTICO no es el centro de la
	pantalla, sino el del hueco que queda: la camara se desplaza hacia
	arriba lo que haga falta para que lo que miras caiga en ese hueco y no
	detras del dock.
]]
local function blockedPixels()
	-- Las medidas son de la interfaz sin escalar; en pantallas pequenas la
	-- interfaz se encoge (UIScale, ver Interface) y lo que tapa tambien.
	local scale = S.uiScale or 1
	local top = (MARGIN * 2 + TOP_H) * scale
	local bottom = (S.dockHidden and (MARGIN + TIMELINE_H + 6) or (MARGIN + DOCK_H + 6 + TIMELINE_H)) * scale
	return top, bottom
end

local function cameraCFrame()
	local c = S.cam
	local offset = Vector3.new(
		math.cos(c.pitch) * math.sin(c.yaw),
		math.sin(c.pitch),
		math.cos(c.pitch) * math.cos(c.yaw)
	) * c.distance
	local cf = CFrame.lookAt(c.target + offset, c.target)
	-- Cuantos studs mide un pixel a esta distancia, con este campo de vision.
	local height = camera.ViewportSize.Y
	local top, bottom = blockedPixels()
	local studsPerPixel = (2 * c.distance * math.tan(math.rad(camera.FieldOfView / 2))) / math.max(height, 1)
	local shift = ((bottom - top) / 2) * studsPerPixel
	return cf + cf.UpVector * shift
end

local function focusOn(position)
	S.cam.target = position
end

-- Encuadra todo el nivel: el centro de la ruta, y la distancia justa para
-- que quepa de largo en el hueco visible.
local function frameLevel()
	local corners = S.corners
	if not corners or not corners[1] then
		return
	end
	-- PathBuilder numera las esquinas desde 1; la ruta empieza en el origen.
	local min, max = Vector3.zero, Vector3.zero
	for _, p in ipairs(corners) do
		min = Vector3.new(math.min(min.X, p.X), 0, math.min(min.Z, p.Z))
		max = Vector3.new(math.max(max.X, p.X), 0, math.max(max.Z, p.Z))
	end
	S.cam.target = (min + max) / 2 + Vector3.new(0, S.surface or 0, 0)
	-- Para que algo de tamano `span` quepa de alto con este campo de vision
	-- hace falta span/2 / tan(fov/2); y como la interfaz tapa parte de la
	-- pantalla, se divide por la fraccion que queda libre.
	local span = math.max((max - min).Magnitude, 20)
	local top, bottom = blockedPixels()
	local free = math.max(camera.ViewportSize.Y - top - bottom, 60) / math.max(camera.ViewportSize.Y, 1)
	local fit = (span / 2) / math.tan(math.rad(camera.FieldOfView / 2))
	S.cam.distance = math.clamp(fit / math.max(free, 0.25), 20, MAX_ZOOM)
end

----------------------------------------------------------------------
-- Raycast: donde apunta el mouse
----------------------------------------------------------------------

-- at: un punto de la pantalla en las mismas coordenadas que
-- GetMouseLocation (las de un dedo las convierte Input). Sin at, el raton.
local function mouseRay(at)
	local pos = at or UserInputService:GetMouseLocation()
	return camera:ViewportPointToRay(pos.X, pos.Y)
end

-- Punto sobre el plano de la capa, y la pieza (del escenario) bajo el
-- mouse (o bajo `at`) si la hay.
local function pick(at)
	local ray = mouseRay(at)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { S.scene }
	local hit = workspace:Raycast(ray.Origin, ray.Direction * 3000, params)

	local planeY = S.layer
	local t = (planeY - ray.Origin.Y) / ray.Direction.Y
	local onPlane = nil
	if ray.Direction.Y ~= 0 and t > 0 then
		onPlane = ray.Origin + ray.Direction * t
	end
	return onPlane, hit
end

FreeCamera.blockedPixels = blockedPixels
FreeCamera.cameraCFrame = cameraCFrame
FreeCamera.focusOn = focusOn
FreeCamera.frameLevel = frameLevel
FreeCamera.mouseRay = mouseRay
FreeCamera.pick = pick

return FreeCamera
