--[[
	TiendaPremiumV3.client  (LocalScript)  ->  StarterPlayer/StarterPlayerScripts                · TIENDA PREMIUM v3
	Construye la tienda ilustrada a partir de TiendaPremiumV3Config (los mismos elementos de los mockups),
	cambia de página, muestra estados reales (tuyo / equipado / activo / bloqueado), pide compras y abre/cierra con blur.

	Abrir:  ReplicatedStorage.TiendaPremiumV3.Abrir:Fire("Destacado")   (BindableEvent; también "Notas", "Accesorios"…)
	        p. ej. desde el botón TIENDA/PREMIUM del HUD.
	PUENTE: las 3 funciones de abajo son el único sitio que toca tu servidor. Por defecto usan
	        ReplicatedStorage.TiendaPremiumV3.Remotes (Estado: RemoteFunction, Equipar: RemoteEvent) si existen;
	        si no, funcionan en modo DEMO con C.Datos (los datos de ejemplo de la v2).
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")
local ContextActionService = game:GetService("ContextActionService")
local RunService = game:GetService("RunService")

local carpeta = ReplicatedStorage:WaitForChild("TiendaPremiumV3")
local C = require(carpeta:WaitForChild("TiendaPremiumV3Config")) :: any
local K = require(carpeta:WaitForChild("Kit3")) :: any
K.usar(C)
local jugador = Players.LocalPlayer
local remotos = carpeta:FindFirstChild("Remotes")
local abrirEvento = carpeta:FindFirstChild("Abrir") :: BindableEvent?
if not abrirEvento then
	local b = Instance.new("BindableEvent")
	b.Name = "Abrir"
	b.Parent = carpeta
	abrirEvento = b
end

------------------------------------------------------------------ PUENTE (servidor)
-- estado = { saldo, multiplicador, tuyos = {[id]=true}, equipado = {accesorio=id, titulo=id},
--            activos = {[id]=finEnSegundosServidor}, bloqueados = {[id]=true} }
local function estadoDemo()
	local e = { saldo = C.Datos.saldo, multiplicador = C.Datos.multiplicador, tuyos = {}, equipado = {}, activos = {}, bloqueados = {} }
	for _, o in C.Datos.ofertas do if o.tuyo then e.tuyos[o.id] = true end end
	for _, lista in { C.Datos.accesorios, C.Datos.titulos } do
		for _, it in lista do
			if it.estado == "tuyo" or it.estado == "equipado" then e.tuyos[it.id] = true end
			if it.estado == "bloqueado" then e.bloqueados[it.id] = true end
		end
	end
	for _, it in C.Datos.accesorios do if it.estado == "equipado" then e.equipado.accesorio = it.id end end
	for _, it in C.Datos.titulos do if it.estado == "equipado" then e.equipado.titulo = it.id end end
	for _, p in C.Datos.potenciadores do
		if p.estado == "activo" then
			local m, s = string.match(p.restante or "0:00", "(%d+):(%d+)")
			e.activos[p.id] = workspace:GetServerTimeNow() + (tonumber(m) or 0) * 60 + (tonumber(s) or 0)
		end
	end
	return e
end
local demo = estadoDemo()
local PUENTE = {}
function PUENTE.estado()
	if remotos and remotos:FindFirstChild("Estado") then
		local ok, e = pcall(function() return (remotos :: any).Estado:InvokeServer() end)
		if ok and typeof(e) == "table" then return e end
	end
	return demo
end
function PUENTE.equipar(tipo: string, id: string)
	if remotos and remotos:FindFirstChild("Equipar") then (remotos :: any).Equipar:FireServer(tipo, id) end
	demo.equipado[tipo] = id
end
-- compra: pase (gamepassId) o developer product (productId). Con id 0 solo hay DEMO en Studio.
function PUENTE.comprar(it: any, esPase: boolean): boolean
	local id = esPase and it.gamepassId or it.productId
	if id and id ~= 0 then
		if esPase then
			MarketplaceService:PromptGamePassPurchase(jugador, id)
		else
			MarketplaceService:PromptProductPurchase(jugador, id)
		end
		return false -- el resultado llega por Prompt*PurchaseFinished
	end
	if RunService:IsStudio() then
		warn("[TiendaPremiumV3] DEMO: compra simulada de", it.id, "(pon su ID en C.Datos)")
		demo.tuyos[it.id] = true
		if it.dur then demo.activos[it.id] = workspace:GetServerTimeNow() + 15 * 60 end
		return true
	end
	warn("[TiendaPremiumV3] Falta el ID de", it.id)
	return false
end

------------------------------------------------------------------ interfaz
local gui = Instance.new("ScreenGui")
gui.Name = "TiendaPremiumV3"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 20
gui.Enabled = false
gui.Parent = jugador:WaitForChild("PlayerGui")

local fondo = Instance.new("Frame")
fondo.Name = "Fondo"
fondo.BackgroundTransparency = 1
fondo.Size = UDim2.fromScale(1, 1)
fondo.Parent = gui
local function capa(nombre: string, pieza: string, z: number): ImageLabel
	local o = Instance.new("ImageLabel")
	o.Name = nombre
	o.BackgroundTransparency = 1
	o.Size = UDim2.fromScale(1, 1)
	o.Image = C.Imagenes[pieza] or ""
	local p = C.Piezas[pieza]
	if p and p.tipo == "Tile" then
		o.ScaleType = Enum.ScaleType.Tile
		o.TileSize = UDim2.fromOffset(p.w, p.h)
	else
		o.ScaleType = Enum.ScaleType.Stretch
	end
	o.ZIndex = z
	o.Parent = fondo
	return o
end
local pared = capa("Pared", "pared", 1)
local _velo = capa("Velo", "velo", 2)
local viga = capa("Viga", "viga", 3)
viga.ScaleType = Enum.ScaleType.Tile
viga.TileSize = UDim2.fromOffset(C.Piezas.viga and C.Piezas.viga.w or 512, 56)

local marco, escala = K.marcoEscalado(gui, "Marco")
marco.ZIndex = 5
local function ajustarViga() viga.Size = UDim2.new(1, 0, 0, 56 * escala.Scale) end
escala:GetPropertyChangedSignal("Scale"):Connect(ajustarViga)
ajustarViga()

local function contenedor(nombre: string, z: number): Frame
	local f = Instance.new("Frame")
	f.Name = nombre
	f.BackgroundTransparency = 1
	f.Size = UDim2.fromScale(1, 1)
	f.ZIndex = z
	f.Parent = marco
	return f
end
local capaPagina = contenedor("Pagina", 1)
local capaMarco = contenedor("MarcoFijo", 2)
local capaPestanas = contenedor("Pestanas", 3)
local capaRevelacion = contenedor("Revelacion", 4)
capaRevelacion.Visible = false

local estado: any = demo
local paginaActual = "Destacado"
local mapaPagina: any = {}
local pararLatido: () -> () = function() end
local mapaMarco = K.construir(capaMarco, C.Marco, function(e) return e.p ~= "viga" end)

------------------------------------------------------------------ estados por ítem
local function datosDe(pagina: string): ({ any }, string)
	if pagina == "Destacado" then return C.Datos.ofertas, "oferta" end
	if pagina == "Potenciadores" then return C.Datos.potenciadores, "potenciador" end
	if pagina == "Accesorios" then return C.Datos.accesorios, "accesorio" end
	if pagina == "Títulos" then return C.Datos.titulos, "titulo" end
	return C.Datos.notas, "notas"
end
local function estadoItem(tipo: string, it: any): string
	if tipo == "potenciador" then
		local fin = estado.activos and estado.activos[it.id]
		if fin and fin > workspace:GetServerTimeNow() then return "activo" end
		return "comprar"
	end
	if tipo == "notas" then return "comprar" end
	if estado.equipado and estado.equipado[tipo] == it.id then return "equipado" end
	if estado.tuyos and estado.tuyos[it.id] then return "tuyo" end
	if estado.bloqueados and estado.bloqueados[it.id] then return "bloqueado" end
	return "comprar"
end
local function restante(it: any): string
	local fin = estado.activos and estado.activos[it.id] or 0
	local s = math.max(0, math.floor(fin - workspace:GetServerTimeNow()))
	return string.format("%02d:%02d", s // 60, s % 60)
end
local function nombreDe(lista: { any }, id: string?): string?
	for _, it in lista do if it.id == id then return it.nombre end end
	return nil
end

local function refrescar()
	local lista, tipo = datosDe(paginaActual)
	for _, it in lista do
		local cta = mapaPagina["Comprar_" .. it.id]
		if not cta then continue end
		local st = estadoItem(tipo, it)
		if st == "comprar" then
			task.spawn(function()
				local esPase = tipo == "oferta"
				local n = K.precioReal(esPase and it.gamepassId or it.productId, esPase and "pase" or "producto", it.precio)
				K.ponerTexto(cta, n and (C.ROBUX .. " " .. tostring(n)) or "…")
				cta:SetAttribute("SinPrecio", n == nil)
			end)
		elseif st == "activo" then
			K.ponerTexto(cta, "ACTIVO · " .. restante(it))
		elseif st == "tuyo" then
			K.ponerTexto(cta, tipo == "accesorio" and "TUYO" or (tipo == "oferta" and "Tuyo" or "Equipar"), tipo == "accesorio" and C.Colores.verde or nil)
		elseif st == "equipado" then
			K.ponerTexto(cta, "Equipado")
		end
	end
	local saldo = mapaMarco.Saldo
	if saldo then saldo.Text = K.miles(estado.saldo or 0) end
	if mapaPagina.Multiplicador then mapaPagina.Multiplicador.Text = tostring(estado.multiplicador or "x1") end
	if mapaPagina.Nombre_Equipado then
		mapaPagina.Nombre_Equipado.Text = nombreDe(C.Datos.accesorios, estado.equipado and estado.equipado.accesorio) or "Sin accesorio"
	end
	local titulo = nombreDe(C.Datos.titulos, estado.equipado and estado.equipado.titulo)
	if mapaPagina.Nombre_TituloEquipado then mapaPagina.Nombre_TituloEquipado.Text = titulo or "Sin título" end
	if mapaPagina.Vista_Titulo then mapaPagina.Vista_Titulo.Text = titulo or "" end
end
-- el contador del potenciador activo es el tiempo REAL que le queda (nunca se reinicia)
task.spawn(function()
	while true do
		task.wait(1)
		if gui.Enabled and paginaActual == "Potenciadores" then refrescar() end
	end
end)

------------------------------------------------------------------ revelación
local function revelar(onEquipar: (() -> ())?)
	for _, c in capaRevelacion:GetChildren() do c:Destroy() end
	local m, anims = K.construir(capaRevelacion, C.Revelacion)
	capaRevelacion.Visible = true
	K.entrada(anims)
	K.alPulsar(m.EquiparAhora, function()
		capaRevelacion.Visible = false
		if onEquipar then onEquipar() end
	end)
end

------------------------------------------------------------------ páginas
local mostrar: (string) -> ()
local function pulsarItem(it: any, tipo: string)
	local st = estadoItem(tipo, it)
	local cta = mapaPagina["Comprar_" .. it.id]
	if st == "comprar" then
		if cta and cta:GetAttribute("SinPrecio") then return end -- sin precio real no se vende
		if PUENTE.comprar(it, tipo == "oferta") then
			estado = PUENTE.estado()
			if it.id == "PackPremium" then
				revelar(function()
					PUENTE.equipar("accesorio", "CoronaDiamante")
					mostrar("Accesorios")
				end)
			end
			mostrar(paginaActual)
		end
	elseif st == "tuyo" and (tipo == "accesorio" or tipo == "titulo") then
		PUENTE.equipar(tipo, it.id)
		estado = PUENTE.estado()
		mostrar(paginaActual)
	end
end

mostrar = function(nombre: string)
	local cambio = nombre ~= paginaActual or #capaPagina:GetChildren() == 0
	paginaActual = nombre
	pararLatido()
	for _, c in capaPagina:GetChildren() do c:Destroy() end
	for _, c in capaPestanas:GetChildren() do c:Destroy() end
	local fuente = C.Paginas[nombre]
	if nombre == "Destacado" and estado.tuyos and estado.tuyos.PackPremium and estado.tuyos.VIP then fuente = C.PaginasTuyo.Destacado end
	local anims
	mapaPagina, anims = K.construir(capaPagina, fuente)
	local mapaP, animsP = K.construir(capaPestanas, C.Pestanas[nombre])
	pared.ImageTransparency = 1 - (C.FondoPared[nombre] or 0.55)
	if cambio then K.entrada(anims); K.entrada(animsP) end
	-- el ÚNICO botón dorado de la página late suave
	for id, o in mapaPagina do
		if typeof(id) == "string" and id:sub(1, 8) == "Comprar_" and o:IsA("ImageButton") and (o :: any).Image == (C.Imagenes.boton_primario or "?") then
			pararLatido = K.latido(o)
		end
	end
	local lista, tipo = datosDe(nombre)
	for _, it in lista do
		K.alPulsar(mapaPagina["Comprar_" .. it.id], function() pulsarItem(it, tipo) end)
	end
	for _, n in C.PESTANAS do
		K.alPulsar(mapaP["Pestana_" .. n], function() if n ~= paginaActual then mostrar(n) end end)
	end
	refrescar()
end

------------------------------------------------------------------ abrir / cerrar
local blur = Instance.new("BlurEffect")
blur.Name = "TiendaPremiumV3Blur"
blur.Size = 0
blur.Enabled = false
blur.Parent = Lighting
local abierta = false
local function cerrar()
	if not abierta then return end
	abierta = false
	pararLatido()
	ContextActionService:UnbindAction("CerrarTiendaV3")
	K.tween(blur, "cerrar", { Size = 0 })
	K.tween(marco, "cerrar", { Position = UDim2.new(0.5, 0, 0.5, 40) })
	task.wait(K.reducido() and 0 or 0.22)
	gui.Enabled = false
	blur.Enabled = false
	pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, true) end)
	local tg = jugador.PlayerGui:FindFirstChild("TouchGui") :: ScreenGui?
	if tg then tg.Enabled = true end
end
local function abrir(pagina: string?)
	estado = PUENTE.estado()
	abierta = true
	gui.Enabled = true
	blur.Enabled = true
	pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false) end)
	local tg = jugador.PlayerGui:FindFirstChild("TouchGui") :: ScreenGui?
	if tg then tg.Enabled = false end
	marco.Position = UDim2.new(0.5, 0, 0.5, -40)
	K.tween(blur, "velo", { Size = 18 })
	K.tween(marco, "marco", { Position = UDim2.fromScale(0.5, 0.5) })
	for _, c in capaPagina:GetChildren() do c:Destroy() end
	mostrar(pagina or "Destacado")
	ContextActionService:BindAction("CerrarTiendaV3", function(_, st)
		if st == Enum.UserInputState.Begin then cerrar() end
		return Enum.ContextActionResult.Sink
	end, false, Enum.KeyCode.ButtonB)
end
K.alPulsar(mapaMarco.Cerrar, cerrar)
K.alPulsar(mapaMarco.MasNotas, function() mostrar("Notas") end)
;(abrirEvento :: BindableEvent).Event:Connect(function(pagina) abrir(pagina) end)

-- resultado real de las compras
MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(p, id, ok)
	if p ~= jugador or not ok then return end
	task.wait(0.5)
	estado = PUENTE.estado()
	for _, o in C.Datos.ofertas do
		if o.gamepassId == id then
			estado.tuyos = estado.tuyos or {}
			estado.tuyos[o.id] = true
			if o.id == "PackPremium" then revelar(function() mostrar("Accesorios") end) end
		end
	end
	if abierta then mostrar(paginaActual) end
end)
MarketplaceService.PromptProductPurchaseFinished:Connect(function(uid, _id, ok)
	if uid ~= jugador.UserId or not ok then return end
	task.wait(1) -- el servidor concede en ProcessReceipt; luego pedimos el estado
	estado = PUENTE.estado()
	if abierta then mostrar(paginaActual) end
end)
