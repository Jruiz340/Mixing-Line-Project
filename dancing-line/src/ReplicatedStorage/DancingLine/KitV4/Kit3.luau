--[[
	Kit3  (ModuleScript)  ->  ReplicatedStorage/TiendaPremiumV3/Kit3                         · UI v3 (Tienda / HUD)
	Constructor GENÉRICO (v3, ampliado en v4 con t = "bmp" -> BitmapText): convierte los elementos exportados por los mockups (C.Paginas, C.Marco…)
	en GuiObjects, con las mismas posiciones en px de diseño (marco 1920x1080 + UIScale).

	  K.usar(C)                         -- config (TiendaPremiumV3Config o UIJuegoV3Config)
	  local mapa, anims = K.construir(parent, elementos, filtro?)
	      mapa[id] = GuiObject   (los id "Comprar_*", "Pestana_*", "Cerrar"… son ImageButton)
	      anims    = lista { obj, tipo, base } para K.entrada(anims)
	  K.entrada(anims, retardoInicial?)   -- pop / caer / golpe / balanceo / girar (respeta movimiento reducido)
	  K.ponerPrecio(boton, n|nil)        -- n=nil -> "…" (sin precio real no se vende)
	  K.ponerTexto(boton, texto)         -- "Equipar", "Equipado"…
	  K.precioReal(id, "producto"|"pase", ref) -> número | nil
	Rotación: los mockups giran en sentido antihorario (PIL); Roblox en horario -> se usa -rot.
]]
local TweenService = game:GetService("TweenService")
local MarketplaceService = game:GetService("MarketplaceService")
local GuiService = game:GetService("GuiService")

local K = {}
local C: any = nil

function K.usar(config)
	C = config
	K.C = config
end

------------------------------------------------------------------ movimiento
function K.reducido(): boolean
	local ok, v = pcall(function() return (GuiService :: any).ReducedMotionEnabled end)
	return ok and v == true
end
function K.tween(obj: Instance, nombre: string, props: { [string]: any }, retardo: number?, rep: number?, rev: boolean?): Tween?
	if K.reducido() and nombre ~= "girar" then
		for k, v in props do (obj :: any)[k] = v end
		return nil
	end
	local t = TweenService:Create(obj, C.tween(nombre, rep, rev, retardo), props)
	t:Play()
	return t
end

------------------------------------------------------------------ utilidades
local function hex(s: string?): Color3
	if not s then return Color3.new(1, 1, 1) end
	local ok, c = pcall(Color3.fromHex, s)
	return ok and c or Color3.new(1, 1, 1)
end
K.hex = hex

-- (16/11/2026) tabla NORMAL, no de claves débiles: en Roblox Lua puede soltar la
-- clave de una instancia viva; se limpia al destruirse la instancia.
local contadorZ = {} :: any
local function z(o: GuiObject, parent: Instance)
	local n = (contadorZ[parent] or 0) + 1
	contadorZ[parent] = n
	if n == 1 and typeof(parent) == "Instance" then
		parent.Destroying:Connect(function()
			contadorZ[parent] = nil
		end)
	end
	o.ZIndex = n
end
local function esBoton(id: string?): boolean
	if not id then return false end
	return id:sub(1, 8) == "Comprar_" or id:sub(1, 8) == "Pestana_" or id == "Cerrar" or id == "MasNotas"
		or id:sub(1, 6) == "Boton_" or id:sub(1, 4) == "Tab_" or id:sub(1, 7) == "Accion_" or id:sub(1, 7) == "Equipar" or id:sub(1, 7) == "Postal_" or id:sub(1, 7) == "Ajuste_"
end
local function rect(o: GuiObject, r: { number }, pad: number?)
	local p = pad or 0
	o.Position = UDim2.fromOffset(r[1] - p, r[2] - p)
	o.Size = UDim2.fromOffset(r[3] + 2 * p, r[4] + 2 * p)
end
local function hueco(o: any)
	o.BackgroundTransparency = 0.85
	o.BackgroundColor3 = Color3.fromRGB(128, 128, 128)
end

------------------------------------------------------------------ elementos
local function img(parent: Instance, e: any): GuiObject
	local p = C.Piezas[e.p]
	local o: any = Instance.new(esBoton(e.id) and "ImageButton" or "ImageLabel")
	o.Name = e.id or e.p
	o.BackgroundTransparency = 1
	o.Image = C.Imagenes[e.p] or ""
	rect(o, e.r, p and p.pad or 0)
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
	o.ImageTransparency = 1 - (e.a or 1)
	o.Rotation = -(e.rot or 0)
	if o:IsA("ImageButton") then o.AutoButtonColor = false end
	return o
end
local function arte(parent: Instance, e: any): GuiObject
	local o: any = Instance.new(esBoton(e.id) and "ImageButton" or "ImageLabel")
	o.Name = e.id or e.p
	o.BackgroundTransparency = 1
	o.ScaleType = Enum.ScaleType.Fit
	o.Image = C.Imagenes[e.p] or ""
	if o.Image == "" then hueco(o) end
	rect(o, e.r)
	o.ImageTransparency = 1 - (e.a or 1)
	o.Rotation = -(e.rot or 0)
	if e.oscuro then o.ImageColor3 = Color3.new(e.oscuro, e.oscuro, e.oscuro) end
	return o
end
local function icono(parent: Instance, e: any): GuiObject
	local o = Instance.new("ImageLabel")
	o.Name = e.id or e.p
	o.BackgroundTransparency = 1
	o.ScaleType = Enum.ScaleType.Fit
	o.Image = C.Imagenes[e.p] or ""
	o.ImageColor3 = hex(e.col)
	o.ImageTransparency = 1 - (e.a or 1)
	rect(o, e.r)
	return o
end
local ALIN = { izq = Enum.TextXAlignment.Left, centro = Enum.TextXAlignment.Center, der = Enum.TextXAlignment.Right }
local function texto(parent: Instance, e: any, s: string): TextLabel
	local t = Instance.new("TextLabel")
	t.Name = e.id or "Texto"
	t.BackgroundTransparency = 1
	t.Text = s
	t.FontFace = C.Fuentes[e.fuente or "texto"] or C.Fuentes.texto
	t.TextSize = e.tam or 24
	t.TextColor3 = hex(e.col)
	t.TextXAlignment = ALIN[e.alin or "centro"] or Enum.TextXAlignment.Center
	t.TextYAlignment = Enum.TextYAlignment.Center
	rect(t, e.r)
	-- (Mixing Line, igual que en UIv3) FredokaOne es más ancha que la letra
	-- de las maquetas: la caja se ensancha un 40 % y el texto encoge en una
	-- sola línea en vez de partirse y cortarse.
	do
		local extra = e.r[3] * 0.4
		local ax = t.TextXAlignment == Enum.TextXAlignment.Center and extra / 2
			or (t.TextXAlignment == Enum.TextXAlignment.Right and extra or 0)
		t.Position -= UDim2.fromOffset(ax, 0)
		t.Size += UDim2.fromOffset(extra, 0)
	end
	if e.borde then
		local st = Instance.new("UIStroke")
		st.Color = hex(e.borde)
		st.Thickness = math.max(1, (e.grosor or 2) * 0.8)
		st.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
		st.Parent = t
	end
	if e.dorado then -- degradado dorado como en los títulos de los mockups
		t.TextColor3 = Color3.new(1, 1, 1)
		local g = Instance.new("UIGradient")
		g.Rotation = 90
		g.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 240, 180)),
			ColorSequenceKeypoint.new(0.55, Color3.fromRGB(242, 192, 78)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(196, 128, 36)),
		})
		g.Parent = t
	end
	if e.tachado then t.RichText = true; t.Text = "<s>" .. s .. "</s>" end
	local lim = Instance.new("UITextSizeConstraint") -- si no cabe, encoge (nunca TextScaled)
	lim.MaxTextSize = e.tam or 24
	lim.MinTextSize = math.max(8, math.floor((e.tam or 24) * 0.4))
	lim.Parent = t
	t.TextScaled = true
	t.TextWrapped = false
	return t
end
local function linea(parent: Instance, e: any): GuiObject
	local r = e.r
	local largo = math.sqrt(r[3] * r[3] + r[4] * r[4])
	local f = Instance.new("Frame")
	f.Name = "Linea"
	f.BorderSizePixel = 0
	f.BackgroundColor3 = hex(e.col)
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromOffset(r[1] + r[3] / 2, r[2] + r[4] / 2)
	f.Size = UDim2.fromOffset(largo, e.grosor or 3)
	local ang = math.deg(math.atan2(r[4], r[3]))
	f.Rotation = e.inv and (180 - ang) or ang
	return f
end

local function dentro(r: { number }, b: { number }): boolean
	local cx, cy = r[1] + r[3] / 2, r[2] + r[4] / 2
	return cx >= b[1] and cx <= b[1] + b[3] and cy >= b[2] and cy <= b[2] + b[4]
end

-- construye 'elementos' dentro de 'parent'. Devuelve mapa por id y lista de animaciones.
function K.construir(parent: Instance, elementos: { any }, filtro: ((any) -> boolean)?, mapa: any?, anims: any?)
	mapa = mapa or {}
	anims = anims or {}
	local boton: any = nil -- último botón: los textos/precios/iconos que caen dentro pasan a ser hijos
	for _, e in elementos do
		if filtro and not filtro(e) then continue end
		local o: any
		local padre: Instance = parent
		local base = e.r
		if boton and (e.t == "txt" or e.t == "precio" or e.t == "icono") and dentro(e.r, boton.r) then
			padre = boton.obj
			base = { e.r[1] - boton.r[1], e.r[2] - boton.r[2], e.r[3], e.r[4] }
		elseif e.t ~= "txt" and e.t ~= "precio" and e.t ~= "icono" then
			boton = nil
		end
		local ee = table.clone(e)
		ee.r = base
		if e.t == "img" then
			o = img(padre, ee)
		elseif e.t == "arte" then
			o = arte(padre, ee)
		elseif e.t == "icono" then
			o = icono(padre, ee)
		elseif e.t == "txt" then
			o = texto(padre, ee, e.s)
		elseif e.t == "precio" then
			ee.fuente = "titulo"
			o = texto(padre, ee, C.ROBUX .. " " .. tostring(e.n))
			o.Name = "Precio"
		elseif e.t == "linea" then
			o = linea(padre, ee)
		elseif e.t == "bmp" then -- título con la fuente en mapa de bits (BitmapText junto a este módulo)
			local mod = script.Parent:FindFirstChild("BitmapText")
			local ax = (e.alin == "izq" and 0) or (e.alin == "der" and 1) or 0.5
			if mod then
				o = (require(mod) :: any).crear(padre, e.s, {
					alto = e.tam, estilo = e.estilo, alin = e.alin, maxAncho = base[3] + 2,
					pos = UDim2.fromOffset(base[1] + base[3] * ax, base[2] + 0.6 * e.tam),
				})
				if e.id then o.Name = e.id end
			else -- sin BitmapText: FredokaOne dorado
				ee.fuente = "titulo"; ee.dorado = e.estilo ~= "crema"; ee.borde = "#2A1608"; ee.grosor = 3; ee.col = "#F4E6CC"
				o = texto(padre, ee, e.s)
			end
		elseif e.t == "grupo" then
			o = Instance.new("Frame")
			o.Name = e.id or "Grupo"
			o.BackgroundTransparency = 1
			rect(o, base)
			o.Rotation = -(e.rot or 0)
			if esBoton(e.id) then -- grupo pulsable (etiqueta colgante): botón transparente encima
				local b = Instance.new("TextButton")
				b.Name = "Pulsar"
				b.BackgroundTransparency = 1
				b.Text = ""
				b.Size = UDim2.fromScale(1, 1)
				b.ZIndex = 50
				b.Parent = o
				o:SetAttribute("Boton", true)
			end
			K.construir(o, e.hijos or {}, nil, mapa, nil)
		end
		if not o then continue end
		z(o, padre)
		o.Parent = padre
		if e.id then
			mapa[e.id] = o
			if o:IsA("GuiButton") then boton = { obj = o, r = e.r } end
		end
		if e.anim and anims then table.insert(anims, { obj = o, tipo = e.anim, rot = o.Rotation, pos = o.Position }) end
	end
	return mapa, anims
end

-- clic de un elemento del mapa (ImageButton o grupo con botón transparente)
function K.alPulsar(o: Instance?, fn: () -> ())
	if not o then return end
	local b: any = o:IsA("GuiButton") and o or o:FindFirstChild("Pulsar")
	if not b then return end
	local escala = o:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	escala.Parent = o
	b.MouseButton1Down:Connect(function() K.tween(escala, "presion", { Scale = 0.94 }) end)
	b.MouseButton1Up:Connect(function() K.tween(escala, "soltar", { Scale = 1 }) end)
	b.MouseLeave:Connect(function() K.tween(escala, "soltar", { Scale = 1 }) end)
	b.Activated:Connect(fn)
end

------------------------------------------------------------------ entrada animada
function K.entrada(anims: { any }, retardo0: number?)
	local paso = C.ESCALON or 0.05
	for i, a in anims do
		local o: any = a.obj
		local d = (retardo0 or 0) + (i - 1) * paso
		if a.tipo == "girar" then
			if not K.reducido() then K.tween(o, "girar", { Rotation = a.rot + 360 }, 0, -1) end
			continue
		end
		if K.reducido() then continue end
		local escala = o:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
		escala.Parent = o
		if a.tipo == "pop" then
			escala.Scale = 0.6
			K.tween(escala, "pop", { Scale = 1 }, d)
		elseif a.tipo == "caer" then
			o.Position = a.pos - UDim2.fromOffset(0, 60)
			K.tween(o, "caer", { Position = a.pos }, d)
		elseif a.tipo == "golpe" then
			escala.Scale = 1.6
			o.Rotation = a.rot - 25
			K.tween(escala, "golpe", { Scale = 1 }, d)
			K.tween(o, "golpe", { Rotation = a.rot }, d)
		elseif a.tipo == "balanceo" then
			o.Rotation = a.rot + 6
			K.tween(o, "balanceo", { Rotation = a.rot }, d)
		end
	end
end
-- latido suave del ÚNICO botón dorado (cada C.LATIDO_CADA s). Devuelve función para pararlo.
function K.latido(o: GuiObject?): () -> ()
	local vivo = true
	if not o or K.reducido() then return function() end end
	local escala = o:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	escala.Parent = o
	task.spawn(function()
		while vivo and o.Parent do
			task.wait(C.LATIDO_CADA or 4)
			if not vivo then break end
			K.tween(escala, "latido", { Scale = 1.04 }, 0, 1, true)
		end
	end)
	return function() vivo = false end
end

------------------------------------------------------------------ CTA (botón o etiqueta)
local function textos(o: Instance): { TextLabel }
	local t = {}
	for _, d in o:GetDescendants() do if d:IsA("TextLabel") then table.insert(t, d) end end
	table.sort(t, function(a, b) return a.ZIndex < b.ZIndex end)
	return t
end
K.textos = textos
function K.ponerPrecio(o: Instance?, n: number?)
	if not o then return end
	local p = o:FindFirstChild("Precio", true) :: TextLabel?
	if p then p.Text = n and (C.ROBUX .. " " .. tostring(n)) or "…" end
end
function K.ponerTexto(o: Instance?, s: string, color: Color3?)
	if not o then return end
	local t = textos(o)
	local p = o:FindFirstChild("Precio", true) :: TextLabel?
	local destino = p or t[1]
	if destino then
		destino.Text = s
		if color then destino.TextColor3 = color end
	end
end

------------------------------------------------------------------ precios reales
local cache: { [string]: number } = {}
function K.precioReal(id: number?, tipo: string, ref: number?): number?
	if not id or id == 0 then return ref end -- sin publicar / Studio: precio de referencia
	local clave = tipo .. id
	if cache[clave] then return cache[clave] end
	local ok, info = pcall(function()
		return MarketplaceService:GetProductInfoAsync(id, tipo == "pase" and Enum.InfoType.GamePass or Enum.InfoType.Product)
	end)
	if ok and info and info.PriceInRobux then
		cache[clave] = info.PriceInRobux
		return info.PriceInRobux
	end
	return nil
end
function K.miles(n: number): string
	local s = tostring(math.floor(n))
	local out = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
	return (out:gsub("^ ", ""))
end

-- marco de diseño 1920x1080 centrado con UIScale
function K.marcoEscalado(parent: GuiObject | ScreenGui, nombre: string): (Frame, UIScale)
	local f = Instance.new("Frame")
	f.Name = nombre
	f.BackgroundTransparency = 1
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale(0.5, 0.5)
	f.Size = UDim2.fromOffset(C.DISENO.W, C.DISENO.H)
	local s = Instance.new("UIScale")
	s.Parent = f
	f.Parent = parent
	local function ajustar()
		local cam = workspace.CurrentCamera
		if not cam then return end
		local v = cam.ViewportSize
		s.Scale = math.min(v.X / C.DISENO.W, v.Y / C.DISENO.H)
	end
	ajustar()
	if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(ajustar) end
	return f, s
end

return K
