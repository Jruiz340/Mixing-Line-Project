--[[
	TiendaPremiumV3Config  (ModuleScript)  ->  ReplicatedStorage/TiendaPremiumV3/TiendaPremiumV3Config      · TIENDA PREMIUM v3
	Escaparate ilustrado: héroes en pedestales, pociones en estante, maniquí, estandartes y tesoro creciente.
	Generado por scripts/make_config3.py: C.Paginas / C.Marco / C.Pestanas son EXACTAMENTE los elementos de los mockups.

	REGLAS DE ORO (no romper):
	  1. Precio en Robux real: MarketplaceService:GetProductInfoAsync (Product) o (GamePass). 'precio' es solo referencia.
	  2. Sin anclas falsas: los "+10 % / +20 % / +35 %" de Notas son reales (cantidad vs. el paquete de 500 a igual precio por Robux).
	  3. Sin temporizadores falsos. El único contador es el tiempo REAL que le queda a un potenciador activo.
	  4. Un solo foco por página: el héroe con luz y el ÚNICO botón dorado lleno. El resto: botón oscuro.
	  5. No dibujamos el logo de Robux: C.ROBUX = utf8.char(0xE002) en el texto del precio.
	  6. Copia para todas las edades: nada de "¡COMPRA YA!" ni presión.
]]
local C = {}
C.VERSION = 3
C.DISENO = { W = 1920, H = 1080 }   -- marco centrado; k = min(ancho/1920, alto/1080). Viga y velo cubren todo el ancho.
C.ROBUX = utf8.char(0xE002)

-- 1) IDs de imagen: sube ui_png/, arte/ e iconos/ y pega "rbxassetid://..." (vacío = hueco gris en Studio)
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
	arte_alas_oro = "rbxassetid://117739422799077", -- arte/arte_alas_oro.png
	arte_aura_dorada = "rbxassetid://100116730943848", -- arte/arte_aura_dorada.png
	arte_avatar = "rbxassetid://75101914241428", -- arte/arte_avatar.png
	arte_bolsa_notas = "rbxassetid://140049828813800", -- arte/arte_bolsa_notas.png
	arte_busto_corona = "rbxassetid://138781828740352", -- arte/arte_busto_corona.png
	arte_candado = "rbxassetid://127274730298757", -- arte/arte_candado.png
	arte_capa_real = "rbxassetid://104396551648499", -- arte/arte_capa_real.png
	arte_cartel = "rbxassetid://123591456598282", -- arte/arte_cartel.png
	arte_cofre_abierto = "rbxassetid://70623769110937", -- arte/arte_cofre_abierto.png
	arte_corona_diamante = "rbxassetid://135480594066647", -- arte/arte_corona_diamante.png
	arte_estandarte_morado = "rbxassetid://126307868051028", -- arte/arte_estandarte_morado.png
	arte_estante = "rbxassetid://86417685383609", -- arte/arte_estante.png
	arte_estela_notas = "rbxassetid://103194181746201", -- arte/arte_estela_notas.png
	arte_gafas_estrella = "rbxassetid://92605973560062", -- arte/arte_gafas_estrella.png
	arte_gema = "rbxassetid://81093217483368", -- arte/arte_gema.png
	arte_halo = "rbxassetid://74529034499334", -- arte/arte_halo.png
	arte_insignia_vip = "rbxassetid://123221456588606", -- arte/arte_insignia_vip.png
	arte_linea_nebulosa = "rbxassetid://73394966828670", -- arte/arte_linea_nebulosa.png
	arte_moneda_nota = "rbxassetid://131761636344588", -- arte/arte_moneda_nota.png
	arte_monton_monedas = "rbxassetid://78256982231849", -- arte/arte_monton_monedas.png
	arte_pack_premium = "rbxassetid://114890262897905", -- arte/arte_pack_premium.png
	arte_peana = "rbxassetid://137153056336964", -- arte/arte_peana.png
	arte_pedestal = "rbxassetid://94860216373128", -- arte/arte_pedestal.png
	arte_placa_titulo = "rbxassetid://94852763561897", -- arte/arte_placa_titulo.png
	arte_pocion_morada = "rbxassetid://118667584706519", -- arte/arte_pocion_morada.png
	arte_pocion_naranja = "rbxassetid://109470802609684", -- arte/arte_pocion_naranja.png
	arte_pocion_turquesa = "rbxassetid://114545164961851", -- arte/arte_pocion_turquesa.png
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
-- 2) Piezas: ScaleType + SliceCenter + pad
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

-- 3) Productos (datos de ejemplo de la Tienda Premium v2). Pon tus IDs: gamepassId (pases) / productId (developer products).
--    estado: "comprar" | "precio" | "tuyo" | "equipado" | "activo" | "bloqueado". El cliente lo reemplaza con el estado real (PUENTE).
C.Datos = {
	ofertas = {
		{
			id = "PackPremium",
			nombre = "PACK PREMIUM",
			desc = "Línea Nebulosa, Alas de oro, Corona de diamante y el título Superestrella",
			precio = 499,
			gamepassId = 0,
			tuyo = false,
			contenido = { "Línea", "Alas", "Corona", "Título" },
		},
		{ id = "VIP", nombre = "VIP", desc = "+50 % de notas para siempre", desc2 = "Título VIP y nombre dorado en la plaza", precio = 299, gamepassId = 0, tuyo = false },
	},
	potenciadores = {
		{ id = "Notas2x15", mult = "x2", nombre = "Notas x2", desc = "Doble de notas", dur = "15 min", precio = 25, estado = "comprar", arte = "pocion_naranja", productId = 0 },
		{ id = "Notas2x60", mult = "x2", nombre = "Notas x2", desc = "Doble de notas", dur = "1 hora", precio = 75, estado = "activo", restante = "42:10", arte = "pocion_turquesa", productId = 0 },
		{ id = "Notas3x30", mult = "x3", nombre = "Notas x3", desc = "Triple de notas", dur = "30 min", precio = 99, estado = "comprar", arte = "pocion_morada", productId = 0 },
	},
	accesorios = {
		{ id = "CoronaDiamante", nombre = "Corona de diamante", arte = "corona_diamante", estado = "equipado" },
		{ id = "AlasOro", nombre = "Alas de oro", arte = "alas_oro", estado = "tuyo" },
		{ id = "LineaNebulosa", nombre = "Línea Nebulosa", arte = "linea_nebulosa", estado = "tuyo" },
		{ id = "AuraDorada", nombre = "Aura dorada", arte = "aura_dorada", estado = "precio", precio = 149, productId = 0 },
		{ id = "Halo", nombre = "Halo de luz", arte = "halo", estado = "precio", precio = 99, productId = 0 },
		{ id = "CapaReal", nombre = "Capa real", arte = "capa_real", estado = "precio", precio = 199, productId = 0 },
		{ id = "GafasEstrella", nombre = "Gafas estrella", arte = "gafas_estrella", estado = "precio", precio = 79, productId = 0 },
		{ id = "EstelaNotas", nombre = "Estela de notas", arte = "estela_notas", estado = "bloqueado", req = "Nivel 20" },
	},
	titulos = {
		{ id = "Superestrella", nombre = "Superestrella", estado = "equipado" },
		{ id = "VIP", nombre = "VIP", estado = "tuyo" },
		{ id = "MaestroRitmo", nombre = "Maestro del Ritmo", estado = "tuyo" },
		{ id = "ReyBosque", nombre = "Rey del Bosque", estado = "precio", precio = 49, productId = 0 },
		{ id = "NotaPerfecta", nombre = "Nota Perfecta", estado = "precio", precio = 49, productId = 0 },
		{ id = "Imparable", nombre = "Imparable", estado = "precio", precio = 79, productId = 0 },
		{ id = "Leyenda", nombre = "Leyenda", estado = "precio", precio = 149, productId = 0 },
		{ id = "Explorador", nombre = "Explorador", estado = "bloqueado", req = "10 niveles" },
	},
	notas = {
		{ id = "Notas500", cantidad = "500", bonus = nil, arte = "monton_monedas", precio = 49, cinta = nil, productId = 0 },
		{ id = "Notas1200", cantidad = "1 200", bonus = "+10 %", arte = "bolsa_notas", precio = 99, cinta = "MÁS POPULAR", productId = 0 },
		{ id = "Notas3000", cantidad = "3 000", bonus = "+20 %", arte = "cofre_abierto", precio = 199, cinta = nil, productId = 0 },
		{ id = "Notas7500", cantidad = "7 500", bonus = "+35 %", arte = "gema", precio = 399, cinta = "MEJOR VALOR", productId = 0 },
	},
	saldo = 13267,
	multiplicador = "x1.5",
}
C.PESTANAS = { "Destacado", "Potenciadores", "Accesorios", "Títulos", "Notas" }
C.FondoPared = { Destacado = 0.6, Potenciadores = 0.6, Accesorios = 0.8, ["Títulos"] = 0.8, Notas = 0.6 }   -- opacidad de la pared de tablones detrás de cada página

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
C.Marco = {
	{ t = "arte", p = "arte_cartel", r = { 741.5, 0, 437, 251 } },
	{ t = "txt", s = "TIENDA PREMIUM", r = { 779, 146.9, 362, 40 }, tam = 44, fuente = "titulo", col = "#F6D58A", alin = "centro", borde = "#2A1608", grosor = 5, dorado = true },
	{ t = "img", p = "boton_disco", r = { 1772, 72, 104, 104 }, id = "Cerrar" },
	{ t = "icono", p = "ic_cerrar", r = { 1802.2, 102.2, 43.7, 43.7 }, col = "#F4E6CC" },
	{ t = "img", p = "hud_pildora", r = { 1440, 88, 300, 72 } },
	{ t = "icono", p = "ic_nota", r = { 1462, 108, 32, 32 }, col = "#E2B04A" },
	{ t = "txt", s = "13 267", r = { 1502, 109, 106, 33 }, tam = 36, fuente = "titulo", col = "#F4E6CC", alin = "izq", id = "Saldo" },
	{ t = "img", p = "chip_oro_lleno", r = { 1680, 100, 48, 48 }, id = "MasNotas" },
	{ t = "icono", p = "ic_mas", r = { 1690, 110, 28, 28 }, col = "#2A1D15" },
}
C.Pestanas = {
	Destacado = {
		{ t = "img", p = "viga", r = { 0, 0, 1920, 56 } },
		{ t = "linea", r = { 146, 56, 0, 768 }, grosor = 4, col = "#C9A46A" },
		{ t = "img", p = "boton_disco_sel", r = { 50, 136, 192, 192 }, id = "Pestana_Destacado", anim = "pop" },
		{ t = "arte", p = "arte_insignia_vip", r = { 114, 192, 64, 80 } },
		{ t = "txt", s = "Destacado", r = { 92, 292, 109, 24 }, tam = 21, fuente = "texto", col = "#F6D58A", alin = "centro" },
		{ t = "img", p = "boton_disco", r = { 90, 328, 112, 112 }, id = "Pestana_Potenciadores" },
		{ t = "arte", p = "arte_pocion_naranja", r = { 114.5, 344, 63, 80 }, oscuro = 0.7 },
		{ t = "txt", s = "Potenciadores", r = { 74, 444, 145, 24 }, tam = 21, fuente = "texto", col = "#C4AE90", alin = "centro" },
		{ t = "img", p = "boton_disco", r = { 90, 480, 112, 112 }, id = "Pestana_Accesorios" },
		{ t = "arte", p = "arte_corona_diamante", r = { 106, 503, 80, 66 }, oscuro = 0.7 },
		{ t = "txt", s = "Accesorios", r = { 90, 596, 112, 25 }, tam = 21, fuente = "texto", col = "#C4AE90", alin = "centro" },
		{ t = "img", p = "boton_disco", r = { 90, 632, 112, 112 }, id = "Pestana_Títulos" },
		{ t = "arte", p = "arte_estandarte_morado", r = { 121, 648, 50, 80 }, oscuro = 0.7 },
		{ t = "txt", s = "Títulos", r = { 108, 747, 76, 25 }, tam = 21, fuente = "texto", col = "#C4AE90", alin = "centro" },
		{ t = "img", p = "boton_disco", r = { 90, 784, 112, 112 }, id = "Pestana_Notas" },
		{ t = "arte", p = "arte_bolsa_notas", r = { 106, 800.5, 80, 79 }, oscuro = 0.7 },
		{ t = "txt", s = "Notas", r = { 114, 901, 64, 23 }, tam = 21, fuente = "texto", col = "#C4AE90", alin = "centro" },
	},
	Potenciadores = {
		{ t = "img", p = "viga", r = { 0, 0, 1920, 56 } },
		{ t = "linea", r = { 146, 56, 0, 768 }, grosor = 4, col = "#C9A46A" },
		{ t = "img", p = "boton_disco", r = { 90, 176, 112, 112 }, id = "Pestana_Destacado" },
		{ t = "arte", p = "arte_insignia_vip", r = { 114, 192, 64, 80 }, oscuro = 0.7 },
		{ t = "txt", s = "Destacado", r = { 92, 292, 109, 24 }, tam = 21, fuente = "texto", col = "#C4AE90", alin = "centro" },
		{ t = "img", p = "boton_disco_sel", r = { 50, 288, 192, 192 }, id = "Pestana_Potenciadores", anim = "pop" },
		{ t = "arte", p = "arte_pocion_naranja", r = { 114.5, 344, 63, 80 } },
		{ t = "txt", s = "Potenciadores", r = { 74, 444, 145, 24 }, tam = 21, fuente = "texto", col = "#F6D58A", alin = "centro" },
		{ t = "img", p = "boton_disco", r = { 90, 480, 112, 112 }, id = "Pestana_Accesorios" },
		{ t = "arte", p = "arte_corona_diamante", r = { 106, 503, 80, 66 }, oscuro = 0.7 },
		{ t = "txt", s = "Accesorios", r = { 90, 596, 112, 25 }, tam = 21, fuente = "texto", col = "#C4AE90", alin = "centro" },
		{ t = "img", p = "boton_disco", r = { 90, 632, 112, 112 }, id = "Pestana_Títulos" },
		{ t = "arte", p = "arte_estandarte_morado", r = { 121, 648, 50, 80 }, oscuro = 0.7 },
		{ t = "txt", s = "Títulos", r = { 108, 747, 76, 25 }, tam = 21, fuente = "texto", col = "#C4AE90", alin = "centro" },
		{ t = "img", p = "boton_disco", r = { 90, 784, 112, 112 }, id = "Pestana_Notas" },
		{ t = "arte", p = "arte_bolsa_notas", r = { 106, 800.5, 80, 79 }, oscuro = 0.7 },
		{ t = "txt", s = "Notas", r = { 114, 901, 64, 23 }, tam = 21, fuente = "texto", col = "#C4AE90", alin = "centro" },
	},
	Accesorios = {
		{ t = "img", p = "viga", r = { 0, 0, 1920, 56 } },
		{ t = "linea", r = { 146, 56, 0, 768 }, grosor = 4, col = "#C9A46A" },
		{ t = "img", p = "boton_disco", r = { 90, 176, 112, 112 }, id = "Pestana_Destacado" },
		{ t = "arte", p = "arte_insignia_vip", r = { 114, 192, 64, 80 }, oscuro = 0.7 },
		{ t = "txt", s = "Destacado", r = { 92, 292, 109, 24 }, tam = 21, fuente = "texto", col = "#C4AE90", alin = "centro" },
		{ t = "img", p = "boton_disco", r = { 90, 328, 112, 112 }, id = "Pestana_Potenciadores" },
		{ t = "arte", p = "arte_pocion_naranja", r = { 114.5, 344, 63, 80 }, oscuro = 0.7 },
		{ t = "txt", s = "Potenciadores", r = { 74, 444, 145, 24 }, tam = 21, fuente = "texto", col = "#C4AE90", alin = "centro" },
		{ t = "img", p = "boton_disco_sel", r = { 50, 440, 192, 192 }, id = "Pestana_Accesorios", anim = "pop" },
		{ t = "arte", p = "arte_corona_diamante", r = { 106, 503, 80, 66 } },
		{ t = "txt", s = "Accesorios", r = { 90, 596, 112, 25 }, tam = 21, fuente = "texto", col = "#F6D58A", alin = "centro" },
		{ t = "img", p = "boton_disco", r = { 90, 632, 112, 112 }, id = "Pestana_Títulos" },
		{ t = "arte", p = "arte_estandarte_morado", r = { 121, 648, 50, 80 }, oscuro = 0.7 },
		{ t = "txt", s = "Títulos", r = { 108, 747, 76, 25 }, tam = 21, fuente = "texto", col = "#C4AE90", alin = "centro" },
		{ t = "img", p = "boton_disco", r = { 90, 784, 112, 112 }, id = "Pestana_Notas" },
		{ t = "arte", p = "arte_bolsa_notas", r = { 106, 800.5, 80, 79 }, oscuro = 0.7 },
		{ t = "txt", s = "Notas", r = { 114, 901, 64, 23 }, tam = 21, fuente = "texto", col = "#C4AE90", alin = "centro" },
	},
	["Títulos"] = {
		{ t = "img", p = "viga", r = { 0, 0, 1920, 56 } },
		{ t = "linea", r = { 146, 56, 0, 768 }, grosor = 4, col = "#C9A46A" },
		{ t = "img", p = "boton_disco", r = { 90, 176, 112, 112 }, id = "Pestana_Destacado" },
		{ t = "arte", p = "arte_insignia_vip", r = { 114, 192, 64, 80 }, oscuro = 0.7 },
		{ t = "txt", s = "Destacado", r = { 92, 292, 109, 24 }, tam = 21, fuente = "texto", col = "#C4AE90", alin = "centro" },
		{ t = "img", p = "boton_disco", r = { 90, 328, 112, 112 }, id = "Pestana_Potenciadores" },
		{ t = "arte", p = "arte_pocion_naranja", r = { 114.5, 344, 63, 80 }, oscuro = 0.7 },
		{ t = "txt", s = "Potenciadores", r = { 74, 444, 145, 24 }, tam = 21, fuente = "texto", col = "#C4AE90", alin = "centro" },
		{ t = "img", p = "boton_disco", r = { 90, 480, 112, 112 }, id = "Pestana_Accesorios" },
		{ t = "arte", p = "arte_corona_diamante", r = { 106, 503, 80, 66 }, oscuro = 0.7 },
		{ t = "txt", s = "Accesorios", r = { 90, 596, 112, 25 }, tam = 21, fuente = "texto", col = "#C4AE90", alin = "centro" },
		{ t = "img", p = "boton_disco_sel", r = { 50, 592, 192, 192 }, id = "Pestana_Títulos", anim = "pop" },
		{ t = "arte", p = "arte_estandarte_morado", r = { 121, 648, 50, 80 } },
		{ t = "txt", s = "Títulos", r = { 108, 747, 76, 25 }, tam = 21, fuente = "texto", col = "#F6D58A", alin = "centro" },
		{ t = "img", p = "boton_disco", r = { 90, 784, 112, 112 }, id = "Pestana_Notas" },
		{ t = "arte", p = "arte_bolsa_notas", r = { 106, 800.5, 80, 79 }, oscuro = 0.7 },
		{ t = "txt", s = "Notas", r = { 114, 901, 64, 23 }, tam = 21, fuente = "texto", col = "#C4AE90", alin = "centro" },
	},
	Notas = {
		{ t = "img", p = "viga", r = { 0, 0, 1920, 56 } },
		{ t = "linea", r = { 146, 56, 0, 768 }, grosor = 4, col = "#C9A46A" },
		{ t = "img", p = "boton_disco", r = { 90, 176, 112, 112 }, id = "Pestana_Destacado" },
		{ t = "arte", p = "arte_insignia_vip", r = { 114, 192, 64, 80 }, oscuro = 0.7 },
		{ t = "txt", s = "Destacado", r = { 92, 292, 109, 24 }, tam = 21, fuente = "texto", col = "#C4AE90", alin = "centro" },
		{ t = "img", p = "boton_disco", r = { 90, 328, 112, 112 }, id = "Pestana_Potenciadores" },
		{ t = "arte", p = "arte_pocion_naranja", r = { 114.5, 344, 63, 80 }, oscuro = 0.7 },
		{ t = "txt", s = "Potenciadores", r = { 74, 444, 145, 24 }, tam = 21, fuente = "texto", col = "#C4AE90", alin = "centro" },
		{ t = "img", p = "boton_disco", r = { 90, 480, 112, 112 }, id = "Pestana_Accesorios" },
		{ t = "arte", p = "arte_corona_diamante", r = { 106, 503, 80, 66 }, oscuro = 0.7 },
		{ t = "txt", s = "Accesorios", r = { 90, 596, 112, 25 }, tam = 21, fuente = "texto", col = "#C4AE90", alin = "centro" },
		{ t = "img", p = "boton_disco", r = { 90, 632, 112, 112 }, id = "Pestana_Títulos" },
		{ t = "arte", p = "arte_estandarte_morado", r = { 121, 648, 50, 80 }, oscuro = 0.7 },
		{ t = "txt", s = "Títulos", r = { 108, 747, 76, 25 }, tam = 21, fuente = "texto", col = "#C4AE90", alin = "centro" },
		{ t = "img", p = "boton_disco_sel", r = { 50, 744, 192, 192 }, id = "Pestana_Notas", anim = "pop" },
		{ t = "arte", p = "arte_bolsa_notas", r = { 106, 800.5, 80, 79 } },
		{ t = "txt", s = "Notas", r = { 114, 901, 64, 23 }, tam = 21, fuente = "texto", col = "#F6D58A", alin = "centro" },
	},
}
C.Paginas = {
	Destacado = {
		{ t = "img", p = "foco", r = { 450, 60, 700, 875 }, a = 0.9 },
		{ t = "img", p = "rayos_heroe", r = { 362.5, 200, 875, 875 }, a = 0.9, rot = 8, anim = "girar" },
		{ t = "img", p = "mota", r = { 711, 560, 14, 14 }, a = 0.7 },
		{ t = "img", p = "mota", r = { 593, 400, 10, 10 }, a = 1 },
		{ t = "img", p = "mota", r = { 670, 468, 10, 10 }, a = 0.6 },
		{ t = "img", p = "mota", r = { 973, 330, 14, 14 }, a = 1 },
		{ t = "img", p = "mota", r = { 974, 603, 10, 10 }, a = 0.9 },
		{ t = "img", p = "mota", r = { 642, 344, 14, 14 }, a = 0.9 },
		{ t = "img", p = "mota", r = { 603, 502, 18, 18 }, a = 0.8 },
		{ t = "img", p = "mota", r = { 648, 436, 14, 14 }, a = 0.5 },
		{ t = "img", p = "mota", r = { 563, 345, 18, 18 }, a = 0.8 },
		{ t = "img", p = "mota", r = { 984, 454, 18, 18 }, a = 0.7 },
		{ t = "img", p = "mota", r = { 775, 280, 18, 18 }, a = 0.7 },
		{ t = "img", p = "mota", r = { 600, 431, 10, 10 } },
		{ t = "img", p = "mota", r = { 910, 272, 24, 24 }, a = 0.8 },
		{ t = "img", p = "mota", r = { 766, 301, 10, 10 }, a = 0.8 },
		{ t = "arte", p = "arte_pedestal", r = { 491, 630, 618, 304 } },
		{ t = "img", p = "charco_luz", r = { 580, 640, 440, 110 }, a = 0.9 },
		{ t = "arte", p = "arte_pack_premium", r = { 618, 290, 364, 400 }, id = "Heroe_PackPremium", anim = "pop" },
		{ t = "img", p = "destello", r = { 530, 360, 40, 40 }, a = 0.9 },
		{ t = "img", p = "destello", r = { 1040, 330, 30, 30 }, a = 0.9 },
		{ t = "img", p = "destello", r = { 1060, 560, 24, 24 }, a = 0.9 },
		{ t = "img", p = "destello", r = { 560, 580, 22, 22 }, a = 0.9 },
		{
			t = "grupo",
			r = { 975, 325, 170, 170 },
			rot = 12,
			anim = "golpe",
			hijos = {
				{ t = "arte", p = "arte_sello_cera", r = { 0, 1.5, 170, 167 } },
				{ t = "txt", s = "4 EN 1", r = { 32, 55.5, 106, 35 }, tam = 39, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#5A0E14", grosor = 3 },
				{ t = "txt", s = "PACK", r = { 56, 100.8, 57, 23 }, tam = 21, fuente = "titulo", col = "#F6D58A", alin = "centro", borde = "#5A0E14", grosor = 2 },
			},
		},
		{ t = "img", p = "cinta_morada", r = { 490, 762, 620, 82 } },
		{ t = "txt", s = "PACK PREMIUM", r = { 634, 783, 333, 41 }, tam = 46, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#2A0F44", grosor = 3 },
		{ t = "img", p = "chip_neutro", r = { 496, 852, 146, 46 } },
		{ t = "arte", p = "arte_linea_nebulosa", r = { 498, 859.5, 54, 27 } },
		{ t = "txt", s = "Línea", r = { 552, 863, 50, 22 }, tam = 17, fuente = "texto", col = "#F4E6CC", alin = "izq" },
		{ t = "img", p = "chip_neutro", r = { 648, 852, 146, 46 } },
		{ t = "arte", p = "arte_alas_oro", r = { 650, 852.5, 54, 41 } },
		{ t = "txt", s = "Alas", r = { 704, 864, 42, 22 }, tam = 17, fuente = "texto", col = "#F4E6CC", alin = "izq" },
		{ t = "img", p = "chip_neutro", r = { 800, 852, 146, 46 } },
		{ t = "arte", p = "arte_corona_diamante", r = { 802, 851, 54, 44 } },
		{ t = "txt", s = "Corona", r = { 856, 865, 64, 20 }, tam = 17, fuente = "texto", col = "#F4E6CC", alin = "izq" },
		{ t = "img", p = "chip_neutro", r = { 952, 852, 146, 46 } },
		{ t = "arte", p = "arte_estandarte_morado", r = { 964.5, 846, 33, 54 } },
		{ t = "txt", s = "Título", r = { 1008, 863, 54, 22 }, tam = 17, fuente = "texto", col = "#F4E6CC", alin = "izq" },
		-- (18/11/2026) la mejora para siempre del Pack (Premium.PACK_BONUS / PACK_LUCK)
		{ t = "txt", s = "Para siempre: +15 % de notas y suerte de pesca x1,5", r = { 540, 712, 520, 30 }, tam = 22, fuente = "texto", col = "#E2B04A", alin = "centro", borde = "#1A120D", grosor = 2 },
		{ t = "img", p = "boton_primario", r = { 650, 914, 300, 100 }, id = "Comprar_PackPremium", anim = "pop" },
		{ t = "precio", r = { 728, 934, 144, 54 }, n = 499, tam = 45, col = "#2A1D15" },
		{ t = "img", p = "boton_halo", r = { 1300, 200, 420, 420 }, a = 0.6 },
		{ t = "arte", p = "arte_pedestal", r = { 1311, 600, 398, 196 } },
		{ t = "arte", p = "arte_insignia_vip", r = { 1370, 273, 280, 347 }, id = "Heroe_VIP", anim = "pop" },
		{
			t = "grupo",
			r = { 1585, 230, 140, 140 },
			rot = -10,
			anim = "golpe",
			hijos = {
				{ t = "arte", p = "arte_sello_cera", r = { 0, 1.5, 140, 137 } },
				{ t = "txt", s = "+50 %", r = { 22, 44.7, 96, 30 }, tam = 32, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#5A0E14", grosor = 3 },
				{ t = "txt", s = "NOTAS", r = { 40, 82.1, 59, 20 }, tam = 17, fuente = "titulo", col = "#F6D58A", alin = "centro", borde = "#5A0E14", grosor = 2 },
			},
		},
		{ t = "img", p = "cinta_oro", r = { 1300, 770, 420, 70 } },
		{ t = "txt", s = "PASE VIP", r = { 1433, 790, 153, 33 }, tam = 36, fuente = "titulo", col = "#2A1D15", alin = "centro" },
		{ t = "txt", s = "+50 % de notas para siempre", r = { 1352, 850, 315, 30 }, tam = 24, fuente = "texto", col = "#F6D58A", alin = "centro" },
		{ t = "txt", s = "Título VIP y nombre dorado en la plaza", r = { 1340, 884, 339, 26 }, tam = 19, fuente = "texto", col = "#C4AE90", alin = "centro" },
		{ t = "img", p = "boton_secundario", r = { 1390, 926, 240, 84 }, id = "Comprar_VIP" },
		{ t = "precio", r = { 1452.4, 943.4, 115.2, 43.2 }, n = 299, tam = 36, col = "#E2B04A" },
	},
	Potenciadores = {
		{ t = "linea", r = { 330, 56, 0, 140 }, grosor = 3, col = "#C9A46A" },
		{ t = "linea", r = { 600, 56, 0, 140 }, grosor = 3, col = "#C9A46A" },
		{ t = "img", p = "tablon", r = { 280, 190, 370, 120 } },
		{ t = "txt", s = "Tus notas ahora", r = { 382, 214, 166, 24 }, tam = 22, fuente = "texto", col = "#C4AE90", alin = "centro" },
		{ t = "txt", s = "x1.5", r = { 416, 249, 97, 46 }, tam = 52, fuente = "titulo", col = "#F6D58A", alin = "centro", borde = "#2A1608", grosor = 3, id = "Multiplicador" },
		{ t = "img", p = "foco", r = { 1240, 60, 640, 800 }, a = 0.9 },
		{ t = "img", p = "rayos_heroe", r = { 1160, 188, 800, 800 }, a = 0.9, rot = 8, anim = "girar" },
		{ t = "arte", p = "arte_estante", r = { 300, 611, 1520, 269 } },
		{ t = "arte", p = "arte_pocion_naranja", r = { 447, 400, 226, 290 }, id = "Arte_Notas2x15", anim = "caer" },
		{
			t = "grupo",
			r = { 603, 397, 110, 110 },
			rot = 10,
			anim = "golpe",
			hijos = {
				{ t = "arte", p = "arte_sello_cera", r = { 0, 1, 110, 108 } },
				{ t = "txt", s = "x2", r = { 34, 40, 42, 30 }, tam = 31, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#5A0E14", grosor = 3 },
			},
		},
		{ t = "img", p = "boton_halo", r = { 850, 280, 420, 420 }, a = 0.8 },
		{ t = "arte", p = "arte_pocion_turquesa", r = { 921.5, 364, 277, 326 }, id = "Arte_Notas2x60", anim = "caer" },
		{
			t = "grupo",
			r = { 1117, 364, 110, 110 },
			rot = 10,
			anim = "golpe",
			hijos = {
				{ t = "arte", p = "arte_sello_cera", r = { 0, 1, 110, 108 } },
				{ t = "txt", s = "x2", r = { 34, 40, 42, 30 }, tam = 31, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#5A0E14", grosor = 3 },
			},
		},
		{ t = "arte", p = "arte_pocion_morada", r = { 1453, 270, 214, 420 }, id = "Arte_Notas3x30", anim = "caer" },
		{
			t = "grupo",
			r = { 1637, 280, 130, 130 },
			rot = 10,
			anim = "golpe",
			hijos = {
				{ t = "arte", p = "arte_sello_cera", r = { 0, 1.5, 130, 127 } },
				{ t = "txt", s = "x3", r = { 41, 49, 47, 33 }, tam = 36, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#5A0E14", grosor = 3 },
			},
		},
		{
			t = "grupo",
			r = { 470, 770, 180, 150 },
			rot = -4,
			id = "Etiqueta_Notas2x15",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_precio", r = { 0, 0, 180, 150 } },
				{ t = "txt", s = "15 min", r = { 37, 71, 106, 33 }, tam = 36, fuente = "titulo", col = "#3A2414", alin = "centro" },
				{ t = "txt", s = "Doble de notas", r = { 22, 109, 136, 22 }, tam = 19, fuente = "texto", col = "#7A5432", alin = "centro" },
			},
		},
		{ t = "img", p = "boton_secundario", r = { 420, 940, 280, 96 }, id = "Comprar_Notas2x15" },
		{ t = "precio", r = { 496, 961, 128, 48 }, n = 25, tam = 40, col = "#E2B04A" },
		{
			t = "grupo",
			r = { 970, 770, 180, 150 },
			rot = 3,
			id = "Etiqueta_Notas2x60",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_precio", r = { 0, 0, 180, 150 } },
				{ t = "txt", s = "1 hora", r = { 41, 71, 99, 33 }, tam = 36, fuente = "titulo", col = "#3A2414", alin = "centro" },
				{ t = "txt", s = "Doble de notas", r = { 22, 109, 136, 22 }, tam = 19, fuente = "texto", col = "#7A5432", alin = "centro" },
			},
		},
		{ t = "img", p = "cinta_verde", r = { 910, 950, 300, 64 }, id = "Comprar_Notas2x60" },
		{ t = "txt", s = "ACTIVO · 42:10", r = { 956, 969, 207, 29 }, tam = 30, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#14361A", grosor = 3 },
		{
			t = "grupo",
			r = { 1470, 770, 180, 150 },
			rot = -2,
			id = "Etiqueta_Notas3x30",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_precio", r = { 0, 0, 180, 150 } },
				{ t = "txt", s = "30 min", r = { 33, 71, 115, 33 }, tam = 36, fuente = "titulo", col = "#3A2414", alin = "centro" },
				{ t = "txt", s = "Triple de notas", r = { 22, 108, 136, 27 }, tam = 19, fuente = "texto", col = "#7A5432", alin = "centro" },
			},
		},
		{ t = "img", p = "boton_primario", r = { 1420, 940, 280, 96 }, id = "Comprar_Notas3x30" },
		{ t = "precio", r = { 1489.6, 958.6, 140.8, 52.8 }, n = 99, tam = 44, col = "#2A1D15" },
	},
	Accesorios = {
		{ t = "img", p = "foco", r = { 330, 40, 620, 775 }, a = 0.9 },
		{ t = "img", p = "rayos_heroe", r = { 252.5, 164, 775, 775 }, a = 0.9, rot = 8, anim = "girar" },
		{ t = "img", p = "mota", r = { 553, 535, 14, 14 }, a = 0.7 },
		{ t = "img", p = "mota", r = { 449, 368, 10, 10 }, a = 1 },
		{ t = "img", p = "mota", r = { 517, 439, 10, 10 }, a = 0.6 },
		{ t = "img", p = "mota", r = { 783, 296, 14, 14 }, a = 1 },
		{ t = "img", p = "mota", r = { 784, 579, 10, 10 }, a = 0.9 },
		{ t = "img", p = "mota", r = { 492, 310, 14, 14 }, a = 0.9 },
		{ t = "img", p = "mota", r = { 458, 475, 18, 18 }, a = 0.8 },
		{ t = "img", p = "mota", r = { 498, 406, 14, 14 }, a = 0.5 },
		{ t = "img", p = "mota", r = { 423, 311, 18, 18 }, a = 0.8 },
		{ t = "img", p = "mota", r = { 793, 424, 18, 18 }, a = 0.7 },
		{ t = "img", p = "mota", r = { 609, 243, 18, 18 }, a = 0.7 },
		{ t = "img", p = "mota", r = { 455, 400, 10, 10 } },
		{ t = "img", p = "mota", r = { 728, 235, 24, 24 }, a = 0.8 },
		{ t = "img", p = "mota", r = { 601, 265, 10, 10 }, a = 0.8 },
		{ t = "img", p = "tarima", r = { 380, 700, 520, 134 } },
		{ t = "arte", p = "arte_busto_corona", r = { 501, 250, 278, 510 }, id = "Arte_Equipado", anim = "pop" },
		{ t = "arte", p = "arte_placa_titulo", r = { 400, 827, 480, 153 } },
		{ t = "txt", s = "Corona de diamante", r = { 491, 882, 298, 32 }, tam = 34, fuente = "titulo", col = "#3A2414", alin = "centro", id = "Nombre_Equipado" },
		{ t = "img", p = "cinta_verde", r = { 530, 966, 220, 56 } },
		{ t = "txt", s = "EQUIPADA", r = { 575, 982, 130, 31 }, tam = 26, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#14361A", grosor = 3 },
		{ t = "arte", p = "arte_estante", r = { 950, 461, 900, 159 } },
		{ t = "arte", p = "arte_alas_oro", r = { 970, 398, 180, 136 }, id = "Arte_AlasOro", anim = "caer" },
		{
			t = "grupo",
			r = { 980, 566, 160, 140 },
			rot = -3,
			id = "Comprar_AlasOro",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_precio", r = { 0, 0, 160, 140 } },
				{ t = "txt", s = "TUYO", r = { 36, 66.2, 89, 31 }, tam = 33, fuente = "titulo", col = "#5E9A4B", alin = "centro" },
				{ t = "txt", s = "Alas de oro", r = { 30, 102, 101, 22 }, tam = 18, fuente = "texto", col = "#7A5432", alin = "centro" },
			},
		},
		{ t = "arte", p = "arte_linea_nebulosa", r = { 1170, 444, 180, 90 }, id = "Arte_LineaNebulosa", anim = "caer" },
		{
			t = "grupo",
			r = { 1180, 566, 160, 140 },
			rot = 2,
			id = "Comprar_LineaNebulosa",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_precio", r = { 0, 0, 160, 140 } },
				{ t = "txt", s = "TUYO", r = { 36, 66.2, 89, 31 }, tam = 33, fuente = "titulo", col = "#5E9A4B", alin = "centro" },
				{ t = "txt", s = "Línea Nebulosa", r = { 14, 101, 133, 22 }, tam = 18, fuente = "texto", col = "#7A5432", alin = "centro" },
			},
		},
		{ t = "arte", p = "arte_aura_dorada", r = { 1376, 374, 168, 160 }, id = "Arte_AuraDorada", anim = "caer" },
		{
			t = "grupo",
			r = { 1380, 566, 160, 140 },
			rot = -2,
			id = "Comprar_AuraDorada",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_precio", r = { 0, 0, 160, 140 } },
				{ t = "precio", r = { 38.4, 66.4, 83.2, 31.2 }, n = 149, tam = 26, col = "#3A2414" },
				{ t = "txt", s = "Aura dorada", r = { 34, 103, 94, 20 }, tam = 15, fuente = "texto", col = "#7A5432", alin = "centro" },
			},
		},
		{ t = "arte", p = "arte_halo", r = { 1570, 394, 180, 140 }, id = "Arte_Halo", anim = "caer" },
		{
			t = "grupo",
			r = { 1580, 566, 160, 140 },
			rot = 3,
			id = "Comprar_Halo",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_precio", r = { 0, 0, 160, 140 } },
				{ t = "precio", r = { 38.4, 66.4, 83.2, 31.2 }, n = 99, tam = 26, col = "#3A2414" },
				{ t = "txt", s = "Halo de luz", r = { 38, 103, 84, 19 }, tam = 15, fuente = "texto", col = "#7A5432", alin = "centro" },
			},
		},
		{ t = "arte", p = "arte_estante", r = { 950, 801, 900, 159 } },
		{ t = "arte", p = "arte_capa_real", r = { 1027.5, 714, 165, 160 }, id = "Arte_CapaReal", anim = "caer" },
		{
			t = "grupo",
			r = { 1030, 906, 160, 140 },
			rot = -3,
			id = "Comprar_CapaReal",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_precio", r = { 0, 0, 160, 140 } },
				{ t = "precio", r = { 38.4, 66.4, 83.2, 31.2 }, n = 199, tam = 26, col = "#3A2414" },
				{ t = "txt", s = "Capa real", r = { 44, 103, 73, 22 }, tam = 15, fuente = "texto", col = "#7A5432", alin = "centro" },
			},
		},
		{ t = "arte", p = "arte_gafas_estrella", r = { 1270, 785, 180, 89 }, id = "Arte_GafasEstrella", anim = "caer" },
		{
			t = "grupo",
			r = { 1280, 906, 160, 140 },
			rot = 2,
			id = "Comprar_GafasEstrella",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_precio", r = { 0, 0, 160, 140 } },
				{ t = "precio", r = { 38.4, 66.4, 83.2, 31.2 }, n = 79, tam = 26, col = "#3A2414" },
				{ t = "txt", s = "Gafas estrella", r = { 28, 103, 105, 19 }, tam = 15, fuente = "texto", col = "#7A5432", alin = "centro" },
			},
		},
		-- (18/11/2026) ya se vende con su pase: sin candado ni sombra
		{ t = "arte", p = "arte_estela_notas", r = { 1520, 759, 180, 115 }, id = "Arte_EstelaNotas", anim = "caer" },
		{
			t = "grupo",
			r = { 1530, 906, 160, 140 },
			rot = -2,
			id = "Comprar_EstelaNotas",
			anim = "balanceo",
			hijos = {
				{ t = "img", p = "etiqueta_precio", r = { 0, 0, 160, 140 } },
				{ t = "txt", s = "Nivel 20", r = { 17, 65.2, 125, 32 }, tam = 33, fuente = "titulo", col = "#3A2414", alin = "centro" },
				{ t = "txt", s = "Estela de notas", r = { 13, 102, 135, 21 }, tam = 18, fuente = "texto", col = "#7A5432", alin = "centro" },
			},
		},
	},
	["Títulos"] = {
		{ t = "img", p = "foco", r = { 220, 40, 640, 800 }, a = 0.9 },
		{ t = "img", p = "rayos_heroe", r = { 140, 168, 800, 800 }, a = 0.9, rot = 8, anim = "girar" },
		{ t = "arte", p = "arte_estandarte_morado", r = { 310, 68, 460, 732 }, id = "Estandarte", anim = "caer" },
		{ t = "txt", s = "TÍTULO EQUIPADO", r = { 450, 315, 180, 28 }, tam = 20, fuente = "texto", col = "#E7C6FF", alin = "centro" },
		{
			t = "txt",
			s = "Superestrella",
			r = { 392, 378, 296, 54 },
			tam = 50,
			fuente = "titulo",
			col = "#F6D58A",
			alin = "centro",
			borde = "#2A1608",
			grosor = 4,
			dorado = true,
			id = "Nombre_TituloEquipado",
		},
		{ t = "img", p = "destello", r = { 355, 382, 34, 34 }, a = 0.9 },
		{ t = "img", p = "destello", r = { 695, 382, 34, 34 }, a = 0.9 },
		{ t = "img", p = "destello", r = { 520, 450, 22, 22 }, a = 0.9 },
		{ t = "txt", s = "aparece sobre tu nombre", r = { 423, 469, 234, 27 }, tam = 20, fuente = "texto", col = "#D9C6EA", alin = "centro" },
		{ t = "arte", p = "arte_avatar", r = { 432, 552, 216, 230 }, id = "Vista_Avatar" }, -- (18/11) aquí va la foto de TU avatar (Vitrina3D.avatar)
		{ t = "txt", s = "Superestrella", r = { 478, 511, 124, 26 }, tam = 20, fuente = "titulo", col = "#F6D58A", alin = "centro", borde = "#1A120D", grosor = 2, id = "Vista_Titulo" },
		{ t = "txt", s = "Atheus", r = { 497, 537, 86, 26 }, tam = 26, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#1A120D", grosor = 3 },
		{ t = "img", p = "cinta_verde", r = { 430, 830, 220, 56 } },
		{ t = "txt", s = "EQUIPADO", r = { 474, 846, 131, 31 }, tam = 26, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#14361A", grosor = 3 },
		{ t = "linea", r = { 990, 272, 70, 34 }, grosor = 2, col = "#2A1A10", inv = true },
		{ t = "linea", r = { 1060, 272, 70, 34 }, grosor = 2, col = "#2A1A10" },
		{ t = "img", p = "mota", r = { 1054, 266, 12, 12 } },
		{ t = "arte", p = "arte_placa_titulo", r = { 880, 306, 360, 114 }, rot = -2, id = "Placa_VIP", anim = "balanceo" },
		{ t = "txt", s = "VIP", r = { 1031, 346, 58, 29 }, tam = 30, fuente = "titulo", col = "#3A2414", alin = "centro" },
		{ t = "img", p = "boton_secundario", r = { 970, 412, 180, 58 }, id = "Comprar_VIP" },
		{ t = "txt", s = "Equipar", r = { 1013, 425, 94, 32 }, tam = 26, fuente = "titulo", col = "#E2B04A", alin = "centro" },
		{ t = "linea", r = { 1410, 342, 70, 34 }, grosor = 2, col = "#2A1A10", inv = true },
		{ t = "linea", r = { 1480, 342, 70, 34 }, grosor = 2, col = "#2A1A10" },
		{ t = "img", p = "mota", r = { 1474, 336, 12, 12 } },
		{ t = "arte", p = "arte_placa_titulo", r = { 1300, 376, 360, 114 }, rot = 1.5, id = "Placa_MaestroRitmo", anim = "balanceo" },
		{ t = "txt", s = "Maestro del Ritmo", r = { 1358, 416, 244, 29 }, tam = 30, fuente = "titulo", col = "#3A2414", alin = "centro" },
		{ t = "img", p = "boton_secundario", r = { 1390, 482, 180, 58 }, id = "Comprar_MaestroRitmo" },
		{ t = "txt", s = "Equipar", r = { 1433, 495, 94, 32 }, tam = 26, fuente = "titulo", col = "#E2B04A", alin = "centro" },
		{ t = "linea", r = { 990, 442, 70, 34 }, grosor = 2, col = "#2A1A10", inv = true },
		{ t = "linea", r = { 1060, 442, 70, 34 }, grosor = 2, col = "#2A1A10" },
		{ t = "img", p = "mota", r = { 1054, 436, 12, 12 } },
		{ t = "arte", p = "arte_placa_titulo", r = { 880, 476, 360, 114 }, rot = -1, id = "Placa_ReyBosque", anim = "balanceo" },
		{ t = "txt", s = "Rey del Bosque", r = { 960, 516, 201, 35 }, tam = 30, fuente = "titulo", col = "#3A2414", alin = "centro" },
		{ t = "img", p = "boton_secundario", r = { 970, 582, 180, 58 }, id = "Comprar_ReyBosque" },
		{ t = "precio", r = { 1015.2, 591.2, 89.6, 33.6 }, n = 49, tam = 28, col = "#E2B04A" },
		{ t = "linea", r = { 1410, 512, 70, 34 }, grosor = 2, col = "#2A1A10", inv = true },
		{ t = "linea", r = { 1480, 512, 70, 34 }, grosor = 2, col = "#2A1A10" },
		{ t = "img", p = "mota", r = { 1474, 506, 12, 12 } },
		{ t = "arte", p = "arte_placa_titulo", r = { 1300, 546, 360, 114 }, rot = 2, id = "Placa_NotaPerfecta", anim = "balanceo" },
		{ t = "txt", s = "Nota Perfecta", r = { 1389, 586, 183, 29 }, tam = 30, fuente = "titulo", col = "#3A2414", alin = "centro" },
		{ t = "img", p = "boton_secundario", r = { 1390, 652, 180, 58 }, id = "Comprar_NotaPerfecta" },
		{ t = "precio", r = { 1435.2, 661.2, 89.6, 33.6 }, n = 49, tam = 28, col = "#E2B04A" },
		{ t = "linea", r = { 990, 612, 70, 34 }, grosor = 2, col = "#2A1A10", inv = true },
		{ t = "linea", r = { 1060, 612, 70, 34 }, grosor = 2, col = "#2A1A10" },
		{ t = "img", p = "mota", r = { 1054, 606, 12, 12 } },
		{ t = "arte", p = "arte_placa_titulo", r = { 880, 646, 360, 114 }, rot = -1.5, id = "Placa_Imparable", anim = "balanceo" },
		{ t = "txt", s = "Imparable", r = { 989, 686, 143, 35 }, tam = 30, fuente = "titulo", col = "#3A2414", alin = "centro" },
		{ t = "img", p = "boton_secundario", r = { 970, 752, 180, 58 }, id = "Comprar_Imparable" },
		{ t = "precio", r = { 1015.2, 761.2, 89.6, 33.6 }, n = 79, tam = 28, col = "#E2B04A" },
		{ t = "linea", r = { 1410, 682, 70, 34 }, grosor = 2, col = "#2A1A10", inv = true },
		{ t = "linea", r = { 1480, 682, 70, 34 }, grosor = 2, col = "#2A1A10" },
		{ t = "img", p = "mota", r = { 1474, 676, 12, 12 } },
		{ t = "arte", p = "arte_placa_titulo", r = { 1300, 716, 360, 114 }, rot = 1, id = "Placa_Leyenda", anim = "balanceo" },
		{ t = "txt", s = "Leyenda", r = { 1422, 756, 116, 35 }, tam = 30, fuente = "titulo", col = "#3A2414", alin = "centro" },
		{ t = "img", p = "boton_secundario", r = { 1390, 822, 180, 58 }, id = "Comprar_Leyenda" },
		{ t = "precio", r = { 1435.2, 831.2, 89.6, 33.6 }, n = 149, tam = 28, col = "#E2B04A" },
		{ t = "linea", r = { 990, 782, 70, 34 }, grosor = 2, col = "#2A1A10", inv = true },
		{ t = "linea", r = { 1060, 782, 70, 34 }, grosor = 2, col = "#2A1A10" },
		{ t = "img", p = "mota", r = { 1054, 776, 12, 12 } },
		{ t = "arte", p = "arte_placa_titulo", r = { 880, 816, 360, 114 }, rot = -2, oscuro = 0.6, id = "Placa_Explorador", anim = "balanceo" },
		{ t = "txt", s = "Explorador", r = { 984, 856, 151, 35 }, tam = 30, fuente = "titulo", col = "#5A4434", alin = "centro" },
		{ t = "arte", p = "arte_candado", r = { 1204, 830, 48, 62 } },
		{ t = "txt", s = "Se desbloquea: 10 niveles", r = { 948, 932, 224, 27 }, tam = 19, fuente = "texto", col = "#8C7864", alin = "centro", id = "Comprar_Explorador" },
	},
	Notas = {
		{ t = "img", p = "foco", r = { 1330, 40, 620, 775 }, a = 0.9 },
		{ t = "img", p = "rayos_heroe", r = { 1252.5, 164, 775, 775 }, a = 0.9, rot = 8, anim = "girar" },
		{ t = "img", p = "mota", r = { 1545, 500, 14, 14 }, a = 0.7 },
		{ t = "img", p = "mota", r = { 1431, 340, 10, 10 }, a = 1 },
		{ t = "img", p = "mota", r = { 1506, 408, 10, 10 }, a = 0.6 },
		{ t = "img", p = "mota", r = { 1796, 270, 14, 14 }, a = 1 },
		{ t = "img", p = "mota", r = { 1797, 543, 10, 10 }, a = 0.9 },
		{ t = "img", p = "mota", r = { 1479, 284, 14, 14 }, a = 0.9 },
		{ t = "img", p = "mota", r = { 1441, 442, 18, 18 }, a = 0.8 },
		{ t = "img", p = "mota", r = { 1485, 376, 14, 14 }, a = 0.5 },
		{ t = "img", p = "mota", r = { 1403, 285, 18, 18 }, a = 0.8 },
		{ t = "img", p = "mota", r = { 1807, 394, 18, 18 }, a = 0.7 },
		{ t = "img", p = "mota", r = { 1606, 220, 18, 18 }, a = 0.7 },
		{ t = "img", p = "mota", r = { 1438, 371, 10, 10 } },
		{ t = "img", p = "mota", r = { 1736, 212, 24, 24 }, a = 0.8 },
		{ t = "img", p = "mota", r = { 1598, 241, 10, 10 }, a = 0.8 },
		{ t = "arte", p = "arte_pedestal", r = { 320.5, 696, 299, 147 } },
		{ t = "arte", p = "arte_monton_monedas", r = { 365, 626, 210, 112 }, id = "Arte_Notas500", anim = "pop" },
		{ t = "icono", p = "ic_nota", r = { 400, 867, 36, 36 }, col = "#E2B04A" },
		{ t = "txt", s = "500", r = { 440, 864, 91, 41 }, tam = 46, fuente = "titulo", col = "#F4E6CC", alin = "izq", borde = "#1A120D", grosor = 3 },
		{ t = "img", p = "boton_secundario", r = { 340, 930, 260, 96 }, id = "Comprar_Notas500" },
		{ t = "precio", r = { 406, 951, 128, 48 }, n = 49, tam = 40, col = "#E2B04A" },
		{ t = "arte", p = "arte_pedestal", r = { 660.5, 663.4, 339, 166 } },
		{ t = "arte", p = "arte_bolsa_notas", r = { 713, 480.4, 234, 230 }, id = "Arte_Notas1200", anim = "pop" },
		{
			t = "grupo",
			r = { 896, 427, 112, 112 },
			rot = 10,
			anim = "golpe",
			hijos = {
				{ t = "arte", p = "arte_sello_cera", r = { 0, 1, 112, 110 } },
				{ t = "txt", s = "+10 %", r = { 19, 34.7, 74, 26 }, tam = 25, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#5A0E14", grosor = 3 },
				{ t = "txt", s = "EXTRA", r = { 32, 64.7, 49, 18 }, tam = 14, fuente = "titulo", col = "#F6D58A", alin = "centro", borde = "#5A0E14", grosor = 2 },
			},
		},
		{ t = "img", p = "cinta_verde", r = { 643, 396, 374, 56 } },
		{ t = "txt", s = "MÁS POPULAR", r = { 742, 406, 175, 32 }, tam = 26, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#14361A", grosor = 3 },
		{ t = "icono", p = "ic_nota", r = { 760, 853.4, 36, 36 }, col = "#E2B04A" },
		{ t = "txt", s = "1 200", r = { 800, 850.4, 118, 41 }, tam = 46, fuente = "titulo", col = "#F4E6CC", alin = "izq", borde = "#1A120D", grosor = 3 },
		{ t = "img", p = "boton_secundario", r = { 700, 930, 260, 96 }, id = "Comprar_Notas1200" },
		{ t = "precio", r = { 766, 951, 128, 48 }, n = 99, tam = 40, col = "#E2B04A" },
		{ t = "arte", p = "arte_pedestal", r = { 1030.5, 619.8, 379, 186 } },
		{ t = "arte", p = "arte_cofre_abierto", r = { 1095, 402.8, 250, 270 }, id = "Arte_Notas3000", anim = "pop" },
		{
			t = "grupo",
			r = { 1294, 345, 124, 124 },
			rot = 10,
			anim = "golpe",
			hijos = {
				{ t = "arte", p = "arte_sello_cera", r = { 0, 1, 124, 122 } },
				{ t = "txt", s = "+20 %", r = { 19, 39.9, 85, 27 }, tam = 28, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#5A0E14", grosor = 3 },
				{ t = "txt", s = "EXTRA", r = { 36, 71.6, 52, 19 }, tam = 15, fuente = "titulo", col = "#F6D58A", alin = "centro", borde = "#5A0E14", grosor = 2 },
			},
		},
		{ t = "icono", p = "ic_nota", r = { 1150, 829.8, 36, 36 }, col = "#E2B04A" },
		{ t = "txt", s = "3 000", r = { 1190, 826.8, 129, 41 }, tam = 46, fuente = "titulo", col = "#F4E6CC", alin = "izq", borde = "#1A120D", grosor = 3 },
		{ t = "img", p = "boton_secundario", r = { 1090, 930, 260, 96 }, id = "Comprar_Notas3000" },
		{ t = "precio", r = { 1156, 951, 128, 48 }, n = 199, tam = 40, col = "#E2B04A" },
		{ t = "arte", p = "arte_pedestal", r = { 1421, 565.4, 438, 215 } },
		{ t = "arte", p = "arte_gema", r = { 1468, 326.4, 344, 300 }, id = "Arte_Notas7500", anim = "pop" },
		{
			t = "grupo",
			r = { 1730, 262, 136, 136 },
			rot = 10,
			anim = "golpe",
			hijos = {
				{ t = "arte", p = "arte_sello_cera", r = { 0, 1.5, 136, 133 } },
				{ t = "txt", s = "+35 %", r = { 23, 43, 90, 30 }, tam = 31, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#5A0E14", grosor = 3 },
				{ t = "txt", s = "EXTRA", r = { 39, 79.5, 58, 20 }, tam = 17, fuente = "titulo", col = "#F6D58A", alin = "centro", borde = "#5A0E14", grosor = 2 },
			},
		},
		{ t = "img", p = "cinta_oro", r = { 1398, 236, 484, 56 } },
		{ t = "txt", s = "MEJOR VALOR", r = { 1554, 252, 173, 26 }, tam = 26, fuente = "titulo", col = "#2A1D15", alin = "centro" },
		{ t = "icono", p = "ic_nota", r = { 1570, 804.4, 36, 36 }, col = "#E2B04A" },
		{ t = "txt", s = "7 500", r = { 1610, 801.4, 123, 41 }, tam = 46, fuente = "titulo", col = "#F4E6CC", alin = "izq", borde = "#1A120D", grosor = 3 },
		{ t = "img", p = "boton_primario", r = { 1510, 930, 260, 96 }, id = "Comprar_Notas7500" },
		{ t = "precio", r = { 1569.6, 948.6, 140.8, 52.8 }, n = 399, tam = 44, col = "#2A1D15" },
	},
}
C.PaginasTuyo = {
	Destacado = {
		{ t = "img", p = "foco", r = { 450, 60, 700, 875 }, a = 0.9 },
		{ t = "img", p = "rayos_heroe", r = { 362.5, 200, 875, 875 }, a = 0.9, rot = 8, anim = "girar" },
		{ t = "img", p = "mota", r = { 711, 560, 14, 14 }, a = 0.7 },
		{ t = "img", p = "mota", r = { 593, 400, 10, 10 }, a = 1 },
		{ t = "img", p = "mota", r = { 670, 468, 10, 10 }, a = 0.6 },
		{ t = "img", p = "mota", r = { 973, 330, 14, 14 }, a = 1 },
		{ t = "img", p = "mota", r = { 974, 603, 10, 10 }, a = 0.9 },
		{ t = "img", p = "mota", r = { 642, 344, 14, 14 }, a = 0.9 },
		{ t = "img", p = "mota", r = { 603, 502, 18, 18 }, a = 0.8 },
		{ t = "img", p = "mota", r = { 648, 436, 14, 14 }, a = 0.5 },
		{ t = "img", p = "mota", r = { 563, 345, 18, 18 }, a = 0.8 },
		{ t = "img", p = "mota", r = { 984, 454, 18, 18 }, a = 0.7 },
		{ t = "img", p = "mota", r = { 775, 280, 18, 18 }, a = 0.7 },
		{ t = "img", p = "mota", r = { 600, 431, 10, 10 } },
		{ t = "img", p = "mota", r = { 910, 272, 24, 24 }, a = 0.8 },
		{ t = "img", p = "mota", r = { 766, 301, 10, 10 }, a = 0.8 },
		{ t = "arte", p = "arte_pedestal", r = { 491, 630, 618, 304 } },
		{ t = "img", p = "charco_luz", r = { 580, 640, 440, 110 }, a = 0.9 },
		{ t = "arte", p = "arte_pack_premium", r = { 618, 290, 364, 400 }, id = "Heroe_PackPremium", anim = "pop" },
		{ t = "img", p = "destello", r = { 530, 360, 40, 40 }, a = 0.9 },
		{ t = "img", p = "destello", r = { 1040, 330, 30, 30 }, a = 0.9 },
		{ t = "img", p = "destello", r = { 1060, 560, 24, 24 }, a = 0.9 },
		{ t = "img", p = "destello", r = { 560, 580, 22, 22 }, a = 0.9 },
		{ t = "img", p = "sello_tinta_verde", r = { 955, 325, 190, 190 }, a = 0.9, rot = -14 },
		{ t = "txt", s = "TUYO", r = { 994, 401, 113, 38 }, tam = 43, fuente = "titulo", col = "#5E9A4B", alin = "centro" },
		{ t = "img", p = "cinta_morada", r = { 490, 762, 620, 82 } },
		{ t = "txt", s = "PACK PREMIUM", r = { 634, 783, 333, 41 }, tam = 46, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#2A0F44", grosor = 3 },
		{ t = "img", p = "chip_neutro", r = { 496, 852, 146, 46 } },
		{ t = "arte", p = "arte_linea_nebulosa", r = { 498, 859.5, 54, 27 } },
		{ t = "txt", s = "Línea", r = { 552, 863, 50, 22 }, tam = 17, fuente = "texto", col = "#F4E6CC", alin = "izq" },
		{ t = "img", p = "chip_neutro", r = { 648, 852, 146, 46 } },
		{ t = "arte", p = "arte_alas_oro", r = { 650, 852.5, 54, 41 } },
		{ t = "txt", s = "Alas", r = { 704, 864, 42, 22 }, tam = 17, fuente = "texto", col = "#F4E6CC", alin = "izq" },
		{ t = "img", p = "chip_neutro", r = { 800, 852, 146, 46 } },
		{ t = "arte", p = "arte_corona_diamante", r = { 802, 851, 54, 44 } },
		{ t = "txt", s = "Corona", r = { 856, 865, 64, 20 }, tam = 17, fuente = "texto", col = "#F4E6CC", alin = "izq" },
		{ t = "img", p = "chip_neutro", r = { 952, 852, 146, 46 } },
		{ t = "arte", p = "arte_estandarte_morado", r = { 964.5, 846, 33, 54 } },
		{ t = "txt", s = "Título", r = { 1008, 863, 54, 22 }, tam = 17, fuente = "texto", col = "#F4E6CC", alin = "izq" },
		-- (18/11/2026) la mejora para siempre del Pack (Premium.PACK_BONUS / PACK_LUCK)
		{ t = "txt", s = "Para siempre: +15 % de notas y suerte de pesca x1,5", r = { 540, 712, 520, 30 }, tam = 22, fuente = "texto", col = "#E2B04A", alin = "centro", borde = "#1A120D", grosor = 2 },
		{ t = "img", p = "boton_secundario", r = { 650, 914, 300, 100 }, id = "Comprar_PackPremium" },
		{ t = "icono", p = "ic_check", r = { 684, 941, 40, 40 }, col = "#E2B04A" },
		{ t = "txt", s = "Equipado", r = { 732.7, 943, 187, 49 }, tam = 45, fuente = "titulo", col = "#E2B04A", alin = "izq" },
		{ t = "img", p = "boton_halo", r = { 1300, 200, 420, 420 }, a = 0.6 },
		{ t = "arte", p = "arte_pedestal", r = { 1311, 600, 398, 196 } },
		{ t = "arte", p = "arte_insignia_vip", r = { 1370, 273, 280, 347 }, id = "Heroe_VIP", anim = "pop" },
		{ t = "img", p = "sello_tinta_verde", r = { 1565, 225, 150, 150 }, a = 0.9, rot = -12 },
		{ t = "txt", s = "TUYO", r = { 1595, 285, 91, 31 }, tam = 34, fuente = "titulo", col = "#5E9A4B", alin = "centro" },
		{ t = "img", p = "cinta_oro", r = { 1300, 770, 420, 70 } },
		{ t = "txt", s = "PASE VIP", r = { 1433, 790, 153, 33 }, tam = 36, fuente = "titulo", col = "#2A1D15", alin = "centro" },
		{ t = "txt", s = "+50 % de notas para siempre", r = { 1352, 850, 315, 30 }, tam = 24, fuente = "texto", col = "#F6D58A", alin = "centro" },
		{ t = "txt", s = "Título VIP y nombre dorado en la plaza", r = { 1340, 884, 339, 26 }, tam = 19, fuente = "texto", col = "#C4AE90", alin = "centro" },
		{ t = "img", p = "boton_secundario", r = { 1390, 926, 240, 84 }, id = "Comprar_VIP" },
		{ t = "icono", p = "ic_check", r = { 1436, 948, 33, 33 }, col = "#E2B04A" },
		{ t = "txt", s = "Activo", r = { 1477.6, 949, 110, 35 }, tam = 37, fuente = "titulo", col = "#E2B04A", alin = "izq" },
	},
}   -- Destacado cuando ya tiene Pack y VIP
C.Revelacion = {
	{ t = "img", p = "velo", r = { 0, 0, 1920, 1080 } },
	{ t = "img", p = "haz", r = { 750, 0, 420, 1080 }, a = 0.9 },
	{ t = "img", p = "foco", r = { 510, -120, 900, 1125 }, a = 0.9 },
	{ t = "img", p = "rayos_heroe", r = { 397.5, 60, 1125, 1125 }, a = 0.9, rot = 8, anim = "girar" },
	{ t = "img", p = "boton_halo", r = { 610, 130, 700, 700 } },
	{ t = "arte", p = "arte_gema", r = { 590, 510.5, 48, 41 }, rot = -25.1 },
	{ t = "arte", p = "arte_moneda_nota", r = { 770.5, 201, 68, 69 }, rot = 31.9 },
	{ t = "arte", p = "arte_moneda_nota", r = { 1262.5, 573, 78, 79 }, rot = 16 },
	{ t = "arte", p = "arte_moneda_nota", r = { 883.5, 202, 67, 68 }, rot = 36.1 },
	{ t = "arte", p = "arte_gema", r = { 661, 561, 43, 37 }, rot = -31.1 },
	{ t = "arte", p = "arte_moneda_nota", r = { 457.5, 417, 76, 77 }, rot = -34.9 },
	{ t = "arte", p = "arte_moneda_nota", r = { 771.5, 142, 45, 46 }, rot = 33.5 },
	{ t = "arte", p = "arte_moneda_nota", r = { 1017.5, 670, 65, 66 }, rot = 31.2 },
	{ t = "arte", p = "arte_gema", r = { 992, 98.5, 65, 56 }, rot = -17.5 },
	{ t = "arte", p = "arte_moneda_nota", r = { 1056.5, 226, 39, 40 }, rot = 30.3 },
	{ t = "arte", p = "arte_moneda_nota", r = { 1259.5, 524, 70, 71 }, rot = -28.9 },
	{ t = "arte", p = "arte_moneda_nota", r = { 972.5, 765, 46, 47 }, rot = 37.1 },
	{ t = "arte", p = "arte_gema", r = { 1366, 454.5, 52, 45 }, rot = 31.6 },
	{ t = "arte", p = "arte_moneda_nota", r = { 1019.5, 649, 44, 45 }, rot = -29.3 },
	{ t = "arte", p = "arte_moneda_nota", r = { 1252.5, 290, 75, 76 }, rot = -0.3 },
	{ t = "arte", p = "arte_moneda_nota", r = { 1247.5, 307, 64, 65 }, rot = -24.6 },
	{ t = "img", p = "destello", r = { 1340, 460, 20, 20 }, a = 0.9 },
	{ t = "img", p = "destello", r = { 1165, 757, 36, 36 }, a = 0.9 },
	{ t = "img", p = "destello", r = { 801, 383, 36, 36 }, a = 0.9 },
	{ t = "img", p = "destello", r = { 583, 182, 20, 20 }, a = 0.9 },
	{ t = "img", p = "destello", r = { 711, 608, 20, 20 }, a = 0.9 },
	{ t = "img", p = "destello", r = { 1067, 699, 36, 36 }, a = 0.9 },
	{ t = "img", p = "destello", r = { 1324, 250, 36, 36 }, a = 0.9 },
	{ t = "img", p = "destello", r = { 1246, 274, 20, 20 }, a = 0.9 },
	{ t = "img", p = "destello", r = { 904, 717, 20, 20 }, a = 0.9 },
	{ t = "img", p = "destello", r = { 613, 579, 28, 28 }, a = 0.9 },
	{ t = "img", p = "destello", r = { 641, 171, 36, 36 }, a = 0.9 },
	{ t = "img", p = "destello", r = { 961, 415, 36, 36 }, a = 0.9 },
	{ t = "img", p = "destello", r = { 1280, 759, 36, 36 }, a = 0.9 },
	{ t = "img", p = "destello", r = { 1304, 427, 20, 20 }, a = 0.9 },
	{ t = "img", p = "destello", r = { 1011, 168, 36, 36 }, a = 0.9 },
	{ t = "img", p = "destello", r = { 671, 567, 28, 28 }, a = 0.9 },
	{ t = "arte", p = "arte_pack_premium", r = { 723.5, 190, 473, 520 } },
	{ t = "img", p = "cinta_oro", r = { 620, 722, 680, 96 } },
	{ t = "txt", s = "¡ES TUYO!", r = { 833, 746, 253, 61 }, tam = 58, fuente = "titulo", col = "#2A1D15", alin = "centro" },
	{ t = "txt", s = "Pack Premium: 4 objetos añadidos a tu colección", r = { 630, 840, 659, 37 }, tam = 30, fuente = "texto", col = "#F6D58A", alin = "centro" },
	{ t = "txt", s = "Gracias por apoyar el juego", r = { 820, 886, 280, 29 }, tam = 22, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "img", p = "boton_primario", r = { 800, 936, 320, 84 }, id = "EquiparAhora" },
	{ t = "txt", s = "Equipar ahora", r = { 849, 960, 222, 40 }, tam = 36, fuente = "titulo", col = "#2A1D15", alin = "centro" },
}
return C
