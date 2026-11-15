--[[
	OfertasBoton  (LocalScript)  ->  StarterPlayer/StarterPlayerScripts/OfertasBoton    · OFERTAS v2
	El botón LLAMATIVO del HUD: "Cofre del ritmo".
	  · Reposo: el cofre rebota al pulso de la música del lobby (C.Ritmo) sobre su disco de madera con aro dorado.
	  · Atención (solo con oferta NO vista): tapa entreabierta con luz, rayos girando, halo que respira 3 ciclos,
	    píldora "¡Oferta nueva!" 3 s y sello de cera con el número de ofertas.
	  · Cinta verde "OFERTAS" + chip de tiempo honesto (oro si queda < 1 h).
	  · Presionado: disco oscuro y cofre a 0.92 (0.08 s). Al soltar -> K.Abrir:Fire(posición del cofre) y la pantalla crece desde ahí.
	Colocación: arriba a la DERECHA, bajo la barra de Roblox, lejos del botón de salto (abajo-dcha) y de JUGAR (abajo-centro).
]]
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local K = require(ReplicatedStorage:WaitForChild("Ofertas"):WaitForChild("OfertasKit"))
local C = K.C
local L = C.Layout.BOTON
local jugador = K.jugador

local ANCHO_ANCLA = 520
local OX = C.DISENO.W - ANCHO_ANCLA -- x de diseño -> x local dentro del ancla derecha
local function R(r: { number }): { number } return { r[1] - OX, r[2], r[3], r[4] } end

local gui = Instance.new("ScreenGui")
gui.Name = "OfertasBoton"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 5
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Enabled = false
gui.Parent = jugador:WaitForChild("PlayerGui")

local ancla = Instance.new("Frame")
ancla.Name = "Ancla"
ancla.BackgroundTransparency = 1
ancla.AnchorPoint = Vector2.new(1, 0)
ancla.Position = UDim2.fromScale(1, 0)
ancla.Size = UDim2.fromOffset(ANCHO_ANCLA, 460)
ancla.Parent = gui
local escala = Instance.new("UIScale")
escala.Parent = ancla
local function reescalar()
	local cam = workspace.CurrentCamera
	if not cam then return end
	local v = cam.ViewportSize
	escala.Scale = math.min(v.Y / C.DISENO.H, v.X / C.DISENO.MIN_W)
end
reescalar()
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	reescalar()
	if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(reescalar) end
end)
if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(reescalar) end

------------------------------------------------------------------ piezas
local rayos = K.img(ancla, "boton_rayos", R(L.RAYOS), { ImageTransparency = 1, ZIndex = 1 })
local halo = K.img(ancla, "boton_halo", R(L.HALO), { ImageTransparency = 0.35, ZIndex = 2 })
local disco = K.img(ancla, "boton_disco", R(L.DISCO), { ZIndex = 3 })
-- Cofre: ancla abajo-centro para que el rebote "pise" el disco
local rc = R(L.COFRE)
local cofre = K.arte(ancla, "arte_cofre_cerrado", rc, { ZIndex = 4, AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.fromOffset(rc[1] + rc[3] / 2, rc[2] + rc[4]) })
local escCofre = Instance.new("UIScale")
escCofre.Parent = cofre
local destellos = {}
for i, d in { { -28, 30, 30 }, { 160, 6, 26 }, { 170, 110, 18 }, { 10, -16, 20 } } do
	destellos[i] = K.img(ancla, "destello", { rc[1] + d[1], rc[2] + d[2], d[3], d[3] }, { ZIndex = 5, ImageTransparency = 1 })
end
local cinta = K.img(ancla, "cinta_verde", R(L.CINTA), { ZIndex = 6 })
local rcinta = R(L.CINTA)
local cintaTxt = K.texto(ancla, C.Textos.boton, rcinta, 34, "titulo", C.Colores.texto_1, nil, { C.Colores.cintaVerdeBorde, 3 })
cintaTxt.ZIndex = 7
local chip = K.img(ancla, "chip_tiempo", R(L.TIEMPO), { ZIndex = 6 })
local rt = R(L.TIEMPO)
local reloj = K.icono(ancla, "reloj", { rt[1] + 12, rt[2] + 8, 20, 20 }, C.Colores.texto_2)
reloj.ZIndex = 7
local tiempoTxt = K.texto(ancla, "--:--", { rt[1] + 36, rt[2], rt[3] - 44, rt[4] }, 21, "etiqueta", C.Colores.texto_1, Enum.TextXAlignment.Left)
tiempoTxt.ZIndex = 7
local rcont = R(L.CONTADOR)
local sello = K.arte(ancla, "arte_sello_cera", rcont, { ZIndex = 8, Visible = false })
local selloTxt = K.texto(sello, "3", { 0, 0, rcont[3], rcont[4] }, 30, "titulo", C.Colores.texto_1, nil, { C.Colores.ceraSombra, 2 })
selloTxt.ZIndex = 9
local escSello = Instance.new("UIScale")
escSello.Parent = sello
-- Píldora "¡Oferta nueva!"
local ra = R(L.AVISO)
local aviso = K.img(ancla, "hud_pildora", ra, { ZIndex = 8, ImageTransparency = 1 })
local avisoTxt = K.texto(ancla, C.Textos.avisoNueva, ra, 24, "etiqueta", C.Colores.texto_1)
avisoTxt.ZIndex = 9
avisoTxt.TextTransparency = 1
-- Área táctil grande (>= 44 pt) sobre todo el conjunto
local hit = Instance.new("ImageButton")
hit.Name = "Toque"
hit.BackgroundTransparency = 1
hit.ImageTransparency = 1
hit.AutoButtonColor = false
local rh = R(L.HIT)
hit.Position = UDim2.fromOffset(rh[1], rh[2])
hit.Size = UDim2.fromOffset(rh[3], rh[4])
hit.ZIndex = 20
hit.Parent = ancla

------------------------------------------------------------------ estado visual
local atencion = false
local urgente = false
local presionado = false
local tRayos: Tween? = nil
local tHalo: Tween? = nil
local avisoMostradoRanura = -1

local function ponerUrgente(u: boolean)
	if u == urgente then return end
	urgente = u
	cinta.Image = C.Imagenes[u and "cinta_oro" or "cinta_verde"] or ""
	chip.Image = C.Imagenes[u and "chip_tiempo_urgente" or "chip_tiempo"] or ""
	cintaTxt.TextColor3 = u and C.Colores.oscuro or C.Colores.texto_1
	local st = cintaTxt:FindFirstChildOfClass("UIStroke")
	if st then st.Enabled = not u end
	tiempoTxt.TextColor3 = u and C.Colores.oro or C.Colores.texto_1
	reloj.ImageColor3 = u and C.Colores.oro or C.Colores.texto_2
end

local function mostrarAviso()
	K.tween(aviso, "aviso", { ImageTransparency = 0 })
	K.tween(avisoTxt, "aviso", { TextTransparency = 0 })
	task.delay(C.Frecuencia.avisoSeg, function()
		K.tween(aviso, "aviso", { ImageTransparency = 1 })
		K.tween(avisoTxt, "aviso", { TextTransparency = 1 })
	end)
end

local function ponerAtencion(a: boolean)
	if a == atencion then return end
	atencion = a
	cofre.Image = C.Imagenes[a and "arte_cofre_entreabierto" or "arte_cofre_cerrado"] or ""
	if tRayos then tRayos:Cancel(); tRayos = nil end
	if tHalo then tHalo:Cancel(); tHalo = nil end
	if a then
		escCofre.Scale = 0.85
		K.tween(escCofre, "atencionTapa", { Scale = 1 })
		K.tween(rayos, "atencionTapa", { ImageTransparency = 0 })
		rayos.Rotation = 0
		tRayos = K.tween(rayos, "rayosBoton", { Rotation = 360 }, 0, C.Frecuencia.atencionCiclos)
		halo.ImageTransparency = 0.6
		tHalo = K.tween(halo, "halo", { ImageTransparency = 0 }, 0, C.Frecuencia.atencionCiclos * 2 - 1, true)
		for i, d in destellos do K.tween(d, "atencionTapa", { ImageTransparency = 0 }, 0.08 * i) end
		if tRayos then
			tRayos.Completed:Once(function() K.tween(rayos, "aviso", { ImageTransparency = 0.6 }) end)
		end
	else
		K.tween(rayos, "aviso", { ImageTransparency = 1 })
		K.tween(halo, "aviso", { ImageTransparency = 0.35 })
		for _, d in destellos do K.tween(d, "aviso", { ImageTransparency = 1 }) end
	end
end

local function aplicar(e)
	if not e or e.ocultar then
		gui.Enabled = false
		return
	end
	gui.Enabled = not (C.Ritmo.soloEnLobby and jugador:GetAttribute("EnNivel") == true)
	local cuenta = e.cuenta or 0
	sello.Visible = e.nuevo and cuenta > 0
	selloTxt.Text = tostring(cuenta)
	if sello.Visible then
		escSello.Scale = 1.5
		K.tween(escSello, "sello", { Scale = 1 })
	end
	local nueva = (e.nuevo == true) or not C.Frecuencia.atencionSoloSiHayNueva
	ponerAtencion(nueva)
	local ranura = math.floor((e.finRotacion or 0) / C.Rotacion.periodoSeg)
	if e.nuevo and avisoMostradoRanura ~= ranura then
		avisoMostradoRanura = ranura
		mostrarAviso()
	end
end

------------------------------------------------------------------ ritmo (rebote al pulso)
local sonidoRitmo: Sound? = nil
if C.Ritmo.sonido ~= "" then
	local ok, s = pcall(function()
		local o: Instance = game
		for parte in string.gmatch(C.Ritmo.sonido, "[^%.]+") do o = (o :: any)[parte] end
		return o
	end)
	if ok and typeof(s) == "Instance" and s:IsA("Sound") then sonidoRitmo = s end
end
local conRitmo = true
RunService.RenderStepped:Connect(function()
	if not gui.Enabled or presionado or K.reducido() or not conRitmo then
		if not presionado and escCofre.Scale ~= 1 and not atencion then escCofre.Scale = 1 end
		return
	end
	local t = os.clock()
	if sonidoRitmo then
		if not sonidoRitmo.IsPlaying then return end
		t = sonidoRitmo.TimePosition
	end
	local fase = (t * C.Ritmo.bpm / 60) % 1
	local golpe = math.max(0, 1 - fase * 4) -- pico al inicio del pulso, decae en 1/4 de tiempo
	escCofre.Scale = 1 + C.Ritmo.amplitud * golpe * golpe
end)

------------------------------------------------------------------ temporizador honesto
task.spawn(function()
	while true do
		local e = K.estado
		if e and gui.Enabled then
			local fin = e.finHeroe or e.finRotacion
			local resto = fin and (fin - K.ahora()) or 0
			if resto <= 0 then
				K.pedirEstado() -- rotó: pide la NUEVA oferta (nunca reinicia el mismo contador)
			else
				tiempoTxt.Text = K.tiempo(resto)
				ponerUrgente(resto < C.Frecuencia.urgenteBajoSeg)
			end
		end
		task.wait(1)
	end
end)

------------------------------------------------------------------ toque
hit.MouseButton1Down:Connect(function()
	presionado = true
	disco.Image = C.Imagenes.boton_disco_presionado or ""
	K.tween(escCofre, "presion", { Scale = 0.92 })
end)
local function soltar()
	if not presionado then return end
	presionado = false
	disco.Image = C.Imagenes.boton_disco or ""
	K.tween(escCofre, "soltar", { Scale = 1 })
end
hit.MouseButton1Up:Connect(soltar)
hit.MouseLeave:Connect(soltar)
hit.Activated:Connect(function()
	soltar()
	local centro = cofre.AbsolutePosition + cofre.AbsoluteSize / 2
	ponerAtencion(false)
	sello.Visible = false
	gui.Enabled = false -- la pantalla "sale" del cofre; el botón vuelve al cerrar
	K.Abrir:Fire(centro)
end)
K.Cerrada.Event:Connect(function()
	aplicar(K.estado)
end)

------------------------------------------------------------------ arranque
K.EstadoCambio.Event:Connect(aplicar)
jugador:GetAttributeChangedSignal("EnNivel"):Connect(function() aplicar(K.estado) end)
task.spawn(function()
	local e = K.pedirEstado()
	if e and e.variante then conRitmo = e.variante.ritmo ~= false end
	-- jugador nuevo: el servidor dice desde cuándo mostrar (5 min). Volvemos a preguntar entonces.
	if e and e.ocultar and e.mostrarDesde then
		task.wait(math.max(1, e.mostrarDesde - K.ahora()))
		K.pedirEstado()
	end
end)
