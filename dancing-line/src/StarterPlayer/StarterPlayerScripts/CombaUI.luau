--[[
	CombaUI (19/11/2026): la pantalla de LA COMBA DE LOS GOLEMS (paquete del
	dueño, Minijuegos/Comba/CombaUIConfig). El mismo constructor que TamborUI
	({t, p, r, id, anim}; r en px 1x de la maqueta, relativo al padre; escala
	con la ventana; en móvil, las pantallas movil_*), con lo de la Comba:

	Lo que pide CombaJuego:
	  ui:mostrar(pantalla, datos)   menu | reglas | cuenta | hud | eliminado | resultados
	  ui:ocultar(estado) · ui:anim(id, clave, datos)
	  ui:cola(lista, queda, record)         la cola de 12, la cuenta atrás y el récord
	  ui:compas(tipos[8], activa)           la barra del compás (salto/silencio/doble)
	  ui:supervivientes(vivos, total)       "7 / 12 en pie"
	  ui:dial(saltos, segmentos, bpm)       saltos, escalón hacia el próximo tempo, bpm
	  ui:aviso("silencio"|"doble"|"tempo"|nil, datos)
	Y para MinijuegoComba: ui:al(id, fn), ui:texto, ui:img, ui:visible, ui:cerrarTodo.
]]
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Carpeta = Modules:WaitForChild("Minijuegos"):WaitForChild("Comba")
local C = require(Carpeta:WaitForChild("CombaUIConfig"))
local I = require(Carpeta:WaitForChild("IdsComba"))
local BT = require(Modules:WaitForChild("KitV4"):WaitForChild("BitmapText"))

local NUNITO = "rbxasset://fonts/families/Nunito.json"
local ESTILO_BT = { crema = "crema", laton = "laton", tinta = "tinta", tinta_suave = "tinta", gris = "crema" }
local JUICIO_TEXTO = { perfecto = "¡PERFECTO!", bien = "¡BIEN!", justo = "JUSTO", fallo = "FALLO" }
local RANGO_NOMBRE = { S = "Maestro del compás", A = "Gran ritmo", B = "Buen oído", C = "A seguir practicando" }
local RANGO_TITULO = { S = "¡Gran compás!", A = "¡Muy bien tocado!", B = "¡Nada mal!", C = "¡Otra vez será!" }

local U = {}
U.__index = U

local function movil()
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local function formato(n)
	local s = tostring(math.floor(n))
	local out = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
	return (out:gsub("^ ", ""))
end

function U.nuevo(gui)
	local self = setmetatable({}, U)
	self.gui = gui
	self.pantallas = {} -- nombre -> { raiz, el = {id -> obj}, base = {id -> {pos, size, rot}} }
	self.botones = {}
	self.golpe = 0
	self.capa = Instance.new("Frame")
	self.capa.Name = "CombaUI"
	self.capa.BackgroundTransparency = 1
	self.capa.Size = UDim2.fromScale(1, 1)
	self.capa.ZIndex = 40
	self.capa.Parent = gui
	return self
end

-- el nombre de la pantalla según el dispositivo
local function real(nombre)
	if movil() and C.Pantallas["movil_" .. nombre] then
		return "movil_" .. nombre
	end
	return nombre
end

-- una pieza de imagen con su 9-slice
local function imagen(obj, png, e)
	obj.Image = I.ui[png] or ""
	local s = I.slice[png]
	if s then
		obj.ScaleType = Enum.ScaleType.Slice
		obj.SliceCenter = Rect.new(s[1], s[2], s[3], s[4])
		obj.SliceScale = (C.SliceScaleExcepciones and C.SliceScaleExcepciones[png]) or C.SliceScale or 0.5
	elseif e and e.tile then
		obj.ScaleType = Enum.ScaleType.Tile
		obj.TileSize = UDim2.new(1 / e.tile, 0, 1, 0)
	else
		obj.ScaleType = Enum.ScaleType.Fit
	end
	if e and e.tinte and C.Colores[e.tinte] then
		obj.ImageColor3 = C.Colores[e.tinte]
	end
end

function U:_construir(nombre)
	local def = C.Pantallas[nombre]
	assert(def, "CombaUI: no existe la pantalla " .. nombre)
	local ref = nombre:sub(1, 6) == "movil_" and C.Ref.movil or C.Ref.escritorio
	local p = { el = {}, base = {}, ref = ref, def = def }
	local raiz = Instance.new("Frame")
	raiz.Name = nombre
	raiz.BackgroundTransparency = 1
	raiz.AnchorPoint = Vector2.new(0.5, 0.5)
	raiz.Position = UDim2.fromScale(0.5, 0.5)
	raiz.Size = UDim2.fromOffset(ref[1], ref[2])
	raiz.Visible = false
	raiz.Parent = self.capa
	local escala = Instance.new("UIScale")
	escala.Parent = raiz
	local function ajustar()
		local v = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(ref[1], ref[2])
		escala.Scale = math.min(v.X / ref[1], v.Y / ref[2])
	end
	ajustar()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(ajustar)
	end
	p.raiz = raiz
	local z = 1
	for _, e in ipairs(def) do
		local padre = e.p and p.el[e.p] or raiz
		local obj
		local r = e.r
		if e.t == "TextLabel" then
			obj = Instance.new("Frame")
			obj.BackgroundTransparency = 1
			if e.fuente == "rotulo" then
				obj:SetAttribute("Rotulo", true)
				local alin = e.alin == "izq" and "izq" or e.alin == "der" and "der" or "centro"
				local x = alin == "izq" and 0 or alin == "der" and r.w or r.w / 2
				obj:SetAttribute("BTalin", alin)
				obj:SetAttribute("BTx", x)
				obj:SetAttribute("BTalto", (e.tam or 30) * 0.72)
				obj:SetAttribute("BTestilo", ESTILO_BT[e.color or "crema"] or "crema")
				local ok, marco = pcall(BT.crear, obj, e.texto or "", {
					alto = (e.tam or 30) * 0.72, estilo = ESTILO_BT[e.color or "crema"] or "crema",
					alin = alin, pos = UDim2.fromOffset(x, r.h / 2), maxAncho = r.w,
				})
				if ok then
					obj:SetAttribute("BT", true)
					p.el[e.id .. "#bt"] = marco
				end
			else
				local t = Instance.new("TextLabel")
				t.Name = "T"
				t.BackgroundTransparency = 1
				t.Size = UDim2.fromScale(1, 1)
				t.FontFace = Font.new(NUNITO, Enum.FontWeight.ExtraBold)
				t.Text = e.texto or ""
				t.TextSize = e.tam or 24
				t.TextColor3 = C.Colores[e.color or "crema"] or C.Colores.crema
				t.TextWrapped = true
				t.TextXAlignment = e.alin == "izq" and Enum.TextXAlignment.Left or e.alin == "der" and Enum.TextXAlignment.Right or Enum.TextXAlignment.Center
				t.ZIndex = z
				t.Parent = obj
			end
		elseif e.t == "ImageLabel" or e.t == "ImageButton" then
			obj = Instance.new(e.t)
			obj.BackgroundTransparency = 1
			if e.t == "ImageButton" then
				obj.AutoButtonColor = false
			end
			if e.png then
				imagen(obj, e.png, e)
			end
		else
			obj = Instance.new("Frame")
			obj.BackgroundTransparency = 1
			if e.velo then
				obj.BackgroundColor3 = Color3.new(0, 0, 0)
				obj.BackgroundTransparency = 1 - e.velo
			end
		end
		obj.Name = e.id
		obj.AnchorPoint = Vector2.new(0.5, 0.5)
		obj.Position = UDim2.fromOffset(r.x + r.w / 2, r.y + r.h / 2)
		obj.Size = UDim2.fromOffset(r.w, r.h)
		obj.Rotation = e.rot or 0
		obj.ZIndex = z
		z += 1
		obj.Parent = padre
		p.el[e.id] = obj
		p.base[e.id] = { pos = obj.Position, size = obj.Size, png = e.png, anim = e.anim, rot = e.rot or 0 }
		if e.t == "ImageButton" then
			obj.Activated:Connect(function()
				local fn = self.botones[e.id]
				if fn then
					self:anim(e.id, "pulsar")
					fn()
				end
			end)
			obj.InputBegan:Connect(function(input)
				local fn = self.botones[e.id .. ":abajo"]
				if fn and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
					fn()
				end
			end)
		end
	end
	self.pantallas[nombre] = p
	return p
end

function U:_p(nombre)
	return self.pantallas[nombre] or self:_construir(nombre)
end

-- busca un elemento en la pantalla visible (o en la indicada)
function U:_el(id)
	if self.actual and self.pantallas[self.actual] then
		local o = self.pantallas[self.actual].el[id]
		if o then
			return o, self.pantallas[self.actual]
		end
	end
	for _, p in pairs(self.pantallas) do
		if p.el[id] then
			return p.el[id], p
		end
	end
	return nil
end

function U:al(id, fn)
	self.botones[id] = fn
end

function U:texto(id, s)
	local o, p = self:_el(id)
	if not o then
		return
	end
	if o:GetAttribute("BT") then
		local marco = p.el[id .. "#bt"]
		if marco then
			pcall(BT.cambiar, marco, tostring(s), {
				alto = o:GetAttribute("BTalto"), estilo = o:GetAttribute("BTestilo"), alin = o:GetAttribute("BTalin"),
				pos = UDim2.fromOffset(o:GetAttribute("BTx"), o.Size.Y.Offset / 2), maxAncho = o.Size.X.Offset,
			})
		end
	else
		local t = o:FindFirstChild("T")
		if t then
			t.Text = tostring(s)
		end
	end
end

function U:img(id, png)
	local o = self:_el(id)
	if o and (o:IsA("ImageLabel") or o:IsA("ImageButton")) then
		imagen(o, png)
	end
end

function U:visible(id, on)
	local o = self:_el(id)
	if o then
		o.Visible = on
	end
end

-- ANIMACIONES (Config.Anim)
local function escalar(sz, k)
	return UDim2.fromOffset(sz.X.Offset * k, sz.Y.Offset * k)
end

function U:anim(id, clave, datos)
	local o, p = self:_el(id)
	if not o then
		return
	end
	datos = datos or {}
	if id == "juicio" and datos.tipo then
		self:img("juicio", C.Juicios[datos.tipo] or "juicio_bien")
		self:texto("juicio_texto", JUICIO_TEXTO[datos.tipo] or "")
		self:_marcarCuenta(datos.tipo)
	end
	if datos.texto then
		self:texto(id, datos.texto)
	end
	local a = C.Anim[clave]
	if not a then
		return
	end
	local base = p.base[id]
	if not base then
		return
	end
	local beat = 0.6
	local dur = a.dur == "beat" and beat or (a.dur or 0.25)
	local info = TweenInfo.new(dur, Enum.EasingStyle[a.estilo or "Quad"], Enum.EasingDirection[a.dir or "Out"],
		a.bucle and -1 or 0, (a.vuelta and not a.bucle) and true or (a.bucle and (a.vuelta or a.escala ~= nil)) or false, a.retraso or 0)
	if a.cambiar_png and base.png then
		local presionado = base.png:gsub("_normal$", "_presionado")
		if presionado ~= base.png and I.ui[presionado] then
			imagen(o, presionado)
			task.delay(dur * 2 + 0.02, function()
				imagen(o, base.png)
			end)
		end
	end
	if a.prop == "Position" then
		local d = a.desde or { 0, 0 }
		o.Position = base.pos + UDim2.fromOffset(d[1], d[2])
		if a.hasta then
			TweenService:Create(o, info, { Position = base.pos + UDim2.fromOffset(a.hasta[1], a.hasta[2]) }):Play()
		else
			TweenService:Create(o, info, { Position = base.pos }):Play()
		end
	elseif a.prop == "Size" then
		if a.desde_escala then
			o.Size = escalar(base.size, a.desde_escala)
			TweenService:Create(o, info, { Size = base.size }):Play()
		elseif a.escala then
			o.Size = base.size
			TweenService:Create(o, info, { Size = escalar(base.size, a.escala) }):Play()
		end
		if a.mantener and a.salida then
			task.delay(dur + a.mantener, function()
				local s = a.salida
				TweenService:Create(o, TweenInfo.new(s.dur or 0.25), { Position = base.pos + UDim2.fromOffset(s.hasta[1], s.hasta[2]) }):Play()
				task.delay((s.dur or 0.25), function()
					o.Position = base.pos
					o.Visible = false
				end)
			end)
			o.Visible = true
		end
	elseif a.prop == "Rotation" then
		if a.secuencia then
			task.spawn(function()
				local paso = dur / #a.secuencia
				for _, g in ipairs(a.secuencia) do
					TweenService:Create(o, TweenInfo.new(paso), { Rotation = g }):Play()
					task.wait(paso)
				end
			end)
		elseif a.hasta then
			o.Rotation = 0
			TweenService:Create(o, info, { Rotation = a.hasta }):Play()
		end
	elseif a.prop == "ImageTransparency" and (o:IsA("ImageLabel") or o:IsA("ImageButton")) then
		o.ImageTransparency = a.desde or 0
		TweenService:Create(o, info, { ImageTransparency = a.hasta or 0 }):Play()
	end
end

-- las animaciones de entrada de una pantalla (y las que laten solas)
function U:_entradas(p)
	for _, e in ipairs(p.def) do
		local o = p.el[e.id]
		if o and p.base[e.id] then
			o.Position = p.base[e.id].pos
			o.Size = p.base[e.id].size
			o.Rotation = p.base[e.id].rot or 0
		end
		if e.anim and e.anim ~= "pulsar" and e.anim ~= "golpe_boton" and e.anim ~= "juicio_pop" and e.anim ~= "contar_puntos"
			and e.anim ~= "cuenta_entrar" and e.anim ~= "cuenta_golpe" and e.anim ~= "temblar" and e.anim ~= "golpe_combo"
			and e.anim ~= "destello_acierto" and e.anim ~= "cambiar_turno" and e.anim ~= "mover_cursor" and e.anim ~= "golpe_valor"
			and e.anim ~= "aparecer_seg" and e.anim ~= "destello" and e.anim ~= "aviso_sacudida" and e.anim ~= "pulso_silencio" then
			self:anim(e.id, e.anim)
		end
	end
end


--[[
	Las maquetas enseñan cada pantalla en UN momento (5 en la cola, el halo en
	la 5ª cuenta, 7 segmentos del dial...). Para el juego se completan: un
	brillo en cada cuenta, un solo halo que se mueve a la activa, el 8º
	segmento, los nombres de las 12 plazas de la cola y, en el juego, los
	avisos de silencio / doble / tempo (de hud_silencio, escondidos).
]]
local function completar(nombre, avisos)
	local def = C.Pantallas[nombre]
	if not def then
		return
	end
	local ids = {}
	for _, e in ipairs(def) do
		ids[e.id] = e
	end
	local nuevo = {}
	for _, e in ipairs(def) do
		local i = e.id:match("^compas_t(%d)$")
		if i and not ids["compas_t" .. i .. "_brillo"] then
			table.insert(nuevo, { t = "ImageLabel", p = "compas", r = { x = e.r.x - 8.6, y = e.r.y - 8.6, w = e.r.w + 17.2, h = e.r.h + 17.2 },
				id = "compas_t" .. i .. "_brillo", png = "cuenta_superada" })
		end
		-- (19/11/2026) en el paquete la X del menú era una imagen, no un botón (por
		-- eso no se podía salir de la cola): todo "boton_*" es un botón
		if e.t == "ImageLabel" and e.id:match("^boton_") and not e.id:match("_icono$") and not e.id:match("_texto$") then
			e = table.clone(e)
			e.t = "ImageButton"
		end
		if not e.id:match("^compas_t%d_halo$") then
			table.insert(nuevo, e)
		end
		if e.id == "dial_seg_7" and not ids.dial_seg_8 then
			table.insert(nuevo, { t = "ImageLabel", p = "dial", r = e.r, id = "dial_seg_8", png = "dial_segmento", rot = 315 })
		end
		local k = e.id:match("^cola_(%d+)$")
		if k and not ids["cola_" .. k .. "_nombre"] and ids.cola_1_nombre then
			local m = table.clone(ids.cola_1_nombre)
			m.p, m.id, m.texto, m.color = "cola_" .. k, "cola_" .. k .. "_nombre", "", "crema"
			table.insert(nuevo, m)
		end
	end
	if ids.compas then
		table.insert(nuevo, { t = "ImageLabel", p = "compas", r = { x = 0, y = 0, w = 106.64, h = 106.64 }, id = "compas_halo", png = "cuenta_activa" })
	end
	if avisos and C.Pantallas[avisos] then
		for _, e in ipairs(C.Pantallas[avisos]) do
			if not ids[e.id] and (e.id == "aviso" or e.id == "aviso_texto" or e.id == "aviso_sub") then
				table.insert(nuevo, e)
			elseif not ids[e.id] and e.id == "silencio_borde" then
				table.insert(nuevo, 2, e)
			end
		end
	end
	C.Pantallas[nombre] = nuevo
end
completar("menu")
completar("movil_menu")
completar("hud", "hud_silencio")
completar("movil_hud", "movil_hud_silencio")
completar("eliminado")
completar("movil_eliminado")

local ESTADO = { juego = "hud" }
local CAUSA = { silencio = "¡Saltaste en el silencio!", enredo = "¡Te enredaste!", abandono = "Saliste de la ronda" }

function U:mostrar(nombre, datos)
	local n = real(nombre)
	local p = self:_p(n)
	for k, q in pairs(self.pantallas) do
		if k ~= n then
			q.raiz.Visible = false
		end
	end
	p.raiz.Visible = true
	self.actual = n
	self:_entradas(p)
	datos = datos or {}
	if nombre == "menu" then
		self:cola(datos.cola or self.ultimaCola or {}, datos.queda, datos.record)
	elseif nombre == "cuenta" then
		self:supervivientes(self.vivos or 1, self.total or 1)
	elseif nombre == "hud" then
		self:visible("silencio_borde", false)
		self:visible("aviso", false)
		self:visible("compas_halo", false)
		for i = 1, 8 do
			self:visible("compas_t" .. i .. "_brillo", false)
		end
		self:dial(0, 0, 90)
		self:supervivientes(self.vivos or 1, self.total or 1)
	elseif nombre == "eliminado" then
		self:texto("eliminado_titulo", CAUSA[datos.causa or ""] or "¡Te enredaste!")
		self:texto("eliminado_sub", string.format("%d saltos · quedan %d de %d", datos.saltos or 0, datos.quedan or 0, datos.total or 0))
		self:texto("espectador_texto", string.format("Mirando desde la grada · quedan %d", datos.quedan or 0))
		self:supervivientes(datos.quedan or 0, datos.total or 0)
	elseif nombre == "resultados" then
		self:_resultados(datos)
	end
end

function U:ocultar(estado)
	local n = real(ESTADO[estado] or estado)
	local p = self.pantallas[n]
	if p then
		p.raiz.Visible = false
	end
	if self.actual == n then
		self.actual = nil
	end
end

function U:cerrarTodo()
	for _, p in pairs(self.pantallas) do
		p.raiz.Visible = false
	end
	self.actual = nil
end

-- LA COLA: las 12 plazas (tú, ocupada, vacía), la cuenta atrás y el récord
function U:cola(lista, queda, record)
	lista = lista or {}
	self.ultimaCola = lista
	local yo = Players.LocalPlayer.UserId
	self:texto("cola_valor", string.format("%d / 12", #lista))
	for i = 1, 12 do
		local j = lista[i]
		self:img("cola_" .. i, not j and C.ColaRanura.vacia or (j.id == yo and C.ColaRanura.tu or C.ColaRanura.ocupada))
		self:texto("cola_" .. i .. "_nombre", j and (j.id == yo and "Tú" or j.nombre or "") or "")
	end
	if queda and #lista > 0 then
		self:texto("espera_texto", "La ronda empieza en")
		self:texto("espera_valor", string.format("0:%02d", math.max(0, math.ceil(queda))))
	else
		self:texto("espera_texto", "Apúntate: con el primero empieza la cuenta")
		self:texto("espera_valor", "")
	end
	if record and (record.saltos or 0) > 0 then
		self:texto("record_valor", string.format("%d saltos · %s", record.saltos, record.nombre or ""))
	else
		self:texto("record_valor", "aún nadie")
	end
end

-- LA BARRA DEL COMPÁS: las 8 cuentas de la frase, las ya pasadas con brillo,
-- el halo y el cursor en la del golpe actual
function U:compas(tipos, activa)
	local o, p = self:_el("compas")
	if not o then
		return
	end
	for i = 1, 8 do
		local t = tipos and tipos[i] or "salto"
		self:img("compas_t" .. i .. "_cuenta", C.Cuentas[t] or "cuenta_salto")
		self:visible("compas_t" .. i .. "_brillo", activa ~= nil and i < activa)
	end
	if not activa then
		return
	end
	local slot = p.base["compas_t" .. activa]
	local halo, cur = p.el.compas_halo, p.el.compas_cursor
	if slot and halo then
		halo.Position = slot.pos
		halo.Visible = true
		imagen(halo, C.Halo[tipos and tipos[activa] or "salto"] or "cuenta_activa")
	end
	if slot and cur and p.base.compas_cursor then
		TweenService:Create(cur, TweenInfo.new(0.12, Enum.EasingStyle.Quad), {
			Position = UDim2.fromOffset(slot.pos.X.Offset, p.base.compas_cursor.pos.Y.Offset),
		}):Play()
	end
	self:anim("compas_t" .. activa .. "_cuenta", "cuenta_entrar")
end

function U:supervivientes(vivos, total)
	self.vivos, self.total = vivos, total
	self:texto("supervivientes_valor", string.format("%d / %d", vivos or 0, total or 0))
	self:anim("supervivientes_valor", "golpe_valor")
	self:vidas(self.nVidas)
end

-- (19/11/2026) tus vidas: debajo de "en pie"; al perder una, la placa tiembla
function U:vidas(n, perdida)
	self.nVidas = n
	if n then
		self:texto("supervivientes_etiqueta", string.format("en pie · %d %s", n, n == 1 and "vida" or "vidas"))
	end
	if perdida then
		self:anim("supervivientes", "aviso_sacudida")
		local o = self:_el("supervivientes")
		if o then
			o.ImageColor3 = Color3.fromRGB(255, 140, 120)
			task.delay(0.5, function()
				o.ImageColor3 = Color3.new(1, 1, 1)
			end)
		end
	end
end

-- EL DIAL: tus saltos, los escalones hasta el próximo tempo (8) y los bpm
function U:dial(saltos, segmentos, bpm)
	self:texto("dial_valor", tostring(saltos or 0))
	for k = 1, 8 do
		local s = self:_el("dial_seg_" .. k)
		if s then
			s.ImageTransparency = (k <= (segmentos or 0)) and 0 or 0.82
		end
	end
	if bpm then
		self:texto("bpm_valor", string.format("%d bpm", math.floor(bpm + 0.5)))
	end
end

-- LOS AVISOS: silencio (cartel rojo y viñeta), doble tiempo y más rápido
function U:aviso(tipo, datos)
	local borde = self:_el("silencio_borde")
	if borde then
		borde.Visible = tipo == "silencio"
		if tipo == "silencio" then
			self:anim("silencio_borde", "pulso_silencio")
		end
	end
	local a = self:_el("aviso")
	if not a then
		return
	end
	if not tipo then
		a.Visible = false
		return
	end
	local claro = tipo ~= "silencio"
	local t = self:_el("aviso_texto")
	if t then
		t:SetAttribute("BTestilo", claro and "tinta" or "crema")
	end
	local sub = self:_el("aviso_sub")
	local subT = sub and sub:FindFirstChild("T")
	if subT then
		subT.TextColor3 = claro and C.Colores.tinta or C.Colores.crema
	end
	if tipo == "silencio" then
		imagen(a, "aviso_silencio")
		self:texto("aviso_texto", "¡Silencio!")
		self:texto("aviso_sub", "no saltes")
	elseif tipo == "doble" then
		imagen(a, "aviso_doble")
		self:texto("aviso_texto", "¡Doble tiempo!")
		self:texto("aviso_sub", "la cuerda pasa dos veces · ¡salto alto!")
	else
		imagen(a, "aviso_doble")
		self:texto("aviso_texto", "¡Más rápido!")
		self:texto("aviso_sub", datos and datos.bpm and string.format("ahora a %d bpm", datos.bpm) or "")
	end
	a.Visible = true
	self:anim("aviso", "caer_cartel")
	local token = {}
	self.avisoToken = token
	if tipo ~= "silencio" then
		task.delay(1.8, function()
			if self.avisoToken == token then
				a.Visible = false
			end
		end)
	end
end

-- LOS RESULTADOS: quién gana, el podio, tu sello y tus números
function U:_resultados(d)
	local yo = d.yo or {}
	local me = Players.LocalPlayer.UserId
	local nombres = d.ganadores or {}
	local total = d.total or (d.clasificacion and #d.clasificacion) or 1
	local titulo
	if total <= 1 then
		titulo = d.nuevoRecord and "¡Nuevo récord!" or "¡Buena ronda!"
	elseif yo.ganador then
		titulo = "¡Último en pie!"
	elseif #nombres > 0 then
		titulo = "¡Gana " .. table.concat(nombres, " y ") .. "!"
	else
		titulo = "¡Fin de la ronda!"
	end
	self:texto("resultado_titulo", titulo)
	local cl = d.clasificacion or {}
	for k = 1, 3 do
		local c = cl[k]
		self:texto("podio_" .. k .. "_nombre", c and (c.id == me and "Tú" or c.nombre or "") or "")
		self:texto("podio_" .. k .. "_saltos", c and string.format("%d saltos", c.saltos or 0) or "")
		self:texto("podio_" .. k .. "_num", c and tostring(k) or "")
	end
	local r = yo.rango or "C"
	self:img("sello", C.Rangos[r] or "sello_gris")
	self:texto("sello_letra", r)
	self:texto("sello_nombre", C.NombreRango[r] or "")
	local est = d.est or {}
	self:texto("fila_1_valor", tostring(yo.saltos or est.saltos or 0))
	self:texto("fila_2_valor", tostring(est.silencios or 0))
	self:texto("fila_3_valor", tostring(est.rachaMax or 0))
	self:texto("fila_4_valor", string.format("%d / %d", yo.puesto or 1, total))
	self:visible("nuevo_record", d.nuevoRecord == true and yo.ganador == true)
	self:texto("premio", (yo.score or 0) > 0 and "" or "Salta más para ganar notas")
end

return U
