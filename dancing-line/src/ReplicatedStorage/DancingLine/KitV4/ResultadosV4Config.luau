--[[
	ResultadosV4Config  (ModuleScript)                                                  · Mixing Line · v4
	Fin de nivel (completado / caída / perfecto), pausa y botón de pausa del HUD.
	Se muestra sobre el nivel desenfocado (C.Blur).
	Generado desde los MISMOS números que dibujan los mockups. Se construye con Kit3 (KitV4/Kit3) + BitmapText.
	Reglas: datos reales (nada de precios, descuentos o temporizadores falsos), Robux = C.ROBUX, un solo botón dorado.
]]
local C = {}
C.VERSION = 4
C.DISENO = { W = 1920, H = 1080 }
C.ROBUX = utf8.char(0xE002)
C.Imagenes = {
	boton_disco = "rbxassetid://111768781932553", -- ui_png/boton_disco.png
	boton_disco_presionado = "rbxassetid://111628372444027", -- ui_png/boton_disco_presionado.png
	boton_halo = "rbxassetid://132521783776561", -- ui_png/boton_halo.png
	boton_rayos = "rbxassetid://123731423184629", -- ui_png/boton_rayos.png
	cinta_verde = "rbxassetid://97579063436878", -- ui_png/cinta_verde.png
	cinta_oro = "rbxassetid://110275623217778", -- ui_png/cinta_oro.png
	cinta_roja = "rbxassetid://78471602855618", -- ui_png/cinta_roja.png
	chip_tiempo = "rbxassetid://117818979520385", -- ui_png/chip_tiempo.png
	chip_tiempo_urgente = "rbxassetid://90969350982505", -- ui_png/chip_tiempo_urgente.png
	velo = "rbxassetid://101567510830650", -- ui_png/velo.png
	viga = "rbxassetid://109003344396681", -- ui_png/viga.png
	foco = "rbxassetid://96133228254304", -- ui_png/foco.png
	haz = "rbxassetid://86167847056671", -- ui_png/haz.png
	rayos_heroe = "rbxassetid://116696754454443", -- ui_png/rayos_heroe.png
	charco_luz = "rbxassetid://79116361987906", -- ui_png/charco_luz.png
	mota = "rbxassetid://106858271224259", -- ui_png/mota.png
	destello = "rbxassetid://108311547062989", -- ui_png/destello.png
	etiqueta_tiempo = "rbxassetid://105790834662553", -- ui_png/etiqueta_tiempo.png
	etiqueta_tiempo_urgente = "rbxassetid://86905773607611", -- ui_png/etiqueta_tiempo_urgente.png
	etiqueta_precio = "rbxassetid://113214268478283", -- ui_png/etiqueta_precio.png
	ticket = "rbxassetid://139606167088817", -- ui_png/ticket.png
	tarjeta_arco = "rbxassetid://107171395807306", -- ui_png/tarjeta_arco.png
	vitrina = "rbxassetid://121261820678880", -- ui_png/vitrina.png
	letrero_peq = "rbxassetid://83255443571643", -- ui_png/letrero_peq.png
	sello_tinta_verde = "rbxassetid://119527507098083", -- ui_png/sello_tinta_verde.png
	sello_tinta_rojo = "rbxassetid://110329548672116", -- ui_png/sello_tinta_rojo.png
	boton_primario = "rbxassetid://72141102415935", -- ui_png/boton_primario.png
	boton_primario_presionado = "rbxassetid://140001397593988", -- ui_png/boton_primario_presionado.png
	boton_primario_desactivado = "rbxassetid://131919067506165", -- ui_png/boton_primario_desactivado.png
	boton_secundario = "rbxassetid://131117161801644", -- ui_png/boton_secundario.png
	boton_secundario_presionado = "rbxassetid://135375182461263", -- ui_png/boton_secundario_presionado.png
	hud_pildora = "rbxassetid://96256159852649", -- ui_png/hud_pildora.png
	hud_panel = "rbxassetid://95095058537940", -- ui_png/hud_panel.png
	chip_oro_lleno = "rbxassetid://114433661132120", -- ui_png/chip_oro_lleno.png
	boton_icono = "rbxassetid://123569068083483", -- ui_png/boton_icono.png
	avatar_aro = "rbxassetid://78798369453122", -- ui_png/avatar_aro.png
	avatar_vacio = "rbxassetid://96736970922088", -- ui_png/avatar_vacio.png
	slot_robux = "rbxassetid://138002786964890", -- ui_png/slot_robux.png
	progreso_pista = "rbxassetid://118229477552290", -- ui_png/progreso_pista.png
	progreso_relleno = "rbxassetid://130262595904877", -- ui_png/progreso_relleno.png
	chip_neutro = "rbxassetid://87388113624825", -- ui_png/chip_neutro.png
	boton_circular = "rbxassetid://122832323751877", -- ui_png/boton_circular.png
	boton_disco_sel = "rbxassetid://128146155307672", -- ui_png/boton_disco_sel.png
	cinta_morada = "rbxassetid://96033969596476", -- ui_png/cinta_morada.png
	postal = "rbxassetid://109233380253579", -- ui_png/postal.png
	postal_sel = "rbxassetid://119128197601811", -- ui_png/postal_sel.png
	plano = "rbxassetid://136247918993816", -- ui_png/plano.png
	pared = "rbxassetid://99851293368267", -- ui_png/pared.png
	tarima = "rbxassetid://84899221339350", -- ui_png/tarima.png
	cortina = "rbxassetid://77232627289750", -- ui_png/cortina.png
	cuerda = "rbxassetid://134800345639567", -- ui_png/cuerda.png
	pinza = "rbxassetid://139856176079200", -- ui_png/pinza.png
	pergamino = "rbxassetid://133472204367308", -- ui_png/pergamino.png
	placa_peq = "rbxassetid://73367671303199", -- ui_png/placa_peq.png
	tablon = "rbxassetid://90570722018092", -- ui_png/tablon.png
	boton_peligro = "rbxassetid://93737812439945", -- ui_png/boton_peligro.png
	boton_fantasma = "rbxassetid://132766381718867", -- ui_png/boton_fantasma.png
	boton_fantasma_presionado = "rbxassetid://135943147918043", -- ui_png/boton_fantasma_presionado.png
	boton_peligro_presionado = "rbxassetid://135443693430693", -- ui_png/boton_peligro_presionado.png
	sello_cera_s = "rbxassetid://85605387714115", -- ui_png/sello_cera_s.png
	sello_cera_m = "rbxassetid://82796208955267", -- ui_png/sello_cera_m.png
	sello_cera_l = "rbxassetid://137595358362933", -- ui_png/sello_cera_l.png
	letrero_madera = "rbxassetid://89142135941921", -- ui_png/letrero_madera.png
	etiqueta_grande = "rbxassetid://114989599639422", -- ui_png/etiqueta_grande.png
	marco_madera = "rbxassetid://84867892237647", -- ui_png/marco_madera.png
	barra_pista = "rbxassetid://88956486164349", -- ui_png/barra_pista.png
	barra_relleno = "rbxassetid://123977041300510", -- ui_png/barra_relleno.png
	barra_relleno_verde = "rbxassetid://96034627319795", -- ui_png/barra_relleno_verde.png
	chip_numero = "rbxassetid://94372628535372", -- ui_png/chip_numero.png
	chip_numero_cera = "rbxassetid://138183575257394", -- ui_png/chip_numero_cera.png
	corona = "rbxassetid://137401507738659", -- ui_png/corona.png
	corona_vacia = "rbxassetid://126723321743288", -- ui_png/corona_vacia.png
	diamante = "rbxassetid://109197196497045", -- ui_png/diamante.png
	diamante_vacio = "rbxassetid://95594643931901", -- ui_png/diamante_vacio.png
	corazon = "rbxassetid://119031520452958", -- ui_png/corazon.png
	corazon_vacio = "rbxassetid://73528564162115", -- ui_png/corazon_vacio.png
	estrella = "rbxassetid://120510309615005", -- ui_png/estrella.png
	estrella_vacia = "rbxassetid://129507313256574", -- ui_png/estrella_vacia.png
	moneda_nota = "rbxassetid://75059143678772", -- ui_png/moneda_nota.png
	arte_cartel = "rbxassetid://123591456598282", -- arte/arte_cartel.png
	arte_corazon = "rbxassetid://79663953274718", -- arte/arte_corazon.png
	arte_corona_diamante = "rbxassetid://119552054895230", -- arte/arte_corona_diamante.png
	arte_diamante = "rbxassetid://81607614846779", -- arte/arte_diamante.png
	arte_emblema_jugar = "rbxassetid://122430133196615", -- arte/arte_emblema_jugar.png
	arte_emblema_pausa = "rbxassetid://133092003289818", -- arte/arte_emblema_pausa.png
	arte_metronomo = "rbxassetid://77397772909966", -- arte/arte_metronomo.png
	arte_moneda_nota = "rbxassetid://131761636344588", -- arte/arte_moneda_nota.png
	arte_sello_cera = "rbxassetid://93831953189088", -- arte/arte_sello_cera.png
	ic_acero = "rbxassetid://109854214792799", -- iconos/ic_acero.png (blanco, se tiñe)
	ic_bandera = "rbxassetid://112068140723309", -- iconos/ic_bandera.png (blanco, se tiñe)
	ic_buscar = "rbxassetid://81372614923875", -- iconos/ic_buscar.png (blanco, se tiñe)
	ic_caida = "rbxassetid://92505513146375", -- iconos/ic_caida.png (blanco, se tiñe)
	ic_candado = "rbxassetid://123605173738437", -- iconos/ic_candado.png (blanco, se tiñe)
	ic_casa = "rbxassetid://122309294666087", -- iconos/ic_casa.png (blanco, se tiñe)
	ic_cerrar = "rbxassetid://103834479509756", -- iconos/ic_cerrar.png (blanco, se tiñe)
	ic_check = "rbxassetid://97546982362791", -- iconos/ic_check.png (blanco, se tiñe)
	ic_chevron_abajo = "rbxassetid://100109264419402", -- iconos/ic_chevron_abajo.png (blanco, se tiñe)
	ic_chevron_arriba = "rbxassetid://138421339237196", -- iconos/ic_chevron_arriba.png (blanco, se tiñe)
	ic_chevron_der = "rbxassetid://94720861200664", -- iconos/ic_chevron_der.png (blanco, se tiñe)
	ic_chevron_izq = "rbxassetid://76002581126623", -- iconos/ic_chevron_izq.png (blanco, se tiñe)
	ic_codigo = "rbxassetid://72014781505492", -- iconos/ic_codigo.png (blanco, se tiñe)
	ic_cofre = "rbxassetid://137839093912551", -- iconos/ic_cofre.png (blanco, se tiñe)
	ic_comunidad = "rbxassetid://84107646743552", -- iconos/ic_comunidad.png (blanco, se tiñe)
	ic_copiar = "rbxassetid://85428740274196", -- iconos/ic_copiar.png (blanco, se tiñe)
	ic_corazon = "rbxassetid://78647583880020", -- iconos/ic_corazon.png (blanco, se tiñe)
	ic_corona = "rbxassetid://124004592137535", -- iconos/ic_corona.png (blanco, se tiñe)
	ic_creador = "rbxassetid://79074317044353", -- iconos/ic_creador.png (blanco, se tiñe)
	ic_diamante = "rbxassetid://93630528077282", -- iconos/ic_diamante.png (blanco, se tiñe)
	ic_dueno = "rbxassetid://136486169621991", -- iconos/ic_dueno.png (blanco, se tiñe)
	ic_editor = "rbxassetid://109982227610361", -- iconos/ic_editor.png (blanco, se tiñe)
	ic_estrella = "rbxassetid://133442851522253", -- iconos/ic_estrella.png (blanco, se tiñe)
	ic_estrella_vacia = "rbxassetid://91887482657084", -- iconos/ic_estrella_vacia.png (blanco, se tiñe)
	ic_etiqueta = "rbxassetid://123105598831537", -- iconos/ic_etiqueta.png (blanco, se tiñe)
	ic_fama = "rbxassetid://121858919525306", -- iconos/ic_fama.png (blanco, se tiñe)
	ic_fuego = "rbxassetid://95275509898977", -- iconos/ic_fuego.png (blanco, se tiñe)
	ic_gafas = "rbxassetid://128202884161998", -- iconos/ic_gafas.png (blanco, se tiñe)
	ic_guia = "rbxassetid://107237541592995", -- iconos/ic_guia.png (blanco, se tiñe)
	ic_info = "rbxassetid://105718197852647", -- iconos/ic_info.png (blanco, se tiñe)
	ic_jugar = "rbxassetid://135071399442795", -- iconos/ic_jugar.png (blanco, se tiñe)
	ic_linea = "rbxassetid://83850559495857", -- iconos/ic_linea.png (blanco, se tiñe)
	ic_logros = "rbxassetid://86881801891371", -- iconos/ic_logros.png (blanco, se tiñe)
	ic_mapear = "rbxassetid://78367020982588", -- iconos/ic_mapear.png (blanco, se tiñe)
	ic_mas = "rbxassetid://107077391655052", -- iconos/ic_mas.png (blanco, se tiñe)
	ic_mas_opciones = "rbxassetid://72301570981117", -- iconos/ic_mas_opciones.png (blanco, se tiñe)
	ic_musica = "rbxassetid://98595573265288", -- iconos/ic_musica.png (blanco, se tiñe)
	ic_neon = "rbxassetid://74042252253727", -- iconos/ic_neon.png (blanco, se tiñe)
	ic_niveles = "rbxassetid://101970245939732", -- iconos/ic_niveles.png (blanco, se tiñe)
	ic_nota = "rbxassetid://110211231927469", -- iconos/ic_nota.png (blanco, se tiñe)
	ic_papelera = "rbxassetid://110277580881234", -- iconos/ic_papelera.png (blanco, se tiñe)
	ic_partidas = "rbxassetid://130431118197182", -- iconos/ic_partidas.png (blanco, se tiñe)
	ic_perfil = "rbxassetid://124069723082274", -- iconos/ic_perfil.png (blanco, se tiñe)
	ic_persona_sola = "rbxassetid://108770423539305", -- iconos/ic_persona_sola.png (blanco, se tiñe)
	ic_premium = "rbxassetid://104301418175989", -- iconos/ic_premium.png (blanco, se tiñe)
	ic_proximamente = "rbxassetid://134978401504145", -- iconos/ic_proximamente.png (blanco, se tiñe)
	ic_rayo = "rbxassetid://119390407405502", -- iconos/ic_rayo.png (blanco, se tiñe)
	ic_records = "rbxassetid://76721156731195", -- iconos/ic_records.png (blanco, se tiñe)
	ic_regalo = "rbxassetid://90722508629825", -- iconos/ic_regalo.png (blanco, se tiñe)
	ic_reloj = "rbxassetid://71921642720599", -- iconos/ic_reloj.png (blanco, se tiñe)
	ic_revisar = "rbxassetid://107097322306496", -- iconos/ic_revisar.png (blanco, se tiñe)
	ic_tienda = "rbxassetid://122834200608651", -- iconos/ic_tienda.png (blanco, se tiñe)
	ic_volumen = "rbxassetid://102141829603824", -- iconos/ic_volumen.png (blanco, se tiñe)
}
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
	boton_disco_sel = { tipo = "Fit", slice = nil, pad = 0, w = 300, h = 300 }, -- Disco de madera SELECCIONADO (halo dorado)
	cinta_morada = { tipo = "Slice", slice = Rect.new(52, 24, 236, 44), pad = 0, w = 288, h = 68 }, -- Cinta Premium (terciopelo morado)
	postal = { tipo = "Fit", slice = nil, pad = 0, w = 332, h = 232 }, -- Postal coleccionable (selector de niveles)
	postal_sel = { tipo = "Fit", slice = nil, pad = 0, w = 332, h = 232 }, -- Postal seleccionada (halo dorado)
	plano = { tipo = "Fit", slice = nil, pad = 0, w = 392, h = 280 }, -- Tarjeta-plano de nivel guardado (Editor)
	pared = { tipo = "Tile", slice = nil, pad = 0, w = 512, h = 512 }, -- Pared de tablones (Tile 512) para interiores
	tarima = { tipo = "Fit", slice = nil, pad = 0, w = 900, h = 230 }, -- Tarima redonda de escenario
	cortina = { tipo = "Stretch", slice = nil, pad = 0, w = 240, h = 1080 }, -- Cortina de terciopelo verde (lateral)
	cuerda = { tipo = "Tile", slice = nil, pad = 0, w = 128, h = 20 }, -- Cuerda horizontal (Tile) para colgar postales
	pinza = { tipo = "Fit", slice = nil, pad = 0, w = 38, h = 76 }, -- Pinza de madera
	pergamino = { tipo = "Slice", slice = Rect.new(42, 42, 546, 346), pad = 0, w = 588, h = 388 }, -- Panel de diálogo (pergamino enmarcado)
	placa_peq = { tipo = "Slice", slice = Rect.new(34, 34, 274, 114), pad = 0, w = 308, h = 148 }, -- Placa pequeña de madera con filo de oro (cifras, rangos)
	tablon = { tipo = "Slice", slice = Rect.new(44, 44, 544, 124), pad = 0, w = 588, h = 168 }, -- Tablón (barra de pestañas, tarjeta de jugador)
	boton_peligro = { tipo = "Slice", slice = Rect.new(44, 44, 388, 100), pad = 16, w = 432, h = 144 }, -- Botón destructivo (cera roja). Solo en confirmaciones (Borrar, Salir sin guardar)
	boton_fantasma = { tipo = "Slice", slice = Rect.new(38, 38, 394, 106), pad = 16, w = 432, h = 144 }, -- Botón fantasma (contorno). Acciones terciarias: Menú, Cerrar, Más tarde
	boton_fantasma_presionado = { tipo = "Slice", slice = Rect.new(38, 38, 394, 106), pad = 16, w = 432, h = 144 }, -- Fantasma presionado
	boton_peligro_presionado = { tipo = "Slice", slice = Rect.new(44, 44, 388, 100), pad = 16, w = 432, h = 144 }, -- Peligro presionado
	sello_cera_s = { tipo = "Fit", slice = nil, pad = 0, w = 96, h = 94 }, -- Sello de cera en blanco (96 px). Texto encima por código (FredokaOne + UIStroke #5A0E14)
	sello_cera_m = { tipo = "Fit", slice = nil, pad = 0, w = 160, h = 156 }, -- Sello de cera en blanco (160 px). Texto encima por código (FredokaOne + UIStroke #5A0E14)
	sello_cera_l = { tipo = "Fit", slice = nil, pad = 0, w = 256, h = 251 }, -- Sello de cera en blanco (256 px). Texto encima por código (FredokaOne + UIStroke #5A0E14)
	letrero_madera = { tipo = "Fit", slice = nil, pad = 0, w = 900, h = 509 }, -- Cartel de madera colgante en blanco (título de pantalla). El texto va con BitmapText
	etiqueta_grande = { tipo = "Fit", slice = nil, pad = 0, w = 244, h = 274 }, -- Etiqueta de pergamino colgante grande en blanco (recompensa, día, dato)
	marco_madera = { tipo = "Slice", slice = Rect.new(42, 42, 546, 346), pad = 0, w = 588, h = 388 }, -- Marco de madera con filo de oro y tachuelas, centro VACÍO (para encuadrar arte o un ViewportFrame)
	barra_pista = { tipo = "Slice", slice = Rect.new(40, 40, 408, 32), pad = 0, w = 448, h = 72 }, -- Pista de barra de progreso (madera con filo de latón)
	barra_relleno = { tipo = "Slice", slice = Rect.new(32, 32, 416, 24), pad = 0, w = 448, h = 56 }, -- Relleno de la barra (latón pulido). Ancho = progreso
	barra_relleno_verde = { tipo = "Slice", slice = Rect.new(32, 32, 416, 24), pad = 0, w = 448, h = 56 }, -- Relleno verde (100 % / completado)
	chip_numero = { tipo = "Fit", slice = nil, pad = 0, w = 104, h = 104 }, -- Chip redondo de latón para números (día, puesto, contador)
	chip_numero_cera = { tipo = "Fit", slice = nil, pad = 0, w = 88, h = 86 }, -- Chip de cera roja para números de aviso
	corona = { tipo = "Fit", slice = nil, pad = 0, w = 256, h = 209 }, -- Corona del nivel (encendida)
	corona_vacia = { tipo = "Fit", slice = nil, pad = 0, w = 256, h = 209 }, -- Corona del nivel sin conseguir (silueta)
	diamante = { tipo = "Fit", slice = nil, pad = 0, w = 256, h = 164 }, -- Diamante del nivel
	diamante_vacio = { tipo = "Fit", slice = nil, pad = 0, w = 256, h = 164 }, -- Diamante del nivel sin conseguir (silueta)
	corazon = { tipo = "Fit", slice = nil, pad = 0, w = 256, h = 226 }, -- Corazón (vida / continuar)
	corazon_vacio = { tipo = "Fit", slice = nil, pad = 0, w = 256, h = 226 }, -- Corazón sin conseguir (silueta)
	estrella = { tipo = "Fit", slice = nil, pad = 0, w = 200, h = 188 }, -- Estrella dorada
	estrella_vacia = { tipo = "Fit", slice = nil, pad = 0, w = 200, h = 188 }, -- Estrella dorada sin conseguir (silueta)
	moneda_nota = { tipo = "Fit", slice = nil, pad = 0, w = 200, h = 200 }, -- Moneda-nota (las notas del juego)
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
}
-- Mockups: títulos en Lilita One, texto en Fredoka. En Roblox: FredokaOne (títulos) y BuilderSans (texto).
C.Fuentes = {
	titulo = Font.new("rbxasset://fonts/families/FredokaOne.json"),
	texto = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold),
}

C.Movimiento = {
	velo = { 0.25, "Quad", "Out" },          -- blur 0 -> 18 + velo
	marco = { 0.30, "Quint", "Out" },        -- viga y pestañas bajan 40 px
	caer = { 0.45, "Back", "Out" },          -- objetos caen 60 px a su sitio (estante, cartel, estandarte)
	pop = { 0.35, "Back", "Out" },           -- héroe 0.6 -> 1
	golpe = { 0.22, "Back", "Out" },         -- sellos de cera: escala 1.6 -> 1, rotación +25° -> final
	balanceo = { 1.2, "Elastic", "Out" },    -- etiquetas colgantes / placas: rotación +-6° -> final
	girar = { 60, "Linear", "InOut" },       -- rayos del foco: 360° en 60 s (no en movimiento reducido)
	latido = { 0.6, "Sine", "InOut" },       -- botón dorado: 1 -> 1.04 -> 1 cada C.LATIDO_CADA s
	presion = { 0.08, "Quad", "Out" },
	soltar = { 0.18, "Back", "Out" },
	pestana = { 0.35, "Back", "Out" },       -- disco gira 360° al elegirlo
	cerrar = { 0.22, "Quint", "In" },
	revelacion = { 0.45, "Back", "Out" },
}
C.ESCALON = 0.05        -- retardo entre elementos animados de una página (stagger)
C.LATIDO_CADA = 4
function C.tween(nombre: string, repeticiones: number?, reversa: boolean?, retardo: number?)
	local m = C.Movimiento[nombre]
	return TweenInfo.new(m[1], Enum.EasingStyle[m[2]], Enum.EasingDirection[m[3]], repeticiones or 0, reversa or false, retardo or 0)
end
-- añadidos v4 (mismos valores que Tokens.lua)
C.Movimiento.aparecer = { 0.25, "Quad", "Out" }
C.Movimiento.contar = { 0.9, "Quad", "Out" }       -- barras y números que suben
C.Movimiento.deslizar = { 0.35, "Quint", "Out" }     -- banners que entran desde arriba
C.Movimiento.salir = { 0.25, "Quint", "In" }
C.Blur = C.Blur or 18

C.Datos = {
	completado = { titulo = "¡Nivel completado!", nivel = "Nivel 1 · Primera Luz", pct = 100, coronas = 3, diamantes = 8, ms = 34, notas = 45, record = false, record_prev = "30 ms" },
	caida = { titulo = "¡Casi!", nivel = "Nivel 1 · Primera Luz", pct = 64, coronas = 1, diamantes = 6, ms = 42, notas = 20, record = false, record_prev = "30 ms", bandera = 50, coste = 1, corazones = 10 },
	perfecto = { titulo = "¡Perfecto!", nivel = "Nivel 1 · Primera Luz", pct = 100, coronas = 3, diamantes = 10, ms = 28, notas = 60, record = true, record_prev = "30 ms" },
}   -- datos de EJEMPLO para los mockups: el cliente pone los reales
-- Qué variante usar:  completado (pct = 100) | caida (pct < 100) | perfecto (pct = 100 y diamantes = 10).
-- "Continuar" con corazón SOLO existe si el jugador murió y hay punto de control (datos.bandera ~= nil) y tiene corazones.
C.Variantes = { completado = "Completado", caida = "Caida", perfecto = "Perfecto" }
C.Blur = 18           -- BlurEffect.Size sobre el nivel mientras se ve esta pantalla
C.VeloTransparencia = 0.45
--[[ Formato de cada elemento (px de diseño en un marco 1920x1080; rot en grados, sentido de los mockups -> el kit usa -rot):
	t = "img"    p = pieza de ui_png (C.Piezas)      r = {x,y,w,h}  a = opacidad  rot  id  anim
	t = "arte"   p = "arte_*" (siempre Fit)          r  a  rot  flip  oscuro (0..1 multiplica el color)
	t = "icono"  p = "ic_*" (blanco, se tiñe col)    r  col
	t = "txt"    s = texto  tam  fuente ("titulo"|"texto")  col  alin ("izq"|"centro"|"der")  borde (color UIStroke)  grosor  tachado  dorado
	t = "precio" n = Robux (referencia: el cliente pone el precio REAL)  tam  col
	t = "grupo"  r  rot  hijos = { ... } (coordenadas relativas al grupo)   (etiquetas colgantes, sellos)
	t = "bmp"    s  tam (altura de mayúscula)  estilo ("oro"|"crema")  alin   -> BitmapText
	t = "linea"  r  grosor  col  inv (diagonal de arriba-dcha a abajo-izq)
	id: los que empiezan por "Comprar_" son interactivos (ImageButton). anim: pop | caer | golpe | balanceo | girar
]]
C.Resultados = {
	Completado = {
		{ t = "img", p = "foco", r = { 530, 120, 860, 1075 }, a = 0.8 },
		{ t = "img", p = "rayos_heroe", r = { 422.5, 292, 1075, 1075 }, a = 0.8, rot = 8, anim = "girar" },
		{ t = "arte", p = "arte_cartel", r = { 631.5, -6, 657, 377 } },
		{ t = "bmp", s = "¡Nivel completado!", r = { 722.4, 217.1, 475.2, 57 }, tam = 46, estilo = "oro", alin = "centro", id = "Titulo", anim = "pop" },
		{ t = "txt", s = "NIVEL 1 · PRIMERA LUZ", r = { 844, 385, 232, 25 }, tam = 22, fuente = "texto", col = "#E2B04A", alin = "centro", id = "Nivel" },
		{ t = "img", p = "corona", r = { 710, 452, 124, 124 }, id = "Corona_1", anim = "pop" },
		{ t = "img", p = "corona", r = { 880, 420, 160, 160 }, id = "Corona_2", anim = "pop" },
		{ t = "img", p = "corona", r = { 1086, 452, 124, 124 }, id = "Corona_3", anim = "pop" },
		{ t = "img", p = "mota", r = { 1124, 570, 18, 18 }, a = 1 },
		{ t = "img", p = "mota", r = { 1191, 563, 10, 10 }, a = 0.6 },
		{ t = "img", p = "mota", r = { 1232, 338, 10, 10 }, a = 0.7 },
		{ t = "img", p = "mota", r = { 878, 334, 14, 14 }, a = 0.6 },
		{ t = "img", p = "mota", r = { 897, 361, 14, 14 }, a = 0.9 },
		{ t = "img", p = "mota", r = { 728, 571, 24, 24 }, a = 0.6 },
		{ t = "img", p = "mota", r = { 706, 300, 24, 24 }, a = 0.9 },
		{ t = "img", p = "mota", r = { 1146, 626, 14, 14 }, a = 0.6 },
		{ t = "img", p = "mota", r = { 816, 626, 14, 14 }, a = 0.8 },
		{ t = "img", p = "mota", r = { 743, 629, 14, 14 }, a = 0.6 },
		{ t = "bmp", s = "100 %", r = { 602.9, 605.4, 133.1, 57 }, tam = 46, estilo = "oro", alin = "der", id = "Porcentaje" },
		{ t = "img", p = "barra_pista", r = { 760, 612, 560, 42 }, id = "Progreso" },
		{ t = "img", p = "barra_relleno_verde", r = { 768, 620, 544, 26 }, id = "Progreso_Relleno" },
		{ t = "icono", p = "ic_check", r = { 1338, 617, 32, 32 }, col = "#5E9A4B" },
		{ t = "img", p = "cuerda", r = { 560, 690, 800, 20 } },
		{
			t = "grupo",
			r = { 615, 700, 210, 182 },
			rot = 3,
			id = "Dato_Diamantes",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_grande", r = { 0, 0, 210, 182 } },
				{ t = "img", p = "diamante", r = { 77, 52, 56, 56 } },
				{ t = "txt", s = "8/10", r = { 59, 107, 91, 43 }, tam = 38, fuente = "titulo", col = "#3A2414", alin = "centro", id = "Dato_Diamantes_Valor" },
				{ t = "txt", s = "diamantes", r = { 61, 148, 88, 22 }, tam = 17, fuente = "texto", col = "#7A5432", alin = "centro", id = "Dato_Diamantes_Rotulo" },
			},
		},
		{
			t = "grupo",
			r = { 855, 706, 210, 182 },
			rot = -2,
			id = "Dato_Precision",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_grande", r = { 0, 0, 210, 182 } },
				{ t = "arte", p = "arte_metronomo", r = { 81.5, 48, 47, 64 } },
				{ t = "txt", s = "34 ms", r = { 53, 111, 105, 35 }, tam = 38, fuente = "titulo", col = "#3A2414", alin = "centro", id = "Dato_Precision_Valor" },
				{ t = "txt", s = "récord 30 ms", r = { 52, 148, 107, 22 }, tam = 17, fuente = "texto", col = "#7A5432", alin = "centro", id = "Dato_Precision_Rotulo" },
			},
		},
		{
			t = "grupo",
			r = { 1095, 700, 210, 182 },
			rot = 2,
			id = "Dato_Notas",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_grande", r = { 0, 0, 210, 182 } },
				{ t = "img", p = "moneda_nota", r = { 77, 52, 56, 56 } },
				{ t = "txt", s = "+45", r = { 68, 111, 74, 35 }, tam = 38, fuente = "titulo", col = "#3A2414", alin = "centro", id = "Dato_Notas_Valor" },
				{ t = "txt", s = "notas ganadas", r = { 45, 149, 120, 25 }, tam = 17, fuente = "texto", col = "#7A5432", alin = "centro", id = "Dato_Notas_Rotulo" },
			},
		},
		{ t = "img", p = "pinza", r = { 712, 680, 18, 40 } },
		{ t = "img", p = "pinza", r = { 952, 680, 18, 40 } },
		{ t = "img", p = "pinza", r = { 1192, 680, 18, 40 } },
		{ t = "img", p = "boton_secundario", r = { 330, 922, 330, 100 }, id = "Boton_Reintentar" },
		{ t = "txt", s = "Reintentar", r = { 404, 952, 182, 36 }, tam = 38, fuente = "titulo", col = "#E2B04A", alin = "centro" },
		{ t = "img", p = "boton_halo", r = { 700, 852, 520, 240 }, a = 0.3 },
		{ t = "img", p = "boton_primario", r = { 700, 912, 520, 120 }, id = "Boton_Siguiente", anim = "pop" },
		{ t = "txt", s = "SIGUIENTE NIVEL", r = { 781, 949, 359, 42 }, tam = 46, fuente = "titulo", col = "#2A1D15", alin = "centro" },
		{ t = "img", p = "boton_fantasma", r = { 1260, 922, 330, 100 }, id = "Boton_Menu" },
		{ t = "icono", p = "ic_casa", r = { 1340, 954, 34, 34 }, col = "#F4E6CC" },
		{ t = "txt", s = "Menú", r = { 1386, 954, 103, 36 }, tam = 38, fuente = "titulo", col = "#F4E6CC", alin = "izq" },
	},
	Caida = {
		{ t = "img", p = "foco", r = { 530, 120, 860, 1075 }, a = 0.5 },
		{ t = "img", p = "rayos_heroe", r = { 422.5, 292, 1075, 1075 }, a = 0.5, rot = 8, anim = "girar" },
		{ t = "arte", p = "arte_cartel", r = { 631.5, -6, 657, 377 } },
		{ t = "bmp", s = "¡Casi!", r = { 861.7, 205.1, 196.6, 81.8 }, tam = 66, estilo = "oro", alin = "centro", id = "Titulo", anim = "pop" },
		{ t = "txt", s = "NIVEL 1 · PRIMERA LUZ", r = { 844, 385, 232, 25 }, tam = 22, fuente = "texto", col = "#E2B04A", alin = "centro", id = "Nivel" },
		{ t = "img", p = "corona", r = { 710, 452, 124, 124 }, id = "Corona_1", anim = "pop" },
		{ t = "img", p = "corona_vacia", r = { 880, 420, 160, 160 }, id = "Corona_2" },
		{ t = "img", p = "corona_vacia", r = { 1086, 452, 124, 124 }, id = "Corona_3" },
		{ t = "img", p = "mota", r = { 1124, 570, 18, 18 }, a = 1 },
		{ t = "img", p = "mota", r = { 1191, 563, 10, 10 }, a = 0.6 },
		{ t = "img", p = "mota", r = { 1232, 338, 10, 10 }, a = 0.7 },
		{ t = "img", p = "mota", r = { 878, 334, 14, 14 }, a = 0.6 },
		{ t = "img", p = "mota", r = { 897, 361, 14, 14 }, a = 0.9 },
		{ t = "img", p = "mota", r = { 728, 571, 24, 24 }, a = 0.6 },
		{ t = "img", p = "mota", r = { 706, 300, 24, 24 }, a = 0.9 },
		{ t = "img", p = "mota", r = { 1146, 626, 14, 14 }, a = 0.6 },
		{ t = "img", p = "mota", r = { 816, 626, 14, 14 }, a = 0.8 },
		{ t = "img", p = "mota", r = { 743, 629, 14, 14 }, a = 0.6 },
		{ t = "bmp", s = "64 %", r = { 628.4, 605.4, 107.6, 57 }, tam = 46, estilo = "crema", alin = "der", id = "Porcentaje" },
		{ t = "img", p = "barra_pista", r = { 760, 612, 560, 42 }, id = "Progreso" },
		{ t = "img", p = "barra_relleno", r = { 768, 620, 348, 26 }, id = "Progreso_Relleno" },
		{ t = "icono", p = "ic_bandera", r = { 1026, 576, 28, 28 }, col = "#E2B04A", id = "Bandera" },
		{ t = "linea", r = { 1040, 604, 0, 12 }, grosor = 3, col = "#E2B04A" },
		{ t = "img", p = "cuerda", r = { 560, 690, 800, 20 } },
		{
			t = "grupo",
			r = { 615, 700, 210, 182 },
			rot = 3,
			id = "Dato_Diamantes",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_grande", r = { 0, 0, 210, 182 } },
				{ t = "img", p = "diamante", r = { 77, 52, 56, 56 } },
				{ t = "txt", s = "6/10", r = { 59, 107, 91, 43 }, tam = 38, fuente = "titulo", col = "#3A2414", alin = "centro", id = "Dato_Diamantes_Valor" },
				{ t = "txt", s = "diamantes", r = { 61, 148, 88, 22 }, tam = 17, fuente = "texto", col = "#7A5432", alin = "centro", id = "Dato_Diamantes_Rotulo" },
			},
		},
		{
			t = "grupo",
			r = { 855, 706, 210, 182 },
			rot = -2,
			id = "Dato_Precision",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_grande", r = { 0, 0, 210, 182 } },
				{ t = "arte", p = "arte_metronomo", r = { 81.5, 48, 47, 64 } },
				{ t = "txt", s = "42 ms", r = { 53, 111, 105, 35 }, tam = 38, fuente = "titulo", col = "#3A2414", alin = "centro", id = "Dato_Precision_Valor" },
				{ t = "txt", s = "récord 30 ms", r = { 52, 148, 107, 22 }, tam = 17, fuente = "texto", col = "#7A5432", alin = "centro", id = "Dato_Precision_Rotulo" },
			},
		},
		{
			t = "grupo",
			r = { 1095, 700, 210, 182 },
			rot = 2,
			id = "Dato_Notas",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_grande", r = { 0, 0, 210, 182 } },
				{ t = "img", p = "moneda_nota", r = { 77, 52, 56, 56 } },
				{ t = "txt", s = "+20", r = { 67, 111, 75, 35 }, tam = 38, fuente = "titulo", col = "#3A2414", alin = "centro", id = "Dato_Notas_Valor" },
				{ t = "txt", s = "notas ganadas", r = { 45, 149, 120, 25 }, tam = 17, fuente = "texto", col = "#7A5432", alin = "centro", id = "Dato_Notas_Rotulo" },
			},
		},
		{ t = "img", p = "pinza", r = { 712, 680, 18, 40 } },
		{ t = "img", p = "pinza", r = { 952, 680, 18, 40 } },
		{ t = "img", p = "pinza", r = { 1192, 680, 18, 40 } },
		{ t = "img", p = "boton_secundario", r = { 300, 918, 380, 108 }, id = "Boton_Continuar" },
		{ t = "img", p = "corazon", r = { 330, 942, 56, 56 } },
		{ t = "txt", s = "Continuar", r = { 396, 944, 170, 36 }, tam = 38, fuente = "titulo", col = "#E2B04A", alin = "izq" },
		{ t = "txt", s = "cuesta 1  ·  tienes 10", r = { 396, 990, 166, 21 }, tam = 18, fuente = "texto", col = "#C4AE90", alin = "izq", id = "Continuar_Coste" },
		{ t = "img", p = "boton_halo", r = { 700, 852, 520, 240 }, a = 0.3 },
		{ t = "img", p = "boton_primario", r = { 700, 912, 520, 120 }, id = "Boton_Reintentar", anim = "pop" },
		{ t = "txt", s = "REINTENTAR", r = { 812, 947, 295, 45 }, tam = 52, fuente = "titulo", col = "#2A1D15", alin = "centro" },
		{ t = "img", p = "boton_fantasma", r = { 1260, 922, 330, 100 }, id = "Boton_Menu" },
		{ t = "icono", p = "ic_casa", r = { 1340, 954, 34, 34 }, col = "#F4E6CC" },
		{ t = "txt", s = "Menú", r = { 1386, 954, 103, 36 }, tam = 38, fuente = "titulo", col = "#F4E6CC", alin = "izq" },
	},
	Perfecto = {
		{ t = "img", p = "foco", r = { 530, 120, 860, 1075 }, a = 0.8 },
		{ t = "img", p = "rayos_heroe", r = { 422.5, 292, 1075, 1075 }, a = 0.8, rot = 8, anim = "girar" },
		{ t = "arte", p = "arte_cartel", r = { 631.5, -6, 657, 377 } },
		{ t = "bmp", s = "¡Perfecto!", r = { 782.9, 205.1, 354.1, 81.8 }, tam = 66, estilo = "oro", alin = "centro", id = "Titulo", anim = "pop" },
		{ t = "txt", s = "NIVEL 1 · PRIMERA LUZ", r = { 844, 385, 232, 25 }, tam = 22, fuente = "texto", col = "#E2B04A", alin = "centro", id = "Nivel" },
		{ t = "img", p = "corona", r = { 710, 452, 124, 124 }, id = "Corona_1", anim = "pop" },
		{ t = "img", p = "corona", r = { 880, 420, 160, 160 }, id = "Corona_2", anim = "pop" },
		{ t = "img", p = "corona", r = { 1086, 452, 124, 124 }, id = "Corona_3", anim = "pop" },
		{ t = "img", p = "mota", r = { 1124, 570, 18, 18 }, a = 1 },
		{ t = "img", p = "mota", r = { 1191, 563, 10, 10 }, a = 0.6 },
		{ t = "img", p = "mota", r = { 1232, 338, 10, 10 }, a = 0.7 },
		{ t = "img", p = "mota", r = { 878, 334, 14, 14 }, a = 0.6 },
		{ t = "img", p = "mota", r = { 897, 361, 14, 14 }, a = 0.9 },
		{ t = "img", p = "mota", r = { 728, 571, 24, 24 }, a = 0.6 },
		{ t = "img", p = "mota", r = { 706, 300, 24, 24 }, a = 0.9 },
		{ t = "img", p = "mota", r = { 1146, 626, 14, 14 }, a = 0.6 },
		{ t = "img", p = "mota", r = { 816, 626, 14, 14 }, a = 0.8 },
		{ t = "img", p = "mota", r = { 743, 629, 14, 14 }, a = 0.6 },
		{ t = "img", p = "destello", r = { 700, 430, 34, 34 }, a = 0.9 },
		{ t = "img", p = "destello", r = { 1210, 440, 30, 30 }, a = 0.9 },
		{ t = "img", p = "destello", r = { 1050, 404, 24, 24 }, a = 0.9 },
		{ t = "bmp", s = "100 %", r = { 602.9, 605.4, 133.1, 57 }, tam = 46, estilo = "oro", alin = "der", id = "Porcentaje" },
		{ t = "img", p = "barra_pista", r = { 760, 612, 560, 42 }, id = "Progreso" },
		{ t = "img", p = "barra_relleno_verde", r = { 768, 620, 544, 26 }, id = "Progreso_Relleno" },
		{ t = "icono", p = "ic_check", r = { 1338, 617, 32, 32 }, col = "#5E9A4B" },
		{ t = "img", p = "cuerda", r = { 560, 690, 800, 20 } },
		{
			t = "grupo",
			r = { 615, 700, 210, 182 },
			rot = 3,
			id = "Dato_Diamantes",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_grande", r = { 0, 0, 210, 182 } },
				{ t = "img", p = "diamante", r = { 77, 52, 56, 56 } },
				{ t = "txt", s = "10/10", r = { 50, 107, 109, 43 }, tam = 38, fuente = "titulo", col = "#3A2414", alin = "centro", id = "Dato_Diamantes_Valor" },
				{ t = "txt", s = "diamantes", r = { 61, 148, 88, 22 }, tam = 17, fuente = "texto", col = "#7A5432", alin = "centro", id = "Dato_Diamantes_Rotulo" },
			},
		},
		{
			t = "grupo",
			r = { 855, 706, 210, 182 },
			rot = -2,
			id = "Dato_Precision",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_grande", r = { 0, 0, 210, 182 } },
				{ t = "arte", p = "arte_metronomo", r = { 81.5, 48, 47, 64 } },
				{ t = "txt", s = "28 ms", r = { 53, 111, 104, 35 }, tam = 38, fuente = "titulo", col = "#3A2414", alin = "centro", id = "Dato_Precision_Valor" },
				{ t = "txt", s = "precisión", r = { 66, 148, 77, 26 }, tam = 17, fuente = "texto", col = "#7A5432", alin = "centro", id = "Dato_Precision_Rotulo" },
			},
		},
		{
			t = "grupo",
			r = { 1095, 700, 210, 182 },
			rot = 2,
			id = "Dato_Notas",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_grande", r = { 0, 0, 210, 182 } },
				{ t = "img", p = "moneda_nota", r = { 77, 52, 56, 56 } },
				{ t = "txt", s = "+60", r = { 66, 111, 77, 35 }, tam = 38, fuente = "titulo", col = "#3A2414", alin = "centro", id = "Dato_Notas_Valor" },
				{ t = "txt", s = "notas ganadas", r = { 45, 149, 120, 25 }, tam = 17, fuente = "texto", col = "#7A5432", alin = "centro", id = "Dato_Notas_Rotulo" },
			},
		},
		{ t = "img", p = "pinza", r = { 712, 680, 18, 40 } },
		{ t = "img", p = "pinza", r = { 952, 680, 18, 40 } },
		{ t = "img", p = "pinza", r = { 1192, 680, 18, 40 } },
		{
			t = "grupo",
			r = { 1017, 637, 150, 150 },
			rot = 14,
			anim = "golpe",
			hijos = {
				{ t = "arte", p = "arte_sello_cera", r = { 0, 1.5, 150, 147 } },
				{ t = "txt", s = "¡NUEVO", r = { 13, 48.9, 124, 37 }, tam = 34, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#5A0E14", grosor = 3 },
				{ t = "txt", s = "RÉCORD!", r = { 37, 85.7, 77, 24 }, tam = 18, fuente = "titulo", col = "#F6D58A", alin = "centro", borde = "#5A0E14", grosor = 2 },
			},
		},
		{ t = "img", p = "boton_secundario", r = { 330, 922, 330, 100 }, id = "Boton_Reintentar" },
		{ t = "txt", s = "Reintentar", r = { 404, 952, 182, 36 }, tam = 38, fuente = "titulo", col = "#E2B04A", alin = "centro" },
		{ t = "img", p = "boton_halo", r = { 700, 852, 520, 240 }, a = 0.3 },
		{ t = "img", p = "boton_primario", r = { 700, 912, 520, 120 }, id = "Boton_Siguiente", anim = "pop" },
		{ t = "txt", s = "SIGUIENTE NIVEL", r = { 781, 949, 359, 42 }, tam = 46, fuente = "titulo", col = "#2A1D15", alin = "centro" },
		{ t = "img", p = "boton_fantasma", r = { 1260, 922, 330, 100 }, id = "Boton_Menu" },
		{ t = "icono", p = "ic_casa", r = { 1340, 954, 34, 34 }, col = "#F4E6CC" },
		{ t = "txt", s = "Menú", r = { 1386, 954, 103, 36 }, tam = 38, fuente = "titulo", col = "#F4E6CC", alin = "izq" },
	},
}
C.Pausa = {
	{ t = "img", p = "foco", r = { 610, 120, 700, 875 }, a = 0.5 },
	{ t = "img", p = "rayos_heroe", r = { 522.5, 260, 875, 875 }, a = 0.5, rot = 8, anim = "girar" },
	{ t = "arte", p = "arte_cartel", r = { 681, -6, 558, 320 } },
	{ t = "bmp", s = "Pausa", r = { 856.7, 168.4, 206.5, 79.3 }, tam = 64, estilo = "oro", alin = "centro", id = "Titulo", anim = "pop" },
	{ t = "txt", s = "NIVEL 1 · PRIMERA LUZ", r = { 844, 326, 232, 25 }, tam = 22, fuente = "texto", col = "#E2B04A", alin = "centro", id = "Nivel" },
	{ t = "img", p = "barra_pista", r = { 800, 368, 320, 26 }, id = "Progreso" },
	{ t = "img", p = "barra_relleno", r = { 806, 374, 117, 14 }, id = "Progreso_Relleno" },
	{ t = "txt", s = "38 %", r = { 1132, 368, 66, 27 }, tam = 28, fuente = "titulo", col = "#F4E6CC", alin = "izq", id = "Porcentaje" },
	{ t = "img", p = "boton_halo", r = { 700, 410, 520, 250 }, a = 0.3 },
	{ t = "img", p = "boton_primario", r = { 700, 470, 520, 130 }, id = "Boton_Reanudar", anim = "pop" },
	{ t = "arte", p = "arte_emblema_jugar", r = { 690, 456, 150, 150 } },
	{ t = "txt", s = "CONTINUAR", r = { 856, 507, 308, 50 }, tam = 56, fuente = "titulo", col = "#2A1D15", alin = "centro" },
	{ t = "img", p = "boton_secundario", r = { 700, 630, 252, 96 }, id = "Boton_Reiniciar" },
	{ t = "txt", s = "Reiniciar", r = { 758, 660, 137, 32 }, tam = 34, fuente = "titulo", col = "#E2B04A", alin = "centro" },
	{ t = "img", p = "boton_fantasma", r = { 968, 630, 252, 96 }, id = "Boton_Salir" },
	{ t = "txt", s = "Salir", r = { 1056, 660, 76, 32 }, tam = 34, fuente = "titulo", col = "#F4E6CC", alin = "centro" },
	{ t = "img", p = "tablon", r = { 620, 770, 680, 200 } },
	{ t = "icono", p = "ic_guia", r = { 672, 806, 40, 40 }, col = "#E2B04A" },
	{ t = "txt", s = "Guía de giros", r = { 724, 810, 185, 37 }, tam = 32, fuente = "titulo", col = "#F4E6CC", alin = "izq", borde = "#1A0F08", grosor = 2 },
	{ t = "img", p = "barra_pista", r = { 1130, 800, 120, 52 }, id = "Ajuste_Guia" },
	{ t = "img", p = "barra_relleno_verde", r = { 1138, 808, 104, 36 }, id = "Relleno_Guia" },
	{ t = "img", p = "chip_numero", r = { 1200, 798, 56, 56 }, id = "Perilla_Guia" },
	{ t = "icono", p = "ic_check", r = { 1216, 814, 24, 24 }, col = "#F4E6CC", id = "Perilla_Guia_Icono" },
	{ t = "icono", p = "ic_volumen", r = { 672, 892, 40, 40 }, col = "#E2B04A" },
	{ t = "txt", s = "Música", r = { 724, 896, 108, 31 }, tam = 32, fuente = "titulo", col = "#F4E6CC", alin = "izq", borde = "#1A0F08", grosor = 2 },
	{ t = "img", p = "barra_pista", r = { 880, 896, 300, 34 }, id = "Ajuste_Musica" },
	{ t = "img", p = "barra_relleno", r = { 886, 902, 201, 22 }, id = "Ajuste_Musica_Relleno" },
	{ t = "img", p = "chip_numero", r = { 1058.8, 885, 56, 56 }, id = "Ajuste_Musica_Tirador" },
	{ t = "txt", s = "70 %", r = { 1192, 900, 68, 27 }, tam = 28, fuente = "titulo", col = "#F4E6CC", alin = "izq", id = "Musica_Valor" },
}
C.HUD = {
	{ t = "img", p = "boton_disco", r = { 48, 40, 112, 112 }, id = "Boton_Pausa" },
	{ t = "arte", p = "arte_emblema_pausa", r = { 62.5, 54.5, 83, 83 } },
	{ t = "img", p = "barra_pista", r = { 180, 76, 280, 30 }, id = "HUD_Progreso" },
	{ t = "img", p = "barra_relleno", r = { 186, 82, 101, 18 }, id = "HUD_Progreso_Relleno" },
	{ t = "txt", s = "38 %", r = { 472, 77, 71, 29 }, tam = 30, fuente = "titulo", col = "#F4E6CC", alin = "izq", borde = "#1A0F08", grosor = 2, id = "HUD_Porcentaje" },
	{ t = "img", p = "hud_pildora", r = { 1640, 60, 220, 70 } },
	{ t = "img", p = "diamante", r = { 1660, 72, 46, 46 } },
	{ t = "txt", s = "4/10", r = { 1716, 77, 83, 38 }, tam = 34, fuente = "titulo", col = "#F4E6CC", alin = "izq", id = "HUD_Diamantes" },
}
return C
