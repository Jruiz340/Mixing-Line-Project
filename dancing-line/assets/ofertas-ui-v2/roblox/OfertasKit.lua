--[[
	OfertasKit  (ModuleScript)  ->  ReplicatedStorage/Ofertas/OfertasKit                · OFERTAS v2
	Ayudantes compartidos por OfertasBoton y OfertasPantalla (cliente):
	  · img/arte/icono/texto: crean GuiObjects desde C.Piezas / C.Imagenes con px de diseño
	  · tween con "reducir movimiento"
	  · estado del servidor (cache + señal) y precios reales con GetProductInfoAsync
	  · señales locales: Abrir (botón -> pantalla, lleva la posición del cofre) y Visibilidad
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local MarketplaceService = game:GetService("MarketplaceService")
local GuiService = game:GetService("GuiService")

local carpeta = ReplicatedStorage:WaitForChild("Ofertas")
local C = require(carpeta:WaitForChild("OfertasConfig"))
local remotes = carpeta:WaitForChild("Remotes")

local K = {}
K.C = C
K.remotes = remotes
K.Abrir = Instance.new("BindableEvent")        -- :Fire(posicionPantallaDelCofre: Vector2)
K.Cerrada = Instance.new("BindableEvent")      -- la pantalla se cerró -> el botón reaparece
K.EstadoCambio = Instance.new("BindableEvent") -- :Fire(estado)
K.estado = nil :: any

------------------------------------------------------------------ movimiento
function K.reducido(): boolean
	local ok, v = pcall(function() return (GuiService :: any).ReducedMotionEnabled end)
	return ok and v == true
end
function K.tween(obj: Instance, nombre: string, props: { [string]: any }, retardo: number?, rep: number?, rev: boolean?): Tween?
	if K.reducido() and nombre ~= "rayosHeroe" and nombre ~= "rayosBoton" then
		for k, v in props do (obj :: any)[k] = v end
		return nil
	end
	local t = TweenService:Create(obj, C.tween(nombre, rep, rev, retardo), props)
	t:Play()
	return t
end
function K.esperar(seg: number)
	if not K.reducido() and seg > 0 then task.wait(seg) end
end

------------------------------------------------------------------ construcción
-- Orden de dibujo = orden de creación (ZIndex creciente por contenedor; ZIndexBehavior = Sibling)
local contadorZ = setmetatable({}, { __mode = "k" }) :: any
local function z(o: GuiObject, parent: Instance)
	local n = (contadorZ[parent] or 0) + 1
	contadorZ[parent] = n
	o.ZIndex = n
end
local function hueco(o: ImageLabel)
	o.BackgroundTransparency = 0.85
	o.BackgroundColor3 = Color3.fromRGB(128, 128, 128)
end
-- Pieza 2D de ui_png/ en px de diseño (respeta pad, Slice, Tile)
function K.img(parent: Instance, pieza: string, r: { number }, props: { [string]: any }?, clase: string?): ImageLabel
	local p = C.Piezas[pieza]
	local o = Instance.new(clase or "ImageLabel") :: any
	o.Name = pieza
	o.BackgroundTransparency = 1
	o.Image = C.Imagenes[pieza] or ""
	local pad = (p and p.pad) or 0
	o.Position = UDim2.fromOffset(r[1] - pad, r[2] - pad)
	o.Size = UDim2.fromOffset(r[3] + 2 * pad, r[4] + 2 * pad)
	if p then
		if p.tipo == "Slice" then
			o.ScaleType = Enum.ScaleType.Slice
			o.SliceCenter = p.slice
		elseif p.tipo == "Tile" then
			o.ScaleType = Enum.ScaleType.Tile
			o.TileSize = UDim2.fromOffset(p.w, p.h)
		elseif p.tipo == "Stretch" then
			o.ScaleType = Enum.ScaleType.Stretch
		else
			o.ScaleType = Enum.ScaleType.Fit
		end
	end
	if o.Image == "" then hueco(o) end
	z(o, parent)
	if props then for k, v in props do o[k] = v end end
	o.Parent = parent
	return o
end
-- Arte ilustrado (arte/), siempre Fit
function K.arte(parent: Instance, nombre: string, r: { number }, props: { [string]: any }?): ImageLabel
	local o = Instance.new("ImageLabel")
	o.Name = nombre
	o.BackgroundTransparency = 1
	o.ScaleType = Enum.ScaleType.Fit
	o.Image = C.Imagenes[nombre] or ""
	o.Position = UDim2.fromOffset(r[1], r[2])
	o.Size = UDim2.fromOffset(r[3], r[4])
	if o.Image == "" then hueco(o) end
	z(o, parent)
	if props then for k, v in props :: any do (o :: any)[k] = v end end
	o.Parent = parent
	return o
end
function K.icono(parent: Instance, nombre: string, r: { number }, color: Color3): ImageLabel
	local o = K.arte(parent, "ic_" .. nombre, r)
	o.ImageColor3 = color
	return o
end
-- Texto. tam = px de diseño. borde = { color, grosor } (UIStroke) para títulos sobre cintas/sellos
function K.texto(parent: Instance, s: string, r: { number }, tam: number, fuente: string, color: Color3,
	alin: Enum.TextXAlignment?, borde: { any }?): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Text = s
	t.FontFace = C.Fuentes[fuente] or C.Fuentes.texto
	t.TextSize = tam
	t.TextColor3 = color
	t.TextXAlignment = alin or Enum.TextXAlignment.Center
	t.TextYAlignment = Enum.TextYAlignment.Center
	t.Position = UDim2.fromOffset(r[1], r[2])
	t.Size = UDim2.fromOffset(r[3], r[4])
	t.TextScaled = false
	t.TextWrapped = false
	if borde then
		local st = Instance.new("UIStroke")
		st.Color = borde[1]
		st.Thickness = borde[2] or 2
		st.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
		st.Parent = t
	end
	-- si no cabe, encoge (nunca TextScaled para mantener la jerarquía)
	local lim = Instance.new("UITextSizeConstraint")
	lim.MaxTextSize = tam
	lim.MinTextSize = math.max(10, math.floor(tam * 0.6))
	lim.Parent = t
	z(t, parent)
	t.Parent = parent
	return t
end
-- Contenedor con transparencia de grupo (para tarjetas pequeñas: fundido sin tocar cada hijo)
function K.grupo(parent: Instance, nombre: string, r: { number }, rot: number?): CanvasGroup
	local g = Instance.new("CanvasGroup")
	g.Name = nombre
	g.BackgroundTransparency = 1
	g.Position = UDim2.fromOffset(r[1], r[2])
	g.Size = UDim2.fromOffset(r[3], r[4])
	g.Rotation = rot or 0
	z(g, parent)
	g.Parent = parent
	return g
end
function K.marco(parent: Instance, nombre: string, r: { number }, ancla: Vector2?): Frame
	local f = Instance.new("Frame")
	f.Name = nombre
	f.BackgroundTransparency = 1
	f.AnchorPoint = ancla or Vector2.zero
	local a = ancla or Vector2.zero
	f.Position = UDim2.fromOffset(r[1] + r[3] * a.X, r[2] + r[4] * a.Y)
	f.Size = UDim2.fromOffset(r[3], r[4])
	z(f, parent)
	f.Parent = parent
	return f
end
-- Relativo: convierte un rect absoluto del layout a coordenadas dentro de 'base' (otro rect)
function K.rel(r: { number }, base: { number }): { number }
	return { r[1] - base[1], r[2] - base[2], r[3], r[4] }
end

------------------------------------------------------------------ formato
function K.miles(n: number): string
	local s = tostring(math.floor(n))
	local out = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
	return (out:gsub("^ ", ""))
end
function K.tiempo(seg: number): string
	seg = math.max(0, math.floor(seg))
	local d, h, m, s = seg // 86400, (seg % 86400) // 3600, (seg % 3600) // 60, seg % 60
	if d > 0 then return string.format("%d d %d h", d, h) end
	if h > 0 then return string.format("%d h %02d min", h, m) end
	return string.format("%02d:%02d", m, s)
end
function K.ahora(): number
	return workspace:GetServerTimeNow()
end

------------------------------------------------------------------ precios reales
local precios: { [number]: number } = {}
function K.precio(productId: number?, ref: number?): number?
	if not productId or productId == 0 then return ref end -- Studio / sin publicar: precio de referencia
	if precios[productId] then return precios[productId] end
	local ok, info = pcall(function()
		return MarketplaceService:GetProductInfoAsync(productId, Enum.InfoType.Product)
	end)
	if ok and info and info.PriceInRobux then
		precios[productId] = info.PriceInRobux
		return info.PriceInRobux
	end
	return nil -- sin precio real: la UI muestra "…" y NO deja comprar
end
-- Ancla honesta: precio real del producto normal, o suma real de 'anclaProductIds'. nil = no se tacha nada.
function K.ancla(o): number?
	if o.anclaProductId and o.anclaProductId ~= 0 then return K.precio(o.anclaProductId) end
	if o.anclaProductIds then
		local suma = 0
		for _, id in o.anclaProductIds do
			if id == 0 then
				return (game:GetService("RunService"):IsStudio() and o.anclaRef) or nil
			end
			local p = K.precio(id)
			if not p then return nil end
			suma += p
		end
		return suma
	end
	return nil
end
function K.oferta(id: string?)
	if not id then return nil end
	for _, o in C.Ofertas do if o.id == id then return o end end
	return nil
end
function K.item(id: string)
	for _, it in C.ConNotas.pool do if it.id == id then return it end end
	return nil
end

------------------------------------------------------------------ estado
function K.pedirEstado()
	local ok, e = pcall(function() return remotes.Estado:InvokeServer() end)
	if ok and e then
		K.estado = e
		K.EstadoCambio:Fire(e)
	end
	return K.estado
end
remotes:WaitForChild("Actualizar").OnClientEvent:Connect(function(msg)
	if typeof(msg) ~= "table" then return end
	if msg.estado then
		K.estado = msg.estado
		K.EstadoCambio:Fire(msg.estado)
	elseif msg.tipo == "stock" and K.estado and K.estado.vitrinaInfo and K.estado.vitrina == msg.oferta then
		K.estado.vitrinaInfo.stock = msg.stock
		K.EstadoCambio:Fire(K.estado)
	end
end)

K.jugador = Players.LocalPlayer
return K
