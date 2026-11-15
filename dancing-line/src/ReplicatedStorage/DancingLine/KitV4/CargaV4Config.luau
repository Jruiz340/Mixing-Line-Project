--[[
	CargaV4Config  (ModuleScript)                                                  · Mixing Line · v4
	Pantalla de carga: Fondo (pantalla completa, Crop), Cargando (barra + cabeza de la línea) y Listo (botón ENTRAR).
	Generado desde los MISMOS números que dibujan los mockups. Se construye con Kit3 (KitV4/Kit3) + BitmapText.
	Reglas: datos reales (nada de precios, descuentos o temporizadores falsos), Robux = C.ROBUX, un solo botón dorado.
]]
local C = {}
C.VERSION = 4
C.DISENO = { W = 1920, H = 1080 }
C.ROBUX = utf8.char(0xE002)
C.Imagenes = {
	boton_halo = "rbxassetid://132521783776561", -- ui_png/boton_halo.png
	charco_luz = "rbxassetid://79116361987906", -- ui_png/charco_luz.png
	boton_primario = "rbxassetid://72141102415935", -- ui_png/boton_primario.png
	boton_primario_presionado = "rbxassetid://140001397593988", -- ui_png/boton_primario_presionado.png
	barra_pista = "rbxassetid://88956486164349", -- ui_png/barra_pista.png
	barra_relleno = "rbxassetid://123977041300510", -- ui_png/barra_relleno.png
	cabeza_linea = "rbxassetid://84119714587314", -- ui_png/cabeza_linea.png
	arte_fondo_campamento = "", -- arte/arte_fondo_campamento.jpg
	arte_logo = "", -- arte/arte_logo.png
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
	boton_halo = { tipo = "Fit", slice = nil, pad = 0, w = 360, h = 360 }, -- Halo cálido detrás del cofre
	charco_luz = { tipo = "Stretch", slice = nil, pad = 0, w = 600, h = 170 }, -- Charco de luz sobre el pedestal
	boton_primario = { tipo = "Slice", slice = Rect.new(44, 44, 388, 100), pad = 16, w = 432, h = 144 }, -- Compartida (sistema ui-juego)
	boton_primario_presionado = { tipo = "Slice", slice = Rect.new(44, 44, 388, 100), pad = 16, w = 432, h = 144 }, -- Compartida (sistema ui-juego)
	barra_pista = { tipo = "Slice", slice = Rect.new(40, 40, 408, 32), pad = 0, w = 448, h = 72 }, -- Pista de barra de progreso (madera con filo de latón)
	barra_relleno = { tipo = "Slice", slice = Rect.new(32, 32, 416, 24), pad = 0, w = 448, h = 56 }, -- Relleno de la barra (latón pulido). Ancho = progreso
	cabeza_linea = { tipo = "Fit", slice = nil, pad = 0, w = 96, h = 96 }, -- Cabeza brillante de la línea (punta del progreso)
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

C.Datos = { Ejemplo = { progreso = 0.6, paso = "Afinando instrumentos…" }, Icono = { ["1024"] = "icono/icono_juego_1024.png", ["512"] = "icono/icono_juego_512.png" } }   -- datos de EJEMPLO para los mockups: el cliente pone los reales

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
C.Cargando = {
	{ t = "img", p = "charco_luz", r = { 460, -80, 1000, 500 }, a = 0.3 },
	{ t = "arte", p = "arte_logo", r = { 602.5, 24, 715, 370 }, id = "Logo", anim = "caer" },
	{ t = "txt", s = "Afinando instrumentos…", r = { 556, 898, 275, 25 }, tam = 24, fuente = "texto", col = "#F4E6CC", alin = "izq", borde = "#120C08", grosor = 3, id = "Paso" },
	{ t = "txt", s = "64 %", r = { 1291, 896, 73, 29 }, tam = 30, fuente = "titulo", col = "#E2B04A", alin = "der", borde = "#120C08", grosor = 3, id = "Porcentaje" },
	{ t = "img", p = "barra_pista", r = { 560, 940, 800, 60 }, id = "Progreso" },
	{ t = "img", p = "barra_relleno", r = { 572, 952, 496, 36 }, id = "Progreso_Relleno" },
	{ t = "img", p = "cabeza_linea", r = { 1034, 936, 68, 68 }, id = "Cabeza", anim = "latido" },
	{
		t = "txt",
		s = "Toca las notas justo cuando la línea las cruza: «Perfecto» suma el doble.",
		r = { 612, 1033, 695, 30 },
		tam = 21,
		fuente = "texto",
		col = "#C4AE90",
		alin = "centro",
		borde = "#120C08",
		grosor = 3,
		id = "Consejo",
	},
}
C.Listo = {
	{ t = "img", p = "charco_luz", r = { 460, -80, 1000, 500 }, a = 0.3 },
	{ t = "arte", p = "arte_logo", r = { 602.5, 24, 715, 370 }, id = "Logo", anim = "caer" },
	{ t = "img", p = "boton_halo", r = { 670, 830, 580, 260 }, a = 0.4 },
	{ t = "img", p = "boton_primario", r = { 730, 900, 460, 120 }, id = "Boton_Entrar", anim = "pop" },
	{ t = "icono", p = "ic_jugar", r = { 863, 934, 45, 45 }, col = "#2A1D15" },
	{ t = "txt", s = "Entrar", r = { 916.5, 937, 144, 45 }, tam = 50, fuente = "titulo", col = "#2A1D15", alin = "izq" },
	{
		t = "txt",
		s = "Toca las notas justo cuando la línea las cruza: «Perfecto» suma el doble.",
		r = { 612, 1033, 695, 30 },
		tam = 21,
		fuente = "texto",
		col = "#C4AE90",
		alin = "centro",
		borde = "#120C08",
		grosor = 3,
		id = "Consejo",
	},
}
C.Fondo = {
	{ t = "arte", p = "arte_fondo_campamento", r = { -228, 0, 2376, 1080 }, id = "Fondo" },
}
return C
