--[[
	DiarioV4Config  (ModuleScript)                                                  · Mixing Line · v4
	Desafío de hoy (nivel, regla, premio, tu mejor de hoy, top 5) + cofre diario con racha de 7 días (día 7 = 3 corazones).
	Un solo botón dorado: JUGAR DESAFÍO, o ABRIR COFRE cuando el cofre está listo.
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
	arte_cofre_abierto = "rbxassetid://70623769110937", -- arte/arte_cofre_abierto.png
	arte_cofre_cerrado = "rbxassetid://111206514216448", -- arte/arte_cofre_cerrado.png
	arte_corazon = "rbxassetid://79663953274718", -- arte/arte_corazon.png
	arte_diorama_primavera = "rbxassetid://115840568873036", -- arte/arte_diorama_primavera.png
	arte_emblema_jugar = "rbxassetid://122430133196615", -- arte/arte_emblema_jugar.png
	arte_medalla_bronce = "rbxassetid://118100534918994", -- arte/arte_medalla_bronce.png
	arte_medalla_oro = "rbxassetid://93247214178176", -- arte/arte_medalla_oro.png
	arte_medalla_plata = "rbxassetid://78613657618279", -- arte/arte_medalla_plata.png
	arte_moneda_nota = "rbxassetid://131761636344588", -- arte/arte_moneda_nota.png
	arte_reloj_arena = "rbxassetid://107970054946665", -- arte/arte_reloj_arena.png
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
	desafio = { nivel = "Primera Luz", n = "Nivel 1", arte = "diorama_primavera", regla = "SIN GUÍA", regla_txt = "sin guía de giros", premio = 100, mejor = "31 ms", mejor_pct = "100 %" },
	top = { { "Mia_gr", "28 ms" }, { "Atheus", "31 ms" }, { "masacradordetrolos", "36 ms" }, { "lunaritmo", "44 ms" }, { "Kevo_77", "52 ms" } },
	yo = "Atheus",
	racha = 3,
	regalo = 25,
	dia7_corazones = 3,
	faltan = "08:41:17",
}   -- datos de EJEMPLO para los mockups: el cliente pone los reales
C.RegaloDiario = 25          -- notas por día (días 1-6), igual que en el juego
C.Dia7Corazones = 3          -- el día 7 es el gordo
C.FondoPared = 0.72
-- Cuenta atrás: el cliente recibe finDelDia (os.time() del próximo reinicio, calculado en el SERVIDOR) y la refresca cada segundo.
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
C.Pantallas = {
	Desafio = {
		{ t = "arte", p = "arte_cartel", r = { 761.5, 0, 397, 228 } },
		{ t = "txt", s = "DIARIO", r = { 881, 131.6, 158, 40 }, tam = 44, fuente = "titulo", col = "#F6D58A", alin = "centro", borde = "#2A1608", grosor = 5, dorado = true },
		{ t = "img", p = "boton_disco", r = { 1772, 72, 104, 104 }, id = "Cerrar" },
		{ t = "icono", p = "ic_cerrar", r = { 1802.2, 102.2, 43.7, 43.7 }, col = "#F4E6CC" },
		{ t = "arte", p = "arte_reloj_arena", r = { 742.5, 236, 39, 60 }, id = "Reloj" },
		{ t = "txt", s = "Nuevo día en", r = { 786, 253, 146, 26 }, tam = 24, fuente = "texto", col = "#C4AE90", alin = "izq" },
		{ t = "txt", s = "08:41:17", r = { 956, 250, 140, 33 }, tam = 36, fuente = "titulo", col = "#F4E6CC", alin = "izq", borde = "#1A0F08", grosor = 2, id = "CuentaAtras" },
		{ t = "img", p = "foco", r = { 80, 300, 640, 800 }, a = 0.8 },
		{ t = "img", p = "rayos_heroe", r = { 0, 428, 800, 800 }, a = 0.8, rot = 8, anim = "girar" },
		{ t = "txt", s = "DESAFÍO DE HOY · NIVEL 1", r = { 106, 335, 267, 30 }, tam = 22, fuente = "texto", col = "#E2B04A", alin = "izq", id = "Desafio_Rotulo" },
		{ t = "bmp", s = "Primera Luz", r = { 110, 370.4, 367, 69.4 }, tam = 56, estilo = "oro", alin = "izq", id = "Desafio_Nivel" },
		{ t = "img", p = "tarima", r = { 110, 660, 600, 150 } },
		{ t = "img", p = "charco_luz", r = { 200, 668, 420, 90 }, a = 0.7 },
		{ t = "arte", p = "arte_diorama_primavera", r = { 235.5, 440, 349, 300 }, id = "Desafio_Arte", anim = "pop" },
		{
			t = "grupo",
			r = { 556, 416, 168, 168 },
			rot = 12,
			id = "Regla",
			anim = "golpe",
			hijos = {
				{ t = "arte", p = "arte_sello_cera", r = { 0.5, 1.5, 167, 165 } },
				{ t = "txt", s = "SIN GUÍA", r = { 12, 49, 145, 39 }, tam = 33, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#5A0E14", grosor = 3, id = "Regla_Texto" },
				{ t = "txt", s = "REGLA", r = { 51, 100, 67, 23 }, tam = 21, fuente = "titulo", col = "#F6D58A", alin = "centro", borde = "#5A0E14", grosor = 2 },
			},
		},
		{ t = "img", p = "placa_peq", r = { 120, 774, 280, 116 } },
		{ t = "txt", s = "PREMIO", r = { 227, 797, 66, 20 }, tam = 16, fuente = "texto", col = "#E2C48A", alin = "centro" },
		{ t = "img", p = "moneda_nota", r = { 178, 826, 44, 44 } },
		{ t = "txt", s = "+100", r = { 228, 833, 90, 33 }, tam = 36, fuente = "titulo", col = "#F6D58A", alin = "izq", borde = "#1A0F08", grosor = 2, id = "Desafio_Premio" },
		{ t = "img", p = "placa_peq", r = { 420, 774, 280, 116 } },
		{ t = "txt", s = "TU MEJOR HOY", r = { 500, 796, 122, 21 }, tam = 16, fuente = "texto", col = "#E2C48A", alin = "centro" },
		{ t = "txt", s = "31 ms", r = { 514, 833, 93, 33 }, tam = 36, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#1A0F08", grosor = 2, id = "Desafio_Mejor" },
		{ t = "img", p = "boton_halo", r = { 110, 870, 600, 240 }, a = 0.3 },
		{ t = "img", p = "boton_primario", r = { 120, 916, 580, 124 }, id = "Boton_Jugar", anim = "pop" },
		{ t = "arte", p = "arte_emblema_jugar", r = { 100, 902, 150, 150 } },
		{ t = "txt", s = "JUGAR DESAFÍO", r = { 253, 944, 374, 57 }, tam = 52, fuente = "titulo", col = "#2A1D15", alin = "centro" },
		{ t = "img", p = "pergamino", r = { 770, 330, 360, 620 } },
		{ t = "txt", s = "TOP 5 DE HOY", r = { 845, 371, 210, 31 }, tam = 34, fuente = "titulo", col = "#3A2414", alin = "centro" },
		{ t = "linea", r = { 810, 420, 280, 0 }, grosor = 2, col = "#B89A6A" },
		{ t = "arte", p = "arte_medalla_oro", r = { 808.5, 436, 43, 68 } },
		{ t = "txt", s = "Mia_gr", r = { 866, 458, 82, 29 }, tam = 22, fuente = "texto", col = "#3A2414", alin = "izq", id = "Top_1_Nombre" },
		{ t = "txt", s = "28 ms", r = { 1021, 457, 79, 27 }, tam = 28, fuente = "titulo", col = "#A87A22", alin = "der", id = "Top_1_Marca" },
		{ t = "img", p = "etiqueta_precio", r = { 790, 524, 320, 76 }, a = 0 },
		{ t = "arte", p = "arte_medalla_plata", r = { 808.5, 528, 43, 68 } },
		{ t = "txt", s = "Atheus", r = { 866, 540, 80, 25 }, tam = 22, fuente = "texto", col = "#3A2414", alin = "izq", id = "Top_2_Nombre" },
		{ t = "txt", s = "tú", r = { 866, 568, 24, 20 }, tam = 16, fuente = "texto", col = "#5E9A4B", alin = "izq" },
		{ t = "txt", s = "31 ms", r = { 1026, 549, 74, 27 }, tam = 28, fuente = "titulo", col = "#7A4A1A", alin = "der", id = "Top_2_Marca" },
		{ t = "arte", p = "arte_medalla_bronce", r = { 808.5, 620, 43, 68 } },
		{ t = "txt", s = "masacradorde…", r = { 866, 643, 157, 24 }, tam = 21, fuente = "texto", col = "#3A2414", alin = "izq", id = "Top_3_Nombre" },
		{ t = "txt", s = "36 ms", r = { 1021, 641, 79, 27 }, tam = 28, fuente = "titulo", col = "#7A4A1A", alin = "der", id = "Top_3_Marca" },
		{ t = "img", p = "chip_numero", r = { 808, 724, 44, 44 } },
		{ t = "txt", s = "4", r = { 819, 735, 22, 24 }, tam = 24, fuente = "titulo", col = "#F4E6CC", alin = "centro" },
		{ t = "txt", s = "lunaritmo", r = { 866, 734, 106, 24 }, tam = 22, fuente = "texto", col = "#3A2414", alin = "izq", id = "Top_4_Nombre" },
		{ t = "txt", s = "44 ms", r = { 1019, 733, 81, 27 }, tam = 28, fuente = "titulo", col = "#7A4A1A", alin = "der", id = "Top_4_Marca" },
		{ t = "img", p = "chip_numero", r = { 808, 816, 44, 44 } },
		{ t = "txt", s = "5", r = { 820, 827, 21, 24 }, tam = 24, fuente = "titulo", col = "#F4E6CC", alin = "centro" },
		{ t = "txt", s = "Kevo_77", r = { 866, 826, 96, 28 }, tam = 22, fuente = "texto", col = "#3A2414", alin = "izq", id = "Top_5_Nombre" },
		{ t = "txt", s = "52 ms", r = { 1023, 825, 77, 27 }, tam = 28, fuente = "titulo", col = "#7A4A1A", alin = "der", id = "Top_5_Marca" },
		{ t = "txt", s = "COFRE DIARIO", r = { 1414, 341, 153, 24 }, tam = 22, fuente = "texto", col = "#E2B04A", alin = "centro" },
		{ t = "txt", s = "Racha: 3 días", r = { 1386, 376, 207, 33 }, tam = 36, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#1A0F08", grosor = 2, id = "Cofre_Estado" },
		{ t = "img", p = "charco_luz", r = { 1290, 560, 400, 90 }, a = 0.3 },
		{ t = "arte", p = "arte_cofre_abierto", r = { 1393, 400, 194, 210 }, oscuro = 0.7, id = "Cofre_Arte" },
		{ t = "img", p = "sello_tinta_verde", r = { 1580, 480, 120, 120 }, a = 0.9, rot = -12 },
		{ t = "txt", s = "HECHO", r = { 1595, 527, 90, 27 }, tam = 27, fuente = "titulo", col = "#5E9A4B", alin = "centro" },
		{ t = "img", p = "cuerda", r = { 1150, 642, 700, 20 } },
		{
			t = "grupo",
			r = { 1162, 652, 88, 112 },
			rot = 2,
			id = "Dia_1",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_grande", r = { 0, 0, 88, 112 }, id = "Dia_1_Etiqueta" },
				{ t = "txt", s = "DÍA 1", r = { 18, 40, 52, 27 }, tam = 19, fuente = "titulo", col = "#3A2414", alin = "centro" },
				{ t = "img", p = "moneda_nota", r = { 16, 70, 22, 22 } },
				{ t = "txt", s = "+25", r = { 38, 73, 32, 19 }, tam = 15, fuente = "texto", col = "#7A5432", alin = "izq" },
				{ t = "img", p = "sello_tinta_verde", r = { 14, 28, 60, 60 }, a = 0.9, rot = -12, id = "Dia_1_Hecho" },
			},
		},
		{
			t = "grupo",
			r = { 1258, 652, 88, 112 },
			rot = -2,
			id = "Dia_2",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_grande", r = { 0, 0, 88, 112 }, id = "Dia_2_Etiqueta" },
				{ t = "txt", s = "DÍA 2", r = { 17, 40, 54, 27 }, tam = 19, fuente = "titulo", col = "#3A2414", alin = "centro" },
				{ t = "img", p = "moneda_nota", r = { 16, 70, 22, 22 } },
				{ t = "txt", s = "+25", r = { 38, 73, 32, 19 }, tam = 15, fuente = "texto", col = "#7A5432", alin = "izq" },
				{ t = "img", p = "sello_tinta_verde", r = { 14, 28, 60, 60 }, a = 0.9, rot = -12, id = "Dia_2_Hecho" },
			},
		},
		{
			t = "grupo",
			r = { 1354, 652, 88, 112 },
			rot = 3,
			id = "Dia_3",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_grande", r = { 0, 0, 88, 112 }, id = "Dia_3_Etiqueta" },
				{ t = "txt", s = "DÍA 3", r = { 17, 40, 54, 27 }, tam = 19, fuente = "titulo", col = "#3A2414", alin = "centro" },
				{ t = "img", p = "moneda_nota", r = { 16, 70, 22, 22 } },
				{ t = "txt", s = "+25", r = { 38, 73, 32, 19 }, tam = 15, fuente = "texto", col = "#7A5432", alin = "izq" },
				{ t = "img", p = "sello_tinta_verde", r = { 14, 28, 60, 60 }, a = 0.9, rot = -12, id = "Dia_3_Hecho" },
			},
		},
		{
			t = "grupo",
			r = { 1450, 652, 88, 112 },
			rot = -1,
			id = "Dia_4",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_grande", r = { 0, 0, 88, 112 }, a = 0.6, id = "Dia_4_Etiqueta" },
				{ t = "txt", s = "DÍA 4", r = { 16, 40, 55, 27 }, tam = 19, fuente = "titulo", col = "#3A2414", alin = "centro" },
				{ t = "img", p = "moneda_nota", r = { 16, 70, 22, 22 } },
				{ t = "txt", s = "+25", r = { 38, 73, 32, 19 }, tam = 15, fuente = "texto", col = "#7A5432", alin = "izq" },
				{ t = "img", p = "sello_tinta_verde", r = { 14, 28, 60, 60 }, a = 0, rot = -12, id = "Dia_4_Hecho" },
			},
		},
		{
			t = "grupo",
			r = { 1546, 652, 88, 112 },
			rot = 2,
			id = "Dia_5",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_grande", r = { 0, 0, 88, 112 }, a = 0.6, id = "Dia_5_Etiqueta" },
				{ t = "txt", s = "DÍA 5", r = { 17, 40, 54, 27 }, tam = 19, fuente = "titulo", col = "#3A2414", alin = "centro" },
				{ t = "img", p = "moneda_nota", r = { 16, 70, 22, 22 } },
				{ t = "txt", s = "+25", r = { 38, 73, 32, 19 }, tam = 15, fuente = "texto", col = "#7A5432", alin = "izq" },
				{ t = "img", p = "sello_tinta_verde", r = { 14, 28, 60, 60 }, a = 0, rot = -12, id = "Dia_5_Hecho" },
			},
		},
		{
			t = "grupo",
			r = { 1642, 652, 88, 112 },
			rot = -3,
			id = "Dia_6",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_grande", r = { 0, 0, 88, 112 }, a = 0.6, id = "Dia_6_Etiqueta" },
				{ t = "txt", s = "DÍA 6", r = { 17, 40, 55, 27 }, tam = 19, fuente = "titulo", col = "#3A2414", alin = "centro" },
				{ t = "img", p = "moneda_nota", r = { 16, 70, 22, 22 } },
				{ t = "txt", s = "+25", r = { 38, 73, 32, 19 }, tam = 15, fuente = "texto", col = "#7A5432", alin = "izq" },
				{ t = "img", p = "sello_tinta_verde", r = { 14, 28, 60, 60 }, a = 0, rot = -12, id = "Dia_6_Hecho" },
			},
		},
		{
			t = "grupo",
			r = { 1740, 650, 128, 150 },
			rot = -3,
			id = "Dia_7",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_grande", r = { 0, 0, 128, 150 } },
				{ t = "txt", s = "DÍA 7", r = { 31, 33, 66, 30 }, tam = 24, fuente = "titulo", col = "#A3242C", alin = "centro" },
				{ t = "img", p = "corazon", r = { 18, 70, 30, 30 } },
				{ t = "img", p = "corazon", r = { 50, 70, 30, 30 } },
				{ t = "img", p = "corazon", r = { 82, 70, 30, 30 } },
				{ t = "txt", s = "3 corazones", r = { 19, 111, 90, 19 }, tam = 15, fuente = "texto", col = "#7A5432", alin = "centro" },
			},
		},
		{ t = "img", p = "pinza", r = { 1197, 632, 18, 40 } },
		{ t = "img", p = "pinza", r = { 1293, 632, 18, 40 } },
		{ t = "img", p = "pinza", r = { 1389, 632, 18, 40 } },
		{ t = "img", p = "pinza", r = { 1485, 632, 18, 40 } },
		{ t = "img", p = "pinza", r = { 1581, 632, 18, 40 } },
		{ t = "img", p = "pinza", r = { 1677, 632, 18, 40 } },
		{ t = "img", p = "pinza", r = { 1795, 632, 18, 40 } },
		{ t = "img", p = "hud_pildora", r = { 1260, 940, 460, 76 } },
		{ t = "icono", p = "ic_check", r = { 1300, 960, 36, 36 }, col = "#5E9A4B" },
		{ t = "txt", s = "Abierto hoy · vuelve mañana", r = { 1344, 967, 291, 30 }, tam = 22, fuente = "texto", col = "#F4E6CC", alin = "izq", id = "Cofre_Pista" },
	},
	CofreListo = {
		{ t = "arte", p = "arte_cartel", r = { 761.5, 0, 397, 228 } },
		{ t = "txt", s = "DIARIO", r = { 881, 131.6, 158, 40 }, tam = 44, fuente = "titulo", col = "#F6D58A", alin = "centro", borde = "#2A1608", grosor = 5, dorado = true },
		{ t = "img", p = "boton_disco", r = { 1772, 72, 104, 104 }, id = "Cerrar" },
		{ t = "icono", p = "ic_cerrar", r = { 1802.2, 102.2, 43.7, 43.7 }, col = "#F4E6CC" },
		{ t = "arte", p = "arte_reloj_arena", r = { 742.5, 236, 39, 60 }, id = "Reloj" },
		{ t = "txt", s = "Nuevo día en", r = { 786, 253, 146, 26 }, tam = 24, fuente = "texto", col = "#C4AE90", alin = "izq" },
		{ t = "txt", s = "08:41:17", r = { 956, 250, 140, 33 }, tam = 36, fuente = "titulo", col = "#F4E6CC", alin = "izq", borde = "#1A0F08", grosor = 2, id = "CuentaAtras" },
		{ t = "txt", s = "DESAFÍO DE HOY · NIVEL 1", r = { 106, 335, 267, 30 }, tam = 22, fuente = "texto", col = "#E2B04A", alin = "izq", id = "Desafio_Rotulo" },
		{ t = "bmp", s = "Primera Luz", r = { 110, 370.4, 367, 69.4 }, tam = 56, estilo = "oro", alin = "izq", id = "Desafio_Nivel" },
		{ t = "img", p = "tarima", r = { 110, 660, 600, 150 } },
		{ t = "img", p = "charco_luz", r = { 200, 668, 420, 90 }, a = 0.3 },
		{ t = "arte", p = "arte_diorama_primavera", r = { 235.5, 440, 349, 300 }, oscuro = 0.8, id = "Desafio_Arte", anim = "pop" },
		{
			t = "grupo",
			r = { 556, 416, 168, 168 },
			rot = 12,
			id = "Regla",
			anim = "golpe",
			hijos = {
				{ t = "arte", p = "arte_sello_cera", r = { 0.5, 1.5, 167, 165 } },
				{ t = "txt", s = "SIN GUÍA", r = { 12, 49, 145, 39 }, tam = 33, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#5A0E14", grosor = 3, id = "Regla_Texto" },
				{ t = "txt", s = "REGLA", r = { 51, 100, 67, 23 }, tam = 21, fuente = "titulo", col = "#F6D58A", alin = "centro", borde = "#5A0E14", grosor = 2 },
			},
		},
		{ t = "img", p = "placa_peq", r = { 120, 774, 280, 116 } },
		{ t = "txt", s = "PREMIO", r = { 227, 797, 66, 20 }, tam = 16, fuente = "texto", col = "#E2C48A", alin = "centro" },
		{ t = "img", p = "moneda_nota", r = { 178, 826, 44, 44 } },
		{ t = "txt", s = "+100", r = { 228, 833, 90, 33 }, tam = 36, fuente = "titulo", col = "#F6D58A", alin = "izq", borde = "#1A0F08", grosor = 2, id = "Desafio_Premio" },
		{ t = "img", p = "placa_peq", r = { 420, 774, 280, 116 } },
		{ t = "txt", s = "TU MEJOR HOY", r = { 500, 796, 122, 21 }, tam = 16, fuente = "texto", col = "#E2C48A", alin = "centro" },
		{ t = "txt", s = "31 ms", r = { 514, 833, 93, 33 }, tam = 36, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#1A0F08", grosor = 2, id = "Desafio_Mejor" },
		{ t = "img", p = "boton_secundario", r = { 170, 926, 480, 104 }, id = "Boton_Jugar" },
		{ t = "txt", s = "Jugar desafío", r = { 290, 959, 240, 45 }, tam = 40, fuente = "titulo", col = "#E2B04A", alin = "centro" },
		{ t = "img", p = "pergamino", r = { 770, 330, 360, 620 } },
		{ t = "txt", s = "TOP 5 DE HOY", r = { 845, 371, 210, 31 }, tam = 34, fuente = "titulo", col = "#3A2414", alin = "centro" },
		{ t = "linea", r = { 810, 420, 280, 0 }, grosor = 2, col = "#B89A6A" },
		{ t = "arte", p = "arte_medalla_oro", r = { 808.5, 436, 43, 68 } },
		{ t = "txt", s = "Mia_gr", r = { 866, 458, 82, 29 }, tam = 22, fuente = "texto", col = "#3A2414", alin = "izq", id = "Top_1_Nombre" },
		{ t = "txt", s = "28 ms", r = { 1021, 457, 79, 27 }, tam = 28, fuente = "titulo", col = "#A87A22", alin = "der", id = "Top_1_Marca" },
		{ t = "img", p = "etiqueta_precio", r = { 790, 524, 320, 76 }, a = 0 },
		{ t = "arte", p = "arte_medalla_plata", r = { 808.5, 528, 43, 68 } },
		{ t = "txt", s = "Atheus", r = { 866, 540, 80, 25 }, tam = 22, fuente = "texto", col = "#3A2414", alin = "izq", id = "Top_2_Nombre" },
		{ t = "txt", s = "tú", r = { 866, 568, 24, 20 }, tam = 16, fuente = "texto", col = "#5E9A4B", alin = "izq" },
		{ t = "txt", s = "31 ms", r = { 1026, 549, 74, 27 }, tam = 28, fuente = "titulo", col = "#7A4A1A", alin = "der", id = "Top_2_Marca" },
		{ t = "arte", p = "arte_medalla_bronce", r = { 808.5, 620, 43, 68 } },
		{ t = "txt", s = "masacradorde…", r = { 866, 643, 157, 24 }, tam = 21, fuente = "texto", col = "#3A2414", alin = "izq", id = "Top_3_Nombre" },
		{ t = "txt", s = "36 ms", r = { 1021, 641, 79, 27 }, tam = 28, fuente = "titulo", col = "#7A4A1A", alin = "der", id = "Top_3_Marca" },
		{ t = "img", p = "chip_numero", r = { 808, 724, 44, 44 } },
		{ t = "txt", s = "4", r = { 819, 735, 22, 24 }, tam = 24, fuente = "titulo", col = "#F4E6CC", alin = "centro" },
		{ t = "txt", s = "lunaritmo", r = { 866, 734, 106, 24 }, tam = 22, fuente = "texto", col = "#3A2414", alin = "izq", id = "Top_4_Nombre" },
		{ t = "txt", s = "44 ms", r = { 1019, 733, 81, 27 }, tam = 28, fuente = "titulo", col = "#7A4A1A", alin = "der", id = "Top_4_Marca" },
		{ t = "img", p = "chip_numero", r = { 808, 816, 44, 44 } },
		{ t = "txt", s = "5", r = { 820, 827, 21, 24 }, tam = 24, fuente = "titulo", col = "#F4E6CC", alin = "centro" },
		{ t = "txt", s = "Kevo_77", r = { 866, 826, 96, 28 }, tam = 22, fuente = "texto", col = "#3A2414", alin = "izq", id = "Top_5_Nombre" },
		{ t = "txt", s = "52 ms", r = { 1023, 825, 77, 27 }, tam = 28, fuente = "titulo", col = "#7A4A1A", alin = "der", id = "Top_5_Marca" },
		{ t = "img", p = "foco", r = { 1170, 300, 640, 800 }, a = 0.8 },
		{ t = "img", p = "rayos_heroe", r = { 1090, 428, 800, 800 }, a = 0.8, rot = 8, anim = "girar" },
		{ t = "txt", s = "COFRE DIARIO", r = { 1414, 341, 153, 24 }, tam = 22, fuente = "texto", col = "#E2B04A", alin = "centro" },
		{ t = "txt", s = "Día 4 listo para abrir", r = { 1329, 376, 322, 40 }, tam = 36, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#1A0F08", grosor = 2, id = "Cofre_Estado" },
		{ t = "img", p = "charco_luz", r = { 1290, 560, 400, 90 }, a = 0.8 },
		{ t = "arte", p = "arte_cofre_cerrado", r = { 1380.5, 410, 219, 200 }, id = "Cofre_Arte", anim = "pop" },
		{ t = "img", p = "destello", r = { 1310, 440, 30, 30 }, a = 0.9 },
		{ t = "img", p = "destello", r = { 1640, 470, 24, 24 }, a = 0.9 },
		{ t = "img", p = "cuerda", r = { 1150, 642, 700, 20 } },
		{
			t = "grupo",
			r = { 1162, 652, 88, 112 },
			rot = 2,
			id = "Dia_1",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_grande", r = { 0, 0, 88, 112 }, id = "Dia_1_Etiqueta" },
				{ t = "txt", s = "DÍA 1", r = { 18, 40, 52, 27 }, tam = 19, fuente = "titulo", col = "#3A2414", alin = "centro" },
				{ t = "img", p = "moneda_nota", r = { 16, 70, 22, 22 } },
				{ t = "txt", s = "+25", r = { 38, 73, 32, 19 }, tam = 15, fuente = "texto", col = "#7A5432", alin = "izq" },
				{ t = "img", p = "sello_tinta_verde", r = { 14, 28, 60, 60 }, a = 0.9, rot = -12, id = "Dia_1_Hecho" },
			},
		},
		{
			t = "grupo",
			r = { 1258, 652, 88, 112 },
			rot = -2,
			id = "Dia_2",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_grande", r = { 0, 0, 88, 112 }, id = "Dia_2_Etiqueta" },
				{ t = "txt", s = "DÍA 2", r = { 17, 40, 54, 27 }, tam = 19, fuente = "titulo", col = "#3A2414", alin = "centro" },
				{ t = "img", p = "moneda_nota", r = { 16, 70, 22, 22 } },
				{ t = "txt", s = "+25", r = { 38, 73, 32, 19 }, tam = 15, fuente = "texto", col = "#7A5432", alin = "izq" },
				{ t = "img", p = "sello_tinta_verde", r = { 14, 28, 60, 60 }, a = 0.9, rot = -12, id = "Dia_2_Hecho" },
			},
		},
		{
			t = "grupo",
			r = { 1354, 652, 88, 112 },
			rot = 3,
			id = "Dia_3",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_grande", r = { 0, 0, 88, 112 }, id = "Dia_3_Etiqueta" },
				{ t = "txt", s = "DÍA 3", r = { 17, 40, 54, 27 }, tam = 19, fuente = "titulo", col = "#3A2414", alin = "centro" },
				{ t = "img", p = "moneda_nota", r = { 16, 70, 22, 22 } },
				{ t = "txt", s = "+25", r = { 38, 73, 32, 19 }, tam = 15, fuente = "texto", col = "#7A5432", alin = "izq" },
				{ t = "img", p = "sello_tinta_verde", r = { 14, 28, 60, 60 }, a = 0.9, rot = -12, id = "Dia_3_Hecho" },
			},
		},
		{
			t = "grupo",
			r = { 1450, 652, 88, 112 },
			rot = -1,
			id = "Dia_4",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_grande", r = { 0, 0, 88, 112 }, id = "Dia_4_Etiqueta" },
				{ t = "txt", s = "DÍA 4", r = { 16, 40, 55, 27 }, tam = 19, fuente = "titulo", col = "#3A2414", alin = "centro" },
				{ t = "img", p = "moneda_nota", r = { 16, 70, 22, 22 } },
				{ t = "txt", s = "+25", r = { 38, 73, 32, 19 }, tam = 15, fuente = "texto", col = "#7A5432", alin = "izq" },
				{ t = "img", p = "sello_tinta_verde", r = { 14, 28, 60, 60 }, a = 0, rot = -12, id = "Dia_4_Hecho" },
			},
		},
		{
			t = "grupo",
			r = { 1546, 652, 88, 112 },
			rot = 2,
			id = "Dia_5",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_grande", r = { 0, 0, 88, 112 }, a = 0.6, id = "Dia_5_Etiqueta" },
				{ t = "txt", s = "DÍA 5", r = { 17, 40, 54, 27 }, tam = 19, fuente = "titulo", col = "#3A2414", alin = "centro" },
				{ t = "img", p = "moneda_nota", r = { 16, 70, 22, 22 } },
				{ t = "txt", s = "+25", r = { 38, 73, 32, 19 }, tam = 15, fuente = "texto", col = "#7A5432", alin = "izq" },
				{ t = "img", p = "sello_tinta_verde", r = { 14, 28, 60, 60 }, a = 0, rot = -12, id = "Dia_5_Hecho" },
			},
		},
		{
			t = "grupo",
			r = { 1642, 652, 88, 112 },
			rot = -3,
			id = "Dia_6",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_grande", r = { 0, 0, 88, 112 }, a = 0.6, id = "Dia_6_Etiqueta" },
				{ t = "txt", s = "DÍA 6", r = { 17, 40, 55, 27 }, tam = 19, fuente = "titulo", col = "#3A2414", alin = "centro" },
				{ t = "img", p = "moneda_nota", r = { 16, 70, 22, 22 } },
				{ t = "txt", s = "+25", r = { 38, 73, 32, 19 }, tam = 15, fuente = "texto", col = "#7A5432", alin = "izq" },
				{ t = "img", p = "sello_tinta_verde", r = { 14, 28, 60, 60 }, a = 0, rot = -12, id = "Dia_6_Hecho" },
			},
		},
		{
			t = "grupo",
			r = { 1740, 650, 128, 150 },
			rot = -3,
			id = "Dia_7",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_grande", r = { 0, 0, 128, 150 } },
				{ t = "txt", s = "DÍA 7", r = { 31, 33, 66, 30 }, tam = 24, fuente = "titulo", col = "#A3242C", alin = "centro" },
				{ t = "img", p = "corazon", r = { 18, 70, 30, 30 } },
				{ t = "img", p = "corazon", r = { 50, 70, 30, 30 } },
				{ t = "img", p = "corazon", r = { 82, 70, 30, 30 } },
				{ t = "txt", s = "3 corazones", r = { 19, 111, 90, 19 }, tam = 15, fuente = "texto", col = "#7A5432", alin = "centro" },
			},
		},
		{ t = "img", p = "pinza", r = { 1197, 632, 18, 40 } },
		{ t = "img", p = "pinza", r = { 1293, 632, 18, 40 } },
		{ t = "img", p = "pinza", r = { 1389, 632, 18, 40 } },
		{ t = "img", p = "pinza", r = { 1485, 632, 18, 40 } },
		{ t = "img", p = "pinza", r = { 1581, 632, 18, 40 } },
		{ t = "img", p = "pinza", r = { 1677, 632, 18, 40 } },
		{ t = "img", p = "pinza", r = { 1795, 632, 18, 40 } },
		{ t = "img", p = "boton_halo", r = { 1190, 870, 600, 240 }, a = 0.3 },
		{ t = "img", p = "boton_primario", r = { 1210, 916, 560, 124 }, id = "Boton_AbrirCofre", anim = "pop" },
		{ t = "txt", s = "ABRIR COFRE", r = { 1328, 954, 324, 48 }, tam = 54, fuente = "titulo", col = "#2A1D15", alin = "centro" },
	},
}
return C
