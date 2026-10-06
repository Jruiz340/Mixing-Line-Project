--[[
	LA FAUNA DE LAS ZONAS TEMATICAS (07/10/2026), en el cliente: solo
	adorna, cada uno la ve en su maquina y no gasta servidor ni red. Todo
	de bloques, con el estilo de Dancing Line, y cada zona (Lobby.BIOMES)
	con los suyos:

	  Granja    vacas que pastan, caballos en el corral, un rebaño de ovejas
	            con su PERRO PASTOR dando vueltas, cerdos en el barro,
	            GALLINAS con sus pollitos detras y una pata con patitos en
	            el estanque.
	  Otoño     ardillas que corren y se paran, erizos, una OSA con sus dos
	            oseznos, jabalies, y un ZORRO QUE PERSIGUE A LOS CONEJOS.
	  Bambu     pandas sentados comiendo bambu (y una cria), grullas, carpas
	            koi nadando en el estanque, ciervos con manchas y tanukis.
	  Selva     monos que dan saltos, tucanes y loros volando en circulo,
	            ranas a saltitos, tortugas, capibaras junto a la cascada, un
	            jaguar al acecho y mariposas.
	  Oeste     una manada de caballos salvajes que a veces sale al galope,
	            vacas de cuernos largos, buitres en circulo, un COYOTE QUE
	            PERSIGUE AL CORRECAMINOS, serpientes, armadillos y RODADORAS
	            que cruzan con el viento.
	  Desierto  una CARAVANA de camellos en fila, escorpiones, lagartijas,
	            fenecs, SURICATAS que se ponen de pie a vigilar y buitres.
	  Sabana    jirafas que comen de las acacias, una ELEFANTA CON SU CRIA
	            que van a beber a la charca, una manada de cebras (y una
	            LEONA QUE LAS PERSIGUE: la manada sale corriendo), un leon
	            tumbado, ñus, avestruces y un rinoceronte.
	  Invierno  pingüinos en fila que se tiran de panza por el lago helado,
	            una OSA POLAR con sus crias, focas tumbadas, renos, y un
	            ZORRO ARTICO QUE PERSIGUE A LAS LIEBRES.

	Y el TIEMPO de cada zona alrededor de la camara: nieve en el invierno,
	hojas naranjas en otoño, petalos en el bambu, luciernagas en la selva y
	polvo en el oeste y el desierto.

	Solo se mueve lo que esta cerca de la camara (y lo de media distancia,
	un fotograma de cada tres); las piezas se mueven todas juntas con
	BulkMoveTo. Nadie atrapa a nadie: la presa siempre corre un poco mas.
]]

local RunService = game:GetService("RunService")

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))

local LobbyFauna = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end
local EYE = rgb(30, 28, 40)
local WHITE = rgb(250, 250, 250)

----------------------------------------------------------------------
-- Construir un animal: piezas con su papel (pata, ala, cabeza...)
----------------------------------------------------------------------

local function newBody(name)
	local m = Instance.new("Model")
	m.Name = "Fauna_" .. name
	local b = { model = m, rest = {}, legs = {}, wings = {}, head = {}, tail = {}, segs = {}, parts = {}, role = {}, index = {}, side = {} }
	function b.add(size, cf, color, role, shape, material, side)
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Size = size
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		if shape then
			p.Shape = shape
		end
		p.CFrame = cf
		p.Parent = m
		b.rest[p] = cf
		table.insert(b.parts, p)
		b.role[p] = role
		if role == "leg" then
			table.insert(b.legs, p)
			b.index[p] = #b.legs
		elseif role == "wing" then
			table.insert(b.wings, { p, side or 1 })
			b.side[p] = side or 1
		elseif role == "head" then
			table.insert(b.head, p)
		elseif role == "tail" then
			table.insert(b.tail, p)
		elseif role == "seg" then
			table.insert(b.segs, p)
			b.index[p] = #b.segs
		end
		return p
	end
	return b
end

--[[
	Un cuadrupedo generico. o: L (largo), W (ancho), H (alto del cuerpo),
	leg (largo de pata), color, belly, legColor, legW, head (Vector3),
	hcolor, neck = {largo, grados hacia arriba, grosor}, snout (Vector3),
	scolor, ears (Vector3), earColor, earTilt, tail (Vector3), tailColor,
	tailUp (grados), eye (escala de los ojos).
]]
local function quad(b, o)
	local legH = o.leg
	local by = legH + o.H / 2
	b.add(Vector3.new(o.W, o.H, o.L), CFrame.new(0, by, 0), o.color)
	if o.belly then
		b.add(Vector3.new(o.W * 0.92, o.H * 0.3, o.L * 0.8), CFrame.new(0, legH + o.H * 0.14, 0), o.belly)
	end
	local lw = o.legW or math.max(o.W * 0.24, 0.16)
	local lx, lz = o.W * 0.32, o.L * 0.35
	for _, p in ipairs({ { -lx, -lz }, { lx, -lz }, { -lx, lz }, { lx, lz } }) do
		b.add(Vector3.new(lw, legH, lw), CFrame.new(p[1], legH / 2, p[2]), o.legColor or o.color, "leg")
	end
	local front = Vector3.new(0, by + o.H * 0.25, -o.L / 2)
	local headAt
	if o.neck then
		local len, up = o.neck[1], math.rad(o.neck[2])
		local dir = Vector3.new(0, math.sin(up), -math.cos(up))
		local mid = front + dir * (len / 2)
		b.add(Vector3.new(o.neck[3], o.neck[3], len), CFrame.lookAt(mid, mid + dir), o.neckColor or o.color, "head")
		headAt = front + dir * len
	else
		headAt = front + Vector3.new(0, o.H * 0.1, -o.head.Z * 0.3)
	end
	local hc = o.hcolor or o.color
	local headCf = CFrame.new(headAt + Vector3.new(0, 0, -o.head.Z * 0.25))
	b.add(o.head, headCf, hc, "head")
	if o.snout then
		b.add(o.snout, headCf * CFrame.new(0, -o.head.Y * 0.18, -o.head.Z / 2 - o.snout.Z / 2 + 0.05), o.scolor or hc, "head")
	end
	local e = o.eye or 1
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.12, 0.14, 0.05) * e, headCf * CFrame.new(s * o.head.X * 0.3, o.head.Y * 0.18, -o.head.Z / 2 - 0.02), EYE, "head")
	end
	if o.ears then
		for _, s in ipairs({ -1, 1 }) do
			b.add(o.ears, headCf * CFrame.new(s * o.head.X * 0.36, o.head.Y / 2 + o.ears.Y / 2 - 0.05, o.head.Z * 0.12) * CFrame.Angles(0, 0, -s * (o.earTilt or 0.2)), o.earColor or hc, "head")
		end
	end
	if o.tail then
		b.add(o.tail, CFrame.new(0, by + o.H * 0.2, o.L / 2 + o.tail.Z / 2 - 0.1) * CFrame.Angles(math.rad(o.tailUp or 20), 0, 0), o.tailColor or o.color, "tail")
	end
	b.pivot = CFrame.new(front)
	b.headCf = headCf
	b.by = by
	b.o = o
	return b
end

--[[
	Un pajaro generico. o: body (Vector3), color, head (numero), hcolor,
	beak (Vector3), bcolor, leg (largo; 0 = sin patas, de los que vuelan),
	legColor, wing (Vector3: largo hacia fuera, alto, ancho), wingColor,
	tail (Vector3), tailColor, neck (largo), ball (cuerpo redondo).
]]
local function bird(b, o)
	local leg = o.leg or 0.5
	local by = leg + o.body.Y / 2
	b.add(o.body, CFrame.new(0, by, 0), o.color, nil, o.ball and Enum.PartType.Ball or nil)
	local neck = o.neck or 0
	if neck > 0 then
		b.add(Vector3.new(o.head * 0.45, neck, o.head * 0.45), CFrame.new(0, by + o.body.Y * 0.35 + neck / 2, -o.body.Z * 0.35), o.neckColor or o.color, "head")
	end
	local headCf = CFrame.new(0, by + o.body.Y * 0.4 + neck + o.head * 0.3, -o.body.Z * 0.42)
	b.add(Vector3.new(o.head, o.head, o.head), headCf, o.hcolor or o.color, "head", o.ballHead and Enum.PartType.Ball or nil)
	b.add(o.beak, headCf * CFrame.new(0, -o.head * 0.1, -o.head / 2 - o.beak.Z / 2), o.bcolor or rgb(255, 170, 50), "head")
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.1, 0.12, 0.05) * math.max(1, o.head * 1.6), headCf * CFrame.new(s * o.head * 0.3, o.head * 0.15, -o.head / 2 - 0.02), EYE, "head")
		b.add(o.wing, CFrame.new(s * (o.body.X / 2 + o.wing.X / 2 - 0.1), by + o.body.Y * 0.15, 0.05), o.wingColor or o.color, "wing", nil, nil, s)
		if leg > 0 then
			b.add(Vector3.new(0.12, leg, 0.12), CFrame.new(s * o.body.X * 0.22, leg / 2, 0.05), o.legColor or rgb(255, 170, 50), "leg")
		end
	end
	if o.tail then
		b.add(o.tail, CFrame.new(0, by + o.body.Y * 0.1, o.body.Z / 2 + o.tail.Z / 2 - 0.1) * CFrame.Angles(math.rad(20), 0, 0), o.tailColor or o.color, "tail")
	end
	b.pivot = CFrame.new(0, by + o.body.Y * 0.35, -o.body.Z * 0.35)
	b.by = by
	return b
end

----------------------------------------------------------------------
-- Las especies
----------------------------------------------------------------------

--[[
	Cada especie: build(b), speed (andando), run (corriendo; si puede),
	y como se mueve: hop (saltitos: alto, ritmo), graze (pasta bajando la
	cabeza), waddle (se balancea al andar), fly (vuela), swim (nada), roll.
]]
local S = {}

-- GRANJA
S.vaca = { speed = 3.5, graze = true, build = function(b)
	quad(b, { L = 4.2, W = 2, H = 2, leg = 1.6, color = rgb(250, 250, 248), belly = rgb(255, 214, 220), head = Vector3.new(1.4, 1.3, 1.5),
		snout = Vector3.new(1.2, 0.7, 0.5), scolor = rgb(255, 190, 196), ears = Vector3.new(0.6, 0.25, 0.3), earTilt = 1.2, tail = Vector3.new(0.18, 0.18, 1.6), tailUp = -40 })
	for _, p in ipairs({ { 0.6, 0.5, -0.8, 1.2 }, { -0.5, 0.3, 0.9, 1 }, { 0.4, -0.2, 1.4, 0.8 } }) do
		b.add(Vector3.new(0.05, p[4], p[4]), CFrame.new(1.02 * (p[1] > 0 and 1 or -1), b.by + p[2], p[3]), rgb(40, 38, 46))
	end
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.18, 0.5, 0.18), b.headCf * CFrame.new(s * 0.45, 0.85, 0.1) * CFrame.Angles(0, 0, -s * 0.5), rgb(240, 230, 210), "head")
	end
end }
S.caballo = { speed = 5, run = 16, graze = true, build = function(b)
	local c = rgb(150, 98, 60)
	quad(b, { L = 4, W = 1.5, H = 1.8, leg = 2.4, color = c, legColor = rgb(120, 78, 48), head = Vector3.new(0.9, 0.9, 1.6),
		neck = { 1.8, 50, 0.85 }, snout = Vector3.new(0.75, 0.6, 0.5), scolor = rgb(110, 72, 46), ears = Vector3.new(0.2, 0.45, 0.2), tail = Vector3.new(0.4, 0.4, 1.8), tailColor = rgb(60, 40, 30), tailUp = -35 })
	b.add(Vector3.new(0.3, 2, 0.5), CFrame.new(0, b.by + 1.6, -2.4) * CFrame.Angles(math.rad(40), 0, 0), rgb(60, 40, 30), "head")
end }
S.oveja = { speed = 3, run = 9, graze = true, build = function(b)
	quad(b, { L = 2.4, W = 1.8, H = 1.7, leg = 0.9, color = rgb(248, 246, 240), legColor = rgb(50, 46, 56), head = Vector3.new(0.8, 0.8, 0.9),
		hcolor = rgb(50, 46, 56), ears = Vector3.new(0.4, 0.18, 0.25), earTilt = 1.3, tail = Vector3.new(0.5, 0.5, 0.4) })
	for i = 1, 5 do
		b.add(Vector3.new(0.9, 0.9, 0.9), CFrame.new((i % 2 - 0.5) * 1.1, b.by + 0.75, (i - 3) * 0.5), WHITE, nil, Enum.PartType.Ball)
	end
end }
S.perro = { speed = 7, run = 15, build = function(b)
	quad(b, { L = 2, W = 0.9, H = 0.9, leg = 0.8, color = rgb(40, 38, 44), belly = WHITE, head = Vector3.new(0.8, 0.75, 0.8), snout = Vector3.new(0.45, 0.4, 0.5),
		scolor = WHITE, ears = Vector3.new(0.25, 0.4, 0.15), earTilt = 0.4, tail = Vector3.new(0.2, 0.2, 1), tailUp = 35 })
end }
S.cerdo = { speed = 2.6, graze = true, build = function(b)
	local pink = rgb(255, 170, 186)
	quad(b, { L = 2.4, W = 1.6, H = 1.4, leg = 0.55, color = pink, head = Vector3.new(1.1, 1, 0.8), snout = Vector3.new(0.6, 0.45, 0.25), scolor = rgb(255, 140, 160),
		ears = Vector3.new(0.35, 0.35, 0.12), earTilt = 0.8, tail = Vector3.new(0.15, 0.15, 0.5), tailUp = 60 })
	b.add(Vector3.new(0.7, 0.1, 0.9), CFrame.new(0.4, b.by + 0.7, 0.3), rgb(150, 110, 80))
end }
S.gallina = { speed = 3, hop = 0.12, hopRate = 12, build = function(b)
	bird(b, { body = Vector3.new(0.9, 0.9, 1.1), color = rgb(250, 250, 246), head = 0.55, beak = Vector3.new(0.18, 0.14, 0.3), leg = 0.45,
		wing = Vector3.new(0.15, 0.55, 0.8), tail = Vector3.new(0.5, 0.6, 0.3) })
	b.add(Vector3.new(0.12, 0.3, 0.35), b.head[1].CFrame * CFrame.new(0, 0.38, 0), rgb(240, 60, 60), "head")
end }
S.pollito = { speed = 3.2, hop = 0.3, hopRate = 10, build = function(b)
	bird(b, { body = Vector3.new(0.55, 0.55, 0.55), ball = true, color = rgb(255, 222, 80), head = 0.38, ballHead = true, beak = Vector3.new(0.12, 0.1, 0.16), leg = 0.18,
		wing = Vector3.new(0.08, 0.25, 0.3) })
end }
S.pato = { speed = 2.4, swim = true, build = function(b)
	bird(b, { body = Vector3.new(1, 0.7, 1.4), color = WHITE, head = 0.6, hcolor = rgb(60, 150, 90), beak = Vector3.new(0.3, 0.12, 0.4), leg = 0,
		wing = Vector3.new(0.12, 0.4, 0.9), tail = Vector3.new(0.4, 0.3, 0.3), neck = 0.25 })
end }
S.patito = { speed = 2.6, swim = true, build = function(b)
	bird(b, { body = Vector3.new(0.5, 0.4, 0.6), color = rgb(255, 222, 80), head = 0.35, beak = Vector3.new(0.18, 0.08, 0.2), leg = 0, wing = Vector3.new(0.06, 0.2, 0.35) })
end }

-- OTOÑO
S.ardilla = { speed = 9, hop = 0.5, hopRate = 9, build = function(b)
	local c = rgb(196, 110, 56)
	quad(b, { L = 0.9, W = 0.5, H = 0.5, leg = 0.25, color = c, belly = rgb(250, 230, 200), head = Vector3.new(0.45, 0.45, 0.45), ears = Vector3.new(0.12, 0.25, 0.08), eye = 0.7 })
	b.add(Vector3.new(0.45, 1.3, 0.35), CFrame.new(0, 0.95, 0.6) * CFrame.Angles(math.rad(-15), 0, 0), c, "tail")
end }
S.erizo = { speed = 1.6, build = function(b)
	quad(b, { L = 1, W = 0.8, H = 0.6, leg = 0.15, color = rgb(120, 90, 70), head = Vector3.new(0.4, 0.4, 0.5), hcolor = rgb(230, 200, 170), snout = Vector3.new(0.18, 0.18, 0.25), scolor = rgb(230, 200, 170), eye = 0.6 })
	for i = 1, 6 do
		b.add(Vector3.new(0.12, 0.45, 0.12), CFrame.new((i % 3 - 1) * 0.25, 0.75, (i // 3 - 0.5) * 0.4) * CFrame.Angles(math.rad(30), 0, (i % 3 - 1) * 0.5), rgb(80, 60, 50))
	end
end }
S.oso = { speed = 3, build = function(b)
	local c = rgb(110, 74, 50)
	quad(b, { L = 4, W = 2.4, H = 2.4, leg = 1.3, color = c, head = Vector3.new(1.6, 1.5, 1.4), snout = Vector3.new(0.8, 0.6, 0.6), scolor = rgb(190, 150, 110),
		ears = Vector3.new(0.5, 0.5, 0.3), earTilt = 0.1, tail = Vector3.new(0.4, 0.4, 0.3) })
end }
S.osezno = { speed = 3.6, build = function(b)
	quad(b, { L = 1.6, W = 1, H = 1, leg = 0.55, color = rgb(130, 90, 60), head = Vector3.new(0.85, 0.8, 0.75), snout = Vector3.new(0.4, 0.3, 0.3), scolor = rgb(200, 160, 120),
		ears = Vector3.new(0.3, 0.3, 0.2), earTilt = 0.1, eye = 0.9 })
end }
S.jabali = { speed = 4, run = 11, graze = true, build = function(b)
	quad(b, { L = 2.6, W = 1.2, H = 1.4, leg = 0.7, color = rgb(90, 70, 58), head = Vector3.new(0.9, 0.9, 1), snout = Vector3.new(0.5, 0.45, 0.4), scolor = rgb(70, 54, 46),
		ears = Vector3.new(0.25, 0.35, 0.15), tail = Vector3.new(0.12, 0.12, 0.5) })
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.1, 0.4, 0.1), b.headCf * CFrame.new(s * 0.3, -0.2, -0.8) * CFrame.Angles(0.4, 0, s * 0.3), WHITE, "head")
	end
	b.add(Vector3.new(0.2, 0.4, 2), CFrame.new(0, b.by + 0.8, 0), rgb(60, 46, 40))
end }
S.zorro = { speed = 6, run = 17, build = function(b)
	local o = rgb(240, 132, 60)
	quad(b, { L = 2.2, W = 0.9, H = 0.9, leg = 0.8, color = o, belly = WHITE, legColor = rgb(60, 44, 40), head = Vector3.new(0.9, 0.8, 0.8), snout = Vector3.new(0.45, 0.35, 0.6),
		scolor = WHITE, ears = Vector3.new(0.28, 0.5, 0.15), earTilt = 0.05, tail = Vector3.new(0.6, 0.6, 1.6), tailUp = 25 })
end }
S.conejo = { speed = 5, run = 19, hop = 1, hopRate = 7, build = function(b)
	local fur = rgb(214, 190, 160)
	quad(b, { L = 1.4, W = 0.9, H = 0.9, leg = 0.3, color = fur, head = Vector3.new(0.75, 0.7, 0.7), ears = Vector3.new(0.18, 0.9, 0.25), earTilt = 0.1, tail = Vector3.new(0.4, 0.4, 0.3), tailColor = WHITE })
end }

-- BAMBU
S.panda = { speed = 2.2, build = function(b)
	quad(b, { L = 3, W = 2, H = 2, leg = 1, color = WHITE, legColor = rgb(40, 38, 46), head = Vector3.new(1.4, 1.3, 1.2), snout = Vector3.new(0.6, 0.45, 0.35),
		ears = Vector3.new(0.45, 0.45, 0.2), earColor = rgb(40, 38, 46), earTilt = 0.1, eye = 1.6 })
	b.add(Vector3.new(2.06, 0.8, 1), CFrame.new(0, b.by + 0.2, -0.7), rgb(40, 38, 46))
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.38, 0.42, 0.06), b.headCf * CFrame.new(s * 0.38, 0.12, -0.6), rgb(40, 38, 46), "head")
	end
	b.add(Vector3.new(0.18, 1.6, 0.18), b.headCf * CFrame.new(0.5, -0.4, -0.8) * CFrame.Angles(0, 0, 0.9), rgb(120, 190, 90), "head")
end }
S.pandita = { speed = 2.8, build = function(b)
	quad(b, { L = 1.4, W = 1, H = 1, leg = 0.5, color = WHITE, legColor = rgb(40, 38, 46), head = Vector3.new(0.85, 0.8, 0.75), ears = Vector3.new(0.28, 0.28, 0.15), earColor = rgb(40, 38, 46), eye = 1.3 })
end }
S.grulla = { speed = 1.8, graze = true, build = function(b)
	bird(b, { body = Vector3.new(1, 1.1, 1.8), color = WHITE, head = 0.45, hcolor = rgb(40, 38, 46), beak = Vector3.new(0.12, 0.12, 0.8), bcolor = rgb(200, 180, 120), leg = 2.4,
		legColor = rgb(40, 38, 46), wing = Vector3.new(0.15, 0.7, 1.4), tail = Vector3.new(0.7, 0.5, 0.6), tailColor = rgb(40, 38, 46), neck = 1.6, neckColor = rgb(40, 38, 46) })
	b.add(Vector3.new(0.3, 0.12, 0.3), b.head[#b.head].CFrame * CFrame.new(0, 0.3, 0), rgb(230, 50, 50), "head")
end }
S.koi = { speed = 3, swim = true, build = function(b)
	local c = ({ rgb(255, 120, 40), WHITE, rgb(255, 200, 60) })[math.random(1, 3)]
	b.add(Vector3.new(0.7, 0.45, 1.6), CFrame.new(0, 0, 0), c, "seg")
	b.add(Vector3.new(0.5, 0.36, 0.8), CFrame.new(0, 0, 1), c, "seg")
	b.add(Vector3.new(0.05, 0.7, 0.6), CFrame.new(0, 0, 1.6), c, "seg")
	b.add(Vector3.new(0.4, 0.2, 0.5), CFrame.new(0.2, 0.18, -0.2), rgb(255, 60, 40))
end }
S.ciervo = { speed = 4, run = 14, graze = true, build = function(b)
	quad(b, { L = 3, W = 1.3, H = 1.3, leg = 1.7, color = rgb(196, 130, 80), belly = rgb(250, 236, 214), legColor = rgb(160, 104, 66), head = Vector3.new(0.75, 0.75, 1.1),
		neck = { 1.3, 55, 0.6 }, ears = Vector3.new(0.3, 0.45, 0.12), earTilt = 0.6, tail = Vector3.new(0.35, 0.45, 0.3), tailColor = WHITE })
	for i = 1, 6 do
		b.add(Vector3.new(0.05, 0.3, 0.3), CFrame.new(0.66 * (i % 2 == 0 and 1 or -1), b.by + 0.3, (i - 3.5) * 0.4), WHITE)
	end
end }
S.tanuki = { speed = 3.4, build = function(b)
	quad(b, { L = 1.6, W = 1, H = 1, leg = 0.45, color = rgb(150, 120, 90), head = Vector3.new(0.85, 0.75, 0.75), snout = Vector3.new(0.35, 0.3, 0.35), scolor = rgb(230, 210, 180),
		ears = Vector3.new(0.25, 0.25, 0.12), tail = Vector3.new(0.5, 0.5, 1), tailUp = -10 })
	b.add(Vector3.new(0.9, 0.22, 0.05), b.headCf * CFrame.new(0, 0.1, -0.39), rgb(50, 44, 40), "head")
end }

-- SELVA
S.mono = { speed = 4, leap = true, build = function(b)
	local c = rgb(140, 92, 60)
	quad(b, { L = 1.1, W = 0.9, H = 1.2, leg = 0.7, color = c, head = Vector3.new(0.8, 0.8, 0.7), snout = Vector3.new(0.5, 0.4, 0.2), scolor = rgb(240, 210, 170),
		ears = Vector3.new(0.3, 0.3, 0.1), earTilt = 1.4, earColor = rgb(240, 210, 170) })
	b.add(Vector3.new(0.18, 0.18, 1.6), CFrame.new(0, 1.6, 0.9) * CFrame.Angles(math.rad(-60), 0, 0), c, "tail")
end }
S.tucan = { speed = 9, fly = true, build = function(b)
	bird(b, { body = Vector3.new(0.7, 0.7, 1.2), color = rgb(30, 30, 36), head = 0.55, beak = Vector3.new(0.3, 0.35, 0.9), bcolor = rgb(255, 150, 30), leg = 0,
		wing = Vector3.new(1.2, 0.1, 0.7), tail = Vector3.new(0.4, 0.15, 0.6) })
	b.add(Vector3.new(0.5, 0.35, 0.1), b.head[1].CFrame * CFrame.new(0, -0.15, -0.26), rgb(255, 230, 80), "head")
end }
S.loro = { speed = 10, fly = true, build = function(b)
	local c = ({ rgb(230, 50, 50), rgb(40, 180, 90), rgb(50, 130, 230) })[math.random(1, 3)]
	bird(b, { body = Vector3.new(0.6, 0.6, 1.1), color = c, head = 0.5, beak = Vector3.new(0.25, 0.25, 0.25), bcolor = rgb(240, 230, 200), leg = 0,
		wing = Vector3.new(1.1, 0.1, 0.6), wingColor = rgb(255, 210, 50), tail = Vector3.new(0.25, 0.1, 1), tailColor = rgb(50, 130, 230) })
end }
S.rana = { speed = 3, hop = 1.2, hopRate = 5, build = function(b)
	quad(b, { L = 0.8, W = 0.8, H = 0.45, leg = 0.15, color = rgb(90, 200, 90), belly = rgb(220, 240, 150), head = Vector3.new(0.7, 0.4, 0.4), eye = 1.3 })
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.25, 0.25, 0.25), b.headCf * CFrame.new(s * 0.22, 0.25, 0), rgb(90, 200, 90), "head", Enum.PartType.Ball)
	end
end }
S.tortuga = { speed = 0.9, build = function(b)
	quad(b, { L = 1.4, W = 1.1, H = 0.35, leg = 0.25, color = rgb(120, 170, 90), head = Vector3.new(0.4, 0.35, 0.5), eye = 0.6 })
	b.add(Vector3.new(1.3, 0.6, 1.5), CFrame.new(0, 0.7, 0.05), rgb(110, 84, 50), nil, Enum.PartType.Ball)
end }
S.capibara = { speed = 2, graze = true, build = function(b)
	quad(b, { L = 2.2, W = 1.3, H = 1.2, leg = 0.5, color = rgb(160, 110, 70), head = Vector3.new(0.9, 0.85, 1.1), snout = Vector3.new(0.7, 0.55, 0.3), scolor = rgb(120, 84, 56),
		ears = Vector3.new(0.2, 0.2, 0.1) })
end }
S.jaguar = { speed = 4, run = 16, build = function(b)
	quad(b, { L = 2.8, W = 1.1, H = 1.1, leg = 1, color = rgb(240, 190, 80), belly = rgb(250, 236, 200), head = Vector3.new(1, 0.9, 0.9), snout = Vector3.new(0.5, 0.35, 0.3),
		scolor = rgb(250, 236, 200), ears = Vector3.new(0.25, 0.25, 0.1), tail = Vector3.new(0.25, 0.25, 2), tailUp = -10 })
	for i = 1, 8 do
		b.add(Vector3.new(0.05, 0.25, 0.25), CFrame.new(0.57 * (i % 2 == 0 and 1 or -1), b.by + (i % 3) * 0.2, (i - 4.5) * 0.3), rgb(60, 44, 40))
	end
end }
S.mariposa = { speed = 3, fly = true, small = true, build = function(b)
	local c = ({ rgb(255, 120, 200), rgb(120, 200, 255), rgb(255, 210, 60), rgb(180, 120, 255) })[math.random(1, 4)]
	b.add(Vector3.new(0.08, 0.08, 0.4), CFrame.new(), rgb(40, 38, 46))
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.5, 0.04, 0.45), CFrame.new(s * 0.27, 0, 0), c, "wing", nil, nil, s)
	end
end }

-- OESTE
S.mustang = { speed = 5, run = 18, graze = true, build = function(b)
	S.caballo.build(b)
	for _, p in ipairs(b.parts) do
		if p.Color == rgb(150, 98, 60) then
			p.Color = rgb(196, 150, 100)
		end
	end
end }
S.longhorn = { speed = 3, graze = true, build = function(b)
	quad(b, { L = 4.2, W = 2, H = 2, leg = 1.6, color = rgb(200, 120, 70), belly = rgb(240, 220, 200), head = Vector3.new(1.3, 1.2, 1.5), snout = Vector3.new(1.1, 0.6, 0.4),
		scolor = rgb(230, 200, 170), ears = Vector3.new(0.5, 0.25, 0.3), earTilt = 1.2, tail = Vector3.new(0.18, 0.18, 1.6), tailUp = -40 })
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(1.8, 0.2, 0.2), b.headCf * CFrame.new(s * 1.3, 0.6, 0) * CFrame.Angles(0, 0, s * 0.3), rgb(240, 230, 210), "head")
	end
end }
S.buitre = { speed = 12, fly = true, build = function(b)
	bird(b, { body = Vector3.new(1, 0.8, 1.8), color = rgb(60, 50, 50), head = 0.5, hcolor = rgb(230, 160, 150), beak = Vector3.new(0.2, 0.25, 0.4), bcolor = rgb(240, 230, 200), leg = 0,
		wing = Vector3.new(3, 0.12, 1.2), tail = Vector3.new(0.9, 0.12, 0.8) })
	b.add(Vector3.new(0.8, 0.3, 0.5), CFrame.new(0, b.by + 0.45, -0.7), WHITE)
end }
S.coyote = { speed = 5, run = 17, build = function(b)
	quad(b, { L = 2.3, W = 0.9, H = 0.9, leg = 0.9, color = rgb(170, 140, 110), belly = rgb(230, 214, 190), head = Vector3.new(0.85, 0.8, 0.8), snout = Vector3.new(0.4, 0.35, 0.6),
		ears = Vector3.new(0.28, 0.5, 0.15), earTilt = 0.05, tail = Vector3.new(0.45, 0.45, 1.4), tailUp = -30 })
end }
S.correcaminos = { speed = 6, run = 20, build = function(b)
	bird(b, { body = Vector3.new(0.6, 0.6, 1.3), color = rgb(100, 90, 140), head = 0.5, beak = Vector3.new(0.12, 0.12, 0.6), bcolor = rgb(240, 170, 60), leg = 0.9,
		wing = Vector3.new(0.1, 0.4, 0.8), tail = Vector3.new(0.25, 0.25, 1.4), neck = 0.4 })
	b.add(Vector3.new(0.12, 0.6, 0.4), b.head[#b.head].CFrame * CFrame.new(0, 0.4, 0.15) * CFrame.Angles(-0.5, 0, 0), rgb(70, 60, 120), "head")
end }
S.serpiente = { speed = 2.2, snake = true, build = function(b)
	for i = 0, 6 do
		b.add(Vector3.new(0.45 - i * 0.03, 0.35, 0.8), CFrame.new(0, 0.18, i * 0.7), i % 2 == 0 and rgb(130, 160, 70) or rgb(200, 180, 90), "seg")
	end
	b.add(Vector3.new(0.6, 0.4, 0.6), CFrame.new(0, 0.2, -0.6), rgb(130, 160, 70))
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.08, 0.08, 0.05), CFrame.new(s * 0.2, 0.35, -0.9), EYE)
	end
end }
S.armadillo = { speed = 2.2, build = function(b)
	quad(b, { L = 1.3, W = 0.8, H = 0.6, leg = 0.25, color = rgb(170, 150, 130), head = Vector3.new(0.4, 0.4, 0.6), snout = Vector3.new(0.18, 0.18, 0.4), ears = Vector3.new(0.15, 0.25, 0.08), tail = Vector3.new(0.15, 0.15, 0.8) })
	for i = -1, 1 do
		b.add(Vector3.new(0.9, 0.2, 0.25), CFrame.new(0, 0.85, i * 0.35), rgb(140, 120, 104))
	end
end }
S.rodadora = { speed = 7, roll = true, build = function(b)
	for i = 0, 5 do
		b.add(Vector3.new(0.12, 0.12, 2.4), CFrame.Angles(i * 0.55, i * 1.1, i * 0.3), rgb(190, 160, 110), "seg")
	end
	b.add(Vector3.new(1.6, 1.6, 1.6), CFrame.new(), rgb(170, 140, 90), nil, Enum.PartType.Ball).Transparency = 0.6
end }

-- DESIERTO
S.camello = { speed = 2.8, build = function(b)
	quad(b, { L = 3.4, W = 1.4, H = 1.6, leg = 2.6, color = rgb(214, 170, 110), head = Vector3.new(0.7, 0.7, 1.3), neck = { 2, 35, 0.7 }, snout = Vector3.new(0.6, 0.45, 0.4),
		ears = Vector3.new(0.15, 0.25, 0.1), tail = Vector3.new(0.15, 0.15, 1), tailUp = -50 })
	b.add(Vector3.new(1.2, 1.2, 1.4), CFrame.new(0, b.by + 1, 0.2), rgb(214, 170, 110), nil, Enum.PartType.Ball)
	b.add(Vector3.new(1.5, 0.3, 1.8), CFrame.new(0, b.by + 0.85, 0.2), rgb(200, 60, 60), nil, nil, Enum.Material.Fabric)
end }
S.escorpion = { speed = 2, build = function(b)
	local c = rgb(60, 40, 40)
	quad(b, { L = 0.9, W = 0.6, H = 0.25, leg = 0.12, color = c, head = Vector3.new(0.4, 0.2, 0.3), eye = 0.5 })
	for i = 0, 3 do
		b.add(Vector3.new(0.16, 0.16, 0.4), CFrame.new(0, 0.35 + i * 0.25, 0.5 + i * 0.1 - math.max(0, i - 2) * 0.3) * CFrame.Angles(math.rad(-30 - i * 25), 0, 0), c, "tail")
	end
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.25, 0.12, 0.35), CFrame.new(s * 0.35, 0.2, -0.75), c, "head")
	end
end }
S.lagartija = { speed = 8, build = function(b)
	quad(b, { L = 0.9, W = 0.35, H = 0.2, leg = 0.12, color = rgb(120, 170, 110), head = Vector3.new(0.3, 0.2, 0.35), eye = 0.5, tail = Vector3.new(0.12, 0.1, 1) })
end }
S.fenec = { speed = 5, run = 14, build = function(b)
	quad(b, { L = 1.2, W = 0.6, H = 0.6, leg = 0.5, color = rgb(240, 214, 160), belly = WHITE, head = Vector3.new(0.6, 0.55, 0.55), snout = Vector3.new(0.25, 0.22, 0.35),
		ears = Vector3.new(0.35, 0.8, 0.12), earTilt = 0.35, earColor = rgb(240, 214, 160), tail = Vector3.new(0.35, 0.35, 0.9) })
end }
S.suricata = { speed = 5, stand = true, build = function(b)
	quad(b, { L = 1, W = 0.45, H = 0.45, leg = 0.3, color = rgb(214, 180, 130), head = Vector3.new(0.4, 0.4, 0.45), snout = Vector3.new(0.2, 0.2, 0.25),
		scolor = rgb(80, 60, 50), tail = Vector3.new(0.12, 0.12, 0.8), tailUp = -20 })
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.12, 0.12, 0.05), b.headCf * CFrame.new(s * 0.12, 0.08, -0.23), rgb(60, 44, 40), "head")
	end
end }

-- SABANA
S.jirafa = { speed = 2.6, graze = true, build = function(b)
	quad(b, { L = 3, W = 1.4, H = 1.6, leg = 3.6, color = rgb(240, 196, 100), head = Vector3.new(0.7, 0.7, 1.2), neck = { 5, 70, 0.6 }, ears = Vector3.new(0.15, 0.25, 0.1),
		tail = Vector3.new(0.15, 0.15, 1.5), tailUp = -50 })
	for i = 1, 10 do
		b.add(Vector3.new(0.05, 0.45, 0.45), CFrame.new(0.71 * (i % 2 == 0 and 1 or -1), b.by + (i % 3 - 1) * 0.4, (i - 5.5) * 0.28), rgb(170, 110, 60))
	end
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.12, 0.4, 0.12), b.headCf * CFrame.new(s * 0.18, 0.5, 0.2), rgb(170, 110, 60), "head")
	end
end }
S.elefante = { speed = 2.4, graze = true, build = function(b)
	local c = rgb(160, 160, 170)
	quad(b, { L = 5, W = 3, H = 3, leg = 2.2, color = c, legW = 0.9, head = Vector3.new(2, 2, 1.6), ears = Vector3.new(1.6, 1.8, 0.2), earTilt = 1.2, tail = Vector3.new(0.2, 0.2, 1.2), tailUp = -60 })
	for i = 0, 3 do
		b.add(Vector3.new(0.55 - i * 0.07, 0.8, 0.55 - i * 0.07), b.headCf * CFrame.new(0, -0.9 - i * 0.7, -0.9 - i * 0.12), c, "head")
	end
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.18, 0.18, 1.1), b.headCf * CFrame.new(s * 0.55, -0.7, -1) * CFrame.Angles(0.4, 0, 0), WHITE, "head")
	end
end }
S.elefantito = { speed = 2.8, build = function(b)
	local c = rgb(176, 176, 186)
	quad(b, { L = 2.4, W = 1.5, H = 1.5, leg = 1.1, color = c, legW = 0.45, head = Vector3.new(1.1, 1.1, 0.9), ears = Vector3.new(0.8, 0.9, 0.12), earTilt = 1.2 })
	for i = 0, 2 do
		b.add(Vector3.new(0.3, 0.45, 0.3), b.headCf * CFrame.new(0, -0.5 - i * 0.4, -0.5), c, "head")
	end
end }
S.cebra = { speed = 4, run = 18, graze = true, build = function(b)
	quad(b, { L = 3.4, W = 1.3, H = 1.5, leg = 2, color = WHITE, legColor = rgb(240, 240, 240), head = Vector3.new(0.8, 0.8, 1.4), neck = { 1.4, 50, 0.7 }, snout = Vector3.new(0.65, 0.5, 0.4),
		scolor = rgb(40, 38, 46), ears = Vector3.new(0.2, 0.45, 0.15), tail = Vector3.new(0.2, 0.2, 1.3), tailUp = -40 })
	for i = 1, 7 do
		b.add(Vector3.new(1.34, 1.54, 0.18), CFrame.new(0, b.by, (i - 4) * 0.45), rgb(40, 38, 46))
	end
	b.add(Vector3.new(0.2, 1.4, 0.4), CFrame.new(0, b.by + 1.4, -2) * CFrame.Angles(math.rad(40), 0, 0), rgb(40, 38, 46), "head")
end }
S.leona = { speed = 4, run = 16, build = function(b)
	quad(b, { L = 3, W = 1.2, H = 1.2, leg = 1.2, color = rgb(222, 176, 110), head = Vector3.new(1, 0.95, 1), snout = Vector3.new(0.5, 0.4, 0.3), scolor = rgb(240, 214, 170),
		ears = Vector3.new(0.25, 0.25, 0.1), tail = Vector3.new(0.2, 0.2, 2), tailUp = -20 })
end }
S.leon = { speed = 3, lie = true, build = function(b)
	quad(b, { L = 3.2, W = 1.4, H = 1.4, leg = 1.3, color = rgb(222, 176, 110), head = Vector3.new(1.1, 1, 1.1), snout = Vector3.new(0.55, 0.45, 0.3), scolor = rgb(240, 214, 170),
		ears = Vector3.new(0.25, 0.25, 0.1), tail = Vector3.new(0.2, 0.2, 2), tailUp = -20 })
	b.add(Vector3.new(2.1, 2.1, 1), b.headCf * CFrame.new(0, 0, 0.45), rgb(150, 90, 50), "head")
end }
S.nu = { speed = 4, run = 15, graze = true, build = function(b)
	quad(b, { L = 3.2, W = 1.3, H = 1.6, leg = 1.6, color = rgb(110, 100, 100), head = Vector3.new(0.8, 0.9, 1.4), snout = Vector3.new(0.7, 0.5, 0.4), ears = Vector3.new(0.35, 0.15, 0.15), earTilt = 1.2,
		tail = Vector3.new(0.2, 0.2, 1.3), tailUp = -40 })
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.7, 0.18, 0.18), b.headCf * CFrame.new(s * 0.55, 0.55, 0.2) * CFrame.Angles(0, 0, s * 0.5), rgb(60, 56, 56), "head")
	end
end }
S.avestruz = { speed = 4, run = 18, build = function(b)
	bird(b, { body = Vector3.new(1.6, 1.4, 2), color = rgb(40, 38, 46), head = 0.5, hcolor = rgb(230, 200, 190), beak = Vector3.new(0.25, 0.15, 0.4), bcolor = rgb(240, 200, 150),
		leg = 2.8, legColor = rgb(240, 200, 180), wing = Vector3.new(0.2, 0.8, 1.2), wingColor = WHITE, tail = Vector3.new(1, 0.6, 0.5), tailColor = WHITE, neck = 2.2, neckColor = rgb(230, 200, 190) })
end }
S.rinoceronte = { speed = 2.4, graze = true, build = function(b)
	local c = rgb(150, 146, 150)
	quad(b, { L = 4.4, W = 2.4, H = 2.2, leg = 1.3, color = c, legW = 0.7, head = Vector3.new(1.4, 1.3, 1.9), ears = Vector3.new(0.3, 0.45, 0.2), tail = Vector3.new(0.18, 0.18, 0.8), tailUp = -50 })
	b.add(Vector3.new(0.4, 1, 0.4), b.headCf * CFrame.new(0, 0.6, -0.8) * CFrame.Angles(-0.3, 0, 0), rgb(220, 214, 200), "head")
end }

-- INVIERNO
S.pinguino = { speed = 2, waddle = true, build = function(b)
	b.add(Vector3.new(1, 1.6, 0.9), CFrame.new(0, 1, 0), rgb(36, 36, 46))
	b.add(Vector3.new(0.8, 1.2, 0.1), CFrame.new(0, 0.9, -0.46), WHITE)
	local headCf = CFrame.new(0, 2.05, -0.05)
	b.add(Vector3.new(0.75, 0.6, 0.7), headCf, rgb(36, 36, 46), "head")
	b.add(Vector3.new(0.25, 0.15, 0.35), headCf * CFrame.new(0, -0.05, -0.5), rgb(255, 170, 50), "head")
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.1, 0.12, 0.05), headCf * CFrame.new(s * 0.2, 0.1, -0.36), WHITE, "head")
		b.add(Vector3.new(0.12, 1, 0.5), CFrame.new(s * 0.56, 1.1, 0), rgb(36, 36, 46), "wing", nil, nil, s)
		b.add(Vector3.new(0.3, 0.15, 0.45), CFrame.new(s * 0.22, 0.1, -0.1), rgb(255, 170, 50), "leg")
	end
	b.pivot = CFrame.new(0, 1.8, 0)
end }
S.osopolar = { speed = 3, build = function(b)
	quad(b, { L = 4.4, W = 2.4, H = 2.4, leg = 1.4, color = rgb(246, 246, 240), head = Vector3.new(1.4, 1.3, 1.6), snout = Vector3.new(0.7, 0.55, 0.6), ears = Vector3.new(0.4, 0.35, 0.2), earTilt = 0.1, tail = Vector3.new(0.4, 0.4, 0.3) })
	b.add(Vector3.new(0.25, 0.2, 0.1), b.headCf * CFrame.new(0, 0, -1.12), EYE, "head")
end }
S.oseznopolar = { speed = 3.6, build = function(b)
	quad(b, { L = 1.7, W = 1.1, H = 1.1, leg = 0.6, color = rgb(250, 250, 246), head = Vector3.new(0.85, 0.8, 0.8), snout = Vector3.new(0.35, 0.3, 0.3), ears = Vector3.new(0.25, 0.25, 0.15), earTilt = 0.1 })
end }
S.foca = { speed = 1.2, lie = true, build = function(b)
	b.add(Vector3.new(1.4, 1.1, 2.6), CFrame.new(0, 0.55, 0), rgb(140, 150, 166), nil, Enum.PartType.Ball)
	local headCf = CFrame.new(0, 1.15, -1.2)
	b.add(Vector3.new(0.9, 0.85, 0.9), headCf, rgb(150, 160, 176), "head", Enum.PartType.Ball)
	b.add(Vector3.new(0.4, 0.3, 0.2), headCf * CFrame.new(0, -0.1, -0.45), rgb(200, 206, 216), "head")
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.1, 0.12, 0.05), headCf * CFrame.new(s * 0.2, 0.15, -0.44), EYE, "head")
		b.add(Vector3.new(0.6, 0.12, 0.4), CFrame.new(s * 0.75, 0.25, -0.5), rgb(120, 130, 146), "wing", nil, nil, s)
	end
	b.add(Vector3.new(1, 0.15, 0.5), CFrame.new(0, 0.2, 1.4), rgb(120, 130, 146), "tail")
	b.pivot = CFrame.new(0, 1, -0.8)
end }
S.reno = { speed = 3.5, run = 13, graze = true, build = function(b)
	quad(b, { L = 3, W = 1.4, H = 1.4, leg = 1.6, color = rgb(150, 110, 80), belly = rgb(240, 230, 214), head = Vector3.new(0.8, 0.8, 1.1), neck = { 1.1, 50, 0.7 }, neckColor = rgb(240, 230, 214),
		ears = Vector3.new(0.3, 0.3, 0.12), earTilt = 0.8, tail = Vector3.new(0.3, 0.3, 0.3), tailColor = WHITE })
	for _, s in ipairs({ -1, 1 }) do
		local antler = b.add(Vector3.new(0.12, 1.3, 0.12), b.headCf * CFrame.new(s * 0.3, 1, 0.1) * CFrame.Angles(0, 0, -s * 0.4), rgb(236, 220, 190), "head")
		b.add(Vector3.new(0.1, 0.6, 0.1), antler.CFrame * CFrame.new(0, 0.2, 0) * CFrame.Angles(0.9, 0, 0) * CFrame.new(0, 0.3, 0), rgb(236, 220, 190), "head")
	end
end }
S.zorroartico = { speed = 6, run = 17, build = function(b)
	quad(b, { L = 2, W = 0.9, H = 0.9, leg = 0.7, color = rgb(246, 248, 252), head = Vector3.new(0.85, 0.75, 0.75), snout = Vector3.new(0.4, 0.32, 0.5), ears = Vector3.new(0.25, 0.4, 0.12),
		earTilt = 0.05, tail = Vector3.new(0.65, 0.65, 1.5), tailUp = 20 })
end }
S.liebre = { speed = 5, run = 19, hop = 1, hopRate = 7, build = function(b)
	quad(b, { L = 1.5, W = 0.9, H = 0.95, leg = 0.35, color = rgb(250, 252, 255), head = Vector3.new(0.75, 0.7, 0.7), ears = Vector3.new(0.18, 1, 0.25), earTilt = 0.15, earColor = rgb(250, 252, 255) })
end }

LobbyFauna.SPECIES = S

--[[
	QUIEN VIVE DONDE. Cada linea: especie, cuantos, zona, y como se porta:
	  home     un sitio de Lobby.LANDMARKS al que no se alejan (range)
	  family   { especie de las crias, cuantas }: las crias siguen a la madre
	  herd     van en manada (los de la misma linea)
	  caravan  en fila, cada uno detras del anterior
	  chase    { presa }: de vez en cuando la persigue (la presa huye)
	  circle   { landmark o nil, radio, alto }: vuela o nada en circulo
	  shepherd el perro da vueltas alrededor del rebaño de ovejas
	  drink    { landmark }: va a beber de vez en cuando
	  eat      "acacia": va a comer de las acacias
]]
LobbyFauna.POPULATION = {
	-- Granja
	{ "vaca", 4, "granja" },
	{ "caballo", 3, "granja", home = "corral", range = 12, inside = true },
	{ "oveja", 7, "granja", herd = true },
	{ "perro", 1, "granja", shepherd = "oveja" },
	{ "cerdo", 3, "granja", home = "mud", range = 6, inside = true },
	{ "gallina", 2, "granja", family = { "pollito", 3 } },
	{ "pato", 1, "granja", circle = { "farmPond", 5, 0 }, family = { "patito", 3 } },
	-- Otoño
	{ "ardilla", 4, "otono" },
	{ "erizo", 2, "otono" },
	{ "oso", 1, "otono", family = { "osezno", 2 }, drink = "stream" },
	{ "jabali", 2, "otono" },
	{ "conejo", 3, "otono" },
	{ "zorro", 1, "otono", chase = "conejo" },
	-- Bambu
	{ "panda", 2, "bambu", sit = true },
	{ "pandita", 1, "bambu" },
	{ "grulla", 3, "bambu", home = "koi", range = 11, inside = true },
	{ "koi", 7, "bambu", circle = { "koi", 8, -0.05 } },
	{ "ciervo", 3, "bambu", herd = true },
	{ "tanuki", 2, "bambu" },
	-- Selva
	{ "mono", 4, "selva", home = "temple", range = 36 },
	{ "tucan", 3, "selva", circle = { nil, 38, 26 } },
	{ "loro", 4, "selva", circle = { nil, 30, 20 } },
	{ "rana", 5, "selva", home = "falls", range = 22 },
	{ "tortuga", 2, "selva" },
	{ "capibara", 3, "selva", home = "falls", range = 18 },
	{ "jaguar", 1, "selva" },
	{ "mariposa", 8, "selva", circle = { nil, 14, 3 } },
	-- Oeste
	{ "mustang", 5, "oeste", herd = true, gallop = true },
	{ "longhorn", 3, "oeste" },
	{ "buitre", 3, "oeste", circle = { nil, 34, 34 } },
	{ "correcaminos", 1, "oeste" },
	{ "coyote", 1, "oeste", chase = "correcaminos" },
	{ "serpiente", 2, "oeste" },
	{ "armadillo", 2, "oeste" },
	{ "rodadora", 4, "oeste" },
	-- Desierto
	{ "camello", 4, "desierto", caravan = true, drink = "oasis" },
	{ "escorpion", 3, "desierto" },
	{ "lagartija", 4, "desierto" },
	{ "fenec", 2, "desierto" },
	{ "suricata", 5, "desierto", home = "pyramid", range = 45 },
	{ "buitre", 2, "desierto", circle = { "pyramid", 28, 40 } },
	-- Sabana
	{ "jirafa", 3, "sabana", eat = "acacia" },
	{ "elefante", 1, "sabana", family = { "elefantito", 1 }, drink = "waterhole" },
	{ "elefante", 1, "sabana", drink = "waterhole" },
	{ "cebra", 6, "sabana", herd = true },
	{ "leona", 1, "sabana", chase = "cebra" },
	{ "leon", 1, "sabana", home = "bigRock", range = 22 },
	{ "nu", 4, "sabana", herd = true },
	{ "avestruz", 2, "sabana" },
	{ "rinoceronte", 1, "sabana", drink = "waterhole" },
	-- Invierno
	{ "pinguino", 7, "invierno", caravan = true, home = "frozenLake", range = 26 },
	{ "osopolar", 1, "invierno", family = { "oseznopolar", 2 } },
	{ "foca", 3, "invierno", home = "frozenLake", range = 16 },
	{ "reno", 4, "invierno", herd = true },
	{ "liebre", 2, "invierno" },
	{ "zorroartico", 1, "invierno", chase = "liebre" },
	{ "mariposa", 5, "bambu", circle = { nil, 12, 3 } },
	{ "mariposa", 5, "granja", circle = { nil, 12, 3 } },
}

-- Lo que no se pisa (el granero, la piramide...): landmark -> radio.
local OBSTACLES = {
	barn = 16, corral = 20, camp = 7, zen = 15, koi = 15, temple = 20, falls = 9, saloon = 15, tower = 5, wagon = 6,
	pyramid = 23, oasis = 13, waterhole = 16, bigRock = 13, igloo = 9, farmPond = 9, mud = 8,
}

----------------------------------------------------------------------
-- Arrancar
----------------------------------------------------------------------

local function yawTo(dir)
	return math.atan2(-dir.X, -dir.Z)
end

local function flat(v)
	return Vector3.new(v.X, 0, v.Z)
end

--[[
	Arma la fauna en `folder` y devuelve self con self.step(now, dt, eye,
	all): piensa y coloca a los animales (todos si `all`; si no, los
	cercanos a `eye`) y devuelve las piezas y sus CFrames, sin moverlas
	(eso lo hace start con BulkMoveTo). Las pruebas lo usan sin Roblox.
]]
function LobbyFauna.create(folder)
	local self = {}
	local rng = Random.new(77)
	local groundY = (Lobby.GRASS_TOP or -0.25) + 0.12

	local obstacles = {}
	for name, r in pairs(OBSTACLES) do
		table.insert(obstacles, { name = name, at = Lobby.landmark(name), r = r })
	end

	-- Si un animal puede estar en p (en su zona, sin pisar nada).
	local function okSpot(a, p)
		local b = Lobby.biomeAt(p)
		if not b or b.id ~= a.biome then
			return false
		end
		for _, o in ipairs(obstacles) do
			-- (Su propio sitio solo se pisa si vive dentro: corral, barro...)
			if not (o.name == a.homeName and a.line and a.line.inside) then
				local d = flat(p - o.at)
				if d.Magnitude < o.r then
					return false
				end
			end
		end
		return true
	end
	local function clearWay(a, from, to)
		for k = 1, 5 do
			if not okSpot(a, from:Lerp(to, k / 5)) then
				return false
			end
		end
		return true
	end

	local animals = {}
	local byKind = {}

	local function spawn(kind, biome, line)
		local def = S[kind]
		local b = newBody(kind)
		def.build(b)
		b.model.WorldPivot = CFrame.new()
		b.model.Parent = folder
		local a = {
			kind = kind, def = def, body = b, biome = biome, line = line,
			yaw = rng:NextNumber(0, math.pi * 2), state = "idle", until_ = os.clock() + rng:NextNumber(0, 4),
			graze = 0, speedNow = 0, phase = rng:NextNumber(0, 10),
		}
		if line and line.home then
			a.homeName = line.home
			a.home = Lobby.landmark(line.home)
			a.range = line.range or 15
		end
		-- Donde empieza.
		for _ = 1, 40 do
			local p
			if a.home then
				local ang, r = rng:NextNumber(0, math.pi * 2), rng:NextNumber(0, a.range)
				p = a.home + Vector3.new(math.cos(ang) * r, 0, math.sin(ang) * r)
			else
				p = Lobby.biomeSpot(biome, rng, 12)
			end
			if a.homeName and line.inside or okSpot(a, p) then
				a.pos = Vector3.new(p.X, groundY, p.Z)
				break
			end
		end
		a.pos = a.pos or Lobby.biomeSpot(biome, rng, 12)
		table.insert(animals, a)
		byKind[kind] = byKind[kind] or {}
		table.insert(byKind[kind], a)
		return a
	end

	-- Poblar.
	local herds = {}
	for _, line in ipairs(LobbyFauna.POPULATION) do
		local kind, count, biome = line[1], line[2], line[3]
		local group = {}
		for i = 1, count do
			local a = spawn(kind, biome, line)
			table.insert(group, a)
			if line.family then
				for j = 1, line.family[2] do
					local baby = spawn(line.family[1], biome, nil)
					baby.mode = "follow"
					baby.leader = a
					baby.offset = Vector3.new(rng:NextNumber(-2.5, 2.5), 0, rng:NextNumber(3, 5) + j * 1.5)
					baby.pos = a.pos + baby.offset
				end
			end
			if line.circle then
				a.mode = "circle"
				local c = line.circle
				a.center = c[1] and Lobby.landmark(c[1]) or Lobby.biomeSpot(biome, rng, c[2] + 6)
				a.radius = c[2] * rng:NextNumber(0.6, 1)
				a.height = c[3] + (c[3] > 3 and rng:NextNumber(-4, 6) or 0)
				a.angle = rng:NextNumber(0, math.pi * 2)
				a.dir = rng:NextNumber() < 0.5 and 1 or -1
			elseif line.caravan and i > 1 then
				a.mode = "follow"
				a.leader = group[i - 1]
				a.offset = Vector3.new(0, 0, kind == "pinguino" and 2 or 6)
			elseif line.chase then
				a.mode = "hunter"
				a.prey = line.chase
				a.nextHunt = os.clock() + rng:NextNumber(10, 25)
			elseif line.shepherd then
				a.mode = "shepherd"
				a.flock = line.shepherd
				a.angle = 0
			end
			if S[kind].roll then
				a.mode = "roll"
			end
			if line.sit then
				a.sits = true
			end
			if line.drink then
				a.drink = Lobby.landmark(line.drink)
				a.drinkR = OBSTACLES[line.drink] or 12
			end
			if line.eat == "acacia" then
				a.acacias = Lobby.acaciaSpots()
			end
		end
		if line.herd then
			local h = { members = group, center = group[1].pos, biome = biome, until_ = 0, gallop = line.gallop }
			for _, m in ipairs(group) do
				m.mode = "herd"
				m.herd = h
				m.offset = Vector3.new(rng:NextNumber(-8, 8), 0, rng:NextNumber(-8, 8))
				m.pos = h.center + m.offset
			end
			table.insert(herds, h)
		end
	end

	----------------------------------------------------------------
	-- Pintar un animal en su sitio

	local moveParts, moveCFrames = {}, {}
	local function pose(a, t)
		local b = a.body
		local def = a.def
		local base = CFrame.new(a.pos) * CFrame.Angles(0, a.yaw, 0)
		local moving = a.speedNow > 0.3
		local lift = 0
		if def.hop and moving then
			lift = math.abs(math.sin(t * def.hopRate + a.phase)) * def.hop
		end
		if a.jump then
			lift = a.jump
		end
		base *= CFrame.new(0, lift, 0)
		if a.extra then
			base *= a.extra
		end
		if def.waddle and moving and (a.slide or 0) < 0.3 then
			base *= CFrame.Angles(0, 0, math.sin(t * 9 + a.phase) * 0.15)
		end
		local stride = math.clamp(a.speedNow / math.max(def.speed, 1), 0.6, 2.2)
		local headRot = nil
		if a.graze > 0.01 and b.pivot then
			headRot = b.pivot * CFrame.Angles(-a.graze, 0, 0) * b.pivot:Inverse()
		elseif a.lookUp and b.pivot then
			headRot = b.pivot * CFrame.Angles(a.lookUp, 0, 0) * b.pivot:Inverse()
		end
		local flap
		if def.fly then
			flap = math.sin(t * (def.small and 22 or 7) + a.phase) * (def.small and 0.9 or 0.5)
		elseif a.flap then
			flap = math.sin(t * 16) * 0.6
		else
			flap = def.waddle and moving and math.sin(t * 9) * 0.25 or 0
		end
		local nSegs = #b.segs
		for p, rest in pairs(b.rest) do
			local l = rest
			local role = b.role[p]
			if role == "leg" and moving then
				local i = b.index[p]
				local swing = math.sin(t * 9 * stride + a.phase + ((i % 2 == 0) and math.pi or 0) + (i > 2 and math.pi or 0)) * 0.55
				local top = rest * CFrame.new(0, p.Size.Y / 2, 0)
				l = top * CFrame.Angles(swing, 0, 0) * CFrame.new(0, -p.Size.Y / 2, 0)
			elseif role == "head" and headRot then
				l = headRot * rest
			elseif role == "seg" then
				local i = b.index[p]
				if def.snake then
					l = CFrame.new(math.sin(t * 5 - i * 0.9 + a.phase) * 0.35 * (i / nSegs + 0.3), 0, 0) * rest
				elseif def.swim then
					l = rest * CFrame.Angles(0, math.sin(t * 6 + a.phase) * 0.25 * i, 0)
				end
			elseif role == "wing" and flap ~= 0 then
				local side = b.side[p]
				l = rest * CFrame.new(-side * p.Size.X / 2, 0, 0) * CFrame.Angles(0, 0, side * flap) * CFrame.new(side * p.Size.X / 2, 0, 0)
			end
			moveParts[#moveParts + 1] = p
			moveCFrames[#moveCFrames + 1] = base * l
		end
	end

	----------------------------------------------------------------
	-- Cerebro

	local function pickTarget(a)
		for _ = 1, 8 do
			local p
			if a.home then
				local ang, r = rng:NextNumber(0, math.pi * 2), rng:NextNumber(0, a.range)
				p = a.home + Vector3.new(math.cos(ang) * r, 0, math.sin(ang) * r)
			else
				local ang, dist = rng:NextNumber(0, math.pi * 2), rng:NextNumber(8, 28)
				p = a.pos + Vector3.new(math.cos(ang) * dist, 0, math.sin(ang) * dist)
			end
			p = Vector3.new(p.X, groundY, p.Z)
			local ok
			if a.home and a.line and a.line.inside then
				ok = true
			else
				ok = okSpot(a, p) and clearWay(a, a.pos, p)
			end
			if ok then
				return p
			end
		end
		return nil
	end

	local function stepToward(a, target, speed, dt)
		local to = flat(target - a.pos)
		local dist = to.Magnitude
		if dist < 0.4 then
			a.speedNow = 0
			return true
		end
		local want = yawTo(to)
		local diff = (want - a.yaw + math.pi) % (2 * math.pi) - math.pi
		a.yaw += diff * math.min(1, dt * 6)
		local step = math.min(dist, speed * dt)
		a.pos += to.Unit * step
		a.speedNow = speed
		return dist - step < 0.4
	end

	-- Mantener a alguien dentro de su zona (la presa que huye, la manada...).
	local function clampToBiome(a, p)
		if okSpot(a, p) then
			return p
		end
		local b = Lobby.BIOME_BY_ID[a.biome]
		local c = Lobby.polar(b.angle, (Lobby.BIOME_RING.inner + Lobby.BIOME_RING.outer) / 2, groundY)
		return a.pos + (c - a.pos).Unit * 6
	end

	local function wander(a, now, dt)
		if a.state == "idle" then
			-- Pastar o beber: bajar la cabeza un rato.
			if a.def.graze or a.drinking then
				a.graze += ((math.sin(now * 0.8 + a.phase) > -0.2) and 0.9 - a.graze or -a.graze) * math.min(1, dt * 2)
			else
				a.graze = math.max(0, a.graze - dt * 2)
			end
			if now >= a.until_ then
				a.drinking = false
				local target
				if a.drink and rng:NextNumber() < 0.3 then
					local dir = flat(a.pos - a.drink)
					dir = dir.Magnitude > 0.1 and dir.Unit or Vector3.new(1, 0, 0)
					target = a.drink + dir * (a.drinkR + 1)
					a.goingDrink = true
				elseif a.acacias and rng:NextNumber() < 0.5 then
					local tree = a.acacias[rng:NextInteger(1, #a.acacias)]
					target = tree + Vector3.new(rng:NextNumber(-3, 3), 0, 4.5)
					a.goingEat = tree
				else
					target = pickTarget(a)
				end
				if target then
					a.target = Vector3.new(target.X, groundY, target.Z)
					a.state = "walk"
				else
					a.until_ = now + 2
				end
			end
			a.speedNow = 0
		elseif a.state == "walk" then
			a.graze = math.max(0, a.graze - dt * 3)
			if stepToward(a, a.target, a.def.speed, dt) then
				a.state = "idle"
				a.until_ = now + rng:NextNumber(3, 9)
				if a.goingDrink then
					a.goingDrink = false
					a.drinking = true
					a.yaw = yawTo(flat(a.drink - a.pos))
					a.until_ = now + rng:NextNumber(6, 12)
				end
				if a.goingEat then
					-- La jirafa estira el cuello hacia la copa.
					a.yaw = yawTo(flat(a.goingEat - a.pos))
					a.eating = now + rng:NextNumber(6, 10)
					a.goingEat = nil
				end
			end
		end
		a.lookUp = (a.eating and now < a.eating) and 0.35 or nil
		if a.eating and now >= a.eating then
			a.eating = nil
		end
	end

	-- Los cazadores: de vez en cuando van a por su presa; la presa huye
	-- (siempre un poco mas rapida) y al rato se cansan los dos.
	local function hunt(a, now, dt)
		if a.hunting then
			local prey = a.hunting
			-- Primero se acerca despacio (al acecho); a 28 studs, sprint, y
			-- la presa (y su manada) sale corriendo.
			if not a.sprintStart then
				stepToward(a, prey.pos, a.def.speed * 0.8, dt)
				if flat(prey.pos - a.pos).Magnitude < 28 then
					a.sprintStart = now
					local victims = prey.herd and prey.herd.members or { prey }
					for _, v in ipairs(victims) do
						v.fleeing = { from = a, untilT = now + 6 }
					end
					if prey.herd then
						prey.herd.panic = now + 6
					end
				elseif now - a.huntStart > 30 then
					a.hunting = nil
					a.nextHunt = now + 20
				end
				return
			end
			if now - a.sprintStart > 6.5 or not prey.fleeing then
				a.hunting = nil
				a.sprintStart = nil
				a.state = "idle"
				-- Se queda jadeando un rato.
				a.until_ = now + rng:NextNumber(4, 7)
				a.nextHunt = now + rng:NextNumber(30, 55)
				return
			end
			stepToward(a, prey.pos, a.def.run or a.def.speed * 2, dt)
			return
		end
		wander(a, now, dt)
		if now > (a.nextHunt or 0) then
			local list = byKind[a.prey] or {}
			local best, bestD = nil, 220
			for _, p in ipairs(list) do
				local d = flat(p.pos - a.pos).Magnitude
				if d < bestD and not p.fleeing then
					best, bestD = p, d
				end
			end
			if best then
				a.hunting = best
				a.huntStart = now
				a.sprintStart = nil
				a.state = "chase"
			else
				a.nextHunt = now + 15
			end
		end
	end

	local function flee(a, now, dt)
		local f = a.fleeing
		if now > f.untilT then
			a.fleeing = nil
			a.state = "idle"
			a.until_ = now + rng:NextNumber(2, 4)
			return true
		end
		local away = flat(a.pos - f.from.pos)
		away = away.Magnitude > 0.1 and away.Unit or Vector3.new(1, 0, 0)
		local target = clampToBiome(a, a.pos + away * 12)
		stepToward(a, target, (a.def.run or a.def.speed * 2.2) * 1.08, dt)
		a.graze = 0
		return false
	end

	local function updateHerd(h, now)
		if now >= h.until_ then
			local lead = h.members[1]
			local p = pickTarget(lead)
			if p then
				h.center = p
			end
			h.until_ = now + rng:NextNumber(10, 22)
			-- Los mustangs a veces salen al galope.
			h.running = h.gallop and rng:NextNumber() < 0.35 and now + 6 or nil
		end
	end

	--[[
		Los pingüinos sobre el lago helado se tiran de panza. Antes pasaban
		de tumbados a de pie en cada fotograma (y se metian en el hielo):
		parpadeaban. Ahora "deslizarse" dura al menos un rato despues de
		moverse y se entra y se sale poco a poco, por encima del hielo.
	]]
	local iceCenter = Lobby.landmark("frozenLake")
	local function penguinSlide(a, now, dt)
		local onIce = flat(a.pos - iceCenter).Magnitude < 18
		if onIce and a.speedNow > 0.5 then
			a.slideHold = now + 1
		end
		local want = (onIce and a.slideHold and now < a.slideHold) and 1 or 0
		a.slide = (a.slide or 0) + (want - (a.slide or 0)) * math.min(1, dt * 4)
		if a.slide > 0.02 then
			a.extra = CFrame.new(0, 0.95 * a.slide, 0) * CFrame.Angles(math.rad(-80) * a.slide, 0, 0)
		end
	end

	local brain
	local function think(a, now, dt)
		a.jump = nil
		a.extra = nil
		if a.fleeing and not flee(a, now, dt) then
			return
		end
		local mode = a.mode
		if mode == "circle" then
			local speed = a.def.speed
			a.angle += a.dir * speed / math.max(a.radius, 1) * dt
			local p = a.center + Vector3.new(math.cos(a.angle) * a.radius, 0, math.sin(a.angle) * a.radius)
			local y = groundY + a.height
			if a.def.swim then
				y = groundY + 0.05 + (a.height or 0)
			elseif a.def.fly then
				y += math.sin(now * 0.7 + a.phase) * 1.2
			end
			a.pos = Vector3.new(p.X, y, p.Z)
			local tangent = Vector3.new(-math.sin(a.angle), 0, math.cos(a.angle)) * a.dir
			a.yaw = yawTo(tangent)
			a.speedNow = speed
			if a.def.fly and not a.def.small then
				a.extra = CFrame.Angles(0, 0, -a.dir * 0.3)
			end
		elseif mode == "follow" then
			local leader = a.leader
			local back = CFrame.new(leader.pos) * CFrame.Angles(0, leader.yaw, 0)
			local target = (back * CFrame.new(a.offset)).Position
			target = Vector3.new(target.X, leader.def.swim and leader.pos.Y or groundY, target.Z)
			-- Con margen para no arrancar y parar en cada fotograma: echa a
			-- andar a mas de 1.8 y se para a menos de 0.6.
			local gap = flat(target - a.pos).Magnitude
			if gap > 1.8 then
				a.catching = true
			elseif gap < 0.6 then
				a.catching = false
			end
			if a.catching then
				stepToward(a, target, math.max(leader.speedNow * 1.15, a.def.speed), dt)
				if leader.def.swim then
					a.pos = Vector3.new(a.pos.X, leader.pos.Y, a.pos.Z)
				end
			else
				a.speedNow = 0
				a.graze = leader.graze * 0.8
			end
		elseif mode == "herd" then
			local h = a.herd
			updateHerd(h, now)
			local target = h.center + a.offset
			target = Vector3.new(target.X, groundY, target.Z)
			if not okSpot(a, target) then
				-- Su hueco en la manada cae fuera de la zona: al centro.
				target = Vector3.new(h.center.X, groundY, h.center.Z)
			end
			local running = (h.running and now < h.running) or (h.panic and now < h.panic)
			if flat(target - a.pos).Magnitude > 1.5 then
				stepToward(a, target, running and (a.def.run or a.def.speed * 2) or a.def.speed, dt)
				a.graze = math.max(0, a.graze - dt * 3)
			else
				a.speedNow = 0
				a.graze += (0.9 - a.graze) * math.min(1, dt)
			end
		elseif mode == "hunter" then
			hunt(a, now, dt)
		elseif mode == "shepherd" then
			local flock = byKind[a.flock] or {}
			local c = Vector3.zero
			for _, s in ipairs(flock) do
				c += s.pos
			end
			c = #flock > 0 and c / #flock or a.pos
			if rng:NextNumber() < dt * 0.05 then
				a.pause = now + rng:NextNumber(2, 4)
			end
			if a.pause and now < a.pause then
				a.speedNow = 0
				a.yaw = yawTo(flat(c - a.pos))
			else
				a.angle += dt * 0.5
				local target = c + Vector3.new(math.cos(a.angle) * 13, 0, math.sin(a.angle) * 13)
				stepToward(a, Vector3.new(target.X, groundY, target.Z), a.def.run * 0.7, dt)
			end
		elseif mode == "roll" then
			-- Las rodadoras cruzan con el viento dando botes.
			local wind = Vector3.new(1, 0, 0.35).Unit
			a.roll = (a.roll or 0) + dt * 4
			a.pos += wind * a.def.speed * dt
			a.jump = math.abs(math.sin(now * 3 + a.phase)) * 1.2 + 0.8
			a.extra = CFrame.Angles(-a.roll, 0, 0)
			a.yaw = yawTo(wind)
			a.speedNow = 0
			if not Lobby.biomeAt(a.pos) or Lobby.biomeAt(a.pos).id ~= a.biome then
				a.pos = Lobby.biomeSpot(a.biome, rng, 10) - wind * 30
				a.pos = clampToBiome(a, Vector3.new(a.pos.X, groundY, a.pos.Z))
			end
		elseif a.def.leap then
			-- Los monos: brincos grandes de un sitio a otro.
			if a.leap then
				local k = (now - a.leap.t0) / 0.7
				if k >= 1 then
					a.pos = a.leap.to
					a.leap = nil
					a.until_ = now + rng:NextNumber(0.6, 3)
				else
					a.pos = a.leap.from:Lerp(a.leap.to, k)
					a.jump = math.sin(k * math.pi) * 5
					a.speedNow = 1
				end
			elseif now >= a.until_ then
				local p = pickTarget(a)
				if p then
					a.leap = { from = a.pos, to = p, t0 = now }
					a.yaw = yawTo(flat(p - a.pos))
				else
					a.until_ = now + 1
				end
			else
				a.speedNow = 0
			end
		elseif a.def.stand then
			-- Las suricatas: de pie, vigilando, y luego un paseito.
			wander(a, now, dt)
			if a.state == "idle" then
				a.extra = CFrame.new(0, 0.55, 0.3) * CFrame.Angles(math.rad(75), 0, 0)
			end
		elseif a.sits then
			-- Los pandas: sentados comiendo bambu casi todo el rato.
			wander(a, now, dt)
			if a.state == "idle" then
				a.extra = CFrame.new(0, 0.6, 0.6) * CFrame.Angles(math.rad(40), 0, 0)
				a.graze = 0
				a.lookUp = math.sin(now * 3 + a.phase) * 0.15
				a.until_ = math.max(a.until_, now + 0.1)
				if rng:NextNumber() < dt * 0.04 then
					a.until_ = now
				end
			end
		elseif a.def.lie then
			wander(a, now, dt)
			if a.state == "idle" then
				a.extra = CFrame.new(0, -(a.body.o and a.body.o.leg or 0.2) * 0.75, 0)
				a.graze = 0
				a.flap = a.kind == "foca" and math.sin(now) > 0.7
			end
		else
			wander(a, now, dt)
		end
	end

	function brain(a, now, dt)
		think(a, now, dt)
		if a.kind == "pinguino" then
			penguinSlide(a, now, dt)
		end
		-- Sobre el lago helado se pisa el hielo, que esta un poco mas alto.
		if a.biome == "invierno" and not a.def.fly and flat(a.pos - iceCenter).Magnitude < 20 then
			a.extra = CFrame.new(0, 0.18, 0) * (a.extra or CFrame.new())
		end
	end

	----------------------------------------------------------------
	-- El tiempo de cada zona, alrededor de la camara

	local weather = Instance.new("Part")
	weather.Name = "BiomeWeather"
	weather.Anchored = true
	weather.CanCollide = false
	weather.CanQuery = false
	weather.CanTouch = false
	weather.Transparency = 1
	weather.Size = Vector3.new(90, 1, 90)
	weather.Parent = folder
	local emitter = Instance.new("ParticleEmitter")
	emitter.EmissionDirection = Enum.NormalId.Bottom
	emitter.Enabled = false
	emitter.Parent = weather
	local WEATHER = {
		invierno = { texture = "rbxasset://textures/particles/sparkles_main.dds", color = rgb(255, 255, 255), rate = 90, size = 0.5, speed = { 3, 6 }, life = { 6, 9 }, spin = 40 },
		otono = { texture = "rbxasset://textures/particles/sparkles_main.dds", color = rgb(240, 140, 60), rate = 18, size = 0.6, speed = { 2, 4 }, life = { 6, 9 }, spin = 120 },
		bambu = { texture = "rbxasset://textures/particles/sparkles_main.dds", color = rgb(255, 190, 220), rate = 16, size = 0.5, speed = { 2, 3 }, life = { 6, 9 }, spin = 90 },
		selva = { texture = "rbxasset://textures/particles/sparkles_main.dds", color = rgb(220, 255, 120), rate = 12, size = 0.35, speed = { 0.5, 1.5 }, life = { 3, 6 }, spin = 0, light = 1 },
		oeste = { texture = "rbxasset://textures/particles/smoke_main.dds", color = rgb(220, 170, 120), rate = 6, size = 4, speed = { 1, 2 }, life = { 4, 6 }, spin = 20, fade = 0.85 },
		desierto = { texture = "rbxasset://textures/particles/smoke_main.dds", color = rgb(240, 214, 160), rate = 7, size = 4, speed = { 1, 2 }, life = { 4, 6 }, spin = 20, fade = 0.85 },
	}
	local currentWeather = nil
	local function setWeather(id)
		if id == currentWeather then
			return
		end
		currentWeather = id
		local w = id and WEATHER[id]
		if not w then
			emitter.Enabled = false
			return
		end
		emitter.Texture = w.texture
		emitter.Color = ColorSequence.new(w.color)
		emitter.Rate = w.rate
		emitter.Size = NumberSequence.new(w.size)
		emitter.Speed = NumberRange.new(w.speed[1], w.speed[2])
		emitter.Lifetime = NumberRange.new(w.life[1], w.life[2])
		emitter.RotSpeed = NumberRange.new(-w.spin, w.spin)
		emitter.LightEmission = w.light or 0
		emitter.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, w.fade or 0.1),
			NumberSequenceKeypoint.new(0.85, w.fade or 0.1), NumberSequenceKeypoint.new(1, 1),
		})
		emitter.Acceleration = Vector3.new(1.2, 0, 0.4)
		emitter.SpreadAngle = Vector2.new(25, 25)
		emitter.Enabled = true
	end

	----------------------------------------------------------------

	-- Todos en su sitio desde el principio (si no, los lejanos se quedarian
	-- amontonados en el origen del mundo hasta que alguien se acercara).
	for _, a in ipairs(animals) do
		pose(a, 0)
	end
	for i, p in ipairs(moveParts) do
		p.CFrame = moveCFrames[i]
	end

	local frame = 0
	local lastWeather = 0
	function self.step(now, dt, eye, all, thinkOnly)
		dt = math.min(dt, 0.1)
		frame += 1
		table.clear(moveParts)
		table.clear(moveCFrames)
		for _, a in ipairs(animals) do
			local d = flat(a.pos - eye).Magnitude
			local near = all or d < 140
			local mid = d < 280
			if near or (mid and (frame + #a.kind) % 3 == 0) then
				local step = near and dt or dt * 3
				brain(a, now, step)
				if not thinkOnly then
					pose(a, now)
				end
			end
		end
		-- El tiempo: cada medio segundo se mira en que zona esta la camara.
		if now - lastWeather > 0.5 then
			lastWeather = now
			local b = Lobby.biomeAt(eye)
			setWeather(b and b.id or nil)
		end
		if currentWeather then
			weather.CFrame = CFrame.new(eye + Vector3.new(0, 26, 0))
		end
		return moveParts, moveCFrames
	end

	self.animals = animals
	self.byKind = byKind
	self.weather = function()
		return currentWeather
	end
	return self
end

function LobbyFauna.start()
	local folder = Instance.new("Folder")
	folder.Name = "LobbyFauna"
	folder.Parent = workspace
	local self = LobbyFauna.create(folder)
	local camera = workspace.CurrentCamera
	self.connection = RunService.Heartbeat:Connect(function(dt)
		if self.paused then
			return
		end
		local parts, cframes = self.step(os.clock(), dt, camera.Focus.Position, false)
		if #parts > 0 then
			workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end)
	function self.setActive(on)
		self.paused = not on
		folder.Parent = on and workspace or nil
	end
	return self
end

return LobbyFauna
