--[[
	StoryData · «La Última Nota» (historia de Mixing Line) · versión 2 · 30/11/2026
	Datos PUROS (sin Roblox: se prueban en Lune/Luau) + cuentas de progreso.
	Va en ReplicatedStorage.DancingLine.StoryData. Nada aquí es aleatorio.

	v2 (tanda D): sigue LORE.md v2 (manda sobre todo texto), sección 9: un
	PRÓLOGO, 7 PISTAS (Primavera, Desierto, Invierno, Volcán, Selva, Otoño,
	Órbita), el NÚCLEO (La Última Nota) y el BIS, con las 25 teclas en el orden
	del LORE (9.1). La v1 seguía los 5 actos de la biblia: sus niveles quedan
	en StoryData.BIBLIA (lugares, despertares, balbuceos...) y sus ids siguen
	valiendo (StoryData.ALIAS los traduce por golem), para que los datos de
	Grok (Gran Teclado, Muelle, Mirador) funcionen sin tocarlos.

	El `progreso` que reciben las funciones es el registro que ya guarda
	ProgressService (por id real de nivel: progreso.PrimeraLuz = {done...}),
	más la tabla de la historia:
	  progreso._story = { prologue = bool, pages = { [id] = true }, seen = { [escena] = true }, faroles = ... }
	Un nivel de la historia está COMPLETADO si su `levelId` (el nivel de
	verdad, en Levels/) está hecho; el Prólogo, si el jugador lo terminó o lo
	saltó (_story.prologue). Los que aún no existen (levelId = false) se dan
	por completados solo si progreso[id] = { done = true } (las pruebas).
]]

local StoryData = {}
StoryData.VERSION = 2

StoryData.TITULO = "La Última Nota"
StoryData.LUCERO = { name = "Lucero", companera = "Pinta" } -- el nombre es solo una etiqueta: cámbialo aquí
StoryData.NOTA_BASE = 48 -- Do3 (MIDI); la tecla n suena NOTA_BASE + n - 1

-- LAS 7 PISTAS (LORE 9): un movimiento de la canción y una hora del día cada una
StoryData.PISTAS = {
	[1] = { id = 1, clave = "primavera", nombre = "La Primavera", parte = "la Melodía", hora = "Alba", cielo = "amanecer", mentor = "Aria",
		capitulos = { "primera_luz", "campo_de_girasoles", "petalos_en_el_aire" }, concertino = "concertino_primavera", guardian = "Colibrí Esmeralda" },
	[2] = { id = 2, clave = "desierto", nombre = "El Desierto", parte = "el Ritmo", hora = "Mediodía", cielo = "dia", mentor = "Doña Tarabita",
		capitulos = { "caravana", "persecucion", "la_tormenta", "sabana_de_acacias" }, concertino = "ruta_de_ambar", guardian = "T-Rex" },
	[3] = { id = 3, clave = "invierno", nombre = "El Invierno", parte = "la Armonía", hora = "Atardecer", cielo = "atardecer", mentor = "Capitana Diapasón",
		capitulos = { "senda_de_escarcha", "glaciar_gigante", "camara_de_cristal" }, concertino = "concertino_invierno", guardian = "Oso Polar con Gafas" },
	[4] = { id = 4, clave = "volcan", nombre = "El Volcán", parte = "los Graves", hora = "Noche, bajo tierra", cielo = "noche", mentor = "Maruja Cantera",
		capitulos = { "cueva_de_los_hongos", "ruinas_del_primer_teatro", "la_fragua" }, concertino = "concierto_del_foso", guardian = "Fénix" },
	[5] = { id = 5, clave = "selva", nombre = "La Selva", parte = "el Timbre", hora = "Tormenta", cielo = "tormenta", mentor = "Doña Tarabita",
		capitulos = { "selva_inquieta", "bosque_de_bambu", "bahia_de_la_playa", "arrecife_de_campanillas" }, concertino = "concertino_selva", guardian = "Tucán" },
	[6] = { id = 6, clave = "otono", nombre = "El Bosque de Otoño", parte = "el Eco", hora = "Noche de luciérnagas", cielo = "noche", mentor = "Doña Concha",
		capitulos = { "otono_dorado", "farolas_de_luciernagas", "pantano_sin_luna", "manglar_de_zancos" }, concertino = "concertino_otono", guardian = "Grimorio Arcano" },
	[7] = { id = 7, clave = "orbita", nombre = "La Órbita", parte = "el Tempo", hora = "Cima", cielo = "aurora", mentor = "Aníbal Barlovento",
		capitulos = { "nubes_de_tormenta", "aurora_boreal", "la_montana_anciana" }, concertino = "gran_concertino", guardian = "Astronauta" },
}
-- (nombre antiguo; quien lo use recibe las Pistas)
StoryData.ACTOS = StoryData.PISTAS

-- LAS 25 TECLAS (LORE 9.1): golem de cada tecla, en el orden en que despiertan
StoryData.TECLAS = {
	"compas", "primavera", "girasoles", "cerezo", "desierto", "oeste", "oasis", "sabana", "invierno", "glaciar", "cristal", "hongos",
	"ruinas", "volcan", "selva", "bambu", "playa", "arrecife", "otono", "luciernagas", "pantano", "manglar", "tormenta", "aurora", "montana",
}

--[[
	LOS NIVELES de la historia. levelId = el nivel de verdad (Levels/<id>) si
	ya existe; false si se hará (los niveles van al final, a propósito).
	Los de golem toman de la biblia su lugar, su despertar y su balbuceo.
]]
local LISTA = {
	{ "prologo", "prologo", 0, "El Fundido", golem = "compas" },
	{ "primera_luz", "capitulo", 1, "Primera Luz", golem = "primavera", levelId = "PrimeraLuz" },
	{ "campo_de_girasoles", "capitulo", 1, "Campo de Girasoles", golem = "girasoles" },
	{ "petalos_en_el_aire", "capitulo", 1, "Pétalos en el Aire", golem = "cerezo" },
	{ "concertino_primavera", "concertino", 1, "Concertino de la Primavera" },
	{ "caravana", "capitulo", 2, "Caravana", golem = "desierto", levelId = "EscenaCaravana" },
	{ "persecucion", "capitulo", 2, "Persecución", golem = "oeste", levelId = "Persecucion" },
	{ "la_tormenta", "capitulo", 2, "La tormenta", golem = "oasis", levelId = "Tormenta" },
	{ "sabana_de_acacias", "capitulo", 2, "Sabana de Acacias", golem = "sabana" },
	{ "ruta_de_ambar", "concertino", 2, "Ruta de Ámbar", levelId = "RutaDeAmbar" },
	{ "senda_de_escarcha", "capitulo", 3, "Senda de Escarcha", golem = "invierno", levelId = "SendaDeEscarcha" },
	{ "glaciar_gigante", "capitulo", 3, "Glaciar Gigante", golem = "glaciar" },
	{ "camara_de_cristal", "capitulo", 3, "Cámara de Cristal", golem = "cristal" },
	{ "concertino_invierno", "concertino", 3, "Concertino del Invierno" },
	{ "cueva_de_los_hongos", "capitulo", 4, "Cueva de los Hongos", golem = "hongos" },
	{ "ruinas_del_primer_teatro", "capitulo", 4, "Ruinas del Primer Teatro", golem = "ruinas" },
	{ "la_fragua", "capitulo", 4, "La Fragua", golem = "volcan", levelId = "LaFragua" },
	{ "concierto_del_foso", "concertino", 4, "El Concierto del Foso" },
	{ "selva_inquieta", "capitulo", 5, "Selva Inquieta", golem = "selva" },
	{ "bosque_de_bambu", "capitulo", 5, "Bosque de Bambú", golem = "bambu" },
	{ "bahia_de_la_playa", "capitulo", 5, "Bahía de la Playa", golem = "playa" },
	{ "arrecife_de_campanillas", "capitulo", 5, "Arrecife de Campanillas", golem = "arrecife" },
	{ "concertino_selva", "concertino", 5, "Concertino de la Selva" },
	{ "otono_dorado", "capitulo", 6, "Otoño Dorado", golem = "otono" },
	{ "farolas_de_luciernagas", "capitulo", 6, "Farolas de Luciérnagas", golem = "luciernagas" },
	{ "pantano_sin_luna", "capitulo", 6, "Pantano sin Luna", golem = "pantano" },
	{ "manglar_de_zancos", "capitulo", 6, "Manglar de Zancos", golem = "manglar" },
	{ "concertino_otono", "concertino", 6, "Concertino del Otoño" },
	{ "nubes_de_tormenta", "capitulo", 7, "Nubes de Tormenta", golem = "tormenta" },
	{ "aurora_boreal", "capitulo", 7, "Aurora Boreal", golem = "aurora" },
	{ "la_montana_anciana", "capitulo", 7, "La Montaña Anciana", golem = "montana" },
	{ "gran_concertino", "concertino", 7, "El Gran Concertino" },
	{ "la_ultima_nota", "final", 8, "La Última Nota" },
	{ "bis", "bis", 9, "Bis: Canción Nueva" },
}

StoryData.BIBLIA = {
	["prologo_tutorial"] = { id = "prologo_tutorial", tipo = "prologo", n = 0, act = 0, nombre = "Tutorial", lugar = "La plaza gris, de noche, con la Canción en pausa", cielo = "primavera", bpm = { 128, 128 }, levelId = false, existente = "Levels/Tutorial.luau", audioId = "", requiere = {}, recompensa = { notas = 0 }, beats = { "Plaza gris y quieta; una mariquita zumba (Pinta).", "Lucero muestra el primer giro (sin palabras).", "Primeros diamantes: cada uno enciende una nota.", "Coronas: «hay tres en cada sitio».", "Meta: se enciende la primera luz del parque." } },
	["teclas_de_marfil"] = { id = "teclas_de_marfil", tipo = "capitulo", n = 1, act = 1, nombre = "Teclas de Marfil", golem = "compas", golemNombre = "Golem del Compás", nota = 48, tecla = "blanca", lugar = "La sala del piano, dentro del Gran Teatro", cielo = "amanecer", animo = "piano claro y luminoso, con un pulso de metrónomo", bpm = { 120, 120 }, foco = "giros en el golpe; impulso final", levelId = false, existente = "TeclasDeMarfil.luau", audioId = "", requiere = { completa = { "prologo_tutorial" } }, recompensa = { notas = 60, estela = "Estela de Marfil" }, despierta = "Se levanta de su reverencia congelada; la barriga-tambor hace «¡pa-pa-RAM!» y la bocina toca la fanfarria del teatro. Se ilumina la 1.ª tecla del Gran Teclado.", babble = "¡Pa-pa-RAM, tin-tin-TÍN!", aparece = "Lucero; Doña Concha (voz)", beats = { "Plaza gris: la línea y Lucero entran al Teatro por la puerta lateral.", "Pasillo de teclas: cada acierto levanta una tecla y suena su nota.", "Escalera de teclas negras: el único tramo oscuro; Lucero mira atrás.", "Sala del piano: los pliegues de fieltro caen del techo; la cámara sube.", "El Compás, congelado en su reverencia; el último giro lo despierta." } },
	["terrazas_de_primavera"] = { id = "terrazas_de_primavera", tipo = "capitulo", n = 2, act = 1, nombre = "Terrazas de Primavera", golem = "primavera", golemNombre = "Golem de Primavera", nota = 49, tecla = "negra", lugar = "Terrazas de pasto con un cerezo diminuto en la cima", cielo = "amanecer", animo = "folk acústico tranquilo, guitarra y flauta", bpm = { 92, 96 }, foco = "un giro por compás; primeras corcheas", levelId = false, existente = false, audioId = "", requiere = { completa = { "teclas_de_marfil" } }, recompensa = { notas = 60, estela = "Estela de Pétalos" }, despierta = "Estira los brazos de nudillos y de sus hombros brotan flores; la abeja se posa en su cabeza.", babble = "Mmo-ro, mmo-ro… ¡mmo-ROOO!", aparece = "Lucero", beats = { "Terrazas grises; una abeja inmóvil en el aire.", "Cada giro bien dado pinta una terraza: pasto, flores, agua.", "Descanso en la cima: el cerezo diminuto sin una flor.", "Las abejas arrancan a volar con el compás.", "Despierta el jardinero; las abejas lo coronan." } },
	["campo_de_girasoles"] = { id = "campo_de_girasoles", tipo = "capitulo", n = 3, act = 1, nombre = "Campo de Girasoles", golem = "girasoles", golemNombre = "Golem de los Girasoles", nota = 50, tecla = "blanca", lugar = "Un mar de girasoles congelados girando a un solo lado", cielo = "amanecer", animo = "pop alegre, ukelele y palmas", bpm = { 100, 104 }, foco = "un giro por golpe; primera ráfaga de 4", levelId = false, existente = false, audioId = "", requiere = { completa = { "terrazas_de_primavera" } }, recompensa = { notas = 60, estela = "Estela de Girasol" }, despierta = "Su girasol-aureola gira hacia el sol por primera vez; se oye una risita en cuatro notas.", babble = "¡Ji-ji-jii-LÍ!", aparece = "Lucero", beats = { "Los girasoles miran todos a la nada.", "Cada giro les devuelve la cara al sol, hilera por hilera.", "Un claro sin música: Lucero tararea sola.", "Ráfaga alegre de 4: el campo entero baila.", "La bola sonriente se despierta y rueda de contento." } },
	["petalos_en_el_aire"] = { id = "petalos_en_el_aire", tipo = "capitulo", n = 4, act = 1, nombre = "Pétalos en el Aire", golem = "cerezo", golemNombre = "Golem del Cerezo", nota = 51, tecla = "negra", lugar = "Un cerezo gigante con los pétalos quietos en el aire", cielo = "amanecer", animo = "balada de piano y cuerdas, romántica", bpm = { 88, 92 }, foco = "llamada y respuesta (giros que se contestan); debut del Dúo", levelId = false, existente = false, audioId = "", requiere = { completa = { "campo_de_girasoles" } }, recompensa = { notas = 60, estela = "Estela de Cerezo" }, despierta = "Los pétalos caen solo cuando la línea y Lucero suenan juntas; el árbol suspira.", babble = "Aaah-lu… lu-lai… lai.", aparece = "Lucero (primer Dúo)", beats = { "Pétalos quietos en el aire como una foto.", "Giros que se responden: cada frase tiene eco.", "Lucero toma la mano de la línea (primer Dúo).", "Los pétalos caen en espiral; el cielo se parte (el Calderón tiembla).", "El cerezo se inclina y les da una flor." } },
	["bosque_de_bambu"] = { id = "bosque_de_bambu", tipo = "capitulo", n = 5, act = 1, nombre = "Bosque de Bambú", golem = "bambu", golemNombre = "Golem de Bambú", nota = 52, tecla = "blanca", lugar = "Un bosque de bambú altísimo con la niebla de fieltro entre los troncos", cielo = "amanecer", animo = "percusión marcial serena, flautas de bambú", bpm = { 108, 112 }, foco = "ráfagas cortas con pausa; cambios de velocidad", levelId = false, existente = false, audioId = "", requiere = { completa = { "petalos_en_el_aire" } }, recompensa = { notas = 60, estela = "Estela de Hojas de Bambú" }, despierta = "Un nudo de su cuerpo cruje: se dobla en reverencia y no se rompe.", babble = "¡Toc. Toc-toc. TOC!", aparece = "Lucero; primeros Mudos", beats = { "Bambú tieso; una niebla gris entre los troncos.", "Tramos marciales: ráfaga de cuatro, descanso, ráfaga.", "Los primeros Mudos se asoman entre las cañas.", "La velocidad sube: los troncos se van cayendo al paso.", "El gran bambú se dobla; la niebla se abre." } },
	["concertino_alba"] = { id = "concertino_alba", tipo = "concertino", n = 1, act = 1, nombre = "Concertino del Alba", lugar = "el Escenario", cielo = "amanecer", bpm = { 96, 112 }, mezcla = { "terrazas_de_primavera", "campo_de_girasoles", "petalos_en_el_aire", "bosque_de_bambu", "teclas_de_marfil" }, jefe = "Mudo Raso (muchos)", levelId = false, existente = false, audioId = "", requiere = { completa = { "teclas_de_marfil", "terrazas_de_primavera", "campo_de_girasoles", "petalos_en_el_aire", "bosque_de_bambu" } }, recompensa = { notas = 150, hilo = "Hilo del Alba" }, pasa = "Los Mudos tapan el Escenario con trapos grises; las 5 teclas del Alba suenan juntas y los espantan. Al final, en el horizonte, una silueta alta con un cono: Sordina, de lejos.", premio = "Hilo del Alba (diseño de línea); cielo amanecer; título «Afinador del Alba»; la Torre dispara «Primer Pulso»." },
	["selva_inquieta"] = { id = "selva_inquieta", tipo = "capitulo", n = 6, act = 2, nombre = "Selva Inquieta", golem = "selva", golemNombre = "Golem de la Selva", nota = 53, tecla = "blanca", lugar = "La selva, con lianas que cuelgan sin balancearse", cielo = "dia", animo = "percusión juguetona, marimba y tambores", bpm = { 118, 122 }, foco = "síncopas (a contratiempo)", levelId = false, existente = false, audioId = "", requiere = { completa = { "concertino_alba" } }, recompensa = { notas = 60, estela = "Estela de Lianas" }, despierta = "Sus 4 brazos tocan 4 ritmos distintos a la vez y de repente se sincronizan.", babble = "¡Uu-a-a-UU! Ka-ka-KAA!", aparece = "Doña Tarabita (primera vez)", beats = { "Lianas colgando quietas; Doña Tarabita llega con la cabina.", "Giros a contratiempo: las lianas se balancean.", "Cruce del primer hueco en la tarabita.", "Los monos de piedra despiertan y siguen el ritmo.", "El golem de cuatro brazos se une al tambor." } },
	["sabana_de_acacias"] = { id = "sabana_de_acacias", tipo = "capitulo", n = 7, act = 2, nombre = "Sabana de Acacias", golem = "sabana", golemNombre = "Golem de la Sabana", nota = 54, tecla = "negra", lugar = "La sabana al mediodía con acacias y una manada de piedra", cielo = "dia", animo = "guitarra cálida, marimba y palmas suaves", bpm = { 110, 114 }, foco = "tramos largos y rectos con saltos", levelId = false, existente = false, audioId = "", requiere = { completa = { "concertino_alba" } }, recompensa = { notas = 60, estela = "Estela de Acacia" }, despierta = "Los pájaros de la acacia de su lomo cantan; las voces de la fauna del lobby regresan.", babble = "Rrrom-bo… rrom-BO.", aparece = "Doña Tarabita", beats = { "La sabana quieta, los animales congelados.", "Tramo largo: el sol corre por el horizonte.", "Salto sobre el río seco; el agua vuelve al caer.", "La manada de piedra se pone en marcha.", "El rinoceronte-acacia levanta la cabeza." } },
	["dunas_que_susurran"] = { id = "dunas_que_susurran", tipo = "capitulo", n = 8, act = 2, nombre = "Dunas que Susurran", golem = "desierto", golemNombre = "Golem del Desierto", nota = 55, tecla = "blanca", lugar = "Dunas de arena con viento sin sonido", cielo = "dia", animo = "arpa y percusión de cuenco, hipnótica", bpm = { 98, 102 }, foco = "cambios de velocidad (lento / rápido)", levelId = false, existente = false, audioId = "", requiere = { completa = { "concertino_alba" } }, recompensa = { notas = 60, estela = "Estela de Arena" }, despierta = "Asoma la cabeza de lejos, apoya la oreja en la arena y señala hacia arriba (el Calderón).", babble = "S-s-su… sss-suu?", aparece = "Doña Tarabita", beats = { "Dunas mudas, el viento sin sonido.", "Velocidad lenta: la arena se mueve como agua.", "Un espejismo: el teatro en el horizonte.", "Velocidad alta: la tormenta de arena persigue el compás.", "El saguaro-brazo señala hacia arriba." } },
	["oasis_sin_prisa"] = { id = "oasis_sin_prisa", tipo = "capitulo", n = 9, act = 2, nombre = "Oasis sin Prisa", golem = "oasis", golemNombre = "Golem del Oasis", nota = 56, tecla = "negra", lugar = "Un oasis con palmeras, un estanque y mucho silencio sereno", cielo = "dia", animo = "laúd suave, casi una nana de mediodía", bpm = { 94, 98 }, foco = "respiro: patrón sencillo; coronas fáciles", levelId = false, existente = false, audioId = "", requiere = { completa = { "concertino_alba" } }, recompensa = { notas = 60, estela = "Estela de Palma" }, despierta = "El estanque de su caparazón se llena y la palmera da sombra; los peces se asoman.", babble = "Glu-glu… glooo.", aparece = "Doña Tarabita, Lucero", beats = { "Oasis dorado, el agua en pausa.", "Camino fácil entre palmeras: ritmo de nana.", "Parada: Lucero y la línea se sientan a beber.", "Cuatro compases de silencio sin giro (el silencio como regalo).", "El estanque se llena, la tortuga asoma la cabeza." } },
	["canon_del_eco_rojo"] = { id = "canon_del_eco_rojo", tipo = "capitulo", n = 10, act = 2, nombre = "Cañón del Eco Rojo", golem = "oeste", golemNombre = "Golem del Cañón", nota = 57, tecla = "blanca", lugar = "Un cañón rojo donde el eco llega tarde", cielo = "dia", animo = "guitarra con palmas, aire de western original", bpm = { 126, 130 }, foco = "saltos y ráfagas de corchea; patrón que se repite con eco", levelId = false, existente = false, audioId = "", requiere = { completa = { "concertino_alba" }, algunos = { n = 3, de = { "selva_inquieta", "sabana_de_acacias", "dunas_que_susurran", "oasis_sin_prisa" } } }, recompensa = { notas = 60, estela = "Estela de Roca Roja" }, despierta = "Se toca el ala de su sombrero-meseta; su eco responde a la línea dos compases tarde.", babble = "Jey-jo… jeyyy-JO.", aparece = "Doña Tarabita", beats = { "Cañón en pausa; el eco aún no llegó.", "Saltos entre mesetas con el eco repitiendo los giros.", "La cabina de Tarabita cruza el abismo sobre la pausa.", "Eco doble: el cañón entero devuelve el patrón.", "El golem se toca el sombrero y sonríe de medio lado." } },
	["concertino_mediodia"] = { id = "concertino_mediodia", tipo = "concertino", n = 2, act = 2, nombre = "Concertino del Mediodía", lugar = "el Escenario", cielo = "dia", bpm = { 100, 130 }, mezcla = { "selva_inquieta", "sabana_de_acacias", "dunas_que_susurran", "oasis_sin_prisa", "canon_del_eco_rojo" }, jefe = "Mudo Plomo (lentos) + Raso", levelId = false, existente = false, audioId = "", requiere = { completa = { "selva_inquieta", "sabana_de_acacias", "dunas_que_susurran", "oasis_sin_prisa", "canon_del_eco_rojo" } }, recompensa = { notas = 150, hilo = "Hilo del Mediodía" }, pasa = "Los Mudos Plomo aplastan el ritmo; el Cañón devuelve el eco; Tarabita carga a los 10 golems en su cabina hacia la plaza. El Calderón se ve de día, como una luna gris.", premio = "Hilo del Mediodía; cielo día; título «Viajero del Mediodía»; Mirador de la Torre." },
	["bahia_de_la_playa"] = { id = "bahia_de_la_playa", tipo = "capitulo", n = 11, act = 3, nombre = "Bahía de la Playa", golem = "playa", golemNombre = "Golem de la Playa", nota = 58, tecla = "negra", lugar = "Una bahía con olas quietas y castillos de arena", cielo = "atardecer", animo = "surf suave, ukelele y caja de ritmos de mar", bpm = { 116, 120 }, foco = "medio golpe (swing)", levelId = false, existente = false, audioId = "", requiere = { completa = { "concertino_mediodia" } }, recompensa = { notas = 60, estela = "Estela de Espuma" }, despierta = "Su cabeza de castillo se deshace en arena y se rehace con la ola.", babble = "¡Pfff-ja-ja-JAA!", aparece = "Capitana Diapasón (primera vez)", beats = { "Olas congeladas en el aire como vidrio.", "Giros con swing: cada ola rompe en el medio golpe.", "La Corchea llega; la capitana golpea el diapasón.", "Salto por una ola gigante.", "El castillo-cabeza se levanta y suelta una carcajada." } },
	["arrecife_de_campanillas"] = { id = "arrecife_de_campanillas", tipo = "capitulo", n = 12, act = 3, nombre = "Arrecife de Campanillas", golem = "arrecife", golemNombre = "Golem del Arrecife", nota = 59, tecla = "blanca", lugar = "Un arrecife con corales que suenan como campanillas", cielo = "atardecer", animo = "celesta y marimba, burbujas rítmicas", bpm = { 106, 110 }, foco = "saltos encadenados a distintas alturas", levelId = false, existente = false, audioId = "", requiere = { completa = { "concertino_mediodia" } }, recompensa = { notas = 60, estela = "Estela de Coral" }, despierta = "Una pinza abre un nicho donde guardaba un recuerdo; los peces nadan por el aire.", babble = "¡Clic-clic! ¿Clic-CLAC?", aparece = "Capitana Diapasón", beats = { "Peces colgados en el agua como lámparas apagadas.", "Los corales suenan al pisarlos: una melodía.", "Un nicho secreto: el recuerdo de la noche del Calderón.", "Los peces vuelan y siguen el compás.", "El cangrejo cierra la pinza con orgullo." } },
	["manglar_de_zancos"] = { id = "manglar_de_zancos", tipo = "capitulo", n = 13, act = 3, nombre = "Manglar de Zancos", golem = "manglar", golemNombre = "Golem del Manglar", nota = 60, tecla = "blanca", lugar = "Un manglar de raíces como zancos sobre agua quieta", cielo = "atardecer", animo = "cuerdas lentas, flauta y agua", bpm = { 88, 92 }, foco = "tempo lento, tramos largos; paciencia", levelId = false, existente = false, audioId = "", requiere = { completa = { "concertino_mediodia" } }, recompensa = { notas = 60, estela = "Estela de Manglar" }, despierta = "Estira el cuello como garza y da UN paso lento que mueve todo el manglar.", babble = "Uuum… uuum-mmm.", aparece = "Capitana Diapasón", beats = { "Agua de espejo sin una ondulación.", "Tramos largos donde cada giro dibuja una ondulación.", "La capitana: «Era un buen hombre. Solo tenía miedo.»", "Las raíces se levantan como una escalera.", "La garza-golem da su primer paso." } },
	["otono_dorado"] = { id = "otono_dorado", tipo = "capitulo", n = 14, act = 3, nombre = "Otoño Dorado", golem = "otono", golemNombre = "Golem de Otoño", nota = 61, tecla = "negra", lugar = "Un bosque de otoño con hojas colgadas en el aire", cielo = "atardecer", animo = "jazz cálido, trompeta con sordina y contrabajo", bpm = { 98, 102 }, foco = "giros a contratiempo en cuesta abajo", levelId = false, existente = false, audioId = "", requiere = { completa = { "concertino_mediodia" } }, recompensa = { notas = 60, estela = "Estela de Hojas" }, despierta = "Bosteza, se estira y las hojas que le cubrían el cuerpo caen en remolino.", babble = "Hhh-aaa-ahmm… zzz.", aparece = "Lucero", beats = { "Hojas en el aire; un golem dormido bajo el montón.", "Cuesta abajo: giros perezosos a contratiempo.", "Lucero se acurruca a su lado: «Es tentador. Pero no.»", "La cuesta sube de golpe: el ritmo despierta.", "El golem bosteza y se sacude las hojas." } },
	["ciudad_de_neon"] = { id = "ciudad_de_neon", tipo = "capitulo", n = 15, act = 3, nombre = "Ciudad de Neón", golem = "luciernagas", golemNombre = "Golem de las Luciérnagas", nota = 62, tecla = "blanca", lugar = "Una ciudad de neón al caer la noche, con los letreros apagados", cielo = "atardecer", animo = "synth nocturno con bajo profundo", bpm = { 128, 128 }, foco = "ráfagas y cámara; el nivel que ya existe", levelId = false, existente = "CiudadDeNeon.luau", audioId = "", requiere = { completa = { "concertino_mediodia" }, algunos = { n = 3, de = { "bahia_de_la_playa", "arrecife_de_campanillas", "manglar_de_zancos", "otono_dorado" } } }, recompensa = { notas = 60, estela = "Estela de Neón" }, despierta = "Su farol-panza se enciende y las luciérnagas encienden los neones de la ciudad, uno por uno.", babble = "Pi-pi… pi-PI-pi.", aparece = "Lucero; primera aparición de Sordina (final del acto)", beats = { "Neones apagados; una luciérnaga prende un solo letrero.", "Ráfagas por avenidas: cada giro enciende una manzana.", "Aire alto: la ciudad se ve entera desde arriba.", "La música sube; un neón rojo parpadea.", "El farol se enciende. Algo se apaga detrás." } },
	["concertino_atardecer"] = { id = "concertino_atardecer", tipo = "concertino", n = 3, act = 3, nombre = "Concertino del Atardecer", lugar = "el Escenario", cielo = "atardecer", bpm = { 96, 128 }, mezcla = { "bahia_de_la_playa", "arrecife_de_campanillas", "manglar_de_zancos", "otono_dorado", "ciudad_de_neon" }, jefe = "Don Sordina (en persona, sin pelea)", levelId = false, existente = false, audioId = "", requiere = { completa = { "bahia_de_la_playa", "arrecife_de_campanillas", "manglar_de_zancos", "otono_dorado", "ciudad_de_neon" } }, recompensa = { notas = 150, hilo = "Hilo del Atardecer" }, pasa = "El teatro se enciende de naranja. Sordina aparece, camina sin pisar y le pone un dedo de fieltro en los labios a Lucero. Las mariquitas se vuelven grises. La música se corta cuatro golpes antes del final del nivel.", premio = "Hilo del Atardecer; cielo atardecer; título «Despedidor del Atardecer»; se abre el Foso." },
	["pantano_sin_luna"] = { id = "pantano_sin_luna", tipo = "capitulo", n = 16, act = 4, nombre = "Pantano Sin Luna", golem = "pantano", golemNombre = "Golem del Pantano", nota = 63, tecla = "negra", lugar = "Un pantano de noche con ruidos que no están", cielo = "noche", animo = "bajo y percusión escasa; silencios de verdad", bpm = { 90, 94 }, foco = "silencios de dos golpes", levelId = false, existente = false, audioId = "", requiere = { completa = { "concertino_atardecer" } }, recompensa = { notas = 60, estela = "Estela de Libélulas" }, despierta = "Asoma los ojos de torreta; las libélulas titilan una a una.", babble = "¡Kro! ¡Kro-kro-kro!", aparece = "Lucero (muda); Pinta", beats = { "Niebla de fieltro; Lucero ya no habla.", "Ruidos falsos: los silencios son reales (2 golpes).", "Pinta zumba a ritmo: «por aquí».", "El pantano se levanta como un telón.", "El golem sale de su escondite y croa." } },
	["cueva_de_los_hongos"] = { id = "cueva_de_los_hongos", tipo = "capitulo", n = 17, act = 4, nombre = "Cueva de los Hongos", golem = "hongos", golemNombre = "Golem de los Hongos", nota = 64, tecla = "blanca", lugar = "Una cueva con hongos que se encienden de a poco", cielo = "noche", animo = "celesta onírica y un pulso lento", bpm = { 82, 86 }, foco = "frases de 5 golpes (5/4)", levelId = false, existente = false, audioId = "", requiere = { completa = { "pantano_sin_luna" } }, recompensa = { notas = 60, estela = "Estela de Esporas" }, despierta = "Su sombrero de seta se infla y suelta esporas de luz que forman un mapa.", babble = "Pomf… po-po-pomf…?", aparece = "Lucero; Maruja Cantera (primera vez, por toques)", beats = { "Cueva oscura; hongos apagados.", "Frases de 5 golpes: raro, pero el cuerpo lo aprende.", "Maruja golpea una roca: tac-tac-tac. Lucero entiende.", "Un sueño compartido: la voz de Lucero en una burbuja.", "El sombrero se enciende como una lámpara." } },
	["camara_de_cristal"] = { id = "camara_de_cristal", tipo = "capitulo", n = 18, act = 4, nombre = "Cámara de Cristal", golem = "cristal", golemNombre = "Golem de Cristal", nota = 65, tecla = "blanca", lugar = "Una cámara de cristales con el eco más largo del mundo", cielo = "noche", animo = "arpa de cristal, notas largas y brillantes", bpm = { 110, 114 }, foco = "precisión: frases de 3 golpes (3/4)", levelId = false, existente = false, audioId = "", requiere = { completa = { "cueva_de_los_hongos" } }, recompensa = { notas = 60, estela = "Estela de Cristal" }, despierta = "Su cristal de hombro vibra con una nota pura y la lanza al aire.", babble = "¡Tiiin-ling! Ti-ling.", aparece = "Maruja Cantera", beats = { "Cámara oscura; cristales que no reflejan nada.", "Frases de tres: valsecito exacto.", "El cristal grande suena, pero falta una nota.", "El golem ofrece la punta de su hombro: se parte.", "La nota viaja por toda la cámara." } },
	["ruinas_del_gran_teatro"] = { id = "ruinas_del_gran_teatro", tipo = "capitulo", n = 19, act = 4, nombre = "Ruinas del Gran Teatro", golem = "ruinas", golemNombre = "Golem de las Ruinas", nota = 66, tecla = "negra", lugar = "Lo que queda del Gran Teatro, bajo tierra: butacas, telones, el foso de la orquesta", cielo = "noche", animo = "piano lento y violonchelo, muy emotivo", bpm = { 74, 78 }, foco = "pocos giros, cámara larga: el nivel más emocional", levelId = false, existente = false, audioId = "", requiere = { completa = { "camara_de_cristal" } }, recompensa = { notas = 60, estela = "Estela de Piedras" }, despierta = "Sus piedras flotantes forman, una a una, los 6 murales de la historia.", babble = "Mmmh… arr-oo… mmhh.", aparece = "Maruja; vislumbre de Madama Batuta", beats = { "Butacas cubiertas de polvo y fieltro.", "Un pasillo largo: cada giro enciende una butaca.", "Seis piedras flotan y muestran seis escenas (sin texto).", "Madama Batuta, dorada y dormida, entre telones.", "El golem baja la cabeza: perdona sin decirlo." } },
	["corazon_del_volcan"] = { id = "corazon_del_volcan", tipo = "capitulo", n = 20, act = 4, nombre = "Corazón del Volcán", golem = "volcan", golemNombre = "Golem del Volcán", nota = 67, tecla = "blanca", lugar = "Las fraguas del Foso, donde se fundió la campana del Calderón", cielo = "noche", animo = "percusión fuerte, bajo y metales, el nivel más duro", bpm = { 122, 126 }, foco = "máxima densidad de giros del acto", levelId = false, existente = false, audioId = "", requiere = { completa = { "ruinas_del_gran_teatro" } }, recompensa = { notas = 60, estela = "Estela de Brasas" }, despierta = "Su cráter humea y lanza un chorro de brasas que derrite el fieltro del techo.", babble = "¡RRRUM-ba-BUM!", aparece = "Maruja; Lucero", beats = { "Una fragua gigante, fría; el fieltro cubre todo.", "Ráfagas densas: cada acierto enciende una llama.", "La campana del Calderón, rota, cuelga del techo.", "Todo estalla en la corchea: el Volcán ruge.", "El golem respira: ya no quema, calienta." } },
	["concertino_foso"] = { id = "concertino_foso", tipo = "concertino", n = 4, act = 4, nombre = "El Concierto del Foso", lugar = "el Escenario", cielo = "noche", bpm = { 78, 124 }, mezcla = { "pantano_sin_luna", "cueva_de_los_hongos", "camara_de_cristal", "ruinas_del_gran_teatro", "corazon_del_volcan" }, jefe = "Mudo Polilla (comen el color) + el fieltro del techo", levelId = false, existente = false, audioId = "", requiere = { completa = { "pantano_sin_luna", "cueva_de_los_hongos", "camara_de_cristal", "ruinas_del_gran_teatro", "corazon_del_volcan" } }, recompensa = { notas = 150, hilo = "Hilo de la Noche" }, pasa = "Todo el Foso suena a medias; Lucero tararea con Pinta y la voz empieza a volver. La campana del Calderón, rota, cae y el fieltro se derrite. Lucero dice: «Sigue.»", premio = "Hilo de la Noche; cielos noche y tormenta; título «Oyente de la Noche»; vuelve la voz de Lucero." },
	["nubes_de_tormenta"] = { id = "nubes_de_tormenta", tipo = "capitulo", n = 21, act = 5, nombre = "Nubes de Tormenta", golem = "tormenta", golemNombre = "Golem de la Tormenta", nota = 68, tecla = "negra", lugar = "Nubes enormes con relámpagos detenidos a mitad de camino", cielo = "tormenta", animo = "orquesta con tambores y cuerdas rápidas", bpm = { 130, 134 }, foco = "tempo alto; truenos en el golpe", levelId = false, existente = false, audioId = "", requiere = { completa = { "concertino_foso" } }, recompensa = { notas = 60, estela = "Estela de Relámpagos" }, despierta = "Estalla un trueno en el golpe y la lluvia empieza como un aplauso.", babble = "¡Bzzt-KRAK! Bzzt!", aparece = "Aníbal Barlovento (primera vez)", beats = { "Rayos detenidos, nubes sin moverse.", "Cada acierto es un trueno en el golpe.", "Barlovento asoma por un claro: «Hoy sopla del Sur».", "La tormenta se vuelve orquesta.", "El golem sonríe: la lluvia suena a aplauso." } },
	["valle_invernal"] = { id = "valle_invernal", tipo = "capitulo", n = 22, act = 5, nombre = "Valle Invernal", golem = "invierno", golemNombre = "Golem de Invierno", nota = 69, tecla = "blanca", lugar = "Un valle blanco con copos congelados en el aire", cielo = "aurora", animo = "piano y cuerdas, frío pero acogedor", bpm = { 98, 102 }, foco = "giros dobles en el mismo compás (hielo resbaladizo)", levelId = false, existente = false, audioId = "", requiere = { completa = { "concertino_foso" } }, recompensa = { notas = 60, estela = "Estela de Nieve" }, despierta = "Se le caen los carámbanos de la barba y refunfuña con los brazos cruzados… sonriendo.", babble = "Grrrmf. Hmpf. …Grmf.", aparece = "Aníbal Barlovento", beats = { "Copos quietos; Lucero tiembla.", "Hielo resbaladizo: giros dobles.", "El golem la carga sin decir palabra.", "Los copos caen a ritmo.", "Refunfuña… y se le escapa una sonrisa." } },
	["glaciar_gigante"] = { id = "glaciar_gigante", tipo = "capitulo", n = 23, act = 5, nombre = "Glaciar Gigante", golem = "glaciar", golemNombre = "Golem del Glaciar", nota = 70, tecla = "negra", lugar = "Un glaciar enorme con un golem tan grande que parece una montaña", cielo = "aurora", animo = "cuerdas graves, golpes lentos como pasos", bpm = { 86, 90 }, foco = "golpes pesados y lentos", levelId = false, existente = false, audioId = "", requiere = { completa = { "concertino_foso" } }, recompensa = { notas = 60, estela = "Estela de Hielo" }, despierta = "Se endereza (crujen los hielos) y extiende el iceberg-hombro como puente.", babble = "Brrr-RUUM… bruu.", aparece = "Aníbal Barlovento", beats = { "Un iceberg inmóvil que parece una montaña.", "Pasos lentos y pesados, en los golpes graves.", "Las grietas: hay que saltar entre bloques.", "El gigante se agacha: es un puente.", "Se le cae un pingüino del hombro; lo atrapa." } },
	["aurora_boreal"] = { id = "aurora_boreal", tipo = "capitulo", n = 24, act = 5, nombre = "Aurora Boreal", golem = "aurora", golemNombre = "Golem de la Aurora", nota = 71, tecla = "blanca", lugar = "Un cielo de auroras congeladas en cintas de luz", cielo = "aurora", animo = "coros y cuerdas etéreas, el nivel más bello", bpm = { 106, 110 }, foco = "curvas largas y flujo", levelId = false, existente = false, audioId = "", requiere = { completa = { "concertino_foso" } }, recompensa = { notas = 60, estela = "Estela de Aurora" }, despierta = "La capucha se abre; el único ojo brilla; las cintas de aurora empiezan a moverse como una partitura.", babble = "Aaa-ooo-iii (coro)", aparece = "Aníbal Barlovento; Lucero", beats = { "Cintas de aurora inmóviles como seda.", "Flujo largo: cada giro mueve una cinta.", "Las cintas forman un pentagrama.", "El golem canta (un coro de una sola voz).", "Las cintas se hacen camino." } },
	["la_montana_anciana"] = { id = "la_montana_anciana", tipo = "capitulo", n = 25, act = 5, nombre = "La Montaña Anciana", golem = "montana", golemNombre = "Golem Anciano de la Montaña", nota = 72, tecla = "blanca", lugar = "La cumbre: el golem más viejo, con tres picos nevados y el Faro de los Vientos en su hombro", cielo = "aurora", animo = "de lento a épico: empieza casi parado y termina a toda orquesta", bpm = { 84, 144 }, foco = "acelerando: la velocidad sube en escalones", levelId = false, existente = false, audioId = "", requiere = { completa = { "concertino_foso" }, algunos = { n = 3, de = { "nubes_de_tormenta", "valle_invernal", "glaciar_gigante", "aurora_boreal" } } }, recompensa = { notas = 60, estela = "Estela de Cumbre" }, despierta = "Levanta la cabeza (tardó una eternidad), mira al Calderón y su nota cierra la octava.", babble = "Muuuu… mmmm… ¡MUUU!", aparece = "Aníbal Barlovento; Lucero", beats = { "La montaña casi inmóvil; el viento detenido.", "Escalones de velocidad: cada uno es un tramo más rápido.", "Barlovento entrega su bufanda: el hilo.", "Se ve el Calderón: un arco gris enorme.", "La montaña levanta la cabeza: Do agudo." } },
	["gran_concertino"] = { id = "gran_concertino", tipo = "concertino", n = 5, act = 5, nombre = "El Gran Concertino", lugar = "el Escenario", cielo = "aurora", bpm = { 88, 144 }, mezcla = { "nubes_de_tormenta", "valle_invernal", "glaciar_gigante", "aurora_boreal", "la_montana_anciana" }, jefe = "Los tres tipos de Mudos, y las motas de fieltro", levelId = false, existente = false, audioId = "", requiere = { completa = { "nubes_de_tormenta", "valle_invernal", "glaciar_gigante", "aurora_boreal", "la_montana_anciana" } }, recompensa = { notas = 150, hilo = "Hilo de la Cima" }, pasa = "Los 25 golems despiertan a la vez y tocan su tecla en el Gran Teclado de la plaza. Madama Batuta, dorada, aparece como silueta dentro del Calderón.", premio = "Hilo de la Cima; cielo aurora; título «Voz de la Cima»; se abre «La Última Nota»." },
	["la_ultima_nota"] = { id = "la_ultima_nota", tipo = "final", n = 26, act = 6, nombre = "La Última Nota", lugar = "Dentro del Calderón, sobre el Gran Teatro entero", cielo = "cosmos", bpm = { 100, 60 }, partes = { { "I. Ritardando", "El tempo baja de 100 a 60: el mundo se hace lento. Los Mudos muestran falsas entradas (luces que parpadean sin compás). Aprendes a fiarte del oído." }, { "II. Fermata", "Ocho golpes SIN GIRAR mientras la música se queda en un acorde. El camino es recto, el cielo se calla. Los Mudos dan falsas señales; quien se quede quieto lo supera. «El silencio también es música.»" }, { "III. La Última", "Un solo giro final, a destiempo de lo que el jugador esperaba: la línea marca el compás y Lucero toca la nota (la nota 26: la que faltaba). El Calderón se abre." } }, levelId = false, existente = false, audioId = "", requiere = { completa = { "gran_concertino" } }, recompensa = { notas = 500, hilo = "Hilo de la Última Nota" }, premio = "Hilo de la Última Nota; título «Última Nota»; logro «Terminar bien»; se abre el Bis." },
	["bis"] = { id = "bis", tipo = "bis", n = 27, act = 6, nombre = "Bis: Canción Nueva", lugar = "La plaza al amanecer, con todos", cielo = "primavera", bpm = { 110, 110 }, levelId = false, existente = false, audioId = "", requiere = { completa = { "la_ultima_nota" } }, recompensa = { notas = 200 } },
}

-- (arriba, StoryData.BIBLIA: los niveles de la biblia v1, tal cual, como fuente de textos)

local NEGRAS = { [1] = true, [3] = true, [6] = true, [8] = true, [10] = true } -- semitonos negros dentro de la octava
local function teclaDe(golem)
	for n, g in ipairs(StoryData.TECLAS) do
		if g == golem then
			return n
		end
	end
	return nil
end
local function bibliaDe(golem)
	for _, b in pairs(StoryData.BIBLIA) do
		if b.golem == golem then
			return b
		end
	end
	return nil
end

StoryData.NIVELES = {}
StoryData.ORDEN = {}
do
	local porPista = {}
	for _, f in ipairs(LISTA) do
		local id, tipo, pista, nombre = f[1], f[2], f[3], f[4]
		local nivel = { id = id, tipo = tipo, pista = pista, act = pista, nombre = nombre, levelId = f.levelId or false, golem = f.golem }
		if f.golem then
			local n = teclaDe(f.golem)
			local b = bibliaDe(f.golem) or {}
			nivel.n = n
			nivel.nota = StoryData.NOTA_BASE + n - 1
			nivel.tecla = NEGRAS[(n - 1) % 12] and "negra" or "blanca"
			nivel.golemNombre = b.golemNombre
			nivel.lugar, nivel.despierta, nivel.babble, nivel.beats = b.lugar, b.despierta, b.babble, b.beats
			nivel.biblia = b.id
		end
		local p = StoryData.PISTAS[pista]
		nivel.cielo = p and p.cielo or (tipo == "final" and "cosmos") or "primavera"
		StoryData.NIVELES[id] = nivel
		table.insert(StoryData.ORDEN, id)
		porPista[pista] = porPista[pista] or {}
		table.insert(porPista[pista], nivel)
	end
	-- lo que pide cada uno: la Pista anterior entera (su Concertino); el
	-- Concertino, los golems de su Pista; el final, el Gran Concertino
	for _, nivel in pairs(StoryData.NIVELES) do
		local p = StoryData.PISTAS[nivel.pista]
		if nivel.tipo == "prologo" then
			nivel.requiere = {}
		elseif nivel.tipo == "capitulo" then
			local antes = StoryData.PISTAS[nivel.pista - 1]
			nivel.requiere = { completa = { antes and antes.concertino or "prologo" } }
		elseif nivel.tipo == "concertino" then
			nivel.requiere = { completa = table.clone(p.capitulos) }
			nivel.mezcla = p.capitulos
		elseif nivel.tipo == "final" then
			nivel.requiere = { completa = { "gran_concertino" } }
		else
			nivel.requiere = { completa = { "la_ultima_nota" } }
		end
	end
end

-- los ids de la biblia v1 (los usan los datos de Grok) -> los de ahora, por golem
StoryData.ALIAS = { prologo_tutorial = "prologo", concertino_alba = "concertino_primavera", concertino_mediodia = "ruta_de_ambar",
	concertino_atardecer = "concertino_invierno", concertino_foso = "concierto_del_foso", ciudad_de_neon = "farolas_de_luciernagas",
	ruinas_del_gran_teatro = "ruinas_del_primer_teatro", corazon_del_volcan = "la_fragua" }
for id, b in pairs(StoryData.BIBLIA) do
	if b.golem and not StoryData.NIVELES[id] and not StoryData.ALIAS[id] then
		for nid, n in pairs(StoryData.NIVELES) do
			if n.golem == b.golem then
				StoryData.ALIAS[id] = nid
			end
		end
	end
end

-- Desbloqueos: `cuando` usa { completa = id } | { pagina = id } | { siempre } | { final_b }.
-- Al completar el Concertino, la Pista recupera el color y su zona del Campamento se abre (LORE 9).
StoryData.DESBLOQUEOS = {
	{ id = "zona_granja", tipo = "zona", nombre = "La Granja", cuando = { completa = "concertino_primavera" }, dura = false },
	{ id = "zona_desierto", tipo = "zona", nombre = "El Desierto", cuando = { completa = "ruta_de_ambar" }, dura = false },
	{ id = "zona_oeste", tipo = "zona", nombre = "El Lejano Oeste", cuando = { completa = "ruta_de_ambar" }, dura = false },
	{ id = "zona_sabana", tipo = "zona", nombre = "La Sabana", cuando = { completa = "ruta_de_ambar" }, dura = false },
	{ id = "zona_invierno", tipo = "zona", nombre = "El Invierno", cuando = { completa = "concertino_invierno" }, dura = false },
	{ id = "zona_selva", tipo = "zona", nombre = "La Selva", cuando = { completa = "concertino_selva" }, dura = false },
	{ id = "zona_bambu", tipo = "zona", nombre = "El Jardín de Bambú", cuando = { completa = "concertino_selva" }, dura = false },
	{ id = "zona_otono", tipo = "zona", nombre = "El Bosque de Otoño", cuando = { completa = "concertino_otono" }, dura = false },
	-- los sitios de la historia (Fase 7): se abren cuando su mentor entra en escena
	{ id = "zona_muelle", tipo = "zona", nombre = "Muelle de la Capitana", cuando = { completa = "ruta_de_ambar" }, dura = true },
	{ id = "zona_foso", tipo = "zona", nombre = "El Foso", cuando = { completa = "concertino_invierno" }, dura = true },
	{ id = "zona_camara_eco", tipo = "zona", nombre = "La Cámara del Eco", cuando = { pagina = "plano" }, dura = true },
	{ id = "zona_mirador", tipo = "zona", nombre = "Mirador del Calderón", cuando = { completa = "concertino_otono" }, dura = true },
	{ id = "zona_teclado", tipo = "zona", nombre = "El Gran Teclado", cuando = { siempre = true }, dura = false },
	{ id = "zona_escenario", tipo = "zona", nombre = "El Escenario restaurado", cuando = { siempre = true }, dura = false },
	{ id = "cielo_primavera", tipo = "cielo", nombre = "El de siempre (menta y durazno)", sky = "primavera", cuando = { siempre = true }, dura = true },
	{ id = "cielo_amanecer", tipo = "cielo", nombre = "Amanecer", sky = "amanecer", cuando = { completa = "concertino_primavera" }, dura = true },
	{ id = "cielo_dia", tipo = "cielo", nombre = "Día soleado", sky = "dia", cuando = { completa = "ruta_de_ambar" }, dura = true },
	{ id = "cielo_atardecer", tipo = "cielo", nombre = "Atardecer", sky = "atardecer", cuando = { completa = "concertino_invierno" }, dura = true },
	{ id = "cielo_noche", tipo = "cielo", nombre = "Noche estrellada", sky = "noche", cuando = { completa = "concierto_del_foso" }, dura = true },
	{ id = "cielo_tormenta", tipo = "cielo", nombre = "Tormenta", sky = "tormenta", cuando = { completa = "concertino_selva" }, dura = true },
	{ id = "cielo_aurora", tipo = "cielo", nombre = "Aurora boreal", sky = "aurora", cuando = { completa = "gran_concertino" }, dura = true },
	{ id = "cielo_cosmos", tipo = "cielo", nombre = "Cosmos musical", sky = "cosmos", cuando = { completa = "la_ultima_nota" }, dura = true },
	{ id = "modo_descanso", tipo = "modo", nombre = "Descanso", cuando = { final_b = true }, dura = true },
	-- (el modo Espejo y el Dúo de pareja no existen en el juego: LORE 13, por decidir)
}

-- LAS 10 PÁGINAS (LORE 11). Las da Doña Concha y se ven en el Libreto.
StoryData.PAGINAS = {
	{ n = 1, id = "cartel", via = "Torre del Ritmo", cond = "Subir la Torre del Ritmo tras la Primavera", quien = "Cartel pegado en lo alto", texto = "«Función de Despedida. Mañana, última nota. Canta Lira.»" },
	{ n = 2, id = "bota", via = "Pesca", cond = "Pescar la bota vieja", quien = "Doña Concha", texto = "«Sor, no te quedes tras el telón. Ven a ver la función. — C.»" },
	{ n = 3, id = "partida", via = "Club de mesa", cond = "Ganarle a Tictac en el club", quien = "Tictac", texto = "«Perder también es terminar. Tictac lo sabe y sigue jugando.»" },
	{ n = 4, id = "plano", via = "Galería de juegos", cond = "Encender los 15 faroles de la Galería (ganar los 15 juegos)", quien = "Maruja Cantera", texto = "«Para guardar el telón. Pedido de Sor. No pregunté para qué.»" },
	{ n = 5, id = "pendulo", via = "Tambor del Compás", cond = "Tambor del Compás con 90 % o más", quien = "Maese Péndulo", texto = "«Sor nunca perdió el compás. Por eso me dolió que lo detuviera.»" },
	{ n = 6, id = "badajo", via = "La Comba de los Golems", cond = "La Comba: 40 saltos seguidos", quien = "Doña Badajo", texto = "«Esa noche las campanas sonaron una sola vez. Y se quedó el eco.»" },
	{ n = 7, id = "agujas", via = "Duelo de Líneas", cond = "Duelo de Líneas: 3 rondas ganadas en una sesión", quien = "Don Agujas", texto = "«Nunca descarrilé un tren. Menos el de esa noche: se quedó parado en la vía.»" },
	{ n = 8, id = "fuelle", via = "La Orquesta del Granero", cond = "La Orquesta: «Bravo» en las 3 piezas", quien = "Maese Fuelle", texto = "«El último acorde era hermoso. Ese era el problema: nadie quería que acabara.»" },
	{ n = 9, id = "crisol", via = "La Campanería", cond = "La Campanería sin fallar una campana", quien = "Tío Crisol", texto = "«Fundí la campana grande del Calderón sin saber para qué. Ella tampoco.»" },
	{ n = 10, id = "animales", via = "Eventos de animales", cond = "Los 9 eventos de animales («Guardabosques»)", quien = "Los animales", texto = "«Los animales no dejaron de cantar. Solo bajaron la voz para no molestar.»" },
}
StoryData.PAGINA_FINAL = "Con las diez, Doña Concha cose el compás que faltaba: una línea de la Directora, «Si lees esto: termina bien, con cariño. — B.». Abre el Final B."

-- LAS ESCENAS (LORE 9.2; ids de la biblia, C00…C20). `dur` en segundos.
StoryData.ESCENAS = {
	{ id = "C00", clave = "apertura_la_nota_ultima", titulo = "Apertura (sin palabras)", cuando = { inicio = true }, dur = 30, resumen = "La Partitura viva; el Gran Teatro; Batuta dirige, Coda mezcla, Lira canta; el fader baja; Sordina baja el Calderón; los golems se vuelven piedra; la Nota cae a la Primavera." },
	{ id = "C01", clave = "prologo_plaza_gris", titulo = "La plaza gris", cuando = { escena = "C00" }, dur = 25, resumen = "El Campamento gris; Pinta zumba; Lucero encuentra la Línea." },
	{ id = "C03", clave = "despertar_compas", titulo = "Primera tecla", cuando = { completa = "prologo" }, dur = 25, resumen = "El Compás despierta; la primera tecla del Gran Teclado suena en la plaza." },
	{ id = "C02", clave = "concha_emerge", titulo = "«Chisss.»", cuando = { escena = "C03" }, dur = 20, resumen = "Doña Concha asoma de su concha en el Escenario: «Chisss.»" },
	{ id = "C04", clave = "despertar_golem", titulo = "Despertar de golem (plantilla)", cuando = { despertar = true }, dur = 10, resumen = "Plantilla de cámara con el clip propio del golem, su balbuceo y su nota en el Gran Teclado." },
	{ id = "C05", clave = "primer_duo", titulo = "El primer Dúo", cuando = { completa = "petalos_en_el_aire" }, dur = 25, resumen = "En Pétalos en el Aire, el primer Dúo: los pétalos caen cuando la Línea y Lucero suenan juntas." },
	{ id = "C07", clave = "sordina_de_lejos", titulo = "Una silueta", cuando = { completa = "concertino_primavera" }, dur = 15, resumen = "Los Mudos tapan el Escenario y las teclas los espantan; en el horizonte, una silueta alta con un cono." },
	{ id = "C06", clave = "primer_pulso", titulo = "Primer Pulso", cuando = { evento = "torre_subida", tras = "concertino_primavera" }, dur = 30, resumen = "Al subir la Torre, el Primer Pulso." },
	{ id = "C08", clave = "tarabita_se_presenta", titulo = "La cabina", cuando = { escena = "C07" }, dur = 20, resumen = "Doña Tarabita y su cabina cruzan los cañones." },
	{ id = "C09", clave = "cruce_de_los_golems", titulo = "Cabina llena", cuando = { completa = "ruta_de_ambar" }, dur = 25, resumen = "Tarabita lleva a los golems a la plaza en su cabina llena." },
	{ id = "C10", clave = "la_corchea_zarpa", titulo = "La Corchea", cuando = { escena = "C09" }, dur = 20, resumen = "La Corchea de la Capitana navega entre el hielo." },
	{ id = "C12", clave = "era_un_buen_hombre", titulo = "«Era un buen hombre»", cuando = { completa = "senda_de_escarcha" }, dur = 25, resumen = "La Capitana habla de Sordina: «Era un buen hombre. Solo tenía miedo.»" },
	{ id = "C13", clave = "el_dedo_de_fieltro", titulo = "Un dedo de fieltro", cuando = { completa = "concertino_invierno" }, dur = 40, resumen = "Sordina aparece en persona, camina sin pisar y le pone un dedo de fieltro en los labios a Lucero." },
	{ id = "C14", clave = "descenso_al_foso", titulo = "El Foso", cuando = { escena = "C13" }, dur = 30, resumen = "Se baja por el Foso del Campamento." },
	{ id = "C15", clave = "murales_de_las_ruinas", titulo = "Seis piedras", cuando = { completa = "ruinas_del_primer_teatro" }, dur = 50, resumen = "Seis piedras muestran el Fundido entero, sin texto." },
	{ id = "C16", clave = "la_voz_de_lucero", titulo = "«Sigue.»", cuando = { completa = "concierto_del_foso" }, dur = 35, resumen = "Lucero tararea con Pinta, la voz vuelve, la campana rota cae, el fieltro se derrite: «Sigue.»" },
	{ id = "C11", clave = "lo_que_vio_el_arrecife", titulo = "El recuerdo del arrecife", cuando = { completa = "arrecife_de_campanillas" }, dur = 30, resumen = "El Arrecife muestra lo que vio la noche del Fundido." },
	{ id = "C17", clave = "los_veinticinco", titulo = "Los veinticinco", cuando = { completa = "gran_concertino" }, dur = 40, resumen = "Los 25 golems tocan juntos su tecla en el Gran Teclado; dentro del Calderón, la silueta dorada de Madama Batuta." },
	{ id = "C18", clave = "el_calderon", titulo = "El Calderón", cuando = { inicia = "la_ultima_nota" }, dur = 45, resumen = "Sordina frente al telón gris: «Quédate.» La Línea avanza." },
	{ id = "C19", clave = "la_ultima_nota", titulo = "La última nota", cuando = { completa = "la_ultima_nota" }, dur = 60, resumen = "Coda sube el fader. Cuatro segundos de silencio. Sordina suelta el Calderón y se sienta en la primera butaca." },
	{ id = "C20", clave = "epilogo_bis", titulo = "Bis", cuando = { completa = "bis" }, dur = 60, resumen = "El Campamento al amanecer, con todos. Batuta entrega la Batuta en blanco." },
	{ id = "FB", clave = "un_compas_de_silencio", titulo = "Un compás de silencio (Final B)", cuando = { final_b = true }, dur = 40, resumen = "Batuta le da su batuta a Sordina: dirige un compás de silencio." },
}

StoryData.DESPERTAR_PLANTILLA = { duracion = 12, planos = { "pg_lugar", "contra_cara", "pm_despertar", "corte_tecla" } }

StoryData.DIALOGOS = {
	lucero = {
		inicio = { "Mira. Las mariquitas se mueven.", "Vamos." },
		acto1 = { "Otra vez. Tú pones el compás, yo la nota." },
		acto2 = { "Más lejos." },
		acto3 = { "Qué bonito. Y qué triste." },
		acto4 = { "…" },
		voz = { "Sigue." },
		acto5 = { "Tú el compás, yo la nota.", "Ya casi." },
	},
	concha = {
		acto1 = { "Chisss. Que hay función.", "¿Me pasas la página uno?" },
		acto2 = { "Se oye algo del otro lado.", "El libreto pesa más hoy." },
		acto3 = { "Sor siempre apagaba despacio.", "Todo atardecer es una despedida." },
		acto4 = { "Aquí abajo se oye todo.", "Chisss… escucha a Lucero." },
		acto5 = { "Ya casi. Ya casi.", "Termina bien, mijo." },
		post = { "Siempre quise verla de frente.", "Mañana, función nueva." },
	},
	tarabita = {
		idle = { "¡Móntate, mija, que el cable aguanta!", "Del otro lado se oye algo.", "No mire abajo, mijo." },
	},
	diapason = {
		idle = { "¡La mar también tiene su La!", "Afinar es escuchar con cariño.", "Era un buen hombre. Solo tenía miedo." },
	},
	cantera = {
		idle = { "…tac, tac-tac, tac.", "Aquí abajo se oye todo. Todo.", "Cuidado con la cabeza." },
	},
	barlovento = {
		idle = { "Hoy sopla del Sur. Buen día para soltar.", "Terminar bien es un arte, mijo.", "El viento no se queda con nada." },
	},
	batuta = {
		idle = { "Gracias por escuchar hasta el final.", "Una canción que termina deja sitio a la siguiente.", "No eras la única nota. Eras la que no se quedó quieta." },
	},
	sordina = {
		calderon = { "Shhh.", "Quédate.", "Todo lo que suena se acaba.", "¿Para qué terminar?" },
		final = { "…Qué hermoso. Se acabó. Y no duele." },
		post = { "Shhh… escucha.", "Qué hermoso.", "Hoy no me quedo. Mañana vuelvo.", "Todo termina. Y vuelve a empezar.", "…Gracias.", "Siéntate un rato.", "Se acabó. Y no duele." },
	},
	tictac = {
		idle = { "Llegan tarde. Pero llegan.", "Perder también es jugar.", "Otra partida." },
	},
}

-- EL CAMPAMENTO SE CURA: según las Pistas completas (0..7) y el final (8)
StoryData.CALDERON_ESCALA = { [0] = 1.0, [1] = 0.88, [2] = 0.76, [3] = 0.64, [4] = 0.52, [5] = 0.4, [6] = 0.28, [7] = 0.16, [8] = 0 } -- el arco gris del cielo
StoryData.ESCENARIO_ESTADO = { [0] = 0, [1] = 1, [2] = 2, [3] = 2, [4] = 3, [5] = 3, [6] = 4, [7] = 4, [8] = 5 } -- el Escenario: 0 gris … 5 completo

-- Mismo formato que Achievements.LIST ({ id, name, desc, stat, goal, reward }); las stats las calcula StoryData.stats
StoryData.LOGROS = {
	{ id = "primera-tecla", name = "Primera tecla", desc = "Despierta al primer golem", stat = "storyKeys", goal = 1, reward = 50 },
	{ id = "una-octava", name = "Una octava", desc = "Enciende 13 teclas", stat = "storyKeys", goal = 13, reward = 150 },
	{ id = "dos-octavas", name = "Dos octavas", desc = "Enciende las 25 teclas", stat = "storyKeys", goal = 25, reward = 300 },
	{ id = "concertinos", name = "Directora de orquesta", desc = "Completa los 7 Concertinos", stat = "storyConcertinos", goal = 7, reward = 300 },
	{ id = "paginas-5", name = "Lectora del libreto", desc = "Encuentra 5 Páginas", stat = "storyPages", goal = 5, reward = 150 },
	{ id = "paginas-10", name = "La partitura entera", desc = "Encuentra las 10 Páginas", stat = "storyPages", goal = 10, reward = 300, secret = true },
	{ id = "terminar-bien", name = "Terminar bien", desc = "Completa La Última Nota", stat = "storyFinal", goal = 1, reward = 500 },
	{ id = "teclado-dorado", name = "Teclado dorado", desc = "25 teclas con sello dorado", stat = "storyGold", goal = 25, reward = 500 },
}

-- un título por Pista, y los del final
StoryData.TITULOS = { "Afinador del Alba", "Viajero del Mediodía", "Despedidor del Atardecer", "Oyente de la Noche", "Voz de la Tormenta",
	"Eco de las Luciérnagas", "Voz de la Cima", "Última Nota", "Guardián del Silencio", "Teclado Completo" }

StoryData.FLAGS = {
	"apertura_vista", "prologo_visto", "concha_conocida", "duo_presentado", "primer_pulso", "sordina_visto",
	"lucero_muda", "lucero_voz", "murales_vistos", "final_a", "final_b", "final_bis",
}

----------------------------------------------------------------------
-- Cuentas de progreso (puras)
----------------------------------------------------------------------

local function rec(progreso, id)
	local r = progreso and progreso[id]
	if r == true then
		return { done = true }
	end
	if type(r) == "table" then
		return r
	end
	return nil
end

-- el id de ahora (acepta los de la biblia v1)
function StoryData.id(id)
	return StoryData.ALIAS[id] or id
end

-- el registro de juego de un nivel de la historia (el de su nivel de verdad, si existe)
local function registro(progreso, id)
	local nivel = StoryData.NIVELES[StoryData.id(id)]
	if not nivel then
		return rec(progreso, id)
	end
	if nivel.levelId then
		return rec(progreso, nivel.levelId) or rec(progreso, nivel.id)
	end
	return rec(progreso, nivel.id)
end

function StoryData.completado(progreso, id)
	local nivel = StoryData.NIVELES[StoryData.id(id)]
	if nivel and nivel.tipo == "prologo" then
		local s = progreso and progreso._story
		if type(s) == "table" and s.prologue == true then
			return true
		end
	end
	local r = registro(progreso, id)
	return r ~= nil and r.done == true
end

local function cumple(req, progreso)
	for _, id in ipairs(req.completa or {}) do
		if not StoryData.completado(progreso, id) then
			return false
		end
	end
	return true
end

-- ¿Se puede jugar este nivel de la historia?
function StoryData.abierto(id, progreso)
	local nivel = StoryData.NIVELES[StoryData.id(id)]
	return nivel ~= nil and cumple(nivel.requiere, progreso)
end

-- bloqueado | abierto | completado | afinado | coronado | maestro
function StoryData.estado(id, progreso)
	if not StoryData.abierto(id, progreso) then
		return "bloqueado"
	end
	if not StoryData.completado(progreso, id) then
		return "abierto"
	end
	local r = registro(progreso, id) or {}
	local total = type(r.of) == "number" and r.of or 10
	local afinado = (r.diamonds or 0) >= total
	local coronado = (r.crowns or 0) >= 3
	if afinado and coronado then
		return "maestro"
	elseif afinado then
		return "afinado"
	elseif coronado then
		return "coronado"
	end
	return "completado"
end

-- el nivel de la historia de la tecla n (1..25)
function StoryData.nivelDeTecla(n)
	local golem = StoryData.TECLAS[n]
	for _, id in ipairs(StoryData.ORDEN) do
		if StoryData.NIVELES[id].golem == golem then
			return id
		end
	end
	return nil
end

-- Teclas encendidas del Gran Teclado = golems despiertos (0..25).
function StoryData.teclas(progreso)
	local n = 0
	for t = 1, #StoryData.TECLAS do
		if StoryData.completado(progreso, StoryData.nivelDeTecla(t)) then
			n += 1
		end
	end
	return n
end

-- Cuántas Pistas están completas (su Concertino hecho, en orden): 0..7; 8 con La Última Nota.
function StoryData.actosCompletos(progreso)
	local n = 0
	for a = 1, #StoryData.PISTAS do
		if StoryData.completado(progreso, StoryData.PISTAS[a].concertino) then
			n = a
		else
			break
		end
	end
	if n == #StoryData.PISTAS and StoryData.completado(progreso, "la_ultima_nota") then
		n += 1
	end
	return n
end
StoryData.pistasCompletas = StoryData.actosCompletos

-- La Pista en la que va el jugador (1..7; 8 = el Núcleo; 9 = después)
function StoryData.pistaActual(progreso)
	return StoryData.actosCompletos(progreso) + 1
end

function StoryData.paginas(progreso)
	local n = 0
	local p = progreso and progreso._story and progreso._story.pages
	if type(p) == "table" then
		for _, pg in ipairs(StoryData.PAGINAS) do
			if p[pg.id] then
				n += 1
			end
		end
	end
	return n
end

function StoryData.finalB(progreso)
	return StoryData.completado(progreso, "la_ultima_nota") and StoryData.paginas(progreso) >= #StoryData.PAGINAS
end

local function cuandoCumple(c, progreso, seen)
	if c.siempre then
		return true
	elseif c.completa then
		return StoryData.completado(progreso, c.completa)
	elseif c.abierto then
		return StoryData.abierto(c.abierto, progreso)
	elseif c.pagina then
		local p = progreso and progreso._story and progreso._story.pages
		return type(p) == "table" and p[c.pagina] == true
	elseif c.final_b then
		return StoryData.finalB(progreso)
	elseif c.escena then
		return seen ~= nil and seen[c.escena] == true
	end
	return false
end

-- Todo lo que está desbloqueado ahora: { [id] = true } (zonas, cielos, modos).
function StoryData.desbloqueados(progreso)
	local out = {}
	for _, d in ipairs(StoryData.DESBLOQUEOS) do
		if cuandoCumple(d.cuando, progreso, nil) then
			out[d.id] = true
		end
	end
	return out
end

-- Lo que se abrió entre dos fotos del progreso (para mostrar «¡Nuevo!»).
function StoryData.nuevos(antes, despues)
	local a = StoryData.desbloqueados(antes)
	local out = {}
	for _, d in ipairs(StoryData.DESBLOQUEOS) do
		if cuandoCumple(d.cuando, despues, nil) and not a[d.id] then
			table.insert(out, d.id)
		end
	end
	return out
end

-- Escenas por ver, en orden: las que cumplen su condición y no están en `seen`.
-- (inicia / evento / despertar los dispara el juego en ese momento, no se listan aquí.)
function StoryData.escenasPendientes(progreso, seen)
	seen = table.clone(seen or {})
	local out = {}
	for _, e in ipairs(StoryData.ESCENAS) do
		if not seen[e.id] then
			local c = e.cuando
			local ok = false
			if c.inicio then
				ok = true
			elseif c.completa or c.abierto or c.escena or c.final_b then
				ok = cuandoCumple(c, progreso, seen)
			end
			if ok then
				table.insert(out, e.id)
				seen[e.id] = true -- (la que va detrás de esta, en la misma tanda)
			end
		end
	end
	return out
end

function StoryData.escena(id)
	for _, e in ipairs(StoryData.ESCENAS) do
		if e.id == id then
			return e
		end
	end
	return nil
end

-- El siguiente nivel recomendado: el primero de la historia abierto y sin completar.
function StoryData.siguiente(progreso)
	for _, id in ipairs(StoryData.ORDEN) do
		if StoryData.abierto(id, progreso) and not StoryData.completado(progreso, id) then
			return id
		end
	end
	return nil
end

-- Estadísticas para los logros de historia (mismo formato que Achievements.stats).
function StoryData.stats(progreso)
	local st = { storyKeys = StoryData.teclas(progreso), storyConcertinos = 0, storyPages = StoryData.paginas(progreso), storyFinal = 0, storyGold = 0, storyDuo = 0, storyMirror = 0 }
	for _, id in ipairs(StoryData.ORDEN) do
		local nivel = StoryData.NIVELES[id]
		if nivel.tipo == "concertino" and StoryData.completado(progreso, id) then
			st.storyConcertinos += 1
		end
		if nivel.golem and StoryData.estado(id, progreso) == "maestro" then
			st.storyGold += 1
		end
	end
	if StoryData.completado(progreso, "la_ultima_nota") then
		st.storyFinal = 1
	end
	return st
end

-- Revisa que los datos se refieran a cosas que existen. Devuelve una lista de errores (vacía = bien).
function StoryData.validar()
	local errs = {}
	local function must(id, ctx)
		if not StoryData.NIVELES[StoryData.id(id)] then
			table.insert(errs, ctx .. ": no existe el nivel " .. tostring(id))
		end
	end
	local golems = {}
	for _, id in ipairs(StoryData.ORDEN) do
		local nivel = StoryData.NIVELES[id]
		for _, r in ipairs(nivel.requiere.completa or {}) do
			must(r, id)
		end
		if nivel.golem then
			if golems[nivel.golem] then
				table.insert(errs, "golem repetido: " .. nivel.golem)
			end
			golems[nivel.golem] = true
			if not nivel.n then
				table.insert(errs, id .. ": su golem no tiene tecla")
			end
		end
	end
	for n, g in ipairs(StoryData.TECLAS) do
		if not golems[g] then
			table.insert(errs, "tecla " .. n .. ": ningún nivel despierta a " .. g)
		end
	end
	for _, p in ipairs(StoryData.PISTAS) do
		must(p.concertino, "pista " .. p.id)
		for _, c in ipairs(p.capitulos) do
			must(c, "pista " .. p.id)
		end
	end
	for _, d in ipairs(StoryData.DESBLOQUEOS) do
		if d.cuando.completa then
			must(d.cuando.completa, d.id)
		end
	end
	for _, e in ipairs(StoryData.ESCENAS) do
		local c = e.cuando
		for _, k in ipairs({ "completa", "inicia", "tras" }) do
			if c[k] then
				must(c[k], e.id)
			end
		end
	end
	return errs
end

return StoryData
