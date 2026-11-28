
-- ===== mocks mínimos de Roblox: Vector3 y CFrame con traslación + giro en Y (suficiente para probar estados, grupos móviles y veleta) =====
local V3 = {}; V3.__index = V3
local function v3(x, y, z) return setmetatable({ X = x, Y = y, Z = z }, V3) end
V3.__add = function(a, b) return v3(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
V3.__sub = function(a, b) return v3(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
V3.__mul = function(a, b) if type(b) == "number" then return v3(a.X * b, a.Y * b, a.Z * b) end return v3(a.X * b.X, a.Y * b.Y, a.Z * b.Z) end
Vector3 = { new = function(x, y, z) return v3(x or 0, y or 0, z or 0) end }
local function ry(v, yaw) local c, s = math.cos(yaw), math.sin(yaw); return v3(v.X * c + v.Z * s, v.Y, -v.X * s + v.Z * c) end
local CF = {}
CF.__index = function(t, k)
	if k == "p" or k == "Position" then return t._p
	elseif k == "Rotation" then return setmetatable({ _p = v3(0, 0, 0), _yaw = t._yaw }, CF)
	elseif k == "VectorToWorldSpace" then return function(self, v) return ry(v, t._yaw) end
	elseif k == "ToObjectSpace" then return function(self, o) return setmetatable({ _p = ry(o._p - t._p, -t._yaw), _yaw = o._yaw - t._yaw }, CF) end end
end
CF.__mul = function(a, b)
	if getmetatable(b) == CF then return setmetatable({ _p = a._p + ry(b._p, a._yaw), _yaw = a._yaw + b._yaw }, CF) end
	return a._p + ry(b, a._yaw)
end
local function nuevoCF(p, yaw) return setmetatable({ _p = p, _yaw = yaw or 0 }, CF) end
CFrame = { new = function(x, y, z) if type(x) == "table" then return nuevoCF(x) end return nuevoCF(v3(x or 0, y or 0, z or 0)) end,
	Angles = function(rx, yy, rz) return nuevoCF(v3(0, 0, 0), yy or 0) end,   -- solo se modela el giro en Y
	lookAt = function(a, b) return nuevoCF(a, math.atan2(-(b.X - a.X), -(b.Z - a.Z))) end }
Color3 = { fromHex = function(h) return "#" .. h:gsub("#", ""):upper() end }
local function enum() return setmetatable({}, { __index = function(_, k) return k end }) end
Enum = { Material = enum(), PartType = enum(), SurfaceType = enum(), NormalId = enum() }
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
local HEART = {}
game = { GetService = function(_, n) return { RenderStepped = { Connect = function() return { Disconnect = function() end } end },
	Heartbeat = { Connect = function(_, f) local c = { Disconnect = function(self) self.off = true end, f = f }; table.insert(HEART, c); return c end } } end }
function PASO() for _, c in HEART do if not c.off then c.f() end end end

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
MODS.ZonaMuelleData = (function(script)
local require = function(x) return x end

-- ZonaMuelleData (ModuleScript) · Mixing Line · La Última Nota · Lobby 2 · Zona · Muelle de la Capitana
-- Generado por lobby2/_gen/zona_muelle.py. No editar a mano.
-- Marco LOCAL: origen = orilla, el muelle se adentra hacia -Z. Estado global = StoryData.actosCompletos (0..5); la zona se abre con StoryData.desbloqueados.zona_muelle.
-- Part.est por estado (índice 1 = estado 0) o por item (lista/n: 0 apagado, 1 encendido). Part.mueve = "barca": grupo que Muelle.zarpar(k) desplaza (dz = Z.ZARPA.dz). rol anillo/timon; oculto = solo si se pide.
local Z = {}
Z.PARTES = 438
Z.CAJA = { {-80, -3.2, -115}, {80, 17.7, 18} }
Z.BOYAS = {{n = 1, nivel = "bahia_de_la_playa", golem = "playa"}, {n = 2, nivel = "arrecife_de_campanillas", golem = "arrecife"}, {n = 3, nivel = "manglar_de_zancos", golem = "manglar"}, {n = 4, nivel = "otono_dorado", golem = "otono"}, {n = 5, nivel = "ciudad_de_neon", golem = "luciernagas"}}
Z.ABRE = "zona_muelle"
Z.ZARPA = {dz = -70, grupo = "barca"}
Z.anclas = {
	{name = "PuntoNPC_Diapason", pos = {3.6, 1.65, -40.4}, mira = {0, 1.65, -2}, desc = "Capitana Diapasón junto al diapasón monumental (mira hacia la orilla)"},
	{name = "PuntoNPC_Diapason_Proa", pos = {-11.5, 2.1, -28.8}, mira = {-11.5, 3, -45}, desc = "Diapasón con el pie en la proa (pie_en_la_proa / afinar_el_mar)"},
	{name = "PuntoNPC_Lucero_Llegada", pos = {0, 1.65, -3.5}, mira = {0, 1.65, -40}, desc = "Lucero entra al muelle"},
	{name = "Punto_Barca_Pasajeros", pos = {-11.5, 2.1, -15}, mira = {-11.5, 2.1, -39}, desc = "cubierta: donde se paran Lucero, Pinta y los golems al zarpar"},
	{name = "Barca_Amarre", pos = {-8.3, 1, -20}, desc = "centro de la barca amarrada (Muelle.zarpar mueve el grupo Barca desde aquí)"},
	{name = "Barca_Zarpa_Fin", pos = {-11.5, 0.3, -96}, desc = "destino al zarpar (-z 70 studs desde el amarre)"},
	{name = "Diapason_Monumental", pos = {0, 9.9, -42}, desc = "centro de los anillos de vibración"},
	{name = "Golem_manglar_Orilla", pos = {15.5, 1.2, 4}, mira = {0, 1.2, -30}, desc = "el Golem del Manglar de pie en la orilla del lago"},
	{name = "Boya_1", pos = {3.7, 4.4, -5.5}, desc = "farolillo 1: capítulo 11 del Acto III"},
	{name = "Boya_2", pos = {3.7, 4.4, -12.5}, desc = "farolillo 2: capítulo 12 del Acto III"},
	{name = "Boya_3", pos = {3.7, 4.4, -19.5}, desc = "farolillo 3: capítulo 13 del Acto III"},
	{name = "Boya_4", pos = {3.7, 4.4, -26.5}, desc = "farolillo 4: capítulo 14 del Acto III"},
	{name = "Boya_5", pos = {3.7, 4.4, -33.5}, desc = "farolillo 5: capítulo 15 del Acto III"},
	{name = "Camara_PG_Muelle", pos = {24, 13, 24}, mira = {-3, 3, -24}, fov = 58, desc = "PG del muelle: la barca amarrada y el diapasón al fondo"},
	{name = "Camara_Picado_Muelle", pos = {0, 46, -8}, mira = {0, 0, -26}, fov = 50, desc = "picado del muelle"},
	{name = "Camara_PM_Diapason", pos = {9.5, 3.8, -35.5}, mira = {3.4, 3.6, -41}, fov = 40, desc = "PM de la Capitana con el diapasón"},
	{name = "Camara_Proa", pos = {-6, 4.6, -24}, mira = {-11.5, 2.8, -34}, fov = 48, desc = "PM de la proa"},
	{name = "Camara_Zarpa_Ini", pos = {-3.5, 3.6, -8}, mira = {-11.5, 3.2, -21}, fov = 55, desc = "dolly de la zarpa: inicio"},
	{name = "Camara_Zarpa_Fin", pos = {-30, 4, -52}, mira = {-11.5, 3.2, -40}, fov = 50, desc = "dolly de la zarpa: fin (la barca se aleja)"},
	{name = "Camara_Contra_Muelle", pos = {3.5, 1.9, -4}, mira = {-7, 9, -28}, fov = 62, desc = "CONTRA desde la cubierta del muelle hacia la vela"},
	{name = "VFX_Anillos_Diapason", pos = {0, 11.4, -42}, desc = "anillos de vibración (Muelle.afinar)"},
	{name = "VFX_Espuma_Proa", pos = {-11.5, 0.4, -32}, desc = "espuma de la proa al zarpar"},
	{name = "VFX_Estela_Barca", pos = {-11.5, 0.4, -10}, desc = "estela de la barca"},
	{name = "VFX_Niebla_Lago", pos = {0, 1, -60}, desc = "niebla de fieltro sobre el lago (zona cerrada)"},
	{name = "VFX_Confeti_L", pos = {-6, 7, -38}, desc = "confeti izquierdo"},
	{name = "VFX_Confeti_R", pos = {6, 7, -38}, desc = "confeti derecho"},
}
Z.parts = {
	{name = "Muelle_Orilla", shape = "Block", size = {46, 1.2, 18}, center = {0, 0.6, 9}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Orilla"},
	{name = "Orilla_Sillar", shape = "Block", size = {3.6, 0.5, 1.2}, center = {-20, 1.35, 0.5}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Orilla"},
	{name = "Orilla_Sillar_2", shape = "Block", size = {3.6, 0.5, 1.2}, center = {-16.2, 1.35, 0.5}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Orilla"},
	{name = "Orilla_Sillar_3", shape = "Block", size = {3.6, 0.5, 1.2}, center = {-12.4, 1.35, 0.5}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Orilla"},
	{name = "Orilla_Sillar_4", shape = "Block", size = {3.6, 0.5, 1.2}, center = {-8.6, 1.35, 0.5}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Orilla"},
	{name = "Orilla_Sillar_5", shape = "Block", size = {3.6, 0.5, 1.2}, center = {-4.8, 1.35, 0.5}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Orilla"},
	{name = "Orilla_Sillar_6", shape = "Block", size = {3.6, 0.5, 1.2}, center = {-1, 1.35, 0.5}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Orilla"},
	{name = "Orilla_Sillar_7", shape = "Block", size = {3.6, 0.5, 1.2}, center = {2.8, 1.35, 0.5}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Orilla"},
	{name = "Orilla_Sillar_8", shape = "Block", size = {3.6, 0.5, 1.2}, center = {6.6, 1.35, 0.5}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Orilla"},
	{name = "Orilla_Sillar_9", shape = "Block", size = {3.6, 0.5, 1.2}, center = {10.4, 1.35, 0.5}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Orilla"},
	{name = "Orilla_Sillar_10", shape = "Block", size = {3.6, 0.5, 1.2}, center = {14.2, 1.35, 0.5}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Orilla"},
	{name = "Orilla_Sillar_11", shape = "Block", size = {3.6, 0.5, 1.2}, center = {18, 1.35, 0.5}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Orilla"},
	{name = "Orilla_Sillar_12", shape = "Block", size = {3.6, 0.5, 1.2}, center = {21.8, 1.35, 0.5}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Orilla"},
	{name = "Lago", shape = "Block", size = {160, 0.3, 110}, center = {0, 0.15, -60}, rot = {0, 0, 0}, color = "#6FA9B5", material = "Glass", grupo = "Lago", transparency = 0.28, est = {c = {"#6FA9B5", "#6FA9B5", "#6FA9B5", "#D49A78", "#27355E", "#6FBFAE"}}},
	{name = "Lago_Fondo", shape = "Block", size = {160, 0.4, 110}, center = {0, -1.6, -60}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Lago", est = {c = {"#554D45", "#554D45", "#3E6A72", "#6B4A4E", "#141C34", "#2F6B66"}}},
	{name = "Roca_Lago", shape = "Block", size = {5, 3.5, 4.5}, center = {-30, 1.05, -50}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Lago"},
	{name = "Roca_Lago_2", shape = "Block", size = {3.4, 2.38, 3.06}, center = {26, 0.81, -34}, rot = {0, 33, 0}, color = "#554D45", material = "Slate", grupo = "Lago"},
	{name = "Roca_Lago_3", shape = "Block", size = {2.6, 1.82, 2.34}, center = {-22, 0.69, -24}, rot = {0, 66, 0}, color = "#554D45", material = "Slate", grupo = "Lago"},
	{name = "Roca_Lago_4", shape = "Block", size = {6, 4.2, 5.4}, center = {34, 1.2, -62}, rot = {0, 99, 0}, color = "#554D45", material = "Slate", grupo = "Lago"},
	{name = "Roca_Lago_5", shape = "Block", size = {4, 2.8, 3.6}, center = {-44, 0.9, -70}, rot = {0, 132, 0}, color = "#554D45", material = "Slate", grupo = "Lago"},
	{name = "Islote", shape = "Block", size = {22, 7, 17.6}, center = {-60, 2.8, -92}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Lago", est = {c = {"#6F6962", "#6F6962", "#6C8A5A", "#5C4A48", "#1E2A3E", "#4E7E6A"}}},
	{name = "Islote_2", shape = "Block", size = {15, 11, 12}, center = {-60, 4.8, -92}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Lago", est = {c = {"#6F6962", "#6F6962", "#6C8A5A", "#5C4A48", "#1E2A3E", "#4E7E6A"}}},
	{name = "Islote_3", shape = "Block", size = {8, 14, 6.4}, center = {-60, 6.3, -92}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Lago", est = {c = {"#6F6962", "#6F6962", "#6C8A5A", "#5C4A48", "#1E2A3E", "#4E7E6A"}}},
	{name = "Tabla", shape = "Block", size = {9, 0.25, 1.32}, center = {0, 1.27, -0.7}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Muelle"},
	{name = "Tabla_2", shape = "Block", size = {9, 0.25, 1.32}, center = {0, 1.27, -2.08}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Muelle"},
	{name = "Tabla_3", shape = "Block", size = {9, 0.25, 1.32}, center = {0, 1.27, -3.46}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Muelle"},
	{name = "Tabla_4", shape = "Block", size = {9, 0.25, 1.32}, center = {0, 1.27, -4.84}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Muelle"},
	{name = "Tabla_5", shape = "Block", size = {9, 0.25, 1.32}, center = {0, 1.27, -6.22}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Muelle"},
	{name = "Tabla_6", shape = "Block", size = {9, 0.25, 1.32}, center = {0, 1.27, -7.6}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Muelle"},
	{name = "Tabla_7", shape = "Block", size = {9, 0.25, 1.32}, center = {0, 1.27, -8.98}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Muelle"},
	{name = "Tabla_8", shape = "Block", size = {9, 0.25, 1.32}, center = {0, 1.27, -10.36}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Muelle"},
	{name = "Tabla_9", shape = "Block", size = {9, 0.25, 1.32}, center = {0, 1.27, -11.74}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Muelle"},
	{name = "Tabla_10", shape = "Block", size = {9, 0.25, 1.32}, center = {0, 1.27, -13.12}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Muelle"},
	{name = "Tabla_11", shape = "Block", size = {9, 0.25, 1.32}, center = {0, 1.27, -14.5}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Muelle"},
	{name = "Tabla_12", shape = "Block", size = {9, 0.25, 1.32}, center = {0, 1.27, -15.88}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Muelle"},
	{name = "Tabla_13", shape = "Block", size = {9, 0.25, 1.32}, center = {0, 1.27, -17.26}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Muelle"},
	{name = "Tabla_14", shape = "Block", size = {9, 0.25, 1.32}, center = {0, 1.27, -18.64}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Muelle"},
	{name = "Tabla_15", shape = "Block", size = {9, 0.25, 1.32}, center = {0, 1.27, -20.02}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Muelle"},
	{name = "Tabla_16", shape = "Block", size = {9, 0.25, 1.32}, center = {0, 1.27, -21.4}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Muelle"},
	{name = "Tabla_17", shape = "Block", size = {9, 0.25, 1.32}, center = {0, 1.27, -22.78}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Muelle"},
	{name = "Tabla_18", shape = "Block", size = {9, 0.25, 1.32}, center = {0, 1.27, -24.16}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Muelle"},
	{name = "Tabla_19", shape = "Block", size = {9, 0.25, 1.32}, center = {0, 1.27, -25.54}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Muelle"},
	{name = "Tabla_20", shape = "Block", size = {9, 0.25, 1.32}, center = {0, 1.27, -26.92}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Muelle"},
	{name = "Tabla_21", shape = "Block", size = {9, 0.25, 1.32}, center = {0, 1.27, -28.3}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Muelle"},
	{name = "Tabla_22", shape = "Block", size = {9, 0.25, 1.32}, center = {0, 1.27, -29.68}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Muelle"},
	{name = "Tabla_23", shape = "Block", size = {9, 0.25, 1.32}, center = {0, 1.27, -31.06}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Muelle"},
	{name = "Tabla_24", shape = "Block", size = {9, 0.25, 1.32}, center = {0, 1.27, -32.44}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Muelle"},
	{name = "Tabla_25", shape = "Block", size = {9, 0.25, 1.32}, center = {0, 1.27, -33.82}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Muelle"},
	{name = "Tabla_26", shape = "Block", size = {9, 0.25, 1.32}, center = {0, 1.27, -35.2}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Muelle"},
	{name = "Viga", shape = "Block", size = {0.6, 0.5, 36.4}, center = {-3.2, 0.9, -18.2}, rot = {0, 0, 0}, color = "#674630", material = "Wood", grupo = "Muelle"},
	{name = "Viga_2", shape = "Block", size = {0.6, 0.5, 36.4}, center = {3.2, 0.9, -18.2}, rot = {0, 0, 0}, color = "#674630", material = "Wood", grupo = "Muelle"},
	{name = "Pilote", shape = "Cylinder", size = {6.4, 0.8, 0.8}, center = {-4.2, 0, -1.6}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Muelle"},
	{name = "Pilote_Aro", shape = "Cylinder", size = {0.2, 1, 1}, center = {-4.2, 1.3, -1.6}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Muelle"},
	{name = "Pilote_2", shape = "Cylinder", size = {6.4, 0.8, 0.8}, center = {4.2, 0, -1.6}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Muelle"},
	{name = "Pilote_Aro_2", shape = "Cylinder", size = {0.2, 1, 1}, center = {4.2, 1.3, -1.6}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Muelle"},
	{name = "Pilote_3", shape = "Cylinder", size = {6.4, 0.8, 0.8}, center = {-4.2, 0, -5.5}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Muelle"},
	{name = "Pilote_Aro_3", shape = "Cylinder", size = {0.2, 1, 1}, center = {-4.2, 1.3, -5.5}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Muelle"},
	{name = "Pilote_4", shape = "Cylinder", size = {6.4, 0.8, 0.8}, center = {4.2, 0, -5.5}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Muelle"},
	{name = "Pilote_Aro_4", shape = "Cylinder", size = {0.2, 1, 1}, center = {4.2, 1.3, -5.5}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Muelle"},
	{name = "Pilote_5", shape = "Cylinder", size = {6.4, 0.8, 0.8}, center = {-4.2, 0, -9.4}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Muelle"},
	{name = "Pilote_Aro_5", shape = "Cylinder", size = {0.2, 1, 1}, center = {-4.2, 1.3, -9.4}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Muelle"},
	{name = "Pilote_6", shape = "Cylinder", size = {6.4, 0.8, 0.8}, center = {4.2, 0, -9.4}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Muelle"},
	{name = "Pilote_Aro_6", shape = "Cylinder", size = {0.2, 1, 1}, center = {4.2, 1.3, -9.4}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Muelle"},
	{name = "Pilote_7", shape = "Cylinder", size = {6.4, 0.8, 0.8}, center = {-4.2, 0, -13.3}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Muelle"},
	{name = "Pilote_Aro_7", shape = "Cylinder", size = {0.2, 1, 1}, center = {-4.2, 1.3, -13.3}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Muelle"},
	{name = "Pilote_8", shape = "Cylinder", size = {6.4, 0.8, 0.8}, center = {4.2, 0, -13.3}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Muelle"},
	{name = "Pilote_Aro_8", shape = "Cylinder", size = {0.2, 1, 1}, center = {4.2, 1.3, -13.3}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Muelle"},
	{name = "Pilote_9", shape = "Cylinder", size = {6.4, 0.8, 0.8}, center = {-4.2, 0, -17.2}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Muelle"},
	{name = "Pilote_Aro_9", shape = "Cylinder", size = {0.2, 1, 1}, center = {-4.2, 1.3, -17.2}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Muelle"},
	{name = "Pilote_10", shape = "Cylinder", size = {6.4, 0.8, 0.8}, center = {4.2, 0, -17.2}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Muelle"},
	{name = "Pilote_Aro_10", shape = "Cylinder", size = {0.2, 1, 1}, center = {4.2, 1.3, -17.2}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Muelle"},
	{name = "Pilote_11", shape = "Cylinder", size = {6.4, 0.8, 0.8}, center = {-4.2, 0, -21.1}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Muelle"},
	{name = "Pilote_Aro_11", shape = "Cylinder", size = {0.2, 1, 1}, center = {-4.2, 1.3, -21.1}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Muelle"},
	{name = "Pilote_12", shape = "Cylinder", size = {6.4, 0.8, 0.8}, center = {4.2, 0, -21.1}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Muelle"},
	{name = "Pilote_Aro_12", shape = "Cylinder", size = {0.2, 1, 1}, center = {4.2, 1.3, -21.1}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Muelle"},
	{name = "Pilote_13", shape = "Cylinder", size = {6.4, 0.8, 0.8}, center = {-4.2, 0, -25}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Muelle"},
	{name = "Pilote_Aro_13", shape = "Cylinder", size = {0.2, 1, 1}, center = {-4.2, 1.3, -25}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Muelle"},
	{name = "Pilote_14", shape = "Cylinder", size = {6.4, 0.8, 0.8}, center = {4.2, 0, -25}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Muelle"},
	{name = "Pilote_Aro_14", shape = "Cylinder", size = {0.2, 1, 1}, center = {4.2, 1.3, -25}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Muelle"},
	{name = "Pilote_15", shape = "Cylinder", size = {6.4, 0.8, 0.8}, center = {-4.2, 0, -28.9}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Muelle"},
	{name = "Pilote_Aro_15", shape = "Cylinder", size = {0.2, 1, 1}, center = {-4.2, 1.3, -28.9}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Muelle"},
	{name = "Pilote_16", shape = "Cylinder", size = {6.4, 0.8, 0.8}, center = {4.2, 0, -28.9}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Muelle"},
	{name = "Pilote_Aro_16", shape = "Cylinder", size = {0.2, 1, 1}, center = {4.2, 1.3, -28.9}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Muelle"},
	{name = "Pilote_17", shape = "Cylinder", size = {6.4, 0.8, 0.8}, center = {-4.2, 0, -32.8}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Muelle"},
	{name = "Pilote_Aro_17", shape = "Cylinder", size = {0.2, 1, 1}, center = {-4.2, 1.3, -32.8}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Muelle"},
	{name = "Pilote_18", shape = "Cylinder", size = {6.4, 0.8, 0.8}, center = {4.2, 0, -32.8}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Muelle"},
	{name = "Pilote_Aro_18", shape = "Cylinder", size = {0.2, 1, 1}, center = {4.2, 1.3, -32.8}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Muelle"},
	{name = "Pilote_19", shape = "Cylinder", size = {6.4, 0.8, 0.8}, center = {-4.2, 0, -36.7}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Muelle"},
	{name = "Pilote_Aro_19", shape = "Cylinder", size = {0.2, 1, 1}, center = {-4.2, 1.3, -36.7}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Muelle"},
	{name = "Pilote_20", shape = "Cylinder", size = {6.4, 0.8, 0.8}, center = {4.2, 0, -36.7}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Muelle"},
	{name = "Pilote_Aro_20", shape = "Cylinder", size = {0.2, 1, 1}, center = {4.2, 1.3, -36.7}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Muelle"},
	{name = "Baranda_Poste", shape = "Cylinder", size = {1.4, 0.28, 0.28}, center = {4.35, 2.1, -2}, rot = {0, 0, 90}, color = "#4E3424", material = "Wood", grupo = "Muelle"},
	{name = "Baranda_Cuerda", shape = "Cylinder", size = {4, 0.1, 0.1}, center = {4.35, 2.65, -4}, rot = {0, 90, 0}, color = "#D6C29A", material = "Fabric", grupo = "Muelle"},
	{name = "Baranda_Poste_2", shape = "Cylinder", size = {1.4, 0.28, 0.28}, center = {4.35, 2.1, -6}, rot = {0, 0, 90}, color = "#4E3424", material = "Wood", grupo = "Muelle"},
	{name = "Baranda_Cuerda_2", shape = "Cylinder", size = {4, 0.1, 0.1}, center = {4.35, 2.65, -8}, rot = {0, 90, 0}, color = "#D6C29A", material = "Fabric", grupo = "Muelle"},
	{name = "Baranda_Poste_3", shape = "Cylinder", size = {1.4, 0.28, 0.28}, center = {4.35, 2.1, -10}, rot = {0, 0, 90}, color = "#4E3424", material = "Wood", grupo = "Muelle"},
	{name = "Baranda_Cuerda_3", shape = "Cylinder", size = {4, 0.1, 0.1}, center = {4.35, 2.65, -12}, rot = {0, 90, 0}, color = "#D6C29A", material = "Fabric", grupo = "Muelle"},
	{name = "Baranda_Poste_4", shape = "Cylinder", size = {1.4, 0.28, 0.28}, center = {4.35, 2.1, -14}, rot = {0, 0, 90}, color = "#4E3424", material = "Wood", grupo = "Muelle"},
	{name = "Baranda_Cuerda_4", shape = "Cylinder", size = {4, 0.1, 0.1}, center = {4.35, 2.65, -16}, rot = {0, 90, 0}, color = "#D6C29A", material = "Fabric", grupo = "Muelle"},
	{name = "Baranda_Poste_5", shape = "Cylinder", size = {1.4, 0.28, 0.28}, center = {4.35, 2.1, -18}, rot = {0, 0, 90}, color = "#4E3424", material = "Wood", grupo = "Muelle"},
	{name = "Baranda_Cuerda_5", shape = "Cylinder", size = {4, 0.1, 0.1}, center = {4.35, 2.65, -20}, rot = {0, 90, 0}, color = "#D6C29A", material = "Fabric", grupo = "Muelle"},
	{name = "Baranda_Poste_6", shape = "Cylinder", size = {1.4, 0.28, 0.28}, center = {4.35, 2.1, -22}, rot = {0, 0, 90}, color = "#4E3424", material = "Wood", grupo = "Muelle"},
	{name = "Baranda_Cuerda_6", shape = "Cylinder", size = {4, 0.1, 0.1}, center = {4.35, 2.65, -24}, rot = {0, 90, 0}, color = "#D6C29A", material = "Fabric", grupo = "Muelle"},
	{name = "Baranda_Poste_7", shape = "Cylinder", size = {1.4, 0.28, 0.28}, center = {4.35, 2.1, -26}, rot = {0, 0, 90}, color = "#4E3424", material = "Wood", grupo = "Muelle"},
	{name = "Baranda_Cuerda_7", shape = "Cylinder", size = {4, 0.1, 0.1}, center = {4.35, 2.65, -28}, rot = {0, 90, 0}, color = "#D6C29A", material = "Fabric", grupo = "Muelle"},
	{name = "Baranda_Poste_8", shape = "Cylinder", size = {1.4, 0.28, 0.28}, center = {4.35, 2.1, -30}, rot = {0, 0, 90}, color = "#4E3424", material = "Wood", grupo = "Muelle"},
	{name = "Baranda_Cuerda_8", shape = "Cylinder", size = {4, 0.1, 0.1}, center = {4.35, 2.65, -32}, rot = {0, 90, 0}, color = "#D6C29A", material = "Fabric", grupo = "Muelle"},
	{name = "Baranda_Poste_9", shape = "Cylinder", size = {1.4, 0.28, 0.28}, center = {4.35, 2.1, -34}, rot = {0, 0, 90}, color = "#4E3424", material = "Wood", grupo = "Muelle"},
	{name = "Bita", shape = "Cylinder", size = {0.9, 0.7, 0.7}, center = {-4, 1.85, -4}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Muelle"},
	{name = "Bita_Tapa", shape = "Ball", size = {0.8, 0.8, 0.8}, center = {-4, 2.35, -4}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Muelle"},
	{name = "Bita_2", shape = "Cylinder", size = {0.9, 0.7, 0.7}, center = {-4, 1.85, -9.2}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Muelle"},
	{name = "Bita_Tapa_2", shape = "Ball", size = {0.8, 0.8, 0.8}, center = {-4, 2.35, -9.2}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Muelle"},
	{name = "Bita_3", shape = "Cylinder", size = {0.9, 0.7, 0.7}, center = {-4, 1.85, -14.4}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Muelle"},
	{name = "Bita_Tapa_3", shape = "Ball", size = {0.8, 0.8, 0.8}, center = {-4, 2.35, -14.4}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Muelle"},
	{name = "Bita_4", shape = "Cylinder", size = {0.9, 0.7, 0.7}, center = {-4, 1.85, -19.6}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Muelle"},
	{name = "Bita_Tapa_4", shape = "Ball", size = {0.8, 0.8, 0.8}, center = {-4, 2.35, -19.6}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Muelle"},
	{name = "Bita_5", shape = "Cylinder", size = {0.9, 0.7, 0.7}, center = {-4, 1.85, -24.8}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Muelle"},
	{name = "Bita_Tapa_5", shape = "Ball", size = {0.8, 0.8, 0.8}, center = {-4, 2.35, -24.8}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Muelle"},
	{name = "Bita_6", shape = "Cylinder", size = {0.9, 0.7, 0.7}, center = {-4, 1.85, -30}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Muelle"},
	{name = "Bita_Tapa_6", shape = "Ball", size = {0.8, 0.8, 0.8}, center = {-4, 2.35, -30}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Muelle"},
	{name = "Bita_7", shape = "Cylinder", size = {0.9, 0.7, 0.7}, center = {-4, 1.85, -35.2}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Muelle"},
	{name = "Bita_Tapa_7", shape = "Ball", size = {0.8, 0.8, 0.8}, center = {-4, 2.35, -35.2}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Muelle"},
	{name = "Cabeza_Tabla", shape = "Block", size = {14, 0.25, 1.3}, center = {0, 1.27, -36.9}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Muelle"},
	{name = "Cabeza_Tabla_2", shape = "Block", size = {14, 0.25, 1.3}, center = {0, 1.27, -38.25}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Muelle"},
	{name = "Cabeza_Tabla_3", shape = "Block", size = {14, 0.25, 1.3}, center = {0, 1.27, -39.6}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Muelle"},
	{name = "Cabeza_Tabla_4", shape = "Block", size = {14, 0.25, 1.3}, center = {0, 1.27, -40.95}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Muelle"},
	{name = "Cabeza_Tabla_5", shape = "Block", size = {14, 0.25, 1.3}, center = {0, 1.27, -42.3}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Muelle"},
	{name = "Cabeza_Tabla_6", shape = "Block", size = {14, 0.25, 1.3}, center = {0, 1.27, -43.65}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Muelle"},
	{name = "Cabeza_Tabla_7", shape = "Block", size = {14, 0.25, 1.3}, center = {0, 1.27, -45}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Muelle"},
	{name = "Cabeza_Tabla_8", shape = "Block", size = {14, 0.25, 1.3}, center = {0, 1.27, -46.35}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Muelle"},
	{name = "Cabeza_Pilote", shape = "Cylinder", size = {6.4, 0.8, 0.8}, center = {-6.4, 0, -37.5}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Muelle"},
	{name = "Cabeza_Pilote_2", shape = "Cylinder", size = {6.4, 0.8, 0.8}, center = {-6.4, 0, -41.7}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Muelle"},
	{name = "Cabeza_Pilote_3", shape = "Cylinder", size = {6.4, 0.8, 0.8}, center = {-6.4, 0, -45.9}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Muelle"},
	{name = "Cabeza_Pilote_4", shape = "Cylinder", size = {6.4, 0.8, 0.8}, center = {6.4, 0, -37.5}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Muelle"},
	{name = "Cabeza_Pilote_5", shape = "Cylinder", size = {6.4, 0.8, 0.8}, center = {6.4, 0, -41.7}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Muelle"},
	{name = "Cabeza_Pilote_6", shape = "Cylinder", size = {6.4, 0.8, 0.8}, center = {6.4, 0, -45.9}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Muelle"},
	{name = "Diapason_Base", shape = "Cylinder", size = {0.9, 3.4, 3.4}, center = {0, 1.85, -42}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Diapason"},
	{name = "Diapason_Base_Aro", shape = "Cylinder", size = {0.25, 3.6, 3.6}, center = {0, 2.35, -42}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Diapason"},
	{name = "Diapason_Mango", shape = "Cylinder", size = {3.4, 0.9, 0.9}, center = {0, 4.1, -42}, rot = {0, 0, 90}, color = "#B7B0A6", material = "Metal", grupo = "Diapason"},
	{name = "Diapason_Nudo", shape = "Ball", size = {1.5, 1.5, 1.5}, center = {0, 5.9, -42}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Diapason"},
	{name = "Diapason_Rama", shape = "Cylinder", size = {7.4, 0.8, 0.8}, center = {-1.45, 9.5, -42}, rot = {0, 0, 80}, color = "#B7B0A6", material = "Metal", grupo = "Diapason"},
	{name = "Diapason_Punta", shape = "Ball", size = {1, 1, 1}, center = {-2.7, 13.1, -42}, rot = {0, 0, 0}, color = "#CDAE72", material = "Metal", grupo = "Diapason"},
	{name = "Diapason_Rama_2", shape = "Cylinder", size = {7.4, 0.8, 0.8}, center = {1.45, 9.5, -42}, rot = {0, 0, 100}, color = "#B7B0A6", material = "Metal", grupo = "Diapason"},
	{name = "Diapason_Punta_2", shape = "Ball", size = {1, 1, 1}, center = {2.7, 13.1, -42}, rot = {0, 0, 0}, color = "#CDAE72", material = "Metal", grupo = "Diapason"},
	{name = "Anillo_Vibracion", shape = "Cylinder", size = {0.12, 5, 5}, center = {0, 9.9, -42}, rot = {0, 0, 90}, color = "#F4D277", material = "Neon", grupo = "Diapason", transparency = 0.55, rol = "anillo", oculto = true},
	{name = "Anillo_Vibracion_2", shape = "Cylinder", size = {0.12, 7.6, 7.6}, center = {0, 11.4, -42}, rot = {0, 0, 90}, color = "#F4D277", material = "Neon", grupo = "Diapason", transparency = 0.55, rol = "anillo", oculto = true},
	{name = "Anillo_Vibracion_3", shape = "Cylinder", size = {0.12, 10.2, 10.2}, center = {0, 12.9, -42}, rot = {0, 0, 90}, color = "#F4D277", material = "Neon", grupo = "Diapason", transparency = 0.55, rol = "anillo", oculto = true},
	{name = "Anillo_Vibracion_4", shape = "Cylinder", size = {0.12, 12.8, 12.8}, center = {0, 14.4, -42}, rot = {0, 0, 90}, color = "#F4D277", material = "Neon", grupo = "Diapason", transparency = 0.55, rol = "anillo", oculto = true},
	{name = "Farolillo_Mastil", shape = "Cylinder", size = {3.4, 0.25, 0.25}, center = {4.75, 3.1, -5.5}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Farolillos"},
	{name = "Farolillo_Brazo", shape = "Block", size = {0.2, 0.2, 1.1}, center = {4.2, 4.7, -5.5}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Farolillos"},
	{name = "Farolillo_Cuerpo", shape = "Cylinder", size = {1, 0.8, 0.8}, center = {3.7, 4.4, -5.5}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Farolillos", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 1, rango = 18, desde = 1}, n = 1, lista = "boyas", est = {c = {"#6F6962", "#FFE2A8"}, m = {"Fabric", "Neon"}}},
	{name = "Farolillo_Tapa", shape = "Cylinder", size = {0.2, 1, 1}, center = {3.7, 5, -5.5}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Farolillos"},
	{name = "Farolillo_Base", shape = "Cylinder", size = {0.2, 1, 1}, center = {3.7, 3.8, -5.5}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Farolillos"},
	{name = "Farolillo_Mastil_2", shape = "Cylinder", size = {3.4, 0.25, 0.25}, center = {4.75, 3.1, -12.5}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Farolillos"},
	{name = "Farolillo_Brazo_2", shape = "Block", size = {0.2, 0.2, 1.1}, center = {4.2, 4.7, -12.5}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Farolillos"},
	{name = "Farolillo_Cuerpo_2", shape = "Cylinder", size = {1, 0.8, 0.8}, center = {3.7, 4.4, -12.5}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Farolillos", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 1, rango = 18, desde = 1}, n = 2, lista = "boyas", est = {c = {"#6F6962", "#FFE2A8"}, m = {"Fabric", "Neon"}}},
	{name = "Farolillo_Tapa_2", shape = "Cylinder", size = {0.2, 1, 1}, center = {3.7, 5, -12.5}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Farolillos"},
	{name = "Farolillo_Base_2", shape = "Cylinder", size = {0.2, 1, 1}, center = {3.7, 3.8, -12.5}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Farolillos"},
	{name = "Farolillo_Mastil_3", shape = "Cylinder", size = {3.4, 0.25, 0.25}, center = {4.75, 3.1, -19.5}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Farolillos"},
	{name = "Farolillo_Brazo_3", shape = "Block", size = {0.2, 0.2, 1.1}, center = {4.2, 4.7, -19.5}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Farolillos"},
	{name = "Farolillo_Cuerpo_3", shape = "Cylinder", size = {1, 0.8, 0.8}, center = {3.7, 4.4, -19.5}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Farolillos", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 1, rango = 18, desde = 1}, n = 3, lista = "boyas", est = {c = {"#6F6962", "#FFE2A8"}, m = {"Fabric", "Neon"}}},
	{name = "Farolillo_Tapa_3", shape = "Cylinder", size = {0.2, 1, 1}, center = {3.7, 5, -19.5}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Farolillos"},
	{name = "Farolillo_Base_3", shape = "Cylinder", size = {0.2, 1, 1}, center = {3.7, 3.8, -19.5}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Farolillos"},
	{name = "Farolillo_Mastil_4", shape = "Cylinder", size = {3.4, 0.25, 0.25}, center = {4.75, 3.1, -26.5}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Farolillos"},
	{name = "Farolillo_Brazo_4", shape = "Block", size = {0.2, 0.2, 1.1}, center = {4.2, 4.7, -26.5}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Farolillos"},
	{name = "Farolillo_Cuerpo_4", shape = "Cylinder", size = {1, 0.8, 0.8}, center = {3.7, 4.4, -26.5}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Farolillos", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 1, rango = 18, desde = 1}, n = 4, lista = "boyas", est = {c = {"#6F6962", "#FFE2A8"}, m = {"Fabric", "Neon"}}},
	{name = "Farolillo_Tapa_4", shape = "Cylinder", size = {0.2, 1, 1}, center = {3.7, 5, -26.5}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Farolillos"},
	{name = "Farolillo_Base_4", shape = "Cylinder", size = {0.2, 1, 1}, center = {3.7, 3.8, -26.5}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Farolillos"},
	{name = "Farolillo_Mastil_5", shape = "Cylinder", size = {3.4, 0.25, 0.25}, center = {4.75, 3.1, -33.5}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Farolillos"},
	{name = "Farolillo_Brazo_5", shape = "Block", size = {0.2, 0.2, 1.1}, center = {4.2, 4.7, -33.5}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Farolillos"},
	{name = "Farolillo_Cuerpo_5", shape = "Cylinder", size = {1, 0.8, 0.8}, center = {3.7, 4.4, -33.5}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Farolillos", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 1, rango = 18, desde = 1}, n = 5, lista = "boyas", est = {c = {"#6F6962", "#FFE2A8"}, m = {"Fabric", "Neon"}}},
	{name = "Farolillo_Tapa_5", shape = "Cylinder", size = {0.2, 1, 1}, center = {3.7, 5, -33.5}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Farolillos"},
	{name = "Farolillo_Base_5", shape = "Cylinder", size = {0.2, 1, 1}, center = {3.7, 3.8, -33.5}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Farolillos"},
	{name = "Casco_Quilla", shape = "Block", size = {3.3, 1, 1.02}, center = {-11.5, -0.7, -9.5}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Medio", shape = "Block", size = {5.16, 1, 1.02}, center = {-11.5, 0.3, -9.5}, rot = {0, 0, 0}, color = "#2F424C", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Alto", shape = "Block", size = {6, 1.2, 1.02}, center = {-11.5, 1.4, -9.5}, rot = {0, 0, 0}, color = "#3F5560", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Borda", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-14.4, 2.15, -9.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Borda_2", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-8.6, 2.15, -9.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Cubierta", shape = "Block", size = {5.4, 0.12, 1.02}, center = {-11.5, 2, -9.5}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Quilla_2", shape = "Block", size = {3.3, 1, 1.02}, center = {-11.5, -0.7, -10.5}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Medio_2", shape = "Block", size = {5.16, 1, 1.02}, center = {-11.5, 0.3, -10.5}, rot = {0, 0, 0}, color = "#2F424C", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Alto_2", shape = "Block", size = {6, 1.2, 1.02}, center = {-11.5, 1.4, -10.5}, rot = {0, 0, 0}, color = "#3F5560", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Borda_3", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-14.4, 2.15, -10.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Borda_4", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-8.6, 2.15, -10.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Cubierta_2", shape = "Block", size = {5.4, 0.12, 1.02}, center = {-11.5, 2, -10.5}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Quilla_3", shape = "Block", size = {3.3, 1, 1.02}, center = {-11.5, -0.7, -11.5}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Medio_3", shape = "Block", size = {5.16, 1, 1.02}, center = {-11.5, 0.3, -11.5}, rot = {0, 0, 0}, color = "#2F424C", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Alto_3", shape = "Block", size = {6, 1.2, 1.02}, center = {-11.5, 1.4, -11.5}, rot = {0, 0, 0}, color = "#3F5560", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Borda_5", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-14.4, 2.15, -11.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Borda_6", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-8.6, 2.15, -11.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Cubierta_3", shape = "Block", size = {5.4, 0.12, 1.02}, center = {-11.5, 2, -11.5}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Quilla_4", shape = "Block", size = {3.3, 1, 1.02}, center = {-11.5, -0.7, -12.5}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Medio_4", shape = "Block", size = {5.16, 1, 1.02}, center = {-11.5, 0.3, -12.5}, rot = {0, 0, 0}, color = "#2F424C", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Alto_4", shape = "Block", size = {6, 1.2, 1.02}, center = {-11.5, 1.4, -12.5}, rot = {0, 0, 0}, color = "#3F5560", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Borda_7", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-14.4, 2.15, -12.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Borda_8", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-8.6, 2.15, -12.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Cubierta_4", shape = "Block", size = {5.4, 0.12, 1.02}, center = {-11.5, 2, -12.5}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Quilla_5", shape = "Block", size = {3.3, 1, 1.02}, center = {-11.5, -0.7, -13.5}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Medio_5", shape = "Block", size = {5.16, 1, 1.02}, center = {-11.5, 0.3, -13.5}, rot = {0, 0, 0}, color = "#2F424C", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Alto_5", shape = "Block", size = {6, 1.2, 1.02}, center = {-11.5, 1.4, -13.5}, rot = {0, 0, 0}, color = "#3F5560", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Borda_9", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-14.4, 2.15, -13.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Borda_10", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-8.6, 2.15, -13.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Cubierta_5", shape = "Block", size = {5.4, 0.12, 1.02}, center = {-11.5, 2, -13.5}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Quilla_6", shape = "Block", size = {3.3, 1, 1.02}, center = {-11.5, -0.7, -14.5}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Medio_6", shape = "Block", size = {5.16, 1, 1.02}, center = {-11.5, 0.3, -14.5}, rot = {0, 0, 0}, color = "#2F424C", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Alto_6", shape = "Block", size = {6, 1.2, 1.02}, center = {-11.5, 1.4, -14.5}, rot = {0, 0, 0}, color = "#3F5560", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Borda_11", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-14.4, 2.15, -14.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Borda_12", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-8.6, 2.15, -14.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Cubierta_6", shape = "Block", size = {5.4, 0.12, 1.02}, center = {-11.5, 2, -14.5}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Quilla_7", shape = "Block", size = {3.3, 1, 1.02}, center = {-11.5, -0.7, -15.5}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Medio_7", shape = "Block", size = {5.16, 1, 1.02}, center = {-11.5, 0.3, -15.5}, rot = {0, 0, 0}, color = "#2F424C", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Alto_7", shape = "Block", size = {6, 1.2, 1.02}, center = {-11.5, 1.4, -15.5}, rot = {0, 0, 0}, color = "#3F5560", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Borda_13", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-14.4, 2.15, -15.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Borda_14", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-8.6, 2.15, -15.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Cubierta_7", shape = "Block", size = {5.4, 0.12, 1.02}, center = {-11.5, 2, -15.5}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Quilla_8", shape = "Block", size = {3.3, 1, 1.02}, center = {-11.5, -0.7, -16.5}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Medio_8", shape = "Block", size = {5.16, 1, 1.02}, center = {-11.5, 0.3, -16.5}, rot = {0, 0, 0}, color = "#2F424C", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Alto_8", shape = "Block", size = {6, 1.2, 1.02}, center = {-11.5, 1.4, -16.5}, rot = {0, 0, 0}, color = "#3F5560", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Borda_15", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-14.4, 2.15, -16.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Borda_16", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-8.6, 2.15, -16.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Cubierta_8", shape = "Block", size = {5.4, 0.12, 1.02}, center = {-11.5, 2, -16.5}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Quilla_9", shape = "Block", size = {3.3, 1, 1.02}, center = {-11.5, -0.7, -17.5}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Medio_9", shape = "Block", size = {5.16, 1, 1.02}, center = {-11.5, 0.3, -17.5}, rot = {0, 0, 0}, color = "#2F424C", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Alto_9", shape = "Block", size = {6, 1.2, 1.02}, center = {-11.5, 1.4, -17.5}, rot = {0, 0, 0}, color = "#3F5560", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Borda_17", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-14.4, 2.15, -17.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Borda_18", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-8.6, 2.15, -17.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Cubierta_9", shape = "Block", size = {5.4, 0.12, 1.02}, center = {-11.5, 2, -17.5}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Quilla_10", shape = "Block", size = {3.3, 1, 1.02}, center = {-11.5, -0.7, -18.5}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Medio_10", shape = "Block", size = {5.16, 1, 1.02}, center = {-11.5, 0.3, -18.5}, rot = {0, 0, 0}, color = "#2F424C", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Alto_10", shape = "Block", size = {6, 1.2, 1.02}, center = {-11.5, 1.4, -18.5}, rot = {0, 0, 0}, color = "#3F5560", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Borda_19", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-14.4, 2.15, -18.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Borda_20", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-8.6, 2.15, -18.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Cubierta_10", shape = "Block", size = {5.4, 0.12, 1.02}, center = {-11.5, 2, -18.5}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Quilla_11", shape = "Block", size = {3.3, 1, 1.02}, center = {-11.5, -0.7, -19.5}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Medio_11", shape = "Block", size = {5.16, 1, 1.02}, center = {-11.5, 0.3, -19.5}, rot = {0, 0, 0}, color = "#2F424C", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Alto_11", shape = "Block", size = {6, 1.2, 1.02}, center = {-11.5, 1.4, -19.5}, rot = {0, 0, 0}, color = "#3F5560", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Borda_21", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-14.4, 2.15, -19.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Borda_22", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-8.6, 2.15, -19.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Cubierta_11", shape = "Block", size = {5.4, 0.12, 1.02}, center = {-11.5, 2, -19.5}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Quilla_12", shape = "Block", size = {3.3, 1, 1.02}, center = {-11.5, -0.7, -20.5}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Medio_12", shape = "Block", size = {5.16, 1, 1.02}, center = {-11.5, 0.3, -20.5}, rot = {0, 0, 0}, color = "#2F424C", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Alto_12", shape = "Block", size = {6, 1.2, 1.02}, center = {-11.5, 1.4, -20.5}, rot = {0, 0, 0}, color = "#3F5560", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Borda_23", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-14.4, 2.15, -20.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Borda_24", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-8.6, 2.15, -20.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Cubierta_12", shape = "Block", size = {5.4, 0.12, 1.02}, center = {-11.5, 2, -20.5}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Quilla_13", shape = "Block", size = {3.3, 1, 1.02}, center = {-11.5, -0.7, -21.5}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Medio_13", shape = "Block", size = {5.16, 1, 1.02}, center = {-11.5, 0.3, -21.5}, rot = {0, 0, 0}, color = "#2F424C", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Alto_13", shape = "Block", size = {6, 1.2, 1.02}, center = {-11.5, 1.4, -21.5}, rot = {0, 0, 0}, color = "#3F5560", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Borda_25", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-14.4, 2.15, -21.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Borda_26", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-8.6, 2.15, -21.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Cubierta_13", shape = "Block", size = {5.4, 0.12, 1.02}, center = {-11.5, 2, -21.5}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Quilla_14", shape = "Block", size = {3.3, 1, 1.02}, center = {-11.5, -0.7, -22.5}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Medio_14", shape = "Block", size = {5.16, 1, 1.02}, center = {-11.5, 0.3, -22.5}, rot = {0, 0, 0}, color = "#2F424C", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Alto_14", shape = "Block", size = {6, 1.2, 1.02}, center = {-11.5, 1.4, -22.5}, rot = {0, 0, 0}, color = "#3F5560", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Borda_27", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-14.4, 2.15, -22.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Borda_28", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-8.6, 2.15, -22.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Cubierta_14", shape = "Block", size = {5.4, 0.12, 1.02}, center = {-11.5, 2, -22.5}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Quilla_15", shape = "Block", size = {3.191, 1, 1.02}, center = {-11.5, -0.7, -23.5}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Medio_15", shape = "Block", size = {4.99, 1, 1.02}, center = {-11.5, 0.3, -23.5}, rot = {0, 0, 0}, color = "#2F424C", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Alto_15", shape = "Block", size = {5.802, 1.2, 1.02}, center = {-11.5, 1.4, -23.5}, rot = {0, 0, 0}, color = "#3F5560", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Borda_29", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-14.301, 2.15, -23.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Borda_30", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-8.699, 2.15, -23.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Cubierta_15", shape = "Block", size = {5.202, 0.12, 1.02}, center = {-11.5, 2, -23.5}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Quilla_16", shape = "Block", size = {2.954, 1, 1.02}, center = {-11.5, -0.7, -24.5}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Medio_16", shape = "Block", size = {4.618, 1, 1.02}, center = {-11.5, 0.3, -24.5}, rot = {0, 0, 0}, color = "#2F424C", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Alto_16", shape = "Block", size = {5.37, 1.2, 1.02}, center = {-11.5, 1.4, -24.5}, rot = {0, 0, 0}, color = "#3F5560", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Borda_31", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-14.085, 2.15, -24.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Borda_32", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-8.915, 2.15, -24.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Cubierta_16", shape = "Block", size = {4.77, 0.12, 1.02}, center = {-11.5, 2, -24.5}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Quilla_17", shape = "Block", size = {2.64, 1, 1.02}, center = {-11.5, -0.7, -25.5}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Medio_17", shape = "Block", size = {4.128, 1, 1.02}, center = {-11.5, 0.3, -25.5}, rot = {0, 0, 0}, color = "#2F424C", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Alto_17", shape = "Block", size = {4.799, 1.2, 1.02}, center = {-11.5, 1.4, -25.5}, rot = {0, 0, 0}, color = "#3F5560", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Borda_33", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-13.8, 2.15, -25.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Borda_34", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-9.2, 2.15, -25.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Cubierta_17", shape = "Block", size = {4.199, 0.12, 1.02}, center = {-11.5, 2, -25.5}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Quilla_18", shape = "Block", size = {2.265, 1, 1.02}, center = {-11.5, -0.7, -26.5}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Medio_18", shape = "Block", size = {3.541, 1, 1.02}, center = {-11.5, 0.3, -26.5}, rot = {0, 0, 0}, color = "#2F424C", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Alto_18", shape = "Block", size = {4.118, 1.2, 1.02}, center = {-11.5, 1.4, -26.5}, rot = {0, 0, 0}, color = "#3F5560", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Borda_35", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-13.459, 2.15, -26.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Borda_36", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-9.541, 2.15, -26.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Cubierta_18", shape = "Block", size = {3.518, 0.12, 1.02}, center = {-11.5, 2, -26.5}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Quilla_19", shape = "Block", size = {1.837, 1, 1.02}, center = {-11.5, -0.7, -27.5}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Medio_19", shape = "Block", size = {2.873, 1, 1.02}, center = {-11.5, 0.3, -27.5}, rot = {0, 0, 0}, color = "#2F424C", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Alto_19", shape = "Block", size = {3.341, 1.2, 1.02}, center = {-11.5, 1.4, -27.5}, rot = {0, 0, 0}, color = "#3F5560", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Borda_37", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-13.07, 2.15, -27.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Borda_38", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-9.93, 2.15, -27.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Cubierta_19", shape = "Block", size = {2.741, 0.12, 1.02}, center = {-11.5, 2, -27.5}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Quilla_20", shape = "Block", size = {1.363, 1, 1.02}, center = {-11.5, -0.7, -28.5}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Medio_20", shape = "Block", size = {2.132, 1, 1.02}, center = {-11.5, 0.3, -28.5}, rot = {0, 0, 0}, color = "#2F424C", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Alto_20", shape = "Block", size = {2.479, 1.2, 1.02}, center = {-11.5, 1.4, -28.5}, rot = {0, 0, 0}, color = "#3F5560", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Borda_39", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-12.639, 2.15, -28.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Borda_40", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-10.361, 2.15, -28.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Cubierta_20", shape = "Block", size = {1.879, 0.12, 1.02}, center = {-11.5, 2, -28.5}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Quilla_21", shape = "Block", size = {0.847, 1, 1.02}, center = {-11.5, -0.7, -29.5}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Medio_21", shape = "Block", size = {1.324, 1, 1.02}, center = {-11.5, 0.3, -29.5}, rot = {0, 0, 0}, color = "#2F424C", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Alto_21", shape = "Block", size = {1.54, 1.2, 1.02}, center = {-11.5, 1.4, -29.5}, rot = {0, 0, 0}, color = "#3F5560", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Borda_41", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-12.17, 2.15, -29.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Borda_42", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-10.83, 2.15, -29.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Cubierta_21", shape = "Block", size = {0.94, 0.12, 1.02}, center = {-11.5, 2, -29.5}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Quilla_22", shape = "Block", size = {0.292, 1, 1.02}, center = {-11.5, -0.7, -30.5}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Medio_22", shape = "Block", size = {0.456, 1, 1.02}, center = {-11.5, 0.3, -30.5}, rot = {0, 0, 0}, color = "#2F424C", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Casco_Alto_22", shape = "Block", size = {0.53, 1.2, 1.02}, center = {-11.5, 1.4, -30.5}, rot = {0, 0, 0}, color = "#3F5560", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Borda_43", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-11.665, 2.15, -30.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Borda_44", shape = "Block", size = {0.35, 0.3, 1.02}, center = {-11.335, 2.15, -30.5}, rot = {0, 0, 0}, color = "#8E7447", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Cubierta_22", shape = "Block", size = {-0.07, 0.12, 1.02}, center = {-11.5, 2, -30.5}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Friso_Crema", shape = "Block", size = {6.1, 0.18, 0.2}, center = {-11.5, 1.9, -8.9}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Espejo_Popa", shape = "Block", size = {6, 2.6, 0.3}, center = {-11.5, 1, -8.65}, rot = {0, 0, 0}, color = "#3F5560", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Corchea_Cabeza", shape = "Ball", size = {1, 1, 1}, center = {-12.2, 0.6, -8.45}, rot = {0, 0, 0}, color = "#E9DFC8", material = "SmoothPlastic", grupo = "Barca", mueve = "barca"},
	{name = "Corchea_Asta", shape = "Block", size = {0.14, 1.9, 0.14}, center = {-11.78, 1.4, -8.45}, rot = {0, 0, 0}, color = "#E9DFC8", material = "SmoothPlastic", grupo = "Barca", mueve = "barca"},
	{name = "Corchea_Bandera", shape = "Block", size = {0.8, 0.22, 0.14}, center = {-11.4, 2.2, -8.45}, rot = {0, 0, -25}, color = "#E9DFC8", material = "SmoothPlastic", grupo = "Barca", mueve = "barca"},
	{name = "Camarote", shape = "Block", size = {4.6, 2.4, 4.4}, center = {-11.5, 3.3, -12}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Camarote_Techo", shape = "Block", size = {5.2, 0.3, 5}, center = {-11.5, 4.65, -12}, rot = {0, 0, 0}, color = "#2F424C", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Camarote_Ventana", shape = "Block", size = {1, 0.9, 0.12}, center = {-12.5, 3.5, -14.25}, rot = {0, 0, 0}, color = "#6F6962", material = "Glass", grupo = "Barca", mueve = "barca", est = {c = {"#6F6962", "#6F6962", "#8AA8B0", "#FFD9A0", "#FFD9A0", "#FFE2A8"}, m = {"Glass", "Glass", "Glass", "Neon", "Neon", "Neon"}}},
	{name = "Camarote_Ventana_2", shape = "Block", size = {1, 0.9, 0.12}, center = {-10.5, 3.5, -14.25}, rot = {0, 0, 0}, color = "#6F6962", material = "Glass", grupo = "Barca", mueve = "barca", est = {c = {"#6F6962", "#6F6962", "#8AA8B0", "#FFD9A0", "#FFD9A0", "#FFE2A8"}, m = {"Glass", "Glass", "Glass", "Neon", "Neon", "Neon"}}},
	{name = "Timon_Aro", shape = "Cylinder", size = {0.2, 2, 2}, center = {-11.5, 3.2, -15.2}, rot = {0, 90, 0}, color = "#4E3424", material = "Wood", grupo = "Barca", rol = "timon", mueve = "barca"},
	{name = "Timon_Radio", shape = "Block", size = {0.14, 0.14, 2.6}, center = {-11.5, 3.2, -15.2}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Barca", rol = "timon", mueve = "barca"},
	{name = "Timon_Radio_2", shape = "Block", size = {0.14, 0.14, 2.6}, center = {-11.5, 3.2, -15.2}, rot = {22.5, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Barca", rol = "timon", mueve = "barca"},
	{name = "Timon_Radio_3", shape = "Block", size = {0.14, 0.14, 2.6}, center = {-11.5, 3.2, -15.2}, rot = {45, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Barca", rol = "timon", mueve = "barca"},
	{name = "Timon_Radio_4", shape = "Block", size = {0.14, 0.14, 2.6}, center = {-11.5, 3.2, -15.2}, rot = {67.5, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Barca", rol = "timon", mueve = "barca"},
	{name = "Timon_Radio_5", shape = "Block", size = {0.14, 0.14, 2.6}, center = {-11.5, 3.2, -15.2}, rot = {90, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Barca", rol = "timon", mueve = "barca"},
	{name = "Timon_Radio_6", shape = "Block", size = {0.14, 0.14, 2.6}, center = {-11.5, 3.2, -15.2}, rot = {112.5, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Barca", rol = "timon", mueve = "barca"},
	{name = "Timon_Radio_7", shape = "Block", size = {0.14, 0.14, 2.6}, center = {-11.5, 3.2, -15.2}, rot = {135, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Barca", rol = "timon", mueve = "barca"},
	{name = "Timon_Radio_8", shape = "Block", size = {0.14, 0.14, 2.6}, center = {-11.5, 3.2, -15.2}, rot = {157.5, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Barca", rol = "timon", mueve = "barca"},
	{name = "Timon_Pie", shape = "Cylinder", size = {1.2, 0.3, 0.3}, center = {-11.5, 2.6, -15.2}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Mastil", shape = "Cylinder", size = {15, 0.55, 0.55}, center = {-11.5, 9.5, -20}, rot = {0, 0, 90}, color = "#4E3424", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Botavara", shape = "Cylinder", size = {8.4, 0.34, 0.34}, center = {-11.5, 5, -15.6}, rot = {90, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Vela_Recogida", shape = "Cylinder", size = {7.8, 0.8, 0.8}, center = {-11.5, 5.55, -15.6}, rot = {90, 0, 0}, color = "#E3D3B0", material = "Fabric", grupo = "Barca", hasta = 2, mueve = "barca"},
	{name = "Vela", shape = "Block", size = {0.1, 0.96, 8}, center = {-11.5, 5.3, -15.6}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Vela_2", shape = "Block", size = {0.1, 0.96, 7.259}, center = {-11.5, 6.25, -15.97}, rot = {0, 0, 0}, color = "#E3D3B0", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Vela_3", shape = "Block", size = {0.1, 0.96, 6.519}, center = {-11.5, 7.2, -16.341}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Vela_4", shape = "Block", size = {0.1, 0.96, 5.778}, center = {-11.5, 8.15, -16.711}, rot = {0, 0, 0}, color = "#E3D3B0", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Vela_5", shape = "Block", size = {0.1, 0.96, 5.037}, center = {-11.5, 9.1, -17.081}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Vela_6", shape = "Block", size = {0.1, 0.96, 4.296}, center = {-11.5, 10.05, -17.452}, rot = {0, 0, 0}, color = "#E3D3B0", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Vela_7", shape = "Block", size = {0.1, 0.96, 3.556}, center = {-11.5, 11, -17.822}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Vela_8", shape = "Block", size = {0.1, 0.96, 2.815}, center = {-11.5, 11.95, -18.193}, rot = {0, 0, 0}, color = "#E3D3B0", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Vela_9", shape = "Block", size = {0.1, 0.96, 2.074}, center = {-11.5, 12.9, -18.563}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Vela_10", shape = "Block", size = {0.1, 0.96, 1.333}, center = {-11.5, 13.85, -18.933}, rot = {0, 0, 0}, color = "#E3D3B0", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Vela_Corchea_Cabeza", shape = "Ball", size = {1.5, 1.5, 1.5}, center = {-11.38, 7.2, -16.8}, rot = {0, 0, 0}, color = "#3F5560", material = "SmoothPlastic", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Vela_Corchea_Asta", shape = "Block", size = {2.6, 0.2, 0.2}, center = {-11.38, 8.7, -16.1}, rot = {0, 0, 90}, color = "#3F5560", material = "SmoothPlastic", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Mastil_Remate", shape = "Ball", size = {0.8, 0.8, 0.8}, center = {-11.5, 17.3, -20}, rot = {0, 0, 0}, color = "#CDAE72", material = "Metal", grupo = "Barca", mueve = "barca"},
	{name = "Gallardete", shape = "Block", size = {0.1, 0.7, 2.4}, center = {-11.5, 16.4, -21.4}, rot = {0, 0, 0}, color = "#C6563A", material = "Fabric", grupo = "Barca", mueve = "barca"},
	{name = "Bauprés", shape = "Cylinder", size = {5, 0.4, 0.4}, center = {-11.5, 2.8, -32.5}, rot = {90, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Mascaron_Cabeza", shape = "Ball", size = {0.8, 0.8, 0.8}, center = {-11.8, 2.4, -34.6}, rot = {0, 0, 0}, color = "#E9DFC8", material = "SmoothPlastic", grupo = "Barca", mueve = "barca"},
	{name = "Mascaron_Asta", shape = "Block", size = {0.12, 1.4, 0.12}, center = {-11.55, 2.9, -34.6}, rot = {0, 0, 0}, color = "#E9DFC8", material = "SmoothPlastic", grupo = "Barca", mueve = "barca"},
	{name = "Fanal_Popa", shape = "Cylinder", size = {0.9, 0.7, 0.7}, center = {-9.1, 4.2, -9.6}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Barca", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 1, rango = 16, desde = 3}, mueve = "barca", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#FFE2A8", "#FFE2A8", "#F4D277"}, m = {"Fabric", "Fabric", "Fabric", "Neon", "Neon", "Neon"}}},
	{name = "Banderin", shape = "Block", size = {0.1, 0.55, 0.45}, center = {-11.5, 4.96, -10.417}, rot = {0, 0, 0}, color = "#F4B183", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Banderin_2", shape = "Block", size = {0.1, 0.55, 0.45}, center = {-11.5, 5.691, -11.25}, rot = {0, 0, 0}, color = "#F2D15A", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Banderin_3", shape = "Block", size = {0.1, 0.55, 0.45}, center = {-11.5, 6.453, -12.083}, rot = {0, 0, 0}, color = "#E5754A", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Banderin_4", shape = "Block", size = {0.1, 0.55, 0.45}, center = {-11.5, 7.265, -12.917}, rot = {0, 0, 0}, color = "#5B6CC0", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Banderin_5", shape = "Block", size = {0.1, 0.55, 0.45}, center = {-11.5, 8.141, -13.75}, rot = {0, 0, 0}, color = "#6FD3B5", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Banderin_6", shape = "Block", size = {0.1, 0.55, 0.45}, center = {-11.5, 9.094, -14.583}, rot = {0, 0, 0}, color = "#F4B183", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Banderin_7", shape = "Block", size = {0.1, 0.55, 0.45}, center = {-11.5, 10.127, -15.417}, rot = {0, 0, 0}, color = "#F2D15A", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Banderin_8", shape = "Block", size = {0.1, 0.55, 0.45}, center = {-11.5, 11.241, -16.25}, rot = {0, 0, 0}, color = "#E5754A", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Banderin_9", shape = "Block", size = {0.1, 0.55, 0.45}, center = {-11.5, 12.431, -17.083}, rot = {0, 0, 0}, color = "#5B6CC0", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Banderin_10", shape = "Block", size = {0.1, 0.55, 0.45}, center = {-11.5, 13.686, -17.917}, rot = {0, 0, 0}, color = "#6FD3B5", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Banderin_11", shape = "Block", size = {0.1, 0.55, 0.45}, center = {-11.5, 14.991, -18.75}, rot = {0, 0, 0}, color = "#F4B183", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Banderin_12", shape = "Block", size = {0.1, 0.55, 0.45}, center = {-11.5, 16.327, -19.583}, rot = {0, 0, 0}, color = "#F2D15A", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Banderin_13", shape = "Block", size = {0.1, 0.55, 0.45}, center = {-11.5, 16.273, -20.375}, rot = {0, 0, 0}, color = "#E5754A", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Banderin_14", shape = "Block", size = {0.1, 0.55, 0.45}, center = {-11.5, 14.828, -21.125}, rot = {0, 0, 0}, color = "#5B6CC0", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Banderin_15", shape = "Block", size = {0.1, 0.55, 0.45}, center = {-11.5, 13.415, -21.875}, rot = {0, 0, 0}, color = "#6FD3B5", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Banderin_16", shape = "Block", size = {0.1, 0.55, 0.45}, center = {-11.5, 12.052, -22.625}, rot = {0, 0, 0}, color = "#F4B183", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Banderin_17", shape = "Block", size = {0.1, 0.55, 0.45}, center = {-11.5, 10.754, -23.375}, rot = {0, 0, 0}, color = "#F2D15A", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Banderin_18", shape = "Block", size = {0.1, 0.55, 0.45}, center = {-11.5, 9.531, -24.125}, rot = {0, 0, 0}, color = "#E5754A", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Banderin_19", shape = "Block", size = {0.1, 0.55, 0.45}, center = {-11.5, 8.389, -24.875}, rot = {0, 0, 0}, color = "#5B6CC0", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Banderin_20", shape = "Block", size = {0.1, 0.55, 0.45}, center = {-11.5, 7.329, -25.625}, rot = {0, 0, 0}, color = "#6FD3B5", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Banderin_21", shape = "Block", size = {0.1, 0.55, 0.45}, center = {-11.5, 6.344, -26.375}, rot = {0, 0, 0}, color = "#F4B183", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Banderin_22", shape = "Block", size = {0.1, 0.55, 0.45}, center = {-11.5, 5.424, -27.125}, rot = {0, 0, 0}, color = "#F2D15A", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Banderin_23", shape = "Block", size = {0.1, 0.55, 0.45}, center = {-11.5, 4.553, -27.875}, rot = {0, 0, 0}, color = "#E5754A", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Banderin_24", shape = "Block", size = {0.1, 0.55, 0.45}, center = {-11.5, 3.714, -28.625}, rot = {0, 0, 0}, color = "#5B6CC0", material = "Fabric", grupo = "Barca", desde = 3, mueve = "barca"},
	{name = "Caja_Cubierta", shape = "Block", size = {1.3, 1.1, 1.3}, center = {-13.1, 2.65, -23.5}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Caja_Cubierta_2", shape = "Block", size = {1.3, 1.1, 1.3}, center = {-9.9, 2.65, -24.5}, rot = {0, 20, 0}, color = "#8A6342", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Caja_Cubierta_3", shape = "Block", size = {1.3, 1.1, 1.3}, center = {-12.7, 2.65, -28.5}, rot = {0, 40, 0}, color = "#8A6342", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Barril_Cubierta", shape = "Cylinder", size = {1.5, 1.2, 1.2}, center = {-10, 2.65, -27.5}, rot = {0, 0, 90}, color = "#674630", material = "Wood", grupo = "Barca", mueve = "barca"},
	{name = "Cabana_Cuerpo", shape = "Block", size = {9, 4.2, 7}, center = {-13, 3.3, 8}, rot = {0, 0, 0}, color = "#3F5560", material = "Wood", grupo = "Cabana"},
	{name = "Cabana_Zocalo", shape = "Block", size = {9.4, 0.6, 7.4}, center = {-13, 1.5, 8}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Cabana"},
	{name = "Cabana_Techo", shape = "Block", size = {10.4, 0.35, 4.6}, center = {-13, 6, 6.15}, rot = {30, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Cabana"},
	{name = "Cabana_Techo_2", shape = "Block", size = {10.4, 0.35, 4.6}, center = {-13, 6, 9.85}, rot = {-30, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Cabana"},
	{name = "Cabana_Cumbrera", shape = "Block", size = {10.6, 0.3, 0.4}, center = {-13, 6.9, 8}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Cabana"},
	{name = "Cabana_Puerta", shape = "Block", size = {1.8, 3, 0.2}, center = {-11, 2.9, 11.55}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Cabana"},
	{name = "Cabana_Pomo", shape = "Ball", size = {0.22, 0.22, 0.22}, center = {-10.4, 2.9, 11.7}, rot = {0, 0, 0}, color = "#CDAE72", material = "Metal", grupo = "Cabana"},
	{name = "Cabana_Ventana", shape = "Block", size = {1.8, 1.4, 0.2}, center = {-15.2, 3.5, 11.55}, rot = {0, 0, 0}, color = "#6F6962", material = "Glass", grupo = "Cabana", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 0.9, rango = 14, desde = 3}, est = {c = {"#6F6962", "#6F6962", "#8AA8B0", "#FFD9A0", "#FFD9A0", "#FFE2A8"}, m = {"Glass", "Glass", "Glass", "Neon", "Neon", "Neon"}}},
	{name = "Cabana_Marco_V", shape = "Block", size = {2.2, 0.2, 0.25}, center = {-15.2, 3.5, 11.65}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Cabana"},
	{name = "Cartel_Poste", shape = "Cylinder", size = {3.8, 0.3, 0.3}, center = {-7.6, 3.1, 11.2}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Cabana"},
	{name = "Cartel_Tabla", shape = "Block", size = {2.6, 2, 0.2}, center = {-7.6, 4.6, 11.2}, rot = {0, 0, 0}, color = "#2F424C", material = "Wood", grupo = "Cabana"},
	{name = "Cartel_Mango", shape = "Block", size = {0.18, 1, 0.1}, center = {-7.6, 4.2, 11.35}, rot = {0, 0, 0}, color = "#B7B0A6", material = "Metal", grupo = "Cabana"},
	{name = "Cartel_Rama", shape = "Block", size = {0.18, 1, 0.1}, center = {-7.92, 4.95, 11.35}, rot = {0, 0, 12}, color = "#B7B0A6", material = "Metal", grupo = "Cabana"},
	{name = "Cartel_Rama_2", shape = "Block", size = {0.18, 1, 0.1}, center = {-7.28, 4.95, 11.35}, rot = {0, 0, -12}, color = "#B7B0A6", material = "Metal", grupo = "Cabana"},
	{name = "Caja", shape = "Block", size = {1.5, 1.4, 1.5}, center = {6, 1.9, 6}, rot = {0, 10, 0}, color = "#A87B4F", material = "Wood", grupo = "Orilla"},
	{name = "Caja_Fleje", shape = "Block", size = {1.56, 0.14, 1.56}, center = {6, 1.9, 6}, rot = {0, 10, 0}, color = "#3A3532", material = "Metal", grupo = "Orilla"},
	{name = "Caja_2", shape = "Block", size = {1.5, 1.4, 1.5}, center = {7.6, 1.9, 5.4}, rot = {0, -8, 0}, color = "#8A6342", material = "Wood", grupo = "Orilla"},
	{name = "Caja_Fleje_2", shape = "Block", size = {1.56, 0.14, 1.56}, center = {7.6, 1.9, 5.4}, rot = {0, -8, 0}, color = "#3A3532", material = "Metal", grupo = "Orilla"},
	{name = "Caja_3", shape = "Block", size = {1.5, 1.4, 1.5}, center = {6.4, 1.9, 8}, rot = {0, 24, 0}, color = "#A87B4F", material = "Wood", grupo = "Orilla"},
	{name = "Caja_Fleje_3", shape = "Block", size = {1.56, 0.14, 1.56}, center = {6.4, 1.9, 8}, rot = {0, 24, 0}, color = "#3A3532", material = "Metal", grupo = "Orilla"},
	{name = "Caja_4", shape = "Block", size = {1.5, 1.4, 1.5}, center = {-4, 1.9, 11}, rot = {0, 4, 0}, color = "#8A6342", material = "Wood", grupo = "Orilla"},
	{name = "Caja_Fleje_4", shape = "Block", size = {1.56, 0.14, 1.56}, center = {-4, 1.9, 11}, rot = {0, 4, 0}, color = "#3A3532", material = "Metal", grupo = "Orilla"},
	{name = "Caja_Alta", shape = "Block", size = {1.3, 1.2, 1.3}, center = {6.6, 3.2, 5.6}, rot = {0, 40, 0}, color = "#A87B4F", material = "Wood", grupo = "Orilla"},
	{name = "Barril", shape = "Cylinder", size = {1.5, 1.2, 1.2}, center = {9.5, 1.95, 2.5}, rot = {0, 0, 90}, color = "#674630", material = "Wood", grupo = "Orilla"},
	{name = "Barril_Aro", shape = "Cylinder", size = {0.1, 1.25, 1.25}, center = {9.5, 1.5, 2.5}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Orilla"},
	{name = "Barril_Aro_2", shape = "Cylinder", size = {0.1, 1.25, 1.25}, center = {9.5, 2.4, 2.5}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Orilla"},
	{name = "Barril_2", shape = "Cylinder", size = {1.5, 1.2, 1.2}, center = {10.9, 1.95, 3.4}, rot = {0, 0, 90}, color = "#674630", material = "Wood", grupo = "Orilla"},
	{name = "Barril_Aro_3", shape = "Cylinder", size = {0.1, 1.25, 1.25}, center = {10.9, 1.5, 3.4}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Orilla"},
	{name = "Barril_Aro_4", shape = "Cylinder", size = {0.1, 1.25, 1.25}, center = {10.9, 2.4, 3.4}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Orilla"},
	{name = "Barril_3", shape = "Cylinder", size = {1.5, 1.2, 1.2}, center = {9.8, 1.95, 4.6}, rot = {0, 0, 90}, color = "#674630", material = "Wood", grupo = "Orilla"},
	{name = "Barril_Aro_5", shape = "Cylinder", size = {0.1, 1.25, 1.25}, center = {9.8, 1.5, 4.6}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Orilla"},
	{name = "Barril_Aro_6", shape = "Cylinder", size = {0.1, 1.25, 1.25}, center = {9.8, 2.4, 4.6}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Orilla"},
	{name = "Barril_4", shape = "Cylinder", size = {1.5, 1.2, 1.2}, center = {-4.2, 1.95, 6.2}, rot = {0, 0, 90}, color = "#674630", material = "Wood", grupo = "Orilla"},
	{name = "Barril_Aro_7", shape = "Cylinder", size = {0.1, 1.25, 1.25}, center = {-4.2, 1.5, 6.2}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Orilla"},
	{name = "Barril_Aro_8", shape = "Cylinder", size = {0.1, 1.25, 1.25}, center = {-4.2, 2.4, 6.2}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Orilla"},
	{name = "Barril_5", shape = "Cylinder", size = {1.5, 1.2, 1.2}, center = {-5.4, 1.95, 7}, rot = {0, 0, 90}, color = "#674630", material = "Wood", grupo = "Orilla"},
	{name = "Barril_Aro_9", shape = "Cylinder", size = {0.1, 1.25, 1.25}, center = {-5.4, 1.5, 7}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Orilla"},
	{name = "Barril_Aro_10", shape = "Cylinder", size = {0.1, 1.25, 1.25}, center = {-5.4, 2.4, 7}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Orilla"},
	{name = "Red_Hilo", shape = "Block", size = {5.6, 0.06, 0.08}, center = {8.2, 1.25, 9.6}, rot = {0, 18, 0}, color = "#6F6962", material = "Fabric", grupo = "Orilla"},
	{name = "Red_Hilo_2", shape = "Block", size = {5.6, 0.06, 0.08}, center = {8.2, 1.25, 10.2}, rot = {0, 18, 0}, color = "#6F6962", material = "Fabric", grupo = "Orilla"},
	{name = "Red_Hilo_3", shape = "Block", size = {5.6, 0.06, 0.08}, center = {8.2, 1.25, 10.8}, rot = {0, 18, 0}, color = "#6F6962", material = "Fabric", grupo = "Orilla"},
	{name = "Red_Hilo_4", shape = "Block", size = {5.6, 0.06, 0.08}, center = {8.2, 1.25, 11.4}, rot = {0, 18, 0}, color = "#6F6962", material = "Fabric", grupo = "Orilla"},
	{name = "Red_Hilo_5", shape = "Block", size = {5.6, 0.06, 0.08}, center = {8.2, 1.25, 12}, rot = {0, 18, 0}, color = "#6F6962", material = "Fabric", grupo = "Orilla"},
	{name = "Red_Hilo_6", shape = "Block", size = {5.6, 0.06, 0.08}, center = {8.2, 1.25, 12.6}, rot = {0, 18, 0}, color = "#6F6962", material = "Fabric", grupo = "Orilla"},
	{name = "Red_Hilo_7", shape = "Block", size = {5.6, 0.06, 0.08}, center = {8.2, 1.25, 13.2}, rot = {0, 18, 0}, color = "#6F6962", material = "Fabric", grupo = "Orilla"},
	{name = "Red_Hilo_8", shape = "Block", size = {0.08, 0.06, 4.4}, center = {5.6, 1.25, 11.2}, rot = {0, 18, 0}, color = "#6F6962", material = "Fabric", grupo = "Orilla"},
	{name = "Red_Hilo_9", shape = "Block", size = {0.08, 0.06, 4.4}, center = {6.3, 1.25, 11.2}, rot = {0, 18, 0}, color = "#6F6962", material = "Fabric", grupo = "Orilla"},
	{name = "Red_Hilo_10", shape = "Block", size = {0.08, 0.06, 4.4}, center = {7, 1.25, 11.2}, rot = {0, 18, 0}, color = "#6F6962", material = "Fabric", grupo = "Orilla"},
	{name = "Red_Hilo_11", shape = "Block", size = {0.08, 0.06, 4.4}, center = {7.7, 1.25, 11.2}, rot = {0, 18, 0}, color = "#6F6962", material = "Fabric", grupo = "Orilla"},
	{name = "Red_Hilo_12", shape = "Block", size = {0.08, 0.06, 4.4}, center = {8.4, 1.25, 11.2}, rot = {0, 18, 0}, color = "#6F6962", material = "Fabric", grupo = "Orilla"},
	{name = "Red_Hilo_13", shape = "Block", size = {0.08, 0.06, 4.4}, center = {9.1, 1.25, 11.2}, rot = {0, 18, 0}, color = "#6F6962", material = "Fabric", grupo = "Orilla"},
	{name = "Red_Hilo_14", shape = "Block", size = {0.08, 0.06, 4.4}, center = {9.8, 1.25, 11.2}, rot = {0, 18, 0}, color = "#6F6962", material = "Fabric", grupo = "Orilla"},
	{name = "Red_Hilo_15", shape = "Block", size = {0.08, 0.06, 4.4}, center = {10.5, 1.25, 11.2}, rot = {0, 18, 0}, color = "#6F6962", material = "Fabric", grupo = "Orilla"},
	{name = "Salvavidas", shape = "Block", size = {0.5, 0.44, 0.2}, center = {-17.1, 3.6, 11.6}, rot = {0, 0, 0}, color = "#E9DFC8", material = "SmoothPlastic", grupo = "Cabana"},
	{name = "Salvavidas_2", shape = "Block", size = {0.5, 0.44, 0.2}, center = {-17.305, 4.095, 11.6}, rot = {0, 0, 45}, color = "#C6563A", material = "SmoothPlastic", grupo = "Cabana"},
	{name = "Salvavidas_3", shape = "Block", size = {0.5, 0.44, 0.2}, center = {-17.8, 4.3, 11.6}, rot = {0, 0, 90}, color = "#E9DFC8", material = "SmoothPlastic", grupo = "Cabana"},
	{name = "Salvavidas_4", shape = "Block", size = {0.5, 0.44, 0.2}, center = {-18.295, 4.095, 11.6}, rot = {0, 0, 135}, color = "#C6563A", material = "SmoothPlastic", grupo = "Cabana"},
	{name = "Salvavidas_5", shape = "Block", size = {0.5, 0.44, 0.2}, center = {-18.5, 3.6, 11.6}, rot = {0, 0, 180}, color = "#E9DFC8", material = "SmoothPlastic", grupo = "Cabana"},
	{name = "Salvavidas_6", shape = "Block", size = {0.5, 0.44, 0.2}, center = {-18.295, 3.105, 11.6}, rot = {0, 0, 225}, color = "#C6563A", material = "SmoothPlastic", grupo = "Cabana"},
	{name = "Salvavidas_7", shape = "Block", size = {0.5, 0.44, 0.2}, center = {-17.8, 2.9, 11.6}, rot = {0, 0, 270}, color = "#E9DFC8", material = "SmoothPlastic", grupo = "Cabana"},
	{name = "Salvavidas_8", shape = "Block", size = {0.5, 0.44, 0.2}, center = {-17.305, 3.105, 11.6}, rot = {0, 0, 315}, color = "#C6563A", material = "SmoothPlastic", grupo = "Cabana"},
	{name = "Farola_Poste", shape = "Cylinder", size = {4.4, 0.3, 0.3}, center = {-5.6, 3.4, 3}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Orilla"},
	{name = "Farola_Bombilla", shape = "Ball", size = {0.9, 0.9, 0.9}, center = {-5.6, 5.9, 3}, rot = {0, 0, 0}, color = "#FFE2A8", material = "Neon", grupo = "Orilla", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 0.9, rango = 16, desde = 3}, est = {c = {"#FFE2A8", "#FFE2A8", "#A29C95", "#FFE2A8", "#FFE2A8", "#FFE2A8"}, m = {"Neon", "Neon", "SmoothPlastic", "Neon", "Neon", "Neon"}}},
	{name = "Farola_Poste_2", shape = "Cylinder", size = {4.4, 0.3, 0.3}, center = {5.6, 3.4, 3}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Orilla"},
	{name = "Farola_Bombilla_2", shape = "Ball", size = {0.9, 0.9, 0.9}, center = {5.6, 5.9, 3}, rot = {0, 0, 0}, color = "#FFE2A8", material = "Neon", grupo = "Orilla", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 0.9, rango = 16, desde = 3}, est = {c = {"#FFE2A8", "#FFE2A8", "#A29C95", "#FFE2A8", "#FFE2A8", "#FFE2A8"}, m = {"Neon", "Neon", "SmoothPlastic", "Neon", "Neon", "Neon"}}},
}

return Z

end)(SCRIPT)
MODS.ZonaMiradorData = (function(script)
local require = function(x) return x end

-- ZonaMiradorData (ModuleScript) · Mixing Line · La Última Nota · Lobby 2 · Zona · Mirador del Calderón
-- Generado por lobby2/_gen/zona_mirador.py. No editar a mano.
-- Marco LOCAL: origen = centro de la cara superior de la plataforma, +Z sur, el Calderón al norte (-Z). Estado global = StoryData.actosCompletos; la zona se abre con StoryData.desbloqueados.zona_mirador.
-- Part.siempre = visible aunque la zona esté cerrada (torre, plataforma vieja hasta el estado 1, antena, cartel). rol veleta/manga: animables con Mirador.viento. lista vientos n = capítulos 21..25.
local Z = {}
Z.PARTES = 321
Z.CAJA = { {-11.05, -35.6, -11.05}, {11.05, 27.95, 11.05} }
Z.VIENTOS = {{n = 1, nivel = "nubes_de_tormenta", golem = "tormenta"}, {n = 2, nivel = "valle_invernal", golem = "invierno"}, {n = 3, nivel = "glaciar_gigante", golem = "glaciar"}, {n = 4, nivel = "aurora_boreal", golem = "aurora"}, {n = 5, nivel = "la_montana_anciana", golem = "montana"}}
Z.ABRE = "zona_mirador"
Z.ESCALAS = {1, 0.8, 0.6, 0.4, 0.25, 0}
Z.TELESCOPIO = {pos = {3.4, 3.2, 2}, dir = {0, 0.3714, -0.9285}}
Z.anclas = {
	{name = "Punto_Subida", pos = {-5, 0.15, 5.2}, mira = {-5, 0.15, -2}, desc = "sale de la escotilla: Lucero aparece aquí al subir la Torre"},
	{name = "PuntoNPC_Lucero_Llegada", pos = {-5, 0.15, 3.2}, mira = {0, 3.2, -30}, desc = "Lucero llega a la plataforma y mira al Calderón"},
	{name = "PuntoNPC_Barlovento", pos = {5, 0.15, -4.6}, mira = {0, 8, -40}, desc = "Barlovento de pie junto a la veleta, mirando al norte (estado 4+)"},
	{name = "PuntoNPC_Barlovento_Banco", pos = {3.6, 1.2, -4}, mira = {0, 8, -40}, desc = "Barlovento sentado en el taburete"},
	{name = "Telescopio_Ojo", pos = {3.4, 2.717, 3.207}, mira = {3.4, 14.342, -25.854}, fov = 30, desc = "ojo del telescopio (POV hacia el Calderón)"},
	{name = "Mira_Calderon", pos = {3.4, 3.2, 2}, mira = {0, 40, -100}, desc = "dirección al Calderón (escala 1.0 a 100 studs al norte; la composición lo orienta)"},
	{name = "Veleta", pos = {6.8, 10.6, -6.6}, desc = "eje de la veleta (Mirador.viento gira el grupo rol veleta)"},
	{name = "Manga_Origen", pos = {-6.6, 7.2, -6.25}, desc = "boca de la manga de viento"},
	{name = "Antena_Punta", pos = {-7, 27.2, -7}, desc = "punta de la antena: el Primer Pulso"},
	{name = "Cartel_Pagina1", pos = {-7, 3, -8.1}, mira = {-7, 3, -15}, desc = "cartel de la Página 1 «Gran Función de Despedida»"},
	{name = "Faro_Lampara", pos = {3.2, 6.2, -9}, desc = "lámpara del Faro de los Vientos (estado 5)"},
	{name = "Banderola_1", pos = {-7.2, 4.5, 8.9}, desc = "banderola 1: capítulo 21 del Acto V"},
	{name = "Banderola_2", pos = {-3.6, 4.5, 8.9}, desc = "banderola 2: capítulo 22 del Acto V"},
	{name = "Banderola_3", pos = {0, 4.5, 8.9}, desc = "banderola 3: capítulo 23 del Acto V"},
	{name = "Banderola_4", pos = {3.6, 4.5, 8.9}, desc = "banderola 4: capítulo 24 del Acto V"},
	{name = "Banderola_5", pos = {7.2, 4.5, 8.9}, desc = "banderola 5: capítulo 25 del Acto V"},
	{name = "Camara_PG_Mirador", pos = {30, 11, 28}, mira = {0, 3, -2}, fov = 60, desc = "PG del mirador desde el sureste"},
	{name = "Camara_Picado_Torre", pos = {0, 70, 20}, mira = {0, -8, 0}, fov = 50, desc = "picado sobre la torre"},
	{name = "Camara_PM_Barlovento", pos = {1, 2.7, 1.2}, mira = {5, 2.7, -4.6}, fov = 42, desc = "PM de Barlovento"},
	{name = "Camara_POV_Telescopio", pos = {3.4, 2.717, 3.207}, mira = {3.4, 14.342, -25.854}, fov = 30, desc = "POV del telescopio: el Calderón crece o se encoge"},
	{name = "Camara_Contra_Mirador", pos = {0, -26, 46}, mira = {0, 3, 0}, fov = 58, desc = "CONTRA desde abajo: la torre y la plataforma"},
	{name = "Camara_Cartel", pos = {-4.4, 3.2, -4}, mira = {-7, 3.1, -8}, fov = 40, desc = "PP del cartel de la Página 1"},
	{name = "Camara_Dolly_Ini", pos = {-14, 4, 14}, mira = {0, 4, 0}, fov = 50, desc = "dolly alrededor del mirador: inicio"},
	{name = "Camara_Dolly_Fin", pos = {14, 4, 14}, mira = {0, 4, 0}, fov = 50, desc = "dolly alrededor del mirador: fin"},
	{name = "VFX_Viento_Origen", pos = {0, 3, 14}, mira = {0, 3, -14}, desc = "de aquí sopla el viento del Sur"},
	{name = "VFX_Pulso_Antena", pos = {-7, 27.2, -7}, desc = "onda del Primer Pulso"},
	{name = "VFX_Confeti_L", pos = {-8, 4, -2}, desc = "confeti izquierdo"},
	{name = "VFX_Confeti_R", pos = {8, 4, -2}, desc = "confeti derecho"},
}
Z.parts = {
	{name = "Torre_Fuste", shape = "Block", size = {14, 34, 14}, center = {0, -18.6, 0}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Torre", siempre = true, est = {c = {"#6F6962", "#6A6158", "#6A6158", "#554D45", "#554D45", "#6A6158"}}},
	{name = "Torre_Cinta", shape = "Block", size = {14.6, 0.5, 14.6}, center = {0, -4, 0}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true, est = {c = {"#57524C", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#E2B84A"}}},
	{name = "Torre_Cinta_2", shape = "Block", size = {14.6, 0.5, 14.6}, center = {0, -8.2, 0}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true, est = {c = {"#57524C", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#E2B84A"}}},
	{name = "Torre_Cinta_3", shape = "Block", size = {14.6, 0.5, 14.6}, center = {0, -12.4, 0}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true, est = {c = {"#57524C", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#E2B84A"}}},
	{name = "Torre_Cinta_4", shape = "Block", size = {14.6, 0.5, 14.6}, center = {0, -16.6, 0}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true, est = {c = {"#57524C", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#E2B84A"}}},
	{name = "Torre_Cinta_5", shape = "Block", size = {14.6, 0.5, 14.6}, center = {0, -20.8, 0}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true, est = {c = {"#57524C", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#E2B84A"}}},
	{name = "Torre_Cinta_6", shape = "Block", size = {14.6, 0.5, 14.6}, center = {0, -25, 0}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true, est = {c = {"#57524C", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#E2B84A"}}},
	{name = "Torre_Cinta_7", shape = "Block", size = {14.6, 0.5, 14.6}, center = {0, -29.2, 0}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true, est = {c = {"#57524C", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#E2B84A"}}},
	{name = "Torre_Cinta_8", shape = "Block", size = {14.6, 0.5, 14.6}, center = {0, -33.4, 0}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true, est = {c = {"#57524C", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#E2B84A"}}},
	{name = "Torre_Contrafuerte", shape = "Block", size = {1.6, 34, 1.6}, center = {-7.4, -18.6, -7.4}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true, est = {c = {"#57524C", "#554D45", "#554D45", "#554D45", "#554D45", "#554D45"}}},
	{name = "Torre_Contrafuerte_2", shape = "Block", size = {1.6, 34, 1.6}, center = {-7.4, -18.6, 7.4}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true, est = {c = {"#57524C", "#554D45", "#554D45", "#554D45", "#554D45", "#554D45"}}},
	{name = "Torre_Contrafuerte_3", shape = "Block", size = {1.6, 34, 1.6}, center = {7.4, -18.6, -7.4}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true, est = {c = {"#57524C", "#554D45", "#554D45", "#554D45", "#554D45", "#554D45"}}},
	{name = "Torre_Contrafuerte_4", shape = "Block", size = {1.6, 34, 1.6}, center = {7.4, -18.6, 7.4}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true, est = {c = {"#57524C", "#554D45", "#554D45", "#554D45", "#554D45", "#554D45"}}},
	{name = "Torre_Aspillera", shape = "Block", size = {0.7, 2.2, 0.2}, center = {-3, -9, 7.05}, rot = {0, 0, 0}, color = "#1F1A18", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Torre_Aspillera_2", shape = "Block", size = {0.7, 2.2, 0.2}, center = {-3, -9, -7.05}, rot = {0, 0, 0}, color = "#1F1A18", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Torre_Aspillera_3", shape = "Block", size = {0.7, 2.2, 0.2}, center = {0, -13.8, 7.05}, rot = {0, 0, 0}, color = "#1F1A18", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Torre_Aspillera_4", shape = "Block", size = {0.7, 2.2, 0.2}, center = {0, -13.8, -7.05}, rot = {0, 0, 0}, color = "#1F1A18", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Torre_Aspillera_5", shape = "Block", size = {0.7, 2.2, 0.2}, center = {3, -18.6, 7.05}, rot = {0, 0, 0}, color = "#1F1A18", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Torre_Aspillera_6", shape = "Block", size = {0.7, 2.2, 0.2}, center = {3, -18.6, -7.05}, rot = {0, 0, 0}, color = "#1F1A18", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Torre_Aspillera_7", shape = "Block", size = {0.7, 2.2, 0.2}, center = {-3, -23.4, 7.05}, rot = {0, 0, 0}, color = "#1F1A18", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Torre_Aspillera_8", shape = "Block", size = {0.7, 2.2, 0.2}, center = {-3, -23.4, -7.05}, rot = {0, 0, 0}, color = "#1F1A18", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Torre_Aspillera_9", shape = "Block", size = {0.7, 2.2, 0.2}, center = {0, -28.2, 7.05}, rot = {0, 0, 0}, color = "#1F1A18", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Torre_Aspillera_10", shape = "Block", size = {0.7, 2.2, 0.2}, center = {0, -28.2, -7.05}, rot = {0, 0, 0}, color = "#1F1A18", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Plataforma_Losa", shape = "Block", size = {20, 1.2, 20}, center = {0, -0.6, 0}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true, est = {c = {"#57524C", "#554D45", "#554D45", "#554D45", "#554D45", "#554D45"}}},
	{name = "Plataforma_Cornisa", shape = "Block", size = {22, 0.5, 22}, center = {0, -1.5, 0}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Torre", siempre = true, est = {c = {"#6F6962", "#6A6158", "#B48F55", "#B48F55", "#B48F55", "#B48F55"}}},
	{name = "Modillon", shape = "Block", size = {0.6, 0.9, 0.7}, center = {-9.5, -2.2, 10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_2", shape = "Block", size = {0.6, 0.9, 0.7}, center = {-9.5, -2.2, -10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_3", shape = "Block", size = {0.7, 0.9, 0.6}, center = {10.7, -2.2, -9.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_4", shape = "Block", size = {0.7, 0.9, 0.6}, center = {-10.7, -2.2, -9.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_5", shape = "Block", size = {0.6, 0.9, 0.7}, center = {-8.5, -2.2, 10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_6", shape = "Block", size = {0.6, 0.9, 0.7}, center = {-8.5, -2.2, -10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_7", shape = "Block", size = {0.7, 0.9, 0.6}, center = {10.7, -2.2, -8.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_8", shape = "Block", size = {0.7, 0.9, 0.6}, center = {-10.7, -2.2, -8.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_9", shape = "Block", size = {0.6, 0.9, 0.7}, center = {-7.5, -2.2, 10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_10", shape = "Block", size = {0.6, 0.9, 0.7}, center = {-7.5, -2.2, -10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_11", shape = "Block", size = {0.7, 0.9, 0.6}, center = {10.7, -2.2, -7.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_12", shape = "Block", size = {0.7, 0.9, 0.6}, center = {-10.7, -2.2, -7.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_13", shape = "Block", size = {0.6, 0.9, 0.7}, center = {-6.5, -2.2, 10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_14", shape = "Block", size = {0.6, 0.9, 0.7}, center = {-6.5, -2.2, -10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_15", shape = "Block", size = {0.7, 0.9, 0.6}, center = {10.7, -2.2, -6.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_16", shape = "Block", size = {0.7, 0.9, 0.6}, center = {-10.7, -2.2, -6.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_17", shape = "Block", size = {0.6, 0.9, 0.7}, center = {-5.5, -2.2, 10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_18", shape = "Block", size = {0.6, 0.9, 0.7}, center = {-5.5, -2.2, -10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_19", shape = "Block", size = {0.7, 0.9, 0.6}, center = {10.7, -2.2, -5.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_20", shape = "Block", size = {0.7, 0.9, 0.6}, center = {-10.7, -2.2, -5.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_21", shape = "Block", size = {0.6, 0.9, 0.7}, center = {-4.5, -2.2, 10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_22", shape = "Block", size = {0.6, 0.9, 0.7}, center = {-4.5, -2.2, -10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_23", shape = "Block", size = {0.7, 0.9, 0.6}, center = {10.7, -2.2, -4.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_24", shape = "Block", size = {0.7, 0.9, 0.6}, center = {-10.7, -2.2, -4.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_25", shape = "Block", size = {0.6, 0.9, 0.7}, center = {-3.5, -2.2, 10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_26", shape = "Block", size = {0.6, 0.9, 0.7}, center = {-3.5, -2.2, -10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_27", shape = "Block", size = {0.7, 0.9, 0.6}, center = {10.7, -2.2, -3.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_28", shape = "Block", size = {0.7, 0.9, 0.6}, center = {-10.7, -2.2, -3.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_29", shape = "Block", size = {0.6, 0.9, 0.7}, center = {-2.5, -2.2, 10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_30", shape = "Block", size = {0.6, 0.9, 0.7}, center = {-2.5, -2.2, -10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_31", shape = "Block", size = {0.7, 0.9, 0.6}, center = {10.7, -2.2, -2.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_32", shape = "Block", size = {0.7, 0.9, 0.6}, center = {-10.7, -2.2, -2.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_33", shape = "Block", size = {0.6, 0.9, 0.7}, center = {-1.5, -2.2, 10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_34", shape = "Block", size = {0.6, 0.9, 0.7}, center = {-1.5, -2.2, -10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_35", shape = "Block", size = {0.7, 0.9, 0.6}, center = {10.7, -2.2, -1.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_36", shape = "Block", size = {0.7, 0.9, 0.6}, center = {-10.7, -2.2, -1.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_37", shape = "Block", size = {0.6, 0.9, 0.7}, center = {-0.5, -2.2, 10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_38", shape = "Block", size = {0.6, 0.9, 0.7}, center = {-0.5, -2.2, -10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_39", shape = "Block", size = {0.7, 0.9, 0.6}, center = {10.7, -2.2, -0.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_40", shape = "Block", size = {0.7, 0.9, 0.6}, center = {-10.7, -2.2, -0.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_41", shape = "Block", size = {0.6, 0.9, 0.7}, center = {0.5, -2.2, 10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_42", shape = "Block", size = {0.6, 0.9, 0.7}, center = {0.5, -2.2, -10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_43", shape = "Block", size = {0.7, 0.9, 0.6}, center = {10.7, -2.2, 0.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_44", shape = "Block", size = {0.7, 0.9, 0.6}, center = {-10.7, -2.2, 0.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_45", shape = "Block", size = {0.6, 0.9, 0.7}, center = {1.5, -2.2, 10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_46", shape = "Block", size = {0.6, 0.9, 0.7}, center = {1.5, -2.2, -10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_47", shape = "Block", size = {0.7, 0.9, 0.6}, center = {10.7, -2.2, 1.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_48", shape = "Block", size = {0.7, 0.9, 0.6}, center = {-10.7, -2.2, 1.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_49", shape = "Block", size = {0.6, 0.9, 0.7}, center = {2.5, -2.2, 10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_50", shape = "Block", size = {0.6, 0.9, 0.7}, center = {2.5, -2.2, -10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_51", shape = "Block", size = {0.7, 0.9, 0.6}, center = {10.7, -2.2, 2.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_52", shape = "Block", size = {0.7, 0.9, 0.6}, center = {-10.7, -2.2, 2.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_53", shape = "Block", size = {0.6, 0.9, 0.7}, center = {3.5, -2.2, 10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_54", shape = "Block", size = {0.6, 0.9, 0.7}, center = {3.5, -2.2, -10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_55", shape = "Block", size = {0.7, 0.9, 0.6}, center = {10.7, -2.2, 3.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_56", shape = "Block", size = {0.7, 0.9, 0.6}, center = {-10.7, -2.2, 3.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_57", shape = "Block", size = {0.6, 0.9, 0.7}, center = {4.5, -2.2, 10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_58", shape = "Block", size = {0.6, 0.9, 0.7}, center = {4.5, -2.2, -10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_59", shape = "Block", size = {0.7, 0.9, 0.6}, center = {10.7, -2.2, 4.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_60", shape = "Block", size = {0.7, 0.9, 0.6}, center = {-10.7, -2.2, 4.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_61", shape = "Block", size = {0.6, 0.9, 0.7}, center = {5.5, -2.2, 10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_62", shape = "Block", size = {0.6, 0.9, 0.7}, center = {5.5, -2.2, -10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_63", shape = "Block", size = {0.7, 0.9, 0.6}, center = {10.7, -2.2, 5.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_64", shape = "Block", size = {0.7, 0.9, 0.6}, center = {-10.7, -2.2, 5.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_65", shape = "Block", size = {0.6, 0.9, 0.7}, center = {6.5, -2.2, 10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_66", shape = "Block", size = {0.6, 0.9, 0.7}, center = {6.5, -2.2, -10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_67", shape = "Block", size = {0.7, 0.9, 0.6}, center = {10.7, -2.2, 6.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_68", shape = "Block", size = {0.7, 0.9, 0.6}, center = {-10.7, -2.2, 6.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_69", shape = "Block", size = {0.6, 0.9, 0.7}, center = {7.5, -2.2, 10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_70", shape = "Block", size = {0.6, 0.9, 0.7}, center = {7.5, -2.2, -10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_71", shape = "Block", size = {0.7, 0.9, 0.6}, center = {10.7, -2.2, 7.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_72", shape = "Block", size = {0.7, 0.9, 0.6}, center = {-10.7, -2.2, 7.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_73", shape = "Block", size = {0.6, 0.9, 0.7}, center = {8.5, -2.2, 10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_74", shape = "Block", size = {0.6, 0.9, 0.7}, center = {8.5, -2.2, -10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_75", shape = "Block", size = {0.7, 0.9, 0.6}, center = {10.7, -2.2, 8.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_76", shape = "Block", size = {0.7, 0.9, 0.6}, center = {-10.7, -2.2, 8.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_77", shape = "Block", size = {0.6, 0.9, 0.7}, center = {9.5, -2.2, 10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_78", shape = "Block", size = {0.6, 0.9, 0.7}, center = {9.5, -2.2, -10.7}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_79", shape = "Block", size = {0.7, 0.9, 0.6}, center = {10.7, -2.2, 9.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Modillon_80", shape = "Block", size = {0.7, 0.9, 0.6}, center = {-10.7, -2.2, 9.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Torre", siempre = true},
	{name = "Suelo_Viejo", shape = "Block", size = {19.4, 0.12, 19.4}, center = {0, 0.06, 0}, rot = {0, 0, 0}, color = "#6F6962", material = "Slate", grupo = "Plataforma", hasta = 1, siempre = true},
	{name = "Poste_Viejo", shape = "Cylinder", size = {1.2, 0.35, 0.35}, center = {-9.4, 0.6, -9.4}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Plataforma", hasta = 1, siempre = true},
	{name = "Poste_Viejo_2", shape = "Cylinder", size = {1.2, 0.35, 0.35}, center = {-9.4, 0.6, 9.4}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Plataforma", hasta = 1, siempre = true},
	{name = "Poste_Viejo_3", shape = "Cylinder", size = {1.2, 0.35, 0.35}, center = {9.4, 0.6, -9.4}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Plataforma", hasta = 1, siempre = true},
	{name = "Poste_Viejo_4", shape = "Cylinder", size = {1.2, 0.35, 0.35}, center = {9.4, 0.6, 9.4}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Plataforma", hasta = 1, siempre = true},
	{name = "Baranda_Vieja", shape = "Block", size = {18.8, 0.14, 0.14}, center = {0, 1, -9.4}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Plataforma", hasta = 1, siempre = true},
	{name = "Baranda_Vieja_2", shape = "Block", size = {0.14, 0.14, 18.8}, center = {-9.4, 1, 0}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Plataforma", hasta = 1, siempre = true},
	{name = "Baranda_Vieja_3", shape = "Block", size = {18.8, 0.14, 0.14}, center = {0, 1, 9.4}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Plataforma", hasta = 1, siempre = true},
	{name = "Baranda_Vieja_4", shape = "Block", size = {0.14, 0.14, 18.8}, center = {9.4, 1, 0}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Plataforma", hasta = 1, siempre = true},
	{name = "Suelo_Tabla", shape = "Block", size = {19.4, 0.16, 1.36}, center = {0, 0.08, -9}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Plataforma", desde = 2},
	{name = "Suelo_Tabla_2", shape = "Block", size = {19.4, 0.16, 1.36}, center = {0, 0.08, -7.615}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Plataforma", desde = 2},
	{name = "Suelo_Tabla_3", shape = "Block", size = {19.4, 0.16, 1.36}, center = {0, 0.08, -6.23}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Plataforma", desde = 2},
	{name = "Suelo_Tabla_4", shape = "Block", size = {19.4, 0.16, 1.36}, center = {0, 0.08, -4.845}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Plataforma", desde = 2},
	{name = "Suelo_Tabla_5", shape = "Block", size = {19.4, 0.16, 1.36}, center = {0, 0.08, -3.46}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Plataforma", desde = 2},
	{name = "Suelo_Tabla_6", shape = "Block", size = {19.4, 0.16, 1.36}, center = {0, 0.08, -2.075}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Plataforma", desde = 2},
	{name = "Suelo_Tabla_7", shape = "Block", size = {19.4, 0.16, 1.36}, center = {0, 0.08, -0.69}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Plataforma", desde = 2},
	{name = "Suelo_Tabla_8", shape = "Block", size = {19.4, 0.16, 1.36}, center = {0, 0.08, 0.695}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Plataforma", desde = 2},
	{name = "Suelo_Tabla_9", shape = "Block", size = {19.4, 0.16, 1.36}, center = {0, 0.08, 2.08}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Plataforma", desde = 2},
	{name = "Suelo_Tabla_10", shape = "Block", size = {19.4, 0.16, 1.36}, center = {0, 0.08, 3.465}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Plataforma", desde = 2},
	{name = "Suelo_Tabla_11", shape = "Block", size = {19.4, 0.16, 1.36}, center = {0, 0.08, 4.85}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Plataforma", desde = 2},
	{name = "Suelo_Tabla_12", shape = "Block", size = {19.4, 0.16, 1.36}, center = {0, 0.08, 6.235}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Plataforma", desde = 2},
	{name = "Suelo_Tabla_13", shape = "Block", size = {19.4, 0.16, 1.36}, center = {0, 0.08, 7.62}, rot = {0, 0, 0}, color = "#A87B4F", material = "Wood", grupo = "Plataforma", desde = 2},
	{name = "Suelo_Tabla_14", shape = "Block", size = {19.4, 0.16, 1.36}, center = {0, 0.08, 9.005}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Plataforma", desde = 2},
	{name = "Rosa_Anillo", shape = "Cylinder", size = {0.07, 9, 9}, center = {0, 0.19, 0}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Plataforma", desde = 2},
	{name = "Rosa_Centro", shape = "Cylinder", size = {0.09, 7.8, 7.8}, center = {0, 0.17, 0}, rot = {0, 0, 90}, color = "#674630", material = "Wood", grupo = "Plataforma", desde = 2},
	{name = "Rosa_Aguja", shape = "Block", size = {0.06, 0.5, 9}, center = {0, 0.22, 0}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Plataforma", desde = 2},
	{name = "Rosa_Aguja_2", shape = "Block", size = {0.06, 0.5, 9}, center = {0, 0.22, 0}, rot = {0, 45, 0}, color = "#B48F55", material = "Metal", grupo = "Plataforma", desde = 2},
	{name = "Rosa_Aguja_3", shape = "Block", size = {0.06, 0.5, 9}, center = {0, 0.22, 0}, rot = {0, 90, 0}, color = "#B48F55", material = "Metal", grupo = "Plataforma", desde = 2},
	{name = "Rosa_Aguja_4", shape = "Block", size = {0.06, 0.5, 9}, center = {0, 0.22, 0}, rot = {0, 135, 0}, color = "#B48F55", material = "Metal", grupo = "Plataforma", desde = 2},
	{name = "Rosa_Norte", shape = "Block", size = {0.08, 1.2, 1.4}, center = {0, 0.24, -5}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Plataforma", desde = 2},
	{name = "Balaustre", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {-9, 0.95, 9.4}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_2", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {-7.5, 0.95, 9.4}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_3", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {-6, 0.95, 9.4}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_4", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {-4.5, 0.95, 9.4}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_5", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {-3, 0.95, 9.4}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_6", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {-1.5, 0.95, 9.4}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_7", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {0, 0.95, 9.4}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_8", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {1.5, 0.95, 9.4}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_9", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {3, 0.95, 9.4}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_10", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {4.5, 0.95, 9.4}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_11", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {6, 0.95, 9.4}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_12", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {7.5, 0.95, 9.4}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_13", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {9, 0.95, 9.4}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Pasamanos", shape = "Block", size = {19, 0.4, 0.5}, center = {0, 1.85, 9.4}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Balaustrada", desde = 2},
	{name = "Zocalo_Baranda", shape = "Block", size = {19, 0.35, 0.5}, center = {0, 0.3, 9.4}, rot = {0, 0, 0}, color = "#674630", material = "Wood", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_14", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {9.4, 0.95, 9}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_15", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {9.4, 0.95, 7.5}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_16", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {9.4, 0.95, 6}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_17", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {9.4, 0.95, 4.5}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_18", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {9.4, 0.95, 3}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_19", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {9.4, 0.95, 1.5}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_20", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {9.4, 0.95, 0}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_21", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {9.4, 0.95, -1.5}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_22", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {9.4, 0.95, -3}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_23", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {9.4, 0.95, -4.5}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_24", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {9.4, 0.95, -6}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_25", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {9.4, 0.95, -7.5}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_26", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {9.4, 0.95, -9}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Pasamanos_2", shape = "Block", size = {19, 0.4, 0.5}, center = {9.4, 1.85, 0}, rot = {0, 90, 0}, color = "#4E3424", material = "Wood", grupo = "Balaustrada", desde = 2},
	{name = "Zocalo_Baranda_2", shape = "Block", size = {19, 0.35, 0.5}, center = {9.4, 0.3, 0}, rot = {0, 90, 0}, color = "#674630", material = "Wood", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_27", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {9, 0.95, -9.4}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_28", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {7.5, 0.95, -9.4}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_29", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {6, 0.95, -9.4}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_30", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {4.5, 0.95, -9.4}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_31", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {3, 0.95, -9.4}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_32", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {1.5, 0.95, -9.4}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_33", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {0, 0.95, -9.4}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_34", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {-1.5, 0.95, -9.4}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_35", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {-3, 0.95, -9.4}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_36", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {-4.5, 0.95, -9.4}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_37", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {-6, 0.95, -9.4}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_38", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {-7.5, 0.95, -9.4}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_39", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {-9, 0.95, -9.4}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Pasamanos_3", shape = "Block", size = {19, 0.4, 0.5}, center = {0, 1.85, -9.4}, rot = {0, 180, 0}, color = "#4E3424", material = "Wood", grupo = "Balaustrada", desde = 2},
	{name = "Zocalo_Baranda_3", shape = "Block", size = {19, 0.35, 0.5}, center = {0, 0.3, -9.4}, rot = {0, 180, 0}, color = "#674630", material = "Wood", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_40", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {-9.4, 0.95, -9}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_41", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {-9.4, 0.95, -7.5}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_42", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {-9.4, 0.95, -6}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_43", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {-9.4, 0.95, -4.5}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_44", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {-9.4, 0.95, -3}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_45", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {-9.4, 0.95, -1.5}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_46", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {-9.4, 0.95, -0}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_47", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {-9.4, 0.95, 1.5}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_48", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {-9.4, 0.95, 3}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_49", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {-9.4, 0.95, 4.5}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_50", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {-9.4, 0.95, 6}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_51", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {-9.4, 0.95, 7.5}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Balaustre_52", shape = "Cylinder", size = {1.5, 0.3, 0.3}, center = {-9.4, 0.95, 9}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Pasamanos_4", shape = "Block", size = {19, 0.4, 0.5}, center = {-9.4, 1.85, -0}, rot = {0, 270, 0}, color = "#4E3424", material = "Wood", grupo = "Balaustrada", desde = 2},
	{name = "Zocalo_Baranda_4", shape = "Block", size = {19, 0.35, 0.5}, center = {-9.4, 0.3, -0}, rot = {0, 270, 0}, color = "#674630", material = "Wood", grupo = "Balaustrada", desde = 2},
	{name = "Pilar_Esquina", shape = "Block", size = {2.2, 0.7, 0.7}, center = {-9.4, 1.1, -9.4}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Balaustrada", desde = 2},
	{name = "Pilar_Remate", shape = "Ball", size = {0.9, 0.9, 0.9}, center = {-9.4, 2.4, -9.4}, rot = {0, 0, 0}, color = "#CDAE72", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Pilar_Esquina_2", shape = "Block", size = {2.2, 0.7, 0.7}, center = {-9.4, 1.1, 9.4}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Balaustrada", desde = 2},
	{name = "Pilar_Remate_2", shape = "Ball", size = {0.9, 0.9, 0.9}, center = {-9.4, 2.4, 9.4}, rot = {0, 0, 0}, color = "#CDAE72", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Pilar_Esquina_3", shape = "Block", size = {2.2, 0.7, 0.7}, center = {9.4, 1.1, -9.4}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Balaustrada", desde = 2},
	{name = "Pilar_Remate_3", shape = "Ball", size = {0.9, 0.9, 0.9}, center = {9.4, 2.4, -9.4}, rot = {0, 0, 0}, color = "#CDAE72", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Pilar_Esquina_4", shape = "Block", size = {2.2, 0.7, 0.7}, center = {9.4, 1.1, 9.4}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Balaustrada", desde = 2},
	{name = "Pilar_Remate_4", shape = "Ball", size = {0.9, 0.9, 0.9}, center = {9.4, 2.4, 9.4}, rot = {0, 0, 0}, color = "#CDAE72", material = "Metal", grupo = "Balaustrada", desde = 2},
	{name = "Tripode_Pata", shape = "Cylinder", size = {3.4, 0.24, 0.24}, center = {3.4, 1.6, 2.605}, rot = {0, 0, 90}, color = "#674630", material = "Wood", grupo = "Telescopio", desde = 2},
	{name = "Tripode_Pata_2", shape = "Cylinder", size = {3.4, 0.24, 0.24}, center = {3.924, 1.6, 1.698}, rot = {0, 0, 90}, color = "#674630", material = "Wood", grupo = "Telescopio", desde = 2},
	{name = "Tripode_Pata_3", shape = "Cylinder", size = {3.4, 0.24, 0.24}, center = {2.876, 1.6, 1.697}, rot = {0, 0, 90}, color = "#674630", material = "Wood", grupo = "Telescopio", desde = 2},
	{name = "Tripode_Rotula", shape = "Ball", size = {0.7, 0.7, 0.7}, center = {3.4, 3.2, 2}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Telescopio", desde = 2},
	{name = "Telescopio_Tubo", shape = "Cylinder", size = {4.6, 0.9, 0.9}, center = {3.4, 3.943, 0.143}, rot = {0, 90, -0}, color = "#CDAE72", material = "Metal", grupo = "Telescopio", rol = "telescopio", desde = 2},
	{name = "Telescopio_Boca", shape = "Cylinder", size = {0.5, 1.15, 1.15}, center = {3.4, 4.853, -2.132}, rot = {0, 90, -0}, color = "#B48F55", material = "Metal", grupo = "Telescopio", rol = "telescopio", desde = 2},
	{name = "Telescopio_Lente", shape = "Cylinder", size = {0.1, 0.8, 0.8}, center = {3.4, 4.953, -2.382}, rot = {0, 90, -0}, color = "#BFE3F2", material = "Glass", grupo = "Telescopio", rol = "telescopio", desde = 2},
	{name = "Telescopio_Ocular", shape = "Cylinder", size = {1, 0.5, 0.5}, center = {3.4, 2.94, 2.65}, rot = {0, 90, -0}, color = "#3A2619", material = "Metal", grupo = "Telescopio", rol = "telescopio", desde = 2},
	{name = "Banco_Asiento", shape = "Block", size = {1.6, 0.4, 4.2}, center = {-7.6, 0.6, 3.6}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Bancos", desde = 2},
	{name = "Banco_Respaldo", shape = "Block", size = {0.3, 1.2, 4.2}, center = {-8.2, 1.4, 3.6}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Bancos", desde = 2},
	{name = "Banco_Pata", shape = "Block", size = {0.3, 0.5, 0.3}, center = {-7.6, 0.25, 1.9}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Bancos", desde = 2},
	{name = "Banco_Pata_2", shape = "Block", size = {0.3, 0.5, 0.3}, center = {-7.6, 0.25, 5.3}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Bancos", desde = 2},
	{name = "Banco_Asiento_2", shape = "Block", size = {1.6, 0.4, 4.2}, center = {7.6, 0.6, 3.6}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Bancos", desde = 2},
	{name = "Banco_Respaldo_2", shape = "Block", size = {0.3, 1.2, 4.2}, center = {8.2, 1.4, 3.6}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Bancos", desde = 2},
	{name = "Banco_Pata_3", shape = "Block", size = {0.3, 0.5, 0.3}, center = {7.6, 0.25, 1.9}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Bancos", desde = 2},
	{name = "Banco_Pata_4", shape = "Block", size = {0.3, 0.5, 0.3}, center = {7.6, 0.25, 5.3}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Bancos", desde = 2},
	{name = "Escala_Muesca", shape = "Block", size = {0.4, 0.1, 1.6}, center = {6.375, 0.22, -1.708}, rot = {0, 105, 0}, color = "#A29C95", material = "Fabric", grupo = "Escala", desde = 2, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F4D277"}, m = {"Neon", "Neon", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Escala_Muesca_2", shape = "Block", size = {0.4, 0.1, 1.6}, center = {4.667, 0.22, -4.667}, rot = {0, 135, 0}, color = "#A29C95", material = "Fabric", grupo = "Escala", desde = 2, est = {c = {"#A29C95", "#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F4D277"}, m = {"Fabric", "Neon", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Escala_Muesca_3", shape = "Block", size = {0.4, 0.1, 1.6}, center = {1.708, 0.22, -6.375}, rot = {0, 165, 0}, color = "#A29C95", material = "Fabric", grupo = "Escala", desde = 2, est = {c = {"#A29C95", "#A29C95", "#F4D277", "#F4D277", "#F4D277", "#F4D277"}, m = {"Fabric", "Fabric", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Escala_Muesca_4", shape = "Block", size = {0.4, 0.1, 1.6}, center = {-1.708, 0.22, -6.375}, rot = {0, 195, 0}, color = "#A29C95", material = "Fabric", grupo = "Escala", desde = 2, est = {c = {"#A29C95", "#A29C95", "#A29C95", "#F4D277", "#F4D277", "#F4D277"}, m = {"Fabric", "Fabric", "Fabric", "Neon", "Neon", "Neon"}}},
	{name = "Escala_Muesca_5", shape = "Block", size = {0.4, 0.1, 1.6}, center = {-4.667, 0.22, -4.667}, rot = {0, 225, 0}, color = "#A29C95", material = "Fabric", grupo = "Escala", desde = 2, est = {c = {"#A29C95", "#A29C95", "#A29C95", "#A29C95", "#F4D277", "#F4D277"}, m = {"Fabric", "Fabric", "Fabric", "Fabric", "Neon", "Neon"}}},
	{name = "Escala_Muesca_6", shape = "Block", size = {0.4, 0.1, 1.6}, center = {-6.375, 0.22, -1.708}, rot = {0, 255, 0}, color = "#A29C95", material = "Fabric", grupo = "Escala", desde = 2, est = {c = {"#A29C95", "#A29C95", "#A29C95", "#A29C95", "#A29C95", "#F4D277"}, m = {"Fabric", "Fabric", "Fabric", "Fabric", "Fabric", "Neon"}}},
	{name = "Escotilla_Marco", shape = "Block", size = {3, 0.2, 3}, center = {-5, 0.12, 5.2}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Plataforma", siempre = true},
	{name = "Escotilla_Hueco", shape = "Block", size = {2.4, 0.22, 2.4}, center = {-5, 0.13, 5.2}, rot = {0, 0, 0}, color = "#1F1A18", material = "Slate", grupo = "Plataforma", siempre = true},
	{name = "Escotilla_Tapa", shape = "Block", size = {2.6, 0.2, 2.6}, center = {-5, 1.2, 3.6}, rot = {-80, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Plataforma", siempre = true},
	{name = "Escalera_Larguero", shape = "Block", size = {0.2, 3, 0.2}, center = {-5.8, -0.8, 5.2}, rot = {0, 0, 0}, color = "#674630", material = "Wood", grupo = "Plataforma", siempre = true},
	{name = "Escalera_Larguero_2", shape = "Block", size = {0.2, 3, 0.2}, center = {-4.2, -0.8, 5.2}, rot = {0, 0, 0}, color = "#674630", material = "Wood", grupo = "Plataforma", siempre = true},
	{name = "Escalera_Peldano", shape = "Block", size = {1.6, 0.18, 0.18}, center = {-5, 0.6, 5.2}, rot = {0, 0, 0}, color = "#674630", material = "Wood", grupo = "Plataforma", siempre = true},
	{name = "Escalera_Peldano_2", shape = "Block", size = {1.6, 0.18, 0.18}, center = {-5, -0.1, 5.2}, rot = {0, 0, 0}, color = "#674630", material = "Wood", grupo = "Plataforma", siempre = true},
	{name = "Escalera_Peldano_3", shape = "Block", size = {1.6, 0.18, 0.18}, center = {-5, -0.8, 5.2}, rot = {0, 0, 0}, color = "#674630", material = "Wood", grupo = "Plataforma", siempre = true},
	{name = "Escalera_Peldano_4", shape = "Block", size = {1.6, 0.18, 0.18}, center = {-5, -1.5, 5.2}, rot = {0, 0, 0}, color = "#674630", material = "Wood", grupo = "Plataforma", siempre = true},
	{name = "Antena_Base", shape = "Cylinder", size = {1.4, 1.8, 1.8}, center = {-7, 0.7, -7}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Antena", siempre = true},
	{name = "Antena_Mastil", shape = "Cylinder", size = {26, 0.7, 0.7}, center = {-7, 14, -7}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Antena", siempre = true},
	{name = "Antena_Anillo", shape = "Cylinder", size = {0.16, 5, 5}, center = {-7, 6, -7}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Antena", siempre = true, est = {c = {"#6F6962", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#E2B84A"}}},
	{name = "Antena_Anillo_2", shape = "Cylinder", size = {0.16, 4, 4}, center = {-7, 11, -7}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Antena", siempre = true, est = {c = {"#6F6962", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#E2B84A"}}},
	{name = "Antena_Anillo_3", shape = "Cylinder", size = {0.16, 3.2, 3.2}, center = {-7, 16, -7}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Antena", siempre = true, est = {c = {"#6F6962", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#E2B84A"}}},
	{name = "Antena_Anillo_4", shape = "Cylinder", size = {0.16, 2.4, 2.4}, center = {-7, 21, -7}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Antena", siempre = true, est = {c = {"#6F6962", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#E2B84A"}}},
	{name = "Antena_Punta", shape = "Ball", size = {1.5, 1.5, 1.5}, center = {-7, 27.2, -7}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Antena", luz = {tipo = "PointLight", color = "#FFE2A8", brillo = 1.2, rango = 26, desde = 1}, siempre = true, est = {c = {"#A29C95", "#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F4D277"}, m = {"Fabric", "Neon", "Neon", "Neon", "Neon", "Neon"}}},
	{name = "Cartel_Tabla", shape = "Block", size = {2.2, 2.8, 0.1}, center = {-7, 3, -7.95}, rot = {0, 0, 0}, color = "#E3D3B0", material = "Fabric", grupo = "Antena", desde = 1, siempre = true},
	{name = "Cartel_Linea", shape = "Block", size = {1.5, 0.12, 0.05}, center = {-7, 3.9, -8.03}, rot = {0, 0, 0}, color = "#1F1A18", material = "SmoothPlastic", grupo = "Antena", desde = 1, siempre = true},
	{name = "Cartel_Linea_2", shape = "Block", size = {1, 0.12, 0.05}, center = {-7, 3.45, -8.03}, rot = {0, 0, 0}, color = "#1F1A18", material = "SmoothPlastic", grupo = "Antena", desde = 1, siempre = true},
	{name = "Cartel_Linea_3", shape = "Block", size = {1.5, 0.12, 0.05}, center = {-7, 3, -8.03}, rot = {0, 0, 0}, color = "#1F1A18", material = "SmoothPlastic", grupo = "Antena", desde = 1, siempre = true},
	{name = "Cartel_Linea_4", shape = "Block", size = {1, 0.12, 0.05}, center = {-7, 2.55, -8.03}, rot = {0, 0, 0}, color = "#1F1A18", material = "SmoothPlastic", grupo = "Antena", desde = 1, siempre = true},
	{name = "Cartel_Linea_5", shape = "Block", size = {1.5, 0.12, 0.05}, center = {-7, 2.1, -8.03}, rot = {0, 0, 0}, color = "#1F1A18", material = "SmoothPlastic", grupo = "Antena", desde = 1, siempre = true},
	{name = "Cartel_Cinta", shape = "Block", size = {0.6, 0.18, 0.12}, center = {-6.2, 4.35, -7.98}, rot = {0, 0, 0}, color = "#D6C29A", material = "Fabric", grupo = "Antena", desde = 1, siempre = true},
	{name = "Veleta_Mastil", shape = "Cylinder", size = {10, 0.3, 0.3}, center = {6.8, 5, -6.6}, rot = {0, 0, 90}, color = "#3A3532", material = "Metal", grupo = "Veleta", desde = 4},
	{name = "Veleta_Rotula", shape = "Ball", size = {0.7, 0.7, 0.7}, center = {6.8, 10.1, -6.6}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Veleta", desde = 4},
	{name = "Veleta_Flecha", shape = "Block", size = {0.18, 0.18, 3.6}, center = {6.8, 10.6, -6.6}, rot = {0, 0, 0}, color = "#CDAE72", material = "Metal", grupo = "Veleta", rol = "veleta", desde = 4},
	{name = "Veleta_Punta", shape = "Block", size = {0.14, 0.14, 0.9}, center = {6.52, 10.6, -8.15}, rot = {0, 35, 0}, color = "#CDAE72", material = "Metal", grupo = "Veleta", rol = "veleta", desde = 4},
	{name = "Veleta_Punta_2", shape = "Block", size = {0.14, 0.14, 0.9}, center = {7.08, 10.6, -8.15}, rot = {0, -35, 0}, color = "#CDAE72", material = "Metal", grupo = "Veleta", rol = "veleta", desde = 4},
	{name = "Veleta_Cola", shape = "Block", size = {0.12, 0.9, 0.9}, center = {6.8, 10.3, -4.9}, rot = {-20, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Veleta", rol = "veleta", desde = 4},
	{name = "Veleta_Cola_2", shape = "Block", size = {0.12, 0.9, 0.9}, center = {6.8, 10.9, -4.9}, rot = {20, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Veleta", rol = "veleta", desde = 4},
	{name = "Veleta_Cruz", shape = "Block", size = {1.6, 0.12, 0.12}, center = {6.8, 7.6, -5.62}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Veleta", desde = 4},
	{name = "Veleta_Cruz_2", shape = "Block", size = {1.6, 0.12, 0.12}, center = {7.78, 7.6, -6.6}, rot = {0, 90, 0}, color = "#B48F55", material = "Metal", grupo = "Veleta", desde = 4},
	{name = "Veleta_Cruz_3", shape = "Block", size = {1.6, 0.12, 0.12}, center = {6.8, 7.6, -7.58}, rot = {0, 180, 0}, color = "#B48F55", material = "Metal", grupo = "Veleta", desde = 4},
	{name = "Veleta_Cruz_4", shape = "Block", size = {1.6, 0.12, 0.12}, center = {5.82, 7.6, -6.6}, rot = {0, 270, 0}, color = "#B48F55", material = "Metal", grupo = "Veleta", desde = 4},
	{name = "Manga_Aro", shape = "Cylinder", size = {0.8, 1.9, 1.9}, center = {-6.6, 7.2, -5.6}, rot = {0, 90, 0}, color = "#9C5A3C", material = "Fabric", grupo = "Manga", rol = "manga", n = 1, desde = 4},
	{name = "Manga_Aro_2", shape = "Cylinder", size = {0.8, 1.62, 1.62}, center = {-6.6, 7.2, -4.65}, rot = {0, 90, 0}, color = "#E9DFC8", material = "Fabric", grupo = "Manga", rol = "manga", n = 2, desde = 4},
	{name = "Manga_Aro_3", shape = "Cylinder", size = {0.8, 1.34, 1.34}, center = {-6.6, 7.2, -3.7}, rot = {0, 90, 0}, color = "#9C5A3C", material = "Fabric", grupo = "Manga", rol = "manga", n = 3, desde = 4},
	{name = "Manga_Aro_4", shape = "Cylinder", size = {0.8, 1.06, 1.06}, center = {-6.6, 7.2, -2.75}, rot = {0, 90, 0}, color = "#E9DFC8", material = "Fabric", grupo = "Manga", rol = "manga", n = 4, desde = 4},
	{name = "Manga_Aro_5", shape = "Cylinder", size = {0.8, 0.78, 0.78}, center = {-6.6, 7.2, -1.8}, rot = {0, 90, 0}, color = "#9C5A3C", material = "Fabric", grupo = "Manga", rol = "manga", n = 5, desde = 4},
	{name = "Manga_Boca", shape = "Cylinder", size = {0.3, 2.2, 2.2}, center = {-6.6, 7.2, -6.25}, rot = {0, 90, 0}, color = "#B48F55", material = "Metal", grupo = "Manga", desde = 4},
	{name = "Manga_Mastil", shape = "Cylinder", size = {7.6, 0.28, 0.28}, center = {-6.6, 3.8, -6.8}, rot = {0, 0, 90}, color = "#674630", material = "Wood", grupo = "Manga", desde = 4},
	{name = "Baston", shape = "Cylinder", size = {6, 0.26, 0.26}, center = {-0.8, 3, -8}, rot = {0, 0, 90}, color = "#4E3424", material = "Wood", grupo = "Barlovento", desde = 4},
	{name = "Baston_Gancho", shape = "Block", size = {0.8, 0.2, 0.2}, center = {-0.4, 6, -8}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Barlovento", desde = 4},
	{name = "Farolito_Cuerpo", shape = "Cylinder", size = {0.9, 0.7, 0.7}, center = {0.2, 5, -8}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Barlovento", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 1, rango = 18, desde = 5}, desde = 4, est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#6F6962", "#FFE2A8"}, m = {"Fabric", "Fabric", "Fabric", "Fabric", "Fabric", "Neon"}}},
	{name = "Farolito_Tapa", shape = "Cylinder", size = {0.2, 0.9, 0.9}, center = {0.2, 5.5, -8}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Barlovento", desde = 4},
	{name = "Barometro_Esfera", shape = "Cylinder", size = {0.16, 1.1, 1.1}, center = {-0.8, 4.4, -7.8}, rot = {0, 90, 0}, color = "#EFE6CF", material = "SmoothPlastic", grupo = "Barlovento", desde = 4},
	{name = "Barometro_Aguja", shape = "Block", size = {0.04, 0.7, 0.06}, center = {-0.8, 4.4, -7.7}, rot = {0, 0, 35}, color = "#1F1A18", material = "SmoothPlastic", grupo = "Barlovento", desde = 4},
	{name = "Taburete", shape = "Cylinder", size = {0.5, 1.2, 1.2}, center = {3.6, 0.6, -4}, rot = {0, 0, 90}, color = "#4E3424", material = "Wood", grupo = "Barlovento", desde = 4},
	{name = "Mesa_Vientos", shape = "Cylinder", size = {0.25, 3, 3}, center = {6, 1.4, -2.2}, rot = {0, 0, 90}, color = "#674630", material = "Wood", grupo = "Barlovento", desde = 4},
	{name = "Mesa_Pata", shape = "Cylinder", size = {1.2, 0.5, 0.5}, center = {6, 0.7, -2.2}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Barlovento", desde = 4},
	{name = "Mapa_Vientos", shape = "Cylinder", size = {0.04, 2.4, 2.4}, center = {6, 1.56, -2.2}, rot = {0, 0, 90}, color = "#E3D3B0", material = "Fabric", grupo = "Barlovento", desde = 4},
	{name = "Mapa_Flecha", shape = "Block", size = {0.04, 0.1, 1.9}, center = {6, 1.6, -2.2}, rot = {0, 0, 0}, color = "#9C5A3C", material = "SmoothPlastic", grupo = "Barlovento", desde = 4},
	{name = "Mapa_Flecha_2", shape = "Block", size = {0.04, 0.1, 1.9}, center = {6, 1.6, -2.2}, rot = {0, 22.5, 0}, color = "#1F1A18", material = "SmoothPlastic", grupo = "Barlovento", desde = 4},
	{name = "Mapa_Flecha_3", shape = "Block", size = {0.04, 0.1, 1.9}, center = {6, 1.6, -2.2}, rot = {0, 45, 0}, color = "#9C5A3C", material = "SmoothPlastic", grupo = "Barlovento", desde = 4},
	{name = "Mapa_Flecha_4", shape = "Block", size = {0.04, 0.1, 1.9}, center = {6, 1.6, -2.2}, rot = {0, 67.5, 0}, color = "#1F1A18", material = "SmoothPlastic", grupo = "Barlovento", desde = 4},
	{name = "Mapa_Flecha_5", shape = "Block", size = {0.04, 0.1, 1.9}, center = {6, 1.6, -2.2}, rot = {0, 90, 0}, color = "#9C5A3C", material = "SmoothPlastic", grupo = "Barlovento", desde = 4},
	{name = "Mapa_Flecha_6", shape = "Block", size = {0.04, 0.1, 1.9}, center = {6, 1.6, -2.2}, rot = {0, 112.5, 0}, color = "#1F1A18", material = "SmoothPlastic", grupo = "Barlovento", desde = 4},
	{name = "Mapa_Flecha_7", shape = "Block", size = {0.04, 0.1, 1.9}, center = {6, 1.6, -2.2}, rot = {0, 135, 0}, color = "#9C5A3C", material = "SmoothPlastic", grupo = "Barlovento", desde = 4},
	{name = "Mapa_Flecha_8", shape = "Block", size = {0.04, 0.1, 1.9}, center = {6, 1.6, -2.2}, rot = {0, 157.5, 0}, color = "#1F1A18", material = "SmoothPlastic", grupo = "Barlovento", desde = 4},
	{name = "Termo", shape = "Cylinder", size = {0.7, 0.45, 0.45}, center = {6.9, 1.9, -2.9}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Barlovento", desde = 4},
	{name = "Banderola_Asta", shape = "Cylinder", size = {4.6, 0.2, 0.2}, center = {-7.2, 2.7, 8.9}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Banderolas", desde = 2},
	{name = "Banderola", shape = "Block", size = {1.8, 0.42, 0.06}, center = {-6.18, 4.5, 8.9}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Banderolas", n = 1, lista = "vientos", est = {c = {"#A29C95", "#7F8FB8"}}},
	{name = "Banderola_2", shape = "Block", size = {1.4, 0.42, 0.06}, center = {-6.38, 4.08, 8.9}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Banderolas", n = 1, lista = "vientos", est = {c = {"#A29C95", "#7F8FB8"}}},
	{name = "Banderola_3", shape = "Block", size = {1, 0.42, 0.06}, center = {-6.58, 3.66, 8.9}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Banderolas", n = 1, lista = "vientos", est = {c = {"#A29C95", "#7F8FB8"}}},
	{name = "Banderola_4", shape = "Block", size = {0.6, 0.42, 0.06}, center = {-6.78, 3.24, 8.9}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Banderolas", n = 1, lista = "vientos", est = {c = {"#A29C95", "#7F8FB8"}}},
	{name = "Banderola_Remate", shape = "Ball", size = {0.4, 0.4, 0.4}, center = {-7.2, 5.2, 8.9}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Banderolas", desde = 2},
	{name = "Banderola_Asta_2", shape = "Cylinder", size = {4.6, 0.2, 0.2}, center = {-3.6, 2.7, 8.9}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Banderolas", desde = 2},
	{name = "Banderola_5", shape = "Block", size = {1.8, 0.42, 0.06}, center = {-2.58, 4.5, 8.9}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Banderolas", n = 2, lista = "vientos", est = {c = {"#A29C95", "#CFE6F2"}}},
	{name = "Banderola_6", shape = "Block", size = {1.4, 0.42, 0.06}, center = {-2.78, 4.08, 8.9}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Banderolas", n = 2, lista = "vientos", est = {c = {"#A29C95", "#CFE6F2"}}},
	{name = "Banderola_7", shape = "Block", size = {1, 0.42, 0.06}, center = {-2.98, 3.66, 8.9}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Banderolas", n = 2, lista = "vientos", est = {c = {"#A29C95", "#CFE6F2"}}},
	{name = "Banderola_8", shape = "Block", size = {0.6, 0.42, 0.06}, center = {-3.18, 3.24, 8.9}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Banderolas", n = 2, lista = "vientos", est = {c = {"#A29C95", "#CFE6F2"}}},
	{name = "Banderola_Remate_2", shape = "Ball", size = {0.4, 0.4, 0.4}, center = {-3.6, 5.2, 8.9}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Banderolas", desde = 2},
	{name = "Banderola_Asta_3", shape = "Cylinder", size = {4.6, 0.2, 0.2}, center = {0, 2.7, 8.9}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Banderolas", desde = 2},
	{name = "Banderola_9", shape = "Block", size = {1.8, 0.42, 0.06}, center = {1.02, 4.5, 8.9}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Banderolas", n = 3, lista = "vientos", est = {c = {"#A29C95", "#7FD3E0"}}},
	{name = "Banderola_10", shape = "Block", size = {1.4, 0.42, 0.06}, center = {0.82, 4.08, 8.9}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Banderolas", n = 3, lista = "vientos", est = {c = {"#A29C95", "#7FD3E0"}}},
	{name = "Banderola_11", shape = "Block", size = {1, 0.42, 0.06}, center = {0.62, 3.66, 8.9}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Banderolas", n = 3, lista = "vientos", est = {c = {"#A29C95", "#7FD3E0"}}},
	{name = "Banderola_12", shape = "Block", size = {0.6, 0.42, 0.06}, center = {0.42, 3.24, 8.9}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Banderolas", n = 3, lista = "vientos", est = {c = {"#A29C95", "#7FD3E0"}}},
	{name = "Banderola_Remate_3", shape = "Ball", size = {0.4, 0.4, 0.4}, center = {0, 5.2, 8.9}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Banderolas", desde = 2},
	{name = "Banderola_Asta_4", shape = "Cylinder", size = {4.6, 0.2, 0.2}, center = {3.6, 2.7, 8.9}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Banderolas", desde = 2},
	{name = "Banderola_13", shape = "Block", size = {1.8, 0.42, 0.06}, center = {4.62, 4.5, 8.9}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Banderolas", n = 4, lista = "vientos", est = {c = {"#A29C95", "#6FD3B5"}}},
	{name = "Banderola_14", shape = "Block", size = {1.4, 0.42, 0.06}, center = {4.42, 4.08, 8.9}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Banderolas", n = 4, lista = "vientos", est = {c = {"#A29C95", "#6FD3B5"}}},
	{name = "Banderola_15", shape = "Block", size = {1, 0.42, 0.06}, center = {4.22, 3.66, 8.9}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Banderolas", n = 4, lista = "vientos", est = {c = {"#A29C95", "#6FD3B5"}}},
	{name = "Banderola_16", shape = "Block", size = {0.6, 0.42, 0.06}, center = {4.02, 3.24, 8.9}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Banderolas", n = 4, lista = "vientos", est = {c = {"#A29C95", "#6FD3B5"}}},
	{name = "Banderola_Remate_4", shape = "Ball", size = {0.4, 0.4, 0.4}, center = {3.6, 5.2, 8.9}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Banderolas", desde = 2},
	{name = "Banderola_Asta_5", shape = "Cylinder", size = {4.6, 0.2, 0.2}, center = {7.2, 2.7, 8.9}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Banderolas", desde = 2},
	{name = "Banderola_17", shape = "Block", size = {1.8, 0.42, 0.06}, center = {8.22, 4.5, 8.9}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Banderolas", n = 5, lista = "vientos", est = {c = {"#A29C95", "#E8E0D0"}}},
	{name = "Banderola_18", shape = "Block", size = {1.4, 0.42, 0.06}, center = {8.02, 4.08, 8.9}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Banderolas", n = 5, lista = "vientos", est = {c = {"#A29C95", "#E8E0D0"}}},
	{name = "Banderola_19", shape = "Block", size = {1, 0.42, 0.06}, center = {7.82, 3.66, 8.9}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Banderolas", n = 5, lista = "vientos", est = {c = {"#A29C95", "#E8E0D0"}}},
	{name = "Banderola_20", shape = "Block", size = {0.6, 0.42, 0.06}, center = {7.62, 3.24, 8.9}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Banderolas", n = 5, lista = "vientos", est = {c = {"#A29C95", "#E8E0D0"}}},
	{name = "Banderola_Remate_5", shape = "Ball", size = {0.4, 0.4, 0.4}, center = {7.2, 5.2, 8.9}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Banderolas", desde = 2},
	{name = "Faro_Zocalo", shape = "Cylinder", size = {3.2, 2.6, 2.6}, center = {3.2, 1.6, -9}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Faro", desde = 4},
	{name = "Faro_Fuste", shape = "Cylinder", size = {2.2, 1.8, 1.8}, center = {3.2, 4.1, -9}, rot = {0, 0, 90}, color = "#E2D6B8", material = "Slate", grupo = "Faro", desde = 4},
	{name = "Faro_Balcon", shape = "Cylinder", size = {0.3, 2.8, 2.8}, center = {3.2, 5.3, -9}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Faro", desde = 4},
	{name = "Faro_Linterna", shape = "Cylinder", size = {1.5, 1.4, 1.4}, center = {3.2, 6.2, -9}, rot = {0, 0, 90}, color = "#A29C95", material = "Glass", grupo = "Faro", luz = {tipo = "PointLight", color = "#FFE2A8", brillo = 1.4, rango = 34, desde = 5}, desde = 4, est = {c = {"#A29C95", "#A29C95", "#A29C95", "#A29C95", "#A29C95", "#F4D277"}, m = {"Glass", "Glass", "Glass", "Glass", "Glass", "Neon"}}},
	{name = "Faro_Techo", shape = "Cylinder", size = {0.9, 1.9, 1.9}, center = {3.2, 7.4, -9}, rot = {0, 0, 90}, color = "#3A2619", material = "Metal", grupo = "Faro", desde = 4},
	{name = "Faro_Remate", shape = "Ball", size = {0.5, 0.5, 0.5}, center = {3.2, 8.1, -9}, rot = {0, 0, 0}, color = "#CDAE72", material = "Metal", grupo = "Faro", desde = 4},
}

return Z

end)(SCRIPT)
MODS.ZonaFosoData = (function(script)
local require = function(x) return x end

-- ZonaFosoData (ModuleScript) · Mixing Line · La Última Nota · Lobby 2 · Zona · El Foso
-- Generado por lobby2/_gen/zona_foso.py. No editar a mano.
-- Marco LOCAL: origen = centro del suelo de la Galería, +Z hacia la escalera (Trampilla_Foso), puerta secreta al fondo (-Z). Estado global = StoryData.actosCompletos; se abre con desbloqueados.zona_foso.
-- lista faroles n=1..15 (juegos ganados); flag plano = Página 4: aparece la puerta secreta (mueve=puerta, sube Z.PUERTA.dy) y el pasillo hacia la Cámara del Eco; techo de fieltro (hasta 3) -> bóveda de estrellas (desde 4).
local Z = {}
Z.PARTES = 618
Z.CAJA = { {-12.9, -0.8, -42.05}, {12.9, 17.7, 47.4} }
Z.FAROLES = {{n = 1, lado = "oeste", z = 15, juego = "tablero"}, {n = 2, lado = "oeste", z = 9, juego = "ruleta"}, {n = 3, lado = "oeste", z = 3, juego = "diana"}, {n = 4, lado = "oeste", z = -3, juego = "dados"}, {n = 5, lado = "oeste", z = -9, juego = "abaco"}, {n = 6, lado = "oeste", z = -15, juego = "tablero"}, {n = 7, lado = "oeste", z = -21, juego = "ruleta"}, {n = 8, lado = "oeste", z = -27, juego = "diana"}, {n = 9, lado = "este", z = -24, juego = "dados"}, {n = 10, lado = "este", z = -18, juego = "abaco"}, {n = 11, lado = "este", z = -12, juego = "tablero"}, {n = 12, lado = "este", z = -6, juego = "ruleta"}, {n = 13, lado = "este", z = 0, juego = "diana"}, {n = 14, lado = "este", z = 6, juego = "dados"}, {n = 15, lado = "este", z = 12, juego = "abaco"}}
Z.ABRE = "zona_foso"
Z.PUERTA = {grupo = "puerta", dy = 8.8, dur = 3}
Z.TECHO = {derrite_desde = 4}
Z.anclas = {
	{name = "Farol_1", pos = {-8.7, 5.6, 15}, desc = "farol 1 de 15 (un juego ganado una vez)"},
	{name = "Farol_2", pos = {-8.7, 5.6, 9}, desc = "farol 2 de 15 (un juego ganado una vez)"},
	{name = "Farol_3", pos = {-8.7, 5.6, 3}, desc = "farol 3 de 15 (un juego ganado una vez)"},
	{name = "Farol_4", pos = {-8.7, 5.6, -3}, desc = "farol 4 de 15 (un juego ganado una vez)"},
	{name = "Farol_5", pos = {-8.7, 5.6, -9}, desc = "farol 5 de 15 (un juego ganado una vez)"},
	{name = "Farol_6", pos = {-8.7, 5.6, -15}, desc = "farol 6 de 15 (un juego ganado una vez)"},
	{name = "Farol_7", pos = {-8.7, 5.6, -21}, desc = "farol 7 de 15 (un juego ganado una vez)"},
	{name = "Farol_8", pos = {-8.7, 5.6, -27}, desc = "farol 8 de 15 (un juego ganado una vez)"},
	{name = "Farol_9", pos = {8.7, 5.6, -24}, desc = "farol 9 de 15 (un juego ganado una vez)"},
	{name = "Farol_10", pos = {8.7, 5.6, -18}, desc = "farol 10 de 15 (un juego ganado una vez)"},
	{name = "Farol_11", pos = {8.7, 5.6, -12}, desc = "farol 11 de 15 (un juego ganado una vez)"},
	{name = "Farol_12", pos = {8.7, 5.6, -6}, desc = "farol 12 de 15 (un juego ganado una vez)"},
	{name = "Farol_13", pos = {8.7, 5.6, 0}, desc = "farol 13 de 15 (un juego ganado una vez)"},
	{name = "Farol_14", pos = {8.7, 5.6, 6}, desc = "farol 14 de 15 (un juego ganado una vez)"},
	{name = "Farol_15", pos = {8.7, 5.6, 12}, desc = "farol 15 de 15 (un juego ganado una vez)"},
	{name = "Trampilla_Foso_Base", pos = {0, 16.9, 45.4}, mira = {0, 0, 0}, desc = "punto de encaje bajo la Trampilla_Foso del Escenario (Lobby 1)"},
	{name = "Escalera_Inicio", pos = {0, 14, 44.3}, mira = {0, 1.5, 22}, desc = "parte alta de la escalera"},
	{name = "Escalera_Fin", pos = {0, 1, 21}, mira = {0, 1.5, -32}, desc = "pie de la escalera, entrada a la Galería"},
	{name = "PuntoNPC_Cantera", pos = {7.2, 0, 11}, mira = {0, 1.5, 6}, desc = "Maruja Cantera recibe a la línea"},
	{name = "PuntoNPC_Tictac", pos = {-5.2, 0, 7.8}, mira = {-5.2, 1.8, 10}, desc = "Tictac, el autómata, junto a su mesa"},
	{name = "Plano_Marco", pos = {6.2, 4.6, 17.7}, mira = {6.2, 4.6, 24}, desc = "el plano que entrega Maruja (Página 4)"},
	{name = "Puerta_Eco", pos = {0, 0, -31.3}, mira = {0, 3, -40.5}, desc = "la puerta secreta de la Cámara del Eco"},
	{name = "Pasillo_Eco_Fin", pos = {0, 0, -41.3}, mira = {0, 2, -61.5}, desc = "fin del pasillo: aquí encaja la Cámara del Eco"},
	{name = "Camara_PG_Galeria", pos = {0, 6.5, 26}, mira = {0, 3.5, -20}, fov = 62, desc = "PG de la Galería desde la escalera"},
	{name = "Camara_Escalera", pos = {0, 15.4, 43.8}, mira = {0, 3, 18}, fov = 58, desc = "descenso por la escalera (C14)"},
	{name = "Camara_PM_Cantera", pos = {2.4, 2.8, 16}, mira = {7.2, 2.8, 11}, fov = 42, desc = "PM de Maruja Cantera"},
	{name = "Camara_Puerta", pos = {0, 3.4, -20.5}, mira = {0, 4, -32.5}, fov = 50, desc = "la puerta secreta de frente"},
	{name = "Camara_Picado_Galeria", pos = {0, 38, -5}, mira = {0, 0, -5.1}, fov = 60, desc = "picado cenital de toda la Galería"},
	{name = "Camara_Techo", pos = {0, 1.8, 16}, mira = {0, 11, -20}, fov = 58, desc = "plano al techo: el fieltro que se derrite (estado 4)"},
	{name = "VFX_Polvo_Foso", pos = {0, 9.5, -5}, desc = "motas de polvo que flotan"},
	{name = "VFX_Gotera", pos = {0, 10, 1}, desc = "goteras del fieltro derretido (estado 4)"},
	{name = "VFX_Puerta_Polvo", pos = {0, 0.2, -31.7}, desc = "polvo al abrirse la puerta"},
}
Z.parts = {
	{name = "Suelo_Losa", shape = "Block", size = {24, 0.8, 56}, center = {0, -0.4, -5}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Casco", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6C6258", "#7D7064"}}},
	{name = "Suelo_Loseta", shape = "Block", size = {2, 0.06, 2}, center = {-9, 0.03, -29}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_2", shape = "Block", size = {2, 0.06, 2}, center = {-9, 0.03, -17.8}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_3", shape = "Block", size = {2, 0.06, 2}, center = {-9, 0.03, -6.6}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_4", shape = "Block", size = {2, 0.06, 2}, center = {-9, 0.03, 4.6}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_5", shape = "Block", size = {2, 0.06, 2}, center = {-9, 0.03, 15.8}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_6", shape = "Block", size = {2, 0.06, 2}, center = {-7.2, 0.03, -23.4}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_7", shape = "Block", size = {2, 0.06, 2}, center = {-7.2, 0.03, -12.2}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_8", shape = "Block", size = {2, 0.06, 2}, center = {-7.2, 0.03, -1}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_9", shape = "Block", size = {2, 0.06, 2}, center = {-7.2, 0.03, 10.2}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_10", shape = "Block", size = {2, 0.06, 2}, center = {-5.4, 0.03, -29}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_11", shape = "Block", size = {2, 0.06, 2}, center = {-5.4, 0.03, -17.8}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_12", shape = "Block", size = {2, 0.06, 2}, center = {-5.4, 0.03, -6.6}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_13", shape = "Block", size = {2, 0.06, 2}, center = {-5.4, 0.03, 4.6}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_14", shape = "Block", size = {2, 0.06, 2}, center = {-5.4, 0.03, 15.8}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_15", shape = "Block", size = {2, 0.06, 2}, center = {-3.6, 0.03, -23.4}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_16", shape = "Block", size = {2, 0.06, 2}, center = {-3.6, 0.03, -12.2}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_17", shape = "Block", size = {2, 0.06, 2}, center = {-3.6, 0.03, -1}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_18", shape = "Block", size = {2, 0.06, 2}, center = {-3.6, 0.03, 10.2}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_19", shape = "Block", size = {2, 0.06, 2}, center = {-1.8, 0.03, -29}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_20", shape = "Block", size = {2, 0.06, 2}, center = {-1.8, 0.03, -17.8}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_21", shape = "Block", size = {2, 0.06, 2}, center = {-1.8, 0.03, -6.6}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_22", shape = "Block", size = {2, 0.06, 2}, center = {-1.8, 0.03, 4.6}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_23", shape = "Block", size = {2, 0.06, 2}, center = {-1.8, 0.03, 15.8}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_24", shape = "Block", size = {2, 0.06, 2}, center = {0, 0.03, -23.4}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_25", shape = "Block", size = {2, 0.06, 2}, center = {0, 0.03, -12.2}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_26", shape = "Block", size = {2, 0.06, 2}, center = {0, 0.03, -1}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_27", shape = "Block", size = {2, 0.06, 2}, center = {0, 0.03, 10.2}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_28", shape = "Block", size = {2, 0.06, 2}, center = {1.8, 0.03, -29}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_29", shape = "Block", size = {2, 0.06, 2}, center = {1.8, 0.03, -17.8}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_30", shape = "Block", size = {2, 0.06, 2}, center = {1.8, 0.03, -6.6}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_31", shape = "Block", size = {2, 0.06, 2}, center = {1.8, 0.03, 4.6}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_32", shape = "Block", size = {2, 0.06, 2}, center = {1.8, 0.03, 15.8}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_33", shape = "Block", size = {2, 0.06, 2}, center = {3.6, 0.03, -23.4}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_34", shape = "Block", size = {2, 0.06, 2}, center = {3.6, 0.03, -12.2}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_35", shape = "Block", size = {2, 0.06, 2}, center = {3.6, 0.03, -1}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_36", shape = "Block", size = {2, 0.06, 2}, center = {3.6, 0.03, 10.2}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_37", shape = "Block", size = {2, 0.06, 2}, center = {5.4, 0.03, -29}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_38", shape = "Block", size = {2, 0.06, 2}, center = {5.4, 0.03, -17.8}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_39", shape = "Block", size = {2, 0.06, 2}, center = {5.4, 0.03, -6.6}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_40", shape = "Block", size = {2, 0.06, 2}, center = {5.4, 0.03, 4.6}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_41", shape = "Block", size = {2, 0.06, 2}, center = {5.4, 0.03, 15.8}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_42", shape = "Block", size = {2, 0.06, 2}, center = {7.2, 0.03, -23.4}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_43", shape = "Block", size = {2, 0.06, 2}, center = {7.2, 0.03, -12.2}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_44", shape = "Block", size = {2, 0.06, 2}, center = {7.2, 0.03, -1}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_45", shape = "Block", size = {2, 0.06, 2}, center = {7.2, 0.03, 10.2}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_46", shape = "Block", size = {2, 0.06, 2}, center = {9, 0.03, -29}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_47", shape = "Block", size = {2, 0.06, 2}, center = {9, 0.03, -17.8}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_48", shape = "Block", size = {2, 0.06, 2}, center = {9, 0.03, -6.6}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_49", shape = "Block", size = {2, 0.06, 2}, center = {9, 0.03, 4.6}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Suelo_Loseta_50", shape = "Block", size = {2, 0.06, 2}, center = {9, 0.03, 15.8}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Suelo", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#8A7E70", "#98897A"}}},
	{name = "Hilo_Piso", shape = "Block", size = {0.5, 0.05, 50}, center = {0, 0.09, -6}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Suelo", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F6D58A", "#FFE9A6"}}},
	{name = "Pared_Lateral", shape = "Block", size = {1, 11, 54}, center = {-11.5, 5.5, -5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Casco", est = {c = {"#57524C", "#57524C", "#57524C", "#5F5750", "#6A6158", "#7A6E60"}}},
	{name = "Zocalo", shape = "Block", size = {0.5, 1.2, 54}, center = {-10.75, 0.6, -5}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Casco", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#675C50"}}},
	{name = "Cornisa", shape = "Block", size = {0.9, 0.7, 54}, center = {-10.55, 10.65, -5}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Casco", desde = 4},
	{name = "Pared_Lateral_2", shape = "Block", size = {1, 11, 54}, center = {11.5, 5.5, -5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Casco", est = {c = {"#57524C", "#57524C", "#57524C", "#5F5750", "#6A6158", "#7A6E60"}}},
	{name = "Zocalo_2", shape = "Block", size = {0.5, 1.2, 54}, center = {10.75, 0.6, -5}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Casco", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#675C50"}}},
	{name = "Cornisa_2", shape = "Block", size = {0.9, 0.7, 54}, center = {10.55, 10.65, -5}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Casco", desde = 4},
	{name = "Pared_Fondo", shape = "Block", size = {8.5, 11, 1}, center = {-7.25, 5.5, -32.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Casco", est = {c = {"#57524C", "#57524C", "#57524C", "#5F5750", "#6A6158", "#7A6E60"}}},
	{name = "Pared_Fondo_2", shape = "Block", size = {8.5, 11, 1}, center = {7.25, 5.5, -32.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Casco", est = {c = {"#57524C", "#57524C", "#57524C", "#5F5750", "#6A6158", "#7A6E60"}}},
	{name = "Pared_Fondo_Dintel", shape = "Block", size = {6, 2.4, 1}, center = {0, 9.8, -32.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Casco", est = {c = {"#57524C", "#57524C", "#57524C", "#5F5750", "#6A6158", "#7A6E60"}}},
	{name = "Pared_Fondo_Lat", shape = "Block", size = {2.4, 11, 1}, center = {-11.7, 5.5, -32.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Casco", est = {c = {"#57524C", "#57524C", "#57524C", "#5F5750", "#6A6158", "#7A6E60"}}},
	{name = "Pared_Fondo_Lat_2", shape = "Block", size = {2.4, 11, 1}, center = {11.7, 5.5, -32.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Casco", est = {c = {"#57524C", "#57524C", "#57524C", "#5F5750", "#6A6158", "#7A6E60"}}},
	{name = "Pared_Escalera", shape = "Block", size = {7, 11, 1}, center = {-7.5, 5.5, 22.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Casco", est = {c = {"#57524C", "#57524C", "#57524C", "#5F5750", "#6A6158", "#7A6E60"}}},
	{name = "Pared_Escalera_2", shape = "Block", size = {7, 11, 1}, center = {7.5, 5.5, 22.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Casco", est = {c = {"#57524C", "#57524C", "#57524C", "#5F5750", "#6A6158", "#7A6E60"}}},
	{name = "Pared_Escalera_Dintel", shape = "Block", size = {8, 3, 1}, center = {0, 9.5, 22.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Casco", est = {c = {"#57524C", "#57524C", "#57524C", "#5F5750", "#6A6158", "#7A6E60"}}},
	{name = "Techo_Losa", shape = "Block", size = {25, 1.2, 57}, center = {0, 11.6, -5}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Casco", est = {c = {"#57524C", "#57524C", "#57524C", "#5F5750", "#6A6158", "#7A6E60"}}},
	{name = "Techo_Fieltro", shape = "Block", size = {21.6, 0.5, 9.6}, center = {0, 10.25, -26.6}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Pliegue", shape = "Block", size = {1.294, 1.502, 4.627}, center = {-2.572, 8.978, -27.406}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Pliegue_2", shape = "Block", size = {1.646, 1.629, 3.215}, center = {-6.018, 9.156, -26.294}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Pliegue_3", shape = "Block", size = {1.596, 1.448, 3.558}, center = {-9.327, 8.731, -26.137}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Pliegue_4", shape = "Block", size = {1.13, 1.642, 4.392}, center = {2.633, 9.049, -26.356}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Pliegue_5", shape = "Block", size = {1.285, 2.832, 3.452}, center = {6.182, 8.917, -27.366}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Pliegue_6", shape = "Block", size = {1.527, 2.329, 4.548}, center = {9.196, 8.981, -24.937}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Techo_Fieltro_2", shape = "Block", size = {21.6, 0.5, 9.6}, center = {0, 10.25, -15.8}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Pliegue_7", shape = "Block", size = {1.451, 2.106, 3.749}, center = {-3.294, 8.881, -17.335}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Pliegue_8", shape = "Block", size = {1.28, 2.19, 3.859}, center = {-6.049, 8.935, -18.361}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Pliegue_9", shape = "Block", size = {1.351, 2.714, 3.38}, center = {-9.189, 9.276, -14.791}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Pliegue_10", shape = "Block", size = {1.444, 2.951, 3.784}, center = {3.195, 8.943, -15.321}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Pliegue_11", shape = "Block", size = {1.141, 1.387, 3.675}, center = {6.297, 9.261, -14.413}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Pliegue_12", shape = "Block", size = {1.488, 3.186, 5.055}, center = {8.985, 9.069, -14.788}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Techo_Fieltro_3", shape = "Block", size = {21.6, 0.5, 9.6}, center = {0, 10.25, -5}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Pliegue_13", shape = "Block", size = {1.664, 1.911, 4.527}, center = {-2.994, 9.169, -6.275}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Pliegue_14", shape = "Block", size = {1.249, 1.982, 5.179}, center = {-5.681, 9.03, -4.703}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Pliegue_15", shape = "Block", size = {1.592, 2.928, 3.696}, center = {-9.115, 9.085, -2.695}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Pliegue_16", shape = "Block", size = {1.191, 1.552, 3.58}, center = {2.733, 9.009, -4.465}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Pliegue_17", shape = "Block", size = {1.269, 1.491, 4.336}, center = {6.21, 9.109, -7.247}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Pliegue_18", shape = "Block", size = {1.67, 2.51, 4.849}, center = {9.157, 8.777, -2.289}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Techo_Fieltro_4", shape = "Block", size = {21.6, 0.5, 9.6}, center = {0, 10.25, 5.8}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Pliegue_19", shape = "Block", size = {1.579, 1.985, 3.997}, center = {-2.604, 8.919, 3.173}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Pliegue_20", shape = "Block", size = {1.691, 2.081, 3.275}, center = {-6.201, 9.239, 6.201}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Pliegue_21", shape = "Block", size = {1.161, 1.927, 3.064}, center = {-9.574, 8.932, 3.691}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Pliegue_22", shape = "Block", size = {1.673, 2.405, 4.185}, center = {2.615, 9.007, 8.667}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Pliegue_23", shape = "Block", size = {1.39, 1.372, 3.255}, center = {5.943, 9.141, 7.773}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Pliegue_24", shape = "Block", size = {1.41, 1.61, 5.38}, center = {9.062, 8.886, 8.285}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Techo_Fieltro_5", shape = "Block", size = {21.6, 0.5, 9.6}, center = {0, 10.25, 16.6}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Pliegue_25", shape = "Block", size = {1.279, 2.486, 3.228}, center = {-3.345, 8.989, 19.05}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Pliegue_26", shape = "Block", size = {1.563, 2.265, 4.948}, center = {-5.93, 9.166, 18.469}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Pliegue_27", shape = "Block", size = {1.584, 2.837, 4.85}, center = {-8.927, 8.989, 15.733}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Pliegue_28", shape = "Block", size = {1.694, 2.78, 4.181}, center = {2.694, 8.937, 15.666}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Pliegue_29", shape = "Block", size = {1.693, 3.11, 3.912}, center = {5.82, 9.164, 14.78}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Pliegue_30", shape = "Block", size = {1.39, 3.17, 4.526}, center = {8.702, 8.754, 15.664}, rot = {0, 0, 0}, color = "#8E8882", material = "Fabric", grupo = "TechoFieltro", hasta = 3},
	{name = "Boveda_Costilla", shape = "Block", size = {21.6, 0.9, 1.3}, center = {0, 10.5, -28.5}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Boveda", desde = 4},
	{name = "Boveda_Costilla_Oro", shape = "Block", size = {21.6, 0.14, 0.4}, center = {0, 10, -28.5}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Boveda", desde = 4, est = {c = {"#B48F55", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#E2B84A"}}},
	{name = "Boveda_Costilla_2", shape = "Block", size = {21.6, 0.9, 1.3}, center = {0, 10.5, -20}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Boveda", desde = 4},
	{name = "Boveda_Costilla_Oro_2", shape = "Block", size = {21.6, 0.14, 0.4}, center = {0, 10, -20}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Boveda", desde = 4, est = {c = {"#B48F55", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#E2B84A"}}},
	{name = "Boveda_Costilla_3", shape = "Block", size = {21.6, 0.9, 1.3}, center = {0, 10.5, -11.5}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Boveda", desde = 4},
	{name = "Boveda_Costilla_Oro_3", shape = "Block", size = {21.6, 0.14, 0.4}, center = {0, 10, -11.5}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Boveda", desde = 4, est = {c = {"#B48F55", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#E2B84A"}}},
	{name = "Boveda_Costilla_4", shape = "Block", size = {21.6, 0.9, 1.3}, center = {0, 10.5, -3}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Boveda", desde = 4},
	{name = "Boveda_Costilla_Oro_4", shape = "Block", size = {21.6, 0.14, 0.4}, center = {0, 10, -3}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Boveda", desde = 4, est = {c = {"#B48F55", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#E2B84A"}}},
	{name = "Boveda_Costilla_5", shape = "Block", size = {21.6, 0.9, 1.3}, center = {0, 10.5, 5.5}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Boveda", desde = 4},
	{name = "Boveda_Costilla_Oro_5", shape = "Block", size = {21.6, 0.14, 0.4}, center = {0, 10, 5.5}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Boveda", desde = 4, est = {c = {"#B48F55", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#E2B84A"}}},
	{name = "Boveda_Costilla_6", shape = "Block", size = {21.6, 0.9, 1.3}, center = {0, 10.5, 14}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Boveda", desde = 4},
	{name = "Boveda_Costilla_Oro_6", shape = "Block", size = {21.6, 0.14, 0.4}, center = {0, 10, 14}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Boveda", desde = 4, est = {c = {"#B48F55", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#E2B84A"}}},
	{name = "Boveda_Costilla_7", shape = "Block", size = {21.6, 0.9, 1.3}, center = {0, 10.5, 22.5}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Boveda", desde = 4},
	{name = "Boveda_Costilla_Oro_7", shape = "Block", size = {21.6, 0.14, 0.4}, center = {0, 10, 22.5}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Boveda", desde = 4, est = {c = {"#B48F55", "#B48F55", "#B48F55", "#B48F55", "#B48F55", "#E2B84A"}}},
	{name = "Estrella", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-8.304, 10.95, 3.35}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_2", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {8.196, 10.95, 9.68}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_3", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {5.003, 10.95, -6.142}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_4", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-6.43, 10.95, 10.035}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_5", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-3.35, 10.95, 10.643}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_6", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {9.433, 10.95, -10.416}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_7", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-1.972, 10.95, 18.233}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_8", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {4.496, 10.95, -22.16}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_9", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-7.459, 10.95, -23.14}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_10", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {8.097, 10.95, 10.938}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_11", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-7.077, 10.95, 11.979}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_12", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {9.606, 10.95, 3.178}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_13", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-2.992, 10.95, -2.47}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_14", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-7.38, 10.95, -30.259}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_15", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {9.418, 10.95, 2.783}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_16", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {0.532, 10.95, 17.548}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_17", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-1.324, 10.95, 14.331}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_18", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {6.523, 10.95, -20.026}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_19", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-4.963, 10.95, -15.766}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_20", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-5.189, 10.95, -0.505}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_21", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-4.813, 10.95, -9.211}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_22", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-7.379, 10.95, 16.321}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_23", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-2.924, 10.95, -7.176}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_24", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {1.667, 10.95, 16.023}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_25", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-1.587, 10.95, 16.721}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_26", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {0.033, 10.95, -3.345}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_27", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {0.47, 10.95, -30.027}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_28", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-1.198, 10.95, -21.478}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_29", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-9.921, 10.95, 10.557}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_30", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-6.553, 10.95, -6.378}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_31", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {4.504, 10.95, -2.063}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_32", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-3.48, 10.95, -4.046}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_33", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {1.109, 10.95, 9.782}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_34", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-7.878, 10.95, -1.865}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_35", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-5.03, 10.95, -16.6}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_36", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {5.445, 10.95, -4.599}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_37", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {1.235, 10.95, 8.52}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_38", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {8.25, 10.95, -7.951}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_39", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {2.251, 10.95, -4.711}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_40", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {0.243, 10.95, 5.022}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_41", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-0.953, 10.95, -3.269}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_42", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-0.439, 10.95, 17.958}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_43", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {3.984, 10.95, 14.58}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_44", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {8.844, 10.95, -17.501}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_45", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {1.19, 10.95, 18.05}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Estrella_46", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {6.8, 10.95, -23.869}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Boveda", desde = 4, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#F4D277", "#F2D480", "#FFF1B8"}}},
	{name = "Nicho_Pilastra", shape = "Block", size = {1.1, 7.2, 1.1}, center = {-10.45, 3.6, 12.8}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Pilastra_2", shape = "Block", size = {1.1, 7.2, 1.1}, center = {-10.45, 3.6, 17.2}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Dintel", shape = "Block", size = {1.1, 1, 5.6}, center = {-10.45, 7.7, 15}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Fondo", shape = "Block", size = {0.2, 6.4, 3.4}, center = {-10.6, 3.5, 15}, rot = {0, 0, 0}, color = "#2D2622", material = "Slate", grupo = "Nichos"},
	{name = "Nicho_Placa", shape = "Block", size = {0.12, 0.8, 1.6}, center = {-10.48, 7.2, 15}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Nichos", desde = 4},
	{name = "Nicho_Numero", shape = "Block", size = {0.1, 0.4, 0.19}, center = {-10.4, 7.2, 15}, rot = {0, 0, 0}, color = "#1F1A18", material = "Metal", grupo = "Nichos", desde = 4},
	{name = "Juego_Tablero_Mesa", shape = "Block", size = {2.8, 0.25, 2.8}, center = {-9.1, 1.55, 15}, rot = {0, 0, 0}, color = "#674630", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Pata", shape = "Block", size = {0.25, 1.5, 0.25}, center = {-10.3, 0.75, 13.8}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Pata_2", shape = "Block", size = {0.25, 1.5, 0.25}, center = {-10.3, 0.75, 16.2}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Pata_3", shape = "Block", size = {0.25, 1.5, 0.25}, center = {-7.9, 0.75, 13.8}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Pata_4", shape = "Block", size = {0.25, 1.5, 0.25}, center = {-7.9, 0.75, 16.2}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Fondo", shape = "Block", size = {2.3, 0.08, 2.3}, center = {-9.1, 1.7, 15}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Casilla", shape = "Block", size = {0.54, 0.05, 0.54}, center = {-9.96, 1.76, 14.715}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Casilla_2", shape = "Block", size = {0.54, 0.05, 0.54}, center = {-9.96, 1.76, 15.865}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Casilla_3", shape = "Block", size = {0.54, 0.05, 0.54}, center = {-9.385, 1.76, 14.14}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Casilla_4", shape = "Block", size = {0.54, 0.05, 0.54}, center = {-9.385, 1.76, 15.29}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Casilla_5", shape = "Block", size = {0.54, 0.05, 0.54}, center = {-8.81, 1.76, 14.715}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Casilla_6", shape = "Block", size = {0.54, 0.05, 0.54}, center = {-8.81, 1.76, 15.865}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Casilla_7", shape = "Block", size = {0.54, 0.05, 0.54}, center = {-8.235, 1.76, 14.14}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Casilla_8", shape = "Block", size = {0.54, 0.05, 0.54}, center = {-8.235, 1.76, 15.29}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Ficha", shape = "Cylinder", size = {0.8, 0.5, 0.5}, center = {-9.4, 2.2, 15.3}, rot = {0, 0, 90}, color = "#E2D6B8", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Ficha_2", shape = "Cylinder", size = {0.8, 0.5, 0.5}, center = {-8.8, 2.2, 14.7}, rot = {0, 0, 90}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Farol_Cuerda", shape = "Block", size = {0.08, 1.6, 0.08}, center = {-8.7, 7.4, 15}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Faroles"},
	{name = "Farol_Tapa", shape = "Cylinder", size = {0.14, 1.2, 1.2}, center = {-8.7, 6.62, 15}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Faroles"},
	{name = "Farol_Cuerpo", shape = "Cylinder", size = {1.4, 1.1, 1.1}, center = {-8.7, 5.6, 15}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Faroles", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 1, rango = 16, desde = 1}, n = 1, lista = "faroles", est = {c = {"#6F6962", "#FFE2A8"}, m = {"Fabric", "Neon"}}},
	{name = "Farol_Base", shape = "Cylinder", size = {0.14, 1.2, 1.2}, center = {-8.7, 4.82, 15}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Faroles"},
	{name = "Nicho_Pilastra_3", shape = "Block", size = {1.1, 7.2, 1.1}, center = {-10.45, 3.6, 6.8}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Pilastra_4", shape = "Block", size = {1.1, 7.2, 1.1}, center = {-10.45, 3.6, 11.2}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Dintel_2", shape = "Block", size = {1.1, 1, 5.6}, center = {-10.45, 7.7, 9}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Fondo_2", shape = "Block", size = {0.2, 6.4, 3.4}, center = {-10.6, 3.5, 9}, rot = {0, 0, 0}, color = "#2D2622", material = "Slate", grupo = "Nichos"},
	{name = "Nicho_Placa_2", shape = "Block", size = {0.12, 0.8, 1.6}, center = {-10.48, 7.2, 9}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Nichos", desde = 4},
	{name = "Nicho_Numero_2", shape = "Block", size = {0.1, 0.4, 0.24}, center = {-10.4, 7.2, 9}, rot = {0, 0, 0}, color = "#1F1A18", material = "Metal", grupo = "Nichos", desde = 4},
	{name = "Juego_Ruleta_Pie", shape = "Cylinder", size = {1.5, 1, 1}, center = {-9.1, 0.75, 9}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Ruleta_Disco", shape = "Cylinder", size = {0.3, 3, 3}, center = {-9.1, 1.65, 9}, rot = {0, 0, 90}, color = "#7E2E25", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Ruleta_Aro", shape = "Cylinder", size = {0.2, 3.3, 3.3}, center = {-9.1, 1.5, 9}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Ruleta_Radio", shape = "Block", size = {0.12, 0.08, 2.8}, center = {-9.1, 1.84, 9}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Ruleta_Radio_2", shape = "Block", size = {0.12, 0.08, 2.8}, center = {-9.1, 1.84, 9}, rot = {0, 30, 0}, color = "#E2B84A", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Ruleta_Radio_3", shape = "Block", size = {0.12, 0.08, 2.8}, center = {-9.1, 1.84, 9}, rot = {0, 60, 0}, color = "#E2B84A", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Ruleta_Radio_4", shape = "Block", size = {0.12, 0.08, 2.8}, center = {-9.1, 1.84, 9}, rot = {0, 90, 0}, color = "#E2B84A", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Ruleta_Radio_5", shape = "Block", size = {0.12, 0.08, 2.8}, center = {-9.1, 1.84, 9}, rot = {0, 120, 0}, color = "#E2B84A", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Ruleta_Radio_6", shape = "Block", size = {0.12, 0.08, 2.8}, center = {-9.1, 1.84, 9}, rot = {0, 150, 0}, color = "#E2B84A", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Ruleta_Bola", shape = "Ball", size = {0.35, 0.35, 0.35}, center = {-8.2, 1.95, 9.5}, rot = {0, 0, 0}, color = "#EFE6CF", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Farol_Cuerda_2", shape = "Block", size = {0.08, 1.6, 0.08}, center = {-8.7, 7.4, 9}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Faroles"},
	{name = "Farol_Tapa_2", shape = "Cylinder", size = {0.14, 1.2, 1.2}, center = {-8.7, 6.62, 9}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Faroles"},
	{name = "Farol_Cuerpo_2", shape = "Cylinder", size = {1.4, 1.1, 1.1}, center = {-8.7, 5.6, 9}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Faroles", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 1, rango = 16, desde = 1}, n = 2, lista = "faroles", est = {c = {"#6F6962", "#FFE2A8"}, m = {"Fabric", "Neon"}}},
	{name = "Farol_Base_2", shape = "Cylinder", size = {0.14, 1.2, 1.2}, center = {-8.7, 4.82, 9}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Faroles"},
	{name = "Nicho_Pilastra_5", shape = "Block", size = {1.1, 7.2, 1.1}, center = {-10.45, 3.6, 0.8}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Pilastra_6", shape = "Block", size = {1.1, 7.2, 1.1}, center = {-10.45, 3.6, 5.2}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Dintel_3", shape = "Block", size = {1.1, 1, 5.6}, center = {-10.45, 7.7, 3}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Fondo_3", shape = "Block", size = {0.2, 6.4, 3.4}, center = {-10.6, 3.5, 3}, rot = {0, 0, 0}, color = "#2D2622", material = "Slate", grupo = "Nichos"},
	{name = "Nicho_Placa_3", shape = "Block", size = {0.12, 0.8, 1.6}, center = {-10.48, 7.2, 3}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Nichos", desde = 4},
	{name = "Nicho_Numero_3", shape = "Block", size = {0.1, 0.4, 0.29}, center = {-10.4, 7.2, 3}, rot = {0, 0, 0}, color = "#1F1A18", material = "Metal", grupo = "Nichos", desde = 4},
	{name = "Juego_Diana", shape = "Cylinder", size = {0.14, 3.2, 3.2}, center = {-10.38, 3.2, 3}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Diana_2", shape = "Cylinder", size = {0.19, 2.5, 2.5}, center = {-10.35, 3.2, 3}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Diana_3", shape = "Cylinder", size = {0.24, 1.8, 1.8}, center = {-10.32, 3.2, 3}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Diana_4", shape = "Cylinder", size = {0.29, 1.1, 1.1}, center = {-10.29, 3.2, 3}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Diana_5", shape = "Cylinder", size = {0.34, 0.5, 0.5}, center = {-10.26, 3.2, 3}, rot = {0, 0, 0}, color = "#E2B84A", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Diana_Dardo", shape = "Block", size = {0.9, 0.08, 0.08}, center = {-9.9, 3.1, 2.3}, rot = {0, 0, -8}, color = "#B48F55", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Diana_Dardo_2", shape = "Block", size = {0.9, 0.08, 0.08}, center = {-9.9, 4.1, 3.7}, rot = {0, 0, 8}, color = "#B48F55", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Diana_Linea", shape = "Block", size = {0.3, 0.06, 2}, center = {-9.1, 0.03, 3}, rot = {0, 0, 0}, color = "#E2B84A", material = "Wood", grupo = "Juegos"},
	{name = "Farol_Cuerda_3", shape = "Block", size = {0.08, 1.6, 0.08}, center = {-8.7, 7.4, 3}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Faroles"},
	{name = "Farol_Tapa_3", shape = "Cylinder", size = {0.14, 1.2, 1.2}, center = {-8.7, 6.62, 3}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Faroles"},
	{name = "Farol_Cuerpo_3", shape = "Cylinder", size = {1.4, 1.1, 1.1}, center = {-8.7, 5.6, 3}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Faroles", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 1, rango = 16, desde = 1}, n = 3, lista = "faroles", est = {c = {"#6F6962", "#FFE2A8"}, m = {"Fabric", "Neon"}}},
	{name = "Farol_Base_3", shape = "Cylinder", size = {0.14, 1.2, 1.2}, center = {-8.7, 4.82, 3}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Faroles"},
	{name = "Nicho_Pilastra_7", shape = "Block", size = {1.1, 7.2, 1.1}, center = {-10.45, 3.6, -5.2}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Pilastra_8", shape = "Block", size = {1.1, 7.2, 1.1}, center = {-10.45, 3.6, -0.8}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Dintel_4", shape = "Block", size = {1.1, 1, 5.6}, center = {-10.45, 7.7, -3}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Fondo_4", shape = "Block", size = {0.2, 6.4, 3.4}, center = {-10.6, 3.5, -3}, rot = {0, 0, 0}, color = "#2D2622", material = "Slate", grupo = "Nichos"},
	{name = "Nicho_Placa_4", shape = "Block", size = {0.12, 0.8, 1.6}, center = {-10.48, 7.2, -3}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Nichos", desde = 4},
	{name = "Nicho_Numero_4", shape = "Block", size = {0.1, 0.4, 0.14}, center = {-10.4, 7.2, -3}, rot = {0, 0, 0}, color = "#1F1A18", material = "Metal", grupo = "Nichos", desde = 4},
	{name = "Juego_Dados_Pie", shape = "Cylinder", size = {1.4, 1.8, 1.8}, center = {-9.1, 0.7, -3}, rot = {0, 0, 90}, color = "#674630", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Dados_Tapete", shape = "Block", size = {2.2, 0.1, 2.2}, center = {-9.1, 1.45, -3}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Juegos"},
	{name = "Juego_Dado", shape = "Block", size = {0.7, 0.7, 0.7}, center = {-9.5, 1.9, -3.3}, rot = {0, 25, 0}, color = "#EFE6CF", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Dado_2", shape = "Block", size = {0.7, 0.7, 0.7}, center = {-8.65, 1.9, -2.6}, rot = {0, 58, 0}, color = "#EFE6CF", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Dado_Punto", shape = "Ball", size = {0.12, 0.12, 0.12}, center = {-9.5, 2.28, -3.3}, rot = {0, 0, 0}, color = "#1F1A18", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Dado_Punto_2", shape = "Ball", size = {0.12, 0.12, 0.12}, center = {-8.65, 2.28, -2.6}, rot = {0, 0, 0}, color = "#1F1A18", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Farol_Cuerda_4", shape = "Block", size = {0.08, 1.6, 0.08}, center = {-8.7, 7.4, -3}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Faroles"},
	{name = "Farol_Tapa_4", shape = "Cylinder", size = {0.14, 1.2, 1.2}, center = {-8.7, 6.62, -3}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Faroles"},
	{name = "Farol_Cuerpo_4", shape = "Cylinder", size = {1.4, 1.1, 1.1}, center = {-8.7, 5.6, -3}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Faroles", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 1, rango = 16, desde = 1}, n = 4, lista = "faroles", est = {c = {"#6F6962", "#FFE2A8"}, m = {"Fabric", "Neon"}}},
	{name = "Farol_Base_4", shape = "Cylinder", size = {0.14, 1.2, 1.2}, center = {-8.7, 4.82, -3}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Faroles"},
	{name = "Nicho_Pilastra_9", shape = "Block", size = {1.1, 7.2, 1.1}, center = {-10.45, 3.6, -11.2}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Pilastra_10", shape = "Block", size = {1.1, 7.2, 1.1}, center = {-10.45, 3.6, -6.8}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Dintel_5", shape = "Block", size = {1.1, 1, 5.6}, center = {-10.45, 7.7, -9}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Fondo_5", shape = "Block", size = {0.2, 6.4, 3.4}, center = {-10.6, 3.5, -9}, rot = {0, 0, 0}, color = "#2D2622", material = "Slate", grupo = "Nichos"},
	{name = "Nicho_Placa_5", shape = "Block", size = {0.12, 0.8, 1.6}, center = {-10.48, 7.2, -9}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Nichos", desde = 4},
	{name = "Nicho_Numero_5", shape = "Block", size = {0.1, 0.4, 0.19}, center = {-10.4, 7.2, -9}, rot = {0, 0, 0}, color = "#1F1A18", material = "Metal", grupo = "Nichos", desde = 4},
	{name = "Juego_Abaco_Base", shape = "Block", size = {1, 0.3, 3}, center = {-9.1, 0.15, -9}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Abaco_Poste", shape = "Block", size = {0.3, 3.2, 0.3}, center = {-9.1, 1.9, -10.35}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Abaco_Poste_2", shape = "Block", size = {0.3, 3.2, 0.3}, center = {-9.1, 1.9, -7.65}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Abaco_Varilla", shape = "Block", size = {0.1, 0.1, 2.6}, center = {-9.1, 0.9, -9}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {-9.1, 0.9, -9.9}, rot = {0, 0, 0}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_2", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {-9.1, 0.9, -9.4}, rot = {0, 0, 0}, color = "#E2B84A", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_3", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {-9.1, 0.9, -8.9}, rot = {0, 0, 0}, color = "#EFE6CF", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Varilla_2", shape = "Block", size = {0.1, 0.1, 2.6}, center = {-9.1, 1.4, -9}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_4", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {-9.1, 1.4, -9.1}, rot = {0, 0, 0}, color = "#E2B84A", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_5", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {-9.1, 1.4, -8.6}, rot = {0, 0, 0}, color = "#EFE6CF", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_6", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {-9.1, 1.4, -8.1}, rot = {0, 0, 0}, color = "#7E2E25", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Varilla_3", shape = "Block", size = {0.1, 0.1, 2.6}, center = {-9.1, 1.9, -9}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_7", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {-9.1, 1.9, -9.9}, rot = {0, 0, 0}, color = "#EFE6CF", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_8", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {-9.1, 1.9, -9.4}, rot = {0, 0, 0}, color = "#7E2E25", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_9", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {-9.1, 1.9, -8.9}, rot = {0, 0, 0}, color = "#CDAE72", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Varilla_4", shape = "Block", size = {0.1, 0.1, 2.6}, center = {-9.1, 2.4, -9}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_10", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {-9.1, 2.4, -9.1}, rot = {0, 0, 0}, color = "#7E2E25", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_11", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {-9.1, 2.4, -8.6}, rot = {0, 0, 0}, color = "#CDAE72", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_12", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {-9.1, 2.4, -8.1}, rot = {0, 0, 0}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Varilla_5", shape = "Block", size = {0.1, 0.1, 2.6}, center = {-9.1, 2.9, -9}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_13", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {-9.1, 2.9, -9.9}, rot = {0, 0, 0}, color = "#CDAE72", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_14", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {-9.1, 2.9, -9.4}, rot = {0, 0, 0}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_15", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {-9.1, 2.9, -8.9}, rot = {0, 0, 0}, color = "#E2B84A", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Farol_Cuerda_5", shape = "Block", size = {0.08, 1.6, 0.08}, center = {-8.7, 7.4, -9}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Faroles"},
	{name = "Farol_Tapa_5", shape = "Cylinder", size = {0.14, 1.2, 1.2}, center = {-8.7, 6.62, -9}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Faroles"},
	{name = "Farol_Cuerpo_5", shape = "Cylinder", size = {1.4, 1.1, 1.1}, center = {-8.7, 5.6, -9}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Faroles", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 1, rango = 16, desde = 1}, n = 5, lista = "faroles", est = {c = {"#6F6962", "#FFE2A8"}, m = {"Fabric", "Neon"}}},
	{name = "Farol_Base_5", shape = "Cylinder", size = {0.14, 1.2, 1.2}, center = {-8.7, 4.82, -9}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Faroles"},
	{name = "Nicho_Pilastra_11", shape = "Block", size = {1.1, 7.2, 1.1}, center = {-10.45, 3.6, -17.2}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Pilastra_12", shape = "Block", size = {1.1, 7.2, 1.1}, center = {-10.45, 3.6, -12.8}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Dintel_6", shape = "Block", size = {1.1, 1, 5.6}, center = {-10.45, 7.7, -15}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Fondo_6", shape = "Block", size = {0.2, 6.4, 3.4}, center = {-10.6, 3.5, -15}, rot = {0, 0, 0}, color = "#2D2622", material = "Slate", grupo = "Nichos"},
	{name = "Nicho_Placa_6", shape = "Block", size = {0.12, 0.8, 1.6}, center = {-10.48, 7.2, -15}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Nichos", desde = 4},
	{name = "Nicho_Numero_6", shape = "Block", size = {0.1, 0.4, 0.24}, center = {-10.4, 7.2, -15}, rot = {0, 0, 0}, color = "#1F1A18", material = "Metal", grupo = "Nichos", desde = 4},
	{name = "Juego_Tablero_Mesa_2", shape = "Block", size = {2.8, 0.25, 2.8}, center = {-9.1, 1.55, -15}, rot = {0, 0, 0}, color = "#674630", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Pata_5", shape = "Block", size = {0.25, 1.5, 0.25}, center = {-10.3, 0.75, -16.2}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Pata_6", shape = "Block", size = {0.25, 1.5, 0.25}, center = {-10.3, 0.75, -13.8}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Pata_7", shape = "Block", size = {0.25, 1.5, 0.25}, center = {-7.9, 0.75, -16.2}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Pata_8", shape = "Block", size = {0.25, 1.5, 0.25}, center = {-7.9, 0.75, -13.8}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Fondo_2", shape = "Block", size = {2.3, 0.08, 2.3}, center = {-9.1, 1.7, -15}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Casilla_9", shape = "Block", size = {0.54, 0.05, 0.54}, center = {-9.96, 1.76, -15.285}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Casilla_10", shape = "Block", size = {0.54, 0.05, 0.54}, center = {-9.96, 1.76, -14.135}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Casilla_11", shape = "Block", size = {0.54, 0.05, 0.54}, center = {-9.385, 1.76, -15.86}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Casilla_12", shape = "Block", size = {0.54, 0.05, 0.54}, center = {-9.385, 1.76, -14.71}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Casilla_13", shape = "Block", size = {0.54, 0.05, 0.54}, center = {-8.81, 1.76, -15.285}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Casilla_14", shape = "Block", size = {0.54, 0.05, 0.54}, center = {-8.81, 1.76, -14.135}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Casilla_15", shape = "Block", size = {0.54, 0.05, 0.54}, center = {-8.235, 1.76, -15.86}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Casilla_16", shape = "Block", size = {0.54, 0.05, 0.54}, center = {-8.235, 1.76, -14.71}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Ficha_3", shape = "Cylinder", size = {0.8, 0.5, 0.5}, center = {-9.4, 2.2, -14.7}, rot = {0, 0, 90}, color = "#E2D6B8", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Ficha_4", shape = "Cylinder", size = {0.8, 0.5, 0.5}, center = {-8.8, 2.2, -15.3}, rot = {0, 0, 90}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Farol_Cuerda_6", shape = "Block", size = {0.08, 1.6, 0.08}, center = {-8.7, 7.4, -15}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Faroles"},
	{name = "Farol_Tapa_6", shape = "Cylinder", size = {0.14, 1.2, 1.2}, center = {-8.7, 6.62, -15}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Faroles"},
	{name = "Farol_Cuerpo_6", shape = "Cylinder", size = {1.4, 1.1, 1.1}, center = {-8.7, 5.6, -15}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Faroles", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 1, rango = 16, desde = 1}, n = 6, lista = "faroles", est = {c = {"#6F6962", "#FFE2A8"}, m = {"Fabric", "Neon"}}},
	{name = "Farol_Base_6", shape = "Cylinder", size = {0.14, 1.2, 1.2}, center = {-8.7, 4.82, -15}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Faroles"},
	{name = "Nicho_Pilastra_13", shape = "Block", size = {1.1, 7.2, 1.1}, center = {-10.45, 3.6, -23.2}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Pilastra_14", shape = "Block", size = {1.1, 7.2, 1.1}, center = {-10.45, 3.6, -18.8}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Dintel_7", shape = "Block", size = {1.1, 1, 5.6}, center = {-10.45, 7.7, -21}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Fondo_7", shape = "Block", size = {0.2, 6.4, 3.4}, center = {-10.6, 3.5, -21}, rot = {0, 0, 0}, color = "#2D2622", material = "Slate", grupo = "Nichos"},
	{name = "Nicho_Placa_7", shape = "Block", size = {0.12, 0.8, 1.6}, center = {-10.48, 7.2, -21}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Nichos", desde = 4},
	{name = "Nicho_Numero_7", shape = "Block", size = {0.1, 0.4, 0.29}, center = {-10.4, 7.2, -21}, rot = {0, 0, 0}, color = "#1F1A18", material = "Metal", grupo = "Nichos", desde = 4},
	{name = "Juego_Ruleta_Pie_2", shape = "Cylinder", size = {1.5, 1, 1}, center = {-9.1, 0.75, -21}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Ruleta_Disco_2", shape = "Cylinder", size = {0.3, 3, 3}, center = {-9.1, 1.65, -21}, rot = {0, 0, 90}, color = "#7E2E25", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Ruleta_Aro_2", shape = "Cylinder", size = {0.2, 3.3, 3.3}, center = {-9.1, 1.5, -21}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Ruleta_Radio_7", shape = "Block", size = {0.12, 0.08, 2.8}, center = {-9.1, 1.84, -21}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Ruleta_Radio_8", shape = "Block", size = {0.12, 0.08, 2.8}, center = {-9.1, 1.84, -21}, rot = {0, 30, 0}, color = "#E2B84A", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Ruleta_Radio_9", shape = "Block", size = {0.12, 0.08, 2.8}, center = {-9.1, 1.84, -21}, rot = {0, 60, 0}, color = "#E2B84A", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Ruleta_Radio_10", shape = "Block", size = {0.12, 0.08, 2.8}, center = {-9.1, 1.84, -21}, rot = {0, 90, 0}, color = "#E2B84A", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Ruleta_Radio_11", shape = "Block", size = {0.12, 0.08, 2.8}, center = {-9.1, 1.84, -21}, rot = {0, 120, 0}, color = "#E2B84A", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Ruleta_Radio_12", shape = "Block", size = {0.12, 0.08, 2.8}, center = {-9.1, 1.84, -21}, rot = {0, 150, 0}, color = "#E2B84A", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Ruleta_Bola_2", shape = "Ball", size = {0.35, 0.35, 0.35}, center = {-8.2, 1.95, -20.5}, rot = {0, 0, 0}, color = "#EFE6CF", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Farol_Cuerda_7", shape = "Block", size = {0.08, 1.6, 0.08}, center = {-8.7, 7.4, -21}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Faroles"},
	{name = "Farol_Tapa_7", shape = "Cylinder", size = {0.14, 1.2, 1.2}, center = {-8.7, 6.62, -21}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Faroles"},
	{name = "Farol_Cuerpo_7", shape = "Cylinder", size = {1.4, 1.1, 1.1}, center = {-8.7, 5.6, -21}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Faroles", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 1, rango = 16, desde = 1}, n = 7, lista = "faroles", est = {c = {"#6F6962", "#FFE2A8"}, m = {"Fabric", "Neon"}}},
	{name = "Farol_Base_7", shape = "Cylinder", size = {0.14, 1.2, 1.2}, center = {-8.7, 4.82, -21}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Faroles"},
	{name = "Nicho_Pilastra_15", shape = "Block", size = {1.1, 7.2, 1.1}, center = {-10.45, 3.6, -29.2}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Pilastra_16", shape = "Block", size = {1.1, 7.2, 1.1}, center = {-10.45, 3.6, -24.8}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Dintel_8", shape = "Block", size = {1.1, 1, 5.6}, center = {-10.45, 7.7, -27}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Fondo_8", shape = "Block", size = {0.2, 6.4, 3.4}, center = {-10.6, 3.5, -27}, rot = {0, 0, 0}, color = "#2D2622", material = "Slate", grupo = "Nichos"},
	{name = "Nicho_Placa_8", shape = "Block", size = {0.12, 0.8, 1.6}, center = {-10.48, 7.2, -27}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Nichos", desde = 4},
	{name = "Nicho_Numero_8", shape = "Block", size = {0.1, 0.4, 0.14}, center = {-10.4, 7.2, -27}, rot = {0, 0, 0}, color = "#1F1A18", material = "Metal", grupo = "Nichos", desde = 4},
	{name = "Juego_Diana_6", shape = "Cylinder", size = {0.14, 3.2, 3.2}, center = {-10.38, 3.2, -27}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Diana_7", shape = "Cylinder", size = {0.19, 2.5, 2.5}, center = {-10.35, 3.2, -27}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Diana_8", shape = "Cylinder", size = {0.24, 1.8, 1.8}, center = {-10.32, 3.2, -27}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Diana_9", shape = "Cylinder", size = {0.29, 1.1, 1.1}, center = {-10.29, 3.2, -27}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Diana_10", shape = "Cylinder", size = {0.34, 0.5, 0.5}, center = {-10.26, 3.2, -27}, rot = {0, 0, 0}, color = "#E2B84A", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Diana_Dardo_3", shape = "Block", size = {0.9, 0.08, 0.08}, center = {-9.9, 3.1, -27.7}, rot = {0, 0, -8}, color = "#B48F55", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Diana_Dardo_4", shape = "Block", size = {0.9, 0.08, 0.08}, center = {-9.9, 4.1, -26.3}, rot = {0, 0, 8}, color = "#B48F55", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Diana_Linea_2", shape = "Block", size = {0.3, 0.06, 2}, center = {-9.1, 0.03, -27}, rot = {0, 0, 0}, color = "#E2B84A", material = "Wood", grupo = "Juegos"},
	{name = "Farol_Cuerda_8", shape = "Block", size = {0.08, 1.6, 0.08}, center = {-8.7, 7.4, -27}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Faroles"},
	{name = "Farol_Tapa_8", shape = "Cylinder", size = {0.14, 1.2, 1.2}, center = {-8.7, 6.62, -27}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Faroles"},
	{name = "Farol_Cuerpo_8", shape = "Cylinder", size = {1.4, 1.1, 1.1}, center = {-8.7, 5.6, -27}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Faroles", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 1, rango = 16, desde = 1}, n = 8, lista = "faroles", est = {c = {"#6F6962", "#FFE2A8"}, m = {"Fabric", "Neon"}}},
	{name = "Farol_Base_8", shape = "Cylinder", size = {0.14, 1.2, 1.2}, center = {-8.7, 4.82, -27}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Faroles"},
	{name = "Nicho_Pilastra_17", shape = "Block", size = {1.1, 7.2, 1.1}, center = {10.45, 3.6, -26.2}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Pilastra_18", shape = "Block", size = {1.1, 7.2, 1.1}, center = {10.45, 3.6, -21.8}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Dintel_9", shape = "Block", size = {1.1, 1, 5.6}, center = {10.45, 7.7, -24}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Fondo_9", shape = "Block", size = {0.2, 6.4, 3.4}, center = {10.6, 3.5, -24}, rot = {0, 0, 0}, color = "#2D2622", material = "Slate", grupo = "Nichos"},
	{name = "Nicho_Placa_9", shape = "Block", size = {0.12, 0.8, 1.6}, center = {10.48, 7.2, -24}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Nichos", desde = 4},
	{name = "Nicho_Numero_9", shape = "Block", size = {0.1, 0.4, 0.19}, center = {10.4, 7.2, -24}, rot = {0, 0, 0}, color = "#1F1A18", material = "Metal", grupo = "Nichos", desde = 4},
	{name = "Juego_Dados_Pie_2", shape = "Cylinder", size = {1.4, 1.8, 1.8}, center = {9.1, 0.7, -24}, rot = {0, 0, 90}, color = "#674630", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Dados_Tapete_2", shape = "Block", size = {2.2, 0.1, 2.2}, center = {9.1, 1.45, -24}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Juegos"},
	{name = "Juego_Dado_3", shape = "Block", size = {0.7, 0.7, 0.7}, center = {8.7, 1.9, -24.3}, rot = {0, 25, 0}, color = "#EFE6CF", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Dado_4", shape = "Block", size = {0.7, 0.7, 0.7}, center = {9.55, 1.9, -23.6}, rot = {0, 58, 0}, color = "#EFE6CF", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Dado_Punto_3", shape = "Ball", size = {0.12, 0.12, 0.12}, center = {8.7, 2.28, -24.3}, rot = {0, 0, 0}, color = "#1F1A18", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Dado_Punto_4", shape = "Ball", size = {0.12, 0.12, 0.12}, center = {9.55, 2.28, -23.6}, rot = {0, 0, 0}, color = "#1F1A18", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Farol_Cuerda_9", shape = "Block", size = {0.08, 1.6, 0.08}, center = {8.7, 7.4, -24}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Faroles"},
	{name = "Farol_Tapa_9", shape = "Cylinder", size = {0.14, 1.2, 1.2}, center = {8.7, 6.62, -24}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Faroles"},
	{name = "Farol_Cuerpo_9", shape = "Cylinder", size = {1.4, 1.1, 1.1}, center = {8.7, 5.6, -24}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Faroles", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 1, rango = 16, desde = 1}, n = 9, lista = "faroles", est = {c = {"#6F6962", "#FFE2A8"}, m = {"Fabric", "Neon"}}},
	{name = "Farol_Base_9", shape = "Cylinder", size = {0.14, 1.2, 1.2}, center = {8.7, 4.82, -24}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Faroles"},
	{name = "Nicho_Pilastra_19", shape = "Block", size = {1.1, 7.2, 1.1}, center = {10.45, 3.6, -20.2}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Pilastra_20", shape = "Block", size = {1.1, 7.2, 1.1}, center = {10.45, 3.6, -15.8}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Dintel_10", shape = "Block", size = {1.1, 1, 5.6}, center = {10.45, 7.7, -18}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Fondo_10", shape = "Block", size = {0.2, 6.4, 3.4}, center = {10.6, 3.5, -18}, rot = {0, 0, 0}, color = "#2D2622", material = "Slate", grupo = "Nichos"},
	{name = "Nicho_Placa_10", shape = "Block", size = {0.12, 0.8, 1.6}, center = {10.48, 7.2, -18}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Nichos", desde = 4},
	{name = "Nicho_Numero_10", shape = "Block", size = {0.1, 0.4, 0.24}, center = {10.4, 7.2, -18}, rot = {0, 0, 0}, color = "#1F1A18", material = "Metal", grupo = "Nichos", desde = 4},
	{name = "Juego_Abaco_Base_2", shape = "Block", size = {1, 0.3, 3}, center = {9.1, 0.15, -18}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Abaco_Poste_3", shape = "Block", size = {0.3, 3.2, 0.3}, center = {9.1, 1.9, -19.35}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Abaco_Poste_4", shape = "Block", size = {0.3, 3.2, 0.3}, center = {9.1, 1.9, -16.65}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Abaco_Varilla_6", shape = "Block", size = {0.1, 0.1, 2.6}, center = {9.1, 0.9, -18}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_16", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {9.1, 0.9, -18.9}, rot = {0, 0, 0}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_17", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {9.1, 0.9, -18.4}, rot = {0, 0, 0}, color = "#E2B84A", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_18", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {9.1, 0.9, -17.9}, rot = {0, 0, 0}, color = "#EFE6CF", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Varilla_7", shape = "Block", size = {0.1, 0.1, 2.6}, center = {9.1, 1.4, -18}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_19", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {9.1, 1.4, -18.1}, rot = {0, 0, 0}, color = "#E2B84A", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_20", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {9.1, 1.4, -17.6}, rot = {0, 0, 0}, color = "#EFE6CF", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_21", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {9.1, 1.4, -17.1}, rot = {0, 0, 0}, color = "#7E2E25", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Varilla_8", shape = "Block", size = {0.1, 0.1, 2.6}, center = {9.1, 1.9, -18}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_22", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {9.1, 1.9, -18.9}, rot = {0, 0, 0}, color = "#EFE6CF", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_23", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {9.1, 1.9, -18.4}, rot = {0, 0, 0}, color = "#7E2E25", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_24", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {9.1, 1.9, -17.9}, rot = {0, 0, 0}, color = "#CDAE72", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Varilla_9", shape = "Block", size = {0.1, 0.1, 2.6}, center = {9.1, 2.4, -18}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_25", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {9.1, 2.4, -18.1}, rot = {0, 0, 0}, color = "#7E2E25", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_26", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {9.1, 2.4, -17.6}, rot = {0, 0, 0}, color = "#CDAE72", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_27", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {9.1, 2.4, -17.1}, rot = {0, 0, 0}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Varilla_10", shape = "Block", size = {0.1, 0.1, 2.6}, center = {9.1, 2.9, -18}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_28", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {9.1, 2.9, -18.9}, rot = {0, 0, 0}, color = "#CDAE72", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_29", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {9.1, 2.9, -18.4}, rot = {0, 0, 0}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_30", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {9.1, 2.9, -17.9}, rot = {0, 0, 0}, color = "#E2B84A", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Farol_Cuerda_10", shape = "Block", size = {0.08, 1.6, 0.08}, center = {8.7, 7.4, -18}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Faroles"},
	{name = "Farol_Tapa_10", shape = "Cylinder", size = {0.14, 1.2, 1.2}, center = {8.7, 6.62, -18}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Faroles"},
	{name = "Farol_Cuerpo_10", shape = "Cylinder", size = {1.4, 1.1, 1.1}, center = {8.7, 5.6, -18}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Faroles", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 1, rango = 16, desde = 1}, n = 10, lista = "faroles", est = {c = {"#6F6962", "#FFE2A8"}, m = {"Fabric", "Neon"}}},
	{name = "Farol_Base_10", shape = "Cylinder", size = {0.14, 1.2, 1.2}, center = {8.7, 4.82, -18}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Faroles"},
	{name = "Nicho_Pilastra_21", shape = "Block", size = {1.1, 7.2, 1.1}, center = {10.45, 3.6, -14.2}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Pilastra_22", shape = "Block", size = {1.1, 7.2, 1.1}, center = {10.45, 3.6, -9.8}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Dintel_11", shape = "Block", size = {1.1, 1, 5.6}, center = {10.45, 7.7, -12}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Fondo_11", shape = "Block", size = {0.2, 6.4, 3.4}, center = {10.6, 3.5, -12}, rot = {0, 0, 0}, color = "#2D2622", material = "Slate", grupo = "Nichos"},
	{name = "Nicho_Placa_11", shape = "Block", size = {0.12, 0.8, 1.6}, center = {10.48, 7.2, -12}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Nichos", desde = 4},
	{name = "Nicho_Numero_11", shape = "Block", size = {0.1, 0.4, 0.29}, center = {10.4, 7.2, -12}, rot = {0, 0, 0}, color = "#1F1A18", material = "Metal", grupo = "Nichos", desde = 4},
	{name = "Juego_Tablero_Mesa_3", shape = "Block", size = {2.8, 0.25, 2.8}, center = {9.1, 1.55, -12}, rot = {0, 0, 0}, color = "#674630", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Pata_9", shape = "Block", size = {0.25, 1.5, 0.25}, center = {7.9, 0.75, -13.2}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Pata_10", shape = "Block", size = {0.25, 1.5, 0.25}, center = {7.9, 0.75, -10.8}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Pata_11", shape = "Block", size = {0.25, 1.5, 0.25}, center = {10.3, 0.75, -13.2}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Pata_12", shape = "Block", size = {0.25, 1.5, 0.25}, center = {10.3, 0.75, -10.8}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Fondo_3", shape = "Block", size = {2.3, 0.08, 2.3}, center = {9.1, 1.7, -12}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Casilla_17", shape = "Block", size = {0.54, 0.05, 0.54}, center = {8.24, 1.76, -12.285}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Casilla_18", shape = "Block", size = {0.54, 0.05, 0.54}, center = {8.24, 1.76, -11.135}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Casilla_19", shape = "Block", size = {0.54, 0.05, 0.54}, center = {8.815, 1.76, -12.86}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Casilla_20", shape = "Block", size = {0.54, 0.05, 0.54}, center = {8.815, 1.76, -11.71}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Casilla_21", shape = "Block", size = {0.54, 0.05, 0.54}, center = {9.39, 1.76, -12.285}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Casilla_22", shape = "Block", size = {0.54, 0.05, 0.54}, center = {9.39, 1.76, -11.135}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Casilla_23", shape = "Block", size = {0.54, 0.05, 0.54}, center = {9.965, 1.76, -12.86}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Tablero_Casilla_24", shape = "Block", size = {0.54, 0.05, 0.54}, center = {9.965, 1.76, -11.71}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Ficha_5", shape = "Cylinder", size = {0.8, 0.5, 0.5}, center = {8.8, 2.2, -11.7}, rot = {0, 0, 90}, color = "#E2D6B8", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Ficha_6", shape = "Cylinder", size = {0.8, 0.5, 0.5}, center = {9.4, 2.2, -12.3}, rot = {0, 0, 90}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Farol_Cuerda_11", shape = "Block", size = {0.08, 1.6, 0.08}, center = {8.7, 7.4, -12}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Faroles"},
	{name = "Farol_Tapa_11", shape = "Cylinder", size = {0.14, 1.2, 1.2}, center = {8.7, 6.62, -12}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Faroles"},
	{name = "Farol_Cuerpo_11", shape = "Cylinder", size = {1.4, 1.1, 1.1}, center = {8.7, 5.6, -12}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Faroles", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 1, rango = 16, desde = 1}, n = 11, lista = "faroles", est = {c = {"#6F6962", "#FFE2A8"}, m = {"Fabric", "Neon"}}},
	{name = "Farol_Base_11", shape = "Cylinder", size = {0.14, 1.2, 1.2}, center = {8.7, 4.82, -12}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Faroles"},
	{name = "Nicho_Pilastra_23", shape = "Block", size = {1.1, 7.2, 1.1}, center = {10.45, 3.6, -8.2}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Pilastra_24", shape = "Block", size = {1.1, 7.2, 1.1}, center = {10.45, 3.6, -3.8}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Dintel_12", shape = "Block", size = {1.1, 1, 5.6}, center = {10.45, 7.7, -6}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Fondo_12", shape = "Block", size = {0.2, 6.4, 3.4}, center = {10.6, 3.5, -6}, rot = {0, 0, 0}, color = "#2D2622", material = "Slate", grupo = "Nichos"},
	{name = "Nicho_Placa_12", shape = "Block", size = {0.12, 0.8, 1.6}, center = {10.48, 7.2, -6}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Nichos", desde = 4},
	{name = "Nicho_Numero_12", shape = "Block", size = {0.1, 0.4, 0.14}, center = {10.4, 7.2, -6}, rot = {0, 0, 0}, color = "#1F1A18", material = "Metal", grupo = "Nichos", desde = 4},
	{name = "Juego_Ruleta_Pie_3", shape = "Cylinder", size = {1.5, 1, 1}, center = {9.1, 0.75, -6}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Ruleta_Disco_3", shape = "Cylinder", size = {0.3, 3, 3}, center = {9.1, 1.65, -6}, rot = {0, 0, 90}, color = "#7E2E25", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Ruleta_Aro_3", shape = "Cylinder", size = {0.2, 3.3, 3.3}, center = {9.1, 1.5, -6}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Ruleta_Radio_13", shape = "Block", size = {0.12, 0.08, 2.8}, center = {9.1, 1.84, -6}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Ruleta_Radio_14", shape = "Block", size = {0.12, 0.08, 2.8}, center = {9.1, 1.84, -6}, rot = {0, 30, 0}, color = "#E2B84A", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Ruleta_Radio_15", shape = "Block", size = {0.12, 0.08, 2.8}, center = {9.1, 1.84, -6}, rot = {0, 60, 0}, color = "#E2B84A", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Ruleta_Radio_16", shape = "Block", size = {0.12, 0.08, 2.8}, center = {9.1, 1.84, -6}, rot = {0, 90, 0}, color = "#E2B84A", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Ruleta_Radio_17", shape = "Block", size = {0.12, 0.08, 2.8}, center = {9.1, 1.84, -6}, rot = {0, 120, 0}, color = "#E2B84A", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Ruleta_Radio_18", shape = "Block", size = {0.12, 0.08, 2.8}, center = {9.1, 1.84, -6}, rot = {0, 150, 0}, color = "#E2B84A", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Ruleta_Bola_3", shape = "Ball", size = {0.35, 0.35, 0.35}, center = {10, 1.95, -5.5}, rot = {0, 0, 0}, color = "#EFE6CF", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Farol_Cuerda_12", shape = "Block", size = {0.08, 1.6, 0.08}, center = {8.7, 7.4, -6}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Faroles"},
	{name = "Farol_Tapa_12", shape = "Cylinder", size = {0.14, 1.2, 1.2}, center = {8.7, 6.62, -6}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Faroles"},
	{name = "Farol_Cuerpo_12", shape = "Cylinder", size = {1.4, 1.1, 1.1}, center = {8.7, 5.6, -6}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Faroles", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 1, rango = 16, desde = 1}, n = 12, lista = "faroles", est = {c = {"#6F6962", "#FFE2A8"}, m = {"Fabric", "Neon"}}},
	{name = "Farol_Base_12", shape = "Cylinder", size = {0.14, 1.2, 1.2}, center = {8.7, 4.82, -6}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Faroles"},
	{name = "Nicho_Pilastra_25", shape = "Block", size = {1.1, 7.2, 1.1}, center = {10.45, 3.6, -2.2}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Pilastra_26", shape = "Block", size = {1.1, 7.2, 1.1}, center = {10.45, 3.6, 2.2}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Dintel_13", shape = "Block", size = {1.1, 1, 5.6}, center = {10.45, 7.7, 0}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Fondo_13", shape = "Block", size = {0.2, 6.4, 3.4}, center = {10.6, 3.5, 0}, rot = {0, 0, 0}, color = "#2D2622", material = "Slate", grupo = "Nichos"},
	{name = "Nicho_Placa_13", shape = "Block", size = {0.12, 0.8, 1.6}, center = {10.48, 7.2, 0}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Nichos", desde = 4},
	{name = "Nicho_Numero_13", shape = "Block", size = {0.1, 0.4, 0.19}, center = {10.4, 7.2, 0}, rot = {0, 0, 0}, color = "#1F1A18", material = "Metal", grupo = "Nichos", desde = 4},
	{name = "Juego_Diana_11", shape = "Cylinder", size = {0.14, 3.2, 3.2}, center = {10.38, 3.2, 0}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Diana_12", shape = "Cylinder", size = {0.19, 2.5, 2.5}, center = {10.35, 3.2, 0}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Diana_13", shape = "Cylinder", size = {0.24, 1.8, 1.8}, center = {10.32, 3.2, 0}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Diana_14", shape = "Cylinder", size = {0.29, 1.1, 1.1}, center = {10.29, 3.2, 0}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Diana_15", shape = "Cylinder", size = {0.34, 0.5, 0.5}, center = {10.26, 3.2, 0}, rot = {0, 0, 0}, color = "#E2B84A", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Diana_Dardo_5", shape = "Block", size = {0.9, 0.08, 0.08}, center = {9.9, 3.1, -0.7}, rot = {0, 0, -8}, color = "#B48F55", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Diana_Dardo_6", shape = "Block", size = {0.9, 0.08, 0.08}, center = {9.9, 4.1, 0.7}, rot = {0, 0, 8}, color = "#B48F55", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Diana_Linea_3", shape = "Block", size = {0.3, 0.06, 2}, center = {9.1, 0.03, 0}, rot = {0, 0, 0}, color = "#E2B84A", material = "Wood", grupo = "Juegos"},
	{name = "Farol_Cuerda_13", shape = "Block", size = {0.08, 1.6, 0.08}, center = {8.7, 7.4, 0}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Faroles"},
	{name = "Farol_Tapa_13", shape = "Cylinder", size = {0.14, 1.2, 1.2}, center = {8.7, 6.62, 0}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Faroles"},
	{name = "Farol_Cuerpo_13", shape = "Cylinder", size = {1.4, 1.1, 1.1}, center = {8.7, 5.6, 0}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Faroles", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 1, rango = 16, desde = 1}, n = 13, lista = "faroles", est = {c = {"#6F6962", "#FFE2A8"}, m = {"Fabric", "Neon"}}},
	{name = "Farol_Base_13", shape = "Cylinder", size = {0.14, 1.2, 1.2}, center = {8.7, 4.82, 0}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Faroles"},
	{name = "Nicho_Pilastra_27", shape = "Block", size = {1.1, 7.2, 1.1}, center = {10.45, 3.6, 3.8}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Pilastra_28", shape = "Block", size = {1.1, 7.2, 1.1}, center = {10.45, 3.6, 8.2}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Dintel_14", shape = "Block", size = {1.1, 1, 5.6}, center = {10.45, 7.7, 6}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Fondo_14", shape = "Block", size = {0.2, 6.4, 3.4}, center = {10.6, 3.5, 6}, rot = {0, 0, 0}, color = "#2D2622", material = "Slate", grupo = "Nichos"},
	{name = "Nicho_Placa_14", shape = "Block", size = {0.12, 0.8, 1.6}, center = {10.48, 7.2, 6}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Nichos", desde = 4},
	{name = "Nicho_Numero_14", shape = "Block", size = {0.1, 0.4, 0.24}, center = {10.4, 7.2, 6}, rot = {0, 0, 0}, color = "#1F1A18", material = "Metal", grupo = "Nichos", desde = 4},
	{name = "Juego_Dados_Pie_3", shape = "Cylinder", size = {1.4, 1.8, 1.8}, center = {9.1, 0.7, 6}, rot = {0, 0, 90}, color = "#674630", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Dados_Tapete_3", shape = "Block", size = {2.2, 0.1, 2.2}, center = {9.1, 1.45, 6}, rot = {0, 0, 0}, color = "#5E1F1C", material = "Fabric", grupo = "Juegos"},
	{name = "Juego_Dado_5", shape = "Block", size = {0.7, 0.7, 0.7}, center = {8.7, 1.9, 5.7}, rot = {0, 25, 0}, color = "#EFE6CF", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Dado_6", shape = "Block", size = {0.7, 0.7, 0.7}, center = {9.55, 1.9, 6.4}, rot = {0, 58, 0}, color = "#EFE6CF", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Dado_Punto_5", shape = "Ball", size = {0.12, 0.12, 0.12}, center = {8.7, 2.28, 5.7}, rot = {0, 0, 0}, color = "#1F1A18", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Dado_Punto_6", shape = "Ball", size = {0.12, 0.12, 0.12}, center = {9.55, 2.28, 6.4}, rot = {0, 0, 0}, color = "#1F1A18", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Farol_Cuerda_14", shape = "Block", size = {0.08, 1.6, 0.08}, center = {8.7, 7.4, 6}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Faroles"},
	{name = "Farol_Tapa_14", shape = "Cylinder", size = {0.14, 1.2, 1.2}, center = {8.7, 6.62, 6}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Faroles"},
	{name = "Farol_Cuerpo_14", shape = "Cylinder", size = {1.4, 1.1, 1.1}, center = {8.7, 5.6, 6}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Faroles", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 1, rango = 16, desde = 1}, n = 14, lista = "faroles", est = {c = {"#6F6962", "#FFE2A8"}, m = {"Fabric", "Neon"}}},
	{name = "Farol_Base_14", shape = "Cylinder", size = {0.14, 1.2, 1.2}, center = {8.7, 4.82, 6}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Faroles"},
	{name = "Nicho_Pilastra_29", shape = "Block", size = {1.1, 7.2, 1.1}, center = {10.45, 3.6, 9.8}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Pilastra_30", shape = "Block", size = {1.1, 7.2, 1.1}, center = {10.45, 3.6, 14.2}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Dintel_15", shape = "Block", size = {1.1, 1, 5.6}, center = {10.45, 7.7, 12}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Nichos", est = {c = {"#57524C", "#57524C", "#57524C", "#554D45", "#6A6158", "#6E6256"}}},
	{name = "Nicho_Fondo_15", shape = "Block", size = {0.2, 6.4, 3.4}, center = {10.6, 3.5, 12}, rot = {0, 0, 0}, color = "#2D2622", material = "Slate", grupo = "Nichos"},
	{name = "Nicho_Placa_15", shape = "Block", size = {0.12, 0.8, 1.6}, center = {10.48, 7.2, 12}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Nichos", desde = 4},
	{name = "Nicho_Numero_15", shape = "Block", size = {0.1, 0.4, 0.29}, center = {10.4, 7.2, 12}, rot = {0, 0, 0}, color = "#1F1A18", material = "Metal", grupo = "Nichos", desde = 4},
	{name = "Juego_Abaco_Base_3", shape = "Block", size = {1, 0.3, 3}, center = {9.1, 0.15, 12}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Abaco_Poste_5", shape = "Block", size = {0.3, 3.2, 0.3}, center = {9.1, 1.9, 10.65}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Abaco_Poste_6", shape = "Block", size = {0.3, 3.2, 0.3}, center = {9.1, 1.9, 13.35}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Juegos"},
	{name = "Juego_Abaco_Varilla_11", shape = "Block", size = {0.1, 0.1, 2.6}, center = {9.1, 0.9, 12}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_31", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {9.1, 0.9, 11.1}, rot = {0, 0, 0}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_32", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {9.1, 0.9, 11.6}, rot = {0, 0, 0}, color = "#E2B84A", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_33", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {9.1, 0.9, 12.1}, rot = {0, 0, 0}, color = "#EFE6CF", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Varilla_12", shape = "Block", size = {0.1, 0.1, 2.6}, center = {9.1, 1.4, 12}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_34", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {9.1, 1.4, 11.9}, rot = {0, 0, 0}, color = "#E2B84A", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_35", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {9.1, 1.4, 12.4}, rot = {0, 0, 0}, color = "#EFE6CF", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_36", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {9.1, 1.4, 12.9}, rot = {0, 0, 0}, color = "#7E2E25", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Varilla_13", shape = "Block", size = {0.1, 0.1, 2.6}, center = {9.1, 1.9, 12}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_37", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {9.1, 1.9, 11.1}, rot = {0, 0, 0}, color = "#EFE6CF", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_38", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {9.1, 1.9, 11.6}, rot = {0, 0, 0}, color = "#7E2E25", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_39", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {9.1, 1.9, 12.1}, rot = {0, 0, 0}, color = "#CDAE72", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Varilla_14", shape = "Block", size = {0.1, 0.1, 2.6}, center = {9.1, 2.4, 12}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_40", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {9.1, 2.4, 11.9}, rot = {0, 0, 0}, color = "#7E2E25", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_41", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {9.1, 2.4, 12.4}, rot = {0, 0, 0}, color = "#CDAE72", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_42", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {9.1, 2.4, 12.9}, rot = {0, 0, 0}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Varilla_15", shape = "Block", size = {0.1, 0.1, 2.6}, center = {9.1, 2.9, 12}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_43", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {9.1, 2.9, 11.1}, rot = {0, 0, 0}, color = "#CDAE72", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_44", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {9.1, 2.9, 11.6}, rot = {0, 0, 0}, color = "#8C2F2A", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Juego_Abaco_Cuenta_45", shape = "Ball", size = {0.42, 0.42, 0.42}, center = {9.1, 2.9, 12.1}, rot = {0, 0, 0}, color = "#E2B84A", material = "SmoothPlastic", grupo = "Juegos"},
	{name = "Farol_Cuerda_15", shape = "Block", size = {0.08, 1.6, 0.08}, center = {8.7, 7.4, 12}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Faroles"},
	{name = "Farol_Tapa_15", shape = "Cylinder", size = {0.14, 1.2, 1.2}, center = {8.7, 6.62, 12}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Faroles"},
	{name = "Farol_Cuerpo_15", shape = "Cylinder", size = {1.4, 1.1, 1.1}, center = {8.7, 5.6, 12}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Faroles", luz = {tipo = "PointLight", color = "#FFC98A", brillo = 1, rango = 16, desde = 1}, n = 15, lista = "faroles", est = {c = {"#6F6962", "#FFE2A8"}, m = {"Fabric", "Neon"}}},
	{name = "Farol_Base_15", shape = "Cylinder", size = {0.14, 1.2, 1.2}, center = {8.7, 4.82, 12}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Faroles"},
	{name = "Escalon", shape = "Block", size = {7.6, 0.5, 0.87}, center = {0, 0.25, 23.625}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Escalera", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#85796C", "#908272"}}},
	{name = "Escalon_2", shape = "Block", size = {7.6, 1, 0.87}, center = {0, 0.5, 24.475}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Escalera", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#85796C", "#908272"}}},
	{name = "Escalon_3", shape = "Block", size = {7.6, 1.5, 0.87}, center = {0, 0.75, 25.325}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Escalera", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#85796C", "#908272"}}},
	{name = "Escalon_4", shape = "Block", size = {7.6, 2, 0.87}, center = {0, 1, 26.175}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Escalera", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#85796C", "#908272"}}},
	{name = "Escalon_5", shape = "Block", size = {7.6, 2.5, 0.87}, center = {0, 1.25, 27.025}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Escalera", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#85796C", "#908272"}}},
	{name = "Escalon_6", shape = "Block", size = {7.6, 3, 0.87}, center = {0, 1.5, 27.875}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Escalera", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#85796C", "#908272"}}},
	{name = "Escalon_7", shape = "Block", size = {7.6, 3.5, 0.87}, center = {0, 1.75, 28.725}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Escalera", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#85796C", "#908272"}}},
	{name = "Escalon_8", shape = "Block", size = {7.6, 4, 0.87}, center = {0, 2, 29.575}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Escalera", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#85796C", "#908272"}}},
	{name = "Escalon_9", shape = "Block", size = {7.6, 4.5, 0.87}, center = {0, 2.25, 30.425}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Escalera", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#85796C", "#908272"}}},
	{name = "Escalon_10", shape = "Block", size = {7.6, 5, 0.87}, center = {0, 2.5, 31.275}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Escalera", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#85796C", "#908272"}}},
	{name = "Escalon_11", shape = "Block", size = {7.6, 5.5, 0.87}, center = {0, 2.75, 32.125}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Escalera", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#85796C", "#908272"}}},
	{name = "Escalon_12", shape = "Block", size = {7.6, 6, 0.87}, center = {0, 3, 32.975}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Escalera", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#85796C", "#908272"}}},
	{name = "Escalon_13", shape = "Block", size = {7.6, 6.5, 0.87}, center = {0, 3.25, 33.825}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Escalera", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#85796C", "#908272"}}},
	{name = "Escalon_14", shape = "Block", size = {7.6, 7, 0.87}, center = {0, 3.5, 34.675}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Escalera", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#85796C", "#908272"}}},
	{name = "Escalon_15", shape = "Block", size = {7.6, 7.5, 0.87}, center = {0, 3.75, 35.525}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Escalera", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#85796C", "#908272"}}},
	{name = "Escalon_16", shape = "Block", size = {7.6, 8, 0.87}, center = {0, 4, 36.375}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Escalera", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#85796C", "#908272"}}},
	{name = "Escalon_17", shape = "Block", size = {7.6, 8.5, 0.87}, center = {0, 4.25, 37.225}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Escalera", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#85796C", "#908272"}}},
	{name = "Escalon_18", shape = "Block", size = {7.6, 9, 0.87}, center = {0, 4.5, 38.075}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Escalera", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#85796C", "#908272"}}},
	{name = "Escalon_19", shape = "Block", size = {7.6, 9.5, 0.87}, center = {0, 4.75, 38.925}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Escalera", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#85796C", "#908272"}}},
	{name = "Escalon_20", shape = "Block", size = {7.6, 10, 0.87}, center = {0, 5, 39.775}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Escalera", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#85796C", "#908272"}}},
	{name = "Escalon_21", shape = "Block", size = {7.6, 10.5, 0.87}, center = {0, 5.25, 40.625}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Escalera", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#85796C", "#908272"}}},
	{name = "Escalon_22", shape = "Block", size = {7.6, 11, 0.87}, center = {0, 5.5, 41.475}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Escalera", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#85796C", "#908272"}}},
	{name = "Escalon_23", shape = "Block", size = {7.6, 11.5, 0.87}, center = {0, 5.75, 42.325}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Escalera", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#85796C", "#908272"}}},
	{name = "Escalon_24", shape = "Block", size = {7.6, 12, 0.87}, center = {0, 6, 43.175}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Escalera", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#85796C", "#908272"}}},
	{name = "Escalon_25", shape = "Block", size = {7.6, 12.5, 0.87}, center = {0, 6.25, 44.025}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Escalera", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#85796C", "#908272"}}},
	{name = "Escalon_26", shape = "Block", size = {7.6, 13, 0.87}, center = {0, 6.5, 44.875}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "Escalera", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6A6158", "#85796C", "#908272"}}},
	{name = "Pozo_Pared", shape = "Block", size = {1, 17.2, 23.8}, center = {-4.5, 8.6, 34.55}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Escalera", est = {c = {"#57524C", "#57524C", "#57524C", "#5F5750", "#6A6158", "#7A6E60"}}},
	{name = "Baranda_Poste", shape = "Block", size = {0.2, 1.6, 0.2}, center = {-3.6, 1.4, 23.6}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escalera"},
	{name = "Baranda_Poste_2", shape = "Block", size = {0.2, 1.6, 0.2}, center = {-3.6, 2.9, 26.15}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escalera"},
	{name = "Baranda_Poste_3", shape = "Block", size = {0.2, 1.6, 0.2}, center = {-3.6, 4.4, 28.7}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escalera"},
	{name = "Baranda_Poste_4", shape = "Block", size = {0.2, 1.6, 0.2}, center = {-3.6, 5.9, 31.25}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escalera"},
	{name = "Baranda_Poste_5", shape = "Block", size = {0.2, 1.6, 0.2}, center = {-3.6, 7.4, 33.8}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escalera"},
	{name = "Baranda_Poste_6", shape = "Block", size = {0.2, 1.6, 0.2}, center = {-3.6, 8.9, 36.35}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escalera"},
	{name = "Baranda_Poste_7", shape = "Block", size = {0.2, 1.6, 0.2}, center = {-3.6, 10.4, 38.9}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escalera"},
	{name = "Baranda_Poste_8", shape = "Block", size = {0.2, 1.6, 0.2}, center = {-3.6, 11.9, 41.45}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escalera"},
	{name = "Baranda_Poste_9", shape = "Block", size = {0.2, 1.6, 0.2}, center = {-3.6, 13.4, 44}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escalera"},
	{name = "Baranda_Pasamanos", shape = "Block", size = {0.22, 0.2, 25.64}, center = {-3.6, 8.2, 34.25}, rot = {-30.47, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Escalera"},
	{name = "Pozo_Pared_2", shape = "Block", size = {1, 17.2, 23.8}, center = {4.5, 8.6, 34.55}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Escalera", est = {c = {"#57524C", "#57524C", "#57524C", "#5F5750", "#6A6158", "#7A6E60"}}},
	{name = "Baranda_Poste_10", shape = "Block", size = {0.2, 1.6, 0.2}, center = {3.6, 1.4, 23.6}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escalera"},
	{name = "Baranda_Poste_11", shape = "Block", size = {0.2, 1.6, 0.2}, center = {3.6, 2.9, 26.15}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escalera"},
	{name = "Baranda_Poste_12", shape = "Block", size = {0.2, 1.6, 0.2}, center = {3.6, 4.4, 28.7}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escalera"},
	{name = "Baranda_Poste_13", shape = "Block", size = {0.2, 1.6, 0.2}, center = {3.6, 5.9, 31.25}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escalera"},
	{name = "Baranda_Poste_14", shape = "Block", size = {0.2, 1.6, 0.2}, center = {3.6, 7.4, 33.8}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escalera"},
	{name = "Baranda_Poste_15", shape = "Block", size = {0.2, 1.6, 0.2}, center = {3.6, 8.9, 36.35}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escalera"},
	{name = "Baranda_Poste_16", shape = "Block", size = {0.2, 1.6, 0.2}, center = {3.6, 10.4, 38.9}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escalera"},
	{name = "Baranda_Poste_17", shape = "Block", size = {0.2, 1.6, 0.2}, center = {3.6, 11.9, 41.45}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escalera"},
	{name = "Baranda_Poste_18", shape = "Block", size = {0.2, 1.6, 0.2}, center = {3.6, 13.4, 44}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Escalera"},
	{name = "Baranda_Pasamanos_2", shape = "Block", size = {0.22, 0.2, 25.64}, center = {3.6, 8.2, 34.25}, rot = {-30.47, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Escalera"},
	{name = "Pozo_Cierre", shape = "Block", size = {10, 6.4, 1.6}, center = {0, 14, 22.8}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Escalera", est = {c = {"#57524C", "#57524C", "#57524C", "#5F5750", "#6A6158", "#7A6E60"}}},
	{name = "Pozo_Techo", shape = "Block", size = {9.4, 1, 25.1}, center = {0, 17.2, 34.85}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "Escalera", est = {c = {"#57524C", "#57524C", "#57524C", "#5F5750", "#6A6158", "#7A6E60"}}},
	{name = "Trampilla_Marco", shape = "Block", size = {8.4, 0.5, 2.2}, center = {0, 16.55, 45.4}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Escalera"},
	{name = "Trampilla_Luz", shape = "Block", size = {6, 0.1, 1.2}, center = {0, 16.8, 45.4}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Escalera", desde = 3, est = {c = {"#F4D277", "#F4D277", "#F4D277", "#B79A6A", "#E6C984", "#FFE7A0"}}},
	{name = "Tictac_Mesa", shape = "Block", size = {3.6, 0.3, 2.4}, center = {-5.2, 1.7, 10}, rot = {0, 0, 0}, color = "#674630", material = "Wood", grupo = "Tictac"},
	{name = "Tictac_Pata", shape = "Block", size = {0.28, 1.6, 0.28}, center = {-6.7, 0.8, 9.1}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Tictac"},
	{name = "Tictac_Pata_2", shape = "Block", size = {0.28, 1.6, 0.28}, center = {-6.7, 0.8, 10.9}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Tictac"},
	{name = "Tictac_Pata_3", shape = "Block", size = {0.28, 1.6, 0.28}, center = {-3.7, 0.8, 9.1}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Tictac"},
	{name = "Tictac_Pata_4", shape = "Block", size = {0.28, 1.6, 0.28}, center = {-3.7, 0.8, 10.9}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Tictac"},
	{name = "Tictac_Casilla", shape = "Block", size = {0.34, 0.04, 0.34}, center = {-6.05, 1.87, 9.5}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Tictac"},
	{name = "Tictac_Casilla_2", shape = "Block", size = {0.34, 0.04, 0.34}, center = {-6.05, 1.87, 9.84}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Tictac"},
	{name = "Tictac_Casilla_3", shape = "Block", size = {0.34, 0.04, 0.34}, center = {-6.05, 1.87, 10.18}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Tictac"},
	{name = "Tictac_Casilla_4", shape = "Block", size = {0.34, 0.04, 0.34}, center = {-6.05, 1.87, 10.52}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Tictac"},
	{name = "Tictac_Casilla_5", shape = "Block", size = {0.34, 0.04, 0.34}, center = {-5.71, 1.87, 9.5}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Tictac"},
	{name = "Tictac_Casilla_6", shape = "Block", size = {0.34, 0.04, 0.34}, center = {-5.71, 1.87, 9.84}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Tictac"},
	{name = "Tictac_Casilla_7", shape = "Block", size = {0.34, 0.04, 0.34}, center = {-5.71, 1.87, 10.18}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Tictac"},
	{name = "Tictac_Casilla_8", shape = "Block", size = {0.34, 0.04, 0.34}, center = {-5.71, 1.87, 10.52}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Tictac"},
	{name = "Tictac_Casilla_9", shape = "Block", size = {0.34, 0.04, 0.34}, center = {-5.37, 1.87, 9.5}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Tictac"},
	{name = "Tictac_Casilla_10", shape = "Block", size = {0.34, 0.04, 0.34}, center = {-5.37, 1.87, 9.84}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Tictac"},
	{name = "Tictac_Casilla_11", shape = "Block", size = {0.34, 0.04, 0.34}, center = {-5.37, 1.87, 10.18}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Tictac"},
	{name = "Tictac_Casilla_12", shape = "Block", size = {0.34, 0.04, 0.34}, center = {-5.37, 1.87, 10.52}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Tictac"},
	{name = "Tictac_Casilla_13", shape = "Block", size = {0.34, 0.04, 0.34}, center = {-5.03, 1.87, 9.5}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Tictac"},
	{name = "Tictac_Casilla_14", shape = "Block", size = {0.34, 0.04, 0.34}, center = {-5.03, 1.87, 9.84}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Tictac"},
	{name = "Tictac_Casilla_15", shape = "Block", size = {0.34, 0.04, 0.34}, center = {-5.03, 1.87, 10.18}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Tictac"},
	{name = "Tictac_Casilla_16", shape = "Block", size = {0.34, 0.04, 0.34}, center = {-5.03, 1.87, 10.52}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Tictac"},
	{name = "Tictac_Casilla_17", shape = "Block", size = {0.34, 0.04, 0.34}, center = {-4.69, 1.87, 9.5}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Tictac"},
	{name = "Tictac_Casilla_18", shape = "Block", size = {0.34, 0.04, 0.34}, center = {-4.69, 1.87, 9.84}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Tictac"},
	{name = "Tictac_Casilla_19", shape = "Block", size = {0.34, 0.04, 0.34}, center = {-4.69, 1.87, 10.18}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Tictac"},
	{name = "Tictac_Casilla_20", shape = "Block", size = {0.34, 0.04, 0.34}, center = {-4.69, 1.87, 10.52}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Tictac"},
	{name = "Tictac_Casilla_21", shape = "Block", size = {0.34, 0.04, 0.34}, center = {-4.35, 1.87, 9.5}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Tictac"},
	{name = "Tictac_Casilla_22", shape = "Block", size = {0.34, 0.04, 0.34}, center = {-4.35, 1.87, 9.84}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Tictac"},
	{name = "Tictac_Casilla_23", shape = "Block", size = {0.34, 0.04, 0.34}, center = {-4.35, 1.87, 10.18}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Tictac"},
	{name = "Tictac_Casilla_24", shape = "Block", size = {0.34, 0.04, 0.34}, center = {-4.35, 1.87, 10.52}, rot = {0, 0, 0}, color = "#EFE6CF", material = "Wood", grupo = "Tictac"},
	{name = "Tictac_Silla", shape = "Block", size = {1.1, 0.2, 1.1}, center = {-5.2, 1.1, 8.2}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Tictac"},
	{name = "Tictac_Silla_2", shape = "Block", size = {1.1, 0.2, 1.1}, center = {-5.2, 1.1, 11.8}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Tictac"},
	{name = "Tictac_Ficha", shape = "Cylinder", size = {0.3, 0.3, 0.3}, center = {-5.5, 2.05, 10.1}, rot = {0, 0, 90}, color = "#CDAE72", material = "Metal", grupo = "Tictac"},
	{name = "Plano_Atril", shape = "Block", size = {0.3, 5.4, 0.3}, center = {6.2, 2.7, 17.5}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Plano", flag = "plano"},
	{name = "Plano_Tablero", shape = "Block", size = {3.4, 2.6, 0.12}, center = {6.2, 4.6, 17.5}, rot = {-12, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Plano", flag = "plano"},
	{name = "Plano_Papel", shape = "Block", size = {3, 2.2, 0.08}, center = {6.2, 4.6, 17.7}, rot = {-12, 0, 0}, color = "#E3D3B0", material = "Fabric", grupo = "Plano", flag = "plano"},
	{name = "Plano_Linea", shape = "Block", size = {2.4, 0.07, 0.06}, center = {6.2, 4, 17.78}, rot = {-12, 0, 0}, color = "#3A5B8C", material = "Fabric", grupo = "Plano", flag = "plano"},
	{name = "Plano_Linea_2", shape = "Block", size = {2, 0.07, 0.06}, center = {6.2, 4.4, 17.81}, rot = {-12, 0, 0}, color = "#3A5B8C", material = "Fabric", grupo = "Plano", flag = "plano"},
	{name = "Plano_Linea_3", shape = "Block", size = {2.4, 0.07, 0.06}, center = {6.2, 4.8, 17.84}, rot = {-12, 0, 0}, color = "#3A5B8C", material = "Fabric", grupo = "Plano", flag = "plano"},
	{name = "Plano_Linea_4", shape = "Block", size = {2, 0.07, 0.06}, center = {6.2, 5.2, 17.87}, rot = {-12, 0, 0}, color = "#3A5B8C", material = "Fabric", grupo = "Plano", flag = "plano"},
	{name = "Muro_Falso", shape = "Block", size = {6.12, 8.72, 0.9}, center = {0, 4.3, -32.5}, rot = {0, 0, 0}, color = "#57524C", material = "Slate", grupo = "PuertaSecreta", sinflag = "plano", est = {c = {"#57524C", "#57524C", "#57524C", "#5F5750", "#6A6158", "#7A6E60"}}},
	{name = "Puerta_Marco_Pilar", shape = "Block", size = {1.2, 9.6, 1.6}, center = {-3.6, 4.8, -32.3}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "PuertaSecreta", flag = "plano"},
	{name = "Puerta_Marco_Pilar_2", shape = "Block", size = {1.2, 9.6, 1.6}, center = {3.6, 4.8, -32.3}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "PuertaSecreta", flag = "plano"},
	{name = "Puerta_Marco_Dintel", shape = "Block", size = {8.4, 1.2, 1.6}, center = {0, 9.2, -32.3}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "PuertaSecreta", flag = "plano"},
	{name = "Puerta_Marco_Clave", shape = "Block", size = {1, 0.9, 1.7}, center = {0, 10, -32.25}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "PuertaSecreta", flag = "plano"},
	{name = "Puerta_Hoja", shape = "Block", size = {6, 8.6, 0.7}, center = {0, 4.3, -32.35}, rot = {0, 0, 0}, color = "#6A6158", material = "Slate", grupo = "PuertaSecreta", flag = "plano", mueve = "puerta"},
	{name = "Puerta_Pauta", shape = "Block", size = {5, 0.16, 0.12}, center = {0, 2.8, -31.95}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "PuertaSecreta", rol = "pauta", flag = "plano", mueve = "puerta"},
	{name = "Puerta_Pauta_2", shape = "Block", size = {5, 0.16, 0.12}, center = {0, 3.6, -31.95}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "PuertaSecreta", rol = "pauta", flag = "plano", mueve = "puerta"},
	{name = "Puerta_Pauta_3", shape = "Block", size = {5, 0.16, 0.12}, center = {0, 4.4, -31.95}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "PuertaSecreta", rol = "pauta", flag = "plano", mueve = "puerta"},
	{name = "Puerta_Pauta_4", shape = "Block", size = {5, 0.16, 0.12}, center = {0, 5.2, -31.95}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "PuertaSecreta", rol = "pauta", flag = "plano", mueve = "puerta"},
	{name = "Puerta_Pauta_5", shape = "Block", size = {5, 0.16, 0.12}, center = {0, 6, -31.95}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "PuertaSecreta", rol = "pauta", flag = "plano", mueve = "puerta"},
	{name = "Puerta_Nota", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-1.6, 2.8, -31.9}, rot = {0, 0, 0}, color = "#E2B84A", material = "Neon", grupo = "PuertaSecreta", flag = "plano", mueve = "puerta"},
	{name = "Puerta_Nota_2", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-0.4, 3.6, -31.9}, rot = {0, 0, 0}, color = "#E2B84A", material = "Neon", grupo = "PuertaSecreta", flag = "plano", mueve = "puerta"},
	{name = "Puerta_Nota_3", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {0.9, 4.4, -31.9}, rot = {0, 0, 0}, color = "#E2B84A", material = "Neon", grupo = "PuertaSecreta", flag = "plano", mueve = "puerta"},
	{name = "Puerta_Nota_4", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {-0.3, 5.2, -31.9}, rot = {0, 0, 0}, color = "#E2B84A", material = "Neon", grupo = "PuertaSecreta", flag = "plano", mueve = "puerta"},
	{name = "Puerta_Nota_5", shape = "Ball", size = {0.55, 0.55, 0.55}, center = {1.5, 6, -31.9}, rot = {0, 0, 0}, color = "#E2B84A", material = "Neon", grupo = "PuertaSecreta", flag = "plano", mueve = "puerta"},
	{name = "Puerta_Luz", shape = "Block", size = {4, 0.2, 0.2}, center = {0, 5, -31.3}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "PuertaSecreta", transparency = 1, luz = {tipo = "PointLight", color = "#FFD98A", brillo = 1.2, rango = 20}, flag = "plano", mueve = "puerta"},
	{name = "Pasillo_Suelo", shape = "Block", size = {6, 0.4, 9}, center = {0, -0.2, -37.25}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Pasillo", flag = "plano"},
	{name = "Pasillo_Techo", shape = "Block", size = {8, 0.8, 9}, center = {0, 9, -37.25}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Pasillo", flag = "plano"},
	{name = "Pasillo_Pared", shape = "Block", size = {1, 8.6, 9}, center = {-3.5, 4.3, -37.25}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Pasillo", flag = "plano"},
	{name = "Pasillo_Pared_2", shape = "Block", size = {1, 8.6, 9}, center = {3.5, 4.3, -37.25}, rot = {0, 0, 0}, color = "#554D45", material = "Slate", grupo = "Pasillo", flag = "plano"},
	{name = "Pasillo_Huella", shape = "Block", size = {0.9, 0.04, 0.45}, center = {0.5, 0.02, -34.8}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Pasillo", flag = "plano"},
	{name = "Pasillo_Huella_2", shape = "Block", size = {0.9, 0.04, 0.45}, center = {-0.5, 0.02, -37.2}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Pasillo", flag = "plano"},
	{name = "Pasillo_Huella_3", shape = "Block", size = {0.9, 0.04, 0.45}, center = {0.5, 0.02, -39.6}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Pasillo", flag = "plano"},
	{name = "Pasillo_Tapon", shape = "Block", size = {6, 8.6, 0.4}, center = {0, 4.3, -41.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Slate", grupo = "Pasillo", rol = "tapon", flag = "plano"},
	{name = "Pasillo_Tapon_Nota", shape = "Block", size = {0.12, 1.6, 1.2}, center = {0, 3, -41.45}, rot = {0, 0, 0}, color = "#E2B84A", material = "Neon", grupo = "Pasillo", rol = "tapon", flag = "plano"},
}

return Z

end)(SCRIPT)
MODS.ZonaCamaraEcoData = (function(script)
local require = function(x) return x end

-- ZonaCamaraEcoData (ModuleScript) · Mixing Line · La Última Nota · Lobby 2 · Zona · La Cámara del Eco
-- Generado por lobby2/_gen/zona_camara_eco.py. No editar a mano.
-- Marco LOCAL: origen = umbral de entrada (y = 0), la sala se extiende hacia -Z; encaja en 'Pasillo_Eco_Fin' del Foso. Se abre con desbloqueados.zona_camara_eco (Página «plano»).
-- lista paginas n=1..10 (Atril n); flag finalb = StoryData.finalB: mural 7, campana dorada con badajo, auras de los murales, estrellas. rol campana = animable (balanceo).
local Z = {}
Z.PARTES = 1109
Z.CAJA = { {-15, -0.8, -53}, {15, 15, 1} }
Z.ATRILES = {{n = 1, x = -7, z = -8.5}, {n = 2, x = -7, z = -15}, {n = 3, x = -7, z = -21.5}, {n = 4, x = -7, z = -28}, {n = 5, x = -7, z = -34.5}, {n = 6, x = 7, z = -8.5}, {n = 7, x = 7, z = -15}, {n = 8, x = 7, z = -21.5}, {n = 9, x = 7, z = -28}, {n = 10, x = 7, z = -34.5}}
Z.ABRE = "zona_camara_eco"
Z.CAMPANA = {rol = "campana", pivote = {0, 11.9, -43}, balanceo = 4}
Z.MURALES = {{n = 1, pared = "izq", z = -12}, {n = 2, pared = "izq", z = -28}, {n = 3, pared = "izq", z = -44}, {n = 4, pared = "der", z = -12}, {n = 5, pared = "der", z = -28}, {n = 6, pared = "der", z = -44}, {n = 7, pared = "fondo", z = -52, flag = "finalb"}}
Z.anclas = {
	{name = "Atril_1", pos = {-7, 3.9, -8.5}, desc = "atril 1: Página 1 de la Partitura"},
	{name = "Atril_2", pos = {-7, 3.9, -15}, desc = "atril 2: Página 2 de la Partitura"},
	{name = "Atril_3", pos = {-7, 3.9, -21.5}, desc = "atril 3: Página 3 de la Partitura"},
	{name = "Atril_4", pos = {-7, 3.9, -28}, desc = "atril 4: Página 4 de la Partitura"},
	{name = "Atril_5", pos = {-7, 3.9, -34.5}, desc = "atril 5: Página 5 de la Partitura"},
	{name = "Atril_6", pos = {7, 3.9, -8.5}, desc = "atril 6: Página 6 de la Partitura"},
	{name = "Atril_7", pos = {7, 3.9, -15}, desc = "atril 7: Página 7 de la Partitura"},
	{name = "Atril_8", pos = {7, 3.9, -21.5}, desc = "atril 8: Página 8 de la Partitura"},
	{name = "Atril_9", pos = {7, 3.9, -28}, desc = "atril 9: Página 9 de la Partitura"},
	{name = "Atril_10", pos = {7, 3.9, -34.5}, desc = "atril 10: Página 10 de la Partitura"},
	{name = "Eco_Entrada", pos = {0, 0, 0}, mira = {0, 2, -20}, desc = "umbral: encaja con Pasillo_Eco_Fin del Foso"},
	{name = "PuntoNPC_Concha_Eco", pos = {4.2, 0.9, -40}, mira = {0, 1.5, -20}, desc = "Doña Concha junto al estrado"},
	{name = "PuntoNPC_Lucero_Eco", pos = {-4.2, 0.9, -38.5}, mira = {0, 3, -43}, desc = "Lucero ante la campana"},
	{name = "Eco_Campana", pos = {0, 6.6, -43}, desc = "campana muda del eco (Campana_* rol campana)"},
	{name = "Eco_Estrado", pos = {0, 0.8, -43}, desc = "centro del estrado"},
	{name = "Eco_Mural_1", pos = {-13, 8.4, -12}, mira = {-14, 8.4, -12}, desc = "mural 1 de 6"},
	{name = "Eco_Mural_2", pos = {-13, 8.4, -28}, mira = {-14, 8.4, -28}, desc = "mural 2 de 6"},
	{name = "Eco_Mural_3", pos = {-13, 8.4, -44}, mira = {-14, 8.4, -44}, desc = "mural 3 de 6"},
	{name = "Eco_Mural_4", pos = {13, 8.4, -12}, mira = {14, 8.4, -12}, desc = "mural 4 de 6"},
	{name = "Eco_Mural_5", pos = {13, 8.4, -28}, mira = {14, 8.4, -28}, desc = "mural 5 de 6"},
	{name = "Eco_Mural_6", pos = {13, 8.4, -44}, mira = {14, 8.4, -44}, desc = "mural 6 de 6"},
	{name = "Eco_Mural_7", pos = {0, 7.4, -46}, mira = {0, 7.4, -52}, desc = "7.º mural (Final B)"},
	{name = "Camara_PG_Eco", pos = {0, 6.5, 10}, mira = {0, 5, -30}, fov = 64, desc = "PG de la sala desde la entrada"},
	{name = "Camara_Picado_Eco", pos = {0, 46, -26.1}, mira = {0, 0, -26}, fov = 62, desc = "picado de toda la cámara"},
	{name = "Camara_Mural_1", pos = {8, 8, -12}, mira = {-14, 8.4, -12}, fov = 42, desc = "PP del mural 1 (secuencia de los 6 murales)"},
	{name = "Camara_Mural_2", pos = {8, 8, -28}, mira = {-14, 8.4, -28}, fov = 42, desc = "PP del mural 2 (secuencia de los 6 murales)"},
	{name = "Camara_Mural_3", pos = {8, 8, -44}, mira = {-14, 8.4, -44}, fov = 42, desc = "PP del mural 3 (secuencia de los 6 murales)"},
	{name = "Camara_Mural_4", pos = {-8, 8, -12}, mira = {14, 8.4, -12}, fov = 42, desc = "PP del mural 4 (secuencia de los 6 murales)"},
	{name = "Camara_Mural_5", pos = {-8, 8, -28}, mira = {14, 8.4, -28}, fov = 42, desc = "PP del mural 5 (secuencia de los 6 murales)"},
	{name = "Camara_Mural_6", pos = {-8, 8, -44}, mira = {14, 8.4, -44}, fov = 42, desc = "PP del mural 6 (secuencia de los 6 murales)"},
	{name = "Camara_Mural_7", pos = {0, 7, -28}, mira = {0, 7.4, -52}, fov = 44, desc = "PG del mural 7 con la campana"},
	{name = "Camara_Contra_Campana", pos = {0, 0.9, -31}, mira = {0, 7, -43}, fov = 55, desc = "contrapicado de la campana"},
	{name = "Camara_Atriles", pos = {0, 5, 0}, mira = {0, 3, -30}, fov = 50, desc = "hilera de atriles"},
	{name = "VFX_Eco_Anillos", pos = {0, 0.9, -43}, desc = "ondas del eco"},
	{name = "VFX_Polvo_Eco", pos = {0, 9, -26}, desc = "motas flotando en silencio"},
	{name = "VFX_Silencio_Final", pos = {0, 6, -43}, desc = "escena del silencio (Final B)"},
}
Z.parts = {
	{name = "Suelo", shape = "Block", size = {30, 0.8, 54}, center = {0, -0.4, -26}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Casco", est = {c = {"#57524C", "#57524C", "#57524C", "#57524C", "#615B54", "#6B645B"}}},
	{name = "Suelo_Pasillo", shape = "Block", size = {5, 0.06, 46}, center = {0, 0.04, -27}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Casco", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#7A736B", "#857D73"}}},
	{name = "Pared_Lateral", shape = "Block", size = {1, 14, 54}, center = {-14.5, 7, -26}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Casco", est = {c = {"#57524C", "#57524C", "#57524C", "#57524C", "#615B54", "#6B645B"}}},
	{name = "Pared_Lateral_2", shape = "Block", size = {1, 14, 54}, center = {14.5, 7, -26}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Casco", est = {c = {"#57524C", "#57524C", "#57524C", "#57524C", "#615B54", "#6B645B"}}},
	{name = "Pared_Fondo", shape = "Block", size = {30, 14, 1}, center = {0, 7, -52.5}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Casco", est = {c = {"#57524C", "#57524C", "#57524C", "#57524C", "#615B54", "#6B645B"}}},
	{name = "Techo", shape = "Block", size = {30, 1, 54}, center = {0, 14.5, -26}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Casco", est = {c = {"#57524C", "#57524C", "#57524C", "#57524C", "#615B54", "#6B645B"}}},
	{name = "Pared_Entrada", shape = "Block", size = {12, 14, 1}, center = {-9, 7, 0.5}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Casco", est = {c = {"#57524C", "#57524C", "#57524C", "#57524C", "#615B54", "#6B645B"}}},
	{name = "Pared_Entrada_2", shape = "Block", size = {12, 14, 1}, center = {9, 7, 0.5}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Casco", est = {c = {"#57524C", "#57524C", "#57524C", "#57524C", "#615B54", "#6B645B"}}},
	{name = "Pared_Entrada_Dintel", shape = "Block", size = {6, 5.4, 1}, center = {0, 11.3, 0.5}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Casco", est = {c = {"#57524C", "#57524C", "#57524C", "#57524C", "#615B54", "#6B645B"}}},
	{name = "Zocalo", shape = "Block", size = {0.4, 1, 52}, center = {-13.8, 0.5, -26}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Casco"},
	{name = "Zocalo_2", shape = "Block", size = {0.4, 1, 52}, center = {13.8, 0.5, -26}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Casco"},
	{name = "Cuna", shape = "Block", size = {0.9, 3.2, 3.2}, center = {-13.15, 1.9, -2.2}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_2", shape = "Block", size = {0.9, 1.8, 1.8}, center = {-12.25, 1.9, -2.2}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_3", shape = "Block", size = {0.9, 3.2, 3.2}, center = {-13.15, 1.9, -6.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_4", shape = "Block", size = {0.9, 1.8, 1.8}, center = {-12.25, 1.9, -6.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_5", shape = "Block", size = {0.9, 3.2, 3.2}, center = {-13.15, 1.9, -10.6}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_6", shape = "Block", size = {0.9, 1.8, 1.8}, center = {-12.25, 1.9, -10.6}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_7", shape = "Block", size = {0.9, 3.2, 3.2}, center = {-13.15, 1.9, -14.8}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_8", shape = "Block", size = {0.9, 1.8, 1.8}, center = {-12.25, 1.9, -14.8}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_9", shape = "Block", size = {0.9, 3.2, 3.2}, center = {-13.15, 1.9, -19}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_10", shape = "Block", size = {0.9, 1.8, 1.8}, center = {-12.25, 1.9, -19}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_11", shape = "Block", size = {0.9, 3.2, 3.2}, center = {-13.15, 1.9, -23.2}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_12", shape = "Block", size = {0.9, 1.8, 1.8}, center = {-12.25, 1.9, -23.2}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_13", shape = "Block", size = {0.9, 3.2, 3.2}, center = {-13.15, 1.9, -27.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_14", shape = "Block", size = {0.9, 1.8, 1.8}, center = {-12.25, 1.9, -27.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_15", shape = "Block", size = {0.9, 3.2, 3.2}, center = {-13.15, 1.9, -31.6}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_16", shape = "Block", size = {0.9, 1.8, 1.8}, center = {-12.25, 1.9, -31.6}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_17", shape = "Block", size = {0.9, 3.2, 3.2}, center = {-13.15, 1.9, -35.8}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_18", shape = "Block", size = {0.9, 1.8, 1.8}, center = {-12.25, 1.9, -35.8}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_19", shape = "Block", size = {0.9, 3.2, 3.2}, center = {-13.15, 1.9, -40}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_20", shape = "Block", size = {0.9, 1.8, 1.8}, center = {-12.25, 1.9, -40}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_21", shape = "Block", size = {0.9, 3.2, 3.2}, center = {-13.15, 1.9, -44.2}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_22", shape = "Block", size = {0.9, 1.8, 1.8}, center = {-12.25, 1.9, -44.2}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_23", shape = "Block", size = {0.9, 3.2, 3.2}, center = {-13.15, 1.9, -48.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_24", shape = "Block", size = {0.9, 1.8, 1.8}, center = {-12.25, 1.9, -48.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_25", shape = "Block", size = {0.9, 3.2, 3.2}, center = {-13.15, 4, -2.2}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_26", shape = "Block", size = {0.9, 1.8, 1.8}, center = {-12.25, 4, -2.2}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_27", shape = "Block", size = {0.9, 3.2, 3.2}, center = {-13.15, 4, -6.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_28", shape = "Block", size = {0.9, 1.8, 1.8}, center = {-12.25, 4, -6.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_29", shape = "Block", size = {0.9, 3.2, 3.2}, center = {-13.15, 4, -10.6}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_30", shape = "Block", size = {0.9, 1.8, 1.8}, center = {-12.25, 4, -10.6}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_31", shape = "Block", size = {0.9, 3.2, 3.2}, center = {-13.15, 4, -14.8}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_32", shape = "Block", size = {0.9, 1.8, 1.8}, center = {-12.25, 4, -14.8}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_33", shape = "Block", size = {0.9, 3.2, 3.2}, center = {-13.15, 4, -19}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_34", shape = "Block", size = {0.9, 1.8, 1.8}, center = {-12.25, 4, -19}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_35", shape = "Block", size = {0.9, 3.2, 3.2}, center = {-13.15, 4, -23.2}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_36", shape = "Block", size = {0.9, 1.8, 1.8}, center = {-12.25, 4, -23.2}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_37", shape = "Block", size = {0.9, 3.2, 3.2}, center = {-13.15, 4, -27.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_38", shape = "Block", size = {0.9, 1.8, 1.8}, center = {-12.25, 4, -27.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_39", shape = "Block", size = {0.9, 3.2, 3.2}, center = {-13.15, 4, -31.6}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_40", shape = "Block", size = {0.9, 1.8, 1.8}, center = {-12.25, 4, -31.6}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_41", shape = "Block", size = {0.9, 3.2, 3.2}, center = {-13.15, 4, -35.8}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_42", shape = "Block", size = {0.9, 1.8, 1.8}, center = {-12.25, 4, -35.8}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_43", shape = "Block", size = {0.9, 3.2, 3.2}, center = {-13.15, 4, -40}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_44", shape = "Block", size = {0.9, 1.8, 1.8}, center = {-12.25, 4, -40}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_45", shape = "Block", size = {0.9, 3.2, 3.2}, center = {-13.15, 4, -44.2}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_46", shape = "Block", size = {0.9, 1.8, 1.8}, center = {-12.25, 4, -44.2}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_47", shape = "Block", size = {0.9, 3.2, 3.2}, center = {-13.15, 4, -48.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_48", shape = "Block", size = {0.9, 1.8, 1.8}, center = {-12.25, 4, -48.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_49", shape = "Block", size = {0.9, 3.2, 3.2}, center = {13.15, 1.9, -2.2}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_50", shape = "Block", size = {0.9, 1.8, 1.8}, center = {12.25, 1.9, -2.2}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_51", shape = "Block", size = {0.9, 3.2, 3.2}, center = {13.15, 1.9, -6.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_52", shape = "Block", size = {0.9, 1.8, 1.8}, center = {12.25, 1.9, -6.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_53", shape = "Block", size = {0.9, 3.2, 3.2}, center = {13.15, 1.9, -10.6}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_54", shape = "Block", size = {0.9, 1.8, 1.8}, center = {12.25, 1.9, -10.6}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_55", shape = "Block", size = {0.9, 3.2, 3.2}, center = {13.15, 1.9, -14.8}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_56", shape = "Block", size = {0.9, 1.8, 1.8}, center = {12.25, 1.9, -14.8}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_57", shape = "Block", size = {0.9, 3.2, 3.2}, center = {13.15, 1.9, -19}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_58", shape = "Block", size = {0.9, 1.8, 1.8}, center = {12.25, 1.9, -19}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_59", shape = "Block", size = {0.9, 3.2, 3.2}, center = {13.15, 1.9, -23.2}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_60", shape = "Block", size = {0.9, 1.8, 1.8}, center = {12.25, 1.9, -23.2}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_61", shape = "Block", size = {0.9, 3.2, 3.2}, center = {13.15, 1.9, -27.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_62", shape = "Block", size = {0.9, 1.8, 1.8}, center = {12.25, 1.9, -27.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_63", shape = "Block", size = {0.9, 3.2, 3.2}, center = {13.15, 1.9, -31.6}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_64", shape = "Block", size = {0.9, 1.8, 1.8}, center = {12.25, 1.9, -31.6}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_65", shape = "Block", size = {0.9, 3.2, 3.2}, center = {13.15, 1.9, -35.8}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_66", shape = "Block", size = {0.9, 1.8, 1.8}, center = {12.25, 1.9, -35.8}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_67", shape = "Block", size = {0.9, 3.2, 3.2}, center = {13.15, 1.9, -40}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_68", shape = "Block", size = {0.9, 1.8, 1.8}, center = {12.25, 1.9, -40}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_69", shape = "Block", size = {0.9, 3.2, 3.2}, center = {13.15, 1.9, -44.2}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_70", shape = "Block", size = {0.9, 1.8, 1.8}, center = {12.25, 1.9, -44.2}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_71", shape = "Block", size = {0.9, 3.2, 3.2}, center = {13.15, 1.9, -48.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_72", shape = "Block", size = {0.9, 1.8, 1.8}, center = {12.25, 1.9, -48.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_73", shape = "Block", size = {0.9, 3.2, 3.2}, center = {13.15, 4, -2.2}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_74", shape = "Block", size = {0.9, 1.8, 1.8}, center = {12.25, 4, -2.2}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_75", shape = "Block", size = {0.9, 3.2, 3.2}, center = {13.15, 4, -6.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_76", shape = "Block", size = {0.9, 1.8, 1.8}, center = {12.25, 4, -6.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_77", shape = "Block", size = {0.9, 3.2, 3.2}, center = {13.15, 4, -10.6}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_78", shape = "Block", size = {0.9, 1.8, 1.8}, center = {12.25, 4, -10.6}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_79", shape = "Block", size = {0.9, 3.2, 3.2}, center = {13.15, 4, -14.8}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_80", shape = "Block", size = {0.9, 1.8, 1.8}, center = {12.25, 4, -14.8}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_81", shape = "Block", size = {0.9, 3.2, 3.2}, center = {13.15, 4, -19}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_82", shape = "Block", size = {0.9, 1.8, 1.8}, center = {12.25, 4, -19}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_83", shape = "Block", size = {0.9, 3.2, 3.2}, center = {13.15, 4, -23.2}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_84", shape = "Block", size = {0.9, 1.8, 1.8}, center = {12.25, 4, -23.2}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_85", shape = "Block", size = {0.9, 3.2, 3.2}, center = {13.15, 4, -27.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_86", shape = "Block", size = {0.9, 1.8, 1.8}, center = {12.25, 4, -27.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_87", shape = "Block", size = {0.9, 3.2, 3.2}, center = {13.15, 4, -31.6}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_88", shape = "Block", size = {0.9, 1.8, 1.8}, center = {12.25, 4, -31.6}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_89", shape = "Block", size = {0.9, 3.2, 3.2}, center = {13.15, 4, -35.8}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_90", shape = "Block", size = {0.9, 1.8, 1.8}, center = {12.25, 4, -35.8}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_91", shape = "Block", size = {0.9, 3.2, 3.2}, center = {13.15, 4, -40}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_92", shape = "Block", size = {0.9, 1.8, 1.8}, center = {12.25, 4, -40}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_93", shape = "Block", size = {0.9, 3.2, 3.2}, center = {13.15, 4, -44.2}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_94", shape = "Block", size = {0.9, 1.8, 1.8}, center = {12.25, 4, -44.2}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_95", shape = "Block", size = {0.9, 3.2, 3.2}, center = {13.15, 4, -48.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_96", shape = "Block", size = {0.9, 1.8, 1.8}, center = {12.25, 4, -48.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-10, 13.55, -2.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_2", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-10, 12.65, -2.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_3", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-10, 13.55, -6.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_4", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-10, 12.65, -6.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_5", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-10, 13.55, -10.6}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_6", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-10, 12.65, -10.6}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_7", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-10, 13.55, -14.8}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_8", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-10, 12.65, -14.8}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_9", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-10, 13.55, -19}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_10", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-10, 12.65, -19}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_11", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-10, 13.55, -23.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_12", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-10, 12.65, -23.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_13", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-10, 13.55, -27.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_14", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-10, 12.65, -27.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_15", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-10, 13.55, -31.6}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_16", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-10, 12.65, -31.6}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_17", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-10, 13.55, -35.8}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_18", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-10, 12.65, -35.8}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_19", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-10, 13.55, -40}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_20", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-10, 12.65, -40}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_21", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-10, 13.55, -44.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_22", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-10, 12.65, -44.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_23", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-10, 13.55, -48.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_24", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-10, 12.65, -48.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_25", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-6, 13.55, -2.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_26", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-6, 12.65, -2.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_27", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-6, 13.55, -6.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_28", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-6, 12.65, -6.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_29", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-6, 13.55, -10.6}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_30", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-6, 12.65, -10.6}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_31", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-6, 13.55, -14.8}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_32", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-6, 12.65, -14.8}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_33", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-6, 13.55, -19}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_34", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-6, 12.65, -19}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_35", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-6, 13.55, -23.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_36", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-6, 12.65, -23.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_37", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-6, 13.55, -27.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_38", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-6, 12.65, -27.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_39", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-6, 13.55, -31.6}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_40", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-6, 12.65, -31.6}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_41", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-6, 13.55, -35.8}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_42", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-6, 12.65, -35.8}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_43", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-6, 13.55, -40}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_44", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-6, 12.65, -40}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_45", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-6, 13.55, -44.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_46", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-6, 12.65, -44.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_47", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-6, 13.55, -48.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_48", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-6, 12.65, -48.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_49", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-2, 13.55, -2.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_50", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-2, 12.65, -2.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_51", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-2, 13.55, -6.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_52", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-2, 12.65, -6.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_53", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-2, 13.55, -10.6}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_54", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-2, 12.65, -10.6}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_55", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-2, 13.55, -14.8}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_56", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-2, 12.65, -14.8}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_57", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-2, 13.55, -19}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_58", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-2, 12.65, -19}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_59", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-2, 13.55, -23.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_60", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-2, 12.65, -23.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_61", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-2, 13.55, -27.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_62", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-2, 12.65, -27.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_63", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-2, 13.55, -31.6}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_64", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-2, 12.65, -31.6}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_65", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-2, 13.55, -35.8}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_66", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-2, 12.65, -35.8}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_67", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-2, 13.55, -40}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_68", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-2, 12.65, -40}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_69", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-2, 13.55, -44.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_70", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-2, 12.65, -44.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_71", shape = "Block", size = {3.2, 0.9, 3.2}, center = {-2, 13.55, -48.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_72", shape = "Block", size = {1.8, 0.9, 1.8}, center = {-2, 12.65, -48.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_73", shape = "Block", size = {3.2, 0.9, 3.2}, center = {2, 13.55, -2.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_74", shape = "Block", size = {1.8, 0.9, 1.8}, center = {2, 12.65, -2.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_75", shape = "Block", size = {3.2, 0.9, 3.2}, center = {2, 13.55, -6.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_76", shape = "Block", size = {1.8, 0.9, 1.8}, center = {2, 12.65, -6.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_77", shape = "Block", size = {3.2, 0.9, 3.2}, center = {2, 13.55, -10.6}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_78", shape = "Block", size = {1.8, 0.9, 1.8}, center = {2, 12.65, -10.6}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_79", shape = "Block", size = {3.2, 0.9, 3.2}, center = {2, 13.55, -14.8}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_80", shape = "Block", size = {1.8, 0.9, 1.8}, center = {2, 12.65, -14.8}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_81", shape = "Block", size = {3.2, 0.9, 3.2}, center = {2, 13.55, -19}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_82", shape = "Block", size = {1.8, 0.9, 1.8}, center = {2, 12.65, -19}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_83", shape = "Block", size = {3.2, 0.9, 3.2}, center = {2, 13.55, -23.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_84", shape = "Block", size = {1.8, 0.9, 1.8}, center = {2, 12.65, -23.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_85", shape = "Block", size = {3.2, 0.9, 3.2}, center = {2, 13.55, -27.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_86", shape = "Block", size = {1.8, 0.9, 1.8}, center = {2, 12.65, -27.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_87", shape = "Block", size = {3.2, 0.9, 3.2}, center = {2, 13.55, -31.6}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_88", shape = "Block", size = {1.8, 0.9, 1.8}, center = {2, 12.65, -31.6}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_89", shape = "Block", size = {3.2, 0.9, 3.2}, center = {2, 13.55, -35.8}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_90", shape = "Block", size = {1.8, 0.9, 1.8}, center = {2, 12.65, -35.8}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_91", shape = "Block", size = {3.2, 0.9, 3.2}, center = {2, 13.55, -40}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_92", shape = "Block", size = {1.8, 0.9, 1.8}, center = {2, 12.65, -40}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_93", shape = "Block", size = {3.2, 0.9, 3.2}, center = {2, 13.55, -44.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_94", shape = "Block", size = {1.8, 0.9, 1.8}, center = {2, 12.65, -44.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_95", shape = "Block", size = {3.2, 0.9, 3.2}, center = {2, 13.55, -48.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_96", shape = "Block", size = {1.8, 0.9, 1.8}, center = {2, 12.65, -48.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_97", shape = "Block", size = {3.2, 0.9, 3.2}, center = {6, 13.55, -2.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_98", shape = "Block", size = {1.8, 0.9, 1.8}, center = {6, 12.65, -2.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_99", shape = "Block", size = {3.2, 0.9, 3.2}, center = {6, 13.55, -6.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_100", shape = "Block", size = {1.8, 0.9, 1.8}, center = {6, 12.65, -6.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_101", shape = "Block", size = {3.2, 0.9, 3.2}, center = {6, 13.55, -10.6}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_102", shape = "Block", size = {1.8, 0.9, 1.8}, center = {6, 12.65, -10.6}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_103", shape = "Block", size = {3.2, 0.9, 3.2}, center = {6, 13.55, -14.8}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_104", shape = "Block", size = {1.8, 0.9, 1.8}, center = {6, 12.65, -14.8}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_105", shape = "Block", size = {3.2, 0.9, 3.2}, center = {6, 13.55, -19}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_106", shape = "Block", size = {1.8, 0.9, 1.8}, center = {6, 12.65, -19}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_107", shape = "Block", size = {3.2, 0.9, 3.2}, center = {6, 13.55, -23.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_108", shape = "Block", size = {1.8, 0.9, 1.8}, center = {6, 12.65, -23.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_109", shape = "Block", size = {3.2, 0.9, 3.2}, center = {6, 13.55, -27.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_110", shape = "Block", size = {1.8, 0.9, 1.8}, center = {6, 12.65, -27.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_111", shape = "Block", size = {3.2, 0.9, 3.2}, center = {6, 13.55, -31.6}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_112", shape = "Block", size = {1.8, 0.9, 1.8}, center = {6, 12.65, -31.6}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_113", shape = "Block", size = {3.2, 0.9, 3.2}, center = {6, 13.55, -35.8}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_114", shape = "Block", size = {1.8, 0.9, 1.8}, center = {6, 12.65, -35.8}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_115", shape = "Block", size = {3.2, 0.9, 3.2}, center = {6, 13.55, -40}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_116", shape = "Block", size = {1.8, 0.9, 1.8}, center = {6, 12.65, -40}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_117", shape = "Block", size = {3.2, 0.9, 3.2}, center = {6, 13.55, -44.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_118", shape = "Block", size = {1.8, 0.9, 1.8}, center = {6, 12.65, -44.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_119", shape = "Block", size = {3.2, 0.9, 3.2}, center = {6, 13.55, -48.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_120", shape = "Block", size = {1.8, 0.9, 1.8}, center = {6, 12.65, -48.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_121", shape = "Block", size = {3.2, 0.9, 3.2}, center = {10, 13.55, -2.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_122", shape = "Block", size = {1.8, 0.9, 1.8}, center = {10, 12.65, -2.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_123", shape = "Block", size = {3.2, 0.9, 3.2}, center = {10, 13.55, -6.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_124", shape = "Block", size = {1.8, 0.9, 1.8}, center = {10, 12.65, -6.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_125", shape = "Block", size = {3.2, 0.9, 3.2}, center = {10, 13.55, -10.6}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_126", shape = "Block", size = {1.8, 0.9, 1.8}, center = {10, 12.65, -10.6}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_127", shape = "Block", size = {3.2, 0.9, 3.2}, center = {10, 13.55, -14.8}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_128", shape = "Block", size = {1.8, 0.9, 1.8}, center = {10, 12.65, -14.8}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_129", shape = "Block", size = {3.2, 0.9, 3.2}, center = {10, 13.55, -19}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_130", shape = "Block", size = {1.8, 0.9, 1.8}, center = {10, 12.65, -19}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_131", shape = "Block", size = {3.2, 0.9, 3.2}, center = {10, 13.55, -23.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_132", shape = "Block", size = {1.8, 0.9, 1.8}, center = {10, 12.65, -23.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_133", shape = "Block", size = {3.2, 0.9, 3.2}, center = {10, 13.55, -27.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_134", shape = "Block", size = {1.8, 0.9, 1.8}, center = {10, 12.65, -27.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_135", shape = "Block", size = {3.2, 0.9, 3.2}, center = {10, 13.55, -31.6}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_136", shape = "Block", size = {1.8, 0.9, 1.8}, center = {10, 12.65, -31.6}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_137", shape = "Block", size = {3.2, 0.9, 3.2}, center = {10, 13.55, -35.8}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_138", shape = "Block", size = {1.8, 0.9, 1.8}, center = {10, 12.65, -35.8}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_139", shape = "Block", size = {3.2, 0.9, 3.2}, center = {10, 13.55, -40}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_140", shape = "Block", size = {1.8, 0.9, 1.8}, center = {10, 12.65, -40}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_141", shape = "Block", size = {3.2, 0.9, 3.2}, center = {10, 13.55, -44.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_142", shape = "Block", size = {1.8, 0.9, 1.8}, center = {10, 12.65, -44.2}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_143", shape = "Block", size = {3.2, 0.9, 3.2}, center = {10, 13.55, -48.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Cuna_Techo_144", shape = "Block", size = {1.8, 0.9, 1.8}, center = {10, 12.65, -48.4}, rot = {0, 0, 0}, color = "#A29C95", material = "Fabric", grupo = "Cunas", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#847C73", "#948A7E"}}},
	{name = "Mural_1_Fondo", shape = "Block", size = {0.2, 5.6, 9.6}, center = {-13.9, 8.4, -12}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px", shape = "Block", size = {0.2, 0.4, 9.6}, center = {-13.7, 11, -12}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_2", shape = "Block", size = {0.2, 0.4, 9.6}, center = {-13.7, 10.6, -12}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_3", shape = "Block", size = {0.2, 0.4, 4.4}, center = {-13.7, 10.2, -9.4}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_4", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 10.2, -12}, rot = {0, 0, 0}, color = "#E7C9A5", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_5", shape = "Block", size = {0.2, 0.4, 1.6}, center = {-13.7, 10.2, -13.2}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_6", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 10.2, -14.2}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_7", shape = "Block", size = {0.2, 0.4, 2.4}, center = {-13.7, 10.2, -15.6}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_8", shape = "Block", size = {0.2, 0.4, 4.4}, center = {-13.7, 9.8, -9.4}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_9", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 9.8, -12}, rot = {0, 0, 0}, color = "#E7C9A5", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_10", shape = "Block", size = {0.2, 0.4, 1.2}, center = {-13.7, 9.8, -13}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_11", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 9.8, -13.8}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_12", shape = "Block", size = {0.2, 0.4, 2.8}, center = {-13.7, 9.8, -15.4}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_13", shape = "Block", size = {0.2, 0.4, 3.2}, center = {-13.7, 9.4, -8.8}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_14", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 9.4, -10.6}, rot = {0, 0, 0}, color = "#3A2A44", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_15", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 9.4, -11.2}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_16", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 9.4, -12}, rot = {0, 0, 0}, color = "#E7C9A5", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_17", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 9.4, -12.8}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_18", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 9.4, -13.4}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_19", shape = "Block", size = {0.2, 0.4, 3.2}, center = {-13.7, 9.4, -15.2}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_20", shape = "Block", size = {0.2, 0.4, 3.6}, center = {-13.7, 9, -9}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_21", shape = "Block", size = {0.2, 0.4, 2}, center = {-13.7, 9, -11.8}, rot = {0, 0, 0}, color = "#3A2A44", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_22", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 9, -13}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_23", shape = "Block", size = {0.2, 0.4, 3.6}, center = {-13.7, 9, -15}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_24", shape = "Block", size = {0.2, 0.4, 4}, center = {-13.7, 8.6, -9.2}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_25", shape = "Block", size = {0.2, 0.4, 1.2}, center = {-13.7, 8.6, -11.8}, rot = {0, 0, 0}, color = "#3A2A44", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_26", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 8.6, -12.6}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_27", shape = "Block", size = {0.2, 0.4, 4}, center = {-13.7, 8.6, -14.8}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_28", shape = "Block", size = {0.2, 0.4, 4}, center = {-13.7, 8.2, -9.2}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_29", shape = "Block", size = {0.2, 0.4, 1.6}, center = {-13.7, 8.2, -12}, rot = {0, 0, 0}, color = "#3A2A44", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_30", shape = "Block", size = {0.2, 0.4, 4}, center = {-13.7, 8.2, -14.8}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_31", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7.8, -7.4}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_32", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7.8, -8}, rot = {0, 0, 0}, color = "#C86F3C", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_33", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7.8, -8.6}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_34", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7.8, -9.2}, rot = {0, 0, 0}, color = "#6FA9B5", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_35", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7.8, -9.8}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_36", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7.8, -10.4}, rot = {0, 0, 0}, color = "#7E9B4A", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_37", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7.8, -11}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_38", shape = "Block", size = {0.2, 0.4, 1.6}, center = {-13.7, 7.8, -12}, rot = {0, 0, 0}, color = "#3A2A44", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_39", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7.8, -13.2}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_40", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7.8, -14}, rot = {0, 0, 0}, color = "#B04A7A", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_41", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7.8, -14.6}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_42", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7.8, -15.2}, rot = {0, 0, 0}, color = "#E2B84A", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_43", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7.8, -16}, rot = {0, 0, 0}, color = "#4E7FA8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_44", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7.8, -16.6}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_45", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7.4, -7.4}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_46", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7.4, -8}, rot = {0, 0, 0}, color = "#C86F3C", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_47", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7.4, -8.6}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_48", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7.4, -9.2}, rot = {0, 0, 0}, color = "#6FA9B5", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_49", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7.4, -9.8}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_50", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7.4, -10.4}, rot = {0, 0, 0}, color = "#7E9B4A", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_51", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7.4, -11}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_52", shape = "Block", size = {0.2, 0.4, 1.6}, center = {-13.7, 7.4, -12}, rot = {0, 0, 0}, color = "#3A2A44", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_53", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7.4, -13.2}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_54", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7.4, -14}, rot = {0, 0, 0}, color = "#B04A7A", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_55", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7.4, -14.6}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_56", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7.4, -15.2}, rot = {0, 0, 0}, color = "#E2B84A", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_57", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7.4, -16}, rot = {0, 0, 0}, color = "#4E7FA8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_58", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7.4, -16.6}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_59", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7, -7.4}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_60", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7, -8}, rot = {0, 0, 0}, color = "#C86F3C", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_61", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7, -8.6}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_62", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7, -9.2}, rot = {0, 0, 0}, color = "#6FA9B5", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_63", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7, -9.8}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_64", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7, -10.4}, rot = {0, 0, 0}, color = "#7E9B4A", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_65", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7, -11}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_66", shape = "Block", size = {0.2, 0.4, 1.6}, center = {-13.7, 7, -12}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_67", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7, -13.2}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_68", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7, -14}, rot = {0, 0, 0}, color = "#B04A7A", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_69", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7, -14.6}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_70", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7, -15.2}, rot = {0, 0, 0}, color = "#E2B84A", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_71", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7, -16}, rot = {0, 0, 0}, color = "#4E7FA8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_72", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7, -16.6}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_73", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 6.6, -7.4}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_74", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 6.6, -8}, rot = {0, 0, 0}, color = "#C86F3C", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_75", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 6.6, -8.6}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_76", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 6.6, -9.2}, rot = {0, 0, 0}, color = "#6FA9B5", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_77", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 6.6, -9.8}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_78", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 6.6, -10.4}, rot = {0, 0, 0}, color = "#7E9B4A", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_79", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 6.6, -11}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_80", shape = "Block", size = {0.2, 0.4, 1.6}, center = {-13.7, 6.6, -12}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_81", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 6.6, -13.2}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_82", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 6.6, -14}, rot = {0, 0, 0}, color = "#B04A7A", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_83", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 6.6, -14.6}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_84", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 6.6, -15.2}, rot = {0, 0, 0}, color = "#E2B84A", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_85", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 6.6, -16}, rot = {0, 0, 0}, color = "#4E7FA8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_86", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 6.6, -16.6}, rot = {0, 0, 0}, color = "#E9DFC8", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_87", shape = "Block", size = {0.2, 0.4, 9.6}, center = {-13.7, 6.2, -12}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Px_88", shape = "Block", size = {0.2, 0.4, 9.6}, center = {-13.7, 5.8, -12}, rot = {0, 0, 0}, color = "#8A6342", material = "Wood", grupo = "Murales", n = 1},
	{name = "Mural_1_Marco", shape = "Block", size = {0.5, 0.5, 10.6}, center = {-13.65, 5.35, -12}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Murales", n = 1},
	{name = "Mural_1_Marco_2", shape = "Block", size = {0.5, 6.6, 0.5}, center = {-13.65, 8.4, -17.05}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Murales", n = 1},
	{name = "Mural_1_Marco_3", shape = "Block", size = {0.5, 0.5, 10.6}, center = {-13.65, 11.45, -12}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Murales", n = 1},
	{name = "Mural_1_Marco_4", shape = "Block", size = {0.5, 6.6, 0.5}, center = {-13.65, 8.4, -6.95}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Murales", n = 1},
	{name = "Mural_2_Fondo", shape = "Block", size = {0.2, 5.6, 9.6}, center = {-13.9, 8.4, -28}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 11, -23.4}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_2", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 11, -23.8}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_3", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 11, -24.4}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_4", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 11, -25}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_5", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 11, -25.6}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_6", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 11, -26.2}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_7", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 11, -26.8}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_8", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 11, -27.4}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_9", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 11, -28}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_10", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 11, -28.6}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_11", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 11, -29.2}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_12", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 11, -29.8}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_13", shape = "Block", size = {0.2, 0.4, 2.8}, center = {-13.7, 11, -31.4}, rot = {0, 0, 0}, color = "#2B2536", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_14", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 10.6, -23.4}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_15", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 10.6, -23.8}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_16", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 10.6, -24.4}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_17", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 10.6, -25}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_18", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 10.6, -25.6}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_19", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 10.6, -26.2}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_20", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 10.6, -26.8}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_21", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 10.6, -27.4}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_22", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 10.6, -28}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_23", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 10.6, -28.6}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_24", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 10.6, -29.2}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_25", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 10.6, -29.8}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_26", shape = "Block", size = {0.2, 0.4, 2.8}, center = {-13.7, 10.6, -31.4}, rot = {0, 0, 0}, color = "#2B2536", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_27", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 10.2, -23.4}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_28", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 10.2, -23.8}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_29", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 10.2, -24.4}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_30", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 10.2, -25}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_31", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 10.2, -25.6}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_32", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 10.2, -26.2}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_33", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 10.2, -26.8}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_34", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 10.2, -27.4}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_35", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 10.2, -28}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_36", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 10.2, -28.6}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_37", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 10.2, -29.2}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_38", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 10.2, -29.8}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_39", shape = "Block", size = {0.2, 0.4, 2.8}, center = {-13.7, 10.2, -31.4}, rot = {0, 0, 0}, color = "#2B2536", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_40", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 9.8, -23.4}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_41", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 9.8, -23.8}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_42", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 9.8, -24.4}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_43", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 9.8, -25}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_44", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 9.8, -25.6}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_45", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 9.8, -26.2}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_46", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 9.8, -26.8}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_47", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 9.8, -27.4}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_48", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 9.8, -28}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_49", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 9.8, -28.6}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_50", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 9.8, -29.2}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_51", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 9.8, -29.8}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_52", shape = "Block", size = {0.2, 0.4, 2.8}, center = {-13.7, 9.8, -31.4}, rot = {0, 0, 0}, color = "#2B2536", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_53", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 9.4, -23.4}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_54", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 9.4, -23.8}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_55", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 9.4, -24.4}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_56", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 9.4, -25}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_57", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 9.4, -25.6}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_58", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 9.4, -26.2}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_59", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 9.4, -26.8}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_60", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 9.4, -27.4}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_61", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 9.4, -28}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_62", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 9.4, -28.6}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_63", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 9.4, -29.2}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_64", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 9.4, -29.8}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_65", shape = "Block", size = {0.2, 0.4, 2.8}, center = {-13.7, 9.4, -31.4}, rot = {0, 0, 0}, color = "#2B2536", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_66", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 9, -23.4}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_67", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 9, -23.8}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_68", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 9, -24.4}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_69", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 9, -25}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_70", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 9, -25.6}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_71", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 9, -26.2}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_72", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 9, -26.8}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_73", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 9, -27.4}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_74", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 9, -28}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_75", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 9, -28.6}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_76", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 9, -29.2}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_77", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 9, -29.8}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_78", shape = "Block", size = {0.2, 0.4, 1.2}, center = {-13.7, 9, -30.6}, rot = {0, 0, 0}, color = "#2B2536", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_79", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 9, -31.4}, rot = {0, 0, 0}, color = "#B3ABA0", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_80", shape = "Block", size = {0.2, 0.4, 1.2}, center = {-13.7, 9, -32.2}, rot = {0, 0, 0}, color = "#2B2536", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_81", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 8.6, -23.4}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_82", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 8.6, -23.8}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_83", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 8.6, -24.4}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_84", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 8.6, -25}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_85", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 8.6, -25.6}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_86", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 8.6, -26.2}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_87", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 8.6, -26.8}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_88", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 8.6, -27.4}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_89", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 8.6, -28}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_90", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 8.6, -28.6}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_91", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 8.6, -29.2}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_92", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 8.6, -29.8}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_93", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 8.6, -30.4}, rot = {0, 0, 0}, color = "#2B2536", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_94", shape = "Block", size = {0.2, 0.4, 1.2}, center = {-13.7, 8.6, -31.4}, rot = {0, 0, 0}, color = "#B3ABA0", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_95", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 8.6, -32.4}, rot = {0, 0, 0}, color = "#2B2536", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_96", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 8.2, -23.4}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_97", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 8.2, -23.8}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_98", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 8.2, -24.4}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_99", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 8.2, -25}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_100", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 8.2, -25.6}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_101", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 8.2, -26.2}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_102", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 8.2, -26.8}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_103", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 8.2, -27.4}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_104", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 8.2, -28}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_105", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 8.2, -28.6}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_106", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 8.2, -29.2}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_107", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 8.2, -29.8}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_108", shape = "Block", size = {0.2, 0.4, 1.2}, center = {-13.7, 8.2, -30.6}, rot = {0, 0, 0}, color = "#2B2536", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_109", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 8.2, -31.4}, rot = {0, 0, 0}, color = "#B3ABA0", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_110", shape = "Block", size = {0.2, 0.4, 1.2}, center = {-13.7, 8.2, -32.2}, rot = {0, 0, 0}, color = "#2B2536", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_111", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7.8, -23.4}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_112", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7.8, -23.8}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_113", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7.8, -24.4}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_114", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7.8, -25}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_115", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7.8, -25.6}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_116", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7.8, -26.2}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_117", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7.8, -26.8}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_118", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7.8, -27.4}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_119", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7.8, -28}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_120", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7.8, -28.6}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_121", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7.8, -29.2}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_122", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7.8, -29.8}, rot = {0, 0, 0}, color = "#6E2620", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_123", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7.8, -30.4}, rot = {0, 0, 0}, color = "#2B2536", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_124", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7.8, -31}, rot = {0, 0, 0}, color = "#6F6962", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_125", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7.8, -31.4}, rot = {0, 0, 0}, color = "#2B2536", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_126", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7.8, -31.8}, rot = {0, 0, 0}, color = "#6F6962", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_127", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7.8, -32.4}, rot = {0, 0, 0}, color = "#2B2536", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_128", shape = "Block", size = {0.2, 0.4, 6.8}, center = {-13.7, 7.4, -26.6}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_129", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7.4, -30.4}, rot = {0, 0, 0}, color = "#2B2536", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_130", shape = "Block", size = {0.2, 0.4, 1.2}, center = {-13.7, 7.4, -31.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_131", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7.4, -32.4}, rot = {0, 0, 0}, color = "#2B2536", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_132", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7, -23.4}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_133", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7, -24}, rot = {0, 0, 0}, color = "#2B2536", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_134", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7, -24.6}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_135", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7, -25.2}, rot = {0, 0, 0}, color = "#2B2536", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_136", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7, -25.8}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_137", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7, -26.4}, rot = {0, 0, 0}, color = "#2B2536", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_138", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7, -27}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_139", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7, -27.6}, rot = {0, 0, 0}, color = "#2B2536", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_140", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7, -28.2}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_141", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7, -28.8}, rot = {0, 0, 0}, color = "#2B2536", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_142", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 7, -29.4}, rot = {0, 0, 0}, color = "#8C2F2A", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_143", shape = "Block", size = {0.2, 0.4, 1.2}, center = {-13.7, 7, -30.2}, rot = {0, 0, 0}, color = "#2B2536", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_144", shape = "Block", size = {0.2, 0.4, 1.2}, center = {-13.7, 7, -31.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_145", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7, -32.4}, rot = {0, 0, 0}, color = "#2B2536", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_146", shape = "Block", size = {0.2, 0.4, 7.6}, center = {-13.7, 6.6, -27}, rot = {0, 0, 0}, color = "#2B2536", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_147", shape = "Block", size = {0.2, 0.4, 1.2}, center = {-13.7, 6.6, -31.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_148", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 6.6, -32.4}, rot = {0, 0, 0}, color = "#2B2536", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_149", shape = "Block", size = {0.2, 0.4, 7.6}, center = {-13.7, 6.2, -27}, rot = {0, 0, 0}, color = "#3A3532", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_150", shape = "Block", size = {0.2, 0.4, 1.2}, center = {-13.7, 6.2, -31.4}, rot = {0, 0, 0}, color = "#6F6962", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_151", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 6.2, -32.4}, rot = {0, 0, 0}, color = "#3A3532", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Px_152", shape = "Block", size = {0.2, 0.4, 9.6}, center = {-13.7, 5.8, -28}, rot = {0, 0, 0}, color = "#3A3532", material = "Wood", grupo = "Murales", n = 2},
	{name = "Mural_2_Marco", shape = "Block", size = {0.5, 0.5, 10.6}, center = {-13.65, 5.35, -28}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Murales", n = 2},
	{name = "Mural_2_Marco_2", shape = "Block", size = {0.5, 6.6, 0.5}, center = {-13.65, 8.4, -33.05}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Murales", n = 2},
	{name = "Mural_2_Marco_3", shape = "Block", size = {0.5, 0.5, 10.6}, center = {-13.65, 11.45, -28}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Murales", n = 2},
	{name = "Mural_2_Marco_4", shape = "Block", size = {0.5, 6.6, 0.5}, center = {-13.65, 8.4, -22.95}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Murales", n = 2},
	{name = "Mural_3_Fondo", shape = "Block", size = {0.2, 5.6, 9.6}, center = {-13.9, 8.4, -44}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px", shape = "Block", size = {0.2, 0.4, 9.6}, center = {-13.7, 11, -44}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_2", shape = "Block", size = {0.2, 0.4, 2.4}, center = {-13.7, 10.6, -40.4}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_3", shape = "Block", size = {0.2, 0.4, 4.8}, center = {-13.7, 10.6, -44}, rot = {0, 0, 0}, color = "#D6C29A", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_4", shape = "Block", size = {0.2, 0.4, 2.4}, center = {-13.7, 10.6, -47.6}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_5", shape = "Block", size = {0.2, 0.4, 2.4}, center = {-13.7, 10.2, -40.4}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_6", shape = "Block", size = {0.2, 0.4, 2}, center = {-13.7, 10.2, -42.6}, rot = {0, 0, 0}, color = "#E3D3B0", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_7", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 10.2, -44}, rot = {0, 0, 0}, color = "#E2B84A", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_8", shape = "Block", size = {0.2, 0.4, 2}, center = {-13.7, 10.2, -45.4}, rot = {0, 0, 0}, color = "#E3D3B0", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_9", shape = "Block", size = {0.2, 0.4, 2.4}, center = {-13.7, 10.2, -47.6}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_10", shape = "Block", size = {0.2, 0.4, 2.4}, center = {-13.7, 9.8, -40.4}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_11", shape = "Block", size = {0.2, 0.4, 1.6}, center = {-13.7, 9.8, -42.4}, rot = {0, 0, 0}, color = "#E3D3B0", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_12", shape = "Block", size = {0.2, 0.4, 1.6}, center = {-13.7, 9.8, -44}, rot = {0, 0, 0}, color = "#E2B84A", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_13", shape = "Block", size = {0.2, 0.4, 1.6}, center = {-13.7, 9.8, -45.6}, rot = {0, 0, 0}, color = "#E3D3B0", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_14", shape = "Block", size = {0.2, 0.4, 2.4}, center = {-13.7, 9.8, -47.6}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_15", shape = "Block", size = {0.2, 0.4, 2.4}, center = {-13.7, 9.4, -40.4}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_16", shape = "Block", size = {0.2, 0.4, 1.6}, center = {-13.7, 9.4, -42.4}, rot = {0, 0, 0}, color = "#E3D3B0", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_17", shape = "Block", size = {0.2, 0.4, 1.6}, center = {-13.7, 9.4, -44}, rot = {0, 0, 0}, color = "#E2B84A", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_18", shape = "Block", size = {0.2, 0.4, 1.6}, center = {-13.7, 9.4, -45.6}, rot = {0, 0, 0}, color = "#E3D3B0", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_19", shape = "Block", size = {0.2, 0.4, 2.4}, center = {-13.7, 9.4, -47.6}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_20", shape = "Block", size = {0.2, 0.4, 2.4}, center = {-13.7, 9, -40.4}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_21", shape = "Block", size = {0.2, 0.4, 1.6}, center = {-13.7, 9, -42.4}, rot = {0, 0, 0}, color = "#E3D3B0", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_22", shape = "Block", size = {0.2, 0.4, 1.6}, center = {-13.7, 9, -44}, rot = {0, 0, 0}, color = "#E2B84A", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_23", shape = "Block", size = {0.2, 0.4, 1.6}, center = {-13.7, 9, -45.6}, rot = {0, 0, 0}, color = "#E3D3B0", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_24", shape = "Block", size = {0.2, 0.4, 2.4}, center = {-13.7, 9, -47.6}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_25", shape = "Block", size = {0.2, 0.4, 2.4}, center = {-13.7, 8.6, -40.4}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_26", shape = "Block", size = {0.2, 0.4, 2}, center = {-13.7, 8.6, -42.6}, rot = {0, 0, 0}, color = "#E3D3B0", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_27", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 8.6, -44}, rot = {0, 0, 0}, color = "#E2B84A", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_28", shape = "Block", size = {0.2, 0.4, 2}, center = {-13.7, 8.6, -45.4}, rot = {0, 0, 0}, color = "#E3D3B0", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_29", shape = "Block", size = {0.2, 0.4, 2.4}, center = {-13.7, 8.6, -47.6}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_30", shape = "Block", size = {0.2, 0.4, 2.4}, center = {-13.7, 8.2, -40.4}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_31", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 8.2, -42}, rot = {0, 0, 0}, color = "#E3D3B0", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_32", shape = "Block", size = {0.2, 0.4, 3.6}, center = {-13.7, 8.2, -44.2}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_33", shape = "Block", size = {0.2, 0.4, 0.4}, center = {-13.7, 8.2, -46.2}, rot = {0, 0, 0}, color = "#E3D3B0", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_34", shape = "Block", size = {0.2, 0.4, 2.4}, center = {-13.7, 8.2, -47.6}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_35", shape = "Block", size = {0.2, 0.4, 2.4}, center = {-13.7, 7.8, -40.4}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_36", shape = "Block", size = {0.2, 0.4, 4.8}, center = {-13.7, 7.8, -44}, rot = {0, 0, 0}, color = "#E3D3B0", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_37", shape = "Block", size = {0.2, 0.4, 2.4}, center = {-13.7, 7.8, -47.6}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_38", shape = "Block", size = {0.2, 0.4, 2.4}, center = {-13.7, 7.4, -40.4}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_39", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7.4, -42}, rot = {0, 0, 0}, color = "#E3D3B0", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_40", shape = "Block", size = {0.2, 0.4, 3.2}, center = {-13.7, 7.4, -44}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_41", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 7.4, -46}, rot = {0, 0, 0}, color = "#E3D3B0", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_42", shape = "Block", size = {0.2, 0.4, 2.4}, center = {-13.7, 7.4, -47.6}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_43", shape = "Block", size = {0.2, 0.4, 2.4}, center = {-13.7, 7, -40.4}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_44", shape = "Block", size = {0.2, 0.4, 4.8}, center = {-13.7, 7, -44}, rot = {0, 0, 0}, color = "#E3D3B0", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_45", shape = "Block", size = {0.2, 0.4, 2.4}, center = {-13.7, 7, -47.6}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_46", shape = "Block", size = {0.2, 0.4, 2.4}, center = {-13.7, 6.6, -40.4}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_47", shape = "Block", size = {0.2, 0.4, 0.8}, center = {-13.7, 6.6, -42}, rot = {0, 0, 0}, color = "#E3D3B0", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_48", shape = "Block", size = {0.2, 0.4, 4}, center = {-13.7, 6.6, -44.4}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_49", shape = "Block", size = {0.2, 0.4, 2.4}, center = {-13.7, 6.6, -47.6}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_50", shape = "Block", size = {0.2, 0.4, 2.4}, center = {-13.7, 6.2, -40.4}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_51", shape = "Block", size = {0.2, 0.4, 4.8}, center = {-13.7, 6.2, -44}, rot = {0, 0, 0}, color = "#E3D3B0", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_52", shape = "Block", size = {0.2, 0.4, 2.4}, center = {-13.7, 6.2, -47.6}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Px_53", shape = "Block", size = {0.2, 0.4, 9.6}, center = {-13.7, 5.8, -44}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Murales", n = 3},
	{name = "Mural_3_Marco", shape = "Block", size = {0.5, 0.5, 10.6}, center = {-13.65, 5.35, -44}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Murales", n = 3},
	{name = "Mural_3_Marco_2", shape = "Block", size = {0.5, 6.6, 0.5}, center = {-13.65, 8.4, -49.05}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Murales", n = 3},
	{name = "Mural_3_Marco_3", shape = "Block", size = {0.5, 0.5, 10.6}, center = {-13.65, 11.45, -44}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Murales", n = 3},
	{name = "Mural_3_Marco_4", shape = "Block", size = {0.5, 6.6, 0.5}, center = {-13.65, 8.4, -38.95}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Murales", n = 3},
	{name = "Mural_4_Fondo", shape = "Block", size = {0.2, 5.6, 9.6}, center = {13.9, 8.4, -12}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px", shape = "Block", size = {0.2, 0.4, 9.6}, center = {13.7, 11, -12}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_2", shape = "Block", size = {0.2, 0.4, 9.6}, center = {13.7, 10.6, -12}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_3", shape = "Block", size = {0.2, 0.4, 9.6}, center = {13.7, 10.2, -12}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_4", shape = "Block", size = {0.2, 0.4, 3.6}, center = {13.7, 9.8, -15}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_5", shape = "Block", size = {0.2, 0.4, 0.8}, center = {13.7, 9.8, -12.8}, rot = {0, 0, 0}, color = "#B3ABA0", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_6", shape = "Block", size = {0.2, 0.4, 0.8}, center = {13.7, 9.8, -12}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_7", shape = "Block", size = {0.2, 0.4, 0.8}, center = {13.7, 9.8, -11.2}, rot = {0, 0, 0}, color = "#B3ABA0", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_8", shape = "Block", size = {0.2, 0.4, 3.6}, center = {13.7, 9.8, -9}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_9", shape = "Block", size = {0.2, 0.4, 3.6}, center = {13.7, 9.4, -15}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_10", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 9.4, -13}, rot = {0, 0, 0}, color = "#B3ABA0", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_11", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 9.4, -12.6}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_12", shape = "Block", size = {0.2, 0.4, 0.8}, center = {13.7, 9.4, -12}, rot = {0, 0, 0}, color = "#B3ABA0", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_13", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 9.4, -11.4}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_14", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 9.4, -11}, rot = {0, 0, 0}, color = "#B3ABA0", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_15", shape = "Block", size = {0.2, 0.4, 3.6}, center = {13.7, 9.4, -9}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_16", shape = "Block", size = {0.2, 0.4, 4}, center = {13.7, 9, -14.8}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_17", shape = "Block", size = {0.2, 0.4, 2}, center = {13.7, 9, -11.8}, rot = {0, 0, 0}, color = "#B3ABA0", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_18", shape = "Block", size = {0.2, 0.4, 3.6}, center = {13.7, 9, -9}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_19", shape = "Block", size = {0.2, 0.4, 4}, center = {13.7, 8.6, -14.8}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_20", shape = "Block", size = {0.2, 0.4, 1.6}, center = {13.7, 8.6, -12}, rot = {0, 0, 0}, color = "#B3ABA0", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_21", shape = "Block", size = {0.2, 0.4, 4}, center = {13.7, 8.6, -9.2}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_22", shape = "Block", size = {0.2, 0.4, 4}, center = {13.7, 8.2, -14.8}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_23", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 8.2, -12.6}, rot = {0, 0, 0}, color = "#B3ABA0", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_24", shape = "Block", size = {0.2, 0.4, 0.8}, center = {13.7, 8.2, -12}, rot = {0, 0, 0}, color = "#6F6962", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_25", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 8.2, -11.4}, rot = {0, 0, 0}, color = "#B3ABA0", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_26", shape = "Block", size = {0.2, 0.4, 4}, center = {13.7, 8.2, -9.2}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_27", shape = "Block", size = {0.2, 0.4, 4}, center = {13.7, 7.8, -14.8}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_28", shape = "Block", size = {0.2, 0.4, 1.6}, center = {13.7, 7.8, -12}, rot = {0, 0, 0}, color = "#6F6962", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_29", shape = "Block", size = {0.2, 0.4, 4}, center = {13.7, 7.8, -9.2}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_30", shape = "Block", size = {0.2, 0.4, 4}, center = {13.7, 7.4, -14.8}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_31", shape = "Block", size = {0.2, 0.4, 1.6}, center = {13.7, 7.4, -12}, rot = {0, 0, 0}, color = "#6F6962", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_32", shape = "Block", size = {0.2, 0.4, 4}, center = {13.7, 7.4, -9.2}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_33", shape = "Block", size = {0.2, 0.4, 4}, center = {13.7, 7, -14.8}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_34", shape = "Block", size = {0.2, 0.4, 1.6}, center = {13.7, 7, -12}, rot = {0, 0, 0}, color = "#6F6962", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_35", shape = "Block", size = {0.2, 0.4, 4}, center = {13.7, 7, -9.2}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_36", shape = "Block", size = {0.2, 0.4, 4}, center = {13.7, 6.6, -14.8}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_37", shape = "Block", size = {0.2, 0.4, 1.6}, center = {13.7, 6.6, -12}, rot = {0, 0, 0}, color = "#6F6962", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_38", shape = "Block", size = {0.2, 0.4, 4}, center = {13.7, 6.6, -9.2}, rot = {0, 0, 0}, color = "#57524C", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_39", shape = "Block", size = {0.2, 0.4, 4}, center = {13.7, 6.2, -14.8}, rot = {0, 0, 0}, color = "#3A3532", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_40", shape = "Block", size = {0.2, 0.4, 1.6}, center = {13.7, 6.2, -12}, rot = {0, 0, 0}, color = "#6F6962", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_41", shape = "Block", size = {0.2, 0.4, 4}, center = {13.7, 6.2, -9.2}, rot = {0, 0, 0}, color = "#3A3532", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Px_42", shape = "Block", size = {0.2, 0.4, 9.6}, center = {13.7, 5.8, -12}, rot = {0, 0, 0}, color = "#3A3532", material = "Wood", grupo = "Murales", n = 4},
	{name = "Mural_4_Marco", shape = "Block", size = {0.5, 0.5, 10.6}, center = {13.65, 5.35, -12}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Murales", n = 4},
	{name = "Mural_4_Marco_2", shape = "Block", size = {0.5, 6.6, 0.5}, center = {13.65, 8.4, -17.05}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Murales", n = 4},
	{name = "Mural_4_Marco_3", shape = "Block", size = {0.5, 0.5, 10.6}, center = {13.65, 11.45, -12}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Murales", n = 4},
	{name = "Mural_4_Marco_4", shape = "Block", size = {0.5, 6.6, 0.5}, center = {13.65, 8.4, -6.95}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Murales", n = 4},
	{name = "Mural_5_Fondo", shape = "Block", size = {0.2, 5.6, 9.6}, center = {13.9, 8.4, -28}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px", shape = "Block", size = {0.2, 0.4, 4.4}, center = {13.7, 11, -30.6}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_2", shape = "Block", size = {0.2, 0.4, 0.8}, center = {13.7, 11, -28}, rot = {0, 0, 0}, color = "#3A3532", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_3", shape = "Block", size = {0.2, 0.4, 4.4}, center = {13.7, 11, -25.4}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_4", shape = "Block", size = {0.2, 0.4, 4.4}, center = {13.7, 10.6, -30.6}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_5", shape = "Block", size = {0.2, 0.4, 0.8}, center = {13.7, 10.6, -28}, rot = {0, 0, 0}, color = "#3A3532", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_6", shape = "Block", size = {0.2, 0.4, 4.4}, center = {13.7, 10.6, -25.4}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_7", shape = "Block", size = {0.2, 0.4, 4.4}, center = {13.7, 10.2, -30.6}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_8", shape = "Block", size = {0.2, 0.4, 0.8}, center = {13.7, 10.2, -28}, rot = {0, 0, 0}, color = "#3A3532", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_9", shape = "Block", size = {0.2, 0.4, 4.4}, center = {13.7, 10.2, -25.4}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_10", shape = "Block", size = {0.2, 0.4, 3.6}, center = {13.7, 9.8, -31}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_11", shape = "Block", size = {0.2, 0.4, 2.4}, center = {13.7, 9.8, -28}, rot = {0, 0, 0}, color = "#E2B84A", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_12", shape = "Block", size = {0.2, 0.4, 3.6}, center = {13.7, 9.8, -25}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_13", shape = "Block", size = {0.2, 0.4, 3.2}, center = {13.7, 9.4, -31.2}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_14", shape = "Block", size = {0.2, 0.4, 3.2}, center = {13.7, 9.4, -28}, rot = {0, 0, 0}, color = "#E2B84A", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_15", shape = "Block", size = {0.2, 0.4, 3.2}, center = {13.7, 9.4, -24.8}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_16", shape = "Block", size = {0.2, 0.4, 3.2}, center = {13.7, 9, -31.2}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_17", shape = "Block", size = {0.2, 0.4, 3.2}, center = {13.7, 9, -28}, rot = {0, 0, 0}, color = "#E2B84A", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_18", shape = "Block", size = {0.2, 0.4, 3.2}, center = {13.7, 9, -24.8}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_19", shape = "Block", size = {0.2, 0.4, 2.8}, center = {13.7, 8.6, -31.4}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_20", shape = "Block", size = {0.2, 0.4, 4}, center = {13.7, 8.6, -28}, rot = {0, 0, 0}, color = "#E2B84A", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_21", shape = "Block", size = {0.2, 0.4, 2.8}, center = {13.7, 8.6, -24.6}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_22", shape = "Block", size = {0.2, 0.4, 2.8}, center = {13.7, 8.2, -31.4}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_23", shape = "Block", size = {0.2, 0.4, 4}, center = {13.7, 8.2, -28}, rot = {0, 0, 0}, color = "#E2B84A", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_24", shape = "Block", size = {0.2, 0.4, 2.8}, center = {13.7, 8.2, -24.6}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_25", shape = "Block", size = {0.2, 0.4, 2.4}, center = {13.7, 7.8, -31.6}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_26", shape = "Block", size = {0.2, 0.4, 4.8}, center = {13.7, 7.8, -28}, rot = {0, 0, 0}, color = "#B48F55", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_27", shape = "Block", size = {0.2, 0.4, 2.4}, center = {13.7, 7.8, -24.4}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_28", shape = "Block", size = {0.2, 0.4, 9.6}, center = {13.7, 7.4, -28}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_29", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 7, -32.6}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_30", shape = "Block", size = {0.2, 0.4, 0.8}, center = {13.7, 7, -32}, rot = {0, 0, 0}, color = "#6A6158", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_31", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 7, -31.4}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_32", shape = "Block", size = {0.2, 0.4, 0.8}, center = {13.7, 7, -30.8}, rot = {0, 0, 0}, color = "#6A6158", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_33", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 7, -30.2}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_34", shape = "Block", size = {0.2, 0.4, 0.8}, center = {13.7, 7, -29.6}, rot = {0, 0, 0}, color = "#6A6158", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_35", shape = "Block", size = {0.2, 0.4, 2.4}, center = {13.7, 7, -28}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_36", shape = "Block", size = {0.2, 0.4, 0.8}, center = {13.7, 7, -26.4}, rot = {0, 0, 0}, color = "#6A6158", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_37", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 7, -25.8}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_38", shape = "Block", size = {0.2, 0.4, 0.8}, center = {13.7, 7, -25.2}, rot = {0, 0, 0}, color = "#6A6158", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_39", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 7, -24.6}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_40", shape = "Block", size = {0.2, 0.4, 0.8}, center = {13.7, 7, -24}, rot = {0, 0, 0}, color = "#6A6158", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_41", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 7, -23.4}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_42", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 6.6, -32.6}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_43", shape = "Block", size = {0.2, 0.4, 0.8}, center = {13.7, 6.6, -32}, rot = {0, 0, 0}, color = "#6A6158", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_44", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 6.6, -31.4}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_45", shape = "Block", size = {0.2, 0.4, 0.8}, center = {13.7, 6.6, -30.8}, rot = {0, 0, 0}, color = "#6A6158", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_46", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 6.6, -30.2}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_47", shape = "Block", size = {0.2, 0.4, 0.8}, center = {13.7, 6.6, -29.6}, rot = {0, 0, 0}, color = "#6A6158", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_48", shape = "Block", size = {0.2, 0.4, 2.4}, center = {13.7, 6.6, -28}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_49", shape = "Block", size = {0.2, 0.4, 0.8}, center = {13.7, 6.6, -26.4}, rot = {0, 0, 0}, color = "#6A6158", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_50", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 6.6, -25.8}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_51", shape = "Block", size = {0.2, 0.4, 0.8}, center = {13.7, 6.6, -25.2}, rot = {0, 0, 0}, color = "#6A6158", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_52", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 6.6, -24.6}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_53", shape = "Block", size = {0.2, 0.4, 0.8}, center = {13.7, 6.6, -24}, rot = {0, 0, 0}, color = "#6A6158", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_54", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 6.6, -23.4}, rot = {0, 0, 0}, color = "#8E8882", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_55", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 6.2, -32.6}, rot = {0, 0, 0}, color = "#554D45", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_56", shape = "Block", size = {0.2, 0.4, 0.8}, center = {13.7, 6.2, -32}, rot = {0, 0, 0}, color = "#6A6158", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_57", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 6.2, -31.4}, rot = {0, 0, 0}, color = "#554D45", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_58", shape = "Block", size = {0.2, 0.4, 0.8}, center = {13.7, 6.2, -30.8}, rot = {0, 0, 0}, color = "#6A6158", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_59", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 6.2, -30.2}, rot = {0, 0, 0}, color = "#554D45", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_60", shape = "Block", size = {0.2, 0.4, 0.8}, center = {13.7, 6.2, -29.6}, rot = {0, 0, 0}, color = "#6A6158", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_61", shape = "Block", size = {0.2, 0.4, 2.4}, center = {13.7, 6.2, -28}, rot = {0, 0, 0}, color = "#554D45", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_62", shape = "Block", size = {0.2, 0.4, 0.8}, center = {13.7, 6.2, -26.4}, rot = {0, 0, 0}, color = "#6A6158", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_63", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 6.2, -25.8}, rot = {0, 0, 0}, color = "#554D45", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_64", shape = "Block", size = {0.2, 0.4, 0.8}, center = {13.7, 6.2, -25.2}, rot = {0, 0, 0}, color = "#6A6158", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_65", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 6.2, -24.6}, rot = {0, 0, 0}, color = "#554D45", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_66", shape = "Block", size = {0.2, 0.4, 0.8}, center = {13.7, 6.2, -24}, rot = {0, 0, 0}, color = "#6A6158", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_67", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 6.2, -23.4}, rot = {0, 0, 0}, color = "#554D45", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Px_68", shape = "Block", size = {0.2, 0.4, 9.6}, center = {13.7, 5.8, -28}, rot = {0, 0, 0}, color = "#554D45", material = "Wood", grupo = "Murales", n = 5},
	{name = "Mural_5_Marco", shape = "Block", size = {0.5, 0.5, 10.6}, center = {13.65, 5.35, -28}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Murales", n = 5},
	{name = "Mural_5_Marco_2", shape = "Block", size = {0.5, 6.6, 0.5}, center = {13.65, 8.4, -33.05}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Murales", n = 5},
	{name = "Mural_5_Marco_3", shape = "Block", size = {0.5, 0.5, 10.6}, center = {13.65, 11.45, -28}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Murales", n = 5},
	{name = "Mural_5_Marco_4", shape = "Block", size = {0.5, 6.6, 0.5}, center = {13.65, 8.4, -22.95}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Murales", n = 5},
	{name = "Mural_6_Fondo", shape = "Block", size = {0.2, 5.6, 9.6}, center = {13.9, 8.4, -44}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px", shape = "Block", size = {0.2, 0.4, 9.6}, center = {13.7, 11, -44}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_2", shape = "Block", size = {0.2, 0.4, 9.6}, center = {13.7, 10.6, -44}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_3", shape = "Block", size = {0.2, 0.4, 9.6}, center = {13.7, 10.2, -44}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_4", shape = "Block", size = {0.2, 0.4, 9.6}, center = {13.7, 9.8, -44}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_5", shape = "Block", size = {0.2, 0.4, 8}, center = {13.7, 9.4, -44.8}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_6", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 9.4, -40.6}, rot = {0, 0, 0}, color = "#FFD98A", material = "Neon", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_7", shape = "Block", size = {0.2, 0.4, 1.2}, center = {13.7, 9.4, -39.8}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_8", shape = "Block", size = {0.2, 0.4, 4.8}, center = {13.7, 9, -46.4}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_9", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 9, -43.8}, rot = {0, 0, 0}, color = "#FFD98A", material = "Neon", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_10", shape = "Block", size = {0.2, 0.4, 2.4}, center = {13.7, 9, -42.4}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_11", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 9, -41}, rot = {0, 0, 0}, color = "#FFD98A", material = "Neon", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_12", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 9, -40.6}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_13", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 9, -40.2}, rot = {0, 0, 0}, color = "#FFD98A", material = "Neon", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_14", shape = "Block", size = {0.2, 0.4, 0.8}, center = {13.7, 9, -39.6}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_15", shape = "Block", size = {0.2, 0.4, 1.6}, center = {13.7, 8.6, -48}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_16", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 8.6, -47}, rot = {0, 0, 0}, color = "#FFD98A", material = "Neon", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_17", shape = "Block", size = {0.2, 0.4, 2.4}, center = {13.7, 8.6, -45.6}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_18", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 8.6, -44.2}, rot = {0, 0, 0}, color = "#FFD98A", material = "Neon", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_19", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 8.6, -43.8}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_20", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 8.6, -43.4}, rot = {0, 0, 0}, color = "#FFD98A", material = "Neon", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_21", shape = "Block", size = {0.2, 0.4, 1.6}, center = {13.7, 8.6, -42.4}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_22", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 8.6, -41.4}, rot = {0, 0, 0}, color = "#FFD98A", material = "Neon", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_23", shape = "Block", size = {0.2, 0.4, 1.2}, center = {13.7, 8.6, -40.6}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_24", shape = "Block", size = {0.2, 0.4, 0.8}, center = {13.7, 8.6, -39.6}, rot = {0, 0, 0}, color = "#FFE9A6", material = "Neon", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_25", shape = "Block", size = {0.2, 0.4, 1.2}, center = {13.7, 8.2, -48.2}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_26", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 8.2, -47.4}, rot = {0, 0, 0}, color = "#FFD98A", material = "Neon", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_27", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 8.2, -47}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_28", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 8.2, -46.6}, rot = {0, 0, 0}, color = "#FFD98A", material = "Neon", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_29", shape = "Block", size = {0.2, 0.4, 1.6}, center = {13.7, 8.2, -45.6}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_30", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 8.2, -44.6}, rot = {0, 0, 0}, color = "#FFD98A", material = "Neon", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_31", shape = "Block", size = {0.2, 0.4, 1.2}, center = {13.7, 8.2, -43.8}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_32", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 8.2, -43}, rot = {0, 0, 0}, color = "#FFD98A", material = "Neon", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_33", shape = "Block", size = {0.2, 0.4, 1.2}, center = {13.7, 8.2, -42.2}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_34", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 8.2, -41.4}, rot = {0, 0, 0}, color = "#FFD98A", material = "Neon", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_35", shape = "Block", size = {0.2, 0.4, 1.2}, center = {13.7, 8.2, -40.6}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_36", shape = "Block", size = {0.2, 0.4, 0.8}, center = {13.7, 8.2, -39.6}, rot = {0, 0, 0}, color = "#FFE9A6", material = "Neon", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_37", shape = "Block", size = {0.2, 0.4, 0.8}, center = {13.7, 7.8, -48.4}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_38", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 7.8, -47.8}, rot = {0, 0, 0}, color = "#FFD98A", material = "Neon", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_39", shape = "Block", size = {0.2, 0.4, 1.2}, center = {13.7, 7.8, -47}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_40", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 7.8, -46.2}, rot = {0, 0, 0}, color = "#FFD98A", material = "Neon", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_41", shape = "Block", size = {0.2, 0.4, 1.2}, center = {13.7, 7.8, -45.4}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_42", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 7.8, -44.6}, rot = {0, 0, 0}, color = "#FFD98A", material = "Neon", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_43", shape = "Block", size = {0.2, 0.4, 1.6}, center = {13.7, 7.8, -43.6}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_44", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 7.8, -42.6}, rot = {0, 0, 0}, color = "#FFD98A", material = "Neon", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_45", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 7.8, -42.2}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_46", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 7.8, -41.8}, rot = {0, 0, 0}, color = "#FFD98A", material = "Neon", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_47", shape = "Block", size = {0.2, 0.4, 2.4}, center = {13.7, 7.8, -40.4}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_48", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 7.4, -48.6}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_49", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 7.4, -48.2}, rot = {0, 0, 0}, color = "#FFD98A", material = "Neon", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_50", shape = "Block", size = {0.2, 0.4, 2}, center = {13.7, 7.4, -47}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_51", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 7.4, -45.8}, rot = {0, 0, 0}, color = "#FFD98A", material = "Neon", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_52", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 7.4, -45.4}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_53", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 7.4, -45}, rot = {0, 0, 0}, color = "#FFD98A", material = "Neon", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_54", shape = "Block", size = {0.2, 0.4, 2.4}, center = {13.7, 7.4, -43.6}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_55", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 7.4, -42.2}, rot = {0, 0, 0}, color = "#FFD98A", material = "Neon", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_56", shape = "Block", size = {0.2, 0.4, 2.8}, center = {13.7, 7.4, -40.6}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_57", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 7, -48.6}, rot = {0, 0, 0}, color = "#FFD98A", material = "Neon", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_58", shape = "Block", size = {0.2, 0.4, 2.8}, center = {13.7, 7, -47}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_59", shape = "Block", size = {0.2, 0.4, 0.4}, center = {13.7, 7, -45.4}, rot = {0, 0, 0}, color = "#FFD98A", material = "Neon", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_60", shape = "Block", size = {0.2, 0.4, 6}, center = {13.7, 7, -42.2}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_61", shape = "Block", size = {0.2, 0.4, 9.6}, center = {13.7, 6.6, -44}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_62", shape = "Block", size = {0.2, 0.4, 9.6}, center = {13.7, 6.2, -44}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Px_63", shape = "Block", size = {0.2, 0.4, 9.6}, center = {13.7, 5.8, -44}, rot = {0, 0, 0}, color = "#1F1A18", material = "Wood", grupo = "Murales", n = 6},
	{name = "Mural_6_Marco", shape = "Block", size = {0.5, 0.5, 10.6}, center = {13.65, 5.35, -44}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Murales", n = 6},
	{name = "Mural_6_Marco_2", shape = "Block", size = {0.5, 6.6, 0.5}, center = {13.65, 8.4, -49.05}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Murales", n = 6},
	{name = "Mural_6_Marco_3", shape = "Block", size = {0.5, 0.5, 10.6}, center = {13.65, 11.45, -44}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Murales", n = 6},
	{name = "Mural_6_Marco_4", shape = "Block", size = {0.5, 6.6, 0.5}, center = {13.65, 8.4, -38.95}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Murales", n = 6},
	{name = "Mural_Aura", shape = "Block", size = {0.15, 0.2, 9.6}, center = {-13.2, 11.4, -12}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Murales", flag = "finalb"},
	{name = "Mural_Aura_2", shape = "Block", size = {0.15, 0.2, 9.6}, center = {-13.2, 5.4, -12}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Murales", luz = {tipo = "PointLight", color = "#FFD98A", brillo = 0.8, rango = 12}, flag = "finalb"},
	{name = "Mural_Aura_3", shape = "Block", size = {0.15, 0.2, 9.6}, center = {-13.2, 11.4, -28}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Murales", flag = "finalb"},
	{name = "Mural_Aura_4", shape = "Block", size = {0.15, 0.2, 9.6}, center = {-13.2, 5.4, -28}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Murales", luz = {tipo = "PointLight", color = "#FFD98A", brillo = 0.8, rango = 12}, flag = "finalb"},
	{name = "Mural_Aura_5", shape = "Block", size = {0.15, 0.2, 9.6}, center = {-13.2, 11.4, -44}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Murales", flag = "finalb"},
	{name = "Mural_Aura_6", shape = "Block", size = {0.15, 0.2, 9.6}, center = {-13.2, 5.4, -44}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Murales", luz = {tipo = "PointLight", color = "#FFD98A", brillo = 0.8, rango = 12}, flag = "finalb"},
	{name = "Mural_Aura_7", shape = "Block", size = {0.15, 0.2, 9.6}, center = {13.2, 11.4, -12}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Murales", flag = "finalb"},
	{name = "Mural_Aura_8", shape = "Block", size = {0.15, 0.2, 9.6}, center = {13.2, 5.4, -12}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Murales", luz = {tipo = "PointLight", color = "#FFD98A", brillo = 0.8, rango = 12}, flag = "finalb"},
	{name = "Mural_Aura_9", shape = "Block", size = {0.15, 0.2, 9.6}, center = {13.2, 11.4, -28}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Murales", flag = "finalb"},
	{name = "Mural_Aura_10", shape = "Block", size = {0.15, 0.2, 9.6}, center = {13.2, 5.4, -28}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Murales", luz = {tipo = "PointLight", color = "#FFD98A", brillo = 0.8, rango = 12}, flag = "finalb"},
	{name = "Mural_Aura_11", shape = "Block", size = {0.15, 0.2, 9.6}, center = {13.2, 11.4, -44}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Murales", flag = "finalb"},
	{name = "Mural_Aura_12", shape = "Block", size = {0.15, 0.2, 9.6}, center = {13.2, 5.4, -44}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Murales", luz = {tipo = "PointLight", color = "#FFD98A", brillo = 0.8, rango = 12}, flag = "finalb"},
	{name = "Mural7_Fondo", shape = "Block", size = {20, 7, 0.2}, center = {0, 7.4, -51.9}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px", shape = "Block", size = {1, 0.5, 0.2}, center = {-9.5, 10.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_2", shape = "Block", size = {0.5, 0.5, 0.2}, center = {-8.75, 10.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_3", shape = "Block", size = {1.5, 0.5, 0.2}, center = {-7.75, 10.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_4", shape = "Block", size = {0.5, 0.5, 0.2}, center = {-6.75, 10.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_5", shape = "Block", size = {2, 0.5, 0.2}, center = {-5.5, 10.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_6", shape = "Block", size = {0.5, 0.5, 0.2}, center = {-4.25, 10.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_7", shape = "Block", size = {2, 0.5, 0.2}, center = {-3, 10.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_8", shape = "Block", size = {0.5, 0.5, 0.2}, center = {-1.75, 10.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_9", shape = "Block", size = {1.5, 0.5, 0.2}, center = {-0.75, 10.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_10", shape = "Block", size = {0.5, 0.5, 0.2}, center = {0.25, 10.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_11", shape = "Block", size = {1.5, 0.5, 0.2}, center = {1.25, 10.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_12", shape = "Block", size = {0.5, 0.5, 0.2}, center = {2.25, 10.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_13", shape = "Block", size = {2, 0.5, 0.2}, center = {3.5, 10.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_14", shape = "Block", size = {0.5, 0.5, 0.2}, center = {4.75, 10.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_15", shape = "Block", size = {2, 0.5, 0.2}, center = {6, 10.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_16", shape = "Block", size = {0.5, 0.5, 0.2}, center = {7.25, 10.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_17", shape = "Block", size = {1.5, 0.5, 0.2}, center = {8.25, 10.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_18", shape = "Block", size = {0.5, 0.5, 0.2}, center = {9.25, 10.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_19", shape = "Block", size = {0.5, 0.5, 0.2}, center = {9.75, 10.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_20", shape = "Block", size = {1.5, 0.5, 0.2}, center = {-9.25, 10.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_21", shape = "Block", size = {1, 0.5, 0.2}, center = {-8, 10.15, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_22", shape = "Block", size = {1, 0.5, 0.2}, center = {-7, 10.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_23", shape = "Block", size = {0.5, 0.5, 0.2}, center = {-6.25, 10.15, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_24", shape = "Block", size = {2, 0.5, 0.2}, center = {-5, 10.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_25", shape = "Block", size = {0.5, 0.5, 0.2}, center = {-3.75, 10.15, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_26", shape = "Block", size = {1.5, 0.5, 0.2}, center = {-2.75, 10.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_27", shape = "Block", size = {0.5, 0.5, 0.2}, center = {-1.75, 10.15, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_28", shape = "Block", size = {1.5, 0.5, 0.2}, center = {-0.75, 10.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_29", shape = "Block", size = {0.5, 0.5, 0.2}, center = {0.25, 10.15, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_30", shape = "Block", size = {1.5, 0.5, 0.2}, center = {1.25, 10.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_31", shape = "Block", size = {0.5, 0.5, 0.2}, center = {2.25, 10.15, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_32", shape = "Block", size = {1.5, 0.5, 0.2}, center = {3.25, 10.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_33", shape = "Block", size = {0.5, 0.5, 0.2}, center = {4.25, 10.15, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_34", shape = "Block", size = {2, 0.5, 0.2}, center = {5.5, 10.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_35", shape = "Block", size = {0.5, 0.5, 0.2}, center = {6.75, 10.15, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_36", shape = "Block", size = {1, 0.5, 0.2}, center = {7.5, 10.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_37", shape = "Block", size = {1, 0.5, 0.2}, center = {8.5, 10.15, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_38", shape = "Block", size = {1, 0.5, 0.2}, center = {9.5, 10.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_39", shape = "Block", size = {2.5, 0.5, 0.2}, center = {-8.75, 9.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_40", shape = "Block", size = {0.5, 0.5, 0.2}, center = {-7.25, 9.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_41", shape = "Block", size = {0.5, 0.5, 0.2}, center = {-6.75, 9.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_42", shape = "Block", size = {1.5, 0.5, 0.2}, center = {-5.75, 9.65, -51.7}, rot = {0, 0, 0}, color = "#E7C9A5", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_43", shape = "Block", size = {1, 0.5, 0.2}, center = {-4.5, 9.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_44", shape = "Block", size = {0.5, 0.5, 0.2}, center = {-3.75, 9.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_45", shape = "Block", size = {1, 0.5, 0.2}, center = {-3, 9.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_46", shape = "Block", size = {0.5, 0.5, 0.2}, center = {-2.25, 9.65, -51.7}, rot = {0, 0, 0}, color = "#FFE9A6", material = "Neon", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_47", shape = "Block", size = {0.5, 0.5, 0.2}, center = {-1.75, 9.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_48", shape = "Block", size = {1, 0.5, 0.2}, center = {-1, 9.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_49", shape = "Block", size = {0.5, 0.5, 0.2}, center = {-0.25, 9.65, -51.7}, rot = {0, 0, 0}, color = "#FFE9A6", material = "Neon", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_50", shape = "Block", size = {0.5, 0.5, 0.2}, center = {0.25, 9.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_51", shape = "Block", size = {1, 0.5, 0.2}, center = {1, 9.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_52", shape = "Block", size = {0.5, 0.5, 0.2}, center = {1.75, 9.65, -51.7}, rot = {0, 0, 0}, color = "#FFE9A6", material = "Neon", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_53", shape = "Block", size = {0.5, 0.5, 0.2}, center = {2.25, 9.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_54", shape = "Block", size = {1.5, 0.5, 0.2}, center = {3.25, 9.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_55", shape = "Block", size = {0.5, 0.5, 0.2}, center = {4.25, 9.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_56", shape = "Block", size = {1.5, 0.5, 0.2}, center = {5.25, 9.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_57", shape = "Block", size = {0.5, 0.5, 0.2}, center = {6.25, 9.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_58", shape = "Block", size = {1, 0.5, 0.2}, center = {7, 9.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_59", shape = "Block", size = {0.5, 0.5, 0.2}, center = {7.75, 9.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_60", shape = "Block", size = {2, 0.5, 0.2}, center = {9, 9.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_61", shape = "Block", size = {3, 0.5, 0.2}, center = {-8.5, 9.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_62", shape = "Block", size = {0.5, 0.5, 0.2}, center = {-6.75, 9.15, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_63", shape = "Block", size = {1.5, 0.5, 0.2}, center = {-5.75, 9.15, -51.7}, rot = {0, 0, 0}, color = "#E7C9A5", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_64", shape = "Block", size = {1.5, 0.5, 0.2}, center = {-4.25, 9.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_65", shape = "Block", size = {0.5, 0.5, 0.2}, center = {-3.25, 9.15, -51.7}, rot = {0, 0, 0}, color = "#FFE9A6", material = "Neon", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_66", shape = "Block", size = {1.5, 0.5, 0.2}, center = {-2.25, 9.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_67", shape = "Block", size = {0.5, 0.5, 0.2}, center = {-1.25, 9.15, -51.7}, rot = {0, 0, 0}, color = "#FFE9A6", material = "Neon", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_68", shape = "Block", size = {1, 0.5, 0.2}, center = {-0.5, 9.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_69", shape = "Block", size = {0.5, 0.5, 0.2}, center = {0.25, 9.15, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_70", shape = "Block", size = {0.5, 0.5, 0.2}, center = {0.75, 9.15, -51.7}, rot = {0, 0, 0}, color = "#FFE9A6", material = "Neon", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_71", shape = "Block", size = {0.5, 0.5, 0.2}, center = {1.25, 9.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_72", shape = "Block", size = {0.5, 0.5, 0.2}, center = {1.75, 9.15, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_73", shape = "Block", size = {0.5, 0.5, 0.2}, center = {2.25, 9.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_74", shape = "Block", size = {0.5, 0.5, 0.2}, center = {2.75, 9.15, -51.7}, rot = {0, 0, 0}, color = "#FFE9A6", material = "Neon", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_75", shape = "Block", size = {0.5, 0.5, 0.2}, center = {3.25, 9.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_76", shape = "Block", size = {0.5, 0.5, 0.2}, center = {3.75, 9.15, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_77", shape = "Block", size = {1.5, 0.5, 0.2}, center = {4.75, 9.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_78", shape = "Block", size = {0.5, 0.5, 0.2}, center = {5.75, 9.15, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_79", shape = "Block", size = {0.5, 0.5, 0.2}, center = {6.25, 9.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_80", shape = "Block", size = {2, 0.5, 0.2}, center = {7.5, 9.15, -51.7}, rot = {0, 0, 0}, color = "#E2B84A", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_81", shape = "Block", size = {1.5, 0.5, 0.2}, center = {9.25, 9.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_82", shape = "Block", size = {3.5, 0.5, 0.2}, center = {-8.25, 8.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_83", shape = "Block", size = {1.5, 0.5, 0.2}, center = {-5.75, 8.65, -51.7}, rot = {0, 0, 0}, color = "#E7C9A5", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_84", shape = "Block", size = {0.5, 0.5, 0.2}, center = {-4.75, 8.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_85", shape = "Block", size = {1.5, 0.5, 0.2}, center = {-3.75, 8.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_86", shape = "Block", size = {0.5, 0.5, 0.2}, center = {-2.75, 8.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_87", shape = "Block", size = {1, 0.5, 0.2}, center = {-2, 8.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_88", shape = "Block", size = {0.5, 0.5, 0.2}, center = {-1.25, 8.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_89", shape = "Block", size = {1, 0.5, 0.2}, center = {-0.5, 8.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_90", shape = "Block", size = {0.5, 0.5, 0.2}, center = {0.25, 8.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_91", shape = "Block", size = {1, 0.5, 0.2}, center = {1, 8.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_92", shape = "Block", size = {0.5, 0.5, 0.2}, center = {1.75, 8.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_93", shape = "Block", size = {1, 0.5, 0.2}, center = {2.5, 8.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_94", shape = "Block", size = {0.5, 0.5, 0.2}, center = {3.25, 8.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_95", shape = "Block", size = {1.5, 0.5, 0.2}, center = {4.25, 8.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_96", shape = "Block", size = {0.5, 0.5, 0.2}, center = {5.25, 8.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_97", shape = "Block", size = {0.5, 0.5, 0.2}, center = {5.75, 8.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_98", shape = "Block", size = {0.5, 0.5, 0.2}, center = {6.25, 8.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_99", shape = "Block", size = {2, 0.5, 0.2}, center = {7.5, 8.65, -51.7}, rot = {0, 0, 0}, color = "#E2B84A", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_100", shape = "Block", size = {1.5, 0.5, 0.2}, center = {9.25, 8.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_101", shape = "Block", size = {3, 0.5, 0.2}, center = {-8.5, 8.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_102", shape = "Block", size = {2.5, 0.5, 0.2}, center = {-5.75, 8.15, -51.7}, rot = {0, 0, 0}, color = "#3A2A44", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_103", shape = "Block", size = {0.5, 0.5, 0.2}, center = {-4.25, 8.15, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_104", shape = "Block", size = {1, 0.5, 0.2}, center = {-3.5, 8.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_105", shape = "Block", size = {0.5, 0.5, 0.2}, center = {-2.75, 8.15, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_106", shape = "Block", size = {1, 0.5, 0.2}, center = {-2, 8.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_107", shape = "Block", size = {0.5, 0.5, 0.2}, center = {-1.25, 8.15, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_108", shape = "Block", size = {1, 0.5, 0.2}, center = {-0.5, 8.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_109", shape = "Block", size = {0.5, 0.5, 0.2}, center = {0.25, 8.15, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_110", shape = "Block", size = {1, 0.5, 0.2}, center = {1, 8.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_111", shape = "Block", size = {0.5, 0.5, 0.2}, center = {1.75, 8.15, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_112", shape = "Block", size = {1, 0.5, 0.2}, center = {2.5, 8.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_113", shape = "Block", size = {0.5, 0.5, 0.2}, center = {3.25, 8.15, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_114", shape = "Block", size = {1, 0.5, 0.2}, center = {4, 8.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_115", shape = "Block", size = {0.5, 0.5, 0.2}, center = {4.75, 8.15, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_116", shape = "Block", size = {0.5, 0.5, 0.2}, center = {5.25, 8.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_117", shape = "Block", size = {0.5, 0.5, 0.2}, center = {5.75, 8.15, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_118", shape = "Block", size = {0.5, 0.5, 0.2}, center = {6.25, 8.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_119", shape = "Block", size = {2, 0.5, 0.2}, center = {7.5, 8.15, -51.7}, rot = {0, 0, 0}, color = "#E2B84A", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_120", shape = "Block", size = {1.5, 0.5, 0.2}, center = {9.25, 8.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_121", shape = "Block", size = {3, 0.5, 0.2}, center = {-8.5, 7.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_122", shape = "Block", size = {2, 0.5, 0.2}, center = {-6, 7.65, -51.7}, rot = {0, 0, 0}, color = "#3A2A44", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_123", shape = "Block", size = {8.5, 0.5, 0.2}, center = {-0.75, 7.65, -51.7}, rot = {0, 0, 0}, color = "#FFD98A", material = "Neon", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_124", shape = "Block", size = {1.5, 0.5, 0.2}, center = {4.25, 7.65, -51.7}, rot = {0, 0, 0}, color = "#E7C9A5", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_125", shape = "Block", size = {0.5, 0.5, 0.2}, center = {5.25, 7.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_126", shape = "Block", size = {1, 0.5, 0.2}, center = {6, 7.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_127", shape = "Block", size = {2, 0.5, 0.2}, center = {7.5, 7.65, -51.7}, rot = {0, 0, 0}, color = "#B48F55", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_128", shape = "Block", size = {1.5, 0.5, 0.2}, center = {9.25, 7.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_129", shape = "Block", size = {3, 0.5, 0.2}, center = {-8.5, 7.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_130", shape = "Block", size = {2, 0.5, 0.2}, center = {-6, 7.15, -51.7}, rot = {0, 0, 0}, color = "#3A2A44", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_131", shape = "Block", size = {8.5, 0.5, 0.2}, center = {-0.75, 7.15, -51.7}, rot = {0, 0, 0}, color = "#FFD98A", material = "Neon", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_132", shape = "Block", size = {1.5, 0.5, 0.2}, center = {4.25, 7.15, -51.7}, rot = {0, 0, 0}, color = "#E7C9A5", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_133", shape = "Block", size = {1.5, 0.5, 0.2}, center = {5.75, 7.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_134", shape = "Block", size = {2, 0.5, 0.2}, center = {7.5, 7.15, -51.7}, rot = {0, 0, 0}, color = "#B48F55", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_135", shape = "Block", size = {1.5, 0.5, 0.2}, center = {9.25, 7.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_136", shape = "Block", size = {3, 0.5, 0.2}, center = {-8.5, 6.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_137", shape = "Block", size = {2.5, 0.5, 0.2}, center = {-5.75, 6.65, -51.7}, rot = {0, 0, 0}, color = "#3A2A44", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_138", shape = "Block", size = {1, 0.5, 0.2}, center = {-4, 6.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_139", shape = "Block", size = {0.5, 0.5, 0.2}, center = {-3.25, 6.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_140", shape = "Block", size = {0.5, 0.5, 0.2}, center = {-2.75, 6.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_141", shape = "Block", size = {0.5, 0.5, 0.2}, center = {-2.25, 6.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_142", shape = "Block", size = {0.5, 0.5, 0.2}, center = {-1.75, 6.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_143", shape = "Block", size = {1, 0.5, 0.2}, center = {-1, 6.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_144", shape = "Block", size = {0.5, 0.5, 0.2}, center = {-0.25, 6.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_145", shape = "Block", size = {0.5, 0.5, 0.2}, center = {0.25, 6.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_146", shape = "Block", size = {0.5, 0.5, 0.2}, center = {0.75, 6.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_147", shape = "Block", size = {1, 0.5, 0.2}, center = {1.5, 6.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_148", shape = "Block", size = {0.5, 0.5, 0.2}, center = {2.25, 6.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_149", shape = "Block", size = {0.5, 0.5, 0.2}, center = {2.75, 6.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_150", shape = "Block", size = {0.5, 0.5, 0.2}, center = {3.25, 6.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_151", shape = "Block", size = {1.5, 0.5, 0.2}, center = {4.25, 6.65, -51.7}, rot = {0, 0, 0}, color = "#C86F3C", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_152", shape = "Block", size = {1.5, 0.5, 0.2}, center = {5.75, 6.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_153", shape = "Block", size = {2, 0.5, 0.2}, center = {7.5, 6.65, -51.7}, rot = {0, 0, 0}, color = "#B48F55", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_154", shape = "Block", size = {1.5, 0.5, 0.2}, center = {9.25, 6.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_155", shape = "Block", size = {3, 0.5, 0.2}, center = {-8.5, 6.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_156", shape = "Block", size = {2.5, 0.5, 0.2}, center = {-5.75, 6.15, -51.7}, rot = {0, 0, 0}, color = "#3A2A44", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_157", shape = "Block", size = {1.5, 0.5, 0.2}, center = {-3.75, 6.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_158", shape = "Block", size = {2, 0.5, 0.2}, center = {-2, 6.15, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_159", shape = "Block", size = {0.5, 0.5, 0.2}, center = {-0.75, 6.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_160", shape = "Block", size = {1.5, 0.5, 0.2}, center = {0.25, 6.15, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_161", shape = "Block", size = {0.5, 0.5, 0.2}, center = {1.25, 6.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_162", shape = "Block", size = {2, 0.5, 0.2}, center = {2.5, 6.15, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_163", shape = "Block", size = {1.5, 0.5, 0.2}, center = {4.25, 6.15, -51.7}, rot = {0, 0, 0}, color = "#2E4E6B", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_164", shape = "Block", size = {1.5, 0.5, 0.2}, center = {5.75, 6.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_165", shape = "Block", size = {2, 0.5, 0.2}, center = {7.5, 6.15, -51.7}, rot = {0, 0, 0}, color = "#B48F55", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_166", shape = "Block", size = {1.5, 0.5, 0.2}, center = {9.25, 6.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_167", shape = "Block", size = {3, 0.5, 0.2}, center = {-8.5, 5.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_168", shape = "Block", size = {2.5, 0.5, 0.2}, center = {-5.75, 5.65, -51.7}, rot = {0, 0, 0}, color = "#3A2A44", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_169", shape = "Block", size = {2.5, 0.5, 0.2}, center = {-3.25, 5.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_170", shape = "Block", size = {4.5, 0.5, 0.2}, center = {0.25, 5.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_171", shape = "Block", size = {1, 0.5, 0.2}, center = {3, 5.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_172", shape = "Block", size = {1.5, 0.5, 0.2}, center = {4.25, 5.65, -51.7}, rot = {0, 0, 0}, color = "#2E4E6B", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_173", shape = "Block", size = {1.5, 0.5, 0.2}, center = {5.75, 5.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_174", shape = "Block", size = {2, 0.5, 0.2}, center = {7.5, 5.65, -51.7}, rot = {0, 0, 0}, color = "#B48F55", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_175", shape = "Block", size = {1.5, 0.5, 0.2}, center = {9.25, 5.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_176", shape = "Block", size = {3, 0.5, 0.2}, center = {-8.5, 5.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_177", shape = "Block", size = {2.5, 0.5, 0.2}, center = {-5.75, 5.15, -51.7}, rot = {0, 0, 0}, color = "#3A2A44", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_178", shape = "Block", size = {3, 0.5, 0.2}, center = {-3, 5.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_179", shape = "Block", size = {3.5, 0.5, 0.2}, center = {0.25, 5.15, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_180", shape = "Block", size = {1.5, 0.5, 0.2}, center = {2.75, 5.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_181", shape = "Block", size = {1.5, 0.5, 0.2}, center = {4.25, 5.15, -51.7}, rot = {0, 0, 0}, color = "#2E4E6B", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_182", shape = "Block", size = {1.5, 0.5, 0.2}, center = {5.75, 5.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_183", shape = "Block", size = {2, 0.5, 0.2}, center = {7.5, 5.15, -51.7}, rot = {0, 0, 0}, color = "#B48F55", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_184", shape = "Block", size = {1.5, 0.5, 0.2}, center = {9.25, 5.15, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_185", shape = "Block", size = {3, 0.5, 0.2}, center = {-8.5, 4.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_186", shape = "Block", size = {2.5, 0.5, 0.2}, center = {-5.75, 4.65, -51.7}, rot = {0, 0, 0}, color = "#3A2A44", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_187", shape = "Block", size = {3.5, 0.5, 0.2}, center = {-2.75, 4.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_188", shape = "Block", size = {2.5, 0.5, 0.2}, center = {0.25, 4.65, -51.7}, rot = {0, 0, 0}, color = "#3A2F28", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_189", shape = "Block", size = {2, 0.5, 0.2}, center = {2.5, 4.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_190", shape = "Block", size = {1.5, 0.5, 0.2}, center = {4.25, 4.65, -51.7}, rot = {0, 0, 0}, color = "#2E4E6B", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_191", shape = "Block", size = {1.5, 0.5, 0.2}, center = {5.75, 4.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_192", shape = "Block", size = {2, 0.5, 0.2}, center = {7.5, 4.65, -51.7}, rot = {0, 0, 0}, color = "#B48F55", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_193", shape = "Block", size = {1.5, 0.5, 0.2}, center = {9.25, 4.65, -51.7}, rot = {0, 0, 0}, color = "#2D2622", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Px_194", shape = "Block", size = {20, 0.5, 0.2}, center = {0, 4.15, -51.7}, rot = {0, 0, 0}, color = "#554D45", material = "Wood", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Marco", shape = "Block", size = {21, 0.5, 0.5}, center = {0, 3.65, -51.65}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Marco_2", shape = "Block", size = {0.5, 7, 0.5}, center = {-10.25, 7.4, -51.65}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Marco_3", shape = "Block", size = {21, 0.5, 0.5}, center = {0, 11.15, -51.65}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Marco_4", shape = "Block", size = {0.5, 7, 0.5}, center = {10.25, 7.4, -51.65}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Mural7", flag = "finalb"},
	{name = "Mural7_Lienzo", shape = "Block", size = {21, 8, 0.5}, center = {0, 7.4, -51.6}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Mural7", sinflag = "finalb"},
	{name = "Mural7_Pliegue", shape = "Block", size = {0.5, 8, 0.25}, center = {-9, 7.4, -51.2}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Mural7", sinflag = "finalb"},
	{name = "Mural7_Pliegue_2", shape = "Block", size = {0.5, 8, 0.25}, center = {-6.6, 7.4, -51.2}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Mural7", sinflag = "finalb"},
	{name = "Mural7_Pliegue_3", shape = "Block", size = {0.5, 8, 0.25}, center = {-4.2, 7.4, -51.2}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Mural7", sinflag = "finalb"},
	{name = "Mural7_Pliegue_4", shape = "Block", size = {0.5, 8, 0.25}, center = {-1.8, 7.4, -51.2}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Mural7", sinflag = "finalb"},
	{name = "Mural7_Pliegue_5", shape = "Block", size = {0.5, 8, 0.25}, center = {0.6, 7.4, -51.2}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Mural7", sinflag = "finalb"},
	{name = "Mural7_Pliegue_6", shape = "Block", size = {0.5, 8, 0.25}, center = {3, 7.4, -51.2}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Mural7", sinflag = "finalb"},
	{name = "Mural7_Pliegue_7", shape = "Block", size = {0.5, 8, 0.25}, center = {5.4, 7.4, -51.2}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Mural7", sinflag = "finalb"},
	{name = "Mural7_Pliegue_8", shape = "Block", size = {0.5, 8, 0.25}, center = {7.8, 7.4, -51.2}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Mural7", sinflag = "finalb"},
	{name = "Mural7_Pliegue_9", shape = "Block", size = {0.5, 8, 0.25}, center = {10.2, 7.4, -51.2}, rot = {0, 0, 0}, color = "#57524C", material = "Fabric", grupo = "Mural7", sinflag = "finalb"},
	{name = "Atril_Base", shape = "Cylinder", size = {0.3, 1.8, 1.8}, center = {-7, 0.15, -8.5}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Atriles"},
	{name = "Atril_Fuste", shape = "Cylinder", size = {3, 0.6, 0.6}, center = {-7, 1.8, -8.5}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Atriles"},
	{name = "Atril_Tablero", shape = "Block", size = {2.4, 0.2, 1.6}, center = {-7, 3.55, -8.5}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Atriles"},
	{name = "Atril_Inclinado", shape = "Block", size = {2.4, 0.2, 1.6}, center = {-7, 3.7, -8.5}, rot = {-18, 0, 0}, color = "#674630", material = "Wood", grupo = "Atriles"},
	{name = "Atril_Pagina", shape = "Block", size = {2, 0.08, 1.4}, center = {-7, 3.84, -8.5}, rot = {-18, 0, 0}, color = "#2D2622", material = "Fabric", grupo = "Atriles", luz = {tipo = "PointLight", color = "#FFD98A", brillo = 0.7, rango = 9, desde = 1}, n = 1, lista = "paginas", est = {c = {"#2D2622", "#E3D3B0"}, m = {"Fabric", "Neon"}}},
	{name = "Atril_Renglon", shape = "Block", size = {1.6, 0.05, 0.06}, center = {-7, 3.9, -8.8}, rot = {-18, 0, 0}, color = "#1F1A18", material = "Fabric", grupo = "Atriles", n = 1, desde = 1, lista = "paginas"},
	{name = "Atril_Renglon_2", shape = "Block", size = {1.3, 0.05, 0.06}, center = {-7, 3.9, -8.5}, rot = {-18, 0, 0}, color = "#1F1A18", material = "Fabric", grupo = "Atriles", n = 1, desde = 1, lista = "paginas"},
	{name = "Atril_Renglon_3", shape = "Block", size = {1.6, 0.05, 0.06}, center = {-7, 3.9, -8.2}, rot = {-18, 0, 0}, color = "#1F1A18", material = "Fabric", grupo = "Atriles", n = 1, desde = 1, lista = "paginas"},
	{name = "Atril_Numero", shape = "Block", size = {0.5, 0.35, 0.12}, center = {-5.5, 0.3, -8.5}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Atriles"},
	{name = "Atril_Base_2", shape = "Cylinder", size = {0.3, 1.8, 1.8}, center = {-7, 0.15, -15}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Atriles"},
	{name = "Atril_Fuste_2", shape = "Cylinder", size = {3, 0.6, 0.6}, center = {-7, 1.8, -15}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Atriles"},
	{name = "Atril_Tablero_2", shape = "Block", size = {2.4, 0.2, 1.6}, center = {-7, 3.55, -15}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Atriles"},
	{name = "Atril_Inclinado_2", shape = "Block", size = {2.4, 0.2, 1.6}, center = {-7, 3.7, -15}, rot = {-18, 0, 0}, color = "#674630", material = "Wood", grupo = "Atriles"},
	{name = "Atril_Pagina_2", shape = "Block", size = {2, 0.08, 1.4}, center = {-7, 3.84, -15}, rot = {-18, 0, 0}, color = "#2D2622", material = "Fabric", grupo = "Atriles", luz = {tipo = "PointLight", color = "#FFD98A", brillo = 0.7, rango = 9, desde = 1}, n = 2, lista = "paginas", est = {c = {"#2D2622", "#E3D3B0"}, m = {"Fabric", "Neon"}}},
	{name = "Atril_Renglon_4", shape = "Block", size = {1.6, 0.05, 0.06}, center = {-7, 3.9, -15.3}, rot = {-18, 0, 0}, color = "#1F1A18", material = "Fabric", grupo = "Atriles", n = 2, desde = 1, lista = "paginas"},
	{name = "Atril_Renglon_5", shape = "Block", size = {1.3, 0.05, 0.06}, center = {-7, 3.9, -15}, rot = {-18, 0, 0}, color = "#1F1A18", material = "Fabric", grupo = "Atriles", n = 2, desde = 1, lista = "paginas"},
	{name = "Atril_Renglon_6", shape = "Block", size = {1.6, 0.05, 0.06}, center = {-7, 3.9, -14.7}, rot = {-18, 0, 0}, color = "#1F1A18", material = "Fabric", grupo = "Atriles", n = 2, desde = 1, lista = "paginas"},
	{name = "Atril_Numero_2", shape = "Block", size = {0.5, 0.35, 0.12}, center = {-5.5, 0.3, -15}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Atriles"},
	{name = "Atril_Base_3", shape = "Cylinder", size = {0.3, 1.8, 1.8}, center = {-7, 0.15, -21.5}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Atriles"},
	{name = "Atril_Fuste_3", shape = "Cylinder", size = {3, 0.6, 0.6}, center = {-7, 1.8, -21.5}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Atriles"},
	{name = "Atril_Tablero_3", shape = "Block", size = {2.4, 0.2, 1.6}, center = {-7, 3.55, -21.5}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Atriles"},
	{name = "Atril_Inclinado_3", shape = "Block", size = {2.4, 0.2, 1.6}, center = {-7, 3.7, -21.5}, rot = {-18, 0, 0}, color = "#674630", material = "Wood", grupo = "Atriles"},
	{name = "Atril_Pagina_3", shape = "Block", size = {2, 0.08, 1.4}, center = {-7, 3.84, -21.5}, rot = {-18, 0, 0}, color = "#2D2622", material = "Fabric", grupo = "Atriles", luz = {tipo = "PointLight", color = "#FFD98A", brillo = 0.7, rango = 9, desde = 1}, n = 3, lista = "paginas", est = {c = {"#2D2622", "#E3D3B0"}, m = {"Fabric", "Neon"}}},
	{name = "Atril_Renglon_7", shape = "Block", size = {1.6, 0.05, 0.06}, center = {-7, 3.9, -21.8}, rot = {-18, 0, 0}, color = "#1F1A18", material = "Fabric", grupo = "Atriles", n = 3, desde = 1, lista = "paginas"},
	{name = "Atril_Renglon_8", shape = "Block", size = {1.3, 0.05, 0.06}, center = {-7, 3.9, -21.5}, rot = {-18, 0, 0}, color = "#1F1A18", material = "Fabric", grupo = "Atriles", n = 3, desde = 1, lista = "paginas"},
	{name = "Atril_Renglon_9", shape = "Block", size = {1.6, 0.05, 0.06}, center = {-7, 3.9, -21.2}, rot = {-18, 0, 0}, color = "#1F1A18", material = "Fabric", grupo = "Atriles", n = 3, desde = 1, lista = "paginas"},
	{name = "Atril_Numero_3", shape = "Block", size = {0.5, 0.35, 0.12}, center = {-5.5, 0.3, -21.5}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Atriles"},
	{name = "Atril_Base_4", shape = "Cylinder", size = {0.3, 1.8, 1.8}, center = {-7, 0.15, -28}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Atriles"},
	{name = "Atril_Fuste_4", shape = "Cylinder", size = {3, 0.6, 0.6}, center = {-7, 1.8, -28}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Atriles"},
	{name = "Atril_Tablero_4", shape = "Block", size = {2.4, 0.2, 1.6}, center = {-7, 3.55, -28}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Atriles"},
	{name = "Atril_Inclinado_4", shape = "Block", size = {2.4, 0.2, 1.6}, center = {-7, 3.7, -28}, rot = {-18, 0, 0}, color = "#674630", material = "Wood", grupo = "Atriles"},
	{name = "Atril_Pagina_4", shape = "Block", size = {2, 0.08, 1.4}, center = {-7, 3.84, -28}, rot = {-18, 0, 0}, color = "#2D2622", material = "Fabric", grupo = "Atriles", luz = {tipo = "PointLight", color = "#FFD98A", brillo = 0.7, rango = 9, desde = 1}, n = 4, lista = "paginas", est = {c = {"#2D2622", "#E3D3B0"}, m = {"Fabric", "Neon"}}},
	{name = "Atril_Renglon_10", shape = "Block", size = {1.6, 0.05, 0.06}, center = {-7, 3.9, -28.3}, rot = {-18, 0, 0}, color = "#1F1A18", material = "Fabric", grupo = "Atriles", n = 4, desde = 1, lista = "paginas"},
	{name = "Atril_Renglon_11", shape = "Block", size = {1.3, 0.05, 0.06}, center = {-7, 3.9, -28}, rot = {-18, 0, 0}, color = "#1F1A18", material = "Fabric", grupo = "Atriles", n = 4, desde = 1, lista = "paginas"},
	{name = "Atril_Renglon_12", shape = "Block", size = {1.6, 0.05, 0.06}, center = {-7, 3.9, -27.7}, rot = {-18, 0, 0}, color = "#1F1A18", material = "Fabric", grupo = "Atriles", n = 4, desde = 1, lista = "paginas"},
	{name = "Atril_Numero_4", shape = "Block", size = {0.5, 0.35, 0.12}, center = {-5.5, 0.3, -28}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Atriles"},
	{name = "Atril_Base_5", shape = "Cylinder", size = {0.3, 1.8, 1.8}, center = {-7, 0.15, -34.5}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Atriles"},
	{name = "Atril_Fuste_5", shape = "Cylinder", size = {3, 0.6, 0.6}, center = {-7, 1.8, -34.5}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Atriles"},
	{name = "Atril_Tablero_5", shape = "Block", size = {2.4, 0.2, 1.6}, center = {-7, 3.55, -34.5}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Atriles"},
	{name = "Atril_Inclinado_5", shape = "Block", size = {2.4, 0.2, 1.6}, center = {-7, 3.7, -34.5}, rot = {-18, 0, 0}, color = "#674630", material = "Wood", grupo = "Atriles"},
	{name = "Atril_Pagina_5", shape = "Block", size = {2, 0.08, 1.4}, center = {-7, 3.84, -34.5}, rot = {-18, 0, 0}, color = "#2D2622", material = "Fabric", grupo = "Atriles", luz = {tipo = "PointLight", color = "#FFD98A", brillo = 0.7, rango = 9, desde = 1}, n = 5, lista = "paginas", est = {c = {"#2D2622", "#E3D3B0"}, m = {"Fabric", "Neon"}}},
	{name = "Atril_Renglon_13", shape = "Block", size = {1.6, 0.05, 0.06}, center = {-7, 3.9, -34.8}, rot = {-18, 0, 0}, color = "#1F1A18", material = "Fabric", grupo = "Atriles", n = 5, desde = 1, lista = "paginas"},
	{name = "Atril_Renglon_14", shape = "Block", size = {1.3, 0.05, 0.06}, center = {-7, 3.9, -34.5}, rot = {-18, 0, 0}, color = "#1F1A18", material = "Fabric", grupo = "Atriles", n = 5, desde = 1, lista = "paginas"},
	{name = "Atril_Renglon_15", shape = "Block", size = {1.6, 0.05, 0.06}, center = {-7, 3.9, -34.2}, rot = {-18, 0, 0}, color = "#1F1A18", material = "Fabric", grupo = "Atriles", n = 5, desde = 1, lista = "paginas"},
	{name = "Atril_Numero_5", shape = "Block", size = {0.5, 0.35, 0.12}, center = {-5.5, 0.3, -34.5}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Atriles"},
	{name = "Atril_Base_6", shape = "Cylinder", size = {0.3, 1.8, 1.8}, center = {7, 0.15, -8.5}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Atriles"},
	{name = "Atril_Fuste_6", shape = "Cylinder", size = {3, 0.6, 0.6}, center = {7, 1.8, -8.5}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Atriles"},
	{name = "Atril_Tablero_6", shape = "Block", size = {2.4, 0.2, 1.6}, center = {7, 3.55, -8.5}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Atriles"},
	{name = "Atril_Inclinado_6", shape = "Block", size = {2.4, 0.2, 1.6}, center = {7, 3.7, -8.5}, rot = {-18, 0, 0}, color = "#674630", material = "Wood", grupo = "Atriles"},
	{name = "Atril_Pagina_6", shape = "Block", size = {2, 0.08, 1.4}, center = {7, 3.84, -8.5}, rot = {-18, 0, 0}, color = "#2D2622", material = "Fabric", grupo = "Atriles", luz = {tipo = "PointLight", color = "#FFD98A", brillo = 0.7, rango = 9, desde = 1}, n = 6, lista = "paginas", est = {c = {"#2D2622", "#E3D3B0"}, m = {"Fabric", "Neon"}}},
	{name = "Atril_Renglon_16", shape = "Block", size = {1.6, 0.05, 0.06}, center = {7, 3.9, -8.8}, rot = {-18, 0, 0}, color = "#1F1A18", material = "Fabric", grupo = "Atriles", n = 6, desde = 1, lista = "paginas"},
	{name = "Atril_Renglon_17", shape = "Block", size = {1.3, 0.05, 0.06}, center = {7, 3.9, -8.5}, rot = {-18, 0, 0}, color = "#1F1A18", material = "Fabric", grupo = "Atriles", n = 6, desde = 1, lista = "paginas"},
	{name = "Atril_Renglon_18", shape = "Block", size = {1.6, 0.05, 0.06}, center = {7, 3.9, -8.2}, rot = {-18, 0, 0}, color = "#1F1A18", material = "Fabric", grupo = "Atriles", n = 6, desde = 1, lista = "paginas"},
	{name = "Atril_Numero_6", shape = "Block", size = {0.5, 0.35, 0.12}, center = {5.5, 0.3, -8.5}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Atriles"},
	{name = "Atril_Base_7", shape = "Cylinder", size = {0.3, 1.8, 1.8}, center = {7, 0.15, -15}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Atriles"},
	{name = "Atril_Fuste_7", shape = "Cylinder", size = {3, 0.6, 0.6}, center = {7, 1.8, -15}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Atriles"},
	{name = "Atril_Tablero_7", shape = "Block", size = {2.4, 0.2, 1.6}, center = {7, 3.55, -15}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Atriles"},
	{name = "Atril_Inclinado_7", shape = "Block", size = {2.4, 0.2, 1.6}, center = {7, 3.7, -15}, rot = {-18, 0, 0}, color = "#674630", material = "Wood", grupo = "Atriles"},
	{name = "Atril_Pagina_7", shape = "Block", size = {2, 0.08, 1.4}, center = {7, 3.84, -15}, rot = {-18, 0, 0}, color = "#2D2622", material = "Fabric", grupo = "Atriles", luz = {tipo = "PointLight", color = "#FFD98A", brillo = 0.7, rango = 9, desde = 1}, n = 7, lista = "paginas", est = {c = {"#2D2622", "#E3D3B0"}, m = {"Fabric", "Neon"}}},
	{name = "Atril_Renglon_19", shape = "Block", size = {1.6, 0.05, 0.06}, center = {7, 3.9, -15.3}, rot = {-18, 0, 0}, color = "#1F1A18", material = "Fabric", grupo = "Atriles", n = 7, desde = 1, lista = "paginas"},
	{name = "Atril_Renglon_20", shape = "Block", size = {1.3, 0.05, 0.06}, center = {7, 3.9, -15}, rot = {-18, 0, 0}, color = "#1F1A18", material = "Fabric", grupo = "Atriles", n = 7, desde = 1, lista = "paginas"},
	{name = "Atril_Renglon_21", shape = "Block", size = {1.6, 0.05, 0.06}, center = {7, 3.9, -14.7}, rot = {-18, 0, 0}, color = "#1F1A18", material = "Fabric", grupo = "Atriles", n = 7, desde = 1, lista = "paginas"},
	{name = "Atril_Numero_7", shape = "Block", size = {0.5, 0.35, 0.12}, center = {5.5, 0.3, -15}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Atriles"},
	{name = "Atril_Base_8", shape = "Cylinder", size = {0.3, 1.8, 1.8}, center = {7, 0.15, -21.5}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Atriles"},
	{name = "Atril_Fuste_8", shape = "Cylinder", size = {3, 0.6, 0.6}, center = {7, 1.8, -21.5}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Atriles"},
	{name = "Atril_Tablero_8", shape = "Block", size = {2.4, 0.2, 1.6}, center = {7, 3.55, -21.5}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Atriles"},
	{name = "Atril_Inclinado_8", shape = "Block", size = {2.4, 0.2, 1.6}, center = {7, 3.7, -21.5}, rot = {-18, 0, 0}, color = "#674630", material = "Wood", grupo = "Atriles"},
	{name = "Atril_Pagina_8", shape = "Block", size = {2, 0.08, 1.4}, center = {7, 3.84, -21.5}, rot = {-18, 0, 0}, color = "#2D2622", material = "Fabric", grupo = "Atriles", luz = {tipo = "PointLight", color = "#FFD98A", brillo = 0.7, rango = 9, desde = 1}, n = 8, lista = "paginas", est = {c = {"#2D2622", "#E3D3B0"}, m = {"Fabric", "Neon"}}},
	{name = "Atril_Renglon_22", shape = "Block", size = {1.6, 0.05, 0.06}, center = {7, 3.9, -21.8}, rot = {-18, 0, 0}, color = "#1F1A18", material = "Fabric", grupo = "Atriles", n = 8, desde = 1, lista = "paginas"},
	{name = "Atril_Renglon_23", shape = "Block", size = {1.3, 0.05, 0.06}, center = {7, 3.9, -21.5}, rot = {-18, 0, 0}, color = "#1F1A18", material = "Fabric", grupo = "Atriles", n = 8, desde = 1, lista = "paginas"},
	{name = "Atril_Renglon_24", shape = "Block", size = {1.6, 0.05, 0.06}, center = {7, 3.9, -21.2}, rot = {-18, 0, 0}, color = "#1F1A18", material = "Fabric", grupo = "Atriles", n = 8, desde = 1, lista = "paginas"},
	{name = "Atril_Numero_8", shape = "Block", size = {0.5, 0.35, 0.12}, center = {5.5, 0.3, -21.5}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Atriles"},
	{name = "Atril_Base_9", shape = "Cylinder", size = {0.3, 1.8, 1.8}, center = {7, 0.15, -28}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Atriles"},
	{name = "Atril_Fuste_9", shape = "Cylinder", size = {3, 0.6, 0.6}, center = {7, 1.8, -28}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Atriles"},
	{name = "Atril_Tablero_9", shape = "Block", size = {2.4, 0.2, 1.6}, center = {7, 3.55, -28}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Atriles"},
	{name = "Atril_Inclinado_9", shape = "Block", size = {2.4, 0.2, 1.6}, center = {7, 3.7, -28}, rot = {-18, 0, 0}, color = "#674630", material = "Wood", grupo = "Atriles"},
	{name = "Atril_Pagina_9", shape = "Block", size = {2, 0.08, 1.4}, center = {7, 3.84, -28}, rot = {-18, 0, 0}, color = "#2D2622", material = "Fabric", grupo = "Atriles", luz = {tipo = "PointLight", color = "#FFD98A", brillo = 0.7, rango = 9, desde = 1}, n = 9, lista = "paginas", est = {c = {"#2D2622", "#E3D3B0"}, m = {"Fabric", "Neon"}}},
	{name = "Atril_Renglon_25", shape = "Block", size = {1.6, 0.05, 0.06}, center = {7, 3.9, -28.3}, rot = {-18, 0, 0}, color = "#1F1A18", material = "Fabric", grupo = "Atriles", n = 9, desde = 1, lista = "paginas"},
	{name = "Atril_Renglon_26", shape = "Block", size = {1.3, 0.05, 0.06}, center = {7, 3.9, -28}, rot = {-18, 0, 0}, color = "#1F1A18", material = "Fabric", grupo = "Atriles", n = 9, desde = 1, lista = "paginas"},
	{name = "Atril_Renglon_27", shape = "Block", size = {1.6, 0.05, 0.06}, center = {7, 3.9, -27.7}, rot = {-18, 0, 0}, color = "#1F1A18", material = "Fabric", grupo = "Atriles", n = 9, desde = 1, lista = "paginas"},
	{name = "Atril_Numero_9", shape = "Block", size = {0.5, 0.35, 0.12}, center = {5.5, 0.3, -28}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Atriles"},
	{name = "Atril_Base_10", shape = "Cylinder", size = {0.3, 1.8, 1.8}, center = {7, 0.15, -34.5}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Atriles"},
	{name = "Atril_Fuste_10", shape = "Cylinder", size = {3, 0.6, 0.6}, center = {7, 1.8, -34.5}, rot = {0, 0, 90}, color = "#3A2619", material = "Wood", grupo = "Atriles"},
	{name = "Atril_Tablero_10", shape = "Block", size = {2.4, 0.2, 1.6}, center = {7, 3.55, -34.5}, rot = {0, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Atriles"},
	{name = "Atril_Inclinado_10", shape = "Block", size = {2.4, 0.2, 1.6}, center = {7, 3.7, -34.5}, rot = {-18, 0, 0}, color = "#674630", material = "Wood", grupo = "Atriles"},
	{name = "Atril_Pagina_10", shape = "Block", size = {2, 0.08, 1.4}, center = {7, 3.84, -34.5}, rot = {-18, 0, 0}, color = "#2D2622", material = "Fabric", grupo = "Atriles", luz = {tipo = "PointLight", color = "#FFD98A", brillo = 0.7, rango = 9, desde = 1}, n = 10, lista = "paginas", est = {c = {"#2D2622", "#E3D3B0"}, m = {"Fabric", "Neon"}}},
	{name = "Atril_Renglon_28", shape = "Block", size = {1.6, 0.05, 0.06}, center = {7, 3.9, -34.8}, rot = {-18, 0, 0}, color = "#1F1A18", material = "Fabric", grupo = "Atriles", n = 10, desde = 1, lista = "paginas"},
	{name = "Atril_Renglon_29", shape = "Block", size = {1.3, 0.05, 0.06}, center = {7, 3.9, -34.5}, rot = {-18, 0, 0}, color = "#1F1A18", material = "Fabric", grupo = "Atriles", n = 10, desde = 1, lista = "paginas"},
	{name = "Atril_Renglon_30", shape = "Block", size = {1.6, 0.05, 0.06}, center = {7, 3.9, -34.2}, rot = {-18, 0, 0}, color = "#1F1A18", material = "Fabric", grupo = "Atriles", n = 10, desde = 1, lista = "paginas"},
	{name = "Atril_Numero_10", shape = "Block", size = {0.5, 0.35, 0.12}, center = {5.5, 0.3, -34.5}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Atriles"},
	{name = "Estrado", shape = "Cylinder", size = {0.7, 11, 11}, center = {0, 0.35, -43}, rot = {0, 0, 90}, color = "#554D45", material = "Slate", grupo = "Estrado", est = {c = {"#6F6962", "#6F6962", "#6F6962", "#6F6962", "#6F6962", "#6F6962"}}},
	{name = "Estrado_Aro", shape = "Cylinder", size = {0.2, 11.4, 11.4}, center = {0, 0.78, -43}, rot = {0, 0, 90}, color = "#B48F55", material = "Metal", grupo = "Estrado", desde = 0},
	{name = "Campana_Cadena", shape = "Block", size = {0.2, 4.8, 0.2}, center = {0, 11.6, -43}, rot = {0, 0, 0}, color = "#3A3532", material = "Metal", grupo = "Campana", rol = "campana"},
	{name = "Campana_Cupula", shape = "Ball", size = {4, 4, 4}, center = {0, 8.4, -43}, rot = {0, 0, 0}, color = "#6F6962", material = "Fabric", grupo = "Campana", rol = "campana", sinflag = "finalb"},
	{name = "Campana_Falda", shape = "Cylinder", size = {2.4, 4, 4}, center = {0, 6.6, -43}, rot = {0, 0, 90}, color = "#6F6962", material = "Fabric", grupo = "Campana", rol = "campana", sinflag = "finalb"},
	{name = "Campana_Labio", shape = "Cylinder", size = {0.4, 4.5, 4.5}, center = {0, 5.5, -43}, rot = {0, 0, 90}, color = "#57524C", material = "Fabric", grupo = "Campana", rol = "campana", sinflag = "finalb"},
	{name = "Campana_Cupula_2", shape = "Ball", size = {4, 4, 4}, center = {0, 8.4, -43}, rot = {0, 0, 0}, color = "#E2B84A", material = "Metal", grupo = "Campana", rol = "campana", flag = "finalb"},
	{name = "Campana_Falda_2", shape = "Cylinder", size = {2.4, 4, 4}, center = {0, 6.6, -43}, rot = {0, 0, 90}, color = "#E2B84A", material = "Metal", grupo = "Campana", rol = "campana", flag = "finalb"},
	{name = "Campana_Labio_2", shape = "Cylinder", size = {0.4, 4.5, 4.5}, center = {0, 5.5, -43}, rot = {0, 0, 90}, color = "#CDAE72", material = "Metal", grupo = "Campana", luz = {tipo = "PointLight", color = "#FFD98A", brillo = 1.2, rango = 26}, rol = "campana", flag = "finalb"},
	{name = "Campana_Badajo", shape = "Ball", size = {0.9, 0.9, 0.9}, center = {0, 5, -43}, rot = {0, 0, 0}, color = "#B48F55", material = "Metal", grupo = "Campana", rol = "campana", flag = "finalb"},
	{name = "Eco_Anillo", shape = "Cylinder", size = {0.06, 10.2, 10.2}, center = {0, 0.9, -43}, rot = {0, 0, 90}, color = "#F4D277", material = "Neon", grupo = "Eco", transparency = 0.6, rol = "anillo", oculto = true},
	{name = "Eco_Anillo_2", shape = "Cylinder", size = {0.06, 13, 13}, center = {0, 0.91, -43}, rot = {0, 0, 90}, color = "#F4D277", material = "Neon", grupo = "Eco", transparency = 0.6, rol = "anillo", oculto = true},
	{name = "Banco", shape = "Block", size = {5, 0.5, 1.4}, center = {-10, 0.9, -20}, rot = {0, 0, 0}, color = "#674630", material = "Wood", grupo = "Mobiliario"},
	{name = "Banco_Pata", shape = "Block", size = {0.4, 0.8, 1.2}, center = {-12.1, 0.4, -20}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Mobiliario"},
	{name = "Banco_Pata_2", shape = "Block", size = {0.4, 0.8, 1.2}, center = {-7.9, 0.4, -20}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Mobiliario"},
	{name = "Banco_2", shape = "Block", size = {5, 0.5, 1.4}, center = {10, 0.9, -20}, rot = {0, 0, 0}, color = "#674630", material = "Wood", grupo = "Mobiliario"},
	{name = "Banco_Pata_3", shape = "Block", size = {0.4, 0.8, 1.2}, center = {7.9, 0.4, -20}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Mobiliario"},
	{name = "Banco_Pata_4", shape = "Block", size = {0.4, 0.8, 1.2}, center = {12.1, 0.4, -20}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Mobiliario"},
	{name = "Atril_Director", shape = "Block", size = {0.3, 3.4, 0.3}, center = {-3.8, 2.4, -38.5}, rot = {0, 0, 0}, color = "#3A2619", material = "Wood", grupo = "Final", flag = "finalb"},
	{name = "Atril_Director_Tablero", shape = "Block", size = {1.8, 0.15, 1.2}, center = {-3.8, 4.2, -38.5}, rot = {-15, 0, 0}, color = "#4E3424", material = "Wood", grupo = "Final", flag = "finalb"},
	{name = "Batuta", shape = "Block", size = {1.4, 0.08, 0.08}, center = {-3.8, 4.4, -38.6}, rot = {0, 25, 0}, color = "#EFE6CF", material = "SmoothPlastic", grupo = "Final", flag = "finalb"},
	{name = "Estrella", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {8.266, 12.838, -18.22}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Final", flag = "finalb"},
	{name = "Estrella_2", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-8.775, 12.942, -13.655}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Final", flag = "finalb"},
	{name = "Estrella_3", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {10.945, 12.768, -24.761}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Final", flag = "finalb"},
	{name = "Estrella_4", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-6.289, 12.941, -29.856}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Final", flag = "finalb"},
	{name = "Estrella_5", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-6.335, 12.608, -24.262}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Final", flag = "finalb"},
	{name = "Estrella_6", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {2.95, 12.616, -25.305}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Final", flag = "finalb"},
	{name = "Estrella_7", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {7.04, 12.649, -15.173}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Final", flag = "finalb"},
	{name = "Estrella_8", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-4.228, 12.716, -8.021}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Final", flag = "finalb"},
	{name = "Estrella_9", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-6.559, 12.901, -48.366}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Final", flag = "finalb"},
	{name = "Estrella_10", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-0.888, 12.948, -19.992}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Final", flag = "finalb"},
	{name = "Estrella_11", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {1.714, 12.888, -27.533}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Final", flag = "finalb"},
	{name = "Estrella_12", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-1.143, 12.626, -11.519}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Final", flag = "finalb"},
	{name = "Estrella_13", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-0.61, 12.669, -34.825}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Final", flag = "finalb"},
	{name = "Estrella_14", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-5.784, 12.808, -45.565}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Final", flag = "finalb"},
	{name = "Estrella_15", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-9.436, 12.988, -10.753}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Final", flag = "finalb"},
	{name = "Estrella_16", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {11.166, 12.904, -48.036}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Final", flag = "finalb"},
	{name = "Estrella_17", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-3.323, 12.642, -46.469}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Final", flag = "finalb"},
	{name = "Estrella_18", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {0.528, 12.671, -36.48}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Final", flag = "finalb"},
	{name = "Estrella_19", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-7.65, 12.904, -20.717}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Final", flag = "finalb"},
	{name = "Estrella_20", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {4.251, 12.716, -38.123}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Final", flag = "finalb"},
	{name = "Estrella_21", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {9.735, 12.629, -33.479}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Final", flag = "finalb"},
	{name = "Estrella_22", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-8.041, 12.794, -8.309}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Final", flag = "finalb"},
	{name = "Estrella_23", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {10.997, 12.965, -28.762}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Final", flag = "finalb"},
	{name = "Estrella_24", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {10.197, 12.796, -28.337}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Final", flag = "finalb"},
	{name = "Estrella_25", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {5.096, 12.979, -3.577}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Final", flag = "finalb"},
	{name = "Estrella_26", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-2.953, 12.616, -6.639}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Final", flag = "finalb"},
	{name = "Estrella_27", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {5.935, 12.64, -29.805}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Final", flag = "finalb"},
	{name = "Estrella_28", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {3.564, 12.771, -27.86}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Final", flag = "finalb"},
	{name = "Estrella_29", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {-9.289, 12.982, -28.789}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Final", flag = "finalb"},
	{name = "Estrella_30", shape = "Ball", size = {0.3, 0.3, 0.3}, center = {1.155, 12.624, -18.449}, rot = {0, 0, 0}, color = "#F4D277", material = "Neon", grupo = "Final", flag = "finalb"},
}

return Z

end)(SCRIPT)
MODS.Lobby2Logica = (function(script)
local require = function(x) return x end

--[[
	Lobby2Logica (ModuleScript) · Mixing Line · La Última Nota · Lobby 2 · lógica PURA de estados (sin APIs de Roblox -> se prueba en Luau puro).

	La usa ConstruirLobby2 para decidir, por Part, si se ve, con qué color/material/transparencia y si su luz está encendida.
	Es la MISMA regla que usan las vistas previas de Blender (lobby2/_gen/fotos.py: resolver2).

	Contexto (ctx) por zona:
	  { abierta = boolean,                 -- StoryData.desbloqueados(progreso)[Z.ABRE]
	    estado = int,                      -- StoryData.actosCompletos 0..5 (estado global, índice del est de cada Part)
	    items = { boyas|vientos|faroles|paginas = { [n] = 0|1 } },   -- listas: Part.lista + Part.n
	    flags = { plano = boolean, finalb = boolean },               -- Part.flag (solo con la bandera) / Part.sinflag (solo sin ella)
	    ocultar = { [rol] = true }? }      -- roles que el código esconde (p. ej. 'tapon' del pasillo del Foso cuando la Cámara del Eco está abierta)
	Part.siempre = visible aunque la zona esté cerrada. Part.est = { c, m, t } por estado (índice 1 = estado 0; para Parts con lista, por item 0/1).
	Part.desde / hasta = visible solo con estado (o item) en [desde, hasta]. Part.oculto + Part.rol = solo si el rol está en 'mostrar'.
	Part.mueve = grupo móvil (barca, puerta) que ConstruirLobby2 desplaza con Muelle.zarpar / Foso.puerta.
]]
local L = {}

export type Aspecto = { visible: boolean, color: string, material: string, transparencia: number, luz: boolean }

function L.estadoDe(p: any, ctx: any): number
	if p.lista ~= nil then
		local l = ctx.items and ctx.items[p.lista]
		return (l and l[p.n]) or 0
	end
	return ctx.estado or 0
end

function L.aspecto(p: any, ctx: any, mostrar: { [string]: boolean }?): Aspecto
	local a: Aspecto = { visible = true, color = p.color, material = p.material, transparencia = p.transparency or 0, luz = true }
	local flags = ctx.flags or {}
	if p.oculto and not (mostrar and p.rol and mostrar[p.rol]) then a.visible = false end
	if p.rol ~= nil and ctx.ocultar ~= nil and ctx.ocultar[p.rol] then a.visible = false end
	if not ctx.abierta and not p.siempre then a.visible = false end
	if p.flag ~= nil and not flags[p.flag] then a.visible = false end
	if p.sinflag ~= nil and flags[p.sinflag] then a.visible = false end
	local e = L.estadoDe(p, ctx)
	if p.desde ~= nil and e < p.desde then a.visible = false end
	if p.hasta ~= nil and e > p.hasta then a.visible = false end
	local es = p.est
	if es ~= nil then
		local n = (es.c and #es.c) or (es.m and #es.m) or (es.t and #es.t) or 1
		local i = math.min(e + 1, n)
		if es.c then a.color = es.c[math.min(i, #es.c)] or a.color end
		if es.m then a.material = es.m[math.min(i, #es.m)] or a.material end
		if es.t then a.transparencia = es.t[math.min(i, #es.t)] or a.transparencia end
	end
	if p.luz ~= nil and p.luz.desde ~= nil and e < p.luz.desde then a.luz = false end
	return a
end

-- lista de la progresión que guarda StoryData: progreso._story.faroles = { [n] = true } (o un número N = los N primeros).
-- Nuevo campo del contrato de progreso (lo escribe el minijuego de cada farol de la Galería del Foso); StoryData.paginas ya lee _story.pages.
function L.faroles(progreso: any): { [number]: number }
	local out: { [number]: number } = {}
	local f = progreso and progreso._story and progreso._story.faroles
	if type(f) == "number" then
		for n = 1, math.min(15, math.floor(f)) do out[n] = 1 end
	elseif type(f) == "table" then
		for n = 1, 15 do if f[n] == true or f[n] == 1 then out[n] = 1 end end
	end
	return out
end

-- progreso -> estados del Lobby 2. Story = StoryData. datos = { muelle = Z, mirador = Z, ... } (para boyas/vientos: nivel completado).
function L.desdeProgreso(Story: any, progreso: any, datos: any)
	local estado = Story.actosCompletos(progreso)
	local abiertas = Story.desbloqueados(progreso)
	local pages = progreso and progreso._story and progreso._story.pages
	local function pagina(id: string): boolean return type(pages) == "table" and pages[id] == true end
	local boyas: { [number]: number } = {}
	for _, b in datos.muelle.BOYAS do boyas[b.n] = if Story.completado(progreso, b.nivel) then 1 else 0 end
	local vientos: { [number]: number } = {}
	for _, v in datos.mirador.VIENTOS do vientos[v.n] = if Story.completado(progreso, v.nivel) then 1 else 0 end
	local paginas: { [number]: number } = {}
	for n, pg in Story.PAGINAS do paginas[n] = if pagina(pg.id) then 1 else 0 end
	local faroles = L.faroles(progreso)
	local nF = 0
	for _ in faroles do nF += 1 end
	return {
		estado = estado, abiertas = abiertas,
		items = { boyas = boyas, vientos = vientos, faroles = faroles, paginas = paginas },
		flags = { plano = pagina("plano") or abiertas.zona_camara_eco == true, finalb = Story.finalB(progreso) },
		nFaroles = nF, nPaginas = Story.paginas(progreso),
		calderon = Story.CALDERON_ESCALA[estado],
	}
end

-- contexto de cada zona a partir del resultado de desdeProgreso
function L.ctxZona(est: any, abre: string): any
	return { abierta = est.abiertas[abre] == true, estado = est.estado, items = est.items, flags = est.flags, ocultar = {} }
end

-- Composición propuesta (marco del Lobby 1: frente del Escenario en el origen, +Z a la plaza). Cada zona va en su marco local; ConstruirLobby2 compone con CFrame.
--   foso: su 'Trampilla_Foso_Base' = Trampilla_Foso del Escenario (Lobby 1: -11, 2.74, -9.5); sin giro (la galería corre bajo el Escenario hacia el fondo).
--   camaraEco: su umbral encaja en 'Pasillo_Eco_Fin' del Foso (se compone con el marco del Foso: z local -41.3).
--   mirador: yaw para que el -Z local mire al Calderón (Lobby 1: 0, 42, -85); el cabeceo del telescopio es fijo (21°), ver IMPLEMENTACION.md.
--   muelle: orilla al oeste de la plaza, el lago hacia -X. Posiciones del Muelle y del Mirador = propuesta a validar con el mapa del parque.
L.COMPOSICION = {
	muelle = { pos = { -170, 0, 70 }, yaw = 90 },
	mirador = { pos = { 150, 35.6, 40 }, yaw = 50.2 },
	foso = { pos = { -11, -14.16, -54.9 }, yaw = 0 },
	camaraEco = { enFoso = { 0, 0, -41.3 }, yaw = 0 },
}

return L

end)(SCRIPT)
MODS.ConstruirLobby2 = (function(script)
local require = function(x) return x end

--[[
	ConstruirLobby2 (ModuleScript) · Mixing Line · La Última Nota · Lobby 2: Muelle de la Capitana, Mirador del Calderón, el Foso (subterráneo) y la Cámara del Eco.

	local CL = require(ReplicatedStorage.Lobby2.ConstruirLobby2)
	local lobby = CL.construir(marcoCFrame, workspace.Lobby)      -- marco = el del Lobby 1 (frente del Escenario en el origen, +Z a la plaza); compone las 4 zonas con Lobby2Logica.COMPOSICION
	local est = CL.aplicarProgreso(lobby, progreso, StoryData)    -- abre/cierra zonas (desbloqueados), estado global (actosCompletos), boyas, vientos, faroles, páginas, plano y Final B
	CL.Muelle.estado(lobby, 3) ; CL.Muelle.boya(lobby, 2, true) ; CL.Muelle.afinar(lobby, true)   -- anillos del Diapasón
	CL.Muelle.zarpar(lobby, 0.5)  /  CL.Muelle.animarZarpa(lobby, 8)                             -- La Corchea se desplaza Z.ZARPA.dz (-70 studs) por el lago
	CL.Mirador.estado(lobby, 5) ; CL.Mirador.viento(lobby, 40, 40) ; CL.Mirador.banderola(lobby, 3, true)
	CL.Foso.estado(lobby, 4) ; CL.Foso.farol(lobby, 7, true) ; CL.Foso.plano(lobby, true) ; CL.Foso.puerta(lobby, 1)  -- la puerta secreta sube Z.PUERTA.dy
	CL.Eco.estado(lobby, 5) ; CL.Eco.pagina(lobby, 4, true) ; CL.Eco.finalB(lobby, true) ; CL.Eco.campana(lobby, 6) ; CL.Eco.anillos(lobby, true)
	CL.ancla(lobby, "Camara_PG_Foso")                              -- cualquiera de las anclas (Attachment de cualquier zona); CL.anclas(lobby)

	- Cuatro Models (Zona_Muelle, Zona_Mirador, Zona_Foso, Zona_CamaraEco) dentro de Lobby2; cada uno con un Folder por grupo y su Part «Anclas».
	- Todas las Parts ancladas; colisión solo en suelo/casco/escalera/cubierta grandes y mientras estén visibles; resto decorativo (barato en móvil).
	- Los golems y los mentores (Diapasón, Barlovento, Cantera, Concha, Lucero) NO van aquí: se colocan en las anclas PuntoNPC_* / Golem_*.
	- Hecho para el cliente; el servidor solo necesita el progreso.
]]
local RunService = game:GetService("RunService")
local Logica = require(script.Parent:WaitForChild("Lobby2Logica")) :: any
local DMuelle = require(script.Parent:WaitForChild("ZonaMuelleData")) :: any
local DMirador = require(script.Parent:WaitForChild("ZonaMiradorData")) :: any
local DFoso = require(script.Parent:WaitForChild("ZonaFosoData")) :: any
local DEco = require(script.Parent:WaitForChild("ZonaCamaraEcoData")) :: any

local CL: any = {}
CL.Muelle = {}
CL.Mirador = {}
CL.Foso = {}
CL.Eco = {}
CL.COMPOSICION = Logica.COMPOSICION

local COLISION = { Casco = true, Suelo = true, Escalera = true, Pasillo = true, Estrado = true, Orilla = true, Muelle = true, Barca = true, Plataforma = true, Torre = true, PuertaSecreta = true }
local GRANDES = 3.0

type Zona = {
	nombre: string, clave: string, data: any, modelo: Model, marco: CFrame,
	partes: { { inst: BasePart, d: any, base: CFrame, off: CFrame, tam: Vector3, luces: { Light }, vis: boolean, colBase: boolean } },
	porLista: { [string]: { [number]: { any } } }, porRol: { [string]: { any } }, porGrupo: { [string]: { any } }, porMueve: { [string]: { any } },
	ctx: any, mostrar: { [string]: boolean }, anclas: Part,
}

local function cf(p: any): CFrame
	local r = p.rot
	return CFrame.new(p.center[1], p.center[2], p.center[3]) * CFrame.Angles(math.rad(r[1]), math.rad(r[2]), math.rad(r[3]))
end

local function indexar(t: { [any]: { any } }, k: any, v: any)
	local l = t[k]; if not l then l = {}; t[k] = l end
	table.insert(l, v)
end

local function construirZona(nombre: string, clave: string, data: any, marco: CFrame, padre: Instance): Zona
	local modelo = Instance.new("Model")
	modelo.Name = nombre
	local z: Zona = {
		nombre = nombre, clave = clave, data = data, modelo = modelo, marco = marco, partes = {},
		porLista = {}, porRol = {}, porGrupo = {}, porMueve = {}, ctx = {}, mostrar = {}, anclas = nil :: any,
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
		local colBase = COLISION[p.grupo] == true and grande and not p.oculto
		part.CanCollide = colBase or p.sensor == true
		part.CanQuery = colBase or p.rol ~= nil
		part.CanTouch = p.sensor == true
		part.CastShadow = grande and p.material ~= "Neon"
		if p.transparency then part.Transparency = p.transparency end
		if p.rol then part:SetAttribute("Rol", p.rol) end
		if p.n then part:SetAttribute("N", p.n) end
		if p.lista then part:SetAttribute("Lista", p.lista) end
		if p.mueve then part:SetAttribute("Mueve", p.mueve) end
		local luces: { Light } = {}
		if p.luz then
			local L: Light = Instance.new("PointLight")
			L.Color = Color3.fromHex(p.luz.color); L.Brightness = p.luz.brillo; (L :: any).Range = p.luz.rango
			L.Shadows = false
			L.Parent = part
			table.insert(luces, L)
		end
		part.Parent = g
		local reg = { inst = part, d = p, base = part.CFrame, off = CFrame.new(0, 0, 0), tam = part.Size, luces = luces, vis = true, colBase = colBase }
		table.insert(z.partes, reg)
		if p.lista then
			local l = z.porLista[p.lista]; if not l then l = {}; z.porLista[p.lista] = l end
			indexar(l, p.n, reg)
		end
		if p.rol then indexar(z.porRol, p.rol, reg) end
		if p.mueve then indexar(z.porMueve, p.mueve, reg) end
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
		if r.colBase then inst.CanCollide = a.visible end
		if a.visible then
			inst.Color = Color3.fromHex(a.color)
			inst.Material = (Enum.Material :: any)[a.material]
		end
		for _, l in r.luces do l.Enabled = a.visible and a.luz end
	end
end

local function refrescar(z: Zona) pintar(z, z.partes) end

-- coloca un grupo móvil: CFrame = marco * off * (CFrame original local)
local function mover(z: Zona, lista: { any }, off: CFrame)
	for _, r in lista do
		r.off = off
		r.inst.CFrame = z.marco * off * z.marco:ToObjectSpace(r.base)
	end
end

local function animar(dur: number, f: (number) -> ()): RBXScriptConnection
	local t0 = os.clock()
	local con: RBXScriptConnection
	con = RunService.Heartbeat:Connect(function()
		local u = math.clamp((os.clock() - t0) / dur, 0, 1)
		f(u * u * (3 - 2 * u))
		if u >= 1 then con:Disconnect() end
	end)
	return con
end

local function anclaPos(z: Zona, nombre: string): { number }
	for _, a in z.data.anclas do if a.name == nombre then return a.pos end end
	error("falta el ancla " .. nombre)
end

-- gira un grupo de roles alrededor de un pivote local, eje Y (yaw, grados)
local function girarY(z: Zona, rol: string, pivote: { number }, yaw: number)
	local lista = z.porRol[rol]; if not lista then return end
	local off = CFrame.new(pivote[1], pivote[2], pivote[3]) * CFrame.Angles(0, math.rad(yaw), 0) * CFrame.new(-pivote[1], -pivote[2], -pivote[3])
	mover(z, lista, off)
end

-- ---------------------------------------------------------------- construcción
-- opciones: { muelle = CFrame?, mirador = CFrame?, foso = CFrame?, camaraEco = CFrame? } para recolocar zonas; por defecto la COMPOSICION.
function CL.construir(marco: CFrame, padre: Instance?, opciones: any?)
	local raiz = Instance.new("Model"); raiz.Name = "Lobby2"
	local C = Logica.COMPOSICION
	local function m(k: string, c: any): CFrame
		return (opciones and opciones[k]) or (marco * CFrame.new(c.pos[1], c.pos[2], c.pos[3]) * CFrame.Angles(0, math.rad(c.yaw), 0))
	end
	local mFoso = m("foso", C.foso)
	local mEco = (opciones and opciones.camaraEco) or (mFoso * CFrame.new(C.camaraEco.enFoso[1], C.camaraEco.enFoso[2], C.camaraEco.enFoso[3]) * CFrame.Angles(0, math.rad(C.camaraEco.yaw), 0))
	local lobby = {
		modelo = raiz,
		muelle = construirZona("Zona_Muelle", "muelle", DMuelle, m("muelle", C.muelle), raiz),
		mirador = construirZona("Zona_Mirador", "mirador", DMirador, m("mirador", C.mirador), raiz),
		foso = construirZona("Zona_Foso", "foso", DFoso, mFoso, raiz),
		eco = construirZona("Zona_CamaraEco", "eco", DEco, mEco, raiz),
		progreso = nil :: any,
	}
	-- estado inicial: todo cerrado y en silencio (solo la Torre del Mirador, su antena y el cartel son visibles)
	for _, z in { lobby.muelle, lobby.mirador, lobby.foso, lobby.eco } do
		z.ctx = { abierta = false, estado = 0, items = { boyas = {}, vientos = {}, faroles = {}, paginas = {} }, flags = { plano = false, finalb = false }, ocultar = {} }
		refrescar(z)
	end
	raiz.Parent = padre
	return lobby
end

local ZONAS = { "muelle", "mirador", "foso", "eco" }
local function buscarAncla(zona: Zona, nombre: string): Attachment?
	local a = zona.anclas:FindFirstChild(nombre)
	return if a and a:IsA("Attachment") then a else nil
end
function CL.ancla(lobby: any, nombre: string): Attachment?
	for _, k in ZONAS do
		local a = buscarAncla(lobby[k], nombre)
		if a then return a end
	end
	return nil
end
function CL.anclas(lobby: any): { [string]: Attachment }
	local out = {}
	for _, k in ZONAS do
		for _, a in lobby[k].anclas:GetChildren() do
			if a:IsA("Attachment") and not out[a.Name] then out[a.Name] = a end
		end
	end
	return out
end

-- cambios de contexto comunes
local function setEstado(z: Zona, s: number) z.ctx.estado = s; refrescar(z) end
local function setItem(z: Zona, lista: string, n: number, on: boolean)
	z.ctx.items[lista][n] = if on then 1 else 0
	pintar(z, (z.porLista[lista] and z.porLista[lista][n]) or {})
end
local function setFlag(z: Zona, flag: string, on: boolean) z.ctx.flags[flag] = on; refrescar(z) end
local function setMostrar(z: Zona, rol: string, on: boolean)
	z.mostrar[rol] = on or nil
	pintar(z, z.porRol[rol] or {})
end
function CL.abrir(lobby: any, clave: string, abierta: boolean)
	local z: Zona = lobby[clave]
	z.ctx.abierta = abierta
	refrescar(z)
end

-- ---------------------------------------------------------------- Muelle de la Capitana
function CL.Muelle.estado(lobby: any, s: number) setEstado(lobby.muelle, s) end
function CL.Muelle.boya(lobby: any, n: number, on: boolean) setItem(lobby.muelle, "boyas", n, on) end
function CL.Muelle.afinar(lobby: any, on: boolean) setMostrar(lobby.muelle, "anillo", on) end
-- La Corchea: u = 0 amarrada · 1 al final de la travesía (Z.ZARPA.dz studs en el eje Z local)
function CL.Muelle.zarpar(lobby: any, u: number)
	local z: Zona = lobby.muelle
	local Zp = z.data.ZARPA
	mover(z, z.porMueve[Zp.grupo] or {}, CFrame.new(0, 0, Zp.dz * u))
	z.ctx.zarpe = u
end
function CL.Muelle.animarZarpa(lobby: any, dur: number?): RBXScriptConnection
	return animar(dur or 8, function(u) CL.Muelle.zarpar(lobby, u) end)
end

-- ---------------------------------------------------------------- Mirador del Calderón
function CL.Mirador.estado(lobby: any, s: number) setEstado(lobby.mirador, s) end
function CL.Mirador.banderola(lobby: any, n: number, on: boolean) setItem(lobby.mirador, "vientos", n, on) end
-- viento del Sur: gira la veleta y la manga de viento (yaw en grados; 0 = hacia -Z, el Calderón)
function CL.Mirador.viento(lobby: any, yawVeleta: number, yawManga: number?)
	local z: Zona = lobby.mirador
	girarY(z, "veleta", anclaPos(z, "Veleta"), yawVeleta)
	girarY(z, "manga", anclaPos(z, "Manga_Origen"), yawManga or yawVeleta)
end

-- ---------------------------------------------------------------- El Foso
function CL.Foso.estado(lobby: any, s: number) setEstado(lobby.foso, s) end
function CL.Foso.farol(lobby: any, n: number, on: boolean) setItem(lobby.foso, "faroles", n, on) end
-- Página 4 «plano»: aparece la puerta secreta y el pasillo a la Cámara del Eco
function CL.Foso.plano(lobby: any, on: boolean) setFlag(lobby.foso, "plano", on) end
-- u = 0 cerrada · 1 abierta (la hoja sube Z.PUERTA.dy)
function CL.Foso.puerta(lobby: any, u: number)
	local z: Zona = lobby.foso
	local P = z.data.PUERTA
	mover(z, z.porMueve[P.grupo] or {}, CFrame.new(0, P.dy * u, 0))
	z.ctx.puerta = u
end
function CL.Foso.animarPuerta(lobby: any, abrir: boolean?): RBXScriptConnection
	local z: Zona = lobby.foso
	local P = z.data.PUERTA
	local u0: number = z.ctx.puerta or 0
	local u1 = if abrir == false then 0 else 1
	return animar(P.dur, function(u) CL.Foso.puerta(lobby, u0 + (u1 - u0) * u) end)
end

-- ---------------------------------------------------------------- La Cámara del Eco
function CL.Eco.estado(lobby: any, s: number) setEstado(lobby.eco, s) end
function CL.Eco.pagina(lobby: any, n: number, on: boolean) setItem(lobby.eco, "paginas", n, on) end
-- Final B: mural 7, campana dorada con badajo, auras de los murales, estrellas
function CL.Eco.finalB(lobby: any, on: boolean) setFlag(lobby.eco, "finalb", on) end
function CL.Eco.anillos(lobby: any, on: boolean) setMostrar(lobby.eco, "anillo", on) end
-- balanceo de la campana (grados alrededor de X en el pivote Z.CAMPANA.pivote)
function CL.Eco.campana(lobby: any, ang: number)
	local z: Zona = lobby.eco
	local pv = z.data.CAMPANA.pivote
	local off = CFrame.new(pv[1], pv[2], pv[3]) * CFrame.Angles(math.rad(ang), 0, 0) * CFrame.new(-pv[1], -pv[2], -pv[3])
	mover(z, z.porRol[z.data.CAMPANA.rol] or {}, off)
end

-- ---------------------------------------------------------------- progreso (StoryData)
-- Aplica todo desde el progreso guardado. Devuelve los estados aplicados (Lobby2Logica.desdeProgreso).
function CL.aplicarProgreso(lobby: any, progreso: any, Story: any)
	local est = Logica.desdeProgreso(Story, progreso, { muelle = lobby.muelle.data, mirador = lobby.mirador.data })
	for _, par in { { "muelle", "zona_muelle" }, { "mirador", "zona_mirador" }, { "foso", "zona_foso" }, { "eco", "zona_camara_eco" } } do
		local k, abre = par[1], par[2]
		local z: Zona = lobby[k]
		z.ctx = Logica.ctxZona(est, abre)
		if k == "foso" and est.abiertas.zona_camara_eco then z.ctx.ocultar.tapon = true end   -- el pasillo del Foso se abre a la Cámara del Eco
		refrescar(z)
	end
	CL.Foso.puerta(lobby, if est.flags.plano then 1 else 0)
	lobby.progreso = est
	return est
end

return CL

end)(SCRIPT)

EXPECT = {{zona = "muelle", estado = 0, abierta = true, items = {}, flags = {}, ocultar = {}, mostrar = {}, vis = 398, luz = 0, crc = 162668},
{zona = "mirador", estado = 0, abierta = true, items = {}, flags = {}, ocultar = {}, mostrar = {}, vis = 150, luz = 0, crc = 60447},
{zona = "mirador", estado = 0, abierta = false, items = {}, flags = {}, ocultar = {}, mostrar = {}, vis = 130, luz = 0, crc = 51927},
{zona = "muelle", estado = 1, abierta = true, items = {}, flags = {}, ocultar = {}, mostrar = {}, vis = 398, luz = 0, crc = 162668},
{zona = "mirador", estado = 1, abierta = true, items = {}, flags = {}, ocultar = {}, mostrar = {}, vis = 157, luz = 1, crc = 63815},
{zona = "mirador", estado = 1, abierta = false, items = {}, flags = {}, ocultar = {}, mostrar = {}, vis = 137, luz = 1, crc = 55295},
{zona = "muelle", estado = 2, abierta = true, items = {}, flags = {}, ocultar = {}, mostrar = {}, vis = 398, luz = 0, crc = 162859},
{zona = "mirador", estado = 2, abierta = true, items = {}, flags = {}, ocultar = {}, mostrar = {}, vis = 269, luz = 1, crc = 110103},
{zona = "mirador", estado = 2, abierta = false, items = {}, flags = {}, ocultar = {}, mostrar = {}, vis = 128, luz = 1, crc = 51777},
{zona = "muelle", estado = 3, abierta = true, items = {}, flags = {}, ocultar = {}, mostrar = {}, vis = 433, luz = 4, crc = 178075},
{zona = "mirador", estado = 3, abierta = true, items = {}, flags = {}, ocultar = {}, mostrar = {}, vis = 269, luz = 1, crc = 110090},
{zona = "mirador", estado = 3, abierta = false, items = {}, flags = {}, ocultar = {}, mostrar = {}, vis = 128, luz = 1, crc = 51777},
{zona = "muelle", estado = 4, abierta = true, items = {}, flags = {}, ocultar = {}, mostrar = {}, vis = 433, luz = 4, crc = 178039},
{zona = "mirador", estado = 4, abierta = true, items = {}, flags = {}, ocultar = {}, mostrar = {}, vis = 312, luz = 1, crc = 128697},
{zona = "mirador", estado = 4, abierta = false, items = {}, flags = {}, ocultar = {}, mostrar = {}, vis = 128, luz = 1, crc = 51777},
{zona = "muelle", estado = 5, abierta = true, items = {}, flags = {}, ocultar = {}, mostrar = {}, vis = 433, luz = 4, crc = 178139},
{zona = "mirador", estado = 5, abierta = true, items = {}, flags = {}, ocultar = {}, mostrar = {}, vis = 312, luz = 3, crc = 128801},
{zona = "mirador", estado = 5, abierta = false, items = {}, flags = {}, ocultar = {}, mostrar = {}, vis = 128, luz = 1, crc = 51873},
{zona = "muelle", estado = 3, abierta = true, items = {boyas = {[1] = 1, [2] = 1}}, flags = {}, ocultar = {}, mostrar = {}, vis = 433, luz = 6, crc = 178129},
{zona = "muelle", estado = 5, abierta = true, items = {boyas = {[1] = 1, [2] = 1, [3] = 1, [4] = 1, [5] = 1}}, flags = {}, ocultar = {}, mostrar = {anillo = true}, vis = 437, luz = 9, crc = 182126},
{zona = "muelle", estado = 3, abierta = false, items = {}, flags = {}, ocultar = {}, mostrar = {}, vis = 0, luz = 0, crc = 0},
{zona = "mirador", estado = 4, abierta = true, items = {vientos = {[1] = 1, [2] = 1}}, flags = {}, ocultar = {}, mostrar = {}, vis = 312, luz = 1, crc = 128917},
{zona = "mirador", estado = 5, abierta = true, items = {vientos = {[1] = 1, [2] = 1, [3] = 1, [4] = 1, [5] = 1}}, flags = {}, ocultar = {}, mostrar = {}, vis = 312, luz = 3, crc = 129157},
{zona = "foso", estado = 3, abierta = true, items = {}, flags = {}, ocultar = {}, mostrar = {}, vis = 493, luz = 0, crc = 208336},
{zona = "foso", estado = 3, abierta = true, items = {faroles = {[1] = 1, [2] = 1, [3] = 1, [4] = 1, [5] = 1, [6] = 1, [7] = 1, [8] = 1}}, flags = {plano = true}, ocultar = {}, mostrar = {}, vis = 524, luz = 9, crc = 222369},
{zona = "foso", estado = 3, abierta = true, items = {faroles = {[1] = 1, [2] = 1, [3] = 1, [4] = 1, [5] = 1, [6] = 1, [7] = 1, [8] = 1, [9] = 1, [10] = 1, [11] = 1, [12] = 1, [13] = 1, [14] = 1, [15] = 1}}, flags = {plano = true}, ocultar = {tapon = true}, mostrar = {}, vis = 522, luz = 16, crc = 221745},
{zona = "foso", estado = 4, abierta = true, items = {}, flags = {}, ocultar = {}, mostrar = {}, vis = 551, luz = 0, crc = 232928},
{zona = "foso", estado = 4, abierta = true, items = {faroles = {[1] = 1, [2] = 1, [3] = 1, [4] = 1, [5] = 1, [6] = 1, [7] = 1, [8] = 1}}, flags = {plano = true}, ocultar = {}, mostrar = {}, vis = 582, luz = 9, crc = 246962},
{zona = "foso", estado = 4, abierta = true, items = {faroles = {[1] = 1, [2] = 1, [3] = 1, [4] = 1, [5] = 1, [6] = 1, [7] = 1, [8] = 1, [9] = 1, [10] = 1, [11] = 1, [12] = 1, [13] = 1, [14] = 1, [15] = 1}}, flags = {plano = true}, ocultar = {tapon = true}, mostrar = {}, vis = 580, luz = 16, crc = 246338},
{zona = "foso", estado = 5, abierta = true, items = {}, flags = {}, ocultar = {}, mostrar = {}, vis = 551, luz = 0, crc = 234306},
{zona = "foso", estado = 5, abierta = true, items = {faroles = {[1] = 1, [2] = 1, [3] = 1, [4] = 1, [5] = 1, [6] = 1, [7] = 1, [8] = 1}}, flags = {plano = true}, ocultar = {}, mostrar = {}, vis = 582, luz = 9, crc = 248326},
{zona = "foso", estado = 5, abierta = true, items = {faroles = {[1] = 1, [2] = 1, [3] = 1, [4] = 1, [5] = 1, [6] = 1, [7] = 1, [8] = 1, [9] = 1, [10] = 1, [11] = 1, [12] = 1, [13] = 1, [14] = 1, [15] = 1}}, flags = {plano = true}, ocultar = {tapon = true}, mostrar = {}, vis = 580, luz = 16, crc = 247702},
{zona = "foso", estado = 2, abierta = false, items = {}, flags = {}, ocultar = {}, mostrar = {}, vis = 0, luz = 0, crc = 0},
{zona = "eco", estado = 3, abierta = true, items = {}, flags = {}, ocultar = {}, mostrar = {}, vis = 829, luz = 0, crc = 340537},
{zona = "eco", estado = 3, abierta = true, items = {paginas = {[1] = 1, [2] = 1, [3] = 1, [4] = 1}}, flags = {plano = true}, ocultar = {}, mostrar = {}, vis = 841, luz = 4, crc = 345585},
{zona = "eco", estado = 3, abierta = true, items = {paginas = {[1] = 1, [2] = 1, [3] = 1, [4] = 1, [5] = 1, [6] = 1, [7] = 1, [8] = 1, [9] = 1, [10] = 1}}, flags = {finalb = true}, ocultar = {}, mostrar = {}, vis = 1094, luz = 17, crc = 447564},
{zona = "eco", estado = 3, abierta = true, items = {paginas = {[1] = 1, [2] = 1, [3] = 1, [4] = 1, [5] = 1, [6] = 1, [7] = 1, [8] = 1, [9] = 1, [10] = 1}}, flags = {finalb = true}, ocultar = {}, mostrar = {anillo = true}, vis = 1096, luz = 17, crc = 449590},
{zona = "eco", estado = 5, abierta = true, items = {}, flags = {}, ocultar = {}, mostrar = {}, vis = 829, luz = 0, crc = 344256},
{zona = "eco", estado = 5, abierta = true, items = {paginas = {[1] = 1, [2] = 1, [3] = 1, [4] = 1}}, flags = {plano = true}, ocultar = {}, mostrar = {}, vis = 841, luz = 4, crc = 349304},
{zona = "eco", estado = 5, abierta = true, items = {paginas = {[1] = 1, [2] = 1, [3] = 1, [4] = 1, [5] = 1, [6] = 1, [7] = 1, [8] = 1, [9] = 1, [10] = 1}}, flags = {finalb = true}, ocultar = {}, mostrar = {}, vis = 1094, luz = 17, crc = 451283},
{zona = "eco", estado = 5, abierta = true, items = {paginas = {[1] = 1, [2] = 1, [3] = 1, [4] = 1, [5] = 1, [6] = 1, [7] = 1, [8] = 1, [9] = 1, [10] = 1}}, flags = {finalb = true}, ocultar = {}, mostrar = {anillo = true}, vis = 1096, luz = 17, crc = 453309},
{zona = "eco", estado = 1, abierta = false, items = {}, flags = {}, ocultar = {}, mostrar = {}, vis = 0, luz = 0, crc = 0}}
-- ===== cuerpo de las pruebas (los módulos van en línea arriba: MODS.<nombre>; EXPECT = esperados de Python resolver2) =====
local fails, checks = 0, 0
local function check(c, m) checks += 1; if not c then fails += 1; print("FALLA: " .. m) end end
local function cuenta(t) local n = 0; for _ in t do n += 1 end; return n end
local function cerca(a, b) return math.abs(a - b) < 1e-6 end

local DM, DR, DF, DE = MODS.ZonaMuelleData, MODS.ZonaMiradorData, MODS.ZonaFosoData, MODS.ZonaCamaraEcoData
local L = MODS.Lobby2Logica
local S = MODS.StoryData
local DATOS = { muelle = DM, mirador = DR, foso = DF, eco = DE }

-- 1. datos
check(#DM.parts == DM.PARTES and DM.PARTES == 438, "muelle partes " .. #DM.parts)
check(#DR.parts == DR.PARTES and DR.PARTES == 321, "mirador partes " .. #DR.parts)
check(#DF.parts == DF.PARTES and DF.PARTES == 618, "foso partes " .. #DF.parts)
check(#DE.parts == DE.PARTES and DE.PARTES == 1109, "eco partes " .. #DE.parts)
check(#DM.anclas == 26 and #DR.anclas == 28 and #DF.anclas == 32 and #DE.anclas == 36, "anclas " .. #DM.anclas .. "/" .. #DR.anclas .. "/" .. #DF.anclas .. "/" .. #DE.anclas)
local function porNombre(z) local m = {}; for _, a in z.anclas do check(m[a.name] == nil, "ancla repetida " .. a.name); m[a.name] = a end; return m end
local AM, AR, AF, AE = porNombre(DM), porNombre(DR), porNombre(DF), porNombre(DE)
for _, n in { "PuntoNPC_Diapason", "PuntoNPC_Diapason_Proa", "PuntoNPC_Lucero_Llegada", "Punto_Barca_Pasajeros", "Barca_Amarre", "Barca_Zarpa_Fin", "Diapason_Monumental", "Camara_PG_Muelle", "Camara_Proa", "VFX_Anillos_Diapason", "VFX_Estela_Barca" } do check(AM[n] ~= nil, "muelle ancla " .. n) end
for _, n in { "PuntoNPC_Barlovento", "Telescopio_Ojo", "Mira_Calderon", "Veleta", "Manga_Origen", "Antena_Punta", "Cartel_Pagina1", "Faro_Lampara", "Camara_PG_Mirador", "Camara_POV_Telescopio" } do check(AR[n] ~= nil, "mirador ancla " .. n) end
for _, n in { "Trampilla_Foso_Base", "PuntoNPC_Cantera", "PuntoNPC_Tictac", "Puerta_Eco", "Pasillo_Eco_Fin", "Plano_Marco", "Camara_PG_Galeria", "Camara_Escalera", "VFX_Gotera" } do check(AF[n] ~= nil, "foso ancla " .. n) end
for _, n in { "Eco_Entrada", "PuntoNPC_Concha_Eco", "Eco_Campana", "Eco_Mural_7", "Camara_PG_Eco", "Camara_Mural_7", "VFX_Eco_Anillos", "VFX_Silencio_Final" } do check(AE[n] ~= nil, "eco ancla " .. n) end
for i = 1, 5 do check(AM["Boya_" .. i] ~= nil and AR["Banderola_" .. i] ~= nil, "boya/banderola " .. i) end
for i = 1, 15 do check(AF["Farol_" .. i] ~= nil, "Farol_" .. i) end
for i = 1, 10 do check(AE["Atril_" .. i] ~= nil, "Atril_" .. i) end
for i = 1, 6 do check(AE["Eco_Mural_" .. i] ~= nil and AE["Camara_Mural_" .. i] ~= nil, "mural " .. i) end
-- contra StoryData
check(S.DESBLOQUEOS ~= nil and #S.PAGINAS == 10, "10 páginas")
local desb = {}
for _, d in S.DESBLOQUEOS do desb[d.id] = d end
for _, Z in { DM, DR, DF, DE } do check(desb[Z.ABRE] ~= nil, "DESBLOQUEOS tiene " .. Z.ABRE) end
check(desb.zona_muelle.cuando.completa == "concertino_mediodia" and desb.zona_mirador.cuando.completa == "concertino_mediodia", "muelle y mirador: concertino_mediodia")
check(desb.zona_foso.cuando.completa == "concertino_atardecer" and desb.zona_camara_eco.cuando.pagina == "plano", "foso: concertino_atardecer · eco: página plano")
check(S.PAGINAS[4].id == "plano", "página 4 = plano")
for _, b in DM.BOYAS do check(S.NIVELES[b.nivel] ~= nil and S.NIVELES[b.nivel].golem == b.golem and S.NIVELES[b.nivel].act == 3, "boya " .. b.n .. " = capítulo del Acto III") end
for _, v in DR.VIENTOS do check(S.NIVELES[v.nivel] ~= nil and S.NIVELES[v.nivel].golem == v.golem and S.NIVELES[v.nivel].act == 5, "viento " .. v.n .. " = capítulo del Acto V") end
for e = 0, 5 do check(cerca(DR.ESCALAS[e + 1], S.CALDERON_ESCALA[e]), "ESCALAS mirador = CALDERON_ESCALA[" .. e .. "]") end
check(#DF.FAROLES == 15 and #DE.ATRILES == 10 and #DE.MURALES == 7, "15 faroles · 10 atriles · 7 murales")
-- listas completas, est por item, flags válidos, grupos móviles definidos
local function revisa(Z, nombre, listas)
	local vistos: { [string]: { [number]: number } } = {}
	local mueve: { [string]: number } = {}
	for _, p in Z.parts do
		check(#p.center == 3 and #p.size == 3 and #p.rot == 3, nombre .. " campos " .. p.name)
		if p.lista then
			vistos[p.lista] = vistos[p.lista] or {}
			vistos[p.lista][p.n] = (vistos[p.lista][p.n] or 0) + 1
			check(listas[p.lista] ~= nil, nombre .. " lista conocida " .. p.lista)
			if p.est then check(#p.est.c == 2, nombre .. " est de lista con 2 items: " .. p.name) end
		end
		if p.lista and p.desde then check(p.desde <= 1, nombre .. " desde de un item de lista debe ser 0 o 1: " .. p.name) end
		if p.flag then check(p.flag == "plano" or p.flag == "finalb", nombre .. " flag " .. p.flag) end
		if p.sinflag then check(p.sinflag == "plano" or p.sinflag == "finalb", nombre .. " sinflag " .. p.sinflag) end
		if p.est and not p.lista then check(#p.est.c == 6, nombre .. " est de 6 estados: " .. p.name) end
		if p.mueve then mueve[p.mueve] = (mueve[p.mueve] or 0) + 1 end
		check(p.desde == nil or p.hasta == nil or p.desde <= p.hasta, nombre .. " desde<=hasta " .. p.name)
	end
	for l, n in listas do
		for i = 1, n do check(vistos[l] ~= nil and vistos[l][i] ~= nil, nombre .. " lista " .. l .. " tiene el item " .. i) end
	end
	return mueve
end
local mM = revisa(DM, "muelle", { boyas = 5 }); revisa(DR, "mirador", { vientos = 5 }); local mF = revisa(DF, "foso", { faroles = 15 }); revisa(DE, "eco", { paginas = 10 })
check(mM[DM.ZARPA.grupo] ~= nil and mM[DM.ZARPA.grupo] > 100, "grupo barca " .. tostring(mM.barca))
check(mF[DF.PUERTA.grupo] ~= nil and mF[DF.PUERTA.grupo] >= 7, "grupo puerta " .. tostring(mF.puerta))

-- 2. lógica pura
local p0 = { color = "#111111", material = "Wood" }
check(L.aspecto(p0, { abierta = true, estado = 0 }).visible, "visible por defecto")
check(not L.aspecto(p0, { abierta = false, estado = 0 }).visible, "zona cerrada oculta")
check(L.aspecto({ color = "#111111", material = "Wood", siempre = true }, { abierta = false, estado = 0 }).visible, "siempre se ve con la zona cerrada")
check(not L.aspecto({ color = "#1", material = "Wood", desde = 2 }, { abierta = true, estado = 1 }).visible and L.aspecto({ color = "#1", material = "Wood", desde = 2 }, { abierta = true, estado = 2 }).visible, "desde")
check(L.aspecto({ color = "#1", material = "Wood", hasta = 1 }, { abierta = true, estado = 1 }).visible and not L.aspecto({ color = "#1", material = "Wood", hasta = 1 }, { abierta = true, estado = 2 }).visible, "hasta")
check(not L.aspecto({ color = "#1", material = "Wood", flag = "plano" }, { abierta = true, estado = 0, flags = {} }).visible and L.aspecto({ color = "#1", material = "Wood", flag = "plano" }, { abierta = true, estado = 0, flags = { plano = true } }).visible, "flag")
check(L.aspecto({ color = "#1", material = "Wood", sinflag = "finalb" }, { abierta = true, estado = 0, flags = {} }).visible and not L.aspecto({ color = "#1", material = "Wood", sinflag = "finalb" }, { abierta = true, estado = 0, flags = { finalb = true } }).visible, "sinflag")
check(not L.aspecto({ color = "#1", material = "Wood", oculto = true, rol = "anillo" }, { abierta = true, estado = 0 }).visible and L.aspecto({ color = "#1", material = "Wood", oculto = true, rol = "anillo" }, { abierta = true, estado = 0 }, { anillo = true }).visible, "oculto + rol")
check(not L.aspecto({ color = "#1", material = "Wood", rol = "tapon" }, { abierta = true, estado = 0, ocultar = { tapon = true } }).visible, "ocultar rol")
local pl = { color = "#222222", material = "Fabric", lista = "faroles", n = 3, est = { c = { "#222222", "#FFE2A8" }, m = { "Fabric", "Neon" } }, luz = { desde = 1 } }
local a0 = L.aspecto(pl, { abierta = true, estado = 5, items = { faroles = {} } })
local a1 = L.aspecto(pl, { abierta = true, estado = 0, items = { faroles = { [3] = 1 } } })
check(a0.color == "#222222" and a0.material == "Fabric" and not a0.luz, "item apagado")
check(a1.color == "#FFE2A8" and a1.material == "Neon" and a1.luz, "item encendido (independiente del estado global)")
local pe = { color = "#000001", material = "Slate", est = { c = { "#A", "#B", "#C" }, t = { 0, 0.5, 0.5 } } }
check(L.aspecto(pe, { abierta = true, estado = 1 }).color == "#B" and L.aspecto(pe, { abierta = true, estado = 5 }).color == "#C" and L.aspecto(pe, { abierta = true, estado = 1 }).transparencia == 0.5, "est por estado y el último se repite")

-- 3. cruce con Python (resolver2): mismas Parts visibles, luces y colores
local DZ = { muelle = DM, mirador = DR, foso = DF, eco = DE }
for i, e in EXPECT do
	local ctx = { abierta = e.abierta, estado = e.estado, items = e.items, flags = e.flags, ocultar = e.ocultar }
	local vis, luz, crc = 0, 0, 0
	for _, p in DZ[e.zona].parts do
		local a = L.aspecto(p, ctx, e.mostrar)
		if a.visible then
			vis += 1
			if p.luz ~= nil and a.luz then luz += 1 end
			local s = 0
			for k = 1, #a.color do s += string.byte(string.upper(string.sub(a.color, k, k))) end
			crc += s + 7 * #a.material + math.floor(1000 * a.transparencia)
		end
	end
	local tag = string.format("[%d] %s estado %d abierta %s", i, e.zona, e.estado, tostring(e.abierta))
	check(vis == e.vis, tag .. ": visibles Lua " .. vis .. " ≠ Python " .. e.vis)
	check(luz == e.luz, tag .. ": luces Lua " .. luz .. " ≠ Python " .. e.luz)
	check(crc == e.crc, tag .. ": firma de color/material/transparencia distinta")
end

-- 4. progreso -> estados (umbrales de StoryData)
local function progreso(hasta: string?, paginas: { string }?, faroles: any?)
	local p: any = {}
	if hasta then
		for _, id in S.ORDEN do
			p[id] = { done = true }
			if id == hasta then break end
		end
	end
	if paginas or faroles then
		p._story = { pages = {}, faroles = faroles }
		for _, id in paginas or {} do p._story.pages[id] = true end
	end
	return p
end
local TODAS = {}
for _, pg in S.PAGINAS do table.insert(TODAS, pg.id) end
local function est(p: any) return L.desdeProgreso(S, p, DATOS) end
local e0 = est(progreso(nil))
check(e0.estado == 0 and cuenta(e0.abiertas) >= 2 and not e0.abiertas.zona_muelle and not e0.abiertas.zona_mirador and not e0.abiertas.zona_foso and not e0.abiertas.zona_camara_eco, "sin progreso: ninguna zona de Lobby 2 abierta")
local e2 = est(progreso("concertino_mediodia"))
check(e2.estado == 2 and e2.abiertas.zona_muelle and e2.abiertas.zona_mirador and not e2.abiertas.zona_foso, "concertino_mediodia abre Muelle y Mirador (estado 2), no el Foso")
check(est(progreso("selva_inquieta")).abiertas.zona_muelle ~= true, "un capítulo del Acto II no basta")
local e3 = est(progreso("concertino_atardecer"))
check(e3.estado == 3 and e3.abiertas.zona_foso and not e3.abiertas.zona_camara_eco and not e3.flags.plano, "concertino_atardecer abre el Foso (estado 3); la Cámara sigue cerrada")
local e3b = est(progreso("bahia_de_la_playa"))
check(e3b.items.boyas[1] == 1 and e3b.items.boyas[2] == 0 and e3b.estado == 2, "boya 1 con un capítulo del Acto III (estado sigue en 2)")
local e4 = est(progreso("concertino_foso", { "plano" }, 15))
check(e4.estado == 4 and e4.abiertas.zona_camara_eco and e4.flags.plano and not e4.flags.finalb and e4.nFaroles == 15 and e4.nPaginas == 1, "estado 4 con la página plano: Cámara abierta, 15 faroles")
check(est(progreso("concertino_atardecer", { "plano" })).abiertas.zona_camara_eco == true, "la página plano abre la Cámara aunque sea en el estado 3")
check(est(progreso(nil, { "plano" })).abiertas.zona_camara_eco == true, "…y por sí sola (condición dura = la página)")
check(est(progreso("concertino_atardecer", nil, { [1] = true, [5] = true })).nFaroles == 2 and est(progreso("concertino_atardecer", nil, 3)).items.faroles[3] == 1 and est(progreso("concertino_atardecer", nil, 3)).items.faroles[4] == nil, "faroles como tabla o como contador")
check(est(progreso("concertino_atardecer", nil, 99)).nFaroles == 15, "faroles saturan en 15")
local e5 = est(progreso("gran_concertino", TODAS))
check(e5.estado == 5 and e5.nPaginas == 10 and not e5.flags.finalb and cerca(e5.calderon, 0), "Acto V completo con 10 páginas pero sin la_ultima_nota: aún sin Final B")
for n = 1, 10 do check(e5.items.paginas[n] == 1, "página " .. n) end
local eB = est(progreso("la_ultima_nota", TODAS))
check(eB.flags.finalb and eB.estado == 5, "la_ultima_nota + 10 páginas = Final B")
local eC = est(progreso("la_ultima_nota", { "cartel", "bota" }))
check(not eC.flags.finalb and eC.nPaginas == 2, "con 2 páginas no hay Final B")
check(e5.items.vientos[5] == 1 and e3.items.vientos[1] == 0 and e5.items.boyas[5] == 1, "vientos y boyas por capítulo")
check(cerca(e3.calderon, 0.4) and cerca(e2.calderon, 0.6), "escala del Calderón por estado")

-- 5. construcción
local function inst(z, nombre) for _, r in z.partes do if r.inst.Name == nombre then return r end end; error("falta " .. nombre) end
local function esNombre(n, pre) return n == pre or (n:sub(1, #pre + 1) == pre .. "_" and tonumber(n:sub(#pre + 2)) ~= nil) end
local function insts(z, nombre) local out = {}; for _, r in z.partes do if esNombre(r.inst.Name, nombre) then table.insert(out, r) end end; return out end
local function visibles(z) local n = 0; for _, r in z.partes do if r.vis then n += 1 end end; return n end
local function luces(z) local n = 0; for _, r in z.partes do for _, l in r.luces do if l.Enabled then n += 1 end end end; return n end
local function loc(z, r) return z.marco:ToObjectSpace(r.inst.CFrame).p end
local CL = MODS.ConstruirLobby2
local lobby = CL.construir(CFrame.new(0, 0, 0), workspace)
check(workspace:FindFirstChild("Lobby2") ~= nil and #workspace:GetChildren() == 1, "Lobby2 colgado del workspace")
for k, n in { muelle = 438, mirador = 321, foso = 618, eco = 1109 } do check(#lobby[k].partes == n and lobby[k].modelo:GetAttribute("Partes") == n, "partes construidas " .. k) end
check(cuenta(CL.anclas(lobby)) == 26 + 28 + 32 + 36 - 3, "anclas únicas entre zonas (" .. cuenta(CL.anclas(lobby)) .. ")")
check(CL.ancla(lobby, "Camara_PG_Foso") == nil and CL.ancla(lobby, "Camara_PG_Galeria") ~= nil and CL.ancla(lobby, "Veleta") ~= nil and CL.ancla(lobby, "Atril_10") ~= nil, "CL.ancla")
-- estado inicial: cerrado. Solo la Torre y lo «siempre» del Mirador se ven
check(visibles(lobby.muelle) == 0 and visibles(lobby.foso) == 0 and visibles(lobby.eco) == 0, "zonas cerradas: nada visible")
local sMir = 0
for _, p in DR.parts do if p.siempre and not (p.hasta ~= nil and 0 > p.hasta) and not (p.desde ~= nil and 0 < p.desde) then sMir += 1 end end
check(visibles(lobby.mirador) == sMir and sMir > 20, "mirador cerrado: solo la torre (" .. sMir .. ")")
check(luces(lobby.muelle) == 0 and luces(lobby.foso) == 0 and luces(lobby.eco) == 0, "sin luces con las zonas cerradas")
check(not lobby.foso.partes[1].inst.CanCollide and not lobby.muelle.partes[1].inst.CanCollide, "cerrada: sin colisión")
-- APIs a mano
CL.abrir(lobby, "muelle", true); CL.Muelle.estado(lobby, 3)
check(visibles(lobby.muelle) > 300, "muelle abierto")
local fa = insts(lobby.muelle, "Farolillo_Cuerpo")
check(#fa == 5 and fa[1].inst.Material ~= "Neon", "farolillos apagados")
CL.Muelle.boya(lobby, 2, true)
check(fa[2].inst.Material == "Neon" and fa[2].luces[1].Enabled and fa[1].inst.Material ~= "Neon" and not fa[1].luces[1].Enabled, "boya 2 encendida, 1 no")
CL.Muelle.boya(lobby, 2, false); check(fa[2].inst.Material ~= "Neon", "boya 2 apagada")
local anillo = insts(lobby.muelle, "Anillo_Vibracion")[1]
check(anillo.inst.Transparency == 1, "anillos ocultos"); CL.Muelle.afinar(lobby, true); check(anillo.inst.Transparency < 1, "afinar(true)"); CL.Muelle.afinar(lobby, false); check(anillo.inst.Transparency == 1, "afinar(false)")
local casco = inst(lobby.muelle, "Casco_Alto"); local l0 = loc(lobby.muelle, casco)
CL.Muelle.zarpar(lobby, 0.5); check(cerca(loc(lobby.muelle, casco).Z, l0.Z - 35) and cerca(loc(lobby.muelle, casco).X, l0.X) and cerca(loc(lobby.muelle, casco).Y, l0.Y), "zarpar 0.5 mueve la barca -35")
CL.Muelle.zarpar(lobby, 1); check(cerca(loc(lobby.muelle, casco).Z, l0.Z + DM.ZARPA.dz), "zarpar 1 = dz " .. DM.ZARPA.dz)
CL.Muelle.zarpar(lobby, 0); check(cerca(loc(lobby.muelle, casco).Z, l0.Z), "zarpar 0 devuelve la barca")
local con = CL.Muelle.animarZarpa(lobby, 0.0001)
local t0 = os.clock(); while os.clock() - t0 < 0.01 do end
PASO(); PASO()
check(cerca(lobby.muelle.ctx.zarpe, 1) and cerca(loc(lobby.muelle, casco).Z, l0.Z + DM.ZARPA.dz), "animarZarpa termina en 1")
CL.Muelle.zarpar(lobby, 0)
-- mirador
CL.abrir(lobby, "mirador", true); CL.Mirador.estado(lobby, 1)
check(inst(lobby.mirador, "Suelo_Viejo").inst.Transparency < 1 and inst(lobby.mirador, "Suelo_Tabla").inst.Transparency == 1, "mirador estado 1: plataforma vieja")
CL.Mirador.estado(lobby, 2)
check(inst(lobby.mirador, "Suelo_Viejo").inst.Transparency == 1 and inst(lobby.mirador, "Suelo_Tabla").inst.Transparency < 1, "mirador estado 2: tablas del mirador, plataforma vieja fuera")
local vel = lobby.mirador.porRol.veleta[1]; check(vel.inst.Transparency == 1, "Barlovento/veleta desde el estado 4")
CL.Mirador.estado(lobby, 4); check(vel.inst.Transparency < 1, "veleta visible en el estado 4")
local piv = AR.Veleta.pos; local v0 = loc(lobby.mirador, vel)
CL.Mirador.viento(lobby, 90, 0)
local dx, dz = v0.X - piv[1], v0.Z - piv[3]
local v1 = loc(lobby.mirador, vel)
check(cerca(v1.Y, v0.Y) and cerca(v1.X - piv[1], dx * math.cos(math.rad(90)) + dz * math.sin(math.rad(90))) and cerca(v1.Z - piv[3], -dx * math.sin(math.rad(90)) + dz * math.cos(math.rad(90))), "veleta gira 90° alrededor de su pivote")
local manga = lobby.mirador.porRol.manga[1]; local m0 = loc(lobby.mirador, manga)
check(cerca(m0.X, manga.d.center[1]) and cerca(m0.Z, manga.d.center[3]), "manga sin giro conserva su sitio")
CL.Mirador.viento(lobby, 0, 0); check(cerca(loc(lobby.mirador, vel).X, v0.X) and cerca(loc(lobby.mirador, vel).Z, v0.Z), "viento 0 devuelve la veleta")
local ban = insts(lobby.mirador, "Banderola")
check(#ban == 20 and ban[1].vis, "banderolas (5 × 4 tiras) visibles con la zona abierta"); CL.Mirador.banderola(lobby, 3, true)
local lit = 0; for _, r in lobby.mirador.porLista.vientos[3] do if r.inst.Color ~= "#A29C95" then lit += 1 end end
check(lit == 4 and lobby.mirador.porLista.vientos[2][1].inst.Color == "#A29C95", "banderola 3 coloreada (4 tiras), la 2 sigue gris")
-- foso
CL.abrir(lobby, "foso", true); CL.Foso.estado(lobby, 3)
check(inst(lobby.foso, "Techo_Fieltro").inst.Transparency < 1 and inst(lobby.foso, "Boveda_Costilla").inst.Transparency == 1, "foso estado 3: techo de fieltro")
CL.Foso.estado(lobby, 4)
check(inst(lobby.foso, "Techo_Fieltro").inst.Transparency == 1 and inst(lobby.foso, "Boveda_Costilla").inst.Transparency < 1 and inst(lobby.foso, "Estrella").inst.Transparency < 1, "foso estado 4: el fieltro se derrite, bóveda de estrellas")
check(not inst(lobby.foso, "Puerta_Hoja").vis and inst(lobby.foso, "Muro_Falso").vis, "sin plano: muro liso")
local far = lobby.foso.porLista.faroles
CL.Foso.farol(lobby, 15, true); check(far[15][1].luces ~= nil and inst(lobby.foso, "Farol_Cuerpo").inst.Material ~= "Neon", "farol 1 sigue apagado"); local c15 = nil
for _, r in far[15] do if r.d.name:find("Farol_Cuerpo") then c15 = r end end
check(c15 ~= nil and c15.inst.Material == "Neon" and c15.luces[1].Enabled, "farol 15 encendido")
CL.Foso.plano(lobby, true)
local hoja = inst(lobby.foso, "Puerta_Hoja")
check(hoja.vis and not inst(lobby.foso, "Muro_Falso").vis and inst(lobby.foso, "Pasillo_Suelo").vis and inst(lobby.foso, "Plano_Papel").vis, "con plano: puerta, pasillo y plano en el atril")
local h0 = loc(lobby.foso, hoja)
CL.Foso.puerta(lobby, 1); check(cerca(loc(lobby.foso, hoja).Y, h0.Y + DF.PUERTA.dy) and cerca(loc(lobby.foso, hoja).Z, h0.Z), "puerta abierta: sube dy")
local pauta = insts(lobby.foso, "Puerta_Pauta")[1]; check(cerca(loc(lobby.foso, pauta).Y, pauta.d.center[2] + DF.PUERTA.dy), "las pautas suben con la hoja")
CL.Foso.puerta(lobby, 0); check(cerca(loc(lobby.foso, hoja).Y, h0.Y), "puerta cerrada")
local conP = CL.Foso.animarPuerta(lobby, true); t0 = os.clock(); while os.clock() - t0 < 0.01 do end
check(conP ~= nil, "animarPuerta devuelve conexión"); CL.Foso.puerta(lobby, 0)
check(inst(lobby.foso, "Suelo_Losa").inst.CanCollide and inst(lobby.foso, "Escalon").inst.CanCollide == true, "suelo y escalones con colisión")
check(not inst(lobby.foso, "Estrella").inst.CanCollide and not inst(lobby.foso, "Juego_Ficha").inst.CanCollide, "decorado sin colisión")
-- eco
CL.abrir(lobby, "eco", true); CL.Eco.estado(lobby, 4)
check(visibles(lobby.eco) > 800, "eco abierto " .. visibles(lobby.eco))
check(inst(lobby.eco, "Mural7_Lienzo").vis and not inst(lobby.eco, "Mural7_Fondo").vis and inst(lobby.eco, "Campana_Cupula").inst.Color ~= "#E2B84A", "sin Final B: mural 7 cubierto y campana de fieltro")
local pg = lobby.eco.porLista.paginas
local function pagina(n) for _, r in pg[n] do if esNombre(r.d.name, "Atril_Pagina") then return r end end; error("sin página") end
check(pagina(4).inst.Material ~= "Neon" and not pagina(4).luces[1].Enabled, "atril 4 vacío")
CL.Eco.pagina(lobby, 4, true); check(pagina(4).inst.Material == "Neon" and pagina(4).luces[1].Enabled and pagina(5).inst.Material ~= "Neon", "página 4 colocada")
local renglones = 0; for _, r in pg[4] do if esNombre(r.d.name, "Atril_Renglon") and r.vis then renglones += 1 end end
check(renglones == 3, "los 3 renglones de la página 4 aparecen")
CL.Eco.finalB(lobby, true)
check(not inst(lobby.eco, "Mural7_Lienzo").vis and inst(lobby.eco, "Mural7_Fondo").vis and inst(lobby.eco, "Campana_Badajo").vis and inst(lobby.eco, "Atril_Director").vis, "Final B: mural 7, badajo y atril del director")
local cup = {}; for _, r in lobby.eco.porRol.campana do if esNombre(r.d.name, "Campana_Cupula") and r.vis then table.insert(cup, r) end end
check(#cup == 1 and cup[1].inst.Color == "#E2B84A", "una sola cúpula visible: la dorada")
local ca = insts(lobby.eco, "Campana_Cadena")[1]; local cp = loc(lobby.eco, ca)
CL.Eco.campana(lobby, 6); CL.Eco.campana(lobby, 0); check(cerca(loc(lobby.eco, ca).Y, cp.Y) and cerca(loc(lobby.eco, ca).Z, cp.Z), "campana(0) deja la campana en reposo")
local an = lobby.eco.porRol.anillo[1]; check(an.inst.Transparency == 1, "anillos del eco ocultos"); CL.Eco.anillos(lobby, true); check(an.inst.Transparency < 1, "anillos del eco visibles")

-- 6. aplicarProgreso extremo a extremo (mismo resultado que los esperados de Python)
local lb = CL.construir(CFrame.new(0, 0, 0), workspace)
local casos = {
	{ p = progreso(nil), z = { muelle = 0, foso = 0, eco = 0 }, estado = 0 },
	{ p = progreso("concertino_mediodia"), estado = 2 },
	{ p = progreso("concertino_atardecer"), estado = 3 },
	{ p = progreso("concertino_foso", { "plano" }, 15), estado = 4 },
	{ p = progreso("la_ultima_nota", TODAS, 15), estado = 5 },
}
for i, c in casos do
	local e = CL.aplicarProgreso(lb, c.p, S)
	check(e.estado == c.estado and lb.progreso == e, "aplicarProgreso estado " .. c.estado)
	for k, abre in { muelle = "zona_muelle", mirador = "zona_mirador", foso = "zona_foso", eco = "zona_camara_eco" } do
		check(lb[k].ctx.abierta == (e.abiertas[abre] == true) and lb[k].ctx.estado == c.estado, "ctx " .. k .. " caso " .. i)
	end
	if i == 1 then check(visibles(lb.muelle) == 0 and visibles(lb.foso) == 0 and visibles(lb.eco) == 0, "caso 1: cerradas") end
end
-- cruza el último caso (todo abierto, Final B) con el cálculo Python equivalente
local fin = { eco = nil :: any }
for _, e in EXPECT do if e.zona == "eco" and e.estado == 5 and e.flags.finalb and e.vis > 0 and next(e.mostrar) == nil then fin.eco = e end end
check(fin.eco ~= nil and visibles(lb.eco) == fin.eco.vis and luces(lb.eco) == fin.eco.luz, "aplicarProgreso final: cámara del Eco idéntica a Python (" .. visibles(lb.eco) .. " visibles)")
local fF = nil
for _, e in EXPECT do if e.zona == "foso" and e.estado == 5 and e.items.faroles and cuenta(e.items.faroles) == 15 and e.ocultar.tapon then fF = e end end
check(fF ~= nil and visibles(lb.foso) == fF.vis and luces(lb.foso) == fF.luz, "aplicarProgreso final: Foso idéntico a Python con 15 faroles (" .. visibles(lb.foso) .. ")")
check(lb.foso.ctx.puerta == 1 and not inst(lb.foso, "Pasillo_Tapon").vis, "plano: puerta abierta y tapón del pasillo fuera (la Cámara está abierta)")
local lc = CL.construir(CFrame.new(0, 0, 0), workspace); CL.aplicarProgreso(lc, progreso("concertino_foso", { "plano" }, 3), S)
check(inst(lc.foso, "Pasillo_Tapon").vis == false, "plano abre la Cámara y el tapón se quita")
local ld = CL.construir(CFrame.new(0, 0, 0), workspace); CL.aplicarProgreso(ld, progreso("concertino_atardecer", nil, 3), S)
check(inst(ld.foso, "Muro_Falso").vis and not inst(ld.foso, "Puerta_Hoja").vis and ld.foso.ctx.puerta == 0, "sin plano: muro falso")

-- 7. composición
local C = L.COMPOSICION
local lc2 = CL.construir(CFrame.new(0, 0, 0), workspace)
local b = lc2.foso.marco * Vector3.new(AF.Trampilla_Foso_Base.pos[1], AF.Trampilla_Foso_Base.pos[2], AF.Trampilla_Foso_Base.pos[3])
check(cerca(b.X, -11) and cerca(b.Y, 2.74) and cerca(b.Z, -9.5), "Trampilla_Foso_Base del Foso = Trampilla_Foso del Escenario (Lobby 1): " .. b.X .. "," .. b.Y .. "," .. b.Z)
local pe = lc2.foso.marco * Vector3.new(AF.Pasillo_Eco_Fin.pos[1], AF.Pasillo_Eco_Fin.pos[2], AF.Pasillo_Eco_Fin.pos[3])
local ee = lc2.eco.marco * Vector3.new(AE.Eco_Entrada.pos[1], AE.Eco_Entrada.pos[2], AE.Eco_Entrada.pos[3])
check(cerca(pe.X, ee.X) and cerca(pe.Y, ee.Y) and cerca(pe.Z, ee.Z), "la Cámara del Eco encaja en el pasillo del Foso")
local dirM = lc2.mirador.marco:VectorToWorldSpace(Vector3.new(0, 0, -1))
local tx, tz = 0 - lc2.mirador.marco.p.X, -85 - lc2.mirador.marco.p.Z
local ln = math.sqrt(tx * tx + tz * tz)
check((dirM.X * tx + dirM.Z * tz) / ln > 0.999, "el Mirador mira al Calderón (0, 42, -85)")
local dirU = lc2.muelle.marco:VectorToWorldSpace(Vector3.new(0, 0, 1))
check(dirU.X > 0.99, "el Muelle mira a la plaza (+Z local = +X mundo)")

print(string.format("lobby2: %d comprobaciones, %d fallas", checks, fails))
if fails > 0 then error("fallas: " .. fails) end
