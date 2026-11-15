--[[
	OfertasServer  (Script)  ->  ServerScriptService/OfertasServer          · OFERTAS v2 (adaptado de v1)
	Cambios v2: estado con las 4 piezas de la pantalla (heroe, arco, vitrina, repisa) + REGALO DIARIO gratis
	(remote ReclamarRegalo, entrega atómica en UpdateAsync) + 'cuenta' para el sello del botón.
	Esqueleto listo para conectar con tu sistema de datos. Hace:
	  · Remotes (Estado, PedirCompra, ComprarConNotas, ReclamarRegalo, Evento, Actualizar) en ReplicatedStorage/Ofertas/Remotes
	  · Elige héroe/arco/vitrina/repisa por jugador con C.Reglas (personalización como datos) + rotación global honesta
	  · El SERVIDOR muestra el diálogo de compra (valida elegibilidad, stock y límites antes)
	  · ProcessReceipt idempotente: PurchaseId guardado JUNTO con la entrega en un solo UpdateAsync del perfil
	  · Stock global real (DataStore) + aviso a clientes
	  · AnalyticsService: embudo "Ofertas" (Visto/Abierto/ClicComprar/Prompt/Comprado) y eventos de economía (IAP / Shop)
	  · A/B determinista por UserId (campo personalizado en Analytics)

	Docs: MarketplaceService.ProcessReceipt (create.roblox.com/docs/reference/engine/classes/MarketplaceService)
	      Player data & purchasing (create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing)
	      Funnel / economy events (create.roblox.com/docs/production/analytics/...)

	INTEGRACIÓN: reemplaza las funciones de 'Juego' por las de tu juego (notas, artículos, boosts). Si ya usas
	ProfileStore / session locking, mueve aplicarEntrega() dentro de tu perfil y conserva la lógica de PurchaseId.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local DataStoreService = game:GetService("DataStoreService")
local AnalyticsService = game:GetService("AnalyticsService")
local HttpService = game:GetService("HttpService")

local carpeta = ReplicatedStorage:WaitForChild("Ofertas")
local C = require(carpeta:WaitForChild("OfertasConfig"))

local remotes = carpeta:FindFirstChild("Remotes") or Instance.new("Folder")
remotes.Name = "Remotes"
remotes.Parent = carpeta
local function remoto(clase: string, nombre: string): any
	local r = remotes:FindFirstChild(nombre) or Instance.new(clase)
	r.Name = nombre
	r.Parent = remotes
	return r
end
local R_Estado: RemoteFunction = remoto("RemoteFunction", "Estado")
local R_PedirCompra: RemoteFunction = remoto("RemoteFunction", "PedirCompra")
local R_ComprarNotas: RemoteFunction = remoto("RemoteFunction", "ComprarConNotas")
local R_Regalo: RemoteFunction = remoto("RemoteFunction", "ReclamarRegalo")
local R_Evento: RemoteEvent = remoto("RemoteEvent", "Evento")
local R_Actualizar: RemoteEvent = remoto("RemoteEvent", "Actualizar")

local DS_Perfiles = DataStoreService:GetDataStore("Ofertas_Perfiles_v1")
local DS_Stock = DataStoreService:GetDataStore("Ofertas_Stock_v1")

local OFERTA, POR_PRODUCTO, ITEM = {}, {}, {}
for _, o in C.Ofertas do
	OFERTA[o.id] = o
	if o.productId and o.productId ~= 0 then POR_PRODUCTO[o.productId] = o end
end
for _, it in C.ConNotas.pool do ITEM[it.id] = it end

------------------------------------------------------------------ Juego (REEMPLAZAR por tu sistema)
local Juego = {}
function Juego.darNotas(datos, n: number) datos.notas = (datos.notas or 0) + n end
function Juego.darArticulo(datos, id: string) datos.tiene[id] = true end
function Juego.activarBoost(datos, tipo: string, minutos: number)
	datos.boosts[tipo] = math.max(datos.boosts[tipo] or 0, os.time()) + minutos * 60
end

------------------------------------------------------------------ perfiles
local perfiles: { [Player]: any } = {}
local sesionesEmbudo: { [Player]: { id: string, pasos: { [string]: boolean } } } = {}
local contextualesMostrados: { [Player]: number } = {}
local entradaSesion: { [Player]: number } = {}

local function perfilVacio()
	return {
		notas = 0, tiene = {}, boosts = {}, recibos = {}, compras = {}, -- compras[ofertaId] = n
		comproRobux = false, sesiones = 0, minutosTotales = 0, fallosSeguidos = 0,
		deseado = nil, ultimaRanuraVista = -1, vistaPrimera = {}, ultimoRegalo = 0, -- vistaPrimera[ofertaId] = os.time() (ventanas por jugador)
	}
end
local function clave(userId: number) return "j_" .. userId end

local function actualizarPerfil(userId: number, fn: (any) -> any?): (boolean, any)
	local ok, res = pcall(function()
		return DS_Perfiles:UpdateAsync(clave(userId), function(viejo)
			local d = viejo or perfilVacio()
			for k2, v in perfilVacio() do if d[k2] == nil then d[k2] = v end end
			return fn(d)
		end)
	end)
	return ok, res
end

------------------------------------------------------------------ A/B
local function variante(userId: number)
	local total = 0
	for _, v in C.AB.variantes do total += v.peso end
	local h = ((userId % 1000003) * 7919 + 13) % total -- determinista y sin desbordar
	local acc = 0
	for _, v in C.AB.variantes do
		acc += v.peso
		if h < acc then return v end
	end
	return C.AB.variantes[1]
end

------------------------------------------------------------------ analytics
local function campos(player: Player, extra: { [string]: string }?)
	local t = {
		[Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = "Variante - " .. variante(player.UserId).id,
	}
	if extra then
		if extra.oferta then t[Enum.AnalyticsCustomFieldKeys.CustomField02.Name] = "Oferta - " .. extra.oferta end
		if extra.regla then t[Enum.AnalyticsCustomFieldKeys.CustomField03.Name] = "Regla - " .. extra.regla end
	end
	return t
end
local PASOS = { Visto = 1, Abierto = 2, ClicComprar = 3, Prompt = 4, Comprado = 5 }
local function pasoEmbudo(player: Player, paso: string, extra: { [string]: string }?)
	local s = sesionesEmbudo[player]
	if not s or not PASOS[paso] then return end
	if s.pasos[paso] then return end -- 1 vez por sesión de embudo
	s.pasos[paso] = true
	pcall(function()
		AnalyticsService:LogFunnelStepEvent(player, "Ofertas", s.id, PASOS[paso], paso, campos(player, extra))
	end)
end
local function nuevaSesionEmbudo(player: Player)
	sesionesEmbudo[player] = { id = HttpService:GenerateGUID(false), pasos = {} }
end

------------------------------------------------------------------ rotación y stock
local function ranura(t: number): number return math.floor((t - C.Rotacion.epocaUtc) / C.Rotacion.periodoSeg) end
local function finRanura(t: number): number return C.Rotacion.epocaUtc + (ranura(t) + 1) * C.Rotacion.periodoSeg end

local stockCache: { [string]: { vendidos: number, leido: number } } = {}
local function vendidos(id: string): number
	local c = stockCache[id]
	if c and os.clock() - c.leido < 30 then return c.vendidos end
	local ok, v = pcall(function() return DS_Stock:GetAsync(id) end)
	local n = (ok and tonumber(v)) or (c and c.vendidos) or 0
	stockCache[id] = { vendidos = n, leido = os.clock() }
	return n
end
local function restante(o): number?
	if not o.stockGlobal then return nil end
	return math.max(0, o.stockGlobal - vendidos(o.id))
end
local function filasDeRanura(r: number): { string }
	local pool = table.clone(C.ConNotas.pool)
	local rng = Random.new(r) -- igual para todos los servidores
	for i = #pool, 2, -1 do
		local j = rng:NextInteger(1, i)
		pool[i], pool[j] = pool[j], pool[i]
	end
	local out = {}
	for i = 1, math.min(C.ConNotas.porRotacion, #pool) do out[i] = pool[i].id end
	return out
end

------------------------------------------------------------------ reglas (personalización como datos)
local function enVentana(o, t: number): boolean
	if o.inicioUtc and t < o.inicioUtc then return false end
	if o.finUtc and t >= o.finUtc then return false end
	return true
end
local function elegible(player: Player, d, o, t: number): boolean
	if not enVentana(o, t) then return false end
	if o.limitePorJugador and (d.compras[o.id] or 0) >= o.limitePorJugador then return false end
	if o.recompensa.articulo and d.tiene[o.recompensa.articulo] and not o.repetible then return false end
	if o.ventanaPorJugadorSeg and d.vistaPrimera[o.id] and t >= d.vistaPrimera[o.id] + o.ventanaPorJugadorSeg then return false end
	local r = restante(o)
	if r and r <= 0 then return false end
	return true
end
local function cumple(player: Player, d, cuando, t: number, o): boolean
	if cuando.nuncaComproRobux and d.comproRobux then return false end
	if cuando.sesionesMin and d.sesiones < cuando.sesionesMin then return false end
	if cuando.minutosTotalesMin and d.minutosTotales < cuando.minutosTotalesMin then return false end
	if cuando.fallosSeguidosMin and d.fallosSeguidos < cuando.fallosSeguidosMin then return false end
	if cuando.notasMenorQue and d.notas >= cuando.notasMenorQue then return false end
	if cuando.faltanNotasParaDeseado then
		local it = d.deseado and ITEM[d.deseado]
		if not it or d.tiene[it.id] or d.notas >= C.precioConDescuento(it) then return false end
	end
	if cuando.noTiene and (d.tiene[cuando.noTiene] or (d.compras[cuando.noTiene] or 0) > 0) then return false end
	if cuando.enVentana and not enVentana(o, t) then return false end
	if cuando.hayStock then
		local r = restante(o)
		if r ~= nil and r <= 0 then return false end
	end
	if cuando.contextual and (contextualesMostrados[player] or 0) >= C.Frecuencia.maxContextualesPorSesion then return false end
	return true
end
local function elegirHeroe(player: Player, d, t: number)
	local reglas = table.clone(C.Reglas)
	table.sort(reglas, function(a, b) return a.prioridad > b.prioridad end)
	for _, regla in reglas do
		local o = OFERTA[regla.heroe]
		if o and elegible(player, d, o, t) and cumple(player, d, regla.cuando, t, o) then
			if regla.cuando.contextual then contextualesMostrados[player] = (contextualesMostrados[player] or 0) + 1 end
			return o, regla
		end
	end
	return nil, nil
end

------------------------------------------------------------------ estado para el cliente
local function estadoPara(player: Player)
	local d = perfiles[player]
	if not d then return nil end
	local t = os.time()
	local ocultar = d.sesiones <= 1 and (t - (entradaSesion[player] or t)) < C.Frecuencia.minutosAntesDePrimeraOferta * 60
	local heroe, regla = elegirHeroe(player, d, t)
	local sec = OFERTA[C.ARCO_POR_DEFECTO]
	if heroe and sec and heroe.id == sec.id then sec = OFERTA.notas_650 end
	local r = ranura(t)
	local finHeroe = nil
	if heroe and heroe.ventanaPorJugadorSeg then
		if not d.vistaPrimera[heroe.id] then
			d.vistaPrimera[heroe.id] = t -- se persiste en el próximo guardado (ver guardar())
		end
		finHeroe = d.vistaPrimera[heroe.id] + heroe.ventanaPorJugadorSeg
	elseif heroe and heroe.finUtc then
		finHeroe = heroe.finUtc
	end
	local heroeInfo = { etiqueta = regla and regla.etiqueta or nil, regla = regla and regla.id or nil }
	if heroe and heroe.stockGlobal then heroeInfo.stock = { restante(heroe), heroe.stockGlobal } end
	local secInfo = {}
	if sec and sec.recompensa.boost and (d.boosts[sec.recompensa.boost] or 0) > t then secInfo.tuya = true end
	local filas = filasDeRanura(r)
	local tiene = {}
	for _, id in filas do tiene[id] = d.tiene[id] == true end
	-- vitrina: edición limitada SOLO si está en ventana, con stock real, no es el héroe y el jugador puede comprarla
	local vit = OFERTA[C.VITRINA]
	local vitInfo = nil
	if vit and (heroe == nil or heroe.id ~= vit.id) and elegible(player, d, vit, t) then
		vitInfo = { stock = vit.stockGlobal and { restante(vit), vit.stockGlobal } or nil, fin = vit.finUtc }
	else
		vit = nil
	end
	-- regalo diario (gratis)
	local regalo = nil
	if C.RegaloDiario.activo then
		local prox = (d.ultimoRegalo or 0) + C.RegaloDiario.cadaSeg
		regalo = { disponible = t >= prox, proximo = prox, notas = C.RegaloDiario.notas }
	end
	local cuenta = (heroe and 1 or 0) + (sec and 1 or 0) + (vit and 1 or 0) + ((regalo and regalo.disponible) and 1 or 0)
	for _, id in filas do if not tiene[id] then cuenta += 1 end end
	return {
		heroe = heroe and heroe.id, heroeInfo = heroeInfo, arco = sec and sec.id, arcoInfo = secInfo,
		vitrina = vit and vit.id, vitrinaInfo = vitInfo, regalo = regalo,
		filas = filas, tiene = tiene, notas = d.notas,
		finRotacion = finRanura(t), finHeroe = finHeroe,
		nuevo = d.ultimaRanuraVista ~= r, cuenta = cuenta,
		variante = variante(player.UserId), ocultar = ocultar,
		mostrarDesde = (entradaSesion[player] or t) + C.Frecuencia.minutosAntesDePrimeraOferta * 60,
	}
end

------------------------------------------------------------------ guardar (campos NO monetarios; las compras se guardan en ProcessReceipt)
local function guardar(player: Player)
	local d = perfiles[player]
	if not d then return end
	actualizarPerfil(player.UserId, function(srv)
		srv.ultimaRanuraVista = d.ultimaRanuraVista
		srv.fallosSeguidos = d.fallosSeguidos
		srv.deseado = d.deseado
		srv.minutosTotales = math.max(srv.minutosTotales, d.minutosTotales)
		for id, tt in d.vistaPrimera do if not srv.vistaPrimera[id] then srv.vistaPrimera[id] = tt end end
		return srv
	end)
end

Players.PlayerAdded:Connect(function(player)
	entradaSesion[player] = os.time()
	local ok, d = actualizarPerfil(player.UserId, function(srv)
		srv.sesiones += 1
		return srv
	end)
	if not ok then
		warn("[Ofertas] no se pudo cargar el perfil de", player.Name)
		d = perfilVacio()
	end
	perfiles[player] = d
	nuevaSesionEmbudo(player)
end)
Players.PlayerRemoving:Connect(function(player)
	local d = perfiles[player]
	if d then d.minutosTotales += math.floor((os.time() - (entradaSesion[player] or os.time())) / 60) end
	guardar(player)
	perfiles[player], sesionesEmbudo[player], contextualesMostrados[player], entradaSesion[player] = nil, nil, nil, nil
end)
game:BindToClose(function()
	for _, p in Players:GetPlayers() do task.spawn(guardar, p) end
	task.wait(3)
end)

------------------------------------------------------------------ remotes
local ultimoPedido: { [Player]: number } = {}
R_Estado.OnServerInvoke = function(player) return estadoPara(player) end

R_Evento.OnServerEvent:Connect(function(player, paso, extra)
	if typeof(paso) ~= "string" then return end
	local d = perfiles[player]
	if not d then return end
	local oferta = (typeof(extra) == "table" and typeof(extra.heroe) == "string") and extra.heroe or nil
	if typeof(extra) == "table" and typeof(extra.oferta) == "string" then oferta = extra.oferta end
	if paso == "Visto" or paso == "Abierto" then
		d.ultimaRanuraVista = ranura(os.time()) -- quita el punto NUEVO
		if paso == "Abierto" then pasoEmbudo(player, "Visto", { oferta = oferta }) end
	end
	pasoEmbudo(player, paso, { oferta = oferta })
end)

R_PedirCompra.OnServerInvoke = function(player, ofertaId)
	if typeof(ofertaId) ~= "string" then return { ok = false, motivo = "invalido" } end
	if os.clock() - (ultimoPedido[player] or 0) < 2 then return { ok = false, motivo = "espera" } end
	ultimoPedido[player] = os.clock()
	local d, o = perfiles[player], OFERTA[ofertaId]
	if not d or not o then return { ok = false, motivo = "invalido" } end
	if not elegible(player, d, o, os.time()) then return { ok = false, motivo = "noDisponible" } end
	if not o.productId or o.productId == 0 then return { ok = false, motivo = "sinProductId" } end
	pasoEmbudo(player, "Prompt", { oferta = o.id })
	MarketplaceService:PromptProductPurchase(player, o.productId)
	return { ok = true }
end

local ultimoRegaloPedido: { [Player]: number } = {}
R_Regalo.OnServerInvoke = function(player)
	if not C.RegaloDiario.activo then return { ok = false, motivo = "inactivo" } end
	if os.clock() - (ultimoRegaloPedido[player] or 0) < 2 then return { ok = false, motivo = "espera" } end
	ultimoRegaloPedido[player] = os.clock()
	local d = perfiles[player]
	if not d then return { ok = false, motivo = "invalido" } end
	local t = os.time()
	local entregado = false
	local okSave, nuevo = actualizarPerfil(player.UserId, function(srv)
		if t < (srv.ultimoRegalo or 0) + C.RegaloDiario.cadaSeg then return nil end -- ya reclamado: no escribir
		Juego.darNotas(srv, C.RegaloDiario.notas)
		srv.ultimoRegalo = t -- entrega y marca en la MISMA escritura (no se puede duplicar con dos servidores)
		entregado = true
		return srv
	end)
	if not okSave or not nuevo or not entregado then return { ok = false, motivo = "noDisponible" } end
	d.notas, d.ultimoRegalo = nuevo.notas, nuevo.ultimoRegalo
	pcall(function()
		AnalyticsService:LogEconomyEvent(player, Enum.AnalyticsEconomyFlowType.Source, "Notas", C.RegaloDiario.notas, nuevo.notas,
			Enum.AnalyticsEconomyTransactionType.TimedReward.Name, "regalo_diario", campos(player))
	end)
	return { ok = true, notas = nuevo.notas, proximo = t + C.RegaloDiario.cadaSeg }
end

Players.PlayerRemoving:Connect(function(player)
	ultimoPedido[player], ultimoRegaloPedido[player] = nil, nil
end)

R_ComprarNotas.OnServerInvoke = function(player, itemId)
	local d, it = perfiles[player], ITEM[itemId]
	if not d or not it then return { ok = false, motivo = "invalido" } end
	local filas = filasDeRanura(ranura(os.time()))
	if not table.find(filas, itemId) then return { ok = false, motivo = "fueraDeRotacion" } end
	if d.tiene[itemId] then return { ok = false, motivo = "yaLoTienes" } end
	local precio = C.precioConDescuento(it)
	if d.notas < precio then
		d.deseado = itemId -- alimenta la regla le_faltan_notas
		return { ok = false, motivo = "faltanNotas", faltan = precio - d.notas }
	end
	local okSave, nuevo = actualizarPerfil(player.UserId, function(srv)
		if srv.tiene[itemId] or srv.notas < precio then return nil end -- nil = no escribir
		srv.notas -= precio
		srv.tiene[itemId] = true
		return srv
	end)
	if not okSave or not nuevo or not nuevo.tiene[itemId] then return { ok = false, motivo = "error" } end
	perfiles[player].notas, perfiles[player].tiene = nuevo.notas, nuevo.tiene
	pcall(function()
		AnalyticsService:LogEconomyEvent(player, Enum.AnalyticsEconomyFlowType.Sink, "Notas", precio, nuevo.notas,
			Enum.AnalyticsEconomyTransactionType.Shop.Name, itemId, campos(player, { oferta = itemId }))
	end)
	return { ok = true, notas = nuevo.notas, gasto = precio }
end

------------------------------------------------------------------ ProcessReceipt (idempotente)
local function aplicarEntrega(d, o)
	local rc = o.recompensa
	if rc.notas then Juego.darNotas(d, rc.notas) end
	if rc.articulo then Juego.darArticulo(d, rc.articulo) end
	if rc.boost then Juego.activarBoost(d, rc.boost, rc.minutos or 30) end
	d.compras[o.id] = (d.compras[o.id] or 0) + 1
	d.comproRobux = true
end
local function podarRecibos(d)
	-- conserva 90 días o los 500 más recientes (Roblox puede reintentar recibos antiguos: si los borras, la entrega se repetiría)
	local lista = {}
	for id, tt in d.recibos do table.insert(lista, { id, tt }) end
	if #lista <= 500 then return end
	table.sort(lista, function(a, b) return a[2] > b[2] end)
	local limite = os.time() - 90 * 86400
	for i = 501, #lista do
		if lista[i][2] < limite then d.recibos[lista[i][1]] = nil end
	end
end

MarketplaceService.ProcessReceipt = function(info)
	local o = POR_PRODUCTO[info.ProductId]
	if not o then
		warn("[Ofertas] producto desconocido", info.ProductId)
		return Enum.ProductPurchaseDecision.NotProcessedYet -- (si tienes OTROS productos, enruta aquí a su manejador)
	end
	local player = Players:GetPlayerByUserId(info.PlayerId)
	if not player then return Enum.ProductPurchaseDecision.NotProcessedYet end -- se reintentará cuando vuelva

	local yaEntregado = false
	local ok, nuevo = actualizarPerfil(info.PlayerId, function(d)
		if d.recibos[info.PurchaseId] then
			yaEntregado = true
			return nil -- no escribir: ya estaba entregado
		end
		aplicarEntrega(d, o)                  -- 1) entregar en los datos
		d.recibos[info.PurchaseId] = os.time() -- 2) registrar el PurchaseId EN LA MISMA escritura
		podarRecibos(d)
		return d                               -- 3) UpdateAsync guarda ambos de forma atómica
	end)
	if not ok then return Enum.ProductPurchaseDecision.NotProcessedYet end
	if yaEntregado then return Enum.ProductPurchaseDecision.PurchaseGranted end

	-- stock global real (después de entregar: el jugador ya pagó; el pre-chequeo en PedirCompra evita casi toda la sobreventa)
	if o.stockGlobal then
		pcall(function()
			DS_Stock:UpdateAsync(o.id, function(v) return (tonumber(v) or 0) + 1 end)
		end)
		stockCache[o.id] = nil
		local r = restante(o)
		R_Actualizar:FireAllClients({ tipo = "stock", oferta = o.id, stock = { r, o.stockGlobal } })
	end

	if perfiles[player] and nuevo then
		local d = perfiles[player]
		d.notas, d.tiene, d.boosts, d.compras, d.comproRobux = nuevo.notas, nuevo.tiene, nuevo.boosts, nuevo.compras, true
	end
	-- analytics SOLO tras éxito
	pcall(function()
		if o.recompensa.notas and nuevo then
			AnalyticsService:LogEconomyEvent(player, Enum.AnalyticsEconomyFlowType.Source, "Notas", o.recompensa.notas, nuevo.notas,
				Enum.AnalyticsEconomyTransactionType.IAP.Name, o.id, campos(player, { oferta = o.id }))
		end
	end)
	pasoEmbudo(player, "Comprado", { oferta = o.id })
	nuevaSesionEmbudo(player) -- la siguiente apertura es un embudo nuevo
	R_Actualizar:FireClient(player, { tipo = "concedida", oferta = o.id, estado = estadoPara(player) })
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

------------------------------------------------------------------ API para el resto del juego (fallos de nivel, etc.)
local ServerStorage = game:GetService("ServerStorage")
local api = ServerStorage:FindFirstChild("OfertasAPI") or Instance.new("BindableFunction")
api.Name = "OfertasAPI" -- uso: ServerStorage.OfertasAPI:Invoke("nivelFallado", player)
api.Parent = ServerStorage
api.OnInvoke = function(accion: string, player: Player, valor: any)
	local d = perfiles[player]
	if not d then return end
	if accion == "nivelFallado" then d.fallosSeguidos += 1
	elseif accion == "nivelSuperado" then d.fallosSeguidos = 0
	elseif accion == "notas" then d.notas = valor -- sincroniza si tus notas viven en otro sistema
	elseif accion == "refrescar" then R_Actualizar:FireClient(player, { tipo = "estado", estado = estadoPara(player) })
	end
end
