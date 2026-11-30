--[[
	Lobby
	El hub donde los jugadores se encuentran con su avatar antes de jugar:
	un PARQUE MUSICAL (rehecho el 05/10/2026, ver README "El lobby, un
	parque"). Todo a ras del cesped:

	  - la PLAZA DEL TOCADISCOS en el centro, enmarcada por setos con
	    flores, con el tutorial y el cofre diario;
	  - cinco SALAS en parcelas, cada una con su edificio: la Tienda
	    (norte), el Escenario de musica (este), el Pabellon del desafio y
	    el Taller (sur) y el Templo de la fama (oeste), unidas a la plaza
	    por calles con bordillo y farolas;
	  - cuatro JARDINES en las esquinas, por senderos de grava: la fuente,
	    el lago con su muelle, el picnic y el molino con sus girasoles;
	  - alrededor, el cesped con franjas de corte y matices, prados de
	    flores, matas y rocas, y una avenida de arboles que cierra el
	    parque. En el cielo y el horizonte (los arma cada cliente): nubes
	    grandes, globos, pajaros y montanas.

	Los mundos ya no tienen sala: los niveles se juegan desde el menu (y el
	tutorial, desde el centro de la plaza).

	Todo va sobre una rejilla de U studs: (gx, gy) de 0 a 40, con el centro
	de la plaza en (20, 20). El servidor arma lo que se pisa y lo que no se
	mueve (build); cada cliente arma lo que se mueve y lo lejano
	(buildLife). Lo animado nunca viaja por la red. Los amigos que pasean
	(LobbyNPCs) andan por el grafo de Lobby.WALKERS.

	Vive lejos del origen en horizontal (no en altura: la Atmosphere de
	Roblox se adelgaza al subir y el cielo se vuelve azul), para no cruzarse
	con los niveles, que cada cliente construye en el origen hacia +X +Z.
]]

local Config = require(script.Parent.Config)
local Scenery = require(script.Parent.Scenery)
local PathBuilder = require(script.Parent.PathBuilder)
local Decor = require(script.Parent.Decor)
-- (21/11/2026) lo nuevo de las 8 zonas (escenas, túneles, árboles de selva)
local BiomasVida = require(script.Parent.BiomasVida)
local PueblosZonas = require(script.Parent.PueblosZonas)
local Chart = require(script.Parent.Chart)

local Lobby = {}
-- (29/11/2026) la Caverna: el piso de abajo (sus grutas, para los minijuegos)
local Caverna = require(script.Parent:WaitForChild("Caverna"))

--[[
	Lejos del origen, que es donde se construyen y se juegan los niveles.
	Estaba a 3676 studs y en el editor asomaba por el horizonte (el terreno
	de las zonas no se puede esconder solo en una pantalla); y un nivel
	largo podia acabar llegando. Desde el 10/10/2026 esta a unos 12700.
]]
Lobby.ORIGIN = Vector3.new(-9000, 0, -9000)

-- Lado de una celda de la rejilla, en studs. 40 celdas = 240 studs de
-- punta a punta: grande, pero con el boton Jugar nadie tiene que caminar.
Lobby.U = 6
Lobby.WALK_WIDTH = 2 -- en celdas

--[[
	Los mundos (temas) de los niveles. Ya no tienen sala en el lobby: sirven
	para agrupar niveles (menu, logros) y dan los colores de la linea viva.
]]
Lobby.WORLDS = {
	{ id = "primavera", label = "Montañas y primavera" },
	{ id = "desierto", label = "Desierto" },
	{ id = "nieve", label = "Nieve" },
}

--[[
	LA ZONA DE LOS MUNDOS (06/10/2026): al norte, pasada la avenida, por un
	sendero desde detras de la Tienda. Una plaza redonda con tres PORTALES
	en arco, uno por mundo, cada uno tematizado; pisar el circulo de un
	portal abre los niveles oficiales de su mundo. `angle`: donde va en el
	arco (grados; 0 es el del fondo).
]]
Lobby.WORLD_ZONE = { at = { 20, -17 }, pathFrom = { 20, 0.6 }, radius = 32 }
Lobby.PORTALS = {
	-- (04/11/2026: colores de portal menos chillones)
	{ id = "primavera", label = "MONTAÑAS Y PRIMAVERA", angle = -48, color = Color3.fromRGB(150, 196, 128) },
	{ id = "desierto", label = "DESIERTO", angle = 0, color = Color3.fromRGB(222, 160, 90) },
	{ id = "nieve", label = "NIEVE", angle = 48, color = Color3.fromRGB(132, 178, 216) },
}

--[[
	Las salas: su rectangulo en la rejilla, que son y sus colores (suelo,
	pared, acento).
]]
local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end
Lobby.ROOMS = {
	{ id = "plaza", kind = "plaza", rect = { 14, 14, 26, 26 } },
	-- La tienda creció (03/11/2026): una cabaña de madera en 84 x 63 studs.
	-- Hacia la derecha no cabe (el lago); crece hacia la izquierda y hacia
	-- la plaza, y su calle se movió con la puerta.
	{ id = "tienda", kind = "shop", label = "Tienda", rect = { 11.5, 0.5, 25.5, 11 },
		colors = { rgb(150, 120, 90), rgb(107, 68, 41), rgb(122, 35, 51) } },
	-- 03/11/2026, el gran rediseño: los colores de las salas pasan de
	-- pastel a tonos sobrios (ciruela, latón, verde azulado, piedra).
	-- (04/11/2026: el escenario, de madera y piedra; antes ciruela)
	-- (12/11/2026) El Escenario cambió su sitio con la cabaña de los
	-- donadores (lo pidió el dueño): ahora está detrás, al este (antes
	-- rect = { 31, 15, 39, 25 }, junto a la plaza; ahí va la cabaña).
	{ id = "baile", kind = "music", label = "Escenario", rect = { 40, 21.5, 47.5, 29 },
		colors = { rgb(120, 104, 86), rgb(107, 68, 41), rgb(196, 150, 70) } },
	-- (04/11/2026: el Desafío y el Taller crecieron; sus edificios se
	-- rehicieron, no solo de color.)
	{ id = "desafio", kind = "daily", label = "Desafío diario", rect = { 14, 31, 21, 41 },
		colors = { rgb(160, 132, 92), rgb(130, 96, 52), rgb(217, 164, 65) } },
	{ id = "taller", kind = "community", label = "Taller", rect = { 23, 31, 31, 40 },
		colors = { rgb(120, 104, 86), rgb(107, 68, 41), rgb(150, 110, 70) } },
	{ id = "fama", kind = "fame", label = "Salón de la fama", rect = { 1, 15, 9, 25 },
		colors = { rgb(140, 132, 124), rgb(58, 54, 62), rgb(217, 164, 65) } },
}

-- Las calles: rectangulos en la rejilla, de la plaza a cada sala.
Lobby.WALKS = {
	{ 17.5, 11, 19.5, 14 }, { 26, 19, 31, 21 }, { 16.5, 26, 18.5, 31 }, { 24.5, 26, 26, 31 }, { 9, 19, 14, 21 },
}

--[[
	Los jardines de las esquinas (no son salas: no se abre nada) y la
	esquina de la plaza de la que sale su sendero de grava.
]]
Lobby.GARDENS = {
	{ id = "fuente", at = { 6.5, 6.5 }, from = { 14, 14 } },
	-- (04/11/2026) el lago se fue a su propia zona, pasada la avenida y
	-- lejos de la tienda; su sendero sale de la avenida.
	{ id = "lago", at = { 47.5, -7.5 }, from = { 35, -5 } },
	{ id = "picnic", at = { 6.5, 33.5 }, from = { 14, 26 } },
	{ id = "molino", at = { 34, 34 }, from = { 26, 26 } },
}

--[[
	LA PUERTA DE LOS AMIGOS: una roca con una puertecita redonda junto al
	sendero de la fuente. Por ella salen y entran los amigos que pasean
	(LobbyNPCs), para que vayan variando. `at` es el centro de la roca,
	`front` el punto del paseo delante de la puerta y `path` donde su
	caminito se une al sendero.
]]
Lobby.DOOR = { at = { 9.2, 13.6 }, front = { 10.83, 11.97 }, path = { 11.4, 11.4 } }

-- Donde se aparece / desaparece un amigo: justo delante de la puerta.
function Lobby.doorway()
	local d = Lobby.DOOR
	local center = Lobby.at(d.at[1], d.at[2], 0)
	local front = Lobby.at(d.front[1], d.front[2], 0)
	return center + (front - center).Unit * 5.2
end

--[[
	LA TORRE DEL RITMO (parkour, 05/10/2026): al sur del pueblo, pasada la
	avenida, con su sendero de grava. Una columna de caramelo con una
	espiral de plataformas pastel alrededor (bloques, postes, pasarelas
	finas y una escalera de rejilla); arriba, la META con una nota dorada.
	Llegar arriba da notas (lo juzga el servidor: Minigames.parkour).
	`at` es el centro de la torre en la rejilla y `top` la altura de la
	meta. Lobby.PARKOUR_STEPS es el recorrido: { tipo, angulo, altura,
	radio }, angulo en grados desde el frente (la cara que mira a la plaza)
	y altura de la cara de arriba.
]]
Lobby.PARKOUR = { at = { 20, 55 }, top = 77, pathFrom = { 22, 31 } }
Lobby.PARKOUR_STEPS = {
	{ "pad", 0, 2, 17 },
	{ "pad", 40, 5.5, 15 },
	{ "post", 76, 9, 15 },
	{ "post", 110, 12.5, 15 },
	{ "pad", 148, 16, 15 },
	{ "small", 186, 19.5, 15 },
	{ "small", 222, 23, 15 },
	{ "beam", 268, 25, 15 },
	{ "pad", 312, 28.5, 15 },
	{ "truss", 348, 42, 15 },
	{ "rest", 382, 42, 15 },
	{ "post", 418, 45.5, 15 },
	{ "post", 452, 49, 15 },
	{ "post", 486, 52.5, 15 },
	{ "small", 522, 56, 15 },
	{ "pad", 568, 57, 17 },
	{ "small", 606, 60.5, 15 },
	{ "beam", 650, 63, 15 },
	{ "small", 694, 66.5, 15 },
	{ "post", 730, 70, 15 },
	{ "pad", 770, 73.5, 14 },
}

-- Donde esta la meta de la torre (el centro de su plataforma, encima).
function Lobby.parkourGoal()
	local p = Lobby.PARKOUR
	return Lobby.at(p.at[1], p.at[2], -0.25 + p.top + 1)
end

-- (18/11/2026) Donde está el puesto n de la torre (TorreArriba): el 1 es el
-- disco de siempre; los demás, sus losas. Lo usa el servidor para mirar
-- que estás de verdad allí.
function Lobby.parkourPuestoPos(n)
	if n == 1 then
		return Lobby.parkourGoal()
	end
	local TA = require(script.Parent:WaitForChild("TorreArriba"))
	local pu = TA.pasos().puestos[n]
	if not pu then
		return nil
	end
	local p = Lobby.PARKOUR
	local center = Lobby.at(p.at[1], p.at[2], Lobby.GRASS_TOP or -0.25)
	local toward = ((Lobby.ORIGIN - center) * Vector3.new(1, 0, 1)).Unit
	local right = Vector3.yAxis:Cross(toward)
	local frame = CFrame.fromMatrix(center, right, Vector3.yAxis, toward)
	local v = TA.local_(pu.ang, pu.y, pu.r)
	return (frame * CFrame.new(v.X, v.Y + 1, v.Z)).Position
end

-- Donde empieza: delante de la torre, mirando a ella.
function Lobby.parkourStart()
	local p = Lobby.PARKOUR
	local center = Lobby.at(p.at[1], p.at[2], 0)
	local toward = (Lobby.ORIGIN - center) * Vector3.new(1, 0, 1)
	local pos = center + toward.Unit * 24 + Vector3.new(0, 3.5, 0)
	return CFrame.lookAt(pos, Vector3.new(center.X, pos.Y, center.Z))
end

--[[
	LA PESCA (05/10/2026): en la punta del muelle del lago. `spot` es donde
	se para quien pesca y `water` donde cae el corcho, los dos en el marco
	del jardin del lago (z hacia la plaza, que es hacia donde va el
	muelle).
]]
Lobby.FISHING = { spot = 12, water = 1 }

--[[
	EL LAGO DE VERDAD (06/10/2026): agua de Terrain de Roblox, para nadar.
	LAKE.radius es el del agua; LAKE.depth, lo hondo (el suelo del parque
	tiene 24 de grueso y se le abre un agujero redondo, ver lakeWater).
]]
--[[
	(04/11/2026, el dueño: "el río donde se pesca es horrible, usa el agua
	real de Roblox, aléjalo de la tienda, hazle su propia zona, hazlo
	profundo y bien trabajado".) El agua queda en `surface` (3,75 por
	debajo del césped, con su orilla de arena: el agua de Terrain va en
	capas de 4) y baja en escalones hasta `depth` de hondo.
]]
-- (`surface` es donde se VE el agua: el terreno pinta la superficie 2 studs
-- por encima de la última celda llena, que acaba en surface - 2 = -4.)
Lobby.LAKE = { radius = 40, depth = 16, surface = -2 }

local function lakeFrame()
	local g
	for _, garden in ipairs(Lobby.GARDENS) do
		if garden.id == "lago" then
			g = garden
		end
	end
	local center = Lobby.at(g.at[1], g.at[2], -0.25)
	local toward = ((Lobby.ORIGIN - center) * Vector3.new(1, 0, 1)).Unit
	return center, toward
end

-- Donde se para quien pesca (a la altura del muelle) y donde cae el corcho.
function Lobby.fishSpot()
	local center, toward = lakeFrame()
	return center + toward * Lobby.FISHING.spot + Vector3.new(0, 1.1, 0)
end
function Lobby.fishWater()
	local center, toward = lakeFrame()
	return Vector3.new(0, Lobby.LAKE.surface + 0.15, 0) + (center + toward * Lobby.FISHING.water) * Vector3.new(1, 0, 1)
end

--[[
	Zonas del parque donde no cae ningun adorno al azar (arboledas,
	prados, rocas): la torre y su sendero. { centro en la rejilla, radio en
	celdas }.
]]
--[[
	LA ACADEMIA DEL EDITOR (05/10/2026): al oeste, pasada la avenida,
	detras del Templo de la fama, con su sendero. Un pabellon abierto con
	una pizarra grande, pupitres y el PROFE NOOB, que lo arma y lo anima
	el cliente (EditorTutor) en "TutorSpot" y explica el editor a fondo.
]]
Lobby.ACADEMY = { at = { -11, 24 }, pathFrom = { 0.5, 27 }, spot = { 7, 1, -4 } }

--[[
	El marco del pabellon (x a lo ancho, y arriba, z hacia la plaza) y
	donde va el profe, calculados de los datos y NO buscados en el mapa:
	con StreamingEnabled el pabellon (lejos de la plaza) todavia no ha
	llegado al cliente cuando arranca, y buscar TutorSpot daba nil (el
	profe no salia: lo vio el dueño el 05/10/2026).
]]
-- el marco de arriba (donde se construye; luego baja entera: Lobby.bajarATanda3)
local function academyFrameArriba()
	local a = Lobby.ACADEMY
	local center = Lobby.at(a.at[1], a.at[2], -0.25)
	local toward = ((Lobby.ORIGIN - center) * Vector3.new(1, 0, 1)).Unit
	return CFrame.fromMatrix(center, Vector3.yAxis:Cross(toward), Vector3.yAxis, toward), toward
end
-- (29/11/2026, tanda 3) lo que lleva la Academia de arriba a su gruta
function Lobby.bajadaAcademia()
	return Caverna.grutaFrame("academia", Lobby.ORIGIN) * academyFrameArriba():Inverse()
end
function Lobby.academyFrame()
	-- (29/11/2026) en la Caverna, en su gruta (el profe va ahí)
	-- (+Z del marco: hacia el centro de la cueva, como arriba hacia la plaza)
	local f = Lobby.bajadaAcademia() * academyFrameArriba()
	return f, f.ZVector
end

-- Donde se pone el profe: de pie junto a la pizarra, mirando a la plaza.
function Lobby.tutorSpot()
	local frame, toward = Lobby.academyFrame()
	local s = Lobby.ACADEMY.spot
	local p = (frame * CFrame.new(s[1], s[2], s[3])).Position
	return CFrame.lookAt(p, p + toward)
end

--[[
	LOS MINIJUEGOS DEL PARQUE: (19/11/2026) se quitaron Eco del ritmo,
	Baldosas locas y Lluvia de notas (el dueño: "te estoy preparando
	minijuegos buenos, de verdad"); el laberinto ya se había ido (en su sitio,
	la Galería). Lobby.MINIGAMES queda vacío para los nuevos. Sus sitios
	quedan de CÉSPED, reservados (Lobby.SITIOS_LIBRES: sin árboles ni adornos
	encima y sin sendero) hasta que lleguen.
]]
--[[
	(19/11/2026) LOS MINIJUEGOS NUEVOS del dueño (5, de uno en uno; paquetes
	en assets/minijuegos/). El primero, EL TAMBOR DEL COMPÁS, donde estaba Eco
	del ritmo: la zona (47 x 48 studs, Minijuegos/Tambor/ConstruirZonaTambor)
	se arma en gameFrame("tambor"); el juego, en el cliente (MinijuegoTambor).
	`reach` = hasta dónde llega su sendero (studs desde el centro, hacia la plaza).
]]
Lobby.MINIGAMES = {
	tambor = { at = { 55, 20 }, pathFrom = { 39.4, 20 }, radius = 5.5, reach = 21 },
	-- (19/11/2026) LA COMBA DE LOS GOLEMS (minijuego 2 de 5), donde estaba
	-- Baldosas locas: zona de 44 x 44 (Minijuegos/Comba/ConstruirZonaComba)
	comba = { at = { 45.5, 45.5 }, pathFrom = { 37.5, 37.5 }, radius = 7.5, reach = 23 },
	-- (28/11/2026) EL DUELO DE LÍNEAS (minijuego 3 de 5): el paquete lo ponía
	-- donde el Laberinto, pero allí está la Galería; su pista de 85 x 85 solo
	-- cabe en el prado de la antigua Lluvia de notas (el único claro tan grande
	-- del parque: comprobado con Play). Zona: Minijuegos/Duelo/ConstruirZonaDuelo
	-- (28/11/2026) un poco al sur y al este del prado de la Lluvia: en {35, 9}
	-- el palco y las gradas pisaban la cabaña de donadores y la tienda (la pista
	-- va girada 45°: sus torres de las esquinas llegan a ~60 studs del centro).
	-- Comprobado con Play: ninguna pieza se toca con nada del parque.
	duelo = { at = { 35.5, 6.5 }, pathFrom = { 26, 14 }, radius = 11, reach = 46 },
	-- (28/11/2026) LA ORQUESTA DEL GRANERO (minijuego 4 de 5): el paquete la
	-- ponía en el prado de la Lluvia (ahora del Duelo). Va en el prado entre la
	-- Galería de juegos y la Academia del Editor, con caminos a los dos lados.
	-- Comprobado con Play colocando la zona real (641 piezas): no toca nada.
	-- Zona de 51 x 58: Minijuegos/Orquesta/ConstruirZonaOrquesta
	orquesta = { at = { -5, 36.5 }, pathFrom = { 1.5, 32 }, radius = 5.5, reach = 40 },
	-- (28/11/2026) LA CAMPANERÍA (minijuego 5 de 5): el paquete la ponía en
	-- {55, 5.5}, pero allí pisa el camino de la puerta de una zona. Va en el
	-- prado entre el Tambor y el camino de la puerta de la Granja, mirando a la
	-- plaza; su sendero sale de ese camino. Comprobado con Play colocando la
	-- zona real (485 piezas): no toca nada. Zona de 37 x 36:
	-- Minijuegos/Campanas/ConstruirZonaCampanas
	campanas = { at = { 58, 30 }, pathFrom = { 50.8, 32.75 }, radius = 4.5, reach = 21 },
}
--[[
	(29/11/2026) LOS 5 MINIJUEGOS BAJAN A LA CAVERNA (tanda 2 del Campamento en
	dos pisos, PLAN_LOBBY_ARRIBA_ABAJO.md; el dueño: "sigue con todo"). Cada uno
	en su gruta (Caverna.GRUTAS, el mismo id): `cueva = true` hace que
	minigameAt / gameFrame den el sitio de abajo, sin sendero de grava arriba
	(abajo los caminos son de la cueva). Su sitio de arriba (`at`, `radius`)
	queda de césped LIBRE: ahí van el Escenario y el Gran Teclado (Fase 6).
]]
for _, id in ipairs({ "tambor", "comba", "duelo", "orquesta", "campanas" }) do
	Lobby.MINIGAMES[id].cueva = true
end
Lobby.SITIOS_LIBRES = {
	-- (28/11/2026) el prado de Lluvia de notas ya es del Duelo de Líneas
}
--[[
	(18/11/2026) LA GALERÍA DE JUEGOS, BAJO TIERRA. El dueño: "unos 20
	juegos de mesa ... un pasadizo subterráneo bien grande" en lugar del
	laberinto. En la superficie, una caseta de piedra y madera con el
	letrero; dentro, una escalera de dos tramos con descansillo que baja a
	una SALA grande (suelo en `floor`, techo en `ceil`, absolutos) con las
	quince mesas de los juegos nuevos (JuegosMesa). El terreno del parque
	llega a y = -16 y el disco de seguridad está entre -64 y -40: la sala
	queda en medio; solo se cava el terreno donde baja la escalera.
	Marco: el de los minijuegos (z hacia la plaza); la sala va hacia la
	plaza, de z = `hallZ0` a `hallZ0 + hallD`, y de ancho `hallW`.
]]
Lobby.GALERIA = {
	at = { -6.5, 46.5 }, pathFrom = { 3.5, 38.5 }, radius = 9.5,
	floor = -38, ceil = -17,
	-- (19/11/2026, el dueño: "muy poco espacio entre mesa y mesa") más grande
	hallW = 128, hallD = 100, hallZ0 = 4,
}
-- El centro de un minijuego, en el mundo (a ras del cesped).
function Lobby.minigameAt(id)
	-- (18/11/2026) la Galería (y "maze", el laberinto de antes, en su sitio)
	local g = Lobby.MINIGAMES[id] or ((id == "galeria" or id == "maze") and Lobby.GALERIA)
	if g.cueva then
		return Caverna.grutaFrame(id, Lobby.ORIGIN).Position
	end
	return Lobby.at(g.at[1], g.at[2], -0.25)
end

-- El marco de un minijuego (z hacia la plaza), como el de los edificios.
local function gameFrame(id)
	-- (29/11/2026) en la Caverna: el marco de su gruta (+Z al centro de la cueva)
	local g = Lobby.MINIGAMES[id]
	if g and g.cueva then
		return Caverna.grutaFrame(id, Lobby.ORIGIN)
	end
	local center = Lobby.minigameAt(id)
	local toward = ((Lobby.ORIGIN - center) * Vector3.new(1, 0, 1)).Unit
	return CFrame.fromMatrix(center, Vector3.yAxis:Cross(toward), Vector3.yAxis, toward)
end
Lobby.gameFrame = gameFrame


Lobby.ZONES = {
	{ at = Lobby.PARKOUR.at, radius = 6.5, pathFrom = Lobby.PARKOUR.pathFrom },
	-- (29/11/2026) la Academia bajó a la Caverna: su sitio de arriba, libre y sin sendero
	{ at = Lobby.ACADEMY.at, radius = 5.5 },
}
for id, g in pairs(Lobby.MINIGAMES) do
	-- (los que bajaron a la Caverna: su sitio de arriba, libre y sin sendero;
	-- el de la Comba ya no hace falta: ahí va un túnel de las líneas)
	if not (g.cueva and id == "comba") then
		table.insert(Lobby.ZONES, { at = g.at, radius = g.radius + 1.5, pathFrom = not g.cueva and g.pathFrom or nil })
	end
end
-- (19/11/2026) los sitios de los minijuegos quitados: césped libre, sin sendero
for _, s in ipairs(Lobby.SITIOS_LIBRES) do
	table.insert(Lobby.ZONES, { at = s.at, radius = s.radius })
end
table.insert(Lobby.ZONES, { at = Lobby.GALERIA.at, radius = Lobby.GALERIA.radius + 1.5, pathFrom = Lobby.GALERIA.pathFrom })
table.insert(Lobby.ZONES, { at = Lobby.WORLD_ZONE.at, radius = Lobby.WORLD_ZONE.radius / Lobby.U + 2, pathFrom = Lobby.WORLD_ZONE.pathFrom })

--[[
	EL CLUB DE JUEGOS DE MESA (07/10/2026): al suroeste, pasada la avenida.
	Una tarima redonda de madera con pergola y luces, y seis mesas con dos
	sillas cada una (Seat de Roblox: te sientas y juegas; saltar te
	levanta). Las reglas, en BoardGames; la partida, en BoardService; el
	tablero en pantalla, en BoardGamesUI.
	Cada mesa: `x`, `z` en el marco del club (z hacia la plaza), y su juego.
	El jugador 1 se sienta del lado -z de su mesa, el 2 del lado +z.
]]
-- (18/11/2026, el dueño: "se ve pequeño y estrecho... más grande, más
-- minijuegos") el club crece (radio 32 -> 42) y pasa de seis a OCHO mesas,
-- con dos de Reversi; en el centro, la estatua del caballo.
Lobby.CLUB = { at = { -5.5, -5.5 }, pathFrom = { 1.5, 1.5 }, radius = 42 }
Lobby.CLUB_TABLES = {
	{ id = "mesa1", game = "ajedrez", x = -27, z = -13 },
	{ id = "mesa2", game = "damas", x = -9, z = -13 },
	{ id = "mesa3", game = "reversi", x = 9, z = -13 },
	{ id = "mesa4", game = "ajedrez", x = 27, z = -13 },
	{ id = "mesa5", game = "cuatro", x = -27, z = 13 },
	{ id = "mesa6", game = "tres", x = -9, z = 13 },
	{ id = "mesa7", game = "reversi", x = 9, z = 13 },
	{ id = "mesa8", game = "cuatro", x = 27, z = 13 },
}
Lobby.TABLE_HEIGHT = 3.6
-- La superficie del tablero, sobre el suelo del club (la mesa mide
-- TABLE_HEIGHT + 1 y las casillas sobresalen un poco).
Lobby.BOARD_TOP = Lobby.TABLE_HEIGHT + 1.13
-- Lo que mide cada casilla en la mesa.
Lobby.CELL = { ajedrez = 0.9, damas = 0.9, cuatro = 1, tres = 2, reversi = 0.9 }
--[[
	(18/11/2026) LAS MESAS DE LA GALERÍA: los quince juegos nuevos
	(JuegosMesa), en tres filas de cinco. `x`, `z` en el marco de la sala
	(Lobby.galeriaFrame: su centro, z hacia la plaza). `sala = "galeria"`.
	Cada casilla mide lo que diga su juego (`celda`).
]]
local JM = require(script.Parent:WaitForChild("JuegosMesa"))
Lobby.GALERIA_TABLES = {}
do
	-- (19/11/2026) más separadas: 13 studs libres entre mesas de lado y ~15
	-- entre filas (antes 9), para que quepa más gente sin agobio
	local xs, zs = { -48, -24, 0, 24, 48 }, { -30, 0, 30 }
	for i, d in ipairs(JM.ORDEN) do
		local fila, col = math.floor((i - 1) / 5) + 1, (i - 1) % 5 + 1
		table.insert(Lobby.GALERIA_TABLES, { id = "galeria" .. i, game = d.id, x = xs[col], z = zs[fila], sala = "galeria" })
		Lobby.CELL[d.id] = d.celda
	end
end
-- (29/11/2026) el Club bajó a la Caverna: su sitio de arriba, libre y sin sendero
table.insert(Lobby.ZONES, { at = Lobby.CLUB.at, radius = Lobby.CLUB.radius / Lobby.U + 1.5 })

--[[
	LA CABAÑA DE LOS DONADORES (12/11/2026). El dueño preparó el diseño (una
	cabaña de troncos con el tablero TOP DONADORES, un podio de tres y un
	atril para donar; ServerScriptService.LeaderboardCabana). El tablero
	mira a la plaza. El servidor (LobbyService) la coloca en donorFrame y
	rellena el tablero.
	(12/11/2026, 2ª) El dueño: "está algo lejos, la idea es que sea notoria
	para todos". Estaba al oeste, pasada la avenida (a 252 studs del
	centro); ahora en el hueco libre más cercano a la plaza (buscado en
	Studio con el lobby armado: ~150 studs), al este, junto al Escenario y
	Luego el dueño: "¿podemos cambiar de posición el escenario a la del
	donadores?". La cabaña va en el sitio del Escenario, junto a la plaza y
	al final de su calle (la del este); el Escenario, detrás, con un
	sendero que rodea la cabaña por el sur. El mástil con el estandarte TOP
	DONADORES se queda (LobbyService).
]]
Lobby.DONORS = { at = { 35, 20 }, radius = 4.5 }
-- el sendero al Escenario, que rodea la cabaña por el sur (rejilla)
-- (29/11/2026) el Escenario bajó a la Caverna: sin su sendero de arriba
-- (antes { { 30.6, 20.6 }, { 30.8, 25.4 }, { 40.2, 25.4 } })
Lobby.STAGE_PATH = {}
table.insert(Lobby.ZONES, { at = Lobby.DONORS.at, radius = Lobby.DONORS.radius })
--[[
	(29/11/2026, TANDA 5 del Campamento en dos pisos; Fase 6 de la historia)
	EL ESCENARIO Y EL GRAN TECLADO (paquete de Grok: Historia/Lobby1): el
	Escenario de Doña Concha (6 estados), el arco de 25 teclas que rodea su
	platea y el Calderón en el cielo. Al ESTE, en el hueco que dejaron el
	Tambor, la Campanería y el Escenario de baile al bajar a la Caverna: entre
	los caminos de las puertas de la Granja (22,5°) y del Invierno (337,5°),
	con la espalda hacia el seto y el frente (las teclas) hacia la plaza.
	Mide unos 128 x 117; el Calderón (148 x 65) va sobre la platea, no detrás
	(detrás se salía de la cúpula). Su sitio, libre de árboles y tiendas.
]]
Lobby.ESCENARIO_HISTORIA = {
	grados = 0, radio = 230, calderon = { 0, 46, 40 },
	-- (30/11/2026) el sendero de grava desde la esquina de la plaza hasta las
	-- teclas, por el norte de la cabaña de los donadores (en studs desde el
	-- centro del parque; x al este, z al sur)
	sendero = { { 44, 42 }, { 138, 18 } },
}
do
	local e = Lobby.ESCENARIO_HISTORIA
	local a = math.rad(e.grados)
	-- el centro de lo que ocupa: 28 por delante del Escenario, hacia la plaza
	local r = e.radio - 28
	table.insert(Lobby.ZONES, { at = { math.cos(a) * r / Lobby.U + 20, math.sin(a) * r / Lobby.U + 20 }, radius = 92 / Lobby.U })
	-- y su sendero, sin árboles encima
	local s = e.sendero
	table.insert(Lobby.ZONES, { at = { s[2][1] / Lobby.U + 20, s[2][2] / Lobby.U + 20 }, radius = 0.5, pathFrom = { s[1][1] / Lobby.U + 20, s[1][2] / Lobby.U + 20 } })
end
--[[
	(30/11/2026) LA FASE 7 de la historia (paquete de Grok: Historia/Lobby2). Su
	reparto era una propuesta (lo dice su guía) y no cabía en el parque de dos
	pisos; así:
	  - EL MIRADOR, al noreste del Escenario: a 98 studs del Calderón, para que
	    su telescopio (que mira 21° hacia arriba) le dé de lleno (medido).
	  - EL MUELLE de la Capitana, en el lago de la pesca, por su lado noreste (a
	    40°: por los otros chocaba con el embarcadero de la pesca o con sus
	    pinos); sin el agua propia del paquete (el lago ya es de terreno).
	  - EL FOSO y LA CÁMARA DEL ECO, BAJO LA CAVERNA, en el hueco que se guardó
	    para la Fase 7 (entre el Duelo y el Tambor): se baja por una TRAMPILLA
	    del suelo de la cueva (Caverna.TRAMPILLA), y la escalera del Foso sube
	    justo a ella. Quedan en el vacío de debajo: no hay que cavar.
	Todo empieza cerrado (solo se ve la Torre del Mirador): se abre con la
	historia (tanda D). Comprobado con Play: ninguna pieza toca nada.
]]
Lobby.FASE7 = {
	mirador = { 150, 90 }, -- studs desde el centro del parque (x, z)
	muelle = 40, -- grados, desde el centro del lago
}
-- (y su sitio, sin árboles ni tiendas)
table.insert(Lobby.ZONES, { at = { 150 / Lobby.U + 20, 90 / Lobby.U + 20 }, radius = 14 / Lobby.U })
-- (30/11/2026) Los marcos de las cuatro zonas de la Fase 7 (los usan el parque
-- al construirlas y las escenas de la historia para sus cámaras).
function Lobby.fase7Frames()
	local F = Lobby.FASE7
	local cal = (Lobby.escenarioHistoriaFrame() * CFrame.new(0, 74, 40)).Position
	local pm = Lobby.ORIGIN + Vector3.new(F.mirador[1], -0.25 + 35.6, F.mirador[2])
	local lago = lakeFrame()
	local a = math.rad(F.muelle)
	local dir = Vector3.new(math.cos(a), 0, math.sin(a))
	local orilla = Vector3.new(lago.X, -0.25, lago.Z) + dir * Lobby.LAKE.radius
	local foso = Caverna.fosoFrame(Lobby.ORIGIN)
	return {
		mirador = CFrame.lookAt(pm, Vector3.new(cal.X, pm.Y, cal.Z)),
		muelle = CFrame.lookAt(orilla, orilla + dir) * CFrame.Angles(0, math.pi, 0),
		foso = foso,
		eco = foso * CFrame.new(0, 0, -41.3), -- como ConstruirLobby2 (camaraEco.enFoso)
	}
end
-- El marco del Escenario de la historia: en el suelo, +Z hacia la plaza.
function Lobby.escenarioHistoriaFrame()
	local e = Lobby.ESCENARIO_HISTORIA
	local c = Lobby.polar(e.grados, e.radio, -0.25)
	local toward = ((Lobby.ORIGIN - c) * Vector3.new(1, 0, 1)).Unit
	return CFrame.fromMatrix(c, Vector3.yAxis:Cross(toward), Vector3.yAxis, toward)
end
-- El marco de la cabaña: su -Z (la cara del tablero) mira a la plaza.
function Lobby.donorFrame()
	local d = Lobby.DONORS
	local center = Lobby.at(d.at[1], d.at[2], Lobby.GRASS_TOP or -0.25)
	local toward = ((Lobby.ORIGIN - center) * Vector3.new(1, 0, 1)).Unit
	return CFrame.lookAt(center, center + toward)
end

--[[
	LAS ZONAS TEMATICAS (07/10/2026; rehechas el 09/10/2026: el dueño las
	veia "esparcidas al azar"). El anillo de fuera del parque, entre
	BIOME_RING.inner y BIOME_RING.outer, en ocho porciones de 45 grados,
	separadas del parque por un SETO alto con una PUERTA grande en cada
	zona (FENCE_R). Cada zona es ahora una escena pensada, no un reparto al
	azar:
	  - suelo de TERRENO de Roblox (con su textura), una meseta a
	    BIOME_Y (3 por encima del cesped del parque; la puerta tiene rampa);
	  - CAMINOS de terreno desde la puerta, con FAROLES a distancias iguales;
	  - LAGUNAS de agua de verdad con su orilla, y PUENTES que las cruzan;
	  - cada SITIO (granero, templo...) en su lugar (LANDMARKS);
	  - los arboles en BOSQUECILLOS y en un bosque de fondo junto a los
	    peñascos, dejando claros abiertos;
	  - una hilera de rocas y matas entre zona y zona.
	`angle`: el centro de la porcion, en grados (0 = +X, 90 = +Z).
]]
-- (22/11/2026, el dueño: "haz las zonas más largas, no que compriman las
-- otras zonas, sino de largo, que tengan más espacio") de 466 a 596: cada
-- zona tiene detrás un BARRIO nuevo (PueblosZonas) y los peñascos, el
-- bosque del fondo, la ladera y el portal de los noobs se van al nuevo borde.
Lobby.BIOME_RING = { inner = 300, outer = 596 }
-- (Medido en Studio: el agua del terreno solo queda en multiplos de 4, asi
-- que las lagunas estan a 4 y la meseta un poco por encima, a 4.75.)
Lobby.BIOME_Y = -0.25 + 5 -- la meseta de las zonas
Lobby.WATER_Y = 4 -- la superficie de las lagunas
Lobby.LAGOON_FLOOR = -3 -- el fondo (las lagunas son hondas: se puede nadar)
Lobby.FENCE_R = 292 -- el seto con las puertas
Lobby.BIOMES = {
	{ id = "granja", label = "La Granja", short = "GRANJA", angle = 22.5, icon = "🐄" },
	{ id = "otono", label = "El Bosque de Otoño", short = "OTOÑO", angle = 67.5, icon = "🍁" },
	{ id = "bambu", label = "El Jardín de Bambú", short = "BAMBÚ", angle = 112.5, icon = "🎋" },
	{ id = "selva", label = "La Selva", short = "SELVA", angle = 157.5, icon = "🌴" },
	{ id = "oeste", label = "El Lejano Oeste", short = "OESTE", angle = 202.5, icon = "🤠" },
	{ id = "desierto", label = "El Desierto", short = "DESIERTO", angle = 247.5, icon = "🐪" },
	{ id = "sabana", label = "La Sabana", short = "SABANA", angle = 292.5, icon = "🦒" },
	{ id = "invierno", label = "El Invierno", short = "INVIERNO", angle = 337.5, icon = "❄️" },
}
Lobby.BIOME_BY_ID = {}
for _, b in ipairs(Lobby.BIOMES) do
	Lobby.BIOME_BY_ID[b.id] = b
end

-- Un punto del mundo a `deg` grados y `r` studs del centro del parque.
function Lobby.polar(deg, r, y)
	local a = math.rad(deg)
	return Lobby.ORIGIN + Vector3.new(math.cos(a) * r, y or 0, math.sin(a) * r)
end

-- La zona tematica de un punto (o nil si cae en el parque de siempre).
function Lobby.biomeAt(p)
	local d = (p - Lobby.ORIGIN) * Vector3.new(1, 0, 1)
	local r = d.Magnitude
	if r < Lobby.BIOME_RING.inner or r > Lobby.BIOME_RING.outer then
		return nil
	end
	local deg = math.deg(math.atan2(d.Z, d.X)) % 360
	return Lobby.BIOMES[math.floor(deg / 45) % 8 + 1]
end

-- A que altura esta el suelo en p (la meseta de las zonas o el cesped).
function Lobby.groundY(p)
	local r = ((p - Lobby.ORIGIN) * Vector3.new(1, 0, 1)).Magnitude
	if r > Lobby.FENCE_R + 4 then
		return Lobby.BIOME_Y
	end
	return Lobby.GRASS_TOP or -0.25
end

-- Un punto al azar dentro de una zona, dejando `margin` studs al borde.
function Lobby.biomeSpot(id, rng, margin)
	local b = Lobby.BIOME_BY_ID[id]
	margin = margin or 8
	local ring = Lobby.BIOME_RING
	local r = rng:NextNumber(ring.inner + margin, ring.outer - margin)
	local spread = 22.5 - math.deg(margin / r)
	return Lobby.polar(b.angle + rng:NextNumber(-spread, spread), r, Lobby.BIOME_Y)
end

--[[
	LOS SITIOS de cada zona: { zona, grados desde su centro, radio, lo que
	aparta }. Los usan el constructor, los animales (van a beber, viven en
	el corral...) y los eventos. `keep`: el radio que no pisan los
	animales ni la vegetacion (0 = se puede pisar: el lago helado).
]]
Lobby.LANDMARKS = {
	-- Granja
	farmhouse = { "granja", 10, 322, 10 }, barn = { "granja", -9, 396, 17 }, coop = { "granja", 7, 372, 7 },
	corral = { "granja", -17, 372, 18 }, mud = { "granja", 1, 436, 9 }, farmPond = { "granja", -15, 432, 14 },
	fields = { "granja", 13, 404, 26 },
	-- Otoño
	camp = { "otono", -13, 420, 10 }, lakeOtono = { "otono", 9, 404, 21 }, stream = { "otono", -9, 390, 4 },
	cabin = { "otono", -15, 338, 9 },
	-- Bambu
	-- (21/11/2026) el estanque de los koi pasa a ser un LAGO grande (radio 22)
	torii = { "bambu", 0, 312, 5 }, zen = { "bambu", -11, 364, 15 }, koi = { "bambu", 8, 402, 26 }, pagoda = { "bambu", -4, 436, 12 },
	-- Selva
	temple = { "selva", 6, 410, 22 }, falls = { "selva", -13, 430, 15 },
	-- Oeste
	saloon = { "oeste", 6, 366, 13 }, store = { "oeste", -6, 366, 12 }, tower = { "oeste", -8, 412, 6 },
	wagon = { "oeste", 5, 398, 6 }, ranch = { "oeste", 15, 432, 17 }, trough = { "oeste", -16, 432, 10 },
	-- Desierto
	pyramid = { "desierto", 11, 426, 24 }, oasis = { "desierto", -9, 374, 15 }, tents = { "desierto", -13, 428, 9 },
	-- Sabana
	waterhole = { "sabana", 0, 392, 17 }, bigRock = { "sabana", -13, 440, 15 },
	-- Invierno
	frozenLake = { "invierno", 7, 400, 0 }, igloo = { "invierno", -11, 360, 9 }, igloo2 = { "invierno", -17, 386, 8 },
	-- (21/11/2026, el dueño: "pingüinos y focas saturados en el mismo sitio")
	-- dónde vive cada fila de pingüinos y cada grupo de focas (no apartan nada)
	pinguinosEste = { "invierno", 17, 368, 0 }, pinguinosEntrada = { "invierno", -5, 334, 0 },
	pinguinosFondo = { "invierno", -2, 424, 0 }, focasHielo = { "invierno", -6, 436, 0 },
	focasRoca = { "invierno", 18, 412, 0 },
}
function Lobby.landmark(name)
	local l = Lobby.LANDMARKS[name]
	return Lobby.polar(Lobby.BIOME_BY_ID[l[1]].angle + l[2], l[3], Lobby.BIOME_Y)
end
-- Lo que aparta cada sitio (los animales no lo pisan).
function Lobby.landmarkKeep(name)
	return Lobby.LANDMARKS[name][4] or 0
end

--[[
	LAS LAGUNAS: { zona, grados, radio desde el centro, radio de agua,
	estilo } (estilo: "agua" con orilla de arena, "barro" con orilla de
	barro, "hielo" helada y pisable). Una laguna es dos o tres circulos
	solapados (forma natural, no un circulo perfecto).
]]
Lobby.LAGOONS = {
	{ "granja", -15, 432, 11, "agua" },
	{ "granja", 17, 452, 6, "agua" },
	{ "otono", 9, 404, 17, "agua" },
	{ "otono", -19, 446, 7, "agua" },
	{ "bambu", 8, 402, 22, "agua" },
	{ "bambu", -17, 404, 7, "agua" },
	{ "selva", -13, 430, 12, "agua" },
	{ "selva", 17, 380, 8, "agua" },
	{ "oeste", -16, 432, 7, "barro" },
	{ "desierto", -9, 374, 10, "agua" },
	{ "sabana", 0, 392, 13, "barro" },
	{ "sabana", 16, 446, 7, "barro" },
	{ "invierno", 7, 400, 20, "hielo" },
	{ "invierno", -5, 446, 8, "hielo" },
}

--[[
	LOS CAMINOS de cada zona: listas de puntos {grados, radio}. Todos salen
	de la puerta (0, FENCE_R) hacia dentro; el constructor los pinta con
	terreno y pone faroles cada FAROL_GAP studs.
]]
Lobby.TRAILS = {
	granja = { { { 0, 302 }, { 0, 346 } }, { { -15, 346 }, { -8, 346 }, { 0, 346 }, { 8, 346 }, { 15, 346 } }, { { -9, 346 }, { -9, 378 } }, { { 4, 346 }, { 2, 420 } }, { { 10, 346 }, { 12, 380 } } },
	otono = { { { 0, 302 }, { 0, 350 } }, { { 0, 350 }, { -6, 372 }, { -10, 398 }, { -13, 410 } }, { { 0, 350 }, { 7, 382 } }, { { -15, 346 }, { -7, 344 }, { 0, 350 } } },
	bambu = { { { 0, 302 }, { 0, 372 } }, { { 0, 372 }, { -4, 420 } }, { { 0, 346 }, { -8, 360 } }, { { 0, 372 }, { 2, 398 }, { 15, 398 } } },
	selva = { { { 0, 302 }, { 0, 360 } }, { { 0, 360 }, { 5, 386 } }, { { 0, 360 }, { -9, 400 }, { -12, 416 } } },
	oeste = { { { 0, 302 }, { 0, 420 } }, { { 0, 400 }, { 12, 420 } }, { { 0, 400 }, { -12, 420 } } },
	desierto = { { { 0, 302 }, { 0, 350 } }, { { 0, 350 }, { -7, 366 } }, { { 0, 350 }, { 8, 398 } } },
	sabana = { { { 0, 302 }, { 0, 370 } }, { { 0, 370 }, { -9, 412 }, { -11, 424 } } },
	invierno = { { { 0, 302 }, { 0, 350 } }, { { 0, 350 }, { -8, 358 } }, { { 0, 350 }, { 4, 376 } } },
}

-- EL PORTAL DE LOS NOOBS de cada zona (10/10/2026): pequeño, pegado a los
-- peñascos del borde; mira hacia el parque. De ahi salen los noobs
-- (LobbyFauna) y por ahi se van.
function Lobby.noobPortal(id)
	local b = Lobby.BIOME_BY_ID[id]
	local p = Lobby.polar(b.angle + 12, Lobby.BIOME_RING.outer - 5, Lobby.BIOME_Y)
	return CFrame.lookAt(p, Vector3.new(Lobby.ORIGIN.X, p.Y, Lobby.ORIGIN.Z))
end

-- Las acacias de la sabana (las jirafas comen de ellas): repartidas a
-- proposito, no al azar.
-- (21/11/2026: tres más en el centro, que estaba pelado)
Lobby.ACACIAS = { { -18, 340 }, { -6, 336 }, { 12, 342 }, { 19, 372 }, { -19, 400 }, { 13, 420 }, { 4, 452 }, { -4, 440 }, { 20, 446 }, { -10, 362 }, { 10, 382 }, { -14, 388 } }
function Lobby.acaciaSpots()
	local list = {}
	for i, a in ipairs(Lobby.ACACIAS) do
		list[i] = Lobby.polar(Lobby.BIOME_BY_ID.sabana.angle + a[1], a[2], Lobby.BIOME_Y)
	end
	return list
end


function Lobby.clubFrame()
	-- (29/11/2026, tanda 3) el Club, en su gruta de la Caverna (junto a la
	-- Galería: «la Sala de juegos»); las mesas van con él (tableFrame)
	if true then
		return Caverna.grutaFrame("club", Lobby.ORIGIN)
	end
	local c = Lobby.CLUB
	local center = Lobby.at(c.at[1], c.at[2], -0.25)
	local toward = ((Lobby.ORIGIN - center) * Vector3.new(1, 0, 1)).Unit
	return CFrame.fromMatrix(center, Vector3.yAxis:Cross(toward), Vector3.yAxis, toward)
end

function Lobby.clubTable(id)
	for _, t in ipairs(Lobby.CLUB_TABLES) do
		if t.id == id then
			return t
		end
	end
	for _, t in ipairs(Lobby.GALERIA_TABLES) do
		if t.id == id then
			return t
		end
	end
	return nil
end

--[[
	(18/11/2026) El marco de la sala de la Galería: su centro, a la altura
	en que el club tiene la tarima (el suelo de la sala queda 0,8 por
	encima, como la tarima del club: las mesas se arman igual).
]]
function Lobby.galeriaFrame()
	local G = Lobby.GALERIA
	local gf = gameFrame("galeria")
	return gf * CFrame.new(0, (G.floor - 0.8) - gf.Position.Y, G.hallZ0 + G.hallD / 2)
end

-- El centro de la tabla de una mesa (encima del tablero), en el mundo.
function Lobby.tableFrame(id)
	local t = Lobby.clubTable(id)
	local base = t.sala == "galeria" and Lobby.galeriaFrame() or Lobby.clubFrame()
	return base * CFrame.new(t.x, Lobby.BOARD_TOP, t.z)
end

-- (18/11/2026) Dónde va la casilla (r, c) de un juego nuevo, en el marco
-- de su mesa: la fila 1 del lado del jugador 1 (-z), la columna 1 a su
-- izquierda; en el Hex cada fila corrida media casilla más que la de antes.
function Lobby.cellOffset(game, r, c)
	local d = JM.DEFS[game]
	local cell = d.celda
	local shift = d.hex and ((r - 1) / 2 - (d.rows - 1) / 4) or 0
	return ((d.cols + 1) / 2 - c - shift) * cell, (r - (d.rows + 1) / 2) * cell
end

--[[
	Donde va una ficha (r, c) de una mesa. Los tableros planos tienen la
	fila 1 del lado del jugador 1 (-z); el 4 en linea va DE PIE en medio de
	la mesa, con la fila 1 abajo, y se ve desde los dos lados.
]]
function Lobby.boardCell(id, r, c)
	local t = Lobby.clubTable(id)
	local f = Lobby.tableFrame(id)
	local cell = Lobby.CELL[t.game]
	if JM.DEFS[t.game] then
		local x, z = Lobby.cellOffset(t.game, r, c)
		return f * CFrame.new(x, 0, z)
	end
	if t.game == "cuatro" then
		-- (La columna 1 a la izquierda del jugador 1, como en su pantalla.)
		return f * CFrame.new((4 - c) * cell, 0.62 + (r - 0.5) * cell, 0)
	end
	local rows = t.game == "tres" and 3 or 8
	local mid = (rows + 1) / 2
	-- La columna 1 a la IZQUIERDA del jugador 1 (que mira hacia +z, con
	-- su derecha en -x): en ajedrez, la columna "a" a la izquierda de las
	-- blancas y a la derecha de las negras, como debe ser.
	return f * CFrame.new((mid - c) * cell, 0, (r - mid) * cell)
end

-- El marco de la zona de los mundos (z hacia la plaza del pueblo).
function Lobby.worldZoneFrame()
	local z = Lobby.WORLD_ZONE
	local center = Lobby.at(z.at[1], z.at[2], -0.25)
	local toward = ((Lobby.ORIGIN - center) * Vector3.new(1, 0, 1)).Unit
	return CFrame.fromMatrix(center, Vector3.yAxis:Cross(toward), Vector3.yAxis, toward)
end

-- Donde va cada portal (su centro en el suelo, mirando al centro de la zona).
function Lobby.portalFrame(portal)
	local f = Lobby.worldZoneFrame()
	local a = math.rad(portal.angle)
	local p = (f * CFrame.new(math.sin(a) * 21, 0, -math.cos(a) * 21)).Position
	return CFrame.lookAt(p, Vector3.new(f.Position.X, p.Y, f.Position.Z))
end

-- El parque: hasta donde llega la avenida de arboles y el cesped.
Lobby.AVENUE_RADIUS = 175
Lobby.GROUND_RADIUS = 610 -- (22/11/2026: antes 480; ver BIOME_RING)

-- 03/11/2026, el gran rediseño: de menta y durazno (infantil) a una tarde
-- cálida de campo: bruma tostada, calles de piedra clara, bordes de nogal,
-- la línea coral y remates de latón.
Lobby.theme = {
	ground = rgb(126, 176, 104),
	fog = rgb(150, 124, 120),
	skyDecay = rgb(214, 128, 86),
	ambient = rgb(150, 134, 126),
	path = rgb(198, 188, 172),
	pathAlt = rgb(180, 170, 154),
	route = rgb(190, 180, 164),
	edge = rgb(107, 68, 41),
	trail = rgb(232, 87, 74),
	corner = rgb(217, 164, 65),
	props = "bosque",
	-- Se ve lejos (las montanas estan a 400-650): la niebla empieza tarde
	-- y la atmosfera es mas fina que en los niveles (ver Theme.apply).
	fogStart = 200,
	fogEnd = 1150, -- (22/11/2026: las zonas son más largas; antes 900)
	atmosphere = 0.36,
	--[[
		EL CREPÚSCULO DEL CAMPAMENTO (04/11/2026; antes, el 03/11, una tarde
		dorada). El dueño: "el sol y el cielo algo más apagado, no noche
		pero casi". El sol ya rozando el horizonte, cielo malva con el borde
		anaranjado, luz baja y cálida, bruma y un retoque menos saturado: las
		fogatas, faroles y guirnaldas lucen. Solo el lobby: los niveles
		tienen su propia luz.
	]]
	clockTime = 17.35,
	sun = true,
	haze = 1.6,
	glare = 0.3,
	brightness = 2,
	post = {
		tint = rgb(255, 228, 204),
		contrast = 0.16,
		saturation = -0.16,
		brightness = 0.02,
		bloom = 0.45,
	},
}

-- El lobby de noche (modo oscuro): cielo violeta oscuro, luz baja y fria;
-- lo de neon (lineas, gemas, baldosas) brilla mas. La geometria es la
-- misma: solo cambia la luz, en el cliente de quien lo eligio.
Lobby.nightTheme = table.clone(Lobby.theme)
Lobby.nightTheme.fog = rgb(24, 22, 46)
Lobby.nightTheme.skyDecay = rgb(62, 40, 90)
Lobby.nightTheme.ambient = rgb(92, 98, 138)
Lobby.nightTheme.brightness = 0.9
-- De noche, sin el sol de la tarde dorada (la hora y el retoque de antes).
Lobby.nightTheme.clockTime = nil
Lobby.nightTheme.sun = nil
Lobby.nightTheme.glare = nil
Lobby.nightTheme.post = { tint = rgb(236, 236, 255), contrast = 0.12, saturation = -0.08, brightness = 0, bloom = 0.5 }

function Lobby.themeFor(dark)
	return dark and Lobby.nightTheme or Lobby.theme
end

-- Los letreros: placa oscura con borde cian y texto blanco.
local SIGN_BG = rgb(34, 58, 72)
local SIGN_STROKE = rgb(110, 232, 255)


-- Las luces del ritmo de la plaza: cálidas (03/11/2026, ya no pastel).
local BEAT_COLORS = { rgb(176, 96, 76), rgb(176, 140, 92), rgb(196, 180, 152), rgb(150, 100, 70) }

--[[
	Donde los setos de la plaza tienen hueco: en cada calle y en las cuatro
	esquinas (por donde salen los senderos a los jardines).
]]
function Lobby.hedgeGap(gx, gy)
	for _, w in ipairs(Lobby.WALKS) do
		if gx > w[1] - 0.6 and gx < w[3] + 0.6 and gy > w[2] - 0.6 and gy < w[4] + 0.6 then
			return true
		end
	end
	return math.abs(math.abs(gx - 20) - math.abs(gy - 20)) < 2.2
end

-- De la rejilla al mundo: (gx, gy) a una posicion a altura y.
function Lobby.at(gx, gy, y)
	return Lobby.ORIGIN + Vector3.new((gx - 20) * Lobby.U, y or 0, (gy - 20) * Lobby.U)
end

function Lobby.room(id)
	for _, room in ipairs(Lobby.ROOMS) do
		if room.id == id then
			return room
		end
	end
	return nil
end

-- Centro de una sala (en el suelo) y la direccion hacia la plaza.
function Lobby.roomFrame(room)
	local r = room.rect
	local center = Lobby.at((r[1] + r[3]) / 2, (r[2] + r[4]) / 2)
	local toward = Lobby.ORIGIN - center
	toward = toward.Magnitude > 0 and Vector3.new(toward.X, 0, toward.Z).Unit or Vector3.new(0, 0, 1)
	return center, toward
end

-- Los niveles del juego que transcurren en un mundo, en orden: los de la
-- carpeta Levels y despues los oficiales del editor.
function Lobby.levelsOf(worldId)
	local list = {}
	for _, id in ipairs(Chart.listLevels()) do
		local level = Chart.getLevel(id)
		if (level.world or level.theme or Config.defaultTheme) == worldId then
			table.insert(list, id)
		end
	end
	for _, id in ipairs(Chart.listRegistered()) do
		local level = Chart.getLevel(id)
		if level.official and (level.world or level.theme or Config.defaultTheme) == worldId then
			table.insert(list, id)
		end
	end
	return list
end

function Lobby.levelCount(worldId)
	return #Lobby.levelsOf(worldId)
end

--[[
	Donde aparece cada uno: en la plaza, al sur del disco, mirando al
	centro. (Antes, volviendo de un mundo se aparecia en su sala; ya no hay
	salas de mundo, asi que `worldId` solo cuenta si alguna vez vuelven.)
]]
function Lobby.spawnFrame(worldId)
	local room = worldId and Lobby.room(worldId)
	if room and room.kind == "world" then
		local center, toward = Lobby.roomFrame(room)
		local pos = center + toward * (1.2 * Lobby.U) + Vector3.new(0, 3.5, 0)
		return CFrame.lookAt(pos, pos - toward)
	end
	-- (18/11/2026) un poco dentro de la plaza y a la derecha del círculo de
	-- jugar: en (20, 25) la cámara quedaba detrás de la línea de arcos y un
	-- poste y su viga tapaban un tercio de la pantalla al entrar.
	local pos = Lobby.at(21.17, 24.5, 3.5)
	return CFrame.lookAt(pos, Lobby.at(20, 20, 3.5))
end

--[[
	Disparadores: { id, kind, center, reach, world?, levelId? }. Los lee el
	cliente de la plaza construida (las partes con atributo Trigger), para
	que el pedestal y su nivel salgan del mismo sitio que la geometria.
]]
-- El disparador de una parte (o nil si no lo es).
function Lobby.triggerOf(part)
	local kind = part:IsA("BasePart") and part:GetAttribute("Trigger")
	if not kind then
		return nil
	end
	return {
		id = part:GetAttribute("TriggerId") or kind,
		kind = kind,
		center = part.CFrame.Position + Vector3.new(0, 3, 0),
		reach = part:GetAttribute("Reach") or 4,
		world = part:GetAttribute("World"),
		levelId = part:GetAttribute("LevelId"),
		part = part,
	}
end

function Lobby.triggers(model)
	local list = {}
	if not model then
		return list
	end
	for _, part in ipairs(model:GetDescendants()) do
		local trigger = Lobby.triggerOf(part)
		if trigger then
			table.insert(list, trigger)
		end
	end
	return list
end

----------------------------------------------------------------------
-- Piezas
----------------------------------------------------------------------

local function disc(model, name, center, diameter, thickness, color, material, canCollide)
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = Enum.PartType.Cylinder
	part.Anchored = true
	part.CanCollide = canCollide ~= false
	part.Material = material or Enum.Material.SmoothPlastic
	part.Color = color
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	-- El cilindro de Roblox esta tumbado sobre X; girado 90 grados en Z
	-- queda de pie, con el diametro en el plano del suelo.
	part.Size = Vector3.new(thickness, diameter, diameter)
	part.CFrame = CFrame.new(center) * CFrame.Angles(0, 0, math.rad(90))
	part.Parent = model
	return part
end

-- Un bloque orientado: su eje X apunta en `dir`.
local function bar(model, name, center, dir, length, width, height, color, material)
	local part = Scenery.block(model, center, Vector3.new(length, height, width), color, 0, material)
	part.Name = name
	part.CFrame = CFrame.lookAt(center, center + dir) * CFrame.Angles(0, math.rad(90), 0)
	return part
end

-- Una cuna (WedgePart): la mitad de un prisma triangular.
local function wedge(model, color, size, cframe)
	local part = Instance.new("WedgePart")
	part.Anchored = true
	part.CanCollide = false
	part.Material = Enum.Material.SmoothPlastic
	part.Color = color
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Size = size
	part.CFrame = cframe
	part.Parent = model
	return part
end

-- Un prisma triangular (dos cunas espalda con espalda): piramide o montana.
local function prism(model, color, base, width, height, depth)
	for _, k in ipairs({ -1, 1 }) do
		wedge(model, color, Vector3.new(width, height, depth / 2),
			base * CFrame.new(0, height / 2, k * depth / 4) * CFrame.Angles(0, k == 1 and math.pi or 0, 0))
	end
end

-- Si un punto (en el mundo) cae dentro de alguna parcela.
local function inPlot(p, margin)
	local gx, gy = (p.X - Lobby.ORIGIN.X) / Lobby.U + 20, (p.Z - Lobby.ORIGIN.Z) / Lobby.U + 20
	margin = margin or 0
	for _, room in ipairs(Lobby.ROOMS) do
		local r = room.rect
		if gx > r[1] - margin and gx < r[3] + margin and gy > r[2] - margin and gy < r[4] + margin then
			return true
		end
	end
	return false
end

local CURB = rgb(206, 212, 222)

-- Un diseno de la biblioteca Decor, con semilla fija (el lobby sale
-- siempre igual) y la paleta que se le diga.
local decorSeed = 0
local function decor(id, parent, cf, opts)
	decorSeed += 1
	opts = table.clone(opts or {})
	opts.seed = opts.seed or (9000 + decorSeed * 37)
	-- El gran rediseño (03/11/2026): en el lobby, todo de cubitos y con un
	-- toque cálido que apaga los colores chillones (árboles, flores, rocas).
	if opts.voxel == nil then
		opts.voxel = true
	end
	if opts.tint == nil then
		opts.tint = rgb(150, 128, 92)
		opts.tintAmount = opts.tintAmount or 0.18
	end
	return Decor.spawn(id, parent, cf, opts)
end

--[[
	UN PINO DEL LOBBY (04/11/2026, el dueño: "borra en el lobby todos los
	árboles que no sean pinos y crea variantes de pinos para que no todo se
	vea igual"). Elige una forma (clásico, esbelto, ancho, joven o de
	copa, ver Decor) y un verde de entre varios (más azulado, más
	amarillento, más oscuro), siempre sin nieve. `form` la fija.
]]
local PINE_GREENS = { rgb(58, 88, 56), rgb(66, 98, 60), rgb(52, 82, 66), rgb(78, 100, 58), rgb(60, 84, 50) }
local PINE_FORMS = { "clasico", "clasico", "esbelto", "esbelto", "ancho", "joven", "copa" }
local function pineAt(parent, cf, prng, scale, form)
	form = form or PINE_FORMS[prng:NextInteger(1, #PINE_FORMS)]
	return decor("pino", parent, cf, {
		palette = "bosque", detail = 1, scale = scale, snow = false,
		form = form ~= "clasico" and form or nil,
		leaf = PINE_GREENS[prng:NextInteger(1, #PINE_GREENS)],
	})
end

--[[
	LA BANCA DEL PARQUE (04/11/2026, revisadas una a una): tres tablas de
	nogal en el asiento y dos en el respaldo, algo inclinado, sobre patas
	de hierro forjado oscuro con brazos de nogal. La de Decor era de
	madera naranja con patas azuladas. Quien se sienta mira a -Z (como
	CFrame.lookAt hacia donde mira).
]]
local function parkBench(parent, cf, length)
	local m = Instance.new("Model")
	m.Name = "ParkBench"
	m.Parent = parent
	local w = length or 5
	local walnut, walnutD, iron = rgb(126, 84, 52), rgb(84, 54, 34), rgb(46, 42, 44)
	local function b(size, at, color, material)
		local p = Scenery.block(m, cf.Position, size, color, 0, material)
		p.CFrame = cf * at
		p.CanCollide = true
		return p
	end
	for i = 0, 2 do
		b(Vector3.new(w, 0.22, 0.44), CFrame.new(0, 1.6, -0.55 + i * 0.5), i == 1 and walnutD or walnut, Enum.Material.WoodPlanks)
	end
	for i = 0, 1 do
		b(Vector3.new(w, 0.42, 0.16), CFrame.new(0, 2.35 + i * 0.6, 0.66 + i * 0.12) * CFrame.Angles(math.rad(-12), 0, 0), walnut, Enum.Material.WoodPlanks)
	end
	for _, side in ipairs({ -1, 1 }) do
		local x = side * (w / 2 - 0.45)
		b(Vector3.new(0.24, 1.5, 0.24), CFrame.new(x, 0.75, -0.55), iron, Enum.Material.Metal)
		b(Vector3.new(0.24, 3.2, 0.24), CFrame.new(x, 1.55, 0.6) * CFrame.Angles(math.rad(-10), 0, 0), iron, Enum.Material.Metal)
		b(Vector3.new(0.24, 0.18, 1.5), CFrame.new(x, 1.45, 0), iron, Enum.Material.Metal)
		b(Vector3.new(0.34, 0.2, 1.4), CFrame.new(x, 2.2, -0.2), walnutD, Enum.Material.WoodPlanks)
	end
	return m
end

--[[
	La FAROLA del parque (nueva, hecha para el lobby): pie, poste, farol de
	luz calida y sombrerete. Cuatro partes: hay unas veinte, y la de la
	biblioteca (trece partes) era demasiado para tantas.
]]
--[[
	Rehecha el 03/11/2026 (el gran rediseño; la de antes era un poste azul
	con un cubo blanco): basa de piedra, poste de hierro oscuro con aros de
	latón y un FAROL de jaula: cristal ámbar, cuatro barrotes, tejadillo en
	dos pisos y luz cálida.
]]
local LAMP_METAL = rgb(44, 40, 42)
local LAMP_BRASS = rgb(217, 164, 65)
local function streetLamp(model, at)
	local lamp = Instance.new("Model")
	lamp.Name = "Lamp"
	local function part(offset, size, color, material)
		return Scenery.block(lamp, at + offset, size, color, 0, material)
	end
	part(Vector3.new(0, 0.35, 0), Vector3.new(1.6, 0.7, 1.6), rgb(128, 122, 116), Enum.Material.Cobblestone)
	part(Vector3.new(0, 0.95, 0), Vector3.new(1, 0.5, 1), LAMP_METAL, Enum.Material.Metal)
	part(Vector3.new(0, 4.2, 0), Vector3.new(0.45, 6.4, 0.45), LAMP_METAL, Enum.Material.Metal)
	part(Vector3.new(0, 2.2, 0), Vector3.new(0.65, 0.25, 0.65), LAMP_BRASS, Enum.Material.Metal)
	part(Vector3.new(0, 7.3, 0), Vector3.new(0.75, 0.3, 0.75), LAMP_BRASS, Enum.Material.Metal)
	-- el farol
	part(Vector3.new(0, 7.6, 0), Vector3.new(1.3, 0.25, 1.3), LAMP_METAL, Enum.Material.Metal)
	local core = part(Vector3.new(0, 8.45, 0), Vector3.new(0.85, 1.4, 0.85), rgb(255, 196, 110), Enum.Material.Neon)
	core.CastShadow = false
	for _, c in ipairs({ { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }) do
		part(Vector3.new(c[1] * 0.55, 8.45, c[2] * 0.55), Vector3.new(0.16, 1.6, 0.16), LAMP_METAL, Enum.Material.Metal)
	end
	part(Vector3.new(0, 9.35, 0), Vector3.new(1.5, 0.3, 1.5), LAMP_METAL, Enum.Material.Metal)
	part(Vector3.new(0, 9.65, 0), Vector3.new(0.9, 0.3, 0.9), LAMP_BRASS, Enum.Material.Metal)
	part(Vector3.new(0, 9.95, 0), Vector3.new(0.3, 0.35, 0.3), LAMP_BRASS, Enum.Material.Metal)
	local light = Instance.new("PointLight")
	light.Color = rgb(255, 200, 130)
	light.Range = 14
	light.Brightness = 0.9
	light.Shadows = false
	light.Parent = core
	lamp.Parent = model
	return lamp
end

--[[
	Una CALLE recta entre dos puntos: el firme (un pelo por debajo de las
	parcelas, para que donde se meten en ellas no se vea), dos bordillos,
	faroles a ritmo fijo alternando de lado y, en las largas, una banca a
	media calle. Solo sobre el cesped (no dentro de las parcelas). Asi las
	calles se leen como calles y el parque tiene orden.
]]
local function walkway(model, from, to, width)
	local dir = (to - from).Unit
	local length = (to - from).Magnitude
	local mid = (from + to) / 2
	local side = Vector3.new(-dir.Z, 0, dir.X)
	--[[
		(12/11/2026) El dueño: "los caminos del lobby a las estructuras son
		blancos y contrastan mal". Antes, una losa casi blanca (theme.path)
		con bordillo gris claro. Ahora, como los senderos del campamento:
		cama de tierra, LOSAS de piedra cálida de tonos distintos con su
		junta, y bordillo de vigas de nogal.
	]]
	local top = bar(model, "Walk", mid - Vector3.new(0, 0.38, 0), dir, length, width, 0.7, rgb(92, 78, 62), Enum.Material.Ground)
	top.CanCollide = true
	local STONES = { rgb(142, 130, 114), rgb(154, 142, 124), rgb(130, 120, 106), rgb(148, 134, 112) }
	local n = math.max(1, math.floor(length / 3.2))
	for i = 0, n - 1 do
		for j, off in ipairs({ -0.25, 0.25 }) do
			local p = from + dir * ((i + 0.5) * length / n) + side * (off * width + ((i % 2 == 0) and 0.4 or -0.4))
			local stone = bar(model, "WalkStone", p + Vector3.new(0, 0.03, 0), dir, length / n - 0.35, width * 0.5 - 0.35, 0.12, STONES[(i * 2 + j) % #STONES + 1], Enum.Material.Slate)
			stone.CastShadow = false
		end
	end
	for _, k in ipairs({ -1, 1 }) do
		local curb = bar(model, "Curb", mid + side * (k * (width / 2 + 0.3)) - Vector3.new(0, 0.32, 0), dir, length, 0.6, 0.78, rgb(96, 64, 40), Enum.Material.WoodPlanks)
		curb.CastShadow = false
	end
	-- Faroles cada 16 studs, alternando de lado; solo donde hay cesped.
	local count = 0
	local d = 6
	while d < length - 4 do
		local at = from + dir * d
		local k = (count % 2 == 0) and 1 or -1
		local spot = at + side * (k * (width / 2 + 1.6))
		if not inPlot(spot, 0.3) then
			streetLamp(model, Vector3.new(spot.X, Lobby.ORIGIN.Y, spot.Z))
			count += 1
		end
		d += 16
	end
	-- En las calles largas (las diagonales), una banca a media calle,
	-- mirando a la calle, del lado sin farol.
	local benchAt = mid + side * (-(width / 2 + 2.4))
	if length > 40 and not inPlot(benchAt, 0.3) then
		local p = Vector3.new(benchAt.X, Lobby.ORIGIN.Y, benchAt.Z)
		parkBench(model, CFrame.lookAt(p, p + side))
	end
	return top
end

-- Un ancla invisible con nombre, para que el cliente ponga algo encima.
local function anchor(model, name, position)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.Transparency = 1
	part.Size = Vector3.new(1, 1, 1)
	part.CFrame = CFrame.new(position)
	part.Parent = model
	return part
end

-- (04/11/2026: se quitó la cabina de DJ; el escenario lleva instrumentos.)

----------------------------------------------------------------------
-- Islas, pasarelas y lineas
----------------------------------------------------------------------

local U = Lobby.U

local function trigger(part, kind, id, reach, extra)
	part:SetAttribute("Trigger", kind)
	part:SetAttribute("TriggerId", id)
	part:SetAttribute("Reach", reach)
	for k, v in pairs(extra or {}) do
		part:SetAttribute(k, v)
	end
	return part
end

--[[
	Una PARCELA: el suelo de una sala, a ras del cesped (no flota): una losa
	lisa de un color con una cenefa del color de acento alrededor.

	Antes cada sala era una isla flotante con su tapa de baldosas en
	ajedrez, su cuerpo y su raiz: decenas de partes por sala y cada una de
	un color sin relacion con las demas. Eso era lo que hacia que la plaza
	se viera desordenada y pesada. Ahora son cinco partes por sala.

	`_top2` ya no se usa (queda para no cambiar la firma).
]]
local PLOT_EDGE = 1.2
local function island(model, name, rect, top1, _top2, side)
	local group = Instance.new("Model")
	group.Name = name
	group.Parent = model
	local x0, y0, x1, y1 = rect[1], rect[2], rect[3], rect[4]
	local w, d = (x1 - x0) * U, (y1 - y0) * U
	local center = Lobby.at((x0 + x1) / 2, (y0 + y1) / 2)
	-- La losa: su cara de arriba en y = 0, enterrada en el cesped (que esta
	-- en -0.25), asi que asoma un escalon minimo.
	local floor = Scenery.block(group, center - Vector3.new(0, 0.35, 0), Vector3.new(w - 0.2, 0.7, d - 0.2), top1)
	floor.Name = "Floor"
	floor.CanCollide = true
	-- La cenefa, un pelo por encima y un pelo por fuera (sin caras que
	-- peleen entre si).
	local edges = {
		{ Vector3.new(w, 0.76, PLOT_EDGE), Vector3.new(0, 0, (d - PLOT_EDGE) / 2) },
		{ Vector3.new(w, 0.76, PLOT_EDGE), Vector3.new(0, 0, -(d - PLOT_EDGE) / 2) },
		{ Vector3.new(PLOT_EDGE, 0.76, d - PLOT_EDGE * 2), Vector3.new((w - PLOT_EDGE) / 2, 0, 0) },
		{ Vector3.new(PLOT_EDGE, 0.76, d - PLOT_EDGE * 2), Vector3.new(-(w - PLOT_EDGE) / 2, 0, 0) },
	}
	for _, e in ipairs(edges) do
		local edge = Scenery.block(group, center + e[2] - Vector3.new(0, 0.34, 0), e[1], side)
		edge.Name = "Edge"
		edge.CastShadow = false
		edge.CanCollide = true
	end
	return group, center
end

-- Una pasarela recta de un rectangulo de la rejilla, metida media celda
-- en las islas de cada punta para que no quede rendija.
local function straightWalk(model, rect)
	local x0, y0, x1, y1 = rect[1], rect[2], rect[3], rect[4]
	if x1 - x0 > y1 - y0 then
		local y = (y0 + y1) / 2
		return walkway(model, Lobby.at(x0 - 0.5, y), Lobby.at(x1 + 0.5, y), (y1 - y0) * U)
	end
	local x = (x0 + x1) / 2
	return walkway(model, Lobby.at(x, y0 - 0.5), Lobby.at(x, y1 + 0.5), (x1 - x0) * U)
end

----------------------------------------------------------------------
-- Salas
----------------------------------------------------------------------

-- La direccion hacia la plaza, redondeada a un eje: los edificios van
-- alineados con su parcela aunque la plaza les quede algo en diagonal.
local function axisToward(toward)
	if math.abs(toward.X) > math.abs(toward.Z) then
		return Vector3.new(toward.X > 0 and 1 or -1, 0, 0)
	end
	return Vector3.new(0, 0, toward.Z > 0 and 1 or -1)
end

--[[
	Un marco para construir un edificio: x a lo ancho, y hacia arriba, z
	hacia la plaza (como la Tienda). k.box pone un bloque, k.cyl un
	cilindro de pie, k.ball una bola, k.at da el CFrame de un punto (que
	mira hacia el fondo: para que algo mire a la plaza, girarlo media
	vuelta).
]]
local function kit(group, center, toward)
	local right = Vector3.yAxis:Cross(toward)
	local frame = CFrame.fromMatrix(center, right, Vector3.yAxis, toward)
	local k = { frame = frame, toward = toward }
	function k.at(x, y, z)
		return frame * CFrame.new(x, y, z)
	end
	function k.facing(x, y, z)
		return frame * CFrame.new(x, y, z) * CFrame.Angles(0, math.pi, 0)
	end
	function k.box(name, size, x, y, z, color, material, collide)
		local part = Scenery.block(group, center, size, color, 0, material)
		part.Name = name
		part.CFrame = frame * CFrame.new(x, y, z)
		part.CanCollide = collide == true
		return part
	end
	function k.cyl(name, height, diameter, x, y, z, color, material, collide)
		local part = k.box(name, Vector3.new(height, diameter, diameter), x, y, z, color, material, collide)
		part.Shape = Enum.PartType.Cylinder
		part.CFrame = frame * CFrame.new(x, y, z) * CFrame.Angles(0, 0, math.rad(90))
		return part
	end
	function k.ball(name, diameter, x, y, z, color, material)
		local part = k.box(name, Vector3.new(diameter, diameter, diameter), x, y, z, color, material)
		part.Shape = Enum.PartType.Ball
		return part
	end
	return k
end

--[[
	El letrero de un edificio: el texto grabado en una pieza, como el de la
	Tienda (los carteles de madera se quitaron: quedaban mal). La cara Back
	de una pieza del marco es la que mira a la plaza.
]]
local function headerSign(part, text, color, face)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Title"
	gui.Face = face or Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.MaxDistance = 300
	gui.Parent = part
	-- Margen a los lados: los postes y faroles de los arcos tapaban la
	-- primera y la ultima letra ("CLUB DE JUEGOS", 13/11/2026).
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0.08, 0)
	pad.PaddingRight = UDim.new(0.08, 0)
	pad.PaddingTop = UDim.new(0.1, 0)
	pad.PaddingBottom = UDim.new(0.1, 0)
	pad.Parent = gui
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextColor3 = color
	label.Text = text
	label.Parent = gui
	return gui
end

--[[
	Una jardinera (04/11/2026, el campamento): cajón de tablas de nogal con
	esquineros más oscuros, tierra, matas verdes de cubitos y unas pocas
	flores de tonos apagados (antes ladrillo con flores de caramelo).
]]
local PETALS = { rgb(176, 96, 104), rgb(196, 160, 80), rgb(140, 124, 170), rgb(226, 214, 190), rgb(190, 120, 84) }
local function planter(k, x, z, w, d, rng)
	k.box("Planter", Vector3.new(w, 1.2, d), x, 0.6, z, rgb(118, 78, 48), Enum.Material.WoodPlanks, true)
	for _, cx in ipairs({ -1, 1 }) do
		for _, cz in ipairs({ -1, 1 }) do
			k.box("PlanterCorner", Vector3.new(0.5, 1.4, 0.5), x + cx * (w / 2 - 0.2), 0.7, z + cz * (d / 2 - 0.2), rgb(74, 46, 28), Enum.Material.WoodPlanks)
		end
	end
	k.box("Soil", Vector3.new(w - 0.6, 0.2, d - 0.6), x, 1.15, z, rgb(86, 64, 46), Enum.Material.Ground)
	local n = math.clamp(math.floor(w * d / 3), 2, 6)
	for i = 1, n do
		local fx = x + rng:NextNumber(-w / 2 + 0.7, w / 2 - 0.7)
		local fz = z + rng:NextNumber(-d / 2 + 0.7, d / 2 - 0.7)
		local s = rng:NextNumber(0.8, 1.2)
		k.box("Leaf", Vector3.new(s, 0.7 * s, s), fx, 1.5, fz, rgb(76, 104, 60):Lerp(rgb(96, 118, 66), rng:NextNumber())).CastShadow = false
		if i % 3 == 0 then
			k.box("Bloom", Vector3.new(0.5, 0.4, 0.5), fx, 2.05, fz, PETALS[rng:NextInteger(1, #PETALS)]).CastShadow = false
		end
	end
end

-- Luces de feria: bombillas cálidas colgando de un cable, de a hasta b.
-- (04/11/2026: ámbar y crema, antes de colores)
local BULBS = { rgb(255, 206, 140), rgb(255, 180, 110), rgb(255, 222, 170), rgb(244, 170, 100) }
local function stringLights(group, a, b, sag)
	local n = math.max(math.floor((b - a).Magnitude / 2.2), 4)
	local prev = a
	for i = 1, n do
		local t = i / n
		local p = a:Lerp(b, t) - Vector3.new(0, sag * 4 * t * (1 - t), 0)
		local wire = bar(group, "Wire", (prev + p) / 2, (p - prev).Unit, (p - prev).Magnitude, 0.08, 0.08, rgb(60, 60, 70))
		wire.CastShadow = false
		if i < n then
			local bulb = Scenery.block(group, p - Vector3.new(0, 0.35, 0), Vector3.new(0.5, 0.55, 0.5), BULBS[i % #BULBS + 1], 0, Enum.Material.Neon)
			bulb.Name = "Bulb"
			bulb.CastShadow = false
		end
		prev = p
	end
end

-- La parcela de una sala. (Los letreros de madera se quitaron el
-- 05/10/2026: cada edificio lleva el suyo grabado.)
local function plainRoom(model, room)
	local c = room.colors
	-- El suelo, claro y casi igual en todas (el color de la sala va en la
	-- cenefa y en lo que hay encima): asi el parque combina entero.
	-- 03/11/2026: antes se aclaraba al 60 % (suelos casi blancos, "blanco
	-- saturado"); ahora apenas, y conserva el tono cálido de la sala.
	-- (12/11/2026) "los caminos a las estructuras son blancos y contrastan
	-- mal": las explanadas tampoco se aclaran; tiran a tierra.
	local group, center = island(model, "Room_" .. room.id, room.rect, c[1]:Lerp(Color3.fromRGB(96, 82, 66), 0.35), c[2], c[3])
	local _, toward = Lobby.roomFrame(room)
	return group, center, toward
end

--[[
	LA TIENDA, UNA CABAÑA DE MADERA (rehecha otra vez el 03/11/2026, el gran
	rediseño). El dueño: "súper blanca, un blanco súper saturado que no me
	deja ver nada; quiero algo como una cabañita, madera, semi rústico,
	acogedor, más lindo"; "muy pequeña: la skin del día ocupa casi la mitad";
	"la línea de muestra está muy gigante y pasa sobre la entrada".

	  - La parcela creció (rect {13, 0.5, 27, 11}: 84 x 63 studs).
	  - Una CABAÑA de troncos (vigas en dos tonos de miel y nogal), tejado a
	    dos aguas de tejas oscuras con los hastiales en escalones (vóxel),
	    chimenea de piedra con humo, porche con baranda y faroles, ventanas
	    con marco de madera y luz cálida dentro.
	  - Dentro: suelo de tablones, alfombra burdeos con borde de latón,
	    chimenea encendida al fondo a la izquierda, faroles colgados, el
	    mostrador de madera con el tendero y estanterías con muestras de las
	    líneas. El DESTACADO DEL DÍA en un pedestal pequeño con vitrina
	    redonda (ya no ocupa media tienda) y OCHO VITRINAS de madera y
	    cristal a lo largo de las paredes.
	  - Fuera, a la IZQUIERDA del camino de entrada (nunca encima): la
	    pasarela de líneas, una tarima baja con un zigzag pequeño (las líneas
	    van a media escala) y su cartel detrás.

	Lo que se mueve lo pone el cliente (ShopShowcase). Aquí van el edificio
	y los SITIOS: ShopFeatured, ShopCase_1..8, ShopRunway_1..6,
	ShopRunwaySign; y ShopHeader (+ShopTitle), ShopCounter, ShopKeeperSpot y
	ShopSpot (las pruebas y LobbyService los buscan).

	Todo se mide en el marco de la parcela (84 x 63): x a lo ancho, y hacia
	arriba y z hacia la plaza (de -31.5 a 31.5).
]]
local SHELF_COLORS = {
	rgb(40, 40, 48), rgb(242, 234, 216), rgb(178, 28, 52), rgb(32, 72, 170), rgb(28, 140, 104),
	rgb(255, 74, 200), rgb(40, 220, 255), rgb(240, 180, 50), rgb(120, 74, 44), rgb(150, 124, 214),
}
Lobby.SHOP_CASES = {
	{ -29, -21 }, { -29, -13 }, { -29, -5 }, { -29, 3 },
	{ 29, -21 }, { 29, -13 }, { 29, -5 }, { 29, 3 },
}
-- La pasarela: en el patio de delante, a la izquierda del camino.
Lobby.SHOP_RUNWAY = { { -39, 28 }, { -32, 28 }, { -32, 24 }, { -25, 24 }, { -25, 20 }, { -17, 20 } }
Lobby.SHOP_RUNWAY_TOP = 0.9 -- la altura de la cara de arriba del zigzag

local function shopRoom(model, room)
	local group, center, toward = plainRoom(model, room)
	-- La parcela ya no está centrada con la plaza: la cabaña va recta.
	toward = axisToward(toward)
	local right = Vector3.yAxis:Cross(toward)
	local frame = CFrame.fromMatrix(center, right, Vector3.yAxis, toward)
	local HONEY = rgb(176, 122, 69)
	local HONEY_D = rgb(150, 100, 56)
	local WALNUT = rgb(107, 68, 41)
	local WALNUT_D = rgb(74, 46, 28)
	local SHINGLE = rgb(58, 46, 44)
	local SHINGLE_D = rgb(44, 34, 32)
	local STONE = rgb(128, 122, 116)
	local STONE_D = rgb(98, 94, 90)
	local CREAM = rgb(242, 234, 216)
	local BRASS = rgb(217, 164, 65)
	local BURGUNDY = rgb(122, 35, 51)
	local CORAL = rgb(232, 87, 74)
	local GLASS = rgb(255, 226, 170)
	local WOOD = Enum.Material.WoodPlanks
	local H = 16 -- alto de las paredes

	local function box(name, size, x, y, z, color, material, collide)
		local part = Scenery.block(group, center, size, color, 0, material)
		part.Name = name
		part.CFrame = frame * CFrame.new(x, y, z)
		part.CanCollide = collide == true
		return part
	end
	local function glass(name, size, x, y, z, collide, tint, alpha)
		local g = box(name, size, x, y, z, tint or GLASS, Enum.Material.Glass, collide)
		g.Transparency = alpha or 0.55
		g.CastShadow = false
		return g
	end
	local function neon(name, size, x, y, z, color)
		local n = box(name, size, x, y, z, color, Enum.Material.Neon)
		n.CastShadow = false
		return n
	end
	local function upright(name, diameter, height, x, y, z, color, material, collide)
		return disc(group, name, (frame * CFrame.new(x, y, z)).Position, diameter, height, color, material, collide)
	end
	local function glow(part, color, range, brightness)
		local light = Instance.new("PointLight")
		light.Color = color
		light.Range = range
		light.Brightness = brightness or 1
		light.Shadows = false
		light.Parent = part
		return light
	end
	-- Un farol de latón con cristal ámbar y luz cálida.
	local function lantern(name, x, y, z, range)
		box(name .. "Cap", Vector3.new(1.4, 0.4, 1.4), x, y + 1.1, z, BRASS, Enum.Material.Metal)
		box(name .. "Base", Vector3.new(1.4, 0.3, 1.4), x, y - 0.95, z, BRASS, Enum.Material.Metal)
		local core = neon(name, Vector3.new(0.9, 1.5, 0.9), x, y, z, rgb(255, 196, 110))
		for _, c in ipairs({ { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }) do
			box(name .. "Bar", Vector3.new(0.18, 1.8, 0.18), x + c[1] * 0.6, y, z + c[2] * 0.6, BRASS, Enum.Material.Metal)
		end
		glow(core, rgb(255, 200, 130), range or 16, 1.2)
		return core
	end
	local function sign(part, face, text, color, ppStud)
		local gui = Instance.new("SurfaceGui")
		gui.Name = part.Name == "ShopHeader" and "ShopTitle" or "Sign"
		gui.Face = face
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = ppStud or 40
		gui.MaxDistance = 300
		gui.LightInfluence = 0
		gui.Parent = part
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Size = UDim2.fromScale(1, 1)
		t.Font = Enum.Font.GothamBlack
		t.TextScaled = true
		t.TextColor3 = color
		t.Text = text
		t.Parent = gui
		return gui
	end
	-- Una pared de vigas horizontales de x0 a x1 (o de z0 a z1 si `alongZ`),
	-- dejando huecos ({desde, hasta, yAbajo, yArriba}) para puertas y ventanas.
	local function logWall(alongZ, fixed, from, to, holes)
		local row = 0
		local y = 0.4
		while y < H - 0.01 do
			row += 1
			local hgt = math.min(1.6, H - y)
			local cy = y + hgt / 2
			local cuts = {}
			for _, hole in ipairs(holes or {}) do
				if cy > hole[3] and cy < hole[4] then
					table.insert(cuts, hole)
				end
			end
			table.sort(cuts, function(a, b)
				return a[1] < b[1]
			end)
			local segments = {}
			local start = from
			for _, c in ipairs(cuts) do
				table.insert(segments, { start, c[1] })
				start = c[2]
			end
			table.insert(segments, { start, to })
			local color = row % 2 == 0 and HONEY or HONEY_D
			for _, s in ipairs(segments) do
				local len = s[2] - s[1]
				if len > 0.05 then
					local mid = (s[1] + s[2]) / 2
					if alongZ then
						box("ShopLog", Vector3.new(1.4, hgt, len), fixed, cy, mid, color, WOOD, true)
					else
						box("ShopLog", Vector3.new(len, hgt, 1.4), mid, cy, fixed, color, WOOD, true)
					end
				end
			end
			y += hgt
		end
	end
	-- Una ventana con marco de nogal, cruz y alféizar, en una pared.
	local function window(alongZ, fixed, a, b, y0, y1, out)
		local mid, w, hgt, cy = (a + b) / 2, b - a, y1 - y0, (y0 + y1) / 2
		local function at(size, along, y, offset)
			if alongZ then
				return box("ShopWindowFrame", Vector3.new(size.Z, size.Y, size.X), fixed + offset * out, y, along, WALNUT, WOOD)
			end
			return box("ShopWindowFrame", size, along, y, fixed + offset * out, WALNUT, WOOD)
		end
		if alongZ then
			glass("ShopWindow", Vector3.new(0.3, hgt, w), fixed, cy, mid, true)
		else
			glass("ShopWindow", Vector3.new(w, hgt, 0.3), mid, cy, fixed, true)
		end
		at(Vector3.new(w + 1, 0.5, 0.6), mid, y1 + 0.25, 0.5)
		at(Vector3.new(w + 1.4, 0.5, 1.2), mid, y0 - 0.25, 0.6)
		at(Vector3.new(0.4, hgt, 0.5), mid, cy, 0.45)
		at(Vector3.new(w, 0.35, 0.5), mid, cy, 0.45)
		at(Vector3.new(0.5, hgt + 1, 0.6), a - 0.25, cy, 0.5)
		at(Vector3.new(0.5, hgt + 1, 0.6), b + 0.25, cy, 0.5)
	end

	------------------------------------------------------------------
	-- La cabaña
	------------------------------------------------------------------

	local X0, X1, Z0, Z1 = -34, 34, -28, 8
	-- Cimientos de piedra y el suelo de tablones.
	box("ShopFoundation", Vector3.new(70, 0.8, 38), 0, 0, -10, STONE_D, Enum.Material.Cobblestone, true)
	box("ShopFloor", Vector3.new(67, 0.3, 35), 0, 0.5, -10, WALNUT, WOOD, true)
	-- La alfombra: de la puerta al mostrador, burdeos con borde de latón.
	box("ShopRugEdge", Vector3.new(11, 0.1, 26), 0, 0.68, -6, BRASS, Enum.Material.Fabric).CastShadow = false
	box("ShopRug", Vector3.new(10, 0.12, 25), 0, 0.7, -6, BURGUNDY, Enum.Material.Fabric).CastShadow = false
	for k = -1, 1, 2 do
		box("ShopRugStripe", Vector3.new(0.4, 0.13, 25), k * 3.6, 0.71, -6, rgb(170, 70, 60), Enum.Material.Fabric).CastShadow = false
	end

	-- Las paredes de troncos: atrás entera; a los lados con ventanas
	-- altas (sobre las vitrinas); delante la puerta y dos ventanales.
	logWall(false, Z0, X0, X1, { { -27, -21, 9, 13 } })
	for _, side in ipairs({ -1, 1 }) do
		logWall(true, side * X1, Z0, Z1, { { -20, -12, 9.6, 14 }, { -4, 4, 9.6, 14 } })
		window(true, side * X1, -20, -12, 9.6, 14, side)
		window(true, side * X1, -4, 4, 9.6, 14, side)
	end
	logWall(false, Z1, X0, X1, { { -7, 7, 0, 12 }, { -27, -13, 3.5, 11 }, { 13, 27, 3.5, 11 } })
	window(false, Z1, -27, -13, 3.5, 11, 1)
	window(false, Z1, 13, 27, 3.5, 11, 1)
	-- Esquinas: postes gruesos de nogal que asoman.
	for _, x in ipairs({ X0, X1 }) do
		for _, z in ipairs({ Z0, Z1 }) do
			box("ShopCorner", Vector3.new(2.4, H + 0.6, 2.4), x, H / 2 + 0.3, z, WALNUT, WOOD, true)
		end
	end
	-- La puerta: marco de nogal con dintel y una lámpara encima.
	box("ShopDoorFrame", Vector3.new(1.2, 12.6, 1.8), -7.6, 6.7, Z1, WALNUT, WOOD, true)
	box("ShopDoorFrame", Vector3.new(1.2, 12.6, 1.8), 7.6, 6.7, Z1, WALNUT, WOOD, true)
	box("ShopDoorLintel", Vector3.new(16.4, 1.2, 1.8), 0, 12.6, Z1, WALNUT, WOOD, true)
	-- Viga superior que corona las paredes.
	box("ShopBeam", Vector3.new(70, 1, 1.8), 0, H + 0.5, Z1, WALNUT, WOOD)
	box("ShopBeam", Vector3.new(70, 1, 1.8), 0, H + 0.5, Z0, WALNUT, WOOD)

	-- El tejado a dos aguas: dos faldones de tejas y la cumbrera; los
	-- hastiales (los triángulos de delante y detrás) en escalones.
	local RISE, RUN = 12, 36
	local angle = math.atan(RISE / RUN)
	local depth = (Z1 - Z0) + 6
	local zMid = (Z0 + Z1) / 2
	for _, side in ipairs({ -1, 1 }) do
		local len = (RUN + 3) / math.cos(angle)
		local roof = box("ShopRoof", Vector3.new(len, 1.3, depth), 0, 0, zMid, SHINGLE, Enum.Material.Slate, true)
		roof.CFrame = frame * CFrame.new(side * (RUN + 3) / 2, H + RISE - (RUN + 3) / 2 * math.tan(angle) + 0.6, zMid) * CFrame.Angles(0, 0, -side * angle)
		-- hileras de tejas (franjas más oscuras)
		for k = 1, 5 do
			local d = k * len / 6 - len / 2
			local strip = box("ShopShingleRow", Vector3.new(0.6, 0.25, depth), 0, 0, zMid, SHINGLE_D, Enum.Material.Slate)
			strip.CFrame = roof.CFrame * CFrame.new(d, 0.7, 0)
			strip.CastShadow = false
		end
	end
	box("ShopRidge", Vector3.new(2, 1.4, depth + 0.4), 0, H + RISE + 0.9, zMid, WALNUT_D, WOOD)
	for _, z in ipairs({ Z0, Z1 }) do
		local steps = 12
		for k = 0, steps - 1 do
			local w = (X1 - X0) * (1 - (k + 0.5) / steps)
			box("ShopGable", Vector3.new(w, RISE / steps, 1.3), 0, H + 1 + (k + 0.5) * RISE / steps, z, k % 2 == 0 and HONEY or HONEY_D, WOOD, true)
		end
	end

	-- El letrero: una tabla de nogal en el hastial de delante, con borde de
	-- latón, TIENDA en crema y la línea en zigzag debajo (el logo).
	local header = box("ShopHeader", Vector3.new(24, 5, 0.8), 0, H + 4.6, Z1 + 1.2, WALNUT_D, WOOD)
	sign(header, Enum.NormalId.Back, "TIENDA", CREAM, 30)
	box("ShopHeaderTrim", Vector3.new(25, 0.4, 0.9), 0, H + 7.2, Z1 + 1.2, BRASS, Enum.Material.Metal)
	box("ShopHeaderTrim", Vector3.new(25, 0.4, 0.9), 0, H + 2, Z1 + 1.2, BRASS, Enum.Material.Metal)
	local zig = { { -9, 0 }, { -5, 0 }, { -3, -1 }, { 3, -1 }, { 5, 0 }, { 9, 0 } }
	for i = 1, #zig - 1 do
		local a = (frame * CFrame.new(zig[i][1], H + 1.3 + zig[i][2] * 0.6, Z1 + 1.8)).Position
		local b = (frame * CFrame.new(zig[i + 1][1], H + 1.3 + zig[i + 1][2] * 0.6, Z1 + 1.8)).Position
		bar(group, "ShopZigzag", (a + b) / 2, (b - a).Unit, (b - a).Magnitude + 0.4, 0.4, 0.4, CORAL, Enum.Material.Neon).CastShadow = false
	end
	-- Cadenas de latón de las que cuelga.
	for _, x in ipairs({ -10, 10 }) do
		box("ShopHeaderChain", Vector3.new(0.25, 1.6, 0.25), x, H + 8, Z1 + 1.2, BRASS, Enum.Material.Metal)
	end

	-- La chimenea: de piedra, atraviesa el tejado; humo que sube.
	local fx, fz = -22, Z0 + 1.6
	box("ShopChimney", Vector3.new(6, H + RISE + 2, 3.4), fx, (H + RISE + 2) / 2, fz - 0.4, STONE, Enum.Material.Cobblestone, true)
	box("ShopChimneyCap", Vector3.new(6.8, 0.8, 4.2), fx, H + RISE + 2.4, fz - 0.4, STONE_D, Enum.Material.Cobblestone)
	do
		local puff = box("ShopSmoke", Vector3.new(1, 1, 1), fx, H + RISE + 3, fz - 0.4, STONE)
		puff.Transparency = 1
		local smoke = Instance.new("ParticleEmitter")
		smoke.Texture = "rbxasset://textures/particles/smoke_main.dds"
		smoke.Rate = 3
		smoke.Lifetime = NumberRange.new(4, 6)
		smoke.Speed = NumberRange.new(2, 3)
		smoke.SpreadAngle = Vector2.new(10, 10)
		smoke.Size = NumberSequence.new(2, 6)
		smoke.Transparency = NumberSequence.new(0.6, 1)
		smoke.Color = ColorSequence.new(rgb(200, 196, 190))
		smoke.Acceleration = Vector3.new(1, 0.5, 0)
		smoke.Parent = puff
	end
	-- El hogar dentro: boca negra, fuego y la repisa con dos velas.
	box("ShopHearth", Vector3.new(6.4, 7, 2), fx, 4, fz + 1.4, STONE, Enum.Material.Cobblestone, true)
	box("ShopHearthMouth", Vector3.new(3.6, 3, 0.4), fx, 2.3, fz + 2.3, rgb(20, 16, 14))
	local fire = neon("ShopFire", Vector3.new(2.2, 1, 0.6), fx, 1.4, fz + 2.1, rgb(255, 140, 40))
	glow(fire, rgb(255, 150, 70), 22, 1.6)
	do
		local flames = Instance.new("Fire")
		flames.Size = 3
		flames.Heat = 4
		flames.Color = rgb(255, 140, 50)
		flames.SecondaryColor = rgb(255, 210, 90)
		flames.Parent = fire
	end
	box("ShopMantel", Vector3.new(7.6, 0.6, 2.6), fx, 7.8, fz + 1.6, WALNUT, WOOD)
	for _, dx in ipairs({ -2.4, 2.4 }) do
		box("ShopCandle", Vector3.new(0.5, 1.2, 0.5), fx + dx, 8.7, fz + 1.8, CREAM)
		neon("ShopFlame", Vector3.new(0.25, 0.4, 0.25), fx + dx, 9.5, fz + 1.8, rgb(255, 210, 120))
	end

	-- Faroles colgados de las vigas, a lo largo del pasillo.
	for _, z in ipairs({ -20, -10, 0 }) do
		box("ShopLampChain", Vector3.new(0.2, 4, 0.2), 0, H + 1.5, z, BRASS, Enum.Material.Metal)
		lantern("ShopLantern", 0, H - 1.6, z, 24)
	end
	-- Vigas del techo (se ven desde dentro).
	for _, z in ipairs({ -22, -12, -2 }) do
		box("ShopCeilingBeam", Vector3.new(68, 1, 1.2), 0, H - 0.2, z, WALNUT_D, WOOD)
	end

	------------------------------------------------------------------
	-- Al fondo: el mostrador y las estanterías
	------------------------------------------------------------------

	box("ShopCounter", Vector3.new(16, 3.6, 3), 0, 2.4, -21, WALNUT, WOOD, true)
	box("ShopCounterTop", Vector3.new(17, 0.4, 3.6), 0, 4.4, -21, HONEY, WOOD)
	box("ShopCounterTrim", Vector3.new(16.2, 0.3, 3.2), 0, 1, -21, BRASS, Enum.Material.Metal)
	for k = -3, 3 do
		box("ShopCounterPanel", Vector3.new(1.8, 2.2, 0.1), k * 2.2, 2.6, -19.45, HONEY_D, WOOD)
	end
	box("ShopRegister", Vector3.new(2, 1.3, 1.5), 5.5, 5.25, -21.3, BRASS, Enum.Material.Metal)
	box("ShopRegisterKeys", Vector3.new(1.6, 0.2, 0.8), 5.5, 5.95, -20.8, CREAM)
	-- Un cuenco de notas (monedas) de latón sobre el mostrador.
	for k = 0, 5 do
		local coin = box("ShopCoin", Vector3.new(0.2, 0.9, 0.9), -5 + (k % 3) * 0.9, 5 + math.floor(k / 3) * 0.25, -21 + (k % 2) * 0.4, BRASS, Enum.Material.Metal)
		coin.Shape = Enum.PartType.Cylinder
	end
	-- Estanterías de madera en la pared del fondo, con muestras de línea.
	local n = 0
	for row, y in ipairs({ 6.2, 9.4, 12.6 }) do
		box("ShopShelf", Vector3.new(30, 0.4, 2), 8, y, Z0 + 1.6, WALNUT, WOOD)
		for k = -3, 3 do
			n += 1
			local color = SHELF_COLORS[(n - 1) % #SHELF_COLORS + 1]
			local x = 8 + k * 4 + (row % 2 == 0 and 1.6 or 0)
			box("ShelfSample", Vector3.new(2, 0.7, 0.7), x - 0.4, y + 0.55, Z0 + 1.6, color)
			box("ShelfSample", Vector3.new(0.7, 0.7, 1.4), x + 0.65, y + 0.55, Z0 + 2, color)
		end
	end
	for _, x in ipairs({ -7, 23 }) do
		box("ShopShelfSide", Vector3.new(0.6, 9, 2.2), x, 8.4, Z0 + 1.6, WALNUT_D, WOOD)
	end

	-- El tendero, detrás del mostrador, mirando a la plaza.
	local keeperAt = (frame * CFrame.new(0, 0.65, -24)).Position
	local keeper = anchor(group, "ShopKeeperSpot", keeperAt)
	keeper.CFrame = CFrame.lookAt(keeperAt, keeperAt + toward)
	-- Acercarse al mostrador abre la tienda (por delante del tendero).
	local spot = anchor(group, "ShopSpot", (frame * CFrame.new(0, 0, -17)).Position)
	trigger(spot, "shop", "shop", 4)

	------------------------------------------------------------------
	-- El destacado del día: un pedestal pequeño con vitrina redonda
	------------------------------------------------------------------

	local fzz = -7
	upright("ShopFeaturedBase", 6, 1.2, 0, 1.2, fzz, WALNUT, WOOD, true)
	upright("ShopFeaturedRing", 6.4, 0.3, 0, 1.85, fzz, BRASS, Enum.Material.Metal, false)
	upright("ShopFeaturedTop", 5, 0.3, 0, 2, fzz, BURGUNDY, Enum.Material.Fabric, false)
	local dome = upright("ShopFeaturedDome", 5.4, 5.6, 0, 4.9, fzz, rgb(220, 236, 255), Enum.Material.Glass, true)
	dome.Transparency = 0.86
	dome.CastShadow = false
	upright("ShopFeaturedCap", 5.8, 0.4, 0, 7.8, fzz, BRASS, Enum.Material.Metal, false)
	local spotPart = box("ShopFeaturedSpot", Vector3.new(1.2, 0.8, 1.2), 0, H - 1, fzz, BRASS, Enum.Material.Metal)
	local spotLight = Instance.new("SpotLight")
	spotLight.Face = Enum.NormalId.Bottom
	spotLight.Angle = 30
	spotLight.Range = 20
	spotLight.Brightness = 2.5
	spotLight.Color = rgb(255, 230, 190)
	spotLight.Parent = spotPart
	local featuredAt = (frame * CFrame.new(0, 2.15, fzz)).Position
	local featured = anchor(group, "ShopFeatured", featuredAt)
	featured.CFrame = CFrame.lookAt(featuredAt, featuredAt + toward)
	--[[
		(04/11/2026, el dueño: "nada de letreros flotantes; que sea un
		letrero integrado a la vitrina, como las descripciones de las
		cajas".) Un ATRIL de nogal delante del destacado con su placa
		inclinada (ShopFeaturedTag): el cliente (ShopShowcase) escribe en
		su cara de atrás "DESTACADO DEL DÍA", el nombre, la rareza y el
		precio. Igual cada vitrina (ShopCaseTag_i) y la pasarela
		(ShopRunwayTag).
	]]
	box("ShopFeaturedLectern", Vector3.new(0.6, 1.8, 0.6), 0, 0.9, fzz + 4.3, WALNUT_D, WOOD, true)
	box("ShopFeaturedLecternFoot", Vector3.new(1.8, 0.2, 1.2), 0, 0.1, fzz + 4.3, WALNUT_D, WOOD)
	local plaque = box("ShopFeaturedTag", Vector3.new(4.4, 2.2, 0.25), 0, 2, fzz + 4.3, WALNUT_D, WOOD)
	plaque.CFrame = frame * CFrame.new(0, 2, fzz + 4.3) * CFrame.Angles(math.rad(-35), 0, 0)
	local plaqueTrim = box("ShopFeaturedTagTrim", Vector3.new(4.6, 2.4, 0.2), 0, 2, fzz + 4.38, BRASS, Enum.Material.Metal)
	plaqueTrim.CFrame = plaque.CFrame * CFrame.new(0, 0, -0.08)

	------------------------------------------------------------------
	-- A los lados: las ocho vitrinas de madera y cristal
	------------------------------------------------------------------

	for i, spec in ipairs(Lobby.SHOP_CASES) do
		local x, z = spec[1], spec[2]
		box("ShopCaseBase", Vector3.new(5.6, 2.6, 5.6), x, 1.8, z, WALNUT, WOOD, true)
		box("ShopCaseTrim", Vector3.new(5.8, 0.3, 5.8), x, 3.15, z, BRASS, Enum.Material.Metal)
		glass("ShopCaseGlass", Vector3.new(5.2, 6.4, 5.2), x, 6.5, z, true, rgb(220, 236, 255), 0.82)
		for _, c in ipairs({ { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }) do
			box("ShopCasePost", Vector3.new(0.4, 6.4, 0.4), x + c[1] * 2.6, 6.5, z + c[2] * 2.6, WALNUT_D, WOOD)
		end
		box("ShopCaseCap", Vector3.new(5.8, 0.6, 5.8), x, 10, z, WALNUT, WOOD)
		local bulb = neon("ShopCaseBulb", Vector3.new(0.8, 0.3, 0.8), x, 9.55, z, rgb(255, 230, 190))
		glow(bulb, rgb(255, 225, 180), 10, 0.9)
		local at = (frame * CFrame.new(x, 3.3, z)).Position
		local inward = (frame * CFrame.new(0, 3.3, z)).Position - at
		local case = anchor(group, "ShopCase_" .. i, at)
		case.CFrame = CFrame.lookAt(at, at + inward.Unit)
		-- su placa, en la cara del mueble que da al pasillo (el cliente
		-- escribe en su cara Front)
		local plateAt = (frame * CFrame.new(x - math.sign(x) * 2.88, 1.85, z)).Position
		local plate = box("ShopCaseTag_" .. i, Vector3.new(4.2, 1.7, 0.16), 0, 0, 0, WALNUT_D, WOOD)
		plate.CFrame = CFrame.lookAt(plateAt, plateAt + inward.Unit)
		local plateTrim = box("ShopCaseTagTrim", Vector3.new(4.4, 1.9, 0.1), 0, 0, 0, BRASS, Enum.Material.Metal)
		plateTrim.CFrame = plate.CFrame * CFrame.new(0, 0, 0.1)
	end

	-- Una planta en maceta de madera a cada lado de la puerta, por dentro.
	for _, side in ipairs({ -1, 1 }) do
		box("ShopPlanter", Vector3.new(2.6, 2.4, 2.6), side * 11, 1.85, 5, WALNUT, WOOD, true)
		for k, h in ipairs({ 2.2, 1.6, 1 }) do
			box("ShopPlant", Vector3.new(h, h, h), side * 11 + (k - 2) * 0.4, 3.3 + k * 0.9, 5 + (k % 2) * 0.3, k == 2 and rgb(70, 130, 60) or rgb(56, 110, 50))
		end
	end

	------------------------------------------------------------------
	-- Fuera: el porche y la pasarela de líneas
	------------------------------------------------------------------

	box("ShopPorch", Vector3.new(70, 0.6, 7), 0, 0.5, Z1 + 4.4, WALNUT, WOOD, true)
	box("ShopStep", Vector3.new(16, 0.35, 2), 0, 0.2, Z1 + 8.6, WALNUT_D, WOOD, true)
	for _, x in ipairs({ -34, -27, -20, -13, -8, 8, 13, 20, 27, 34 }) do
		box("ShopRailPost", Vector3.new(0.7, 3.2, 0.7), x, 2.2, Z1 + 7.6, WALNUT_D, WOOD, true)
	end
	for _, span in ipairs({ { -34, -8 }, { 8, 34 } }) do
		local mid, w = (span[1] + span[2]) / 2, span[2] - span[1]
		box("ShopRail", Vector3.new(w + 0.7, 0.4, 0.5), mid, 3.6, Z1 + 7.6, HONEY, WOOD, true)
		box("ShopRail", Vector3.new(w + 0.7, 0.3, 0.4), mid, 2.2, Z1 + 7.6, HONEY_D, WOOD)
	end
	-- Postes del porche que sostienen el alero, con un farol en los de la puerta.
	for _, x in ipairs({ -20, -8, 8, 20 }) do
		box("ShopPorchPost", Vector3.new(1, 13, 1), x, 7, Z1 + 6.6, WALNUT_D, WOOD, true)
	end
	box("ShopEave", Vector3.new(44, 0.8, 8), 0, 13.6, Z1 + 3.8, SHINGLE, Enum.Material.Slate)
	lantern("ShopPorchLantern", -8, 10.6, Z1 + 5.8, 18)
	lantern("ShopPorchLantern", 8, 10.6, Z1 + 5.8, 18)
	-- Un banco de madera en el porche.
	box("ShopBench", Vector3.new(6, 0.5, 1.8), 24, 1.9, Z1 + 3.2, HONEY, WOOD, true)
	box("ShopBenchBack", Vector3.new(6, 1.8, 0.4), 24, 3, Z1 + 2.4, HONEY, WOOD)
	for _, dx in ipairs({ -2.6, 2.6 }) do
		box("ShopBenchLeg", Vector3.new(0.4, 1.4, 1.6), 24 + dx, 1.1, Z1 + 3.2, WALNUT_D, WOOD)
	end

	-- La pasarela: tarima baja de tablones a la izquierda del camino, con
	-- un zigzag de baldosas crema; las líneas que corren son pequeñas
	-- (ShopShowcase.RUNWAY_SCALE) y no pasan por la entrada.
	box("ShopRunwayDeck", Vector3.new(28, 0.6, 15), -28, 0.3, 24, WALNUT, WOOD, true)
	box("ShopRunwayEdge", Vector3.new(28.6, 0.2, 15.6), -28, 0.05, 24, BRASS, Enum.Material.Metal)
	local top = Lobby.SHOP_RUNWAY_TOP
	for i = 1, #Lobby.SHOP_RUNWAY - 1 do
		local a, b = Lobby.SHOP_RUNWAY[i], Lobby.SHOP_RUNWAY[i + 1]
		local mx, mz = (a[1] + b[1]) / 2, (a[2] + b[2]) / 2
		local lx, lz = math.abs(b[1] - a[1]) + 2.4, math.abs(b[2] - a[2]) + 2.4
		box("ShopRunwayTile", Vector3.new(lx, 0.2, lz), mx, top - 0.1, mz, CREAM, nil, false).CastShadow = false
	end
	for i, p in ipairs(Lobby.SHOP_RUNWAY) do
		anchor(group, "ShopRunway_" .. i, (frame * CFrame.new(p[1], top, p[2])).Position)
	end
	-- Su cartel, detrás de la tarima (hacia el porche), mirando a la plaza.
	for _, x in ipairs({ -36, -20 }) do
		box("ShopRunwayPost", Vector3.new(0.8, 6, 0.8), x, 3.3, 16.8, WALNUT_D, WOOD, true)
	end
	local board = box("ShopRunwayArch", Vector3.new(17, 2.6, 0.5), -28, 5.2, 16.8, WALNUT_D, WOOD)
	sign(board, Enum.NormalId.Back, "PRUEBA LAS LÍNEAS", CREAM, 30)
	box("ShopRunwayTrim", Vector3.new(17.4, 0.3, 0.6), -28, 6.6, 16.8, BRASS, Enum.Material.Metal)
	local signAt = (frame * CFrame.new(-28, 5.2, 16.8)).Position
	anchor(group, "ShopRunwaySign", signAt)
	-- la placa con lo que corre ahora, colgada bajo el cartel entre los
	-- postes (el cliente escribe en su cara Back, la de la plaza)
	local runTag = box("ShopRunwayTag", Vector3.new(9, 1.8, 0.3), -28, 2.6, 16.8, WALNUT_D, WOOD)
	runTag.Name = "ShopRunwayTag"
	box("ShopRunwayTagTrim", Vector3.new(9.3, 2.1, 0.2), -28, 2.6, 16.62, BRASS, Enum.Material.Metal)
	for _, x in ipairs({ -31.5, -24.5 }) do
		box("ShopRunwayChain", Vector3.new(0.12, 1, 0.12), x, 4, 16.8, rgb(46, 42, 44), Enum.Material.Metal)
	end

	-- Faroles en postes a lo largo del camino de entrada.
	for _, z in ipairs({ 20, 28 }) do
		for _, side in ipairs({ -1, 1 }) do
			box("ShopPathPost", Vector3.new(0.6, 5, 0.6), side * 8, 2.5, z, WALNUT_D, WOOD, true)
			lantern("ShopPathLantern", side * 8, 5.9, z, 14)
		end
	end
end

--[[
	EL ESCENARIO DEL CAMPAMENTO (rehecho el 04/11/2026, el dueño: "el
	escenario se sigue viendo muy desentonado con el mundo"). Antes: concha
	ciruela, marquesina plana, cabina de DJ, altavoces con aros de neón,
	ecualizador, notas flotantes y bola de disco. Ahora, un escenario de
	madera de pueblo:
	  - la TARIMA de tablones sobre un zócalo de piedra, con dos escalones,
	    filete de latón y candilejas (farolitos) en el borde;
	  - la PARED de fondo de tablas verticales con travesaños y dos alas
	    abiertas;
	  - el TEJADO a dos aguas de pizarra (la cumbrera de delante atrás) sobre
	    cuatro postes con tornapuntas, el frontón de tablas en escalones con
	    el letrero ESCENARIO (StageHeader) y faroles colgados de la viga;
	  - encima, los INSTRUMENTOS: un piano de pared con su banqueta, una
	    batería (bombo burdeos, tambores y platillos de latón) y un
	    contrabajo en su soporte; dos altavoces de madera con rejilla;
	  - la PISTA de tablones (DanceTile; el cliente enciende algunos en
	    tonos cálidos al ritmo), luces de feria cálidas y bancas a los lados.
	Delante de la tarima se abren las canciones (MusicSpot).
]]
local function musicRoom(model, room)
	local group, center, toward = plainRoom(model, room)
	toward = axisToward(toward)
	local k = kit(group, center, toward)
	local walnut, walnutD, honey = rgb(118, 78, 48), rgb(74, 46, 28), rgb(150, 104, 62)
	local brass, iron, slate = rgb(196, 150, 70), rgb(46, 42, 44), rgb(58, 54, 62)
	local stone, cream, burgundy = rgb(126, 120, 112), rgb(226, 214, 190), rgb(122, 35, 51)
	local WOOD, METAL = Enum.Material.WoodPlanks, Enum.Material.Metal
	local r = room.rect

	-- La pista: tablones que el cliente enciende al ritmo.
	for gx = r[1] + 1, r[3] - 4 do
		for gy = r[2] + 1, r[4] - 2 do
			local tile = Scenery.block(group, Lobby.at(gx + 0.5, gy + 0.5, 0.06), Vector3.new(U - 0.3, 0.12, U - 0.3), (gx + gy) % 2 == 0 and honey or rgb(132, 92, 56), 0, WOOD)
			tile.Name = "DanceTile"
			tile.CastShadow = false
			tile:SetAttribute("I", gx)
			tile:SetAttribute("J", gy)
		end
	end

	-- LA TARIMA
	k.box("StageSkirt", Vector3.new(40.4, 1, 14.4), 0, 0.5, -15, stone, Enum.Material.Cobblestone, true)
	k.box("Stage", Vector3.new(40, 0.4, 14), 0, 1.2, -15, walnut, WOOD, true)
	k.box("StageTrim", Vector3.new(40.6, 0.25, 0.3), 0, 1.3, -7.85, brass, METAL)
	k.box("StageStep", Vector3.new(12, 0.45, 1.4), 0, 0.23, -6.3, walnutD, WOOD, true)
	k.box("StageStep", Vector3.new(12, 0.9, 1.4), 0, 0.45, -7.4, walnut, WOOD, true)
	-- candilejas: farolitos en el borde de la tarima
	for x = -18, 18, 6 do
		if math.abs(x) > 6 then
			k.box("Footlight", Vector3.new(0.9, 0.4, 0.6), x, 1.6, -8.5, iron, METAL)
			local glowP = k.box("FootlightGlow", Vector3.new(0.7, 0.3, 0.2), x, 1.6, -8.2, rgb(255, 206, 140), Enum.Material.Neon)
			glowP.CastShadow = false
		end
	end

	-- LA PARED de fondo y sus alas
	k.box("Shell", Vector3.new(40, 14, 0.8), 0, 8.4, -22.4, walnut, WOOD, true)
	for x = -18, 18, 4 do
		k.box("ShellBoard", Vector3.new(0.25, 14, 0.9), x, 8.4, -22.3, walnutD, WOOD)
	end
	for _, y in ipairs({ 4, 12 }) do
		k.box("ShellBatten", Vector3.new(40.2, 0.5, 1), 0, y, -22.2, walnutD, WOOD)
	end
	for _, side in ipairs({ -1, 1 }) do
		local wing = k.box("ShellWing", Vector3.new(0.8, 14, 8), side * 21, 8.4, -18.5, walnut, WOOD, true)
		wing.CFrame = k.at(side * 21.3, 8.4, -18.5) * CFrame.Angles(0, side * math.rad(14), 0)
	end

	-- LOS POSTES, la viga de delante y las tornapuntas
	for _, side in ipairs({ -1, 1 }) do
		for _, z in ipairs({ -5.5, -22.5 }) do
			k.box("CanopyPost", Vector3.new(1.4, 15.4, 1.4), side * 21, 8.7, z, walnutD, WOOD, true)
			k.box("CanopyPostFoot", Vector3.new(2.2, 1.2, 2.2), side * 21, 1.6, z, stone, Enum.Material.Cobblestone, true)
		end
		local brace = k.box("CanopyBrace", Vector3.new(0.6, 6, 0.6), side * 18.8, 13.6, -5.5, walnutD, WOOD)
		brace.CFrame = k.at(side * 18.9, 13.9, -5.5) * CFrame.Angles(0, 0, side * math.rad(45))
	end
	k.box("CanopyBeam", Vector3.new(44, 1.4, 1.4), 0, 16.4, -5.5, walnutD, WOOD, true)
	k.box("CanopyBeam", Vector3.new(44, 1.4, 1.4), 0, 16.4, -22.5, walnutD, WOOD, true)

	-- EL TEJADO a dos aguas, la cumbrera de delante atrás
	local RUN, RISE = 22.5, 8
	local ang = math.atan(RISE / RUN)
	local slope = math.sqrt(RUN * RUN + RISE * RISE)
	for _, side in ipairs({ -1, 1 }) do
		local roof = k.box("Canopy", Vector3.new(slope + 1, 0.8, 20), 0, 0, 0, slate, Enum.Material.Slate, true)
		roof.CFrame = k.at(side * RUN / 2, 17.1 + RISE / 2, -14) * CFrame.Angles(0, 0, -side * ang)
		-- tejas en hileras
		for row = 1, 4 do
			local band = k.box("CanopyShingle", Vector3.new(0.3, 0.25, 20.2), 0, 0, 0, rgb(70, 64, 72), Enum.Material.Slate)
			band.CFrame = roof.CFrame * CFrame.new(-side * (slope / 2 - row * slope / 5), 0.45, 0) * CFrame.Angles(0, 0, 0)
		end
	end
	k.box("CanopyRidge", Vector3.new(1.2, 1, 21), 0, 17.4 + RISE, -14, walnutD, WOOD)
	-- el frontón de delante, de tablas en escalones, con el letrero
	for s = 0, 6 do
		local w = 44 * (1 - (s + 0.5) / 7)
		k.box("CanopyGable", Vector3.new(w, 1.15, 0.6), 0, 17.6 + s * 1.15, -4.9, s % 2 == 0 and walnut or honey, WOOD)
	end
	local header = k.box("StageHeader", Vector3.new(18, 2.6, 0.5), 0, 19.6, -4.4, walnutD, WOOD)
	headerSign(header, "ESCENARIO", cream)
	k.box("StageHeaderTrim", Vector3.new(18.4, 0.25, 0.6), 0, 21, -4.4, brass, METAL)
	k.box("StageHeaderTrim", Vector3.new(18.4, 0.25, 0.6), 0, 18.2, -4.4, brass, METAL)
	-- faroles colgados de la viga
	for _, x in ipairs({ -13, -4.5, 4.5, 13 }) do
		k.box("CanopyChain", Vector3.new(0.12, 1.6, 0.12), x, 14.9, -5.5, iron, METAL)
		k.box("CanopyLanternCap", Vector3.new(1, 0.25, 1), x, 14, -5.5, iron, METAL)
		local lamp = k.box("CanopyLantern", Vector3.new(0.8, 1.1, 0.8), x, 13.3, -5.5, rgb(255, 206, 140), Enum.Material.Neon)
		lamp.CastShadow = false
		if x == -4.5 or x == 4.5 then
			local light = Instance.new("PointLight")
			light.Color = rgb(255, 200, 140)
			light.Range = 18
			light.Brightness = 1
			light.Parent = lamp
		end
	end

	-- LOS INSTRUMENTOS (sobre la tarima, y = 1.4)
	local floorY = 1.4
	do -- el piano de pared, a la izquierda
		local px, pz = -12, -19
		k.box("Piano", Vector3.new(6, 4.4, 2), px, floorY + 2.2, pz, walnutD, WOOD, true)
		k.box("PianoTop", Vector3.new(6.3, 0.3, 2.3), px, floorY + 4.55, pz, walnut, WOOD)
		k.box("PianoKeybed", Vector3.new(5.6, 0.5, 1.3), px, floorY + 2.6, pz + 1.5, walnutD, WOOD)
		k.box("PianoKeys", Vector3.new(5.2, 0.15, 0.9), px, floorY + 2.92, pz + 1.6, cream)
		for i = -7, 7 do
			if i % 7 ~= 2 and i % 7 ~= 5 then
				k.box("PianoBlackKey", Vector3.new(0.18, 0.12, 0.5), px + i * 0.33, floorY + 3.04, pz + 1.4, rgb(30, 26, 26))
			end
		end
		k.box("PianoMusic", Vector3.new(2.4, 1.2, 0.1), px, floorY + 3.8, pz + 1.05, cream)
		k.box("PianoBench", Vector3.new(3.4, 0.4, 1.3), px, floorY + 1.6, pz + 3.6, walnut, WOOD, true)
		for _, dx in ipairs({ -1.4, 1.4 }) do
			k.box("PianoBenchLeg", Vector3.new(0.3, 1.4, 1), px + dx, floorY + 0.7, pz + 3.6, walnutD, WOOD)
		end
	end
	do -- la batería, al centro y al fondo
		local dx, dz = 0, -18.5
		k.box("DrumRiser", Vector3.new(10, 0.6, 7), dx, floorY + 0.3, dz, walnutD, WOOD, true)
		local y0 = floorY + 0.6
		k.box("BassDrum", Vector3.new(2.6, 2.6, 1.8), dx, y0 + 1.3, dz + 1, burgundy, Enum.Material.Fabric, true)
		k.box("BassDrumHead", Vector3.new(2.2, 2.2, 0.1), dx, y0 + 1.3, dz + 1.95, cream)
		k.box("BassDrumHoop", Vector3.new(2.7, 0.2, 1.9), dx, y0 + 2.55, dz + 1, brass, METAL)
		for _, t in ipairs({ { -1.6, 3.3, 0.4, 1.3 }, { 1.6, 3.3, 0.4, 1.3 }, { -2.8, 1.4, 1.8, 1.6 } }) do
			k.box("Tom", Vector3.new(t[4], 0.9, t[4]), dx + t[1], y0 + t[2], dz + t[3], burgundy, Enum.Material.Fabric)
			k.box("TomHead", Vector3.new(t[4] - 0.2, 0.08, t[4] - 0.2), dx + t[1], y0 + t[2] + 0.48, dz + t[3], cream)
			if t[2] < 2 then
				for _, lx in ipairs({ -0.5, 0.5 }) do
					k.box("TomLeg", Vector3.new(0.12, t[2], 0.12), dx + t[1] + lx, y0 + t[2] / 2, dz + t[3], iron, METAL)
				end
			end
		end
		for _, c in ipairs({ { -3.6, 4.6, -0.6 }, { 3.6, 4.2, -0.2 } }) do
			k.box("CymbalStand", Vector3.new(0.14, c[2], 0.14), dx + c[1], y0 + c[2] / 2, dz + c[3], iron, METAL)
			local cym = k.box("Cymbal", Vector3.new(2.2, 0.08, 2.2), dx + c[1], y0 + c[2], dz + c[3], brass, METAL)
			cym.CFrame = k.at(dx + c[1], y0 + c[2], dz + c[3]) * CFrame.Angles(math.rad(8), math.rad(45), 0)
		end
		k.box("DrumStool", Vector3.new(1.2, 0.3, 1.2), dx, y0 + 1.7, dz - 1.6, walnut, WOOD, true)
		k.box("DrumStoolLeg", Vector3.new(0.2, 1.6, 0.2), dx, y0 + 0.8, dz - 1.6, iron, METAL)
	end
	do -- el contrabajo en su soporte, a la derecha
		local bx, bz = 12, -18.5
		local body = k.box("BassBody", Vector3.new(2.6, 3.6, 1), bx, floorY + 2.4, bz, honey, WOOD)
		body.CFrame = k.at(bx, floorY + 2.4, bz) * CFrame.Angles(0, 0, math.rad(-8))
		local waist = k.box("BassWaist", Vector3.new(1.8, 1.2, 1), 0, 0, 0, honey, WOOD)
		waist.CFrame = body.CFrame * CFrame.new(0, 2.3, 0)
		local upper = k.box("BassUpper", Vector3.new(2.2, 1.6, 1), 0, 0, 0, honey, WOOD)
		upper.CFrame = body.CFrame * CFrame.new(0, 3.6, 0)
		local neck = k.box("BassNeck", Vector3.new(0.35, 4, 0.35), 0, 0, 0, walnutD, WOOD)
		neck.CFrame = body.CFrame * CFrame.new(0, 6.2, 0.2)
		local scroll = k.box("BassScroll", Vector3.new(0.5, 0.7, 0.5), 0, 0, 0, walnutD, WOOD)
		scroll.CFrame = body.CFrame * CFrame.new(0, 8.4, 0.2)
		local strings = k.box("BassStrings", Vector3.new(0.4, 6, 0.05), 0, 0, 0, cream)
		strings.CFrame = body.CFrame * CFrame.new(0, 3.6, 0.55)
		k.box("BassStand", Vector3.new(2, 0.3, 1.6), bx, floorY + 0.15, bz, iron, METAL)
	end
	-- dos altavoces de madera con rejilla
	for _, side in ipairs({ -1, 1 }) do
		local sx = side * 17
		k.box("SpeakerTower", Vector3.new(3.6, 6, 2.6), sx, floorY + 3, -12, walnutD, WOOD, true)
		k.box("SpeakerGrille", Vector3.new(3, 5.2, 0.2), sx, floorY + 3, -10.65, rgb(52, 44, 40), Enum.Material.Fabric)
		for _, y in ipairs({ 0.2, 5.8 }) do
			k.box("SpeakerTrim", Vector3.new(3.8, 0.2, 2.8), sx, floorY + y, -12, brass, METAL)
		end
	end

	-- Luces de feria cálidas de la viga a dos postes al borde de la pista,
	-- y bancas a los lados de la pista.
	for _, side in ipairs({ -1, 1 }) do
		k.box("LightPole", Vector3.new(0.6, 9, 0.6), side * 22, 4.5, 18, walnutD, WOOD)
		k.box("LightPoleCap", Vector3.new(0.9, 0.3, 0.9), side * 22, 9.1, 18, brass, METAL)
		stringLights(group, k.at(side * 21, 16, -5.5).Position, k.at(side * 22, 9, 18).Position, 1.5)
		local p = k.at(side * 24.5, 0, 6).Position
		parkBench(group, CFrame.lookAt(p, k.at(0, 0, 6).Position))
	end
	stringLights(group, k.at(-22, 9, 18).Position, k.at(22, 9, 18).Position, 2.5)

	local spot = anchor(group, "MusicSpot", k.at(0, 0, -4).Position)
	trigger(spot, "music", "music", 6.5)
end

--[[
	EL PABELLÓN DEL DESAFÍO (rehecho el 04/11/2026: "no solo un recolor,
	mejor estructura, más grande y detallado"). En su parcela alargada
	(42 x 60): una plataforma de piedra de dos escalones con filete de
	latón; ocho columnas de mármol (de cubitos) con basa y capitel de latón;
	un techo escalonado de pizarra en cuatro pisos con remates de latón y el
	TROFEO arriba; dentro, el pedestal del reto con la gema que gira
	(GemAnchor, cliente). Delante, el camino ceremonial: losas, pebeteros
	de piedra con fuego y estandartes burdeos con la línea en zigzag; a los
	lados bancos mirando al pabellón, setos bajos y faroles. El letrero
	(DailyHeader) cuelga de su pórtico de nogal. Pisar delante del pedestal
	abre el desafío del día (DailySpot).
]]
local function dailyRoom(model, room)
	local group, center, toward = plainRoom(model, room)
	toward = axisToward(toward)
	local k = kit(group, center, toward)
	local MARBLE, SLATE, WOOD, METAL = Enum.Material.Marble, Enum.Material.Slate, Enum.Material.WoodPlanks, Enum.Material.Metal
	local marble = rgb(232, 224, 208)
	local stone = rgb(120, 114, 106)
	local stoneD = rgb(92, 88, 82)
	local slate = rgb(58, 54, 62)
	local brass = rgb(217, 164, 65)
	local walnut, walnutD = rgb(107, 68, 41), rgb(74, 46, 28)
	local burgundy = rgb(122, 35, 51)
	local coral = rgb(232, 87, 74)
	local cream = rgb(242, 234, 216)
	local rng = Random.new(53)
	local cz = -8 -- el centro del pabellón (más al fondo: delante va el camino)

	-- La plataforma: dos escalones de piedra con su filete de latón.
	k.box("DailyStep", Vector3.new(30, 0.6, 30), 0, 0.3, cz, stoneD, SLATE, true)
	k.box("DailyStep", Vector3.new(27, 0.6, 27), 0, 0.9, cz, stone, SLATE, true)
	k.box("DailyStepTrim", Vector3.new(27.3, 0.12, 27.3), 0, 1.22, cz, brass, METAL)
	k.box("DailyFloor", Vector3.new(26, 0.2, 26), 0, 1.3, cz, marble, MARBLE, true)
	-- un rombo de latón en el suelo, alrededor del pedestal
	local inlay = k.box("DailyInlay", Vector3.new(9, 0.06, 9), 0, 1.42, cz, brass, METAL)
	inlay.CFrame = k.at(0, 1.42, cz) * CFrame.Angles(0, math.rad(45), 0)
	local inlayIn = k.box("DailyInlay", Vector3.new(8, 0.07, 8), 0, 1.43, cz, marble, MARBLE)
	inlayIn.CFrame = k.at(0, 1.43, cz) * CFrame.Angles(0, math.rad(45), 0)

	-- Las ocho columnas (cubitos: basa, fuste en tres tambores, capitel).
	local R = 10.5
	for i = 0, 7 do
		local a = i / 8 * math.pi * 2 + math.pi / 8
		local x, z = math.sin(a) * R, cz + math.cos(a) * R
		k.box("ColumnFoot", Vector3.new(2.4, 0.6, 2.4), x, 1.7, z, brass, METAL)
		for d = 0, 2 do
			k.box("Column", Vector3.new(1.6, 3.2, 1.6), x, 3.6 + d * 3.2, z, d % 2 == 0 and marble or rgb(222, 214, 198), MARBLE, true)
		end
		k.box("ColumnHead", Vector3.new(2.4, 0.6, 2.4), x, 12.1, z, brass, METAL)
	end
	-- El techo escalonado: cuatro pisos de pizarra con filetes de latón.
	local tiers = { { 26, 1, 12.9 }, { 21, 1.2, 14 }, { 15, 1.2, 15.2 }, { 9, 1.2, 16.4 }, { 4, 1, 17.5 } }
	for i, t in ipairs(tiers) do
		k.box("Roof", Vector3.new(t[1], t[2], t[1]), 0, t[3], cz, i == 1 and walnutD or slate, i == 1 and WOOD or SLATE)
		k.box("RoofTrim", Vector3.new(t[1] + 0.3, 0.2, t[1] + 0.3), 0, t[3] - t[2] / 2 + 0.05, cz, brass, METAL)
	end
	-- El trofeo de lo alto (de cubitos): base, pie, copa, asas y estrella.
	k.box("TrophyBase", Vector3.new(2.6, 0.6, 2.6), 0, 18.3, cz, walnutD, WOOD)
	k.box("TrophyStem", Vector3.new(0.7, 1.4, 0.7), 0, 19.3, cz, brass, METAL)
	k.box("TrophyCup", Vector3.new(2.2, 0.8, 2.2), 0, 20.3, cz, brass, METAL)
	k.box("TrophyCup", Vector3.new(2.6, 1.2, 2.6), 0, 21.3, cz, brass, METAL)
	for _, side in ipairs({ -1, 1 }) do
		k.box("TrophyHandle", Vector3.new(0.4, 1.4, 0.4), side * 1.75, 21.1, cz, brass, METAL)
		k.box("TrophyHandle", Vector3.new(0.6, 0.4, 0.4), side * 1.55, 21.6, cz, brass, METAL)
	end
	local star = k.box("TrophyStar", Vector3.new(0.9, 0.9, 0.3), 0, 22.6, cz, rgb(255, 230, 170), Enum.Material.Neon)
	star.CFrame = k.at(0, 22.6, cz) * CFrame.Angles(0, 0, math.rad(45))
	star.CastShadow = false

	-- Dentro: el pedestal del reto (piedra y latón), con la gema que gira.
	k.box("DailyStand", Vector3.new(3, 2.6, 3), 0, 2.7, cz, stoneD, SLATE, true)
	k.box("DailyStandTrim", Vector3.new(3.3, 0.3, 3.3), 0, 4.1, cz, brass, METAL)
	k.box("DailyStandTop", Vector3.new(2.6, 0.3, 2.6), 0, 4.4, cz, burgundy, Enum.Material.Fabric)
	anchor(group, "GemAnchor", k.at(0, 6.4, cz).Position):SetAttribute("Size", 1.8)
	-- Un farol colgado del techo, sobre el pedestal.
	k.box("DailyLampChain", Vector3.new(0.2, 3, 0.2), 0, 11, cz, brass, METAL)
	local lampCore = k.box("DailyLamp", Vector3.new(1, 1.4, 1), 0, 9, cz, rgb(255, 200, 130), Enum.Material.Neon)
	lampCore.CastShadow = false
	local lampLight = Instance.new("PointLight")
	lampLight.Color = rgb(255, 205, 140)
	lampLight.Range = 18
	lampLight.Brightness = 1.1
	lampLight.Parent = lampCore

	-- El pórtico del letrero: dos postes de nogal y la tabla colgada.
	local pz = cz + 15.5
	for _, side in ipairs({ -1, 1 }) do
		k.box("DailyGatePost", Vector3.new(1.2, 10, 1.2), side * 8, 5, pz, walnut, WOOD, true)
		k.box("DailyGateCap", Vector3.new(1.6, 0.5, 1.6), side * 8, 10.25, pz, brass, METAL)
	end
	k.box("DailyGateBeam", Vector3.new(18, 1, 1.4), 0, 9.6, pz, walnutD, WOOD)
	local header = k.box("DailyHeader", Vector3.new(13, 2.2, 0.5), 0, 7.8, pz, walnutD, WOOD)
	headerSign(header, "DESAFÍO DIARIO", cream)
	k.box("DailyHeaderTrim", Vector3.new(13.3, 0.25, 0.6), 0, 8.95, pz, brass, METAL)
	k.box("DailyHeaderTrim", Vector3.new(13.3, 0.25, 0.6), 0, 6.65, pz, brass, METAL)

	-- El camino ceremonial: losas de piedra hasta la plaza.
	for z = pz - 1, 29, 3 do
		k.box("DailyPathStone", Vector3.new(7 + rng:NextNumber(-0.4, 0.4), 0.2, 2.6), rng:NextNumber(-0.3, 0.3), 0.1, z, z % 2 == 0 and stone or stoneD, SLATE, true)
	end
	-- Pebeteros de piedra con fuego, a los lados del camino.
	for _, z in ipairs({ pz + 4, pz + 12 }) do
		for _, side in ipairs({ -1, 1 }) do
			local x = side * 6
			k.box("BrazierBase", Vector3.new(1.8, 2.6, 1.8), x, 1.3, z, stoneD, SLATE, true)
			k.box("BrazierBowl", Vector3.new(2.4, 0.8, 2.4), x, 3, z, brass, METAL)
			local coal = k.box("BrazierFire", Vector3.new(1.6, 0.4, 1.6), x, 3.5, z, rgb(170, 70, 34), Enum.Material.Neon)
			coal.CastShadow = false
			local fire = Instance.new("Fire")
			fire.Size = 2.5
			fire.Heat = 5
			fire.Color = rgb(255, 150, 60)
			fire.SecondaryColor = rgb(255, 210, 110)
			fire.Parent = coal
			local light = Instance.new("PointLight")
			light.Color = rgb(255, 170, 90)
			light.Range = 14
			light.Brightness = 1
			light.Shadows = false
			light.Parent = coal
		end
	end
	-- Estandartes burdeos con la línea en zigzag, en mástiles de nogal.
	for _, side in ipairs({ -1, 1 }) do
		for _, z in ipairs({ cz - 2, cz + 8 }) do
			local x = side * 17
			k.box("BannerPole", Vector3.new(0.6, 14, 0.6), x, 7, z, walnutD, WOOD, true)
			k.box("BannerTop", Vector3.new(0.9, 0.5, 0.9), x, 14.2, z, brass, METAL)
			k.box("BannerBar", Vector3.new(0.3, 0.3, 4.4), x, 13.2, z, walnutD, WOOD)
			local cloth = k.box("Banner", Vector3.new(0.2, 7, 4), x - side * 0.3, 9.4, z, burgundy, Enum.Material.Fabric)
			cloth.CastShadow = false
			-- la línea en zigzag bordada en latón
			local pts = { { -1.2, 2.4 }, { 0.6, 1.2 }, { -0.6, 0 }, { 1.2, -1.2 } }
			for p = 1, #pts - 1 do
				local a0 = k.at(x - side * 0.42, 9.4 + pts[p][1], z + pts[p][2]).Position
				local a1 = k.at(x - side * 0.42, 9.4 + pts[p + 1][1], z + pts[p + 1][2]).Position
				bar(group, "BannerLine", (a0 + a1) / 2, (a1 - a0).Unit, (a1 - a0).Magnitude + 0.3, 0.3, 0.1, brass, METAL).CastShadow = false
			end
			k.box("BannerFringe", Vector3.new(0.25, 0.4, 4), x - side * 0.3, 5.7, z, brass, METAL)
		end
	end
	-- Bancos a los lados, mirando al pabellón, y setos bajos de cubos.
	for _, side in ipairs({ -1, 1 }) do
		local p = k.at(side * 15, 0, cz + 16).Position
		local look = (k.at(0, 0, cz).Position - p) * Vector3.new(1, 0, 1)
		parkBench(group, CFrame.lookAt(p, p + look.Unit))
		for z = cz - 12, cz + 4, 4 do
			k.box("DailyHedge", Vector3.new(2.4, 1.8 + rng:NextNumber(0, 0.4), 3.8), side * 19.5, 0.9, z, rgb(70, 108, 60), Enum.Material.Grass, true)
		end
	end
	for _, at in ipairs({ { -9, 26 }, { 9, 26 } }) do
		streetLamp(group, k.at(at[1], 0, at[2]).Position)
	end

	local spot = anchor(group, "DailySpot", k.at(0, 0, cz + 4).Position)
	trigger(spot, "daily", "daily", 4.6)
end

--[[
	EL TALLER DEL CREADOR (rehecho el 04/11/2026: "solo hiciste un
	recolor, mejóralo, más grande"). Su parcela creció a 48 x 54. Un
	granero-taller de madera de dos alturas:
	  - paredes de tablones verticales (dos tonos), esquinas de nogal,
	    tejado a dos aguas de pizarra con hastiales en escalones, chimenea
	    de ladrillo con humo;
	  - el PORTÓN corredizo abierto (sus dos hojas con cruces, corridas a
	    los lados) alineado con su calle, y encima el letrero TALLER;
	  - dentro: el tablero de dibujo con un nivel trazado, la pared de
	    herramientas, el banco de trabajo con herramientas y botes, una
	    MAQUETA de nivel con la línea en zigzag sobre una mesa, pilas de
	    tablones, un caballete, cajas, faroles colgados, el altillo con su
	    escalera y la GALERÍA de tus niveles (tres pedestales, cliente);
	  - fuera: un andamio de madera a un lado, barriles y cajas, faroles.
	Acercarse al portón abre la pestaña de crear niveles (WorkshopSpot).
]]
Lobby.SHOWCASE = { { 15, -16 }, { 15, -10.5 }, { 15, -5 } }
-- El granero va 6 studs hacia la plaza dentro de su parcela (que es honda).
Lobby.WORKSHOP_SHIFT = 6
function Lobby.showcaseSpots()
	local center, toward = Lobby.roomFrame(Lobby.room("taller"))
	toward = axisToward(toward)
	center += toward * Lobby.WORKSHOP_SHIFT
	local frame = CFrame.fromMatrix(center, Vector3.yAxis:Cross(toward), Vector3.yAxis, toward)
	local list = {}
	for i, s in ipairs(Lobby.SHOWCASE) do
		local top = frame * CFrame.new(s[1], 2.6, s[2])
		-- Mira hacia dentro (hacia x negativa del marco).
		list[i] = CFrame.lookAt(top.Position, (frame * CFrame.new(0, 2.6, s[2])).Position)
	end
	return list
end

local function workshopRoom(model, room)
	local group, center, toward = plainRoom(model, room)
	toward = axisToward(toward)
	center += toward * Lobby.WORKSHOP_SHIFT
	local k = kit(group, center, toward)
	local WOOD, SLATE, METAL = Enum.Material.WoodPlanks, Enum.Material.Slate, Enum.Material.Metal
	local honey, honeyD = rgb(176, 122, 69), rgb(150, 100, 56)
	local walnut, walnutD = rgb(107, 68, 41), rgb(74, 46, 28)
	local slate, slateD = rgb(58, 54, 62), rgb(44, 40, 46)
	local brick = rgb(150, 82, 64)
	local brass = rgb(217, 164, 65)
	local iron = rgb(44, 40, 42)
	local cream = rgb(242, 234, 216)
	local rng = Random.new(17)

	-- El portón, alineado con su calle (la parcela no está centrada con ella).
	local walk = Lobby.WALKS[4]
	local r = room.rect
	-- (proyectado sobre el eje x del marco, que puede ir al revés del mundo)
	local right = Vector3.yAxis:Cross(toward)
	local doorX = (Lobby.at((walk[1] + walk[3]) / 2, r[2]) - center):Dot(right)
	--[[
		(12/11/2026) El dueño: "las puertas del taller están mal". Alineado
		con la calle, el portón caía a 10,5 del centro: la ventana de delante
		quedaba DENTRO del hueco y la hoja corredera de ese lado se salía por
		la esquina del granero. Ahora el portón va centrado (la calle llega a
		la explanada de delante, que se pisa) y la ventana, fuera del
		recorrido de las hojas.
	]]
	doorX = 0
	local _ = walk
	local X0, X1, Z0, Z1, H = -20, 20, -22, 6, 13

	-- Suelo de tablones sobre cimientos de piedra.
	k.box("WorkshopFoundation", Vector3.new(42, 0.6, 30), 0, 0.3, (Z0 + Z1) / 2, rgb(110, 104, 96), Enum.Material.Cobblestone, true)
	k.box("WorkshopFloor", Vector3.new(39.4, 0.3, 27.4), 0, 0.75, (Z0 + Z1) / 2, walnut, WOOD, true)

	-- Paredes de tablones verticales, en dos tonos, con huecos.
	local function plankWall(alongZ, fixed, from, to, holes)
		local w = 1.6
		local x = from
		local n = 0
		while x < to - 0.01 do
			n += 1
			local seg = math.min(w, to - x)
			local mid = x + seg / 2
			local bottom, top = 0.9, H
			for _, hole in ipairs(holes or {}) do
				if mid > hole[1] and mid < hole[2] then
					-- por encima y por debajo del hueco
					if hole[3] > bottom + 0.05 then
						local h = hole[3] - bottom
						if alongZ then
							k.box("WorkshopPlank", Vector3.new(0.8, h, seg), fixed, bottom + h / 2, mid, n % 2 == 0 and honey or honeyD, WOOD, true)
						else
							k.box("WorkshopPlank", Vector3.new(seg, h, 0.8), mid, bottom + h / 2, fixed, n % 2 == 0 and honey or honeyD, WOOD, true)
						end
					end
					bottom = hole[4]
				end
			end
			local h = top - bottom
			if h > 0.05 then
				if alongZ then
					k.box("WorkshopPlank", Vector3.new(0.8, h, seg), fixed, bottom + h / 2, mid, n % 2 == 0 and honey or honeyD, WOOD, true)
				else
					k.box("WorkshopPlank", Vector3.new(seg, h, 0.8), mid, bottom + h / 2, fixed, n % 2 == 0 and honey or honeyD, WOOD, true)
				end
			end
			x += seg
		end
	end
	plankWall(false, Z0, X0, X1, { { -14, -8, 6, 10 } })
	plankWall(true, X0, Z0, Z1, { { -16, -10, 5, 9 }, { -6, 0, 5, 9 } })
	plankWall(true, X1, Z0, Z1, { { -16, -10, 6, 9.5 } })
	plankWall(false, Z1, X0, X1, { { doorX - 6, doorX + 6, 0, 10.5 }, { 14, 17.5, 4.5, 8.5 } })
	-- Esquinas y vigas de nogal.
	for _, x in ipairs({ X0, X1 }) do
		for _, z in ipairs({ Z0, Z1 }) do
			k.box("WorkshopCorner", Vector3.new(1.6, H + 0.4, 1.6), x, (H + 0.4) / 2 + 0.6, z, walnut, WOOD, true)
		end
	end
	k.box("WorkshopBeam", Vector3.new(41.6, 0.8, 1.2), 0, H + 0.4, Z1, walnut, WOOD)
	k.box("WorkshopBeam", Vector3.new(41.6, 0.8, 1.2), 0, H + 0.4, Z0, walnut, WOOD)
	-- la viga a media altura, a los lados del portón (no lo cruza)
	for _, span in ipairs({ { X0 - 0.8, doorX - 6.5 }, { doorX + 6.5, X1 + 0.8 } }) do
		if span[2] - span[1] > 0.5 then
			k.box("WorkshopBeam", Vector3.new(span[2] - span[1], 0.6, 1), (span[1] + span[2]) / 2, 5.2, Z1 + 0.1, walnut, WOOD)
		end
	end
	-- Ventanas: cristal ámbar con marco de nogal.
	local function window(alongZ, fixed, a, b, y0, y1)
		local g
		if alongZ then
			g = k.box("WorkshopWindow", Vector3.new(0.3, y1 - y0, b - a), fixed, (y0 + y1) / 2, (a + b) / 2, rgb(255, 222, 160), Enum.Material.Glass)
			k.box("WorkshopWindowFrame", Vector3.new(1, 0.4, b - a + 0.8), fixed, y0 - 0.2, (a + b) / 2, walnutD, WOOD)
			k.box("WorkshopWindowFrame", Vector3.new(1, 0.4, b - a + 0.8), fixed, y1 + 0.2, (a + b) / 2, walnutD, WOOD)
			k.box("WorkshopWindowFrame", Vector3.new(1, y1 - y0, 0.3), fixed, (y0 + y1) / 2, (a + b) / 2, walnutD, WOOD)
		else
			g = k.box("WorkshopWindow", Vector3.new(b - a, y1 - y0, 0.3), (a + b) / 2, (y0 + y1) / 2, fixed, rgb(255, 222, 160), Enum.Material.Glass)
			k.box("WorkshopWindowFrame", Vector3.new(b - a + 0.8, 0.4, 1), (a + b) / 2, y0 - 0.2, fixed, walnutD, WOOD)
			k.box("WorkshopWindowFrame", Vector3.new(b - a + 0.8, 0.4, 1), (a + b) / 2, y1 + 0.2, fixed, walnutD, WOOD)
			k.box("WorkshopWindowFrame", Vector3.new(0.3, y1 - y0, 1), (a + b) / 2, (y0 + y1) / 2, fixed, walnutD, WOOD)
		end
		g.Transparency = 0.5
		g.CastShadow = false
	end
	window(false, Z0, -14, -8, 6, 10)
	window(true, X0, -16, -10, 5, 9)
	window(true, X0, -6, 0, 5, 9)
	window(true, X1, -16, -10, 6, 9.5)
	window(false, Z1, 14, 17.5, 4.5, 8.5)

	-- El portón: marco de nogal y dos hojas corridas a los lados, con cruces.
	k.box("DoorFrame", Vector3.new(1, 11, 1.4), doorX - 6.5, 6.1, Z1, walnutD, WOOD, true)
	k.box("DoorFrame", Vector3.new(1, 11, 1.4), doorX + 6.5, 6.1, Z1, walnutD, WOOD, true)
	k.box("DoorLintel", Vector3.new(14, 1, 1.4), doorX, 11.1, Z1, walnutD, WOOD, true)
	k.box("DoorRail", Vector3.new(28, 0.4, 0.4), doorX, 11.9, Z1 + 0.9, iron, METAL)
	for _, side in ipairs({ -1, 1 }) do
		local x = doorX + side * 9.5
		k.box("DoorLeaf", Vector3.new(6, 10, 0.5), x, 6, Z1 + 1, honeyD, WOOD, true)
		for _, d in ipairs({ 1, -1 }) do
			local brace = k.box("DoorBrace", Vector3.new(0.5, 11, 0.3), x, 6, Z1 + 1.3, walnut, WOOD)
			brace.CFrame = k.at(x, 6, Z1 + 1.3) * CFrame.Angles(0, 0, d * math.atan(6 / 10))
		end
		k.box("DoorEdge", Vector3.new(6.2, 0.5, 0.6), x, 1.25, Z1 + 1, walnut, WOOD)
		k.box("DoorEdge", Vector3.new(6.2, 0.5, 0.6), x, 10.75, Z1 + 1, walnut, WOOD)
	end

	-- El tejado a dos aguas (cumbrera a lo largo de x) y hastiales en escalones.
	local RISE, RUN = 8, 15
	local angle = math.atan(RISE / RUN)
	local width = (X1 - X0) + 4
	for _, side in ipairs({ -1, 1 }) do
		local len = (RUN + 2) / math.cos(angle)
		local roof = k.box("WorkshopRoof", Vector3.new(width, 1.2, len), 0, 0, 0, slate, SLATE, true)
		roof.CFrame = k.at(0, H + RISE - (RUN + 2) / 2 * math.tan(angle) + 0.7, (Z0 + Z1) / 2 + side * (RUN + 2) / 2) * CFrame.Angles(side * angle, 0, 0)
		for row = 1, 4 do
			local strip = k.box("WorkshopShingles", Vector3.new(width, 0.25, 0.5), 0, 0, 0, slateD, SLATE)
			strip.CFrame = roof.CFrame * CFrame.new(0, 0.7, (row / 5 - 0.5) * len)
			strip.CastShadow = false
		end
	end
	k.box("WorkshopRidge", Vector3.new(width + 0.4, 1.2, 1.6), 0, H + RISE + 0.9, (Z0 + Z1) / 2, walnutD, WOOD)
	for _, x in ipairs({ X0, X1 }) do
		local steps = 8
		for s = 0, steps - 1 do
			local w = (Z1 - Z0) * (1 - (s + 0.5) / steps)
			k.box("WorkshopGable", Vector3.new(1, RISE / steps, w), x, H + 0.8 + (s + 0.5) * RISE / steps, (Z0 + Z1) / 2, s % 2 == 0 and honey or honeyD, WOOD, true)
		end
	end
	-- La chimenea de ladrillo, con humo.
	local chx, chz = X0 + 5, Z0 + 3
	k.box("WorkshopChimney", Vector3.new(3, H + RISE + 1, 3), chx, (H + RISE + 1) / 2, chz, brick, Enum.Material.Brick, true)
	k.box("WorkshopChimneyCap", Vector3.new(3.6, 0.6, 3.6), chx, H + RISE + 1.3, chz, rgb(110, 60, 48), Enum.Material.Brick)
	do
		local puff = k.box("WorkshopSmoke", Vector3.new(1, 1, 1), chx, H + RISE + 2, chz, brick)
		puff.Transparency = 1
		local smoke = Instance.new("ParticleEmitter")
		smoke.Texture = "rbxasset://textures/particles/smoke_main.dds"
		smoke.Rate = 2.5
		smoke.Lifetime = NumberRange.new(4, 6)
		smoke.Speed = NumberRange.new(2, 3)
		smoke.SpreadAngle = Vector2.new(10, 10)
		smoke.Size = NumberSequence.new(1.5, 5)
		smoke.Transparency = NumberSequence.new(0.6, 1)
		smoke.Color = ColorSequence.new(rgb(200, 196, 190))
		smoke.Parent = puff
	end

	-- El letrero TALLER sobre el portón, y la ventana del altillo con la polea.
	local header = k.box("CabinHeader", Vector3.new(14, 2.4, 0.6), doorX, H + 1.9, Z1 + 0.9, walnutD, WOOD)
	headerSign(header, "TALLER", cream)
	k.box("CabinHeaderTrim", Vector3.new(14.3, 0.25, 0.7), doorX, H + 3.2, Z1 + 0.9, brass, METAL)
	k.box("CabinHeaderTrim", Vector3.new(14.3, 0.25, 0.7), doorX, H + 0.6, Z1 + 0.9, brass, METAL)
	-- (la polea se quitó: el tejado cae hacia delante y tapaba el letrero)

	-- Dentro: el tablero de dibujo con un nivel trazado en líneas de colores.
	local base = k.facing(-8, 6, Z0 + 1.2) * CFrame.Angles(math.rad(-10), 0, 0)
	local desk = Scenery.block(group, base.Position, Vector3.new(12, 7, 0.4), cream)
	desk.CFrame = base
	desk.Name = "DrawingBoard"
	local deskFrame = Scenery.block(group, base.Position, Vector3.new(12.8, 7.8, 0.3), walnutD)
	deskFrame.CFrame = base * CFrame.new(0, 0, 0.18)
	local colors = { rgb(232, 87, 74), rgb(48, 86, 142), rgb(40, 128, 112) }
	for c, color in ipairs(colors) do
		local x, y = -5 + rng:NextNumber(0, 1.5), -2.6 + (c - 1) * 1.6
		for step = 1, 6 do
			local horizontal = step % 2 == 1
			local len = horizontal and rng:NextNumber(1.6, 3) or rng:NextNumber(0.8, 1.6)
			local seg = Scenery.block(group, base.Position, Vector3.new(horizontal and len or 0.3, horizontal and 0.3 or len, 0.15), color)
			seg.CFrame = base * CFrame.new(x + (horizontal and len / 2 or 0), y + (horizontal and 0 or len / 2), -0.25)
			seg.CastShadow = false
			if horizontal then
				x += len
			else
				y += len
			end
		end
	end
	-- La pared de herramientas (tablero perforado con sierra, martillo, llave...).
	k.box("ToolWall", Vector3.new(10, 5, 0.3), 6, 7, Z0 + 0.6, rgb(196, 160, 112), WOOD)
	k.box("ToolSaw", Vector3.new(4, 1.2, 0.15), 4, 8, Z0 + 0.85, rgb(190, 194, 200), METAL)
	k.box("ToolSawHandle", Vector3.new(1, 1.4, 0.2), 1.7, 8, Z0 + 0.85, walnut, WOOD)
	k.box("ToolHammer", Vector3.new(0.3, 2.4, 0.2), 8, 7.6, Z0 + 0.85, walnut, WOOD)
	k.box("ToolHammerHead", Vector3.new(1.2, 0.5, 0.3), 8, 8.9, Z0 + 0.85, iron, METAL)
	k.box("ToolWrench", Vector3.new(0.3, 2, 0.15), 9.6, 7.4, Z0 + 0.85, rgb(170, 174, 180), METAL)
	k.box("ToolSquare", Vector3.new(2, 0.3, 0.15), 6, 5.6, Z0 + 0.85, brass, METAL)
	k.box("ToolSquare", Vector3.new(0.3, 1.6, 0.15), 5.15, 6.3, Z0 + 0.85, brass, METAL)
	-- El banco de trabajo con herramientas y botes de pintura.
	k.box("Workbench", Vector3.new(9, 0.6, 3), 6, 3.6, Z0 + 3, honey, WOOD, true)
	for _, lx in ipairs({ -1, 1 }) do
		for _, lz in ipairs({ -1, 1 }) do
			k.box("BenchLeg", Vector3.new(0.5, 2.8, 0.5), 6 + lx * 4, 2.1, Z0 + 3 + lz * 1.1, walnut, WOOD)
		end
	end
	k.box("BenchShelf", Vector3.new(8.4, 0.3, 2.4), 6, 1.6, Z0 + 3, walnut, WOOD)
	k.box("Ruler", Vector3.new(2.6, 0.08, 0.4), 4, 3.95, Z0 + 3.5, rgb(222, 180, 90))
	for i, color in ipairs({ rgb(232, 87, 74), rgb(48, 86, 142), rgb(217, 164, 65) }) do
		k.box("Paint", Vector3.new(0.8, 0.9, 0.8), 8 + i * 0.95, 4.35, Z0 + 2.6, color)
		k.box("PaintLid", Vector3.new(0.85, 0.12, 0.85), 8 + i * 0.95, 4.86, Z0 + 2.6, iron, METAL)
	end
	-- La maqueta: una mesa con un nivel en miniatura y la línea en zigzag.
	k.box("ModelTable", Vector3.new(8, 0.5, 6), doorX + 2, 3.2, -8, honey, WOOD, true)
	for _, lx in ipairs({ -1, 1 }) do
		for _, lz in ipairs({ -1, 1 }) do
			k.box("ModelTableLeg", Vector3.new(0.5, 2.4, 0.5), doorX + 2 + lx * 3.5, 1.95, -8 + lz * 2.5, walnut, WOOD)
		end
	end
	local zig = { { -3, 1.8 }, { -1, 1.8 }, { -1, 0 }, { 1, 0 }, { 1, -1.8 }, { 3, -1.8 } }
	for i = 1, #zig - 1 do
		local a, b = zig[i], zig[i + 1]
		local mx, mz = (a[1] + b[1]) / 2, (a[2] + b[2]) / 2
		local lx, lz = math.abs(b[1] - a[1]) + 1, math.abs(b[2] - a[2]) + 1
		k.box("ModelPath", Vector3.new(lx, 0.4, lz), doorX + 2 + mx, 3.65, -8 + mz, rgb(214, 204, 186))
		k.box("ModelLine", Vector3.new(math.max(lx - 0.6, 0.4), 0.4, math.max(lz - 0.6, 0.4)), doorX + 2 + mx, 4.05, -8 + mz, rgb(232, 87, 74))
	end
	k.box("ModelDiamond", Vector3.new(0.5, 0.5, 0.5), doorX + 2 + 2, 4.6, -8 - 1.8, brass, METAL)
	-- Pilas de tablones, un caballete y cajas.
	for i = 0, 3 do
		k.box("PlankStack", Vector3.new(6, 0.35, 1.1), X1 - 5, 1.1 + i * 0.36, Z1 - 3 - (i % 2) * 0.2, i % 2 == 0 and honey or honeyD, WOOD, true)
	end
	k.box("Sawhorse", Vector3.new(4, 0.4, 0.5), X0 + 6, 2.6, -2, honeyD, WOOD, true)
	for _, dx in ipairs({ -1.6, 1.6 }) do
		for _, dz in ipairs({ -0.5, 0.5 }) do
			local leg = k.box("SawhorseLeg", Vector3.new(0.3, 2.2, 0.3), X0 + 6 + dx, 1.5, -2 + dz, walnut, WOOD)
			leg.CFrame = k.at(X0 + 6 + dx, 1.5, -2 + dz) * CFrame.Angles(dz > 0 and 0.25 or -0.25, 0, 0)
		end
	end
	for _, c in ipairs({ { X0 + 3, Z1 - 3, 2.6 }, { X0 + 3, Z1 - 6, 2.2 }, { X0 + 5.6, Z1 - 3, 2 } }) do
		k.box("Crate", Vector3.new(c[3], c[3], c[3]), c[1], 0.9 + c[3] / 2, c[2], honeyD, WOOD, true)
	end
	-- El altillo del fondo a la izquierda, con su barandilla y su escalera.
	k.box("Loft", Vector3.new(14, 0.6, 7), X0 + 7.5, 7, Z0 + 4, walnut, WOOD, true)
	for x = X0 + 1, X0 + 14, 2.6 do
		k.box("LoftRail", Vector3.new(0.3, 1.6, 0.3), x, 8.1, Z0 + 7.3, walnutD, WOOD)
	end
	k.box("LoftRailTop", Vector3.new(14, 0.3, 0.3), X0 + 7.5, 9, Z0 + 7.3, walnutD, WOOD)
	for s = 0, 6 do
		k.box("LadderRung", Vector3.new(2.2, 0.25, 0.3), X0 + 15.5, 1.5 + s, Z0 + 7.6 + s * 0.15, walnutD, WOOD)
	end
	for _, side in ipairs({ -1, 1 }) do
		local rail = k.box("LadderRail", Vector3.new(0.3, 7.6, 0.3), X0 + 15.5 + side * 1.1, 4.6, Z0 + 8.1, walnut, WOOD)
		rail.CFrame = k.at(X0 + 15.5 + side * 1.1, 4.6, Z0 + 8.1) * CFrame.Angles(-0.15, 0, 0)
	end
	-- Faroles colgados.
	for _, at in ipairs({ { doorX + 2, -8 }, { 6, Z0 + 4 }, { X1 - 6, -10 } }) do
		k.box("WorkshopLampChain", Vector3.new(0.2, 3, 0.2), at[1], H - 1.4, at[2], brass, METAL)
		local core = k.box("WorkshopLamp", Vector3.new(0.9, 1.3, 0.9), at[1], H - 3.4, at[2], rgb(255, 200, 130), Enum.Material.Neon)
		core.CastShadow = false
		local light = Instance.new("PointLight")
		light.Color = rgb(255, 205, 140)
		light.Range = 16
		light.Brightness = 1
		light.Shadows = false
		light.Parent = core
	end

	-- La galería: tres pedestales con su placa (las maquetas, el cliente).
	for i, s in ipairs(Lobby.SHOWCASE) do
		k.box("ShowcasePedestal", Vector3.new(2.6, 2.6, 2.6), s[1], 1.3 + 0.6, s[2], walnut, WOOD, true)
		k.box("ShowcaseTrim", Vector3.new(2.9, 0.25, 2.9), s[1], 3.15, s[2], brass, METAL)
		local plate = k.box("ShowcasePlate", Vector3.new(0.2, 0.6, 1.6), s[1] - 1.4, 2, s[2], brass, METAL)
		plate:SetAttribute("Slot", i)
	end

	-- Fuera: el andamio del lado derecho, barriles y faroles.
	local sx = X1 + 3
	for _, z in ipairs({ -18, -8, 2 }) do
		for _, dx in ipairs({ -1.2, 1.2 }) do
			k.box("ScaffoldPost", Vector3.new(0.4, 12, 0.4), sx + dx, 6.6, z, walnutD, WOOD, true)
		end
	end
	for _, y in ipairs({ 4.5, 9 }) do
		k.box("ScaffoldDeck", Vector3.new(3.2, 0.3, 21), sx, y, -8, honeyD, WOOD, true)
		k.box("ScaffoldRail", Vector3.new(0.25, 0.25, 21), sx + 1.4, y + 1.2, -8, walnutD, WOOD)
	end
	for _, z in ipairs({ -13, -3 }) do
		local brace = k.box("ScaffoldBrace", Vector3.new(0.25, 0.25, 11), sx + 1.3, 4.5, z, walnutD, WOOD)
		brace.CFrame = k.at(sx + 1.3, 4.6, z) * CFrame.Angles(math.atan(4 / 10), 0, 0)
	end
	for i, at in ipairs({ { doorX - 10, 10 }, { doorX - 12.5, 9 }, { 12, 11 } }) do
		k.box("Barrel", Vector3.new(2, 2.6, 2), at[1], 1.3 + 0.6, at[2], honeyD, WOOD, true)
		k.box("BarrelHoop", Vector3.new(2.15, 0.25, 2.15), at[1], 1.2 + 0.6, at[2], iron, METAL)
		k.box("BarrelHoop", Vector3.new(2.15, 0.25, 2.15), at[1], 2.6 + 0.6, at[2], iron, METAL)
		if i == 2 then
			k.box("Crate", Vector3.new(1.8, 1.8, 1.8), at[1], 4.1, at[2], honey, WOOD, true)
		end
	end
	streetLamp(group, k.at(doorX - 8, 0, 14).Position)
	streetLamp(group, k.at(doorX + 8, 0, 14).Position)

	local spot = anchor(group, "WorkshopSpot", k.at(doorX, 0, Z1 + 3).Position)
	trigger(spot, "community", "community", 4.2)
end

--[[
	EL TEMPLO DE LA FAMA: escalinata de marmol, columnas con pies y
	capiteles dorados, friso con el nombre y fronton; dentro, el podio de
	tres alturas (las estatuas, LobbyService) y al fondo el tablero de
	records de todos los niveles. Una alfombra roja lleva hasta el podio.
]]
local function fameRoom(model, room)
	local group, center, toward = plainRoom(model, room)
	toward = axisToward(toward)
	local k = kit(group, center, toward)
	-- 03/11/2026, el gran rediseño: de templo blanco a sala de conciertos
	-- elegante: piedra oscura, columnas de mármol crema, latón y nogal.
	--[[
		(12/11/2026) El dueño: "el salón de la fama se ve apagado y los
		personajes del podio muy pegados a los barrotes". La piedra oscura
		pasa a arenisca cálida, la cubierta a nogal, hay luz cálida dentro;
		delante quedan cuatro columnas EN LOS HUECOS entre podios (antes seis,
		una a cada lado de cada podio: parecían barrotes) y los podios van
		más al fondo, con más aire.
	]]
	local marble = rgb(236, 228, 212)
	local stone = rgb(150, 132, 110)
	local gold = rgb(217, 164, 65)
	local red = rgb(122, 35, 51)
	local MARBLE = Enum.Material.Marble
	local SLATE = Enum.Material.Slate
	local rng = Random.new(71)

	-- La escalinata; el suelo del templo queda en y = 1.5.
	k.box("Step", Vector3.new(40, 0.5, 30), 0, 0.25, -6, stone, SLATE, true)
	k.box("Step", Vector3.new(38, 0.5, 28), 0, 0.75, -6.5, rgb(170, 152, 128), SLATE, true)
	k.box("Step", Vector3.new(36, 0.5, 26), 0, 1.25, -7, stone, SLATE, true)
	k.box("TempleWall", Vector3.new(36, 14, 1), 0, 8.5, -19.5, stone, SLATE, true)
	-- Paneles de nogal con filete de latón en el muro del fondo.
	for _, x in ipairs({ -12, 12 }) do
		k.box("WallPanel", Vector3.new(8, 9, 0.3), x, 7.5, -18.9, rgb(107, 68, 41), Enum.Material.WoodPlanks)
		k.box("WallPanelTrim", Vector3.new(8.4, 0.3, 0.35), x, 12.1, -18.85, gold, Enum.Material.Metal)
		k.box("WallPanelTrim", Vector3.new(8.4, 0.3, 0.35), x, 2.9, -18.85, gold, Enum.Material.Metal)
	end

	-- Las columnas: seis delante y dos a cada lado.
	local function column(x, z)
		k.box("ColumnFoot", Vector3.new(2.4, 0.6, 2.4), x, 1.8, z, gold, Enum.Material.Metal)
		k.cyl("Column", 11.4, 1.7, x, 7.8, z, marble, MARBLE, true)
		k.box("ColumnHead", Vector3.new(2.6, 0.7, 2.6), x, 13.85, z, gold, Enum.Material.Metal)
	end
	for _, x in ipairs({ -17, -6, 6, 17 }) do
		column(x, 4.5)
	end
	for _, side in ipairs({ -1, 1 }) do
		for _, z in ipairs({ -4, -12 }) do
			column(side * 17, z)
		end
	end

	-- Friso con el nombre, cubierta y fronton.
	local frieze = k.box("Frieze", Vector3.new(37, 2.2, 2.2), 0, 15.3, 4.5, rgb(74, 46, 28), Enum.Material.WoodPlanks)
	headerSign(frieze, "SALÓN DE LA FAMA", rgb(242, 234, 216))
	k.box("FriezeGold", Vector3.new(37.2, 0.3, 2.3), 0, 14.25, 4.5, gold, Enum.Material.Metal)
	k.box("FriezeGold", Vector3.new(37.2, 0.3, 2.3), 0, 16.35, 4.5, gold, Enum.Material.Metal)
	for _, side in ipairs({ -1, 1 }) do
		k.box("Frieze", Vector3.new(2.2, 2.2, 25), side * 17, 15.3, -7.5, rgb(74, 46, 28), Enum.Material.WoodPlanks)
	end
	k.box("TempleRoof", Vector3.new(38, 0.8, 26.5), 0, 16.8, -7.5, rgb(96, 62, 38), Enum.Material.WoodPlanks)
	prism(group, rgb(110, 72, 44), k.at(0, 17.2, -7.5) * CFrame.Angles(0, math.pi / 2, 0), 26.5, 6, 38)
	-- luz cálida dentro (antes era una cueva)
	for _, x in ipairs({ -10, 10 }) do
		local glow = k.box("TempleGlow", Vector3.new(0.4, 0.4, 0.4), x, 13, -9, gold)
		glow.Transparency = 1
		local l = Instance.new("PointLight")
		l.Color = rgb(255, 214, 160)
		l.Range = 26
		l.Brightness = 1.4
		l.Parent = glow
	end
	-- Remates dorados: en la punta del fronton y en sus dos esquinas.
	k.ball("Acroterion", 1.6, 0, 23.6, 5.6, gold)
	for _, side in ipairs({ -1, 1 }) do
		k.ball("Acroterion", 1.2, side * 18.6, 17.9, 5.6, gold)
	end

	--[[
		El podio, sobre el suelo del templo, con su número delante. Oro,
		plata y bronce de metal sobre una base de piedra oscura.
		(04/11/2026, el dueño: "los mejores tres están muy juntos, el
		espacio está mal proporcionado, y los letreros que flotan estorban".)
		Ahora cada podio está separado (11 entre centros, antes 7: se
		tocaban), el primero un poco más atrás, y delante de cada uno hay un
		ATRIL de nogal con su placa (PodiumPlaque1..3), donde LobbyService
		escribe el nombre y los puntos; ya no hay carteles sobre la cabeza.
	]]
	local podium = { { 0, 4, rgb(222, 172, 60), "1", -8 }, { -1, 2.8, rgb(196, 200, 210), "2", -6 }, { 1, 2, rgb(178, 112, 62), "3", -6 } }
	for i, p in ipairs(podium) do
		-- (centrados en los huecos de las columnas de delante, que están en
		-- ±9 y ±15: así ninguna columna tapa un podio)
		local x, z = -p[1] * 12, p[5]
		local step = k.box("Podium", Vector3.new(6, p[2], 6), x, 1.5 + p[2] / 2, z, stone, SLATE, true)
		headerSign(step, p[4], p[3])
		k.box("PodiumTop", Vector3.new(6.2, 0.4, 6.2), x, 1.5 + p[2] + 0.2, z, p[3], Enum.Material.Metal)
		anchor(group, "Podium" .. i, k.at(x, 1.5 + p[2] + 0.4, z).Position)
		-- el atril con la placa, delante del podio
		local lz = z + 4
		k.box("PodiumLectern", Vector3.new(0.6, 2, 0.6), x, 2.5, lz, rgb(74, 46, 28), Enum.Material.WoodPlanks, true)
		k.box("PodiumLecternFoot", Vector3.new(2, 0.2, 1.2), x, 1.6, lz, rgb(74, 46, 28), Enum.Material.WoodPlanks)
		local plaque = k.box("PodiumPlaque" .. i, Vector3.new(4.6, 2, 0.25), x, 3.6, lz, rgb(74, 46, 28), Enum.Material.WoodPlanks)
		plaque.CFrame = k.at(x, 3.6, lz) * CFrame.Angles(math.rad(-35), 0, 0)
		local trim = k.box("PodiumPlaqueTrim", Vector3.new(4.8, 2.2, 0.2), x, 3.6, lz, p[3], Enum.Material.Metal)
		trim.CFrame = plaque.CFrame * CFrame.new(0, 0, -0.08)
		-- un foco cálido en el techo, sobre cada podio (el templo es oscuro)
		local lamp = k.box("PodiumSpot", Vector3.new(1.2, 0.6, 1.2), x, 15.9, z, p[3], Enum.Material.Metal)
		local spot = Instance.new("SpotLight")
		spot.Face = Enum.NormalId.Bottom
		spot.Angle = 40
		spot.Range = 22
		spot.Brightness = 2.2
		spot.Color = rgb(255, 222, 180)
		spot.Parent = lamp
	end

	-- El tablero de records, al fondo, mirando a la plaza. Hijo directo
	-- del lobby: lo busca el cliente.
	-- (12/11/2026: más arriba, para que el primer puesto no lo tape)
	local boardAt = k.at(0, 12.4, -18.6).Position
	local records = Scenery.block(model, boardAt, Vector3.new(13, 7, 0.6), rgb(40, 30, 24))
	records.Name = "RecordsBoard"
	records.CFrame = CFrame.lookAt(boardAt, boardAt + toward)
	records.CanCollide = true
	local frame = Scenery.block(model, boardAt, Vector3.new(13.6, 7.6, 0.4), gold, 0, Enum.Material.Metal)
	frame.Name = "RecordsFrame"
	frame.CFrame = records.CFrame * CFrame.new(0, 0, 0.12)
	frame.CastShadow = false
	anchor(model, "GemAnchor", k.at(0, 24.5, -7.5).Position)

	-- La alfombra roja, de la entrada al podio.
	k.box("Carpet", Vector3.new(5, 0.06, 9.5), 0, 1.53, 1.2, red).CastShadow = false
	k.box("Carpet", Vector3.new(5, 0.06, 13), 0, 0.03, 15.5, red).CastShadow = false

	-- Topiarios a los lados de la escalinata y jardineras delante.
	for _, side in ipairs({ -1, 1 }) do
		decor("topiario", group, k.at(side * 10, 0, 12), { yaw = 0, scale = 1.3 })
		planter(k, side * 16, 14, 7, 2.6, rng)
	end
end

--[[
	La plaza: el tocadiscos gigante (aparicion) con su etiqueta roja, los
	surcos y el eje; un anillo de baldosas de colores que laten; y el
	cofre diario. El disco se pisa (un escalon de medio stud); lo que gira
	son piezas finas encima, en el cliente.
]]
Lobby.DISC_RADIUS = 26
Lobby.BEAT_RADIUS = 4.75 * Lobby.U
local function plaza(model)
	local white = Color3.new(1, 1, 1)
	-- 03/11/2026, el gran rediseño: piedra cálida en vez de suelo blanco,
	-- un anillo de adoquines alrededor del vinilo y la pérgola (abajo).
	local group, center = island(model, "Plaza", Lobby.room("plaza").rect, rgb(176, 166, 152), rgb(160, 150, 136), rgb(107, 68, 41))
	local paving = disc(group, "Paving", center + Vector3.new(0, 0.08, 0), Lobby.DISC_RADIUS * 2 + 14, 0.16, rgb(140, 132, 122), Enum.Material.Cobblestone, false)
	paving.CastShadow = false
	-- (04/11/2026: bronce oscuro y fino; el latón brillante contrastaba
	-- demasiado alrededor del tocadiscos)
	disc(group, "PavingInlay", center + Vector3.new(0, 0.1, 0), Lobby.DISC_RADIUS * 2 + 2.4, 0.16, rgb(96, 74, 50), Enum.Material.Metal, false).CastShadow = false
	-- (12/11/2026) dentro del aro de bronce, losa de piedra cálida (antes lo
	-- tapaba el vinilo; sin él quedaba un disco oscuro enorme)
	disc(group, "PlazaFloor", center + Vector3.new(0, 0.12, 0), Lobby.DISC_RADIUS * 2 + 1.6, 0.18, rgb(164, 148, 126), Enum.Material.Slate, false).CastShadow = false
	--[[
		LA FOGATA (12/11/2026). El dueño: "la parte del inicio del disco y el
		globo de texto con el primer nivel no me convence para nada a nivel de
		idea y diseño; crea algo nuevo que compagine mejor con el lobby". El
		tocadiscos gigante (vinilo negro, etiqueta, surcos y baldosas de neón
		de colores), el pedestal con su maqueta y el globo azul neón se van.
		El lobby es un campamento al atardecer: en el centro, una FOGATA de
		piedra con su fuego, cuatro bancos de tronco en las diagonales (sin
		asiento: antes te sentabas sin querer) y ocho faroles en el borde de
		los adoquines. El primer nivel: de la fogata sale hacia el sitio de
		aparecer una SENDA EN ZIGZAG de losas con la línea de latón (la línea
		del juego, en el suelo), que acaba en el círculo de piedra para
		jugarlo; delante, un monolito con "EMPIEZA AQUÍ" grabado y una placa
		grabada con el nombre del nivel y tu marca (PedestalTop con Plaque:
		el cliente la escribe en la piedra, no en un globo).
	]]
	local STONE, STONE_D, ASH = rgb(128, 122, 116), rgb(96, 90, 86), rgb(58, 52, 48)
	local WALNUT, WALNUT_D, BRASS, CREAM = rgb(118, 78, 48), rgb(74, 46, 28), rgb(196, 150, 70), rgb(242, 234, 216)
	local fk = kit(group, center, Vector3.new(0, 0, 1))
	-- el hogar: ceniza, anillo de piedras y una barrera invisible (al fuego no se entra)
	disc(group, "FireAsh", center + Vector3.new(0, 0.24, 0), 10, 0.12, ASH, Enum.Material.Slate, false).CastShadow = false
	for i = 0, 11 do
		local a = i / 12 * math.pi * 2
		local stone = Scenery.block(group, center, Vector3.new(2.9, 1.6 + (i % 3) * 0.3, 2), (i % 2 == 0) and STONE or STONE_D, 0, Enum.Material.Slate)
		stone.Name = "FireStone"
		stone.CFrame = CFrame.new(center + Vector3.new(math.cos(a) * 5.8, 0.9, math.sin(a) * 5.8)) * CFrame.Angles(0, -a + math.pi / 2, math.rad((i % 3 - 1) * 6))
		stone.CanCollide = true
	end
	local guard = fk.cyl("FireGuard", 6, 11.6, 0, 3, 0, STONE, Enum.Material.Slate, true)
	guard.CFrame = CFrame.new(center + Vector3.new(0, 3, 0)) * CFrame.Angles(0, 0, math.rad(90))
	guard.Transparency = 1
	guard.CastShadow = false
	-- la pila de leña, en tipi
	for i = 0, 4 do
		local a = i / 5 * math.pi * 2
		local log = Scenery.block(group, center, Vector3.new(0.95, 5.6, 0.95), (i % 2 == 0) and WALNUT or WALNUT_D, 0, Enum.Material.Wood)
		log.Name = "FireLog"
		log.Shape = Enum.PartType.Cylinder
		log.Size = Vector3.new(5.6, 0.95, 0.95)
		local foot = center + Vector3.new(math.cos(a) * 2.3, 0.7, math.sin(a) * 2.3)
		local tip = center + Vector3.new(0, 4.4, 0)
		log.CFrame = CFrame.lookAt((foot + tip) / 2, tip) * CFrame.Angles(0, math.rad(90), 0)
	end
	-- el fuego: un núcleo de cubitos encendidos (voxel), Fire de Roblox y su luz
	local core = fk.box("FireCore", Vector3.new(2.3, 2.3, 2.3), 0, 2.1, 0, rgb(255, 150, 60), Enum.Material.Neon)
	core.Transparency = 0.15
	core.CFrame = core.CFrame * CFrame.Angles(0, math.rad(45), 0)
	core.CastShadow = false
	local top = fk.box("FireCore", Vector3.new(1.3, 1.3, 1.3), 0, 3.6, 0, rgb(255, 210, 110), Enum.Material.Neon)
	top.Transparency = 0.2
	top.CastShadow = false
	local fire = Instance.new("Fire")
	fire.Size = 10
	fire.Heat = 9
	fire.Color = rgb(255, 120, 40)
	fire.SecondaryColor = rgb(255, 200, 90)
	fire.Parent = core
	local warm = Instance.new("PointLight")
	warm.Color = rgb(255, 160, 80)
	warm.Range = 40
	warm.Brightness = 1.6
	warm.Shadows = true
	warm.Parent = core
	-- cuatro bancos de tronco en las diagonales, mirando al fuego
	for i = 0, 3 do
		local a = math.rad(45 + i * 90)
		local at = center + Vector3.new(math.cos(a) * 15, 0, math.sin(a) * 15)
		local face = CFrame.lookAt(at, Vector3.new(center.X, at.Y, center.Z))
		local seat = Scenery.block(group, at, Vector3.new(9, 1.5, 1.5), WALNUT, 0, Enum.Material.Wood)
		seat.Name = "BenchLog"
		seat.Shape = Enum.PartType.Cylinder
		seat.CFrame = face * CFrame.new(0, 1.55, 0)
		seat.CanCollide = true
		for _, x in ipairs({ -3, 3 }) do
			local stump = Scenery.block(group, at, Vector3.new(1, 1.6, 1.6), WALNUT_D, 0, Enum.Material.Wood)
			stump.Name = "BenchStump"
			stump.Shape = Enum.PartType.Cylinder
			stump.CFrame = face * CFrame.new(x, 0.5, 0) * CFrame.Angles(0, 0, math.rad(90))
		end
	end
	-- ocho faroles en el borde de los adoquines, entre las calles
	for i = 0, 7 do
		local a = math.rad(22.5 + i * 45)
		local at = center + Vector3.new(math.cos(a) * 29, 0, math.sin(a) * 29)
		local lk = kit(group, at, Vector3.new(0, 0, 1))
		lk.box("PlazaLampBase", Vector3.new(1.2, 0.4, 1.2), 0, 0.3, 0, STONE, Enum.Material.Cobblestone, true)
		lk.box("PlazaLampPost", Vector3.new(0.5, 4.2, 0.5), 0, 2.5, 0, WALNUT_D, Enum.Material.Wood, true)
		local lamp = lk.box("PlazaLamp", Vector3.new(0.9, 1.1, 0.9), 0, 5.1, 0, rgb(255, 200, 130), Enum.Material.Neon)
		lamp.CastShadow = false
		lk.box("PlazaLampCap", Vector3.new(1.2, 0.3, 1.2), 0, 5.8, 0, BRASS, Enum.Material.Metal)
		local l = Instance.new("PointLight")
		l.Color = rgb(255, 190, 120)
		l.Range = 14
		l.Brightness = 0.9
		l.Parent = lamp
	end
	--[[
		El primer nivel: la senda en zigzag (la línea del juego en el suelo),
		de la fogata hacia donde aparece todo el que entra (al sur), y el
		círculo de piedra para jugarlo.
	]]
	local tutorial = Chart.listLevels()[1]
	local firstWorld = tutorial and (Chart.getLevel(tutorial).world or Chart.getLevel(tutorial).theme) or nil
	if tutorial then
		group:SetAttribute("World", firstWorld)
		local pts = { Vector3.new(0, 0, 7.4), Vector3.new(0, 0, 8.6), Vector3.new(2.6, 0, 8.6), Vector3.new(2.6, 0, 11.2), Vector3.new(-2.6, 0, 11.2), Vector3.new(-2.6, 0, 13.8), Vector3.new(0, 0, 13.8), Vector3.new(0, 0, 15) }
		for i = 1, #pts - 1 do
			local a = (fk.frame * CFrame.new(pts[i])).Position
			local b = (fk.frame * CFrame.new(pts[i + 1])).Position
			local dir = (b - a).Unit
			bar(group, "TrailStone", (a + b) / 2 + Vector3.new(0, 0.22, 0), dir, (b - a).Magnitude + 2.2, 2.2, 0.16, rgb(214, 196, 166)).CastShadow = false
			bar(group, "TrailLine", (a + b) / 2 + Vector3.new(0, 0.34, 0), dir, (b - a).Magnitude + 0.6, 0.6, 0.1, BRASS).CastShadow = false
		end
		local padAt = center + Vector3.new(0, 0.2, 18.5)
		local pad = disc(group, "PlayPad", padAt + Vector3.new(0, 0.08, 0), 6, 0.16, rgb(214, 196, 166), Enum.Material.Slate, false)
		disc(group, "PadRing", padAt + Vector3.new(0, 0.06, 0), 6.8, 0.12, BRASS, Enum.Material.Metal, false)
		trigger(pad, "level", "level:" .. tutorial, 3.4, { World = firstWorld, LevelId = tutorial })
		-- El monolito, al lado del círculo y de cara al sitio de aparecer:
		-- "EMPIEZA AQUÍ" grabado y debajo una placa de latón con el nivel.
		local mk = kit(group, padAt, Vector3.new(0, 0, 1))
		mk.box("Monolith", Vector3.new(8, 4.6, 1.6), -8, 2.3, 0, STONE, Enum.Material.Slate, true)
		mk.box("MonolithCap", Vector3.new(8.4, 0.4, 2), -8, 4.8, 0, STONE_D, Enum.Material.Slate)
		local header = mk.box("TutorialHeader", Vector3.new(7, 1.4, 0.2), -8, 3.6, 0.86, STONE_D, Enum.Material.Slate)
		headerSign(header, "EMPIEZA AQUÍ", CREAM, Enum.NormalId.Front)
		header.CFrame = mk.frame * CFrame.new(-8, 3.6, 0.86) * CFrame.Angles(0, math.pi, 0)
		local plaque = mk.box("PedestalTop", Vector3.new(6, 1.6, 0.15), -8, 1.7, 0.88, rgb(150, 110, 50), Enum.Material.Metal)
		plaque.CFrame = mk.frame * CFrame.new(-8, 1.7, 0.88) * CFrame.Angles(0, math.pi, 0)
		plaque:SetAttribute("LevelId", tutorial)
		plaque:SetAttribute("Slot", 1)
		plaque:SetAttribute("Plaque", true)
	end
	--[[
		EL COFRE DIARIO (rehecho el 06/10/2026): un cofre del tesoro de
		verdad sobre un pedestal de piedra con anillo de neon: cuerpo de
		madera con bandas y esquinas doradas, tapa redondeada (ChestLid,
		con su bisagra ChestHinge: el cliente la abre al reclamarlo),
		cerradura dorada con una gema, una luz calida y destellos que suben.
		Mira hacia el sur (+Z), donde se pisa para abrirlo.
	]]
	local chestAt = Lobby.at(24.3, 15.6)
	--[[
		(12/11/2026) EL COFRE DE RACHA, rehecho. El dueño: "mejora el cofre
		de racha diaria". Un cofre de campamento (nogal oscuro con flejes de
		hierro y esquinas de latón, cerradura de latón con una piedra ámbar)
		sobre una basa de piedra con su placa grabada (ChestPlate: "COFRE
		DIARIO" y la racha, que escribe el cliente), y detrás un ARCO DE SIETE
		FAROLES (StreakLamp, atributo Day): se encienden tantos como días
		lleva tu racha (LineClient, lobbyUI.chestStreak). La racha se ve de
		un vistazo. La tapa sigue siendo ChestLid con su bisagra ChestHinge
		(el cliente la abre al reclamarlo).
	]]
	do
		local ck = kit(group, chestAt, Vector3.new(0, 0, 1))
		local walnut, walnutD, iron = rgb(110, 70, 42), rgb(74, 46, 28), rgb(52, 48, 50)
		local brass, stone, stoneD = rgb(196, 150, 70), rgb(128, 122, 116), rgb(96, 90, 86)
		local Y = 1.1 -- lo que sube la basa
		-- la basa de piedra y su placa grabada (de cara al sur, donde se pisa)
		ck.box("ChestPlinth", Vector3.new(6.4, Y, 4.6), 0, Y / 2, 0, stone, Enum.Material.Cobblestone, true)
		ck.box("ChestPlinthTrim", Vector3.new(6.7, 0.2, 4.9), 0, Y - 0.05, 0, stoneD, Enum.Material.Slate)
		local plate = ck.box("ChestPlate", Vector3.new(5.6, 0.9, 0.12), 0, Y / 2, 2.33, rgb(150, 110, 50), Enum.Material.Metal)
		do
			local gui = Instance.new("SurfaceGui")
			gui.Name = "ChestPlateGui"
			gui.Face = Enum.NormalId.Back
			gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			gui.PixelsPerStud = 60
			gui.LightInfluence = 0.4
			gui.MaxDistance = 90
			gui.Parent = plate
			local function line(name, text, x, w, font)
				local l = Instance.new("TextLabel")
				l.Name = name
				l.BackgroundTransparency = 1
				l.Position = UDim2.fromScale(x, 0.1)
				l.Size = UDim2.fromScale(w, 0.8)
				l.Font = font
				l.TextScaled = true
				l.TextColor3 = rgb(44, 30, 14)
				l.Text = text
				l.Parent = gui
			end
			line("Title", "COFRE DIARIO", 0.04, 0.5, Enum.Font.GothamBlack)
			line("Streak", "racha · —", 0.56, 0.4, Enum.Font.GothamBold)
		end
		-- el cofre
		ck.box("ChestBody", Vector3.new(4.4, 2.2, 3), 0, Y + 1.1, 0, walnut, Enum.Material.WoodPlanks, true)
		for _, x in ipairs({ -1.45, 1.45 }) do
			ck.box("ChestBand", Vector3.new(0.35, 2.3, 3.1), x, Y + 1.1, 0, iron, Enum.Material.Metal)
		end
		for _, c in ipairs({ { -2.1, -1.4 }, { 2.1, -1.4 }, { -2.1, 1.4 }, { 2.1, 1.4 } }) do
			ck.box("ChestCorner", Vector3.new(0.4, 2.3, 0.4), c[1], Y + 1.1, c[2], brass, Enum.Material.Metal)
		end
		for _, z in ipairs({ -1.55, 1.55 }) do
			ck.box("ChestStud", Vector3.new(3.6, 0.18, 0.12), 0, Y + 0.25, z, iron, Enum.Material.Metal)
		end
		ck.box("ChestTrim", Vector3.new(4.6, 0.3, 3.2), 0, Y + 2.15, 0, walnutD, Enum.Material.Wood)
		-- la tapa: medio cilindro tumbado con flejes, y su bisagra atrás
		local lid = Instance.new("Model")
		lid.Name = "ChestLid"
		lid.Parent = group
		local hinge = Scenery.block(lid, chestAt, Vector3.new(0.3, 0.3, 0.3), walnutD)
		hinge.Name = "ChestHinge"
		hinge.Transparency = 1
		hinge.CFrame = ck.at(0, Y + 2.3, -1.5)
		local dome = Scenery.block(lid, chestAt, Vector3.new(4.4, 3, 3), walnut, 0, Enum.Material.WoodPlanks)
		dome.Shape = Enum.PartType.Cylinder
		dome.CFrame = ck.at(0, Y + 2.3, 0)
		for _, x in ipairs({ -1.45, 1.45 }) do
			local band = Scenery.block(lid, chestAt, Vector3.new(0.35, 3.1, 3.1), iron, 0, Enum.Material.Metal)
			band.Shape = Enum.PartType.Cylinder
			band.CFrame = ck.at(x, Y + 2.3, 0)
		end
		local lock = Scenery.block(lid, chestAt, Vector3.new(0.9, 1, 0.3), brass, 0, Enum.Material.Metal)
		lock.Name = "ChestLock"
		lock.CFrame = ck.at(0, Y + 2.1, 1.6)
		local gem = Scenery.block(lid, chestAt, Vector3.new(0.42, 0.42, 0.2), rgb(255, 170, 70), 0, Enum.Material.Neon)
		gem.CFrame = ck.at(0, Y + 2.15, 1.78) * CFrame.Angles(0, 0, math.rad(45))
		-- el arco de los siete faroles de la racha, detrás del cofre
		for day = 1, 7 do
			local a = math.rad(-160 + (day - 1) * (140 / 6))
			local x, z = math.cos(a) * 5.6, math.sin(a) * 5.6
			ck.box("StreakPost", Vector3.new(0.4, 2.6, 0.4), x, 1.3, z, walnutD, Enum.Material.Wood, true)
			ck.box("StreakCap", Vector3.new(0.8, 0.2, 0.8), x, 3.5, z, brass, Enum.Material.Metal)
			local lamp = ck.box("StreakLamp", Vector3.new(0.7, 0.8, 0.7), x, 2.95, z, rgb(92, 74, 56), Enum.Material.Glass)
			lamp:SetAttribute("Day", day)
			lamp.CastShadow = false
			local l = Instance.new("PointLight")
			l.Color = rgb(255, 180, 100)
			l.Range = 7
			l.Brightness = 1
			l.Enabled = false
			l.Parent = lamp
		end
		-- luz cálida y destellos (cuando el cofre está por abrir)
		local glowPart = ck.box("ChestGlow", Vector3.new(1, 1, 1), 0, Y + 3.4, 0, brass)
		glowPart.Transparency = 1
		local light = Instance.new("PointLight")
		light.Color = rgb(255, 214, 120)
		light.Range = 12
		light.Brightness = 1.2
		light.Parent = glowPart
		local sparks = Instance.new("ParticleEmitter")
		sparks.Name = "ChestSparkles"
		sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		sparks.Color = ColorSequence.new(rgb(255, 214, 140))
		sparks.Size = NumberSequence.new(0.35, 0)
		sparks.Lifetime = NumberRange.new(1, 1.8)
		sparks.Rate = 5
		sparks.Speed = NumberRange.new(1, 2)
		sparks.SpreadAngle = Vector2.new(40, 40)
		sparks.LightEmission = 1
		sparks.Parent = glowPart
	end
	local spot = anchor(group, "ChestSpot", chestAt + Vector3.new(0, 0, 3.5))
	trigger(spot, "chest", "chest", 3.6)

	--[[
		LOS SETOS: un marco verde con flores alrededor de la plaza, por
		fuera, con un hueco en cada calle. Es lo que hace que la plaza se
		lea como plaza (un sitio con borde) y no como un suelo mas. Van en
		tramos largos (seto de Decor, con el largo del tramo) y se chocan
		con ellos: no se atraviesan.
	]]
	local r = Lobby.room("plaza").rect
	local out = 0.75 -- celdas por fuera del borde
	local onRoad = Lobby.hedgeGap
	local function hedgeRun(fx, fy, tx, ty)
		local a, b = Lobby.at(fx, fy), Lobby.at(tx, ty)
		local length = (b - a).Magnitude
		if length < 3 then
			return
		end
		local hedge = decor("seto", group, CFrame.fromMatrix((a + b) / 2, (b - a).Unit, Vector3.yAxis),
			-- (04/11/2026) tirando a oliva, como el césped
			{ length = length, flowers = true, palette = "bosque", yaw = 0, tint = rgb(84, 100, 60), tintAmount = 0.45 })
		hedge.Name = "Hedge"
		for _, part in ipairs(hedge:GetDescendants()) do
			if part:IsA("BasePart") and part.Size.Y > 1 then
				part.CanCollide = true
			end
		end
	end
	local sides = {
		{ function(t) return t, r[2] - out end, r[1] - out, r[3] + out },
		{ function(t) return t, r[4] + out end, r[1] - out, r[3] + out },
		{ function(t) return r[1] - out, t end, r[2] - out, r[4] + out },
		{ function(t) return r[3] + out, t end, r[2] - out, r[4] + out },
	}
	for _, side in ipairs(sides) do
		local point, t0, t1 = side[1], side[2], side[3]
		local runStart = nil
		local step = 0.25
		local t = t0
		while t <= t1 + 1e-6 do
			local gx, gy = point(t)
			local blocked = onRoad(gx, gy)
			if not blocked and not runStart then
				runStart = t
			elseif blocked and runStart then
				local ax, ay = point(runStart)
				local bx, by = point(t - step)
				hedgeRun(ax, ay, bx, by)
				runStart = nil
			end
			t += step
		end
		if runStart then
			local ax, ay = point(runStart)
			local bx, by = point(t1)
			hedgeRun(ax, ay, bx, by)
		end
	end

	--[[
		LAS PUERTAS DE LA PLAZA (03/11/2026, "más organizado, más entendible
		para cualquier jugador, que no sea tan a la intemperie"). Se probó
		una pérgola, pero las calles la cortaban en trozos sueltos. Ahora:
		  - un ARCO de nogal en cada calle que sale de la plaza, con su
		    letrero: hacia dentro dice adónde lleva (TIENDA, ESCENARIO...)
		    y hacia fuera, PLAZA; con un farol en cada poste;
		  - GUIRNALDAS de bombillas cálidas que van de arco en arco y a
		    postes en las esquinas, rodeando la plaza;
		  - un banco en tres esquinas (en la cuarta está el cofre).
	]]
	do
		local WOOD = Enum.Material.WoodPlanks
		local POST, DARK = rgb(107, 68, 41), rgb(74, 46, 28)
		local BRASS, CREAM = rgb(217, 164, 65), rgb(242, 234, 216)
		local STONE = rgb(128, 122, 116)
		local BULB = rgb(255, 214, 150)
		local gm = Instance.new("Model")
		gm.Name = "PlazaGates"
		gm.Parent = group
		local function block(name, at, size, color, material, collide)
			local p = Scenery.block(gm, at, size, color, 0, material)
			p.Name = name
			p.CanCollide = collide == true
			return p
		end
		local function lanternAt(pos)
			block("GateLanternCap", pos + Vector3.new(0, 0.9, 0), Vector3.new(1.2, 0.3, 1.2), BRASS, Enum.Material.Metal)
			local core = block("GateLantern", pos, Vector3.new(0.8, 1.3, 0.8), rgb(255, 196, 110), Enum.Material.Neon)
			core.CastShadow = false
			local light = Instance.new("PointLight")
			light.Color = rgb(255, 200, 130)
			light.Range = 14
			light.Brightness = 0.9
			light.Shadows = false
			light.Parent = core
		end
		local function pole(pos, height)
			block("GateBase", pos + Vector3.new(0, 0.3, 0), Vector3.new(1.8, 0.6, 1.8), STONE, Enum.Material.Cobblestone, true)
			block("GatePost", pos + Vector3.new(0, height / 2 + 0.6, 0), Vector3.new(1.1, height, 1.1), POST, WOOD, true)
			block("GatePostCap", pos + Vector3.new(0, height + 0.8, 0), Vector3.new(1.4, 0.4, 1.4), BRASS, Enum.Material.Metal)
		end
		-- A dónde lleva cada calle (en el orden de Lobby.WALKS).
		-- (12/11/2026) la calle del este lleva ahora a la cabaña de los donadores
		local DEST = { "TIENDA", "TOP DONADORES", "DESAFÍO DIARIO", "TALLER", "SALÓN DE LA FAMA" }
		local H = 9 -- alto de los postes de los arcos
		-- Puntos de anclaje de las guirnaldas, por lado: { t, punto }.
		local anchors = { top = {}, bottom = {}, left = {}, right = {} }
		local IN = 0.3 -- celdas hacia dentro del borde
		for i, w in ipairs(Lobby.WALKS) do
			local side, mid, half
			if math.abs(w[4] - r[2]) < 0.01 then
				side, mid, half = "top", (w[1] + w[3]) / 2, (w[3] - w[1]) / 2
			elseif math.abs(w[2] - r[4]) < 0.01 then
				side, mid, half = "bottom", (w[1] + w[3]) / 2, (w[3] - w[1]) / 2
			elseif math.abs(w[3] - r[1]) < 0.01 then
				side, mid, half = "left", (w[2] + w[4]) / 2, (w[4] - w[2]) / 2
			elseif math.abs(w[1] - r[3]) < 0.01 then
				side, mid, half = "right", (w[2] + w[4]) / 2, (w[4] - w[2]) / 2
			end
			if side then
				local function cell(t)
					if side == "top" then
						return t, r[2] + IN
					elseif side == "bottom" then
						return t, r[4] - IN
					elseif side == "left" then
						return r[1] + IN, t
					end
					return r[3] - IN, t
				end
				local outward = ({ top = Vector3.new(0, 0, -1), bottom = Vector3.new(0, 0, 1), left = Vector3.new(-1, 0, 0), right = Vector3.new(1, 0, 0) })[side]
				local a = Lobby.at(cell(mid - half - 0.45))
				local b = Lobby.at(cell(mid + half + 0.45))
				pole(a, H)
				pole(b, H)
				lanternAt(a + Vector3.new(0, H - 1.6, 0) - outward * 0.9)
				lanternAt(b + Vector3.new(0, H - 1.6, 0) - outward * 0.9)
				local c = (a + b) / 2 + Vector3.new(0, H + 0.2, 0)
				local span = (b - a).Magnitude
				local beam = block("GateBeam", c, Vector3.new(span + 2.4, 1, 1.3), DARK, WOOD, false)
				beam.CFrame = CFrame.lookAt(c, c + outward) -- su X va de poste a poste
				local board = block("GateSign", c, Vector3.new(span + 0.6, 1.8, 0.4), DARK, WOOD, false)
				board.CFrame = CFrame.lookAt(c - Vector3.new(0, 1.7, 0), c - Vector3.new(0, 1.7, 0) + outward)
				-- hacia la plaza (Back = hacia dentro): adónde lleva; hacia fuera: PLAZA
				headerSign(board, DEST[i] or "", CREAM, Enum.NormalId.Back)
				headerSign(board, "PLAZA", CREAM, Enum.NormalId.Front)
				local trim = block("GateSignTrim", c, Vector3.new(span + 0.8, 0.25, 0.5), BRASS, Enum.Material.Metal, false)
				trim.CFrame = board.CFrame * CFrame.new(0, 1, 0)
				local ta, tb = mid - half - 0.45, mid + half + 0.45
				table.insert(anchors[side], { t = ta, p = a, gateEnd = false })
				table.insert(anchors[side], { t = tb, p = b, gateStart = true })
			end
		end
		-- Postes en las esquinas (un poco hacia dentro).
		local corners = {
			{ r[1] + IN, r[2] + IN }, { r[3] - IN, r[2] + IN }, { r[1] + IN, r[4] - IN }, { r[3] - IN, r[4] - IN },
		}
		local cornerPos = {}
		for i, cc in ipairs(corners) do
			cornerPos[i] = Lobby.at(cc[1], cc[2])
			pole(cornerPos[i], H + 1)
		end
		table.insert(anchors.top, { t = r[1] + IN, p = cornerPos[1] })
		table.insert(anchors.top, { t = r[3] - IN, p = cornerPos[2] })
		table.insert(anchors.bottom, { t = r[1] + IN, p = cornerPos[3] })
		table.insert(anchors.bottom, { t = r[3] - IN, p = cornerPos[4] })
		table.insert(anchors.left, { t = r[2] + IN, p = cornerPos[1] })
		table.insert(anchors.left, { t = r[4] - IN, p = cornerPos[3] })
		table.insert(anchors.right, { t = r[2] + IN, p = cornerPos[2] })
		table.insert(anchors.right, { t = r[4] - IN, p = cornerPos[4] })
		-- Las guirnaldas: de un anclaje al siguiente, salvo dentro de un arco.
		for _, list in pairs(anchors) do
			table.sort(list, function(x, y)
				return x.t < y.t
			end)
			for k = 1, #list - 1 do
				local p0, p1 = list[k], list[k + 1]
				if not (p0.gateEnd == false and p1.gateStart) then
					local a, b = p0.p + Vector3.new(0, H, 0), p1.p + Vector3.new(0, H, 0)
					local len = (b - a).Magnitude
					local n = math.max(2, math.floor(len / 4))
					for j = 1, n - 1 do
						local f = j / n
						local sag = math.sin(f * math.pi) * math.min(2.2, len * 0.06)
						local bulb = block("PlazaBulb", a:Lerp(b, f) - Vector3.new(0, sag, 0), Vector3.new(0.45, 0.55, 0.45), BULB, Enum.Material.Neon)
						bulb.CastShadow = false
					end
					-- el cable
					local mid = (a + b) / 2 - Vector3.new(0, math.min(2.2, len * 0.06) * 0.7, 0)
					bar(gm, "PlazaWire", (a + mid) / 2, (mid - a).Unit, (mid - a).Magnitude, 0.08, 0.08, DARK).CastShadow = false
					bar(gm, "PlazaWire", (mid + b) / 2, (b - mid).Unit, (b - mid).Magnitude, 0.08, 0.08, DARK).CastShadow = false
				end
			end
		end
		-- Bancos en las esquinas de dentro, mirando al centro (no en la del cofre).
		for _, cc in ipairs({ { 15.8, 15.8 }, { 15.8, 24.2 }, { 24.2, 24.2 } }) do
			local at = Lobby.at(cc[1], cc[2])
			local cf = CFrame.lookAt(at, Vector3.new(center.X, at.Y, center.Z))
			local seat = block("PlazaBench", at, Vector3.new(6, 0.5, 1.8), rgb(150, 100, 56), WOOD, true)
			seat.CFrame = cf * CFrame.new(0, 1.6, 0)
			local back = block("PlazaBenchBack", at, Vector3.new(6, 1.6, 0.4), rgb(150, 100, 56), WOOD, true)
			back.CFrame = cf * CFrame.new(0, 2.7, 0.8)
			for _, dx in ipairs({ -2.5, 2.5 }) do
				local leg = block("PlazaBenchLeg", at, Vector3.new(0.4, 1.4, 1.6), DARK, WOOD)
				leg.CFrame = cf * CFrame.new(dx, 0.7, 0)
			end
		end
	end
	return center
end

----------------------------------------------------------------------
-- Los jardines de las esquinas
----------------------------------------------------------------------

local SAND = rgb(232, 216, 180)
local WATER = rgb(120, 200, 226)
local GRASS_TOP = -0.25
Lobby.GRASS_TOP = GRASS_TOP

--[[
	UN SENDERO DE GRAVA ORGANICO (06/10/2026): antes era un rectangulo de
	arena tirado sobre el cesped y "parecian rectangulos mal colocados".
	Ahora son losas redondas que se solapan, de tamaños y tonos un poco
	distintos, que serpentean un pelo a un lado y al otro, con guijarros
	sueltos por los bordes. Se pisa igual.
]]
--[[
	(04/11/2026, el campamento: "añade caminos en piedra para que tenga
	sentido".) Ya no es grava clara: es un CAMINO DE LOSAS de piedra, losas
	cuadradas de cubitos de tonos grises cálidos, una tras otra, un poco
	giradas y de anchos distintos, sobre una cama de tierra apisonada. Sin
	guijarros sueltos (el pasto alto del cliente los taparía). Se pisa
	igual que antes.
]]
local FLAGSTONES = { rgb(134, 128, 118), rgb(146, 138, 126), rgb(122, 116, 108), rgb(140, 130, 116) }
local function gravelPath(model, a, b, width)
	a, b = Vector3.new(a.X, 0, a.Z), Vector3.new(b.X, 0, b.Z)
	local length = (b - a).Magnitude
	if length < 0.5 then
		return
	end
	local dir = (b - a).Unit
	-- la cama de tierra, una sola pieza a lo largo
	local bed = Scenery.block(model, (a + b) / 2, Vector3.new(width + 0.6, 0.3, length + 1), rgb(104, 88, 68), 0, Enum.Material.Ground)
	bed.Name = "PathBed"
	bed.CFrame = CFrame.lookAt(Vector3.new((a.X + b.X) / 2, GRASS_TOP + 0.02, (a.Z + b.Z) / 2), Vector3.new(b.X, GRASS_TOP + 0.02, b.Z))
	bed.CanCollide = true
	bed.CastShadow = false
	-- las losas
	local step = math.max(2.2, width * 0.62)
	local n = math.max(1, math.floor(length / step))
	for i = 0, n do
		local p = a:Lerp(b, i / n)
		local w = width * (0.82 + 0.14 * math.sin(i * 2.3))
		local stone = Scenery.block(model, p, Vector3.new(w, 0.32, step * 0.86), FLAGSTONES[i % #FLAGSTONES + 1], 0, Enum.Material.Slate)
		stone.Name = "Path"
		stone.CFrame = CFrame.lookAt(Vector3.new(p.X, GRASS_TOP + 0.08 + (i % 2) * 0.02, p.Z), Vector3.new(p.X + dir.X, GRASS_TOP + 0.08 + (i % 2) * 0.02, p.Z + dir.Z)) * CFrame.Angles(0, math.sin(i * 1.9) * 0.08, 0)
		stone.CanCollide = true
		stone.CastShadow = false
	end
end

-- Un sendero de grava de la esquina de la plaza hacia un jardin; se para
-- `short` studs antes de su centro.
local function footpath(model, from, to, short)
	local a, b = Lobby.at(from[1], from[2]), Lobby.at(to[1], to[2])
	local dir = (b - a).Unit
	b -= dir * (short or 0)
	gravelPath(model, a, b, 4.5)
end

-- El marco de un jardin: centro en el suelo y mirando a la plaza.
local function gardenKit(model, id, gx, gy)
	local group = Instance.new("Model")
	group.Name = "Garden_" .. id
	group.Parent = model
	local center = Lobby.at(gx, gy, GRASS_TOP)
	local toward = (Lobby.ORIGIN - center) * Vector3.new(1, 0, 1)
	return group, kit(group, center, toward.Unit), center
end

--[[
	LA FUENTE DE PIEDRA (04/11/2026, el campamento; antes un patio blanco con
	una fuente de tazas redondas y agua celeste). Un patio de adoquines con
	bordillo de bloques, un pilón OCTOGONAL de piedra (ocho muros y sus
	esquineros), agua de verde azulado hondo, una columna de bloques con su
	taza cuadrada girada y el caño de latón que echa el chorro (partículas),
	cuatro jardineras de madera, cuatro faroles, bancas de nogal mirando al
	agua y un pino esbelto en cada esquina. Se entra desde la plaza (+z).
]]
local function fountainGarden(model, g)
	local group, k = gardenKit(model, g.id, g.at[1], g.at[2])
	local stone, stoneD = rgb(142, 134, 124), rgb(112, 106, 98)
	local water = rgb(58, 96, 100)
	local brass = rgb(196, 150, 70)
	local rng = Random.new(31)
	local R = 17
	k.cyl("Patio", 0.3, R * 2, 0, 0.09, 0, rgb(126, 120, 112), Enum.Material.Cobblestone, true)
	-- el bordillo: bloques alrededor, menos en la entrada
	for i = 0, 27 do
		local a = i / 28 * math.pi * 2
		if math.abs(math.sin(a) - 1) > 0.02 then
			local curb = k.box("PatioCurb", Vector3.new(1.2, 0.6, 2 * math.pi * R / 28 + 0.2), math.cos(a) * R, 0.3, math.sin(a) * R, i % 2 == 0 and stone or stoneD, Enum.Material.Cobblestone, true)
			curb.CFrame = k.at(math.cos(a) * R, 0.3, math.sin(a) * R) * CFrame.Angles(0, -a, 0)
		end
	end
	-- el pilón octogonal
	local BR = 6
	for i = 0, 7 do
		local a = (i + 0.5) / 8 * math.pi * 2
		local side = 2 * BR * math.tan(math.pi / 8)
		local wall = k.box("BasinWall", Vector3.new(1, 1.8, side), math.cos(a) * BR, 0.9, math.sin(a) * BR, stone, Enum.Material.Cobblestone, true)
		wall.CFrame = k.at(math.cos(a) * BR, 0.9, math.sin(a) * BR) * CFrame.Angles(0, -a, 0)
		local cap = k.box("BasinCap", Vector3.new(1.4, 0.3, side + 0.2), math.cos(a) * BR, 1.95, math.sin(a) * BR, stoneD, Enum.Material.Slate, true)
		cap.CFrame = k.at(math.cos(a) * (BR + 0.1), 1.95, math.sin(a) * (BR + 0.1)) * CFrame.Angles(0, -a, 0)
		local c = (i + 1) / 8 * math.pi * 2
		local r2 = BR / math.cos(math.pi / 8)
		k.box("BasinCorner", Vector3.new(1.4, 2.4, 1.4), math.cos(c) * r2, 1.2, math.sin(c) * r2, stoneD, Enum.Material.Cobblestone, true)
	end
	local pool = k.cyl("Water", 0.2, BR * 2 - 0.6, 0, 1.5, 0, water, Enum.Material.Glass)
	pool.Transparency = 0.15
	pool.Reflectance = 0.15
	-- la columna de bloques con su taza cuadrada y el caño de latón
	k.box("FountainBase", Vector3.new(2.8, 1.4, 2.8), 0, 1.9, 0, stoneD, Enum.Material.Cobblestone, true)
	k.box("FountainColumn", Vector3.new(1.6, 3, 1.6), 0, 4.1, 0, stone, Enum.Material.Cobblestone, true)
	local bowl = k.box("Bowl", Vector3.new(4.4, 0.6, 4.4), 0, 5.8, 0, stoneD, Enum.Material.Slate, true)
	bowl.CFrame = k.at(0, 5.8, 0) * CFrame.Angles(0, math.rad(45), 0)
	local bowlWater = k.box("Water", Vector3.new(3.6, 0.1, 3.6), 0, 6.12, 0, water, Enum.Material.Glass)
	bowlWater.CFrame = k.at(0, 6.12, 0) * CFrame.Angles(0, math.rad(45), 0)
	bowlWater.Transparency = 0.15
	k.box("FountainColumn", Vector3.new(0.9, 1.6, 0.9), 0, 6.9, 0, stone, Enum.Material.Cobblestone)
	local spout = k.box("Spout", Vector3.new(0.6, 0.6, 0.6), 0, 7.95, 0, brass, Enum.Material.Metal)
	-- El chorro: partículas que suben y caen (las mueve Roblox solo).
	local spray = Instance.new("ParticleEmitter")
	spray.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	spray.Color = ColorSequence.new(rgb(196, 220, 226))
	spray.LightEmission = 0.2
	spray.Size = NumberSequence.new(0.4, 0.12)
	spray.Transparency = NumberSequence.new(0.2, 1)
	spray.Lifetime = NumberRange.new(0.8, 1)
	spray.Speed = NumberRange.new(8, 10)
	spray.SpreadAngle = Vector2.new(14, 14)
	spray.Acceleration = Vector3.new(0, -26, 0)
	spray.Rate = 30
	spray.Parent = spout
	for i = 0, 3 do
		local a = i * math.pi / 2 + math.pi / 4
		planter(k, math.cos(a) * 11.5, math.sin(a) * 11.5, 4.6, 4.6, rng)
		streetLamp(group, k.at(math.cos(a) * 15, 0, math.sin(a) * 15).Position)
		-- Un pino esbelto en cada esquina del patio (04/11/2026: antes dos
		-- cipreses).
		pineAt(group, k.at(math.cos(a) * 21, 0, math.sin(a) * 21), rng, 1.1, "esbelto")
		-- Bancas entre jardineras, mirando al agua; la de la entrada no.
		local b = a + math.pi / 4
		if math.abs(math.sin(b) - 1) > 0.01 then
			local p = k.at(math.cos(b) * 12, 0.3, math.sin(b) * 12).Position
			local look = (k.at(0, 0.3, 0).Position - p) * Vector3.new(1, 0, 1)
			parkBench(group, CFrame.lookAt(p, p + look.Unit))
		end
	end
end

--[[
	EL LAGO DE LOS PINOS (04/11/2026; antes un estanque junto a la tienda).
	Su propia zona, pasada la avenida, entre las puertas de la sabana y del
	invierno. Agua de verdad de Terrain (ver lakeWater), honda, con orilla
	de arena; un muelle de tablones sobre pilotes que entra hasta el centro
	con el puesto de pesca en la punta, faroles al empezar, una caseta de
	pescador con su red y sus remos, una barca, juncos y nenúfares, rocas
	grandes con musgo y pinos alrededor. Los patos los pone el cliente
	(PondCenter, a ras del agua).
]]
local function lakeGarden(model, g)
	local group, k = gardenKit(model, g.id, g.at[1], g.at[2])
	local plank, walnut, walnutD = rgb(150, 104, 62), rgb(107, 68, 41), rgb(74, 46, 28)
	local brass, cream, slate = rgb(217, 164, 65), rgb(242, 234, 216), rgb(58, 54, 62)
	local WOOD = Enum.Material.WoodPlanks
	local R = Lobby.LAKE.radius
	local wy = Lobby.LAKE.surface - GRASS_TOP -- el agua, en el marco del jardín
	-- EL MUELLE, de la orilla (hacia la plaza) hasta cerca del centro.
	local pierFrom, pierTo = R + 7, 8
	local pierLen = pierFrom - pierTo
	k.box("Pier", Vector3.new(5, 0.5, pierLen), 0, 0.85, (pierFrom + pierTo) / 2, plank, WOOD, true)
	for _, side in ipairs({ -1, 1 }) do
		k.box("PierBeam", Vector3.new(0.5, 0.7, pierLen), side * 2.6, 0.55, (pierFrom + pierTo) / 2, walnutD, WOOD)
	end
	for z = pierTo + 1, pierFrom - 4, 6 do
		for _, side in ipairs({ -1, 1 }) do
			-- pilotes hasta el fondo, y una barandilla baja con su poste
			k.box("PierPost", Vector3.new(0.8, 16, 0.8), side * 2.5, 0.6 - 8, z, walnutD, Enum.Material.Wood)
			if z > pierTo + 4 then
				k.box("PierRailPost", Vector3.new(0.4, 2.4, 0.4), side * 2.5, 2.3, z, walnut, WOOD)
			end
		end
	end
	for _, side in ipairs({ -1, 1 }) do
		local railLen = pierFrom - 4 - (pierTo + 7)
		k.box("PierRail", Vector3.new(0.3, 0.3, railLen), side * 2.5, 3.4, (pierFrom - 4 + pierTo + 7) / 2, walnut, WOOD)
		streetLamp(group, k.at(side * 4.5, 0, pierFrom + 2).Position)
	end
	-- EL PUESTO DE PESCA, en la punta del muelle: una estera de tablas que
	-- se pisa (disparador "fish"), un arco con su letrero, un cubo de
	-- madera y la caja de cebos.
	local fishing = Lobby.FISHING
	local mat = k.box("FishMat", Vector3.new(4, 0.1, 3), 0, 1.13, fishing.spot, rgb(176, 122, 69), WOOD)
	k.box("FishMatTrim", Vector3.new(4.3, 0.08, 3.3), 0, 1.11, fishing.spot, brass, Enum.Material.Metal)
	trigger(mat, "fish", "fish", 3.6)
	-- El letrero es un arco: se pasa por debajo.
	local sign = k.box("FishSign", Vector3.new(4.6, 1.5, 0.3), 0, 7.4, fishing.spot + 2.6, walnutD, WOOD)
	headerSign(sign, "PESCA", cream, Enum.NormalId.Front)
	headerSign(sign, "PESCA", cream, Enum.NormalId.Back)
	k.box("FishSignTrim", Vector3.new(4.8, 0.2, 0.35), 0, 8.25, fishing.spot + 2.6, brass, Enum.Material.Metal)
	for _, side in ipairs({ -1, 1 }) do
		k.box("FishSignPost", Vector3.new(0.4, 6.6, 0.4), side * 2.15, 4.4, fishing.spot + 2.6, walnut, WOOD)
	end
	k.box("Bucket", Vector3.new(1.2, 1.2, 1.2), 1.7, 1.7, fishing.spot + 0.4, walnut, WOOD, true)
	k.box("BucketBand", Vector3.new(1.3, 0.15, 1.3), 1.7, 1.9, fishing.spot + 0.4, rgb(90, 86, 84), Enum.Material.Metal)
	k.box("BucketWater", Vector3.new(1, 0.1, 1), 1.7, 2.27, fishing.spot + 0.4, rgb(62, 108, 112), Enum.Material.Glass)
	k.box("BaitBox", Vector3.new(1.2, 0.7, 0.9), -1.7, 1.45, fishing.spot + 0.6, rgb(176, 122, 69), WOOD, true)
	anchor(group, "FishWater", k.at(0, wy, fishing.water).Position)

	-- LA CASETA DEL PESCADOR, en la orilla junto al muelle: tablas de
	-- nogal, tejado de pizarra a dos aguas, puerta, ventana con luz, una red
	-- tendida y dos remos apoyados.
	do
		local hx, hz = -13, R + 9
		local hut = k.at(hx, 0, hz)
		local function hb(name, size, x, y, z, color, material, collide)
			local p = k.box(name, size, hx + x, y, hz + z, color, material, collide)
			return p
		end
		hb("HutFloor", Vector3.new(9, 0.6, 7), 0, 0.3, 0, walnutD, WOOD, true)
		hb("HutWall", Vector3.new(9, 6, 0.5), 0, 3.6, -3.25, walnut, WOOD, true)
		hb("HutWall", Vector3.new(9, 6, 0.5), 0, 3.6, 3.25, walnut, WOOD, true)
		hb("HutWall", Vector3.new(0.5, 6, 6), -4.25, 3.6, 0, walnut, WOOD, true)
		hb("HutWall", Vector3.new(0.5, 6, 6), 4.25, 3.6, 0, walnut, WOOD, true)
		-- la puerta mira al lago (-z) y la ventana al muelle (+x)
		hb("HutDoor", Vector3.new(2.2, 4, 0.2), -1.5, 2.6, -3.55, walnutD, WOOD)
		hb("HutDoorKnob", Vector3.new(0.3, 0.3, 0.3), -0.7, 2.6, -3.7, brass, Enum.Material.Metal)
		local window = hb("HutWindow", Vector3.new(0.2, 1.6, 2.2), 4.55, 4, 0, rgb(255, 210, 150), Enum.Material.Neon)
		window.CastShadow = false
		hb("HutWindowFrame", Vector3.new(0.3, 0.3, 2.6), 4.6, 4.95, 0, walnutD, WOOD)
		hb("HutWindowFrame", Vector3.new(0.3, 0.3, 2.6), 4.6, 3.05, 0, walnutD, WOOD)
		-- el tejado: dos faldones de pizarra y la cumbrera
		local ang = math.rad(28)
		for _, side in ipairs({ -1, 1 }) do
			local roof = hb("HutRoof", Vector3.new(10.4, 0.5, 4.6), 0, 0, 0, slate, Enum.Material.Slate, true)
			roof.CFrame = hut * CFrame.new(0, 7.6, side * 1.9) * CFrame.Angles(side * ang, 0, 0)
		end
		hb("HutRidge", Vector3.new(10.6, 0.5, 0.6), 0, 8.75, 0, walnutD, WOOD)
		for s = 0, 2 do
			local w = 6 * (1 - (s + 0.5) / 3)
			hb("HutGable", Vector3.new(0.4, 0.6, w), -4.25, 6.9 + s * 0.6, 0, walnut, WOOD)
			hb("HutGable", Vector3.new(0.4, 0.6, w), 4.25, 6.9 + s * 0.6, 0, walnut, WOOD)
		end
		-- la red tendida en la pared, a cuadros
		for i = 0, 3 do
			hb("HutNet", Vector3.new(0.1, 2.4, 0.08), -4.55, 3.4, -1.8 + i * 0.8, rgb(200, 186, 150))
			hb("HutNet", Vector3.new(0.1, 0.08, 2.6), -4.55, 2.4 + i * 0.7, -0.6, rgb(200, 186, 150))
		end
		-- dos remos apoyados
		for i, x in ipairs({ 2.2, 3.1 }) do
			local oar = hb("HutOar", Vector3.new(0.25, 5, 0.25), x, 2.6, -3.8, plank, WOOD)
			oar.CFrame = hut * CFrame.new(x, 2.6, -3.8) * CFrame.Angles(0.2, 0, (i - 1.5) * 0.25)
			local blade = hb("HutOarBlade", Vector3.new(0.6, 1.4, 0.15), x, 0.6, -3.4, plank, WOOD)
			blade.CFrame = oar.CFrame * CFrame.new(0, -2.6, 0)
		end
		local hsign = hb("HutSign", Vector3.new(4, 1, 0.25), 1.6, 6.1, -3.6, walnutD, WOOD)
		headerSign(hsign, "CEBOS", cream, Enum.NormalId.Front)
		headerSign(hsign, "CEBOS", cream, Enum.NormalId.Back)
	end

	-- Una banca en la orilla mirando al agua, al otro lado del muelle.
	do
		local p = k.at(13, 0, R + 6).Position
		local look = (k.at(0, 0, 0).Position - p) * Vector3.new(1, 0, 1)
		parkBench(group, CFrame.lookAt(p, p + look.Unit))
	end
	-- Juncos en la orilla, en el agua baja (no delante del muelle ni de la caseta).
	for i = 0, 8 do
		local a = math.pi / 2 + 0.55 + i * ((math.pi * 2 - 1.1) / 8)
		decor("juncos", group, k.at(math.cos(a) * (R - 1.5), wy, math.sin(a) * (R - 1.5)), { palette = "bosque", scale = 2 })
	end
	-- Nenúfares y la barca, flotando a ras del agua.
	for i = 1, 8 do
		local a = i * 1.3 + 0.4
		local r = 14 + (i % 4) * 6
		decor("nenufar", group, k.at(math.cos(a) * r, wy + 0.05, math.sin(a) * r), { palette = "bosque", scale = 1.9 })
	end
	decor("barco", group, k.at(-18, wy - 0.2, -12), { scale = 2.4 })
	-- Rocas grandes con musgo en la orilla (ninguna piedrecita).
	for i, a in ipairs({ 2.8, 4.2, 5.4, 0.6 }) do
		decor("roca_musgo", group, k.at(math.cos(a) * (R + 6), 0, math.sin(a) * (R + 6)), { palette = "bosque", detail = 1, scale = 2 + (i % 3) * 0.5 })
	end
	-- Pinos alrededor, dejando libre el lado del muelle.
	local prng = Random.new(3031)
	for i, a in ipairs({ 3, 3.9, 4.7, 5.5, 0.2 }) do
		pineAt(group, k.at(math.cos(a) * (R + 13), 0, math.sin(a) * (R + 13)), prng, 1.9 + (i % 2) * 0.3)
	end
	anchor(group, "PondCenter", k.at(0, wy, 0).Position):SetAttribute("Radius", R - 10)
end

--[[
	EL AGUA DEL LAGO. Se le abre al suelo del parque un agujero redondo
	(CSG: SubtractAsync, solo en el servidor) y se llena con Terrain: un
	lecho de arena, la orilla de arena y el AGUA de Roblox en escalones,
	cada vez más hondo hacia el centro (16 en el medio). Se puede nadar.
	(04/11/2026: el agujero no se abría nunca, porque la CSG pide que una
	de las piezas esté en el juego y el parque aún no lo estaba; quedaba el
	disco de cristal de reserva, "esa textura". Ahora el molde se pone un
	momento en el workspace.) Si algo de eso no se puede (las pruebas en
	Lune), queda el disco de cristal.
]]
local function lakeWater(park, ground)
	local center = lakeFrame()
	local R = Lobby.LAKE.radius
	local H = R + 4
	local surface = Lobby.LAKE.surface - 2 -- el techo de las celdas de agua (múltiplo de 4)
	local ok = pcall(function()
		local terrain = workspace:FindFirstChildOfClass("Terrain")
		assert(terrain, "sin Terrain")
		local function fill(y0, y1, r, material)
			terrain:FillCylinder(CFrame.new(center.X, (y0 + y1) / 2, center.Z), y1 - y0, r, material)
		end
		if Lobby.parkIsTerrain then
			-- el parque ya es terreno: basta con cavar (sin CSG)
			-- (la capa de arriba, orilla de arena incluida, la pone el suelo)
			fill(surface - Lobby.LAKE.depth - 8, surface, H, Enum.Material.Sand)
			fill(surface, surface + 8, R, Enum.Material.Air)
			for s = 1, Lobby.LAKE.depth / 4 do
				fill(surface - s * 4, surface - (s - 1) * 4, R - (s - 1) * 6, Enum.Material.Air)
				fill(surface - s * 4, surface - (s - 1) * 4, R - (s - 1) * 6, Enum.Material.Water)
			end
			return
		end
		local hole = Instance.new("Part")
		hole.Shape = Enum.PartType.Cylinder
		hole.Anchored = true
		hole.CanCollide = false
		hole.Transparency = 1
		hole.Size = Vector3.new(ground.Size.X + 4, H * 2, H * 2)
		hole.CFrame = CFrame.new(center.X, ground.CFrame.Position.Y, center.Z) * CFrame.Angles(0, 0, math.rad(90))
		hole.Parent = workspace
		local okCut, carved = pcall(function()
			return ground:SubtractAsync({ hole })
		end)
		hole:Destroy()
		assert(okCut, carved)
		carved.Name = ground.Name
		carved.Anchored = true
		carved.CastShadow = false
		carved.UsePartColor = true
		carved.Color = ground.Color
		carved.Material = ground.Material
		carved.CollisionFidelity = Enum.CollisionFidelity.PreciseConvexDecomposition
		carved.Parent = park
		ground:Destroy()
		-- el hoyo lleno de arena hasta el césped...
		fill(surface - Lobby.LAKE.depth - 8, GRASS_TOP, H, Enum.Material.Sand)
		-- ...se vacía por encima del agua (queda la orilla)...
		fill(surface, surface + 8, R, Enum.Material.Air)
		-- ...y el agua, en escalones cada vez más hondos y estrechos (el
		-- agua de Terrain solo llena lo vacío: primero se vacía).
		local steps = Lobby.LAKE.depth / 4
		for s = 1, steps do
			fill(surface - s * 4, surface - (s - 1) * 4, R - (s - 1) * 6, Enum.Material.Air)
			fill(surface - s * 4, surface - (s - 1) * 4, R - (s - 1) * 6, Enum.Material.Water)
		end
	end)
	if not ok then
		local pond = disc(park, "Pond", Vector3.new(center.X, GRASS_TOP + 0.3, center.Z), R * 2, 0.5, WATER, Enum.Material.Glass, false)
		pond.Transparency = 0.25
		pond.CastShadow = false
	end
	Lobby.lakeIsWater = ok
	return ok
end

-- Una manta de picnic a cuadros: base y franjas cremas (04/11/2026: tonos
-- apagados, antes rojo y azul vivos con blanco).
local function blanket(k, x, z, color)
	k.box("Blanket", Vector3.new(8, 0.1, 6), x, 0.08, z, color, Enum.Material.Fabric)
	for _, dz in ipairs({ -2, 0, 2 }) do
		k.box("BlanketStripe", Vector3.new(8, 0.12, 0.8), x, 0.09, z + dz, rgb(226, 214, 190), Enum.Material.Fabric)
	end
	for _, dx in ipairs({ -3, -1, 1, 3 }) do
		k.box("BlanketStripe", Vector3.new(0.8, 0.13, 6), x + dx, 0.1, z, rgb(226, 214, 190), Enum.Material.Fabric)
	end
end

-- Una mesa de merendero de cubitos: cinco tablas de tablero, dos bancos
-- unidos y patas en A con su travesaño. z = el largo de la mesa.
local function picnicTable(k, x, z, yaw, wood, woodD)
	local frame = CFrame.new(x, 0, z) * CFrame.Angles(0, yaw, 0)
	local function b(name, size, at, color, collide)
		local p = k.box(name, size, 0, 0, 0, color, Enum.Material.WoodPlanks, collide)
		p.CFrame = k.at(0, 0, 0) * frame * at
		return p
	end
	for i = -2, 2 do
		b("TableTop", Vector3.new(0.56, 0.3, 7), CFrame.new(i * 0.6, 2.6, 0), i % 2 == 0 and wood or woodD, true)
	end
	for _, s in ipairs({ -1, 1 }) do
		b("TableBench", Vector3.new(1, 0.25, 7), CFrame.new(s * 2.3, 1.5, 0), wood, true)
		for _, e in ipairs({ -1, 1 }) do
			-- las patas en A, una a cada lado del tablero, en cada punta
			local leg = b("TableLeg", Vector3.new(0.3, 3.1, 0.3), CFrame.new(s * 1.2, 1.3, e * 2.6) * CFrame.Angles(0, 0, s * 0.55), woodD)
			leg.Name = "TableLeg"
		end
	end
	for _, e in ipairs({ -1, 1 }) do
		b("TableBrace", Vector3.new(5.4, 0.25, 0.3), CFrame.new(0, 1.35, e * 2.6), woodD, true)
	end
end

--[[
	EL MERENDERO (04/11/2026, el campamento; antes "el picnic" con mantas
	rojas y azules, manzanas y luces de colores). Dos mesas de merendero de
	cubitos (una con mantel a cuadros burdeos, un farol y una tetera; la
	otra con la cesta y el pan), una parrilla de piedra con brasas y humo,
	una manta en la hierba, luces cálidas colgadas entre postes y dos pinos
	de copa que dan sombra.
]]
local function picnicGarden(model, g)
	local group, k = gardenKit(model, g.id, g.at[1], g.at[2])
	local wood, woodD = rgb(140, 96, 60), rgb(100, 66, 40)
	local burgundy, cream = rgb(122, 35, 51), rgb(226, 214, 190)
	local brass, iron, stone = rgb(196, 150, 70), rgb(46, 42, 44), rgb(126, 120, 112)
	local rng = Random.new(47)
	-- el claro de tierra apisonada (el pasto no lo cubre)
	k.cyl("PicnicClearing", 0.2, 32, 0, 0.02, 0, rgb(112, 90, 66), Enum.Material.Ground, true).CastShadow = false
	-- (04/11/2026, campamento: pinos de copa que dan sombra, en vez de
	-- cerezos y luego robles)
	pineAt(group, k.at(-7, 0, -8), rng, 1.6, "copa")
	pineAt(group, k.at(12, 0, -12), rng, 1.4, "copa")
	-- las dos mesas
	picnicTable(k, -4, 4, 0.2, wood, woodD)
	picnicTable(k, 7, 8, -0.35, wood, woodD)
	-- la primera, con su mantel, un farol y una tetera
	local t1 = k.at(-4, 0, 4) * CFrame.Angles(0, 0.2, 0)
	local cloth = k.box("TableCloth", Vector3.new(3.2, 0.06, 4.6), 0, 0, 0, burgundy, Enum.Material.Fabric)
	cloth.CFrame = t1 * CFrame.new(0, 2.78, 0)
	for i = 0, 3 do
		local sq = k.box("TableClothCheck", Vector3.new(0.8, 0.07, 0.8), 0, 0, 0, cream, Enum.Material.Fabric)
		sq.CFrame = t1 * CFrame.new((i % 2 - 0.5) * 1.6, 2.79, (math.floor(i / 2) - 0.5) * 2.2)
	end
	local lantern = k.box("TableLantern", Vector3.new(0.6, 0.8, 0.6), 0, 0, 0, rgb(255, 200, 130), Enum.Material.Neon)
	lantern.CFrame = t1 * CFrame.new(0.3, 3.25, 0.6)
	lantern.CastShadow = false
	local glow = Instance.new("PointLight")
	glow.Color = rgb(255, 200, 140)
	glow.Range = 12
	glow.Brightness = 0.8
	glow.Parent = lantern
	local lcap = k.box("TableLanternCap", Vector3.new(0.8, 0.2, 0.8), 0, 0, 0, iron, Enum.Material.Metal)
	lcap.CFrame = t1 * CFrame.new(0.3, 3.75, 0.6)
	local pot = k.box("Teapot", Vector3.new(0.8, 0.7, 0.8), 0, 0, 0, rgb(70, 92, 84), Enum.Material.Metal)
	pot.CFrame = t1 * CFrame.new(-0.4, 3.15, -1.2)
	local spoutP = k.box("TeapotSpout", Vector3.new(0.2, 0.2, 0.5), 0, 0, 0, rgb(70, 92, 84), Enum.Material.Metal)
	spoutP.CFrame = t1 * CFrame.new(-0.4, 3.25, -1.75)
	-- la segunda, con la cesta y el pan
	local t2 = k.at(7, 0, 8) * CFrame.Angles(0, -0.35, 0)
	local basket = k.box("Basket", Vector3.new(1.4, 0.8, 1.1), 0, 0, 0, rgb(166, 126, 76), Enum.Material.Fabric)
	basket.CFrame = t2 * CFrame.new(0, 3.15, -1)
	local handle = k.box("BasketHandle", Vector3.new(0.15, 0.7, 1), 0, 0, 0, rgb(120, 86, 50), Enum.Material.WoodPlanks)
	handle.CFrame = t2 * CFrame.new(0, 3.9, -1)
	for i = 0, 1 do
		local loaf = k.box("Bread", Vector3.new(0.7, 0.45, 1.3), 0, 0, 0, rgb(196, 146, 84), Enum.Material.SmoothPlastic)
		loaf.CFrame = t2 * CFrame.new(-0.3 + i * 0.8, 2.98, 1.1) * CFrame.Angles(0, 0.3 * i, 0)
	end
	-- la parrilla de piedra con brasas y humo
	do
		local gx, gz = -11, 10
		k.box("GrillBase", Vector3.new(3.4, 1.8, 2.4), gx, 0.9, gz, stone, Enum.Material.Cobblestone, true)
		local ember = k.box("GrillEmbers", Vector3.new(2.8, 0.2, 1.8), gx, 1.85, gz, rgb(214, 96, 40), Enum.Material.Neon)
		ember.CastShadow = false
		for i = -3, 3 do
			k.box("GrillBar", Vector3.new(0.12, 0.12, 2.2), gx + i * 0.42, 2.1, gz, iron, Enum.Material.Metal)
		end
		k.box("GrillChimney", Vector3.new(1, 2.6, 1), gx - 1.2, 3, gz + 0.7, stone, Enum.Material.Cobblestone)
		local smoke = Instance.new("Smoke")
		smoke.Color = rgb(150, 140, 136)
		smoke.Opacity = 0.06
		smoke.RiseVelocity = 2
		smoke.Size = 1.2
		smoke.Parent = ember
		local heat = Instance.new("PointLight")
		heat.Color = rgb(255, 150, 80)
		heat.Range = 8
		heat.Brightness = 0.7
		heat.Parent = ember
	end
	-- una manta en la hierba, bajo el pino
	blanket(k, -5, -8, burgundy)
	-- luces cálidas entre dos postes
	local pa, pb = k.at(-14, 0, 2), k.at(15, 0, 2)
	for _, p in ipairs({ pa, pb }) do
		local post = Scenery.block(group, p.Position + Vector3.new(0, 4, 0), Vector3.new(0.6, 8, 0.6), woodD, 0, Enum.Material.WoodPlanks)
		post.Name = "LightPole"
	end
	stringLights(group, pa.Position + Vector3.new(0, 7.8, 0), pb.Position + Vector3.new(0, 7.8, 0), 2)
	for i = 1, 3 do
		decor("arbusto", group, k.at(-14 + i * 7, 0, -17), { palette = "bosque", scale = 1.2 })
	end
end

--[[
	EL MOLINO (04/11/2026, el campamento): el molino de madera (Decor, con
	un tinte de madera vieja), un campo de girasoles en dos hileras con su
	cerca rústica alrededor, pacas de heno cuadradas atadas con cuerda y
	una carretilla de madera.
]]
local function windmillGarden(model, g)
	local group, k = gardenKit(model, g.id, g.at[1], g.at[2])
	-- el patio de tierra
	k.cyl("MillYard", 0.2, 24, -8, 0.02, -2, rgb(112, 90, 66), Enum.Material.Ground, true).CastShadow = false
	do
		local cfM = k.facing(-6, 0, -10)
		local mol = decor("molino", group, cfM, { scale = 2.2, yaw = 0, tint = rgb(118, 90, 64), tintAmount = 0.62 })
		Lobby.aspasQueGiran(mol, cfM, 2.2)
	end
	for row = 0, 1 do
		for col = 0, 5 do
			decor("girasol", group, k.facing(1 + col * 2.8 + (row % 2) * 1.4, 0, 2.5 + row * 3.4), { yaw = 0, scale = 1.25, tint = rgb(150, 120, 80), tintAmount = 0.3 })
		end
	end
	-- la cerca alrededor del campo
	decor("valla_rustica", group, k.facing(8, 0, 10.5), { yaw = 0, length = 18 })
	decor("valla_rustica", group, k.facing(8, 0, -1.5), { yaw = 0, length = 18 })
	decor("valla_rustica", group, k.facing(17.5, 0, 4.5) * CFrame.Angles(0, math.pi / 2, 0), { yaw = 0, length = 11 })
	-- pacas de heno cuadradas, atadas
	local straw, twine = rgb(196, 170, 104), rgb(120, 96, 60)
	for i, at in ipairs({ { -13, 6, 0 }, { -10.2, 6.4, 0 }, { -11.6, 6.2, 1.6 } }) do
		local y = at[3] > 0 and 2.4 or 0.8
		local bale = k.box("HayBale", Vector3.new(2.6, 1.6, 1.6), at[1], y, at[2], straw, Enum.Material.Fabric, true)
		bale.CFrame = k.at(at[1], y, at[2]) * CFrame.Angles(0, i * 0.25, 0)
		for _, dx in ipairs({ -0.7, 0.7 }) do
			local band = k.box("HayTwine", Vector3.new(0.12, 1.64, 1.64), 0, 0, 0, twine, Enum.Material.Fabric)
			band.CFrame = bale.CFrame * CFrame.new(dx, 0, 0)
		end
	end
	-- la carretilla
	do
		local cf = k.at(-6, 0, 8) * CFrame.Angles(0, 0.6, 0)
		local wood, iron = rgb(126, 84, 52), rgb(46, 42, 44)
		local function b(name, size, at, color, material)
			local p = k.box(name, size, 0, 0, 0, color, material or Enum.Material.WoodPlanks)
			p.CFrame = cf * at
			return p
		end
		b("BarrowTray", Vector3.new(2.2, 0.9, 2.6), CFrame.new(0, 1.4, 0) * CFrame.Angles(math.rad(-6), 0, 0), wood)
		b("BarrowStraw", Vector3.new(1.8, 0.3, 2.2), CFrame.new(0, 1.85, 0), straw, Enum.Material.Fabric)
		b("BarrowWheel", Vector3.new(0.3, 1.2, 1.2), CFrame.new(0, 0.6, -1.6), iron, Enum.Material.Metal)
		for _, s in ipairs({ -1, 1 }) do
			b("BarrowHandle", Vector3.new(0.2, 0.2, 2.6), CFrame.new(s * 0.9, 1.2, 2.2) * CFrame.Angles(math.rad(12), 0, 0), wood)
			b("BarrowLeg", Vector3.new(0.2, 0.9, 0.2), CFrame.new(s * 0.8, 0.45, 0.9), wood)
		end
	end
end

local GARDEN_BUILDERS = { fuente = fountainGarden, lago = lakeGarden, picnic = picnicGarden, molino = windmillGarden }

----------------------------------------------------------------------
-- El parque
----------------------------------------------------------------------

-- (04/11/2026: tonos apagados, antes de caramelo)
local MEADOW = { rgb(176, 96, 104), rgb(196, 160, 80), rgb(140, 124, 170), rgb(226, 214, 190), rgb(190, 120, 84) }

-- Un manojo de flores de un color (o dos) sobre el cesped.
local function meadow(model, at, rng)
	-- (04/11/2026) Ya no son florecitas sueltas a ras del suelo (el pasto
	-- del terreno las tapa): son matas de cubitos con flores encima, que
	-- asoman sobre el pasto.
	local a = MEADOW[rng:NextInteger(1, #MEADOW)]
	local b = MEADOW[rng:NextInteger(1, #MEADOW)]
	for _ = 1, rng:NextInteger(4, 6) do
		local p = at + Vector3.new(rng:NextNumber(-2.5, 2.5), 0, rng:NextNumber(-2.5, 2.5))
		local s = rng:NextNumber(1, 1.5)
		local shrub = Scenery.block(model, Vector3.new(p.X, GRASS_TOP + 0.6 * s, p.Z), Vector3.new(1.4 * s, 1.2 * s, 1.4 * s), rgb(76, 104, 60):Lerp(rgb(96, 118, 66), rng:NextNumber()))
		shrub.Name = "Shrub"
		shrub.CastShadow = false
		local bloom = Scenery.block(model, Vector3.new(p.X + rng:NextNumber(-0.3, 0.3), GRASS_TOP + 1.2 * s + 0.2, p.Z + rng:NextNumber(-0.3, 0.3)), Vector3.new(0.6, 0.4, 0.6), rng:NextNumber() < 0.7 and a or b)
		bloom.Name = "Bloom"
		bloom.CastShadow = false
	end
end

-- Un punto del parque (fuera del pueblo, dentro de la avenida o fuera de
-- ella) que no cae en una parcela, una calle, un jardin ni un sendero.
local freeSpot
local TUNNEL_CACHE, tunnelBusy = nil, false -- los recorridos de los túneles (ver Lobby.tunnelPaths)
-- (Lo usa tambien el cliente: LobbyLife pone ahi su cesped y sus animales.)
function Lobby.freeSpot(p)
	return freeSpot(p)
end
function freeSpot(p)
	if inPlot(p, 1) then
		return false
	end
	local gx, gy = (p.X - Lobby.ORIGIN.X) / U + 20, (p.Z - Lobby.ORIGIN.Z) / U + 20
	for _, w in ipairs(Lobby.WALKS) do
		if gx > w[1] - 1 and gx < w[3] + 1 and gy > w[2] - 1 and gy < w[4] + 1 then
			return false
		end
	end
	if (Vector2.new(gx, gy) - Vector2.new(Lobby.DOOR.at[1], Lobby.DOOR.at[2])).Magnitude < 3.2 then
		return false
	end
	for _, zone in ipairs(Lobby.ZONES) do
		if (Vector2.new(gx, gy) - Vector2.new(zone.at[1], zone.at[2])).Magnitude < zone.radius then
			return false
		end
		if zone.pathFrom then
			local a, b = Vector2.new(zone.pathFrom[1], zone.pathFrom[2]), Vector2.new(zone.at[1], zone.at[2])
			local ab = b - a
			local t = math.clamp((Vector2.new(gx, gy) - a):Dot(ab) / ab:Dot(ab), 0, 1)
			if (Vector2.new(gx, gy) - (a + ab * t)).Magnitude < 1.4 then
				return false
			end
		end
	end
	-- El sendero del Escenario (12/11/2026): nada encima.
	local sp = Lobby.STAGE_PATH or {}
	for i = 1, #sp - 1 do
		local a, b = Vector2.new(sp[i][1], sp[i][2]), Vector2.new(sp[i + 1][1], sp[i + 1][2])
		local ab = b - a
		local t = math.clamp((Vector2.new(gx, gy) - a):Dot(ab) / ab:Dot(ab), 0, 1)
		if (Vector2.new(gx, gy) - (a + ab * t)).Magnitude < 1.4 then
			return false
		end
	end
	-- Los caminos del pueblo a las puertas de las zonas (de AVENUE_RADIUS
	-- - 20 al seto, ver parkFence): nada encima (04/11/2026).
	local fx, fz = p.X - Lobby.ORIGIN.X, p.Z - Lobby.ORIGIN.Z
	local fr = math.sqrt(fx * fx + fz * fz)
	if fr > Lobby.AVENUE_RADIUS - 24 then
		local deg = math.deg(math.atan2(fz, fx))
		for _, b in ipairs(Lobby.BIOMES) do
			local diff = math.abs((deg - b.angle + 540) % 360 - 180)
			if math.rad(diff) * fr < 6 then
				return false
			end
		end
	end
	for _, g in ipairs(Lobby.GARDENS) do
		-- El lago (agua de verdad, grande) aparta mas.
		local keep = g.id == "lago" and (Lobby.LAKE.radius + 12) / U or 7.5
		if (Vector2.new(gx, gy) - Vector2.new(g.at[1], g.at[2])).Magnitude < keep then
			return false
		end
		-- El sendero, de la esquina al jardin.
		local a, b = Vector2.new(g.from[1], g.from[2]), Vector2.new(g.at[1], g.at[2])
		local ab = b - a
		local t = math.clamp((Vector2.new(gx, gy) - a):Dot(ab) / ab:Dot(ab), 0, 1)
		if (Vector2.new(gx, gy) - (a + ab * t)).Magnitude < 1.4 then
			return false
		end
	end
	-- Los recorridos de las líneas de los túneles: nada encima.
	if TUNNEL_CACHE and not tunnelBusy then
		local q = Vector3.new(p.X, 0, p.Z)
		for _, path in ipairs(TUNNEL_CACHE) do
			for i = 1, #path.points - 1 do
				local a, b = path.points[i] * Vector3.new(1, 0, 1), path.points[i + 1] * Vector3.new(1, 0, 1)
				local ab = b - a
				local t = math.clamp((q - a):Dot(ab) / ab:Dot(ab), 0, 1)
				if (q - (a + ab * t)).Magnitude < 4 then
					return false
				end
			end
		end
	end
	return true
end

--[[
	LOS TÚNELES DE LAS LÍNEAS (04/11/2026, el dueño: "quita la línea que
	da vueltas a la plaza; que una que otra línea salga de un mini túnel A
	en el bosque, se invente un recorrido sin atravesar las casas ni las
	cosas y entre en un túnel B; con los accesorios, o que sea una de las
	skins; no tantas, que se satura").
	Tres parejas de bocas, en huecos libres del bosque entre la avenida y
	el seto (medidos con freeSpot): `from` y `to` en grados y radio. El
	recorrido es un ZIGZAG con giros de 90° como en el juego: de A a B se
	avanza alternando dos direcciones perpendiculares (la de A a B girada
	±45°), con tramos de largos distintos (semilla propia). Si el zigzag
	pisa algo se prueba otro reparto; si ninguno vale, ese túnel no sale.
	Lo usan el servidor (las bocas y la tierra del rastro) y el cliente
	(TunnelRunners, la línea que corre). Devuelve { points, from, to }.
]]
Lobby.TUNNELS = {
	{ from = { 164, 250 }, to = { 196, 222 }, seed = 11 },
	-- (30/11/2026) antes en { 342, 194 } → { 346, 252 }: ahí está ahora el
	-- Escenario de la historia; va donde estaba la Comba (que bajó a la Caverna)
	{ from = { 40, 194 }, to = { 44, 252 }, seed = 41 },
	{ from = { 238, 194 }, to = { 244, 250 }, seed = 37 },
}
local function tunnelZigzag(A, B, rng)
	local d = (B - A) * Vector3.new(1, 0, 1)
	local L = d.Magnitude
	local dir = d.Unit
	local s = math.sqrt(0.5)
	local u = Vector3.new(dir.X * s - dir.Z * s, 0, dir.X * s + dir.Z * s)
	local v = Vector3.new(dir.X * s + dir.Z * s, 0, -dir.X * s + dir.Z * s)
	local each = L * s
	local n = math.max(2, math.floor(each / 9))
	local function split()
		local parts, sum = {}, 0
		for i = 1, n do
			parts[i] = rng:NextNumber(0.55, 1.45)
			sum += parts[i]
		end
		for i = 1, n do
			parts[i] = parts[i] / sum * each
		end
		return parts
	end
	local us, vs = split(), split()
	local pts = { A }
	local p = A
	for i = 1, n do
		p += u * us[i]
		table.insert(pts, p)
		p += v * vs[i]
		table.insert(pts, p)
	end
	pts[#pts] = B
	return pts, u, v
end
function Lobby.tunnelPaths()
	if TUNNEL_CACHE then
		return TUNNEL_CACHE
	end
	tunnelBusy = true
	local list = {}
	for _, t in ipairs(Lobby.TUNNELS) do
		local A = Lobby.polar(t.from[1], t.from[2], GRASS_TOP)
		local B = Lobby.polar(t.to[1], t.to[2], GRASS_TOP)
		local rng = Random.new(t.seed)
		for _ = 1, 40 do
			local pts, u = tunnelZigzag(A, B, rng)
			local lastDir = ((pts[#pts] - pts[#pts - 1]) * Vector3.new(1, 0, 1)).Unit
			-- se mira el recorrido entero y las dos bocas
			local ok = freeSpot(A - u * 3) and freeSpot(B + lastDir * 3)
			for i = 1, #pts - 1 do
				local a, b = pts[i], pts[i + 1]
				local len = (b - a).Magnitude
				for k = 0, math.ceil(len / 2) do
					local q = a:Lerp(b, k / math.max(1, math.ceil(len / 2)))
					local r = ((q - Lobby.ORIGIN) * Vector3.new(1, 0, 1)).Magnitude
					if r < Lobby.AVENUE_RADIUS + 10 or r > Lobby.FENCE_R - 22 or not freeSpot(q) then
						ok = false
						break
					end
				end
				if not ok then
					break
				end
			end
			if ok then
				table.insert(list, { points = pts, out = u, into = lastDir })
				break
			end
		end
	end
	tunnelBusy = false
	TUNNEL_CACHE = list
	return list
end

--[[
	UNA BOCA DE TÚNEL: un montículo de piedra caliza con musgo encima, el
	hueco oscuro con su marco de madera (dos postes y el dintel, como la
	entrada de una mina), una viga encima y un farolito. `facing` es hacia
	donde mira el hueco (por donde sale o entra la línea).
]]
local function tunnelMouth(parent, at, facing, seed)
	local group = Instance.new("Model")
	group.Name = "TunnelMouth"
	group.Parent = parent
	local k = kit(group, at, facing)
	local rock, rockD = rgb(150, 142, 130), rgb(128, 120, 110)
	local moss = rgb(88, 116, 66)
	local walnutD, iron = rgb(74, 46, 28), rgb(46, 42, 44)
	local STONE = Enum.Material.Limestone
	local rng = Random.new(seed)
	k.box("TunnelRock", Vector3.new(9, 5.4, 6), 0, 2.7, -1.5, rock, STONE, true)
	for _, l in ipairs({ { -4.4, 2, -1, 3.6, 4, 5 }, { 4.4, 1.8, -1.2, 3.4, 3.6, 5 }, { 0, 5.4, -1.8, 7, 2.4, 5 } }) do
		local lump = k.box("TunnelRock", Vector3.new(l[4], l[5], l[6]), l[1], l[2], l[3], rng:NextNumber() < 0.5 and rock or rockD, STONE, true)
		lump.CFrame = k.at(l[1], l[2], l[3]) * CFrame.Angles(math.rad(rng:NextNumber(-12, 12)), math.rad(rng:NextNumber(-20, 20)), math.rad(rng:NextNumber(-12, 12)))
	end
	local top = k.box("TunnelMoss", Vector3.new(7.6, 0.8, 5), 0, 6.6, -1.8, moss, Enum.Material.Grass)
	top.CFrame = k.at(0, 6.6, -1.8) * CFrame.Angles(math.rad(5), math.rad(rng:NextNumber(-10, 10)), math.rad(3))
	-- el hueco y su marco
	k.box("TunnelHole", Vector3.new(3.6, 3.4, 0.4), 0, 1.7, 1.5, rgb(18, 16, 14), Enum.Material.SmoothPlastic)
	for _, s in ipairs({ -1, 1 }) do
		k.box("TunnelPost", Vector3.new(0.6, 3.9, 0.7), s * 2.1, 1.95, 1.7, walnutD, Enum.Material.WoodPlanks, true)
	end
	k.box("TunnelLintel", Vector3.new(5, 0.7, 0.8), 0, 4.1, 1.7, walnutD, Enum.Material.WoodPlanks, true)
	k.box("TunnelSill", Vector3.new(4.4, 0.25, 1.4), 0, 0.12, 2, rgb(104, 88, 68), Enum.Material.Ground)
	-- el farolito, a un lado
	k.box("TunnelLampPost", Vector3.new(0.3, 3.6, 0.3), 3.6, 1.8, 2.6, iron, Enum.Material.Metal)
	local lamp = k.box("TunnelLamp", Vector3.new(0.7, 0.8, 0.7), 3.6, 3.9, 2.6, rgb(255, 206, 140), Enum.Material.Neon)
	lamp.CastShadow = false
	k.box("TunnelLampCap", Vector3.new(0.9, 0.2, 0.9), 3.6, 4.4, 2.6, iron, Enum.Material.Metal)
	return group
end

-- Las bocas de todos los túneles (A mira hacia donde sale la línea; B,
-- hacia donde llega).
local function tunnels(model)
	local group = Instance.new("Model")
	group.Name = "Tunnels"
	group.Parent = model
	for i, path in ipairs(Lobby.tunnelPaths()) do
		local pts = path.points
		local A, B = pts[1], pts[#pts]
		tunnelMouth(group, A - path.out * 1.8, path.out, 500 + i * 7).Name = "TunnelMouth_" .. i .. "A"
		tunnelMouth(group, B + path.into * 1.8, -path.into, 600 + i * 7).Name = "TunnelMouth_" .. i .. "B"
	end
end

--[[
	LOS RINCONES DE ACAMPADA (04/11/2026): dónde va cada fogata. Salen
	solo de la forma del parque (sitios libres entre el pueblo y la
	avenida, separados entre sí), con su propia semilla: así el cliente
	sabe dónde están sin preguntar (LobbyLife no pone pasto encima).
]]
local CAMP_SITES
function Lobby.campSites()
	if CAMP_SITES then
		return CAMP_SITES
	end
	CAMP_SITES = {}
	local crng = Random.new(5150)
	for _ = 1, 400 do
		if #CAMP_SITES >= 6 then
			break
		end
		local a = crng:NextNumber(0, math.pi * 2)
		local r = crng:NextNumber(104, Lobby.AVENUE_RADIUS - 16)
		local c = Lobby.ORIGIN + Vector3.new(math.cos(a) * r, GRASS_TOP, math.sin(a) * r)
		local ok = freeSpot(c)
		for _, d in ipairs({ Vector3.new(16, 0, 0), Vector3.new(-16, 0, 0), Vector3.new(0, 0, 16), Vector3.new(0, 0, -16) }) do
			ok = ok and freeSpot(c + d)
		end
		for _, s in ipairs(CAMP_SITES) do
			if ((s - c) * Vector3.new(1, 0, 1)).Magnitude < 50 then
				ok = false
			end
		end
		if ok then
			table.insert(CAMP_SITES, c)
		end
	end
	return CAMP_SITES
end

--[[
	LA ROCA DE LA PUERTA: una roca grande de bloques girados (como las
	rocas low poly del juego), con musgo encima y, en su cara, una
	puertecita redonda de madera de cuento con su marco de piedra, su pomo
	dorado y un escalon; al lado un farolito, flores y setas. Discreta:
	baja, del color de la piedra, junto al sendero de la fuente. La puerta
	(FriendDoor, con su bisagra "Hinge") la abre el cliente cuando sale o
	entra un amigo.
]]
local function friendDoor(model)
	local d = Lobby.DOOR
	local group = Instance.new("Model")
	group.Name = "FriendRock"
	group.Parent = model
	local center = Lobby.at(d.at[1], d.at[2], GRASS_TOP)
	local front = Lobby.at(d.front[1], d.front[2], GRASS_TOP)
	local toward = ((front - center) * Vector3.new(1, 0, 1)).Unit
	local k = kit(group, center, toward)
	-- (04/11/2026, el campamento) Piedra caliza de tono cálido (antes casi
	-- blanca y lisa; la "roca" de Roblox salía sucia y oscura), musgo
	-- apagado y puerta de nogal.
	local rock = rgb(150, 142, 130)
	local rockDark = rgb(128, 120, 110)
	local STONE = Enum.Material.Limestone
	local moss = rgb(88, 116, 66)
	local wood = rgb(118, 78, 48)
	local rng = Random.new(91)

	--[[
		(15/11/2026) LA CUEVA, rehecha. El dueño: "no quites la cueva, la
		usaremos después; si podemos mejorar su estilo, mejor". Antes era un
		montón de bloques grises girados al azar que no casaba con el
		campamento. Ahora es una COLINA DE PIEDRA ESCALONADA en bloques
		ordenados (voxel, como el resto del lobby), de piedra cálida en tres
		tonos, con musgo en cada escalón, matas y lianas que cuelgan por el
		frente, y una ENTRADA DE MADERA (dos postes, dintel y alero, como la
		boca de una mina pequeña) que enmarca la puerta redonda.
	]]
	local stoneA, stoneB, stoneC = rgb(150, 140, 126), rgb(132, 123, 112), rgb(164, 154, 138)
	local mossDark = rgb(70, 96, 54)
	-- los escalones (el frente de los dos primeros queda en z = 4, donde va la puerta)
	local tiers = {
		{ 14, 3.1, 9, 0, 1.55, -0.5, stoneA },
		{ 12.4, 3, 9.2, 0, 4.6, -0.6, stoneB },
		{ 10.2, 2.6, 8.2, 0, 7.4, -1.1, stoneA },
		{ 7, 2, 6.2, 0.4, 9.7, -1.7, stoneC },
	}
	for i, t in ipairs(tiers) do
		k.box("Rock", Vector3.new(t[1], t[2], t[3]), t[4], t[5], t[6], t[7], STONE, true)
		-- su capa de musgo encima (un poco más pequeña) y un borde que asoma
		local cap = k.box("Moss", Vector3.new(t[1] - 0.8, 0.5, t[3] - 0.8), t[4], t[5] + t[2] / 2 + 0.2, t[6], i % 2 == 0 and mossDark or moss, Enum.Material.Grass)
		local _ = cap
	end
	-- bloques sueltos en las esquinas: que se lea colina y no tarta
	local chunks = {
		{ -7.6, 1.6, 1.2, 2.6, 3.2, 3.4, stoneB }, { -7.2, 4.2, -1.8, 2.4, 2.2, 3.6, stoneC },
		{ 7.6, 1.3, 0.6, 2.8, 2.6, 4.2, stoneC }, { 7.0, 3.9, -2.2, 2.2, 2.4, 3.2, stoneA },
		{ -5.4, 7.6, -3.2, 2.4, 2.4, 2.6, stoneB }, { 5.6, 7.2, -2.6, 2.6, 2.2, 2.8, stoneB },
		{ -2.6, 10.9, -2.4, 2.2, 1.6, 2.2, stoneA }, { 3.2, 10.6, -0.8, 1.6, 1.4, 1.8, stoneB },
		{ 0, 2, -5.6, 9, 3.4, 2.4, stoneB },
	}
	for _, c in ipairs(chunks) do
		k.box("Rock", Vector3.new(c[4], c[5], c[6]), c[1], c[2], c[3], c[7], STONE, true)
		k.box("Moss", Vector3.new(c[4] - 0.4, 0.4, c[6] - 0.4), c[1], c[2] + c[5] / 2 + 0.15, c[3], moss, Enum.Material.Grass)
	end
	-- el musgo que asoma por los bordes del frente y las lianas que cuelgan
	for _, m in ipairs({ { 0, 6.25, 4.05, 11.6 }, { 0, 8.85, 3.05, 9.4 }, { 0.4, 10.85, 1.45, 6.2 } }) do
		k.box("MossEdge", Vector3.new(m[4], 0.45, 0.5), m[1], m[2], m[3], mossDark, Enum.Material.Grass)
	end
	for _, v in ipairs({ { -5.6, 2.2 }, { -4.9, 1.4 }, { -1.9, 0.9 }, { 4.7, 1.8 }, { 5.6, 2.6 }, { 2.2, 1.1 } }) do
		local vine = k.box("Vine", Vector3.new(0.25, v[2], 0.25), v[1], 6.25 - v[2] / 2, 4.2, mossDark, Enum.Material.Grass)
		local _ = vine
		k.box("VineLeaf", Vector3.new(0.6, 0.35, 0.3), v[1], 6.25 - v[2] + 0.2, 4.25, moss, Enum.Material.Grass)
	end
	-- la entrada de madera: postes, dintel y alero
	local timber, timberDark = rgb(104, 68, 42), rgb(78, 50, 32)
	for _, x in ipairs({ -3.95, 3.95 }) do
		k.box("CavePost", Vector3.new(0.8, 6.8, 0.8), x, 3.4, 4.5, timber, Enum.Material.WoodPlanks, true)
		k.box("CavePostFoot", Vector3.new(1.2, 0.5, 1.2), x, 0.25, 4.5, timberDark, Enum.Material.WoodPlanks, true)
	end
	k.box("CaveLintel", Vector3.new(9.4, 0.9, 1), 0, 7.1, 4.5, timber, Enum.Material.WoodPlanks, true)
	k.box("CaveEave", Vector3.new(10.4, 0.35, 2), 0, 7.72, 4.9, timberDark, Enum.Material.WoodPlanks)
	for _, x in ipairs({ -3.2, 3.2 }) do
		-- las riostras en diagonal de las esquinas
		local brace = k.box("CaveBrace", Vector3.new(0.4, 1.8, 0.4), x, 6.2, 4.55, timberDark, Enum.Material.WoodPlanks)
		brace.CFrame = k.at(x, 6.2, 4.55) * CFrame.Angles(0, 0, math.rad(x < 0 and -40 or 40))
	end
	-- piedras sueltas al pie
	for _, s in ipairs({ { -6.2, 6.4, 1.2 }, { -7.4, 4.6, 0.9 }, { 6.8, 6.2, 1 }, { 4.6, 7.2, 0.7 } }) do
		k.box("Pebble", Vector3.new(s[3], s[3] * 0.6, s[3] * 0.8), s[1], s[3] * 0.3, s[2], stoneB, STONE)
	end

	-- El marco de piedra y el hueco oscuro (lo que se ve con la puerta abierta).
	local function disc(name, d, thick, z, color, parent)
		local p = Scenery.block(parent or group, center, Vector3.new(thick, d, d), color)
		p.Name = name
		p.Shape = Enum.PartType.Cylinder
		p.CFrame = k.at(0, 2.95, z) * CFrame.Angles(0, math.rad(90), 0)
		return p
	end
	disc("DoorFrame", 6.6, 0.4, 4.1, rockDark).CanCollide = true
	disc("DoorHole", 5.5, 0.08, 4.33, rgb(26, 22, 30))

	-- La puerta: madera redonda con dos tablones, pomo dorado y bisagra.
	local door = Instance.new("Model")
	door.Name = "FriendDoor"
	door.Parent = group
	disc("Door", 5.3, 0.35, 4.55, wood, door).Material = Enum.Material.WoodPlanks
	for _, x in ipairs({ -1.1, 1.1 }) do
		local plank = Scenery.block(door, center, Vector3.new(0.35, 4.4, 0.1), rgb(128, 82, 48))
		plank.Name = "DoorPlank"
		plank.CFrame = k.at(x, 2.95, 4.76)
	end
	local knob = Scenery.block(door, center, Vector3.new(0.45, 0.45, 0.45), rgb(196, 150, 70), 0, Enum.Material.Metal)
	knob.Name = "DoorKnob"
	knob.CFrame = k.at(1.7, 2.95, 4.9)
	local hinge = Scenery.block(door, center, Vector3.new(0.3, 0.3, 0.3), rockDark)
	hinge.Name = "Hinge"
	hinge.Transparency = 1
	hinge.CFrame = k.at(-2.65, 2.95, 4.55)

	-- El escalon, el farolito y lo que crece al pie.
	k.box("DoorStep", Vector3.new(5, 0.4, 2), 0, 0.2, 5.6, rockDark, STONE, true)
	-- (15/11/2026) el farolito, al lado de la entrada de madera
	k.box("LanternPost", Vector3.new(0.3, 3.4, 0.3), 5.6, 1.7, 5.8, rgb(46, 42, 44), Enum.Material.Metal)
	local lamp = k.box("Lantern", Vector3.new(0.8, 0.9, 0.8), 5.6, 3.8, 5.8, rgb(255, 226, 170), Enum.Material.Neon)
	lamp.CastShadow = false
	local light = Instance.new("PointLight")
	light.Color = rgb(255, 214, 160)
	light.Range = 10
	light.Brightness = 0.9
	light.Parent = lamp
	k.box("LanternCap", Vector3.new(1.1, 0.25, 1.1), 5.6, 4.37, 5.8, rgb(46, 42, 44), Enum.Material.Metal)
	meadow(group, k.at(-4.6, 0, 6).Position, rng)
	meadow(group, k.at(6.2, 0, 5).Position, rng)
	decor("hongos", group, k.at(-6.4, 0, 3.4), { palette = "bosque", scale = 1.6, tint = rgb(140, 110, 84), tintAmount = 0.45 })

	-- El caminito de grava hasta el sendero de la fuente.
	local a = Lobby.at(d.path[1], d.path[2])
	local b = k.at(0, 0, 6.6).Position
	gravelPath(group, a, b, 3)
end

--[[
	LA TORRE DEL RITMO. Una plataforma redonda de base, una columna blanca
	con anillos de colores (como un baston de caramelo), y alrededor la
	espiral de Lobby.PARKOUR_STEPS en los seis pastel. Tipos:
	  pad   bloque de 5x5;   small  bloque de 3x3 (cuesta mas);
	  post  poste redondo;   beam   pasarela fina de lado a lado;
	  truss escalera de rejilla pegada a la columna, de la plataforma de
	        abajo a la de arriba (se trepa);
	  rest  descansillo grande con su cartel "¡Mitad!".
	Arriba, la META: un disco dorado con barandilla, una nota musical
	gigante y la parte "ParkourGoal" (disparador "parkour"); y a un lado
	una nube "Bajar" (disparador "parkourDown") que te deja abajo. Abajo,
	el arco de la salida con su letrero y un cartel con el premio.
]]
-- (04/11/2026) madera, piedra y latón que se turnan (antes caramelo pastel):
-- siguen siendo distintos entre sí para leer los saltos.
-- (18/11/2026) el nombre del tramo que acaba en el puesto n
local function T_nombre(TA, n)
	local tr = TA.TRAMOS[n - 1]
	return tr and tr.nombre or ""
end
local PARKOUR_TINTS = {
	rgb(176, 122, 69), rgb(128, 122, 116), rgb(122, 35, 51),
	rgb(107, 68, 41), rgb(196, 150, 70), rgb(80, 76, 86),
}
local function parkourTower(model)
	local p = Lobby.PARKOUR
	local group = Instance.new("Model")
	group.Name = "ParkourTower"
	group.Parent = model
	local center = Lobby.at(p.at[1], p.at[2], GRASS_TOP)
	local toward = ((Lobby.ORIGIN - center) * Vector3.new(1, 0, 1)).Unit
	local k = kit(group, center, toward)
	-- la torre: piedra con anillos de latón, remates de nogal (04/11/2026)
	local white = rgb(74, 46, 28)
	local gold = rgb(217, 164, 65)

	-- La base y la columna con sus anillos.
	k.cyl("Plinth", 1.2, 40, 0, 0.6, 0, rgb(140, 132, 122), Enum.Material.Cobblestone, true)
	k.cyl("PlinthRim", 1, 41.5, 0, 0.5, 0, rgb(96, 90, 84), Enum.Material.Slate, false)
	k.cyl("Pillar", p.top, 9, 0, p.top / 2, 0, rgb(136, 128, 120), Enum.Material.Slate, true)
	for i = 1, math.floor(p.top / 9) do
		k.cyl("PillarRing", 1.4, 9.6, 0, i * 9, 0, gold, Enum.Material.Metal, false)
	end

	-- El recorrido.
	local function polar(angle, r)
		local a = math.rad(angle)
		return math.sin(a) * r, math.cos(a) * r
	end
	for i, step in ipairs(Lobby.PARKOUR_STEPS) do
		local kind, angle, y, r = step[1], step[2], step[3], step[4]
		local x, z = polar(angle, r)
		local tint = PARKOUR_TINTS[(i - 1) % #PARKOUR_TINTS + 1]
		local name = "Step" .. i
		if kind == "pad" or kind == "small" or kind == "rest" then
			local size = kind == "small" and 3 or (kind == "rest" and 7 or 5)
			local part = k.box(name, Vector3.new(size, 1.2, size), x, y - 0.6, z, tint, Enum.Material.SmoothPlastic, true)
			part.CFrame = k.at(x, y - 0.6, z) * CFrame.Angles(0, math.rad(angle), 0)
			-- Un filo blanco debajo, para que se lea el borde desde abajo.
			local lip = k.box(name .. "Lip", Vector3.new(size + 0.3, 0.3, size + 0.3), x, y - 1.3, z, white)
			lip.CFrame = k.at(x, y - 1.3, z) * CFrame.Angles(0, math.rad(angle), 0)
			if kind == "rest" then
				local sign = k.box("HalfSign", Vector3.new(4.5, 1.6, 0.3), x, y + 2.6, z, white)
				local out = Vector3.new(x, 0, z).Unit
				sign.CFrame = k.at(x, y + 2.6, z) * CFrame.lookAt(Vector3.zero, -Vector3.new(out.X, 0, out.Z))
				headerSign(sign, "¡Mitad!", rgb(242, 234, 216), Enum.NormalId.Back)
				headerSign(sign, "¡Mitad!", rgb(242, 234, 216), Enum.NormalId.Front)
				k.box("HalfPost", Vector3.new(0.3, 2.2, 0.3), x, y + 1.1, z, rgb(150, 150, 170))
			end
		elseif kind == "post" then
			local part = k.cyl(name, 1.2, 3, x, y - 0.6, z, tint, Enum.Material.SmoothPlastic, true)
			part.Name = name
			k.box(name .. "Stem", Vector3.new(0.8, 4, 0.8), x, y - 3.2, z, white)
		elseif kind == "beam" then
			-- Tangente a la espiral, de 13 studs, y fina.
			local part = k.box(name, Vector3.new(1.4, 1, 13), x, y - 0.5, z, tint, Enum.Material.SmoothPlastic, true)
			part.CFrame = k.at(x, y - 0.5, z) * CFrame.Angles(0, math.rad(angle + 90), 0)
			for _, e in ipairs({ -1, 1 }) do
				local cap = k.box(name .. "Cap", Vector3.new(1.8, 1.2, 1.2), x, y - 0.5, z, white, Enum.Material.SmoothPlastic, true)
				cap.CFrame = part.CFrame * CFrame.new(0, 0, e * 6.5)
			end
		elseif kind == "truss" then
			-- La escalera va del escalon de antes hasta esta altura.
			local from = Lobby.PARKOUR_STEPS[i - 1][3]
			local height = y - from + 1
			local truss = Instance.new("TrussPart")
			truss.Name = name
			truss.Anchored = true
			truss.Color = tint
			truss.Material = Enum.Material.SmoothPlastic
			truss.Size = Vector3.new(2, height, 2)
			truss.CFrame = k.at(x, from + height / 2 - 1, z) * CFrame.Angles(0, math.rad(angle), 0)
			truss.Parent = group
		end
	end

	--[[
		(18/11/2026) LA TORRE SIGUE SUBIENDO (TorreArriba): la columna sigue
		hasta la cumbre, por la escotilla de la cúpula, con los nueve tramos y
		sus puestos. Lo que se mueve (barras, plataformas que caen,
		trampolines, lava) lo anima el cliente (TorreParkour) con los
		atributos que se ponen aquí; las cintas empujan con la física.
	]]
	do
		local TA = require(script.Parent:WaitForChild("TorreArriba"))
		local datos = TA.pasos()
		local cumbre = datos.cumbre
		local alto = cumbre - p.top
		k.cyl("PillarArriba", alto, 9, 0, p.top + alto / 2, 0, rgb(136, 128, 120), Enum.Material.Slate, true)
		for yy = p.top + 9, cumbre - 4, 9 do
			k.cyl("PillarRing", 1.4, 9.6, 0, yy, 0, gold, Enum.Material.Metal, false)
		end
		local cuerdaCol, lavaCol, iron = rgb(206, 182, 140), rgb(255, 110, 40), rgb(46, 42, 44)
		local anterior = nil
		for idx, s in ipairs(datos.pasos) do
			local v = TA.local_(s.ang, s.y, s.r)
			local x, y, z = v.X, v.Y, v.Z
			local name = "Arriba" .. idx
			local tint = PARKOUR_TINTS[(idx - 1) % #PARKOUR_TINTS + 1]
			local giro = CFrame.Angles(0, math.rad(s.ang), 0)
			local tangente = CFrame.Angles(0, math.rad(s.ang + 90), 0)
			local function losa(nombre, tam, color, material)
				local part = k.box(nombre, Vector3.new(tam, 1.2, tam), x, y - 0.6, z, color, material or Enum.Material.SmoothPlastic, true)
				part.CFrame = k.at(x, y - 0.6, z) * giro
				local lip = k.box(nombre .. "Lip", Vector3.new(tam + 0.3, 0.3, tam + 0.3), x, y - 1.3, z, white)
				lip.CFrame = k.at(x, y - 1.3, z) * giro
				return part
			end
			if s.tipo == "poste" then
				k.cyl(name, 1.2, s.tam, x, y - 0.6, z, tint, Enum.Material.SmoothPlastic, true)
				k.box(name .. "Stem", Vector3.new(0.8, 4, 0.8), x, y - 3.2, z, white)
			elseif s.tipo == "rejilla" then
				local truss = Instance.new("TrussPart")
				truss.Name = name
				truss.Anchored = true
				truss.Color = gold
				truss.Material = Enum.Material.Metal
				truss.Size = Vector3.new(2, TA.REJILLA + 2, 2)
				truss.CFrame = k.at(x, y - TA.REJILLA / 2, z) * giro
				truss.Parent = group
			elseif s.tipo == "cuerda" then
				local part = k.box(name, Vector3.new(s.tam, 0.6, 11), x, y - 0.3, z, cuerdaCol, Enum.Material.Fabric, true)
				part.CFrame = k.at(x, y - 0.3, z) * tangente
				for _, e in ipairs({ -1, 1 }) do
					local cap = k.box(name .. "Nudo", Vector3.new(1.2, 1.2, 1.2), x, y - 0.3, z, rgb(107, 68, 41), Enum.Material.WoodPlanks, true)
					cap.CFrame = part.CFrame * CFrame.new(0, 0, e * 5.5)
				end
			elseif s.tipo == "cae" then
				local part = losa(name, s.tam, rgb(214, 186, 140), Enum.Material.WoodPlanks)
				part:SetAttribute("Cae", true)
			elseif s.tipo == "barra" then
				losa(name, s.tam, tint)
				k.cyl(name .. "Eje", 1.6, 1, x, y + 0.6, z, iron, Enum.Material.Metal, false).CFrame = k.at(x, y + 0.6, z) * CFrame.Angles(0, 0, math.rad(90))
				local barra = k.box(name .. "Barra", Vector3.new(s.tam * 1.8, 0.7, 0.7), x, y + 1.4, z, rgb(160, 40, 44), Enum.Material.Metal, false)
				barra:SetAttribute("Gira", (idx % 2 == 0) and 1.7 or -1.7)
				barra:SetAttribute("Centro", k.at(x, y + 1.4, z).Position)
				barra:SetAttribute("Devuelve", true)
			elseif s.tipo == "trampolin" then
				local part = losa(name, s.tam, gold, Enum.Material.Metal)
				local tela = k.box(name .. "Salto", Vector3.new(s.tam - 0.8, 0.3, s.tam - 0.8), x, y + 0.15, z, rgb(200, 50, 56), Enum.Material.Fabric, true)
				tela.CFrame = k.at(x, y + 0.15, z) * giro
				tela:SetAttribute("Salto", TA.SALTO)
				local _ = part
			elseif s.tipo == "rodeo" then
				losa(name, s.tam, tint)
				-- la pared entre este y el de antes: hay que rodearla por fuera
				if anterior and anterior.tipo == "rodeo" then
					local mid = math.rad((anterior.ang + s.ang) / 2)
					local dir = Vector3.new(math.sin(mid), 0, math.cos(mid))
					local largo = 11
					local cen = dir * (5 + largo / 2)
					local yy = (anterior.y + s.y) / 2 + 3
					local pared = k.box(name .. "Pared", Vector3.new(1, 13, largo), cen.X, yy, cen.Z, rgb(128, 122, 116), Enum.Material.Cobblestone, true)
					pared.CFrame = k.at(cen.X, yy, cen.Z) * CFrame.Angles(0, math.atan2(dir.X, dir.Z), 0)
				end
			elseif s.tipo == "cinta" then
				local part = k.box(name, Vector3.new(3, 0.8, 10), x, y - 0.4, z, rgb(40, 38, 40), Enum.Material.Rubber, true)
				part.CFrame = k.at(x, y - 0.4, z) * tangente
				-- empuja hacia atrás (hacia el paso de antes)
				local a = math.rad(s.ang)
				local avance = k.frame:VectorToWorldSpace(Vector3.new(math.cos(a), 0, -math.sin(a)))
				part.AssemblyLinearVelocity = -avance * TA.CINTA
				for _, e in ipairs({ -1, 1 }) do
					local rod = k.box(name .. "Rodillo", Vector3.new(3.4, 1, 1), x, y - 0.4, z, gold, Enum.Material.Metal, false)
					rod.CFrame = part.CFrame * CFrame.new(0, 0, e * 5)
				end
			elseif s.tipo == "lava" then
				losa(name, s.tam, rgb(80, 76, 86), Enum.Material.Slate)
				local lado = (idx % 2 == 0) and 1 or -1
				local lava = k.box(name .. "Lava", Vector3.new(s.tam * 0.55, 0.25, s.tam), x, y + 0.1, z, lavaCol, Enum.Material.Neon, true)
				lava.CFrame = k.at(x, y + 0.1, z) * giro * CFrame.new(lado * s.tam * 0.22, 0, 0)
				lava:SetAttribute("Lava", true)
				lava:SetAttribute("Devuelve", true)
			elseif s.tipo == "puesto" then
				local esCumbre = s.n == #TA.TRAMOS + 1
				local tam = esCumbre and 20 or s.tam
				local pad
				if esCumbre then
					pad = k.cyl(name, 1.2, tam, x, y - 0.6, z, rgb(176, 122, 69), Enum.Material.WoodPlanks, true)
					k.cyl(name .. "Aro", 0.8, tam + 1.5, x, y - 1, z, gold, Enum.Material.Metal, false)
				else
					pad = losa(name, tam, rgb(107, 68, 41), Enum.Material.WoodPlanks)
					local aro = k.box(name .. "Aro", Vector3.new(tam + 0.6, 0.4, tam + 0.6), x, y - 0.15, z, gold, Enum.Material.Metal, false)
					aro.CFrame = k.at(x, y - 0.15, z) * giro
				end
				local _ = pad
				-- el cartel del puesto, mirando hacia fuera
				local fuera = Vector3.new(x, 0, z).Unit
				local cartel = k.box(name .. "Cartel", Vector3.new(5.6, 1.8, 0.3), x + fuera.X * (tam / 2 - 0.4), y + 2.8, z + fuera.Z * (tam / 2 - 0.4), white)
				cartel.CFrame = k.at(x + fuera.X * (tam / 2 - 0.4), y + 2.8, z + fuera.Z * (tam / 2 - 0.4)) * CFrame.lookAt(Vector3.zero, Vector3.new(fuera.X, 0, fuera.Z))
				local texto = esCumbre and "¡LA CUMBRE!" or string.format("PUESTO %d · %s", s.n, string.upper(T_nombre(TA, s.n)))
				headerSign(cartel, texto, rgb(242, 234, 216), Enum.NormalId.Front)
				headerSign(cartel, texto, rgb(242, 234, 216), Enum.NormalId.Back)
				k.box(name .. "Poste", Vector3.new(0.3, 2.2, 0.3), x + fuera.X * (tam / 2 - 0.4), y + 1.1, z + fuera.Z * (tam / 2 - 0.4), iron)
				local disp = k.box(name .. "Puesto", Vector3.new(tam - 1, 1, tam - 1), x, y + 1.2, z, gold)
				disp.Transparency = 1
				disp.Name = "ParkourPuesto" .. s.n
				trigger(disp, "parkourPuesto", tostring(s.n), esCumbre and 7 or 3.5)
				if esCumbre then
					-- la nota gigante de la cumbre y la nube para bajar
					local nota = Instance.new("Model")
					nota.Name = "CumbreNota"
					nota.Parent = group
					local head = Scenery.block(nota, center, Vector3.new(5, 4.2, 2.6), gold, 0, Enum.Material.Metal)
					head.CFrame = k.at(x - 2, y + 5.5, z)
					local stem = Scenery.block(nota, center, Vector3.new(1, 11, 1), gold, 0, Enum.Material.Metal)
					stem.CFrame = k.at(x + 0.3, y + 11, z)
					local flag = Scenery.block(nota, center, Vector3.new(4.2, 1.6, 1), gold, 0, Enum.Material.Metal)
					flag.CFrame = k.at(x + 2.2, y + 15.4, z) * CFrame.Angles(0, 0, math.rad(-25))
					local luz = Instance.new("PointLight")
					luz.Color = gold
					luz.Range = 30
					luz.Brightness = 2
					luz.Parent = head
					local dx, dz = -fuera.X, -fuera.Z
					local down = k.box("ParkourDownCumbre", Vector3.new(3.4, 0.6, 3.4), x + dx * 7, y + 0.3, z + dz * 7, rgb(210, 235, 255), Enum.Material.SmoothPlastic, true)
					trigger(down, "parkourDown", "parkourDown", 2.6)
					local downSign = k.box("DownSignCumbre", Vector3.new(3.6, 1.2, 0.2), x + dx * 8.6, y + 2.6, z + dz * 8.6, white)
					headerSign(downSign, "Bajar", rgb(96, 158, 226), Enum.NormalId.Front)
					headerSign(downSign, "Bajar", rgb(96, 158, 226), Enum.NormalId.Back)
				end
			end
			anterior = s
		end
	end

	-- La meta: disco dorado con barandilla, la nota gigante y su disparador.
	k.cyl("GoalDisc", 1.2, 18, 0, p.top + 0.6, 0, rgb(176, 122, 69), Enum.Material.WoodPlanks, true)
	k.cyl("GoalRim", 0.8, 19.5, 0, p.top + 0.2, 0, gold, Enum.Material.Metal, false)
	-- Dos huecos en la barandilla: por donde se llega (el angulo del
	-- ultimo escalon) y, enfrente, por donde se baja.
	local arrive = Lobby.PARKOUR_STEPS[#Lobby.PARKOUR_STEPS][2] % 360
	local leave = (arrive + 180) % 360
	for i = 0, 23 do
		local deg = i * 15
		local function near(target)
			local d = math.abs((deg - target + 180) % 360 - 180)
			return d < 20
		end
		if not near(arrive) and not near(leave) then
			local a = math.rad(deg)
			k.box("Rail", Vector3.new(0.4, 2.4, 0.4), math.sin(a) * 8.6, p.top + 2.4, math.cos(a) * 8.6, white)
		end
	end
	local note = Instance.new("Model")
	note.Name = "GoalNote"
	note.Parent = group
	-- la nota de la meta, de latón y de cubitos
	local head = Scenery.block(note, center, Vector3.new(3.6, 3, 2), gold, 0, Enum.Material.Metal)
	head.CFrame = k.at(-1.4, p.top + 4, 0)
	local stem = Scenery.block(note, center, Vector3.new(0.7, 8, 0.7), gold, 0, Enum.Material.Metal)
	stem.CFrame = k.at(0.2, p.top + 8, 0)
	local flag = Scenery.block(note, center, Vector3.new(3, 1.2, 0.7), gold, 0, Enum.Material.Metal)
	flag.CFrame = k.at(1.6, p.top + 11.2, 0) * CFrame.Angles(0, 0, math.rad(-25))
	local light = Instance.new("PointLight")
	light.Color = gold
	light.Range = 18
	light.Brightness = 1.2
	light.Parent = head
	local goal = k.box("ParkourGoal", Vector3.new(16, 1, 16), 0, p.top + 1.4, 0, gold)
	goal.Transparency = 1
	-- Hay que llegar hasta la nota (no basta con tocar el borde).
	trigger(goal, "parkour", "parkour", 5)
	-- La nube de bajar, en el hueco de enfrente de la llegada.
	local dx, dz = math.sin(math.rad(leave)), math.cos(math.rad(leave))
	local down = k.box("ParkourDown", Vector3.new(3.4, 0.6, 3.4), dx * 7.4, p.top + 1.3, dz * 7.4, rgb(210, 235, 255), Enum.Material.SmoothPlastic, true)
	trigger(down, "parkourDown", "parkourDown", 2.6)
	local downSign = k.box("DownSign", Vector3.new(3.6, 1.2, 0.2), dx * 9.6, p.top + 3.6, dz * 9.6, white)
	downSign.CFrame = k.at(dx * 9.6, p.top + 3.6, dz * 9.6) * CFrame.lookAt(Vector3.zero, Vector3.new(-dx, 0, -dz))
	headerSign(downSign, "Bajar ⬇", rgb(96, 158, 226), Enum.NormalId.Front)
	headerSign(downSign, "Bajar ⬇", rgb(96, 158, 226), Enum.NormalId.Back)

	-- La salida: arco con letrero y cartel del premio.
	local sz = 22
	for _, side in ipairs({ -1, 1 }) do
		k.box("ArchPost", Vector3.new(1.4, 9, 1.4), side * 6, 4.5, sz, PARKOUR_TINTS[side < 0 and 1 or 5], Enum.Material.SmoothPlastic, true)
		k.ball("ArchBall", 2, side * 6, 9.6, sz, PARKOUR_TINTS[3])
	end
	local header = k.box("ParkourHeader", Vector3.new(14, 2.6, 0.8), 0, 8.4, sz, white, Enum.Material.SmoothPlastic, true)
	headerSign(header, "TORRE DEL RITMO", rgb(144, 118, 224), Enum.NormalId.Back)
	headerSign(header, "TORRE DEL RITMO", rgb(144, 118, 224), Enum.NormalId.Front)
	local board = k.box("ParkourBoard", Vector3.new(6, 3.2, 0.4), 9.5, 2.6, sz + 1, rgb(255, 243, 198), Enum.Material.SmoothPlastic, true)
	headerSign(board, "Llega a la cima: ♪ notas", rgb(106, 72, 6), Enum.NormalId.Back)
	k.box("BoardPost", Vector3.new(0.4, 1.4, 0.4), 9.5, 0.7, sz + 1, rgb(150, 150, 170))
	local start = k.box("ParkourStart", Vector3.new(8, 0.3, 4), 0, 0.15, sz, rgb(255, 255, 255), Enum.Material.SmoothPlastic, true)
	trigger(start, "parkourStart", "parkourStart", 4)
	-- Flores al pie, como en todo el parque.
	local rng = Random.new(77)
	for _, at in ipairs({ { -13, 22 }, { 14, 20 }, { -20, 4 }, { 20, -6 } }) do
		meadow(group, k.at(at[1], 0, at[2]).Position, rng)
	end

	-- El sendero desde el pueblo hasta la salida.
	local a = Lobby.at(p.pathFrom[1], p.pathFrom[2])
	local b = k.at(0, 0, sz + 2).Position
	gravelPath(group, a, b, 4.5)
end

--[[
	EL PABELLON DE LA ACADEMIA. Suelo crema con cenefa lila y escalon,
	pared del fondo blanca con franjas pastel y la PIZARRA (AcademyBoard:
	el cliente le pone la leccion), cuatro columnas de colores, techo cielo
	con su frontis "ACADEMIA DEL EDITOR", la mesa del profe con su
	portatil, tres filas de pupitres mirando a la pizarra, jardineras y
	banderines. El profe va en TutorSpot (mira hacia la plaza) y la pizarra
	queda a su derecha, para que la senale.
]]
-- El sendero de la cabaña de los donadores (la cabaña la pone el servidor).
local function donorPath(model)
	if Lobby.DONORS.pathFrom then
		local front = (Lobby.donorFrame() * CFrame.new(0, 0, -19)).Position
		local from = Lobby.at(Lobby.DONORS.pathFrom[1], Lobby.DONORS.pathFrom[2])
		gravelPath(model, from, front, 4.5)
	end
	-- y el del Escenario, que quedó detrás de la cabaña
	local pts = Lobby.STAGE_PATH or {}
	for i = 1, #pts - 1 do
		gravelPath(model, Lobby.at(pts[i][1], pts[i][2]), Lobby.at(pts[i + 1][1], pts[i + 1][2]), 4.5)
	end
end

local function academy(model)
	local a = Lobby.ACADEMY
	local group = Instance.new("Model")
	group.Name = "Academy"
	group.Parent = model
	local center = Lobby.at(a.at[1], a.at[2], GRASS_TOP)
	local toward = ((Lobby.ORIGIN - center) * Vector3.new(1, 0, 1)).Unit
	local k = kit(group, center, toward)
	--[[
		(04/11/2026, el lobby a fondo) Una ESCUELA DE PUEBLO: suelo de
		tablones, escalón y basas de piedra, pared de ladrillo con zócalo de
		nogal, columnas de piedra con latón, tejado a dos aguas de pizarra con
		su campanario y la campana de latón, letrero de nogal, pupitres y
		taburetes de madera (antes crema, lila y franjas pastel).
	]]
	local cream = rgb(242, 236, 224)
	local white = rgb(242, 236, 224)
	local lilac = rgb(118, 112, 104)
	local wood = rgb(176, 122, 69)
	local walnut, walnutD = rgb(107, 68, 41), rgb(74, 46, 28)
	local brass, slate, brick = rgb(217, 164, 65), rgb(58, 54, 62), rgb(150, 82, 64)
	local rng = Random.new(404)

	-- Suelo, cenefa y escalon.
	k.box("AcademyFloor", Vector3.new(30, 1, 24), 0, 0.5, 0, walnut, Enum.Material.WoodPlanks, true)
	k.box("AcademyTrim", Vector3.new(31, 0.8, 25), 0, 0.4, 0, lilac, Enum.Material.Cobblestone, true)
	k.box("AcademyStep", Vector3.new(12, 0.5, 2.4), 0, 0.25, 13.6, lilac, Enum.Material.Cobblestone, true)

	-- La pared del fondo, de ladrillo con zócalo de nogal.
	k.box("AcademyWall", Vector3.new(30, 12, 1), 0, 7, -11.5, brick, Enum.Material.Brick, true)
	k.box("WallWainscot", Vector3.new(30.2, 2.4, 1.2), 0, 2.2, -11.4, walnut, Enum.Material.WoodPlanks)
	k.box("WallWainscotTrim", Vector3.new(30.3, 0.3, 1.3), 0, 3.45, -11.4, brass, Enum.Material.Metal)
	-- La pizarra: marco de nogal y la cara clara (el cliente pinta en ella).
	k.box("BoardFrame", Vector3.new(17, 9.4, 0.5), -4, 7.4, -10.8, walnutD, Enum.Material.WoodPlanks, true)
	local board = k.box("AcademyBoard", Vector3.new(16, 8.4, 0.3), -4, 7.4, -10.5, white, Enum.Material.SmoothPlastic, true)
	board:SetAttribute("Board", true)
	k.box("BoardLedge", Vector3.new(16, 0.3, 0.8), -4, 3.05, -10.3, walnutD, Enum.Material.WoodPlanks)
	for i, c in ipairs({ rgb(255, 120, 150), rgb(120, 190, 255), rgb(130, 220, 160) }) do
		k.box("Chalk", Vector3.new(0.8, 0.2, 0.2), -9 + i * 1.2, 3.3, -10.2, c)
	end

	-- Columnas de piedra con latón y el tejado de pizarra con su frontis.
	local tints = { wood, rgb(150, 100, 56), wood, rgb(150, 100, 56) }
	for _, at in ipairs({ { -14, -10.5 }, { 14, -10.5 }, { -14, 11 }, { 14, 11 } }) do
		k.box("ColumnBase", Vector3.new(2.6, 1, 2.6), at[1], 1.5, at[2], lilac, Enum.Material.Cobblestone, true)
		k.box("Column", Vector3.new(1.8, 11, 1.8), at[1], 7.5, at[2], rgb(136, 128, 120), Enum.Material.Slate, true)
		k.box("ColumnCap", Vector3.new(2.4, 0.5, 2.4), at[1], 13.2, at[2], brass, Enum.Material.Metal)
	end
	k.box("AcademyCeiling", Vector3.new(32, 0.8, 26), 0, 13.6, 0, walnutD, Enum.Material.WoodPlanks, true)
	-- tejado a dos aguas (la cumbrera a lo ancho)
	local RUN, RISE = 14, 6
	local ang = math.atan(RISE / RUN)
	for _, side in ipairs({ -1, 1 }) do
		local len = (RUN + 1.5) / math.cos(ang)
		local roof = k.box("AcademyRoof", Vector3.new(33, 1, len), 0, 0, 0, slate, Enum.Material.Slate, true)
		roof.CFrame = k.at(0, 14 + RISE - (RUN + 1.5) / 2 * math.tan(ang) + 0.5, side * (RUN + 1.5) / 2) * CFrame.Angles(side * ang, 0, 0)
	end
	k.box("RoofRidge", Vector3.new(33.4, 1, 1.4), 0, 14 + RISE + 0.6, 0, walnutD, Enum.Material.WoodPlanks)
	-- los hastiales de los lados, en escalones
	for _, x in ipairs({ -15.6, 15.6 }) do
		for s = 0, 5 do
			local w = 26 * (1 - (s + 0.5) / 6)
			k.box("AcademyGable", Vector3.new(0.8, 1, w), x, 14.5 + s, 0, s % 2 == 0 and wood or rgb(150, 100, 56), Enum.Material.WoodPlanks)
		end
	end
	-- el campanario sobre la cumbrera, con su campana de latón
	k.box("BellTowerBase", Vector3.new(4, 1, 4), 0, 21.1, 0, walnutD, Enum.Material.WoodPlanks)
	for _, cx in ipairs({ -1.6, 1.6 }) do
		for _, cz in ipairs({ -1.6, 1.6 }) do
			k.box("BellTowerPost", Vector3.new(0.5, 4, 0.5), cx, 23.6, cz, walnut, Enum.Material.WoodPlanks)
		end
	end
	k.box("BellTowerRoof", Vector3.new(4.8, 0.8, 4.8), 0, 26, 0, slate, Enum.Material.Slate)
	k.box("BellTowerRoof", Vector3.new(3.2, 0.8, 3.2), 0, 26.8, 0, slate, Enum.Material.Slate)
	k.box("BellTowerTip", Vector3.new(0.6, 1.4, 0.6), 0, 27.9, 0, brass, Enum.Material.Metal)
	k.box("Bell", Vector3.new(1.4, 0.6, 1.4), 0, 24.6, 0, brass, Enum.Material.Metal)
	k.box("Bell", Vector3.new(2, 1.2, 2), 0, 23.7, 0, brass, Enum.Material.Metal)
	k.box("BellLip", Vector3.new(2.4, 0.3, 2.4), 0, 23, 0, brass, Enum.Material.Metal)
	local front = k.box("AcademyHeader", Vector3.new(22, 2.6, 1), 0, 11.5, 12.4, walnutD, Enum.Material.WoodPlanks, true)
	headerSign(front, "ACADEMIA DEL EDITOR", cream, Enum.NormalId.Back)
	k.box("HeaderTrim", Vector3.new(22.6, 0.3, 1.1), 0, 10.05, 12.4, brass, Enum.Material.Metal)
	k.box("HeaderTrim", Vector3.new(22.6, 0.3, 1.1), 0, 12.95, 12.4, brass, Enum.Material.Metal)

	-- La mesa del profe con su portatil, junto a la pizarra.
	k.box("TeacherDesk", Vector3.new(5, 2.4, 2.4), 9.5, 2.2, -7, wood, Enum.Material.WoodPlanks, true)
	k.box("LaptopBase", Vector3.new(1.8, 0.12, 1.2), 9.5, 3.46, -7, rgb(80, 84, 104))
	local lid = k.box("LaptopLid", Vector3.new(1.8, 1.2, 0.1), 9.5, 4.05, -7.55, rgb(80, 84, 104))
	lid.CFrame = k.at(9.5, 4.05, -7.6) * CFrame.Angles(math.rad(-12), 0, 0)
	local glow = k.box("LaptopScreen", Vector3.new(1.6, 1, 0.05), 9.5, 4.05, -7.5, rgb(170, 220, 255), Enum.Material.Neon)
	glow.CFrame = lid.CFrame * CFrame.new(0, 0, 0.06)
	k.ball("Apple", 0.7, 7.8, 3.75, -7, rgb(255, 96, 110))

	-- Pupitres: tres filas mirando a la pizarra.
	for row = 0, 2 do
		for col = -2, 1 do
			local x, z = -4 + col * 4 + 2, -3 + row * 4.5
			k.box("Desk", Vector3.new(3, 0.3, 1.6), x, 2.4, z, wood, Enum.Material.WoodPlanks, true)
			k.box("DeskLeg", Vector3.new(2.6, 1.3, 1.2), x, 1.65, z, tints[(row + col + 4) % 4 + 1], Enum.Material.WoodPlanks)
			k.box("Stool", Vector3.new(1.4, 1.4, 1.4), x, 1.7, z + 1.8, walnutD, Enum.Material.WoodPlanks, true)
		end
	end

	-- Donde se pone el profe (el cliente usa Lobby.tutorSpot(); el ancla
	-- queda para verlo en Studio).
	local spot = anchor(group, "TutorSpot", Vector3.zero)
	spot.CFrame = Lobby.tutorSpot()

	-- Jardineras y banderines.
	planter(k, -17.5, 8, 3, 6, rng)
	planter(k, 17.5, 8, 3, 6, rng)
	stringLights(group, k.at(-14, 12, 11.6).Position, k.at(14, 12, 11.6).Position, 1.4)
	meadow(group, k.at(-20, 0, 14).Position, rng)
	meadow(group, k.at(20, 0, 15).Position, rng)

	-- (29/11/2026) sin sendero: la Academia baja entera a la Caverna
end

--[[
	(18/11/2026) LA GALERÍA DE JUEGOS, construida (ver Lobby.GALERIA y
	Lobby.GALERIA_TABLES). Arriba, una caseta de piedra y nogal con su
	letrero y una barandilla alrededor del hueco; dentro, la escalera de dos
	tramos (el primero baja hacia el fondo, el segundo vuelve hacia la
	plaza) con faroles; abajo, la sala: suelo de tablones, paredes de
	ladrillo con zócalo de madera, vigas, columnas de piedra, alfombras, una
	lámpara sobre cada mesa y el letrero del fondo. Las mesas se arman como
	las del club, con el tablero de su juego (casillas, líneas, hexágonos,
	hoyos, escaleras y serpientes, según JuegosMesa).
]]
local function galeriaMesa(group, hk, t)
	local wood, darkWood, ink = rgb(176, 122, 69), rgb(107, 68, 41), rgb(74, 46, 28)
	local brass, cream = rgb(217, 164, 65), rgb(242, 234, 216)
	local d = JM.DEFS[t.game]
	local tg = Instance.new("Model")
	tg.Name = "Table_" .. t.id
	tg.Parent = group
	local tk = kit(tg, hk.at(t.x, 0, t.z).Position, hk.frame.LookVector * -1)
	local H = Lobby.TABLE_HEIGHT
	tk.cyl("TableFoot", 0.4, 4, 0, 1, 0, darkWood, Enum.Material.WoodPlanks, true)
	tk.box("TableLeg", Vector3.new(1.2, H - 1, 1.2), 0, 0.8 + (H - 1) / 2, 0, darkWood, Enum.Material.WoodPlanks, true)
	tk.box("TableTop", Vector3.new(11, 0.5, 10), 0, H - 0.05 + 0.8, 0, wood, Enum.Material.WoodPlanks, true)
	local top = H + 0.8 + 0.2
	local cell = d.celda
	local tb = d.tablero
	local function col(c3)
		return c3 and rgb(c3[1], c3[2], c3[3]) or nil
	end
	local fondo, ca, cb = col(tb.fondo), col(tb.a), col(tb.b)
	local ce = col(tb.e) or rgb(168, 128, 60)
	-- lo que mide el tablero (el Hex, con su corrimiento)
	local w = (d.cols + (d.hex and (d.rows - 1) / 2 or 0)) * cell
	local h = d.rows * cell
	tk.box("BoardEdge", Vector3.new(w + 0.7, 0.2, h + 0.7), 0, top - 0.02, 0, fondo, Enum.Material.Wood)
	tk.box("BoardBrass", Vector3.new(w + 0.3, 0.12, h + 0.3), 0, top + 0.05, 0, brass, Enum.Material.Metal)
	local function at(r, c)
		return Lobby.cellOffset(t.game, r, c)
	end
	local Y = top + 0.1
	if tb.lineas then
		-- tablero de LÍNEAS (go, cinco en línea, zorro, alquerque): las
		-- piedras van en los cruces
		tk.box("BoardFace", Vector3.new(w - 0.05, 0.06, h - 0.05), 0, Y, 0, ca, Enum.Material.Wood)
		local function seg(r1, c1, r2, c2)
			local x1, z1 = at(r1, c1)
			local x2, z2 = at(r2, c2)
			local a, b = Vector3.new(x1, 0, z1), Vector3.new(x2, 0, z2)
			local len = (b - a).Magnitude
			local mid = (a + b) / 2
			local p = tk.box("Line", Vector3.new(0.07, 0.03, len + 0.07), mid.X, Y + 0.045, mid.Z, ink)
			p.CFrame = tk.frame * CFrame.lookAt(Vector3.new(mid.X, Y + 0.045, mid.Z), Vector3.new(b.X, Y + 0.045, b.Z))
		end
		-- tablero entero y sin diagonales (go, cinco en línea): una línea
		-- por fila y por columna, de lado a lado (muchas menos piezas)
		local entero = not d.valida and not tb.diagonales
		if entero then
			for r = 1, d.rows do
				seg(r, 1, r, d.cols)
			end
			for c = 1, d.cols do
				seg(1, c, d.rows, c)
			end
		end
		for r = 1, entero and 0 or d.rows do
			for c = 1, d.cols do
				if JM.valida(d, r, c) then
					local dirs = { { 0, 1 }, { 1, 0 } }
					if tb.diagonales and (r + c) % 2 == 0 then
						table.insert(dirs, { 1, 1 })
						table.insert(dirs, { 1, -1 })
					end
					for _, dd in ipairs(dirs) do
						local r2, c2 = r + dd[1], c + dd[2]
						if JM.valida(d, r2, c2) then
							seg(r, c, r2, c2)
						end
					end
				end
			end
		end
	else
		for r = 1, d.rows do
			for c = 1, d.cols do
				local kind = JM.casilla(t.game, r, c)
				if kind then
					local x, z = at(r, c)
					local color = kind == "b" and (cb or ca) or kind == "e" and ce or ca
					if d.hex or d.ficha == "semillas" then
						-- casillas redondas: el Hex y los hoyos del mancala
						tk.cyl("Square", 0.06, cell * 0.92, x, Y, z, color, Enum.Material.Wood)
					else
						tk.box("Square", Vector3.new(cell * 0.94, 0.06, cell * 0.94), x, Y, z, color, Enum.Material.Wood)
					end
				end
			end
		end
		-- (18/11/2026) el Hex: el borde de cada jugador, de su color (rojas
		-- unen arriba y abajo; azules, los lados), en el canto de latón
		if d.hex then
			local rojo = rgb(d.colores[1][1], d.colores[1][2], d.colores[1][3])
			local azul = rgb(d.colores[2][1], d.colores[2][2], d.colores[2][3])
			for c = 1, d.cols do
				for _, r in ipairs({ 0.36, d.rows + 0.64 }) do
					local x, z = at(r, c)
					tk.box("HexBorde", Vector3.new(cell * 0.8, 0.07, cell * 0.16), x, Y + 0.03, z, rojo, Enum.Material.SmoothPlastic)
				end
			end
			for r = 1, d.rows do
				for _, c in ipairs({ 0.36, d.cols + 0.64 }) do
					local x, z = at(r, c)
					tk.box("HexBorde", Vector3.new(cell * 0.16, 0.07, cell * 0.8), x, Y + 0.03, z, azul, Enum.Material.SmoothPlastic)
				end
			end
		end
		-- el tres en raya gigante: los nueve tableros pequeños, separados
		if tb.separa then
			local n = tb.separa
			for k2 = 1, math.floor(d.rows / n) - 1 do
				local edge = k2 * n + 0.5
				local x1 = ((d.cols + 1) / 2 - edge) * cell
				local z1 = (edge - (d.rows + 1) / 2) * cell
				tk.box("Separa", Vector3.new(0.16, 0.08, h), x1, Y + 0.05, 0, brass, Enum.Material.Metal)
				tk.box("Separa", Vector3.new(w, 0.08, 0.16), 0, Y + 0.05, z1, brass, Enum.Material.Metal)
			end
		end
		-- serpientes y escaleras, dibujadas en su tablero
		if t.game == "serpientes" then
			local S = JM.DEFS.serpientes
			local function pos(n)
				local r, c = JM.casillaDe(n)
				local x, z = at(r, c)
				return Vector3.new(x, Y + 0.08, z)
			end
			for a, b in pairs(S.ESCALERAS) do
				local p1, p2 = pos(a), pos(b)
				local dir = (p2 - p1).Unit
				local side = Vector3.yAxis:Cross(dir).Unit * 0.18
				for _, sg in ipairs({ -1, 1 }) do
					local q1, q2 = p1 + side * sg, p2 + side * sg
					local rail = tk.box("Escalera", Vector3.new(0.06, 0.05, (q2 - q1).Magnitude), 0, 0, 0, rgb(150, 104, 60), Enum.Material.Wood)
					rail.CFrame = tk.frame * CFrame.lookAt((q1 + q2) / 2, q2)
				end
				local n = math.floor((p2 - p1).Magnitude / 0.35)
				for i = 1, n - 1 do
					local m = p1 + (p2 - p1) * (i / n)
					local rung = tk.box("Peldano", Vector3.new(0.4, 0.04, 0.05), 0, 0, 0, rgb(170, 122, 72), Enum.Material.Wood)
					rung.CFrame = tk.frame * CFrame.lookAt(m, m + side)
					rung.Size = Vector3.new(0.05, 0.04, 0.4)
				end
			end
			for a, b in pairs(S.SERPIENTES) do
				local p1, p2 = pos(a), pos(b)
				local tramos = 6
				local prev = p1
				local side = Vector3.yAxis:Cross((p2 - p1).Unit)
				for i = 1, tramos do
					local f = i / tramos
					local q = p1:Lerp(p2, f) + side * math.sin(f * math.pi * 2) * 0.22
					local body = tk.box("Serpiente", Vector3.new(0.16, 0.08, (q - prev).Magnitude + 0.08), 0, 0, 0, rgb(70, 126, 66), Enum.Material.SmoothPlastic)
					body.CFrame = tk.frame * CFrame.lookAt((q + prev) / 2, q)
					prev = q
				end
				local head = tk.box("SerpienteCabeza", Vector3.new(0.28, 0.12, 0.28), 0, 0, 0, rgb(56, 104, 54), Enum.Material.SmoothPlastic)
				head.CFrame = tk.frame * CFrame.new(p1)
			end
		end
	end
	-- el nombre del juego, grabado en las dos puntas de la mesa
	local plaque = tk.box("TablePlaque", Vector3.new(0.25, 1.1, 4.4), 5.2, top + 0.55, 0, ink, Enum.Material.WoodPlanks)
	headerSign(plaque, string.upper(d.name), cream, Enum.NormalId.Right)
	headerSign(plaque, string.upper(d.name), cream, Enum.NormalId.Left)
	-- las dos sillas, mirando a la mesa (como en el club). (19/11/2026, el
	-- dueño: "un poco simples") sillas de nogal con patas torneadas, respaldo
	-- tapizado con remate de latón, brazos y el cojín del color de cada lado
	for side = 1, 2 do
		local z = side == 1 and -6.1 or 6.1
		local seatPos = tk.at(0, 2.6, z).Position
		local tableAt = tk.at(0, 2.6, 0).Position
		local seat = Instance.new("Seat")
		seat.Name = "BoardSeat"
		seat.Anchored = true
		seat.Size = Vector3.new(3.2, 0.5, 2.6)
		seat.Color = side == 1 and rgb(122, 40, 52) or rgb(40, 66, 104)
		seat.Material = Enum.Material.Fabric
		seat.TopSurface = Enum.SurfaceType.Smooth
		seat.CFrame = CFrame.lookAt(seatPos, tableAt)
		seat:SetAttribute("Table", t.id)
		seat:SetAttribute("Side", side)
		seat.Parent = tg
		local cojin = seat.Color
		for _, p in ipairs({
			-- el bastidor y las cuatro patas (hasta el suelo, a 1,8 bajo el cojín)
			{ "SeatFrame", Vector3.new(3.5, 0.35, 2.9), CFrame.new(0, -0.42, 0) },
			{ "SeatLeg", Vector3.new(0.34, 1.25, 0.34), CFrame.new(-1.5, -1.18, -1.2) },
			{ "SeatLeg", Vector3.new(0.34, 1.25, 0.34), CFrame.new(1.5, -1.18, -1.2) },
			{ "SeatLeg", Vector3.new(0.34, 1.25, 0.34), CFrame.new(-1.5, -1.18, 1.2) },
			{ "SeatLeg", Vector3.new(0.34, 1.25, 0.34), CFrame.new(1.5, -1.18, 1.2) },
			-- el respaldo: dos postes, el panel tapizado y el copete
			{ "SeatPost", Vector3.new(0.36, 3.6, 0.36), CFrame.new(-1.5, 1.2, 1.25) },
			{ "SeatPost", Vector3.new(0.36, 3.6, 0.36), CFrame.new(1.5, 1.2, 1.25) },
			{ "SeatBack", Vector3.new(2.7, 2.3, 0.3), CFrame.new(0, 1.35, 1.25), cojin, Enum.Material.Fabric },
			{ "SeatCrest", Vector3.new(3.5, 0.5, 0.46), CFrame.new(0, 2.85, 1.25) },
			-- los brazos
			{ "SeatArm", Vector3.new(0.34, 0.26, 2.7), CFrame.new(-1.62, 0.95, 0) },
			{ "SeatArm", Vector3.new(0.34, 0.26, 2.7), CFrame.new(1.62, 0.95, 0) },
			{ "SeatArmPost", Vector3.new(0.26, 1.1, 0.26), CFrame.new(-1.6, 0.35, -1.15) },
			{ "SeatArmPost", Vector3.new(0.26, 1.1, 0.26), CFrame.new(1.6, 0.35, -1.15) },
		}) do
			local part = Instance.new("Part")
			part.Name = p[1]
			part.Anchored = true
			part.Size = p[2]
			part.Color = p[4] or darkWood
			part.Material = p[5] or Enum.Material.WoodPlanks
			part.TopSurface = Enum.SurfaceType.Smooth
			part.BottomSurface = Enum.SurfaceType.Smooth
			part.CFrame = seat.CFrame * p[3]
			part.Parent = tg
		end
		-- remates de latón en los postes del respaldo
		for _, sx in ipairs({ -1, 1 }) do
			local remate = Instance.new("Part")
			remate.Name = "SeatFinial"
			remate.Shape = Enum.PartType.Ball
			remate.Anchored = true
			remate.Size = Vector3.new(0.55, 0.55, 0.55)
			remate.Color = brass
			remate.Material = Enum.Material.Metal
			remate.CFrame = seat.CFrame * CFrame.new(sx * 1.5, 3.25, 1.25)
			remate.Parent = tg
		end
	end
	-- la lámpara de la mesa: un aro de latón colgado con su bombilla
	local lampY = (Lobby.GALERIA.ceil - Lobby.GALERIA.floor) - 3.4 + 0.8
	tk.box("LampRod", Vector3.new(0.15, 3, 0.15), 0, lampY + 1.9, 0, ink)
	tk.cyl("LampRing", 0.25, 3.4, 0, lampY, 0, brass, Enum.Material.Metal)
	local bulb = tk.ball("LampBulb", 1, 0, lampY - 0.3, 0, rgb(255, 222, 160), Enum.Material.Neon)
	local light = Instance.new("PointLight")
	light.Color = rgb(255, 214, 150)
	light.Range = 22
	light.Brightness = 1.3
	light.Shadows = false
	light.Parent = bulb
end

local function galeria(model)
	local G = Lobby.GALERIA
	local group = Instance.new("Model")
	group.Name = "Galeria"
	group.Parent = model
	local gf = gameFrame("galeria")
	local k = kit(group, gf.Position, -gf.LookVector)
	local stone, stoneD, wood, walnut, brass, cream = rgb(150, 142, 130), rgb(104, 98, 92), rgb(176, 122, 69), rgb(107, 68, 41), rgb(217, 164, 65), rgb(242, 234, 216)
	local brick = rgb(132, 96, 78)
	local D = G.floor - gf.Position.Y -- el suelo de la sala (relativo)
	local C = G.ceil - gf.Position.Y -- su techo
	local RUN = 1.58
	--------------------------------------------------------------
	-- LA ESCALERA: tramo A (x -4) baja hacia el fondo; descansillo;
	-- tramo B (x +4) vuelve hacia la plaza hasta el suelo de la sala.
	--------------------------------------------------------------
	local Z0 = 6
	for i = 1, 19 do
		k.box("StepA", Vector3.new(7, 1.2, RUN + 0.02), -4, -i - 0.6 + 1, Z0 - (i - 0.5) * RUN, stone, Enum.Material.Slate, true)
	end
	local zLand = Z0 - 19 * RUN -- -24
	k.box("Landing", Vector3.new(16.4, 1.2, 9), 0, -20 - 0.6 + 1, zLand - 4.5, stone, Enum.Material.Slate, true)
	local nB = 18
	local dropB = (-19 - D) / nB
	for j = 1, nB do
		local yTop = -19 - j * dropB
		k.box("StepB", Vector3.new(7, 1.2, RUN + 0.02), 4, yTop - 0.6, zLand + (j - 0.5) * RUN, stone, Enum.Material.Slate, true)
	end
	-- las paredes del hueco de la escalera (y el muro entre los dos tramos)
	local zBack = zLand - 9.6
	local hTop = 1.4
	local function muro(name, size, x, y, z, color, mat)
		return k.box(name, size, x, y, z, color or stoneD, mat or Enum.Material.Cobblestone, true)
	end
	for _, sx in ipairs({ -1, 1 }) do
		muro("StairWall", Vector3.new(1.2, hTop - D, G.hallZ0 - zBack), sx * 8.8, (hTop + D) / 2, (G.hallZ0 + zBack) / 2)
		muro("StairWallTop", Vector3.new(1.2, hTop - C, Z0 + 0.6 - G.hallZ0), sx * 8.8, (hTop + C) / 2, (Z0 + 0.6 + G.hallZ0) / 2)
	end
	muro("StairBack", Vector3.new(18.8, hTop - D, 1.2), 0, (hTop + D) / 2, zBack - 0.6)
	muro("StairDivider", Vector3.new(0.8, hTop - D, G.hallZ0 - zLand), 0, (hTop + D) / 2, (G.hallZ0 + zLand) / 2)
	muro("StairDividerTop", Vector3.new(0.8, hTop - C, Z0 + 0.6 - G.hallZ0), 0, (hTop + C) / 2, (Z0 + 0.6 + G.hallZ0) / 2)
	-- el frente bajo tierra (cierra el hueco por encima de la sala)
	muro("StairFront", Vector3.new(18.8, -0.4 - C, 1.2), 0, (-0.4 + C) / 2, Z0 + 1.2)
	-- faroles de pared bajando
	for _, p in ipairs({ { -7.9, -4, 0 }, { -7.9, -12, -12 }, { 7.9, -24, -16 }, { 7.9, -32, -4 }, { 0, -19, zLand - 9 } }) do
		local lamp = k.box("StairLamp", Vector3.new(0.6, 0.9, 0.6), p[1], p[2], p[3], rgb(255, 214, 150), Enum.Material.Neon)
		local pl = Instance.new("PointLight")
		pl.Color = rgb(255, 210, 150)
		pl.Range = 16
		pl.Brightness = 1
		pl.Parent = lamp
		k.box("StairLampCap", Vector3.new(0.9, 0.2, 0.9), p[1], p[2] + 0.55, p[3], brass, Enum.Material.Metal)
	end
	--------------------------------------------------------------
	-- LA CASETA de la superficie: bordillo, barandilla (abierta solo en
	-- la boca del tramo A), pilares, tejado y el letrero hacia la plaza.
	--------------------------------------------------------------
	local zF, zB2 = Z0 + 1.8, zBack - 1.2
	local midZ = (zF + zB2) / 2
	local lenZ = zF - zB2
	for _, sx in ipairs({ -1, 1 }) do
		k.box("Curb", Vector3.new(1.6, 0.8, lenZ), sx * 9.6, 0.15, midZ, stone, Enum.Material.Slate, true)
		k.box("Rail", Vector3.new(0.35, 0.35, lenZ), sx * 9.6, 3.3, midZ, walnut, Enum.Material.WoodPlanks, true)
		for z = zB2, zF, 6 do
			k.box("RailPost", Vector3.new(0.5, 3, 0.5), sx * 9.6, 1.9, z, walnut, Enum.Material.WoodPlanks, true)
		end
	end
	k.box("Curb", Vector3.new(20.8, 0.8, 1.6), 0, 0.15, zB2, stone, Enum.Material.Slate, true)
	k.box("Rail", Vector3.new(20.8, 0.35, 0.35), 0, 3.3, zB2, walnut, Enum.Material.WoodPlanks, true)
	-- delante: barandilla solo sobre el tramo B (la boca es el tramo A)
	k.box("Curb", Vector3.new(9.6, 0.8, 1.6), 4.8, 0.15, zF, stone, Enum.Material.Slate, true)
	k.box("Rail", Vector3.new(9.6, 0.35, 0.35), 4.8, 3.3, zF, walnut, Enum.Material.WoodPlanks, true)
	-- pilares y tejado a dos aguas
	local pillarH = 11
	for _, sx in ipairs({ -1, 1 }) do
		for _, z in ipairs({ zF, midZ, zB2 }) do
			k.box("Pillar", Vector3.new(1.6, pillarH, 1.6), sx * 10.6, pillarH / 2, z, stone, Enum.Material.Slate, true)
			k.box("PillarCap", Vector3.new(2.1, 0.5, 2.1), sx * 10.6, pillarH + 0.25, z, brass, Enum.Material.Metal)
		end
		local roof = k.box("Roof", Vector3.new(13.2, 0.6, lenZ + 4), sx * 5.6, pillarH + 2.4, midZ, walnut, Enum.Material.WoodPlanks, true)
		roof.CFrame = k.at(sx * 5.6, pillarH + 2.4, midZ) * CFrame.Angles(0, 0, sx * -math.rad(26))
	end
	k.box("RoofRidge", Vector3.new(0.8, 0.8, lenZ + 4.4), 0, pillarH + 5.3, midZ, brass, Enum.Material.Metal)
	for _, z in ipairs({ zF, zB2 }) do
		k.box("Beam", Vector3.new(22.6, 0.9, 0.9), 0, pillarH + 0.9, z, walnut, Enum.Material.WoodPlanks, true)
	end
	local sign = k.box("GaleriaSign", Vector3.new(15, 2.6, 0.5), 0, pillarH - 1.6, zF + 0.4, walnut, Enum.Material.WoodPlanks)
	headerSign(sign, "GALERÍA DE JUEGOS", cream, Enum.NormalId.Back)
	k.box("GaleriaSignTrim", Vector3.new(15.4, 0.25, 0.6), 0, pillarH - 0.2, zF + 0.4, brass, Enum.Material.Metal)
	streetLamp(group, k.at(-12.5, 0, zF + 2.5).Position)
	streetLamp(group, k.at(12.5, 0, zF + 2.5).Position)
	--------------------------------------------------------------
	-- LA SALA
	--------------------------------------------------------------
	local hz0, hd, hw = G.hallZ0, G.hallD, G.hallW
	local hzc = hz0 + hd / 2
	k.box("HallFloor", Vector3.new(hw, 1, hd), 0, D - 0.5, hzc, rgb(150, 104, 64), Enum.Material.WoodPlanks, true)
	k.box("HallCeiling", Vector3.new(hw + 2.4, 1, hd + 2.4), 0, C + 0.5, hzc, rgb(66, 44, 30), Enum.Material.WoodPlanks, true)
	local hh = C - D
	-- (19/11/2026, el dueño: el ladrillo "hace un contraste negativo con los
	-- cuadros") paredes de estuco liso verde salvia oscuro, como en una sala
	-- de museo, con zócalo alto de nogal y una moldura de latón encima
	local estuco = rgb(70, 88, 76)
	local function zocalo(size, x, z)
		k.box("Wainscot", Vector3.new(size.X, 4.6, size.Z), x, D + 2.3, z, walnut, Enum.Material.WoodPlanks)
		k.box("WainscotRail", Vector3.new(size.X + (size.X > 1 and 0 or 0.1), 0.3, size.Z + (size.Z > 1 and 0 or 0.1)), x, D + 4.75, z, brass, Enum.Material.Metal)
	end
	for _, sx in ipairs({ -1, 1 }) do
		k.box("HallWall", Vector3.new(1.2, hh, hd + 2.4), sx * (hw / 2 + 0.6), D + hh / 2, hzc, estuco, Enum.Material.Plaster, true)
		zocalo(Vector3.new(0.3, 0, hd), sx * (hw / 2 - 0.15), hzc)
	end
	local far = k.box("HallWall", Vector3.new(hw + 2.4, hh, 1.2), 0, D + hh / 2, hz0 + hd + 0.6, estuco, Enum.Material.Plaster, true)
	zocalo(Vector3.new(hw, 0, 0.3), 0, hz0 + hd - 0.15)
	-- atrás: de -hw/2 a -8.8 y de 8.8 a hw/2 entera; entre medias, cerrada
	-- bajo el tramo A y abierta donde llega el tramo B
	local sideW = hw / 2 - 8.8
	for _, sx in ipairs({ -1, 1 }) do
		k.box("HallWall", Vector3.new(sideW + 1.2, hh, 1.2), sx * (8.8 + sideW / 2), D + hh / 2, hz0 - 0.6, estuco, Enum.Material.Plaster, true)
		zocalo(Vector3.new(sideW, 0, 0.3), sx * (8.8 + sideW / 2), hz0 + 0.15)
	end
	k.box("HallWall", Vector3.new(8.8, hh, 1.2), -4.4, D + hh / 2, hz0 - 0.6, estuco, Enum.Material.Plaster, true)
	-- (19/11/2026) PILARES DE NOGAL: en las cuatro esquinas y a lo largo de
	-- las paredes largas, enmarcando cada cuadro (con su aplique de luz)
	local function pilar(x, z, ancho, fondo)
		k.box("Pilar", Vector3.new(ancho, hh, fondo), x, D + hh / 2, z, walnut, Enum.Material.WoodPlanks, true)
		k.box("PilarBase", Vector3.new(ancho + 0.5, 1.2, fondo + 0.5), x, D + 0.6, z, rgb(74, 48, 30), Enum.Material.WoodPlanks)
		k.box("PilarCapitel", Vector3.new(ancho + 0.6, 0.6, fondo + 0.6), x, C - 0.9, z, brass, Enum.Material.Metal)
	end
	for _, sx in ipairs({ -1, 1 }) do
		pilar(sx * (hw / 2 - 1.2), hz0 + 1.2, 2.4, 2.4)
		pilar(sx * (hw / 2 - 1.2), hz0 + hd - 1.2, 2.4, 2.4)
		for _, z in ipairs({ hz0 + 25, hz0 + 50, hz0 + 75 }) do
			pilar(sx * (hw / 2 - 0.5), z, 1.8, 1)
		end
	end
	for _, sx in ipairs({ -1, 1 }) do
		pilar(sx * 25, hz0 + hd - 0.5, 1.8, 1)
	end
	-- el letrero del fondo, mirando a la sala
	local back = k.box("GaleriaHallSign", Vector3.new(30, 4, 0.4), 0, D + hh - 5, hz0 + hd - 0.2, walnut, Enum.Material.WoodPlanks)
	headerSign(back, "GALERÍA DE JUEGOS", cream, Enum.NormalId.Front)
	k.box("GaleriaHallSignTrim", Vector3.new(30.6, 0.3, 0.6), 0, D + hh - 2.8, hz0 + hd - 0.3, brass, Enum.Material.Metal)
	-- vigas del techo y columnas de piedra
	for z = hz0 + 6, hz0 + hd - 4, 12 do
		k.box("Beam", Vector3.new(hw, 1.2, 1), 0, C - 0.6, z, walnut, Enum.Material.WoodPlanks)
	end
	for _, x in ipairs({ -36, -12, 12, 36 }) do
		for _, dz in ipairs({ -15, 15 }) do
			k.box("Column", Vector3.new(2, hh, 2), x, D + hh / 2, hzc + dz, stone, Enum.Material.Slate, true)
			k.box("ColumnBase", Vector3.new(2.8, 1, 2.8), x, D + 0.5, hzc + dz, stoneD, Enum.Material.Slate, true)
			k.box("ColumnCap", Vector3.new(2.6, 0.5, 2.6), x, C - 0.25, hzc + dz, brass, Enum.Material.Metal)
		end
	end
	-- alfombras por los pasillos entre filas
	for _, dz in ipairs({ -15, 15 }) do
		k.box("Rug", Vector3.new(hw - 10, 0.06, 4.2), 0, D + 0.03, hzc + dz, rgb(118, 36, 46), Enum.Material.Fabric)
		k.box("RugEdge", Vector3.new(hw - 9, 0.04, 4.8), 0, D + 0.01, hzc + dz, brass, Enum.Material.Fabric)
	end
	-- apliques en las paredes largas
	-- (19/11/2026) sobre los pilares de las paredes largas
	for _, z in ipairs({ hz0 + 25, hz0 + 50, hz0 + 75 }) do
		for _, sx in ipairs({ -1, 1 }) do
			local lamp = k.box("WallLamp", Vector3.new(0.6, 1, 0.6), sx * (hw / 2 - 1.3), D + 10, z, rgb(255, 214, 150), Enum.Material.Neon)
			local pl = Instance.new("PointLight")
			pl.Color = rgb(255, 206, 140)
			pl.Range = 18
			pl.Brightness = 0.9
			pl.Parent = lamp
		end
	end
	-- (19/11/2026) EL ARTE DE LA GALERÍA (galeria-arte-v5 de Grok): un cuadro
	-- al óleo por juego con su placa de latón (paredes largas entre los
	-- apliques y la del fondo), estandartes a los lados del letrero y de la
	-- escalera, y tres carteles en la pared de la entrada
	do
		local IM = require(script.Parent:WaitForChild("KitV4"):WaitForChild("IdsMesaV5"))
		local function lamina(name, img, w, h, x, y, z, eje, cara, invisible)
			local size = eje == "x" and Vector3.new(0.25, h, w) or Vector3.new(w, h, 0.25)
			local p = k.box(name, size, x, y, z, walnut, Enum.Material.WoodPlanks)
			if invisible then
				p.Transparency = 1
			end
			if img then
				local d = Instance.new("Decal")
				d.Texture = IM[img] or ""
				d.Face = cara
				d.Parent = p
			end
			return p
		end
		local CUADRO = {
			gomoku = "cuadro_cinco_en_linea", hex = "cuadro_hex", ultimate = "cuadro_tres_en_raya", go = "cuadro_go",
			mancala = "cuadro_mancala", nim = "cuadro_nim", zorro = "cuadro_zorro_ocas", hasami = "cuadro_hasami",
			avance = "cuadro_avance", clobber = "cuadro_clobber", konane = "cuadro_konane", alquerque = "cuadro_alquerque",
			tablut = "cuadro_tablut", ataxx = "cuadro_ataxx", serpientes = "cuadro_serpientes",
		}
		local sitios = {}
		-- entre los pilares (z 25, 50, 75) y las esquinas: un cuadro por hueco
		for _, sx in ipairs({ -1, 1 }) do
			for _, z in ipairs({ hz0 + 13, hz0 + 37.5, hz0 + 62.5, hz0 + 87 }) do
				table.insert(sitios, { x = sx * (hw / 2 - 0.18), z = z, eje = "x", cara = sx == 1 and Enum.NormalId.Left or Enum.NormalId.Right })
			end
		end
		for _, x in ipairs({ -54, -44, -34, 0, 34, 44, 54 }) do
			table.insert(sitios, { x = x, z = hz0 + hd - 0.18, eje = "z", cara = Enum.NormalId.Front })
		end
		for i, d in ipairs(JM.ORDEN) do
			local s = sitios[i]
			if s and CUADRO[d.id] then
				lamina("Cuadro_" .. d.id, CUADRO[d.id], 7, 7, s.x, D + 9.2, s.z, s.eje, s.cara)
				local placa = lamina("CuadroPlaca", nil, 4.6, 0.9, s.x, D + 5, s.z, s.eje, s.cara)
				placa.Color = brass
				placa.Material = Enum.Material.Metal
				headerSign(placa, d.name, rgb(42, 29, 21), s.cara)
			end
		end
		-- estandartes: a los lados del letrero del fondo y de la escalera
		for _, sx in ipairs({ -1, 1 }) do
			lamina("Estandarte", "estandarte_fondo", 3.5, 10.5, sx * 18.5, D + 11, hz0 + hd - 0.18, "z", Enum.NormalId.Front, true)
			lamina("Estandarte", "estandarte_entrada", 3.5, 10.5, sx * 12.5, D + 11, hz0 + 0.18, "z", Enum.NormalId.Back, true)
		end
		-- carteles en la pared de la entrada
		for _, c in ipairs({ { "cartel_automata", -26 }, { "cartel_trofeo", 26 }, { "cartel_dados", -42 } }) do
			lamina("Cartel", c[1], 4.5, 6, c[2], D + 9, hz0 + 0.18, "z", Enum.NormalId.Back, true)
		end
	end
	-- LAS MESAS (en el marco de la sala: Lobby.galeriaFrame)
	local hk = kit(group, Lobby.galeriaFrame().Position, -Lobby.galeriaFrame().LookVector)
	for _, t in ipairs(Lobby.GALERIA_TABLES) do
		galeriaMesa(group, hk, t)
	end
	-- el sendero desde el pueblo hasta la caseta
	gravelPath(model, Lobby.at(G.pathFrom[1], G.pathFrom[2]), k.at(-4, 0, zF + 6).Position, 4)
	return group
end

--[[
	Cavar el terreno donde baja la escalera (se llama al final de
	Lobby.build, después de rellenar el parque y la tierra bajo los suelos).
]]
function Lobby.carveGaleria()
	local t = workspace:FindFirstChildOfClass("Terrain")
	if not t then
		return
	end
	local gf = gameFrame("galeria")
	local Z0 = 6
	local zBack = Z0 - 19 * 1.58 - 9.6
	pcall(function()
		t:FillBlock(gf * CFrame.new(0, -9, (Z0 + 1.2 + zBack) / 2), Vector3.new(18.6, 22, Z0 + 1.2 - zBack + 1), Enum.Material.Air)
	end)
	-- (19/11/2026) y la sala entera: al agrandarla, el terreno del parque
	-- asomaba por debajo del techo (se veía tierra en vez de madera)
	-- Hasta encima de la losa del techo (el terreno va en celdas de 4 studs
	-- y una celda a medias asomaba por debajo), desde el centro de la sala
	-- (galeriaFrame, comprobado en Studio) y otra vez a los 3 s por si algo
	-- escribe terreno después de armar el parque.
	local G = Lobby.GALERIA
	local function vaciar()
		local hall = Lobby.galeriaFrame()
		local arriba = G.ceil + 1.6
		local cf = hall * CFrame.new(0, (G.floor + arriba) / 2 - hall.Position.Y, 0)
		pcall(function()
			t:FillBlock(cf, Vector3.new(G.hallW + 4, arriba - G.floor, G.hallD + 4), Enum.Material.Air)
			-- y una franja de 8 a la altura del techo (el bloque alto no
			-- limpiaba esa última celda; esta sí, comprobado en Studio)
			t:FillBlock(hall * CFrame.new(0, (G.ceil - 1) - hall.Position.Y, 0), Vector3.new(G.hallW + 4, 8, G.hallD + 4), Enum.Material.Air)
		end)
	end
	vaciar()
	task.delay(3, vaciar)
end

local function minigames(model)
	-- (19/11/2026) EL TAMBOR DEL COMPÁS (minijuego 1 de 5 del dueño): su zona,
	-- con el escenario, los tambores, las gradas y las anclas del juego
	do
		local group = Instance.new("Model")
		group.Name = "Game_tambor"
		group.Parent = model
		local CZ = require(script.Parent:WaitForChild("Minijuegos"):WaitForChild("Tambor"):WaitForChild("ConstruirZonaTambor"))
		CZ.construir(gameFrame("tambor"), group)
	end
	-- (19/11/2026) LA COMBA DE LOS GOLEMS (minijuego 2 de 5): la tarima, los
	-- pedestales de los golems, las gradas y las anclas; la cola y las rondas
	-- las lleva el servidor (CombaService), el juego, el cliente (MinijuegoComba)
	do
		local group = Instance.new("Model")
		group.Name = "Game_comba"
		group.Parent = model
		local CZ = require(script.Parent:WaitForChild("Minijuegos"):WaitForChild("Comba"):WaitForChild("ConstruirZonaComba"))
		CZ.construir(gameFrame("comba"), group)
	end
	-- (28/11/2026) EL DUELO DE LÍNEAS (minijuego 3 de 5): el pabellón, la pista
	-- de 24 x 24 casillas, los palcos, el marcador, el metrónomo y las anclas;
	-- la cola y las rondas, en el servidor (DueloService); el juego, en el
	-- cliente (MinijuegoDuelo)
	do
		local group = Instance.new("Model")
		group.Name = "Game_duelo"
		group.Parent = model
		local CZ = require(script.Parent:WaitForChild("Minijuegos"):WaitForChild("Duelo"):WaitForChild("ConstruirZonaDuelo"))
		CZ.construir(gameFrame("duelo"), group)
	end
	-- (28/11/2026) LA ORQUESTA DEL GRANERO
	do
		local group = Instance.new("Model")
		group.Name = "Game_orquesta"
		group.Parent = model
		local CZ = require(script.Parent:WaitForChild("Minijuegos"):WaitForChild("Orquesta"):WaitForChild("ConstruirZonaOrquesta"))
		CZ.construir(gameFrame("orquesta"), group)
	end
	-- (28/11/2026) LA CAMPANERÍA (el modelo ya se llama "Game_campanas")
	do
		local CZ = require(script.Parent:WaitForChild("Minijuegos"):WaitForChild("Campanas"):WaitForChild("ConstruirZonaCampanas"))
		CZ.construir(gameFrame("campanas"), model)
	end
	-- la Galería (donde estaba el laberinto)
	galeria(model)
	-- los senderos desde el pueblo hasta la entrada de cada minijuego
	for id, g in pairs(Lobby.MINIGAMES) do
		if not g.cueva then
			local from = Lobby.at(g.pathFrom[1], g.pathFrom[2])
			local to = (gameFrame(id) * CFrame.new(0, 0, g.reach or 20)).Position
			gravelPath(model, from, to, 4)
		end
	end
end

--[[
	LA ZONA DE LOS MUNDOS, construida: la plaza redonda de piedra clara con
	un anillo de luces, el obelisco "MUNDOS" en el centro, el sendero desde
	el pueblo y los tres portales. Cada portal: una base de su color, dos
	pilares y un arco con su nombre grabado, la "puerta" de luz translucida
	con destellos que suben, una luz, el circulo para entrar (disparador
	"portal" con su mundo) y su paisaje alrededor.
]]
local function worldZone(model)
	local group = Instance.new("Model")
	group.Name = "WorldZone"
	group.Parent = model
	local f = Lobby.worldZoneFrame()
	-- z hacia la plaza del pueblo (antes iba al reves y el sendero llegaba
	-- por detras, cruzando la plaza de los portales).
	local k = kit(group, f.Position, -f.LookVector)
	--[[
		(04/11/2026, el lobby a fondo) Plaza de adoquines con borde de
		piedra y pilones con farolito cálido (antes bolitas de neón de
		colores); obelisco de pizarra con bandas y diamante de latón;
		portales de piedra (musgosa, arenisca, de hielo) con remates de
		latón, letrero de nogal y una luz de portal más suave.
	]]
	local stone, white = rgb(132, 126, 118), rgb(242, 234, 216)
	local brass, walnutD, slate = rgb(217, 164, 65), rgb(74, 46, 28), rgb(58, 54, 62)
	local R = Lobby.WORLD_ZONE.radius
	k.cyl("ZonePlaza", 0.6, R * 2, 0, 0.3, 0, stone, Enum.Material.Cobblestone, true)
	k.cyl("ZoneRim", 0.4, R * 2 + 2, 0, 0.2, 0, rgb(96, 90, 84), Enum.Material.Slate, true)
	for i = 0, 23 do
		local a = i / 24 * math.pi * 2
		local x, z = math.cos(a) * (R - 1), math.sin(a) * (R - 1)
		k.box("ZoneBollard", Vector3.new(1, 1.4, 1), x, 1.3, z, rgb(110, 104, 98), Enum.Material.Cobblestone, true)
		if i % 2 == 0 then
			local lamp = k.box("ZoneLight", Vector3.new(0.6, 0.6, 0.6), x, 2.3, z, rgb(255, 196, 120), Enum.Material.Neon)
			lamp.CastShadow = false
			k.box("ZoneLightCap", Vector3.new(0.9, 0.2, 0.9), x, 2.7, z, brass, Enum.Material.Metal)
		end
	end
	-- El obelisco del centro.
	k.box("ObeliskBase", Vector3.new(5, 1, 5), 0, 0.9, 0, rgb(96, 90, 84), Enum.Material.Slate, true)
	k.box("ObeliskStep", Vector3.new(4, 0.6, 4), 0, 1.7, 0, stone, Enum.Material.Slate, true)
	k.box("Obelisk", Vector3.new(2.6, 9, 2.6), 0, 6.5, 0, slate, Enum.Material.Slate, true)
	k.box("ObeliskTip", Vector3.new(1.8, 1, 1.8), 0, 11.5, 0, slate, Enum.Material.Slate)
	local cap = k.box("ObeliskTop", Vector3.new(1.4, 1.4, 1.4), 0, 12.7, 0, brass, Enum.Material.Metal)
	cap.CFrame = k.at(0, 12.7, 0) * CFrame.Angles(math.rad(45), 0, math.rad(45))
	local sign = k.box("ZoneSign", Vector3.new(3.4, 1.6, 3.4), 0, 8, 0, walnutD, Enum.Material.WoodPlanks)
	headerSign(sign, "MUNDOS", white, Enum.NormalId.Back)
	headerSign(sign, "MUNDOS", white, Enum.NormalId.Front)
	for i, _ in ipairs(Lobby.PORTALS) do
		k.box("ObeliskStripe", Vector3.new(2.8, 0.3, 2.8), 0, 2.6 + i * 1.3, 0, brass, Enum.Material.Metal)
	end

	for _, portal in ipairs(Lobby.PORTALS) do
		local pf = Lobby.portalFrame(portal)
		local pg = Instance.new("Model")
		pg.Name = "Portal_" .. portal.id
		pg.Parent = group
		local pk = kit(pg, pf.Position, pf.LookVector)
		local c = portal.color
		local pillar, pmat
		if portal.id == "primavera" then
			pillar, pmat = rgb(112, 126, 98), Enum.Material.Cobblestone
		elseif portal.id == "desierto" then
			pillar, pmat = rgb(196, 160, 108), Enum.Material.Sandstone
		else
			pillar, pmat = rgb(176, 194, 206), Enum.Material.Slate
		end
		pk.cyl("PortalBase", 0.6, 15, 0, 0.5, 0, rgb(110, 104, 98), Enum.Material.Slate, true)
		for _, side in ipairs({ -1, 1 }) do
			pk.box("PillarFoot", Vector3.new(2.8, 0.8, 2.8), side * 5.5, 1.2, 0, brass, Enum.Material.Metal)
			local post = pk.box("PortalPillar", Vector3.new(2, 12, 2), side * 5.5, 7.2, 0, pillar, pmat, true)
			post.Name = "PortalPillar"
			pk.box("PillarCap", Vector3.new(2.6, 0.6, 2.6), side * 5.5, 13.4, 0, brass, Enum.Material.Metal)
		end
		local beam = pk.box("PortalHeader", Vector3.new(14, 2.4, 1.4), 0, 14.8, 0, walnutD, Enum.Material.WoodPlanks, true)
		headerSign(beam, portal.label, white, Enum.NormalId.Back)
		pk.box("PortalHeaderTrim", Vector3.new(14.3, 0.25, 1.5), 0, 16.1, 0, brass, Enum.Material.Metal)
		pk.box("PortalHeaderTrim", Vector3.new(14.3, 0.25, 1.5), 0, 13.5, 0, brass, Enum.Material.Metal)
		local door = pk.box("PortalDoor", Vector3.new(9, 11, 0.4), 0, 7.2, 0, c, Enum.Material.Neon)
		door.Transparency = 0.5
		door.CastShadow = false
		local sparkles = Instance.new("ParticleEmitter")
		sparkles.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		sparkles.Color = ColorSequence.new(rgb(255, 255, 255), c)
		sparkles.Size = NumberSequence.new(0.6, 0)
		sparkles.Lifetime = NumberRange.new(1.2, 2)
		sparkles.Rate = 18
		sparkles.Speed = NumberRange.new(1, 3)
		sparkles.SpreadAngle = Vector2.new(30, 30)
		sparkles.EmissionDirection = Enum.NormalId.Top
		sparkles.LightEmission = 1
		sparkles.Parent = door
		local light = Instance.new("PointLight")
		light.Color = c
		light.Range = 16
		light.Brightness = 1.4
		light.Parent = door
		-- El circulo para entrar, delante de la puerta.
		local padAt = pk.at(0, 0.85, 4.5).Position
		local pad = disc(pg, "PortalPad", padAt, 5, 0.2, white, Enum.Material.SmoothPlastic, false)
		disc(pg, "PortalPadRing", padAt - Vector3.new(0, 0.02, 0), 5.8, 0.18, brass, Enum.Material.Metal, false)
		trigger(pad, "portal", "portal:" .. portal.id, 3.4, { World = portal.id })
		-- El paisaje de cada mundo.
		local rng = Random.new(portal.angle + 500)
		if portal.id == "primavera" then
			decor("montana", pg, pk.at(0, 0, -16), { palette = "bosque", scale = 0.55, green = true, snow = true })
			pineAt(pg, pk.at(-9.5, 0, -3), rng, 1.3, "ancho")
			pineAt(pg, pk.at(9.5, 0, -4), rng, 1.1, "joven")
			decor("tulipanes", pg, pk.at(-6, 0, 3), { palette = "primavera", scale = 1.3 })
			decor("margaritas", pg, pk.at(6, 0, 3), { palette = "primavera", scale = 1.3 })
			meadow(pg, pk.at(0, 0, -6).Position, rng)
		elseif portal.id == "desierto" then
			local base = pk.at(0, 0, -17)
			prism(pg, rgb(232, 200, 130), base, 16, 12, 16)
			prism(pg, rgb(214, 182, 112), base * CFrame.Angles(0, math.rad(90), 0), 16, 12, 16)
			decor("duna", pg, pk.at(-11, 0, -8), { palette = "desierto", scale = 1.2 })
			decor("saguaro", pg, pk.at(-9, 0, -1), { palette = "desierto", scale = 1.5 })
			decor("saguaro", pg, pk.at(9, 0, -2), { palette = "desierto", scale = 1.2 })

			decor("cactus_bola", pg, pk.at(6, 0, 3), { palette = "desierto", scale = 1.3 })
		else
			disc(pg, "Snow", pk.at(0, 0.62, -4).Position, 20, 0.12, rgb(246, 249, 255), Enum.Material.Snow, false)
			decor("montana_nevada", pg, pk.at(0, 0, -16), { palette = "nieve", scale = 0.55 })
			pineAt(pg, pk.at(-9.5, 0, -3), rng, 1.4, "esbelto")
			pineAt(pg, pk.at(9.5, 0, -4), rng, 1.2, "esbelto")
			decor("muneco_nieve", pg, pk.at(7, 0, 3), { palette = "nieve", scale = 1.3 })
			decor("cristales", pg, pk.at(-7, 0, 3), { palette = "nieve", scale = 1.2, glow = true })
		end
	end

	-- El sendero desde detras de la Tienda.
	local from = Lobby.at(Lobby.WORLD_ZONE.pathFrom[1], Lobby.WORLD_ZONE.pathFrom[2])
	local to = k.at(0, 0, R + 1).Position
	gravelPath(group, from, to, 5)
end

----------------------------------------------------------------------
-- El hub
----------------------------------------------------------------------

--[[
	LAS ZONAS TEMATICAS, construidas (rehechas el 09/10/2026; ver
	Lobby.BIOMES, LANDMARKS, LAGOONS y TRAILS). Orden: el suelo de terreno
	de cada zona y su rampa en la puerta, las lagunas (y el arroyo del
	otoño), los caminos con sus faroles, los sitios de cada zona, los
	puentes donde un camino cruza agua, los bosquecillos, el bosque de
	fondo junto a los peñascos y la hilera de rocas entre zona y zona. Lo
	pequeño (flores, matas) va en grupos junto a los caminos y las orillas,
	no repartido por todas partes. Se miro en Studio con capturas.
]]
local BY = Lobby.BIOME_Y
-- (Fase 8, 04/11/2026) En las zonas, lo de Decor lleva un tinte calido mas
-- fuerte que en el parque: los colores de cada tema quedan apagados y casan
-- con el atardecer del campamento.
-- (23/11/2026, el dueño: "más vida y cosas dinámicas") las aspas del molino
-- de Decor, aparte en un modelo con la etiqueta "RuedaGira" (centro en el
-- buje, eje hacia delante): el cliente (AmbienteZonas) las hace girar.
-- `cf` y `s`: el marco y la escala con que se puso el molino.
function Lobby.aspasQueGiran(model, cf, s)
	if not model then
		return
	end
	pcall(function()
		local hub = cf * CFrame.new(0, 7.4 * s, -1.7 * s)
		local aspas = Instance.new("Model")
		aspas.Name = "AspasMolino"
		local n = 0
		for _, p in ipairs(model:GetDescendants()) do
			if p:IsA("BasePart") then
				local l = cf:PointToObjectSpace(p.Position)
				if l.Z < -1.62 * s and l.Y > 4.6 * s then
					p.Parent = aspas
					n += 1
				end
			end
		end
		if n > 0 then
			aspas:SetAttribute("Centro", hub.Position)
			aspas:SetAttribute("Eje", cf.LookVector)
			aspas:SetAttribute("Vel", 0.55)
			game:GetService("CollectionService"):AddTag(aspas, "RuedaGira")
			aspas.Parent = model
		end
	end)
end
local function bdecor(id, parent, cf, opts)
	opts = table.clone(opts or {})
	opts.tintAmount = opts.tintAmount or 0.42
	return decor(id, parent, cf, opts)
end
local TERRAIN = nil -- el Terrain (nil en las pruebas de Lune: alli no hay)

local function flatV(v)
	return Vector3.new(v.X, 0, v.Z)
end

local function bp(b, deg, r, y)
	return Lobby.polar(b.angle + deg, r, y or BY)
end

-- Un marco en (deg, r) de la zona: z hacia `toward` (o hacia el parque).
local function bframe(b, deg, r, toward, y)
	local p = bp(b, deg, r, y)
	local t = toward and flatV(toward - p) or flatV(Lobby.ORIGIN - p)
	t = t.Magnitude > 0.01 and t.Unit or Vector3.new(0, 0, 1)
	return CFrame.fromMatrix(p, Vector3.yAxis:Cross(t), Vector3.yAxis, t)
end
local function bkit(group, b, deg, r, toward, y)
	local f = bframe(b, deg, r, toward, y)
	return kit(group, f.Position, f.ZVector), f
end
local function lmKit(group, name, toward)
	local l = Lobby.LANDMARKS[name]
	return bkit(group, Lobby.BIOME_BY_ID[l[1]], l[2], l[3], toward)
end

--[[
	Rellenar terreno. Medido en Studio (09/10/2026): la superficie del
	terreno queda TERRAIN_LIFT studs por encima del techo de lo que se
	rellena (con voxeles de 4). Asi que todo se rellena eso mas abajo y la
	superficie cae justo donde se pide (BIOME_Y, WATER_Y...).
]]
local TERRAIN_LIFT = 2
local function tfill(method, ...)
	if TERRAIN then
		local args = table.pack(...)
		local first = args[1]
		if typeof(first) == "CFrame" then
			args[1] = first - Vector3.new(0, TERRAIN_LIFT, 0)
		elseif typeof(first) == "Vector3" then
			args[1] = first - Vector3.new(0, TERRAIN_LIFT, 0)
		end
		pcall(function()
			TERRAIN[method](TERRAIN, table.unpack(args, 1, args.n))
		end)
	end
end

local GROUND_MAT = {
	granja = Enum.Material.Grass, otono = Enum.Material.LeafyGrass, bambu = Enum.Material.Grass, selva = Enum.Material.Grass,
	oeste = Enum.Material.Sandstone, desierto = Enum.Material.Sand, sabana = Enum.Material.Mud, invierno = Enum.Material.Snow,
}
local PATH_MAT = {
	granja = Enum.Material.Ground, otono = Enum.Material.Pavement, bambu = Enum.Material.Pavement, selva = Enum.Material.Ground,
	oeste = Enum.Material.Ground, desierto = Enum.Material.Ground, sabana = Enum.Material.Ground, invierno = Enum.Material.Pavement,
}
-- Manchas de otro material en el suelo de cada zona (que no sea liso).
local PATCH_MAT = {
	granja = Enum.Material.Ground, otono = Enum.Material.Grass, bambu = Enum.Material.Ground, selva = Enum.Material.Ground,
	oeste = Enum.Material.Ground, desierto = Enum.Material.Sandstone, sabana = Enum.Material.Ground, invierno = Enum.Material.Glacier,
}
local TERRAIN_COLORS = {
	-- (04/11/2026: el pasto, más apagado; ahora también es el del parque)
	-- (04/11/2026, fase 8: las zonas, poco saturadas como el campamento:
	-- hojarasca tostada, arenisca y arena apagadas, nieve sin brillo)
	{ Enum.Material.Grass, rgb(104, 132, 72) }, { Enum.Material.LeafyGrass, rgb(166, 116, 70) },
	{ Enum.Material.Ground, rgb(150, 112, 76) }, { Enum.Material.Pavement, rgb(166, 158, 146) },
	{ Enum.Material.Sandstone, rgb(166, 108, 80) }, { Enum.Material.Sand, rgb(204, 182, 142) },
	{ Enum.Material.Mud, rgb(192, 164, 106) }, { Enum.Material.Snow, rgb(222, 226, 232) },
	{ Enum.Material.Glacier, rgb(158, 184, 198) }, { Enum.Material.Rock, rgb(140, 138, 132) },
}

-- El suelo de una zona: su porcion del anillo, de terreno, a BIOME_Y.
local function biomeGround(b)
	local slices = 24
	local step = 45 / slices
	local rIn, rOut = Lobby.FENCE_R + 1.6, Lobby.GROUND_RADIUS + 4
	for k = 0, slices - 1 do
		local deg = b.angle - 22.5 + (k + 0.5) * step
		local mid = (rIn + rOut) / 2
		-- Terreno macizo hasta abajo (el suelo de piezas del parque llega
		-- solo hasta el seto): asi las lagunas pueden ser hondas.
		local a = Lobby.polar(deg, mid, BY - 11)
		local c = Lobby.polar(deg, mid + 1, BY - 11)
		local width = rOut * math.rad(step) * 1.1
		tfill("FillBlock", CFrame.lookAt(a, c), Vector3.new(width, 22, rOut - rIn), GROUND_MAT[b.id])
	end
	-- (Las manchas de otro material se probaron y se quitaron: el terreno
	-- las dejaba cuadradas.)
	local _ = PATCH_MAT
	-- La rampa de la puerta, toda por fuera de las hojas: primero se abre
	-- un pasillo y luego escalones de un tercio que el terreno suaviza.
	local r0, r1 = Lobby.FENCE_R + 2, Lobby.FENCE_R + 20
	do
		local a = Lobby.polar(b.angle, (r0 + r1) / 2, BY + 1)
		local c = Lobby.polar(b.angle, (r0 + r1) / 2 + 1, BY + 1)
		tfill("FillBlock", CFrame.lookAt(a, c), Vector3.new(15, 8, r1 - r0), Enum.Material.Air)
	end
	for i = 0, 8 do
		local from = r0 + i * 2
		local top = GRASS_TOP + (i + 1) / 9 * (BY - GRASS_TOP) + 0.25
		local h = top - (GRASS_TOP - 8)
		local mid = (from + r1) / 2
		local a = Lobby.polar(b.angle, mid, GRASS_TOP - 8 + h / 2)
		local c = Lobby.polar(b.angle, mid + 1, GRASS_TOP - 8 + h / 2)
		tfill("FillBlock", CFrame.lookAt(a, c), Vector3.new(15, h, r1 - from), PATH_MAT[b.id])
	end
end

--[[
	UNA LAGUNA: dos o tres circulos solapados (forma natural). Orilla del
	material que toque, hueco hasta el suelo de abajo, fondo de arena y agua
	hasta WATER_Y. La de hielo es solo hielo pisable encima del suelo.
	Devuelve los circulos (para los puentes y para apartar la vegetacion).
]]
-- Si p esta libre de lo apartado (lo usan las orillas, antes de `free`).
local function isFree(taken, p, gap)
	for _, q in ipairs(taken) do
		local dx, dz = p.X - q[1].X, p.Z - q[1].Z
		local need = gap + q[2]
		if dx * dx + dz * dz < need * need then
			return false
		end
	end
	return true
end

-- Los circulos de una laguna (sin construirla: los caminos los necesitan
-- antes, para no poner faroles en el agua).
local function lagoonCircles(b, l)
	local deg, r, R = l[2], l[3], l[4]
	local center = bp(b, deg, r)
	local out = flatV(center - Lobby.ORIGIN).Unit
	local side = Vector3.new(-out.Z, 0, out.X)
	-- Un circulo grande y lobulos alrededor (con la rejilla de 4 del
	-- terreno, un circulo solo sale octogonal).
	local circles = { { center, R } }
	local lobes = R > 8 and 5 or 3
	for i = 1, lobes do
		local a = (i / lobes) * math.pi * 2 + (deg * 0.37)
		local dir = side * math.cos(a) + out * math.sin(a)
		local rr = R * (0.45 + 0.1 * (i % 3))
		table.insert(circles, { center + dir * (R - rr * 0.55), rr })
	end
	return circles
end

-- La orilla de verdad: desde el centro hacia `dir`, el primer punto fuera
-- de todos los circulos de la laguna.
local function shoreAlong(circles, from, dir)
	dir = flatV(dir).Unit
	local t = 0
	while t < 80 do
		local p = from + dir * t
		local wet = false
		for _, c in ipairs(circles) do
			if flatV(p - c[1]).Magnitude < c[2] then
				wet = true
				break
			end
		end
		if not wet then
			return Vector3.new(p.X, BY, p.Z)
		end
		t += 0.5
	end
	return Vector3.new(from.X, BY, from.Z) + dir * 80
end

local function lagoon(group, b, l, rng, taken)
	local style = l[5]
	local circles = lagoonCircles(b, l)
	-- (Fase 8: la orilla se decora mirando lo que ya hay, sin contar el
	-- sitio de la propia laguna; los circulos se apartan despues.)
	local function shoreFree(p, gap)
		for _, q in ipairs(taken) do
			if flatV(q[1] - circles[1][1]).Magnitude > 2 and flatV(p - q[1]).Magnitude < gap + q[2] then
				return false
			end
		end
		return true
	end
	if style == "hielo" then
		for _, c in ipairs(circles) do
			table.insert(taken, { c[1], c[2] + 3 })
		end
		for _, c in ipairs(circles) do
			tfill("FillCylinder", CFrame.new(c[1].X, BY + 0.1 - 4, c[1].Z), 8, c[2], Enum.Material.Glacier)
		end
		return circles
	end
	-- (Todo relleno grueso: con menos de dos voxeles la altura se descuadra.)
	local shore = style == "barro" and Enum.Material.Ground or Enum.Material.Sand
	for _, c in ipairs(circles) do
		tfill("FillCylinder", CFrame.new(c[1].X, BY + 0.1 - 4, c[1].Z), 8, c[2] + 3.5, shore)
	end
	for _, c in ipairs(circles) do
		tfill("FillCylinder", CFrame.new(c[1].X, BY + 2, c[1].Z), 16, c[2], Enum.Material.Air)
	end
	for _, c in ipairs(circles) do
		tfill("FillCylinder", CFrame.new(c[1].X, Lobby.WATER_Y - 6, c[1].Z), 12, c[2] - 0.3, Enum.Material.Water)
	end
	for _, c in ipairs(circles) do
		tfill("FillCylinder", CFrame.new(c[1].X, Lobby.LAGOON_FLOOR - 4, c[1].Z), 8, c[2] - 0.6, Enum.Material.Sand)
	end
	-- La orilla, con juncos en grupos, rocas y nenufares (a proposito, no
	-- por todas partes). (Fase 8: repartidos alrededor, sin pisarse ni
	-- pisar lo que ya hay.)
	local base = rng:NextNumber(0, math.pi * 2)
	for k = 0, 4 do
		local a = base + k * (math.pi * 2 / 5) + rng:NextNumber(-0.25, 0.25)
		local c = circles[1]
		local at = shoreAlong(circles, c[1], Vector3.new(math.cos(a), 0, math.sin(a))) + Vector3.new(math.cos(a), 0, math.sin(a)) * (k < 3 and 0.6 or 2.2)
		if shoreFree(at, 1.5) then
			if k < 3 then
				bdecor("juncos", group, CFrame.new(at) * CFrame.Angles(0, a, 0), { scale = rng:NextNumber(1.1, 1.5) })
			else
				bdecor("roca_musgo", group, CFrame.new(at + Vector3.new(0, -0.3, 0)), { scale = rng:NextNumber(0.9, 1.3), detail = 1 })
			end
			table.insert(taken, { at, 2.5 })
		end
	end
	for _, c in ipairs(circles) do
		table.insert(taken, { c[1], c[2] + 3 })
	end
	-- Las lagunas grandes tienen un muelle de madera que entra en el agua,
	-- del lado del parque, y una banca en la orilla.
	if style == "agua" and l[4] >= 11 then
		local c = circles[1]
		local toPark = flatV(Lobby.ORIGIN - c[1]).Unit
		local side = Vector3.new(-toPark.Z, 0, toPark.X)
		-- Desde la orilla de verdad, 9 studs hacia dentro del agua.
		local start = c[1] + side * (c[2] * 0.3)
		local shoreP = shoreAlong(circles, start, toPark) + toPark * 1.5
		local tip = shoreP - toPark * 10.5
		local mid = (shoreP + tip) / 2
		local len = flatV(tip - shoreP).Magnitude
		local dock = Instance.new("Model")
		dock.Name = "Dock"
		dock.Parent = group
		local frame = CFrame.lookAt(Vector3.new(mid.X, Lobby.WATER_Y + 0.9, mid.Z), Vector3.new(tip.X, Lobby.WATER_Y + 0.9, tip.Z))
		local deck = Scenery.block(dock, mid, Vector3.new(4, 0.4, len), rgb(170, 122, 80), 0, Enum.Material.WoodPlanks)
		deck.Name = "DockDeck"
		deck.CanCollide = true
		deck.CFrame = frame
		for k = 0, 3 do
			for _, s in ipairs({ -1, 1 }) do
				local post = Scenery.block(dock, mid, Vector3.new(0.5, 4, 0.5), rgb(120, 84, 56), 0, Enum.Material.Wood)
				post.CFrame = frame * CFrame.new(s * 1.8, -1.4, -len / 2 + 1 + k * (len - 2) / 3)
			end
		end
		-- La banca, en un sitio libre de la orilla (probando a un lado y a otro).
		local benchAt = nil
		for _, f in ipairs({ -0.3, -0.6, 0.6, 0, -0.9 }) do
			local p = shoreAlong(circles, c[1] + side * (c[2] * f), toPark) + toPark * 3.5
			if isFree(taken, p, 2) then
				benchAt = p
				break
			end
		end
		if benchAt then
			-- (fase 8: la banca de nogal y hierro del parque, mirando al agua)
			parkBench(group, CFrame.lookAt(benchAt, Vector3.new(c[1].X, BY, c[1].Z)), 5)
			table.insert(taken, { benchAt, 3 })
		end
		table.insert(taken, { shoreP, 4 })
	end
	if style == "agua" then
		-- (fase 8: separados entre si, a un tercio de vuelta cada uno)
		local a0 = rng:NextNumber(0, math.pi * 2)
		for i = 0, 2 do
			local a, d = a0 + i * 2.1, (0.42 + 0.12 * i) * circles[1][2]
			bdecor("nenufar", group, CFrame.new(circles[1][1].X + math.cos(a) * d, Lobby.WATER_Y, circles[1][1].Z + math.sin(a) * d), { scale = 1.2 })
		end
	end
	return circles
end

-- Un tramo de arroyo entre a y b (agua en un canal), para el otoño.
local function creek(a, b2, width)
	local mid = (a + b2) / 2
	local len = flatV(b2 - a).Magnitude
	local look = CFrame.lookAt(Vector3.new(mid.X, BY, mid.Z), Vector3.new(b2.X, BY, b2.Z))
	-- Orillas de arena, el canal hasta el suelo de abajo, fondo de arena y
	-- agua como en las lagunas (con menos de un voxel, el terreno no pone
	-- agua: la primera version no se veia).
	tfill("FillBlock", look * CFrame.new(0, 0.25 - 4, 0), Vector3.new(width + 6, 8, len + 4), Enum.Material.Sand)
	tfill("FillBlock", look * CFrame.new(0, 0, 0), Vector3.new(width, 14, len + 2), Enum.Material.Air)
	tfill("FillBlock", look * CFrame.new(0, Lobby.WATER_Y - BY - 6, 0), Vector3.new(width - 0.3, 12, len + 2), Enum.Material.Water)
	tfill("FillBlock", look * CFrame.new(0, Lobby.WATER_Y - 2.5 - BY - 4, 0), Vector3.new(width - 0.6, 8, len + 2), Enum.Material.Sand)
end

--[[
	UN PUENTE de verdad: tablas en arco de orilla a orilla, con barandillas
	y postes. `center` en medio del agua, `along` hacia donde se cruza,
	`length` de orilla a orilla (con lo que se apoya en tierra).
]]
local function bridge(group, center, along, length, width, style)
	along = flatV(along).Unit
	local frame = CFrame.lookAt(Vector3.new(center.X, BY, center.Z), Vector3.new(center.X, BY, center.Z) + along)
	-- (fase 8: nogal; el del bambu, laca bermellon apagada)
	local wood = style == "rojo" and rgb(140, 62, 50) or rgb(110, 76, 50)
	local plank = style == "rojo" and rgb(132, 96, 66) or rgb(140, 100, 66)
	local rise = math.min(2.6, length * 0.1)
	local n = math.floor(length / 0.95)
	local m = Instance.new("Model")
	m.Name = "Bridge"
	m.Parent = group
	local function yAt(t)
		return 0.35 + math.sin(t * math.pi) * rise
	end
	for i = 0, n do
		local t = i / n
		local z = -length / 2 + t * length
		local slope = math.cos(t * math.pi) * rise * math.pi / length
		local p = Scenery.block(m, center, Vector3.new(width - (i % 2) * 0.08, 0.3 + (i % 2) * 0.05, 1), (i % 2 == 0) and plank or plank:Lerp(rgb(0, 0, 0), 0.08), 0, Enum.Material.WoodPlanks)
		p.Name = "BridgePlank"
		p.CanCollide = true
		p.CFrame = frame * CFrame.new(0, yAt(t), -z) * CFrame.Angles(math.atan(slope), 0, 0)
	end
	for _, s in ipairs({ -1, 1 }) do
		local posts = math.max(3, math.floor(length / 4))
		local prev = nil
		for i = 0, posts do
			local t = i / posts
			local z = -length / 2 + t * length
			local top = frame * CFrame.new(s * (width / 2 - 0.25), yAt(t) + 2.1, -z)
			local post = Scenery.block(m, center, Vector3.new(0.4, 2.2, 0.4), wood, 0, Enum.Material.Wood)
			post.Name = "BridgePost"
			post.CFrame = top * CFrame.new(0, -1.1, 0)
			if prev then
				local a, c = prev.Position, top.Position
				local rail = Scenery.block(m, center, Vector3.new(0.3, 0.3, (c - a).Magnitude + 0.3), wood, 0, Enum.Material.Wood)
				rail.Name = "BridgeRail"
				rail.CanCollide = true
				rail.CFrame = CFrame.lookAt((a + c) / 2, c)
			end
			prev = top
		end
	end
	return m
end

-- Si el segmento a-b cruza alguna laguna: devuelve el centro de cruce,
-- la direccion y cuanto mide el cruce (para poner ahi un puente).
local function crossing(a, b2, circles)
	for _, c in ipairs(circles) do
		local ab = flatV(b2 - a)
		local len = ab.Magnitude
		if len > 0.1 then
			local u = ab / len
			local t = math.clamp(flatV(c[1] - a):Dot(u), 0, len)
			local near = a + u * t
			local d = flatV(c[1] - near).Magnitude
			if d < c[2] then
				local half = math.sqrt(c[2] * c[2] - d * d)
				return Vector3.new(near.X, BY, near.Z), u, half * 2 + 6
			end
		end
	end
	return nil
end

-- Un farol de camino, del estilo de cada zona.
local LAMP_STYLE = {
	granja = "farol", otono = "farol", bambu = "japones", selva = "antorcha", oeste = "farolillo",
	desierto = "antorcha", sabana = "antorcha", invierno = "farolillo",
}
local function pathLamp(group, at, face, style)
	local m = Instance.new("Model")
	m.Name = "PathLamp"
	m.Parent = group
	local light
	if style == "japones" then
		bdecor("farol_japones", m, CFrame.new(at) * CFrame.Angles(0, face, 0), { scale = 1.3 })
		-- (fase 8: la luz, dentro de la caja del farol; antes iba en el poste)
		local glow = Scenery.block(m, at, Vector3.new(0.9, 0.8, 0.9), rgb(255, 206, 140), 0, Enum.Material.Neon)
		glow.CFrame = CFrame.new(at + Vector3.new(0, 4.35, 0))
		glow.Transparency = 0.3
		light = glow
	elseif style == "antorcha" then
		local post = Scenery.block(m, at, Vector3.new(0.35, 4.6, 0.35), rgb(120, 84, 52), 0, Enum.Material.Wood)
		post.CFrame = CFrame.new(at + Vector3.new(0, 2.3, 0)) * CFrame.Angles(0, face, 0)
		local cup = Scenery.block(m, at, Vector3.new(0.8, 0.6, 0.8), rgb(90, 70, 50), 0, Enum.Material.Wood)
		cup.CFrame = CFrame.new(at + Vector3.new(0, 4.7, 0)) * CFrame.Angles(0, face + 0.78, 0)
		local flame = Scenery.block(m, at, Vector3.new(0.55, 0.9, 0.55), rgb(255, 170, 60), 0, Enum.Material.Neon)
		flame.CFrame = CFrame.new(at + Vector3.new(0, 5.4, 0)) * CFrame.Angles(0, face + 0.4, 0)
		local fire = Instance.new("Fire")
		fire.Size = 2
		fire.Heat = 4
		fire.Parent = flame
		light = flame
		-- (23/11/2026) su luz titila como una llama (AmbienteZonas)
		pcall(function()
			game:GetService("CollectionService"):AddTag(flame, "Parpadea")
		end)
	else
		local metal = rgb(56, 52, 60)
		local post = Scenery.block(m, at, Vector3.new(0.3, 5.2, 0.3), metal, 0, Enum.Material.Metal)
		post.CFrame = CFrame.new(at + Vector3.new(0, 2.6, 0))
		local base = Scenery.block(m, at, Vector3.new(0.8, 0.4, 0.8), metal, 0, Enum.Material.Metal)
		base.CFrame = CFrame.new(at + Vector3.new(0, 0.2, 0))
		local arm = Scenery.block(m, at, Vector3.new(0.2, 0.2, 1.4), metal, 0, Enum.Material.Metal)
		arm.CFrame = CFrame.new(at + Vector3.new(0, 5.1, 0)) * CFrame.Angles(0, face, 0) * CFrame.new(0, 0, -0.6)
		local box = Scenery.block(m, at, Vector3.new(0.7, 0.9, 0.7), style == "farol" and rgb(255, 214, 140) or rgb(255, 236, 180), 0, Enum.Material.Neon)
		box.CFrame = arm.CFrame * CFrame.new(0, -0.55, -0.6)
		local cap = Scenery.block(m, at, Vector3.new(0.9, 0.2, 0.9), metal, 0, Enum.Material.Metal)
		cap.CFrame = box.CFrame * CFrame.new(0, 0.55, 0)
		light = box
	end
	local pl = Instance.new("PointLight")
	pl.Range = 16
	pl.Brightness = 0.9
	pl.Color = rgb(255, 210, 150)
	pl.Parent = light
	return m
end

--[[
	LOS CAMINOS de una zona: terreno del material de camino (con las
	esquinas redondeadas) y faroles cada FAROL_GAP studs, a un lado y a
	otro, sin caer en el agua ni en un sitio. Devuelve los segmentos (para
	los puentes) y aparta el camino para la vegetacion.
]]
local FAROL_GAP = 30
local lampCount = 0
-- `wet`: el agua (lagunas y arroyo) donde no va ningun farol; `sites`: los
-- sitios de la zona (fase 8: antes caian faroles dentro del corral).
local function trails(group, b, taken, circles, sites)
	local segs = {}
	local width = b.id == "oeste" and 10 or 7
	local sinceLamp, sideFlip = FAROL_GAP * 0.6, 1
	for _, line in ipairs(Lobby.TRAILS[b.id] or {}) do
		local prev = nil
		for _, pt in ipairs(line) do
			local p = bp(b, pt[1], pt[2])
			-- (Un bloque de 4 de alto que asoma un pelo: si no, el terreno
			-- no cambia el material de lo que ya estaba lleno.)
			tfill("FillCylinder", CFrame.new(p.X, BY + 0.2 - 4, p.Z), 8, width / 2, PATH_MAT[b.id])
			if prev then
				local mid = (prev + p) / 2
				local len = flatV(p - prev).Magnitude
				tfill("FillBlock", CFrame.lookAt(Vector3.new(mid.X, BY + 0.2 - 4, mid.Z), Vector3.new(p.X, BY + 0.2 - 4, p.Z)), Vector3.new(width, 8, len), PATH_MAT[b.id])
				table.insert(segs, { prev, p })
				-- Apartar el camino para la vegetacion.
				for k = 0, math.floor(len / 6) do
					table.insert(taken, { prev:Lerp(p, k / math.max(1, math.floor(len / 6))), width / 2 + 2 })
				end
				-- Faroles.
				local dir = flatV(p - prev).Unit
				local side = Vector3.new(-dir.Z, 0, dir.X)
				local t = 0
				while true do
					local need = FAROL_GAP - sinceLamp
					if t + need > len then
						sinceLamp += len - t
						break
					end
					t += need
					sinceLamp = 0
					local at = prev + dir * t + side * sideFlip * (width / 2 + 1.6)
					local wet = false
					for _, c in ipairs(circles) do
						if flatV(at - c[1]).Magnitude < c[2] + 2.5 then
							wet = true
						end
					end
					if not wet and isFree(sites, at, 1.5) and ((at - Lobby.ORIGIN) * Vector3.new(1, 0, 1)).Magnitude > Lobby.FENCE_R + 8 then
						pathLamp(group, Vector3.new(at.X, BY, at.Z), math.atan2(-side.X * sideFlip, -side.Z * sideFlip), LAMP_STYLE[b.id])
						table.insert(taken, { at, 2 })
						-- Y una banca junto a uno de cada dos faroles, mirando al camino
						-- (la de nogal y hierro del parque).
						lampCount = (lampCount or 0) + 1
						local bench = at + dir * 3.4
						if lampCount % 2 == 0 and b.id ~= "desierto" and isFree(sites, bench, 3) then
							local seat = Vector3.new(bench.X, BY, bench.Z)
							parkBench(group, CFrame.lookAt(seat, seat - side * sideFlip), 5)
							table.insert(taken, { bench, 3 })
						end
					end
					sideFlip = -sideFlip
				end
			end
			prev = p
		end
	end
	return segs
end

-- Los arboles de bloques (pocas partes) para los bosques grandes.
local function blockFir(group, p, h, snow, rng)
	local k = kit(group, p, Vector3.new(1, 0, 0))
	k.box("FirTrunk", Vector3.new(0.9, h * 0.3, 0.9), 0, h * 0.15, 0, rgb(96, 70, 52), Enum.Material.Wood, true)
	-- (fase 8: verdes de pino como los del campamento, no azulados)
	local green = rgb(52, 82, 62):Lerp(rgb(66, 96, 64), rng:NextNumber())
	for i = 0, 2 do
		local w, y = h * (0.62 - i * 0.17), h * (0.34 + i * 0.22)
		local tier = k.box("FirTier", Vector3.new(w, h * 0.24, w), 0, y, 0, green, Enum.Material.Grass)
		tier.CFrame = k.at(0, y, 0) * CFrame.Angles(0, i * 0.5 + rng:NextNumber(0, 0.3), 0)
		if snow then
			local cap = k.box("FirSnow", Vector3.new(w * 0.78, h * 0.06, w * 0.78), 0, y + h * 0.13, 0, rgb(222, 226, 232), Enum.Material.Snow)
			cap.CFrame = tier.CFrame * CFrame.new(0, h * 0.13, 0)
		end
	end
end
local function blockPalm(group, p, h, rng)
	local k = kit(group, p, Vector3.new(1, 0, 0))
	local lean = rng:NextNumber(-0.18, 0.18)
	local x = 0
	for i = 0, 3 do
		local seg = k.box("PalmTrunk", Vector3.new(0.9 - i * 0.08, h / 4 + 0.2, 0.9 - i * 0.08), x, h / 8 + i * h / 4, 0, rgb(150, 116, 80), Enum.Material.Wood, true)
		seg.CFrame = k.at(x, h / 8 + i * h / 4, 0) * CFrame.Angles(0, 0, -lean)
		x += math.sin(lean) * h / 4
	end
	local top = k.at(x, h, 0)
	-- (fase 8: hojas de un verde apagado y cocos de cubito, no bolas)
	local green = rgb(78, 118, 66):Lerp(rgb(66, 104, 60), rng:NextNumber())
	for i = 0, 5 do
		local leaf = k.box("PalmLeaf", Vector3.new(0.5, 0.2, h * 0.45), 0, 0, 0, green, Enum.Material.Grass)
		leaf.CFrame = top * CFrame.Angles(0, i / 6 * math.pi * 2, 0) * CFrame.Angles(math.rad(25), 0, 0) * CFrame.new(0, 0, -h * 0.2)
	end
	for _, s in ipairs({ -1, 1 }) do
		local nut = k.box("Coconut", Vector3.new(0.6, 0.6, 0.6), 0, 0, 0, rgb(100, 74, 50))
		nut.CFrame = top * CFrame.new(s * 0.45, -0.5, 0.2)
	end
end

-- Si p esta libre (lejos de lo apartado) con un hueco `gap`.
local function free(taken, p, gap)
	for _, q in ipairs(taken) do
		local dx, dz = p.X - q[1].X, p.Z - q[1].Z
		local need = gap + q[2]
		if dx * dx + dz * dz < need * need then
			return false
		end
	end
	return true
end

--[[
	UN BOSQUECILLO: `count` arboles alrededor de (deg, r) en un radio,
	cada uno a `gap` de los demas (el mejor de varios candidatos: quedan
	repartidos con naturalidad, ni en fila ni amontonados).
]]
-- Lo que crece al pie de los arboles de cada zona.
-- (Fase 8, 04/11/2026: solo matas, una como mucho y apartada; fuera las
-- flores, setas, hojas y piedrecitas sueltas que se pisaban unas a otras.)
local UNDER = {
	granja = { { "arbusto", "bosque" } },
	otono = { { "arbusto", "otono" } },
	bambu = { { "arbusto", nil } },
	selva = { { "arbusto", "tropical" } },
}
local CUR_GROUP = nil -- la zona que se esta armando (para el sotobosque)
local function grove(b, rng, taken, deg, r, radius, count, gap, place)
	local center = bp(b, deg, r)
	for _ = 1, count do
		local best, bestD = nil, -1
		for _ = 1, 12 do
			local a, d = rng:NextNumber(0, math.pi * 2), math.sqrt(rng:NextNumber()) * radius
			local p = center + Vector3.new(math.cos(a) * d, 0, math.sin(a) * d)
			if Lobby.biomeAt(p) == b and free(taken, p, gap) then
				-- El mas alejado de lo que ya hay.
				local nearest = math.huge
				for _, q in ipairs(taken) do
					nearest = math.min(nearest, flatV(p - q[1]).Magnitude - q[2])
				end
				if nearest > bestD then
					best, bestD = p, nearest
				end
			end
		end
		if best then
			place(Vector3.new(best.X, BY, best.Z))
			table.insert(taken, { best, 2.5 })
			-- A veces una mata al pie, sin pisar nada.
			local under = UNDER[b.id]
			if CUR_GROUP and under and rng:NextNumber() < 0.45 then
				local a = rng:NextNumber(0, math.pi * 2)
				local p = Vector3.new(best.X, BY, best.Z) + Vector3.new(math.cos(a), 0, math.sin(a)) * rng:NextNumber(4.2, 5.2)
				if free(taken, p, 1.5) then
					local u = under[rng:NextInteger(1, #under)]
					bdecor(u[1], CUR_GROUP, CFrame.new(p) * CFrame.Angles(0, a, 0), { palette = u[2], scale = rng:NextNumber(1, 1.3), detail = 1 })
					table.insert(taken, { p, 1.5 })
				end
			end
		end
	end
end


-- Los arboles de cada zona, para los bosquecillos de relleno.
local TREES_OF = {
	granja = function(group, p, rng)
		bdecor(rng:NextNumber() < 0.5 and "roble" or "abedul", group, CFrame.new(p), { scale = rng:NextNumber(1.3, 1.8), detail = 1 })
	end,
	otono = function(group, p, rng)
		bdecor(rng:NextNumber() < 0.8 and "arbol_otono" or "abedul", group, CFrame.new(p), { scale = rng:NextNumber(1.4, 1.9), palette = "otono" })
	end,
	bambu = function(group, p, rng)
		bdecor(rng:NextNumber() < 0.6 and "bambu" or "cerezo", group, CFrame.new(p), { scale = rng:NextNumber(1.3, 1.8), palette = "sakura", detail = 1 })
	end,
	selva = function(group, p, rng)
		BiomasVida.arbolSelva({ kit = kit }, group, p, rng:NextNumber(12, 18), rng)
	end,
	oeste = function(group, p, rng)
		bdecor(rng:NextNumber() < 0.6 and "saguaro" or "nopal", group, CFrame.new(p), { scale = rng:NextNumber(1.3, 1.8), palette = "desierto" })
	end,
	desierto = function(group, p, rng)
		bdecor(rng:NextNumber() < 0.5 and "cactus_bola" or "saguaro", group, CFrame.new(p), { scale = rng:NextNumber(1.2, 1.7), palette = "desierto" })
	end,
	sabana = function(group, p, rng)
		bdecor("baobab", group, CFrame.new(p), { scale = rng:NextNumber(1.3, 1.7), palette = "desierto", detail = 1 })
	end,
	invierno = function(group, p, rng)
		blockFir(group, p, rng:NextNumber(11, 17), true, rng)
	end,
}
local EXTRA_GROVES = { granja = 3, otono = 5, bambu = 5, selva = 8, oeste = 3, desierto = 2, sabana = 2, invierno = 5 }

-- El bosque de fondo: dos hileras irregulares junto a los peñascos.
local function backForest(b, rng, taken, every, place)
	for row = 0, 1 do
		local r = Lobby.BIOME_RING.outer - 6 - row * 13
		local degStep = math.deg(every / r)
		local deg = -21 + (row * degStep * 0.5)
		while deg < 21 do
			local p = bp(b, deg + rng:NextNumber(-degStep * 0.25, degStep * 0.25), r + rng:NextNumber(-3, 3))
			if free(taken, p, 6) then
				place(p)
				table.insert(taken, { p, 3 })
			end
			deg += degStep
		end
	end
end


-- La hilera de rocas y matas que separa esta zona de la siguiente.
local function borderRow(group, b, rng)
	local deg = b.angle + 22.5
	local r = Lobby.FENCE_R + 14
	local rockC = b.id == "invierno" and rgb(150, 156, 166) or (b.id == "oeste" or b.id == "desierto" or b.id == "sabana") and rgb(170, 138, 108) or rgb(140, 138, 132)
	-- (21/11/2026) ahí va ahora el MURO entre zonas: las rocas y matas se
	-- apartan a un lado y a otro, al pie del muro, y lejos de su puerta
	-- (mismas tiradas de rng, para no mover nada más de las zonas)
	local a = math.rad(deg)
	local tang = Vector3.new(-math.sin(a), 0, math.cos(a))
	local radial = Vector3.new(math.cos(a), 0, math.sin(a))
	local lado = 1
	while r < Lobby.BIOME_RING.outer - 4 do
		local _ = Lobby.polar(deg + rng:NextNumber(-0.6, 0.6), r, BY)
		local p = Lobby.polar(deg, r, BY) + tang * lado * 6
		lado = -lado
		if math.abs(r - Lobby.ZONE_WALL.door) < Lobby.ZONE_WALL.half + 10 then
			p += radial * (r < Lobby.ZONE_WALL.door and -14 or 14)
		end
		if rng:NextNumber() < 0.55 then
			-- Una roca de bloques (dos piezas giradas: pesa poco).
			local s = rng:NextNumber(2.5, 4.5)
			local rock = Scenery.block(group, p, Vector3.new(s * 1.3, s, s * 1.1), rockC:Lerp(rgb(255, 255, 255), rng:NextNumber(0, 0.12)), 0, Enum.Material.Slate)
			rock.Name = "BorderRock"
			rock.CanCollide = true
			rock.CFrame = CFrame.new(p + Vector3.new(0, s * 0.35, 0)) * CFrame.Angles(rng:NextNumber(-0.3, 0.3), rng:NextNumber(0, 6.28), rng:NextNumber(-0.3, 0.3))
			local top = Scenery.block(group, p, Vector3.new(s * 0.8, s * 0.7, s * 0.8), rockC:Lerp(rgb(0, 0, 0), 0.06), 0, Enum.Material.Slate)
			top.Name = "BorderRock"
			top.CFrame = rock.CFrame * CFrame.new(s * 0.2, s * 0.45, 0) * CFrame.Angles(0.3, 0.5, 0.2)
		else
			bdecor("arbusto", group, CFrame.new(p), { scale = rng:NextNumber(1.3, 1.9), detail = 1, palette = b.id == "otono" and "otono" or "bosque" })
		end
		r += rng:NextNumber(10, 15)
	end
end

-- Una valla de corral (postes y dos travesaños) alrededor de un rectangulo
-- del marco k, con una entrada en el lado de +z.
local function corralFence(k, w, d, color, gate)
	local posts = {}
	local function line(x0, z0, x1, z1)
		local len = math.max(math.abs(x1 - x0), math.abs(z1 - z0))
		local n = math.max(1, math.floor(len / 3.5))
		for i = 0, n do
			local t = i / n
			table.insert(posts, { x0 + (x1 - x0) * t, z0 + (z1 - z0) * t })
		end
		for _, y in ipairs({ 1.3, 2.4 }) do
			local rail = k.box("FenceRail", (x0 == x1) and Vector3.new(0.25, 0.3, len) or Vector3.new(len, 0.3, 0.25), (x0 + x1) / 2, y, (z0 + z1) / 2, color, Enum.Material.WoodPlanks, true)
			rail.CastShadow = false
		end
	end
	local g = gate or 4
	line(-w / 2, -d / 2, w / 2, -d / 2)
	line(-w / 2, -d / 2, -w / 2, d / 2)
	line(w / 2, -d / 2, w / 2, d / 2)
	line(-w / 2, d / 2, -g, d / 2)
	line(g, d / 2, w / 2, d / 2)
	for _, p in ipairs(posts) do
		k.box("FencePost", Vector3.new(0.5, 3, 0.5), p[1], 1.5, p[2], color:Lerp(rgb(0, 0, 0), 0.15), Enum.Material.Wood, true)
	end
end

--[[
	FASE 8 (04/11/2026): piezas hechas para las zonas, al estilo del
	campamento (cubitos, madera, pizarra, colores apagados), en lugar de
	cilindros, bolas y los diseños de Decor de colores de cuento.
]]
-- Una paca de heno cuadrada atada con dos cuerdas (antes un cilindro).
-- y es su centro: de pie mide 2.2.
local HAY, TWINE = rgb(190, 164, 100), rgb(116, 92, 60)
local function hayBale(k, x, y, z, yaw)
	local cf = k.at(x, y, z) * CFrame.Angles(0, yaw or 0, 0)
	local bale = k.box("HayBale", Vector3.new(2.8, 2.2, 1.8), x, y, z, HAY, Enum.Material.Fabric, true)
	bale.CFrame = cf
	for _, dx in ipairs({ -0.75, 0.75 }) do
		local t = k.box("HayTwine", Vector3.new(0.14, 2.26, 1.86), x, y, z, TWINE, Enum.Material.Fabric)
		t.CFrame = cf * CFrame.new(dx, 0, 0)
	end
end

-- Una tienda de lona de cubitos, como las del campamento (la de Decor salia
-- de un color al azar, a veces morado). `cf` en el suelo; la entrada mira
-- a -z (CFrame.lookAt hacia la fogata).
local function canvasTent(group, cf, color, size)
	local m = Instance.new("Model")
	m.Name = "Tent"
	m.Parent = group
	local s = size or 1
	local W, D, H = 5.6 * s, 6.4 * s, 4.2 * s
	local pole = rgb(90, 60, 38)
	local function b(sz, at, c, mat)
		local p = Scenery.block(m, cf.Position, sz, c, 0, mat or Enum.Material.Fabric)
		p.CFrame = cf * at
		return p
	end
	local ang = math.atan(H / (W / 2))
	local len = math.sqrt(H * H + (W / 2) * (W / 2)) + 0.3
	for _, side in ipairs({ -1, 1 }) do
		local panel = b(Vector3.new(0.25, len, D), CFrame.new(side * W / 4, H / 2, 0) * CFrame.Angles(0, 0, side * (math.pi / 2 - ang)), side == 1 and color or color:Lerp(rgb(0, 0, 0), 0.08))
		panel.CanCollide = true
	end
	-- la trasera, en escalones
	for st = 0, 4 do
		local w = W * (1 - (st + 0.5) / 5)
		b(Vector3.new(w, H / 5, 0.2), CFrame.new(0, (st + 0.5) * H / 5, D / 2), color:Lerp(rgb(0, 0, 0), 0.12))
	end
	-- la entrada: dos solapas abiertas
	for _, side in ipairs({ -1, 1 }) do
		b(Vector3.new(1.3 * s, H * 0.78, 0.15), CFrame.new(side * 1.5 * s, H * 0.39, -D / 2 - 0.35) * CFrame.Angles(0, side * 0.7, 0), color:Lerp(rgb(255, 255, 255), 0.06))
	end
	b(Vector3.new(0.3, H + 0.6, 0.3), CFrame.new(0, (H + 0.6) / 2, -D / 2 - 0.1), pole, Enum.Material.WoodPlanks)
	b(Vector3.new(0.25, 0.25, D + 0.6), CFrame.new(0, H, 0), pole, Enum.Material.WoodPlanks)
	b(Vector3.new(W - 0.4, 0.08, D), CFrame.new(0, 0.04, 0), rgb(90, 84, 70))
	return m
end

-- Una casa de campo / cabaña de troncos (antes la casita de Decor, de
-- colores de cuento y girada al azar). Zocalo de piedra, paredes de
-- tablones en hiladas de dos tonos, esquinas de troncos, tejado a dos
-- aguas de pizarra con hastiales en escalones, chimenea, porche y
-- ventanas con luz calida. `cf` en el suelo; la puerta mira a -z.
local function farmCabin(group, cf, wall, roof, w, d)
	local m = Instance.new("Model")
	m.Name = "Cabin"
	m.Parent = group
	w, d = w or 12, d or 9
	local wh, rh, over = 6, 4, 0.8
	local stone, wood = rgb(128, 122, 114), rgb(84, 56, 38)
	local glass = rgb(236, 184, 118)
	local function b(sz, at, c, mat, collide)
		local p = Scenery.block(m, cf.Position, sz, c, 0, mat)
		p.CFrame = cf * at
		p.CanCollide = collide == true
		return p
	end
	b(Vector3.new(w + 1, 0.8, d + 1), CFrame.new(0, 0.4, 0), stone, Enum.Material.Cobblestone, true)
	local rows = 6
	for i = 0, rows - 1 do
		local c = i % 2 == 0 and wall or wall:Lerp(rgb(0, 0, 0), 0.1)
		b(Vector3.new(w, wh / rows, d), CFrame.new(0, 0.8 + (i + 0.5) * wh / rows, 0), c, Enum.Material.WoodPlanks, true)
	end
	for _, x in ipairs({ -1, 1 }) do
		for _, z in ipairs({ -1, 1 }) do
			b(Vector3.new(0.9, wh + 0.4, 0.9), CFrame.new(x * w / 2, 0.8 + wh / 2 + 0.2, z * d / 2), wood, Enum.Material.Wood)
		end
	end
	-- el tejado: dos faldones de pizarra, cumbrera a lo ancho
	local top = 0.8 + wh
	local half = d / 2 + over
	local slope = math.atan(rh / half)
	local L = math.sqrt(half * half + rh * rh)
	for _, z in ipairs({ -1, 1 }) do
		b(Vector3.new(w + over * 2, 0.5, L), CFrame.new(0, top + rh / 2, z * half / 2) * CFrame.Angles(z * slope, 0, 0), roof, Enum.Material.Slate, true)
	end
	b(Vector3.new(w + over * 2 + 0.4, 0.5, 0.7), CFrame.new(0, top + rh + 0.1, 0), wood, Enum.Material.Wood)
	-- los hastiales de los lados, en escalones
	for st = 0, 3 do
		local sd = d * (1 - (st + 0.5) / 4)
		for _, x in ipairs({ -1, 1 }) do
			b(Vector3.new(0.4, rh / 4, sd), CFrame.new(x * (w / 2 - 0.2), top + (st + 0.5) * rh / 4, 0), wall, Enum.Material.WoodPlanks)
		end
	end
	b(Vector3.new(1.6, rh + 3, 1.6), CFrame.new(w * 0.3, top + (rh + 3) / 2, d * 0.15), stone, Enum.Material.Cobblestone)
	-- la fachada: puerta, dintel y dos ventanas con luz
	local front = -d / 2
	b(Vector3.new(2, 3.6, 0.2), CFrame.new(0, 0.8 + 1.8, front - 0.1), wood, Enum.Material.WoodPlanks)
	b(Vector3.new(2.6, 0.4, 0.3), CFrame.new(0, 0.8 + 3.8, front - 0.15), wood:Lerp(rgb(0, 0, 0), 0.2), Enum.Material.Wood)
	for _, side in ipairs({ -1, 1 }) do
		local x = side * w * 0.3
		local win = b(Vector3.new(1.8, 1.6, 0.15), CFrame.new(x, 0.8 + 3, front - 0.08), glass, Enum.Material.Neon)
		win.CastShadow = false
		b(Vector3.new(0.18, 1.6, 0.22), CFrame.new(x, 0.8 + 3, front - 0.14), wood, Enum.Material.Wood)
		b(Vector3.new(2.3, 0.3, 0.4), CFrame.new(x, 0.8 + 2.1, front - 0.2), wood, Enum.Material.Wood)
		if side == 1 then
			local light = Instance.new("PointLight")
			light.Color = rgb(255, 200, 140)
			light.Range = 14
			light.Brightness = 0.8
			light.Parent = win
		end
	end
	-- el porche
	b(Vector3.new(w * 0.7, 0.4, 3), CFrame.new(0, 0.6, front - 1.5), wood:Lerp(rgb(255, 255, 255), 0.12), Enum.Material.WoodPlanks, true)
	for _, x in ipairs({ -1, 1 }) do
		b(Vector3.new(0.4, 4.2, 0.4), CFrame.new(x * w * 0.33, 0.8 + 2.1, front - 2.8), wood, Enum.Material.Wood)
	end
	b(Vector3.new(w * 0.75, 0.3, 3.6), CFrame.new(0, 0.8 + 4.4, front - 1.6) * CFrame.Angles(math.rad(-12), 0, 0), roof, Enum.Material.Slate)
	return m
end

-- Una figura "redonda de cubitos" (silos, depositos, iglus): una cruz y un
-- cuadrado algo menor, que dejan las esquinas en escalon como un circulo
-- de voxeles. (Dos cuadrados girados 45 salian en estrella.) `cf` en su
-- centro; size.X es el diametro.
local function octo(k, name, size, cf, color, material, collide)
	local w, h = size.X, size.Y
	for _, s in ipairs({ Vector3.new(w, h, w * 0.58), Vector3.new(w * 0.58, h, w), Vector3.new(w * 0.86, h, w * 0.86) }) do
		local p = k.box(name, s, 0, 0, 0, color, material, collide)
		p.CFrame = cf
	end
end

----------------------------------------------------------------------
-- Cada zona, su escena
----------------------------------------------------------------------

local SCENE = {}

-- LA GRANJA: casa de campo junto a la puerta, granero con silo, gallinero,
-- corral con caballos, campos en orden, girasoles, el corral del barro,
-- estanque con juncos, huerto de frutales y espantapajaros.
function SCENE.granja(group, b, rng, taken)
	-- (fase 8: rojo de granero apagado, molduras crema y tejado de pizarra)
	local red, white, roofC = rgb(134, 60, 48), rgb(214, 204, 184), rgb(72, 64, 60)
	-- La casa de campo, mirando al camino.
	do
		local k, f = lmKit(group, "farmhouse")
		farmCabin(group, f * CFrame.Angles(0, math.pi, 0), rgb(184, 166, 136), rgb(92, 70, 62), 12, 9)
		for _, x in ipairs({ -10.5, 10.5 }) do
			bdecor("arbusto", group, k.at(x, 0, 1), { scale = 1.2, palette = "bosque", detail = 1 })
		end
		bdecor("valla_blanca", group, k.at(-8, 0, 9), { scale = 1.2, yaw = 0 })
		bdecor("valla_blanca", group, k.at(8, 0, 9), { scale = 1.2, yaw = 0 })
	end
	-- El granero y el silo, de cara al camino.
	do
		local k = lmKit(group, "barn")
		k.box("Barn", Vector3.new(20, 12, 15), 0, 6, 0, red, Enum.Material.WoodPlanks, true)
		prism(group, roofC, k.at(0, 12, 0), 21.5, 6.5, 16.5)
		k.box("BarnTrimL", Vector3.new(0.5, 12, 0.5), -10, 6, 7.6, white, Enum.Material.WoodPlanks)
		k.box("BarnTrimR", Vector3.new(0.5, 12, 0.5), 10, 6, 7.6, white, Enum.Material.WoodPlanks)
		k.box("BarnBase", Vector3.new(20.6, 0.8, 15.6), 0, 0.4, 0, rgb(128, 122, 114), Enum.Material.Cobblestone, true)
		k.box("BarnDoor", Vector3.new(8, 9, 0.3), 0, 4.5, 7.6, white, Enum.Material.WoodPlanks)
		for _, a in ipairs({ 42, -42 }) do
			k.box("BarnDoorX", Vector3.new(0.45, 11.6, 0.35), 0, 4.5, 7.8, red, Enum.Material.WoodPlanks).CFrame = k.at(0, 4.5, 7.8) * CFrame.Angles(0, 0, math.rad(a))
		end
		k.box("BarnLoft", Vector3.new(3.2, 3.2, 0.3), 0, 13.4, 8, white, Enum.Material.WoodPlanks)
		k.box("BarnLoftGlow", Vector3.new(2.4, 2.4, 0.2), 0, 13.4, 8.1, rgb(214, 160, 100), Enum.Material.Neon).CastShadow = false
		-- El silo de chapa: octogono de cubos con aros, tejado en escalones,
		-- respiradero y escalera (antes cilindro y bola).
		local metal, metalD = rgb(146, 146, 140), rgb(108, 108, 104)
		octo(k, "Silo", Vector3.new(6.4, 20, 6.4), k.at(15, 10, -2), metal, Enum.Material.Metal, true)
		for _, y in ipairs({ 4, 10, 16 }) do
			octo(k, "SiloBand", Vector3.new(6.7, 0.4, 6.7), k.at(15, y, -2), metalD, Enum.Material.Metal)
		end
		for i, s in ipairs({ 6, 4.4, 2.6 }) do
			octo(k, "SiloRoof", Vector3.new(s, 0.8, s), k.at(15, 20 + (i - 0.5) * 0.8, -2), rgb(84, 78, 74), Enum.Material.Slate)
		end
		k.box("SiloVent", Vector3.new(0.8, 1, 0.8), 15, 23.1, -2, metalD, Enum.Material.Metal)
		k.box("SiloLadder", Vector3.new(0.9, 18, 0.2), 15, 10, 1.3, metalD, Enum.Material.Metal)
		-- Pacas de heno apiladas junto al granero.
		for i = 0, 4 do
			hayBale(k, -15 + (i % 3) * 3 + (i >= 3 and 1.5 or 0), 1.1 + (i >= 3 and 2.2 or 0), 9)
		end
	end
	-- El gallinero (las gallinas viven alrededor).
	do
		local k = lmKit(group, "coop")
		k.box("Coop", Vector3.new(6, 4, 5), 0, 2.6, 0, rgb(176, 150, 112), Enum.Material.WoodPlanks, true)
		prism(group, red, k.at(0, 4.6, 0), 7, 2.6, 6)
		for _, x in ipairs({ -2.4, 2.4 }) do
			for _, z in ipairs({ -2, 2 }) do
				k.box("CoopLeg", Vector3.new(0.4, 0.8, 0.4), x, 0.4, z, rgb(110, 78, 50), Enum.Material.Wood, true)
			end
		end
		k.box("CoopRamp", Vector3.new(1.6, 0.2, 3.4), 0, 0.6, 3.6, rgb(140, 100, 66), Enum.Material.WoodPlanks).CFrame = k.at(0, 0.6, 3.6) * CFrame.Angles(math.rad(-22), 0, 0)
		k.box("CoopDoor", Vector3.new(1.4, 1.6, 0.2), 0, 2, 2.55, rgb(70, 52, 36), Enum.Material.Wood)
	end
	-- El corral de los caballos, con su abrevadero.
	do
		local k = lmKit(group, "corral")
		corralFence(k, 30, 26, rgb(130, 96, 66), 4)
		k.box("Trough", Vector3.new(5, 1.2, 1.6), 0, 0.6, -6, rgb(120, 86, 58), Enum.Material.WoodPlanks, true)
		k.box("TroughWater", Vector3.new(4.4, 0.2, 1.1), 0, 1.15, -6, rgb(62, 104, 108), Enum.Material.Glass).Transparency = 0.2
		for i = 0, 2 do
			hayBale(k, 10, 1.1, -8 + i * 3, math.rad(90))
		end
	end
	-- El corral del barro.
	do
		local k = lmKit(group, "mud")
		k.cyl("MudPuddle", 0.2, 14, 0, 0.12, 0, rgb(96, 70, 50), Enum.Material.Mud)
		corralFence(k, 20, 18, rgb(124, 92, 62), 3)
	end
	-- Los campos: cuatro parcelas en orden (lechuga, maiz, trigo, calabazas)
	-- separadas por senderos, y una hilera de girasoles detras.
	-- (21/11/2026, el dueño: "los cultivos con una estructura elevada para
	-- que no traspase el césped") cada parcela es un BANCAL de madera de un
	-- stud de alto, con la tierra arriba: el pasto del terreno ya no asoma
	-- entre las hileras.
	do
		local k = lmKit(group, "fields")
		local crops = { { rgb(96, 138, 70), 1.1 }, { rgb(108, 132, 66), 2.8 }, { rgb(186, 162, 96), 1.9 }, { rgb(86, 122, 66), 0.9 } }
		local BANCAL = 1.4 -- la altura de la tierra
		local tabla, tablaOsc = rgb(126, 90, 60), rgb(104, 72, 48)
		for i, c in ipairs(crops) do
			local cx = (i % 2 == 0) and 9 or -9
			local cz = (i <= 2) and -8 or 8
			k.box("Field", Vector3.new(15, BANCAL, 13), cx, BANCAL / 2, cz, rgb(96, 70, 50), Enum.Material.Ground, true)
			-- las tablas del borde (los lados entre las de delante y detrás:
			-- ninguna cara coincide con otra)
			for _, s in ipairs({ -1, 1 }) do
				k.box("FieldBoard", Vector3.new(0.4, BANCAL + 0.25, 13), cx + s * 7.7, (BANCAL + 0.25) / 2, cz, tabla, Enum.Material.WoodPlanks, true)
				k.box("FieldBoard", Vector3.new(15.8, BANCAL + 0.3, 0.4), cx, (BANCAL + 0.3) / 2, cz + s * 6.7, tablaOsc, Enum.Material.WoodPlanks, true)
			end
			for row = -2, 2 do
				k.box("Crop", Vector3.new(14, c[2], 1), cx, BANCAL + c[2] / 2, cz + row * 2.5, c[1], Enum.Material.Grass)
			end
			if i == 4 then
				for j = 0, 4 do
					bdecor("calabaza", group, k.at(cx - 5 + j * 2.5, BANCAL, cz + 1.2), { scale = 0.9 })
				end
			end
		end
		-- El espantapajaros en medio, de cubitos.
		local wood = rgb(120, 86, 58)
		k.box("ScarecrowPole", Vector3.new(0.4, 6, 0.4), 0, 3, 0, wood, Enum.Material.Wood)
		k.box("ScarecrowArms", Vector3.new(5, 0.4, 0.4), 0, 4.6, 0, wood, Enum.Material.Wood)
		k.box("ScarecrowShirt", Vector3.new(2.4, 2.2, 1), 0, 4.2, 0, rgb(92, 104, 124), Enum.Material.Fabric)
		k.box("ScarecrowPatch", Vector3.new(0.7, 0.7, 0.1), 0.5, 4.5, 0.52, rgb(140, 70, 56), Enum.Material.Fabric)
		k.box("ScarecrowHead", Vector3.new(1.5, 1.5, 1.5), 0, 6.1, 0, rgb(206, 184, 138), Enum.Material.Fabric)
		k.box("ScarecrowHatBrim", Vector3.new(2.8, 0.2, 2.8), 0, 6.95, 0, rgb(160, 130, 76), Enum.Material.Fabric)
		k.box("ScarecrowHat", Vector3.new(1.5, 0.9, 1.5), 0, 7.5, 0, rgb(160, 130, 76), Enum.Material.Fabric)
		for j = -5, 5 do
			bdecor("girasol", group, k.at(j * 2.8, 0, -18) * CFrame.Angles(0, math.pi, 0), { scale = 1.5, detail = 1, yaw = 180 })
		end
	end
	-- El huerto: frutales en cuadricula junto a la casa.
	for i = 0, 2 do
		for j = 0, 1 do
			local p = bp(b, 16 + i * 2.6, 334 + j * 14)
			if free(taken, p, 4) then
				bdecor("roble_frutal", group, CFrame.new(p), { scale = 1.4, detail = 1 })
				table.insert(taken, { p, 3 })
			end
		end
	end
	grove(b, rng, taken, -19, 410, 14, 4, 10, function(p)
		bdecor("roble", group, CFrame.new(p), { scale = rng:NextNumber(1.3, 1.7), detail = 1 })
	end)
	backForest(b, rng, taken, 13, function(p)
		bdecor(rng:NextNumber() < 0.6 and "roble" or "abedul", group, CFrame.new(p), { scale = rng:NextNumber(1.4, 1.9), detail = 1 })
	end)
end

-- EL BOSQUE DE OTOÑO: lago con arroyo y puente, cabaña, campamento y arces
-- en bosquecillos. (Fase 8: fuera las setas, hojas y calabazas sueltas.)
-- El recorrido del arroyo, del lago hacia el borde de la zona (el camino
-- lo cruza). Nace en la orilla del lago, no dentro: su arena taparia el
-- agua. Lo usa biomes() ANTES de los caminos, para apartarlo.
local function creekLine(b)
	local lakeC = Lobby.landmark("lakeOtono")
	local a2 = bp(b, -21, 382)
	local a1 = lakeC + flatV(a2 - lakeC).Unit * 15
	return a1, a2
end
function SCENE.otono(group, b, rng, taken)
	creek(b.creek[1], b.creek[2], 10)
	do
		local k, f = lmKit(group, "cabin")
		farmCabin(group, f * CFrame.Angles(0, math.pi, 0), rgb(120, 84, 58), rgb(70, 62, 58), 11, 8)
		bdecor("monton_hojas", group, k.at(8, 0, 5), { scale = 1.2, palette = "otono", detail = 1 })
		bdecor("calabaza", group, k.at(-8, 0, 5), { scale = 1.1 })
		bdecor("calabaza", group, k.at(-9.2, 0, 3.6), { scale = 0.8 })
	end
	do
		local k = lmKit(group, "camp")
		local fire = k.at(3, 0, 2).Position
		bdecor("fogata", group, CFrame.new(fire), { scale = 1.4 })
		local tentAt = k.at(-5, 0, -2).Position
		canvasTent(group, CFrame.lookAt(tentAt, Vector3.new(fire.X, tentAt.Y, fire.Z)), rgb(150, 126, 92), 1)
		for _, p in ipairs({ { 7.5, 0 }, { 3, 6.5 }, { -1, 4 } }) do
			bdecor("tronco", group, k.at(p[1], 0, p[2]) * CFrame.Angles(0, math.atan2(p[1] - 3, p[2] - 2), 0), { scale = 1, palette = "otono", yaw = 0 })
		end
	end
	for _, g in ipairs({ { -17, 360, 13, 6 }, { 15, 345, 14, 6 }, { -3, 440, 16, 7 }, { 19, 430, 12, 5 } }) do
		grove(b, rng, taken, g[1], g[2], g[3], g[4], 9, function(p)
			bdecor(rng:NextNumber() < 0.75 and "arbol_otono" or "abedul", group, CFrame.new(p), { scale = rng:NextNumber(1.4, 1.9), palette = "otono" })
		end)
	end
	backForest(b, rng, taken, 12, function(p)
		bdecor("arbol_otono", group, CFrame.new(p), { scale = rng:NextNumber(1.5, 2), palette = "otono", detail = 1 })
	end)
end

-- EL JARDIN DE BAMBU: torii a la entrada, jardin zen, estanque de carpas
-- con puente, pagoda al fondo, cerezos y bambuzales.
function SCENE.bambu(group, b, rng, taken)
	do
		local k = lmKit(group, "torii")
		bdecor("torii", group, k.at(0, 0, 0), { scale = 2.2, yaw = 0 })
	end
	do
		local k = lmKit(group, "zen")
		k.box("ZenBorder", Vector3.new(28, 0.6, 20), 0, 0.3, 0, rgb(112, 106, 98), Enum.Material.Slate, true)
		k.box("ZenSand", Vector3.new(26.6, 0.4, 18.6), 0, 0.5, 0, rgb(206, 196, 174), Enum.Material.Sand, true)
		for row = -3, 3 do
			k.box("ZenRake", Vector3.new(26, 0.06, 0.25), 0, 0.72, row * 2.4, rgb(184, 174, 152), Enum.Material.Sand)
		end
		for _, p in ipairs({ { -7, -2, 1.4 }, { 5, 3, 1.1 }, { 9, -4, 0.8 } }) do
			bdecor("roca", group, k.at(p[1], 0.6, p[2]), { scale = p[3], palette = "sakura", detail = 1 })
		end
		bdecor("arbol_viento", group, k.at(-16, 0, 0), { scale = 1.6, palette = "sakura" })
	end
	-- La pagoda: tres pisos de revoque con postes de madera oscura, tejados
	-- de pizarra que vuelan y remate de bronce en cubos (fase 8: antes
	-- paredes blancas, tejados rojos y aguja dorada).
	do
		local k = lmKit(group, "pagoda")
		local wall, post = rgb(204, 192, 170), rgb(70, 46, 34)
		local roof = rgb(62, 62, 66)
		local bronze = rgb(150, 116, 66)
		k.box("PagodaBase", Vector3.new(14, 1.2, 14), 0, 0.6, 0, rgb(140, 134, 126), Enum.Material.Slate, true)
		for i = 0, 2 do
			local s = 10 - i * 2.4
			local y = 1.2 + i * 5.2
			k.box("PagodaFloor", Vector3.new(s, 4, s), 0, y + 2, 0, wall, Enum.Material.Plaster, true)
			for _, x in ipairs({ -1, 1 }) do
				for _, z in ipairs({ -1, 1 }) do
					k.box("PagodaPost", Vector3.new(0.6, 4, 0.6), x * s / 2, y + 2, z * s / 2, post, Enum.Material.Wood)
				end
			end
			k.box("PagodaBeam", Vector3.new(s + 0.4, 0.5, s + 0.4), 0, y + 3.8, 0, post, Enum.Material.Wood)
			k.box("PagodaRoof", Vector3.new(s + 4.5, 0.6, s + 4.5), 0, y + 4.3, 0, roof, Enum.Material.Slate, true)
			k.box("PagodaRoofTop", Vector3.new(s + 2, 0.6, s + 2), 0, y + 4.9, 0, roof:Lerp(rgb(0, 0, 0), 0.15), Enum.Material.Slate)
			k.box("PagodaDoor", Vector3.new(2.2, 3, 0.2), 0, y + 1.7, s / 2 + 0.05, rgb(60, 40, 30), Enum.Material.Wood)
			local lamp = k.box("PagodaWindow", Vector3.new(1.4, 1.2, 0.15), 0, y + 2.4, -s / 2 - 0.05, rgb(232, 180, 116), Enum.Material.Neon)
			lamp.CastShadow = false
		end
		for i, s in ipairs({ 1.4, 1.1, 0.8, 0.5 }) do
			k.box("PagodaSpire", Vector3.new(s, 0.9, s), 0, 16.8 + i * 0.9, 0, bronze, Enum.Material.Metal)
		end
		for _, x in ipairs({ -8, 8 }) do
			bdecor("farol_japones", group, k.at(x, 0, 9), { scale = 1.3, yaw = 0 })
		end
	end
	-- Cerezos alrededor del lago y bambuzales a los lados.
	-- (21/11/2026, el dueño: "un lago más grande para los peces, algo bien
	-- grande y lindo") el lago de los koi (radio 22): cerezos en la orilla,
	-- piedras con musgo, faroles japoneses de piedra y nenúfares con flor
	local koi = Lobby.landmark("koi")
	-- (lo apartado por todo menos por el propio lago: su sitio, de radio 26,
	-- y los círculos de su agua tapaban la orilla y no salía nada)
	local cerca = {}
	for _, q in ipairs(taken) do
		if flatV(q[1] - koi).Magnitude > 20 then
			table.insert(cerca, q)
		end
	end
	local function libre(p, gap)
		return free(cerca, p, gap)
	end
	for i = 0, 8 do
		local a = i / 9 * math.pi * 2 + 0.4
		local p = koi + Vector3.new(math.cos(a), 0, math.sin(a)) * 29
		if libre(p, 4) then
			table.insert(cerca, { p, 3 })
			bdecor("cerezo", group, CFrame.new(p), { scale = rng:NextNumber(1.4, 1.8), palette = "sakura" })
			table.insert(taken, { p, 3 })
		end
	end
	for i = 0, 13 do
		local a = i / 14 * math.pi * 2 + rng:NextNumber(-0.12, 0.12)
		local p = koi + Vector3.new(math.cos(a), 0, math.sin(a)) * rng:NextNumber(23, 25)
		if libre(p, 1.5) then
			table.insert(cerca, { p, 1.5 })
			bdecor("roca_musgo", group, CFrame.new(p + Vector3.new(0, -0.4, 0)), { scale = rng:NextNumber(0.7, 1.2), palette = "sakura", detail = 1 })
			table.insert(taken, { p, 1.5 })
		end
	end
	for i = 0, 3 do
		local a = i / 4 * math.pi * 2 + 1.1
		local p = koi + Vector3.new(math.cos(a), 0, math.sin(a)) * 26.5
		if libre(p, 2) then
			table.insert(cerca, { p, 2 })
			local mira = CFrame.lookAt(p, Vector3.new(koi.X, p.Y, koi.Z))
			bdecor("farol_japones", group, mira, { scale = 1.25, yaw = 0 })
			table.insert(taken, { p, 2 })
		end
	end
	do
		local hoja, flor = rgb(78, 122, 70), rgb(236, 170, 186)
		local nenufares = Instance.new("Model")
		nenufares.Name = "Nenufares"
		nenufares.Parent = group
		for _ = 1, 16 do
			local a, r = rng:NextNumber(0, math.pi * 2), rng:NextNumber(5, 18)
			local p = koi + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
			local d = rng:NextNumber(1.6, 2.6)
			local h = Instance.new("Part")
			h.Name = "Nenufar"
			h.Shape = Enum.PartType.Cylinder
			h.Size = Vector3.new(0.12, d, d)
			h.CFrame = CFrame.new(p.X, Lobby.WATER_Y + 0.06, p.Z) * CFrame.Angles(0, rng:NextNumber(0, 6.28), math.rad(90))
			h.Color = hoja
			h.Material = Enum.Material.Grass
			h.Anchored, h.CanCollide, h.CanQuery, h.CastShadow = true, false, false, false
			h:SetAttribute("Atravesable", true)
			h.Parent = nenufares
			if rng:NextNumber() < 0.5 then
				local f = Instance.new("Part")
				f.Name = "NenufarFlor"
				f.Size = Vector3.new(0.6, 0.35, 0.6)
				f.CFrame = CFrame.new(p.X + 0.2, Lobby.WATER_Y + 0.3, p.Z) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
				f.Color = flor
				f.Material = Enum.Material.SmoothPlastic
				f.Anchored, f.CanCollide, f.CanQuery, f.CastShadow = true, false, false, false
				f:SetAttribute("Atravesable", true)
				f.Parent = nenufares
			end
		end
	end
	for _, g in ipairs({ { -19, 330, 12, 8 }, { 19, 340, 12, 8 }, { -20, 410, 12, 7 }, { 19, 440, 10, 6 } }) do
		grove(b, rng, taken, g[1], g[2], g[3], g[4], 4.5, function(p)
			bdecor("bambu", group, CFrame.new(p), { scale = rng:NextNumber(1.3, 1.8), detail = 1 })
		end)
	end
	backForest(b, rng, taken, 11, function(p)
		bdecor("bambu", group, CFrame.new(p), { scale = rng:NextNumber(1.6, 2.1), detail = 1 })
	end)
end

-- LA SELVA: templo escalonado al fondo del camino, laguna con cascada y
-- palmeras en bosquecillos.
-- Donde cae la cascada (al fondo de su laguna): lo usa biomes() para
-- apartarlo antes de decorar las orillas.
local function fallsSpot()
	local f = Lobby.landmark("falls")
	local out = flatV(f - Lobby.ORIGIN).Unit
	return f + out * 17, f, out
end
function SCENE.selva(group, b, rng, taken)
	do
		local k = lmKit(group, "temple")
		local stone, moss = rgb(150, 146, 132), rgb(86, 116, 70)
		for i = 0, 3 do
			local s = 30 - i * 6.5
			k.box("TempleTier", Vector3.new(s, 4, s), 0, 2 + i * 4, 0, i % 2 == 0 and stone or stone:Lerp(moss, 0.35), Enum.Material.Cobblestone, true)
		end
		k.box("TempleTop", Vector3.new(7, 5, 7), 0, 18.5, 0, stone, Enum.Material.Cobblestone, true)
		k.box("TempleDoor", Vector3.new(2.6, 3.4, 0.4), 0, 18.4, 3.6, rgb(40, 36, 32))
		for i = 0, 7 do
			k.box("TempleStair", Vector3.new(5, 0.9, 2.4), 0, 0.45 + i * 2, 15 - i * 3, stone, Enum.Material.Cobblestone, true)
		end
		for _ = 1, 12 do
			local x, y = rng:NextNumber(-13, 13), rng:NextNumber(1, 14)
			k.box("Vine", Vector3.new(0.4, rng:NextNumber(3, 7), 0.4), x, y, 15.1 - math.floor(y / 4) * 3.2, moss, Enum.Material.Grass)
		end
		for _, x in ipairs({ -6, 6 }) do
			pathLamp(group, k.at(x, 0, 17).Position, 0, "antorcha")
		end
	end
	-- La cascada cae a la laguna desde una roca alta al fondo (mirando al
	-- agua: antes salia girada al azar).
	do
		local back, f, out = fallsSpot()
		bdecor("cascada", group, CFrame.lookAt(back, f), { scale = 2.2, palette = "tropical", yaw = 0 })
		for _, s in ipairs({ -1, 1 }) do
			local side = Vector3.new(-out.Z, 0, out.X)
			bdecor("roca_musgo", group, CFrame.new(back + side * s * 11 + out * 2), { scale = 2.4, palette = "tropical" })
		end
	end
	for _, g in ipairs({ { -18, 350, 16, 9 }, { 17, 350, 16, 9 }, { 18, 425, 14, 7 }, { -4, 452, 12, 5 }, { -8, 330, 10, 5 }, { 10, 330, 10, 5 } }) do
		-- (21/11/2026, el dueño quería la selva viva: las palmeras sueltas
		-- parecían árboles secos) sobre todo ÁRBOLES DE SELVA, alguna palmera
		grove(b, rng, taken, g[1], g[2], g[3], g[4], 7, function(p)
			if rng:NextNumber() < 0.7 then
				BiomasVida.arbolSelva({ kit = kit }, group, p, rng:NextNumber(13, 19), rng)
			else
				blockPalm(group, p, rng:NextNumber(12, 18), rng)
			end
		end)
	end
	backForest(b, rng, taken, 10, function(p)
		BiomasVida.arbolSelva({ kit = kit }, group, p, rng:NextNumber(16, 22), rng)
	end)
end

-- EL LEJANO OESTE: una calle con el saloon y la tienda enfrente, depósito
-- de agua, carreta, rancho con su valla, abrevadero, y al fondo mesetas.
local function facade(group, k, name, title, color, w)
	k.box(name, Vector3.new(w, 10, 12), 0, 5, 0, color, Enum.Material.WoodPlanks, true)
	local front = k.box(name .. "Front", Vector3.new(w + 2, 4, 0.8), 0, 12, 6.2, color:Lerp(rgb(0, 0, 0), 0.25), Enum.Material.WoodPlanks, true)
	headerSign(front, title, rgb(226, 200, 150), Enum.NormalId.Back)
	k.box("Porch", Vector3.new(w + 2, 0.6, 5), 0, 0.3, 8.5, rgb(104, 70, 46), Enum.Material.WoodPlanks, true)
	k.box("PorchRoof", Vector3.new(w + 2, 0.4, 5.4), 0, 6.6, 8.6, rgb(104, 70, 46), Enum.Material.WoodPlanks)
	for _, x in ipairs({ -w / 2, -w / 6, w / 6, w / 2 }) do
		k.box("PorchPost", Vector3.new(0.5, 6, 0.5), x, 3.5, 10.8, rgb(104, 70, 46), Enum.Material.WoodPlanks)
	end
	for _, s in ipairs({ -1, 1 }) do
		k.box("Window", Vector3.new(3, 2.6, 0.2), s * w * 0.3, 4.5, 6.1, rgb(232, 180, 116), Enum.Material.Neon).CastShadow = false
	end
	k.box("Door", Vector3.new(2.6, 4.4, 0.2), 0, 2.5, 6.1, rgb(80, 54, 36), Enum.Material.Wood)
end
function SCENE.oeste(group, b, rng, taken)
	local street = bp(b, 0, 366)
	do
		local k = lmKit(group, "saloon", street)
		facade(group, k, "Saloon", "SALOON", rgb(150, 104, 70), 20)
	end
	do
		local k = lmKit(group, "store", street)
		facade(group, k, "Store", "TIENDA", rgb(128, 96, 72), 16)
	end
	-- El deposito de agua: duelas en octogono con aros de hierro y tejado
	-- en dos pisos (fase 8: antes un cilindro).
	do
		local k = lmKit(group, "tower")
		local wood = rgb(104, 70, 46)
		for _, p in ipairs({ { -2.5, -2.5 }, { 2.5, -2.5 }, { -2.5, 2.5 }, { 2.5, 2.5 } }) do
			k.box("TowerLeg", Vector3.new(0.6, 12, 0.6), p[1], 6, p[2], wood, Enum.Material.Wood, true)
		end
		for _, y in ipairs({ 4, 8 }) do
			k.box("TowerBraceX", Vector3.new(5.6, 0.3, 0.3), 0, y, 2.5, wood, Enum.Material.Wood)
			k.box("TowerBraceX", Vector3.new(5.6, 0.3, 0.3), 0, y, -2.5, wood, Enum.Material.Wood)
			k.box("TowerBraceZ", Vector3.new(0.3, 0.3, 5.6), 2.5, y, 0, wood, Enum.Material.Wood)
			k.box("TowerBraceZ", Vector3.new(0.3, 0.3, 5.6), -2.5, y, 0, wood, Enum.Material.Wood)
		end
		k.box("TowerDeck", Vector3.new(7, 0.5, 7), 0, 12.25, 0, wood, Enum.Material.WoodPlanks, true)
		octo(k, "WaterTank", Vector3.new(7.2, 7, 7.2), k.at(0, 16, 0), rgb(150, 104, 68), Enum.Material.WoodPlanks, true)
		for _, y in ipairs({ 14, 18 }) do
			octo(k, "TankBand", Vector3.new(7.5, 0.35, 7.5), k.at(0, y, 0), rgb(56, 52, 54), Enum.Material.Metal)
		end
		octo(k, "TankRoof", Vector3.new(8.2, 0.7, 8.2), k.at(0, 19.85, 0), wood, Enum.Material.WoodPlanks)
		octo(k, "TankRoof", Vector3.new(5, 0.7, 5), k.at(0, 20.55, 0), wood:Lerp(rgb(0, 0, 0), 0.15), Enum.Material.WoodPlanks)
	end
	do
		local k = lmKit(group, "wagon", street)
		k.box("Wagon", Vector3.new(4, 2, 8), 0, 2.4, 0, rgb(150, 104, 68), Enum.Material.WoodPlanks, true)
		for _, z in ipairs({ -3, 3 }) do
			for _, x in ipairs({ -2.3, 2.3 }) do
				k.cyl("WagonWheel", 0.4, 3.2, x, 1.6, z, rgb(96, 66, 44), Enum.Material.Wood).CFrame = k.at(x, 1.6, z)
			end
		end
		for i = -1, 1 do
			k.box("WagonCover", Vector3.new(4.4, 3, 2.4), 0, 4.6, i * 2.6, rgb(206, 194, 170), Enum.Material.Fabric)
		end
	end
	do
		local k = lmKit(group, "ranch")
		corralFence(k, 32, 28, rgb(124, 88, 58), 5)
	end
	for _, p in ipairs({ { -15, 452, "meseta", 1.3 }, { 6, 456, "arco_roca", 1.6 }, { 20, 456, "pilar_roca", 1.8 }, { -20, 380, "pilar_roca", 1.2 } }) do
		local at = bp(b, p[1], p[2])
		bdecor(p[3], group, CFrame.new(at), { scale = p[4], palette = "desierto" })
		table.insert(taken, { at, 14 })
	end
	for _, g in ipairs({ { -17, 340, 12, 5 }, { 17, 345, 12, 5 }, { 8, 440, 10, 4 } }) do
		grove(b, rng, taken, g[1], g[2], g[3], g[4], 7, function(p)
			bdecor(rng:NextNumber() < 0.6 and "saguaro" or "nopal", group, CFrame.new(p), { scale = rng:NextNumber(1.3, 1.8), palette = "desierto" })
		end)
	end
end

-- EL DESIERTO: oasis con palmeras en corro y jaimas, piramide grande al
-- fondo, dunas detras y cactus en grupos.
function SCENE.desierto(group, b, rng, taken)
	do
		local k = lmKit(group, "pyramid")
		prism(group, rgb(200, 174, 124), k.at(0, 0, 0), 38, 28, 38)
		prism(group, rgb(184, 158, 110), k.at(0, 0, 0) * CFrame.Angles(0, math.rad(90), 0), 38, 28, 38)
		k.box("PyramidDoor", Vector3.new(3, 4, 0.4), 0, 2, 19.2, rgb(60, 46, 30))
		for _, x in ipairs({ -6, 6 }) do
			k.box("Obelisk", Vector3.new(1.4, 9, 1.4), x, 4.5, 24, rgb(196, 170, 122), Enum.Material.Sandstone, true)
			k.box("ObeliskTip", Vector3.new(1, 1, 1), x, 9.4, 24, rgb(166, 132, 74), Enum.Material.Metal).CFrame = k.at(x, 9.4, 24) * CFrame.Angles(math.rad(45), 0, math.rad(45))
		end
	end
	do
		local o = Lobby.landmark("oasis")
		for i = 0, 6 do
			local a = i / 7 * math.pi * 2 + 0.3
			local p = o + Vector3.new(math.cos(a), 0, math.sin(a)) * 14.5
			blockPalm(group, Vector3.new(p.X, BY, p.Z), rng:NextNumber(11, 15), rng)
			table.insert(taken, { p, 3 })
		end
	end
	-- Las jaimas, de lona, mirando a su fogata.
	do
		local k = lmKit(group, "tents")
		local fire = k.at(1, 0, 5).Position
		bdecor("fogata", group, CFrame.new(fire), { scale = 1.2 })
		for _, t in ipairs({ { -5, 0, 1.25 }, { 6, -3, 1.05 } }) do
			local at = k.at(t[1], 0, t[2]).Position
			canvasTent(group, CFrame.lookAt(at, Vector3.new(fire.X, at.Y, fire.Z)), rgb(176, 150, 112), t[3])
		end
	end
	-- Las dunas: montones de arena de terreno al fondo, sin tapar nada (antes
	-- una se comia el portal de los noobs).
	for i = 0, 6 do
		local p = bp(b, -18 + i * 6, 452 + (i % 2) * 6)
		local radius = rng:NextNumber(9, 13)
		if free(taken, p, radius - 4) then
			tfill("FillBall", Vector3.new(p.X, BY - 6, p.Z), radius, Enum.Material.Sand)
			table.insert(taken, { p, 10 })
		end
	end
	for _, g in ipairs({ { 18, 345, 12, 5 }, { -19, 345, 10, 4 }, { 2, 418, 10, 4 } }) do
		grove(b, rng, taken, g[1], g[2], g[3], g[4], 6, function(p)
			local roll = rng:NextNumber()
			bdecor(roll < 0.4 and "saguaro" or roll < 0.75 and "cactus_bola" or "nopal", group, CFrame.new(p), { scale = rng:NextNumber(1.2, 1.7), palette = "desierto" })
		end)
	end
end

-- LA SABANA: charca en medio con orilla de barro, acacias repartidas a
-- proposito, la gran roca, termiteros y matas de hierba alta.
function SCENE.sabana(group, b, rng, taken)
	-- Las acacias: tronco que se abre en dos ramas y copa plana de dos
	-- pisos de cubos (fase 8: antes discos).
	for _, p in ipairs(Lobby.acaciaSpots()) do
		local ka = kit(group, p, Vector3.new(1, 0, 0))
		local h = rng:NextNumber(10, 13)
		local bark = rgb(104, 82, 62)
		local trunk = ka.box("AcaciaTrunk", Vector3.new(1.3, h * 0.75, 1.3), 0, h * 0.375, 0, bark, Enum.Material.Wood, true)
		trunk.CFrame = ka.at(0, h * 0.375, 0) * CFrame.Angles(0, 0, math.rad(rng:NextNumber(-5, 5)))
		for _, s in ipairs({ -1, 1 }) do
			local br = ka.box("AcaciaBranch", Vector3.new(0.8, h * 0.4, 0.8), 0, 0, 0, bark, Enum.Material.Wood)
			br.CFrame = ka.at(s * 1.5, h * 0.82, 0) * CFrame.Angles(0, 0, s * math.rad(-38))
		end
		local yaw = rng:NextNumber(0, math.pi)
		local w1, w2 = rng:NextNumber(15, 19), rng:NextNumber(9, 12)
		local top = ka.box("AcaciaTop", Vector3.new(w1, 1.6, w1 * 0.8), 0, h + 0.6, 0, rgb(100, 120, 68), Enum.Material.Grass)
		top.CFrame = ka.at(0, h + 0.6, 0) * CFrame.Angles(0, yaw, 0)
		local top2 = ka.box("AcaciaTop2", Vector3.new(w2, 1.2, w2 * 0.85), 0, h + 1.8, 0, rgb(110, 128, 72), Enum.Material.Grass)
		top2.CFrame = ka.at(rng:NextNumber(-2, 2), h + 1.8, rng:NextNumber(-2, 2)) * CFrame.Angles(0, yaw + 0.4, 0)
		table.insert(taken, { p, 6 })
	end
	do
		local k = lmKit(group, "bigRock")
		local rock = rgb(156, 140, 120)
		k.box("BigRock", Vector3.new(22, 11, 15), 0, 5.5, 0, rock, Enum.Material.Slate, true).CFrame = k.at(0, 5.5, 0) * CFrame.Angles(0, 0.2, math.rad(-8))
		k.box("BigRockTip", Vector3.new(15, 4, 8), 4, 11, 4, rock, Enum.Material.Slate, true).CFrame = k.at(4, 11, 5) * CFrame.Angles(0, 0.2, math.rad(-4))
	end
	for _, at in ipairs({ { 15, 360 }, { -17, 372 }, { 9, 446 } }) do
		local p = bp(b, at[1], at[2])
		local kt = kit(group, p, Vector3.new(1, 0, 0))
		local h = rng:NextNumber(3.5, 5)
		kt.box("Termite", Vector3.new(2.6, h, 2.6), 0, h / 2, 0, rgb(150, 112, 80), Enum.Material.Ground)
		kt.box("TermiteTop", Vector3.new(1.3, h * 0.5, 1.3), 0.3, h + h * 0.25, 0.2, rgb(150, 112, 80), Enum.Material.Ground)
		table.insert(taken, { p, 3 })
	end
	for _, g in ipairs({ { -10, 340, 14, 6 }, { 15, 400, 14, 6 }, { -18, 420, 10, 4 } }) do
		grove(b, rng, taken, g[1], g[2], g[3], g[4], 4, function(p)
			bdecor(rng:NextNumber() < 0.7 and "pasto_alto" or "espigas", group, CFrame.new(p), { scale = rng:NextNumber(1.4, 2), palette = "desierto", detail = 1 })
		end)
	end
	backForest(b, rng, taken, 26, function(p)
		bdecor("baobab", group, CFrame.new(p), { scale = rng:NextNumber(1.4, 1.8), palette = "desierto", detail = 1 })
	end)
end

-- EL INVIERNO: lago helado, un poblado de iglus, muñeco de nieve, bosque
-- de abetos nevados y cristales de hielo.
-- El iglu de bloques de nieve: una cupula en hiladas octogonales que se
-- estrechan (fase 8: antes una bola), con su tunel y la entrada.
local function igloo(group, k, size)
	local snow, seam = rgb(224, 228, 234), rgb(198, 204, 212)
	local R = size / 2
	local rows = 5
	local hRow = R / rows
	for i = 0, rows - 1 do
		local y = (i + 0.5) * hRow
		local w = 2 * math.sqrt(math.max(R * R - y * y, 1))
		octo(k, "Igloo", Vector3.new(w, hRow + 0.05, w), k.at(0, y, 0), i % 2 == 0 and snow or seam, Enum.Material.Snow, true)
	end
	octo(k, "Igloo", Vector3.new(R * 0.5, 0.4, R * 0.5), k.at(0, R + 0.1, 0), snow, Enum.Material.Snow, true)
	k.box("IglooTunnel", Vector3.new(size * 0.3, size * 0.25, size * 0.3), 0, size * 0.12, size * 0.53, snow, Enum.Material.Snow, true)
	k.box("IglooDoor", Vector3.new(size * 0.16, size * 0.17, 0.2), 0, size * 0.09, size * 0.68, rgb(50, 54, 62))
end
function SCENE.invierno(group, b, rng, taken)
	igloo(group, lmKit(group, "igloo"), 15)
	igloo(group, lmKit(group, "igloo2"), 11)
	do
		local k = lmKit(group, "frozenLake")
		for _, p in ipairs({ { -12, -8 }, { 13, 6 } }) do
			bdecor("iceberg", group, k.at(p[1], 0, p[2]), { scale = 0.6, palette = "nieve", detail = 1 })
		end
		bdecor("muneco_nieve", group, k.facing(-4, 0, 24), { scale = 1.7, palette = "nieve", yaw = 0 })
		for _, p in ipairs({ { 22, -4 }, { -22, 6 } }) do
			-- (21/11/2026: los de Decor salían rosas; ahora de hielo)
			BiomasVida.cristalesHielo({ kit = kit }, group, k.at(p[1], 0, p[2]).Position, Random.new(math.floor(p[1] * 7 + p[2] * 13)), 1.2)
		end
	end
	for _, g in ipairs({ { -18, 340, 14, 7 }, { 17, 345, 14, 7 }, { -5, 440, 14, 6 }, { 19, 430, 10, 4 } }) do
		grove(b, rng, taken, g[1], g[2], g[3], g[4], 7, function(p)
			blockFir(group, p, rng:NextNumber(11, 17), true, rng)
		end)
	end
	backForest(b, rng, taken, 9, function(p)
		blockFir(group, p, rng:NextNumber(14, 20), true, rng)
	end)
end

--[[
	LOS PORTALES DE LOS NOOBS, TEMATIZADOS (21/11/2026, el dueño: "y su portal
	tematizado con la zona"): madera y heno en la granja, troncos con hojas en
	el otoño, laca roja con dintel largo (como un torii) en el bambú, piedra
	con musgo y lianas en la selva, tablones con herradura en el oeste,
	arenisca con remate dorado en el desierto, madera con colmillos de marfil
	en la sabana, hielo con nieve en el invierno. Cada uno con su velo de color.
]]
local PORTAL_ESTILO = {
	granja = { c = rgb(126, 90, 60), mat = Enum.Material.WoodPlanks, remate = rgb(214, 184, 112), remateMat = Enum.Material.Grass, velo = rgb(150, 196, 120) },
	otono = { c = rgb(104, 76, 54), mat = Enum.Material.Wood, remate = rgb(196, 104, 52), remateMat = Enum.Material.Grass, velo = rgb(226, 150, 70) },
	bambu = { c = rgb(156, 54, 46), mat = Enum.Material.Wood, remate = rgb(40, 38, 42), remateMat = Enum.Material.Wood, velo = rgb(236, 176, 196), dintel = 10 },
	selva = { c = rgb(112, 122, 98), mat = Enum.Material.Cobblestone, remate = rgb(84, 120, 64), remateMat = Enum.Material.Grass, velo = rgb(96, 196, 156) },
	oeste = { c = rgb(132, 94, 64), mat = Enum.Material.WoodPlanks, remate = rgb(150, 150, 156), remateMat = Enum.Material.Metal, velo = rgb(236, 156, 84) },
	desierto = { c = rgb(204, 174, 124), mat = Enum.Material.Sandstone, remate = rgb(210, 170, 80), remateMat = Enum.Material.Metal, velo = rgb(246, 206, 112) },
	sabana = { c = rgb(140, 102, 66), mat = Enum.Material.Wood, remate = rgb(236, 228, 210), remateMat = Enum.Material.SmoothPlastic, velo = rgb(236, 184, 92) },
	invierno = { c = rgb(184, 214, 232), mat = Enum.Material.Ice, remate = rgb(236, 240, 246), remateMat = Enum.Material.Snow, velo = rgb(160, 212, 255), transp = 0.1 },
}
-- Los adornos de cada portal (en su marco f: x a lo ancho, z hacia el parque).
local function portalAdornos(pm, f, id, est)
	local function pieza(size, cf, color, mat)
		local p = Scenery.block(pm, f.Position, size, color, 0, mat)
		p.CFrame = f * cf
		return p
	end
	if id == "granja" then
		for _, s in ipairs({ -1, 1 }) do
			pieza(Vector3.new(2.6, 1.8, 1.6), CFrame.new(s * 5.4, 0.9, 0.6), rgb(214, 184, 112), Enum.Material.Fabric)
		end
		pieza(Vector3.new(3.4, 0.9, 0.2), CFrame.new(0, 9.6, -0.81), rgb(150, 112, 74), Enum.Material.WoodPlanks)
	elseif id == "otono" then
		for x = -3.5, 3.5, 1.75 do
			pieza(Vector3.new(1.6, 0.6, 1.8), CFrame.new(x, 9.25, 0) * CFrame.Angles(0, x * 0.3, 0.1), (x > 0 and rgb(196, 104, 52) or rgb(214, 160, 70)), Enum.Material.Grass)
		end
		pieza(Vector3.new(1, 1, 1), CFrame.new(-4.2, 0.5, 1.2), rgb(214, 126, 50), Enum.Material.SmoothPlastic)
	elseif id == "bambu" then
		pieza(Vector3.new(11, 0.6, 2), CFrame.new(0, 9.3, 0), rgb(40, 38, 42), Enum.Material.Wood)
		pieza(Vector3.new(7, 0.6, 1.3), CFrame.new(0, 6.6, 0), rgb(156, 54, 46), Enum.Material.Wood)
	elseif id == "selva" then
		for _, x in ipairs({ -3.4, -2.6, -0.6, 1.4, 2.8 }) do
			local l = 2 + math.abs(x) * 0.5
			pieza(Vector3.new(0.25, l, 0.25), CFrame.new(x, 7.8 - l / 2, -0.85), rgb(76, 110, 60), Enum.Material.Grass)
		end
		pieza(Vector3.new(8.4, 0.5, 1.9), CFrame.new(0, 9.15, 0), rgb(84, 120, 64), Enum.Material.Grass)
	elseif id == "oeste" then
		local h = pieza(Vector3.new(1.4, 1.6, 0.25), CFrame.new(0, 9.7, -0.82), rgb(150, 150, 156), Enum.Material.Metal)
		h.Name = "Herradura"
		for _, s in ipairs({ -1, 1 }) do
			pieza(Vector3.new(0.3, 3.5, 0.3), CFrame.new(s * 4.3, 2.6, 0) * CFrame.Angles(0, 0, s * 0.5), rgb(118, 84, 56), Enum.Material.Wood)
		end
	elseif id == "desierto" then
		pieza(Vector3.new(3.2, 1, 0.2), CFrame.new(0, 7.2, -0.81), rgb(160, 120, 70), Enum.Material.Sandstone)
		for _, s in ipairs({ -1, 1 }) do
			pieza(Vector3.new(1.8, 0.6, 1.8), CFrame.new(s * 3, 8.3, 0), rgb(196, 166, 116), Enum.Material.Sandstone)
		end
	elseif id == "sabana" then
		for _, s in ipairs({ -1, 1 }) do
			local t = pieza(Vector3.new(0.5, 3.2, 0.5), CFrame.new(s * 3, 9.5, 0) * CFrame.Angles(0, 0, -s * 0.5), rgb(236, 228, 210), Enum.Material.SmoothPlastic)
			t.Name = "Colmillo"
		end
		pieza(Vector3.new(8.4, 0.6, 2.2), CFrame.new(0, 9.25, 0), rgb(196, 168, 104), Enum.Material.Grass)
	elseif id == "invierno" then
		pieza(Vector3.new(8.6, 0.6, 2), CFrame.new(0, 9.25, 0), rgb(236, 240, 246), Enum.Material.Snow)
		for _, x in ipairs({ -3, -1.4, 0.6, 2.4 }) do
			local l = 0.8 + (x + 3) % 1.3
			local c = pieza(Vector3.new(0.3, l, 0.3), CFrame.new(x, 7.8 - l / 2, -0.82), rgb(214, 234, 246), Enum.Material.Ice)
			c.Transparency = 0.15
		end
	end
end

local function biomes(model)
	local group = Instance.new("Model")
	group.Name = "Biomes"
	group.Parent = model
	-- El terreno (en Lune no hay: entonces solo se arman las piezas).
	TERRAIN = nil
	pcall(function()
		local t = workspace:FindFirstChildOfClass("Terrain")
		t:FillBlock(CFrame.new(0, -4000, 0), Vector3.new(4, 4, 4), Enum.Material.Air)
		TERRAIN = t
		for _, c in ipairs(TERRAIN_COLORS) do
			t:SetMaterialColor(c[1], c[2])
		end
	end)
	for i, b in ipairs(Lobby.BIOMES) do
		local bg = Instance.new("Model")
		bg.Name = "Biome_" .. b.id
		bg.Parent = group
		local rng = Random.new(7000 + i * 31)
		local taken = {}
		-- Lo que apartan los sitios.
		for name, l in pairs(Lobby.LANDMARKS) do
			if l[1] == b.id and l[4] > 0 then
				table.insert(taken, { Lobby.landmark(name), l[4] })
			end
		end
		-- (Fase 8) los sitios, aparte: ni faroles ni bancas dentro de ellos.
		local sites = table.clone(taken)
		biomeGround(b)
		-- Primero los caminos (sabiendo donde ira el agua), luego el agua
		-- (que corta el camino donde lo cruza) y al final los puentes encima.
		-- (Al reves, el camino tapaba el arroyo y quedaba una raya de agua.)
		local circles = {}
		for _, l in ipairs(Lobby.LAGOONS) do
			if l[1] == b.id then
				for _, c in ipairs(lagoonCircles(b, l)) do
					table.insert(circles, c)
				end
			end
		end
		-- El agua donde no van faroles: las lagunas y (fase 8) el arroyo
		-- entero, apartado a lo largo para que nada caiga dentro (antes solo
		-- se apartaba su punto medio y habia faroles, bancas y arboles en el).
		local wet = table.clone(circles)
		if b.id == "otono" then
			local a1, a2 = creekLine(b)
			b.creek = { a1, a2 }
			local n = math.ceil(flatV(a2 - a1).Magnitude / 4)
			for k = 0, n do
				local p = a1:Lerp(a2, k / n)
				table.insert(wet, { p, 6 })
				table.insert(taken, { p, 8 })
			end
		end
		-- La cascada de la selva, apartada antes de decorar las orillas.
		if b.id == "selva" then
			table.insert(taken, { (fallsSpot()), 10 })
		end
		local segs = trails(bg, b, taken, wet, sites)
		for _, l in ipairs(Lobby.LAGOONS) do
			if l[1] == b.id then
				lagoon(bg, b, l, rng, taken)
			end
		end
		-- El portal de los noobs, pegado al borde (antes que los arboles):
		-- (fase 8) arco de piedra con remates de bronce y un velo violeta
		-- apagado, sin gemas de neon.
		do
			local f = Lobby.noobPortal(b.id)
			table.insert(taken, { f.Position, 7 })
			local pm = Instance.new("Model")
			pm.Name = "NoobPortal"
			pm.Parent = bg
			-- (21/11/2026, el dueño: "y su portal tematizado con la zona") cada
			-- zona, su portal: material y color de los pilares, el remate, el
			-- velo y unos adornos (ver PORTAL_ESTILO y portalAdornos)
			local est = PORTAL_ESTILO[b.id]
			local stone, stoneD, bronze = est.c, est.c:Lerp(rgb(0, 0, 0), 0.18), est.remate
			for _, s in ipairs({ -1, 1 }) do
				local base = Scenery.block(pm, f.Position, Vector3.new(2, 1, 2), stoneD, 0, est.mat)
				base.CFrame = f * CFrame.new(s * 3, 0.5, 0)
				local pillar = Scenery.block(pm, f.Position, Vector3.new(1.4, 8, 1.4), stone, 0, est.mat)
				pillar.CanCollide = true
				pillar.Transparency = est.transp or 0
				pillar.CFrame = f * CFrame.new(s * 3, 4, 0)
				local cap = Scenery.block(pm, f.Position, Vector3.new(0.8, 0.8, 0.8), bronze, 0, est.remateMat or Enum.Material.Metal)
				cap.CFrame = f * CFrame.new(s * 3, 9.4, 0)
			end
			local top = Scenery.block(pm, f.Position, Vector3.new(est.dintel or 8, 1.2, 1.6), stone, 0, est.mat)
			top.CanCollide = true
			top.Transparency = est.transp or 0
			top.CFrame = f * CFrame.new(0, 8.4, 0)
			local key = Scenery.block(pm, f.Position, Vector3.new(1.2, 1.4, 1.8), stoneD, 0, est.mat)
			key.CFrame = f * CFrame.new(0, 8.5, 0)
			portalAdornos(pm, f, b.id, est)
			local swirl = Scenery.block(pm, f.Position, Vector3.new(0.3, 7.2, 4.8), est.velo, 0, Enum.Material.Neon)
			swirl.Shape = Enum.PartType.Cylinder
			swirl.Name = "PortalSwirl"
			swirl.Transparency = 0.45
			swirl.CastShadow = false
			swirl.CFrame = f * CFrame.new(0, 4, 0) * CFrame.Angles(0, math.rad(90), 0)
			local sparkles = Instance.new("ParticleEmitter")
			sparkles.Texture = "rbxasset://textures/particles/sparkles_main.dds"
			sparkles.Color = ColorSequence.new(rgb(240, 236, 230), est.velo)
			sparkles.Size = NumberSequence.new(0.4, 0)
			sparkles.Lifetime = NumberRange.new(1, 1.6)
			sparkles.Rate = 8
			sparkles.Speed = NumberRange.new(0.8, 2)
			sparkles.LightEmission = 0.6
			sparkles.Parent = swirl
			local light = Instance.new("PointLight")
			light.Color = est.velo
			light.Range = 12
			light.Brightness = 0.8
			light.Parent = swirl
		end
		-- (22/11/2026) EL PUEBLITO de la zona, en la franja nueva del fondo
		-- (PueblosZonas), antes que las escenas y los árboles: lo demás se
		-- aparta de él
		do
			local okP, errP = pcall(PueblosZonas.construir, bg, b, i, taken, segs, circles, {
				bp = bp, flatV = flatV, kit = kit, facade = facade, tfill = TERRAIN and tfill or nil,
				pathLamp = pathLamp, LAMP_STYLE = LAMP_STYLE, free = free,
			}, Lobby, BiomasVida.SITIOS)
			if not okP then
				warn("PueblosZonas " .. b.id .. ": " .. tostring(errP))
			end
		end
		CUR_GROUP = bg
		SCENE[b.id](bg, b, rng, taken)
		-- Puentes donde un camino cruza agua (el estanque de las carpas, el
		-- arroyo del otoño...).
		for _, s in ipairs(segs) do
			local at, dir, len = crossing(s[1], s[2], circles)
			if at then
				bridge(bg, at, dir, len, 6, b.id == "bambu" and "rojo" or nil)
			end
			if b.creek then
				-- El arroyo es un tramo recto: se cruza donde se corten.
				local p1, p2 = s[1], s[2]
				local q1, q2 = b.creek[1], b.creek[2]
				local r = flatV(p2 - p1)
				local sv = flatV(q2 - q1)
				local den = r.X * sv.Z - r.Z * sv.X
				if math.abs(den) > 1e-3 then
					local qp = flatV(q1 - p1)
					local t = (qp.X * sv.Z - qp.Z * sv.X) / den
					local u = (qp.X * r.Z - qp.Z * r.X) / den
					if t > 0 and t < 1 and u > 0 and u < 1 then
						local hit = p1 + r * t
						bridge(bg, Vector3.new(hit.X, BY, hit.Z), r, 12, 6)
					end
				end
			end
		end
		-- Bosquecillos de relleno en los huecos grandes que quedan (sin tocar
		-- caminos, sitios ni agua). (Fase 8: los prados de flores y las matas
		-- de los caminos, fuera: el claro queda con el pasto del terreno.)
		for _ = 1, EXTRA_GROVES[b.id] do
			for _ = 1, 20 do
				local p = Lobby.biomeSpot(b.id, rng, 22)
				if free(taken, p, 16) then
					local d = flatV(p - Lobby.ORIGIN)
					local deg = math.deg(math.atan2(d.Z, d.X)) - b.angle
					grove(b, rng, taken, deg, d.Magnitude, 11, rng:NextInteger(4, 6), 8, function(q)
						TREES_OF[b.id](bg, q, rng)
					end)
					break
				end
			end
		end
		-- (21/11/2026) LO NUEVO de cada zona, en los huecos del centro
		-- (BiomasVida: escenas, túneles, ruinas...), sin pisar nada de lo de antes
		do
			local okV, errV = pcall(BiomasVida.construir, bg, b, i, taken, {
				bp = bp, flatV = flatV, free = free, kit = kit, bdecor = bdecor, grove = grove,
				trees = TREES_OF, facade = facade, canvasTent = canvasTent, farmCabin = farmCabin, prism = prism,
				hayBale = hayBale, blockFir = blockFir, tfill = TERRAIN and tfill or nil,
			}, Lobby)
			if not okV then
				warn("BiomasVida " .. b.id .. ": " .. tostring(errV))
			end
		end
		CUR_GROUP = nil
		borderRow(bg, b, rng)
	end
end

----------------------------------------------------------------------
-- El seto con las puertas de las zonas
----------------------------------------------------------------------

-- El marco de la puerta de una zona: en el seto, z hacia el parque.
function Lobby.gateFrame(id)
	local b = Lobby.BIOME_BY_ID[id]
	local p = Lobby.polar(b.angle, Lobby.FENCE_R, Lobby.GRASS_TOP or -0.25)
	local t = ((Lobby.ORIGIN - p) * Vector3.new(1, 0, 1)).Unit
	return CFrame.fromMatrix(p, Vector3.yAxis:Cross(t), Vector3.yAxis, t)
end
Lobby.GATE_HALF = 7 -- media anchura del hueco de la puerta
Lobby.DOOR_W = 7

--[[
	LOS MUROS ENTRE ZONAS (21/11/2026, el dueño: "entre cada zona, coloca un
	muro bonito y tematizado que las separe, porque son zonas que se irán
	desbloqueando mientras pasas canciones. Cada muro con su puerta
	estilizada. Solo dame permiso a mí que se me abran"). Ocho muros rectos,
	del seto del parque a los peñascos, en el borde entre una zona y la
	siguiente. Cada cara viste el estilo de su zona (tablones de granero,
	piedra de otoño, encalado con tejas en el bambú, adobe, hielo...). En
	medio, una puerta de dos hojas entre dos torres, con el nombre de la
	zona a la que se entra. Las hojas están cerradas para todos; el cliente
	del dueño (LobbyGates) las abre al acercarse.
	`door`: a qué distancia del centro del parque está la puerta;
	`half`: media anchura del hueco; `from`/`to`: dónde empieza y acaba.
]]
Lobby.ZONE_WALL = { door = 383, half = 6, from = Lobby.FENCE_R + 1.5, to = Lobby.GROUND_RADIUS - 5 }

--[[
	QUIÉN ENTRA A LAS ZONAS (21/11/2026, el dueño: "que las paredes no
	permitan a los jugadores entrar a las zonas de cada bioma sin la
	autorización, que será a futuro al completar niveles, solo por las
	puertas; que no puedan saltar la pared ni nada"). Las zonas están
	CERRADAS para todos menos para el dueño (Config.editors). El servidor
	(ZonasService) pone a cada jugador el atributo "ZonasAbiertas": "*" =
	todas, o los ids separados por comas ("granja,otono"). Con eso:
	  - las puertas del seto y las de los muros solo se le abren a quien
	    tenga abierta la zona (LobbyGates);
	  - si alguien aparece dentro de una zona cerrada (un truco, un fallo),
	    el servidor lo devuelve al último sitio permitido (ZonasService).
	`ZONE_UNLOCK`: qué abre cada zona. A FUTURO, el nivel que hay que
	completar (lo decidirá el dueño: "zona = id del nivel"); vacío = cerrada.
]]
Lobby.ZONE_UNLOCK = {}
-- Las zonas abiertas de un jugador, como conjunto ({ granja = true } o
-- { ["*"] = true }), leídas de su atributo.
function Lobby.zonasAbiertas(player)
	local s = player and player:GetAttribute("ZonasAbiertas")
	local set = {}
	if type(s) == "string" then
		for id in string.gmatch(s, "[^,]+") do
			set[id] = true
		end
	end
	return set
end
function Lobby.puedeEntrarZona(set, id)
	return set["*"] == true or set[id] == true
end
--[[
	EL MAPA DE LO QUE NO SE PISA (21/11/2026, el dueño: "que los animales
	no atraviesen cosas"). Los animales solo esquivaban los sitios grandes y
	las lagunas: cruzaban troncos, rocas, faroles, bancas y casas. Ahora el
	servidor, al acabar de armar el lobby, mira cada pieza que está a la
	altura de un animal (de 0,7 a 3,5 por encima del suelo) y marca las
	casillas de 2x2 studs que tapa (con un margen). Lo guarda como texto en
	ReplicatedStorage.LobbyMapaFauna y LobbyFauna no elige un destino ni un
	camino que pase por una casilla marcada. Las copas de los árboles, los
	caminos y lo plano no cuentan; lo que lleva "Atravesable", tampoco.
]]
Lobby.MAPA = { celda = 2, lado = 620 }
local MAPA_ABC = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
function Lobby.mapaObstaculos(model)
	local M = Lobby.MAPA
	local n = math.floor(2 * M.lado / M.celda)
	local bits = buffer.create(n * n)
	local O = Lobby.ORIGIN
	local margen = 0.8
	for _, p in ipairs(model:GetDescendants()) do
		if p:IsA("BasePart") and (p.Transparency < 0.95 or p.CanCollide) and not p:GetAttribute("Atravesable") then
			local cf, s = p.CFrame, p.Size
			local g = Lobby.groundY(cf.Position)
			-- lo alto que llega la pieza (por sus 8 esquinas, girada o no)
			local rv, uv, lv = cf.RightVector * s.X / 2, cf.UpVector * s.Y / 2, cf.LookVector * s.Z / 2
			local ext = Vector3.new(math.abs(rv.X) + math.abs(uv.X) + math.abs(lv.X), math.abs(rv.Y) + math.abs(uv.Y) + math.abs(lv.Y), math.abs(rv.Z) + math.abs(uv.Z) + math.abs(lv.Z))
			local lo, hi = cf.Position.Y - ext.Y, cf.Position.Y + ext.Y
			if lo <= g + 3.5 and hi >= g + 0.7 and ext.X < 60 and ext.Z < 60 then
				local x0 = math.max(0, math.floor((cf.Position.X - ext.X - margen - O.X + M.lado) / M.celda))
				local x1 = math.min(n - 1, math.floor((cf.Position.X + ext.X + margen - O.X + M.lado) / M.celda))
				local z0 = math.max(0, math.floor((cf.Position.Z - ext.Z - margen - O.Z + M.lado) / M.celda))
				local z1 = math.min(n - 1, math.floor((cf.Position.Z + ext.Z + margen - O.Z + M.lado) / M.celda))
				local y = math.clamp(g + 1.5, lo, hi)
				for ix = x0, x1 do
					for iz = z0, z1 do
						local c = Vector3.new(O.X - M.lado + (ix + 0.5) * M.celda, y, O.Z - M.lado + (iz + 0.5) * M.celda)
						local l = cf:PointToObjectSpace(c)
						if math.abs(l.X) <= s.X / 2 + margen and math.abs(l.Z) <= s.Z / 2 + margen and math.abs(l.Y) <= s.Y / 2 + margen then
							buffer.writeu8(bits, iz * n + ix, 1)
						end
					end
				end
			end
		end
	end
	-- 6 casillas por letra
	local out = table.create(math.ceil(n * n / 6))
	local i = 0
	while i < n * n do
		local v = 0
		for k = 0, 5 do
			if i + k < n * n and buffer.readu8(bits, i + k) == 1 then
				v += 2 ^ k
			end
		end
		table.insert(out, string.sub(MAPA_ABC, v + 1, v + 1))
		i += 6
	end
	return table.concat(out)
end
-- Lee el texto del mapa: devuelve una función p -> true si está ocupado.
function Lobby.mapaLector(texto)
	local M = Lobby.MAPA
	local n = math.floor(2 * M.lado / M.celda)
	local val = {}
	for k = 1, 64 do
		val[string.byte(MAPA_ABC, k)] = k - 1
	end
	local bits = buffer.create(n * n)
	for j = 1, #texto do
		local v = val[string.byte(texto, j)] or 0
		if v > 0 then
			local base = (j - 1) * 6
			for k = 0, 5 do
				if bit32.btest(v, 2 ^ k) and base + k < n * n then
					buffer.writeu8(bits, base + k, 1)
				end
			end
		end
	end
	local O = Lobby.ORIGIN
	return function(p)
		local ix = math.floor((p.X - O.X + M.lado) / M.celda)
		local iz = math.floor((p.Z - O.Z + M.lado) / M.celda)
		if ix < 0 or iz < 0 or ix >= n or iz >= n then
			return false
		end
		return buffer.readu8(bits, iz * n + ix) == 1
	end
end

-- La zona de un punto contando también la franja entre el seto y el
-- anillo de las zonas (o nil si está en el parque o fuera del mapa).
function Lobby.zonaDelPunto(p)
	local d = (p - Lobby.ORIGIN) * Vector3.new(1, 0, 1)
	local r = d.Magnitude
	if r < Lobby.FENCE_R + 2.5 or r > Lobby.GROUND_RADIUS + 40 then
		return nil
	end
	local deg = math.deg(math.atan2(d.Z, d.X)) % 360
	return Lobby.BIOMES[math.floor(deg / 45) % 8 + 1]
end
-- El marco de la puerta del muro i (entre BIOMES[i] y el siguiente): x a lo
-- largo del muro (hacia fuera), z hacia la zona siguiente; en el suelo.
function Lobby.zoneWallFrame(i)
	local b = Lobby.BIOMES[i]
	local deg = b.angle + 22.5
	local a = math.rad(deg)
	local p = Lobby.polar(deg, Lobby.ZONE_WALL.door, Lobby.BIOME_Y)
	local out = Vector3.new(math.cos(a), 0, math.sin(a))
	local z = Vector3.new(-math.sin(a), 0, math.cos(a))
	return CFrame.fromMatrix(p, out, Vector3.yAxis, z)
end

--[[
	EL SETO alrededor del parque (09/10/2026, lo pidio el dueño: "que la
	zona del lobby este cerrada por una valla, con puertas grandes que se
	abren"): seto alto y recortado (11 de alto: no se salta ni desde la
	meseta de las zonas), con pilares de piedra y faroles cada pocos tramos.
	En cada zona, una PUERTA: dos torres con tejadito de su color, un arco
	con su nombre, y dos hojas de madera con herrajes que se abren hacia
	fuera al acercarte (las mueve el cliente: LobbyGates).
]]
-- (Fase 8, 04/11/2026: los colores de cada zona, apagados como el resto)
local GATE_COLORS = {
	granja = rgb(134, 60, 48), otono = rgb(160, 98, 54), bambu = rgb(140, 62, 50), selva = rgb(70, 110, 70),
	oeste = rgb(140, 90, 60), desierto = rgb(176, 146, 92), sabana = rgb(160, 132, 76), invierno = rgb(104, 128, 150),
}
local function parkFence(model)
	local group = Instance.new("Model")
	group.Name = "ParkFence"
	group.Parent = model
	local R = Lobby.FENCE_R
	-- (04/11/2026) seto de un verde menos vivo y piedra cálida, no blanca
	local hedgeC, stone = rgb(60, 104, 56), rgb(158, 150, 138)
	local gaps = {}
	for _, b in ipairs(Lobby.BIOMES) do
		table.insert(gaps, b.angle)
	end
	-- De torre a torre, tramos iguales que encajan justo (antes quedaba un
	-- hueco entre el seto y la puerta).
	local towerDeg = math.deg((Lobby.GATE_HALF + 4.8) / R)
	local count = 0
	for gi, g in ipairs(gaps) do
		local from = g + towerDeg
		local to = (gaps[gi + 1] or (gaps[1] + 360)) - towerDeg
		local n = math.max(1, math.floor((to - from) / 3))
		local step = (to - from) / n
		for j = 0, n - 1 do
			local deg = from + j * step
			local mid = deg + step / 2
			count += 1
			local a = Lobby.polar(mid, R, GRASS_TOP + 7)
			local len = 2 * math.pi * R * step / 360 + 0.6
			local hedge = Scenery.block(group, a, Vector3.new(len, 14, 3.4), hedgeC, 0, Enum.Material.Grass)
			hedge.Name = "Hedge"
			hedge.CanCollide = true
			hedge.CFrame = CFrame.lookAt(a, Vector3.new(Lobby.ORIGIN.X, a.Y, Lobby.ORIGIN.Z))
			if count % 4 == 0 then
				local p = Lobby.polar(deg, R, GRASS_TOP + 7.5)
				local pillar = Scenery.block(group, p, Vector3.new(3.2, 15, 4.4), stone, 0, Enum.Material.Slate)
				pillar.Name = "FencePillar"
				pillar.CanCollide = true
				pillar.CFrame = CFrame.lookAt(p, Vector3.new(Lobby.ORIGIN.X, p.Y, Lobby.ORIGIN.Z))
				local cap = Scenery.block(group, p, Vector3.new(3.8, 0.8, 5), stone:Lerp(rgb(0, 0, 0), 0.1), 0, Enum.Material.Slate)
				cap.CFrame = pillar.CFrame * CFrame.new(0, 7.9, 0)
				local lamp = Scenery.block(group, p, Vector3.new(1.3, 1.3, 1.3), rgb(255, 226, 160), 0, Enum.Material.Neon)
				lamp.Shape = Enum.PartType.Ball
				lamp.CFrame = pillar.CFrame * CFrame.new(0, 9, 0)
				local light = Instance.new("PointLight")
				light.Range = 14
				light.Brightness = 0.7
				light.Color = rgb(255, 220, 160)
				light.Parent = lamp
			end
		end
	end
	--[[
		(21/11/2026) EL TECHO INVISIBLE DEL SETO: una pared que no se ve,
		encima de todo el seto y de las puertas (de 13,5 a 260 de alto), para
		que nadie la salte desde algo, encima de otro jugador o con un salto
		raro. No la tocan la cámara ni los rayos (CanQuery = false).
	]]
	do
		local segs = 96
		local seg = 2 * math.pi * R / segs + 1.5
		for i = 1, segs do
			local deg = (i - 0.5) / segs * 360
			local at = Lobby.polar(deg, R, GRASS_TOP + 13.5 + 123)
			local veto = Instance.new("Part")
			veto.Name = "SetoVeto"
			veto.Anchored = true
			veto.CanCollide = true
			veto.CanQuery = false
			veto.CanTouch = false
			veto.CastShadow = false
			veto.Transparency = 1
			veto.Size = Vector3.new(seg, 246, 1.5)
			veto.CFrame = CFrame.lookAt(at, Vector3.new(Lobby.ORIGIN.X, at.Y, Lobby.ORIGIN.Z))
			veto.Parent = group
		end
	end
	-- Las puertas.
	for _, b in ipairs(Lobby.BIOMES) do
		local gm = Instance.new("Model")
		gm.Name = "Gate_" .. b.id
		pcall(function()
			gm.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		end)
		gm.Parent = group
		local f = Lobby.gateFrame(b.id)
		local k = kit(gm, f.Position, f.ZVector)
		local c = GATE_COLORS[b.id]
		local H = Lobby.GATE_HALF
		for _, s in ipairs({ -1, 1 }) do
			k.box("GateTower", Vector3.new(5, 16, 5.5), s * (H + 2.5), 8, 0, stone, Enum.Material.Slate, true)
			k.box("GateTowerBand", Vector3.new(5.3, 1, 5.8), s * (H + 2.5), 13, 0, c, Enum.Material.SmoothPlastic)
			prism(gm, c, k.at(s * (H + 2.5), 16, 0), 6, 4, 6.5)
			k.box("GateTowerWindow", Vector3.new(1.2, 2, 0.2), s * (H + 2.5), 10, 2.85, rgb(255, 220, 150), Enum.Material.Neon)
			k.box("GateTowerWindow", Vector3.new(1.2, 2, 0.2), s * (H + 2.5), 10, -2.85, rgb(255, 220, 150), Enum.Material.Neon)
		end
		local arch = k.box("GateArch", Vector3.new(2 * H + 2, 3.6, 3), 0, 14.7, 0, stone, Enum.Material.Slate, true)
		headerSign(arch, b.short or b.label, c:Lerp(rgb(40, 30, 30), 0.3), Enum.NormalId.Back)
		headerSign(arch, b.short or b.label, c:Lerp(rgb(40, 30, 30), 0.3), Enum.NormalId.Front)
		k.box("GateFloor", Vector3.new(2 * H + 6, 0.3, 10), 0, 0.15, 0, rgb(190, 184, 172), Enum.Material.Cobblestone, true)
		-- Las dos hojas: cerradas aqui; el cliente las abre y las cierra.
		for _, s in ipairs({ -1, 1 }) do
			local door = Instance.new("Model")
			door.Name = "GateDoor"
			door:SetAttribute("Side", s)
			door.Parent = gm
			local dk = kit(door, f.Position, f.ZVector)
			local x = s * (H - Lobby.DOOR_W / 2)
			local wood = rgb(140, 92, 56)
			local leaf = dk.box("DoorLeaf", Vector3.new(Lobby.DOOR_W, 11, 0.7), x, 5.6, 0, wood, Enum.Material.WoodPlanks, true)
			leaf:SetAttribute("Leaf", true)
			for _, y in ipairs({ 2.2, 9 }) do
				dk.box("DoorBand", Vector3.new(Lobby.DOOR_W - 0.12, 0.5, 0.85), x, y, 0, rgb(60, 56, 64), Enum.Material.Metal)
			end
			dk.box("DoorBrace", Vector3.new(0.5, 8.6, 0.8), x, 5.6, 0, rgb(110, 72, 44), Enum.Material.WoodPlanks).CFrame = dk.at(x, 5.6, 0) * CFrame.Angles(0, 0, s * 0.68)
			dk.box("DoorRing", Vector3.new(0.7, 0.7, 0.3), s * 0.9, 5.6, 0.5, rgb(176, 136, 70), Enum.Material.Metal)
			door.WorldPivot = f * CFrame.new(s * H, 0, 0)
		end
	end
	-- Los caminos del pueblo a cada puerta, con faroles.
	for _, b in ipairs(Lobby.BIOMES) do
		local from = Lobby.polar(b.angle, Lobby.AVENUE_RADIUS - 20, GRASS_TOP)
		local to = Lobby.polar(b.angle, R - 4, GRASS_TOP)
		gravelPath(group, from, to, 5)
		for d = Lobby.AVENUE_RADIUS + 10, R - 15, 32 do
			for _, s in ipairs({ -1, 1 }) do
				local side = Vector3.new(-math.sin(math.rad(b.angle)), 0, math.cos(math.rad(b.angle)))
				streetLamp(group, Lobby.polar(b.angle, d, GRASS_TOP) + side * s * 5)
			end
		end
	end
end

-- Cómo viste cada zona su cara del muro: material y color del paño, y el
-- remate (albardilla, pilastras, zócalo).
local WALL_THEMES = {
	granja = { mat = Enum.Material.WoodPlanks, c = rgb(146, 74, 58), trim = rgb(222, 212, 192), trimMat = Enum.Material.WoodPlanks },
	otono = { mat = Enum.Material.Cobblestone, c = rgb(140, 118, 96), trim = rgb(150, 92, 52), trimMat = Enum.Material.Wood },
	bambu = { mat = Enum.Material.Plaster, c = rgb(222, 214, 196), trim = rgb(76, 58, 48), trimMat = Enum.Material.Wood,
		cap = rgb(66, 68, 74), capMat = Enum.Material.ClayRoofTiles },
	selva = { mat = Enum.Material.Cobblestone, c = rgb(106, 116, 90), trim = rgb(84, 96, 70), trimMat = Enum.Material.Slate },
	oeste = { mat = Enum.Material.WoodPlanks, c = rgb(136, 96, 64), trim = rgb(94, 66, 46), trimMat = Enum.Material.Wood },
	desierto = { mat = Enum.Material.Sandstone, c = rgb(198, 168, 120), trim = rgb(168, 136, 92), trimMat = Enum.Material.Sandstone },
	sabana = { mat = Enum.Material.Sandstone, c = rgb(174, 132, 92), trim = rgb(116, 86, 58), trimMat = Enum.Material.Wood },
	invierno = { mat = Enum.Material.Slate, c = rgb(138, 152, 166), trim = rgb(236, 240, 246), trimMat = Enum.Material.Snow },
}

--[[
	LOS ADORNOS DE CADA CARA (21/11/2026, el dueño: "cada muro con
	decoración de su debida zona, así que se note medio"): cada zona viste
	SU mitad del muro con lo suyo, para que se note de qué lado estás.
	  granja    cruces blancas de granero, pacas de heno y jardineras
	  otono     calabazas, montones de hojas y una guirnalda de hojas arriba
	  bambu     matas de bambú y farolillos de papel
	  selva     lianas que cuelgan, helechos y musgo en la piedra
	  oeste     barriles y ruedas de carreta
	  desierto  almenas y vasijas de barro
	  sabana    franjas y rombos pintados, matas de hierba seca y vasijas
	  invierno  carámbanos bajo el remate y ventisqueros al pie
	Cada función: (k, s, a, c, rng) = el kit del muro, el lado (z = s), y
	el tramo de x = a a x = c. Piezas de adorno: sin chocar, sin sombra.
]]
local WALL_DECO = {}
-- de la cara del muro hacia fuera, `d` studs (la cara está a 1.4)
local function wz(s, d)
	return s * (1.4 + d)
end
-- reparte por el tramo, dejando sitio en las puntas
local function wallEvery(a, c, step, f)
	local n = math.floor((c - a - 6) / step)
	if n < 1 then
		return
	end
	local gap = (c - a) / (n + 1)
	for j = 1, n do
		f(a + gap * j, j)
	end
end
local function deco(k, name, size, x, y, z, color, material, cf)
	local p = k.box(name, size, x, y, z, color, material)
	p.CastShadow = false
	p.CanQuery = false
	p.CanTouch = false
	if cf then
		p.CFrame = cf
	end
	return p
end

WALL_DECO.granja = function(k, s, a, c, rng)
	local white = rgb(222, 212, 192)
	wallEvery(a, c, 7.4, function(x)
		for _, r in ipairs({ 0.7, -0.7 }) do
			deco(k, "MuroCruz", Vector3.new(0.35, 8.4, 0.15), x, 4.9, s * 1.47, white, Enum.Material.WoodPlanks, k.at(x, 4.9, s * 1.47) * CFrame.Angles(0, 0, r))
		end
	end)
	wallEvery(a, c, 12, function(x, j)
		if j % 2 == 1 then
			hayBale(k, x + rng:NextNumber(-1.2, 1.2), 1.1, wz(s, 1.3), rng:NextNumber(-0.15, 0.15))
		else
			deco(k, "MuroJardinera", Vector3.new(3.4, 0.9, 1), x, 0.45, wz(s, 0.5), rgb(120, 80, 52), Enum.Material.WoodPlanks)
			local flores = { rgb(186, 84, 72), rgb(214, 184, 92), rgb(216, 210, 198) }
			for f = -1, 1 do
				deco(k, "MuroFlor", Vector3.new(0.6, 0.6, 0.6), x + f * 1.05, 1.2, wz(s, 0.5), flores[f + 2], Enum.Material.SmoothPlastic)
			end
		end
	end)
end

WALL_DECO.otono = function(k, s, a, c, rng)
	local hojas = { rgb(190, 104, 50), rgb(168, 72, 48), rgb(204, 150, 64), rgb(140, 84, 50) }
	wallEvery(a, c, 9, function(x, j)
		if j % 2 == 1 then
			for q = 0, rng:NextInteger(1, 2) do
				local sz = rng:NextNumber(1.2, 1.8)
				local px = x + q * 1.9 - 0.9
				deco(k, "MuroCalabaza", Vector3.new(sz, sz * 0.78, sz), px, sz * 0.39, wz(s, 1.1), rgb(196, 112, 52), Enum.Material.SmoothPlastic)
				deco(k, "MuroCalabazaTallo", Vector3.new(0.22, 0.45, 0.22), px, sz * 0.78 + 0.2, wz(s, 1.1), rgb(86, 92, 52), Enum.Material.Wood)
			end
		else
			for q = 1, 3 do
				local w = rng:NextNumber(1.6, 2.6)
				deco(k, "MuroHojas", Vector3.new(w, 0.35 + q * 0.12, w * 0.7), x + rng:NextNumber(-1, 1), 0.15 * q, wz(s, 1 + rng:NextNumber(0, 0.6)), hojas[rng:NextInteger(1, #hojas)], Enum.Material.Grass,
					k.at(x + rng:NextNumber(-1, 1), 0.15 * q, wz(s, 1 + rng:NextNumber(0, 0.6))) * CFrame.Angles(0, rng:NextNumber(-0.6, 0.6), 0))
			end
		end
	end)
	-- la guirnalda de hojas sobre el remate
	wallEvery(a, c, 3.6, function(x)
		deco(k, "MuroGuirnalda", Vector3.new(0.8, 0.45, 0.8), x, 10.95, s * 1.5, hojas[rng:NextInteger(1, #hojas)], Enum.Material.Grass,
			k.at(x, 10.95, s * 1.5) * CFrame.Angles(0, rng:NextNumber(0, 1.5), 0))
	end)
end

WALL_DECO.bambu = function(k, s, a, c, rng)
	local verde, nudo = rgb(122, 148, 86), rgb(92, 114, 64)
	wallEvery(a, c, 11, function(x, j)
		if j % 2 == 1 then
			for q = -1, 1 do
				local h = rng:NextNumber(7, 11.5)
				local px, pz = x + q * 0.9, wz(s, 0.7 + (q % 2) * 0.6)
				deco(k, "MuroBambu", Vector3.new(0.5, h, 0.5), px, h / 2, pz, verde, Enum.Material.Wood)
				for y = 2.4, h - 1, 3.4 do
					deco(k, "MuroBambuNudo", Vector3.new(0.6, 0.16, 0.6), px, y, pz, nudo, Enum.Material.Wood)
				end
				deco(k, "MuroBambuHoja", Vector3.new(1.8, 0.12, 0.6), px + 0.6, h - 0.4, pz, rgb(108, 140, 76), Enum.Material.Grass,
					k.at(px + 0.6, h - 0.4, pz) * CFrame.Angles(0, rng:NextNumber(-1, 1), -0.4))
			end
		else
			-- el farolillo de papel, colgado de la pared
			deco(k, "MuroFarolilloBrazo", Vector3.new(0.2, 0.2, 0.9), x, 8.4, wz(s, 0.4), rgb(58, 46, 40), Enum.Material.Wood)
			deco(k, "MuroFarolillo", Vector3.new(1, 1.3, 1), x, 7.3, wz(s, 0.8), rgb(236, 206, 164), Enum.Material.Neon)
			for _, y in ipairs({ 6.6, 8 }) do
				deco(k, "MuroFarolilloAro", Vector3.new(1.1, 0.15, 1.1), x, y, wz(s, 0.8), rgb(58, 46, 40), Enum.Material.Wood)
			end
		end
	end)
end

WALL_DECO.selva = function(k, s, a, c, rng)
	local liana, hoja = rgb(70, 92, 52), rgb(88, 118, 62)
	wallEvery(a, c, 3, function(x, j)
		if rng:NextNumber() < 0.7 then
			local l = rng:NextNumber(2, 6.5)
			deco(k, "MuroLiana", Vector3.new(0.22, l, 0.22), x, 10 - l / 2, s * 1.62, liana, Enum.Material.Grass)
			if j % 2 == 0 then
				deco(k, "MuroLianaHoja", Vector3.new(0.7, 0.45, 0.18), x + 0.2, 10 - l + 0.3, s * 1.66, hoja, Enum.Material.Grass)
			end
		end
	end)
	wallEvery(a, c, 8, function(x, j)
		if j % 2 == 1 then
			for q = 0, 4 do
				local ang = q / 5 * math.pi * 2
				deco(k, "MuroHelecho", Vector3.new(2.4, 0.18, 0.7), x, 0.7, wz(s, 1.3), hoja, Enum.Material.Grass,
					k.at(x, 0.7, wz(s, 1.3)) * CFrame.Angles(0, ang, 0.35) * CFrame.new(1, 0, 0))
			end
		else
			deco(k, "MuroMusgo", Vector3.new(rng:NextNumber(2, 3.4), rng:NextNumber(1, 1.8), 0.14), x, rng:NextNumber(1.5, 7), s * 1.45, rgb(76, 104, 58), Enum.Material.Grass)
		end
	end)
end

WALL_DECO.oeste = function(k, s, a, c, rng)
	local madera, hierro = rgb(124, 84, 52), rgb(58, 54, 58)
	wallEvery(a, c, 10, function(x, j)
		if j % 2 == 1 then
			for q = 0, rng:NextInteger(0, 1) do
				local px = x + q * 1.9
				local b = k.cyl("MuroBarril", 2.2, 1.7, px, 1.1, wz(s, 1.1), madera, Enum.Material.WoodPlanks)
				b.CastShadow = false
				for _, y in ipairs({ 0.45, 1.75 }) do
					k.cyl("MuroBarrilAro", 0.16, 1.78, px, y, wz(s, 1.1), hierro, Enum.Material.Metal).CastShadow = false
				end
			end
		else
			-- la rueda de carreta, apoyada en la pared
			local cf = k.at(x, 1.7, wz(s, 0.3)) * CFrame.Angles(s * 0.12, math.rad(90), 0)
			local r = deco(k, "MuroRueda", Vector3.new(0.3, 3.3, 3.3), x, 1.7, wz(s, 0.3), madera, Enum.Material.Wood, cf)
			r.Shape = Enum.PartType.Cylinder
			local cfR = k.at(x, 1.7, wz(s, 0.3)) * CFrame.Angles(s * 0.12, 0, 0)
			for _, ang in ipairs({ 0, math.pi / 3, -math.pi / 3 }) do
				deco(k, "MuroRuedaRadio", Vector3.new(0.22, 3, 0.36), x, 1.7, wz(s, 0.3), rgb(92, 62, 40), Enum.Material.Wood, cfR * CFrame.Angles(0, 0, ang))
			end
			deco(k, "MuroRuedaCubo", Vector3.new(0.7, 0.7, 0.5), x, 1.7, wz(s, 0.3), hierro, Enum.Material.Metal, cfR)
		end
	end)
end

WALL_DECO.desierto = function(k, s, a, c, rng)
	local arena = rgb(198, 168, 120)
	-- las almenas, en su mitad del remate
	wallEvery(a, c, 3, function(x)
		deco(k, "MuroAlmena", Vector3.new(1.4, 1.3, 0.9), x, 11.45, s * 1.25, arena, Enum.Material.Sandstone)
	end)
	wallEvery(a, c, 9, function(x)
		for q = 0, rng:NextInteger(0, 2) do
			local h = rng:NextNumber(1.1, 1.8)
			local px = x + q * 1.4 - 0.7
			deco(k, "MuroVasija", Vector3.new(1.1, h, 1.1), px, h / 2, wz(s, 0.9), rgb(172, 98, 64), Enum.Material.Sandstone)
			deco(k, "MuroVasijaCuello", Vector3.new(0.6, 0.45, 0.6), px, h + 0.22, wz(s, 0.9), rgb(150, 84, 56), Enum.Material.Sandstone)
		end
	end)
end

WALL_DECO.sabana = function(k, s, a, c, rng)
	local tinta, ocre = rgb(84, 54, 38), rgb(206, 160, 92)
	local len, mid = c - a, (a + c) / 2
	deco(k, "MuroFranja", Vector3.new(len - 0.4, 0.3, 0.1), mid, 5.1, s * 1.45, tinta, Enum.Material.SmoothPlastic)
	deco(k, "MuroFranja", Vector3.new(len - 0.4, 0.3, 0.1), mid, 7.3, s * 1.45, tinta, Enum.Material.SmoothPlastic)
	wallEvery(a, c, 4.4, function(x, j)
		deco(k, "MuroRombo", Vector3.new(0.9, 0.9, 0.1), x, 6.2, s * 1.46, j % 2 == 0 and tinta or ocre, Enum.Material.SmoothPlastic,
			k.at(x, 6.2, s * 1.46) * CFrame.Angles(0, 0, math.rad(45)))
	end)
	wallEvery(a, c, 6.5, function(x, j)
		if j % 3 == 0 then
			deco(k, "MuroVasija", Vector3.new(1.3, 1.5, 1.3), x, 0.75, wz(s, 0.9), rgb(150, 92, 60), Enum.Material.Sandstone)
			deco(k, "MuroVasijaCuello", Vector3.new(0.7, 0.4, 0.7), x, 1.7, wz(s, 0.9), rgb(126, 78, 52), Enum.Material.Sandstone)
		else
			for q = 1, 4 do
				local h = rng:NextNumber(1.4, 3)
				deco(k, "MuroHierba", Vector3.new(0.18, h, 0.18), x + rng:NextNumber(-0.8, 0.8), h / 2, wz(s, 0.8 + rng:NextNumber(0, 0.8)), rgb(196, 170, 98), Enum.Material.Grass,
					k.at(x + rng:NextNumber(-0.8, 0.8), h / 2, wz(s, 0.8 + rng:NextNumber(0, 0.8))) * CFrame.Angles(rng:NextNumber(-0.25, 0.25), 0, rng:NextNumber(-0.25, 0.25)))
			end
		end
	end)
end

WALL_DECO.invierno = function(k, s, a, c, rng)
	local hielo = rgb(196, 220, 234)
	wallEvery(a, c, 2.3, function(x)
		local l = rng:NextNumber(0.7, 2.4)
		deco(k, "MuroCarambano", Vector3.new(0.28, l, 0.28), x, 10 - l / 2, s * 1.62, hielo, Enum.Material.Ice).Transparency = 0.15
	end)
	wallEvery(a, c, 8, function(x)
		local w = rng:NextNumber(4, 7)
		deco(k, "MuroVentisquero", Vector3.new(w, rng:NextNumber(0.8, 1.5), 1.8), x, 0.3, wz(s, 0.8), rgb(232, 236, 242), Enum.Material.Snow)
	end)
end

local function zoneWalls(model)
	local group = Instance.new("Model")
	group.Name = "ZoneWalls"
	group.Parent = model
	local W = Lobby.ZONE_WALL
	local H = W.half
	local TW = 4.6 -- el ancho de las torres
	local stone, roof = rgb(128, 122, 114), rgb(88, 70, 60)
	for i, b in ipairs(Lobby.BIOMES) do
		local n = Lobby.BIOMES[i % #Lobby.BIOMES + 1]
		local wm = Instance.new("Model")
		wm.Name = "ZoneWall_" .. b.id .. "_" .. n.id
		wm.Parent = group
		local f = Lobby.zoneWallFrame(i)
		local k = kit(wm, f.Position, f.ZVector)
		-- de cada lado (z < 0: la zona b; z > 0: la siguiente), su estilo
		local lados = { { s = -1, t = WALL_THEMES[b.id], id = b.id }, { s = 1, t = WALL_THEMES[n.id], id = n.id } }
		local x0, x1 = W.from - W.door, W.to - W.door
		for _, run in ipairs({ { x0, -(H + TW) }, { H + TW, x1 } }) do
			local a, c = run[1], run[2]
			local len, mid = c - a, (a + c) / 2
			-- el alma de piedra (la que choca), hundida en el terreno
			k.box("MuroAlma", Vector3.new(len, 19, 2.2), mid, 0.5, 0, stone, Enum.Material.Slate, true)
			for _, l in ipairs(lados) do
				local s, t = l.s, l.t
				k.box("MuroPano", Vector3.new(len, 10.6, 0.3), mid, 4.7, s * 1.25, t.c, t.mat).CastShadow = false
				k.box("MuroZocalo", Vector3.new(len, 1.3, 0.5), mid, 0.3, s * 1.4, t.trim:Lerp(rgb(0, 0, 0), 0.25), t.trimMat).CastShadow = false
				k.box("MuroRemate", Vector3.new(len, 0.8 + (s + 1) * 0.02, 1.7), mid, 10.4, s * 0.85, t.cap or t.trim, t.capMat or t.trimMat)
				-- las pilastras, cada ~22 studs
				local np = math.max(1, math.floor(len / 22))
				for j = 1, np - 1 do
					local x = a + len * j / np
					k.box("MuroPilastra", Vector3.new(1.4, 10.2, 0.6), x, 4.9, s * 1.55, t.trim, t.trimMat).CastShadow = false
				end
				-- y lo de su zona
				local adorno = WALL_DECO[l.id]
				if adorno then
					adorno(k, s, a, c, Random.new(i * 100 + (s + 1) * 7 + math.floor(a)))
				end
			end
		end
		-- por encima, una barrera que no se ve (nadie salta el muro desde
		-- un árbol o una roca)
		-- (21/11/2026: hasta 260 de alto, como el del seto)
		local veto = k.box("MuroVeto", Vector3.new(x1 - x0, 250, 1), (x0 + x1) / 2, 10.5 + 125, 0, stone, Enum.Material.SmoothPlastic, true)
		veto.Transparency = 1
		veto.CanQuery = false
		veto.CanTouch = false
		veto.CastShadow = false
		-- LA PUERTA: dos torres, el arco con el nombre y las dos hojas
		local gm = Instance.new("Model")
		gm.Name = "ZoneGate"
		gm:SetAttribute("Muro", i)
		pcall(function()
			gm.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		end)
		gm.Parent = wm
		local g = kit(gm, f.Position, f.ZVector)
		for _, sx in ipairs({ -1, 1 }) do
			local x = sx * (H + TW / 2)
			g.box("PuertaTorre", Vector3.new(TW, 22, TW), x, 5, 0, stone:Lerp(rgb(255, 255, 255), 0.08), Enum.Material.Slate, true)
			for _, l in ipairs(lados) do
				local t = l.t
				g.box("PuertaTorreBanda", Vector3.new(TW + 0.3, 1, (TW + 0.3) / 2), x, 13.6, l.s * (TW + 0.3) / 4, t.trim, t.trimMat)
				g.box("PuertaTorreVentana", Vector3.new(1.1, 1.9, 0.2), x, 9.6, l.s * (TW / 2 + 0.05), rgb(255, 220, 150), Enum.Material.Neon).CastShadow = false
			end
			prism(gm, roof, g.at(x, 16, 0), TW + 1.2, 3.6, TW + 1.2)
		end
		local arch = g.box("PuertaArco", Vector3.new(2 * H + 1, 3.2, 2.8), 0, 13.4, 0, stone, Enum.Material.Slate, true)
		-- (Front = la cara hacia la zona b: el nombre de la siguiente, a la
		-- que se entra; Back, al revés)
		headerSign(arch, n.short or n.label, GATE_COLORS[n.id]:Lerp(rgb(40, 30, 30), 0.3), Enum.NormalId.Front)
		headerSign(arch, b.short or b.label, GATE_COLORS[b.id]:Lerp(rgb(40, 30, 30), 0.3), Enum.NormalId.Back)
		g.box("PuertaUmbral", Vector3.new(2 * H + 2 * TW - 0.2, 0.4, 7), 0, 0.1, 0, rgb(176, 170, 158), Enum.Material.Cobblestone, true)
		for _, sx in ipairs({ -1, 1 }) do
			local door = Instance.new("Model")
			door.Name = "ZoneDoor"
			door:SetAttribute("Side", sx)
			door.Parent = gm
			local dk = kit(door, f.Position, f.ZVector)
			local x = sx * H / 2
			local leaf = dk.box("PuertaHoja", Vector3.new(H - 0.1, 11.2, 0.6), x, 5.7, 0, rgb(118, 82, 54), Enum.Material.WoodPlanks, true)
			leaf:SetAttribute("Leaf", true)
			for _, y in ipairs({ 1.9, 6, 10.1 }) do
				dk.box("PuertaHerraje", Vector3.new(H - 0.25, 0.45, 0.8), x, y, 0, rgb(64, 60, 68), Enum.Material.Metal)
			end
			dk.box("PuertaTranca", Vector3.new(0.45, 8.6, 0.75), x, 5.9, 0, rgb(96, 64, 42), Enum.Material.WoodPlanks).CFrame = dk.at(x, 5.9, 0) * CFrame.Angles(0, 0, sx * 0.62)
			-- el cerrojo: una chapa de hierro en el centro, en las dos caras
			dk.box("PuertaCerrojo", Vector3.new(1.1, 1.5, 1), sx * 0.7, 5.2, 0, rgb(54, 52, 58), Enum.Material.Metal)
			door.WorldPivot = f * CFrame.new(sx * H, 0, 0)
		end
	end
end

--[[
	EL CLUB, construido: tarima redonda de madera, pergola de ocho postes
	con vigas y guirnaldas de luces, arco de entrada con el nombre del lado
	del pueblo, faroles y macetas; y las seis mesas: pie, tablero con sus
	casillas (ajedrez y damas a cuadros, tres en raya con sus rayas, el 4
	en linea un marco azul de pie con sus huecos), un cartel con el juego y
	dos sillas (Seat) mirando a la mesa. Las fichas las pone el servidor
	(BoardService), no este constructor.
]]
local function boardClub(model)
	local group = Instance.new("Model")
	group.Name = "BoardClub"
	group.Parent = model
	local f = Lobby.clubFrame()
	local k = kit(group, f.Position, -f.LookVector)
	local R = Lobby.CLUB.radius
	-- 04/11/2026, el lobby a fondo: nogal, pizarra y latón (antes postes
	-- blancos, arco morado y sillas pastel), con techo en el centro.
	local wood, darkWood, white = rgb(176, 122, 69), rgb(107, 68, 41), rgb(74, 46, 28)
	local brass, cream, slate = rgb(217, 164, 65), rgb(242, 234, 216), rgb(58, 54, 62)
	k.cyl("ClubDeck", 0.8, R * 2, 0, 0.4, 0, wood, Enum.Material.WoodPlanks, true)
	k.cyl("ClubDeckRim", 0.6, R * 2 + 1.6, 0, 0.3, 0, darkWood, Enum.Material.WoodPlanks, true)
	-- La pergola: postes, vigas entre ellos y luces colgando.
	local posts = 8
	for i = 0, posts - 1 do
		local a = (i + 0.5) / posts * math.pi * 2
		local x, z = math.cos(a) * (R - 2), math.sin(a) * (R - 2)
		-- Sin poste justo en la entrada (+z).
		if not (z > R - 8 and math.abs(x) < 10) then
			-- (18/11/2026, el dueño: "el techo es ultra bajo, más elevado y espacioso")
			-- los postes suben de 11 a 20 de alto
			k.box("PergolaPost", Vector3.new(1.4, 20, 1.4), x, 10.4, z, white, Enum.Material.WoodPlanks, true)
			k.box("PergolaPostCap", Vector3.new(1.9, 0.5, 1.9), x, 20.6, z, brass, Enum.Material.Metal)
		end
		local a2 = (i + 1.5) / posts * math.pi * 2
		local x2, z2 = math.cos(a2) * (R - 2), math.sin(a2) * (R - 2)
		local mid = Vector3.new((x + x2) / 2, 20.2, (z + z2) / 2)
		local len = (Vector3.new(x2, 0, z2) - Vector3.new(x, 0, z)).Magnitude
		local beam = k.box("PergolaBeam", Vector3.new(len + 1.2, 0.8, 0.8), mid.X, mid.Y, mid.Z, white, Enum.Material.WoodPlanks)
		beam.CFrame = k.at(mid.X, mid.Y, mid.Z) * CFrame.Angles(0, -math.atan2(z2 - z, x2 - x), 0)
		stringLights(group, k.at(x, 19.6, z).Position, k.at(0, 18.2, 0).Position, 1.6)
	end
	k.cyl("PergolaHub", 1, 3, 0, 18.4, 0, white, Enum.Material.WoodPlanks)
	-- El techo del centro: octógonos de pizarra escalonados (dos cuadrados
	-- girados 45° hacen cada piso), con filetes de latón y un remate.
	-- (18/11/2026) el club remodelado: sin el techo grande (tapaba las mesas y
	-- lo hacía oscuro y estrecho); una PÉRGOLA ABIERTA con vigas que salen del
	-- centro a los postes, y un tejadito solo sobre la estatua.
	for i = 0, posts - 1 do
		local a = (i + 0.5) / posts * math.pi * 2
		local x, z = math.cos(a) * (R - 2), math.sin(a) * (R - 2)
		local mid = Vector3.new(x / 2, 21.2, z / 2)
		local len = Vector3.new(x, 0, z).Magnitude
		local rayo = k.box("PergolaRadial", Vector3.new(len, 0.7, 0.7), mid.X, mid.Y, mid.Z, white, Enum.Material.WoodPlanks)
		rayo.CFrame = k.at(mid.X, mid.Y, mid.Z) * CFrame.Angles(0, -math.atan2(z, x), math.rad(-4))
		-- farolillos colgando a lo largo de cada viga
		for _, f in ipairs({ 0.35, 0.65 }) do
			local fx, fz = x * f, z * f
			k.box("FarolCuerda", Vector3.new(0.12, 3.4, 0.12), fx, 19.3, fz, rgb(46, 42, 44))
			-- farolillo de papel (el neón entero deslumbraba): papel cálido y una llamita
			local farol = k.box("Farolillo", Vector3.new(1.3, 1.6, 1.3), fx, 17, fz, rgb(236, 196, 140), Enum.Material.SmoothPlastic)
			farol.CastShadow = false
			farol.Transparency = 0.15
			k.box("FarolTapa", Vector3.new(1.45, 0.2, 1.45), fx, 17.85, fz, rgb(122, 92, 52), Enum.Material.WoodPlanks).CastShadow = false
			k.box("FarolLlama", Vector3.new(0.35, 0.5, 0.35), fx, 17, fz, rgb(255, 190, 110), Enum.Material.Neon).CastShadow = false
			if f == 0.65 and i % 2 == 0 then
				local luz = Instance.new("PointLight")
				luz.Color = rgb(255, 200, 140)
				luz.Range = 18
				luz.Brightness = 0.7
				luz.Parent = farol
			end
		end
	end
	for i, t in ipairs({ { R * 0.3, 22.2 }, { R * 0.18, 23.4 } }) do
		for _, rot in ipairs({ 0, 45 }) do
			local tier = k.box("ClubRoof", Vector3.new(t[1], 1.2, t[1]), 0, t[2], 0, i % 2 == 1 and slate or rgb(70, 64, 72), Enum.Material.Slate)
			tier.CFrame = k.at(0, t[2], 0) * CFrame.Angles(0, math.rad(rot + 22.5), 0)
			local trim = k.box("ClubRoofTrim", Vector3.new(t[1] + 0.3, 0.2, t[1] + 0.3), 0, t[2] - 0.6, 0, brass, Enum.Material.Metal)
			trim.CFrame = k.at(0, t[2] - 0.6, 0) * CFrame.Angles(0, math.rad(rot + 22.5), 0)
		end
	end
	k.box("ClubRoofTop", Vector3.new(1.4, 2, 1.4), 0, 25, 0, brass, Enum.Material.Metal)
	--[[
		(18/11/2026) LA ESTATUA DEL CABALLO, en el centro: un pedestal de
		piedra con aro de latón y un caballo de ajedrez gigante de nogal
		(la misma madera que las piezas). El cliente lo hace girar despacio.
	]]
	do
		local est = Instance.new("Model")
		est.Name = "ClubEstatua"
		est.Parent = group
		local ek = kit(est, k.at(0, 0, 0).Position, -k.frame.LookVector)
		ek.cyl("Pedestal", 2.4, 6, 0, 1.6, 0, rgb(132, 126, 118), Enum.Material.Cobblestone, true)
		ek.cyl("PedestalAro", 0.4, 6.4, 0, 2.9, 0, brass, Enum.Material.Metal, false)
		ek.cyl("PedestalTapa", 0.5, 5.2, 0, 3.05, 0, rgb(96, 90, 84), Enum.Material.Slate, true)
		local function pieza(nombre, size, x, y, z, rx)
			local p = ek.box(nombre, size, x, y, z, rgb(170, 150, 140), Enum.Material.Wood, false)
			p.MaterialVariant = "AjedrezNogal"
			p.CFrame = ek.at(x, y, z) * CFrame.Angles(math.rad(rx or 0), 0, 0)
			return p
		end
		ek.cyl("CaballoBase", 0.6, 4, 0, 3.6, 0, rgb(170, 150, 140), Enum.Material.Wood, false).MaterialVariant = "AjedrezNogal"
		ek.cyl("CaballoAro", 0.25, 4.2, 0, 3.95, 0, brass, Enum.Material.Metal, false)
		pieza("CaballoCuerpo", Vector3.new(2.4, 3, 2.6), 0, 5.4, 0)
		pieza("CaballoCuello", Vector3.new(2, 3.2, 2.2), 0, 7.4, -0.5, -22)
		pieza("CaballoCabeza", Vector3.new(1.9, 1.6, 3.2), 0, 8.8, -1.4, 12)
		pieza("CaballoHocico", Vector3.new(1.6, 1.1, 1.2), 0, 8.4, -3, 18)
		pieza("CaballoOreja", Vector3.new(0.5, 0.9, 0.5), -0.55, 9.9, -0.6)
		pieza("CaballoOreja", Vector3.new(0.5, 0.9, 0.5), 0.55, 9.9, -0.6)
		local crin = ek.box("CaballoCrin", Vector3.new(0.6, 3.4, 0.7), 0, 7.6, 0.9, brass, Enum.Material.Metal, false)
		crin.CFrame = ek.at(0, 7.6, 0.9) * CFrame.Angles(math.rad(-22), 0, 0)
		local ojo = ek.box("CaballoOjo", Vector3.new(2, 0.3, 0.3), 0, 9.1, -2, rgb(30, 24, 20))
		local _ = ojo
		local luz = Instance.new("PointLight")
		luz.Color = rgb(255, 214, 150)
		luz.Range = 16
		luz.Brightness = 0.8
		luz.Parent = crin
		est:SetAttribute("Gira", true)
	end
	-- El arco de la entrada, del lado del pueblo (como los de los minijuegos).
	for _, side in ipairs({ -1, 1 }) do
		k.box("ClubArchBase", Vector3.new(2.4, 1.2, 2.4), side * 7, 0.6, R + 2, rgb(118, 112, 104), Enum.Material.Cobblestone, true)
		k.box("ClubArchPost", Vector3.new(1.3, 10, 1.3), side * 7, 6.2, R + 2, darkWood, Enum.Material.WoodPlanks, true)
		k.box("ClubArchCap", Vector3.new(1.7, 0.5, 1.7), side * 7, 11.45, R + 2, brass, Enum.Material.Metal)
		local lamp = k.box("ClubArchLantern", Vector3.new(0.8, 1.2, 0.8), side * 7, 8.4, R + 3, rgb(255, 196, 120), Enum.Material.Neon)
		lamp.CastShadow = false
	end
	k.box("ClubArchBeam", Vector3.new(16.5, 0.9, 1.3), 0, 11, R + 2, white, Enum.Material.WoodPlanks, true)
	local header = k.box("ClubHeader", Vector3.new(14, 2.4, 0.6), 0, 9.2, R + 2, white, Enum.Material.WoodPlanks, true)
	headerSign(header, "CLUB DE JUEGOS", cream, Enum.NormalId.Back)
	headerSign(header, "CLUB DE JUEGOS", cream, Enum.NormalId.Front)
	k.box("ClubHeaderTrim", Vector3.new(14.3, 0.25, 0.7), 0, 7.9, R + 2, brass, Enum.Material.Metal)
	for _, p in ipairs({ { -R + 6, 0 }, { R - 6, 0 }, { -12, -R + 6 }, { 12, -R + 6 } }) do
		decor("topiario", group, k.at(p[1], 0.8, p[2]), { palette = "bosque", scale = 1.2 })
	end

	local LIGHT, DARK = rgb(246, 232, 204), rgb(120, 84, 60)
	for _, t in ipairs(Lobby.CLUB_TABLES) do
		local tg = Instance.new("Model")
		tg.Name = "Table_" .. t.id
		tg.Parent = group
		local tk = kit(tg, k.at(t.x, 0, t.z).Position, k.frame.LookVector * -1)
		local H = Lobby.TABLE_HEIGHT
		tk.cyl("TableFoot", 0.4, 4, 0, 1, 0, darkWood, Enum.Material.WoodPlanks, true)
		tk.box("TableLeg", Vector3.new(1.2, H - 1, 1.2), 0, 0.8 + (H - 1) / 2, 0, darkWood, Enum.Material.WoodPlanks, true)
		tk.box("TableTop", Vector3.new(10, 0.5, 9), 0, H - 0.05 + 0.8, 0, wood, Enum.Material.WoodPlanks, true)
		local top = H + 0.8 + 0.2
		local game = t.game
		local cell = Lobby.CELL[game]
		if game == "ajedrez" or game == "damas" then
			-- (18/11/2026) casillas de madera de verdad (TableroClaro/Oscuro) con marco de latón
			tk.box("BoardEdge", Vector3.new(8 * cell + 0.6, 0.2, 8 * cell + 0.6), 0, top - 0.02, 0, darkWood, Enum.Material.Wood)
			tk.box("BoardBrass", Vector3.new(8 * cell + 0.2, 0.12, 8 * cell + 0.2), 0, top + 0.05, 0, brass, Enum.Material.Metal)
			for r = 1, 8 do
				for c = 1, 8 do
					local x, z = (4.5 - c) * cell, (r - 4.5) * cell
					local sq = tk.box("Square", Vector3.new(cell, 0.06, cell), x, top + 0.1, z, (r + c) % 2 == 0 and DARK or LIGHT, Enum.Material.Wood)
					sq.MaterialVariant = (r + c) % 2 == 0 and "TableroOscuro" or "TableroClaro"
					sq.Color = (r + c) % 2 == 0 and rgb(190, 170, 160) or rgb(255, 252, 244)
				end
			end
		elseif game == "reversi" then
			-- el tapete verde de siempre, con sus rayas oscuras
			tk.box("BoardEdge", Vector3.new(8 * cell + 0.6, 0.2, 8 * cell + 0.6), 0, top - 0.02, 0, darkWood, Enum.Material.Wood)
			tk.box("BoardFelt", Vector3.new(8 * cell, 0.1, 8 * cell), 0, top + 0.08, 0, rgb(22, 74, 46), Enum.Material.Fabric)
			for r = 1, 8 do
				for c = 1, 8 do
					local x, z = (4.5 - c) * cell, (r - 4.5) * cell
					tk.box("Square", Vector3.new(cell - 0.06, 0.04, cell - 0.06), x, top + 0.14, z, rgb(36, 110, 66), Enum.Material.Fabric)
				end
			end
			for _, d in ipairs({ { 2, 2 }, { 2, 6 }, { 6, 2 }, { 6, 6 } }) do
				tk.ball("Punto", 0.16, (4.5 - d[2] - 0.5) * cell, top + 0.16, (d[1] + 0.5 - 4.5) * cell, rgb(16, 52, 32))
			end
		elseif game == "tres" then
			tk.box("BoardEdge", Vector3.new(3 * cell + 0.4, 0.12, 3 * cell + 0.4), 0, top, 0, darkWood, Enum.Material.WoodPlanks)
			for _, d in ipairs({ -0.5, 0.5 }) do
				tk.box("Line", Vector3.new(0.18, 0.06, 3 * cell), d * cell, top + 0.08, 0, brass, Enum.Material.Metal)
				tk.box("Line", Vector3.new(3 * cell, 0.06, 0.18), 0, top + 0.08, d * cell, brass, Enum.Material.Metal)
			end
		else
			-- 4 en linea: un marco azul de pie, de 7 x 6 huecos.
			local blue = darkWood
			local w, h = 7 * cell, 6 * cell
			for _, side in ipairs({ -1, 1 }) do
				tk.box("FrameSide", Vector3.new(0.4, h + 1, 0.8), side * (w / 2 + 0.2), top + 0.55 + h / 2, 0, blue, Enum.Material.SmoothPlastic, true)
				tk.box("FrameFoot", Vector3.new(1, 0.3, 2.4), side * (w / 2 + 0.2), top + 0.15, 0, blue)
			end
			tk.box("FrameBottom", Vector3.new(w + 0.8, 0.4, 0.8), 0, top + 0.55, 0, blue, Enum.Material.SmoothPlastic, true)
			for c = 1, 7 do
				for r = 0, 6 do
					tk.box("FrameBar", Vector3.new(w, 0.12, 0.6), 0, top + 0.75 + r * cell, 0, blue).Transparency = 0.3
				end
				tk.box("FrameRib", Vector3.new(0.12, h, 0.6), (c - 4.5) * cell, top + 0.75 + h / 2, 0, blue).Transparency = 0.3
			end
		end
		-- El nombre del juego, grabado en una placa blanca en la punta de
		-- la mesa (nada de carteles de madera: decision del dueño).
		local def = { ajedrez = "AJEDREZ", damas = "DAMAS", cuatro = "4 EN LÍNEA", tres = "TRES EN RAYA", reversi = "REVERSI" }
		local plaque = tk.box("TablePlaque", Vector3.new(0.25, 1.1, 3.6), 4.7, top + 0.55, 0, white, Enum.Material.WoodPlanks)
		headerSign(plaque, def[game], cream, Enum.NormalId.Right)
		headerSign(plaque, def[game], cream, Enum.NormalId.Left)
		-- Las dos sillas, mirando a la mesa.
		for side = 1, 2 do
			local z = side == 1 and -5.6 or 5.6
			local seatPos = tk.at(0, 2.6, z).Position
			local tableAt = tk.at(0, 2.6, 0).Position
			local seat = Instance.new("Seat")
			seat.Name = "BoardSeat"
			seat.Anchored = true
			seat.Size = Vector3.new(3.2, 0.6, 2.6)
			-- cojín burdeos o azul hondo (cada lado su color)
			seat.Color = side == 1 and rgb(140, 46, 62) or rgb(48, 80, 132)
			seat.Material = Enum.Material.Fabric
			seat.TopSurface = Enum.SurfaceType.Smooth
			seat.CFrame = CFrame.lookAt(seatPos, tableAt)
			seat:SetAttribute("Table", t.id)
			seat:SetAttribute("Side", side)
			seat.Parent = tg
			local back = Instance.new("Part")
			back.Name = "SeatBack"
			back.Anchored = true
			back.Size = Vector3.new(3.2, 3, 0.4)
			back.Color = darkWood
			back.Material = Enum.Material.WoodPlanks
			back.CFrame = seat.CFrame * CFrame.new(0, 1.5, 1.3)
			back.Parent = tg
			local legs = Instance.new("Part")
			legs.Name = "SeatBase"
			legs.Anchored = true
			legs.Size = Vector3.new(2.6, 1.6, 2)
			legs.Color = darkWood
			legs.Material = Enum.Material.WoodPlanks
			legs.CFrame = seat.CFrame * CFrame.new(0, -1.1, 0)
			legs.Parent = tg
		end
	end
	-- (29/11/2026) sin sendero: el Club está en la Caverna (su camino es de la cueva)
end

--[[
	LO QUE SE ATRAVESABA, SÓLIDO (19/11/2026, el dueño: "añade colisiones a
	las cosas que no lo tienen para que no los traspase"). Mirado con Play:
	pinos, arbustos, rocas, tiendas, troncos, portales, estatuas y lo de las
	zonas no chocaban. Choca todo lo que tiene CUERPO a la altura de una
	persona: visible, no de neón, no fino (cuerdas, ribetes), no plano
	(losas, alfombras) y que llegue por debajo de 6 studs sobre el césped.
	Se quedan como estaban las puertas, cortinas, arcos y verjas (que se
	abren o se cruzan) y lo marcado con el atributo "Atravesable".
]]
local NO_SOLIDO = { "Door", "Puerta", "Gate", "Verja", "Cortina", "Curtain", "Arch", "Arco", "Water", "Agua", "Flower", "Flor", "Grass", "Hierba", "Leaf", "Hoja" }
local function solidificar(model)
	local n = 0
	for _, p in ipairs(model:GetDescendants()) do
		if p:IsA("BasePart") and not p.CanCollide and p.Transparency < 0.5 and p.Material ~= Enum.Material.Neon
			and not p:GetAttribute("Atravesable") then
			local s = p.Size
			local cf = p.CFrame
			-- tamaño en el mundo (las piezas giradas)
			local ex = math.abs(cf.RightVector.X) * s.X + math.abs(cf.UpVector.X) * s.Y + math.abs(cf.LookVector.X) * s.Z
			local ey = math.abs(cf.RightVector.Y) * s.X + math.abs(cf.UpVector.Y) * s.Y + math.abs(cf.LookVector.Y) * s.Z
			local ez = math.abs(cf.RightVector.Z) * s.X + math.abs(cf.UpVector.Z) * s.Y + math.abs(cf.LookVector.Z) * s.Z
			local abajo = cf.Position.Y - ey / 2
			if ey >= 1 and math.max(ex, ez) >= 1 and math.min(s.X, s.Y, s.Z) >= 0.4 and abajo < GRASS_TOP + 6 then
				local libre = false
				local q = p
				while q and q ~= model do
					for _, w in ipairs(NO_SOLIDO) do
						if string.find(q.Name, w, 1, true) then
							libre = true
							break
						end
					end
					if libre then
						break
					end
					q = q.Parent
				end
				if not libre then
					p.CanCollide = true
					n += 1
				end
			end
		end
	end
	return n
end
Lobby.solidificar = solidificar

--[[
	TIERRA DEBAJO DE LO QUE SE PISA (04/11/2026). El pasto animado de
	Roblox atraviesa las piezas finas que hay encima del terreno; así que,
	si el parque es terreno, debajo de cada pieza que toca el suelo (losas,
	plazas, suelos de salas, tiendas de campaña...) el terreno pasa a ser
	de tierra (Ground), con la misma altura. Las zonas temáticas y el lago
	no se tocan.
]]
local function groundUnderParts(model)
	if not Lobby.parkIsTerrain then
		return
	end
	local t = workspace:FindFirstChildOfClass("Terrain")
	local biomes = model:FindFirstChild("Biomes")
	local O = Lobby.ORIGIN
	local lake = lakeFrame()
	local lakeR = Lobby.LAKE.radius + 5
	local fence2 = (Lobby.FENCE_R - 1) ^ 2
	-- Las casillas (de 4) que pisa cada pieza, marcadas punto a punto por
	-- su huella de verdad (girada, o redonda si es un disco).
	local cells = {}
	local function mark(x, z)
		cells[math.floor(x / 4) * 100000 + math.floor(z / 4)] = true
	end
	for _, p in ipairs(model:GetDescendants()) do
		if p:IsA("BasePart") and p.Transparency < 1 and not (biomes and p:IsDescendantOf(biomes)) then
			local cf, size = p.CFrame, p.Size
			local pos = cf.Position
			local dx, dz = pos.X - O.X, pos.Z - O.Z
			local lx, lz = pos.X - lake.X, pos.Z - lake.Z
			if dx * dx + dz * dz < fence2 and lx * lx + lz * lz > lakeR * lakeR then
				local extY = math.abs(cf.RightVector.Y) * size.X + math.abs(cf.UpVector.Y) * size.Y + math.abs(cf.LookVector.Y) * size.Z
				extY /= 2
				if pos.Y - extY < GRASS_TOP + 0.6 and pos.Y + extY > GRASS_TOP - 0.5 then
					if p:IsA("Part") and p.Shape == Enum.PartType.Cylinder and math.abs(cf.RightVector.Y) > 0.95 then
						-- un disco: su círculo
						local r = size.Y / 2
						for u = -r, r, 2 do
							for v = -r, r, 2 do
								if u * u + v * v <= r * r then
									mark(pos.X + u, pos.Z + v)
								end
							end
						end
					else
						-- su huella: los dos ejes más horizontales de la pieza
						local axes = { { cf.RightVector, size.X }, { cf.UpVector, size.Y }, { cf.LookVector, size.Z } }
						table.sort(axes, function(a, b)
							return math.abs(a[1].Y) < math.abs(b[1].Y)
						end)
						local a1, a2 = axes[1], axes[2]
						for u = -a1[2] / 2, a1[2] / 2 + 0.01, math.min(2, math.max(a1[2], 0.1)) do
							for v = -a2[2] / 2, a2[2] / 2 + 0.01, math.min(2, math.max(a2[2], 0.1)) do
								local w = pos + a1[1] * u + a2[1] * v
								mark(w.X, w.Z)
							end
						end
					end
				end
			end
		end
	end
	-- El rastro de tierra por donde corren las líneas de los túneles.
	for _, path in ipairs(Lobby.tunnelPaths()) do
		for i = 1, #path.points - 1 do
			local a, b = path.points[i], path.points[i + 1]
			local n = math.ceil((b - a).Magnitude / 2)
			for s = 0, n do
				local q = a:Lerp(b, s / n)
				mark(q.X, q.Z)
			end
		end
	end
	-- Una sola lectura y escritura del terreno del parque (las dos capas de
	-- arriba): donde hay pasto en una casilla marcada, pasa a tierra. No
	-- cambia la altura.
	local RR = Lobby.FENCE_R + 1
	local region = Region3.new(Vector3.new(O.X - RR - 4, -8, O.Z - RR - 4), Vector3.new(O.X + RR + 4, 0, O.Z + RR + 4)):ExpandToGrid(4)
	local mats, occs = t:ReadVoxels(region, 4)
	local size = mats.Size
	local corner = region.CFrame.Position - region.Size / 2
	local cx0, cz0 = math.floor(corner.X / 4 + 0.5), math.floor(corner.Z / 4 + 0.5)
	for x = 1, size.X do
		for z = 1, size.Z do
			if cells[(cx0 + x - 1) * 100000 + (cz0 + z - 1)] then
				for y = 1, size.Y do
					if mats[x][y][z] == Enum.Material.Grass then
						mats[x][y][z] = Enum.Material.Ground
					end
				end
			end
		end
	end
	t:WriteVoxels(region, 4, mats, occs)
end

function Lobby.build(parent)
	local model = Instance.new("Model")
	model.Name = "Lobby"

	-- El agua del terreno (lago y lagunas): verde azulado profundo y algo
	-- de reflejo (04/11/2026; el celeste de Roblox por defecto era chillón).
	pcall(function()
		local terrain = workspace.Terrain
		terrain.WaterColor = rgb(62, 108, 112)
		terrain.WaterTransparency = 0.55
		terrain.WaterReflectance = 0.35
		terrain.WaterWaveSize = 0.08
		terrain.WaterWaveSpeed = 6
	end)

	plaza(model)
	for _, room in ipairs(Lobby.ROOMS) do
		if room.kind == "shop" then
			shopRoom(model, room)
		elseif room.kind == "music" then
			musicRoom(model, room)
		elseif room.kind == "daily" then
			dailyRoom(model, room)
		elseif room.kind == "community" then
			workshopRoom(model, room)
		elseif room.kind == "fame" then
			fameRoom(model, room)
		end
	end

	local walks = Instance.new("Model")
	walks.Name = "Walks"
	walks.Parent = model
	for _, rect in ipairs(Lobby.WALKS) do
		straightWalk(walks, rect)
	end
	for _, g in ipairs(Lobby.GARDENS) do
		if g.id == "lago" then
			-- el del lago llega a la raíz del muelle
			local center, toward = lakeFrame()
			gravelPath(walks, Lobby.at(g.from[1], g.from[2]), center + toward * (Lobby.LAKE.radius + 9), 4.5)
		else
			footpath(walks, g.from, g.at, g.id == "fuente" and 15 or 6)
		end
		GARDEN_BUILDERS[g.id](model, g)
	end
	friendDoor(model)
	-- los recorridos de los túneles, antes de repartir nada por el parque
	tunnels(model)
	parkourTower(model)
	academy(model)
	donorPath(model)
	minigames(model)
	worldZone(model)
	boardClub(model)
	biomes(model)
	parkFence(model)
	zoneWalls(model)
	-- Las bancas de los amigos, en sus paradas.
	for name in pairs(Lobby.NPC_BENCH_SIDE) do
		local cf = Lobby.benchFor(name)
		local bench = Instance.new("Model")
		bench.Name = "NPCBench"
		bench.Parent = model
		local bk = kit(bench, cf.Position, cf.LookVector)
		-- (04/11/2026: nogal y hierro forjado, como las bancas del parque)
		local wood, metal = rgb(126, 84, 52), rgb(46, 42, 44)
		bk.box("Seat", Vector3.new(4.4, 0.35, 1.6), 0, 1.2, 0, wood, Enum.Material.WoodPlanks, true)
		bk.box("Back", Vector3.new(4.4, 1.3, 0.3), 0, 2.15, -0.75, wood, Enum.Material.WoodPlanks, true)
		for _, x in ipairs({ -1.8, 1.8 }) do
			bk.box("Leg", Vector3.new(0.3, 1.1, 1.5), x, 0.55, 0, metal)
			bk.box("Arm", Vector3.new(0.3, 0.25, 1.6), x, 1.7, 0, metal)
		end
	end

	local rng = Random.new(2024)
	local park = Instance.new("Model")
	park.Name = "Park"
	park.Parent = model

	--[[
		EL CESPED. Una base de pasto y, encima, lo que le da vida:
		  - franjas de corte dentro de la avenida (verde claro, una si y otra
		    no), como un cesped cuidado;
		  - manchas de verdes distintos (mas claro, mas oscuro, amarillento)
		    sobre todo fuera, y lomas suaves;
		  - prados de flores, matas de pasto, matas y rocas.
	]]
	local thickness = 24
	local suelo = Lobby.ORIGIN + Vector3.new(0, GRASS_TOP - thickness / 2, 0)
	-- (Hasta el seto: fuera, las zonas tematicas son de terreno.)
	-- (04/11/2026, "ese verde me tiene cansado"): oliva profundo y apagado;
	-- las manchas y lomas de abajo van en tonos MUY cercanos (antes eran
	-- verdes claros y se leían como círculos pegados).
	local ground = disc(park, "ParkGround", suelo, (Lobby.FENCE_R + 4) * 2, thickness, rgb(100, 118, 74), Enum.Material.Grass, true)
	ground.CastShadow = false
	--[[
		EL SUELO DE TERRENO (04/11/2026, el dueño: "el pasto de Roblox, el
		normal, hace que el césped se vea poblado; lo necesito en todo,
		medio llenito"). El parque es ahora terreno de pasto de Roblox (el
		mismo de las zonas: su pasto animado crece solo si el sitio tiene
		activada la casilla Decoration del Terrain), con la superficie justo
		en GRASS_TOP. El disco de antes queda invisible y muy abajo, de red
		de seguridad. Debajo de lo que se pisa (caminos, salas, plazas) el
		terreno es de tierra, para que el pasto no atraviese los suelos (ver
		groundUnderParts, al final). En Lune no hay terreno: queda el disco.
	]]
	local parkTerrain = pcall(function()
		local t = workspace:FindFirstChildOfClass("Terrain")
		assert(t, "sin Terrain")
		local O = Lobby.ORIGIN
		local RR = Lobby.FENCE_R + 1
		-- Medido en Studio: con celdas llenas hasta y = -4 la superficie se
		-- ve en -2, y cada cuarto de la celda de encima ([-4, 0]) la sube 1
		-- stud. Así que: lleno hasta -4 y la capa de arriba a medias.
		t:FillCylinder(CFrame.new(O.X, -10, O.Z), 12, RR, Enum.Material.Grass)
		local occ = (GRASS_TOP + 2) / 4
		local lake = lakeFrame()
		local lakeIn, lakeOut = Lobby.LAKE.radius, Lobby.LAKE.radius + 4
		local region = Region3.new(Vector3.new(O.X - RR - 4, -4, O.Z - RR - 4), Vector3.new(O.X + RR + 4, 0, O.Z + RR + 4)):ExpandToGrid(4)
		local mats, occs = t:ReadVoxels(region, 4)
		local size = mats.Size
		local corner = region.CFrame.Position - region.Size / 2
		for x = 1, size.X do
			for z = 1, size.Z do
				local cx, cz = corner.X + (x - 0.5) * 4, corner.Z + (z - 0.5) * 4
				local dx, dz = cx - O.X, cz - O.Z
				if dx * dx + dz * dz < RR * RR then
					local ld = math.sqrt((cx - lake.X) ^ 2 + (cz - lake.Z) ^ 2)
					for y = 1, size.Y do
						if ld < lakeIn then
							mats[x][y][z], occs[x][y][z] = Enum.Material.Air, 0
						else
							mats[x][y][z] = ld < lakeOut and Enum.Material.Sand or Enum.Material.Grass
							occs[x][y][z] = occ
						end
					end
				end
			end
		end
		t:WriteVoxels(region, 4, mats, occs)
	end)
	Lobby.parkIsTerrain = parkTerrain
	if parkTerrain then
		ground.Transparency = 1
		-- (29/11/2026) por debajo de la Caverna (antes 40 más abajo: quedaba
		-- dentro de la cueva, entre -64 y -40)
		ground.CFrame = ground.CFrame - Vector3.new(0, 140, 0)
	end
	-- El hoyo del lago y su agua (Terrain).
	lakeWater(park, ground)
	-- (Las franjas de corte rectangulares se quitaron el 06/10/2026: el
	-- dueño las veia como "rectangulos mal colocados".)

	--[[
		EL BORDE (07/10/2026): un anillo de PEÑASCOS de bloques alrededor de
		todo el mapa (antes solo habia una pared invisible y se veia el
		vacio al final del cesped). Rocas grandes y giradas de 18 a 34 de
		alto (un salto llega a ~7: no se saltan), con algun pico mas alto,
		cada tramo del color de la zona que cierra: gris con musgo tras la
		granja, el otoño, el bambu y la selva; roja en el oeste; arenisca en
		el desierto y la sabana; gris azulado con nieve en el invierno.
	]]
	do
		-- (Fase 8, 04/11/2026: tonos apagados, como el campamento)
		local STYLE = {
			-- (21/11/2026, el dueño: "no son lindas") en las zonas verdes los
			-- peñascos eran un muro gris: ahora son colinas de hierba y
			-- hojarasca (4.º: el material de la roca)
			granja = { rgb(100, 126, 74), rgb(86, 114, 62), Enum.Material.Grass, Enum.Material.Grass },
			otono = { rgb(150, 108, 70), rgb(178, 112, 62), Enum.Material.LeafyGrass, Enum.Material.Ground },
			bambu = { rgb(98, 124, 80), rgb(84, 110, 70), Enum.Material.Grass, Enum.Material.Grass },
			selva = { rgb(72, 106, 62), rgb(60, 94, 54), Enum.Material.LeafyGrass, Enum.Material.Grass },
			oeste = { rgb(160, 102, 76), rgb(170, 116, 84), Enum.Material.Sandstone },
			desierto = { rgb(190, 164, 122), rgb(204, 182, 142), Enum.Material.Sand },
			sabana = { rgb(170, 144, 110), rgb(166, 150, 102), Enum.Material.Grass },
			invierno = { rgb(146, 152, 162), rgb(222, 226, 232), Enum.Material.Snow },
		}
		local erng = Random.new(31337)
		local edge = Instance.new("Model")
		edge.Name = "EdgeCliffs"
		edge.Parent = park
		local count = 178 -- (22/11/2026: el borde es más grande; antes 140)
		for i = 1, count do
			local deg = (i / count) * 360
			local zone = Lobby.biomeAt(Lobby.polar(deg, 400))
			local style = STYLE[zone and zone.id or "granja"]
			local r = Lobby.GROUND_RADIUS - 3 + erng:NextNumber(-2, 3)
			local h = erng:NextNumber(18, 30)
			local w = 2 * math.pi * r / count * erng:NextNumber(1.6, 2)
			local d = erng:NextNumber(14, 20)
			local at = Lobby.polar(deg, r, Lobby.BIOME_Y + h / 2 - 2)
			local face = CFrame.lookAt(at, Vector3.new(Lobby.ORIGIN.X, at.Y, Lobby.ORIGIN.Z))
			local rockColor = style[1]:Lerp(rgb(255, 255, 255), erng:NextNumber(-0.05, 0.12))
			local rock = Scenery.block(edge, at, Vector3.new(w, h, d), rockColor, 0, style[4] or (style[3] == Enum.Material.Sandstone and Enum.Material.Sandstone or Enum.Material.Slate))
			rock.Name = "EdgeRock"
			rock.CanCollide = true
			rock.CastShadow = false
			rock.CFrame = face * CFrame.Angles(erng:NextNumber(-0.1, 0.1), erng:NextNumber(-0.3, 0.3), erng:NextNumber(-0.08, 0.08))
			-- Lo de encima: musgo, hojas, arena o nieve.
			local cap = Scenery.block(edge, at, Vector3.new(w * 0.8, 1.6, d * 0.8), style[2], 0, style[3])
			cap.Name = "EdgeCap"
			cap.CanCollide = true
			cap.CastShadow = false
			cap.CFrame = rock.CFrame * CFrame.new(erng:NextNumber(-1, 1), h / 2 + 0.6, erng:NextNumber(-1, 1)) * CFrame.Angles(0, erng:NextNumber(-0.3, 0.3), 0)
			-- Y de vez en cuando un pico mas alto detras.
			if i % 3 == 0 then
				local ph = h + erng:NextNumber(8, 16)
				local peak = Scenery.block(edge, at, Vector3.new(w * 0.6, ph, d * 0.7), rockColor:Lerp(rgb(0, 0, 0), 0.06), 0, style[4] or Enum.Material.Slate)
				peak.Name = "EdgePeak"
				peak.CanCollide = true
				peak.CastShadow = false
				peak.CFrame = face * CFrame.new(erng:NextNumber(-3, 3), (ph - h) / 2 + 1, 5) * CFrame.Angles(0, erng:NextNumber(-0.4, 0.4), erng:NextNumber(-0.12, 0.12))
				if zone and zone.id == "invierno" then
					local snow = Scenery.block(edge, at, Vector3.new(w * 0.5, 1.4, d * 0.6), rgb(222, 226, 232), 0, Enum.Material.Snow)
					snow.Name = "EdgeCap"
					snow.CFrame = peak.CFrame * CFrame.new(0, ph / 2 + 0.5, 0)
				end
			end
		end
	end
	--[[
		LA PARED INVISIBLE: un anillo que nadie ve alrededor de todo el
		cesped, dentro de los peñascos, por si alguien trepa por algo.
	]]
	do
		local wallRadius = Lobby.GROUND_RADIUS - 6
		local segments = 92
		local seg = 2 * math.pi * wallRadius / segments + 2
		for i = 1, segments do
			local a = (i / segments) * math.pi * 2
			local at = Lobby.ORIGIN + Vector3.new(math.cos(a) * wallRadius, 40, math.sin(a) * wallRadius)
			local wall = Instance.new("Part")
			wall.Name = "EdgeWall"
			wall.Anchored = true
			wall.CanCollide = true
			wall.CanQuery = false
			wall.CanTouch = false
			wall.CastShadow = false
			wall.Transparency = 1
			wall.Size = Vector3.new(seg, 200, 2)
			wall.CFrame = CFrame.lookAt(at, Vector3.new(Lobby.ORIGIN.X, at.Y, Lobby.ORIGIN.Z))
			wall.Parent = park
		end
	end
	-- (04/11/2026: se quitaron los parches de césped y las lomas: eran
	-- discos planos de otro verde cuyos bordes dibujaban líneas curvas en
	-- el suelo, y las lomas tapaban los caminos de piedra. La variedad del
	-- suelo la da ahora el pasto alto del cliente, LobbyLife.)
	-- Prados de flores, matas de pasto, matas y rocas, sin pisar nada.
	local placed = { meadow = 0, tuft = 0, rock = 0, bush = 0 }
	for _ = 1, 900 do
		if placed.meadow >= 26 and placed.tuft >= 60 and placed.rock >= 14 and placed.bush >= 18 then
			break
		end
		local a = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(20, Lobby.AVENUE_RADIUS + 110)
		local at = Lobby.ORIGIN + Vector3.new(math.cos(a) * r, GRASS_TOP, math.sin(a) * r)
		if freeSpot(at) and math.abs(r - Lobby.AVENUE_RADIUS) > 6 then
			local roll = rng:NextNumber()
			-- (04/11/2026, campamento: sin prados de flores ni arbustos
			-- floridos sueltos. Y luego, "elimina las piedras o cosas
			-- pequeñas del suelo que ya no se verían": sin matas de pasto
			-- sueltas ni piedrecitas; el pasto alto lo pone el cliente,
			-- LobbyLife. Quedan pocas matas verdes.)
			if roll < 0.3 and placed.meadow < 26 then
				placed.meadow += 1
			elseif roll < 0.75 and placed.tuft < 60 then
				placed.tuft += 1
			elseif roll < 0.85 and placed.rock < 14 then
				placed.rock += 1
			elseif placed.bush < 8 then
				placed.bush += 1
				decor("arbusto", park, CFrame.new(at), { palette = "bosque", scale = rng:NextNumber(1, 1.5) })
			end
		end
	end

	--[[
		EL CAMPAMENTO (04/11/2026, el dueño: "la idea es que el lobby sea tipo
		un campamento; zonas libres muy verdes o coloridas rompen la idea;
		los árboles mal distribuidos se retiran"). Se quitaron las arboledas
		sueltas, la avenida de robles y cerezos y los árboles al azar de
		fuera. En su lugar:
		  - un BOSQUE DE PINOS en dos anillos junto al seto (el borde que
		    cierra el campamento) y una avenida de pinos;
		  - RINCONES DE ACAMPADA en los huecos: una fogata con troncos para
		    sentarse alrededor, dos tiendas de lona de cubitos (con mástil,
		    vientos y piquetas), leña apilada y un farol.
	]]
	local trees = {}
	local TREE_GAP = 11
	local function roomForTree(p)
		for _, q in ipairs(trees) do
			local dx, dz = p.X - q.X, p.Z - q.Z
			if dx * dx + dz * dz < TREE_GAP * TREE_GAP then
				return false
			end
		end
		table.insert(trees, p)
		return true
	end
	-- La avenida: pinos a distancias iguales.
	local count = 30
	for i = 1, count do
		local a = (i / count) * math.pi * 2
		local at = Lobby.ORIGIN + Vector3.new(math.cos(a) * Lobby.AVENUE_RADIUS, GRASS_TOP, math.sin(a) * Lobby.AVENUE_RADIUS)
		if freeSpot(at) and roomForTree(at) then
			-- la avenida, ordenada: clásicos y esbeltos alternos
			pineAt(park, CFrame.new(at), rng, rng:NextNumber(1.4, 1.7), i % 2 == 0 and "esbelto" or "clasico")
		end
	end
	-- El bosque del borde: un anillo de pinos junto al seto (04/11/2026:
	-- había dos y eran demasiadas piezas), y ninguno delante de
	-- las puertas de las zonas (el dueño: "algunos pinos tapan las
	-- puertas"): se deja libre un pasillo ancho en cada camino.
	local function clearOfGates(at)
		local deg = math.deg(math.atan2(at.Z - Lobby.ORIGIN.Z, at.X - Lobby.ORIGIN.X))
		local r = ((at - Lobby.ORIGIN) * Vector3.new(1, 0, 1)).Magnitude
		for _, b in ipairs(Lobby.BIOMES) do
			local diff = math.abs((deg - b.angle + 540) % 360 - 180)
			if math.rad(diff) * r < 18 then
				return false
			end
		end
		return true
	end
	for ring, r in ipairs({ Lobby.FENCE_R - 14 }) do
		local n = math.floor(2 * math.pi * r / 18)
		for i = 1, n do
			local a = (i + (ring == 2 and 0.5 or 0)) / n * math.pi * 2 + rng:NextNumber(-0.02, 0.02)
			local rr = r + rng:NextNumber(-3, 3)
			local at = Lobby.ORIGIN + Vector3.new(math.cos(a) * rr, GRASS_TOP, math.sin(a) * rr)
			if freeSpot(at) and clearOfGates(at) and roomForTree(at) then
				pineAt(park, CFrame.new(at), rng, rng:NextNumber(1.6, 2.2))
			end
		end
	end

	-- Una tienda de lona de cubitos: dos faldones, la trasera en escalones,
	-- la entrada abierta, mástil, vientos y piquetas.
	local CANVAS = { rgb(214, 196, 158), rgb(150, 120, 78), rgb(118, 124, 86), rgb(168, 92, 70) }
	local function tent(cf, color)
		local m = Instance.new("Model")
		m.Name = "CampTent"
		m.Parent = park
		local function b(size, at, c, mat)
			local p = Scenery.block(m, cf.Position, size, c, 0, mat or Enum.Material.Fabric)
			p.CFrame = cf * at
			return p
		end
		local W, D, Hh = 6, 7, 4.6
		local ang = math.atan(Hh / (W / 2))
		local len = math.sqrt(Hh * Hh + (W / 2) * (W / 2)) + 0.3
		for _, side in ipairs({ -1, 1 }) do
			b(Vector3.new(0.25, len, D), CFrame.new(side * W / 4, Hh / 2, 0) * CFrame.Angles(0, 0, side * (math.pi / 2 - ang)), color)
		end
		-- la trasera, en escalones
		for s = 0, 5 do
			local w = W * (1 - (s + 0.5) / 6)
			b(Vector3.new(w, Hh / 6, 0.2), CFrame.new(0, (s + 0.5) * Hh / 6, D / 2), color:Lerp(rgb(0, 0, 0), 0.1))
		end
		-- la entrada: dos solapas abiertas hacia fuera
		for _, side in ipairs({ -1, 1 }) do
			b(Vector3.new(1.4, Hh * 0.8, 0.15), CFrame.new(side * 1.6, Hh * 0.4, -D / 2 - 0.4) * CFrame.Angles(0, side * 0.7, 0), color:Lerp(rgb(255, 255, 255), 0.08))
		end
		b(Vector3.new(0.3, Hh + 0.6, 0.3), CFrame.new(0, (Hh + 0.6) / 2, -D / 2 - 0.1), rgb(90, 60, 38), Enum.Material.WoodPlanks)
		b(Vector3.new(0.25, 0.25, D + 0.6), CFrame.new(0, Hh, 0), rgb(90, 60, 38), Enum.Material.WoodPlanks)
		-- vientos y piquetas
		for _, side in ipairs({ -1, 1 }) do
			for _, z in ipairs({ -D / 2 + 0.6, D / 2 - 0.6 }) do
				local top = cf * CFrame.new(side * W / 4, Hh * 0.55, z)
				local peg = cf * CFrame.new(side * (W / 2 + 1.6), 0.15, z)
				local d = peg.Position - top.Position
				local rope = Scenery.block(m, top.Position, Vector3.new(0.08, 0.08, d.Magnitude), rgb(200, 186, 150))
				rope.CFrame = CFrame.lookAt((top.Position + peg.Position) / 2, peg.Position)
				b(Vector3.new(0.25, 0.5, 0.25), CFrame.new(side * (W / 2 + 1.6), 0.1, z), rgb(70, 50, 34), Enum.Material.WoodPlanks)
			end
		end
		-- suelo de la tienda
		b(Vector3.new(W - 0.4, 0.08, D), CFrame.new(0, 0.04, 0), rgb(90, 84, 70))
		return m
	end

	-- Un rincón de acampada alrededor de su fogata.
	local function campsite(center, seed)
		local crng = Random.new(seed)
		decor("fogata", park, CFrame.new(center), { palette = "bosque", scale = 1.3 })
		-- troncos para sentarse, mirando a la fogata
		for k = 0, 2 do
			local a = k / 3 * math.pi * 2 + crng:NextNumber(-0.3, 0.3)
			local p = center + Vector3.new(math.cos(a) * 6, 0, math.sin(a) * 6)
			local side = Vector3.new(-math.sin(a), 0, math.cos(a))
			-- (troncos de madera oscura: el de Decor salía naranja)
			decor("tronco", park, CFrame.lookAt(p, p + side), { palette = "bosque", yaw = 0, length = 5, tint = rgb(96, 70, 50), tintAmount = 0.55 })
		end
		-- dos tiendas, mirando a la fogata
		local base = crng:NextNumber(0, math.pi * 2)
		for t = 0, 1 do
			local a = base + t * 1.9
			local p = center + Vector3.new(math.cos(a) * 14, 0, math.sin(a) * 14)
			if freeSpot(p) then
				tent(CFrame.lookAt(p, Vector3.new(center.X, p.Y, center.Z)), CANVAS[(seed + t) % #CANVAS + 1])
			end
		end
		-- leña apilada y un farol
		local wa = base + 3.6
		local wp = center + Vector3.new(math.cos(wa) * 10, 0, math.sin(wa) * 10)
		for row = 0, 2 do
			for k = 0, 3 - row do
				local log = Scenery.block(park, wp, Vector3.new(0.7, 0.7, 3), rgb(120, 82, 52), 0, Enum.Material.WoodPlanks)
				log.CFrame = CFrame.lookAt(wp, wp + Vector3.new(math.cos(wa), 0, math.sin(wa))) * CFrame.new((k - (3 - row) / 2) * 0.75, 0.35 + row * 0.68, 0)
			end
		end
		local la = base + 4.4
		streetLamp(park, center + Vector3.new(math.cos(la) * 9, 0, math.sin(la) * 9))
	end
	for i, c in ipairs(Lobby.campSites()) do
		roomForTree(c)
		campsite(c, i * 31)
	end

	--[[
		OPTIMIZACION: lo que solo adorna no participa en la fisica ni en los
		rayos (CanQuery/CanTouch), y lo pequeno no echa sombra.
	]]
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			if not d.CanCollide then
				d.CanTouch = false
				d.CanQuery = false
			end
			local size = d.Size
			if math.max(size.X, size.Y, size.Z) < 2.5 then
				d.CastShadow = false
			end
		end
	end

	-- (29/11/2026) LA CAVERNA bajo el parque (el segundo piso del Campamento;
	-- PLAN_LOBBY_ARRIBA_ABAJO.md): cueva de terreno, ambiente y montacargas
	-- (29/11/2026, TANDA 3) bajan a su gruta, enteros (sus disparadores van
	-- dentro): la Academia, el Taller y el Escenario. Se construyen arriba
	-- como siempre y aquí se mueven: lo de arriba (centro y frente hacia la
	-- plaza) va al centro de su gruta, con el frente hacia el centro de la cueva.
	do
		local academia = model:FindFirstChild("Academy")
		if academia then
			academia:PivotTo(Lobby.bajadaAcademia() * academia:GetPivot())
			-- (el ancla del profe ya se puso con Lobby.tutorSpot(), que da el
			-- sitio de abajo: se vuelve a poner, si no, bajaba dos veces)
			local spot = academia:FindFirstChild("TutorSpot", true)
			if spot then
				spot.CFrame = Lobby.tutorSpot()
			end
		end
		for _, par in ipairs({ { "Room_taller", "taller" }, { "Room_baile", "baile" } }) do
			local g = model:FindFirstChild(par[1])
			local room = Lobby.room(par[2])
			if g and room then
				local _, toward = Lobby.roomFrame(room)
				toward = axisToward(toward)
				local cf, _ = g:GetBoundingBox()
				local c = Vector3.new(cf.Position.X, 0, cf.Position.Z)
				local arriba = CFrame.fromMatrix(c, Vector3.yAxis:Cross(toward), Vector3.yAxis, toward)
				g:PivotTo(Caverna.grutaFrame(par[2], Lobby.ORIGIN) * arriba:Inverse() * g:GetPivot())
			end
		end
	end
	-- (29/11/2026, TANDA 5) el Escenario, el Gran Teclado y el Calderón de la
	-- historia, arriba al este (todo en silencio: gris; el progreso de cada
	-- jugador lo pinta su cliente más adelante)
	do
		local ok, err = pcall(function()
			local CL = require(script.Parent:WaitForChild("Historia"):WaitForChild("Lobby1"):WaitForChild("ConstruirLobby1"))
			local f = Lobby.escenarioHistoriaFrame()
			local c = Lobby.ESCENARIO_HISTORIA.calderon
			CL.construir(f, model, { calderon = f * CFrame.new(c[1], c[2], c[3]) })
		end)
		if not ok then
			warn("[Lobby] el Escenario de la historia no se pudo armar: " .. tostring(err))
		end
		-- (30/11/2026) LA FASE 7: el Mirador, el Muelle, el Foso y la Cámara del Eco
		local ok7, err7 = pcall(function()
			local CL2 = require(script.Parent:WaitForChild("Historia"):WaitForChild("Lobby2"):WaitForChild("ConstruirLobby2"))
			local fr = Lobby.fase7Frames()
			local lob2 = CL2.construir(fr.foso, model, { mirador = fr.mirador, muelle = fr.muelle, foso = fr.foso, camaraEco = fr.eco })
			local zm = lob2.modelo:FindFirstChild("Zona_Muelle")
			-- sin el agua del paquete: el lago es el de la pesca
			local agua = zm and zm:FindFirstChild("Lago", true)
			if agua then
				agua:Destroy()
			end
			-- y los pinos que pisaba el Muelle, fuera (a mano: el parque aún no
			-- está en el mundo y las búsquedas de piezas no lo ven)
			if zm then
				local partes = {}
				for _, p in zm:GetDescendants() do
					if p:IsA("BasePart") and p.Name ~= "Anclas" then
						table.insert(partes, p)
					end
				end
				for _, nombre in ipairs({ "Garden_lago", "Park" }) do
					local g = model:FindFirstChild(nombre)
					for _, pino in ipairs(g and g:GetChildren() or {}) do
						if pino:IsA("Model") and pino.Name == "Pino" then
							local pos = pino:GetPivot().Position
							for _, p in ipairs(partes) do
								local q = p.CFrame:PointToObjectSpace(pos)
								if math.abs(q.X) < p.Size.X / 2 + 3 and math.abs(q.Z) < p.Size.Z / 2 + 3 and math.abs(q.Y) < p.Size.Y / 2 + 14 then
									pino:Destroy()
									break
								end
							end
						end
					end
				end
			end
		end)
		if not ok7 then
			warn("[Lobby] la Fase 7 no se pudo armar: " .. tostring(err7))
		end
		local s = Lobby.ESCENARIO_HISTORIA.sendero
		gravelPath(model, Lobby.ORIGIN + Vector3.new(s[1][1], GRASS_TOP, s[1][2]), Lobby.ORIGIN + Vector3.new(s[2][1], GRASS_TOP, s[2][2]), 4.5)
	end
	Caverna.construir(model, Lobby.ORIGIN)
	-- (29/11/2026, tanda 3) LA GALERÍA, UNIDA A LA CAVERNA: PENDIENTE. Dentro
	-- de su sala no cabe el montacargas (comprobado con Play: mesas y pilares
	-- en todos los rincones). Va en un hueco nuevo en una pared de la sala;
	-- `Caverna.montacargasGaleria(cav, ORIGIN, marcoArriba)` ya lo arma, y su
	-- sitio de abajo (Caverna.ASCENSOR_GALERIA, junto al Club) está reservado.
	solidificar(model)
	groundUnderParts(model)
	-- (18/11/2026) el hueco de la escalera de la Galería
	Lobby.carveGaleria()

	-- Donde aparece quien entra: en la plaza, al sur del disco.
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Spawn"
	spawn.Anchored = true
	spawn.CanCollide = false
	spawn.Transparency = 1
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Size = Vector3.new(8, 1, 8)
	spawn.CFrame = Lobby.spawnFrame(nil) - Vector3.new(0, 3, 0)
	spawn.Parent = model

	model.Parent = parent
	return model
end

--[[
	EL GRAFO DE PASEO de los amigos (LobbyNPCs): puntos de la rejilla por
	los que se anda sin atravesar nada, y cuales se unen. `stop`: un sitio
	donde un NPC se para un rato a mirar (la tienda, la pista, el lago...).
	Todo cae sobre la plaza, una calle, un sendero o un jardin, y lo que
	sale de la plaza pasa por un hueco de los setos (lo comprueba una
	prueba).
]]
Lobby.WALKERS = {
	nodes = {
		-- La plaza: un anillo alrededor del disco.
		pN = { 20, 14.8 }, pNE = { 23.9, 16.1 }, pE = { 25.2, 20 }, pSE = { 23.9, 23.9 },
		pS = { 20, 25.2, stop = true }, pSW = { 16.1, 23.9 }, pW = { 14.8, 20 }, pNW = { 16.1, 16.1 },
		-- Calles y salas.
		sN = { 19, 12.5 }, shop = { 18.5, 6.4, stop = true },
		-- (12/11/2026) al final de la calle del este, la cabaña de los
		-- donadores; el Escenario, detrás, por su sendero (STAGE_PATH)
		sE = { 28.5, 20 }, donors = { 30.4, 20, stop = true },
		-- (29/11/2026) el Escenario y el Taller bajaron a la Caverna: los
		-- amigos ya no van a sus sitios de arriba (antes stagePath, music y
		-- taller). Volverán cuando se ordene lo de arriba (tanda 5).
		sSW = { 17.5, 28.5 }, daily = { 17.5, 32.4, stop = true },
		sSE = { 25.25, 28.5 },
		sW = { 11.5, 20 }, fame = { 7.6, 20, stop = true },
		-- Senderos y jardines de las esquinas.
		cNW = { 14.4, 14.4 }, fuente = { 8.4, 8.4, stop = true, act = "sit" },
		-- La puerta de la roca, por donde entran y salen (Lobby.DOOR).
		pathNW = { 11.4, 11.4 }, puerta = { 10.83, 11.97 },
		-- (04/11/2026: el lago se fue a su zona; de esta esquina sale ahora
		-- el sendero de la lluvia de notas)
		cNE = { 25.6, 14.4 },
		cSW = { 14.4, 25.6 }, picnic = { 10.3, 29.7, stop = true, act = "sit" },
		cSE = { 25.6, 25.6 }, molino = { 30.2, 30.2, stop = true, act = "sit" },
	},
	edges = {
		{ "pN", "pNE" }, { "pNE", "pE" }, { "pE", "pSE" }, { "pSE", "pS" },
		{ "pS", "pSW" }, { "pSW", "pW" }, { "pW", "pNW" }, { "pNW", "pN" },
		{ "pN", "sN" }, { "sN", "shop" },
		{ "pE", "sE" }, { "sE", "donors" },
		{ "pSW", "sSW" }, { "sSW", "daily" },
		{ "pSE", "sSE" },
		{ "pW", "sW" }, { "sW", "fame" },
		{ "pNW", "cNW" }, { "cNW", "pathNW" }, { "pathNW", "fuente" }, { "pathNW", "puerta" },
		{ "pNE", "cNE" },
		{ "pSW", "cSW" }, { "cSW", "picnic" },
		{ "pSE", "cSE" }, { "cSE", "molino" },
	},
}

--[[
	LAS BANCAS DE LOS AMIGOS (06/10/2026): en las paradas con act = "sit"
	(la fuente, el picnic, el molino) hay una banca a un lado del camino,
	mirando al punto de la parada; el amigo va, se sienta un rato y sigue.
	Su sitio sale de los datos (no del mapa: streaming).
]]
Lobby.NPC_BENCH_SIDE = { fuente = 1, picnic = -1, molino = 1 }
function Lobby.benchFor(name)
	local node = Lobby.WALKERS.nodes[name]
	local p = Lobby.at(node[1], node[2], -0.25)
	local d = ((Lobby.ORIGIN - p) * Vector3.new(1, 0, 1)).Unit
	local s = Vector3.new(-d.Z, 0, d.X) * (Lobby.NPC_BENCH_SIDE[name] or 1)
	local center = p + s * 6
	-- Mira al camino (hacia la parada).
	return CFrame.lookAt(center, center - s)
end
-- El centro del lago (para que el que pesca mire al agua).
function Lobby.lakeCenter()
	return lakeFrame()
end

----------------------------------------------------------------------
-- Vida (cliente)
----------------------------------------------------------------------

-- El ritmo al que late la plaza (la musica del lobby va a este tempo).
Lobby.BEAT_BPM = 120

--[[
	La linea viva: da la vuelta a la plaza por el borde, en zigzag, y se
	dibuja sola como en el juego: crece tramo a tramo con su cabeza
	delante, recoge los diamantes que hay en el camino, pasa por dos cajas
	checkpoint, y al cerrar la vuelta se apaga y vuelve a empezar.
]]
--[[
	Redondea las esquinas de un camino cerrado: cada vertice se cambia por
	un arco corto (Bezier) que entra y sale en la misma direccion. Un giro
	de 90 grados en seco se ve agresivo aunque este bien dibujado; esto es
	lo que lo hace suave. `radius` es cuanto se recorta de cada lado.
]]
local function roundCorners(points, radius, steps)
	local closed = (points[1] - points[#points]).Magnitude < 0.01
	local src = closed and table.move(points, 1, #points - 1, 1, {}) or points
	local n = #src
	if n < 3 then
		return points
	end
	local out = {}
	for i = 1, n do
		local prev = src[(i - 2) % n + 1]
		local v = src[i]
		local next_ = src[i % n + 1]
		local inDir, outDir = v - prev, next_ - v
		local inLen, outLen = inDir.Magnitude, outDir.Magnitude
		if inLen < 0.01 or outLen < 0.01 then
			table.insert(out, v)
		else
			local r = math.min(radius, inLen / 2, outLen / 2)
			local a = v - inDir.Unit * r
			local b = v + outDir.Unit * r
			for s = 0, steps do
				local k = s / steps
				-- Bezier cuadratica: a -> v -> b.
				table.insert(out, (a:Lerp(v, k)):Lerp(v:Lerp(b, k), k))
			end
		end
	end
	if closed then
		table.insert(out, out[1])
	end
	return out
end

function Lobby.livePath()
	local points = {}
	local lo, hi = 14.5, 25.5
	local corners = { { lo, lo }, { hi, lo }, { hi, hi }, { lo, hi } }
	for c = 1, 4 do
		local a, b = corners[c], corners[c % 4 + 1]
		local steps = 5
		for s = 0, steps - 1 do
			local k0, k1 = s / steps, (s + 1) / steps
			local x0, y0 = a[1] + (b[1] - a[1]) * k0, a[2] + (b[2] - a[2]) * k0
			local x1, y1 = a[1] + (b[1] - a[1]) * k1, a[2] + (b[2] - a[2]) * k1
			-- Hacia adentro de la plaza, en los tramos impares.
			local inward = (s % 2 == 1) and 0.45 or 0
			local nx, ny = 20 - (x0 + x1) / 2, 20 - (y0 + y1) / 2
			local len = math.sqrt(nx * nx + ny * ny)
			nx, ny = nx / len * inward, ny / len * inward
			table.insert(points, Lobby.at(x0 + nx, y0 + ny, 0.2))
			table.insert(points, Lobby.at(x1 + nx, y1 + ny, 0.2))
		end
	end
	table.insert(points, points[1])
	-- Los giros se redondean: la linea gira como gira una linea de verdad.
	return roundCorners(points, 2.2, 5)
end

--[[
	LA CÚPULA (04/11/2026, el dueño: "una cúpula de vidrio que encierre la
	zona del lobby, no la de los biomas, bien trabajadita, con madera").
	Un invernadero enorme sobre el parque, justo por fuera del seto:
	  - la PARED: un zócalo de piedra, postes de nogal en cada costilla,
	    vidrio entre ellos con un travesaño de latón y una viga de nogal
	    arriba; en cada puerta de zona, un PORTAL abierto con su marco;
	  - la CÚPULA: un casquete de esfera de paneles de vidrio entre
	    costillas de nogal (meridianos) y aros de latón;
	  - la LINTERNA de arriba: un octógono de vidrio con postes de nogal,
	    tejado escalonado de pizarra y remate de latón.
	Las costillas caen entre las puertas: cada puerta queda en el centro
	de un vano. Solo adorna: no choca, no se pisa y no echa sombra (la
	arma el cliente, buildLife, no viaja por la red). Bajo ella cabe la
	torre del ritmo; los pájaros vuelan dentro.
]]
-- (04/11/2026, segunda vuelta, el dueño: "más trabajada, más realista,
-- como una cúpula real"): 12 aros, parteluces, ventilas, contrafuertes,
-- arcos en las puertas, canalón, linterna con cupulita y lámpara de araña.
Lobby.DOME = { radius = 297, wall = 12, top = 190, ribs = 40, rings = 12, oculus = 14 }

function Lobby.buildDome(parent)
	local D = Lobby.DOME
	local model = Instance.new("Model")
	model.Name = "Dome"
	model.Parent = parent
	local O = Lobby.ORIGIN
	local y0 = GRASS_TOP
	local walnut, walnutD = rgb(107, 68, 41), rgb(74, 46, 28)
	local brass, copper = rgb(196, 150, 70), rgb(150, 98, 64)
	local stone, stoneD, slate = rgb(132, 126, 118), rgb(108, 102, 96), rgb(58, 54, 62)
	local iron = rgb(46, 42, 44)
	local GLASS = rgb(206, 226, 230)
	local vrng = Random.new(2611)
	local function part(name, size, cf, color, material, transparency)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Size = size
		p.CFrame = cf
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		p.Transparency = transparency or 0
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = model
		return p
	end
	-- el vidrio, con un pelo de variación (vidrio viejo, soplado a mano)
	local function glass(name, size, cf)
		local c = GLASS:Lerp(rgb(214, 222, 200), vrng:NextNumber(0, 0.5))
		return part(name, size, cf, c, Enum.Material.Glass, 0.85 + vrng:NextNumber(-0.03, 0.03))
	end
	local function beam(name, a, b, thick, color, material)
		local len = (b - a).Magnitude
		return part(name, Vector3.new(thick, thick, len + thick * 0.5), CFrame.lookAt((a + b) / 2, b), color, material)
	end
	local light = function(p, range, brightness)
		local l = Instance.new("PointLight")
		l.Color = rgb(255, 200, 140)
		l.Range = range
		l.Brightness = brightness
		l.Parent = p
	end
	local N = D.ribs
	local step = math.pi * 2 / N
	local R = D.radius
	local function isGate(j)
		local mid = math.deg((j + 0.5) * step) % 360
		for _, b in ipairs(Lobby.BIOMES) do
			if math.abs((mid - b.angle + 540) % 360 - 180) < 1 then
				return true
			end
		end
		return false
	end
	local function onRing(a, r, y)
		return Vector3.new(O.X + math.cos(a) * r, y, O.Z + math.sin(a) * r)
	end

	-- LA PARED: zócalo de piedra, contrafuertes, postes, vidrio y portales
	local PLINTH = 2.6
	local wallTop = y0 + D.wall
	for j = 0, N - 1 do
		local a0, a1 = j * step, (j + 1) * step
		local p0, p1 = onRing(a0, R, y0), onRing(a1, R, y0)
		local mid = (p0 + p1) / 2
		local along = (p1 - p0).Unit
		local chord = (p1 - p0).Magnitude
		local frame = CFrame.fromMatrix(mid, along, Vector3.yAxis) -- x a lo largo, z de dentro a fuera
		local outward = Vector3.new(mid.X - O.X, 0, mid.Z - O.Z).Unit
		local gate = isGate(j)
		-- el zócalo (se abre en las puertas) y su albardilla
		if gate then
			for _, s in ipairs({ -1, 1 }) do
				local w = chord / 2 - 8
				part("DomePlinth", Vector3.new(w, PLINTH, 3), frame * CFrame.new(s * (8 + w / 2), PLINTH / 2, 0), stone, Enum.Material.Cobblestone)
				part("DomePlinthCap", Vector3.new(w, 0.4, 3.4), frame * CFrame.new(s * (8 + w / 2), PLINTH + 0.2, 0), stoneD, Enum.Material.Slate)
			end
		else
			part("DomePlinth", Vector3.new(chord + 0.6, PLINTH, 3), frame * CFrame.new(0, PLINTH / 2, 0), stone, Enum.Material.Cobblestone)
			part("DomePlinthCap", Vector3.new(chord + 0.6, 0.4, 3.4), frame * CFrame.new(0, PLINTH + 0.2, 0), stoneD, Enum.Material.Slate)
		end
		-- el contrafuerte de piedra por fuera, en la costilla, en dos cuerpos
		local pier = onRing(a0, R + 2.2, y0)
		local pierFrame = CFrame.lookAt(pier, pier + Vector3.new(math.cos(a0), 0, math.sin(a0)))
		part("DomeButtress", Vector3.new(2.6, 6, 3.6), pierFrame * CFrame.new(0, 3, 0), stone, Enum.Material.Cobblestone)
		part("DomeButtress", Vector3.new(2.2, 5, 2.4), pierFrame * CFrame.new(0, 8.2, 0.5), stoneD, Enum.Material.Cobblestone)
		part("DomeButtressCap", Vector3.new(2.6, 0.5, 2.8), pierFrame * CFrame.new(0, 10.9, 0.5) * CFrame.Angles(math.rad(-20), 0, 0), slate, Enum.Material.Slate)
		-- el poste de nogal con su remate (ojo: en `frame`, +z es hacia dentro)
		part("DomePost", Vector3.new(1.6, D.wall - PLINTH, 1.6), CFrame.new(p0 + Vector3.new(0, (D.wall + PLINTH) / 2, 0)), walnut, Enum.Material.WoodPlanks)
		part("DomePostCap", Vector3.new(2, 0.5, 2), CFrame.new(p0 + Vector3.new(0, D.wall + 0.25, 0)), brass, Enum.Material.Metal)
		-- la viga de anillo (la que recibe la cúpula), con pernos de latón,
		-- y el canalón de cobre por fuera
		part("DomeWallBeam", Vector3.new(chord + 1.6, 1.4, 2), frame * CFrame.new(0, D.wall + 0.7, 0), walnutD, Enum.Material.WoodPlanks)
		for _, bx in ipairs({ -chord / 4, chord / 4 }) do
			part("DomeBolt", Vector3.new(0.4, 0.4, 0.2), frame * CFrame.new(bx, D.wall + 0.7, 1.05), brass, Enum.Material.Metal)
		end
		part("DomeGutter", Vector3.new(chord + 1.4, 0.6, 0.8), frame * CFrame.new(0, D.wall + 1.2, -1.4), copper, Enum.Material.Metal)
		local paneH = D.wall - PLINTH - 0.4
		local paneY = PLINTH + 0.4 + paneH / 2
		if gate then
			-- EL PORTAL: dos jambas, un arco de dovelas de nogal y faroles
			local side = (chord - 1.6) / 2 - 8
			for _, s in ipairs({ -1, 1 }) do
				local cx = s * (8 + side / 2)
				glass("DomePane", Vector3.new(side, paneH, 0.3), frame * CFrame.new(cx, paneY, 0))
				part("DomeRail", Vector3.new(side, 0.3, 0.5), frame * CFrame.new(cx, paneY, 0), brass, Enum.Material.Metal)
				part("DomeDoorPost", Vector3.new(1.6, 5, 2.2), frame * CFrame.new(s * 7.6, 2.5, 0), stoneD, Enum.Material.Cobblestone)
				local lamp = part("DomeDoorLantern", Vector3.new(0.8, 1.1, 0.8), frame * CFrame.new(s * 9.4, 6, 1.4), rgb(255, 206, 140), Enum.Material.Neon)
				light(lamp, 12, 0.7)
				part("DomeDoorLanternCap", Vector3.new(1, 0.25, 1), frame * CFrame.new(s * 9.4, 6.7, 1.4), iron, Enum.Material.Metal)
				part("DomeDoorLanternArm", Vector3.new(0.15, 0.15, 1.2), frame * CFrame.new(s * 9.4, 6.8, 0.8), iron, Enum.Material.Metal)
			end
			-- el arco: dovelas en semicírculo, de jamba a jamba
			local ac, ar = 4, 6.8
			local segs = 9
			for s = 0, segs - 1 do
				local t0, t1 = s / segs * math.pi, (s + 1) / segs * math.pi
				local q0 = frame * CFrame.new(math.cos(t0) * ar, ac + math.sin(t0) * ar, 0)
				local q1 = frame * CFrame.new(math.cos(t1) * ar, ac + math.sin(t1) * ar, 0)
				local seg = beam("DomeArch", q0.Position, q1.Position, 1.6, s % 2 == 0 and walnutD or walnut, Enum.Material.WoodPlanks)
				seg.Size = Vector3.new(2.2, 1.6, seg.Size.Z)
			end
			part("DomeKeystone", Vector3.new(1.6, 1.8, 2.4), frame * CFrame.new(0, ac + ar + 0.2, 0), brass, Enum.Material.Metal)
			part("DomeDoorHeader", Vector3.new(17.4, 0.8, 2), frame * CFrame.new(0, D.wall - 0.4, 0), walnutD, Enum.Material.WoodPlanks)
		else
			-- vidrio en dos hojas con su parteluz y travesaño
			for _, s in ipairs({ -1, 1 }) do
				local w = (chord - 1.6) / 2
				glass("DomePane", Vector3.new(w - 0.2, paneH, 0.3), frame * CFrame.new(s * w / 2, paneY, 0))
			end
			part("DomeMullion", Vector3.new(0.4, paneH, 0.5), frame * CFrame.new(0, paneY, 0), walnutD, Enum.Material.WoodPlanks)
			part("DomeRail", Vector3.new(chord - 1.6, 0.3, 0.5), frame * CFrame.new(0, paneY + paneH * 0.15, 0), brass, Enum.Material.Metal)
		end
	end

	-- LA CÚPULA: un casquete de esfera que nace en la pared y sube hasta
	-- `top`; se divide en `rings` aros y `ribs` costillas hasta la linterna.
	local H = D.top - D.wall
	local S = (R * R + H * H) / (2 * H)
	local cy = wallTop + H - S
	local phi0 = math.asin(R / S)
	local phiTop = math.asin(D.oculus / S)
	local function P(i, j)
		local phi = phi0 + (phiTop - phi0) * (i / D.rings)
		local a = j * step
		return Vector3.new(O.X + S * math.sin(phi) * math.cos(a), cy + S * math.cos(phi), O.Z + S * math.sin(phi) * math.sin(a))
	end
	for i = 0, D.rings - 1 do
		for j = 0, N - 1 do
			local A, B, C, Dd = P(i, j), P(i, j + 1), P(i + 1, j), P(i + 1, j + 1)
			local center = (A + B + C + Dd) / 4
			local right = ((B - A) + (Dd - C)) / 2
			local up = (C + Dd) / 2 - (A + B) / 2
			local normal = right:Cross(up).Unit
			local upO = normal:Cross(right).Unit
			local w = ((B - A).Magnitude + (Dd - C).Magnitude) / 2
			local cf = CFrame.fromMatrix(center, right.Unit, upO)
			-- algunas VENTILAS abiertas (en el tercer aro, una de cada cinco)
			if i == 3 and j % 5 == 2 then
				local hinge = cf * CFrame.new(0, up.Magnitude / 2, 0)
				glass("DomeVent", Vector3.new(w * 0.9, up.Magnitude * 0.9, 0.25), hinge * CFrame.Angles(math.rad(-14), 0, 0) * CFrame.new(0, -up.Magnitude * 0.45, 0))
				part("DomeVentFrame", Vector3.new(w * 0.92, 0.3, 0.4), hinge * CFrame.Angles(math.rad(-14), 0, 0) * CFrame.new(0, -up.Magnitude * 0.9, 0), walnutD, Enum.Material.WoodPlanks)
			else
				glass("DomePanel", Vector3.new(w, up.Magnitude, 0.25), cf)
			end
			-- el parteluz del panel (glazing bar), la costilla y el aro
			if i < D.rings - 3 then
				part("DomeGlazingBar", Vector3.new(0.35, up.Magnitude, 0.35), cf, walnutD, Enum.Material.WoodPlanks)
			end
			beam("DomeRib", A, C, 1.3, walnut, Enum.Material.WoodPlanks)
			if i > 0 then
				beam("DomeHoop", A, B, i % 3 == 0 and 1 or 0.6, i % 3 == 0 and walnutD or brass, i % 3 == 0 and Enum.Material.WoodPlanks or Enum.Material.Metal)
			end
		end
	end

	-- LA LINTERNA de arriba: anillo, columnas, vidrio, cornisa y cupulita
	local ringY = P(D.rings, 0).Y
	local lr = D.oculus
	for j = 0, 7 do
		local a0, a1 = j / 8 * math.pi * 2, (j + 1) / 8 * math.pi * 2
		local p0, p1 = onRing(a0, lr, ringY), onRing(a1, lr, ringY)
		beam("LanternBase", p0, p1, 1.8, walnutD, Enum.Material.WoodPlanks)
		part("LanternColumn", Vector3.new(1.1, 8, 1.1), CFrame.new(p0 + Vector3.new(0, 4.4, 0)), walnut, Enum.Material.WoodPlanks)
		part("LanternColumnCap", Vector3.new(1.5, 0.4, 1.5), CFrame.new(p0 + Vector3.new(0, 8.5, 0)), brass, Enum.Material.Metal)
		local mid = (p0 + p1) / 2 + Vector3.new(0, 4.4, 0)
		glass("LanternPane", Vector3.new((p1 - p0).Magnitude - 1.1, 7, 0.25), CFrame.lookAt(mid, Vector3.new(O.X, mid.Y, O.Z)))
		beam("LanternCornice", p0 + Vector3.new(0, 8.9, 0), p1 + Vector3.new(0, 8.9, 0), 1.4, walnutD, Enum.Material.WoodPlanks)
	end
	-- la cupulita: octógonos de pizarra cada vez más pequeños, con sus filetes
	for k2, w in ipairs({ 30, 27, 23, 18, 13, 8, 4 }) do
		local y = ringY + 9.4 + k2 * 0.95
		part("LanternRoof", Vector3.new(w, 1, w), CFrame.new(O.X, y, O.Z), slate, Enum.Material.Slate)
		part("LanternRoof", Vector3.new(w, 1, w), CFrame.new(O.X, y, O.Z) * CFrame.Angles(0, math.pi / 4, 0), slate, Enum.Material.Slate)
		if k2 % 2 == 0 then
			part("LanternRoofTrim", Vector3.new(w + 0.3, 0.2, w + 0.3), CFrame.new(O.X, y - 0.5, O.Z) * CFrame.Angles(0, math.pi / 8, 0), brass, Enum.Material.Metal)
		end
	end
	part("LanternFinial", Vector3.new(1.4, 4, 1.4), CFrame.new(O.X, ringY + 18.6, O.Z), brass, Enum.Material.Metal)
	part("LanternFinialBall", Vector3.new(2.2, 2.2, 2.2), CFrame.new(O.X, ringY + 21.2, O.Z) * CFrame.Angles(math.rad(45), 0, math.rad(45)), brass, Enum.Material.Metal)
	-- la veleta
	part("LanternVane", Vector3.new(0.2, 3, 0.2), CFrame.new(O.X, ringY + 23.6, O.Z), iron, Enum.Material.Metal)
	part("LanternVaneArrow", Vector3.new(4, 0.3, 0.15), CFrame.new(O.X, ringY + 24.6, O.Z), iron, Enum.Material.Metal)
	part("LanternVaneTail", Vector3.new(1, 1, 0.12), CFrame.new(O.X - 1.8, ringY + 24.6, O.Z) * CFrame.Angles(0, 0, math.rad(45)), iron, Enum.Material.Metal)

	-- LA LÁMPARA DE ARAÑA, colgada del centro sobre la plaza
	local lampY = y0 + 110
	part("ChandelierChain", Vector3.new(0.4, ringY - lampY, 0.4), CFrame.new(O.X, (ringY + lampY) / 2, O.Z), iron, Enum.Material.Metal)
	for tier, rr in ipairs({ 9, 6 }) do
		local ty = lampY - (tier - 1) * 3.5
		for j = 0, 7 do
			local a0, a1 = j / 8 * math.pi * 2, (j + 1) / 8 * math.pi * 2
			beam("ChandelierRing", onRing(a0, rr, ty), onRing(a1, rr, ty), 0.5, brass, Enum.Material.Metal)
			beam("ChandelierArm", Vector3.new(O.X, lampY + 2, O.Z), onRing(a0, rr, ty), 0.3, brass, Enum.Material.Metal)
			local candle = part("ChandelierCandle", Vector3.new(0.6, 1, 0.6), CFrame.new(onRing(a0, rr, ty + 0.8)), rgb(255, 206, 140), Enum.Material.Neon)
			if j % 4 == 0 and tier == 1 then
				light(candle, 40, 1.2)
			end
		end
	end
	part("ChandelierHub", Vector3.new(2.4, 3, 2.4), CFrame.new(O.X, lampY + 1, O.Z), brass, Enum.Material.Metal)
	part("ChandelierDrop", Vector3.new(1.2, 1.2, 1.2), CFrame.new(O.X, lampY - 5.2, O.Z) * CFrame.Angles(math.rad(45), 0, math.rad(45)), brass, Enum.Material.Metal)

	--[[
		(18/11/2026) LA ESCOTILLA DE LA TORRE: la cúpula se abre sobre la Torre
		del Ritmo para que siga subiendo (TorreArriba). Fuera lo que caiga en
		el hueco; un aro de latón sobre la esfera, el marco de nogal y dos
		tapas de vidrio abiertas hacia los lados.
	]]
	do
		local tp = Lobby.at(Lobby.PARKOUR.at[1], Lobby.PARKOUR.at[2], 0)
		local HUECO = 27
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") then
				local pos = d.CFrame.Position
				local dx, dz = pos.X - tp.X, pos.Z - tp.Z
				if dx * dx + dz * dz < HUECO * HUECO and pos.Y > wallTop + 20 then
					d:Destroy()
				end
			end
		end
		local function enEsfera(a, rr)
			local x, z = tp.X + math.cos(a) * rr, tp.Z + math.sin(a) * rr
			local h2 = (x - O.X) ^ 2 + (z - O.Z) ^ 2
			return Vector3.new(x, cy + math.sqrt(math.max(0, S * S - h2)), z)
		end
		local N2 = 28
		for kk = 0, N2 - 1 do
			local a0, a1 = kk / N2 * math.pi * 2, (kk + 1) / N2 * math.pi * 2
			beam("DomeHatchRim", enEsfera(a0, HUECO), enEsfera(a1, HUECO), 1.6, brass, Enum.Material.Metal)
			beam("DomeHatchFrame", enEsfera(a0, HUECO + 1.6), enEsfera(a1, HUECO + 1.6), 1, walnutD, Enum.Material.WoodPlanks)
		end
		-- las dos tapas abiertas, a los lados (perpendiculares a la plaza)
		local haciaPlaza = Vector3.new(O.X - tp.X, 0, O.Z - tp.Z).Unit
		local lado = Vector3.yAxis:Cross(haciaPlaza)
		for _, sgn in ipairs({ -1, 1 }) do
			local a = math.atan2(lado.Z * sgn, lado.X * sgn)
			local bisagra = enEsfera(a, HUECO)
			local fuera = Vector3.new(lado.X * sgn, 0, lado.Z * sgn)
			local alto = HUECO * 0.95
			-- casi de pie, abierta hacia fuera
			local cf = CFrame.lookAt(bisagra, bisagra + haciaPlaza) * CFrame.Angles(0, 0, 0)
			cf = CFrame.fromMatrix(bisagra, haciaPlaza, (Vector3.yAxis + fuera * 0.35).Unit)
			local tapa = glass("DomeHatchLid", Vector3.new(HUECO * 1.5, alto, 0.3), cf * CFrame.new(0, alto / 2, 0))
			local _ = tapa
			part("DomeHatchLidFrame", Vector3.new(HUECO * 1.5, 0.8, 0.6), cf * CFrame.new(0, alto, 0), walnutD, Enum.Material.WoodPlanks)
			part("DomeHatchLidFrame", Vector3.new(HUECO * 1.5, 0.8, 0.6), cf * CFrame.new(0, 0.4, 0), brass, Enum.Material.Metal)
			for _, e in ipairs({ -1, 1 }) do
				part("DomeHatchLidFrame", Vector3.new(0.8, alto, 0.6), cf * CFrame.new(e * HUECO * 0.75, alto / 2, 0), walnutD, Enum.Material.WoodPlanks)
			end
			part("DomeHatchLidBar", Vector3.new(0.35, alto, 0.4), cf * CFrame.new(0, alto / 2, 0), brass, Enum.Material.Metal)
		end
	end
	return model
end

function Lobby.buildLife(parent, lobbyModel)
	local model = Instance.new("Model")
	model.Name = "LobbyLife"
	local items = {}
	local rng = Random.new(77)
	local top = Lobby.ORIGIN
	local span = 22 * Lobby.U
	local beat = 60 / Lobby.BEAT_BPM

	--[[
		LAS NUBES DEL ATARDECER (04/11/2026, el dueño: "las nubes deben tener
		más sentido, mejor trabajadas y mejor tonalidad"). Antes eran bolas
		blancas por todo el cielo. Ahora son de cubitos, como el resto del
		juego, y están pintadas por la luz de la tarde: la base plana y en
		sombra (malva), el cuerpo rosado y las cimas que aún toca el sol
		(melocotón). Dos clases:
		  - CÚMULOS: cubos casi cuadrados que se solapan, más altos en el
		    centro, sobre una base plana en sombra;
		  - BANCOS: capas largas y finas, bajas, hacia el horizonte.
		Están lejos, en un anillo alrededor del parque (no encima de la
		cabeza), y todas van despacio hacia el mismo lado, con el viento.
		Tienen luz propia (Neon): con la luz del parque parecían ladrillos.
		(Se quitaron las mariposas de colores: el cielo iba saturado.)
	]]
	-- (Con luz propia, Neon: a esta hora las nubes las ilumina el sol desde
	-- abajo y con la luz del parque se veían como ladrillos marrones.)
	local CLOUD_BASE = rgb(118, 100, 122)
	local CLOUD_MID = rgb(178, 140, 140)
	local CLOUD_LIT = rgb(214, 166, 142)
	local function cloudBlock(group, at, size, color)
		local p = Scenery.block(group, at, size, color, 0, Enum.Material.Neon)
		p.CastShadow = false
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		return p
	end
	local function cloud(kind, size, origin, drift, crng)
		local group = Instance.new("Model")
		group.Name = "SkyCloud"
		group.Parent = model
		if kind == "cumulo" then
			-- una nube esponjosa de cubos casi cuadrados que se solapan,
			-- más alta en el centro, sobre una base plana en sombra; cada
			-- cubo se pinta según lo alto que llega (sombra, cuerpo, cima)
			cloudBlock(group, origin + Vector3.new(0, size * 0.04, 0), Vector3.new(size * 1.05, size * 0.08, size * 0.42), CLOUD_BASE)
			for _ = 1, crng:NextInteger(7, 10) do
				local w = size * crng:NextNumber(0.28, 0.48)
				local h = w * crng:NextNumber(0.6, 0.9)
				local d = w * crng:NextNumber(0.7, 1)
				local x = crng:NextNumber(-0.42, 0.42) * size
				local lift = crng:NextNumber(0, 0.26) * size * (1 - math.abs(x) / (0.5 * size))
				local yTop = lift + h
				local t = yTop / (size * 0.6)
				local color = t < 0.5 and CLOUD_BASE:Lerp(CLOUD_MID, 0.4) or (t < 0.8 and CLOUD_MID or CLOUD_LIT)
				cloudBlock(group, origin + Vector3.new(x, lift + h / 2, crng:NextNumber(-0.14, 0.14) * size), Vector3.new(w, h, d), color)
			end
		else
			-- un banco: dos o tres capas largas y finas, la de abajo en sombra
			local w = size
			for layer = 0, crng:NextInteger(1, 2) do
				local lw = w * (1 - layer * 0.25)
				cloudBlock(group, origin + Vector3.new(crng:NextNumber(-0.12, 0.12) * w, layer * size * 0.045, 0),
					Vector3.new(lw, size * 0.05, size * crng:NextNumber(0.14, 0.22)), layer == 0 and CLOUD_BASE or (layer == 1 and CLOUD_MID or CLOUD_LIT))
			end
		end
		group.WorldPivot = CFrame.new(origin)
		local minX, maxX = top.X - 820, top.X + 820
		local ancho = maxX - minX
		table.insert(items, {
			update = function(now)
				local x = minX + ((origin.X - minX) + now * drift) % ancho
				group:PivotTo(CFrame.new(x, origin.Y, origin.Z))
			end,
		})
	end
	local crng = Random.new(1107)
	for i = 1, 22 do
		local kind = i % 3 == 0 and "banco" or "cumulo"
		local a = (i / 22) * math.pi * 2 + crng:NextNumber(-0.12, 0.12)
		local r = kind == "cumulo" and crng:NextNumber(580, 820) or crng:NextNumber(760, 920)
		local size = kind == "cumulo" and crng:NextNumber(55, 95) or crng:NextNumber(140, 220)
		local y = kind == "cumulo" and crng:NextNumber(105, 160) or crng:NextNumber(60, 90)
		local origin = top + Vector3.new(math.cos(a) * r, y, math.sin(a) * r)
		cloud(kind, size, origin, crng:NextNumber(1.2, 2.2), crng)
	end

	--[[
		LAS MONTANAS (Decor, low poly de verdad, por facetas): un anillo
		cercano de cerros verdes y otro lejano de picos nevados, girados y de
		tamanos distintos. Antes eran prismas de dos cunas: "un triangulo
		gigante". Las arma el cliente: son muchas piezas y no se mueven, asi
		que no hace falta mandarlas por la red.
	]]
	--[[
		(07/10/2026: el anillo cercano de cerros, a 400-445, caia dentro de
		las zonas tematicas y las tapaba: se quito. Quedan los picos
		lejanos, bien fuera de los peñascos del borde: dos detras de cada
		zona y de su color; nevados tras el invierno, de roca arenisca tras
		el oeste, el desierto y la sabana, y verdes con nieve en lo alto
		tras las demas.)
	]]
	local mrng = Random.new(4242)
	for i = 0, 15 do
		local deg = i * 22.5 + 11.25 + mrng:NextNumber(-5, 5)
		local zone = Lobby.biomeAt(Lobby.polar(deg, 400))
		local id = zone and zone.id
		local dry = id == "oeste" or id == "desierto" or id == "sabana"
		local r = mrng:NextNumber(800, 880)
		local at = top + Vector3.new(math.cos(math.rad(deg)) * r, GRASS_TOP - 8, math.sin(math.rad(deg)) * r)
		decor("montana", model, CFrame.new(at), {
			green = not dry and id ~= "invierno", snow = not dry,
			palette = dry and "desierto" or (id == "invierno" and "nieve" or "bosque"),
			detail = 1, scale = mrng:NextNumber(6, 8.5),
		})
	end

	--[[
		POLVO DE LUZ (04/11/2026): en lugar de los globos de colores que
		daban vueltas por el cielo ("decoraciones en el cielo muy
		saturadas, mejor algo suave como chispas"): motas doradas que
		flotan despacio sobre todo el parque, como luciérnagas de tarde.
		Un solo emisor que ocupa el parque (ShapeStyle Volume).
	]]
	do
		local holder = Instance.new("Part")
		holder.Name = "LightMotes"
		holder.Anchored = true
		holder.CanCollide = false
		holder.CanQuery = false
		holder.CanTouch = false
		holder.Transparency = 1
		holder.Size = Vector3.new(Lobby.FENCE_R * 1.8, 26, Lobby.FENCE_R * 1.8)
		holder.CFrame = CFrame.new(top + Vector3.new(0, 15, 0))
		holder.Parent = model
		local motes = Instance.new("ParticleEmitter")
		motes.Name = "Motes"
		motes.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		motes.Shape = Enum.ParticleEmitterShape.Box
		motes.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
		motes.Rate = 45
		motes.Lifetime = NumberRange.new(6, 10)
		motes.Speed = NumberRange.new(0.2, 0.8)
		motes.SpreadAngle = Vector2.new(180, 180)
		motes.Acceleration = Vector3.new(0, 0.15, 0)
		motes.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, 0.35), NumberSequenceKeypoint.new(1, 0) })
		motes.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.35), NumberSequenceKeypoint.new(1, 1) })
		motes.Color = ColorSequence.new(rgb(255, 214, 150), rgb(255, 236, 200))
		motes.LightEmission = 0.8
		motes.Parent = holder
	end

	--[[
		PÁJAROS (04/11/2026, el dueño: "muy saturado el cielo con muchas
		aves y cosas volando"). De cinco especies y once bandadas quedan
		DOS bandadas en V, oscuras, altas y lentas, que vuelven a casa al
		atardecer. Sin pajaritos de colores, gaviotas ni golondrinas. Cada
		pájaro: cuerpo, cabeza y dos alas.
	]]
	-- (dentro de la cúpula: vuelan más cerca y más bajo que ella)
	for f = 1, 2 do
		local flock = {}
		local center = top + Vector3.new(0, 52 + f * 10, 0)
		local radius = 80 + f * 40
		local speed = 0.035 * (f == 1 and 1 or -1)
		local s = 1
		for b = 1, 5 do
			local bird = Instance.new("Model")
			bird.Name = "Bird"
			bird.Parent = model
			local color = rgb(58, 52, 60)
			local body = Scenery.block(bird, top, Vector3.new(0.5 * s, 0.5 * s, 1.4 * s), color)
			local head = Scenery.block(bird, top, Vector3.new(0.42 * s, 0.42 * s, 0.42 * s), color)
			local left = Scenery.block(bird, top, Vector3.new(1.8 * s, 0.12 * s, 0.7 * s), color)
			local right = Scenery.block(bird, top, Vector3.new(1.8 * s, 0.12 * s, 0.7 * s), color)
			for _, p in ipairs({ body, head, left, right }) do
				p.CastShadow = false
			end
			local row = math.ceil((b - 1) / 2)
			local side = (b % 2 == 0) and 1 or -1
			table.insert(flock, { body = body, head = head, left = left, right = right, offset = Vector3.new(side * row * 3, 0, row * 3), phase = b * 0.7 })
		end
		table.insert(items, {
			update = function(now)
				local a = now * speed + f * 2.4
				local pos = center + Vector3.new(math.cos(a) * radius, math.sin(now * 0.2 + f) * 3, math.sin(a) * radius)
				local dir = Vector3.new(-math.sin(a), 0, math.cos(a)) * (speed > 0 and 1 or -1)
				local frame = CFrame.lookAt(pos, pos + dir)
				for _, bird in ipairs(flock) do
					local at = frame * CFrame.new(bird.offset)
					-- aletean un rato y planean otro
					local flap = math.sin(now * 6 + bird.phase) * 0.5 * math.max(0, math.sin(now * 0.4 + f))
					bird.body.CFrame = at
					bird.head.CFrame = at * CFrame.new(0, 0.12, -0.8)
					bird.left.CFrame = at * CFrame.new(-0.25, 0, 0) * CFrame.Angles(0, 0, flap) * CFrame.new(-0.9, 0, 0)
					bird.right.CFrame = at * CFrame.new(0.25, 0, 0) * CFrame.Angles(0, 0, -flap) * CFrame.new(0.9, 0, 0)
				end
			end,
		})
	end

	-- Patos que nadan en el lago, en círculos, meneándose un poco. De
	-- cubitos y de colores de pato de verdad (04/11/2026; antes bolas
	-- blancas y uno amarillo).
	local pondAnchor = lobbyModel and lobbyModel:FindFirstChild("PondCenter", true)
	if pondAnchor then
		local pond = pondAnchor.CFrame.Position
		local pondRadius = pondAnchor:GetAttribute("Radius") or 30
		for d = 1, 5 do
			local duck = Instance.new("Model")
			duck.Name = "Duck"
			duck.Parent = model
			local male = d % 2 == 1
			local bodyC = male and rgb(150, 140, 128) or rgb(132, 102, 72)
			local headC = male and rgb(46, 84, 62) or rgb(118, 90, 64)
			Scenery.block(duck, pond, Vector3.new(1.3, 1, 2), bodyC)
			Scenery.block(duck, pond + Vector3.new(0, 0.3, 0.9), Vector3.new(0.8, 0.6, 0.6), bodyC:Lerp(rgb(40, 34, 30), 0.3))
			Scenery.block(duck, pond + Vector3.new(0, 1, -0.75), Vector3.new(0.7, 0.75, 0.75), headC)
			Scenery.block(duck, pond + Vector3.new(0, 0.9, -1.3), Vector3.new(0.4, 0.2, 0.4), rgb(214, 160, 70))
			duck.WorldPivot = CFrame.new(pond)
			local radius = math.min(10 + d * 5.5, pondRadius)
			local speed = (0.18 / d + 0.05) * ((d % 2 == 0) and -1 or 1)
			table.insert(items, {
				update = function(now)
					local a = now * speed + d * 2
					local at = pond + Vector3.new(math.cos(a) * radius, math.sin(now * 2 + d) * 0.08, math.sin(a) * radius)
					local dir = Vector3.new(-math.sin(a), 0, math.cos(a)) * (speed > 0 and 1 or -1)
					duck:PivotTo(CFrame.lookAt(at, at + dir) * CFrame.Angles(0, 0, math.sin(now * 1.6 + d) * 0.06))
				end,
			})
		end
	end

	-- (04/11/2026: se quitó EL SOL de dibujo, con rayos que giraban y halos
	-- que latían: "muy animado, no tiene sentido con la ambientación". El
	-- sol es ahora el del cielo de Roblox, bajo y anaranjado, ver
	-- Lobby.theme.)

	local function spinningGem(at, size, color, speed)
		local gem = Scenery.block(model, at, Vector3.new(size, size, size), color, 0, Enum.Material.Neon)
		gem.CastShadow = false
		local phase = rng:NextNumber(0, math.pi * 2)
		table.insert(items, {
			update = function(now)
				if gem.Transparency < 1 then
					gem.CFrame = CFrame.new(at + Vector3.new(0, math.sin(now * 1.4 + phase) * 0.35, 0))
						* CFrame.Angles(0, now * speed + phase, 0) * PathBuilder.DIAMOND_TILT
				end
			end,
		})
		return gem
	end

	-- La cúpula de vidrio y madera sobre el parque.
	Lobby.buildDome(model)

	-- (04/11/2026: se quitaron las LÍNEAS LEJANAS de neón que daban vueltas
	-- por el cielo recogiendo gemas: eran más "cosas volando".)

	-- (04/11/2026, el dueño: "la línea que se mueve redondeando la plaza
	-- donde aparecemos, quítala, no se ve bien". Se quitó la línea viva de
	-- la plaza, con sus diamantes y sus cajas; ahora salen algunas líneas
	-- de túneles en el bosque, ver Lobby.TUNNELS.)

	if lobbyModel then
		for _, obj in ipairs(lobbyModel:GetDescendants()) do
			if obj.Name == "GemAnchor" then
				spinningGem(obj.CFrame.Position, obj:GetAttribute("Size") or 3.6, Lobby.theme.corner, 0.9)
			elseif obj.Name == "Gate" then
				local phase = rng:NextNumber(0, math.pi * 2)
				table.insert(items, {
					update = function(now)
						obj.Transparency = 0.3 + math.sin(now * 1.8 + phase) * 0.12
					end,
				})
			elseif obj.Name == "PortalGem" then
				local worldId = obj.Parent and obj.Parent:GetAttribute("World")
				local worldTheme = worldId and Config.themes[worldId] or Lobby.theme
				spinningGem(obj.CFrame.Position, 2.4, worldTheme.corner, 1.3)
			elseif obj.Name == "Floater" then
				local base = obj:GetAttribute("Base")
				local spin = obj:GetAttribute("Spin") or 0.3
				local phase = obj:GetAttribute("Phase") or 0
				if typeof(base) == "CFrame" then
					table.insert(items, {
						update = function(now)
							obj.CFrame = CFrame.new(0, math.sin(now * 0.7 + phase) * 0.9, 0) * base * CFrame.Angles(0, now * spin, 0)
						end,
					})
				end
			elseif obj.Name == "Spin" then
				-- El brillo del disco gira, como un vinilo sonando.
				local base = obj.CFrame
				table.insert(items, {
					update = function(now)
						obj.CFrame = base * CFrame.Angles(0, now * 1.2, 0)
					end,
				})
			elseif obj.Name == "PlazaLamp" then
				-- (12/11/2026) los faroles de la fogata laten suave al pulso, en ola
				local p = obj.CFrame.Position
				local phase = (math.atan2(p.Z - Lobby.ORIGIN.Z, p.X - Lobby.ORIGIN.X) / (math.pi * 2)) % 1
				local light = obj:FindFirstChildOfClass("PointLight")
				table.insert(items, {
					update = function(now)
						local k = 1 - ((now / beat + phase) % 1)
						obj.Transparency = 0.25 - k * 0.25
						if light then
							light.Brightness = 0.7 + k * 0.6
						end
					end,
				})
			elseif obj.Name == "FireCore" then
				-- el fuego tiembla
				local base, size0 = obj.CFrame, obj.Size
				local seed = base.Position.Y * 3.1
				table.insert(items, {
					update = function(now)
						local s = 1 + math.sin(now * 9 + seed) * 0.08 + math.sin(now * 5.3 + seed) * 0.06
						obj.Size = Vector3.new(size0.X * s, size0.Y * s * 1.12, size0.Z * s)
						obj.CFrame = base * CFrame.Angles(0, now * 0.8, 0)
					end,
				})
			elseif obj.Name == "BeatTile" then
				-- Laten al pulso: cada golpe se encienden y se apagan, en ola.
				local index = obj:GetAttribute("Index") or 0
				local size = obj.Size
				table.insert(items, {
					update = function(now)
						local k = 1 - ((now / beat + index / 20) % 1)
						obj.Transparency = 0.55 - k * 0.55
						obj.Size = Vector3.new(size.X, size.Y * (1 + k * 0.4), size.Z * (1 + k * 0.4))
					end,
				})
			elseif obj.Name == "DanceTile" then
				-- La pista: cada baldosa cambia de color en cada golpe, en un
				-- patron que sale de su sitio (no del azar).
				local i, j = obj:GetAttribute("I") or 0, obj:GetAttribute("J") or 0
				local base, baseMat = obj.Color, obj.Material
				local lastBeat = -1
				table.insert(items, {
					update = function(now)
						local b = math.floor(now / beat)
						if b ~= lastBeat then
							lastBeat = b
							local pick = (i * 3 + j * 5 + b) % 6
							if pick < #BEAT_COLORS and (i + j + b) % 2 == 0 then
								-- (04/11/2026) un brillo cálido y suave, no de discoteca
								obj.Color = BEAT_COLORS[pick + 1]:Lerp(rgb(60, 36, 20), 0.45)
								obj.Material = Enum.Material.Neon
							else
								obj.Color = base
								obj.Material = baseMat
							end
						end
					end,
				})
			end
		end
	end

	model.Parent = parent
	Scenery.animate(model, items)
	return model
end

return Lobby
