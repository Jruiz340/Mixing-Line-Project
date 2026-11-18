--[[
	Config
	Ajustes GLOBALES del juego: como se siente, como se ve, que se diagnostica.

	Lo que pertenece a una cancion concreta (audio, tempo, giros) ya NO vive
	aqui: vive en su propio archivo dentro de Levels. Esa separacion es la que
	permite tener muchos niveles sin tocar el codigo.
]]

return {
	-- Que nivel abre el EDITOR de niveles (editorMode = true). Debe coincidir
	-- con un archivo de la carpeta Levels. En el juego normal el nivel se
	-- elige desde el menu, esto no lo afecta.
	currentLevel = "PrimeraLuz",

	-- Cuando esta en true, en vez del juego arranca el EDITOR DE NIVELES.
	-- Sirve para marcar los giros escuchando la cancion.
	-- Acuerdate de volverlo a false para jugar.
	editorMode = false,

	-- Las pruebas automaticas (ServerScriptService.Tests) corren al darle a
	-- Play en Studio y dejan el resultado en Salida. Nunca en el juego
	-- publicado. En false no corren.
	runTests = true,

	-- Margen de error para tocar, en segundos (hacia adelante y hacia atras).
	-- Subelo si el juego castiga de mas, bajalo para hacerlo exigente.
	hitWindow = 0.2,

	-- Geometria
	-- pathWidth: el ancho de referencia de un pasillo. Ya no hay camino (EL
	-- MODELO NUEVO), pero las piezas del catalogo (tuneles, puentes) y
	-- "A la linea" del editor se miden con el.
	pathWidth = 6,
	pathHeight = 1,

	-- La linea es una barra continua, mate, de seccion CUADRADA: ancho y alto
	-- iguales, para que al girar 90 grados las esquinas formen una L perfecta
	-- sin deformarse. No hay "cabeza" aparte, el frente de la barra es la
	-- cabeza; headSize solo dimensiona el ancla invisible que sigue la camara.
	lineWidth = 2.8,
	lineHeight = 2.8,
	headSize = 3,
	--[[
		LA LÍNEA FLOTA UN PELÍN (12/11/2026, idea del dueño: "que la línea no
		esté tocando directamente el suelo, sino dejar siempre una distancia
		súper pequeña para que no altere su movimiento, y en gameplay se
		sienta igual"). Solo es DIBUJO: la simulación y el juez (Run) siguen
		igual. lineHover: lo que flota sobre el suelo. lineStepMin: un
		desnivel menor que esto no cambia la altura dibujada (la estela no se
		corta ni da un saltito; la línea pasa por encima); solo los escalones
		de verdad la mueven.
	]]
	lineHover = 0.15,
	lineStepMin = 0.5,
	--[[
		Los personajes 3D (LineSkins) se ven MÁS GRANDES que la línea: a su
		ancho se veían diminutos. El choque sigue siendo el de la línea (su
		cubo); una huella cuadrada en el suelo, del ancho de la línea, dice
		dónde está de verdad (LineLook).
	]]
	figureScale = 1.75,
	--[[
		Las fotos de los personajes 3D en las fichas de la tienda: la hoja
		`assets/iconos/personajes.png` (el catalogo.png del paquete
		reempaquetado en 6x6 casillas de 168x165 = 1008x990, porque Roblox
		achica lo que pase de 1024), subida el 03/11/2026. El orden es el de
		Skins.FIGURES. Con image = "", las fichas llevan un icono grande.
	]]
	-- 03/11/2026 (fase 3): con las fotos nuevas de los 6 rehechos a cubitos
	-- (assets/iconos/fuente/personajes.html las mete en la hoja).
	figureSheet = { image = "rbxassetid://114656318430136", columns = 6, cell = Vector2.new(168, 165), crop = Vector2.new(168, 165) },

	-- Camara isometrica.
	-- El camino avanza hacia +X y +Z, asi que la camara va en NEGATIVO:
	-- si se pone en positivo queda por delante del jugador y solo se ve el
	-- camino ya recorrido.
	-- Mas cerca y mas baja que una isometrica pura: asi el camino se pierde en
	-- perspectiva hacia el horizonte y se ve el mundo de los lados, en vez de
	-- mirar un plano desde arriba.
	-- (06/11/2026, 2ª vuelta: como el original, la cámara mira a la CABEZA y
	-- se ven ~80 studs por delante, no más; ver LevelKit, L.frameKey)
	cameraOffset = Vector3.new(-17, 34, -17),

	-- Cuantos studs por delante de la cabeza apunta la camara.
	-- Sube esto para ver mas camino por venir, a costa de perder de vista la linea.
	-- (05/11/2026: de 17 a 21, con la línea más rápida: se ve antes lo que viene)
	cameraLookAhead = 4,
	-- (05/11/2026) La textura blanca del cielo de los niveles (ver Theme).
	plainSkyTexture = "rbxassetid://125487059760196",
	cameraFov = 65,
	cameraSmoothing = 0.12,

	-- Diagnostico: reproduce un click en cada giro esperado.
	-- Sirve para verificar a oido si el tempo del nivel quedo bien calibrado.
	metronome = false,

	-- Diagnostico: la linea gira sola en cada instante de la ruta. Para
	-- mirar un nivel entero sin jugarlo (revisar paisaje, camara, esquinas).
	autoPlay = false,

	-- Diagnostico: muestra en pantalla que tan lejos del beat quedo cada giro.
	-- Si los errores son casi siempre positivos, el problema es de lectura o velocidad.
	-- Si son aleatorios en ambos sentidos, el tempo esta mal.
	showTiming = true,

	-- Sensacion de juego
	-- Segundos de cuenta atras antes de que arranque la cancion.
	countdownSeconds = 3,

	-- Cuantas particulas salen al acertar un giro.
	turnBurstCount = 14,

	-- Particulas al morir. La caida en si es fisica real sobre el bloque
	-- que se desprende, no una animacion con duracion.
	deathBurstCount = 24,

	-- Cuanto se queda la camara mirando la caida antes de que entre la
	-- tarjeta de resultados. El original deja ver el desastre un momento;
	-- un corte inmediato se siente como un error del juego.
	deathHoldSeconds = 1.3,
	-- Lo mismo al ganar. (06/11/2026) La línea ya no se queda quieta: sigue
	-- por el túnel del final y se va; la tarjeta sale cuando ya se fue.
	winHoldSeconds = 2.6,

	-- Sonidos de sistema. Son los que trae Roblox (sin licencia que pedir);
	-- para cambiarlos por unos propios basta con poner aqui su id.
	sounds = {
		collect = "rbxasset://sounds/electronicpingshort.wav",
		crash = "rbxasset://sounds/collide.wav",
		fall = "rbxasset://sounds/action_falling.mp3",
		-- El clic de los botones es el mismo ping, corto y agudo.
		click = "rbxasset://sounds/electronicpingshort.wav",
		-- La interfaz (del Creator Store, gratis): pasar por encima de un boton,
		-- tocarlo, abrir una ventana; y premios, bienvenida y pesca. Si alguno
		-- deja de sonar, se cambia aqui por otro id.
		uiHover = "rbxassetid://139719503904449",
		uiClick = "rbxassetid://82845990304289",
		-- 03/11/2026: el "pop" de abrir y la bienvenida de mascota eran
		-- infantiles; ahora un tono de menú sobrio y un remate acústico de
		-- APM (guitarras cálidas y violín). El clic, el paso por encima y
		-- los premios se quedan (los de ganar le gustan al dueño).
		uiOpen = "rbxassetid://81030920237412",
		reward = "rbxassetid://93529351909119",
		fanfare = "rbxassetid://1840076509",
		welcome = "rbxassetid://9040482556",
		splash = "rbxassetid://9120853699",
		reel = "rbxassetid://9118711394",
	},

	--[[
		Musica de la plaza: una LISTA que se baraja y va sonando seguida,
		para que no canse como cansaba una sola en bucle. Todas son del
		catalogo gratuito de Roblox (Creator Store) y todas son
		INSTRUMENTALES: nada cantado, que en un lobby se hace pesado y
		ademas pelea con la musica de los niveles. Para cambiar una, pon
		otro id aqui; lista vacia = plaza en silencio.
	]]
	-- 03/11/2026: la de antes era muy infantil. Ahora rústica y elegante:
	-- guitarra acústica y jazz tranquilo, todo instrumental.
	lobbyMusic = {
		"rbxassetid://139568344220252", -- Slow Mornings (guitarra folk)
		"rbxassetid://90139276217402", -- Coffee and Strings (folk acústico)
		"rbxassetid://108941007756808", -- September Jazz (jazz tranquilo)
		"rbxassetid://97402087391351", -- Wooden Strings (guitarra)
		"rbxassetid://81391601751942", -- Quiet Jazz Affair
		"rbxassetid://129233339440750", -- Late Afternoon (folk indie)
	},

	-- Volumen base de la musica de los niveles; el ajuste del jugador
	-- (settings.music, 0..1) lo multiplica.
	musicVolume = 0.6,
	lobbyMusicVolume = 0.28,

	--[[
		Quien puede usar el EDITOR de niveles completo y marcar niveles como
		oficiales. Por UserId. El boton solo se muestra a estas cuentas, y
		cada remoto del editor lo vuelve a comprobar en el servidor: aunque
		alguien fabricara la interfaz, el servidor le dice que no. El editor
		de tap de la comunidad sigue abierto a todos.
	]]
	editors = {
		[996849004] = true,
	},

	--[[
		(06/11/2026) Las canciones que el MAPEADOR del dueño sugiere (MapTool):
		movidas y de pulso firme, como la de Ruta de Ámbar, que le encanta.
		Todas de la Creator Store (gratis en Roblox). Se puede pegar cualquier
		otro id.
	]]
	mapperSongs = {
		{ id = "95869931651984", name = "Arabian Night Caravan", note = "la de Ruta de Ámbar · 113 BPM" },
		{ id = "89782618179034", name = "Glitter Pulse Parade", note = "la de Senda de Escarcha · 100 BPM" },
		{ id = "9042020196", name = "Powerful Engine", note = "electro house, enérgica" },
		{ id = "133088938491174", name = "Arand Tribe", note = "tribal, con ritmo" },
		{ id = "73521216199818", name = "BlockParty", note = "fiesta" },
		{ id = "108206225232861", name = "Kickback", note = "movida" },
		{ id = "72235983239673", name = "All Aboard the Trance Train", note = "trance, rápida" },
		{ id = "1837768143", name = "Big League", note = "épica" },
		{ id = "1836403092", name = "Saturday Dance", note = "baile" },
		{ id = "116041660901017", name = "A New Day (Rise and Shine)", note = "alegre" },
	},

	--[[
		LA TIENDA. avatarPassId: el numero del GamePass "Tu avatar corriendo"
		(se crea en el Creator Hub: tu experiencia -> Monetizacion -> Pases,
		con el precio que quieras; 199 Robux es lo que dice la tienda). En 0
		no se vende todavia. shopkeeper: el UserId cuyo avatar atiende la
		tienda de la plaza (el dueño); sin el, un noob de bloques.
	]]
	avatarPassId = 2070858317, -- creado el 03/11/2026 (comprobado: 199 R$, a la venta)
	avatarPrice = 199,
	shopkeeper = 996849004,
	-- El profe de la Academia del Editor: el avatar de esta cuenta (el
	-- dueño). Sin el (o sin acceso a la API), un noob de bloques.
	teacher = 996849004,

	--[[
		LA TIENDA PREMIUM (ver Premium.luau). Los numeros de los pases
		(GamePass) y de los productos (Developer Product) se crean en el
		Creator Hub: tu experiencia -> Monetizacion -> Pases / Productos de
		desarrollador, y se copian aqui. En 0 no se venden (la tienda dice
		"Pronto"). Los precios de aqui son solo lo que muestra la tienda: el
		de verdad es el que pongas en el Creator Hub (que coincidan).
	]]
	--[[
		(14/11/2026, H4) EL FAST PASS: productos de desarrollador que abren
		Pistas antes (sin ventaja: solo dejan jugarlas; los guardianes y los
		récords se ganan jugando). 0 = aún no se vende (falta crearlos en el
		Creator Hub, con permiso del dueño). Precios propuestos:
		siguiente 149 R$ (abre la siguiente Pista cerrada), todas 449 R$.
	]]
	-- (18/11/2026) creados por Open Cloud, en venta
	fastPass = { siguiente = 3733191495, todas = 3733191515, siguientePrice = 149, todasPrice = 449 },
	--[[
		(15/11/2026) CORAZONES CON ROBUX (el dueño: "sí, con esos precios").
		Respetan el tope de 10 (Economy.HEART_CAP) y continuar con un corazón
		no cuenta para los récords. Mismo valor que con notas (150 notas
		≈ 18 R$ al cambio de "500 notas"): 1 a 19 R$ y 5 a 79 R$. 0 = aún no
		se vende (el producto se crea en Roblox).
	]]
	-- (18/11/2026) creados por Open Cloud, en venta
	heartsRobux = { one = 3733191541, five = 3733191560, onePrice = 19, fivePrice = 79 },

	premium = {
		-- Creados el 03/11/2026 (GUIA_PASES_ROBLOX.md) y comprobados con
		-- MarketplaceService: nombres y precios coinciden.
		vipPass = 2067025924,
		vipPrice = 299,
		packPass = 2071428262,
		packPrice = 249,
		products = {
			notas2 = 3728101073, -- Notas x2, 30 min (49 R$)
			luck = 3728101109, -- Suerte de pesca x3, 30 min (39 R$)
			notas500 = 3728101169, -- 59 R$
			notas1500 = 3728101220, -- 149 R$
			notas5000 = 3728101254, -- 399 R$
			-- (18/11/2026) creados por Open Cloud; 0 = aún no
			notas2corto = 3733191302, -- Notas x2, 15 min (29 R$)
			notas3000 = 3733191476, -- 279 R$
		},
		-- (18/11/2026) los accesorios de Robux, un pase cada uno (Premium.PASSES)
		accessories = {
			aura = 2092359439, -- Aura dorada, 179 R$
			halo = 2092275410, -- Halo de luz, 129 R$
			capa = 2092911392, -- Capa real, 199 R$
			gafas = 2092503333, -- Gafas estrella, 99 R$
			notas = 2094051313, -- Estela de notas, 149 R$
		},
	},

	--[[
		LAS DONACIONES (12/11/2026, la cabaña de los donadores del lobby): un
		producto de desarrollador por cantidad, que no da nada en el juego
		salvo salir en el tablero TOP DONADORES. Con id 0 no se vende (el
		atril dice "Pronto"). Cuando el dueño cree los productos en el panel
		de Roblox, poner aquí sus números.
	]]
	donations = {
		-- (12/11/2026) las 15 cantidades que pidió el dueño
		{ robux = 25, id = 3730806365 },
		{ robux = 50, id = 3730806395 },
		{ robux = 100, id = 3730806408 },
		{ robux = 250, id = 3730806410 },
		{ robux = 500, id = 3730806446 },
		{ robux = 750, id = 3730806451 },
		{ robux = 1000, id = 3730806454 },
		{ robux = 1500, id = 3730806491 },
		{ robux = 2000, id = 3730806509 },
		{ robux = 5000, id = 3730806515 },
		{ robux = 10000, id = 3730806559 },
		{ robux = 50000, id = 3730806566 },
		{ robux = 100000, id = 3730806608 },
		{ robux = 500000, id = 3730806782 },
		{ robux = 1000000, id = 3730806800 },
	},

	-- Abrir el editor completo a TODOS los jugadores (niveles de la
	-- comunidad). En false, solo las cuentas de `editors`. Lo oficial sigue
	-- siendo solo de `editors` aunque esto este en true (ver EditorAccess).
	-- Abierto a todos el 06/10/2026 (lo pidio el dueño): cualquiera crea
	-- sus niveles con los topes de abajo; lo oficial sigue siendo solo de
	-- `editors`, y el servidor lo comprueba todo (EditorService).
	editorOpen = true,

	-- Topes de un jugador que no esta en `editors` (cuando editorOpen):
	-- cuantos niveles guarda, cuantas piezas y partes por nivel, y cuantos
	-- segundos entre guardado y guardado (cada guardado gasta DataStore).
	playerEditorLimits = {
		levels = 20,
		objects = 1500,
		parts = 3000,
		saveCooldown = 8,
	},

	-- Fantasma: la mejor corrida guardada de este nivel, corriendo al lado.
	-- No se transmiten posiciones por la red: una corrida entera son sus
	-- instantes de giro, y la posicion sale de la misma formula que la del
	-- jugador. Por eso el fantasma cuesta casi nada.
	-- El fantasma corre SOBRE el camino claro, asi que un violeta palido y
	-- muy translucido desaparece contra el. Saturado y menos transparente
	-- se lee sin competir con la cabeza blanca del jugador.
	-- El fantasma de la mejor corrida de otro jugador: QUITADO a peticion
	-- del dueño (06/10/2026). El codigo sigue pero no se pide ni se pinta.
	showGhost = false,
	ghostTransparency = 0.3,
	-- LOS AMIGOS QUE PASEAN POR EL PARQUE (LobbyNPCs, y los visitantes):
	-- QUITADOS a petición del dueño (15/11/2026). El código sigue (y la
	-- cueva/puerta de la roca por donde salían se queda: "la usaremos para
	-- después"); con true vuelven.
	friendNPCs = false,

	colors = {
		path = Color3.fromRGB(245, 246, 252),
		pathAlt = Color3.fromRGB(196, 204, 232),
		-- Borde oscuro debajo del camino: sin esto el camino claro se funde
		-- con el fondo y no se distingue el borde ni la caida.
		edge = Color3.fromRGB(24, 26, 48),
		trail = Color3.fromRGB(255, 74, 120),
		head = Color3.fromRGB(255, 255, 255),
		corner = Color3.fromRGB(90, 230, 255),
		danger = Color3.fromRGB(255, 70, 70),
		ghost = Color3.fromRGB(120, 95, 255),
	},

	--[[
		Temas: un nivel no corre en el vacio sino en un lugar. Igual que el
		nivel, un tema es solo datos, y el nivel lo elige por nombre. Eso
		tambien lo hace seguro para la comunidad: lo unico que viaja es un
		nombre que se compara contra esta lista, nunca colores sueltos.

		ground   color del suelo que se extiende bajo todo el nivel
		fog      a que color se funde la distancia (el fondo, en la practica)
		ambient  luz general; sube el brillo de TODO, no de una cara
		route    (opcional) color de la ruta pintada sobre un campo
		props    los adornos del tema en el catalogo del editor (ver Scenery.prop)
	]]
	defaultTheme = "noche",

	themes = {
		noche = {
			ground = Color3.fromRGB(28, 26, 52),
			fog = Color3.fromRGB(12, 12, 28),
			ambient = Color3.fromRGB(150, 154, 182),
			path = Color3.fromRGB(245, 246, 252),
			pathAlt = Color3.fromRGB(212, 218, 240),
			edge = Color3.fromRGB(24, 26, 48),
			trail = Color3.fromRGB(255, 74, 120),
			corner = Color3.fromRGB(90, 230, 255),
			props = "cristales",
		},

		-- Un prado de tarde: pasto saturado, cielo palido y la linea en rojo
		-- coral, el unico rojo grande de la escena.
		bosque = {
			ground = Color3.fromRGB(122, 196, 92),
			fog = Color3.fromRGB(214, 238, 222),
			ambient = Color3.fromRGB(176, 182, 168),
			path = Color3.fromRGB(238, 241, 246),
			pathAlt = Color3.fromRGB(214, 221, 231),
			-- La ruta sugerida sobre el campo: pasto mas claro, como el surco
			-- de la referencia. Solo se usa cuando el nivel es un campo.
			route = Color3.fromRGB(168, 226, 132),
			edge = Color3.fromRGB(86, 146, 58),
			trail = Color3.fromRGB(240, 82, 66),
			corner = Color3.fromRGB(255, 200, 70),
			props = "bosque",
		},

		cueva = {
			ground = Color3.fromRGB(64, 42, 78),
			fog = Color3.fromRGB(58, 34, 80),
			ambient = Color3.fromRGB(140, 130, 160),
			path = Color3.fromRGB(248, 234, 214),
			pathAlt = Color3.fromRGB(226, 208, 184),
			edge = Color3.fromRGB(40, 24, 54),
			trail = Color3.fromRGB(255, 150, 70),
			corner = Color3.fromRGB(255, 196, 92),
			props = "cueva",
		},

		-- La sala de practica del tutorial: un suelo claro de baldosas,
		-- cielo lila palido y cubos de colores, como una pizarra limpia.
		-- La linea en rojo coral, la de siempre.
		tutorial = {
			ground = Color3.fromRGB(222, 228, 246),
			fog = Color3.fromRGB(234, 236, 252),
			ambient = Color3.fromRGB(196, 196, 210),
			path = Color3.fromRGB(252, 252, 255),
			pathAlt = Color3.fromRGB(226, 230, 246),
			edge = Color3.fromRGB(148, 156, 214),
			trail = Color3.fromRGB(240, 82, 66),
			corner = Color3.fromRGB(255, 200, 70),
			props = "tutorial",
		},

		-- MONTAÑAS Y PRIMAVERA (06/10/2026): verde tierno, cielo palido y
		-- la linea rosa cerezo.
		primavera = {
			ground = Color3.fromRGB(132, 204, 112),
			fog = Color3.fromRGB(226, 240, 250),
			ambient = Color3.fromRGB(184, 190, 178),
			path = Color3.fromRGB(250, 248, 240),
			pathAlt = Color3.fromRGB(232, 228, 214),
			edge = Color3.fromRGB(96, 150, 80),
			trail = Color3.fromRGB(255, 110, 168),
			corner = Color3.fromRGB(255, 220, 90),
			props = "bosque",
		},

		-- NIEVE (06/10/2026): blanco azulado, niebla fria y la linea azul.
		nieve = {
			ground = Color3.fromRGB(236, 244, 252),
			fog = Color3.fromRGB(214, 232, 250),
			ambient = Color3.fromRGB(198, 206, 222),
			path = Color3.fromRGB(250, 252, 255),
			pathAlt = Color3.fromRGB(220, 230, 246),
			edge = Color3.fromRGB(150, 180, 220),
			trail = Color3.fromRGB(70, 150, 255),
			corner = Color3.fromRGB(255, 255, 255),
			props = "nieve",
		},

		-- PRIMERA LUZ (04/11/2026): de la noche azul al amanecer dorado (las
		-- claves de cielo del nivel hacen el viaje); la linea en coral. Se ve
		-- lejos (el sol sale sobre la meta, a cientos de studs).
		-- (05/11/2026, ARTE NUEVO tras estudiar todas las capturas: una
		-- familia de color por escena, fondo liso del color del cielo,
		-- cielo claro, sol de lado para que las facetas se lean)
		alba = {
			ground = Color3.fromRGB(150, 206, 176),
			-- (lavanda: el color con que empieza Primera Luz)
			fog = Color3.fromRGB(206, 198, 240),
			ambient = Color3.fromRGB(190, 152, 142),
			path = Color3.fromRGB(253, 242, 224),
			pathAlt = Color3.fromRGB(244, 230, 208),
			edge = Color3.fromRGB(232, 154, 120),
			trail = Color3.fromRGB(236, 84, 72),
			corner = Color3.fromRGB(236, 84, 72),
			props = "bosque",
			-- (06/11/2026: la bruma más cerca; lo lejano se funde en el cielo, como
			-- en el original: no se ve "a kilómetros")
			fogStart = 90,
			fogEnd = 400,
			atmosphere = 0.3,
			haze = 1.6,
			plainSky = true,
			atmosOffset = 0.2,
			brightness = 2.8,
			clockTime = 14.6,
			latitude = 30,
			envDiffuse = 0.25,
		},

		-- RUTA DE ÁMBAR (05/11/2026, segundo nivel): el desierto con el arte
		-- nuevo (cielo blanco teñido, sol de lado). La línea en turquesa: el
		-- acento frío contra una paleta toda cálida.
		ambar = {
			ground = Color3.fromRGB(246, 214, 150),
			fog = Color3.fromRGB(252, 220, 176),
			ambient = Color3.fromRGB(200, 160, 140),
			path = Color3.fromRGB(255, 246, 230),
			pathAlt = Color3.fromRGB(246, 232, 210),
			edge = Color3.fromRGB(226, 150, 104),
			trail = Color3.fromRGB(40, 150, 168),
			corner = Color3.fromRGB(40, 150, 168),
			props = "desierto",
			-- (06/11/2026: la bruma más cerca; lo lejano se funde en el cielo, como
			-- en el original: no se ve "a kilómetros")
			fogStart = 90,
			fogEnd = 400,
			atmosphere = 0.3,
			haze = 1.6,
			plainSky = true,
			atmosOffset = 0.2,
			brightness = 2.8,
			clockTime = 14.6,
			latitude = 30,
			envDiffuse = 0.25,
		},

		-- SENDA DE ESCARCHA (05/11/2026): la nieve con el arte nuevo; cielo
		-- de hielo lila y la línea de un rojo frambuesa (contraste con el
		-- blanco).
		escarcha = {
			ground = Color3.fromRGB(240, 244, 255),
			fog = Color3.fromRGB(214, 222, 248),
			ambient = Color3.fromRGB(176, 180, 214),
			path = Color3.fromRGB(255, 255, 255),
			pathAlt = Color3.fromRGB(236, 240, 252),
			edge = Color3.fromRGB(150, 160, 210),
			trail = Color3.fromRGB(226, 64, 96),
			corner = Color3.fromRGB(226, 64, 96),
			props = "nieve",
			-- (06/11/2026: la bruma más cerca; lo lejano se funde en el cielo, como
			-- en el original: no se ve "a kilómetros")
			fogStart = 90,
			fogEnd = 400,
			atmosphere = 0.3,
			haze = 1.6,
			plainSky = true,
			atmosOffset = 0.2,
			brightness = 2.8,
			clockTime = 14.6,
			latitude = 30,
			envDiffuse = 0.25,
		},

		-- LA FRAGUA (06/11/2026, el nivel 4, del primer mapeo del dueño): el
		-- volcán del atardecer a la noche, pastel cálido y lava de coral; la
		-- línea turquesa eléctrico (contrasta con todo lo cálido).
		fragua = {
			ground = Color3.fromRGB(214, 196, 220),
			fog = Color3.fromRGB(250, 196, 176),
			ambient = Color3.fromRGB(196, 150, 150),
			path = Color3.fromRGB(255, 246, 236),
			pathAlt = Color3.fromRGB(246, 232, 222),
			edge = Color3.fromRGB(170, 120, 150),
			trail = Color3.fromRGB(30, 196, 204),
			corner = Color3.fromRGB(30, 196, 204),
			props = "desierto",
			fogStart = 90,
			fogEnd = 400,
			atmosphere = 0.3,
			haze = 1.6,
			plainSky = true,
			atmosOffset = 0.2,
			brightness = 2.8,
			clockTime = 14.6,
			latitude = 30,
			envDiffuse = 0.25,
		},

		desierto = {
			ground = Color3.fromRGB(238, 206, 110),
			fog = Color3.fromRGB(246, 226, 158),
			ambient = Color3.fromRGB(196, 186, 160),
			path = Color3.fromRGB(250, 244, 232),
			pathAlt = Color3.fromRGB(232, 222, 200),
			edge = Color3.fromRGB(196, 156, 72),
			trail = Color3.fromRGB(228, 62, 62),
			corner = Color3.fromRGB(90, 200, 130),
			props = "desierto",
		},
	},
}
