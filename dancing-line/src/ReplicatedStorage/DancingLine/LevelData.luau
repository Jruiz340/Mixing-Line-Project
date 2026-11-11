--[[
	LevelData
	Un nivel del EDITOR es datos puros (una tabla que cabe en JSON), no
	instancias: por eso se puede guardar en un DataStore desde Play, desde el
	juego publicado en cualquier dispositivo, y volver a construir en
	cualquier maquina. Aqui vive el formato, la validacion, y las dos
	conversiones: de un escenario de Studio a datos, y de datos a un Model
	que Stage anima y World juzga.

	Formato (version 1):
	  {
	    version = 1,
	    meta = { name, theme, audioId, bpm, firstBeatOffset, studsPerBeat,
	             difficulty?, author = { userId, name }, updated,
	             channels? = { { id = 1..16, c = {r,g,b} }, ... },
	             beats? = { t, ... },         -- marcas de golpe del autor
	             length?, solution?, verifiedAt? },  -- los pone el servidor al verificar
	    turns = {},                          -- vacio: los giros marcados ya no existen
	    objects = { obj, ... },               -- ver abajo
	  }

	Un objeto es una parte o un grupo de partes (un Model que se anima junto):
	  { t = "part", shape = "Block"|"Wedge"|"Cylinder"|"Ball"|"CornerWedge",
	    p = {x,y,z}, r = {rx,ry,rz} (grados), s = {sx,sy,sz},
	    c = {r,g,b} (0..255), m = "SmoothPlastic", tr = 0,
	    n = "nombre", g = grupo, gs = { mas grupos }, a = { atributos de Stage } }
	  { t = "model", n = "nombre", g = grupo, a = {...}, parts = { part, ... } }

	Canales de color: una pieza (o un Model entero) con el atributo
	Channel = N toma al construirse el color del canal N de meta.channels
	(su `c` queda como respaldo). Cambiar un canal cambia todas sus piezas.

	Los atributos (a) son exactamente los que documenta Stage.luau: Anim, At,
	Duration, Easing, From, Speed, Amplitude, Solid, Floor, CameraKey,
	SkyKey, Offset, LookAhead, Fov, Blend, Fog, Ambient, Target (una parte con
	Target = numero de grupo es un trigger sobre los objetos con ese g). Los
	grupos son numeros (1..9999), como en Geometry Dash; una pieza tiene uno
	principal (g) y hasta nueve mas (gs, ver Groups). Los Vector3 y
	Color3 viajan como listas de numeros.
]]

local Config = require(script.Parent.Config)
local Groups = require(script.Parent.Groups)

local LevelData = {}

LevelData.VERSION = 1

-- Topes: protegen a quien juega (partes por nivel) y al DataStore.
LevelData.MAX_OBJECTS = 4000
LevelData.MAX_PARTS = 6000
LevelData.MAX_TURNS = 1500
LevelData.MAX_NAME = 40
LevelData.MAX_CHANNELS = 16

local SHAPES = { Block = true, Wedge = true, Cylinder = true, Ball = true, CornerWedge = true }

local ATTRIBUTES = {
	Anim = "string", At = "number", Duration = "number", Easing = "string",
	From = "vector", Speed = "number", Amplitude = "number",
	Solid = "boolean", Floor = "boolean",
	CameraKey = "boolean", Offset = "vector", LookAhead = "number", Fov = "number", Blend = "number",
	SkyKey = "boolean", Fog = "color", Ambient = "color", Clock = "number",
	Target = "number",
	Channel = "number",
	-- E3: transformaciones y animaciones por cercania (ver Stage).
	Move = "vector", Turn = "vector", Scale = "number", Fade = "number", Tint = "color",
	Area = "number", Spread = "number", TargetChannel = "number",
	-- E4: camara (Roll, Shake) y post-proceso de las claves de cielo.
	Roll = "number", Shake = "number",
	Bloom = "number", Blur = "number", Saturation = "number", Contrast = "number", Brightness = "number",
	-- E4: particulas y sonidos (marcadores).
	Emit = "string", Rate = "number", Sfx = "string", Volume = "number",
	Text = "string",
	-- (04/11/2026) Label: un texto pintado en la cara de arriba de la pieza
	-- (los marcadores de % del suelo, letreros). No es un marcador: se ve.
	Label = "string",
	-- (06/11/2026) Como en el original: el color del texto (el de la
	-- superficie, más oscuro) y en qué cara va ("Top", "Front", "Left"...:
	-- en el suelo o en la cara de un bloque). Y el SELLO DE CORONA: una
	-- corona dibujada en la cara de arriba, apagada, que se enciende cuando la
	-- línea coge SU corona (Emblem = dónde está esa corona). Ver LineFx.
	LabelColor = "color", LabelFace = "string", Emblem = "vector",
	-- (05/11/2026) Backdrop: el FONDO del nivel (un plano hondo y paredes
	-- lejanas). Stage lo pinta del color del cielo en cada momento: así el
	-- nivel flota en un solo color, como en las referencias.
	Backdrop = "boolean",
	-- E5: marcadores de juego.
	Diamond = "boolean", Crown = "boolean", Checkpoint = "boolean",
	-- Impulso: `Rise` es cuanto sube (ver Run); de ahi cae con la gravedad.
	-- Height, Span y Land son los nombres viejos: se leen para no romper
	-- niveles guardados antes (Height vale como Rise), y no hacen nada mas.
	Jump = "boolean", Height = "number", Span = "number", Land = "number", Rise = "number",
	--[[
		EL MODELO NUEVO (ver Run y el README). Donde empieza el nivel, donde
		acaba, y los triggers que giran la linea o le cambian la velocidad.
		  Start      la pieza es la salida (hacia donde mira es por donde sale)
		  Finish     entrar en ella es ganar
		  TurnHere   si el jugador toca DENTRO de su caja, gira a este lado
		             (1 derecha, -1 izquierda) en vez de alternar
		  TurnWhen   lo mismo por tiempo: si toca entre At y At + Duration
		  SpeedHere  al pisarla, la linea pasa a ir a esta velocidad
		  SpeedWhen  lo mismo, pero en el segundo `At` de la cancion

		Los nombres llevan "Here" y "When" porque `Turn` y `Speed` a secas ya
		eran de las animaciones (el giro y la velocidad de una pieza animada),
		y reusarlos rompia los niveles con animaciones.
	]]
	Start = "boolean", Finish = "boolean", TurnHere = "number", TurnWhen = "number",
	SpeedHere = "number", SpeedWhen = "number",
}

local ANIMS = {
	rise = true, drop = true, appear = true, vanish = true, slide = true, grow = true, spin = true, pulse = true, bob = true,
	move = true, turn = true, scale = true, fade = true, tint = true, key = true,
}
local EASINGS = { out = true, ["in"] = true, inout = true, back = true, linear = true }

----------------------------------------------------------------------
-- Conversiones de valores
----------------------------------------------------------------------

local function v3(list)
	return Vector3.new(list[1], list[2], list[3])
end

local function listOf(v)
	return { v.X, v.Y, v.Z }
end

local function c3(list)
	return Color3.fromRGB(list[1], list[2], list[3])
end

local function listOfColor(c)
	return { math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5) }
end

local function round(n, places)
	local m = 10 ^ (places or 3)
	return math.floor(n * m + 0.5) / m
end

----------------------------------------------------------------------
-- Nuevo nivel
----------------------------------------------------------------------

-- Un nivel vacio con los datos de un nivel del juego como plantilla (o
-- valores sensatos si no se da ninguno).
local function deepCopy(value)
	if typeof(value) ~= "table" then
		return value
	end
	local out = {}
	for k, v in pairs(value) do
		out[k] = deepCopy(v)
	end
	return out
end

function LevelData.new(template, author)
	template = template or {}
	-- Las piezas de la plantilla (al copiar un nivel), cada una suya.
	local objects = {}
	if typeof(template.objects) == "table" then
		for i, obj in ipairs(template.objects) do
			objects[i] = deepCopy(obj)
		end
	end
	return {
		version = LevelData.VERSION,
		meta = {
			name = template.name or "Nivel nuevo",
			theme = template.theme or Config.defaultTheme,
			audioId = template.audioId or "",
			bpm = template.bpm or 120,
			firstBeatOffset = template.firstBeatOffset or 0,
			-- (05/11/2026: de 7 a 12; el dueño: "la velocidad es hiper lenta,
			-- debe ser como la del original, más ligera": 24 studs/s a 120 BPM)
			studsPerBeat = template.studsPerBeat or 12,
			difficulty = template.difficulty or "media",
			author = author,
			updated = os.time(),
		},
		-- Ya no hay giros marcados (EL MODELO NUEVO): la lista queda vacia
		-- por compatibilidad con el formato guardado.
		turns = {},
		objects = objects,
	}
end

-- La tabla de nivel que entiende Chart (y todo lo demas), con los datos
-- del escenario colgados en `scene`.
function LevelData.toLevel(data, id)
	return {
		name = data.meta.name,
		theme = data.meta.theme,
		audioId = data.meta.audioId,
		bpm = data.meta.bpm,
		firstBeatOffset = data.meta.firstBeatOffset,
		studsPerBeat = data.meta.studsPerBeat,
		turns = data.turns,
		-- Lo que dura y con que toques lo completo su autor (los pone el
		-- servidor al verificarlo; ver EditorStore.verify).
		length = data.meta.length,
		solution = data.meta.solution,
		scene = data,
		dataId = id,
	}
end

----------------------------------------------------------------------
-- Validacion (la frontera: lo que llega de un cliente no se cree)
----------------------------------------------------------------------

local function number(v, min, max, default)
	if typeof(v) ~= "number" or v ~= v then
		return default
	end
	return math.clamp(v, min, max)
end

local function cleanVector(v)
	if typeof(v) ~= "table" then
		return nil
	end
	local x, y, z = tonumber(v[1]), tonumber(v[2]), tonumber(v[3])
	if not x or not y or not z or x ~= x or y ~= y or z ~= z then
		return nil
	end
	return { math.clamp(x, -5000, 5000), math.clamp(y, -5000, 5000), math.clamp(z, -5000, 5000) }
end

local function cleanColor(v)
	if typeof(v) ~= "table" then
		return nil
	end
	local r, g, b = tonumber(v[1]), tonumber(v[2]), tonumber(v[3])
	if not r or not g or not b then
		return nil
	end
	return { math.clamp(math.floor(r), 0, 255), math.clamp(math.floor(g), 0, 255), math.clamp(math.floor(b), 0, 255) }
end

-- Lo mas largo que puede ser un texto en pantalla (marcador Text).
LevelData.MAX_TEXT = 90

local function cleanAttributes(a)
	if typeof(a) ~= "table" then
		return nil
	end
	local out = {}
	local any = false
	for key, kind in pairs(ATTRIBUTES) do
		local v = a[key]
		if v ~= nil then
			local ok = nil
			if kind == "number" then
				ok = number(v, -100000, 100000, nil)
			elseif kind == "boolean" then
				ok = v == true or nil
			elseif kind == "string" then
				if typeof(v) == "string" and #v <= (key == "Text" and LevelData.MAX_TEXT or 24) then
					if key == "Anim" then
						ok = ANIMS[v] and v or nil
					elseif key == "Easing" then
						ok = EASINGS[v] and v or nil
					else
						ok = v
					end
				end
			elseif kind == "vector" then
				ok = cleanVector(v)
			elseif kind == "color" then
				ok = cleanColor(v)
			end
			if ok ~= nil then
				out[key] = ok
				any = true
			end
		end
	end
	return any and out or nil
end

-- Los canales de color del nivel: { {id, c}, ... } con ids 1..MAX sin
-- repetir. nil si no hay ninguno valido.
-- Las marcas de golpe del editor (meta.beats): segundos de la cancion que
-- no son giros, para atar animaciones a la musica. En orden, sin repetir.
LevelData.MAX_BEATS = 400
local function cleanBeats(raw)
	if typeof(raw) ~= "table" then
		return nil
	end
	local out = {}
	for _, t in ipairs(raw) do
		if typeof(t) == "number" and t == t and t >= 0 and t <= 3600 and #out < LevelData.MAX_BEATS then
			table.insert(out, math.floor(t * 1000 + 0.5) / 1000)
		end
	end
	table.sort(out)
	local unique = {}
	for _, t in ipairs(out) do
		if unique[#unique] ~= t then
			table.insert(unique, t)
		end
	end
	return #unique > 0 and unique or nil
end
LevelData.cleanBeats = cleanBeats

--[[
	La solucion de un nivel: los segundos en que su autor toco para
	completarlo. Tal cual (sin redondear: la simulacion la repite al paso
	exacto), en orden estricto y con tope. Si algo no cuadra, no hay solucion:
	una solucion rota no prueba nada.
]]
LevelData.MAX_SOLUTION = 6000
local function cleanSolution(raw)
	if typeof(raw) ~= "table" or #raw == 0 or #raw > LevelData.MAX_SOLUTION then
		return nil
	end
	local out, previous = {}, -math.huge
	for i = 1, #raw do
		local t = raw[i]
		if typeof(t) ~= "number" or t ~= t or t < 0 or t > 3600 or t <= previous then
			return nil
		end
		out[i] = t
		previous = t
	end
	return out
end
LevelData.cleanSolution = cleanSolution

local function cleanChannels(raw)
	if typeof(raw) ~= "table" then
		return nil
	end
	local out, seen = {}, {}
	for _, entry in ipairs(raw) do
		if typeof(entry) == "table" and #out < LevelData.MAX_CHANNELS then
			local id = tonumber(entry.id)
			local c = cleanColor(entry.c)
			if id and id == math.floor(id) and id >= 1 and id <= LevelData.MAX_CHANNELS and not seen[id] and c then
				seen[id] = true
				table.insert(out, { id = id, c = c })
			end
		end
	end
	return #out > 0 and out or nil
end

-- Los grupos extra de un objeto (gs), limpios; nil si no tiene.
local function cleanGs(raw, primary)
	local list = Groups.clean(raw, primary)
	return #list > 0 and list or nil
end

local function cleanPart(obj, counter)
	counter.parts += 1
	if counter.parts > LevelData.MAX_PARTS then
		return nil
	end
	local shape = typeof(obj.shape) == "string" and SHAPES[obj.shape] and obj.shape or "Block"
	local p = cleanVector(obj.p)
	if not p then
		return nil
	end
	local s = cleanVector(obj.s) or { 4, 1, 4 }
	s = { math.clamp(s[1], 0.05, 2048), math.clamp(s[2], 0.05, 2048), math.clamp(s[3], 0.05, 2048) }
	local part = {
		t = "part",
		shape = shape,
		p = p,
		r = cleanVector(obj.r) or { 0, 0, 0 },
		s = s,
		c = cleanColor(obj.c) or { 200, 200, 200 },
		m = (typeof(obj.m) == "string" and #obj.m <= 24) and obj.m or "SmoothPlastic",
		tr = number(obj.tr, 0, 1, 0),
		n = (typeof(obj.n) == "string" and #obj.n <= 40) and obj.n or nil,
		g = number(obj.g, 0, 9999, nil),
		a = cleanAttributes(obj.a),
	}
	part.gs = cleanGs(obj.gs, part.g)
	-- Material: solo los que existen.
	if not pcall(function() return Enum.Material[part.m] end) then
		part.m = "SmoothPlastic"
	end
	return part
end

--[[
	Revisa un nivel que llego de un cliente y devuelve uno reconstruido
	desde cero (nunca la tabla original), o nil y el motivo.
]]
function LevelData.sanitize(raw)
	if typeof(raw) ~= "table" or typeof(raw.meta) ~= "table" then
		return nil, "formato invalido"
	end
	local meta = raw.meta
	local name = typeof(meta.name) == "string" and meta.name or "Nivel"
	name = name:sub(1, LevelData.MAX_NAME)
	if #name == 0 then
		name = "Nivel"
	end
	local theme = (typeof(meta.theme) == "string" and Config.themes[meta.theme]) and meta.theme or Config.defaultTheme

	-- El audio se reconstruye desde sus digitos: nunca se guarda el texto.
	local audio = ""
	if typeof(meta.audioId) == "string" then
		local digits = meta.audioId:match("(%d+)")
		if digits and #digits <= 20 then
			audio = "rbxassetid://" .. digits
		end
	end

	local turns = {}
	if typeof(raw.turns) == "table" then
		local previous = 0
		for i, t in ipairs(raw.turns) do
			if i > LevelData.MAX_TURNS then
				return nil, "demasiados giros"
			end
			if typeof(t) ~= "number" or t ~= t or t <= previous or t > 3600 then
				return nil, "giros invalidos"
			end
			turns[i] = round(t, 4)
			previous = t
		end
	end

	local objects: { any } = {}
	local counter = { parts = 0 }
	if typeof(raw.objects) == "table" then
		for i, obj in ipairs(raw.objects) do
			if i > LevelData.MAX_OBJECTS then
				return nil, "demasiados objetos"
			end
			if typeof(obj) == "table" then
				if obj.t == "model" and typeof(obj.parts) == "table" then
					local parts = {}
					for _, sub in ipairs(obj.parts) do
						if typeof(sub) == "table" then
							local part = cleanPart(sub, counter)
							if part then
								table.insert(parts, part)
							end
						end
					end
					if #parts > 0 then
						local g = number(obj.g, 0, 9999, nil)
						table.insert(objects, {
							t = "model",
							n = (typeof(obj.n) == "string" and #obj.n <= 40) and obj.n or nil,
							g = g,
							gs = cleanGs(obj.gs, g),
							a = cleanAttributes(obj.a),
							parts = parts,
						})
					end
				elseif obj.t == "prefab" and typeof(obj.name) == "string" and #obj.name <= 40 then
					-- Un prefab se guarda por referencia (mallas y uniones no se
					-- reconstruyen desde datos): nombre, sitio y atributos.
					local p = cleanVector(obj.p)
					if p then
						counter.parts += 1
						local g = number(obj.g, 0, 9999, nil)
						table.insert(objects, {
							t = "prefab",
							name = obj.name,
							p = p,
							r = cleanVector(obj.r) or { 0, 0, 0 },
							-- (11/11/2026) sc: escala del prefab (los modelos de los
							-- niveles: un mismo modelo, grande al fondo o pequeño cerca)
							sc = number(obj.sc, 0.05, 40, nil),
							g = g,
							gs = cleanGs(obj.gs, g),
							a = cleanAttributes(obj.a),
						})
					end
				else
					local part = cleanPart(obj, counter)
					if part then
						table.insert(objects, part)
					end
				end
			end
		end
	end

	return {
		version = LevelData.VERSION,
		meta = {
			name = name,
			theme = theme,
			audioId = audio,
			bpm = number(meta.bpm, 20, 400, 120),
			firstBeatOffset = number(meta.firstBeatOffset, -10, 60, 0),
			studsPerBeat = number(meta.studsPerBeat, 1, 40, 12),
			difficulty = (typeof(meta.difficulty) == "string" and #meta.difficulty <= 12) and meta.difficulty or "media",
			author = typeof(meta.author) == "table" and {
				userId = number(meta.author.userId, 0, 1e12, 0),
				name = typeof(meta.author.name) == "string" and meta.author.name:sub(1, 40) or "",
			} or nil,
			updated = number(meta.updated, 0, 1e12, 0),
			-- El guardado (updated) que su autor completo jugando; lo pone
			-- el servidor (ver EditorStore), nunca un cliente.
			verifiedAt = meta.verifiedAt ~= nil and number(meta.verifiedAt, 0, 1e12, nil) or nil,
			--[[
				Lo que dura el nivel y su SOLUCION (los toques con los que su
				autor lo completo). Los pone el servidor al verificarlo (ver
				EditorStore.verify), igual que verifiedAt: EditorService los
				borra de lo que manda un cliente. La duracion da el porcentaje
				del HUD y del record; la solucion es la prueba de que el nivel
				se puede pasar.
			]]
			length = meta.length ~= nil and number(meta.length, 0.1, 3600, nil) or nil,
			solution = cleanSolution(meta.solution),
			channels = cleanChannels(meta.channels),
			beats = cleanBeats(meta.beats),
		},
		turns = turns,
		objects = objects,
	}
end

--[[
	Verificado: su autor lo completo DESPUES del ultimo guardado. Cualquier
	cambio guardado lo deja sin verificar hasta volver a completarlo; solo
	un nivel verificado se puede hacer oficial (E5).
]]
function LevelData.isVerified(data)
	local meta = typeof(data) == "table" and data.meta
	return typeof(meta) == "table" and meta.verifiedAt ~= nil and meta.verifiedAt == meta.updated
end

----------------------------------------------------------------------
-- Studio -> datos
----------------------------------------------------------------------

local function readAttributes(instance)
	local a = {}
	local any = false
	for key, kind in pairs(ATTRIBUTES) do
		local v = instance:GetAttribute(key)
		if v ~= nil then
			if kind == "vector" and typeof(v) == "Vector3" then
				a[key] = listOf(v)
				any = true
			elseif kind == "color" and typeof(v) == "Color3" then
				a[key] = listOfColor(v)
				any = true
			elseif kind == "number" and typeof(v) == "number" then
				a[key] = v
				any = true
			elseif kind == "boolean" and typeof(v) == "boolean" then
				a[key] = v
				any = true
			elseif kind == "string" and typeof(v) == "string" then
				a[key] = v
				any = true
			end
		end
	end
	return any and a or nil
end

local function partToData(part)
	local shape = "Block"
	if part:IsA("WedgePart") then
		shape = "Wedge"
	elseif part:IsA("CornerWedgePart") then
		shape = "CornerWedge"
	elseif part:IsA("Part") then
		shape = part.Shape.Name
		if not SHAPES[shape] then
			shape = "Block"
		end
	end
	local rx, ry, rz = part.CFrame:ToOrientation()
	local position = part.CFrame.Position
	return {
		t = "part",
		shape = shape,
		p = { round(position.X), round(position.Y), round(position.Z) },
		r = { round(math.deg(rx), 2), round(math.deg(ry), 2), round(math.deg(rz), 2) },
		s = { round(part.Size.X), round(part.Size.Y), round(part.Size.Z) },
		c = listOfColor(part.Color),
		m = part.Material.Name,
		tr = round(part.Transparency, 2),
		n = part.Name ~= "Part" and part.Name or nil,
		g = part:GetAttribute("Group"),
		gs = cleanGs(part:GetAttribute("Groups"), part:GetAttribute("Group")),
		a = readAttributes(part),
	}
end

--[[
	Un objeto del escenario en el formato: una parte suelta, un prefab (por
	referencia) o un Model con sus partes (un arbol, un grupo: una sola
	pieza que se mueve junta y que puede animarse entera). nil si no es
	ninguna de esas cosas (o es un Model sin partes).
]]
function LevelData.objectToData(child)
	if child:IsA("BasePart") then
		return partToData(child)
	elseif child:IsA("Model") and typeof(child:GetAttribute("Prefab")) == "string" then
		-- Colocado desde el catalogo "Mis prefabs": se guarda la referencia.
		local pivot = child:GetPivot()
		local rx, ry, rz = pivot:ToOrientation()
		return {
			t = "prefab",
			name = child:GetAttribute("Prefab"),
			p = { round(pivot.Position.X), round(pivot.Position.Y), round(pivot.Position.Z) },
			r = { round(math.deg(rx), 2), round(math.deg(ry), 2), round(math.deg(rz), 2) },
			sc = child:GetAttribute("PrefabScale"),
			g = child:GetAttribute("Group"),
			gs = cleanGs(child:GetAttribute("Groups"), child:GetAttribute("Group")),
			a = readAttributes(child),
		}
	elseif child:IsA("Model") then
		local parts = {}
		for _, d in ipairs(child:GetDescendants()) do
			if d:IsA("BasePart") then
				table.insert(parts, partToData(d))
			end
		end
		if #parts > 0 then
			return {
				t = "model",
				n = child.Name,
				g = child:GetAttribute("Group"),
				gs = cleanGs(child:GetAttribute("Groups"), child:GetAttribute("Group")),
				a = readAttributes(child),
				parts = parts,
			}
		end
	end
	return nil
end

--[[
	Convierte un escenario (un Model) en la lista de objetos del formato
	(ver objectToData); las carpetas se recorren.
]]
function LevelData.objectsFromModel(model)
	local objects = {}
	local function scan(container)
		for _, child in ipairs(container:GetChildren()) do
			if child:IsA("Folder") then
				scan(child)
			else
				local obj = LevelData.objectToData(child)
				if obj then
					table.insert(objects, obj)
				end
			end
		end
	end
	scan(model)
	return objects
end

----------------------------------------------------------------------
-- Datos -> Model
----------------------------------------------------------------------

local function applyAttributes(instance, a)
	if not a then
		return
	end
	for key, kind in pairs(ATTRIBUTES) do
		local v = a[key]
		if v ~= nil then
			if kind == "vector" then
				instance:SetAttribute(key, v3(v))
			elseif kind == "color" then
				instance:SetAttribute(key, c3(v))
			else
				instance:SetAttribute(key, v)
			end
		end
	end
end

local function buildPart(obj, parent)
	local part
	if obj.shape == "Wedge" then
		part = Instance.new("WedgePart")
	elseif obj.shape == "CornerWedge" then
		part = Instance.new("CornerWedgePart")
	else
		part = Instance.new("Part")
		part.Shape = Enum.PartType[obj.shape] or Enum.PartType.Block
	end
	part.Name = obj.n or "Part"
	part.Anchored = true
	part.CanCollide = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Size = v3(obj.s)
	part.CFrame = CFrame.new(v3(obj.p)) * CFrame.fromOrientation(math.rad(obj.r[1]), math.rad(obj.r[2]), math.rad(obj.r[3]))
	part.Color = c3(obj.c)
	local ok, material = pcall(function() return Enum.Material[obj.m] end)
	part.Material = ok and material or Enum.Material.SmoothPlastic
	part.Transparency = obj.tr or 0
	if obj.g then
		part:SetAttribute("Group", obj.g)
	end
	if obj.gs then
		part:SetAttribute("Groups", Groups.format(obj.gs))
	end
	applyAttributes(part, obj.a)
	if obj.a and typeof(obj.a.Label) == "string" and obj.a.Label ~= "" then
		local color = typeof(obj.a.LabelColor) == "table" and c3(obj.a.LabelColor) or nil
		LevelData.paintLabel(part, obj.a.Label, color, obj.a.LabelFace)
	end
	if obj.a and typeof(obj.a.Emblem) == "table" then
		LevelData.paintEmblem(part)
	end
	part.Parent = parent
	return part
end

--[[
	EL TEXTO PINTADO (Label): letras grandes sobre la cara de arriba, como
	pintura sobre la piedra (un poco transparentes, sin fondo). Para los
	marcadores de % del suelo, que el informe pide dentro del decorado y no
	flotando.
]]
-- (06/11/2026) color: el de la superficie oscurecido (lo pone el kit);
-- face: la cara ("Top" si falta). Letra FINA, como la del original.
function LevelData.paintLabel(part, text, color, face)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "DL_Label"
	local okFace, normal = pcall(function()
		return Enum.NormalId[face or "Top"]
	end)
	gui.Face = (okFace and normal) or Enum.NormalId.Top
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	-- (pocos píxeles por stud: el texto automático no pasa de 100 px; a 8, el
	-- % del suelo puede medir 12 studs de alto, grande como en el original)
	gui.PixelsPerStud = color and 8 or 24
	gui.LightInfluence = 0.6
	gui.Parent = part
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = color and Enum.Font.Gotham or Enum.Font.GothamBlack
	if color then
		pcall(function()
			label.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Light)
		end)
	end
	label.TextScaled = true
	label.TextColor3 = color or Color3.fromRGB(58, 44, 34)
	label.TextTransparency = color and 0.08 or 0.25
	label.Text = text
	label.Parent = gui
	return gui
end

--[[
	EL SELLO DE CORONA (06/11/2026): la corona de los iconos del juego
	dibujada en la cara de arriba, oscura y medio transparente (el
	"contorno" del original). LineFx la enciende cuando la línea coge la
	corona del atributo Emblem, y la apaga al volver a empezar.
]]
function LevelData.paintEmblem(part)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "DL_Emblem"
	gui.Face = Enum.NormalId.Top
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 16
	gui.LightInfluence = 0.4
	gui.Parent = part
	local img = Instance.new("ImageLabel")
	img.Name = "Crown"
	img.BackgroundTransparency = 1
	img.Size = UDim2.fromScale(1, 1)
	img.ScaleType = Enum.ScaleType.Fit
	pcall(function()
		local Icons = require(script.Parent:WaitForChild("Icons"))
		Icons.apply(img, "crown")
	end)
	img.ImageColor3 = Color3.fromRGB(60, 56, 80)
	img.ImageTransparency = 0.55
	img.Parent = gui
	return gui
end

-- Un objeto de los datos, construido dentro de parent. Devuelve la
-- instancia (nil si es un prefab que ya no existe).
function LevelData.buildObject(obj, parent)
	if obj.t == "model" then
		local group = Instance.new("Model")
		group.Name = obj.n or "Group"
		if obj.g then
			group:SetAttribute("Group", obj.g)
		end
		if obj.gs then
			group:SetAttribute("Groups", Groups.format(obj.gs))
		end
		applyAttributes(group, obj.a)
		for _, sub in ipairs(obj.parts or {}) do
			buildPart(sub, group)
		end
		group.Parent = parent
		return group
	elseif obj.t == "prefab" then
		local clone = LevelData.clonePrefab(obj.name)
		if clone then
			if obj.sc and obj.sc ~= 1 then
				clone:ScaleTo(obj.sc)
				clone:SetAttribute("PrefabScale", obj.sc)
			end
			clone:PivotTo(CFrame.new(v3(obj.p)) * CFrame.fromOrientation(math.rad(obj.r[1]), math.rad(obj.r[2]), math.rad(obj.r[3])))
			if obj.g then
				clone:SetAttribute("Group", obj.g)
			end
			if obj.gs then
				clone:SetAttribute("Groups", Groups.format(obj.gs))
			end
			applyAttributes(clone, obj.a)
			clone.Parent = parent
		end
		return clone
	end
	return buildPart(obj, parent)
end

-- El Model del escenario a partir de los datos. Es lo que Stage anima y
-- lo que World juzga; identico en cliente y servidor.
function LevelData.buildModel(data, name)
	local model = Instance.new("Model")
	model.Name = name or "Scene"
	for _, obj in ipairs(data.objects or {}) do
		LevelData.buildObject(obj, model)
	end
	LevelData.applyChannels(model, data.meta and data.meta.channels)
	return model
end

-- El color de un canal (Color3) o nil.
function LevelData.channelColor(channels, id)
	for _, entry in ipairs(channels or {}) do
		if entry.id == id then
			return c3(entry.c)
		end
	end
	return nil
end

--[[
	Pinta cada pieza con el color de su canal. El canal puede estar en la
	parte o en el objeto que la contiene (un Model entero en un canal); el
	de la parte manda. Con `only`, solo toca las de ese canal. Devuelve
	cuantas partes pinto.
]]
function LevelData.applyChannels(model, channels, only)
	if not channels or #channels == 0 then
		return 0
	end
	local n = 0
	local function paint(part, inherited)
		local id = tonumber(part:GetAttribute("Channel")) or inherited
		if id and (not only or id == only) then
			local color = LevelData.channelColor(channels, id)
			if color then
				part.Color = color
				n += 1
			end
		end
	end
	for _, obj in ipairs(model:GetChildren()) do
		if obj:IsA("BasePart") then
			paint(obj, nil)
		elseif obj:IsA("Model") then
			local inherited = tonumber(obj:GetAttribute("Channel"))
			for _, d in ipairs(obj:GetDescendants()) do
				if d:IsA("BasePart") then
					paint(d, inherited)
				end
			end
		end
	end
	return n
end

-- Pone el color de un canal en la lista (lo crea si no existe).
function LevelData.setChannel(channels, id, color)
	local c = listOfColor(color)
	for _, entry in ipairs(channels) do
		if entry.id == id then
			entry.c = c
			return channels
		end
	end
	table.insert(channels, { id = id, c = c })
	table.sort(channels, function(a, b) return a.id < b.id end)
	return channels
end

--[[
	Un prefab listo para colocar: clonado de ReplicatedStorage.Prefabs,
	anclado, sin scripts, con el pivote en la base (el centro de abajo de su
	caja) para que apoyarlo en el suelo sea ponerlo en y = 0. nil si no
	existe (por ejemplo, un prefab borrado despues de usarlo).
]]
function LevelData.clonePrefab(name)
	local folder = game:GetService("ReplicatedStorage"):FindFirstChild("Prefabs")
	local source = folder and folder:FindFirstChild(name)
	if not source or not source:IsA("Model") then
		warn("[LevelData] prefab no encontrado: " .. tostring(name))
		return nil
	end
	local clone = source:Clone()
	clone:SetAttribute("Prefab", name)
	for _, d in ipairs(clone:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
		elseif d:IsA("BaseScript") then
			d:Destroy()
		end
	end
	local cf, size = clone:GetBoundingBox()
	clone.WorldPivot = CFrame.new(cf.Position - Vector3.new(0, size.Y / 2, 0))
	return clone
end

return LevelData
