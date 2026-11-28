--[[
	DueloUI (28/11/2026): la pantalla del DUELO DE LÍNEAS (paquete del dueño,
	Minijuegos/Duelo/DueloUIConfig). El mismo constructor que CombaUI y
	TamborUI ({t, p, r, id, anim}; r en px 1x de la maqueta, relativo al padre;
	escala con la ventana; en móvil, las pantallas movil_*), con lo del Duelo:

	Lo que pide DueloJuego:
	  ui:mostrar(pantalla, datos)   menu | reglas | cuenta | hud | eliminado | resultados
	  ui:ocultar(estado)
	  ui:cola(lista, queda, bots, cuantos, record)   las 4 plazas, la palanca, la cuenta atrás, el récord
	  ui:tarjetas(lista)            las tarjetas de arriba (nombre, rondas, giros dorados, fuera)
	  ui:cuenta(n)                  3, 2, 1, 0 = ¡ya!
	  ui:pulso(golpe, fase)         el anillo que se cierra hacia el siguiente tiempo
	  ui:giroEncolado(giro, dorado) el chevrón del lado que giras
	  ui:aviso("dorado"|"choque"|"tempo"|"ronda"|nil, datos)
	  ui:ronda(n, total) · ui:tiempo(segundos)
	Y para MinijuegoDuelo: ui:al(id, fn), ui:texto, ui:img, ui:visible, ui:cerrarTodo.
]]
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Carpeta = Modules:WaitForChild("Minijuegos"):WaitForChild("Duelo")
local C = require(Carpeta:WaitForChild("DueloUIConfig"))
local I = require(Carpeta:WaitForChild("IdsDuelo"))
local L = require(Carpeta:WaitForChild("DueloLogica"))
local BT = require(Modules:WaitForChild("KitV4"):WaitForChild("BitmapText"))

local NUNITO = "rbxasset://fonts/families/Nunito.json"
local ESTILO_BT = { crema = "crema", laton = "laton", tinta = "tinta", tinta_suave = "tinta", gris = "crema" }
-- las animaciones que NO se lanzan solas al abrir una pantalla (van con su momento)
local AL_MOMENTO = {
	pulsar = true, golpe_valor = true, contar_puntos = true, cuenta_golpe = true, cerrar_pulso = true,
	empujon = true, destello = true, aviso_sacudida = true, mover_cursor = true, cuenta_entrar = true,
	aparecer_seg = true, pulso_silencio = true,
}

local U = {}
U.__index = U

local function movil()
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

function U.nuevo(gui)
	local self = setmetatable({}, U)
	self.gui = gui
	self.pantallas = {}
	self.botones = {}
	self.beat = 0.6
	self.bpm = L.BPM_INICIO
	self.nombres = {}
	self.capa = Instance.new("Frame")
	self.capa.Name = "DueloUI"
	self.capa.BackgroundTransparency = 1
	self.capa.Size = UDim2.fromScale(1, 1)
	self.capa.ZIndex = 40
	self.capa.Parent = gui
	return self
end

local function real(nombre)
	if movil() and C.Pantallas["movil_" .. nombre] then
		return "movil_" .. nombre
	end
	return nombre
end

local function imagen(obj, png, e)
	obj.Image = I.ui[png] or ""
	local s = I.slice[png]
	if s then
		obj.ScaleType = Enum.ScaleType.Slice
		obj.SliceCenter = Rect.new(s[1], s[2], s[3], s[4])
		obj.SliceScale = (C.SliceScaleExcepciones and C.SliceScaleExcepciones[png]) or C.SliceScale or 0.5
	else
		obj.ScaleType = Enum.ScaleType.Fit
	end
	if e and e.tinte and C.Colores[e.tinte] then
		obj.ImageColor3 = C.Colores[e.tinte]
	elseif e and e.tinte_hex then
		obj.ImageColor3 = Color3.fromHex(e.tinte_hex)
	end
end

function U:_construir(nombre)
	local def = C.Pantallas[nombre]
	assert(def, "DueloUI: no existe la pantalla " .. nombre)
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
			obj.BorderSizePixel = 0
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
		end
	end
	self.pantallas[nombre] = p
	return p
end

function U:_p(nombre)
	return self.pantallas[nombre] or self:_construir(nombre)
end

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

function U:img(id, png, tinte)
	local o = self:_el(id)
	if o and (o:IsA("ImageLabel") or o:IsA("ImageButton")) then
		imagen(o, png)
		if tinte then
			o.ImageColor3 = tinte
		end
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
	local a = C.Anim[clave]
	local base = p.base[id]
	if not (a and base) then
		return
	end
	local dur = a.dur == "beat" and self.beat or (a.dur or 0.25)
	local info = TweenInfo.new(dur, Enum.EasingStyle[a.estilo or "Quad"], Enum.EasingDirection[a.dir or "Out"],
		a.bucle and -1 or 0, (a.vuelta and not a.bucle) and true or (a.bucle and (a.vuelta or a.escala ~= nil)) or false, a.retraso or 0)
	if a.prop == "Position" then
		if a.secuencia_x then
			-- el empujón del chevrón: hacia fuera y de vuelta (signo según el lado)
			local s = datos.signo or 1
			task.spawn(function()
				local paso = dur / #a.secuencia_x
				for _, x in ipairs(a.secuencia_x) do
					TweenService:Create(o, TweenInfo.new(paso, Enum.EasingStyle.Quad), { Position = base.pos + UDim2.fromOffset(x * s, 0) }):Play()
					task.wait(paso)
				end
			end)
			return
		end
		local d = a.desde or { 0, 0 }
		o.Position = base.pos + UDim2.fromOffset(d[1], d[2])
		TweenService:Create(o, info, { Position = base.pos }):Play()
	elseif a.prop == "Size" then
		if a.desde_escala then
			o.Size = escalar(base.size, a.desde_escala)
			TweenService:Create(o, info, { Size = escalar(base.size, a.escala or 1) }):Play()
		elseif a.escala then
			o.Size = base.size
			TweenService:Create(o, info, { Size = escalar(base.size, a.escala) }):Play()
		end
		if a.rot_desde then
			o.Rotation = a.rot_desde
			TweenService:Create(o, info, { Rotation = base.rot or 0 }):Play()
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
		if a.desde_escala then
			o.Size = escalar(base.size, a.desde_escala)
			TweenService:Create(o, info, { Size = escalar(base.size, a.escala or 1) }):Play()
		end
	end
end

function U:_entradas(p)
	for _, e in ipairs(p.def) do
		local o = p.el[e.id]
		local b = p.base[e.id]
		if o and b then
			o.Position = b.pos
			o.Size = b.size
			o.Rotation = b.rot or 0
		end
		if e.anim and not AL_MOMENTO[e.anim] then
			self:anim(e.id, e.anim)
		end
	end
end

--[[
	Las maquetas enseñan cada pantalla en UN momento (3 en la cola, el aviso
	dorado solo en hud_dorado, la tarjeta apagada solo en la 4...). Para el
	juego se completan: el nombre de la 4ª plaza, todo "boton_*" y la palanca
	como botones, el cartel de aviso y el borde de choque en el hud y la capa
	de "fuera" en las 4 tarjetas.
]]
local function completar(nombre, extras)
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
		if e.t == "ImageLabel" and ((e.id:match("^boton_") and not e.id:match("_icono$")) or e.id == "bots") then
			e = table.clone(e)
			e.t = "ImageButton"
		end
		table.insert(nuevo, e)
		local k = e.id:match("^cola_(%d)$")
		if k and not ids["cola_" .. k .. "_nombre"] and ids.cola_1_nombre then
			local m = table.clone(ids.cola_1_nombre)
			m.p, m.id, m.texto, m.color = "cola_" .. k, "cola_" .. k .. "_nombre", "", "crema"
			table.insert(nuevo, m)
		end
	end
	for _, fuente in ipairs(extras or {}) do
		for _, e in ipairs(C.Pantallas[fuente] or {}) do
			if not ids[e.id] and (e.id == "aviso" or e.id == "aviso_texto" or e.id == "aviso_sub") then
				ids[e.id] = e
				table.insert(nuevo, e)
			elseif not ids[e.id] and e.id == "choque_borde" then
				ids[e.id] = e
				table.insert(nuevo, 2, e)
			end
		end
	end
	-- la capa oscura de "fuera" en cada tarjeta (de la plantilla que la tenga)
	local plantilla
	for _, fuente in ipairs({ nombre, (extras or {})[1] or "", (extras or {})[2] or "" }) do
		for _, e in ipairs(C.Pantallas[fuente] or {}) do
			if not plantilla and e.id:match("^jugador_%d_apagado$") then
				plantilla = e
			end
		end
	end
	if plantilla and ids.jugador_1 then
		local con = {}
		for _, e in ipairs(nuevo) do
			con[e.id] = true
		end
		for k = 1, 4 do
			if not con["jugador_" .. k .. "_apagado"] then
				local m = table.clone(plantilla)
				m.p, m.id = "jugador_" .. k, "jugador_" .. k .. "_apagado"
				table.insert(nuevo, m)
			end
		end
	end
	C.Pantallas[nombre] = nuevo
end
completar("menu")
completar("movil_menu")
completar("reglas")
completar("movil_reglas")
completar("cuenta", { "hud_choque" })
completar("movil_cuenta", { "movil_hud_choque" })
completar("hud", { "hud_dorado", "hud_choque" })
completar("movil_hud", { "movil_hud_dorado", "movil_hud_choque" })
completar("eliminado", { "hud_choque" })
completar("movil_eliminado", { "movil_hud_choque" })
completar("resultados")
completar("movil_resultados")

local ESTADO = { juego = "hud" }
local CAUSA = { muro = "¡Contra el muro!", linea = "¡Contra un rastro!", frontal = "¡Choque de frente!" }

local function reloj(s)
	s = math.max(0, math.ceil(s or 0))
	return string.format("%d:%02d", s // 60, s % 60)
end

local function color(slot)
	return Color3.fromHex(L.COLORES[slot] or "B04A3C")
end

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
		self:cola(datos.cola or self.ultimaCola or {}, datos.queda, datos.bots, datos.cuantos, datos.record)
	elseif nombre == "reglas" then
		if movil() then
			self:texto("controles_texto", "toca a la izquierda o a la derecha")
		end
	elseif nombre == "cuenta" then
		self:_comunJuego()
		local r = self.rondaN or 1
		self:visible("aviso", r > 1)
		self:visible("choque_borde", false)
		self:img("aviso", "aviso_dorado")
		self:texto("aviso_texto", "Ronda " .. r)
		self:texto("consejo_texto", movil() and "Toca a un lado para girar" or "A / D o flechas para girar")
		self:visible("cuenta_numero", false)
		self:visible("cuenta_aro", false)
	elseif nombre == "hud" then
		self:_comunJuego()
		self:visible("aviso", false)
		self:visible("choque_borde", false)
	elseif nombre == "eliminado" then
		self:_comunJuego()
		-- (el cartel del centro y el borde rojo son del hud: aquí, fuera)
		self:visible("aviso", false)
		self:visible("choque_borde", false)
		local puesto = datos.puesto or 0
		self:texto("eliminado_titulo", CAUSA[datos.causa or ""] or "¡Fin del trayecto!")
		self:texto("eliminado_sub", string.format("Ronda %d · %dº puesto · %d %s", self.rondaN or 1, puesto,
			datos.dorados or 0, (datos.dorados or 0) == 1 and "giro dorado" or "giros dorados"))
		self:_espectadores()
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

-- lo que comparten las pantallas de la ronda: tarjetas, ronda y tiempo
function U:_comunJuego()
	if self.ultimasTarjetas then
		self:tarjetas(self.ultimasTarjetas)
	end
	self:ronda(self.rondaN or 1, self.rondaTotal or L.RONDAS_MAX)
	self:tiempo(self.restante or L.RONDA_MAX_S)
end

-- LA COLA: las 4 plazas (tú, otro, autómata, libre), la palanca y el récord
function U:cola(lista, queda, bots, cuantos, record)
	lista = lista or {}
	self.ultimaCola = lista
	local yo = Players.LocalPlayer.UserId
	-- con la palanca: quien juega solo tiene "cuantos" autómatas; sin ella, siempre 1 rival
	local nBots = #lista == 1 and (bots ~= false and (cuantos or 1) or 1) or 0
	self:texto("cola_valor", string.format("%d / 4", math.min(4, #lista + nBots)))
	for i = 1, 4 do
		local j = lista[i]
		local esBot = not j and i <= #lista + nBots
		local png = j and (j.id == yo and C.ColaRanura.tu or C.ColaRanura.ocupada) or (esBot and C.ColaRanura.bot or C.ColaRanura.vacia)
		self:img("cola_" .. i, png)
		self:texto("cola_" .. i .. "_nombre", j and (j.id == yo and "Tú" or j.nombre or "") or (esBot and "Autómata" or ""))
		self:visible("cola_" .. i .. "_emblema", j ~= nil or esBot)
	end
	self:img("bots", bots ~= false and C.Palanca.on or C.Palanca.off)
	self:texto("bots_texto", bots ~= false and "Rellenar con autómatas" or "Sin relleno de autómatas")
	self.botsActivo = bots ~= false
	if queda and #lista > 0 then
		self:texto("espera_valor", reloj(queda))
	else
		self:texto("espera_valor", "--")
	end
	if record and (record.puntos or 0) > 0 then
		self:texto("record_valor", string.format("%s · %d puntos", record.nombre or "", record.puntos))
	else
		self:texto("record_valor", "aún nadie")
	end
end

-- LAS TARJETAS de arriba: una por línea, en el orden de la ronda
function U:tarjetas(lista)
	self.ultimasTarjetas = lista
	for k = 1, 4 do
		local j = lista[k]
		self:visible("jugador_" .. k, j ~= nil)
		if j then
			self.nombres[j.slot] = j.yo and "Tú" or j.nombre
			local c = color(j.slot)
			self:texto("jugador_" .. k .. "_nombre", j.yo and "Tú" or j.nombre or "")
			self:img("jugador_" .. k .. "_emblema", C.Emblemas[j.slot] or "emblema_rombo", c)
			self:img("jugador_" .. k .. "_anillo", "anillo_hueco", c)
			self:img("jugador_" .. k .. "_retrato", j.yo and C.ColaRanura.tu or (j.bot and C.ColaRanura.bot or C.ColaRanura.ocupada))
			self:img("jugador_" .. k .. "_pip1", (j.rondas or 0) >= 1 and C.Pips.ganado or C.Pips.vacio)
			self:img("jugador_" .. k .. "_pip2", (j.rondas or 0) >= 2 and C.Pips.ganado or C.Pips.vacio)
			local antes = self["dor" .. k]
			self:texto("jugador_" .. k .. "_dor", tostring(j.dorados or 0))
			if antes and antes ~= (j.dorados or 0) then
				self:anim("jugador_" .. k .. "_dor", "golpe_valor")
			end
			self["dor" .. k] = j.dorados or 0
			self:visible("jugador_" .. k .. "_apagado", j.vivo == false)
		end
	end
	if self.actual and self.actual:match("eliminado$") then
		self:_espectadores()
	end
end

function U:_espectadores()
	local vivos = 0
	for _, j in ipairs(self.ultimasTarjetas or {}) do
		if j.vivo ~= false then
			vivos += 1
		end
	end
	self:texto("espectador_texto", string.format("Mirando desde la grada · %s %d", vivos == 1 and "queda" or "quedan", vivos))
end

-- LA CUENTA ATRÁS: 3, 2, 1, ¡ya!
function U:cuenta(n)
	self:visible("cuenta_numero", true)
	self:visible("cuenta_aro", true)
	self:texto("cuenta_numero", n > 0 and tostring(n) or "¡Ya!")
	self:anim("cuenta_aro", "cuenta_golpe")
	self:anim("cuenta_numero", "cuenta_golpe")
	if n == 0 then
		self:visible("aviso", false)
	end
end

-- EL PULSO: en cada tiempo late; entre tiempos, el aro se cierra hacia el siguiente
function U:pulso(golpe, fase)
	local o, p = self:_el("pulso_aro")
	if not (o and p and p.raiz.Visible) then
		return
	end
	local b = p.base.pulso_aro
	if golpe then
		self:anim("pulso", "golpe_valor")
		local pd = self:_el("pulso_icono")
		if pd then
			pd.ImageColor3 = C.Colores.crema
			task.delay(0.12, function()
				pd.ImageColor3 = C.Colores.laton
			end)
		end
	else
		local k = 1.8 - 0.8 * math.clamp(fase or 0, 0, 1)
		o.Size = escalar(b.size, k)
		o.ImageTransparency = 0.6 * (1 - math.clamp(fase or 0, 0, 1))
	end
end

-- TU GIRO, encolado para el siguiente tiempo: el chevrón de ese lado empuja
function U:giroEncolado(giro, dorado)
	if not giro then
		return
	end
	local id = giro < 0 and "chevron_izq" or "chevron_der"
	self:anim(id, "empujon", { signo = giro < 0 and 1 or -1 })
	local o = self:_el(id)
	if o then
		o.ImageColor3 = dorado and C.Colores.laton or Color3.new(1, 1, 1)
		task.delay(0.25, function()
			o.ImageColor3 = Color3.new(1, 1, 1)
		end)
	end
end

-- LOS AVISOS del centro: giro dorado, más rápido, fin de ronda, choque
function U:aviso(tipo, datos)
	datos = datos or {}
	if tipo == "ronda" and (not self.actual or self.actual:match("eliminado$")) then
		-- el fin de ronda se ve también si ya estabas fuera
		self:mostrar("hud")
	end
	local a = self:_el("aviso")
	if not a then
		return
	end
	if not tipo then
		a.Visible = false
		return
	end
	local claro = tipo ~= "choque"
	local t = self:_el("aviso_texto")
	if t then
		t:SetAttribute("BTestilo", claro and "tinta" or "crema")
	end
	local sub = self:_el("aviso_sub")
	local subT = sub and sub:FindFirstChild("T")
	if subT then
		subT.TextColor3 = claro and C.Colores.tinta or C.Colores.crema
	end
	imagen(a, C.Avisos[tipo] or "aviso_dorado")
	if tipo == "dorado" then
		self:texto("aviso_texto", "¡Giro dorado!")
		self:texto("aviso_sub", string.format("+3 · llevas %d", datos.n or 1))
	elseif tipo == "tempo" then
		self.bpm = datos.b or self.bpm
		self.beat = 60 / math.max(60, self.bpm)
		self:texto("aviso_texto", "¡Más rápido!")
		self:texto("aviso_sub", string.format("ahora a %d bpm", self.bpm))
		self:tiempo(self.restante or 0)
	elseif tipo == "ronda" then
		local nombre = datos.ganador and self.nombres[datos.ganador]
		self:texto("aviso_texto", string.format("Fin de la ronda %d", datos.ronda or self.rondaN or 1))
		self:texto("aviso_sub", nombre == "Tú" and "¡La ganas tú!" or nombre and ("La gana " .. nombre) or "Nadie llega al final")
		self:visible("choque_borde", false)
	elseif tipo == "choque" then
		self:texto("aviso_texto", "¡Choque!")
		self:texto("aviso_sub", datos.texto or "")
		self:visible("choque_borde", true)
		self:anim("choque_borde", "destello")
	end
	a.Visible = true
	self:anim("aviso", tipo == "choque" and "aviso_sacudida" or "caer_cartel")
	local token = {}
	self.avisoToken = token
	task.delay(tipo == "ronda" and 2.4 or 1.6, function()
		if self.avisoToken == token then
			a.Visible = false
		end
	end)
end

function U:ronda(n, total)
	self.rondaN, self.rondaTotal = n, total
	if n == 1 then
		-- partida nueva: el tempo vuelve al principio
		self.bpm = L.BPM_INICIO
		self.beat = 60 / self.bpm
	end
	self:texto("ronda_texto", string.format("Ronda %d / %d", n or 1, total or L.RONDAS_MAX))
end

function U:tiempo(s)
	self.restante = s
	self:texto("ronda_sub", string.format("%s · %d bpm", reloj(s), self.bpm or L.BPM_INICIO))
end

-- LOS RESULTADOS: quién gana, el podio, tu sello y tus números
function U:_resultados(d)
	local yo = d.yo or {}
	local cl = d.clasificacion or {}
	local ganador = cl[1]
	local titulo
	if yo.puesto == 1 then
		titulo = "¡Ganas el duelo!"
	elseif ganador then
		titulo = "¡Gana " .. (ganador.nombre or "?") .. "!"
	else
		titulo = "¡Fin del duelo!"
	end
	self:texto("resultado_titulo", titulo)
	local me = Players.LocalPlayer.UserId
	for k = 1, 3 do
		local c = cl[k]
		self:texto("podio_" .. k .. "_nombre", c and (c.id == me and "Tú" or c.nombre or "") or "")
		self:texto("podio_" .. k .. "_rondas", c and string.format("%d %s", c.rondas or 0, (c.rondas or 0) == 1 and "ronda" or "rondas") or "")
		self:texto("podio_" .. k .. "_num", c and tostring(k) or "")
		self:visible("podio_" .. k .. "_emblema", c ~= nil)
		if c then
			self:img("podio_" .. k .. "_emblema", C.Emblemas[c.slot] or "emblema_rombo", color(c.slot))
		end
	end
	local r = d.rango or "C"
	self:img("sello", C.Rangos[r] or "sello_gris")
	self:texto("sello_letra", r)
	self:texto("sello_nombre", C.NombreRango[r] or "")
	self:texto("fila_1_valor", tostring(yo.rondas or 0))
	self:texto("fila_2_valor", tostring(yo.girosDorados or d.dorados or 0))
	self:texto("fila_3_valor", tostring(yo.notas or 0))
	self:texto("fila_4_valor", tostring(yo.puntos or 0))
	self:texto("premio", "")
end

return U
