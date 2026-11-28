--[[
	CampanasUI (28/11/2026): la pantalla de LA CAMPANERÍA (paquete del dueño,
	Minijuegos/Campanas/CampanasUIConfig). El mismo constructor que OrquestaUI,
	DueloUI y CombaUI ({t, p, r, id, anim}; r en px 1x de la maqueta, relativo al
	padre; escala con la ventana; en móvil, las pantallas movil_*), y además
	"avatar = true": la cara del jugador de esa campana.

	Lo que pide CampanasJuego:
	  ui:mostrar(pantalla, datos)   espera | cuenta | hud | resultados  (y reglas, desde la espera)
	  ui:ocultar(pantalla)
	  ui:campanas(tabla, miCampana) · ui:cuenta(n) · ui:pulso(fuerte, golpe)
	  ui:proxima(dGolpes, sostenida) · ui:juicio(tipo, campana) · ui:sostener(activo)
	  ui:frase(f, estado, armonia) · ui:progreso(frac, restante)
	Y para MinijuegoCampanas: ui:al(id, fn) (botones; "tane_abajo" / "tane_arriba"
	para el botón TAÑE, que se mantiene en las notas largas), ui:texto,
	ui:visible, ui:cerrarTodo, ui:verReglas(), ui:volverEspera().
]]
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Carpeta = Modules:WaitForChild("Minijuegos"):WaitForChild("Campanas")
local C = require(Carpeta:WaitForChild("CampanasUIConfig"))
local I = require(Carpeta:WaitForChild("IdsCampanas"))
local L = require(Carpeta:WaitForChild("CampanasLogica"))
local BT = require(Modules:WaitForChild("KitV4"):WaitForChild("BitmapText"))

local NUNITO = "rbxasset://fonts/families/Nunito.json"
local ESTILO_BT = { crema = "crema", laton = "laton", tinta = "tinta", tinta_suave = "tinta", gris = "crema" }
-- las animaciones que NO se lanzan solas al abrir una pantalla (van con su momento)
local AL_MOMENTO = {
	pulsar = true, golpe_valor = true, contar_puntos = true, cuenta_golpe = true, cerrar_pulso = true,
	destello = true, aviso_sacudida = true, mover_cursor = true, cuenta_entrar = true, latido = true,
	aparecer_seg = true, pulso_silencio = true, balanceo = true, caer_cartel = true,
}
local N = L.N_CAMPANAS or 6
local NOTA = { "Do", "Re", "Mi", "Sol", "La", "Do agudo" }
local MAX_FRASES = 12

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
	self.bpm = 100
	self.capa = Instance.new("Frame")
	self.capa.Name = "CampanasUI"
	self.capa.BackgroundTransparency = 1
	self.capa.Size = UDim2.fromScale(1, 1)
	self.capa.ZIndex = 40
	self.capa.Parent = gui
	self.caras = {}
	self.tabla = { 0, 0, 0, 0, 0, 0 }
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
	assert(def, "CampanasUI: no existe la pantalla " .. nombre)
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
			if e.avatar then
				obj:SetAttribute("Avatar", true)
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
		if e.t == "ImageButton" and e.id == "tane" then
			-- TAÑE se mantiene en las notas largas: abajo = tañer, arriba = soltar
			obj.InputBegan:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
					local fn = self.botones.tane_abajo
					if fn then
						fn()
					end
				end
			end)
			obj.InputEnded:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
					local fn = self.botones.tane_arriba
					if fn then
						fn()
					end
				end
			end)
		elseif e.t == "ImageButton" then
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

function U:anim(id, clave)
	local o, p = self:_el(id)
	if not o then
		return
	end
	local a = C.Anim[clave]
	local base = p.base[id]
	if not (a and base) then
		return
	end
	local dur = a.dur == "beat" and self.beat or a.dur == "lead" and self.beat * 3 or (a.dur or 0.25)
	local info = TweenInfo.new(dur, Enum.EasingStyle[a.estilo or "Quad"], Enum.EasingDirection[a.dir or "Out"],
		a.bucle and -1 or 0, (a.vuelta and not a.bucle) and true or (a.bucle and (a.vuelta or a.escala ~= nil)) or false, a.retraso or 0)
	if a.prop == "Position" then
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
		elseif a.desde and a.hasta and a.rebote then
			-- el balanceo de la campana que suena: a un lado, al otro, y quieta
			task.spawn(function()
				local paso = dur / 3
				for _, g in ipairs({ a.desde, a.hasta, 0 }) do
					TweenService:Create(o, TweenInfo.new(paso, Enum.EasingStyle.Sine), { Rotation = g }):Play()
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
	Las maquetas enseñan cada pantalla en UN momento (3 campaneros, frase 3
	rota, el aviso de "frase perfecta"...). Para el juego se completan: la cara
	en TODOS los retratos (la maqueta solo la pone en los de personas), el TAÑE
	como botón, hasta 12 marcas de frase (la Tarantela tiene 12), y en el HUD el
	cartel del centro, el borde rojo de fallo y la barra de nota larga (de las
	maquetas hud_perfecto, hud_fallo y hud_sostener; escondidos).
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
	local avatarT
	for _, e in ipairs(def) do
		if e.avatar then
			avatarT = e
			break
		end
	end
	local nuevo, puestos = {}, {}
	local function meter(e)
		if not puestos[e.id] then
			puestos[e.id] = true
			table.insert(nuevo, e)
		end
	end
	for _, e in ipairs(def) do
		if e.id == "tane" and e.t == "ImageLabel" and ids.campanario then
			e = table.clone(e)
			e.t = "ImageButton"
		end
		meter(e)
		-- la cara en todos los retratos
		local k = e.id:match("^plaza_(%d)_retrato$") or e.id:match("^retrato_(%d)$")
		if k and avatarT then
			local aid = "plaza_" .. k .. "_avatar"
			if e.id:match("^retrato_") then
				aid = "retrato_" .. k .. "_avatar"
			end
			if not ids[aid] then
				local m = table.clone(avatarT)
				m.p, m.id = e.id, aid
				meter(m)
			end
		end
		-- las marcas de frase 11 y 12
		if e.id == "frase_10" then
			for f = 11, MAX_FRASES do
				if not ids["frase_" .. f] then
					local m = table.clone(e)
					m.id = "frase_" .. f
					m.r = { x = e.r.x + (f - 10) * 40, y = e.r.y, w = e.r.w, h = e.r.h }
					meter(m)
				end
			end
		end
	end
	for _, f in ipairs(extras or {}) do
		for _, e in ipairs(C.Pantallas[f] or {}) do
			if not puestos[e.id] and (e.id == "aviso" or e.id == "aviso_texto" or e.id == "aviso_sub"
				or e.id:match("^sostener")) then
				meter(e)
			elseif not puestos[e.id] and e.id == "fallo_borde" then
				puestos[e.id] = true
				table.insert(nuevo, 2, e)
			end
		end
	end
	C.Pantallas[nombre] = nuevo
end
for _, pre in ipairs({ "", "movil_" }) do
	completar(pre .. "espera")
	completar(pre .. "reglas")
	completar(pre .. "cuenta")
	completar(pre .. "hud", { pre .. "hud_perfecto", pre .. "hud_fallo", pre .. "hud_sostener" })
	completar(pre .. "resultados")
end

local function reloj(s)
	s = math.max(0, math.ceil(s or 0))
	return string.format("%d:%02d", s // 60, s % 60)
end

-- la canción que suena o que toca hoy
function U:_cancion(d)
	local id = (d and d.id) or self.cancionId or L.cancionDelDia(workspace:GetServerTimeNow())
	local cn = L.CANCIONES[id] or L.CANCIONES[1]
	self.cancionId = cn.id
	self.bpm = cn.bpm
	self.beat = 60 / cn.bpm
	local P = L.partitura(cn.id)
	self.nFrases = P.frases
	return cn, P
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
	if self.cEspera and nombre ~= "espera" and nombre ~= "reglas" then
		self.cEspera:Disconnect()
		self.cEspera = nil
	end
	if nombre == "espera" then
		self.datosEspera = datos
		local cn, P = self:_cancion(datos.cancion)
		self:texto("cancion_hoy", string.format("Hoy: %s · %d bpm · %d s", cn.nombre, cn.bpm, math.floor(P.duracion + 0.5)))
		self:campanas(datos.campanas or self.tabla, datos.miCampana)
		if not self.cEspera then
			self.cEspera = RunService.Heartbeat:Connect(function()
				local d = self.datosEspera
				if d and d.hasta then
					self:texto("espera_tiempo", reloj(d.hasta - workspace:GetServerTimeNow()))
				end
			end)
		end
	elseif nombre == "reglas" then
		if movil() then
			self:texto("controles_texto", "o toca la mitad de abajo de la pantalla")
		end
	elseif nombre == "cuenta" then
		local cn = self:_cancion()
		self:texto("cancion_nombre", cn.nombre)
		self:texto("cancion_sub", string.format("%d bpm", cn.bpm))
		self:visible("cuenta_numero", false)
		self:visible("tecla_espacio", not movil())
		self:visible("tecla_otro", not movil())
		local mia = self.mia
		self:texto("consejo_texto", mia and string.format("Tu campana: %s · toca cuando la luz llegue abajo", NOTA[mia]) or "")
		if mia then
			self:img("tane", C.Tane.reposo)
		end
	elseif nombre == "hud" then
		local cn = self:_cancion()
		self:texto("cancion_nombre", cn.nombre)
		self:visible("aviso", false)
		self:visible("fallo_borde", false)
		self:visible("sostener", false)
		self:visible("proxima_anillo", false)
		self:visible("tecla_espacio", not movil())
		self:visible("tecla_otro", not movil())
		self:img("tane", C.Tane.reposo)
		for f = 1, MAX_FRASES do
			self:visible("frase_" .. f, f <= (self.nFrases or 10))
			self:img("frase_" .. f, C.Frase.pendiente)
		end
		self:_armonia(0)
		self.mis = { aciertos = 0, total = 0 }
		self:texto("precision_valor", "0 %")
		self:campanas(self.tabla, self.mia)
		local mia = self.mia
		local anillo = self:_el("proxima_anillo")
		if anillo and mia and C.Campanas[mia] then
			anillo.ImageColor3 = C.Campanas[mia].color
		end
	elseif nombre == "resultados" then
		self:_resultados(datos)
	end
end

function U:ocultar(estado)
	local n = real(estado)
	local p = self.pantallas[n]
	if p then
		p.raiz.Visible = false
	end
	if self.actual == n then
		self.actual = nil
	end
	if estado == "espera" then
		-- (y las reglas, si estaban abiertas encima)
		local r = self.pantallas[real("reglas")]
		if r then
			r.raiz.Visible = false
		end
		if self.cEspera then
			self.cEspera:Disconnect()
			self.cEspera = nil
		end
	end
end

function U:cerrarTodo()
	for _, p in pairs(self.pantallas) do
		p.raiz.Visible = false
	end
	self.actual = nil
	if self.cEspera then
		self.cEspera:Disconnect()
		self.cEspera = nil
	end
end

-- "¿Cómo se tañe?" desde la espera, y de vuelta
function U:verReglas()
	self:mostrar("reglas")
end
function U:volverEspera()
	if self.datosEspera then
		self:mostrar("espera", self.datosEspera)
	end
end

-- la cara de un jugador (o el icono, si es el autómata o está libre)
function U:_cara(id, uid)
	local o = self:_el(id)
	if not o then
		return
	end
	if not uid or uid == 0 then
		o.Visible = false
		return
	end
	o.Visible = true
	o.ImageColor3 = Color3.new(1, 1, 1)
	o.ScaleType = Enum.ScaleType.Crop
	local ya = self.caras[uid]
	if ya then
		o.Image = ya
		return
	end
	task.spawn(function()
		local ok, img = pcall(function()
			return Players:GetUserThumbnailAsync(uid, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
		end)
		if ok and img then
			self.caras[uid] = img
			o.Image = img
		end
	end)
end

-- QUIÉN TOCA CADA CAMPANA: en la espera (plazas) y en el HUD (campanario)
function U:campanas(tabla, mia)
	self.tabla = tabla or self.tabla
	self.mia = mia
	local yo = Players.LocalPlayer.UserId
	local humanos = 0
	for c = 1, N do
		local uid = self.tabla[c] or 0
		if uid ~= 0 then
			humanos += 1
		end
		local campana = C.Campanas[c]
		local estado = (c == mia) and C.EstadoCampana.mia or C.EstadoCampana.reposo
		local retrato = uid == 0 and C.Retrato.automata or (uid == yo and C.Retrato.yo or C.Retrato.humano)
		local nombre = "Autómata"
		if uid == yo then
			nombre = "Tú"
		elseif uid ~= 0 then
			local pl = Players:GetPlayerByUserId(uid)
			nombre = pl and pl.DisplayName or "Campanero"
		end
		-- la espera
		self:img("plaza_" .. c, campana.png .. estado)
		self:texto("plaza_" .. c .. "_nota", NOTA[c])
		self:img("plaza_" .. c .. "_retrato", retrato)
		self:texto("plaza_" .. c .. "_nombre", nombre)
		-- (la maqueta pinta en latón el nombre de "Tú": solo el tuyo se destaca)
		local nl = self:_el("plaza_" .. c .. "_nombre")
		local nt = nl and nl:FindFirstChild("T")
		if nt then
			nt.TextColor3 = uid == yo and C.Colores.laton or C.Colores.crema
		end
		self:_cara("plaza_" .. c .. "_avatar", uid)
		-- el HUD
		self:img("campana_" .. c, campana.png .. estado)
		self:texto("campana_" .. c .. "_nota", NOTA[c])
		self:img("retrato_" .. c, retrato)
		self:_cara("retrato_" .. c .. "_avatar", uid)
		-- los resultados
		self:img("coro_" .. c, campana.png .. ((c == mia) and C.EstadoCampana.mia or C.EstadoCampana.toca))
	end
	self.humanos = humanos
	self:texto("espera_titulo", string.format("Cada círculo es una campana · %d %s · el autómata toca el resto",
		humanos, humanos == 1 and "campanero" or "campaneros"))
end

-- LA CUENTA: 4, 3, 2, 1 al tempo; 0 = ¡ya!
function U:cuenta(n)
	self:visible("cuenta_numero", true)
	self:texto("cuenta_numero", n > 0 and tostring(n) or "¡Ya!")
	self:anim("cuenta_campana", "cuenta_golpe")
	self:anim("cuenta_destello", "destello")
end

-- EL PULSO: la campanita del HUD late en cada tiempo (más en el primero)
function U:pulso(fuerte)
	self:anim("pulso", fuerte and "golpe_valor" or "pulsar")
	self:anim("pulso_aro", "destello")
end

-- MI PRÓXIMA NOTA: el anillo se cierra sobre el TAÑE en los últimos tiempos
function U:proxima(d, sostenida)
	local anillo, p = self:_el("proxima_anillo")
	if not anillo then
		return
	end
	local lead = 3
	if not d or d > lead or d < -0.3 then
		anillo.Visible = false
		if not self.pulsado then
			self:img("tane", C.Tane.reposo)
		end
		return
	end
	anillo.Visible = true
	local base = p.base.proxima_anillo
	local k = 1 + math.max(0, d) / lead
	anillo.Size = escalar(base.size, k)
	anillo.ImageTransparency = math.clamp(d / lead, 0, 0.7)
	if not self.pulsado then
		self:img("tane", d < 0.6 and C.Tane.aviso or C.Tane.reposo)
	end
	self.proxSostenida = sostenida
end

-- EL TAÑE pulsado (lo pinta el controlador al apretar y soltar)
function U:pulsar(on)
	self.pulsado = on
	self:img("tane", on and C.Tane.pulsado or C.Tane.reposo)
end

-- texto flotante sobre el TAÑE (bien, justo, sostenida...)
function U:_flotante(texto, color)
	local tane, p = self:_el("tane")
	if not tane then
		return
	end
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.FontFace = Font.new(NUNITO, Enum.FontWeight.ExtraBold)
	t.TextSize = 34
	t.TextColor3 = color or C.Colores.crema
	t.TextStrokeTransparency = 0.35
	t.TextStrokeColor3 = C.Colores.tinta
	t.Text = texto
	t.AnchorPoint = Vector2.new(0.5, 0.5)
	t.Size = UDim2.fromOffset(360, 50)
	local b = p.base.tane
	t.Position = b.pos - UDim2.fromOffset(0, b.size.Y.Offset * 0.62)
	t.ZIndex = 60
	t.Parent = tane.Parent
	TweenService:Create(t, TweenInfo.new(0.7, Enum.EasingStyle.Quad), {
		Position = t.Position - UDim2.fromOffset(0, 60), TextTransparency = 1, TextStrokeTransparency = 1,
	}):Play()
	task.delay(0.75, function()
		t:Destroy()
	end)
end

function U:_aviso(png, texto, colorTexto)
	local a = self:_el("aviso")
	if not a then
		return
	end
	imagen(a, png)
	self:texto("aviso_texto", texto)
	local tt = self:_el("aviso_texto")
	if tt then
		tt:SetAttribute("BTestilo", colorTexto or "tinta")
	end
	self:texto("aviso_texto", texto)
	self:texto("aviso_sub", "")
	a.Visible = true
	self:anim("aviso", png == C.Juicios.fallo and "aviso_sacudida" or "caer_cartel")
	local token = {}
	self.avisoToken = token
	task.delay(1.1, function()
		if self.avisoToken == token then
			a.Visible = false
		end
	end)
end

-- EL JUICIO de un tañido (la campana del HUD se balancea; las mías, con aviso)
function U:juicio(tipo, campana)
	if campana and (tipo == "perfecto" or tipo == "bien" or tipo == "justo") then
		local c = C.Campanas[campana]
		if c then
			self:img("campana_" .. campana, c.png .. (campana == self.mia and C.EstadoCampana.mia or C.EstadoCampana.toca))
			self:anim("campana_" .. campana, "balanceo")
			local mia = self.mia
			task.delay(0.35, function()
				self:img("campana_" .. campana, c.png .. (campana == mia and C.EstadoCampana.mia or C.EstadoCampana.reposo))
			end)
		end
	end
	if campana ~= self.mia then
		return
	end
	local mis = self.mis
	if mis and (tipo == "perfecto" or tipo == "bien" or tipo == "justo" or tipo == "fallo") then
		mis.total += 1
		if tipo ~= "fallo" then
			mis.aciertos += 1
		end
		self:texto("precision_valor", string.format("%d %%", math.floor(mis.aciertos / mis.total * 100 + 0.5)))
		self:anim("precision_valor", "golpe_valor")
	end
	if tipo == "perfecto" then
		self:_flotante(C.TextoJuicio.perfecto, C.Colores.laton)
	elseif tipo == "bien" or tipo == "justo" then
		self:_flotante(C.TextoJuicio[tipo], C.Colores.crema)
	elseif tipo == "fallo" then
		self:_aviso(C.Juicios.fallo, C.TextoJuicio.fallo, "crema")
		local borde = self:_el("fallo_borde")
		if borde then
			borde.Visible = true
			self:anim("fallo_borde", "destello")
			task.delay(0.6, function()
				borde.Visible = false
			end)
		end
	elseif tipo == "sostenida" or tipo == "soltada" then
		self:_flotante(C.TextoJuicio[tipo], tipo == "sostenida" and C.Colores.laton or C.Colores.gris)
	end
end

-- LA NOTA LARGA: la barra mientras se mantiene
function U:sostener(activo)
	local s = self:_el("sostener")
	if not s then
		return
	end
	s.Visible = activo
	if activo then
		self:texto("sostener_texto", string.format("¡Mantén… %s largo!", NOTA[self.mia or 1]))
		local rel, p = self:_el("sostener_relleno")
		if rel then
			local b = p.base.sostener_relleno
			rel.Size = UDim2.fromOffset(0, b.size.Y.Offset)
			rel.Position = b.pos - UDim2.fromOffset(b.size.X.Offset / 2, 0)
			TweenService:Create(rel, TweenInfo.new(self.beat * 2, Enum.EasingStyle.Linear), { Size = b.size, Position = b.pos }):Play()
		end
	end
end

function U:_armonia(frac)
	local rel, p = self:_el("armonia_relleno")
	if rel then
		local b = p.base.armonia_relleno
		local w = math.max(1, b.size.X.Offset * math.clamp(frac, 0, 1))
		rel.Size = UDim2.fromOffset(w, b.size.Y.Offset)
		rel.Position = b.pos - UDim2.fromOffset((b.size.X.Offset - w) / 2, 0)
		rel.Visible = frac > 0
	end
	self:texto("armonia_titulo", string.format("Armonía %d %%", math.floor(frac * 100 + 0.5)))
end

-- UNA FRASE: perfecta (repica la mayor) o rota
function U:frase(f, estado, armonia)
	self:img("frase_" .. f, estado == "perfecta" and C.Frase.perfecta or C.Frase.rota)
	self:anim("frase_" .. f, "golpe_valor")
	self:_armonia(armonia or 0)
	if estado == "perfecta" then
		self:_aviso(C.Juicios.perfecto, "¡Frase perfecta!", "tinta")
	end
end

-- EL PROGRESO: el badajo recorre la soga
function U:progreso(frac, restante)
	local bad, p = self:_el("progreso_badajo")
	local soga = self:_el("progreso")
	if bad and soga then
		local b = p.base.progreso_badajo
		local w = soga.Size.X.Offset
		bad.Position = UDim2.fromOffset(w * frac, b.pos.Y.Offset)
	end
	self:texto("cancion_sub", string.format("quedan %s · %d bpm", reloj(restante), self.bpm or 0))
end

-- LOS RESULTADOS
local TITULO = { Repique = "¡Repique completo!", Aplausos = "¡Buen coro!", Silencio = "Silencio en la torre" }
function U:_resultados(d)
	local rango = d.rango or "Aplausos"
	local cn, P = self:_cancion(d.cancion)
	self:texto("resultado_titulo", TITULO[rango] or "¡Fin de la canción!")
	local h = d.humanos or self.humanos or 1
	self:texto("resultado_cancion", string.format("%s · %d %s + autómata", cn.nombre, h, h == 1 and "campanero" or "campaneros"))
	self:img("sello", C.Rangos[rango] or "sello_gris")
	self:texto("sello_texto", rango)
	self:texto("sello_nombre", string.format("%d %% del coro", math.floor((d.precisionEquipo or d.precision or 0) * 100 + 0.5)))
	local mia = d.miCampana or self.mia or 1
	self:texto("fila_1_nombre", "Mi precisión · " .. NOTA[mia])
	self:texto("fila_1_valor", string.format("%d %%", math.floor((d.precision or 0) * 100 + 0.5)))
	local nf = P.frases
	self:texto("fila_2_valor", string.format("%d / %d", math.floor((d.armonia or 0) * nf + 0.5), nf))
	local mias = P.porCampana[mia] or {}
	local largas = 0
	for _, n in ipairs(mias) do
		if n.sostenida then
			largas += 1
		end
	end
	local cuenta = d.cuenta or {}
	self:texto("fila_3_valor", string.format("%d / %d", cuenta.perfecto or 0, #mias))
	self:texto("fila_4_valor", string.format("%d / %d", cuenta.sostenida or 0, largas))
	self:campanas(self.tabla, mia)
	self:texto("premio", (d.score or 0) > 0 and "" or "Toca más notas para ganar notas")
	self:anim("sello", "sello_golpe")
end

return U
