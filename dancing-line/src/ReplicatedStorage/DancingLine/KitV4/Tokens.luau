--[[
	Tokens  (ModuleScript)  ->  ReplicatedStorage/KitV4/Tokens                                  · KIT UNIVERSAL v4 · Mixing Line
	Fuente única de verdad del estilo "escenario ilustrado" (Ofertas v2, Premium v3, UI v3 y todo lo v4).
	Px = px de DISEÑO sobre un marco 1920x1080 (se escala con UIScale, k = min(ancho/1920, alto/1080)).

	REGLAS QUE NO SE ROMPEN
	  1. UN solo botón dorado (primario) por pantalla = la acción principal. Todo lo demás: madera (secundario) o fantasma.
	  2. Rojo de cera = valor (sellos) o PELIGRO (Borrar). Nunca para adornar.
	  3. Verde = conseguido / tuyo / activo. Morado = premium / títulos.
	  4. Títulos con BitmapText (oro o crema). Cuerpo con BuilderSans. Botones con FredokaOne.
	  5. Nada de datos falsos: ni precios inventados, ni contadores que se reinician, ni descuentos sin ancla real.
	  6. Movimiento corto (100-500 ms). Los bucles de ambiente (rayos, latido) son lentos y se apagan con Movimiento reducido.
]]
local T = {}

T.Color = {
	-- superficies (madera oscura cálida)
	fondo = Color3.fromHex("#140E0A"),        -- fondo más profundo
	superficie1 = Color3.fromHex("#2A1D15"),  -- panel
	superficie2 = Color3.fromHex("#36261C"),  -- tarjeta
	superficie3 = Color3.fromHex("#46322A"),  -- elevado / presionado
	hud = Color3.fromHex("#1A120D"),          -- HUD sobre el mundo (82 % opaco)
	linea = Color3.fromHex("#5A4434"),        -- divisores sutiles
	-- texto
	texto1 = Color3.fromHex("#F4E6CC"),       -- principal (sobre madera)
	texto2 = Color3.fromHex("#C4AE90"),       -- secundario
	texto3 = Color3.fromHex("#8C7864"),       -- terciario / desactivado
	tinta = Color3.fromHex("#3A2414"),        -- texto sobre pergamino / placas claras
	tintaSuave = Color3.fromHex("#7A5432"),   -- texto secundario sobre pergamino
	etiquetaPlaca = Color3.fromHex("#E2C48A"),-- rótulo pequeño sobre placa de madera
	-- acentos
	oro = Color3.fromHex("#E2B04A"),          -- ACENTO 1: acción principal, moneda, selección
	oroClaro = Color3.fromHex("#F6D58A"),
	oroOscuro = Color3.fromHex("#A87A22"),
	textoSobreOro = Color3.fromHex("#2A1D15"),
	verde = Color3.fromHex("#5E9A4B"),        -- ACENTO 2: conseguido, tuyo, activo
	verdeTinta = Color3.fromHex("#2E7D32"),   -- verde legible sobre pergamino
	cera = Color3.fromHex("#A3242C"),         -- sellos de valor
	ceraBorde = Color3.fromHex("#5A0E14"),    -- UIStroke de texto sobre cera
	peligro = Color3.fromHex("#D0574A"),      -- SOLO destructivo
	morado = Color3.fromHex("#5B2A86"),       -- premium / títulos
	moradoBorde = Color3.fromHex("#2A0F44"),
	corazon = Color3.fromHex("#E2504F"),
	diamante = Color3.fromHex("#4FC8FF"),
	bordeTitulo = Color3.fromHex("#2A1608"),  -- UIStroke de títulos FredokaOne
}

-- Tipografía. tam en px de diseño. Títulos grandes: BitmapText (fuente "Madera y Oro"). Resto: Font de Roblox.
T.Fuente = {
	titulo = Font.new("rbxasset://fonts/families/FredokaOne.json"),
	texto = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Medium),
	textoFuerte = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold),
}
T.Escala = {
	-- nombre = { tam, fuente, uso }
	hero = { 96, "bitmap", "Una palabra o cifra protagonista (¡PERFECTO!, 100 %)" },
	titulo1 = { 72, "bitmap", "Título de pantalla en el cartel / nombre del nivel" },
	titulo2 = { 48, "bitmap", "Título de tarjeta, cinta grande" },
	titulo3 = { 34, "titulo", "Botón grande, cinta, cifra en placa" },
	cuerpoG = { 26, "texto", "Descripción principal" },
	cuerpo = { 22, "texto", "Texto normal" },
	rotulo = { 18, "textoFuerte", "Rótulos EN MAYÚSCULA sobre placas (DIFICULTAD, RÉCORD)" },
	mini = { 15, "textoFuerte", "Notas al pie, nombre bajo una etiqueta" },
}
T.MIN_TEXTO_MOVIL = 15 -- nada por debajo de 15 px de diseño (≈ 11 pt en un teléfono de 2376x1080)

T.Espacio = { xs = 8, s = 16, m = 24, l = 40, xl = 64, xxl = 96 } -- rejilla de 8 px
T.MargenSeguro = { lados = 80, arriba = 56, abajo = 40 }          -- el notch del teléfono ocupa ~70 px a un lado
T.Radio = { chip = 18, boton = 20, tarjeta = 24, panel = 28, circulo = 999 }
T.Toque = { minimo = 88, comodo = 112 } -- tamaño mínimo de botón (px de diseño) para el pulgar

-- Sombras: las piezas ui_png ya llevan su sombra horneada (pad_px). Para objetos sueltos:
T.Sombra = {
	suave = { desplazamiento = Vector2.new(0, 6), desenfoque = 14, transparencia = 0.45 },
	fuerte = { desplazamiento = Vector2.new(0, 10), desenfoque = 24, transparencia = 0.3 },
	texto = { grosor = 3, color = Color3.fromHex("#120C08") }, -- UIStroke para texto sobre el mundo
}

-- Movimiento: { duración, EasingStyle, EasingDirection }
T.Movimiento = {
	presion = { 0.08, "Quad", "Out" },
	soltar = { 0.18, "Back", "Out" },
	aparecer = { 0.25, "Quad", "Out" },     -- velo / fundidos
	velo = { 0.25, "Quad", "Out" },         -- BlurEffect 0 -> 18
	marco = { 0.30, "Quint", "Out" },
	pop = { 0.35, "Back", "Out" },          -- objeto héroe 0.6 -> 1
	caer = { 0.45, "Back", "Out" },         -- cae 60 px a su sitio
	golpe = { 0.22, "Back", "Out" },        -- sello de cera: escala 1.6 -> 1
	balanceo = { 1.2, "Elastic", "Out" },   -- etiqueta / placa colgante
	deslizar = { 0.35, "Quint", "Out" },    -- banner de logro entra
	salir = { 0.25, "Quint", "In" },
	contar = { 0.9, "Quad", "Out" },        -- cifras que suben (0 -> 98 %)
	girar = { 60, "Linear", "InOut" },      -- rayos del foco
	latido = { 0.6, "Sine", "InOut" },      -- botón dorado cada 4 s
	cerrar = { 0.22, "Quint", "In" },
	revelacion = { 0.45, "Back", "Out" },
}
T.ESCALON = 0.05 -- stagger entre elementos que entran
T.LATIDO_CADA = 4
function T.tween(nombre: string, repeticiones: number?, reversa: boolean?, retardo: number?): TweenInfo
	local m = T.Movimiento[nombre]
	return TweenInfo.new(m[1], Enum.EasingStyle[m[2]], Enum.EasingDirection[m[3]], repeticiones or 0, reversa or false, retardo or 0)
end

T.ROBUX = utf8.char(0xE002) -- glifo de Robux en las fuentes de Roblox. Nunca dibujar el logo.
T.Blur = 18                  -- BlurEffect.Size al abrir una pantalla sobre el mundo

-- Qué pieza usar para cada componente (archivos de ui_png/, mismos nombres que v3)
T.Pieza = {
	botonPrimario = "boton_primario", botonPrimarioPresionado = "boton_primario_presionado", botonPrimarioDesactivado = "boton_primario_desactivado",
	botonSecundario = "boton_secundario", botonSecundarioPresionado = "boton_secundario_presionado",
	botonFantasma = "boton_fantasma", botonFantasmaPresionado = "boton_fantasma_presionado",
	botonPeligro = "boton_peligro", botonPeligroPresionado = "boton_peligro_presionado",
	disco = "boton_disco", discoSel = "boton_disco_sel", discoPresionado = "boton_disco_presionado",
	cintaVerde = "cinta_verde", cintaMorada = "cinta_morada", cintaOro = "cinta_oro", cintaRoja = "cinta_roja",
	selloS = "sello_cera_s", selloM = "sello_cera_m", selloL = "sello_cera_l",
	etiqueta = "etiqueta_precio", etiquetaGrande = "etiqueta_grande", letrero = "letrero_madera", letreroPeq = "letrero_peq",
	pergamino = "pergamino", tablon = "tablon", placa = "placa_peq", marco = "marco_madera", pildora = "hud_pildora",
	foco = "foco", rayos = "rayos_heroe", charco = "charco_luz", mota = "mota", destello = "destello", haz = "haz", velo = "velo", viga = "viga", pared = "pared",
	barraPista = "barra_pista", barraRelleno = "barra_relleno", barraRellenoVerde = "barra_relleno_verde",
	corona = "corona", coronaVacia = "corona_vacia", diamante = "diamante", diamanteVacio = "diamante_vacio",
	corazon = "corazon", corazonVacio = "corazon_vacio", estrella = "estrella", estrellaVacia = "estrella_vacia", nota = "moneda_nota",
	chipNumero = "chip_numero", chipNumeroCera = "chip_numero_cera", tintaVerde = "sello_tinta_verde", tintaRoja = "sello_tinta_rojo",
}
return T
