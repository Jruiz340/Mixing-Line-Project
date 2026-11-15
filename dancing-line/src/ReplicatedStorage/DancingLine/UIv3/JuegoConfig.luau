--[[
	UIJuegoV3Config  (ModuleScript)  ->  ReplicatedStorage/UIJuegoV3/UIJuegoV3Config                    · UI DEL JUEGO v3
	HUD + menús (Niveles, Récords, Comunidad, Editor, Perfil) como escenario ilustrado.
	Generado por scripts/make_config3.py: C.HUD / C.Pantallas / C.Capas son EXACTAMENTE los elementos de los mockups.

	REGLAS:
	  1. Un solo foco por pantalla (JUGAR en el HUD y en Niveles, "Ir al Editor" en Comunidad, "Crear nivel" en Editor).
	  2. El botón "Cofre del ritmo" (OFERTAS v2) NO se toca: sigue siendo OfertasBoton.client.lua.
	  3. Borrar SIEMPRE pasa por la confirmación (C.Capas.ConfirmarBorrar). Es el único botón rojo.
	  4. HUD: Izquierda anclada a la izquierda (respeta ScreenInsets.CoreUISafeInsets), Centro anclado al centro.
]]
local C = {}
C.VERSION = 3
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
	arte_avatar = "rbxassetid://95761776249841", -- arte/arte_avatar.png
	arte_banco_trabajo = "rbxassetid://93304828823331", -- arte/arte_banco_trabajo.png (resubido el 16/11: el id viejo salía en blanco)
	arte_busto = "rbxassetid://77532049294166", -- arte/arte_busto.png
	arte_candado = "rbxassetid://127274730298757", -- arte/arte_candado.png
	arte_cartel = "rbxassetid://123591456598282", -- arte/arte_cartel.png
	arte_corona_diamante = "rbxassetid://132239853650905", -- arte/arte_corona_diamante.png
	arte_diorama_ambar = "rbxassetid://112840259336356", -- arte/arte_diorama_ambar.png
	arte_diorama_escarcha = "rbxassetid://91264430121108", -- arte/arte_diorama_escarcha.png
	arte_diorama_fragua = "rbxassetid://140030953685098", -- arte/arte_diorama_fragua.png
	arte_diorama_primavera = "rbxassetid://115840568873036", -- arte/arte_diorama_primavera.png
	arte_emblema_jugar = "rbxassetid://122430133196615", -- arte/arte_emblema_jugar.png
	arte_estante = "rbxassetid://86417685383609", -- arte/arte_estante.png
	arte_fogata = "rbxassetid://105226126626102", -- arte/arte_fogata.png
	arte_gema = "rbxassetid://92989299668343", -- arte/arte_gema.png
	arte_herramientas = "rbxassetid://133418740118579", -- arte/arte_herramientas.png
	arte_medalla_bronce = "rbxassetid://118100534918994", -- arte/arte_medalla_bronce.png
	arte_medalla_oro = "rbxassetid://93247214178176", -- arte/arte_medalla_oro.png
	arte_medalla_plata = "rbxassetid://78613657618279", -- arte/arte_medalla_plata.png
	arte_moneda_nota = "rbxassetid://131761636344588", -- arte/arte_moneda_nota.png
	arte_pedestal = "rbxassetid://94860216373128", -- arte/arte_pedestal.png
	arte_podio = "rbxassetid://130138949091560", -- arte/arte_podio.png
	arte_puesto = "rbxassetid://81406719245332", -- arte/arte_puesto.png
	arte_sello_cera = "rbxassetid://93831953189088", -- arte/arte_sello_cera.png
	arte_trofeo = "rbxassetid://89159069210549", -- arte/arte_trofeo.png
	arte_vitrina_tapada = "rbxassetid://93391495299143", -- arte/arte_vitrina_tapada.png
	ic_acero = "rbxassetid://109854214792799", -- iconos/ic_acero.png (blanco, se tiñe)
	ic_bandera = "rbxassetid://112068140723309", -- iconos/ic_bandera.png (blanco, se tiñe)
	ic_buscar = "rbxassetid://81372614923875", -- iconos/ic_buscar.png (blanco, se tiñe)
	ic_caida = "rbxassetid://92505513146375", -- iconos/ic_caida.png (blanco, se tiñe)
	ic_candado = "rbxassetid://123605173738437", -- iconos/ic_candado.png (blanco, se tiñe)
	ic_casa = "rbxassetid://122309294666087", -- iconos/ic_casa.png (blanco, se tiñe)
	ic_cerrar = "rbxassetid://103834479509756", -- iconos/ic_cerrar.png (blanco, se tiñe)
	ic_check = "rbxassetid://97546982362791", -- iconos/ic_check.png (blanco, se tiñe)
	ic_chevron_abajo = "rbxassetid://100109264419402", -- iconos/ic_chevron_abajo.png (blanco, se tiñe)
	ic_chevron_arriba = "rbxassetid://73947837704203", -- iconos/ic_chevron_arriba.png (blanco, se tiñe)
	ic_chevron_der = "rbxassetid://94720861200664", -- iconos/ic_chevron_der.png (blanco, se tiñe)
	ic_chevron_izq = "rbxassetid://76002581126623", -- iconos/ic_chevron_izq.png (blanco, se tiñe)
	ic_codigo = "rbxassetid://72014781505492", -- iconos/ic_codigo.png (blanco, se tiñe)
	ic_cofre = "rbxassetid://137839093912551", -- iconos/ic_cofre.png (blanco, se tiñe)
	ic_comunidad = "rbxassetid://84107646743552", -- iconos/ic_comunidad.png (blanco, se tiñe)
	ic_copiar = "rbxassetid://85428740274196", -- iconos/ic_copiar.png (blanco, se tiñe)
	ic_corazon = "rbxassetid://81626779000138", -- iconos/ic_corazon.png (blanco, se tiñe)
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
	ic_gafas = "rbxassetid://86395775314097", -- iconos/ic_gafas.png (blanco, se tiñe)
	ic_guia = "rbxassetid://107237541592995", -- iconos/ic_guia.png (blanco, se tiñe)
	ic_info = "rbxassetid://105718197852647", -- iconos/ic_info.png (blanco, se tiñe)
	ic_jugar = "rbxassetid://135071399442795", -- iconos/ic_jugar.png (blanco, se tiñe)
	ic_linea = "rbxassetid://83850559495857", -- iconos/ic_linea.png (blanco, se tiñe)
	ic_logros = "rbxassetid://86881801891371", -- iconos/ic_logros.png (blanco, se tiñe)
	ic_mapear = "rbxassetid://84770117415686", -- iconos/ic_mapear.png (blanco, se tiñe)
	ic_mas = "rbxassetid://107077391655052", -- iconos/ic_mas.png (blanco, se tiñe)
	ic_mas_opciones = "rbxassetid://72301570981117", -- iconos/ic_mas_opciones.png (blanco, se tiñe)
	ic_musica = "rbxassetid://98595573265288", -- iconos/ic_musica.png (blanco, se tiñe)
	ic_neon = "rbxassetid://74042252253727", -- iconos/ic_neon.png (blanco, se tiñe)
	ic_niveles = "rbxassetid://101970245939732", -- iconos/ic_niveles.png (blanco, se tiñe)
	ic_nota = "rbxassetid://110211231927469", -- iconos/ic_nota.png (blanco, se tiñe)
	ic_papelera = "rbxassetid://86231944395256", -- iconos/ic_papelera.png (blanco, se tiñe)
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
	boton_peligro = { tipo = "Slice", slice = Rect.new(44, 44, 388, 100), pad = 16, w = 432, h = 144 }, -- Botón destructivo (Borrar): cera roja, solo en confirmaciones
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

-- Qué hace cada botón del HUD. tipo: "pantalla" (abre un menú v3) | "tienda" (abre la Tienda Premium v3 en esa página)
-- | "accion" (dispara ReplicatedStorage.UIJuegoV3.Accion:Fire(nombre, ...) para que tu juego responda)
C.Acciones = {
	Tienda = { "tienda", "Potenciadores" },
	Premium = { "tienda", "Destacado" },
	Logros = { "accion", "Logros" },
	["Récords"] = { "pantalla", "Records" },
	Comunidad = { "pantalla", "Comunidad" },
	Perfil = { "pantalla", "Perfil" },
	Jugar = { "pantalla", "Niveles" },
	Editor = { "pantalla", "Editor" },
	Revisar = { "accion", "Revisar" },
	Mapear = { "accion", "Mapear" },
	["Dueño"] = { "accion", "Dueno" },
}
C.Tabs = { Niveles = "Niveles", Comunidad = "Comunidad", ["Récords"] = "Records", Perfil = "Perfil", Editor = "Editor" }
C.FondoPared = 0.72

-- Datos de ejemplo (ui-juego v2). El cliente los reemplaza con PUENTE.datos().
C.Datos = {
	jugador = { nombre = "Atheus", titulo = "Perfeccionista", notas = "13 267", vidas = 10 },
	menu = { "Tienda", "Premium", "Logros", "Récords", "Comunidad", "Perfil" },
	creador = { "Editor", "Revisar", "Mapear", "Dueño" },
	niveles = {
		{
			id = "PrimeraLuz",
			n = "01",
			nombre = "Primera Luz",
			zona = "Nivel 1 · Montañas y primavera",
			desc = "Del lago al amanecer, por las mesetas del valle",
			dif = 1,
			dur = "1:55",
			bpm = "105 BPM",
			progreso = 100,
			coronas = "10 / 10",
			arte = "diorama_primavera",
			estado = "Completado",
			record = "Atheus · 30 ms",
		},
		{
			id = "RutaAmbar",
			n = "02",
			nombre = "Ruta de Ámbar",
			zona = "Nivel 2 · Otoño",
			desc = "",
			dif = 2,
			dur = "2:10",
			bpm = "112 BPM",
			progreso = 100,
			coronas = "10 / 10",
			arte = "diorama_ambar",
			estado = "Completado",
		},
		{
			id = "SendaEscarcha",
			n = "03",
			nombre = "Senda de Escarcha",
			zona = "Nivel 3 · Invierno",
			desc = "",
			dif = 3,
			dur = "2:20",
			bpm = "118 BPM",
			progreso = 100,
			coronas = "10 / 10",
			arte = "diorama_escarcha",
			estado = "Completado",
		},
		{
			id = "LaFragua",
			n = "04",
			nombre = "La Fragua",
			zona = "Nivel 4 · Volcán",
			desc = "",
			dif = 4,
			dur = "2:35",
			bpm = "126 BPM",
			progreso = 100,
			coronas = "10 / 10",
			arte = "diorama_fragua",
			estado = "Completado",
		},
	},
	records = {
		PrimeraLuz = {
			{ nombre = "Atheus", marca = "30 ms" },
			{ nombre = "masacradordetrolos", marca = "36 ms" },
			{ nombre = "Atheus", marca = "41 ms" },
		},
	},
	editor = {
		{ id = "n1", nombre = "Nivel nuevo", fecha = "13/11/2026 · 16:48" },
		{ id = "n2", nombre = "si", fecha = "13/11/2026 · 00:47" },
		{ id = "n3", nombre = "Nivel nuevo", fecha = "12/11/2026 · 19:05" },
	},
	perfil = {
		partidas = "239",
		completadas = "81",
		caidas = "158",
		coronas = "18",
		notas = "8 819",
		logros = "16/17",
		racha = "1",
		fama = "306",
		niveles = "6 de 7",
		diamantes = "40",
		guia = "Guía de giros",
		musica = "70 %",
	},
}

--[[ Formato de cada elemento (px de diseño en un marco 1920x1080; rot en grados, sentido de los mockups -> el kit usa -rot):
	t = "img"    p = pieza de ui_png (C.Piezas)      r = {x,y,w,h}  a = opacidad  rot  id  anim
	t = "arte"   p = "arte_*" (siempre Fit)          r  a  rot  flip  oscuro (0..1 multiplica el color)
	t = "icono"  p = "ic_*" (blanco, se tiñe col)    r  col
	t = "txt"    s = texto  tam  fuente ("titulo"|"texto")  col  alin ("izq"|"centro"|"der")  borde (color UIStroke)  grosor  tachado  dorado
	t = "precio" n = Robux (referencia: el cliente pone el precio REAL)  tam  col
	t = "grupo"  r  rot  hijos = { ... } (coordenadas relativas al grupo)   (etiquetas colgantes, sellos)
	t = "linea"  r  grosor  col  inv (diagonal de arriba-dcha a abajo-izq)
	id: los que empiezan por "Comprar_" son interactivos (ImageButton). anim: pop | caer | golpe | balanceo | girar
]]
C.HUD = {
	Izquierda = {
		{
			t = "grupo",
			r = { 30, 28, 460, 160 },
			id = "TarjetaJugador",
			anim = "caer",
			hijos = {
				{ t = "img", p = "tablon", r = { 70, 22, 380, 112 } },
				{ t = "txt", s = "Atheus", r = { 166, 47, 122, 35 }, tam = 38, fuente = "titulo", col = "#F4E6CC", alin = "izq", borde = "#1A0F08", grosor = 3, id = "Jugador_Nombre" },
				{ t = "img", p = "cinta_morada", r = { 150, 96, 260, 44 } },
				{ t = "txt", s = "PERFECCIONISTA", r = { 200, 107, 160, 22 }, tam = 20, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#2A0F44", grosor = 2, id = "Jugador_Titulo" },
				{ t = "img", p = "boton_disco", r = { 0, 0, 150, 150 } },
				{ t = "arte", p = "arte_avatar", r = { 35.5, 22, 79, 106 }, id = "Jugador_Avatar" },
			},
		},
		{ t = "img", p = "hud_pildora", r = { 40, 204, 270, 66 } },
		{ t = "icono", p = "ic_nota", r = { 62, 221, 32, 32 }, col = "#E2B04A" },
		{ t = "txt", s = "13 267", r = { 102, 222, 106, 33 }, tam = 36, fuente = "titulo", col = "#F4E6CC", alin = "izq", id = "Saldo" },
		{ t = "img", p = "chip_oro_lleno", r = { 250, 214, 48, 48 }, id = "MasNotas" },
		{ t = "icono", p = "ic_mas", r = { 260, 224, 28, 28 }, col = "#2A1D15" },
		{ t = "img", p = "hud_pildora", r = { 322, 204, 150, 66 } },
		{ t = "icono", p = "ic_corazon", r = { 342, 222, 30, 30 }, col = "#E2504F" },
		{ t = "txt", s = "10", r = { 380, 222, 46, 33 }, tam = 36, fuente = "titulo", col = "#F4E6CC", alin = "izq", id = "Vidas" },
		{ t = "img", p = "boton_disco", r = { 48, 300, 120, 120 }, id = "Boton_Tienda" },
		{ t = "arte", p = "arte_puesto", r = { 65, 318.1, 86, 79 } },
		{ t = "txt", s = "Tienda", r = { 71, 426, 73, 24 }, tam = 21, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3 },
		{ t = "img", p = "boton_disco", r = { 224, 300, 120, 120 }, id = "Boton_Premium" },
		{ t = "arte", p = "arte_gema", r = { 241, 320.1, 86, 75 } },
		{ t = "txt", s = "Premium", r = { 239, 426, 91, 24 }, tam = 21, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3 },
		{ t = "img", p = "boton_disco", r = { 48, 472, 120, 120 }, id = "Boton_Logros" },
		{ t = "arte", p = "arte_trofeo", r = { 70.5, 486.6, 75, 86 } },
		{ t = "txt", s = "Logros", r = { 72, 599, 73, 28 }, tam = 21, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3 },
		{ t = "img", p = "boton_disco", r = { 224, 472, 120, 120 }, id = "Boton_Récords" },
		{ t = "arte", p = "arte_medalla_oro", r = { 256.5, 486.6, 55, 86 } },
		{ t = "txt", s = "Récords", r = { 242, 597, 84, 26 }, tam = 21, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3 },
		{ t = "img", p = "boton_disco", r = { 48, 644, 120, 120 }, id = "Boton_Comunidad" },
		{ t = "arte", p = "arte_fogata", r = { 65, 673.6, 86, 56 } },
		{ t = "txt", s = "Comunidad", r = { 51, 770, 114, 24 }, tam = 21, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3 },
		{ t = "img", p = "boton_disco", r = { 224, 644, 120, 120 }, id = "Boton_Perfil" },
		{ t = "arte", p = "arte_avatar", r = { 251.5, 658.6, 65, 86 } },
		{ t = "txt", s = "Perfil", r = { 253, 770, 62, 24 }, tam = 21, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3 },
		{ t = "img", p = "tablon", r = { 40, 820, 320, 92 }, id = "Boton_Creador" },
		{ t = "arte", p = "arte_herramientas", r = { 65.5, 812, 81, 100 }, rot = 8 },
		{ t = "txt", s = "Creador", r = { 166, 851, 125, 31 }, tam = 34, fuente = "titulo", col = "#F4E6CC", alin = "izq", borde = "#1A0F08", grosor = 3 },
		{ t = "icono", p = "ic_chevron_der", r = { 312, 850, 32, 32 }, col = "#C4AE90", id = "Creador_Flecha" },
	},
	Centro = {
		{ t = "img", p = "hud_pildora", r = { 700, 28, 520, 64 } },
		{ t = "txt", s = "Explora el parque o toca JUGAR", r = { 782, 49, 356, 30 }, tam = 24, fuente = "texto", col = "#F4E6CC", alin = "centro", id = "Pista" },
		{ t = "img", p = "rayos_heroe", r = { 760, 760, 400, 400 }, a = 0.3, anim = "girar" },
		{ t = "img", p = "boton_halo", r = { 700, 800, 520, 300 }, a = 0.5 },
		{ t = "img", p = "boton_primario", r = { 690, 904, 560, 132 }, id = "Boton_Jugar", anim = "pop" },
		{ t = "arte", p = "arte_emblema_jugar", r = { 660, 872, 190, 190 }, id = "Jugar_Emblema" },
		{ t = "txt", s = "JUGAR", r = { 903, 939, 215, 59 }, tam = 70, fuente = "titulo", col = "#2A1D15", alin = "centro" },
	},
	Bandeja = {
		{ t = "linea", r = { 360, 780, 40, 86 }, grosor = 4, col = "#C9A46A", inv = true },
		{ t = "img", p = "tablon", r = { 388, 676, 560, 152 }, id = "Bandeja_Creador", anim = "caer" },
		{ t = "img", p = "boton_disco", r = { 420, 692, 92, 92 }, id = "Boton_Editor" },
		{ t = "icono", p = "ic_editor", r = { 445.8, 717.8, 40.5, 40.5 }, col = "#F4E6CC" },
		{ t = "txt", s = "Editor", r = { 432, 790, 67, 24 }, tam = 21, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3 },
		{ t = "img", p = "boton_disco", r = { 548, 692, 92, 92 }, id = "Boton_Revisar" },
		{ t = "icono", p = "ic_revisar", r = { 573.8, 717.8, 40.5, 40.5 }, col = "#F4E6CC" },
		{ t = "txt", s = "Revisar", r = { 555, 790, 79, 25 }, tam = 21, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3 },
		{ t = "img", p = "boton_disco", r = { 676, 692, 92, 92 }, id = "Boton_Mapear" },
		{ t = "icono", p = "ic_mapear", r = { 701.8, 717.8, 40.5, 40.5 }, col = "#F4E6CC" },
		{ t = "txt", s = "Mapear", r = { 682, 791, 80, 28 }, tam = 21, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3 },
		{ t = "img", p = "boton_disco", r = { 804, 692, 92, 92 }, id = "Boton_Dueño" },
		{ t = "icono", p = "ic_dueno", r = { 829.8, 717.8, 40.5, 40.5 }, col = "#F4E6CC" },
		{ t = "txt", s = "Dueño", r = { 816, 789, 69, 25 }, tam = 21, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3 },
	},
}
C.Pantallas = {
	Niveles = {
		{ t = "img", p = "foco", r = { 240, 40, 720, 900 }, a = 0.9 },
		{ t = "img", p = "rayos_heroe", r = { 150, 184, 900, 900 }, a = 0.9, rot = 8, anim = "girar" },
		{ t = "img", p = "cortina", r = { 110, 56, 170, 700 } },
		{ t = "img", p = "cortina", r = { 920, 56, 170, 700 } },
		{ t = "img", p = "tarima", r = { 200, 600, 800, 204 } },
		{ t = "img", p = "charco_luz", r = { 330, 610, 540, 120 }, a = 0.8 },
		{ t = "arte", p = "arte_diorama_primavera", r = { 326.5, 210, 547, 470 }, id = "Diorama", anim = "pop" },
		{ t = "img", p = "mota", r = { 868, 357, 18, 18 }, a = 0.5 },
		{ t = "img", p = "mota", r = { 519, 223, 10, 10 }, a = 0.8 },
		{ t = "img", p = "mota", r = { 351, 367, 10, 10 }, a = 0.6 },
		{ t = "img", p = "mota", r = { 335, 426, 24, 24 }, a = 1 },
		{ t = "img", p = "mota", r = { 646, 358, 10, 10 }, a = 1 },
		{ t = "img", p = "mota", r = { 633, 253, 10, 10 }, a = 0.7 },
		{ t = "img", p = "mota", r = { 642, 424, 10, 10 }, a = 0.8 },
		{ t = "img", p = "mota", r = { 648, 455, 10, 10 }, a = 0.7 },
		{ t = "img", p = "mota", r = { 638, 447, 10, 10 }, a = 0.8 },
		{ t = "img", p = "mota", r = { 766, 386, 24, 24 }, a = 1 },
		{ t = "img", p = "mota", r = { 479, 517, 18, 18 }, a = 0.8 },
		{ t = "img", p = "mota", r = { 349, 320, 14, 14 }, a = 0.8 },
		{ t = "txt", s = "NIVEL 1 · MONTAÑAS Y PRIMAVERA", r = { 1116, 245, 355, 30 }, tam = 22, fuente = "texto", col = "#E2B04A", alin = "izq", id = "Nivel_Zona" },
		{ t = "txt", s = "Primera Luz", r = { 1116, 288, 392, 64 }, tam = 76, fuente = "titulo", col = "#F6D58A", alin = "izq", borde = "#2A1608", grosor = 4, id = "Nivel_Nombre" },
		{ t = "txt", s = "Del lago al amanecer, por las mesetas del valle", r = { 1116, 367, 515, 31 }, tam = 24, fuente = "texto", col = "#C4AE90", alin = "izq", id = "Nivel_Desc" },
		{ t = "img", p = "placa_peq", r = { 1112, 420, 214, 104 } },
		{ t = "txt", s = "DIFICULTAD", r = { 1171, 441, 96, 20 }, tam = 16, fuente = "texto", col = "#E2C48A", alin = "centro" },
		{ t = "icono", p = "ic_estrella", r = { 1136, 472, 26, 26 }, col = "#E2B04A" },
		{ t = "icono", p = "ic_estrella_vacia", r = { 1168, 472, 26, 26 }, col = "#8C7864" },
		{ t = "icono", p = "ic_estrella_vacia", r = { 1200, 472, 26, 26 }, col = "#8C7864" },
		{ t = "icono", p = "ic_estrella_vacia", r = { 1232, 472, 26, 26 }, col = "#8C7864" },
		{ t = "icono", p = "ic_estrella_vacia", r = { 1264, 472, 26, 26 }, col = "#8C7864" },
		{ t = "img", p = "placa_peq", r = { 1340, 420, 214, 104 } },
		{ t = "txt", s = "DURACIÓN", r = { 1404, 437, 86, 24 }, tam = 16, fuente = "texto", col = "#E2C48A", alin = "centro" },
		{ t = "txt", s = "1:55", r = { 1414, 471, 67, 31 }, tam = 34, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#1A0F08", grosor = 2, id = "Nivel_Duración" },
		{ t = "img", p = "placa_peq", r = { 1568, 420, 214, 104 } },
		{ t = "txt", s = "RITMO", r = { 1647, 441, 57, 20 }, tam = 16, fuente = "texto", col = "#E2C48A", alin = "centro" },
		{ t = "txt", s = "105 BPM", r = { 1606, 471, 138, 31 }, tam = 34, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#1A0F08", grosor = 2, id = "Nivel_Ritmo" },
		{ t = "arte", p = "arte_corona_diamante", r = { 1112, 548.5, 96, 79 } },
		{ t = "txt", s = "10 / 10", r = { 1216, 549, 130, 45 }, tam = 40, fuente = "titulo", col = "#F4E6CC", alin = "izq", id = "Nivel_Coronas" },
		{ t = "txt", s = "coronas · perfecto: todo recogido", r = { 1216, 599, 307, 27 }, tam = 20, fuente = "texto", col = "#5E9A4B", alin = "izq" },
		{ t = "img", p = "sello_tinta_verde", r = { 1640, 530, 120, 120 }, a = 0.9, rot = -10 },
		{ t = "txt", s = "100 %", r = { 1660, 577, 80, 27 }, tam = 27, fuente = "titulo", col = "#5E9A4B", alin = "centro" },
		{ t = "img", p = "boton_halo", r = { 1120, 620, 640, 300 }, a = 0.3 },
		{ t = "img", p = "boton_primario", r = { 1112, 676, 640, 126 }, id = "Boton_Jugar", anim = "pop" },
		{ t = "arte", p = "arte_emblema_jugar", r = { 1080, 650, 170, 170 } },
		{ t = "txt", s = "JUGAR", r = { 1371, 711, 197, 55 }, tam = 64, fuente = "titulo", col = "#2A1D15", alin = "centro" },
		{ t = "arte", p = "arte_medalla_oro", r = { 1122, 822, 44, 70 } },
		{ t = "txt", s = "Récord: Atheus · 30 ms", r = { 1176, 845, 231, 26 }, tam = 22, fuente = "texto", col = "#F4E6CC", alin = "izq", id = "Nivel_Record" },
		{ t = "img", p = "hud_pildora", r = { 1470, 828, 136, 56 }, id = "Boton_Guias" },
		{ t = "icono", p = "ic_guia", r = { 1486, 842, 28, 28 }, col = "#C4AE90" },
		{ t = "txt", s = "Guías: no", r = { 1518, 846, 82, 22 }, tam = 18, fuente = "texto", col = "#F4E6CC", alin = "izq", id = "Guias_Valor" },
		{ t = "img", p = "hud_pildora", r = { 1616, 828, 136, 56 }, id = "Boton_Linea" },
		{ t = "icono", p = "ic_linea", r = { 1632, 842, 28, 28 }, col = "#C4AE90" },
		{ t = "txt", s = "Línea", r = { 1664, 846, 52, 22 }, tam = 18, fuente = "texto", col = "#F4E6CC", alin = "izq" },
		{ t = "img", p = "cuerda", r = { 120, 782, 900, 20 } },
		{
			t = "grupo",
			r = { 150, 800, 200, 140 },
			rot = -3,
			id = "Postal_PrimeraLuz",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "postal_sel", r = { -8, -8, 216, 156 } },
				{ t = "arte", p = "arte_diorama_primavera", r = { 57, 18, 86, 74 } },
				{ t = "txt", s = "01", r = { 20, 91, 31, 23 }, tam = 22, fuente = "titulo", col = "#A87A22", alin = "izq" },
				{ t = "txt", s = "Primera Luz", r = { 52, 92, 96, 20 }, tam = 16, fuente = "texto", col = "#3A2414", alin = "izq" },
				{ t = "icono", p = "ic_check", r = { 24, 114, 14, 14 }, col = "#2E7D32" },
				{ t = "txt", s = "Completado", r = { 38, 112, 80, 21 }, tam = 13, fuente = "texto", col = "#2E7D32", alin = "izq" },
			},
		},
		{ t = "img", p = "pinza", r = { 240, 770, 20, 44 } },
		{
			t = "grupo",
			r = { 368, 800, 200, 140 },
			rot = 2,
			id = "Postal_RutaAmbar",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "postal", r = { -8, -8, 216, 156 } },
				{ t = "arte", p = "arte_diorama_ambar", r = { 57.5, 18, 85, 74 } },
				{ t = "txt", s = "02", r = { 20, 91, 34, 23 }, tam = 22, fuente = "titulo", col = "#A87A22", alin = "izq" },
				{ t = "txt", s = "Ruta de Ámbar", r = { 52, 89, 117, 24 }, tam = 16, fuente = "texto", col = "#3A2414", alin = "izq" },
				{ t = "icono", p = "ic_check", r = { 24, 114, 14, 14 }, col = "#2E7D32" },
				{ t = "txt", s = "Completado", r = { 38, 112, 80, 21 }, tam = 13, fuente = "texto", col = "#2E7D32", alin = "izq" },
			},
		},
		{ t = "img", p = "pinza", r = { 458, 770, 20, 44 } },
		{
			t = "grupo",
			r = { 586, 800, 200, 140 },
			rot = -2,
			id = "Postal_SendaEscarcha",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "postal", r = { -8, -8, 216, 156 } },
				{ t = "arte", p = "arte_diorama_escarcha", r = { 57, 18, 86, 74 } },
				{ t = "txt", s = "03", r = { 20, 91, 34, 23 }, tam = 22, fuente = "titulo", col = "#A87A22", alin = "izq" },
				{ t = "txt", s = "Senda de Escarcha", r = { 52, 93, 128, 18 }, tam = 14, fuente = "texto", col = "#3A2414", alin = "izq" },
				{ t = "icono", p = "ic_check", r = { 24, 114, 14, 14 }, col = "#2E7D32" },
				{ t = "txt", s = "Completado", r = { 38, 112, 80, 21 }, tam = 13, fuente = "texto", col = "#2E7D32", alin = "izq" },
			},
		},
		{ t = "img", p = "pinza", r = { 676, 770, 20, 44 } },
		{
			t = "grupo",
			r = { 804, 800, 200, 140 },
			rot = 3,
			id = "Postal_LaFragua",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "postal", r = { -8, -8, 216, 156 } },
				{ t = "arte", p = "arte_diorama_fragua", r = { 48.5, 18, 103, 74 } },
				{ t = "txt", s = "04", r = { 20, 91, 35, 23 }, tam = 22, fuente = "titulo", col = "#A87A22", alin = "izq" },
				{ t = "txt", s = "La Fragua", r = { 52, 93, 81, 22 }, tam = 16, fuente = "texto", col = "#3A2414", alin = "izq" },
				{ t = "icono", p = "ic_check", r = { 24, 114, 14, 14 }, col = "#2E7D32" },
				{ t = "txt", s = "Completado", r = { 38, 112, 80, 21 }, tam = 13, fuente = "texto", col = "#2E7D32", alin = "izq" },
			},
		},
		{ t = "img", p = "pinza", r = { 894, 770, 20, 44 } },
		{ t = "arte", p = "arte_cartel", r = { 761.5, 0, 397, 228 } },
		{ t = "txt", s = "NIVELES", r = { 882, 132.6, 156, 38 }, tam = 40, fuente = "titulo", col = "#F6D58A", alin = "centro", borde = "#2A1608", grosor = 5, dorado = true },
		{ t = "img", p = "boton_disco", r = { 1768, 72, 104, 104 }, id = "Boton_Plaza" },
		{ t = "icono", p = "ic_casa", r = { 1798, 100, 44, 44 }, col = "#F4E6CC" },
		{ t = "txt", s = "Plaza", r = { 1790, 188, 59, 22 }, tam = 20, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 2 },
		{ t = "img", p = "tablon", r = { 470, 958, 980, 124 } },
		{ t = "img", p = "boton_disco_sel", r = { 532, 920, 140, 140 }, id = "Tab_Niveles" },
		{ t = "icono", p = "ic_niveles", r = { 582, 966, 40, 40 }, col = "#F6D58A" },
		{ t = "txt", s = "Niveles", r = { 567, 1040, 71, 23 }, tam = 19, fuente = "texto", col = "#F6D58A", alin = "centro", borde = "#120C08", grosor = 2 },
		{ t = "img", p = "boton_disco", r = { 766, 960, 72, 72 }, id = "Tab_Comunidad" },
		{ t = "icono", p = "ic_comunidad", r = { 782, 976, 40, 40 }, col = "#C4AE90" },
		{ t = "txt", s = "Comunidad", r = { 750, 1040, 104, 23 }, tam = 19, fuente = "texto", col = "#C4AE90", alin = "centro", borde = "#120C08", grosor = 2 },
		{ t = "img", p = "boton_disco", r = { 966, 960, 72, 72 }, id = "Tab_Récords" },
		{ t = "icono", p = "ic_records", r = { 982, 976, 40, 40 }, col = "#C4AE90" },
		{ t = "txt", s = "Récords", r = { 964, 1040, 77, 24 }, tam = 19, fuente = "texto", col = "#C4AE90", alin = "centro", borde = "#120C08", grosor = 2 },
		{ t = "img", p = "boton_disco", r = { 1166, 960, 72, 72 }, id = "Tab_Perfil" },
		{ t = "icono", p = "ic_perfil", r = { 1182, 976, 40, 40 }, col = "#C4AE90" },
		{ t = "txt", s = "Perfil", r = { 1174, 1040, 56, 23 }, tam = 19, fuente = "texto", col = "#C4AE90", alin = "centro", borde = "#120C08", grosor = 2 },
		{ t = "img", p = "boton_disco", r = { 1366, 960, 72, 72 }, id = "Tab_Editor" },
		{ t = "icono", p = "ic_editor", r = { 1382, 976, 40, 40 }, col = "#C4AE90" },
		{ t = "txt", s = "Editor", r = { 1371, 1040, 63, 23 }, tam = 19, fuente = "texto", col = "#C4AE90", alin = "centro", borde = "#120C08", grosor = 2 },
	},
	Records = {
		{ t = "img", p = "boton_disco", r = { 80, 200, 76, 76 }, id = "Boton_NivelAnterior" },
		{ t = "icono", p = "ic_chevron_izq", r = { 100, 220, 36, 36 }, col = "#F4E6CC" },
		{
			t = "grupo",
			r = { 170, 160, 240, 160 },
			rot = -3,
			id = "Postal_Records",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "postal_sel", r = { -8, -8, 256, 176 } },
				{ t = "arte", p = "arte_diorama_primavera", r = { 66.5, 16, 107, 92 } },
				{ t = "txt", s = "Primera Luz", r = { 50, 116, 139, 27 }, tam = 26, fuente = "titulo", col = "#3A2414", alin = "centro" },
			},
		},
		{ t = "img", p = "boton_disco", r = { 426, 200, 76, 76 }, id = "Boton_NivelSiguiente" },
		{ t = "icono", p = "ic_chevron_der", r = { 446, 220, 36, 36 }, col = "#F4E6CC" },
		{ t = "img", p = "foco", r = { 580, 60, 760, 950 }, a = 0.9 },
		{ t = "img", p = "rayos_heroe", r = { 485, 212, 950, 950 }, a = 0.9, rot = 8, anim = "girar" },
		{ t = "arte", p = "arte_podio", r = { 532, 560, 856, 330 }, id = "Podio", anim = "caer" },
		{ t = "arte", p = "arte_medalla_oro", r = { 899.5, 240, 121, 190 }, id = "Medalla_1", anim = "golpe" },
		{
			t = "grupo",
			r = { 835, 436, 250, 104 },
			id = "Placa_1",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "placa_peq", r = { 0, 0, 250, 104 } },
				{ t = "txt", s = "Atheus", r = { 88, 28, 73, 22 }, tam = 20, fuente = "texto", col = "#E2C48A", alin = "centro" },
				{ t = "txt", s = "30 ms", r = { 74, 56, 101, 33 }, tam = 36, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#1A0F08", grosor = 2 },
			},
		},
		{ t = "arte", p = "arte_medalla_plata", r = { 639.5, 370, 121, 190 }, id = "Medalla_2", anim = "caer" },
		{
			t = "grupo",
			r = { 575, 570, 250, 104 },
			rot = 2,
			id = "Placa_2",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "placa_peq", r = { 0, 0, 250, 104 } },
				{ t = "txt", s = "masacradordetrolos", r = { 30, 28, 191, 22 }, tam = 20, fuente = "texto", col = "#E2C48A", alin = "centro" },
				{ t = "txt", s = "36 ms", r = { 81, 57, 89, 30 }, tam = 32, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#1A0F08", grosor = 2 },
			},
		},
		{ t = "arte", p = "arte_medalla_bronce", r = { 1159.5, 400, 121, 190 }, id = "Medalla_3", anim = "caer" },
		{
			t = "grupo",
			r = { 1095, 600, 250, 104 },
			rot = -2,
			id = "Placa_3",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "placa_peq", r = { 0, 0, 250, 104 } },
				{ t = "txt", s = "Atheus", r = { 88, 28, 73, 22 }, tam = 20, fuente = "texto", col = "#E2C48A", alin = "centro" },
				{ t = "txt", s = "41 ms", r = { 82, 57, 86, 30 }, tam = 32, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#1A0F08", grosor = 2 },
			},
		},
		{ t = "txt", s = "1", r = { 939, 707, 42, 67 }, tam = 84, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#2A1608", grosor = 4 },
		{ t = "txt", s = "2", r = { 591, 755, 45, 58 }, tam = 70, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#2A1608", grosor = 4 },
		{ t = "txt", s = "3", r = { 1285, 781, 45, 59 }, tam = 70, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#2A1608", grosor = 4 },
		{
			t = "grupo",
			r = { 1545, 285, 190, 190 },
			rot = -10,
			anim = "golpe",
			hijos = {
				{ t = "arte", p = "arte_sello_cera", r = { 0, 2, 190, 186 } },
				{ t = "txt", s = "30 ms", r = { 34, 61, 122, 40 }, tam = 44, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#5A0E14", grosor = 3 },
				{ t = "txt", s = "TU MEJOR", r = { 37, 114, 115, 24 }, tam = 24, fuente = "titulo", col = "#F6D58A", alin = "centro", borde = "#5A0E14", grosor = 2 },
			},
		},
		{ t = "txt", s = "#1 en Primera Luz", r = { 1530, 507, 220, 27 }, tam = 26, fuente = "texto", col = "#F6D58A", alin = "centro" },
		{ t = "txt", s = "precisión media de tus giros", r = { 1511, 545, 257, 27 }, tam = 20, fuente = "texto", col = "#8C7864", alin = "centro" },
		{ t = "arte", p = "arte_cartel", r = { 761.5, 0, 397, 228 } },
		{ t = "txt", s = "RÉCORDS", r = { 875, 123.6, 171, 46 }, tam = 40, fuente = "titulo", col = "#F6D58A", alin = "centro", borde = "#2A1608", grosor = 5, dorado = true },
		{ t = "img", p = "boton_disco", r = { 1768, 72, 104, 104 }, id = "Boton_Plaza" },
		{ t = "icono", p = "ic_casa", r = { 1798, 100, 44, 44 }, col = "#F4E6CC" },
		{ t = "txt", s = "Plaza", r = { 1790, 188, 59, 22 }, tam = 20, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 2 },
		{ t = "img", p = "tablon", r = { 470, 958, 980, 124 } },
		{ t = "img", p = "boton_disco", r = { 566, 960, 72, 72 }, id = "Tab_Niveles" },
		{ t = "icono", p = "ic_niveles", r = { 582, 976, 40, 40 }, col = "#C4AE90" },
		{ t = "txt", s = "Niveles", r = { 567, 1040, 71, 23 }, tam = 19, fuente = "texto", col = "#C4AE90", alin = "centro", borde = "#120C08", grosor = 2 },
		{ t = "img", p = "boton_disco", r = { 766, 960, 72, 72 }, id = "Tab_Comunidad" },
		{ t = "icono", p = "ic_comunidad", r = { 782, 976, 40, 40 }, col = "#C4AE90" },
		{ t = "txt", s = "Comunidad", r = { 750, 1040, 104, 23 }, tam = 19, fuente = "texto", col = "#C4AE90", alin = "centro", borde = "#120C08", grosor = 2 },
		{ t = "img", p = "boton_disco_sel", r = { 932, 920, 140, 140 }, id = "Tab_Récords" },
		{ t = "icono", p = "ic_records", r = { 982, 966, 40, 40 }, col = "#F6D58A" },
		{ t = "txt", s = "Récords", r = { 964, 1040, 77, 24 }, tam = 19, fuente = "texto", col = "#F6D58A", alin = "centro", borde = "#120C08", grosor = 2 },
		{ t = "img", p = "boton_disco", r = { 1166, 960, 72, 72 }, id = "Tab_Perfil" },
		{ t = "icono", p = "ic_perfil", r = { 1182, 976, 40, 40 }, col = "#C4AE90" },
		{ t = "txt", s = "Perfil", r = { 1174, 1040, 56, 23 }, tam = 19, fuente = "texto", col = "#C4AE90", alin = "centro", borde = "#120C08", grosor = 2 },
		{ t = "img", p = "boton_disco", r = { 1366, 960, 72, 72 }, id = "Tab_Editor" },
		{ t = "icono", p = "ic_editor", r = { 1382, 976, 40, 40 }, col = "#C4AE90" },
		{ t = "txt", s = "Editor", r = { 1371, 1040, 63, 23 }, tam = 19, fuente = "texto", col = "#C4AE90", alin = "centro", borde = "#120C08", grosor = 2 },
	},
	RecordsVacio = {
		{ t = "img", p = "boton_disco", r = { 80, 200, 76, 76 }, id = "Boton_NivelAnterior" },
		{ t = "icono", p = "ic_chevron_izq", r = { 100, 220, 36, 36 }, col = "#F4E6CC" },
		{
			t = "grupo",
			r = { 170, 160, 240, 160 },
			rot = -3,
			id = "Postal_Records",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "postal_sel", r = { -8, -8, 256, 176 } },
				{ t = "arte", p = "arte_diorama_fragua", r = { 56, 16, 128, 92 } },
				{ t = "txt", s = "La Fragua", r = { 63, 117, 115, 31 }, tam = 26, fuente = "titulo", col = "#3A2414", alin = "centro" },
			},
		},
		{ t = "img", p = "boton_disco", r = { 426, 200, 76, 76 }, id = "Boton_NivelSiguiente" },
		{ t = "icono", p = "ic_chevron_der", r = { 446, 220, 36, 36 }, col = "#F4E6CC" },
		{ t = "img", p = "foco", r = { 580, 60, 760, 950 }, a = 0.9 },
		{ t = "img", p = "rayos_heroe", r = { 485, 212, 950, 950 }, a = 0.9, rot = 8, anim = "girar" },
		{ t = "arte", p = "arte_podio", r = { 532, 560, 856, 330 }, id = "Podio", anim = "caer" },
		{ t = "arte", p = "arte_trofeo", r = { 840, 305, 240, 275 }, oscuro = 0.8, id = "Trofeo", anim = "pop" },
		{ t = "txt", s = "Sé el primero", r = { 1389, 323, 341, 64 }, tam = 60, fuente = "titulo", col = "#F6D58A", alin = "centro", borde = "#2A1608", grosor = 5, dorado = true },
		{ t = "txt", s = "Nadie ha completado", r = { 1432, 407, 255, 33 }, tam = 26, fuente = "texto", col = "#C4AE90", alin = "centro" },
		{ t = "txt", s = "La Fragua todavía", r = { 1449, 442, 221, 34 }, tam = 26, fuente = "texto", col = "#C4AE90", alin = "centro" },
		{ t = "img", p = "boton_primario", r = { 1380, 520, 360, 110 }, id = "Boton_Jugar", anim = "pop" },
		{ t = "arte", p = "arte_emblema_jugar", r = { 1350, 500, 150, 150 } },
		{ t = "txt", s = "JUGAR", r = { 1506, 550, 168, 48 }, tam = 54, fuente = "titulo", col = "#2A1D15", alin = "centro" },
		{ t = "arte", p = "arte_cartel", r = { 761.5, 0, 397, 228 } },
		{ t = "txt", s = "RÉCORDS", r = { 875, 123.6, 171, 46 }, tam = 40, fuente = "titulo", col = "#F6D58A", alin = "centro", borde = "#2A1608", grosor = 5, dorado = true },
		{ t = "img", p = "boton_disco", r = { 1768, 72, 104, 104 }, id = "Boton_Plaza" },
		{ t = "icono", p = "ic_casa", r = { 1798, 100, 44, 44 }, col = "#F4E6CC" },
		{ t = "txt", s = "Plaza", r = { 1790, 188, 59, 22 }, tam = 20, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 2 },
		{ t = "img", p = "tablon", r = { 470, 958, 980, 124 } },
		{ t = "img", p = "boton_disco", r = { 566, 960, 72, 72 }, id = "Tab_Niveles" },
		{ t = "icono", p = "ic_niveles", r = { 582, 976, 40, 40 }, col = "#C4AE90" },
		{ t = "txt", s = "Niveles", r = { 567, 1040, 71, 23 }, tam = 19, fuente = "texto", col = "#C4AE90", alin = "centro", borde = "#120C08", grosor = 2 },
		{ t = "img", p = "boton_disco", r = { 766, 960, 72, 72 }, id = "Tab_Comunidad" },
		{ t = "icono", p = "ic_comunidad", r = { 782, 976, 40, 40 }, col = "#C4AE90" },
		{ t = "txt", s = "Comunidad", r = { 750, 1040, 104, 23 }, tam = 19, fuente = "texto", col = "#C4AE90", alin = "centro", borde = "#120C08", grosor = 2 },
		{ t = "img", p = "boton_disco_sel", r = { 932, 920, 140, 140 }, id = "Tab_Récords" },
		{ t = "icono", p = "ic_records", r = { 982, 966, 40, 40 }, col = "#F6D58A" },
		{ t = "txt", s = "Récords", r = { 964, 1040, 77, 24 }, tam = 19, fuente = "texto", col = "#F6D58A", alin = "centro", borde = "#120C08", grosor = 2 },
		{ t = "img", p = "boton_disco", r = { 1166, 960, 72, 72 }, id = "Tab_Perfil" },
		{ t = "icono", p = "ic_perfil", r = { 1182, 976, 40, 40 }, col = "#C4AE90" },
		{ t = "txt", s = "Perfil", r = { 1174, 1040, 56, 23 }, tam = 19, fuente = "texto", col = "#C4AE90", alin = "centro", borde = "#120C08", grosor = 2 },
		{ t = "img", p = "boton_disco", r = { 1366, 960, 72, 72 }, id = "Tab_Editor" },
		{ t = "icono", p = "ic_editor", r = { 1382, 976, 40, 40 }, col = "#C4AE90" },
		{ t = "txt", s = "Editor", r = { 1371, 1040, 63, 23 }, tam = 19, fuente = "texto", col = "#C4AE90", alin = "centro", borde = "#120C08", grosor = 2 },
	},
	Comunidad = {
		{ t = "arte", p = "arte_pedestal", r = { 170.5, 660, 419, 206 }, oscuro = 0.6 },
		{ t = "arte", p = "arte_vitrina_tapada", r = { 210, 337, 340, 373 }, oscuro = 0.7, id = "Vitrina_1", anim = "caer" },
		{
			t = "grupo",
			r = { 285, 690, 190, 150 },
			rot = -4,
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_precio", r = { 0, 0, 190, 150 } },
				{ t = "txt", s = "PRONTO", r = { 24, 71, 141, 33 }, tam = 36, fuente = "titulo", col = "#7A5432", alin = "centro" },
				{ t = "txt", s = "Próximamente", r = { 29, 108, 133, 24 }, tam = 19, fuente = "texto", col = "#7A5432", alin = "centro" },
			},
		},
		{ t = "arte", p = "arte_pedestal", r = { 630.5, 660, 419, 206 }, oscuro = 0.6 },
		{ t = "arte", p = "arte_vitrina_tapada", r = { 670, 337, 340, 373 }, oscuro = 0.7, id = "Vitrina_2", anim = "caer" },
		{
			t = "grupo",
			r = { 745, 690, 190, 150 },
			rot = 3,
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_precio", r = { 0, 0, 190, 150 } },
				{ t = "txt", s = "PRONTO", r = { 24, 71, 141, 33 }, tam = 36, fuente = "titulo", col = "#7A5432", alin = "centro" },
				{ t = "txt", s = "Próximamente", r = { 29, 108, 133, 24 }, tam = 19, fuente = "texto", col = "#7A5432", alin = "centro" },
			},
		},
		{ t = "img", p = "foco", r = { 1100, 40, 720, 900 }, a = 0.9 },
		{ t = "img", p = "rayos_heroe", r = { 1010, 184, 900, 900 }, a = 0.9, rot = 8, anim = "girar" },
		{ t = "arte", p = "arte_pedestal", r = { 1210, 641, 500, 245 } },
		{ t = "img", p = "charco_luz", r = { 1280, 650, 360, 90 }, a = 0.9 },
		{
			t = "grupo",
			r = { 1290, 370, 340, 243 },
			rot = -4,
			id = "Plano_TuNivel",
			anim = "pop",
			hijos = {
				{ t = "img", p = "plano", r = { 0, 0, 340, 243 } },
				{ t = "txt", s = "Tu nivel aquí", r = { 59, 91, 221, 45 }, tam = 40, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#14324E", grosor = 3 },
				{ t = "txt", s = "Crea uno en el Editor", r = { 71, 145, 199, 23 }, tam = 20, fuente = "texto", col = "#CFE3F5", alin = "centro" },
			},
		},
		{ t = "img", p = "destello", r = { 1270, 350, 34, 34 }, a = 0.9 },
		{ t = "img", p = "destello", r = { 1640, 420, 26, 26 }, a = 0.9 },
		{ t = "img", p = "destello", r = { 1630, 600, 20, 20 }, a = 0.9 },
		{ t = "img", p = "cinta_oro", r = { 1240, 800, 440, 76 } },
		{ t = "txt", s = "TU ESCAPARATE", r = { 1338, 824, 244, 31 }, tam = 34, fuente = "titulo", col = "#2A1D15", alin = "centro" },
		{ t = "img", p = "boton_primario", r = { 1300, 880, 320, 90 }, id = "Boton_IrEditor", anim = "pop" },
		{ t = "txt", s = "Ir al Editor", r = { 1364, 903, 192, 37 }, tam = 40, fuente = "titulo", col = "#2A1D15", alin = "centro" },
		{ t = "arte", p = "arte_cartel", r = { 761.5, 0, 397, 228 } },
		{ t = "txt", s = "COMUNIDAD", r = { 841, 132.6, 238, 37 }, tam = 40, fuente = "titulo", col = "#F6D58A", alin = "centro", borde = "#2A1608", grosor = 5, dorado = true },
		{ t = "img", p = "boton_disco", r = { 1768, 72, 104, 104 }, id = "Boton_Plaza" },
		{ t = "icono", p = "ic_casa", r = { 1798, 100, 44, 44 }, col = "#F4E6CC" },
		{ t = "txt", s = "Plaza", r = { 1790, 188, 59, 22 }, tam = 20, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 2 },
		{ t = "img", p = "tablon", r = { 470, 958, 980, 124 } },
		{ t = "img", p = "boton_disco", r = { 566, 960, 72, 72 }, id = "Tab_Niveles" },
		{ t = "icono", p = "ic_niveles", r = { 582, 976, 40, 40 }, col = "#C4AE90" },
		{ t = "txt", s = "Niveles", r = { 567, 1040, 71, 23 }, tam = 19, fuente = "texto", col = "#C4AE90", alin = "centro", borde = "#120C08", grosor = 2 },
		{ t = "img", p = "boton_disco_sel", r = { 732, 920, 140, 140 }, id = "Tab_Comunidad" },
		{ t = "icono", p = "ic_comunidad", r = { 782, 966, 40, 40 }, col = "#F6D58A" },
		{ t = "txt", s = "Comunidad", r = { 750, 1040, 104, 23 }, tam = 19, fuente = "texto", col = "#F6D58A", alin = "centro", borde = "#120C08", grosor = 2 },
		{ t = "img", p = "boton_disco", r = { 966, 960, 72, 72 }, id = "Tab_Récords" },
		{ t = "icono", p = "ic_records", r = { 982, 976, 40, 40 }, col = "#C4AE90" },
		{ t = "txt", s = "Récords", r = { 964, 1040, 77, 24 }, tam = 19, fuente = "texto", col = "#C4AE90", alin = "centro", borde = "#120C08", grosor = 2 },
		{ t = "img", p = "boton_disco", r = { 1166, 960, 72, 72 }, id = "Tab_Perfil" },
		{ t = "icono", p = "ic_perfil", r = { 1182, 976, 40, 40 }, col = "#C4AE90" },
		{ t = "txt", s = "Perfil", r = { 1174, 1040, 56, 23 }, tam = 19, fuente = "texto", col = "#C4AE90", alin = "centro", borde = "#120C08", grosor = 2 },
		{ t = "img", p = "boton_disco", r = { 1366, 960, 72, 72 }, id = "Tab_Editor" },
		{ t = "icono", p = "ic_editor", r = { 1382, 976, 40, 40 }, col = "#C4AE90" },
		{ t = "txt", s = "Editor", r = { 1371, 1040, 63, 23 }, tam = 19, fuente = "texto", col = "#C4AE90", alin = "centro", borde = "#120C08", grosor = 2 },
	},
	Editor = {
		{ t = "img", p = "foco", r = { 110, 60, 700, 875 }, a = 0.9 },
		{ t = "img", p = "rayos_heroe", r = { 22.5, 200, 875, 875 }, a = 0.9, rot = 8, anim = "girar" },
		{ t = "arte", p = "arte_banco_trabajo", r = { 100, 400, 720, 420 }, id = "Banco", anim = "caer" },
		{ t = "arte", p = "arte_herramientas", r = { 575, 330, 130, 160 }, rot = -12 },
		{ t = "img", p = "boton_primario", r = { 230, 820, 460, 110 }, id = "Boton_CrearNivel", anim = "pop" },
		{ t = "icono", p = "ic_mas", r = { 282, 850, 50, 50 }, col = "#2A1D15" },
		{ t = "txt", s = "Crear nivel", r = { 374, 852, 231, 43 }, tam = 48, fuente = "titulo", col = "#2A1D15", alin = "centro" },
		{ t = "img", p = "cuerda", r = { 860, 342, 1020, 20 } },
		{ t = "txt", s = "TUS NIVELES GUARDADOS", r = { 1234, 289, 272, 24 }, tam = 22, fuente = "texto", col = "#E2B04A", alin = "centro" },
		{
			t = "grupo",
			r = { 880, 380, 320, 229 },
			rot = -2,
			id = "Plano_n1",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "plano", r = { 0, 0, 320, 229 } },
				{ t = "txt", s = "Nivel nuevo", r = { 26, 134, 178, 32 }, tam = 34, fuente = "titulo", col = "#F4E6CC", alin = "izq", borde = "#14324E", grosor = 3 },
				{ t = "txt", s = "13/11/2026 · 16:48", r = { 26, 178, 150, 23 }, tam = 18, fuente = "texto", col = "#CFE3F5", alin = "izq" },
			},
		},
		{ t = "img", p = "pinza", r = { 1030, 354, 20, 46 } },
		{ t = "img", p = "boton_secundario", r = { 886, 630, 150, 70 }, id = "Accion_Editar_n1" },
		{ t = "txt", s = "Editar", r = { 918, 650, 87, 29 }, tam = 30, fuente = "titulo", col = "#E2B04A", alin = "centro" },
		{ t = "img", p = "boton_secundario", r = { 1044, 630, 90, 70 }, id = "Accion_Jugar_n1" },
		{ t = "icono", p = "ic_jugar", r = { 1073, 649, 32, 32 }, col = "#E2B04A" },
		{ t = "img", p = "boton_disco", r = { 1142, 630, 70, 70 }, id = "Accion_Mas_n1" },
		{ t = "icono", p = "ic_mas_opciones", r = { 1161, 649, 32, 32 }, col = "#F4E6CC" },
		{
			t = "grupo",
			r = { 1210, 380, 320, 229 },
			rot = 1.5,
			id = "Plano_n2",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "plano", r = { 0, 0, 320, 229 } },
				{ t = "txt", s = "si", r = { 26, 134, 33, 32 }, tam = 34, fuente = "titulo", col = "#F4E6CC", alin = "izq", borde = "#14324E", grosor = 3 },
				{ t = "txt", s = "13/11/2026 · 00:47", r = { 26, 178, 154, 23 }, tam = 18, fuente = "texto", col = "#CFE3F5", alin = "izq" },
			},
		},
		{ t = "img", p = "pinza", r = { 1360, 354, 20, 46 } },
		{ t = "img", p = "boton_secundario", r = { 1216, 630, 150, 70 }, id = "Accion_Editar_n2" },
		{ t = "txt", s = "Editar", r = { 1248, 650, 87, 29 }, tam = 30, fuente = "titulo", col = "#E2B04A", alin = "centro" },
		{ t = "img", p = "boton_secundario", r = { 1374, 630, 90, 70 }, id = "Accion_Jugar_n2" },
		{ t = "icono", p = "ic_jugar", r = { 1403, 649, 32, 32 }, col = "#E2B04A" },
		{ t = "img", p = "boton_disco", r = { 1472, 630, 70, 70 }, id = "Accion_Mas_n2" },
		{ t = "icono", p = "ic_mas_opciones", r = { 1491, 649, 32, 32 }, col = "#F4E6CC" },
		{
			t = "grupo",
			r = { 1540, 380, 320, 229 },
			rot = -1,
			id = "Plano_n3",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "plano", r = { 0, 0, 320, 229 } },
				{ t = "txt", s = "Nivel nuevo", r = { 26, 134, 178, 32 }, tam = 34, fuente = "titulo", col = "#F4E6CC", alin = "izq", borde = "#14324E", grosor = 3 },
				{ t = "txt", s = "12/11/2026 · 19:05", r = { 26, 178, 150, 23 }, tam = 18, fuente = "texto", col = "#CFE3F5", alin = "izq" },
			},
		},
		{ t = "img", p = "pinza", r = { 1690, 354, 20, 46 } },
		{ t = "img", p = "boton_secundario", r = { 1546, 630, 150, 70 }, id = "Accion_Editar_n3" },
		{ t = "txt", s = "Editar", r = { 1578, 650, 87, 29 }, tam = 30, fuente = "titulo", col = "#E2B04A", alin = "centro" },
		{ t = "img", p = "boton_secundario", r = { 1704, 630, 90, 70 }, id = "Accion_Jugar_n3" },
		{ t = "icono", p = "ic_jugar", r = { 1733, 649, 32, 32 }, col = "#E2B04A" },
		{ t = "img", p = "boton_disco", r = { 1802, 630, 70, 70 }, id = "Accion_Mas_n3" },
		{ t = "icono", p = "ic_mas_opciones", r = { 1821, 649, 32, 32 }, col = "#F4E6CC" },
		{ t = "arte", p = "arte_cartel", r = { 761.5, 0, 397, 228 } },
		{ t = "txt", s = "EDITOR", r = { 889, 132.6, 141, 37 }, tam = 40, fuente = "titulo", col = "#F6D58A", alin = "centro", borde = "#2A1608", grosor = 5, dorado = true },
		{ t = "img", p = "boton_disco", r = { 1768, 72, 104, 104 }, id = "Boton_Plaza" },
		{ t = "icono", p = "ic_casa", r = { 1798, 100, 44, 44 }, col = "#F4E6CC" },
		{ t = "txt", s = "Plaza", r = { 1790, 188, 59, 22 }, tam = 20, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 2 },
		{ t = "img", p = "tablon", r = { 470, 958, 980, 124 } },
		{ t = "img", p = "boton_disco", r = { 566, 960, 72, 72 }, id = "Tab_Niveles" },
		{ t = "icono", p = "ic_niveles", r = { 582, 976, 40, 40 }, col = "#C4AE90" },
		{ t = "txt", s = "Niveles", r = { 567, 1040, 71, 23 }, tam = 19, fuente = "texto", col = "#C4AE90", alin = "centro", borde = "#120C08", grosor = 2 },
		{ t = "img", p = "boton_disco", r = { 766, 960, 72, 72 }, id = "Tab_Comunidad" },
		{ t = "icono", p = "ic_comunidad", r = { 782, 976, 40, 40 }, col = "#C4AE90" },
		{ t = "txt", s = "Comunidad", r = { 750, 1040, 104, 23 }, tam = 19, fuente = "texto", col = "#C4AE90", alin = "centro", borde = "#120C08", grosor = 2 },
		{ t = "img", p = "boton_disco", r = { 966, 960, 72, 72 }, id = "Tab_Récords" },
		{ t = "icono", p = "ic_records", r = { 982, 976, 40, 40 }, col = "#C4AE90" },
		{ t = "txt", s = "Récords", r = { 964, 1040, 77, 24 }, tam = 19, fuente = "texto", col = "#C4AE90", alin = "centro", borde = "#120C08", grosor = 2 },
		{ t = "img", p = "boton_disco", r = { 1166, 960, 72, 72 }, id = "Tab_Perfil" },
		{ t = "icono", p = "ic_perfil", r = { 1182, 976, 40, 40 }, col = "#C4AE90" },
		{ t = "txt", s = "Perfil", r = { 1174, 1040, 56, 23 }, tam = 19, fuente = "texto", col = "#C4AE90", alin = "centro", borde = "#120C08", grosor = 2 },
		{ t = "img", p = "boton_disco_sel", r = { 1332, 920, 140, 140 }, id = "Tab_Editor" },
		{ t = "icono", p = "ic_editor", r = { 1382, 966, 40, 40 }, col = "#F6D58A" },
		{ t = "txt", s = "Editor", r = { 1371, 1040, 63, 23 }, tam = 19, fuente = "texto", col = "#F6D58A", alin = "centro", borde = "#120C08", grosor = 2 },
	},
	Perfil = {
		{ t = "img", p = "foco", r = { 120, 40, 700, 875 }, a = 0.9 },
		{ t = "img", p = "rayos_heroe", r = { 32.5, 180, 875, 875 }, a = 0.9, rot = 8, anim = "girar" },
		{ t = "arte", p = "arte_pedestal", r = { 191.5, 640, 557, 274 } },
		{ t = "img", p = "charco_luz", r = { 280, 650, 380, 100 }, a = 0.9 },
		{ t = "arte", p = "arte_avatar", r = { 330, 309, 280, 371 }, id = "Avatar", anim = "pop" },
		{ t = "img", p = "cinta_morada", r = { 200, 800, 540, 86 } },
		{ t = "txt", s = "Atheus", r = { 394, 823, 152, 42 }, tam = 48, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#2A0F44", grosor = 3 },
		{ t = "txt", s = "Perfeccionista", r = { 375, 898, 190, 29 }, tam = 30, fuente = "titulo", col = "#F6D58A", alin = "centro", borde = "#2A1608", grosor = 3, id = "Perfil_Titulo" },
		{ t = "arte", p = "arte_estante", r = { 881, 420, 958, 170 } },
		{ t = "arte", p = "arte_trofeo", r = { 912, 300, 156, 180 }, id = "Trofeo_Logros", anim = "caer" },
		{
			t = "grupo",
			r = { 905, 520, 170, 140 },
			rot = -3,
			id = "Dato_Logros",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_precio", r = { 0, 0, 170, 140 } },
				{ t = "txt", s = "16/17", r = { 40, 62.2, 90, 38 }, tam = 33, fuente = "titulo", col = "#3A2414", alin = "centro" },
				{ t = "txt", s = "Logros", r = { 53, 103, 64, 24 }, tam = 18, fuente = "texto", col = "#7A5432", alin = "centro" },
			},
		},
		{ t = "arte", p = "arte_corona_diamante", r = { 1134, 348, 160, 132 }, id = "Trofeo_Coronas", anim = "caer" },
		{
			t = "grupo",
			r = { 1129, 520, 170, 140 },
			rot = 2,
			id = "Dato_Coronas",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_precio", r = { 0, 0, 170, 140 } },
				{ t = "txt", s = "18", r = { 65, 66.2, 40, 31 }, tam = 33, fuente = "titulo", col = "#3A2414", alin = "centro" },
				{ t = "txt", s = "Coronas", r = { 47, 103, 76, 20 }, tam = 18, fuente = "texto", col = "#7A5432", alin = "centro" },
			},
		},
		{ t = "arte", p = "arte_gema", r = { 1358, 341, 160, 139 }, id = "Trofeo_Diamantes", anim = "caer" },
		{
			t = "grupo",
			r = { 1353, 520, 170, 140 },
			rot = -2,
			id = "Dato_Diamantes",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_precio", r = { 0, 0, 170, 140 } },
				{ t = "txt", s = "40", r = { 61, 66.2, 49, 31 }, tam = 33, fuente = "titulo", col = "#3A2414", alin = "centro" },
				{ t = "txt", s = "Diamantes", r = { 38, 101, 95, 22 }, tam = 18, fuente = "texto", col = "#7A5432", alin = "centro" },
			},
		},
		{ t = "arte", p = "arte_medalla_oro", r = { 1604.5, 300, 115, 180 }, id = "Trofeo_Fama", anim = "caer" },
		{
			t = "grupo",
			r = { 1577, 520, 170, 140 },
			rot = 3,
			id = "Dato_Fama",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_precio", r = { 0, 0, 170, 140 } },
				{ t = "txt", s = "306", r = { 52, 66.2, 65, 31 }, tam = 33, fuente = "titulo", col = "#3A2414", alin = "centro" },
				{ t = "txt", s = "Fama", r = { 59, 103, 53, 20 }, tam = 18, fuente = "texto", col = "#7A5432", alin = "centro" },
			},
		},
		{ t = "img", p = "placa_peq", r = { 890, 712, 220, 110 } },
		{ t = "txt", s = "PARTIDAS", r = { 960, 735, 81, 20 }, tam = 16, fuente = "texto", col = "#E2C48A", alin = "centro" },
		{ t = "txt", s = "239", r = { 964, 763, 73, 37 }, tam = 40, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#1A0F08", grosor = 2, id = "Dato_Partidas" },
		{ t = "img", p = "placa_peq", r = { 1126, 712, 220, 110 } },
		{ t = "txt", s = "COMPLETADAS", r = { 1176, 735, 120, 20 }, tam = 16, fuente = "texto", col = "#E2C48A", alin = "centro" },
		{ t = "txt", s = "81", r = { 1212, 763, 47, 37 }, tam = 40, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#1A0F08", grosor = 2, id = "Dato_Completadas" },
		{ t = "img", p = "placa_peq", r = { 1362, 712, 220, 110 } },
		{ t = "txt", s = "CAÍDAS", r = { 1441, 731, 63, 24 }, tam = 16, fuente = "texto", col = "#E2C48A", alin = "centro" },
		{ t = "txt", s = "158", r = { 1438, 763, 68, 37 }, tam = 40, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#1A0F08", grosor = 2, id = "Dato_Caídas" },
		{ t = "img", p = "placa_peq", r = { 1598, 712, 220, 110 } },
		{ t = "txt", s = "NOTAS GANADAS", r = { 1641, 735, 135, 20 }, tam = 16, fuente = "texto", col = "#E2C48A", alin = "centro" },
		{ t = "txt", s = "8 819", r = { 1658, 763, 100, 37 }, tam = 40, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#1A0F08", grosor = 2, id = "Dato_Notas ganadas" },
		{ t = "txt", s = "Niveles completados: 6 de 7   ·   Racha del cofre: 1", r = { 1115, 858, 491, 29 }, tam = 22, fuente = "texto", col = "#C4AE90", alin = "centro", id = "Perfil_Resumen" },
		{ t = "img", p = "hud_pildora", r = { 40, 80, 280, 60 }, id = "Ajuste_Guia" },
		{ t = "icono", p = "ic_guia", r = { 58, 94, 32, 32 }, col = "#C4AE90" },
		{ t = "txt", s = "Guía de giros: sí", r = { 96, 100, 150, 27 }, tam = 20, fuente = "texto", col = "#F4E6CC", alin = "izq" },
		{ t = "img", p = "hud_pildora", r = { 40, 150, 280, 60 }, id = "Ajuste_Musica" },
		{ t = "icono", p = "ic_musica", r = { 58, 164, 32, 32 }, col = "#C4AE90" },
		{ t = "txt", s = "Música 70 %", r = { 96, 170, 118, 25 }, tam = 20, fuente = "texto", col = "#F4E6CC", alin = "izq" },
		{ t = "arte", p = "arte_cartel", r = { 761.5, 0, 397, 228 } },
		{ t = "txt", s = "PERFIL", r = { 896, 132.6, 128, 37 }, tam = 40, fuente = "titulo", col = "#F6D58A", alin = "centro", borde = "#2A1608", grosor = 5, dorado = true },
		{ t = "img", p = "boton_disco", r = { 1768, 72, 104, 104 }, id = "Boton_Plaza" },
		{ t = "icono", p = "ic_casa", r = { 1798, 100, 44, 44 }, col = "#F4E6CC" },
		{ t = "txt", s = "Plaza", r = { 1790, 188, 59, 22 }, tam = 20, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 2 },
		{ t = "img", p = "tablon", r = { 470, 958, 980, 124 } },
		{ t = "img", p = "boton_disco", r = { 566, 960, 72, 72 }, id = "Tab_Niveles" },
		{ t = "icono", p = "ic_niveles", r = { 582, 976, 40, 40 }, col = "#C4AE90" },
		{ t = "txt", s = "Niveles", r = { 567, 1040, 71, 23 }, tam = 19, fuente = "texto", col = "#C4AE90", alin = "centro", borde = "#120C08", grosor = 2 },
		{ t = "img", p = "boton_disco", r = { 766, 960, 72, 72 }, id = "Tab_Comunidad" },
		{ t = "icono", p = "ic_comunidad", r = { 782, 976, 40, 40 }, col = "#C4AE90" },
		{ t = "txt", s = "Comunidad", r = { 750, 1040, 104, 23 }, tam = 19, fuente = "texto", col = "#C4AE90", alin = "centro", borde = "#120C08", grosor = 2 },
		{ t = "img", p = "boton_disco", r = { 966, 960, 72, 72 }, id = "Tab_Récords" },
		{ t = "icono", p = "ic_records", r = { 982, 976, 40, 40 }, col = "#C4AE90" },
		{ t = "txt", s = "Récords", r = { 964, 1040, 77, 24 }, tam = 19, fuente = "texto", col = "#C4AE90", alin = "centro", borde = "#120C08", grosor = 2 },
		{ t = "img", p = "boton_disco_sel", r = { 1132, 920, 140, 140 }, id = "Tab_Perfil" },
		{ t = "icono", p = "ic_perfil", r = { 1182, 966, 40, 40 }, col = "#F6D58A" },
		{ t = "txt", s = "Perfil", r = { 1174, 1040, 56, 23 }, tam = 19, fuente = "texto", col = "#F6D58A", alin = "centro", borde = "#120C08", grosor = 2 },
		{ t = "img", p = "boton_disco", r = { 1366, 960, 72, 72 }, id = "Tab_Editor" },
		{ t = "icono", p = "ic_editor", r = { 1382, 976, 40, 40 }, col = "#C4AE90" },
		{ t = "txt", s = "Editor", r = { 1371, 1040, 63, 23 }, tam = 19, fuente = "texto", col = "#C4AE90", alin = "centro", borde = "#120C08", grosor = 2 },
	},
}
C.Capas = {
	EditorOpciones = {
		{
			t = "grupo",
			r = { 1302, 710, 330, 250 },
			id = "Menu_Opciones",
			anim = "caer",
			hijos = {
				{ t = "img", p = "tablon", r = { 0, 0, 330, 250 } },
				{ t = "icono", p = "ic_estrella", r = { 36, 40, 32, 32 }, col = "#F4E6CC" },
				{ t = "txt", s = "Hacer oficial", r = { 80, 43, 146, 26 }, tam = 24, fuente = "texto", col = "#F4E6CC", alin = "izq", id = "Menu_Oficial" },
				{ t = "icono", p = "ic_copiar", r = { 36, 102, 32, 32 }, col = "#F4E6CC" },
				{ t = "txt", s = "Copiar código", r = { 80, 105, 157, 31 }, tam = 24, fuente = "texto", col = "#F4E6CC", alin = "izq", id = "Menu_Copiar" },
				{ t = "icono", p = "ic_papelera", r = { 36, 164, 32, 32 }, col = "#E2504F" },
				{ t = "txt", s = "Borrar", r = { 80, 169, 80, 24 }, tam = 24, fuente = "texto", col = "#E2504F", alin = "izq", id = "Menu_Borrar" },
			},
		},
	},
	ConfirmarBorrar = {
		{ t = "img", p = "velo", r = { 0, 0, 1920, 1080 } },
		{ t = "img", p = "velo", r = { 0, 0, 1920, 1080 }, id = "Velo_Confirmar" },
		{ t = "img", p = "pergamino", r = { 610, 250, 700, 480 }, id = "Confirmar", anim = "pop" },
		{
			t = "grupo",
			r = { 895, 197, 130, 130 },
			rot = -8,
			anim = "golpe",
			hijos = {
				{ t = "arte", p = "arte_sello_cera", r = { 0, 1.5, 130, 127 } },
				{ t = "txt", s = "!", r = { 56, 49, 18, 33 }, tam = 36, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#5A0E14", grosor = 3 },
			},
		},
		{ t = "txt", s = "¿Borrar «si»?", r = { 783, 366, 353, 59 }, tam = 54, fuente = "titulo", col = "#3A2414", alin = "centro" },
		{ t = "txt", s = "Se borra el nivel y su código.", r = { 796, 434, 328, 34 }, tam = 25, fuente = "texto", col = "#5A3A22", alin = "centro" },
		{ t = "txt", s = "No se puede deshacer.", r = { 832, 469, 256, 33 }, tam = 25, fuente = "texto", col = "#A3242C", alin = "centro" },
		{ t = "img", p = "boton_secundario", r = { 670, 560, 270, 100 }, id = "Accion_Cancelar" },
		{ t = "txt", s = "Cancelar", r = { 727, 589, 157, 37 }, tam = 40, fuente = "titulo", col = "#E2B04A", alin = "centro" },
		{ t = "img", p = "boton_peligro", r = { 980, 560, 270, 100 }, id = "Accion_Borrar" },
		{ t = "icono", p = "ic_papelera", r = { 1012, 590, 38, 38 }, col = "#F4E6CC" },
		{ t = "txt", s = "Borrar", r = { 1075, 589, 121, 37 }, tam = 40, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#5A0E14", grosor = 2 },
	},
}   -- se dibujan encima de C.Pantallas.Editor
C.PASO_TARJETA = 330          -- separación horizontal entre planos del Editor (para mover el menú ⋯)
return C
