--[[
	DialogosV4Config  (ModuleScript)                                                  · Mixing Line · v4
	Diálogos: Dialogo_Izq / Dialogo_Der / Dialogo_Linea (caja + retrato), Cine (franjas + subtítulo) y Capitulo (tarjeta).
	Generado desde los MISMOS números que dibujan los mockups. Se construye con Kit3 (KitV4/Kit3) + BitmapText.
	Reglas: datos reales (nada de precios, descuentos o temporizadores falsos), Robux = C.ROBUX, un solo botón dorado.
]]
local C = {}
C.VERSION = 4
C.DISENO = { W = 1920, H = 1080 }
C.ROBUX = utf8.char(0xE002)
C.Imagenes = {
	foco = "rbxassetid://96133228254304", -- ui_png/foco.png
	rayos_heroe = "rbxassetid://116696754454443", -- ui_png/rayos_heroe.png
	mota = "rbxassetid://106858271224259", -- ui_png/mota.png
	cinta_morada = "rbxassetid://96033969596476", -- ui_png/cinta_morada.png
	boton_fantasma = "rbxassetid://132766381718867", -- ui_png/boton_fantasma.png
	boton_fantasma_presionado = "rbxassetid://135943147918043", -- ui_png/boton_fantasma_presionado.png
	marco_retrato = "rbxassetid://138110168203952", -- ui_png/marco_retrato.png
	placa_nombre = "rbxassetid://87721814191988", -- ui_png/placa_nombre.png
	caja_dialogo = "rbxassetid://112334353101153", -- ui_png/caja_dialogo.png
	indicador_siguiente = "rbxassetid://107967464214480", -- ui_png/indicador_siguiente.png
	franja_cine = "rbxassetid://121899885026804", -- ui_png/franja_cine.png
	sombra_subtitulo = "rbxassetid://71509163409728", -- ui_png/sombra_subtitulo.png
	arte_retrato_coda = "rbxassetid://90568942416139", -- arte/arte_retrato_coda.png
	arte_retrato_coda_alegre = "rbxassetid://83160141053432", -- arte/arte_retrato_coda_alegre.png
	arte_retrato_linea = "rbxassetid://126632007998321", -- arte/arte_retrato_linea.png
	arte_retrato_linea_alegre = "rbxassetid://111798603659501", -- arte/arte_retrato_linea_alegre.png
	arte_retrato_lira = "rbxassetid://99545299897090", -- arte/arte_retrato_lira.png
	arte_retrato_lira_alegre = "rbxassetid://77703719427115", -- arte/arte_retrato_lira_alegre.png
	arte_sello_cera = "rbxassetid://93831953189088", -- arte/arte_sello_cera.png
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
	foco = { tipo = "Stretch", slice = nil, pad = 0, w = 700, h = 900 }, -- Cono de luz del escenario
	rayos_heroe = { tipo = "Fit", slice = nil, pad = 0, w = 1024, h = 1024 }, -- Rayos detrás del héroe (giran 60 s)
	mota = { tipo = "Fit", slice = nil, pad = 0, w = 48, h = 48 }, -- Partícula de polvo dorado
	cinta_morada = { tipo = "Slice", slice = Rect.new(52, 24, 236, 44), pad = 0, w = 288, h = 68 }, -- Cinta Premium (terciopelo morado)
	boton_fantasma = { tipo = "Slice", slice = Rect.new(38, 38, 394, 106), pad = 16, w = 432, h = 144 }, -- Botón fantasma (contorno). Acciones terciarias: Menú, Cerrar, Más tarde
	boton_fantasma_presionado = { tipo = "Slice", slice = Rect.new(38, 38, 394, 106), pad = 16, w = 432, h = 144 }, -- Fantasma presionado
	marco_retrato = { tipo = "Fit", slice = nil, pad = 0, w = 332, h = 372 }, -- Marco en arco para retratos (diálogo, animales)
	placa_nombre = { tipo = "Slice", slice = Rect.new(30, 30, 334, 70), pad = 0, w = 364, h = 100 }, -- Placa de latón para nombres (texto oscuro)
	caja_dialogo = { tipo = "Slice", slice = Rect.new(37, 37, 987, 198), pad = 0, w = 1024, h = 236 }, -- Caja de diálogo (pergamino enmarcado, ancho)
	indicador_siguiente = { tipo = "Fit", slice = nil, pad = 0, w = 72, h = 72 }, -- Flecha dorada 'siguiente' (rebota)
	franja_cine = { tipo = "Stretch", slice = nil, pad = 0, w = 64, h = 160 }, -- Barra negra de cine (arriba; abajo se gira 180°)
	sombra_subtitulo = { tipo = "Stretch", slice = nil, pad = 0, w = 600, h = 100 }, -- Sombra suave detrás de subtítulos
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
	Personajes = {
		coda = { nombre = "Coda", rol = "el director", retrato = "arte_retrato_coda", alegre = "arte_retrato_coda_alegre" },
		lira = { nombre = "Lira", rol = "la música", retrato = "arte_retrato_lira", alegre = "arte_retrato_lira_alegre" },
		linea = { nombre = "La Línea", rol = "tu guía", retrato = "arte_retrato_linea", alegre = "arte_retrato_linea_alegre" },
	},
	AreaTexto = { izq = { 480, 856, 1030, 132 }, der = { 400, 856, 1030, 132 } },
	Velocidad = 40,
	Ejemplo = { quien = "coda", texto = "¡Bienvenido a la orquesta! Cada nota que toques mantiene viva la línea. ¿Listo para tu primer ensayo?" },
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
C.Dialogo_Izq = {
	{ t = "img", p = "sombra_subtitulo", r = { 0, 660, 1920, 420 }, a = 0.8, id = "Sombra" },
	{ t = "img", p = "boton_fantasma", r = { 1700, 36, 184, 64 }, id = "Boton_Saltar" },
	{ t = "icono", p = "ic_saltar", r = { 1722, 52, 32, 32 }, col = "#F4E6CC" },
	{ t = "txt", s = "Saltar", r = { 1773, 56, 76, 25 }, tam = 24, fuente = "texto", col = "#F4E6CC", alin = "centro" },
	{ t = "img", p = "caja_dialogo", r = { 330, 802, 1260, 236 }, id = "Boton_Caja", anim = "deslizar" },
	{ t = "img", p = "marco_retrato", r = { 160, 724, 290, 324 }, id = "Retrato", anim = "pop" },
	{ t = "arte", p = "arte_retrato_coda", r = { 189, 845.1, 232, 177 }, id = "Retrato_Arte" },
	{ t = "img", p = "placa_nombre", r = { 480, 768, 300, 70 }, id = "Placa" },
	{ t = "txt", s = "Coda", r = { 589, 788, 82, 31 }, tam = 34, fuente = "titulo", col = "#2A1D15", alin = "centro", id = "Nombre" },
	{ t = "txt", s = "el director", r = { 792, 792, 99, 23 }, tam = 19, fuente = "texto", col = "#C4AE90", alin = "izq", borde = "#120C08", grosor = 3, id = "Rol" },
	{ t = "txt", s = "¡Bienvenido a la orquesta! Cada nota que toques mantiene viva la", r = { 476, 863, 888, 36 }, tam = 30, fuente = "texto", col = "#3A2414", alin = "izq", id = "Texto" },
	{ t = "img", p = "indicador_siguiente", r = { 1504, 964, 46, 46 }, id = "Siguiente", anim = "latido" },
}
C.Dialogo_Der = {
	{ t = "img", p = "sombra_subtitulo", r = { 0, 660, 1920, 420 }, a = 0.8, id = "Sombra" },
	{ t = "img", p = "boton_fantasma", r = { 1700, 36, 184, 64 }, id = "Boton_Saltar" },
	{ t = "icono", p = "ic_saltar", r = { 1722, 52, 32, 32 }, col = "#F4E6CC" },
	{ t = "txt", s = "Saltar", r = { 1773, 56, 76, 25 }, tam = 24, fuente = "texto", col = "#F4E6CC", alin = "centro" },
	{ t = "img", p = "caja_dialogo", r = { 330, 802, 1260, 236 }, id = "Boton_Caja", anim = "deslizar" },
	{ t = "img", p = "marco_retrato", r = { 1470, 724, 290, 324 }, id = "Retrato", anim = "pop" },
	{ t = "arte", p = "arte_retrato_lira_alegre", r = { 1499, 827.1, 232, 195 }, id = "Retrato_Arte" },
	{ t = "img", p = "placa_nombre", r = { 1140, 768, 300, 70 }, id = "Placa" },
	{ t = "txt", s = "Lira", r = { 1258, 787, 64, 32 }, tam = 34, fuente = "titulo", col = "#2A1D15", alin = "centro", id = "Nombre" },
	{ t = "txt", s = "la música", r = { 1040, 792, 89, 23 }, tam = 19, fuente = "texto", col = "#C4AE90", alin = "der", borde = "#120C08", grosor = 3, id = "Rol" },
	{ t = "txt", s = "Yo te marco el ritmo con mi lira. Si te pierdes, escucha el tambor: nunca se", r = { 395, 863, 1002, 36 }, tam = 30, fuente = "texto", col = "#3A2414", alin = "izq", id = "Texto" },
	{ t = "txt", s = "equivoca.", r = { 396, 907, 136, 36 }, tam = 30, fuente = "texto", col = "#3A2414", alin = "izq", id = "Texto_L2" },
	{ t = "img", p = "indicador_siguiente", r = { 370, 964, 46, 46 }, id = "Siguiente", anim = "latido" },
}
C.Dialogo_Linea = {
	{ t = "img", p = "sombra_subtitulo", r = { 0, 660, 1920, 420 }, a = 0.8, id = "Sombra" },
	{ t = "img", p = "boton_fantasma", r = { 1700, 36, 184, 64 }, id = "Boton_Saltar" },
	{ t = "icono", p = "ic_saltar", r = { 1722, 52, 32, 32 }, col = "#F4E6CC" },
	{ t = "txt", s = "Saltar", r = { 1773, 56, 76, 25 }, tam = 24, fuente = "texto", col = "#F4E6CC", alin = "centro" },
	{ t = "img", p = "caja_dialogo", r = { 330, 802, 1260, 236 }, id = "Boton_Caja", anim = "deslizar" },
	{ t = "img", p = "marco_retrato", r = { 160, 724, 290, 324 }, id = "Retrato", anim = "pop" },
	{ t = "arte", p = "arte_retrato_linea_alegre", r = { 189, 830, 232, 125 }, id = "Retrato_Arte" },
	{ t = "img", p = "placa_nombre", r = { 480, 768, 300, 70 }, id = "Placa" },
	{ t = "txt", s = "La Línea", r = { 568, 788, 124, 31 }, tam = 34, fuente = "titulo", col = "#2A1D15", alin = "centro", id = "Nombre" },
	{ t = "txt", s = "tu guía", r = { 792, 792, 68, 27 }, tam = 19, fuente = "texto", col = "#C4AE90", alin = "izq", borde = "#120C08", grosor = 3, id = "Rol" },
	{ t = "txt", s = "¡Hola! Soy la Línea. Sígueme y toca cada nota cuando yo pase por encima.", r = { 476, 863, 996, 37 }, tam = 30, fuente = "texto", col = "#3A2414", alin = "izq", id = "Texto" },
	{ t = "img", p = "indicador_siguiente", r = { 1504, 964, 46, 46 }, id = "Siguiente", anim = "latido" },
}
C.Cine = {
	{ t = "img", p = "franja_cine", r = { 0, 0, 1920, 130 }, id = "Franja_Arriba", anim = "deslizar" },
	{ t = "img", p = "franja_cine", r = { 0, 950, 1920, 130 }, id = "Franja_Abajo", anim = "deslizar" },
	{ t = "txt", s = "CODA", r = { 929, 976, 62, 22 }, tam = 20, fuente = "texto", col = "#E2B04A", alin = "centro", id = "Sub_Nombre" },
	{
		t = "txt",
		s = "Hace mucho, la música llenaba todo el valle…",
		r = { 631, 1012, 658, 36 },
		tam = 32,
		fuente = "texto",
		col = "#F4E6CC",
		alin = "centro",
		borde = "#000000",
		grosor = 3,
		id = "Subtitulo",
	},
	{ t = "img", p = "boton_fantasma", r = { 1700, 36, 184, 64 }, id = "Boton_Saltar" },
	{ t = "icono", p = "ic_saltar", r = { 1722, 52, 32, 32 }, col = "#F4E6CC" },
	{ t = "txt", s = "Saltar", r = { 1773, 56, 76, 25 }, tam = 24, fuente = "texto", col = "#F4E6CC", alin = "centro" },
}
C.Capitulo = {
	{ t = "img", p = "foco", r = { 510, 40, 900, 1125 }, a = 0.8 },
	{ t = "img", p = "rayos_heroe", r = { 397.5, 220, 1125, 1125 }, a = 0.8, rot = 8, anim = "girar" },
	{ t = "img", p = "mota", r = { 1372, 427, 18, 18 }, a = 0.5 },
	{ t = "img", p = "mota", r = { 836, 165, 10, 10 }, a = 0.8 },
	{ t = "img", p = "mota", r = { 579, 446, 10, 10 }, a = 0.6 },
	{ t = "img", p = "mota", r = { 554, 561, 24, 24 }, a = 1 },
	{ t = "img", p = "mota", r = { 1030, 429, 10, 10 }, a = 1 },
	{ t = "img", p = "mota", r = { 1012, 223, 10, 10 }, a = 0.7 },
	{ t = "img", p = "mota", r = { 1025, 557, 10, 10 }, a = 0.8 },
	{ t = "img", p = "mota", r = { 1035, 618, 10, 10 }, a = 0.7 },
	{ t = "img", p = "mota", r = { 1019, 602, 10, 10 }, a = 0.8 },
	{ t = "img", p = "mota", r = { 1215, 483, 24, 24 }, a = 1 },
	{ t = "img", p = "mota", r = { 775, 739, 18, 18 }, a = 0.8 },
	{ t = "img", p = "mota", r = { 575, 354, 14, 14 }, a = 0.8 },
	{ t = "img", p = "mota", r = { 1171, 344, 18, 18 }, a = 1 },
	{ t = "img", p = "mota", r = { 970, 248, 10, 10 }, a = 0.7 },
	{ t = "img", p = "mota", r = { 887, 870, 24, 24 }, a = 0.5 },
	{ t = "img", p = "mota", r = { 812, 393, 18, 18 }, a = 0.8 },
	{
		t = "grupo",
		r = { 845, 230, 230, 230 },
		rot = -8,
		id = "Sello",
		anim = "golpe",
		hijos = {
			{ t = "arte", p = "arte_sello_cera", r = { 0, 2, 230, 226 } },
			{ t = "txt", s = "I", r = { 90, 74, 49, 76 }, tam = 96, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#5A0E14", grosor = 3 },
		},
	},
	{ t = "img", p = "cinta_morada", r = { 760, 488, 400, 70 }, id = "Cinta" },
	{ t = "txt", s = "CAPÍTULO 1", r = { 875, 502, 170, 37 }, tam = 32, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#2A0F44", grosor = 3 },
	{ t = "bmp", s = "La línea despierta", r = { 492.8, 622.4, 934.3, 119 }, tam = 96, estilo = "oro", alin = "centro", id = "Titulo", anim = "caer" },
	{ t = "txt", s = "Coda necesita una nueva orquesta", r = { 723, 755, 473, 36 }, tam = 30, fuente = "texto", col = "#C4AE90", alin = "centro", borde = "#120C08", grosor = 3, id = "Sub" },
}
return C
