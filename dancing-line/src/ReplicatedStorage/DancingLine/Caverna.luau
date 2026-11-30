--[[
	LA CAVERNA (29/11/2026; el dueño: "algunas cosas que ya tenemos las dejamos
	subterráneas para tener el doble de espacio… que la subterránea sea de alto
	espacio, con buenas decoraciones y ambientación de cueva, con hormiguitas y
	cosas de cueva"). Plan: PLAN_LOBBY_ARRIBA_ABAJO.md. En la historia es EL
	FOSO, bajo el Campamento (LORE.md, 8).

	Una cueva enorme bajo el parque: de TERRENO (no cuesta piezas), con el suelo
	en SUELO y el techo en TECHO (60 de alto), por debajo de la Galería de juegos
	(que llega a -38). Se baja en un MONTACARGAS de mina junto a la plaza
	(CavernaService hace el viaje; CavernaCliente funde a negro y pone la LUZ de
	la cueva).

	(29/11/2026, segunda vuelta; el dueño: "quitar los hongos y añadir mejores
	detalles de la piedra y las paredes y mejorar la iluminación") Sin setas. La
	roca, de pizarra y basalto oscuros con dos VETAS de color por las paredes
	(caliza y una ocre, como capas de roca), repisas de roca que salen de ellas,
	peñascos y piedras caídas al pie de las paredes, manchas de grava en el
	suelo y ENTIBADOS de mina (postes y viga, con su farol). La luz: faroles que
	cuelgan del techo con cadena sobre los caminos y, en el cliente, una luz de
	cueva cálida (Caverna.LUZ) en lugar de la del cielo de la cúpula, y racimos
	de cuarzo con luz suave en el techo (si no, el techo se perdía en negro).
	Y más grande (radio 272, antes 226) para que quepa lo que baja.

	LAS GRUTAS (Caverna.GRUTAS): un sitio para cada cosa que baja (tandas 2 y 3),
	con su radio libre medido (el tamaño real de cada zona) y su camino desde el
	anillo; el suelo de cada una se allana y se vacía la roca que entra.

	En Lune no hay terreno: se construyen solo las piezas.
]]
local Caverna = {}

Caverna.SUELO = -106 -- la cara de arriba del suelo (el terreno va de 4 en 4: solo puede quedar en -106 o -110; comprobado en Studio)
Caverna.TECHO = -48 -- el techo (la roca llega a -42; la Galería empieza en -38)
Caverna.RADIO = 272 -- el hueco de la cueva (la cúpula mide 297)
Caverna.RADIO_ROCA = 288
Caverna.ANILLO = 86 -- el camino en anillo
Caverna.PLAZA = 42 -- la plaza del centro (la Gran Gruta)
-- el montacargas: la misma columna arriba (junto a la plaza, al lado de la
-- roca de los amigos; comprobado con Play: no toca nada) y abajo
Caverna.ASCENSOR = { x = -55, z = -15 }
-- (29/11/2026, tanda 3) el montacargas de la GALERÍA DE JUEGOS: de su sala
-- (que está encima de la cueva) baja aquí, entre el Taller y el Club, para
-- que la Galería y el Club sean «la Sala de juegos». Lo arma Lobby
-- (Caverna.montacargasGaleria), que sabe dónde está la sala.
Caverna.ASCENSOR_GALERIA = { grados = 140, radio = 121 }
-- (30/11/2026, Fase 7) LA TRAMPILLA DEL FOSO: en el suelo, en el hueco guardado
-- para la Fase 7; debajo, en el vacío bajo la cueva, el Foso y la Cámara del Eco
-- (Historia/Lobby2; los arma Lobby con Caverna.fosoFrame). Un pozo de 9 de
-- hondo con su escalera de mano baja hasta lo alto de la escalera del Foso.
Caverna.TRAMPILLA = { grados = 334, radio = 130, hondo = 9 }
-- El marco del Foso: su `Trampilla_Foso_Base` (0, 16.9, 45.4 local) cae justo
-- bajo la trampilla y la galería corre hacia la pared (+Z local, hacia el centro)
function Caverna.fosoFrame(O)
	local t = Caverna.TRAMPILLA
	local S = Caverna.SUELO
	local arriba = Caverna.polar(O, t.grados, t.radio, S - t.hondo) -- (polar se define más abajo)
	local fuera = (Vector3.new(arriba.X, 0, arriba.Z) - Vector3.new(O.X, 0, O.Z)).Unit
	local origen = arriba + fuera * 45.4 - Vector3.new(0, 16.9, 0)
	return CFrame.lookAt(origen, Vector3.new(O.X, origen.Y, O.Z)) * CFrame.Angles(0, math.pi, 0)
end
--[[
	Las grutas: { id, grados, radio, libre }. `libre` = el radio de la zona
	(medido en Play: la caja de cada zona y sus torres), `grados` como
	Lobby.polar (0 = +X, 90 = +Z). Repartidas con unos 10 grados de camino
	entre una y otra; el hueco grande entre el Duelo y el Tambor queda para la
	Fase 7 (la Cámara del Eco y la bajada al Volcán).
]]
Caverna.GRUTAS = {
	{ id = "tambor", grados = 0, radio = 192, libre = 35, nombre = "EL TAMBOR DEL COMPÁS" },
	{ id = "campanas", grados = 28, radio = 200, libre = 27, nombre = "LA CAMPANERÍA" },
	{ id = "baile", grados = 58, radio = 190, libre = 36, nombre = "EL ESCENARIO" },
	{ id = "comba", grados = 88, radio = 195, libre = 32, nombre = "LA COMBA DE LOS GOLEMS" },
	{ id = "taller", grados = 118, radio = 190, libre = 37, nombre = "EL TALLER" },
	{ id = "club", grados = 155, radio = 185, libre = 52, nombre = "EL CLUB DE JUEGOS" },
	{ id = "orquesta", grados = 192, radio = 190, libre = 40, nombre = "LA ORQUESTA DEL GRANERO" },
	{ id = "academia", grados = 232, radio = 185, libre = 53, nombre = "LA ACADEMIA DEL EDITOR" },
	{ id = "duelo", grados = 300, radio = 180, libre = 62, nombre = "EL DUELO DE LÍNEAS" },
}
-- los caminos de la plaza al anillo (sin pasar por el montacargas)
Caverna.RADIOS = { 0, 60, 120, 180, 240, 300 }
-- las columnas de roca, entre plaza y anillo, entre los caminos
Caverna.COLUMNAS = {}
for _, g in ipairs({ 30, 90, 150, 225, 270, 330 }) do
	table.insert(Caverna.COLUMNAS, { grados = g, radio = 64 })
end
-- LA LUZ de la cueva (la pone CavernaCliente al bajar y la quita al subir)
local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end
Caverna.LUZ = {
	lighting = {
		Ambient = rgb(150, 138, 124),
		OutdoorAmbient = rgb(96, 88, 80),
		EnvironmentDiffuseScale = 0.05,
		EnvironmentSpecularScale = 0.05,
		ExposureCompensation = 0.3,
	},
	atmosfera = { Density = 0.12, Offset = 0, Color = rgb(96, 86, 76), Decay = rgb(74, 64, 54), Glare = 0, Haze = 0.4 },
	color = { TintColor = rgb(255, 244, 232), Saturation = -0.08, Contrast = 0.12, Brightness = 0.02 },
}

function Caverna.gruta(id)
	for _, g in ipairs(Caverna.GRUTAS) do
		if g.id == id then
			return g
		end
	end
	return nil
end

-- un punto de la cueva: (grados, radio) desde el centro del parque, a altura y
local function polar(O, grados, r, y)
	local a = math.rad(grados)
	return Vector3.new(O.X + math.cos(a) * r, y, O.Z + math.sin(a) * r)
end
Caverna.polar = polar

-- El marco de una gruta, en el suelo: +Z local mira al centro de la cueva
-- (como Lobby.gameFrame arriba).
function Caverna.grutaFrame(id, O)
	local g = assert(Caverna.gruta(id), "gruta " .. tostring(id))
	local c = polar(O, g.grados, g.radio, Caverna.SUELO)
	local toward = (Vector3.new(O.X, c.Y, O.Z) - c).Unit
	return CFrame.fromMatrix(c, Vector3.yAxis:Cross(toward), Vector3.yAxis, toward)
end

-- ¿este punto está dentro de la Caverna?
function Caverna.dentro(p, O)
	if p.Y > Caverna.TECHO + 4 or p.Y < Caverna.SUELO - 30 then
		return false
	end
	return Vector2.new(p.X - O.X, p.Z - O.Z).Magnitude < Caverna.RADIO + 12
end

local ROCA, ROCA2, ROCA3 = rgb(108, 100, 92), rgb(92, 86, 80), rgb(122, 114, 104)
local MADERA, MADERA2 = rgb(104, 72, 48), rgb(78, 54, 38)
local LATON = rgb(176, 136, 70)
local HIERRO = rgb(52, 48, 46)
local CALIDA = rgb(255, 196, 132)

local function caja(padre, cf, size, color, mat, choca)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = choca == true
	p.CanTouch = false
	-- (lo que solo adorna, fuera de los rayos, como en el resto del parque)
	p.CanQuery = choca == true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = padre
	return p
end

local function luz(p, color, rango, brillo)
	local l = Instance.new("PointLight")
	l.Color = color
	l.Range = rango
	l.Brightness = brillo
	l.Shadows = false
	l.Parent = p
	return l
end

local function plano(O, p)
	return Vector3.new(p.X - O.X, 0, p.Z - O.Z)
end

-- diferencia de ángulos (0..180)
local function difAng(a, b)
	return math.abs(((a - b + 180) % 360) - 180)
end

-- ¿fuera de todas las grutas (con margen)?
local function fueraDeGrutas(O, p, margen)
	for _, g in ipairs(Caverna.GRUTAS) do
		local c = polar(O, g.grados, g.radio, 0)
		if (Vector3.new(p.X, 0, p.Z) - Vector3.new(c.X, 0, c.Z)).Magnitude < g.libre + margen then
			return false
		end
	end
	return true
end

-- ¿está libre (fuera de la plaza, los caminos, las grutas, columnas y ascensor)?
local function libreBase(O, p, margen)
	local d = plano(O, p)
	local r = d.Magnitude
	if r < Caverna.PLAZA + 6 + margen then
		return false
	end
	if math.abs(r - Caverna.ANILLO) < 8 + margen then
		return false
	end
	if r > Caverna.RADIO - 10 then
		return false
	end
	local asc = Vector3.new(O.X + Caverna.ASCENSOR.x, 0, O.Z + Caverna.ASCENSOR.z)
	if (Vector3.new(p.X, 0, p.Z) - asc).Magnitude < 18 + margen then
		return false
	end
	local tr = polar(O, Caverna.TRAMPILLA.grados, Caverna.TRAMPILLA.radio, 0)
	if (Vector3.new(p.X, 0, p.Z) - Vector3.new(tr.X, 0, tr.Z)).Magnitude < 9 + margen then
		return false
	end
	local ag = polar(O, Caverna.ASCENSOR_GALERIA.grados, Caverna.ASCENSOR_GALERIA.radio, 0)
	if (Vector3.new(p.X, 0, p.Z) - Vector3.new(ag.X, 0, ag.Z)).Magnitude < 18 + margen then
		return false
	end
	if not fueraDeGrutas(O, p, margen) then
		return false
	end
	for _, c in Caverna.COLUMNAS do
		local q = polar(O, c.grados, c.radio, 0)
		if (Vector3.new(p.X, 0, p.Z) - Vector3.new(q.X, 0, q.Z)).Magnitude < 14 + margen then
			return false
		end
	end
	local ang = math.deg(math.atan2(d.Z, d.X)) % 360
	if r < Caverna.ANILLO then
		-- los caminos de la plaza al anillo
		for _, g in ipairs(Caverna.RADIOS) do
			if math.rad(difAng(ang, g)) * r < 6 + margen then
				return false
			end
		end
	else
		-- los caminos del anillo a cada gruta
		for _, g in ipairs(Caverna.GRUTAS) do
			if r < g.radio and math.rad(difAng(ang, g.grados)) * r < 6 + margen then
				return false
			end
		end
	end
	return true
end
-- (libre de verdad, con los hormigueros, más abajo)

--[[
	(29/11/2026, tanda 4) LAS HORMIGUITAS: sus hormigueros y sus caminos, siempre
	los mismos (semilla fija): el servidor arma el hormiguero y el montoncito de
	hojas al que van; el cliente (CavernaVida) mueve las filas de hormigas, que
	van por un lado y vuelven por el otro cargadas. Cada uno:
	{ nido = Vector3, comida = Vector3, ruta = { Vector3... } } (en el suelo).
]]
local hormiguerosCache = {}
function Caverna.hormigueros(O)
	local clave = tostring(O)
	if hormiguerosCache[clave] then
		return hormiguerosCache[clave]
	end
	local rng = Random.new(3301)
	local S = Caverna.SUELO
	local lista = {}
	for _ = 1, 600 do
		if #lista >= 7 then
			break
		end
		local nido = polar(O, rng:NextNumber(0, 360), rng:NextNumber(Caverna.PLAZA + 14, Caverna.RADIO - 30), S)
		local lejos = true
		for _, h in ipairs(lista) do
			if (h.nido - nido).Magnitude < 60 then
				lejos = false
			end
		end
		if lejos and libreBase(O, nido, 5) then
			local a = rng:NextNumber(0, math.pi * 2)
			local largo = rng:NextNumber(24, 40)
			local comida = nido + Vector3.new(math.cos(a), 0, math.sin(a)) * largo
			if libreBase(O, comida, 3) then
				-- la ruta: del borde del hormiguero a la comida, con curvas suaves
				local dir = (comida - nido).Unit
				local lado = Vector3.new(-dir.Z, 0, dir.X)
				local fase, amp = rng:NextNumber(0, 6.28), rng:NextNumber(1.2, 2.6)
				local ruta, ok = {}, true
				local n = 12
				for i = 0, n do
					local u = i / n
					local p = nido:Lerp(comida, u) + dir * (3.4 * (1 - u)) - dir * (1.6 * u)
					p += lado * math.sin(u * math.pi * 2 + fase) * amp * math.sin(u * math.pi)
					if not libreBase(O, p, -4) then
						ok = false
						break
					end
					table.insert(ruta, Vector3.new(p.X, S, p.Z))
				end
				if ok then
					table.insert(lista, { nido = nido, comida = comida, ruta = ruta })
				end
			end
		end
	end
	hormiguerosCache[clave] = lista
	return lista
end

-- ¿lejos de los hormigueros y su comida? (para no poner nada encima)
local function lejosDeHormigas(O, p, margen)
	for _, h in ipairs(Caverna.hormigueros(O)) do
		if (Vector3.new(p.X, 0, p.Z) - Vector3.new(h.nido.X, 0, h.nido.Z)).Magnitude < 6 + margen then
			return false
		end
		if (Vector3.new(p.X, 0, p.Z) - Vector3.new(h.comida.X, 0, h.comida.Z)).Magnitude < 4 + margen then
			return false
		end
	end
	return true
end
Caverna.lejosDeHormigas = lejosDeHormigas

-- ¿está libre? (lo de libreBase y, además, lejos de los hormigueros, su
-- comida y el camino de las hormigas)
local function libre(O, p, margen)
	if not libreBase(O, p, margen) then
		return false
	end
	if not lejosDeHormigas(O, p, margen) then
		return false
	end
	local q = Vector3.new(p.X, 0, p.Z)
	for _, h in ipairs(Caverna.hormigueros(O)) do
		for i = 1, #h.ruta - 1 do
			local a, b = Vector3.new(h.ruta[i].X, 0, h.ruta[i].Z), Vector3.new(h.ruta[i + 1].X, 0, h.ruta[i + 1].Z)
			local ab = b - a
			local t = math.clamp((q - a):Dot(ab) / ab:Dot(ab), 0, 1)
			if (q - (a + ab * t)).Magnitude < 1.8 + margen then
				return false
			end
		end
	end
	return true
end
Caverna.libre = libre

-- los rayos contra el terreno (para pegar cosas a la pared y al techo)
local rayos = nil
local function rayo(desde, hacia)
	if not rayos then
		rayos = RaycastParams.new()
		rayos.FilterType = Enum.RaycastFilterType.Include
		rayos.FilterDescendantsInstances = { workspace:FindFirstChildOfClass("Terrain") }
	end
	return workspace:Raycast(desde, hacia - desde, rayos)
end
-- el punto de la pared en esa dirección y altura (y su normal)
local function pared(O, grados, y)
	local h = rayo(polar(O, grados, Caverna.ANILLO + 20, y), polar(O, grados, Caverna.RADIO_ROCA + 8, y))
	if h then
		return h.Position, h.Normal
	end
	return nil
end
-- el techo encima de un punto
local function techo(p)
	local h = rayo(Vector3.new(p.X, Caverna.SUELO + 10, p.Z), Vector3.new(p.X, Caverna.TECHO + 10, p.Z))
	return h and h.Position.Y or Caverna.TECHO
end

-- EL TERRENO: la roca, el hueco, paredes y techo irregulares, las capas de
-- color, el suelo, las grutas, los caminos, los peñascos y las columnas
local function terreno(O, rng)
	local T = workspace:FindFirstChildOfClass("Terrain")
	assert(T, "sin Terrain")
	-- los colores de la roca de la cueva (materiales que no usa nada más)
	T:SetMaterialColor(Enum.Material.Slate, rgb(112, 104, 96))
	T:SetMaterialColor(Enum.Material.Basalt, rgb(86, 80, 76))
	T:SetMaterialColor(Enum.Material.Limestone, rgb(146, 130, 106))
	T:SetMaterialColor(Enum.Material.Salt, rgb(116, 106, 94)) -- la grava (Pebble no es de terreno)
	-- la segunda capa, ocre apagado (la arenisca del Oeste parecía fuego aquí)
	T:SetMaterialColor(Enum.Material.Concrete, rgb(124, 104, 82))
	local S, C = Caverna.SUELO, Caverna.TECHO
	local alto = (C + 6) - (S - 8)
	T:FillCylinder(CFrame.new(O.X, (S - 8 + C + 6) / 2, O.Z), alto, Caverna.RADIO_ROCA, Enum.Material.Slate)
	-- el hueco (desde 4 por debajo de SUELO: así el suelo de terreno queda justo en
	-- SUELO; comprobado en Studio, con la pintura de debajo: el suelo queda 4 por encima del fondo del hueco)
	T:FillCylinder(CFrame.new(O.X, (S - 4 + C) / 2, O.Z), C - (S - 4), Caverna.RADIO, Enum.Material.Air)
	local rocas = { Enum.Material.Slate, Enum.Material.Basalt, Enum.Material.Slate, Enum.Material.Rock }
	-- paredes irregulares: bolas de roca por el borde, en dos alturas
	for g = 0, 359, 7 do
		local r = Caverna.RADIO + rng:NextNumber(-6, 6)
		T:FillBall(polar(O, g + rng:NextNumber(-3, 3), r, rng:NextNumber(S + 6, S + 26)), rng:NextNumber(10, 18), rocas[rng:NextInteger(1, #rocas)])
		T:FillBall(polar(O, g + rng:NextNumber(-3, 3), r + 4, rng:NextNumber(S + 30, C - 6)), rng:NextNumber(10, 20), rocas[rng:NextInteger(1, #rocas)])
	end
	-- el techo: bultos que cuelgan
	for _ = 1, 200 do
		local g, r = rng:NextNumber(0, 360), rng:NextNumber(30, Caverna.RADIO - 6)
		T:FillBall(polar(O, g, r, C + rng:NextNumber(-1, 3)), rng:NextNumber(4, 11), rocas[rng:NextInteger(1, 3)])
	end
	-- el suelo de tierra y lomas de barro junto a la pared
	local reg = Region3.new(Vector3.new(O.X - Caverna.RADIO, S - 8, O.Z - Caverna.RADIO), Vector3.new(O.X + Caverna.RADIO, S, O.Z + Caverna.RADIO)):ExpandToGrid(4)
	T:ReplaceMaterial(reg, 4, Enum.Material.Slate, Enum.Material.Basalt) -- el suelo, de roca oscura
	-- y todo el suelo pintado en la capa de debajo: así queda parejo justo en
	-- SUELO (comprobado en Studio: sin pintar quedaba a -110 o -107,8)
	T:FillCylinder(CFrame.new(O.X, S - 6, O.Z), 4, Caverna.RADIO - 2, Enum.Material.Basalt)
	for g = 0, 359, 11 do
		T:FillBall(polar(O, g + rng:NextNumber(-4, 4), Caverna.RADIO - rng:NextNumber(4, 14), S), rng:NextNumber(6, 12), Enum.Material.Ground)
	end
	-- las grutas: se vacía la roca que entra y se allana el suelo
	for _, gr in ipairs(Caverna.GRUTAS) do
		local c = polar(O, gr.grados, gr.radio, 0)
		-- (hasta algo más alto que la zona más alta, 27: el techo no se toca,
		-- si no, sus bultos quedaban cortados y parecían piedras flotando)
		local arriba = S + 34
		T:FillCylinder(CFrame.new(c.X, (S - 4 + arriba) / 2, c.Z), arriba - (S - 4), gr.libre + 3, Enum.Material.Air)
		T:FillCylinder(CFrame.new(c.X, S - 6, c.Z), 4, gr.libre + 3, Enum.Material.Basalt)
	end
	-- manchas de grava y de pizarra en el suelo
	for _ = 1, 60 do
		local p = polar(O, rng:NextNumber(0, 360), rng:NextNumber(Caverna.PLAZA + 10, Caverna.RADIO - 8), S - 6)
		if libre(O, p, 2) then
			T:FillCylinder(CFrame.new(p), 4, rng:NextNumber(5, 12), rng:NextNumber() < 0.55 and Enum.Material.Salt or Enum.Material.Ground)
		end
	end
	-- los caminos: la plaza del centro, el anillo, los caminos al anillo y a cada gruta
	T:FillCylinder(CFrame.new(O.X, S - 6, O.Z), 4, Caverna.PLAZA, Enum.Material.Cobblestone)
	for g = 0, 359, 2.5 do
		T:FillBlock(CFrame.new(polar(O, g, Caverna.ANILLO, S - 6)) * CFrame.Angles(0, -math.rad(g), 0), Vector3.new(8, 4, 8), Enum.Material.Pavement)
	end
	local function camino(grados, r0, r1, ancho)
		local a = polar(O, grados, r0, S - 6)
		local b = polar(O, grados, r1, S - 6)
		T:FillBlock(CFrame.lookAt((a + b) / 2, b), Vector3.new(ancho, 4, (b - a).Magnitude), Enum.Material.Pavement)
	end
	for _, g in ipairs(Caverna.RADIOS) do
		camino(g, Caverna.PLAZA - 2, Caverna.ANILLO, 7)
	end
	for _, gr in ipairs(Caverna.GRUTAS) do
		camino(gr.grados, Caverna.ANILLO, gr.radio - gr.libre + 4, 7)
	end
	-- peñascos sueltos junto a las paredes
	for _ = 1, 160 do
		local p = polar(O, rng:NextNumber(0, 360), rng:NextNumber(150, Caverna.RADIO - 6), S)
		local rad = rng:NextNumber(3, 7)
		if libre(O, p, rad - 4) then
			T:FillBall(p + Vector3.new(0, rad * 0.3, 0), rad, rocas[rng:NextInteger(1, #rocas)])
		end
	end
	-- el pozo de la trampilla del Foso (la tapa de madera lo cubre)
	do
		local t = Caverna.TRAMPILLA
		local c = polar(O, t.grados, t.radio, 0)
		T:FillBlock(CFrame.new(c.X, S - (t.hondo + 4) / 2 + 1, c.Z), Vector3.new(7, t.hondo + 6, 7), Enum.Material.Air)
	end
	-- los hormigueros: montículos de tierra
	for _, h in ipairs(Caverna.hormigueros(O)) do
		T:FillBall(h.nido - Vector3.new(0, 1.2, 0), 3.6, Enum.Material.Ground)
	end
	-- las columnas: del suelo al techo, más anchas abajo y arriba
	for _, c in Caverna.COLUMNAS do
		local p = polar(O, c.grados, c.radio, (S + C) / 2)
		T:FillCylinder(CFrame.new(p), C - S + 8, rng:NextNumber(5, 7), Enum.Material.Basalt)
		T:FillBall(Vector3.new(p.X, S + 2, p.Z), rng:NextNumber(8, 9.5), Enum.Material.Slate)
		T:FillBall(Vector3.new(p.X, C - 2, p.Z), rng:NextNumber(10, 12), Enum.Material.Slate)
	end
end

-- LAS CAPAS de la roca: dos vetas de color que recorren las paredes (va
-- después del resto: los rayos no ven el terreno recién escrito hasta el
-- siguiente fotograma, comprobado en Studio)
local function capas(O)
	local T = workspace:FindFirstChildOfClass("Terrain")
	local S = Caverna.SUELO
	for g = 0, 359, 2 do
		for i, capa in ipairs({ { y = S + 13, mat = Enum.Material.Limestone, r = 2.6 }, { y = S + 31, mat = Enum.Material.Concrete, r = 2.2 } }) do
			local y = capa.y + 2.5 * math.sin(math.rad(g * 3 + i * 70))
			local p = pared(O, g, y)
			if p then
				T:FillBall(p, capa.r, capa.mat)
			end
		end
	end
end

-- una estalactita (cuelga del techo) o estalagmita (sube del suelo): bloques
-- girados que se afinan
local function punta(padre, base, abajo, alto, ancho, rng)
	local n = 4
	local y = 0
	for i = 1, n do
		local f = 1 - (i - 1) / n
		local h = alto / n
		local w = ancho * f
		local c = (abajo and -1 or 1) * (y + h / 2)
		local p = caja(padre, CFrame.new(base + Vector3.new(0, c, 0)) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0),
			Vector3.new(w, h + 0.2, w * rng:NextNumber(0.8, 1)), ({ ROCA, ROCA2, ROCA3 })[rng:NextInteger(1, 3)], Enum.Material.Slate)
		p.CastShadow = false
		y += h
	end
end

-- un grupo de cristales
local function cristales(padre, base, rng, conLuz)
	local tono = ({ rgb(126, 116, 178), rgb(110, 150, 176), rgb(168, 120, 150) })[rng:NextInteger(1, 3)]
	for i = 1, 4 do
		local h = rng:NextNumber(2.5, 6.5)
		local w = rng:NextNumber(0.8, 1.6)
		local p = caja(padre, CFrame.new(base + Vector3.new(rng:NextNumber(-1.5, 1.5), h / 2 - 0.4, rng:NextNumber(-1.5, 1.5)))
			* CFrame.Angles(rng:NextNumber(-0.4, 0.4), rng:NextNumber(0, 6.28), rng:NextNumber(-0.4, 0.4)),
			Vector3.new(w, h, w), tono, i == 1 and Enum.Material.Neon or Enum.Material.Glass)
		p.Transparency = i == 1 and 0.1 or 0.25
		p.CastShadow = false
		if conLuz and i == 1 then
			luz(p, tono, 14, 1)
		end
	end
end

-- una raíz que cuelga del techo
local function raiz(padre, base, rng)
	local l = rng:NextNumber(4, 11)
	local p = caja(padre, CFrame.new(base - Vector3.new(0, l / 2, 0)) * CFrame.Angles(rng:NextNumber(-0.15, 0.15), 0, rng:NextNumber(-0.15, 0.15)),
		Vector3.new(0.4, l, 0.4), rgb(74, 58, 44), Enum.Material.Wood)
	p.CastShadow = false
	local hoja = caja(padre, CFrame.new(base - Vector3.new(0, l * rng:NextNumber(0.4, 0.9), 0)), Vector3.new(1.2, 0.5, 0.3), rgb(78, 104, 64), Enum.Material.Grass)
	hoja.CastShadow = false
end

-- un farol de mina (la caja de luz con su tejadillo y rejilla), colgado en `p`
local function linterna(padre, p, rango, brillo)
	local lamp = caja(padre, CFrame.new(p), Vector3.new(0.9, 1.2, 0.9), rgb(255, 210, 150), Enum.Material.Neon)
	lamp.CastShadow = false
	luz(lamp, CALIDA, rango, brillo)
	caja(padre, CFrame.new(p + Vector3.new(0, 0.75, 0)), Vector3.new(1.3, 0.25, 1.3), HIERRO, Enum.Material.Metal).CastShadow = false
	caja(padre, CFrame.new(p - Vector3.new(0, 0.7, 0)), Vector3.new(1.1, 0.2, 1.1), HIERRO, Enum.Material.Metal).CastShadow = false
	for _, sx in ipairs({ -1, 1 }) do
		caja(padre, CFrame.new(p + Vector3.new(sx * 0.5, 0, 0)), Vector3.new(0.12, 1.3, 1), HIERRO, Enum.Material.Metal).CastShadow = false
	end
	return lamp
end

-- un farol de mina en su poste
local function farol(padre, base)
	local poste = caja(padre, CFrame.new(base + Vector3.new(0, 3, 0)), Vector3.new(0.6, 6, 0.6), MADERA2, Enum.Material.Wood, true)
	poste.CastShadow = false
	caja(padre, CFrame.new(base + Vector3.new(0.9, 5.8, 0)), Vector3.new(1.8, 0.3, 0.3), MADERA2, Enum.Material.Wood).CastShadow = false
	linterna(padre, base + Vector3.new(1.6, 4.9, 0), 24, 1.3)
end

-- un farol que cuelga del techo con su cadena, a la altura `y`
local function farolColgante(padre, p, y)
	local arriba = techo(p) + 1
	local largo = arriba - (y + 0.8)
	if largo < 2 then
		return
	end
	local cadena = caja(padre, CFrame.new(p.X, y + 0.8 + largo / 2, p.Z), Vector3.new(0.18, largo, 0.18), HIERRO, Enum.Material.Metal)
	cadena.CastShadow = false
	linterna(padre, Vector3.new(p.X, y, p.Z), 44, 1.15)
end

--[[
	Un ENTIBADO de mina contra la pared: dos postes, la viga, dos tornapuntas
	y su farol. `p` en el suelo, `n` la normal de la pared (hacia la cueva).
]]
local function entibado(padre, p, n)
	local fuera = Vector3.new(n.X, 0, n.Z)
	if fuera.Magnitude < 0.2 then
		return
	end
	fuera = fuera.Unit
	local base = p + fuera * 1.5
	local cf = CFrame.lookAt(base, base + fuera)
	local alto, ancho = 13, 5
	local function en(x, y, z)
		return cf * CFrame.new(x, y, z)
	end
	for _, sx in ipairs({ -1, 1 }) do
		caja(padre, en(sx * ancho, alto / 2, 0), Vector3.new(1.3, alto, 1.3), MADERA, Enum.Material.WoodPlanks, true).CastShadow = false
		local t = caja(padre, en(sx * (ancho - 1.4), alto - 1.6, 0) * CFrame.Angles(0, 0, sx * math.rad(40)), Vector3.new(0.7, 3.6, 0.7), MADERA2, Enum.Material.WoodPlanks)
		t.CastShadow = false
	end
	caja(padre, en(0, alto + 0.6, 0), Vector3.new(ancho * 2 + 2.4, 1.2, 1.5), MADERA2, Enum.Material.WoodPlanks, true).CastShadow = false
	-- el farol colgado de la viga
	caja(padre, en(0, alto - 0.5, -0.9), Vector3.new(0.15, 1, 0.15), HIERRO, Enum.Material.Metal).CastShadow = false
	linterna(padre, en(0, alto - 1.9, -0.9).Position, 26, 1.1)
end

-- un racimo de cuarzo colgado del techo, con su luz suave
local function cuarzoTecho(padre, base, rng)
	local tono = rgb(176, 190, 204)
	for i = 1, rng:NextInteger(3, 5) do
		local h = rng:NextNumber(2, 5.5)
		local w = rng:NextNumber(0.7, 1.4)
		local p = caja(padre, CFrame.new(base + Vector3.new(rng:NextNumber(-1.6, 1.6), -h / 2 + 0.3, rng:NextNumber(-1.6, 1.6)))
			* CFrame.Angles(rng:NextNumber(-0.35, 0.35), rng:NextNumber(0, 6.28), rng:NextNumber(-0.35, 0.35)),
			Vector3.new(w, h, w), tono, i == 1 and Enum.Material.Neon or Enum.Material.Glass)
		p.Transparency = i == 1 and 0.2 or 0.3
		p.CastShadow = false
		if i == 1 then
			luz(p, rgb(190, 204, 220), 38, 0.7)
		end
	end
end

-- piedras caídas al pie de la pared
local function escombros(padre, base, rng)
	for _ = 1, rng:NextInteger(3, 5) do
		local s = rng:NextNumber(0.8, 2.6)
		local q = base + Vector3.new(rng:NextNumber(-3, 3), s * 0.35, rng:NextNumber(-3, 3))
		caja(padre, CFrame.new(q) * CFrame.Angles(rng:NextNumber(0, 6.28), rng:NextNumber(0, 6.28), rng:NextNumber(0, 6.28)),
			Vector3.new(s, s * rng:NextNumber(0.6, 1), s * rng:NextNumber(0.7, 1.1)), ({ ROCA, ROCA2, ROCA3 })[rng:NextInteger(1, 3)], Enum.Material.Slate).CastShadow = false
	end
end

--[[
	EL MONTACARGAS de mina: castillete de madera (cuatro postes, riostras, la
	rueda arriba) con la jaula y su plataforma. `marco`: en el suelo, +Z hacia
	donde se entra (la plaza). `destino` = adónde lleva.
]]
local function montacargas(padre, marco, alto, texto, destino, accion, sub)
	local m = Instance.new("Model")
	m.Name = "Montacargas"
	m.Parent = padre
	local function en(x, y, z)
		return marco * CFrame.new(x, y, z)
	end
	local w = 7
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			caja(m, en(sx * w, alto / 2, sz * w), Vector3.new(1.2, alto, 1.2), MADERA, Enum.Material.WoodPlanks, true)
		end
	end
	for y = 5, alto - 3, 6 do
		for _, sx in ipairs({ -1, 1 }) do
			caja(m, en(sx * w, y, 0), Vector3.new(0.7, 0.7, w * 2), MADERA2, Enum.Material.WoodPlanks)
		end
		caja(m, en(0, y, -w), Vector3.new(w * 2, 0.7, 0.7), MADERA2, Enum.Material.WoodPlanks)
	end
	caja(m, en(0, alto + 0.5, 0), Vector3.new(w * 2 + 2, 1, w * 2 + 2), MADERA2, Enum.Material.WoodPlanks, true)
	-- la rueda de la polea
	local rueda = caja(m, en(0, alto + 4, 0), Vector3.new(0.8, 6, 6), MADERA2, Enum.Material.Wood)
	rueda.Shape = Enum.PartType.Cylinder
	rueda:SetAttribute("RuedaGira", 0.6)
	caja(m, en(0, alto + 4, 0), Vector3.new(1, 1, 1), LATON, Enum.Material.Metal)
	-- el cable y la jaula (abierta por delante)
	caja(m, en(0, alto / 2 + 4, 0), Vector3.new(0.25, alto - 6, 0.25), rgb(60, 58, 56), Enum.Material.Metal)
	local suelo = caja(m, en(0, 0.3, 0), Vector3.new(10, 0.6, 10), rgb(120, 108, 92), Enum.Material.DiamondPlate, true)
	suelo.Name = "MontacargasSuelo"
	for _, sx in ipairs({ -1, 1 }) do
		caja(m, en(sx * 4.8, 4, 0), Vector3.new(0.3, 7.4, 10), rgb(70, 66, 64), Enum.Material.Metal).Transparency = 0.55
	end
	caja(m, en(0, 4, -4.8), Vector3.new(10, 7.4, 0.3), rgb(70, 66, 64), Enum.Material.Metal).Transparency = 0.55
	caja(m, en(0, 7.9, 0), Vector3.new(10, 0.4, 10), rgb(70, 66, 64), Enum.Material.Metal)
	-- el letrero (mirando a la plaza) y los faroles de la boca
	local letrero = caja(m, en(0, 10, 7.3), Vector3.new(10, 2.2, 0.4), MADERA2, Enum.Material.WoodPlanks)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.MaxDistance = 140
	gui.Parent = letrero
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.Fantasy
	t.TextScaled = true
	t.TextColor3 = rgb(239, 227, 200)
	t.Text = texto
	t.Parent = gui
	if sub then
		-- (29/11/2026) debajo, lo que hay abajo
		local tabla = caja(m, en(0, 8.25, 7.3), Vector3.new(7, 1.2, 0.3), MADERA, Enum.Material.WoodPlanks)
		local g2 = Instance.new("SurfaceGui")
		g2.Face = Enum.NormalId.Back
		g2.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		g2.PixelsPerStud = 40
		g2.MaxDistance = 100
		g2.Parent = tabla
		local t2 = Instance.new("TextLabel")
		t2.Size = UDim2.new(1, -12, 1, -6)
		t2.Position = UDim2.fromOffset(6, 3)
		t2.BackgroundTransparency = 1
		t2.Font = Enum.Font.Fantasy
		t2.TextScaled = true
		t2.TextColor3 = rgb(239, 227, 200)
		t2.Text = sub
		t2.Parent = g2
	end
	for _, sx in ipairs({ -1, 1 }) do
		local f = caja(m, en(sx * 8.4, 6.5, 7.6), Vector3.new(0.9, 1.2, 0.9), rgb(255, 210, 150), Enum.Material.Neon)
		luz(f, CALIDA, 16, 1)
	end
	-- el aviso para viajar (lo atiende CavernaService)
	local pp = Instance.new("ProximityPrompt")
	pp.Name = "PromptCaverna"
	pp.ActionText = accion
	pp.ObjectText = "Montacargas"
	pp.HoldDuration = 0.4
	pp.MaxActivationDistance = 9
	pp.RequiresLineOfSight = false
	pp:SetAttribute("Destino", destino)
	pp.Parent = suelo
	return m
end


--[[
	(30/11/2026) LA CUEVA EN OBRAS. El dueño: "agrega detalles de madera a la
	cueva, como si estuviera semi construida o en construcción, para que
	combine con los detalles de madera de varias de las zonas que están allí
	y no se sienta tan artificial". La misma madera que los pueblos de las
	zonas y el montacargas: vías de vagoneta (algunas a medio poner),
	pórticos y pasarelas de tablones en la boca de cada gruta, andamios
	contra las paredes, armazones a medio levantar y lo de una obra (cajas,
	toneles, tablones apilados, caballetes, escaleras, carretillas).
]]
local MADERA3 = rgb(146, 108, 72) -- tablón nuevo, más claro
local HIERRO2 = rgb(84, 80, 80)
local WP, WD = Enum.Material.WoodPlanks, Enum.Material.Wood

-- un marco local en el suelo (x a lo ancho, z hacia delante)
local function en(cf, x, y, z)
	return cf * CFrame.new(x, y, z)
end

local function cajaObra(padre, cf, s)
	s = s or 2.2
	local c = caja(padre, cf * CFrame.new(0, s / 2, 0), Vector3.new(s, s, s), MADERA3, WP, true)
	c.CastShadow = false
	for _, y in ipairs({ 0.12, s - 0.12 }) do
		caja(padre, cf * CFrame.new(0, y, 0), Vector3.new(s + 0.1, 0.2, s + 0.1), MADERA2, WD).CastShadow = false
	end
	caja(padre, cf * CFrame.new(0, s / 2, -s / 2 - 0.03) * CFrame.Angles(0, 0, math.rad(45)), Vector3.new(0.2, s * 1.35, 0.1), MADERA2, WD).CastShadow = false
end

local function tonel(padre, cf, tumbado)
	local p
	if tumbado then
		p = caja(padre, cf * CFrame.new(0, 1.1, 0), Vector3.new(2.6, 2.2, 2.2), MADERA, WP, true)
	else
		p = caja(padre, cf * CFrame.new(0, 1.3, 0) * CFrame.Angles(0, 0, math.rad(90)), Vector3.new(2.6, 2.1, 2.1), MADERA, WP, true)
	end
	p.Shape = Enum.PartType.Cylinder
	p.CastShadow = false
	for _, k in ipairs({ -0.85, 0.85 }) do
		local a
		if tumbado then
			a = caja(padre, cf * CFrame.new(k, 1.1, 0), Vector3.new(0.18, 2.3, 2.3), HIERRO2, Enum.Material.Metal)
		else
			a = caja(padre, cf * CFrame.new(0, 1.3 + k, 0) * CFrame.Angles(0, 0, math.rad(90)), Vector3.new(0.18, 2.2, 2.2), HIERRO2, Enum.Material.Metal)
		end
		a.Shape = Enum.PartType.Cylinder
		a.CastShadow = false
	end
end

-- tablones apilados (en cruz, como en un aserradero)
local function pilaTablones(padre, cf, rng)
	for i = 0, rng:NextInteger(3, 5) do
		local giro = (i % 2 == 0) and 0 or math.rad(90)
		for k = -1, 1 do
			local t = caja(padre, cf * CFrame.Angles(0, giro, 0) * CFrame.new(k * 1.1, 0.2 + i * 0.4, 0), Vector3.new(0.9, 0.35, 6), i % 2 == 0 and MADERA3 or MADERA, WP)
			t.CastShadow = false
		end
	end
end

local function caballete(padre, cf)
	caja(padre, cf * CFrame.new(0, 2.2, 0), Vector3.new(4, 0.4, 0.6), MADERA, WD, true).CastShadow = false
	for _, sx in ipairs({ -1.5, 1.5 }) do
		for _, sz in ipairs({ -1, 1 }) do
			caja(padre, cf * CFrame.new(sx, 1.1, sz * 0.4) * CFrame.Angles(sz * 0.35, 0, 0), Vector3.new(0.3, 2.3, 0.3), MADERA2, WD).CastShadow = false
		end
	end
	-- un tablón a medio cortar encima
	caja(padre, cf * CFrame.new(0.6, 2.55, 0), Vector3.new(5, 0.3, 0.9), MADERA3, WP).CastShadow = false
end

-- una escalera de mano apoyada (inclinada hacia -z)
local function escalera(padre, cf, alto)
	local inc = CFrame.Angles(math.rad(-16), 0, 0)
	for _, sx in ipairs({ -0.6, 0.6 }) do
		caja(padre, cf * inc * CFrame.new(sx, alto / 2, 0), Vector3.new(0.2, alto, 0.2), MADERA, WD).CastShadow = false
	end
	for y = 0.8, alto - 0.4, 1 do
		caja(padre, cf * inc * CFrame.new(0, y, 0), Vector3.new(1.3, 0.14, 0.14), MADERA2, WD).CastShadow = false
	end
end

local function carretilla(padre, cf)
	caja(padre, cf * CFrame.new(0, 1.2, 0) * CFrame.Angles(math.rad(-8), 0, 0), Vector3.new(2, 0.9, 2.6), MADERA, WP, true).CastShadow = false
	local r = caja(padre, cf * CFrame.new(0, 0.6, 1.6), Vector3.new(0.3, 1.2, 1.2), HIERRO2, Enum.Material.Metal)
	r.Shape = Enum.PartType.Cylinder
	for _, sx in ipairs({ -0.8, 0.8 }) do
		caja(padre, cf * CFrame.new(sx, 1, -1.9) * CFrame.Angles(math.rad(12), 0, 0), Vector3.new(0.2, 0.2, 2.4), MADERA2, WD).CastShadow = false
	end
	-- unas piedras de la obra dentro
	caja(padre, cf * CFrame.new(0, 1.75, 0) * CFrame.Angles(0.4, 0.7, 0.2), Vector3.new(1, 0.7, 0.9), ROCA2, Enum.Material.Slate).CastShadow = false
end

-- un rincón de obra: lo de una obra, al azar, alrededor de `cf`
local function rinconObra(padre, cf, rng)
	local cosas = { "cajas", "toneles", "tablones", "caballete", "carretilla" }
	local a, b = rng:NextInteger(1, #cosas), rng:NextInteger(1, #cosas)
	for i, que in ipairs({ cosas[a], cosas[b] }) do
		local c = cf * CFrame.new((i == 1 and -2.6 or 2.6), 0, rng:NextNumber(-0.8, 0.8)) * CFrame.Angles(0, rng:NextNumber(-0.5, 0.5), 0)
		if que == "cajas" then
			cajaObra(padre, c, 2.2)
			cajaObra(padre, c * CFrame.new(0.2, 2.2, 0.1) * CFrame.Angles(0, 0.4, 0), 1.6)
		elseif que == "toneles" then
			tonel(padre, c, false)
			tonel(padre, c * CFrame.new(0, 0, 2.6), true)
		elseif que == "tablones" then
			pilaTablones(padre, c, rng)
		elseif que == "caballete" then
			caballete(padre, c)
		else
			carretilla(padre, c)
		end
	end
end

--[[
	EL PÓRTICO de la boca de una gruta: dos postes gruesos, el dintel, dos
	tornapuntas y una tabla atravesada (de obra). `cf` en el suelo, mirando al
	centro de la cueva (+Z hacia fuera de la gruta).
]]
local function portico(padre, cf)
	local alto, ancho = 10, 5.4
	for _, sx in ipairs({ -1, 1 }) do
		caja(padre, en(cf, sx * ancho, alto / 2, 0), Vector3.new(1.4, alto, 1.4), MADERA, WP, true).CastShadow = false
		caja(padre, en(cf, sx * ancho, 0.4, 0), Vector3.new(2, 0.8, 2), ROCA, Enum.Material.Slate, true).CastShadow = false
		caja(padre, en(cf, sx * (ancho - 1.3), alto - 1.4, 0) * CFrame.Angles(0, 0, sx * math.rad(42)), Vector3.new(0.7, 3.4, 0.7), MADERA2, WP).CastShadow = false
	end
	caja(padre, en(cf, 0, alto + 0.7, 0), Vector3.new(ancho * 2 + 3, 1.4, 1.6), MADERA2, WP, true).CastShadow = false
	caja(padre, en(cf, 0.8, alto + 1.6, 0.2) * CFrame.Angles(0, 0, math.rad(-7)), Vector3.new(ancho * 2 - 1, 0.35, 0.9), MADERA3, WP).CastShadow = false
end

-- LA PASARELA de tablones de un camino de gruta: dos largueros y tablas
-- atravesadas cada tanto (a ras del suelo), de `a` a `b`
local function pasarela(padre, a, b, rng)
	local d = (b - a) * Vector3.new(1, 0, 1)
	local L = d.Magnitude
	if L < 4 then
		return
	end
	local cf = CFrame.lookAt(a, a + d)
	-- los largueros, en tramos de hasta 16
	local n = math.ceil(L / 16)
	for i = 0, n - 1 do
		local z0, z1 = -L * i / n, -L * (i + 1) / n
		for _, sx in ipairs({ -2.9, 2.9 }) do
			caja(padre, cf * CFrame.new(sx, 0.18, (z0 + z1) / 2), Vector3.new(0.7, 0.36, math.abs(z1 - z0) - 0.2), MADERA2, WD).CastShadow = false
		end
	end
	-- las tablas atravesadas (alguna falta: está en obras)
	for z = 1, L - 1, 2.2 do
		if rng:NextNumber() > 0.12 then
			caja(padre, cf * CFrame.new(rng:NextNumber(-0.15, 0.15), 0.3, -z) * CFrame.Angles(0, rng:NextNumber(-0.05, 0.05), 0), Vector3.new(6.4, 0.24, 1.6), MADERA3:Lerp(MADERA, rng:NextNumber(0, 0.6)), WP).CastShadow = false
		end
	end
end

-- LAS VÍAS de vagoneta: un arco del anillo (por su borde de dentro), de g0 a
-- g1 grados; las traviesas cada 1,8; al final, el tramo sin raíles (a medio poner)
local function vias(padre, O, g0, g1, r, rng)
	local S = Caverna.SUELO
	local paso = math.deg(1.8 / r)
	local finRieles = g1 - (g1 - g0) * 0.22
	for g = g0, g1, paso do
		local p = polar(O, g, r, S)
		local t = polar(O, g + 0.01, r, S)
		local cf = CFrame.lookAt(p, t)
		caja(padre, cf * CFrame.new(0, 0.1, 0), Vector3.new(2.4, 0.2, 0.55), MADERA, WD).CastShadow = false
	end
	-- los raíles, en tramos rectos cortos
	local tramo = math.deg(6 / r)
	for g = g0, finRieles - tramo, tramo do
		local a, b = polar(O, g, r, S), polar(O, g + tramo, r, S)
		local cf = CFrame.lookAt((a + b) / 2, b)
		for _, sx in ipairs({ -0.75, 0.75 }) do
			caja(padre, cf * CFrame.new(sx, 0.32, 0), Vector3.new(0.2, 0.22, (b - a).Magnitude + 0.05), HIERRO2, Enum.Material.Metal).CastShadow = false
		end
	end
	-- raíles sueltos en el suelo, junto al tramo sin poner
	local q = polar(O, finRieles + (g1 - finRieles) / 2, r + 3.5, S)
	for k = 0, 2 do
		caja(padre, CFrame.lookAt(q, polar(O, finRieles + 2, r + 3.5, S)) * CFrame.new(k * 0.35 - 0.35, 0.12 + k * 0.05, 0), Vector3.new(0.2, 0.2, 6), HIERRO2, Enum.Material.Metal).CastShadow = false
	end
end

-- una vagoneta sobre la vía (en el grado g)
local function vagonetaEn(padre, O, g, r, carga)
	local S = Caverna.SUELO
	local p = polar(O, g, r, S)
	local cf = CFrame.lookAt(p, polar(O, g + 0.01, r, S))
	caja(padre, cf * CFrame.new(0, 1.35, 0), Vector3.new(2.4, 1.4, 3.2), MADERA, WP, true).CastShadow = false
	caja(padre, cf * CFrame.new(0, 2.1, 0), Vector3.new(2.6, 0.25, 3.4), HIERRO2, Enum.Material.Metal).CastShadow = false
	for _, sx in ipairs({ -0.75, 0.75 }) do
		for _, sz in ipairs({ -1, 1 }) do
			local w = caja(padre, cf * CFrame.new(sx, 0.6, sz), Vector3.new(0.25, 0.8, 0.8), HIERRO2, Enum.Material.Metal)
			w.Shape = Enum.PartType.Cylinder
			w.CastShadow = false
		end
	end
	if carga then
		for i = 0, 4 do
			caja(padre, cf * CFrame.new(-0.5 + (i % 2), 2.3 + (i % 2) * 0.2, -1 + i * 0.5) * CFrame.Angles(i, i * 0.7, 0), Vector3.new(0.8, 0.7, 0.8), carga, Enum.Material.Slate).CastShadow = false
		end
	end
end

-- UN ARMAZÓN a medio levantar: la casa de madera que se está haciendo
-- (cuatro postes, las vigas, dos cerchas y unas tablas de pared)
local function armazon(padre, cf, rng)
	local w, d, h = 9, 7, 8
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			caja(padre, en(cf, sx * w / 2, h / 2, sz * d / 2), Vector3.new(0.9, h, 0.9), MADERA, WP, true).CastShadow = false
		end
		caja(padre, en(cf, sx * w / 2, h + 0.35, 0), Vector3.new(0.8, 0.7, d + 0.9), MADERA2, WP).CastShadow = false
	end
	caja(padre, en(cf, 0, h + 0.35, -d / 2), Vector3.new(w + 0.9, 0.7, 0.8), MADERA2, WP).CastShadow = false
	-- las cerchas del tejado (en triángulo)
	for _, z in ipairs({ -d / 2, d / 2 }) do
		for _, sx in ipairs({ -1, 1 }) do
			caja(padre, en(cf, sx * w / 4, h + 2, z) * CFrame.Angles(0, 0, sx * math.rad(-38)), Vector3.new(0.6, 6.2, 0.6), MADERA2, WP).CastShadow = false
		end
	end
	-- media pared de tablas en un lado, y una tabla a medio clavar
	for y = 0.6, 3.6, 1 do
		caja(padre, en(cf, 0, y, -d / 2), Vector3.new(w - 0.6, 0.85, 0.25), MADERA3:Lerp(MADERA, rng:NextNumber(0, 0.5)), WP).CastShadow = false
	end
	caja(padre, en(cf, -1.5, 4.9, -d / 2) * CFrame.Angles(0, 0, math.rad(14)), Vector3.new(w * 0.55, 0.85, 0.25), MADERA3, WP).CastShadow = false
	-- el suelo de tablas, a medias
	for x = -w / 2 + 1, 0.5, 1.1 do
		caja(padre, en(cf, x, 0.15, 0), Vector3.new(1, 0.3, d), MADERA3:Lerp(MADERA2, rng:NextNumber(0, 0.4)), WP).CastShadow = false
	end
	escalera(padre, en(cf, w / 2 + 1.2, 0, 1), 8)
	-- un farol colgado de la viga de delante
	linterna(padre, en(cf, 0, h - 1, d / 2 + 0.6).Position, 22, 1)
end

--[[
	UN ANDAMIO contra la pared: dos alturas de postes, plataformas de
	tablones, crucetas, una escalera y un cubo colgado de su polea. `p` en el
	suelo, `n` la normal de la pared (hacia la cueva).
]]
local function andamio(padre, p, n, rng)
	local fuera = Vector3.new(n.X, 0, n.Z)
	if fuera.Magnitude < 0.2 then
		return
	end
	fuera = fuera.Unit
	local base = p + fuera * 3.5
	local cf = CFrame.lookAt(base, base + fuera)
	local w, d = 8, 4
	local pisos = rng:NextInteger(2, 3)
	local h = 6.5
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			caja(padre, en(cf, sx * w / 2, h * pisos / 2, sz * d / 2), Vector3.new(0.5, h * pisos, 0.5), MADERA, WD, true).CastShadow = false
		end
	end
	for k = 1, pisos do
		local y = k * h
		for x = -w / 2 + 0.6, w / 2 - 0.6, 1.2 do
			caja(padre, en(cf, x, y, 0), Vector3.new(1.05, 0.3, d + 0.6), MADERA3:Lerp(MADERA, rng:NextNumber(0, 0.5)), WP, true).CastShadow = false
		end
		-- la baranda de delante
		caja(padre, en(cf, 0, y + 1.3, d / 2), Vector3.new(w, 0.25, 0.25), MADERA2, WD).CastShadow = false
		-- la cruceta del piso
		caja(padre, en(cf, 0, y - h / 2, d / 2) * CFrame.Angles(0, 0, math.atan2(h, w)), Vector3.new(0.3, math.sqrt(w * w + h * h) - 0.4, 0.3), MADERA2, WD).CastShadow = false
	end
	escalera(padre, en(cf, w / 2 + 0.9, 0, 0.6), h + 1)
	-- la polea con su cubo
	caja(padre, en(cf, -w / 2 - 1.2, h * pisos + 0.4, 0), Vector3.new(2.6, 0.35, 0.35), MADERA2, WD).CastShadow = false
	caja(padre, en(cf, -w / 2 - 2.2, h * pisos / 2 + 1.5, 0), Vector3.new(0.1, h * pisos - 2.6, 0.1), rgb(150, 132, 100), Enum.Material.Fabric).CastShadow = false
	caja(padre, en(cf, -w / 2 - 2.2, 1.6, 0), Vector3.new(1, 1, 1), MADERA, WP).CastShadow = false
	-- su farol, colgado del piso de arriba (si no, quedaba a oscuras)
	caja(padre, en(cf, 0, h * pisos - 0.6, d / 2 + 0.3), Vector3.new(0.15, 1, 0.15), HIERRO, Enum.Material.Metal).CastShadow = false
	linterna(padre, en(cf, 0, h * pisos - 1.9, d / 2 + 0.3).Position, 26, 1.1)
	-- y la obra al pie
	rinconObra(padre, en(cf, 0, 0, d / 2 + 3.5), rng)
end

-- un cartel de madera en su poste (el nombre por las dos caras), mirando a `hacia`
local function cartel(padre, base, hacia, texto)
	local cf = CFrame.lookAt(base, Vector3.new(hacia.X, base.Y, hacia.Z))
	caja(padre, cf * CFrame.new(0, 3, 0), Vector3.new(0.7, 6, 0.7), MADERA2, Enum.Material.Wood, true)
	local tabla = caja(padre, cf * CFrame.new(0, 5.6, -0.45), Vector3.new(8.5, 1.9, 0.3), MADERA, Enum.Material.WoodPlanks)
	caja(padre, cf * CFrame.new(0, 6.65, -0.45), Vector3.new(8.9, 0.22, 0.42), LATON, Enum.Material.Metal)
	for _, cara in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
		local gui = Instance.new("SurfaceGui")
		gui.Face = cara
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 40
		gui.MaxDistance = 120
		gui.Parent = tabla
		local t = Instance.new("TextLabel")
		t.Size = UDim2.new(1, -16, 1, -8)
		t.Position = UDim2.fromOffset(8, 4)
		t.BackgroundTransparency = 1
		t.Font = Enum.Font.Fantasy
		t.TextScaled = true
		t.TextColor3 = rgb(239, 227, 200)
		t.Text = texto
		t.Parent = gui
	end
end

-- lo que cuelga del techo: estalactitas y raíces (`alto(p)` = el techo ahí)
local function delTecho(deco, O, rng, alto)
	local C = Caverna.TECHO
	local n = 0
	for _ = 1, 600 do
		if n >= 100 then
			break
		end
		local p = polar(O, rng:NextNumber(0, 360), rng:NextNumber(20, Caverna.RADIO - 14), C)
		if libre(O, p, -8) then
			n += 1
			punta(deco, Vector3.new(p.X, alto(p) + 1, p.Z), true, rng:NextNumber(4, 12), rng:NextNumber(2, 4.5), rng)
		end
	end
	n = 0
	for _ = 1, 300 do
		if n >= 40 then
			break
		end
		local p = polar(O, rng:NextNumber(0, 360), rng:NextNumber(30, Caverna.RADIO - 20), C)
		if libre(O, p, -4) then
			n += 1
			raiz(deco, Vector3.new(p.X, alto(p) + 0.5, p.Z), rng)
		end
	end
end

function Caverna.construir(padre, O)
	local rng = Random.new(2911)
	local modelo = Instance.new("Model")
	modelo.Name = "Caverna"
	pcall(function()
		modelo.ModelStreamingMode = Enum.ModelStreamingMode.Default
	end)
	local S, C = Caverna.SUELO, Caverna.TECHO
	Caverna.hayTerreno = pcall(terreno, O, rng)
	local deco = Instance.new("Model")
	deco.Name = "Ambiente"
	deco.Parent = modelo
	-- estalactitas y raíces: con terreno van en Caverna.paredes, pegadas al
	-- techo de verdad (aquí aún no se puede medir); sin él (Lune), aquí
	if not Caverna.hayTerreno then
		delTecho(deco, O, rng, function()
			return C
		end)
	end
	local n = 0
	-- estalagmitas (más cerca de las paredes)
	n = 0
	for _ = 1, 600 do
		if n >= 55 then
			break
		end
		local p = polar(O, rng:NextNumber(0, 360), rng:NextNumber(60, Caverna.RADIO - 12), S)
		if libre(O, p, 2) then
			n += 1
			punta(deco, p, false, rng:NextNumber(3, 9), rng:NextNumber(2, 4), rng)
		end
	end
	-- cristales
	n = 0
	for _ = 1, 400 do
		if n >= 18 then
			break
		end
		local p = polar(O, rng:NextNumber(0, 360), rng:NextNumber(70, Caverna.RADIO - 10), S)
		if libre(O, p, 2) then
			n += 1
			cristales(deco, p, rng, n % 2 == 1)
		end
	end
	-- faroles: alrededor de la plaza del centro y a lo largo del anillo
	for g = 0, 359, 45 do
		farol(deco, polar(O, g + 22, Caverna.PLAZA + 3, S))
	end
	for g = 12, 359, 24 do
		-- (no junto al cartel de una gruta)
		local junto = false
		for _, gr in ipairs(Caverna.GRUTAS) do
			if difAng(g, gr.grados) < 6 then
				junto = true
			end
		end
		if not junto then
			farol(deco, polar(O, g, Caverna.ANILLO + 7, S))
		end
	end
	-- LA TRAMPILLA DEL FOSO: marco de vigas, la tapa de dos hojas con sus
	-- herrajes y el candado (cerrada: se abre con la historia), y la escalera
	-- de mano del pozo
	do
		local t = Caverna.TRAMPILLA
		local tm = Instance.new("Model")
		tm.Name = "TrampillaFoso"
		tm.Parent = modelo
		local c = polar(O, t.grados, t.radio, S)
		local cf = CFrame.lookAt(c, Vector3.new(O.X, S, O.Z))
		for _, lado in ipairs({ { 0, -4, 9, 1.2 }, { 0, 4, 9, 1.2 }, { -4, 0, 1.2, 9 }, { 4, 0, 1.2, 9 } }) do
			caja(tm, cf * CFrame.new(lado[1], 0.3, lado[2]), Vector3.new(lado[3], 0.6, lado[4]), MADERA2, WP, true).CastShadow = false
		end
		-- (30/11/2026, tanda D) las piezas de la tapa llevan el atributo "Tapa":
		-- HistoriaParque las quita en la pantalla de quien ya abrió el Foso
		for _, sx in ipairs({ -1.75, 1.75 }) do
			local hoja = caja(tm, cf * CFrame.new(sx, 0.35, 0), Vector3.new(3.4, 0.4, 7), MADERA, WP, true)
			hoja.CastShadow = false
			hoja:SetAttribute("Tapa", true)
			for _, z in ipairs({ -2.2, 2.2 }) do
				local herraje = caja(tm, cf * CFrame.new(sx, 0.58, z), Vector3.new(3.2, 0.1, 0.4), HIERRO2, Enum.Material.Metal)
				herraje.CastShadow = false
				herraje:SetAttribute("Tapa", true)
			end
		end
		local candado = caja(tm, cf * CFrame.new(0, 0.75, 0), Vector3.new(0.6, 0.6, 0.35), LATON, Enum.Material.Metal)
		candado.CastShadow = false
		candado:SetAttribute("Tapa", true)
		local asa = caja(tm, cf * CFrame.new(0, 1.15, 0), Vector3.new(0.45, 0.35, 0.12), HIERRO2, Enum.Material.Metal)
		asa.CastShadow = false
		asa:SetAttribute("Tapa", true)
		-- la escalera del pozo, por la pared de delante
		for _, sx in ipairs({ -0.7, 0.7 }) do
			caja(tm, cf * CFrame.new(sx, -t.hondo / 2, -3.1), Vector3.new(0.2, t.hondo, 0.2), MADERA, WD).CastShadow = false
		end
		for y = -t.hondo + 0.8, -0.6, 1 do
			caja(tm, cf * CFrame.new(0, y, -3.1), Vector3.new(1.5, 0.14, 0.14), MADERA2, WD).CastShadow = false
		end
		-- un farol en un poste junto a la trampilla
		farol(tm, (cf * CFrame.new(5.5, 0, 2)).Position)
	end
	-- los hormigueros: la boca (oscura, con su borde de tierra) y el montoncito
	-- de hojas y semillas al que van las hormigas
	do
		local hm = Instance.new("Model")
		hm.Name = "Hormigueros"
		hm.Parent = modelo
		local hojas = { rgb(96, 118, 60), rgb(132, 110, 58), rgb(150, 92, 52) }
		for i, h in ipairs(Caverna.hormigueros(O)) do
			local boca = caja(hm, CFrame.new(h.nido + Vector3.new(0, 2.35, 0)), Vector3.new(1.1, 0.3, 1.1), rgb(26, 20, 16), Enum.Material.SmoothPlastic)
			boca.Name = "Boca_" .. i
			boca.CastShadow = false
			for k = 1, 6 do
				local a = k / 6 * math.pi * 2
				caja(hm, CFrame.new(h.nido + Vector3.new(math.cos(a) * 1.5, 2.05, math.sin(a) * 1.5)) * CFrame.Angles(0, a, 0.3),
					Vector3.new(0.6, 0.35, 0.5), rgb(124, 92, 62), Enum.Material.Ground).CastShadow = false
			end
			for k = 1, 7 do
				local q = h.comida + Vector3.new(rng:NextNumber(-1.3, 1.3), 0.08 + k * 0.05, rng:NextNumber(-1.3, 1.3))
				caja(hm, CFrame.new(q) * CFrame.Angles(0, rng:NextNumber(0, 6.28), rng:NextNumber(-0.2, 0.2)),
					Vector3.new(rng:NextNumber(0.8, 1.3), 0.08, rng:NextNumber(0.5, 0.9)), hojas[rng:NextInteger(1, #hojas)], Enum.Material.Grass).CastShadow = false
			end
			for k = 1, 4 do
				caja(hm, CFrame.new(h.comida + Vector3.new(rng:NextNumber(-1, 1), 0.5, rng:NextNumber(-1, 1))), Vector3.new(0.3, 0.25, 0.3), rgb(196, 160, 96), Enum.Material.SmoothPlastic).CastShadow = false
			end
		end
	end
	-- LA CUEVA EN OBRAS (30/11/2026): vías, pórticos y pasarelas de las grutas,
	-- rincones de obra y armazones a medio levantar (los andamios, en paredes)
	do
		local ob = Instance.new("Model")
		ob.Name = "Obras"
		ob.Parent = modelo
		local orng = Random.new(3011)
		local centro = Vector3.new(O.X, S, O.Z)
		-- las vías, por el borde de dentro del anillo (entre los caminos al centro)
		local rv = Caverna.ANILLO - 6
		vias(ob, O, 14, 52, rv, orng)
		vagonetaEn(ob, O, 22, rv, ROCA2)
		vagonetaEn(ob, O, 31, rv, nil)
		vias(ob, O, 197, 222, rv, orng)
		vagonetaEn(ob, O, 206, rv, rgb(150, 98, 64))
		-- en la boca de cada gruta: su pórtico, la pasarela desde el anillo y un rincón de obra
		for _, gr in ipairs(Caverna.GRUTAS) do
			local rb = gr.radio - gr.libre - 1.5
			local boca = polar(O, gr.grados, rb, S)
			local cf = CFrame.lookAt(boca, centro)
			portico(ob, cf)
			pasarela(ob, polar(O, gr.grados, Caverna.ANILLO + 4.5, S), polar(O, gr.grados, rb - 1, S), orng)
			local rc = cf * CFrame.new(-10, 0, -4)
			if libre(O, rc.Position, 0) then
				rinconObra(ob, rc * CFrame.Angles(0, orng:NextNumber(-0.4, 0.4), 0), orng)
			end
		end
		-- armazones a medio levantar, cerca de las paredes
		local n = 0
		for _ = 1, 400 do
			if n >= 3 then
				break
			end
			local p = polar(O, orng:NextNumber(0, 360), orng:NextNumber(195, 245), S)
			if libre(O, p, 8) then
				n += 1
				armazon(ob, CFrame.lookAt(p, centro) * CFrame.Angles(0, orng:NextNumber(-0.6, 0.6), 0), orng)
			end
		end
		-- rincones de obra sueltos
		n = 0
		for _ = 1, 400 do
			if n >= 10 then
				break
			end
			local p = polar(O, orng:NextNumber(0, 360), orng:NextNumber(Caverna.PLAZA + 20, 245), S)
			if libre(O, p, 4) then
				n += 1
				rinconObra(ob, CFrame.new(p) * CFrame.Angles(0, orng:NextNumber(0, 6.28), 0), orng)
			end
		end
	end
	-- los carteles: en el anillo, a un lado del camino de cada gruta con algo
	for _, gr in ipairs(Caverna.GRUTAS) do
		if gr.nombre then
			local r = Caverna.ANILLO + 9
			local p = polar(O, gr.grados + math.deg(5.5 / r), r, S)
			cartel(deco, p, Vector3.new(O.X, S, O.Z), gr.nombre)
		end
	end
	-- los dos montacargas: arriba (junto a la plaza) y abajo, en la misma columna
	local A = Caverna.ASCENSOR
	local arriba = Vector3.new(O.X + A.x, -0.25, O.Z + A.z)
	-- la boca mira a la plaza (arriba) y al centro de la cueva (abajo)
	local hacia = Vector3.new(O.X, 0, O.Z)
	local abajo = Vector3.new(O.X + A.x, S, O.Z + A.z)
	local mArriba = montacargas(modelo, CFrame.lookAt(arriba, Vector3.new(hacia.X, arriba.Y, hacia.Z)) * CFrame.Angles(0, math.pi, 0), 16, "LA CAVERNA", abajo + Vector3.new(0, 4, 0), "Bajar", "MINIJUEGOS")
	mArriba.Name = "MontacargasArriba"
	local mAbajo = montacargas(modelo, CFrame.lookAt(abajo, Vector3.new(hacia.X, abajo.Y, hacia.Z)) * CFrame.Angles(0, math.pi, 0), C - S - 4, "AL CAMPAMENTO", arriba + Vector3.new(0, 4, 0), "Subir")
	mAbajo.Name = "MontacargasAbajo"
	modelo.Parent = padre
	-- LO DE LAS PAREDES Y EL TECHO (solo con terreno: se pega donde está la
	-- roca; dos fotogramas después, cuando los rayos ya ven el terreno nuevo)
	if Caverna.hayTerreno then
		task.spawn(function()
			task.wait()
			task.wait()
			Caverna.paredes(modelo, O)
		end)
	end
	return modelo
end

--[[
	(29/11/2026, tanda 3) EL MONTACARGAS DE LA GALERÍA: `arriba` = su marco en
	el suelo de la sala de la Galería (+Z hacia donde se entra); abajo, en
	Caverna.ASCENSOR_GALERIA, mirando al centro de la cueva. La sala mide 21
	de alto: el castillete de arriba es bajo.
]]
function Caverna.montacargasGaleria(modelo, O, arriba)
	local S, C = Caverna.SUELO, Caverna.TECHO
	local A = Caverna.ASCENSOR_GALERIA
	local abajo = polar(O, A.grados, A.radio, S)
	local hacia = Vector3.new(O.X, S, O.Z)
	local marcoAbajo = CFrame.lookAt(abajo, hacia) * CFrame.Angles(0, math.pi, 0)
	local mArriba = montacargas(modelo, arriba, 10, "LA CAVERNA", abajo + Vector3.new(0, 4, 0), "Bajar", "MINIJUEGOS Y CLUB")
	mArriba.Name = "MontacargasGaleria"
	local mAbajo = montacargas(modelo, marcoAbajo, C - S - 4, "LA GALERÍA", arriba.Position + Vector3.new(0, 4, 0), "Subir", "JUEGOS DE MESA")
	mAbajo.Name = "MontacargasGaleriaAbajo"
	return mArriba, mAbajo
end

function Caverna.paredes(modelo, O)
	local S, C = Caverna.SUELO, Caverna.TECHO
	local rng = Random.new(2912)
	capas(O)
	task.wait()
	do
		local pared_ = Instance.new("Model")
		pared_.Name = "Paredes"
		-- estalactitas y raíces, en el techo de verdad
		delTecho(pared_, O, rng, techo)
		-- los entibados (fuera de las grutas)
		local entibadosEn = {}
		for g = 4, 359, 13 do
			local ga = g + rng:NextNumber(-3, 3)
			local p, nrm = pared(O, ga, S + 3)
			if p and fueraDeGrutas(O, p, 6) then
				entibado(pared_, Vector3.new(p.X, S, p.Z), nrm)
				table.insert(entibadosEn, ga)
			end
		end
		-- los ANDAMIOS (30/11/2026, la cueva en obras): contra la pared, donde no
		-- hay grutas ni entibados cerca
		local hechos = {}
		for g = 2, 359, 4 do
			if #hechos >= 6 then
				break
			end
			local lejos = true
			for _, h in ipairs(hechos) do
				if difAng(g, h) < 28 then
					lejos = false
				end
			end
			for _, e in ipairs(entibadosEn) do
				if difAng(g, e) < 7 then
					lejos = false
				end
			end
			if lejos then
				local p, nrm = pared(O, g, S + 3)
				if p and fueraDeGrutas(O, p, 16) then
					table.insert(hechos, g)
					andamio(pared_, Vector3.new(p.X, S, p.Z), nrm, rng)
				end
			end
		end
		-- (las vetas y repisas de piezas parecían palos flotando en la pared
		-- irregular: fuera) LAS REPISAS DE ROCA, de terreno, que salen de la
		-- pared y se funden con ella
		local T = workspace:FindFirstChildOfClass("Terrain")
		for _ = 1, 40 do
			local p, nrm = pared(O, rng:NextNumber(0, 360), rng:NextNumber(S + 16, C - 10))
			if p and fueraDeGrutas(O, p, 4) then
				local fuera = Vector3.new(nrm.X, 0, nrm.Z)
				if fuera.Magnitude > 0.2 then
					local cf = CFrame.lookAt(p, p + fuera.Unit) * CFrame.Angles(0, 0, rng:NextNumber(-0.2, 0.2))
					T:FillBlock(cf, Vector3.new(rng:NextNumber(8, 16), rng:NextNumber(2, 3.5), rng:NextNumber(6, 9)), Enum.Material.Slate)
				end
			end
		end
		-- piedras caídas al pie de la pared
		for _ = 1, 36 do
			local p, nrm = pared(O, rng:NextNumber(0, 360), S + 1.5)
			if p then
				local q = Vector3.new(p.X, S, p.Z) + Vector3.new(nrm.X, 0, nrm.Z) * 3
				if fueraDeGrutas(O, q, 2) then
					escombros(pared_, q, rng)
				end
			end
		end
		-- cuarzo que cuelga del techo: una luz suave y fría que deja ver la
		-- roca de arriba (sin ella el techo se perdía en negro)
		local n = 0
		for _ = 1, 200 do
			if n >= 16 then
				break
			end
			local p = polar(O, rng:NextNumber(0, 360), rng:NextNumber(Caverna.PLAZA, Caverna.RADIO - 30), 0)
			if libre(O, p, -6) then
				n += 1
				cuarzoTecho(pared_, Vector3.new(p.X, techo(p) + 0.5, p.Z), rng)
			end
		end
		-- los faroles que cuelgan del techo: sobre el anillo y sobre la plaza
		for g = 0, 359, 30 do
			farolColgante(pared_, polar(O, g, Caverna.ANILLO, 0), S + 24)
		end
		for g = 45, 359, 90 do
			farolColgante(pared_, polar(O, g, Caverna.PLAZA * 0.55, 0), S + 26)
		end
		-- y uno en la boca de cada gruta
		for _, gr in ipairs(Caverna.GRUTAS) do
			farolColgante(pared_, polar(O, gr.grados + 4, gr.radio - gr.libre - 4, 0), S + 20)
		end
		pared_.Parent = modelo
	end
end

return Caverna
