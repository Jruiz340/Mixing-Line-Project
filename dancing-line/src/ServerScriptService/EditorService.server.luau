--[[
	EditorService
	Los niveles del EDITOR: guardar, listar, cargar, borrar, y marcar como
	OFICIALES. Un nivel del editor es datos (LevelData) en un DataStore, por
	eso persiste desde Play en Studio y desde el juego publicado.

	Quien puede: lo decide EditorAccess (las cuentas de Config.editors, y
	todos si Config.editorOpen, con topes). Cada remoto lo comprueba aqui;
	la interfaz solo esconde el boton. Marcar OFICIAL es solo de
	Config.editors. Lo que llega de un cliente pasa por LevelData.sanitize:
	nunca se guarda la tabla original.

	Oficiales: un indice con los ids marcados. Al arrancar el servidor se
	cargan, se registran en Chart (como los de la comunidad) y se reparten
	a los clientes por GetOfficialLevels, con el escenario cargado aparte
	(EditorLoad) al ir a jugar, para que la lista sea ligera.

	Copias de seguridad: cada guardado aparta la version ANTERIOR en una
	copia rotativa (COPIES por nivel). Van en claves propias y no dentro
	del nivel, porque un DataStore tiene tope de tamano por clave y un
	nivel grande se lo comeria. El editor las lista y puede abrir una;
	restaurar no sobrescribe nada por su cuenta: abre la copia y decides.

	Claves:
	  DancingLine_EditorLevels_v1  L_<id>       -> datos del nivel
	                               B_<id>_<n>   -> copia de seguridad n
	                               H_<id>       -> { next, copies = {...} }
	  DancingLine_EditorIndex_v1   U_<userId>   -> { {id, name, updated}, ... }
	  DancingLine_Official_v1      index        -> { {id, world, order}, ... }
	  MixingLine_Shared_v1         C_<codigo>   -> { data, owner, id }
	                               S_<id>       -> codigo de ese nivel

	Compartir por codigo: el autor pide un codigo (EditorShare) y se guarda
	una FOTO del nivel tal como esta guardado; volver a pedirlo da el mismo
	codigo con la foto al dia. Otro jugador con permiso de editor escribe el
	codigo (EditorImport) y recibe una COPIA nueva en su lista, que pasa por
	el mismo guardado de siempre (topes, filtro, su nombre de autor). El
	original nunca se toca.

	ENVIAR A REVISION (06/10/2026, ver Submissions): el autor de un nivel
	verificado lo envia con su dificultad (EditorSubmit); el dueño ve la
	cola (ReviewList), juega cada uno (EditorLoad le deja abrir cualquiera)
	y decide (ReviewDecide): aceptar = oficial en un mundo, con estrellas,
	dificultad y, si quiere, "Diario" (entra al desafio diario); rechazar =
	con una nota. El autor ve como va en su lista (EditorList.review).
	  MixingLine_Review_v1         queue        -> la cola (Submissions)
	Los oficiales guardan ademas { daily, stars, difficulty }. Cada 5
	minutos cada servidor relee el indice de oficiales, para que lo que el
	dueño acepta en un servidor llegue a los demas sin reiniciarlos.
]]

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local TextService = game:GetService("TextService")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local Config = require(Modules:WaitForChild("Config"))
local Chart = require(Modules:WaitForChild("Chart"))
local LevelData = require(Modules:WaitForChild("LevelData"))
local EditorAccess = require(Modules:WaitForChild("EditorAccess"))
local ShareCode = require(Modules:WaitForChild("ShareCode"))
local Submissions = require(Modules:WaitForChild("Submissions"))

local EditorStore = require(script.Parent:WaitForChild("EditorStore"))

local Remotes = Modules:WaitForChild("Remotes")
-- Los remotos nuevos se crean si el proyecto aun no los trae (como en
-- ProgressService): un WaitForChild sin respuesta dejaria todo colgado.
local function remote(name)
	local r = Remotes:FindFirstChild(name)
	if not r then
		r = Instance.new("RemoteFunction")
		r.Name = name
		r.Parent = Remotes
	end
	return r
end
local editorSubmit = remote("EditorSubmit")
local reviewList = remote("ReviewList")
local reviewDecide = remote("ReviewDecide")
local editorSave = Remotes:WaitForChild("EditorSave")
local editorList = Remotes:WaitForChild("EditorList")
local editorLoad = Remotes:WaitForChild("EditorLoad")
local editorDelete = Remotes:WaitForChild("EditorDelete")
local editorOfficial = Remotes:WaitForChild("EditorOfficial")
local getOfficialLevels = Remotes:WaitForChild("GetOfficialLevels")
local editorHistory = Remotes:WaitForChild("EditorHistory")
local editorRestore = Remotes:WaitForChild("EditorRestore")
local editorShare = Remotes:WaitForChild("EditorShare")
local editorImport = Remotes:WaitForChild("EditorImport")

-- Los datos de los niveles (L_<id>) y su cache viven en EditorStore,
-- compartidos con ProgressService; las copias van en el mismo DataStore.
local levelStore = EditorStore.store
local indexStore = DataStoreService:GetDataStore("DancingLine_EditorIndex_v1")
local officialStore = DataStoreService:GetDataStore("DancingLine_Official_v1")
local sharedStore = DataStoreService:GetDataStore("MixingLine_Shared_v1")
local reviewStore = DataStoreService:GetDataStore("MixingLine_Review_v1")

--[[
	Los textos en pantalla (marcadores Text) que escribe un jugador los
	veran otros: Roblox exige pasarlos por su filtro. Los del dueno son
	contenido del juego y no se tocan. Si el filtro falla, el texto se
	quita (mejor sin texto que sin filtrar).
]]
local function filterTexts(data, userId)
	local function clean(a)
		if typeof(a) ~= "table" or typeof(a.Text) ~= "string" then
			return
		end
		local ok, result = pcall(function()
			return TextService:FilterStringAsync(a.Text, userId, Enum.TextFilterContext.PublicChat):GetNonChatStringForBroadcastAsync()
		end)
		a.Text = ok and typeof(result) == "string" and result or nil
	end
	for _, obj in ipairs(data.objects or {}) do
		clean(obj.a)
		for _, part in ipairs(obj.parts or {}) do
			clean(part.a)
		end
	end
end

local function isEditor(player)
	return EditorAccess.canEdit(player.UserId)
end

--[[
	EL FRENO DE LECTURAS. Con el editor abierto a todos, un cliente podria
	pedir niveles, listas o copias sin parar y gastar el presupuesto de
	DataStore de TODO el servidor. Cada cuenta puede hacer 30 peticiones
	cada 10 segundos (de sobra para usar el editor); los dueños, sin freno.
]]
local reads = {}
local function readAllowed(player)
	if EditorAccess.isOwner(player.UserId) then
		return true
	end
	local now = os.clock()
	local r = reads[player.UserId]
	if not r or now - r.start > 10 then
		r = { start = now, n = 0 }
		reads[player.UserId] = r
	end
	r.n += 1
	return r.n <= 30
end
game:GetService("Players").PlayerRemoving:Connect(function(player)
	reads[player.UserId] = nil
end)

-- El NOMBRE de un nivel de jugador tambien lo ven otros (codigo para
-- compartir, oficiales): pasa por el filtro de Roblox como los textos.
local function filterName(data, userId)
	local name = data.meta and data.meta.name
	if typeof(name) ~= "string" or name == "" then
		return
	end
	local ok, result = pcall(function()
		return TextService:FilterStringAsync(name, userId, Enum.TextFilterContext.PublicChat):GetNonChatStringForBroadcastAsync()
	end)
	data.meta.name = (ok and typeof(result) == "string" and result ~= "") and result or "Nivel"
end

-- Ultimo guardado de cada cuenta, para el tope de ritmo (EditorAccess).
local lastSave = {}

-- Cache de indices por usuario.
local indexes = {}
local official = nil -- { {id, world, order}, ... }

local loadLevel = EditorStore.load
local saveLevel = EditorStore.save

----------------------------------------------------------------------
-- Copias de seguridad
----------------------------------------------------------------------

-- Cuantas copias se guardan por nivel. Con el autoguardado cada dos
-- minutos, cinco cubren una sesion de trabajo larga.
local COPIES = 5

local function loadHistory(id)
	local ok, data = pcall(function()
		return levelStore:GetAsync("H_" .. id)
	end)
	if ok and typeof(data) == "table" and typeof(data.copies) == "table" then
		return data
	end
	return { next = 1, copies = {} }
end

--[[
	Aparta la version que habia como copia antes de sobrescribirla. Si algo
	falla, se avisa pero NO se impide guardar: perder una copia es malo,
	pero impedir que guardes tu trabajo es peor.
]]
local function backupLevel(id, previous)
	if not previous then
		return
	end
	local history = loadHistory(id)
	local slot = history.next
	local ok, err = pcall(function()
		levelStore:SetAsync(string.format("B_%s_%d", id, slot), previous)
	end)
	if not ok then
		warn("No se pudo copiar el nivel " .. id .. ": " .. tostring(err))
		return
	end
	-- La lista se ordena por slot para poder ensenarla; la mas nueva primero
	-- la arma el cliente con la marca de tiempo.
	local entry = {
		slot = slot,
		at = os.time(),
		name = previous.meta and previous.meta.name or "?",
		objects = previous.objects and #previous.objects or 0,
		turns = previous.turns and #previous.turns or 0,
	}
	local replaced = false
	for i, c in ipairs(history.copies) do
		if c.slot == slot then
			history.copies[i] = entry
			replaced = true
		end
	end
	if not replaced then
		table.insert(history.copies, entry)
	end
	history.next = (slot % COPIES) + 1
	pcall(function()
		levelStore:SetAsync("H_" .. id, history)
	end)
end

local function loadBackup(id, slot)
	local ok, data = pcall(function()
		return levelStore:GetAsync(string.format("B_%s_%d", id, slot))
	end)
	if ok and typeof(data) == "table" then
		return LevelData.sanitize(data)
	end
	return nil
end

local function loadIndex(userId)
	if indexes[userId] then
		return indexes[userId]
	end
	local ok, data = pcall(function()
		return indexStore:GetAsync("U_" .. userId)
	end)
	indexes[userId] = (ok and typeof(data) == "table") and data or {}
	return indexes[userId]
end

local function saveIndex(userId)
	local ok, err = pcall(function()
		indexStore:SetAsync("U_" .. userId, indexes[userId] or {})
	end)
	if not ok then
		warn("No se pudo guardar el indice del editor: " .. tostring(err))
	end
end

local function loadOfficial()
	if official then
		return official
	end
	local ok, data = pcall(function()
		return officialStore:GetAsync("index")
	end)
	official = (ok and typeof(data) == "table") and data or {}
	return official
end

local function saveOfficial()
	local ok, err = pcall(function()
		officialStore:SetAsync("index", official or {})
	end)
	if not ok then
		warn("No se pudo guardar el indice de oficiales: " .. tostring(err))
	end
end

-- Un nivel oficial vive registrado en Chart con su escenario completo (el
-- servidor lo necesita para juzgar); los clientes lo reciben ligero.
local function registerOfficial(entry)
	local data = loadLevel(entry.id)
	if not data then
		return false
	end
	local level = LevelData.toLevel(data, entry.id)
	level.official = true
	level.world = entry.world or data.meta.theme
	-- Lo que puso el dueño al revisarlo (panel Revisar).
	level.daily = entry.daily == true
	level.stars = entry.stars
	level.difficulty = entry.difficulty
	Chart.register(entry.id, level)
	return true
end

local function lightLevel(id, data, entry)
	return {
		id = id,
		level = {
			name = data.meta.name,
			theme = data.meta.theme,
			audioId = data.meta.audioId,
			bpm = data.meta.bpm,
			firstBeatOffset = data.meta.firstBeatOffset,
			studsPerBeat = data.meta.studsPerBeat,
			-- Lo que dura al completarlo (ver World.lengthOf): las fichas del
			-- menu lo ensenan antes de cargar las piezas.
			length = data.meta.length,
			dataId = id,
			official = true,
			world = entry and entry.world or data.meta.theme,
			author = data.meta.author and data.meta.author.name or nil,
			updated = data.meta.updated,
			stars = entry and entry.stars or nil,
			difficulty = entry and entry.difficulty or nil,
			daily = entry and entry.daily == true or nil,
		},
	}
end

----------------------------------------------------------------------
-- Arranque: cargar los oficiales antes de que el lobby cuente niveles
----------------------------------------------------------------------

for _, entry in ipairs(loadOfficial()) do
	if typeof(entry) == "table" and typeof(entry.id) == "string" then
		registerOfficial(entry)
	end
end
ReplicatedStorage:SetAttribute("OfficialsLoaded", true)

-- Cada 5 minutos, el indice al dia (lo que el dueño acepto o marco como
-- Diario en otro servidor).
task.spawn(function()
	while true do
		task.wait(300)
		local ok, data = pcall(function()
			return officialStore:GetAsync("index")
		end)
		if ok and typeof(data) == "table" then
			local before = {}
			for _, entry in ipairs(official or {}) do
				before[entry.id] = true
			end
			official = data
			for _, entry in ipairs(official) do
				if typeof(entry) == "table" and typeof(entry.id) == "string" then
					before[entry.id] = nil
					registerOfficial(entry)
				end
			end
			for id in pairs(before) do
				Chart.unregister(id)
			end
		end
	end
end)

----------------------------------------------------------------------
-- La cola de revision (ver Submissions)
----------------------------------------------------------------------

local reviewCache = { queue = nil, at = -math.huge }

local function getQueue(fresh)
	if not fresh and reviewCache.queue and os.clock() - reviewCache.at < 60 then
		return reviewCache.queue
	end
	local ok, raw = pcall(function()
		return reviewStore:GetAsync("queue")
	end)
	if ok then
		reviewCache.queue, reviewCache.at = Submissions.clean(raw), os.clock()
	end
	return reviewCache.queue or {}
end

-- Cambia la cola con UpdateAsync (dos servidores a la vez no se pisan).
-- change(queue) -> cola nueva, o nil y el motivo. Devuelve lo mismo.
local function updateQueue(change)
	local result, why, extra = nil, nil, nil
	local ok, err = pcall(function()
		reviewStore:UpdateAsync("queue", function(raw)
			local queue, reason, more = change(Submissions.clean(raw))
			if not queue then
				why = reason
				return nil
			end
			result, extra = queue, more
			return queue
		end)
	end)
	if not ok then
		warn("No se pudo cambiar la cola de revision: " .. tostring(err))
		return nil, "no se pudo (DataStore)"
	end
	if result then
		reviewCache.queue, reviewCache.at = result, os.clock()
	end
	return result, why, extra
end

local function officialEntry(id)
	for i, entry in ipairs(loadOfficial()) do
		if entry.id == id then
			return entry, i
		end
	end
	return nil
end

----------------------------------------------------------------------
-- Remotos
----------------------------------------------------------------------

local function saveFor(player, id, raw)
	if not isEditor(player) then
		return { ok = false, error = "sin permiso" }
	end
	-- Cada guardado gasta DataStore: un jugador espera unos segundos entre
	-- uno y otro (los duenos no).
	local cooldown = EditorAccess.limits(player.UserId).saveCooldown
	local since = os.clock() - (lastSave[player.UserId] or -math.huge)
	if since < cooldown then
		return { ok = false, error = string.format("espera %d s para volver a guardar", math.ceil(cooldown - since)) }
	end
	local data, why = LevelData.sanitize(raw)
	if not data then
		return { ok = false, error = why }
	end
	if not EditorAccess.canMarkOfficial(player.UserId) then
		filterTexts(data, player.UserId)
		filterName(data, player.UserId)
	end
	data.meta.author = { userId = player.UserId, name = player.DisplayName }
	data.meta.updated = os.time()
	-- Guardar cambios quita la verificacion: hay que volver a completarlo.
	-- Y con ella, lo que dura y su solucion: los pone el servidor al
	-- verificarlo (EditorStore.verify), nunca lo que manda un cliente.
	data.meta.verifiedAt = nil
	data.meta.length = nil
	data.meta.solution = nil

	if typeof(id) ~= "string" or id == "" then
		id = string.format("e%d_%s", player.UserId, HttpService:GenerateGUID(false):sub(1, 8):lower())
	elseif not id:match("^e%d+_%w+$") then
		return { ok = false, error = "id invalido" }
	end
	-- Solo el autor (o quien lo creo) guarda sobre un id existente.
	local existing = loadLevel(id)
	if existing and existing.meta.author and existing.meta.author.userId ~= player.UserId then
		return { ok = false, error = "ese nivel es de otra cuenta" }
	end
	-- Un nivel OFICIAL lo juega todo el mundo: solo un dueño lo cambia
	-- (aunque el autor sea un jugador al que se le hizo oficial).
	if existing and not EditorAccess.isOwner(player.UserId) then
		for _, entry in ipairs(loadOfficial()) do
			if entry.id == id then
				return { ok = false, error = "es un nivel oficial: guárdalo como copia para cambiarlo" }
			end
		end
	end
	-- Los topes de esta cuenta: cuantos niveles, cuantas piezas.
	local allowed, reason = EditorAccess.check(player.UserId, data, #loadIndex(player.UserId), existing == nil)
	if not allowed then
		return { ok = false, error = reason }
	end
	lastSave[player.UserId] = os.clock()

	-- Antes de pisar lo que habia, se aparta una copia.
	backupLevel(id, existing)

	if not saveLevel(id, data) then
		return { ok = false, error = "no se pudo guardar (DataStore)" }
	end

	local index = loadIndex(player.UserId)
	local found = false
	for _, entry in ipairs(index) do
		if entry.id == id then
			entry.name, entry.updated = data.meta.name, data.meta.updated
			found = true
		end
	end
	if not found then
		table.insert(index, { id = id, name = data.meta.name, updated = data.meta.updated })
	end
	saveIndex(player.UserId)

	-- Si es oficial, lo que se juega se actualiza al momento.
	for _, entry in ipairs(loadOfficial()) do
		if entry.id == id then
			registerOfficial(entry)
		end
	end

	return { ok = true, id = id }
end

editorSave.OnServerInvoke = saveFor

-- Compartir y abrir por codigo (ver arriba). Cada pedido gasta DataStore:
-- unos segundos entre uno y otro por cuenta.
local lastShare = {}
local SHARE_COOLDOWN = 6
local shareRng = Random.new()

local function shareWait(player)
	local since = os.clock() - (lastShare[player.UserId] or -math.huge)
	if since < SHARE_COOLDOWN then
		return string.format("espera %d s", math.ceil(SHARE_COOLDOWN - since))
	end
	lastShare[player.UserId] = os.clock()
	return nil
end

editorShare.OnServerInvoke = function(player, id)
	if not isEditor(player) or typeof(id) ~= "string" then
		return { ok = false, error = "sin permiso" }
	end
	local data = loadLevel(id)
	if not data or not data.meta.author or data.meta.author.userId ~= player.UserId then
		return { ok = false, error = "ese nivel no es tuyo" }
	end
	local waitText = shareWait(player)
	if waitText then
		return { ok = false, error = waitText }
	end
	local okGet, code = pcall(function()
		return sharedStore:GetAsync("S_" .. id)
	end)
	if not okGet then
		return { ok = false, error = "no se pudo (DataStore)" }
	end
	code = ShareCode.normalize(code)
	if not code then
		-- Uno nuevo que no este usado.
		for _ = 1, 5 do
			local candidate = ShareCode.make(shareRng)
			local okTry, used = pcall(function()
				return sharedStore:GetAsync("C_" .. candidate)
			end)
			if okTry and used == nil then
				code = candidate
				break
			end
		end
		if not code then
			return { ok = false, error = "no se pudo crear el codigo" }
		end
	end
	local okSet = pcall(function()
		sharedStore:SetAsync("C_" .. code, { data = data, owner = player.UserId, id = id })
		sharedStore:SetAsync("S_" .. id, code)
	end)
	if not okSet then
		return { ok = false, error = "no se pudo guardar (DataStore)" }
	end
	return { ok = true, code = code }
end

editorImport.OnServerInvoke = function(player, text)
	if not isEditor(player) then
		return { ok = false, error = "sin permiso" }
	end
	local code = ShareCode.normalize(text)
	if not code then
		return { ok = false, error = "ese código no es válido (6 letras y números)" }
	end
	local waitText = shareWait(player)
	if waitText then
		return { ok = false, error = waitText }
	end
	local ok, entry = pcall(function()
		return sharedStore:GetAsync("C_" .. code)
	end)
	if not ok then
		return { ok = false, error = "no se pudo leer (DataStore)" }
	end
	if typeof(entry) ~= "table" or typeof(entry.data) ~= "table" then
		return { ok = false, error = "no hay ningún nivel con ese código" }
	end
	local data = LevelData.sanitize(entry.data)
	if not data then
		return { ok = false, error = "el nivel de ese código está dañado" }
	end
	local from = data.meta.author and data.meta.author.name
	data.meta.name = (data.meta.name or "Nivel") .. ((from and from ~= "") and (" (de " .. from .. ")") or " (copia)")
	local result = saveFor(player, nil, data)
	if typeof(result) == "table" and result.ok then
		result.name = data.meta.name:sub(1, LevelData.MAX_NAME)
	end
	return result
end

editorList.OnServerInvoke = function(player)
	if not isEditor(player) or not readAllowed(player) then
		return {}
	end
	local index = loadIndex(player.UserId)
	local officialIds = {}
	for _, entry in ipairs(loadOfficial()) do
		officialIds[entry.id] = entry.world or true
	end
	-- Como van sus envios a revision (con unos segundos de retraso).
	local queue = getQueue(false)
	local out = {}
	for _, entry in ipairs(index) do
		table.insert(out, {
			id = entry.id, name = entry.name, updated = entry.updated, official = officialIds[entry.id] or false,
			review = Submissions.statusOf(queue, entry.id),
		})
	end
	table.sort(out, function(a, b)
		return (a.updated or 0) > (b.updated or 0)
	end)
	return out
end

-- Cargar un nivel: el autor siempre; cualquiera si es oficial (para jugarlo).
editorLoad.OnServerInvoke = function(player, id)
	if typeof(id) ~= "string" or #id > 80 or not readAllowed(player) then
		return nil
	end
	local isOfficial = false
	for _, entry in ipairs(loadOfficial()) do
		if entry.id == id then
			isOfficial = true
		end
	end
	local data = loadLevel(id)
	if not data then
		return nil
	end
	-- El dueño abre cualquiera: es como revisa los niveles enviados.
	local mine = isEditor(player) and data.meta.author and data.meta.author.userId == player.UserId
	if not isOfficial and not mine and not EditorAccess.isOwner(player.UserId) then
		return nil
	end
	return data
end

editorDelete.OnServerInvoke = function(player, id)
	if not isEditor(player) or typeof(id) ~= "string" then
		return { ok = false }
	end
	local data = loadLevel(id)
	if not data or not data.meta.author or data.meta.author.userId ~= player.UserId then
		return { ok = false, error = "ese nivel no es tuyo" }
	end
	if not EditorAccess.isOwner(player.UserId) then
		for _, entry in ipairs(loadOfficial()) do
			if entry.id == id then
				return { ok = false, error = "es un nivel oficial: solo el dueño del juego puede quitarlo" }
			end
		end
	end
	for i, entry in ipairs(loadOfficial()) do
		if entry.id == id then
			table.remove(official, i)
			saveOfficial()
			Chart.unregister(id)
			break
		end
	end
	local index = loadIndex(player.UserId)
	for i, entry in ipairs(index) do
		if entry.id == id then
			table.remove(index, i)
			break
		end
	end
	saveIndex(player.UserId)
	-- Si estaba esperando revision, sale de la cola.
	if Submissions.find(getQueue(false), id) then
		task.spawn(updateQueue, function(queue)
			return Submissions.cancel(queue, id, player.UserId)
		end)
	end
	EditorStore.forget(id)
	pcall(function()
		levelStore:RemoveAsync("L_" .. id)
	end)
	-- Las copias se van con el nivel: si no, quedarian huerfanas para siempre.
	for slot = 1, COPIES do
		pcall(function()
			levelStore:RemoveAsync(string.format("B_%s_%d", id, slot))
		end)
	end
	pcall(function()
		levelStore:RemoveAsync("H_" .. id)
	end)
	return { ok = true }
end

-- Marcar (o desmarcar) un nivel como oficial, en un mundo.
editorOfficial.OnServerInvoke = function(player, id, on, world)
	if not EditorAccess.canMarkOfficial(player.UserId) or typeof(id) ~= "string" then
		return { ok = false, error = "sin permiso" }
	end
	local data = loadLevel(id)
	if not data then
		return { ok = false, error = "no existe" }
	end
	-- Verificar (E5): solo se hace oficial lo que su autor ya completo.
	if on and not LevelData.isVerified(data) then
		return { ok = false, error = "Primero hay que completarlo jugando desde el inicio, después del último guardado." }
	end
	loadOfficial()
	-- Lo que ya tenia de la revision (estrellas, dificultad, Diario) se queda.
	local old = nil
	for i, entry in ipairs(official) do
		if entry.id == id then
			old = table.remove(official, i)
			break
		end
	end
	if on then
		if typeof(world) ~= "string" or not Config.themes[world] then
			world = data.meta.theme
		end
		local entry = { id = id, world = world, order = #official + 1 }
		if old then
			entry.daily, entry.stars, entry.difficulty = old.daily, old.stars, old.difficulty
		end
		table.insert(official, entry)
		registerOfficial(entry)
	else
		Chart.unregister(id)
	end
	saveOfficial()
	return { ok = true }
end

-- Las copias de un nivel tuyo, de la mas nueva a la mas vieja.
editorHistory.OnServerInvoke = function(player, id)
	if not isEditor(player) or typeof(id) ~= "string" or not readAllowed(player) then
		return {}
	end
	local data = loadLevel(id)
	if not data or not data.meta.author or data.meta.author.userId ~= player.UserId then
		return {}
	end
	local copies = loadHistory(id).copies
	table.sort(copies, function(a, b)
		return (a.at or 0) > (b.at or 0)
	end)
	return copies
end

-- Abrir una copia: devuelve sus datos, sin tocar el nivel guardado. Si
-- luego guardas, esa version pasa a ser la actual (y la de ahora se
-- convierte a su vez en copia).
editorRestore.OnServerInvoke = function(player, id, slot)
	if not isEditor(player) or typeof(id) ~= "string" or typeof(slot) ~= "number" or not readAllowed(player) then
		return nil
	end
	local data = loadLevel(id)
	if not data or not data.meta.author or data.meta.author.userId ~= player.UserId then
		return nil
	end
	return loadBackup(id, math.floor(slot))
end

----------------------------------------------------------------------
-- Enviar a revision y revisar
----------------------------------------------------------------------

local lastSubmit = {}

-- Enviar un nivel tuyo (o retirarlo con difficulty = "cancel").
editorSubmit.OnServerInvoke = function(player, id, difficulty)
	if not isEditor(player) or typeof(id) ~= "string" or #id > 80 then
		return { ok = false, error = "sin permiso" }
	end
	local since = os.clock() - (lastSubmit[player.UserId] or -math.huge)
	if since < 5 then
		return { ok = false, error = string.format("espera %d s", math.ceil(5 - since)) }
	end
	lastSubmit[player.UserId] = os.clock()
	local data = loadLevel(id)
	if not data or not data.meta.author or data.meta.author.userId ~= player.UserId then
		return { ok = false, error = "ese nivel no es tuyo" }
	end
	if difficulty == "cancel" then
		local queue, why = updateQueue(function(queue)
			return Submissions.cancel(queue, id, player.UserId)
		end)
		return { ok = queue ~= nil, error = why }
	end
	if typeof(difficulty) ~= "string" or not Submissions.difficulty(difficulty) then
		return { ok = false, error = "elige una dificultad" }
	end
	if officialEntry(id) then
		return { ok = false, error = "ya es un nivel oficial" }
	end
	if not LevelData.isVerified(data) then
		return { ok = false, error = "Primero complétalo jugando desde el INICIO (después de tu último guardado): así se sabe que se puede pasar." }
	end
	local queue, why = updateQueue(function(queue)
		return Submissions.submit(queue, {
			id = id,
			userId = player.UserId,
			author = player.DisplayName,
			name = data.meta.name,
			difficulty = difficulty,
			at = os.time(),
		})
	end)
	return { ok = queue ~= nil, error = why }
end

-- La cola para el dueño: pendientes (con lo que hay que saber del nivel),
-- las ultimas decisiones y los oficiales (para marcar Diario).
reviewList.OnServerInvoke = function(player)
	if not EditorAccess.isOwner(player.UserId) then
		return nil
	end
	local pending, done = Submissions.sorted(getQueue(true))
	local out = { pending = {}, done = {}, officials = {} }
	for i, e in ipairs(pending) do
		if i > 30 then
			break
		end
		local copy = table.clone(e)
		local data = loadLevel(e.id)
		copy.missing = data == nil
		if data then
			-- Si lo cambio despues de enviarlo, lo que juegas es lo nuevo.
			copy.changed = (data.meta.updated or 0) > (e.at or 0)
			copy.verified = LevelData.isVerified(data)
			copy.length = data.meta.length
			copy.theme = data.meta.theme
			copy.name = data.meta.name or e.name
		end
		table.insert(out.pending, copy)
	end
	out.more = math.max(0, #pending - 30)
	for i, e in ipairs(done) do
		if i > 30 then
			break
		end
		table.insert(out.done, table.clone(e))
	end
	for _, entry in ipairs(loadOfficial()) do
		local data = loadLevel(entry.id)
		table.insert(out.officials, {
			id = entry.id,
			name = data and data.meta.name or entry.id,
			author = data and data.meta.author and data.meta.author.name or nil,
			world = entry.world,
			daily = entry.daily == true,
			stars = entry.stars,
			difficulty = entry.difficulty,
		})
	end
	return out
end

--[[
	La decision del dueño. decision:
	  { action = "accept", stars, difficulty, world, daily, note }
	  { action = "reject", stars, note }
	  { action = "daily", on }              (un oficial: entra o sale del diario)
	  { action = "rate", stars, difficulty } (un oficial: cambiar su nota)
]]
reviewDecide.OnServerInvoke = function(player, id, decision)
	if not EditorAccess.isOwner(player.UserId) or typeof(id) ~= "string" or typeof(decision) ~= "table" then
		return { ok = false, error = "sin permiso" }
	end
	local action = decision.action
	if action == "daily" or action == "rate" then
		local entry = officialEntry(id)
		if not entry then
			return { ok = false, error = "no es oficial" }
		end
		if action == "daily" then
			entry.daily = decision.on == true or nil
		else
			local stars = math.floor(tonumber(decision.stars) or 0)
			entry.stars = (stars >= 1 and stars <= 5) and stars or entry.stars
			entry.difficulty = Submissions.difficulty(decision.difficulty) and decision.difficulty or entry.difficulty
		end
		registerOfficial(entry)
		saveOfficial()
		return { ok = true }
	end
	if action ~= "accept" and action ~= "reject" then
		return { ok = false, error = "decisión rara" }
	end
	local data = loadLevel(id)
	if action == "accept" then
		if not data then
			return { ok = false, error = "el nivel ya no existe" }
		end
		if not LevelData.isVerified(data) then
			return { ok = false, error = "lo cambió después de completarlo: tiene que volver a verificarlo" }
		end
	end
	local queue, why, decided = updateQueue(function(queue)
		return Submissions.decide(queue, id, {
			action = action,
			stars = decision.stars,
			difficulty = decision.difficulty,
			note = typeof(decision.note) == "string" and decision.note or nil,
			at = os.time(),
		})
	end)
	if not queue then
		return { ok = false, error = why }
	end
	loadOfficial()
	local _, at = officialEntry(id)
	if at then
		table.remove(official, at)
		Chart.unregister(id)
	end
	if action == "accept" and data then
		local world = decision.world
		if typeof(world) ~= "string" or not Config.themes[world] then
			world = data.meta.theme
		end
		local entry = {
			id = id,
			world = world,
			order = #official + 1,
			daily = decision.daily == true or nil,
			stars = decided and decided.stars or nil,
			difficulty = decided and decided.final or nil,
		}
		table.insert(official, entry)
		registerOfficial(entry)
	end
	saveOfficial()
	return { ok = true }
end

-- La lista ligera de oficiales para el inicio del cliente.
getOfficialLevels.OnServerInvoke = function()
	local out = {}
	for _, entry in ipairs(loadOfficial()) do
		local data = loadLevel(entry.id)
		if data then
			table.insert(out, lightLevel(entry.id, data, entry))
		end
	end
	return out
end

Players.PlayerRemoving:Connect(function(player)
	indexes[player.UserId] = nil
	lastSave[player.UserId] = nil
	lastSubmit[player.UserId] = nil
end)
