--[[
	GameCamera
	La camara del juego: donde se pone respecto a la cabeza de la linea y
	hacia donde mira. Es la unica copia de esa formula; la usan LineClient
	(cada frame), el editor ("Cam. juego", claves de camara) y el plugin
	(cursor de tiempo, claves), para que lo que se ve al construir sea
	exactamente lo que vera quien juegue.

	La camara no apunta a la cabeza sino a un punto POR DELANTE de ella,
	sobre la diagonal que sigue el camino. Asi la linea queda abajo en
	pantalla y el espacio se gasta mostrando lo que viene.
]]

local Config = require(script.Parent.Config)
local World = require(script.Parent.World)
local Stage = require(script.Parent.Stage)

local GameCamera = {}

-- La diagonal por la que avanza el camino (+X y +Z alternados).
GameCamera.LOOK_DIR = Vector3.new(1, 0, 1).Unit

-- Valores base de un nivel: en un campo la camara va mas alta.
function GameCamera.base(level)
	local offset = (level and World.isField(level)) and Config.fieldCameraOffset or Config.cameraOffset
	return offset, Config.cameraLookAhead, Config.cameraFov
end

--[[
	offset, lookAhead y fov en el segundo t. Las claves de camara del
	escenario (stage.cameraKeys, ver Stage) mandan sobre los valores base.
	stage puede ser nil.
]]
function GameCamera.params(level, stage, t)
	local offset, lookAhead, fov = GameCamera.base(level)
	if stage and #stage.cameraKeys > 0 then
		offset, lookAhead, fov = Stage.camera(stage, t, offset, lookAhead, fov)
	end
	return offset, lookAhead, fov
end

-- Donde va la camara mirando a una cabeza con esos parametros.
function GameCamera.frame(head, offset, lookAhead)
	return CFrame.lookAt(head + offset, head + GameCamera.LOOK_DIR * lookAhead)
end

-- Todo junto: la camara del juego en t con la cabeza en head.
function GameCamera.at(level, stage, t, head)
	local offset, lookAhead, fov = GameCamera.params(level, stage, t)
	return GameCamera.frame(head, offset, lookAhead), fov
end

return GameCamera
