--[[
	LA FAUNA DEL PARQUE Y DE LAS ZONAS TEMATICAS (07/10/2026; rehecha el
	08/10/2026 porque el dueño los veia "demasiado simples"), en el
	cliente: solo adorna, cada uno la ve en su maquina y no gasta servidor
	ni red. Todo de bloques, con el estilo de Dancing Line.

	EL DISEÑO, especie por especie: ojos con brillo (blanco, pupila y un
	puntito de luz), nariz, pezuñas o patitas de otro color, orejas con su
	interior, colas con punta, y lo de cada uno (las manchas de la vaca y
	su cencerro, la crin del caballo, la cresta y la barbilla de la
	gallina, la lana a bolitas de la oveja, el hocico con agujeros del
	cerdo, las rayas de la cebra hasta la cabeza, la melena del leon...).

	LAS ANIMACIONES: andan moviendo las patas desde la cadera, respiran,
	parpadean, mueven las orejas, menean la cola (mas rapido si estan
	contentos), giran la cabeza para mirar alrededor (o a ti, si te
	acercas), pastan, y de vez en cuando hacen algo: sentarse, tumbarse,
	DORMIRSE (con 💤), olfatear el suelo, rascarse, dar un saltito, picotear
	o batir las alas. Encima, burbujas: ❗ si se asustan, ❤️ si los
	acaricias, 💢 si se enfadan, ♪ si estan contentos.

	CON EL JUGADOR: los asustadizos (conejos, ardillas, ciervos,
	lagartijas, pajaritos...) huyen si llegas corriendo; los curiosos
	(perros, cerdos, cabras, gatos...) te miran y se acercan. Todos tienen
	un "Acariciar" al acercarte (❤️, saltito, meneo de cola; algunos te
	siguen un rato), y algunos tienen un evento (AnimalEventsClient: robar
	un pollito, la miel de la osa...).

	Quien vive donde: LobbyFauna.POPULATION (las ocho zonas y el parque de
	siempre). Solo piensa y se mueve lo cercano (y lo de media distancia,
	un fotograma de cada tres), y todas las piezas se mueven juntas con
	BulkMoveTo.
]]

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))
local AnimalEvents = require(Modules:WaitForChild("AnimalEvents"))

local LobbyFauna = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end
local EYE = rgb(30, 28, 40)
local WHITE = rgb(250, 250, 250)
local NOSE = rgb(46, 40, 48)
local PINK = rgb(255, 170, 190)
local BALL = Enum.PartType.Ball
local CYL = Enum.PartType.Cylinder

----------------------------------------------------------------------
-- Construir un animal: piezas con su papel
----------------------------------------------------------------------

--[[
	Cada pieza tiene un papel: "leg" (gira desde la cadera al andar), "wing"
	(bate), "head", "eye" y "ear" (siguen a la cabeza; los ojos parpadean y
	las orejas se mueven), "tail" (se menea), "seg" (serpiente, pez,
	rodadora) o ninguno (el cuerpo). pivotOf: desde donde gira (la cadera de
	una pata, la base de una oreja o de la cola, el hombro de un ala).
]]
local function newBody(name)
	local m = Instance.new("Model")
	m.Name = "Fauna_" .. name
	local b = { model = m, rest = {}, parts = {}, role = {}, index = {}, side = {}, pivotOf = {} }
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
		if side then
			b.side[p] = side
		end
		if not b.main and not role then
			b.main = p
		end
		return p
	end
	return b
end

-- Ojos con vida: el blanco, la pupila y un puntito de luz.
local function eyes(b, headCf, x, y, z, s, iris)
	s = s or 1
	for _, side in ipairs({ -1, 1 }) do
		local at = headCf * CFrame.new(side * x, y, -z)
		b.add(Vector3.new(0.22, 0.25, 0.06) * s, at, WHITE, "eye")
		b.add(Vector3.new(0.14, 0.18, 0.06) * s, at * CFrame.new(0, -0.02 * s, -0.02), iris or EYE, "eye")
		b.add(Vector3.new(0.05, 0.05, 0.04) * s, at * CFrame.new(0.035 * s, 0.05 * s, -0.045), WHITE, "eye")
	end
end

-- Una pata (y su pezuña o patita), que gira desde la cadera.
local function leg(b, i, x, z, h, w, color, footColor, footH)
	local pivot = CFrame.new(x, h, z)
	local fh = footColor and (footH or math.min(0.3, h * 0.25)) or 0
	local p = b.add(Vector3.new(w, h - fh, w), CFrame.new(x, fh + (h - fh) / 2, z), color, "leg")
	b.pivotOf[p], b.index[p] = pivot, i
	if footColor then
		local f = b.add(Vector3.new(w * 1.1, fh, w * 1.2), CFrame.new(x, fh / 2, z - 0.03), footColor, "leg")
		b.pivotOf[f], b.index[f] = pivot, i
	end
end

-- Una oreja (con su interior), que se mueve desde la base.
local function ear(b, headCf, side, x, y, z, size, color, inner, tilt)
	local base = headCf * CFrame.new(side * x, y, z) * CFrame.Angles(0, 0, -side * (tilt or 0.2))
	local p = b.add(size, base * CFrame.new(0, size.Y / 2, 0), color, "ear", nil, nil, side)
	b.pivotOf[p] = base
	if inner then
		local q = b.add(Vector3.new(size.X * 0.55, size.Y * 0.7, 0.04), base * CFrame.new(0, size.Y * 0.45, -size.Z / 2 - 0.01), inner, "ear", nil, nil, side)
		b.pivotOf[q] = base
	end
end

--[[
	Un cuadrupedo. o: L, W, H (cuerpo), leg (largo de pata), color, belly,
	back (franja del lomo), chest (pecho mas alto delante), legColor, legW,
	hoof/paw (color del pie), head (Vector3), hcolor, neck = {largo,
	grados, grosor}, neckColor, snout (Vector3), scolor, nose (color),
	nostrils, mouth, cheek (rubor), eye (escala), iris, ears (Vector3),
	earColor, inner (interior de la oreja), earTilt, earY, tail (Vector3),
	tailColor, tailTip, tailUp (grados), mane (color), spots = {{lado,
	y, z, tamaño}...}, spotColor.
]]
local function quad(b, o)
	local legH = o.leg
	local by = legH + o.H / 2
	b.add(Vector3.new(o.W, o.H, o.L), CFrame.new(0, by, 0), o.color)
	if o.chest then
		b.add(Vector3.new(o.W * 1.05, o.H * 1.08, o.L * 0.38), CFrame.new(0, by + o.H * 0.04, -o.L * 0.3), o.chest == true and o.color or o.chest)
	end
	if o.belly then
		b.add(Vector3.new(o.W * 0.9, o.H * 0.3, o.L * 0.76), CFrame.new(0, legH + o.H * 0.13, 0.02), o.belly)
	end
	if o.back then
		b.add(Vector3.new(o.W * 0.66, o.H * 0.1, o.L * 0.86), CFrame.new(0, by + o.H / 2 + 0.01, 0.05), o.back)
	end
	for _, sp in ipairs(o.spots or {}) do
		b.add(Vector3.new(0.05, sp[4], sp[4] * 1.25), CFrame.new(sp[1] * (o.W / 2 + 0.01), by + sp[2], sp[3]), o.spotColor or EYE)
	end
	local lw = o.legW or math.max(o.W * 0.24, 0.16)
	local lx, lz = o.W * 0.32, o.L * 0.35
	for i, p in ipairs({ { -lx, -lz }, { lx, -lz }, { -lx, lz }, { lx, lz } }) do
		leg(b, i, p[1], p[2], legH, lw, o.legColor or o.color, o.hoof or o.paw, o.footH)
	end
	local front = Vector3.new(0, by + o.H * 0.25, -o.L / 2)
	local headAt
	if o.neck then
		local len, up = o.neck[1], math.rad(o.neck[2])
		local dir = Vector3.new(0, math.sin(up), -math.cos(up))
		local mid = front + dir * (len / 2)
		b.add(Vector3.new(o.neck[3], o.neck[3], len), CFrame.lookAt(mid, mid + dir), o.neckColor or o.color, "head")
		if o.mane then
			b.add(Vector3.new(o.neck[3] * 0.4, o.neck[3] * 0.5, len * 1.05), CFrame.lookAt(mid, mid + dir) * CFrame.new(0, o.neck[3] * 0.5, 0), o.mane, "head")
		end
		headAt = front + dir * len
	else
		headAt = front + Vector3.new(0, o.H * 0.1, -o.head.Z * 0.3)
	end
	local hc = o.hcolor or o.color
	local headCf = CFrame.new(headAt + Vector3.new(0, 0, -o.head.Z * 0.25))
	b.add(o.head, headCf, hc, "head")
	local tipCf
	if o.snout then
		local sc = headCf * CFrame.new(0, -o.head.Y * 0.18, -o.head.Z / 2 - o.snout.Z / 2 + 0.05)
		b.add(o.snout, sc, o.scolor or hc, "head")
		tipCf = sc * CFrame.new(0, 0, -o.snout.Z / 2)
		if o.nostrils then
			for _, s in ipairs({ -1, 1 }) do
				b.add(Vector3.new(0.12, 0.14, 0.05) * o.nostrils, tipCf * CFrame.new(s * o.snout.X * 0.22, 0, -0.02), NOSE, "head")
			end
		elseif o.nose ~= false then
			b.add(Vector3.new(math.max(0.14, o.snout.X * 0.4), math.max(0.1, o.snout.Y * 0.3), 0.08), tipCf * CFrame.new(0, o.snout.Y * 0.28, -0.02), o.nose or NOSE, "head")
		end
		if o.mouth then
			b.add(Vector3.new(o.snout.X * 0.5, 0.04, 0.05), tipCf * CFrame.new(0, -o.snout.Y * 0.3, -0.02), NOSE, "head")
		end
	else
		tipCf = headCf * CFrame.new(0, -o.head.Y * 0.1, -o.head.Z / 2)
		if o.nose ~= false then
			b.add(Vector3.new(0.14, 0.1, 0.06), tipCf * CFrame.new(0, 0, -0.02), o.nose or NOSE, "head")
		end
	end
	eyes(b, headCf, o.head.X * 0.28, o.head.Y * (o.eyeY or 0.2), o.head.Z / 2, o.eye or 1, o.iris)
	if o.cheek then
		for _, s in ipairs({ -1, 1 }) do
			b.add(Vector3.new(0.2, 0.12, 0.04), headCf * CFrame.new(s * o.head.X * 0.36, -o.head.Y * 0.12, -o.head.Z / 2 - 0.02), PINK, "head")
		end
	end
	if o.ears then
		for _, s in ipairs({ -1, 1 }) do
			ear(b, headCf, s, o.head.X * 0.34, o.head.Y / 2 * (o.earY or 0.9), o.head.Z * 0.12, o.ears, o.earColor or hc, o.inner, o.earTilt)
		end
	end
	if o.mane and not o.neck then
		b.add(Vector3.new(o.head.X * 1.4, o.head.Y * 1.35, o.head.Z * 0.5), headCf * CFrame.new(0, 0, o.head.Z * 0.35), o.mane, "head")
	end
	if o.tail then
		local base = CFrame.new(0, by + o.H * 0.2, o.L / 2) * CFrame.Angles(math.rad(o.tailUp or 20), 0, 0)
		local p = b.add(o.tail, base * CFrame.new(0, 0, o.tail.Z / 2 - 0.05), o.tailColor or o.color, "tail")
		b.pivotOf[p] = base
		if o.tailTip then
			local q = b.add(o.tail * Vector3.new(1.08, 1.08, 0.3), base * CFrame.new(0, 0, o.tail.Z - o.tail.Z * 0.15), o.tailTip, "tail")
			b.pivotOf[q] = base
		end
	end
	b.pivot = CFrame.new(front)
	b.headCf = headCf
	b.tipCf = tipCf
	b.by = by
	b.legH = legH
	b.len = o.L
	b.o = o
	return b
end

--[[
	Un pajaro. o: body (Vector3), color, belly (pechera), head (numero),
	hcolor, beak (Vector3), bcolor, leg (0 = de los que vuelan), legColor,
	wing (Vector3), wingColor, tipColor (punta del ala), tail (Vector3),
	tailColor, neck, neckColor, ball, ballHead, crest (color), crestSize.
]]
local function bird(b, o)
	local legLen = o.leg or 0.5
	local by = legLen + o.body.Y / 2
	b.add(o.body, CFrame.new(0, by, 0), o.color, nil, o.ball and BALL or nil)
	if o.belly then
		b.add(Vector3.new(o.body.X * 0.78, o.body.Y * 0.7, 0.12), CFrame.new(0, by - o.body.Y * 0.08, -o.body.Z / 2 + 0.03), o.belly)
	end
	local neck = o.neck or 0
	if neck > 0 then
		b.add(Vector3.new(o.head * 0.45, neck, o.head * 0.45), CFrame.new(0, by + o.body.Y * 0.35 + neck / 2, -o.body.Z * 0.35), o.neckColor or o.color, "head")
	end
	local headCf = CFrame.new(0, by + o.body.Y * 0.4 + neck + o.head * 0.3, -o.body.Z * 0.42)
	b.add(Vector3.new(o.head, o.head, o.head), headCf, o.hcolor or o.color, "head", o.ballHead and BALL or nil)
	local beakCf = headCf * CFrame.new(0, -o.head * 0.08, -o.head / 2 - o.beak.Z / 2)
	b.add(o.beak, beakCf, o.bcolor or rgb(255, 170, 50), "head")
	b.add(o.beak * Vector3.new(0.8, 0.5, 0.75), beakCf * CFrame.new(0, -o.beak.Y * 0.55, 0.05), (o.bcolor or rgb(255, 170, 50)):Lerp(rgb(0, 0, 0), 0.2), "head")
	eyes(b, headCf, o.head * 0.3, o.head * 0.14, o.head / 2, math.max(0.55, o.head * 1.3), o.iris)
	if o.crest then
		local cs = o.crestSize or Vector3.new(0.12, o.head * 0.6, o.head * 0.6)
		b.add(cs, headCf * CFrame.new(0, o.head / 2 + cs.Y / 2 - 0.05, 0.05), o.crest, "head")
	end
	for _, s in ipairs({ -1, 1 }) do
		local pivot = CFrame.new(s * (o.body.X / 2 - 0.05), by + o.body.Y * 0.15, 0.05)
		local w = b.add(o.wing, pivot * CFrame.new(s * o.wing.X / 2, 0, 0), o.wingColor or o.color, "wing", nil, nil, s)
		b.pivotOf[w] = pivot
		local tip = b.add(Vector3.new(o.wing.X * 0.45, o.wing.Y * 0.9, o.wing.Z * 0.85), pivot * CFrame.new(s * (o.wing.X * 0.82), -0.02, o.wing.Z * 0.18),
			o.tipColor or (o.wingColor or o.color):Lerp(rgb(0, 0, 0), 0.25), "wing", nil, nil, s)
		b.pivotOf[tip] = pivot
		if legLen > 0 then
			local lp = CFrame.new(s * o.body.X * 0.22, legLen, 0.05)
			local l = b.add(Vector3.new(0.12, legLen, 0.12), CFrame.new(s * o.body.X * 0.22, legLen / 2, 0.05), o.legColor or rgb(255, 170, 50), "leg")
			b.pivotOf[l], b.index[l] = lp, s == -1 and 1 or 2
			local toe = b.add(Vector3.new(0.3, 0.06, 0.36), CFrame.new(s * o.body.X * 0.22, 0.03, -0.08), o.legColor or rgb(255, 170, 50), "leg")
			b.pivotOf[toe], b.index[toe] = lp, s == -1 and 1 or 2
		end
	end
	if o.tail then
		local base = CFrame.new(0, by + o.body.Y * 0.1, o.body.Z / 2 - 0.1) * CFrame.Angles(math.rad(20), 0, 0)
		for k = -1, 1 do
			local f = b.add(o.tail * Vector3.new(k == 0 and 1 or 0.8, 1, k == 0 and 1 or 0.85), base * CFrame.Angles(0, k * 0.35, 0) * CFrame.new(0, 0, o.tail.Z / 2), o.tailColor or o.color, "tail")
			b.pivotOf[f] = base
		end
	end
	b.pivot = CFrame.new(0, by + o.body.Y * 0.35, -o.body.Z * 0.35)
	b.headCf = headCf
	b.by = by
	b.legH = legLen
	b.len = o.body.Z
	b.bird = true
	return b
end

----------------------------------------------------------------------
-- Las especies
----------------------------------------------------------------------

--[[
	Cada especie: build(b), speed (andando), run (corriendo), y como es:
	  graze   pasta bajando la cabeza       hop/hopRate  va a saltitos
	  waddle  se balancea al andar          fly / swim   vuela / nada
	  snake, roll, leap                     (serpiente, rodadora, brincos)
	  shy     huye si llegas corriendo      curious      te mira y se acerca
	  follows te sigue un rato si lo acaricias
	  idles   lo que hace parado: sit, lie, sleep, sniff, scratch, jump,
	          look, peck, flap, roll, stand (por defecto, segun su tipo)
]]
local S = {}
local MAMMAL = { "sniff", "look", "sit", "lie", "sleep", "scratch" }
local HOOVED = { "look", "sniff", "lie", "sleep", "scratch" }
local SMALL = { "look", "jump", "sniff", "sit", "sleep" }
local BIRD = { "peck", "look", "flap", "sleep" }

---------------------------------------------------------------- GRANJA
S.vaca = { speed = 3.5, graze = true, curious = true, idles = HOOVED, build = function(b)
	local black = rgb(40, 38, 46)
	quad(b, { L = 4.2, W = 2, H = 2, leg = 1.6, color = rgb(250, 250, 248), chest = true, belly = rgb(250, 240, 236), hoof = rgb(70, 60, 60),
		head = Vector3.new(1.4, 1.3, 1.4), snout = Vector3.new(1.25, 0.75, 0.5), scolor = rgb(255, 196, 202), nostrils = 1.2, mouth = true,
		ears = Vector3.new(0.6, 0.28, 0.3), inner = PINK, earTilt = 1.3, earY = 0.6, tail = Vector3.new(0.16, 0.16, 1.7), tailTip = black, tailUp = -45,
		spots = { { 1, 0.4, -0.9, 1.1 }, { -1, 0.2, 0.8, 1.2 }, { 1, -0.1, 1.2, 0.8 }, { -1, 0.5, -1.2, 0.7 } }, spotColor = black })
	b.add(Vector3.new(0.9, 0.7, 0.05), b.headCf * CFrame.new(0.2, 0.25, -0.71), black, "head")
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.16, 0.45, 0.16), b.headCf * CFrame.new(s * 0.45, 0.85, 0.15) * CFrame.Angles(0, 0, -s * 0.55), rgb(240, 230, 210), "head")
	end
	-- La ubre y el cencerro.
	b.add(Vector3.new(0.8, 0.45, 0.8), CFrame.new(0, 1.5, 1), PINK)
	b.add(Vector3.new(1.3, 0.18, 0.5), b.headCf * CFrame.new(0, -0.8, 0.4), rgb(170, 60, 50), "head")
	b.add(Vector3.new(0.4, 0.45, 0.4), b.headCf * CFrame.new(0, -1.05, 0.1), rgb(240, 196, 70), "head", nil, Enum.Material.Metal)
end }
S.caballo = { speed = 5, run = 16, graze = true, curious = true, idles = HOOVED, build = function(b)
	local c, mane = rgb(150, 98, 60), rgb(60, 40, 30)
	quad(b, { L = 4, W = 1.5, H = 1.8, leg = 2.4, color = c, chest = true, legColor = rgb(130, 84, 52), hoof = rgb(46, 36, 32), footH = 0.35,
		head = Vector3.new(0.9, 0.95, 1.5), neck = { 1.9, 52, 0.9 }, mane = mane, snout = Vector3.new(0.75, 0.65, 0.55), scolor = rgb(120, 78, 50), nostrils = 0.8,
		ears = Vector3.new(0.2, 0.45, 0.2), inner = rgb(90, 60, 40), earTilt = 0.1, tail = Vector3.new(0.45, 0.5, 1.9), tailColor = mane, tailUp = -40 })
	b.add(Vector3.new(0.5, 0.6, 0.3), b.headCf * CFrame.new(0, 0.5, -0.35) * CFrame.Angles(0.4, 0, 0), mane, "head")
	b.add(Vector3.new(0.25, 0.9, 0.06), b.headCf * CFrame.new(0, 0, -0.76), WHITE, "head")
	-- Montura (los del corral).
	b.add(Vector3.new(1.6, 0.25, 1.4), CFrame.new(0, b.by + 0.95, -0.2), rgb(120, 60, 40), nil, nil, Enum.Material.Fabric)
	b.add(Vector3.new(1.7, 0.6, 1), CFrame.new(0, b.by + 0.7, -0.2), rgb(200, 60, 60), nil, nil, Enum.Material.Fabric)
end }
S.oveja = { speed = 3, run = 9, graze = true, idles = HOOVED, build = function(b)
	local face = rgb(56, 50, 60)
	quad(b, { L = 2.4, W = 1.8, H = 1.7, leg = 0.9, color = rgb(248, 246, 240), legColor = face, hoof = rgb(30, 28, 34), head = Vector3.new(0.85, 0.85, 0.95),
		hcolor = face, nose = rgb(90, 80, 90), ears = Vector3.new(0.45, 0.2, 0.25), inner = PINK, earTilt = 1.35, earY = 0.6, tail = Vector3.new(0.5, 0.5, 0.4), tailColor = WHITE })
	for i = 1, 9 do
		b.add(Vector3.new(0.95, 0.95, 0.95), CFrame.new((i % 3 - 1) * 0.65, b.by + 0.72 + (i % 2) * 0.1, (i // 3 - 1) * 0.75), WHITE, nil, BALL)
	end
	b.add(Vector3.new(0.75, 0.55, 0.75), b.headCf * CFrame.new(0, 0.5, 0.1), WHITE, "head", BALL)
end }
S.cabra = { speed = 4, run = 12, graze = true, curious = true, follows = true, idles = { "look", "jump", "sniff", "lie", "scratch" }, build = function(b)
	local c = rgb(236, 230, 220)
	quad(b, { L = 2.2, W = 1.1, H = 1.2, leg = 1.2, color = c, hoof = rgb(70, 60, 56), head = Vector3.new(0.7, 0.75, 1), snout = Vector3.new(0.5, 0.45, 0.35),
		ears = Vector3.new(0.4, 0.15, 0.2), inner = PINK, earTilt = 1.4, earY = 0.5, tail = Vector3.new(0.18, 0.4, 0.3), tailUp = 60, iris = rgb(180, 140, 40) })
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.12, 0.5, 0.12), b.headCf * CFrame.new(s * 0.2, 0.55, 0.25) * CFrame.Angles(-0.5, 0, 0), rgb(150, 130, 110), "head")
	end
	b.add(Vector3.new(0.18, 0.45, 0.18), b.tipCf * CFrame.new(0, -0.45, 0.05), rgb(200, 190, 176), "head")
end }
S.perro = { speed = 7, run = 15, curious = true, follows = true, idles = { "sit", "look", "sniff", "scratch", "lie", "jump" }, build = function(b)
	local black = rgb(40, 38, 44)
	quad(b, { L = 2, W = 0.95, H = 0.95, leg = 0.8, color = black, belly = WHITE, chest = WHITE, paw = WHITE, head = Vector3.new(0.85, 0.8, 0.8), snout = Vector3.new(0.45, 0.4, 0.5),
		scolor = WHITE, mouth = true, ears = Vector3.new(0.28, 0.42, 0.15), inner = PINK, earTilt = 0.6, tail = Vector3.new(0.22, 0.22, 1), tailTip = WHITE, tailUp = 40, cheek = true })
	b.add(Vector3.new(0.2, 0.06, 0.25), b.tipCf * CFrame.new(0, -0.25, -0.05) * CFrame.Angles(0.5, 0, 0), rgb(255, 120, 140), "head")
	b.add(Vector3.new(0.95, 0.16, 0.95), b.headCf * CFrame.new(0, -0.5, 0.35), rgb(220, 60, 60), "head")
end }
S.gato = { speed = 4, run = 13, curious = true, follows = true, idles = { "sit", "lie", "sleep", "look", "scratch" }, build = function(b)
	local c = ({ rgb(240, 160, 70), rgb(110, 110, 120), rgb(40, 38, 44) })[math.random(1, 3)]
	quad(b, { L = 1.6, W = 0.75, H = 0.75, leg = 0.6, color = c, belly = WHITE, paw = WHITE, head = Vector3.new(0.8, 0.7, 0.65), snout = Vector3.new(0.35, 0.25, 0.15),
		scolor = WHITE, nose = PINK, ears = Vector3.new(0.25, 0.32, 0.12), inner = PINK, earTilt = 0.1, tail = Vector3.new(0.16, 0.16, 1.3), tailUp = 55, iris = rgb(120, 200, 90), cheek = true })
	for _, s in ipairs({ -1, 1 }) do
		for k = -1, 1, 2 do
			b.add(Vector3.new(0.4, 0.02, 0.02), b.tipCf * CFrame.new(s * 0.3, k * 0.04, 0) * CFrame.Angles(0, 0, s * k * 0.15), WHITE, "head")
		end
	end
end }
S.cerdo = { speed = 2.6, graze = true, curious = true, follows = true, idles = { "sniff", "roll", "lie", "sleep", "look" }, build = function(b)
	local pink = rgb(255, 170, 186)
	quad(b, { L = 2.4, W = 1.6, H = 1.4, leg = 0.55, color = pink, chest = true, hoof = rgb(200, 120, 130), head = Vector3.new(1.1, 1, 0.8), snout = Vector3.new(0.6, 0.48, 0.25),
		scolor = rgb(255, 140, 160), nostrils = 0.9, ears = Vector3.new(0.38, 0.38, 0.12), inner = rgb(255, 140, 160), earTilt = 0.9, cheek = true })
	-- La colita en espiral.
	local base = CFrame.new(0, b.by + 0.4, 1.2)
	for k = 0, 3 do
		local p = b.add(Vector3.new(0.12, 0.12, 0.22), base * CFrame.Angles(0, 0, k * 1.6) * CFrame.new(0.1, 0, 0.1 + k * 0.04), pink, "tail")
		b.pivotOf[p] = base
	end
	b.add(Vector3.new(0.7, 0.1, 0.9), CFrame.new(0.4, b.by + 0.71, 0.3), rgb(150, 110, 80))
end }
S.gallina = { speed = 3, hop = 0.12, hopRate = 12, idles = BIRD, build = function(b)
	bird(b, { body = Vector3.new(0.95, 0.95, 1.15), color = rgb(252, 250, 244), belly = rgb(240, 230, 214), head = 0.58, beak = Vector3.new(0.18, 0.14, 0.3), leg = 0.45,
		wing = Vector3.new(0.15, 0.55, 0.8), wingColor = rgb(240, 236, 226), tipColor = rgb(214, 200, 180), tail = Vector3.new(0.35, 0.7, 0.25), tailColor = rgb(230, 220, 200),
		crest = rgb(236, 56, 56), crestSize = Vector3.new(0.12, 0.35, 0.4) })
	-- La barbilla roja.
	b.add(Vector3.new(0.12, 0.25, 0.14), b.headCf * CFrame.new(0, -0.38, -0.33), rgb(236, 56, 56), "head")
end }
S.pollito = { speed = 3.2, hop = 0.3, hopRate = 10, idles = { "peck", "look", "flap", "sleep" }, build = function(b)
	bird(b, { body = Vector3.new(0.6, 0.6, 0.6), ball = true, color = rgb(255, 222, 80), head = 0.42, ballHead = true, beak = Vector3.new(0.12, 0.1, 0.16), leg = 0.18,
		wing = Vector3.new(0.08, 0.26, 0.3), tipColor = rgb(250, 200, 60), crest = rgb(255, 236, 140), crestSize = Vector3.new(0.06, 0.16, 0.12) })
end }
S.pato = { speed = 2.4, swim = true, build = function(b)
	bird(b, { body = Vector3.new(1, 0.7, 1.4), color = WHITE, belly = rgb(240, 240, 236), head = 0.6, hcolor = rgb(50, 140, 84), beak = Vector3.new(0.32, 0.12, 0.42), leg = 0,
		wing = Vector3.new(0.12, 0.4, 0.9), tipColor = rgb(80, 110, 200), tail = Vector3.new(0.35, 0.25, 0.3), neck = 0.25 })
	b.add(Vector3.new(0.5, 0.1, 0.5), CFrame.new(0, b.by + 0.45, -0.55), WHITE, "head")
end }
S.patito = { speed = 2.6, swim = true, build = function(b)
	bird(b, { body = Vector3.new(0.5, 0.4, 0.6), ball = true, color = rgb(255, 222, 80), head = 0.36, ballHead = true, beak = Vector3.new(0.18, 0.08, 0.2), leg = 0, wing = Vector3.new(0.06, 0.2, 0.35) })
end }

---------------------------------------------------------------- OTOÑO
S.ardilla = { speed = 9, hop = 0.5, hopRate = 9, shy = true, idles = { "stand", "look", "sniff", "scratch" }, build = function(b)
	local c = rgb(196, 110, 56)
	quad(b, { L = 0.9, W = 0.5, H = 0.5, leg = 0.25, color = c, belly = rgb(250, 230, 200), head = Vector3.new(0.48, 0.45, 0.45), cheek = true,
		ears = Vector3.new(0.12, 0.26, 0.08), inner = PINK, earTilt = 0.05, eye = 0.75 })
	-- La cola grande y peluda, en tres tramos.
	local base = CFrame.new(0, 0.55, 0.42)
	for k = 0, 2 do
		local p = b.add(Vector3.new(0.48 - k * 0.04, 0.55, 0.42), base * CFrame.Angles(math.rad(-70 + k * 45), 0, 0) * CFrame.new(0, 0, 0.25 + k * 0.05) * CFrame.new(0, k * 0.35, 0), k == 2 and rgb(220, 140, 80) or c, "tail")
		b.pivotOf[p] = base
	end
	-- Una bellota en las patas.
	b.add(Vector3.new(0.18, 0.2, 0.18), CFrame.new(0, 0.42, -0.62), rgb(150, 100, 50), nil, BALL)
	b.add(Vector3.new(0.2, 0.08, 0.2), CFrame.new(0, 0.53, -0.62), rgb(110, 80, 50))
end }
S.erizo = { speed = 1.6, shy = true, idles = { "sniff", "sleep", "look" }, build = function(b)
	quad(b, { L = 1, W = 0.8, H = 0.6, leg = 0.15, color = rgb(120, 90, 70), head = Vector3.new(0.42, 0.4, 0.5), hcolor = rgb(230, 200, 170), snout = Vector3.new(0.2, 0.18, 0.28),
		scolor = rgb(230, 200, 170), eye = 0.6, cheek = true, ears = Vector3.new(0.12, 0.12, 0.05), earTilt = 0.4 })
	for i = 1, 12 do
		local a = (i % 4 - 1.5) * 0.45
		b.add(Vector3.new(0.1, 0.45, 0.1), CFrame.new(math.sin(a) * 0.35, 0.65 + math.cos(a) * 0.12, (i // 4 - 1) * 0.3 + 0.1) * CFrame.Angles(math.rad(35), 0, -a), (i % 2 == 0) and rgb(80, 60, 50) or rgb(110, 84, 66))
	end
end }
S.oso = { speed = 3, run = 14, idles = { "sit", "sniff", "sleep", "scratch", "look" }, build = function(b)
	local c = rgb(110, 74, 50)
	quad(b, { L = 4, W = 2.4, H = 2.4, leg = 1.3, color = c, chest = true, legW = 0.75, paw = rgb(80, 54, 38), head = Vector3.new(1.6, 1.5, 1.4), snout = Vector3.new(0.8, 0.6, 0.6),
		scolor = rgb(190, 150, 110), ears = Vector3.new(0.5, 0.5, 0.3), inner = rgb(160, 120, 90), earTilt = 0.1, earY = 0.95, tail = Vector3.new(0.4, 0.4, 0.3), mouth = true })
	b.add(Vector3.new(1.2, 1.1, 0.1), CFrame.new(0, b.by - 0.1, -2.02), rgb(150, 110, 80))
end }
S.osezno = { speed = 3.6, idles = { "sit", "jump", "sniff", "sleep", "look" }, follows = true, build = function(b)
	quad(b, { L = 1.6, W = 1, H = 1, leg = 0.55, color = rgb(130, 90, 60), paw = rgb(100, 70, 46), head = Vector3.new(0.9, 0.85, 0.8), snout = Vector3.new(0.4, 0.3, 0.3),
		scolor = rgb(200, 160, 120), ears = Vector3.new(0.3, 0.3, 0.2), inner = rgb(200, 160, 120), earTilt = 0.1, eye = 0.95, cheek = true })
end }
S.jabali = { speed = 4, run = 11, graze = true, idles = { "sniff", "roll", "look", "lie" }, build = function(b)
	quad(b, { L = 2.6, W = 1.2, H = 1.4, leg = 0.7, color = rgb(90, 70, 58), chest = rgb(80, 62, 52), hoof = rgb(40, 34, 32), head = Vector3.new(0.9, 0.9, 1), snout = Vector3.new(0.5, 0.45, 0.4),
		scolor = rgb(70, 54, 46), nostrils = 0.7, ears = Vector3.new(0.25, 0.35, 0.15), inner = rgb(140, 100, 90), tail = Vector3.new(0.12, 0.12, 0.5), back = rgb(60, 46, 40) })
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.1, 0.4, 0.1), b.headCf * CFrame.new(s * 0.3, -0.2, -0.8) * CFrame.Angles(0.4, 0, s * 0.3), WHITE, "head")
	end
end }
S.zorro = { speed = 6, run = 17, shy = true, idles = { "sit", "look", "sniff", "sleep", "scratch" }, build = function(b)
	local o = rgb(240, 132, 60)
	quad(b, { L = 2.2, W = 0.9, H = 0.9, leg = 0.8, color = o, belly = WHITE, chest = WHITE, legColor = rgb(60, 44, 40), head = Vector3.new(0.9, 0.8, 0.8),
		snout = Vector3.new(0.45, 0.35, 0.6), scolor = WHITE, ears = Vector3.new(0.3, 0.5, 0.15), inner = rgb(60, 44, 40), earTilt = 0.05, iris = rgb(200, 140, 40),
		tail = Vector3.new(0.6, 0.6, 1.6), tailTip = WHITE, tailUp = 25 })
end }
S.conejo = { speed = 5, run = 19, hop = 1, hopRate = 7, shy = true, idles = { "sniff", "stand", "look", "sleep" }, build = function(b)
	local fur = rgb(214, 190, 160)
	quad(b, { L = 1.4, W = 0.9, H = 0.9, leg = 0.3, color = fur, belly = rgb(240, 228, 210), head = Vector3.new(0.75, 0.7, 0.7), nose = PINK, cheek = true,
		ears = Vector3.new(0.2, 0.9, 0.22), inner = PINK, earTilt = 0.12, tail = Vector3.new(0.42, 0.42, 0.32), tailColor = WHITE })
end }

---------------------------------------------------------------- BAMBU
S.panda = { speed = 2.2, idles = { "eat", "eat", "sit", "sleep", "roll" }, build = function(b)
	local black = rgb(40, 38, 46)
	quad(b, { L = 3, W = 2, H = 2, leg = 1, color = WHITE, legColor = black, legW = 0.65, head = Vector3.new(1.45, 1.3, 1.2), snout = Vector3.new(0.6, 0.45, 0.35),
		ears = Vector3.new(0.45, 0.45, 0.2), earColor = black, earTilt = 0.1, earY = 0.95, eye = 1.4, cheek = true })
	b.add(Vector3.new(2.06, 0.85, 1), CFrame.new(0, b.by + 0.2, -0.7), black)
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.42, 0.46, 0.06), b.headCf * CFrame.new(s * 0.4, 0.1, -0.6) * CFrame.Angles(0, 0, s * 0.3), black, "head")
	end
	-- Una caña de bambu con hojas, para mordisquear.
	b.add(Vector3.new(0.16, 1.6, 0.16), b.headCf * CFrame.new(0.5, -0.4, -0.8) * CFrame.Angles(0, 0, 0.9), rgb(120, 190, 90), "head")
	b.add(Vector3.new(0.5, 0.05, 0.2), b.headCf * CFrame.new(1.05, 0, -0.8) * CFrame.Angles(0, 0, 0.5), rgb(90, 170, 80), "head")
end }
S.pandita = { speed = 2.8, follows = true, idles = { "sit", "roll", "jump", "sleep" }, build = function(b)
	local black = rgb(40, 38, 46)
	quad(b, { L = 1.4, W = 1, H = 1, leg = 0.5, color = WHITE, legColor = black, head = Vector3.new(0.9, 0.85, 0.75), ears = Vector3.new(0.3, 0.3, 0.15), earColor = black, eye = 1.1, cheek = true })
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.26, 0.28, 0.05), b.headCf * CFrame.new(s * 0.24, 0.08, -0.39), black, "head")
	end
end }
S.grulla = { speed = 1.8, graze = true, shy = true, idles = { "peck", "look", "flap", "stand1" }, build = function(b)
	local black = rgb(40, 38, 46)
	bird(b, { body = Vector3.new(1, 1.1, 1.8), color = WHITE, head = 0.45, hcolor = black, beak = Vector3.new(0.12, 0.12, 0.8), bcolor = rgb(200, 180, 120), leg = 2.4,
		legColor = black, wing = Vector3.new(0.15, 0.7, 1.4), tipColor = black, tail = Vector3.new(0.6, 0.5, 0.6), tailColor = black, neck = 1.6, neckColor = black })
	b.add(Vector3.new(0.3, 0.12, 0.3), b.headCf * CFrame.new(0, 0.28, 0), rgb(230, 50, 50), "head")
end }
S.koi = { speed = 3, swim = true, noPet = true, build = function(b)
	local c = ({ rgb(255, 120, 40), WHITE, rgb(255, 200, 60) })[math.random(1, 3)]
	b.add(Vector3.new(0.7, 0.45, 1.6), CFrame.new(0, 0, 0), c, "seg")
	b.index[b.parts[1]] = 1
	local mid = b.add(Vector3.new(0.5, 0.36, 0.8), CFrame.new(0, 0, 1), c, "seg")
	b.index[mid] = 2
	local fin = b.add(Vector3.new(0.05, 0.7, 0.6), CFrame.new(0, 0, 1.6), c, "seg")
	b.index[fin] = 3
	b.add(Vector3.new(0.4, 0.2, 0.5), CFrame.new(0.2, 0.18, -0.2), rgb(255, 60, 40))
	b.add(Vector3.new(0.3, 0.15, 0.4), CFrame.new(-0.15, 0.18, 0.4), WHITE)
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.05, 0.1, 0.1), CFrame.new(s * 0.36, 0.08, -0.6), EYE)
	end
	b.main = b.parts[1]
end }
S.ciervo = { speed = 4, run = 14, graze = true, shy = true, idles = HOOVED, build = function(b)
	quad(b, { L = 3, W = 1.3, H = 1.3, leg = 1.7, color = rgb(196, 130, 80), belly = rgb(250, 236, 214), legColor = rgb(160, 104, 66), hoof = rgb(60, 46, 40), head = Vector3.new(0.75, 0.75, 1.1),
		neck = { 1.3, 55, 0.6 }, snout = Vector3.new(0.45, 0.4, 0.35), scolor = rgb(176, 116, 72), ears = Vector3.new(0.3, 0.45, 0.12), inner = PINK, earTilt = 0.6, tail = Vector3.new(0.35, 0.45, 0.3), tailColor = WHITE,
		spots = { { 1, 0.3, -0.8, 0.28 }, { 1, 0.35, 0, 0.3 }, { 1, 0.25, 0.8, 0.28 }, { -1, 0.3, -0.6, 0.28 }, { -1, 0.35, 0.3, 0.3 }, { -1, 0.25, 1, 0.26 } }, spotColor = WHITE })
	for _, s in ipairs({ -1, 1 }) do
		local antler = b.add(Vector3.new(0.12, 1, 0.12), b.headCf * CFrame.new(s * 0.25, 0.85, 0.1) * CFrame.Angles(0, 0, -s * 0.35), rgb(236, 220, 190), "head")
		b.add(Vector3.new(0.1, 0.5, 0.1), antler.CFrame * CFrame.new(0, 0.15, 0) * CFrame.Angles(0.8, 0, 0) * CFrame.new(0, 0.25, 0), rgb(236, 220, 190), "head")
	end
end }
S.tanuki = { speed = 3.4, curious = true, idles = MAMMAL, build = function(b)
	quad(b, { L = 1.6, W = 1, H = 1, leg = 0.45, color = rgb(150, 120, 90), paw = rgb(60, 50, 44), head = Vector3.new(0.9, 0.78, 0.75), snout = Vector3.new(0.35, 0.3, 0.35),
		scolor = rgb(230, 210, 180), ears = Vector3.new(0.25, 0.25, 0.12), inner = rgb(60, 50, 44), tail = Vector3.new(0.55, 0.55, 1), tailTip = rgb(60, 50, 44), tailUp = -10 })
	b.add(Vector3.new(0.92, 0.24, 0.05), b.headCf * CFrame.new(0, 0.12, -0.39), rgb(50, 44, 40), "head")
end }

---------------------------------------------------------------- SELVA
S.mono = { speed = 4, leap = true, curious = true, idles = { "sit", "scratch", "look", "jump" }, build = function(b)
	local c, face = rgb(140, 92, 60), rgb(240, 210, 170)
	quad(b, { L = 1.1, W = 0.9, H = 1.2, leg = 0.7, color = c, belly = face, head = Vector3.new(0.85, 0.85, 0.7), snout = Vector3.new(0.55, 0.42, 0.22), scolor = face, mouth = true,
		ears = Vector3.new(0.32, 0.32, 0.1), earColor = face, earTilt = 1.45, earY = 0.2 })
	local base = CFrame.new(0, 1.2, 0.5)
	for k = 0, 2 do
		local p = b.add(Vector3.new(0.16, 0.16, 0.7), base * CFrame.Angles(math.rad(-30 - k * 35), 0, 0) * CFrame.new(0, 0, 0.35 + k * 0.6), c, "tail")
		b.pivotOf[p] = base
	end
end }
S.tucan = { speed = 9, fly = true, noPet = true, build = function(b)
	bird(b, { body = Vector3.new(0.7, 0.7, 1.2), color = rgb(30, 30, 36), belly = rgb(255, 230, 80), head = 0.55, beak = Vector3.new(0.3, 0.38, 0.95), bcolor = rgb(255, 150, 30), leg = 0,
		wing = Vector3.new(1.2, 0.1, 0.7), tail = Vector3.new(0.4, 0.15, 0.6) })
end }
S.loro = { speed = 10, fly = true, noPet = true, build = function(b)
	local c = ({ rgb(230, 50, 50), rgb(40, 180, 90), rgb(50, 130, 230) })[math.random(1, 3)]
	bird(b, { body = Vector3.new(0.6, 0.6, 1.1), color = c, head = 0.5, beak = Vector3.new(0.25, 0.28, 0.25), bcolor = rgb(240, 230, 200), leg = 0,
		wing = Vector3.new(1.1, 0.1, 0.6), wingColor = rgb(255, 210, 50), tipColor = rgb(50, 130, 230), tail = Vector3.new(0.25, 0.1, 1), tailColor = rgb(50, 130, 230) })
end }
S.rana = { speed = 3, hop = 1.2, hopRate = 5, shy = true, idles = { "look", "jump", "sit" }, build = function(b)
	local g = rgb(90, 200, 90)
	quad(b, { L = 0.8, W = 0.8, H = 0.45, leg = 0.15, color = g, belly = rgb(220, 240, 150), head = Vector3.new(0.75, 0.4, 0.45), nose = false, mouth = false, eye = 0.9, eyeY = 0.9, cheek = true,
		spots = { { 1, 0.1, 0, 0.18 }, { -1, 0.05, 0.15, 0.15 } }, spotColor = rgb(60, 150, 60) })
	b.add(Vector3.new(0.5, 0.04, 0.05), b.headCf * CFrame.new(0, -0.12, -0.24), rgb(40, 100, 40), "head")
end }
S.tortuga = { speed = 0.9, idles = { "sleep", "look" }, build = function(b)
	quad(b, { L = 1.4, W = 1.1, H = 0.35, leg = 0.25, color = rgb(120, 170, 90), head = Vector3.new(0.42, 0.38, 0.5), eye = 0.6, cheek = true })
	b.add(Vector3.new(1.3, 0.65, 1.5), CFrame.new(0, 0.7, 0.05), rgb(110, 84, 50), nil, BALL)
	for i = 0, 4 do
		local a = i / 5 * math.pi * 2
		b.add(Vector3.new(0.3, 0.06, 0.3), CFrame.new(math.cos(a) * 0.35, 1.02, math.sin(a) * 0.4) * CFrame.Angles(0, a, 0), rgb(150, 120, 70))
	end
	b.add(Vector3.new(0.35, 0.06, 0.35), CFrame.new(0, 1.04, 0), rgb(150, 120, 70))
end }
S.capibara = { speed = 2, graze = true, curious = true, idles = { "sit", "lie", "sleep", "look" }, build = function(b)
	quad(b, { L = 2.2, W = 1.3, H = 1.2, leg = 0.5, color = rgb(160, 110, 70), head = Vector3.new(0.9, 0.85, 1.1), snout = Vector3.new(0.75, 0.6, 0.3), scolor = rgb(120, 84, 56), nostrils = 0.6,
		ears = Vector3.new(0.2, 0.2, 0.1), eye = 0.8 })
	-- Siempre con un pajarito encima (son famosos por eso).
	b.add(Vector3.new(0.3, 0.3, 0.4), CFrame.new(0, b.by + 0.75, 0.1), rgb(255, 200, 60), nil, BALL)
	b.add(Vector3.new(0.08, 0.06, 0.12), CFrame.new(0, b.by + 0.78, -0.12), rgb(255, 150, 40))
end }
S.jaguar = { speed = 4, run = 16, idles = { "sit", "lie", "sleep", "scratch", "look" }, build = function(b)
	quad(b, { L = 2.8, W = 1.1, H = 1.1, leg = 1, color = rgb(240, 190, 80), belly = rgb(250, 236, 200), paw = rgb(250, 236, 200), head = Vector3.new(1, 0.9, 0.9), snout = Vector3.new(0.5, 0.35, 0.3),
		scolor = rgb(250, 236, 200), nose = PINK, ears = Vector3.new(0.25, 0.25, 0.1), inner = rgb(60, 44, 40), tail = Vector3.new(0.22, 0.22, 2), tailTip = rgb(60, 44, 40), tailUp = -10,
		iris = rgb(200, 180, 40), spots = { { 1, 0.2, -0.9, 0.25 }, { 1, -0.1, -0.2, 0.25 }, { 1, 0.25, 0.5, 0.22 }, { 1, 0, 1.1, 0.25 }, { -1, 0.15, -0.8, 0.25 }, { -1, -0.1, 0, 0.22 }, { -1, 0.25, 0.7, 0.25 } }, spotColor = rgb(60, 44, 40) })
end }
S.mariposa = { speed = 3, fly = true, small = true, noPet = true, build = function(b)
	local c = ({ rgb(255, 120, 200), rgb(120, 200, 255), rgb(255, 210, 60), rgb(180, 120, 255) })[math.random(1, 4)]
	b.add(Vector3.new(0.08, 0.08, 0.4), CFrame.new(), rgb(40, 38, 46))
	for _, s in ipairs({ -1, 1 }) do
		-- Las antenas, con su bolita.
		b.add(Vector3.new(0.02, 0.02, 0.3), CFrame.new(s * 0.05, 0.08, -0.32) * CFrame.Angles(0.5, s * 0.3, 0), rgb(40, 38, 46))
		b.add(Vector3.new(0.05, 0.05, 0.05), CFrame.new(s * 0.09, 0.16, -0.45), rgb(40, 38, 46), nil, BALL)
		local pivot = CFrame.new(s * 0.04, 0, 0)
		local w = b.add(Vector3.new(0.5, 0.04, 0.45), CFrame.new(s * 0.27, 0, -0.05), c, "wing", nil, nil, s)
		b.pivotOf[w] = pivot
		local w2 = b.add(Vector3.new(0.35, 0.04, 0.3), CFrame.new(s * 0.2, 0, 0.25), c:Lerp(WHITE, 0.3), "wing", nil, nil, s)
		b.pivotOf[w2] = pivot
	end
end }

---------------------------------------------------------------- OESTE
S.mustang = { speed = 5, run = 18, graze = true, idles = HOOVED, build = function(b)
	local c, mane = rgb(196, 150, 100), rgb(90, 64, 44)
	quad(b, { L = 4, W = 1.5, H = 1.8, leg = 2.4, color = c, chest = true, legColor = rgb(170, 126, 84), hoof = rgb(46, 36, 32), footH = 0.35,
		head = Vector3.new(0.9, 0.95, 1.5), neck = { 1.9, 52, 0.9 }, mane = mane, snout = Vector3.new(0.75, 0.65, 0.55), scolor = rgb(170, 126, 84), nostrils = 0.8,
		ears = Vector3.new(0.2, 0.45, 0.2), inner = rgb(120, 90, 60), earTilt = 0.1, tail = Vector3.new(0.45, 0.5, 1.9), tailColor = mane, tailUp = -40,
		spots = { { 1, 0.3, 0.9, 0.7 }, { -1, 0.1, 1.1, 0.6 } }, spotColor = WHITE })
	b.add(Vector3.new(0.5, 0.6, 0.3), b.headCf * CFrame.new(0, 0.5, -0.35) * CFrame.Angles(0.4, 0, 0), mane, "head")
end }
S.longhorn = { speed = 3, graze = true, idles = HOOVED, build = function(b)
	quad(b, { L = 4.2, W = 2, H = 2, leg = 1.6, color = rgb(200, 120, 70), chest = true, belly = rgb(240, 220, 200), hoof = rgb(60, 46, 40), head = Vector3.new(1.3, 1.2, 1.5),
		snout = Vector3.new(1.1, 0.6, 0.4), scolor = rgb(230, 200, 170), nostrils = 1, ears = Vector3.new(0.5, 0.25, 0.3), earTilt = 1.2, earY = 0.6,
		tail = Vector3.new(0.16, 0.16, 1.6), tailTip = rgb(90, 60, 40), tailUp = -45, spots = { { 1, 0.3, 0.5, 1.2 }, { -1, 0.2, -0.6, 1 } }, spotColor = WHITE })
	for _, s in ipairs({ -1, 1 }) do
		local horn = b.add(Vector3.new(1.6, 0.2, 0.2), b.headCf * CFrame.new(s * 1.2, 0.55, 0) * CFrame.Angles(0, 0, s * 0.2), rgb(240, 230, 210), "head")
		b.add(Vector3.new(0.5, 0.16, 0.16), horn.CFrame * CFrame.new(s * 0.9, 0.12, 0) * CFrame.Angles(0, 0, s * 0.7), rgb(70, 60, 50), "head")
	end
end }
S.buitre = { speed = 12, fly = true, noPet = true, build = function(b)
	bird(b, { body = Vector3.new(1, 0.8, 1.8), color = rgb(60, 50, 50), head = 0.5, hcolor = rgb(230, 160, 150), beak = Vector3.new(0.2, 0.25, 0.4), bcolor = rgb(240, 230, 200), leg = 0,
		wing = Vector3.new(3, 0.12, 1.2), tipColor = rgb(30, 26, 26), tail = Vector3.new(0.9, 0.12, 0.8) })
	b.add(Vector3.new(0.8, 0.3, 0.5), CFrame.new(0, b.by + 0.45, -0.7), WHITE)
end }
S.coyote = { speed = 5, run = 17, shy = true, idles = { "sit", "look", "sniff", "howl" }, build = function(b)
	quad(b, { L = 2.3, W = 0.9, H = 0.9, leg = 0.9, color = rgb(170, 140, 110), belly = rgb(230, 214, 190), chest = rgb(220, 200, 176), head = Vector3.new(0.85, 0.8, 0.8),
		snout = Vector3.new(0.4, 0.35, 0.6), scolor = rgb(220, 200, 176), ears = Vector3.new(0.3, 0.5, 0.15), inner = rgb(90, 70, 60), earTilt = 0.05, iris = rgb(200, 160, 50),
		tail = Vector3.new(0.45, 0.45, 1.4), tailTip = rgb(60, 50, 44), tailUp = -30 })
end }
S.correcaminos = { speed = 6, run = 20, shy = true, idles = { "look", "peck" }, build = function(b)
	bird(b, { body = Vector3.new(0.6, 0.6, 1.3), color = rgb(100, 90, 140), belly = rgb(220, 210, 230), head = 0.5, beak = Vector3.new(0.12, 0.12, 0.6), bcolor = rgb(240, 170, 60), leg = 0.9,
		wing = Vector3.new(0.1, 0.4, 0.8), tail = Vector3.new(0.22, 0.22, 1.4), neck = 0.4, crest = rgb(70, 60, 120), crestSize = Vector3.new(0.12, 0.55, 0.4) })
end }
S.serpiente = { speed = 2.2, snake = true, noPet = true, build = function(b)
	for i = 0, 6 do
		local p = b.add(Vector3.new(0.45 - i * 0.03, 0.35, 0.8), CFrame.new(0, 0.18, i * 0.7), i % 2 == 0 and rgb(130, 160, 70) or rgb(200, 180, 90), "seg")
		b.index[p] = i + 1
	end
	local head = b.add(Vector3.new(0.6, 0.4, 0.6), CFrame.new(0, 0.2, -0.6), rgb(130, 160, 70))
	b.main = head
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.1, 0.1, 0.05), CFrame.new(s * 0.2, 0.36, -0.88), rgb(255, 220, 60))
	end
	b.add(Vector3.new(0.06, 0.04, 0.4), CFrame.new(0, 0.15, -1.05), rgb(230, 60, 80))
end }
S.armadillo = { speed = 2.2, shy = true, idles = { "sniff", "roll", "look" }, build = function(b)
	quad(b, { L = 1.3, W = 0.8, H = 0.6, leg = 0.25, color = rgb(170, 150, 130), head = Vector3.new(0.4, 0.4, 0.6), snout = Vector3.new(0.18, 0.18, 0.4), ears = Vector3.new(0.15, 0.25, 0.08), inner = PINK,
		tail = Vector3.new(0.15, 0.15, 0.8), eye = 0.6 })
	for i = -2, 2 do
		b.add(Vector3.new(0.9, 0.18, 0.22), CFrame.new(0, 0.86, i * 0.25), i % 2 == 0 and rgb(140, 120, 104) or rgb(160, 140, 122))
	end
end }
S.rodadora = { speed = 7, roll = true, noPet = true, build = function(b)
	local core = b.add(Vector3.new(1.6, 1.6, 1.6), CFrame.new(), rgb(170, 140, 90), nil, BALL)
	core.Transparency = 0.6
	for i = 0, 7 do
		b.add(Vector3.new(0.12, 0.12, 2.4), CFrame.Angles(i * 0.55, i * 1.1, i * 0.3), i % 2 == 0 and rgb(190, 160, 110) or rgb(160, 130, 90), "seg")
	end
end }

---------------------------------------------------------------- DESIERTO
S.camello = { speed = 2.8, graze = true, idles = { "look", "lie", "sleep", "chew" }, build = function(b)
	local c = rgb(214, 170, 110)
	quad(b, { L = 3.4, W = 1.4, H = 1.6, leg = 2.6, color = c, hoof = rgb(150, 110, 70), head = Vector3.new(0.7, 0.7, 1.3), neck = { 2, 35, 0.7 }, snout = Vector3.new(0.6, 0.45, 0.4),
		nostrils = 0.6, mouth = true, ears = Vector3.new(0.15, 0.25, 0.1), tail = Vector3.new(0.15, 0.15, 1), tailTip = rgb(120, 90, 60), tailUp = -50, eye = 1.1 })
	b.add(Vector3.new(1.2, 1.25, 1.4), CFrame.new(0, b.by + 1, 0.2), c, nil, BALL)
	b.add(Vector3.new(1.55, 0.3, 1.8), CFrame.new(0, b.by + 0.85, 0.2), rgb(200, 60, 60), nil, nil, Enum.Material.Fabric)
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.05, 0.5, 1.6), CFrame.new(s * 0.78, b.by + 0.55, 0.2), rgb(255, 200, 60), nil, nil, Enum.Material.Fabric)
		for k = -1, 1 do
			b.add(Vector3.new(0.12, 0.3, 0.12), CFrame.new(s * 0.8, b.by + 0.15, 0.2 + k * 0.5), rgb(60, 120, 200))
		end
	end
end }
S.camellito = { speed = 3, follows = true, idles = { "look", "jump", "sit" }, build = function(b)
	local c = rgb(230, 196, 140)
	quad(b, { L = 1.7, W = 0.8, H = 0.9, leg = 1.5, color = c, hoof = rgb(170, 130, 90), head = Vector3.new(0.5, 0.5, 0.8), neck = { 1.1, 40, 0.42 }, snout = Vector3.new(0.4, 0.3, 0.26),
		ears = Vector3.new(0.1, 0.18, 0.08), tail = Vector3.new(0.1, 0.1, 0.5), tailUp = -40, eye = 1.1, cheek = true })
	b.add(Vector3.new(0.6, 0.6, 0.7), CFrame.new(0, b.by + 0.5, 0.1), c, nil, BALL)
end }
S.escorpion = { speed = 2, noPet = true, idles = { "look" }, build = function(b)
	local c = rgb(60, 40, 40)
	quad(b, { L = 0.9, W = 0.6, H = 0.25, leg = 0.12, color = c, head = Vector3.new(0.4, 0.2, 0.3), eye = 0.45, nose = false })
	local base = CFrame.new(0, 0.3, 0.45)
	for i = 0, 3 do
		local p = b.add(Vector3.new(0.16, 0.16, 0.4), base * CFrame.Angles(math.rad(-40 - i * 30), 0, 0) * CFrame.new(0, 0, 0.2 + i * 0.32), i == 3 and rgb(220, 60, 60) or c, "tail")
		b.pivotOf[p] = base
	end
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.12, 0.1, 0.4), CFrame.new(s * 0.3, 0.2, -0.6) * CFrame.Angles(0, s * 0.4, 0), c, "head")
		b.add(Vector3.new(0.25, 0.14, 0.25), CFrame.new(s * 0.42, 0.2, -0.85), c, "head")
	end
end }
S.lagartija = { speed = 8, shy = true, idles = { "look", "pushup" }, build = function(b)
	quad(b, { L = 0.9, W = 0.35, H = 0.2, leg = 0.12, color = rgb(120, 170, 110), head = Vector3.new(0.3, 0.2, 0.35), eye = 0.45, nose = false, back = rgb(90, 140, 90),
		tail = Vector3.new(0.12, 0.1, 1), tailTip = rgb(90, 140, 90) })
end }
S.fenec = { speed = 5, run = 14, shy = true, idles = { "sit", "look", "sleep", "scratch" }, build = function(b)
	quad(b, { L = 1.2, W = 0.6, H = 0.6, leg = 0.5, color = rgb(240, 214, 160), belly = WHITE, head = Vector3.new(0.62, 0.55, 0.55), snout = Vector3.new(0.25, 0.22, 0.35), cheek = true,
		ears = Vector3.new(0.38, 0.85, 0.12), inner = PINK, earTilt = 0.35, earColor = rgb(240, 214, 160), tail = Vector3.new(0.35, 0.35, 0.9), tailTip = rgb(120, 90, 60) })
end }
S.suricata = { speed = 5, shy = true, idles = { "stand", "stand", "look", "sniff" }, build = function(b)
	quad(b, { L = 1, W = 0.45, H = 0.45, leg = 0.3, color = rgb(214, 180, 130), belly = rgb(240, 220, 180), head = Vector3.new(0.4, 0.42, 0.45), snout = Vector3.new(0.2, 0.2, 0.25),
		scolor = rgb(200, 166, 120), tail = Vector3.new(0.12, 0.12, 0.8), tailTip = rgb(60, 44, 40), tailUp = -20, ears = Vector3.new(0.1, 0.1, 0.05) })
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.13, 0.13, 0.04), b.headCf * CFrame.new(s * 0.12, 0.08, -0.23), rgb(60, 44, 40), "head")
	end
end }

---------------------------------------------------------------- SABANA
S.jirafa = { speed = 2.6, graze = true, curious = true, idles = { "look", "chew", "sniff" }, build = function(b)
	local spot = rgb(170, 110, 60)
	quad(b, { L = 3, W = 1.4, H = 1.6, leg = 3.6, color = rgb(240, 196, 100), hoof = rgb(80, 60, 50), head = Vector3.new(0.7, 0.7, 1.2), neck = { 5, 70, 0.6 }, mane = spot,
		snout = Vector3.new(0.5, 0.42, 0.4), scolor = rgb(230, 200, 150), nostrils = 0.5, ears = Vector3.new(0.15, 0.28, 0.1), earTilt = 1, tail = Vector3.new(0.15, 0.15, 1.5), tailTip = rgb(60, 40, 30), tailUp = -50,
		spots = { { 1, 0.4, -1, 0.5 }, { 1, -0.2, -0.3, 0.45 }, { 1, 0.3, 0.4, 0.5 }, { 1, -0.3, 1, 0.45 }, { -1, 0.3, -0.9, 0.5 }, { -1, -0.25, -0.1, 0.45 }, { -1, 0.35, 0.6, 0.5 }, { -1, -0.2, 1.1, 0.4 } }, spotColor = spot })
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.12, 0.4, 0.12), b.headCf * CFrame.new(s * 0.18, 0.5, 0.2), spot, "head")
		b.add(Vector3.new(0.16, 0.12, 0.16), b.headCf * CFrame.new(s * 0.18, 0.72, 0.2), rgb(60, 40, 30), "head")
	end
end }
S.elefante = { speed = 2.4, graze = true, idles = { "look", "spray", "sniff", "flapEars" }, build = function(b)
	local c = rgb(160, 160, 170)
	quad(b, { L = 5, W = 3, H = 3, leg = 2.2, color = c, chest = true, legW = 0.95, paw = rgb(220, 214, 200), footH = 0.25, head = Vector3.new(2, 2, 1.6), nose = false,
		ears = Vector3.new(1.7, 1.9, 0.2), inner = rgb(220, 170, 176), earTilt = 1.25, earY = 0.2, tail = Vector3.new(0.2, 0.2, 1.2), tailTip = rgb(70, 70, 76), tailUp = -60, eye = 1.3 })
	for i = 0, 3 do
		b.add(Vector3.new(0.6 - i * 0.07, 0.8, 0.6 - i * 0.07), b.headCf * CFrame.new(0, -0.9 - i * 0.7, -0.9 - i * 0.12), c, "head")
	end
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.2, 0.2, 1.1), b.headCf * CFrame.new(s * 0.55, -0.7, -1) * CFrame.Angles(0.4, 0, 0), WHITE, "head")
	end
end }
S.elefantito = { speed = 2.8, follows = true, idles = { "jump", "spray", "sit", "sleep" }, build = function(b)
	local c = rgb(176, 176, 186)
	quad(b, { L = 2.4, W = 1.5, H = 1.5, leg = 1.1, color = c, legW = 0.5, paw = rgb(230, 224, 210), head = Vector3.new(1.15, 1.1, 0.9), nose = false,
		ears = Vector3.new(0.85, 0.95, 0.12), inner = rgb(230, 180, 186), earTilt = 1.25, earY = 0.2, eye = 1.2, cheek = true })
	for i = 0, 2 do
		b.add(Vector3.new(0.32, 0.45, 0.32), b.headCf * CFrame.new(0, -0.5 - i * 0.4, -0.5), c, "head")
	end
end }
S.cebra = { speed = 4, run = 18, graze = true, shy = true, idles = HOOVED, build = function(b)
	local black = rgb(40, 38, 46)
	quad(b, { L = 3.4, W = 1.3, H = 1.5, leg = 2, color = WHITE, legColor = rgb(240, 240, 240), hoof = black, head = Vector3.new(0.8, 0.8, 1.4), neck = { 1.4, 50, 0.7 }, mane = black,
		snout = Vector3.new(0.65, 0.5, 0.4), scolor = black, nostrils = 0.6, ears = Vector3.new(0.2, 0.45, 0.15), inner = black, tail = Vector3.new(0.2, 0.2, 1.3), tailTip = black, tailUp = -40 })
	for i = 1, 7 do
		b.add(Vector3.new(1.34, 1.54, 0.18), CFrame.new(0, b.by, (i - 4) * 0.45), black)
	end
	for i = 1, 3 do
		b.add(Vector3.new(0.82, 0.1, 0.82), b.headCf * CFrame.new(0, 0.42 - i * 0.22, 0.1), black, "head")
	end
	for i = 1, 3 do
		for _, x in ipairs({ -0.42, 0.42 }) do
			for _, z in ipairs({ -1.19, 1.19 }) do
				local p = b.add(Vector3.new(0.38, 0.12, 0.38), CFrame.new(x, 0.5 + i * 0.4, z), black, "leg")
				b.pivotOf[p], b.index[p] = CFrame.new(x, 2, z), (z < 0 and 1 or 3) + (x > 0 and 1 or 0)
			end
		end
	end
end }
S.leona = { speed = 4, run = 16, idles = { "sit", "lie", "sleep", "scratch", "look" }, build = function(b)
	quad(b, { L = 3, W = 1.2, H = 1.2, leg = 1.2, color = rgb(222, 176, 110), belly = rgb(240, 214, 170), paw = rgb(240, 214, 170), head = Vector3.new(1, 0.95, 1), snout = Vector3.new(0.5, 0.4, 0.3),
		scolor = rgb(240, 214, 170), nose = PINK, mouth = true, ears = Vector3.new(0.25, 0.25, 0.1), inner = rgb(140, 100, 70), tail = Vector3.new(0.2, 0.2, 2), tailTip = rgb(110, 70, 40), tailUp = -20, iris = rgb(200, 160, 40) })
end }
S.leon = { speed = 3, idles = { "lie", "sleep", "sleep", "roar", "look" }, build = function(b)
	local mane = rgb(150, 90, 50)
	quad(b, { L = 3.2, W = 1.4, H = 1.4, leg = 1.3, color = rgb(222, 176, 110), belly = rgb(240, 214, 170), paw = rgb(240, 214, 170), head = Vector3.new(1.1, 1, 1.1), snout = Vector3.new(0.55, 0.45, 0.3),
		scolor = rgb(240, 214, 170), nose = PINK, mouth = true, ears = Vector3.new(0.25, 0.25, 0.1), mane = mane, tail = Vector3.new(0.2, 0.2, 2), tailTip = mane, tailUp = -20, iris = rgb(200, 160, 40) })
	b.add(Vector3.new(1.9, 1.9, 0.8), b.headCf * CFrame.new(0, 0, 0.5), mane:Lerp(rgb(0, 0, 0), 0.1), "head")
	b.add(Vector3.new(1.5, 0.9, 1.2), CFrame.new(0, b.by + 0.3, -1.1), mane)
end }
S.nu = { speed = 4, run = 15, graze = true, idles = HOOVED, build = function(b)
	quad(b, { L = 3.2, W = 1.3, H = 1.6, leg = 1.6, color = rgb(110, 100, 100), chest = rgb(90, 84, 84), hoof = rgb(40, 36, 36), head = Vector3.new(0.8, 0.9, 1.4), snout = Vector3.new(0.7, 0.5, 0.4),
		scolor = rgb(60, 56, 56), nostrils = 0.6, ears = Vector3.new(0.35, 0.15, 0.15), earTilt = 1.2, mane = rgb(50, 46, 46), tail = Vector3.new(0.2, 0.2, 1.3), tailTip = rgb(40, 36, 36), tailUp = -40 })
	for _, s in ipairs({ -1, 1 }) do
		local horn = b.add(Vector3.new(0.7, 0.18, 0.18), b.headCf * CFrame.new(s * 0.55, 0.55, 0.2) * CFrame.Angles(0, 0, s * 0.5), rgb(60, 56, 56), "head")
		b.add(Vector3.new(0.14, 0.4, 0.14), horn.CFrame * CFrame.new(s * 0.32, 0.2, 0), rgb(60, 56, 56), "head")
	end
	b.add(Vector3.new(0.3, 0.5, 0.2), b.tipCf * CFrame.new(0, -0.4, 0.15), rgb(50, 46, 46), "head")
end }
S.avestruz = { speed = 4, run = 18, shy = true, idles = { "look", "peck", "flap" }, build = function(b)
	bird(b, { body = Vector3.new(1.6, 1.4, 2), color = rgb(40, 38, 46), head = 0.5, hcolor = rgb(230, 200, 190), beak = Vector3.new(0.25, 0.15, 0.4), bcolor = rgb(240, 200, 150),
		leg = 2.8, legColor = rgb(240, 200, 180), wing = Vector3.new(0.2, 0.8, 1.2), wingColor = WHITE, tipColor = rgb(240, 240, 240), tail = Vector3.new(1, 0.6, 0.5), tailColor = WHITE, neck = 2.2, neckColor = rgb(230, 200, 190) })
end }
S.rinoceronte = { speed = 2.4, graze = true, idles = { "look", "lie", "sleep", "sniff" }, build = function(b)
	local c = rgb(150, 146, 150)
	quad(b, { L = 4.4, W = 2.4, H = 2.2, leg = 1.3, color = c, chest = true, legW = 0.75, paw = rgb(110, 106, 110), head = Vector3.new(1.4, 1.3, 1.9), nose = false,
		ears = Vector3.new(0.3, 0.45, 0.2), inner = PINK, tail = Vector3.new(0.18, 0.18, 0.8), tailTip = rgb(60, 56, 60), tailUp = -50, eye = 0.8 })
	b.add(Vector3.new(0.45, 1.1, 0.45), b.headCf * CFrame.new(0, 0.6, -0.8) * CFrame.Angles(-0.3, 0, 0), rgb(220, 214, 200), "head")
	b.add(Vector3.new(0.3, 0.5, 0.3), b.headCf * CFrame.new(0, 0.7, -0.2) * CFrame.Angles(-0.2, 0, 0), rgb(220, 214, 200), "head")
	-- Con su pajarito picabueyes encima.
	b.add(Vector3.new(0.35, 0.3, 0.5), CFrame.new(0.3, b.by + 1.25, 0.6), rgb(150, 110, 70), nil, BALL)
	b.add(Vector3.new(0.08, 0.08, 0.2), CFrame.new(0.3, b.by + 1.3, 0.3), rgb(240, 60, 50))
end }

---------------------------------------------------------------- INVIERNO
S.pinguino = { speed = 2, waddle = true, curious = true, idles = { "look", "flap", "sleep" }, build = function(b)
	local black = rgb(36, 36, 46)
	b.add(Vector3.new(1, 1.6, 0.9), CFrame.new(0, 1, 0), black)
	b.add(Vector3.new(0.8, 1.25, 0.1), CFrame.new(0, 0.9, -0.46), WHITE)
	local headCf = CFrame.new(0, 2.05, -0.05)
	b.add(Vector3.new(0.78, 0.62, 0.72), headCf, black, "head")
	b.add(Vector3.new(0.6, 0.35, 0.08), headCf * CFrame.new(0, -0.08, -0.36), WHITE, "head")
	b.add(Vector3.new(0.25, 0.15, 0.35), headCf * CFrame.new(0, -0.08, -0.52), rgb(255, 170, 50), "head")
	b.add(Vector3.new(0.5, 0.25, 0.08), CFrame.new(0, 1.62, -0.47), rgb(255, 196, 60))
	eyes(b, headCf, 0.2, 0.08, 0.4, 0.8)
	for _, s in ipairs({ -1, 1 }) do
		local pivot = CFrame.new(s * 0.5, 1.6, 0)
		local w = b.add(Vector3.new(0.12, 1, 0.5), CFrame.new(s * 0.56, 1.1, 0), black, "wing", nil, nil, s)
		b.pivotOf[w] = CFrame.new(s * 0.5, 1.6, 0) * CFrame.Angles(0, 0, 0)
		local l = b.add(Vector3.new(0.3, 0.15, 0.45), CFrame.new(s * 0.22, 0.1, -0.1), rgb(255, 170, 50), "leg")
		b.pivotOf[l], b.index[l] = CFrame.new(s * 0.22, 0.2, -0.1), s == -1 and 1 or 2
		local _ = pivot
	end
	b.pivot = CFrame.new(0, 1.8, 0)
	b.legH = 0.2
	b.len = 0.9
end }
S.osopolar = { speed = 3, run = 13, idles = { "sit", "sniff", "sleep", "look", "roll" }, build = function(b)
	quad(b, { L = 4.4, W = 2.4, H = 2.4, leg = 1.4, color = rgb(246, 246, 240), chest = true, legW = 0.75, paw = rgb(230, 230, 222), head = Vector3.new(1.4, 1.3, 1.6),
		snout = Vector3.new(0.7, 0.55, 0.6), ears = Vector3.new(0.4, 0.35, 0.2), inner = rgb(200, 200, 200), earTilt = 0.1, earY = 0.95, tail = Vector3.new(0.4, 0.4, 0.3), mouth = true })
end }
S.oseznopolar = { speed = 3.6, follows = true, idles = { "sit", "jump", "roll", "sleep" }, build = function(b)
	quad(b, { L = 1.7, W = 1.1, H = 1.1, leg = 0.6, color = rgb(250, 250, 246), paw = rgb(234, 234, 228), head = Vector3.new(0.9, 0.85, 0.8), snout = Vector3.new(0.35, 0.3, 0.3),
		ears = Vector3.new(0.25, 0.25, 0.15), inner = rgb(210, 210, 210), earTilt = 0.1, cheek = true, eye = 0.95 })
end }
S.foca = { speed = 1.2, curious = true, idles = { "clap", "sleep", "look" }, build = function(b)
	b.add(Vector3.new(1.4, 1.1, 2.6), CFrame.new(0, 0.55, 0), rgb(140, 150, 166), nil, BALL)
	for i = 1, 5 do
		b.add(Vector3.new(0.05, 0.25, 0.25), CFrame.new((i % 2 == 0 and 1 or -1) * 0.68, 0.6, (i - 3) * 0.4), rgb(110, 120, 136))
	end
	local headCf = CFrame.new(0, 1.15, -1.2)
	b.add(Vector3.new(0.95, 0.88, 0.95), headCf, rgb(150, 160, 176), "head", BALL)
	b.add(Vector3.new(0.45, 0.32, 0.22), headCf * CFrame.new(0, -0.12, -0.45), rgb(200, 206, 216), "head")
	b.add(Vector3.new(0.14, 0.1, 0.06), headCf * CFrame.new(0, -0.02, -0.57), NOSE, "head")
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.4, 0.02, 0.02), headCf * CFrame.new(s * 0.3, -0.12, -0.52) * CFrame.Angles(0, 0, s * 0.1), WHITE, "head")
	end
	eyes(b, headCf, 0.22, 0.12, 0.44, 1.1)
	for _, s in ipairs({ -1, 1 }) do
		local f = b.add(Vector3.new(0.6, 0.12, 0.4), CFrame.new(s * 0.95, 0.25, -0.5), rgb(120, 130, 146), "wing", nil, nil, s)
		b.pivotOf[f] = CFrame.new(s * 0.65, 0.25, -0.5)
	end
	local base = CFrame.new(0, 0.2, 1.25)
	local t = b.add(Vector3.new(1, 0.15, 0.5), base * CFrame.new(0, 0, 0.25), rgb(120, 130, 146), "tail")
	b.pivotOf[t] = base
	b.pivot = CFrame.new(0, 1, -0.8)
	b.headCf = headCf
	b.legH = 0.2
	b.len = 2.6
end }
S.reno = { speed = 3.5, run = 13, graze = true, shy = true, idles = HOOVED, build = function(b)
	quad(b, { L = 3, W = 1.4, H = 1.4, leg = 1.6, color = rgb(150, 110, 80), belly = rgb(240, 230, 214), chest = rgb(240, 230, 214), hoof = rgb(60, 46, 40), head = Vector3.new(0.8, 0.8, 1.1),
		neck = { 1.1, 50, 0.7 }, neckColor = rgb(240, 230, 214), snout = Vector3.new(0.5, 0.4, 0.35), ears = Vector3.new(0.3, 0.3, 0.12), inner = PINK, earTilt = 0.8,
		tail = Vector3.new(0.3, 0.3, 0.3), tailColor = WHITE })
	for _, s in ipairs({ -1, 1 }) do
		local antler = b.add(Vector3.new(0.12, 1.3, 0.12), b.headCf * CFrame.new(s * 0.3, 1, 0.1) * CFrame.Angles(0, 0, -s * 0.4), rgb(236, 220, 190), "head")
		b.add(Vector3.new(0.1, 0.6, 0.1), antler.CFrame * CFrame.new(0, 0.2, 0) * CFrame.Angles(0.9, 0, 0) * CFrame.new(0, 0.3, 0), rgb(236, 220, 190), "head")
		b.add(Vector3.new(0.1, 0.5, 0.1), antler.CFrame * CFrame.new(0, 0.55, 0) * CFrame.Angles(-0.7, 0, 0) * CFrame.new(0, 0.25, 0), rgb(236, 220, 190), "head")
	end
	-- Un cascabel al cuello.
	b.add(Vector3.new(0.9, 0.14, 0.5), b.headCf * CFrame.new(0, -0.6, 0.6), rgb(200, 50, 50), "head")
	b.add(Vector3.new(0.3, 0.3, 0.3), b.headCf * CFrame.new(0, -0.8, 0.35), rgb(255, 210, 60), "head", BALL, Enum.Material.Metal)
end }
S.zorroartico = { speed = 6, run = 17, shy = true, idles = { "sit", "look", "sniff", "sleep", "pounce" }, build = function(b)
	quad(b, { L = 2, W = 0.9, H = 0.9, leg = 0.7, color = rgb(246, 248, 252), paw = rgb(230, 234, 240), head = Vector3.new(0.85, 0.75, 0.75), snout = Vector3.new(0.4, 0.32, 0.5),
		ears = Vector3.new(0.25, 0.4, 0.12), inner = rgb(210, 214, 222), earTilt = 0.05, tail = Vector3.new(0.65, 0.65, 1.5), tailUp = 20, iris = rgb(80, 140, 200) })
end }
S.liebre = { speed = 5, run = 19, hop = 1, hopRate = 7, shy = true, idles = { "sniff", "stand", "look" }, build = function(b)
	quad(b, { L = 1.5, W = 0.9, H = 0.95, leg = 0.35, color = rgb(250, 252, 255), head = Vector3.new(0.75, 0.7, 0.7), nose = PINK, cheek = true,
		ears = Vector3.new(0.2, 1, 0.24), inner = PINK, earTilt = 0.15, earColor = rgb(250, 252, 255) })
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.22, 0.2, 0.05), b.headCf * CFrame.new(s * 0.22, 0.88, 0.12), rgb(40, 38, 46), "ear")
	end
end }

LobbyFauna.SPECIES = S

--[[
	QUIEN VIVE DONDE. Cada linea: especie, cuantos, zona ("parque" es el
	parque de siempre, entre el pueblo y la avenida), y como se porta:
	  home     un sitio de Lobby.LANDMARKS al que no se alejan (range);
	           inside: viven dentro (corral, barro, estanque)
	  family   { especie de las crias, cuantas }: las crias siguen a la madre
	  herd     van en manada                caravan  en fila
	  chase    { presa }: de vez en cuando la acecha y la persigue
	  circle   { landmark o nil, radio, alto }: vuela o nada en circulo
	  shepherd el perro da vueltas alrededor del rebaño
	  drink    va a beber de vez en cuando  eat "acacia": las jirafas
]]
LobbyFauna.POPULATION = {
	-- El parque de siempre
	{ "conejo", 3, "parque" },
	{ "ardilla", 3, "parque" },
	{ "gato", 2, "parque" },
	{ "perro", 1, "parque" },
	{ "mariposa", 6, "parque", circle = { nil, 10, 3 } },
	-- Granja
	{ "vaca", 4, "granja" },
	{ "caballo", 3, "granja", home = "corral", range = 12, inside = true },
	{ "oveja", 7, "granja", herd = true },
	{ "perro", 1, "granja", shepherd = "oveja" },
	{ "cerdo", 3, "granja", home = "mud", range = 6, inside = true },
	{ "cabra", 2, "granja" },
	{ "gallina", 2, "granja", family = { "pollito", 3 } },
	{ "pato", 1, "granja", circle = { "farmPond", 5, 0 }, family = { "patito", 3 } },
	{ "mariposa", 5, "granja", circle = { nil, 12, 3 } },
	-- Otoño
	{ "ardilla", 4, "otono" },
	{ "erizo", 2, "otono" },
	{ "oso", 1, "otono", family = { "osezno", 2 }, home = "camp", range = 34 },
	{ "jabali", 2, "otono" },
	{ "conejo", 3, "otono" },
	{ "zorro", 1, "otono", chase = "conejo" },
	-- Bambu
	{ "panda", 2, "bambu" },
	{ "pandita", 1, "bambu" },
	{ "grulla", 3, "bambu", home = "koi", range = 11, inside = true },
	{ "koi", 7, "bambu", circle = { "koi", 8, -0.05 } },
	{ "ciervo", 3, "bambu", herd = true },
	{ "tanuki", 2, "bambu" },
	{ "mariposa", 5, "bambu", circle = { nil, 12, 3 } },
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
}

-- Lo que no se pisa (el granero, la piramide...): landmark -> radio.
local OBSTACLES = {
	barn = 16, corral = 20, camp = 7, zen = 15, koi = 15, temple = 20, falls = 9, saloon = 15, tower = 5, wagon = 6,
	pyramid = 23, oasis = 13, waterhole = 16, bigRock = 13, igloo = 9, farmPond = 9, mud = 8,
}
LobbyFauna.OBSTACLES = OBSTACLES

local function yawTo(dir)
	return math.atan2(-dir.X, -dir.Z)
end

local function flat(v)
	return Vector3.new(v.X, 0, v.Z)
end

-- El angulo mas corto de a a b.
local function angleDiff(a, b)
	return (b - a + math.pi) % (2 * math.pi) - math.pi
end

----------------------------------------------------------------------
-- La fauna
----------------------------------------------------------------------

--[[
	Arma la fauna en `folder` y devuelve self:
	  self.step(now, dt, eye, all, thinkOnly) piensa y coloca (todos si
	    `all`; si no, los cercanos a `eye`) y devuelve las piezas y sus
	    CFrames sin moverlas (eso lo hace start con BulkMoveTo).
	  self.setPlayer(pos, vel, yaw) donde esta el jugador (para huir de
	    el, mirarlo, seguirlo...). Sin jugador (pruebas), nada de eso.
	  self.say(a, texto, segundos) una burbuja encima.
	  self.pet(a) acariciar.
	  a.override = { kind = "chase"|"follow"|"flee"|"carried"|"path"|"loop"|"stay", ... }
	    lo usan los eventos (AnimalEventsClient) para mandar en un animal.
]]
function LobbyFauna.create(folder)
	local self = { player = nil, playerSpeed = 0, playerYaw = 0 }
	local rng = Random.new(77)
	local groundY = (Lobby.GRASS_TOP or -0.25) + 0.12
	local PARK_MAX = Lobby.AVENUE_RADIUS + 60

	local obstacles = {}
	for name, r in pairs(OBSTACLES) do
		table.insert(obstacles, { name = name, at = Lobby.landmark(name), r = r })
	end

	-- Un sitio al azar de la zona (o del parque).
	local function spotIn(biome, margin)
		if biome ~= "parque" then
			return Lobby.biomeSpot(biome, rng, margin)
		end
		for _ = 1, 40 do
			local ang, r = rng:NextNumber(0, math.pi * 2), rng:NextNumber(40, PARK_MAX - 10)
			local p = Lobby.ORIGIN + Vector3.new(math.cos(ang) * r, groundY, math.sin(ang) * r)
			if Lobby.freeSpot(p) then
				return p
			end
		end
		return Lobby.ORIGIN + Vector3.new(60, groundY, 0)
	end

	-- Si un animal puede estar en p (en su zona, sin pisar nada).
	local function okSpot(a, p)
		if a.biome == "parque" then
			local r = flat(p - Lobby.ORIGIN).Magnitude
			return r > 30 and r < PARK_MAX and Lobby.biomeAt(p) == nil and Lobby.freeSpot(p)
		end
		local b = Lobby.biomeAt(p)
		if not b or b.id ~= a.biome then
			return false
		end
		for _, o in ipairs(obstacles) do
			if not (o.name == a.homeName and a.line and a.line.inside) then
				if flat(p - o.at).Magnitude < o.r then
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
	self.okSpot = okSpot

	local animals = {}
	local byKind = {}

	local function spawn(kind, biome, line)
		local def = S[kind]
		local b = newBody(kind)
		def.build(b)
		b.model.WorldPivot = CFrame.new()
		b.model.Parent = folder
		-- Lo alto que es (para las burbujas).
		local top = 0
		for p, cf in pairs(b.rest) do
			top = math.max(top, cf.Position.Y + p.Size.Y / 2)
		end
		local a = {
			kind = kind, def = def, body = b, biome = biome, line = line, top = top,
			yaw = rng:NextNumber(0, math.pi * 2), state = "idle", until_ = os.clock() + rng:NextNumber(0, 4),
			graze = 0, speedNow = 0, phase = rng:NextNumber(0, 10),
			headYaw = 0, headYawTarget = 0, wag = 0.15, nextBlink = 0, nextTwitch = 0, nextLook = 0,
		}
		if line and line.home then
			a.homeName = line.home
			a.home = Lobby.landmark(line.home)
			a.range = line.range or 15
		end
		for _ = 1, 40 do
			local p
			if a.home then
				local ang, r = rng:NextNumber(0, math.pi * 2), rng:NextNumber(0, a.range)
				p = a.home + Vector3.new(math.cos(ang) * r, 0, math.sin(ang) * r)
			else
				p = spotIn(biome, 12)
			end
			if (a.homeName and line.inside) or okSpot(a, p) then
				a.pos = Vector3.new(p.X, groundY, p.Z)
				break
			end
		end
		a.pos = a.pos or spotIn(biome, 12)
		table.insert(animals, a)
		byKind[kind] = byKind[kind] or {}
		table.insert(byKind[kind], a)
		return a
	end
	self.spawn = spawn

	-- Poblar.
	for _, line in ipairs(LobbyFauna.POPULATION) do
		local kind, count, biome = line[1], line[2], line[3]
		local group = {}
		for i = 1, count do
			local a = spawn(kind, biome, line)
			table.insert(group, a)
			if line.family then
				a.babies = {}
				for j = 1, line.family[2] do
					local baby = spawn(line.family[1], biome, nil)
					baby.mode = "follow"
					baby.leader = a
					baby.mother = a
					baby.offset = Vector3.new(rng:NextNumber(-2.5, 2.5), 0, rng:NextNumber(3, 5) + j * 1.5)
					baby.pos = a.pos + baby.offset
					table.insert(a.babies, baby)
				end
			end
			if line.circle then
				a.mode = "circle"
				local c = line.circle
				a.center = c[1] and Lobby.landmark(c[1]) or spotIn(biome, c[2] + 6)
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
		end
	end

	----------------------------------------------------------------
	-- Burbujas
	----------------------------------------------------------------

	function self.say(a, text, seconds)
		a.bubbleText = text
		a.bubbleUntil = os.clock() + (seconds or 2)
		if not a.bubble then
			local ok = pcall(function()
				local gui = Instance.new("BillboardGui")
				gui.Name = "Bubble"
				gui.Size = UDim2.fromOffset(44, 44)
				gui.StudsOffsetWorldSpace = Vector3.new(0, a.top - a.body.rest[a.body.main].Position.Y + 1.2, 0)
				gui.MaxDistance = 90
				gui.LightInfluence = 0
				gui.Adornee = a.body.main
				local label = Instance.new("TextLabel")
				label.BackgroundTransparency = 1
				label.Size = UDim2.fromScale(1, 1)
				label.TextScaled = true
				label.Font = Enum.Font.FredokaOne
				label.TextColor3 = Color3.new(1, 1, 1)
				label.TextStrokeTransparency = 0.4
				label.Parent = gui
				gui.Parent = a.body.model
				a.bubble = gui
				a.bubbleLabel = label
			end)
			if not ok then
				return
			end
		end
		a.bubbleLabel.Text = text
		a.bubble.Enabled = true
	end

	----------------------------------------------------------------
	-- Pintar un animal en su sitio
	----------------------------------------------------------------

	local moveParts, moveCFrames = {}, {}
	local HEADISH = { head = true, eye = true, ear = true }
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
			lift += a.jump
		end
		-- Respirar (parado): un vaiven muy suave.
		if not moving and not def.fly and not def.swim then
			lift += math.sin(t * 2.2 + a.phase) * 0.025 * math.max(1, a.top * 0.3)
		end
		base *= CFrame.new(0, lift, 0)
		if a.extra then
			base *= a.extra
		end
		if def.waddle and moving and (a.slide or 0) < 0.3 then
			base *= CFrame.Angles(0, 0, math.sin(t * 9 + a.phase) * 0.15)
		end
		local stride = math.clamp(a.speedNow / math.max(def.speed, 1), 0.6, 2.4)
		local headRot = nil
		if b.pivot and (a.graze > 0.01 or a.lookUp or math.abs(a.headYaw) > 0.01) then
			headRot = b.pivot * CFrame.Angles(0, a.headYaw, 0) * CFrame.Angles(-a.graze + (a.lookUp or 0), 0, 0) * b.pivot:Inverse()
		end
		local flap
		if def.fly then
			flap = math.sin(t * (def.small and 22 or 7) + a.phase) * (def.small and 0.9 or 0.5)
		elseif a.flap then
			flap = math.sin(t * 16) * 0.7
		else
			flap = def.waddle and moving and math.sin(t * 9) * 0.25 or 0
		end
		local blink = a.eyesClosed or t < (a.blinkUntil or 0)
		local twitch = t < (a.twitchUntil or 0) and math.sin((a.twitchUntil - t) * 30) * 0.35 or 0
		if a.earsFlap then
			twitch = math.sin(t * 6) * 0.6
		end
		local wag = math.sin(t * (a.wag > 0.3 and 14 or 3) + a.phase) * a.wag
		for p, rest in pairs(b.rest) do
			local l = rest
			local role = b.role[p]
			if role == "leg" then
				if moving then
					local i = b.index[p] or 1
					local swing = math.sin(t * 9 * stride + a.phase + ((i % 2 == 0) and math.pi or 0) + (i > 2 and math.pi or 0)) * 0.55
					local pv = b.pivotOf[p]
					if pv then
						l = pv * CFrame.Angles(swing, 0, 0) * pv:Inverse() * rest
					end
				end
			elseif HEADISH[role] then
				if role == "eye" and blink then
					l = rest * CFrame.new(0, 0, 0.12)
				elseif role == "ear" and twitch ~= 0 and b.pivotOf[p] then
					local pv = b.pivotOf[p]
					l = pv * CFrame.Angles(0, 0, twitch * (b.side[p] or 1)) * pv:Inverse() * rest
				end
				if headRot then
					l = headRot * l
				end
			elseif role == "tail" then
				local pv = b.pivotOf[p]
				if pv and wag ~= 0 then
					l = pv * CFrame.Angles(0, wag, 0) * pv:Inverse() * rest
				end
			elseif role == "seg" then
				local i = b.index[p] or 1
				if def.snake then
					l = CFrame.new(math.sin(t * 5 - i * 0.9 + a.phase) * 0.35 * (i / 7 + 0.3), 0, 0) * rest
				elseif def.swim then
					l = rest * CFrame.Angles(0, math.sin(t * 6 + a.phase) * 0.25 * i, 0)
				end
			elseif role == "wing" and flap ~= 0 then
				local side = b.side[p] or 1
				local pv = b.pivotOf[p] or rest * CFrame.new(-side * p.Size.X / 2, 0, 0)
				l = pv * CFrame.Angles(0, 0, side * flap) * pv:Inverse() * rest
			end
			moveParts[#moveParts + 1] = p
			moveCFrames[#moveCFrames + 1] = base * l
		end
	end

	----------------------------------------------------------------
	-- Cerebro
	----------------------------------------------------------------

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
	self.pickTarget = pickTarget

	local function stepToward(a, target, speed, dt)
		local to = flat(target - a.pos)
		local dist = to.Magnitude
		if dist < 0.4 then
			a.speedNow = 0
			return true
		end
		a.yaw += angleDiff(a.yaw, yawTo(to)) * math.min(1, dt * 6)
		local step = math.min(dist, speed * dt)
		a.pos += to.Unit * step
		a.speedNow = speed
		return dist - step < 0.4
	end
	self.stepToward = stepToward

	-- Mantener a alguien dentro de su zona (la presa que huye, la manada...).
	local function clampToBiome(a, p)
		if okSpot(a, p) then
			return p
		end
		local c
		if a.biome == "parque" then
			c = Lobby.ORIGIN + flat(a.pos - Lobby.ORIGIN).Unit * 120
		else
			local b = Lobby.BIOME_BY_ID[a.biome]
			c = Lobby.polar(b.angle, (Lobby.BIOME_RING.inner + Lobby.BIOME_RING.outer) / 2, groundY)
		end
		return a.pos + flat(c - a.pos).Unit * 6
	end
	self.clampToBiome = clampToBiome

	--[[
		LO QUE HACEN PARADOS (idles): cada pose es un pequeño cambio del
		cuerpo entero (extra) y de la cabeza, con su burbuja si toca.
	]]
	local function startAction(a, now)
		local list = a.def.idles or (a.body.bird and { "peck", "look", "flap" } or { "sniff", "look", "sit", "lie", "sleep" })
		local kind = list[rng:NextInteger(1, #list)]
		local dur = ({ sit = 6, lie = 8, sleep = 14, eat = 10, roll = 2.5, stand = 4, howl = 3, spray = 3, clap = 3, roar = 2.5, flapEars = 4, chew = 5, pushup = 2, pounce = 1.2, jump = 0.6, flap = 1.4 })[kind] or 3
		a.action = { kind = kind, t0 = now, untilT = now + dur * rng:NextNumber(0.8, 1.3) }
		if kind == "sleep" then
			self.say(a, "💤", dur)
		elseif kind == "howl" then
			self.say(a, "🌙", 2.5)
		elseif kind == "spray" then
			self.say(a, "💦", 2.5)
		elseif kind == "clap" then
			self.say(a, "👏", 2.5)
		elseif kind == "roar" then
			self.say(a, "💥", 2)
		elseif kind == "eat" or kind == "chew" then
			if rng:NextNumber() < 0.4 then
				self.say(a, "😋", 2)
			end
		end
	end

	local function actionPose(a, now)
		local act = a.action
		if not act then
			return
		end
		local k = act.kind
		local legH = a.body.legH or 0.4
		local len = a.body.len or 1
		local s = now - act.t0
		a.eyesClosed = false
		a.earsFlap = false
		if k == "sit" or k == "eat" or k == "howl" then
			local rz = len * 0.35
			a.extra = CFrame.new(0, -legH * 0.3, rz) * CFrame.Angles(math.rad(24), 0, 0) * CFrame.new(0, 0, -rz)
			if k == "eat" then
				a.lookUp = 0.2 + math.sin(now * 5) * 0.12
			elseif k == "howl" then
				a.lookUp = 0.9
			end
		elseif k == "lie" or k == "sleep" then
			a.extra = CFrame.new(0, -legH * 0.85, 0)
			a.graze = k == "sleep" and 0.25 or 0
			a.eyesClosed = k == "sleep"
		elseif k == "roll" then
			a.extra = CFrame.new(0, -legH * 0.6, 0) * CFrame.Angles(0, 0, math.sin(s * 3) * 1.2)
		elseif k == "stand" then
			local rz = len * 0.4
			a.extra = CFrame.new(0, 0, rz) * CFrame.Angles(math.rad(70), 0, 0) * CFrame.new(0, 0, -rz)
			a.lookUp = -0.9
			a.headYaw = math.sin(now * 1.5) * 0.7
		elseif k == "sniff" then
			a.graze = 0.45 + math.sin(now * 9) * 0.12
		elseif k == "peck" then
			a.graze = math.max(0, math.sin(now * 8)) * 0.9
		elseif k == "chew" or k == "spray" or k == "roar" then
			a.lookUp = k == "chew" and math.sin(now * 6) * 0.08 or 0.6
		elseif k == "scratch" then
			a.extra = CFrame.Angles(0, 0, math.sin(now * 25) * 0.06)
		elseif k == "jump" then
			a.jump = math.sin(math.clamp(s / 0.6, 0, 1) * math.pi) * 1.2
		elseif k == "pounce" then
			a.jump = math.sin(math.clamp(s / 1.2, 0, 1) * math.pi) * 2.5
			a.graze = 0.5
		elseif k == "pushup" then
			a.jump = math.max(0, math.sin(now * 10)) * 0.15
		elseif k == "flap" or k == "clap" then
			a.flap = true
		elseif k == "flapEars" then
			a.earsFlap = true
		elseif k == "look" then
			a.headYawTarget = math.sin(s * 1.3) * 0.9
		end
	end

	local function wander(a, now, dt)
		if a.state == "idle" then
			if a.def.graze or a.drinking then
				a.graze += ((math.sin(now * 0.8 + a.phase) > -0.2) and 0.9 - a.graze or -a.graze) * math.min(1, dt * 2)
			else
				a.graze = math.max(0, a.graze - dt * 2)
			end
			-- Algo que hacer mientras esta parado.
			if not a.action and rng:NextNumber() < dt * 0.12 then
				startAction(a, now)
				a.until_ = math.max(a.until_, a.action.untilT)
			end
			if a.action and now > a.action.untilT then
				a.action = nil
				a.eyesClosed = false
				a.earsFlap = false
			end
			if now >= a.until_ and not a.action then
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
			a.action = nil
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
					a.yaw = yawTo(flat(a.goingEat - a.pos))
					a.eating = now + rng:NextNumber(6, 10)
					a.goingEat = nil
				end
			end
		end
		if a.eating and now < a.eating then
			a.lookUp = 0.35
		elseif a.eating then
			a.eating = nil
		end
		actionPose(a, now)
	end

	-- Los cazadores: acecho despacio y, a 28 studs, a la carrera; la presa
	-- (y su manada) huye un poco mas rapido y al rato se cansan los dos.
	local function hunt(a, now, dt)
		if a.hunting then
			local prey = a.hunting
			if not a.sprintStart then
				stepToward(a, prey.pos, a.def.speed * 0.8, dt)
				a.graze = 0.25
				if flat(prey.pos - a.pos).Magnitude < 28 then
					a.sprintStart = now
					local victims = prey.herd and prey.herd.members or { prey }
					for _, v in ipairs(victims) do
						v.fleeing = { from = a, untilT = now + 6 }
						self.say(v, "❗", 1.5)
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
				a.until_ = now + rng:NextNumber(4, 7)
				a.nextHunt = now + rng:NextNumber(30, 55)
				self.say(a, "💨", 2)
				return
			end
			a.graze = 0
			stepToward(a, prey.pos, a.def.run or a.def.speed * 2, dt)
			return
		end
		wander(a, now, dt)
		if now > (a.nextHunt or 0) then
			local list = byKind[a.prey] or {}
			local best, bestD = nil, 220
			for _, p in ipairs(list) do
				local d = flat(p.pos - a.pos).Magnitude
				if d < bestD and not p.fleeing and not p.override then
					best, bestD = p, d
				end
			end
			if best then
				a.hunting = best
				a.huntStart = now
				a.sprintStart = nil
				a.state = "chase"
				a.action = nil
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
		local fromPos = f.player and self.player or (f.from and f.from.pos)
		if not fromPos then
			a.fleeing = nil
			return true
		end
		local away = flat(a.pos - fromPos)
		away = away.Magnitude > 0.1 and away.Unit or Vector3.new(1, 0, 0)
		local target = clampToBiome(a, a.pos + away * 12)
		stepToward(a, target, (a.def.run or a.def.speed * 2.2) * 1.08, dt)
		a.graze = 0
		a.action = nil
		return false
	end

	local function updateHerd(h, now)
		if now >= h.until_ then
			local p = pickTarget(h.members[1])
			if p then
				h.center = p
			end
			h.until_ = now + rng:NextNumber(10, 22)
			h.running = h.gallop and rng:NextNumber() < 0.35 and now + 6 or nil
		end
	end

	--[[
		LO QUE MANDAN LOS EVENTOS (a.override):
		  chase    corre hacia ti (speed; con arrancones: burst, cada `every`)
		  follow   te sigue a `dist`
		  flee     huye de ti por su zona (speed)
		  carried  va contigo, encima de tu cabeza
		  path     va a `to` a `speed` y se queda
		  loop     corre en circulos por su zona (el mustang del rodeo)
		  stay     se queda quieto mirandote
	]]
	local function overrideStep(a, o, now, dt)
		local p = self.player
		if o.untilT and now > o.untilT then
			a.override = nil
			return
		end
		a.action = nil
		a.graze = 0
		if o.kind == "carried" then
			if p then
				a.pos = p + Vector3.new(0, 2.5, 0)
				a.yaw = self.playerYaw
			end
			a.speedNow = 0
			a.flap = true
		elseif o.kind == "chase" and p then
			local speed = o.speed or a.def.run or 12
			if o.every then
				o.nextBurst = o.nextBurst or now + o.every
				if now > o.nextBurst then
					o.burstUntil = now + (o.burstLen or 1)
					o.nextBurst = now + o.every * rng:NextNumber(0.8, 1.3)
					self.say(a, "💢", 1.2)
				end
				if now < (o.burstUntil or 0) then
					speed = o.burst or speed * 1.5
				end
			end
			a.flap = a.body.bird and true or nil
			stepToward(a, Vector3.new(p.X, groundY, p.Z), speed, dt)
		elseif o.kind == "follow" and p then
			local gap = flat(p - a.pos).Magnitude
			local dist = o.dist or 4
			if gap > dist + 1.5 then
				a.catching = true
			elseif gap < dist then
				a.catching = false
			end
			if a.catching then
				local target = p + flat(a.pos - p).Unit * dist
				stepToward(a, Vector3.new(target.X, groundY, target.Z), math.max(a.def.speed * 1.8, math.min(self.playerSpeed * 1.05, 22)), dt)
			else
				a.speedNow = 0
				a.yaw += angleDiff(a.yaw, yawTo(flat(p - a.pos))) * math.min(1, dt * 4)
			end
			a.wag = 0.6
		elseif o.kind == "flee" and p then
			local away = flat(a.pos - p)
			local d = away.Magnitude
			away = d > 0.1 and away.Unit or Vector3.new(1, 0, 0)
			if d < (o.calm or 40) then
				-- Un poco de zigzag para que cueste mas.
				local side = Vector3.new(-away.Z, 0, away.X) * math.sin(now * 1.7 + a.phase) * 0.6
				local target = clampToBiome(a, a.pos + (away + side).Unit * 10)
				stepToward(a, target, o.speed or (a.def.run or a.def.speed * 2), dt)
				if a.def.leap then
					a.jump = math.abs(math.sin(now * 5)) * 2.5
				end
			else
				a.speedNow = 0
			end
		elseif o.kind == "path" then
			if stepToward(a, o.to, o.speed or a.def.speed, dt) then
				o.arrived = true
			end
		elseif o.kind == "loop" then
			o.angle = (o.angle or 0) + (o.dir or 1) * (o.speed or 14) / (o.radius or 16) * dt
			if rng:NextNumber() < dt * 0.2 then
				o.dir = -(o.dir or 1)
			end
			local target = o.center + Vector3.new(math.cos(o.angle) * o.radius, 0, math.sin(o.angle) * o.radius)
			stepToward(a, Vector3.new(target.X, groundY, target.Z), o.speed or 14, dt)
		elseif o.kind == "stay" then
			a.speedNow = 0
			if p then
				a.yaw += angleDiff(a.yaw, yawTo(flat(p - a.pos))) * math.min(1, dt * 4)
			end
		else
			a.speedNow = 0
		end
	end

	-- Mirar (a ti si estas cerca; si no, alrededor) con la cabeza.
	local function headLook(a, now, dt)
		local p = self.player
		local target = a.headYawTarget or 0
		if p then
			local to = flat(p - a.pos)
			local d = to.Magnitude
			if d < (a.def.curious and 16 or 9) and d > 0.5 then
				target = math.clamp(angleDiff(a.yaw, yawTo(to)), -0.9, 0.9)
			end
		end
		if now > a.nextLook and not a.action then
			a.headYawTarget = rng:NextNumber() < 0.5 and 0 or rng:NextNumber(-0.7, 0.7)
			a.nextLook = now + rng:NextNumber(2, 5)
		end
		a.headYaw += (target - a.headYaw) * math.min(1, dt * 4)
		-- Parpadear y mover las orejas de vez en cuando.
		if now > a.nextBlink then
			a.blinkUntil = now + 0.13
			a.nextBlink = now + rng:NextNumber(2.5, 6)
		end
		if now > a.nextTwitch then
			a.twitchUntil = now + 0.3
			a.nextTwitch = now + rng:NextNumber(3, 8)
		end
		-- La cola: contenta un rato despues de acariciarla.
		if a.happyUntil and now < a.happyUntil then
			a.wag = 0.6
		elseif not (a.override and a.override.kind == "follow") then
			a.wag = a.def.curious and p and flat(p - a.pos).Magnitude < 10 and 0.45 or 0.15
		end
	end

	-- Con el jugador cerca: los asustadizos huyen; los curiosos se acercan.
	local function aware(a, now)
		local p = self.player
		if not p or a.override or a.fleeing or a.mode == "circle" or a.mode == "roll" then
			return
		end
		local d = flat(p - a.pos).Magnitude
		if a.def.shy and (d < 6 or (d < 13 and self.playerSpeed > 12)) then
			a.fleeing = { player = true, untilT = now + 2.5 }
			a.action = nil
			self.say(a, "❗", 1)
		elseif a.def.curious and d < 18 and d > 6 and a.state == "idle" and not a.action and rng:NextNumber() < 0.004 then
			-- Se acerca a ver quien eres.
			a.target = Vector3.new(p.X, groundY, p.Z) + flat(a.pos - p).Unit * 4
			if okSpot(a, a.target) then
				a.state = "walk"
				self.say(a, "❓", 1.2)
			end
		end
	end

	local iceCenter = Lobby.landmark("frozenLake")

	local function think(a, now, dt)
		a.jump = nil
		a.extra = nil
		a.lookUp = nil
		a.flap = nil
		if a.override then
			overrideStep(a, a.override, now, dt)
			headLook(a, now, dt)
			return
		end
		aware(a, now)
		headLook(a, now, dt)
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
			if leader.override and leader.override.kind == "carried" then
				-- (Si a la madre se la llevan... no pasa: solo se roban crias.)
				a.speedNow = 0
				return
			end
			local back = CFrame.new(leader.pos) * CFrame.Angles(0, leader.yaw, 0)
			local target = (back * CFrame.new(a.offset)).Position
			target = Vector3.new(target.X, leader.def.swim and leader.pos.Y or groundY, target.Z)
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
				a.action = nil
			else
				a.speedNow = 0
				a.graze = leader.graze * 0.8
				-- Las crias juegan mientras la madre esta parada.
				if not a.action and rng:NextNumber() < dt * 0.1 then
					startAction(a, now)
				end
				if a.action and now > a.action.untilT then
					a.action = nil
					a.eyesClosed = false
				end
				actionPose(a, now)
			end
		elseif mode == "herd" then
			local h = a.herd
			updateHerd(h, now)
			local target = h.center + a.offset
			target = Vector3.new(target.X, groundY, target.Z)
			if not okSpot(a, target) then
				target = Vector3.new(h.center.X, groundY, h.center.Z)
			end
			local running = (h.running and now < h.running) or (h.panic and now < h.panic)
			if flat(target - a.pos).Magnitude > 1.5 then
				stepToward(a, target, running and (a.def.run or a.def.speed * 2) or a.def.speed, dt)
				a.graze = math.max(0, a.graze - dt * 3)
				a.action = nil
			else
				a.speedNow = 0
				a.graze += (0.9 - a.graze) * math.min(1, dt)
			end
		elseif mode == "hunter" then
			hunt(a, now, dt)
		elseif mode == "shepherd" then
			local flock = byKind[a.flock] or {}
			local c = Vector3.zero
			local n = 0
			for _, s in ipairs(flock) do
				if s.biome == a.biome then
					c += s.pos
					n += 1
				end
			end
			c = n > 0 and c / n or a.pos
			if rng:NextNumber() < dt * 0.05 then
				a.pause = now + rng:NextNumber(2, 4)
				self.say(a, "🐾", 1.5)
			end
			if a.pause and now < a.pause then
				a.speedNow = 0
				a.yaw = yawTo(flat(c - a.pos))
				local rz = (a.body.len or 1) * 0.35
				a.extra = CFrame.new(0, -0.25, rz) * CFrame.Angles(math.rad(24), 0, 0) * CFrame.new(0, 0, -rz)
			else
				a.angle += dt * 0.5
				local target = c + Vector3.new(math.cos(a.angle) * 13, 0, math.sin(a.angle) * 13)
				stepToward(a, Vector3.new(target.X, groundY, target.Z), a.def.run * 0.7, dt)
			end
			a.wag = 0.5
		elseif mode == "roll" then
			local wind = Vector3.new(1, 0, 0.35).Unit
			a.roll = (a.roll or 0) + dt * 4
			a.pos += wind * a.def.speed * dt
			a.jump = math.abs(math.sin(now * 3 + a.phase)) * 1.2 + 0.8
			a.extra = CFrame.Angles(-a.roll, 0, 0)
			a.yaw = yawTo(wind)
			a.speedNow = 0
			local here = Lobby.biomeAt(a.pos)
			if not here or here.id ~= a.biome then
				a.pos = Lobby.biomeSpot(a.biome, rng, 10) - wind * 30
				a.pos = clampToBiome(a, Vector3.new(a.pos.X, groundY, a.pos.Z))
			end
		elseif a.def.leap then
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
					a.action = nil
				else
					a.until_ = now + 1
				end
			else
				a.speedNow = 0
				if not a.action and rng:NextNumber() < dt * 0.15 then
					startAction(a, now)
				end
				if a.action and now > a.action.untilT then
					a.action = nil
				end
				actionPose(a, now)
			end
		else
			wander(a, now, dt)
		end
	end

	--[[
		Los pingüinos sobre el lago helado se tiran de panza (sin parpadeo:
		deslizarse dura un rato despues de moverse y se entra y sale poco a
		poco), y sobre el hielo todos pisan por encima.
	]]
	local function brain(a, now, dt)
		think(a, now, dt)
		if a.biome == "invierno" and not a.def.fly then
			local onIce = flat(a.pos - iceCenter).Magnitude < 18
			if a.kind == "pinguino" then
				if onIce and a.speedNow > 0.5 then
					a.slideHold = now + 1
				end
				local want = (onIce and a.slideHold and now < a.slideHold) and 1 or 0
				a.slide = (a.slide or 0) + (want - (a.slide or 0)) * math.min(1, dt * 4)
				if a.slide > 0.02 then
					a.extra = CFrame.new(0, 0.95 * a.slide, 0) * CFrame.Angles(math.rad(-80) * a.slide, 0, 0)
				end
			end
			if flat(a.pos - iceCenter).Magnitude < 20 then
				a.extra = CFrame.new(0, 0.18, 0) * (a.extra or CFrame.new())
			end
		end
		-- Se acaba la burbuja.
		if a.bubble and a.bubble.Enabled and now > (a.bubbleUntil or 0) then
			a.bubble.Enabled = false
		end
	end

	----------------------------------------------------------------
	-- Acariciar
	----------------------------------------------------------------

	function self.pet(a)
		local now = os.clock()
		self.say(a, "❤️", 2.2)
		a.happyUntil = now + 4
		a.action = { kind = "jump", t0 = now, untilT = now + 0.6 }
		a.fleeing = nil
		if a.def.follows and not a.override then
			a.override = { kind = "follow", dist = 4, untilT = now + 20 }
		end
		if self.onPet then
			self.onPet(a)
		end
	end

	-- Todos en su sitio desde el principio (si no, los lejanos se quedarian
	-- amontonados en el origen del mundo hasta que alguien se acercara).
	for _, a in ipairs(animals) do
		pose(a, 0)
	end
	for i, p in ipairs(moveParts) do
		p.CFrame = moveCFrames[i]
	end

	function self.setPlayer(pos, vel, yaw)
		self.player = pos
		self.playerSpeed = vel and flat(vel).Magnitude or 0
		self.playerYaw = yaw or 0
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
			local near = all or d < 140 or a.override ~= nil
			local mid = d < 280
			if near or (mid and (frame + #a.kind) % 3 == 0) then
				local step = near and dt or dt * 3
				brain(a, now, step)
				if not thinkOnly then
					pose(a, now)
				end
			end
		end
		if self.events then
			self.events.step(now, dt)
		end
		if now - lastWeather > 0.5 then
			lastWeather = now
			local b = Lobby.biomeAt(eye)
			self.setWeather(b and b.id or nil)
		end
		if self.currentWeather then
			self.weatherPart.CFrame = CFrame.new(eye + Vector3.new(0, 26, 0))
		end
		return moveParts, moveCFrames
	end

	self.animals = animals
	self.byKind = byKind
	self.groundY = groundY
	self.spotIn = spotIn
	self.rng = rng
	self.weather = function()
		return self.currentWeather
	end

	----------------------------------------------------------------
	-- El tiempo de cada zona, alrededor de la camara
	----------------------------------------------------------------

	local weather = Instance.new("Part")
	weather.Name = "BiomeWeather"
	weather.Anchored = true
	weather.CanCollide = false
	weather.CanQuery = false
	weather.CanTouch = false
	weather.Transparency = 1
	weather.Size = Vector3.new(90, 1, 90)
	weather.Parent = folder
	self.weatherPart = weather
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
	function self.setWeather(id)
		if id == self.currentWeather then
			return
		end
		self.currentWeather = id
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

	return self
end

----------------------------------------------------------------------
-- En el juego: la camara, el jugador y los "Acariciar"
----------------------------------------------------------------------

function LobbyFauna.start()
	local folder = Instance.new("Folder")
	folder.Name = "LobbyFauna"
	folder.Parent = workspace
	local self = LobbyFauna.create(folder)
	local camera = workspace.CurrentCamera
	local player = Players.LocalPlayer
	local remotes = Modules:WaitForChild("Remotes")

	-- Contarle al servidor a quien acaricias (logro "Amigo de los animales").
	local lastPet = 0
	self.onPet = function(a)
		if os.clock() - lastPet < 1 then
			return
		end
		lastPet = os.clock()
		task.spawn(function()
			local r = remotes:FindFirstChild("AnimalEvent")
			if r then
				pcall(function()
					r:InvokeServer("pet", a.kind)
				end)
			end
		end)
	end

	-- Un "Acariciar" (o lo que diga su evento) en cada animal de tierra.
	for _, a in ipairs(self.animals) do
		if not a.def.noPet and a.mode ~= "circle" and a.body.main then
			local prompt = Instance.new("ProximityPrompt")
			prompt.Name = "AnimalPrompt"
			prompt.ObjectText = AnimalEvents.NAMES[a.kind] or a.kind
			prompt.ActionText = "Acariciar"
			prompt.KeyboardKeyCode = Enum.KeyCode.E
			prompt.GamepadKeyCode = Enum.KeyCode.ButtonX
			prompt.RequiresLineOfSight = false
			prompt.MaxActivationDistance = math.clamp(a.top + 5, 7, 12)
			prompt.HoldDuration = 0
			prompt.UIOffset = Vector2.new(0, 10)
			prompt.Parent = a.body.main
			a.prompt = prompt
			prompt.Triggered:Connect(function()
				if self.events and self.events.prompt(a) then
					return
				end
				self.pet(a)
			end)
		end
	end

	self.connection = RunService.Heartbeat:Connect(function(dt)
		if self.paused then
			return
		end
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root then
			local look = root.CFrame.LookVector
			self.setPlayer(root.Position, root.AssemblyLinearVelocity, math.atan2(-look.X, -look.Z))
		else
			self.setPlayer(nil)
		end
		local parts, cframes = self.step(os.clock(), dt, camera.Focus.Position, false)
		if #parts > 0 then
			workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end)
	function self.setActive(on)
		self.paused = not on
		folder.Parent = on and workspace or nil
		if self.events and not on then
			self.events.cancel()
		end
	end
	return self
end

return LobbyFauna
