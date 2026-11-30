--[[
	ProgressService
	El cliente simula el juego entero (LineClient), pero lo que se guarda en
	el DataStore pasa siempre por aqui. El cliente puede mentir sobre si gano;
	este script NO le cree: repite la corrida con sus toques en la misma
	simulacion (Run.judge) y guarda lo que salga de ahi.
]]

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local Chart = require(Modules:WaitForChild("Chart"))
local Config = require(Modules:WaitForChild("Config"))
local World = require(Modules:WaitForChild("World"))
local Run = require(Modules:WaitForChild("Run"))
local LevelData = require(Modules:WaitForChild("LevelData"))
local Skins = require(Modules:WaitForChild("Skins"))
local Achievements = require(Modules:WaitForChild("Achievements"))
local Daily = require(Modules:WaitForChild("Daily"))
local Lobby = require(Modules:WaitForChild("Lobby"))
local Minigames = require(Modules:WaitForChild("Minigames"))
local AnimalEvents = require(Modules:WaitForChild("AnimalEvents"))
local Premium = require(Modules:WaitForChild("Premium"))
local Offers = require(Modules:WaitForChild("Offers"))
local Titles = require(Modules:WaitForChild("Titles"))
-- (14/11/2026, H4) las Pistas: qué niveles se pueden jugar
local Pistas = require(Modules:WaitForChild("Pistas"))
-- (13/11/2026) La economía: premios por progresar, corazones, guía (ver Economy).
local Economy = require(Modules:WaitForChild("Economy"))
-- (13/11/2026) La historia: el prólogo y su premio (ver Story).
local Story = require(Modules:WaitForChild("Story"))
local AnalyticsService = game:GetService("AnalyticsService")

local EditorStore = require(script.Parent:WaitForChild("EditorStore"))

local Remotes = Modules:WaitForChild("Remotes")

--[[
	Los remotos los declara default.project.json, pero si Rojo no llego a
	aplicar el ultimo cambio del proyecto (paso el 05/10/2026: faltaban
	FishCast y ClaimTutor), esperarlos dejaba este script colgado para
	siempre, sin contestar GetProgress: el cliente no terminaba de cargar y
	se veia la pantalla negra. Ahora, si falta uno, se crea aqui.
]]
local function remote(name, class)
	local found = Remotes:FindFirstChild(name)
	if found then
		return found
	end
	local made = Instance.new(class)
	made.Name = name
	made.Parent = Remotes
	warn("[ProgressService] faltaba el remoto " .. name .. " (¿Rojo sin sincronizar el proyecto?); creado")
	return made
end
local reportRun = remote("ReportRun", "RemoteEvent")
local getProgress = remote("GetProgress", "RemoteFunction")
local getGhost = remote("GetGhost", "RemoteFunction")
local setSettings = remote("SetSettings", "RemoteEvent")
local buySkin = remote("BuySkin", "RemoteFunction")
local equipSkin = remote("EquipSkin", "RemoteEvent")
local achievementUnlocked = remote("AchievementUnlocked", "RemoteEvent")
local claimChest = remote("ClaimChest", "RemoteFunction")
local getDaily = remote("GetDaily", "RemoteFunction")
local claimParkour = remote("ClaimParkour", "RemoteFunction")
local getPremium = remote("GetPremium", "RemoteFunction")
local buyTitle = remote("BuyTitle", "RemoteFunction")
local equipTitle = remote("EquipTitle", "RemoteEvent")
local fishCast = remote("FishCast", "RemoteFunction")
local fishReel = remote("FishReel", "RemoteFunction")
local claimTutor = remote("ClaimTutor", "RemoteFunction")
local claimMinigame = remote("ClaimMinigame", "RemoteFunction")
local animalEvent = remote("AnimalEvent", "RemoteFunction")
-- (15/11/2026) Qué animal monta cada jugador, para que los demás lo vean
-- debajo (MountsClient). Solo los que se pueden montar.
do
	local RIDEABLE = { caballo = true, mustang = true, camello = true, elefante = true, reno = true }
	remote("Mount", "RemoteEvent").OnServerEvent:Connect(function(player, kind)
		player:SetAttribute("Riding", (typeof(kind) == "string" and RIDEABLE[kind]) and kind or nil)
	end)
	Players.PlayerAdded:Connect(function(player)
		player.CharacterAdded:Connect(function()
			player:SetAttribute("Riding", nil)
		end)
	end)
end
-- (13/11/2026) Corazones y guía (Economy).
local useHeart = remote("UseHeart", "RemoteFunction")
local buyHearts = remote("BuyHearts", "RemoteFunction")
local useGuide = remote("UseGuide", "RemoteFunction")
local buyGuide = remote("BuyGuide", "RemoteFunction")
local storyDone = remote("StoryDone", "RemoteFunction")
local storyStep = remote("StoryStep", "RemoteEvent")
--[[
	(30/11/2026, tanda D) LA HISTORIA EN EL PARQUE: el cliente pinta el Gran
	Teclado, el Escenario, el Calderón y los sitios de la Fase 7 con el
	progreso de su jugador (StoryData v2). GetHistoria le da lo justo (su
	_story y los niveles que cuentan en la historia) y HistoriaCambio le avisa
	cuando algo cambió (un nivel completado o mejorado, el prólogo).
]]
local getHistoria = remote("GetHistoria", "RemoteFunction")
local historiaCambio = remote("HistoriaCambio", "RemoteEvent")
local StoryData = require(Modules:WaitForChild("StoryData"))
local function historiaDe(data)
	local out = { _story = data and data._story or {} }
	for _, nivel in pairs(StoryData.NIVELES) do
		if nivel.levelId and data then
			local r = data[nivel.levelId]
			if r == true then
				out[nivel.levelId] = { done = true }
			elseif type(r) == "table" then
				out[nivel.levelId] = { done = r.done == true, diamonds = r.diamonds, crowns = r.crowns, of = r.of }
			end
		end
	end
	return out
end
-- Los permisos para continuar (UseHeart los deja; ReportRun los gasta).
-- Declarada aquí arriba: la usa ReportRun, que va antes que UseHeart.
local continueTokens = {}

local progressStore = DataStoreService:GetDataStore("DancingLine_Progress_v1")
local ghostStore = DataStoreService:GetDataStore("DancingLine_Ghosts_v1")
-- Puntos del Salon de la fama (UserId -> puntos); LobbyService pone en el
-- podio las estatuas de los tres primeros.
local fameStore = DataStoreService:GetOrderedDataStore("MixingLine_Fame_v1")
local fameWritten = {}
-- La tabla del desafio de cada dia: un OrderedDataStore con el dia de
-- ambito (UserId -> mejores puntos de hoy).
local function dailyBoard(day)
	return DataStoreService:GetOrderedDataStore("MixingLine_Daily_v1", tostring(day))
end
-- Lo ultimo leido de la tabla de hoy, para no leerla en cada apertura.
local boardCache: { day: number?, at: number, top: any } = { at = -math.huge, top = {} }
local namesCache = {}

-- Cache en memoria por jugador: es lo que de verdad se lee y se escribe
-- durante la sesion, para no golpear el DataStore en cada apertura del menu.
local cache = {}

-- PlayerAdded y la primera llamada a GetProgress pueden disparar la carga
-- casi al mismo tiempo; esto evita pedirle al DataStore lo mismo dos veces.
local pending = {}

local function keyFor(player)
	return "Player_" .. player.UserId
end

local function ensureLoaded(player)
	if cache[player.UserId] then
		return
	end

	if pending[player.UserId] then
		repeat
			task.wait()
		until not pending[player.UserId]
		return
	end

	pending[player.UserId] = true
	local ok, data = pcall(function()
		return progressStore:GetAsync(keyFor(player))
	end)
	cache[player.UserId] = (ok and data) or {}
	pending[player.UserId] = nil
end

local function save(player)
	local data = cache[player.UserId]
	if not data then
		return
	end

	local ok, err = pcall(function()
		progressStore:UpdateAsync(keyFor(player), function()
			return data
		end)
	end)
	if not ok then
		warn("No se pudo guardar el progreso de " .. player.Name .. ": " .. tostring(err))
		return false
	end

	-- Solo se escribe si los puntos cambiaron (cada escritura cuesta).
	local points = Achievements.fame(Achievements.stats(data, Config.currentLevel))
	if points > 0 and fameWritten[player.UserId] ~= points then
		local okFame = pcall(function()
			fameStore:SetAsync(tostring(player.UserId), points)
		end)
		if okFame then
			fameWritten[player.UserId] = points
		end
	end
	return true
end

--[[
	Guardado con retraso. Un jugador muere cada pocos segundos y alterna la
	guia varias veces seguidas, y el DataStore no acepta mas de una escritura
	cada pocos segundos por clave. Se guarda una sola vez, un rato despues
	del ultimo cambio; al salir se guarda siempre (PlayerRemoving).
]]
local saveQueued = {}

local function queueSave(player)
	if saveQueued[player.UserId] then
		return
	end
	saveQueued[player.UserId] = true
	task.delay(8, function()
		saveQueued[player.UserId] = nil
		if cache[player.UserId] then
			save(player)
		end
	end)
end

--[[
	Cuanto se repite una corrida como mucho, en segundos de simulacion. La
	repeticion cuesta (Run.STEP es 1/120 s), y un cliente podria decir que
	jugo una hora para hacer trabajar al servidor. Ningun nivel dura esto.
]]
local MAX_RUN = 900

----------------------------------------------------------------------
-- Fantasmas: la mejor corrida guardada de cada nivel
----------------------------------------------------------------------

-- Mejor corrida por nivel, en memoria. false significa "ya pregunte y no
-- hay ninguna", para no repetir el viaje al DataStore en cada partida.
local ghostCache = {}

--[[
	EL FANTASMA es la corrida completa (desde el inicio) MAS PRECISA AL RITMO:
	la de toques mas pegados al golpe de la cancion (ver Run.accuracy). Se
	guardan sus toques, y el cliente la repite en su propia simulacion junto a
	la del jugador: como la simulacion es la misma, el fantasma hace
	exactamente el recorrido que hizo.

	`model = "run"` marca los del modelo nuevo; los de antes (que guardaban
	giros contra una ruta) no se pueden repetir y se ignoran.
]]
local GHOST_MODEL = "run"

local function saveGhost(player, levelId, taps, accuracy)
	local current = ghostCache[levelId]
	if current and current.model == GHOST_MODEL and current.accuracy <= accuracy then
		return
	end

	local run = {
		model = GHOST_MODEL,
		name = player.DisplayName,
		userId = player.UserId,
		accuracy = accuracy,
		turns = taps,
	}

	-- El cache manda durante la sesion; el DataStore es el mejor esfuerzo.
	-- Asi el fantasma funciona aunque el guardado falle (por ejemplo en
	-- Studio sin acceso a APIs).
	ghostCache[levelId] = run

	local ok, err = pcall(function()
		ghostStore:UpdateAsync(levelId, function(old)
			-- Devolver nil cancela la escritura: si otro servidor guardo una
			-- mejor mientras tanto, esa gana.
			if old and old.model == GHOST_MODEL and old.accuracy and old.accuracy <= accuracy then
				return nil
			end
			return run
		end)
	end)

	if not ok then
		warn("No se pudo guardar el fantasma de " .. levelId .. ": " .. tostring(err))
	end
end

--[[
	Las lineas y las notas (ver Skins). La cartera vive en el registro del
	jugador bajo _wallet; el cliente la ve por dos atributos que replican
	solos: Notas (cuantas tiene) y Skin (la linea que lleva puesta).
]]
local function walletOf(player)
	ensureLoaded(player)
	local data = cache[player.UserId]
	data._wallet = Skins.wallet(data._wallet)
	return data._wallet, data
end

local function skinStats(data)
	local levelsByWorld = {}
	for _, world in ipairs(Lobby.WORLDS) do
		levelsByWorld[world.id] = Lobby.levelsOf(world.id)
	end
	return Skins.stats(data, levelsByWorld)
end

local function syncWallet(player)
	local wallet, data = walletOf(player)
	player:SetAttribute("Notas", wallet.notas)
	for _, slot in pairs(Skins.SLOTS) do
		player:SetAttribute(slot.attribute, wallet[slot.field])
	end
	-- (13/11/2026) los corazones también se ven en la interfaz
	player:SetAttribute("Hearts", Economy.heartsRecord(data._hearts).hearts)
	-- (18/11/2026) y los cubos
	player:SetAttribute("Cubos", Economy.cubesRecord(data._cubes).cubes)
end

-- Los corazones del jugador (Economy.heartsRecord), siempre al día.
local function heartsOf(player)
	ensureLoaded(player)
	local data = cache[player.UserId]
	data._hearts = Economy.heartsRecord(data._hearts)
	return data._hearts, data
end

local function setHearts(player, record)
	local data = cache[player.UserId]
	data._hearts = record
	player:SetAttribute("Hearts", record.hearts)
end

-- (18/11/2026) Los cubos (Economy.cubesRecord): intentos de niveles cerrados.
local function cubesOf(player)
	ensureLoaded(player)
	local data = cache[player.UserId]
	data._cubes = Economy.cubesRecord(data._cubes)
	return data._cubes, data
end

local function setCubes(player, record)
	local data = cache[player.UserId]
	data._cubes = record
	player:SetAttribute("Cubos", record.cubes)
end

--[[
	LAS MÉTRICAS DE LA ECONOMÍA (13/11/2026): cada entrada o salida de notas
	y corazones se apunta en Roblox (AnalyticsService), que la enseña en el
	panel de la experiencia. Así se ajustan los precios con datos, no a ojo
	(PLAN_HISTORIA_Y_ECONOMIA.md, 2.9). source = true si entra.
]]
local function logEconomy(player, source, currency, amount, balance, kind, sku)
	if not amount or amount <= 0 then
		return
	end
	pcall(function()
		AnalyticsService:LogEconomyEvent(
			player,
			source and Enum.AnalyticsEconomyFlowType.Source or Enum.AnalyticsEconomyFlowType.Sink,
			currency,
			amount,
			balance or 0,
			kind,
			sku
		)
	end)
end
local ECO = {
	gameplay = Enum.AnalyticsEconomyTransactionType.Gameplay.Name,
	shop = Enum.AnalyticsEconomyTransactionType.Shop.Name,
	iap = Enum.AnalyticsEconomyTransactionType.IAP.Name,
	timed = Enum.AnalyticsEconomyTransactionType.TimedReward.Name,
	onboarding = Enum.AnalyticsEconomyTransactionType.Onboarding.Name,
	contextual = Enum.AnalyticsEconomyTransactionType.ContextualPurchase.Name,
}

--[[
	Logros (ver Achievements): contadores en _stats y lo cumplido en
	_achievements. Cada logro nuevo da sus notas (y su diseño, si tiene),
	y se le avisa al cliente para que lo celebre.
]]
local function statsOf(player)
	ensureLoaded(player)
	local data = cache[player.UserId]
	data._stats = Achievements.counters(data._stats)
	return data._stats, data
end

--[[
	Lo diario (ver Daily): el cofre con racha y el desafio del dia. El
	desafio es el mismo para todos ese dia; se calcula una vez por dia y
	servidor (contar las coronas de un nivel arma su mundo).
]]
local function dailyOf(player)
	ensureLoaded(player)
	local data = cache[player.UserId]
	data._daily = Daily.record(data._daily)
	return data._daily
end

local challengeCache: { day: number?, value: any } = {}
local function challengeToday()
	local today = Daily.day()
	if challengeCache.day ~= today then
		local levels = {}
		for _, id in ipairs(Chart.listLevels()) do
			table.insert(levels, id)
		end
		for _, id in ipairs(Chart.listRegistered()) do
			if Chart.getLevel(id).official then
				table.insert(levels, id)
			end
		end
		-- Si el dueño marco niveles "Diario" (panel Revisar), solo esos.
		levels = Daily.pool(levels, function(id)
			local level = Chart.getLevel(id)
			return level ~= nil and level.daily == true
		end)
		-- Lo que tiene cada nivel (lo que puso su autor) decide que reglas
		-- tocan: sin coronas no se piden coronas, y los diamantes se piden
		-- por el numero de ese nivel.
		challengeCache = { day = today, value = Daily.challenge(today, levels, function(id)
			local ok, info = pcall(function()
				local world = World.forRun(Chart.getLevel(id), id)
				return { crowns = #world.crowns, diamonds = #world.diamonds }
			end)
			return ok and info or { crowns = 0, diamonds = 0 }
		end) }
	end
	return challengeCache.value
end

--[[
	(18/11/2026) LAS INSIGNIAS DE ROBLOX: los logros que tienen una
	(Config.badges, id del logro -> id de la insignia) se dan con
	BadgeService al cumplirse, y al entrar se dan las de los logros que ya
	estaban hechos (por si la insignia se creó después). Una vez por
	sesión y logro, sin bloquear nada.
]]
local BadgeService = game:GetService("BadgeService")
local badgeDone = {}
local function awardBadges(player, ids)
	local map = Config.badges or {}
	badgeDone[player] = badgeDone[player] or {}
	for _, achId in ipairs(ids) do
		local badgeId = map[achId]
		if typeof(badgeId) == "number" and badgeId > 0 and not badgeDone[player][achId] then
			badgeDone[player][achId] = true
			task.spawn(function()
				local okHas, has = pcall(function()
					return BadgeService:UserHasBadgeAsync(player.UserId, badgeId)
				end)
				if okHas and not has and player.Parent then
					pcall(function()
						BadgeService:AwardBadge(player.UserId, badgeId)
					end)
				end
			end)
		end
	end
end
Players.PlayerRemoving:Connect(function(player)
	badgeDone[player] = nil
end)

local function checkAchievements(player)
	local _, data = statsOf(player)
	data._achievements = typeof(data._achievements) == "table" and data._achievements or {}
	local st = Achievements.stats(data, Config.currentLevel)
	local fresh = Achievements.newlyDone(st, data._achievements)
	if #fresh == 0 then
		return
	end
	local wallet = walletOf(player)
	for _, def in ipairs(fresh) do
		data._achievements[def.id] = true
		wallet.notas += def.reward or 0
		if def.skin then
			wallet.skins[def.skin] = true
		end
		achievementUnlocked:FireClient(player, { id = def.id, name = def.name, reward = def.reward, skin = def.skin })
	end
	do
		local ids = {}
		for _, def in ipairs(fresh) do
			table.insert(ids, def.id)
		end
		awardBadges(player, ids)
	end
	queueSave(player)
	syncWallet(player)
end

-- (18/11/2026) Sumar a un contador de los logros nuevos (o subir su máximo)
-- y mirar si se cumple alguno.
local function bump(player, key, n)
	local st = statsOf(player)
	st[key] = (st[key] or 0) + (n or 1)
	checkAchievements(player)
end
local function bumpMax(player, key, v)
	local st = statsOf(player)
	if typeof(v) == "number" and v > (st[key] or 0) then
		st[key] = math.floor(v)
		checkAchievements(player)
	end
end

--[[
	LO PREMIUM (ver Premium y Titles). El registro va en _premium (pases,
	potenciadores, compras ya dadas) y en _titles (titulos comprados o
	pescados y el que se lleva puesto). El cliente lo ve por atributos:
	Vip, BoostNotas y BoostLuck (cuando vencen, en os.time) y Title.
]]
local function premiumOf(player)
	ensureLoaded(player)
	local data = cache[player.UserId]
	data._premium = Premium.record(data._premium)
	return data._premium, data
end

-- Lo que miran los titulos para saber si son tuyos.
local function titleCtx(player, data)
	local fishing = typeof(data._fishing) == "table" and data._fishing or {}
	return {
		passes = Premium.record(data._premium).passes,
		parkour = Minigames.parkourRecord(data._parkour).count,
		fishCount = typeof(fishing.count) == "number" and fishing.count or 0,
		achievements = typeof(data._achievements) == "table" and data._achievements or {},
		tester = Skins.isTester(player.UserId),
		tutor = data._tutor == true,
	}
end

local function syncPremium(player)
	local rec, data = premiumOf(player)
	player:SetAttribute("Vip", rec.passes.vip == true)
	player:SetAttribute("BoostNotas", rec.boosts.notas2 or 0)
	player:SetAttribute("BoostLuck", rec.boosts.luck or 0)
	local titles = Titles.record(data._titles)
	local equipped = titles.equipped
	if equipped and not Titles.owns(titles, Titles.byId(equipped), titleCtx(player, data)) then
		equipped = nil
	end
	player:SetAttribute("Title", equipped or "")
end

-- Las notas de un premio jugando, con el VIP y el x2 si los hay.
local function boosted(player, notas)
	local rec = premiumOf(player)
	return Premium.boosted(rec, notas, os.time())
end

-- Dar un pase: lo apunta y entrega sus disenos.
local function grantPass(player, key)
	local pass = Premium.pass(key)
	if not pass then
		return
	end
	local rec = premiumOf(player)
	rec.passes[key] = true
	local wallet = walletOf(player)
	for _, id in ipairs(pass.skins or {}) do
		wallet.skins[id] = true
	end
	queueSave(player)
	syncWallet(player)
	syncPremium(player)
end

--[[
	Los PASES se miran al entrar (UserOwnsGamePassAsync) y al comprarlos.
	Con su numero en 0 no se venden, y solo los tienen las cuentas de
	prueba (Skins.isTester, que no se guarda).
]]
local function checkPasses(player)
	for _, pass in ipairs(Premium.PASSES) do
		if pass.id > 0 and not premiumOf(player).passes[pass.key] then
			local ok, owns = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, pass.id)
			end)
			if ok and owns then
				grantPass(player, pass.key)
			end
		end
	end
end
MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
	local pass = Premium.passById(passId)
	if purchased and pass then
		grantPass(player, pass.key)
		if pass.key == "avatar" then
			walletOf(player).equipped = "avatar"
			syncWallet(player)
		end
	end
end)

--[[
	Los PRODUCTOS (potenciadores y paquetes de notas). Roblox llama a esto
	cuando alguien paga, y lo vuelve a llamar hasta que se conteste
	"dado": por eso se guarda AL MOMENTO y, si no se pudo guardar, se
	deshace y se contesta "todavia no" (Roblox lo reintentara). El id de
	compra se recuerda para no dar nunca dos veces lo mismo.
]]
--[[
	LAS DONACIONES (12/11/2026). Una donación no da nada en el juego: se
	suma al total de quien dona (MixingLine_Donations_v1, con los ids de
	compra para no contar dos veces) y ese total va al tablero
	(MixingLine_DonorsTop_v1, ordenado; lo lee LobbyService). No hace falta
	que el jugador siga en el servidor.
]]
local donationStore = DataStoreService:GetDataStore("MixingLine_Donations_v1")
local donorsTop = DataStoreService:GetOrderedDataStore("MixingLine_DonorsTop_v1")
local function donationOf(productId)
	for _, d in ipairs(Config.donations or {}) do
		if d.id ~= 0 and d.id == productId then
			return d
		end
	end
	return nil
end
local function donate(info, robux)
	local key = tostring(info.PlayerId)
	local purchase = tostring(info.PurchaseId)
	local total = nil
	local ok = pcall(function()
		donationStore:UpdateAsync(key, function(old)
			old = typeof(old) == "table" and old or {}
			old.total = tonumber(old.total) or 0
			old.receipts = typeof(old.receipts) == "table" and old.receipts or {}
			total = old.total
			if old.receipts[purchase] then
				return nil -- ya contada (un reintento de Roblox)
			end
			old.total += robux
			old.receipts[purchase] = os.time()
			-- solo las 100 últimas compras (basta para los reintentos)
			local n, oldest, oldestT = 0, nil, math.huge
			for id, at in pairs(old.receipts) do
				n += 1
				if at < oldestT then
					oldest, oldestT = id, at
				end
			end
			if n > 100 and oldest then
				old.receipts[oldest] = nil
			end
			total = old.total
			return old
		end)
	end)
	if not ok then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	pcall(function()
		donorsTop:SetAsync(key, total)
	end)
	-- el tablero se refresca enseguida (LobbyService mira este atributo)
	ReplicatedStorage:SetAttribute("DonorsVersion", (ReplicatedStorage:GetAttribute("DonorsVersion") or 0) + 1)
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

MarketplaceService.ProcessReceipt = function(info)
	local donation = donationOf(info.ProductId)
	if donation then
		return donate(info, donation.robux)
	end
	-- (15/11/2026) CORAZONES CON ROBUX: los que caben hasta el tope de 10
	-- (el cliente no deja comprar si no caben).
	local hr = Config.heartsRobux or {}
	local heartCount = (info.ProductId ~= 0 and info.ProductId == hr.one and 1)
		or (info.ProductId ~= 0 and info.ProductId == hr.five and 5) or nil
	if heartCount then
		local buyer = Players:GetPlayerByUserId(info.PlayerId)
		if not buyer then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		local _, pdata = walletOf(buyer)
		pdata._receipts = typeof(pdata._receipts) == "table" and pdata._receipts or {}
		local key = tostring(info.PurchaseId)
		if pdata._receipts[key] then
			return Enum.ProductPurchaseDecision.PurchaseGranted
		end
		local hearts = heartsOf(buyer)
		local more, added = Economy.addHearts(hearts, heartCount)
		setHearts(buyer, more)
		pdata._receipts[key] = true
		if not save(buyer) then
			pdata._receipts[key] = nil
			setHearts(buyer, hearts)
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		logEconomy(buyer, true, "Corazones", added, more.hearts, ECO.iap, "robux-" .. heartCount)
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	-- (14/11/2026, H4) EL FAST PASS: abre la siguiente Pista cerrada (o
	-- todas). Solo deja jugarlas antes: nada de ventaja (Pistas.grantPass).
	local fast = Config.fastPass or {}
	local passKind = (info.ProductId ~= 0 and info.ProductId == fast.siguiente and "siguiente")
		or (info.ProductId ~= 0 and info.ProductId == fast.todas and "todas") or nil
	if passKind then
		local buyer = Players:GetPlayerByUserId(info.PlayerId)
		if not buyer then
			return Enum.ProductPurchaseDecision.NotProcessedYet
		end
		local _, pdata = walletOf(buyer)
		local before = pdata._pistas
		local after = Pistas.grantPass(pdata, passKind, tostring(info.PurchaseId))
		if after then
			pdata._pistas = after
			if not save(buyer) then
				pdata._pistas = before
				return Enum.ProductPurchaseDecision.NotProcessedYet
			end
			buyer:SetAttribute("PistasVersion", (buyer:GetAttribute("PistasVersion") or 0) + 1)
		end
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	local player = Players:GetPlayerByUserId(info.PlayerId)
	local product = Premium.productById(info.ProductId)
	if not player or not product then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local rec = premiumOf(player)
	local wallet = walletOf(player)
	local before = { boosts = table.clone(rec.boosts), receipts = table.clone(rec.receipts), notas = wallet.notas }
	local notas = Premium.grant(rec, product.key, tostring(info.PurchaseId), os.time())
	if notas == nil then
		-- Ya estaba dado (un reintento de Roblox).
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	-- (12/11/2026) el extra de la oferta, si el producto está de oferta ahora
	local bonus, kind = Offers.robuxBonus(product.key, os.time())
	if bonus and kind == "notas" and notas > 0 then
		notas += math.floor(notas * bonus + 0.5)
	elseif bonus and kind == "time" and product.boost then
		Premium.addBoost(rec, product.boost, math.floor((product.seconds or 0) * bonus), os.time())
	end
	wallet.notas += notas
	if not save(player) then
		rec.boosts, rec.receipts, wallet.notas = before.boosts, before.receipts, before.notas
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	syncWallet(player)
	syncPremium(player)
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

-- Al entrar: cargar su registro, su cartera, y avisar a su cliente si usa
-- el modo oscuro (la pantalla de carga lo lee del atributo DarkMode).
-- Tester: las cuentas del editor lo tienen todo para probarlo (Skins).
Players.PlayerAdded:Connect(function(player)
	ensureLoaded(player)
	local data = cache[player.UserId]
	local saved = data and data._settings
	player:SetAttribute("DarkMode", typeof(saved) == "table" and saved.dark == true)
	player:SetAttribute("Tester", Skins.isTester(player.UserId))
	syncWallet(player)
	syncPremium(player)
	-- (28/11/2026) los Bravos de la Orquesta del Granero (desbloquean músicos):
	-- el servidor de la Orquesta los suma en el atributo OrquestaBravos; aquí
	-- se cargan del registro al entrar y se guardan cuando cambian
	player:SetAttribute("OrquestaBravos", math.clamp(math.floor(tonumber(data and data._orquestaBravos) or 0), 0, 1000))
	player:GetAttributeChangedSignal("OrquestaBravos"):Connect(function()
		local d = cache[player.UserId]
		if d then
			d._orquestaBravos = math.clamp(math.floor(tonumber(player:GetAttribute("OrquestaBravos")) or 0), 0, 1000)
			queueSave(player)
		end
	end)
	task.spawn(checkPasses, player)
	-- (18/11/2026) las insignias de los logros que ya tenía, y los logros
	-- nuevos que ya cumplía (se revisan también al entrar)
	task.spawn(function()
		pcall(checkAchievements, player)
		local okA, dataA = pcall(function()
			local _, d = statsOf(player)
			return d
		end)
		if okA and typeof(dataA) == "table" and typeof(dataA._achievements) == "table" then
			local ids = {}
			for id, v in pairs(dataA._achievements) do
				if v == true then
					table.insert(ids, id)
				end
			end
			awardBadges(player, ids)
		end
	end)
end)
Players.PlayerRemoving:Connect(function(player)
	save(player)
	cache[player.UserId] = nil
end)

--[[
	El registro de un nivel: { done, best, diamonds, crowns }. best es la fraccion
	de la cancion a la que se llego (1 = completado) y diamonds los que se
	recogieron en la mejor pasada de diamantes, que no tiene por que ser la
	misma corrida. Los registros viejos eran solo `true`; se leen como
	completado sin diamantes y se reescriben en el formato nuevo al primer
	reporte.
]]
local function entryOf(data, levelId)
	local raw = data[levelId]
	if raw == true then
		return { done = true, best = 1, diamonds = 0, crowns = 0 }
	elseif typeof(raw) == "table" then
		return {
			done = raw.done == true,
			best = typeof(raw.best) == "number" and raw.best or 0,
			diamonds = typeof(raw.diamonds) == "number" and raw.diamonds or 0,
			crowns = typeof(raw.crowns) == "number" and raw.crowns or 0,
			-- Cuantos diamantes tiene el nivel (para saber si es perfecto).
			of = typeof(raw.of) == "number" and raw.of or nil,
			-- (13/11/2026) el último día que lo completó (Economy: +20 el
			-- primero de cada día)
			clearDay = typeof(raw.clearDay) == "number" and raw.clearDay or nil,
		}
	end
	return { done = false, best = 0, diamonds = 0, crowns = 0 }
end

--[[
	El nivel de un id, venga de donde venga: un archivo de Levels, uno oficial
	del editor (registrado en Chart), o un nivel del editor que aun no es
	oficial (draft = true: se juzga igual, pero solo sirve para verificarlo;
	no da progreso ni fantasma).
]]
-- Los mundos del juez ya armados, por nivel (ver checkRun).
local judgeWorlds = {}

local function levelFor(levelId)
	local ok, level = pcall(Chart.getLevel, levelId)
	if ok and level then
		return level, false
	end
	if EditorStore.isEditorId(levelId) then
		local data = EditorStore.load(levelId)
		if data then
			return LevelData.toLevel(data, levelId), true
		end
	end
	return nil
end

--[[
	CADA CORRIDA SE REPORTA, termine como termine, con los segundos en que el
	jugador toco. El servidor no le cree nada al cliente: repite la corrida en
	la misma simulacion (Run.judge) y de ahi sale TODO lo que se guarda: si
	llego a la meta, hasta donde llego, que recogio y lo preciso que fue al
	ritmo. Lo que el cliente dice (elapsed, finished) solo sirve para saber
	hasta donde repetir.

	from (opcional): la corrida siguio desde un checkpoint en ese segundo
	("Continuar"). Los toques son los de la corrida que lo alcanzo hasta ese
	segundo mas los de despues; repetidos desde el principio pasan por el
	mismo checkpoint en el mismo paso, asi que el servidor se rehace el solo
	el punto de partida. Si la repeticion no pasa por un checkpoint en `from`,
	la corrida se rechaza. Lo recogido antes no cuenta y no compite por el
	fantasma.
]]
reportRun.OnServerEvent:Connect(function(player, levelId, elapsedTime, taps, _claimedFinished, from)
	if typeof(levelId) ~= "string" or typeof(elapsedTime) ~= "number"
		or elapsedTime ~= elapsedTime or elapsedTime <= 0 then
		return
	end
	if from ~= nil and (typeof(from) ~= "number" or from ~= from or from < 0) then
		return
	end
	if not Run.validTaps(taps) then
		return
	end

	local level, draft = levelFor(levelId)
	if not level then
		return
	end
	-- (14/11/2026, H4) un nivel de una Pista aún cerrada no da progreso (la
	-- pantalla ya no deja jugarlo; esto es por si alguien lo fuerza)
	do
		local pista = not draft and Pistas.pistaOfLevel(levelId)
		if pista and not Skins.isTester(player.UserId) then
			local _, pdata = walletOf(player)
			if not Pistas.open(pdata, pista.id) then
				-- (18/11/2026) salvo que sea el intento de un CUBO (Economy)
				local rec = cubesOf(player)
				local okTrial, after = Economy.trialOk(rec, levelId, os.time(), from ~= nil)
				if not okTrial then
					return
				end
				setCubes(player, after)
			end
		end
	end

	-- (05/11/2026) El mundo de un nivel del juego se arma una vez (con el
	-- terreno como suelo son miles de piezas): se guarda por nivel. Los
	-- borradores del editor cambian, así que esos se arman cada vez.
	local ok, world
	local cached = not draft and judgeWorlds[levelId]
	if cached and cached.level == level then
		ok, world = true, cached.world
	else
		ok, world = pcall(World.forRun, level, levelId)
		if ok and world and not draft then
			judgeWorlds[levelId] = { level = level, world = world }
		end
	end
	if not ok or not world then
		return
	end
	-- Un poco mas de lo que dice el cliente (la red y el ultimo frame), y
	-- nunca mas que MAX_RUN.
	local verdict = Run.judge(world, taps, math.min(elapsedTime + 0.5, MAX_RUN), from)
	if not verdict or not verdict.checkpointOk then
		return
	end
	local finished = verdict.finished
	local accuracy = Run.accuracy(verdict.hits, world.bpm, world.firstBeatOffset)

	-- Verificar (E5): el autor completo su nivel del editor, desde el inicio.
	-- Lo que tardo y sus toques quedan como la duracion y la solucion.
	if finished and not from and EditorStore.isEditorId(levelId) then
		if EditorStore.verify(levelId, player.UserId, verdict.t, taps) then
			local stats = statsOf(player)
			stats.verified += 1
			checkAchievements(player)
		end
	end
	if draft then
		return
	end
	-- (13/11/2026) Continuar cuesta un corazón: solo vale si se pidió antes
	-- (UseHeart dejó el permiso para este nivel). Sin permiso, no cuenta.
	if from then
		local token = continueTokens[player.UserId]
		if not token or token.levelId ~= levelId or os.clock() - token.at > 900 then
			return
		end
		continueTokens[player.UserId] = nil
	end

	-- Hasta donde llego: completado es 1; si no, lo que recorrio de lo que
	-- dura el nivel (sin saberlo, nada: no se puede inventar un porcentaje).
	local length = world.length
	local fraction = finished and 1 or (length and math.clamp(verdict.t / length, 0, 0.99) or 0)
	local diamonds, crowns = verdict.diamonds, verdict.crowns

	ensureLoaded(player)
	local data = cache[player.UserId]
	local entry = entryOf(data, levelId)
	-- Como estaba ANTES de esta corrida: la economía paga lo nuevo.
	local before = { done = entry.done, diamonds = entry.diamonds, crowns = entry.crowns, clearDay = entry.clearDay }
	-- (18/11/2026) para los cubos: ¿era ya perfecto? ¿estaba su Pista completa?
	local cubePista = Pistas.pistaOfLevel(levelId)
	local wasPistaComplete = cubePista ~= nil and Pistas.complete(data, cubePista)
	local wasPerfect = entry.done and entry.diamonds >= #world.diamonds and entry.crowns >= #(world.crowns or {})
	local changed = data[levelId] == true or data[levelId] == nil
	if finished and not entry.done then
		entry.done = true
		changed = true
	end
	if fraction > entry.best then
		entry.best = fraction
		changed = true
	end
	if diamonds > entry.diamonds then
		entry.diamonds = diamonds
		changed = true
	end
	if crowns > entry.crowns then
		entry.crowns = crowns
		changed = true
	end
	-- Cuantos diamantes tiene el nivel: "perfecto" es tenerlos todos (ver
	-- Achievements.stats).
	if entry.of ~= #world.diamonds then
		entry.of = #world.diamonds
		changed = true
	end
	data[levelId] = entry
	if changed then
		historiaCambio:FireClient(player)
	end

	-- (18/11/2026) LOS CUBOS que se ganan jugando: el primer PERFECTO de un
	-- nivel (sin revivir: lo revivido no cuenta para "perfecto") y completar
	-- una Pista entera por primera vez.
	do
		local gained, why = 0, nil
		if finished and not from and not wasPerfect and diamonds >= #world.diamonds and crowns >= #(world.crowns or {}) then
			gained += Economy.CUBES_PERFECT
			why = "perfecto"
		end
		if finished and cubePista and not wasPistaComplete and Pistas.complete(data, cubePista) then
			gained += Economy.CUBES_PISTA
			why = why and (why .. "+pista") or "pista"
			statsOf(player).pistas += 1
		end
		if gained > 0 then
			local more, added = Economy.addCubes(cubesOf(player), gained)
			setCubes(player, more)
			if added > 0 then
				logEconomy(player, true, "Cubos", added, more.cubes, ECO.timed, why)
				player:SetAttribute("CuboGanado", tostring(os.clock()) .. ":" .. tostring(added) .. ":" .. why)
			end
		end
	end

	-- Contadores para los logros.
	local stats = statsOf(player)
	stats.runs += 1
	if finished then
		stats.finishes += 1
		if from then
			stats.continues += 1
		elseif accuracy and accuracy < 0.04 then
			stats.precise += 1
		end
	else
		stats.deaths += 1
	end

	-- El desafio del dia: una vez por dia, completando con lo que pide.
	local challenge = challengeToday()
	if challenge and challenge.levelId == levelId and Daily.passes(challenge.rule, finished, from ~= nil, diamonds, crowns) then
		local record = dailyOf(player)
		local today = Daily.day()
		if record.challenge ~= today then
			record.challenge = today
			stats.challenges += 1 -- (la misma tabla: statsOf hace una copia nueva)
			local wallet = walletOf(player)
			wallet.notas += challenge.reward
			player:SetAttribute("Notas", wallet.notas)
			logEconomy(player, true, "Notas", challenge.reward, wallet.notas, ECO.timed, "desafio")
			-- y un corazón (Economy)
			local hearts = heartsOf(player)
			local more, added = Economy.addHearts(hearts, Economy.HEARTS_CHALLENGE)
			setHearts(player, more)
			logEconomy(player, true, "Corazones", added, more.hearts, ECO.timed, "desafio")
			achievementUnlocked:FireClient(player, { id = "daily", daily = true, name = "Desafío diario", reward = challenge.reward })
		end
		-- A la tabla del dia, si mejora lo suyo. Cuenta cada vez que se
		-- cumple, no solo la primera.
		local points = Daily.score(diamonds, crowns, accuracy)
		task.spawn(pcall, function()
			dailyBoard(today):UpdateAsync(tostring(player.UserId), function(old)
				if typeof(old) == "number" and old >= points then
					return nil
				end
				return points
			end)
		end)
		local best = record.best
		if record.bestDay ~= today or typeof(best) ~= "number" or points > best then
			record.best, record.bestDay = points, today
		end
		boardCache.at = -math.huge
	end

	-- Notas por la corrida (ya aceptada), tambien al continuar. Desde el
	-- 13/11/2026 se paga por PROGRESAR (Economy.runReward): la primera vez
	-- mucho, repetir poco, y solo los diamantes y coronas nuevos.
	local earned, parts, clearDay = Economy.runReward(before, {
		finished = finished, fraction = fraction, diamonds = diamonds, crowns = crowns,
	}, Daily.day())
	if clearDay ~= before.clearDay then
		entry.clearDay = clearDay
		data[levelId] = entry
		changed = true
	end
	-- El VIP y el x2 multiplican lo de jugar, no el premio de la primera vez.
	local first = parts.firstClear or 0
	earned = boosted(player, earned - first) + first
	stats.notasEarned += earned
	if earned > 0 then
		local wallet = walletOf(player)
		wallet.notas += earned
		player:SetAttribute("Notas", wallet.notas)
		logEconomy(player, true, "Notas", earned, wallet.notas, ECO.gameplay, first > 0 and "primera-vez" or "partida")
		changed = true
	end
	-- Completar un nivel por primera vez regala un corazón.
	if first > 0 then
		local hearts = heartsOf(player)
		local more, added = Economy.addHearts(hearts, Economy.HEARTS_FIRST_CLEAR)
		setHearts(player, more)
		logEconomy(player, true, "Corazones", added, more.hearts, ECO.gameplay, "primera-vez")
	end
	if changed then
		queueSave(player)
	end
	-- Los contadores de los logros cambian en cada corrida.
	queueSave(player)
	checkAchievements(player)

	-- Se evalua siempre, no solo la primera vez: repetir un nivel que ya
	-- estaba completado es justamente como se mejora el fantasma.
	if finished and not from and accuracy then
		saveGhost(player, levelId, taps, accuracy)
	end
end)

-- Ajustes del jugador. Viven en el mismo registro que el progreso, bajo
-- una clave que ningun nivel puede usar, y solo se guarda lo que se
-- reconoce: un cliente no puede meter cualquier cosa en su registro.
setSettings.OnServerEvent:Connect(function(player, incoming)
	if typeof(incoming) ~= "table" or typeof(incoming.guide) ~= "boolean" then
		return
	end
	local music = incoming.music
	if typeof(music) ~= "number" or music ~= music then
		music = 0.8
	end
	ensureLoaded(player)
	local data = cache[player.UserId]
	local offset = incoming.offset
	if typeof(offset) ~= "number" or offset ~= offset then
		offset = 0
	end
	-- (18/11/2026) + los gráficos de los Ajustes v5 (solo valores conocidos)
	local shadows = incoming.shadows
	if shadows ~= "off" and shadows ~= "sharp" then
		shadows = "soft"
	end
	data._settings = {
		guide = incoming.guide,
		music = math.clamp(music, 0, 1),
		dark = incoming.dark == true,
		offset = math.clamp(offset, 0, 0.3),
		shadows = shadows,
		bloom = incoming.bloom ~= false,
		fps = incoming.fps == true,
		-- (21/11/2026) la calidad gráfica del lobby
		calidad = (incoming.calidad == "baja" or incoming.calidad == "media" or incoming.calidad == "alta") and incoming.calidad or "auto",
	}
	player:SetAttribute("DarkMode", incoming.dark == true)
	queueSave(player)
end)

-- Comprar una linea con notas, o reclamar una de logro.
buySkin.OnServerInvoke = function(player, id)
	if typeof(id) ~= "string" then
		return { ok = false, error = "no existe" }
	end
	local wallet, data = walletOf(player)
	-- (12/11/2026) si está de oferta ahora, al precio de la oferta
	local after, why = Skins.buy(wallet, id, skinStats(data), Offers.notasPrice(id, os.time()))
	if not after then
		return { ok = false, error = why }
	end
	data._wallet = after
	queueSave(player)
	syncWallet(player)
	checkAchievements(player)
	local now = walletOf(player)
	return { ok = true, notas = now.notas, skins = now.skins }
end

-- Ponerse una linea que ya es suya.
equipSkin.OnServerEvent:Connect(function(player, id)
	if typeof(id) ~= "string" then
		return
	end
	local wallet, data = walletOf(player)
	local skin = Skins.byId(id)
	if Skins.owns(wallet, skin, skinStats(data), player.UserId) then
		wallet[Skins.SLOTS[Skins.kindOf(skin)].field] = id
		queueSave(player)
		syncWallet(player)
	end
end)

-- Abrir el cofre diario.
claimChest.OnServerInvoke = function(player)
	local record = dailyOf(player)
	local after, notas = Daily.claim(record, Daily.day())
	if not after then
		return { ok = false, streak = record.streak }
	end
	local data = cache[player.UserId]
	data._daily = after
	local wallet = walletOf(player)
	wallet.notas += notas
	logEconomy(player, true, "Notas", notas, wallet.notas, ECO.timed, "cofre")
	-- y corazones: uno, o tres el séptimo día de racha (Economy)
	local hearts = heartsOf(player)
	local more, added = Economy.addHearts(hearts, Economy.chestHearts(after.streak))
	setHearts(player, more)
	logEconomy(player, true, "Corazones", added, more.hearts, ECO.timed, "cofre")
	bumpMax(player, "streakMax", after.streak)
	queueSave(player)
	syncWallet(player)
	return { ok = true, reward = notas, streak = after.streak, hearts = added }
end

--[[
	(18/11/2026) LA RULETA DEL RITMO (Ruleta, paquete v5 de Grok; premios
	aprobados por el dueño): un giro gratis al día. El servidor elige el
	premio y lo da; el cliente solo enseña dónde cae.
]]
do
	local Ruleta = require(Modules:WaitForChild("Ruleta"))
	local rng = Random.new()
	local function ruletaOf(player)
		ensureLoaded(player)
		local data = cache[player.UserId]
		data._ruleta = Ruleta.record(data._ruleta)
		return data._ruleta, data
	end
	local function estado(player)
		local rec = ruletaOf(player)
		local now = os.time()
		return {
			puede = Ruleta.puede(rec, Daily.day(now)),
			falta = Ruleta.falta(rec, now),
			seguro = rec.seguro,
			spins = rec.spins,
			-- (18/11/2026) los giros con notas
			pagables = Ruleta.pagablesHoy(rec, Daily.day(now)),
			precio = Ruleta.PRECIO,
		}
	end
	remote("GetRuleta", "RemoteFunction").OnServerInvoke = function(player)
		return estado(player)
	end
	remote("SpinRuleta", "RemoteFunction").OnServerInvoke = function(player, pagar)
		local rec, data = ruletaOf(player)
		local after, k
		if pagar == true then
			-- (18/11/2026) un giro más, pagado con notas (Ruleta.girarPagado)
			local w = walletOf(player)
			local left
			after, k, left = Ruleta.girarPagado(rec, Daily.day(), rng:NextNumber(), w.notas)
			if after then
				w.notas = left
				logEconomy(player, false, "Notas", Ruleta.PRECIO, w.notas, ECO.shop, "ruleta-giro")
			end
		else
			after, k = Ruleta.girar(rec, Daily.day(), rng:NextNumber())
		end
		if not after then
			local e = estado(player)
			e.ok = false
			return e
		end
		data._ruleta = after
		local p = Ruleta.PREMIOS[k]
		local premio = { id = p.id, k = k, nombre = p.nombre }
		local wallet = walletOf(player)
		local function notas(n)
			wallet.notas += n
			premio.notas = (premio.notas or 0) + n
			logEconomy(player, true, "Notas", n, wallet.notas, ECO.timed, "ruleta")
		end
		if p.tipo == "notas" then
			notas(p.n)
		elseif p.tipo == "corazones" then
			local more, added = Economy.addHearts(heartsOf(player), p.n)
			setHearts(player, more)
			premio.corazones = added
			if added > 0 then
				logEconomy(player, true, "Corazones", added, more.hearts, ECO.timed, "ruleta")
			end
			-- los que no caben (tope de corazones), en notas a su precio
			if p.n > added then
				notas((p.n - added) * Economy.HEART_PRICE)
			end
		elseif p.tipo == "x2" then
			local prem = premiumOf(player)
			Premium.addBoost(prem, "notas2", p.segundos, os.time())
			premio.segundos = p.segundos
			syncPremium(player)
		else
			-- el cofre grande: 1.000 notas o un diseño que no tengas
			local stats = skinStats(data)
			local opciones = Ruleta.disenos(Skins.LIST, function(s)
				return Skins.owns(wallet, s, stats, player.UserId)
			end, function(s)
				return Skins.guardianLocked(s, stats)
			end)
			if #opciones > 0 and rng:NextNumber() < 0.5 then
				local s = opciones[rng:NextInteger(1, #opciones)]
				wallet.skins[s.id] = true
				premio.diseno = s.id
				premio.disenoNombre = s.name
			else
				notas(p.n)
			end
		end
		bump(player, "ruleta")
		if k == Ruleta.COFRE then
			bump(player, "ruletaCofre")
		end
		queueSave(player)
		syncWallet(player)
		local e = estado(player)
		e.ok = true
		e.premio = premio
		return e
	end
end

--[[
	CORAZONES Y GUÍA (13/11/2026, Economy). Los permisos para continuar y los
	pases de guía viven en memoria: duran la sesión.
]]

local guidePasses = {}

-- Revivir en el checkpoint: gratis al aprender, un corazón, o la cortesía.
useHeart.OnServerInvoke = function(player, levelId)
	if typeof(levelId) ~= "string" then
		return { ok = false }
	end
	local hearts = heartsOf(player)
	local wallet = walletOf(player)
	local after, how = Economy.revive(hearts, levelId, wallet.notas, Daily.day())
	if not after then
		return { ok = false, need = Economy.HEART_PRICE, notas = wallet.notas, hearts = hearts.hearts }
	end
	setHearts(player, after)
	if how == "heart" then
		logEconomy(player, false, "Corazones", 1, after.hearts, ECO.gameplay, "revivir")
	end
	continueTokens[player.UserId] = { levelId = levelId, at = os.clock() }
	queueSave(player)
	return { ok = true, how = how, hearts = after.hearts }
end

-- (14/11/2026, H4) Abrir una Pista con notas (Pistas.buy: 4.000; solo deja
-- jugar sus niveles antes; lo demás se gana jugando).
remote("BuyPista", "RemoteFunction").OnServerInvoke = function(player, id)
	if typeof(id) ~= "string" then
		return { ok = false, why = "no existe" }
	end
	local wallet, pdata = walletOf(player)
	local after, leftOrWhy = Pistas.buy(pdata, id, wallet.notas)
	if not after then
		return { ok = false, why = leftOrWhy }
	end
	local price = wallet.notas - leftOrWhy
	wallet.notas = leftOrWhy
	pdata._pistas = after
	logEconomy(player, false, "Notas", price, wallet.notas, ECO.shop, "pista-" .. id)
	queueSave(player)
	syncWallet(player)
	return { ok = true, notas = wallet.notas, pistas = after }
end

--[[
	(18/11/2026) LOS CUBOS. UseCube: gastar uno en un nivel de una Pista
	cerrada (un intento). BuyCube: comprar uno con notas.
]]
remote("UseCube", "RemoteFunction").OnServerInvoke = function(player, levelId)
	if typeof(levelId) ~= "string" then
		return { ok = false, why = "no existe" }
	end
	local pista = Pistas.pistaOfLevel(levelId)
	if not pista then
		return { ok = false, why = "Ese nivel no es de una Pista" }
	end
	local _, pdata = walletOf(player)
	if Pistas.open(pdata, pista.id) or Skins.isTester(player.UserId) then
		return { ok = true, how = "abierta", cubes = cubesOf(player).cubes }
	end
	local after, how = Economy.useCube(cubesOf(player), levelId, os.time())
	if not after then
		return { ok = false, why = how == "sin" and "No te quedan cubos" or "No se pudo", cubes = cubesOf(player).cubes }
	end
	setCubes(player, after)
	if how == "nuevo" then
		logEconomy(player, false, "Cubos", 1, after.cubes, ECO.shop, "intento-" .. levelId)
		bump(player, "cubes")
	end
	queueSave(player)
	return { ok = true, how = how, cubes = after.cubes }
end

remote("BuyCube", "RemoteFunction").OnServerInvoke = function(player)
	local wallet = walletOf(player)
	local after, leftOrWhy = Economy.buyCube(cubesOf(player), wallet.notas)
	if not after then
		return { ok = false, why = leftOrWhy == "tope" and string.format("Ya tienes el máximo (%d)", Economy.CUBE_CAP) or "Te faltan notas", cubes = cubesOf(player).cubes }
	end
	local price = wallet.notas - leftOrWhy
	wallet.notas = leftOrWhy
	setCubes(player, after)
	logEconomy(player, false, "Notas", price, wallet.notas, ECO.shop, "cubo")
	queueSave(player)
	syncWallet(player)
	return { ok = true, cubes = after.cubes, notas = wallet.notas }
end

-- Comprar corazones con notas (1 o 5).
buyHearts.OnServerInvoke = function(player, count)
	if typeof(count) ~= "number" then
		return { ok = false }
	end
	local hearts = heartsOf(player)
	local wallet = walletOf(player)
	local after, leftOrWhy, price = Economy.buyHearts(hearts, wallet.notas, count)
	if not after then
		return { ok = false, why = leftOrWhy }
	end
	wallet.notas = leftOrWhy
	setHearts(player, after)
	logEconomy(player, false, "Notas", price, wallet.notas, ECO.shop, "corazones-" .. count)
	logEconomy(player, true, "Corazones", count, after.hearts, ECO.shop, "corazones-" .. count)
	queueSave(player)
	syncWallet(player)
	return { ok = true, hearts = after.hearts, notas = wallet.notas }
end

-- Pedir la guía al empezar un nivel con ella puesta.
useGuide.OnServerInvoke = function(player, levelId)
	if typeof(levelId) ~= "string" then
		return { ok = false }
	end
	local wallet, data = walletOf(player)
	local passes = guidePasses[player.UserId] or {}
	guidePasses[player.UserId] = passes
	local now = os.time()
	local record = Economy.guideRecord(data._guide)
	local after, how, price = Economy.useGuide(record, levelId, wallet.notas, now, passes[levelId])
	if not after then
		return { ok = false, need = price, notas = wallet.notas }
	end
	data._guide = after
	if how == "paid" then
		wallet.notas -= price
		passes[levelId] = now + Economy.GUIDE_PASS_SECONDS
		logEconomy(player, false, "Notas", price, wallet.notas, ECO.contextual, "guia-pase")
		syncWallet(player)
	end
	queueSave(player)
	local left = how == "free" and (Economy.GUIDE_FREE_TRIES - (after.tries[levelId] or 0)) or nil
	return { ok = true, how = how, price = price, freeLeft = left, passUntil = passes[levelId] }
end

-- Tener la guía siempre en un nivel.
buyGuide.OnServerInvoke = function(player, levelId)
	if typeof(levelId) ~= "string" then
		return { ok = false }
	end
	local wallet, data = walletOf(player)
	local after, leftOrWhy = Economy.buyGuide(Economy.guideRecord(data._guide), levelId, wallet.notas)
	if not after then
		return { ok = false, why = leftOrWhy }
	end
	data._guide = after
	wallet.notas = leftOrWhy
	logEconomy(player, false, "Notas", Economy.GUIDE_LEVEL_PRICE, wallet.notas, ECO.shop, "guia-nivel")
	queueSave(player)
	syncWallet(player)
	return { ok = true, notas = wallet.notas }
end

Players.PlayerRemoving:Connect(function(player)
	continueTokens[player.UserId] = nil
	guidePasses[player.UserId] = nil
end)

--[[
	EL PRÓLOGO (13/11/2026, Story): al acabarlo (o saltarlo) se marca en
	_story y, la primera vez, el premio para el viaje (100 notas y un
	corazón). Y el EMBUDO del tutorial: cada paso que ve el jugador va a
	Roblox (LogOnboardingFunnelStepEvent), para saber dónde se pierde gente.
]]
storyDone.OnServerInvoke = function(player)
	ensureLoaded(player)
	local data = cache[player.UserId]
	local after, reward = Story.finish(data._story)
	data._story = after
	if reward then
		local wallet = walletOf(player)
		wallet.notas += reward.notas
		logEconomy(player, true, "Notas", reward.notas, wallet.notas, ECO.onboarding, "prologo")
		local hearts = heartsOf(player)
		local more, added = Economy.addHearts(hearts, reward.hearts)
		setHearts(player, more)
		logEconomy(player, true, "Corazones", added, more.hearts, ECO.onboarding, "prologo")
		syncWallet(player)
	end
	queueSave(player)
	historiaCambio:FireClient(player)
	return { ok = true, reward = reward }
end

-- (13/11/2026) El Campamento herido: el cliente avisa de que ya vio curarse
-- hasta `stage`; Story.seeCamp no deja pasar de lo recuperado de verdad.
remote("CampSeen", "RemoteEvent").OnServerEvent:Connect(function(player, stage)
	ensureLoaded(player)
	local data = cache[player.UserId]
	if not data then
		return
	end
	local before = Story.record(data._story).camp
	data._story = Story.seeCamp(data._story, stage, data)
	if data._story.camp ~= before then
		queueSave(player)
	end
end)

local funnelSeen = {}
storyStep.OnServerEvent:Connect(function(player, step, name)
	if typeof(step) ~= "number" or typeof(name) ~= "string" or step < 1 or step > 40 then
		return
	end
	step = math.floor(step)
	local seen = funnelSeen[player.UserId] or {}
	funnelSeen[player.UserId] = seen
	if seen[step] then
		return
	end
	seen[step] = true
	pcall(function()
		AnalyticsService:LogOnboardingFunnelStepEvent(player, step, string.sub(name, 1, 40))
	end)
end)
Players.PlayerRemoving:Connect(function(player)
	funnelSeen[player.UserId] = nil
end)

--[[
	La cima de la Torre del Ritmo. El cliente avisa al llegar, pero el
	servidor mira donde esta de verdad el personaje: tiene que estar sobre
	la meta (cerca en horizontal y a su altura). El premio y la espera los
	decide Minigames.parkour.
]]
--[[
	(18/11/2026) LA TORRE QUE SIGUE SUBIENDO (TorreArriba): cada PUESTO
	(1 = el disco de siempre, 10 = la cumbre) da notas según la altura: mucho
	la primera vez en tu vida, algo la primera de cada día. El servidor mira
	que estés en ese puesto, que vengas del anterior de esta subida y que no
	haya sido demasiado deprisa.
]]
local TorreA = require(Modules:WaitForChild("TorreArriba"))
local subidas = {}
Players.PlayerRemoving:Connect(function(player)
	subidas[player.UserId] = nil
end)
claimParkour.OnServerInvoke = function(player, n)
	n = math.floor(tonumber(n) or 1)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local donde = Lobby.parkourPuestoPos(n)
	if not root or not donde then
		return { ok = false }
	end
	local offset = root.Position - donde
	local radio = n == #TorreA.TRAMOS + 1 and 12 or 7
	if Vector2.new(offset.X, offset.Z).Magnitude > radio or offset.Y < -4 or offset.Y > 10 then
		return { ok = false }
	end
	local vale, subida = TorreA.valePuesto(subidas[player.UserId], n, os.clock())
	subidas[player.UserId] = subida
	if not vale then
		return { ok = false, n = n }
	end
	ensureLoaded(player)
	local data = cache[player.UserId]
	local after, notas, info = TorreA.llegar(data._parkour, n, Daily.day(), os.time())
	data._parkour = after
	local reward = 0
	if notas > 0 then
		local wallet = walletOf(player)
		reward = boosted(player, notas)
		wallet.notas += reward
		logEconomy(player, true, "Notas", reward, wallet.notas, ECO.gameplay, "torre-" .. n)
		syncWallet(player)
	end
	queueSave(player)
	-- Subir a la cumbre 10 veces da un título: que se vea al momento.
	syncPremium(player)
	return { ok = true, n = n, reward = reward, primera = info.vida, hoy = info.hoy, best = after.best, count = after.count,
		first = info.vida and n == #TorreA.TRAMOS + 1 }
end

-- Lo premium de un jugador, para su tienda: pases, potenciadores (segundos
-- que quedan), titulos suyos y el puesto.
getPremium.OnServerInvoke = function(player)
	local rec, data = premiumOf(player)
	local now = os.time()
	local titles = Titles.record(data._titles)
	local ctx = titleCtx(player, data)
	local owned = {}
	for _, t in ipairs(Titles.LIST) do
		if Titles.owns(titles, t, ctx) then
			owned[t.id] = true
		end
	end
	return {
		passes = rec.passes,
		boosts = { notas2 = Premium.remaining(rec, "notas2", now), luck = Premium.remaining(rec, "luck", now) },
		multiplier = Premium.notasMultiplier(rec, now),
		titles = owned,
		equipped = player:GetAttribute("Title"),
	}
end

-- Comprar un titulo con notas (y ponerselo).
buyTitle.OnServerInvoke = function(player, id)
	if typeof(id) ~= "string" then
		return { ok = false, error = "no existe" }
	end
	local wallet, data = walletOf(player)
	local after, left = Titles.buy(Titles.record(data._titles), wallet.notas, id)
	if not after then
		return { ok = false, error = left }
	end
	after.equipped = id
	data._titles = after
	wallet.notas = left
	queueSave(player)
	syncWallet(player)
	syncPremium(player)
	return { ok = true }
end

--[[
	LA PESCA (ver Minigames). Lanzar: el servidor mira que estes en la
	punta del muelle y decide cuando pica (y un numero de lance para que no
	se pueda recoger uno viejo). Recoger: si llega a tiempo y el jugador
	acerto, el servidor tira los dados con la suerte que tenga y da lo que
	salga. El Pececito y el titulo, si ya los tienes, salen como un cofre.
]]
local casts = {}
local fishRng = Random.new()

local function nearFishSpot(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then
		return false
	end
	local offset = root.Position - Lobby.fishSpot()
	return Vector2.new(offset.X, offset.Z).Magnitude < 7 and offset.Y > -3 and offset.Y < 9
end

--[[
	(18/11/2026) LA PESCA NUEVA (Pesca): lanzar con fuerza (FishCast), clavar
	cuando pica de verdad (FishHook: aquí se decide QUÉ pica y su talla, con
	la suerte del potenciador y la del lanzamiento) y la pelea en el cliente;
	recoger (FishReel) solo vale si la pelea duró algo creíble.
]]
local PescaR = require(Modules:WaitForChild("Pesca"))
local fishRachas = {} -- capturas seguidas en esta sesión (se pierde si se escapa uno)
Players.PlayerRemoving:Connect(function(player)
	fishRachas[player.UserId] = nil
end)
fishCast.OnServerInvoke = function(player, fuerza)
	if not nearFishSpot(player) then
		return { ok = false }
	end
	local last = casts[player.UserId]
	if last and os.clock() - last.at < 1.5 then
		return { ok = false }
	end
	local bite = fishRng:NextNumber(PescaR.MORDIDA[1], PescaR.MORDIDA[2])
	local token = fishRng:NextInteger(1, 1e9)
	fuerza = math.clamp(tonumber(fuerza) or 0.5, 0, 1)
	casts[player.UserId] = { at = os.clock(), bite = bite, token = token, fuerza = fuerza }
	return { ok = true, bite = bite, token = token }
end

remote("FishHook", "RemoteFunction").OnServerInvoke = function(player, token)
	local cast = casts[player.UserId]
	if not cast or cast.token ~= token or cast.fish or not PescaR.clavarATiempo(cast.at, cast.bite, os.clock()) then
		return { ok = false }
	end
	local rec = premiumOf(player)
	-- de noche (cielo de la cúpula) pican más los nocturnos
	local estadoCielo = Modules:FindFirstChild("DomoCielosEstado")
	local deNoche = estadoCielo ~= nil and PescaR.CIELOS_NOCHE[estadoCielo:GetAttribute("Cielo") or ""] == true
	local fish = PescaR.elegir(fishRng:NextNumber(), Premium.luck(rec, os.time()) * PescaR.suerteLanzar(cast.fuerza), deNoche)
	cast.fish = fish
	cast.talla = PescaR.talla(fish.id, fishRng:NextNumber())
	cast.hooked = os.clock()
	local esp = PescaR.especie(fish.id)
	-- la dificultad (y cuánto pesa, por el tirón) sí se dice; QUÉ es, al sacarlo
	return { ok = true, dif = esp.dif, semilla = fishRng:NextInteger(1, 1e6) }
end

remote("FishBook", "RemoteFunction").OnServerInvoke = function(player)
	ensureLoaded(player)
	local data = cache[player.UserId]
	local fishing = PescaR.registro(data and data._fishing)
	local estadoCielo = Modules:FindFirstChild("DomoCielosEstado")
	return {
		count = fishing.count, caught = fishing.caught, best = fishing.best,
		delDia = PescaR.pezDelDia(Daily.day()),
		racha = fishRachas[player.UserId] or 0,
		noche = estadoCielo ~= nil and PescaR.CIELOS_NOCHE[estadoCielo:GetAttribute("Cielo") or ""] == true,
	}
end

fishReel.OnServerInvoke = function(player, token, success)
	local cast = casts[player.UserId]
	if not cast or cast.token ~= token then
		return { ok = false }
	end
	-- El lance se gasta (pero se recuerda la hora, para el freno de lanzar).
	casts[player.UserId] = { at = os.clock(), token = -1, bite = 0 }
	if success ~= true or not cast.fish or not PescaR.peleaCreible(cast.hooked, os.clock()) then
		fishRachas[player.UserId] = 0
		return { ok = false, escaped = true }
	end
	local racha = (fishRachas[player.UserId] or 0) + 1
	fishRachas[player.UserId] = racha
	local _, data = premiumOf(player)
	local fish = cast.fish
	local fishing = PescaR.registro(data._fishing)
	local record = PescaR.apuntar(fishing, fish.id, cast.talla)
	data._fishing = fishing
	local wallet = walletOf(player)
	local out = { ok = true, id = fish.id, name = fish.name, icon = fish.icon, rarity = fish.rarity, count = fishing.count,
		talla = cast.talla, record = record, nuevo = fishing.caught[fish.id] == 1 }
	local notas = PescaR.notas(fish.notas, fish.id, cast.talla)
	-- el pez del día paga el doble; la racha suma hasta +50 %
	if fish.id == PescaR.pezDelDia(Daily.day()) then
		notas *= 2
		out.delDia = true
	end
	notas = math.floor(notas * PescaR.multRacha(racha - 1) + 0.5)
	out.racha = racha
	if fish.skin then
		if wallet.skins[fish.skin] then
			notas, out.duplicate = 60, true
		else
			wallet.skins[fish.skin] = true
			out.skin = fish.skin
		end
	elseif fish.title then
		local titles = Titles.record(data._titles)
		if titles.owned[fish.title] then
			notas, out.duplicate = 60, true
		else
			titles.owned[fish.title] = true
			data._titles = titles
			out.title = fish.title
		end
	end
	notas = boosted(player, notas)
	-- (13/11/2026) la pesca, con tope diario como los demás (Economy)
	local fishPay
	data._fishPay, fishPay = Economy.fishPay(data._fishPay, notas, Daily.day())
	if fishPay < notas then
		out.capped = true
	end
	notas = fishPay
	wallet.notas += notas
	out.notas = notas
	logEconomy(player, true, "Notas", notas, wallet.notas, ECO.gameplay, "pesca")
	bump(player, "fish")
	queueSave(player)
	syncWallet(player)
	syncPremium(player)
	return out
end

Players.PlayerRemoving:Connect(function(player)
	casts[player.UserId] = nil
end)

--[[
	EL DIPLOMA DE LA ACADEMIA: terminar la clase del Profe Noob da 100
	notas y el titulo "Arquitecto 🎓", una sola vez en la vida (_tutor).
]]
--[[
	LOS MINIJUEGOS DEL PARQUE: el servidor mira que estes de verdad en el
	juego (cerca de su centro) y aplica las esperas y el tope del dia
	(Minigames.claimGame). (19/11/2026) Ahora no hay ninguno (se quitaron
	Eco del ritmo, Baldosas locas y Lluvia de notas; el laberinto ya no
	estaba): queda listo para los nuevos (Lobby.MINIGAMES + Minigames.GAMES).
]]
claimMinigame.OnServerInvoke = function(player, id, score)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if typeof(id) ~= "string" or not Minigames.GAMES[id] or not Lobby.MINIGAMES[id] then
		return { ok = false }
	end
	if not root then
		return { ok = false }
	end
	local flat = (root.Position - Lobby.minigameAt(id)) * Vector3.new(1, 0, 1)
	-- (29/11/2026) los minijuegos están en la Caverna: también la altura
	if math.abs(root.Position.Y - Lobby.minigameAt(id).Y) > 40 then
		return { ok = false }
	end
	-- (28/11/2026) en el Duelo se juega desde los palcos de las esquinas de una
	-- pista de 85 x 85 (a ~56 del centro): allí se deja cobrar hasta 64
	if flat.Magnitude > (id == "duelo" and 64 or 45) then
		return { ok = false }
	end
	-- (19/11/2026) la Comba: nunca más de lo que el servidor vio saltar
	if id == "comba" then
		local ok, CS = pcall(function()
			return require(script.Parent:WaitForChild("Minijuegos"):WaitForChild("CombaServidor"))
		end)
		score = math.min(tonumber(score) or 0, ok and CS.scoreMaximo(player) or 0)
	end
	-- (28/11/2026) el Duelo de Líneas: nunca más de lo que el servidor simuló
	-- en la última partida terminada (y cada partida se cobra una sola vez)
	local duelo = nil
	if id == "duelo" then
		local ok, DS = pcall(function()
			return require(script.Parent:WaitForChild("Minijuegos"):WaitForChild("DueloServidor"))
		end)
		duelo = ok and DS or nil
		score = math.min(tonumber(score) or 0, duelo and duelo.scoreMaximo(player) or 0)
	end
	-- (28/11/2026) la Campanería: lo que ganó el coro en la última canción
	-- según el servidor (CampanasServidor.scoreMaximo: una vez por partida)
	if id == "campanas" then
		local ok, CS = pcall(function()
			return require(script.Parent:WaitForChild("Minijuegos"):WaitForChild("CampanasServidor"))
		end)
		score = math.min(tonumber(score) or 0, ok and CS.scoreMaximo(player) or 0)
	end
	-- (28/11/2026) la Orquesta del Granero: lo que ganó en la última pieza
	-- según el servidor (OrquestaServidor.scoreMaximo: una vez por pieza)
	if id == "orquesta" then
		local ok, OS = pcall(function()
			return require(script.Parent:WaitForChild("Minijuegos"):WaitForChild("OrquestaServidor"))
		end)
		score = math.min(tonumber(score) or 0, ok and OS.scoreMaximo(player) or 0)
	end
	local _, data = walletOf(player)
	local after, notasOrWhy, wait = Minigames.claimGame(data._games, id, score, os.time(), Daily.day())
	if not after then
		return { ok = false, why = notasOrWhy, wait = wait }
	end
	data._games = after
	if duelo then
		duelo.consumir(player)
	end
	local notas = notasOrWhy
	if notas > 0 then
		local wallet = walletOf(player)
		notas = boosted(player, notas)
		wallet.notas += notas
		syncWallet(player)
	end
	bump(player, "minigames")
	queueSave(player)
	return { ok = true, reward = notas }
end

-- Lo que cobran otros servicios del servidor (el club de juegos de mesa):
-- las mismas cuentas que los minijuegos, sin mirar donde esta el jugador.
do
	local award = Instance.new("BindableFunction")
	award.Name = "AwardMinigame"
	award.OnInvoke = function(player, id, score)
		if not Minigames.GAMES[id] or Lobby.MINIGAMES[id] then
			return { ok = false }
		end
		local _, data = walletOf(player)
		local after, notasOrWhy, wait = Minigames.claimGame(data._games, id, score, os.time(), Daily.day())
		if not after then
			return { ok = false, why = notasOrWhy, wait = wait }
		end
		data._games = after
		local notas = notasOrWhy
		if notas > 0 then
			local wallet = walletOf(player)
			notas = boosted(player, notas)
			wallet.notas += notas
			syncWallet(player)
		end
		bump(player, "minigames")
		queueSave(player)
		return { ok = true, reward = notas }
	end
	award.Parent = game:GetService("ServerStorage")
end

--[[
	LOS ANIMALES (08/10/2026; ver AnimalEvents): acariciar (cuenta las
	especies distintas para "Amigo de los animales") y los eventos (start
	apunta la hora si estas en su zona; finish paga si es creible).
]]
local animalStarts = {}
local lastAnimalPet = {}
-- (13/11/2026: declarada ANTES de usarla; si no, al salir un jugador
-- daba "attempt to index nil" en esta funcion.)
local lastAnimalTask = {}
Players.PlayerRemoving:Connect(function(player)
	animalStarts[player.UserId] = nil
	lastAnimalPet[player.UserId] = nil
	lastAnimalTask[player.UserId] = nil
end)
animalEvent.OnServerInvoke = function(player, action, arg, kind)
	if action == "task" then
		local now = os.clock()
		if now - (lastAnimalTask[player.UserId] or 0) < AnimalEvents.TASK_GAP - 0.5 then
			return { ok = false }
		end
		lastAnimalTask[player.UserId] = now
		local stats, data = statsOf(player)
		local rec, notas = AnimalEvents.task(data._animalTasks, arg, kind, Daily.day())
		if not rec then
			return { ok = false }
		end
		data._animalTasks = rec
		stats.animalTasks = rec.total
		stats.rides = AnimalEvents.rideCount(rec)
		if notas > 0 then
			local wallet = walletOf(player)
			notas = boosted(player, notas)
			wallet.notas += notas
			syncWallet(player)
		end
		queueSave(player)
		checkAchievements(player)
		return { ok = true, reward = notas }
	end
	if action == "pet" then
		if typeof(arg) ~= "string" or not AnimalEvents.NAMES[arg] then
			return { ok = false }
		end
		local now = os.clock()
		if now - (lastAnimalPet[player.UserId] or 0) < 0.8 then
			return { ok = false }
		end
		lastAnimalPet[player.UserId] = now
		local stats, data = statsOf(player)
		data._pets = typeof(data._pets) == "table" and data._pets or {}
		if not data._pets[arg] then
			data._pets[arg] = true
			local n = 0
			for _ in pairs(data._pets) do
				n += 1
			end
			stats.animalFriends = n
			queueSave(player)
			checkAchievements(player)
		end
		return { ok = true }
	end
	local def = typeof(arg) == "string" and AnimalEvents.BY_ID[arg]
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not def or not root then
		return { ok = false }
	end
	local zone = Lobby.biomeAt(root.Position)
	if not zone or zone.id ~= def.biome then
		return { ok = false, why = "zona" }
	end
	if action == "start" then
		animalStarts[player.UserId] = { id = arg, t = os.clock() }
		return { ok = true }
	elseif action == "finish" then
		local started = animalStarts[player.UserId]
		animalStarts[player.UserId] = nil
		if not started or started.id ~= arg then
			return { ok = false, why = "no empezado" }
		end
		local stats, data = statsOf(player)
		local rec, notas, wait = AnimalEvents.finish(data._animalEvents, arg, started.t, os.clock(), os.time())
		if not rec then
			return { ok = false, why = notas }
		end
		data._animalEvents = rec
		stats.animalEvents = AnimalEvents.doneCount(rec)
		if arg == "pollito" then
			stats.pollito = (stats.pollito or 0) + 1
		end
		if notas > 0 then
			local wallet = walletOf(player)
			notas = boosted(player, notas)
			wallet.notas += notas
			syncWallet(player)
		end
		queueSave(player)
		checkAchievements(player)
		return { ok = true, reward = notas, wait = wait }
	end
	return { ok = false }
end

claimTutor.OnServerInvoke = function(player)
	local wallet, data = walletOf(player)
	if data._tutor == true then
		return { ok = false, already = true }
	end
	data._tutor = true
	wallet.notas += Minigames.TUTOR_REWARD
	queueSave(player)
	syncWallet(player)
	syncPremium(player)
	return { ok = true, reward = Minigames.TUTOR_REWARD }
end

-- Ponerse un titulo suyo (o quitarselo, con "").
equipTitle.OnServerEvent:Connect(function(player, id)
	local _, data = walletOf(player)
	local rec = Titles.record(data._titles)
	if id == nil or id == "" then
		rec.equipped = nil
	else
		local title = typeof(id) == "string" and Titles.byId(id)
		if not title or not Titles.owns(rec, title, titleCtx(player, data)) then
			return
		end
		rec.equipped = id
	end
	data._titles = rec
	queueSave(player)
	syncPremium(player)
end)

-- Lo de hoy, para la plaza: el desafio y como esta el cofre.
getDaily.OnServerInvoke = function(player)
	local record = dailyOf(player)
	local today = Daily.day()
	local challenge = challengeToday()
	local nextStreak = (record.last == today - 1) and record.streak + 1 or 1
	local out = {
		chestReady = record.last ~= today,
		streak = record.last >= today - 1 and record.streak or 0,
		chestReward = Daily.chestReward(record.last == today and record.streak + 1 or nextStreak),
	}
	if challenge then
		local ok, level = pcall(Chart.getLevel, challenge.levelId)
		out.levelId = challenge.levelId
		out.levelName = ok and level.name or challenge.levelId
		out.rule = challenge.rule.text
		out.reward = challenge.reward
		out.done = record.challenge == today
		out.myBest = record.bestDay == today and record.best or nil
		-- Los 5 mejores de hoy (se relee como mucho cada 30 s).
		if boardCache.day ~= today or os.clock() - boardCache.at > 30 then
			local okTop, page = pcall(function()
				return dailyBoard(today):GetSortedAsync(false, 5):GetCurrentPage()
			end)
			local top = {}
			if okTop then
				for _, row in ipairs(page) do
					local userId = tonumber(row.key)
					if userId then
						if namesCache[userId] == nil then
							local okName, name = pcall(function()
								return Players:GetNameFromUserIdAsync(userId)
							end)
							namesCache[userId] = okName and name or "?"
						end
						table.insert(top, { name = namesCache[userId], score = row.value })
					end
				end
			end
			boardCache.day, boardCache.at, boardCache.top = today, os.clock(), top
		end
		out.top = {}
		for i, row in ipairs(boardCache.top) do
			out.top[i] = { name = row.name, score = row.score, me = row.name == player.Name }
		end
	end
	return out
end

--[[
	(21/11/2026) La cartera de pruebas del DUEÑO (Config.editors): sumar,
	quitar o poner a cero notas, corazones y cubos desde su panel. Solo él;
	a cualquier otro se le dice que no. Corazones y cubos, con su tope.
	  OwnerWallet:InvokeServer("notas" | "corazones" | "cubos", n | "cero")
]]
local EditorAccess = require(Modules:WaitForChild("EditorAccess"))
remote("OwnerWallet", "RemoteFunction").OnServerInvoke = function(player, kind, n)
	if not EditorAccess.isOwner(player.UserId) then
		return { ok = false, why = "dueño" }
	end
	local cero = n == "cero"
	if not cero and (typeof(n) ~= "number" or n ~= n or math.abs(n) > 1e7) then
		return { ok = false, why = "cantidad" }
	end
	local function poner(antes, tope)
		return math.clamp(cero and 0 or math.floor(antes + n), 0, tope)
	end
	if kind == "notas" then
		local wallet = walletOf(player)
		wallet.notas = poner(wallet.notas, 1e9)
	elseif kind == "corazones" then
		local r = table.clone((heartsOf(player)))
		r.hearts = poner(r.hearts, Economy.HEART_CAP)
		setHearts(player, r)
	elseif kind == "cubos" then
		local r = table.clone((cubesOf(player)))
		r.cubes = poner(r.cubes, Economy.CUBE_CAP)
		setCubes(player, r)
	else
		return { ok = false, why = "tipo" }
	end
	syncWallet(player)
	queueSave(player)
	return {
		ok = true,
		notas = player:GetAttribute("Notas"),
		corazones = player:GetAttribute("Hearts"),
		cubos = player:GetAttribute("Cubos"),
	}
end

getProgress.OnServerInvoke = function(player)
	ensureLoaded(player)
	return cache[player.UserId]
end

getHistoria.OnServerInvoke = function(player)
	ensureLoaded(player)
	return historiaDe(cache[player.UserId])
end

getGhost.OnServerInvoke = function(_player, levelId)
	if typeof(levelId) ~= "string" then
		return nil
	end

	if ghostCache[levelId] == nil then
		local ok, data = pcall(function()
			return ghostStore:GetAsync(levelId)
		end)
		ghostCache[levelId] = (ok and data) or false
	end

	-- Uno de antes (giros contra una ruta) no se puede repetir: no hay.
	local run = ghostCache[levelId]
	if not run or run.model ~= GHOST_MODEL then
		return nil
	end

	return { name = run.name, userId = run.userId, accuracy = run.accuracy, taps = run.turns }
end
