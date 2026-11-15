--[[
	AnimalesMenuV4Config  (ModuleScript)                                                  · Mixing Line · v4
	Menú de animal: una sección por especie (Caballo, Vaca, Oveja, Perro). Máx. 6 acciones; la principal es la única dorada.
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
	chip_tiempo = "rbxassetid://117818979520385", -- ui_png/chip_tiempo.png
	boton_disco_sel = "rbxassetid://128146155307672", -- ui_png/boton_disco_sel.png
	marco_retrato = "rbxassetid://138110168203952", -- ui_png/marco_retrato.png
	placa_nombre = "rbxassetid://87721814191988", -- ui_png/placa_nombre.png
	vineta_pulgar = "rbxassetid://71688186000062", -- ui_png/vineta_pulgar.png
	arco_laton = "rbxassetid://70434831365428", -- ui_png/arco_laton.png
	insignia_hecho = "rbxassetid://122115850561235", -- ui_png/insignia_hecho.png
	arte_caballo = "rbxassetid://89711458500381", -- arte/arte_caballo.png
	arte_cepillo = "rbxassetid://103350734166796", -- arte/arte_cepillo.png
	arte_cubo_leche = "rbxassetid://106157196682243", -- arte/arte_cubo_leche.png
	arte_cubo_pienso = "rbxassetid://122078234314862", -- arte/arte_cubo_pienso.png
	arte_farolillo = "rbxassetid://112406291588781", -- arte/arte_farolillo.png
	arte_mano = "rbxassetid://107537913147593", -- arte/arte_mano.png
	arte_oveja = "rbxassetid://114645160369457", -- arte/arte_oveja.png
	arte_pelota = "rbxassetid://126989165970189", -- arte/arte_pelota.png
	arte_perro = "rbxassetid://103271581616303", -- arte/arte_perro.png
	arte_silla_montar = "rbxassetid://103018973680155", -- arte/arte_silla_montar.png
	arte_tijeras = "rbxassetid://137919248359146", -- arte/arte_tijeras.png
	arte_vaca = "rbxassetid://95133157404563", -- arte/arte_vaca.png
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
	chip_tiempo = { tipo = "Slice", slice = Rect.new(24, 24, 184, 20), pad = 4, w = 208, h = 44 }, -- Chip de tiempo bajo la cinta
	boton_disco_sel = { tipo = "Fit", slice = nil, pad = 0, w = 300, h = 300 }, -- Disco de madera SELECCIONADO (halo dorado)
	marco_retrato = { tipo = "Fit", slice = nil, pad = 0, w = 332, h = 372 }, -- Marco en arco para retratos (diálogo, animales)
	placa_nombre = { tipo = "Slice", slice = Rect.new(30, 30, 334, 70), pad = 0, w = 364, h = 100 }, -- Placa de latón para nombres (texto oscuro)
	vineta_pulgar = { tipo = "Stretch", slice = nil, pad = 0, w = 512, h = 512 }, -- Sombra suave detrás del abanico de acciones (esquina inferior derecha)
	arco_laton = { tipo = "Fit", slice = nil, pad = 0, w = 760, h = 760 }, -- Riel de latón (arco de radio 345 centrado en la acción principal) que une las acciones
	insignia_hecho = { tipo = "Fit", slice = nil, pad = 0, w = 96, h = 96 }, -- Insignia verde con check: acción ya hecha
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
	Ejemplo = { especie = "Caballo", nombre = "Canela", esperas = { Cepillar = 42 }, hechas = {  } },
	Acciones = {
		Acariciar = { texto = "Acariciar", arte = "arte_mano" },
		Comer = { texto = "Dar de comer", arte = "arte_cubo_pienso" },
		Cepillar = { texto = "Cepillar", arte = "arte_cepillo" },
		Ordenar = { texto = "Ordeñar", arte = "arte_cubo_leche" },
		Esquilar = { texto = "Esquilar", arte = "arte_tijeras" },
		Traer = { texto = "Traer pelota", arte = "arte_pelota" },
		Montar = { texto = "Montar", arte = "arte_silla_montar" },
		Evento = { texto = "Farolillo", arte = "arte_farolillo" },
	},
	Animales = {
		Caballo = { arte = "arte_caballo", principal = "Montar", acciones = { "Acariciar", "Comer", "Cepillar", "Evento" } },
		Vaca = { arte = "arte_vaca", principal = "Ordenar", acciones = { "Acariciar", "Comer", "Cepillar" } },
		Oveja = { arte = "arte_oveja", principal = "Esquilar", acciones = { "Acariciar", "Comer", "Cepillar" } },
		Perro = { arte = "arte_perro", principal = "Traer", acciones = { "Acariciar", "Comer", "Cepillar", "Evento" } },
	},
	Arco = { centro = { 1712, 850 }, radio = 345, ang0 = 74, paso = 35, disco = 124, principal = 196 },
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
C.Caballo = {
	{ t = "img", p = "vineta_pulgar", r = { 1020, 320, 900, 760 }, a = 0.9, id = "Vineta" },
	{ t = "img", p = "arco_laton", r = { 1332, 470, 760, 760 }, a = 0.8, id = "Riel" },
	{ t = "img", p = "marco_retrato", r = { 1360, 66, 168, 188 }, id = "Retrato", anim = "caer" },
	{ t = "arte", p = "arte_caballo", r = { 1384.5, 103.6, 119, 124 }, id = "Retrato_Arte" },
	{ t = "img", p = "placa_nombre", r = { 1544, 110, 270, 82 }, id = "Placa" },
	{ t = "txt", s = "Canela", r = { 1617, 132, 124, 37 }, tam = 40, fuente = "titulo", col = "#2A1D15", alin = "centro", id = "Nombre" },
	{ t = "txt", s = "Caballo", r = { 1637, 204, 84, 24 }, tam = 22, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3, id = "Especie" },
	{ t = "img", p = "boton_disco", r = { 1830, 96, 72, 72 }, id = "Cerrar" },
	{ t = "icono", p = "ic_cerrar", r = { 1851, 117, 30, 30 }, col = "#F4E6CC" },
	{ t = "img", p = "boton_disco", r = { 1745, 456, 124, 124 }, id = "Accion_Acariciar", anim = "pop" },
	{ t = "arte", p = "arte_mano", r = { 1771, 471, 72, 89 }, id = "Arte_Acariciar" },
	{ t = "txt", s = "Acariciar", r = { 1759.1, 588, 96, 25 }, tam = 21, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3, id = "Texto_Acariciar" },
	{ t = "img", p = "boton_disco", r = { 1537, 461, 124, 124 }, id = "Accion_Comer", anim = "pop" },
	{ t = "arte", p = "arte_cubo_pienso", r = { 1564, 476, 70, 89 }, id = "Arte_Comer" },
	{ t = "txt", s = "Dar de comer", r = { 1532.7, 593, 134, 24 }, tam = 21, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3, id = "Texto_Comer" },
	{ t = "img", p = "boton_disco", r = { 1370, 585, 124, 124 }, id = "Accion_Cepillar", anim = "pop" },
	{ t = "arte", p = "arte_cepillo", r = { 1387.5, 612, 89, 65 }, oscuro = 0.5, id = "Arte_Cepillar" },
	{ t = "img", p = "chip_tiempo", r = { 1382, 625, 100, 44 }, id = "Espera_Cepillar" },
	{ t = "txt", s = "0:42", r = { 1404, 636, 57, 24 }, tam = 24, fuente = "titulo", col = "#F4E6CC", alin = "centro", id = "Tiempo_Cepillar" },
	{ t = "txt", s = "Cepillar", r = { 1391.9, 717, 83, 29 }, tam = 21, fuente = "texto", col = "#8C7864", alin = "centro", borde = "#120C08", grosor = 3, id = "Texto_Cepillar" },
	{ t = "img", p = "boton_disco", r = { 1305, 781, 124, 124 }, id = "Accion_Evento", anim = "pop" },
	{ t = "arte", p = "arte_farolillo", r = { 1343, 796, 48, 89 }, id = "Arte_Evento" },
	{ t = "img", p = "cinta_verde", r = { 1275, 907, 184, 44 }, id = "Texto_Evento" },
	{ t = "txt", s = "FAROLILLO", r = { 1313, 919, 109, 23 }, tam = 21, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#14361A", grosor = 3 },
	{ t = "txt", s = "Evento", r = { 1336.1, 957, 62, 20 }, tam = 17, fuente = "texto", col = "#5E9A4B", alin = "centro", borde = "#120C08", grosor = 3 },
	{ t = "img", p = "boton_halo", r = { 1564, 702, 296, 296 }, a = 0.5, anim = "latido" },
	{ t = "img", p = "boton_disco_sel", r = { 1591, 729, 243, 243 }, id = "Accion_Montar", anim = "pop" },
	{ t = "arte", p = "arte_silla_montar", r = { 1641.5, 785.6, 141, 121 }, id = "Arte_Montar" },
	{ t = "img", p = "cinta_oro", r = { 1594, 952, 236, 54 }, id = "Texto_Montar" },
	{ t = "txt", s = "MONTAR", r = { 1656, 967, 111, 26 }, tam = 26, fuente = "titulo", col = "#2A1D15", alin = "centro" },
}
C.Vaca = {
	{ t = "img", p = "vineta_pulgar", r = { 1020, 320, 900, 760 }, a = 0.9, id = "Vineta" },
	{ t = "img", p = "arco_laton", r = { 1332, 470, 760, 760 }, a = 0.8, id = "Riel" },
	{ t = "img", p = "marco_retrato", r = { 1360, 66, 168, 188 }, id = "Retrato", anim = "caer" },
	{ t = "arte", p = "arte_vaca", r = { 1377, 106.6, 134, 118 }, id = "Retrato_Arte" },
	{ t = "img", p = "placa_nombre", r = { 1544, 110, 270, 82 }, id = "Placa" },
	{ t = "txt", s = "Lunares", r = { 1607, 132, 143, 37 }, tam = 40, fuente = "titulo", col = "#2A1D15", alin = "centro", id = "Nombre" },
	{ t = "txt", s = "Vaca", r = { 1650, 205, 58, 23 }, tam = 22, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3, id = "Especie" },
	{ t = "img", p = "boton_disco", r = { 1830, 96, 72, 72 }, id = "Cerrar" },
	{ t = "icono", p = "ic_cerrar", r = { 1851, 117, 30, 30 }, col = "#F4E6CC" },
	{ t = "img", p = "boton_disco", r = { 1745, 456, 124, 124 }, id = "Accion_Acariciar", anim = "pop" },
	{ t = "arte", p = "arte_mano", r = { 1771, 471, 72, 89 }, id = "Arte_Acariciar" },
	{ t = "txt", s = "Acariciar", r = { 1759.1, 588, 96, 25 }, tam = 21, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3, id = "Texto_Acariciar" },
	{ t = "img", p = "boton_disco", r = { 1537, 461, 124, 124 }, id = "Accion_Comer", anim = "pop" },
	{ t = "arte", p = "arte_cubo_pienso", r = { 1564, 476, 70, 89 }, id = "Arte_Comer" },
	{ t = "txt", s = "Dar de comer", r = { 1532.7, 593, 134, 24 }, tam = 21, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3, id = "Texto_Comer" },
	{ t = "img", p = "boton_disco", r = { 1370, 585, 124, 124 }, id = "Accion_Cepillar", anim = "pop" },
	{ t = "arte", p = "arte_cepillo", r = { 1387.5, 612, 89, 65 }, id = "Arte_Cepillar" },
	{ t = "txt", s = "Cepillar", r = { 1391.9, 717, 83, 29 }, tam = 21, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3, id = "Texto_Cepillar" },
	{ t = "img", p = "boton_halo", r = { 1564, 702, 296, 296 }, a = 0.5, anim = "latido" },
	{ t = "img", p = "boton_disco_sel", r = { 1591, 729, 243, 243 }, id = "Accion_Ordenar", anim = "pop" },
	{ t = "arte", p = "arte_cubo_leche", r = { 1657.5, 775.6, 109, 141 }, id = "Arte_Ordenar" },
	{ t = "img", p = "cinta_oro", r = { 1594, 952, 236, 54 }, id = "Texto_Ordenar" },
	{ t = "txt", s = "ORDEÑAR", r = { 1652, 962, 120, 31 }, tam = 26, fuente = "titulo", col = "#2A1D15", alin = "centro" },
}
C.Oveja = {
	{ t = "img", p = "vineta_pulgar", r = { 1020, 320, 900, 760 }, a = 0.9, id = "Vineta" },
	{ t = "img", p = "arco_laton", r = { 1332, 470, 760, 760 }, a = 0.8, id = "Riel" },
	{ t = "img", p = "marco_retrato", r = { 1360, 66, 168, 188 }, id = "Retrato", anim = "caer" },
	{ t = "arte", p = "arte_oveja", r = { 1381, 103.6, 126, 124 }, id = "Retrato_Arte" },
	{ t = "img", p = "placa_nombre", r = { 1544, 110, 270, 82 }, id = "Placa" },
	{ t = "txt", s = "Nube", r = { 1631, 132, 96, 37 }, tam = 40, fuente = "titulo", col = "#2A1D15", alin = "centro", id = "Nombre" },
	{ t = "txt", s = "Oveja", r = { 1647, 204, 66, 29 }, tam = 22, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3, id = "Especie" },
	{ t = "img", p = "boton_disco", r = { 1830, 96, 72, 72 }, id = "Cerrar" },
	{ t = "icono", p = "ic_cerrar", r = { 1851, 117, 30, 30 }, col = "#F4E6CC" },
	{ t = "img", p = "boton_disco", r = { 1745, 456, 124, 124 }, id = "Accion_Acariciar", anim = "pop" },
	{ t = "arte", p = "arte_mano", r = { 1771, 471, 72, 89 }, id = "Arte_Acariciar" },
	{ t = "txt", s = "Acariciar", r = { 1759.1, 588, 96, 25 }, tam = 21, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3, id = "Texto_Acariciar" },
	{ t = "img", p = "boton_disco", r = { 1537, 461, 124, 124 }, id = "Accion_Comer", anim = "pop" },
	{ t = "arte", p = "arte_cubo_pienso", r = { 1564, 476, 70, 89 }, oscuro = 0.7, id = "Arte_Comer" },
	{ t = "img", p = "insignia_hecho", r = { 1618, 453, 52, 52 }, id = "Hecho_Comer", anim = "golpe" },
	{ t = "txt", s = "Dar de comer", r = { 1532.7, 593, 134, 24 }, tam = 21, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3, id = "Texto_Comer" },
	{ t = "img", p = "boton_disco", r = { 1370, 585, 124, 124 }, id = "Accion_Cepillar", anim = "pop" },
	{ t = "arte", p = "arte_cepillo", r = { 1387.5, 612, 89, 65 }, id = "Arte_Cepillar" },
	{ t = "txt", s = "Cepillar", r = { 1391.9, 717, 83, 29 }, tam = 21, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3, id = "Texto_Cepillar" },
	{ t = "img", p = "boton_halo", r = { 1564, 702, 296, 296 }, a = 0.5, anim = "latido" },
	{ t = "img", p = "boton_disco_sel", r = { 1591, 729, 243, 243 }, id = "Accion_Esquilar", anim = "pop" },
	{ t = "arte", p = "arte_tijeras", r = { 1668, 775.6, 88, 141 }, id = "Arte_Esquilar" },
	{ t = "img", p = "cinta_oro", r = { 1594, 952, 236, 54 }, id = "Texto_Esquilar" },
	{ t = "txt", s = "ESQUILAR", r = { 1650, 967, 124, 31 }, tam = 26, fuente = "titulo", col = "#2A1D15", alin = "centro" },
}
C.Perro = {
	{ t = "img", p = "vineta_pulgar", r = { 1020, 320, 900, 760 }, a = 0.9, id = "Vineta" },
	{ t = "img", p = "arco_laton", r = { 1332, 470, 760, 760 }, a = 0.8, id = "Riel" },
	{ t = "img", p = "marco_retrato", r = { 1360, 66, 168, 188 }, id = "Retrato", anim = "caer" },
	{ t = "arte", p = "arte_perro", r = { 1377, 107.1, 134, 117 }, id = "Retrato_Arte" },
	{ t = "img", p = "placa_nombre", r = { 1544, 110, 270, 82 }, id = "Placa" },
	{ t = "txt", s = "Toffee", r = { 1621, 132, 115, 37 }, tam = 40, fuente = "titulo", col = "#2A1D15", alin = "centro", id = "Nombre" },
	{ t = "txt", s = "Perro", r = { 1647, 205, 64, 23 }, tam = 22, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3, id = "Especie" },
	{ t = "img", p = "boton_disco", r = { 1830, 96, 72, 72 }, id = "Cerrar" },
	{ t = "icono", p = "ic_cerrar", r = { 1851, 117, 30, 30 }, col = "#F4E6CC" },
	{ t = "img", p = "boton_disco", r = { 1745, 456, 124, 124 }, id = "Accion_Acariciar", anim = "pop" },
	{ t = "arte", p = "arte_mano", r = { 1771, 471, 72, 89 }, id = "Arte_Acariciar" },
	{ t = "txt", s = "Acariciar", r = { 1759.1, 588, 96, 25 }, tam = 21, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3, id = "Texto_Acariciar" },
	{ t = "img", p = "boton_disco", r = { 1537, 461, 124, 124 }, id = "Accion_Comer", anim = "pop" },
	{ t = "arte", p = "arte_cubo_pienso", r = { 1564, 476, 70, 89 }, id = "Arte_Comer" },
	{ t = "txt", s = "Dar de comer", r = { 1532.7, 593, 134, 24 }, tam = 21, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3, id = "Texto_Comer" },
	{ t = "img", p = "boton_disco", r = { 1370, 585, 124, 124 }, id = "Accion_Cepillar", anim = "pop" },
	{ t = "arte", p = "arte_cepillo", r = { 1387.5, 612, 89, 65 }, id = "Arte_Cepillar" },
	{ t = "txt", s = "Cepillar", r = { 1391.9, 717, 83, 29 }, tam = 21, fuente = "texto", col = "#F4E6CC", alin = "centro", borde = "#120C08", grosor = 3, id = "Texto_Cepillar" },
	{ t = "img", p = "boton_disco", r = { 1305, 781, 124, 124 }, id = "Accion_Evento", anim = "pop" },
	{ t = "arte", p = "arte_farolillo", r = { 1343, 796, 48, 89 }, id = "Arte_Evento" },
	{ t = "img", p = "cinta_verde", r = { 1275, 907, 184, 44 }, id = "Texto_Evento" },
	{ t = "txt", s = "FAROLILLO", r = { 1313, 919, 109, 23 }, tam = 21, fuente = "titulo", col = "#F4E6CC", alin = "centro", borde = "#14361A", grosor = 3 },
	{ t = "txt", s = "Evento", r = { 1336.1, 957, 62, 20 }, tam = 17, fuente = "texto", col = "#5E9A4B", alin = "centro", borde = "#120C08", grosor = 3 },
	{ t = "img", p = "boton_halo", r = { 1564, 702, 296, 296 }, a = 0.5, anim = "latido" },
	{ t = "img", p = "boton_disco_sel", r = { 1591, 729, 243, 243 }, id = "Accion_Traer", anim = "pop" },
	{ t = "arte", p = "arte_pelota", r = { 1641.5, 776.6, 141, 139 }, id = "Arte_Traer" },
	{ t = "img", p = "cinta_oro", r = { 1594, 952, 236, 54 }, id = "Texto_Traer" },
	{ t = "txt", s = "TRAER PELOTA", r = { 1626, 967, 173, 26 }, tam = 26, fuente = "titulo", col = "#2A1D15", alin = "centro" },
}
C.Plantilla_Espera_Disco = {
	{ t = "img", p = "chip_tiempo", r = { 12, 40, 100, 44 }, id = "Espera" },
	{ t = "txt", s = "0:42", r = { 34, 51, 57, 24 }, tam = 24, fuente = "titulo", col = "#F4E6CC", alin = "centro", id = "Tiempo" },
}
C.Plantilla_Hecho_Disco = {
	{ t = "img", p = "insignia_hecho", r = { 81, -7, 52, 52 }, id = "Hecho", anim = "golpe" },
}
C.Plantilla_Espera_Principal = {
	{ t = "img", p = "chip_tiempo", r = { 48, 76, 100, 44 }, id = "Espera" },
	{ t = "txt", s = "0:42", r = { 70, 87, 57, 24 }, tam = 24, fuente = "titulo", col = "#F4E6CC", alin = "centro", id = "Tiempo" },
}
C.Plantilla_Hecho_Principal = {
	{ t = "img", p = "insignia_hecho", r = { 129, -11, 82, 82 }, id = "Hecho", anim = "golpe" },
}
return C
