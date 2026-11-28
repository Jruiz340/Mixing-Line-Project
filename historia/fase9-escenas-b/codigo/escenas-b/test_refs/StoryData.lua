--[[
	StoryData · «La Última Nota» (historia de Mixing Line)  ·  versión 1  ·  27/11/2026
	Datos PUROS (sin Roblox: se prueban en Lune/Luau) + cuentas de progreso.
	Va en ReplicatedStorage.DancingLine.StoryData. Nada aquí es aleatorio.

	El `progreso` que reciben las funciones es el registro que ya guarda
	ProgressService, más dos tablas de la historia:
	  progreso[nivelHistoria] = { done = bool, diamonds = n, crowns = n, of = n }
	  progreso._story = { flags = { [flag] = true }, pages = { [id] = true }, seen = { [escena] = true } }
	`nivelHistoria` es el `id` de abajo (p. ej. "teclas_de_marfil"); `levelId` es el
	id real del nivel en LevelData/Levels cuando exista (false = aún no hecho).

	[CONFIRMAR CON CLAUDE] marcados en la biblia: Espejo, Dúo de pareja, la zona
	subterránea y cómo se cuentan las notas de historia en ProgressService.
]]

local StoryData = {}
StoryData.VERSION = 1

StoryData.TITULO = "La Última Nota"
StoryData.LUCERO = { name = "Lucero", companera = "Pinta" } -- el nombre es solo una etiqueta: cámbialo aquí
StoryData.NOTA_BASE = 48 -- Do3 (MIDI); la tecla n suena NOTA_BASE + n - 1

StoryData.ACTOS = {
	[1] = { id = 1, nombre = "El Alba", sub = "La Canción despierta", cielo = "amanecer", mentor = "Doña Concha", miedo = "¿para qué empezar?", forma = "lineal",
		capitulos = { "teclas_de_marfil", "terrazas_de_primavera", "campo_de_girasoles", "petalos_en_el_aire", "bosque_de_bambu" }, concertino = "concertino_alba", bpm = { 88, 112 } },
	[2] = { id = 2, nombre = "El Mediodía", sub = "El camino se abre", cielo = "dia", mentor = "Doña Tarabita", miedo = "¿para qué ir lejos?", forma = "libre",
		capitulos = { "selva_inquieta", "sabana_de_acacias", "dunas_que_susurran", "oasis_sin_prisa", "canon_del_eco_rojo" }, concertino = "concertino_mediodia", bpm = { 94, 130 } },
	[3] = { id = 3, nombre = "El Atardecer", sub = "Lo que se despide", cielo = "atardecer", mentor = "Capitana Diapasón", miedo = "todo se acaba", forma = "libre",
		capitulos = { "bahia_de_la_playa", "arrecife_de_campanillas", "manglar_de_zancos", "otono_dorado", "ciudad_de_neon" }, concertino = "concertino_atardecer", bpm = { 88, 128 } },
	[4] = { id = 4, nombre = "La Noche", sub = "Escuchar en la oscuridad", cielo = "noche", mentor = "Maruja Cantera", miedo = "quédate conmigo en silencio", forma = "lineal",
		capitulos = { "pantano_sin_luna", "cueva_de_los_hongos", "camara_de_cristal", "ruinas_del_gran_teatro", "corazon_del_volcan" }, concertino = "concertino_foso", bpm = { 74, 126 } },
	[5] = { id = 5, nombre = "La Cima", sub = "Aprender a soltar", cielo = "aurora", mentor = "Aníbal Barlovento", miedo = "no sueltes", forma = "libre",
		capitulos = { "nubes_de_tormenta", "valle_invernal", "glaciar_gigante", "aurora_boreal", "la_montana_anciana" }, concertino = "gran_concertino", bpm = { 84, 144 } },
}

StoryData.NIVELES = {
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

StoryData.ORDEN = { "prologo_tutorial", "teclas_de_marfil", "terrazas_de_primavera", "campo_de_girasoles", "petalos_en_el_aire", "bosque_de_bambu", "concertino_alba", "selva_inquieta", "sabana_de_acacias", "dunas_que_susurran", "oasis_sin_prisa", "canon_del_eco_rojo", "concertino_mediodia", "bahia_de_la_playa", "arrecife_de_campanillas", "manglar_de_zancos", "otono_dorado", "ciudad_de_neon", "concertino_atardecer", "pantano_sin_luna", "cueva_de_los_hongos", "camara_de_cristal", "ruinas_del_gran_teatro", "corazon_del_volcan", "concertino_foso", "nubes_de_tormenta", "valle_invernal", "glaciar_gigante", "aurora_boreal", "la_montana_anciana", "gran_concertino", "la_ultima_nota", "bis" }

-- Desbloqueos: `cuando` usa { completa = id } | { abierto = id } | { pagina = id } | { acto = n }  (acto n completo = su Concertino hecho)
StoryData.DESBLOQUEOS = {
	{ id = "zona_granja", tipo = "zona", nombre = "La Granja", cuando = { completa = "terrazas_de_primavera" }, dura = false },
	{ id = "zona_otono", tipo = "zona", nombre = "El Bosque de Otoño", cuando = { completa = "otono_dorado" }, dura = false },
	{ id = "zona_bambu", tipo = "zona", nombre = "El Jardín de Bambú", cuando = { completa = "bosque_de_bambu" }, dura = false },
	{ id = "zona_selva", tipo = "zona", nombre = "La Selva", cuando = { completa = "selva_inquieta" }, dura = false },
	{ id = "zona_oeste", tipo = "zona", nombre = "El Lejano Oeste", cuando = { completa = "canon_del_eco_rojo" }, dura = false },
	{ id = "zona_desierto", tipo = "zona", nombre = "El Desierto", cuando = { completa = "dunas_que_susurran" }, dura = false },
	{ id = "zona_sabana", tipo = "zona", nombre = "La Sabana", cuando = { completa = "sabana_de_acacias" }, dura = false },
	{ id = "zona_invierno", tipo = "zona", nombre = "El Invierno", cuando = { completa = "valle_invernal" }, dura = false },
	{ id = "zona_muelle", tipo = "zona", nombre = "Muelle de la Capitana", cuando = { completa = "concertino_mediodia" }, dura = true },
	{ id = "zona_foso", tipo = "zona", nombre = "El Foso", cuando = { completa = "concertino_atardecer" }, dura = true },
	{ id = "zona_camara_eco", tipo = "zona", nombre = "La Cámara del Eco", cuando = { pagina = "plano" }, dura = true },
	{ id = "zona_mirador", tipo = "zona", nombre = "Mirador del Calderón", cuando = { completa = "concertino_mediodia" }, dura = true },
	{ id = "zona_teclado", tipo = "zona", nombre = "El Gran Teclado", cuando = { siempre = true }, dura = false },
	{ id = "zona_escenario", tipo = "zona", nombre = "El Escenario restaurado", cuando = { siempre = true }, dura = false },
	{ id = "cielo_primavera", tipo = "cielo", nombre = "El de siempre (menta y durazno)", sky = "primavera", cuando = { siempre = true }, dura = true },
	{ id = "cielo_amanecer", tipo = "cielo", nombre = "Amanecer", sky = "amanecer", cuando = { completa = "concertino_alba" }, dura = true },
	{ id = "cielo_dia", tipo = "cielo", nombre = "Día soleado", sky = "dia", cuando = { completa = "concertino_mediodia" }, dura = true },
	{ id = "cielo_atardecer", tipo = "cielo", nombre = "Atardecer", sky = "atardecer", cuando = { completa = "concertino_atardecer" }, dura = true },
	{ id = "cielo_noche", tipo = "cielo", nombre = "Noche estrellada", sky = "noche", cuando = { completa = "concertino_atardecer" }, dura = true },
	{ id = "cielo_tormenta", tipo = "cielo", nombre = "Tormenta", sky = "tormenta", cuando = { completa = "nubes_de_tormenta" }, dura = true },
	{ id = "cielo_aurora", tipo = "cielo", nombre = "Aurora boreal", sky = "aurora", cuando = { completa = "aurora_boreal" }, dura = true },
	{ id = "cielo_cosmos", tipo = "cielo", nombre = "Cosmos musical", sky = "cosmos", cuando = { completa = "la_ultima_nota" }, dura = true },
	{ id = "modo_espejo", tipo = "modo", nombre = "Espejo (la partitura al revés)", cuando = { completa = "concertino_alba" }, dura = false }, -- [CONFIRMAR CON CLAUDE]
	{ id = "modo_duo", tipo = "modo", nombre = "Dúo de pareja", cuando = { completa = "petalos_en_el_aire" }, dura = false }, -- [CONFIRMAR CON CLAUDE]
	{ id = "modo_descanso", tipo = "modo", nombre = "Descanso", cuando = { final_b = true }, dura = true },
}

StoryData.PAGINAS = {
	{ n = 1, id = "cartel", via = "Torre del Ritmo", cond = "Subir la Torre por primera vez después del Concertino del Alba", quien = "Cartel pegado en lo alto", texto = "«Gran Función de Despedida. Mañana, última nota. Entrada libre.»" },
	{ n = 2, id = "bota", via = "Pesca", cond = "Pescar la «Una bota vieja» (ya existe en la pesca)", quien = "Doña Concha", texto = "Dentro de la bota: «Sor, no te quedes tras el telón. Ven a ver la función. — C.»" },
	{ n = 3, id = "partida", via = "Club de mesa", cond = "Ganarle una partida a Tictac (el autómata)", quien = "Tictac", texto = "«Perder también es terminar. Tictac lo sabe y sigue jugando.»" },
	{ n = 4, id = "plano", via = "Galería del Foso (zona subterránea)", cond = "Encender los 15 faroles (ganar cada uno de los 15 juegos una vez)", quien = "Maruja Cantera", texto = "Plano del Foso: «Para guardar el telón. Pedido de Sor. No pregunté para qué.» Abre la Cámara del Eco." },
	{ n = 5, id = "pendulo", via = "Tambor del Compás", cond = "Terminar una pieza con 90 % o más (Perfecto/Bien)", quien = "Maese Péndulo", texto = "«Sor nunca perdió el compás. Por eso me dolió que lo detuviera.»" },
	{ n = 6, id = "badajo", via = "La Comba de los Golems", cond = "Aguantar 40 saltos seguidos", quien = "Doña Badajo", texto = "«Esa noche las campanas sonaron una sola vez. Y se quedó el eco.»" },
	{ n = 7, id = "agujas", via = "Duelo de Líneas", cond = "Ganar 3 rondas en una sesión", quien = "Don Agujas", texto = "«Nunca descarrilé un tren. Menos el de esa noche: se quedó parado en la vía.»" },
	{ n = 8, id = "fuelle", via = "La Orquesta del Granero", cond = "Sacar «Bravo» en las 3 piezas", quien = "Maese Fuelle", texto = "«El último acorde era hermoso. Ese era el problema: nadie quería que acabara.»" },
	{ n = 9, id = "crisol", via = "La Campanería", cond = "Tocar la melodía completa sin fallar una campana", quien = "Tío Crisol", texto = "«Fundí la campana grande del Calderón sin saber para qué. Ella tampoco.»" },
	{ n = 10, id = "animales", via = "Eventos de animales", cond = "Logro «Guardabosques»: los 9 eventos de animales", quien = "Los animales", texto = "«Los animales no dejaron de cantar. Solo bajaron la voz para no molestar.»" },
}
StoryData.PAGINA_FINAL = "Al juntar las 10, Doña Concha cose el compás que faltaba: una línea de la Directora, «Si lees esto: termina bien, con cariño. — B.». Habilita el Final B (El Bis completo)."

-- Escenas: ver la biblia, sección 8. `dur` en segundos. `flag` se anota al verlas.
StoryData.ESCENAS = {
	{ id = "C00", clave = "apertura_la_nota_ultima", titulo = "Apertura (sin palabras)", cuando = { inicio = true }, dur = 30, resumen = "Teatro lleno, la Directora dirige, el último acorde suena; baja el Calderón; los golems se vuelven piedra; un hilo de luz huye." },
	{ id = "C01", clave = "prologo_plaza_gris", titulo = "La plaza gris", cuando = { escena = "C00" }, dur = 25, resumen = "Lucero y Pinta encuentran el hilo. «Mira. Las mariquitas se mueven.» Comienza el Tutorial." },
	{ id = "C02", clave = "concha_emerge", titulo = "«Chisss.»", cuando = { completa = "prologo_tutorial" }, dur = 20, resumen = "Doña Concha asoma de su concha polvorienta: «Chisss. Que hay función.» Entrega la primera hoja del libreto." },
	{ id = "C03", clave = "despertar_compas", titulo = "Primera tecla", cuando = { completa = "teclas_de_marfil" }, dur = 25, resumen = "El Compás despierta; la primera tecla del Gran Teclado se ilumina en la plaza; suena el Do. La plaza gana su primer color." },
	{ id = "C04", clave = "despertar_golem", titulo = "Despertar de golem (plantilla)", cuando = { despertar = true }, dur = 10, resumen = "Plantilla de cámara con el clip propio del golem, su babble y su nota en el Gran Teclado. 25 variantes por datos." },
	{ id = "C05", clave = "primer_duo", titulo = "El primer Dúo", cuando = { completa = "petalos_en_el_aire" }, dur = 25, resumen = "Lucero toma la «mano» de la línea; los pétalos caen en espiral; en el cielo el Calderón se agrieta un instante. Se activa el Dúo." },
	{ id = "C06", clave = "primer_pulso", titulo = "Primer Pulso", cuando = { evento = "torre_subida", tras = "concertino_alba" }, dur = 30, resumen = "Desde la cima se ve el Calderón: un arco gris sobre el teatro. Lucero y la línea lanzan un pulso de luz que cruza el mundo." },
	{ id = "C07", clave = "sordina_de_lejos", titulo = "Una silueta", cuando = { completa = "concertino_alba" }, dur = 15, resumen = "Entre la niebla, un cono torcido y una capa de telón. Se apaga una luz. Pinta se esconde en el afro." },
	{ id = "C08", clave = "tarabita_se_presenta", titulo = "La cabina", cuando = { escena = "C07" }, dur = 20, resumen = "Doña Tarabita gira su manivela y la cabina llega vacía. «¡Móntate, mija, que el cable aguanta!»" },
	{ id = "C09", clave = "cruce_de_los_golems", titulo = "Cabina llena", cuando = { completa = "concertino_mediodia" }, dur = 25, resumen = "La cabina de Tarabita cruza el cielo cargada de golems hacia la plaza; el Compás les da la bienvenida." },
	{ id = "C10", clave = "la_corchea_zarpa", titulo = "La Corchea", cuando = { escena = "C09" }, dur = 20, resumen = "La Capitana Diapasón golpea el diapasón; el mar se afina. «¡La mar también tiene su La!»" },
	{ id = "C11", clave = "lo_que_vio_el_arrecife", titulo = "El recuerdo del arrecife", cuando = { completa = "arrecife_de_campanillas" }, dur = 30, resumen = "El cangrejo abre un nicho: la imagen de Sordina bajando el telón esa noche, lentamente, con las manos temblando." },
	{ id = "C12", clave = "era_un_buen_hombre", titulo = "«Era un buen hombre»", cuando = { completa = "manglar_de_zancos" }, dur = 25, resumen = "La Capitana, de espaldas al mar: «Era un buen hombre. Solo tenía miedo.» Lucero mira el suelo." },
	{ id = "C13", clave = "el_dedo_de_fieltro", titulo = "Un dedo de fieltro", cuando = { completa = "concertino_atardecer" }, dur = 40, resumen = "Sordina aparece, se desliza sin tocar el suelo, mira a Lucero, pone un dedo en sus labios. «Shhh.» Las mariquitas se apagan. La música se corta." },
	{ id = "C14", clave = "descenso_al_foso", titulo = "El Foso", cuando = { escena = "C13" }, dur = 30, resumen = "Maruja Cantera golpea la trampilla bajo el Escenario: tac, tac-tac. Baja una escalera de piedra. Tictac, el autómata, abre un ojo de latón." },
	{ id = "C15", clave = "murales_de_las_ruinas", titulo = "Seis piedras", cuando = { completa = "ruinas_del_gran_teatro" }, dur = 50, resumen = "El Golem de las Ruinas levanta seis piedras: seis murales que cuentan, sin una palabra, lo que pasó (Directora, telonero, despedida, Calderón, golems en piedra, el hilo que huye)." },
	{ id = "C16", clave = "la_voz_de_lucero", titulo = "«Sigue.»", cuando = { completa = "concertino_foso" }, dur = 35, resumen = "Lucero abre la boca y no sale nada… luego un zumbido de Pinta… luego su voz. «Sigue.» El fieltro del techo se derrite." },
	{ id = "C17", clave = "los_veinticinco", titulo = "Los veinticinco", cuando = { completa = "gran_concertino" }, dur = 40, resumen = "Los 25 golems y los 6 artesanos se alinean frente al Gran Teclado. Cada uno toca su nota; suena la escala de dos octavas completa." },
	{ id = "C18", clave = "el_calderon", titulo = "El Calderón", cuando = { inicia = "la_ultima_nota" }, dur = 45, resumen = "Sordina frente al telón gris: «Quédate.» Lucero: «No.» La línea avanza. Sordina baja el apagavelas sobre una luz… y no la apaga." },
	{ id = "C19", clave = "la_ultima_nota", titulo = "La última nota", cuando = { completa = "la_ultima_nota" }, dur = 60, resumen = "La nota suena y se acaba. Silencio de verdad (4 s). Madama Batuta despierta. Sordina escucha: «…Qué hermoso. Se acabó. Y no duele.» Se sienta en la primera butaca." },
	{ id = "C20", clave = "epilogo_bis", titulo = "Bis", cuando = { completa = "bis" }, dur = 60, resumen = "La plaza al amanecer. Doña Concha sale de la concha por primera vez y se sienta al frente. Madama Batuta entrega la Batuta en blanco. Créditos con mariquitas." },
	{ id = "FB", clave = "un_compas_de_silencio", titulo = "Un compás de silencio (Final B)", cuando = { final_b = true }, dur = 40, resumen = "Batuta le da la batuta a Sordina: dirige un compás de silencio." },
}

-- Cámara-plantilla del despertar de golem (C04): ver la biblia, 12.4. Se rellena por capítulo con `clip`, `babble` y `nota`.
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

StoryData.CALDERON_ESCALA = { [0] = 1.0, [1] = 0.8, [2] = 0.6, [3] = 0.4, [4] = 0.25, [5] = 0 } -- tamaño del arco gris en el cielo según los actos completos
StoryData.ESCENARIO_ESTADO = { [0] = 0, [1] = 1, [2] = 2, [3] = 3, [4] = 4, [5] = 5 } -- estado del Escenario (0 gris … 5 completo)

-- Mismo formato que Achievements.LIST ({ id, name, desc, stat, goal, reward }); las stats las calcula StoryData.stats
StoryData.LOGROS = {
	{ id = "primera-tecla", name = "Primera tecla", desc = "Despierta al primer golem", stat = "storyKeys", goal = 1, reward = 50 },
	{ id = "una-octava", name = "Una octava", desc = "Enciende 13 teclas", stat = "storyKeys", goal = 13, reward = 150 },
	{ id = "dos-octavas", name = "Dos octavas", desc = "Enciende las 25 teclas", stat = "storyKeys", goal = 25, reward = 300 },
	{ id = "concertinos", name = "Directora de orquesta", desc = "Completa los 5 Concertinos", stat = "storyConcertinos", goal = 5, reward = 300 },
	{ id = "duo-nace", name = "Dúo", desc = "Completa un nivel en Dúo", stat = "storyDuo", goal = 1, reward = 100 },
	{ id = "espejo-mirado", name = "Al revés", desc = "Completa un nivel en Espejo", stat = "storyMirror", goal = 1, reward = 100 },
	{ id = "paginas-5", name = "Lectora del libreto", desc = "Encuentra 5 Páginas", stat = "storyPages", goal = 5, reward = 150 },
	{ id = "paginas-10", name = "La partitura entera", desc = "Encuentra las 10 Páginas", stat = "storyPages", goal = 10, reward = 300, secret = true },
	{ id = "terminar-bien", name = "Terminar bien", desc = "Completa La Última Nota", stat = "storyFinal", goal = 1, reward = 500 },
	{ id = "teclado-dorado", name = "Teclado dorado", desc = "25 teclas con sello dorado", stat = "storyGold", goal = 25, reward = 500 },
}

StoryData.TITULOS = { "Afinador del Alba", "Viajero del Mediodía", "Despedidor del Atardecer", "Oyente de la Noche", "Voz de la Cima", "Última Nota", "Guardián del Silencio", "Teclado Completo" }

StoryData.FLAGS = {
	"apertura_vista", "prologo_visto", "concha_conocida", "duo_presentado", "primer_pulso", "sordina_visto",
	"lucero_muda", "lucero_voz", "murales_vistos", "final_a", "final_b", "final_bis",
}

----------------------------------------------------------------------
-- Cuentas de progreso (puras)
----------------------------------------------------------------------

local function rec(progreso, id)
	local r = progreso and progreso[id]
	if type(r) == "table" then
		return r
	end
	return nil
end

function StoryData.completado(progreso, id)
	local r = rec(progreso, id)
	return r ~= nil and r.done == true
end

local function cumple(req, progreso)
	if req.completa then
		for _, id in ipairs(req.completa) do
			if not StoryData.completado(progreso, id) then
				return false
			end
		end
	end
	if req.algunos then
		local n = 0
		for _, id in ipairs(req.algunos.de) do
			if StoryData.completado(progreso, id) then
				n += 1
			end
		end
		if n < req.algunos.n then
			return false
		end
	end
	return true
end

-- ¿Se puede jugar este nivel de la historia?
function StoryData.abierto(id, progreso)
	local nivel = StoryData.NIVELES[id]
	return nivel ~= nil and cumple(nivel.requiere, progreso)
end

-- bloqueado | abierto | completado | afinado | coronado | maestro
function StoryData.estado(id, progreso)
	if not StoryData.abierto(id, progreso) then
		return "bloqueado"
	end
	local r = rec(progreso, id)
	if not (r and r.done == true) then
		return "abierto"
	end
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

-- Teclas encendidas del Gran Teclado = capítulos (golems) completados (0..25).
function StoryData.teclas(progreso)
	local n = 0
	for _, id in ipairs(StoryData.ORDEN) do
		local nivel = StoryData.NIVELES[id]
		if nivel.tipo == "capitulo" and StoryData.completado(progreso, id) then
			n += 1
		end
	end
	return n
end

-- Cuántos actos están completos (su Concertino hecho, en orden). 0..5
function StoryData.actosCompletos(progreso)
	local n = 0
	for a = 1, 5 do
		if StoryData.completado(progreso, StoryData.ACTOS[a].concertino) then
			n = a
		else
			break
		end
	end
	return n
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
	seen = seen or {}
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
			end
		end
	end
	return out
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
		if nivel.tipo == "capitulo" and StoryData.estado(id, progreso) == "maestro" then
			st.storyGold += 1
		end
	end
	if StoryData.completado(progreso, "la_ultima_nota") then
		st.storyFinal = 1
	end
	local c = progreso and progreso._story and progreso._story.counters
	if type(c) == "table" then
		st.storyDuo = c.duo or 0
		st.storyMirror = c.mirror or 0
	end
	return st
end

-- Revisa que los datos se refieran a cosas que existen. Devuelve una lista de errores (vacía = bien).
function StoryData.validar()
	local errs = {}
	local function must(id, ctx)
		if not StoryData.NIVELES[id] then
			table.insert(errs, ctx .. ": no existe el nivel " .. tostring(id))
		end
	end
	for _, id in ipairs(StoryData.ORDEN) do
		local nivel = StoryData.NIVELES[id]
		if not nivel then
			table.insert(errs, "ORDEN: falta " .. id)
		else
			for _, r in ipairs(nivel.requiere.completa or {}) do
				must(r, id)
			end
			if nivel.requiere.algunos then
				for _, r in ipairs(nivel.requiere.algunos.de) do
					must(r, id)
				end
			end
			for _, m in ipairs(nivel.mezcla or {}) do
				must(m, id .. ".mezcla")
			end
		end
	end
	for _, d in ipairs(StoryData.DESBLOQUEOS) do
		local c = d.cuando
		if c.completa then
			must(c.completa, d.id)
		end
		if c.abierto then
			must(c.abierto, d.id)
		end
	end
	return errs
end

return StoryData
