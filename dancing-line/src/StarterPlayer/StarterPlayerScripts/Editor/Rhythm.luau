--[[
	Rhythm
	La pestaña Ritmo: la canción del nivel y su tempo (BPM, desfase del
	primer golpe, velocidad de la línea), tap tempo, metrónomo, y las MARCAS
	DE GOLPE: segundos de la música marcados a mano (K) o detectados solos,
	para atar a la canción lo que pasa en el nivel (animaciones, triggers de
	momento, claves de cámara y cielo).

	(Antes aquí se marcaban los GIROS de la línea, porque un nivel era una
	lista de segundos de giro. Ya no: un nivel es una salida, una meta, suelo
	y triggers, y la línea gira cuando el jugador toca o cuando pisa un
	trigger de giro. Ver Run y el README, "EL MODELO NUEVO".)

	Dos mitades:
	  - funciones puras (quantize, insert, nearest, tap, beats, detectar
	    golpes): no tocan el editor y tienen pruebas;
	  - acciones del editor (markBeat, setTempo, setSong...): cambian
	    S.data y hacen su paso de historial (History.snapshot({}, true)).

	Parte del editor (ver Editor/init.luau).
]]

local Scene = require(script.Parent:WaitForChild("Scene"))
local Timeline = require(script.Parent:WaitForChild("Timeline"))
local History = require(script.Parent:WaitForChild("History"))
local buildLevel = Scene.buildLevel
local applyFog = Timeline.applyFog
local snapshot = History.snapshot

local Rhythm = {}

-- El estado del editor abierto (nil si esta cerrado); lo pone init.
local S = nil
function Rhythm.bind(state)
	S = state
end

-- Dos marcas a menos de esto son un doble toque, no dos marcas.
Rhythm.MIN_GAP = 0.05
-- Cuantizar: 0 = no; 1 = al beat; 2 = medio beat; 4 = cuarto.
Rhythm.SUBDIVISIONS = { 0, 1, 2, 4 }
-- Cuánto lejos del cursor (s) se busca la marca "de aquí".
Rhythm.NEAR = 0.3
-- Tap tempo: una pausa más larga empieza una medición nueva.
Rhythm.TAP_RESET = 2
Rhythm.TAP_MIN = 4

----------------------------------------------------------------------
-- Funciones puras
----------------------------------------------------------------------

function Rhythm.beatLength(bpm)
	bpm = tonumber(bpm)
	return (bpm and bpm > 0) and 60 / bpm or nil
end

-- Pega t a la subdivisión del beat más cercana (contando desde offset).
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
-- otra marca (a menos de minGap) o no es un segundo válido.
function Rhythm.insert(list, t, minGap)
	minGap = minGap or Rhythm.MIN_GAP
	if typeof(t) ~= "number" or t ~= t or t <= 0 then
		return nil
	end
	local i = 1
	while i <= #list and list[i] < t do
		i += 1
	end
	if (list[i - 1] and t - list[i - 1] < minGap) or (list[i] and list[i] - t < minGap) then
		return nil
	end
	table.insert(list, i, t)
	return i
end

-- La marca más cercana a t (índice), si está a menos de maxDistance.
function Rhythm.nearest(list, t, maxDistance)
	local best, bestDistance = nil, math.huge
	for i, value in ipairs(list) do
		local d = math.abs(value - t)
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
	Detectar golpes: de una lista de muestras { t, loudness } (el volumen
	de la canción mientras suena, Sound.PlaybackLoudness) saca los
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

-- bpm medido con la mediana de los intervalos (un toque torpe no lo
-- tuerce), o nil si aún faltan toques.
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

----------------------------------------------------------------------
-- Acciones del editor
----------------------------------------------------------------------

local function changed()
	if S.onRhythmChanged then
		S.onRhythmChanged()
	end
end

local function rebuild()
	buildLevel()
	applyFog()
	changed()
end

local function subdivision()
	return S.rhythmSub or 0
end

-- El segundo del cursor, cuantizado si toca.
local function cursorTime()
	local meta = S.data.meta
	return Rhythm.quantize(S.time, meta.bpm, meta.firstBeatOffset, subdivision())
end

--[[
	Marcas de golpe (K, o M en Ritmo): un segundo de la música, para atar
	ahí animaciones, triggers de momento o claves. Se ven en la línea de
	tiempo y , . saltan entre ellas. Se guardan en meta.beats; Shift+K
	quita la más cercana. Con la canción sonando, toda una sesión de marcar
	es un solo paso de deshacer.
]]
local function markBeat()
	local t = cursorTime()
	local beats = S.data.meta.beats or {}
	for _, b in ipairs(beats) do
		if math.abs(b - t) < Rhythm.MIN_GAP then
			return false
		end
	end
	if S.playing then
		if not S.markSession then
			snapshot({}, true)
			S.markSession = true
		end
	else
		snapshot({}, true)
	end
	Rhythm.insert(beats, t, Rhythm.MIN_GAP)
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

-- Mueve la marca de golpe más cercana al cursor un poco (0,01 s).
local function nudgeBeat(delta)
	local beats = S.data.meta.beats or {}
	local index = Rhythm.nearest(beats, S.time, Rhythm.NEAR)
	if not index then
		return false
	end
	local t = beats[index] + delta
	if t <= 0 or (beats[index - 1] and t - beats[index - 1] < Rhythm.MIN_GAP)
		or (beats[index + 1] and beats[index + 1] - t < Rhythm.MIN_GAP) then
		return false
	end
	snapshot({}, true)
	beats[index] = math.floor(t * 1000 + 0.5) / 1000
	S.dirty = true
	Timeline.setTime(beats[index])
	changed()
	return true
end

-- Todas las marcas de golpe, pegadas a la rejilla del tempo.
local function quantizeBeats()
	local meta = S.data.meta
	local beats = meta.beats or {}
	if #beats == 0 then
		return 0
	end
	local sub = subdivision() > 0 and subdivision() or 2
	snapshot({}, true)
	local out, merged = {}, 0
	for _, t in ipairs(beats) do
		if not Rhythm.insert(out, Rhythm.quantize(t, meta.bpm, meta.firstBeatOffset, sub), Rhythm.MIN_GAP) then
			merged += 1
		end
	end
	meta.beats = #out > 0 and out or nil
	S.dirty = true
	changed()
	return merged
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

--[[
	El tempo: bpm, firstBeatOffset o studsPerBeat, con sus límites (los de
	sanitize). studsPerBeat por bpm da la VELOCIDAD de salida de la línea
	(studs por segundo = studsPerBeat × bpm / 60): así un tramo de N golpes
	mide siempre N × studsPerBeat, y construir al ritmo es contar golpes.
]]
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
	S.dirty = true
	rebuild()
	return true
end

-- La velocidad de salida de la línea, en studs por segundo.
function Rhythm.speedOf(meta)
	return (meta.studsPerBeat or 12) * (meta.bpm or 120) / 60
end

--[[
	La canción del nivel. Se pega el número del audio de Roblox (o el
	enlace, o "rbxassetid://..."): solo se guardan sus dígitos, como en
	LevelData.sanitize. songId devuelve el SoundId o "" si no hay número.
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

-- Pone la canción (o la quita con ""): rehace el Sound del editor. La
-- línea de tiempo toma su largo sola cuando termina de cargar.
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
	Detectar golpes en el editor: suena la canción desde el cursor, se anota
	su volumen cada frame y, al parar (o al acabar), los golpes que se
	encuentran (cuantizados si está encendido) se suman como marcas de
	golpe, en un solo paso de deshacer. Es un primer borrador para corregir
	a mano.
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

-- Cada frame (desde Input.step): la detección de golpes, lo que dice la
-- canción y el metrónomo.
local function update()
	if S.detect then
		if S.playing and S.sound then
			table.insert(S.detect.samples, { S.time, S.sound.PlaybackLoudness })
		elseif not S.playing then
			local added = finishDetect()
			if S.status then
				S.status(added > 0 and string.format("Detectados %d golpes (marcas en la línea de tiempo). Revísalos a mano.", added)
					or "No se encontraron golpes claros: prueba con otra parte de la canción.", added > 0 and "success" or "inkSoft")
			end
		end
	end
	-- Lo que dice la canción (cargando, su largo) se mira cada medio segundo.
	if S.mode == "rhythm" and S.songInfo and os.clock() - (S.songInfoAt or 0) > 0.5 then
		S.songInfoAt = os.clock()
		S.songInfo()
	end
	if not S.playing then
		S.markSession = false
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

Rhythm.markBeat = markBeat
Rhythm.removeBeat = removeBeat
Rhythm.nudgeBeat = nudgeBeat
Rhythm.quantizeBeats = quantizeBeats
Rhythm.beatNeighbor = beatNeighbor
Rhythm.setTempo = setTempo
Rhythm.setSong = setSong
Rhythm.startDetect = startDetect
Rhythm.update = update
Rhythm.rebuild = rebuild

return Rhythm
