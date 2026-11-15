--[[
	IconosV4Config  (ModuleScript)                                                  · Mixing Line · v4
	Hojas de iconos: Hoja_Nuevos (referencia) e Iconos_Uso (discos con estados).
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
	velo = "rbxassetid://101567510830650", -- ui_png/velo.png
	viga = "rbxassetid://109003344396681", -- ui_png/viga.png
	boton_primario = "rbxassetid://72141102415935", -- ui_png/boton_primario.png
	boton_primario_presionado = "rbxassetid://140001397593988", -- ui_png/boton_primario_presionado.png
	boton_disco_sel = "rbxassetid://128146155307672", -- ui_png/boton_disco_sel.png
	tablon = "rbxassetid://90570722018092", -- ui_png/tablon.png
	letrero_madera = "rbxassetid://89142135941921", -- ui_png/letrero_madera.png
	chip_numero_cera = "rbxassetid://138183575257394", -- ui_png/chip_numero_cera.png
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
	velo = { tipo = "Stretch", slice = nil, pad = 0, w = 480, h = 270 }, -- Viñeta oscura a pantalla completa (sobre el mundo con BlurEffect)
	viga = { tipo = "Tile", slice = nil, pad = 0, w = 256, h = 56 }, -- Viga superior (Tile, TileSize 256x56) de la que cuelgan cartel y etiquetas
	boton_primario = { tipo = "Slice", slice = Rect.new(44, 44, 388, 100), pad = 16, w = 432, h = 144 }, -- Compartida (sistema ui-juego)
	boton_primario_presionado = { tipo = "Slice", slice = Rect.new(44, 44, 388, 100), pad = 16, w = 432, h = 144 }, -- Compartida (sistema ui-juego)
	boton_disco_sel = { tipo = "Fit", slice = nil, pad = 0, w = 300, h = 300 }, -- Disco de madera SELECCIONADO (halo dorado)
	tablon = { tipo = "Slice", slice = Rect.new(44, 44, 544, 124), pad = 0, w = 588, h = 168 }, -- Tablón (barra de pestañas, tarjeta de jugador)
	letrero_madera = { tipo = "Fit", slice = nil, pad = 0, w = 900, h = 509 }, -- Cartel de madera colgante en blanco (título de pantalla). El texto va con BitmapText
	chip_numero_cera = { tipo = "Fit", slice = nil, pad = 0, w = 88, h = 86 }, -- Chip de cera roja para números de aviso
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

C.Datos = { Nota = "ejemplo de uso; los iconos reales están en Icons.lua" }   -- datos de EJEMPLO para los mockups: el cliente pone los reales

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
C.Hoja_Nuevos = {
	{ t = "img", p = "viga", r = { 0, 0, 1920, 56 } },
	{ t = "img", p = "letrero_madera", r = { 680, -30, 560, 316 }, id = "Titulo_Cartel", anim = "caer" },
	{ t = "bmp", s = "Iconos nuevos", r = { 758.4, 157.9, 403.2, 62.3 }, tam = 50.3, estilo = "oro", alin = "centro", id = "Titulo" },
	{
		t = "txt",
		s = "52 nuevos con el mismo trazo y rejilla que los 53 de v3 · blanco 128×128, se tiñen en Roblox",
		r = { 552, 289, 817, 28 },
		tam = 20,
		fuente = "texto",
		col = "#C4AE90",
		alin = "centro",
	},
	{ t = "img", p = "tablon", r = { 80, 340, 865, 640 } },
	{ t = "img", p = "tablon", r = { 975, 340, 865, 640 } },
	{ t = "txt", s = "ANIMALES", r = { 116, 377, 95, 21 }, tam = 18, fuente = "texto", col = "#E2B04A", alin = "izq" },
	{ t = "linea", r = { 222.8, 387, 687.2, 0 }, grosor = 2, col = "#6A4A2E" },
	{ t = "icono", p = "ic_caballo", r = { 140.5, 414, 58, 58 }, col = "#F4E6CC", id = "ic_caballo" },
	{ t = "txt", s = "caballo", r = { 140.5, 477, 58, 20 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_vaca", r = { 239.5, 414, 58, 58 }, col = "#F4E6CC", id = "ic_vaca" },
	{ t = "txt", s = "vaca", r = { 248.5, 480, 41, 17 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_oveja", r = { 338.5, 414, 58, 58 }, col = "#F4E6CC", id = "ic_oveja" },
	{ t = "txt", s = "oveja", r = { 345.5, 477, 45, 23 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_gallina", r = { 437.5, 414, 58, 58 }, col = "#F4E6CC", id = "ic_gallina" },
	{ t = "txt", s = "gallina", r = { 439.5, 477, 54, 23 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_pez", r = { 536.5, 414, 58, 58 }, col = "#F4E6CC", id = "ic_pez" },
	{ t = "txt", s = "pez", r = { 549.5, 481, 32, 19 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_perro", r = { 635.5, 414, 58, 58 }, col = "#F4E6CC", id = "ic_perro" },
	{ t = "txt", s = "perro", r = { 641.5, 481, 46, 19 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "txt", s = "MINIJUEGOS", r = { 116, 527, 112, 20 }, tam = 18, fuente = "texto", col = "#E2B04A", alin = "izq" },
	{ t = "linea", r = { 239.5, 537, 670.5, 0 }, grosor = 2, col = "#6A4A2E" },
	{ t = "icono", p = "ic_simon", r = { 140.5, 564, 58, 58 }, col = "#F4E6CC", id = "ic_simon" },
	{ t = "txt", s = "simón", r = { 145.5, 626, 48, 21 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_baldosas", r = { 239.5, 564, 58, 58 }, col = "#F4E6CC", id = "ic_baldosas" },
	{ t = "txt", s = "baldosas", r = { 234.5, 627, 68, 20 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_laberinto", r = { 338.5, 564, 58, 58 }, col = "#F4E6CC", id = "ic_laberinto" },
	{ t = "txt", s = "laberinto", r = { 332.5, 627, 71, 20 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_cana_pescar", r = { 437.5, 564, 58, 58 }, col = "#F4E6CC", id = "ic_cana_pescar" },
	{ t = "txt", s = "caña pescar", r = { 421.5, 627, 91, 23 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_pie", r = { 536.5, 564, 58, 58 }, col = "#F4E6CC", id = "ic_pie" },
	{ t = "txt", s = "pie", r = { 551.5, 627, 29, 23 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_ojo", r = { 635.5, 564, 58, 58 }, col = "#F4E6CC", id = "ic_ojo" },
	{ t = "txt", s = "ojo", r = { 650.5, 627, 29, 23 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_diana", r = { 734.5, 564, 58, 58 }, col = "#F4E6CC", id = "ic_diana" },
	{ t = "txt", s = "diana", r = { 740.5, 627, 46, 20 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_anzuelo", r = { 833.5, 564, 58, 58 }, col = "#F4E6CC", id = "ic_anzuelo" },
	{ t = "txt", s = "anzuelo", r = { 831.5, 627, 63, 20 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_tension", r = { 140.5, 658, 58, 58 }, col = "#F4E6CC", id = "ic_tension" },
	{ t = "txt", s = "tension", r = { 140.5, 721, 58, 20 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_salida", r = { 239.5, 658, 58, 58 }, col = "#F4E6CC", id = "ic_salida" },
	{ t = "txt", s = "salida", r = { 244.5, 721, 49, 20 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "txt", s = "DIARIO Y RACHA", r = { 116, 770, 145, 22 }, tam = 18, fuente = "texto", col = "#E2B04A", alin = "izq" },
	{ t = "linea", r = { 271.4, 781, 218.6, 0 }, grosor = 2, col = "#6A4A2E" },
	{ t = "icono", p = "ic_calendario", r = { 137.5, 808, 58, 58 }, col = "#F4E6CC", id = "ic_calendario" },
	{ t = "txt", s = "calendario", r = { 126.5, 871, 81, 20 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_cofre_racha", r = { 230.5, 808, 58, 58 }, col = "#F4E6CC", id = "ic_cofre_racha" },
	{ t = "txt", s = "cofre racha", r = { 216.5, 871, 86, 20 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_racha", r = { 323.5, 808, 58, 58 }, col = "#F4E6CC", id = "ic_racha" },
	{ t = "txt", s = "racha", r = { 329.5, 871, 47, 20 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_desafio", r = { 416.5, 808, 58, 58 }, col = "#F4E6CC", id = "ic_desafio" },
	{ t = "txt", s = "desafio", r = { 416.5, 871, 58, 20 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "txt", s = "LOGROS", r = { 536, 771, 78, 21 }, tam = 18, fuente = "texto", col = "#E2B04A", alin = "izq" },
	{ t = "linea", r = { 625.6, 781, 284.4, 0 }, grosor = 2, col = "#6A4A2E" },
	{ t = "icono", p = "ic_medalla", r = { 557.5, 808, 58, 58 }, col = "#F4E6CC", id = "ic_medalla" },
	{ t = "txt", s = "medalla", r = { 555.5, 871, 63, 20 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_logro_nuevo", r = { 650.5, 808, 58, 58 }, col = "#F4E6CC", id = "ic_logro_nuevo" },
	{ t = "txt", s = "logro nuevo", r = { 635.5, 871, 88, 23 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_insignia", r = { 743.5, 808, 58, 58 }, col = "#F4E6CC", id = "ic_insignia" },
	{ t = "txt", s = "insignia", r = { 742.5, 871, 60, 23 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_titulo", r = { 836.5, 808, 58, 58 }, col = "#F4E6CC", id = "ic_titulo" },
	{ t = "txt", s = "titulo", r = { 842.5, 871, 46, 20 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "txt", s = "ACCIONES CON ANIMALES", r = { 1011, 377, 225, 21 }, tam = 18, fuente = "texto", col = "#E2B04A", alin = "izq" },
	{ t = "linea", r = { 1247.2, 387, 557.8, 0 }, grosor = 2, col = "#6A4A2E" },
	{ t = "icono", p = "ic_acariciar", r = { 1035.5, 414, 58, 58 }, col = "#F4E6CC", id = "ic_acariciar" },
	{ t = "txt", s = "acariciar", r = { 1030.5, 477, 69, 20 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_dar_comer", r = { 1134.5, 414, 58, 58 }, col = "#F4E6CC", id = "ic_dar_comer" },
	{ t = "txt", s = "dar comer", r = { 1125.5, 477, 78, 20 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_cepillar", r = { 1233.5, 414, 58, 58 }, col = "#F4E6CC", id = "ic_cepillar" },
	{ t = "txt", s = "cepillar", r = { 1233.5, 477, 60, 23 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_ordenar", r = { 1332.5, 414, 58, 58 }, col = "#F4E6CC", id = "ic_ordenar" },
	{ t = "txt", s = "ordenar", r = { 1330.5, 477, 63, 20 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_esquilar", r = { 1431.5, 414, 58, 58 }, col = "#F4E6CC", id = "ic_esquilar" },
	{ t = "txt", s = "esquilar", r = { 1429.5, 477, 63, 23 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_traer", r = { 1530.5, 414, 58, 58 }, col = "#F4E6CC", id = "ic_traer" },
	{ t = "txt", s = "traer", r = { 1538.5, 478, 43, 19 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_montar", r = { 1629.5, 414, 58, 58 }, col = "#F4E6CC", id = "ic_montar" },
	{ t = "txt", s = "montar", r = { 1629.5, 478, 58, 19 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_evento", r = { 1728.5, 414, 58, 58 }, col = "#F4E6CC", id = "ic_evento" },
	{ t = "txt", s = "evento", r = { 1730.5, 478, 55, 19 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "txt", s = "SISTEMA Y AJUSTES", r = { 1011, 526, 175, 22 }, tam = 18, fuente = "texto", col = "#E2B04A", alin = "izq" },
	{ t = "linea", r = { 1197.4, 537, 607.6, 0 }, grosor = 2, col = "#6A4A2E" },
	{ t = "icono", p = "ic_ajustes", r = { 1035.5, 564, 58, 58 }, col = "#F4E6CC", id = "ic_ajustes" },
	{ t = "txt", s = "ajustes", r = { 1036.5, 627, 56, 23 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_calibrar", r = { 1134.5, 564, 58, 58 }, col = "#F4E6CC", id = "ic_calibrar" },
	{ t = "txt", s = "calibrar", r = { 1132.5, 627, 62, 20 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_modo_oscuro", r = { 1233.5, 564, 58, 58 }, col = "#F4E6CC", id = "ic_modo_oscuro" },
	{ t = "txt", s = "modo oscuro", r = { 1215.5, 627, 95, 20 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_historia", r = { 1332.5, 564, 58, 58 }, col = "#F4E6CC", id = "ic_historia" },
	{ t = "txt", s = "historia", r = { 1331.5, 627, 60, 20 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_compartir_codigo", r = { 1431.5, 564, 58, 58 }, col = "#F4E6CC", id = "ic_compartir_codigo" },
	{ t = "txt", s = "compartir", r = { 1422.5, 627, 76, 23 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_importar", r = { 1530.5, 564, 58, 58 }, col = "#F4E6CC", id = "ic_importar" },
	{ t = "txt", s = "importar", r = { 1525.5, 627, 68, 23 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_exportar", r = { 1629.5, 564, 58, 58 }, col = "#F4E6CC", id = "ic_exportar" },
	{ t = "txt", s = "exportar", r = { 1624.5, 628, 68, 22 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_enviar", r = { 1728.5, 564, 58, 58 }, col = "#F4E6CC", id = "ic_enviar" },
	{ t = "txt", s = "enviar", r = { 1732.5, 627, 51, 20 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_pausa", r = { 1035.5, 658, 58, 58 }, col = "#F4E6CC", id = "ic_pausa" },
	{ t = "txt", s = "pausa", r = { 1040.5, 725, 49, 19 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_reintentar", r = { 1134.5, 658, 58, 58 }, col = "#F4E6CC", id = "ic_reintentar" },
	{ t = "txt", s = "reintentar", r = { 1124.5, 721, 78, 20 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_salir", r = { 1233.5, 658, 58, 58 }, col = "#F4E6CC", id = "ic_salir" },
	{ t = "txt", s = "salir", r = { 1243.5, 721, 38, 20 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_saltar", r = { 1332.5, 658, 58, 58 }, col = "#F4E6CC", id = "ic_saltar" },
	{ t = "txt", s = "saltar", r = { 1337.5, 721, 49, 20 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_silencio", r = { 1431.5, 658, 58, 58 }, col = "#F4E6CC", id = "ic_silencio" },
	{ t = "txt", s = "silencio", r = { 1430.5, 721, 60, 20 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_ayuda", r = { 1530.5, 658, 58, 58 }, col = "#F4E6CC", id = "ic_ayuda" },
	{ t = "txt", s = "ayuda", r = { 1534.5, 721, 50, 24 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_historial", r = { 1629.5, 658, 58, 58 }, col = "#F4E6CC", id = "ic_historial" },
	{ t = "txt", s = "historial", r = { 1626.5, 721, 64, 20 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_chat", r = { 1728.5, 658, 58, 58 }, col = "#F4E6CC", id = "ic_chat" },
	{ t = "txt", s = "chat", r = { 1738.5, 721, 39, 20 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "txt", s = "ESTADO", r = { 1011, 771, 75, 21 }, tam = 18, fuente = "texto", col = "#E2B04A", alin = "izq" },
	{ t = "linea", r = { 1096.5, 781, 708.5, 0 }, grosor = 2, col = "#6A4A2E" },
	{ t = "icono", p = "ic_corazon_vacio", r = { 1035.5, 808, 58, 58 }, col = "#F4E6CC", id = "ic_corazon_vacio" },
	{ t = "txt", s = "corazón vacío", r = { 1017.5, 872, 95, 18 }, tam = 14, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_corazon_mas", r = { 1134.5, 808, 58, 58 }, col = "#F4E6CC", id = "ic_corazon_mas" },
	{ t = "txt", s = "+ vida", r = { 1139.5, 871, 49, 20 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_candado_abierto", r = { 1233.5, 808, 58, 58 }, col = "#F4E6CC", id = "ic_candado_abierto" },
	{ t = "txt", s = "abierto", r = { 1233.5, 871, 58, 20 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
	{ t = "icono", p = "ic_oficial", r = { 1332.5, 808, 58, 58 }, col = "#F4E6CC", id = "ic_oficial" },
	{ t = "txt", s = "oficial", r = { 1336.5, 871, 50, 20 }, tam = 15, fuente = "texto", col = "#C4AE90", alin = "centro" },
}
C.Iconos_Uso = {
	{ t = "img", p = "viga", r = { 0, 0, 1920, 56 } },
	{ t = "img", p = "letrero_madera", r = { 700, -30, 520, 294 }, id = "Titulo_Cartel", anim = "caer" },
	{ t = "bmp", s = "Iconos en uso", r = { 772.8, 143, 374.4, 61.8 }, tam = 49.8, estilo = "oro", alin = "centro", id = "Titulo" },
	{ t = "img", p = "boton_disco", r = { 300, 340, 140, 140 }, id = "Disco_ajustes" },
	{ t = "icono", p = "ic_ajustes", r = { 340.6, 380.6, 58.8, 58.8 }, col = "#F4E6CC" },
	{ t = "txt", s = "Ajustes", r = { 332, 487, 76, 27 }, tam = 20, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3 },
	{ t = "img", p = "boton_disco", r = { 530, 340, 140, 140 }, id = "Disco_calibrar" },
	{ t = "icono", p = "ic_calibrar", r = { 570.6, 380.6, 58.8, 58.8 }, col = "#F4E6CC" },
	{ t = "txt", s = "Calibrar", r = { 559, 487, 82, 23 }, tam = 20, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3 },
	{ t = "img", p = "boton_disco", r = { 760, 340, 140, 140 }, id = "Disco_modo_oscuro" },
	{ t = "icono", p = "ic_modo_oscuro", r = { 800.6, 380.6, 58.8, 58.8 }, col = "#F4E6CC" },
	{ t = "txt", s = "Modo oscuro", r = { 768, 488, 124, 22 }, tam = 20, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3 },
	{ t = "img", p = "boton_disco", r = { 990, 340, 140, 140 }, id = "Disco_historia" },
	{ t = "icono", p = "ic_historia", r = { 1030.6, 380.6, 58.8, 58.8 }, col = "#F4E6CC" },
	{ t = "txt", s = "Historia", r = { 1020, 487, 79, 23 }, tam = 20, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3 },
	{ t = "img", p = "boton_disco", r = { 1220, 340, 140, 140 }, id = "Disco_compartir_codigo" },
	{ t = "icono", p = "ic_compartir_codigo", r = { 1260.6, 380.6, 58.8, 58.8 }, col = "#F4E6CC" },
	{ t = "txt", s = "Compartir", r = { 1240, 487, 101, 27 }, tam = 20, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3 },
	{ t = "img", p = "boton_disco", r = { 1450, 340, 140, 140 }, id = "Disco_importar" },
	{ t = "icono", p = "ic_importar", r = { 1490.6, 380.6, 58.8, 58.8 }, col = "#F4E6CC" },
	{ t = "txt", s = "Importar", r = { 1476, 488, 88, 26 }, tam = 20, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3 },
	{ t = "txt", s = "ESTADOS", r = { 918, 581, 84, 21 }, tam = 18, fuente = "texto", col = "#E2B04A", alin = "centro" },
	{ t = "img", p = "boton_disco", r = { 520, 640, 140, 140 }, id = "E1" },
	{ t = "icono", p = "ic_cofre_racha", r = { 560.6, 680.6, 58.8, 58.8 }, col = "#F4E6CC" },
	{ t = "txt", s = "Normal", r = { 553, 788, 75, 22 }, tam = 20, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3 },
	{ t = "img", p = "boton_disco_sel", r = { 718, 604, 184, 184 }, id = "E2" },
	{ t = "icono", p = "ic_cofre_racha", r = { 780.6, 666.6, 58.8, 58.8 }, col = "#E2B04A" },
	{ t = "txt", s = "Seleccionado", r = { 746, 773, 128, 23 }, tam = 20, fuente = "texto", col = "#E2B04A", alin = "centro", borde = "#120C08", grosor = 3 },
	{ t = "img", p = "boton_disco", r = { 1040, 640, 140, 140 }, id = "E3" },
	{ t = "icono", p = "ic_candado", r = { 1080.6, 680.6, 58.8, 58.8 }, col = "#8C7864" },
	{ t = "txt", s = "Bloqueado", r = { 1058, 788, 105, 26 }, tam = 20, fuente = "texto", col = "#8C7864", alin = "centro", borde = "#120C08", grosor = 3 },
	{ t = "img", p = "boton_disco", r = { 1260, 640, 140, 140 } },
	{ t = "icono", p = "ic_acariciar", r = { 1300, 680, 60, 60 }, col = "#F4E6CC" },
	{ t = "img", p = "chip_numero_cera", r = { 1360, 630, 52, 52 } },
	{ t = "txt", s = "2", r = { 1375, 644, 22, 26 }, tam = 26, fuente = "titulo", col = "#F4E6CC", alin = "centro" },
	{ t = "txt", s = "Con aviso", r = { 1282, 787, 96, 23 }, tam = 20, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3 },
	{ t = "img", p = "boton_halo", r = { 675, 830, 570, 256 }, a = 0.4 },
	{ t = "img", p = "boton_primario", r = { 735, 900, 450, 116 }, id = "Boton_Enviar", anim = "pop" },
	{ t = "icono", p = "ic_enviar", r = { 866, 933, 43, 43 }, col = "#2A1D15" },
	{ t = "txt", s = "Enviar", r = { 917.5, 935, 140, 43 }, tam = 48, fuente = "titulo", col = "#2A1D15", alin = "izq" },
}
return C
