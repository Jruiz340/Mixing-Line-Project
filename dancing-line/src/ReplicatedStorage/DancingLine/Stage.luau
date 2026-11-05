--[[
	Stage
	El ESCENARIO con autoria de un nivel: lo que se construye a mano en
	Studio y se ata a la musica. Un nivel del juego puede tener un Model en
	ReplicatedStorage.Scenes con su nombre (o el que diga level.scene); si
	lo tiene, Stage lo clona junto al camino y lo anima con el reloj de la
	cancion. Un nivel de la comunidad nunca tiene escenario.

	Todo se declara con ATRIBUTOS en las partes (el plugin de Studio los
	pone por ti):

	  Animacion de una parte (o de un Model entero, que se mueve junto):
	    Anim      "rise" | "drop" | "appear" | "vanish" | "slide" | "grow"
	              | "spin" | "pulse" | "bob"
	    At        segundo de la cancion en que ocurre (0 si falta)
	    Duration  cuanto dura la transicion, en segundos (0.6 si falta)
	    Easing    "out" | "in" | "inout" | "back" | "linear" ("out" si falta)
	    From      (slide) desplazamiento desde donde llega, Vector3
	    Speed     (spin) radianes por segundo (1 si falta)
	    Amplitude (bob) studs de vaiven (1 si falta)

	  Grupos y triggers: un objeto con Group = N (numero) pertenece a ese
	  grupo (y con Groups = "3,7" tambien a esos: hasta 10, ver Groups). Una parte con Target = N es un TRIGGER: no se ve ni se
	  anima; su Anim/At/Duration... se aplican a cada objeto del grupo. Asi
	  un objeto puede tener varias animaciones a lo largo de la cancion
	  (sube a los 10 s, late en el drop, se esfuma a los 40 s): se aplican
	  por orden de segundo y las que aun no llegan no tocan nada.

	  Transformaciones (E3): se SUMAN en orden de segundo sobre la pose base,
	  asi que un grupo puede moverse, girar y volver a moverse:
	    Anim "move"   Move  (Vector3, studs del mundo) desplaza
	    Anim "turn"   Turn  (Vector3, grados en X Y Z del mundo) gira
	    Anim "scale"  Scale (numero, factor) escala alrededor del pivote
	    Anim "fade"   Fade  (0..1) lleva la transparencia a ese valor
	    Anim "tint"   Tint  (Color3) lleva el color a ese
	    Anim "key"    fotograma clave: Move / Turn / Scale ABSOLUTOS respecto
	                  a la pose base; se llega a el en At (viajando durante
	                  Duration desde la clave anterior, o desde la base)

	  Canales (E3): un trigger con TargetChannel = N (y Target = 0) anima a
	  todo lo del canal de color N (ver LevelData); sobre todo con "tint".

	  Area (E3): con Area = R (studs) en cualquier animacion, su avance no
	  depende del reloj sino de lo cerca que pasa la linea: 0 lejos, 1 a
	  menos de R - Spread (Spread = R / 2 si falta). Asi el camino surge,
	  crece o cae justo cuando la linea llega. At no cuenta.

	  Particulas y sonidos (E4), en partes marcador (invisibles al jugar):
	    Emit  = preset de Stage.PARTICLES ("sparks", "rain", "dust",
	            "petals", "snow", "confetti"): emite desde el volumen de la
	            parte entre At y At + Duration (sin Duration: hasta el
	            final). Rate cambia cuantas por segundo.
	    Sfx   = un sonido de Config.sounds ("collect", "crash"...) o el
	            numero de un audio: suena una vez al pasar la cancion por
	            At (no al saltar en el tiempo). Volume (0..1).

	  Juego (E5), en partes marcador (invisibles al jugar):
	    Diamond    = true  un diamante puesto a mano (ver World.forRun)
	    Text       = "..." un texto en pantalla desde At durante Duration
	                       (3 s si no dice): para ensenar o contar algo
	    Crown      = true  una corona (hasta 3): se recoge y es checkpoint
	    Checkpoint = true  una caja con corazon: al morir se puede seguir
	                       desde la ultima que se paso (ver Run)

	  Juez: lo que se construye tambien puede contar para morir o para pisar
	    Solid  true  chocar con esta parte mata (caja en XZ)
	    Floor  true  esta parte es suelo: la linea puede ir por encima

	  Claves de camara: cualquier parte con CameraKey = true
	    At, Offset (Vector3), LookAhead (number), Fov (number), Blend (segundos)
	    Roll (grados: inclinar) y Shake (studs: temblor) (E4)
	    Entre clave y clave la camara pasa de una a otra durante Blend.

	  Claves de cielo: cualquier parte con SkyKey = true
	    At, Fog (Color3), Ambient (Color3), Blend, Clock (la hora: ClockTime)
	    y post-proceso (E4): Bloom, Blur, Saturation, Contrast, Brightness
	    (numeros) y Tint (Color3), desde la base del tema (Theme.POST)
	    Cambia el color del fondo y la luz: el "cambio de color en el drop".

	Como todo sale del tiempo de la cancion, no hay estado acumulado: en
	cualquier instante t el escenario se ve igual, se llegue como se llegue.
	Por eso reintentar, pausar o previsualizar desde el segundo X funcionan
	solos.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")

local Groups = require(script.Parent.Groups)
local Theme = require(script.Parent.Theme)

local Stage = {}

Stage.FOLDER = "Scenes"

function Stage.folder()
	return ReplicatedStorage:FindFirstChild(Stage.FOLDER)
end

--[[
	Escenas de DATOS (niveles del editor): level.scene es la tabla del nivel
	(ver LevelData) y el Model se construye desde ella una vez y se guarda
	en una cache local, por id y marca de tiempo, para no reconstruirlo en
	cada intento. La cache vive fuera del arbol replicado: es de esta
	maquina.
]]
local cache = {}
local cacheFolder = nil

local function dataModel(levelId, data)
	if not cacheFolder then
		cacheFolder = Instance.new("Folder")
		cacheFolder.Name = "DancingLineSceneCache"
	end
	local key = tostring(levelId)
	local stamp = tostring(data.meta and data.meta.updated or 0) .. ":" .. tostring(#(data.objects or {}))
	local entry = cache[key]
	if entry and entry.stamp == stamp and entry.model.Parent then
		return entry.model
	end
	if entry and entry.model then
		entry.model:Destroy()
	end
	local LevelData = require(script.Parent.LevelData)
	local model = LevelData.buildModel(data, key)
	model.Parent = cacheFolder
	cache[key] = { stamp = stamp, model = model }
	return model
end

-- El Model del escenario de un nivel, o nil si no tiene.
function Stage.find(level, levelId)
	if typeof(level.scene) == "table" then
		return dataModel(level.dataId or levelId or "data", level.scene)
	end
	local folder = Stage.folder()
	if not folder then
		return nil
	end
	local name = level.scene or levelId
	if typeof(name) ~= "string" then
		return nil
	end
	local model = folder:FindFirstChild(name)
	return (model and model:IsA("Model")) and model or nil
end

----------------------------------------------------------------------
-- Juez: lo que el escenario aporta al mundo (cliente y servidor)
----------------------------------------------------------------------

-- Caja en XZ de una parte, con el eje mayor respetado si esta girada 90
-- grados; otras rotaciones se aproximan por el rectangulo que las cubre.
--[[
	La caja de una pieza para el juez. En planta (x0..x1, z0..z1) y ademas:

	  y   la cara de ARRIBA, que es donde se apoya la linea
	  y0  la cara de abajo

	La altura hace falta desde que la linea puede estar a distintas alturas
	(los impulsos la lanzan, la gravedad la baja: ver Run). Antes todo
	era plano y daba igual: un suelo a 20 studs valia de suelo a ras, y una
	plataforma en el aire no se podia pisar porque no se sabia a que altura
	estaba. Los dos fallos eran el mismo fallo.
]]
--[[
	Cuanto perdona la altura. La linea tiene su propio grosor y las piezas se
	apoyan a ojo, asi que exigir que coincidan al milimetro seria una tortura
	para quien construye: medio stud arriba o abajo sigue siendo "estoy
	encima de esto".
]]
Stage.REACH = 1.5

local function box(part)
	local cf, size = part.CFrame, part.Size
	local corners = {
		Vector3.new(-size.X / 2, 0, -size.Z / 2), Vector3.new(size.X / 2, 0, -size.Z / 2),
		Vector3.new(-size.X / 2, 0, size.Z / 2), Vector3.new(size.X / 2, 0, size.Z / 2),
	}
	local x0, x1, z0, z1 = math.huge, -math.huge, math.huge, -math.huge
	for _, c in ipairs(corners) do
		local p = cf:PointToWorldSpace(c)
		x0, x1 = math.min(x0, p.X), math.max(x1, p.X)
		z0, z1 = math.min(z0, p.Z), math.max(z1, p.Z)
	end
	-- Girada, la pieza es mas alta de lo que mide: se toma su caja envolvente.
	local tall = math.abs(cf.UpVector.Y) * size.Y
		+ math.abs(cf.RightVector.Y) * size.X
		+ math.abs(cf.LookVector.Y) * size.Z
	local centre = cf.Position.Y
	return { x0 = x0, x1 = x1, z0 = z0, z1 = z1, y = centre + tall / 2, y0 = centre - tall / 2 }
end

--[[
	Suelos y solidos del escenario: rectangulos en XZ. Solo cuentan las
	partes marcadas; el resto es decoracion. Un solido que ademas tiene
	animacion "rise"/"appear" solo mata desde su At (antes no esta). La
	animacion puede estar en la parte o en el Model que la contiene (un
	grupo que se anima entero): manda la mas cercana.
]]
local function attrUp(part, root, name)
	local node = part
	while node and node ~= root do
		local value = node:GetAttribute(name)
		if value ~= nil then
			return value, node
		end
		node = node.Parent
	end
	return nil
end

local ENTRY_ANIMS = { rise = true, appear = true, grow = true, slide = true }
local EXIT_ANIMS = { drop = true, vanish = true }
-- Las que se suman en una pista por objeto (ver trackPose).
local TRANSFORM = { move = true, turn = true, scale = true, fade = true, tint = true, key = true }
Stage.TRANSFORM = TRANSFORM

local function ease(k, style)
	k = math.clamp(k, 0, 1)
	if style == "in" then
		return k * k
	elseif style == "inout" then
		return k < 0.5 and 2 * k * k or 1 - (-2 * k + 2) ^ 2 / 2
	elseif style == "back" then
		local c1 = 1.70158
		local c3 = c1 + 1
		return 1 + c3 * (k - 1) ^ 3 + c1 * (k - 1) ^ 2
	elseif style == "linear" then
		return k
	end
	return 1 - (1 - k) ^ 3
end

--[[
	Lo que dice una animacion (sus atributos), leido de `source`: el objeto
	mismo o un trigger que apunta a su grupo. center: donde esta el objeto
	(para las de Area).
]]
local function readAnim(source, center)
	local area = tonumber(source:GetAttribute("Area"))
	if area and area <= 0 then
		area = nil
	end
	local move = source:GetAttribute("Move")
	local turn = source:GetAttribute("Turn")
	local tint = source:GetAttribute("Tint")
	return {
		anim = source:GetAttribute("Anim"),
		at = tonumber(source:GetAttribute("At")) or 0,
		duration = math.max(tonumber(source:GetAttribute("Duration")) or 0.6, 0.01),
		easing = source:GetAttribute("Easing") or "out",
		from = source:GetAttribute("From"),
		speed = tonumber(source:GetAttribute("Speed")) or 1,
		amplitude = tonumber(source:GetAttribute("Amplitude")) or 1,
		move = typeof(move) == "Vector3" and move or nil,
		turn = typeof(turn) == "Vector3" and turn or nil,
		scale = tonumber(source:GetAttribute("Scale")),
		fade = tonumber(source:GetAttribute("Fade")),
		tint = typeof(tint) == "Color3" and tint or nil,
		area = area,
		spread = area and math.max(tonumber(source:GetAttribute("Spread")) or area / 2, 0.01) or nil,
		center = center,
	}
end
Stage.readAnim = readAnim

--[[
	Cuanto ha avanzado una animacion (0..1, sin recortar) y si ya empezo:
	por el reloj, o por la distancia de la linea (head, en XZ) si es de
	Area.
]]
local function progress(item, t, head)
	if item.area then
		if not head or not item.center then
			return 0, false
		end
		local dx, dz = head.X - item.center.X, head.Z - item.center.Z
		local k = math.clamp((item.area - math.sqrt(dx * dx + dz * dz)) / item.spread, 0, 1)
		return k, k > 0
	end
	return (t - item.at) / item.duration, t >= item.at
end
Stage.progress = progress

local ZERO = Vector3.zero

--[[
	Particulas con nombre: un emisor listo para cada efecto, con las
	texturas que trae Roblox (sin assets propios que pedir).
]]
local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local function seq(a, b)
	return NumberSequence.new(a, b or a)
end
Stage.PARTICLES = {
	sparks = { texture = SPARKLE, rate = 40, life = { 0.4, 0.8 }, speed = { 8, 14 }, size = seq(0.6, 0), color = Color3.fromRGB(255, 226, 120), light = 1, spread = 180 },
	rain = { texture = SPARKLE, rate = 120, life = { 1.2, 1.6 }, speed = { 0, 0 }, size = seq(0.18), color = Color3.fromRGB(170, 200, 255), accel = Vector3.new(0, -60, 0), spread = 0 },
	dust = { texture = SMOKE, rate = 12, life = { 3, 5 }, speed = { 0.5, 1.5 }, size = seq(1.4, 2.4), color = Color3.fromRGB(220, 210, 190), spread = 180, transparency = seq(0.7, 1) },
	petals = { texture = SPARKLE, rate = 18, life = { 4, 6 }, speed = { 1, 2 }, size = seq(0.35), color = Color3.fromRGB(255, 160, 190), accel = Vector3.new(0.6, -1.5, 0), spread = 180, spin = { -120, 120 } },
	snow = { texture = SPARKLE, rate = 40, life = { 4, 6 }, speed = { 0, 0.5 }, size = seq(0.25), color = Color3.fromRGB(255, 255, 255), accel = Vector3.new(0, -2, 0), spread = 180 },
	confetti = { texture = SPARKLE, rate = 60, life = { 1.5, 2.5 }, speed = { 10, 18 }, size = seq(0.4), color = Color3.fromRGB(255, 120, 200), accel = Vector3.new(0, -18, 0), spread = 60, spin = { -360, 360 }, rainbow = true },
	-- (04/11/2026, Primera Luz) luciérnagas de noche, brasas de una fogata,
	-- polen dorado de mañana y una celebración en tonos cálidos (oro, crema
	-- y coral: el confeti de colores se veía de fiesta infantil).
	fireflies = { texture = SPARKLE, rate = 10, life = { 3, 5 }, speed = { 0.3, 1 }, size = seq(0.35, 0), color = Color3.fromRGB(255, 214, 120), light = 1, spread = 180, accel = Vector3.new(0, 0.3, 0) },
	embers = { texture = SPARKLE, rate = 16, life = { 1, 2 }, speed = { 2, 4 }, size = seq(0.25, 0), color = Color3.fromRGB(255, 150, 70), light = 1, spread = 25, accel = Vector3.new(0, 3, 0) },
	pollen = { texture = SPARKLE, rate = 10, life = { 4, 6 }, speed = { 0.4, 1.2 }, size = seq(0.22, 0), color = Color3.fromRGB(255, 226, 160), light = 0.6, spread = 180, accel = Vector3.new(0.4, -0.2, 0.4) },
	celebration = { texture = SPARKLE, rate = 70, life = { 1.6, 2.6 }, speed = { 10, 18 }, size = seq(0.45), color = Color3.fromRGB(236, 190, 96), accel = Vector3.new(0, -18, 0), spread = 60, spin = { -360, 360 }, warm = true },
}

-- El emisor de una parte marcador (lo crea la primera vez).
local function emitterFor(part, presetName)
	local preset = Stage.PARTICLES[presetName]
	if not preset then
		return nil
	end
	local emitter = part:FindFirstChild("DL_Emit")
	if not emitter then
		emitter = Instance.new("ParticleEmitter")
		emitter.Name = "DL_Emit"
		emitter.Parent = part
	end
	emitter.Texture = preset.texture
	emitter.Rate = tonumber(part:GetAttribute("Rate")) or preset.rate
	emitter.Lifetime = NumberRange.new(preset.life[1], preset.life[2])
	emitter.Speed = NumberRange.new(preset.speed[1], preset.speed[2])
	emitter.Size = preset.size
	emitter.Transparency = preset.transparency or seq(0)
	emitter.LightEmission = preset.light or 0.3
	emitter.Acceleration = preset.accel or ZERO
	emitter.SpreadAngle = Vector2.new(preset.spread, preset.spread)
	emitter.Shape = Enum.ParticleEmitterShape.Box
	emitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	if preset.spin then
		emitter.RotSpeed = NumberRange.new(preset.spin[1], preset.spin[2])
	end
	if preset.warm then
		emitter.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(236, 190, 96)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(246, 236, 214)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(232, 110, 88)),
		})
	elseif preset.rainbow then
		emitter.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 96, 140)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(120, 210, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 220, 90)),
		})
	else
		emitter.Color = ColorSequence.new(preset.color)
	end
	emitter.Enabled = false
	return emitter
end

-- El id de un sonido marcador: un nombre de Config.sounds o los digitos
-- de un audio. nil si no es ninguno.
function Stage.soundId(value)
	if typeof(value) ~= "string" then
		return nil
	end
	local Config = require(script.Parent.Config)
	if Config.sounds[value] then
		return Config.sounds[value]
	end
	local digits = value:match("^%s*(%d+)%s*$") or value:match("rbxassetid://(%d+)")
	return digits and ("rbxassetid://" .. digits) or nil
end

local function angles(degrees)
	return CFrame.Angles(math.rad(degrees.X), math.rad(degrees.Y), math.rad(degrees.Z))
end

--[[
	La pose de una pista (las transformaciones de un objeto, ordenadas por
	segundo) en t. Pura: la usan el dibujo (update) y el juez (blockedAt),
	asi que lo que se ve y lo que mata no pueden separarse.
	Devuelve offset (Vector3, mundo), rotation (CFrame, sin posicion),
	scale (numero), alpha (0..1 o nil) y tint (Color3 o nil).
]]
function Stage.trackPose(items, t, head, baseColor)
	local offset, rotation, scale, alpha, tint = ZERO, CFrame.identity, 1, nil, nil
	-- Fotogramas clave: absolutos, uno detras de otro.
	local keyOffset, keyTurn, keyScale = ZERO, ZERO, 1
	for _, item in ipairs(items) do
		if item.anim == "key" then
			local k
			if item.area then
				k = progress(item, t, head)
			else
				k = (t - (item.at - item.duration)) / item.duration
			end
			if k > 0 then
				local e = ease(k, item.easing)
				local targetOffset, targetTurn, targetScale = item.move or ZERO, item.turn or ZERO, item.scale or 1
				keyOffset = keyOffset:Lerp(targetOffset, e)
				keyTurn = keyTurn:Lerp(targetTurn, e)
				keyScale = keyScale + (targetScale - keyScale) * e
			end
		else
			local k, started = progress(item, t, head)
			if started then
				local e = ease(k, item.easing)
				local anim = item.anim
				if anim == "move" and item.move then
					offset += item.move * e
				elseif anim == "turn" and item.turn then
					rotation = angles(item.turn * e) * rotation
				elseif anim == "scale" then
					scale *= 1 + ((item.scale or 1) - 1) * e
				elseif anim == "fade" then
					local from = alpha or 0
					alpha = from + ((item.fade or 1) - from) * e
				elseif anim == "tint" and item.tint then
					tint = (tint or baseColor or item.tint):Lerp(item.tint, e)
				end
			end
		end
	end
	return keyOffset + offset, angles(keyTurn) * rotation, keyScale * scale, alpha, tint
end

--[[
	Los textos en pantalla de un nivel, en orden: los del archivo del nivel
	(level.hints = { { t, text, dur? } }) y los marcadores Text de su
	escenario. Cada uno { t, text, dur }.
]]
Stage.TEXT_SECONDS = 3

function Stage.texts(level, levelId)
	local list = {}
	for _, h in ipairs(level.hints or {}) do
		if typeof(h) == "table" and typeof(h.t) == "number" and typeof(h.text) == "string" then
			table.insert(list, { t = h.t, text = h.text, dur = h.dur or Stage.TEXT_SECONDS })
		end
	end
	local model = Stage.find(level, levelId)
	if model then
		for _, part in ipairs(model:GetDescendants()) do
			local text = part:IsA("BasePart") and part:GetAttribute("Text")
			if typeof(text) == "string" and text ~= "" then
				table.insert(list, {
					t = tonumber(part:GetAttribute("At")) or 0,
					text = text,
					dur = tonumber(part:GetAttribute("Duration")) or Stage.TEXT_SECONDS,
				})
			end
		end
	end
	table.sort(list, function(a, b) return a.t < b.t end)
	return list
end

-- El texto que toca en el segundo t (el ultimo que empezo y sigue), o nil.
function Stage.textAt(list, t)
	local current = nil
	for _, h in ipairs(list) do
		if h.t <= t and t < h.t + h.dur then
			current = h
		end
	end
	return current
end

function Stage.judge(level, levelId)
	local model = Stage.find(level, levelId)
	local floors, solids = {}, {}
	-- Marcadores de juego (E5): diamantes puestos a mano y coronas.
	-- `jumps`: impulsos (E6), ver Stage.jumpAt.
	--[[
		`turns`, `boosts`, `speedTimes`, `start` y `finish` son del modelo
		nuevo (ver Run): los triggers que giran y cambian la velocidad, y las
		dos marcas que delimitan el nivel.
	]]
	local marks = {
		diamonds = {}, crowns = {}, checkpoints = {}, jumps = {},
		turns = {}, turnTimes = {}, boosts = {}, speedTimes = {}, start = nil, finishes = {}, starts = 0,
	}
	if not model then
		return floors, solids, marks
	end
	for _, part in ipairs(model:GetDescendants()) do
		if part:IsA("BasePart") and part:GetAttribute("Target") == nil then
			local p = part.CFrame.Position
			if part:GetAttribute("Diamond") == true then
				table.insert(marks.diamonds, { x = p.X, z = p.Z, y = p.Y })
			elseif part:GetAttribute("Crown") == true then
				table.insert(marks.crowns, { x = p.X, z = p.Z, y = p.Y })
			elseif part:GetAttribute("Checkpoint") == true then
				table.insert(marks.checkpoints, { x = p.X, z = p.Z, y = p.Y })
			elseif part:GetAttribute("Jump") == true then
				--[[
					IMPULSO: un trigger de toque que lanza la linea hacia
					arriba al pisarlo (ver Run). Rise: cuanto sube, en studs;
					lo demas (cuanto vuela, donde cae) lo deciden la gravedad
					y la velocidad. Height es el nombre viejo de Rise (los
					niveles guardados antes lo traen); Span y Land ya no
					hacen nada.
				]]
				table.insert(marks.jumps, {
					x = p.X, z = p.Z, y = p.Y,
					rise = math.clamp(tonumber(part:GetAttribute("Rise"))
						or tonumber(part:GetAttribute("Height")) or 14, 1, 400),
					box = box(part),
				})

			--[[
				LAS MARCAS DEL MODELO NUEVO (ver Run y el README, "EL MODELO
				NUEVO"). Un nivel ya no es una lista de giros: es donde
				empiezas, donde acabas, y las cosas que te empujan.
			]]
			elseif part:GetAttribute("Start") == true then
				-- Hacia donde mira la pieza es hacia donde sale la linea. Se
				-- cuentan: un nivel con dos salidas es un error (lo dice el
				-- Revisor), y mientras tanto manda la ultima que se lea.
				marks.starts += 1
				local look = part.CFrame.LookVector
				marks.start = {
					x = p.X, z = p.Z, y = p.Y,
					dir = (math.abs(look.X) > math.abs(look.Z))
						and Vector3.new(look.X > 0 and 1 or -1, 0, 0)
						or Vector3.new(0, 0, look.Z > 0 and 1 or -1),
				}
			elseif part:GetAttribute("Finish") == true then
				--[[
					Una caja: entrar en ella es ganar, tardes lo que tardes.
					Puede haber VARIAS: un nivel con dos rutas puede acabar en
					dos sitios (la normal y la secreta).
				]]
				table.insert(marks.finishes, box(part))
			elseif part:GetAttribute("TurnHere") ~= nil then
				-- Su caja: si el jugador TOCA estando dentro, el giro va al lado
				-- que diga (no gira solo; ver Run.tap). Puede repetir lado: dos
				-- seguidos dan media vuelta.
				local side = tonumber(part:GetAttribute("TurnHere")) or 1
				local trigger = box(part)
				trigger.side = side < 0 and -1 or 1
				table.insert(marks.turns, trigger)
			elseif part:GetAttribute("TurnWhen") ~= nil then
				-- Lo mismo por tiempo: si el jugador toca entre At y At +
				-- Duration (medio segundo si no dice), gira al lado que diga.
				local side = tonumber(part:GetAttribute("TurnWhen")) or 1
				local at = math.max(tonumber(part:GetAttribute("At")) or 0, 0)
				local span = math.clamp(tonumber(part:GetAttribute("Duration")) or 0.5, 0.05, 10)
				table.insert(marks.turnTimes, { t = at, t1 = at + span, side = side < 0 and -1 or 1 })
			elseif part:GetAttribute("SpeedHere") ~= nil then
				-- Cambia la velocidad al pisarlo.
				local trigger = box(part)
				trigger.speed = math.clamp(tonumber(part:GetAttribute("SpeedHere")) or 14, 0, 400)
				table.insert(marks.boosts, trigger)
			elseif part:GetAttribute("SpeedWhen") ~= nil then
				-- Cambia la velocidad en un segundo de la cancion.
				table.insert(marks.speedTimes, {
					t = math.max(tonumber(part:GetAttribute("At")) or 0, 0),
					speed = math.clamp(tonumber(part:GetAttribute("SpeedWhen")) or 14, 0, 400),
				})
			end
		end
	end
	-- Los triggers por grupo: desde cuando entra y desde cuando sale un
	-- grupo, para los solidos que no tienen animacion propia.
	local groupWindow = {}
	local groupMotion = {}
	for _, part in ipairs(model:GetDescendants()) do
		if part:IsA("BasePart") and part:GetAttribute("Target") ~= nil then
			local target = part:GetAttribute("Target")
			local anim = part:GetAttribute("Anim")
			local at = tonumber(part:GetAttribute("At")) or 0
			local area = tonumber(part:GetAttribute("Area"))
			local window = groupWindow[target] or {}
			groupWindow[target] = window
			if area and area > 0 then
				-- Por cercania: lo que entra ya esta cuando la linea llega
				-- (no hay ventana); lo que se va, se fue (areaGone).
				if EXIT_ANIMS[anim] then
					window.areaGone = math.max(window.areaGone or 0, area)
				end
			elseif ENTRY_ANIMS[anim] then
				window.from = math.min(window.from or at, at)
			elseif EXIT_ANIMS[anim] then
				window.until_ = math.min(window.until_ or at, at)
			end
			if anim == "move" or anim == "key" then
				groupMotion[target] = groupMotion[target] or {}
				table.insert(groupMotion[target], part)
			end
		end
	end
	for _, part in ipairs(model:GetDescendants()) do
		if part:IsA("BasePart") and part:GetAttribute("Target") == nil then
			if part:GetAttribute("Floor") == true then
				table.insert(floors, box(part))
			end
			if part:GetAttribute("Solid") == true then
				local rect = box(part)
				local center = Vector3.new((rect.x0 + rect.x1) / 2, 0, (rect.z0 + rect.z1) / 2)
				local motion = {}
				local anim, node = attrUp(part, model.Parent, "Anim")
				local at = node and tonumber(node:GetAttribute("At")) or 0
				local area = node and tonumber(node:GetAttribute("Area"))
				if area and area > 0 then
					if EXIT_ANIMS[anim] then
						rect.areaGone = area
					end
				elseif ENTRY_ANIMS[anim] then
					rect.from = at
				elseif EXIT_ANIMS[anim] then
					rect.until_ = at
				end
				if node and (anim == "move" or anim == "key") then
					table.insert(motion, readAnim(node, center))
				end
				-- Sus grupos (los del objeto o del Model que lo contiene): entra
				-- con el primer trigger de entrada de cualquiera y se va con
				-- el primero de salida.
				local holder = part
				while holder and holder ~= model.Parent and not Groups.any(holder) do
					holder = holder.Parent
				end
				if holder and holder ~= model.Parent then
					local from, until_
					for _, group in ipairs(Groups.of(holder)) do
						local window = groupWindow[group]
						if window then
							from = window.from and math.min(from or window.from, window.from) or from
							until_ = window.until_ and math.min(until_ or window.until_, window.until_) or until_
							if window.areaGone then
								rect.areaGone = math.max(rect.areaGone or 0, window.areaGone)
							end
						end
						for _, trigger in ipairs(groupMotion[group] or {}) do
							table.insert(motion, readAnim(trigger, center))
						end
					end
					rect.from = rect.from or from
					rect.until_ = rect.until_ or until_
				end
				-- Un solido que se mueve (move / key) mata donde esta en cada
				-- segundo: el juez desplaza su caja con la misma pose que el
				-- dibujo (trackPose).
				if #motion > 0 then
					table.sort(motion, function(a, b) return a.at < b.at end)
					rect.motion = motion
					rect.center = center
				end
				table.insert(solids, rect)
			end
		end
	end
	return floors, solids, marks
end

-- Un solido bloquea el punto (x, z) con margen r en el instante t.
-- Un solido bloquea el punto (x, z) con margen r en el instante t. El
-- punto es la cabeza de la linea: tambien decide los de Area (uno que se
-- va al acercarse no bloquea dentro de su radio).
--[[
	`y`: a que altura va la linea en ese instante (ver Run). Una
	pieza solida solo mata si la linea le pasa POR DENTRO: volar por encima
	de los pinchos hasta una plataforma alta no puede matarte. Sin `y` se
	juzga como antes, plano, y matan todas.
]]
function Stage.blockedAt(solids, x, z, r, t, y)
	local head = nil
	for _, s in ipairs(solids) do
		local alturaOk = y == nil or s.y == nil
			or (y >= s.y0 - Stage.REACH and y <= s.y + Stage.REACH)
		if alturaOk and (not s.from or t >= s.from) and (not s.until_ or t < s.until_) then
			local px, pz = x, z
			local gone = false
			if s.areaGone then
				local cx, cz = (s.x0 + s.x1) / 2, (s.z0 + s.z1) / 2
				gone = (x - cx) ^ 2 + (z - cz) ^ 2 < s.areaGone * s.areaGone
			end
			if s.motion then
				head = head or Vector3.new(x, 0, z)
				local offset = Stage.trackPose(s.motion, t, head)
				px, pz = x - offset.X, z - offset.Z
			end
			if not gone and px >= s.x0 - r and px <= s.x1 + r and pz >= s.z0 - r and pz <= s.z1 + r then
				return s
			end
		end
	end
	return nil
end

----------------------------------------------------------------------
-- Escena (cliente)
----------------------------------------------------------------------

-- Todas las partes de un objeto (una parte o un Model), para moverlas y
-- pintarlas juntas.
local function partsOf(object)
	if object:IsA("BasePart") then
		return { object }
	end
	local list = {}
	for _, d in ipairs(object:GetDescendants()) do
		if d:IsA("BasePart") then
			table.insert(list, d)
		end
	end
	return list
end

local function setTransparency(item, alpha)
	for i, part in ipairs(item.parts) do
		local base = item.baseTransparency[i]
		part.Transparency = base + (1 - base) * alpha
	end
end

-- Devuelve un objeto a su sitio, tamano, transparencia (y color) base.
local function resetItem(item)
	for i, part in ipairs(item.parts) do
		part.Size = item.baseSize[i]
		part.CFrame = item.pivot * item.relative[i]
		part.Transparency = item.baseTransparency[i]
		if item.baseColor then
			part.Color = item.baseColor[i]
		end
	end
end

-- Animaciones de ENTRADA: antes de su segundo el objeto esta escondido
-- (bajo el suelo, invisible, diminuto, lejos), asi que escriben siempre.
-- Las demas (salidas y continuas) no tocan nada hasta su segundo.
local ENTRY = { rise = true, appear = true, grow = true, slide = true }

-- Mueve el objeto a un desplazamiento respecto a su sitio (y opcionalmente
-- una rotacion y una escala alrededor de su pivote).
local function place(item, offset, yaw, scale)
	local pivot = item.pivot * CFrame.new(offset or Vector3.zero)
	if yaw and yaw ~= 0 then
		pivot = pivot * CFrame.Angles(0, yaw, 0)
	end
	for i, part in ipairs(item.parts) do
		local rel = item.relative[i]
		if scale and scale ~= 1 then
			part.Size = item.baseSize[i] * scale
			rel = CFrame.new(rel.Position * scale) * (rel - rel.Position)
		elseif scale == 1 and part.Size ~= item.baseSize[i] then
			part.Size = item.baseSize[i]
		end
		part.CFrame = pivot * rel
	end
end

--[[
	Arma la escena de un nivel: clona el Model junto al camino y registra
	cada objeto animado con lo que necesita para colocarse en cualquier t.
	Devuelve nil si el nivel no tiene escenario.
]]
--[[
	LOS MARCADORES: piezas que en el editor se ven (para poder colocarlas) y
	en el juego no, porque no son decorado sino instrucciones: la salida, la
	meta, los triggers de giro y de velocidad, las claves de cámara y cielo,
	los textos, sonidos y partículas, y los sitios de diamantes, coronas y
	cajas (esos los dibuja el juego con su propia forma, ver PathBuilder).

	El impulso NO está: se ve en el juego a propósito, para que el jugador
	sepa dónde va a saltar.
]]
Stage.MARKERS = {
	"Start", "Finish", "TurnHere", "TurnWhen", "SpeedHere", "SpeedWhen",
	"CameraKey", "SkyKey", "Target", "Emit", "Sfx", "Text",
	"Diamond", "Checkpoint", "Crown",
}

-- Si una pieza (o los atributos de unos datos de pieza) es un marcador.
function Stage.isMarker(part)
	for _, name in ipairs(Stage.MARKERS) do
		local value = part:GetAttribute(name)
		if value ~= nil and value ~= false then
			return true
		end
	end
	return false
end

function Stage.isMarkerData(attrs)
	if typeof(attrs) ~= "table" then
		return false
	end
	for _, name in ipairs(Stage.MARKERS) do
		local value = attrs[name]
		if value ~= nil and value ~= false then
			return true
		end
	end
	return false
end

function Stage.build(parent, level, levelId)
	local source = Stage.find(level, levelId)
	if not source then
		return nil
	end

	local model = source:Clone()
	model.Name = "Stage"
	for _, part in ipairs(model:GetDescendants()) do
		if part:IsA("BasePart") then
			part.Anchored = true
			-- Los marcadores son instrucciones: no se ven ni estorban.
			if Stage.isMarker(part) then
				part.Transparency = 1
				part.CanCollide = false
			end
		end
	end
	model.Parent = parent
	return Stage.attach(model)
end

-- Una clave de camara tal como la guarda una parte con CameraKey = true.
local function cameraKey(part)
	return {
		at = tonumber(part:GetAttribute("At")) or 0,
		offset = part:GetAttribute("Offset"),
		lookAhead = tonumber(part:GetAttribute("LookAhead")),
		fov = tonumber(part:GetAttribute("Fov")),
		roll = tonumber(part:GetAttribute("Roll")),
		shake = tonumber(part:GetAttribute("Shake")),
		blend = math.max(tonumber(part:GetAttribute("Blend")) or 1.5, 0.05),
	}
end

local function byTime(a, b)
	return a.at < b.at
end

--[[
	Solo las claves de camara de un escenario, sin registrar ni mover nada:
	devuelve algo que Stage.camera (y GameCamera) aceptan como stage. Recorre
	el Model igual que attach, asi que ve exactamente las mismas claves.
	Lo usa el plugin, que no anima el escenario para mirar por la camara.
]]
function Stage.cameraKeys(model)
	local keys = {}
	local function scan(container)
		for _, child in ipairs(container:GetChildren()) do
			if child:IsA("BasePart") then
				if child:GetAttribute("CameraKey") == true then
					table.insert(keys, cameraKey(child))
				end
			elseif (child:IsA("Model") and not child:GetAttribute("Anim")) or child:IsA("Folder") then
				scan(child)
			end
		end
	end
	if model then
		scan(model)
	end
	table.sort(keys, byTime)
	return { cameraKeys = keys }
end

--[[
	Registra un Model ya colocado (sin clonarlo) para poder colocarlo en
	cualquier t. Es lo que usa el plugin de Studio para previsualizar una
	animacion sobre el escenario que se esta editando; Stage.reset lo
	devuelve a como estaba.
]]
function Stage.attach(model)
	local stage = { model = model, items = {}, resets = {}, tracks = {}, cameraKeys = {}, skyKeys = {}, emitters = {}, sounds = {}, backdrops = {} }
	local trackOf = {}

	-- Lo que hace falta para devolver un objeto a su pose base.
	local function base(object, parts)
		local pivot = object:IsA("Model") and object:GetPivot() or object.CFrame
		local b = {
			object = object,
			pivot = pivot,
			parts = parts,
			relative = {},
			baseSize = {},
			baseTransparency = {},
			baseColor = {},
			height = 0,
		}
		for i, part in ipairs(parts) do
			b.relative[i] = pivot:ToObjectSpace(part.CFrame)
			b.baseSize[i] = part.Size
			b.baseTransparency[i] = part.Transparency
			b.baseColor[i] = part.Color
			b.height = math.max(b.height, part.Size.Y)
		end
		return b
	end

	-- Un objeto (parte o Model) con la animacion que dice `source`: el
	-- objeto mismo, o un trigger que apunta a su grupo.
	local function register(object, source)
		local anim = source:GetAttribute("Anim")
		local parts = partsOf(object)
		if not anim or #parts == 0 then
			return
		end
		local b = base(object, parts)
		local item = readAnim(source, b.pivot.Position)
		if TRANSFORM[anim] then
			-- Las transformaciones de un objeto van juntas en su pista, que
			-- parte cada frame de la pose base (ver update).
			local track = trackOf[object]
			if not track then
				track = b
				track.items = {}
				trackOf[object] = track
				table.insert(stage.tracks, track)
				table.insert(stage.resets, track)
			end
			table.insert(track.items, item)
			return
		end
		for k, v in pairs(b) do
			item[k] = v
		end
		-- (06/11/2026) el objeto de arriba del todo que lo contiene (para
		-- saltarlo cuando Stage.cull lo esconde)
		local root = object
		while root.Parent and root.Parent ~= model do
			root = root.Parent
		end
		item.root = root
		table.insert(stage.items, item)
	end

	--[[
		Grupos: cada objeto con atributo Group pertenece a ese grupo (si un
		Model lo tiene, sus partes no cuentan aparte). Los triggers (partes
		con Target) aplican su animacion a todos los del grupo.
	]]
	local groups = {}
	local triggers = {}
	for _, inst in ipairs(model:GetDescendants()) do
		if inst:IsA("BasePart") and inst:GetAttribute("Target") ~= nil then
			table.insert(triggers, inst)
		elseif (inst:IsA("BasePart") or inst:IsA("Model")) and Groups.any(inst) then
			local owned = false
			local node = inst.Parent
			while node and node ~= model do
				if Groups.any(node) then
					owned = true
					break
				end
				node = node.Parent
			end
			if not owned then
				for _, name in ipairs(Groups.of(inst)) do
					groups[name] = groups[name] or {}
					table.insert(groups[name], inst)
				end
			end
		end
	end

	-- Un Model con Anim se anima entero; sus partes no se registran aparte.
	local function scan(container)
		for _, child in ipairs(container:GetChildren()) do
			if child:IsA("BasePart") then
				-- (05/11/2026) el fondo: se pinta del color del cielo (Stage.sky)
				if child:GetAttribute("Backdrop") == true then
					table.insert(stage.backdrops, child)
				end
				if child:GetAttribute("CameraKey") == true then
					table.insert(stage.cameraKeys, cameraKey(child))
				elseif child:GetAttribute("SkyKey") == true then
					local tint = child:GetAttribute("Tint")
					table.insert(stage.skyKeys, {
						at = tonumber(child:GetAttribute("At")) or 0,
						fog = child:GetAttribute("Fog"),
						ambient = child:GetAttribute("Ambient"),
						-- Post-proceso (E4)
						bloom = tonumber(child:GetAttribute("Bloom")),
						blur = tonumber(child:GetAttribute("Blur")),
						saturation = tonumber(child:GetAttribute("Saturation")),
						contrast = tonumber(child:GetAttribute("Contrast")),
						brightness = tonumber(child:GetAttribute("Brightness")),
						tint = typeof(tint) == "Color3" and tint or nil,
						-- (04/11/2026) la hora del día (Lighting.ClockTime):
						-- con ella un nivel pasa de la noche al amanecer.
						clock = tonumber(child:GetAttribute("Clock")),
						blend = math.max(tonumber(child:GetAttribute("Blend")) or 1.5, 0.05),
					})
				elseif child:GetAttribute("Target") ~= nil then
					-- Un trigger no se anima a si mismo.
				elseif child:GetAttribute("Anim") then
					register(child, child)
				end
			elseif child:IsA("Model") and child:GetAttribute("Anim") then
				register(child, child)
			elseif child:IsA("Model") or child:IsA("Folder") then
				scan(child)
			end
		end
	end
	scan(model)
	for _, trigger in ipairs(triggers) do
		for _, member in ipairs(groups[trigger:GetAttribute("Target")] or {}) do
			register(member, trigger)
		end
		-- Un trigger de canal (TargetChannel = N, Target = 0) anima a todo lo
		-- que esta en ese canal de color (ver LevelData): el cambio de color
		-- en el drop.
		local channel = tonumber(trigger:GetAttribute("TargetChannel"))
		if channel then
			for _, obj in ipairs(model:GetChildren()) do
				if (obj:IsA("BasePart") or obj:IsA("Model")) and obj:GetAttribute("Target") == nil then
					local inChannel = tonumber(obj:GetAttribute("Channel")) == channel
					if not inChannel and obj:IsA("Model") then
						for _, d in ipairs(obj:GetDescendants()) do
							if d:IsA("BasePart") and tonumber(d:GetAttribute("Channel")) == channel then
								inChannel = true
								break
							end
						end
					end
					if inChannel then
						register(obj, trigger)
					end
				end
			end
		end
	end

	-- Por segundo: cuando un objeto tiene varias animaciones, la mas
	-- reciente es la que manda (se aplica despues).
	table.sort(stage.items, byTime)
	for _, track in ipairs(stage.tracks) do
		table.sort(track.items, byTime)
	end

	-- Particulas y sonidos: partes marcador (pueden ademas animarse).
	for _, part in ipairs(model:GetDescendants()) do
		if part:IsA("BasePart") then
			local emit = part:GetAttribute("Emit")
			local emitter = emit and emitterFor(part, emit)
			if emitter then
				table.insert(stage.emitters, {
					emitter = emitter,
					at = tonumber(part:GetAttribute("At")) or 0,
					duration = tonumber(part:GetAttribute("Duration")) or math.huge,
				})
			end
			local id = Stage.soundId(part:GetAttribute("Sfx"))
			if id then
				local sound = Instance.new("Sound")
				sound.Name = "DL_Sfx"
				sound.SoundId = id
				sound.Volume = math.clamp(tonumber(part:GetAttribute("Volume")) or 0.8, 0, 1)
				-- Dentro del Model (no de la parte): suena igual en todas partes.
				sound.Parent = model
				table.insert(stage.sounds, { sound = sound, at = tonumber(part:GetAttribute("At")) or 0 })
			end
		end
	end
	table.sort(stage.cameraKeys, byTime)
	table.sort(stage.skyKeys, byTime)

	-- Las animaciones que aun no llegan no escriben nada (ver update), asi
	-- que un objeto que tenga alguna asi, o varias, parte cada frame de su
	-- pose base. Los que solo tienen una entrada escriben siempre y no lo
	-- necesitan.
	local seen = {}
	for _, item in ipairs(stage.items) do
		local first = seen[item.object]
		if not first then
			seen[item.object] = item
			if not ENTRY[item.anim] then
				item.reset = true
				table.insert(stage.resets, item)
			end
		elseif not first.reset then
			first.reset = true
			table.insert(stage.resets, first)
		end
	end

	Stage.update(stage, 0, nil)
	return stage
end

--[[
	Coloca todo el escenario como debe verse en el instante t. beat es la
	duracion de un beat (para "pulse"); puede ser nil.
]]
-- Aplica la pose de una pista (trackPose) sobre como haya quedado el
-- objeto tras sus otras animaciones.
local function applyTrack(track, t, head)
	local offset, rotation, scale, alpha, tint = Stage.trackPose(track.items, t, head, track.baseColor[1])
	local pivot = track.pivot
	local moved = CFrame.new(pivot.Position + offset) * rotation * (pivot - pivot.Position)
	for _, part in ipairs(track.parts) do
		local rel = pivot:ToObjectSpace(part.CFrame)
		if scale ~= 1 then
			part.Size = part.Size * scale
			rel = CFrame.new(rel.Position * scale) * (rel - rel.Position)
		end
		part.CFrame = moved * rel
		if alpha then
			part.Transparency = part.Transparency + (1 - part.Transparency) * alpha
		end
		if tint then
			part.Color = tint
		end
	end
end

--[[
	head: donde esta la cabeza de la linea (Vector3; cuenta X y Z), para
	las animaciones de Area. Puede ser nil (entonces las de Area no
	empezaron).
]]
function Stage.update(stage, t, beat, head)
	for _, item in ipairs(stage.resets) do
		resetItem(item)
	end
	local hidden = stage.hiddenSet
	for _, item in ipairs(stage.items) do
		if hidden and item.root and hidden[item.root] then
			continue -- (escondido por Stage.cull: ni se ve ni gasta)
		end
		local anim = item.anim
		local k, started = progress(item, t, head)
		if not ENTRY[anim] and not started then
			continue
		end
		-- Lo que entra, una vez entrado, se ve (aunque antes se hubiera ido).
		if ENTRY[anim] and anim ~= "appear" and started then
			setTransparency(item, 0)
		end
		if anim == "rise" then
			-- Sube desde bajo el suelo hasta su sitio.
			local depth = item.height + 2
			local e = ease(k, item.easing)
			place(item, Vector3.new(0, -depth * (1 - e), 0))
		elseif anim == "drop" then
			local e = ease(k, "in")
			place(item, Vector3.new(0, -60 * e, 0), (item.speed or 1) * e * 0.6)
			setTransparency(item, math.clamp((k - 0.5) * 2, 0, 1))
		elseif anim == "appear" then
			setTransparency(item, 1 - ease(k, item.easing))
		elseif anim == "vanish" then
			setTransparency(item, ease(k, item.easing))
		elseif anim == "slide" then
			local from = typeof(item.from) == "Vector3" and item.from or Vector3.new(0, 0, -20)
			local e = ease(k, item.easing)
			place(item, from * (1 - e))
		elseif anim == "grow" then
			local e = ease(k, item.easing)
			place(item, Vector3.zero, 0, 0.01 + 0.99 * e)
		elseif anim == "spin" then
			local since = math.max(t - item.at, 0)
			place(item, Vector3.zero, since * item.speed)
		elseif anim == "pulse" then
			local scale = 1
			if beat and beat > 0 and t >= item.at then
				local phase = ((t - item.at) % beat) / beat
				scale = 1 + 0.1 * (1 - ease(phase, "out"))
			end
			place(item, Vector3.zero, 0, scale)
		elseif anim == "bob" then
			local since = math.max(t - item.at, 0)
			place(item, Vector3.new(0, math.sin(since * item.speed * 2) * item.amplitude, 0))
		end
	end
	for _, track in ipairs(stage.tracks) do
		applyTrack(track, t, head)
	end
	for _, e in ipairs(stage.emitters) do
		local on = t >= e.at and t < e.at + e.duration
		if e.emitter.Enabled ~= on then
			e.emitter.Enabled = on
		end
	end
	-- Un sonido suena al pasar por su segundo reproduciendo (no al saltar).
	local last = stage.lastT
	stage.lastT = t
	if last and t > last and t - last < 0.5 then
		for _, s in ipairs(stage.sounds) do
			if last < s.at and t >= s.at then
				s.sound:Play()
			end
		end
	end
end

-- Interpola una lista de claves ordenadas: devuelve la clave "actual"
-- mezclada con la anterior segun Blend. field es la propiedad a leer.
local function blendKeys(keys, t, field, default)
	local value = default
	for _, key in ipairs(keys) do
		local target = key[field]
		if target ~= nil then
			if t >= key.at + key.blend then
				value = target
			elseif t >= key.at then
				local k = ease((t - key.at) / key.blend, "inout")
				if typeof(value) == "number" then
					value = value + (target - value) * k
				elseif typeof(value) == "Vector3" then
					value = (value :: Vector3):Lerp(target, k)
				elseif typeof(value) == "Color3" then
					value = (value :: Color3):Lerp(target, k)
				else
					value = target
				end
			end
		end
	end
	return value
end

-- Parametros de camara en t: offset, lookAhead, fov (los que no tienen
-- clave se quedan en los que se pasan como base).
-- Parametros de camara en t: offset, lookAhead, fov, roll (grados) y
-- shake (temblor en studs); los que no tienen clave se quedan en la base
-- (roll y shake: 0).
function Stage.camera(stage, t, baseOffset, baseLookAhead, baseFov)
	if #stage.cameraKeys == 0 then
		return baseOffset, baseLookAhead, baseFov, 0, 0
	end
	return blendKeys(stage.cameraKeys, t, "offset", baseOffset),
		blendKeys(stage.cameraKeys, t, "lookAhead", baseLookAhead),
		blendKeys(stage.cameraKeys, t, "fov", baseFov),
		blendKeys(stage.cameraKeys, t, "roll", 0),
		blendKeys(stage.cameraKeys, t, "shake", 0)
end

-- Aplica las claves de cielo en t sobre los colores base del tema.
function Stage.sky(stage, t, baseFog, baseAmbient)
	if #stage.skyKeys == 0 then
		return
	end
	local fog = blendKeys(stage.skyKeys, t, "fog", baseFog)
	local ambient = blendKeys(stage.skyKeys, t, "ambient", baseAmbient)
	if stage.hasClock == nil then
		stage.hasClock = false
		for _, key in ipairs(stage.skyKeys) do
			if key.clock then
				stage.hasClock = true
			end
		end
	end
	if stage.hasClock then
		Lighting.ClockTime = blendKeys(stage.skyKeys, t, "clock", 13.5)
	end
	Lighting.FogColor = fog
	Lighting.Ambient = ambient
	Lighting.OutdoorAmbient = ambient
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmosphere then
		atmosphere.Color = fog
		atmosphere.Decay = fog
	end
	-- El fondo del nivel, del mismo color que el cielo (ver Backdrop).
	for _, part in ipairs(stage.backdrops or {}) do
		part.Color = fog
	end
	-- Post-proceso: parte de la base del tema (Theme.POST).
	local post = Stage.post(stage, t)
	local correction = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
	if correction then
		correction.TintColor = post.tint
		correction.Saturation = post.saturation
		correction.Contrast = post.contrast
		correction.Brightness = post.brightness
	end
	local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
	if bloom then
		bloom.Intensity = post.bloom
	end
	local blur = Lighting:FindFirstChild("DL_Blur")
	if post.blur > 0 or blur then
		if not blur then
			blur = Instance.new("BlurEffect")
			blur.Name = "DL_Blur"
			blur.Parent = Lighting
		end
		blur.Size = post.blur
	end
end

-- El post-proceso en t (puro): la base del tema mezclada con las claves.
function Stage.post(stage, t)
	local base = Theme.POST
	local keys = stage.skyKeys
	return {
		tint = blendKeys(keys, t, "tint", base.tint),
		saturation = blendKeys(keys, t, "saturation", base.saturation),
		contrast = blendKeys(keys, t, "contrast", base.contrast),
		brightness = blendKeys(keys, t, "brightness", base.brightness),
		bloom = blendKeys(keys, t, "bloom", base.bloom),
		blur = blendKeys(keys, t, "blur", base.blur),
	}
end

-- Devuelve cada objeto a su sitio, tamano y transparencia originales.
function Stage.reset(stage)
	for _, item in ipairs(stage.items) do
		resetItem(item)
	end
	for _, track in ipairs(stage.tracks or {}) do
		resetItem(track)
	end
	for _, e in ipairs(stage.emitters or {}) do
		e.emitter.Enabled = false
	end
	for _, s in ipairs(stage.sounds or {}) do
		s.sound:Destroy()
	end
	stage.sounds = {}
end

--[[
	ESCONDER LO QUE NO SE VE (06/11/2026). El dueño: "en el original yo no
	veo todo el camino que viene en el horizonte; lo que no estoy viendo,
	tanto muy lejos como lo que la línea ya pasó, que no gaste procesador y
	se quite". Cada objeto de arriba del escenario (no el fondo) entra o sale
	del mundo según lo lejos que está de la cabeza: delante hasta `ahead`
	studs, detrás hasta `behind` (mirando por `look`, la diagonal de la
	cámara). Lo escondido se guarda en una carpeta fuera del mundo y
	Stage.update no lo anima. Se llama unas veces por segundo.
]]
Stage.CULL_AHEAD = 340
Stage.CULL_BEHIND = 110
function Stage.cull(stage, head, look, ahead, behind)
	if not stage or not stage.model or not head then
		return
	end
	ahead = ahead or Stage.CULL_AHEAD
	behind = behind or Stage.CULL_BEHIND
	if not stage.cullList then
		stage.cullList = {}
		stage.hiddenSet = {}
		stage.hiddenFolder = Instance.new("Folder")
		stage.hiddenFolder.Name = "DL_Hidden"
		for _, child in ipairs(stage.model:GetChildren()) do
			local keep = child:IsA("BasePart") and child:GetAttribute("Backdrop") == true
			if not keep and (child:IsA("BasePart") or child:IsA("Model")) then
				local cf, size
				if child:IsA("Model") then
					cf, size = child:GetBoundingBox()
				else
					cf, size = child.CFrame, child.Size
				end
				local r = math.max(size.X, size.Z) * 0.5
				-- lo enorme (más de 600) no se esconde: no se sabe dónde está
				if r < 300 then
					table.insert(stage.cullList, { obj = child, x = cf.Position.X, z = cf.Position.Z, r = r, shown = true })
				end
			end
		end
	end
	local lx, lz = 1, 1
	if look and look.Magnitude > 1e-3 then
		local flat = Vector3.new(look.X, 0, look.Z)
		if flat.Magnitude > 1e-3 then
			flat = flat.Unit
			lx, lz = flat.X, flat.Z
		end
	else
		lx, lz = 0.7071, 0.7071
	end
	local hx, hz = head.X, head.Z
	for _, e in ipairs(stage.cullList) do
		local dx, dz = e.x - hx, e.z - hz
		local dist = math.sqrt(dx * dx + dz * dz) - e.r
		local along = dx * lx + dz * lz
		local show = dist < ahead and (along + e.r) > -behind
		if show ~= e.shown then
			e.shown = show
			if show then
				e.obj.Parent = stage.model
				stage.hiddenSet[e.obj] = nil
			else
				e.obj.Parent = stage.hiddenFolder
				stage.hiddenSet[e.obj] = true
			end
		end
	end
end

function Stage.destroy(stage)
	if stage and stage.model then
		stage.model:Destroy()
	end
	if stage and stage.hiddenFolder then
		stage.hiddenFolder:Destroy()
	end
end

return Stage
