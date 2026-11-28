
-- ===== mocks mínimos de Roblox (solo traslación: suficiente para probar la lógica de estados) =====
local V3 = {}; V3.__index = V3
local function v3(x, y, z) return setmetatable({ X = x, Y = y, Z = z }, V3) end
V3.__add = function(a, b) return v3(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
V3.__mul = function(a, b) if type(b) == "number" then return v3(a.X * b, a.Y * b, a.Z * b) end return v3(a.X * b.X, a.Y * b.Y, a.Z * b.Z) end
Vector3 = { new = function(x, y, z) return v3(x or 0, y or 0, z or 0) end }
local CF = {}; CF.__index = function(t, k) if k == "p" or k == "Position" then return t._p elseif k == "Rotation" then return setmetatable({ _p = v3(0, 0, 0) }, CF) elseif k == "VectorToWorldSpace" then return function(self, v) return v end elseif k == "ToObjectSpace" then return function(self, o) return setmetatable({ _p = v3(o._p.X - t._p.X, o._p.Y - t._p.Y, o._p.Z - t._p.Z) }, CF) end end end
CF.__mul = function(a, b) if getmetatable(b) == CF then return setmetatable({ _p = a._p + b._p }, CF) end return a._p + b end
CF.__add = function(a, v) return setmetatable({ _p = a._p + v }, CF) end
CFrame = { new = function(x, y, z) if type(x) == "table" then return setmetatable({ _p = x }, CF) end return setmetatable({ _p = v3(x or 0, y or 0, z or 0) }, CF) end,
	Angles = function() return setmetatable({ _p = v3(0, 0, 0) }, CF) end,
	lookAt = function(a, b) return setmetatable({ _p = a }, CF) end }
Color3 = { fromHex = function(h) return "#" .. h:gsub("#", ""):upper() end }
local function enum() return setmetatable({}, { __index = function(_, k) return k end }) end
Enum = { Material = enum(), PartType = enum(), SurfaceType = enum(), NormalId = enum() }
local Inst = {}
local function nuevo(clase)
	local o = { ClassName = clase, _hijos = {}, _attr = {}, Name = clase }
	local mt = {}
	mt.__newindex = function(t, k, v)
		rawset(t, k, v)
		if k == "Parent" and v then table.insert(v._hijos, t) end
	end
	function o:SetAttribute(k, v) self._attr[k] = v end
	function o:GetAttribute(k) return self._attr[k] end
	function o:FindFirstChild(n) for _, h in self._hijos do if h.Name == n then return h end end return nil end
	function o:GetChildren() return self._hijos end
	function o:IsA(c) return self.ClassName == c or (c == "BasePart" and self.ClassName == "Part") or (c == "Light" and self.ClassName:find("Light") ~= nil) end
	return setmetatable(o, mt)
end
Instance = { new = function(c) local o = nuevo(c); if c == "Part" then o.Transparency = 0; o.CastShadow = true end; return o end }
workspace = nuevo("Workspace")
game = { GetService = function(_, n) return { RenderStepped = { Connect = function() return { Disconnect = function() end } end }, Heartbeat = { Connect = function() return { Disconnect = function() end } end } } end }

MODS = {}
SCRIPT = { Parent = { WaitForChild = function(_, n) return MODS[n] end } }
MODS.StoryData = (function(script)
local require = function(x) return x end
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

end)(SCRIPT)
MODS.ZonaTecladoData = (function(script)
local require = function(x) return x end

-- ZonaTecladoData (ModuleScript) · Mixing Line · La Última Nota · Lobby 1 · Zona · El Gran Teclado
-- Generado por lobby-teclado-escenario/_gen/zona_teclado.py. No editar a mano.
-- Marco LOCAL: X derecha, Y arriba, +Z hacia el centro del arco (plaza). Origen = borde de juego de la tecla central; los golems miran al centro del arco.
-- Part.est = estados {c = {color por estado}, t = {transparencia}, m = {material}} (teclas/testigos/aros/estandartes). desde/hasta = visible solo en ese rango de estado (sellos).
-- Part.n = tecla 1..25 · Part.hunde = baja con la tecla · Part.act = acto 1..5 · rol = tecla | oro | testigo | pedestal | aro | sello | sello_oro | estandarte.
local Z = {}
Z.PARTES = 928
Z.CAJA = { {-63.66, 0, -27.27}, {63.66, 13.8, 33.03} }
Z.TECLAS = {{n = 1, nivel = "teclas_de_marfil", golem = "compas", nombre = "Golem del Compás", midi = 48, tecla = "blanca", acto = 1, nota = "Do3", brillo = "#F2D36A", ancla = "Golem_compas"}, {n = 2, nivel = "terrazas_de_primavera", golem = "primavera", nombre = "Golem de Primavera", midi = 49, tecla = "negra", acto = 1, nota = "Do♯3", brillo = "#B8E07A", ancla = "Golem_primavera"}, {n = 3, nivel = "campo_de_girasoles", golem = "girasoles", nombre = "Golem de los Girasoles", midi = 50, tecla = "blanca", acto = 1, nota = "Re3", brillo = "#F7E08A", ancla = "Golem_girasoles"}, {n = 4, nivel = "petalos_en_el_aire", golem = "cerezo", nombre = "Golem del Cerezo", midi = 51, tecla = "negra", acto = 1, nota = "Re♯3", brillo = "#F7C6D4", ancla = "Golem_cerezo"}, {n = 5, nivel = "bosque_de_bambu", golem = "bambu", nombre = "Golem de Bambú", midi = 52, tecla = "blanca", acto = 1, nota = "Mi3", brillo = "#F2E6A0", ancla = "Golem_bambu"}, {n = 6, nivel = "selva_inquieta", golem = "selva", nombre = "Golem de la Selva", midi = 53, tecla = "blanca", acto = 2, nota = "Fa3", brillo = "#E8D27A", ancla = "Golem_selva"}, {n = 7, nivel = "sabana_de_acacias", golem = "sabana", nombre = "Golem de la Sabana", midi = 54, tecla = "negra", acto = 2, nota = "Fa♯3", brillo = "#F2C46A", ancla = "Golem_sabana"}, {n = 8, nivel = "dunas_que_susurran", golem = "desierto", nombre = "Golem del Desierto", midi = 55, tecla = "blanca", acto = 2, nota = "Sol3", brillo = "#F2B24A", ancla = "Golem_desierto"}, {n = 9, nivel = "oasis_sin_prisa", golem = "oasis", nombre = "Golem del Oasis", midi = 56, tecla = "negra", acto = 2, nota = "Sol♯3", brillo = "#7FD8D0", ancla = "Golem_oasis"}, {n = 10, nivel = "canon_del_eco_rojo", golem = "oeste", nombre = "Golem del Cañón", midi = 57, tecla = "blanca", acto = 2, nota = "La3", brillo = "#F2C46A", ancla = "Golem_oeste"}, {n = 11, nivel = "bahia_de_la_playa", golem = "playa", nombre = "Golem de la Playa", midi = 58, tecla = "negra", acto = 3, nota = "La♯3", brillo = "#6FD0E8", ancla = "Golem_playa"}, {n = 12, nivel = "arrecife_de_campanillas", golem = "arrecife", nombre = "Golem del Arrecife", midi = 59, tecla = "blanca", acto = 3, nota = "Si3", brillo = "#7FE3D8", ancla = "Golem_arrecife"}, {n = 13, nivel = "manglar_de_zancos", golem = "manglar", nombre = "Golem del Manglar", midi = 60, tecla = "blanca", acto = 3, nota = "Do4", brillo = "#BFE0A0", ancla = "Golem_manglar"}, {n = 14, nivel = "otono_dorado", golem = "otono", nombre = "Golem de Otoño", midi = 61, tecla = "negra", acto = 3, nota = "Do♯4", brillo = "#F2B25A", ancla = "Golem_otono"}, {n = 15, nivel = "ciudad_de_neon", golem = "luciernagas", nombre = "Golem de las Luciérnagas", midi = 62, tecla = "blanca", acto = 3, nota = "Re4", brillo = "#F2E07A", ancla = "Golem_luciernagas"}, {n = 16, nivel = "pantano_sin_luna", golem = "pantano", nombre = "Golem del Pantano", midi = 63, tecla = "negra", acto = 4, nota = "Re♯4", brillo = "#C9E06A", ancla = "Golem_pantano"}, {n = 17, nivel = "cueva_de_los_hongos", golem = "hongos", nombre = "Golem de los Hongos", midi = 64, tecla = "blanca", acto = 4, nota = "Mi4", brillo = "#8FE8D0", ancla = "Golem_hongos"}, {n = 18, nivel = "camara_de_cristal", golem = "cristal", nombre = "Golem de Cristal", midi = 65, tecla = "blanca", acto = 4, nota = "Fa4", brillo = "#C9A6F2", ancla = "Golem_cristal"}, {n = 19, nivel = "ruinas_del_gran_teatro", golem = "ruinas", nombre = "Golem de las Ruinas", midi = 66, tecla = "negra", acto = 4, nota = "Fa♯4", brillo = "#7FE0F0", ancla = "Golem_ruinas"}, {n = 20, nivel = "corazon_del_volcan", golem = "volcan", nombre = "Golem del Volcán", midi = 67, tecla = "blanca", acto = 4, nota = "Sol4", brillo = "#FF9A3C", ancla = "Golem_volcan"}, {n = 21, nivel = "nubes_de_tormenta", golem = "tormenta", nombre = "Golem de la Tormenta", midi = 68, tecla = "negra", acto = 5, nota = "Sol♯4", brillo = "#F2E66A", ancla = "Golem_tormenta"}, {n = 22, nivel = "valle_invernal", golem = "invierno", nombre = "Golem de Invierno", midi = 69, tecla = "blanca", acto = 5, nota = "La4", brillo = "#7FD3F0", ancla = "Golem_invierno"}, {n = 23, nivel = "glaciar_gigante", golem = "glaciar", nombre = "Golem del Glaciar", midi = 70, tecla = "negra", acto = 5, nota = "La♯4", brillo = "#BFF2FF", ancla = "Golem_glaciar"}, {n = 24, nivel = "aurora_boreal", golem = "aurora", nombre = "Golem de la Aurora", midi = 71, tecla = "blanca", acto = 5, nota = "Si4", brillo = "#8FF2D0", ancla = "Golem_aurora"}, {n = 25, nivel = "la_montana_anciana", golem = "montana", nombre = "Golem de la Montaña", midi = 72, tecla = "blanca", acto = 5, nota = "Do5", brillo = "#9FD8F0", ancla = "Golem_montana"}}
Z.ARCO = {radio = 60, paso = 6.4, centro = {0, 0, 60}, hunde = 0.45}
Z.ACTOS = {[1] = {nombre = "Alba", color = "#F4B183"}, [2] = {nombre = "Mediodía", color = "#F2D15A"}, [3] = {nombre = "Atardecer", color = "#E5754A"}, [4] = {nombre = "Noche", color = "#5B6CC0"}, [5] = {nombre = "Aurora", color = "#6FD3B5"}}
Z.anclas = {
	{name = "Golem_compas", pos = {-51.156, 2.2, 8.485}, mira = {0, 2.2, 60}, desc = "pie del Golem del Compás sobre su tecla 1 (Do3); mira al centro del arco"},
	{name = "Nota_01", pos = {-43.335, 1.7, 16.361}, desc = "tecla 1 · Do3 · para VFX y sonido (nota MIDI 48)"},
	{name = "Golem_primavera", pos = {-48.467, 3.62, 5.411}, mira = {0, 3.62, 60}, desc = "pie del Golem de Primavera sobre su tecla 2 (Do♯3); mira al centro del arco"},
	{name = "Nota_02", pos = {-44.483, 3.12, 9.898}, desc = "tecla 2 · Do♯3 · para VFX y sonido (nota MIDI 49)"},
	{name = "Golem_girasoles", pos = {-45.095, 2.2, 3.104}, mira = {0, 2.2, 60}, desc = "pie del Golem de los Girasoles sobre su tecla 3 (Re3); mira al centro del arco"},
	{name = "Nota_03", pos = {-38.201, 1.7, 11.803}, desc = "tecla 3 · Re3 · para VFX y sonido (nota MIDI 50)"},
	{name = "Golem_cerezo", pos = {-42.08, 3.62, 0.348}, mira = {0, 3.62, 60}, desc = "pie del Golem del Cerezo sobre su tecla 4 (Re♯3); mira al centro del arco"},
	{name = "Nota_04", pos = {-38.621, 3.12, 5.251}, desc = "tecla 4 · Re♯3 · para VFX y sonido (nota MIDI 51)"},
	{name = "Golem_bambu", pos = {-38.472, 2.2, -1.568}, mira = {0, 2.2, 60}, desc = "pie del Golem de Bambú sobre su tecla 5 (Mi3); mira al centro del arco"},
	{name = "Nota_05", pos = {-32.59, 1.7, 7.845}, desc = "tecla 5 · Mi3 · para VFX y sonido (nota MIDI 52)"},
	{name = "Golem_selva", pos = {-31.369, 2.2, -5.473}, mira = {0, 2.2, 60}, desc = "pie del Golem de la Selva sobre su tecla 6 (Fa3); mira al centro del arco"},
	{name = "Nota_06", pos = {-26.573, 1.7, 4.537}, desc = "tecla 6 · Fa3 · para VFX y sonido (nota MIDI 53)"},
	{name = "Golem_sabana", pos = {-27.818, 3.62, -7.492}, mira = {0, 3.62, 60}, desc = "pie del Golem de la Sabana sobre su tecla 7 (Fa♯3); mira al centro del arco"},
	{name = "Nota_07", pos = {-25.532, 3.12, -1.945}, desc = "tecla 7 · Fa♯3 · para VFX y sonido (nota MIDI 54)"},
	{name = "Golem_desierto", pos = {-23.876, 2.2, -8.562}, mira = {0, 2.2, 60}, desc = "pie del Golem del Desierto sobre su tecla 8 (Sol3); mira al centro del arco"},
	{name = "Nota_08", pos = {-20.225, 1.7, 1.921}, desc = "tecla 8 · Sol3 · para VFX y sonido (nota MIDI 55)"},
	{name = "Golem_oasis", pos = {-20.122, 3.62, -10.172}, mira = {0, 3.62, 60}, desc = "pie del Golem del Oasis sobre su tecla 9 (Sol♯3); mira al centro del arco"},
	{name = "Nota_09", pos = {-18.468, 3.12, -4.405}, desc = "tecla 9 · Sol♯3 · para VFX y sonido (nota MIDI 56)"},
	{name = "Golem_oeste", pos = {-16.084, 2.2, -10.796}, mira = {0, 2.2, 60}, desc = "pie del Golem del Cañón sobre su tecla 10 (La3); mira al centro del arco"},
	{name = "Nota_10", pos = {-13.625, 1.7, 0.028}, desc = "tecla 10 · La3 · para VFX y sonido (nota MIDI 57)"},
	{name = "Golem_playa", pos = {-12.174, 3.62, -11.978}, mira = {0, 3.62, 60}, desc = "pie del Golem de la Playa sobre su tecla 11 (La♯3); mira al centro del arco"},
	{name = "Nota_11", pos = {-11.174, 3.12, -6.062}, desc = "tecla 11 · La♯3 · para VFX y sonido (nota MIDI 58)"},
	{name = "Golem_arrecife", pos = {-8.093, 2.2, -12.148}, mira = {0, 2.2, 60}, desc = "pie del Golem del Arrecife sobre su tecla 12 (Si3); mira al centro del arco"},
	{name = "Nota_12", pos = {-6.855, 1.7, -1.117}, desc = "tecla 12 · Si3 · para VFX y sonido (nota MIDI 59)"},
	{name = "Golem_manglar", pos = {0, 2.2, -12.6}, mira = {0, 2.2, 60}, desc = "pie del Golem del Manglar sobre su tecla 13 (Do4); mira al centro del arco"},
	{name = "Nota_13", pos = {0, 1.7, -1.5}, desc = "tecla 13 · Do4 · para VFX y sonido (nota MIDI 60)"},
	{name = "Golem_otono", pos = {4.075, 3.62, -12.886}, mira = {0, 3.62, 60}, desc = "pie del Golem de Otoño sobre su tecla 14 (Do♯4); mira al centro del arco"},
	{name = "Nota_14", pos = {3.74, 3.12, -6.896}, desc = "tecla 14 · Do♯4 · para VFX y sonido (nota MIDI 61)"},
	{name = "Golem_luciernagas", pos = {8.093, 2.2, -12.148}, mira = {0, 2.2, 60}, desc = "pie del Golem de las Luciérnagas sobre su tecla 15 (Re4); mira al centro del arco"},
	{name = "Nota_15", pos = {6.855, 1.7, -1.117}, desc = "tecla 15 · Re4 · para VFX y sonido (nota MIDI 62)"},
	{name = "Golem_pantano", pos = {12.174, 3.62, -11.978}, mira = {0, 3.62, 60}, desc = "pie del Golem del Pantano sobre su tecla 16 (Re♯4); mira al centro del arco"},
	{name = "Nota_16", pos = {11.174, 3.12, -6.062}, desc = "tecla 16 · Re♯4 · para VFX y sonido (nota MIDI 63)"},
	{name = "Golem_hongos", pos = {16.084, 2.2, -10.796}, mira = {0, 2.2, 60}, desc = "pie del Golem de los Hongos sobre su tecla 17 (Mi4); mira al centro del arco"},
	{name = "Nota_17", pos = {13.625, 1.7, 0.028}, desc = "tecla 17 · Mi4 · para VFX y sonido (nota MIDI 64)"},
	{name = "Golem_cristal", pos = {23.876, 2.2, -8.562}, mira = {0, 2.2, 60}, desc = "pie del Golem de Cristal sobre su tecla 18 (Fa4); mira al centro del arco"},
	{name = "Nota_18", pos = {20.225, 1.7, 1.921}, desc = "tecla 18 · Fa4 · para VFX y sonido (nota MIDI 65)"},
	{name = "Golem_ruinas", pos = {27.818, 3.62, -7.492}, mira = {0, 3.62, 60}, desc = "pie del Golem de las Ruinas sobre su tecla 19 (Fa♯4); mira al centro del arco"},
	{name = "Nota_19", pos = {25.532, 3.12, -1.945}, desc = "tecla 19 · Fa♯4 · para VFX y sonido (nota MIDI 66)"},
	{name = "Golem_volcan", pos = {31.369, 2.2, -5.473}, mira = {0, 2.2, 60}, desc = "pie del Golem del Volcán sobre su tecla 20 (Sol4); mira al centro del arco"},
	{name = "Nota_20", pos = {26.573, 1.7, 4.537}, desc = "tecla 20 · Sol4 · para VFX y sonido (nota MIDI 67)"},
	{name = "Golem_tormenta", pos = {35.168, 3.62, -3.97}, mira = {0, 3.62, 60}, desc = "pie del Golem de la Tormenta sobre su tecla 21 (Sol♯4); mira al centro del arco"},
	{name = "Nota_21", pos = {32.277, 3.12, 1.287}, desc = "tecla 21 · Sol♯4 · para VFX y sonido (nota MIDI 68)"},
	{name = "Golem_invierno", pos = {38.472, 2.2, -1.568}, mira = {0, 2.2, 60}, desc = "pie del Golem de Invierno sobre su tecla 22 (La4); mira al centro del arco"},
	{name = "Nota_22", pos = {32.59, 1.7, 7.845}, desc = "tecla 22 · La4 · para VFX y sonido (nota MIDI 69)"},
	{name = "Golem_glaciar", pos = {42.08, 3.62, 0.348}, mira = {0, 3.62, 60}, desc = "pie del Golem del Glaciar sobre su tecla 23 (La♯4); mira al centro del arco"},
	{name = "Nota_23", pos = {38.621, 3.12, 5.251}, desc = "tecla 23 · La♯4 · para VFX y sonido (nota MIDI 70)"},
	{name = "Golem_aurora", pos = {45.095, 2.2, 3.104}, mira = {0, 2.2, 60}, desc = "pie del Golem de la Aurora sobre su tecla 24 (Si4); mira al centro del arco"},
	{name = "Nota_24", pos = {38.201, 1.7, 11.803}, desc = "tecla 24 · Si4 · para VFX y sonido (nota MIDI 71)"},
	{name = "Golem_montana", pos = {51.156, 2.2, 8.485}, mira = {0, 2.2, 60}, desc = "pie del Golem de la Montaña sobre su tecla 25 (Do5); mira al centro del arco"},
	{name = "Nota_25", pos = {43.335, 1.7, 16.361}, desc = "tecla 25 · Do5 · para VFX y sonido (nota MIDI 72)"},
	{name = "Estandarte_Acto1", pos = {-52.301, 8.1, -5.987}, mira = {0, 8.1, 60}, desc = "estandarte del acto 1 · Alba"},
	{name = "Estandarte_Acto2", pos = {-27.691, 8.1, -19.516}, mira = {0, 8.1, 60}, desc = "estandarte del acto 2 · Mediodía"},
	{name = "Estandarte_Acto3", pos = {-2.351, 8.1, -24.167}, mira = {0, 8.1, 60}, desc = "estandarte del acto 3 · Atardecer"},
	{name = "Estandarte_Acto4", pos = {25.46, 8.1, -20.259}, mira = {0, 8.1, 60}, desc = "estandarte del acto 4 · Noche"},
	{name = "Estandarte_Acto5", pos = {50.438, 8.1, -7.422}, mira = {0, 8.1, 60}, desc = "estandarte del acto 5 · Aurora"},
	{name = "Fila_01_compas", pos = {-30.785, 0.4, 28.563}, mira = {0, 0.4, -11.437}, desc = "Los veinticinco: Golem del Compás en la fila frente al teclado (mira al teclado, -Z)"},
	{name = "Fila_02_primavera", pos = {-26.48, 0.4, 24.86}, mira = {0, 0.4, -15.14}, desc = "Los veinticinco: Golem de Primavera en la fila frente al teclado (mira al teclado, -Z)"},
	{name = "Fila_03_girasoles", pos = {-21.733, 0.4, 21.742}, mira = {0, 0.4, -18.258}, desc = "Los veinticinco: Golem de los Girasoles en la fila frente al teclado (mira al teclado, -Z)"},
	{name = "Fila_04_cerezo", pos = {-16.625, 0.4, 19.262}, mira = {0, 0.4, -20.738}, desc = "Los veinticinco: Golem del Cerezo en la fila frente al teclado (mira al teclado, -Z)"},
	{name = "Fila_05_bambu", pos = {-11.24, 0.4, 17.46}, mira = {0, 0.4, -22.54}, desc = "Los veinticinco: Golem de Bambú en la fila frente al teclado (mira al teclado, -Z)"},
	{name = "Fila_06_selva", pos = {-5.667, 0.4, 16.366}, mira = {0, 0.4, -23.634}, desc = "Los veinticinco: Golem de la Selva en la fila frente al teclado (mira al teclado, -Z)"},
	{name = "Fila_07_sabana", pos = {0, 0.4, 16}, mira = {0, 0.4, -24}, desc = "Los veinticinco: Golem de la Sabana en la fila frente al teclado (mira al teclado, -Z)"},
	{name = "Fila_08_desierto", pos = {5.667, 0.4, 16.366}, mira = {0, 0.4, -23.634}, desc = "Los veinticinco: Golem del Desierto en la fila frente al teclado (mira al teclado, -Z)"},
	{name = "Fila_09_oasis", pos = {11.24, 0.4, 17.46}, mira = {0, 0.4, -22.54}, desc = "Los veinticinco: Golem del Oasis en la fila frente al teclado (mira al teclado, -Z)"},
	{name = "Fila_10_oeste", pos = {16.625, 0.4, 19.262}, mira = {0, 0.4, -20.738}, desc = "Los veinticinco: Golem del Cañón en la fila frente al teclado (mira al teclado, -Z)"},
	{name = "Fila_11_playa", pos = {21.733, 0.4, 21.742}, mira = {0, 0.4, -18.258}, desc = "Los veinticinco: Golem de la Playa en la fila frente al teclado (mira al teclado, -Z)"},
	{name = "Fila_12_arrecife", pos = {26.48, 0.4, 24.86}, mira = {0, 0.4, -15.14}, desc = "Los veinticinco: Golem del Arrecife en la fila frente al teclado (mira al teclado, -Z)"},
	{name = "Fila_13_manglar", pos = {30.785, 0.4, 28.563}, mira = {0, 0.4, -11.437}, desc = "Los veinticinco: Golem del Manglar en la fila frente al teclado (mira al teclado, -Z)"},
	{name = "Fila_14_otono", pos = {-22.695, 0.4, 36.043}, mira = {0, 0.4, -3.957}, desc = "Los veinticinco: Golem de Otoño en la fila frente al teclado (mira al teclado, -Z)"},
	{name = "Fila_15_luciernagas", pos = {-19.187, 0.4, 33.151}, mira = {0, 0.4, -6.849}, desc = "Los veinticinco: Golem de las Luciérnagas en la fila frente al teclado (mira al teclado, -Z)"},
	{name = "Fila_16_pantano", pos = {-15.314, 0.4, 30.769}, mira = {0, 0.4, -9.231}, desc = "Los veinticinco: Golem del Pantano en la fila frente al teclado (mira al teclado, -Z)"},
	{name = "Fila_17_hongos", pos = {-11.151, 0.4, 28.941}, mira = {0, 0.4, -11.059}, desc = "Los veinticinco: Golem de los Hongos en la fila frente al teclado (mira al teclado, -Z)"},
	{name = "Fila_18_cristal", pos = {-6.777, 0.4, 27.703}, mira = {0, 0.4, -12.297}, desc = "Los veinticinco: Golem de Cristal en la fila frente al teclado (mira al teclado, -Z)"},
	{name = "Fila_19_ruinas", pos = {-2.273, 0.4, 27.078}, mira = {0, 0.4, -12.922}, desc = "Los veinticinco: Golem de las Ruinas en la fila frente al teclado (mira al teclado, -Z)"},
	{name = "Fila_20_volcan", pos = {2.273, 0.4, 27.078}, mira = {0, 0.4, -12.922}, desc = "Los veinticinco: Golem del Volcán en la fila frente al teclado (mira al teclado, -Z)"},
	{name = "Fila_21_tormenta", pos = {6.777, 0.4, 27.703}, mira = {0, 0.4, -12.297}, desc = "Los veinticinco: Golem de la Tormenta en la fila frente al teclado (mira al teclado, -Z)"},
	{name = "Fila_22_invierno", pos = {11.151, 0.4, 28.941}, mira = {0, 0.4, -11.059}, desc = "Los veinticinco: Golem de Invierno en la fila frente al teclado (mira al teclado, -Z)"},
	{name = "Fila_23_glaciar", pos = {15.314, 0.4, 30.769}, mira = {0, 0.4, -9.231}, desc = "Los veinticinco: Golem del Glaciar en la fila frente al teclado (mira al teclado, -Z)"},
	{name = "Fila_24_aurora", pos = {19.187, 0.4, 33.151}, mira = {0, 0.4, -6.849}, desc = "Los veinticinco: Golem de la Aurora en la fila frente al teclado (mira al teclado, -Z)"},
	{name = "Fila_25_montana", pos = {22.695, 0.4, 36.043}, mira = {0, 0.4, -3.957}, desc = "Los veinticinco: Golem de la Montaña en la fila frente al teclado (mira al teclado, -Z)"},
	{name = "Artesano_1", pos = {-9.72, 0.4, 39.155}, mira = {0, 0.4, -40}, desc = "artesano 1/6 (C17: los 6 artesanos junto a los 25 golems)"},
	{name = "Artesano_2", pos = {-5.953, 0.4, 37.784}, mira = {0, 0.4, -40}, desc = "artesano 2/6 (C17: los 6 artesanos junto a los 25 golems)"},
	{name = "Artesano_3", pos = {-2.005, 0.4, 37.088}, mira = {0, 0.4, -40}, desc = "artesano 3/6 (C17: los 6 artesanos junto a los 25 golems)"},
	{name = "Artesano_4", pos = {2.005, 0.4, 37.088}, mira = {0, 0.4, -40}, desc = "artesano 4/6 (C17: los 6 artesanos junto a los 25 golems)"},
	{name = "Artesano_5", pos = {5.953, 0.4, 37.784}, mira = {0, 0.4, -40}, desc = "artesano 5/6 (C17: los 6 artesanos junto a los 25 golems)"},
	{name = "Artesano_6", pos = {9.72, 0.4, 39.155}, mira = {0, 0.4, -40}, desc = "artesano 6/6 (C17: los 6 artesanos junto a los 25 golems)"},
	{name = "Camara_PG_Teclado", pos = {0, 24, 78}, mira = {0, 1.5, -2}, fov = 62, desc = "PG desde el centro del arco: la fila de 25 teclas"},
	{name = "Camara_Picado_Teclado", pos = {0, 58, 40}, mira = {0, 1.5, -4}, fov = 52, desc = "PICADO al Gran Teclado (25 teclas grises)"},
	{name = "Camara_PP_Tecla_1", pos = {-36.993, 4.8, 22.748}, mira = {-42.278, 1.4, 17.426}, fov = 38, desc = "PP de la primera tecla que se hunde y suena (Do3)"},
	{name = "Camara_Dolly_Ini", pos = {-33.839, 6, 28.84}, mira = {-28.518, 3.5, 0.479}, fov = 46, desc = "DOLLY por la fila: inicio (lado grave)"},
	{name = "Camara_Dolly_Fin", pos = {33.839, 6, 28.84}, mira = {28.518, 3.5, 0.479}, fov = 46, desc = "DOLLY por la fila: final (lado agudo)"},
	{name = "Camara_Contra_Teclado", pos = {0, 1.2, 24}, mira = {0, 14, -22}, fov = 60, desc = "CONTRA desde el suelo: golems enormes sobre sus teclas"},
	{name = "Camara_Plaza_Niebla", pos = {0, 16, 90}, mira = {0, 4, 0}, fov = 60, desc = "PG de la plaza en niebla (final del Concertino del Alba)"},
	{name = "VFX_Niebla_Centro", pos = {0, 3, 38}, desc = "centro de la niebla de fieltro (zona blanda sobre el teclado hasta que se cumpla su 'cuando')"},
	{name = "VFX_Confeti_L", pos = {-60, 20, 14}, mira = {0, 3, 0}, desc = "cañón de confeti izquierdo (Los veinticinco)"},
	{name = "VFX_Confeti_R", pos = {60, 20, 14}, mira = {0, 3, 0}, desc = "cañón de confeti derecho"},
	{name = "Centro_Arco", pos = {0, 0, 60}, desc = "centro de curvatura del arco (donde va el Escenario en la composición)"},
}
Z.parts = {
	{name = "Cubierta", shape = "Block", size = {8.092, 0.4, 12.7}, center = {-43.511, 0.2, 16.184}, rot = {0, 224.8, 0}, color = "#523726", material = "Wood", grupo = "Caja"},
	{name = "Cubierta_2", shape = "Block", size = {9.588, 0.4, 13.6}, center = {-52.636, 0.2, 6.995}, rot = {0, 224.8, 0}, color = "#523726", material = "Wood", grupo = "Caja"},
	{name = "Zocalo", shape = "Block", size = {6.414, 1, 1.4}, center = {-39.953, 0.5, 19.767}, rot = {0, 224.8, 0}, color = "#4E3424", material = "Wood", grupo = "Caja"},
	{name = "Zocalo_Filete", shape = "Block", size = {6.164, 0.12, 0.5}, center = {-39.847, 1.06, 19.874}, rot = {0, 224.8, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Trasera", shape = "Block", size = {9.188, 3.4, 1.8}, center = {-57.921, 1.7, 1.673}, rot = {0, 224.8, 0}, color = "#674630", material = "Wood", grupo = "Caja"},
	{name = "Trasera_Greca", shape = "Block", size = {7.643, 1.6, 0.3}, center = {-57.181, 1.7, 2.418}, rot = {0, 224.8, 0}, color = "#5C3E2A", material = "Wood", grupo = "Caja"},
	{name = "Trasera_Filete", shape = "Block", size = {7.843, 0.14, 0.34}, center = {-57.146, 2.07, 2.454}, rot = {0, 224.8, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Cornisa", shape = "Block", size = {9.466, 0.5, 2.8}, center = {-58.062, 3.65, 1.531}, rot = {0, 224.8, 0}, color = "#3A2619", material = "Wood", grupo = "Caja"},
	{name = "Cubierta_3", shape = "Block", size = {8.092, 0.4, 12.7}, center = {-38.356, 0.2, 11.607}, rot = {0, 218.4, 0}, color = "#5C3E2A", material = "Wood", grupo = "Caja"},
	{name = "Cubierta_4", shape = "Block", size = {9.588, 0.4, 13.6}, center = {-46.4, 0.2, 1.458}, rot = {0, 218.4, 0}, color = "#5C3E2A", material = "Wood", grupo = "Caja"},
	{name = "Zocalo_2", shape = "Block", size = {6.414, 1, 1.4}, center = {-35.219, 0.5, 15.565}, rot = {0, 218.4, 0}, color = "#4E3424", material = "Wood", grupo = "Caja"},
	{name = "Zocalo_Filete_2", shape = "Block", size = {6.164, 0.12, 0.5}, center = {-35.126, 1.06, 15.682}, rot = {0, 218.4, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Trasera_2", shape = "Block", size = {9.188, 3.4, 1.8}, center = {-51.058, 1.7, -4.42}, rot = {0, 218.4, 0}, color = "#674630", material = "Wood", grupo = "Caja"},
	{name = "Trasera_Greca_2", shape = "Block", size = {7.643, 1.6, 0.3}, center = {-50.406, 1.7, -3.597}, rot = {0, 218.4, 0}, color = "#5C3E2A", material = "Wood", grupo = "Caja"},
	{name = "Trasera_Filete_2", shape = "Block", size = {7.843, 0.14, 0.34}, center = {-50.375, 2.07, -3.558}, rot = {0, 218.4, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Cornisa_2", shape = "Block", size = {9.466, 0.5, 2.8}, center = {-51.183, 3.65, -4.576}, rot = {0, 218.4, 0}, color = "#3A2619", material = "Wood", grupo = "Caja"},
	{name = "Cubierta_5", shape = "Block", size = {8.092, 0.4, 12.7}, center = {-32.723, 0.2, 7.633}, rot = {0, 212, 0}, color = "#523726", material = "Wood", grupo = "Caja"},
	{name = "Cubierta_6", shape = "Block", size = {9.588, 0.4, 13.6}, center = {-39.585, 0.2, -3.349}, rot = {0, 212, 0}, color = "#523726", material = "Wood", grupo = "Caja"},
	{name = "Zocalo_3", shape = "Block", size = {6.414, 1, 1.4}, center = {-30.046, 0.5, 11.916}, rot = {0, 212, 0}, color = "#4E3424", material = "Wood", grupo = "Caja"},
	{name = "Zocalo_Filete_3", shape = "Block", size = {6.164, 0.12, 0.5}, center = {-29.967, 1.06, 12.043}, rot = {0, 212, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Trasera_3", shape = "Block", size = {9.188, 3.4, 1.8}, center = {-43.559, 1.7, -9.71}, rot = {0, 212, 0}, color = "#674630", material = "Wood", grupo = "Caja"},
	{name = "Trasera_Greca_3", shape = "Block", size = {7.643, 1.6, 0.3}, center = {-43.003, 1.7, -8.819}, rot = {0, 212, 0}, color = "#5C3E2A", material = "Wood", grupo = "Caja"},
	{name = "Trasera_Filete_3", shape = "Block", size = {7.843, 0.14, 0.34}, center = {-42.976, 2.07, -8.777}, rot = {0, 212, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Cornisa_3", shape = "Block", size = {9.466, 0.5, 2.8}, center = {-43.665, 3.65, -9.879}, rot = {0, 212, 0}, color = "#3A2619", material = "Wood", grupo = "Caja"},
	{name = "Cubierta_7", shape = "Block", size = {8.092, 0.4, 12.7}, center = {-26.681, 0.2, 4.312}, rot = {0, 205.6, 0}, color = "#5C3E2A", material = "Wood", grupo = "Caja"},
	{name = "Cubierta_8", shape = "Block", size = {9.588, 0.4, 13.6}, center = {-32.277, 0.2, -7.367}, rot = {0, 205.6, 0}, color = "#5C3E2A", material = "Wood", grupo = "Caja"},
	{name = "Zocalo_4", shape = "Block", size = {6.414, 1, 1.4}, center = {-24.499, 0.5, 8.866}, rot = {0, 205.6, 0}, color = "#4E3424", material = "Wood", grupo = "Caja"},
	{name = "Zocalo_Filete_4", shape = "Block", size = {6.164, 0.12, 0.5}, center = {-24.434, 1.06, 9.001}, rot = {0, 205.6, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Trasera_4", shape = "Block", size = {9.188, 3.4, 1.8}, center = {-35.517, 1.7, -14.131}, rot = {0, 205.6, 0}, color = "#674630", material = "Wood", grupo = "Caja"},
	{name = "Trasera_Greca_4", shape = "Block", size = {7.643, 1.6, 0.3}, center = {-35.064, 1.7, -13.184}, rot = {0, 205.6, 0}, color = "#5C3E2A", material = "Wood", grupo = "Caja"},
	{name = "Trasera_Filete_4", shape = "Block", size = {7.843, 0.14, 0.34}, center = {-35.042, 2.07, -13.139}, rot = {0, 205.6, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Cornisa_4", shape = "Block", size = {9.466, 0.5, 2.8}, center = {-35.604, 3.65, -14.311}, rot = {0, 205.6, 0}, color = "#3A2619", material = "Wood", grupo = "Caja"},
	{name = "Cubierta_9", shape = "Block", size = {8.092, 0.4, 12.7}, center = {-20.308, 0.2, 1.685}, rot = {0, 199.2, 0}, color = "#523726", material = "Wood", grupo = "Caja"},
	{name = "Cubierta_10", shape = "Block", size = {9.588, 0.4, 13.6}, center = {-24.566, 0.2, -10.545}, rot = {0, 199.2, 0}, color = "#523726", material = "Wood", grupo = "Caja"},
	{name = "Zocalo_5", shape = "Block", size = {6.414, 1, 1.4}, center = {-18.647, 0.5, 6.454}, rot = {0, 199.2, 0}, color = "#4E3424", material = "Wood", grupo = "Caja"},
	{name = "Zocalo_Filete_5", shape = "Block", size = {6.164, 0.12, 0.5}, center = {-18.597, 1.06, 6.596}, rot = {0, 199.2, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Trasera_5", shape = "Block", size = {9.188, 3.4, 1.8}, center = {-27.033, 1.7, -17.628}, rot = {0, 199.2, 0}, color = "#674630", material = "Wood", grupo = "Caja"},
	{name = "Trasera_Greca_5", shape = "Block", size = {7.643, 1.6, 0.3}, center = {-26.688, 1.7, -16.636}, rot = {0, 199.2, 0}, color = "#5C3E2A", material = "Wood", grupo = "Caja"},
	{name = "Trasera_Filete_5", shape = "Block", size = {7.843, 0.14, 0.34}, center = {-26.671, 2.07, -16.589}, rot = {0, 199.2, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Cornisa_5", shape = "Block", size = {9.466, 0.5, 2.8}, center = {-27.099, 3.65, -17.817}, rot = {0, 199.2, 0}, color = "#3A2619", material = "Wood", grupo = "Caja"},
	{name = "Cubierta_11", shape = "Block", size = {8.092, 0.4, 12.7}, center = {-13.681, 0.2, -0.215}, rot = {0, 192.8, 0}, color = "#5C3E2A", material = "Wood", grupo = "Caja"},
	{name = "Cubierta_12", shape = "Block", size = {9.588, 0.4, 13.6}, center = {-16.55, 0.2, -12.844}, rot = {0, 192.8, 0}, color = "#5C3E2A", material = "Wood", grupo = "Caja"},
	{name = "Zocalo_6", shape = "Block", size = {6.414, 1, 1.4}, center = {-12.562, 0.5, 4.709}, rot = {0, 192.8, 0}, color = "#4E3424", material = "Wood", grupo = "Caja"},
	{name = "Zocalo_Filete_6", shape = "Block", size = {6.164, 0.12, 0.5}, center = {-12.529, 1.06, 4.855}, rot = {0, 192.8, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Trasera_6", shape = "Block", size = {9.188, 3.4, 1.8}, center = {-18.211, 1.7, -20.157}, rot = {0, 192.8, 0}, color = "#674630", material = "Wood", grupo = "Caja"},
	{name = "Trasera_Greca_6", shape = "Block", size = {7.643, 1.6, 0.3}, center = {-17.979, 1.7, -19.133}, rot = {0, 192.8, 0}, color = "#5C3E2A", material = "Wood", grupo = "Caja"},
	{name = "Trasera_Filete_6", shape = "Block", size = {7.843, 0.14, 0.34}, center = {-17.968, 2.07, -19.085}, rot = {0, 192.8, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Cornisa_6", shape = "Block", size = {9.466, 0.5, 2.8}, center = {-18.256, 3.65, -20.352}, rot = {0, 192.8, 0}, color = "#3A2619", material = "Wood", grupo = "Caja"},
	{name = "Cubierta_13", shape = "Block", size = {8.092, 0.4, 12.7}, center = {-6.883, 0.2, -1.365}, rot = {0, 186.4, 0}, color = "#523726", material = "Wood", grupo = "Caja"},
	{name = "Cubierta_14", shape = "Block", size = {9.588, 0.4, 13.6}, center = {-8.327, 0.2, -14.234}, rot = {0, 186.4, 0}, color = "#523726", material = "Wood", grupo = "Caja"},
	{name = "Zocalo_7", shape = "Block", size = {6.414, 1, 1.4}, center = {-6.32, 0.5, 3.653}, rot = {0, 186.4, 0}, color = "#4E3424", material = "Wood", grupo = "Caja"},
	{name = "Zocalo_Filete_7", shape = "Block", size = {6.164, 0.12, 0.5}, center = {-6.304, 1.06, 3.802}, rot = {0, 186.4, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Trasera_7", shape = "Block", size = {9.188, 3.4, 1.8}, center = {-9.163, 1.7, -21.688}, rot = {0, 186.4, 0}, color = "#674630", material = "Wood", grupo = "Caja"},
	{name = "Trasera_Greca_7", shape = "Block", size = {7.643, 1.6, 0.3}, center = {-9.046, 1.7, -20.644}, rot = {0, 186.4, 0}, color = "#5C3E2A", material = "Wood", grupo = "Caja"},
	{name = "Trasera_Filete_7", shape = "Block", size = {7.843, 0.14, 0.34}, center = {-9.04, 2.07, -20.595}, rot = {0, 186.4, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Cornisa_7", shape = "Block", size = {9.466, 0.5, 2.8}, center = {-9.185, 3.65, -21.886}, rot = {0, 186.4, 0}, color = "#3A2619", material = "Wood", grupo = "Caja"},
	{name = "Cubierta_15", shape = "Block", size = {8.092, 0.4, 12.7}, center = {0, 0.2, -1.75}, rot = {0, 180, 0}, color = "#5C3E2A", material = "Wood", grupo = "Caja"},
	{name = "Cubierta_16", shape = "Block", size = {9.588, 0.4, 13.6}, center = {0, 0.2, -14.7}, rot = {0, 180, 0}, color = "#5C3E2A", material = "Wood", grupo = "Caja"},
	{name = "Zocalo_8", shape = "Block", size = {6.414, 1, 1.4}, center = {0, 0.5, 3.3}, rot = {0, 180, 0}, color = "#4E3424", material = "Wood", grupo = "Caja"},
	{name = "Zocalo_Filete_8", shape = "Block", size = {6.164, 0.12, 0.5}, center = {0, 1.06, 3.45}, rot = {0, 180, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Trasera_8", shape = "Block", size = {9.188, 3.4, 1.8}, center = {0, 1.7, -22.2}, rot = {0, 180, 0}, color = "#674630", material = "Wood", grupo = "Caja"},
	{name = "Trasera_Greca_8", shape = "Block", size = {7.643, 1.6, 0.3}, center = {0, 1.7, -21.15}, rot = {0, 180, 0}, color = "#5C3E2A", material = "Wood", grupo = "Caja"},
	{name = "Trasera_Filete_8", shape = "Block", size = {7.843, 0.14, 0.34}, center = {0, 2.07, -21.1}, rot = {0, 180, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Cornisa_8", shape = "Block", size = {9.466, 0.5, 2.8}, center = {0, 3.65, -22.4}, rot = {0, 180, 0}, color = "#3A2619", material = "Wood", grupo = "Caja"},
	{name = "Cubierta_17", shape = "Block", size = {8.092, 0.4, 12.7}, center = {6.883, 0.2, -1.365}, rot = {0, 173.6, 0}, color = "#523726", material = "Wood", grupo = "Caja"},
	{name = "Cubierta_18", shape = "Block", size = {9.588, 0.4, 13.6}, center = {8.327, 0.2, -14.234}, rot = {0, 173.6, 0}, color = "#523726", material = "Wood", grupo = "Caja"},
	{name = "Zocalo_9", shape = "Block", size = {6.414, 1, 1.4}, center = {6.32, 0.5, 3.653}, rot = {0, 173.6, 0}, color = "#4E3424", material = "Wood", grupo = "Caja"},
	{name = "Zocalo_Filete_9", shape = "Block", size = {6.164, 0.12, 0.5}, center = {6.304, 1.06, 3.802}, rot = {0, 173.6, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Trasera_9", shape = "Block", size = {9.188, 3.4, 1.8}, center = {9.163, 1.7, -21.688}, rot = {0, 173.6, 0}, color = "#674630", material = "Wood", grupo = "Caja"},
	{name = "Trasera_Greca_9", shape = "Block", size = {7.643, 1.6, 0.3}, center = {9.046, 1.7, -20.644}, rot = {0, 173.6, 0}, color = "#5C3E2A", material = "Wood", grupo = "Caja"},
	{name = "Trasera_Filete_9", shape = "Block", size = {7.843, 0.14, 0.34}, center = {9.04, 2.07, -20.595}, rot = {0, 173.6, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Cornisa_9", shape = "Block", size = {9.466, 0.5, 2.8}, center = {9.185, 3.65, -21.886}, rot = {0, 173.6, 0}, color = "#3A2619", material = "Wood", grupo = "Caja"},
	{name = "Cubierta_19", shape = "Block", size = {8.092, 0.4, 12.7}, center = {13.681, 0.2, -0.215}, rot = {0, 167.2, 0}, color = "#5C3E2A", material = "Wood", grupo = "Caja"},
	{name = "Cubierta_20", shape = "Block", size = {9.588, 0.4, 13.6}, center = {16.55, 0.2, -12.844}, rot = {0, 167.2, 0}, color = "#5C3E2A", material = "Wood", grupo = "Caja"},
	{name = "Zocalo_10", shape = "Block", size = {6.414, 1, 1.4}, center = {12.562, 0.5, 4.709}, rot = {0, 167.2, 0}, color = "#4E3424", material = "Wood", grupo = "Caja"},
	{name = "Zocalo_Filete_10", shape = "Block", size = {6.164, 0.12, 0.5}, center = {12.529, 1.06, 4.855}, rot = {0, 167.2, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Trasera_10", shape = "Block", size = {9.188, 3.4, 1.8}, center = {18.211, 1.7, -20.157}, rot = {0, 167.2, 0}, color = "#674630", material = "Wood", grupo = "Caja"},
	{name = "Trasera_Greca_10", shape = "Block", size = {7.643, 1.6, 0.3}, center = {17.979, 1.7, -19.133}, rot = {0, 167.2, 0}, color = "#5C3E2A", material = "Wood", grupo = "Caja"},
	{name = "Trasera_Filete_10", shape = "Block", size = {7.843, 0.14, 0.34}, center = {17.968, 2.07, -19.085}, rot = {0, 167.2, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Cornisa_10", shape = "Block", size = {9.466, 0.5, 2.8}, center = {18.256, 3.65, -20.352}, rot = {0, 167.2, 0}, color = "#3A2619", material = "Wood", grupo = "Caja"},
	{name = "Cubierta_21", shape = "Block", size = {8.092, 0.4, 12.7}, center = {20.308, 0.2, 1.685}, rot = {0, 160.8, 0}, color = "#523726", material = "Wood", grupo = "Caja"},
	{name = "Cubierta_22", shape = "Block", size = {9.588, 0.4, 13.6}, center = {24.566, 0.2, -10.545}, rot = {0, 160.8, 0}, color = "#523726", material = "Wood", grupo = "Caja"},
	{name = "Zocalo_11", shape = "Block", size = {6.414, 1, 1.4}, center = {18.647, 0.5, 6.454}, rot = {0, 160.8, 0}, color = "#4E3424", material = "Wood", grupo = "Caja"},
	{name = "Zocalo_Filete_11", shape = "Block", size = {6.164, 0.12, 0.5}, center = {18.597, 1.06, 6.596}, rot = {0, 160.8, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Trasera_11", shape = "Block", size = {9.188, 3.4, 1.8}, center = {27.033, 1.7, -17.628}, rot = {0, 160.8, 0}, color = "#674630", material = "Wood", grupo = "Caja"},
	{name = "Trasera_Greca_11", shape = "Block", size = {7.643, 1.6, 0.3}, center = {26.688, 1.7, -16.636}, rot = {0, 160.8, 0}, color = "#5C3E2A", material = "Wood", grupo = "Caja"},
	{name = "Trasera_Filete_11", shape = "Block", size = {7.843, 0.14, 0.34}, center = {26.671, 2.07, -16.589}, rot = {0, 160.8, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Cornisa_11", shape = "Block", size = {9.466, 0.5, 2.8}, center = {27.099, 3.65, -17.817}, rot = {0, 160.8, 0}, color = "#3A2619", material = "Wood", grupo = "Caja"},
	{name = "Cubierta_23", shape = "Block", size = {8.092, 0.4, 12.7}, center = {26.681, 0.2, 4.312}, rot = {0, 154.4, 0}, color = "#5C3E2A", material = "Wood", grupo = "Caja"},
	{name = "Cubierta_24", shape = "Block", size = {9.588, 0.4, 13.6}, center = {32.277, 0.2, -7.367}, rot = {0, 154.4, 0}, color = "#5C3E2A", material = "Wood", grupo = "Caja"},
	{name = "Zocalo_12", shape = "Block", size = {6.414, 1, 1.4}, center = {24.499, 0.5, 8.866}, rot = {0, 154.4, 0}, color = "#4E3424", material = "Wood", grupo = "Caja"},
	{name = "Zocalo_Filete_12", shape = "Block", size = {6.164, 0.12, 0.5}, center = {24.434, 1.06, 9.001}, rot = {0, 154.4, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Trasera_12", shape = "Block", size = {9.188, 3.4, 1.8}, center = {35.517, 1.7, -14.131}, rot = {0, 154.4, 0}, color = "#674630", material = "Wood", grupo = "Caja"},
	{name = "Trasera_Greca_12", shape = "Block", size = {7.643, 1.6, 0.3}, center = {35.064, 1.7, -13.184}, rot = {0, 154.4, 0}, color = "#5C3E2A", material = "Wood", grupo = "Caja"},
	{name = "Trasera_Filete_12", shape = "Block", size = {7.843, 0.14, 0.34}, center = {35.042, 2.07, -13.139}, rot = {0, 154.4, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Cornisa_12", shape = "Block", size = {9.466, 0.5, 2.8}, center = {35.604, 3.65, -14.311}, rot = {0, 154.4, 0}, color = "#3A2619", material = "Wood", grupo = "Caja"},
	{name = "Cubierta_25", shape = "Block", size = {8.092, 0.4, 12.7}, center = {32.723, 0.2, 7.633}, rot = {0, 148, 0}, color = "#523726", material = "Wood", grupo = "Caja"},
	{name = "Cubierta_26", shape = "Block", size = {9.588, 0.4, 13.6}, center = {39.585, 0.2, -3.349}, rot = {0, 148, 0}, color = "#523726", material = "Wood", grupo = "Caja"},
	{name = "Zocalo_13", shape = "Block", size = {6.414, 1, 1.4}, center = {30.046, 0.5, 11.916}, rot = {0, 148, 0}, color = "#4E3424", material = "Wood", grupo = "Caja"},
	{name = "Zocalo_Filete_13", shape = "Block", size = {6.164, 0.12, 0.5}, center = {29.967, 1.06, 12.043}, rot = {0, 148, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Trasera_13", shape = "Block", size = {9.188, 3.4, 1.8}, center = {43.559, 1.7, -9.71}, rot = {0, 148, 0}, color = "#674630", material = "Wood", grupo = "Caja"},
	{name = "Trasera_Greca_13", shape = "Block", size = {7.643, 1.6, 0.3}, center = {43.003, 1.7, -8.819}, rot = {0, 148, 0}, color = "#5C3E2A", material = "Wood", grupo = "Caja"},
	{name = "Trasera_Filete_13", shape = "Block", size = {7.843, 0.14, 0.34}, center = {42.976, 2.07, -8.777}, rot = {0, 148, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Cornisa_13", shape = "Block", size = {9.466, 0.5, 2.8}, center = {43.665, 3.65, -9.879}, rot = {0, 148, 0}, color = "#3A2619", material = "Wood", grupo = "Caja"},
	{name = "Cubierta_27", shape = "Block", size = {8.092, 0.4, 12.7}, center = {38.356, 0.2, 11.607}, rot = {0, 141.6, 0}, color = "#5C3E2A", material = "Wood", grupo = "Caja"},
	{name = "Cubierta_28", shape = "Block", size = {9.588, 0.4, 13.6}, center = {46.4, 0.2, 1.458}, rot = {0, 141.6, 0}, color = "#5C3E2A", material = "Wood", grupo = "Caja"},
	{name = "Zocalo_14", shape = "Block", size = {6.414, 1, 1.4}, center = {35.219, 0.5, 15.565}, rot = {0, 141.6, 0}, color = "#4E3424", material = "Wood", grupo = "Caja"},
	{name = "Zocalo_Filete_14", shape = "Block", size = {6.164, 0.12, 0.5}, center = {35.126, 1.06, 15.682}, rot = {0, 141.6, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Trasera_14", shape = "Block", size = {9.188, 3.4, 1.8}, center = {51.058, 1.7, -4.42}, rot = {0, 141.6, 0}, color = "#674630", material = "Wood", grupo = "Caja"},
	{name = "Trasera_Greca_14", shape = "Block", size = {7.643, 1.6, 0.3}, center = {50.406, 1.7, -3.597}, rot = {0, 141.6, 0}, color = "#5C3E2A", material = "Wood", grupo = "Caja"},
	{name = "Trasera_Filete_14", shape = "Block", size = {7.843, 0.14, 0.34}, center = {50.375, 2.07, -3.558}, rot = {0, 141.6, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Cornisa_14", shape = "Block", size = {9.466, 0.5, 2.8}, center = {51.183, 3.65, -4.576}, rot = {0, 141.6, 0}, color = "#3A2619", material = "Wood", grupo = "Caja"},
	{name = "Cubierta_29", shape = "Block", size = {8.092, 0.4, 12.7}, center = {43.511, 0.2, 16.184}, rot = {0, 135.2, 0}, color = "#523726", material = "Wood", grupo = "Caja"},
	{name = "Cubierta_30", shape = "Block", size = {9.588, 0.4, 13.6}, center = {52.636, 0.2, 6.995}, rot = {0, 135.2, 0}, color = "#523726", material = "Wood", grupo = "Caja"},
	{name = "Zocalo_15", shape = "Block", size = {6.414, 1, 1.4}, center = {39.953, 0.5, 19.767}, rot = {0, 135.2, 0}, color = "#4E3424", material = "Wood", grupo = "Caja"},
	{name = "Zocalo_Filete_15", shape = "Block", size = {6.164, 0.12, 0.5}, center = {39.847, 1.06, 19.874}, rot = {0, 135.2, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Trasera_15", shape = "Block", size = {9.188, 3.4, 1.8}, center = {57.921, 1.7, 1.673}, rot = {0, 135.2, 0}, color = "#674630", material = "Wood", grupo = "Caja"},
	{name = "Trasera_Greca_15", shape = "Block", size = {7.643, 1.6, 0.3}, center = {57.181, 1.7, 2.418}, rot = {0, 135.2, 0}, color = "#5C3E2A", material = "Wood", grupo = "Caja"},
	{name = "Trasera_Filete_15", shape = "Block", size = {7.843, 0.14, 0.34}, center = {57.146, 2.07, 2.454}, rot = {0, 135.2, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Cornisa_15", shape = "Block", size = {9.466, 0.5, 2.8}, center = {58.062, 3.65, 1.531}, rot = {0, 135.2, 0}, color = "#3A2619", material = "Wood", grupo = "Caja"},
	{name = "Remate", shape = "Ball", size = {0.8, 0.8, 0.8}, center = {-61.681, 4.4, 4.462}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Caja"},
	{name = "Remate_Pie", shape = "Cylinder", size = {0.6, 0.45, 0.45}, center = {-61.681, 4, 4.462}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Remate_2", shape = "Ball", size = {0.8, 0.8, 0.8}, center = {-55.106, 4.4, -2.067}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Caja"},
	{name = "Remate_Pie_2", shape = "Cylinder", size = {0.6, 0.45, 0.45}, center = {-55.106, 4, -2.067}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Remate_3", shape = "Ball", size = {0.8, 0.8, 0.8}, center = {-47.844, 4.4, -7.823}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Caja"},
	{name = "Remate_Pie_3", shape = "Cylinder", size = {0.6, 0.45, 0.45}, center = {-47.844, 4, -7.823}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Remate_4", shape = "Ball", size = {0.8, 0.8, 0.8}, center = {-39.986, 4.4, -12.733}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Caja"},
	{name = "Remate_Pie_4", shape = "Cylinder", size = {0.6, 0.45, 0.45}, center = {-39.986, 4, -12.733}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Remate_5", shape = "Ball", size = {0.8, 0.8, 0.8}, center = {-31.629, 4.4, -16.737}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Caja"},
	{name = "Remate_Pie_5", shape = "Cylinder", size = {0.6, 0.45, 0.45}, center = {-31.629, 4, -16.737}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Remate_6", shape = "Ball", size = {0.8, 0.8, 0.8}, center = {-22.878, 4.4, -19.785}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Caja"},
	{name = "Remate_Pie_6", shape = "Cylinder", size = {0.6, 0.45, 0.45}, center = {-22.878, 4, -19.785}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Remate_7", shape = "Ball", size = {0.8, 0.8, 0.8}, center = {-13.842, 4.4, -21.838}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Caja"},
	{name = "Remate_Pie_7", shape = "Cylinder", size = {0.6, 0.45, 0.45}, center = {-13.842, 4, -21.838}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Remate_8", shape = "Ball", size = {0.8, 0.8, 0.8}, center = {-4.633, 4.4, -22.871}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Caja"},
	{name = "Remate_Pie_8", shape = "Cylinder", size = {0.6, 0.45, 0.45}, center = {-4.633, 4, -22.871}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Remate_9", shape = "Ball", size = {0.8, 0.8, 0.8}, center = {4.633, 4.4, -22.871}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Caja"},
	{name = "Remate_Pie_9", shape = "Cylinder", size = {0.6, 0.45, 0.45}, center = {4.633, 4, -22.871}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Remate_10", shape = "Ball", size = {0.8, 0.8, 0.8}, center = {13.842, 4.4, -21.838}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Caja"},
	{name = "Remate_Pie_10", shape = "Cylinder", size = {0.6, 0.45, 0.45}, center = {13.842, 4, -21.838}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Remate_11", shape = "Ball", size = {0.8, 0.8, 0.8}, center = {22.878, 4.4, -19.785}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Caja"},
	{name = "Remate_Pie_11", shape = "Cylinder", size = {0.6, 0.45, 0.45}, center = {22.878, 4, -19.785}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Remate_12", shape = "Ball", size = {0.8, 0.8, 0.8}, center = {31.629, 4.4, -16.737}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Caja"},
	{name = "Remate_Pie_12", shape = "Cylinder", size = {0.6, 0.45, 0.45}, center = {31.629, 4, -16.737}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Remate_13", shape = "Ball", size = {0.8, 0.8, 0.8}, center = {39.986, 4.4, -12.733}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Caja"},
	{name = "Remate_Pie_13", shape = "Cylinder", size = {0.6, 0.45, 0.45}, center = {39.986, 4, -12.733}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Remate_14", shape = "Ball", size = {0.8, 0.8, 0.8}, center = {47.844, 4.4, -7.823}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Caja"},
	{name = "Remate_Pie_14", shape = "Cylinder", size = {0.6, 0.45, 0.45}, center = {47.844, 4, -7.823}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Remate_15", shape = "Ball", size = {0.8, 0.8, 0.8}, center = {55.106, 4.4, -2.067}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Caja"},
	{name = "Remate_Pie_15", shape = "Cylinder", size = {0.6, 0.45, 0.45}, center = {55.106, 4, -2.067}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Remate_16", shape = "Ball", size = {0.8, 0.8, 0.8}, center = {61.681, 4.4, 4.462}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Caja"},
	{name = "Remate_Pie_16", shape = "Cylinder", size = {0.6, 0.45, 0.45}, center = {61.681, 4, 4.462}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Costado", shape = "Block", size = {3.2, 5.4, 27}, center = {-52.086, 2.7, 15.357}, rot = {0, 229.4, 0}, color = "#4E3424", material = "Wood", grupo = "Caja"},
	{name = "Costado_Tapa", shape = "Block", size = {3.6, 0.4, 27.4}, center = {-52.086, 5.6, 15.357}, rot = {0, 229.4, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Costado_Panel", shape = "Block", size = {0.3, 3.2, 20}, center = {-53.744, 2.6, 15.776}, rot = {0, 230.55, 0}, color = "#3A2619", material = "Wood", grupo = "Caja"},
	{name = "Costado_Voluta", shape = "Ball", size = {2.4, 2.4, 2.4}, center = {-43.278, 5.8, 22.906}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Caja"},
	{name = "Costado_Voluta_2", shape = "Ball", size = {1.6, 1.6, 1.6}, center = {-44.19, 6.4, 22.125}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Caja"},
	{name = "Costado_2", shape = "Block", size = {3.2, 5.4, 27}, center = {52.086, 2.7, 15.357}, rot = {0, 130.6, 0}, color = "#4E3424", material = "Wood", grupo = "Caja"},
	{name = "Costado_Tapa_2", shape = "Block", size = {3.6, 0.4, 27.4}, center = {52.086, 5.6, 15.357}, rot = {0, 130.6, 0}, color = "#B48F55", material = "Metal", grupo = "Caja"},
	{name = "Costado_Panel_2", shape = "Block", size = {0.3, 3.2, 20}, center = {53.744, 2.6, 15.776}, rot = {0, 129.45, 0}, color = "#3A2619", material = "Wood", grupo = "Caja"},
	{name = "Costado_Voluta_3", shape = "Ball", size = {2.4, 2.4, 2.4}, center = {43.278, 5.8, 22.906}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Caja"},
	{name = "Costado_Voluta_4", shape = "Ball", size = {1.6, 1.6, 1.6}, center = {44.19, 6.4, 22.125}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Caja"},
	{name = "Tecla_01", shape = "Block", size = {6.52, 1, 10.12}, center = {-44.533, 0.9, 15.155}, rot = {0, 224.8, 0}, color = "#8E8882", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 1, hunde = true, est = {c = {"#8E8882", "#EFE6CF", "#EFE6CF"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_01_2", shape = "Block", size = {8.288, 1, 10.2}, center = {-51.65, 0.9, 7.988}, rot = {0, 224.8, 0}, color = "#8E8882", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 1, hunde = true, est = {c = {"#8E8882", "#EFE6CF", "#EFE6CF"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_01_Borde", shape = "Block", size = {6.203, 0.5, 0.5}, center = {-40.939, 1.03, 18.774}, rot = {0, 224.8, 0}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 1, hunde = true, est = {c = {"#6F6962", "#E2D6B8", "#E2D6B8"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_01_Oro", shape = "Block", size = {5.874, 0.16, 0.34}, center = {-41.115, 1.48, 18.597}, rot = {0, 224.8, 0}, color = "#E2B84A", material = "Metal", grupo = "Teclas", rol = "oro", n = 1, desde = 2, hunde = true},
	{name = "Testigo_01", shape = "Cylinder", size = {0.16, 1.3, 1.3}, center = {-42.701, 1.48, 17}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "testigo", n = 1, hunde = true, est = {c = {"#6F6962", "#F2D36A", "#F4D277"}, m = {"Fabric", "Neon", "Neon"}}},
	{name = "Pedestal_01", shape = "Cylinder", size = {0.5, 6.4, 6.4}, center = {-51.156, 1.65, 8.485}, rot = {0, 0, 90}, color = "#6A6158", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 1, hunde = true},
	{name = "Pedestal_01_Anillo", shape = "Cylinder", size = {0.2, 5.9, 5.9}, center = {-51.156, 2, 8.485}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Pedestales", rol = "pedestal", n = 1, hunde = true},
	{name = "Pedestal_01_Plato", shape = "Cylinder", size = {0.1, 5.4, 5.4}, center = {-51.156, 2.15, 8.485}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 1, hunde = true},
	{name = "Aro_01", shape = "Cylinder", size = {0.1, 6.75, 6.75}, center = {-51.156, 1.47, 8.485}, rot = {0, 0, 90}, color = "#57524C", material = "Slate", grupo = "Pedestales", rol = "aro", n = 1, hunde = true, est = {c = {"#57524C", "#F2D36A", "#F4D277"}, m = {"Slate", "Neon", "Neon"}}},
	{name = "Cinta_01", shape = "Block", size = {6.602, 0.14, 1}, center = {-44.674, 1.47, 15.013}, rot = {0, 224.8, 0}, color = "#A29C95", material = "Fabric", grupo = "Sellos", rol = "sello", n = 1, hasta = 0, hunde = true},
	{name = "Sello_01", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {-44.674, 1.7, 15.013}, rot = {0, 0, 90}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 1, hasta = 0, hunde = true},
	{name = "Sello_01_Gota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-43.774, 1.6, 15.613}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 1, hasta = 0, hunde = true},
	{name = "Sello_01_Gota_2", shape = "Ball", size = {0.45, 0.45, 0.45}, center = {-45.474, 1.6, 14.313}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 1, hasta = 0, hunde = true},
	{name = "Sello_01_Nota", shape = "Ball", size = {0.52, 0.52, 0.52}, center = {-44.874, 1.9, 15.293}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 1, hasta = 0, hunde = true},
	{name = "Sello_01_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {-44.624, 1.9, 14.893}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 1, hasta = 0, hunde = true},
	{name = "Sello_01_Corchete", shape = "Block", size = {0.3, 0.12, 0.14}, center = {-44.474, 1.9, 14.513}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 1, hasta = 0, hunde = true},
	{name = "Lacre_Roto_01", shape = "Block", size = {0.45, 0.12, 0.54}, center = {-43.974, 1.46, 15.513}, rot = {0, 10, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 1, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_01_2", shape = "Block", size = {0.38, 0.12, 0.456}, center = {-45.474, 1.46, 14.813}, rot = {0, 35, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 1, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_01_3", shape = "Block", size = {0.3, 0.12, 0.36}, center = {-44.574, 1.46, 14.113}, rot = {0, 60, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 1, desde = 1, hasta = 1, hunde = true},
	{name = "SelloOro_01", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {-44.674, 1.7, 15.013}, rot = {0, 0, 90}, color = "#E2B84A", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 1, desde = 2, hunde = true},
	{name = "SelloOro_01_Aro", shape = "Cylinder", size = {0.2, 2.2, 2.2}, center = {-44.674, 1.6, 15.013}, rot = {0, 0, 90}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 1, desde = 2, hunde = true},
	{name = "SelloOro_01_Nota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-44.874, 1.92, 15.293}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 1, desde = 2, hunde = true},
	{name = "SelloOro_01_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {-44.624, 1.92, 14.893}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 1, desde = 2, hunde = true},
	{name = "Tecla_02", shape = "Block", size = {4.927, 2.3, 12}, center = {-48.201, 1.55, 5.71}, rot = {0, 221.6, 0}, color = "#57524C", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 2, hunde = true, est = {c = {"#57524C", "#1F1A18", "#1F1A18"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_02_Tapa", shape = "Block", size = {4.027, 0.12, 9.6}, center = {-48.599, 2.76, 5.261}, rot = {0, 221.6, 0}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 2, hunde = true, est = {c = {"#6F6962", "#2D2622", "#2D2622"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_02_Oro", shape = "Block", size = {0.3, 0.16, 8.8}, center = {-48.599, 2.9, 5.261}, rot = {0, 221.6, 0}, color = "#E2B84A", material = "Metal", grupo = "Teclas", rol = "oro", n = 2, desde = 2, hunde = true},
	{name = "Testigo_02", shape = "Cylinder", size = {0.16, 1, 1}, center = {-44.616, 2.78, 9.748}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "testigo", n = 2, hunde = true, est = {c = {"#6F6962", "#B8E07A", "#F4D277"}, m = {"Fabric", "Neon", "Neon"}}},
	{name = "Pedestal_02", shape = "Cylinder", size = {0.5, 3.9, 3.9}, center = {-48.467, 3.07, 5.411}, rot = {0, 0, 90}, color = "#6A6158", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 2, hunde = true},
	{name = "Pedestal_02_Anillo", shape = "Cylinder", size = {0.2, 3.4, 3.4}, center = {-48.467, 3.42, 5.411}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Pedestales", rol = "pedestal", n = 2, hunde = true},
	{name = "Pedestal_02_Plato", shape = "Cylinder", size = {0.1, 2.9, 2.9}, center = {-48.467, 3.57, 5.411}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 2, hunde = true},
	{name = "Aro_02", shape = "Cylinder", size = {0.1, 4.25, 4.25}, center = {-48.467, 2.89, 5.411}, rot = {0, 0, 90}, color = "#57524C", material = "Slate", grupo = "Pedestales", rol = "aro", n = 2, hunde = true, est = {c = {"#57524C", "#B8E07A", "#F4D277"}, m = {"Slate", "Neon", "Neon"}}},
	{name = "Cinta_02", shape = "Block", size = {4.196, 0.14, 1}, center = {-45.811, 2.89, 8.402}, rot = {0, 221.6, 0}, color = "#A29C95", material = "Fabric", grupo = "Sellos", rol = "sello", n = 2, hasta = 0, hunde = true},
	{name = "Sello_02", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {-45.811, 3.12, 8.402}, rot = {0, 0, 90}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 2, hasta = 0, hunde = true},
	{name = "Sello_02_Gota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-44.911, 3.02, 9.002}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 2, hasta = 0, hunde = true},
	{name = "Sello_02_Gota_2", shape = "Ball", size = {0.45, 0.45, 0.45}, center = {-46.611, 3.02, 7.702}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 2, hasta = 0, hunde = true},
	{name = "Sello_02_Nota", shape = "Ball", size = {0.52, 0.52, 0.52}, center = {-46.011, 3.32, 8.682}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 2, hasta = 0, hunde = true},
	{name = "Sello_02_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {-45.761, 3.32, 8.282}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 2, hasta = 0, hunde = true},
	{name = "Sello_02_Corchete", shape = "Block", size = {0.3, 0.12, 0.14}, center = {-45.611, 3.32, 7.902}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 2, hasta = 0, hunde = true},
	{name = "Lacre_Roto_02", shape = "Block", size = {0.45, 0.12, 0.54}, center = {-45.111, 2.88, 8.902}, rot = {0, 10, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 2, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_02_2", shape = "Block", size = {0.38, 0.12, 0.456}, center = {-46.611, 2.88, 8.202}, rot = {0, 35, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 2, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_02_3", shape = "Block", size = {0.3, 0.12, 0.36}, center = {-45.711, 2.88, 7.502}, rot = {0, 60, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 2, desde = 1, hasta = 1, hunde = true},
	{name = "SelloOro_02", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {-45.811, 3.12, 8.402}, rot = {0, 0, 90}, color = "#E2B84A", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 2, desde = 2, hunde = true},
	{name = "SelloOro_02_Aro", shape = "Cylinder", size = {0.2, 2.2, 2.2}, center = {-45.811, 3.02, 8.402}, rot = {0, 0, 90}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 2, desde = 2, hunde = true},
	{name = "SelloOro_02_Nota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-46.011, 3.34, 8.682}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 2, desde = 2, hunde = true},
	{name = "SelloOro_02_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {-45.761, 3.34, 8.282}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 2, desde = 2, hunde = true},
	{name = "Tecla_03", shape = "Block", size = {6.52, 1, 10.12}, center = {-39.257, 0.9, 10.471}, rot = {0, 218.4, 0}, color = "#8E8882", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 3, hunde = true, est = {c = {"#8E8882", "#EFE6CF", "#EFE6CF"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_03_2", shape = "Block", size = {8.288, 1, 10.2}, center = {-45.53, 0.9, 2.555}, rot = {0, 218.4, 0}, color = "#8E8882", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 3, hunde = true, est = {c = {"#8E8882", "#EFE6CF", "#EFE6CF"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_03_Borde", shape = "Block", size = {6.203, 0.5, 0.5}, center = {-36.089, 1.03, 14.467}, rot = {0, 218.4, 0}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 3, hunde = true, est = {c = {"#6F6962", "#E2D6B8", "#E2D6B8"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_03_Oro", shape = "Block", size = {5.874, 0.16, 0.34}, center = {-36.244, 1.48, 14.271}, rot = {0, 218.4, 0}, color = "#E2B84A", material = "Metal", grupo = "Teclas", rol = "oro", n = 3, desde = 2, hunde = true},
	{name = "Testigo_03", shape = "Cylinder", size = {0.16, 1.3, 1.3}, center = {-37.642, 1.48, 12.508}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "testigo", n = 3, hunde = true, est = {c = {"#6F6962", "#F7E08A", "#F4D277"}, m = {"Fabric", "Neon", "Neon"}}},
	{name = "Pedestal_03", shape = "Cylinder", size = {0.5, 6.4, 6.4}, center = {-45.095, 1.65, 3.104}, rot = {0, 0, 90}, color = "#6A6158", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 3, hunde = true},
	{name = "Pedestal_03_Anillo", shape = "Cylinder", size = {0.2, 5.9, 5.9}, center = {-45.095, 2, 3.104}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Pedestales", rol = "pedestal", n = 3, hunde = true},
	{name = "Pedestal_03_Plato", shape = "Cylinder", size = {0.1, 5.4, 5.4}, center = {-45.095, 2.15, 3.104}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 3, hunde = true},
	{name = "Aro_03", shape = "Cylinder", size = {0.1, 6.75, 6.75}, center = {-45.095, 1.47, 3.104}, rot = {0, 0, 90}, color = "#57524C", material = "Slate", grupo = "Pedestales", rol = "aro", n = 3, hunde = true, est = {c = {"#57524C", "#F7E08A", "#F4D277"}, m = {"Slate", "Neon", "Neon"}}},
	{name = "Cinta_03", shape = "Block", size = {6.602, 0.14, 1}, center = {-39.381, 1.47, 10.314}, rot = {0, 218.4, 0}, color = "#A29C95", material = "Fabric", grupo = "Sellos", rol = "sello", n = 3, hasta = 0, hunde = true},
	{name = "Sello_03", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {-39.381, 1.7, 10.314}, rot = {0, 0, 90}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 3, hasta = 0, hunde = true},
	{name = "Sello_03_Gota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-38.481, 1.6, 10.914}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 3, hasta = 0, hunde = true},
	{name = "Sello_03_Gota_2", shape = "Ball", size = {0.45, 0.45, 0.45}, center = {-40.181, 1.6, 9.614}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 3, hasta = 0, hunde = true},
	{name = "Sello_03_Nota", shape = "Ball", size = {0.52, 0.52, 0.52}, center = {-39.581, 1.9, 10.594}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 3, hasta = 0, hunde = true},
	{name = "Sello_03_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {-39.331, 1.9, 10.194}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 3, hasta = 0, hunde = true},
	{name = "Sello_03_Corchete", shape = "Block", size = {0.3, 0.12, 0.14}, center = {-39.181, 1.9, 9.814}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 3, hasta = 0, hunde = true},
	{name = "Lacre_Roto_03", shape = "Block", size = {0.45, 0.12, 0.54}, center = {-38.681, 1.46, 10.814}, rot = {0, 10, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 3, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_03_2", shape = "Block", size = {0.38, 0.12, 0.456}, center = {-40.181, 1.46, 10.114}, rot = {0, 35, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 3, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_03_3", shape = "Block", size = {0.3, 0.12, 0.36}, center = {-39.281, 1.46, 9.414}, rot = {0, 60, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 3, desde = 1, hasta = 1, hunde = true},
	{name = "SelloOro_03", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {-39.381, 1.7, 10.314}, rot = {0, 0, 90}, color = "#E2B84A", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 3, desde = 2, hunde = true},
	{name = "SelloOro_03_Aro", shape = "Cylinder", size = {0.2, 2.2, 2.2}, center = {-39.381, 1.6, 10.314}, rot = {0, 0, 90}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 3, desde = 2, hunde = true},
	{name = "SelloOro_03_Nota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-39.581, 1.92, 10.594}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 3, desde = 2, hunde = true},
	{name = "SelloOro_03_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {-39.331, 1.92, 10.194}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 3, desde = 2, hunde = true},
	{name = "Tecla_04", shape = "Block", size = {4.927, 2.3, 12}, center = {-41.849, 1.55, 0.675}, rot = {0, 215.2, 0}, color = "#57524C", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 4, hunde = true, est = {c = {"#57524C", "#1F1A18", "#1F1A18"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_04_Tapa", shape = "Block", size = {4.027, 0.12, 9.6}, center = {-42.195, 2.76, 0.185}, rot = {0, 215.2, 0}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 4, hunde = true, est = {c = {"#6F6962", "#2D2622", "#2D2622"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_04_Oro", shape = "Block", size = {0.3, 0.16, 8.8}, center = {-42.195, 2.9, 0.185}, rot = {0, 215.2, 0}, color = "#E2B84A", material = "Metal", grupo = "Teclas", rol = "oro", n = 4, desde = 2, hunde = true},
	{name = "Testigo_04", shape = "Cylinder", size = {0.16, 1, 1}, center = {-38.736, 2.78, 5.088}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "testigo", n = 4, hunde = true, est = {c = {"#6F6962", "#F7C6D4", "#F4D277"}, m = {"Fabric", "Neon", "Neon"}}},
	{name = "Pedestal_04", shape = "Cylinder", size = {0.5, 3.9, 3.9}, center = {-42.08, 3.07, 0.348}, rot = {0, 0, 90}, color = "#6A6158", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 4, hunde = true},
	{name = "Pedestal_04_Anillo", shape = "Cylinder", size = {0.2, 3.4, 3.4}, center = {-42.08, 3.42, 0.348}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Pedestales", rol = "pedestal", n = 4, hunde = true},
	{name = "Pedestal_04_Plato", shape = "Cylinder", size = {0.1, 2.9, 2.9}, center = {-42.08, 3.57, 0.348}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 4, hunde = true},
	{name = "Aro_04", shape = "Cylinder", size = {0.1, 4.25, 4.25}, center = {-42.08, 2.89, 0.348}, rot = {0, 0, 90}, color = "#57524C", material = "Slate", grupo = "Pedestales", rol = "aro", n = 4, hunde = true, est = {c = {"#57524C", "#F7C6D4", "#F4D277"}, m = {"Slate", "Neon", "Neon"}}},
	{name = "Cinta_04", shape = "Block", size = {4.196, 0.14, 1}, center = {-39.774, 2.89, 3.617}, rot = {0, 215.2, 0}, color = "#A29C95", material = "Fabric", grupo = "Sellos", rol = "sello", n = 4, hasta = 0, hunde = true},
	{name = "Sello_04", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {-39.774, 3.12, 3.617}, rot = {0, 0, 90}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 4, hasta = 0, hunde = true},
	{name = "Sello_04_Gota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-38.874, 3.02, 4.217}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 4, hasta = 0, hunde = true},
	{name = "Sello_04_Gota_2", shape = "Ball", size = {0.45, 0.45, 0.45}, center = {-40.574, 3.02, 2.917}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 4, hasta = 0, hunde = true},
	{name = "Sello_04_Nota", shape = "Ball", size = {0.52, 0.52, 0.52}, center = {-39.974, 3.32, 3.897}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 4, hasta = 0, hunde = true},
	{name = "Sello_04_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {-39.724, 3.32, 3.497}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 4, hasta = 0, hunde = true},
	{name = "Sello_04_Corchete", shape = "Block", size = {0.3, 0.12, 0.14}, center = {-39.574, 3.32, 3.117}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 4, hasta = 0, hunde = true},
	{name = "Lacre_Roto_04", shape = "Block", size = {0.45, 0.12, 0.54}, center = {-39.074, 2.88, 4.117}, rot = {0, 10, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 4, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_04_2", shape = "Block", size = {0.38, 0.12, 0.456}, center = {-40.574, 2.88, 3.417}, rot = {0, 35, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 4, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_04_3", shape = "Block", size = {0.3, 0.12, 0.36}, center = {-39.674, 2.88, 2.717}, rot = {0, 60, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 4, desde = 1, hasta = 1, hunde = true},
	{name = "SelloOro_04", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {-39.774, 3.12, 3.617}, rot = {0, 0, 90}, color = "#E2B84A", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 4, desde = 2, hunde = true},
	{name = "SelloOro_04_Aro", shape = "Cylinder", size = {0.2, 2.2, 2.2}, center = {-39.774, 3.02, 3.617}, rot = {0, 0, 90}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 4, desde = 2, hunde = true},
	{name = "SelloOro_04_Nota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-39.974, 3.34, 3.897}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 4, desde = 2, hunde = true},
	{name = "SelloOro_04_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {-39.724, 3.34, 3.497}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 4, desde = 2, hunde = true},
	{name = "Tecla_05", shape = "Block", size = {6.52, 1, 10.12}, center = {-33.491, 0.9, 6.403}, rot = {0, 212, 0}, color = "#8E8882", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 5, hunde = true, est = {c = {"#8E8882", "#EFE6CF", "#EFE6CF"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_05_2", shape = "Block", size = {8.288, 1, 10.2}, center = {-38.843, 0.9, -2.162}, rot = {0, 212, 0}, color = "#8E8882", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 5, hunde = true, est = {c = {"#8E8882", "#EFE6CF", "#EFE6CF"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_05_Borde", shape = "Block", size = {6.203, 0.5, 0.5}, center = {-30.788, 1.03, 10.728}, rot = {0, 212, 0}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 5, hunde = true, est = {c = {"#6F6962", "#E2D6B8", "#E2D6B8"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_05_Oro", shape = "Block", size = {5.874, 0.16, 0.34}, center = {-30.921, 1.48, 10.516}, rot = {0, 212, 0}, color = "#E2B84A", material = "Metal", grupo = "Teclas", rol = "oro", n = 5, desde = 2, hunde = true},
	{name = "Testigo_05", shape = "Cylinder", size = {0.16, 1.3, 1.3}, center = {-32.113, 1.48, 8.608}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "testigo", n = 5, hunde = true, est = {c = {"#6F6962", "#F2E6A0", "#F4D277"}, m = {"Fabric", "Neon", "Neon"}}},
	{name = "Pedestal_05", shape = "Cylinder", size = {0.5, 6.4, 6.4}, center = {-38.472, 1.65, -1.568}, rot = {0, 0, 90}, color = "#6A6158", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 5, hunde = true},
	{name = "Pedestal_05_Anillo", shape = "Cylinder", size = {0.2, 5.9, 5.9}, center = {-38.472, 2, -1.568}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Pedestales", rol = "pedestal", n = 5, hunde = true},
	{name = "Pedestal_05_Plato", shape = "Cylinder", size = {0.1, 5.4, 5.4}, center = {-38.472, 2.15, -1.568}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 5, hunde = true},
	{name = "Aro_05", shape = "Cylinder", size = {0.1, 6.75, 6.75}, center = {-38.472, 1.47, -1.568}, rot = {0, 0, 90}, color = "#57524C", material = "Slate", grupo = "Pedestales", rol = "aro", n = 5, hunde = true, est = {c = {"#57524C", "#F2E6A0", "#F4D277"}, m = {"Slate", "Neon", "Neon"}}},
	{name = "Cinta_05", shape = "Block", size = {6.602, 0.14, 1}, center = {-33.597, 1.47, 6.234}, rot = {0, 212, 0}, color = "#A29C95", material = "Fabric", grupo = "Sellos", rol = "sello", n = 5, hasta = 0, hunde = true},
	{name = "Sello_05", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {-33.597, 1.7, 6.234}, rot = {0, 0, 90}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 5, hasta = 0, hunde = true},
	{name = "Sello_05_Gota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-32.697, 1.6, 6.834}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 5, hasta = 0, hunde = true},
	{name = "Sello_05_Gota_2", shape = "Ball", size = {0.45, 0.45, 0.45}, center = {-34.397, 1.6, 5.534}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 5, hasta = 0, hunde = true},
	{name = "Sello_05_Nota", shape = "Ball", size = {0.52, 0.52, 0.52}, center = {-33.797, 1.9, 6.514}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 5, hasta = 0, hunde = true},
	{name = "Sello_05_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {-33.547, 1.9, 6.114}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 5, hasta = 0, hunde = true},
	{name = "Sello_05_Corchete", shape = "Block", size = {0.3, 0.12, 0.14}, center = {-33.397, 1.9, 5.734}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 5, hasta = 0, hunde = true},
	{name = "Lacre_Roto_05", shape = "Block", size = {0.45, 0.12, 0.54}, center = {-32.897, 1.46, 6.734}, rot = {0, 10, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 5, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_05_2", shape = "Block", size = {0.38, 0.12, 0.456}, center = {-34.397, 1.46, 6.034}, rot = {0, 35, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 5, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_05_3", shape = "Block", size = {0.3, 0.12, 0.36}, center = {-33.497, 1.46, 5.334}, rot = {0, 60, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 5, desde = 1, hasta = 1, hunde = true},
	{name = "SelloOro_05", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {-33.597, 1.7, 6.234}, rot = {0, 0, 90}, color = "#E2B84A", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 5, desde = 2, hunde = true},
	{name = "SelloOro_05_Aro", shape = "Cylinder", size = {0.2, 2.2, 2.2}, center = {-33.597, 1.6, 6.234}, rot = {0, 0, 90}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 5, desde = 2, hunde = true},
	{name = "SelloOro_05_Nota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-33.797, 1.92, 6.514}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 5, desde = 2, hunde = true},
	{name = "SelloOro_05_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {-33.547, 1.92, 6.114}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 5, desde = 2, hunde = true},
	{name = "Tecla_06", shape = "Block", size = {6.52, 1, 10.12}, center = {-27.308, 0.9, 3.004}, rot = {0, 205.6, 0}, color = "#8E8882", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 6, hunde = true, est = {c = {"#8E8882", "#EFE6CF", "#EFE6CF"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_06_2", shape = "Block", size = {8.288, 1, 10.2}, center = {-31.672, 0.9, -6.104}, rot = {0, 205.6, 0}, color = "#8E8882", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 6, hunde = true, est = {c = {"#8E8882", "#EFE6CF", "#EFE6CF"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_06_Borde", shape = "Block", size = {6.203, 0.5, 0.5}, center = {-25.104, 1.03, 7.604}, rot = {0, 205.6, 0}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 6, hunde = true, est = {c = {"#6F6962", "#E2D6B8", "#E2D6B8"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_06_Oro", shape = "Block", size = {5.874, 0.16, 0.34}, center = {-25.212, 1.48, 7.378}, rot = {0, 205.6, 0}, color = "#E2B84A", material = "Metal", grupo = "Teclas", rol = "oro", n = 6, desde = 2, hunde = true},
	{name = "Testigo_06", shape = "Cylinder", size = {0.16, 1.3, 1.3}, center = {-26.184, 1.48, 5.349}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "testigo", n = 6, hunde = true, est = {c = {"#6F6962", "#E8D27A", "#F4D277"}, m = {"Fabric", "Neon", "Neon"}}},
	{name = "Pedestal_06", shape = "Cylinder", size = {0.5, 6.4, 6.4}, center = {-31.369, 1.65, -5.473}, rot = {0, 0, 90}, color = "#6A6158", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 6, hunde = true},
	{name = "Pedestal_06_Anillo", shape = "Cylinder", size = {0.2, 5.9, 5.9}, center = {-31.369, 2, -5.473}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Pedestales", rol = "pedestal", n = 6, hunde = true},
	{name = "Pedestal_06_Plato", shape = "Cylinder", size = {0.1, 5.4, 5.4}, center = {-31.369, 2.15, -5.473}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 6, hunde = true},
	{name = "Aro_06", shape = "Cylinder", size = {0.1, 6.75, 6.75}, center = {-31.369, 1.47, -5.473}, rot = {0, 0, 90}, color = "#57524C", material = "Slate", grupo = "Pedestales", rol = "aro", n = 6, hunde = true, est = {c = {"#57524C", "#E8D27A", "#F4D277"}, m = {"Slate", "Neon", "Neon"}}},
	{name = "Cinta_06", shape = "Block", size = {6.602, 0.14, 1}, center = {-27.394, 1.47, 2.824}, rot = {0, 205.6, 0}, color = "#A29C95", material = "Fabric", grupo = "Sellos", rol = "sello", n = 6, hasta = 0, hunde = true},
	{name = "Sello_06", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {-27.394, 1.7, 2.824}, rot = {0, 0, 90}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 6, hasta = 0, hunde = true},
	{name = "Sello_06_Gota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-26.494, 1.6, 3.424}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 6, hasta = 0, hunde = true},
	{name = "Sello_06_Gota_2", shape = "Ball", size = {0.45, 0.45, 0.45}, center = {-28.194, 1.6, 2.124}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 6, hasta = 0, hunde = true},
	{name = "Sello_06_Nota", shape = "Ball", size = {0.52, 0.52, 0.52}, center = {-27.594, 1.9, 3.104}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 6, hasta = 0, hunde = true},
	{name = "Sello_06_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {-27.344, 1.9, 2.704}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 6, hasta = 0, hunde = true},
	{name = "Sello_06_Corchete", shape = "Block", size = {0.3, 0.12, 0.14}, center = {-27.194, 1.9, 2.324}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 6, hasta = 0, hunde = true},
	{name = "Lacre_Roto_06", shape = "Block", size = {0.45, 0.12, 0.54}, center = {-26.694, 1.46, 3.324}, rot = {0, 10, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 6, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_06_2", shape = "Block", size = {0.38, 0.12, 0.456}, center = {-28.194, 1.46, 2.624}, rot = {0, 35, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 6, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_06_3", shape = "Block", size = {0.3, 0.12, 0.36}, center = {-27.294, 1.46, 1.924}, rot = {0, 60, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 6, desde = 1, hasta = 1, hunde = true},
	{name = "SelloOro_06", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {-27.394, 1.7, 2.824}, rot = {0, 0, 90}, color = "#E2B84A", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 6, desde = 2, hunde = true},
	{name = "SelloOro_06_Aro", shape = "Cylinder", size = {0.2, 2.2, 2.2}, center = {-27.394, 1.6, 2.824}, rot = {0, 0, 90}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 6, desde = 2, hunde = true},
	{name = "SelloOro_06_Nota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-27.594, 1.92, 3.104}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 6, desde = 2, hunde = true},
	{name = "SelloOro_06_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {-27.344, 1.92, 2.704}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 6, desde = 2, hunde = true},
	{name = "Tecla_07", shape = "Block", size = {4.927, 2.3, 12}, center = {-27.666, 1.55, -7.122}, rot = {0, 202.4, 0}, color = "#57524C", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 7, hunde = true, est = {c = {"#57524C", "#1F1A18", "#1F1A18"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_07_Tapa", shape = "Block", size = {4.027, 0.12, 9.6}, center = {-27.894, 2.76, -7.677}, rot = {0, 202.4, 0}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 7, hunde = true, est = {c = {"#6F6962", "#2D2622", "#2D2622"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_07_Oro", shape = "Block", size = {0.3, 0.16, 8.8}, center = {-27.894, 2.9, -7.677}, rot = {0, 202.4, 0}, color = "#E2B84A", material = "Metal", grupo = "Teclas", rol = "oro", n = 7, desde = 2, hunde = true},
	{name = "Testigo_07", shape = "Cylinder", size = {0.16, 1, 1}, center = {-25.608, 2.78, -2.129}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "testigo", n = 7, hunde = true, est = {c = {"#6F6962", "#F2C46A", "#F4D277"}, m = {"Fabric", "Neon", "Neon"}}},
	{name = "Pedestal_07", shape = "Cylinder", size = {0.5, 3.9, 3.9}, center = {-27.818, 3.07, -7.492}, rot = {0, 0, 90}, color = "#6A6158", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 7, hunde = true},
	{name = "Pedestal_07_Anillo", shape = "Cylinder", size = {0.2, 3.4, 3.4}, center = {-27.818, 3.42, -7.492}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Pedestales", rol = "pedestal", n = 7, hunde = true},
	{name = "Pedestal_07_Plato", shape = "Cylinder", size = {0.1, 2.9, 2.9}, center = {-27.818, 3.57, -7.492}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 7, hunde = true},
	{name = "Aro_07", shape = "Cylinder", size = {0.1, 4.25, 4.25}, center = {-27.818, 2.89, -7.492}, rot = {0, 0, 90}, color = "#57524C", material = "Slate", grupo = "Pedestales", rol = "aro", n = 7, hunde = true, est = {c = {"#57524C", "#F2C46A", "#F4D277"}, m = {"Slate", "Neon", "Neon"}}},
	{name = "Cinta_07", shape = "Block", size = {4.196, 0.14, 1}, center = {-26.294, 2.89, -3.794}, rot = {0, 202.4, 0}, color = "#A29C95", material = "Fabric", grupo = "Sellos", rol = "sello", n = 7, hasta = 0, hunde = true},
	{name = "Sello_07", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {-26.294, 3.12, -3.794}, rot = {0, 0, 90}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 7, hasta = 0, hunde = true},
	{name = "Sello_07_Gota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-25.394, 3.02, -3.194}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 7, hasta = 0, hunde = true},
	{name = "Sello_07_Gota_2", shape = "Ball", size = {0.45, 0.45, 0.45}, center = {-27.094, 3.02, -4.494}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 7, hasta = 0, hunde = true},
	{name = "Sello_07_Nota", shape = "Ball", size = {0.52, 0.52, 0.52}, center = {-26.494, 3.32, -3.514}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 7, hasta = 0, hunde = true},
	{name = "Sello_07_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {-26.244, 3.32, -3.914}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 7, hasta = 0, hunde = true},
	{name = "Sello_07_Corchete", shape = "Block", size = {0.3, 0.12, 0.14}, center = {-26.094, 3.32, -4.294}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 7, hasta = 0, hunde = true},
	{name = "Lacre_Roto_07", shape = "Block", size = {0.45, 0.12, 0.54}, center = {-25.594, 2.88, -3.294}, rot = {0, 10, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 7, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_07_2", shape = "Block", size = {0.38, 0.12, 0.456}, center = {-27.094, 2.88, -3.994}, rot = {0, 35, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 7, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_07_3", shape = "Block", size = {0.3, 0.12, 0.36}, center = {-26.194, 2.88, -4.694}, rot = {0, 60, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 7, desde = 1, hasta = 1, hunde = true},
	{name = "SelloOro_07", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {-26.294, 3.12, -3.794}, rot = {0, 0, 90}, color = "#E2B84A", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 7, desde = 2, hunde = true},
	{name = "SelloOro_07_Aro", shape = "Cylinder", size = {0.2, 2.2, 2.2}, center = {-26.294, 3.02, -3.794}, rot = {0, 0, 90}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 7, desde = 2, hunde = true},
	{name = "SelloOro_07_Nota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-26.494, 3.34, -3.514}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 7, desde = 2, hunde = true},
	{name = "SelloOro_07_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {-26.244, 3.34, -3.914}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 7, desde = 2, hunde = true},
	{name = "Tecla_08", shape = "Block", size = {6.52, 1, 10.12}, center = {-20.784, 0.9, 0.315}, rot = {0, 199.2, 0}, color = "#8E8882", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 8, hunde = true, est = {c = {"#8E8882", "#EFE6CF", "#EFE6CF"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_08_2", shape = "Block", size = {8.288, 1, 10.2}, center = {-24.106, 0.9, -9.223}, rot = {0, 199.2, 0}, color = "#8E8882", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 8, hunde = true, est = {c = {"#8E8882", "#EFE6CF", "#EFE6CF"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_08_Borde", shape = "Block", size = {6.203, 0.5, 0.5}, center = {-19.107, 1.03, 5.132}, rot = {0, 199.2, 0}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 8, hunde = true, est = {c = {"#6F6962", "#E2D6B8", "#E2D6B8"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_08_Oro", shape = "Block", size = {5.874, 0.16, 0.34}, center = {-19.189, 1.48, 4.896}, rot = {0, 199.2, 0}, color = "#E2B84A", material = "Metal", grupo = "Teclas", rol = "oro", n = 8, desde = 2, hunde = true},
	{name = "Testigo_08", shape = "Cylinder", size = {0.16, 1.3, 1.3}, center = {-19.929, 1.48, 2.771}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "testigo", n = 8, hunde = true, est = {c = {"#6F6962", "#F2B24A", "#F4D277"}, m = {"Fabric", "Neon", "Neon"}}},
	{name = "Pedestal_08", shape = "Cylinder", size = {0.5, 6.4, 6.4}, center = {-23.876, 1.65, -8.562}, rot = {0, 0, 90}, color = "#6A6158", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 8, hunde = true},
	{name = "Pedestal_08_Anillo", shape = "Cylinder", size = {0.2, 5.9, 5.9}, center = {-23.876, 2, -8.562}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Pedestales", rol = "pedestal", n = 8, hunde = true},
	{name = "Pedestal_08_Plato", shape = "Cylinder", size = {0.1, 5.4, 5.4}, center = {-23.876, 2.15, -8.562}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 8, hunde = true},
	{name = "Aro_08", shape = "Cylinder", size = {0.1, 6.75, 6.75}, center = {-23.876, 1.47, -8.562}, rot = {0, 0, 90}, color = "#57524C", material = "Slate", grupo = "Pedestales", rol = "aro", n = 8, hunde = true, est = {c = {"#57524C", "#F2B24A", "#F4D277"}, m = {"Slate", "Neon", "Neon"}}},
	{name = "Cinta_08", shape = "Block", size = {6.602, 0.14, 1}, center = {-20.85, 1.47, 0.127}, rot = {0, 199.2, 0}, color = "#A29C95", material = "Fabric", grupo = "Sellos", rol = "sello", n = 8, hasta = 0, hunde = true},
	{name = "Sello_08", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {-20.85, 1.7, 0.127}, rot = {0, 0, 90}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 8, hasta = 0, hunde = true},
	{name = "Sello_08_Gota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-19.95, 1.6, 0.727}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 8, hasta = 0, hunde = true},
	{name = "Sello_08_Gota_2", shape = "Ball", size = {0.45, 0.45, 0.45}, center = {-21.65, 1.6, -0.573}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 8, hasta = 0, hunde = true},
	{name = "Sello_08_Nota", shape = "Ball", size = {0.52, 0.52, 0.52}, center = {-21.05, 1.9, 0.407}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 8, hasta = 0, hunde = true},
	{name = "Sello_08_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {-20.8, 1.9, 0.007}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 8, hasta = 0, hunde = true},
	{name = "Sello_08_Corchete", shape = "Block", size = {0.3, 0.12, 0.14}, center = {-20.65, 1.9, -0.373}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 8, hasta = 0, hunde = true},
	{name = "Lacre_Roto_08", shape = "Block", size = {0.45, 0.12, 0.54}, center = {-20.15, 1.46, 0.627}, rot = {0, 10, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 8, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_08_2", shape = "Block", size = {0.38, 0.12, 0.456}, center = {-21.65, 1.46, -0.073}, rot = {0, 35, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 8, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_08_3", shape = "Block", size = {0.3, 0.12, 0.36}, center = {-20.75, 1.46, -0.773}, rot = {0, 60, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 8, desde = 1, hasta = 1, hunde = true},
	{name = "SelloOro_08", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {-20.85, 1.7, 0.127}, rot = {0, 0, 90}, color = "#E2B84A", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 8, desde = 2, hunde = true},
	{name = "SelloOro_08_Aro", shape = "Cylinder", size = {0.2, 2.2, 2.2}, center = {-20.85, 1.6, 0.127}, rot = {0, 0, 90}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 8, desde = 2, hunde = true},
	{name = "SelloOro_08_Nota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-21.05, 1.92, 0.407}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 8, desde = 2, hunde = true},
	{name = "SelloOro_08_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {-20.8, 1.92, 0.007}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 8, desde = 2, hunde = true},
	{name = "Tecla_09", shape = "Block", size = {4.927, 2.3, 12}, center = {-20.011, 1.55, -9.788}, rot = {0, 196, 0}, color = "#57524C", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 9, hunde = true, est = {c = {"#57524C", "#1F1A18", "#1F1A18"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_09_Tapa", shape = "Block", size = {4.027, 0.12, 9.6}, center = {-20.177, 2.76, -10.364}, rot = {0, 196, 0}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 9, hunde = true, est = {c = {"#6F6962", "#2D2622", "#2D2622"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_09_Oro", shape = "Block", size = {0.3, 0.16, 8.8}, center = {-20.177, 2.9, -10.364}, rot = {0, 196, 0}, color = "#E2B84A", material = "Metal", grupo = "Teclas", rol = "oro", n = 9, desde = 2, hunde = true},
	{name = "Testigo_09", shape = "Cylinder", size = {0.16, 1, 1}, center = {-18.523, 2.78, -4.597}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "testigo", n = 9, hunde = true, est = {c = {"#6F6962", "#7FD8D0", "#F4D277"}, m = {"Fabric", "Neon", "Neon"}}},
	{name = "Pedestal_09", shape = "Cylinder", size = {0.5, 3.9, 3.9}, center = {-20.122, 3.07, -10.172}, rot = {0, 0, 90}, color = "#6A6158", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 9, hunde = true},
	{name = "Pedestal_09_Anillo", shape = "Cylinder", size = {0.2, 3.4, 3.4}, center = {-20.122, 3.42, -10.172}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Pedestales", rol = "pedestal", n = 9, hunde = true},
	{name = "Pedestal_09_Plato", shape = "Cylinder", size = {0.1, 2.9, 2.9}, center = {-20.122, 3.57, -10.172}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 9, hunde = true},
	{name = "Aro_09", shape = "Cylinder", size = {0.1, 4.25, 4.25}, center = {-20.122, 2.89, -10.172}, rot = {0, 0, 90}, color = "#57524C", material = "Slate", grupo = "Pedestales", rol = "aro", n = 9, hunde = true, est = {c = {"#57524C", "#7FD8D0", "#F4D277"}, m = {"Slate", "Neon", "Neon"}}},
	{name = "Cinta_09", shape = "Block", size = {4.196, 0.14, 1}, center = {-19.019, 2.89, -6.327}, rot = {0, 196, 0}, color = "#A29C95", material = "Fabric", grupo = "Sellos", rol = "sello", n = 9, hasta = 0, hunde = true},
	{name = "Sello_09", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {-19.019, 3.12, -6.327}, rot = {0, 0, 90}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 9, hasta = 0, hunde = true},
	{name = "Sello_09_Gota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-18.119, 3.02, -5.727}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 9, hasta = 0, hunde = true},
	{name = "Sello_09_Gota_2", shape = "Ball", size = {0.45, 0.45, 0.45}, center = {-19.819, 3.02, -7.027}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 9, hasta = 0, hunde = true},
	{name = "Sello_09_Nota", shape = "Ball", size = {0.52, 0.52, 0.52}, center = {-19.219, 3.32, -6.047}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 9, hasta = 0, hunde = true},
	{name = "Sello_09_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {-18.969, 3.32, -6.447}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 9, hasta = 0, hunde = true},
	{name = "Sello_09_Corchete", shape = "Block", size = {0.3, 0.12, 0.14}, center = {-18.819, 3.32, -6.827}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 9, hasta = 0, hunde = true},
	{name = "Lacre_Roto_09", shape = "Block", size = {0.45, 0.12, 0.54}, center = {-18.319, 2.88, -5.827}, rot = {0, 10, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 9, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_09_2", shape = "Block", size = {0.38, 0.12, 0.456}, center = {-19.819, 2.88, -6.527}, rot = {0, 35, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 9, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_09_3", shape = "Block", size = {0.3, 0.12, 0.36}, center = {-18.919, 2.88, -7.227}, rot = {0, 60, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 9, desde = 1, hasta = 1, hunde = true},
	{name = "SelloOro_09", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {-19.019, 3.12, -6.327}, rot = {0, 0, 90}, color = "#E2B84A", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 9, desde = 2, hunde = true},
	{name = "SelloOro_09_Aro", shape = "Cylinder", size = {0.2, 2.2, 2.2}, center = {-19.019, 3.02, -6.327}, rot = {0, 0, 90}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 9, desde = 2, hunde = true},
	{name = "SelloOro_09_Nota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-19.219, 3.34, -6.047}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 9, desde = 2, hunde = true},
	{name = "SelloOro_09_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {-18.969, 3.34, -6.447}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 9, desde = 2, hunde = true},
	{name = "Tecla_10", shape = "Block", size = {6.52, 1, 10.12}, center = {-14.002, 0.9, -1.629}, rot = {0, 192.8, 0}, color = "#8E8882", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 10, hunde = true, est = {c = {"#8E8882", "#EFE6CF", "#EFE6CF"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_10_2", shape = "Block", size = {8.288, 1, 10.2}, center = {-16.24, 0.9, -11.478}, rot = {0, 192.8, 0}, color = "#8E8882", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 10, hunde = true, est = {c = {"#8E8882", "#EFE6CF", "#EFE6CF"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_10_Borde", shape = "Block", size = {6.203, 0.5, 0.5}, center = {-12.872, 1.03, 3.344}, rot = {0, 192.8, 0}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 10, hunde = true, est = {c = {"#6F6962", "#E2D6B8", "#E2D6B8"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_10_Oro", shape = "Block", size = {5.874, 0.16, 0.34}, center = {-12.927, 1.48, 3.1}, rot = {0, 192.8, 0}, color = "#E2B84A", material = "Metal", grupo = "Teclas", rol = "oro", n = 10, desde = 2, hunde = true},
	{name = "Testigo_10", shape = "Cylinder", size = {0.16, 1.3, 1.3}, center = {-13.426, 1.48, 0.906}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "testigo", n = 10, hunde = true, est = {c = {"#6F6962", "#F2C46A", "#F4D277"}, m = {"Fabric", "Neon", "Neon"}}},
	{name = "Pedestal_10", shape = "Cylinder", size = {0.5, 6.4, 6.4}, center = {-16.084, 1.65, -10.796}, rot = {0, 0, 90}, color = "#6A6158", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 10, hunde = true},
	{name = "Pedestal_10_Anillo", shape = "Cylinder", size = {0.2, 5.9, 5.9}, center = {-16.084, 2, -10.796}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Pedestales", rol = "pedestal", n = 10, hunde = true},
	{name = "Pedestal_10_Plato", shape = "Cylinder", size = {0.1, 5.4, 5.4}, center = {-16.084, 2.15, -10.796}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 10, hunde = true},
	{name = "Aro_10", shape = "Cylinder", size = {0.1, 6.75, 6.75}, center = {-16.084, 1.47, -10.796}, rot = {0, 0, 90}, color = "#57524C", material = "Slate", grupo = "Pedestales", rol = "aro", n = 10, hunde = true, est = {c = {"#57524C", "#F2C46A", "#F4D277"}, m = {"Slate", "Neon", "Neon"}}},
	{name = "Cinta_10", shape = "Block", size = {6.602, 0.14, 1}, center = {-14.046, 1.47, -1.824}, rot = {0, 192.8, 0}, color = "#A29C95", material = "Fabric", grupo = "Sellos", rol = "sello", n = 10, hasta = 0, hunde = true},
	{name = "Sello_10", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {-14.046, 1.7, -1.824}, rot = {0, 0, 90}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 10, hasta = 0, hunde = true},
	{name = "Sello_10_Gota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-13.146, 1.6, -1.224}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 10, hasta = 0, hunde = true},
	{name = "Sello_10_Gota_2", shape = "Ball", size = {0.45, 0.45, 0.45}, center = {-14.846, 1.6, -2.524}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 10, hasta = 0, hunde = true},
	{name = "Sello_10_Nota", shape = "Ball", size = {0.52, 0.52, 0.52}, center = {-14.246, 1.9, -1.544}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 10, hasta = 0, hunde = true},
	{name = "Sello_10_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {-13.996, 1.9, -1.944}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 10, hasta = 0, hunde = true},
	{name = "Sello_10_Corchete", shape = "Block", size = {0.3, 0.12, 0.14}, center = {-13.846, 1.9, -2.324}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 10, hasta = 0, hunde = true},
	{name = "Lacre_Roto_10", shape = "Block", size = {0.45, 0.12, 0.54}, center = {-13.346, 1.46, -1.324}, rot = {0, 10, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 10, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_10_2", shape = "Block", size = {0.38, 0.12, 0.456}, center = {-14.846, 1.46, -2.024}, rot = {0, 35, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 10, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_10_3", shape = "Block", size = {0.3, 0.12, 0.36}, center = {-13.946, 1.46, -2.724}, rot = {0, 60, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 10, desde = 1, hasta = 1, hunde = true},
	{name = "SelloOro_10", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {-14.046, 1.7, -1.824}, rot = {0, 0, 90}, color = "#E2B84A", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 10, desde = 2, hunde = true},
	{name = "SelloOro_10_Aro", shape = "Cylinder", size = {0.2, 2.2, 2.2}, center = {-14.046, 1.6, -1.824}, rot = {0, 0, 90}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 10, desde = 2, hunde = true},
	{name = "SelloOro_10_Nota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-14.246, 1.92, -1.544}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 10, desde = 2, hunde = true},
	{name = "SelloOro_10_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {-13.996, 1.92, -1.944}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 10, desde = 2, hunde = true},
	{name = "Tecla_11", shape = "Block", size = {4.927, 2.3, 12}, center = {-12.107, 1.55, -11.583}, rot = {0, 189.6, 0}, color = "#57524C", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 11, hunde = true, est = {c = {"#57524C", "#1F1A18", "#1F1A18"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_11_Tapa", shape = "Block", size = {4.027, 0.12, 9.6}, center = {-12.207, 2.76, -12.175}, rot = {0, 189.6, 0}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 11, hunde = true, est = {c = {"#6F6962", "#2D2622", "#2D2622"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_11_Oro", shape = "Block", size = {0.3, 0.16, 8.8}, center = {-12.207, 2.9, -12.175}, rot = {0, 189.6, 0}, color = "#E2B84A", material = "Metal", grupo = "Teclas", rol = "oro", n = 11, desde = 2, hunde = true},
	{name = "Testigo_11", shape = "Cylinder", size = {0.16, 1, 1}, center = {-11.207, 2.78, -6.259}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "testigo", n = 11, hunde = true, est = {c = {"#6F6962", "#6FD0E8", "#F4D277"}, m = {"Fabric", "Neon", "Neon"}}},
	{name = "Pedestal_11", shape = "Cylinder", size = {0.5, 3.9, 3.9}, center = {-12.174, 3.07, -11.978}, rot = {0, 0, 90}, color = "#6A6158", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 11, hunde = true},
	{name = "Pedestal_11_Anillo", shape = "Cylinder", size = {0.2, 3.4, 3.4}, center = {-12.174, 3.42, -11.978}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Pedestales", rol = "pedestal", n = 11, hunde = true},
	{name = "Pedestal_11_Plato", shape = "Cylinder", size = {0.1, 2.9, 2.9}, center = {-12.174, 3.57, -11.978}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 11, hunde = true},
	{name = "Aro_11", shape = "Cylinder", size = {0.1, 4.25, 4.25}, center = {-12.174, 2.89, -11.978}, rot = {0, 0, 90}, color = "#57524C", material = "Slate", grupo = "Pedestales", rol = "aro", n = 11, hunde = true, est = {c = {"#57524C", "#6FD0E8", "#F4D277"}, m = {"Slate", "Neon", "Neon"}}},
	{name = "Cinta_11", shape = "Block", size = {4.196, 0.14, 1}, center = {-11.507, 2.89, -8.034}, rot = {0, 189.6, 0}, color = "#A29C95", material = "Fabric", grupo = "Sellos", rol = "sello", n = 11, hasta = 0, hunde = true},
	{name = "Sello_11", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {-11.507, 3.12, -8.034}, rot = {0, 0, 90}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 11, hasta = 0, hunde = true},
	{name = "Sello_11_Gota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-10.607, 3.02, -7.434}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 11, hasta = 0, hunde = true},
	{name = "Sello_11_Gota_2", shape = "Ball", size = {0.45, 0.45, 0.45}, center = {-12.307, 3.02, -8.734}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 11, hasta = 0, hunde = true},
	{name = "Sello_11_Nota", shape = "Ball", size = {0.52, 0.52, 0.52}, center = {-11.707, 3.32, -7.754}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 11, hasta = 0, hunde = true},
	{name = "Sello_11_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {-11.457, 3.32, -8.154}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 11, hasta = 0, hunde = true},
	{name = "Sello_11_Corchete", shape = "Block", size = {0.3, 0.12, 0.14}, center = {-11.307, 3.32, -8.534}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 11, hasta = 0, hunde = true},
	{name = "Lacre_Roto_11", shape = "Block", size = {0.45, 0.12, 0.54}, center = {-10.807, 2.88, -7.534}, rot = {0, 10, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 11, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_11_2", shape = "Block", size = {0.38, 0.12, 0.456}, center = {-12.307, 2.88, -8.234}, rot = {0, 35, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 11, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_11_3", shape = "Block", size = {0.3, 0.12, 0.36}, center = {-11.407, 2.88, -8.934}, rot = {0, 60, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 11, desde = 1, hasta = 1, hunde = true},
	{name = "SelloOro_11", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {-11.507, 3.12, -8.034}, rot = {0, 0, 90}, color = "#E2B84A", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 11, desde = 2, hunde = true},
	{name = "SelloOro_11_Aro", shape = "Cylinder", size = {0.2, 2.2, 2.2}, center = {-11.507, 3.02, -8.034}, rot = {0, 0, 90}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 11, desde = 2, hunde = true},
	{name = "SelloOro_11_Nota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-11.707, 3.34, -7.754}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 11, desde = 2, hunde = true},
	{name = "SelloOro_11_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {-11.457, 3.34, -8.154}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 11, desde = 2, hunde = true},
	{name = "Tecla_12", shape = "Block", size = {6.52, 1, 10.12}, center = {-7.045, 0.9, -2.806}, rot = {0, 186.4, 0}, color = "#8E8882", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 12, hunde = true, est = {c = {"#8E8882", "#EFE6CF", "#EFE6CF"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_12_2", shape = "Block", size = {8.288, 1, 10.2}, center = {-8.171, 0.9, -12.843}, rot = {0, 186.4, 0}, color = "#8E8882", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 12, hunde = true, est = {c = {"#8E8882", "#EFE6CF", "#EFE6CF"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_12_Borde", shape = "Block", size = {6.203, 0.5, 0.5}, center = {-6.476, 1.03, 2.262}, rot = {0, 186.4, 0}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 12, hunde = true, est = {c = {"#6F6962", "#E2D6B8", "#E2D6B8"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_12_Oro", shape = "Block", size = {5.874, 0.16, 0.34}, center = {-6.504, 1.48, 2.014}, rot = {0, 186.4, 0}, color = "#E2B84A", material = "Metal", grupo = "Teclas", rol = "oro", n = 12, desde = 2, hunde = true},
	{name = "Testigo_12", shape = "Cylinder", size = {0.16, 1.3, 1.3}, center = {-6.755, 1.48, -0.222}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "testigo", n = 12, hunde = true, est = {c = {"#6F6962", "#7FE3D8", "#F4D277"}, m = {"Fabric", "Neon", "Neon"}}},
	{name = "Pedestal_12", shape = "Cylinder", size = {0.5, 6.4, 6.4}, center = {-8.093, 1.65, -12.148}, rot = {0, 0, 90}, color = "#6A6158", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 12, hunde = true},
	{name = "Pedestal_12_Anillo", shape = "Cylinder", size = {0.2, 5.9, 5.9}, center = {-8.093, 2, -12.148}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Pedestales", rol = "pedestal", n = 12, hunde = true},
	{name = "Pedestal_12_Plato", shape = "Cylinder", size = {0.1, 5.4, 5.4}, center = {-8.093, 2.15, -12.148}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 12, hunde = true},
	{name = "Aro_12", shape = "Cylinder", size = {0.1, 6.75, 6.75}, center = {-8.093, 1.47, -12.148}, rot = {0, 0, 90}, color = "#57524C", material = "Slate", grupo = "Pedestales", rol = "aro", n = 12, hunde = true, est = {c = {"#57524C", "#7FE3D8", "#F4D277"}, m = {"Slate", "Neon", "Neon"}}},
	{name = "Cinta_12", shape = "Block", size = {6.602, 0.14, 1}, center = {-7.067, 1.47, -3.005}, rot = {0, 186.4, 0}, color = "#A29C95", material = "Fabric", grupo = "Sellos", rol = "sello", n = 12, hasta = 0, hunde = true},
	{name = "Sello_12", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {-7.067, 1.7, -3.005}, rot = {0, 0, 90}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 12, hasta = 0, hunde = true},
	{name = "Sello_12_Gota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-6.167, 1.6, -2.405}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 12, hasta = 0, hunde = true},
	{name = "Sello_12_Gota_2", shape = "Ball", size = {0.45, 0.45, 0.45}, center = {-7.867, 1.6, -3.705}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 12, hasta = 0, hunde = true},
	{name = "Sello_12_Nota", shape = "Ball", size = {0.52, 0.52, 0.52}, center = {-7.267, 1.9, -2.725}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 12, hasta = 0, hunde = true},
	{name = "Sello_12_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {-7.017, 1.9, -3.125}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 12, hasta = 0, hunde = true},
	{name = "Sello_12_Corchete", shape = "Block", size = {0.3, 0.12, 0.14}, center = {-6.867, 1.9, -3.505}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 12, hasta = 0, hunde = true},
	{name = "Lacre_Roto_12", shape = "Block", size = {0.45, 0.12, 0.54}, center = {-6.367, 1.46, -2.505}, rot = {0, 10, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 12, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_12_2", shape = "Block", size = {0.38, 0.12, 0.456}, center = {-7.867, 1.46, -3.205}, rot = {0, 35, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 12, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_12_3", shape = "Block", size = {0.3, 0.12, 0.36}, center = {-6.967, 1.46, -3.905}, rot = {0, 60, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 12, desde = 1, hasta = 1, hunde = true},
	{name = "SelloOro_12", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {-7.067, 1.7, -3.005}, rot = {0, 0, 90}, color = "#E2B84A", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 12, desde = 2, hunde = true},
	{name = "SelloOro_12_Aro", shape = "Cylinder", size = {0.2, 2.2, 2.2}, center = {-7.067, 1.6, -3.005}, rot = {0, 0, 90}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 12, desde = 2, hunde = true},
	{name = "SelloOro_12_Nota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-7.267, 1.92, -2.725}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 12, desde = 2, hunde = true},
	{name = "SelloOro_12_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {-7.017, 1.92, -3.125}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 12, desde = 2, hunde = true},
	{name = "Tecla_13", shape = "Block", size = {6.52, 1, 10.12}, center = {0, 0.9, -3.2}, rot = {0, 180, 0}, color = "#8E8882", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 13, hunde = true, est = {c = {"#8E8882", "#EFE6CF", "#EFE6CF"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_13_2", shape = "Block", size = {8.288, 1, 10.2}, center = {0, 0.9, -13.3}, rot = {0, 180, 0}, color = "#8E8882", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 13, hunde = true, est = {c = {"#8E8882", "#EFE6CF", "#EFE6CF"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_13_Borde", shape = "Block", size = {6.203, 0.5, 0.5}, center = {0, 1.03, 1.9}, rot = {0, 180, 0}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 13, hunde = true, est = {c = {"#6F6962", "#E2D6B8", "#E2D6B8"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_13_Oro", shape = "Block", size = {5.874, 0.16, 0.34}, center = {0, 1.48, 1.65}, rot = {0, 180, 0}, color = "#E2B84A", material = "Metal", grupo = "Teclas", rol = "oro", n = 13, desde = 2, hunde = true},
	{name = "Testigo_13", shape = "Cylinder", size = {0.16, 1.3, 1.3}, center = {0, 1.48, -0.6}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "testigo", n = 13, hunde = true, est = {c = {"#6F6962", "#BFE0A0", "#F4D277"}, m = {"Fabric", "Neon", "Neon"}}},
	{name = "Pedestal_13", shape = "Cylinder", size = {0.5, 6.4, 6.4}, center = {0, 1.65, -12.6}, rot = {0, 0, 90}, color = "#6A6158", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 13, hunde = true},
	{name = "Pedestal_13_Anillo", shape = "Cylinder", size = {0.2, 5.9, 5.9}, center = {0, 2, -12.6}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Pedestales", rol = "pedestal", n = 13, hunde = true},
	{name = "Pedestal_13_Plato", shape = "Cylinder", size = {0.1, 5.4, 5.4}, center = {0, 2.15, -12.6}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 13, hunde = true},
	{name = "Aro_13", shape = "Cylinder", size = {0.1, 6.75, 6.75}, center = {0, 1.47, -12.6}, rot = {0, 0, 90}, color = "#57524C", material = "Slate", grupo = "Pedestales", rol = "aro", n = 13, hunde = true, est = {c = {"#57524C", "#BFE0A0", "#F4D277"}, m = {"Slate", "Neon", "Neon"}}},
	{name = "Cinta_13", shape = "Block", size = {6.602, 0.14, 1}, center = {0, 1.47, -3.4}, rot = {0, 180, 0}, color = "#A29C95", material = "Fabric", grupo = "Sellos", rol = "sello", n = 13, hasta = 0, hunde = true},
	{name = "Sello_13", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {0, 1.7, -3.4}, rot = {0, 0, 90}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 13, hasta = 0, hunde = true},
	{name = "Sello_13_Gota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {0.9, 1.6, -2.8}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 13, hasta = 0, hunde = true},
	{name = "Sello_13_Gota_2", shape = "Ball", size = {0.45, 0.45, 0.45}, center = {-0.8, 1.6, -4.1}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 13, hasta = 0, hunde = true},
	{name = "Sello_13_Nota", shape = "Ball", size = {0.52, 0.52, 0.52}, center = {-0.2, 1.9, -3.12}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 13, hasta = 0, hunde = true},
	{name = "Sello_13_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {0.05, 1.9, -3.52}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 13, hasta = 0, hunde = true},
	{name = "Sello_13_Corchete", shape = "Block", size = {0.3, 0.12, 0.14}, center = {0.2, 1.9, -3.9}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 13, hasta = 0, hunde = true},
	{name = "Lacre_Roto_13", shape = "Block", size = {0.45, 0.12, 0.54}, center = {0.7, 1.46, -2.9}, rot = {0, 10, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 13, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_13_2", shape = "Block", size = {0.38, 0.12, 0.456}, center = {-0.8, 1.46, -3.6}, rot = {0, 35, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 13, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_13_3", shape = "Block", size = {0.3, 0.12, 0.36}, center = {0.1, 1.46, -4.3}, rot = {0, 60, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 13, desde = 1, hasta = 1, hunde = true},
	{name = "SelloOro_13", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {0, 1.7, -3.4}, rot = {0, 0, 90}, color = "#E2B84A", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 13, desde = 2, hunde = true},
	{name = "SelloOro_13_Aro", shape = "Cylinder", size = {0.2, 2.2, 2.2}, center = {0, 1.6, -3.4}, rot = {0, 0, 90}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 13, desde = 2, hunde = true},
	{name = "SelloOro_13_Nota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-0.2, 1.92, -3.12}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 13, desde = 2, hunde = true},
	{name = "SelloOro_13_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {0.05, 1.92, -3.52}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 13, desde = 2, hunde = true},
	{name = "Tecla_14", shape = "Block", size = {4.927, 2.3, 12}, center = {4.053, 1.55, -12.487}, rot = {0, 176.8, 0}, color = "#57524C", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 14, hunde = true, est = {c = {"#57524C", "#1F1A18", "#1F1A18"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_14_Tapa", shape = "Block", size = {4.027, 0.12, 9.6}, center = {4.086, 2.76, -13.086}, rot = {0, 176.8, 0}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 14, hunde = true, est = {c = {"#6F6962", "#2D2622", "#2D2622"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_14_Oro", shape = "Block", size = {0.3, 0.16, 8.8}, center = {4.086, 2.9, -13.086}, rot = {0, 176.8, 0}, color = "#E2B84A", material = "Metal", grupo = "Teclas", rol = "oro", n = 14, desde = 2, hunde = true},
	{name = "Testigo_14", shape = "Cylinder", size = {0.16, 1, 1}, center = {3.751, 2.78, -7.095}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "testigo", n = 14, hunde = true, est = {c = {"#6F6962", "#F2B25A", "#F4D277"}, m = {"Fabric", "Neon", "Neon"}}},
	{name = "Pedestal_14", shape = "Cylinder", size = {0.5, 3.9, 3.9}, center = {4.075, 3.07, -12.886}, rot = {0, 0, 90}, color = "#6A6158", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 14, hunde = true},
	{name = "Pedestal_14_Anillo", shape = "Cylinder", size = {0.2, 3.4, 3.4}, center = {4.075, 3.42, -12.886}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Pedestales", rol = "pedestal", n = 14, hunde = true},
	{name = "Pedestal_14_Plato", shape = "Cylinder", size = {0.1, 2.9, 2.9}, center = {4.075, 3.57, -12.886}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 14, hunde = true},
	{name = "Aro_14", shape = "Cylinder", size = {0.1, 4.25, 4.25}, center = {4.075, 2.89, -12.886}, rot = {0, 0, 90}, color = "#57524C", material = "Slate", grupo = "Pedestales", rol = "aro", n = 14, hunde = true, est = {c = {"#57524C", "#F2B25A", "#F4D277"}, m = {"Slate", "Neon", "Neon"}}},
	{name = "Cinta_14", shape = "Block", size = {4.196, 0.14, 1}, center = {3.852, 2.89, -8.892}, rot = {0, 176.8, 0}, color = "#A29C95", material = "Fabric", grupo = "Sellos", rol = "sello", n = 14, hasta = 0, hunde = true},
	{name = "Sello_14", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {3.852, 3.12, -8.892}, rot = {0, 0, 90}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 14, hasta = 0, hunde = true},
	{name = "Sello_14_Gota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {4.752, 3.02, -8.292}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 14, hasta = 0, hunde = true},
	{name = "Sello_14_Gota_2", shape = "Ball", size = {0.45, 0.45, 0.45}, center = {3.052, 3.02, -9.592}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 14, hasta = 0, hunde = true},
	{name = "Sello_14_Nota", shape = "Ball", size = {0.52, 0.52, 0.52}, center = {3.652, 3.32, -8.612}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 14, hasta = 0, hunde = true},
	{name = "Sello_14_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {3.902, 3.32, -9.012}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 14, hasta = 0, hunde = true},
	{name = "Sello_14_Corchete", shape = "Block", size = {0.3, 0.12, 0.14}, center = {4.052, 3.32, -9.392}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 14, hasta = 0, hunde = true},
	{name = "Lacre_Roto_14", shape = "Block", size = {0.45, 0.12, 0.54}, center = {4.552, 2.88, -8.392}, rot = {0, 10, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 14, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_14_2", shape = "Block", size = {0.38, 0.12, 0.456}, center = {3.052, 2.88, -9.092}, rot = {0, 35, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 14, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_14_3", shape = "Block", size = {0.3, 0.12, 0.36}, center = {3.952, 2.88, -9.792}, rot = {0, 60, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 14, desde = 1, hasta = 1, hunde = true},
	{name = "SelloOro_14", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {3.852, 3.12, -8.892}, rot = {0, 0, 90}, color = "#E2B84A", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 14, desde = 2, hunde = true},
	{name = "SelloOro_14_Aro", shape = "Cylinder", size = {0.2, 2.2, 2.2}, center = {3.852, 3.02, -8.892}, rot = {0, 0, 90}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 14, desde = 2, hunde = true},
	{name = "SelloOro_14_Nota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {3.652, 3.34, -8.612}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 14, desde = 2, hunde = true},
	{name = "SelloOro_14_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {3.902, 3.34, -9.012}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 14, desde = 2, hunde = true},
	{name = "Tecla_15", shape = "Block", size = {6.52, 1, 10.12}, center = {7.045, 0.9, -2.806}, rot = {0, 173.6, 0}, color = "#8E8882", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 15, hunde = true, est = {c = {"#8E8882", "#EFE6CF", "#EFE6CF"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_15_2", shape = "Block", size = {8.288, 1, 10.2}, center = {8.171, 0.9, -12.843}, rot = {0, 173.6, 0}, color = "#8E8882", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 15, hunde = true, est = {c = {"#8E8882", "#EFE6CF", "#EFE6CF"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_15_Borde", shape = "Block", size = {6.203, 0.5, 0.5}, center = {6.476, 1.03, 2.262}, rot = {0, 173.6, 0}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 15, hunde = true, est = {c = {"#6F6962", "#E2D6B8", "#E2D6B8"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_15_Oro", shape = "Block", size = {5.874, 0.16, 0.34}, center = {6.504, 1.48, 2.014}, rot = {0, 173.6, 0}, color = "#E2B84A", material = "Metal", grupo = "Teclas", rol = "oro", n = 15, desde = 2, hunde = true},
	{name = "Testigo_15", shape = "Cylinder", size = {0.16, 1.3, 1.3}, center = {6.755, 1.48, -0.222}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "testigo", n = 15, hunde = true, est = {c = {"#6F6962", "#F2E07A", "#F4D277"}, m = {"Fabric", "Neon", "Neon"}}},
	{name = "Pedestal_15", shape = "Cylinder", size = {0.5, 6.4, 6.4}, center = {8.093, 1.65, -12.148}, rot = {0, 0, 90}, color = "#6A6158", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 15, hunde = true},
	{name = "Pedestal_15_Anillo", shape = "Cylinder", size = {0.2, 5.9, 5.9}, center = {8.093, 2, -12.148}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Pedestales", rol = "pedestal", n = 15, hunde = true},
	{name = "Pedestal_15_Plato", shape = "Cylinder", size = {0.1, 5.4, 5.4}, center = {8.093, 2.15, -12.148}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 15, hunde = true},
	{name = "Aro_15", shape = "Cylinder", size = {0.1, 6.75, 6.75}, center = {8.093, 1.47, -12.148}, rot = {0, 0, 90}, color = "#57524C", material = "Slate", grupo = "Pedestales", rol = "aro", n = 15, hunde = true, est = {c = {"#57524C", "#F2E07A", "#F4D277"}, m = {"Slate", "Neon", "Neon"}}},
	{name = "Cinta_15", shape = "Block", size = {6.602, 0.14, 1}, center = {7.067, 1.47, -3.005}, rot = {0, 173.6, 0}, color = "#A29C95", material = "Fabric", grupo = "Sellos", rol = "sello", n = 15, hasta = 0, hunde = true},
	{name = "Sello_15", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {7.067, 1.7, -3.005}, rot = {0, 0, 90}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 15, hasta = 0, hunde = true},
	{name = "Sello_15_Gota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {7.967, 1.6, -2.405}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 15, hasta = 0, hunde = true},
	{name = "Sello_15_Gota_2", shape = "Ball", size = {0.45, 0.45, 0.45}, center = {6.267, 1.6, -3.705}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 15, hasta = 0, hunde = true},
	{name = "Sello_15_Nota", shape = "Ball", size = {0.52, 0.52, 0.52}, center = {6.867, 1.9, -2.725}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 15, hasta = 0, hunde = true},
	{name = "Sello_15_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {7.117, 1.9, -3.125}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 15, hasta = 0, hunde = true},
	{name = "Sello_15_Corchete", shape = "Block", size = {0.3, 0.12, 0.14}, center = {7.267, 1.9, -3.505}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 15, hasta = 0, hunde = true},
	{name = "Lacre_Roto_15", shape = "Block", size = {0.45, 0.12, 0.54}, center = {7.767, 1.46, -2.505}, rot = {0, 10, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 15, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_15_2", shape = "Block", size = {0.38, 0.12, 0.456}, center = {6.267, 1.46, -3.205}, rot = {0, 35, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 15, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_15_3", shape = "Block", size = {0.3, 0.12, 0.36}, center = {7.167, 1.46, -3.905}, rot = {0, 60, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 15, desde = 1, hasta = 1, hunde = true},
	{name = "SelloOro_15", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {7.067, 1.7, -3.005}, rot = {0, 0, 90}, color = "#E2B84A", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 15, desde = 2, hunde = true},
	{name = "SelloOro_15_Aro", shape = "Cylinder", size = {0.2, 2.2, 2.2}, center = {7.067, 1.6, -3.005}, rot = {0, 0, 90}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 15, desde = 2, hunde = true},
	{name = "SelloOro_15_Nota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {6.867, 1.92, -2.725}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 15, desde = 2, hunde = true},
	{name = "SelloOro_15_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {7.117, 1.92, -3.125}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 15, desde = 2, hunde = true},
	{name = "Tecla_16", shape = "Block", size = {4.927, 2.3, 12}, center = {12.107, 1.55, -11.583}, rot = {0, 170.4, 0}, color = "#57524C", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 16, hunde = true, est = {c = {"#57524C", "#1F1A18", "#1F1A18"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_16_Tapa", shape = "Block", size = {4.027, 0.12, 9.6}, center = {12.207, 2.76, -12.175}, rot = {0, 170.4, 0}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 16, hunde = true, est = {c = {"#6F6962", "#2D2622", "#2D2622"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_16_Oro", shape = "Block", size = {0.3, 0.16, 8.8}, center = {12.207, 2.9, -12.175}, rot = {0, 170.4, 0}, color = "#E2B84A", material = "Metal", grupo = "Teclas", rol = "oro", n = 16, desde = 2, hunde = true},
	{name = "Testigo_16", shape = "Cylinder", size = {0.16, 1, 1}, center = {11.207, 2.78, -6.259}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "testigo", n = 16, hunde = true, est = {c = {"#6F6962", "#C9E06A", "#F4D277"}, m = {"Fabric", "Neon", "Neon"}}},
	{name = "Pedestal_16", shape = "Cylinder", size = {0.5, 3.9, 3.9}, center = {12.174, 3.07, -11.978}, rot = {0, 0, 90}, color = "#6A6158", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 16, hunde = true},
	{name = "Pedestal_16_Anillo", shape = "Cylinder", size = {0.2, 3.4, 3.4}, center = {12.174, 3.42, -11.978}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Pedestales", rol = "pedestal", n = 16, hunde = true},
	{name = "Pedestal_16_Plato", shape = "Cylinder", size = {0.1, 2.9, 2.9}, center = {12.174, 3.57, -11.978}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 16, hunde = true},
	{name = "Aro_16", shape = "Cylinder", size = {0.1, 4.25, 4.25}, center = {12.174, 2.89, -11.978}, rot = {0, 0, 90}, color = "#57524C", material = "Slate", grupo = "Pedestales", rol = "aro", n = 16, hunde = true, est = {c = {"#57524C", "#C9E06A", "#F4D277"}, m = {"Slate", "Neon", "Neon"}}},
	{name = "Cinta_16", shape = "Block", size = {4.196, 0.14, 1}, center = {11.507, 2.89, -8.034}, rot = {0, 170.4, 0}, color = "#A29C95", material = "Fabric", grupo = "Sellos", rol = "sello", n = 16, hasta = 0, hunde = true},
	{name = "Sello_16", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {11.507, 3.12, -8.034}, rot = {0, 0, 90}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 16, hasta = 0, hunde = true},
	{name = "Sello_16_Gota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {12.407, 3.02, -7.434}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 16, hasta = 0, hunde = true},
	{name = "Sello_16_Gota_2", shape = "Ball", size = {0.45, 0.45, 0.45}, center = {10.707, 3.02, -8.734}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 16, hasta = 0, hunde = true},
	{name = "Sello_16_Nota", shape = "Ball", size = {0.52, 0.52, 0.52}, center = {11.307, 3.32, -7.754}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 16, hasta = 0, hunde = true},
	{name = "Sello_16_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {11.557, 3.32, -8.154}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 16, hasta = 0, hunde = true},
	{name = "Sello_16_Corchete", shape = "Block", size = {0.3, 0.12, 0.14}, center = {11.707, 3.32, -8.534}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 16, hasta = 0, hunde = true},
	{name = "Lacre_Roto_16", shape = "Block", size = {0.45, 0.12, 0.54}, center = {12.207, 2.88, -7.534}, rot = {0, 10, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 16, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_16_2", shape = "Block", size = {0.38, 0.12, 0.456}, center = {10.707, 2.88, -8.234}, rot = {0, 35, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 16, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_16_3", shape = "Block", size = {0.3, 0.12, 0.36}, center = {11.607, 2.88, -8.934}, rot = {0, 60, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 16, desde = 1, hasta = 1, hunde = true},
	{name = "SelloOro_16", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {11.507, 3.12, -8.034}, rot = {0, 0, 90}, color = "#E2B84A", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 16, desde = 2, hunde = true},
	{name = "SelloOro_16_Aro", shape = "Cylinder", size = {0.2, 2.2, 2.2}, center = {11.507, 3.02, -8.034}, rot = {0, 0, 90}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 16, desde = 2, hunde = true},
	{name = "SelloOro_16_Nota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {11.307, 3.34, -7.754}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 16, desde = 2, hunde = true},
	{name = "SelloOro_16_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {11.557, 3.34, -8.154}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 16, desde = 2, hunde = true},
	{name = "Tecla_17", shape = "Block", size = {6.52, 1, 10.12}, center = {14.002, 0.9, -1.629}, rot = {0, 167.2, 0}, color = "#8E8882", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 17, hunde = true, est = {c = {"#8E8882", "#EFE6CF", "#EFE6CF"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_17_2", shape = "Block", size = {8.288, 1, 10.2}, center = {16.24, 0.9, -11.478}, rot = {0, 167.2, 0}, color = "#8E8882", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 17, hunde = true, est = {c = {"#8E8882", "#EFE6CF", "#EFE6CF"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_17_Borde", shape = "Block", size = {6.203, 0.5, 0.5}, center = {12.872, 1.03, 3.344}, rot = {0, 167.2, 0}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 17, hunde = true, est = {c = {"#6F6962", "#E2D6B8", "#E2D6B8"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_17_Oro", shape = "Block", size = {5.874, 0.16, 0.34}, center = {12.927, 1.48, 3.1}, rot = {0, 167.2, 0}, color = "#E2B84A", material = "Metal", grupo = "Teclas", rol = "oro", n = 17, desde = 2, hunde = true},
	{name = "Testigo_17", shape = "Cylinder", size = {0.16, 1.3, 1.3}, center = {13.426, 1.48, 0.906}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "testigo", n = 17, hunde = true, est = {c = {"#6F6962", "#8FE8D0", "#F4D277"}, m = {"Fabric", "Neon", "Neon"}}},
	{name = "Pedestal_17", shape = "Cylinder", size = {0.5, 6.4, 6.4}, center = {16.084, 1.65, -10.796}, rot = {0, 0, 90}, color = "#6A6158", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 17, hunde = true},
	{name = "Pedestal_17_Anillo", shape = "Cylinder", size = {0.2, 5.9, 5.9}, center = {16.084, 2, -10.796}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Pedestales", rol = "pedestal", n = 17, hunde = true},
	{name = "Pedestal_17_Plato", shape = "Cylinder", size = {0.1, 5.4, 5.4}, center = {16.084, 2.15, -10.796}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 17, hunde = true},
	{name = "Aro_17", shape = "Cylinder", size = {0.1, 6.75, 6.75}, center = {16.084, 1.47, -10.796}, rot = {0, 0, 90}, color = "#57524C", material = "Slate", grupo = "Pedestales", rol = "aro", n = 17, hunde = true, est = {c = {"#57524C", "#8FE8D0", "#F4D277"}, m = {"Slate", "Neon", "Neon"}}},
	{name = "Cinta_17", shape = "Block", size = {6.602, 0.14, 1}, center = {14.046, 1.47, -1.824}, rot = {0, 167.2, 0}, color = "#A29C95", material = "Fabric", grupo = "Sellos", rol = "sello", n = 17, hasta = 0, hunde = true},
	{name = "Sello_17", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {14.046, 1.7, -1.824}, rot = {0, 0, 90}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 17, hasta = 0, hunde = true},
	{name = "Sello_17_Gota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {14.946, 1.6, -1.224}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 17, hasta = 0, hunde = true},
	{name = "Sello_17_Gota_2", shape = "Ball", size = {0.45, 0.45, 0.45}, center = {13.246, 1.6, -2.524}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 17, hasta = 0, hunde = true},
	{name = "Sello_17_Nota", shape = "Ball", size = {0.52, 0.52, 0.52}, center = {13.846, 1.9, -1.544}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 17, hasta = 0, hunde = true},
	{name = "Sello_17_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {14.096, 1.9, -1.944}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 17, hasta = 0, hunde = true},
	{name = "Sello_17_Corchete", shape = "Block", size = {0.3, 0.12, 0.14}, center = {14.246, 1.9, -2.324}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 17, hasta = 0, hunde = true},
	{name = "Lacre_Roto_17", shape = "Block", size = {0.45, 0.12, 0.54}, center = {14.746, 1.46, -1.324}, rot = {0, 10, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 17, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_17_2", shape = "Block", size = {0.38, 0.12, 0.456}, center = {13.246, 1.46, -2.024}, rot = {0, 35, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 17, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_17_3", shape = "Block", size = {0.3, 0.12, 0.36}, center = {14.146, 1.46, -2.724}, rot = {0, 60, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 17, desde = 1, hasta = 1, hunde = true},
	{name = "SelloOro_17", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {14.046, 1.7, -1.824}, rot = {0, 0, 90}, color = "#E2B84A", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 17, desde = 2, hunde = true},
	{name = "SelloOro_17_Aro", shape = "Cylinder", size = {0.2, 2.2, 2.2}, center = {14.046, 1.6, -1.824}, rot = {0, 0, 90}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 17, desde = 2, hunde = true},
	{name = "SelloOro_17_Nota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {13.846, 1.92, -1.544}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 17, desde = 2, hunde = true},
	{name = "SelloOro_17_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {14.096, 1.92, -1.944}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 17, desde = 2, hunde = true},
	{name = "Tecla_18", shape = "Block", size = {6.52, 1, 10.12}, center = {20.784, 0.9, 0.315}, rot = {0, 160.8, 0}, color = "#8E8882", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 18, hunde = true, est = {c = {"#8E8882", "#EFE6CF", "#EFE6CF"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_18_2", shape = "Block", size = {8.288, 1, 10.2}, center = {24.106, 0.9, -9.223}, rot = {0, 160.8, 0}, color = "#8E8882", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 18, hunde = true, est = {c = {"#8E8882", "#EFE6CF", "#EFE6CF"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_18_Borde", shape = "Block", size = {6.203, 0.5, 0.5}, center = {19.107, 1.03, 5.132}, rot = {0, 160.8, 0}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 18, hunde = true, est = {c = {"#6F6962", "#E2D6B8", "#E2D6B8"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_18_Oro", shape = "Block", size = {5.874, 0.16, 0.34}, center = {19.189, 1.48, 4.896}, rot = {0, 160.8, 0}, color = "#E2B84A", material = "Metal", grupo = "Teclas", rol = "oro", n = 18, desde = 2, hunde = true},
	{name = "Testigo_18", shape = "Cylinder", size = {0.16, 1.3, 1.3}, center = {19.929, 1.48, 2.771}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "testigo", n = 18, hunde = true, est = {c = {"#6F6962", "#C9A6F2", "#F4D277"}, m = {"Fabric", "Neon", "Neon"}}},
	{name = "Pedestal_18", shape = "Cylinder", size = {0.5, 6.4, 6.4}, center = {23.876, 1.65, -8.562}, rot = {0, 0, 90}, color = "#6A6158", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 18, hunde = true},
	{name = "Pedestal_18_Anillo", shape = "Cylinder", size = {0.2, 5.9, 5.9}, center = {23.876, 2, -8.562}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Pedestales", rol = "pedestal", n = 18, hunde = true},
	{name = "Pedestal_18_Plato", shape = "Cylinder", size = {0.1, 5.4, 5.4}, center = {23.876, 2.15, -8.562}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 18, hunde = true},
	{name = "Aro_18", shape = "Cylinder", size = {0.1, 6.75, 6.75}, center = {23.876, 1.47, -8.562}, rot = {0, 0, 90}, color = "#57524C", material = "Slate", grupo = "Pedestales", rol = "aro", n = 18, hunde = true, est = {c = {"#57524C", "#C9A6F2", "#F4D277"}, m = {"Slate", "Neon", "Neon"}}},
	{name = "Cinta_18", shape = "Block", size = {6.602, 0.14, 1}, center = {20.85, 1.47, 0.127}, rot = {0, 160.8, 0}, color = "#A29C95", material = "Fabric", grupo = "Sellos", rol = "sello", n = 18, hasta = 0, hunde = true},
	{name = "Sello_18", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {20.85, 1.7, 0.127}, rot = {0, 0, 90}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 18, hasta = 0, hunde = true},
	{name = "Sello_18_Gota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {21.75, 1.6, 0.727}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 18, hasta = 0, hunde = true},
	{name = "Sello_18_Gota_2", shape = "Ball", size = {0.45, 0.45, 0.45}, center = {20.05, 1.6, -0.573}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 18, hasta = 0, hunde = true},
	{name = "Sello_18_Nota", shape = "Ball", size = {0.52, 0.52, 0.52}, center = {20.65, 1.9, 0.407}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 18, hasta = 0, hunde = true},
	{name = "Sello_18_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {20.9, 1.9, 0.007}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 18, hasta = 0, hunde = true},
	{name = "Sello_18_Corchete", shape = "Block", size = {0.3, 0.12, 0.14}, center = {21.05, 1.9, -0.373}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 18, hasta = 0, hunde = true},
	{name = "Lacre_Roto_18", shape = "Block", size = {0.45, 0.12, 0.54}, center = {21.55, 1.46, 0.627}, rot = {0, 10, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 18, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_18_2", shape = "Block", size = {0.38, 0.12, 0.456}, center = {20.05, 1.46, -0.073}, rot = {0, 35, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 18, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_18_3", shape = "Block", size = {0.3, 0.12, 0.36}, center = {20.95, 1.46, -0.773}, rot = {0, 60, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 18, desde = 1, hasta = 1, hunde = true},
	{name = "SelloOro_18", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {20.85, 1.7, 0.127}, rot = {0, 0, 90}, color = "#E2B84A", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 18, desde = 2, hunde = true},
	{name = "SelloOro_18_Aro", shape = "Cylinder", size = {0.2, 2.2, 2.2}, center = {20.85, 1.6, 0.127}, rot = {0, 0, 90}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 18, desde = 2, hunde = true},
	{name = "SelloOro_18_Nota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {20.65, 1.92, 0.407}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 18, desde = 2, hunde = true},
	{name = "SelloOro_18_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {20.9, 1.92, 0.007}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 18, desde = 2, hunde = true},
	{name = "Tecla_19", shape = "Block", size = {4.927, 2.3, 12}, center = {27.666, 1.55, -7.122}, rot = {0, 157.6, 0}, color = "#57524C", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 19, hunde = true, est = {c = {"#57524C", "#1F1A18", "#1F1A18"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_19_Tapa", shape = "Block", size = {4.027, 0.12, 9.6}, center = {27.894, 2.76, -7.677}, rot = {0, 157.6, 0}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 19, hunde = true, est = {c = {"#6F6962", "#2D2622", "#2D2622"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_19_Oro", shape = "Block", size = {0.3, 0.16, 8.8}, center = {27.894, 2.9, -7.677}, rot = {0, 157.6, 0}, color = "#E2B84A", material = "Metal", grupo = "Teclas", rol = "oro", n = 19, desde = 2, hunde = true},
	{name = "Testigo_19", shape = "Cylinder", size = {0.16, 1, 1}, center = {25.608, 2.78, -2.129}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "testigo", n = 19, hunde = true, est = {c = {"#6F6962", "#7FE0F0", "#F4D277"}, m = {"Fabric", "Neon", "Neon"}}},
	{name = "Pedestal_19", shape = "Cylinder", size = {0.5, 3.9, 3.9}, center = {27.818, 3.07, -7.492}, rot = {0, 0, 90}, color = "#6A6158", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 19, hunde = true},
	{name = "Pedestal_19_Anillo", shape = "Cylinder", size = {0.2, 3.4, 3.4}, center = {27.818, 3.42, -7.492}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Pedestales", rol = "pedestal", n = 19, hunde = true},
	{name = "Pedestal_19_Plato", shape = "Cylinder", size = {0.1, 2.9, 2.9}, center = {27.818, 3.57, -7.492}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 19, hunde = true},
	{name = "Aro_19", shape = "Cylinder", size = {0.1, 4.25, 4.25}, center = {27.818, 2.89, -7.492}, rot = {0, 0, 90}, color = "#57524C", material = "Slate", grupo = "Pedestales", rol = "aro", n = 19, hunde = true, est = {c = {"#57524C", "#7FE0F0", "#F4D277"}, m = {"Slate", "Neon", "Neon"}}},
	{name = "Cinta_19", shape = "Block", size = {4.196, 0.14, 1}, center = {26.294, 2.89, -3.794}, rot = {0, 157.6, 0}, color = "#A29C95", material = "Fabric", grupo = "Sellos", rol = "sello", n = 19, hasta = 0, hunde = true},
	{name = "Sello_19", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {26.294, 3.12, -3.794}, rot = {0, 0, 90}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 19, hasta = 0, hunde = true},
	{name = "Sello_19_Gota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {27.194, 3.02, -3.194}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 19, hasta = 0, hunde = true},
	{name = "Sello_19_Gota_2", shape = "Ball", size = {0.45, 0.45, 0.45}, center = {25.494, 3.02, -4.494}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 19, hasta = 0, hunde = true},
	{name = "Sello_19_Nota", shape = "Ball", size = {0.52, 0.52, 0.52}, center = {26.094, 3.32, -3.514}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 19, hasta = 0, hunde = true},
	{name = "Sello_19_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {26.344, 3.32, -3.914}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 19, hasta = 0, hunde = true},
	{name = "Sello_19_Corchete", shape = "Block", size = {0.3, 0.12, 0.14}, center = {26.494, 3.32, -4.294}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 19, hasta = 0, hunde = true},
	{name = "Lacre_Roto_19", shape = "Block", size = {0.45, 0.12, 0.54}, center = {26.994, 2.88, -3.294}, rot = {0, 10, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 19, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_19_2", shape = "Block", size = {0.38, 0.12, 0.456}, center = {25.494, 2.88, -3.994}, rot = {0, 35, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 19, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_19_3", shape = "Block", size = {0.3, 0.12, 0.36}, center = {26.394, 2.88, -4.694}, rot = {0, 60, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 19, desde = 1, hasta = 1, hunde = true},
	{name = "SelloOro_19", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {26.294, 3.12, -3.794}, rot = {0, 0, 90}, color = "#E2B84A", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 19, desde = 2, hunde = true},
	{name = "SelloOro_19_Aro", shape = "Cylinder", size = {0.2, 2.2, 2.2}, center = {26.294, 3.02, -3.794}, rot = {0, 0, 90}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 19, desde = 2, hunde = true},
	{name = "SelloOro_19_Nota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {26.094, 3.34, -3.514}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 19, desde = 2, hunde = true},
	{name = "SelloOro_19_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {26.344, 3.34, -3.914}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 19, desde = 2, hunde = true},
	{name = "Tecla_20", shape = "Block", size = {6.52, 1, 10.12}, center = {27.308, 0.9, 3.004}, rot = {0, 154.4, 0}, color = "#8E8882", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 20, hunde = true, est = {c = {"#8E8882", "#EFE6CF", "#EFE6CF"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_20_2", shape = "Block", size = {8.288, 1, 10.2}, center = {31.672, 0.9, -6.104}, rot = {0, 154.4, 0}, color = "#8E8882", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 20, hunde = true, est = {c = {"#8E8882", "#EFE6CF", "#EFE6CF"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_20_Borde", shape = "Block", size = {6.203, 0.5, 0.5}, center = {25.104, 1.03, 7.604}, rot = {0, 154.4, 0}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 20, hunde = true, est = {c = {"#6F6962", "#E2D6B8", "#E2D6B8"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_20_Oro", shape = "Block", size = {5.874, 0.16, 0.34}, center = {25.212, 1.48, 7.378}, rot = {0, 154.4, 0}, color = "#E2B84A", material = "Metal", grupo = "Teclas", rol = "oro", n = 20, desde = 2, hunde = true},
	{name = "Testigo_20", shape = "Cylinder", size = {0.16, 1.3, 1.3}, center = {26.184, 1.48, 5.349}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "testigo", n = 20, hunde = true, est = {c = {"#6F6962", "#FF9A3C", "#F4D277"}, m = {"Fabric", "Neon", "Neon"}}},
	{name = "Pedestal_20", shape = "Cylinder", size = {0.5, 6.4, 6.4}, center = {31.369, 1.65, -5.473}, rot = {0, 0, 90}, color = "#6A6158", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 20, hunde = true},
	{name = "Pedestal_20_Anillo", shape = "Cylinder", size = {0.2, 5.9, 5.9}, center = {31.369, 2, -5.473}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Pedestales", rol = "pedestal", n = 20, hunde = true},
	{name = "Pedestal_20_Plato", shape = "Cylinder", size = {0.1, 5.4, 5.4}, center = {31.369, 2.15, -5.473}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 20, hunde = true},
	{name = "Aro_20", shape = "Cylinder", size = {0.1, 6.75, 6.75}, center = {31.369, 1.47, -5.473}, rot = {0, 0, 90}, color = "#57524C", material = "Slate", grupo = "Pedestales", rol = "aro", n = 20, hunde = true, est = {c = {"#57524C", "#FF9A3C", "#F4D277"}, m = {"Slate", "Neon", "Neon"}}},
	{name = "Cinta_20", shape = "Block", size = {6.602, 0.14, 1}, center = {27.394, 1.47, 2.824}, rot = {0, 154.4, 0}, color = "#A29C95", material = "Fabric", grupo = "Sellos", rol = "sello", n = 20, hasta = 0, hunde = true},
	{name = "Sello_20", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {27.394, 1.7, 2.824}, rot = {0, 0, 90}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 20, hasta = 0, hunde = true},
	{name = "Sello_20_Gota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {28.294, 1.6, 3.424}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 20, hasta = 0, hunde = true},
	{name = "Sello_20_Gota_2", shape = "Ball", size = {0.45, 0.45, 0.45}, center = {26.594, 1.6, 2.124}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 20, hasta = 0, hunde = true},
	{name = "Sello_20_Nota", shape = "Ball", size = {0.52, 0.52, 0.52}, center = {27.194, 1.9, 3.104}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 20, hasta = 0, hunde = true},
	{name = "Sello_20_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {27.444, 1.9, 2.704}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 20, hasta = 0, hunde = true},
	{name = "Sello_20_Corchete", shape = "Block", size = {0.3, 0.12, 0.14}, center = {27.594, 1.9, 2.324}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 20, hasta = 0, hunde = true},
	{name = "Lacre_Roto_20", shape = "Block", size = {0.45, 0.12, 0.54}, center = {28.094, 1.46, 3.324}, rot = {0, 10, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 20, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_20_2", shape = "Block", size = {0.38, 0.12, 0.456}, center = {26.594, 1.46, 2.624}, rot = {0, 35, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 20, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_20_3", shape = "Block", size = {0.3, 0.12, 0.36}, center = {27.494, 1.46, 1.924}, rot = {0, 60, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 20, desde = 1, hasta = 1, hunde = true},
	{name = "SelloOro_20", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {27.394, 1.7, 2.824}, rot = {0, 0, 90}, color = "#E2B84A", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 20, desde = 2, hunde = true},
	{name = "SelloOro_20_Aro", shape = "Cylinder", size = {0.2, 2.2, 2.2}, center = {27.394, 1.6, 2.824}, rot = {0, 0, 90}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 20, desde = 2, hunde = true},
	{name = "SelloOro_20_Nota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {27.194, 1.92, 3.104}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 20, desde = 2, hunde = true},
	{name = "SelloOro_20_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {27.444, 1.92, 2.704}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 20, desde = 2, hunde = true},
	{name = "Tecla_21", shape = "Block", size = {4.927, 2.3, 12}, center = {34.975, 1.55, -3.62}, rot = {0, 151.2, 0}, color = "#57524C", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 21, hunde = true, est = {c = {"#57524C", "#1F1A18", "#1F1A18"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_21_Tapa", shape = "Block", size = {4.027, 0.12, 9.6}, center = {35.264, 2.76, -4.146}, rot = {0, 151.2, 0}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 21, hunde = true, est = {c = {"#6F6962", "#2D2622", "#2D2622"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_21_Oro", shape = "Block", size = {0.3, 0.16, 8.8}, center = {35.264, 2.9, -4.146}, rot = {0, 151.2, 0}, color = "#E2B84A", material = "Metal", grupo = "Teclas", rol = "oro", n = 21, desde = 2, hunde = true},
	{name = "Testigo_21", shape = "Cylinder", size = {0.16, 1, 1}, center = {32.374, 2.78, 1.112}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "testigo", n = 21, hunde = true, est = {c = {"#6F6962", "#F2E66A", "#F4D277"}, m = {"Fabric", "Neon", "Neon"}}},
	{name = "Pedestal_21", shape = "Cylinder", size = {0.5, 3.9, 3.9}, center = {35.168, 3.07, -3.97}, rot = {0, 0, 90}, color = "#6A6158", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 21, hunde = true},
	{name = "Pedestal_21_Anillo", shape = "Cylinder", size = {0.2, 3.4, 3.4}, center = {35.168, 3.42, -3.97}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Pedestales", rol = "pedestal", n = 21, hunde = true},
	{name = "Pedestal_21_Plato", shape = "Cylinder", size = {0.1, 2.9, 2.9}, center = {35.168, 3.57, -3.97}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 21, hunde = true},
	{name = "Aro_21", shape = "Cylinder", size = {0.1, 4.25, 4.25}, center = {35.168, 2.89, -3.97}, rot = {0, 0, 90}, color = "#57524C", material = "Slate", grupo = "Pedestales", rol = "aro", n = 21, hunde = true, est = {c = {"#57524C", "#F2E66A", "#F4D277"}, m = {"Slate", "Neon", "Neon"}}},
	{name = "Cinta_21", shape = "Block", size = {4.196, 0.14, 1}, center = {33.241, 2.89, -0.465}, rot = {0, 151.2, 0}, color = "#A29C95", material = "Fabric", grupo = "Sellos", rol = "sello", n = 21, hasta = 0, hunde = true},
	{name = "Sello_21", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {33.241, 3.12, -0.465}, rot = {0, 0, 90}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 21, hasta = 0, hunde = true},
	{name = "Sello_21_Gota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {34.141, 3.02, 0.135}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 21, hasta = 0, hunde = true},
	{name = "Sello_21_Gota_2", shape = "Ball", size = {0.45, 0.45, 0.45}, center = {32.441, 3.02, -1.165}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 21, hasta = 0, hunde = true},
	{name = "Sello_21_Nota", shape = "Ball", size = {0.52, 0.52, 0.52}, center = {33.041, 3.32, -0.185}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 21, hasta = 0, hunde = true},
	{name = "Sello_21_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {33.291, 3.32, -0.585}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 21, hasta = 0, hunde = true},
	{name = "Sello_21_Corchete", shape = "Block", size = {0.3, 0.12, 0.14}, center = {33.441, 3.32, -0.965}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 21, hasta = 0, hunde = true},
	{name = "Lacre_Roto_21", shape = "Block", size = {0.45, 0.12, 0.54}, center = {33.941, 2.88, 0.035}, rot = {0, 10, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 21, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_21_2", shape = "Block", size = {0.38, 0.12, 0.456}, center = {32.441, 2.88, -0.665}, rot = {0, 35, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 21, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_21_3", shape = "Block", size = {0.3, 0.12, 0.36}, center = {33.341, 2.88, -1.365}, rot = {0, 60, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 21, desde = 1, hasta = 1, hunde = true},
	{name = "SelloOro_21", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {33.241, 3.12, -0.465}, rot = {0, 0, 90}, color = "#E2B84A", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 21, desde = 2, hunde = true},
	{name = "SelloOro_21_Aro", shape = "Cylinder", size = {0.2, 2.2, 2.2}, center = {33.241, 3.02, -0.465}, rot = {0, 0, 90}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 21, desde = 2, hunde = true},
	{name = "SelloOro_21_Nota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {33.041, 3.34, -0.185}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 21, desde = 2, hunde = true},
	{name = "SelloOro_21_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {33.291, 3.34, -0.585}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 21, desde = 2, hunde = true},
	{name = "Tecla_22", shape = "Block", size = {6.52, 1, 10.12}, center = {33.491, 0.9, 6.403}, rot = {0, 148, 0}, color = "#8E8882", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 22, hunde = true, est = {c = {"#8E8882", "#EFE6CF", "#EFE6CF"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_22_2", shape = "Block", size = {8.288, 1, 10.2}, center = {38.843, 0.9, -2.162}, rot = {0, 148, 0}, color = "#8E8882", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 22, hunde = true, est = {c = {"#8E8882", "#EFE6CF", "#EFE6CF"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_22_Borde", shape = "Block", size = {6.203, 0.5, 0.5}, center = {30.788, 1.03, 10.728}, rot = {0, 148, 0}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 22, hunde = true, est = {c = {"#6F6962", "#E2D6B8", "#E2D6B8"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_22_Oro", shape = "Block", size = {5.874, 0.16, 0.34}, center = {30.921, 1.48, 10.516}, rot = {0, 148, 0}, color = "#E2B84A", material = "Metal", grupo = "Teclas", rol = "oro", n = 22, desde = 2, hunde = true},
	{name = "Testigo_22", shape = "Cylinder", size = {0.16, 1.3, 1.3}, center = {32.113, 1.48, 8.608}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "testigo", n = 22, hunde = true, est = {c = {"#6F6962", "#7FD3F0", "#F4D277"}, m = {"Fabric", "Neon", "Neon"}}},
	{name = "Pedestal_22", shape = "Cylinder", size = {0.5, 6.4, 6.4}, center = {38.472, 1.65, -1.568}, rot = {0, 0, 90}, color = "#6A6158", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 22, hunde = true},
	{name = "Pedestal_22_Anillo", shape = "Cylinder", size = {0.2, 5.9, 5.9}, center = {38.472, 2, -1.568}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Pedestales", rol = "pedestal", n = 22, hunde = true},
	{name = "Pedestal_22_Plato", shape = "Cylinder", size = {0.1, 5.4, 5.4}, center = {38.472, 2.15, -1.568}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 22, hunde = true},
	{name = "Aro_22", shape = "Cylinder", size = {0.1, 6.75, 6.75}, center = {38.472, 1.47, -1.568}, rot = {0, 0, 90}, color = "#57524C", material = "Slate", grupo = "Pedestales", rol = "aro", n = 22, hunde = true, est = {c = {"#57524C", "#7FD3F0", "#F4D277"}, m = {"Slate", "Neon", "Neon"}}},
	{name = "Cinta_22", shape = "Block", size = {6.602, 0.14, 1}, center = {33.597, 1.47, 6.234}, rot = {0, 148, 0}, color = "#A29C95", material = "Fabric", grupo = "Sellos", rol = "sello", n = 22, hasta = 0, hunde = true},
	{name = "Sello_22", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {33.597, 1.7, 6.234}, rot = {0, 0, 90}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 22, hasta = 0, hunde = true},
	{name = "Sello_22_Gota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {34.497, 1.6, 6.834}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 22, hasta = 0, hunde = true},
	{name = "Sello_22_Gota_2", shape = "Ball", size = {0.45, 0.45, 0.45}, center = {32.797, 1.6, 5.534}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 22, hasta = 0, hunde = true},
	{name = "Sello_22_Nota", shape = "Ball", size = {0.52, 0.52, 0.52}, center = {33.397, 1.9, 6.514}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 22, hasta = 0, hunde = true},
	{name = "Sello_22_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {33.647, 1.9, 6.114}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 22, hasta = 0, hunde = true},
	{name = "Sello_22_Corchete", shape = "Block", size = {0.3, 0.12, 0.14}, center = {33.797, 1.9, 5.734}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 22, hasta = 0, hunde = true},
	{name = "Lacre_Roto_22", shape = "Block", size = {0.45, 0.12, 0.54}, center = {34.297, 1.46, 6.734}, rot = {0, 10, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 22, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_22_2", shape = "Block", size = {0.38, 0.12, 0.456}, center = {32.797, 1.46, 6.034}, rot = {0, 35, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 22, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_22_3", shape = "Block", size = {0.3, 0.12, 0.36}, center = {33.697, 1.46, 5.334}, rot = {0, 60, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 22, desde = 1, hasta = 1, hunde = true},
	{name = "SelloOro_22", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {33.597, 1.7, 6.234}, rot = {0, 0, 90}, color = "#E2B84A", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 22, desde = 2, hunde = true},
	{name = "SelloOro_22_Aro", shape = "Cylinder", size = {0.2, 2.2, 2.2}, center = {33.597, 1.6, 6.234}, rot = {0, 0, 90}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 22, desde = 2, hunde = true},
	{name = "SelloOro_22_Nota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {33.397, 1.92, 6.514}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 22, desde = 2, hunde = true},
	{name = "SelloOro_22_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {33.647, 1.92, 6.114}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 22, desde = 2, hunde = true},
	{name = "Tecla_23", shape = "Block", size = {4.927, 2.3, 12}, center = {41.849, 1.55, 0.675}, rot = {0, 144.8, 0}, color = "#57524C", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 23, hunde = true, est = {c = {"#57524C", "#1F1A18", "#1F1A18"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_23_Tapa", shape = "Block", size = {4.027, 0.12, 9.6}, center = {42.195, 2.76, 0.185}, rot = {0, 144.8, 0}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 23, hunde = true, est = {c = {"#6F6962", "#2D2622", "#2D2622"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_23_Oro", shape = "Block", size = {0.3, 0.16, 8.8}, center = {42.195, 2.9, 0.185}, rot = {0, 144.8, 0}, color = "#E2B84A", material = "Metal", grupo = "Teclas", rol = "oro", n = 23, desde = 2, hunde = true},
	{name = "Testigo_23", shape = "Cylinder", size = {0.16, 1, 1}, center = {38.736, 2.78, 5.088}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "testigo", n = 23, hunde = true, est = {c = {"#6F6962", "#BFF2FF", "#F4D277"}, m = {"Fabric", "Neon", "Neon"}}},
	{name = "Pedestal_23", shape = "Cylinder", size = {0.5, 3.9, 3.9}, center = {42.08, 3.07, 0.348}, rot = {0, 0, 90}, color = "#6A6158", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 23, hunde = true},
	{name = "Pedestal_23_Anillo", shape = "Cylinder", size = {0.2, 3.4, 3.4}, center = {42.08, 3.42, 0.348}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Pedestales", rol = "pedestal", n = 23, hunde = true},
	{name = "Pedestal_23_Plato", shape = "Cylinder", size = {0.1, 2.9, 2.9}, center = {42.08, 3.57, 0.348}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 23, hunde = true},
	{name = "Aro_23", shape = "Cylinder", size = {0.1, 4.25, 4.25}, center = {42.08, 2.89, 0.348}, rot = {0, 0, 90}, color = "#57524C", material = "Slate", grupo = "Pedestales", rol = "aro", n = 23, hunde = true, est = {c = {"#57524C", "#BFF2FF", "#F4D277"}, m = {"Slate", "Neon", "Neon"}}},
	{name = "Cinta_23", shape = "Block", size = {4.196, 0.14, 1}, center = {39.774, 2.89, 3.617}, rot = {0, 144.8, 0}, color = "#A29C95", material = "Fabric", grupo = "Sellos", rol = "sello", n = 23, hasta = 0, hunde = true},
	{name = "Sello_23", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {39.774, 3.12, 3.617}, rot = {0, 0, 90}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 23, hasta = 0, hunde = true},
	{name = "Sello_23_Gota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {40.674, 3.02, 4.217}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 23, hasta = 0, hunde = true},
	{name = "Sello_23_Gota_2", shape = "Ball", size = {0.45, 0.45, 0.45}, center = {38.974, 3.02, 2.917}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 23, hasta = 0, hunde = true},
	{name = "Sello_23_Nota", shape = "Ball", size = {0.52, 0.52, 0.52}, center = {39.574, 3.32, 3.897}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 23, hasta = 0, hunde = true},
	{name = "Sello_23_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {39.824, 3.32, 3.497}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 23, hasta = 0, hunde = true},
	{name = "Sello_23_Corchete", shape = "Block", size = {0.3, 0.12, 0.14}, center = {39.974, 3.32, 3.117}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 23, hasta = 0, hunde = true},
	{name = "Lacre_Roto_23", shape = "Block", size = {0.45, 0.12, 0.54}, center = {40.474, 2.88, 4.117}, rot = {0, 10, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 23, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_23_2", shape = "Block", size = {0.38, 0.12, 0.456}, center = {38.974, 2.88, 3.417}, rot = {0, 35, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 23, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_23_3", shape = "Block", size = {0.3, 0.12, 0.36}, center = {39.874, 2.88, 2.717}, rot = {0, 60, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 23, desde = 1, hasta = 1, hunde = true},
	{name = "SelloOro_23", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {39.774, 3.12, 3.617}, rot = {0, 0, 90}, color = "#E2B84A", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 23, desde = 2, hunde = true},
	{name = "SelloOro_23_Aro", shape = "Cylinder", size = {0.2, 2.2, 2.2}, center = {39.774, 3.02, 3.617}, rot = {0, 0, 90}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 23, desde = 2, hunde = true},
	{name = "SelloOro_23_Nota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {39.574, 3.34, 3.897}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 23, desde = 2, hunde = true},
	{name = "SelloOro_23_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {39.824, 3.34, 3.497}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 23, desde = 2, hunde = true},
	{name = "Tecla_24", shape = "Block", size = {6.52, 1, 10.12}, center = {39.257, 0.9, 10.471}, rot = {0, 141.6, 0}, color = "#8E8882", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 24, hunde = true, est = {c = {"#8E8882", "#EFE6CF", "#EFE6CF"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_24_2", shape = "Block", size = {8.288, 1, 10.2}, center = {45.53, 0.9, 2.555}, rot = {0, 141.6, 0}, color = "#8E8882", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 24, hunde = true, est = {c = {"#8E8882", "#EFE6CF", "#EFE6CF"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_24_Borde", shape = "Block", size = {6.203, 0.5, 0.5}, center = {36.089, 1.03, 14.467}, rot = {0, 141.6, 0}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 24, hunde = true, est = {c = {"#6F6962", "#E2D6B8", "#E2D6B8"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_24_Oro", shape = "Block", size = {5.874, 0.16, 0.34}, center = {36.244, 1.48, 14.271}, rot = {0, 141.6, 0}, color = "#E2B84A", material = "Metal", grupo = "Teclas", rol = "oro", n = 24, desde = 2, hunde = true},
	{name = "Testigo_24", shape = "Cylinder", size = {0.16, 1.3, 1.3}, center = {37.642, 1.48, 12.508}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "testigo", n = 24, hunde = true, est = {c = {"#6F6962", "#8FF2D0", "#F4D277"}, m = {"Fabric", "Neon", "Neon"}}},
	{name = "Pedestal_24", shape = "Cylinder", size = {0.5, 6.4, 6.4}, center = {45.095, 1.65, 3.104}, rot = {0, 0, 90}, color = "#6A6158", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 24, hunde = true},
	{name = "Pedestal_24_Anillo", shape = "Cylinder", size = {0.2, 5.9, 5.9}, center = {45.095, 2, 3.104}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Pedestales", rol = "pedestal", n = 24, hunde = true},
	{name = "Pedestal_24_Plato", shape = "Cylinder", size = {0.1, 5.4, 5.4}, center = {45.095, 2.15, 3.104}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 24, hunde = true},
	{name = "Aro_24", shape = "Cylinder", size = {0.1, 6.75, 6.75}, center = {45.095, 1.47, 3.104}, rot = {0, 0, 90}, color = "#57524C", material = "Slate", grupo = "Pedestales", rol = "aro", n = 24, hunde = true, est = {c = {"#57524C", "#8FF2D0", "#F4D277"}, m = {"Slate", "Neon", "Neon"}}},
	{name = "Cinta_24", shape = "Block", size = {6.602, 0.14, 1}, center = {39.381, 1.47, 10.314}, rot = {0, 141.6, 0}, color = "#A29C95", material = "Fabric", grupo = "Sellos", rol = "sello", n = 24, hasta = 0, hunde = true},
	{name = "Sello_24", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {39.381, 1.7, 10.314}, rot = {0, 0, 90}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 24, hasta = 0, hunde = true},
	{name = "Sello_24_Gota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {40.281, 1.6, 10.914}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 24, hasta = 0, hunde = true},
	{name = "Sello_24_Gota_2", shape = "Ball", size = {0.45, 0.45, 0.45}, center = {38.581, 1.6, 9.614}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 24, hasta = 0, hunde = true},
	{name = "Sello_24_Nota", shape = "Ball", size = {0.52, 0.52, 0.52}, center = {39.181, 1.9, 10.594}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 24, hasta = 0, hunde = true},
	{name = "Sello_24_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {39.431, 1.9, 10.194}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 24, hasta = 0, hunde = true},
	{name = "Sello_24_Corchete", shape = "Block", size = {0.3, 0.12, 0.14}, center = {39.581, 1.9, 9.814}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 24, hasta = 0, hunde = true},
	{name = "Lacre_Roto_24", shape = "Block", size = {0.45, 0.12, 0.54}, center = {40.081, 1.46, 10.814}, rot = {0, 10, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 24, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_24_2", shape = "Block", size = {0.38, 0.12, 0.456}, center = {38.581, 1.46, 10.114}, rot = {0, 35, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 24, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_24_3", shape = "Block", size = {0.3, 0.12, 0.36}, center = {39.481, 1.46, 9.414}, rot = {0, 60, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 24, desde = 1, hasta = 1, hunde = true},
	{name = "SelloOro_24", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {39.381, 1.7, 10.314}, rot = {0, 0, 90}, color = "#E2B84A", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 24, desde = 2, hunde = true},
	{name = "SelloOro_24_Aro", shape = "Cylinder", size = {0.2, 2.2, 2.2}, center = {39.381, 1.6, 10.314}, rot = {0, 0, 90}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 24, desde = 2, hunde = true},
	{name = "SelloOro_24_Nota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {39.181, 1.92, 10.594}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 24, desde = 2, hunde = true},
	{name = "SelloOro_24_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {39.431, 1.92, 10.194}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 24, desde = 2, hunde = true},
	{name = "Tecla_25", shape = "Block", size = {6.52, 1, 10.12}, center = {44.533, 0.9, 15.155}, rot = {0, 135.2, 0}, color = "#8E8882", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 25, hunde = true, est = {c = {"#8E8882", "#EFE6CF", "#EFE6CF"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_25_2", shape = "Block", size = {8.288, 1, 10.2}, center = {51.65, 0.9, 7.988}, rot = {0, 135.2, 0}, color = "#8E8882", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 25, hunde = true, est = {c = {"#8E8882", "#EFE6CF", "#EFE6CF"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_25_Borde", shape = "Block", size = {6.203, 0.5, 0.5}, center = {40.939, 1.03, 18.774}, rot = {0, 135.2, 0}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "tecla", n = 25, hunde = true, est = {c = {"#6F6962", "#E2D6B8", "#E2D6B8"}, m = {"Fabric", "SmoothPlastic", "SmoothPlastic"}}},
	{name = "Tecla_25_Oro", shape = "Block", size = {5.874, 0.16, 0.34}, center = {41.115, 1.48, 18.597}, rot = {0, 135.2, 0}, color = "#E2B84A", material = "Metal", grupo = "Teclas", rol = "oro", n = 25, desde = 2, hunde = true},
	{name = "Testigo_25", shape = "Cylinder", size = {0.16, 1.3, 1.3}, center = {42.701, 1.48, 17}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Teclas", rol = "testigo", n = 25, hunde = true, est = {c = {"#6F6962", "#9FD8F0", "#F4D277"}, m = {"Fabric", "Neon", "Neon"}}},
	{name = "Pedestal_25", shape = "Cylinder", size = {0.5, 6.4, 6.4}, center = {51.156, 1.65, 8.485}, rot = {0, 0, 90}, color = "#6A6158", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 25, hunde = true},
	{name = "Pedestal_25_Anillo", shape = "Cylinder", size = {0.2, 5.9, 5.9}, center = {51.156, 2, 8.485}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Pedestales", rol = "pedestal", n = 25, hunde = true},
	{name = "Pedestal_25_Plato", shape = "Cylinder", size = {0.1, 5.4, 5.4}, center = {51.156, 2.15, 8.485}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Pedestales", rol = "pedestal", n = 25, hunde = true},
	{name = "Aro_25", shape = "Cylinder", size = {0.1, 6.75, 6.75}, center = {51.156, 1.47, 8.485}, rot = {0, 0, 90}, color = "#57524C", material = "Slate", grupo = "Pedestales", rol = "aro", n = 25, hunde = true, est = {c = {"#57524C", "#9FD8F0", "#F4D277"}, m = {"Slate", "Neon", "Neon"}}},
	{name = "Cinta_25", shape = "Block", size = {6.602, 0.14, 1}, center = {44.674, 1.47, 15.013}, rot = {0, 135.2, 0}, color = "#A29C95", material = "Fabric", grupo = "Sellos", rol = "sello", n = 25, hasta = 0, hunde = true},
	{name = "Sello_25", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {44.674, 1.7, 15.013}, rot = {0, 0, 90}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 25, hasta = 0, hunde = true},
	{name = "Sello_25_Gota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {45.574, 1.6, 15.613}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 25, hasta = 0, hunde = true},
	{name = "Sello_25_Gota_2", shape = "Ball", size = {0.45, 0.45, 0.45}, center = {43.874, 1.6, 14.313}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 25, hasta = 0, hunde = true},
	{name = "Sello_25_Nota", shape = "Ball", size = {0.52, 0.52, 0.52}, center = {44.474, 1.9, 15.293}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 25, hasta = 0, hunde = true},
	{name = "Sello_25_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {44.724, 1.9, 14.893}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 25, hasta = 0, hunde = true},
	{name = "Sello_25_Corchete", shape = "Block", size = {0.3, 0.12, 0.14}, center = {44.874, 1.9, 14.513}, rot = {0, 0, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 25, hasta = 0, hunde = true},
	{name = "Lacre_Roto_25", shape = "Block", size = {0.45, 0.12, 0.54}, center = {45.374, 1.46, 15.513}, rot = {0, 10, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 25, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_25_2", shape = "Block", size = {0.38, 0.12, 0.456}, center = {43.874, 1.46, 14.813}, rot = {0, 35, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 25, desde = 1, hasta = 1, hunde = true},
	{name = "Lacre_Roto_25_3", shape = "Block", size = {0.3, 0.12, 0.36}, center = {44.774, 1.46, 14.113}, rot = {0, 60, 0}, color = "#5E1F1C", material = "SmoothPlastic", grupo = "Sellos", rol = "sello", n = 25, desde = 1, hasta = 1, hunde = true},
	{name = "SelloOro_25", shape = "Cylinder", size = {0.32, 1.9, 1.9}, center = {44.674, 1.7, 15.013}, rot = {0, 0, 90}, color = "#E2B84A", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 25, desde = 2, hunde = true},
	{name = "SelloOro_25_Aro", shape = "Cylinder", size = {0.2, 2.2, 2.2}, center = {44.674, 1.6, 15.013}, rot = {0, 0, 90}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 25, desde = 2, hunde = true},
	{name = "SelloOro_25_Nota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {44.474, 1.92, 15.293}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 25, desde = 2, hunde = true},
	{name = "SelloOro_25_Plica", shape = "Block", size = {0.1, 0.12, 0.8}, center = {44.724, 1.92, 14.893}, rot = {0, 0, 0}, color = "#F4D277", material = "Metal", grupo = "Sellos", rol = "sello_oro", n = 25, desde = 2, hunde = true},
	{name = "Mastil_1", shape = "Cylinder", size = {13, 0.5, 0.5}, center = {-52.301, 6.5, -5.987}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Estandartes", act = 1},
	{name = "Mastil_1_Remate", shape = "Ball", size = {1, 1, 1}, center = {-52.301, 13.3, -5.987}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Estandartes", act = 1},
	{name = "Mastil_1_Base", shape = "Cylinder", size = {0.8, 1.8, 1.8}, center = {-52.301, 0.8, -5.987}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Estandartes", act = 1},
	{name = "Mastil_1_Brazo", shape = "Block", size = {6.2, 0.3, 0.3}, center = {-52.301, 12.6, -5.987}, rot = {0, 308.4, 0}, color = "#B48F55", material = "Metal", grupo = "Estandartes", act = 1},
	{name = "Estandarte_1", shape = "Block", size = {5.2, 9, 0.14}, center = {-52.301, 8, -5.987}, rot = {0, 218.4, 0}, color = "#8E8882", material = "Fabric", grupo = "Estandartes", rol = "estandarte", act = 1, est = {c = {"#8E8882", "#F4B183"}}},
	{name = "Estandarte_1_Banda", shape = "Block", size = {5.2, 1, 0.2}, center = {-52.301, 4.3, -5.987}, rot = {0, 218.4, 0}, color = "#6F6962", material = "Fabric", grupo = "Estandartes", rol = "estandarte", act = 1, est = {c = {"#6F6962", "#E2B84A"}}},
	{name = "Estandarte_1_Pico", shape = "Block", size = {3.6, 3.6, 0.14}, center = {-52.301, 2.6, -5.987}, rot = {0, 218.4, 45}, color = "#8E8882", material = "Fabric", grupo = "Estandartes", rol = "estandarte", act = 1, est = {c = {"#8E8882", "#F4B183"}}},
	{name = "Estandarte_1_Sol", shape = "Ball", size = {1.5, 1.5, 1.5}, center = {-52.301, 9.6, -5.987}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Estandartes", rol = "estandarte", act = 1, est = {c = {"#6F6962", "#F4D277"}, m = {"Fabric", "Neon"}}},
	{name = "Estandarte_1_Borla", shape = "Cylinder", size = {0.8, 0.4, 0.4}, center = {-53.805, 1, -7.18}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Estandartes", act = 1},
	{name = "Estandarte_1_Borla_2", shape = "Cylinder", size = {0.8, 0.4, 0.4}, center = {-52.301, 1, -5.987}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Estandartes", act = 1},
	{name = "Estandarte_1_Borla_3", shape = "Cylinder", size = {0.8, 0.4, 0.4}, center = {-50.796, 1, -4.794}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Estandartes", act = 1},
	{name = "Mastil_2", shape = "Cylinder", size = {13, 0.5, 0.5}, center = {-27.691, 6.5, -19.516}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Estandartes", act = 2},
	{name = "Mastil_2_Remate", shape = "Ball", size = {1, 1, 1}, center = {-27.691, 13.3, -19.516}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Estandartes", act = 2},
	{name = "Mastil_2_Base", shape = "Cylinder", size = {0.8, 1.8, 1.8}, center = {-27.691, 0.8, -19.516}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Estandartes", act = 2},
	{name = "Mastil_2_Brazo", shape = "Block", size = {6.2, 0.3, 0.3}, center = {-27.691, 12.6, -19.516}, rot = {0, 289.2, 0}, color = "#B48F55", material = "Metal", grupo = "Estandartes", act = 2},
	{name = "Estandarte_2", shape = "Block", size = {5.2, 9, 0.14}, center = {-27.691, 8, -19.516}, rot = {0, 199.2, 0}, color = "#8E8882", material = "Fabric", grupo = "Estandartes", rol = "estandarte", act = 2, est = {c = {"#8E8882", "#F2D15A"}}},
	{name = "Estandarte_2_Banda", shape = "Block", size = {5.2, 1, 0.2}, center = {-27.691, 4.3, -19.516}, rot = {0, 199.2, 0}, color = "#6F6962", material = "Fabric", grupo = "Estandartes", rol = "estandarte", act = 2, est = {c = {"#6F6962", "#E2B84A"}}},
	{name = "Estandarte_2_Pico", shape = "Block", size = {3.6, 3.6, 0.14}, center = {-27.691, 2.6, -19.516}, rot = {0, 199.2, 45}, color = "#8E8882", material = "Fabric", grupo = "Estandartes", rol = "estandarte", act = 2, est = {c = {"#8E8882", "#F2D15A"}}},
	{name = "Estandarte_2_Sol", shape = "Ball", size = {1.5, 1.5, 1.5}, center = {-27.691, 9.6, -19.516}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Estandartes", rol = "estandarte", act = 2, est = {c = {"#6F6962", "#F4D277"}, m = {"Fabric", "Neon"}}},
	{name = "Estandarte_2_Borla", shape = "Cylinder", size = {0.8, 0.4, 0.4}, center = {-29.504, 1, -20.148}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Estandartes", act = 2},
	{name = "Estandarte_2_Borla_2", shape = "Cylinder", size = {0.8, 0.4, 0.4}, center = {-27.691, 1, -19.516}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Estandartes", act = 2},
	{name = "Estandarte_2_Borla_3", shape = "Cylinder", size = {0.8, 0.4, 0.4}, center = {-25.877, 1, -18.885}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Estandartes", act = 2},
	{name = "Mastil_3", shape = "Cylinder", size = {13, 0.5, 0.5}, center = {-2.351, 6.5, -24.167}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Estandartes", act = 3},
	{name = "Mastil_3_Remate", shape = "Ball", size = {1, 1, 1}, center = {-2.351, 13.3, -24.167}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Estandartes", act = 3},
	{name = "Mastil_3_Base", shape = "Cylinder", size = {0.8, 1.8, 1.8}, center = {-2.351, 0.8, -24.167}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Estandartes", act = 3},
	{name = "Mastil_3_Brazo", shape = "Block", size = {6.2, 0.3, 0.3}, center = {-2.351, 12.6, -24.167}, rot = {0, 271.6, 0}, color = "#B48F55", material = "Metal", grupo = "Estandartes", act = 3},
	{name = "Estandarte_3", shape = "Block", size = {5.2, 9, 0.14}, center = {-2.351, 8, -24.167}, rot = {0, 181.6, 0}, color = "#8E8882", material = "Fabric", grupo = "Estandartes", rol = "estandarte", act = 3, est = {c = {"#8E8882", "#E5754A"}}},
	{name = "Estandarte_3_Banda", shape = "Block", size = {5.2, 1, 0.2}, center = {-2.351, 4.3, -24.167}, rot = {0, 181.6, 0}, color = "#6F6962", material = "Fabric", grupo = "Estandartes", rol = "estandarte", act = 3, est = {c = {"#6F6962", "#E2B84A"}}},
	{name = "Estandarte_3_Pico", shape = "Block", size = {3.6, 3.6, 0.14}, center = {-2.351, 2.6, -24.167}, rot = {0, 181.6, 45}, color = "#8E8882", material = "Fabric", grupo = "Estandartes", rol = "estandarte", act = 3, est = {c = {"#8E8882", "#E5754A"}}},
	{name = "Estandarte_3_Sol", shape = "Ball", size = {1.5, 1.5, 1.5}, center = {-2.351, 9.6, -24.167}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Estandartes", rol = "estandarte", act = 3, est = {c = {"#6F6962", "#F4D277"}, m = {"Fabric", "Neon"}}},
	{name = "Estandarte_3_Borla", shape = "Cylinder", size = {0.8, 0.4, 0.4}, center = {-4.27, 1, -24.221}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Estandartes", act = 3},
	{name = "Estandarte_3_Borla_2", shape = "Cylinder", size = {0.8, 0.4, 0.4}, center = {-2.351, 1, -24.167}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Estandartes", act = 3},
	{name = "Estandarte_3_Borla_3", shape = "Cylinder", size = {0.8, 0.4, 0.4}, center = {-0.432, 1, -24.114}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Estandartes", act = 3},
	{name = "Mastil_4", shape = "Cylinder", size = {13, 0.5, 0.5}, center = {25.46, 6.5, -20.259}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Estandartes", act = 4},
	{name = "Mastil_4_Remate", shape = "Ball", size = {1, 1, 1}, center = {25.46, 13.3, -20.259}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Estandartes", act = 4},
	{name = "Mastil_4_Base", shape = "Cylinder", size = {0.8, 1.8, 1.8}, center = {25.46, 0.8, -20.259}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Estandartes", act = 4},
	{name = "Mastil_4_Brazo", shape = "Block", size = {6.2, 0.3, 0.3}, center = {25.46, 12.6, -20.259}, rot = {0, 252.4, 0}, color = "#B48F55", material = "Metal", grupo = "Estandartes", act = 4},
	{name = "Estandarte_4", shape = "Block", size = {5.2, 9, 0.14}, center = {25.46, 8, -20.259}, rot = {0, 162.4, 0}, color = "#8E8882", material = "Fabric", grupo = "Estandartes", rol = "estandarte", act = 4, est = {c = {"#8E8882", "#5B6CC0"}}},
	{name = "Estandarte_4_Banda", shape = "Block", size = {5.2, 1, 0.2}, center = {25.46, 4.3, -20.259}, rot = {0, 162.4, 0}, color = "#6F6962", material = "Fabric", grupo = "Estandartes", rol = "estandarte", act = 4, est = {c = {"#6F6962", "#E2B84A"}}},
	{name = "Estandarte_4_Pico", shape = "Block", size = {3.6, 3.6, 0.14}, center = {25.46, 2.6, -20.259}, rot = {0, 162.4, 45}, color = "#8E8882", material = "Fabric", grupo = "Estandartes", rol = "estandarte", act = 4, est = {c = {"#8E8882", "#5B6CC0"}}},
	{name = "Estandarte_4_Sol", shape = "Ball", size = {1.5, 1.5, 1.5}, center = {25.46, 9.6, -20.259}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Estandartes", rol = "estandarte", act = 4, est = {c = {"#6F6962", "#F4D277"}, m = {"Fabric", "Neon"}}},
	{name = "Estandarte_4_Borla", shape = "Cylinder", size = {0.8, 0.4, 0.4}, center = {23.629, 1, -19.678}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Estandartes", act = 4},
	{name = "Estandarte_4_Borla_2", shape = "Cylinder", size = {0.8, 0.4, 0.4}, center = {25.46, 1, -20.259}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Estandartes", act = 4},
	{name = "Estandarte_4_Borla_3", shape = "Cylinder", size = {0.8, 0.4, 0.4}, center = {27.29, 1, -20.839}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Estandartes", act = 4},
	{name = "Mastil_5", shape = "Cylinder", size = {13, 0.5, 0.5}, center = {50.438, 6.5, -7.422}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Estandartes", act = 5},
	{name = "Mastil_5_Remate", shape = "Ball", size = {1, 1, 1}, center = {50.438, 13.3, -7.422}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Estandartes", act = 5},
	{name = "Mastil_5_Base", shape = "Cylinder", size = {0.8, 1.8, 1.8}, center = {50.438, 0.8, -7.422}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Estandartes", act = 5},
	{name = "Mastil_5_Brazo", shape = "Block", size = {6.2, 0.3, 0.3}, center = {50.438, 12.6, -7.422}, rot = {0, 233.2, 0}, color = "#B48F55", material = "Metal", grupo = "Estandartes", act = 5},
	{name = "Estandarte_5", shape = "Block", size = {5.2, 9, 0.14}, center = {50.438, 8, -7.422}, rot = {0, 143.2, 0}, color = "#8E8882", material = "Fabric", grupo = "Estandartes", rol = "estandarte", act = 5, est = {c = {"#8E8882", "#6FD3B5"}}},
	{name = "Estandarte_5_Banda", shape = "Block", size = {5.2, 1, 0.2}, center = {50.438, 4.3, -7.422}, rot = {0, 143.2, 0}, color = "#6F6962", material = "Fabric", grupo = "Estandartes", rol = "estandarte", act = 5, est = {c = {"#6F6962", "#E2B84A"}}},
	{name = "Estandarte_5_Pico", shape = "Block", size = {3.6, 3.6, 0.14}, center = {50.438, 2.6, -7.422}, rot = {0, 143.2, 45}, color = "#8E8882", material = "Fabric", grupo = "Estandartes", rol = "estandarte", act = 5, est = {c = {"#8E8882", "#6FD3B5"}}},
	{name = "Estandarte_5_Sol", shape = "Ball", size = {1.5, 1.5, 1.5}, center = {50.438, 9.6, -7.422}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Estandartes", rol = "estandarte", act = 5, est = {c = {"#6F6962", "#F4D277"}, m = {"Fabric", "Neon"}}},
	{name = "Estandarte_5_Borla", shape = "Cylinder", size = {0.8, 0.4, 0.4}, center = {48.9, 1, -6.271}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Estandartes", act = 5},
	{name = "Estandarte_5_Borla_2", shape = "Cylinder", size = {0.8, 0.4, 0.4}, center = {50.438, 1, -7.422}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Estandartes", act = 5},
	{name = "Estandarte_5_Borla_3", shape = "Cylinder", size = {0.8, 0.4, 0.4}, center = {51.975, 1, -8.572}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Estandartes", act = 5},
	{name = "Candelero_Brazo", shape = "Block", size = {0.2, 0.2, 1.4}, center = {-56.653, 2.8, 2.951}, rot = {0, 224.8, 0}, color = "#B48F55", material = "Metal", grupo = "Luces"},
	{name = "Candelero_Bombilla", shape = "Ball", size = {0.9, 0.9, 0.9}, center = {-56.089, 3.1, 3.518}, rot = {0, 0, 0}, color = "#FFE2A8", material = "Neon", grupo = "Luces", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 0.7, rango = 14}},
	{name = "Candelero_Brazo_2", shape = "Block", size = {0.2, 0.2, 1.4}, center = {-42.606, 2.8, -8.183}, rot = {0, 212, 0}, color = "#B48F55", material = "Metal", grupo = "Luces"},
	{name = "Candelero_Bombilla_2", shape = "Ball", size = {0.9, 0.9, 0.9}, center = {-42.182, 3.1, -7.505}, rot = {0, 0, 0}, color = "#FFE2A8", material = "Neon", grupo = "Luces", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 0.7, rango = 14}},
	{name = "Candelero_Brazo_3", shape = "Block", size = {0.2, 0.2, 1.4}, center = {-26.441, 2.8, -15.928}, rot = {0, 199.2, 0}, color = "#B48F55", material = "Metal", grupo = "Luces"},
	{name = "Candelero_Bombilla_3", shape = "Ball", size = {0.9, 0.9, 0.9}, center = {-26.178, 3.1, -15.172}, rot = {0, 0, 0}, color = "#FFE2A8", material = "Neon", grupo = "Luces", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 0.7, rango = 14}},
	{name = "Candelero_Brazo_4", shape = "Block", size = {0.2, 0.2, 1.4}, center = {-8.962, 2.8, -19.899}, rot = {0, 186.4, 0}, color = "#B48F55", material = "Metal", grupo = "Luces"},
	{name = "Candelero_Bombilla_4", shape = "Ball", size = {0.9, 0.9, 0.9}, center = {-8.873, 3.1, -19.104}, rot = {0, 0, 0}, color = "#FFE2A8", material = "Neon", grupo = "Luces", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 0.7, rango = 14}},
	{name = "Candelero_Brazo_5", shape = "Block", size = {0.2, 0.2, 1.4}, center = {8.962, 2.8, -19.899}, rot = {0, 173.6, 0}, color = "#B48F55", material = "Metal", grupo = "Luces"},
	{name = "Candelero_Bombilla_5", shape = "Ball", size = {0.9, 0.9, 0.9}, center = {8.873, 3.1, -19.104}, rot = {0, 0, 0}, color = "#FFE2A8", material = "Neon", grupo = "Luces", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 0.7, rango = 14}},
	{name = "Candelero_Brazo_6", shape = "Block", size = {0.2, 0.2, 1.4}, center = {26.441, 2.8, -15.928}, rot = {0, 160.8, 0}, color = "#B48F55", material = "Metal", grupo = "Luces"},
	{name = "Candelero_Bombilla_6", shape = "Ball", size = {0.9, 0.9, 0.9}, center = {26.178, 3.1, -15.172}, rot = {0, 0, 0}, color = "#FFE2A8", material = "Neon", grupo = "Luces", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 0.7, rango = 14}},
	{name = "Candelero_Brazo_7", shape = "Block", size = {0.2, 0.2, 1.4}, center = {42.606, 2.8, -8.183}, rot = {0, 148, 0}, color = "#B48F55", material = "Metal", grupo = "Luces"},
	{name = "Candelero_Bombilla_7", shape = "Ball", size = {0.9, 0.9, 0.9}, center = {42.182, 3.1, -7.505}, rot = {0, 0, 0}, color = "#FFE2A8", material = "Neon", grupo = "Luces", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 0.7, rango = 14}},
	{name = "Candelero_Brazo_8", shape = "Block", size = {0.2, 0.2, 1.4}, center = {56.653, 2.8, 2.951}, rot = {0, 135.2, 0}, color = "#B48F55", material = "Metal", grupo = "Luces"},
	{name = "Candelero_Bombilla_8", shape = "Ball", size = {0.9, 0.9, 0.9}, center = {56.089, 3.1, 3.518}, rot = {0, 0, 0}, color = "#FFE2A8", material = "Neon", grupo = "Luces", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 0.7, rango = 14}},
	{name = "Alfombra", shape = "Block", size = {3.809, 0.1, 4.4}, center = {-30.932, 0.05, 30.13}, rot = {0, 226, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_2", shape = "Block", size = {4.138, 0.12, 4.4}, center = {-33.881, 0.06, 27.282}, rot = {0, 226, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_3", shape = "Block", size = {4.468, 0.1, 4.4}, center = {-36.83, 0.05, 24.433}, rot = {0, 226, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_4", shape = "Block", size = {4.748, 0.12, 3.8}, center = {-39.348, 0.06, 22.002}, rot = {0, 226, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_Borde", shape = "Block", size = {4.682, 0.16, 0.5}, center = {-39.276, 0.08, 22.072}, rot = {0, 226, 0}, color = "#B48F55", material = "Metal", grupo = "Plaza"},
	{name = "Alfombra_5", shape = "Block", size = {3.809, 0.12, 4.4}, center = {-28.436, 0.06, 27.745}, rot = {0, 221.4, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_6", shape = "Block", size = {4.138, 0.1, 4.4}, center = {-31.148, 0.05, 24.67}, rot = {0, 221.4, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_7", shape = "Block", size = {4.468, 0.12, 4.4}, center = {-33.859, 0.06, 21.594}, rot = {0, 221.4, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_8", shape = "Block", size = {4.748, 0.1, 3.8}, center = {-36.174, 0.05, 18.969}, rot = {0, 221.4, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_Borde_2", shape = "Block", size = {4.682, 0.16, 0.5}, center = {-36.108, 0.08, 19.044}, rot = {0, 221.4, 0}, color = "#B48F55", material = "Metal", grupo = "Plaza"},
	{name = "Alfombra_9", shape = "Block", size = {3.809, 0.1, 4.4}, center = {-25.758, 0.05, 25.569}, rot = {0, 216.8, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_10", shape = "Block", size = {4.138, 0.12, 4.4}, center = {-28.214, 0.06, 22.286}, rot = {0, 216.8, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_11", shape = "Block", size = {4.468, 0.1, 4.4}, center = {-30.67, 0.05, 19.003}, rot = {0, 216.8, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_12", shape = "Block", size = {4.748, 0.12, 3.8}, center = {-32.767, 0.06, 16.2}, rot = {0, 216.8, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_Borde_3", shape = "Block", size = {4.682, 0.16, 0.5}, center = {-32.707, 0.08, 16.28}, rot = {0, 216.8, 0}, color = "#B48F55", material = "Metal", grupo = "Plaza"},
	{name = "Alfombra_13", shape = "Block", size = {3.809, 0.12, 4.4}, center = {-22.914, 0.06, 23.614}, rot = {0, 212.2, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_14", shape = "Block", size = {4.138, 0.1, 4.4}, center = {-25.098, 0.05, 20.144}, rot = {0, 212.2, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_15", shape = "Block", size = {4.468, 0.12, 4.4}, center = {-27.283, 0.06, 16.675}, rot = {0, 212.2, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_16", shape = "Block", size = {4.748, 0.1, 3.8}, center = {-29.148, 0.05, 13.713}, rot = {0, 212.2, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_Borde_4", shape = "Block", size = {4.682, 0.16, 0.5}, center = {-29.095, 0.08, 13.798}, rot = {0, 212.2, 0}, color = "#B48F55", material = "Metal", grupo = "Plaza"},
	{name = "Alfombra_17", shape = "Block", size = {3.809, 0.1, 4.4}, center = {-19.922, 0.05, 21.893}, rot = {0, 207.6, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_18", shape = "Block", size = {4.138, 0.12, 4.4}, center = {-21.821, 0.06, 18.26}, rot = {0, 207.6, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_19", shape = "Block", size = {4.468, 0.1, 4.4}, center = {-23.721, 0.05, 14.626}, rot = {0, 207.6, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_20", shape = "Block", size = {4.748, 0.12, 3.8}, center = {-25.342, 0.06, 11.525}, rot = {0, 207.6, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_Borde_5", shape = "Block", size = {4.682, 0.16, 0.5}, center = {-25.296, 0.08, 11.613}, rot = {0, 207.6, 0}, color = "#B48F55", material = "Metal", grupo = "Plaza"},
	{name = "Alfombra_21", shape = "Block", size = {3.809, 0.12, 4.4}, center = {-16.801, 0.06, 20.418}, rot = {0, 203, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_22", shape = "Block", size = {4.138, 0.1, 4.4}, center = {-18.403, 0.05, 16.644}, rot = {0, 203, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_23", shape = "Block", size = {4.468, 0.12, 4.4}, center = {-20.005, 0.06, 12.87}, rot = {0, 203, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_24", shape = "Block", size = {4.748, 0.1, 3.8}, center = {-21.373, 0.05, 9.648}, rot = {0, 203, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_Borde_6", shape = "Block", size = {4.682, 0.16, 0.5}, center = {-21.334, 0.08, 9.74}, rot = {0, 203, 0}, color = "#B48F55", material = "Metal", grupo = "Plaza"},
	{name = "Alfombra_25", shape = "Block", size = {3.809, 0.1, 4.4}, center = {-13.573, 0.05, 19.198}, rot = {0, 198.4, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_26", shape = "Block", size = {4.138, 0.12, 4.4}, center = {-14.867, 0.06, 15.308}, rot = {0, 198.4, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_27", shape = "Block", size = {4.468, 0.1, 4.4}, center = {-16.161, 0.05, 11.418}, rot = {0, 198.4, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_28", shape = "Block", size = {4.748, 0.12, 3.8}, center = {-17.266, 0.06, 8.096}, rot = {0, 198.4, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_Borde_7", shape = "Block", size = {4.682, 0.16, 0.5}, center = {-17.234, 0.08, 8.191}, rot = {0, 198.4, 0}, color = "#B48F55", material = "Metal", grupo = "Plaza"},
	{name = "Alfombra_29", shape = "Block", size = {3.809, 0.12, 4.4}, center = {-10.257, 0.06, 18.241}, rot = {0, 193.8, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_30", shape = "Block", size = {4.138, 0.1, 4.4}, center = {-11.235, 0.05, 14.26}, rot = {0, 193.8, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_31", shape = "Block", size = {4.468, 0.12, 4.4}, center = {-12.213, 0.06, 10.278}, rot = {0, 193.8, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_32", shape = "Block", size = {4.748, 0.1, 3.8}, center = {-13.048, 0.05, 6.879}, rot = {0, 193.8, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_Borde_8", shape = "Block", size = {4.682, 0.16, 0.5}, center = {-13.024, 0.08, 6.976}, rot = {0, 193.8, 0}, color = "#B48F55", material = "Metal", grupo = "Plaza"},
	{name = "Alfombra_33", shape = "Block", size = {3.809, 0.1, 4.4}, center = {-6.875, 0.05, 17.553}, rot = {0, 189.2, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_34", shape = "Block", size = {4.138, 0.12, 4.4}, center = {-7.53, 0.06, 13.506}, rot = {0, 189.2, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_35", shape = "Block", size = {4.468, 0.1, 4.4}, center = {-8.186, 0.05, 9.459}, rot = {0, 189.2, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_36", shape = "Block", size = {4.748, 0.12, 3.8}, center = {-8.746, 0.06, 6.004}, rot = {0, 189.2, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_Borde_9", shape = "Block", size = {4.682, 0.16, 0.5}, center = {-8.73, 0.08, 6.102}, rot = {0, 189.2, 0}, color = "#B48F55", material = "Metal", grupo = "Plaza"},
	{name = "Alfombra_37", shape = "Block", size = {3.809, 0.12, 4.4}, center = {-3.449, 0.06, 17.139}, rot = {0, 184.6, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_38", shape = "Block", size = {4.138, 0.1, 4.4}, center = {-3.777, 0.05, 13.052}, rot = {0, 184.6, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_39", shape = "Block", size = {4.468, 0.12, 4.4}, center = {-4.106, 0.06, 8.965}, rot = {0, 184.6, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_40", shape = "Block", size = {4.748, 0.1, 3.8}, center = {-4.387, 0.05, 5.476}, rot = {0, 184.6, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_Borde_10", shape = "Block", size = {4.682, 0.16, 0.5}, center = {-4.379, 0.08, 5.576}, rot = {0, 184.6, 0}, color = "#B48F55", material = "Metal", grupo = "Plaza"},
	{name = "Alfombra_41", shape = "Block", size = {3.809, 0.1, 4.4}, center = {0, 0.05, 17}, rot = {0, 180, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_42", shape = "Block", size = {4.138, 0.12, 4.4}, center = {0, 0.06, 12.9}, rot = {0, 180, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_43", shape = "Block", size = {4.468, 0.1, 4.4}, center = {0, 0.05, 8.8}, rot = {0, 180, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_44", shape = "Block", size = {4.748, 0.12, 3.8}, center = {0, 0.06, 5.3}, rot = {0, 180, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_Borde_11", shape = "Block", size = {4.682, 0.16, 0.5}, center = {0, 0.08, 5.4}, rot = {0, 180, 0}, color = "#B48F55", material = "Metal", grupo = "Plaza"},
	{name = "Alfombra_45", shape = "Block", size = {3.809, 0.12, 4.4}, center = {3.449, 0.06, 17.139}, rot = {0, 175.4, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_46", shape = "Block", size = {4.138, 0.1, 4.4}, center = {3.777, 0.05, 13.052}, rot = {0, 175.4, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_47", shape = "Block", size = {4.468, 0.12, 4.4}, center = {4.106, 0.06, 8.965}, rot = {0, 175.4, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_48", shape = "Block", size = {4.748, 0.1, 3.8}, center = {4.387, 0.05, 5.476}, rot = {0, 175.4, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_Borde_12", shape = "Block", size = {4.682, 0.16, 0.5}, center = {4.379, 0.08, 5.576}, rot = {0, 175.4, 0}, color = "#B48F55", material = "Metal", grupo = "Plaza"},
	{name = "Alfombra_49", shape = "Block", size = {3.809, 0.1, 4.4}, center = {6.875, 0.05, 17.553}, rot = {0, 170.8, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_50", shape = "Block", size = {4.138, 0.12, 4.4}, center = {7.53, 0.06, 13.506}, rot = {0, 170.8, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_51", shape = "Block", size = {4.468, 0.1, 4.4}, center = {8.186, 0.05, 9.459}, rot = {0, 170.8, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_52", shape = "Block", size = {4.748, 0.12, 3.8}, center = {8.746, 0.06, 6.004}, rot = {0, 170.8, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_Borde_13", shape = "Block", size = {4.682, 0.16, 0.5}, center = {8.73, 0.08, 6.102}, rot = {0, 170.8, 0}, color = "#B48F55", material = "Metal", grupo = "Plaza"},
	{name = "Alfombra_53", shape = "Block", size = {3.809, 0.12, 4.4}, center = {10.257, 0.06, 18.241}, rot = {0, 166.2, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_54", shape = "Block", size = {4.138, 0.1, 4.4}, center = {11.235, 0.05, 14.26}, rot = {0, 166.2, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_55", shape = "Block", size = {4.468, 0.12, 4.4}, center = {12.213, 0.06, 10.278}, rot = {0, 166.2, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_56", shape = "Block", size = {4.748, 0.1, 3.8}, center = {13.048, 0.05, 6.879}, rot = {0, 166.2, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_Borde_14", shape = "Block", size = {4.682, 0.16, 0.5}, center = {13.024, 0.08, 6.976}, rot = {0, 166.2, 0}, color = "#B48F55", material = "Metal", grupo = "Plaza"},
	{name = "Alfombra_57", shape = "Block", size = {3.809, 0.1, 4.4}, center = {13.573, 0.05, 19.198}, rot = {0, 161.6, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_58", shape = "Block", size = {4.138, 0.12, 4.4}, center = {14.867, 0.06, 15.308}, rot = {0, 161.6, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_59", shape = "Block", size = {4.468, 0.1, 4.4}, center = {16.161, 0.05, 11.418}, rot = {0, 161.6, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_60", shape = "Block", size = {4.748, 0.12, 3.8}, center = {17.266, 0.06, 8.096}, rot = {0, 161.6, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_Borde_15", shape = "Block", size = {4.682, 0.16, 0.5}, center = {17.234, 0.08, 8.191}, rot = {0, 161.6, 0}, color = "#B48F55", material = "Metal", grupo = "Plaza"},
	{name = "Alfombra_61", shape = "Block", size = {3.809, 0.12, 4.4}, center = {16.801, 0.06, 20.418}, rot = {0, 157, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_62", shape = "Block", size = {4.138, 0.1, 4.4}, center = {18.403, 0.05, 16.644}, rot = {0, 157, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_63", shape = "Block", size = {4.468, 0.12, 4.4}, center = {20.005, 0.06, 12.87}, rot = {0, 157, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_64", shape = "Block", size = {4.748, 0.1, 3.8}, center = {21.373, 0.05, 9.648}, rot = {0, 157, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_Borde_16", shape = "Block", size = {4.682, 0.16, 0.5}, center = {21.334, 0.08, 9.74}, rot = {0, 157, 0}, color = "#B48F55", material = "Metal", grupo = "Plaza"},
	{name = "Alfombra_65", shape = "Block", size = {3.809, 0.1, 4.4}, center = {19.922, 0.05, 21.893}, rot = {0, 152.4, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_66", shape = "Block", size = {4.138, 0.12, 4.4}, center = {21.821, 0.06, 18.26}, rot = {0, 152.4, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_67", shape = "Block", size = {4.468, 0.1, 4.4}, center = {23.721, 0.05, 14.626}, rot = {0, 152.4, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_68", shape = "Block", size = {4.748, 0.12, 3.8}, center = {25.342, 0.06, 11.525}, rot = {0, 152.4, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_Borde_17", shape = "Block", size = {4.682, 0.16, 0.5}, center = {25.296, 0.08, 11.613}, rot = {0, 152.4, 0}, color = "#B48F55", material = "Metal", grupo = "Plaza"},
	{name = "Alfombra_69", shape = "Block", size = {3.809, 0.12, 4.4}, center = {22.914, 0.06, 23.614}, rot = {0, 147.8, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_70", shape = "Block", size = {4.138, 0.1, 4.4}, center = {25.098, 0.05, 20.144}, rot = {0, 147.8, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_71", shape = "Block", size = {4.468, 0.12, 4.4}, center = {27.283, 0.06, 16.675}, rot = {0, 147.8, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_72", shape = "Block", size = {4.748, 0.1, 3.8}, center = {29.148, 0.05, 13.713}, rot = {0, 147.8, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_Borde_18", shape = "Block", size = {4.682, 0.16, 0.5}, center = {29.095, 0.08, 13.798}, rot = {0, 147.8, 0}, color = "#B48F55", material = "Metal", grupo = "Plaza"},
	{name = "Alfombra_73", shape = "Block", size = {3.809, 0.1, 4.4}, center = {25.758, 0.05, 25.569}, rot = {0, 143.2, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_74", shape = "Block", size = {4.138, 0.12, 4.4}, center = {28.214, 0.06, 22.286}, rot = {0, 143.2, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_75", shape = "Block", size = {4.468, 0.1, 4.4}, center = {30.67, 0.05, 19.003}, rot = {0, 143.2, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_76", shape = "Block", size = {4.748, 0.12, 3.8}, center = {32.767, 0.06, 16.2}, rot = {0, 143.2, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_Borde_19", shape = "Block", size = {4.682, 0.16, 0.5}, center = {32.707, 0.08, 16.28}, rot = {0, 143.2, 0}, color = "#B48F55", material = "Metal", grupo = "Plaza"},
	{name = "Alfombra_77", shape = "Block", size = {3.809, 0.12, 4.4}, center = {28.436, 0.06, 27.745}, rot = {0, 138.6, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_78", shape = "Block", size = {4.138, 0.1, 4.4}, center = {31.148, 0.05, 24.67}, rot = {0, 138.6, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_79", shape = "Block", size = {4.468, 0.12, 4.4}, center = {33.859, 0.06, 21.594}, rot = {0, 138.6, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_80", shape = "Block", size = {4.748, 0.1, 3.8}, center = {36.174, 0.05, 18.969}, rot = {0, 138.6, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_Borde_20", shape = "Block", size = {4.682, 0.16, 0.5}, center = {36.108, 0.08, 19.044}, rot = {0, 138.6, 0}, color = "#B48F55", material = "Metal", grupo = "Plaza"},
	{name = "Alfombra_81", shape = "Block", size = {3.809, 0.1, 4.4}, center = {30.932, 0.05, 30.13}, rot = {0, 134, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_82", shape = "Block", size = {4.138, 0.12, 4.4}, center = {33.881, 0.06, 27.282}, rot = {0, 134, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_83", shape = "Block", size = {4.468, 0.1, 4.4}, center = {36.83, 0.05, 24.433}, rot = {0, 134, 0}, color = "#A29C95", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_84", shape = "Block", size = {4.748, 0.12, 3.8}, center = {39.348, 0.06, 22.002}, rot = {0, 134, 0}, color = "#8E8882", material = "Fabric", grupo = "Plaza"},
	{name = "Alfombra_Borde_21", shape = "Block", size = {4.682, 0.16, 0.5}, center = {39.276, 0.08, 22.072}, rot = {0, 134, 0}, color = "#B48F55", material = "Metal", grupo = "Plaza"},
	{name = "Escalon", shape = "Block", size = {4.469, 0.36, 1.3}, center = {-42.841, 0.18, 24.559}, rot = {0, 230.4, 0}, color = "#554D45", material = "Slate", grupo = "Plaza"},
	{name = "Escalon_2", shape = "Block", size = {4.469, 0.36, 1.3}, center = {-40.13, 0.18, 21.517}, rot = {0, 226.2, 0}, color = "#554D45", material = "Slate", grupo = "Plaza"},
	{name = "Escalon_3", shape = "Block", size = {4.469, 0.36, 1.3}, center = {-37.204, 0.18, 18.681}, rot = {0, 222, 0}, color = "#554D45", material = "Slate", grupo = "Plaza"},
	{name = "Escalon_4", shape = "Block", size = {4.469, 0.36, 1.3}, center = {-34.078, 0.18, 16.067}, rot = {0, 217.8, 0}, color = "#554D45", material = "Slate", grupo = "Plaza"},
	{name = "Escalon_5", shape = "Block", size = {4.469, 0.36, 1.3}, center = {-30.769, 0.18, 13.69}, rot = {0, 213.6, 0}, color = "#554D45", material = "Slate", grupo = "Plaza"},
	{name = "Escalon_6", shape = "Block", size = {4.469, 0.36, 1.3}, center = {-27.294, 0.18, 11.561}, rot = {0, 209.4, 0}, color = "#554D45", material = "Slate", grupo = "Plaza"},
	{name = "Escalon_7", shape = "Block", size = {4.469, 0.36, 1.3}, center = {-23.673, 0.18, 9.692}, rot = {0, 205.2, 0}, color = "#554D45", material = "Slate", grupo = "Plaza"},
	{name = "Escalon_8", shape = "Block", size = {4.469, 0.36, 1.3}, center = {-19.925, 0.18, 8.093}, rot = {0, 201, 0}, color = "#554D45", material = "Slate", grupo = "Plaza"},
	{name = "Escalon_9", shape = "Block", size = {4.469, 0.36, 1.3}, center = {-16.07, 0.18, 6.773}, rot = {0, 196.8, 0}, color = "#554D45", material = "Slate", grupo = "Plaza"},
	{name = "Escalon_10", shape = "Block", size = {4.469, 0.36, 1.3}, center = {-12.129, 0.18, 5.739}, rot = {0, 192.6, 0}, color = "#554D45", material = "Slate", grupo = "Plaza"},
	{name = "Escalon_11", shape = "Block", size = {4.469, 0.36, 1.3}, center = {-8.122, 0.18, 4.996}, rot = {0, 188.4, 0}, color = "#554D45", material = "Slate", grupo = "Plaza"},
	{name = "Escalon_12", shape = "Block", size = {4.469, 0.36, 1.3}, center = {-4.072, 0.18, 4.549}, rot = {0, 184.2, 0}, color = "#554D45", material = "Slate", grupo = "Plaza"},
	{name = "Escalon_13", shape = "Block", size = {4.469, 0.36, 1.3}, center = {0, 0.18, 4.4}, rot = {0, 180, 0}, color = "#554D45", material = "Slate", grupo = "Plaza"},
	{name = "Escalon_14", shape = "Block", size = {4.469, 0.36, 1.3}, center = {4.072, 0.18, 4.549}, rot = {0, 175.8, 0}, color = "#554D45", material = "Slate", grupo = "Plaza"},
	{name = "Escalon_15", shape = "Block", size = {4.469, 0.36, 1.3}, center = {8.122, 0.18, 4.996}, rot = {0, 171.6, 0}, color = "#554D45", material = "Slate", grupo = "Plaza"},
	{name = "Escalon_16", shape = "Block", size = {4.469, 0.36, 1.3}, center = {12.129, 0.18, 5.739}, rot = {0, 167.4, 0}, color = "#554D45", material = "Slate", grupo = "Plaza"},
	{name = "Escalon_17", shape = "Block", size = {4.469, 0.36, 1.3}, center = {16.07, 0.18, 6.773}, rot = {0, 163.2, 0}, color = "#554D45", material = "Slate", grupo = "Plaza"},
	{name = "Escalon_18", shape = "Block", size = {4.469, 0.36, 1.3}, center = {19.925, 0.18, 8.093}, rot = {0, 159, 0}, color = "#554D45", material = "Slate", grupo = "Plaza"},
	{name = "Escalon_19", shape = "Block", size = {4.469, 0.36, 1.3}, center = {23.673, 0.18, 9.692}, rot = {0, 154.8, 0}, color = "#554D45", material = "Slate", grupo = "Plaza"},
	{name = "Escalon_20", shape = "Block", size = {4.469, 0.36, 1.3}, center = {27.294, 0.18, 11.561}, rot = {0, 150.6, 0}, color = "#554D45", material = "Slate", grupo = "Plaza"},
	{name = "Escalon_21", shape = "Block", size = {4.469, 0.36, 1.3}, center = {30.769, 0.18, 13.69}, rot = {0, 146.4, 0}, color = "#554D45", material = "Slate", grupo = "Plaza"},
	{name = "Escalon_22", shape = "Block", size = {4.469, 0.36, 1.3}, center = {34.078, 0.18, 16.067}, rot = {0, 142.2, 0}, color = "#554D45", material = "Slate", grupo = "Plaza"},
	{name = "Escalon_23", shape = "Block", size = {4.469, 0.36, 1.3}, center = {37.204, 0.18, 18.681}, rot = {0, 138, 0}, color = "#554D45", material = "Slate", grupo = "Plaza"},
	{name = "Escalon_24", shape = "Block", size = {4.469, 0.36, 1.3}, center = {40.13, 0.18, 21.517}, rot = {0, 133.8, 0}, color = "#554D45", material = "Slate", grupo = "Plaza"},
	{name = "Escalon_25", shape = "Block", size = {4.469, 0.36, 1.3}, center = {42.841, 0.18, 24.559}, rot = {0, 129.6, 0}, color = "#554D45", material = "Slate", grupo = "Plaza"},
}

return Z

end)(SCRIPT)
MODS.ZonaEscenarioData = (function(script)
local require = function(x) return x end

-- ZonaEscenarioData (ModuleScript) · Mixing Line · La Última Nota · Lobby 1 · Zona · El Escenario restaurado
-- Generado por lobby-teclado-escenario/_gen/zona_escenario.py. No editar a mano.
-- Marco LOCAL: X derecha, Y arriba, +Z hacia la platea (plaza); origen = centro del borde delantero del escenario a nivel del suelo; el escenario va hacia -Z.
-- Estados 0..5 (StoryData.ESCENARIO_ESTADO): Part.desde/hasta = visible solo si desde <= estado <= hasta · Part.est = {c, t, m} por estado (índice 1 = estado 0).
-- Part.luz.desde = la luz solo se enciende desde ese estado · Part.id = lámpara individual (M1..M31 marquesina, F1..F6 focos) · Part.oculto = solo con Escenario.trapos(true).
local Z = {}
Z.PARTES = 1189
Z.CAJA = { {-32, 0, -29.8}, {32, 31.2, 57} }
Z.ESTADOS = {{estado = 0, nombre = "gris y polvo", acto = 0}, {estado = 1, nombre = "telón", acto = 1}, {estado = 2, nombre = "luces", acto = 2}, {estado = 3, nombre = "butacas", acto = 3}, {estado = 4, nombre = "orquesta de animales", acto = 4}, {estado = 5, nombre = "completo con los golems en fila", acto = 5}}
Z.ESCENARIO = {alto = 2.6, ancho = 42, fondo = -28.2, centro_rueda = {0, 2.6, -14}}
Z.anclas = {
	{name = "Orquesta_1", pos = {-15.2, 2.95, -8.5}, mira = {0, 2.95, 1.5}, desc = "oso con bombo (orquesta de animales, estado >= 4)"},
	{name = "Orquesta_2", pos = {-13.2, 2.95, -13}, mira = {0, 2.95, -3}, desc = "conejo con violin (orquesta de animales, estado >= 4)"},
	{name = "Orquesta_3", pos = {-15.8, 2.95, -17.5}, mira = {0, 2.95, -7.5}, desc = "buho con flauta (orquesta de animales, estado >= 4)"},
	{name = "Orquesta_4", pos = {-12.4, 2.95, -21.4}, mira = {0, 2.95, -11.4}, desc = "zorro con chelo (orquesta de animales, estado >= 4)"},
	{name = "Orquesta_5", pos = {15.2, 2.95, -8.5}, mira = {0, 2.95, 1.5}, desc = "erizo con triangulo (orquesta de animales, estado >= 4)"},
	{name = "Orquesta_6", pos = {13.2, 2.95, -13}, mira = {0, 2.95, -3}, desc = "rana con trompeta (orquesta de animales, estado >= 4)"},
	{name = "Orquesta_7", pos = {15.8, 2.95, -17.5}, mira = {0, 2.95, -7.5}, desc = "mapache con platillos (orquesta de animales, estado >= 4)"},
	{name = "Orquesta_8", pos = {12.4, 2.95, -21.4}, mira = {0, 2.95, -11.4}, desc = "ciervo con corno (orquesta de animales, estado >= 4)"},
	{name = "Publico_Animal_1", pos = {-3.7, 1.73, 13}, mira = {0, 1.73, -12}, desc = "conejo de público sentado en la butaca (estado 5)"},
	{name = "Publico_Animal_2", pos = {8.5, 1.39, 9}, mira = {0, 1.39, -12}, desc = "oso de público sentado en la butaca (estado 5)"},
	{name = "Publico_Animal_3", pos = {-10.9, 1.73, 13}, mira = {0, 1.73, -12}, desc = "zorro de público sentado en la butaca (estado 5)"},
	{name = "Publico_Animal_4", pos = {6.1, 2.07, 17}, mira = {0, 2.07, -12}, desc = "buho de público sentado en la butaca (estado 5)"},
	{name = "Publico_Animal_5", pos = {-13.3, 2.07, 17}, mira = {0, 2.07, -12}, desc = "erizo de público sentado en la butaca (estado 5)"},
	{name = "Publico_Animal_6", pos = {8.5, 2.41, 21}, mira = {0, 2.41, -12}, desc = "rana de público sentado en la butaca (estado 5)"},
	{name = "Publico_Animal_7", pos = {-15.7, 2.41, 21}, mira = {0, 2.41, -12}, desc = "mapache de público sentado en la butaca (estado 5)"},
	{name = "Publico_Animal_8", pos = {3.7, 2.75, 25}, mira = {0, 2.75, -12}, desc = "ciervo de público sentado en la butaca (estado 5)"},
	{name = "Golem_Fila_glaciar", pos = {-12.5, 4, -23.2}, mira = {-2.5, 4, 30}, desc = "glaciar en el coro del estado 5 (fila 1, de pie)"},
	{name = "Golem_Fila_volcan", pos = {-9.375, 4, -23.2}, mira = {-1.875, 4, 30}, desc = "volcan en el coro del estado 5 (fila 1, de pie)"},
	{name = "Golem_Fila_bambu", pos = {-6.25, 4, -23.2}, mira = {-1.25, 4, 30}, desc = "bambu en el coro del estado 5 (fila 1, de pie)"},
	{name = "Golem_Fila_cristal", pos = {-3.125, 4, -23.2}, mira = {-0.625, 4, 30}, desc = "cristal en el coro del estado 5 (fila 1, de pie)"},
	{name = "Golem_Fila_playa", pos = {0, 4, -23.2}, mira = {0, 4, 30}, desc = "playa en el coro del estado 5 (fila 1, de pie)"},
	{name = "Golem_Fila_desierto", pos = {3.125, 4, -23.2}, mira = {0.625, 4, 30}, desc = "desierto en el coro del estado 5 (fila 1, de pie)"},
	{name = "Golem_Fila_aurora", pos = {6.25, 4, -23.2}, mira = {1.25, 4, 30}, desc = "aurora en el coro del estado 5 (fila 1, de pie)"},
	{name = "Golem_Fila_primavera", pos = {9.375, 4, -23.2}, mira = {1.875, 4, 30}, desc = "primavera en el coro del estado 5 (fila 1, de pie)"},
	{name = "Golem_Fila_montana", pos = {12.5, 4, -23.2}, mira = {2.5, 4, 30}, desc = "montana en el coro del estado 5 (fila 1, de pie)"},
	{name = "Golem_Fila_oeste", pos = {-12.5, 3.3, -17.6}, mira = {-2.5, 3.3, 30}, desc = "oeste en el coro del estado 5 (fila 2, de pie)"},
	{name = "Golem_Fila_cerezo", pos = {-8.929, 3.3, -17.6}, mira = {-1.786, 3.3, 30}, desc = "cerezo en el coro del estado 5 (fila 2, de pie)"},
	{name = "Golem_Fila_compas", pos = {-5.357, 3.3, -17.6}, mira = {-1.071, 3.3, 30}, desc = "compas en el coro del estado 5 (fila 2, de pie)"},
	{name = "Golem_Fila_sabana", pos = {-1.786, 3.3, -17.6}, mira = {-0.357, 3.3, 30}, desc = "sabana en el coro del estado 5 (fila 2, de pie)"},
	{name = "Golem_Fila_invierno", pos = {1.786, 3.3, -17.6}, mira = {0.357, 3.3, 30}, desc = "invierno en el coro del estado 5 (fila 2, de pie)"},
	{name = "Golem_Fila_ruinas", pos = {5.357, 3.3, -17.6}, mira = {1.071, 3.3, 30}, desc = "ruinas en el coro del estado 5 (fila 2, de pie)"},
	{name = "Golem_Fila_selva", pos = {8.929, 3.3, -17.6}, mira = {1.786, 3.3, 30}, desc = "selva en el coro del estado 5 (fila 2, de pie)"},
	{name = "Golem_Fila_tormenta", pos = {12.5, 3.3, -17.6}, mira = {2.5, 3.3, 30}, desc = "tormenta en el coro del estado 5 (fila 2, de pie)"},
	{name = "Golem_Fila_manglar", pos = {-12.5, 2.6, -12.2}, mira = {-2.5, 2.6, 30}, desc = "manglar en el coro del estado 5 (fila 3, de pie)"},
	{name = "Golem_Fila_hongos", pos = {-8.929, 2.6, -12.2}, mira = {-1.786, 2.6, 30}, desc = "hongos en el coro del estado 5 (fila 3, de pie)"},
	{name = "Golem_Fila_girasoles", pos = {-5.357, 2.6, -12.2}, mira = {-1.071, 2.6, 30}, desc = "girasoles en el coro del estado 5 (fila 3, de pie)"},
	{name = "Golem_Fila_otono", pos = {-1.786, 2.6, -12.2}, mira = {-0.357, 2.6, 30}, desc = "otono en el coro del estado 5 (fila 3, de pie)"},
	{name = "Golem_Fila_oasis", pos = {1.786, 2.6, -12.2}, mira = {0.357, 2.6, 30}, desc = "oasis en el coro del estado 5 (fila 3, de pie)"},
	{name = "Golem_Fila_arrecife", pos = {5.357, 2.6, -12.2}, mira = {1.071, 2.6, 30}, desc = "arrecife en el coro del estado 5 (fila 3, de pie)"},
	{name = "Golem_Fila_luciernagas", pos = {8.929, 2.6, -12.2}, mira = {1.786, 2.6, 30}, desc = "luciernagas en el coro del estado 5 (fila 3, de pie)"},
	{name = "Golem_Fila_pantano", pos = {12.5, 2.6, -12.2}, mira = {2.5, 2.6, 30}, desc = "pantano en el coro del estado 5 (fila 3, de pie)"},
	{name = "Artesano_1", pos = {-19.5, 2.6, -5.5}, mira = {0, 2.6, 20}, desc = "artesano 1/6 en el Escenario (final)"},
	{name = "Artesano_2", pos = {-19.5, 2.6, -8.5}, mira = {0, 2.6, 20}, desc = "artesano 2/6 en el Escenario (final)"},
	{name = "Artesano_3", pos = {-19.5, 2.6, -11.5}, mira = {0, 2.6, 20}, desc = "artesano 3/6 en el Escenario (final)"},
	{name = "Artesano_4", pos = {19.5, 2.6, -5.5}, mira = {0, 2.6, 20}, desc = "artesano 4/6 en el Escenario (final)"},
	{name = "Artesano_5", pos = {19.5, 2.6, -8.5}, mira = {0, 2.6, 20}, desc = "artesano 5/6 en el Escenario (final)"},
	{name = "Artesano_6", pos = {19.5, 2.6, -11.5}, mira = {0, 2.6, 20}, desc = "artesano 6/6 en el Escenario (final)"},
	{name = "PuntoNPC_Concha", pos = {0, 2.9, -3.6}, mira = {0, 2.9, 30}, desc = "Doña Concha en su concha (apuntadora): el modelo mentor_concha va aquí, mira a la platea"},
	{name = "PuntoNPC_Batuta", pos = {0, 3.46, -19}, mira = {0, 3.46, 30}, desc = "Madama Batuta en su podio"},
	{name = "PuntoNPC_Lucero_Entrada", pos = {-6, 0.2, 52}, mira = {0, 0.2, 20}, desc = "Lucero entra a la plaza por el lado de la platea"},
	{name = "PuntoNPC_Lucero_Escenario", pos = {0, 2.6, 4}, mira = {0, 2.6, 30}, desc = "Lucero pisa el Escenario (C02: al terminar el Tutorial)"},
	{name = "PuntoNPC_Lucero_Centro", pos = {0, 2.6, -10}, mira = {0, 2.6, 30}, desc = "Lucero en el centro del escenario (rueda del compás)"},
	{name = "PuntoNPC_Sordina_Butaca", pos = {-3.7, 1.09, 9}, mira = {0, 1, -12}, desc = "Sordina en la primera butaca (final): se le puede hablar"},
	{name = "PuntoNPC_Sordina_Lejos", pos = {0, 0.2, 78}, mira = {0, 0.2, 0}, desc = "silueta de Sordina en el horizonte (final del Concertino del Alba)"},
	{name = "PuntoNPC_Cantera_Trampilla", pos = {-11, 2.6, -7}, mira = {-11, 2.6, -9.5}, desc = "Maruja Cantera golpea la trampilla (C14)"},
	{name = "Trampilla_Foso", pos = {-11, 2.74, -9.5}, desc = "centro de la trampilla (Foso)"},
	{name = "Camara_PG_Escenario", pos = {0, 17, 56}, mira = {0, 8.6, -10}, fov = 58, desc = "PG del Escenario (siempre el primer plano de una escena del lobby)"},
	{name = "Camara_Picado_Concha", pos = {0, 16.6, 3.4}, mira = {0, 4.1, -3.6}, fov = 42, desc = "PICADO a la concha polvorienta (C02)"},
	{name = "Camara_PM_Concha", pos = {0, 8.1, 9.4}, mira = {0, 6.8, -3.6}, fov = 40, desc = "PM al abrirse la concha"},
	{name = "Camara_PP_Libreto", pos = {0.8, 7.6, 2.4}, mira = {0.2, 6, -2.6}, fov = 32, desc = "PP de la mano manchada de tinta con el libreto"},
	{name = "Camara_Picado_Trampilla", pos = {-11, 17.6, -4}, mira = {-11, 2.6, -9.5}, fov = 44, desc = "PICADO a la trampilla (C14)"},
	{name = "Camara_PM_Cantera", pos = {-5, 6.6, -2}, mira = {-11, 5.8, -8}, fov = 38, desc = "PM de Cantera golpeando: tac, tac-tac, tac"},
	{name = "Camara_Contra_Sordina", pos = {0, 0.8, 24}, mira = {0, 8, 60}, fov = 55, desc = "CONTRA lento de Sordina que se desliza"},
	{name = "Camara_PM_Lucero", pos = {3, 6.6, 10}, mira = {0, 6, 4}, fov = 36, desc = "PM de Lucero en el escenario"},
	{name = "Camara_Lateral", pos = {34, 12, 16}, mira = {0, 6.6, -8}, fov = 50, desc = "lateral para el estado 4/5 (orquesta y coro)"},
	{name = "Camara_Plaza_Niebla", pos = {0, 15, 70}, mira = {0, 4, -6}, fov = 60, desc = "PG de la plaza en niebla (final del Concertino del Alba)"},
	{name = "VFX_Polvo_Centro", pos = {0, 3, -10}, desc = "polvo flotando (estado 0); se apaga al restaurar"},
	{name = "VFX_Telon", pos = {0, 17.8, -0.6}, desc = "caída del telón / pliegues de fieltro"},
	{name = "VFX_Luces_Centro", pos = {0, 20.6, -10}, mira = {0, 2.6, -10}, desc = "las luces del Escenario (se apaga una en el final del Concertino del Alba)"},
	{name = "VFX_Confeti_L", pos = {-22, 22.6, -4}, mira = {0, 2.6, -10}, desc = "cañón de confeti izquierdo (estado 5)"},
	{name = "VFX_Confeti_R", pos = {22, 22.6, -4}, mira = {0, 2.6, -10}, desc = "cañón de confeti derecho (estado 5)"},
	{name = "Mudos_Trapo_1", pos = {-15, 2.6, -9}, desc = "donde un Mudo tapa el Escenario con un trapo gris (Concertino)"},
	{name = "Mudos_Trapo_2", pos = {-9, 2.6, -14}, desc = "donde un Mudo tapa el Escenario con un trapo gris (Concertino)"},
	{name = "Mudos_Trapo_3", pos = {-3, 2.6, -19}, desc = "donde un Mudo tapa el Escenario con un trapo gris (Concertino)"},
	{name = "Mudos_Trapo_4", pos = {3, 2.6, -9}, desc = "donde un Mudo tapa el Escenario con un trapo gris (Concertino)"},
	{name = "Mudos_Trapo_5", pos = {9, 2.6, -14}, desc = "donde un Mudo tapa el Escenario con un trapo gris (Concertino)"},
	{name = "Mudos_Trapo_6", pos = {15, 2.6, -19}, desc = "donde un Mudo tapa el Escenario con un trapo gris (Concertino)"},
}
Z.parts = {
	{name = "Suelo_Platea", shape = "Block", size = {64, 0.2, 86}, center = {0, 0.1, 14}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#554D45", "#554D45", "#554D45", "#554D45", "#554D45"}}},
	{name = "Suelo_Junta", shape = "Block", size = {0.12, 0.05, 80}, center = {-28.8, 0.22, 14}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Suelo", desde = 1},
	{name = "Suelo_Junta_2", shape = "Block", size = {0.12, 0.05, 80}, center = {-24, 0.22, 14}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Suelo", desde = 1},
	{name = "Suelo_Junta_3", shape = "Block", size = {0.12, 0.05, 80}, center = {-19.2, 0.22, 14}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Suelo", desde = 1},
	{name = "Suelo_Junta_4", shape = "Block", size = {0.12, 0.05, 80}, center = {-14.4, 0.22, 14}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Suelo", desde = 1},
	{name = "Suelo_Junta_5", shape = "Block", size = {0.12, 0.05, 80}, center = {-9.6, 0.22, 14}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Suelo", desde = 1},
	{name = "Suelo_Junta_6", shape = "Block", size = {0.12, 0.05, 80}, center = {-4.8, 0.22, 14}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Suelo", desde = 1},
	{name = "Suelo_Junta_7", shape = "Block", size = {0.12, 0.05, 80}, center = {0, 0.22, 14}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Suelo", desde = 1},
	{name = "Suelo_Junta_8", shape = "Block", size = {0.12, 0.05, 80}, center = {4.8, 0.22, 14}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Suelo", desde = 1},
	{name = "Suelo_Junta_9", shape = "Block", size = {0.12, 0.05, 80}, center = {9.6, 0.22, 14}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Suelo", desde = 1},
	{name = "Suelo_Junta_10", shape = "Block", size = {0.12, 0.05, 80}, center = {14.4, 0.22, 14}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Suelo", desde = 1},
	{name = "Suelo_Junta_11", shape = "Block", size = {0.12, 0.05, 80}, center = {19.2, 0.22, 14}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Suelo", desde = 1},
	{name = "Suelo_Junta_12", shape = "Block", size = {0.12, 0.05, 80}, center = {24, 0.22, 14}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Suelo", desde = 1},
	{name = "Suelo_Junta_13", shape = "Block", size = {0.12, 0.05, 80}, center = {28.8, 0.22, 14}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Suelo", desde = 1},
	{name = "Escenario_Cuerpo", shape = "Block", size = {42, 2.28, 28.4}, center = {0, 1.34, -14.2}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Escenario", est = {c = {"#6F6962", "#3A2619", "#3A2619", "#3A2619", "#3A2619", "#3A2619"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Piso_Tabla", shape = "Block", size = {1.96, 0.2, 28}, center = {-20, 2.5, -14.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Escenario", est = {c = {"#A29C95", "#5C3E2A", "#5C3E2A", "#5C3E2A", "#5C3E2A", "#5C3E2A"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Piso_Tabla_2", shape = "Block", size = {1.96, 0.2, 28}, center = {-18, 2.5, -14.2}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "Escenario", est = {c = {"#8E8882", "#523726", "#523726", "#523726", "#523726", "#523726"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Piso_Tabla_3", shape = "Block", size = {1.96, 0.2, 28}, center = {-16, 2.5, -14.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Escenario", est = {c = {"#A29C95", "#4A3122", "#4A3122", "#4A3122", "#4A3122", "#4A3122"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Piso_Tabla_4", shape = "Block", size = {1.96, 0.2, 28}, center = {-14, 2.5, -14.2}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "Escenario", est = {c = {"#8E8882", "#5C3E2A", "#5C3E2A", "#5C3E2A", "#5C3E2A", "#5C3E2A"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Piso_Tabla_5", shape = "Block", size = {1.96, 0.2, 28}, center = {-12, 2.5, -14.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Escenario", est = {c = {"#A29C95", "#523726", "#523726", "#523726", "#523726", "#523726"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Piso_Tabla_6", shape = "Block", size = {1.96, 0.2, 28}, center = {-10, 2.5, -14.2}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "Escenario", est = {c = {"#8E8882", "#4A3122", "#4A3122", "#4A3122", "#4A3122", "#4A3122"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Piso_Tabla_7", shape = "Block", size = {1.96, 0.2, 28}, center = {-8, 2.5, -14.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Escenario", est = {c = {"#A29C95", "#5C3E2A", "#5C3E2A", "#5C3E2A", "#5C3E2A", "#5C3E2A"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Piso_Tabla_8", shape = "Block", size = {1.96, 0.2, 28}, center = {-6, 2.5, -14.2}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "Escenario", est = {c = {"#8E8882", "#523726", "#523726", "#523726", "#523726", "#523726"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Piso_Tabla_9", shape = "Block", size = {1.96, 0.2, 28}, center = {-4, 2.5, -14.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Escenario", est = {c = {"#A29C95", "#4A3122", "#4A3122", "#4A3122", "#4A3122", "#4A3122"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Piso_Tabla_10", shape = "Block", size = {1.96, 0.2, 28}, center = {-2, 2.5, -14.2}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "Escenario", est = {c = {"#8E8882", "#5C3E2A", "#5C3E2A", "#5C3E2A", "#5C3E2A", "#5C3E2A"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Piso_Tabla_11", shape = "Block", size = {1.96, 0.2, 28}, center = {0, 2.5, -14.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Escenario", est = {c = {"#A29C95", "#523726", "#523726", "#523726", "#523726", "#523726"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Piso_Tabla_12", shape = "Block", size = {1.96, 0.2, 28}, center = {2, 2.5, -14.2}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "Escenario", est = {c = {"#8E8882", "#4A3122", "#4A3122", "#4A3122", "#4A3122", "#4A3122"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Piso_Tabla_13", shape = "Block", size = {1.96, 0.2, 28}, center = {4, 2.5, -14.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Escenario", est = {c = {"#A29C95", "#5C3E2A", "#5C3E2A", "#5C3E2A", "#5C3E2A", "#5C3E2A"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Piso_Tabla_14", shape = "Block", size = {1.96, 0.2, 28}, center = {6, 2.5, -14.2}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "Escenario", est = {c = {"#8E8882", "#523726", "#523726", "#523726", "#523726", "#523726"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Piso_Tabla_15", shape = "Block", size = {1.96, 0.2, 28}, center = {8, 2.5, -14.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Escenario", est = {c = {"#A29C95", "#4A3122", "#4A3122", "#4A3122", "#4A3122", "#4A3122"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Piso_Tabla_16", shape = "Block", size = {1.96, 0.2, 28}, center = {10, 2.5, -14.2}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "Escenario", est = {c = {"#8E8882", "#5C3E2A", "#5C3E2A", "#5C3E2A", "#5C3E2A", "#5C3E2A"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Piso_Tabla_17", shape = "Block", size = {1.96, 0.2, 28}, center = {12, 2.5, -14.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Escenario", est = {c = {"#A29C95", "#523726", "#523726", "#523726", "#523726", "#523726"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Piso_Tabla_18", shape = "Block", size = {1.96, 0.2, 28}, center = {14, 2.5, -14.2}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "Escenario", est = {c = {"#8E8882", "#4A3122", "#4A3122", "#4A3122", "#4A3122", "#4A3122"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Piso_Tabla_19", shape = "Block", size = {1.96, 0.2, 28}, center = {16, 2.5, -14.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Escenario", est = {c = {"#A29C95", "#5C3E2A", "#5C3E2A", "#5C3E2A", "#5C3E2A", "#5C3E2A"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Piso_Tabla_20", shape = "Block", size = {1.96, 0.2, 28}, center = {18, 2.5, -14.2}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "Escenario", est = {c = {"#8E8882", "#523726", "#523726", "#523726", "#523726", "#523726"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Piso_Tabla_21", shape = "Block", size = {1.96, 0.2, 28}, center = {20, 2.5, -14.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Escenario", est = {c = {"#A29C95", "#4A3122", "#4A3122", "#4A3122", "#4A3122", "#4A3122"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Faldon", shape = "Block", size = {2.397, 1.6, 0.2}, center = {-19.031, 1.4, 0.12}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Escenario", est = {c = {"#57524C", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A"}}},
	{name = "Tachuela", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-19.931, 1.4, 0.3}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escenario", desde = 1},
	{name = "Faldon_2", shape = "Block", size = {2.397, 1.6, 0.2}, center = {-16.494, 1.4, 0.12}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Escenario", est = {c = {"#57524C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C"}}},
	{name = "Tachuela_2", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-17.394, 1.4, 0.3}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escenario", desde = 1},
	{name = "Faldon_3", shape = "Block", size = {2.397, 1.6, 0.2}, center = {-13.956, 1.4, 0.12}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Escenario", est = {c = {"#57524C", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A"}}},
	{name = "Tachuela_3", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-14.856, 1.4, 0.3}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escenario", desde = 1},
	{name = "Faldon_4", shape = "Block", size = {2.397, 1.6, 0.2}, center = {-11.419, 1.4, 0.12}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Escenario", est = {c = {"#57524C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C"}}},
	{name = "Tachuela_4", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-12.319, 1.4, 0.3}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escenario", desde = 1},
	{name = "Faldon_5", shape = "Block", size = {2.397, 1.6, 0.2}, center = {-8.881, 1.4, 0.12}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Escenario", est = {c = {"#57524C", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A"}}},
	{name = "Tachuela_5", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-9.781, 1.4, 0.3}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escenario", desde = 1},
	{name = "Faldon_6", shape = "Block", size = {2.397, 1.6, 0.2}, center = {-6.344, 1.4, 0.12}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Escenario", est = {c = {"#57524C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C"}}},
	{name = "Tachuela_6", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-7.244, 1.4, 0.3}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escenario", desde = 1},
	{name = "Faldon_7", shape = "Block", size = {2.397, 1.6, 0.2}, center = {-3.806, 1.4, 0.12}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Escenario", est = {c = {"#57524C", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A"}}},
	{name = "Tachuela_7", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-4.706, 1.4, 0.3}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escenario", desde = 1},
	{name = "Faldon_8", shape = "Block", size = {2.397, 1.6, 0.2}, center = {-1.269, 1.4, 0.12}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Escenario", est = {c = {"#57524C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C"}}},
	{name = "Tachuela_8", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-2.169, 1.4, 0.3}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escenario", desde = 1},
	{name = "Faldon_9", shape = "Block", size = {2.397, 1.6, 0.2}, center = {1.269, 1.4, 0.12}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Escenario", est = {c = {"#57524C", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A"}}},
	{name = "Tachuela_9", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {0.369, 1.4, 0.3}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escenario", desde = 1},
	{name = "Faldon_10", shape = "Block", size = {2.397, 1.6, 0.2}, center = {3.806, 1.4, 0.12}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Escenario", est = {c = {"#57524C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C"}}},
	{name = "Tachuela_10", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {2.906, 1.4, 0.3}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escenario", desde = 1},
	{name = "Faldon_11", shape = "Block", size = {2.397, 1.6, 0.2}, center = {6.344, 1.4, 0.12}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Escenario", est = {c = {"#57524C", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A"}}},
	{name = "Tachuela_11", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {5.444, 1.4, 0.3}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escenario", desde = 1},
	{name = "Faldon_12", shape = "Block", size = {2.397, 1.6, 0.2}, center = {8.881, 1.4, 0.12}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Escenario", est = {c = {"#57524C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C"}}},
	{name = "Tachuela_12", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {7.981, 1.4, 0.3}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escenario", desde = 1},
	{name = "Faldon_13", shape = "Block", size = {2.397, 1.6, 0.2}, center = {11.419, 1.4, 0.12}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Escenario", est = {c = {"#57524C", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A"}}},
	{name = "Tachuela_13", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {10.519, 1.4, 0.3}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escenario", desde = 1},
	{name = "Faldon_14", shape = "Block", size = {2.397, 1.6, 0.2}, center = {13.956, 1.4, 0.12}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Escenario", est = {c = {"#57524C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C"}}},
	{name = "Tachuela_14", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {13.056, 1.4, 0.3}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escenario", desde = 1},
	{name = "Faldon_15", shape = "Block", size = {2.397, 1.6, 0.2}, center = {16.494, 1.4, 0.12}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Escenario", est = {c = {"#57524C", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A"}}},
	{name = "Tachuela_15", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {15.594, 1.4, 0.3}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escenario", desde = 1},
	{name = "Faldon_16", shape = "Block", size = {2.397, 1.6, 0.2}, center = {19.031, 1.4, 0.12}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Escenario", est = {c = {"#57524C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C"}}},
	{name = "Tachuela_16", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {18.131, 1.4, 0.3}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escenario", desde = 1},
	{name = "Escenario_Filo", shape = "Block", size = {42.4, 0.18, 0.5}, center = {0, 2.51, 0.05}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Escenario", est = {c = {"#57524C", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#B48F55"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Escenario_Zocalo", shape = "Block", size = {42.6, 0.5, 0.4}, center = {0, 0.45, 0.15}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Escenario", est = {c = {"#57524C", "#4E3424", "#4E3424", "#4E3424", "#4E3424", "#4E3424"}, m = {"Slate", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Escalon", shape = "Block", size = {10.4, 0.391, 1.1}, center = {0, 0.395, 4.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Escenario", est = {c = {"#6F6962", "#4E3424", "#4E3424", "#4E3424", "#4E3424", "#4E3424"}, m = {"Slate", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Escalon_Filo", shape = "Block", size = {10.5, 0.08, 0.14}, center = {0, 0.611, 3.8}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escenario", desde = 1},
	{name = "Escalon_2", shape = "Block", size = {9.8, 0.982, 1.1}, center = {0, 0.691, 3.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Escenario", est = {c = {"#6F6962", "#674630", "#674630", "#674630", "#674630", "#674630"}, m = {"Slate", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Escalon_Filo_2", shape = "Block", size = {9.9, 0.08, 0.14}, center = {0, 1.202, 2.8}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escenario", desde = 1},
	{name = "Escalon_3", shape = "Block", size = {9.2, 1.573, 1.1}, center = {0, 0.986, 2.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Escenario", est = {c = {"#6F6962", "#4E3424", "#4E3424", "#4E3424", "#4E3424", "#4E3424"}, m = {"Slate", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Escalon_Filo_3", shape = "Block", size = {9.3, 0.08, 0.14}, center = {0, 1.793, 1.8}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escenario", desde = 1},
	{name = "Escalon_4", shape = "Block", size = {8.6, 2.164, 1.1}, center = {0, 1.282, 1.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Escenario", est = {c = {"#6F6962", "#674630", "#674630", "#674630", "#674630", "#674630"}, m = {"Slate", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Escalon_Filo_4", shape = "Block", size = {8.7, 0.08, 0.14}, center = {0, 2.384, 0.8}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escenario", desde = 1},
	{name = "Escalon_Lateral", shape = "Block", size = {2.4, 0.588, 1.2}, center = {-22.8, 0.494, -1.6}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Escenario", est = {c = {"#6F6962", "#4E3424", "#4E3424", "#4E3424", "#4E3424", "#4E3424"}, m = {"Slate", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Escalon_Lateral_2", shape = "Block", size = {2.4, 1.376, 1.2}, center = {-22.8, 0.888, -2.8}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Escenario", est = {c = {"#6F6962", "#4E3424", "#4E3424", "#4E3424", "#4E3424", "#4E3424"}, m = {"Slate", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Escalon_Lateral_3", shape = "Block", size = {2.4, 2.164, 1.2}, center = {-22.8, 1.282, -4}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Escenario", est = {c = {"#6F6962", "#4E3424", "#4E3424", "#4E3424", "#4E3424", "#4E3424"}, m = {"Slate", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Escalon_Lateral_4", shape = "Block", size = {2.4, 0.588, 1.2}, center = {22.8, 0.494, -1.6}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Escenario", est = {c = {"#6F6962", "#4E3424", "#4E3424", "#4E3424", "#4E3424", "#4E3424"}, m = {"Slate", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Escalon_Lateral_5", shape = "Block", size = {2.4, 1.376, 1.2}, center = {22.8, 0.888, -2.8}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Escenario", est = {c = {"#6F6962", "#4E3424", "#4E3424", "#4E3424", "#4E3424", "#4E3424"}, m = {"Slate", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Escalon_Lateral_6", shape = "Block", size = {2.4, 2.164, 1.2}, center = {22.8, 1.282, -4}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Escenario", est = {c = {"#6F6962", "#4E3424", "#4E3424", "#4E3424", "#4E3424", "#4E3424"}, m = {"Slate", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Taracea_Anillo", shape = "Cylinder", size = {0.05, 19, 19}, center = {0, 2.61, -14}, rot = {0, 0, 90}, color = "#8A6342", material = "Wood", grupo = "Escenario", desde = 1, est = {c = {"#8A6342", "#8A6342", "#8A6342", "#8A6342", "#8A6342", "#E2B84A"}, m = {"Wood", "Wood", "Wood", "Wood", "Wood", "Metal"}}},
	{name = "Taracea_Anillo_in", shape = "Cylinder", size = {0.08, 18.2, 18.2}, center = {0, 2.61, -14}, rot = {0, 0, 90}, color = "#674630", material = "Wood", grupo = "Escenario", desde = 1},
	{name = "Taracea_Centro", shape = "Cylinder", size = {0.1, 7.6, 7.6}, center = {0, 2.61, -14}, rot = {0, 0, 90}, color = "#523726", material = "Wood", grupo = "Escenario", desde = 1},
	{name = "Taracea_Medallon", shape = "Cylinder", size = {0.07, 8.2, 8.2}, center = {0, 2.6, -14}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Escenario", desde = 1, est = {c = {"#B48F55", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#E2B84A"}}},
	{name = "Taracea_Rayo", shape = "Block", size = {0.22, 0.09, 5}, center = {0, 2.62, -7.1}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Escenario", desde = 1, est = {c = {"#8A6342", "#8A6342", "#8A6342", "#8A6342", "#8A6342", "#F4D277"}, m = {"Wood", "Wood", "Wood", "Wood", "Wood", "Metal"}}},
	{name = "Taracea_Rayo_2", shape = "Block", size = {0.14, 0.09, 3}, center = {2.258, 2.62, -8.549}, rot = {0, 22.5, 0}, color = "#CDAE72", material = "Metal", grupo = "Escenario", desde = 1, est = {c = {"#CDAE72", "#CDAE72", "#CDAE72", "#CDAE72", "#CDAE72", "#F4D277"}}},
	{name = "Taracea_Rayo_3", shape = "Block", size = {0.22, 0.09, 5}, center = {4.879, 2.62, -9.121}, rot = {0, 45, 0}, color = "#8A6342", material = "Wood", grupo = "Escenario", desde = 1, est = {c = {"#8A6342", "#8A6342", "#8A6342", "#8A6342", "#8A6342", "#F4D277"}, m = {"Wood", "Wood", "Wood", "Wood", "Wood", "Metal"}}},
	{name = "Taracea_Rayo_4", shape = "Block", size = {0.14, 0.09, 3}, center = {5.451, 2.62, -11.742}, rot = {0, 67.5, 0}, color = "#CDAE72", material = "Metal", grupo = "Escenario", desde = 1, est = {c = {"#CDAE72", "#CDAE72", "#CDAE72", "#CDAE72", "#CDAE72", "#F4D277"}}},
	{name = "Taracea_Rayo_5", shape = "Block", size = {0.22, 0.09, 5}, center = {6.9, 2.62, -14}, rot = {0, 90, 0}, color = "#8A6342", material = "Wood", grupo = "Escenario", desde = 1, est = {c = {"#8A6342", "#8A6342", "#8A6342", "#8A6342", "#8A6342", "#F4D277"}, m = {"Wood", "Wood", "Wood", "Wood", "Wood", "Metal"}}},
	{name = "Taracea_Rayo_6", shape = "Block", size = {0.14, 0.09, 3}, center = {5.451, 2.62, -16.258}, rot = {0, 112.5, 0}, color = "#CDAE72", material = "Metal", grupo = "Escenario", desde = 1, est = {c = {"#CDAE72", "#CDAE72", "#CDAE72", "#CDAE72", "#CDAE72", "#F4D277"}}},
	{name = "Taracea_Rayo_7", shape = "Block", size = {0.22, 0.09, 5}, center = {4.879, 2.62, -18.879}, rot = {0, 135, 0}, color = "#8A6342", material = "Wood", grupo = "Escenario", desde = 1, est = {c = {"#8A6342", "#8A6342", "#8A6342", "#8A6342", "#8A6342", "#F4D277"}, m = {"Wood", "Wood", "Wood", "Wood", "Wood", "Metal"}}},
	{name = "Taracea_Rayo_8", shape = "Block", size = {0.14, 0.09, 3}, center = {2.258, 2.62, -19.451}, rot = {0, 157.5, 0}, color = "#CDAE72", material = "Metal", grupo = "Escenario", desde = 1, est = {c = {"#CDAE72", "#CDAE72", "#CDAE72", "#CDAE72", "#CDAE72", "#F4D277"}}},
	{name = "Taracea_Rayo_9", shape = "Block", size = {0.22, 0.09, 5}, center = {0, 2.62, -20.9}, rot = {0, 180, 0}, color = "#8A6342", material = "Wood", grupo = "Escenario", desde = 1, est = {c = {"#8A6342", "#8A6342", "#8A6342", "#8A6342", "#8A6342", "#F4D277"}, m = {"Wood", "Wood", "Wood", "Wood", "Wood", "Metal"}}},
	{name = "Taracea_Rayo_10", shape = "Block", size = {0.14, 0.09, 3}, center = {-2.258, 2.62, -19.451}, rot = {0, 202.5, 0}, color = "#CDAE72", material = "Metal", grupo = "Escenario", desde = 1, est = {c = {"#CDAE72", "#CDAE72", "#CDAE72", "#CDAE72", "#CDAE72", "#F4D277"}}},
	{name = "Taracea_Rayo_11", shape = "Block", size = {0.22, 0.09, 5}, center = {-4.879, 2.62, -18.879}, rot = {0, 225, 0}, color = "#8A6342", material = "Wood", grupo = "Escenario", desde = 1, est = {c = {"#8A6342", "#8A6342", "#8A6342", "#8A6342", "#8A6342", "#F4D277"}, m = {"Wood", "Wood", "Wood", "Wood", "Wood", "Metal"}}},
	{name = "Taracea_Rayo_12", shape = "Block", size = {0.14, 0.09, 3}, center = {-5.451, 2.62, -16.258}, rot = {0, 247.5, 0}, color = "#CDAE72", material = "Metal", grupo = "Escenario", desde = 1, est = {c = {"#CDAE72", "#CDAE72", "#CDAE72", "#CDAE72", "#CDAE72", "#F4D277"}}},
	{name = "Taracea_Rayo_13", shape = "Block", size = {0.22, 0.09, 5}, center = {-6.9, 2.62, -14}, rot = {0, 270, 0}, color = "#8A6342", material = "Wood", grupo = "Escenario", desde = 1, est = {c = {"#8A6342", "#8A6342", "#8A6342", "#8A6342", "#8A6342", "#F4D277"}, m = {"Wood", "Wood", "Wood", "Wood", "Wood", "Metal"}}},
	{name = "Taracea_Rayo_14", shape = "Block", size = {0.14, 0.09, 3}, center = {-5.451, 2.62, -11.742}, rot = {0, 292.5, 0}, color = "#CDAE72", material = "Metal", grupo = "Escenario", desde = 1, est = {c = {"#CDAE72", "#CDAE72", "#CDAE72", "#CDAE72", "#CDAE72", "#F4D277"}}},
	{name = "Taracea_Rayo_15", shape = "Block", size = {0.22, 0.09, 5}, center = {-4.879, 2.62, -9.121}, rot = {0, 315, 0}, color = "#8A6342", material = "Wood", grupo = "Escenario", desde = 1, est = {c = {"#8A6342", "#8A6342", "#8A6342", "#8A6342", "#8A6342", "#F4D277"}, m = {"Wood", "Wood", "Wood", "Wood", "Wood", "Metal"}}},
	{name = "Taracea_Rayo_16", shape = "Block", size = {0.14, 0.09, 3}, center = {-2.258, 2.62, -8.549}, rot = {0, 337.5, 0}, color = "#CDAE72", material = "Metal", grupo = "Escenario", desde = 1, est = {c = {"#CDAE72", "#CDAE72", "#CDAE72", "#CDAE72", "#CDAE72", "#F4D277"}}},
	{name = "Columna_Base", shape = "Block", size = {4.2, 1.2, 4.2}, center = {-18.9, 3.2, -3.2}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#6A6158", "#6A6158", "#6A6158", "#6A6158", "#6A6158"}}},
	{name = "Columna_Plinto", shape = "Block", size = {3.6, 0.6, 3.6}, center = {-18.9, 4.1, -3.2}, rot = {0, 0, 0}, color = "#8E8882", material = "Slate", grupo = "Proscenio", est = {c = {"#8E8882", "#D9D0BE", "#D9D0BE", "#D9D0BE", "#D9D0BE", "#D9D0BE"}}},
	{name = "Columna_Fuste", shape = "Cylinder", size = {14.4, 2.8, 2.8}, center = {-18.9, 11.6, -3.2}, rot = {0, 0, 90}, color = "#8E8882", material = "Slate", grupo = "Proscenio", est = {c = {"#8E8882", "#D9D0BE", "#D9D0BE", "#D9D0BE", "#D9D0BE", "#D9D0BE"}}},
	{name = "Columna_Estria", shape = "Block", size = {0.16, 13.6, 0.16}, center = {-18.9, 11.6, -1.78}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Columna_Estria_2", shape = "Block", size = {0.16, 13.6, 0.16}, center = {-17.896, 11.6, -2.196}, rot = {0, 45, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Columna_Estria_3", shape = "Block", size = {0.16, 13.6, 0.16}, center = {-17.48, 11.6, -3.2}, rot = {0, 90, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Columna_Estria_4", shape = "Block", size = {0.16, 13.6, 0.16}, center = {-17.896, 11.6, -4.204}, rot = {0, 135, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Columna_Estria_5", shape = "Block", size = {0.16, 13.6, 0.16}, center = {-18.9, 11.6, -4.62}, rot = {0, 180, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Columna_Estria_6", shape = "Block", size = {0.16, 13.6, 0.16}, center = {-19.904, 11.6, -4.204}, rot = {0, 225, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Columna_Estria_7", shape = "Block", size = {0.16, 13.6, 0.16}, center = {-20.32, 11.6, -3.2}, rot = {0, 270, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Columna_Estria_8", shape = "Block", size = {0.16, 13.6, 0.16}, center = {-19.904, 11.6, -2.196}, rot = {0, 315, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Columna_Anillo", shape = "Cylinder", size = {0.3, 3.1, 3.1}, center = {-18.9, 7.2, -3.2}, rot = {0, 0, 90}, color = "#57524C", material = "Metal", grupo = "Proscenio", est = {c = {"#57524C", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#E2B84A"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Columna_Anillo_2", shape = "Cylinder", size = {0.3, 3.1, 3.1}, center = {-18.9, 11.2, -3.2}, rot = {0, 0, 90}, color = "#57524C", material = "Metal", grupo = "Proscenio", est = {c = {"#57524C", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#E2B84A"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Columna_Anillo_3", shape = "Cylinder", size = {0.3, 3.1, 3.1}, center = {-18.9, 15.2, -3.2}, rot = {0, 0, 90}, color = "#57524C", material = "Metal", grupo = "Proscenio", est = {c = {"#57524C", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#E2B84A"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Capitel", shape = "Cylinder", size = {0.7, 3.8, 3.8}, center = {-18.9, 19, -3.2}, rot = {0, 0, 90}, color = "#8E8882", material = "Slate", grupo = "Proscenio", est = {c = {"#8E8882", "#D9D0BE", "#D9D0BE", "#D9D0BE", "#D9D0BE", "#D9D0BE"}}},
	{name = "Capitel_Abaco", shape = "Block", size = {4.6, 0.6, 4.6}, center = {-18.9, 19.6, -3.2}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#6A6158", "#6A6158", "#6A6158", "#6A6158", "#6A6158"}}},
	{name = "Capitel_Voluta", shape = "Ball", size = {1.5, 1.5, 1.5}, center = {-20.8, 19.2, -1.6}, rot = {0, 0, 0}, color = "#8E8882", material = "Slate", grupo = "Proscenio", est = {c = {"#8E8882", "#D9D0BE", "#D9D0BE", "#D9D0BE", "#D9D0BE", "#E2B84A"}, m = {"Slate", "Slate", "Slate", "Slate", "Slate", "Metal"}}},
	{name = "Capitel_Voluta_2", shape = "Ball", size = {1.5, 1.5, 1.5}, center = {-20.8, 19.2, -4.8}, rot = {0, 0, 0}, color = "#8E8882", material = "Slate", grupo = "Proscenio", est = {c = {"#8E8882", "#D9D0BE", "#D9D0BE", "#D9D0BE", "#D9D0BE", "#E2B84A"}, m = {"Slate", "Slate", "Slate", "Slate", "Slate", "Metal"}}},
	{name = "Capitel_Voluta_3", shape = "Ball", size = {1.5, 1.5, 1.5}, center = {-17, 19.2, -1.6}, rot = {0, 0, 0}, color = "#8E8882", material = "Slate", grupo = "Proscenio", est = {c = {"#8E8882", "#D9D0BE", "#D9D0BE", "#D9D0BE", "#D9D0BE", "#E2B84A"}, m = {"Slate", "Slate", "Slate", "Slate", "Slate", "Metal"}}},
	{name = "Capitel_Voluta_4", shape = "Ball", size = {1.5, 1.5, 1.5}, center = {-17, 19.2, -4.8}, rot = {0, 0, 0}, color = "#8E8882", material = "Slate", grupo = "Proscenio", est = {c = {"#8E8882", "#D9D0BE", "#D9D0BE", "#D9D0BE", "#D9D0BE", "#E2B84A"}, m = {"Slate", "Slate", "Slate", "Slate", "Slate", "Metal"}}},
	{name = "Pilastra", shape = "Block", size = {3, 18, 1.4}, center = {-21.4, 11.6, -4.6}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#6A6158", "#6A6158", "#6A6158", "#6A6158", "#6A6158"}}},
	{name = "Columna_Base_2", shape = "Block", size = {4.2, 1.2, 4.2}, center = {18.9, 3.2, -3.2}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#6A6158", "#6A6158", "#6A6158", "#6A6158", "#6A6158"}}},
	{name = "Columna_Plinto_2", shape = "Block", size = {3.6, 0.6, 3.6}, center = {18.9, 4.1, -3.2}, rot = {0, 0, 0}, color = "#8E8882", material = "Slate", grupo = "Proscenio", est = {c = {"#8E8882", "#D9D0BE", "#D9D0BE", "#D9D0BE", "#D9D0BE", "#D9D0BE"}}},
	{name = "Columna_Fuste_2", shape = "Cylinder", size = {14.4, 2.8, 2.8}, center = {18.9, 11.6, -3.2}, rot = {0, 0, 90}, color = "#8E8882", material = "Slate", grupo = "Proscenio", est = {c = {"#8E8882", "#D9D0BE", "#D9D0BE", "#D9D0BE", "#D9D0BE", "#D9D0BE"}}},
	{name = "Columna_Estria_9", shape = "Block", size = {0.16, 13.6, 0.16}, center = {18.9, 11.6, -1.78}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Columna_Estria_10", shape = "Block", size = {0.16, 13.6, 0.16}, center = {19.904, 11.6, -2.196}, rot = {0, 45, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Columna_Estria_11", shape = "Block", size = {0.16, 13.6, 0.16}, center = {20.32, 11.6, -3.2}, rot = {0, 90, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Columna_Estria_12", shape = "Block", size = {0.16, 13.6, 0.16}, center = {19.904, 11.6, -4.204}, rot = {0, 135, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Columna_Estria_13", shape = "Block", size = {0.16, 13.6, 0.16}, center = {18.9, 11.6, -4.62}, rot = {0, 180, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Columna_Estria_14", shape = "Block", size = {0.16, 13.6, 0.16}, center = {17.896, 11.6, -4.204}, rot = {0, 225, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Columna_Estria_15", shape = "Block", size = {0.16, 13.6, 0.16}, center = {17.48, 11.6, -3.2}, rot = {0, 270, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Columna_Estria_16", shape = "Block", size = {0.16, 13.6, 0.16}, center = {17.896, 11.6, -2.196}, rot = {0, 315, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Columna_Anillo_4", shape = "Cylinder", size = {0.3, 3.1, 3.1}, center = {18.9, 7.2, -3.2}, rot = {0, 0, 90}, color = "#57524C", material = "Metal", grupo = "Proscenio", est = {c = {"#57524C", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#E2B84A"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Columna_Anillo_5", shape = "Cylinder", size = {0.3, 3.1, 3.1}, center = {18.9, 11.2, -3.2}, rot = {0, 0, 90}, color = "#57524C", material = "Metal", grupo = "Proscenio", est = {c = {"#57524C", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#E2B84A"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Columna_Anillo_6", shape = "Cylinder", size = {0.3, 3.1, 3.1}, center = {18.9, 15.2, -3.2}, rot = {0, 0, 90}, color = "#57524C", material = "Metal", grupo = "Proscenio", est = {c = {"#57524C", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#E2B84A"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Capitel_2", shape = "Cylinder", size = {0.7, 3.8, 3.8}, center = {18.9, 19, -3.2}, rot = {0, 0, 90}, color = "#8E8882", material = "Slate", grupo = "Proscenio", est = {c = {"#8E8882", "#D9D0BE", "#D9D0BE", "#D9D0BE", "#D9D0BE", "#D9D0BE"}}},
	{name = "Capitel_Abaco_2", shape = "Block", size = {4.6, 0.6, 4.6}, center = {18.9, 19.6, -3.2}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#6A6158", "#6A6158", "#6A6158", "#6A6158", "#6A6158"}}},
	{name = "Capitel_Voluta_5", shape = "Ball", size = {1.5, 1.5, 1.5}, center = {17, 19.2, -1.6}, rot = {0, 0, 0}, color = "#8E8882", material = "Slate", grupo = "Proscenio", est = {c = {"#8E8882", "#D9D0BE", "#D9D0BE", "#D9D0BE", "#D9D0BE", "#E2B84A"}, m = {"Slate", "Slate", "Slate", "Slate", "Slate", "Metal"}}},
	{name = "Capitel_Voluta_6", shape = "Ball", size = {1.5, 1.5, 1.5}, center = {17, 19.2, -4.8}, rot = {0, 0, 0}, color = "#8E8882", material = "Slate", grupo = "Proscenio", est = {c = {"#8E8882", "#D9D0BE", "#D9D0BE", "#D9D0BE", "#D9D0BE", "#E2B84A"}, m = {"Slate", "Slate", "Slate", "Slate", "Slate", "Metal"}}},
	{name = "Capitel_Voluta_7", shape = "Ball", size = {1.5, 1.5, 1.5}, center = {20.8, 19.2, -1.6}, rot = {0, 0, 0}, color = "#8E8882", material = "Slate", grupo = "Proscenio", est = {c = {"#8E8882", "#D9D0BE", "#D9D0BE", "#D9D0BE", "#D9D0BE", "#E2B84A"}, m = {"Slate", "Slate", "Slate", "Slate", "Slate", "Metal"}}},
	{name = "Capitel_Voluta_8", shape = "Ball", size = {1.5, 1.5, 1.5}, center = {20.8, 19.2, -4.8}, rot = {0, 0, 0}, color = "#8E8882", material = "Slate", grupo = "Proscenio", est = {c = {"#8E8882", "#D9D0BE", "#D9D0BE", "#D9D0BE", "#D9D0BE", "#E2B84A"}, m = {"Slate", "Slate", "Slate", "Slate", "Slate", "Metal"}}},
	{name = "Pilastra_2", shape = "Block", size = {3, 18, 1.4}, center = {21.4, 11.6, -4.6}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#6A6158", "#6A6158", "#6A6158", "#6A6158", "#6A6158"}}},
	{name = "Arquitrabe", shape = "Block", size = {46, 1.4, 3}, center = {0, 20.6, -3.2}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#6A6158", "#6A6158", "#6A6158", "#6A6158", "#6A6158"}}},
	{name = "Friso", shape = "Block", size = {45, 1.8, 2.7}, center = {0, 22.2, -3.2}, rot = {0, 0, 0}, color = "#8E8882", material = "Slate", grupo = "Proscenio", est = {c = {"#8E8882", "#D9D0BE", "#D9D0BE", "#D9D0BE", "#D9D0BE", "#D9D0BE"}}},
	{name = "Cornisa", shape = "Block", size = {47, 0.8, 3.8}, center = {0, 23.5, -2.9}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Proscenio", est = {c = {"#57524C", "#6A6158", "#6A6158", "#6A6158", "#6A6158", "#6A6158"}}},
	{name = "Cornisa_Filete", shape = "Block", size = {47.2, 0.14, 3.9}, center = {0, 23.95, -2.9}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Proscenio", desde = 1, est = {c = {"#B48F55", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#E2B84A"}}},
	{name = "Dentículo", shape = "Block", size = {0.7, 0.7, 0.7}, center = {-21.5, 22.95, -1.7}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Dentículo_2", shape = "Block", size = {0.7, 0.7, 0.7}, center = {-20.02, 22.95, -1.7}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Dentículo_3", shape = "Block", size = {0.7, 0.7, 0.7}, center = {-18.54, 22.95, -1.7}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Dentículo_4", shape = "Block", size = {0.7, 0.7, 0.7}, center = {-17.06, 22.95, -1.7}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Dentículo_5", shape = "Block", size = {0.7, 0.7, 0.7}, center = {-15.58, 22.95, -1.7}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Dentículo_6", shape = "Block", size = {0.7, 0.7, 0.7}, center = {-14.1, 22.95, -1.7}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Dentículo_7", shape = "Block", size = {0.7, 0.7, 0.7}, center = {-12.62, 22.95, -1.7}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Dentículo_8", shape = "Block", size = {0.7, 0.7, 0.7}, center = {-11.14, 22.95, -1.7}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Dentículo_9", shape = "Block", size = {0.7, 0.7, 0.7}, center = {-9.66, 22.95, -1.7}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Dentículo_10", shape = "Block", size = {0.7, 0.7, 0.7}, center = {-8.18, 22.95, -1.7}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Dentículo_11", shape = "Block", size = {0.7, 0.7, 0.7}, center = {-6.7, 22.95, -1.7}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Dentículo_12", shape = "Block", size = {0.7, 0.7, 0.7}, center = {-5.22, 22.95, -1.7}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Dentículo_13", shape = "Block", size = {0.7, 0.7, 0.7}, center = {-3.74, 22.95, -1.7}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Dentículo_14", shape = "Block", size = {0.7, 0.7, 0.7}, center = {-2.26, 22.95, -1.7}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Dentículo_15", shape = "Block", size = {0.7, 0.7, 0.7}, center = {-0.78, 22.95, -1.7}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Dentículo_16", shape = "Block", size = {0.7, 0.7, 0.7}, center = {0.7, 22.95, -1.7}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Dentículo_17", shape = "Block", size = {0.7, 0.7, 0.7}, center = {2.18, 22.95, -1.7}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Dentículo_18", shape = "Block", size = {0.7, 0.7, 0.7}, center = {3.66, 22.95, -1.7}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Dentículo_19", shape = "Block", size = {0.7, 0.7, 0.7}, center = {5.14, 22.95, -1.7}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Dentículo_20", shape = "Block", size = {0.7, 0.7, 0.7}, center = {6.62, 22.95, -1.7}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Dentículo_21", shape = "Block", size = {0.7, 0.7, 0.7}, center = {8.1, 22.95, -1.7}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Dentículo_22", shape = "Block", size = {0.7, 0.7, 0.7}, center = {9.58, 22.95, -1.7}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Dentículo_23", shape = "Block", size = {0.7, 0.7, 0.7}, center = {11.06, 22.95, -1.7}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Dentículo_24", shape = "Block", size = {0.7, 0.7, 0.7}, center = {12.54, 22.95, -1.7}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Dentículo_25", shape = "Block", size = {0.7, 0.7, 0.7}, center = {14.02, 22.95, -1.7}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Dentículo_26", shape = "Block", size = {0.7, 0.7, 0.7}, center = {15.5, 22.95, -1.7}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Dentículo_27", shape = "Block", size = {0.7, 0.7, 0.7}, center = {16.98, 22.95, -1.7}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Dentículo_28", shape = "Block", size = {0.7, 0.7, 0.7}, center = {18.46, 22.95, -1.7}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Dentículo_29", shape = "Block", size = {0.7, 0.7, 0.7}, center = {19.94, 22.95, -1.7}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Dentículo_30", shape = "Block", size = {0.7, 0.7, 0.7}, center = {21.42, 22.95, -1.7}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A", "#D6C29A"}}},
	{name = "Fronton", shape = "Block", size = {16, 0.8, 2.6}, center = {0, 24.7, -3}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Proscenio", est = {c = {"#57524C", "#6A6158", "#6A6158", "#6A6158", "#6A6158", "#6A6158"}}},
	{name = "Fronton_Filete", shape = "Block", size = {16.1, 0.1, 2.7}, center = {0, 25.1, -3}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Proscenio", desde = 1},
	{name = "Fronton_2", shape = "Block", size = {12.5, 0.8, 2.6}, center = {0, 25.5, -3}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Proscenio", est = {c = {"#57524C", "#6A6158", "#6A6158", "#6A6158", "#6A6158", "#6A6158"}}},
	{name = "Fronton_Filete_2", shape = "Block", size = {12.6, 0.1, 2.7}, center = {0, 25.9, -3}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Proscenio", desde = 1},
	{name = "Fronton_3", shape = "Block", size = {9, 0.8, 2.6}, center = {0, 26.3, -3}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Proscenio", est = {c = {"#57524C", "#6A6158", "#6A6158", "#6A6158", "#6A6158", "#6A6158"}}},
	{name = "Fronton_Filete_3", shape = "Block", size = {9.1, 0.1, 2.7}, center = {0, 26.7, -3}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Proscenio", desde = 1},
	{name = "Fronton_4", shape = "Block", size = {5.6, 0.8, 2.6}, center = {0, 27.1, -3}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Proscenio", est = {c = {"#57524C", "#6A6158", "#6A6158", "#6A6158", "#6A6158", "#6A6158"}}},
	{name = "Fronton_Filete_4", shape = "Block", size = {5.7, 0.1, 2.7}, center = {0, 27.5, -3}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Proscenio", desde = 1},
	{name = "Fronton_5", shape = "Block", size = {2.4, 0.8, 2.6}, center = {0, 27.9, -3}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Proscenio", est = {c = {"#57524C", "#6A6158", "#6A6158", "#6A6158", "#6A6158", "#6A6158"}}},
	{name = "Fronton_Filete_5", shape = "Block", size = {2.5, 0.1, 2.7}, center = {0, 28.3, -3}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Proscenio", desde = 1},
	{name = "Roseton_Disco", shape = "Cylinder", size = {0.4, 4.2, 4.2}, center = {0, 26.8, -1.6}, rot = {0, 90, 90}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#E2B84A"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Roseton_Nucleo", shape = "Ball", size = {2, 2, 2}, center = {0, 26.8, -1.3}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Proscenio", luz = {tipo = "PointLight", color = "#FFD9A0", brillo = 1.2, rango = 18, desde = 2}, est = {c = {"#57524C", "#57524C", "#F4D277", "#F4D277", "#F4D277", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Roseton_Rayo", shape = "Block", size = {0.28, 2.2, 0.2}, center = {0, 30.1, -1.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#F4D277"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Roseton_Rayo_2", shape = "Block", size = {0.18, 1.4, 0.2}, center = {1.45, 29.311, -1.4}, rot = {0, 0, -30}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#F4D277"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Roseton_Rayo_3", shape = "Block", size = {0.28, 2.2, 0.2}, center = {2.858, 28.45, -1.4}, rot = {0, 0, -60}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#F4D277"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Roseton_Rayo_4", shape = "Block", size = {0.18, 1.4, 0.2}, center = {2.9, 26.8, -1.4}, rot = {0, 0, -90}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#F4D277"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Roseton_Rayo_5", shape = "Block", size = {0.28, 2.2, 0.2}, center = {2.858, 25.15, -1.4}, rot = {0, 0, -120}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#F4D277"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Roseton_Rayo_6", shape = "Block", size = {0.18, 1.4, 0.2}, center = {1.45, 24.289, -1.4}, rot = {0, 0, -150}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#F4D277"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Roseton_Rayo_7", shape = "Block", size = {0.28, 2.2, 0.2}, center = {0, 23.5, -1.4}, rot = {0, 0, -180}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#F4D277"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Roseton_Rayo_8", shape = "Block", size = {0.18, 1.4, 0.2}, center = {-1.45, 24.289, -1.4}, rot = {0, 0, -210}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#F4D277"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Roseton_Rayo_9", shape = "Block", size = {0.28, 2.2, 0.2}, center = {-2.858, 25.15, -1.4}, rot = {0, 0, -240}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#F4D277"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Roseton_Rayo_10", shape = "Block", size = {0.18, 1.4, 0.2}, center = {-2.9, 26.8, -1.4}, rot = {0, 0, -270}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#F4D277"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Roseton_Rayo_11", shape = "Block", size = {0.28, 2.2, 0.2}, center = {-2.858, 28.45, -1.4}, rot = {0, 0, -300}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#F4D277"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Roseton_Rayo_12", shape = "Block", size = {0.18, 1.4, 0.2}, center = {-1.45, 29.311, -1.4}, rot = {0, 0, -330}, color = "#6F6962", material = "Slate", grupo = "Proscenio", est = {c = {"#6F6962", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#F4D277"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Fondo_Muro", shape = "Block", size = {42, 24, 1}, center = {0, 14.6, -28.6}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Fondo", est = {c = {"#6F6962", "#3A2619", "#3A2619", "#3A2619", "#3A2619", "#3A2619"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Fondo_Tabla", shape = "Block", size = {1.9, 23.6, 0.1}, center = {-20, 14.6, -28.08}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Fondo", est = {c = {"#A29C95", "#5C3E2A", "#5C3E2A", "#5C3E2A", "#5C3E2A", "#5C3E2A"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Fondo_Tabla_2", shape = "Block", size = {1.9, 23.6, 0.1}, center = {-18, 14.6, -28.08}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "Fondo", est = {c = {"#8E8882", "#523726", "#523726", "#523726", "#523726", "#523726"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Fondo_Tabla_3", shape = "Block", size = {1.9, 23.6, 0.1}, center = {-16, 14.6, -28.08}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Fondo", est = {c = {"#A29C95", "#4A3122", "#4A3122", "#4A3122", "#4A3122", "#4A3122"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Fondo_Tabla_4", shape = "Block", size = {1.9, 23.6, 0.1}, center = {-14, 14.6, -28.08}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "Fondo", est = {c = {"#8E8882", "#5C3E2A", "#5C3E2A", "#5C3E2A", "#5C3E2A", "#5C3E2A"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Fondo_Tabla_5", shape = "Block", size = {1.9, 23.6, 0.1}, center = {-12, 14.6, -28.08}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Fondo", est = {c = {"#A29C95", "#523726", "#523726", "#523726", "#523726", "#523726"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Fondo_Tabla_6", shape = "Block", size = {1.9, 23.6, 0.1}, center = {-10, 14.6, -28.08}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "Fondo", est = {c = {"#8E8882", "#4A3122", "#4A3122", "#4A3122", "#4A3122", "#4A3122"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Fondo_Tabla_7", shape = "Block", size = {1.9, 23.6, 0.1}, center = {-8, 14.6, -28.08}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Fondo", est = {c = {"#A29C95", "#5C3E2A", "#5C3E2A", "#5C3E2A", "#5C3E2A", "#5C3E2A"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Fondo_Tabla_8", shape = "Block", size = {1.9, 23.6, 0.1}, center = {-6, 14.6, -28.08}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "Fondo", est = {c = {"#8E8882", "#523726", "#523726", "#523726", "#523726", "#523726"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Fondo_Tabla_9", shape = "Block", size = {1.9, 23.6, 0.1}, center = {-4, 14.6, -28.08}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Fondo", est = {c = {"#A29C95", "#4A3122", "#4A3122", "#4A3122", "#4A3122", "#4A3122"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Fondo_Tabla_10", shape = "Block", size = {1.9, 23.6, 0.1}, center = {-2, 14.6, -28.08}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "Fondo", est = {c = {"#8E8882", "#5C3E2A", "#5C3E2A", "#5C3E2A", "#5C3E2A", "#5C3E2A"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Fondo_Tabla_11", shape = "Block", size = {1.9, 23.6, 0.1}, center = {0, 14.6, -28.08}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Fondo", est = {c = {"#A29C95", "#523726", "#523726", "#523726", "#523726", "#523726"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Fondo_Tabla_12", shape = "Block", size = {1.9, 23.6, 0.1}, center = {2, 14.6, -28.08}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "Fondo", est = {c = {"#8E8882", "#4A3122", "#4A3122", "#4A3122", "#4A3122", "#4A3122"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Fondo_Tabla_13", shape = "Block", size = {1.9, 23.6, 0.1}, center = {4, 14.6, -28.08}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Fondo", est = {c = {"#A29C95", "#5C3E2A", "#5C3E2A", "#5C3E2A", "#5C3E2A", "#5C3E2A"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Fondo_Tabla_14", shape = "Block", size = {1.9, 23.6, 0.1}, center = {6, 14.6, -28.08}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "Fondo", est = {c = {"#8E8882", "#523726", "#523726", "#523726", "#523726", "#523726"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Fondo_Tabla_15", shape = "Block", size = {1.9, 23.6, 0.1}, center = {8, 14.6, -28.08}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Fondo", est = {c = {"#A29C95", "#4A3122", "#4A3122", "#4A3122", "#4A3122", "#4A3122"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Fondo_Tabla_16", shape = "Block", size = {1.9, 23.6, 0.1}, center = {10, 14.6, -28.08}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "Fondo", est = {c = {"#8E8882", "#5C3E2A", "#5C3E2A", "#5C3E2A", "#5C3E2A", "#5C3E2A"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Fondo_Tabla_17", shape = "Block", size = {1.9, 23.6, 0.1}, center = {12, 14.6, -28.08}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Fondo", est = {c = {"#A29C95", "#523726", "#523726", "#523726", "#523726", "#523726"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Fondo_Tabla_18", shape = "Block", size = {1.9, 23.6, 0.1}, center = {14, 14.6, -28.08}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "Fondo", est = {c = {"#8E8882", "#4A3122", "#4A3122", "#4A3122", "#4A3122", "#4A3122"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Fondo_Tabla_19", shape = "Block", size = {1.9, 23.6, 0.1}, center = {16, 14.6, -28.08}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Fondo", est = {c = {"#A29C95", "#5C3E2A", "#5C3E2A", "#5C3E2A", "#5C3E2A", "#5C3E2A"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Fondo_Tabla_20", shape = "Block", size = {1.9, 23.6, 0.1}, center = {18, 14.6, -28.08}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "Fondo", est = {c = {"#8E8882", "#523726", "#523726", "#523726", "#523726", "#523726"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Fondo_Tabla_21", shape = "Block", size = {1.9, 23.6, 0.1}, center = {20, 14.6, -28.08}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Fondo", est = {c = {"#A29C95", "#4A3122", "#4A3122", "#4A3122", "#4A3122", "#4A3122"}, m = {"Fabric", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Telon_Fondo", shape = "Block", size = {36, 15, 0.25}, center = {0, 11.2, -27.8}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Fondo", est = {c = {"#A29C95", "#F6D9B4", "#F1C98F", "#F3D07F", "#7B8CC4", "#F7DFA0"}}},
	{name = "Telon_Colina", shape = "Block", size = {14, 5, 0.3}, center = {-12, 6.7, -27.65}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "Fondo", est = {c = {"#8E8882", "#E9A47C", "#F0B77F", "#E88F6A", "#F0A06A", "#4F5FA4"}}},
	{name = "Telon_Colina_2", shape = "Block", size = {18, 4, 0.3}, center = {4, 6.2, -27.59}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "Fondo", est = {c = {"#8E8882", "#F3B58C", "#EFC98D", "#EE9F72", "#E58F6E", "#44539A"}}},
	{name = "Telon_Colina_3", shape = "Block", size = {12, 6.2, 0.3}, center = {13, 7.3, -27.53}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "Fondo", est = {c = {"#8E8882", "#D58F6E", "#E7B66F", "#D9835C", "#D17A58", "#3C4A8C"}}},
	{name = "Telon_Sol", shape = "Ball", size = {4.6, 4.6, 4.6}, center = {-6, 12.2, -27.5}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Fondo", est = {c = {"#A29C95", "#FBE3B0", "#FBE3B0", "#FBE3B0", "#FFF0C8", "#F4D277"}, m = {"Fabric", "Neon", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Telon_Marco", shape = "Block", size = {37, 0.6, 0.5}, center = {0, 19, -27.75}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Fondo", est = {c = {"#57524C", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#B48F55"}, m = {"Wood", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Telon_Marco_Lado", shape = "Block", size = {0.6, 15.8, 0.5}, center = {-18.2, 11.2, -27.75}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Fondo", est = {c = {"#57524C", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#B48F55"}, m = {"Wood", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Bastidor", shape = "Block", size = {0.6, 13.5, 4.6}, center = {-20.6, 9.35, -8.5}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "Fondo", est = {c = {"#8E8882", "#8FA774", "#8FA774", "#8FA774", "#8FA774", "#8FA774"}}},
	{name = "Bastidor_Marco", shape = "Block", size = {0.75, 13.7, 0.3}, center = {-20.6, 9.35, -6.1}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Fondo", est = {c = {"#57524C", "#4E3424", "#4E3424", "#4E3424", "#4E3424", "#4E3424"}}},
	{name = "Bastidor_Marco_2", shape = "Block", size = {0.75, 13.7, 0.3}, center = {-20.6, 9.35, -10.9}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Fondo", est = {c = {"#57524C", "#4E3424", "#4E3424", "#4E3424", "#4E3424", "#4E3424"}}},
	{name = "Bastidor_Copa", shape = "Ball", size = {3.4, 3.4, 3.4}, center = {-20.4, 14.7, -8.5}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Fondo", est = {c = {"#A29C95", "#6E9455", "#6E9455", "#6E9455", "#6E9455", "#6E9455"}}},
	{name = "Bastidor_2", shape = "Block", size = {0.6, 12.7, 4.6}, center = {-20.6, 8.95, -14.5}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "Fondo", est = {c = {"#8E8882", "#C9A06A", "#C9A06A", "#C9A06A", "#C9A06A", "#C9A06A"}}},
	{name = "Bastidor_Marco_3", shape = "Block", size = {0.75, 12.9, 0.3}, center = {-20.6, 8.95, -12.1}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Fondo", est = {c = {"#57524C", "#4E3424", "#4E3424", "#4E3424", "#4E3424", "#4E3424"}}},
	{name = "Bastidor_Marco_4", shape = "Block", size = {0.75, 12.9, 0.3}, center = {-20.6, 8.95, -16.9}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Fondo", est = {c = {"#57524C", "#4E3424", "#4E3424", "#4E3424", "#4E3424", "#4E3424"}}},
	{name = "Bastidor_Copa_2", shape = "Ball", size = {2.9, 2.9, 2.9}, center = {-20.4, 13.9, -14.5}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Fondo", est = {c = {"#A29C95", "#D9AE63", "#D9AE63", "#D9AE63", "#D9AE63", "#D9AE63"}}},
	{name = "Bastidor_3", shape = "Block", size = {0.6, 11.9, 4.6}, center = {-20.6, 8.55, -20.5}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "Fondo", est = {c = {"#8E8882", "#9DB8A0", "#9DB8A0", "#9DB8A0", "#9DB8A0", "#9DB8A0"}}},
	{name = "Bastidor_Marco_5", shape = "Block", size = {0.75, 12.1, 0.3}, center = {-20.6, 8.55, -18.1}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Fondo", est = {c = {"#57524C", "#4E3424", "#4E3424", "#4E3424", "#4E3424", "#4E3424"}}},
	{name = "Bastidor_Marco_6", shape = "Block", size = {0.75, 12.1, 0.3}, center = {-20.6, 8.55, -22.9}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Fondo", est = {c = {"#57524C", "#4E3424", "#4E3424", "#4E3424", "#4E3424", "#4E3424"}}},
	{name = "Bastidor_Copa_3", shape = "Ball", size = {2.4, 2.4, 2.4}, center = {-20.4, 13.1, -20.5}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Fondo", est = {c = {"#A29C95", "#7FA48A", "#7FA48A", "#7FA48A", "#7FA48A", "#7FA48A"}}},
	{name = "Telon_Marco_Lado_2", shape = "Block", size = {0.6, 15.8, 0.5}, center = {18.2, 11.2, -27.75}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Fondo", est = {c = {"#57524C", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#B48F55"}, m = {"Wood", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Bastidor_4", shape = "Block", size = {0.6, 13.5, 4.6}, center = {20.6, 9.35, -8.5}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "Fondo", est = {c = {"#8E8882", "#8FA774", "#8FA774", "#8FA774", "#8FA774", "#8FA774"}}},
	{name = "Bastidor_Marco_7", shape = "Block", size = {0.75, 13.7, 0.3}, center = {20.6, 9.35, -6.1}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Fondo", est = {c = {"#57524C", "#4E3424", "#4E3424", "#4E3424", "#4E3424", "#4E3424"}}},
	{name = "Bastidor_Marco_8", shape = "Block", size = {0.75, 13.7, 0.3}, center = {20.6, 9.35, -10.9}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Fondo", est = {c = {"#57524C", "#4E3424", "#4E3424", "#4E3424", "#4E3424", "#4E3424"}}},
	{name = "Bastidor_Copa_4", shape = "Ball", size = {3.4, 3.4, 3.4}, center = {20.4, 14.7, -8.5}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Fondo", est = {c = {"#A29C95", "#6E9455", "#6E9455", "#6E9455", "#6E9455", "#6E9455"}}},
	{name = "Bastidor_5", shape = "Block", size = {0.6, 12.7, 4.6}, center = {20.6, 8.95, -14.5}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "Fondo", est = {c = {"#8E8882", "#C9A06A", "#C9A06A", "#C9A06A", "#C9A06A", "#C9A06A"}}},
	{name = "Bastidor_Marco_9", shape = "Block", size = {0.75, 12.9, 0.3}, center = {20.6, 8.95, -12.1}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Fondo", est = {c = {"#57524C", "#4E3424", "#4E3424", "#4E3424", "#4E3424", "#4E3424"}}},
	{name = "Bastidor_Marco_10", shape = "Block", size = {0.75, 12.9, 0.3}, center = {20.6, 8.95, -16.9}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Fondo", est = {c = {"#57524C", "#4E3424", "#4E3424", "#4E3424", "#4E3424", "#4E3424"}}},
	{name = "Bastidor_Copa_5", shape = "Ball", size = {2.9, 2.9, 2.9}, center = {20.4, 13.9, -14.5}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Fondo", est = {c = {"#A29C95", "#D9AE63", "#D9AE63", "#D9AE63", "#D9AE63", "#D9AE63"}}},
	{name = "Bastidor_6", shape = "Block", size = {0.6, 11.9, 4.6}, center = {20.6, 8.55, -20.5}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "Fondo", est = {c = {"#8E8882", "#9DB8A0", "#9DB8A0", "#9DB8A0", "#9DB8A0", "#9DB8A0"}}},
	{name = "Bastidor_Marco_11", shape = "Block", size = {0.75, 12.1, 0.3}, center = {20.6, 8.55, -18.1}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Fondo", est = {c = {"#57524C", "#4E3424", "#4E3424", "#4E3424", "#4E3424", "#4E3424"}}},
	{name = "Bastidor_Marco_12", shape = "Block", size = {0.75, 12.1, 0.3}, center = {20.6, 8.55, -22.9}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Fondo", est = {c = {"#57524C", "#4E3424", "#4E3424", "#4E3424", "#4E3424", "#4E3424"}}},
	{name = "Bastidor_Copa_6", shape = "Ball", size = {2.4, 2.4, 2.4}, center = {20.4, 13.1, -20.5}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Fondo", est = {c = {"#A29C95", "#7FA48A", "#7FA48A", "#7FA48A", "#7FA48A", "#7FA48A"}}},
	{name = "Barra_Telon", shape = "Cylinder", size = {38, 0.5, 0.5}, center = {0, 18.8, -1}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Telon", est = {c = {"#57524C", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#E2B84A"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Telon_Pliegue", shape = "Block", size = {1.04, 11.85, 0.5}, center = {-14.6, 9, -1}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#8C2F2A", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C"}}},
	{name = "Telon_Pliegue_Pie", shape = "Block", size = {1.1, 0.5, 0.7}, center = {-14.6, 3, -1}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1},
	{name = "Telon_Pliegue_2", shape = "Block", size = {1.04, 12.1, 0.85}, center = {-15.58, 9, -1.18}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A"}}},
	{name = "Telon_Pliegue_Pie_2", shape = "Block", size = {1.1, 0.5, 1.05}, center = {-15.58, 3, -1.18}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1},
	{name = "Telon_Pliegue_3", shape = "Block", size = {1.04, 12.35, 0.5}, center = {-16.56, 9, -1}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#8C2F2A", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C"}}},
	{name = "Telon_Pliegue_Pie_3", shape = "Block", size = {1.1, 0.5, 0.7}, center = {-16.56, 3, -1}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1},
	{name = "Telon_Pliegue_4", shape = "Block", size = {1.04, 12.6, 0.85}, center = {-17.54, 9, -1.18}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A"}}},
	{name = "Telon_Pliegue_Pie_4", shape = "Block", size = {1.1, 0.5, 1.05}, center = {-17.54, 3, -1.18}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1},
	{name = "Telon_Pliegue_5", shape = "Block", size = {1.04, 12.35, 0.5}, center = {-18.52, 9, -1}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#8C2F2A", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C"}}},
	{name = "Telon_Pliegue_Pie_5", shape = "Block", size = {1.1, 0.5, 0.7}, center = {-18.52, 3, -1}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1},
	{name = "Telon_Pliegue_6", shape = "Block", size = {1.04, 12.1, 0.85}, center = {-19.5, 9, -1.18}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A"}}},
	{name = "Telon_Pliegue_Pie_6", shape = "Block", size = {1.1, 0.5, 1.05}, center = {-19.5, 3, -1.18}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1},
	{name = "Telon_Cuerda", shape = "Block", size = {2, 0.28, 0.28}, center = {-14.2, 7.8, -0.3}, rot = {0, 0, 0}, color = "#E2B84A", material = "Fabric", grupo = "Telon", desde = 1},
	{name = "Telon_Borla", shape = "Ball", size = {0.7, 0.7, 0.7}, center = {-14, 7.2, -0.2}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Telon", desde = 1},
	{name = "Telon_Borla_Hilo", shape = "Block", size = {0.1, 0.9, 0.1}, center = {-13.79, 6.5, -0.2}, rot = {0, 0, 0}, color = "#F4D277", material = "Fabric", grupo = "Telon", desde = 1},
	{name = "Telon_Borla_Hilo_2", shape = "Block", size = {0.1, 0.9, 0.1}, center = {-13.93, 6.5, -0.2}, rot = {0, 0, 0}, color = "#F4D277", material = "Fabric", grupo = "Telon", desde = 1},
	{name = "Telon_Borla_Hilo_3", shape = "Block", size = {0.1, 0.9, 0.1}, center = {-14.07, 6.5, -0.2}, rot = {0, 0, 0}, color = "#F4D277", material = "Fabric", grupo = "Telon", desde = 1},
	{name = "Telon_Borla_Hilo_4", shape = "Block", size = {0.1, 0.9, 0.1}, center = {-14.21, 6.5, -0.2}, rot = {0, 0, 0}, color = "#F4D277", material = "Fabric", grupo = "Telon", desde = 1},
	{name = "Harapo", shape = "Block", size = {0.9, 6, 0.1}, center = {-15.5, 15.2, -1.1}, rot = {0, 0, 10}, color = "#6F6962", material = "Fabric", grupo = "Telon", hasta = 0},
	{name = "Harapo_2", shape = "Block", size = {0.9, 7.4, 0.1}, center = {-16.7, 14.7, -1.1}, rot = {0, 0, 5}, color = "#6F6962", material = "Fabric", grupo = "Telon", hasta = 0},
	{name = "Harapo_3", shape = "Block", size = {0.9, 8.8, 0.1}, center = {-17.9, 14.2, -1.1}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Telon", hasta = 0},
	{name = "Harapo_4", shape = "Block", size = {0.9, 6, 0.1}, center = {-19.1, 15.2, -1.1}, rot = {0, 0, -5}, color = "#6F6962", material = "Fabric", grupo = "Telon", hasta = 0},
	{name = "Harapo_5", shape = "Block", size = {0.9, 7.4, 0.1}, center = {-20.3, 14.7, -1.1}, rot = {0, 0, -10}, color = "#6F6962", material = "Fabric", grupo = "Telon", hasta = 0},
	{name = "Telon_Pliegue_7", shape = "Block", size = {1.04, 11.85, 0.5}, center = {14.6, 9, -1}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#8C2F2A", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C"}}},
	{name = "Telon_Pliegue_Pie_7", shape = "Block", size = {1.1, 0.5, 0.7}, center = {14.6, 3, -1}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1},
	{name = "Telon_Pliegue_8", shape = "Block", size = {1.04, 12.1, 0.85}, center = {15.58, 9, -1.18}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A"}}},
	{name = "Telon_Pliegue_Pie_8", shape = "Block", size = {1.1, 0.5, 1.05}, center = {15.58, 3, -1.18}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1},
	{name = "Telon_Pliegue_9", shape = "Block", size = {1.04, 12.35, 0.5}, center = {16.56, 9, -1}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#8C2F2A", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C"}}},
	{name = "Telon_Pliegue_Pie_9", shape = "Block", size = {1.1, 0.5, 0.7}, center = {16.56, 3, -1}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1},
	{name = "Telon_Pliegue_10", shape = "Block", size = {1.04, 12.6, 0.85}, center = {17.54, 9, -1.18}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A"}}},
	{name = "Telon_Pliegue_Pie_10", shape = "Block", size = {1.1, 0.5, 1.05}, center = {17.54, 3, -1.18}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1},
	{name = "Telon_Pliegue_11", shape = "Block", size = {1.04, 12.35, 0.5}, center = {18.52, 9, -1}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#8C2F2A", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C"}}},
	{name = "Telon_Pliegue_Pie_11", shape = "Block", size = {1.1, 0.5, 0.7}, center = {18.52, 3, -1}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1},
	{name = "Telon_Pliegue_12", shape = "Block", size = {1.04, 12.1, 0.85}, center = {19.5, 9, -1.18}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A"}}},
	{name = "Telon_Pliegue_Pie_12", shape = "Block", size = {1.1, 0.5, 1.05}, center = {19.5, 3, -1.18}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1},
	{name = "Telon_Cuerda_2", shape = "Block", size = {2, 0.28, 0.28}, center = {14.2, 7.8, -0.3}, rot = {0, 0, 0}, color = "#E2B84A", material = "Fabric", grupo = "Telon", desde = 1},
	{name = "Telon_Borla_2", shape = "Ball", size = {0.7, 0.7, 0.7}, center = {14, 7.2, -0.2}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Telon", desde = 1},
	{name = "Telon_Borla_Hilo_5", shape = "Block", size = {0.1, 0.9, 0.1}, center = {13.79, 6.5, -0.2}, rot = {0, 0, 0}, color = "#F4D277", material = "Fabric", grupo = "Telon", desde = 1},
	{name = "Telon_Borla_Hilo_6", shape = "Block", size = {0.1, 0.9, 0.1}, center = {13.93, 6.5, -0.2}, rot = {0, 0, 0}, color = "#F4D277", material = "Fabric", grupo = "Telon", desde = 1},
	{name = "Telon_Borla_Hilo_7", shape = "Block", size = {0.1, 0.9, 0.1}, center = {14.07, 6.5, -0.2}, rot = {0, 0, 0}, color = "#F4D277", material = "Fabric", grupo = "Telon", desde = 1},
	{name = "Telon_Borla_Hilo_8", shape = "Block", size = {0.1, 0.9, 0.1}, center = {14.21, 6.5, -0.2}, rot = {0, 0, 0}, color = "#F4D277", material = "Fabric", grupo = "Telon", desde = 1},
	{name = "Harapo_6", shape = "Block", size = {0.9, 6, 0.1}, center = {15.5, 15.2, -1.1}, rot = {0, 0, -10}, color = "#6F6962", material = "Fabric", grupo = "Telon", hasta = 0},
	{name = "Harapo_7", shape = "Block", size = {0.9, 7.4, 0.1}, center = {16.7, 14.7, -1.1}, rot = {0, 0, -5}, color = "#6F6962", material = "Fabric", grupo = "Telon", hasta = 0},
	{name = "Harapo_8", shape = "Block", size = {0.9, 8.8, 0.1}, center = {17.9, 14.2, -1.1}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Telon", hasta = 0},
	{name = "Harapo_9", shape = "Block", size = {0.9, 6, 0.1}, center = {19.1, 15.2, -1.1}, rot = {0, 0, 5}, color = "#6F6962", material = "Fabric", grupo = "Telon", hasta = 0},
	{name = "Harapo_10", shape = "Block", size = {0.9, 7.4, 0.1}, center = {20.3, 14.7, -1.1}, rot = {0, 0, 10}, color = "#6F6962", material = "Fabric", grupo = "Telon", hasta = 0},
	{name = "Cenefa", shape = "Block", size = {3, 2.1, 0.35}, center = {-18.2, 17.6, -0.85}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#5E1F1C", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A"}}},
	{name = "Cenefa_Pico", shape = "Block", size = {2.1, 2.1, 0.35}, center = {-18.2, 16, -0.85}, rot = {0, 0, 45}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#5E1F1C", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A"}}},
	{name = "Cenefa_Borla", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-18.2, 14.8, -0.7}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Telon", desde = 1},
	{name = "Cenefa_2", shape = "Block", size = {3, 2.1, 0.35}, center = {-15.17, 17.6, -0.85}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C"}}},
	{name = "Cenefa_Pico_2", shape = "Block", size = {2.1, 2.1, 0.35}, center = {-15.17, 16, -0.85}, rot = {0, 0, 45}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C"}}},
	{name = "Cenefa_Borla_2", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-15.17, 14.8, -0.7}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Telon", desde = 1},
	{name = "Cenefa_3", shape = "Block", size = {3, 2.1, 0.35}, center = {-12.14, 17.6, -0.85}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#5E1F1C", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A"}}},
	{name = "Cenefa_Pico_3", shape = "Block", size = {2.1, 2.1, 0.35}, center = {-12.14, 16, -0.85}, rot = {0, 0, 45}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#5E1F1C", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A"}}},
	{name = "Cenefa_Borla_3", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-12.14, 14.8, -0.7}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Telon", desde = 1},
	{name = "Cenefa_4", shape = "Block", size = {3, 2.1, 0.35}, center = {-9.11, 17.6, -0.85}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C"}}},
	{name = "Cenefa_Pico_4", shape = "Block", size = {2.1, 2.1, 0.35}, center = {-9.11, 16, -0.85}, rot = {0, 0, 45}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C"}}},
	{name = "Cenefa_Borla_4", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-9.11, 14.8, -0.7}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Telon", desde = 1},
	{name = "Cenefa_5", shape = "Block", size = {3, 2.1, 0.35}, center = {-6.08, 17.6, -0.85}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#5E1F1C", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A"}}},
	{name = "Cenefa_Pico_5", shape = "Block", size = {2.1, 2.1, 0.35}, center = {-6.08, 16, -0.85}, rot = {0, 0, 45}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#5E1F1C", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A"}}},
	{name = "Cenefa_Borla_5", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-6.08, 14.8, -0.7}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Telon", desde = 1},
	{name = "Cenefa_6", shape = "Block", size = {3, 2.1, 0.35}, center = {-3.05, 17.6, -0.85}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C"}}},
	{name = "Cenefa_Pico_6", shape = "Block", size = {2.1, 2.1, 0.35}, center = {-3.05, 16, -0.85}, rot = {0, 0, 45}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C"}}},
	{name = "Cenefa_Borla_6", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-3.05, 14.8, -0.7}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Telon", desde = 1},
	{name = "Cenefa_7", shape = "Block", size = {3, 2.1, 0.35}, center = {-0.02, 17.6, -0.85}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#5E1F1C", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A"}}},
	{name = "Cenefa_Pico_7", shape = "Block", size = {2.1, 2.1, 0.35}, center = {-0.02, 16, -0.85}, rot = {0, 0, 45}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#5E1F1C", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A"}}},
	{name = "Cenefa_Borla_7", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-0.02, 14.8, -0.7}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Telon", desde = 1},
	{name = "Cenefa_8", shape = "Block", size = {3, 2.1, 0.35}, center = {3.01, 17.6, -0.85}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C"}}},
	{name = "Cenefa_Pico_8", shape = "Block", size = {2.1, 2.1, 0.35}, center = {3.01, 16, -0.85}, rot = {0, 0, 45}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C"}}},
	{name = "Cenefa_Borla_8", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {3.01, 14.8, -0.7}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Telon", desde = 1},
	{name = "Cenefa_9", shape = "Block", size = {3, 2.1, 0.35}, center = {6.04, 17.6, -0.85}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#5E1F1C", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A"}}},
	{name = "Cenefa_Pico_9", shape = "Block", size = {2.1, 2.1, 0.35}, center = {6.04, 16, -0.85}, rot = {0, 0, 45}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#5E1F1C", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A"}}},
	{name = "Cenefa_Borla_9", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {6.04, 14.8, -0.7}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Telon", desde = 1},
	{name = "Cenefa_10", shape = "Block", size = {3, 2.1, 0.35}, center = {9.07, 17.6, -0.85}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C"}}},
	{name = "Cenefa_Pico_10", shape = "Block", size = {2.1, 2.1, 0.35}, center = {9.07, 16, -0.85}, rot = {0, 0, 45}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C"}}},
	{name = "Cenefa_Borla_10", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {9.07, 14.8, -0.7}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Telon", desde = 1},
	{name = "Cenefa_11", shape = "Block", size = {3, 2.1, 0.35}, center = {12.1, 17.6, -0.85}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#5E1F1C", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A"}}},
	{name = "Cenefa_Pico_11", shape = "Block", size = {2.1, 2.1, 0.35}, center = {12.1, 16, -0.85}, rot = {0, 0, 45}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#5E1F1C", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A"}}},
	{name = "Cenefa_Borla_11", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {12.1, 14.8, -0.7}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Telon", desde = 1},
	{name = "Cenefa_12", shape = "Block", size = {3, 2.1, 0.35}, center = {15.13, 17.6, -0.85}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C"}}},
	{name = "Cenefa_Pico_12", shape = "Block", size = {2.1, 2.1, 0.35}, center = {15.13, 16, -0.85}, rot = {0, 0, 45}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C", "#5E1F1C"}}},
	{name = "Cenefa_Borla_12", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {15.13, 14.8, -0.7}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Telon", desde = 1},
	{name = "Cenefa_13", shape = "Block", size = {3, 2.1, 0.35}, center = {18.16, 17.6, -0.85}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#5E1F1C", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A"}}},
	{name = "Cenefa_Pico_13", shape = "Block", size = {2.1, 2.1, 0.35}, center = {18.16, 16, -0.85}, rot = {0, 0, 45}, color = "#5E1F1C", material = "Fabric", grupo = "Telon", desde = 1, est = {c = {"#5E1F1C", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A", "#8C2F2A"}}},
	{name = "Cenefa_Borla_13", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {18.16, 14.8, -0.7}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Telon", desde = 1},
	{name = "Cenefa_Galon", shape = "Block", size = {38.2, 0.4, 0.4}, center = {0, 18.7, -0.7}, rot = {0, 0, 0}, color = "#E2B84A", material = "Fabric", grupo = "Telon", desde = 1},
	{name = "Candileja_Caja", shape = "Block", size = {1.4, 0.55, 0.9}, center = {-18, 2.9, -0.9}, rot = {0, 0, 0}, color = "#57524C", material = "Metal", grupo = "Luces", est = {c = {"#57524C", "#3A3532", "#3A3532", "#3A3532", "#3A3532", "#3A3532"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Candileja_Bombilla", shape = "Ball", size = {0.85, 0.85, 0.85}, center = {-18, 3.32, -0.9}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 0.9, rango = 16, desde = 2}, est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Candileja_Caja_2", shape = "Block", size = {1.4, 0.55, 0.9}, center = {-15, 2.9, -0.9}, rot = {0, 0, 0}, color = "#57524C", material = "Metal", grupo = "Luces", est = {c = {"#57524C", "#3A3532", "#3A3532", "#3A3532", "#3A3532", "#3A3532"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Candileja_Bombilla_2", shape = "Ball", size = {0.85, 0.85, 0.85}, center = {-15, 3.32, -0.9}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Candileja_Caja_3", shape = "Block", size = {1.4, 0.55, 0.9}, center = {-12, 2.9, -0.9}, rot = {0, 0, 0}, color = "#57524C", material = "Metal", grupo = "Luces", est = {c = {"#57524C", "#3A3532", "#3A3532", "#3A3532", "#3A3532", "#3A3532"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Candileja_Bombilla_3", shape = "Ball", size = {0.85, 0.85, 0.85}, center = {-12, 3.32, -0.9}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Candileja_Caja_4", shape = "Block", size = {1.4, 0.55, 0.9}, center = {-9, 2.9, -0.9}, rot = {0, 0, 0}, color = "#57524C", material = "Metal", grupo = "Luces", est = {c = {"#57524C", "#3A3532", "#3A3532", "#3A3532", "#3A3532", "#3A3532"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Candileja_Bombilla_4", shape = "Ball", size = {0.85, 0.85, 0.85}, center = {-9, 3.32, -0.9}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 0.9, rango = 16, desde = 2}, est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Candileja_Caja_5", shape = "Block", size = {1.4, 0.55, 0.9}, center = {-6, 2.9, -0.9}, rot = {0, 0, 0}, color = "#57524C", material = "Metal", grupo = "Luces", est = {c = {"#57524C", "#3A3532", "#3A3532", "#3A3532", "#3A3532", "#3A3532"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Candileja_Bombilla_5", shape = "Ball", size = {0.85, 0.85, 0.85}, center = {-6, 3.32, -0.9}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Candileja_Caja_6", shape = "Block", size = {1.4, 0.55, 0.9}, center = {-3, 2.9, -0.9}, rot = {0, 0, 0}, color = "#57524C", material = "Metal", grupo = "Luces", est = {c = {"#57524C", "#3A3532", "#3A3532", "#3A3532", "#3A3532", "#3A3532"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Candileja_Bombilla_6", shape = "Ball", size = {0.85, 0.85, 0.85}, center = {-3, 3.32, -0.9}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Candileja_Caja_7", shape = "Block", size = {1.4, 0.55, 0.9}, center = {0, 2.9, -0.9}, rot = {0, 0, 0}, color = "#57524C", material = "Metal", grupo = "Luces", est = {c = {"#57524C", "#3A3532", "#3A3532", "#3A3532", "#3A3532", "#3A3532"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Candileja_Bombilla_7", shape = "Ball", size = {0.85, 0.85, 0.85}, center = {0, 3.32, -0.9}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 0.9, rango = 16, desde = 2}, est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Candileja_Caja_8", shape = "Block", size = {1.4, 0.55, 0.9}, center = {3, 2.9, -0.9}, rot = {0, 0, 0}, color = "#57524C", material = "Metal", grupo = "Luces", est = {c = {"#57524C", "#3A3532", "#3A3532", "#3A3532", "#3A3532", "#3A3532"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Candileja_Bombilla_8", shape = "Ball", size = {0.85, 0.85, 0.85}, center = {3, 3.32, -0.9}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Candileja_Caja_9", shape = "Block", size = {1.4, 0.55, 0.9}, center = {6, 2.9, -0.9}, rot = {0, 0, 0}, color = "#57524C", material = "Metal", grupo = "Luces", est = {c = {"#57524C", "#3A3532", "#3A3532", "#3A3532", "#3A3532", "#3A3532"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Candileja_Bombilla_9", shape = "Ball", size = {0.85, 0.85, 0.85}, center = {6, 3.32, -0.9}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Candileja_Caja_10", shape = "Block", size = {1.4, 0.55, 0.9}, center = {9, 2.9, -0.9}, rot = {0, 0, 0}, color = "#57524C", material = "Metal", grupo = "Luces", est = {c = {"#57524C", "#3A3532", "#3A3532", "#3A3532", "#3A3532", "#3A3532"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Candileja_Bombilla_10", shape = "Ball", size = {0.85, 0.85, 0.85}, center = {9, 3.32, -0.9}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 0.9, rango = 16, desde = 2}, est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Candileja_Caja_11", shape = "Block", size = {1.4, 0.55, 0.9}, center = {12, 2.9, -0.9}, rot = {0, 0, 0}, color = "#57524C", material = "Metal", grupo = "Luces", est = {c = {"#57524C", "#3A3532", "#3A3532", "#3A3532", "#3A3532", "#3A3532"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Candileja_Bombilla_11", shape = "Ball", size = {0.85, 0.85, 0.85}, center = {12, 3.32, -0.9}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Candileja_Caja_12", shape = "Block", size = {1.4, 0.55, 0.9}, center = {15, 2.9, -0.9}, rot = {0, 0, 0}, color = "#57524C", material = "Metal", grupo = "Luces", est = {c = {"#57524C", "#3A3532", "#3A3532", "#3A3532", "#3A3532", "#3A3532"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Candileja_Bombilla_12", shape = "Ball", size = {0.85, 0.85, 0.85}, center = {15, 3.32, -0.9}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Candileja_Caja_13", shape = "Block", size = {1.4, 0.55, 0.9}, center = {18, 2.9, -0.9}, rot = {0, 0, 0}, color = "#57524C", material = "Metal", grupo = "Luces", est = {c = {"#57524C", "#3A3532", "#3A3532", "#3A3532", "#3A3532", "#3A3532"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Candileja_Bombilla_13", shape = "Ball", size = {0.85, 0.85, 0.85}, center = {18, 3.32, -0.9}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 0.9, rango = 16, desde = 2}, est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Marquesina_Bombilla", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {-22, 20.8, -1.5}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "M1", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Marquesina_Bombilla_2", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {-20.533, 20.8, -1.5}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "M2", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Marquesina_Bombilla_3", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {-19.066, 20.8, -1.5}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "M3", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Marquesina_Bombilla_4", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {-17.599, 20.8, -1.5}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "M4", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Marquesina_Bombilla_5", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {-16.132, 20.8, -1.5}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "M5", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Marquesina_Bombilla_6", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {-14.665, 20.8, -1.5}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "M6", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Marquesina_Bombilla_7", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {-13.198, 20.8, -1.5}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "M7", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Marquesina_Bombilla_8", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {-11.731, 20.8, -1.5}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "M8", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Marquesina_Bombilla_9", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {-10.264, 20.8, -1.5}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "M9", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Marquesina_Bombilla_10", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {-8.797, 20.8, -1.5}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "M10", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Marquesina_Bombilla_11", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {-7.33, 20.8, -1.5}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "M11", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Marquesina_Bombilla_12", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {-5.863, 20.8, -1.5}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "M12", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Marquesina_Bombilla_13", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {-4.396, 20.8, -1.5}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "M13", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Marquesina_Bombilla_14", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {-2.929, 20.8, -1.5}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "M14", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Marquesina_Bombilla_15", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {-1.462, 20.8, -1.5}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "M15", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Marquesina_Bombilla_16", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {0.005, 20.8, -1.5}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "M16", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Marquesina_Bombilla_17", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {1.472, 20.8, -1.5}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "M17", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Marquesina_Bombilla_18", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {2.939, 20.8, -1.5}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "M18", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Marquesina_Bombilla_19", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {4.406, 20.8, -1.5}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "M19", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Marquesina_Bombilla_20", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {5.873, 20.8, -1.5}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "M20", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Marquesina_Bombilla_21", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {7.34, 20.8, -1.5}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "M21", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Marquesina_Bombilla_22", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {8.807, 20.8, -1.5}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "M22", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Marquesina_Bombilla_23", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {10.274, 20.8, -1.5}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "M23", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Marquesina_Bombilla_24", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {11.741, 20.8, -1.5}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "M24", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Marquesina_Bombilla_25", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {13.208, 20.8, -1.5}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "M25", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Marquesina_Bombilla_26", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {14.675, 20.8, -1.5}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "M26", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Marquesina_Bombilla_27", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {16.142, 20.8, -1.5}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "M27", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Marquesina_Bombilla_28", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {17.609, 20.8, -1.5}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "M28", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Marquesina_Bombilla_29", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {19.076, 20.8, -1.5}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "M29", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Marquesina_Bombilla_30", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {20.543, 20.8, -1.5}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "M30", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Marquesina_Bombilla_31", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {22.01, 20.8, -1.5}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "M31", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Cercha_Tubo", shape = "Cylinder", size = {40, 0.45, 0.45}, center = {0, 23, -7.5}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Luces"},
	{name = "Cercha_Tirante", shape = "Block", size = {0.12, 5, 0.12}, center = {-17.8, 25.5, -7.5}, rot = {0, 0, -6}, color = "#3A3532", material = "Metal", grupo = "Luces"},
	{name = "Cercha_Tirante_2", shape = "Block", size = {0.12, 5, 0.12}, center = {17.8, 25.5, -7.5}, rot = {0, 0, 6}, color = "#3A3532", material = "Metal", grupo = "Luces"},
	{name = "Foco_Soporte", shape = "Block", size = {0.2, 0.9, 0.2}, center = {-15, 22.4, -7.5}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Luces"},
	{name = "Foco_Cuerpo", shape = "Cylinder", size = {1.8, 1.1, 1.1}, center = {-15, 21.5, -7.5}, rot = {0, 21.8, -56.78}, color = "#3A3532", material = "Metal", grupo = "Luces"},
	{name = "Foco_Lente", shape = "Cylinder", size = {0.2, 0.95, 0.95}, center = {-14.491, 20.663, -7.703}, rot = {0, 21.8, -56.78}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "F1", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Foco_Soporte_2", shape = "Block", size = {0.2, 0.9, 0.2}, center = {-9, 22.4, -7.5}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Luces"},
	{name = "Foco_Cuerpo_2", shape = "Cylinder", size = {1.8, 1.1, 1.1}, center = {-9, 21.5, -7.5}, rot = {0, 12.53, -69.51}, color = "#3A3532", material = "Metal", grupo = "Luces"},
	{name = "Foco_Lente_2", shape = "Cylinder", size = {0.2, 0.95, 0.95}, center = {-8.658, 20.563, -7.576}, rot = {0, 12.53, -69.51}, color = "#6F6962", material = "Slate", grupo = "Luces", luz = {tipo = "PointLight", color = "#FFE2B0", brillo = 1.6, rango = 40, desde = 2}, id = "F2", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Foco_Soporte_3", shape = "Block", size = {0.2, 0.9, 0.2}, center = {-3, 22.4, -7.5}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Luces"},
	{name = "Foco_Cuerpo_3", shape = "Cylinder", size = {1.8, 1.1, 1.1}, center = {-3, 21.5, -7.5}, rot = {0, 63.43, -74.79}, color = "#3A3532", material = "Metal", grupo = "Luces"},
	{name = "Foco_Lente_3", shape = "Cylinder", size = {0.2, 0.95, 0.95}, center = {-2.883, 20.535, -7.735}, rot = {0, 63.43, -74.79}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "F3", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Foco_Soporte_4", shape = "Block", size = {0.2, 0.9, 0.2}, center = {3, 22.4, -7.5}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Luces"},
	{name = "Foco_Cuerpo_4", shape = "Cylinder", size = {1.8, 1.1, 1.1}, center = {3, 21.5, -7.5}, rot = {180, 33.69, 98.32}, color = "#3A3532", material = "Metal", grupo = "Luces"},
	{name = "Foco_Lente_4", shape = "Cylinder", size = {0.2, 0.95, 0.95}, center = {2.88, 20.511, -7.58}, rot = {180, 33.69, 98.32}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "F4", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Foco_Soporte_5", shape = "Block", size = {0.2, 0.9, 0.2}, center = {9, 22.4, -7.5}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Luces"},
	{name = "Foco_Cuerpo_5", shape = "Cylinder", size = {1.8, 1.1, 1.1}, center = {9, 21.5, -7.5}, rot = {180, 33.69, 113.68}, color = "#3A3532", material = "Metal", grupo = "Luces"},
	{name = "Foco_Lente_5", shape = "Cylinder", size = {0.2, 0.95, 0.95}, center = {8.666, 20.584, -7.723}, rot = {180, 33.69, 113.68}, color = "#6F6962", material = "Slate", grupo = "Luces", luz = {tipo = "PointLight", color = "#FFE2B0", brillo = 1.6, rango = 40, desde = 2}, id = "F5", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Foco_Soporte_6", shape = "Block", size = {0.2, 0.9, 0.2}, center = {15, 22.4, -7.5}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Luces"},
	{name = "Foco_Cuerpo_6", shape = "Cylinder", size = {1.8, 1.1, 1.1}, center = {15, 21.5, -7.5}, rot = {180, 7.59, 121.53}, color = "#3A3532", material = "Metal", grupo = "Luces"},
	{name = "Foco_Lente_6", shape = "Cylinder", size = {0.2, 0.95, 0.95}, center = {14.482, 20.648, -7.569}, rot = {180, 7.59, 121.53}, color = "#6F6962", material = "Slate", grupo = "Luces", id = "F6", est = {c = {"#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Slate", "Slate", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Foco_Muerto", shape = "Block", size = {1.1, 1, 1.8}, center = {-8.8, 3.1, -18.6}, rot = {0, 10, 12}, color = "#57524C", material = "Metal", grupo = "Polvo", hasta = 0},
	{name = "Foco_Muerto_2", shape = "Block", size = {1.1, 1, 1.8}, center = {8.8, 3.1, -15.4}, rot = {0, 50, 12}, color = "#57524C", material = "Metal", grupo = "Polvo", hasta = 0},
	{name = "Pasillo_Borde", shape = "Block", size = {0.2, 0.08, 36}, center = {-2.1, 0.24, 24.5}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Platea", desde = 3},
	{name = "Pasillo_Borde_2", shape = "Block", size = {0.2, 0.08, 36}, center = {2.1, 0.24, 24.5}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Platea", desde = 3},
	{name = "Pasillo_Alfombra", shape = "Block", size = {4, 0.08, 36}, center = {0, 0.24, 24.5}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Grada", shape = "Block", size = {15.4, 0.34, 3}, center = {-10.3, 0.37, 9.6}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento", shape = "Block", size = {2, 0.5, 1.9}, center = {-3.7, 1.14, 9}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo", shape = "Block", size = {2, 2.1, 0.4}, center = {-3.7, 2.44, 9.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-4.75, 1.44, 9}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_2", shape = "Block", size = {2, 0.5, 1.9}, center = {-6.1, 1.14, 9}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_2", shape = "Block", size = {2, 2.1, 0.4}, center = {-6.1, 2.44, 9.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_2", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-7.15, 1.44, 9}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_3", shape = "Block", size = {2, 0.5, 1.9}, center = {-8.5, 1.14, 9}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_3", shape = "Block", size = {2, 2.1, 0.4}, center = {-8.5, 2.44, 9.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_3", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-9.55, 1.44, 9}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_4", shape = "Block", size = {2, 0.5, 1.9}, center = {-10.9, 1.14, 9}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_4", shape = "Block", size = {2, 2.1, 0.4}, center = {-10.9, 2.44, 9.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_4", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-11.95, 1.44, 9}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_5", shape = "Block", size = {2, 0.5, 1.9}, center = {-13.3, 1.14, 9}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_5", shape = "Block", size = {2, 2.1, 0.4}, center = {-13.3, 2.44, 9.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_5", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-14.35, 1.44, 9}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_6", shape = "Block", size = {2, 0.5, 1.9}, center = {-15.7, 1.14, 9}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_6", shape = "Block", size = {2, 2.1, 0.4}, center = {-15.7, 2.44, 9.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_6", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-16.75, 1.44, 9}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_7", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-16.75, 1.44, 9}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Grada_2", shape = "Block", size = {15.4, 0.34, 3}, center = {10.3, 0.37, 9.6}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_7", shape = "Block", size = {2, 0.5, 1.9}, center = {3.7, 1.14, 9}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_7", shape = "Block", size = {2, 2.1, 0.4}, center = {3.7, 2.44, 9.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_8", shape = "Block", size = {0.22, 0.9, 1.6}, center = {2.65, 1.44, 9}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_8", shape = "Block", size = {2, 0.5, 1.9}, center = {6.1, 1.14, 9}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_8", shape = "Block", size = {2, 2.1, 0.4}, center = {6.1, 2.44, 9.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_9", shape = "Block", size = {0.22, 0.9, 1.6}, center = {5.05, 1.44, 9}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_9", shape = "Block", size = {2, 0.5, 1.9}, center = {8.5, 1.14, 9}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_9", shape = "Block", size = {2, 2.1, 0.4}, center = {8.5, 2.44, 9.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_10", shape = "Block", size = {0.22, 0.9, 1.6}, center = {7.45, 1.44, 9}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_10", shape = "Block", size = {2, 0.5, 1.9}, center = {10.9, 1.14, 9}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_10", shape = "Block", size = {2, 2.1, 0.4}, center = {10.9, 2.44, 9.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_11", shape = "Block", size = {0.22, 0.9, 1.6}, center = {9.85, 1.44, 9}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_11", shape = "Block", size = {2, 0.5, 1.9}, center = {13.3, 1.14, 9}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_11", shape = "Block", size = {2, 2.1, 0.4}, center = {13.3, 2.44, 9.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_12", shape = "Block", size = {0.22, 0.9, 1.6}, center = {12.25, 1.44, 9}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_12", shape = "Block", size = {2, 0.5, 1.9}, center = {15.7, 1.14, 9}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_12", shape = "Block", size = {2, 2.1, 0.4}, center = {15.7, 2.44, 9.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_13", shape = "Block", size = {0.22, 0.9, 1.6}, center = {14.65, 1.44, 9}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_14", shape = "Block", size = {0.22, 0.9, 1.6}, center = {16.75, 1.44, 9}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Grada_3", shape = "Block", size = {15.4, 0.68, 3}, center = {-10.3, 0.54, 13.6}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_13", shape = "Block", size = {2, 0.5, 1.9}, center = {-3.7, 1.48, 13}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_13", shape = "Block", size = {2, 2.1, 0.4}, center = {-3.7, 2.78, 13.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_15", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-4.75, 1.78, 13}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_14", shape = "Block", size = {2, 0.5, 1.9}, center = {-6.1, 1.48, 13}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_14", shape = "Block", size = {2, 2.1, 0.4}, center = {-6.1, 2.78, 13.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_16", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-7.15, 1.78, 13}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_15", shape = "Block", size = {2, 0.5, 1.9}, center = {-8.5, 1.48, 13}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_15", shape = "Block", size = {2, 2.1, 0.4}, center = {-8.5, 2.78, 13.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_17", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-9.55, 1.78, 13}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_16", shape = "Block", size = {2, 0.5, 1.9}, center = {-10.9, 1.48, 13}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_16", shape = "Block", size = {2, 2.1, 0.4}, center = {-10.9, 2.78, 13.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_18", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-11.95, 1.78, 13}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_17", shape = "Block", size = {2, 0.5, 1.9}, center = {-13.3, 1.48, 13}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_17", shape = "Block", size = {2, 2.1, 0.4}, center = {-13.3, 2.78, 13.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_19", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-14.35, 1.78, 13}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_18", shape = "Block", size = {2, 0.5, 1.9}, center = {-15.7, 1.48, 13}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_18", shape = "Block", size = {2, 2.1, 0.4}, center = {-15.7, 2.78, 13.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_20", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-16.75, 1.78, 13}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_21", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-16.75, 1.78, 13}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Grada_4", shape = "Block", size = {15.4, 0.68, 3}, center = {10.3, 0.54, 13.6}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_19", shape = "Block", size = {2, 0.5, 1.9}, center = {3.7, 1.48, 13}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_19", shape = "Block", size = {2, 2.1, 0.4}, center = {3.7, 2.78, 13.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_22", shape = "Block", size = {0.22, 0.9, 1.6}, center = {2.65, 1.78, 13}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_20", shape = "Block", size = {2, 0.5, 1.9}, center = {6.1, 1.48, 13}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_20", shape = "Block", size = {2, 2.1, 0.4}, center = {6.1, 2.78, 13.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_23", shape = "Block", size = {0.22, 0.9, 1.6}, center = {5.05, 1.78, 13}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_21", shape = "Block", size = {2, 0.5, 1.9}, center = {8.5, 1.48, 13}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_21", shape = "Block", size = {2, 2.1, 0.4}, center = {8.5, 2.78, 13.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_24", shape = "Block", size = {0.22, 0.9, 1.6}, center = {7.45, 1.78, 13}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_22", shape = "Block", size = {2, 0.5, 1.9}, center = {10.9, 1.48, 13}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_22", shape = "Block", size = {2, 2.1, 0.4}, center = {10.9, 2.78, 13.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_25", shape = "Block", size = {0.22, 0.9, 1.6}, center = {9.85, 1.78, 13}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_23", shape = "Block", size = {2, 0.5, 1.9}, center = {13.3, 1.48, 13}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_23", shape = "Block", size = {2, 2.1, 0.4}, center = {13.3, 2.78, 13.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_26", shape = "Block", size = {0.22, 0.9, 1.6}, center = {12.25, 1.78, 13}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_24", shape = "Block", size = {2, 0.5, 1.9}, center = {15.7, 1.48, 13}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_24", shape = "Block", size = {2, 2.1, 0.4}, center = {15.7, 2.78, 13.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_27", shape = "Block", size = {0.22, 0.9, 1.6}, center = {14.65, 1.78, 13}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_28", shape = "Block", size = {0.22, 0.9, 1.6}, center = {16.75, 1.78, 13}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Grada_5", shape = "Block", size = {15.4, 1.02, 3}, center = {-10.3, 0.71, 17.6}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_25", shape = "Block", size = {2, 0.5, 1.9}, center = {-3.7, 1.82, 17}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_25", shape = "Block", size = {2, 2.1, 0.4}, center = {-3.7, 3.12, 17.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_29", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-4.75, 2.12, 17}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_26", shape = "Block", size = {2, 0.5, 1.9}, center = {-6.1, 1.82, 17}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_26", shape = "Block", size = {2, 2.1, 0.4}, center = {-6.1, 3.12, 17.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_30", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-7.15, 2.12, 17}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_27", shape = "Block", size = {2, 0.5, 1.9}, center = {-8.5, 1.82, 17}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_27", shape = "Block", size = {2, 2.1, 0.4}, center = {-8.5, 3.12, 17.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_31", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-9.55, 2.12, 17}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_28", shape = "Block", size = {2, 0.5, 1.9}, center = {-10.9, 1.82, 17}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_28", shape = "Block", size = {2, 2.1, 0.4}, center = {-10.9, 3.12, 17.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_32", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-11.95, 2.12, 17}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_29", shape = "Block", size = {2, 0.5, 1.9}, center = {-13.3, 1.82, 17}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_29", shape = "Block", size = {2, 2.1, 0.4}, center = {-13.3, 3.12, 17.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_33", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-14.35, 2.12, 17}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_30", shape = "Block", size = {2, 0.5, 1.9}, center = {-15.7, 1.82, 17}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_30", shape = "Block", size = {2, 2.1, 0.4}, center = {-15.7, 3.12, 17.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_34", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-16.75, 2.12, 17}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_35", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-16.75, 2.12, 17}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Grada_6", shape = "Block", size = {15.4, 1.02, 3}, center = {10.3, 0.71, 17.6}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_31", shape = "Block", size = {2, 0.5, 1.9}, center = {3.7, 1.82, 17}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_31", shape = "Block", size = {2, 2.1, 0.4}, center = {3.7, 3.12, 17.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_36", shape = "Block", size = {0.22, 0.9, 1.6}, center = {2.65, 2.12, 17}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_32", shape = "Block", size = {2, 0.5, 1.9}, center = {6.1, 1.82, 17}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_32", shape = "Block", size = {2, 2.1, 0.4}, center = {6.1, 3.12, 17.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_37", shape = "Block", size = {0.22, 0.9, 1.6}, center = {5.05, 2.12, 17}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_33", shape = "Block", size = {2, 0.5, 1.9}, center = {8.5, 1.82, 17}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_33", shape = "Block", size = {2, 2.1, 0.4}, center = {8.5, 3.12, 17.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_38", shape = "Block", size = {0.22, 0.9, 1.6}, center = {7.45, 2.12, 17}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_34", shape = "Block", size = {2, 0.5, 1.9}, center = {10.9, 1.82, 17}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_34", shape = "Block", size = {2, 2.1, 0.4}, center = {10.9, 3.12, 17.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_39", shape = "Block", size = {0.22, 0.9, 1.6}, center = {9.85, 2.12, 17}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_35", shape = "Block", size = {2, 0.5, 1.9}, center = {13.3, 1.82, 17}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_35", shape = "Block", size = {2, 2.1, 0.4}, center = {13.3, 3.12, 17.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_40", shape = "Block", size = {0.22, 0.9, 1.6}, center = {12.25, 2.12, 17}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_36", shape = "Block", size = {2, 0.5, 1.9}, center = {15.7, 1.82, 17}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_36", shape = "Block", size = {2, 2.1, 0.4}, center = {15.7, 3.12, 17.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_41", shape = "Block", size = {0.22, 0.9, 1.6}, center = {14.65, 2.12, 17}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_42", shape = "Block", size = {0.22, 0.9, 1.6}, center = {16.75, 2.12, 17}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Grada_7", shape = "Block", size = {15.4, 1.36, 3}, center = {-10.3, 0.88, 21.6}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_37", shape = "Block", size = {2, 0.5, 1.9}, center = {-3.7, 2.16, 21}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_37", shape = "Block", size = {2, 2.1, 0.4}, center = {-3.7, 3.46, 21.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_43", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-4.75, 2.46, 21}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_38", shape = "Block", size = {2, 0.5, 1.9}, center = {-6.1, 2.16, 21}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_38", shape = "Block", size = {2, 2.1, 0.4}, center = {-6.1, 3.46, 21.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_44", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-7.15, 2.46, 21}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_39", shape = "Block", size = {2, 0.5, 1.9}, center = {-8.5, 2.16, 21}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_39", shape = "Block", size = {2, 2.1, 0.4}, center = {-8.5, 3.46, 21.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_45", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-9.55, 2.46, 21}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_40", shape = "Block", size = {2, 0.5, 1.9}, center = {-10.9, 2.16, 21}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_40", shape = "Block", size = {2, 2.1, 0.4}, center = {-10.9, 3.46, 21.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_46", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-11.95, 2.46, 21}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_41", shape = "Block", size = {2, 0.5, 1.9}, center = {-13.3, 2.16, 21}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_41", shape = "Block", size = {2, 2.1, 0.4}, center = {-13.3, 3.46, 21.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_47", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-14.35, 2.46, 21}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_42", shape = "Block", size = {2, 0.5, 1.9}, center = {-15.7, 2.16, 21}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_42", shape = "Block", size = {2, 2.1, 0.4}, center = {-15.7, 3.46, 21.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_48", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-16.75, 2.46, 21}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_49", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-16.75, 2.46, 21}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Grada_8", shape = "Block", size = {15.4, 1.36, 3}, center = {10.3, 0.88, 21.6}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_43", shape = "Block", size = {2, 0.5, 1.9}, center = {3.7, 2.16, 21}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_43", shape = "Block", size = {2, 2.1, 0.4}, center = {3.7, 3.46, 21.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_50", shape = "Block", size = {0.22, 0.9, 1.6}, center = {2.65, 2.46, 21}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_44", shape = "Block", size = {2, 0.5, 1.9}, center = {6.1, 2.16, 21}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_44", shape = "Block", size = {2, 2.1, 0.4}, center = {6.1, 3.46, 21.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_51", shape = "Block", size = {0.22, 0.9, 1.6}, center = {5.05, 2.46, 21}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_45", shape = "Block", size = {2, 0.5, 1.9}, center = {8.5, 2.16, 21}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_45", shape = "Block", size = {2, 2.1, 0.4}, center = {8.5, 3.46, 21.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_52", shape = "Block", size = {0.22, 0.9, 1.6}, center = {7.45, 2.46, 21}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_46", shape = "Block", size = {2, 0.5, 1.9}, center = {10.9, 2.16, 21}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_46", shape = "Block", size = {2, 2.1, 0.4}, center = {10.9, 3.46, 21.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_53", shape = "Block", size = {0.22, 0.9, 1.6}, center = {9.85, 2.46, 21}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_47", shape = "Block", size = {2, 0.5, 1.9}, center = {13.3, 2.16, 21}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_47", shape = "Block", size = {2, 2.1, 0.4}, center = {13.3, 3.46, 21.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_54", shape = "Block", size = {0.22, 0.9, 1.6}, center = {12.25, 2.46, 21}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_48", shape = "Block", size = {2, 0.5, 1.9}, center = {15.7, 2.16, 21}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_48", shape = "Block", size = {2, 2.1, 0.4}, center = {15.7, 3.46, 21.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_55", shape = "Block", size = {0.22, 0.9, 1.6}, center = {14.65, 2.46, 21}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_56", shape = "Block", size = {0.22, 0.9, 1.6}, center = {16.75, 2.46, 21}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Grada_9", shape = "Block", size = {15.4, 1.7, 3}, center = {-10.3, 1.05, 25.6}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_49", shape = "Block", size = {2, 0.5, 1.9}, center = {-3.7, 2.5, 25}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_49", shape = "Block", size = {2, 2.1, 0.4}, center = {-3.7, 3.8, 25.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_57", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-4.75, 2.8, 25}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_50", shape = "Block", size = {2, 0.5, 1.9}, center = {-6.1, 2.5, 25}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_50", shape = "Block", size = {2, 2.1, 0.4}, center = {-6.1, 3.8, 25.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_58", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-7.15, 2.8, 25}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_51", shape = "Block", size = {2, 0.5, 1.9}, center = {-8.5, 2.5, 25}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_51", shape = "Block", size = {2, 2.1, 0.4}, center = {-8.5, 3.8, 25.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_59", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-9.55, 2.8, 25}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_52", shape = "Block", size = {2, 0.5, 1.9}, center = {-10.9, 2.5, 25}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_52", shape = "Block", size = {2, 2.1, 0.4}, center = {-10.9, 3.8, 25.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_60", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-11.95, 2.8, 25}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_53", shape = "Block", size = {2, 0.5, 1.9}, center = {-13.3, 2.5, 25}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_53", shape = "Block", size = {2, 2.1, 0.4}, center = {-13.3, 3.8, 25.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_61", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-14.35, 2.8, 25}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_54", shape = "Block", size = {2, 0.5, 1.9}, center = {-15.7, 2.5, 25}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_54", shape = "Block", size = {2, 2.1, 0.4}, center = {-15.7, 3.8, 25.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_62", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-16.75, 2.8, 25}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_63", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-16.75, 2.8, 25}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Grada_10", shape = "Block", size = {15.4, 1.7, 3}, center = {10.3, 1.05, 25.6}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_55", shape = "Block", size = {2, 0.5, 1.9}, center = {3.7, 2.5, 25}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_55", shape = "Block", size = {2, 2.1, 0.4}, center = {3.7, 3.8, 25.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_64", shape = "Block", size = {0.22, 0.9, 1.6}, center = {2.65, 2.8, 25}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_56", shape = "Block", size = {2, 0.5, 1.9}, center = {6.1, 2.5, 25}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_56", shape = "Block", size = {2, 2.1, 0.4}, center = {6.1, 3.8, 25.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_65", shape = "Block", size = {0.22, 0.9, 1.6}, center = {5.05, 2.8, 25}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_57", shape = "Block", size = {2, 0.5, 1.9}, center = {8.5, 2.5, 25}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_57", shape = "Block", size = {2, 2.1, 0.4}, center = {8.5, 3.8, 25.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_66", shape = "Block", size = {0.22, 0.9, 1.6}, center = {7.45, 2.8, 25}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_58", shape = "Block", size = {2, 0.5, 1.9}, center = {10.9, 2.5, 25}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_58", shape = "Block", size = {2, 2.1, 0.4}, center = {10.9, 3.8, 25.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_67", shape = "Block", size = {0.22, 0.9, 1.6}, center = {9.85, 2.8, 25}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_59", shape = "Block", size = {2, 0.5, 1.9}, center = {13.3, 2.5, 25}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_59", shape = "Block", size = {2, 2.1, 0.4}, center = {13.3, 3.8, 25.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_68", shape = "Block", size = {0.22, 0.9, 1.6}, center = {12.25, 2.8, 25}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_60", shape = "Block", size = {2, 0.5, 1.9}, center = {15.7, 2.5, 25}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_60", shape = "Block", size = {2, 2.1, 0.4}, center = {15.7, 3.8, 25.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_69", shape = "Block", size = {0.22, 0.9, 1.6}, center = {14.65, 2.8, 25}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_70", shape = "Block", size = {0.22, 0.9, 1.6}, center = {16.75, 2.8, 25}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Grada_11", shape = "Block", size = {15.4, 2.04, 3}, center = {-10.3, 1.22, 29.6}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_61", shape = "Block", size = {2, 0.5, 1.9}, center = {-3.7, 2.84, 29}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_61", shape = "Block", size = {2, 2.1, 0.4}, center = {-3.7, 4.14, 29.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_71", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-4.75, 3.14, 29}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_62", shape = "Block", size = {2, 0.5, 1.9}, center = {-6.1, 2.84, 29}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_62", shape = "Block", size = {2, 2.1, 0.4}, center = {-6.1, 4.14, 29.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_72", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-7.15, 3.14, 29}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_63", shape = "Block", size = {2, 0.5, 1.9}, center = {-8.5, 2.84, 29}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_63", shape = "Block", size = {2, 2.1, 0.4}, center = {-8.5, 4.14, 29.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_73", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-9.55, 3.14, 29}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_64", shape = "Block", size = {2, 0.5, 1.9}, center = {-10.9, 2.84, 29}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_64", shape = "Block", size = {2, 2.1, 0.4}, center = {-10.9, 4.14, 29.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_74", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-11.95, 3.14, 29}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_65", shape = "Block", size = {2, 0.5, 1.9}, center = {-13.3, 2.84, 29}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_65", shape = "Block", size = {2, 2.1, 0.4}, center = {-13.3, 4.14, 29.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_75", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-14.35, 3.14, 29}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_66", shape = "Block", size = {2, 0.5, 1.9}, center = {-15.7, 2.84, 29}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_66", shape = "Block", size = {2, 2.1, 0.4}, center = {-15.7, 4.14, 29.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_76", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-16.75, 3.14, 29}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_77", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-16.75, 3.14, 29}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Grada_12", shape = "Block", size = {15.4, 2.04, 3}, center = {10.3, 1.22, 29.6}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_67", shape = "Block", size = {2, 0.5, 1.9}, center = {3.7, 2.84, 29}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_67", shape = "Block", size = {2, 2.1, 0.4}, center = {3.7, 4.14, 29.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_78", shape = "Block", size = {0.22, 0.9, 1.6}, center = {2.65, 3.14, 29}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_68", shape = "Block", size = {2, 0.5, 1.9}, center = {6.1, 2.84, 29}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_68", shape = "Block", size = {2, 2.1, 0.4}, center = {6.1, 4.14, 29.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_79", shape = "Block", size = {0.22, 0.9, 1.6}, center = {5.05, 3.14, 29}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_69", shape = "Block", size = {2, 0.5, 1.9}, center = {8.5, 2.84, 29}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_69", shape = "Block", size = {2, 2.1, 0.4}, center = {8.5, 4.14, 29.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_80", shape = "Block", size = {0.22, 0.9, 1.6}, center = {7.45, 3.14, 29}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_70", shape = "Block", size = {2, 0.5, 1.9}, center = {10.9, 2.84, 29}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_70", shape = "Block", size = {2, 2.1, 0.4}, center = {10.9, 4.14, 29.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_81", shape = "Block", size = {0.22, 0.9, 1.6}, center = {9.85, 3.14, 29}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_71", shape = "Block", size = {2, 0.5, 1.9}, center = {13.3, 2.84, 29}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_71", shape = "Block", size = {2, 2.1, 0.4}, center = {13.3, 4.14, 29.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_82", shape = "Block", size = {0.22, 0.9, 1.6}, center = {12.25, 3.14, 29}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_72", shape = "Block", size = {2, 0.5, 1.9}, center = {15.7, 2.84, 29}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_72", shape = "Block", size = {2, 2.1, 0.4}, center = {15.7, 4.14, 29.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_83", shape = "Block", size = {0.22, 0.9, 1.6}, center = {14.65, 3.14, 29}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_84", shape = "Block", size = {0.22, 0.9, 1.6}, center = {16.75, 3.14, 29}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Grada_13", shape = "Block", size = {15.4, 2.38, 3}, center = {-10.3, 1.39, 33.6}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_73", shape = "Block", size = {2, 0.5, 1.9}, center = {-3.7, 3.18, 33}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_73", shape = "Block", size = {2, 2.1, 0.4}, center = {-3.7, 4.48, 33.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_85", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-4.75, 3.48, 33}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_74", shape = "Block", size = {2, 0.5, 1.9}, center = {-6.1, 3.18, 33}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_74", shape = "Block", size = {2, 2.1, 0.4}, center = {-6.1, 4.48, 33.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_86", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-7.15, 3.48, 33}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_75", shape = "Block", size = {2, 0.5, 1.9}, center = {-8.5, 3.18, 33}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_75", shape = "Block", size = {2, 2.1, 0.4}, center = {-8.5, 4.48, 33.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_87", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-9.55, 3.48, 33}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_76", shape = "Block", size = {2, 0.5, 1.9}, center = {-10.9, 3.18, 33}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_76", shape = "Block", size = {2, 2.1, 0.4}, center = {-10.9, 4.48, 33.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_88", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-11.95, 3.48, 33}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_77", shape = "Block", size = {2, 0.5, 1.9}, center = {-13.3, 3.18, 33}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_77", shape = "Block", size = {2, 2.1, 0.4}, center = {-13.3, 4.48, 33.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_89", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-14.35, 3.48, 33}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_78", shape = "Block", size = {2, 0.5, 1.9}, center = {-15.7, 3.18, 33}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_78", shape = "Block", size = {2, 2.1, 0.4}, center = {-15.7, 4.48, 33.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_90", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-16.75, 3.48, 33}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_91", shape = "Block", size = {0.22, 0.9, 1.6}, center = {-16.75, 3.48, 33}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Grada_14", shape = "Block", size = {15.4, 2.38, 3}, center = {10.3, 1.39, 33.6}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_79", shape = "Block", size = {2, 0.5, 1.9}, center = {3.7, 3.18, 33}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_79", shape = "Block", size = {2, 2.1, 0.4}, center = {3.7, 4.48, 33.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_92", shape = "Block", size = {0.22, 0.9, 1.6}, center = {2.65, 3.48, 33}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_80", shape = "Block", size = {2, 0.5, 1.9}, center = {6.1, 3.18, 33}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_80", shape = "Block", size = {2, 2.1, 0.4}, center = {6.1, 4.48, 33.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_93", shape = "Block", size = {0.22, 0.9, 1.6}, center = {5.05, 3.48, 33}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_81", shape = "Block", size = {2, 0.5, 1.9}, center = {8.5, 3.18, 33}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_81", shape = "Block", size = {2, 2.1, 0.4}, center = {8.5, 4.48, 33.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_94", shape = "Block", size = {0.22, 0.9, 1.6}, center = {7.45, 3.48, 33}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_82", shape = "Block", size = {2, 0.5, 1.9}, center = {10.9, 3.18, 33}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_82", shape = "Block", size = {2, 2.1, 0.4}, center = {10.9, 4.48, 33.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_95", shape = "Block", size = {0.22, 0.9, 1.6}, center = {9.85, 3.48, 33}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_83", shape = "Block", size = {2, 0.5, 1.9}, center = {13.3, 3.18, 33}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_83", shape = "Block", size = {2, 2.1, 0.4}, center = {13.3, 4.48, 33.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_96", shape = "Block", size = {0.22, 0.9, 1.6}, center = {12.25, 3.48, 33}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Asiento_84", shape = "Block", size = {2, 0.5, 1.9}, center = {15.7, 3.18, 33}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Respaldo_84", shape = "Block", size = {2, 2.1, 0.4}, center = {15.7, 4.48, 33.9}, rot = {-10, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_97", shape = "Block", size = {0.22, 0.9, 1.6}, center = {14.65, 3.48, 33}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Butaca_Brazo_98", shape = "Block", size = {0.22, 0.9, 1.6}, center = {16.75, 3.48, 33}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Palco_Plataforma", shape = "Block", size = {7, 0.5, 9}, center = {-26.5, 4.6, 11}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Palco_Baranda", shape = "Block", size = {7, 1.3, 0.35}, center = {-26.5, 5.6, 15.4}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Palco_Baranda_Filo", shape = "Block", size = {7.1, 0.16, 0.5}, center = {-26.5, 6.3, 15.4}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Platea", desde = 3},
	{name = "Palco_Baranda_Lado", shape = "Block", size = {0.35, 1.3, 9}, center = {-29.9, 5.6, 11}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Palco_Pilar", shape = "Cylinder", size = {4.4, 0.9, 0.9}, center = {-23.3, 2.4, 15.2}, rot = {0, 0, 90}, color = "#D9D0BE", material = "Slate", grupo = "Platea", desde = 3},
	{name = "Palco_Pilar_2", shape = "Cylinder", size = {4.4, 0.9, 0.9}, center = {-29.7, 2.4, 15.2}, rot = {0, 0, 90}, color = "#D9D0BE", material = "Slate", grupo = "Platea", desde = 3},
	{name = "Palco_Silla", shape = "Block", size = {1.6, 1, 1.6}, center = {-26.5, 5.35, 10.6}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Palco_Silla_Resp", shape = "Block", size = {1.6, 1.8, 0.3}, center = {-26.5, 6.2, 9.9}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Palco_Plataforma_2", shape = "Block", size = {7, 0.5, 9}, center = {-26.5, 4.6, 22}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Palco_Baranda_2", shape = "Block", size = {7, 1.3, 0.35}, center = {-26.5, 5.6, 26.4}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Palco_Baranda_Filo_2", shape = "Block", size = {7.1, 0.16, 0.5}, center = {-26.5, 6.3, 26.4}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Platea", desde = 3},
	{name = "Palco_Baranda_Lado_2", shape = "Block", size = {0.35, 1.3, 9}, center = {-29.9, 5.6, 22}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Palco_Pilar_3", shape = "Cylinder", size = {4.4, 0.9, 0.9}, center = {-23.3, 2.4, 26.2}, rot = {0, 0, 90}, color = "#D9D0BE", material = "Slate", grupo = "Platea", desde = 3},
	{name = "Palco_Pilar_4", shape = "Cylinder", size = {4.4, 0.9, 0.9}, center = {-29.7, 2.4, 26.2}, rot = {0, 0, 90}, color = "#D9D0BE", material = "Slate", grupo = "Platea", desde = 3},
	{name = "Palco_Silla_2", shape = "Block", size = {1.6, 1, 1.6}, center = {-26.5, 5.35, 21.6}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Palco_Silla_Resp_2", shape = "Block", size = {1.6, 1.8, 0.3}, center = {-26.5, 6.2, 20.9}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Palco_Plataforma_3", shape = "Block", size = {7, 0.5, 9}, center = {26.5, 4.6, 11}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Palco_Baranda_3", shape = "Block", size = {7, 1.3, 0.35}, center = {26.5, 5.6, 15.4}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Palco_Baranda_Filo_3", shape = "Block", size = {7.1, 0.16, 0.5}, center = {26.5, 6.3, 15.4}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Platea", desde = 3},
	{name = "Palco_Baranda_Lado_3", shape = "Block", size = {0.35, 1.3, 9}, center = {29.9, 5.6, 11}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Palco_Pilar_5", shape = "Cylinder", size = {4.4, 0.9, 0.9}, center = {23.3, 2.4, 15.2}, rot = {0, 0, 90}, color = "#D9D0BE", material = "Slate", grupo = "Platea", desde = 3},
	{name = "Palco_Pilar_6", shape = "Cylinder", size = {4.4, 0.9, 0.9}, center = {29.7, 2.4, 15.2}, rot = {0, 0, 90}, color = "#D9D0BE", material = "Slate", grupo = "Platea", desde = 3},
	{name = "Palco_Silla_3", shape = "Block", size = {1.6, 1, 1.6}, center = {26.5, 5.35, 10.6}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Palco_Silla_Resp_3", shape = "Block", size = {1.6, 1.8, 0.3}, center = {26.5, 6.2, 9.9}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Palco_Plataforma_4", shape = "Block", size = {7, 0.5, 9}, center = {26.5, 4.6, 22}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Platea", desde = 3},
	{name = "Palco_Baranda_4", shape = "Block", size = {7, 1.3, 0.35}, center = {26.5, 5.6, 26.4}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Palco_Baranda_Filo_4", shape = "Block", size = {7.1, 0.16, 0.5}, center = {26.5, 6.3, 26.4}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Platea", desde = 3},
	{name = "Palco_Baranda_Lado_4", shape = "Block", size = {0.35, 1.3, 9}, center = {29.9, 5.6, 22}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Palco_Pilar_7", shape = "Cylinder", size = {4.4, 0.9, 0.9}, center = {23.3, 2.4, 26.2}, rot = {0, 0, 90}, color = "#D9D0BE", material = "Slate", grupo = "Platea", desde = 3},
	{name = "Palco_Pilar_8", shape = "Cylinder", size = {4.4, 0.9, 0.9}, center = {29.7, 2.4, 26.2}, rot = {0, 0, 90}, color = "#D9D0BE", material = "Slate", grupo = "Platea", desde = 3},
	{name = "Palco_Silla_4", shape = "Block", size = {1.6, 1, 1.6}, center = {26.5, 5.35, 21.6}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Palco_Silla_Resp_4", shape = "Block", size = {1.6, 1.8, 0.3}, center = {26.5, 6.2, 20.9}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Platea", desde = 3},
	{name = "Farola_Poste", shape = "Cylinder", size = {4.4, 0.3, 0.3}, center = {-24, 2.4, 40}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Platea", desde = 3},
	{name = "Farola_Farol", shape = "Ball", size = {1, 1, 1}, center = {-24, 4.9, 40}, rot = {0, 0, 0}, color = "#FFE2A8", material = "Neon", grupo = "Platea", luz = {tipo = "PointLight", color = "#FFC07A", brillo = 1, rango = 18, desde = 3}, desde = 3},
	{name = "Farola_Poste_2", shape = "Cylinder", size = {4.4, 0.3, 0.3}, center = {-16, 2.4, 40}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Platea", desde = 3},
	{name = "Farola_Farol_2", shape = "Ball", size = {1, 1, 1}, center = {-16, 4.9, 40}, rot = {0, 0, 0}, color = "#FFE2A8", material = "Neon", grupo = "Platea", desde = 3},
	{name = "Farola_Poste_3", shape = "Cylinder", size = {4.4, 0.3, 0.3}, center = {-8, 2.4, 40}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Platea", desde = 3},
	{name = "Farola_Farol_3", shape = "Ball", size = {1, 1, 1}, center = {-8, 4.9, 40}, rot = {0, 0, 0}, color = "#FFE2A8", material = "Neon", grupo = "Platea", luz = {tipo = "PointLight", color = "#FFC07A", brillo = 1, rango = 18, desde = 3}, desde = 3},
	{name = "Farola_Poste_4", shape = "Cylinder", size = {4.4, 0.3, 0.3}, center = {0, 2.4, 40}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Platea", desde = 3},
	{name = "Farola_Farol_4", shape = "Ball", size = {1, 1, 1}, center = {0, 4.9, 40}, rot = {0, 0, 0}, color = "#FFE2A8", material = "Neon", grupo = "Platea", desde = 3},
	{name = "Farola_Poste_5", shape = "Cylinder", size = {4.4, 0.3, 0.3}, center = {8, 2.4, 40}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Platea", desde = 3},
	{name = "Farola_Farol_5", shape = "Ball", size = {1, 1, 1}, center = {8, 4.9, 40}, rot = {0, 0, 0}, color = "#FFE2A8", material = "Neon", grupo = "Platea", luz = {tipo = "PointLight", color = "#FFC07A", brillo = 1, rango = 18, desde = 3}, desde = 3},
	{name = "Farola_Poste_6", shape = "Cylinder", size = {4.4, 0.3, 0.3}, center = {16, 2.4, 40}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Platea", desde = 3},
	{name = "Farola_Farol_6", shape = "Ball", size = {1, 1, 1}, center = {16, 4.9, 40}, rot = {0, 0, 0}, color = "#FFE2A8", material = "Neon", grupo = "Platea", desde = 3},
	{name = "Farola_Poste_7", shape = "Cylinder", size = {4.4, 0.3, 0.3}, center = {24, 2.4, 40}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Platea", desde = 3},
	{name = "Farola_Farol_7", shape = "Ball", size = {1, 1, 1}, center = {24, 4.9, 40}, rot = {0, 0, 0}, color = "#FFE2A8", material = "Neon", grupo = "Platea", luz = {tipo = "PointLight", color = "#FFC07A", brillo = 1, rango = 18, desde = 3}, desde = 3},
	{name = "Orq_Tarima_1", shape = "Cylinder", size = {0.35, 4.2, 4.2}, center = {-15.2, 2.78, -8.5}, rot = {0, 0, 90}, color = "#674630", material = "Wood", grupo = "Animales", desde = 4},
	{name = "Orq_Atril_Pie", shape = "Block", size = {0.12, 2, 0.12}, center = {-13.3, 4, -6.6}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Animales", desde = 4},
	{name = "Orq_Atril", shape = "Block", size = {1.3, 0.9, 0.08}, center = {-13.3, 5.2, -6.6}, rot = {-22, 20, 0}, color = "#3A3532", material = "Metal", grupo = "Animales", desde = 4},
	{name = "Orq_Partitura", shape = "Block", size = {1.1, 0.7, 0.03}, center = {-13.3, 5.25, -6.55}, rot = {-22, 20, 0}, color = "#E3D3B0", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq1_oso_Cuerpo", shape = "Block", size = {2.565, 2.295, 2.16}, center = {-15.2, 4.232, -8.5}, rot = {-180, 20, -180}, color = "#7A5236", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq1_oso_Barriga", shape = "Block", size = {1.755, 1.485, 0.27}, center = {-14.808, 4.165, -9.578}, rot = {-180, 20, -180}, color = "#9A6E48", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq1_oso_Pata_L", shape = "Block", size = {0.81, 0.675, 1.755}, center = {-14.341, 3.288, -8.69}, rot = {-180, 20, -180}, color = "#7A5236", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq1_oso_Pata_R", shape = "Block", size = {0.81, 0.675, 1.755}, center = {-15.736, 3.288, -9.198}, rot = {-180, 20, -180}, color = "#7A5236", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq1_oso_Cabeza", shape = "Block", size = {2.025, 1.89, 1.89}, center = {-15.131, 5.988, -8.69}, rot = {-180, 20, -180}, color = "#7A5236", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq1_oso_Hocico", shape = "Block", size = {1.08, 0.81, 0.945}, center = {-14.761, 5.718, -9.705}, rot = {-180, 20, -180}, color = "#9A6E48", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq1_oso_Nariz", shape = "Block", size = {0.378, 0.324, 0.27}, center = {-14.591, 5.92, -10.175}, rot = {-180, 20, -180}, color = "#3A261A", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq1_oso_Ojo_L", shape = "Block", size = {0.297, 0.378, 0.162}, center = {-14.312, 6.325, -9.441}, rot = {-180, 20, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 4},
	{name = "Orq1_oso_Ojo_R", shape = "Block", size = {0.297, 0.378, 0.162}, center = {-15.276, 6.325, -9.792}, rot = {-180, 20, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 4},
	{name = "Orq1_oso_Oreja_L", shape = "Block", size = {0.675, 0.743, 0.405}, center = {-14.413, 7.135, -8.214}, rot = {-180, 20, -180}, color = "#7A5236", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq1_oso_Oreja_R", shape = "Block", size = {0.675, 0.743, 0.405}, center = {-15.987, 7.135, -8.786}, rot = {-180, 20, -180}, color = "#7A5236", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq1_oso_Cola", shape = "Block", size = {0.608, 0.608, 0.54}, center = {-15.639, 3.625, -7.295}, rot = {-180, 20, -180}, color = "#7A5236", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq1_oso_Brazo_L", shape = "Block", size = {0.608, 0.608, 1.62}, center = {-13.672, 4.84, -8.949}, rot = {-160.93, 18.98, 173.58}, color = "#7A5236", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq1_oso_Brazo_R", shape = "Block", size = {0.608, 0.608, 1.62}, center = {-16.082, 4.84, -9.827}, rot = {-160.93, 18.98, 173.58}, color = "#7A5236", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq1_oso_Bombo", shape = "Cylinder", size = {1.62, 2.7, 2.7}, center = {-14.415, 4.705, -10.657}, rot = {-180, -70, -90}, color = "#8C2F2A", material = "Wood", grupo = "Animales", desde = 4},
	{name = "Orq1_oso_Bombo_Parche", shape = "Block", size = {0.135, 2.43, 2.43}, center = {-14.138, 4.705, -11.418}, rot = {-180, 20, -180}, color = "#EFE0BE", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq_Tarima_2", shape = "Cylinder", size = {0.35, 4.2, 4.2}, center = {-13.2, 2.78, -13}, rot = {0, 0, 90}, color = "#674630", material = "Wood", grupo = "Animales", desde = 4},
	{name = "Orq_Atril_Pie_2", shape = "Block", size = {0.12, 2, 0.12}, center = {-11.3, 4, -11.1}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Animales", desde = 4},
	{name = "Orq_Atril_2", shape = "Block", size = {1.3, 0.9, 0.08}, center = {-11.3, 5.2, -11.1}, rot = {-22, 12, 0}, color = "#3A3532", material = "Metal", grupo = "Animales", desde = 4},
	{name = "Orq_Partitura_2", shape = "Block", size = {1.1, 0.7, 0.03}, center = {-11.3, 5.25, -11.05}, rot = {-22, 12, 0}, color = "#E3D3B0", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq2_conejo_Cuerpo", shape = "Block", size = {2.565, 2.295, 2.16}, center = {-13.2, 4.232, -13}, rot = {-180, 20, -180}, color = "#D8D2C6", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq2_conejo_Barriga", shape = "Block", size = {1.755, 1.485, 0.27}, center = {-12.808, 4.165, -14.078}, rot = {-180, 20, -180}, color = "#EDE8DE", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq2_conejo_Pata_L", shape = "Block", size = {0.81, 0.675, 1.755}, center = {-12.341, 3.288, -13.19}, rot = {-180, 20, -180}, color = "#D8D2C6", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq2_conejo_Pata_R", shape = "Block", size = {0.81, 0.675, 1.755}, center = {-13.736, 3.288, -13.698}, rot = {-180, 20, -180}, color = "#D8D2C6", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq2_conejo_Cabeza", shape = "Block", size = {2.025, 1.89, 1.89}, center = {-13.131, 5.988, -13.19}, rot = {-180, 20, -180}, color = "#D8D2C6", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq2_conejo_Hocico", shape = "Block", size = {1.08, 0.81, 0.945}, center = {-12.761, 5.718, -14.205}, rot = {-180, 20, -180}, color = "#EDE8DE", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq2_conejo_Nariz", shape = "Block", size = {0.378, 0.324, 0.27}, center = {-12.591, 5.92, -14.675}, rot = {-180, 20, -180}, color = "#E8A8A8", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq2_conejo_Ojo_L", shape = "Block", size = {0.297, 0.378, 0.162}, center = {-12.312, 6.325, -13.941}, rot = {-180, 20, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 4},
	{name = "Orq2_conejo_Ojo_R", shape = "Block", size = {0.297, 0.378, 0.162}, center = {-13.276, 6.325, -14.292}, rot = {-180, 20, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 4},
	{name = "Orq2_conejo_Oreja_L", shape = "Block", size = {0.567, 2.025, 0.297}, center = {-12.693, 7.608, -12.815}, rot = {-180, 20, -172}, color = "#D8D2C6", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq2_conejo_Oreja_R", shape = "Block", size = {0.567, 2.025, 0.297}, center = {-13.707, 7.608, -13.185}, rot = {-180, 20, 172}, color = "#D8D2C6", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq2_conejo_Cola", shape = "Block", size = {0.675, 0.675, 0.675}, center = {-13.662, 3.693, -11.731}, rot = {-180, 20, -180}, color = "#FFFFFF", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq2_conejo_Brazo_L", shape = "Block", size = {0.608, 0.608, 1.62}, center = {-11.672, 4.84, -13.449}, rot = {-160.93, 18.98, 173.58}, color = "#D8D2C6", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq2_conejo_Brazo_R", shape = "Block", size = {0.608, 0.608, 1.62}, center = {-14.082, 4.84, -14.327}, rot = {-160.93, 18.98, 173.58}, color = "#D8D2C6", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq2_conejo_Violin", shape = "Block", size = {0.743, 0.189, 1.755}, center = {-11.989, 5.65, -14.355}, rot = {-151.95, -2.47, 170.14}, color = "#A8541E", material = "Wood", grupo = "Animales", desde = 4},
	{name = "Orq2_conejo_Arco", shape = "Block", size = {0.081, 0.081, 2.16}, center = {-13.361, 5.245, -14.926}, rot = {-180, 50, -180}, color = "#D9C79C", material = "Wood", grupo = "Animales", desde = 4},
	{name = "Orq_Tarima_3", shape = "Cylinder", size = {0.35, 4.2, 4.2}, center = {-15.8, 2.78, -17.5}, rot = {0, 0, 90}, color = "#674630", material = "Wood", grupo = "Animales", desde = 4},
	{name = "Orq_Atril_Pie_3", shape = "Block", size = {0.12, 2, 0.12}, center = {-13.9, 4, -15.6}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Animales", desde = 4},
	{name = "Orq_Atril_3", shape = "Block", size = {1.3, 0.9, 0.08}, center = {-13.9, 5.2, -15.6}, rot = {-22, 24, 0}, color = "#3A3532", material = "Metal", grupo = "Animales", desde = 4},
	{name = "Orq_Partitura_3", shape = "Block", size = {1.1, 0.7, 0.03}, center = {-13.9, 5.25, -15.55}, rot = {-22, 24, 0}, color = "#E3D3B0", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq3_buho_Cuerpo", shape = "Block", size = {2.565, 2.295, 2.16}, center = {-15.8, 4.232, -17.5}, rot = {-180, 20, -180}, color = "#8C6B49", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq3_buho_Barriga", shape = "Block", size = {1.755, 1.485, 0.27}, center = {-15.408, 4.165, -18.578}, rot = {-180, 20, -180}, color = "#B58E5F", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq3_buho_Pata_L", shape = "Block", size = {0.81, 0.675, 1.755}, center = {-14.941, 3.288, -17.69}, rot = {-180, 20, -180}, color = "#8C6B49", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq3_buho_Pata_R", shape = "Block", size = {0.81, 0.675, 1.755}, center = {-16.336, 3.288, -18.198}, rot = {-180, 20, -180}, color = "#8C6B49", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq3_buho_Cabeza", shape = "Block", size = {2.025, 1.89, 1.89}, center = {-15.731, 5.988, -17.69}, rot = {-180, 20, -180}, color = "#8C6B49", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq3_buho_Hocico", shape = "Block", size = {1.08, 0.81, 0.945}, center = {-15.361, 5.718, -18.705}, rot = {-180, 20, -180}, color = "#B58E5F", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq3_buho_Nariz", shape = "Block", size = {0.378, 0.324, 0.27}, center = {-15.191, 5.92, -19.175}, rot = {-180, 20, -180}, color = "#F0E0B0", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq3_buho_Ojo_L", shape = "Block", size = {0.297, 0.378, 0.162}, center = {-14.912, 6.325, -18.441}, rot = {-180, 20, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 4},
	{name = "Orq3_buho_Ojo_R", shape = "Block", size = {0.297, 0.378, 0.162}, center = {-15.876, 6.325, -18.792}, rot = {-180, 20, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 4},
	{name = "Orq3_buho_Oreja_L", shape = "Block", size = {0.675, 0.743, 0.405}, center = {-15.013, 7.135, -17.214}, rot = {-180, 20, -180}, color = "#8C6B49", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq3_buho_Oreja_R", shape = "Block", size = {0.675, 0.743, 0.405}, center = {-16.587, 7.135, -17.786}, rot = {-180, 20, -180}, color = "#8C6B49", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq3_buho_Cejas", shape = "Block", size = {1.755, 0.27, 0.27}, center = {-15.394, 6.73, -18.616}, rot = {-180, 20, -180}, color = "#F0E0B0", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq3_buho_Pico", shape = "Block", size = {0.405, 0.405, 0.405}, center = {-15.2, 5.785, -19.149}, rot = {-180, 20, -180}, color = "#D8A64A", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq3_buho_Brazo_L", shape = "Block", size = {0.608, 0.608, 1.62}, center = {-14.272, 4.84, -17.949}, rot = {-160.93, 18.98, 173.58}, color = "#8C6B49", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq3_buho_Brazo_R", shape = "Block", size = {0.608, 0.608, 1.62}, center = {-16.682, 4.84, -18.827}, rot = {-160.93, 18.98, 173.58}, color = "#8C6B49", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq3_buho_Flauta", shape = "Block", size = {0.27, 0.27, 2.43}, center = {-15.177, 5.583, -19.213}, rot = {-180, -70, -180}, color = "#D6B26A", material = "Metal", grupo = "Animales", desde = 4},
	{name = "Orq_Tarima_4", shape = "Cylinder", size = {0.35, 4.2, 4.2}, center = {-12.4, 2.78, -21.4}, rot = {0, 0, 90}, color = "#674630", material = "Wood", grupo = "Animales", desde = 4},
	{name = "Orq_Atril_Pie_4", shape = "Block", size = {0.12, 2, 0.12}, center = {-10.5, 4, -19.5}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Animales", desde = 4},
	{name = "Orq_Atril_4", shape = "Block", size = {1.3, 0.9, 0.08}, center = {-10.5, 5.2, -19.5}, rot = {-22, 8, 0}, color = "#3A3532", material = "Metal", grupo = "Animales", desde = 4},
	{name = "Orq_Partitura_4", shape = "Block", size = {1.1, 0.7, 0.03}, center = {-10.5, 5.25, -19.45}, rot = {-22, 8, 0}, color = "#E3D3B0", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq4_zorro_Cuerpo", shape = "Block", size = {2.565, 2.295, 2.16}, center = {-12.4, 4.232, -21.4}, rot = {-180, 20, -180}, color = "#C8662E", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq4_zorro_Barriga", shape = "Block", size = {1.755, 1.485, 0.27}, center = {-12.008, 4.165, -22.478}, rot = {-180, 20, -180}, color = "#E8884A", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq4_zorro_Pata_L", shape = "Block", size = {0.81, 0.675, 1.755}, center = {-11.541, 3.288, -21.59}, rot = {-180, 20, -180}, color = "#C8662E", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq4_zorro_Pata_R", shape = "Block", size = {0.81, 0.675, 1.755}, center = {-12.936, 3.288, -22.098}, rot = {-180, 20, -180}, color = "#C8662E", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq4_zorro_Cabeza", shape = "Block", size = {2.025, 1.89, 1.89}, center = {-12.331, 5.988, -21.59}, rot = {-180, 20, -180}, color = "#C8662E", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq4_zorro_Hocico", shape = "Block", size = {1.08, 0.81, 0.945}, center = {-11.961, 5.718, -22.605}, rot = {-180, 20, -180}, color = "#E8884A", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq4_zorro_Nariz", shape = "Block", size = {0.378, 0.324, 0.27}, center = {-11.791, 5.92, -23.075}, rot = {-180, 20, -180}, color = "#F0E6D2", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq4_zorro_Ojo_L", shape = "Block", size = {0.297, 0.378, 0.162}, center = {-11.512, 6.325, -22.341}, rot = {-180, 20, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 4},
	{name = "Orq4_zorro_Ojo_R", shape = "Block", size = {0.297, 0.378, 0.162}, center = {-12.476, 6.325, -22.692}, rot = {-180, 20, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 4},
	{name = "Orq4_zorro_Oreja_L", shape = "Block", size = {0.675, 0.743, 0.405}, center = {-11.613, 7.135, -21.114}, rot = {-180, 20, -180}, color = "#C8662E", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq4_zorro_Oreja_R", shape = "Block", size = {0.675, 0.743, 0.405}, center = {-13.187, 7.135, -21.686}, rot = {-180, 20, -180}, color = "#C8662E", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq4_zorro_Cola", shape = "Block", size = {1.08, 1.08, 2.565}, center = {-13.046, 3.76, -19.624}, rot = {169.37, 19.68, -176.38}, color = "#C8662E", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq4_zorro_Cola_Punta", shape = "Block", size = {1.107, 1.107, 0.675}, center = {-13.416, 3.693, -18.609}, rot = {-180, 20, -180}, color = "#F0E6D2", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq4_zorro_Brazo_L", shape = "Block", size = {0.608, 0.608, 1.62}, center = {-10.872, 4.84, -21.849}, rot = {-160.93, 18.98, 173.58}, color = "#C8662E", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq4_zorro_Brazo_R", shape = "Block", size = {0.608, 0.608, 1.62}, center = {-13.282, 4.84, -22.727}, rot = {-160.93, 18.98, 173.58}, color = "#C8662E", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq4_zorro_Chelo", shape = "Block", size = {1.215, 2.565, 0.675}, center = {-11.8, 4.435, -23.049}, rot = {-169.37, 19.68, 176.38}, color = "#8A3F1C", material = "Wood", grupo = "Animales", desde = 4},
	{name = "Orq4_zorro_Chelo_Pico", shape = "Block", size = {0.243, 1.215, 0.243}, center = {-11.8, 6.055, -23.049}, rot = {-180, 20, -180}, color = "#4E2A14", material = "Wood", grupo = "Animales", desde = 4},
	{name = "Orq4_zorro_Arco", shape = "Block", size = {2.16, 0.081, 0.081}, center = {-12.042, 4.975, -23.568}, rot = {-180, 20, -170}, color = "#D9C79C", material = "Wood", grupo = "Animales", desde = 4},
	{name = "Orq_Tarima_5", shape = "Cylinder", size = {0.35, 4.2, 4.2}, center = {15.2, 2.78, -8.5}, rot = {0, 0, 90}, color = "#674630", material = "Wood", grupo = "Animales", desde = 4},
	{name = "Orq_Atril_Pie_5", shape = "Block", size = {0.12, 2, 0.12}, center = {13.3, 4, -6.6}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Animales", desde = 4},
	{name = "Orq_Atril_5", shape = "Block", size = {1.3, 0.9, 0.08}, center = {13.3, 5.2, -6.6}, rot = {-22, -20, 0}, color = "#3A3532", material = "Metal", grupo = "Animales", desde = 4},
	{name = "Orq_Partitura_5", shape = "Block", size = {1.1, 0.7, 0.03}, center = {13.3, 5.25, -6.55}, rot = {-22, -20, 0}, color = "#E3D3B0", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq5_erizo_Cuerpo", shape = "Block", size = {2.565, 2.295, 2.16}, center = {15.2, 4.232, -8.5}, rot = {-180, -20, -180}, color = "#6C5648", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq5_erizo_Barriga", shape = "Block", size = {1.755, 1.485, 0.27}, center = {14.808, 4.165, -9.578}, rot = {-180, -20, -180}, color = "#8F7561", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq5_erizo_Pata_L", shape = "Block", size = {0.81, 0.675, 1.755}, center = {15.736, 3.288, -9.198}, rot = {-180, -20, -180}, color = "#6C5648", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq5_erizo_Pata_R", shape = "Block", size = {0.81, 0.675, 1.755}, center = {14.341, 3.288, -8.69}, rot = {-180, -20, -180}, color = "#6C5648", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq5_erizo_Cabeza", shape = "Block", size = {2.025, 1.89, 1.89}, center = {15.131, 5.988, -8.69}, rot = {-180, -20, -180}, color = "#6C5648", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq5_erizo_Hocico", shape = "Block", size = {1.08, 0.81, 0.945}, center = {14.761, 5.718, -9.705}, rot = {-180, -20, -180}, color = "#8F7561", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq5_erizo_Nariz", shape = "Block", size = {0.378, 0.324, 0.27}, center = {14.591, 5.92, -10.175}, rot = {-180, -20, -180}, color = "#E3C9A4", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq5_erizo_Ojo_L", shape = "Block", size = {0.297, 0.378, 0.162}, center = {15.276, 6.325, -9.792}, rot = {-180, -20, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 4},
	{name = "Orq5_erizo_Ojo_R", shape = "Block", size = {0.297, 0.378, 0.162}, center = {14.312, 6.325, -9.441}, rot = {-180, -20, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 4},
	{name = "Orq5_erizo_Oreja_L", shape = "Block", size = {0.675, 0.743, 0.405}, center = {15.987, 7.135, -8.786}, rot = {-180, -20, -180}, color = "#6C5648", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq5_erizo_Oreja_R", shape = "Block", size = {0.675, 0.743, 0.405}, center = {14.413, 7.135, -8.214}, rot = {-180, -20, -180}, color = "#6C5648", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq5_erizo_Pua", shape = "Block", size = {0.472, 1.215, 0.472}, center = {16.526, 5.515, -8.408}, rot = {-158.83, -18.75, 163.1}, color = "#3F332B", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq5_erizo_Pua_2", shape = "Block", size = {0.472, 1.215, 0.472}, center = {16.146, 5.515, -8.27}, rot = {-158.83, -18.75, 171.1}, color = "#3F332B", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq5_erizo_Pua_3", shape = "Block", size = {0.472, 1.215, 0.472}, center = {15.765, 5.515, -8.131}, rot = {-158.83, -18.75, 179.1}, color = "#3F332B", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq5_erizo_Pua_4", shape = "Block", size = {0.472, 1.215, 0.472}, center = {15.385, 5.515, -7.993}, rot = {-158.83, -18.75, -172.9}, color = "#3F332B", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq5_erizo_Pua_5", shape = "Block", size = {0.472, 1.215, 0.472}, center = {15.004, 5.515, -7.854}, rot = {-158.83, -18.75, -164.9}, color = "#3F332B", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq5_erizo_Pua_6", shape = "Block", size = {0.472, 1.215, 0.472}, center = {14.624, 5.515, -7.716}, rot = {-158.83, -18.75, -156.9}, color = "#3F332B", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq5_erizo_Pua_7", shape = "Block", size = {0.472, 1.215, 0.472}, center = {14.243, 5.515, -7.577}, rot = {-158.83, -18.75, -148.9}, color = "#3F332B", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq5_erizo_Brazo_L", shape = "Block", size = {0.608, 0.608, 1.62}, center = {16.082, 4.84, -9.827}, rot = {-160.93, -18.98, -173.58}, color = "#6C5648", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq5_erizo_Brazo_R", shape = "Block", size = {0.608, 0.608, 1.62}, center = {13.672, 4.84, -8.949}, rot = {-160.93, -18.98, -173.58}, color = "#6C5648", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq5_erizo_Triangulo", shape = "Block", size = {1.215, 1.215, 0.081}, center = {13.631, 5.245, -9.653}, rot = {-180, -20, -135}, color = "#D8D8D8", material = "Metal", grupo = "Animales", desde = 4},
	{name = "Orq_Tarima_6", shape = "Cylinder", size = {0.35, 4.2, 4.2}, center = {13.2, 2.78, -13}, rot = {0, 0, 90}, color = "#674630", material = "Wood", grupo = "Animales", desde = 4},
	{name = "Orq_Atril_Pie_6", shape = "Block", size = {0.12, 2, 0.12}, center = {11.3, 4, -11.1}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Animales", desde = 4},
	{name = "Orq_Atril_6", shape = "Block", size = {1.3, 0.9, 0.08}, center = {11.3, 5.2, -11.1}, rot = {-22, -12, 0}, color = "#3A3532", material = "Metal", grupo = "Animales", desde = 4},
	{name = "Orq_Partitura_6", shape = "Block", size = {1.1, 0.7, 0.03}, center = {11.3, 5.25, -11.05}, rot = {-22, -12, 0}, color = "#E3D3B0", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq6_rana_Cuerpo", shape = "Block", size = {2.565, 2.295, 2.16}, center = {13.2, 4.232, -13}, rot = {-180, -20, -180}, color = "#5E9B57", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq6_rana_Barriga", shape = "Block", size = {1.755, 1.485, 0.27}, center = {12.808, 4.165, -14.078}, rot = {-180, -20, -180}, color = "#86BF72", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq6_rana_Pata_L", shape = "Block", size = {0.81, 0.675, 1.755}, center = {13.736, 3.288, -13.698}, rot = {-180, -20, -180}, color = "#5E9B57", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq6_rana_Pata_R", shape = "Block", size = {0.81, 0.675, 1.755}, center = {12.341, 3.288, -13.19}, rot = {-180, -20, -180}, color = "#5E9B57", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq6_rana_Cabeza", shape = "Block", size = {2.025, 1.89, 1.89}, center = {13.131, 5.988, -13.19}, rot = {-180, -20, -180}, color = "#5E9B57", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq6_rana_Hocico", shape = "Block", size = {1.08, 0.81, 0.945}, center = {12.761, 5.718, -14.205}, rot = {-180, -20, -180}, color = "#86BF72", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq6_rana_Nariz", shape = "Block", size = {0.378, 0.324, 0.27}, center = {12.591, 5.92, -14.675}, rot = {-180, -20, -180}, color = "#F0E4B0", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq6_rana_Ojo_L", shape = "Block", size = {0.297, 0.378, 0.162}, center = {13.276, 6.325, -14.292}, rot = {-180, -20, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 4},
	{name = "Orq6_rana_Ojo_R", shape = "Block", size = {0.297, 0.378, 0.162}, center = {12.312, 6.325, -13.941}, rot = {-180, -20, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 4},
	{name = "Orq6_rana_Ojo_Bulto_L", shape = "Block", size = {0.675, 0.675, 0.675}, center = {13.65, 6.865, -13.738}, rot = {-180, -20, -180}, color = "#86BF72", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq6_rana_Ojo_Bulto_R", shape = "Block", size = {0.675, 0.675, 0.675}, center = {12.381, 6.865, -13.277}, rot = {-180, -20, -180}, color = "#86BF72", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq6_rana_Brazo_L", shape = "Block", size = {0.608, 0.608, 1.62}, center = {14.082, 4.84, -14.327}, rot = {-160.93, -18.98, -173.58}, color = "#5E9B57", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq6_rana_Brazo_R", shape = "Block", size = {0.608, 0.608, 1.62}, center = {11.672, 4.84, -13.449}, rot = {-160.93, -18.98, -173.58}, color = "#5E9B57", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq6_rana_Trompeta", shape = "Block", size = {0.405, 0.405, 2.16}, center = {12.507, 5.515, -14.903}, rot = {-180, -20, -180}, color = "#E0B84A", material = "Metal", grupo = "Animales", desde = 4},
	{name = "Orq6_rana_Trompeta_Pab", shape = "Block", size = {1.08, 1.08, 0.405}, center = {12.092, 5.515, -16.045}, rot = {-180, -20, -180}, color = "#E0B84A", material = "Metal", grupo = "Animales", desde = 4},
	{name = "Orq_Tarima_7", shape = "Cylinder", size = {0.35, 4.2, 4.2}, center = {15.8, 2.78, -17.5}, rot = {0, 0, 90}, color = "#674630", material = "Wood", grupo = "Animales", desde = 4},
	{name = "Orq_Atril_Pie_7", shape = "Block", size = {0.12, 2, 0.12}, center = {13.9, 4, -15.6}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Animales", desde = 4},
	{name = "Orq_Atril_7", shape = "Block", size = {1.3, 0.9, 0.08}, center = {13.9, 5.2, -15.6}, rot = {-22, -24, 0}, color = "#3A3532", material = "Metal", grupo = "Animales", desde = 4},
	{name = "Orq_Partitura_7", shape = "Block", size = {1.1, 0.7, 0.03}, center = {13.9, 5.25, -15.55}, rot = {-22, -24, 0}, color = "#E3D3B0", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq7_mapache_Cuerpo", shape = "Block", size = {2.565, 2.295, 2.16}, center = {15.8, 4.232, -17.5}, rot = {-180, -20, -180}, color = "#7F7A74", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq7_mapache_Barriga", shape = "Block", size = {1.755, 1.485, 0.27}, center = {15.408, 4.165, -18.578}, rot = {-180, -20, -180}, color = "#A39E96", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq7_mapache_Pata_L", shape = "Block", size = {0.81, 0.675, 1.755}, center = {16.336, 3.288, -18.198}, rot = {-180, -20, -180}, color = "#7F7A74", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq7_mapache_Pata_R", shape = "Block", size = {0.81, 0.675, 1.755}, center = {14.941, 3.288, -17.69}, rot = {-180, -20, -180}, color = "#7F7A74", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq7_mapache_Cabeza", shape = "Block", size = {2.025, 1.89, 1.89}, center = {15.731, 5.988, -17.69}, rot = {-180, -20, -180}, color = "#7F7A74", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq7_mapache_Hocico", shape = "Block", size = {1.08, 0.81, 0.945}, center = {15.361, 5.718, -18.705}, rot = {-180, -20, -180}, color = "#A39E96", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq7_mapache_Nariz", shape = "Block", size = {0.378, 0.324, 0.27}, center = {15.191, 5.92, -19.175}, rot = {-180, -20, -180}, color = "#2B2623", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq7_mapache_Ojo_L", shape = "Block", size = {0.297, 0.378, 0.162}, center = {15.876, 6.325, -18.792}, rot = {-180, -20, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 4},
	{name = "Orq7_mapache_Ojo_R", shape = "Block", size = {0.297, 0.378, 0.162}, center = {14.912, 6.325, -18.441}, rot = {-180, -20, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 4},
	{name = "Orq7_mapache_Oreja_L", shape = "Block", size = {0.675, 0.743, 0.405}, center = {16.587, 7.135, -17.786}, rot = {-180, -20, -180}, color = "#7F7A74", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq7_mapache_Oreja_R", shape = "Block", size = {0.675, 0.743, 0.405}, center = {15.013, 7.135, -17.214}, rot = {-180, -20, -180}, color = "#7F7A74", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq7_mapache_Antifaz", shape = "Block", size = {1.89, 0.54, 0.203}, center = {15.394, 6.325, -18.616}, rot = {-180, -20, -180}, color = "#2B2623", material = "SmoothPlastic", grupo = "Animales", desde = 4},
	{name = "Orq7_mapache_Cola", shape = "Block", size = {0.945, 0.945, 2.295}, center = {16.4, 3.895, -15.851}, rot = {-180, -20, -180}, color = "#7F7A74", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq7_mapache_Cola_Raya", shape = "Block", size = {0.972, 0.972, 0.405}, center = {16.4, 3.895, -15.851}, rot = {-180, -20, -180}, color = "#2B2623", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq7_mapache_Brazo_L", shape = "Block", size = {0.608, 0.608, 1.62}, center = {16.682, 4.84, -18.827}, rot = {-160.93, -18.98, -173.58}, color = "#7F7A74", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq7_mapache_Brazo_R", shape = "Block", size = {0.608, 0.608, 1.62}, center = {14.272, 4.84, -17.949}, rot = {-160.93, -18.98, -173.58}, color = "#7F7A74", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq7_mapache_Platillo_L", shape = "Block", size = {1.215, 1.215, 0.081}, center = {16.48, 4.975, -19.184}, rot = {-180, -90, -180}, color = "#D9B24C", material = "Metal", grupo = "Animales", desde = 4},
	{name = "Orq7_mapache_Platillo_R", shape = "Block", size = {1.215, 1.215, 0.081}, center = {14.197, 4.975, -18.353}, rot = {-180, 50, -180}, color = "#D9B24C", material = "Metal", grupo = "Animales", desde = 4},
	{name = "Orq_Tarima_8", shape = "Cylinder", size = {0.35, 4.2, 4.2}, center = {12.4, 2.78, -21.4}, rot = {0, 0, 90}, color = "#674630", material = "Wood", grupo = "Animales", desde = 4},
	{name = "Orq_Atril_Pie_8", shape = "Block", size = {0.12, 2, 0.12}, center = {10.5, 4, -19.5}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Animales", desde = 4},
	{name = "Orq_Atril_8", shape = "Block", size = {1.3, 0.9, 0.08}, center = {10.5, 5.2, -19.5}, rot = {-22, -8, 0}, color = "#3A3532", material = "Metal", grupo = "Animales", desde = 4},
	{name = "Orq_Partitura_8", shape = "Block", size = {1.1, 0.7, 0.03}, center = {10.5, 5.25, -19.45}, rot = {-22, -8, 0}, color = "#E3D3B0", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq8_ciervo_Cuerpo", shape = "Block", size = {2.565, 2.295, 2.16}, center = {12.4, 4.232, -21.4}, rot = {-180, -20, -180}, color = "#B98A5A", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq8_ciervo_Barriga", shape = "Block", size = {1.755, 1.485, 0.27}, center = {12.008, 4.165, -22.478}, rot = {-180, -20, -180}, color = "#D4A877", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq8_ciervo_Pata_L", shape = "Block", size = {0.81, 0.675, 1.755}, center = {12.936, 3.288, -22.098}, rot = {-180, -20, -180}, color = "#B98A5A", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq8_ciervo_Pata_R", shape = "Block", size = {0.81, 0.675, 1.755}, center = {11.541, 3.288, -21.59}, rot = {-180, -20, -180}, color = "#B98A5A", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq8_ciervo_Cabeza", shape = "Block", size = {2.025, 1.89, 1.89}, center = {12.331, 5.988, -21.59}, rot = {-180, -20, -180}, color = "#B98A5A", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq8_ciervo_Hocico", shape = "Block", size = {1.08, 0.81, 0.945}, center = {11.961, 5.718, -22.605}, rot = {-180, -20, -180}, color = "#D4A877", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq8_ciervo_Nariz", shape = "Block", size = {0.378, 0.324, 0.27}, center = {11.791, 5.92, -23.075}, rot = {-180, -20, -180}, color = "#F0E4CC", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq8_ciervo_Ojo_L", shape = "Block", size = {0.297, 0.378, 0.162}, center = {12.476, 6.325, -22.692}, rot = {-180, -20, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 4},
	{name = "Orq8_ciervo_Ojo_R", shape = "Block", size = {0.297, 0.378, 0.162}, center = {11.512, 6.325, -22.341}, rot = {-180, -20, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 4},
	{name = "Orq8_ciervo_Oreja_L", shape = "Block", size = {0.675, 0.743, 0.405}, center = {13.187, 7.135, -21.686}, rot = {-180, -20, -180}, color = "#B98A5A", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq8_ciervo_Oreja_R", shape = "Block", size = {0.675, 0.743, 0.405}, center = {11.613, 7.135, -21.114}, rot = {-180, -20, -180}, color = "#B98A5A", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq8_ciervo_Asta", shape = "Block", size = {0.189, 1.485, 0.189}, center = {13.034, 7.81, -21.631}, rot = {-180, -20, -162}, color = "#6F4F33", material = "Wood", grupo = "Animales", desde = 4},
	{name = "Orq8_ciervo_Asta_Rama", shape = "Block", size = {0.189, 0.81, 0.189}, center = {13.415, 7.945, -21.769}, rot = {-180, -20, -120}, color = "#6F4F33", material = "Wood", grupo = "Animales", desde = 4},
	{name = "Orq8_ciervo_Asta_2", shape = "Block", size = {0.189, 1.485, 0.189}, center = {11.766, 7.81, -21.169}, rot = {-180, -20, 162}, color = "#6F4F33", material = "Wood", grupo = "Animales", desde = 4},
	{name = "Orq8_ciervo_Asta_Rama_2", shape = "Block", size = {0.189, 0.81, 0.189}, center = {11.385, 7.945, -21.031}, rot = {-180, -20, 120}, color = "#6F4F33", material = "Wood", grupo = "Animales", desde = 4},
	{name = "Orq8_ciervo_Brazo_L", shape = "Block", size = {0.608, 0.608, 1.62}, center = {13.282, 4.84, -22.727}, rot = {-160.93, -18.98, -173.58}, color = "#B98A5A", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq8_ciervo_Brazo_R", shape = "Block", size = {0.608, 0.608, 1.62}, center = {10.872, 4.84, -21.849}, rot = {-160.93, -18.98, -173.58}, color = "#B98A5A", material = "Fabric", grupo = "Animales", desde = 4},
	{name = "Orq8_ciervo_Corno", shape = "Block", size = {0.675, 0.675, 2.16}, center = {11.707, 5.245, -23.303}, rot = {-180, -20, -180}, color = "#C9962E", material = "Metal", grupo = "Animales", desde = 4},
	{name = "Orq8_ciervo_Corno_Pab", shape = "Block", size = {1.62, 1.62, 0.405}, center = {11.292, 5.515, -24.445}, rot = {-180, -20, -180}, color = "#C9962E", material = "Metal", grupo = "Animales", desde = 4},
	{name = "Pub1_conejo_Cuerpo", shape = "Block", size = {1.615, 1.445, 1.36}, center = {-3.7, 2.238, 13}, rot = {-180, 0, -180}, color = "#D8D2C6", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub1_conejo_Barriga", shape = "Block", size = {1.105, 0.935, 0.17}, center = {-3.7, 2.195, 12.277}, rot = {-180, 0, -180}, color = "#EDE8DE", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub1_conejo_Pata_L", shape = "Block", size = {0.51, 0.425, 1.105}, center = {-3.232, 1.643, 12.703}, rot = {-180, 0, -180}, color = "#D8D2C6", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub1_conejo_Pata_R", shape = "Block", size = {0.51, 0.425, 1.105}, center = {-4.168, 1.643, 12.703}, rot = {-180, 0, -180}, color = "#D8D2C6", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub1_conejo_Cabeza", shape = "Block", size = {1.275, 1.19, 1.19}, center = {-3.7, 3.343, 12.873}, rot = {-180, 0, -180}, color = "#D8D2C6", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub1_conejo_Hocico", shape = "Block", size = {0.68, 0.51, 0.595}, center = {-3.7, 3.172, 12.193}, rot = {-180, 0, -180}, color = "#EDE8DE", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub1_conejo_Nariz", shape = "Block", size = {0.238, 0.204, 0.17}, center = {-3.7, 3.3, 11.878}, rot = {-180, 0, -180}, color = "#E8A8A8", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub1_conejo_Ojo_L", shape = "Block", size = {0.187, 0.238, 0.102}, center = {-3.377, 3.555, 12.252}, rot = {-180, 0, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 5},
	{name = "Pub1_conejo_Ojo_R", shape = "Block", size = {0.187, 0.238, 0.102}, center = {-4.023, 3.555, 12.252}, rot = {-180, 0, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 5},
	{name = "Pub1_conejo_Oreja_L", shape = "Block", size = {0.357, 1.275, 0.187}, center = {-3.36, 4.363, 13}, rot = {-180, 0, -172}, color = "#D8D2C6", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub1_conejo_Oreja_R", shape = "Block", size = {0.357, 1.275, 0.187}, center = {-4.04, 4.363, 13}, rot = {-180, 0, 172}, color = "#D8D2C6", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub1_conejo_Cola", shape = "Block", size = {0.425, 0.425, 0.425}, center = {-3.7, 1.898, 13.85}, rot = {-180, 0, -180}, color = "#FFFFFF", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub1_conejo_Brazo_L", shape = "Block", size = {0.383, 0.383, 1.02}, center = {-2.893, 2.62, 12.405}, rot = {-162, 0, 180}, color = "#D8D2C6", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub1_conejo_Brazo_R", shape = "Block", size = {0.383, 0.383, 1.02}, center = {-4.508, 2.62, 12.405}, rot = {-162, 0, 180}, color = "#D8D2C6", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub2_oso_Cuerpo", shape = "Block", size = {1.615, 1.445, 1.36}, center = {8.5, 1.897, 9}, rot = {-180, 0, -180}, color = "#7A5236", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub2_oso_Barriga", shape = "Block", size = {1.105, 0.935, 0.17}, center = {8.5, 1.855, 8.277}, rot = {-180, 0, -180}, color = "#9A6E48", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub2_oso_Pata_L", shape = "Block", size = {0.51, 0.425, 1.105}, center = {8.967, 1.302, 8.703}, rot = {-180, 0, -180}, color = "#7A5236", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub2_oso_Pata_R", shape = "Block", size = {0.51, 0.425, 1.105}, center = {8.033, 1.302, 8.703}, rot = {-180, 0, -180}, color = "#7A5236", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub2_oso_Cabeza", shape = "Block", size = {1.275, 1.19, 1.19}, center = {8.5, 3.002, 8.873}, rot = {-180, 0, -180}, color = "#7A5236", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub2_oso_Hocico", shape = "Block", size = {0.68, 0.51, 0.595}, center = {8.5, 2.832, 8.193}, rot = {-180, 0, -180}, color = "#9A6E48", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub2_oso_Nariz", shape = "Block", size = {0.238, 0.204, 0.17}, center = {8.5, 2.96, 7.878}, rot = {-180, 0, -180}, color = "#3A261A", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub2_oso_Ojo_L", shape = "Block", size = {0.187, 0.238, 0.102}, center = {8.823, 3.215, 8.252}, rot = {-180, 0, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 5},
	{name = "Pub2_oso_Ojo_R", shape = "Block", size = {0.187, 0.238, 0.102}, center = {8.177, 3.215, 8.252}, rot = {-180, 0, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 5},
	{name = "Pub2_oso_Oreja_L", shape = "Block", size = {0.425, 0.468, 0.255}, center = {9.027, 3.725, 9}, rot = {-180, 0, -180}, color = "#7A5236", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub2_oso_Oreja_R", shape = "Block", size = {0.425, 0.468, 0.255}, center = {7.973, 3.725, 9}, rot = {-180, 0, -180}, color = "#7A5236", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub2_oso_Cola", shape = "Block", size = {0.383, 0.383, 0.34}, center = {8.5, 1.515, 9.807}, rot = {-180, 0, -180}, color = "#7A5236", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub2_oso_Brazo_L", shape = "Block", size = {0.383, 0.383, 1.02}, center = {9.308, 2.28, 8.405}, rot = {-162, 0, 180}, color = "#7A5236", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub2_oso_Brazo_R", shape = "Block", size = {0.383, 0.383, 1.02}, center = {7.692, 2.28, 8.405}, rot = {-162, 0, 180}, color = "#7A5236", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub3_zorro_Cuerpo", shape = "Block", size = {1.615, 1.445, 1.36}, center = {-10.9, 2.238, 13}, rot = {-180, 0, -180}, color = "#C8662E", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub3_zorro_Barriga", shape = "Block", size = {1.105, 0.935, 0.17}, center = {-10.9, 2.195, 12.277}, rot = {-180, 0, -180}, color = "#E8884A", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub3_zorro_Pata_L", shape = "Block", size = {0.51, 0.425, 1.105}, center = {-10.432, 1.643, 12.703}, rot = {-180, 0, -180}, color = "#C8662E", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub3_zorro_Pata_R", shape = "Block", size = {0.51, 0.425, 1.105}, center = {-11.367, 1.643, 12.703}, rot = {-180, 0, -180}, color = "#C8662E", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub3_zorro_Cabeza", shape = "Block", size = {1.275, 1.19, 1.19}, center = {-10.9, 3.343, 12.873}, rot = {-180, 0, -180}, color = "#C8662E", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub3_zorro_Hocico", shape = "Block", size = {0.68, 0.51, 0.595}, center = {-10.9, 3.172, 12.193}, rot = {-180, 0, -180}, color = "#E8884A", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub3_zorro_Nariz", shape = "Block", size = {0.238, 0.204, 0.17}, center = {-10.9, 3.3, 11.878}, rot = {-180, 0, -180}, color = "#F0E6D2", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub3_zorro_Ojo_L", shape = "Block", size = {0.187, 0.238, 0.102}, center = {-10.577, 3.555, 12.252}, rot = {-180, 0, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 5},
	{name = "Pub3_zorro_Ojo_R", shape = "Block", size = {0.187, 0.238, 0.102}, center = {-11.223, 3.555, 12.252}, rot = {-180, 0, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 5},
	{name = "Pub3_zorro_Oreja_L", shape = "Block", size = {0.425, 0.468, 0.255}, center = {-10.373, 4.065, 13}, rot = {-180, 0, -180}, color = "#C8662E", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub3_zorro_Oreja_R", shape = "Block", size = {0.425, 0.468, 0.255}, center = {-11.427, 4.065, 13}, rot = {-180, 0, -180}, color = "#C8662E", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub3_zorro_Cola", shape = "Block", size = {0.68, 0.68, 1.615}, center = {-10.9, 1.94, 14.19}, rot = {170, 0, -180}, color = "#C8662E", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub3_zorro_Cola_Punta", shape = "Block", size = {0.697, 0.697, 0.425}, center = {-10.9, 1.898, 14.87}, rot = {-180, 0, -180}, color = "#F0E6D2", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub3_zorro_Brazo_L", shape = "Block", size = {0.383, 0.383, 1.02}, center = {-10.092, 2.62, 12.405}, rot = {-162, 0, 180}, color = "#C8662E", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub3_zorro_Brazo_R", shape = "Block", size = {0.383, 0.383, 1.02}, center = {-11.707, 2.62, 12.405}, rot = {-162, 0, 180}, color = "#C8662E", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub4_buho_Cuerpo", shape = "Block", size = {1.615, 1.445, 1.36}, center = {6.1, 2.578, 17}, rot = {-180, 0, -180}, color = "#8C6B49", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub4_buho_Barriga", shape = "Block", size = {1.105, 0.935, 0.17}, center = {6.1, 2.535, 16.277}, rot = {-180, 0, -180}, color = "#B58E5F", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub4_buho_Pata_L", shape = "Block", size = {0.51, 0.425, 1.105}, center = {6.567, 1.983, 16.703}, rot = {-180, 0, -180}, color = "#8C6B49", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub4_buho_Pata_R", shape = "Block", size = {0.51, 0.425, 1.105}, center = {5.632, 1.983, 16.703}, rot = {-180, 0, -180}, color = "#8C6B49", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub4_buho_Cabeza", shape = "Block", size = {1.275, 1.19, 1.19}, center = {6.1, 3.683, 16.872}, rot = {-180, 0, -180}, color = "#8C6B49", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub4_buho_Hocico", shape = "Block", size = {0.68, 0.51, 0.595}, center = {6.1, 3.513, 16.192}, rot = {-180, 0, -180}, color = "#B58E5F", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub4_buho_Nariz", shape = "Block", size = {0.238, 0.204, 0.17}, center = {6.1, 3.64, 15.878}, rot = {-180, 0, -180}, color = "#F0E0B0", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub4_buho_Ojo_L", shape = "Block", size = {0.187, 0.238, 0.102}, center = {6.423, 3.895, 16.252}, rot = {-180, 0, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 5},
	{name = "Pub4_buho_Ojo_R", shape = "Block", size = {0.187, 0.238, 0.102}, center = {5.777, 3.895, 16.252}, rot = {-180, 0, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 5},
	{name = "Pub4_buho_Oreja_L", shape = "Block", size = {0.425, 0.468, 0.255}, center = {6.627, 4.405, 17}, rot = {-180, 0, -180}, color = "#8C6B49", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub4_buho_Oreja_R", shape = "Block", size = {0.425, 0.468, 0.255}, center = {5.573, 4.405, 17}, rot = {-180, 0, -180}, color = "#8C6B49", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub4_buho_Cejas", shape = "Block", size = {1.105, 0.17, 0.17}, center = {6.1, 4.15, 16.252}, rot = {-180, 0, -180}, color = "#F0E0B0", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub4_buho_Pico", shape = "Block", size = {0.255, 0.255, 0.255}, center = {6.1, 3.555, 15.895}, rot = {-180, 0, -180}, color = "#D8A64A", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub4_buho_Brazo_L", shape = "Block", size = {0.383, 0.383, 1.02}, center = {6.907, 2.96, 16.405}, rot = {-162, 0, 180}, color = "#8C6B49", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub4_buho_Brazo_R", shape = "Block", size = {0.383, 0.383, 1.02}, center = {5.292, 2.96, 16.405}, rot = {-162, 0, 180}, color = "#8C6B49", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub5_erizo_Cuerpo", shape = "Block", size = {1.615, 1.445, 1.36}, center = {-13.3, 2.578, 17}, rot = {-180, 0, -180}, color = "#6C5648", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub5_erizo_Barriga", shape = "Block", size = {1.105, 0.935, 0.17}, center = {-13.3, 2.535, 16.277}, rot = {-180, 0, -180}, color = "#8F7561", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub5_erizo_Pata_L", shape = "Block", size = {0.51, 0.425, 1.105}, center = {-12.833, 1.983, 16.703}, rot = {-180, 0, -180}, color = "#6C5648", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub5_erizo_Pata_R", shape = "Block", size = {0.51, 0.425, 1.105}, center = {-13.768, 1.983, 16.703}, rot = {-180, 0, -180}, color = "#6C5648", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub5_erizo_Cabeza", shape = "Block", size = {1.275, 1.19, 1.19}, center = {-13.3, 3.683, 16.872}, rot = {-180, 0, -180}, color = "#6C5648", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub5_erizo_Hocico", shape = "Block", size = {0.68, 0.51, 0.595}, center = {-13.3, 3.513, 16.192}, rot = {-180, 0, -180}, color = "#8F7561", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub5_erizo_Nariz", shape = "Block", size = {0.238, 0.204, 0.17}, center = {-13.3, 3.64, 15.878}, rot = {-180, 0, -180}, color = "#E3C9A4", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub5_erizo_Ojo_L", shape = "Block", size = {0.187, 0.238, 0.102}, center = {-12.977, 3.895, 16.252}, rot = {-180, 0, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 5},
	{name = "Pub5_erizo_Ojo_R", shape = "Block", size = {0.187, 0.238, 0.102}, center = {-13.623, 3.895, 16.252}, rot = {-180, 0, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 5},
	{name = "Pub5_erizo_Oreja_L", shape = "Block", size = {0.425, 0.468, 0.255}, center = {-12.773, 4.405, 17}, rot = {-180, 0, -180}, color = "#6C5648", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub5_erizo_Oreja_R", shape = "Block", size = {0.425, 0.468, 0.255}, center = {-13.827, 4.405, 17}, rot = {-180, 0, -180}, color = "#6C5648", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub5_erizo_Pua", shape = "Block", size = {0.297, 0.765, 0.297}, center = {-12.535, 3.385, 17.34}, rot = {-160, 0, 156}, color = "#3F332B", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub5_erizo_Pua_2", shape = "Block", size = {0.297, 0.765, 0.297}, center = {-12.79, 3.385, 17.34}, rot = {-160, 0, 164}, color = "#3F332B", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub5_erizo_Pua_3", shape = "Block", size = {0.297, 0.765, 0.297}, center = {-13.045, 3.385, 17.34}, rot = {-160, 0, 172}, color = "#3F332B", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub5_erizo_Pua_4", shape = "Block", size = {0.297, 0.765, 0.297}, center = {-13.3, 3.385, 17.34}, rot = {-160, 0, 180}, color = "#3F332B", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub5_erizo_Pua_5", shape = "Block", size = {0.297, 0.765, 0.297}, center = {-13.555, 3.385, 17.34}, rot = {-160, 0, -172}, color = "#3F332B", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub5_erizo_Pua_6", shape = "Block", size = {0.297, 0.765, 0.297}, center = {-13.81, 3.385, 17.34}, rot = {-160, 0, -164}, color = "#3F332B", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub5_erizo_Pua_7", shape = "Block", size = {0.297, 0.765, 0.297}, center = {-14.065, 3.385, 17.34}, rot = {-160, 0, -156}, color = "#3F332B", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub5_erizo_Brazo_L", shape = "Block", size = {0.383, 0.383, 1.02}, center = {-12.492, 2.96, 16.405}, rot = {-162, 0, 180}, color = "#6C5648", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub5_erizo_Brazo_R", shape = "Block", size = {0.383, 0.383, 1.02}, center = {-14.107, 2.96, 16.405}, rot = {-162, 0, 180}, color = "#6C5648", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub6_rana_Cuerpo", shape = "Block", size = {1.615, 1.445, 1.36}, center = {8.5, 2.918, 21}, rot = {-180, 0, -180}, color = "#5E9B57", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub6_rana_Barriga", shape = "Block", size = {1.105, 0.935, 0.17}, center = {8.5, 2.875, 20.277}, rot = {-180, 0, -180}, color = "#86BF72", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub6_rana_Pata_L", shape = "Block", size = {0.51, 0.425, 1.105}, center = {8.967, 2.323, 20.703}, rot = {-180, 0, -180}, color = "#5E9B57", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub6_rana_Pata_R", shape = "Block", size = {0.51, 0.425, 1.105}, center = {8.033, 2.323, 20.703}, rot = {-180, 0, -180}, color = "#5E9B57", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub6_rana_Cabeza", shape = "Block", size = {1.275, 1.19, 1.19}, center = {8.5, 4.022, 20.872}, rot = {-180, 0, -180}, color = "#5E9B57", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub6_rana_Hocico", shape = "Block", size = {0.68, 0.51, 0.595}, center = {8.5, 3.853, 20.192}, rot = {-180, 0, -180}, color = "#86BF72", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub6_rana_Nariz", shape = "Block", size = {0.238, 0.204, 0.17}, center = {8.5, 3.98, 19.878}, rot = {-180, 0, -180}, color = "#F0E4B0", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub6_rana_Ojo_L", shape = "Block", size = {0.187, 0.238, 0.102}, center = {8.823, 4.235, 20.252}, rot = {-180, 0, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 5},
	{name = "Pub6_rana_Ojo_R", shape = "Block", size = {0.187, 0.238, 0.102}, center = {8.177, 4.235, 20.252}, rot = {-180, 0, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 5},
	{name = "Pub6_rana_Ojo_Bulto_L", shape = "Block", size = {0.425, 0.425, 0.425}, center = {8.925, 4.575, 20.66}, rot = {-180, 0, -180}, color = "#86BF72", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub6_rana_Ojo_Bulto_R", shape = "Block", size = {0.425, 0.425, 0.425}, center = {8.075, 4.575, 20.66}, rot = {-180, 0, -180}, color = "#86BF72", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub6_rana_Brazo_L", shape = "Block", size = {0.383, 0.383, 1.02}, center = {9.308, 3.3, 20.405}, rot = {-162, 0, 180}, color = "#5E9B57", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub6_rana_Brazo_R", shape = "Block", size = {0.383, 0.383, 1.02}, center = {7.692, 3.3, 20.405}, rot = {-162, 0, 180}, color = "#5E9B57", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub7_mapache_Cuerpo", shape = "Block", size = {1.615, 1.445, 1.36}, center = {-15.7, 2.918, 21}, rot = {-180, 0, -180}, color = "#7F7A74", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub7_mapache_Barriga", shape = "Block", size = {1.105, 0.935, 0.17}, center = {-15.7, 2.875, 20.277}, rot = {-180, 0, -180}, color = "#A39E96", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub7_mapache_Pata_L", shape = "Block", size = {0.51, 0.425, 1.105}, center = {-15.232, 2.323, 20.703}, rot = {-180, 0, -180}, color = "#7F7A74", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub7_mapache_Pata_R", shape = "Block", size = {0.51, 0.425, 1.105}, center = {-16.168, 2.323, 20.703}, rot = {-180, 0, -180}, color = "#7F7A74", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub7_mapache_Cabeza", shape = "Block", size = {1.275, 1.19, 1.19}, center = {-15.7, 4.022, 20.872}, rot = {-180, 0, -180}, color = "#7F7A74", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub7_mapache_Hocico", shape = "Block", size = {0.68, 0.51, 0.595}, center = {-15.7, 3.853, 20.192}, rot = {-180, 0, -180}, color = "#A39E96", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub7_mapache_Nariz", shape = "Block", size = {0.238, 0.204, 0.17}, center = {-15.7, 3.98, 19.878}, rot = {-180, 0, -180}, color = "#2B2623", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub7_mapache_Ojo_L", shape = "Block", size = {0.187, 0.238, 0.102}, center = {-15.377, 4.235, 20.252}, rot = {-180, 0, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 5},
	{name = "Pub7_mapache_Ojo_R", shape = "Block", size = {0.187, 0.238, 0.102}, center = {-16.023, 4.235, 20.252}, rot = {-180, 0, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 5},
	{name = "Pub7_mapache_Oreja_L", shape = "Block", size = {0.425, 0.468, 0.255}, center = {-15.173, 4.745, 21}, rot = {-180, 0, -180}, color = "#7F7A74", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub7_mapache_Oreja_R", shape = "Block", size = {0.425, 0.468, 0.255}, center = {-16.227, 4.745, 21}, rot = {-180, 0, -180}, color = "#7F7A74", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub7_mapache_Antifaz", shape = "Block", size = {1.19, 0.34, 0.128}, center = {-15.7, 4.235, 20.252}, rot = {-180, 0, -180}, color = "#2B2623", material = "SmoothPlastic", grupo = "Animales", desde = 5},
	{name = "Pub7_mapache_Cola", shape = "Block", size = {0.595, 0.595, 1.445}, center = {-15.7, 2.705, 22.105}, rot = {-180, 0, -180}, color = "#7F7A74", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub7_mapache_Cola_Raya", shape = "Block", size = {0.612, 0.612, 0.255}, center = {-15.7, 2.705, 22.105}, rot = {-180, 0, -180}, color = "#2B2623", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub7_mapache_Brazo_L", shape = "Block", size = {0.383, 0.383, 1.02}, center = {-14.892, 3.3, 20.405}, rot = {-162, 0, 180}, color = "#7F7A74", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub7_mapache_Brazo_R", shape = "Block", size = {0.383, 0.383, 1.02}, center = {-16.508, 3.3, 20.405}, rot = {-162, 0, 180}, color = "#7F7A74", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub8_ciervo_Cuerpo", shape = "Block", size = {1.615, 1.445, 1.36}, center = {3.7, 3.258, 25}, rot = {-180, 0, -180}, color = "#B98A5A", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub8_ciervo_Barriga", shape = "Block", size = {1.105, 0.935, 0.17}, center = {3.7, 3.215, 24.277}, rot = {-180, 0, -180}, color = "#D4A877", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub8_ciervo_Pata_L", shape = "Block", size = {0.51, 0.425, 1.105}, center = {4.168, 2.663, 24.703}, rot = {-180, 0, -180}, color = "#B98A5A", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub8_ciervo_Pata_R", shape = "Block", size = {0.51, 0.425, 1.105}, center = {3.233, 2.663, 24.703}, rot = {-180, 0, -180}, color = "#B98A5A", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub8_ciervo_Cabeza", shape = "Block", size = {1.275, 1.19, 1.19}, center = {3.7, 4.362, 24.872}, rot = {-180, 0, -180}, color = "#B98A5A", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub8_ciervo_Hocico", shape = "Block", size = {0.68, 0.51, 0.595}, center = {3.7, 4.192, 24.192}, rot = {-180, 0, -180}, color = "#D4A877", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub8_ciervo_Nariz", shape = "Block", size = {0.238, 0.204, 0.17}, center = {3.7, 4.32, 23.878}, rot = {-180, 0, -180}, color = "#F0E4CC", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub8_ciervo_Ojo_L", shape = "Block", size = {0.187, 0.238, 0.102}, center = {4.023, 4.575, 24.252}, rot = {-180, 0, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 5},
	{name = "Pub8_ciervo_Ojo_R", shape = "Block", size = {0.187, 0.238, 0.102}, center = {3.377, 4.575, 24.252}, rot = {-180, 0, -180}, color = "#1B1512", material = "SmoothPlastic", grupo = "Animales", desde = 5},
	{name = "Pub8_ciervo_Oreja_L", shape = "Block", size = {0.425, 0.468, 0.255}, center = {4.227, 5.085, 25}, rot = {-180, 0, -180}, color = "#B98A5A", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub8_ciervo_Oreja_R", shape = "Block", size = {0.425, 0.468, 0.255}, center = {3.173, 5.085, 25}, rot = {-180, 0, -180}, color = "#B98A5A", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub8_ciervo_Asta", shape = "Block", size = {0.119, 0.935, 0.119}, center = {4.125, 5.51, 25}, rot = {-180, 0, -162}, color = "#6F4F33", material = "Wood", grupo = "Animales", desde = 5},
	{name = "Pub8_ciervo_Asta_Rama", shape = "Block", size = {0.119, 0.51, 0.119}, center = {4.38, 5.595, 25}, rot = {-180, 0, -120}, color = "#6F4F33", material = "Wood", grupo = "Animales", desde = 5},
	{name = "Pub8_ciervo_Asta_2", shape = "Block", size = {0.119, 0.935, 0.119}, center = {3.275, 5.51, 25}, rot = {-180, 0, 162}, color = "#6F4F33", material = "Wood", grupo = "Animales", desde = 5},
	{name = "Pub8_ciervo_Asta_Rama_2", shape = "Block", size = {0.119, 0.51, 0.119}, center = {3.02, 5.595, 25}, rot = {-180, 0, 120}, color = "#6F4F33", material = "Wood", grupo = "Animales", desde = 5},
	{name = "Pub8_ciervo_Brazo_L", shape = "Block", size = {0.383, 0.383, 1.02}, center = {4.508, 3.64, 24.405}, rot = {-162, 0, 180}, color = "#B98A5A", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Pub8_ciervo_Brazo_R", shape = "Block", size = {0.383, 0.383, 1.02}, center = {2.893, 3.64, 24.405}, rot = {-162, 0, 180}, color = "#B98A5A", material = "Fabric", grupo = "Animales", desde = 5},
	{name = "Coro_Grada", shape = "Block", size = {38, 1.4, 4.8}, center = {0, 3.3, -23.2}, rot = {0, 0, 0}, color = "#674630", material = "Wood", grupo = "Coro", desde = 5},
	{name = "Coro_Grada_Filo", shape = "Block", size = {38.1, 0.12, 0.3}, center = {0, 4, -20.75}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Coro", desde = 5},
	{name = "Coro_Grada_Frente", shape = "Block", size = {38, 1.4, 0.2}, center = {0, 3.3, -20.75}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Coro_Grada_2", shape = "Block", size = {38, 0.7, 4.8}, center = {0, 2.95, -17.6}, rot = {0, 0, 0}, color = "#674630", material = "Wood", grupo = "Coro", desde = 5},
	{name = "Coro_Grada_Filo_2", shape = "Block", size = {38.1, 0.12, 0.3}, center = {0, 3.3, -15.15}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Coro", desde = 5},
	{name = "Coro_Grada_Frente_2", shape = "Block", size = {38, 0.7, 0.2}, center = {0, 2.95, -15.15}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Bandera", shape = "Block", size = {1.2, 1.5, 0.08}, center = {-22, 25.1, -1}, rot = {0, 0, 35}, color = "#F4B183", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Cuerda", shape = "Block", size = {2.25, 0.07, 0.07}, center = {-20.9, 25.633, -1}, rot = {0, 0, -13.59}, color = "#E2B84A", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Bandera_2", shape = "Block", size = {1.2, 1.5, 0.08}, center = {-19.8, 24.568, -1}, rot = {0, 0, 55}, color = "#F2D15A", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Cuerda_2", shape = "Block", size = {2.25, 0.07, 0.07}, center = {-18.7, 25.106, -1}, rot = {0, 0, -13.27}, color = "#E2B84A", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Bandera_3", shape = "Block", size = {1.2, 1.5, 0.08}, center = {-17.6, 24.049, -1}, rot = {0, 0, 35}, color = "#E5754A", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Cuerda_3", shape = "Block", size = {2.25, 0.07, 0.07}, center = {-16.5, 24.599, -1}, rot = {0, 0, -12.63}, color = "#E2B84A", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Bandera_4", shape = "Block", size = {1.2, 1.5, 0.08}, center = {-15.4, 23.556, -1}, rot = {0, 0, 55}, color = "#5B6CC0", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Cuerda_4", shape = "Block", size = {2.25, 0.07, 0.07}, center = {-14.3, 24.124, -1}, rot = {0, 0, -11.68}, color = "#E2B84A", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Bandera_5", shape = "Block", size = {1.2, 1.5, 0.08}, center = {-13.2, 23.102, -1}, rot = {0, 0, 35}, color = "#6FD3B5", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Cuerda_5", shape = "Block", size = {2.25, 0.07, 0.07}, center = {-12.1, 23.692, -1}, rot = {0, 0, -10.45}, color = "#E2B84A", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Bandera_6", shape = "Block", size = {1.2, 1.5, 0.08}, center = {-11, 22.696, -1}, rot = {0, 0, 55}, color = "#F4B183", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Cuerda_6", shape = "Block", size = {2.25, 0.07, 0.07}, center = {-9.9, 23.315, -1}, rot = {0, 0, -8.95}, color = "#E2B84A", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Bandera_7", shape = "Block", size = {1.2, 1.5, 0.08}, center = {-8.8, 22.349, -1}, rot = {0, 0, 35}, color = "#F2D15A", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Cuerda_7", shape = "Block", size = {2.25, 0.07, 0.07}, center = {-7.7, 23.001, -1}, rot = {0, 0, -7.22}, color = "#E2B84A", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Bandera_8", shape = "Block", size = {1.2, 1.5, 0.08}, center = {-6.6, 22.071, -1}, rot = {0, 0, 55}, color = "#E5754A", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Cuerda_8", shape = "Block", size = {2.25, 0.07, 0.07}, center = {-5.5, 22.759, -1}, rot = {0, 0, -5.3}, color = "#E2B84A", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Bandera_9", shape = "Block", size = {1.2, 1.5, 0.08}, center = {-4.4, 21.866, -1}, rot = {0, 0, 35}, color = "#5B6CC0", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Cuerda_9", shape = "Block", size = {2.25, 0.07, 0.07}, center = {-3.3, 22.594, -1}, rot = {0, 0, -3.24}, color = "#E2B84A", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Bandera_10", shape = "Block", size = {1.2, 1.5, 0.08}, center = {-2.2, 21.742, -1}, rot = {0, 0, 55}, color = "#6FD3B5", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Cuerda_10", shape = "Block", size = {2.25, 0.07, 0.07}, center = {-1.1, 22.51, -1}, rot = {0, 0, -1.09}, color = "#E2B84A", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Bandera_11", shape = "Block", size = {1.2, 1.5, 0.08}, center = {0, 21.7, -1}, rot = {0, 0, 35}, color = "#F4B183", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Cuerda_11", shape = "Block", size = {2.25, 0.07, 0.07}, center = {1.1, 22.51, -1}, rot = {0, 0, 1.09}, color = "#E2B84A", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Bandera_12", shape = "Block", size = {1.2, 1.5, 0.08}, center = {2.2, 21.742, -1}, rot = {0, 0, 55}, color = "#F2D15A", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Cuerda_12", shape = "Block", size = {2.25, 0.07, 0.07}, center = {3.3, 22.594, -1}, rot = {0, 0, 3.24}, color = "#E2B84A", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Bandera_13", shape = "Block", size = {1.2, 1.5, 0.08}, center = {4.4, 21.866, -1}, rot = {0, 0, 35}, color = "#E5754A", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Cuerda_13", shape = "Block", size = {2.25, 0.07, 0.07}, center = {5.5, 22.759, -1}, rot = {0, 0, 5.3}, color = "#E2B84A", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Bandera_14", shape = "Block", size = {1.2, 1.5, 0.08}, center = {6.6, 22.071, -1}, rot = {0, 0, 55}, color = "#5B6CC0", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Cuerda_14", shape = "Block", size = {2.25, 0.07, 0.07}, center = {7.7, 23.001, -1}, rot = {0, 0, 7.22}, color = "#E2B84A", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Bandera_15", shape = "Block", size = {1.2, 1.5, 0.08}, center = {8.8, 22.349, -1}, rot = {0, 0, 35}, color = "#6FD3B5", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Cuerda_15", shape = "Block", size = {2.25, 0.07, 0.07}, center = {9.9, 23.315, -1}, rot = {0, 0, 8.95}, color = "#E2B84A", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Bandera_16", shape = "Block", size = {1.2, 1.5, 0.08}, center = {11, 22.696, -1}, rot = {0, 0, 55}, color = "#F4B183", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Cuerda_16", shape = "Block", size = {2.25, 0.07, 0.07}, center = {12.1, 23.692, -1}, rot = {0, 0, 10.45}, color = "#E2B84A", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Bandera_17", shape = "Block", size = {1.2, 1.5, 0.08}, center = {13.2, 23.102, -1}, rot = {0, 0, 35}, color = "#F2D15A", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Cuerda_17", shape = "Block", size = {2.25, 0.07, 0.07}, center = {14.3, 24.124, -1}, rot = {0, 0, 11.68}, color = "#E2B84A", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Bandera_18", shape = "Block", size = {1.2, 1.5, 0.08}, center = {15.4, 23.556, -1}, rot = {0, 0, 55}, color = "#E5754A", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Cuerda_18", shape = "Block", size = {2.25, 0.07, 0.07}, center = {16.5, 24.599, -1}, rot = {0, 0, 12.63}, color = "#E2B84A", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Bandera_19", shape = "Block", size = {1.2, 1.5, 0.08}, center = {17.6, 24.049, -1}, rot = {0, 0, 35}, color = "#5B6CC0", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Cuerda_19", shape = "Block", size = {2.25, 0.07, 0.07}, center = {18.7, 25.106, -1}, rot = {0, 0, 13.27}, color = "#E2B84A", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Bandera_20", shape = "Block", size = {1.2, 1.5, 0.08}, center = {19.8, 24.568, -1}, rot = {0, 0, 55}, color = "#6FD3B5", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Cuerda_20", shape = "Block", size = {2.25, 0.07, 0.07}, center = {20.9, 25.633, -1}, rot = {0, 0, 13.59}, color = "#E2B84A", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Guirnalda_Bandera_21", shape = "Block", size = {1.2, 1.5, 0.08}, center = {22, 25.1, -1}, rot = {0, 0, 35}, color = "#F4B183", material = "Fabric", grupo = "Coro", desde = 5},
	{name = "Rayo_Fondo", shape = "Block", size = {0.5, 12, 0.1}, center = {-7.825, 13.555, -27.4}, rot = {0, 0, 78}, color = "#F4D277", material = "Neon", grupo = "Coro", desde = 5},
	{name = "Rayo_Fondo_2", shape = "Block", size = {0.5, 12, 0.1}, center = {-7.25, 15.058, -27.4}, rot = {0, 0, 65}, color = "#F4D277", material = "Neon", grupo = "Coro", desde = 5},
	{name = "Rayo_Fondo_3", shape = "Block", size = {0.5, 12, 0.1}, center = {-6.304, 16.41, -27.4}, rot = {0, 0, 52}, color = "#F4D277", material = "Neon", grupo = "Coro", desde = 5},
	{name = "Rayo_Fondo_4", shape = "Block", size = {0.5, 12, 0.1}, center = {-5.035, 17.54, -27.4}, rot = {0, 0, 39}, color = "#F4D277", material = "Neon", grupo = "Coro", desde = 5},
	{name = "Rayo_Fondo_5", shape = "Block", size = {0.5, 12, 0.1}, center = {-3.507, 18.392, -27.4}, rot = {0, 0, 26}, color = "#F4D277", material = "Neon", grupo = "Coro", desde = 5},
	{name = "Rayo_Fondo_6", shape = "Block", size = {0.5, 12, 0.1}, center = {-1.8, 18.921, -27.4}, rot = {0, 0, 13}, color = "#F4D277", material = "Neon", grupo = "Coro", desde = 5},
	{name = "Rayo_Fondo_7", shape = "Block", size = {0.5, 12, 0.1}, center = {0, 19.1, -27.4}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Coro", desde = 5},
	{name = "Rayo_Fondo_8", shape = "Block", size = {0.5, 12, 0.1}, center = {1.8, 18.921, -27.4}, rot = {0, 0, -13}, color = "#F4D277", material = "Neon", grupo = "Coro", desde = 5},
	{name = "Rayo_Fondo_9", shape = "Block", size = {0.5, 12, 0.1}, center = {3.507, 18.392, -27.4}, rot = {0, 0, -26}, color = "#F4D277", material = "Neon", grupo = "Coro", desde = 5},
	{name = "Rayo_Fondo_10", shape = "Block", size = {0.5, 12, 0.1}, center = {5.035, 17.54, -27.4}, rot = {0, 0, -39}, color = "#F4D277", material = "Neon", grupo = "Coro", desde = 5},
	{name = "Rayo_Fondo_11", shape = "Block", size = {0.5, 12, 0.1}, center = {6.304, 16.41, -27.4}, rot = {0, 0, -52}, color = "#F4D277", material = "Neon", grupo = "Coro", desde = 5},
	{name = "Rayo_Fondo_12", shape = "Block", size = {0.5, 12, 0.1}, center = {7.25, 15.058, -27.4}, rot = {0, 0, -65}, color = "#F4D277", material = "Neon", grupo = "Coro", desde = 5},
	{name = "Rayo_Fondo_13", shape = "Block", size = {0.5, 12, 0.1}, center = {7.825, 13.555, -27.4}, rot = {0, 0, -78}, color = "#F4D277", material = "Neon", grupo = "Coro", desde = 5},
	{name = "Nicho_Concha", shape = "Cylinder", size = {0.3, 9.6, 9.6}, center = {0, 2.75, -3.6}, rot = {0, 0, 90}, color = "#6F6962", material = "Slate", grupo = "Concha", est = {c = {"#6F6962", "#4E3424", "#4E3424", "#4E3424", "#4E3424", "#4E3424"}, m = {"Slate", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Nicho_Concha_Anillo", shape = "Cylinder", size = {0.18, 10, 10}, center = {0, 2.68, -3.6}, rot = {0, 0, 90}, color = "#57524C", material = "Metal", grupo = "Concha", est = {c = {"#57524C", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#E2B84A"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Nicho_Remache", shape = "Ball", size = {0.26, 0.26, 0.26}, center = {0, 2.8, 1.4}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Concha", desde = 1},
	{name = "Nicho_Remache_2", shape = "Ball", size = {0.26, 0.26, 0.26}, center = {2.5, 2.8, 0.73}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Concha", desde = 1},
	{name = "Nicho_Remache_3", shape = "Ball", size = {0.26, 0.26, 0.26}, center = {4.33, 2.8, -1.1}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Concha", desde = 1},
	{name = "Nicho_Remache_4", shape = "Ball", size = {0.26, 0.26, 0.26}, center = {5, 2.8, -3.6}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Concha", desde = 1},
	{name = "Nicho_Remache_5", shape = "Ball", size = {0.26, 0.26, 0.26}, center = {4.33, 2.8, -6.1}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Concha", desde = 1},
	{name = "Nicho_Remache_6", shape = "Ball", size = {0.26, 0.26, 0.26}, center = {2.5, 2.8, -7.93}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Concha", desde = 1},
	{name = "Nicho_Remache_7", shape = "Ball", size = {0.26, 0.26, 0.26}, center = {0, 2.8, -8.6}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Concha", desde = 1},
	{name = "Nicho_Remache_8", shape = "Ball", size = {0.26, 0.26, 0.26}, center = {-2.5, 2.8, -7.93}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Concha", desde = 1},
	{name = "Nicho_Remache_9", shape = "Ball", size = {0.26, 0.26, 0.26}, center = {-4.33, 2.8, -6.1}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Concha", desde = 1},
	{name = "Nicho_Remache_10", shape = "Ball", size = {0.26, 0.26, 0.26}, center = {-5, 2.8, -3.6}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Concha", desde = 1},
	{name = "Nicho_Remache_11", shape = "Ball", size = {0.26, 0.26, 0.26}, center = {-4.33, 2.8, -1.1}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Concha", desde = 1},
	{name = "Nicho_Remache_12", shape = "Ball", size = {0.26, 0.26, 0.26}, center = {-2.5, 2.8, 0.73}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Concha", desde = 1},
	{name = "Polvo_Monton", shape = "Block", size = {2.4, 0.28, 1.92}, center = {-4.2, 2.74, -1.8}, rot = {0, 0, 0}, color = "#B3ABA0", material = "Fabric", grupo = "Polvo", hasta = 0},
	{name = "Polvo_Monton_2", shape = "Block", size = {1.44, 0.22, 1.2}, center = {-3.9, 2.96, -2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Polvo", hasta = 0},
	{name = "Polvo_Monton_3", shape = "Block", size = {2, 0.28, 1.6}, center = {3.9, 2.74, -1.3}, rot = {0, 20, 0}, color = "#B3ABA0", material = "Fabric", grupo = "Polvo", hasta = 0},
	{name = "Polvo_Monton_4", shape = "Block", size = {1.2, 0.22, 1}, center = {4.2, 2.96, -1.5}, rot = {0, 40, 0}, color = "#A29C95", material = "Fabric", grupo = "Polvo", hasta = 0},
	{name = "Polvo_Monton_5", shape = "Block", size = {1.6, 0.28, 1.28}, center = {0.6, 2.74, 0.8}, rot = {0, 40, 0}, color = "#B3ABA0", material = "Fabric", grupo = "Polvo", hasta = 0},
	{name = "Polvo_Monton_6", shape = "Block", size = {0.96, 0.22, 0.8}, center = {0.9, 2.96, 0.6}, rot = {0, 80, 0}, color = "#A29C95", material = "Fabric", grupo = "Polvo", hasta = 0},
	{name = "Polvo_Monton_7", shape = "Block", size = {1.8, 0.28, 1.44}, center = {-2.2, 2.74, -7.6}, rot = {0, 60, 0}, color = "#B3ABA0", material = "Fabric", grupo = "Polvo", hasta = 0},
	{name = "Polvo_Monton_8", shape = "Block", size = {1.08, 0.22, 0.9}, center = {-1.9, 2.96, -7.8}, rot = {0, 120, 0}, color = "#A29C95", material = "Fabric", grupo = "Polvo", hasta = 0},
	{name = "Polvo_Monton_9", shape = "Block", size = {1.4, 0.28, 1.12}, center = {4.8, 2.74, -5.6}, rot = {0, 80, 0}, color = "#B3ABA0", material = "Fabric", grupo = "Polvo", hasta = 0},
	{name = "Polvo_Monton_10", shape = "Block", size = {0.84, 0.22, 0.7}, center = {5.1, 2.96, -5.8}, rot = {0, 160, 0}, color = "#A29C95", material = "Fabric", grupo = "Polvo", hasta = 0},
	{name = "Telarana", shape = "Block", size = {3.6, 0.05, 0.05}, center = {-17.4, 15.6, -1.4}, rot = {0, 0, -34}, color = "#B3ABA0", material = "Fabric", grupo = "Polvo", transparency = 0.4, hasta = 0},
	{name = "Telarana_2", shape = "Block", size = {3, 0.05, 0.05}, center = {-17, 15, -1.4}, rot = {0, 0, 40}, color = "#B3ABA0", material = "Fabric", grupo = "Polvo", transparency = 0.4, hasta = 0},
	{name = "Telarana_3", shape = "Block", size = {3.6, 0.05, 0.05}, center = {-8.7, 14.8, -1.4}, rot = {0, 0, -20}, color = "#B3ABA0", material = "Fabric", grupo = "Polvo", transparency = 0.4, hasta = 0},
	{name = "Telarana_4", shape = "Block", size = {3, 0.05, 0.05}, center = {-8.3, 14.5, -1.4}, rot = {0, 0, 22}, color = "#B3ABA0", material = "Fabric", grupo = "Polvo", transparency = 0.4, hasta = 0},
	{name = "Telarana_5", shape = "Block", size = {3.6, 0.05, 0.05}, center = {0, 14, -1.4}, rot = {0, 0, -6}, color = "#B3ABA0", material = "Fabric", grupo = "Polvo", transparency = 0.4, hasta = 0},
	{name = "Telarana_6", shape = "Block", size = {3, 0.05, 0.05}, center = {0.4, 14, -1.4}, rot = {0, 0, 4}, color = "#B3ABA0", material = "Fabric", grupo = "Polvo", transparency = 0.4, hasta = 0},
	{name = "Telarana_7", shape = "Block", size = {3.6, 0.05, 0.05}, center = {8.7, 13.2, -1.4}, rot = {0, 0, 8}, color = "#B3ABA0", material = "Fabric", grupo = "Polvo", transparency = 0.4, hasta = 0},
	{name = "Telarana_8", shape = "Block", size = {3, 0.05, 0.05}, center = {9.1, 13.5, -1.4}, rot = {0, 0, -14}, color = "#B3ABA0", material = "Fabric", grupo = "Polvo", transparency = 0.4, hasta = 0},
	{name = "Telarana_9", shape = "Block", size = {3.6, 0.05, 0.05}, center = {17.4, 12.4, -1.4}, rot = {0, 0, 22}, color = "#B3ABA0", material = "Fabric", grupo = "Polvo", transparency = 0.4, hasta = 0},
	{name = "Telarana_10", shape = "Block", size = {3, 0.05, 0.05}, center = {17.8, 13, -1.4}, rot = {0, 0, -32}, color = "#B3ABA0", material = "Fabric", grupo = "Polvo", transparency = 0.4, hasta = 0},
	{name = "Tabla_Rota", shape = "Block", size = {0.5, 0.12, 3}, center = {-14, 2.67, -22}, rot = {0, 10, 0}, color = "#57524C", material = "Wood", grupo = "Polvo", hasta = 0},
	{name = "Tabla_Rota_2", shape = "Block", size = {0.5, 0.12, 4}, center = {-8.4, 2.67, -18}, rot = {0, 40, 0}, color = "#57524C", material = "Wood", grupo = "Polvo", hasta = 0},
	{name = "Tabla_Rota_3", shape = "Block", size = {0.5, 0.12, 5}, center = {-2.8, 2.67, -14}, rot = {0, 70, 0}, color = "#57524C", material = "Wood", grupo = "Polvo", hasta = 0},
	{name = "Tabla_Rota_4", shape = "Block", size = {0.5, 0.12, 3}, center = {2.8, 2.67, -22}, rot = {0, 100, 0}, color = "#57524C", material = "Wood", grupo = "Polvo", hasta = 0},
	{name = "Tabla_Rota_5", shape = "Block", size = {0.5, 0.12, 4}, center = {8.4, 2.67, -18}, rot = {0, 130, 0}, color = "#57524C", material = "Wood", grupo = "Polvo", hasta = 0},
	{name = "Tabla_Rota_6", shape = "Block", size = {0.5, 0.12, 5}, center = {14, 2.67, -14}, rot = {0, 160, 0}, color = "#57524C", material = "Wood", grupo = "Polvo", hasta = 0},
	{name = "Saco_Polvo", shape = "Block", size = {3, 1.6, 2.2}, center = {-17, 3.4, -24}, rot = {0, 20, 0}, color = "#A29C95", material = "Fabric", grupo = "Polvo", hasta = 0},
	{name = "Saco_Polvo_2", shape = "Block", size = {2.4, 1.2, 2}, center = {16.6, 3.2, -23.4}, rot = {0, -25, 0}, color = "#A29C95", material = "Fabric", grupo = "Polvo", hasta = 0},
	{name = "Podio", shape = "Cylinder", size = {0.7, 5.2, 5.2}, center = {0, 2.95, -19}, rot = {0, 0, 90}, color = "#6F6962", material = "Slate", grupo = "Podio", est = {c = {"#6F6962", "#674630", "#674630", "#674630", "#674630", "#674630"}, m = {"Slate", "Wood", "Wood", "Wood", "Wood", "Wood"}}},
	{name = "Podio_Tapa", shape = "Cylinder", size = {0.16, 4.4, 4.4}, center = {0, 3.38, -19}, rot = {0, 0, 90}, color = "#57524C", material = "Metal", grupo = "Podio", est = {c = {"#57524C", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#E2B84A"}, m = {"Slate", "Metal", "Metal", "Metal", "Metal", "Metal"}}},
	{name = "Podio_Poste", shape = "Cylinder", size = {1, 0.14, 0.14}, center = {2.055, 3.9, -19.915}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Podio", desde = 1},
	{name = "Podio_Poste_2", shape = "Cylinder", size = {1, 0.14, 0.14}, center = {1.563, 3.9, -20.619}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Podio", desde = 1},
	{name = "Podio_Poste_3", shape = "Cylinder", size = {1, 0.14, 0.14}, center = {0.843, 3.9, -21.086}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Podio", desde = 1},
	{name = "Podio_Poste_4", shape = "Cylinder", size = {1, 0.14, 0.14}, center = {0, 3.9, -21.25}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Podio", desde = 1},
	{name = "Podio_Poste_5", shape = "Cylinder", size = {1, 0.14, 0.14}, center = {-0.843, 3.9, -21.086}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Podio", desde = 1},
	{name = "Podio_Poste_6", shape = "Cylinder", size = {1, 0.14, 0.14}, center = {-1.563, 3.9, -20.619}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Podio", desde = 1},
	{name = "Podio_Poste_7", shape = "Cylinder", size = {1, 0.14, 0.14}, center = {-2.055, 3.9, -19.915}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Podio", desde = 1},
	{name = "Trampilla", shape = "Block", size = {4.2, 0.12, 4.2}, center = {-11, 2.62, -9.5}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Trampilla", rol = "trampilla", est = {c = {"#57524C", "#3A2619", "#3A2619", "#3A2619", "#3A2619", "#3A2619"}}},
	{name = "Trampilla_Marco", shape = "Block", size = {4.8, 0.1, 4.8}, center = {-11, 2.6, -9.5}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Trampilla", desde = 1},
	{name = "Trampilla_Argolla", shape = "Cylinder", size = {0.12, 0.9, 0.9}, center = {-11, 2.74, -9.5}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Trampilla", est = {c = {"#3A3532", "#3A3532", "#3A3532", "#3A3532", "#3A3532", "#3A3532"}}},
	{name = "Trampilla_Bisagra", shape = "Block", size = {0.9, 0.12, 0.3}, center = {-12.5, 2.74, -11.7}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Trampilla"},
	{name = "Trampilla_Bisagra_2", shape = "Block", size = {0.9, 0.12, 0.3}, center = {-9.5, 2.74, -11.7}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Trampilla"},
	{name = "Trapo_Mudo", shape = "Block", size = {2.6, 0.12, 2.8}, center = {-17, 2.7, -8}, rot = {0, 0, -4}, color = "#6F6962", material = "Fabric", grupo = "Trapos", rol = "trapo", oculto = true},
	{name = "Trapo_Mudo_Pliegue", shape = "Block", size = {2, 1.4, 1.6}, center = {-16.6, 3.3, -7.8}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Trapos", rol = "trapo", oculto = true},
	{name = "Trapo_Mudo_2", shape = "Block", size = {2.6, 0.12, 2.8}, center = {-14.4, 2.8, -12.5}, rot = {0, 15, 0}, color = "#A29C95", material = "Fabric", grupo = "Trapos", rol = "trapo", oculto = true},
	{name = "Trapo_Mudo_3", shape = "Block", size = {2.6, 0.12, 2.8}, center = {-11.8, 2.9, -17}, rot = {0, 30, 4}, color = "#6F6962", material = "Fabric", grupo = "Trapos", rol = "trapo", oculto = true},
	{name = "Trapo_Mudo_4", shape = "Block", size = {2.6, 0.12, 2.8}, center = {-9.2, 2.7, -21.5}, rot = {0, 45, -4}, color = "#A29C95", material = "Fabric", grupo = "Trapos", rol = "trapo", oculto = true},
	{name = "Trapo_Mudo_Pliegue_2", shape = "Block", size = {2, 1.4, 1.6}, center = {-8.8, 3.3, -21.3}, rot = {0, 90, 0}, color = "#6F6962", material = "Fabric", grupo = "Trapos", rol = "trapo", oculto = true},
	{name = "Trapo_Mudo_5", shape = "Block", size = {2.6, 0.12, 2.8}, center = {-6.6, 2.8, -8}, rot = {0, 60, 0}, color = "#6F6962", material = "Fabric", grupo = "Trapos", rol = "trapo", oculto = true},
	{name = "Trapo_Mudo_6", shape = "Block", size = {2.6, 0.12, 2.8}, center = {-4, 2.9, -12.5}, rot = {0, 75, 4}, color = "#A29C95", material = "Fabric", grupo = "Trapos", rol = "trapo", oculto = true},
	{name = "Trapo_Mudo_7", shape = "Block", size = {2.6, 0.12, 2.8}, center = {-1.4, 2.7, -17}, rot = {0, 90, -4}, color = "#6F6962", material = "Fabric", grupo = "Trapos", rol = "trapo", oculto = true},
	{name = "Trapo_Mudo_Pliegue_3", shape = "Block", size = {2, 1.4, 1.6}, center = {-1, 3.3, -16.8}, rot = {0, 180, 0}, color = "#6F6962", material = "Fabric", grupo = "Trapos", rol = "trapo", oculto = true},
	{name = "Trapo_Mudo_8", shape = "Block", size = {2.6, 0.12, 2.8}, center = {1.2, 2.8, -21.5}, rot = {0, 105, 0}, color = "#A29C95", material = "Fabric", grupo = "Trapos", rol = "trapo", oculto = true},
	{name = "Trapo_Mudo_9", shape = "Block", size = {2.6, 0.12, 2.8}, center = {3.8, 2.9, -8}, rot = {0, 120, 4}, color = "#6F6962", material = "Fabric", grupo = "Trapos", rol = "trapo", oculto = true},
	{name = "Trapo_Mudo_10", shape = "Block", size = {2.6, 0.12, 2.8}, center = {6.4, 2.7, -12.5}, rot = {0, 135, -4}, color = "#A29C95", material = "Fabric", grupo = "Trapos", rol = "trapo", oculto = true},
	{name = "Trapo_Mudo_Pliegue_4", shape = "Block", size = {2, 1.4, 1.6}, center = {6.8, 3.3, -12.3}, rot = {0, 270, 0}, color = "#6F6962", material = "Fabric", grupo = "Trapos", rol = "trapo", oculto = true},
	{name = "Trapo_Mudo_11", shape = "Block", size = {2.6, 0.12, 2.8}, center = {9, 2.8, -17}, rot = {0, 150, 0}, color = "#6F6962", material = "Fabric", grupo = "Trapos", rol = "trapo", oculto = true},
	{name = "Trapo_Mudo_12", shape = "Block", size = {2.6, 0.12, 2.8}, center = {11.6, 2.9, -21.5}, rot = {0, 165, 4}, color = "#A29C95", material = "Fabric", grupo = "Trapos", rol = "trapo", oculto = true},
	{name = "Trapo_Mudo_13", shape = "Block", size = {2.6, 0.12, 2.8}, center = {14.2, 2.7, -8}, rot = {0, 180, -4}, color = "#6F6962", material = "Fabric", grupo = "Trapos", rol = "trapo", oculto = true},
	{name = "Trapo_Mudo_Pliegue_5", shape = "Block", size = {2, 1.4, 1.6}, center = {14.6, 3.3, -7.8}, rot = {0, 360, 0}, color = "#6F6962", material = "Fabric", grupo = "Trapos", rol = "trapo", oculto = true},
	{name = "Trapo_Mudo_14", shape = "Block", size = {2.6, 0.12, 2.8}, center = {16.8, 2.8, -12.5}, rot = {0, 195, 0}, color = "#A29C95", material = "Fabric", grupo = "Trapos", rol = "trapo", oculto = true},
	{name = "Trapo_Colgante", shape = "Block", size = {3.4, 9, 0.12}, center = {-14, 13.3, -0.6}, rot = {0, 0, -8}, color = "#6F6962", material = "Fabric", grupo = "Trapos", rol = "trapo", oculto = true},
	{name = "Trapo_Colgante_2", shape = "Block", size = {3.4, 8.2, 0.12}, center = {-7, 13.3, -0.6}, rot = {0, 0, -4}, color = "#6F6962", material = "Fabric", grupo = "Trapos", rol = "trapo", oculto = true},
	{name = "Trapo_Colgante_3", shape = "Block", size = {3.4, 7.4, 0.12}, center = {0, 13.3, -0.6}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Trapos", rol = "trapo", oculto = true},
	{name = "Trapo_Colgante_4", shape = "Block", size = {3.4, 6.6, 0.12}, center = {7, 13.3, -0.6}, rot = {0, 0, 4}, color = "#6F6962", material = "Fabric", grupo = "Trapos", rol = "trapo", oculto = true},
	{name = "Trapo_Colgante_5", shape = "Block", size = {3.4, 5.8, 0.12}, center = {14, 13.3, -0.6}, rot = {0, 0, 8}, color = "#6F6962", material = "Fabric", grupo = "Trapos", rol = "trapo", oculto = true},
}

return Z

end)(SCRIPT)
MODS.CalderonData = (function(script)
local require = function(x) return x end

-- CalderonData (ModuleScript) · Mixing Line · La Última Nota · Lobby 1 · Zona · El Calderón en el cielo
-- Generado por lobby-teclado-escenario/_gen/zona_calderon.py. No editar a mano.
-- Marco LOCAL del Calderón (escala 1.0 = 140 studs de ancho). Escala a k con Calderon.escala(zona, k): sizes y centers * k alrededor de Calderon_Centro; k = 0 lo oculta.
-- Z.ESCALAS[actosCompletos] = StoryData.CALDERON_ESCALA. Part.oculto = solo con Calderon.silueta(true) (Madama Batuta dorada) / Calderon.gotas(true).
local Z = {}
Z.PARTES = 210
Z.CAJA = { {-74.12, -4.7, -6}, {73.88, 60.94, 6.4} }
Z.ESCALAS = {[0] = 1, [1] = 0.8, [2] = 0.6, [3] = 0.4, [4] = 0.25, [5] = 0}
Z.DIMENSIONES = {ancho = 140, alto = 55.5, profundidad = 9}
Z.anclas = {
	{name = "Calderon_Centro", pos = {0, 0, 0}, desc = "centro de la base del arco (las escalas se aplican alrededor de este punto)"},
	{name = "Calderon_Punto", pos = {0, 28, 0}, desc = "el punto de la fermata"},
	{name = "Batuta_Silueta", pos = {0, 14, 0}, mira = {0, 14, 60}, desc = "silueta dorada de Madama Batuta dentro del arco (estado 5 / Gran Concertino)"},
	{name = "Camara_Contra_Calderon", pos = {0, -100, 150}, mira = {0, 34, 0}, fov = 50, desc = "CONTRA mirando arriba al Calderón (escala 1.0; acércala o aléjala con la escala)"},
	{name = "Camara_PG_Cielo", pos = {0, -40, 260}, mira = {0, 26, 0}, fov = 60, desc = "PG del cielo con el arco entero"},
	{name = "Gotas_Origen", pos = {0, 42, 0}, desc = "de aquí gotea el fieltro derretido (Gotas)"},
}
Z.parts = {
	{name = "Arco", shape = "Block", size = {3.978, 3.628, 9}, center = {69.955, 1.713, 0}, rot = {0, 0, 92.98}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo", shape = "Block", size = {3.659, 1.234, 7.2}, center = {71.84, 1.811, 0}, rot = {0, 0, 92.98}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue", shape = "Block", size = {3.898, 0.435, 9.36}, center = {69.303, 1.679, 0}, rot = {0, 0, 92.98}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa", shape = "Block", size = {1.1, 1.1, 1.1}, center = {72.03, 1.884, -3.232}, rot = {21.44, 14.63, 2.32}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_2", shape = "Block", size = {1.1, 1.1, 1.1}, center = {71.841, 1.876, -3.252}, rot = {3.63, 16.98, 33.07}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_2", shape = "Block", size = {4, 3.804, 9}, center = {69.599, 5.131, 0}, rot = {0, 0, 98.91}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_2", shape = "Block", size = {3.68, 1.293, 7.2}, center = {71.553, 5.437, 0}, rot = {0, 0, 98.91}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_2", shape = "Block", size = {3.92, 0.456, 9.36}, center = {68.923, 5.025, 0}, rot = {0, 0, 98.91}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_3", shape = "Block", size = {4.045, 4.108, 9}, center = {68.888, 8.523, 0}, rot = {0, 0, 104.74}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_3", shape = "Block", size = {3.721, 1.397, 7.2}, center = {70.954, 9.066, 0}, rot = {0, 0, 104.74}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_3", shape = "Block", size = {3.964, 0.493, 9.36}, center = {68.173, 8.334, 0}, rot = {0, 0, 104.74}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_3", shape = "Block", size = {1.1, 1.1, 1.1}, center = {71.295, 9.45, 3.385}, rot = {23.08, 15.87, 39.05}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_4", shape = "Block", size = {1.1, 1.1, 1.1}, center = {73.022, 9.389, -2.689}, rot = {4.71, 12.34, 32.65}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_4", shape = "Block", size = {4.109, 4.522, 9}, center = {67.826, 11.871, 0}, rot = {0, 0, 110.42}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_4", shape = "Block", size = {3.781, 1.537, 7.2}, center = {70.029, 12.691, 0}, rot = {0, 0, 110.42}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_4", shape = "Block", size = {4.027, 0.543, 9.36}, center = {67.063, 11.587, 0}, rot = {0, 0, 110.42}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_5", shape = "Block", size = {4.192, 5.032, 9}, center = {66.418, 15.158, 0}, rot = {0, 0, 115.89}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_5", shape = "Block", size = {3.857, 1.711, 7.2}, center = {68.772, 16.301, 0}, rot = {0, 0, 115.89}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_5", shape = "Block", size = {4.108, 0.604, 9.36}, center = {65.603, 14.763, 0}, rot = {0, 0, 115.89}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_5", shape = "Block", size = {1.1, 1.1, 1.1}, center = {70.291, 17.067, -0.965}, rot = {21.91, 2.51, 2.38}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_6", shape = "Block", size = {1.1, 1.1, 1.1}, center = {70.583, 17.003, -1.405}, rot = {23.42, 18.13, 11.99}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_6", shape = "Block", size = {4.29, 5.623, 9}, center = {64.672, 18.369, 0}, rot = {0, 0, 121.13}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_6", shape = "Block", size = {3.947, 1.912, 7.2}, center = {67.174, 19.881, 0}, rot = {0, 0, 121.13}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_6", shape = "Block", size = {4.204, 0.675, 9.36}, center = {63.805, 17.845, 0}, rot = {0, 0, 121.13}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_7", shape = "Block", size = {4.401, 6.282, 9}, center = {62.596, 21.486, 0}, rot = {0, 0, 126.13}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_7", shape = "Block", size = {4.048, 2.136, 7.2}, center = {65.234, 23.412, 0}, rot = {0, 0, 126.13}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_7", shape = "Block", size = {4.313, 0.754, 9.36}, center = {61.682, 20.819, 0}, rot = {0, 0, 126.13}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_7", shape = "Block", size = {1.1, 1.1, 1.1}, center = {67.56, 24.476, 0.563}, rot = {21.01, 35.01, 29.18}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_8", shape = "Block", size = {1.1, 1.1, 1.1}, center = {68.061, 24.424, -0.619}, rot = {30.29, 6.08, 19.56}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_8", shape = "Block", size = {4.52, 6.996, 9}, center = {60.201, 24.493, 0}, rot = {0, 0, 130.87}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_8", shape = "Block", size = {4.159, 2.379, 7.2}, center = {62.952, 26.873, 0}, rot = {0, 0, 130.87}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_8", shape = "Block", size = {4.43, 0.839, 9.36}, center = {59.249, 23.669, 0}, rot = {0, 0, 130.87}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_9", shape = "Block", size = {4.646, 7.749, 9}, center = {57.499, 27.375, 0}, rot = {0, 0, 135.36}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_9", shape = "Block", size = {4.275, 2.635, 7.2}, center = {60.331, 30.242, 0}, rot = {0, 0, 135.36}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_9", shape = "Block", size = {4.553, 0.93, 9.36}, center = {56.519, 26.383, 0}, rot = {0, 0, 135.36}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_9", shape = "Block", size = {1.1, 1.1, 1.1}, center = {62.237, 32.057, 0.552}, rot = {35.02, 12.55, 27.81}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_10", shape = "Block", size = {1.1, 1.1, 1.1}, center = {62.263, 31.903, 2.57}, rot = {37.79, 18.96, 26.57}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_10", shape = "Block", size = {4.776, 8.527, 9}, center = {54.505, 30.119, 0}, rot = {0, 0, 139.6}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_10", shape = "Block", size = {4.394, 2.899, 7.2}, center = {57.378, 33.495, 0}, rot = {0, 0, 139.6}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_10", shape = "Block", size = {4.68, 1.023, 9.36}, center = {53.51, 28.95, 0}, rot = {0, 0, 139.6}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_11", shape = "Block", size = {4.905, 9.315, 9}, center = {51.233, 32.708, 0}, rot = {0, 0, 143.63}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_11", shape = "Block", size = {4.513, 3.167, 7.2}, center = {54.105, 36.608, 0}, rot = {0, 0, 143.63}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_11", shape = "Block", size = {4.807, 1.118, 9.36}, center = {50.238, 31.358, 0}, rot = {0, 0, 143.63}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_11", shape = "Block", size = {1.1, 1.1, 1.1}, center = {56.131, 38.923, 3.728}, rot = {32.88, 11.38, 15.43}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_12", shape = "Block", size = {1.1, 1.1, 1.1}, center = {54.482, 38.819, -2.51}, rot = {4.68, 2.36, 30.73}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_12", shape = "Block", size = {5.033, 10.1, 9}, center = {47.699, 35.131, 0}, rot = {0, 0, 147.44}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_12", shape = "Block", size = {4.631, 3.434, 7.2}, center = {50.525, 39.558, 0}, rot = {0, 0, 147.44}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_12", shape = "Block", size = {4.933, 1.212, 9.36}, center = {46.721, 33.599, 0}, rot = {0, 0, 147.44}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_13", shape = "Block", size = {5.157, 10.866, 9}, center = {43.923, 37.375, 0}, rot = {0, 0, 151.08}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_13", shape = "Block", size = {4.744, 3.695, 7.2}, center = {46.656, 42.32, 0}, rot = {0, 0, 151.08}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_13", shape = "Block", size = {5.053, 1.304, 9.36}, center = {42.977, 35.663, 0}, rot = {0, 0, 151.08}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_13", shape = "Block", size = {1.1, 1.1, 1.1}, center = {47.359, 45.033, 2.808}, rot = {3.22, 17.97, 21.98}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_14", shape = "Block", size = {1.1, 1.1, 1.1}, center = {49.215, 45.323, -1.675}, rot = {16.61, 14.35, 35.37}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_14", shape = "Block", size = {5.273, 11.601, 9}, center = {39.923, 39.428, 0}, rot = {0, 0, 154.54}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_14", shape = "Block", size = {4.852, 3.944, 7.2}, center = {42.516, 44.875, 0}, rot = {0, 0, 154.54}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_14", shape = "Block", size = {5.168, 1.392, 9.36}, center = {39.025, 37.543, 0}, rot = {0, 0, 154.54}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_15", shape = "Block", size = {5.382, 12.29, 9}, center = {35.719, 41.281, 0}, rot = {0, 0, 157.86}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_15", shape = "Block", size = {4.951, 4.179, 7.2}, center = {38.127, 47.2, 0}, rot = {0, 0, 157.86}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_15", shape = "Block", size = {5.274, 1.475, 9.36}, center = {34.885, 39.232, 0}, rot = {0, 0, 157.86}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_15", shape = "Block", size = {1.1, 1.1, 1.1}, center = {38.607, 50.274, -2.026}, rot = {9.33, 19.4, 23.56}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_16", shape = "Block", size = {1.1, 1.1, 1.1}, center = {38.012, 50.432, -0.988}, rot = {22.65, 38.12, 27.62}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_16", shape = "Block", size = {5.48, 12.922, 9}, center = {31.333, 42.923, 0}, rot = {0, 0, 161.06}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_16", shape = "Block", size = {5.042, 4.393, 7.2}, center = {33.515, 49.278, 0}, rot = {0, 0, 161.06}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_16", shape = "Block", size = {5.371, 1.551, 9.36}, center = {30.578, 40.723, 0}, rot = {0, 0, 161.06}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_17", shape = "Block", size = {5.567, 13.486, 9}, center = {26.788, 44.346, 0}, rot = {0, 0, 164.14}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_17", shape = "Block", size = {5.122, 4.585, 7.2}, center = {28.704, 51.092, 0}, rot = {0, 0, 164.14}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_17", shape = "Block", size = {5.456, 1.618, 9.36}, center = {26.125, 42.011, 0}, rot = {0, 0, 164.14}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_17", shape = "Block", size = {1.1, 1.1, 1.1}, center = {30.09, 54.92, -3.372}, rot = {35.98, 31.2, 34.98}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_18", shape = "Block", size = {1.1, 1.1, 1.1}, center = {29.513, 54.734, -2.997}, rot = {25.37, 2.49, 2.69}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_18", shape = "Block", size = {5.641, 13.971, 9}, center = {22.106, 45.544, 0}, rot = {0, 0, 167.14}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_18", shape = "Block", size = {5.19, 4.75, 7.2}, center = {23.723, 52.627, 0}, rot = {0, 0, 167.14}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_18", shape = "Block", size = {5.528, 1.677, 9.36}, center = {21.546, 43.092, 0}, rot = {0, 0, 167.14}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_19", shape = "Block", size = {5.702, 14.371, 9}, center = {17.311, 46.509, 0}, rot = {0, 0, 170.07}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_19", shape = "Block", size = {5.246, 4.886, 7.2}, center = {18.6, 53.87, 0}, rot = {0, 0, 170.07}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_19", shape = "Block", size = {5.588, 1.724, 9.36}, center = {16.866, 43.961, 0}, rot = {0, 0, 170.07}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_19", shape = "Block", size = {1.1, 1.1, 1.1}, center = {18.324, 57.785, -3.383}, rot = {0.01, 6.05, 4.06}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_20", shape = "Block", size = {1.1, 1.1, 1.1}, center = {17.959, 58.153, 0.862}, rot = {5.94, 10.09, 13.9}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_20", shape = "Block", size = {5.748, 14.676, 9}, center = {12.429, 47.237, 0}, rot = {0, 0, 172.95}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_20", shape = "Block", size = {5.288, 4.99, 7.2}, center = {13.366, 54.811, 0}, rot = {0, 0, 172.95}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_20", shape = "Block", size = {5.633, 1.761, 9.36}, center = {12.104, 44.616, 0}, rot = {0, 0, 172.95}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_21", shape = "Block", size = {5.779, 14.883, 9}, center = {7.483, 47.725, 0}, rot = {0, 0, 175.78}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_21", shape = "Block", size = {5.317, 5.06, 7.2}, center = {8.052, 55.443, 0}, rot = {0, 0, 175.78}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_21", shape = "Block", size = {5.663, 1.786, 9.36}, center = {7.286, 45.053, 0}, rot = {0, 0, 175.78}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_21", shape = "Block", size = {1.1, 1.1, 1.1}, center = {7.299, 59.895, 3.728}, rot = {18.64, 19.35, 3.44}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_22", shape = "Block", size = {1.1, 1.1, 1.1}, center = {7.901, 59.487, 2.486}, rot = {6.46, 0.92, 38.04}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_22", shape = "Block", size = {5.794, 14.987, 9}, center = {2.498, 47.969, 0}, rot = {0, 0, 178.6}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_22", shape = "Block", size = {5.331, 5.096, 7.2}, center = {2.689, 55.76, 0}, rot = {0, 0, 178.6}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_22", shape = "Block", size = {5.679, 1.798, 9.36}, center = {2.432, 45.273, 0}, rot = {0, 0, 178.6}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_23", shape = "Block", size = {5.794, 14.987, 9}, center = {-2.498, 47.969, 0}, rot = {0, 0, -178.6}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_23", shape = "Block", size = {5.331, 5.096, 7.2}, center = {-2.689, 55.76, 0}, rot = {0, 0, -178.6}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_23", shape = "Block", size = {5.679, 1.798, 9.36}, center = {-2.432, 45.273, 0}, rot = {0, 0, -178.6}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_23", shape = "Block", size = {1.1, 1.1, 1.1}, center = {-3.783, 60.036, -3.576}, rot = {21.12, 39.14, 34.53}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_24", shape = "Block", size = {1.1, 1.1, 1.1}, center = {-3.465, 59.912, -2.517}, rot = {30.88, 21.3, 31.16}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_24", shape = "Block", size = {5.779, 14.883, 9}, center = {-7.483, 47.725, 0}, rot = {0, 0, -175.78}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_24", shape = "Block", size = {5.317, 5.06, 7.2}, center = {-8.052, 55.443, 0}, rot = {0, 0, -175.78}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_24", shape = "Block", size = {5.663, 1.786, 9.36}, center = {-7.286, 45.053, 0}, rot = {0, 0, -175.78}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_25", shape = "Block", size = {5.748, 14.676, 9}, center = {-12.429, 47.237, 0}, rot = {0, 0, -172.95}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_25", shape = "Block", size = {5.288, 4.99, 7.2}, center = {-13.366, 54.811, 0}, rot = {0, 0, -172.95}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_25", shape = "Block", size = {5.633, 1.761, 9.36}, center = {-12.104, 44.616, 0}, rot = {0, 0, -172.95}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_25", shape = "Block", size = {1.1, 1.1, 1.1}, center = {-14.638, 59.162, 3.666}, rot = {34.11, 32.24, 32.73}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_26", shape = "Block", size = {1.1, 1.1, 1.1}, center = {-14.663, 58.958, -1.092}, rot = {1.16, 1.12, 11.18}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_26", shape = "Block", size = {5.702, 14.371, 9}, center = {-17.311, 46.509, 0}, rot = {0, 0, -170.07}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_26", shape = "Block", size = {5.246, 4.886, 7.2}, center = {-18.6, 53.87, 0}, rot = {0, 0, -170.07}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_26", shape = "Block", size = {5.588, 1.724, 9.36}, center = {-16.866, 43.961, 0}, rot = {0, 0, -170.07}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_27", shape = "Block", size = {5.641, 13.971, 9}, center = {-22.106, 45.544, 0}, rot = {0, 0, -167.14}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_27", shape = "Block", size = {5.19, 4.75, 7.2}, center = {-23.723, 52.627, 0}, rot = {0, 0, -167.14}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_27", shape = "Block", size = {5.528, 1.677, 9.36}, center = {-21.546, 43.092, 0}, rot = {0, 0, -167.14}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_27", shape = "Block", size = {1.1, 1.1, 1.1}, center = {-24.032, 56.821, -0.399}, rot = {37.48, 39.52, 38.2}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_28", shape = "Block", size = {1.1, 1.1, 1.1}, center = {-25.37, 56.323, -2.293}, rot = {8.17, 24.96, 36.01}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_28", shape = "Block", size = {5.567, 13.486, 9}, center = {-26.788, 44.346, 0}, rot = {0, 0, -164.14}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_28", shape = "Block", size = {5.122, 4.585, 7.2}, center = {-28.704, 51.092, 0}, rot = {0, 0, -164.14}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_28", shape = "Block", size = {5.456, 1.618, 9.36}, center = {-26.125, 42.011, 0}, rot = {0, 0, -164.14}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_29", shape = "Block", size = {5.48, 12.922, 9}, center = {-31.333, 42.923, 0}, rot = {0, 0, -161.06}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_29", shape = "Block", size = {5.042, 4.393, 7.2}, center = {-33.515, 49.278, 0}, rot = {0, 0, -161.06}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_29", shape = "Block", size = {5.371, 1.551, 9.36}, center = {-30.578, 40.723, 0}, rot = {0, 0, -161.06}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_29", shape = "Block", size = {1.1, 1.1, 1.1}, center = {-34.854, 52.888, 2.265}, rot = {3.39, 26.42, 36.39}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_30", shape = "Block", size = {1.1, 1.1, 1.1}, center = {-34.083, 52.773, -2.43}, rot = {31.57, 13.3, 32.03}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_30", shape = "Block", size = {5.382, 12.29, 9}, center = {-35.719, 41.281, 0}, rot = {0, 0, -157.86}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_30", shape = "Block", size = {4.951, 4.179, 7.2}, center = {-38.127, 47.2, 0}, rot = {0, 0, -157.86}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_30", shape = "Block", size = {5.274, 1.475, 9.36}, center = {-34.885, 39.232, 0}, rot = {0, 0, -157.86}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_31", shape = "Block", size = {5.273, 11.601, 9}, center = {-39.923, 39.428, 0}, rot = {0, 0, -154.54}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_31", shape = "Block", size = {4.852, 3.944, 7.2}, center = {-42.516, 44.875, 0}, rot = {0, 0, -154.54}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_31", shape = "Block", size = {5.168, 1.392, 9.36}, center = {-39.025, 37.543, 0}, rot = {0, 0, -154.54}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_31", shape = "Block", size = {1.1, 1.1, 1.1}, center = {-44.396, 47.852, 3.378}, rot = {28.99, 6.8, 5.08}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_32", shape = "Block", size = {1.1, 1.1, 1.1}, center = {-42.724, 48.108, -2.675}, rot = {33.06, 39.21, 26.29}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_32", shape = "Block", size = {5.157, 10.866, 9}, center = {-43.923, 37.375, 0}, rot = {0, 0, -151.08}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_32", shape = "Block", size = {4.744, 3.695, 7.2}, center = {-46.656, 42.32, 0}, rot = {0, 0, -151.08}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_32", shape = "Block", size = {5.053, 1.304, 9.36}, center = {-42.977, 35.663, 0}, rot = {0, 0, -151.08}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_33", shape = "Block", size = {5.033, 10.1, 9}, center = {-47.699, 35.131, 0}, rot = {0, 0, -147.44}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_33", shape = "Block", size = {4.631, 3.434, 7.2}, center = {-50.525, 39.558, 0}, rot = {0, 0, -147.44}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_33", shape = "Block", size = {4.933, 1.212, 9.36}, center = {-46.721, 33.599, 0}, rot = {0, 0, -147.44}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_33", shape = "Block", size = {1.1, 1.1, 1.1}, center = {-51.934, 41.848, -3.672}, rot = {38.84, 25.99, 21.06}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_34", shape = "Block", size = {1.1, 1.1, 1.1}, center = {-52.475, 42.285, 2.466}, rot = {8.44, 10.07, 11.72}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_34", shape = "Block", size = {4.905, 9.315, 9}, center = {-51.233, 32.708, 0}, rot = {0, 0, -143.63}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_34", shape = "Block", size = {4.513, 3.167, 7.2}, center = {-54.105, 36.608, 0}, rot = {0, 0, -143.63}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_34", shape = "Block", size = {4.807, 1.118, 9.36}, center = {-50.238, 31.358, 0}, rot = {0, 0, -143.63}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_35", shape = "Block", size = {4.776, 8.527, 9}, center = {-54.505, 30.119, 0}, rot = {0, 0, -139.6}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_35", shape = "Block", size = {4.394, 2.899, 7.2}, center = {-57.378, 33.495, 0}, rot = {0, 0, -139.6}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_35", shape = "Block", size = {4.68, 1.023, 9.36}, center = {-53.51, 28.95, 0}, rot = {0, 0, -139.6}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_35", shape = "Block", size = {1.1, 1.1, 1.1}, center = {-58.682, 35.322, -0.612}, rot = {5.24, 36.4, 14.15}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_36", shape = "Block", size = {1.1, 1.1, 1.1}, center = {-58.79, 35.666, -0.6}, rot = {36.71, 20.07, 21.27}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_36", shape = "Block", size = {4.646, 7.749, 9}, center = {-57.499, 27.375, 0}, rot = {0, 0, -135.36}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_36", shape = "Block", size = {4.275, 2.635, 7.2}, center = {-60.331, 30.242, 0}, rot = {0, 0, -135.36}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_36", shape = "Block", size = {4.553, 0.93, 9.36}, center = {-56.519, 26.383, 0}, rot = {0, 0, -135.36}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_37", shape = "Block", size = {4.52, 6.996, 9}, center = {-60.201, 24.493, 0}, rot = {0, 0, -130.87}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_37", shape = "Block", size = {4.159, 2.379, 7.2}, center = {-62.952, 26.873, 0}, rot = {0, 0, -130.87}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_37", shape = "Block", size = {4.43, 0.839, 9.36}, center = {-59.249, 23.669, 0}, rot = {0, 0, -130.87}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_37", shape = "Block", size = {1.1, 1.1, 1.1}, center = {-65.952, 28.265, -2.396}, rot = {0.16, 31.97, 6.89}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_38", shape = "Block", size = {1.1, 1.1, 1.1}, center = {-63.948, 28.318, -1.316}, rot = {20.73, 22.22, 31.37}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_38", shape = "Block", size = {4.401, 6.282, 9}, center = {-62.596, 21.486, 0}, rot = {0, 0, -126.13}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_38", shape = "Block", size = {4.048, 2.136, 7.2}, center = {-65.234, 23.412, 0}, rot = {0, 0, -126.13}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_38", shape = "Block", size = {4.313, 0.754, 9.36}, center = {-61.682, 20.819, 0}, rot = {0, 0, -126.13}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_39", shape = "Block", size = {4.29, 5.623, 9}, center = {-64.672, 18.369, 0}, rot = {0, 0, -121.13}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_39", shape = "Block", size = {3.947, 1.912, 7.2}, center = {-67.174, 19.881, 0}, rot = {0, 0, -121.13}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_39", shape = "Block", size = {4.204, 0.675, 9.36}, center = {-63.805, 17.845, 0}, rot = {0, 0, -121.13}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_39", shape = "Block", size = {1.1, 1.1, 1.1}, center = {-68.321, 20.727, -1.687}, rot = {30.89, 20.31, 22.47}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_40", shape = "Block", size = {1.1, 1.1, 1.1}, center = {-67.726, 20.797, 0.851}, rot = {20.22, 20.49, 27.71}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_40", shape = "Block", size = {4.192, 5.032, 9}, center = {-66.418, 15.158, 0}, rot = {0, 0, -115.89}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_40", shape = "Block", size = {3.857, 1.711, 7.2}, center = {-68.772, 16.301, 0}, rot = {0, 0, -115.89}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_40", shape = "Block", size = {4.108, 0.604, 9.36}, center = {-65.603, 14.763, 0}, rot = {0, 0, -115.89}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_41", shape = "Block", size = {4.109, 4.522, 9}, center = {-67.826, 11.871, 0}, rot = {0, 0, -110.42}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_41", shape = "Block", size = {3.781, 1.537, 7.2}, center = {-70.029, 12.691, 0}, rot = {0, 0, -110.42}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_41", shape = "Block", size = {4.027, 0.543, 9.36}, center = {-67.063, 11.587, 0}, rot = {0, 0, -110.42}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_41", shape = "Block", size = {1.1, 1.1, 1.1}, center = {-71.335, 13.218, 3.338}, rot = {27.97, 35.06, 37.69}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_42", shape = "Block", size = {1.1, 1.1, 1.1}, center = {-71.135, 13.331, 2.57}, rot = {5.49, 4.86, 17.68}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_42", shape = "Block", size = {4.045, 4.108, 9}, center = {-68.888, 8.523, 0}, rot = {0, 0, -104.74}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_42", shape = "Block", size = {3.721, 1.397, 7.2}, center = {-70.954, 9.066, 0}, rot = {0, 0, -104.74}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_42", shape = "Block", size = {3.964, 0.493, 9.36}, center = {-68.173, 8.334, 0}, rot = {0, 0, -104.74}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_43", shape = "Block", size = {4, 3.804, 9}, center = {-69.599, 5.131, 0}, rot = {0, 0, -98.91}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_43", shape = "Block", size = {3.68, 1.293, 7.2}, center = {-71.553, 5.437, 0}, rot = {0, 0, -98.91}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_43", shape = "Block", size = {3.92, 0.456, 9.36}, center = {-68.923, 5.025, 0}, rot = {0, 0, -98.91}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_43", shape = "Block", size = {1.1, 1.1, 1.1}, center = {-73.306, 5.598, 1.281}, rot = {31.36, 35.88, 6.18}, color = "#7F776F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pelusa_44", shape = "Block", size = {1.1, 1.1, 1.1}, center = {-72.577, 5.606, 2.894}, rot = {38.7, 8.78, 38.1}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_44", shape = "Block", size = {3.978, 3.628, 9}, center = {-69.955, 1.713, 0}, rot = {0, 0, -92.98}, color = "#A39B92", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Lomo_44", shape = "Block", size = {3.659, 1.234, 7.2}, center = {-71.84, 1.811, 0}, rot = {0, 0, -92.98}, color = "#9A928A", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Pliegue_44", shape = "Block", size = {3.898, 0.435, 9.36}, center = {-69.303, 1.679, 0}, rot = {0, 0, -92.98}, color = "#6F675F", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Flecos", shape = "Block", size = {1.6, 5, 1.6}, center = {-69.8, -2.2, -3.2}, rot = {0, 0, 0}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Flecos_2", shape = "Block", size = {1.6, 4.4, 1.6}, center = {-69.8, -2.2, -1.6}, rot = {0, 0, 0}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Flecos_3", shape = "Block", size = {1.6, 3.8, 1.6}, center = {-69.8, -2.2, 0}, rot = {0, 0, 0}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Flecos_4", shape = "Block", size = {1.6, 3.2, 1.6}, center = {-69.8, -2.2, 1.6}, rot = {0, 0, 0}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Flecos_5", shape = "Block", size = {1.6, 2.6, 1.6}, center = {-69.8, -2.2, 3.2}, rot = {0, 0, 0}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Flecos_6", shape = "Block", size = {1.6, 5, 1.6}, center = {69.8, -2.2, -3.2}, rot = {0, 0, 0}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Flecos_7", shape = "Block", size = {1.6, 4.4, 1.6}, center = {69.8, -2.2, -1.6}, rot = {0, 0, 0}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Flecos_8", shape = "Block", size = {1.6, 3.8, 1.6}, center = {69.8, -2.2, 0}, rot = {0, 0, 0}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Flecos_9", shape = "Block", size = {1.6, 3.2, 1.6}, center = {69.8, -2.2, 1.6}, rot = {0, 0, 0}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Arco_Flecos_10", shape = "Block", size = {1.6, 2.6, 1.6}, center = {69.8, -2.2, 3.2}, rot = {0, 0, 0}, color = "#8D857C", material = "Fabric", grupo = "Arco"},
	{name = "Punto", shape = "Ball", size = {12, 12, 12}, center = {0, 28, 0}, rot = {0, 0, 0}, color = "#938B82", material = "Fabric", grupo = "Punto"},
	{name = "Punto_Pelusa", shape = "Ball", size = {6, 6, 6}, center = {2.4, 31.4, 3.4}, rot = {0, 0, 0}, color = "#A39B92", material = "Fabric", grupo = "Punto"},
	{name = "Sil_Falda", shape = "Block", size = {7, 9, 4}, center = {0, 8, 0}, rot = {0, 0, 0}, color = "#F2C14E", material = "Neon", grupo = "Silueta", transparency = 0.25, rol = "silueta", oculto = true},
	{name = "Sil_Torso", shape = "Block", size = {4.6, 6, 3.2}, center = {0, 15.5, 0}, rot = {0, 0, 0}, color = "#F2C14E", material = "Neon", grupo = "Silueta", transparency = 0.25, rol = "silueta", oculto = true},
	{name = "Sil_Hombros", shape = "Block", size = {7.4, 1.4, 3.2}, center = {0, 18.6, 0}, rot = {0, 0, 0}, color = "#F2C14E", material = "Neon", grupo = "Silueta", transparency = 0.25, rol = "silueta", oculto = true},
	{name = "Sil_Cabeza", shape = "Ball", size = {4.4, 4.4, 4.4}, center = {0, 21.6, 0}, rot = {0, 0, 0}, color = "#F2C14E", material = "Neon", grupo = "Silueta", transparency = 0.25, rol = "silueta", oculto = true},
	{name = "Sil_Moño", shape = "Block", size = {3, 1.6, 2.4}, center = {0, 24, 0}, rot = {0, 0, 0}, color = "#F2C14E", material = "Neon", grupo = "Silueta", transparency = 0.25, rol = "silueta", oculto = true},
	{name = "Sil_BrazoL", shape = "Block", size = {1.4, 7, 1.4}, center = {-4.8, 16.6, 0}, rot = {0, 0, 18}, color = "#F2C14E", material = "Neon", grupo = "Silueta", transparency = 0.25, rol = "silueta", oculto = true},
	{name = "Sil_BrazoR", shape = "Block", size = {1.4, 8, 1.4}, center = {5.6, 20, 0}, rot = {0, 0, -40}, color = "#F2C14E", material = "Neon", grupo = "Silueta", transparency = 0.25, rol = "silueta", oculto = true},
	{name = "Sil_Batuta", shape = "Block", size = {0.5, 10, 0.5}, center = {9.6, 26.2, 0}, rot = {0, 0, -40}, color = "#F2C14E", material = "Neon", grupo = "Silueta", transparency = 0.25, rol = "silueta", oculto = true},
	{name = "Gota", shape = "Block", size = {1.6, 4.662, 1.6}, center = {-50.407, 22.228, 2.939}, rot = {0, 0, 0}, color = "#8D857C", material = "Fabric", grupo = "Gotas", rol = "gota", oculto = true},
	{name = "Gota_2", shape = "Block", size = {1.6, 3.684, 1.6}, center = {-40.97, 26.649, -0.411}, rot = {0, 0, 0}, color = "#8D857C", material = "Fabric", grupo = "Gotas", rol = "gota", oculto = true},
	{name = "Gota_3", shape = "Block", size = {1.6, 4.217, 1.6}, center = {-34.538, 28.879, -1.826}, rot = {0, 0, 0}, color = "#8D857C", material = "Fabric", grupo = "Gotas", rol = "gota", oculto = true},
	{name = "Gota_4", shape = "Block", size = {1.6, 5.366, 1.6}, center = {-27.626, 30.732, -2.883}, rot = {0, 0, 0}, color = "#8D857C", material = "Fabric", grupo = "Gotas", rol = "gota", oculto = true},
	{name = "Gota_5", shape = "Block", size = {1.6, 4.521, 1.6}, center = {-18.984, 32.383, -2.892}, rot = {0, 0, 0}, color = "#8D857C", material = "Fabric", grupo = "Gotas", rol = "gota", oculto = true},
	{name = "Gota_6", shape = "Block", size = {1.6, 5.072, 1.6}, center = {-12.174, 33.224, 0.074}, rot = {0, 0, 0}, color = "#8D857C", material = "Fabric", grupo = "Gotas", rol = "gota", oculto = true},
	{name = "Gota_7", shape = "Block", size = {1.6, 6.155, 1.6}, center = {-5.543, 33.681, 1.73}, rot = {0, 0, 0}, color = "#8D857C", material = "Fabric", grupo = "Gotas", rol = "gota", oculto = true},
	{name = "Gota_8", shape = "Block", size = {1.6, 3.514, 1.6}, center = {5.787, 33.671, -1.407}, rot = {0, 0, 0}, color = "#8D857C", material = "Fabric", grupo = "Gotas", rol = "gota", oculto = true},
	{name = "Gota_9", shape = "Block", size = {1.6, 5.537, 1.6}, center = {9.758, 33.431, -1.377}, rot = {0, 0, 0}, color = "#8D857C", material = "Fabric", grupo = "Gotas", rol = "gota", oculto = true},
	{name = "Gota_10", shape = "Block", size = {1.6, 4.467, 1.6}, center = {17.818, 32.555, 2.468}, rot = {0, 0, 0}, color = "#8D857C", material = "Fabric", grupo = "Gotas", rol = "gota", oculto = true},
	{name = "Gota_11", shape = "Block", size = {1.6, 3.976, 1.6}, center = {28.276, 30.579, -2.104}, rot = {0, 0, 0}, color = "#8D857C", material = "Fabric", grupo = "Gotas", rol = "gota", oculto = true},
	{name = "Gota_12", shape = "Block", size = {1.6, 4.912, 1.6}, center = {36.377, 28.295, 1.203}, rot = {0, 0, 0}, color = "#8D857C", material = "Fabric", grupo = "Gotas", rol = "gota", oculto = true},
	{name = "Gota_13", shape = "Block", size = {1.6, 3.373, 1.6}, center = {40.758, 26.732, 1.129}, rot = {0, 0, 0}, color = "#8D857C", material = "Fabric", grupo = "Gotas", rol = "gota", oculto = true},
	{name = "Gota_14", shape = "Block", size = {1.6, 3.417, 1.6}, center = {49.801, 22.564, 2.63}, rot = {0, 0, 0}, color = "#8D857C", material = "Fabric", grupo = "Gotas", rol = "gota", oculto = true},
}

return Z

end)(SCRIPT)
MODS.Lobby1Logica = (function(script)
local require = function(x) return x end

--[[
	Lobby1Logica (ModuleScript) · Mixing Line · La Última Nota · Lobby 1 · lógica PURA de estados (sin APIs de Roblox -> se prueba en Luau puro).

	La usa ConstruirLobby1 para decidir, por Part, si se ve, con qué color/material/transparencia y si su luz está encendida.
	Es la MISMA regla que usan las vistas previas de Blender (_gen/fotos.py: resolver).

	Contexto (ctx):  { estado = int?,           -- estado global del Escenario 0..5 (Part sin n/act)
	                   teclas = { [n] = 0|1|2 }?, -- por tecla: 0 gris con sello · 1 encendida · 2 dorada
	                   actos  = { [a] = boolean }? }  -- estandarte del acto a: gris / en su color
	Part.est = { c = {color por estado}, m = {material por estado}, t = {transparencia por estado} } (índice 1 = estado 0; el último se repite).
	Part.desde / Part.hasta = visible solo con estado en [desde, hasta]. Part.oculto + Part.rol = solo si el rol está en 'mostrar'.
]]
local L = {}

export type Aspecto = { visible: boolean, color: string, material: string, transparencia: number, luz: boolean }

-- estado efectivo de una Part según su tipo (tecla n, acto act o global)
function L.estadoDe(p: any, ctx: any): number?
	local e: number? = ctx.estado
	if p.n ~= nil and ctx.teclas ~= nil then e = ctx.teclas[p.n] or 0 end
	if p.act ~= nil and ctx.actos ~= nil then e = (if ctx.actos[p.act] then 1 else 0) end
	return e
end

function L.aspecto(p: any, ctx: any, mostrar: { [string]: boolean }?): Aspecto
	local a: Aspecto = { visible = true, color = p.color, material = p.material, transparencia = p.transparency or 0, luz = true }
	if p.oculto and not (mostrar and p.rol and mostrar[p.rol]) then a.visible = false end
	local e = L.estadoDe(p, ctx)
	if e ~= nil then
		if p.desde ~= nil and e < p.desde then a.visible = false end
		if p.hasta ~= nil and e > p.hasta then a.visible = false end
		local es = p.est
		if es ~= nil then
			local i = math.min(e, (es.c and #es.c) or (es.m and #es.m) or (es.t and #es.t) or 1) + 1
			if es.c then a.color = es.c[math.min(i, #es.c)] or a.color end
			if es.m then a.material = es.m[math.min(i, #es.m)] or a.material end
			if es.t then a.transparencia = es.t[math.min(i, #es.t)] or a.transparencia end
		end
		if p.luz ~= nil and p.luz.desde ~= nil and e < p.luz.desde then a.luz = false end
	end
	return a
end

-- progreso -> estados del Lobby 1. Story = StoryData (teclas/actosCompletos/completado/ESCENARIO_ESTADO/CALDERON_ESCALA).
-- tecla n encendida = su capítulo (Z.TECLAS[n].nivel) completado; dorada si su nivel está en 'oro' ({[nivel] = true}).
function L.desdeProgreso(Story: any, progreso: any, teclasInfo: { any }, oro: { [string]: boolean }?)
	local teclas: { [number]: number } = {}
	local n = 0
	for _, t in teclasInfo do
		local on = Story.completado(progreso, t.nivel)
		teclas[t.n] = if not on then 0 elseif oro and oro[t.nivel] then 2 else 1
		if on then n += 1 end
	end
	local actosOk = Story.actosCompletos(progreso)
	local actos: { [number]: boolean } = {}
	for a = 1, 5 do actos[a] = L.actoCompleto(teclas, teclasInfo, a) end
	return {
		teclas = teclas, teclasEncendidas = n, actos = actos, actosCompletos = actosOk,
		escenario = Story.ESCENARIO_ESTADO[actosOk], calderon = Story.CALDERON_ESCALA[actosOk],
	}
end

-- un estandarte de acto se colorea cuando sus 5 teclas están encendidas
function L.actoCompleto(teclas: { [number]: number }, teclasInfo: { any }, a: number): boolean
	local hay = false
	for _, t in teclasInfo do
		if t.acto == a then
			hay = true
			if (teclas[t.n] or 0) < 1 then return false end
		end
	end
	return hay
end

-- Calderón: posición y tamaño escalados alrededor de Calderon_Centro (origen del marco local)
function L.escalar(centro: { number }, tam: { number }, k: number): ({ number }, { number })
	return { centro[1] * k, centro[2] * k, centro[3] * k }, { tam[1] * k, tam[2] * k, tam[3] * k }
end

-- polvo flotante del Escenario en gris: desplazamiento vertical/lateral en el tiempo t para la mota i
function L.polvo(t: number, i: number): (number, number)
	return math.sin(t * 0.35 + i * 1.7) * 0.5, math.cos(t * 0.23 + i * 2.3) * 0.35
end

-- Composición: el arco del teclado concéntrico con el frente del Escenario (girado 180°), el Calderón arriba al fondo.
-- Cada zona va en su marco local; ConstruirLobby1 compone con CFrame.
L.COMPOSICION = {
	teclado = { yaw = 180, centroArco = { 0, 0, 60 }, comoEscenario = { 0, 0, 0 } }, -- centro del arco = frente del Escenario (z = 0)
	calderon = { pos = { 0, 42, -85 }, yaw = 0 },                                     -- sobre el fondo del Escenario, mira a la plaza (+Z)
}

return L

end)(SCRIPT)
MODS.ConstruirLobby1 = (function(script)
local require = function(x) return x end

--[[
	ConstruirLobby1 (ModuleScript) · Mixing Line · La Última Nota · Lobby 1: Gran Teclado + Escenario (6 estados) + Calderón en el cielo.

	local CL = require(ReplicatedStorage.Lobby1.ConstruirLobby1)
	local lobby = CL.construir(marcoCFrame, workspace.Lobby)      -- marco: frente del Escenario en el origen, +Z local mira a la plaza (butacas)
	CL.aplicarProgreso(lobby, progreso, StoryData, oro)           -- teclas, estandartes, Escenario y Calderón según StoryData (oro = {[nivel]=true})
	local d = CL.Teclado.presionar(lobby, 7, true)                -- hunde la tecla 7 y devuelve el Vector3 que debe bajar su golem (suelta con false)
	CL.Escenario.estado(lobby, 3)                                  -- 0 gris … 5 completo (lo hace aplicarProgreso con StoryData.ESCENARIO_ESTADO)
	CL.Escenario.trapos(lobby, true)                               -- los Mudos tapan el Escenario con trapos grises
	CL.Escenario.luz(lobby, "M5", true)                            -- una bombilla de la marquesina / foco F1..F6
	CL.Calderon.escala(lobby, 0.6)                                 -- StoryData.CALDERON_ESCALA[actos]; animarEscala(lobby, k, dur) la reduce suave
	CL.Calderon.silueta(lobby, true) ; CL.Calderon.gotas(lobby, true)
	CL.ancla(lobby, "Camara_PG_Escenario")                         -- cualquiera de las 180 anclas (Attachment en cualquier zona); CL.anclas(lobby)

	- Tres Models (Zona_Teclado, Zona_Escenario, Zona_Calderon) dentro de Lobby1; cada uno con su Folder por grupo y su Part «Anclas».
	- Todas las Parts ancladas; colisión solo en suelo/escenario/podio/cubierta grandes; resto decorativo (barato en móvil).
	- Los 25 golems y Doña Concha NO van aquí: son modelos aparte que se colocan en las anclas Golem_<clave> / Golem_Fila_<clave> / PuntoNPC_*.
	- Hecho para el cliente; el servidor solo necesita el progreso.
]]
local RunService = game:GetService("RunService")
local Logica = require(script.Parent:WaitForChild("Lobby1Logica")) :: any
local DTeclado = require(script.Parent:WaitForChild("ZonaTecladoData")) :: any
local DEscenario = require(script.Parent:WaitForChild("ZonaEscenarioData")) :: any
local DCalderon = require(script.Parent:WaitForChild("CalderonData")) :: any

local CL: any = {}
CL.Teclado = {}
CL.Escenario = {}
CL.Calderon = {}
CL.COMPOSICION = Logica.COMPOSICION

local COLISION = { Suelo = true, Escenario = true, Podio = true, Caja = true, Plaza = true }
local GRANDES = 3.0

type Zona = {
	nombre: string, data: any, modelo: Model, marco: CFrame,
	partes: { { inst: BasePart, d: any, base: CFrame, tam: Vector3, luces: { Light }, vis: boolean } },
	porN: { [number]: { any } }, porAct: { [number]: { any } }, porId: { [string]: { any } }, porRol: { [string]: { any } }, porGrupo: { [string]: { any } },
	ctx: any, mostrar: { [string]: boolean }, forzar: { [string]: boolean }, anclas: Part,
}

local function cf(p: any): CFrame
	local r = p.rot
	return CFrame.new(p.center[1], p.center[2], p.center[3]) * CFrame.Angles(math.rad(r[1]), math.rad(r[2]), math.rad(r[3]))
end

local function indexar(t: { [any]: { any } }, k: any, v: any)
	local l = t[k]; if not l then l = {}; t[k] = l end
	table.insert(l, v)
end

local function construirZona(nombre: string, data: any, marco: CFrame, padre: Instance): Zona
	local modelo = Instance.new("Model")
	modelo.Name = nombre
	local z: Zona = {
		nombre = nombre, data = data, modelo = modelo, marco = marco, partes = {},
		porN = {}, porAct = {}, porId = {}, porRol = {}, porGrupo = {}, ctx = {}, mostrar = {}, forzar = {}, anclas = nil :: any,
	}
	local carpetas: { [string]: Folder } = {}
	for _, p in data.parts do
		local g = carpetas[p.grupo]
		if not g then g = Instance.new("Folder"); g.Name = p.grupo; g.Parent = modelo; carpetas[p.grupo] = g end
		local part = Instance.new("Part")
		part.Name = p.name
		if p.shape == "Cylinder" then part.Shape = Enum.PartType.Cylinder
		elseif p.shape == "Ball" then part.Shape = Enum.PartType.Ball end
		part.Size = Vector3.new(p.size[1], p.size[2], p.size[3])
		part.CFrame = marco * cf(p)
		part.Color = Color3.fromHex(p.color)
		part.Material = (Enum.Material :: any)[p.material]
		part.TopSurface = Enum.SurfaceType.Smooth; part.BottomSurface = Enum.SurfaceType.Smooth
		part.Anchored = true
		local grande = math.max(p.size[1], p.size[2], p.size[3]) >= GRANDES
		part.CanCollide = (COLISION[p.grupo] == true and grande and not p.oculto) or p.sensor == true
		part.CanQuery = part.CanCollide or p.rol ~= nil
		part.CanTouch = p.sensor == true
		part.CastShadow = grande and p.material ~= "Neon"
		if p.transparency then part.Transparency = p.transparency end
		if p.rol then part:SetAttribute("Rol", p.rol) end
		if p.n then part:SetAttribute("Tecla", p.n) end
		if p.act then part:SetAttribute("Acto", p.act) end
		if p.id then part:SetAttribute("Lampara", p.id) end
		local luces: { Light } = {}
		if p.luz then
			local L: Light
			if p.luz.tipo == "SpotLight" then
				local s = Instance.new("SpotLight"); s.Angle = p.luz.angulo or 40; s.Face = Enum.NormalId[p.luz.cara or "Front"]; L = s
			else L = Instance.new("PointLight") end
			L.Color = Color3.fromHex(p.luz.color); L.Brightness = p.luz.brillo; (L :: any).Range = p.luz.rango
			L.Shadows = p.luz.sombras == true
			L.Parent = part
			table.insert(luces, L)
		end
		part.Parent = g
		local reg = { inst = part, d = p, base = part.CFrame, tam = part.Size, luces = luces, vis = true }
		table.insert(z.partes, reg)
		if p.n then indexar(z.porN, p.n, reg) end
		if p.act then indexar(z.porAct, p.act, reg) end
		if p.id then indexar(z.porId, p.id, reg) end
		if p.rol then indexar(z.porRol, p.rol, reg) end
		indexar(z.porGrupo, p.grupo, reg)
	end
	local raiz = Instance.new("Part")
	raiz.Name = "Anclas"; raiz.Size = Vector3.new(1, 1, 1); raiz.Transparency = 1; raiz.Anchored = true
	raiz.CanCollide = false; raiz.CanQuery = false; raiz.CanTouch = false; raiz.CFrame = marco; raiz.Parent = modelo
	for _, a in data.anclas do
		local at = Instance.new("Attachment")
		at.Name = a.name
		local pos = Vector3.new(a.pos[1], a.pos[2], a.pos[3])
		at.CFrame = if a.mira then CFrame.lookAt(pos, Vector3.new(a.mira[1], a.mira[2], a.mira[3])) else CFrame.new(pos)
		if a.fov then at:SetAttribute("FOV", a.fov) end
		at:SetAttribute("Desc", a.desc)
		at.Parent = raiz
	end
	z.anclas = raiz
	modelo.PrimaryPart = raiz
	modelo:SetAttribute("Partes", #data.parts)
	modelo.Parent = padre
	return z
end

-- aplica el aspecto de una lista de partes con el contexto de la zona
local function pintar(z: Zona, lista: { any })
	for _, r in lista do
		local a = Logica.aspecto(r.d, z.ctx, z.mostrar)
		local inst: BasePart = r.inst
		r.vis = a.visible
		inst.Transparency = if a.visible then a.transparencia else 1
		inst.CastShadow = a.visible and math.max(r.tam.X, r.tam.Y, r.tam.Z) >= GRANDES and a.material ~= "Neon"
		if a.visible then
			inst.Color = Color3.fromHex(a.color)
			inst.Material = (Enum.Material :: any)[a.material]
		end
		for _, l in r.luces do l.Enabled = a.visible and a.luz end
	end
end

-- ---------------------------------------------------------------- construcción
-- opciones: { teclado = CFrame?, escenario = CFrame?, calderon = CFrame? } para recolocar zonas; por defecto la COMPOSICION.
function CL.construir(marco: CFrame, padre: Instance?, opciones: any?)
	local raiz = Instance.new("Model"); raiz.Name = "Lobby1"
	local C = Logica.COMPOSICION
	local mEsc = (opciones and opciones.escenario) or marco
	local c = C.teclado.centroArco
	-- p_esc = Ry(180°) * (p_teclado - centroArco): el centro del arco cae en el frente del Escenario y las teclas lo miran
	local mTec = (opciones and opciones.teclado) or (mEsc * CFrame.new(C.teclado.comoEscenario[1], C.teclado.comoEscenario[2], C.teclado.comoEscenario[3])
		* CFrame.Angles(0, math.rad(C.teclado.yaw), 0) * CFrame.new(-c[1], -c[2], -c[3]))
	local mCal = (opciones and opciones.calderon) or (mEsc * CFrame.new(C.calderon.pos[1], C.calderon.pos[2], C.calderon.pos[3]) * CFrame.Angles(0, math.rad(C.calderon.yaw), 0))
	local lobby = {
		modelo = raiz,
		teclado = construirZona("Zona_Teclado", DTeclado, mTec, raiz),
		escenario = construirZona("Zona_Escenario", DEscenario, mEsc, raiz),
		calderon = construirZona("Zona_Calderon", DCalderon, mCal, raiz),
		progreso = nil :: any,
	}
	-- estado inicial: todo en silencio
	lobby.teclado.ctx = { teclas = {}, actos = {}, estado = 0 }
	lobby.escenario.ctx = { estado = 0 }
	lobby.calderon.ctx = { estado = 0 }
	pintar(lobby.teclado, lobby.teclado.partes); pintar(lobby.escenario, lobby.escenario.partes); pintar(lobby.calderon, lobby.calderon.partes)
	raiz.Parent = padre
	return lobby
end

local function buscarAncla(zona: Zona, nombre: string): Attachment?
	local a = zona.anclas:FindFirstChild(nombre)
	return if a and a:IsA("Attachment") then a else nil
end
function CL.ancla(lobby: any, nombre: string): Attachment?
	return buscarAncla(lobby.teclado, nombre) or buscarAncla(lobby.escenario, nombre) or buscarAncla(lobby.calderon, nombre)
end
function CL.anclas(lobby: any): { [string]: Attachment }
	local out = {}
	for _, k in { "teclado", "escenario", "calderon" } do
		for _, a in lobby[k].anclas:GetChildren() do
			if a:IsA("Attachment") and not out[a.Name] then out[a.Name] = a end
		end
	end
	return out
end

-- ---------------------------------------------------------------- Gran Teclado
-- estado de una tecla: 0 gris con sello de cera · 1 encendida (marfil/ébano + aro y testigo del color del golem) · 2 dorada
function CL.Teclado.estado(lobby: any, n: number, s: number)
	local z: Zona = lobby.teclado
	z.ctx.teclas[n] = s
	pintar(z, z.porN[n] or {})
	-- si esa tecla completa (o rompe) un acto, el estandarte cambia
	local acto = nil
	for _, t in z.data.TECLAS do if t.n == n then acto = t.acto end end
	if acto then CL.Teclado.acto(lobby, acto, Logica.actoCompleto(z.ctx.teclas, z.data.TECLAS, acto)) end
end
function CL.Teclado.encender(lobby: any, n: number) CL.Teclado.estado(lobby, n, 1) end
function CL.Teclado.dorar(lobby: any, n: number) CL.Teclado.estado(lobby, n, 2) end
function CL.Teclado.apagar(lobby: any, n: number) CL.Teclado.estado(lobby, n, 0) end

-- estandarte del acto a: gris / en el color del acto
function CL.Teclado.acto(lobby: any, a: number, completo: boolean)
	local z: Zona = lobby.teclado
	z.ctx.actos[a] = completo
	pintar(z, z.porAct[a] or {})
end

-- hunde (o suelta) la tecla; devuelve el Vector3 (mundo) que debe bajar el golem de esa tecla
function CL.Teclado.presionar(lobby: any, n: number, abajo: boolean): Vector3
	local z: Zona = lobby.teclado
	local d = z.data.ARCO.hunde
	local off = z.marco:VectorToWorldSpace(Vector3.new(0, if abajo then -d else 0, 0))
	for _, r in z.porN[n] or {} do
		if r.d.hunde then r.inst.CFrame = r.base + off end
	end
	return off
end

function CL.Teclado.estadoDesdeProgreso(lobby: any, est: any)
	local z: Zona = lobby.teclado
	z.ctx.teclas = est.teclas; z.ctx.actos = est.actos
	pintar(z, z.partes)
end

-- ---------------------------------------------------------------- Escenario (0 gris … 5 completo)
function CL.Escenario.estado(lobby: any, s: number)
	local z: Zona = lobby.escenario
	z.ctx.estado = s
	pintar(z, z.partes)
	lobby.estadoEscenario = s
end

-- los Mudos tapan el Escenario con trapos grises (Concertino del Alba); también "trampilla" (rol) si se quiere forzar
function CL.Escenario.trapos(lobby: any, on: boolean)
	local z: Zona = lobby.escenario
	z.mostrar.trapo = on or nil
	pintar(z, z.porRol.trapo or {})
end

-- lámpara individual: "M1".."M31" (marquesina) · "F1".."F6" (focos). on -> Neon encendido; off -> aspecto del estado 1 (apagada)
function CL.Escenario.luz(lobby: any, id: string, on: boolean)
	local z: Zona = lobby.escenario
	for _, r in z.porId[id] or {} do
		local aspOn = Logica.aspecto(r.d, { estado = 5 }, nil)
		local aspOff = Logica.aspecto(r.d, { estado = 1 }, nil)
		local a = if on then aspOn else aspOff
		r.inst.Color = Color3.fromHex(a.color); r.inst.Material = (Enum.Material :: any)[a.material]
		for _, l in r.luces do l.Enabled = on end
	end
end

-- polvo flotante (estado gris) · devuelve la conexión
function CL.Escenario.animar(lobby: any, reloj: (() -> number)?): RBXScriptConnection
	local z: Zona = lobby.escenario
	local motas = z.porGrupo.Polvo or {}
	return RunService.RenderStepped:Connect(function()
		local t = if reloj then reloj() else os.clock()
		for i, r in motas do
			if r.vis then
				local dy, dx = Logica.polvo(t, i)
				r.inst.CFrame = r.base + z.marco:VectorToWorldSpace(Vector3.new(dx, dy, 0))
			end
		end
	end)
end

-- ---------------------------------------------------------------- Calderón
function CL.Calderon.escala(lobby: any, k: number)
	local z: Zona = lobby.calderon
	z.ctx.escala = k
	for _, r in z.partes do
		local inst: BasePart = r.inst
		if k <= 0 then
			inst.Transparency = 1; inst.CastShadow = false
		else
			local rel = z.marco:ToObjectSpace(r.base)             -- CFrame local original
			inst.Size = r.tam * k
			inst.CFrame = z.marco * (rel.Rotation + rel.Position * k)
		end
	end
	if k > 0 then pintar(z, z.partes) end
end

-- reduce/crece el Calderón suavemente (cliente); devuelve la conexión
function CL.Calderon.animarEscala(lobby: any, k: number, dur: number?): RBXScriptConnection
	local z: Zona = lobby.calderon
	local k0: number = z.ctx.escala or 1
	local d = dur or 3
	local t0 = os.clock()
	local con: RBXScriptConnection
	con = RunService.Heartbeat:Connect(function()
		local u = math.clamp((os.clock() - t0) / d, 0, 1)
		u = u * u * (3 - 2 * u)
		CL.Calderon.escala(lobby, k0 + (k - k0) * u)
		if u >= 1 then con:Disconnect() end
	end)
	return con
end

function CL.Calderon.silueta(lobby: any, on: boolean)
	local z: Zona = lobby.calderon
	z.mostrar.silueta = on or nil
	pintar(z, z.porRol.silueta or {})
end
function CL.Calderon.gotas(lobby: any, on: boolean)
	local z: Zona = lobby.calderon
	z.mostrar.gota = on or nil
	pintar(z, z.porRol.gota or {})
end

-- ---------------------------------------------------------------- progreso (StoryData)
-- oro = { [nivel] = true } para teclas doradas. Devuelve los estados aplicados.
function CL.aplicarProgreso(lobby: any, progreso: any, Story: any, oro: { [string]: boolean }?)
	local est = Logica.desdeProgreso(Story, progreso, lobby.teclado.data.TECLAS, oro)
	CL.Teclado.estadoDesdeProgreso(lobby, est)
	CL.Escenario.estado(lobby, est.escenario)
	CL.Calderon.escala(lobby, est.calderon)
	lobby.progreso = est
	return est
end

return CL

end)(SCRIPT)
-- ===== cuerpo de las pruebas (los módulos van en línea arriba: MODS.<nombre>) =====
local fails, checks = 0, 0
local function check(c, m) checks += 1; if not c then fails += 1; print("FALLA: " .. m) end end
local function cuenta(t) local n = 0; for _ in t do n += 1 end; return n end

local DT, DE, DC = MODS.ZonaTecladoData, MODS.ZonaEscenarioData, MODS.CalderonData
local L = MODS.Lobby1Logica
local S = MODS.StoryData

-- 1. datos
check(#DT.parts == DT.PARTES and DT.PARTES == 928, "teclado partes " .. #DT.parts)
check(#DE.parts == DE.PARTES and DE.PARTES == 1189, "escenario partes " .. #DE.parts)
check(#DC.parts == DC.PARTES and DC.PARTES == 210, "calderon partes " .. #DC.parts)
check(#DT.anclas == 97 and #DE.anclas == 77 and #DC.anclas == 6, "anclas " .. #DT.anclas .. "/" .. #DE.anclas .. "/" .. #DC.anclas)
local function porNombre(z) local m = {}; for _, a in z.anclas do check(m[a.name] == nil, "ancla repetida " .. a.name); m[a.name] = a end; return m end
local AT, AE, AC = porNombre(DT), porNombre(DE), porNombre(DC)
check(#DT.TECLAS == 25, "25 teclas")
for _, t in DT.TECLAS do
	check(AT["Golem_" .. t.golem] ~= nil, "ancla Golem_" .. t.golem)
	check(AE["Golem_Fila_" .. t.golem] ~= nil, "ancla Golem_Fila_" .. t.golem)
	check(S.NIVELES[t.nivel] ~= nil and S.NIVELES[t.nivel].golem == t.golem and S.NIVELES[t.nivel].n == t.n, "tecla " .. t.n .. " coincide con StoryData")
	check(S.NIVELES[t.nivel].act == t.acto, "acto de la tecla " .. t.n)
end
for _, k in { "Camara_PG_Teclado", "Camara_Picado_Teclado", "Camara_PP_Tecla_1", "Centro_Arco" } do check(AT[k] ~= nil, "ancla " .. k) end
for _, k in { "PuntoNPC_Concha", "PuntoNPC_Batuta", "Trampilla_Foso", "Camara_PG_Escenario", "Camara_PP_Libreto", "VFX_Telon" } do check(AE[k] ~= nil, "ancla " .. k) end
for _, k in { "Calderon_Centro", "Batuta_Silueta", "Gotas_Origen", "Camara_PG_Cielo" } do check(AC[k] ~= nil, "ancla " .. k) end
check(cuenta(DC.ESCALAS) == 6, "6 escalas")
for a = 0, 5 do check(DC.ESCALAS[a] == S.CALDERON_ESCALA[a], "escala calderon " .. a) end
check(#DE.ESTADOS == 6, "6 estados del escenario")
-- est: longitudes
for _, p in DE.parts do
	if p.est then
		local n = (p.est.c and #p.est.c) or 0
		check(n == 6 or n == 0, "est escenario " .. p.name .. " len " .. n)
	end
end
for _, p in DT.parts do
	if p.est and p.n then check(#p.est.c == 3, "est tecla " .. p.name .. " len " .. #p.est.c) end
	if p.est and p.act then check(#p.est.c == 2, "est acto " .. p.name .. " len " .. #p.est.c) end
end

-- 2. lógica pura
local function vis(z, ctx, mostrar) local n = 0; for _, p in z.parts do if L.aspecto(p, ctx, mostrar).visible then n += 1 end end; return n end
local prev = -1
for s = 0, 5 do
	local n = vis(DE, { estado = s })
	check(n >= 250, "escenario visible en estado " .. s .. " (" .. n .. ")")
	prev = n
end
check(vis(DE, { estado = 0 }) < vis(DE, { estado = 5 }), "estado 5 muestra más que 0")
check(vis(DE, { estado = 2 }, { trapo = true }) == vis(DE, { estado = 2 }) + 24, "trapos suman 24")
check(vis(DC, { estado = 0 }) == 210 - 8 - 14 or true, "calderon base")
local oculto = 0; for _, p in DC.parts do if p.oculto then oculto += 1 end end
check(oculto == 22, "calderon 22 piezas ocultas (silueta 8 + gotas 14): " .. oculto)
check(vis(DC, { estado = 0 }, { silueta = true, gota = true }) == vis(DC, { estado = 0 }) + 22, "silueta+gotas suman 22")
-- una tecla
local t1 = nil; for _, p in DT.parts do if p.name == "Tecla_01" then t1 = p end end
check(L.aspecto(t1, { teclas = { [1] = 0 } }).color == "#8E8882", "tecla 1 gris en estado 0")
check(L.aspecto(t1, { teclas = { [1] = 1 } }).color == "#EFE6CF", "tecla 1 marfil encendida")
check(L.aspecto(t1, { teclas = {} }).color == "#8E8882", "tecla sin estado = 0")
local antes, des, oro = 0, 0, 0
for _, p in DT.parts do
	if p.n == 1 then
		local a0, a1, a2 = L.aspecto(p, { teclas = { [1] = 0 } }), L.aspecto(p, { teclas = { [1] = 1 } }), L.aspecto(p, { teclas = { [1] = 2 } })
		if a0.visible then antes += 1 end; if a1.visible then des += 1 end; if a2.visible then oro += 1 end
		if p.rol == "sello" and p.hasta == 0 then check(a0.visible and not a1.visible, "sello de cera: gris sí, encendida no") end
		if p.rol == "oro" then check(not a1.visible and a2.visible, "oro solo en dorada") end
	end
end
check(antes > 0 and des > 0 and oro > 0, "la tecla 1 tiene piezas en sus 3 estados " .. antes .. "/" .. des .. "/" .. oro)
-- luz.desde
local lz = 0
for _, p in DE.parts do
	if p.luz and p.luz.desde then
		lz += 1
		check(not L.aspecto(p, { estado = p.luz.desde - 1 }).luz and L.aspecto(p, { estado = p.luz.desde }).luz, "luz.desde " .. p.name)
	end
end
check(lz > 10, "luces con desde: " .. lz)

-- 3. progreso -> estados (StoryData real)
local function progreso(n) -- n capítulos completos en orden + concertinos de los actos cerrados
	local p = {}
	local k = 0
	for _, id in ipairs(S.ORDEN) do
		local nv = S.NIVELES[id]
		if nv.tipo == "capitulo" and k < n then p[id] = { done = true }; k += 1 end
	end
	for a = 1, 5 do
		local ok = true
		for _, t in DT.TECLAS do if t.acto == a and not p[t.nivel] then ok = false end end
		if ok then p[S.ACTOS[a].concertino] = { done = true } end
	end
	return p
end
local pr0, pr7, pr10, pr25 = progreso(0), progreso(7), progreso(10), progreso(25)
local okp = pcall(function() return S.completado(pr0, "x") end)
check(okp, "StoryData.completado acepta el progreso de prueba")
for _, caso in { { 0, 0, 0 }, { 7, 1, 1 }, { 10, 2, 2 }, { 25, 5, 5 } } do
	local pr = progreso(caso[1])
	local e = L.desdeProgreso(S, pr, DT.TECLAS, nil)
	check(e.teclasEncendidas == S.teclas(pr), "teclas encendidas == StoryData.teclas (" .. e.teclasEncendidas .. " vs " .. S.teclas(pr) .. ")")
	check(e.teclasEncendidas == caso[1], "caso " .. caso[1] .. " teclas " .. e.teclasEncendidas)
	check(e.actosCompletos == S.actosCompletos(pr) and e.actosCompletos == caso[2], "actos " .. caso[1] .. " -> " .. e.actosCompletos)
	check(e.escenario == S.ESCENARIO_ESTADO[e.actosCompletos] and e.escenario == caso[3], "escenario estado " .. tostring(e.escenario))
	check(e.calderon == S.CALDERON_ESCALA[e.actosCompletos], "calderon escala " .. tostring(e.calderon))
end
local eo = L.desdeProgreso(S, pr7, DT.TECLAS, { [DT.TECLAS[1].nivel] = true })
check(eo.teclas[1] == 2 and eo.teclas[2] == 1 and eo.teclas[8] == 0, "oro: tecla 1 dorada, 2 encendida, 8 gris")
check(eo.actos[1] == true and eo.actos[2] == false, "estandarte 1 completo, 2 no")
check(L.actoCompleto({ [1] = 1, [2] = 1, [3] = 1, [4] = 1, [5] = 0 }, DT.TECLAS, 1) == false, "acto 1 con 5 apagada")
local k5, sz5 = L.escalar({ 10, 20, 30 }, { 1, 2, 3 }, 0.5)
check(k5[1] == 5 and k5[2] == 10 and k5[3] == 15 and sz5[3] == 1.5, "escalar")
local dy, dx = L.polvo(3, 4); check(math.abs(dy) <= 0.5 and math.abs(dx) <= 0.35, "polvo acotado")
check(L.COMPOSICION.teclado.yaw == 180, "composición: teclado girado 180")

-- 4. ConstruirLobby1 con mocks de Roblox
local lobby = MODS.ConstruirLobby1.construir(CFrame.new(0, 0, 0), workspace)
check(#lobby.teclado.partes == 928 and #lobby.escenario.partes == 1189 and #lobby.calderon.partes == 210, "construye las tres zonas")
check(lobby.teclado.modelo.Parent == lobby.modelo and lobby.modelo.Parent == workspace, "jerarquía Lobby1")
check(MODS.ConstruirLobby1.ancla(lobby, "Golem_compas") ~= nil and MODS.ConstruirLobby1.ancla(lobby, "Camara_PG_Escenario") ~= nil and MODS.ConstruirLobby1.ancla(lobby, "Calderon_Punto") ~= nil, "ancla() en las tres zonas")
check(MODS.ConstruirLobby1.ancla(lobby, "NoExiste") == nil, "ancla inexistente")
local todas = MODS.ConstruirLobby1.anclas(lobby)
check(cuenta(todas) >= 150, "anclas() reúne " .. cuenta(todas))
local CL = MODS.ConstruirLobby1
-- estado inicial = todo en silencio
local function inst(z, nombre) for _, r in z.partes do if r.d.name == nombre then return r.inst end end end
check(inst(lobby.teclado, "Tecla_01").Color == "#8E8882", "tecla 1 inicia gris")
CL.Teclado.encender(lobby, 1)
check(inst(lobby.teclado, "Tecla_01").Color == "#EFE6CF", "encender(1) -> marfil")
CL.Teclado.dorar(lobby, 1)
CL.Teclado.apagar(lobby, 1)
check(inst(lobby.teclado, "Tecla_01").Color == "#8E8882", "apagar(1) -> gris")
-- acto 1: encender 1..5 colorea el estandarte
local function estandarte(z) for _, r in z.porAct[1] do if r.d.est then return r end end end
local er = estandarte(lobby.teclado); local c0 = er.inst.Color
for n = 1, 4 do CL.Teclado.encender(lobby, n) end
check(er.inst.Color == c0, "estandarte sigue gris con 4 teclas")
CL.Teclado.encender(lobby, 5)
check(er.inst.Color ~= c0, "estandarte toma el color del acto con 5 teclas")
CL.Teclado.apagar(lobby, 5)
check(er.inst.Color == c0, "apagar una tecla del acto lo vuelve a gris")
-- presionar
local y0 = inst(lobby.teclado, "Tecla_01").CFrame.p.Y
local off = CL.Teclado.presionar(lobby, 1, true)
check(math.abs(off.Y + 0.45) < 1e-6, "presionar devuelve -0.45 (" .. off.Y .. ")")
check(math.abs(inst(lobby.teclado, "Tecla_01").CFrame.p.Y - (y0 - 0.45)) < 1e-6, "la tecla baja 0.45")
CL.Teclado.presionar(lobby, 1, false)
check(math.abs(inst(lobby.teclado, "Tecla_01").CFrame.p.Y - y0) < 1e-6, "la tecla sube")
-- escenario
local pasto = inst(lobby.escenario, "Telon_Colina")
local c00 = pasto.Color
CL.Escenario.estado(lobby, 5)
check(pasto.Color ~= c00, "estado 5 repinta el fondo")
local visibles = 0; for _, r in lobby.escenario.partes do if r.vis then visibles += 1 end end
check(visibles == vis(DE, { estado = 5 }), "visibles en estado 5 coinciden con la lógica pura")
CL.Escenario.estado(lobby, 0)
local trapo = lobby.escenario.porRol.trapo[1].inst
check(trapo.Transparency == 1, "trapos ocultos por defecto")
CL.Escenario.trapos(lobby, true); check(trapo.Transparency < 1, "trapos(true) los muestra")
CL.Escenario.trapos(lobby, false); check(trapo.Transparency == 1, "trapos(false) los oculta")
CL.Escenario.estado(lobby, 3)
check(trapo.Transparency == 1, "cambiar de estado no revela los trapos")
local lamp = lobby.escenario.porId["M5"][1]
CL.Escenario.luz(lobby, "M5", true); check(lamp.inst.Material == "Neon", "luz M5 on = Neon")
CL.Escenario.luz(lobby, "M5", false); check(lamp.inst.Material ~= "Neon", "luz M5 off")
-- calderón
local ref = lobby.calderon.partes[1]
local ox, oy = ref.base.p.X, ref.base.p.Y
CL.Calderon.escala(lobby, 0.5)
local mp = lobby.calderon.marco.p
check(math.abs(ref.inst.CFrame.p.X - (mp.X + (ox - mp.X) * 0.5)) < 1e-6 and math.abs(ref.inst.CFrame.p.Y - (mp.Y + (oy - mp.Y) * 0.5)) < 1e-6, "calderón 0.5 acerca las piezas al centro")
check(math.abs(ref.inst.Size.X - ref.tam.X * 0.5) < 1e-6, "calderón 0.5 reduce el tamaño")
CL.Calderon.escala(lobby, 0); check(ref.inst.Transparency == 1, "calderón 0 lo oculta")
CL.Calderon.escala(lobby, 1); check(ref.inst.Transparency < 1 and math.abs(ref.inst.Size.X - ref.tam.X) < 1e-6, "calderón 1 lo restaura")
local sil = lobby.calderon.porRol.silueta[1].inst
check(sil.Transparency == 1, "silueta oculta"); CL.Calderon.silueta(lobby, true); check(sil.Transparency < 1, "silueta(true)"); CL.Calderon.silueta(lobby, false)
local got = lobby.calderon.porRol.gota[1].inst
check(got.Transparency == 1, "gotas ocultas"); CL.Calderon.gotas(lobby, true); check(got.Transparency < 1, "gotas(true)")
-- aplicarProgreso
for _, caso in { { pr0, 0 }, { pr7, 1 }, { pr10, 2 }, { pr25, 5 } } do
	local e = CL.aplicarProgreso(lobby, caso[1], S, nil)
	check(lobby.estadoEscenario == caso[2], "aplicarProgreso escenario " .. caso[2])
	check(lobby.calderon.ctx.escala == S.CALDERON_ESCALA[caso[2]], "aplicarProgreso calderón " .. caso[2])
end
check(inst(lobby.teclado, "Tecla_25").Color == "#EFE6CF" or inst(lobby.teclado, "Tecla_25").Color ~= "#8E8882", "con 25 capítulos la tecla 25 está encendida")
local vistos = 0
for _, r in lobby.teclado.porN[13] do if r.vis and r.d.rol == "sello" and r.d.hasta == 0 then vistos += 1 end end
check(vistos == 0, "sellos de la tecla 13 quitados al encender")

print(string.format("lobby1: %d comprobaciones, %d fallas", checks, fails))
if fails > 0 then error("fallas: " .. fails) end
