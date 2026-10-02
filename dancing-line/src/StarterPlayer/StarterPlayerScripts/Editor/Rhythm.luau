--[[
	Rhythm
	La pestana Ritmo (E1): el nivel nace de la cancion. Marcar giros
	tocando al ritmo (con la cancion sonando o en el cursor), quitarlos,
	moverlos, cuantizarlos; el tempo (BPM, desfase del primer golpe, studs
	por beat), tap tempo y metronomo.

	Dos mitades:
	  - funciones puras sobre una lista de giros (insert, nearest, move,
	    quantize, tap...): no tocan el editor y tienen pruebas;
	  - acciones del editor (mark, removeNear, setTempo...): cambian
	    S.data y la ruta, y hacen su paso de historial con el ritmo
	    (History.snapshot({}, true)).

	Marcar mientras suena no redibuja la ruta en cada toque (es caro): se
	redibuja al parar la cancion. Toda una sesion de marcado con la cancion
	sonando es UN paso de deshacer.

	Parte del editor (ver Editor/init.luau).
]]

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Chart = require(Modules:WaitForChild("Chart"))
local LevelData = require(Modules:WaitForChild("LevelData"))
local Review = require(Modules:WaitForChild("Review"))

local Scene = require(script.Parent:WaitForChild("Scene"))
local Timeline = require(script.Parent:WaitForChild("Timeline"))
local History = require(script.Parent:WaitForChild("History"))
local Draw = require(script.Parent:WaitForChild("Draw"))
local buildRoute = Scene.buildRoute
local applyFog = Timeline.applyFog
local snapshot = History.snapshot

local Rhythm = {}

-- El estado del editor abierto (nil si esta cerrado); lo pone init.
local S = nil
function Rhythm.bind(state)
	S = state
end

-- Dos giros a menos de esto son un doble toque, no dos giros.
Rhythm.MIN_GAP = 0.05
-- Giros mas juntos que esto se avisan: dificiles de tocar (la regla es de Review).
Rhythm.CROWDED = Review.CROWDED
-- Cuantizar: 0 = no; 1 = al beat; 2 = medio beat; 4 = cuarto.
Rhythm.SUBDIVISIONS = { 0, 1, 2, 4 }
-- Cuanto lejos del cursor (s) se busca el giro "de aqui".
Rhythm.NEAR = 0.3
-- Tap tempo: una pausa mas larga empieza una medicion nueva.
Rhythm.TAP_RESET = 2
Rhythm.TAP_MIN = 4

----------------------------------------------------------------------
-- Funciones puras
----------------------------------------------------------------------

function Rhythm.beatLength(bpm)
	bpm = tonumber(bpm)
	return (bpm and bpm > 0) and 60 / bpm or nil
end

-- Pega t a la subdivision del beat mas cercana (contando desde offset).
function Rhythm.quantize(t, bpm, offset, subdivision)
	local beat = Rhythm.beatLength(bpm)
	if not beat or not subdivision or subdivision <= 0 then
		return t
	end
	local step = beat / subdivision
	offset = offset or 0
	return offset + math.floor((t - offset) / step + 0.5) * step
end

-- Mete t en su sitio (la lista siempre creciente). nil si cae encima de
-- otro giro (a menos de minGap) o no es un segundo valido.
function Rhythm.insert(turns, t, minGap)
	minGap = minGap or Rhythm.MIN_GAP
	if typeof(t) ~= "number" or t ~= t or t <= 0 then
		return nil
	end
	local i = 1
	while i <= #turns and turns[i] < t do
		i += 1
	end
	if (turns[i - 1] and t - turns[i - 1] < minGap) or (turns[i] and turns[i] - t < minGap) then
		return nil
	end
	table.insert(turns, i, t)
	return i
end

-- El giro mas cercano a t (indice), si esta a menos de maxDistance.
--[[
	Detectar golpes: de una lista de muestras { t, loudness } (el volumen
	de la cancion mientras suena, Sound.PlaybackLoudness) saca los
	instantes donde algo GOLPEA: el volumen salta por encima de su media
	reciente (window segundos) por un factor, y no hubo otro golpe en
	minGap. Pura y con pruebas; el editor le da las muestras.
]]
function Rhythm.detectOnsets(samples, factor, window, minGap)
	factor = factor or 1.35
	window = window or 1.0
	minGap = minGap or 0.28
	local out = {}
	local sum, first = 0, 1
	local last = -math.huge
	local previous = 0
	for i, sample in ipairs(samples) do
		local t, v = sample[1], sample[2]
		-- Media de la ventana anterior (sin la muestra actual).
		while first < i and samples[first][1] < t - window do
			sum -= samples[first][2]
			first += 1
		end
		local count = i - first
		local mean = count > 0 and sum / count or v
		if count >= 4 and v > mean * factor and v > previous and v > 5 and t - last >= minGap then
			table.insert(out, t)
			last = t
		end
		sum += v
		previous = v
	end
	return out
end

function Rhythm.nearest(turns, t, maxDistance)
	local best, bestDistance = nil, math.huge
	for i, turn in ipairs(turns) do
		local d = math.abs(turn - t)
		if d < bestDistance then
			best, bestDistance = i, d
		end
	end
	if best and bestDistance <= (maxDistance or math.huge) then
		return best
	end
	return nil
end

--[[
	EL SENTIDO DE CADA GIRO (giros libres).

	Por defecto la linea alterna: un giro a un lado, el siguiente al otro.
	Eso es `defaultSpin` y es lo que pasa cuando el nivel no dice nada
	(`spins` = nil), igual que siempre. Marcando un giro "al mismo lado"
	que el anterior, la linea puede volver sobre si misma en vez de avanzar
	siempre en diagonal.

	La lista solo existe cuando dice algo distinto de la alternancia; si
	coincide entera, se guarda nil y el nivel queda como los de siempre
	(ver LevelData.sanitize).
]]
function Rhythm.defaultSpin(index)
	return (index % 2 == 1) and 1 or -1
end

-- La lista completa de sentidos para `count` giros, rellenando lo que
-- falte con la alternancia.
function Rhythm.spinList(spins, count)
	local out = {}
	for i = 1, count do
		local s = spins and spins[i]
		out[i] = (s == 1 or s == -1) and s or Rhythm.defaultSpin(i)
	end
	return out
end

-- nil si la lista es exactamente la alternancia de siempre.
function Rhythm.spinsOrNil(list)
	for i, s in ipairs(list) do
		if s ~= Rhythm.defaultSpin(i) then
			return list
		end
	end
	return nil
end

-- Cambia de lado el giro `index`.
function Rhythm.flipSpin(spins, index, count)
	local list = Rhythm.spinList(spins, count)
	if not list[index] then
		return spins
	end
	list[index] = -list[index]
	return Rhythm.spinsOrNil(list)
end

-- Al meter un giro nuevo en medio, los sentidos se corren con el.
function Rhythm.spinsInsert(spins, index, count)
	if not spins then
		return nil
	end
	local list = Rhythm.spinList(spins, math.max(count - 1, 0))
	table.insert(list, index, Rhythm.defaultSpin(index))
	return Rhythm.spinsOrNil(list)
end

-- Y al quitarlo, se quita el suyo.
function Rhythm.spinsRemove(spins, index, count)
	if not spins then
		return nil
	end
	local list = Rhythm.spinList(spins, count + 1)
	table.remove(list, index)
	return Rhythm.spinsOrNil(list)
end

-- Mueve el giro index a t sin saltarse a sus vecinos. false si no cabe.
function Rhythm.move(turns, index, t, minGap)
	minGap = minGap or Rhythm.MIN_GAP
	if not turns[index] or typeof(t) ~= "number" or t ~= t then
		return false
	end
	local low = (turns[index - 1] or 0) + minGap
	local high = turns[index + 1] and (turns[index + 1] - minGap) or math.huge
	if t < low or t > high then
		return false
	end
	turns[index] = t
	return true
end

-- Todos los giros cuantizados; los que caen encima de otro se funden.
-- Devuelve la lista nueva y cuantos se fundieron.
function Rhythm.quantizeAll(turns, bpm, offset, subdivision, minGap)
	local out = {}
	local merged = 0
	for _, t in ipairs(turns) do
		local q = Rhythm.quantize(t, bpm, offset, subdivision)
		if not Rhythm.insert(out, q, minGap) then
			merged += 1
		end
	end
	return out, merged
end

-- Tap tempo: anota un toque en `taps` (a `now` segundos) y devuelve el
-- bpm medido con la mediana de los intervalos (un toque torpe no lo
-- tuerce), o nil si aun faltan toques.
function Rhythm.tap(taps, now)
	if #taps > 0 and now - taps[#taps] > Rhythm.TAP_RESET then
		table.clear(taps)
	end
	table.insert(taps, now)
	if #taps < Rhythm.TAP_MIN then
		return nil
	end
	local gaps = {}
	for i = 2, #taps do
		table.insert(gaps, taps[i] - taps[i - 1])
	end
	table.sort(gaps)
	local mid = #gaps / 2
	local median = (#gaps % 2 == 1) and gaps[math.ceil(mid)] or (gaps[mid] + gaps[mid + 1]) / 2
	if median <= 0 then
		return nil
	end
	return 60 / median
end

-- Los segundos de cada beat hasta duration (como mucho `cap`).
function Rhythm.beats(duration, bpm, offset, cap)
	local beat = Rhythm.beatLength(bpm)
	local out = {}
	if not beat then
		return out
	end
	local t = offset or 0
	while t < 0 do
		t += beat
	end
	cap = cap or 4000
	while t <= duration and #out < cap do
		table.insert(out, t)
		t += beat
	end
	return out
end

--[[
	Los giros que llegan demasiado pronto tras el anterior (indices). La
	regla y el numero viven en Review, que es quien revisa el nivel entero:
	tenerlos en dos sitios era pedir que un dia dijeran cosas distintas.
]]
Rhythm.crowded = Review.crowded

----------------------------------------------------------------------
-- Acciones del editor
----------------------------------------------------------------------

local function changed()
	if S.onRhythmChanged then
		S.onRhythmChanged()
	end
end

-- Vuelve a dibujar la ruta con los giros de ahora.
local function rebuild()
	S.routeStale = false
	buildRoute()
	applyFog()
	changed()
end

local function subdivision()
	return S.rhythmSub or 0
end

--[[
	PINTAR EL CAMINO (modo Camino). Cada clic en el suelo es la siguiente
	esquina: el largo del tramo da el segundo del giro y el lado del clic
	decide por donde sigue (ver Editor/Draw). Vive aqui porque lo que
	cambia es la lista de giros, igual que en Ritmo.
]]
local function drawAt(point)
	local speed = Chart.speed(LevelData.toLevel(S.data, S.id))

	--[[
		Pinchar SOBRE una esquina que quedo mal la quita. Asi se corrige el
		camino sin deshacer todo lo pintado despues, que era lo unico que
		habia antes.
	]]
	local existente = Draw.cornerAt(S.data.turns, speed, S.data.spins, point)
	if existente then
		snapshot({}, true)
		S.data.turns, S.data.spins = Draw.removeAt(S.data.turns, S.data.spins, existente)
		S.dirty = true
		rebuild()
		S.status(string.format("Giro %d quitado.", existente), "inkSoft")
		return true
	end

	local turn, why = Draw.turnAt(S.data.turns, speed, S.data.spins, point)
	if not turn then
		S.status("Ahí no: " .. (why or "no vale") .. ". Pincha más adelante en la dirección de la línea.", "inkSoft")
		return false
	end
	snapshot({}, true)
	S.data.turns, S.data.spins = Draw.append(S.data.turns, S.data.spins, turn)
	S.dirty = true
	rebuild()
	S.status(string.format("Giro %d en el segundo %.2f.", #S.data.turns, turn.t), "inkSoft")
	return true
end

local function drawPop()
	if #S.data.turns == 0 then
		S.status("El camino ya está en blanco.", "inkSoft")
		return false
	end
	snapshot({}, true)
	S.data.turns, S.data.spins = Draw.pop(S.data.turns, S.data.spins)
	S.dirty = true
	rebuild()
	return true
end

local function drawClear()
	if #S.data.turns == 0 then
		return false
	end
	snapshot({}, true)
	S.data.turns, S.data.spins = {}, nil
	S.dirty = true
	rebuild()
	S.status("Camino en blanco.", "inkSoft")
	return true
end

-- El segundo del cursor, cuantizado si toca.
local function cursorTime()
	local meta = S.data.meta
	return Rhythm.quantize(S.time, meta.bpm, meta.firstBeatOffset, subdivision())
end

-- Marca un giro en el segundo de ahora. Con la cancion sonando, toda la
-- sesion es un paso de historial y la ruta espera a que pare.
local function mark()
	local t = cursorTime()
	if S.playing then
		if not S.markSession then
			snapshot({}, true)
			S.markSession = true
		end
	else
		snapshot({}, true)
	end
	local index = Rhythm.insert(S.data.turns, t)
	if not index then
		return nil
	end
	-- Si el nivel lleva sentidos propios, se corren con el giro nuevo.
	S.data.spins = Rhythm.spinsInsert(S.data.spins, index, #S.data.turns)
	S.dirty = true
	if S.playing then
		S.routeStale = true
		changed()
	else
		rebuild()
	end
	return index
end

--[[
	Marcas de golpe (K): un segundo de la musica que NO es un giro, para
	atar animaciones o efectos a un golpe sin que la linea gire. Se ven
	en la linea de tiempo (doradas) y Ctrl + , . salta entre ellas. Se
	guardan en meta.beats; Shift+K quita la mas cercana.
]]
local function markBeat()
	local t = cursorTime()
	local beats = S.data.meta.beats or {}
	for _, b in ipairs(beats) do
		if math.abs(b - t) < Rhythm.MIN_GAP then
			return false
		end
	end
	snapshot({}, true)
	table.insert(beats, t)
	table.sort(beats)
	S.data.meta.beats = beats
	S.dirty = true
	changed()
	return true
end

local function removeBeat()
	local beats = S.data.meta.beats or {}
	local index = Rhythm.nearest(beats, S.time, Rhythm.NEAR)
	if not index then
		return false
	end
	snapshot({}, true)
	table.remove(beats, index)
	S.data.meta.beats = #beats > 0 and beats or nil
	S.dirty = true
	changed()
	return true
end

-- El segundo de la marca de golpe anterior (-1) o siguiente (+1), o nil.
local function beatNeighbor(direction)
	local found = nil
	for _, b in ipairs(S.data.meta.beats or {}) do
		if direction > 0 and b > S.time + 0.01 then
			return b
		elseif direction < 0 and b < S.time - 0.01 then
			found = b
		end
	end
	return found
end

-- Quita el giro mas cercano al cursor (si hay uno cerca).
local function removeNear()
	local index = Rhythm.nearest(S.data.turns, S.time, Rhythm.NEAR)
	if not index then
		return false
	end
	snapshot({}, true)
	table.remove(S.data.turns, index)
	S.data.spins = Rhythm.spinsRemove(S.data.spins, index, #S.data.turns)
	rebuild()
	return true
end

--[[
	Cambiar de lado un giro (giros libres). Normalmente la linea alterna:
	si un giro va a un lado, el siguiente va al otro. Con esto, el giro
	mas cercano al cursor dobla al MISMO lado que el anterior, y la ruta
	deja de avanzar siempre en diagonal: puede volver sobre si misma,
	hacer eses, rodear algo.
]]
local function flipTurn()
	local index = Rhythm.nearest(S.data.turns, S.time, Rhythm.NEAR)
	if not index then
		return false
	end
	snapshot({}, true)
	S.data.spins = Rhythm.flipSpin(S.data.spins, index, #S.data.turns)
	S.dirty = true
	rebuild()
	return true
end

-- Lleva el giro mas cercano al cursor un poco antes o despues (delta s)
-- y el cursor con el.
local function nudgeNear(delta)
	local index = Rhythm.nearest(S.data.turns, S.time, Rhythm.NEAR)
	if not index then
		return false
	end
	snapshot({}, true)
	local t = S.data.turns[index] + delta
	if not Rhythm.move(S.data.turns, index, t) then
		return false
	end
	S.time = t
	rebuild()
	return true
end

local function quantizeAll()
	local meta = S.data.meta
	local sub = subdivision() > 0 and subdivision() or 2
	snapshot({}, true)
	local list, merged = Rhythm.quantizeAll(S.data.turns, meta.bpm, meta.firstBeatOffset, sub)
	S.data.turns = list
	rebuild()
	return merged
end

local function clearAll()
	if #S.data.turns == 0 then
		return
	end
	snapshot({}, true)
	S.data.turns = {}
	rebuild()
end

-- bpm, firstBeatOffset o studsPerBeat, con sus limites (los de sanitize).
local LIMITS = { bpm = { 20, 400 }, firstBeatOffset = { -10, 60 }, studsPerBeat = { 1, 40 } }
local function setTempo(key, value)
	local range = LIMITS[key]
	if not range or typeof(value) ~= "number" or value ~= value then
		return false
	end
	value = math.clamp(value, range[1], range[2])
	if S.data.meta[key] == value then
		return false
	end
	snapshot({}, true)
	S.data.meta[key] = value
	rebuild()
	return true
end

--[[
	MAPA LIBRE (meta.freeform).

	Un nivel normal es un pasillo: la cinta del camino ES el suelo, y fuera
	de ella se cae. En mapa libre esa cinta deja de existir para quien juega
	(no se dibuja y no cuenta como suelo): el suelo son las piezas marcadas
	"Suelo", asi que caben explanadas anchas, islas, o un nivel de solo
	pilares. El camino sigue mandando por donde va la linea y en que segundo
	dobla; lo que cambia es que ya no regala terreno.

	Dentro del editor la cinta se ve siempre, translucida: es el plano de
	trabajo. Ver PathBuilder.build, World.walkable y Scenery.build.
]]
local function setFreeform(on)
	on = on == true
	if (S.data.meta.freeform == true) == on then
		return false
	end
	snapshot({}, true)
	S.data.meta.freeform = on or nil
	rebuild()
	return true
end

--[[
	La cancion del nivel. Se pega el numero del audio de Roblox (o el
	enlace, o "rbxassetid://..."): solo se guardan sus digitos, como en
	LevelData.sanitize. songId devuelve el SoundId o "" si no hay numero.
]]
function Rhythm.songId(text)
	if typeof(text) ~= "string" then
		return ""
	end
	local digits = text:match("(%d+)")
	if not digits or #digits > 20 then
		return ""
	end
	return "rbxassetid://" .. digits
end

-- Pone la cancion (o la quita con ""): rehace el Sound del editor. La
-- linea de tiempo toma su largo sola cuando termina de cargar.
local function setSong(text, initial)
	local id = Rhythm.songId(text)
	if not initial then
		if S.data.meta.audioId == id then
			return false
		end
		if S.playing then
			Timeline.setPlaying(false)
		end
		S.data.meta.audioId = id
		S.dirty = true
	end
	if S.sound then
		S.sound:Destroy()
		S.sound = nil
	end
	if id ~= "" then
		local sound = Instance.new("Sound")
		sound.Name = "EditorMusic"
		sound.SoundId = id
		sound.Volume = S.musicVolume or 0.8
		sound.Parent = workspace
		S.sound = sound
	end
	return true
end

--[[
	Arrastrar un giro sobre la linea de tiempo (Interface). El primer
	movimiento abre el paso de historial (todo el arrastre es un Ctrl+Z);
	con cuantizar encendido, el giro salta de golpe en golpe; nunca pasa
	por encima de sus vecinos. La ruta se redibuja al soltar.
]]
local function dragTurn(index, t, first)
	if first then
		snapshot({}, true)
	end
	local meta = S.data.meta
	local sub = subdivision()
	if sub > 0 then
		t = Rhythm.quantize(t, meta.bpm, meta.firstBeatOffset, sub)
	end
	if Rhythm.move(S.data.turns, index, t) then
		S.routeStale = true
		Timeline.setTime(t)
		return true
	end
	return false
end

local function endDrag()
	S.turnDragging = nil
	if S.routeStale then
		rebuild()
	end
end

-- Cada frame (desde Input.step): al parar la cancion se cierra la sesion
-- de marcado y se redibuja la ruta; el metronomo suena en cada beat.
--[[
	Detectar golpes en el editor: suena la cancion entera desde el cursor,
	se anota su volumen cada frame y, al parar (o al acabar), los golpes
	que se encuentran (cuantizados si esta encendido) se suman como
	MARCAS DE GOLPE, en un solo paso de deshacer. Despues "Golpes → giros"
	los convierte en giros. Es un primer borrador para corregir a mano.
]]
local function startDetect()
	if not S.sound then
		return false
	end
	S.detect = { samples = {} }
	Timeline.setPlaying(true)
	return true
end

local function finishDetect()
	local session = S.detect
	S.detect = nil
	if not session then
		return 0
	end
	local found = Rhythm.detectOnsets(session.samples)
	if #found == 0 then
		return 0
	end
	snapshot({}, true)
	local meta = S.data.meta
	local beats = meta.beats or {}
	local added = 0
	for _, t in ipairs(found) do
		local q = subdivision() > 0 and Rhythm.quantize(t, meta.bpm, meta.firstBeatOffset, subdivision()) or t
		if Rhythm.insert(beats, q, 0.1) then
			added += 1
		end
	end
	meta.beats = #beats > 0 and beats or nil
	S.dirty = true
	changed()
	return added
end

-- Las marcas de golpe pasan a ser giros (las que caben: nunca dos giros
-- a menos de MIN_GAP). Un paso de deshacer; las marcas se quedan.
local function beatsToTurns()
	local beats = S.data.meta.beats or {}
	if #beats == 0 then
		return 0
	end
	snapshot({}, true)
	local added = 0
	for _, t in ipairs(beats) do
		if Rhythm.insert(S.data.turns, t) then
			added += 1
		end
	end
	rebuild()
	return added
end

local function update()
	-- Detectando golpes: el volumen de la cancion en este instante.
	if S.detect then
		if S.playing and S.sound then
			table.insert(S.detect.samples, { S.time, S.sound.PlaybackLoudness })
		elseif not S.playing then
			local added = finishDetect()
			if S.status then
				S.status(added > 0 and string.format("Detectados %d golpes (marcas verdes). Revísalos y usa \"Golpes → giros\".", added)
					or "No se encontraron golpes claros: prueba con otra parte de la canción.", added > 0 and "success" or "inkSoft")
			end
		end
	end
	-- Lo que dice la cancion (cargando, su largo) se mira cada medio segundo.
	if S.mode == "rhythm" and S.songInfo and os.clock() - (S.songInfoAt or 0) > 0.5 then
		S.songInfoAt = os.clock()
		S.songInfo()
	end
	if not S.playing then
		S.markSession = false
		-- Arrastrando un giro no: se redibuja al soltar (endDrag).
		if S.routeStale and not S.turnDragging then
			rebuild()
		end
		S.lastBeat = nil
		return
	end
	if S.metronome and S.mode == "rhythm" then
		local meta = S.data.meta
		local beat = Rhythm.beatLength(meta.bpm)
		if beat then
			local index = math.floor((S.time - (meta.firstBeatOffset or 0)) / beat)
			if S.lastBeat and index > S.lastBeat and S.metronomeSound then
				S.metronomeSound:Play()
			end
			S.lastBeat = index
		end
	end
end

Rhythm.mark = mark
Rhythm.flipTurn = flipTurn
Rhythm.drawAt = drawAt
Rhythm.drawPop = drawPop
Rhythm.drawClear = drawClear
Rhythm.removeNear = removeNear
Rhythm.nudgeNear = nudgeNear
Rhythm.quantizeAllTurns = quantizeAll
Rhythm.clearAll = clearAll
Rhythm.setTempo = setTempo
Rhythm.setFreeform = setFreeform
Rhythm.setSong = setSong
Rhythm.dragTurn = dragTurn
Rhythm.markBeat = markBeat
Rhythm.startDetect = startDetect
Rhythm.beatsToTurns = beatsToTurns
Rhythm.removeBeat = removeBeat
Rhythm.beatNeighbor = beatNeighbor
Rhythm.endDrag = endDrag
Rhythm.update = update
Rhythm.rebuild = rebuild

return Rhythm
