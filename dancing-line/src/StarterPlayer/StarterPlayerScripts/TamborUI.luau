--[[
	TamborUI (19/11/2026): la pantalla del Tambor del Compás (paquete de Grok,
	Minijuegos/Tambor/TamborUIConfig). Construye cada pantalla con LOS MISMOS
	números de las maquetas ({t, p, r, id, anim}; r en px 1x de la referencia,
	relativo al padre) y escala con la ventana. En móvil (táctil sin teclado)
	usa las pantallas movil_*.

	Lo que pide TamborJuego (el controlador de partida):
	  ui:mostrar(pantalla, datos)   menu | reglas | cuenta | hud | resultados
	  ui:ocultar(estado)            al salir de un estado (juego -> hud)
	  ui:anim(id, clave, datos)     una animación de Config.Anim sobre un elemento
	  ui:frase(cuentas, modo, n)    las 8 cuentas de la frase y "Frase n / 12"
	  ui:turno(tuyo)                escucha / tu turno
	  ui:marcador(m, pts)           puntos, combo, medidor de fiebre
	Y además (para MinijuegoTambor): ui:al(id, fn) engancha un botón,
	ui:texto(id, s), ui:img(id, png), ui:visible(id, on).
]]

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Carpeta = Modules:WaitForChild("Minijuegos"):WaitForChild("Tambor")
local C = require(Carpeta:WaitForChild("TamborUIConfig"))
local I = require(Carpeta:WaitForChild("IdsTambor"))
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
	self.capa.Name = "TamborUI"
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
	assert(def, "TamborUI: no existe la pantalla " .. nombre)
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
		obj.ZIndex = z
		z += 1
		obj.Parent = padre
		p.el[e.id] = obj
		p.base[e.id] = { pos = obj.Position, size = obj.Size, png = e.png, anim = e.anim }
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
			o.Rotation = 0
		end
		if e.anim and e.anim ~= "pulsar" and e.anim ~= "golpe_boton" and e.anim ~= "juicio_pop" and e.anim ~= "contar_puntos"
			and e.anim ~= "cuenta_entrar" and e.anim ~= "cuenta_golpe" and e.anim ~= "temblar" and e.anim ~= "golpe_combo"
			and e.anim ~= "destello_acierto" and e.anim ~= "cambiar_turno" then
			self:anim(e.id, e.anim)
		end
	end
end

local ESTADO = { juego = "hud" }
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
		self:texto("record_valor", self.record and formato(self.record) or "—")
		self:texto("premio_hoy", "Hasta 24 notas por partida (2 por frase)")
		local duo = datos.modo == "duo"
		self:img("modo_solo", duo and "boton_modo_normal" or "boton_modo_seleccionado")
		self:img("modo_duo", duo and "boton_modo_seleccionado" or "boton_modo_normal")
		self:texto("modo_duo_sub", "Con otro jugador")
	elseif nombre == "hud" then
		self:texto("puntos_valor", "0")
		self:texto("combo_valor", "x0")
		self:texto("frase_contador", "Frase 1 / 12")
		self:visible("juicio", false)
		self:_medidor(0)
		self:_fiebre(false)
	elseif nombre == "resultados" and datos.marcador then
		local m, rango = datos.marcador, datos.rango or "C"
		local c = m.cuenta
		self:texto("resultado_titulo", RANGO_TITULO[rango])
		self:img("sello", C.Rangos[rango] or "sello_gris")
		self:texto("sello_letra", rango)
		self:texto("sello_nombre", RANGO_NOMBRE[rango])
		self:texto("fila_1_valor", c.perfecto)
		self:texto("fila_2_valor", c.bien + c.justo)
		self:texto("fila_3_valor", c.fallo)
		self:texto("fila_4_valor", m.comboMax)
		self:texto("fila_5_valor", string.format("%d / %d", m.frasesBien, m.frases))
		self:texto("total_valor", formato(m.puntos))
		local nuevo = not self.record or m.puntos > self.record
		if nuevo then
			self.record = m.puntos
		end
		self:visible("nuevo_record", nuevo and m.puntos > 0)
		self:texto("premio", "Contando las notas…")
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

-- LA FRASE: las 8 cuentas (pum / tac / silencio) y el contador
function U:frase(cuentas, _modo, n)
	self.cuentas = cuentas
	self.golpe = 0
	self.indices = {}
	for i = 1, 8 do
		local c = cuentas[i] or "silencio"
		self:img("cuenta_" .. i .. "_golpe", "cuenta_" .. c)
		self:visible("cuenta_" .. i .. "_golpe", true)
		self:visible("cuenta_" .. i .. "_estado", false)
		if c ~= "silencio" then
			table.insert(self.indices, i)
		end
		-- (19/11/2026) apagadas hasta que suenan: las enciende el cursor
		-- (U:cursor) al compás, cuando el Maestro las toca y cuando te tocan
		local g = self:_el("cuenta_" .. i .. "_golpe")
		if g then
			g.ImageTransparency = 0.65
		end
	end
	self:_ponerAro(nil)
	self:texto("frase_contador", string.format("Frase %d / 12", n or 1))
end

--[[
	(19/11/2026, el dueño: "no sé cómo seguirle el ritmo, no se señala bien")
	EL CURSOR DEL RITMO: un aro recorre las 8 cuentas al compás (una por
	corchea). Al escuchar, cada golpe del Maestro enciende su cuenta; en tu
	turno se apagan otra vez y se encienden justo cuando debes tocarlas, y el
	botón de ese golpe (PUM o TAC) da un salto: ¡ahora!
]]
local COLOR_ARO = {
	escucha = Color3.fromRGB(239, 227, 200),
	pum = Color3.fromRGB(226, 84, 66),
	tac = Color3.fromRGB(246, 214, 140),
	silencio = Color3.fromRGB(150, 138, 120),
}
function U:_ponerAro(slot, color, grueso)
	if not self.aro then
		local aro = Instance.new("Frame")
		aro.Name = "CursorRitmo"
		aro.BackgroundTransparency = 1
		aro.AnchorPoint = Vector2.new(0.5, 0.5)
		aro.Position = UDim2.fromScale(0.5, 0.5)
		aro.Size = UDim2.fromScale(1.32, 1.32)
		aro.ZIndex = 60
		local st = Instance.new("UIStroke")
		st.Name = "Trazo"
		st.Thickness = 5
		st.Parent = aro
		local cr = Instance.new("UICorner")
		cr.CornerRadius = UDim.new(1, 0)
		cr.Parent = aro
		self.aro = aro
	end
	if not slot then
		self.aro.Parent = nil
		return
	end
	self.aro.Parent = slot
	self.aro.Trazo.Color = color or COLOR_ARO.escucha
	self.aro.Trazo.Thickness = grueso or 4
	self.aro.Size = UDim2.fromScale(1.55, 1.55)
	TweenService:Create(self.aro, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { Size = UDim2.fromScale(1.32, 1.32) }):Play()
end

-- fase: "escucha" | "eco"; tipo: "pum" | "tac" | "silencio"
function U:cursor(i, fase, tipo)
	local slot = self:_el("cuenta_" .. i)
	if not slot then
		return
	end
	if i == 1 and fase == "eco" then
		for k = 1, 8 do
			local g = self:_el("cuenta_" .. k .. "_golpe")
			if g then
				g.ImageTransparency = 0.65
			end
		end
	end
	local suena = tipo == "pum" or tipo == "tac"
	if fase == "escucha" then
		self:_ponerAro(slot, COLOR_ARO.escucha, 3)
	else
		self:_ponerAro(slot, suena and COLOR_ARO[tipo] or COLOR_ARO.silencio, suena and 6 or 3)
	end
	if suena then
		local g = self:_el("cuenta_" .. i .. "_golpe")
		if g then
			g.ImageTransparency = 0
		end
		self:anim("cuenta_" .. i .. "_golpe", "cuenta_entrar")
		if fase == "eco" then
			-- ¡ahora! el botón de ese golpe salta
			self:anim("boton_" .. tipo, "golpe_combo")
		end
	end
end

-- marca la cuenta del golpe que se acaba de juzgar
function U:_marcarCuenta(tipo)
	if not self.indices then
		return
	end
	self.golpe += 1
	local i = self.indices[self.golpe]
	if not i then
		return
	end
	self:img("cuenta_" .. i .. "_estado", tipo == "fallo" and "cuenta_fallo" or "cuenta_acierto")
	self:visible("cuenta_" .. i .. "_estado", true)
end

function U:turno(tuyo)
	self:img("turno", tuyo and "turno_tuyo" or "turno_escucha")
	self:img("turno_icono", tuyo and "icono_baqueta" or "icono_oreja")
	self:texto("turno_texto", tuyo and "¡Tu turno!" or "Escucha al Maestro")
	self:anim("turno", "cambiar_turno")
	if tuyo then
		self.golpe = 0
	end
end

function U:_medidor(k)
	local o, p = self:_el("medidor_relleno")
	if o and p and p.base.medidor_relleno then
		local s = p.base.medidor_relleno.size
		local ancho = math.max(2, s.X.Offset * math.clamp(k, 0, 1))
		o.AnchorPoint = Vector2.new(0, 0.5)
		local pos = p.base.medidor_relleno.pos
		o.Position = UDim2.fromOffset(pos.X.Offset - s.X.Offset / 2, pos.Y.Offset)
		TweenService:Create(o, TweenInfo.new(0.25, Enum.EasingStyle.Quad), { Size = UDim2.fromOffset(ancho, s.Y.Offset) }):Play()
	end
end

-- la viñeta cálida de la fiebre (fiebre_borde, a pantalla completa)
function U:_fiebre(on)
	local p = self.actual and self.pantallas[self.actual]
	if not p then
		return
	end
	local b = p.raiz:FindFirstChild("FiebreBorde")
	if not b and on then
		b = Instance.new("ImageLabel")
		b.Name = "FiebreBorde"
		b.BackgroundTransparency = 1
		imagen(b, "fiebre_borde")
		b.Size = UDim2.fromScale(1, 1)
		b.ZIndex = 0
		b.Parent = p.raiz
		TweenService:Create(b, TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { ImageTransparency = 0.6 }):Play()
	end
	if b then
		b.Visible = on
	end
end

function U:marcador(m, pts)
	self:texto("puntos_valor", formato(m.puntos))
	self:texto("combo_valor", "x" .. m.combo)
	if pts and pts > 0 then
		self:anim("combo", "golpe_combo")
	end
	self:_medidor(m.fiebre and 1 or (m.racha / 4))
	self:_fiebre(m.fiebre)
end

return U
