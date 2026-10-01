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

	  Juez: lo que se construye tambien puede contar para morir o para pisar
	    Solid  true  chocar con esta parte mata (caja en XZ)
	    Floor  true  esta parte es suelo: la linea puede ir por encima

	  Claves de camara: cualquier parte con CameraKey = true
	    At, Offset (Vector3), LookAhead (number), Fov (number), Blend (segundos)
	    Entre clave y clave la camara pasa de una a otra durante Blend.

	  Claves de cielo: cualquier parte con SkyKey = true
	    At, Fog (Color3), Ambient (Color3), Blend
	    Cambia el color del fondo y la luz: el "cambio de color en el drop".

	Como todo sale del tiempo de la cancion, no hay estado acumulado: en
	cualquier instante t el escenario se ve igual, se llegue como se llegue.
	Por eso reintentar, pausar o previsualizar desde el segundo X funcionan
	solos.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")

local Groups = require(script.Parent.Groups)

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
	return { x0 = x0, x1 = x1, z0 = z0, z1 = z1 }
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

function Stage.judge(level, levelId)
	local model = Stage.find(level, levelId)
	local floors, solids = {}, {}
	if not model then
		return floors, solids
	end
	-- Los triggers por grupo: desde cuando entra y desde cuando sale un
	-- grupo, para los solidos que no tienen animacion propia.
	local groupWindow = {}
	for _, part in ipairs(model:GetDescendants()) do
		if part:IsA("BasePart") and part:GetAttribute("Target") ~= nil then
			local target = part:GetAttribute("Target")
			local anim = part:GetAttribute("Anim")
			local at = tonumber(part:GetAttribute("At")) or 0
			local window = groupWindow[target] or {}
			groupWindow[target] = window
			if ENTRY_ANIMS[anim] then
				window.from = math.min(window.from or at, at)
			elseif EXIT_ANIMS[anim] then
				window.until_ = math.min(window.until_ or at, at)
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
				local anim, node = attrUp(part, model.Parent, "Anim")
				local at = node and tonumber(node:GetAttribute("At")) or 0
				if ENTRY_ANIMS[anim] then
					rect.from = at
				elseif EXIT_ANIMS[anim] then
					rect.until_ = at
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
						end
					end
					rect.from = rect.from or from
					rect.until_ = rect.until_ or until_
				end
				table.insert(solids, rect)
			end
		end
	end
	return floors, solids
end

-- Un solido bloquea el punto (x, z) con margen r en el instante t.
function Stage.blockedAt(solids, x, z, r, t)
	for _, s in ipairs(solids) do
		if (not s.from or t >= s.from) and (not s.until_ or t < s.until_) then
			if x >= s.x0 - r and x <= s.x1 + r and z >= s.z0 - r and z <= s.z1 + r then
				return s
			end
		end
	end
	return nil
end

----------------------------------------------------------------------
-- Escena (cliente)
----------------------------------------------------------------------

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

-- Devuelve un objeto a su sitio, tamano y transparencia base.
local function resetItem(item)
	for i, part in ipairs(item.parts) do
		part.Size = item.baseSize[i]
		part.CFrame = item.pivot * item.relative[i]
		part.Transparency = item.baseTransparency[i]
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
			-- Las claves y los triggers son marcadores: no se ven ni estorban.
			if part:GetAttribute("CameraKey") == true or part:GetAttribute("SkyKey") == true or part:GetAttribute("Target") ~= nil then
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
	local stage = { model = model, items = {}, resets = {}, cameraKeys = {}, skyKeys = {} }

	-- Un objeto (parte o Model) con la animacion que dice `source`: el
	-- objeto mismo, o un trigger que apunta a su grupo.
	local function register(object, source)
		local anim = source:GetAttribute("Anim")
		local parts = partsOf(object)
		if not anim or #parts == 0 then
			return
		end
		local pivot = object:IsA("Model") and object:GetPivot() or object.CFrame
		local item = {
			object = object,
			anim = anim,
			at = tonumber(source:GetAttribute("At")) or 0,
			duration = math.max(tonumber(source:GetAttribute("Duration")) or 0.6, 0.01),
			easing = source:GetAttribute("Easing") or "out",
			from = source:GetAttribute("From"),
			speed = tonumber(source:GetAttribute("Speed")) or 1,
			amplitude = tonumber(source:GetAttribute("Amplitude")) or 1,
			pivot = pivot,
			parts = parts,
			relative = {},
			baseSize = {},
			baseTransparency = {},
			height = 0,
		}
		for i, part in ipairs(parts) do
			item.relative[i] = pivot:ToObjectSpace(part.CFrame)
			item.baseSize[i] = part.Size
			item.baseTransparency[i] = part.Transparency
			item.height = math.max(item.height, part.Size.Y)
		end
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
				if child:GetAttribute("CameraKey") == true then
					table.insert(stage.cameraKeys, cameraKey(child))
				elseif child:GetAttribute("SkyKey") == true then
					table.insert(stage.skyKeys, {
						at = tonumber(child:GetAttribute("At")) or 0,
						fog = child:GetAttribute("Fog"),
						ambient = child:GetAttribute("Ambient"),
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
	end

	-- Por segundo: cuando un objeto tiene varias animaciones, la mas
	-- reciente es la que manda (se aplica despues).
	table.sort(stage.items, byTime)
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
function Stage.update(stage, t, beat)
	for _, item in ipairs(stage.resets) do
		resetItem(item)
	end
	for _, item in ipairs(stage.items) do
		local anim = item.anim
		local k = (t - item.at) / item.duration
		if not ENTRY[anim] and t < item.at then
			continue
		end
		-- Lo que entra, una vez entrado, se ve (aunque antes se hubiera ido).
		if ENTRY[anim] and anim ~= "appear" and t >= item.at then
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
function Stage.camera(stage, t, baseOffset, baseLookAhead, baseFov)
	if #stage.cameraKeys == 0 then
		return baseOffset, baseLookAhead, baseFov
	end
	return blendKeys(stage.cameraKeys, t, "offset", baseOffset),
		blendKeys(stage.cameraKeys, t, "lookAhead", baseLookAhead),
		blendKeys(stage.cameraKeys, t, "fov", baseFov)
end

-- Aplica las claves de cielo en t sobre los colores base del tema.
function Stage.sky(stage, t, baseFog, baseAmbient)
	if #stage.skyKeys == 0 then
		return
	end
	local fog = blendKeys(stage.skyKeys, t, "fog", baseFog)
	local ambient = blendKeys(stage.skyKeys, t, "ambient", baseAmbient)
	Lighting.FogColor = fog
	Lighting.Ambient = ambient
	Lighting.OutdoorAmbient = ambient
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmosphere then
		atmosphere.Color = fog
		atmosphere.Decay = fog
	end
end

-- Devuelve cada objeto a su sitio, tamano y transparencia originales.
function Stage.reset(stage)
	for _, item in ipairs(stage.items) do
		resetItem(item)
	end
end

function Stage.destroy(stage)
	if stage and stage.model then
		stage.model:Destroy()
	end
end

return Stage
