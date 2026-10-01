--[[
	Track
	Donde esta la linea, siguiendo la RUTA del nivel, en el segundo t.

	Es la unica copia de esa respuesta. La usan el editor (marcador de la
	linea de tiempo, "Cam. juego", tomar la vista) y el plugin (cursor,
	claves), y es la misma regla que dibuja PathBuilder: tramos por tiempo
	x velocidad, alternando direccion en cada giro. Si dos sitios calculan
	esto por su cuenta y divergen, el editor miente sobre lo que vera quien
	juegue.

	El juego en si no la usa para mover la linea: ahi la cabeza sigue los
	giros REALES del jugador, no los de la ruta.
]]

local Config = require(script.Parent.Config)
local World = require(script.Parent.World)

local Track = {}

-- La ruta de unos instantes de giro: se calcula una vez y se consulta cada
-- frame. corners[0] es el origen (ver World.corners).
function Track.of(times, speed, spins)
	return {
		times = times,
		speed = speed,
		-- El sentido de cada giro (ver World.directionFor). Sin el, la
		-- ruta alterna como siempre.
		spins = spins,
		corners = World.corners(times, speed, spins),
	}
end

--[[
	Posicion (a ras de suelo, y = 0) y direccion de la linea en t. Despues
	del ultimo giro sigue recta por el tramo final. Devuelve tambien el
	numero de tramo (el giro que viene).
]]
function Track.positionAt(track, t)
	local times = track.times
	local i = 1
	while i <= #times and t >= times[i] do
		i += 1
	end
	local dir = World.directionFor(i, track.spins)
	local since = (i > 1) and times[i - 1] or 0
	return track.corners[i - 1] + dir * track.speed * math.max(t - since, 0), dir, i
end

-- La cabeza de la linea a la altura a la que la pone el juego (la que
-- sigue la camara).
function Track.head(pos)
	return Vector3.new(pos.X, Config.lineHeight / 2, pos.Z)
end

function Track.headAt(track, t)
	return Track.head((Track.positionAt(track, t)))
end

return Track
