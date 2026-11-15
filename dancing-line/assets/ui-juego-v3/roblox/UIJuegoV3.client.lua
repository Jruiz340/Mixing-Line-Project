--[[
	UIJuegoV3.client  (LocalScript)  ->  StarterPlayer/StarterPlayerScripts                         · UI DEL JUEGO v3
	HUD ilustrado (tarjeta del jugador, objetos-botón, Creador, JUGAR) + menús de escenario
	(Niveles, Récords, Comunidad, Editor, Perfil) con barra de pestañas táctil.
	Todo sale de UIJuegoV3Config (mismos elementos que los mockups) y se construye con Kit3.

	Eventos (ReplicatedStorage.UIJuegoV3):
	  Accion  (BindableEvent, lo DISPARA esta UI)  -> :Fire(nombre, ...)   "Jugar", nivelId | "EditarNivel", id | "JugarNivel", id
	           "CrearNivel" | "HacerOficial", id | "CopiarCodigo", id | "Logros" | "Revisar" | "Mapear" | "Dueno" | "Ajuste", nombre
	  Abrir   (BindableEvent, lo ESCUCHA esta UI)  -> :Fire("Niveles"|"Records"|"Comunidad"|"Editor"|"Perfil"|nil = volver al HUD)
	El Cofre del ritmo (OFERTAS v2) no se toca. La Tienda Premium v3 se abre con ReplicatedStorage.TiendaPremiumV3.Abrir.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")

local carpeta = ReplicatedStorage:WaitForChild("UIJuegoV3")
local C = require(carpeta:WaitForChild("UIJuegoV3Config")) :: any
local K = require(carpeta:WaitForChild("Kit3")) :: any
K.usar(C)
local jugador = Players.LocalPlayer
local function evento(nombre: string): BindableEvent
	local e = carpeta:FindFirstChild(nombre) :: BindableEvent?
	if not e then
		local n = Instance.new("BindableEvent")
		n.Name = nombre
		n.Parent = carpeta
		e = n
	end
	return e :: BindableEvent
end
local Accion = evento("Accion")
local Abrir = evento("Abrir")

------------------------------------------------------------------ PUENTE (tus datos reales)
local PUENTE = {}
-- Devuelve la misma forma que C.Datos (jugador, niveles, records[nivelId], editor, perfil).
function PUENTE.datos(): any
	return C.Datos -- Claude: rellenar con leaderstats / DataStore / atributos
end
function PUENTE.borrarNivel(id: string)
	Accion:Fire("BorrarNivel", id) -- el servidor borra; luego vuelve a pedir datos
	local d = C.Datos
	for i, it in d.editor do if it.id == id then table.remove(d.editor, i); break end end
end
local datos = PUENTE.datos()
local SLOTS = {} -- ids de los 3 planos grabados en el mockup (los elementos se llaman Plano_<slot>)
for i, it in C.Datos.editor do if i <= 3 then SLOTS[i] = it.id end end

------------------------------------------------------------------ utilidades
local function pulsable(o: Instance?): Instance?
	if o and o:IsA("TextLabel") and not o:FindFirstChild("Pulsar") then
		local b = Instance.new("TextButton")
		b.Name = "Pulsar"
		b.BackgroundTransparency = 1
		b.Text = ""
		b.Size = UDim2.fromScale(1, 1)
		b.Parent = o
	end
	return o
end
local function poner(mapa: any, id: string, texto: string?)
	local o = mapa[id]
	if o and o:IsA("TextLabel") and texto then o.Text = texto end
end
local function vaciar(f: Instance) for _, c in f:GetChildren() do if c:IsA("GuiObject") then c:Destroy() end end end

------------------------------------------------------------------ HUD
local hudGui = Instance.new("ScreenGui")
hudGui.Name = "UIJuegoV3_HUD"
hudGui.ResetOnSpawn = false
hudGui.IgnoreGuiInset = true
hudGui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets -- la columna izquierda no queda bajo el notch
hudGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
hudGui.DisplayOrder = 5
hudGui.Parent = jugador:WaitForChild("PlayerGui")

local function capaHUD(nombre: string, ancla: Vector2, pos: UDim2): (Frame, UIScale)
	local f = Instance.new("Frame")
	f.Name = nombre
	f.BackgroundTransparency = 1
	f.Size = UDim2.fromOffset(C.DISENO.W, C.DISENO.H)
	f.AnchorPoint = ancla
	f.Position = pos
	local s = Instance.new("UIScale")
	s.Parent = f
	f.Parent = hudGui
	return f, s
end
local izq, sIzq = capaHUD("Izquierda", Vector2.new(0, 0), UDim2.fromScale(0, 0))
local centro, sCentro = capaHUD("Centro", Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0))
local function escalarHUD()
	local cam = workspace.CurrentCamera
	if not cam then return end
	local v = cam.ViewportSize
	local k = math.min(v.Y / C.DISENO.H, v.X / 1440)
	sIzq.Scale = k
	sCentro.Scale = k
end
escalarHUD()
if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(escalarHUD) end

local mapaIzq, animIzq = K.construir(izq, C.HUD.Izquierda)
local mapaCentro, animCentro = K.construir(centro, C.HUD.Centro)
K.entrada(animIzq); K.entrada(animCentro, 0.2)
K.latido(mapaCentro.Boton_Jugar)
local bandeja = Instance.new("Frame")
bandeja.Name = "Bandeja"
bandeja.BackgroundTransparency = 1
bandeja.Size = UDim2.fromScale(1, 1)
bandeja.Visible = false
bandeja.Parent = izq
local mapaBandeja, animBandeja = K.construir(bandeja, C.HUD.Bandeja)

local function refrescarHUD()
	local j = datos.jugador
	poner(mapaIzq, "Jugador_Nombre", j.nombre)
	poner(mapaIzq, "Jugador_Titulo", string.upper(j.titulo or ""))
	poner(mapaIzq, "Saldo", tostring(j.notas))
	poner(mapaIzq, "Vidas", tostring(j.vidas))
end
refrescarHUD()

------------------------------------------------------------------ MENÚS
local menuGui = Instance.new("ScreenGui")
menuGui.Name = "UIJuegoV3_Menus"
menuGui.ResetOnSpawn = false
menuGui.IgnoreGuiInset = true
menuGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
menuGui.DisplayOrder = 10
menuGui.Enabled = false
menuGui.Parent = jugador.PlayerGui
local fondo = Instance.new("Frame")
fondo.Name = "Fondo"
fondo.BackgroundTransparency = 1
fondo.Size = UDim2.fromScale(1, 1)
fondo.Parent = menuGui
local function capaFondo(nombre: string, pieza: string, z: number, alfa: number): ImageLabel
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
	o.ImageTransparency = 1 - alfa
	o.ZIndex = z
	o.Parent = fondo
	return o
end
capaFondo("Pared", "pared", 1, C.FondoPared)
capaFondo("Velo", "velo", 2, 1)
local viga = capaFondo("Viga", "viga", 3, 1)
viga.ScaleType = Enum.ScaleType.Tile
viga.TileSize = UDim2.fromOffset(C.Piezas.viga and C.Piezas.viga.w or 512, 56)
local marco, escala = K.marcoEscalado(menuGui, "Marco")
local function ajustarViga() viga.Size = UDim2.new(1, 0, 0, 56 * escala.Scale) end
escala:GetPropertyChangedSignal("Scale"):Connect(ajustarViga)
ajustarViga()
local capaPantalla = Instance.new("Frame")
capaPantalla.Name = "Pantalla"
capaPantalla.BackgroundTransparency = 1
capaPantalla.Size = UDim2.fromScale(1, 1)
capaPantalla.Parent = marco
local capaEncima = Instance.new("Frame")
capaEncima.Name = "Encima"
capaEncima.BackgroundTransparency = 1
capaEncima.Size = UDim2.fromScale(1, 1)
capaEncima.ZIndex = 10
capaEncima.Parent = marco

local blur = Instance.new("BlurEffect")
blur.Name = "UIJuegoV3Blur"
blur.Size = 0
blur.Enabled = false
blur.Parent = Lighting

local actual: string? = nil
local nivelSel = 1
local mapa: any = {}
local pararLatido: () -> () = function() end
local mostrar: (string?) -> ()

local function ejecutar(nombre: string, ...)
	local a = C.Acciones[nombre]
	if not a then Accion:Fire(nombre, ...); return end
	if a[1] == "pantalla" then
		mostrar(a[2])
	elseif a[1] == "tienda" then
		local t = ReplicatedStorage:FindFirstChild("TiendaPremiumV3")
		local ev = t and t:FindFirstChild("Abrir")
		if ev and ev:IsA("BindableEvent") then ev:Fire(a[2]) else Accion:Fire("Tienda", a[2]) end
	else
		Accion:Fire(a[2], ...)
	end
end

-- Niveles: la postal elegida cambia el diorama y la ficha
local function pintarNivel()
	local lv = datos.niveles[nivelSel]
	if not lv then return end
	poner(mapa, "Nivel_Zona", string.upper(lv.zona))
	poner(mapa, "Nivel_Nombre", lv.nombre)
	poner(mapa, "Nivel_Desc", lv.desc)
	poner(mapa, "Nivel_Duración", lv.dur)
	poner(mapa, "Nivel_Ritmo", lv.bpm)
	poner(mapa, "Nivel_Coronas", lv.coronas)
	poner(mapa, "Nivel_Record", "Récord: " .. (lv.record or "—"))
	local d = mapa.Diorama
	if d then d.Image = C.Imagenes["arte_" .. lv.arte] or "" end
	for i, l in datos.niveles do
		local p = mapa["Postal_" .. l.id]
		local fondoPostal = p and (p:FindFirstChild("postal_sel") or p:FindFirstChild("postal"))
		if fondoPostal then
			local sel = i == nivelSel
			fondoPostal.Image = C.Imagenes[sel and "postal_sel" or "postal"] or ""
			local s = p:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
			s.Parent = p
			K.tween(s, "pop", { Scale = sel and 1.06 or 1 })
		end
	end
end

-- Récords del nivel elegido (sin marcas: podio vacío "Sé el primero")
local function pintarRecords()
	local lv = datos.niveles[nivelSel]
	local lista = lv and datos.records[lv.id] or {}
	local postal = mapa.Postal_Records
	if postal and lv then
		for _, d in postal:GetDescendants() do
			if d:IsA("TextLabel") then d.Text = lv.nombre end
			if d:IsA("ImageLabel") and d.Name:sub(1, 5) == "arte_" then d.Image = C.Imagenes["arte_" .. lv.arte] or "" end
		end
	end
	for i = 1, 3 do
		local placa = mapa["Placa_" .. i]
		local r = lista[i]
		if placa then
			local t = K.textos(placa)
			if t[1] then t[1].Text = r and r.nombre or "—" end
			if t[2] then t[2].Text = r and r.marca or "" end
		end
	end
end

-- Editor: planos guardados (3 por vista, los más recientes)
local function pintarEditor()
	for i = 1, 3 do
		local slotId = SLOTS[i]
		local it = datos.editor[i]
		if not slotId then continue end
		for _, pref in { "Plano_", "Accion_Editar_", "Accion_Jugar_", "Accion_Mas_" } do
			local o = mapa[pref .. slotId]
			if o then o.Visible = it ~= nil end
		end
		local plano = mapa["Plano_" .. slotId]
		if plano and it then
			local t = K.textos(plano)
			if t[1] then t[1].Text = it.nombre end
			if t[2] then t[2].Text = it.fecha end
		end
	end
end

local function confirmarBorrar(it: any)
	vaciar(capaEncima)
	local m, anims = K.construir(capaEncima, C.Capas.ConfirmarBorrar)
	K.entrada(anims)
	for _, d in capaEncima:GetDescendants() do
		if d:IsA("TextLabel") and string.find(d.Text, "Borrar «", 1, true) then d.Text = "¿Borrar «" .. it.nombre .. "»?" end
	end
	K.alPulsar(m.Accion_Cancelar, function() vaciar(capaEncima) end)
	K.alPulsar(m.Accion_Borrar, function()
		vaciar(capaEncima)
		PUENTE.borrarNivel(it.id)
		datos = PUENTE.datos()
		mostrar("Editor")
	end)
end
local function menuOpciones(i: number, it: any)
	vaciar(capaEncima)
	local m = K.construir(capaEncima, C.Capas.EditorOpciones)
	local menu = m.Menu_Opciones
	if menu then menu.Position += UDim2.fromOffset((i - 2) * C.PASO_TARJETA, 0) end -- el mockup lo dibuja bajo el 2.º plano
	local cerrarToque = Instance.new("TextButton") -- tocar fuera cierra
	cerrarToque.BackgroundTransparency = 1
	cerrarToque.Text = ""
	cerrarToque.Size = UDim2.fromScale(1, 1)
	cerrarToque.ZIndex = 0
	cerrarToque.Parent = capaEncima
	cerrarToque.Activated:Connect(function() vaciar(capaEncima) end)
	K.alPulsar(pulsable(m.Menu_Oficial), function() vaciar(capaEncima); Accion:Fire("HacerOficial", it.id) end)
	K.alPulsar(pulsable(m.Menu_Copiar), function() vaciar(capaEncima); Accion:Fire("CopiarCodigo", it.id) end)
	K.alPulsar(pulsable(m.Menu_Borrar), function() confirmarBorrar(it) end)
end

mostrar = function(nombre: string?)
	pararLatido()
	vaciar(capaEncima)
	if not nombre then -- volver al HUD (Plaza)
		actual = nil
		K.tween(blur, "cerrar", { Size = 0 })
		menuGui.Enabled = false
		hudGui.Enabled = true
		blur.Enabled = false
		return
	end
	local cambio = nombre ~= actual
	actual = nombre
	hudGui.Enabled = false
	menuGui.Enabled = true
	blur.Enabled = true
	K.tween(blur, "velo", { Size = 18 })
	vaciar(capaPantalla)
	local fuente = nombre
	if nombre == "Records" then
		local lv = datos.niveles[nivelSel]
		if not (lv and datos.records[lv.id] and #datos.records[lv.id] > 0) then fuente = "RecordsVacio" end
	end
	local anims
	mapa, anims = K.construir(capaPantalla, C.Pantallas[fuente])
	if cambio then K.entrada(anims) end
	-- barra de pestañas + Plaza
	for tab, destino in C.Tabs do
		K.alPulsar(mapa["Tab_" .. tab], function() if destino ~= actual then mostrar(destino) end end)
	end
	K.alPulsar(mapa.Boton_Plaza, function() mostrar(nil) end)
	if nombre == "Niveles" then
		pintarNivel()
		for i, l in datos.niveles do
			K.alPulsar(mapa["Postal_" .. l.id], function() nivelSel = i; pintarNivel() end)
		end
		K.alPulsar(mapa.Boton_Jugar, function() Accion:Fire("Jugar", datos.niveles[nivelSel].id); mostrar(nil) end)
		K.alPulsar(mapa.Boton_Guias, function() Accion:Fire("Ajuste", "Guias") end)
		K.alPulsar(mapa.Boton_Linea, function() Accion:Fire("Ajuste", "Linea") end)
		pararLatido = K.latido(mapa.Boton_Jugar)
	elseif nombre == "Records" then
		pintarRecords()
		local n = #datos.niveles
		K.alPulsar(mapa.Boton_NivelAnterior, function() nivelSel = (nivelSel - 2) % n + 1; mostrar("Records") end)
		K.alPulsar(mapa.Boton_NivelSiguiente, function() nivelSel = nivelSel % n + 1; mostrar("Records") end)
		K.alPulsar(mapa.Boton_Jugar, function() Accion:Fire("Jugar", datos.niveles[nivelSel].id); mostrar(nil) end)
	elseif nombre == "Comunidad" then
		K.alPulsar(mapa.Boton_IrEditor, function() mostrar("Editor") end)
		pararLatido = K.latido(mapa.Boton_IrEditor)
	elseif nombre == "Editor" then
		pintarEditor()
		K.alPulsar(mapa.Boton_CrearNivel, function() Accion:Fire("CrearNivel") end)
		for i = 1, 3 do
			local slot = SLOTS[i]
			local it = datos.editor[i]
			if not (slot and it) then continue end
			K.alPulsar(mapa["Accion_Editar_" .. slot], function() Accion:Fire("EditarNivel", it.id) end)
			K.alPulsar(mapa["Accion_Jugar_" .. slot], function() Accion:Fire("JugarNivel", it.id) end)
			K.alPulsar(mapa["Accion_Mas_" .. slot], function() menuOpciones(i, it) end)
		end
	elseif nombre == "Perfil" then
		local p = datos.perfil
		for lab, v in { Logros = p.logros, Coronas = p.coronas, Diamantes = p.diamantes, Fama = p.fama } do
			local tag = mapa["Dato_" .. lab]
			local t = tag and K.textos(tag)
			if t and t[1] then t[1].Text = v end
		end
		poner(mapa, "Dato_Partidas", p.partidas)
		poner(mapa, "Dato_Completadas", p.completadas)
		poner(mapa, "Dato_Caídas", p.caidas)
		poner(mapa, "Dato_Notas ganadas", p.notas)
		poner(mapa, "Perfil_Titulo", datos.jugador.titulo)
		poner(mapa, "Perfil_Resumen", "Niveles completados: " .. p.niveles .. "   ·   Racha del cofre: " .. p.racha)
		K.alPulsar(mapa.Ajuste_Guia, function() Accion:Fire("Ajuste", "Guia") end)
		K.alPulsar(mapa.Ajuste_Musica, function() Accion:Fire("Ajuste", "Musica") end)
	end
end

------------------------------------------------------------------ botones del HUD
for _, n in datos.menu do
	K.alPulsar(mapaIzq["Boton_" .. n], function() ejecutar(n) end)
end
K.alPulsar(mapaCentro.Boton_Jugar, function() ejecutar("Jugar") end)
K.alPulsar(mapaIzq.MasNotas, function() ejecutar("Tienda") end)
local flecha = mapaIzq.Creador_Flecha
K.alPulsar(mapaIzq.Boton_Creador, function()
	bandeja.Visible = not bandeja.Visible
	if flecha then K.tween(flecha, "soltar", { Rotation = bandeja.Visible and 180 or 0 }) end
	if bandeja.Visible then K.entrada(animBandeja) end
end)
for _, n in datos.creador do
	K.alPulsar(mapaBandeja["Boton_" .. n], function() bandeja.Visible = false; ejecutar(n) end)
end
Abrir.Event:Connect(function(n) mostrar(n) end)
-- Mientras se juega un nivel, oculta el HUD: atributo EnNivel = true en LocalPlayer
jugador:GetAttributeChangedSignal("EnNivel"):Connect(function()
	hudGui.Enabled = not jugador:GetAttribute("EnNivel") and actual == nil
end)
