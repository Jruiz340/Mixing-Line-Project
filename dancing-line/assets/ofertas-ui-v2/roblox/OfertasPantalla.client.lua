--[[
	OfertasPantalla  (LocalScript)  ->  StarterPlayer/StarterPlayerScripts/OfertasPantalla   · OFERTAS v2
	PANTALLA PROPIA de ofertas (no es un menú ni una lista): un escenario.
	  · Fondo: mundo desenfocado (BlurEffect 0 -> 18) + velo + viga de madera arriba (todo el ancho).
	  · HÉROE con foco: cono de luz, rayos que giran, motas, pedestal, arte grande, sello de cera de VALOR,
	    cinta con el nombre, etiqueta colgante con el tiempo, ÚNICO botón dorado con el precio real y ancla honesta.
	  · Derecha: tarjeta en ARCO (Notas x2), TICKET inclinado (regalo diario gratis), VITRINA (edición limitada con stock real).
	  · Repisa CON NOTAS: objetos de pie sobre un estante con etiquetas de precio colgando; lo que ya tienes lleva sello "TUYA".
	  · Movimiento: crece desde el cofre del HUD, letrero cae con balanceo, héroe aparece, sello golpea, tarjetas escalonadas.
	  · Tras comprar: revelación a pantalla completa ("¡ES TUYO!") y el héroe queda con sello "COMPRADO".
	Mientras está abierta: se oculta el botón de salto (TouchGui) y el botón del HUD. Cierra con X, Escape o botón B.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local ContextActionService = game:GetService("ContextActionService")

local K = require(ReplicatedStorage:WaitForChild("Ofertas"):WaitForChild("OfertasKit"))
local C = K.C
local P = C.Layout.PANT
local T = C.Textos
local COL = C.Colores
local jugador = Players.LocalPlayer
local pgui = jugador:WaitForChild("PlayerGui")
local R = K.remotes

------------------------------------------------------------------ raíz
local gui = Instance.new("ScreenGui")
gui.Name = "OfertasPantalla"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 20
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Enabled = false
gui.Parent = pgui

local velo = K.img(gui, "velo", { 0, 0, 0, 0 }, { Size = UDim2.fromScale(1, 1), Position = UDim2.new(), ImageTransparency = 1 })
local oscuro = Instance.new("Frame") -- capa sólida bajo el velo para que nada del HUD compita
oscuro.BackgroundColor3 = Color3.new(0, 0, 0)
oscuro.BackgroundTransparency = 1
oscuro.Size = UDim2.fromScale(1, 1)
oscuro.ZIndex = 0
oscuro.Parent = gui
local viga = K.img(gui, "viga", { 0, 0, 0, 56 }, { Size = UDim2.new(1, 0, 0, 56), ZIndex = 2 })
local escViga = Instance.new("UIScale")
escViga.Parent = viga

-- Marco de diseño 1920x1080 centrado
local marco = Instance.new("Frame")
marco.Name = "Marco"
marco.BackgroundTransparency = 1
marco.AnchorPoint = Vector2.new(0.5, 0.5)
marco.Position = UDim2.fromScale(0.5, 0.5)
marco.Size = UDim2.fromOffset(C.DISENO.W, C.DISENO.H)
marco.ZIndex = 3
marco.Parent = gui
local escala = Instance.new("UIScale")
escala.Parent = marco
local kFinal = 1
local function reescalar()
	local cam = workspace.CurrentCamera
	if not cam then return end
	local v = cam.ViewportSize
	kFinal = math.min(v.X / C.DISENO.W, v.Y / C.DISENO.H)
	if gui.Enabled then escala.Scale = kFinal end
	escViga.Scale = v.Y / C.DISENO.H
	viga.Size = UDim2.new(1 / escViga.Scale, 0, 0, 56)
end
reescalar()
if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(reescalar) end

------------------------------------------------------------------ utilidades locales
local function boton(parent: Instance, pieza: string, r: { number }): ImageButton
	local b = K.img(parent, pieza, r, nil, "ImageButton") :: any
	b.AutoButtonColor = false
	local esc = Instance.new("UIScale")
	esc.Parent = b
	b.MouseButton1Down:Connect(function()
		b.Image = C.Imagenes[pieza .. "_presionado"] or b.Image
		K.tween(esc, "presion", { Scale = 0.96 })
	end)
	local function up()
		b.Image = C.Imagenes[pieza] or b.Image
		K.tween(esc, "soltar", { Scale = 1 })
	end
	b.MouseButton1Up:Connect(up)
	b.MouseLeave:Connect(up)
	return b
end
-- Precio "R$ 59" con el glifo oficial de Robux (no dibujamos su logo)
local function textoPrecio(n: number?): string
	return n and (C.ROBUX .. " " .. K.miles(n)) or "…"
end
local function anclado(parent: Instance, nombre: string, r: { number }, ax: number, ay: number): Frame
	return K.marco(parent, nombre, r, Vector2.new(ax, ay))
end

------------------------------------------------------------------ escena (se construye una vez, se rellena con el estado)
local esc = {} :: any
local function construir()
	-- HÉROE
	esc.foco = K.img(marco, "foco", P.FOCO, { ImageTransparency = 1 })
	esc.rayos = K.img(marco, "rayos_heroe", P.RAYOS, { ImageTransparency = 1 })
	esc.motas = {}
	local rng = Random.new(4)
	for i = 1, 14 do
		local s = ({ 10, 14, 18, 24 })[rng:NextInteger(1, 4)]
		esc.motas[i] = K.img(marco, "mota", { rng:NextInteger(380, 900), rng:NextInteger(120, 700), s, s }, { ImageTransparency = 1 })
	end
	esc.pedestal = K.arte(marco, "arte_pedestal", P.PEDESTAL)
	esc.charco = K.img(marco, "charco_luz", P.CHARCO, { ImageTransparency = 1 })
	local ra = P.ARTE
	esc.arte = K.arte(marco, "arte_bolsa_notas", ra, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromOffset(ra[1] + ra[3] / 2, ra[2] + ra[4]) })
	esc.escArte = Instance.new("UIScale")
	esc.escArte.Parent = esc.arte
	esc.destellos = {}
	for i, d in { { -30, 80, 40 }, { 430, 40, 30 }, { 450, 300, 24 }, { -10, 330, 22 }, { 380, -20, 20 } } do
		esc.destellos[i] = K.img(marco, "destello", { ra[1] + d[1], ra[2] + d[2], d[3], d[3] }, { ImageTransparency = 1 })
	end
	-- sello de cera (valor)
	local rs = P.SELLO
	esc.sello = anclado(marco, "Sello", rs, 0.5, 0.5)
	esc.sello.Rotation = 12
	K.arte(esc.sello, "arte_sello_cera", { 0, 0, rs[3], rs[4] })
	esc.selloG = K.texto(esc.sello, "+30 %", { 0, rs[4] / 2 - 46, rs[3], 64 }, 54, "titulo", COL.texto_1, nil, { COL.ceraSombra, 3 })
	esc.selloP = K.texto(esc.sello, "NOTAS", { 0, rs[4] / 2 + 14, rs[3], 32 }, 24, "titulo", COL.dorado, nil, { COL.ceraSombra, 2 })
	esc.escSello = Instance.new("UIScale")
	esc.escSello.Parent = esc.sello
	-- sello COMPRADO (tras comprar)
	esc.comprado = anclado(marco, "Comprado", { rs[1] - 20, rs[2] + 20, 230, 230 }, 0.5, 0.5)
	esc.comprado.Rotation = -14
	esc.comprado.Visible = false
	K.img(esc.comprado, "sello_tinta_rojo", { 0, 0, 230, 230 })
	K.texto(esc.comprado, T.comprado, { 0, 96, 230, 40 }, 36, "titulo", COL.cera)
	-- cinta + detalle / contenido
	esc.cinta = K.img(marco, "cinta_verde", P.CINTA)
	esc.cintaTxt = K.texto(marco, "", { P.CINTA[1] + 30, P.CINTA[2], P.CINTA[3] - 60, P.CINTA[4] }, 46, "titulo", COL.texto_1, nil, { COL.cintaVerdeBorde, 4 })
	esc.detalle = K.texto(marco, "", P.DETALLE, 24, "texto", Color3.fromRGB(240, 221, 188))
	esc.contenido = K.marco(marco, "Contenido", P.DETALLE)
	-- etiqueta colgante del tiempo (pivota en el cordel: AnchorPoint arriba-centro)
	local re = P.ETIQUETA
	esc.etiqueta = anclado(marco, "EtiquetaTiempo", re, 0.5, 0)
	esc.etiqueta.Rotation = 7
	esc.etiquetaImg = K.img(esc.etiqueta, "etiqueta_tiempo", { 0, 0, re[3], re[4] })
	esc.etiquetaSup = K.texto(esc.etiqueta, T.cambianEn, { 0, 80, re[3], 24 }, 17, "etiqueta", COL.tintaSuave)
	esc.etiquetaTiempo = K.texto(esc.etiqueta, "--:--", { 0, 104, re[3], 40 }, 36, "titulo", COL.tinta)
	-- comprar (ÚNICO dorado lleno) + ancla
	esc.comprar = boton(marco, "boton_primario", P.COMPRAR)
	esc.comprarTxt = K.texto(esc.comprar, "…", { 16, 12, P.COMPRAR[3], P.COMPRAR[4] - 8 }, 52, "titulo", COL.oscuro)
	esc.anclaLbl = K.texto(marco, T.antes, { P.ANCLA[1], P.ANCLA[2], P.ANCLA[3], 20 }, 18, "texto", COL.texto_2)
	esc.anclaTxt = K.texto(marco, "", { P.ANCLA[1], P.ANCLA[2] + 22, P.ANCLA[3], 32 }, 30, "titulo", COL.texto_2)
	esc.anclaRaya = Instance.new("Frame")
	esc.anclaRaya.BorderSizePixel = 0
	esc.anclaRaya.BackgroundColor3 = COL.texto_2
	esc.anclaRaya.AnchorPoint = Vector2.new(0.5, 0.5)
	esc.anclaRaya.Position = UDim2.fromOffset(P.ANCLA[1] + P.ANCLA[3] / 2, P.ANCLA[2] + 38)
	esc.anclaRaya.Size = UDim2.fromOffset(96, 3)
	esc.anclaRaya.ZIndex = 450
	esc.anclaRaya.Parent = marco

	-- TÍTULO colgante + cierre + saldo
	local rc = P.CARTEL
	esc.cartel = anclado(marco, "Cartel", rc, 0.5, 0)
	K.arte(esc.cartel, "arte_cartel", { 0, 0, rc[3], rc[4] })
	esc.tituloTxt = K.texto(esc.cartel, T.titulo, { 0, P.TITULO[2] - rc[2], rc[3], P.TITULO[4] }, 78, "titulo", COL.dorado, nil, { Color3.fromRGB(42, 22, 8), 5 })
	local grad = Instance.new("UIGradient")
	grad.Rotation = 90
	grad.Color = ColorSequence.new(Color3.fromRGB(255, 238, 180), Color3.fromRGB(214, 150, 50))
	grad.Parent = esc.tituloTxt
	esc.cerrar = boton(marco, "boton_disco", P.CERRAR)
	K.icono(esc.cerrar, "cerrar", { 30, 30, 44, 44 }, COL.texto_1)
	local rsal = P.SALDO
	K.img(marco, "hud_pildora", rsal)
	K.icono(marco, "nota", { rsal[1] + 22, rsal[2] + 20, 32, 32 }, COL.oro)
	esc.saldo = K.texto(marco, "0", { rsal[1] + 66, rsal[2], 160, rsal[4] }, 36, "titulo", COL.texto_1, Enum.TextXAlignment.Left)

	-- TARJETA EN ARCO (secundaria)
	local rA = P.ARCO
	esc.arco = K.grupo(marco, "Arco", rA)
	K.img(esc.arco, "tarjeta_arco", { 0, 0, rA[3], rA[4] })
	K.img(esc.arco, "boton_halo", { 10, 30, 280, 280 }, { ImageTransparency = 0.3 })
	esc.arcoArte = K.arte(esc.arco, "arte_pocion_x2", K.rel(P.ARCO_ARTE, rA))
	local rAs = K.rel(P.ARCO_SELLO, rA)
	esc.arcoSello = K.marco(esc.arco, "SelloArco", rAs)
	esc.arcoSello.Rotation = -10
	K.arte(esc.arcoSello, "arte_sello_cera", { 0, 0, rAs[3], rAs[4] })
	esc.arcoSelloTxt = K.texto(esc.arcoSello, "+50 %", { 0, 0, rAs[3], rAs[4] }, 30, "titulo", COL.texto_1, nil, { COL.ceraSombra, 2 })
	esc.arcoTitulo = K.texto(esc.arco, "", K.rel(P.ARCO_TITULO, rA), 42, "titulo", COL.texto_1, nil, { COL.hud, 3 })
	esc.arcoDetalle = K.texto(esc.arco, "", K.rel(P.ARCO_DETALLE, rA), 22, "texto", COL.texto_2)
	esc.arcoBoton = boton(esc.arco, "boton_secundario", K.rel(P.ARCO_BOTON, rA))
	esc.arcoPrecio = K.texto(esc.arcoBoton, "…", { 16, 12, P.ARCO_BOTON[3], P.ARCO_BOTON[4] - 6 }, 36, "titulo", COL.oro)

	-- TICKET inclinado: regalo diario
	local rT = P.TICKET
	esc.ticket = K.grupo(marco, "Ticket", rT, 5)
	K.img(esc.ticket, "ticket", { 0, 0, rT[3], rT[4] })
	esc.ticketArte = K.arte(esc.ticket, "arte_regalo", { 26, 38, 140, 140 })
	K.texto(esc.ticket, T.regaloDiario, { 180, 50, 190, 24 }, 19, "etiqueta", COL.tintaSuave)
	esc.ticketGrande = K.texto(esc.ticket, T.gratis, { 180, 76, 190, 52 }, 46, "titulo", COL.verdeTinta)
	esc.ticketBoton = boton(esc.ticket, "boton_secundario", { 188, 134, 170, 54 })
	esc.ticketBotonTxt = K.texto(esc.ticketBoton, T.reclamar, { 16, 12, 170, 50 }, 28, "titulo", COL.oro)
	esc.ticketVuelve = K.texto(esc.ticket, "", { 180, 136, 190, 30 }, 20, "etiqueta", COL.tintaSuave)

	-- VITRINA: edición limitada
	local rV = P.VITRINA
	esc.vitrina = K.grupo(marco, "Vitrina", rV)
	K.img(esc.vitrina, "vitrina", { 0, 0, rV[3], rV[4] })
	K.img(esc.vitrina, "boton_halo", { -10, 40, 230, 230 }, { ImageTransparency = 0.65 })
	esc.vitrinaArte = K.arte(esc.vitrina, "arte_farol_dorado", { 30, 30, 150, 250 })
	K.texto(esc.vitrina, T.edicionLimitada, { 198, 44, 200, 24 }, 18, "etiqueta", COL.oro, Enum.TextXAlignment.Left)
	esc.vitrinaTitulo = K.texto(esc.vitrina, "", { 198, 72, 200, 76 }, 34, "titulo", COL.texto_1, Enum.TextXAlignment.Left)
	esc.vitrinaTitulo.TextWrapped = true
	esc.vitrinaStock = K.texto(esc.vitrina, "", { 198, 156, 200, 24 }, 20, "etiqueta", COL.dorado, Enum.TextXAlignment.Left)
	K.img(esc.vitrina, "progreso_pista", { 198, 186, 180, 12 })
	esc.vitrinaBarra = K.img(esc.vitrina, "progreso_relleno", { 198, 186, 24, 12 })
	esc.vitrinaBoton = boton(esc.vitrina, "boton_secundario", { 198, 214, 180, 64 })
	esc.vitrinaPrecio = K.texto(esc.vitrinaBoton, "…", { 16, 12, 180, 58 }, 34, "titulo", COL.oro)

	-- REPISA CON NOTAS
	esc.estante = K.arte(marco, "arte_estante", P.ESTANTE)
	local rl = P.LETRERO
	K.img(marco, "letrero_peq", rl)
	K.texto(marco, T.conNotas, rl, 26, "titulo", COL.texto_1, nil, { Color3.fromRGB(42, 22, 8), 2 })
	esc.repisa = {}
	for i, slot in P.REPISA do
		local s = {}
		s.arte = K.arte(marco, "arte_corchea", { slot[1], slot[2], slot[3], slot[4] }, { AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromOffset(slot[1] + slot[3] / 2, slot[2] + slot[4]) })
		s.esc = Instance.new("UIScale")
		s.esc.Parent = s.arte
		local rt = { slot[5] - 74, P.REPISA_TAG_Y, 148, 132 }
		s.tag = anclado(marco, "Etiqueta" .. i, rt, 0.5, 0)
		s.rot0 = ({ -4, 3, -2 })[i] or 0
		s.tag.Rotation = s.rot0
		K.img(s.tag, "etiqueta_precio", { 0, 0, 148, 132 })
		K.icono(s.tag, "nota", { 30, 64, 24, 24 }, COL.tinta)
		s.precio = K.texto(s.tag, "", { 58, 60, 80, 34 }, 32, "titulo", COL.tinta, Enum.TextXAlignment.Left)
		s.antes = K.texto(s.tag, "", { 26, 94, 50, 20 }, 17, "etiqueta", COL.tintaSuave)
		s.raya = Instance.new("Frame")
		s.raya.BorderSizePixel = 0
		s.raya.BackgroundColor3 = COL.tintaSuave
		s.raya.Position = UDim2.fromOffset(32, 103)
		s.raya.Size = UDim2.fromOffset(38, 2)
		s.raya.ZIndex = 50
		s.raya.Parent = s.tag
		s.dto = K.texto(s.tag, "", { 78, 94, 50, 20 }, 17, "etiqueta", COL.descuento)
		s.tuya = K.marco(s.tag, "Tuya", { 14, 40, 120, 120 })
		s.tuya.Rotation = -12
		s.tuya.Visible = false
		K.img(s.tuya, "sello_tinta_verde", { 0, 0, 120, 120 })
		K.texto(s.tuya, T.tuya, { 0, 44, 120, 32 }, 28, "titulo", COL.verde)
		-- toque: el objeto y su etiqueta
		s.toque = Instance.new("TextButton")
		s.toque.Text = ""
		s.toque.BackgroundTransparency = 1
		s.toque.Position = UDim2.fromOffset(slot[5] - 85, slot[2] - 10)
		s.toque.Size = UDim2.fromOffset(170, P.REPISA_TAG_Y + 132 - slot[2] + 10)
		s.toque.ZIndex = 200
		s.toque.Parent = marco
		esc.repisa[i] = s
	end

	-- REVELACIÓN tras comprar (capa superior, oculta)
	local rev = K.marco(marco, "Revelacion", { -600, 0, 3120, 1080 })
	rev.Visible = false
	rev.ZIndex = 500
	local fondoRev = Instance.new("Frame")
	fondoRev.BackgroundColor3 = Color3.fromRGB(8, 5, 3)
	fondoRev.BackgroundTransparency = 0.35
	fondoRev.Size = UDim2.fromScale(1, 1)
	fondoRev.ZIndex = 0
	fondoRev.Parent = rev
	esc.rev = rev
	esc.revFondo = fondoRev
	esc.revHaz = K.img(rev, "haz", { 600 + 750, 0, 420, 1080 })
	esc.revRayos = K.img(rev, "rayos_heroe", { 600 + 410, -90, 1100, 1100 })
	esc.revHalo = K.img(rev, "boton_halo", { 600 + 610, 130, 700, 700 })
	esc.revMonedas = {}
	for i = 1, 14 do esc.revMonedas[i] = K.arte(rev, "arte_moneda_nota", { 600 + 930, 430, 60, 60 }, { AnchorPoint = Vector2.new(0.5, 0.5) }) end
	esc.revArte = K.arte(rev, "arte_bolsa_notas", { 600 + 700, 200, 520, 520 })
	esc.revEsc = Instance.new("UIScale")
	esc.revEsc.Parent = esc.revArte
	esc.revCinta = K.img(rev, "cinta_oro", { 600 + 620, 722, 680, 96 })
	esc.revTitulo = K.texto(rev, T.esTuyo, { 600 + 620, 722, 680, 96 }, 58, "titulo", COL.oscuro)
	esc.revDetalle = K.texto(rev, "", { 600 + 560, 836, 800, 40 }, 32, "etiqueta", COL.dorado)
	K.texto(rev, T.gracias, { 600 + 560, 880, 800, 30 }, 22, "texto", COL.texto_2)
	esc.revBoton = boton(rev, "boton_secundario", { 600 + 840, 936, 240, 80 })
	K.texto(esc.revBoton, T.genial, { 16, 12, 240, 76 }, 40, "titulo", COL.oro)
end
construir()

------------------------------------------------------------------ rellenar con el estado
local actual = { heroe = nil :: any, arco = nil :: any, vitrina = nil :: any, filas = {} :: { string } }
local comprado: { [string]: boolean } = {}

local function rellenarHeroe(o)
	actual.heroe = o
	if not o then return end
	esc.arte.Image = C.Imagenes[o.arte] or ""
	esc.revArte.Image = C.Imagenes[o.arte] or ""
	esc.selloG.Text = o.sello[1]
	esc.selloP.Text = o.sello[2]
	esc.selloG.TextSize = #o.sello[1] < 5 and 54 or 46
	local pieza = o.cintaPieza or "cinta_verde"
	esc.cinta.Image = C.Imagenes[pieza] or ""
	esc.cintaTxt.Text = o.cinta
	local st = esc.cintaTxt:FindFirstChildOfClass("UIStroke")
	if st then st.Color = pieza == "cinta_roja" and COL.cintaRojaBorde or COL.cintaVerdeBorde end
	esc.etiquetaSup.Text = o.etiqueta or T.cambianEn
	-- detalle o chips de contenido (pack)
	for _, ch in esc.contenido:GetChildren() do ch:Destroy() end
	esc.detalle.Visible = o.contenido == nil
	esc.detalle.Text = o.detalle or ""
	if o.contenido then
		local n, cw = #o.contenido, 196
		for i, c in o.contenido do
			local x = (P.DETALLE[3] - n * cw) / 2 + (i - 1) * cw
			K.img(esc.contenido, "chip_neutro", { x + 4, -4, cw - 8, 42 })
			K.arte(esc.contenido, c[1], { x + 10, -10, 52, 52 })
			K.texto(esc.contenido, c[2], { x + 64, 0, cw - 70, 34 }, 21, "etiqueta", COL.texto_1, Enum.TextXAlignment.Left)
		end
	end
	esc.comprado.Visible = comprado[o.id] == true
	esc.sello.Visible = not esc.comprado.Visible
	esc.etiqueta.Visible = not esc.comprado.Visible
	-- precio real + ancla honesta (asíncrono)
	esc.comprarTxt.Text = comprado[o.id] and T.verTienda or "…"
	esc.anclaTxt.Text, esc.anclaLbl.Visible, esc.anclaRaya.Visible = "", false, false
	task.spawn(function()
		local p = K.precio(o.productId, o.precioRef)
		if actual.heroe ~= o or comprado[o.id] then return end
		esc.comprarTxt.Text = textoPrecio(p)
		local a = K.ancla(o)
		if a and p and a > p then
			esc.anclaLbl.Text = o.anclaProductIds and T.porSeparado or T.antes
			esc.anclaTxt.Text = C.ROBUX .. " " .. K.miles(a)
			esc.anclaLbl.Visible, esc.anclaRaya.Visible = true, true
		end
	end)
end

local function rellenarArco(o)
	actual.arco = o
	esc.arco.Visible = o ~= nil
	if not o then return end
	esc.arcoArte.Image = C.Imagenes[o.arte] or ""
	esc.arcoTitulo.Text = o.titulo
	esc.arcoDetalle.Text = o.detalle or ""
	esc.arcoSello.Visible = o.sello and o.sello[1] ~= ""
	esc.arcoSelloTxt.Text = o.sello and o.sello[1] or ""
	esc.arcoPrecio.Text = "…"
	task.spawn(function()
		local p = K.precio(o.productId, o.precioRef)
		if actual.arco == o then esc.arcoPrecio.Text = textoPrecio(p) end
	end)
end

local function rellenarVitrina(o, info)
	actual.vitrina = o
	esc.vitrina.Visible = o ~= nil
	if not o then return end
	esc.vitrinaArte.Image = C.Imagenes[o.arte] or ""
	esc.vitrinaTitulo.Text = o.titulo
	local st = info and info.stock
	if st then
		esc.vitrinaStock.Text = st[1] > 0 and string.format(T.quedan, st[1], st[2]) or T.agotado
		esc.vitrinaBarra.Size = UDim2.fromOffset(math.max(24, 180 * st[1] / math.max(1, st[2])), 12)
	end
	esc.vitrinaPrecio.Text = "…"
	task.spawn(function()
		local p = K.precio(o.productId, o.precioRef)
		if actual.vitrina == o then esc.vitrinaPrecio.Text = textoPrecio(p) end
	end)
end

local function rellenarRegalo(rg)
	local disponible = rg and rg.disponible
	esc.ticketBoton.Visible = disponible == true
	esc.ticketVuelve.Visible = not disponible
	esc.ticketGrande.Text = disponible and T.gratis or T.reclamado
	esc.ticketGrande.TextSize = disponible and 46 or 34
	if rg and rg.proximo then esc.ticketVuelve.Text = string.format(T.vuelveEn, K.tiempo(rg.proximo - K.ahora())) end
	esc.ticket.Visible = C.RegaloDiario.activo
end

local function rellenarRepisa(filas: { string }, tiene: { [string]: boolean })
	actual.filas = filas
	for i, s in esc.repisa do
		local it = filas[i] and K.item(filas[i])
		s.arte.Visible, s.tag.Visible, s.toque.Visible = it ~= nil, it ~= nil, it ~= nil
		if it then
			s.arte.Image = C.Imagenes[it.arte] or ""
			s.precio.Text = K.miles(C.precioConDescuento(it))
			s.antes.Text = tostring(it.precioNotas)
			s.dto.Text = "−" .. it.descuento .. " %"
			s.tuya.Visible = tiene[it.id] == true
		end
	end
end

local function rellenar(e)
	if not e then return end
	rellenarHeroe(K.oferta(e.heroe))
	rellenarArco(K.oferta(e.arco))
	rellenarVitrina(K.oferta(e.vitrina), e.vitrinaInfo)
	rellenarRegalo(e.regalo)
	rellenarRepisa(e.filas or {}, e.tiene or {})
	esc.saldo.Text = K.miles(e.notas or 0)
end
K.EstadoCambio.Event:Connect(function(e) if gui.Enabled then rellenar(e) end end)

------------------------------------------------------------------ animaciones de ambiente (solo con la pantalla abierta)
local ambiente: { Tween } = {}
local function pararAmbiente()
	for _, t in ambiente do t:Cancel() end
	table.clear(ambiente)
end
local function bucle(obj, nombre, props, rep, rev, retardo)
	local t = K.tween(obj, nombre, props, retardo, rep, rev)
	if t then table.insert(ambiente, t) end
end
local function empezarAmbiente()
	esc.rayos.Rotation = 0
	bucle(esc.rayos, "rayosHeroe", { Rotation = 360 }, -1)
	for i, m in esc.motas do
		local y0 = m.Position.Y.Offset
		bucle(m, "halo", { Position = UDim2.fromOffset(m.Position.X.Offset, y0 - 30) }, -1, true, i * 0.13)
	end
	for i, d in esc.destellos do bucle(d, "halo", { ImageTransparency = 0.7 }, -1, true, i * 0.3) end
	bucle(esc.revRayos, "rayosHeroe", { Rotation = 360 }, -1)
end

------------------------------------------------------------------ abrir / cerrar
local abierta = false
local blur: BlurEffect? = nil
local origen = Vector2.zero
local touchGuiPrevio: boolean? = nil

local function viewport(): Vector2 return workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080) end

local function secuenciaEntrada()
	local S = C.SECUENCIA
	-- estado inicial
	esc.foco.ImageTransparency, esc.rayos.ImageTransparency, esc.charco.ImageTransparency = 1, 1, 1
	for _, m in esc.motas do m.ImageTransparency = 1 end
	for _, d in esc.destellos do d.ImageTransparency = 1 end
	esc.cartel.Position = UDim2.fromOffset(P.CARTEL[1] + P.CARTEL[3] / 2, -260)
	esc.cartel.Rotation = -6
	esc.escArte.Scale = 0.3
	esc.arte.Position = UDim2.fromOffset(P.ARTE[1] + P.ARTE[3] / 2, P.ARTE[2] + P.ARTE[4] + 60)
	esc.escSello.Scale = 1.6
	esc.sello.Rotation = 30
	esc.selloG.TextTransparency = 0
	esc.sello.Visible = esc.sello.Visible
	local tarjetas = { esc.arco, esc.ticket, esc.vitrina }
	local y0 = {}
	local base = { P.ARCO[2], P.TICKET[2], P.VITRINA[2] }
	for i, g in tarjetas do
		y0[i] = base[i]
		g.GroupTransparency = 1
		g.Position = UDim2.fromOffset(g.Position.X.Offset, y0[i] + 60)
	end
	for _, s in esc.repisa do s.esc.Scale = 0.01; s.tag.Rotation = s.rot0 + 18 end

	K.tween(esc.foco, "foco", { ImageTransparency = 0.1 }, S.foco)
	K.tween(esc.rayos, "foco", { ImageTransparency = 0 }, S.foco)
	K.tween(esc.charco, "foco", { ImageTransparency = 0.1 }, S.foco)
	for i, m in esc.motas do K.tween(m, "foco", { ImageTransparency = 0.2 + (i % 3) * 0.2 }, S.foco + i * 0.02) end
	K.tween(esc.cartel, "titulo", { Position = UDim2.fromOffset(P.CARTEL[1] + P.CARTEL[3] / 2, P.CARTEL[2]) }, S.titulo)
	K.tween(esc.cartel, "tituloBalanceo", { Rotation = 0 }, S.titulo)
	K.tween(esc.escArte, "heroe", { Scale = 1 }, S.heroe)
	K.tween(esc.arte, "heroe", { Position = UDim2.fromOffset(P.ARTE[1] + P.ARTE[3] / 2, P.ARTE[2] + P.ARTE[4]) }, S.heroe)
	for i, d in esc.destellos do K.tween(d, "foco", { ImageTransparency = 0 }, S.heroe + 0.1 + i * 0.05) end
	K.tween(esc.escSello, "sello", { Scale = 1 }, S.sello)
	K.tween(esc.sello, "sello", { Rotation = 12 }, S.sello)
	for i, g in tarjetas do
		K.tween(g, "tarjeta", { GroupTransparency = 0, Position = UDim2.fromOffset(g.Position.X.Offset, y0[i]) }, S.tarjetas + (i - 1) * C.ESCALON)
	end
	for i, s in esc.repisa do
		K.tween(s.esc, "repisa", { Scale = 1 }, S.repisa + (i - 1) * C.ESCALON_REPISA)
		K.tween(s.tag, "etiquetaBalanceo", { Rotation = s.rot0 }, S.repisa + 0.1 + (i - 1) * C.ESCALON_REPISA)
	end
end

local function abrir(desde: Vector2?)
	if abierta then return end
	abierta = true
	origen = desde or viewport() / 2
	local e = K.estado or K.pedirEstado()
	rellenar(e)
	gui.Enabled = true
	reescalar()
	-- ocultar botón de salto mientras está abierta
	local tg = pgui:FindFirstChild("TouchGui") :: ScreenGui?
	if tg then touchGuiPrevio = tg.Enabled; tg.Enabled = false end
	-- blur del mundo
	blur = Lighting:FindFirstChild("OfertasBlur") :: BlurEffect? or Instance.new("BlurEffect")
	local b = blur :: BlurEffect
	b.Name = "OfertasBlur"
	b.Size = 0
	b.Parent = Lighting
	K.tween(b, "velo", { Size = 18 })
	velo.ImageTransparency, oscuro.BackgroundTransparency = 1, 1
	K.tween(velo, "velo", { ImageTransparency = 0 })
	K.tween(oscuro, "velo", { BackgroundTransparency = 0.55 })
	-- MORPH: la pantalla crece desde el cofre
	local vp = viewport()
	marco.Position = UDim2.fromOffset(origen.X, origen.Y)
	escala.Scale = kFinal * 0.12
	K.tween(marco, "abrirMorph", { Position = UDim2.fromOffset(vp.X / 2, vp.Y / 2) })
	K.tween(escala, "abrirMorph", { Scale = kFinal })
	secuenciaEntrada()
	empezarAmbiente()
	ContextActionService:BindActionAtPriority("OfertasCerrar", function(_, estadoInput)
		if estadoInput == Enum.UserInputState.Begin then
			task.defer(function() (esc.cerrarFn :: any)() end)
		end
		return Enum.ContextActionResult.Sink
	end, false, 3000, Enum.KeyCode.Escape, Enum.KeyCode.ButtonB)
	R.Evento:FireServer("Abierto", { heroe = actual.heroe and actual.heroe.id })
end

local function cerrar()
	if not abierta then return end
	ContextActionService:UnbindAction("OfertasCerrar")
	esc.rev.Visible = false
	K.tween(marco, "cerrar", { Position = UDim2.fromOffset(origen.X, origen.Y) })
	K.tween(escala, "cerrar", { Scale = kFinal * 0.12 })
	K.tween(velo, "cerrar", { ImageTransparency = 1 })
	K.tween(oscuro, "cerrar", { BackgroundTransparency = 1 })
	if blur then K.tween(blur, "cerrar", { Size = 0 }) end
	K.esperar(C.Movimiento.cerrar[1])
	pararAmbiente()
	gui.Enabled = false
	if blur then blur:Destroy(); blur = nil end
	local tg = pgui:FindFirstChild("TouchGui") :: ScreenGui?
	if tg and touchGuiPrevio ~= nil then tg.Enabled = touchGuiPrevio end
	abierta = false
	K.Cerrada:Fire()
end
esc.cerrarFn = cerrar
esc.cerrar.Activated:Connect(cerrar)
K.Abrir.Event:Connect(abrir)

------------------------------------------------------------------ revelación tras comprar
local function revelar(o)
	if not o then return end
	esc.revArte.Image = C.Imagenes[o.arte] or ""
	esc.revDetalle.Text = o.recompensa.notas and string.format(T.notasAnadidas, K.miles(o.recompensa.notas)) or o.titulo
	esc.rev.Visible = true
	esc.revFondo.BackgroundTransparency = 1
	K.tween(esc.revFondo, "velo", { BackgroundTransparency = 0.35 })
	esc.revEsc.Scale = 0.2
	K.tween(esc.revEsc, "revelacion", { Scale = 1 }, 0.1)
	esc.revCinta.Size = UDim2.fromOffset(0, 96)
	esc.revCinta.Position = UDim2.fromOffset(600 + 960, 722)
	K.tween(esc.revCinta, "revelacion", { Size = UDim2.fromOffset(680, 96), Position = UDim2.fromOffset(600 + 620, 722) }, 0.3)
	local rng = Random.new()
	for _, m in esc.revMonedas do
		local a = rng:NextNumber(0, 2 * math.pi)
		local d = rng:NextNumber(260, 470)
		local s = rng:NextInteger(40, 86)
		m.Position = UDim2.fromOffset(600 + 960, 460)
		m.Size = UDim2.fromOffset(s * 0.4, s * 0.4)
		m.Rotation = 0
		K.tween(m, "monedas", { Position = UDim2.fromOffset(600 + 960 + math.cos(a) * d, 460 + math.sin(a) * d * 0.75),
			Size = UDim2.fromOffset(s, s), Rotation = rng:NextNumber(-40, 40) }, 0.15)
	end
end
esc.revBoton.Activated:Connect(function()
	esc.rev.Visible = false
end)

------------------------------------------------------------------ acciones
local function pedirCompra(o)
	if not o then return end
	if comprado[o.id] and o == actual.heroe then cerrar(); return end -- "Ver tienda": tu tienda abre aquí
	R.Evento:FireServer("ClicComprar", { oferta = o.id })
	local ok, res = pcall(function() return R.PedirCompra:InvokeServer(o.id) end)
	if not ok or not res or not res.ok then
		warn("[Ofertas] compra no disponible:", ok and res and res.motivo or "error")
	end
end
esc.comprar.Activated:Connect(function() pedirCompra(actual.heroe) end)
esc.arcoBoton.Activated:Connect(function() pedirCompra(actual.arco) end)
esc.vitrinaBoton.Activated:Connect(function() pedirCompra(actual.vitrina) end)

local function sacudir(obj: GuiObject, base: number)
	for _ = 1, 3 do
		local t = K.tween(obj, "sacudir", { Rotation = base + 8 })
		if t then t.Completed:Wait() end
		t = K.tween(obj, "sacudir", { Rotation = base - 8 })
		if t then t.Completed:Wait() end
	end
	obj.Rotation = base
end
for i, s in esc.repisa do
	s.toque.Activated:Connect(function()
		local id = actual.filas[i]
		if not id or s.tuya.Visible then return end
		local ok, res = pcall(function() return R.ComprarConNotas:InvokeServer(id) end)
		if ok and res and res.ok then
			s.tuya.Visible = true
			s.esc.Scale = 1.25
			K.tween(s.esc, "repisa", { Scale = 1 })
			esc.saldo.Text = K.miles(res.notas)
		elseif ok and res and res.motivo == "faltanNotas" then
			task.spawn(sacudir, s.tag, s.rot0)
			s.dto.Text = string.format(T.faltanNotas, K.miles(res.faltan))
			task.delay(2, function()
				local it = K.item(id)
				if it then s.dto.Text = "−" .. it.descuento .. " %" end
			end)
		end
	end)
end

esc.ticketBoton.Activated:Connect(function()
	local ok, res = pcall(function() return R.ReclamarRegalo:InvokeServer() end)
	if ok and res and res.ok then
		local esct = Instance.new("UIScale")
		esct.Parent = esc.ticketArte
		esct.Scale = 1.3
		K.tween(esct, "revelacion", { Scale = 1 })
		esc.saldo.Text = K.miles(res.notas)
		rellenarRegalo({ disponible = false, proximo = res.proximo })
	end
end)

R.Actualizar.OnClientEvent:Connect(function(msg)
	if typeof(msg) ~= "table" or msg.tipo ~= "concedida" then return end
	local o = K.oferta(msg.oferta)
	if not o then return end
	if not o.repetible then comprado[o.id] = true end
	if abierta then
		revelar(o)
		if o == actual.heroe and comprado[o.id] then rellenarHeroe(o) end
	end
end)

-- reloj de la etiqueta colgante
task.spawn(function()
	while true do
		if abierta and K.estado then
			local e = K.estado
			local fin = e.finHeroe or e.finRotacion
			local resto = fin and (fin - K.ahora()) or 0
			esc.etiquetaTiempo.Text = K.tiempo(resto)
			local urg = resto < C.Frecuencia.urgenteBajoSeg
			esc.etiquetaImg.Image = C.Imagenes[urg and "etiqueta_tiempo_urgente" or "etiqueta_tiempo"] or ""
			if resto <= 0 then K.pedirEstado() end
		end
		task.wait(1)
	end
end)
