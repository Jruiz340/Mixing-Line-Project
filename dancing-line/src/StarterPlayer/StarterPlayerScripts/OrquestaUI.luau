--[[
	OrquestaUI (28/11/2026): la pantalla de LA ORQUESTA DEL GRANERO (paquete del
	dueño, Minijuegos/Orquesta/OrquestaUIConfig). El mismo constructor que
	DueloUI y CombaUI ({t, p, r, id, anim}; r en px 1x de la maqueta, relativo al
	padre; escala con la ventana; en móvil, las pantallas movil_*), y además
	"viewport = especie": un retrato 3D del animal del parque (ConstruirAnimal).

	Lo que pide OrquestaJuego:
	  ui:mostrar(pantalla, datos)   menu | reglas | cuenta | hud | publico | resultados
	  ui:ocultar(pantalla)
	  ui:cuenta(n) · ui:pulso(fuerte, golpe) · ui:aviso(sec) · ui:juicio(tipo, sec)
	  ui:armonia(cadena, nivel) · ui:ovacion(frac, llena) · ui:progreso(frac, restante)
	  ui:palmada(buena) · ui:director(nombre)
	Y para MinijuegoOrquesta: ui:al(id, fn), ui:texto, ui:img, ui:visible, ui:cerrarTodo,
	ui.alElegir(sec, especie) (el menú de músicos) y ui.puntosDe() (los puntos del director).
]]
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Carpeta = Modules:WaitForChild("Minijuegos"):WaitForChild("Orquesta")
local C = require(Carpeta:WaitForChild("OrquestaUIConfig"))
local I = require(Carpeta:WaitForChild("IdsOrquesta"))
local L = require(Carpeta:WaitForChild("OrquestaLogica"))
local BT = require(Modules:WaitForChild("KitV4"):WaitForChild("BitmapText"))
local CA = require(Modules:WaitForChild("Animales"):WaitForChild("ConstruirAnimal"))

local NUNITO = "rbxasset://fonts/families/Nunito.json"
local ESTILO_BT = { crema = "crema", laton = "laton", tinta = "tinta", tinta_suave = "tinta", gris = "crema" }
-- las animaciones que NO se lanzan solas al abrir una pantalla (van con su momento)
local AL_MOMENTO = {
	pulsar = true, golpe_valor = true, contar_puntos = true, cuenta_golpe = true, cerrar_pulso = true,
	empujon = true, destello = true, aviso_sacudida = true, mover_cursor = true, cuenta_entrar = true,
	aparecer_seg = true, pulso_silencio = true,
}
-- los músicos, en plural (el menú dice "Ranas", "Vacas"...)
local PLURAL = {
	rana = "Ranas", gallina = "Gallinas", vaca = "Vacas", pato = "Patos", cerdo = "Cerdos", oveja = "Ovejas",
	loro = "Loros", cabra = "Cabras", perro = "Perros", gato = "Gatos", elefante = "Elefantes", pinguino = "Pingüinos",
}
local SINGULAR = {
	rana = "Rana", gallina = "Gallina", vaca = "Vaca", pato = "Pato", cerdo = "Cerdo", oveja = "Oveja",
	loro = "Loro", cabra = "Cabra", perro = "Perro", gato = "Gato", elefante = "Elefante", pinguino = "Pingüino",
}
local SEC_ID = { Izq = "izq", Arr = "arr", Der = "der", Aba = "aba" }
local MULT = { [0] = "x1", "x1,25", "x1,5", "x1,75", "x2" }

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
	self.beat = 60 / 104
	self.bpm = 104
	self.secSel = "Izq"
	self.capa = Instance.new("Frame")
	self.capa.Name = "OrquestaUI"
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
	assert(def, "OrquestaUI: no existe la pantalla " .. nombre)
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
		elseif e.viewport then
			obj = self:_viewport(e.viewport)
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


-- EL RETRATO 3D de un animal del parque (ViewportFrame), mirando a cámara
function U:_viewport(especie)
	local vp = Instance.new("ViewportFrame")
	vp.BackgroundTransparency = 1
	vp.Ambient = Color3.fromRGB(170, 160, 150)
	vp.LightColor = Color3.fromRGB(255, 244, 225)
	vp.LightDirection = Vector3.new(-0.4, -1, -0.6)
	self:_ponerAnimal(vp, especie)
	return vp
end

function U:_ponerAnimal(vp, especie)
	if vp:GetAttribute("Especie") == especie then
		return
	end
	vp:SetAttribute("Especie", especie)
	vp:ClearAllChildren()
	local cam = Instance.new("Camera")
	cam.FieldOfView = 30
	cam.Parent = vp
	vp.CurrentCamera = cam
	local ok, modelo = pcall(function()
		return CA.construir(especie, CFrame.new(), vp)
	end)
	if not ok or not modelo then
		return
	end
	local cf, tam = modelo:GetBoundingBox()
	local radio = math.max(tam.X, tam.Y, tam.Z) * 0.5
	local dist = radio / math.tan(math.rad(cam.FieldOfView / 2)) * 1.15
	-- los animales miran a -Z (LookVector): la cámara, delante y un poco arriba
	local ojo = cf.Position + Vector3.new(dist * 0.35, radio * 0.45, -dist)
	cam.CFrame = CFrame.lookAt(ojo, cf.Position)
end

function U:retrato(id, especie)
	local o = self:_el(id)
	if o and o:IsA("ViewportFrame") then
		self:_ponerAnimal(o, especie)
	end
end

--[[
	Las maquetas enseñan cada pantalla en UN momento (aviso en la flecha de
	arriba, destello en la de la derecha...). Para el juego se completan: las
	secciones, los músicos, las flechas y las PALMAS como botones; en el HUD, el
	anillo de aviso y el destello en las 4 flechas, el cartel del centro y el
	borde rojo; en el menú, el retrato y el "N Bravos" en las 7 ranuras.
]]
local REQ_Y = 92 -- el "en uso" / "N Bravos", al pie de la ranura del músico
local function completar(nombre, extras)
	local def = C.Pantallas[nombre]
	if not def then
		return
	end
	local ids = {}
	for _, e in ipairs(def) do
		ids[e.id] = e
	end
	local fuentes = { def }
	for _, f in ipairs(extras or {}) do
		table.insert(fuentes, C.Pantallas[f] or {})
	end
	local function plantilla(patron)
		for _, lista in ipairs(fuentes) do
			for _, e in ipairs(lista) do
				if e.id:match(patron) then
					return e
				end
			end
		end
	end
	local avisoT = plantilla("^flecha_%a+_aviso$")
	local destT = plantilla("^flecha_%a+_destello$")
	local retratoT = plantilla("^musico_%d_retrato$")
	local reqT = plantilla("^musico_%d_req$")
	local nuevo = {}
	local puestos = {}
	local function meter(e)
		if not puestos[e.id] then
			puestos[e.id] = true
			table.insert(nuevo, e)
		end
	end
	for _, e in ipairs(def) do
		local boton = e.t == "ImageLabel" and ((e.id:match("^boton_") and not e.id:match("_icono$"))
			or e.id:match("^seccion_%a%a%a$") or e.id:match("^musico_%d$") or e.id:match("^flecha_%a%a%a$") or e.id == "palmas")
		if boton then
			e = table.clone(e)
			e.t = "ImageButton"
		end
		-- la flecha de la maqueta que estaba "avisando" vuelve a reposo
		local sec = e.id:match("^flecha_(%a%a%a)$")
		if sec and e.png then
			e = table.clone(e)
			e.png = "flecha_" .. sec .. "_reposo"
		end
		-- (28/11/2026) en la maqueta, el "en uso" / "N Bravos" de debajo de cada
		-- músico quedaba medio tapado por los botones: sube al pie de la ranura,
		-- y los dos botones bajan un poco
		if e.id:match("^musico_%d_req$") then
			e = table.clone(e)
			e.r = { x = e.r.x, y = REQ_Y, w = e.r.w, h = e.r.h }
		elseif (e.id == "boton_reglas" or e.id == "boton_dirigir") and ids.musico_1 then
			e = table.clone(e)
			e.r = { x = e.r.x, y = e.r.y + 12, w = e.r.w, h = e.r.h }
		end
		if not (e.id:match("^flecha_%a+_aviso$") or e.id:match("^flecha_%a+_destello$")) then
			meter(e)
		end
		if sec and ids.armonia then
			-- (solo en el HUD del director) anillo de aviso y destello en cada flecha
			if avisoT then
				local a = table.clone(avisoT)
				a.p, a.id = e.id, e.id .. "_aviso"
				a.r = { x = -13.5, y = -13.5, w = e.r.w + 27, h = e.r.h + 27 }
				local hex = C.Secciones[sec:sub(1, 1):upper() .. sec:sub(2)]
				a.tinte_hex = hex and ("#" .. hex.color:ToHex()) or a.tinte_hex
				meter(a)
			end
			if destT then
				local d = table.clone(destT)
				d.p, d.id = e.id, e.id .. "_destello"
				meter(d)
			end
		end
		local k = e.id:match("^musico_(%d)$")
		if k then
			if retratoT and not ids["musico_" .. k .. "_retrato"] then
				local m = table.clone(retratoT)
				m.p, m.id = e.id, "musico_" .. k .. "_retrato"
				meter(m)
			end
			if reqT and not ids["musico_" .. k .. "_req"] then
				local m = table.clone(reqT)
				m.p, m.id, m.texto = e.id, "musico_" .. k .. "_req", ""
				m.r = { x = reqT.r.x, y = REQ_Y, w = reqT.r.w, h = reqT.r.h }
				meter(m)
			end
		end
	end
	for i = 2, #fuentes do
		for _, e in ipairs(fuentes[i]) do
			if not puestos[e.id] and (e.id == "aviso" or e.id == "aviso_texto" or e.id == "aviso_sub") then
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
	completar(pre .. "menu")
	completar(pre .. "reglas")
	completar(pre .. "cuenta")
	completar(pre .. "hud", { pre .. "hud_perfecto", pre .. "hud_fallo" })
	completar(pre .. "publico")
	completar(pre .. "resultados")
end

local function reloj(s)
	s = math.max(0, math.ceil(s or 0))
	return string.format("%d:%02d", s // 60, s % 60)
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
	if self.cMenu and nombre ~= "menu" then
		self.cMenu:Disconnect()
		self.cMenu = nil
	end
	if nombre == "menu" then
		self:_menu(datos)
	elseif nombre == "reglas" then
		if movil() then
			self:texto("controles_texto", "o desliza hacia la sección")
		end
	elseif nombre == "cuenta" then
		self:_pieza()
		self:texto("consejo_texto", movil() and "Desliza hacia la sección que avisa" or "W A S D o flechas hacia la sección que avisa")
		self:visible("cuenta_numero", false)
		self:visible("cuenta_aro", false)
		self:_flechasReposo()
	elseif nombre == "hud" then
		self:_pieza()
		self:visible("aviso", false)
		self:visible("fallo_borde", false)
		self:_flechasReposo()
		self:armonia(0, 0)
		self:texto("puntos_valor", "0")
		self:ovacion(self.ovFrac or 0, self.ovLlena)
	elseif nombre == "publico" then
		self:_pieza()
		self:visible("palmas_bien", false)
		self:visible("tecla_c", not movil())
		self:img("palmas", C.Palmas.reposo)
		self:director(self.nombreDirector)
		self:ovacion(self.ovFrac or 0, self.ovLlena)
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
	if estado == "menu" and self.cMenu then
		self.cMenu:Disconnect()
		self.cMenu = nil
	end
end

function U:cerrarTodo()
	for _, p in pairs(self.pantallas) do
		p.raiz.Visible = false
	end
	self.actual = nil
	if self.cMenu then
		self.cMenu:Disconnect()
		self.cMenu = nil
	end
end

-- EL MENÚ DEL ATRIL: la pieza de hoy, las 4 secciones y los músicos
function U:_menu(d)
	self.datosMenu = d
	self.bravos = d.bravos or 0
	local pz = d.pieza or {}
	self.pieza = pz
	if pz.bpm then
		self.bpm = pz.bpm
		self.beat = 60 / pz.bpm
	end
	local dur = pz.id and L.partitura(pz.id).duracion or 75
	self:texto("pieza_hoy", string.format("Pieza de hoy: %s · %d bpm · %d s", pz.nombre or "", pz.bpm or 0, math.floor(dur + 0.5)))
	self:texto("musicos_titulo", string.format("Músicos (toca una sección y luego un animal) · Bravos: %d", self.bravos))
	self:_pintarMenu()
	if not self.cMenu and d.menuHasta then
		self.cMenu = RunService.Heartbeat:Connect(function()
			self:texto("menu_tiempo", reloj(d.menuHasta - workspace:GetServerTimeNow()))
		end)
	end
end

function U:_pintarMenu()
	local d = self.datosMenu or {}
	local eleccion = d.eleccion or L.POR_DEFECTO
	for _, sec in ipairs(L.SECCIONES) do
		local s = SEC_ID[sec]
		local esp = eleccion[sec] or L.POR_DEFECTO[sec]
		local sel = sec == self.secSel
		self:img("seccion_" .. s .. "_flecha", "flecha_" .. s .. (sel and "_aviso" or "_reposo"))
		self:img("seccion_" .. s .. "_ranura", sel and C.Musico.elegido or C.Musico.libre)
		self:retrato("seccion_" .. s .. "_retrato", esp)
		self:texto("seccion_" .. s .. "_animal", PLURAL[esp] or esp)
		self:texto("seccion_" .. s .. "_nombre", L.NOMBRE_SECCION[sec])
	end
	-- 7 ranuras: los desbloqueados más recientes y el siguiente por desbloquear
	local lista = d.musicos or {}
	local libres = 0
	for _, m in ipairs(lista) do
		if m.libre then
			libres += 1
		end
	end
	local desde = math.max(1, math.min(libres - 5, #lista - 6))
	self.ventana = {}
	local enUso = {}
	for _, e in pairs(eleccion) do
		enUso[e] = true
	end
	for k = 1, 7 do
		local m = lista[desde + k - 1]
		self.ventana[k] = m
		self:visible("musico_" .. k, m ~= nil)
		if m then
			local png = not m.libre and C.Musico.bloqueado or (eleccion[self.secSel] == m.especie and C.Musico.elegido or C.Musico.libre)
			self:img("musico_" .. k, png)
			self:retrato("musico_" .. k .. "_retrato", m.especie)
			local r = self:_el("musico_" .. k .. "_retrato")
			if r then
				r.ImageTransparency = 0
				r.Visible = m.libre
			end
			self:texto("musico_" .. k .. "_req", not m.libre and string.format("%d %s", m.bravos, m.bravos == 1 and "Bravo" or "Bravos")
				or (enUso[m.especie] and "en uso" or ""))
		end
	end
end

function U:elegirSeccion(sec)
	self.secSel = sec
	self:_pintarMenu()
end

function U:elegirMusico(k)
	local m = self.ventana and self.ventana[k]
	if not (m and m.libre) then
		return
	end
	if self.alElegir then
		self.alElegir(self.secSel, m.especie)
	end
	self:_pintarMenu()
end

function U:_pieza()
	local pz = (self.piezaDe and self.piezaDe()) or self.pieza or {}
	if pz.bpm and pz.bpm ~= self.bpm then
		self.bpm = pz.bpm
		self.beat = 60 / pz.bpm
	end
	self:texto("pieza_nombre", pz.nombre or "")
	self:texto("pieza_sub", string.format("quedan %s · %d bpm", reloj(self.restante or 0), self.bpm or 0))
end

function U:_flechasReposo()
	for _, sec in ipairs(L.SECCIONES) do
		local s = SEC_ID[sec]
		self:img("flecha_" .. s, "flecha_" .. s .. "_reposo")
		self:visible("flecha_" .. s .. "_aviso", false)
		self:visible("flecha_" .. s .. "_destello", false)
	end
end

-- (la pieza que suena: el juego la fija al empezar)
function U:fijarPieza(pz)
	self.pieza = pz
	if pz and pz.bpm then
		self.bpm = pz.bpm
		self.beat = 60 / pz.bpm
	end
end

-- LA CUENTA: 4, 3, 2, 1 al tempo de la pieza; 0 = ¡ya!
function U:cuenta(n)
	self:visible("cuenta_numero", true)
	self:visible("cuenta_aro", true)
	self:texto("cuenta_numero", n > 0 and tostring(n) or "¡Ya!")
	self:anim("cuenta_aro", "cuenta_golpe")
	self:anim("cuenta_numero", "cuenta_golpe")
end

-- EL PULSO: la batuta late; el aro se cierra hacia el siguiente tiempo
function U:pulso(fuerte)
	self:anim("pulso", fuerte and "golpe_valor" or "pulsar")
	self:anim("pulso_aro", "cerrar_pulso")
	self:anim("palmas_aro", "cerrar_pulso")
end

-- EL AVISO: la flecha de la sección se enciende UN tiempo antes de su entrada
function U:aviso(sec)
	local s = SEC_ID[sec]
	if not s then
		return
	end
	self:img("flecha_" .. s, "flecha_" .. s .. "_aviso")
	local a = self:_el("flecha_" .. s .. "_aviso")
	if a then
		a.Visible = true
		self:anim("flecha_" .. s .. "_aviso", "cerrar_pulso")
	end
	local token = {}
	self["aviso" .. s] = token
	task.delay(self.beat * 1.6, function()
		if self["aviso" .. s] == token then
			self:img("flecha_" .. s, "flecha_" .. s .. "_reposo")
			self:visible("flecha_" .. s .. "_aviso", false)
		end
	end)
end

-- EL JUICIO de cada entrada: cartel en el centro y la flecha que destella
local JUICIO = { perfecto = "¡Perfecto!", bien = "¡Bien!", justo = "Justo", desafinado = "¡Desafinado!", fallo = "¡Se pasó!" }
function U:juicio(tipo, sec)
	if tipo == "vacio" then
		return
	end
	local s = sec and SEC_ID[sec]
	local el = self.eleccionDe and self.eleccionDe()
	local esp = el and sec and el[sec]
	local nombre = esp and PLURAL[esp] or (sec and L.NOMBRE_SECCION[sec]) or ""
	local bueno = tipo == "perfecto" or tipo == "bien" or tipo == "justo"
	if s and bueno then
		local d = self:_el("flecha_" .. s .. "_destello")
		if d then
			d.Visible = true
			self:anim("flecha_" .. s .. "_destello", "destello")
		end
	end
	if self.puntosDe then
		local pts = self.puntosDe()
		if pts then
			self:texto("puntos_valor", tostring(math.floor(pts + 0.5)))
			self:anim("puntos_valor", "golpe_valor")
		end
	end
	local a = self:_el("aviso")
	if not a then
		return
	end
	local t = self:_el("aviso_texto")
	local sub = self:_el("aviso_sub")
	local subT = sub and sub:FindFirstChild("T")
	if t then
		t:SetAttribute("BTestilo", bueno and "tinta" or "crema")
	end
	if subT then
		subT.TextColor3 = bueno and C.Colores.tinta or C.Colores.crema
	end
	a.Image = I.ui[C.Juicios[tipo] or "aviso_perfecto"] or a.Image
	self:texto("aviso_texto", JUICIO[tipo] or "")
	if bueno then
		self:texto("aviso_sub", string.format("%s en el tiempo · Armonía %s", nombre, MULT[self.nivel or 0] or "x1"))
	else
		self:texto("aviso_sub", string.format("Tocaban %s · la Armonía se rompe", nombre:lower()))
		local b = self:_el("fallo_borde")
		if b then
			b.Visible = true
			self:anim("fallo_borde", "destello")
		end
	end
	a.Visible = true
	self:anim("aviso", bueno and "caer_cartel" or "aviso_sacudida")
	local token = {}
	self.avisoToken = token
	task.delay(bueno and 0.6 or 0.9, function()
		if self.avisoToken == token then
			a.Visible = false
		end
	end)
end

function U:armonia(cadena, nivel)
	local antes = self.cadena
	self.cadena, self.nivel = cadena or 0, nivel or 0
	self:texto("armonia_valor", tostring(self.cadena))
	if antes and antes ~= self.cadena then
		self:anim("armonia_valor", "golpe_valor")
	end
	for k = 1, 4 do
		self:img("armonia_nota_" .. k, self.nivel >= k and C.ArmoniaNota.on or C.ArmoniaNota.off)
	end
	self:texto("armonia_mult", MULT[self.nivel] or "x1")
end

function U:ovacion(frac, llena)
	self.ovFrac, self.ovLlena = frac or 0, llena
	local o, p = self:_el("ovacion_relleno")
	if o and p and p.base.ovacion_relleno then
		local b = p.base.ovacion_relleno
		-- en la maqueta el relleno al 55 % mide 245: lleno, 445
		local lleno = b.size.X.Offset / 0.55
		local w = math.max(1, lleno * math.clamp(frac or 0, 0, 1))
		o.Size = UDim2.fromOffset(w, b.size.Y.Offset)
		o.Position = UDim2.fromOffset(b.pos.X.Offset - b.size.X.Offset / 2 + w / 2, b.pos.Y.Offset)
	end
	self:texto("ovacion_titulo", llena and "¡Ovación llena! +10 % de notas" or string.format("Ovación %d %%", math.floor((frac or 0) * 100 + 0.5)))
end

function U:progreso(frac, restante)
	self.restante = restante
	local o, p = self:_el("progreso_nota")
	if o and p and p.base.progreso_nota then
		local barra = p.el.progreso
		local ancho = barra and barra.Size.X.Offset or 600
		local b = p.base.progreso_nota
		o.Position = UDim2.fromOffset(-10 + b.size.X.Offset / 2 + (ancho - b.size.X.Offset + 20) * math.clamp(frac or 0, 0, 1), b.pos.Y.Offset)
	end
	local seg = math.ceil(restante or 0)
	if seg ~= self.segVisto then
		self.segVisto = seg
		self:_pieza()
	end
end

function U:palmada(buena)
	self:img("palmas", C.Palmas.pulsado)
	task.delay(0.12, function()
		self:img("palmas", C.Palmas.reposo)
	end)
	local o = self:_el("palmas_bien")
	if o then
		self:texto("palmas_bien", buena and "¡A tiempo! +1" or "A destiempo")
		o.Visible = true
		self:anim("palmas_bien", "golpe_valor")
		local token = {}
		self.palmaToken = token
		task.delay(0.7, function()
			if self.palmaToken == token then
				o.Visible = false
			end
		end)
	end
end

function U:director(nombre)
	self.nombreDirector = nombre
	self:texto("director_nombre", nombre or "nadie")
end

-- LOS RESULTADOS: el sello, los números y, si toca, el músico nuevo
local TITULO = { Bravo = "¡Bravo, maestro!", Aplausos = "¡Aplausos!", Silencio = "Silencio en la sala..." }
local TITULO_PUBLICO = { Bravo = "¡Qué concierto!", Aplausos = "¡Buen concierto!", Silencio = "Otra vez será" }
function U:_resultados(d)
	local rango = d.rango or "Aplausos"
	self:texto("resultado_titulo", (d.soyDirector and TITULO or TITULO_PUBLICO)[rango] or "")
	self:texto("resultado_pieza", d.pieza or "")
	self:img("sello", C.Rangos[rango] or "sello_gris")
	self:texto("sello_texto", rango)
	self:texto("sello_nombre", d.precision and string.format("%d %% de precisión", math.floor(d.precision * 100 + 0.5)) or "")
	local c = d.cuenta or {}
	local total = (c.perfecto or 0) + (c.bien or 0) + (c.justo or 0) + (c.desafinado or 0) + (c.fallo or 0)
	self:texto("fila_1_valor", d.soyDirector and string.format("%d / %d", c.perfecto or 0, total) or "-")
	self:texto("fila_2_valor", d.soyDirector and tostring(d.cadenaMax or 0) or "-")
	self:texto("fila_3_valor", d.soyDirector and (MULT[d.nivelMax or 0] or "x1") or "-")
	self:texto("fila_4_valor", d.ovacionLlena and "¡llena!" or "sin llenar")
	-- un Bravo más puede desbloquear un músico
	local nuevo
	if d.soyDirector and rango == "Bravo" then
		local b = (self.bravos or 0) + 1
		for _, m in ipairs(L.MUSICOS) do
			if m.bravos == b then
				nuevo = m.especie
			end
		end
		self.bravos = b
	end
	self:visible("nuevo_musico", nuevo ~= nil)
	self:visible("nuevo_musico_texto", nuevo ~= nil)
	self:visible("nuevo_musico_sub", nuevo ~= nil)
	if nuevo then
		self:retrato("nuevo_musico_retrato", nuevo)
		self:texto("nuevo_musico_texto", "¡Nuevo músico: " .. (SINGULAR[nuevo] or nuevo) .. "!")
		self:texto("nuevo_musico_sub", string.format("Desbloqueado con %d Bravos · elígelo en el atril", self.bravos))
	end
	self:texto("premio", (d.score or 0) > 0 and "" or "")
	self:visible("boton_otra", d.soyDirector == true)
end

return U
