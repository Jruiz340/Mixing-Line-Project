--[[
	MinijuegosV4Config  (ModuleScript)                                                  · Mixing Line · v4
	Minijuegos: ComoJugar_<Juego>, Cuenta, EnJuego_<Juego>, Pesca_Pica, Pica_Capa, Ganar, Perder.
	Colores aptos para daltónicos (Okabe-Ito) SIEMPRE con forma: círculo, triángulo, cuadrado, rombo.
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
	cinta_verde = "rbxassetid://97579063436878", -- ui_png/cinta_verde.png
	cinta_oro = "rbxassetid://110275623217778", -- ui_png/cinta_oro.png
	cinta_roja = "rbxassetid://78471602855618", -- ui_png/cinta_roja.png
	velo = "rbxassetid://101567510830650", -- ui_png/velo.png
	viga = "rbxassetid://109003344396681", -- ui_png/viga.png
	foco = "rbxassetid://96133228254304", -- ui_png/foco.png
	rayos_heroe = "rbxassetid://116696754454443", -- ui_png/rayos_heroe.png
	charco_luz = "rbxassetid://79116361987906", -- ui_png/charco_luz.png
	mota = "rbxassetid://106858271224259", -- ui_png/mota.png
	destello = "rbxassetid://108311547062989", -- ui_png/destello.png
	boton_primario = "rbxassetid://72141102415935", -- ui_png/boton_primario.png
	boton_primario_presionado = "rbxassetid://140001397593988", -- ui_png/boton_primario_presionado.png
	boton_secundario = "rbxassetid://131117161801644", -- ui_png/boton_secundario.png
	boton_secundario_presionado = "rbxassetid://135375182461263", -- ui_png/boton_secundario_presionado.png
	boton_disco_sel = "rbxassetid://128146155307672", -- ui_png/boton_disco_sel.png
	cinta_morada = "rbxassetid://96033969596476", -- ui_png/cinta_morada.png
	tarima = "rbxassetid://84899221339350", -- ui_png/tarima.png
	placa_peq = "rbxassetid://73367671303199", -- ui_png/placa_peq.png
	tablon = "rbxassetid://90570722018092", -- ui_png/tablon.png
	sello_cera_s = "rbxassetid://85605387714115", -- ui_png/sello_cera_s.png
	sello_cera_m = "rbxassetid://82796208955267", -- ui_png/sello_cera_m.png
	sello_cera_l = "rbxassetid://137595358362933", -- ui_png/sello_cera_l.png
	letrero_madera = "rbxassetid://89142135941921", -- ui_png/letrero_madera.png
	etiqueta_grande = "rbxassetid://114989599639422", -- ui_png/etiqueta_grande.png
	barra_pista = "rbxassetid://88956486164349", -- ui_png/barra_pista.png
	barra_relleno = "rbxassetid://123977041300510", -- ui_png/barra_relleno.png
	barra_relleno_verde = "rbxassetid://96034627319795", -- ui_png/barra_relleno_verde.png
	corazon = "rbxassetid://119031520452958", -- ui_png/corazon.png
	corazon_vacio = "rbxassetid://73528564162115", -- ui_png/corazon_vacio.png
	moneda_nota = "rbxassetid://75059143678772", -- ui_png/moneda_nota.png
	pad_circulo = "rbxassetid://78886923066512", -- ui_png/pad_circulo.png
	pad_triangulo = "rbxassetid://70482684531733", -- ui_png/pad_triangulo.png
	pad_cuadrado = "rbxassetid://96933270288551", -- ui_png/pad_cuadrado.png
	pad_rombo = "rbxassetid://111351739548384", -- ui_png/pad_rombo.png
	pad_circulo_luz = "rbxassetid://109179096485182", -- ui_png/pad_circulo_luz.png
	pad_triangulo_luz = "rbxassetid://116284200389918", -- ui_png/pad_triangulo_luz.png
	pad_cuadrado_luz = "rbxassetid://101425908460571", -- ui_png/pad_cuadrado_luz.png
	pad_rombo_luz = "rbxassetid://130113746936860", -- ui_png/pad_rombo_luz.png
	baldosa = "rbxassetid://71209397949191", -- ui_png/baldosa.png
	baldosa_luz = "rbxassetid://79337539964685", -- ui_png/baldosa_luz.png
	barra_zona = "rbxassetid://129244239373874", -- ui_png/barra_zona.png
	aguja = "rbxassetid://120119828341923", -- ui_png/aguja.png
	aro_cuenta = "rbxassetid://78808813766732", -- ui_png/aro_cuenta.png
	rollo = "rbxassetid://108019270786657", -- ui_png/rollo.png
	arte_baldosas = "rbxassetid://118883703753904", -- arte/arte_baldosas.png
	arte_cana_pesca = "rbxassetid://116384060944807", -- arte/arte_cana_pesca.png
	arte_laberinto = "rbxassetid://79460899462654", -- arte/arte_laberinto.png
	arte_pedestal = "rbxassetid://94860216373128", -- arte/arte_pedestal.png
	arte_pez = "rbxassetid://139962377308737", -- arte/arte_pez.png
	arte_tablero_simon = "rbxassetid://108504279965676", -- arte/arte_tablero_simon.png
	ic_acariciar = "rbxassetid://79008544769355", -- iconos/ic_acariciar.png (blanco, se tiñe)
	ic_acero = "rbxassetid://109854214792799", -- iconos/ic_acero.png (blanco, se tiñe)
	ic_ajustes = "rbxassetid://98300549990168", -- iconos/ic_ajustes.png (blanco, se tiñe)
	ic_anzuelo = "rbxassetid://72310239869930", -- iconos/ic_anzuelo.png (blanco, se tiñe)
	ic_ayuda = "rbxassetid://139471863188077", -- iconos/ic_ayuda.png (blanco, se tiñe)
	ic_baldosas = "rbxassetid://119272741497627", -- iconos/ic_baldosas.png (blanco, se tiñe)
	ic_bandera = "rbxassetid://112068140723309", -- iconos/ic_bandera.png (blanco, se tiñe)
	ic_buscar = "rbxassetid://81372614923875", -- iconos/ic_buscar.png (blanco, se tiñe)
	ic_caballo = "rbxassetid://124227848117595", -- iconos/ic_caballo.png (blanco, se tiñe)
	ic_caida = "rbxassetid://92505513146375", -- iconos/ic_caida.png (blanco, se tiñe)
	ic_calendario = "rbxassetid://93802659457205", -- iconos/ic_calendario.png (blanco, se tiñe)
	ic_calibrar = "rbxassetid://130357957591887", -- iconos/ic_calibrar.png (blanco, se tiñe)
	ic_cana_pescar = "rbxassetid://111201107050401", -- iconos/ic_cana_pescar.png (blanco, se tiñe)
	ic_candado = "rbxassetid://123605173738437", -- iconos/ic_candado.png (blanco, se tiñe)
	ic_candado_abierto = "rbxassetid://84520501021254", -- iconos/ic_candado_abierto.png (blanco, se tiñe)
	ic_casa = "rbxassetid://122309294666087", -- iconos/ic_casa.png (blanco, se tiñe)
	ic_cepillar = "rbxassetid://106631118210116", -- iconos/ic_cepillar.png (blanco, se tiñe)
	ic_cerrar = "rbxassetid://103834479509756", -- iconos/ic_cerrar.png (blanco, se tiñe)
	ic_chat = "rbxassetid://110599497380518", -- iconos/ic_chat.png (blanco, se tiñe)
	ic_check = "rbxassetid://97546982362791", -- iconos/ic_check.png (blanco, se tiñe)
	ic_chevron_abajo = "rbxassetid://100109264419402", -- iconos/ic_chevron_abajo.png (blanco, se tiñe)
	ic_chevron_arriba = "rbxassetid://138421339237196", -- iconos/ic_chevron_arriba.png (blanco, se tiñe)
	ic_chevron_der = "rbxassetid://94720861200664", -- iconos/ic_chevron_der.png (blanco, se tiñe)
	ic_chevron_izq = "rbxassetid://76002581126623", -- iconos/ic_chevron_izq.png (blanco, se tiñe)
	ic_codigo = "rbxassetid://72014781505492", -- iconos/ic_codigo.png (blanco, se tiñe)
	ic_cofre = "rbxassetid://137839093912551", -- iconos/ic_cofre.png (blanco, se tiñe)
	ic_cofre_racha = "rbxassetid://90441320133981", -- iconos/ic_cofre_racha.png (blanco, se tiñe)
	ic_compartir_codigo = "rbxassetid://137838884824454", -- iconos/ic_compartir_codigo.png (blanco, se tiñe)
	ic_comunidad = "rbxassetid://84107646743552", -- iconos/ic_comunidad.png (blanco, se tiñe)
	ic_copiar = "rbxassetid://85428740274196", -- iconos/ic_copiar.png (blanco, se tiñe)
	ic_corazon = "rbxassetid://78647583880020", -- iconos/ic_corazon.png (blanco, se tiñe)
	ic_corazon_mas = "rbxassetid://125638020792686", -- iconos/ic_corazon_mas.png (blanco, se tiñe)
	ic_corazon_vacio = "rbxassetid://93138814246652", -- iconos/ic_corazon_vacio.png (blanco, se tiñe)
	ic_corona = "rbxassetid://124004592137535", -- iconos/ic_corona.png (blanco, se tiñe)
	ic_creador = "rbxassetid://79074317044353", -- iconos/ic_creador.png (blanco, se tiñe)
	ic_dar_comer = "rbxassetid://112476329419492", -- iconos/ic_dar_comer.png (blanco, se tiñe)
	ic_desafio = "rbxassetid://110224121819937", -- iconos/ic_desafio.png (blanco, se tiñe)
	ic_diamante = "rbxassetid://93630528077282", -- iconos/ic_diamante.png (blanco, se tiñe)
	ic_diana = "rbxassetid://105921189975283", -- iconos/ic_diana.png (blanco, se tiñe)
	ic_dueno = "rbxassetid://136486169621991", -- iconos/ic_dueno.png (blanco, se tiñe)
	ic_editor = "rbxassetid://109982227610361", -- iconos/ic_editor.png (blanco, se tiñe)
	ic_enviar = "rbxassetid://119445341492138", -- iconos/ic_enviar.png (blanco, se tiñe)
	ic_esquilar = "rbxassetid://130161939740409", -- iconos/ic_esquilar.png (blanco, se tiñe)
	ic_estrella = "rbxassetid://133442851522253", -- iconos/ic_estrella.png (blanco, se tiñe)
	ic_estrella_vacia = "rbxassetid://91887482657084", -- iconos/ic_estrella_vacia.png (blanco, se tiñe)
	ic_etiqueta = "rbxassetid://123105598831537", -- iconos/ic_etiqueta.png (blanco, se tiñe)
	ic_evento = "rbxassetid://74690304727358", -- iconos/ic_evento.png (blanco, se tiñe)
	ic_exportar = "rbxassetid://106436026091603", -- iconos/ic_exportar.png (blanco, se tiñe)
	ic_fama = "rbxassetid://121858919525306", -- iconos/ic_fama.png (blanco, se tiñe)
	ic_fuego = "rbxassetid://95275509898977", -- iconos/ic_fuego.png (blanco, se tiñe)
	ic_gafas = "rbxassetid://128202884161998", -- iconos/ic_gafas.png (blanco, se tiñe)
	ic_gallina = "rbxassetid://140594591597191", -- iconos/ic_gallina.png (blanco, se tiñe)
	ic_guia = "rbxassetid://107237541592995", -- iconos/ic_guia.png (blanco, se tiñe)
	ic_historia = "rbxassetid://136657086271385", -- iconos/ic_historia.png (blanco, se tiñe)
	ic_historial = "rbxassetid://113935451071691", -- iconos/ic_historial.png (blanco, se tiñe)
	ic_importar = "rbxassetid://90006699537909", -- iconos/ic_importar.png (blanco, se tiñe)
	ic_info = "rbxassetid://105718197852647", -- iconos/ic_info.png (blanco, se tiñe)
	ic_insignia = "rbxassetid://138379740351900", -- iconos/ic_insignia.png (blanco, se tiñe)
	ic_jugar = "rbxassetid://135071399442795", -- iconos/ic_jugar.png (blanco, se tiñe)
	ic_laberinto = "rbxassetid://79233316451005", -- iconos/ic_laberinto.png (blanco, se tiñe)
	ic_linea = "rbxassetid://83850559495857", -- iconos/ic_linea.png (blanco, se tiñe)
	ic_logro_nuevo = "rbxassetid://128163471147672", -- iconos/ic_logro_nuevo.png (blanco, se tiñe)
	ic_logros = "rbxassetid://86881801891371", -- iconos/ic_logros.png (blanco, se tiñe)
	ic_mapear = "rbxassetid://78367020982588", -- iconos/ic_mapear.png (blanco, se tiñe)
	ic_mas = "rbxassetid://107077391655052", -- iconos/ic_mas.png (blanco, se tiñe)
	ic_mas_opciones = "rbxassetid://72301570981117", -- iconos/ic_mas_opciones.png (blanco, se tiñe)
	ic_medalla = "rbxassetid://85540376549003", -- iconos/ic_medalla.png (blanco, se tiñe)
	ic_modo_oscuro = "rbxassetid://134087558799763", -- iconos/ic_modo_oscuro.png (blanco, se tiñe)
	ic_montar = "rbxassetid://96790440457671", -- iconos/ic_montar.png (blanco, se tiñe)
	ic_musica = "rbxassetid://98595573265288", -- iconos/ic_musica.png (blanco, se tiñe)
	ic_neon = "rbxassetid://74042252253727", -- iconos/ic_neon.png (blanco, se tiñe)
	ic_niveles = "rbxassetid://101970245939732", -- iconos/ic_niveles.png (blanco, se tiñe)
	ic_nota = "rbxassetid://110211231927469", -- iconos/ic_nota.png (blanco, se tiñe)
	ic_oficial = "rbxassetid://139318650076808", -- iconos/ic_oficial.png (blanco, se tiñe)
	ic_ojo = "rbxassetid://130090394647878", -- iconos/ic_ojo.png (blanco, se tiñe)
	ic_ordenar = "rbxassetid://133096920282765", -- iconos/ic_ordenar.png (blanco, se tiñe)
	ic_oveja = "rbxassetid://111884491234393", -- iconos/ic_oveja.png (blanco, se tiñe)
	ic_papelera = "rbxassetid://110277580881234", -- iconos/ic_papelera.png (blanco, se tiñe)
	ic_partidas = "rbxassetid://130431118197182", -- iconos/ic_partidas.png (blanco, se tiñe)
	ic_pausa = "rbxassetid://81692865854639", -- iconos/ic_pausa.png (blanco, se tiñe)
	ic_perfil = "rbxassetid://124069723082274", -- iconos/ic_perfil.png (blanco, se tiñe)
	ic_perro = "rbxassetid://105585834979473", -- iconos/ic_perro.png (blanco, se tiñe)
	ic_persona_sola = "rbxassetid://108770423539305", -- iconos/ic_persona_sola.png (blanco, se tiñe)
	ic_pez = "rbxassetid://91829383940398", -- iconos/ic_pez.png (blanco, se tiñe)
	ic_pie = "rbxassetid://79396676086541", -- iconos/ic_pie.png (blanco, se tiñe)
	ic_premium = "rbxassetid://104301418175989", -- iconos/ic_premium.png (blanco, se tiñe)
	ic_proximamente = "rbxassetid://134978401504145", -- iconos/ic_proximamente.png (blanco, se tiñe)
	ic_racha = "rbxassetid://108024003523112", -- iconos/ic_racha.png (blanco, se tiñe)
	ic_rayo = "rbxassetid://119390407405502", -- iconos/ic_rayo.png (blanco, se tiñe)
	ic_records = "rbxassetid://76721156731195", -- iconos/ic_records.png (blanco, se tiñe)
	ic_regalo = "rbxassetid://90722508629825", -- iconos/ic_regalo.png (blanco, se tiñe)
	ic_reintentar = "rbxassetid://133090922386074", -- iconos/ic_reintentar.png (blanco, se tiñe)
	ic_reloj = "rbxassetid://71921642720599", -- iconos/ic_reloj.png (blanco, se tiñe)
	ic_revisar = "rbxassetid://107097322306496", -- iconos/ic_revisar.png (blanco, se tiñe)
	ic_salida = "rbxassetid://134817650938165", -- iconos/ic_salida.png (blanco, se tiñe)
	ic_salir = "rbxassetid://80484975728922", -- iconos/ic_salir.png (blanco, se tiñe)
	ic_saltar = "rbxassetid://72006294710647", -- iconos/ic_saltar.png (blanco, se tiñe)
	ic_silencio = "rbxassetid://92498755880888", -- iconos/ic_silencio.png (blanco, se tiñe)
	ic_simon = "rbxassetid://90624815529089", -- iconos/ic_simon.png (blanco, se tiñe)
	ic_tension = "rbxassetid://88975735202549", -- iconos/ic_tension.png (blanco, se tiñe)
	ic_tienda = "rbxassetid://122834200608651", -- iconos/ic_tienda.png (blanco, se tiñe)
	ic_titulo = "rbxassetid://103411874861788", -- iconos/ic_titulo.png (blanco, se tiñe)
	ic_traer = "rbxassetid://137548482371038", -- iconos/ic_traer.png (blanco, se tiñe)
	ic_vaca = "rbxassetid://74777492279718", -- iconos/ic_vaca.png (blanco, se tiñe)
	ic_volumen = "rbxassetid://102141829603824", -- iconos/ic_volumen.png (blanco, se tiñe)
}
C.Piezas = {
	boton_disco = { tipo = "Fit", slice = nil, pad = 0, w = 220, h = 220 }, -- Base redonda del botón (madera + aro de oro)
	boton_disco_presionado = { tipo = "Fit", slice = nil, pad = 0, w = 220, h = 220 }, -- Base presionada
	boton_halo = { tipo = "Fit", slice = nil, pad = 0, w = 360, h = 360 }, -- Halo cálido detrás del cofre
	cinta_verde = { tipo = "Slice", slice = Rect.new(52, 24, 236, 44), pad = 0, w = 288, h = 68 }, -- Cinta OFERTAS / nombre del héroe (verde bosque, filo oro)
	cinta_oro = { tipo = "Slice", slice = Rect.new(52, 24, 236, 44), pad = 0, w = 288, h = 68 }, -- Cinta en estado < 1 h / banner ¡ES TUYO!
	cinta_roja = { tipo = "Slice", slice = Rect.new(52, 24, 236, 44), pad = 0, w = 288, h = 68 }, -- Cinta PACK INICIAL (cera)
	velo = { tipo = "Stretch", slice = nil, pad = 0, w = 480, h = 270 }, -- Viñeta oscura a pantalla completa (sobre el mundo con BlurEffect)
	viga = { tipo = "Tile", slice = nil, pad = 0, w = 256, h = 56 }, -- Viga superior (Tile, TileSize 256x56) de la que cuelgan cartel y etiquetas
	foco = { tipo = "Stretch", slice = nil, pad = 0, w = 700, h = 900 }, -- Cono de luz del escenario
	rayos_heroe = { tipo = "Fit", slice = nil, pad = 0, w = 1024, h = 1024 }, -- Rayos detrás del héroe (giran 60 s)
	charco_luz = { tipo = "Stretch", slice = nil, pad = 0, w = 600, h = 170 }, -- Charco de luz sobre el pedestal
	mota = { tipo = "Fit", slice = nil, pad = 0, w = 48, h = 48 }, -- Partícula de polvo dorado
	destello = { tipo = "Fit", slice = nil, pad = 0, w = 64, h = 64 }, -- Destello
	boton_primario = { tipo = "Slice", slice = Rect.new(44, 44, 388, 100), pad = 16, w = 432, h = 144 }, -- Compartida (sistema ui-juego)
	boton_primario_presionado = { tipo = "Slice", slice = Rect.new(44, 44, 388, 100), pad = 16, w = 432, h = 144 }, -- Compartida (sistema ui-juego)
	boton_secundario = { tipo = "Slice", slice = Rect.new(44, 44, 388, 100), pad = 16, w = 432, h = 144 }, -- Compartida (sistema ui-juego)
	boton_secundario_presionado = { tipo = "Slice", slice = Rect.new(44, 44, 388, 100), pad = 16, w = 432, h = 144 }, -- Compartida (sistema ui-juego)
	boton_disco_sel = { tipo = "Fit", slice = nil, pad = 0, w = 300, h = 300 }, -- Disco de madera SELECCIONADO (halo dorado)
	cinta_morada = { tipo = "Slice", slice = Rect.new(52, 24, 236, 44), pad = 0, w = 288, h = 68 }, -- Cinta Premium (terciopelo morado)
	tarima = { tipo = "Fit", slice = nil, pad = 0, w = 900, h = 230 }, -- Tarima redonda de escenario
	placa_peq = { tipo = "Slice", slice = Rect.new(34, 34, 274, 114), pad = 0, w = 308, h = 148 }, -- Placa pequeña de madera con filo de oro (cifras, rangos)
	tablon = { tipo = "Slice", slice = Rect.new(44, 44, 544, 124), pad = 0, w = 588, h = 168 }, -- Tablón (barra de pestañas, tarjeta de jugador)
	sello_cera_s = { tipo = "Fit", slice = nil, pad = 0, w = 96, h = 94 }, -- Sello de cera en blanco (96 px). Texto encima por código (FredokaOne + UIStroke #5A0E14)
	sello_cera_m = { tipo = "Fit", slice = nil, pad = 0, w = 160, h = 156 }, -- Sello de cera en blanco (160 px). Texto encima por código (FredokaOne + UIStroke #5A0E14)
	sello_cera_l = { tipo = "Fit", slice = nil, pad = 0, w = 256, h = 251 }, -- Sello de cera en blanco (256 px). Texto encima por código (FredokaOne + UIStroke #5A0E14)
	letrero_madera = { tipo = "Fit", slice = nil, pad = 0, w = 900, h = 509 }, -- Cartel de madera colgante en blanco (título de pantalla). El texto va con BitmapText
	etiqueta_grande = { tipo = "Fit", slice = nil, pad = 0, w = 244, h = 274 }, -- Etiqueta de pergamino colgante grande en blanco (recompensa, día, dato)
	barra_pista = { tipo = "Slice", slice = Rect.new(40, 40, 408, 32), pad = 0, w = 448, h = 72 }, -- Pista de barra de progreso (madera con filo de latón)
	barra_relleno = { tipo = "Slice", slice = Rect.new(32, 32, 416, 24), pad = 0, w = 448, h = 56 }, -- Relleno de la barra (latón pulido). Ancho = progreso
	barra_relleno_verde = { tipo = "Slice", slice = Rect.new(32, 32, 416, 24), pad = 0, w = 448, h = 56 }, -- Relleno verde (100 % / completado)
	corazon = { tipo = "Fit", slice = nil, pad = 0, w = 256, h = 226 }, -- Corazón (vida / continuar)
	corazon_vacio = { tipo = "Fit", slice = nil, pad = 0, w = 256, h = 226 }, -- Corazón sin conseguir (silueta)
	moneda_nota = { tipo = "Fit", slice = nil, pad = 0, w = 200, h = 200 }, -- Moneda-nota (las notas del juego)
	pad_circulo = { tipo = "Fit", slice = nil, pad = 0, w = 256, h = 256 }, -- Pad del Simón (circulo, color seguro para daltónicos + forma) apagado
	pad_triangulo = { tipo = "Fit", slice = nil, pad = 0, w = 256, h = 256 }, -- Pad del Simón (triangulo, color seguro para daltónicos + forma) apagado
	pad_cuadrado = { tipo = "Fit", slice = nil, pad = 0, w = 256, h = 256 }, -- Pad del Simón (cuadrado, color seguro para daltónicos + forma) apagado
	pad_rombo = { tipo = "Fit", slice = nil, pad = 0, w = 256, h = 256 }, -- Pad del Simón (rombo, color seguro para daltónicos + forma) apagado
	pad_circulo_luz = { tipo = "Fit", slice = nil, pad = 0, w = 256, h = 256 }, -- Pad del Simón (circulo) encendido (más brillo + halo)
	pad_triangulo_luz = { tipo = "Fit", slice = nil, pad = 0, w = 256, h = 256 }, -- Pad del Simón (triangulo) encendido (más brillo + halo)
	pad_cuadrado_luz = { tipo = "Fit", slice = nil, pad = 0, w = 256, h = 256 }, -- Pad del Simón (cuadrado) encendido (más brillo + halo)
	pad_rombo_luz = { tipo = "Fit", slice = nil, pad = 0, w = 256, h = 256 }, -- Pad del Simón (rombo) encendido (más brillo + halo)
	baldosa = { tipo = "Fit", slice = nil, pad = 0, w = 220, h = 220 }, -- Baldosa apagada (madera, punto central)
	baldosa_luz = { tipo = "Fit", slice = nil, pad = 0, w = 220, h = 220 }, -- Baldosa encendida (oro + ESTRELLA: no depende del color)
	barra_zona = { tipo = "Slice", slice = Rect.new(50, 44, 278, 48), pad = 0, w = 328, h = 92 }, -- Zona buena de la tensión (oro + RAYADO: se lee sin color)
	aguja = { tipo = "Fit", slice = nil, pad = 0, w = 52, h = 136 }, -- Aguja de latón (barra de tensión de la pesca)
	aro_cuenta = { tipo = "Fit", slice = nil, pad = 0, w = 520, h = 520 }, -- Aro de latón con marcas para la cuenta 3-2-1
	rollo = { tipo = "Slice", slice = Rect.new(80, 100, 600, 700), pad = 0, w = 680, h = 800 }, -- Pergamino colgante con rodillos (Cómo se juega)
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
	Ejemplo = { juego = "Simon", ronda = 7, vidas = 2, mejor = "12 rondas", premio = 25, tiempo = 75, peces = 2 },
	Juegos = {
		Simon = { nombre = "Simón", arte = "arte_tablero_simon", icono = "ic_simon" },
		Baldosas = { nombre = "Baldosas", arte = "arte_baldosas", icono = "ic_baldosas" },
		Laberinto = { nombre = "Laberinto", arte = "arte_laberinto", icono = "ic_laberinto" },
		Pesca = { nombre = "Pesca", arte = "arte_cana_pesca", icono = "ic_cana_pescar" },
	},
	Formas = { circulo = "#E69F00", triangulo = "#56B4E9", cuadrado = "#009E73", rombo = "#CC79A7" },
}   -- datos de EJEMPLO para los mockups: el cliente pone los reales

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
C.ComoJugar_Simon = {
	{ t = "img", p = "viga", r = { 0, 0, 1920, 56 } },
	{ t = "img", p = "foco", r = { 230, 70, 740, 925 }, a = 0.9 },
	{ t = "img", p = "rayos_heroe", r = { 180, 80, 840, 840 }, a = 0.4, rot = 8, anim = "girar" },
	{ t = "img", p = "tarima", r = { 190, 650, 820, 200 } },
	{ t = "img", p = "charco_luz", r = { 330, 660, 540, 120 }, a = 0.8 },
	{ t = "arte", p = "arte_tablero_simon", r = { 322, 300, 556, 430 }, id = "Arte_Juego", anim = "pop" },
	{ t = "img", p = "mota", r = { 659, 309, 14, 14 }, a = 1 },
	{ t = "img", p = "mota", r = { 680, 284, 24, 24 }, a = 0.5 },
	{ t = "img", p = "mota", r = { 445, 349, 24, 24 } },
	{ t = "img", p = "mota", r = { 626, 468, 24, 24 }, a = 0.7 },
	{ t = "img", p = "mota", r = { 428, 317, 14, 14 }, a = 1 },
	{ t = "img", p = "mota", r = { 754, 515, 24, 24 }, a = 0.5 },
	{ t = "img", p = "mota", r = { 472, 271, 10, 10 }, a = 0.9 },
	{ t = "img", p = "mota", r = { 660, 609, 24, 24 }, a = 0.7 },
	{ t = "img", p = "mota", r = { 532, 564, 24, 24 }, a = 0.7 },
	{ t = "img", p = "mota", r = { 842, 297, 14, 14 }, a = 0.6 },
	{ t = "img", p = "letrero_madera", r = { 320, -24, 560, 316 }, id = "Titulo_Cartel", anim = "caer" },
	{ t = "bmp", s = "Simón", r = { 492.2, 156.8, 215.6, 76.9 }, tam = 62, estilo = "oro", alin = "centro", id = "Titulo" },
	{ t = "linea", r = { 1160, 56, 20, 40 }, grosor = 4, col = "#C9A46A" },
	{ t = "linea", r = { 1640, 56, 20, 40 }, grosor = 4, col = "#C9A46A", inv = true },
	{ t = "img", p = "rollo", r = { 1070, 80, 680, 820 }, id = "Rollo", anim = "caer" },
	{ t = "txt", s = "CÓMO SE JUEGA", r = { 1321, 179, 178, 30 }, tam = 22, fuente = "texto", col = "#8A5A1A", alin = "centro", id = "Rotulo" },
	{ t = "txt", s = "Memoriza la secuencia de pads", r = { 1182, 224, 456, 38 }, tam = 34, fuente = "titulo", col = "#3A2414", alin = "centro", id = "Lema" },
	{
		t = "grupo",
		r = { 1144, 308, 92, 92 },
		rot = -8,
		id = "Paso1_Sello",
		anim = "golpe",
		hijos = {
			{ t = "img", p = "sello_cera_s", r = { 0, 0, 92, 92 } },
			{ t = "txt", s = "1", r = { 34, 30, 23, 35 }, tam = 38, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#5A0E14", grosor = 3 },
		},
	},
	{ t = "txt", s = "Mira", r = { 1248, 322, 84, 33 }, tam = 36, fuente = "titulo", col = "#3A2414", alin = "izq", id = "Paso1_Titulo" },
	{ t = "txt", s = "Los pads se encienden en orden", r = { 1248, 366, 336, 30 }, tam = 23, fuente = "texto", col = "#6A4A2E", alin = "izq", id = "Paso1_Texto" },
	{ t = "icono", p = "ic_ojo", r = { 1636, 330, 52, 52 }, col = "#8A5A1A" },
	{ t = "linea", r = { 1250, 422, 440, 0 }, grosor = 2, col = "#D2B98E" },
	{
		t = "grupo",
		r = { 1144, 436, 92, 92 },
		rot = 6,
		id = "Paso2_Sello",
		anim = "golpe",
		hijos = {
			{ t = "img", p = "sello_cera_s", r = { 0, 0, 92, 92 } },
			{ t = "txt", s = "2", r = { 32, 30, 28, 35 }, tam = 38, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#5A0E14", grosor = 3 },
		},
	},
	{ t = "txt", s = "Repite", r = { 1248, 450, 107, 40 }, tam = 36, fuente = "titulo", col = "#3A2414", alin = "izq", id = "Paso2_Titulo" },
	{ t = "txt", s = "Pisa los pads en el mismo orden", r = { 1248, 494, 334, 30 }, tam = 23, fuente = "texto", col = "#6A4A2E", alin = "izq", id = "Paso2_Texto" },
	{ t = "icono", p = "ic_pie", r = { 1636, 458, 52, 52 }, col = "#8A5A1A" },
	{ t = "linea", r = { 1250, 550, 440, 0 }, grosor = 2, col = "#D2B98E" },
	{
		t = "grupo",
		r = { 1144, 564, 92, 92 },
		rot = -4,
		id = "Paso3_Sello",
		anim = "golpe",
		hijos = {
			{ t = "img", p = "sello_cera_s", r = { 0, 0, 92, 92 } },
			{ t = "txt", s = "3", r = { 32, 30, 28, 35 }, tam = 38, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#5A0E14", grosor = 3 },
		},
	},
	{ t = "txt", s = "Avanza", r = { 1248, 578, 124, 33 }, tam = 36, fuente = "titulo", col = "#3A2414", alin = "izq", id = "Paso3_Titulo" },
	{ t = "txt", s = "Cada ronda suma un paso más", r = { 1248, 621, 321, 31 }, tam = 23, fuente = "texto", col = "#6A4A2E", alin = "izq", id = "Paso3_Texto" },
	{ t = "icono", p = "ic_rayo", r = { 1636, 586, 52, 52 }, col = "#8A5A1A" },
	{ t = "txt", s = "Cada pad tiene su forma: se distinguen sin color", r = { 1192, 697, 437, 27 }, tam = 20, fuente = "texto", col = "#7A5432", alin = "centro" },
	{ t = "img", p = "pad_circulo_luz", r = { 1214, 732, 88, 88 }, id = "Leyenda_circulo" },
	{ t = "img", p = "pad_triangulo", r = { 1318, 732, 88, 88 }, id = "Leyenda_triangulo" },
	{ t = "img", p = "pad_cuadrado", r = { 1422, 732, 88, 88 }, id = "Leyenda_cuadrado" },
	{ t = "img", p = "pad_rombo", r = { 1526, 732, 88, 88 }, id = "Leyenda_rombo" },
	{
		t = "grupo",
		r = { 1592, 858, 196, 220 },
		rot = 5,
		id = "Mejor",
		anim = "balanceo",
		hijos = {
			{ t = "img", p = "etiqueta_grande", r = { 0, 0, 196, 220 } },
			{ t = "txt", s = "TU MEJOR", r = { 55, 94.4, 86, 20 }, tam = 16, fuente = "texto", col = "#7A5432", alin = "centro", id = "Mejor_Rotulo" },
			{ t = "txt", s = "12 rondas", r = { 24, 123.6, 148, 31 }, tam = 34, fuente = "titulo", col = "#3A2414", alin = "centro", id = "Mejor_Valor" },
		},
	},
	{ t = "img", p = "boton_halo", r = { 1044, 854, 590, 264 }, a = 0.4 },
	{ t = "img", p = "boton_primario", r = { 1104, 924, 470, 124 }, id = "Boton_Empezar", anim = "pop" },
	{ t = "icono", p = "ic_jugar", r = { 1214, 960, 46, 46 }, col = "#2A1D15" },
	{ t = "txt", s = "Empezar", r = { 1268.1, 962, 200, 55 }, tam = 52, fuente = "titulo", col = "#2A1D15", alin = "izq" },
	{ t = "img", p = "boton_disco", r = { 1784, 76, 100, 100 }, id = "Cerrar" },
	{ t = "icono", p = "ic_cerrar", r = { 1813, 105, 42, 42 }, col = "#F4E6CC" },
}
C.ComoJugar_Baldosas = {
	{ t = "img", p = "viga", r = { 0, 0, 1920, 56 } },
	{ t = "img", p = "foco", r = { 230, 70, 740, 925 }, a = 0.9 },
	{ t = "img", p = "rayos_heroe", r = { 180, 80, 840, 840 }, a = 0.4, rot = 8, anim = "girar" },
	{ t = "img", p = "tarima", r = { 190, 650, 820, 200 } },
	{ t = "img", p = "charco_luz", r = { 330, 660, 540, 120 }, a = 0.8 },
	{ t = "arte", p = "arte_baldosas", r = { 329, 300, 542, 430 }, id = "Arte_Juego", anim = "pop" },
	{ t = "img", p = "mota", r = { 659, 309, 14, 14 }, a = 1 },
	{ t = "img", p = "mota", r = { 680, 284, 24, 24 }, a = 0.5 },
	{ t = "img", p = "mota", r = { 445, 349, 24, 24 } },
	{ t = "img", p = "mota", r = { 626, 468, 24, 24 }, a = 0.7 },
	{ t = "img", p = "mota", r = { 428, 317, 14, 14 }, a = 1 },
	{ t = "img", p = "mota", r = { 754, 515, 24, 24 }, a = 0.5 },
	{ t = "img", p = "mota", r = { 472, 271, 10, 10 }, a = 0.9 },
	{ t = "img", p = "mota", r = { 660, 609, 24, 24 }, a = 0.7 },
	{ t = "img", p = "mota", r = { 532, 564, 24, 24 }, a = 0.7 },
	{ t = "img", p = "mota", r = { 842, 297, 14, 14 }, a = 0.6 },
	{ t = "img", p = "letrero_madera", r = { 320, -24, 560, 316 }, id = "Titulo_Cartel", anim = "caer" },
	{ t = "bmp", s = "Baldosas", r = { 441.7, 156.8, 316.5, 76.9 }, tam = 62, estilo = "oro", alin = "centro", id = "Titulo" },
	{ t = "linea", r = { 1160, 56, 20, 40 }, grosor = 4, col = "#C9A46A" },
	{ t = "linea", r = { 1640, 56, 20, 40 }, grosor = 4, col = "#C9A46A", inv = true },
	{ t = "img", p = "rollo", r = { 1070, 80, 680, 820 }, id = "Rollo", anim = "caer" },
	{ t = "txt", s = "CÓMO SE JUEGA", r = { 1321, 179, 178, 30 }, tam = 22, fuente = "texto", col = "#8A5A1A", alin = "centro", id = "Rotulo" },
	{ t = "txt", s = "Pisa solo las baldosas que brillan", r = { 1170, 224, 480, 38 }, tam = 34, fuente = "titulo", col = "#3A2414", alin = "centro", id = "Lema" },
	{
		t = "grupo",
		r = { 1144, 308, 92, 92 },
		rot = -8,
		id = "Paso1_Sello",
		anim = "golpe",
		hijos = {
			{ t = "img", p = "sello_cera_s", r = { 0, 0, 92, 92 } },
			{ t = "txt", s = "1", r = { 34, 30, 23, 35 }, tam = 38, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#5A0E14", grosor = 3 },
		},
	},
	{ t = "txt", s = "Mira", r = { 1248, 322, 84, 33 }, tam = 36, fuente = "titulo", col = "#3A2414", alin = "izq", id = "Paso1_Titulo" },
	{ t = "txt", s = "Se encienden con una estrella", r = { 1248, 366, 317, 25 }, tam = 23, fuente = "texto", col = "#6A4A2E", alin = "izq", id = "Paso1_Texto" },
	{ t = "icono", p = "ic_estrella", r = { 1636, 330, 52, 52 }, col = "#8A5A1A" },
	{ t = "linea", r = { 1250, 422, 440, 0 }, grosor = 2, col = "#D2B98E" },
	{
		t = "grupo",
		r = { 1144, 436, 92, 92 },
		rot = 6,
		id = "Paso2_Sello",
		anim = "golpe",
		hijos = {
			{ t = "img", p = "sello_cera_s", r = { 0, 0, 92, 92 } },
			{ t = "txt", s = "2", r = { 32, 30, 28, 35 }, tam = 38, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#5A0E14", grosor = 3 },
		},
	},
	{ t = "txt", s = "Pisa", r = { 1248, 450, 74, 33 }, tam = 36, fuente = "titulo", col = "#3A2414", alin = "izq", id = "Paso2_Titulo" },
	{ t = "txt", s = "Súbete antes de que se apaguen", r = { 1248, 493, 341, 31 }, tam = 23, fuente = "texto", col = "#6A4A2E", alin = "izq", id = "Paso2_Texto" },
	{ t = "icono", p = "ic_pie", r = { 1636, 458, 52, 52 }, col = "#8A5A1A" },
	{ t = "linea", r = { 1250, 550, 440, 0 }, grosor = 2, col = "#D2B98E" },
	{
		t = "grupo",
		r = { 1144, 564, 92, 92 },
		rot = -4,
		id = "Paso3_Sello",
		anim = "golpe",
		hijos = {
			{ t = "img", p = "sello_cera_s", r = { 0, 0, 92, 92 } },
			{ t = "txt", s = "3", r = { 32, 30, 28, 35 }, tam = 38, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#5A0E14", grosor = 3 },
		},
	},
	{ t = "txt", s = "Suma", r = { 1248, 578, 94, 33 }, tam = 36, fuente = "titulo", col = "#3A2414", alin = "izq", id = "Paso3_Titulo" },
	{ t = "txt", s = "Cada acierto da puntos y racha", r = { 1248, 622, 332, 31 }, tam = 23, fuente = "texto", col = "#6A4A2E", alin = "izq", id = "Paso3_Texto" },
	{ t = "icono", p = "ic_diana", r = { 1636, 586, 52, 52 }, col = "#8A5A1A" },
	{ t = "txt", s = "Encendida = estrella dorada · apagada = madera", r = { 1192, 697, 436, 27 }, tam = 20, fuente = "texto", col = "#7A5432", alin = "centro" },
	{ t = "img", p = "baldosa_luz", r = { 1270, 730, 92, 92 } },
	{ t = "img", p = "baldosa", r = { 1458, 730, 92, 92 } },
	{ t = "icono", p = "ic_check", r = { 1370, 760, 34, 34 }, col = "#5E9A4B" },
	{ t = "icono", p = "ic_cerrar", r = { 1558, 760, 30, 30 }, col = "#B8323A" },
	{
		t = "grupo",
		r = { 1592, 858, 196, 220 },
		rot = 5,
		id = "Mejor",
		anim = "balanceo",
		hijos = {
			{ t = "img", p = "etiqueta_grande", r = { 0, 0, 196, 220 } },
			{ t = "txt", s = "TU MEJOR", r = { 55, 94.4, 86, 20 }, tam = 16, fuente = "texto", col = "#7A5432", alin = "centro", id = "Mejor_Rotulo" },
			{ t = "txt", s = "1 380 pts", r = { 24, 122.6, 148, 40 }, tam = 36, fuente = "titulo", col = "#3A2414", alin = "centro", id = "Mejor_Valor" },
		},
	},
	{ t = "img", p = "boton_halo", r = { 1044, 854, 590, 264 }, a = 0.4 },
	{ t = "img", p = "boton_primario", r = { 1104, 924, 470, 124 }, id = "Boton_Empezar", anim = "pop" },
	{ t = "icono", p = "ic_jugar", r = { 1214, 960, 46, 46 }, col = "#2A1D15" },
	{ t = "txt", s = "Empezar", r = { 1268.1, 962, 200, 55 }, tam = 52, fuente = "titulo", col = "#2A1D15", alin = "izq" },
	{ t = "img", p = "boton_disco", r = { 1784, 76, 100, 100 }, id = "Cerrar" },
	{ t = "icono", p = "ic_cerrar", r = { 1813, 105, 42, 42 }, col = "#F4E6CC" },
}
C.ComoJugar_Laberinto = {
	{ t = "img", p = "viga", r = { 0, 0, 1920, 56 } },
	{ t = "img", p = "foco", r = { 230, 70, 740, 925 }, a = 0.9 },
	{ t = "img", p = "rayos_heroe", r = { 180, 80, 840, 840 }, a = 0.4, rot = 8, anim = "girar" },
	{ t = "img", p = "tarima", r = { 190, 650, 820, 200 } },
	{ t = "img", p = "charco_luz", r = { 330, 660, 540, 120 }, a = 0.8 },
	{ t = "arte", p = "arte_laberinto", r = { 338, 300, 524, 430 }, id = "Arte_Juego", anim = "pop" },
	{ t = "img", p = "mota", r = { 659, 309, 14, 14 }, a = 1 },
	{ t = "img", p = "mota", r = { 680, 284, 24, 24 }, a = 0.5 },
	{ t = "img", p = "mota", r = { 445, 349, 24, 24 } },
	{ t = "img", p = "mota", r = { 626, 468, 24, 24 }, a = 0.7 },
	{ t = "img", p = "mota", r = { 428, 317, 14, 14 }, a = 1 },
	{ t = "img", p = "mota", r = { 754, 515, 24, 24 }, a = 0.5 },
	{ t = "img", p = "mota", r = { 472, 271, 10, 10 }, a = 0.9 },
	{ t = "img", p = "mota", r = { 660, 609, 24, 24 }, a = 0.7 },
	{ t = "img", p = "mota", r = { 532, 564, 24, 24 }, a = 0.7 },
	{ t = "img", p = "mota", r = { 842, 297, 14, 14 }, a = 0.6 },
	{ t = "img", p = "letrero_madera", r = { 320, -24, 560, 316 }, id = "Titulo_Cartel", anim = "caer" },
	{ t = "bmp", s = "Laberinto", r = { 430.7, 156.8, 338.7, 76.9 }, tam = 62, estilo = "oro", alin = "centro", id = "Titulo" },
	{ t = "linea", r = { 1160, 56, 20, 40 }, grosor = 4, col = "#C9A46A" },
	{ t = "linea", r = { 1640, 56, 20, 40 }, grosor = 4, col = "#C9A46A", inv = true },
	{ t = "img", p = "rollo", r = { 1070, 80, 680, 820 }, id = "Rollo", anim = "caer" },
	{ t = "txt", s = "CÓMO SE JUEGA", r = { 1321, 179, 178, 30 }, tam = 22, fuente = "texto", col = "#8A5A1A", alin = "centro", id = "Rotulo" },
	{ t = "txt", s = "Encuentra la salida antes de que acabe el tiempo", r = { 1141, 226, 538, 32 }, tam = 26, fuente = "titulo", col = "#3A2414", alin = "centro", id = "Lema" },
	{
		t = "grupo",
		r = { 1144, 308, 92, 92 },
		rot = -8,
		id = "Paso1_Sello",
		anim = "golpe",
		hijos = {
			{ t = "img", p = "sello_cera_s", r = { 0, 0, 92, 92 } },
			{ t = "txt", s = "1", r = { 34, 30, 23, 35 }, tam = 38, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#5A0E14", grosor = 3 },
		},
	},
	{ t = "txt", s = "Explora", r = { 1248, 322, 127, 40 }, tam = 36, fuente = "titulo", col = "#3A2414", alin = "izq", id = "Paso1_Titulo" },
	{ t = "txt", s = "Recorre los pasillos de setos", r = { 1248, 366, 301, 30 }, tam = 23, fuente = "texto", col = "#6A4A2E", alin = "izq", id = "Paso1_Texto" },
	{ t = "icono", p = "ic_laberinto", r = { 1636, 330, 52, 52 }, col = "#8A5A1A" },
	{ t = "linea", r = { 1250, 422, 440, 0 }, grosor = 2, col = "#D2B98E" },
	{
		t = "grupo",
		r = { 1144, 436, 92, 92 },
		rot = 6,
		id = "Paso2_Sello",
		anim = "golpe",
		hijos = {
			{ t = "img", p = "sello_cera_s", r = { 0, 0, 92, 92 } },
			{ t = "txt", s = "2", r = { 32, 30, 28, 35 }, tam = 38, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#5A0E14", grosor = 3 },
		},
	},
	{ t = "txt", s = "Recuerda", r = { 1248, 450, 153, 33 }, tam = 36, fuente = "titulo", col = "#3A2414", alin = "izq", id = "Paso2_Titulo" },
	{ t = "txt", s = "Tu rastro brilla donde ya pasaste", r = { 1248, 494, 350, 31 }, tam = 23, fuente = "texto", col = "#6A4A2E", alin = "izq", id = "Paso2_Texto" },
	{ t = "icono", p = "ic_linea", r = { 1636, 458, 52, 52 }, col = "#8A5A1A" },
	{ t = "linea", r = { 1250, 550, 440, 0 }, grosor = 2, col = "#D2B98E" },
	{
		t = "grupo",
		r = { 1144, 564, 92, 92 },
		rot = -4,
		id = "Paso3_Sello",
		anim = "golpe",
		hijos = {
			{ t = "img", p = "sello_cera_s", r = { 0, 0, 92, 92 } },
			{ t = "txt", s = "3", r = { 32, 30, 28, 35 }, tam = 38, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#5A0E14", grosor = 3 },
		},
	},
	{ t = "txt", s = "Llega", r = { 1248, 578, 89, 40 }, tam = 36, fuente = "titulo", col = "#3A2414", alin = "izq", id = "Paso3_Titulo" },
	{ t = "txt", s = "Toca la bandera de salida", r = { 1248, 622, 273, 25 }, tam = 23, fuente = "texto", col = "#6A4A2E", alin = "izq", id = "Paso3_Texto" },
	{ t = "icono", p = "ic_salida", r = { 1636, 586, 52, 52 }, col = "#8A5A1A" },
	{ t = "txt", s = "El tiempo se ve en la barra de arriba", r = { 1243, 697, 334, 27 }, tam = 20, fuente = "texto", col = "#7A5432", alin = "centro" },
	{ t = "img", p = "barra_pista", r = { 1190, 748, 440, 48 } },
	{ t = "img", p = "barra_relleno", r = { 1199, 757, 261, 30 } },
	{ t = "icono", p = "ic_reloj", r = { 1144, 752, 40, 40 }, col = "#8A5A1A" },
	{
		t = "grupo",
		r = { 1592, 858, 196, 220 },
		rot = 5,
		id = "Mejor",
		anim = "balanceo",
		hijos = {
			{ t = "img", p = "etiqueta_grande", r = { 0, 0, 196, 220 } },
			{ t = "txt", s = "TU MEJOR", r = { 55, 94.4, 86, 20 }, tam = 16, fuente = "texto", col = "#7A5432", alin = "centro", id = "Mejor_Rotulo" },
			{ t = "txt", s = "0:48", r = { 53, 121.6, 89, 35 }, tam = 39, fuente = "titulo", col = "#3A2414", alin = "centro", id = "Mejor_Valor" },
		},
	},
	{ t = "img", p = "boton_halo", r = { 1044, 854, 590, 264 }, a = 0.4 },
	{ t = "img", p = "boton_primario", r = { 1104, 924, 470, 124 }, id = "Boton_Empezar", anim = "pop" },
	{ t = "icono", p = "ic_jugar", r = { 1214, 960, 46, 46 }, col = "#2A1D15" },
	{ t = "txt", s = "Empezar", r = { 1268.1, 962, 200, 55 }, tam = 52, fuente = "titulo", col = "#2A1D15", alin = "izq" },
	{ t = "img", p = "boton_disco", r = { 1784, 76, 100, 100 }, id = "Cerrar" },
	{ t = "icono", p = "ic_cerrar", r = { 1813, 105, 42, 42 }, col = "#F4E6CC" },
}
C.ComoJugar_Pesca = {
	{ t = "img", p = "viga", r = { 0, 0, 1920, 56 } },
	{ t = "img", p = "foco", r = { 230, 70, 740, 925 }, a = 0.9 },
	{ t = "img", p = "rayos_heroe", r = { 180, 80, 840, 840 }, a = 0.4, rot = 8, anim = "girar" },
	{ t = "img", p = "tarima", r = { 190, 650, 820, 200 } },
	{ t = "img", p = "charco_luz", r = { 330, 660, 540, 120 }, a = 0.8 },
	{ t = "arte", p = "arte_cana_pesca", r = { 348.5, 230, 523, 520 }, id = "Arte_Juego", anim = "pop" },
	{ t = "img", p = "mota", r = { 659, 309, 14, 14 }, a = 1 },
	{ t = "img", p = "mota", r = { 680, 284, 24, 24 }, a = 0.5 },
	{ t = "img", p = "mota", r = { 445, 349, 24, 24 } },
	{ t = "img", p = "mota", r = { 626, 468, 24, 24 }, a = 0.7 },
	{ t = "img", p = "mota", r = { 428, 317, 14, 14 }, a = 1 },
	{ t = "img", p = "mota", r = { 754, 515, 24, 24 }, a = 0.5 },
	{ t = "img", p = "mota", r = { 472, 271, 10, 10 }, a = 0.9 },
	{ t = "img", p = "mota", r = { 660, 609, 24, 24 }, a = 0.7 },
	{ t = "img", p = "mota", r = { 532, 564, 24, 24 }, a = 0.7 },
	{ t = "img", p = "mota", r = { 842, 297, 14, 14 }, a = 0.6 },
	{ t = "img", p = "letrero_madera", r = { 320, -24, 560, 316 }, id = "Titulo_Cartel", anim = "caer" },
	{ t = "bmp", s = "Pesca", r = { 505.6, 156.8, 188.7, 76.9 }, tam = 62, estilo = "oro", alin = "centro", id = "Titulo" },
	{ t = "linea", r = { 1160, 56, 20, 40 }, grosor = 4, col = "#C9A46A" },
	{ t = "linea", r = { 1640, 56, 20, 40 }, grosor = 4, col = "#C9A46A", inv = true },
	{ t = "img", p = "rollo", r = { 1070, 80, 680, 820 }, id = "Rollo", anim = "caer" },
	{ t = "txt", s = "CÓMO SE JUEGA", r = { 1321, 179, 178, 30 }, tam = 22, fuente = "texto", col = "#8A5A1A", alin = "centro", id = "Rotulo" },
	{ t = "txt", s = "Lanza, espera y recoge sin romper el hilo", r = { 1141, 224, 537, 37 }, tam = 31, fuente = "titulo", col = "#3A2414", alin = "centro", id = "Lema" },
	{
		t = "grupo",
		r = { 1144, 308, 92, 92 },
		rot = -8,
		id = "Paso1_Sello",
		anim = "golpe",
		hijos = {
			{ t = "img", p = "sello_cera_s", r = { 0, 0, 92, 92 } },
			{ t = "txt", s = "1", r = { 34, 30, 23, 35 }, tam = 38, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#5A0E14", grosor = 3 },
		},
	},
	{ t = "txt", s = "Lanza", r = { 1248, 322, 97, 33 }, tam = 36, fuente = "titulo", col = "#3A2414", alin = "izq", id = "Paso1_Titulo" },
	{ t = "txt", s = "Toca Lanzar para tirar el anzuelo", r = { 1248, 366, 356, 30 }, tam = 23, fuente = "texto", col = "#6A4A2E", alin = "izq", id = "Paso1_Texto" },
	{ t = "icono", p = "ic_cana_pescar", r = { 1636, 330, 52, 52 }, col = "#8A5A1A" },
	{ t = "linea", r = { 1250, 422, 440, 0 }, grosor = 2, col = "#D2B98E" },
	{
		t = "grupo",
		r = { 1144, 436, 92, 92 },
		rot = 6,
		id = "Paso2_Sello",
		anim = "golpe",
		hijos = {
			{ t = "img", p = "sello_cera_s", r = { 0, 0, 92, 92 } },
			{ t = "txt", s = "2", r = { 32, 30, 28, 35 }, tam = 38, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#5A0E14", grosor = 3 },
		},
	},
	{ t = "txt", s = "Espera", r = { 1248, 450, 113, 40 }, tam = 36, fuente = "titulo", col = "#3A2414", alin = "izq", id = "Paso2_Titulo" },
	{ t = "txt", s = "Cuando pique verás el sello ¡!", r = { 1248, 493, 308, 31 }, tam = 23, fuente = "texto", col = "#6A4A2E", alin = "izq", id = "Paso2_Texto" },
	{ t = "icono", p = "ic_anzuelo", r = { 1636, 458, 52, 52 }, col = "#8A5A1A" },
	{ t = "linea", r = { 1250, 550, 440, 0 }, grosor = 2, col = "#D2B98E" },
	{
		t = "grupo",
		r = { 1144, 564, 92, 92 },
		rot = -4,
		id = "Paso3_Sello",
		anim = "golpe",
		hijos = {
			{ t = "img", p = "sello_cera_s", r = { 0, 0, 92, 92 } },
			{ t = "txt", s = "3", r = { 32, 30, 28, 35 }, tam = 38, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#5A0E14", grosor = 3 },
		},
	},
	{ t = "txt", s = "Recoge", r = { 1248, 578, 117, 40 }, tam = 36, fuente = "titulo", col = "#3A2414", alin = "izq", id = "Paso3_Titulo" },
	{ t = "txt", s = "Mantén la aguja en la zona dorada", r = { 1248, 621, 366, 31 }, tam = 23, fuente = "texto", col = "#6A4A2E", alin = "izq", id = "Paso3_Texto" },
	{ t = "icono", p = "ic_tension", r = { 1636, 586, 52, 52 }, col = "#8A5A1A" },
	{ t = "txt", s = "Zona buena: dorada y rayada", r = { 1274, 698, 271, 27 }, tam = 20, fuente = "texto", col = "#7A5432", alin = "centro" },
	{ t = "img", p = "barra_pista", r = { 1180, 748, 460, 52 } },
	{ t = "img", p = "barra_zona", r = { 1330, 752, 170, 44 } },
	{ t = "img", p = "aguja", r = { 1394, 728, 30, 96 } },
	{
		t = "grupo",
		r = { 1592, 858, 196, 220 },
		rot = 5,
		id = "Mejor",
		anim = "balanceo",
		hijos = {
			{ t = "img", p = "etiqueta_grande", r = { 0, 0, 196, 220 } },
			{ t = "txt", s = "TU MEJOR", r = { 55, 94.4, 86, 20 }, tam = 16, fuente = "texto", col = "#7A5432", alin = "centro", id = "Mejor_Rotulo" },
			{ t = "txt", s = "5 peces", r = { 33, 121.6, 129, 43 }, tam = 39, fuente = "titulo", col = "#3A2414", alin = "centro", id = "Mejor_Valor" },
		},
	},
	{ t = "img", p = "boton_halo", r = { 1044, 854, 590, 264 }, a = 0.4 },
	{ t = "img", p = "boton_primario", r = { 1104, 924, 470, 124 }, id = "Boton_Empezar", anim = "pop" },
	{ t = "icono", p = "ic_jugar", r = { 1214, 960, 46, 46 }, col = "#2A1D15" },
	{ t = "txt", s = "Empezar", r = { 1268.1, 962, 200, 55 }, tam = 52, fuente = "titulo", col = "#2A1D15", alin = "izq" },
	{ t = "img", p = "boton_disco", r = { 1784, 76, 100, 100 }, id = "Cerrar" },
	{ t = "icono", p = "ic_cerrar", r = { 1813, 105, 42, 42 }, col = "#F4E6CC" },
}
C.Cuenta = {
	{ t = "img", p = "rayos_heroe", r = { 560, 140, 800, 800 }, a = 0.2, rot = 8, anim = "girar" },
	{ t = "img", p = "aro_cuenta", r = { 690, 270, 540, 540 }, id = "Aro", anim = "pop" },
	{ t = "bmp", s = "2", r = { 888.9, 398, 142.2, 309.9 }, tam = 250, estilo = "oro", alin = "centro", id = "Numero", anim = "golpe" },
	{ t = "img", p = "cinta_verde", r = { 760, 840, 400, 76 }, id = "Cinta" },
	{ t = "txt", s = "¡PREPÁRATE!", r = { 860, 856, 201, 45 }, tam = 34, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#14361A", grosor = 3 },
	{ t = "txt", s = "Baldosas · empieza en un momento", r = { 768, 936, 386, 30 }, tam = 24, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3, id = "Sub" },
}
C.EnJuego_Simon = {
	{
		t = "grupo",
		r = { 500, 18, 920, 160 },
		id = "Barra",
		anim = "caer",
		hijos = {
			{ t = "img", p = "tablon", r = { 0, 8, 920, 132 } },
			{ t = "img", p = "boton_disco", r = { -44, -14, 168, 168 }, id = "Insignia" },
			{ t = "icono", p = "ic_simon", r = { 4.7, 34.7, 70.6, 70.6 }, col = "#F4E6CC" },
			{ t = "img", p = "placa_peq", r = { 150, 26, 200, 96 } },
			{ t = "icono", p = "ic_bandera", r = { 174, 54, 40, 40 }, col = "#E2B04A" },
			{ t = "txt", s = "7", r = { 262, 51, 28, 37 }, tam = 40, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#1A0F08", grosor = 2, id = "Valor_Ronda" },
			{ t = "txt", s = "RONDA", r = { 247, 93, 59, 20 }, tam = 15, fuente = "texto", col = "#E2C48A", alin = "centro" },
			{ t = "img", p = "pad_circulo_luz", r = { 372, 46, 46, 46 }, id = "Pip_1" },
			{ t = "img", p = "pad_rombo_luz", r = { 422, 46, 46, 46 }, id = "Pip_2" },
			{ t = "img", p = "pad_triangulo_luz", r = { 472, 46, 46, 46 }, id = "Pip_3" },
			{ t = "img", p = "pad_cuadrado", r = { 522, 46, 46, 46 }, id = "Pip_4" },
			{ t = "img", p = "pad_circulo", r = { 572, 46, 46, 46 }, a = 0.5, id = "Pip_5" },
			{ t = "img", p = "pad_triangulo", r = { 622, 46, 46, 46 }, a = 0.5, id = "Pip_6" },
			{ t = "img", p = "pad_rombo", r = { 672, 46, 46, 46 }, a = 0.5, id = "Pip_7" },
			{ t = "img", p = "corazon", r = { 736, 48, 48, 48 }, id = "Vida_1" },
			{ t = "img", p = "corazon", r = { 790, 48, 48, 48 }, id = "Vida_2" },
			{ t = "img", p = "corazon_vacio", r = { 844, 48, 48, 48 }, id = "Vida_3" },
		},
	},
	{ t = "img", p = "boton_disco", r = { 1788, 34, 96, 96 }, id = "Boton_Salir" },
	{ t = "icono", p = "ic_salir", r = { 1815.8, 61.8, 40.3, 40.3 }, col = "#F4E6CC" },
	{ t = "txt", s = "Salir", r = { 1812, 136, 49, 23 }, tam = 19, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3 },
	{ t = "img", p = "cinta_verde", r = { 780, 210, 360, 70 }, id = "Turno" },
	{ t = "txt", s = "TU TURNO", r = { 886, 231, 148, 30 }, tam = 32, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#14361A", grosor = 3 },
	{ t = "txt", s = "Pisa los pads en el mismo orden", r = { 786, 300, 348, 30 }, tam = 24, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3, id = "Pista" },
}
C.EnJuego_Baldosas = {
	{
		t = "grupo",
		r = { 500, 18, 920, 160 },
		id = "Barra",
		anim = "caer",
		hijos = {
			{ t = "img", p = "tablon", r = { 0, 8, 920, 132 } },
			{ t = "img", p = "boton_disco", r = { -44, -14, 168, 168 }, id = "Insignia" },
			{ t = "icono", p = "ic_baldosas", r = { 4.7, 34.7, 70.6, 70.6 }, col = "#F4E6CC" },
			{ t = "img", p = "placa_peq", r = { 150, 26, 250, 96 } },
			{ t = "icono", p = "ic_diana", r = { 174, 54, 40, 40 }, col = "#E2B04A" },
			{ t = "txt", s = "1 240", r = { 250, 51, 102, 37 }, tam = 40, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#1A0F08", grosor = 2, id = "Valor_Puntos" },
			{ t = "txt", s = "PUNTOS", r = { 269, 93, 66, 19 }, tam = 15, fuente = "texto", col = "#E2C48A", alin = "centro" },
			{ t = "img", p = "placa_peq", r = { 420, 26, 220, 96 } },
			{ t = "icono", p = "ic_reloj", r = { 444, 54, 40, 40 }, col = "#E2B04A" },
			{ t = "txt", s = "0:42", r = { 511, 51, 90, 37 }, tam = 40, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#1A0F08", grosor = 2, id = "Valor_Tiempo" },
			{ t = "txt", s = "TIEMPO", r = { 525, 93, 63, 19 }, tam = 15, fuente = "texto", col = "#E2C48A", alin = "centro" },
			{
				t = "grupo",
				r = { 684, 28, 92, 92 },
				rot = -8,
				id = "Racha",
				anim = "golpe",
				hijos = {
					{ t = "img", p = "sello_cera_s", r = { 0, 0, 92, 92 } },
					{ t = "txt", s = "x3", r = { 21, 30, 49, 35 }, tam = 38, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#5A0E14", grosor = 3 },
				},
			},
			{ t = "txt", s = "racha", r = { 818, 64, 60, 22 }, tam = 20, fuente = "texto", col = "#E2C48A", alin = "izq" },
		},
	},
	{ t = "img", p = "boton_disco", r = { 1788, 34, 96, 96 }, id = "Boton_Salir" },
	{ t = "icono", p = "ic_salir", r = { 1815.8, 61.8, 40.3, 40.3 }, col = "#F4E6CC" },
	{ t = "txt", s = "Salir", r = { 1812, 136, 49, 23 }, tam = 19, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3 },
	{ t = "txt", s = "Pisa las baldosas con estrella", r = { 797, 215, 325, 26 }, tam = 24, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3, id = "Pista" },
}
C.EnJuego_Laberinto = {
	{
		t = "grupo",
		r = { 500, 18, 920, 160 },
		id = "Barra",
		anim = "caer",
		hijos = {
			{ t = "img", p = "tablon", r = { 0, 8, 920, 132 } },
			{ t = "img", p = "boton_disco", r = { -44, -14, 168, 168 }, id = "Insignia" },
			{ t = "icono", p = "ic_laberinto", r = { 4.7, 34.7, 70.6, 70.6 }, col = "#F4E6CC" },
			{ t = "img", p = "placa_peq", r = { 150, 26, 200, 96 } },
			{ t = "icono", p = "ic_reloj", r = { 174, 54, 40, 40 }, col = "#E2B04A" },
			{ t = "txt", s = "0:31", r = { 235, 51, 82, 37 }, tam = 40, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#1A0F08", grosor = 2, id = "Valor_Tiempo" },
			{ t = "txt", s = "QUEDA", r = { 247, 93, 59, 20 }, tam = 15, fuente = "texto", col = "#E2C48A", alin = "centro" },
			{ t = "img", p = "barra_pista", r = { 372, 50, 360, 48 }, id = "Tiempo" },
			{ t = "img", p = "barra_relleno", r = { 381, 59, 177, 30 }, id = "Tiempo_Relleno" },
			{ t = "icono", p = "ic_salida", r = { 752, 44, 56, 56 }, col = "#E2B04A" },
			{ t = "txt", s = "Salida", r = { 808, 63, 63, 23 }, tam = 20, fuente = "texto", col = "#E2C48A", alin = "izq" },
		},
	},
	{ t = "img", p = "boton_disco", r = { 1788, 34, 96, 96 }, id = "Boton_Salir" },
	{ t = "icono", p = "ic_salir", r = { 1815.8, 61.8, 40.3, 40.3 }, col = "#F4E6CC" },
	{ t = "txt", s = "Salir", r = { 1812, 136, 49, 23 }, tam = 19, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3 },
	{ t = "txt", s = "Busca la bandera de salida", r = { 811, 216, 297, 25 }, tam = 24, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3, id = "Pista" },
}
C.EnJuego_Pesca = {
	{
		t = "grupo",
		r = { 500, 18, 920, 160 },
		id = "Barra",
		anim = "caer",
		hijos = {
			{ t = "img", p = "tablon", r = { 0, 8, 920, 132 } },
			{ t = "img", p = "boton_disco", r = { -44, -14, 168, 168 }, id = "Insignia" },
			{ t = "icono", p = "ic_cana_pescar", r = { 4.7, 34.7, 70.6, 70.6 }, col = "#F4E6CC" },
			{ t = "img", p = "placa_peq", r = { 150, 26, 200, 96 } },
			{ t = "icono", p = "ic_pez", r = { 174, 54, 40, 40 }, col = "#E2B04A" },
			{ t = "txt", s = "2", r = { 261, 51, 29, 37 }, tam = 40, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#1A0F08", grosor = 2, id = "Valor_Peces" },
			{ t = "txt", s = "PECES", r = { 250, 93, 53, 19 }, tam = 15, fuente = "texto", col = "#E2C48A", alin = "centro" },
			{ t = "img", p = "placa_peq", r = { 370, 26, 220, 96 } },
			{ t = "icono", p = "ic_reloj", r = { 394, 54, 40, 40 }, col = "#E2B04A" },
			{ t = "txt", s = "1:15", r = { 470, 51, 73, 37 }, tam = 40, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#1A0F08", grosor = 2, id = "Valor_Tiempo" },
			{ t = "txt", s = "TIEMPO", r = { 475, 93, 63, 19 }, tam = 15, fuente = "texto", col = "#E2C48A", alin = "centro" },
			{ t = "icono", p = "ic_anzuelo", r = { 640, 46, 48, 48 }, col = "#C4AE90" },
			{ t = "txt", s = "Anzuelo listo", r = { 696, 60, 141, 25 }, tam = 22, fuente = "texto", col = "#F4E6CC", alin = "izq", id = "Estado" },
		},
	},
	{ t = "img", p = "boton_disco", r = { 1788, 34, 96, 96 }, id = "Boton_Salir" },
	{ t = "icono", p = "ic_salir", r = { 1815.8, 61.8, 40.3, 40.3 }, col = "#F4E6CC" },
	{ t = "txt", s = "Salir", r = { 1812, 136, 49, 23 }, tam = 19, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3 },
	{
		t = "grupo",
		r = { 470, 860, 980, 170 },
		id = "PanelTension",
		anim = "caer",
		hijos = {
			{ t = "img", p = "tablon", r = { 0, 0, 980, 170 } },
			{ t = "txt", s = "Flojo", r = { 56, 36, 52, 27 }, tam = 19, fuente = "texto", col = "#E2C48A", alin = "izq" },
			{ t = "txt", s = "Tenso", r = { 866, 37, 58, 22 }, tam = 19, fuente = "texto", col = "#E2C48A", alin = "der" },
			{ t = "txt", s = "Mantén la aguja en la zona dorada", r = { 323, 35, 335, 30 }, tam = 21, fuente = "texto", col = "#F4E6CC", alin = "centro", id = "Pista" },
			{ t = "img", p = "barra_pista", r = { 50, 76, 880, 60 }, id = "Tension" },
			{ t = "img", p = "barra_zona", r = { 430, 80, 230, 52 }, id = "Tension_Zona" },
			{ t = "img", p = "aguja", r = { 520, 50, 36, 112 }, id = "Tension_Aguja" },
		},
	},
	{ t = "img", p = "boton_disco", r = { 330, 864, 150, 150 }, id = "Captura" },
	{ t = "arte", p = "arte_pez", r = { 352, 906.5, 106, 67 } },
	{ t = "txt", s = "Captura 60 %", r = { 344, 1024, 122, 27 }, tam = 19, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3, id = "Captura_Valor" },
	{ t = "img", p = "boton_disco", r = { 1530, 820, 200, 200 }, id = "Boton_Recoger" },
	{ t = "icono", p = "ic_cana_pescar", r = { 1588, 878, 84, 84 }, col = "#F4E6CC" },
	{ t = "txt", s = "Mantén para recoger", r = { 1531, 1035, 198, 27 }, tam = 20, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3 },
}
C.Pesca_Pica = {
	{
		t = "grupo",
		r = { 500, 18, 920, 160 },
		id = "Barra",
		anim = "caer",
		hijos = {
			{ t = "img", p = "tablon", r = { 0, 8, 920, 132 } },
			{ t = "img", p = "boton_disco", r = { -44, -14, 168, 168 }, id = "Insignia" },
			{ t = "icono", p = "ic_cana_pescar", r = { 4.7, 34.7, 70.6, 70.6 }, col = "#F4E6CC" },
			{ t = "img", p = "placa_peq", r = { 150, 26, 200, 96 } },
			{ t = "icono", p = "ic_pez", r = { 174, 54, 40, 40 }, col = "#E2B04A" },
			{ t = "txt", s = "2", r = { 261, 51, 29, 37 }, tam = 40, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#1A0F08", grosor = 2, id = "Valor_Peces" },
			{ t = "txt", s = "PECES", r = { 250, 93, 53, 19 }, tam = 15, fuente = "texto", col = "#E2C48A", alin = "centro" },
			{ t = "img", p = "placa_peq", r = { 370, 26, 220, 96 } },
			{ t = "icono", p = "ic_reloj", r = { 394, 54, 40, 40 }, col = "#E2B04A" },
			{ t = "txt", s = "1:15", r = { 470, 51, 73, 37 }, tam = 40, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#1A0F08", grosor = 2, id = "Valor_Tiempo" },
			{ t = "txt", s = "TIEMPO", r = { 475, 93, 63, 19 }, tam = 15, fuente = "texto", col = "#E2C48A", alin = "centro" },
			{ t = "icono", p = "ic_anzuelo", r = { 640, 46, 48, 48 }, col = "#C4AE90" },
			{ t = "txt", s = "¡Picó!", r = { 696, 59, 61, 30 }, tam = 22, fuente = "texto", col = "#F6D58A", alin = "izq", id = "Estado" },
		},
	},
	{ t = "img", p = "boton_disco", r = { 1788, 34, 96, 96 }, id = "Boton_Salir" },
	{ t = "icono", p = "ic_salir", r = { 1815.8, 61.8, 40.3, 40.3 }, col = "#F4E6CC" },
	{ t = "txt", s = "Salir", r = { 1812, 136, 49, 23 }, tam = 19, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3 },
	{
		t = "grupo",
		r = { 830, 330, 260, 256 },
		rot = -6,
		id = "Sello_Pica",
		anim = "golpe",
		hijos = {
			{ t = "img", p = "sello_cera_l", r = { 0, 0, 260, 256 } },
			{ t = "bmp", s = "¡!", r = { 92.6, 62, 74.8, 148.8 }, tam = 120, estilo = "crema", alin = "centro" },
		},
	},
	{ t = "img", p = "cinta_roja", r = { 740, 600, 440, 76 }, id = "Cinta" },
	{ t = "txt", s = "¡PICÓ!", r = { 905, 615, 110, 48 }, tam = 36, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#4A0A10", grosor = 3 },
	{ t = "txt", s = "Toca Recoger ahora", r = { 840, 695, 241, 33 }, tam = 26, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3 },
	{ t = "img", p = "boton_disco_sel", r = { 1498, 788, 264, 264 }, id = "Boton_Recoger" },
	{ t = "icono", p = "ic_cana_pescar", r = { 1588, 878, 84, 84 }, col = "#F4E6CC" },
	{ t = "txt", s = "Recoger", r = { 1585, 1035, 90, 28 }, tam = 22, fuente = "texto", col = "#F6D58A", alin = "centro", borde = "#120C08", grosor = 3 },
}
C.Ganar = {
	{ t = "img", p = "foco", r = { 550, 0, 820, 1025 }, a = 0.9 },
	{ t = "img", p = "rayos_heroe", r = { 447.5, 164, 1025, 1025 }, a = 0.9, rot = 8, anim = "girar" },
	{ t = "img", p = "rayos_heroe", r = { 560, 60, 800, 800 }, a = 0.4, rot = 8, anim = "girar" },
	{ t = "arte", p = "arte_pedestal", r = { 655, 470, 610, 300 }, id = "Pedestal" },
	{ t = "arte", p = "arte_tablero_simon", r = { 727, 200, 466, 360 }, id = "Arte_Juego", anim = "pop" },
	{ t = "img", p = "destello", r = { 660, 240, 40, 40 }, a = 0.9 },
	{ t = "img", p = "destello", r = { 1240, 200, 34, 34 }, a = 0.9 },
	{ t = "img", p = "destello", r = { 1290, 420, 28, 28 }, a = 0.9 },
	{ t = "img", p = "destello", r = { 620, 470, 26, 26 }, a = 0.9 },
	{ t = "img", p = "cinta_oro", r = { 690, 664, 540, 92 }, id = "Cinta" },
	{ t = "txt", s = "¡GANASTE!", r = { 848, 690, 223, 50 }, tam = 46, fuente = "titulo", col = "#2A1D15", alin = "centro" },
	{ t = "txt", s = "Simón · llegaste a la ronda 12", r = { 774, 776, 372, 35 }, tam = 28, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3, id = "Resumen" },
	{ t = "img", p = "viga", r = { 0, 0, 1920, 56 } },
	{ t = "linea", r = { 470, 52, 0, 204 }, grosor = 3, col = "#C9A46A" },
	{ t = "linea", r = { 1450, 52, 0, 204 }, grosor = 3, col = "#C9A46A", id = "Mejor_Cuerda" },
	{
		t = "grupo",
		r = { 365, 250, 210, 235 },
		rot = -3,
		id = "Puntos",
		anim = "balanceo",
		hijos = {
			{ t = "img", p = "etiqueta_grande", r = { 0, 0, 210, 235 } },
			{ t = "txt", s = "RONDAS", r = { 68, 100.4, 74, 21 }, tam = 17, fuente = "texto", col = "#7A5432", alin = "centro", id = "Puntos_Rotulo" },
			{ t = "txt", s = "12", r = { 81, 129.1, 47, 38 }, tam = 42, fuente = "titulo", col = "#3A2414", alin = "centro", id = "Puntos_Valor" },
		},
	},
	{
		t = "grupo",
		r = { 1345, 250, 210, 235 },
		rot = 3,
		id = "Mejor",
		anim = "balanceo",
		hijos = {
			{ t = "img", p = "etiqueta_grande", r = { 0, 0, 210, 235 } },
			{ t = "txt", s = "TU MEJOR", r = { 60, 100.4, 91, 21 }, tam = 17, fuente = "texto", col = "#7A5432", alin = "centro", id = "Mejor_Rotulo" },
			{ t = "txt", s = "12", r = { 81, 129.1, 47, 38 }, tam = 42, fuente = "titulo", col = "#3A2414", alin = "centro", id = "Mejor_Valor" },
		},
	},
	{
		t = "grupo",
		r = { 1470, 400, 160, 156 },
		rot = 12,
		id = "Sello_Record",
		anim = "golpe",
		hijos = {
			{ t = "img", p = "sello_cera_m", r = { 0, 0, 160, 156 } },
			{ t = "txt", s = "NUEVO", r = { 29, 52, 102, 29 }, tam = 30, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#5A0E14", grosor = 2 },
			{ t = "txt", s = "RÉCORD", r = { 34, 83, 93, 30 }, tam = 24, fuente = "titulo", col = "#F6D58A", alin = "centro", borde = "#5A0E14", grosor = 2 },
		},
	},
	{ t = "linea", r = { 470, 490, 0, 40 }, grosor = 3, col = "#C9A46A" },
	{
		t = "grupo",
		r = { 375, 520, 190, 213 },
		rot = -2,
		id = "Premio",
		anim = "balanceo",
		hijos = {
			{ t = "img", p = "etiqueta_grande", r = { 0, 0, 190, 213 } },
			{ t = "txt", s = "PREMIO", r = { 62, 91.1, 66, 20 }, tam = 16, fuente = "texto", col = "#7A5432", alin = "centro", id = "Premio_Rotulo" },
			{ t = "img", p = "moneda_nota", r = { 43, 118, 32, 32 } },
			{ t = "txt", s = "+25", r = { 79.6, 117.2, 71, 35 }, tam = 38, fuente = "titulo", col = "#3A2414", alin = "izq", id = "Premio_Valor" },
			{ t = "txt", s = "notas", r = { 73, 159.3, 44, 18 }, tam = 14, fuente = "texto", col = "#8A6A44", alin = "centro" },
		},
	},
	{ t = "img", p = "boton_halo", r = { 660, 780, 600, 260 }, a = 0.4 },
	{ t = "img", p = "boton_primario", r = { 720, 850, 480, 120 }, id = "Boton_OtraVez", anim = "pop" },
	{ t = "icono", p = "ic_reintentar", r = { 840, 884, 45, 45 }, col = "#2A1D15" },
	{ t = "txt", s = "Otra vez", r = { 893.9, 887, 189, 45 }, tam = 50, fuente = "titulo", col = "#2A1D15", alin = "izq" },
	{ t = "img", p = "boton_secundario", r = { 820, 990, 280, 74 }, id = "Boton_Salir" },
	{ t = "icono", p = "ic_salir", r = { 910, 1010, 27, 27 }, col = "#E2B04A" },
	{ t = "txt", s = "Salir", r = { 945.7, 1012, 68, 29 }, tam = 30, fuente = "titulo", col = "#E2B04A", alin = "izq" },
}
C.Perder = {
	{ t = "img", p = "foco", r = { 610, 0, 700, 720 }, a = 0.5 },
	{ t = "arte", p = "arte_pedestal", r = { 655, 470, 610, 300 }, oscuro = 0.8, id = "Pedestal" },
	{ t = "arte", p = "arte_tablero_simon", r = { 727, 200, 466, 360 }, oscuro = 0.7, id = "Arte_Juego", anim = "pop" },
	{ t = "img", p = "cinta_morada", r = { 690, 664, 540, 92 }, id = "Cinta" },
	{ t = "txt", s = "¡CASI!", r = { 893, 690, 135, 50 }, tam = 46, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#2A0F44", grosor = 3 },
	{ t = "txt", s = "Simón · te faltó un paso en la ronda 6", r = { 724, 776, 473, 35 }, tam = 28, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3, id = "Resumen" },
	{ t = "img", p = "viga", r = { 0, 0, 1920, 56 } },
	{ t = "linea", r = { 470, 52, 0, 204 }, grosor = 3, col = "#C9A46A" },
	{ t = "linea", r = { 1450, 52, 0, 204 }, grosor = 3, col = "#C9A46A", id = "Mejor_Cuerda" },
	{
		t = "grupo",
		r = { 365, 250, 210, 235 },
		rot = -3,
		id = "Puntos",
		anim = "balanceo",
		hijos = {
			{ t = "img", p = "etiqueta_grande", r = { 0, 0, 210, 235 } },
			{ t = "txt", s = "RONDAS", r = { 68, 100.4, 74, 21 }, tam = 17, fuente = "texto", col = "#7A5432", alin = "centro", id = "Puntos_Rotulo" },
			{ t = "txt", s = "6", r = { 89, 129.1, 32, 38 }, tam = 42, fuente = "titulo", col = "#3A2414", alin = "centro", id = "Puntos_Valor" },
		},
	},
	{
		t = "grupo",
		r = { 1345, 250, 210, 235 },
		rot = 3,
		id = "Mejor",
		anim = "balanceo",
		hijos = {
			{ t = "img", p = "etiqueta_grande", r = { 0, 0, 210, 235 } },
			{ t = "txt", s = "TU MEJOR", r = { 60, 100.4, 91, 21 }, tam = 17, fuente = "texto", col = "#7A5432", alin = "centro", id = "Mejor_Rotulo" },
			{ t = "txt", s = "12", r = { 81, 129.1, 47, 38 }, tam = 42, fuente = "titulo", col = "#3A2414", alin = "centro", id = "Mejor_Valor" },
		},
	},
	{ t = "img", p = "boton_halo", r = { 660, 780, 600, 260 }, a = 0.4 },
	{ t = "img", p = "boton_primario", r = { 720, 850, 480, 120 }, id = "Boton_OtraVez", anim = "pop" },
	{ t = "icono", p = "ic_reintentar", r = { 816, 884, 45, 45 }, col = "#2A1D15" },
	{ t = "txt", s = "Reintentar", r = { 869.9, 887, 238, 45 }, tam = 50, fuente = "titulo", col = "#2A1D15", alin = "izq" },
	{ t = "img", p = "boton_secundario", r = { 820, 990, 280, 74 }, id = "Boton_Salir" },
	{ t = "icono", p = "ic_salir", r = { 910, 1010, 27, 27 }, col = "#E2B04A" },
	{ t = "txt", s = "Salir", r = { 945.7, 1012, 68, 29 }, tam = 30, fuente = "titulo", col = "#E2B04A", alin = "izq" },
}
C.Pica_Capa = {
	{
		t = "grupo",
		r = { 830, 330, 260, 256 },
		rot = -6,
		id = "Sello_Pica",
		anim = "golpe",
		hijos = {
			{ t = "img", p = "sello_cera_l", r = { 0, 0, 260, 256 } },
			{ t = "bmp", s = "¡!", r = { 92.6, 62, 74.8, 148.8 }, tam = 120, estilo = "crema", alin = "centro" },
		},
	},
	{ t = "img", p = "cinta_roja", r = { 740, 600, 440, 76 }, id = "Cinta" },
	{ t = "txt", s = "¡PICÓ!", r = { 905, 615, 110, 48 }, tam = 36, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#4A0A10", grosor = 3 },
	{ t = "txt", s = "Toca Recoger ahora", r = { 840, 695, 241, 33 }, tam = 26, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3 },
}
return C
