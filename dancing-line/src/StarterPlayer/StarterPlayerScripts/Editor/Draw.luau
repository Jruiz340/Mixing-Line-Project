--[[
	Draw
	PINTAR EL CAMINO: trazar la ruta a mano, en el mundo, en vez de marcar
	solo segundos en la linea de tiempo.

	La idea: un nivel nuevo es un lienzo en blanco. Haces clic donde
	quieres que la linea doble y la ruta va creciendo clic a clic. De cada
	punto salen dos cosas:

	  - CUANDO dobla: la linea va a velocidad fija, asi que la longitud del
	    tramo ES el tiempo (t = t anterior + largo / velocidad).
	  - HACIA DONDE sigue: al lado del eje donde cayo el clic (ver los
	    giros libres en World.directionFor).

	Por eso no hace falta elegir "izquierda o derecha" a mano: se deduce de
	donde pinchas, que es como lo piensa quien dibuja.

	Aqui solo vive el calculo, sin interfaz ni instancias, para poder
	probarlo entero (ver Tests/EditorDraw.spec).
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local World = require(Modules:WaitForChild("World"))

local Draw = {}

-- Un tramo mas corto que esto no es un giro, es un temblor de la mano.
Draw.MIN_LENGTH = 4

--[[
	Donde esta la punta de la ruta: la ultima esquina, el segundo de ese
	ultimo giro y hacia donde sigue la linea desde ahi.
]]
function Draw.head(times, speed, spins)
	local corners = World.corners(times, speed, spins)
	local n = #times
	return corners[n] or Vector3.zero, times[n] or 0, World.directionFor(n + 1, spins)
end

--[[
	El giro que sale de pinchar en `point`:
	  { t = segundo del giro, spin = hacia donde sigue, at = la esquina }
	o nil y el motivo si ese punto no vale.
]]
function Draw.turnAt(times, speed, spins, point, minLength)
	minLength = minLength or Draw.MIN_LENGTH
	if typeof(point) ~= "Vector3" or typeof(speed) ~= "number" or speed <= 0 then
		return nil, "sin sitio"
	end
	local corner, lastTime, dir = Draw.head(times, speed, spins)
	local delta = point - corner

	-- Cuanto avanza por el eje por el que ya va la linea.
	local along = delta.X * dir.X + delta.Z * dir.Z
	if along < minLength then
		return nil, "hacia atrás o demasiado corto"
	end

	-- A que lado del eje cayo el clic: eso decide por donde sigue.
	local perp = Vector3.new(-dir.Z, 0, dir.X)
	local lateral = delta.X * perp.X + delta.Z * perp.Z

	return {
		t = lastTime + along / speed,
		spin = (lateral >= 0) and 1 or -1,
		at = corner + dir * along,
	}
end

--[[
	Que giro hay pinchado en `point` (el indice), o nil. Sirve para
	corregir: pinchar sobre una esquina que quedo mal la quita, sin tener
	que deshacer todo lo pintado despues.
]]
function Draw.cornerAt(times, speed, spins, point, radius)
	radius = radius or 6
	if typeof(point) ~= "Vector3" then
		return nil
	end
	local corners = World.corners(times, speed, spins)
	local best, bestDistance = nil, radius
	for i = 1, #times do
		local c = corners[i]
		local d = math.sqrt((c.X - point.X) ^ 2 + (c.Z - point.Z) ^ 2)
		if d <= bestDistance then
			best, bestDistance = i, d
		end
	end
	return best
end

--[[
	Quita el giro `index` (y su sentido), dejando el resto del camino.
]]
function Draw.removeAt(times, spins, index)
	if not times[index] then
		return times, spins
	end
	local nuevosTimes = table.clone(times)
	table.remove(nuevosTimes, index)
	if not spins then
		return nuevosTimes, nil
	end
	local lista = table.clone(spins)
	table.remove(lista, index)
	local recortada, distinto = {}, false
	for i = 1, #nuevosTimes do
		local porDefecto = (i % 2 == 1) and 1 or -1
		recortada[i] = lista[i] or porDefecto
		if recortada[i] ~= porDefecto then
			distinto = true
		end
	end
	return nuevosTimes, distinto and recortada or nil
end

--[[
	Anade ese giro a la ruta: devuelve las listas nuevas (no toca las que
	se le pasan). `spins` solo se materializa si hace falta.
]]
function Draw.append(times, spins, turn)
	local nuevosTimes = table.clone(times)
	table.insert(nuevosTimes, turn.t)

	local n = #nuevosTimes
	local nuevosSpins = {}
	local distinto = false
	for i = 1, n do
		local porDefecto = (i % 2 == 1) and 1 or -1
		local s = (i == n) and turn.spin or ((spins and spins[i]) or porDefecto)
		nuevosSpins[i] = s
		if s ~= porDefecto then
			distinto = true
		end
	end
	-- Si todo coincide con la alternancia de siempre, no se guarda lista.
	return nuevosTimes, distinto and nuevosSpins or nil
end

--[[
	Quita el ultimo giro (deshacer mientras se dibuja).
]]
function Draw.pop(times, spins)
	if #times == 0 then
		return times, spins
	end
	local nuevosTimes = table.clone(times)
	table.remove(nuevosTimes)
	if not spins then
		return nuevosTimes, nil
	end
	local nuevosSpins, distinto = {}, false
	for i = 1, #nuevosTimes do
		local porDefecto = (i % 2 == 1) and 1 or -1
		nuevosSpins[i] = spins[i] or porDefecto
		if nuevosSpins[i] ~= porDefecto then
			distinto = true
		end
	end
	return nuevosTimes, distinto and nuevosSpins or nil
end

return Draw
