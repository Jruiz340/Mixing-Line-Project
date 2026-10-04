--[[
	GameCamera
	La camara del juego: donde se pone respecto a la cabeza de la linea y
	hacia donde mira. Es la unica copia de esa formula; la usan LineClient
	(cada frame), el editor ("Cam. juego", claves de camara) y el plugin
	(cursor de tiempo, claves), para que lo que se ve al construir sea
	exactamente lo que vera quien juegue.

	La camara no apunta a la cabeza sino a un punto POR DELANTE de ella,
	sobre la diagonal por la que va la linea. Asi la linea queda abajo en
	pantalla y el espacio se gasta mostrando lo que viene.

	LA DIAGONAL SIGUE A LA LINEA. Antes la diagonal era fija (+X y +Z), porque
	el camino siempre iba hacia ahi. Ahora la linea puede ir hacia cualquier
	lado (la salida mira a donde quiera el autor, y un trigger puede girar dos
	veces al mismo lado), y con la diagonal fija, yendo hacia -X la linea se
	salia de la pantalla por detras de la camara. La diagonal es la de las dos
	direcciones entre las que va y viene la linea: hacia donde va, y hacia
	donde la mandara el proximo toque (ver GameCamera.diagonal). Con toques
	normales esas dos son siempre las mismas, asi que la camara no se mueve;
	solo cuando un trigger rompe el zigzag, la camara gira (suave, porque el
	juego la suaviza) para seguir viendo lo que viene.
]]

local Config = require(script.Parent.Config)
local Stage = require(script.Parent.Stage)
local Run = require(script.Parent.Run)

local GameCamera = {}

-- La diagonal de siempre (+X y +Z alternados): la de una salida hacia +X.
GameCamera.LOOK_DIR = Vector3.new(1, 0, 1).Unit

-- Valores base de un nivel.
function GameCamera.base(_level)
	return Config.cameraOffset, Config.cameraLookAhead, Config.cameraFov
end

--[[
	La diagonal por la que va la linea: entre `dir` (hacia donde va) y hacia
	donde la mandara el proximo toque (`side`, ver Run.new).
]]
function GameCamera.diagonal(dir, side)
	if not dir then
		return GameCamera.LOOK_DIR
	end
	return (dir + Run.rotate(dir, side or 1)).Unit
end

-- Gira un vector alrededor del eje Y lo que haya del LOOK_DIR de siempre a
-- `look`. Asi el offset de la camara (pensado para la diagonal de siempre)
-- sigue estando DETRAS de la linea cuando la diagonal gira.
local function angle(v)
	return math.atan2(v.X, v.Z)
end

local function turnLike(offset, look)
	local a = angle(look) - angle(GameCamera.LOOK_DIR)
	if math.abs(a) < 1e-6 then
		return offset
	end
	local c, s = math.cos(a), math.sin(a)
	return Vector3.new(offset.X * c + offset.Z * s, offset.Y, offset.Z * c - offset.X * s)
end
GameCamera.turnLike = turnLike

--[[
	offset, lookAhead y fov en el segundo t. Las claves de camara del
	escenario (stage.cameraKeys, ver Stage) mandan sobre los valores base.
	stage puede ser nil.
]]
function GameCamera.params(level, stage, t)
	local offset, lookAhead, fov = GameCamera.base(level)
	local roll, shake = 0, 0
	if stage and #stage.cameraKeys > 0 then
		offset, lookAhead, fov, roll, shake = Stage.camera(stage, t, offset, lookAhead, fov)
	end
	return offset, lookAhead, fov, roll, shake
end

-- Donde va la camara mirando a una cabeza con esos parametros (roll:
-- grados de inclinacion, opcional; look: la diagonal, por defecto la de
-- siempre).
function GameCamera.frame(head, offset, lookAhead, roll, look)
	look = look or GameCamera.LOOK_DIR
	local cf = CFrame.lookAt(head + turnLike(offset, look), head + look * lookAhead)
	if roll and roll ~= 0 then
		cf *= CFrame.Angles(0, 0, math.rad(roll))
	end
	return cf
end

--[[
	El temblor de una clave de camara en t: un desplazamiento que sale del
	tiempo (ruido de Perlin), no del azar, asi que se ve igual en cada
	intento y en el editor. amount en studs; 0 = nada.
]]
function GameCamera.shakeAt(t, amount)
	if not amount or amount <= 0 then
		return CFrame.identity
	end
	return CFrame.new(math.noise(t * 11, 0.31) * amount, math.noise(t * 11, 7.17) * amount, 0)
end

-- Todo junto: la camara del juego en t con la cabeza en head y la diagonal
-- `look` (ver GameCamera.diagonal).
function GameCamera.at(level, stage, t, head, look)
	local offset, lookAhead, fov, roll, shake = GameCamera.params(level, stage, t)
	return GameCamera.frame(head, offset, lookAhead, roll, look) * GameCamera.shakeAt(t, shake), fov
end

return GameCamera
