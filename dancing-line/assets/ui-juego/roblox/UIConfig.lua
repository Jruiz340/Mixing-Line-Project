--!nonstrict
-- UIConfig (ModuleScript) · GENERADO por scripts/make_luau.py. Fuente única: scripts/pantallas.py (igual que los mockups).
-- Lienzo de diseño 1920x1080. Cada elemento: n=nombre, t=tipo, a=ancla ('L' izquierda, 'C' centro, 'R' derecha, 'FULL' ancho completo),
-- r={x,y,ancho,alto} en px de diseño, udim={x,y,ancho,alto} = UDim2.fromScale de referencia para pantalla 16:9.
-- UIKit escala con k = min(altoPantalla/1080, anchoPantalla/1440) y ancla por bordes, así funciona en 16:9, 19.5:9 y 22:9.
local C = {}
C.HIT_MIN = 132 -- px de diseño = 44 pt en un celular de 360 pt de alto
C.ZONA_ROBLOX = {0, 0, 640, 150} -- arriba-izquierda: nada clicable
C.CONTENIDO = {288, 208, 1344, 632} -- área con scroll dentro del panel (Editor)

-- 1) IDs: sube ui_png/ e iconos/ y pega 'rbxassetid://...'. La foto de nivel ('ref_vista_nivel.png') es solo ejemplo.
C.ASSETS = {
	panel_principal = "", -- ui_png/panel_principal.png
	hud_panel = "", -- ui_png/hud_panel.png
	hud_pildora = "", -- ui_png/hud_pildora.png
	tarjeta = "", -- ui_png/tarjeta.png
	tarjeta_seleccionada = "", -- ui_png/tarjeta_seleccionada.png
	tarjeta_punteada = "", -- ui_png/tarjeta_punteada.png
	pozo = "", -- ui_png/pozo.png
	tarjeta_dato = "", -- ui_png/tarjeta_dato.png
	fila_lista = "", -- ui_png/fila_lista.png
	fila_lista_presionado = "", -- ui_png/fila_lista_presionado.png
	menu_flotante = "", -- ui_png/menu_flotante.png
	boton_primario = "", -- ui_png/boton_primario.png
	boton_primario_presionado = "", -- ui_png/boton_primario_presionado.png
	boton_primario_desactivado = "", -- ui_png/boton_primario_desactivado.png
	boton_secundario = "", -- ui_png/boton_secundario.png
	boton_secundario_presionado = "", -- ui_png/boton_secundario_presionado.png
	boton_secundario_desactivado = "", -- ui_png/boton_secundario_desactivado.png
	boton_destructivo = "", -- ui_png/boton_destructivo.png
	boton_destructivo_presionado = "", -- ui_png/boton_destructivo_presionado.png
	boton_destructivo_desactivado = "", -- ui_png/boton_destructivo_desactivado.png
	boton_fantasma = "", -- ui_png/boton_fantasma.png
	boton_fantasma_presionado = "", -- ui_png/boton_fantasma_presionado.png
	boton_fantasma_desactivado = "", -- ui_png/boton_fantasma_desactivado.png
	boton_icono = "", -- ui_png/boton_icono.png
	boton_icono_presionado = "", -- ui_png/boton_icono_presionado.png
	boton_circular = "", -- ui_png/boton_circular.png
	boton_circular_presionado = "", -- ui_png/boton_circular_presionado.png
	barra_pestanas = "", -- ui_png/barra_pestanas.png
	pestana_seleccionada = "", -- ui_png/pestana_seleccionada.png
	pestana_presionada = "", -- ui_png/pestana_presionada.png
	indicador_pestana = "", -- ui_png/indicador_pestana.png
	toggle_pista_off = "", -- ui_png/toggle_pista_off.png
	toggle_pista_on = "", -- ui_png/toggle_pista_on.png
	toggle_perilla = "", -- ui_png/toggle_perilla.png
	slider_pista = "", -- ui_png/slider_pista.png
	progreso_pista = "", -- ui_png/progreso_pista.png
	slider_relleno = "", -- ui_png/slider_relleno.png
	progreso_relleno = "", -- ui_png/progreso_relleno.png
	progreso_relleno_verde = "", -- ui_png/progreso_relleno_verde.png
	slider_perilla = "", -- ui_png/slider_perilla.png
	campo_texto = "", -- ui_png/campo_texto.png
	campo_texto_enfocado = "", -- ui_png/campo_texto_enfocado.png
	insignia_rango_1 = "", -- ui_png/insignia_rango_1.png
	insignia_rango_n = "", -- ui_png/insignia_rango_n.png
	insignia_rango_2 = "", -- ui_png/insignia_rango_2.png
	insignia_rango_3 = "", -- ui_png/insignia_rango_3.png
	chip_neutro = "", -- ui_png/chip_neutro.png
	chip_exito = "", -- ui_png/chip_exito.png
	chip_oro = "", -- ui_png/chip_oro.png
	chip_oro_lleno = "", -- ui_png/chip_oro_lleno.png
	marco_icono = "", -- ui_png/marco_icono.png
	avatar_aro = "", -- ui_png/avatar_aro.png
	avatar_vacio = "", -- ui_png/avatar_vacio.png
	separador = "", -- ui_png/separador.png
	slot_robux = "", -- ui_png/slot_robux.png
	fondo_menu = "", -- ui_png/fondo_menu.png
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
	["ref_vista_nivel.png"] = "", -- ejemplos/ref_vista_nivel.png (cámbiala por la imagen de cada nivel)
}
C.ROBUX_ICONO = "" -- id del ícono OFICIAL de Robux (no incluido). Vacío = glifo "\u{E002}"
C.ROBUX_GLIFO = "\u{E002}"

-- 2) Piezas: tamaño PNG, pad de sombra (px), ScaleType y SliceCenter
C.PIEZAS = {
	panel_principal = { tamano = Vector2.new(1488, 768), pad = 24, scaleType = "Slice", slice = Rect.new(60, 60, 1428, 708) },
	hud_panel = { tamano = Vector2.new(480, 672), pad = 16, scaleType = "Slice", slice = Rect.new(42, 42, 438, 630) },
	hud_pildora = { tamano = Vector2.new(352, 104), pad = 16, scaleType = "Slice", slice = Rect.new(54, 51, 298, 53) },
	tarjeta = { tamano = Vector2.new(408, 248), pad = 4, scaleType = "Slice", slice = Rect.new(22, 22, 386, 226) },
	tarjeta_seleccionada = { tamano = Vector2.new(408, 248), pad = 4, scaleType = "Slice", slice = Rect.new(22, 22, 386, 226) },
	tarjeta_punteada = { tamano = Vector2.new(408, 248), pad = 4, scaleType = "Slice", slice = Rect.new(22, 22, 386, 226) },
	pozo = { tamano = Vector2.new(408, 248), pad = 4, scaleType = "Slice", slice = Rect.new(22, 22, 386, 226) },
	tarjeta_dato = { tamano = Vector2.new(304, 120), pad = 4, scaleType = "Slice", slice = Rect.new(22, 22, 282, 98) },
	fila_lista = { tamano = Vector2.new(1368, 112), pad = 4, scaleType = "Slice", slice = Rect.new(22, 22, 1346, 90) },
	fila_lista_presionado = { tamano = Vector2.new(1368, 112), pad = 4, scaleType = "Slice", slice = Rect.new(22, 22, 1346, 90) },
	menu_flotante = { tamano = Vector2.new(392, 312), pad = 16, scaleType = "Slice", slice = Rect.new(34, 34, 358, 278) },
	boton_primario = { tamano = Vector2.new(432, 144), pad = 16, scaleType = "Slice", slice = Rect.new(44, 44, 388, 100) },
	boton_primario_presionado = { tamano = Vector2.new(432, 144), pad = 16, scaleType = "Slice", slice = Rect.new(44, 44, 388, 100) },
	boton_primario_desactivado = { tamano = Vector2.new(432, 144), pad = 16, scaleType = "Slice", slice = Rect.new(44, 44, 388, 100) },
	boton_secundario = { tamano = Vector2.new(432, 144), pad = 16, scaleType = "Slice", slice = Rect.new(44, 44, 388, 100) },
	boton_secundario_presionado = { tamano = Vector2.new(432, 144), pad = 16, scaleType = "Slice", slice = Rect.new(44, 44, 388, 100) },
	boton_secundario_desactivado = { tamano = Vector2.new(432, 144), pad = 16, scaleType = "Slice", slice = Rect.new(44, 44, 388, 100) },
	boton_destructivo = { tamano = Vector2.new(432, 144), pad = 16, scaleType = "Slice", slice = Rect.new(44, 44, 388, 100) },
	boton_destructivo_presionado = { tamano = Vector2.new(432, 144), pad = 16, scaleType = "Slice", slice = Rect.new(44, 44, 388, 100) },
	boton_destructivo_desactivado = { tamano = Vector2.new(432, 144), pad = 16, scaleType = "Slice", slice = Rect.new(44, 44, 388, 100) },
	boton_fantasma = { tamano = Vector2.new(432, 144), pad = 16, scaleType = "Slice", slice = Rect.new(38, 38, 394, 106) },
	boton_fantasma_presionado = { tamano = Vector2.new(432, 144), pad = 16, scaleType = "Slice", slice = Rect.new(38, 38, 394, 106) },
	boton_fantasma_desactivado = { tamano = Vector2.new(432, 144), pad = 16, scaleType = "Slice", slice = Rect.new(38, 38, 394, 106) },
	boton_icono = { tamano = Vector2.new(160, 160), pad = 16, scaleType = "Slice", slice = Rect.new(42, 42, 118, 118) },
	boton_icono_presionado = { tamano = Vector2.new(160, 160), pad = 16, scaleType = "Slice", slice = Rect.new(42, 42, 118, 118) },
	boton_circular = { tamano = Vector2.new(96, 96), pad = 16, scaleType = "Slice", slice = Rect.new(47, 47, 49, 49) },
	boton_circular_presionado = { tamano = Vector2.new(96, 96), pad = 16, scaleType = "Slice", slice = Rect.new(47, 47, 49, 49) },
	barra_pestanas = { tamano = Vector2.new(992, 160), pad = 16, scaleType = "Slice", slice = Rect.new(50, 50, 942, 110) },
	pestana_seleccionada = { tamano = Vector2.new(184, 112), pad = 4, scaleType = "Slice", slice = Rect.new(30, 30, 154, 82) },
	pestana_presionada = { tamano = Vector2.new(184, 112), pad = 4, scaleType = "Slice", slice = Rect.new(30, 30, 154, 82) },
	indicador_pestana = { tamano = Vector2.new(48, 6), pad = 0, scaleType = "Slice", slice = Rect.new(5, 2, 43, 4) },
	toggle_pista_off = { tamano = Vector2.new(104, 64), pad = 4, scaleType = "Slice", slice = Rect.new(34, 31, 70, 33) },
	toggle_pista_on = { tamano = Vector2.new(104, 64), pad = 4, scaleType = "Slice", slice = Rect.new(34, 31, 70, 33) },
	toggle_perilla = { tamano = Vector2.new(56, 56), pad = 6, scaleType = "Fit" },
	slider_pista = { tamano = Vector2.new(400, 16), pad = 0, scaleType = "Slice", slice = Rect.new(10, 7, 390, 9) },
	progreso_pista = { tamano = Vector2.new(400, 16), pad = 0, scaleType = "Slice", slice = Rect.new(10, 7, 390, 9) },
	slider_relleno = { tamano = Vector2.new(400, 16), pad = 0, scaleType = "Slice", slice = Rect.new(10, 7, 390, 9) },
	progreso_relleno = { tamano = Vector2.new(400, 16), pad = 0, scaleType = "Slice", slice = Rect.new(10, 7, 390, 9) },
	progreso_relleno_verde = { tamano = Vector2.new(400, 16), pad = 0, scaleType = "Slice", slice = Rect.new(10, 7, 390, 9) },
	slider_perilla = { tamano = Vector2.new(52, 52), pad = 6, scaleType = "Fit" },
	campo_texto = { tamano = Vector2.new(648, 96), pad = 4, scaleType = "Slice", slice = Rect.new(22, 22, 626, 74) },
	campo_texto_enfocado = { tamano = Vector2.new(648, 96), pad = 4, scaleType = "Slice", slice = Rect.new(22, 22, 626, 74) },
	insignia_rango_1 = { tamano = Vector2.new(80, 80), pad = 4, scaleType = "Slice", slice = Rect.new(22, 22, 58, 58) },
	insignia_rango_n = { tamano = Vector2.new(80, 80), pad = 4, scaleType = "Slice", slice = Rect.new(22, 22, 58, 58) },
	insignia_rango_2 = { tamano = Vector2.new(80, 80), pad = 4, scaleType = "Slice", slice = Rect.new(22, 22, 58, 58) },
	insignia_rango_3 = { tamano = Vector2.new(80, 80), pad = 4, scaleType = "Slice", slice = Rect.new(22, 22, 58, 58) },
	chip_neutro = { tamano = Vector2.new(124, 44), pad = 2, scaleType = "Slice", slice = Rect.new(24, 21, 100, 23) },
	chip_exito = { tamano = Vector2.new(124, 44), pad = 2, scaleType = "Slice", slice = Rect.new(24, 21, 100, 23) },
	chip_oro = { tamano = Vector2.new(124, 44), pad = 2, scaleType = "Slice", slice = Rect.new(24, 21, 100, 23) },
	chip_oro_lleno = { tamano = Vector2.new(124, 44), pad = 2, scaleType = "Slice", slice = Rect.new(24, 21, 100, 23) },
	marco_icono = { tamano = Vector2.new(92, 92), pad = 2, scaleType = "Slice", slice = Rect.new(24, 24, 68, 68) },
	avatar_aro = { tamano = Vector2.new(104, 104), pad = 0, scaleType = "Fit" },
	avatar_vacio = { tamano = Vector2.new(256, 256), pad = 0, scaleType = "Fit" },
	separador = { tamano = Vector2.new(400, 2), pad = 0, scaleType = "Stretch" },
	slot_robux = { tamano = Vector2.new(40, 40), pad = 0, scaleType = "Fit" },
	fondo_menu = { tamano = Vector2.new(1920, 1080), pad = 0, scaleType = "Crop" },
}

-- 3) Tokens del sistema de diseño
C.COLORES = {
	fondo = Color3.fromRGB(20, 14, 10), -- #140E0A · Fondo de menús (más profundo)
	superficie_1 = Color3.fromRGB(42, 29, 21), -- #2A1D15 · Panel principal
	superficie_2 = Color3.fromRGB(54, 38, 28), -- #36261C · Tarjetas, filas
	superficie_3 = Color3.fromRGB(70, 50, 42), -- #46322A · Elevado / presionado / campos
	hud = Color3.fromRGB(26, 18, 13), -- #1A120D · HUD sobre el mundo (82 % opaco)
	linea = Color3.fromRGB(90, 68, 52), -- #5A4434 · Bordes y divisores sutiles
	texto_1 = Color3.fromRGB(244, 230, 204), -- #F4E6CC · Texto principal
	texto_2 = Color3.fromRGB(196, 174, 144), -- #C4AE90 · Texto secundario
	texto_3 = Color3.fromRGB(140, 120, 100), -- #8C7864 · Texto terciario / desactivado
	oro = Color3.fromRGB(226, 176, 74), -- #E2B04A · ACENTO 1: acción principal, moneda, selección
	oro_oscuro = Color3.fromRGB(168, 122, 34), -- #A87A22 · Labio inferior del botón dorado
	oro_claro = Color3.fromRGB(246, 213, 138), -- #F6D58A · Brillo del oro
	verde = Color3.fromRGB(94, 154, 75), -- #5E9A4B · ACENTO 2: éxito, tuyo, activado
	verde_oscuro = Color3.fromRGB(60, 106, 48), -- #3C6A30 · Labio del verde
	rojo = Color3.fromRGB(208, 87, 74), -- #D0574A · Solo acciones destructivas (Borrar)
	rojo_oscuro = Color3.fromRGB(142, 47, 36), -- #8E2F24 · Labio del rojo
	oscuro = Color3.fromRGB(42, 29, 21), -- texto sobre oro
}
-- Tipografía: títulos FredokaOne, texto BuilderSans (fuentes de Roblox). tamano = px de diseño a 1080
C.TIPOS = {
	display = { tamano = 56, linea = 64, familia = "titulo" }, -- Bold · Título de pantalla / nombre de nivel
	h1 = { tamano = 40, linea = 48, familia = "titulo" }, -- Bold · Título de panel
	h2 = { tamano = 32, linea = 40, familia = "titulo" }, -- SemiBold · Título de tarjeta / valores grandes
	h3 = { tamano = 26, linea = 32, familia = "titulo" }, -- SemiBold · Nombre en fila, botón
	cuerpo = { tamano = 24, linea = 32, familia = "texto" }, -- Medium · Texto normal
	pie = { tamano = 20, linea = 24, familia = "texto" }, -- Medium · Ayudas, fechas, créditos
	etiqueta = { tamano = 18, linea = 24, familia = "etiqueta" }, -- Bold · ETIQUETA DE SECCIÓN (mayúsculas)
}
C.FUENTES = {
	titulo = Font.new("rbxasset://fonts/families/FredokaOne.json"),
	texto = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Medium),
	etiqueta = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold),
}
C.ESPACIO = {4, 8, 16, 24, 32, 48, 64} -- rejilla de 8 px
C.RADIOS = {chico = 12, medio = 16, grande = 24, pildora = 999}

-- 4) Pantallas (datos de ejemplo del jugador). Claude cambia textos por datos reales vía refs[nombre].
C.PANTALLAS = {
	hud = {
		{n = "Pista", t = "img", a = "C", r = {700, 32, 520, 64}, piece = "hud_pildora", udim = {0.3646, 0.0296, 0.2708, 0.0593}},
		{n = "PistaTexto", t = "txt", a = "C", r = {700, 32, 520, 64}, text = "Explora el parque o toca JUGAR", style = "cuerpo", color = "texto_1", align = "c", udim = {0.3646, 0.0296, 0.2708, 0.0593}},
		{n = "Jugador", t = "img", a = "L", r = {32, 168, 448, 120}, piece = "hud_panel", udim = {0.0167, 0.1556, 0.2333, 0.1111}},
		{n = "Avatar", t = "avatar", a = "L", r = {52, 188, 80, 80}, udim = {0.0271, 0.1741, 0.0417, 0.0741}},
		{n = "Nombre", t = "txt", a = "L", r = {152, 190, 310, 36}, text = "Atheus", style = "h2", color = "texto_1", align = "l", udim = {0.0792, 0.1759, 0.1615, 0.0333}},
		{n = "TituloJugador", t = "txt", a = "L", r = {152, 230, 310, 28}, text = "PERFECCIONISTA", style = "etiqueta", color = "oro", align = "l", udim = {0.0792, 0.213, 0.1615, 0.0259}},
		{n = "Notas", t = "img", a = "L", r = {32, 304, 288, 64}, piece = "hud_pildora", udim = {0.0167, 0.2815, 0.15, 0.0593}},
		{n = "NotasIcono", t = "ico", a = "L", r = {52, 320, 32, 32}, icon = "nota", tint = "oro", udim = {0.0271, 0.2963, 0.0167, 0.0296}},
		{n = "NotasValor", t = "txt", a = "L", r = {96, 304, 150, 64}, text = "13 267", style = "h3", color = "texto_1", align = "l", udim = {0.05, 0.2815, 0.0781, 0.0593}},
		{n = "NotasMas", t = "btn", a = "L", r = {256, 312, 48, 48}, piece = "chip_oro_lleno", text = "", icon = "mas", style = "h3", color = "oscuro", id = "AbrirTiendaNotas", udim = {0.1333, 0.2889, 0.025, 0.0444}},
		{n = "Vidas", t = "img", a = "L", r = {336, 304, 144, 64}, piece = "hud_pildora", udim = {0.175, 0.2815, 0.075, 0.0593}},
		{n = "VidasIcono", t = "ico", a = "L", r = {356, 322, 28, 28}, icon = "corazon", tint = "rojo", udim = {0.1854, 0.2981, 0.0146, 0.0259}},
		{n = "VidasValor", t = "txt", a = "L", r = {396, 304, 70, 64}, text = "10", style = "h3", color = "texto_1", align = "l", udim = {0.2062, 0.2815, 0.0365, 0.0593}},
		{n = "Menu_Tienda", t = "btn", a = "L", r = {32, 392, 128, 128}, piece = "boton_icono", text = "Tienda", icon = "tienda", style = "pie", color = "texto_1", id = "AbrirTienda", layout = "vertical", icon_tint = "texto_1", udim = {0.0167, 0.363, 0.0667, 0.1185}},
		{n = "Menu_Premium", t = "btn", a = "L", r = {176, 392, 128, 128}, piece = "boton_icono", text = "Premium", icon = "premium", style = "pie", color = "texto_1", id = "AbrirPremium", layout = "vertical", icon_tint = "oro", udim = {0.0917, 0.363, 0.0667, 0.1185}},
		{n = "Menu_Logros", t = "btn", a = "L", r = {32, 536, 128, 128}, piece = "boton_icono", text = "Logros", icon = "logros", style = "pie", color = "texto_1", id = "AbrirLogros", layout = "vertical", icon_tint = "texto_1", udim = {0.0167, 0.4963, 0.0667, 0.1185}},
		{n = "Menu_Récords", t = "btn", a = "L", r = {176, 536, 128, 128}, piece = "boton_icono", text = "Récords", icon = "records", style = "pie", color = "texto_1", id = "AbrirRécords", layout = "vertical", icon_tint = "texto_1", udim = {0.0917, 0.4963, 0.0667, 0.1185}},
		{n = "Menu_Comunidad", t = "btn", a = "L", r = {32, 680, 128, 128}, piece = "boton_icono", text = "Comunidad", icon = "comunidad", style = "pie", color = "texto_1", id = "AbrirComunidad", layout = "vertical", icon_tint = "texto_1", udim = {0.0167, 0.6296, 0.0667, 0.1185}},
		{n = "Menu_Perfil", t = "btn", a = "L", r = {176, 680, 128, 128}, piece = "boton_icono", text = "Perfil", icon = "perfil", style = "pie", color = "texto_1", id = "AbrirPerfil", layout = "vertical", icon_tint = "texto_1", udim = {0.0917, 0.6296, 0.0667, 0.1185}},
		{n = "Creador", t = "btn", a = "L", r = {32, 840, 272, 72}, piece = "hud_pildora", text = "Creador", icon = "creador", style = "cuerpo", color = "texto_1", id = "AlternarCreador", trail = "chevron_der", udim = {0.0167, 0.7778, 0.1417, 0.0667}},
		{n = "Jugar", t = "btn", a = "C", r = {744, 912, 432, 120}, piece = "boton_primario", text = "JUGAR", icon = "jugar", style = "h2", color = "oscuro", id = "Jugar", udim = {0.3875, 0.8444, 0.225, 0.1111}},
		{n = "Ofertas", t = "img", a = "R", r = {1440, 168, 448, 632}, piece = "hud_panel", udim = {0.75, 0.1556, 0.2333, 0.5852}},
		{n = "OfertasTitulo", t = "txt", a = "R", r = {1464, 188, 300, 36}, text = "Ofertas", style = "h2", color = "texto_1", align = "l", udim = {0.7625, 0.1741, 0.1562, 0.0333}},
		{n = "OfertasReloj", t = "ico", a = "R", r = {1464, 230, 20, 20}, icon = "reloj", tint = "texto_2", udim = {0.7625, 0.213, 0.0104, 0.0185}},
		{n = "OfertasTiempo", t = "txt", a = "R", r = {1492, 226, 300, 28}, text = "Cambian en 4 h 19 min", style = "pie", color = "texto_2", align = "l", udim = {0.7771, 0.2093, 0.1562, 0.0259}},
		{n = "OfertasCerrar", t = "btn", a = "R", r = {1808, 188, 56, 56}, piece = "boton_circular", text = "", icon = "chevron_arriba", style = "h3", color = "texto_1", id = "AlternarOfertas", udim = {0.9417, 0.1741, 0.0292, 0.0519}},
		{n = "OfertasSep", t = "img", a = "R", r = {1464, 272, 400, 2}, piece = "separador", udim = {0.7625, 0.2519, 0.2083, 0.0019}},
		{n = "Destacada1", t = "img", a = "R", r = {1464, 292, 400, 120}, piece = "tarjeta", udim = {0.7625, 0.2704, 0.2083, 0.1111}},
		{n = "Destacada1Marco", t = "img", a = "R", r = {1480, 316, 72, 72}, piece = "marco_icono", udim = {0.7708, 0.2926, 0.0375, 0.0667}},
		{n = "Destacada1Icono", t = "ico", a = "R", r = {1496, 332, 40, 40}, icon = "nota", tint = "oro", udim = {0.7792, 0.3074, 0.0208, 0.037}},
		{n = "Destacada1Etiqueta", t = "txt", a = "R", r = {1568, 308, 170, 24}, text = "+30 % NOTAS", style = "etiqueta", color = "oro", align = "l", udim = {0.8167, 0.2852, 0.0885, 0.0222}},
		{n = "Destacada1Titulo", t = "txt", a = "R", r = {1568, 332, 180, 36}, text = "500 notas", style = "h3", color = "texto_1", align = "l", udim = {0.8167, 0.3074, 0.0938, 0.0333}},
		{n = "Destacada1Detalle", t = "txt", a = "R", r = {1568, 368, 200, 28}, text = "500 + 150 de regalo", style = "pie", color = "texto_2", align = "l", udim = {0.8167, 0.3407, 0.1042, 0.0259}},
		{n = "Destacada1Precio", t = "btn", a = "R", r = {1744, 320, 104, 64}, piece = "boton_primario", text = "", icon = nil, style = "h3", color = "oscuro", id = "Oferta_Notas500", price = 59, udim = {0.9083, 0.2963, 0.0542, 0.0593}},
		{n = "Destacada2", t = "img", a = "R", r = {1464, 424, 400, 120}, piece = "tarjeta", udim = {0.7625, 0.3926, 0.2083, 0.1111}},
		{n = "Destacada2Marco", t = "img", a = "R", r = {1480, 448, 72, 72}, piece = "marco_icono", udim = {0.7708, 0.4148, 0.0375, 0.0667}},
		{n = "Destacada2Icono", t = "ico", a = "R", r = {1496, 464, 40, 40}, icon = "rayo", tint = "oro", udim = {0.7792, 0.4296, 0.0208, 0.037}},
		{n = "Destacada2Etiqueta", t = "txt", a = "R", r = {1568, 440, 170, 24}, text = "+50 % TIEMPO", style = "etiqueta", color = "oro", align = "l", udim = {0.8167, 0.4074, 0.0885, 0.0222}},
		{n = "Destacada2Titulo", t = "txt", a = "R", r = {1568, 464, 180, 36}, text = "Notas x2", style = "h3", color = "texto_1", align = "l", udim = {0.8167, 0.4296, 0.0938, 0.0333}},
		{n = "Destacada2Detalle", t = "txt", a = "R", r = {1568, 500, 200, 28}, text = "45 min en vez de 30", style = "pie", color = "texto_2", align = "l", udim = {0.8167, 0.463, 0.1042, 0.0259}},
		{n = "Destacada2Precio", t = "btn", a = "R", r = {1744, 452, 104, 64}, piece = "boton_primario", text = "", icon = nil, style = "h3", color = "oscuro", id = "Oferta_NotasX2", price = 49, udim = {0.9083, 0.4185, 0.0542, 0.0593}},
		{n = "ConNotas", t = "txt", a = "R", r = {1464, 564, 400, 24}, text = "CON NOTAS", style = "etiqueta", color = "texto_3", align = "l", udim = {0.7625, 0.5222, 0.2083, 0.0222}},
		{n = "Fila1Marco", t = "img", a = "R", r = {1464, 600, 48, 48}, piece = "marco_icono", udim = {0.7625, 0.5556, 0.025, 0.0444}},
		{n = "Fila1Icono", t = "ico", a = "R", r = {1476, 612, 24, 24}, icon = "neon", tint = "texto_1", udim = {0.7688, 0.5667, 0.0125, 0.0222}},
		{n = "Fila1Nombre", t = "txt", a = "R", r = {1528, 598, 200, 30}, text = "Neón Lima", style = "h3", color = "texto_1", align = "l", udim = {0.7958, 0.5537, 0.1042, 0.0278}},
		{n = "Fila1NotaIco", t = "ico", a = "R", r = {1528, 632, 16, 16}, icon = "nota", tint = "texto_3", udim = {0.7958, 0.5852, 0.0083, 0.0148}},
		{n = "Fila1PrecioViejo", t = "txt", a = "R", r = {1548, 626, 60, 24}, text = "300", style = "pie", color = "texto_3", align = "l", strike = true, udim = {0.8063, 0.5796, 0.0312, 0.0222}},
		{n = "Fila1Descuento", t = "txt", a = "R", r = {1608, 626, 80, 24}, text = "-50 %", style = "pie", color = "oro", align = "l", udim = {0.8375, 0.5796, 0.0417, 0.0222}},
		{n = "Fila1Estado", t = "chip", a = "R", r = {1752, 606, 112, 40}, piece = "chip_exito", text = "Tuya", icon = "check", color = "verde", udim = {0.9125, 0.5611, 0.0583, 0.037}},
		{n = "Fila2Sep", t = "img", a = "R", r = {1464, 656, 400, 2}, piece = "separador", udim = {0.7625, 0.6074, 0.2083, 0.0019}},
		{n = "Fila2Marco", t = "img", a = "R", r = {1464, 664, 48, 48}, piece = "marco_icono", udim = {0.7625, 0.6148, 0.025, 0.0444}},
		{n = "Fila2Icono", t = "ico", a = "R", r = {1476, 676, 24, 24}, icon = "gafas", tint = "texto_1", udim = {0.7688, 0.6259, 0.0125, 0.0222}},
		{n = "Fila2Nombre", t = "txt", a = "R", r = {1528, 662, 200, 30}, text = "Gafas de sol", style = "h3", color = "texto_1", align = "l", udim = {0.7958, 0.613, 0.1042, 0.0278}},
		{n = "Fila2NotaIco", t = "ico", a = "R", r = {1528, 696, 16, 16}, icon = "nota", tint = "texto_3", udim = {0.7958, 0.6444, 0.0083, 0.0148}},
		{n = "Fila2PrecioViejo", t = "txt", a = "R", r = {1548, 690, 60, 24}, text = "300", style = "pie", color = "texto_3", align = "l", strike = true, udim = {0.8063, 0.6389, 0.0312, 0.0222}},
		{n = "Fila2Descuento", t = "txt", a = "R", r = {1608, 690, 80, 24}, text = "-40 %", style = "pie", color = "oro", align = "l", udim = {0.8375, 0.6389, 0.0417, 0.0222}},
		{n = "Fila2Estado", t = "chip", a = "R", r = {1752, 670, 112, 40}, piece = "chip_exito", text = "Tuya", icon = "check", color = "verde", udim = {0.9125, 0.6204, 0.0583, 0.037}},
		{n = "Fila3Sep", t = "img", a = "R", r = {1464, 720, 400, 2}, piece = "separador", udim = {0.7625, 0.6667, 0.2083, 0.0019}},
		{n = "Fila3Marco", t = "img", a = "R", r = {1464, 728, 48, 48}, piece = "marco_icono", udim = {0.7625, 0.6741, 0.025, 0.0444}},
		{n = "Fila3Icono", t = "ico", a = "R", r = {1476, 740, 24, 24}, icon = "acero", tint = "texto_1", udim = {0.7688, 0.6852, 0.0125, 0.0222}},
		{n = "Fila3Nombre", t = "txt", a = "R", r = {1528, 726, 200, 30}, text = "Acero", style = "h3", color = "texto_1", align = "l", udim = {0.7958, 0.6722, 0.1042, 0.0278}},
		{n = "Fila3NotaIco", t = "ico", a = "R", r = {1528, 760, 16, 16}, icon = "nota", tint = "texto_3", udim = {0.7958, 0.7037, 0.0083, 0.0148}},
		{n = "Fila3PrecioViejo", t = "txt", a = "R", r = {1548, 754, 60, 24}, text = "400", style = "pie", color = "texto_3", align = "l", strike = true, udim = {0.8063, 0.6981, 0.0312, 0.0222}},
		{n = "Fila3Descuento", t = "txt", a = "R", r = {1608, 754, 80, 24}, text = "-30 %", style = "pie", color = "oro", align = "l", udim = {0.8375, 0.6981, 0.0417, 0.0222}},
		{n = "Fila3Estado", t = "chip", a = "R", r = {1752, 734, 112, 40}, piece = "chip_exito", text = "Tuya", icon = "check", color = "verde", udim = {0.9125, 0.6796, 0.0583, 0.037}},
	},
	hud_ofertas_cerradas = {
		{n = "Pista", t = "img", a = "C", r = {700, 32, 520, 64}, piece = "hud_pildora", udim = {0.3646, 0.0296, 0.2708, 0.0593}},
		{n = "PistaTexto", t = "txt", a = "C", r = {700, 32, 520, 64}, text = "Explora el parque o toca JUGAR", style = "cuerpo", color = "texto_1", align = "c", udim = {0.3646, 0.0296, 0.2708, 0.0593}},
		{n = "Jugador", t = "img", a = "L", r = {32, 168, 448, 120}, piece = "hud_panel", udim = {0.0167, 0.1556, 0.2333, 0.1111}},
		{n = "Avatar", t = "avatar", a = "L", r = {52, 188, 80, 80}, udim = {0.0271, 0.1741, 0.0417, 0.0741}},
		{n = "Nombre", t = "txt", a = "L", r = {152, 190, 310, 36}, text = "Atheus", style = "h2", color = "texto_1", align = "l", udim = {0.0792, 0.1759, 0.1615, 0.0333}},
		{n = "TituloJugador", t = "txt", a = "L", r = {152, 230, 310, 28}, text = "PERFECCIONISTA", style = "etiqueta", color = "oro", align = "l", udim = {0.0792, 0.213, 0.1615, 0.0259}},
		{n = "Notas", t = "img", a = "L", r = {32, 304, 288, 64}, piece = "hud_pildora", udim = {0.0167, 0.2815, 0.15, 0.0593}},
		{n = "NotasIcono", t = "ico", a = "L", r = {52, 320, 32, 32}, icon = "nota", tint = "oro", udim = {0.0271, 0.2963, 0.0167, 0.0296}},
		{n = "NotasValor", t = "txt", a = "L", r = {96, 304, 150, 64}, text = "13 267", style = "h3", color = "texto_1", align = "l", udim = {0.05, 0.2815, 0.0781, 0.0593}},
		{n = "NotasMas", t = "btn", a = "L", r = {256, 312, 48, 48}, piece = "chip_oro_lleno", text = "", icon = "mas", style = "h3", color = "oscuro", id = "AbrirTiendaNotas", udim = {0.1333, 0.2889, 0.025, 0.0444}},
		{n = "Vidas", t = "img", a = "L", r = {336, 304, 144, 64}, piece = "hud_pildora", udim = {0.175, 0.2815, 0.075, 0.0593}},
		{n = "VidasIcono", t = "ico", a = "L", r = {356, 322, 28, 28}, icon = "corazon", tint = "rojo", udim = {0.1854, 0.2981, 0.0146, 0.0259}},
		{n = "VidasValor", t = "txt", a = "L", r = {396, 304, 70, 64}, text = "10", style = "h3", color = "texto_1", align = "l", udim = {0.2062, 0.2815, 0.0365, 0.0593}},
		{n = "Menu_Tienda", t = "btn", a = "L", r = {32, 392, 128, 128}, piece = "boton_icono", text = "Tienda", icon = "tienda", style = "pie", color = "texto_1", id = "AbrirTienda", layout = "vertical", icon_tint = "texto_1", udim = {0.0167, 0.363, 0.0667, 0.1185}},
		{n = "Menu_Premium", t = "btn", a = "L", r = {176, 392, 128, 128}, piece = "boton_icono", text = "Premium", icon = "premium", style = "pie", color = "texto_1", id = "AbrirPremium", layout = "vertical", icon_tint = "oro", udim = {0.0917, 0.363, 0.0667, 0.1185}},
		{n = "Menu_Logros", t = "btn", a = "L", r = {32, 536, 128, 128}, piece = "boton_icono", text = "Logros", icon = "logros", style = "pie", color = "texto_1", id = "AbrirLogros", layout = "vertical", icon_tint = "texto_1", udim = {0.0167, 0.4963, 0.0667, 0.1185}},
		{n = "Menu_Récords", t = "btn", a = "L", r = {176, 536, 128, 128}, piece = "boton_icono", text = "Récords", icon = "records", style = "pie", color = "texto_1", id = "AbrirRécords", layout = "vertical", icon_tint = "texto_1", udim = {0.0917, 0.4963, 0.0667, 0.1185}},
		{n = "Menu_Comunidad", t = "btn", a = "L", r = {32, 680, 128, 128}, piece = "boton_icono", text = "Comunidad", icon = "comunidad", style = "pie", color = "texto_1", id = "AbrirComunidad", layout = "vertical", icon_tint = "texto_1", udim = {0.0167, 0.6296, 0.0667, 0.1185}},
		{n = "Menu_Perfil", t = "btn", a = "L", r = {176, 680, 128, 128}, piece = "boton_icono", text = "Perfil", icon = "perfil", style = "pie", color = "texto_1", id = "AbrirPerfil", layout = "vertical", icon_tint = "texto_1", udim = {0.0917, 0.6296, 0.0667, 0.1185}},
		{n = "Creador", t = "btn", a = "L", r = {32, 840, 272, 72}, piece = "hud_pildora", text = "Creador", icon = "creador", style = "cuerpo", color = "texto_1", id = "AlternarCreador", trail = "chevron_der", udim = {0.0167, 0.7778, 0.1417, 0.0667}},
		{n = "Jugar", t = "btn", a = "C", r = {744, 912, 432, 120}, piece = "boton_primario", text = "JUGAR", icon = "jugar", style = "h2", color = "oscuro", id = "Jugar", udim = {0.3875, 0.8444, 0.225, 0.1111}},
		{n = "OfertasPildora", t = "btn", a = "R", r = {1568, 168, 320, 72}, piece = "hud_pildora", text = "Ofertas", icon = "regalo", style = "h3", color = "texto_1", id = "AlternarOfertas", icon_tint = "oro", sub = "4 h 19 min", trail = "chevron_abajo", udim = {0.8167, 0.1556, 0.1667, 0.0667}},
	},
	hud_creador = {
		{n = "Pista", t = "img", a = "C", r = {700, 32, 520, 64}, piece = "hud_pildora", udim = {0.3646, 0.0296, 0.2708, 0.0593}},
		{n = "PistaTexto", t = "txt", a = "C", r = {700, 32, 520, 64}, text = "Explora el parque o toca JUGAR", style = "cuerpo", color = "texto_1", align = "c", udim = {0.3646, 0.0296, 0.2708, 0.0593}},
		{n = "Jugador", t = "img", a = "L", r = {32, 168, 448, 120}, piece = "hud_panel", udim = {0.0167, 0.1556, 0.2333, 0.1111}},
		{n = "Avatar", t = "avatar", a = "L", r = {52, 188, 80, 80}, udim = {0.0271, 0.1741, 0.0417, 0.0741}},
		{n = "Nombre", t = "txt", a = "L", r = {152, 190, 310, 36}, text = "Atheus", style = "h2", color = "texto_1", align = "l", udim = {0.0792, 0.1759, 0.1615, 0.0333}},
		{n = "TituloJugador", t = "txt", a = "L", r = {152, 230, 310, 28}, text = "PERFECCIONISTA", style = "etiqueta", color = "oro", align = "l", udim = {0.0792, 0.213, 0.1615, 0.0259}},
		{n = "Notas", t = "img", a = "L", r = {32, 304, 288, 64}, piece = "hud_pildora", udim = {0.0167, 0.2815, 0.15, 0.0593}},
		{n = "NotasIcono", t = "ico", a = "L", r = {52, 320, 32, 32}, icon = "nota", tint = "oro", udim = {0.0271, 0.2963, 0.0167, 0.0296}},
		{n = "NotasValor", t = "txt", a = "L", r = {96, 304, 150, 64}, text = "13 267", style = "h3", color = "texto_1", align = "l", udim = {0.05, 0.2815, 0.0781, 0.0593}},
		{n = "NotasMas", t = "btn", a = "L", r = {256, 312, 48, 48}, piece = "chip_oro_lleno", text = "", icon = "mas", style = "h3", color = "oscuro", id = "AbrirTiendaNotas", udim = {0.1333, 0.2889, 0.025, 0.0444}},
		{n = "Vidas", t = "img", a = "L", r = {336, 304, 144, 64}, piece = "hud_pildora", udim = {0.175, 0.2815, 0.075, 0.0593}},
		{n = "VidasIcono", t = "ico", a = "L", r = {356, 322, 28, 28}, icon = "corazon", tint = "rojo", udim = {0.1854, 0.2981, 0.0146, 0.0259}},
		{n = "VidasValor", t = "txt", a = "L", r = {396, 304, 70, 64}, text = "10", style = "h3", color = "texto_1", align = "l", udim = {0.2062, 0.2815, 0.0365, 0.0593}},
		{n = "Menu_Tienda", t = "btn", a = "L", r = {32, 392, 128, 128}, piece = "boton_icono", text = "Tienda", icon = "tienda", style = "pie", color = "texto_1", id = "AbrirTienda", layout = "vertical", icon_tint = "texto_1", udim = {0.0167, 0.363, 0.0667, 0.1185}},
		{n = "Menu_Premium", t = "btn", a = "L", r = {176, 392, 128, 128}, piece = "boton_icono", text = "Premium", icon = "premium", style = "pie", color = "texto_1", id = "AbrirPremium", layout = "vertical", icon_tint = "oro", udim = {0.0917, 0.363, 0.0667, 0.1185}},
		{n = "Menu_Logros", t = "btn", a = "L", r = {32, 536, 128, 128}, piece = "boton_icono", text = "Logros", icon = "logros", style = "pie", color = "texto_1", id = "AbrirLogros", layout = "vertical", icon_tint = "texto_1", udim = {0.0167, 0.4963, 0.0667, 0.1185}},
		{n = "Menu_Récords", t = "btn", a = "L", r = {176, 536, 128, 128}, piece = "boton_icono", text = "Récords", icon = "records", style = "pie", color = "texto_1", id = "AbrirRécords", layout = "vertical", icon_tint = "texto_1", udim = {0.0917, 0.4963, 0.0667, 0.1185}},
		{n = "Menu_Comunidad", t = "btn", a = "L", r = {32, 680, 128, 128}, piece = "boton_icono", text = "Comunidad", icon = "comunidad", style = "pie", color = "texto_1", id = "AbrirComunidad", layout = "vertical", icon_tint = "texto_1", udim = {0.0167, 0.6296, 0.0667, 0.1185}},
		{n = "Menu_Perfil", t = "btn", a = "L", r = {176, 680, 128, 128}, piece = "boton_icono", text = "Perfil", icon = "perfil", style = "pie", color = "texto_1", id = "AbrirPerfil", layout = "vertical", icon_tint = "texto_1", udim = {0.0917, 0.6296, 0.0667, 0.1185}},
		{n = "Creador", t = "btn", a = "L", r = {32, 840, 272, 72}, piece = "hud_pildora", text = "Creador", icon = "creador", style = "cuerpo", color = "texto_1", id = "AlternarCreador", trail = "chevron_arriba", udim = {0.0167, 0.7778, 0.1417, 0.0667}},
		{n = "BandejaCreador", t = "img", a = "L", r = {320, 680, 608, 160}, piece = "hud_panel", udim = {0.1667, 0.6296, 0.3167, 0.1481}},
		{n = "Creador_Editor", t = "btn", a = "L", r = {336, 696, 128, 128}, piece = "boton_icono", text = "Editor", icon = "editor", style = "pie", color = "texto_1", id = "AbrirEditor", layout = "vertical", udim = {0.175, 0.6444, 0.0667, 0.1185}},
		{n = "Creador_Revisar", t = "btn", a = "L", r = {480, 696, 128, 128}, piece = "boton_icono", text = "Revisar", icon = "revisar", style = "pie", color = "texto_1", id = "AbrirRevisar", layout = "vertical", udim = {0.25, 0.6444, 0.0667, 0.1185}},
		{n = "Creador_Mapear", t = "btn", a = "L", r = {624, 696, 128, 128}, piece = "boton_icono", text = "Mapear", icon = "mapear", style = "pie", color = "texto_1", id = "AbrirMapear", layout = "vertical", udim = {0.325, 0.6444, 0.0667, 0.1185}},
		{n = "Creador_Dueño", t = "btn", a = "L", r = {768, 696, 128, 128}, piece = "boton_icono", text = "Dueño", icon = "dueno", style = "pie", color = "texto_1", id = "AbrirDueño", layout = "vertical", udim = {0.4, 0.6444, 0.0667, 0.1185}},
		{n = "Jugar", t = "btn", a = "C", r = {744, 912, 432, 120}, piece = "boton_primario", text = "JUGAR", icon = "jugar", style = "h2", color = "oscuro", id = "Jugar", udim = {0.3875, 0.8444, 0.225, 0.1111}},
		{n = "Ofertas", t = "img", a = "R", r = {1440, 168, 448, 632}, piece = "hud_panel", udim = {0.75, 0.1556, 0.2333, 0.5852}},
		{n = "OfertasTitulo", t = "txt", a = "R", r = {1464, 188, 300, 36}, text = "Ofertas", style = "h2", color = "texto_1", align = "l", udim = {0.7625, 0.1741, 0.1562, 0.0333}},
		{n = "OfertasReloj", t = "ico", a = "R", r = {1464, 230, 20, 20}, icon = "reloj", tint = "texto_2", udim = {0.7625, 0.213, 0.0104, 0.0185}},
		{n = "OfertasTiempo", t = "txt", a = "R", r = {1492, 226, 300, 28}, text = "Cambian en 4 h 19 min", style = "pie", color = "texto_2", align = "l", udim = {0.7771, 0.2093, 0.1562, 0.0259}},
		{n = "OfertasCerrar", t = "btn", a = "R", r = {1808, 188, 56, 56}, piece = "boton_circular", text = "", icon = "chevron_arriba", style = "h3", color = "texto_1", id = "AlternarOfertas", udim = {0.9417, 0.1741, 0.0292, 0.0519}},
		{n = "OfertasSep", t = "img", a = "R", r = {1464, 272, 400, 2}, piece = "separador", udim = {0.7625, 0.2519, 0.2083, 0.0019}},
		{n = "Destacada1", t = "img", a = "R", r = {1464, 292, 400, 120}, piece = "tarjeta", udim = {0.7625, 0.2704, 0.2083, 0.1111}},
		{n = "Destacada1Marco", t = "img", a = "R", r = {1480, 316, 72, 72}, piece = "marco_icono", udim = {0.7708, 0.2926, 0.0375, 0.0667}},
		{n = "Destacada1Icono", t = "ico", a = "R", r = {1496, 332, 40, 40}, icon = "nota", tint = "oro", udim = {0.7792, 0.3074, 0.0208, 0.037}},
		{n = "Destacada1Etiqueta", t = "txt", a = "R", r = {1568, 308, 170, 24}, text = "+30 % NOTAS", style = "etiqueta", color = "oro", align = "l", udim = {0.8167, 0.2852, 0.0885, 0.0222}},
		{n = "Destacada1Titulo", t = "txt", a = "R", r = {1568, 332, 180, 36}, text = "500 notas", style = "h3", color = "texto_1", align = "l", udim = {0.8167, 0.3074, 0.0938, 0.0333}},
		{n = "Destacada1Detalle", t = "txt", a = "R", r = {1568, 368, 200, 28}, text = "500 + 150 de regalo", style = "pie", color = "texto_2", align = "l", udim = {0.8167, 0.3407, 0.1042, 0.0259}},
		{n = "Destacada1Precio", t = "btn", a = "R", r = {1744, 320, 104, 64}, piece = "boton_primario", text = "", icon = nil, style = "h3", color = "oscuro", id = "Oferta_Notas500", price = 59, udim = {0.9083, 0.2963, 0.0542, 0.0593}},
		{n = "Destacada2", t = "img", a = "R", r = {1464, 424, 400, 120}, piece = "tarjeta", udim = {0.7625, 0.3926, 0.2083, 0.1111}},
		{n = "Destacada2Marco", t = "img", a = "R", r = {1480, 448, 72, 72}, piece = "marco_icono", udim = {0.7708, 0.4148, 0.0375, 0.0667}},
		{n = "Destacada2Icono", t = "ico", a = "R", r = {1496, 464, 40, 40}, icon = "rayo", tint = "oro", udim = {0.7792, 0.4296, 0.0208, 0.037}},
		{n = "Destacada2Etiqueta", t = "txt", a = "R", r = {1568, 440, 170, 24}, text = "+50 % TIEMPO", style = "etiqueta", color = "oro", align = "l", udim = {0.8167, 0.4074, 0.0885, 0.0222}},
		{n = "Destacada2Titulo", t = "txt", a = "R", r = {1568, 464, 180, 36}, text = "Notas x2", style = "h3", color = "texto_1", align = "l", udim = {0.8167, 0.4296, 0.0938, 0.0333}},
		{n = "Destacada2Detalle", t = "txt", a = "R", r = {1568, 500, 200, 28}, text = "45 min en vez de 30", style = "pie", color = "texto_2", align = "l", udim = {0.8167, 0.463, 0.1042, 0.0259}},
		{n = "Destacada2Precio", t = "btn", a = "R", r = {1744, 452, 104, 64}, piece = "boton_primario", text = "", icon = nil, style = "h3", color = "oscuro", id = "Oferta_NotasX2", price = 49, udim = {0.9083, 0.4185, 0.0542, 0.0593}},
		{n = "ConNotas", t = "txt", a = "R", r = {1464, 564, 400, 24}, text = "CON NOTAS", style = "etiqueta", color = "texto_3", align = "l", udim = {0.7625, 0.5222, 0.2083, 0.0222}},
		{n = "Fila1Marco", t = "img", a = "R", r = {1464, 600, 48, 48}, piece = "marco_icono", udim = {0.7625, 0.5556, 0.025, 0.0444}},
		{n = "Fila1Icono", t = "ico", a = "R", r = {1476, 612, 24, 24}, icon = "neon", tint = "texto_1", udim = {0.7688, 0.5667, 0.0125, 0.0222}},
		{n = "Fila1Nombre", t = "txt", a = "R", r = {1528, 598, 200, 30}, text = "Neón Lima", style = "h3", color = "texto_1", align = "l", udim = {0.7958, 0.5537, 0.1042, 0.0278}},
		{n = "Fila1NotaIco", t = "ico", a = "R", r = {1528, 632, 16, 16}, icon = "nota", tint = "texto_3", udim = {0.7958, 0.5852, 0.0083, 0.0148}},
		{n = "Fila1PrecioViejo", t = "txt", a = "R", r = {1548, 626, 60, 24}, text = "300", style = "pie", color = "texto_3", align = "l", strike = true, udim = {0.8063, 0.5796, 0.0312, 0.0222}},
		{n = "Fila1Descuento", t = "txt", a = "R", r = {1608, 626, 80, 24}, text = "-50 %", style = "pie", color = "oro", align = "l", udim = {0.8375, 0.5796, 0.0417, 0.0222}},
		{n = "Fila1Estado", t = "chip", a = "R", r = {1752, 606, 112, 40}, piece = "chip_exito", text = "Tuya", icon = "check", color = "verde", udim = {0.9125, 0.5611, 0.0583, 0.037}},
		{n = "Fila2Sep", t = "img", a = "R", r = {1464, 656, 400, 2}, piece = "separador", udim = {0.7625, 0.6074, 0.2083, 0.0019}},
		{n = "Fila2Marco", t = "img", a = "R", r = {1464, 664, 48, 48}, piece = "marco_icono", udim = {0.7625, 0.6148, 0.025, 0.0444}},
		{n = "Fila2Icono", t = "ico", a = "R", r = {1476, 676, 24, 24}, icon = "gafas", tint = "texto_1", udim = {0.7688, 0.6259, 0.0125, 0.0222}},
		{n = "Fila2Nombre", t = "txt", a = "R", r = {1528, 662, 200, 30}, text = "Gafas de sol", style = "h3", color = "texto_1", align = "l", udim = {0.7958, 0.613, 0.1042, 0.0278}},
		{n = "Fila2NotaIco", t = "ico", a = "R", r = {1528, 696, 16, 16}, icon = "nota", tint = "texto_3", udim = {0.7958, 0.6444, 0.0083, 0.0148}},
		{n = "Fila2PrecioViejo", t = "txt", a = "R", r = {1548, 690, 60, 24}, text = "300", style = "pie", color = "texto_3", align = "l", strike = true, udim = {0.8063, 0.6389, 0.0312, 0.0222}},
		{n = "Fila2Descuento", t = "txt", a = "R", r = {1608, 690, 80, 24}, text = "-40 %", style = "pie", color = "oro", align = "l", udim = {0.8375, 0.6389, 0.0417, 0.0222}},
		{n = "Fila2Estado", t = "chip", a = "R", r = {1752, 670, 112, 40}, piece = "chip_exito", text = "Tuya", icon = "check", color = "verde", udim = {0.9125, 0.6204, 0.0583, 0.037}},
		{n = "Fila3Sep", t = "img", a = "R", r = {1464, 720, 400, 2}, piece = "separador", udim = {0.7625, 0.6667, 0.2083, 0.0019}},
		{n = "Fila3Marco", t = "img", a = "R", r = {1464, 728, 48, 48}, piece = "marco_icono", udim = {0.7625, 0.6741, 0.025, 0.0444}},
		{n = "Fila3Icono", t = "ico", a = "R", r = {1476, 740, 24, 24}, icon = "acero", tint = "texto_1", udim = {0.7688, 0.6852, 0.0125, 0.0222}},
		{n = "Fila3Nombre", t = "txt", a = "R", r = {1528, 726, 200, 30}, text = "Acero", style = "h3", color = "texto_1", align = "l", udim = {0.7958, 0.6722, 0.1042, 0.0278}},
		{n = "Fila3NotaIco", t = "ico", a = "R", r = {1528, 760, 16, 16}, icon = "nota", tint = "texto_3", udim = {0.7958, 0.7037, 0.0083, 0.0148}},
		{n = "Fila3PrecioViejo", t = "txt", a = "R", r = {1548, 754, 60, 24}, text = "400", style = "pie", color = "texto_3", align = "l", strike = true, udim = {0.8063, 0.6981, 0.0312, 0.0222}},
		{n = "Fila3Descuento", t = "txt", a = "R", r = {1608, 754, 80, 24}, text = "-30 %", style = "pie", color = "oro", align = "l", udim = {0.8375, 0.6981, 0.0417, 0.0222}},
		{n = "Fila3Estado", t = "chip", a = "R", r = {1752, 734, 112, 40}, piece = "chip_exito", text = "Tuya", icon = "check", color = "verde", udim = {0.9125, 0.6796, 0.0583, 0.037}},
	},
	hud_ofertas_cerradas_creador = {
		{n = "Pista", t = "img", a = "C", r = {700, 32, 520, 64}, piece = "hud_pildora", udim = {0.3646, 0.0296, 0.2708, 0.0593}},
		{n = "PistaTexto", t = "txt", a = "C", r = {700, 32, 520, 64}, text = "Explora el parque o toca JUGAR", style = "cuerpo", color = "texto_1", align = "c", udim = {0.3646, 0.0296, 0.2708, 0.0593}},
		{n = "Jugador", t = "img", a = "L", r = {32, 168, 448, 120}, piece = "hud_panel", udim = {0.0167, 0.1556, 0.2333, 0.1111}},
		{n = "Avatar", t = "avatar", a = "L", r = {52, 188, 80, 80}, udim = {0.0271, 0.1741, 0.0417, 0.0741}},
		{n = "Nombre", t = "txt", a = "L", r = {152, 190, 310, 36}, text = "Atheus", style = "h2", color = "texto_1", align = "l", udim = {0.0792, 0.1759, 0.1615, 0.0333}},
		{n = "TituloJugador", t = "txt", a = "L", r = {152, 230, 310, 28}, text = "PERFECCIONISTA", style = "etiqueta", color = "oro", align = "l", udim = {0.0792, 0.213, 0.1615, 0.0259}},
		{n = "Notas", t = "img", a = "L", r = {32, 304, 288, 64}, piece = "hud_pildora", udim = {0.0167, 0.2815, 0.15, 0.0593}},
		{n = "NotasIcono", t = "ico", a = "L", r = {52, 320, 32, 32}, icon = "nota", tint = "oro", udim = {0.0271, 0.2963, 0.0167, 0.0296}},
		{n = "NotasValor", t = "txt", a = "L", r = {96, 304, 150, 64}, text = "13 267", style = "h3", color = "texto_1", align = "l", udim = {0.05, 0.2815, 0.0781, 0.0593}},
		{n = "NotasMas", t = "btn", a = "L", r = {256, 312, 48, 48}, piece = "chip_oro_lleno", text = "", icon = "mas", style = "h3", color = "oscuro", id = "AbrirTiendaNotas", udim = {0.1333, 0.2889, 0.025, 0.0444}},
		{n = "Vidas", t = "img", a = "L", r = {336, 304, 144, 64}, piece = "hud_pildora", udim = {0.175, 0.2815, 0.075, 0.0593}},
		{n = "VidasIcono", t = "ico", a = "L", r = {356, 322, 28, 28}, icon = "corazon", tint = "rojo", udim = {0.1854, 0.2981, 0.0146, 0.0259}},
		{n = "VidasValor", t = "txt", a = "L", r = {396, 304, 70, 64}, text = "10", style = "h3", color = "texto_1", align = "l", udim = {0.2062, 0.2815, 0.0365, 0.0593}},
		{n = "Menu_Tienda", t = "btn", a = "L", r = {32, 392, 128, 128}, piece = "boton_icono", text = "Tienda", icon = "tienda", style = "pie", color = "texto_1", id = "AbrirTienda", layout = "vertical", icon_tint = "texto_1", udim = {0.0167, 0.363, 0.0667, 0.1185}},
		{n = "Menu_Premium", t = "btn", a = "L", r = {176, 392, 128, 128}, piece = "boton_icono", text = "Premium", icon = "premium", style = "pie", color = "texto_1", id = "AbrirPremium", layout = "vertical", icon_tint = "oro", udim = {0.0917, 0.363, 0.0667, 0.1185}},
		{n = "Menu_Logros", t = "btn", a = "L", r = {32, 536, 128, 128}, piece = "boton_icono", text = "Logros", icon = "logros", style = "pie", color = "texto_1", id = "AbrirLogros", layout = "vertical", icon_tint = "texto_1", udim = {0.0167, 0.4963, 0.0667, 0.1185}},
		{n = "Menu_Récords", t = "btn", a = "L", r = {176, 536, 128, 128}, piece = "boton_icono", text = "Récords", icon = "records", style = "pie", color = "texto_1", id = "AbrirRécords", layout = "vertical", icon_tint = "texto_1", udim = {0.0917, 0.4963, 0.0667, 0.1185}},
		{n = "Menu_Comunidad", t = "btn", a = "L", r = {32, 680, 128, 128}, piece = "boton_icono", text = "Comunidad", icon = "comunidad", style = "pie", color = "texto_1", id = "AbrirComunidad", layout = "vertical", icon_tint = "texto_1", udim = {0.0167, 0.6296, 0.0667, 0.1185}},
		{n = "Menu_Perfil", t = "btn", a = "L", r = {176, 680, 128, 128}, piece = "boton_icono", text = "Perfil", icon = "perfil", style = "pie", color = "texto_1", id = "AbrirPerfil", layout = "vertical", icon_tint = "texto_1", udim = {0.0917, 0.6296, 0.0667, 0.1185}},
		{n = "Creador", t = "btn", a = "L", r = {32, 840, 272, 72}, piece = "hud_pildora", text = "Creador", icon = "creador", style = "cuerpo", color = "texto_1", id = "AlternarCreador", trail = "chevron_arriba", udim = {0.0167, 0.7778, 0.1417, 0.0667}},
		{n = "BandejaCreador", t = "img", a = "L", r = {320, 680, 608, 160}, piece = "hud_panel", udim = {0.1667, 0.6296, 0.3167, 0.1481}},
		{n = "Creador_Editor", t = "btn", a = "L", r = {336, 696, 128, 128}, piece = "boton_icono", text = "Editor", icon = "editor", style = "pie", color = "texto_1", id = "AbrirEditor", layout = "vertical", udim = {0.175, 0.6444, 0.0667, 0.1185}},
		{n = "Creador_Revisar", t = "btn", a = "L", r = {480, 696, 128, 128}, piece = "boton_icono", text = "Revisar", icon = "revisar", style = "pie", color = "texto_1", id = "AbrirRevisar", layout = "vertical", udim = {0.25, 0.6444, 0.0667, 0.1185}},
		{n = "Creador_Mapear", t = "btn", a = "L", r = {624, 696, 128, 128}, piece = "boton_icono", text = "Mapear", icon = "mapear", style = "pie", color = "texto_1", id = "AbrirMapear", layout = "vertical", udim = {0.325, 0.6444, 0.0667, 0.1185}},
		{n = "Creador_Dueño", t = "btn", a = "L", r = {768, 696, 128, 128}, piece = "boton_icono", text = "Dueño", icon = "dueno", style = "pie", color = "texto_1", id = "AbrirDueño", layout = "vertical", udim = {0.4, 0.6444, 0.0667, 0.1185}},
		{n = "Jugar", t = "btn", a = "C", r = {744, 912, 432, 120}, piece = "boton_primario", text = "JUGAR", icon = "jugar", style = "h2", color = "oscuro", id = "Jugar", udim = {0.3875, 0.8444, 0.225, 0.1111}},
		{n = "OfertasPildora", t = "btn", a = "R", r = {1568, 168, 320, 72}, piece = "hud_pildora", text = "Ofertas", icon = "regalo", style = "h3", color = "texto_1", id = "AlternarOfertas", icon_tint = "oro", sub = "4 h 19 min", trail = "chevron_abajo", udim = {0.8167, 0.1556, 0.1667, 0.0667}},
	},
	niveles = {
		{n = "Fondo", t = "img", a = "FULL", r = {0, 0, 1920, 1080}, piece = "fondo_menu", udim = {0.0, 0.0, 1.0, 1.0}},
		{n = "ChipJugador", t = "img", a = "L", r = {664, 32, 456, 104}, piece = "hud_pildora", udim = {0.3458, 0.0296, 0.2375, 0.0963}},
		{n = "ChipAvatar", t = "avatar", a = "L", r = {684, 48, 72, 72}, udim = {0.3563, 0.0444, 0.0375, 0.0667}},
		{n = "ChipNombre", t = "txt", a = "L", r = {776, 46, 320, 36}, text = "Atheus", style = "h3", color = "texto_1", align = "l", udim = {0.4042, 0.0426, 0.1667, 0.0333}},
		{n = "ChipEstado", t = "txt", a = "L", r = {776, 82, 320, 28}, text = "Solo tú en el servidor", style = "pie", color = "texto_2", align = "l", udim = {0.4042, 0.0759, 0.1667, 0.0259}},
		{n = "Plaza", t = "btn", a = "R", r = {1648, 32, 240, 104}, piece = "boton_secundario", text = "Plaza", icon = "casa", style = "h3", color = "texto_1", id = "IrPlaza", udim = {0.8583, 0.0296, 0.125, 0.0963}},
		{n = "Panel", t = "img", a = "C", r = {240, 160, 1440, 728}, piece = "panel_principal", udim = {0.125, 0.1481, 0.75, 0.6741}},
		{n = "BarraPestanas", t = "img", a = "C", r = {488, 920, 944, 128}, piece = "barra_pestanas", udim = {0.2542, 0.8519, 0.4917, 0.1185}},
		{n = "Pestana_Niveles_Fondo", t = "img", a = "C", r = {504, 932, 176, 104}, piece = "pestana_seleccionada", udim = {0.2625, 0.863, 0.0917, 0.0963}},
		{n = "Pestana_Niveles_Indicador", t = "img", a = "C", r = {568, 1024, 48, 6}, piece = "indicador_pestana", udim = {0.2958, 0.9481, 0.025, 0.0056}},
		{n = "Pestana_Niveles", t = "btn", a = "C", r = {504, 932, 176, 104}, piece = nil, text = "Niveles", icon = "niveles", style = "pie", color = "oro", id = "Pestana1", layout = "vertical", icon_tint = "oro", udim = {0.2625, 0.863, 0.0917, 0.0963}},
		{n = "Pestana_Comunidad", t = "btn", a = "C", r = {688, 932, 176, 104}, piece = nil, text = "Comunidad", icon = "comunidad", style = "pie", color = "texto_2", id = "Pestana2", layout = "vertical", icon_tint = "texto_2", udim = {0.3583, 0.863, 0.0917, 0.0963}},
		{n = "Pestana_Récords", t = "btn", a = "C", r = {872, 932, 176, 104}, piece = nil, text = "Récords", icon = "records", style = "pie", color = "texto_2", id = "Pestana3", layout = "vertical", icon_tint = "texto_2", udim = {0.4542, 0.863, 0.0917, 0.0963}},
		{n = "Pestana_Perfil", t = "btn", a = "C", r = {1056, 932, 176, 104}, piece = nil, text = "Perfil", icon = "perfil", style = "pie", color = "texto_2", id = "Pestana4", layout = "vertical", icon_tint = "texto_2", udim = {0.55, 0.863, 0.0917, 0.0963}},
		{n = "Pestana_Editor", t = "btn", a = "C", r = {1240, 932, 176, 104}, piece = nil, text = "Editor", icon = "editor", style = "pie", color = "texto_2", id = "Pestana5", layout = "vertical", icon_tint = "texto_2", udim = {0.6458, 0.863, 0.0917, 0.0963}},
		{n = "Vista", t = "foto", a = "C", r = {288, 208, 784, 408}, file = "ref_vista_nivel.png", udim = {0.15, 0.1926, 0.4083, 0.3778}},
		{n = "Anterior", t = "btn", a = "C", r = {304, 380, 64, 64}, piece = "boton_circular", text = "", icon = "chevron_izq", style = "h3", color = "texto_1", id = "NivelAnterior", udim = {0.1583, 0.3519, 0.0333, 0.0593}},
		{n = "Siguiente", t = "btn", a = "C", r = {992, 380, 64, 64}, piece = "boton_circular", text = "", icon = "chevron_der", style = "h3", color = "texto_1", id = "NivelSiguiente", udim = {0.5167, 0.3519, 0.0333, 0.0593}},
		{n = "Selector1", t = "btn", a = "C", r = {288, 640, 184, 104}, piece = "tarjeta_seleccionada", text = "", icon = nil, style = "h3", color = "texto_1", id = "ElegirNivel1", udim = {0.15, 0.5926, 0.0958, 0.0963}},
		{n = "Selector1Num", t = "txt", a = "C", r = {304, 650, 60, 30}, text = "01", style = "h3", color = "oro", align = "l", udim = {0.1583, 0.6019, 0.0312, 0.0278}},
		{n = "Selector1Nombre", t = "txt", a = "C", r = {304, 680, 156, 28}, text = "Primera Luz", style = "pie", color = "texto_1", align = "l", udim = {0.1583, 0.6296, 0.0813, 0.0259}},
		{n = "Selector1Check", t = "ico", a = "C", r = {304, 714, 18, 18}, icon = "check", tint = "verde", udim = {0.1583, 0.6611, 0.0094, 0.0167}},
		{n = "Selector1Estado", t = "txt", a = "C", r = {328, 710, 130, 26}, text = "Completado", style = "pie", color = "verde", align = "l", size = 18, udim = {0.1708, 0.6574, 0.0677, 0.0241}},
		{n = "Selector2", t = "btn", a = "C", r = {488, 640, 184, 104}, piece = "tarjeta", text = "", icon = nil, style = "h3", color = "texto_1", id = "ElegirNivel2", udim = {0.2542, 0.5926, 0.0958, 0.0963}},
		{n = "Selector2Num", t = "txt", a = "C", r = {504, 650, 60, 30}, text = "02", style = "h3", color = "texto_2", align = "l", udim = {0.2625, 0.6019, 0.0312, 0.0278}},
		{n = "Selector2Nombre", t = "txt", a = "C", r = {504, 680, 156, 28}, text = "Ruta de Ámbar", style = "pie", color = "texto_1", align = "l", udim = {0.2625, 0.6296, 0.0813, 0.0259}},
		{n = "Selector2Check", t = "ico", a = "C", r = {504, 714, 18, 18}, icon = "check", tint = "verde", udim = {0.2625, 0.6611, 0.0094, 0.0167}},
		{n = "Selector2Estado", t = "txt", a = "C", r = {528, 710, 130, 26}, text = "Completado", style = "pie", color = "verde", align = "l", size = 18, udim = {0.275, 0.6574, 0.0677, 0.0241}},
		{n = "Selector3", t = "btn", a = "C", r = {688, 640, 184, 104}, piece = "tarjeta", text = "", icon = nil, style = "h3", color = "texto_1", id = "ElegirNivel3", udim = {0.3583, 0.5926, 0.0958, 0.0963}},
		{n = "Selector3Num", t = "txt", a = "C", r = {704, 650, 60, 30}, text = "03", style = "h3", color = "texto_2", align = "l", udim = {0.3667, 0.6019, 0.0312, 0.0278}},
		{n = "Selector3Nombre", t = "txt", a = "C", r = {704, 680, 156, 28}, text = "Senda de Escarcha", style = "pie", color = "texto_1", align = "l", udim = {0.3667, 0.6296, 0.0813, 0.0259}},
		{n = "Selector3Check", t = "ico", a = "C", r = {704, 714, 18, 18}, icon = "check", tint = "verde", udim = {0.3667, 0.6611, 0.0094, 0.0167}},
		{n = "Selector3Estado", t = "txt", a = "C", r = {728, 710, 130, 26}, text = "Completado", style = "pie", color = "verde", align = "l", size = 18, udim = {0.3792, 0.6574, 0.0677, 0.0241}},
		{n = "Selector4", t = "btn", a = "C", r = {888, 640, 184, 104}, piece = "tarjeta", text = "", icon = nil, style = "h3", color = "texto_1", id = "ElegirNivel4", udim = {0.4625, 0.5926, 0.0958, 0.0963}},
		{n = "Selector4Num", t = "txt", a = "C", r = {904, 650, 60, 30}, text = "04", style = "h3", color = "texto_2", align = "l", udim = {0.4708, 0.6019, 0.0312, 0.0278}},
		{n = "Selector4Nombre", t = "txt", a = "C", r = {904, 680, 156, 28}, text = "La Fragua", style = "pie", color = "texto_1", align = "l", udim = {0.4708, 0.6296, 0.0813, 0.0259}},
		{n = "Selector4Check", t = "ico", a = "C", r = {904, 714, 18, 18}, icon = "check", tint = "verde", udim = {0.4708, 0.6611, 0.0094, 0.0167}},
		{n = "Selector4Estado", t = "txt", a = "C", r = {928, 710, 130, 26}, text = "Completado", style = "pie", color = "verde", align = "l", size = 18, udim = {0.4833, 0.6574, 0.0677, 0.0241}},
		{n = "RecordAvatar", t = "avatar", a = "C", r = {288, 768, 40, 40}, udim = {0.15, 0.7111, 0.0208, 0.037}},
		{n = "RecordTexto", t = "txt", a = "C", r = {340, 768, 732, 40}, text = "Récord: Atheus · 30 ms de precisión", style = "cuerpo", color = "texto_2", align = "l", udim = {0.1771, 0.7111, 0.3812, 0.037}},
		{n = "Credito", t = "txt", a = "C", r = {288, 812, 784, 28}, text = "Música: “Daily Morning Uplift” · RFM Music", style = "pie", color = "texto_3", align = "l", udim = {0.15, 0.7519, 0.4083, 0.0259}},
		{n = "NivelEtiqueta", t = "txt", a = "C", r = {1120, 208, 512, 24}, text = "NIVEL 1 · MONTAÑAS Y PRIMAVERA", style = "etiqueta", color = "oro", align = "l", udim = {0.5833, 0.1926, 0.2667, 0.0222}},
		{n = "NivelNombre", t = "txt", a = "C", r = {1120, 234, 512, 64}, text = "Primera Luz", style = "display", color = "texto_1", align = "l", udim = {0.5833, 0.2167, 0.2667, 0.0593}},
		{n = "NivelSub", t = "txt", a = "C", r = {1120, 302, 512, 32}, text = "Del lago al amanecer, por las mesetas del valle", style = "cuerpo", color = "texto_2", align = "l", udim = {0.5833, 0.2796, 0.2667, 0.0296}},
		{n = "Dato1", t = "img", a = "C", r = {1120, 352, 160, 96}, piece = "tarjeta_dato", udim = {0.5833, 0.3259, 0.0833, 0.0889}},
		{n = "Dato1Etiqueta", t = "txt", a = "C", r = {1136, 364, 140, 24}, text = "DIFICULTAD", style = "etiqueta", color = "texto_3", align = "l", udim = {0.5917, 0.337, 0.0729, 0.0222}},
		{n = "Dificultad", t = "estrellas", a = "C", r = {1136, 400, 128, 24}, value = 1, max = 5, udim = {0.5917, 0.3704, 0.0667, 0.0222}},
		{n = "Dato2", t = "img", a = "C", r = {1296, 352, 160, 96}, piece = "tarjeta_dato", udim = {0.675, 0.3259, 0.0833, 0.0889}},
		{n = "Dato2Etiqueta", t = "txt", a = "C", r = {1312, 364, 140, 24}, text = "DURACIÓN", style = "etiqueta", color = "texto_3", align = "l", udim = {0.6833, 0.337, 0.0729, 0.0222}},
		{n = "Dato2Valor", t = "txt", a = "C", r = {1312, 390, 140, 44}, text = "1:55", style = "h2", color = "texto_1", align = "l", udim = {0.6833, 0.3611, 0.0729, 0.0407}},
		{n = "Dato3", t = "img", a = "C", r = {1472, 352, 160, 96}, piece = "tarjeta_dato", udim = {0.7667, 0.3259, 0.0833, 0.0889}},
		{n = "Dato3Etiqueta", t = "txt", a = "C", r = {1488, 364, 140, 24}, text = "RITMO", style = "etiqueta", color = "texto_3", align = "l", udim = {0.775, 0.337, 0.0729, 0.0222}},
		{n = "Dato3Valor", t = "txt", a = "C", r = {1488, 390, 140, 44}, text = "105 BPM", style = "h2", color = "texto_1", align = "l", udim = {0.775, 0.3611, 0.0729, 0.0407}},
		{n = "ProgresoEtiqueta", t = "txt", a = "C", r = {1120, 468, 300, 32}, text = "Progreso", style = "cuerpo", color = "texto_2", align = "l", udim = {0.5833, 0.4333, 0.1562, 0.0296}},
		{n = "ProgresoValor", t = "txt", a = "C", r = {1432, 468, 200, 32}, text = "100 %", style = "h3", color = "oro", align = "r", udim = {0.7458, 0.4333, 0.1042, 0.0296}},
		{n = "Progreso", t = "barra", a = "C", r = {1120, 508, 512, 12}, value = 1.0, udim = {0.5833, 0.4704, 0.2667, 0.0111}},
		{n = "ProgresoNota", t = "txt", a = "C", r = {1120, 528, 512, 28}, text = "Perfecto: todo recogido", style = "pie", color = "verde", align = "l", udim = {0.5833, 0.4889, 0.2667, 0.0259}},
		{n = "GemasIcono", t = "ico", a = "C", r = {1120, 576, 32, 32}, icon = "diamante", tint = "oro", udim = {0.5833, 0.5333, 0.0167, 0.0296}},
		{n = "GemasValor", t = "txt", a = "C", r = {1164, 568, 140, 48}, text = "10 / 10", style = "h3", color = "texto_1", align = "l", udim = {0.6062, 0.5259, 0.0729, 0.0444}},
		{n = "CoronasEtiqueta", t = "txt", a = "C", r = {1352, 568, 120, 48}, text = "Coronas", style = "cuerpo", color = "texto_2", align = "l", udim = {0.7042, 0.5259, 0.0625, 0.0444}},
		{n = "Corona1", t = "ico", a = "C", r = {1488, 576, 32, 32}, icon = "corona", tint = "oro", udim = {0.775, 0.5333, 0.0167, 0.0296}},
		{n = "Corona2", t = "ico", a = "C", r = {1536, 576, 32, 32}, icon = "corona", tint = "oro", udim = {0.8, 0.5333, 0.0167, 0.0296}},
		{n = "Corona3", t = "ico", a = "C", r = {1584, 576, 32, 32}, icon = "corona", tint = "oro", udim = {0.825, 0.5333, 0.0167, 0.0296}},
		{n = "Guias", t = "btn", a = "C", r = {1120, 632, 248, 64}, piece = "boton_fantasma", text = "Guías: no", icon = "guia", style = "cuerpo", color = "texto_1", id = "AlternarGuias", udim = {0.5833, 0.5852, 0.1292, 0.0593}},
		{n = "Linea", t = "btn", a = "C", r = {1384, 632, 248, 64}, piece = "boton_fantasma", text = "Línea", icon = "linea", style = "cuerpo", color = "texto_1", id = "ElegirLinea", udim = {0.7208, 0.5852, 0.1292, 0.0593}},
		{n = "JugarNivel", t = "btn", a = "C", r = {1120, 728, 512, 112}, piece = "boton_primario", text = "JUGAR", icon = "jugar", style = "h2", color = "oscuro", id = "JugarNivel", udim = {0.5833, 0.6741, 0.2667, 0.1037}},
	},
	comunidad = {
		{n = "Fondo", t = "img", a = "FULL", r = {0, 0, 1920, 1080}, piece = "fondo_menu", udim = {0.0, 0.0, 1.0, 1.0}},
		{n = "ChipJugador", t = "img", a = "L", r = {664, 32, 456, 104}, piece = "hud_pildora", udim = {0.3458, 0.0296, 0.2375, 0.0963}},
		{n = "ChipAvatar", t = "avatar", a = "L", r = {684, 48, 72, 72}, udim = {0.3563, 0.0444, 0.0375, 0.0667}},
		{n = "ChipNombre", t = "txt", a = "L", r = {776, 46, 320, 36}, text = "Atheus", style = "h3", color = "texto_1", align = "l", udim = {0.4042, 0.0426, 0.1667, 0.0333}},
		{n = "ChipEstado", t = "txt", a = "L", r = {776, 82, 320, 28}, text = "Solo tú en el servidor", style = "pie", color = "texto_2", align = "l", udim = {0.4042, 0.0759, 0.1667, 0.0259}},
		{n = "Plaza", t = "btn", a = "R", r = {1648, 32, 240, 104}, piece = "boton_secundario", text = "Plaza", icon = "casa", style = "h3", color = "texto_1", id = "IrPlaza", udim = {0.8583, 0.0296, 0.125, 0.0963}},
		{n = "Panel", t = "img", a = "C", r = {240, 160, 1440, 728}, piece = "panel_principal", udim = {0.125, 0.1481, 0.75, 0.6741}},
		{n = "BarraPestanas", t = "img", a = "C", r = {488, 920, 944, 128}, piece = "barra_pestanas", udim = {0.2542, 0.8519, 0.4917, 0.1185}},
		{n = "Pestana_Niveles", t = "btn", a = "C", r = {504, 932, 176, 104}, piece = nil, text = "Niveles", icon = "niveles", style = "pie", color = "texto_2", id = "Pestana1", layout = "vertical", icon_tint = "texto_2", udim = {0.2625, 0.863, 0.0917, 0.0963}},
		{n = "Pestana_Comunidad_Fondo", t = "img", a = "C", r = {688, 932, 176, 104}, piece = "pestana_seleccionada", udim = {0.3583, 0.863, 0.0917, 0.0963}},
		{n = "Pestana_Comunidad_Indicador", t = "img", a = "C", r = {752, 1024, 48, 6}, piece = "indicador_pestana", udim = {0.3917, 0.9481, 0.025, 0.0056}},
		{n = "Pestana_Comunidad", t = "btn", a = "C", r = {688, 932, 176, 104}, piece = nil, text = "Comunidad", icon = "comunidad", style = "pie", color = "oro", id = "Pestana2", layout = "vertical", icon_tint = "oro", udim = {0.3583, 0.863, 0.0917, 0.0963}},
		{n = "Pestana_Récords", t = "btn", a = "C", r = {872, 932, 176, 104}, piece = nil, text = "Récords", icon = "records", style = "pie", color = "texto_2", id = "Pestana3", layout = "vertical", icon_tint = "texto_2", udim = {0.4542, 0.863, 0.0917, 0.0963}},
		{n = "Pestana_Perfil", t = "btn", a = "C", r = {1056, 932, 176, 104}, piece = nil, text = "Perfil", icon = "perfil", style = "pie", color = "texto_2", id = "Pestana4", layout = "vertical", icon_tint = "texto_2", udim = {0.55, 0.863, 0.0917, 0.0963}},
		{n = "Pestana_Editor", t = "btn", a = "C", r = {1240, 932, 176, 104}, piece = nil, text = "Editor", icon = "editor", style = "pie", color = "texto_2", id = "Pestana5", layout = "vertical", icon_tint = "texto_2", udim = {0.6458, 0.863, 0.0917, 0.0963}},
		{n = "Titulo", t = "txt", a = "C", r = {288, 208, 1344, 48}, text = "Comunidad", style = "h1", color = "texto_1", align = "l", udim = {0.15, 0.1926, 0.7, 0.0444}},
		{n = "Sub", t = "txt", a = "C", r = {288, 260, 1344, 32}, text = "La sala de los niveles de los jugadores abre pronto.", style = "cuerpo", color = "texto_2", align = "l", udim = {0.15, 0.2407, 0.7, 0.0296}},
		{n = "Tarjeta1", t = "img", a = "C", r = {288, 344, 416, 440}, piece = "tarjeta", udim = {0.15, 0.3185, 0.2167, 0.4074}},
		{n = "Tarjeta1Icono", t = "ico", a = "C", r = {448, 416, 96, 96}, icon = "linea", tint = "texto_3", udim = {0.2333, 0.3852, 0.05, 0.0889}},
		{n = "Tarjeta1Titulo", t = "txt", a = "C", r = {288, 544, 416, 40}, text = "Próximamente", style = "h2", color = "texto_3", align = "c", udim = {0.15, 0.5037, 0.2167, 0.037}},
		{n = "Tarjeta1Sub", t = "txt", a = "C", r = {320, 592, 352, 32}, text = "Niveles de la comunidad", style = "cuerpo", color = "texto_3", align = "c", udim = {0.1667, 0.5481, 0.1833, 0.0296}},
		{n = "Tarjeta2", t = "img", a = "C", r = {752, 344, 416, 440}, piece = "tarjeta_punteada", udim = {0.3917, 0.3185, 0.2167, 0.4074}},
		{n = "Tarjeta2Icono", t = "ico", a = "C", r = {912, 416, 96, 96}, icon = "linea", tint = "oro", udim = {0.475, 0.3852, 0.05, 0.0889}},
		{n = "Tarjeta2Titulo", t = "txt", a = "C", r = {752, 544, 416, 40}, text = "Tu nivel aquí", style = "h2", color = "texto_1", align = "c", udim = {0.3917, 0.5037, 0.2167, 0.037}},
		{n = "Tarjeta2Sub", t = "txt", a = "C", r = {784, 592, 352, 32}, text = "Crea uno en el Editor", style = "cuerpo", color = "texto_2", align = "c", udim = {0.4083, 0.5481, 0.1833, 0.0296}},
		{n = "IrEditor", t = "btn", a = "C", r = {832, 664, 256, 80}, piece = "boton_secundario", text = "Ir al Editor", icon = "editor", style = "h3", color = "texto_1", id = "Pestana5", udim = {0.4333, 0.6148, 0.1333, 0.0741}},
		{n = "Tarjeta3", t = "img", a = "C", r = {1216, 344, 416, 440}, piece = "tarjeta", udim = {0.6333, 0.3185, 0.2167, 0.4074}},
		{n = "Tarjeta3Icono", t = "ico", a = "C", r = {1376, 416, 96, 96}, icon = "linea", tint = "texto_3", udim = {0.7167, 0.3852, 0.05, 0.0889}},
		{n = "Tarjeta3Titulo", t = "txt", a = "C", r = {1216, 544, 416, 40}, text = "Próximamente", style = "h2", color = "texto_3", align = "c", udim = {0.6333, 0.5037, 0.2167, 0.037}},
		{n = "Tarjeta3Sub", t = "txt", a = "C", r = {1248, 592, 352, 32}, text = "Niveles de la comunidad", style = "cuerpo", color = "texto_3", align = "c", udim = {0.65, 0.5481, 0.1833, 0.0296}},
	},
	records = {
		{n = "Fondo", t = "img", a = "FULL", r = {0, 0, 1920, 1080}, piece = "fondo_menu", udim = {0.0, 0.0, 1.0, 1.0}},
		{n = "ChipJugador", t = "img", a = "L", r = {664, 32, 456, 104}, piece = "hud_pildora", udim = {0.3458, 0.0296, 0.2375, 0.0963}},
		{n = "ChipAvatar", t = "avatar", a = "L", r = {684, 48, 72, 72}, udim = {0.3563, 0.0444, 0.0375, 0.0667}},
		{n = "ChipNombre", t = "txt", a = "L", r = {776, 46, 320, 36}, text = "Atheus", style = "h3", color = "texto_1", align = "l", udim = {0.4042, 0.0426, 0.1667, 0.0333}},
		{n = "ChipEstado", t = "txt", a = "L", r = {776, 82, 320, 28}, text = "Solo tú en el servidor", style = "pie", color = "texto_2", align = "l", udim = {0.4042, 0.0759, 0.1667, 0.0259}},
		{n = "Plaza", t = "btn", a = "R", r = {1648, 32, 240, 104}, piece = "boton_secundario", text = "Plaza", icon = "casa", style = "h3", color = "texto_1", id = "IrPlaza", udim = {0.8583, 0.0296, 0.125, 0.0963}},
		{n = "Panel", t = "img", a = "C", r = {240, 160, 1440, 728}, piece = "panel_principal", udim = {0.125, 0.1481, 0.75, 0.6741}},
		{n = "BarraPestanas", t = "img", a = "C", r = {488, 920, 944, 128}, piece = "barra_pestanas", udim = {0.2542, 0.8519, 0.4917, 0.1185}},
		{n = "Pestana_Niveles", t = "btn", a = "C", r = {504, 932, 176, 104}, piece = nil, text = "Niveles", icon = "niveles", style = "pie", color = "texto_2", id = "Pestana1", layout = "vertical", icon_tint = "texto_2", udim = {0.2625, 0.863, 0.0917, 0.0963}},
		{n = "Pestana_Comunidad", t = "btn", a = "C", r = {688, 932, 176, 104}, piece = nil, text = "Comunidad", icon = "comunidad", style = "pie", color = "texto_2", id = "Pestana2", layout = "vertical", icon_tint = "texto_2", udim = {0.3583, 0.863, 0.0917, 0.0963}},
		{n = "Pestana_Récords_Fondo", t = "img", a = "C", r = {872, 932, 176, 104}, piece = "pestana_seleccionada", udim = {0.4542, 0.863, 0.0917, 0.0963}},
		{n = "Pestana_Récords_Indicador", t = "img", a = "C", r = {936, 1024, 48, 6}, piece = "indicador_pestana", udim = {0.4875, 0.9481, 0.025, 0.0056}},
		{n = "Pestana_Récords", t = "btn", a = "C", r = {872, 932, 176, 104}, piece = nil, text = "Récords", icon = "records", style = "pie", color = "oro", id = "Pestana3", layout = "vertical", icon_tint = "oro", udim = {0.4542, 0.863, 0.0917, 0.0963}},
		{n = "Pestana_Perfil", t = "btn", a = "C", r = {1056, 932, 176, 104}, piece = nil, text = "Perfil", icon = "perfil", style = "pie", color = "texto_2", id = "Pestana4", layout = "vertical", icon_tint = "texto_2", udim = {0.55, 0.863, 0.0917, 0.0963}},
		{n = "Pestana_Editor", t = "btn", a = "C", r = {1240, 932, 176, 104}, piece = nil, text = "Editor", icon = "editor", style = "pie", color = "texto_2", id = "Pestana5", layout = "vertical", icon_tint = "texto_2", udim = {0.6458, 0.863, 0.0917, 0.0963}},
		{n = "Titulo", t = "txt", a = "C", r = {288, 208, 1344, 48}, text = "Récords", style = "h1", color = "texto_1", align = "l", udim = {0.15, 0.1926, 0.7, 0.0444}},
		{n = "Sub", t = "txt", a = "C", r = {288, 260, 1344, 32}, text = "La corrida más precisa de cada nivel", style = "cuerpo", color = "texto_2", align = "l", udim = {0.15, 0.2407, 0.7, 0.0296}},
		{n = "Fila1", t = "img", a = "C", r = {288, 320, 1344, 104}, piece = "fila_lista", udim = {0.15, 0.2963, 0.7, 0.0963}},
		{n = "Fila1Rango", t = "img", a = "C", r = {308, 336, 72, 72}, piece = "insignia_rango_1", udim = {0.1604, 0.3111, 0.0375, 0.0667}},
		{n = "Fila1Num", t = "txt", a = "C", r = {308, 336, 72, 72}, text = "01", style = "h3", color = "oscuro", align = "c", udim = {0.1604, 0.3111, 0.0375, 0.0667}},
		{n = "Fila1Avatar", t = "avatar", a = "C", r = {404, 340, 64, 64}, udim = {0.2104, 0.3148, 0.0333, 0.0593}},
		{n = "Fila1Nivel", t = "txt", a = "C", r = {492, 338, 560, 36}, text = "Primera Luz", style = "h3", color = "texto_1", align = "l", udim = {0.2562, 0.313, 0.2917, 0.0333}},
		{n = "Fila1NivelNum", t = "txt", a = "C", r = {492, 376, 560, 28}, text = "Nivel 01", style = "pie", color = "texto_3", align = "l", udim = {0.2562, 0.3481, 0.2917, 0.0259}},
		{n = "Fila1Jugador", t = "txt", a = "C", r = {1048, 350, 380, 44}, text = "Atheus", style = "cuerpo", color = "texto_2", align = "r", udim = {0.5458, 0.3241, 0.1979, 0.0407}},
		{n = "Fila1Ms", t = "txt", a = "C", r = {1448, 346, 160, 52}, text = "30 ms", style = "h2", color = "oro", align = "r", udim = {0.7542, 0.3204, 0.0833, 0.0481}},
		{n = "Fila2", t = "img", a = "C", r = {288, 440, 1344, 104}, piece = "fila_lista", udim = {0.15, 0.4074, 0.7, 0.0963}},
		{n = "Fila2Rango", t = "img", a = "C", r = {308, 456, 72, 72}, piece = "insignia_rango_2", udim = {0.1604, 0.4222, 0.0375, 0.0667}},
		{n = "Fila2Num", t = "txt", a = "C", r = {308, 456, 72, 72}, text = "02", style = "h3", color = "oscuro", align = "c", udim = {0.1604, 0.4222, 0.0375, 0.0667}},
		{n = "Fila2Avatar", t = "avatar", a = "C", r = {404, 460, 64, 64}, udim = {0.2104, 0.4259, 0.0333, 0.0593}},
		{n = "Fila2Nivel", t = "txt", a = "C", r = {492, 458, 560, 36}, text = "Ruta de Ámbar", style = "h3", color = "texto_1", align = "l", udim = {0.2562, 0.4241, 0.2917, 0.0333}},
		{n = "Fila2NivelNum", t = "txt", a = "C", r = {492, 496, 560, 28}, text = "Nivel 02", style = "pie", color = "texto_3", align = "l", udim = {0.2562, 0.4593, 0.2917, 0.0259}},
		{n = "Fila2Jugador", t = "txt", a = "C", r = {1048, 470, 380, 44}, text = "masacradordetroilos", style = "cuerpo", color = "texto_2", align = "r", udim = {0.5458, 0.4352, 0.1979, 0.0407}},
		{n = "Fila2Ms", t = "txt", a = "C", r = {1448, 466, 160, 52}, text = "36 ms", style = "h2", color = "oro", align = "r", udim = {0.7542, 0.4315, 0.0833, 0.0481}},
		{n = "Fila3", t = "img", a = "C", r = {288, 560, 1344, 104}, piece = "fila_lista", udim = {0.15, 0.5185, 0.7, 0.0963}},
		{n = "Fila3Rango", t = "img", a = "C", r = {308, 576, 72, 72}, piece = "insignia_rango_3", udim = {0.1604, 0.5333, 0.0375, 0.0667}},
		{n = "Fila3Num", t = "txt", a = "C", r = {308, 576, 72, 72}, text = "03", style = "h3", color = "oscuro", align = "c", udim = {0.1604, 0.5333, 0.0375, 0.0667}},
		{n = "Fila3Avatar", t = "avatar", a = "C", r = {404, 580, 64, 64}, udim = {0.2104, 0.537, 0.0333, 0.0593}},
		{n = "Fila3Nivel", t = "txt", a = "C", r = {492, 578, 560, 36}, text = "Senda de Escarcha", style = "h3", color = "texto_1", align = "l", udim = {0.2562, 0.5352, 0.2917, 0.0333}},
		{n = "Fila3NivelNum", t = "txt", a = "C", r = {492, 616, 560, 28}, text = "Nivel 03", style = "pie", color = "texto_3", align = "l", udim = {0.2562, 0.5704, 0.2917, 0.0259}},
		{n = "Fila3Jugador", t = "txt", a = "C", r = {1048, 590, 380, 44}, text = "Atheus", style = "cuerpo", color = "texto_2", align = "r", udim = {0.5458, 0.5463, 0.1979, 0.0407}},
		{n = "Fila3Ms", t = "txt", a = "C", r = {1448, 586, 160, 52}, text = "41 ms", style = "h2", color = "oro", align = "r", udim = {0.7542, 0.5426, 0.0833, 0.0481}},
		{n = "Fila4", t = "img", a = "C", r = {288, 680, 1344, 104}, piece = "fila_lista", udim = {0.15, 0.6296, 0.7, 0.0963}},
		{n = "Fila4Rango", t = "img", a = "C", r = {308, 696, 72, 72}, piece = "insignia_rango_n", udim = {0.1604, 0.6444, 0.0375, 0.0667}},
		{n = "Fila4Num", t = "txt", a = "C", r = {308, 696, 72, 72}, text = "04", style = "h3", color = "texto_2", align = "c", udim = {0.1604, 0.6444, 0.0375, 0.0667}},
		{n = "Fila4AvatarVacio", t = "img", a = "C", r = {404, 700, 64, 64}, piece = "avatar_vacio", udim = {0.2104, 0.6481, 0.0333, 0.0593}},
		{n = "Fila4Nivel", t = "txt", a = "C", r = {492, 698, 560, 36}, text = "La Fragua", style = "h3", color = "texto_1", align = "l", udim = {0.2562, 0.6463, 0.2917, 0.0333}},
		{n = "Fila4NivelNum", t = "txt", a = "C", r = {492, 736, 560, 28}, text = "Nivel 04", style = "pie", color = "texto_3", align = "l", udim = {0.2562, 0.6815, 0.2917, 0.0259}},
		{n = "Fila4Vacio", t = "txt", a = "C", r = {1048, 710, 380, 44}, text = "Sin récord todavía", style = "cuerpo", color = "texto_3", align = "r", udim = {0.5458, 0.6574, 0.1979, 0.0407}},
		{n = "Fila4Chip", t = "chip", a = "C", r = {1464, 712, 144, 40}, piece = "chip_oro", text = "Sé el primero", color = "oro", udim = {0.7625, 0.6593, 0.075, 0.037}},
		{n = "Mas", t = "txt", a = "C", r = {288, 800, 1344, 32}, text = "Desliza para ver más niveles", style = "pie", color = "texto_3", align = "c", udim = {0.15, 0.7407, 0.7, 0.0296}},
	},
	perfil = {
		{n = "Fondo", t = "img", a = "FULL", r = {0, 0, 1920, 1080}, piece = "fondo_menu", udim = {0.0, 0.0, 1.0, 1.0}},
		{n = "ChipJugador", t = "img", a = "L", r = {664, 32, 456, 104}, piece = "hud_pildora", udim = {0.3458, 0.0296, 0.2375, 0.0963}},
		{n = "ChipAvatar", t = "avatar", a = "L", r = {684, 48, 72, 72}, udim = {0.3563, 0.0444, 0.0375, 0.0667}},
		{n = "ChipNombre", t = "txt", a = "L", r = {776, 46, 320, 36}, text = "Atheus", style = "h3", color = "texto_1", align = "l", udim = {0.4042, 0.0426, 0.1667, 0.0333}},
		{n = "ChipEstado", t = "txt", a = "L", r = {776, 82, 320, 28}, text = "Solo tú en el servidor", style = "pie", color = "texto_2", align = "l", udim = {0.4042, 0.0759, 0.1667, 0.0259}},
		{n = "Plaza", t = "btn", a = "R", r = {1648, 32, 240, 104}, piece = "boton_secundario", text = "Plaza", icon = "casa", style = "h3", color = "texto_1", id = "IrPlaza", udim = {0.8583, 0.0296, 0.125, 0.0963}},
		{n = "Panel", t = "img", a = "C", r = {240, 160, 1440, 728}, piece = "panel_principal", udim = {0.125, 0.1481, 0.75, 0.6741}},
		{n = "BarraPestanas", t = "img", a = "C", r = {488, 920, 944, 128}, piece = "barra_pestanas", udim = {0.2542, 0.8519, 0.4917, 0.1185}},
		{n = "Pestana_Niveles", t = "btn", a = "C", r = {504, 932, 176, 104}, piece = nil, text = "Niveles", icon = "niveles", style = "pie", color = "texto_2", id = "Pestana1", layout = "vertical", icon_tint = "texto_2", udim = {0.2625, 0.863, 0.0917, 0.0963}},
		{n = "Pestana_Comunidad", t = "btn", a = "C", r = {688, 932, 176, 104}, piece = nil, text = "Comunidad", icon = "comunidad", style = "pie", color = "texto_2", id = "Pestana2", layout = "vertical", icon_tint = "texto_2", udim = {0.3583, 0.863, 0.0917, 0.0963}},
		{n = "Pestana_Récords", t = "btn", a = "C", r = {872, 932, 176, 104}, piece = nil, text = "Récords", icon = "records", style = "pie", color = "texto_2", id = "Pestana3", layout = "vertical", icon_tint = "texto_2", udim = {0.4542, 0.863, 0.0917, 0.0963}},
		{n = "Pestana_Perfil_Fondo", t = "img", a = "C", r = {1056, 932, 176, 104}, piece = "pestana_seleccionada", udim = {0.55, 0.863, 0.0917, 0.0963}},
		{n = "Pestana_Perfil_Indicador", t = "img", a = "C", r = {1120, 1024, 48, 6}, piece = "indicador_pestana", udim = {0.5833, 0.9481, 0.025, 0.0056}},
		{n = "Pestana_Perfil", t = "btn", a = "C", r = {1056, 932, 176, 104}, piece = nil, text = "Perfil", icon = "perfil", style = "pie", color = "oro", id = "Pestana4", layout = "vertical", icon_tint = "oro", udim = {0.55, 0.863, 0.0917, 0.0963}},
		{n = "Pestana_Editor", t = "btn", a = "C", r = {1240, 932, 176, 104}, piece = nil, text = "Editor", icon = "editor", style = "pie", color = "texto_2", id = "Pestana5", layout = "vertical", icon_tint = "texto_2", udim = {0.6458, 0.863, 0.0917, 0.0963}},
		{n = "PerfilAvatar", t = "avatar", a = "C", r = {384, 216, 208, 208}, udim = {0.2, 0.2, 0.1083, 0.1926}},
		{n = "PerfilNombre", t = "txt", a = "C", r = {288, 448, 400, 64}, text = "Atheus", style = "display", color = "texto_1", align = "c", udim = {0.15, 0.4148, 0.2083, 0.0593}},
		{n = "PerfilUsuario", t = "txt", a = "C", r = {288, 512, 400, 28}, text = "@IlAtheusII", style = "pie", color = "texto_3", align = "c", udim = {0.15, 0.4741, 0.2083, 0.0259}},
		{n = "PerfilResumen", t = "txt", a = "C", r = {288, 560, 400, 32}, text = "6 de 7 niveles completados", style = "cuerpo", color = "texto_2", align = "c", udim = {0.15, 0.5185, 0.2083, 0.0296}},
		{n = "PerfilBarra", t = "barra", a = "C", r = {336, 604, 304, 12}, value = 0.8571, udim = {0.175, 0.5593, 0.1583, 0.0111}},
		{n = "PerfilGemaIco", t = "ico", a = "C", r = {400, 636, 28, 28}, icon = "diamante", tint = "oro", udim = {0.2083, 0.5889, 0.0146, 0.0259}},
		{n = "PerfilGemas", t = "txt", a = "C", r = {436, 630, 200, 40}, text = "40 diamantes", style = "cuerpo", color = "texto_2", align = "l", udim = {0.2271, 0.5833, 0.1042, 0.037}},
		{n = "Divisor", t = "img", a = "C", r = {719, 208, 2, 632}, piece = "separador", udim = {0.3745, 0.1926, 0.001, 0.5852}},
		{n = "CifrasEtiqueta", t = "txt", a = "C", r = {752, 208, 600, 24}, text = "TUS CIFRAS", style = "etiqueta", color = "oro", align = "l", udim = {0.3917, 0.1926, 0.3125, 0.0222}},
		{n = "Cifra1", t = "img", a = "C", r = {752, 244, 208, 112}, piece = "tarjeta_dato", udim = {0.3917, 0.2259, 0.1083, 0.1037}},
		{n = "Cifra1Icono", t = "ico", a = "C", r = {768, 260, 24, 24}, icon = "partidas", tint = "texto_2", udim = {0.4, 0.2407, 0.0125, 0.0222}},
		{n = "Cifra1Etiqueta", t = "txt", a = "C", r = {800, 260, 150, 24}, text = "PARTIDAS", style = "etiqueta", color = "texto_3", align = "l", udim = {0.4167, 0.2407, 0.0781, 0.0222}},
		{n = "Cifra1Valor", t = "txt", a = "C", r = {768, 296, 180, 48}, text = "239", style = "h2", color = "texto_1", align = "l", udim = {0.4, 0.2741, 0.0938, 0.0444}},
		{n = "Cifra2", t = "img", a = "C", r = {976, 244, 208, 112}, piece = "tarjeta_dato", udim = {0.5083, 0.2259, 0.1083, 0.1037}},
		{n = "Cifra2Icono", t = "ico", a = "C", r = {992, 260, 24, 24}, icon = "bandera", tint = "texto_2", udim = {0.5167, 0.2407, 0.0125, 0.0222}},
		{n = "Cifra2Etiqueta", t = "txt", a = "C", r = {1024, 260, 150, 24}, text = "COMPLETADAS", style = "etiqueta", color = "texto_3", align = "l", udim = {0.5333, 0.2407, 0.0781, 0.0222}},
		{n = "Cifra2Valor", t = "txt", a = "C", r = {992, 296, 180, 48}, text = "81", style = "h2", color = "texto_1", align = "l", udim = {0.5167, 0.2741, 0.0938, 0.0444}},
		{n = "Cifra3", t = "img", a = "C", r = {1200, 244, 208, 112}, piece = "tarjeta_dato", udim = {0.625, 0.2259, 0.1083, 0.1037}},
		{n = "Cifra3Icono", t = "ico", a = "C", r = {1216, 260, 24, 24}, icon = "caida", tint = "texto_2", udim = {0.6333, 0.2407, 0.0125, 0.0222}},
		{n = "Cifra3Etiqueta", t = "txt", a = "C", r = {1248, 260, 150, 24}, text = "CAÍDAS", style = "etiqueta", color = "texto_3", align = "l", udim = {0.65, 0.2407, 0.0781, 0.0222}},
		{n = "Cifra3Valor", t = "txt", a = "C", r = {1216, 296, 180, 48}, text = "158", style = "h2", color = "texto_1", align = "l", udim = {0.6333, 0.2741, 0.0938, 0.0444}},
		{n = "Cifra4", t = "img", a = "C", r = {1424, 244, 208, 112}, piece = "tarjeta_dato", udim = {0.7417, 0.2259, 0.1083, 0.1037}},
		{n = "Cifra4Icono", t = "ico", a = "C", r = {1440, 260, 24, 24}, icon = "corona", tint = "texto_2", udim = {0.75, 0.2407, 0.0125, 0.0222}},
		{n = "Cifra4Etiqueta", t = "txt", a = "C", r = {1472, 260, 150, 24}, text = "CORONAS", style = "etiqueta", color = "texto_3", align = "l", udim = {0.7667, 0.2407, 0.0781, 0.0222}},
		{n = "Cifra4Valor", t = "txt", a = "C", r = {1440, 296, 180, 48}, text = "18", style = "h2", color = "texto_1", align = "l", udim = {0.75, 0.2741, 0.0938, 0.0444}},
		{n = "Cifra5", t = "img", a = "C", r = {752, 372, 208, 112}, piece = "tarjeta_dato", udim = {0.3917, 0.3444, 0.1083, 0.1037}},
		{n = "Cifra5Icono", t = "ico", a = "C", r = {768, 388, 24, 24}, icon = "nota", tint = "texto_2", udim = {0.4, 0.3593, 0.0125, 0.0222}},
		{n = "Cifra5Etiqueta", t = "txt", a = "C", r = {800, 388, 150, 24}, text = "NOTAS GANADAS", style = "etiqueta", color = "texto_3", align = "l", udim = {0.4167, 0.3593, 0.0781, 0.0222}},
		{n = "Cifra5Valor", t = "txt", a = "C", r = {768, 424, 180, 48}, text = "8 819", style = "h2", color = "texto_1", align = "l", udim = {0.4, 0.3926, 0.0938, 0.0444}},
		{n = "Cifra6", t = "img", a = "C", r = {976, 372, 208, 112}, piece = "tarjeta_dato", udim = {0.5083, 0.3444, 0.1083, 0.1037}},
		{n = "Cifra6Icono", t = "ico", a = "C", r = {992, 388, 24, 24}, icon = "logros", tint = "texto_2", udim = {0.5167, 0.3593, 0.0125, 0.0222}},
		{n = "Cifra6Etiqueta", t = "txt", a = "C", r = {1024, 388, 150, 24}, text = "LOGROS", style = "etiqueta", color = "texto_3", align = "l", udim = {0.5333, 0.3593, 0.0781, 0.0222}},
		{n = "Cifra6Valor", t = "txt", a = "C", r = {992, 424, 180, 48}, text = "16 / 17", style = "h2", color = "texto_1", align = "l", udim = {0.5167, 0.3926, 0.0938, 0.0444}},
		{n = "Cifra7", t = "img", a = "C", r = {1200, 372, 208, 112}, piece = "tarjeta_dato", udim = {0.625, 0.3444, 0.1083, 0.1037}},
		{n = "Cifra7Icono", t = "ico", a = "C", r = {1216, 388, 24, 24}, icon = "fuego", tint = "texto_2", udim = {0.6333, 0.3593, 0.0125, 0.0222}},
		{n = "Cifra7Etiqueta", t = "txt", a = "C", r = {1248, 388, 150, 24}, text = "RACHA DEL COFRE", style = "etiqueta", color = "texto_3", align = "l", udim = {0.65, 0.3593, 0.0781, 0.0222}},
		{n = "Cifra7Valor", t = "txt", a = "C", r = {1216, 424, 180, 48}, text = "1", style = "h2", color = "texto_1", align = "l", udim = {0.6333, 0.3926, 0.0938, 0.0444}},
		{n = "Cifra8", t = "img", a = "C", r = {1424, 372, 208, 112}, piece = "tarjeta_dato", udim = {0.7417, 0.3444, 0.1083, 0.1037}},
		{n = "Cifra8Icono", t = "ico", a = "C", r = {1440, 388, 24, 24}, icon = "fama", tint = "texto_2", udim = {0.75, 0.3593, 0.0125, 0.0222}},
		{n = "Cifra8Etiqueta", t = "txt", a = "C", r = {1472, 388, 150, 24}, text = "PUNTOS DE FAMA", style = "etiqueta", color = "texto_3", align = "l", udim = {0.7667, 0.3593, 0.0781, 0.0222}},
		{n = "Cifra8Valor", t = "txt", a = "C", r = {1440, 424, 180, 48}, text = "306", style = "h2", color = "texto_1", align = "l", udim = {0.75, 0.3926, 0.0938, 0.0444}},
		{n = "AjustesEtiqueta", t = "txt", a = "C", r = {752, 524, 600, 24}, text = "AJUSTES", style = "etiqueta", color = "oro", align = "l", udim = {0.3917, 0.4852, 0.3125, 0.0222}},
		{n = "AjusteGuia", t = "img", a = "C", r = {752, 560, 880, 104}, piece = "fila_lista", udim = {0.3917, 0.5185, 0.4583, 0.0963}},
		{n = "AjusteGuiaTitulo", t = "txt", a = "C", r = {776, 578, 600, 36}, text = "Guía de giros", style = "h3", color = "texto_1", align = "l", udim = {0.4042, 0.5352, 0.3125, 0.0333}},
		{n = "AjusteGuiaSub", t = "txt", a = "C", r = {776, 618, 600, 28}, text = "Apagada · muestra una ayuda antes de cada giro", style = "pie", color = "texto_3", align = "l", udim = {0.4042, 0.5722, 0.3125, 0.0259}},
		{n = "AjusteGuiaToggle", t = "toggle", a = "C", r = {1512, 584, 96, 56}, value = false, id = "AlternarGuiaGiros", udim = {0.7875, 0.5407, 0.05, 0.0519}},
		{n = "AjusteMusica", t = "img", a = "C", r = {752, 680, 880, 104}, piece = "fila_lista", udim = {0.3917, 0.6296, 0.4583, 0.0963}},
		{n = "AjusteMusicaIco", t = "ico", a = "C", r = {776, 712, 40, 40}, icon = "volumen", tint = "texto_2", udim = {0.4042, 0.6593, 0.0208, 0.037}},
		{n = "AjusteMusicaTitulo", t = "txt", a = "C", r = {832, 698, 200, 36}, text = "Música", style = "h3", color = "texto_1", align = "l", udim = {0.4333, 0.6463, 0.1042, 0.0333}},
		{n = "AjusteMusicaValor", t = "txt", a = "C", r = {832, 738, 200, 28}, text = "70 %", style = "pie", color = "texto_3", align = "l", udim = {0.4333, 0.6833, 0.1042, 0.0259}},
		{n = "AjusteMusicaSlider", t = "slider", a = "C", r = {1072, 724, 536, 16}, value = 0.7, id = "VolumenMusica", udim = {0.5583, 0.6704, 0.2792, 0.0148}},
	},
	editor = {
		{n = "Fondo", t = "img", a = "FULL", r = {0, 0, 1920, 1080}, piece = "fondo_menu", udim = {0.0, 0.0, 1.0, 1.0}},
		{n = "ChipJugador", t = "img", a = "L", r = {664, 32, 456, 104}, piece = "hud_pildora", udim = {0.3458, 0.0296, 0.2375, 0.0963}},
		{n = "ChipAvatar", t = "avatar", a = "L", r = {684, 48, 72, 72}, udim = {0.3563, 0.0444, 0.0375, 0.0667}},
		{n = "ChipNombre", t = "txt", a = "L", r = {776, 46, 320, 36}, text = "Atheus", style = "h3", color = "texto_1", align = "l", udim = {0.4042, 0.0426, 0.1667, 0.0333}},
		{n = "ChipEstado", t = "txt", a = "L", r = {776, 82, 320, 28}, text = "Solo tú en el servidor", style = "pie", color = "texto_2", align = "l", udim = {0.4042, 0.0759, 0.1667, 0.0259}},
		{n = "Plaza", t = "btn", a = "R", r = {1648, 32, 240, 104}, piece = "boton_secundario", text = "Plaza", icon = "casa", style = "h3", color = "texto_1", id = "IrPlaza", udim = {0.8583, 0.0296, 0.125, 0.0963}},
		{n = "Panel", t = "img", a = "C", r = {240, 160, 1440, 728}, piece = "panel_principal", udim = {0.125, 0.1481, 0.75, 0.6741}},
		{n = "BarraPestanas", t = "img", a = "C", r = {488, 920, 944, 128}, piece = "barra_pestanas", udim = {0.2542, 0.8519, 0.4917, 0.1185}},
		{n = "Pestana_Niveles", t = "btn", a = "C", r = {504, 932, 176, 104}, piece = nil, text = "Niveles", icon = "niveles", style = "pie", color = "texto_2", id = "Pestana1", layout = "vertical", icon_tint = "texto_2", udim = {0.2625, 0.863, 0.0917, 0.0963}},
		{n = "Pestana_Comunidad", t = "btn", a = "C", r = {688, 932, 176, 104}, piece = nil, text = "Comunidad", icon = "comunidad", style = "pie", color = "texto_2", id = "Pestana2", layout = "vertical", icon_tint = "texto_2", udim = {0.3583, 0.863, 0.0917, 0.0963}},
		{n = "Pestana_Récords", t = "btn", a = "C", r = {872, 932, 176, 104}, piece = nil, text = "Récords", icon = "records", style = "pie", color = "texto_2", id = "Pestana3", layout = "vertical", icon_tint = "texto_2", udim = {0.4542, 0.863, 0.0917, 0.0963}},
		{n = "Pestana_Perfil", t = "btn", a = "C", r = {1056, 932, 176, 104}, piece = nil, text = "Perfil", icon = "perfil", style = "pie", color = "texto_2", id = "Pestana4", layout = "vertical", icon_tint = "texto_2", udim = {0.55, 0.863, 0.0917, 0.0963}},
		{n = "Pestana_Editor_Fondo", t = "img", a = "C", r = {1240, 932, 176, 104}, piece = "pestana_seleccionada", udim = {0.6458, 0.863, 0.0917, 0.0963}},
		{n = "Pestana_Editor_Indicador", t = "img", a = "C", r = {1304, 1024, 48, 6}, piece = "indicador_pestana", udim = {0.6792, 0.9481, 0.025, 0.0056}},
		{n = "Pestana_Editor", t = "btn", a = "C", r = {1240, 932, 176, 104}, piece = nil, text = "Editor", icon = "editor", style = "pie", color = "oro", id = "Pestana5", layout = "vertical", icon_tint = "oro", udim = {0.6458, 0.863, 0.0917, 0.0963}},
		{n = "Titulo", t = "txt", a = "C", r = {288, 208, 1344, 48}, text = "Editor", style = "h1", color = "texto_1", align = "l", scroll = true, udim = {0.15, 0.1926, 0.7, 0.0444}},
		{n = "Sub", t = "txt", a = "C", r = {288, 260, 1344, 32}, text = "Tus niveles se guardan en el servidor: desde Studio o desde el juego publicado.", style = "cuerpo", color = "texto_2", align = "l", scroll = true, udim = {0.15, 0.2407, 0.7, 0.0296}},
		{n = "NuevoNivel", t = "btn", a = "C", r = {288, 320, 1344, 104}, piece = "boton_primario", text = "Nivel nuevo (lienzo en blanco)", icon = "mas", style = "h3", color = "oscuro", id = "NuevoNivel", scroll = true, udim = {0.15, 0.2963, 0.7, 0.0963}},
		{n = "CopiarElegido", t = "btn", a = "C", r = {288, 440, 1344, 88}, piece = "boton_secundario", text = "Empezar copiando el nivel elegido", icon = "copiar", style = "h3", color = "texto_1", id = "CopiarElegido", scroll = true, udim = {0.15, 0.4074, 0.7, 0.0815}},
		{n = "Codigo", t = "img", a = "C", r = {288, 552, 1024, 88}, piece = "campo_texto", scroll = true, udim = {0.15, 0.5111, 0.5333, 0.0815}},
		{n = "CodigoIcono", t = "ico", a = "C", r = {312, 580, 32, 32}, icon = "codigo", tint = "texto_3", scroll = true, udim = {0.1625, 0.537, 0.0167, 0.0296}},
		{n = "CodigoCampo", t = "input", a = "C", r = {360, 552, 940, 88}, placeholder = "Código de un amigo (ABC-123)", style = "cuerpo", color = "texto_1", scroll = true, udim = {0.1875, 0.5111, 0.4896, 0.0815}},
		{n = "AbrirCodigo", t = "btn", a = "C", r = {1328, 552, 304, 88}, piece = "boton_secundario", text = "Abrir código", icon = nil, style = "h3", color = "texto_1", id = "AbrirCodigo", scroll = true, udim = {0.6917, 0.5111, 0.1583, 0.0815}},
		{n = "TusNiveles", t = "txt", a = "C", r = {288, 672, 600, 24}, text = "TUS NIVELES · 3", style = "etiqueta", color = "texto_3", align = "l", scroll = true, udim = {0.15, 0.6222, 0.3125, 0.0222}},
		{n = "Nivel1", t = "img", a = "C", r = {288, 712, 1344, 112}, piece = "fila_lista", scroll = true, udim = {0.15, 0.6593, 0.7, 0.1037}},
		{n = "Nivel1Nombre", t = "txt", a = "C", r = {312, 730, 600, 36}, text = "Nivel nuevo", style = "h3", color = "texto_1", align = "l", scroll = true, udim = {0.1625, 0.6759, 0.3125, 0.0333}},
		{n = "Nivel1Fecha", t = "txt", a = "C", r = {312, 772, 600, 28}, text = "Guardado 13/11/2026 · 16:48", style = "pie", color = "texto_3", align = "l", scroll = true, udim = {0.1625, 0.7148, 0.3125, 0.0259}},
		{n = "Nivel1Editar", t = "btn", a = "C", r = {1172, 732, 176, 72}, piece = "boton_secundario", text = "Editar", icon = "editor", style = "h3", color = "oro", id = "Editar1", scroll = true, udim = {0.6104, 0.6778, 0.0917, 0.0667}},
		{n = "Nivel1Jugar", t = "btn", a = "C", r = {1364, 732, 160, 72}, piece = "boton_fantasma", text = "Jugar", icon = "jugar", style = "h3", color = "texto_1", id = "Jugar1", scroll = true, udim = {0.7104, 0.6778, 0.0833, 0.0667}},
		{n = "Nivel1Mas", t = "btn", a = "C", r = {1540, 732, 72, 72}, piece = "boton_fantasma", text = "", icon = "mas_opciones", style = "h3", color = "texto_1", id = "Opciones1", scroll = true, udim = {0.8021, 0.6778, 0.0375, 0.0667}},
		{n = "Nivel2", t = "img", a = "C", r = {288, 840, 1344, 112}, piece = "fila_lista", scroll = true, udim = {0.15, 0.7778, 0.7, 0.1037}},
		{n = "Nivel2Nombre", t = "txt", a = "C", r = {312, 858, 600, 36}, text = "si", style = "h3", color = "texto_1", align = "l", scroll = true, udim = {0.1625, 0.7944, 0.3125, 0.0333}},
		{n = "Nivel2Fecha", t = "txt", a = "C", r = {312, 900, 600, 28}, text = "Guardado 13/11/2026 · 00:47", style = "pie", color = "texto_3", align = "l", scroll = true, udim = {0.1625, 0.8333, 0.3125, 0.0259}},
		{n = "Nivel2Editar", t = "btn", a = "C", r = {1172, 860, 176, 72}, piece = "boton_secundario", text = "Editar", icon = "editor", style = "h3", color = "oro", id = "Editar2", scroll = true, udim = {0.6104, 0.7963, 0.0917, 0.0667}},
		{n = "Nivel2Jugar", t = "btn", a = "C", r = {1364, 860, 160, 72}, piece = "boton_fantasma", text = "Jugar", icon = "jugar", style = "h3", color = "texto_1", id = "Jugar2", scroll = true, udim = {0.7104, 0.7963, 0.0833, 0.0667}},
		{n = "Nivel2Mas", t = "btn", a = "C", r = {1540, 860, 72, 72}, piece = "boton_fantasma", text = "", icon = "mas_opciones", style = "h3", color = "texto_1", id = "Opciones2", scroll = true, udim = {0.8021, 0.7963, 0.0375, 0.0667}},
		{n = "Nivel3", t = "img", a = "C", r = {288, 968, 1344, 112}, piece = "fila_lista", scroll = true, udim = {0.15, 0.8963, 0.7, 0.1037}},
		{n = "Nivel3Nombre", t = "txt", a = "C", r = {312, 986, 600, 36}, text = "Nivel nuevo", style = "h3", color = "texto_1", align = "l", scroll = true, udim = {0.1625, 0.913, 0.3125, 0.0333}},
		{n = "Nivel3Fecha", t = "txt", a = "C", r = {312, 1028, 600, 28}, text = "Guardado 12/11/2026 · 19:05", style = "pie", color = "texto_3", align = "l", scroll = true, udim = {0.1625, 0.9519, 0.3125, 0.0259}},
		{n = "Nivel3Editar", t = "btn", a = "C", r = {1172, 988, 176, 72}, piece = "boton_secundario", text = "Editar", icon = "editor", style = "h3", color = "oro", id = "Editar3", scroll = true, udim = {0.6104, 0.9148, 0.0917, 0.0667}},
		{n = "Nivel3Jugar", t = "btn", a = "C", r = {1364, 988, 160, 72}, piece = "boton_fantasma", text = "Jugar", icon = "jugar", style = "h3", color = "texto_1", id = "Jugar3", scroll = true, udim = {0.7104, 0.9148, 0.0833, 0.0667}},
		{n = "Nivel3Mas", t = "btn", a = "C", r = {1540, 988, 72, 72}, piece = "boton_fantasma", text = "", icon = "mas_opciones", style = "h3", color = "texto_1", id = "Opciones3", scroll = true, udim = {0.8021, 0.9148, 0.0375, 0.0667}},
	},
}
-- Plantillas superpuestas
C.DIALOGO_BORRAR = {
		{n = "Velo", t = "velo", a = "FULL", r = {0, 0, 1920, 1080}, udim = {0.0, 0.0, 1.0, 1.0}},
		{n = "Dialogo", t = "img", a = "C", r = {600, 312, 720, 424}, piece = "panel_principal", udim = {0.3125, 0.2889, 0.375, 0.3926}},
		{n = "DialogoIcono", t = "ico", a = "C", r = {656, 368, 48, 48}, icon = "papelera", tint = "rojo", udim = {0.3417, 0.3407, 0.025, 0.0444}},
		{n = "DialogoTitulo", t = "txt", a = "C", r = {720, 364, 560, 56}, text = "¿Borrar «si»?", style = "h1", color = "texto_1", align = "l", udim = {0.375, 0.337, 0.2917, 0.0519}},
		{n = "DialogoTexto", t = "txt", a = "C", r = {656, 440, 608, 96}, text = "Se borrarán el nivel y su código. Esta acción no se puede deshacer.", style = "cuerpo", color = "texto_2", align = "l", wrap = true, udim = {0.3417, 0.4074, 0.3167, 0.0889}},
		{n = "Cancelar", t = "btn", a = "C", r = {656, 600, 296, 96}, piece = "boton_secundario", text = "Cancelar", icon = nil, style = "h3", color = "texto_1", id = "Cancelar", udim = {0.3417, 0.5556, 0.1542, 0.0889}},
		{n = "ConfirmarBorrar", t = "btn", a = "C", r = {968, 600, 296, 96}, piece = "boton_destructivo", text = "Borrar", icon = "papelera", style = "h3", color = "texto_1", id = "ConfirmarBorrar", udim = {0.5042, 0.5556, 0.1542, 0.0889}},
	}
C.MENU_OPCIONES = {
		{n = "Menu", t = "img", a = "C", r = {1252, 492, 360, 232}, piece = "menu_flotante", udim = {0.6521, 0.4556, 0.1875, 0.2148}},
		{n = "Menu_Hacer oficial", t = "btn", a = "C", r = {1260, 508, 344, 64}, piece = nil, text = "Hacer oficial", icon = "bandera", style = "cuerpo", color = "texto_1", id = "Menu1", icon_tint = "texto_1", layout = "left", udim = {0.6562, 0.4704, 0.1792, 0.0593}},
		{n = "Menu_Copiar código", t = "btn", a = "C", r = {1260, 572, 344, 64}, piece = nil, text = "Copiar código", icon = "codigo", style = "cuerpo", color = "texto_1", id = "Menu2", icon_tint = "texto_1", layout = "left", udim = {0.6562, 0.5296, 0.1792, 0.0593}},
		{n = "MenuSep", t = "img", a = "C", r = {1268, 638, 328, 2}, piece = "separador", udim = {0.6604, 0.5907, 0.1708, 0.0019}},
		{n = "Menu_Borrar", t = "btn", a = "C", r = {1260, 644, 344, 64}, piece = nil, text = "Borrar", icon = "papelera", style = "cuerpo", color = "rojo", id = "Menu3", icon_tint = "rojo", layout = "left", udim = {0.6562, 0.5963, 0.1792, 0.0593}},
	} -- posicion de ejemplo (fila 2); UIKit lo mueve junto al botón ⋯
return C