--[[
	TiendaPremiumV3Server  (Script)  ->  ServerScriptService                                     · TIENDA PREMIUM v3
	Servidor MÍNIMO de referencia para el PUENTE del cliente:
	  · Remotes.Estado  (RemoteFunction) -> { saldo, multiplicador, tuyos, equipado, activos, bloqueados }
	  · Remotes.Equipar (RemoteEvent)    -> (tipo "accesorio"|"titulo", id)  solo si es tuyo
	  · ProcessReceipt: concede Notas, potenciadores (tiempo real que se SUMA, nunca se reinicia), accesorios y títulos.
	  · Pases (Pack Premium / VIP) con UserOwnsGamePassAsync.
	Conecta 'saldo' y el multiplicador con TU sistema de notas (aquí: atributo "Notas" del jugador como ejemplo).
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local DataStoreService = game:GetService("DataStoreService")

local carpeta = ReplicatedStorage:WaitForChild("TiendaPremiumV3")
local C = require(carpeta:WaitForChild("TiendaPremiumV3Config")) :: any
local remotos = carpeta:FindFirstChild("Remotes") or Instance.new("Folder")
remotos.Name = "Remotes"
remotos.Parent = carpeta
local function remoto(clase: string, nombre: string): any
	local r = remotos:FindFirstChild(nombre) or Instance.new(clase)
	r.Name = nombre
	r.Parent = remotos
	return r
end
local rEstado = remoto("RemoteFunction", "Estado")
local rEquipar = remoto("RemoteEvent", "Equipar")

local store = DataStoreService:GetDataStore("TiendaPremiumV3")
local compras = DataStoreService:GetDataStore("TiendaPremiumV3_Recibos")
local datos: { [Player]: any } = {}

local function porProducto(productId: number): (any, string?)
	for _, grupo in { "potenciadores", "accesorios", "titulos", "notas" } do
		for _, it in C.Datos[grupo] do
			if it.productId == productId and productId ~= 0 then return it, grupo end
		end
	end
	return nil, nil
end
local function guardar(p: Player)
	local d = datos[p]
	if not d then return end
	pcall(function() store:SetAsync("u" .. p.UserId, d) end)
end
Players.PlayerAdded:Connect(function(p)
	local ok, d = pcall(function() return store:GetAsync("u" .. p.UserId) end)
	datos[p] = (ok and d) or { tuyos = {}, equipado = {}, activos = {} }
end)
Players.PlayerRemoving:Connect(function(p)
	guardar(p)
	datos[p] = nil
end)

local function tienePase(p: Player, id: number): boolean
	if id == 0 then return false end
	local ok, v = pcall(function() return MarketplaceService:UserOwnsGamePassAsync(p.UserId, id) end)
	return ok and v == true
end
rEstado.OnServerInvoke = function(p: Player)
	local d = datos[p] or { tuyos = {}, equipado = {}, activos = {} }
	local tuyos = table.clone(d.tuyos)
	for _, o in C.Datos.ofertas do if tienePase(p, o.gamepassId) then tuyos[o.id] = true end end
	if tuyos.PackPremium then -- el pack incluye estos objetos
		tuyos.LineaNebulosa = true; tuyos.AlasOro = true; tuyos.CoronaDiamante = true; tuyos.Superestrella = true
	end
	local bloqueados = {}
	for _, it in C.Datos.accesorios do if it.estado == "bloqueado" and not tuyos[it.id] then bloqueados[it.id] = true end end
	for _, it in C.Datos.titulos do if it.estado == "bloqueado" and not tuyos[it.id] then bloqueados[it.id] = true end end
	-- Claude: desbloquear según el progreso real (Nivel 20, 10 niveles…)
	local mult = 1
	if tuyos.VIP then mult += 0.5 end
	for _, pt in C.Datos.potenciadores do
		if (d.activos[pt.id] or 0) > workspace:GetServerTimeNow() then mult = math.max(mult, tonumber(pt.mult:sub(2)) or 1) end
	end
	return {
		saldo = p:GetAttribute("Notas") or 0,
		multiplicador = "x" .. tostring(mult),
		tuyos = tuyos, equipado = d.equipado, activos = d.activos, bloqueados = bloqueados,
	}
end
rEquipar.OnServerEvent:Connect(function(p: Player, tipo: any, id: any)
	local d = datos[p]
	if not d or (tipo ~= "accesorio" and tipo ~= "titulo") or typeof(id) ~= "string" then return end
	local e = rEstado.OnServerInvoke(p)
	if not e.tuyos[id] then return end
	d.equipado[tipo] = id
	p:SetAttribute(tipo == "titulo" and "Titulo" or "Accesorio", id) -- Claude: aplicar al personaje / plaza
end)

MarketplaceService.ProcessReceipt = function(info)
	local clave = info.PurchaseId
	local ya = false
	pcall(function() ya = compras:GetAsync(clave) == true end)
	if ya then return Enum.ProductPurchaseDecision.PurchaseGranted end
	local p = Players:GetPlayerByUserId(info.PlayerId)
	local d = p and datos[p]
	if not p or not d then return Enum.ProductPurchaseDecision.NotProcessedYet end
	local it, grupo = porProducto(info.ProductId)
	if not it then return Enum.ProductPurchaseDecision.NotProcessedYet end
	if grupo == "notas" then
		local n = tonumber((it.cantidad:gsub("%s", ""))) or 0
		p:SetAttribute("Notas", (p:GetAttribute("Notas") or 0) + n) -- Claude: tu sistema real de notas
	elseif grupo == "potenciadores" then
		local min = it.dur == "1 hora" and 60 or (tonumber(it.dur:match("%d+")) or 15)
		local ahora = workspace:GetServerTimeNow()
		d.activos[it.id] = math.max(d.activos[it.id] or 0, ahora) + min * 60 -- se suma, nunca se reinicia
	else
		d.tuyos[it.id] = true
	end
	guardar(p)
	local ok = pcall(function() compras:SetAsync(clave, true) end)
	if not ok then return Enum.ProductPurchaseDecision.NotProcessedYet end
	return Enum.ProductPurchaseDecision.PurchaseGranted
end
