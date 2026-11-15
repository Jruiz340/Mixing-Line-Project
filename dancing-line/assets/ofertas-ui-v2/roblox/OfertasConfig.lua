--[[
	OfertasConfig  (ModuleScript)  ->  ReplicatedStorage/Ofertas/OfertasConfig          · OFERTAS v2
	Botón-cofre en el HUD + PANTALLA PROPIA de ofertas (escenario con foco, sello, tarjetas y repisa).
	Generado por scripts/make_config2.py: Layout y Piezas salen de los MISMOS números que dibujan los mockups.

	REGLAS DE ORO (no romper):
	  1. Precios en Robux SIEMPRE de MarketplaceService:GetProductInfoAsync. 'precioRef' es solo para Studio/mockups.
	  2. Precio tachado (ancla) SOLO si existe de verdad (producto normal 'anclaProductId' / suma real 'anclaProductIds').
	  3. Temporizadores honestos: la oferta termina cuando dice y rota a OTRA oferta real. Nunca se reinicia el mismo contador.
	  4. Stock limitado SOLO si es real (contador global en el servidor).
	  5. Copia apta para todas las edades: "Ver tienda", "Cambian en…". Prohibido "¡COMPRA YA!", "ÚLTIMA OPORTUNIDAD".
	  6. Una sola estrella por pantalla: el HÉROE con foco y el ÚNICO botón dorado lleno. Lo demás es secundario (botón oscuro).
	  7. No dibujamos el logo de Robux: glifo C.ROBUX (utf8.char(0xE002)) en las fuentes de Roblox.
]]
local C = {}
C.VERSION = 2
C.DISENO = { W = 1920, H = 1080, MIN_W = 1440 }
-- Botón HUD: k = min(alto/1080, ancho/1440), anclado a la DERECHA (x de diseño sobre 1920).
-- Pantalla:  marco 1920x1080 centrado, k = min(ancho/1920, alto/1080). La viga y el velo cubren TODO el ancho.

-- 1) IDs: sube ui_png/, arte/ e iconos/ y pega "rbxassetid://..." (vacío = se dibuja un hueco gris para probar en Studio)
C.Imagenes = {
	boton_disco = "", -- ui_png/boton_disco.png
	boton_disco_presionado = "", -- ui_png/boton_disco_presionado.png
	boton_halo = "", -- ui_png/boton_halo.png
	boton_rayos = "", -- ui_png/boton_rayos.png
	cinta_verde = "", -- ui_png/cinta_verde.png
	cinta_oro = "", -- ui_png/cinta_oro.png
	cinta_roja = "", -- ui_png/cinta_roja.png
	chip_tiempo = "", -- ui_png/chip_tiempo.png
	chip_tiempo_urgente = "", -- ui_png/chip_tiempo_urgente.png
	velo = "", -- ui_png/velo.png
	viga = "", -- ui_png/viga.png
	foco = "", -- ui_png/foco.png
	haz = "", -- ui_png/haz.png
	rayos_heroe = "", -- ui_png/rayos_heroe.png
	charco_luz = "", -- ui_png/charco_luz.png
	mota = "", -- ui_png/mota.png
	destello = "", -- ui_png/destello.png
	etiqueta_tiempo = "", -- ui_png/etiqueta_tiempo.png
	etiqueta_tiempo_urgente = "", -- ui_png/etiqueta_tiempo_urgente.png
	etiqueta_precio = "", -- ui_png/etiqueta_precio.png
	ticket = "", -- ui_png/ticket.png
	tarjeta_arco = "", -- ui_png/tarjeta_arco.png
	vitrina = "", -- ui_png/vitrina.png
	letrero_peq = "", -- ui_png/letrero_peq.png
	sello_tinta_verde = "", -- ui_png/sello_tinta_verde.png
	sello_tinta_rojo = "", -- ui_png/sello_tinta_rojo.png
	boton_primario = "", -- ui_png/boton_primario.png
	boton_primario_presionado = "", -- ui_png/boton_primario_presionado.png
	boton_primario_desactivado = "", -- ui_png/boton_primario_desactivado.png
	boton_secundario = "", -- ui_png/boton_secundario.png
	boton_secundario_presionado = "", -- ui_png/boton_secundario_presionado.png
	hud_pildora = "", -- ui_png/hud_pildora.png
	hud_panel = "", -- ui_png/hud_panel.png
	chip_oro_lleno = "", -- ui_png/chip_oro_lleno.png
	boton_icono = "", -- ui_png/boton_icono.png
	avatar_aro = "", -- ui_png/avatar_aro.png
	avatar_vacio = "", -- ui_png/avatar_vacio.png
	slot_robux = "", -- ui_png/slot_robux.png
	progreso_pista = "", -- ui_png/progreso_pista.png
	progreso_relleno = "", -- ui_png/progreso_relleno.png
	chip_neutro = "", -- ui_png/chip_neutro.png
	boton_circular = "", -- ui_png/boton_circular.png
	arte_acero = "", -- arte/arte_acero.png
	arte_bolsa_notas = "", -- arte/arte_bolsa_notas.png
	arte_caja_notas = "", -- arte/arte_caja_notas.png
	arte_cartel = "", -- arte/arte_cartel.png
	arte_cofre_abierto = "", -- arte/arte_cofre_abierto.png
	arte_cofre_cerrado = "", -- arte/arte_cofre_cerrado.png
	arte_cofre_entreabierto = "", -- arte/arte_cofre_entreabierto.png
	arte_corchea = "", -- arte/arte_corchea.png
	arte_estante = "", -- arte/arte_estante.png
	arte_farol_dorado = "", -- arte/arte_farol_dorado.png
	arte_farolillo = "", -- arte/arte_farolillo.png
	arte_gafas_sol = "", -- arte/arte_gafas_sol.png
	arte_moneda_nota = "", -- arte/arte_moneda_nota.png
	arte_nenufar = "", -- arte/arte_nenufar.png
	arte_neon_lima = "", -- arte/arte_neon_lima.png
	arte_pedestal = "", -- arte/arte_pedestal.png
	arte_pocion_x2 = "", -- arte/arte_pocion_x2.png
	arte_regalo = "", -- arte/arte_regalo.png
	arte_sello_cera = "", -- arte/arte_sello_cera.png
	ic_acero = "", -- iconos/ic_acero.png (blanco, se tiñe)
	ic_bandera = "", -- iconos/ic_bandera.png (blanco, se tiñe)
	ic_buscar = "", -- iconos/ic_buscar.png (blanco, se tiñe)
	ic_caida = "", -- iconos/ic_caida.png (blanco, se tiñe)
	ic_candado = "", -- iconos/ic_candado.png (blanco, se tiñe)
	ic_casa = "", -- iconos/ic_casa.png (blanco, se tiñe)
	ic_cerrar = "", -- iconos/ic_cerrar.png (blanco, se tiñe)
	ic_check = "", -- iconos/ic_check.png (blanco, se tiñe)
	ic_chevron_abajo = "", -- iconos/ic_chevron_abajo.png (blanco, se tiñe)
	ic_chevron_arriba = "", -- iconos/ic_chevron_arriba.png (blanco, se tiñe)
	ic_chevron_der = "", -- iconos/ic_chevron_der.png (blanco, se tiñe)
	ic_chevron_izq = "", -- iconos/ic_chevron_izq.png (blanco, se tiñe)
	ic_codigo = "", -- iconos/ic_codigo.png (blanco, se tiñe)
	ic_cofre = "", -- iconos/ic_cofre.png (blanco, se tiñe)
	ic_comunidad = "", -- iconos/ic_comunidad.png (blanco, se tiñe)
	ic_copiar = "", -- iconos/ic_copiar.png (blanco, se tiñe)
	ic_corazon = "", -- iconos/ic_corazon.png (blanco, se tiñe)
	ic_corona = "", -- iconos/ic_corona.png (blanco, se tiñe)
	ic_creador = "", -- iconos/ic_creador.png (blanco, se tiñe)
	ic_diamante = "", -- iconos/ic_diamante.png (blanco, se tiñe)
	ic_dueno = "", -- iconos/ic_dueno.png (blanco, se tiñe)
	ic_editor = "", -- iconos/ic_editor.png (blanco, se tiñe)
	ic_estrella = "", -- iconos/ic_estrella.png (blanco, se tiñe)
	ic_estrella_vacia = "", -- iconos/ic_estrella_vacia.png (blanco, se tiñe)
	ic_etiqueta = "", -- iconos/ic_etiqueta.png (blanco, se tiñe)
	ic_fama = "", -- iconos/ic_fama.png (blanco, se tiñe)
	ic_fuego = "", -- iconos/ic_fuego.png (blanco, se tiñe)
	ic_gafas = "", -- iconos/ic_gafas.png (blanco, se tiñe)
	ic_guia = "", -- iconos/ic_guia.png (blanco, se tiñe)
	ic_info = "", -- iconos/ic_info.png (blanco, se tiñe)
	ic_jugar = "", -- iconos/ic_jugar.png (blanco, se tiñe)
	ic_linea = "", -- iconos/ic_linea.png (blanco, se tiñe)
	ic_logros = "", -- iconos/ic_logros.png (blanco, se tiñe)
	ic_mapear = "", -- iconos/ic_mapear.png (blanco, se tiñe)
	ic_mas = "", -- iconos/ic_mas.png (blanco, se tiñe)
	ic_mas_opciones = "", -- iconos/ic_mas_opciones.png (blanco, se tiñe)
	ic_musica = "", -- iconos/ic_musica.png (blanco, se tiñe)
	ic_neon = "", -- iconos/ic_neon.png (blanco, se tiñe)
	ic_niveles = "", -- iconos/ic_niveles.png (blanco, se tiñe)
	ic_nota = "", -- iconos/ic_nota.png (blanco, se tiñe)
	ic_papelera = "", -- iconos/ic_papelera.png (blanco, se tiñe)
	ic_partidas = "", -- iconos/ic_partidas.png (blanco, se tiñe)
	ic_perfil = "", -- iconos/ic_perfil.png (blanco, se tiñe)
	ic_persona_sola = "", -- iconos/ic_persona_sola.png (blanco, se tiñe)
	ic_premium = "", -- iconos/ic_premium.png (blanco, se tiñe)
	ic_proximamente = "", -- iconos/ic_proximamente.png (blanco, se tiñe)
	ic_rayo = "", -- iconos/ic_rayo.png (blanco, se tiñe)
	ic_records = "", -- iconos/ic_records.png (blanco, se tiñe)
	ic_regalo = "", -- iconos/ic_regalo.png (blanco, se tiñe)
	ic_reloj = "", -- iconos/ic_reloj.png (blanco, se tiñe)
	ic_revisar = "", -- iconos/ic_revisar.png (blanco, se tiñe)
	ic_tienda = "", -- iconos/ic_tienda.png (blanco, se tiñe)
	ic_volumen = "", -- iconos/ic_volumen.png (blanco, se tiñe)
}
C.ROBUX = utf8.char(0xE002)

-- 2) Piezas: ScaleType + SliceCenter (Rect minX,minY,maxX,maxY) + pad (la imagen va en x-pad, y-pad, w+2pad, h+2pad)
C.Piezas = {
	boton_disco = { tipo = "Fit", slice = nil, pad = 0, w = 220, h = 220 }, -- Base redonda del botón (madera + aro de oro)
	boton_disco_presionado = { tipo = "Fit", slice = nil, pad = 0, w = 220, h = 220 }, -- Base presionada
	boton_halo = { tipo = "Fit", slice = nil, pad = 0, w = 360, h = 360 }, -- Halo cálido detrás del cofre
	boton_rayos = { tipo = "Fit", slice = nil, pad = 0, w = 420, h = 420 }, -- Rayos del estado de atención
	cinta_verde = { tipo = "Slice", slice = Rect.new(52, 24, 236, 44), pad = 0, w = 288, h = 68 }, -- Cinta OFERTAS / nombre del héroe (verde bosque, filo oro)
	cinta_oro = { tipo = "Slice", slice = Rect.new(52, 24, 236, 44), pad = 0, w = 288, h = 68 }, -- Cinta en estado < 1 h / banner ¡ES TUYO!
	cinta_roja = { tipo = "Slice", slice = Rect.new(52, 24, 236, 44), pad = 0, w = 288, h = 68 }, -- Cinta PACK INICIAL (cera)
	chip_tiempo = { tipo = "Slice", slice = Rect.new(24, 24, 184, 20), pad = 4, w = 208, h = 44 }, -- Chip de tiempo bajo la cinta
	chip_tiempo_urgente = { tipo = "Slice", slice = Rect.new(24, 24, 184, 20), pad = 4, w = 208, h = 44 }, -- Chip < 1 h
	velo = { tipo = "Stretch", slice = nil, pad = 0, w = 480, h = 270 }, -- Viñeta oscura a pantalla completa (sobre el mundo con BlurEffect)
	viga = { tipo = "Tile", slice = nil, pad = 0, w = 256, h = 56 }, -- Viga superior (Tile, TileSize 256x56) de la que cuelgan cartel y etiquetas
	foco = { tipo = "Stretch", slice = nil, pad = 0, w = 700, h = 900 }, -- Cono de luz del escenario
	haz = { tipo = "Stretch", slice = nil, pad = 0, w = 420, h = 1080 }, -- Haz vertical de la revelación post-compra
	rayos_heroe = { tipo = "Fit", slice = nil, pad = 0, w = 1024, h = 1024 }, -- Rayos detrás del héroe (giran 60 s)
	charco_luz = { tipo = "Stretch", slice = nil, pad = 0, w = 600, h = 170 }, -- Charco de luz sobre el pedestal
	mota = { tipo = "Fit", slice = nil, pad = 0, w = 48, h = 48 }, -- Partícula de polvo dorado
	destello = { tipo = "Fit", slice = nil, pad = 0, w = 64, h = 64 }, -- Destello
	etiqueta_tiempo = { tipo = "Fit", slice = nil, pad = 0, w = 220, h = 156 }, -- Etiqueta colgante del temporizador
	etiqueta_tiempo_urgente = { tipo = "Fit", slice = nil, pad = 0, w = 220, h = 156 }, -- Etiqueta < 1 h (oro)
	etiqueta_precio = { tipo = "Fit", slice = nil, pad = 0, w = 148, h = 132 }, -- Etiqueta de precio en la repisa
	ticket = { tipo = "Fit", slice = nil, pad = 0, w = 408, h = 218 }, -- Ticket de regalo diario (se rota −5°)
	tarjeta_arco = { tipo = "Fit", slice = nil, pad = 0, w = 332, h = 552 }, -- Tarjeta alta con arco (bundle / boost)
	vitrina = { tipo = "Fit", slice = nil, pad = 0, w = 412, h = 312 }, -- Vitrina de edición limitada
	letrero_peq = { tipo = "Slice", slice = Rect.new(40, 30, 220, 50), pad = 0, w = 260, h = 80 }, -- Letrero pequeño CON NOTAS
	sello_tinta_verde = { tipo = "Fit", slice = nil, pad = 0, w = 200, h = 200 }, -- Sello de tinta TUYA (texto por código)
	sello_tinta_rojo = { tipo = "Fit", slice = nil, pad = 0, w = 260, h = 260 }, -- Sello COMPRADO / RECLAMADO
	boton_primario = { tipo = "Slice", slice = Rect.new(44, 44, 388, 100), pad = 16, w = 432, h = 144 }, -- Compartida (sistema ui-juego)
	boton_primario_presionado = { tipo = "Slice", slice = Rect.new(44, 44, 388, 100), pad = 16, w = 432, h = 144 }, -- Compartida (sistema ui-juego)
	boton_primario_desactivado = { tipo = "Slice", slice = Rect.new(44, 44, 388, 100), pad = 16, w = 432, h = 144 }, -- Compartida (sistema ui-juego)
	boton_secundario = { tipo = "Slice", slice = Rect.new(44, 44, 388, 100), pad = 16, w = 432, h = 144 }, -- Compartida (sistema ui-juego)
	boton_secundario_presionado = { tipo = "Slice", slice = Rect.new(44, 44, 388, 100), pad = 16, w = 432, h = 144 }, -- Compartida (sistema ui-juego)
	hud_pildora = { tipo = "Slice", slice = Rect.new(54, 51, 298, 53), pad = 16, w = 352, h = 104 }, -- Compartida (sistema ui-juego)
	hud_panel = { tipo = "Slice", slice = Rect.new(42, 42, 438, 630), pad = 16, w = 480, h = 672 }, -- Compartida (sistema ui-juego)
	chip_oro_lleno = { tipo = "Slice", slice = Rect.new(24, 21, 100, 23), pad = 2, w = 124, h = 44 }, -- Compartida (sistema ui-juego)
	boton_icono = { tipo = "Slice", slice = Rect.new(42, 42, 118, 118), pad = 16, w = 160, h = 160 }, -- Compartida (sistema ui-juego)
	avatar_aro = { tipo = "Fit", slice = nil, pad = 0, w = 104, h = 104 }, -- Compartida (sistema ui-juego)
	avatar_vacio = { tipo = "Fit", slice = nil, pad = 0, w = 256, h = 256 }, -- Compartida (sistema ui-juego)
	slot_robux = { tipo = "Fit", slice = nil, pad = 0, w = 40, h = 40 }, -- Compartida (sistema ui-juego)
	progreso_pista = { tipo = "Slice", slice = Rect.new(10, 7, 390, 9), pad = 0, w = 400, h = 16 }, -- Compartida (sistema ui-juego)
	progreso_relleno = { tipo = "Slice", slice = Rect.new(10, 7, 390, 9), pad = 0, w = 400, h = 16 }, -- Compartida (sistema ui-juego)
	chip_neutro = { tipo = "Slice", slice = Rect.new(24, 21, 100, 23), pad = 2, w = 124, h = 44 }, -- Compartida (sistema ui-juego)
	boton_circular = { tipo = "Slice", slice = Rect.new(47, 47, 49, 49), pad = 16, w = 96, h = 96 }, -- Compartida (sistema ui-juego)
}

-- 3) Layout en px de diseño. { x, y, w, h }.  BOTON: x sobre 1920 anclado a la derecha.  PANT: marco 1920x1080.
C.Layout = {
	BOTON = {
		HIT = { 1676, 150, 240, 262 },
		HALO = { 1616, 100, 360, 360 },
		RAYOS = { 1586, 70, 420, 420 },
		DISCO = { 1704, 178, 184, 184 },
		COFRE = { 1720, 170, 152, 150 },
		CINTA = { 1662, 318, 268, 56 },
		TIEMPO = { 1740, 376, 112, 36 },
		CONTADOR = { 1848, 160, 60, 60 },
		AVISO = { 1430, 214, 232, 60 },
	},
	PANT = {
		VIGA = { 0, 0, 1920, 56 },
		CARTEL = { 690, 0, 540, 309 },
		TITULO = { 690, 150, 540, 110 },
		CERRAR = { 1772, 72, 104, 104 },
		SALDO = { 1440, 88, 300, 72 },
		FOCO = { 290, 40, 700, 880 },
		RAYOS = { 190, 90, 900, 900 },
		PEDESTAL = { 330, 630, 620, 304 },
		CHARCO = { 420, 640, 440, 110 },
		ARTE = { 410, 236, 460, 460 },
		SELLO = { 800, 250, 190, 190 },
		CINTA = { 330, 762, 620, 82 },
		DETALLE = { 330, 846, 620, 32 },
		ETIQUETA = { 214, 856, 220, 156 },
		COMPRAR = { 490, 892, 300, 104 },
		ANCLA = { 806, 918, 150, 52 },
		ARCO = { 1110, 190, 300, 520 },
		ARCO_ARTE = { 1160, 222, 200, 240 },
		ARCO_SELLO = { 1306, 200, 104, 104 },
		ARCO_TITULO = { 1110, 480, 300, 48 },
		ARCO_DETALLE = { 1110, 528, 300, 30 },
		ARCO_BOTON = { 1150, 598, 220, 72 },
		TICKET = { 1450, 190, 408, 218 },
		TICKET_ROT = -5,
		VITRINA = { 1450, 420, 412, 312 },
		ESTANTE = { 1110, 836, 730, 130 },
		LETRERO = { 1124, 784, 196, 58 },
		REPISA = { { 1350, 709, 140, 160, 1420 }, { 1505, 756, 170, 115, 1590 }, { 1705, 704, 110, 165, 1760 } }, -- {x, y, w, h, centroEtiqueta}
		REPISA_TAG_Y = 906,
	},
}

C.Colores = {
	fondo = Color3.fromHex("#140E0A"), -- Fondo de menús (más profundo)
	superficie_1 = Color3.fromHex("#2A1D15"), -- Panel principal
	superficie_2 = Color3.fromHex("#36261C"), -- Tarjetas, filas
	superficie_3 = Color3.fromHex("#46322A"), -- Elevado / presionado / campos
	hud = Color3.fromHex("#1A120D"), -- HUD sobre el mundo (82 % opaco)
	linea = Color3.fromHex("#5A4434"), -- Bordes y divisores sutiles
	texto_1 = Color3.fromHex("#F4E6CC"), -- Texto principal
	texto_2 = Color3.fromHex("#C4AE90"), -- Texto secundario
	texto_3 = Color3.fromHex("#8C7864"), -- Texto terciario / desactivado
	oro = Color3.fromHex("#E2B04A"), -- ACENTO 1: acción principal, moneda, selección
	oro_oscuro = Color3.fromHex("#A87A22"), -- Labio inferior del botón dorado
	oro_claro = Color3.fromHex("#F6D58A"), -- Brillo del oro
	verde = Color3.fromHex("#5E9A4B"), -- ACENTO 2: éxito, tuyo, activado
	verde_oscuro = Color3.fromHex("#3C6A30"), -- Labio del verde
	rojo = Color3.fromHex("#D0574A"), -- Solo acciones destructivas (Borrar)
	rojo_oscuro = Color3.fromHex("#8E2F24"), -- Labio del rojo
	oscuro = Color3.fromRGB(42, 29, 21),      -- texto sobre oro
	tinta = Color3.fromRGB(58, 36, 20),       -- texto sobre pergamino (etiquetas, ticket)
	tintaSuave = Color3.fromRGB(122, 84, 50),
	verdeTinta = Color3.fromRGB(47, 107, 58),
	cera = Color3.fromRGB(184, 50, 58),        -- rojo lacre de la marca (sello de VALOR). No es color de error.
	ceraSombra = Color3.fromRGB(90, 14, 20),
	cintaVerdeBorde = Color3.fromRGB(20, 54, 26),
	cintaRojaBorde = Color3.fromRGB(74, 10, 16),
	dorado = Color3.fromRGB(246, 213, 138),
	descuento = Color3.fromRGB(176, 96, 30),
}
-- Mockups: títulos en Lilita One. En Roblox: FredokaOne (más cercana integrada). Texto: BuilderSans.
C.Fuentes = {
	titulo = Font.new("rbxasset://fonts/families/FredokaOne.json"),
	texto = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Medium),
	etiqueta = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold),
}

-- 4) Ritmo del botón: el cofre rebota con el pulso de la música del lobby
C.Ritmo = {
	bpm = 122,                -- pon el BPM real de tu tema del lobby
	sonido = "",              -- ruta opcional a un Sound (p. ej. "SoundService.Lobby"): si suena, se usa su TimePosition
	amplitud = 0.06,          -- 6 % de escala en el golpe
	soloEnLobby = true,       -- con el atributo EnNivel = true en LocalPlayer el botón se oculta
}

-- 5) Movimiento: { duración, EasingStyle, EasingDirection }   (NN/g: 100–500 ms; los bucles de ambiente son la excepción)
C.Movimiento = {
	presion = { 0.08, "Quad", "Out" },        -- cofre 1 -> 0.92, disco oscuro
	soltar = { 0.18, "Back", "Out" },
	atencionTapa = { 0.40, "Back", "Out" },   -- tapa entreabierta + rayos aparecen
	rayosBoton = { 12, "Linear", "InOut" },   -- 360° en 12 s, solo en atención (máx. C.Frecuencia.atencionCiclos)
	halo = { 1.6, "Sine", "InOut" },          -- halo respira
	aviso = { 0.25, "Quint", "Out" },         -- píldora "¡Oferta nueva!"
	abrirMorph = { 0.35, "Quint", "Out" },    -- la pantalla crece DESDE el cofre: escala 0.12 -> 1 y posición botón -> centro
	velo = { 0.25, "Quad", "Out" },           -- velo + blur 0 -> 18
	foco = { 0.20, "Quad", "Out" },
	titulo = { 0.50, "Back", "Out" },         -- letrero cae desde y -260 con balanceo
	tituloBalanceo = { 1.2, "Elastic", "Out" },
	heroe = { 0.45, "Back", "Out" },          -- item 0.3 -> 1 (pasa por 1.08) y sube 60 px
	sello = { 0.22, "Back", "Out" },          -- sello golpea: escala 1.6 -> 1, rotación 30° -> 12°
	tarjeta = { 0.32, "Quint", "Out" },       -- tarjetas: y +60 -> 0, GroupTransparency 1 -> 0, separadas C.ESCALON
	repisa = { 0.28, "Back", "Out" },         -- objetos de la repisa saltan (0.05 s entre ellos)
	etiquetaBalanceo = { 1.2, "Elastic", "Out" },
	rayosHeroe = { 60, "Linear", "InOut" },   -- 360° en 60 s mientras la pantalla está abierta
	cerrar = { 0.22, "Quint", "In" },
	revelacion = { 0.45, "Back", "Out" },
	monedas = { 0.7, "Quint", "Out" },
	sacudir = { 0.06, "Sine", "InOut" },      -- "te faltan notas": etiqueta tiembla 3 veces
}
C.ESCALON = 0.08
C.ESCALON_REPISA = 0.05
C.SECUENCIA = { velo = 0, foco = 0.35, titulo = 0.47, heroe = 0.62, sello = 0.87, tarjetas = 0.97, repisa = 1.25 }
function C.tween(nombre: string, repeticiones: number?, reversa: boolean?, retardo: number?)
	local m = C.Movimiento[nombre]
	return TweenInfo.new(m[1], Enum.EasingStyle[m[2]], Enum.EasingDirection[m[3]], repeticiones or 0, reversa or false, retardo or 0)
end

-- 6) Frecuencia: se nota sin acosar
C.Frecuencia = {
	atencionSoloSiHayNueva = true,   -- el cofre entreabre la tapa SOLO con oferta no vista
	atencionCiclos = 3,              -- el halo respira 3 veces y queda quieto (el rebote al pulso sigue)
	avisoSeg = 3,                    -- píldora "¡Oferta nueva!" 3 s, 1 vez por oferta nueva
	abrirSolaAlEntrar = false,       -- v2: la pantalla NUNCA se abre sola (el botón ya llama la atención)
	urgenteBajoSeg = 3600,           -- < 1 h: cinta y etiqueta en oro (sin rojo, sin parpadeo)
	maxContextualesPorSesion = 1,
	minutosAntesDePrimeraOferta = 5, -- jugador nuevo: el botón aparece a los 5 min
	ocultarFilasTuyas = false,       -- false = se muestran con sello "TUYA" (honesto)
}

-- 7) Rotación global (igual para todos). Ranura = floor((ahora - epoca) / periodo)
C.Rotacion = { epocaUtc = 1767225600, periodoSeg = 4 * 3600 } -- 2026-01-01 00:00 UTC, cada 4 h

-- 8) Regalo diario (gratis): el ticket de la derecha. Entrega real en el servidor, 1 vez cada 'cadaSeg'.
C.RegaloDiario = { activo = true, notas = 25, cadaSeg = 20 * 3600 }

-- 9) Ofertas con Robux (productos de desarrollador). sello = { grande, pequeño } -> sello de cera de VALOR
C.Ofertas = {
	{
		id = "notas_650", productId = 0, anclaProductId = 0, -- ancla = producto normal de 650 notas de la Tienda
		precioRef = 59, recompensa = { notas = 650 },
		arte = "arte_bolsa_notas", titulo = "650 notas", cinta = "650 NOTAS", detalle = "500 + 150 de regalo  ·  mejor precio por nota",
		sello = { "+30 %", "NOTAS" }, ranura = "heroe", repetible = true,
	},
	{
		id = "notas_x2_45", productId = 0, anclaProductId = 0,
		precioRef = 49, recompensa = { boost = "notas_x2", minutos = 45 },
		arte = "arte_pocion_x2", titulo = "Notas x2", cinta = "NOTAS x2", detalle = "45 min en vez de 30",
		sello = { "+50 %", "" }, ranura = "arco", repetible = true,
	},
	{
		id = "pack_bosque", productId = 0, anclaProductIds = { 0, 0, 0 }, -- suma REAL "por separado"
		precioRef = 79, anclaRef = 237, recompensa = { notas = 1200, articulo = "farolillo", boost = "notas_x2", minutos = 30 },
		arte = "arte_cofre_abierto", titulo = "Pack del Bosque", cinta = "PACK DEL BOSQUE", cintaPieza = "cinta_roja",
		contenido = { { "arte_moneda_nota", "1 200 notas" }, { "arte_farolillo", "Farolillo" }, { "arte_pocion_x2", "x2 · 30 min" } },
		sello = { "x3", "VALOR" }, etiqueta = "SOLO 1 VEZ", ranura = "heroe",
		limitePorJugador = 1, ventanaPorJugadorSeg = 72 * 3600,
	},
	{
		id = "farolillo_dorado", productId = 0,
		precioRef = 99, recompensa = { articulo = "farolillo_dorado" },
		arte = "arte_farol_dorado", titulo = "Farolillo dorado", cinta = "FAROLILLO DORADO", detalle = "Estela + luz para tu línea",
		sello = { "NUEVO", "" }, etiqueta = "EDICIÓN LIMITADA", ranura = "vitrina",
		limitePorJugador = 1, stockGlobal = 500, inicioUtc = 1794787200, finUtc = 1795392000, -- 2026-11-16 a 2026-11-23 00:00 UTC
	},
}

-- 10) Repisa CON NOTAS (3 por rotación). precio final = redondeo(precioNotas * (1 - d/100) / 5) * 5
C.ConNotas = {
	porRotacion = 3,
	pool = {
		{ id = "corchea", nombre = "Corchea", arte = "arte_corchea", precioNotas = 250, descuento = 50 },
		{ id = "nenufar", nombre = "Nenúfar", arte = "arte_nenufar", precioNotas = 500, descuento = 40 },
		{ id = "farolillo", nombre = "Farolillo del bosque", arte = "arte_farolillo", precioNotas = 600, descuento = 30 },
		{ id = "neon_lima", nombre = "Neón Lima", arte = "arte_neon_lima", precioNotas = 300, descuento = 50 },
		{ id = "gafas_sol", nombre = "Gafas de sol", arte = "arte_gafas_sol", precioNotas = 300, descuento = 40 },
		{ id = "acero", nombre = "Acero", arte = "arte_acero", precioNotas = 400, descuento = 30 },
	},
}
function C.precioConDescuento(item)
	return math.floor(item.precioNotas * (1 - item.descuento / 100) / 5 + 0.5) * 5
end

-- 11) Personalización como DATOS (la 1.ª regla que cumple elige el HÉROE). Ver OfertasServer.cumple
C.Reglas = {
	{ id = "pack_inicial", heroe = "pack_bosque", prioridad = 100,
		cuando = { nuncaComproRobux = true, sesionesMin = 2, minutosTotalesMin = 10, noTiene = "pack_bosque" } },
	{ id = "le_faltan_notas", heroe = "notas_650", prioridad = 80, cuando = { faltanNotasParaDeseado = true } },
	{ id = "tras_fallar", heroe = "notas_x2_45", prioridad = 70, cuando = { fallosSeguidosMin = 3, contextual = true } },
	{ id = "por_defecto", heroe = "notas_650", prioridad = 0, cuando = {} },
}
C.ARCO_POR_DEFECTO = "notas_x2_45"      -- si el héroe ya es esta, el arco muestra "notas_650"
C.VITRINA = "farolillo_dorado"          -- edición limitada en la vitrina (si está en ventana y con stock); si no, la vitrina se oculta

-- 12) A/B determinista por UserId
C.AB = {
	experimento = "ofertas_v2",
	variantes = {
		{ id = "A", peso = 50, ritmo = true },  -- cofre rebota al pulso
		{ id = "B", peso = 50, ritmo = false }, -- cofre quieto (solo halo)
	},
}
C.Politicas = { ofertasAleatorias = false, confirmarDobleSobre = 0 }

C.Textos = {
	boton = "OFERTAS", titulo = "OFERTAS", avisoNueva = "¡Oferta nueva!", cambianEn = "CAMBIAN EN", terminaEn = "TERMINA EN",
	quedan = "Quedan %d de %d", agotado = "Agotado", conNotas = "CON NOTAS", tuya = "TUYA", comprado = "COMPRADO",
	esTuyo = "¡ES TUYO!", gracias = "Gracias por apoyar el juego", genial = "Genial", verTienda = "Ver tienda",
	antes = "antes", porSeparado = "por separado", faltanNotas = "Te faltan %s notas",
	regaloDiario = "REGALO DIARIO", gratis = "Gratis", reclamar = "Reclamar", reclamado = "¡Reclamado!", vuelveEn = "Vuelve en %s",
	notasAnadidas = "+%s notas añadidas a tu saldo", edicionLimitada = "EDICIÓN LIMITADA",
}
return C
