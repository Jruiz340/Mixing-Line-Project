--[[
	OfertasConfig  (ModuleScript)  ->  ReplicatedStorage/Ofertas/OfertasConfig          · OFERTAS v2
	Botón-cofre en el HUD + PANTALLA PROPIA de ofertas (escenario con foco, sello, tarjetas y repisa).
	Generado por scripts/make_config2.py: Layout y Piezas salen de los MISMOS números que dibujan los mockups.

	REGLAS DE ORO (no romper):
	  1. Precios en Robux SIEMPRE de MarketplaceService:GetProductInfoAsync. 'precioRef' es solo para Studio/mockups.
	  2. Precio tachado (ancla) SOLO si existe de verdad (producto normal 'anclaProductId' / suma real 'anclaProductIds').
	  3. Temporizadores honestos: la oferta termina cuando dice y rota a OTRA oferta real. Nunca se reinicia el mismo contador.
	  4. Stock limitado SOLO si es real (contador global en el servidor).
	  5. Copia apta para todas las edades: "Ver tienda", "Cambian en…". Prohibido "¡COMPRA YA!", "ÚLTIMA OPORTUNIDAD".
	  6. Una sola estrella por pantalla: el HÉROE con foco y el ÚNICO botón dorado lleno. Lo demás es secundario (botón oscuro).
	  7. No dibujamos el logo de Robux: glifo C.ROBUX (utf8.char(0xE002)) en las fuentes de Roblox.
]]
local C = {}
C.VERSION = 2
C.DISENO = { W = 1920, H = 1080, MIN_W = 1440 }
-- Botón HUD: k = min(alto/1080, ancho/1440), anclado a la DERECHA (x de diseño sobre 1920).
-- Pantalla:  marco 1920x1080 centrado, k = min(ancho/1920, alto/1080). La viga y el velo cubren TODO el ancho.

-- 1) IDs: sube ui_png/, arte/ e iconos/ y pega "rbxassetid://..." (vacío = se dibuja un hueco gris para probar en Studio)
C.Imagenes = {
--@@IMAGENES@@
}
C.ROBUX = utf8.char(0xE002)

-- 2) Piezas: ScaleType + SliceCenter (Rect minX,minY,maxX,maxY) + pad (la imagen va en x-pad, y-pad, w+2pad, h+2pad)
C.Piezas = {
--@@PIEZAS@@
}

-- 3) Layout en px de diseño. { x, y, w, h }.  BOTON: x sobre 1920 anclado a la derecha.  PANT: marco 1920x1080.
C.Layout = {
--@@LAYOUT@@
}

C.Colores = {
--@@COLORES@@
	oscuro = Color3.fromRGB(42, 29, 21),      -- texto sobre oro
	tinta = Color3.fromRGB(58, 36, 20),       -- texto sobre pergamino (etiquetas, ticket)
	tintaSuave = Color3.fromRGB(122, 84, 50),
	verdeTinta = Color3.fromRGB(47, 107, 58),
	cera = Color3.fromRGB(184, 50, 58),        -- rojo lacre de la marca (sello de VALOR). No es color de error.
	ceraSombra = Color3.fromRGB(90, 14, 20),
	cintaVerdeBorde = Color3.fromRGB(20, 54, 26),
	cintaRojaBorde = Color3.fromRGB(74, 10, 16),
	dorado = Color3.fromRGB(246, 213, 138),
	descuento = Color3.fromRGB(176, 96, 30),
}
-- Mockups: títulos en Lilita One. En Roblox: FredokaOne (más cercana integrada). Texto: BuilderSans.
C.Fuentes = {
	titulo = Font.new("rbxasset://fonts/families/FredokaOne.json"),
	texto = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Medium),
	etiqueta = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold),
}

-- 4) Ritmo del botón: el cofre rebota con el pulso de la música del lobby
C.Ritmo = {
	bpm = 122,                -- pon el BPM real de tu tema del lobby
	sonido = "",              -- ruta opcional a un Sound (p. ej. "SoundService.Lobby"): si suena, se usa su TimePosition
	amplitud = 0.06,          -- 6 % de escala en el golpe
	soloEnLobby = true,       -- con el atributo EnNivel = true en LocalPlayer el botón se oculta
}

-- 5) Movimiento: { duración, EasingStyle, EasingDirection }   (NN/g: 100–500 ms; los bucles de ambiente son la excepción)
C.Movimiento = {
	presion = { 0.08, "Quad", "Out" },        -- cofre 1 -> 0.92, disco oscuro
	soltar = { 0.18, "Back", "Out" },
	atencionTapa = { 0.40, "Back", "Out" },   -- tapa entreabierta + rayos aparecen
	rayosBoton = { 12, "Linear", "InOut" },   -- 360° en 12 s, solo en atención (máx. C.Frecuencia.atencionCiclos)
	halo = { 1.6, "Sine", "InOut" },          -- halo respira
	aviso = { 0.25, "Quint", "Out" },         -- píldora "¡Oferta nueva!"
	abrirMorph = { 0.35, "Quint", "Out" },    -- la pantalla crece DESDE el cofre: escala 0.12 -> 1 y posición botón -> centro
	velo = { 0.25, "Quad", "Out" },           -- velo + blur 0 -> 18
	foco = { 0.20, "Quad", "Out" },
	titulo = { 0.50, "Back", "Out" },         -- letrero cae desde y -260 con balanceo
	tituloBalanceo = { 1.2, "Elastic", "Out" },
	heroe = { 0.45, "Back", "Out" },          -- item 0.3 -> 1 (pasa por 1.08) y sube 60 px
	sello = { 0.22, "Back", "Out" },          -- sello golpea: escala 1.6 -> 1, rotación 30° -> 12°
	tarjeta = { 0.32, "Quint", "Out" },       -- tarjetas: y +60 -> 0, GroupTransparency 1 -> 0, separadas C.ESCALON
	repisa = { 0.28, "Back", "Out" },         -- objetos de la repisa saltan (0.05 s entre ellos)
	etiquetaBalanceo = { 1.2, "Elastic", "Out" },
	rayosHeroe = { 60, "Linear", "InOut" },   -- 360° en 60 s mientras la pantalla está abierta
	cerrar = { 0.22, "Quint", "In" },
	revelacion = { 0.45, "Back", "Out" },
	monedas = { 0.7, "Quint", "Out" },
	sacudir = { 0.06, "Sine", "InOut" },      -- "te faltan notas": etiqueta tiembla 3 veces
}
C.ESCALON = 0.08
C.ESCALON_REPISA = 0.05
C.SECUENCIA = { velo = 0, foco = 0.35, titulo = 0.47, heroe = 0.62, sello = 0.87, tarjetas = 0.97, repisa = 1.25 }
function C.tween(nombre: string, repeticiones: number?, reversa: boolean?, retardo: number?)
	local m = C.Movimiento[nombre]
	return TweenInfo.new(m[1], Enum.EasingStyle[m[2]], Enum.EasingDirection[m[3]], repeticiones or 0, reversa or false, retardo or 0)
end

-- 6) Frecuencia: se nota sin acosar
C.Frecuencia = {
	atencionSoloSiHayNueva = true,   -- el cofre entreabre la tapa SOLO con oferta no vista
	atencionCiclos = 3,              -- el halo respira 3 veces y queda quieto (el rebote al pulso sigue)
	avisoSeg = 3,                    -- píldora "¡Oferta nueva!" 3 s, 1 vez por oferta nueva
	abrirSolaAlEntrar = false,       -- v2: la pantalla NUNCA se abre sola (el botón ya llama la atención)
	urgenteBajoSeg = 3600,           -- < 1 h: cinta y etiqueta en oro (sin rojo, sin parpadeo)
	maxContextualesPorSesion = 1,
	minutosAntesDePrimeraOferta = 5, -- jugador nuevo: el botón aparece a los 5 min
	ocultarFilasTuyas = false,       -- false = se muestran con sello "TUYA" (honesto)
}

-- 7) Rotación global (igual para todos). Ranura = floor((ahora - epoca) / periodo)
C.Rotacion = { epocaUtc = 1767225600, periodoSeg = 4 * 3600 } -- 2026-01-01 00:00 UTC, cada 4 h

-- 8) Regalo diario (gratis): el ticket de la derecha. Entrega real en el servidor, 1 vez cada 'cadaSeg'.
C.RegaloDiario = { activo = true, notas = 25, cadaSeg = 20 * 3600 }

-- 9) Ofertas con Robux (productos de desarrollador). sello = { grande, pequeño } -> sello de cera de VALOR
C.Ofertas = {
	{
		id = "notas_650", productId = 0, anclaProductId = 0, -- ancla = producto normal de 650 notas de la Tienda
		precioRef = 59, recompensa = { notas = 650 },
		arte = "arte_bolsa_notas", titulo = "650 notas", cinta = "650 NOTAS", detalle = "500 + 150 de regalo  ·  mejor precio por nota",
		sello = { "+30 %", "NOTAS" }, ranura = "heroe", repetible = true,
	},
	{
		id = "notas_x2_45", productId = 0, anclaProductId = 0,
		precioRef = 49, recompensa = { boost = "notas_x2", minutos = 45 },
		arte = "arte_pocion_x2", titulo = "Notas x2", cinta = "NOTAS x2", detalle = "45 min en vez de 30",
		sello = { "+50 %", "" }, ranura = "arco", repetible = true,
	},
	{
		id = "pack_bosque", productId = 0, anclaProductIds = { 0, 0, 0 }, -- suma REAL "por separado"
		precioRef = 79, anclaRef = 237, recompensa = { notas = 1200, articulo = "farolillo", boost = "notas_x2", minutos = 30 },
		arte = "arte_cofre_abierto", titulo = "Pack del Bosque", cinta = "PACK DEL BOSQUE", cintaPieza = "cinta_roja",
		contenido = { { "arte_moneda_nota", "1 200 notas" }, { "arte_farolillo", "Farolillo" }, { "arte_pocion_x2", "x2 · 30 min" } },
		sello = { "x3", "VALOR" }, etiqueta = "SOLO 1 VEZ", ranura = "heroe",
		limitePorJugador = 1, ventanaPorJugadorSeg = 72 * 3600,
	},
	{
		id = "farolillo_dorado", productId = 0,
		precioRef = 99, recompensa = { articulo = "farolillo_dorado" },
		arte = "arte_farol_dorado", titulo = "Farolillo dorado", cinta = "FAROLILLO DORADO", detalle = "Estela + luz para tu línea",
		sello = { "NUEVO", "" }, etiqueta = "EDICIÓN LIMITADA", ranura = "vitrina",
		limitePorJugador = 1, stockGlobal = 500, inicioUtc = 1794787200, finUtc = 1795392000, -- 2026-11-16 a 2026-11-23 00:00 UTC
	},
}

-- 10) Repisa CON NOTAS (3 por rotación). precio final = redondeo(precioNotas * (1 - d/100) / 5) * 5
C.ConNotas = {
	porRotacion = 3,
	pool = {
		{ id = "corchea", nombre = "Corchea", arte = "arte_corchea", precioNotas = 250, descuento = 50 },
		{ id = "nenufar", nombre = "Nenúfar", arte = "arte_nenufar", precioNotas = 500, descuento = 40 },
		{ id = "farolillo", nombre = "Farolillo del bosque", arte = "arte_farolillo", precioNotas = 600, descuento = 30 },
		{ id = "neon_lima", nombre = "Neón Lima", arte = "arte_neon_lima", precioNotas = 300, descuento = 50 },
		{ id = "gafas_sol", nombre = "Gafas de sol", arte = "arte_gafas_sol", precioNotas = 300, descuento = 40 },
		{ id = "acero", nombre = "Acero", arte = "arte_acero", precioNotas = 400, descuento = 30 },
	},
}
function C.precioConDescuento(item)
	return math.floor(item.precioNotas * (1 - item.descuento / 100) / 5 + 0.5) * 5
end

-- 11) Personalización como DATOS (la 1.ª regla que cumple elige el HÉROE). Ver OfertasServer.cumple
C.Reglas = {
	{ id = "pack_inicial", heroe = "pack_bosque", prioridad = 100,
		cuando = { nuncaComproRobux = true, sesionesMin = 2, minutosTotalesMin = 10, noTiene = "pack_bosque" } },
	{ id = "le_faltan_notas", heroe = "notas_650", prioridad = 80, cuando = { faltanNotasParaDeseado = true } },
	{ id = "tras_fallar", heroe = "notas_x2_45", prioridad = 70, cuando = { fallosSeguidosMin = 3, contextual = true } },
	{ id = "por_defecto", heroe = "notas_650", prioridad = 0, cuando = {} },
}
C.ARCO_POR_DEFECTO = "notas_x2_45"      -- si el héroe ya es esta, el arco muestra "notas_650"
C.VITRINA = "farolillo_dorado"          -- edición limitada en la vitrina (si está en ventana y con stock); si no, la vitrina se oculta

-- 12) A/B determinista por UserId
C.AB = {
	experimento = "ofertas_v2",
	variantes = {
		{ id = "A", peso = 50, ritmo = true },  -- cofre rebota al pulso
		{ id = "B", peso = 50, ritmo = false }, -- cofre quieto (solo halo)
	},
}
C.Politicas = { ofertasAleatorias = false, confirmarDobleSobre = 0 }

C.Textos = {
	boton = "OFERTAS", titulo = "OFERTAS", avisoNueva = "¡Oferta nueva!", cambianEn = "CAMBIAN EN", terminaEn = "TERMINA EN",
	quedan = "Quedan %d de %d", agotado = "Agotado", conNotas = "CON NOTAS", tuya = "TUYA", comprado = "COMPRADO",
	esTuyo = "¡ES TUYO!", gracias = "Gracias por apoyar el juego", genial = "Genial", verTienda = "Ver tienda",
	antes = "antes", porSeparado = "por separado", faltanNotas = "Te faltan %s notas",
	regaloDiario = "REGALO DIARIO", gratis = "Gratis", reclamar = "Reclamar", reclamado = "¡Reclamado!", vuelveEn = "Vuelve en %s",
	notasAnadidas = "+%s notas añadidas a tu saldo", edicionLimitada = "EDICIÓN LIMITADA",
}
return C
