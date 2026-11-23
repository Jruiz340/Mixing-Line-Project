--[[
	LA FAUNA DEL PARQUE Y DE LAS ZONAS TEMATICAS (07/10/2026; rehecha el
	08/10/2026 y otra vez el 09/10/2026, porque el dueño los seguia viendo
	"de mala calidad"), en el cliente: solo adorna, cada uno la ve en su
	maquina y no gasta servidor ni red.

	EL DISEÑO (09/10/2026): ya no son cajas. Cada pieza "blanda" es un
	ovalo (una Part con SpecialMesh de esfera, que se estira a lo que mida)
	o un cilindro (SpecialMesh de cilindro), con textura de tela para el
	pelo y las plumas (Fabric) y lisa para narices, ojos, pezuñas y picos.
	Un cuadrupedo es: cuerpo con pecho y grupa que se solapan, barriga mas
	clara, muslos que salen del cuerpo, patas de cilindro con su pezuña o
	patita, cuello, cabeza con hocico, nariz, boca, ojos de tres piezas
	(blanco, pupila y brillo), orejas con su interior y cola con punta. Y
	encima lo de cada especie (manchas sobre la piel, crines, cuernos...).
	Se miro en Studio pieza a pieza (capturas en modo edicion).

	LAS ANIMACIONES, LAS REACCIONES Y LOS EVENTOS: ver mas abajo (pose,
	think, aware, overrideStep) y AnimalEventsClient.
]]

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))
local AnimalEvents = require(Modules:WaitForChild("AnimalEvents"))
local Icons = require(Modules:WaitForChild("Icons"))
-- (22/11/2026) el pack de animaciones de los noobs (esqueleto R6, movimientos,
-- objetos en la mano); si falta, se mueven como antes
local AnimNoob = nil
pcall(function()
	AnimNoob = require(script.Parent:WaitForChild("AnimNoob", 5))
end)
-- (22/11/2026) los caminos de los noobs (A* por la rejilla de obstáculos)
local RutasNoob = nil
pcall(function()
	RutasNoob = require(script.Parent:WaitForChild("RutasNoob", 5))
end)
-- (22/11/2026) lo que dicen los noobs (charlas, saludos)
local Frases = nil
pcall(function()
	Frases = require(script.Parent:WaitForChild("FrasesNoob", 5))
end)
-- (22/11/2026) las actividades de cada zona (la vida de los pueblitos)
local Actividades = nil
pcall(function()
	Actividades = require(script.Parent:WaitForChild("ActividadesNoob", 5))
end)

--[[
	(16/11/2026) LOS ANIMALES VOXEL de Grok (DancingLine/Animales, lotes 1 y
	2 + el pack de animaciones): 62 especies con su esqueleto (Motor6D) y
	1696 clips horneados que mueve AnimalAnimator (capas base/acción/
	aditiva, respiración, parpadeo, mirar al jugador, LOD). Aquí solo se
	cambia el CUERPO y la POSE: la IA de siempre (rebaños, seguir,
	círculos, cazadores, eventos, caricias, burbujas) se queda igual y le
	dice al motor dónde está cada animal y qué está haciendo. Si algo
	falla (o la especie no tiene modelo, como el noob), el cuerpo de antes.
]]
local Voxel = nil
pcall(function()
	local f = Modules:FindFirstChild("Animales")
	if f then
		Voxel = {
			Data = require(f:WaitForChild("AnimalesData")),
			CA = require(f:WaitForChild("ConstruirAnimal")),
			AA = require(f:WaitForChild("AnimalAnimator")),
		}
		-- (18/11/2026) sus sonidos: voces, pisadas, comer, ronquido…
		-- (Sonidos/AnimalSonidos, hojas de audio subidas)
		pcall(function()
			Voxel.Son = require(f:WaitForChild("Sonidos"):WaitForChild("AnimalSonidos"))
		end)
	end
end)
-- al acabar de estar sentado, echado o dormido, se levanta con su clip
local VOXEL_WAKE = { sleep = "despertar", lie = "levantarse", sit = "levantarse_sentado" }
--[[
	(16/11/2026) TAMAÑO REALISTA (el dueño: "muy pequeños; tamaño realista
	según el avatar"): la altura (studs, hasta lo más alto) a la que se
	construye cada especie, con el avatar de ~5 studs ≈ 1,75 m. Solo se
	agranda: los pequeños ya están exagerados para que se vean.
]]
local VOXEL_TALLA = {
	-- (16/11/2026, el dueño: "los pequeños más grandes, más visibles") los
	-- pequeños, por encima de lo realista
	gallina = 2.4, pollito = 1.6, pato = 2.4, patito = 1.6, ardilla = 2, erizo = 1.6,
	conejo = 2.2, liebre = 2.6, zorro = 2.6, zorroartico = 2.6, fenec = 2.4, gato = 2.6,
	tanuki = 2.6, mono = 2.8, tucan = 2.2, loro = 2.2, rana = 1.5, tortuga = 1.8,
	suricata = 2.4, escorpion = 1.8, serpiente = 1.7, koi = 1.6, armadillo = 1.6,
	correcaminos = 2.8, lagartija = 0.8, buitre = 2.6, cabra = 3.4,
	vaca = 4.8, caballo = 6, mustang = 6, oveja = 3.4, cerdo = 3, perro = 3,
	oso = 4.5, osopolar = 5, osezno = 2.3, oseznopolar = 2.4, jabali = 2.8, coyote = 2.6,
	panda = 4, pandita = 2, grulla = 4.5, ciervo = 5.2, capibara = 2.2, jaguar = 3,
	leona = 3.4, leon = 3.8, longhorn = 5, rodadora = 2.2, camello = 6.8, camellito = 4,
	jirafa = 13, elefante = 9, elefantito = 4.8, cebra = 4.6, nu = 4.6, avestruz = 7,
	rinoceronte = 5, pinguino = 2.4, foca = 1.8, reno = 5.4,
}
local function voxelEscala(kind)
	local d = Voxel and Voxel.Data[kind]
	local t = VOXEL_TALLA[kind]
	if not (d and t and d.totalSize) then
		return 1
	end
	return math.max(1, t / d.totalSize[2])
end

local LobbyFauna = {}

--[[
	VOXEL (03/11/2026, el gran rediseño): el dueño quiere TODOS los animales
	en el estilo de cubitos de Morita ("el ovalado es horrible, deforme").
	Con VOXEL, las piezas que eran óvalos y cilindros (EGG, TUBE, BALL,
	CYL) se hacen cajas del mismo tamaño, los ojos son tres cuadritos
	(blanco, pupila y brillo) pegados a la cara plana y lo que iba sobre la
	superficie del óvalo (ojos, narices, manchas) va sobre la cara de la
	caja (onEgg). Así cambian las 52 especies a la vez; los detalles de
	cada una siguen siendo los suyos.
]]
LobbyFauna.VOXEL = true

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end
local EYE = rgb(26, 24, 34)
local WHITE = rgb(250, 250, 248)
local NOSE = rgb(46, 40, 48)
local PINK = rgb(255, 176, 194)
local BALL = Enum.PartType.Ball
local CYL = Enum.PartType.Cylinder
local EGG = "egg" -- ovalo (SpecialMesh de esfera)
local TUBE = "tube" -- cilindro de pie a lo largo de la Y de su CFrame
local FUR = Enum.Material.Fabric
local SMOOTH = Enum.Material.SmoothPlastic

----------------------------------------------------------------------
-- Construir un animal: piezas con su papel
----------------------------------------------------------------------

--[[
	b.add(size, cf, color, role, shape, material, side): una pieza.
	  shape: nil (caja), BALL/CYL (las de Roblox), EGG (ovalo del tamaño
	  `size`), TUBE (cilindro: `size` = (grosor, largo, grosor), de pie a
	  lo largo de la Y de `cf`).
	  role: "leg" (gira desde la cadera al andar), "wing" (bate), "head",
	  "eye" y "ear" (siguen a la cabeza; los ojos parpadean y las orejas se
	  mueven), "tail" (se menea), "seg" (serpiente, pez, rodadora) o nada
	  (el cuerpo). pivotOf: desde donde gira cada una.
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
		p.Color = color
		p.Material = material or SMOOTH
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		if LobbyFauna.VOXEL and (shape == EGG or shape == TUBE or shape == BALL or shape == CYL) then
			-- una caja del mismo tamaño (TUBE: `size` ya viene de pie en Y)
			shape = nil
		end
		if shape == EGG or shape == TUBE then
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = shape == EGG and Enum.MeshType.Sphere or Enum.MeshType.Cylinder
			mesh.Parent = p
			if shape == TUBE then
				-- El cilindro de Roblox va a lo largo de X: se tumba la pieza.
				size = Vector3.new(size.Y, size.X, size.Z)
				cf = cf * CFrame.Angles(0, 0, math.rad(90))
			end
		elseif shape then
			p.Shape = shape
		end
		p.Size = size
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
	-- Atajos: un ovalo de pelo y un cilindro de pelo.
	function b.egg(size, cf, color, role, material, side)
		return b.add(size, cf, color, role, EGG, material or FUR, side)
	end
	function b.tube(size, cf, color, role, material, side)
		return b.add(size, cf, color, role, TUBE, material or FUR, side)
	end
	return b
end

-- El punto de la superficie de un ovalo (semiejes a, b, c) delante, a la
-- altura y y al lado x dados (para poner ojos, narices y manchas encima).
local function onEgg(size, x, y, back)
	local a, bb, c = size.X / 2, size.Y / 2, size.Z / 2
	if LobbyFauna.VOXEL then
		-- la cara plana de la caja
		return back and c or -c
	end
	local k = 1 - (x / a) ^ 2 - (y / bb) ^ 2
	local z = c * math.sqrt(math.max(k, 0.02))
	return back and z or -z
end

-- Ojos con vida: el blanco, la pupila (con su color) y un brillo.
local function eyes(b, headCf, headSize, x, y, s, iris)
	s = s or 1
	for _, side in ipairs({ -1, 1 }) do
		local z = onEgg(headSize, side * x, y)
		-- en cubitos los ojos miran de frente (la cara es plana)
		local turn = LobbyFauna.VOXEL and 0 or -side * 0.35
		local at = headCf * CFrame.new(side * x, y, z + 0.03 * s) * CFrame.Angles(0, turn, 0)
		b.add(Vector3.new(0.3, 0.34, 0.16) * s, at, WHITE, "eye", EGG)
		b.add(Vector3.new(0.2, 0.25, 0.12) * s, at * CFrame.new(0, -0.02 * s, -0.05 * s), iris or EYE, "eye", EGG)
		b.add(Vector3.new(0.07, 0.07, 0.05) * s, at * CFrame.new(0.04 * s, 0.06 * s, -0.11 * s), WHITE, "eye", EGG)
	end
end

-- Una pata: muslo que sale del cuerpo, la pata y la pezuña (o patita),
-- todo girando desde la cadera.
local function leg(b, i, x, z, h, w, color, footColor, footH, thighColor, bodyY)
	local pivot = CFrame.new(x, h, z)
	local fh = footColor and (footH or math.clamp(h * 0.18, 0.1, 0.35)) or 0
	local parts = {}
	parts[1] = b.tube(Vector3.new(w, h - fh + 0.1, w), CFrame.new(x, fh + (h - fh) / 2, z), color, "leg")
	parts[2] = b.egg(Vector3.new(w * 1.45, math.min(h * 0.5, 1.2) + 0.25, w * 1.6), CFrame.new(x, h + 0.05, z), thighColor or color, "leg")
	if footColor then
		parts[3] = b.tube(Vector3.new(w * 1.15, fh, w * 1.15), CFrame.new(x, fh / 2, z - 0.02), footColor, "leg", SMOOTH)
	end
	for _, p in ipairs(parts) do
		b.pivotOf[p], b.index[p] = pivot, i
	end
	local _ = bodyY
end

-- Una oreja (con su interior), que se mueve desde la base.
local function ear(b, headCf, side, x, y, z, size, color, inner, tilt)
	local base = headCf * CFrame.new(side * x, y, z) * CFrame.Angles(0, 0, -side * (tilt or 0.2))
	local p = b.egg(size, base * CFrame.new(0, size.Y * 0.42, 0), color, "ear", nil, side)
	b.pivotOf[p] = base
	if inner then
		local q = b.egg(Vector3.new(size.X * 0.6, size.Y * 0.7, size.Z * 0.6), base * CFrame.new(0, size.Y * 0.42, -size.Z * 0.28), inner, "ear", SMOOTH, side)
		b.pivotOf[q] = base
	end
end

--[[
	Un cuadrupedo. o: L, W, H (cuerpo), leg (largo de pata), color, belly,
	back (franja del lomo), chest (color del pecho o true), legColor,
	legW, hoof/paw (color del pie), footH, head (Vector3), hcolor, neck =
	{largo, grados, grosor}, neckColor, snout (Vector3), scolor, nose
	(color o false), nostrils (escala), mouth, cheek, eye (escala), iris,
	eyeY, ears (Vector3), earColor, inner, earTilt, earY, tail (Vector3),
	tailColor, tailTip, tailUp (grados), mane (color), spots = {{lado, y,
	z, tamaño}...}, spotColor, material (por defecto, pelo).
]]
local function quad(b, o)
	local legH = o.leg
	local by = legH + o.H / 2
	local mat = o.material or FUR
	b.egg(Vector3.new(o.W, o.H, o.L), CFrame.new(0, by, 0), o.color, nil, mat)
	b.egg(Vector3.new(o.W * 1.03, o.H * 1.06, o.L * 0.52), CFrame.new(0, by + o.H * 0.04, -o.L * 0.27), (o.chest and o.chest ~= true) and o.chest or o.color, nil, mat)
	b.egg(Vector3.new(o.W * 0.98, o.H * 0.98, o.L * 0.5), CFrame.new(0, by + o.H * 0.02, o.L * 0.27), o.color, nil, mat)
	if o.belly then
		b.egg(Vector3.new(o.W * 0.8, o.H * 0.45, o.L * 0.72), CFrame.new(0, legH + o.H * 0.24, 0.02), o.belly, nil, mat)
	end
	if o.back then
		b.egg(Vector3.new(o.W * 0.55, o.H * 0.25, o.L * 0.85), CFrame.new(0, by + o.H * 0.4, 0.05), o.back, nil, mat)
	end
	local bodySize = Vector3.new(o.W, o.H, o.L)
	for _, sp in ipairs(o.spots or {}) do
		-- La mancha, sobre la piel (en la superficie del ovalo del cuerpo).
		local y, z = sp[2], sp[3]
		local k = 1 - (y / (o.H / 2)) ^ 2 - (z / (o.L / 2)) ^ 2
		local x = (o.W / 2) * math.sqrt(math.max(k, 0.05))
		b.egg(Vector3.new(0.25, sp[4], sp[4] * 1.25), CFrame.new(sp[1] * (x - 0.05), by + y, z), o.spotColor or EYE, nil, mat)
	end
	local lw = o.legW or math.max(o.W * 0.22, 0.16)
	local lx, lz = o.W * 0.3, o.L * 0.33
	for i, p in ipairs({ { -lx, -lz }, { lx, -lz }, { -lx, lz }, { lx, lz } }) do
		leg(b, i, p[1], p[2], legH, lw, o.legColor or o.color, o.hoof or o.paw, o.footH, o.color, by)
	end
	local front = Vector3.new(0, by + o.H * 0.22, -o.L / 2 + o.L * 0.08)
	local headAt
	if o.neck then
		local len, up = o.neck[1], math.rad(o.neck[2])
		local dir = Vector3.new(0, math.sin(up), -math.cos(up))
		local mid = front + dir * (len / 2)
		local ncf = CFrame.lookAt(mid, mid + dir)
		b.egg(Vector3.new(o.neck[3], o.neck[3], len + o.neck[3] * 0.6), ncf, o.neckColor or o.color, "head", mat)
		if o.mane then
			b.egg(Vector3.new(o.neck[3] * 0.35, o.neck[3] * 0.7, len * 1.05), ncf * CFrame.new(0, o.neck[3] * 0.42, 0.05), o.mane, "head", FUR)
		end
		headAt = front + dir * len
	else
		headAt = front + Vector3.new(0, o.H * 0.12, -o.head.Z * 0.3)
	end
	local hc = o.hcolor or o.color
	local headCf = CFrame.new(headAt + Vector3.new(0, 0, -o.head.Z * 0.2))
	b.egg(o.head, headCf, hc, "head", mat)
	local tipCf
	if o.snout then
		local sz = -o.head.Z / 2 + o.snout.Z * 0.15
		local sc = headCf * CFrame.new(0, -o.head.Y * 0.2, sz)
		b.egg(o.snout, sc, o.scolor or hc, "head", mat)
		tipCf = sc * CFrame.new(0, 0, -o.snout.Z / 2)
		if o.nostrils then
			for _, s in ipairs({ -1, 1 }) do
				b.egg(Vector3.new(0.13, 0.1, 0.08) * o.nostrils, tipCf * CFrame.new(s * o.snout.X * 0.2, o.snout.Y * 0.05, 0.03), NOSE, "head", SMOOTH)
			end
		elseif o.nose ~= false then
			b.egg(Vector3.new(math.max(0.18, o.snout.X * 0.42), math.max(0.13, o.snout.Y * 0.32), 0.14), tipCf * CFrame.new(0, o.snout.Y * 0.22, 0.02), o.nose or NOSE, "head", SMOOTH)
		end
		if o.mouth then
			b.egg(Vector3.new(o.snout.X * 0.45, 0.05, 0.06), tipCf * CFrame.new(0, -o.snout.Y * 0.28, 0.06), NOSE, "head", SMOOTH)
		end
	else
		tipCf = headCf * CFrame.new(0, -o.head.Y * 0.1, -o.head.Z / 2)
		if o.nose ~= false then
			b.egg(Vector3.new(0.16, 0.12, 0.1), tipCf * CFrame.new(0, 0, 0.02), o.nose or NOSE, "head", SMOOTH)
		end
	end
	local ex = o.head.X * 0.24
	local ey = o.head.Y * (o.eyeY or 0.12)
	eyes(b, headCf, o.head, ex, ey, (o.eye or 1) * math.clamp(o.head.Y * 0.75, 0.55, 1.4), o.iris)
	if o.cheek then
		for _, s in ipairs({ -1, 1 }) do
			local cx, cy = o.head.X * 0.34, -o.head.Y * 0.14
			b.egg(Vector3.new(0.24, 0.14, 0.08), headCf * CFrame.new(s * cx, cy, onEgg(o.head, cx, cy) + 0.02), PINK, "head", SMOOTH)
		end
	end
	if o.ears then
		for _, s in ipairs({ -1, 1 }) do
			ear(b, headCf, s, o.head.X * 0.32, o.head.Y / 2 * (o.earY or 0.85), o.head.Z * 0.1, o.ears, o.earColor or hc, o.inner, o.earTilt)
		end
	end
	if o.mane and not o.neck then
		b.egg(Vector3.new(o.head.X * 1.55, o.head.Y * 1.5, o.head.Z * 0.7), headCf * CFrame.new(0, 0, o.head.Z * 0.3), o.mane, "head", FUR)
	end
	if o.tail then
		local base = CFrame.new(0, by + o.H * 0.2, o.L / 2 - 0.1) * CFrame.Angles(math.rad(o.tailUp or 20), 0, 0)
		local p = b.egg(o.tail, base * CFrame.new(0, 0, o.tail.Z / 2), o.tailColor or o.color, "tail", mat)
		b.pivotOf[p] = base
		if o.tailTip then
			local q = b.egg(o.tail * Vector3.new(1.15, 1.15, 0.4), base * CFrame.new(0, 0, o.tail.Z * 0.88), o.tailTip, "tail", mat)
			b.pivotOf[q] = base
		end
	end
	b.pivot = CFrame.new(front)
	b.headCf = headCf
	b.headSize = o.head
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
	tailColor, neck, neckColor, crest (color), crestSize.
]]
local function bird(b, o)
	local legLen = o.leg or 0.5
	local by = legLen + o.body.Y / 2
	b.egg(o.body, CFrame.new(0, by, 0), o.color)
	if o.belly then
		b.egg(Vector3.new(o.body.X * 0.82, o.body.Y * 0.75, o.body.Z * 0.6), CFrame.new(0, by - o.body.Y * 0.1, -o.body.Z * 0.2), o.belly)
	end
	local neck = o.neck or 0
	if neck > 0 then
		b.tube(Vector3.new(o.head * 0.45, neck + 0.2, o.head * 0.45), CFrame.new(0, by + o.body.Y * 0.35 + neck / 2, -o.body.Z * 0.35), o.neckColor or o.color, "head")
	end
	local hs = Vector3.new(o.head, o.head, o.head * 1.05)
	local headCf = CFrame.new(0, by + o.body.Y * 0.4 + neck + o.head * 0.3, -o.body.Z * 0.42)
	b.egg(hs, headCf, o.hcolor or o.color, "head")
	local bc = o.bcolor or rgb(255, 170, 50)
	local beakCf = headCf * CFrame.new(0, -o.head * 0.08, -o.head / 2 - o.beak.Z * 0.35)
	b.egg(o.beak, beakCf, bc, "head", SMOOTH)
	b.egg(o.beak * Vector3.new(0.8, 0.55, 0.8), beakCf * CFrame.new(0, -o.beak.Y * 0.45, 0.05), bc:Lerp(rgb(0, 0, 0), 0.2), "head", SMOOTH)
	eyes(b, headCf, hs, o.head * 0.26, o.head * 0.1, math.max(0.5, o.head * 1.15), o.iris)
	if o.crest then
		local cs = o.crestSize or Vector3.new(0.14, o.head * 0.6, o.head * 0.6)
		b.egg(cs, headCf * CFrame.new(0, o.head / 2 + cs.Y * 0.3, 0.05), o.crest, "head", SMOOTH)
	end
	for _, s in ipairs({ -1, 1 }) do
		local pivot = CFrame.new(s * (o.body.X / 2 - 0.1), by + o.body.Y * 0.15, 0.05)
		local w = b.egg(o.wing, pivot * CFrame.new(s * o.wing.X / 2, 0, 0), o.wingColor or o.color, "wing", nil, s)
		b.pivotOf[w] = pivot
		local tip = b.egg(Vector3.new(o.wing.X * 0.5, o.wing.Y * 0.9, o.wing.Z * 0.85), pivot * CFrame.new(s * (o.wing.X * 0.8), -0.02, o.wing.Z * 0.2),
			o.tipColor or (o.wingColor or o.color):Lerp(rgb(0, 0, 0), 0.25), "wing", nil, s)
		b.pivotOf[tip] = pivot
		if legLen > 0 then
			local lp = CFrame.new(s * o.body.X * 0.22, legLen, 0.05)
			local l = b.tube(Vector3.new(0.12, legLen + 0.1, 0.12), CFrame.new(s * o.body.X * 0.22, legLen / 2, 0.05), o.legColor or bc, "leg", SMOOTH)
			b.pivotOf[l], b.index[l] = lp, s == -1 and 1 or 2
			local toe = b.egg(Vector3.new(0.32, 0.08, 0.4), CFrame.new(s * o.body.X * 0.22, 0.04, -0.1), o.legColor or bc, "leg", SMOOTH)
			b.pivotOf[toe], b.index[toe] = lp, s == -1 and 1 or 2
		end
	end
	if o.tail then
		local base = CFrame.new(0, by + o.body.Y * 0.1, o.body.Z / 2 - 0.15) * CFrame.Angles(math.rad(20), 0, 0)
		for k = -1, 1 do
			local f = b.egg(o.tail * Vector3.new(k == 0 and 1 or 0.8, 1, k == 0 and 1 or 0.85), base * CFrame.Angles(0, k * 0.35, 0) * CFrame.new(0, 0, o.tail.Z / 2), o.tailColor or o.color, "tail")
			b.pivotOf[f] = base
		end
	end
	b.pivot = CFrame.new(0, by + o.body.Y * 0.35, -o.body.Z * 0.35)
	b.headCf = headCf
	b.headSize = hs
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
	  tasks   lo que se puede hacer con el (AnimalTasks): feed, brush,
	          milk, eggs, shear, fetch, ride...
]]
local S = {}
local MAMMAL = { "sniff", "look", "sit", "lie", "sleep", "scratch" }
local HOOVED = { "look", "sniff", "lie", "sleep", "scratch" }
local BIRD = { "peck", "look", "flap", "sleep" }

-- Un punto sobre la cara (delante de la cabeza ovalada), `out` hacia fuera.
local function onHead(b, x, y, out)
	return b.headCf * CFrame.new(x, y, onEgg(b.headSize, x, y) - (out or 0))
end
-- Un punto sobre el costado del cuerpo (lado -1/1, altura y, largo z).
local function onBody(b, side, y, z)
	local o = b.o
	local k = 1 - (y / (o.H / 2)) ^ 2 - (z / (o.L / 2)) ^ 2
	return CFrame.new(side * (o.W / 2) * math.sqrt(math.max(k, 0.05)), b.by + y, z)
end

---------------------------------------------------------------- GRANJA
S.vaca = { speed = 3.5, graze = true, curious = true, idles = HOOVED, build = function(b)
	local black = rgb(40, 38, 46)
	quad(b, { L = 4.2, W = 2.1, H = 2, leg = 1.6, color = rgb(250, 250, 246), chest = true, belly = rgb(250, 240, 236), hoof = rgb(70, 60, 60),
		head = Vector3.new(1.4, 1.35, 1.5), snout = Vector3.new(1.3, 0.85, 0.75), scolor = rgb(255, 196, 202), nostrils = 1.3, mouth = true,
		ears = Vector3.new(0.75, 0.32, 0.22), inner = PINK, earTilt = 1.35, earY = 0.55, tail = Vector3.new(0.16, 0.16, 1.7), tailTip = black, tailUp = -50,
		spots = { { 1, 0.35, -0.9, 1.1 }, { -1, 0.2, 0.8, 1.2 }, { 1, -0.1, 1.1, 0.8 }, { -1, 0.45, -1.1, 0.7 } }, spotColor = black })
	-- Una mancha en la cara, los cuernitos, la ubre y el cencerro.
	b.egg(Vector3.new(0.6, 0.55, 0.2), onHead(b, 0.25, 0.25, 0.02), black, "head")
	for _, s in ipairs({ -1, 1 }) do
		b.tube(Vector3.new(0.17, 0.5, 0.17), b.headCf * CFrame.new(s * 0.42, 0.75, 0.15) * CFrame.Angles(0, 0, -s * 0.55), rgb(240, 230, 210), "head", SMOOTH)
		b.egg(Vector3.new(0.18, 0.18, 0.18), b.headCf * CFrame.new(s * 0.62, 0.95, 0.15), rgb(200, 190, 170), "head", SMOOTH)
	end
	b.egg(Vector3.new(0.85, 0.5, 0.9), CFrame.new(0, b.legH + 0.15, 0.9), PINK, nil, SMOOTH)
	b.egg(Vector3.new(1.35, 0.3, 1.3), b.headCf * CFrame.new(0, -0.65, 0.45), rgb(170, 60, 50), "head", SMOOTH)
	b.add(Vector3.new(0.45, 0.5, 0.45), b.headCf * CFrame.new(0, -0.95, -0.05), rgb(240, 196, 70), "head", BALL, Enum.Material.Metal)
end }
S.caballo = { speed = 5, run = 16, graze = true, curious = true, idles = HOOVED, tasks = { "feed", "brush", "ride" }, build = function(b)
	local c, mane = rgb(150, 98, 60), rgb(60, 40, 30)
	quad(b, { L = 4, W = 1.6, H = 1.8, leg = 2.4, color = c, chest = true, legColor = rgb(130, 84, 52), hoof = rgb(46, 36, 32), footH = 0.35,
		head = Vector3.new(1.05, 1.1, 1.8), neck = { 1.9, 55, 1.1 }, mane = mane, snout = Vector3.new(0.85, 0.75, 0.8), scolor = rgb(120, 78, 50), nostrils = 0.9,
		ears = Vector3.new(0.22, 0.5, 0.2), inner = rgb(90, 60, 40), earTilt = 0.1, tail = Vector3.new(0.5, 0.6, 2), tailColor = mane, tailUp = -45 })
	b.egg(Vector3.new(0.6, 0.7, 0.4), b.headCf * CFrame.new(0, 0.45, -0.35) * CFrame.Angles(0.4, 0, 0), mane, "head")
	b.egg(Vector3.new(0.3, 0.9, 0.12), onHead(b, 0, 0.05, 0.02), WHITE, "head", SMOOTH)
	-- Montura con su manta y estribos.
	b.egg(Vector3.new(1.55, 0.35, 1.5), CFrame.new(0, b.by + 0.9, -0.25), rgb(120, 60, 40), nil, Enum.Material.Leather)
	b.egg(Vector3.new(1.7, 0.4, 1.1), CFrame.new(0, b.by + 0.72, -0.25), rgb(200, 60, 60), nil, Enum.Material.Fabric)
	for _, s in ipairs({ -1, 1 }) do
		b.tube(Vector3.new(0.06, 1, 0.06), CFrame.new(s * 0.86, b.by + 0.2, -0.25), rgb(60, 40, 30), nil, SMOOTH)
	end
end }
S.oveja = { speed = 3, run = 9, graze = true, idles = HOOVED, tasks = { "feed", "shear" }, build = function(b)
	local face = rgb(56, 50, 60)
	quad(b, { L = 2.4, W = 1.9, H = 1.75, leg = 0.9, color = rgb(248, 246, 240), legColor = face, hoof = rgb(30, 28, 34), head = Vector3.new(0.85, 0.9, 1),
		hcolor = face, nose = rgb(90, 80, 90), ears = Vector3.new(0.5, 0.2, 0.15), inner = PINK, earTilt = 1.4, earY = 0.5, tail = Vector3.new(0.5, 0.5, 0.45), tailColor = WHITE })
	-- La lana: muchas bolitas encima del cuerpo y un copete.
	for i = 1, 12 do
		local x = ((i % 4) - 1.5) * 0.48
		local z = ((i // 4) - 1) * 0.7
		b.add(Vector3.new(0.9, 0.9, 0.9), CFrame.new(x, b.by + 0.62 + (i % 2) * 0.08, z), WHITE, nil, BALL, FUR)
	end
	b.add(Vector3.new(0.7, 0.7, 0.7), b.headCf * CFrame.new(0, 0.45, 0.1), WHITE, "head", BALL, FUR)
	b.wool = true
end }
S.cabra = { speed = 4, run = 12, graze = true, curious = true, follows = true, idles = { "look", "jump", "sniff", "lie", "scratch" }, tasks = { "feed" }, build = function(b)
	local c = rgb(236, 230, 220)
	quad(b, { L = 2.2, W = 1.15, H = 1.25, leg = 1.2, color = c, hoof = rgb(70, 60, 56), head = Vector3.new(0.7, 0.8, 1.05), snout = Vector3.new(0.5, 0.5, 0.45),
		ears = Vector3.new(0.45, 0.16, 0.14), inner = PINK, earTilt = 1.4, earY = 0.45, tail = Vector3.new(0.2, 0.45, 0.3), tailUp = 60, iris = rgb(180, 140, 40),
		spots = { { 1, 0.2, 0.3, 0.6 }, { -1, 0.1, -0.4, 0.5 } }, spotColor = rgb(170, 130, 100) })
	for _, s in ipairs({ -1, 1 }) do
		b.tube(Vector3.new(0.12, 0.6, 0.12), b.headCf * CFrame.new(s * 0.18, 0.55, 0.25) * CFrame.Angles(-0.6, 0, 0), rgb(150, 130, 110), "head", SMOOTH)
	end
	b.egg(Vector3.new(0.2, 0.5, 0.2), b.tipCf * CFrame.new(0, -0.45, 0.1), rgb(200, 190, 176), "head")
end }
S.perro = { speed = 7, run = 15, curious = true, follows = true, idles = { "sit", "look", "sniff", "scratch", "lie", "jump" }, tasks = { "feed", "fetch" }, build = function(b)
	local black = rgb(40, 38, 44)
	quad(b, { L = 2, W = 1, H = 1, leg = 0.8, color = black, belly = WHITE, chest = WHITE, paw = WHITE, head = Vector3.new(0.9, 0.85, 0.85), snout = Vector3.new(0.5, 0.42, 0.6),
		scolor = WHITE, mouth = true, ears = Vector3.new(0.32, 0.45, 0.14), inner = PINK, earTilt = 0.7, tail = Vector3.new(0.24, 0.24, 1), tailTip = WHITE, tailUp = 40, cheek = true })
	b.egg(Vector3.new(0.18, 0.06, 0.22), b.tipCf * CFrame.new(0, -0.2, 0.14) * CFrame.Angles(0.4, 0, 0), rgb(255, 120, 140), "head", SMOOTH)
	b.egg(Vector3.new(0.8, 0.2, 0.7), b.headCf * CFrame.new(0, -0.38, 0.5), rgb(220, 60, 60), "head", SMOOTH)
	b.add(Vector3.new(0.18, 0.18, 0.18), b.headCf * CFrame.new(0, -0.52, 0.2), rgb(255, 214, 70), "head", BALL, Enum.Material.Metal)
end }
S.gato = { speed = 4, run = 13, curious = true, follows = true, idles = { "sit", "lie", "sleep", "look", "scratch" }, tasks = { "feed", "brush" }, build = function(b)
	local c = ({ rgb(240, 160, 70), rgb(110, 110, 120), rgb(40, 38, 44) })[math.random(1, 3)]
	quad(b, { L = 1.6, W = 0.8, H = 0.8, leg = 0.6, color = c, belly = WHITE, paw = WHITE, head = Vector3.new(0.85, 0.75, 0.7), snout = Vector3.new(0.4, 0.28, 0.25),
		scolor = WHITE, nose = PINK, ears = Vector3.new(0.28, 0.36, 0.1), inner = PINK, earTilt = 0.1, tail = Vector3.new(0.18, 0.18, 1.3), tailUp = 55, iris = rgb(120, 200, 90), cheek = true })
	for _, s in ipairs({ -1, 1 }) do
		for k = -1, 1, 2 do
			b.add(Vector3.new(0.45, 0.02, 0.02), b.tipCf * CFrame.new(s * 0.32, k * 0.04, 0.05) * CFrame.Angles(0, 0, s * k * 0.15), WHITE, "head")
		end
	end
end }
S.cerdo = { speed = 2.6, graze = true, curious = true, follows = true, idles = { "sniff", "roll", "lie", "sleep", "look" }, tasks = { "feed", "brush" }, build = function(b)
	local pink = rgb(255, 172, 188)
	quad(b, { L = 2.4, W = 1.7, H = 1.5, leg = 0.55, color = pink, chest = true, hoof = rgb(200, 120, 130), head = Vector3.new(1.15, 1.05, 0.95), snout = Vector3.new(0.65, 0.52, 0.35),
		scolor = rgb(255, 140, 160), nostrils = 0.9, ears = Vector3.new(0.42, 0.42, 0.12), inner = rgb(255, 140, 160), earTilt = 0.9, cheek = true, material = SMOOTH })
	local base = CFrame.new(0, b.by + 0.4, 1.15)
	for k = 0, 4 do
		local p = b.egg(Vector3.new(0.14, 0.14, 0.24), base * CFrame.Angles(0, 0, k * 1.4) * CFrame.new(0.12, 0, 0.1 + k * 0.05), pink, "tail", SMOOTH)
		b.pivotOf[p] = base
	end
	b.egg(Vector3.new(0.7, 0.25, 0.9), onBody(b, 1, 0.35, 0.3), rgb(150, 110, 80), nil, SMOOTH)
end }
S.gallina = { speed = 3, hop = 0.12, hopRate = 12, idles = BIRD, tasks = { "feed", "eggs" }, build = function(b)
	bird(b, { body = Vector3.new(1, 1, 1.25), color = rgb(252, 250, 244), belly = rgb(240, 230, 214), head = 0.62, beak = Vector3.new(0.2, 0.16, 0.34), leg = 0.45,
		wing = Vector3.new(0.18, 0.6, 0.85), wingColor = rgb(240, 236, 226), tipColor = rgb(214, 200, 180), tail = Vector3.new(0.4, 0.75, 0.3), tailColor = rgb(230, 220, 200),
		crest = rgb(236, 56, 56), crestSize = Vector3.new(0.14, 0.38, 0.45) })
	b.egg(Vector3.new(0.14, 0.28, 0.16), onHead(b, 0, -0.25, 0.08), rgb(236, 56, 56), "head", SMOOTH)
end }
S.pollito = { speed = 3.2, hop = 0.3, hopRate = 10, idles = { "peck", "look", "flap", "sleep" }, build = function(b)
	bird(b, { body = Vector3.new(0.62, 0.62, 0.66), color = rgb(255, 222, 80), head = 0.46, beak = Vector3.new(0.13, 0.1, 0.17), leg = 0.18,
		wing = Vector3.new(0.1, 0.28, 0.32), tipColor = rgb(250, 200, 60), crest = rgb(255, 236, 140), crestSize = Vector3.new(0.08, 0.18, 0.14) })
end }
S.pato = { speed = 2.4, swim = true, build = function(b)
	bird(b, { body = Vector3.new(1.05, 0.75, 1.5), color = WHITE, belly = rgb(240, 240, 236), head = 0.62, hcolor = rgb(50, 140, 84), beak = Vector3.new(0.34, 0.14, 0.46), leg = 0,
		wing = Vector3.new(0.14, 0.42, 0.95), tipColor = rgb(80, 110, 200), tail = Vector3.new(0.35, 0.25, 0.32), neck = 0.25 })
	b.egg(Vector3.new(0.55, 0.12, 0.55), CFrame.new(0, b.by + 0.45, -0.55), WHITE, "head")
end }
S.patito = { speed = 2.6, swim = true, build = function(b)
	bird(b, { body = Vector3.new(0.52, 0.42, 0.62), color = rgb(255, 222, 80), head = 0.38, beak = Vector3.new(0.2, 0.08, 0.22), leg = 0, wing = Vector3.new(0.08, 0.2, 0.36) })
end }

---------------------------------------------------------------- OTOÑO
S.ardilla = { speed = 9, hop = 0.5, hopRate = 9, shy = true, idles = { "stand", "look", "sniff", "scratch" }, tasks = { "feed" }, build = function(b)
	local c = rgb(196, 110, 56)
	quad(b, { L = 0.95, W = 0.55, H = 0.55, leg = 0.25, color = c, belly = rgb(250, 230, 200), head = Vector3.new(0.52, 0.5, 0.5), cheek = true,
		ears = Vector3.new(0.14, 0.28, 0.08), inner = PINK, earTilt = 0.05, eye = 0.85 })
	local base = CFrame.new(0, 0.55, 0.42)
	for k = 0, 2 do
		local p = b.egg(Vector3.new(0.5 - k * 0.04, 0.65, 0.5), base * CFrame.Angles(math.rad(-70 + k * 45), 0, 0) * CFrame.new(0, 0, 0.25 + k * 0.05) * CFrame.new(0, k * 0.35, 0), k == 2 and rgb(220, 140, 80) or c, "tail")
		b.pivotOf[p] = base
	end
	b.egg(Vector3.new(0.2, 0.22, 0.2), CFrame.new(0, 0.42, -0.64), rgb(150, 100, 50), nil, SMOOTH)
	b.egg(Vector3.new(0.22, 0.1, 0.22), CFrame.new(0, 0.54, -0.64), rgb(110, 80, 50), nil, SMOOTH)
end }
S.erizo = { speed = 1.6, shy = true, idles = { "sniff", "sleep", "look" }, tasks = { "feed" }, build = function(b)
	quad(b, { L = 1, W = 0.85, H = 0.65, leg = 0.15, color = rgb(120, 90, 70), head = Vector3.new(0.45, 0.42, 0.55), hcolor = rgb(230, 200, 170), snout = Vector3.new(0.22, 0.2, 0.3),
		scolor = rgb(230, 200, 170), eye = 0.8, cheek = true, ears = Vector3.new(0.13, 0.13, 0.05), earTilt = 0.4 })
	for i = 1, 14 do
		local a = (i % 5 - 2) * 0.38
		b.egg(Vector3.new(0.12, 0.5, 0.12), CFrame.new(math.sin(a) * 0.33, 0.68 + math.cos(a) * 0.1, (i // 5 - 1) * 0.28 + 0.1) * CFrame.Angles(math.rad(35), 0, -a), (i % 2 == 0) and rgb(80, 60, 50) or rgb(110, 84, 66), nil, SMOOTH)
	end
end }
S.oso = { speed = 3, run = 14, idles = { "sit", "sniff", "sleep", "scratch", "look" }, tasks = { "feed" }, build = function(b)
	local c = rgb(110, 74, 50)
	quad(b, { L = 4, W = 2.5, H = 2.5, leg = 1.3, color = c, chest = true, legW = 0.8, paw = rgb(80, 54, 38), head = Vector3.new(1.7, 1.55, 1.5), snout = Vector3.new(0.85, 0.65, 0.75),
		scolor = rgb(190, 150, 110), ears = Vector3.new(0.55, 0.55, 0.25), inner = rgb(160, 120, 90), earTilt = 0.1, earY = 0.9, tail = Vector3.new(0.4, 0.4, 0.3), mouth = true })
	b.egg(Vector3.new(1.3, 1.2, 0.5), CFrame.new(0, b.by - 0.1, -1.75), rgb(150, 110, 80))
end }
S.osezno = { speed = 3.6, idles = { "sit", "jump", "sniff", "sleep", "look" }, follows = true, build = function(b)
	quad(b, { L = 1.6, W = 1.05, H = 1.05, leg = 0.55, color = rgb(130, 90, 60), paw = rgb(100, 70, 46), head = Vector3.new(0.95, 0.9, 0.85), snout = Vector3.new(0.42, 0.32, 0.35),
		scolor = rgb(200, 160, 120), ears = Vector3.new(0.32, 0.32, 0.15), inner = rgb(200, 160, 120), earTilt = 0.1, eye = 1.05, cheek = true })
end }
S.jabali = { speed = 4, run = 11, graze = true, idles = { "sniff", "roll", "look", "lie" }, build = function(b)
	quad(b, { L = 2.6, W = 1.25, H = 1.45, leg = 0.7, color = rgb(90, 70, 58), chest = rgb(80, 62, 52), hoof = rgb(40, 34, 32), head = Vector3.new(0.95, 0.95, 1.05), snout = Vector3.new(0.55, 0.48, 0.5),
		scolor = rgb(70, 54, 46), nostrils = 0.75, ears = Vector3.new(0.28, 0.38, 0.12), inner = rgb(140, 100, 90), tail = Vector3.new(0.12, 0.12, 0.5), back = rgb(60, 46, 40) })
	for _, s in ipairs({ -1, 1 }) do
		b.tube(Vector3.new(0.09, 0.4, 0.09), b.tipCf * CFrame.new(s * 0.26, -0.05, 0.1) * CFrame.Angles(0.4, 0, s * 0.3), WHITE, "head", SMOOTH)
	end
end }
S.zorro = { speed = 6, run = 17, shy = true, idles = { "sit", "look", "sniff", "sleep", "scratch" }, build = function(b)
	local o = rgb(240, 132, 60)
	quad(b, { L = 2.2, W = 0.95, H = 0.95, leg = 0.8, color = o, belly = WHITE, chest = WHITE, legColor = rgb(60, 44, 40), head = Vector3.new(0.95, 0.85, 0.85),
		snout = Vector3.new(0.45, 0.38, 0.7), scolor = WHITE, ears = Vector3.new(0.34, 0.55, 0.14), inner = rgb(60, 44, 40), earTilt = 0.05, iris = rgb(200, 140, 40),
		tail = Vector3.new(0.65, 0.65, 1.7), tailTip = WHITE, tailUp = 25 })
end }
S.conejo = { speed = 5, run = 19, hop = 1, hopRate = 7, shy = true, idles = { "sniff", "stand", "look", "sleep" }, tasks = { "feed" }, build = function(b)
	local fur = rgb(214, 190, 160)
	quad(b, { L = 1.4, W = 0.95, H = 0.95, leg = 0.3, color = fur, belly = rgb(240, 228, 210), head = Vector3.new(0.8, 0.75, 0.75), nose = PINK, cheek = true,
		ears = Vector3.new(0.22, 0.95, 0.16), inner = PINK, earTilt = 0.12, tail = Vector3.new(0.45, 0.45, 0.35), tailColor = WHITE })
end }

---------------------------------------------------------------- BAMBU
S.panda = { speed = 2.2, idles = { "eat", "eat", "sit", "sleep", "roll" }, tasks = { "feed" }, build = function(b)
	local black = rgb(40, 38, 46)
	quad(b, { L = 3, W = 2.1, H = 2.1, leg = 1, color = WHITE, legColor = black, legW = 0.7, head = Vector3.new(1.55, 1.4, 1.35), snout = Vector3.new(0.65, 0.5, 0.45),
		ears = Vector3.new(0.5, 0.5, 0.18), earColor = black, earTilt = 0.1, earY = 0.9, eye = 1.1, cheek = true })
	b.egg(Vector3.new(2.15, 0.95, 1.05), CFrame.new(0, b.by + 0.2, -0.7), black)
	for _, s in ipairs({ -1, 1 }) do
		b.egg(Vector3.new(0.5, 0.58, 0.2), onHead(b, s * 0.36, 0.08, -0.02) * CFrame.Angles(0, 0, s * 0.35), black, "head", SMOOTH)
	end
	b.tube(Vector3.new(0.16, 1.6, 0.16), b.headCf * CFrame.new(0.5, -0.4, -0.75) * CFrame.Angles(0, 0, 0.9), rgb(120, 190, 90), "head", SMOOTH)
	b.egg(Vector3.new(0.55, 0.06, 0.22), b.headCf * CFrame.new(1.05, 0, -0.75) * CFrame.Angles(0, 0, 0.5), rgb(90, 170, 80), "head", SMOOTH)
end }
S.pandita = { speed = 2.8, follows = true, idles = { "sit", "roll", "jump", "sleep" }, build = function(b)
	local black = rgb(40, 38, 46)
	quad(b, { L = 1.4, W = 1.05, H = 1.05, leg = 0.5, color = WHITE, legColor = black, head = Vector3.new(0.95, 0.9, 0.85), ears = Vector3.new(0.32, 0.32, 0.14), earColor = black, eye = 1.1, cheek = true })
	for _, s in ipairs({ -1, 1 }) do
		b.egg(Vector3.new(0.3, 0.34, 0.14), onHead(b, s * 0.22, 0.06, -0.02), black, "head", SMOOTH)
	end
end }
S.grulla = { speed = 1.8, graze = true, shy = true, idles = { "peck", "look", "flap" }, build = function(b)
	local black = rgb(40, 38, 46)
	bird(b, { body = Vector3.new(1.05, 1.15, 1.9), color = WHITE, head = 0.48, hcolor = black, beak = Vector3.new(0.12, 0.12, 0.85), bcolor = rgb(200, 180, 120), leg = 2.4,
		legColor = black, wing = Vector3.new(0.18, 0.75, 1.45), tipColor = black, tail = Vector3.new(0.6, 0.5, 0.6), tailColor = black, neck = 1.6, neckColor = black })
	b.egg(Vector3.new(0.3, 0.14, 0.3), b.headCf * CFrame.new(0, 0.25, 0), rgb(230, 50, 50), "head", SMOOTH)
end }
S.koi = { speed = 3, swim = true, noPet = true, build = function(b)
	local c = ({ rgb(255, 120, 40), WHITE, rgb(255, 200, 60) })[math.random(1, 3)]
	local body = b.add(Vector3.new(0.75, 0.5, 1.6), CFrame.new(0, 0, 0), c, "seg", EGG)
	b.index[body] = 1
	local mid = b.add(Vector3.new(0.5, 0.36, 0.9), CFrame.new(0, 0, 0.9), c, "seg", EGG)
	b.index[mid] = 2
	local fin = b.add(Vector3.new(0.06, 0.75, 0.6), CFrame.new(0, 0, 1.5), c, "seg", EGG)
	b.index[fin] = 3
	b.add(Vector3.new(0.45, 0.22, 0.55), CFrame.new(0.15, 0.17, -0.2), rgb(255, 60, 40), nil, EGG)
	b.add(Vector3.new(0.35, 0.18, 0.45), CFrame.new(-0.12, 0.15, 0.3), WHITE, nil, EGG)
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.08, 0.12, 0.12), CFrame.new(s * 0.33, 0.08, -0.6), EYE, nil, EGG)
		b.add(Vector3.new(0.3, 0.05, 0.25), CFrame.new(s * 0.42, -0.1, -0.2) * CFrame.Angles(0, 0, s * 0.4), c, nil, EGG)
	end
	b.main = body
end }
S.ciervo = { speed = 4, run = 14, graze = true, shy = true, idles = HOOVED, tasks = { "feed" }, build = function(b)
	quad(b, { L = 3, W = 1.35, H = 1.35, leg = 1.7, color = rgb(196, 130, 80), belly = rgb(250, 236, 214), legColor = rgb(160, 104, 66), hoof = rgb(60, 46, 40), head = Vector3.new(0.8, 0.8, 1.15),
		neck = { 1.3, 58, 0.62 }, snout = Vector3.new(0.48, 0.42, 0.45), scolor = rgb(176, 116, 72), ears = Vector3.new(0.32, 0.5, 0.12), inner = PINK, earTilt = 0.6, tail = Vector3.new(0.35, 0.45, 0.3), tailColor = WHITE,
		spots = { { 1, 0.3, -0.8, 0.28 }, { 1, 0.35, 0, 0.3 }, { 1, 0.25, 0.8, 0.28 }, { -1, 0.3, -0.6, 0.28 }, { -1, 0.35, 0.3, 0.3 }, { -1, 0.25, 0.9, 0.26 } }, spotColor = WHITE })
	for _, s in ipairs({ -1, 1 }) do
		local antler = b.tube(Vector3.new(0.12, 1, 0.12), b.headCf * CFrame.new(s * 0.25, 0.85, 0.1) * CFrame.Angles(0, 0, -s * 0.35), rgb(236, 220, 190), "head", SMOOTH)
		b.tube(Vector3.new(0.1, 0.5, 0.1), antler.CFrame * CFrame.Angles(0, 0, math.rad(-90)) * CFrame.new(0, 0.15, 0) * CFrame.Angles(0.8, 0, 0) * CFrame.new(0, 0.25, 0), rgb(236, 220, 190), "head", SMOOTH)
	end
end }
S.tanuki = { speed = 3.4, curious = true, idles = MAMMAL, tasks = { "feed" }, build = function(b)
	quad(b, { L = 1.6, W = 1.05, H = 1.05, leg = 0.45, color = rgb(150, 120, 90), paw = rgb(60, 50, 44), head = Vector3.new(0.95, 0.82, 0.8), snout = Vector3.new(0.38, 0.32, 0.4),
		scolor = rgb(230, 210, 180), ears = Vector3.new(0.28, 0.28, 0.12), inner = rgb(60, 50, 44), tail = Vector3.new(0.6, 0.6, 1.05), tailTip = rgb(60, 50, 44), tailUp = -10 })
	for _, s in ipairs({ -1, 1 }) do
		b.egg(Vector3.new(0.38, 0.28, 0.14), onHead(b, s * 0.24, 0.08, -0.02), rgb(50, 44, 40), "head", SMOOTH)
	end
end }

---------------------------------------------------------------- SELVA
S.mono = { speed = 4, leap = true, curious = true, idles = { "sit", "scratch", "look", "jump" }, tasks = { "feed" }, build = function(b)
	local c, face = rgb(140, 92, 60), rgb(240, 210, 170)
	quad(b, { L = 1.1, W = 0.95, H = 1.25, leg = 0.7, color = c, belly = face, head = Vector3.new(0.9, 0.9, 0.8), snout = Vector3.new(0.6, 0.45, 0.3), scolor = face, mouth = true,
		ears = Vector3.new(0.34, 0.34, 0.1), earColor = face, earTilt = 1.45, earY = 0.15 })
	b.egg(Vector3.new(0.7, 0.55, 0.2), onHead(b, 0, 0.12, -0.02), face, "head", SMOOTH)
	local base = CFrame.new(0, 1.2, 0.5)
	for k = 0, 2 do
		local p = b.egg(Vector3.new(0.17, 0.17, 0.75), base * CFrame.Angles(math.rad(-30 - k * 35), 0, 0) * CFrame.new(0, 0, 0.35 + k * 0.6), c, "tail")
		b.pivotOf[p] = base
	end
end }
S.tucan = { speed = 9, fly = true, noPet = true, build = function(b)
	bird(b, { body = Vector3.new(0.75, 0.75, 1.25), color = rgb(30, 30, 36), belly = rgb(255, 230, 80), head = 0.58, beak = Vector3.new(0.32, 0.42, 1), bcolor = rgb(255, 150, 30), leg = 0,
		wing = Vector3.new(1.25, 0.12, 0.72), tail = Vector3.new(0.4, 0.15, 0.62) })
end }
S.loro = { speed = 10, fly = true, noPet = true, build = function(b)
	local c = ({ rgb(230, 50, 50), rgb(40, 180, 90), rgb(50, 130, 230) })[math.random(1, 3)]
	bird(b, { body = Vector3.new(0.62, 0.62, 1.15), color = c, head = 0.52, beak = Vector3.new(0.27, 0.3, 0.27), bcolor = rgb(240, 230, 200), leg = 0,
		wing = Vector3.new(1.15, 0.12, 0.62), wingColor = rgb(255, 210, 50), tipColor = rgb(50, 130, 230), tail = Vector3.new(0.25, 0.1, 1.05), tailColor = rgb(50, 130, 230) })
end }
S.rana = { speed = 3, hop = 1.2, hopRate = 5, shy = true, idles = { "look", "jump", "sit" }, build = function(b)
	local g = rgb(90, 200, 90)
	quad(b, { L = 0.85, W = 0.85, H = 0.5, leg = 0.15, color = g, belly = rgb(220, 240, 150), head = Vector3.new(0.8, 0.45, 0.5), nose = false, mouth = false, eye = 1.15, eyeY = 0.45, cheek = true,
		spots = { { 1, 0.1, 0, 0.2 }, { -1, 0.05, 0.15, 0.16 } }, spotColor = rgb(60, 150, 60), material = SMOOTH })
	b.egg(Vector3.new(0.55, 0.05, 0.08), onHead(b, 0, -0.12, 0.01), rgb(40, 100, 40), "head", SMOOTH)
end }
S.tortuga = { speed = 0.9, idles = { "sleep", "look" }, tasks = { "feed" }, build = function(b)
	quad(b, { L = 1.4, W = 1.1, H = 0.35, leg = 0.25, color = rgb(120, 170, 90), head = Vector3.new(0.45, 0.4, 0.55), eye = 0.75, cheek = true, material = SMOOTH })
	b.egg(Vector3.new(1.35, 0.9, 1.6), CFrame.new(0, 0.6, 0.05), rgb(110, 84, 50), nil, Enum.Material.Wood)
	for i = 0, 4 do
		local a = i / 5 * math.pi * 2
		b.egg(Vector3.new(0.34, 0.1, 0.34), CFrame.new(math.cos(a) * 0.36, 0.95, math.sin(a) * 0.42) * CFrame.Angles(0, a, 0.35), rgb(150, 120, 70), nil, SMOOTH)
	end
	b.egg(Vector3.new(0.4, 0.1, 0.4), CFrame.new(0, 1.05, 0), rgb(150, 120, 70), nil, SMOOTH)
end }
S.capibara = { speed = 2, graze = true, curious = true, idles = { "sit", "lie", "sleep", "look" }, tasks = { "feed", "brush" }, build = function(b)
	quad(b, { L = 2.2, W = 1.35, H = 1.25, leg = 0.5, color = rgb(160, 110, 70), head = Vector3.new(0.95, 0.9, 1.15), snout = Vector3.new(0.8, 0.65, 0.4), scolor = rgb(120, 84, 56), nostrils = 0.6,
		ears = Vector3.new(0.22, 0.22, 0.1), eye = 0.85 })
	b.add(Vector3.new(0.32, 0.32, 0.4), CFrame.new(0, b.by + 0.75, 0.1), rgb(255, 200, 60), nil, BALL, FUR)
	b.egg(Vector3.new(0.08, 0.06, 0.14), CFrame.new(0, b.by + 0.78, -0.13), rgb(255, 150, 40), nil, SMOOTH)
end }
S.jaguar = { speed = 4, run = 16, idles = { "sit", "lie", "sleep", "scratch", "look" }, build = function(b)
	quad(b, { L = 2.8, W = 1.15, H = 1.15, leg = 1, color = rgb(240, 190, 80), belly = rgb(250, 236, 200), paw = rgb(250, 236, 200), head = Vector3.new(1.05, 0.95, 0.95), snout = Vector3.new(0.55, 0.38, 0.4),
		scolor = rgb(250, 236, 200), nose = PINK, ears = Vector3.new(0.28, 0.28, 0.1), inner = rgb(60, 44, 40), tail = Vector3.new(0.24, 0.24, 2), tailTip = rgb(60, 44, 40), tailUp = -10,
		iris = rgb(200, 180, 40), spots = { { 1, 0.2, -0.9, 0.28 }, { 1, -0.1, -0.2, 0.28 }, { 1, 0.25, 0.5, 0.25 }, { 1, 0, 1.0, 0.28 }, { -1, 0.15, -0.8, 0.28 }, { -1, -0.1, 0, 0.25 }, { -1, 0.25, 0.7, 0.28 } }, spotColor = rgb(60, 44, 40) })
end }
S.mariposa = { speed = 3, fly = true, small = true, noPet = true, build = function(b)
	local c = ({ rgb(255, 120, 200), rgb(120, 200, 255), rgb(255, 210, 60), rgb(180, 120, 255) })[math.random(1, 4)]
	b.add(Vector3.new(0.09, 0.09, 0.42), CFrame.new(), rgb(40, 38, 46), nil, EGG)
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.02, 0.02, 0.3), CFrame.new(s * 0.05, 0.08, -0.32) * CFrame.Angles(0.5, s * 0.3, 0), rgb(40, 38, 46))
		b.add(Vector3.new(0.06, 0.06, 0.06), CFrame.new(s * 0.09, 0.16, -0.45), rgb(40, 38, 46), nil, BALL)
		local pivot = CFrame.new(s * 0.04, 0, 0)
		local w = b.add(Vector3.new(0.52, 0.04, 0.48), CFrame.new(s * 0.28, 0, -0.05), c, "wing", EGG, nil, s)
		b.pivotOf[w] = pivot
		local w2 = b.add(Vector3.new(0.36, 0.04, 0.32), CFrame.new(s * 0.2, 0, 0.25), c:Lerp(WHITE, 0.3), "wing", EGG, nil, s)
		b.pivotOf[w2] = pivot
	end
end }

---------------------------------------------------------------- OESTE
S.mustang = { speed = 5, run = 18, graze = true, idles = HOOVED, tasks = { "feed", "brush", "ride" }, build = function(b)
	local c, mane = rgb(196, 150, 100), rgb(90, 64, 44)
	quad(b, { L = 4, W = 1.6, H = 1.8, leg = 2.4, color = c, chest = true, legColor = rgb(170, 126, 84), hoof = rgb(46, 36, 32), footH = 0.35,
		head = Vector3.new(1.05, 1.1, 1.8), neck = { 1.9, 55, 1.1 }, mane = mane, snout = Vector3.new(0.85, 0.75, 0.8), scolor = rgb(170, 126, 84), nostrils = 0.9,
		ears = Vector3.new(0.22, 0.5, 0.2), inner = rgb(120, 90, 60), earTilt = 0.1, tail = Vector3.new(0.5, 0.6, 2), tailColor = mane, tailUp = -45,
		spots = { { 1, 0.3, 0.9, 0.7 }, { -1, 0.1, 1.1, 0.6 } }, spotColor = WHITE })
	b.egg(Vector3.new(0.6, 0.7, 0.4), b.headCf * CFrame.new(0, 0.45, -0.35) * CFrame.Angles(0.4, 0, 0), mane, "head")
end }
S.longhorn = { speed = 3, graze = true, idles = HOOVED, tasks = { "feed", "brush" }, build = function(b)
	quad(b, { L = 4.2, W = 2.1, H = 2, leg = 1.6, color = rgb(200, 120, 70), chest = true, belly = rgb(240, 220, 200), hoof = rgb(60, 46, 40), head = Vector3.new(1.35, 1.25, 1.55),
		snout = Vector3.new(1.15, 0.7, 0.65), scolor = rgb(230, 200, 170), nostrils = 1.1, ears = Vector3.new(0.6, 0.28, 0.2), earTilt = 1.3, earY = 0.55,
		tail = Vector3.new(0.16, 0.16, 1.6), tailTip = rgb(90, 60, 40), tailUp = -50, spots = { { 1, 0.3, 0.5, 1.2 }, { -1, 0.2, -0.6, 1 } }, spotColor = WHITE })
	for _, s in ipairs({ -1, 1 }) do
		local horn = b.tube(Vector3.new(0.2, 1.7, 0.2), b.headCf * CFrame.new(s * 1.15, 0.55, 0) * CFrame.Angles(0, 0, s * math.rad(-75)), rgb(240, 230, 210), "head", SMOOTH)
		b.tube(Vector3.new(0.15, 0.5, 0.15), b.headCf * CFrame.new(s * 2, 0.85, 0) * CFrame.Angles(0, 0, -s * 0.5), rgb(70, 60, 50), "head", SMOOTH)
		local _ = horn
	end
end }
S.buitre = { speed = 12, fly = true, noPet = true, build = function(b)
	bird(b, { body = Vector3.new(1.05, 0.85, 1.85), color = rgb(60, 50, 50), head = 0.52, hcolor = rgb(230, 160, 150), beak = Vector3.new(0.22, 0.26, 0.45), bcolor = rgb(240, 230, 200), leg = 0,
		wing = Vector3.new(3, 0.14, 1.2), tipColor = rgb(30, 26, 26), tail = Vector3.new(0.9, 0.14, 0.8) })
	b.egg(Vector3.new(0.85, 0.35, 0.55), CFrame.new(0, b.by + 0.45, -0.7), WHITE)
end }
S.coyote = { speed = 5, run = 17, shy = true, idles = { "sit", "look", "sniff", "howl" }, build = function(b)
	quad(b, { L = 2.3, W = 0.95, H = 0.95, leg = 0.9, color = rgb(170, 140, 110), belly = rgb(230, 214, 190), chest = rgb(220, 200, 176), head = Vector3.new(0.9, 0.85, 0.85),
		snout = Vector3.new(0.42, 0.36, 0.7), scolor = rgb(220, 200, 176), ears = Vector3.new(0.34, 0.55, 0.14), inner = rgb(90, 70, 60), earTilt = 0.05, iris = rgb(200, 160, 50),
		tail = Vector3.new(0.5, 0.5, 1.45), tailTip = rgb(60, 50, 44), tailUp = -30 })
end }
S.correcaminos = { speed = 6, run = 20, shy = true, idles = { "look", "peck" }, build = function(b)
	bird(b, { body = Vector3.new(0.62, 0.62, 1.35), color = rgb(100, 90, 140), belly = rgb(220, 210, 230), head = 0.52, beak = Vector3.new(0.13, 0.13, 0.62), bcolor = rgb(240, 170, 60), leg = 0.9,
		wing = Vector3.new(0.12, 0.42, 0.85), tail = Vector3.new(0.22, 0.22, 1.45), neck = 0.4, crest = rgb(70, 60, 120), crestSize = Vector3.new(0.14, 0.58, 0.42) })
end }
S.serpiente = { speed = 2.2, snake = true, noPet = true, build = function(b)
	for i = 0, 7 do
		local p = b.add(Vector3.new(0.48 - i * 0.03, 0.36, 0.85), CFrame.new(0, 0.18, i * 0.65), i % 2 == 0 and rgb(130, 160, 70) or rgb(200, 180, 90), "seg", EGG)
		b.index[p] = i + 1
	end
	local head = b.add(Vector3.new(0.62, 0.42, 0.7), CFrame.new(0, 0.22, -0.6), rgb(130, 160, 70), nil, EGG)
	b.main = head
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.12, 0.12, 0.08), CFrame.new(s * 0.2, 0.36, -0.86), rgb(255, 220, 60), nil, EGG)
		b.add(Vector3.new(0.05, 0.08, 0.05), CFrame.new(s * 0.2, 0.36, -0.9), EYE, nil, EGG)
	end
	b.add(Vector3.new(0.06, 0.04, 0.4), CFrame.new(0, 0.15, -1.05), rgb(230, 60, 80))
end }
S.armadillo = { speed = 2.2, shy = true, idles = { "sniff", "roll", "look" }, build = function(b)
	quad(b, { L = 1.3, W = 0.8, H = 0.6, leg = 0.25, color = rgb(170, 150, 130), head = Vector3.new(0.42, 0.42, 0.62), snout = Vector3.new(0.2, 0.2, 0.42), ears = Vector3.new(0.16, 0.26, 0.08), inner = PINK,
		tail = Vector3.new(0.16, 0.16, 0.85), eye = 0.75, material = SMOOTH })
	for i = -2, 2 do
		b.egg(Vector3.new(0.92, 0.55, 0.28), CFrame.new(0, 0.6, i * 0.25), i % 2 == 0 and rgb(140, 120, 104) or rgb(160, 140, 122), nil, Enum.Material.Slate)
	end
end }
S.rodadora = { speed = 7, roll = true, noPet = true, build = function(b)
	local core = b.add(Vector3.new(1.6, 1.6, 1.6), CFrame.new(), rgb(170, 140, 90), nil, BALL, Enum.Material.Grass)
	core.Transparency = 0.5
	for i = 0, 9 do
		b.add(Vector3.new(0.12, 0.12, 2.4), CFrame.Angles(i * 0.55, i * 1.1, i * 0.3), i % 2 == 0 and rgb(190, 160, 110) or rgb(160, 130, 90), "seg", nil, Enum.Material.Wood)
	end
end }

---------------------------------------------------------------- DESIERTO
S.camello = { speed = 2.8, graze = true, idles = { "look", "lie", "sleep", "chew" }, tasks = { "feed", "ride" }, build = function(b)
	local c = rgb(214, 170, 110)
	quad(b, { L = 3.4, W = 1.45, H = 1.65, leg = 2.6, color = c, hoof = rgb(150, 110, 70), head = Vector3.new(0.75, 0.75, 1.35), neck = { 2, 38, 0.72 }, snout = Vector3.new(0.62, 0.5, 0.55),
		nostrils = 0.6, mouth = true, ears = Vector3.new(0.16, 0.26, 0.1), tail = Vector3.new(0.16, 0.16, 1), tailTip = rgb(120, 90, 60), tailUp = -50, eye = 1.1 })
	b.egg(Vector3.new(1.25, 1.35, 1.45), CFrame.new(0, b.by + 0.95, 0.2), c)
	b.egg(Vector3.new(1.6, 0.35, 1.85), CFrame.new(0, b.by + 0.8, 0.2), rgb(200, 60, 60), nil, FUR)
	for _, s in ipairs({ -1, 1 }) do
		b.egg(Vector3.new(0.1, 0.55, 1.65), CFrame.new(s * 0.78, b.by + 0.5, 0.2), rgb(255, 200, 60), nil, FUR)
		for k = -1, 1 do
			b.add(Vector3.new(0.15, 0.15, 0.15), CFrame.new(s * 0.82, b.by + 0.16, 0.2 + k * 0.5), rgb(60, 120, 200), nil, BALL)
		end
	end
end }
S.camellito = { speed = 3, follows = true, idles = { "look", "jump", "sit" }, build = function(b)
	local c = rgb(230, 196, 140)
	quad(b, { L = 1.7, W = 0.85, H = 0.95, leg = 1.5, color = c, hoof = rgb(170, 130, 90), head = Vector3.new(0.55, 0.55, 0.85), neck = { 1.1, 42, 0.45 }, snout = Vector3.new(0.42, 0.34, 0.36),
		ears = Vector3.new(0.12, 0.2, 0.08), tail = Vector3.new(0.12, 0.12, 0.5), tailUp = -40, eye = 1.25, cheek = true })
	b.egg(Vector3.new(0.65, 0.65, 0.75), CFrame.new(0, b.by + 0.5, 0.1), c)
end }
S.escorpion = { speed = 2, noPet = true, idles = { "look" }, build = function(b)
	local c = rgb(60, 40, 40)
	quad(b, { L = 0.9, W = 0.6, H = 0.28, leg = 0.12, color = c, head = Vector3.new(0.42, 0.22, 0.32), eye = 0.5, nose = false, material = SMOOTH })
	local base = CFrame.new(0, 0.3, 0.45)
	for i = 0, 3 do
		local p = b.egg(Vector3.new(0.18, 0.18, 0.42), base * CFrame.Angles(math.rad(-40 - i * 30), 0, 0) * CFrame.new(0, 0, 0.2 + i * 0.32), i == 3 and rgb(220, 60, 60) or c, "tail", SMOOTH)
		b.pivotOf[p] = base
	end
	for _, s in ipairs({ -1, 1 }) do
		b.egg(Vector3.new(0.13, 0.11, 0.42), CFrame.new(s * 0.3, 0.2, -0.6) * CFrame.Angles(0, s * 0.4, 0), c, "head", SMOOTH)
		b.egg(Vector3.new(0.28, 0.16, 0.3), CFrame.new(s * 0.42, 0.2, -0.86), c, "head", SMOOTH)
	end
end }
S.lagartija = { speed = 8, shy = true, idles = { "look", "pushup" }, build = function(b)
	quad(b, { L = 0.95, W = 0.38, H = 0.22, leg = 0.12, color = rgb(120, 170, 110), head = Vector3.new(0.32, 0.22, 0.38), eye = 0.5, nose = false, back = rgb(90, 140, 90),
		tail = Vector3.new(0.13, 0.11, 1.05), tailTip = rgb(90, 140, 90), material = SMOOTH })
end }
S.fenec = { speed = 5, run = 14, shy = true, idles = { "sit", "look", "sleep", "scratch" }, tasks = { "feed" }, build = function(b)
	quad(b, { L = 1.2, W = 0.62, H = 0.62, leg = 0.5, color = rgb(240, 214, 160), belly = WHITE, head = Vector3.new(0.66, 0.6, 0.6), snout = Vector3.new(0.27, 0.24, 0.38), cheek = true,
		ears = Vector3.new(0.42, 0.9, 0.1), inner = PINK, earTilt = 0.35, earColor = rgb(240, 214, 160), tail = Vector3.new(0.38, 0.38, 0.9), tailTip = rgb(120, 90, 60) })
end }
S.suricata = { speed = 5, shy = true, idles = { "stand", "stand", "look", "sniff" }, build = function(b)
	quad(b, { L = 1, W = 0.48, H = 0.48, leg = 0.3, color = rgb(214, 180, 130), belly = rgb(240, 220, 180), head = Vector3.new(0.42, 0.44, 0.48), snout = Vector3.new(0.22, 0.2, 0.28),
		scolor = rgb(200, 166, 120), tail = Vector3.new(0.13, 0.13, 0.8), tailTip = rgb(60, 44, 40), tailUp = -20, ears = Vector3.new(0.12, 0.12, 0.05) })
	for _, s in ipairs({ -1, 1 }) do
		b.egg(Vector3.new(0.15, 0.16, 0.08), onHead(b, s * 0.11, 0.05, -0.01), rgb(60, 44, 40), "head", SMOOTH)
	end
end }

---------------------------------------------------------------- SABANA
S.jirafa = { speed = 2.6, graze = true, curious = true, idles = { "look", "chew", "sniff" }, tasks = { "feed" }, build = function(b)
	local spot = rgb(170, 110, 60)
	quad(b, { L = 3, W = 1.45, H = 1.65, leg = 3.6, color = rgb(240, 196, 100), hoof = rgb(80, 60, 50), head = Vector3.new(0.75, 0.75, 1.25), neck = { 5, 72, 0.62 }, mane = spot,
		snout = Vector3.new(0.52, 0.45, 0.5), scolor = rgb(230, 200, 150), nostrils = 0.5, ears = Vector3.new(0.16, 0.32, 0.1), earTilt = 1, tail = Vector3.new(0.15, 0.15, 1.5), tailTip = rgb(60, 40, 30), tailUp = -50,
		spots = { { 1, 0.4, -1, 0.5 }, { 1, -0.2, -0.3, 0.45 }, { 1, 0.3, 0.4, 0.5 }, { 1, -0.3, 1, 0.45 }, { -1, 0.3, -0.9, 0.5 }, { -1, -0.25, -0.1, 0.45 }, { -1, 0.35, 0.6, 0.5 }, { -1, -0.2, 1.1, 0.4 } }, spotColor = spot })
	for _, s in ipairs({ -1, 1 }) do
		b.tube(Vector3.new(0.13, 0.4, 0.13), b.headCf * CFrame.new(s * 0.18, 0.48, 0.2), spot, "head", SMOOTH)
		b.add(Vector3.new(0.2, 0.2, 0.2), b.headCf * CFrame.new(s * 0.18, 0.7, 0.2), rgb(60, 40, 30), "head", BALL)
	end
end }
S.elefante = { speed = 2.4, graze = true, idles = { "look", "spray", "sniff", "flapEars" }, tasks = { "feed", "brush", "ride" }, build = function(b)
	local c = rgb(160, 160, 170)
	quad(b, { L = 5, W = 3.1, H = 3.1, leg = 2.2, color = c, chest = true, legW = 1, paw = rgb(220, 214, 200), footH = 0.25, head = Vector3.new(2.1, 2.1, 1.75), nose = false,
		ears = Vector3.new(1.8, 2, 0.25), inner = rgb(220, 170, 176), earTilt = 1.25, earY = 0.15, tail = Vector3.new(0.2, 0.2, 1.2), tailTip = rgb(70, 70, 76), tailUp = -60, eye = 1.1, material = SMOOTH })
	for i = 0, 4 do
		b.egg(Vector3.new(0.68 - i * 0.07, 0.8, 0.68 - i * 0.07), b.headCf * CFrame.new(0, -0.75 - i * 0.6, -0.95 - i * 0.1), c, "head", SMOOTH)
	end
	for _, s in ipairs({ -1, 1 }) do
		b.tube(Vector3.new(0.2, 1.1, 0.2), b.headCf * CFrame.new(s * 0.55, -0.8, -0.95) * CFrame.Angles(math.rad(-60), 0, 0), WHITE, "head", SMOOTH)
	end
end }
S.elefantito = { speed = 2.8, follows = true, idles = { "jump", "spray", "sit", "sleep" }, build = function(b)
	local c = rgb(176, 176, 186)
	quad(b, { L = 2.4, W = 1.55, H = 1.55, leg = 1.1, color = c, legW = 0.52, paw = rgb(230, 224, 210), head = Vector3.new(1.2, 1.15, 0.95), nose = false,
		ears = Vector3.new(0.9, 1, 0.14), inner = rgb(230, 180, 186), earTilt = 1.25, earY = 0.15, eye = 1.1, cheek = true, material = SMOOTH })
	for i = 0, 2 do
		b.egg(Vector3.new(0.34, 0.5, 0.34), b.headCf * CFrame.new(0, -0.45 - i * 0.4, -0.55), c, "head", SMOOTH)
	end
end }
S.cebra = { speed = 4, run = 18, graze = true, shy = true, idles = HOOVED, tasks = { "feed" }, build = function(b)
	local black = rgb(40, 38, 46)
	quad(b, { L = 3.4, W = 1.4, H = 1.55, leg = 2, color = WHITE, legColor = rgb(240, 240, 240), hoof = black, head = Vector3.new(0.85, 0.85, 1.45), neck = { 1.4, 52, 0.75 }, mane = black,
		snout = Vector3.new(0.68, 0.55, 0.55), scolor = black, nostrils = 0.6, ears = Vector3.new(0.22, 0.5, 0.16), inner = black, tail = Vector3.new(0.2, 0.2, 1.3), tailTip = black, tailUp = -45 })
	-- Las rayas: anillos oscuros sobre el cuerpo, la cara y las patas.
	for i = 1, 7 do
		local z = (i - 4) * 0.42
		local k = math.sqrt(math.max(1 - (z / 1.7) ^ 2, 0.1))
		b.egg(Vector3.new(1.42 * k + 0.04, 1.57 * k + 0.04, 0.18), CFrame.new(0, b.by, z), black)
	end
	for i = 1, 3 do
		b.egg(Vector3.new(0.86, 0.12, 0.8), b.headCf * CFrame.new(0, 0.3 - i * 0.2, 0.1), black, "head")
	end
end }
S.leona = { speed = 4, run = 16, idles = { "sit", "lie", "sleep", "scratch", "look" }, build = function(b)
	quad(b, { L = 3, W = 1.25, H = 1.25, leg = 1.2, color = rgb(222, 176, 110), belly = rgb(240, 214, 170), paw = rgb(240, 214, 170), head = Vector3.new(1.05, 1, 1.05), snout = Vector3.new(0.55, 0.42, 0.42),
		scolor = rgb(240, 214, 170), nose = PINK, mouth = true, ears = Vector3.new(0.28, 0.28, 0.1), inner = rgb(140, 100, 70), tail = Vector3.new(0.2, 0.2, 2), tailTip = rgb(110, 70, 40), tailUp = -20, iris = rgb(200, 160, 40) })
end }
S.leon = { speed = 3, idles = { "lie", "sleep", "sleep", "roar", "look" }, build = function(b)
	local mane = rgb(150, 90, 50)
	quad(b, { L = 3.2, W = 1.45, H = 1.45, leg = 1.3, color = rgb(222, 176, 110), belly = rgb(240, 214, 170), paw = rgb(240, 214, 170), head = Vector3.new(1.15, 1.05, 1.15), snout = Vector3.new(0.58, 0.45, 0.42),
		scolor = rgb(240, 214, 170), nose = PINK, mouth = true, ears = Vector3.new(0.28, 0.28, 0.1), mane = mane, tail = Vector3.new(0.2, 0.2, 2), tailTip = mane, tailUp = -20, iris = rgb(200, 160, 40) })
	b.egg(Vector3.new(2.1, 2.1, 0.9), b.headCf * CFrame.new(0, 0, 0.45), mane:Lerp(rgb(0, 0, 0), 0.12), "head")
	b.egg(Vector3.new(1.6, 1.2, 1.4), CFrame.new(0, b.by + 0.3, -1.05), mane)
end }
S.nu = { speed = 4, run = 15, graze = true, idles = HOOVED, build = function(b)
	quad(b, { L = 3.2, W = 1.35, H = 1.65, leg = 1.6, color = rgb(110, 100, 100), chest = rgb(90, 84, 84), hoof = rgb(40, 36, 36), head = Vector3.new(0.85, 0.95, 1.45), snout = Vector3.new(0.72, 0.55, 0.55),
		scolor = rgb(60, 56, 56), nostrils = 0.6, ears = Vector3.new(0.38, 0.16, 0.14), earTilt = 1.2, mane = rgb(50, 46, 46), tail = Vector3.new(0.2, 0.2, 1.3), tailTip = rgb(40, 36, 36), tailUp = -45 })
	for _, s in ipairs({ -1, 1 }) do
		b.tube(Vector3.new(0.17, 0.75, 0.17), b.headCf * CFrame.new(s * 0.5, 0.55, 0.2) * CFrame.Angles(0, 0, s * math.rad(-70)), rgb(60, 56, 56), "head", SMOOTH)
		b.tube(Vector3.new(0.13, 0.4, 0.13), b.headCf * CFrame.new(s * 0.82, 0.75, 0.2), rgb(60, 56, 56), "head", SMOOTH)
	end
	b.egg(Vector3.new(0.32, 0.6, 0.25), b.tipCf * CFrame.new(0, -0.45, 0.15), rgb(50, 46, 46), "head")
end }
S.avestruz = { speed = 4, run = 18, shy = true, idles = { "look", "peck", "flap" }, tasks = { "feed" }, build = function(b)
	bird(b, { body = Vector3.new(1.7, 1.45, 2.1), color = rgb(40, 38, 46), head = 0.52, hcolor = rgb(230, 200, 190), beak = Vector3.new(0.27, 0.16, 0.42), bcolor = rgb(240, 200, 150),
		leg = 2.8, legColor = rgb(240, 200, 180), wing = Vector3.new(0.25, 0.85, 1.25), wingColor = WHITE, tipColor = rgb(240, 240, 240), tail = Vector3.new(1, 0.65, 0.55), tailColor = WHITE, neck = 2.2, neckColor = rgb(230, 200, 190) })
end }
S.rinoceronte = { speed = 2.4, graze = true, idles = { "look", "lie", "sleep", "sniff" }, tasks = { "feed", "brush" }, build = function(b)
	local c = rgb(150, 146, 150)
	quad(b, { L = 4.4, W = 2.5, H = 2.3, leg = 1.3, color = c, chest = true, legW = 0.8, paw = rgb(110, 106, 110), head = Vector3.new(1.45, 1.35, 2), nose = false,
		ears = Vector3.new(0.32, 0.5, 0.18), inner = PINK, tail = Vector3.new(0.18, 0.18, 0.8), tailTip = rgb(60, 56, 60), tailUp = -50, eye = 0.85, material = Enum.Material.Slate })
	b.egg(Vector3.new(0.5, 1.2, 0.5), onHead(b, 0, 0.3, 0.1) * CFrame.Angles(-0.35, 0, 0) * CFrame.new(0, 0.5, 0), rgb(220, 214, 200), "head", SMOOTH)
	b.egg(Vector3.new(0.34, 0.6, 0.34), b.headCf * CFrame.new(0, 0.75, -0.3) * CFrame.Angles(-0.2, 0, 0), rgb(220, 214, 200), "head", SMOOTH)
	b.add(Vector3.new(0.36, 0.36, 0.36), CFrame.new(0.3, b.by + 1.25, 0.6), rgb(150, 110, 70), nil, BALL, FUR)
	b.egg(Vector3.new(0.08, 0.08, 0.22), CFrame.new(0.3, b.by + 1.3, 0.32), rgb(240, 60, 50), nil, SMOOTH)
end }

---------------------------------------------------------------- INVIERNO
S.pinguino = { speed = 2.5, waddle = true, curious = true, idles = { "look", "flap", "sleep" }, tasks = { "feed" }, build = function(b)
	local black = rgb(36, 36, 46)
	b.egg(Vector3.new(1.15, 1.8, 1.05), CFrame.new(0, 1.05, 0), black, nil, SMOOTH)
	b.egg(Vector3.new(0.9, 1.45, 0.4), CFrame.new(0, 0.95, -0.38), WHITE, nil, SMOOTH)
	local hs = Vector3.new(0.85, 0.7, 0.8)
	local headCf = CFrame.new(0, 2.1, -0.05)
	b.egg(hs, headCf, black, "head", SMOOTH)
	b.headCf, b.headSize = headCf, hs
	b.egg(Vector3.new(0.6, 0.38, 0.2), onHead(b, 0, -0.1, -0.02), WHITE, "head", SMOOTH)
	b.egg(Vector3.new(0.26, 0.15, 0.38), onHead(b, 0, -0.1, 0.12), rgb(255, 170, 50), "head", SMOOTH)
	b.egg(Vector3.new(0.55, 0.3, 0.2), CFrame.new(0, 1.65, -0.45), rgb(255, 196, 60), nil, SMOOTH)
	eyes(b, headCf, hs, 0.2, 0.08, 0.7)
	for _, s in ipairs({ -1, 1 }) do
		local w = b.egg(Vector3.new(0.18, 1.1, 0.55), CFrame.new(s * 0.6, 1.1, 0), black, "wing", SMOOTH, s)
		b.pivotOf[w] = CFrame.new(s * 0.52, 1.6, 0)
		local l = b.egg(Vector3.new(0.34, 0.15, 0.5), CFrame.new(s * 0.24, 0.08, -0.12), rgb(255, 170, 50), "leg", SMOOTH)
		b.pivotOf[l], b.index[l] = CFrame.new(s * 0.24, 0.2, -0.12), s == -1 and 1 or 2
	end
	b.pivot = CFrame.new(0, 1.85, 0)
	b.legH = 0.2
	b.len = 1
end }
S.osopolar = { speed = 3, run = 13, idles = { "sit", "sniff", "sleep", "look", "roll" }, tasks = { "feed" }, build = function(b)
	quad(b, { L = 4.4, W = 2.5, H = 2.5, leg = 1.4, color = rgb(246, 246, 240), chest = true, legW = 0.8, paw = rgb(230, 230, 222), head = Vector3.new(1.5, 1.35, 1.7),
		snout = Vector3.new(0.75, 0.6, 0.75), ears = Vector3.new(0.42, 0.38, 0.18), inner = rgb(200, 200, 200), earTilt = 0.1, earY = 0.9, tail = Vector3.new(0.4, 0.4, 0.3), mouth = true })
end }
S.oseznopolar = { speed = 3.6, follows = true, idles = { "sit", "jump", "roll", "sleep" }, build = function(b)
	quad(b, { L = 1.7, W = 1.15, H = 1.15, leg = 0.6, color = rgb(250, 250, 246), paw = rgb(234, 234, 228), head = Vector3.new(0.95, 0.9, 0.85), snout = Vector3.new(0.38, 0.32, 0.36),
		ears = Vector3.new(0.27, 0.27, 0.13), inner = rgb(210, 210, 210), earTilt = 0.1, cheek = true, eye = 1.05 })
end }
S.foca = { speed = 1.9, curious = true, idles = { "clap", "sleep", "look" }, tasks = { "feed" }, build = function(b)
	b.egg(Vector3.new(1.45, 1.15, 2.7), CFrame.new(0, 0.58, 0), rgb(140, 150, 166), nil, SMOOTH)
	for i = 1, 6 do
		b.egg(Vector3.new(0.1, 0.25, 0.25), CFrame.new((i % 2 == 0 and 1 or -1) * 0.68, 0.7, (i - 3.5) * 0.4), rgb(110, 120, 136), nil, SMOOTH)
	end
	local hs = Vector3.new(1, 0.92, 1)
	local headCf = CFrame.new(0, 1.18, -1.2)
	b.egg(hs, headCf, rgb(150, 160, 176), "head", SMOOTH)
	b.headCf, b.headSize = headCf, hs
	b.egg(Vector3.new(0.5, 0.36, 0.3), onHead(b, 0, -0.15, -0.05), rgb(200, 206, 216), "head", SMOOTH)
	b.egg(Vector3.new(0.16, 0.12, 0.1), onHead(b, 0, -0.06, 0.08), NOSE, "head", SMOOTH)
	for _, s in ipairs({ -1, 1 }) do
		b.add(Vector3.new(0.42, 0.02, 0.02), onHead(b, s * 0.25, -0.15, 0.05) * CFrame.Angles(0, 0, s * 0.1), WHITE, "head")
	end
	eyes(b, headCf, hs, 0.22, 0.12, 0.95)
	for _, s in ipairs({ -1, 1 }) do
		local f = b.egg(Vector3.new(0.65, 0.14, 0.45), CFrame.new(s * 0.95, 0.25, -0.5), rgb(120, 130, 146), "wing", SMOOTH, s)
		b.pivotOf[f] = CFrame.new(s * 0.65, 0.25, -0.5)
	end
	local base = CFrame.new(0, 0.2, 1.25)
	local t = b.egg(Vector3.new(1.05, 0.16, 0.55), base * CFrame.new(0, 0, 0.25), rgb(120, 130, 146), "tail", SMOOTH)
	b.pivotOf[t] = base
	b.pivot = CFrame.new(0, 1, -0.8)
	b.legH = 0.2
	b.len = 2.7
end }
S.reno = { speed = 3.5, run = 13, graze = true, shy = true, idles = HOOVED, tasks = { "feed", "ride" }, build = function(b)
	quad(b, { L = 3, W = 1.45, H = 1.45, leg = 1.6, color = rgb(150, 110, 80), belly = rgb(240, 230, 214), chest = rgb(240, 230, 214), hoof = rgb(60, 46, 40), head = Vector3.new(0.85, 0.85, 1.15),
		neck = { 1.1, 52, 0.75 }, neckColor = rgb(240, 230, 214), snout = Vector3.new(0.52, 0.42, 0.45), ears = Vector3.new(0.34, 0.34, 0.12), inner = PINK, earTilt = 0.8,
		tail = Vector3.new(0.3, 0.3, 0.3), tailColor = WHITE })
	for _, s in ipairs({ -1, 1 }) do
		local base = b.headCf * CFrame.new(s * 0.28, 0.45, 0.1)
		b.tube(Vector3.new(0.12, 1.3, 0.12), base * CFrame.Angles(0, 0, -s * 0.4) * CFrame.new(0, 0.6, 0), rgb(236, 220, 190), "head", SMOOTH)
		b.tube(Vector3.new(0.1, 0.6, 0.1), base * CFrame.Angles(0, 0, -s * 0.4) * CFrame.new(0, 0.5, 0) * CFrame.Angles(0.9, 0, 0) * CFrame.new(0, 0.3, 0), rgb(236, 220, 190), "head", SMOOTH)
		b.tube(Vector3.new(0.1, 0.5, 0.1), base * CFrame.Angles(0, 0, -s * 0.4) * CFrame.new(0, 0.95, 0) * CFrame.Angles(-0.7, 0, 0) * CFrame.new(0, 0.25, 0), rgb(236, 220, 190), "head", SMOOTH)
	end
	b.egg(Vector3.new(0.95, 0.2, 0.55), b.headCf * CFrame.new(0, -0.55, 0.6), rgb(200, 50, 50), "head", SMOOTH)
	b.add(Vector3.new(0.32, 0.32, 0.32), b.headCf * CFrame.new(0, -0.75, 0.3), rgb(255, 210, 60), "head", BALL, Enum.Material.Metal)
end }
S.zorroartico = { speed = 6, run = 17, shy = true, idles = { "sit", "look", "sniff", "sleep", "pounce" }, build = function(b)
	quad(b, { L = 2, W = 0.95, H = 0.95, leg = 0.7, color = rgb(246, 248, 252), paw = rgb(230, 234, 240), head = Vector3.new(0.9, 0.8, 0.8), snout = Vector3.new(0.42, 0.34, 0.55),
		ears = Vector3.new(0.28, 0.42, 0.12), inner = rgb(210, 214, 222), earTilt = 0.05, tail = Vector3.new(0.7, 0.7, 1.55), tailUp = 20, iris = rgb(80, 140, 200) })
end }
S.liebre = { speed = 5, run = 19, hop = 1, hopRate = 7, shy = true, idles = { "sniff", "stand", "look" }, tasks = { "feed" }, build = function(b)
	quad(b, { L = 1.5, W = 0.95, H = 1, leg = 0.35, color = rgb(250, 252, 255), head = Vector3.new(0.8, 0.75, 0.75), nose = PINK, cheek = true,
		ears = Vector3.new(0.22, 1.05, 0.16), inner = PINK, earTilt = 0.15, earColor = rgb(250, 252, 255) })
	for _, s in ipairs({ -1, 1 }) do
		b.egg(Vector3.new(0.24, 0.24, 0.18), b.headCf * CFrame.new(s * 0.27, 1.25, 0.08), rgb(40, 38, 46), "ear")
	end
end }

---------------------------------------------------------------- NOOBS
--[==[
	EL NOOB (10/10/2026): el modelo que dejo el dueño en el Explorador (R6
	clasico: cabeza amarilla con su cara, torso azul, piernas verdes),
	copiado pieza a pieza para que viva en el codigo. Salen de los portales
	del borde de cada zona y hacen con los animales lo mismo que el jugador
	(ver noobThink). Brazos ("arm") y piernas giran desde el hombro y la
	cadera.
]==]
local NOOB_YELLOW, NOOB_BLUE, NOOB_GREEN = Color3.new(0.960784, 0.803922, 0.188235), Color3.new(0.0509804, 0.411765, 0.67451), Color3.new(0.643137, 0.741176, 0.278431)
-- biped: brazos y piernas que giran hacia DELANTE (03/11/2026: el dueño vio
-- que los brazos se le iban atrás y al sentarse/montar doblaba las piernas
-- hacia atrás: el signo de los ángulos estaba al revés para una persona).
--[[
	(21/11/2026) LA ROPA DE LOS NOOBS, de verdad (el dueño: "la ropa es muy
	sencilla y los sombreros no se ven bien, no se ve nada orgánico y bien
	trabajado"). El noob es ahora un cuerpo R6 con sus nombres (Torso, Head,
	Left Arm...) y un Humanoid (sin nombre ni vida a la vista) para que se le
	pongan una CAMISA y un PANTALÓN de Roblox de verdad, dibujados para cada
	uno de los 40 trajes (Animales/RopaNoob: tela con grano, cuadros, peto,
	chaleco, botones, bolsillos, faja, kimono, abrigo acolchado, botas...), y
	un SOMBRERO de malla 3D generada en Studio (paja, vaquero, lana, cónico,
	safari, casco, turbante, fez, orejeras...). Cada zona, 5
	trajes, por turnos.
]]
local RopaNoob, Trajes = nil, nil
pcall(function()
	RopaNoob = require(Modules:WaitForChild("Animales"):WaitForChild("RopaNoob"))
	Trajes = require(Modules.Animales:WaitForChild("RopaNoobTrajes"))
end)
local turnoRopa = {}
local function rgbT(t)
	return Color3.fromRGB(t[1], t[2], t[3])
end

--[[
	(22/11/2026) VESTIR A UN NOOB con el traje n de su zona (de los 20 de
	Animales/RopaNoobTrajes): el color de debajo, la camisa y el pantalón de
	Roblox, el sombrero (malla 3D, su sitio en la cabeza y su tinte) y la
	mochila (se ve o no). Los del portal cambian de traje cada vez que salen
	(del 1 al 15); los de oficio llevan ropa de trabajo (16 a 20).
]]
local lookRng = Random.new(2211)
function LobbyFauna.vestirNoob(b, zona, n, look)
	local r = b.ropa
	local lista = Trajes and Trajes.ZONAS[zona]
	if not (r and lista) then
		return nil
	end
	n = math.clamp(n, 1, #lista)
	local t = lista[n]
	-- (22/11/2026) EL LOOK: sombrero, tinte y accesorios (aparte del traje)
	local looks = RopaNoob and RopaNoob.LOOKS and RopaNoob.LOOKS[zona]
	local L = nil
	if looks then
		look = look or lookRng:NextInteger(1, #looks)
		L = looks[math.clamp(look, 1, #looks)]
		t = table.clone(t)
		t.hat, t.tint = L.hat, L.tint
		b.look = look
	end
	local ids = Trajes.IDS[zona] and Trajes.IDS[zona][n]
	r.torso.Color = rgbT(t.c)
	for _, leg in ipairs(r.piernas) do
		leg.Color = rgbT(t.p)
	end
	if ids then
		r.shirt.ShirtTemplate = ids.shirt
		r.pants.PantsTemplate = ids.pants
	end
	local hat = RopaNoob and RopaNoob.SOMBREROS[t.hat]
	if hat then
		local sz = Vector3.new(hat.size[1], hat.size[2], hat.size[3])
		r.hat.Size = sz
		b.rest[r.hat] = CFrame.new(0, hat.y, hat.z or 0) * CFrame.Angles(0, math.rad(hat.rot or 0), 0)
		r.hatMesh.MeshId = hat.mesh
		r.hatMesh.TextureId = hat.tex
		r.hatMesh.Scale = Vector3.new(sz.X / hat.ms[1], sz.Y / hat.ms[2], sz.Z / hat.ms[3])
		if t.tint then
			local c = rgbT(t.tint)
			r.hatMesh.VertexColor = Vector3.new(0.45 + c.R * 0.7, 0.45 + c.G * 0.7, 0.45 + c.B * 0.7)
		else
			r.hatMesh.VertexColor = Vector3.one
		end
		r.hat.Transparency = 0
	else
		r.hat.Transparency = 1
	end
	local mochila = false
	for _, e in ipairs(t.e3d or {}) do
		if e == "mochila" then
			mochila = true
		end
	end
	for _, p in ipairs(r.mochila) do
		p.Transparency = mochila and 0 or 1
	end
	-- los accesorios del look
	if r.acc and RopaNoob and RopaNoob.ACCESORIOS then
		local usadas = { torso = 0, head = 0 }
		local function ponerPieza(pz)
			local rol = pz[1] == "head" and "head" or (pz[1] == "hat" and "head" or "torso")
			if pz[1] == "torso" and mochila and math.abs(pz[3].Position.Z) < 0.01 and pz[2].Z > 1 and pz[2].Y > 2 then
				-- (una bandolera no va con la mochila: se cruzarían)
				return
			end
			usadas[rol] += 1
			local p = r.acc[rol][usadas[rol]]
			if not p then
				return
			end
			local cf = pz[3]
			if type(cf) == "table" then
				-- relativo al sombrero (pluma, flor)
				local h = hat
				if not h then
					p.Transparency = 1
					return
				end
				local w, hh = h.size[1], h.size[2]
				cf = CFrame.new(0, h.y, h.z or 0) * CFrame.Angles(0, math.rad(h.rot or 0), 0) * CFrame.new(cf.x * w, cf.y * hh, cf.z * w) * CFrame.Angles(0, 0, cf.rot or 0)
			end
			local col, mat = nil, pz[5]
			if pz[4] == "acc" then
				col = rgbT(L.c1)
			elseif pz[4] == "acc2" then
				col = rgbT(L.c2)
			else
				local fx = RopaNoob.FIJOS[pz[4]]
				col, mat = fx[1], mat or fx[2]
			end
			p.Shape = pz[6] == "bola" and Enum.PartType.Ball or (pz[6] == "cil" and Enum.PartType.Cylinder or Enum.PartType.Block)
			p.Size = pz[2]
			p.Color = col
			p.Material = mat or Enum.Material.SmoothPlastic
			p.Transparency = pz[4] == "vidrio" and 0.35 or (pz[4] == "oscuro" and 0.1 or 0)
			b.rest[p] = cf
		end
		for _, nombre in ipairs(L and L.acc or {}) do
			for _, pz in ipairs(RopaNoob.ACCESORIOS[nombre] or {}) do
				ponerPieza(pz)
			end
		end
		for rol, lista2 in pairs(r.acc) do
			for k = usadas[rol] + 1, #lista2 do
				lista2[k].Transparency = 1
			end
		end
	end
	b.traje = n
	return t
end

S.noob = { speed = 6, noPet = true, biped = true, build = function(b, zona)
	local torso = b.add(Vector3.new(2, 2, 1), CFrame.new(0, 3, 0), NOOB_BLUE)
	torso.Name = "Torso"
	local head = b.add(Vector3.new(2, 1, 1), CFrame.new(0, 4.5, 0), NOOB_YELLOW, "head")
	head.Name = "Head"
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Head
	mesh.Scale = Vector3.new(1.25, 1.25, 1.25)
	mesh.Parent = head
	local face = Instance.new("Decal")
	face.Name = "face"
	face.Texture = "rbxassetid://144080495"
	face.Face = Enum.NormalId.Front
	face.Parent = head
	local piernas = {}
	for _, s in ipairs({ -1, 1 }) do
		local lado = s == 1 and "Right" or "Left"
		local legPart = b.add(Vector3.new(1, 2, 1), CFrame.new(s * 0.5, 1, 0), NOOB_GREEN, "leg", nil, nil, s)
		legPart.Name = lado .. " Leg"
		b.pivotOf[legPart], b.index[legPart] = CFrame.new(s * 0.5, 2, 0), s == -1 and 1 or 2
		table.insert(piernas, legPart)
		local arm = b.add(Vector3.new(1, 2, 1), CFrame.new(s * 1.5, 3, 0), NOOB_YELLOW, "arm", nil, nil, s)
		arm.Name = lado .. " Arm"
		b.pivotOf[arm] = CFrame.new(s * 1.5, 3.8, 0)
	end
	if Trajes and Trajes.ZONAS[zona] then
		-- la ropa de Roblox de verdad (necesita un Humanoid en el modelo)
		local hum = Instance.new("Humanoid")
		hum.RigType = Enum.HumanoidRigType.R6
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		hum.NameDisplayDistance = 0
		pcall(function()
			hum.EvaluateStateMachine = false
		end)
		hum.Parent = b.model
		local shirt = Instance.new("Shirt")
		shirt.Parent = b.model
		local pants = Instance.new("Pants")
		pants.Parent = b.model
		-- el sombrero (malla 3D) y la mochila (se ven o no según el traje)
		local hat = b.add(Vector3.new(1, 1, 1), CFrame.new(0, 5.3, 0), Color3.new(1, 1, 1), "head")
		hat.Name = "Sombrero"
		local hm = Instance.new("SpecialMesh")
		hm.MeshType = Enum.MeshType.FileMesh
		hm.Parent = hat
		local mochila = {
			b.add(Vector3.new(1.4, 1.5, 0.6), CFrame.new(0, 3.05, 0.8), Color3.fromRGB(110, 86, 58), nil, nil, Enum.Material.Fabric),
			b.add(Vector3.new(1.2, 0.5, 0.35), CFrame.new(0, 2.55, 1.18), Color3.fromRGB(96, 74, 50), nil, nil, Enum.Material.Fabric),
			b.add(Vector3.new(1.45, 0.4, 0.66), CFrame.new(0, 3.85, 0.8), Color3.fromRGB(96, 74, 50), nil, nil, Enum.Material.Fabric),
		}
		for _, p in ipairs(mochila) do
			p.Name = "Mochila"
		end
		-- (22/11/2026) las piezas de los ACCESORIOS (cinturón, bufanda, gafas,
		-- pluma...): se visten según el look (RopaNoob.LOOKS); las que no se
		-- usan, invisibles
		local acc = { torso = {}, head = {} }
		for k = 1, 10 do
			local p = b.add(Vector3.new(0.2, 0.2, 0.2), CFrame.new(0, 3, 0), Color3.new(1, 1, 1), nil)
			p.Name = "Accesorio"
			p.Transparency = 1
			acc.torso[k] = p
		end
		for k = 1, 5 do
			local p = b.add(Vector3.new(0.2, 0.2, 0.2), CFrame.new(0, 4.5, 0), Color3.new(1, 1, 1), "head")
			p.Name = "Accesorio"
			p.Transparency = 1
			acc.head[k] = p
		end
		b.ropa = { torso = torso, piernas = piernas, shirt = shirt, pants = pants, hat = hat, hatMesh = hm, mochila = mochila, acc = acc, face = face }
		-- el primer traje: por turnos (1 a 15), y un look al azar
		turnoRopa[zona] = (turnoRopa[zona] or 0) % 15 + 1
		LobbyFauna.vestirNoob(b, zona, turnoRopa[zona])
	end
	b.pivot = CFrame.new(0, 4, 0)
	b.legH = 2
	b.len = 1
	b.headSize = Vector3.new(2, 1, 1)
	b.headCf = CFrame.new(0, 4.5, 0)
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
	-- (21/11/2026) el estanque de los koi, ahora un LAGO grande (Lobby.LAGOONS):
	-- los peces nadan por todo él y las garzas pasean por la orilla
	{ "grulla", 3, "bambu", home = "koi", range = 32 },
	{ "koi", 10, "bambu", circle = { "koi", 15, -0.05 } },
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
	-- (21/11/2026) más sitio en el hielo (antes no se movían casi)
	-- (21/11/2026, el dueño: "saturados en el mismo sitio; que sean varias
	-- líneas de pingüinos por la zona y varias focas así") cuatro filas de
	-- pingüinos y tres grupos de focas, cada uno en su sitio de la zona
	{ "pinguino", 5, "invierno", caravan = true, home = "frozenLake", range = 26 },
	{ "pinguino", 4, "invierno", caravan = true, home = "pinguinosEste", range = 14 },
	{ "pinguino", 4, "invierno", caravan = true, home = "pinguinosEntrada", range = 14 },
	{ "pinguino", 4, "invierno", caravan = true, home = "pinguinosFondo", range = 14 },
	{ "osopolar", 1, "invierno", family = { "oseznopolar", 2 } },
	{ "foca", 2, "invierno", home = "frozenLake", range = 18 },
	{ "foca", 2, "invierno", home = "focasHielo", range = 9 },
	{ "foca", 2, "invierno", home = "focasRoca", range = 10 },
	{ "reno", 4, "invierno", herd = true },
	{ "liebre", 2, "invierno" },
	{ "zorroartico", 1, "invierno", chase = "liebre" },
	-- Los noobs (salen de los portales del borde: ver noobThink). (21/11/2026,
	-- el dueño: "que salgan más noobs del portal") cinco por zona, uno por traje.
	{ "noob", 5, "granja", noob = true }, { "noob", 5, "otono", noob = true }, { "noob", 5, "bambu", noob = true },
	{ "noob", 5, "selva", noob = true }, { "noob", 5, "oeste", noob = true }, { "noob", 5, "desierto", noob = true },
	{ "noob", 5, "sabana", noob = true }, { "noob", 5, "invierno", noob = true },
	-- (22/11/2026) LOS NOOBS DE OFICIO: ocho por zona (con el pueblito), con
	-- ropa de trabajo, haciendo las actividades de su zona (ActividadesNoob)
	{ "noob", 8, "granja", oficio = true }, { "noob", 8, "otono", oficio = true }, { "noob", 8, "bambu", oficio = true },
	{ "noob", 8, "selva", oficio = true }, { "noob", 8, "oeste", oficio = true }, { "noob", 8, "desierto", oficio = true },
	{ "noob", 8, "sabana", oficio = true }, { "noob", 8, "invierno", oficio = true },
}

-- Lo que no se pisa (el granero, la piramide...): landmark -> radio.
-- (Desde el 09/10/2026 salen de Lobby.LANDMARKS: lo que aparta cada sitio.)
local OBSTACLES = {}
for name, l in pairs(Lobby.LANDMARKS) do
	if (l[4] or 0) > 0 then
		OBSTACLES[name] = l[4]
	end
end
LobbyFauna.OBSTACLES = OBSTACLES

local function yawTo(dir)
	return math.atan2(-dir.X, -dir.Z)
end

local function flat(v)
	return Vector3.new(v.X, 0, v.Z)
end

-- Una dirección sin largo (dos puntos iguales) daba NaN con .Unit y el
-- animal se perdía (03/11/2026): con esto sale una dirección cualquiera.
local function unit(v)
	if v.Magnitude > 1e-4 then
		return v.Unit
	end
	return Vector3.new(1, 0, 0)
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
-- (15/11/2026) Un animal suelto, quieto, para que los DEMÁS vean a quien
-- lo monta (MountsClient): el modelo y la pose de cada pieza respecto al
-- suelo bajo el animal.
-- (16/11/2026) la montura que ven los DEMÁS (MountsClient), voxel y con
-- sus clips de montar. Devuelve el modelo, su animador y el gestor.
local mountGestor = nil
function LobbyFauna.voxelMount(kind)
	if not (Voxel and Voxel.Data[kind]) then
		return nil
	end
	mountGestor = mountGestor or Voxel.AA.gestor()
	local m = Voxel.CA.construir(kind, CFrame.new(0, -500, 0), nil, voxelEscala(kind))
	local a = mountGestor:agregar(m, { semilla = math.random(1, 1e6) })
	a.montado = true
	return m, a, mountGestor
end

function LobbyFauna.mountModel(kind)
	local def = S[kind]
	if not def then
		return nil
	end
	local b = newBody(kind)
	def.build(b)
	return b.model, b.rest
end

function LobbyFauna.create(folder)
	local self = { player = nil, playerSpeed = 0, playerYaw = 0 }
	local rng = Random.new(77)
	local groundY = (Lobby.GRASS_TOP or -0.25) + 0.12
	--[[
		(21/11/2026, el dueño: "los pingüinos y las focas están debajo del
		hielo") En las zonas el suelo no es plano: el hielo del lago helado
		queda 1,3 studs por encima de BIOME_Y y los animales se hundían.
		Ahora se mira la altura del TERRENO de verdad (rayo, guardado por
		casillas de 2 studs; sin el agua: se pisa el fondo, pero el agua ya la
		evitan). En el parque, plano como siempre.
	]]
	local alturas = {}
	local rayoTerreno = nil
	local function alturaSuelo(p)
		local base = Lobby.groundY(p)
		if base ~= Lobby.BIOME_Y then
			return base
		end
		if not rayoTerreno then
			-- (en las pruebas de Lune no hay rayos: el suelo de siempre)
			local ok, rp = pcall(function()
				local r = RaycastParams.new()
				r.FilterType = Enum.RaycastFilterType.Include
				r.FilterDescendantsInstances = { workspace.Terrain }
				r.IgnoreWater = true
				return r
			end)
			if not ok then
				return base
			end
			rayoTerreno = rp
		end
		local k = math.floor(p.X / 2) * 100000 + math.floor(p.Z / 2)
		local y = alturas[k]
		if y == nil then
			local okR, r = pcall(function()
				return workspace:Raycast(Vector3.new(p.X, base + 30, p.Z), Vector3.new(0, -60, 0), rayoTerreno)
			end)
			if not okR or not r then
				return base -- (aún sin cargar: no se guarda)
			end
			y = math.clamp(r.Position.Y, base - 3, base + 4)
			alturas[k] = y
		end
		return y
	end
	local PARK_MAX = Lobby.AVENUE_RADIUS + 60

	local obstacles = {}
	for name, r in pairs(OBSTACLES) do
		table.insert(obstacles, { name = name, at = Lobby.landmark(name), r = r })
	end
	-- Y las lagunas (las de agua: el lago helado si se pisa).
	for i, l in ipairs(Lobby.LAGOONS or {}) do
		if l[5] ~= "hielo" then
			local b = Lobby.BIOME_BY_ID[l[1] ]
			table.insert(obstacles, { name = "laguna" .. i, at = Lobby.polar(b.angle + l[2], l[3], 0), r = l[4] + 1.5 })
		end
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

	--[[
		(21/11/2026, el dueño: "que los animales no estén escondidos o
		atraviesen cosas") EL MAPA DE LO QUE NO SE PISA (Lobby.mapaObstaculos,
		lo hace el servidor): troncos, rocas, faroles, casas, muros... Se lee
		cuando llega. Y en las zonas no se meten en el bosque del fondo, junto
		a los peñascos (ahí no se les veía).
	]]
	local ocupado = nil
	local mapaMirado = 0
	local function bloqueado(a, p)
		if not ocupado then
			if os.clock() - mapaMirado < 2 then
				return false
			end
			mapaMirado = os.clock()
			local v = game:GetService("ReplicatedStorage"):FindFirstChild("LobbyMapaFauna")
			if not (v and v:IsA("StringValue") and #v.Value > 0) then
				return false
			end
			ocupado = Lobby.mapaLector(v.Value)
		end
		if ocupado(p) then
			return true
		end
		-- los grandes, también un poco alrededor
		local talla = VOXEL_TALLA[a.kind] or 2
		local r = talla >= 5 and 2.4 or (talla >= 3 and 1.4 or 0)
		if r > 0 then
			for _, d in { Vector3.new(r, 0, 0), Vector3.new(-r, 0, 0), Vector3.new(0, 0, r), Vector3.new(0, 0, -r) } do
				if ocupado(p + d) then
					return true
				end
			end
		end
		return false
	end
	self.bloqueado = bloqueado
	local FONDO = Lobby.BIOME_RING.outer - 20

	-- Si un animal puede estar en p (en su zona, sin pisar nada).
	local function okSpot(a, p)
		if a.biome == "parque" then
			local r = flat(p - Lobby.ORIGIN).Magnitude
			return r > 30 and r < PARK_MAX and Lobby.biomeAt(p) == nil and Lobby.freeSpot(p) and not bloqueado(a, p)
		end
		local b = Lobby.biomeAt(p)
		if not b or b.id ~= a.biome then
			return false
		end
		if not (a.home and a.line and a.line.inside) then
			if flat(p - Lobby.ORIGIN).Magnitude > FONDO and a.kind ~= "noob" then
				return false
			end
			if bloqueado(a, p) then
				return false
			end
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
	-- (21/11/2026) el camino, mirado cada ~1,5 studs (antes en 5 puntos:
	-- se saltaba un tronco entre dos)
	local function clearWay(a, from, to)
		local n = math.clamp(math.ceil(flat(to - from).Magnitude / 1.5), 5, 40)
		for k = 1, n do
			if not okSpot(a, from:Lerp(to, k / n)) then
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
		-- (21/11/2026) la zona, para los que se visten según ella (los noobs)
		def.build(b, biome)
		b.model.WorldPivot = CFrame.new()
		-- Lo alto que es (para las burbujas).
		local top = 0
		for p, cf in pairs(b.rest) do
			top = math.max(top, cf.Position.Y + p.Size.Y / 2)
		end
		-- (16/11/2026) el animal voxel, si lo hay
		local anim = nil
		if Voxel and kind ~= "noob" and Voxel.Data[kind] then
			pcall(function()
				self.gestor = self.gestor or Voxel.AA.gestor()
				local esc = voxelEscala(kind)
				local m = Voxel.CA.construir(kind, CFrame.new(0, -400, 0), folder, esc)
				local okA, an = pcall(function()
					return self.gestor:agregar(m, { semilla = rng:NextInteger(1, 1e6) })
				end)
				if not okA then
					m:Destroy()
					return
				end
				m.Name = "Fauna_" .. kind
				anim = an
				if Voxel.Son then
					pcall(Voxel.Son.agregar, m, an, kind)
				end
				local main = m:FindFirstChild("Pivote_body", true) or m.PrimaryPart
				local size = m:GetExtentsSize()
				local data = Voxel.Data[kind]
				b.model:Destroy()
				b = {
					model = m, main = main, voxel = true, bird = b.bird,
					rest = { [main] = m.PrimaryPart.CFrame:ToObjectSpace(main.CFrame) },
					role = {}, side = {}, index = {}, pivotOf = {},
					-- para montar: el lomo de verdad (backHeight del modelo)
					o = { H = 0 }, by = (data.backHeight and data.backHeight * esc) or size.Y * 0.7,
					len = size.Z, legH = size.Y * 0.35,
				}
				top = size.Y
			end)
		end
		b.model.Parent = folder
		local a = {
			kind = kind, def = def, body = b, biome = biome, line = line, top = top,
			yaw = rng:NextNumber(0, math.pi * 2), state = "idle", until_ = os.clock() + rng:NextNumber(0, 4),
			graze = 0, speedNow = 0, phase = rng:NextNumber(0, 10),
			headYaw = 0, headYawTarget = 0, wag = 0.15, nextBlink = 0, nextTwitch = 0, nextLook = 0,
			anim = anim,
		}
		if anim and kind == "koi" then
			anim.medio = "agua"
		end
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
		if kind == "noob" and AnimNoob then
			a.noobAnim = AnimNoob.nuevo(b)
			a.clip, a.clipT0 = "idle", 0
		end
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
			if line.noob then
				a.mode = "noob"
				a.hidden = true
			end
			if line.oficio then
				-- ropa de trabajo (16 a 20) y su oficio
				a.mode = "oficio"
				local n = 15 + ((i - 1) % 5) + 1
				local t = LobbyFauna.vestirNoob(a.body, biome, n)
				a.oficio = t and t.oficio or "sweep"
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
				label.Font = Enum.Font.GothamBlack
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
		Icons.swap(a.bubbleLabel) -- con dibujo propio si lo hay (🥕, ♪, 💧...)
		a.bubble.Enabled = true
	end

	----------------------------------------------------------------
	-- Pintar un animal en su sitio
	----------------------------------------------------------------

	local moveParts, moveCFrames = {}, {}
	local HEADISH = { head = true, eye = true, ear = true }
	-- (16/11/2026) la pose de un animal voxel: dónde está y qué hace, y el
	-- motor (AnimalAnimator) pone el resto
	local function voxelPose(a)
		local an = a.anim
		local pos = a.pos
		if a.mode ~= "circle" and not (a.override and a.override.kind == "carried") then
			pos = Vector3.new(pos.X, alturaSuelo(pos) + 0.02 + (a.liftY or 0), pos.Z)
		end
		if a.hidden then
			pos = Vector3.new(pos.X, -400, pos.Z)
		end
		if a.jump then
			pos += Vector3.new(0, a.jump, 0)
		end
		an.medio = (a.mode == "circle" and "aire") or (a.kind == "koi" and "agua") or nil
		an.montado = (a.override and a.override.kind == "ridden") and true or false
		local now = os.clock()
		local dt = math.max(now - (a.vT or now), 1 / 240)
		local giro = a.vYaw and math.deg(angleDiff(a.yaw, a.vYaw)) / dt or 0
		a.vT, a.vYaw = now, a.yaw
		local cf = CFrame.new(pos) * CFrame.Angles(0, a.yaw, 0)
		-- echado, sentado o dormido no se anda (aunque la IA lo empuje un poco)
		local k0 = a.action and a.action.kind or nil
		local descansa = k0 == "sleep" or k0 == "lie" or k0 == "sit"
		an:mover(cf, descansa and 0 or (a.speedNow or 0), descansa and 0 or math.clamp(giro, -400, 400))
		-- El motor congela a los lejanos (LOD) y no los mueve: se colocan aquí
		-- la primera vez y, de lejos, cada segundo, para que no se queden
		-- escondidos ni se teletransporten al acercarte.
		local raiz = an.raiz
		if raiz and (not a.vPlaced or (now - (a.vFar or 0) > 1 and (raiz.Position - pos).Magnitude > 1.5)) then
			local cam = workspace.CurrentCamera
			if not a.vPlaced or not cam or (cam.CFrame.Position - pos).Magnitude > 140 then
				raiz.CFrame = cf
			end
			a.vPlaced = true
			a.vFar = now
		end
		-- mira al jugador si está cerca
		local p = self.player
		if p and (p - pos).Magnitude < 16 then
			an:mirar(p + Vector3.new(0, 1.5, 0))
		elseif a.vLook then
			an:mirar(nil)
		end
		a.vLook = p ~= nil and (p - pos).Magnitude < 16
		-- huye: el susto (una vez por huida)
		local fleeing = a.fleeing ~= nil
		if fleeing ~= (a.vFlee or false) then
			a.vFlee = fleeing
			if fleeing and an:tiene("asustado") then
				pcall(an.accion, an, "asustado")
			end
		end
		-- contento (caricia, comida, cepillo): menea la cola los que saben
		local happy = (a.happyUntil or 0) > now
		if happy ~= (a.vHappy or false) then
			a.vHappy = happy
			if an:tiene("menear_cola") then
				pcall(an.aditivo, an, "menear_cola", happy and 1 or 0)
			end
		end
		-- la acción de la IA (sentarse, dormir, olfatear...) -> su clip
		local k = a.action and a.action.kind or nil
		if k ~= a.vAct then
			if a.vAct then
				-- si echa a andar ya, sin levantarse a cámara lenta (se mezclaba
				-- el levantarse con el caminar: patas andando tumbado)
				local anda = (a.speedNow or 0) > 0.3
				pcall(an.detenerAccion, an, anda and 0.15 or 0.3)
				local wake = VOXEL_WAKE[a.vAct]
				if not k and not anda and wake and an:tiene(wake) then
					pcall(an.accion, an, wake)
				end
			end
			if k then
				pcall(an.accionLobby, an, k)
			end
			a.vAct = k
		end
		-- dormido = ojos cerrados (también las especies que solo se echan)
		an.dormido = (k == "sleep") and true or (an.dormido and k == "sleep") or false
	end

	--[[
		(22/11/2026) LOS NOOBS se ponen con AnimNoob: el movimiento que toque
		(a.clip, desde a.clipT0), su contexto (lo bajo que es el animal, la
		comida, si la montura anda) y, al montar, sentados ENCIMA del cuerpo de
		verdad del animal (el "asiento" de su silla, la "giba" del camello o el
		"cuerpo"), que
		sube y baja con su paso.
	]]
	local function poseNoob(a, t)
		local pos = a.pos
		pos = Vector3.new(pos.X, alturaSuelo(pos) + 0.12 + (a.liftY or 0), pos.Z)
		if a.hidden then
			pos = Vector3.new(pos.X, -400, pos.Z)
		end
		-- el bocadillo, fuera cuando acaba (o si se esconde)
		if a.burbuja and a.burbuja.Enabled and (a.hidden or os.clock() > (a.burbujaHasta or 0)) then
			a.burbuja.Enabled = false
		end
		local base = CFrame.new(pos) * CFrame.Angles(0, a.yaw, 0)
		local c = {
			paso = math.clamp(a.speedNow / math.max(a.def.speed, 1), 0.6, 2.4),
			bajo = a.clipBajo,
			comida = a.clipComida,
			montura_mueve = a.montura and a.montura.speedNow > 0.3 or false,
			carga = a.clipCarga,
		}
		if a.clip == "ride" and a.montura and not a.hidden then
			local m = a.montura.body.model
			local silla = m and (m:FindFirstChild("asiento", true) or m:FindFirstChild("giba_top", true) or m:FindFirstChild("cuerpo", true))
			if silla then
				local arriba = silla.CFrame * CFrame.new(0, silla.Size.Y / 2, 0)
				base = CFrame.new(arriba.Position) * CFrame.Angles(0, a.montura.yaw, 0) * CFrame.new(0, -2 + 0.05, silla.Name == "asiento" and 0 or (a.monturaZ or 0))
			end
		end
		AnimNoob.poner(a.noobAnim, a, t, base, c, moveParts, moveCFrames)
	end

	local function pose(a, t)
		if a.noobAnim then
			poseNoob(a, t)
			return
		end
		if a.anim then
			voxelPose(a)
			return
		end
		local b = a.body
		local def = a.def
		-- A ras del suelo de donde este (el cesped del parque o la meseta
		-- de las zonas), salvo lo que vuela, nada o va en tu cabeza.
		local pos = a.pos
		if a.mode ~= "circle" and not (a.override and a.override.kind == "carried") then
			pos = Vector3.new(pos.X, alturaSuelo(pos) + 0.12 + (a.liftY or 0), pos.Z)
		end
		if a.hidden then
			pos = Vector3.new(pos.X, -400, pos.Z)
		end
		local base = CFrame.new(pos) * CFrame.Angles(0, a.yaw, 0)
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
			if role == "leg" and a.sitting and b.pivotOf[p] then
				local pv = b.pivotOf[p]
				-- una persona sentada dobla las piernas hacia delante (-Z)
				l = pv * CFrame.Angles(def.biped and 1.45 or -1.45, 0, 0) * pv:Inverse() * rest
			elseif role == "arm" then
				local pv = b.pivotOf[p]
				local side = b.side[p] or 1
				local ang = 0
				-- Con este giro (en X), un ángulo POSITIVO lleva el brazo
				-- hacia delante (-Z), que es hacia donde mira.
				if a.armUp and side == 1 then
					ang = 1.9 + math.sin(t * 7) * 0.35
				elseif a.wave and side == 1 then
					ang = 2.6
				elseif moving then
					ang = -math.sin(t * 9 * stride + a.phase + (side == 1 and 0 or math.pi)) * 0.6
				end
				if pv and ang ~= 0 then
					l = pv * CFrame.Angles(ang, 0, 0) * pv:Inverse() * rest
				end
			elseif role == "leg" then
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

	--[[
		(21/11/2026, el dueño: "mejora las rutas de los animales") Antes, 8
		puntos al azar alrededor y, si ninguno valía, se quedaban quietos (por
		eso algunos casi no se movían). Ahora: 16 intentos, los paseos siguen
		más o menos hacia donde iban (no zigzaguean), son más largos, de vez en
		cuando van a VISITAR un sitio de su zona (la fuente, el corral, el
		templo...) y, si nada vale, prueban más cerca.
	]]
	local sitiosDe = {}
	for nombre, l in pairs(Lobby.LANDMARKS) do
		sitiosDe[l[1]] = sitiosDe[l[1]] or {}
		table.insert(sitiosDe[l[1]], { at = Lobby.landmark(nombre), r = l[4] or 0 })
	end
	local function pickTarget(a)
		for intento = 1, 16 do
			local p
			local corto = intento > 10
			if a.home then
				local ang, r = rng:NextNumber(0, math.pi * 2), rng:NextNumber(0, a.range)
				p = a.home + Vector3.new(math.cos(ang) * r, 0, math.sin(ang) * r)
			elseif not corto and rng:NextNumber() < 0.18 and sitiosDe[a.biome] then
				-- de visita a un sitio de su zona (a su orilla)
				local s = sitiosDe[a.biome][rng:NextInteger(1, #sitiosDe[a.biome])]
				local ang = rng:NextNumber(0, math.pi * 2)
				p = s.at + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (s.r + rng:NextNumber(3, 7))
			else
				-- hacia delante (± 80°), a veces media vuelta
				local giro = rng:NextNumber() < 0.15 and math.pi or 0
				local ang = -a.yaw - math.pi / 2 + giro + rng:NextNumber(-1.4, 1.4)
				local dist = corto and rng:NextNumber(4, 10) or rng:NextNumber(10, 34)
				p = a.pos + Vector3.new(math.cos(ang) * dist, 0, math.sin(ang) * dist)
			end
			p = Vector3.new(p.X, groundY, p.Z)
			local ok
			if a.home and a.line and a.line.inside then
				ok = true
			else
				ok = okSpot(a, p) and clearWay(a, a.pos, p)
			end
			-- (21/11/2026) en las zonas, lejos del borde (8 studs): los
			-- rebaños no se pegan a él y el perro pastor no se sale al rodearlos
			if ok and a.biome ~= "parque" and not corto then
				for _, d in { Vector3.new(8, 0, 0), Vector3.new(-8, 0, 0), Vector3.new(0, 0, 8), Vector3.new(0, 0, -8) } do
					local b = Lobby.biomeAt(p + d)
					if not b or b.id ~= a.biome then
						ok = false
						break
					end
				end
			end
			if ok then
				return p
			end
		end
		return nil
	end
	self.pickTarget = pickTarget

	local function stepToward(a, target, speed, dt)
		if target ~= target then
			a.speedNow = 0
			return true -- un destino roto (NaN): se da por llegado
		end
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

	--[[
		(22/11/2026) LAS RUTAS DE LOS NOOBS (el dueño: "se quedan trabados
		caminando sobre las vallas, no llegan a su punto... que nunca se
		traben y que sea natural"). irA busca el camino con RutasNoob (sin
		pisar vallas, casas, puestos ni lagunas, dentro de su zona), lo sigue
		tramo a tramo y, si en 3 s no avanza, lo vuelve a buscar. Sin camino
		posible devuelve "sinruta" (el que llama elige otra cosa) y, mientras,
		va en recta.
	]]
	local lagunasNoob = {}
	for _, o in ipairs(obstacles) do
		if o.name:sub(1, 6) == "laguna" then
			table.insert(lagunasNoob, o)
		end
	end
	-- (lo que se puede pisar no cambia: se guarda por casilla de 2 studs y
	-- zona, una vez que el mapa de obstáculos ya llegó)
	local libreGuardado, libreSinMapa = {}, {}
	local function libreNoobCalc(a, p)
		local b = Lobby.biomeAt(p)
		if not b or b.id ~= a.biome then
			return false
		end
		if bloqueado(a, p) then
			return false
		end
		for _, o in ipairs(lagunasNoob) do
			if flat(p - o.at).Magnitude < o.r then
				return false
			end
		end
		return true
	end
	local function libreNoob(a, p)
		-- (mientras no llega el mapa, en otra tabla: luego se tira)
		local tabla = ocupado and libreGuardado or libreSinMapa
		local g = tabla[a.biome]
		if not g then
			g = {}
			tabla[a.biome] = g
		end
		local k = math.floor(p.X / 2) * 100000 + math.floor(p.Z / 2)
		local v = g[k]
		if v == nil then
			v = libreNoobCalc(a, Vector3.new(math.floor(p.X / 2) * 2 + 1, p.Y, math.floor(p.Z / 2) * 2 + 1))
			g[k] = v
		end
		return v
	end
	local rutasFrame, rutasEnFrame = -1, 0
	local function irA(a, goal, speed, dt, now)
		goal = Vector3.new(goal.X, groundY, goal.Z)
		local r = a.ruta
		local movido = r and flat(r.goal - goal).Magnitude or 0
		-- (si el destino se mueve, p. ej. un animal: se recalcula si se fue
		-- lejos o, poco a poco, cada segundo y medio)
		if not r or movido > 8 or (movido > 2.5 and now - r.t0 > 1.5) then
			if rutasFrame ~= now then
				rutasFrame, rutasEnFrame = now, 0
			end
			if rutasEnFrame < 3 then
				-- (como mucho tres búsquedas por fotograma)
				rutasEnFrame += 1
				local pts = RutasNoob and RutasNoob.buscar(Vector3.new(a.pos.X, groundY, a.pos.Z), goal, function(p)
					return libreNoob(a, p)
				end, 3000)
				r = { goal = goal, pts = pts, i = 2, ultimaPos = a.pos, ultimoAvance = now, t0 = now }
				a.ruta = r
			elseif not (r and r.pts) then
				-- le toca esperar un fotograma (si ya tenía ruta, sigue con ella)
				a.speedNow = 0
				return false
			end
		end
		if not r.pts then
			-- sin camino: no se va a ciegas (en recta podría salirse de su
			-- zona o pisar algo); se da por terminado y el que llama elige otra
			-- cosa
			a.speedNow = 0
			a.ruta = nil
			return true, "sinruta"
		end
		local p = r.pts[r.i]
		if not p then
			a.ruta = nil
			return true
		end
		local ultimo = r.i >= #r.pts
		if stepToward(a, p, speed, dt) then
			r.i += 1
			if ultimo then
				a.ruta = nil
				return true
			end
		end
		-- ¿trabado? (en 3 s sin avanzar un stud): se busca otra vez
		if flat(a.pos - r.ultimaPos).Magnitude > 1 then
			r.ultimaPos, r.ultimoAvance = a.pos, now
		elseif now - r.ultimoAvance > 3 then
			a.ruta = nil
		end
		return false
	end
	self.irA = irA

	-- Mantener a alguien dentro de su zona (la presa que huye, la manada...).
	local function clampToBiome(a, p)
		if okSpot(a, p) then
			return p
		end
		local c
		if a.biome == "parque" then
			c = Lobby.ORIGIN + unit(flat(a.pos - Lobby.ORIGIN)) * 120
		else
			local b = Lobby.BIOME_BY_ID[a.biome]
			c = Lobby.polar(b.angle, (Lobby.BIOME_RING.inner + Lobby.BIOME_RING.outer) / 2, groundY)
		end
		return a.pos + unit(flat(c - a.pos)) * 6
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
				local target = p + unit(flat(a.pos - p)) * dist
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
		elseif o.kind == "noobRide" then
			-- Lleva un noob encima: pasea despacio por su zona.
			if not o.target or flat(o.target - a.pos).Magnitude < 1 then
				o.target = pickTarget(a) or a.pos
			end
			stepToward(a, Vector3.new(o.target.X, groundY, o.target.Z), a.def.speed * 1.5, dt)
		elseif o.kind == "ridden" then
			-- Montado: va justo debajo del jinete, hacia donde mira.
			if p then
				a.pos = Vector3.new(p.X, a.pos.Y, p.Z)
				a.yaw = self.playerYaw
			end
			a.speedNow = self.playerSpeed > 1 and math.max(a.def.speed, self.playerSpeed * 0.6) or 0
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

	--[[
		Con el jugador cerca, los curiosos se acercan. (21/11/2026, el dueño:
		"que los animales que corren del jugador no se alerten ni corran de
		ti") Los asustadizos (conejos, ciervos...) ya NO se asustan ni huyen
		de ti: siguen a lo suyo. Lo que sí sigue igual: huir de un cazador de
		su zona (el zorro, la leona...) y los eventos que lo piden.
	]]
	LobbyFauna.HUYEN_DEL_JUGADOR = false
	local function aware(a, now)
		local p = self.player
		if not p or a.override or a.fleeing or a.mode == "circle" or a.mode == "roll" then
			return
		end
		local d = flat(p - a.pos).Magnitude
		if LobbyFauna.HUYEN_DEL_JUGADOR and a.def.shy and (d < 6 or (d < 13 and self.playerSpeed > 12)) then
			a.fleeing = { player = true, untilT = now + 2.5 }
			a.action = nil
			self.say(a, "❗", 1)
		elseif a.def.curious and d < 18 and d > 6 and a.state == "idle" and not a.action and rng:NextNumber() < 0.004 then
			-- Se acerca a ver quien eres.
			a.target = Vector3.new(p.X, groundY, p.Z) + unit(flat(a.pos - p)) * 4
			if okSpot(a, a.target) then
				a.state = "walk"
				self.say(a, "❓", 1.2)
			end
		end
	end

	--[==[
		LOS NOOBS (10/10/2026): salen del portal de su zona (👋), eligen un
		animal cercano y hacen con el lo mismo que el jugador (acariciar, dar
		de comer, cepillar, ordeñar, recoger huevos, esquilar, lanzar el
		palo), con el brazo y las burbujas; a veces se suben a un caballo, un
		mustang, un camello, un elefante o un reno y pasean montados. Tras
		unas cuantas, vuelven al portal y desaparecen un rato.
	]==]
	local NOOB_EMOJI = { pet = "❤️", brush = "✨", milk = "🥛", eggs = "🥚", shear = "✂️", fetch = "🦴" }
	local NOOB_FOOD = { vaca = "🌾", caballo = "🥕", oveja = "🌾", cabra = "🌾", perro = "🦴", gato = "🐟", cerdo = "🍎", gallina = "🌽",
		conejo = "🥕", panda = "🎋", mono = "🍌", jirafa = "🍃", elefante = "🍉", pinguino = "🐟", foca = "🐟", reno = "🥕", camello = "🌾" }
	local RIDEABLE = { caballo = true, mustang = true, camello = true, elefante = true, reno = true }
	local function noobPortalPos(a)
		local f = Lobby.noobPortal(a.biome)
		return f.Position + f.LookVector * 3
	end
	local oficioThink -- (más abajo)
	-- (22/11/2026) el movimiento de AnimNoob que toca (si cambia, desde ahora)
	local function clip(a, nombre, now)
		if a.clip ~= nombre then
			a.clip, a.clipT0 = nombre, now
			-- (22/11/2026) la cara según lo que hace (siempre sonriendo)
			local face = a.body and a.body.ropa and a.body.ropa.face
			if face and RopaNoob and RopaNoob.CARAS then
				local cara = RopaNoob.CARA_CLIP[nombre]
				face.Texture = cara and RopaNoob.CARAS[cara] or RopaNoob.CARA_NORMAL
			end
		end
	end
	local function noobThink(a, now, dt)
		local s = a.noob
		if not s then
			s = { state = "hidden", untilT = now + rng:NextNumber(1, 10) }
			a.noob = s
		end
		a.armUp, a.wave = false, false
		-- el movimiento: andar si anda; si no, el de su estado (abajo)
		if s.state == "stroll" or s.state == "walk" or s.state == "leave" then
			clip(a, a.speedNow > 0.3 and "walk" or "idle", now)
		elseif s.state == "idle" or s.state == "hidden" then
			clip(a, (s.saludo and now < s.saludo) and "wave" or "idle", now)
		elseif s.state == "task" then
			clip(a, s.task, now)
		elseif s.state == "ride" then
			clip(a, "ride", now)
		end
		if s.state == "hidden" then
			a.hidden = true
			a.speedNow = 0
			if now > s.untilT then
				local p = noobPortalPos(a)
				a.pos = Vector3.new(p.X, groundY, p.Z)
				a.yaw = yawTo(flat(Lobby.ORIGIN - p))
				a.hidden = false
				-- (22/11/2026) cada vez que sale, otro de los 15 trajes de su zona
				LobbyFauna.vestirNoob(a.body, a.biome, rng:NextInteger(1, 15))
				self.say(a, "👋", 2)
				s.state, s.untilT, s.left = "idle", now + 1.8, rng:NextInteger(2, 4)
				s.saludo = now + 1.6
			end
		elseif s.state == "idle" then
			a.speedNow = 0
			if now > s.untilT then
				if s.left <= 0 then
					s.state = "leave"
					return
				end
				-- El animal mas cercano que este libre.
				-- A veces le apetece montar: busca el de montar libre mas cercano.
				local wantRide = rng:NextNumber() < 0.35
				local best, bestD = nil, wantRide and 400 or 70
				for _, an in ipairs(animals) do
					if an.biome == a.biome and an ~= a and an.mode ~= "noob" and not an.override and not an.def.noPet and an.mode ~= "circle" and (not wantRide or RIDEABLE[an.kind])
						and not (an.noobBy and an.noobBy ~= a and an.noobBy.noob and an.noobBy.noob.target == an) then
						local d = flat(an.pos - a.pos).Magnitude
						if d < bestD then
							best, bestD = an, d
						end
					end
				end
				if best then
					local tasks = { "pet" }
					for _, t in ipairs(best.def.tasks or { "feed" }) do
						if t ~= "ride" or (RIDEABLE[best.kind] and rng:NextNumber() < 0.5) then
							table.insert(tasks, t)
						end
					end
					best.noobBy = a -- (que el otro noob no vaya al mismo)
					s.target, s.task, s.state, s.since = best, wantRide and "ride" or tasks[rng:NextInteger(1, #tasks)], "walk", now
				else
					local p = pickTarget(a)
					s.goal, s.state = p or a.pos, "stroll"
				end
			end
		elseif s.state == "stroll" then
			if irA(a, s.goal, a.def.speed, dt, now) then
				s.state, s.untilT = "idle", now + rng:NextNumber(2, 5)
			end
		elseif s.state == "walk" then
			local an = s.target
			if an.override or now - s.since > (s.task == "ride" and 50 or 25) then
				s.state, s.untilT = "idle", now + 1
				return
			end
			local away = flat(a.pos - an.pos)
			away = away.Magnitude > 0.1 and away.Unit or Vector3.new(1, 0, 0)
			local goal = an.pos + away * (2.2 + (an.body.len or 1) * 0.45)
			if irA(a, goal, a.def.speed, dt, now) then
				a.yaw = yawTo(flat(an.pos - a.pos))
				if s.task == "ride" then
					s.state, s.untilT = "ride", now + rng:NextNumber(14, 24)
					an.override = { kind = "noobRide" }
					self.say(a, "🤠", 2)
				else
					s.state, s.untilT = "task", now + (s.task == "feed" and 4.4 or 6)
					an.override = { kind = "stay", untilT = now + (s.task == "feed" and 4.9 or 6.5) }
					a.clipBajo = (an.top or 3) < 2.8
					a.clipComida = AnimNoob and AnimNoob.COMIDA[an.kind] or nil
					if s.task == "feed" then
						self.say(a, NOOB_FOOD[an.kind] or "🍎", 1.8)
						an.action = { kind = "sniff", t0 = now, untilT = now + 3.5 }
					end
					self.say(an, s.task == "feed" and "😋" or (NOOB_EMOJI[s.task] or "❤️"), 2.5)
					an.happyUntil = now + 5
				end
			end
		elseif s.state == "task" then
			a.speedNow = 0
			a.armUp = true
			if s.target then
				a.yaw = yawTo(flat(s.target.pos - a.pos))
			end
			if now > s.untilT then
				if s.target then
					self.say(s.target, "❤️", 1.5)
				end
				s.left -= 1
				s.state, s.untilT = "idle", now + rng:NextNumber(2, 5)
			end
		elseif s.state == "ride" then
			local an = s.target
			local o = an.body.o
			local back = o and (an.body.by + o.H * 0.5) or 2
			a.pos = an.pos
			a.yaw = an.yaw
			a.liftY = back - 2 + 0.3
			a.sitting = true
			a.speedNow = 0
			a.montura = an
			-- (el camello: sobre la giba; los demás, un poco detrás del centro)
			a.monturaZ = an.kind == "camello" and 0 or 0.35
			if now > s.untilT or not (an.override and an.override.kind == "noobRide") then
				a.liftY, a.sitting = nil, false
				a.montura = nil
				if an.override and an.override.kind == "noobRide" then
					an.override = { kind = "stay", untilT = now + 2 }
				end
				local side = Vector3.new(math.cos(an.yaw), 0, -math.sin(an.yaw))
				a.pos = an.pos + side * 2.5
				self.say(a, "😄", 1.5)
				s.left -= 1
				s.state, s.untilT = "idle", now + rng:NextNumber(2, 4)
			end
		elseif s.state == "leave" then
			if irA(a, noobPortalPos(a), a.def.speed, dt, now) then
				a.wave = true
				self.say(a, "👋", 1.2)
				s.state, s.untilT = "hidden", now + rng:NextNumber(10, 25)
				a.hidden = true
			end
		end
	end

	--[[
		(22/11/2026) LAS ACTIVIDADES DE LOS NOOBS DE OFICIO (ActividadesNoob):
		eligen una (no las últimas que hicieron; si se puede, ninguna que esté
		haciendo otro), van a su sitio y la hacen. "fijo": en un punto junto al
		sitio, de cara a él (o de espaldas, el tiro al blanco); "ruta": van y
		vienen cargando (parando en cada punta); "pareja": se busca compañero
		y se ponen frente a frente; "circuito": vueltas alrededor (patinar).
	]]
	--[[
		(22/11/2026, el dueño: "que cuando hablan se sientan vivos, que entren
		a sus casitas, que tengan sus tareas bien programadas")
		BOCADILLOS: lo que dice un noob, sobre su cabeza, unos segundos (solo
		se ve de cerca). PUERTAS: al entrar o salir de casa, la puerta se abre
		y se cierra (en el cliente).
	]]
	-- (23/11/2026, el dueño: "que los noobs no tengan globos de texto") los
	-- bocadillos quedan apagados: las charlas siguen por turnos (gestos,
	-- escuchar, reír y las caras), pero sin texto
	local BOCADILLOS = false
	local function burbuja(a, texto, dur)
		if not BOCADILLOS or not (texto and a.body and a.body.model) then
			return
		end
		local head = a.body.model:FindFirstChild("Head")
		if not head then
			return
		end
		local g = a.burbuja
		if not g then
			g = Instance.new("BillboardGui")
			g.Name = "Bocadillo"
			g.StudsOffset = Vector3.new(0, 2.4, 0)
			g.MaxDistance = 48
			g.LightInfluence = 0
			g.Adornee = head
			local fondo = Instance.new("TextLabel")
			fondo.Name = "Texto"
			fondo.Size = UDim2.fromScale(1, 1)
			fondo.BackgroundColor3 = Color3.fromRGB(52, 38, 28)
			fondo.BackgroundTransparency = 0.06
			fondo.TextColor3 = Color3.fromRGB(240, 228, 206)
			fondo.Font = Enum.Font.GothamBold
			fondo.TextScaled = true
			fondo.TextWrapped = true
			fondo.Parent = g
			local esq = Instance.new("UICorner")
			esq.CornerRadius = UDim.new(0.3, 0)
			esq.Parent = fondo
			local borde = Instance.new("UIStroke")
			borde.Color = Color3.fromRGB(122, 92, 62)
			borde.Thickness = 1.5
			borde.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			borde.Parent = fondo
			local pad = Instance.new("UIPadding")
			pad.PaddingLeft = UDim.new(0.06, 0)
			pad.PaddingRight = UDim.new(0.06, 0)
			pad.PaddingTop = UDim.new(0.14, 0)
			pad.PaddingBottom = UDim.new(0.14, 0)
			pad.Parent = fondo
			local lim = Instance.new("UITextSizeConstraint")
			lim.MaxTextSize = 26
			lim.Parent = fondo
			g.Parent = head
			a.burbuja = g
		end
		-- el ancho según lo que dice (en studs), en una o dos líneas
		local ancho = math.clamp(#texto * 0.17 + 1.6, 3.2, 7.5)
		local alto = #texto > 34 and 1.9 or 1.15
		g.Size = UDim2.fromScale(ancho, alto)
		g.Texto.Text = texto
		g.Enabled = true
		a.burbujaHasta = os.clock() + (dur or 2.5)
	end
	self.burbuja = burbuja
	local TweenService = nil
	pcall(function()
		TweenService = game:GetService("TweenService")
	end)
	local pueblos, puertaCF, pueblosMirado = {}, {}, {}
	local function abrirPuerta(zona, casa)
		local pueblo = pueblos[zona]
		if not (pueblo and pueblo.Parent) then
			if os.clock() - (pueblosMirado[zona] or -99) < 8 then
				return
			end
			pueblosMirado[zona] = os.clock()
			pueblo = workspace:FindFirstChild("Pueblo_" .. zona, true)
			pueblos[zona] = pueblo
			if not pueblo then
				return
			end
		end
		local m = pueblo:FindFirstChild(casa, true)
		local puerta = m and m:FindFirstChild("Puerta")
		if not (puerta and puerta:IsA("BasePart") and TweenService) then
			return
		end
		local cerrada = puertaCF[puerta]
		if not cerrada then
			cerrada = puerta.CFrame
			puertaCF[puerta] = cerrada
		end
		-- gira hacia dentro sobre su bisagra (un lado de la puerta)
		local bisagra = cerrada * CFrame.new(-puerta.Size.X / 2, 0, 0)
		local abierta = bisagra * CFrame.Angles(0, math.rad(-100), 0) * CFrame.new(puerta.Size.X / 2, 0, 0)
		TweenService:Create(puerta, TweenInfo.new(0.45, Enum.EasingStyle.Quad), { CFrame = abierta }):Play()
		task.delay(1.9, function()
			if puerta.Parent then
				TweenService:Create(puerta, TweenInfo.new(0.5, Enum.EasingStyle.Quad), { CFrame = cerrada }):Play()
			end
		end)
	end

	local function puntoCerca(a, centro, r, hacia)
		-- (si a esa distancia todo está ocupado, un poco más lejos: nunca
		-- todos amontonados en el centro del sitio)
		for intento = 1, 36 do
			local ang
			local r = r + math.floor((intento - 1) / 6) * 3
			if hacia and intento < 8 then
				local d = flat(hacia - centro)
				ang = math.atan2(d.Z, d.X) + rng:NextNumber(-0.5, 0.5)
			else
				ang = rng:NextNumber(0, math.pi * 2)
			end
			local p = centro + Vector3.new(math.cos(ang) * r, 0, math.sin(ang) * r)
			p = Vector3.new(p.X, groundY, p.Z)
			local b = Lobby.biomeAt(p)
			if b and b.id == a.biome and not bloqueado(a, p) then
				return p
			end
		end
		return Vector3.new(centro.X, groundY, centro.Z)
	end
	local function trabajadores(zona)
		local l = {}
		for _, o in ipairs(byKind.noob or {}) do
			if o.mode == "oficio" and o.biome == zona then
				table.insert(l, o)
			end
		end
		return l
	end
	local function empezar(a, act, now, compa)
		local t = { act = act, fase = "ir", desde = now }
		a.trabajo = t
		a.clipCarga = act.carga
		local zona = a.biome
		a.golpeTipo = act.id == "yunque" and "chispas" or nil
		if act.tipo == "casa" then
			-- a su casa (la que le tocó la primera vez) o de visita a otra
			local casas = Actividades.casas(zona)
			if not a.casa then
				a.casa = casas[rng:NextInteger(1, #casas)]
			end
			local nombre = a.casa
			if act.visita then
				nombre = casas[rng:NextInteger(1, #casas)]
			end
			t.casa = nombre
			t.goal = Actividades.donde(zona, "Puerta_" .. nombre)
			t.dentro = Actividades.donde(zona, "Dentro_" .. nombre)
			t.alto = Actividades.donde(zona, "Alto_" .. nombre)
			if not (t.goal and t.dentro) then
				t.goal = a.pos
				t.fallo = true
			end
		elseif act.tipo == "ruta" then
			-- dos puntas con el camino libre entre ellas (sin cruzar vallas
			-- ni casas); si no se encuentra, las últimas que salieron
			local de, ad = Actividades.donde(zona, act.de), Actividades.donde(zona, act.a)
			for _ = 1, 8 do
				t.A = puntoCerca(a, de, act.rDe or 7, ad)
				t.B = puntoCerca(a, ad, act.rA or 7, de)
				local libre = true
				local d = flat(t.B - t.A)
				local n = math.floor(d.Magnitude / 2)
				for k = 1, n - 1 do
					if bloqueado(a, t.A + d * (k / n)) then
						libre = false
						break
					end
				end
				if libre then
					break
				end
			end
			t.viajes = (act.viajes or 2) * 2
			t.goal = t.A
		elseif act.tipo == "circuito" then
			t.centro = Actividades.donde(zona, act.sitio)
			t.ang = rng:NextNumber(0, math.pi * 2)
			t.goal = t.centro + Vector3.new(math.cos(t.ang) * act.r, 0, math.sin(t.ang) * act.r)
			t.goal = Vector3.new(t.goal.X, groundY, t.goal.Z)
			t.hasta = now + rng:NextNumber(26, 40)
		elseif act.tipo == "pareja" then
			-- (un poco apartados del sitio, con sitio para los dos)
			local centro = compa and compa.trabajo.centro or puntoCerca(a, Actividades.donde(zona, act.sitio), (act.r or 8) + 5)
			t.centro = centro
			local sep = (act.sep or 4.5) / 2
			local lado
			if compa then
				lado = -compa.trabajo.lado
			else
				local ang = rng:NextNumber(0, math.pi * 2)
				lado = Vector3.new(math.cos(ang), 0, math.sin(ang))
			end
			t.lado = lado
			t.goal = Vector3.new(centro.X + lado.X * sep, groundY, centro.Z + lado.Z * sep)
			t.compa = compa
			-- el que empieza la charla lleva los turnos
			t.lider = compa == nil
			t.hasta = compa and compa.trabajo.hasta or (now + rng:NextNumber(24, 36))
		else
			local centro = Actividades.donde(zona, act.sitio)
			t.centro = centro
			t.goal = puntoCerca(a, centro, act.r or 6)
			t.hasta = nil
		end
	end
	local function terminar(a, now)
		local t = a.trabajo
		if t and t.act then
			a.recientes = a.recientes or {}
			table.insert(a.recientes, 1, t.act.id)
			a.recientes[4] = nil
		end
		a.trabajo = { fase = "pausa", hasta = now + rng:NextNumber(1.5, 4) }
		a.clipCarga = nil
		a.hidden = false
		a.liftY = nil
	end
	function oficioThink(a, now, dt)
		local t = a.trabajo
		if not Actividades then
			clip(a, "idle", now)
			return
		end
		if not t then
			-- al empezar: ya en su primera actividad (repartidos)
			terminar(a, now)
			t = a.trabajo
			t.hasta = now + rng:NextNumber(0, 1)
			t.primera = true
		end
		if t.fase == "pausa" then
			a.speedNow = 0
			clip(a, "idle", now)
			if now > t.hasta then
				local ocupadas = {}
				local hayPareja = false
				for _, o in ipairs(trabajadores(a.biome)) do
					if o ~= a and o.trabajo and o.trabajo.act then
						ocupadas[o.trabajo.act.id] = true
						if o.trabajo.act.tipo == "pareja" then
							hayPareja = true
						end
					end
				end
				local act = Actividades.elegir(a.biome, a.recientes or {}, ocupadas, rng)
				if not act then
					t.hasta = now + 5
					return
				end
				if act.tipo == "pareja" and hayPareja then
					-- (una sola pareja charlando por zona: que no estén todos de cháchara)
					a.recientes = a.recientes or {}
					table.insert(a.recientes, 1, act.id)
					a.recientes[4] = nil
					t.hasta = now + 0.5
					return
				end
				if act.tipo == "pareja" then
					-- un compañero: el que esté descansando o haciendo algo suelto
					local compa = nil
					for _, o in ipairs(trabajadores(a.biome)) do
						if o ~= a and o.trabajo and (o.trabajo.fase == "pausa" or (o.trabajo.act and o.trabajo.act.tipo == "fijo" and now - (o.trabajo.desde or now) > 15)) then
							compa = o
							break
						end
					end
					if not compa then
						a.recientes = a.recientes or {}
						table.insert(a.recientes, 1, act.id)
						t.hasta = now + 1
						return
					end
					empezar(a, act, now)
					empezar(compa, act, now, a)
					a.trabajo.compa = compa
				else
					empezar(a, act, now)
					if t.primera then
						-- la primera vez ya está allí (al llegar, la zona ya trabaja)
						a.pos = a.trabajo.goal
					end
				end
			end
			return
		end
		local act = t.act
		if t.fase == "ir" then
			clip(a, a.speedNow > 0.3 and "walk" or "idle", now)
			local llego, estado = irA(a, t.goal, a.def.speed, dt, now)
			if estado == "sinruta" then
				-- no hay forma de llegar: otra actividad
				terminar(a, now)
				return
			end
			if llego then
				if act.tipo == "casa" then
					if t.fallo then
						terminar(a, now)
						return
					end
					-- en la puerta: se abre y entra (o sube la escalera)
					t.fase, t.t0 = "entrar", now
					t.desdeP = a.pos
					a.yaw = yawTo(flat(t.dentro - a.pos))
					if not t.alto then
						abrirPuerta(a.biome, t.casa)
					end
					if Frases and rng:NextNumber() < 0.35 then
						burbuja(a, Frases.una(Frases.CASA), 2)
					end
				elseif act.tipo == "ruta" then
					t.fase, t.hacia = "cargar", t.B
				elseif act.tipo == "circuito" then
					t.fase = "dar"
				else
					t.fase = "hacer"
					t.hasta = math.max(t.hasta or 0, now + rng:NextNumber(22, 38))
					if act.tipo == "pareja" then
						local otro = t.compa
						if otro then
							a.yaw = yawTo(flat(otro.pos - a.pos))
						end
					elseif act.mira == "fuera" then
						a.yaw = yawTo(flat(a.pos - t.centro))
					else
						a.yaw = yawTo(flat(t.centro - a.pos))
					end
				end
			end
		elseif t.fase == "entrar" or t.fase == "salir" then
			-- (casa) cruzar la puerta: de la puerta a dentro o al revés; en las
			-- casas sobre pilotes, subiendo o bajando la escalera
			local dur = t.alto and 1.8 or 1.1
			local u = math.clamp((now - t.t0) / dur, 0, 1)
			local desde, hasta = t.desdeP, t.alto or t.dentro
			if t.fase == "salir" then
				desde, hasta = t.alto or t.dentro, t.goal
			end
			a.pos = desde:Lerp(hasta, u)
			a.speedNow = a.def.speed * 0.5
			clip(a, "walk", now)
			if t.alto then
				local sube = t.fase == "entrar" and u or (1 - u)
				a.liftY = 3.5 * sube
				if t.fase == "entrar" and u >= 1 and not t.abierta then
					t.abierta = true
					abrirPuerta(a.biome, t.casa)
				end
			end
			if u >= 1 then
				if t.fase == "entrar" then
					-- dentro: descansa, come, hace sus cosas
					t.fase, t.hasta = "dentro", now + rng:NextNumber(10, 26)
					a.hidden = true
					a.speedNow = 0
				else
					a.liftY = nil
					a.yaw = yawTo(flat(t.goal - (t.alto or t.dentro)))
					terminar(a, now)
				end
			end
		elseif t.fase == "dentro" then
			a.speedNow = 0
			if now > t.hasta then
				t.fase, t.t0 = "salir", now
				a.hidden = false
				a.pos = t.alto or t.dentro
				a.yaw = yawTo(flat(t.goal - a.pos))
				if t.alto then
					a.liftY = 3.5
				end
				abrirPuerta(a.biome, t.casa)
			end
		elseif t.fase == "hacer" then
			a.speedNow = 0
			local esperando = act.tipo == "pareja" and t.compa and t.compa.trabajo and t.compa.trabajo.fase == "ir"
			local clipAhora = act.clip
			if act.clip == "talk" and t.compa and not esperando then
				-- LA CHARLA POR TURNOS: el que la empezó lleva la conversación
				-- (frases de FrasesNoob); el que habla gesticula, el otro escucha
				-- (asiente, brazos cruzados...) y al final, a veces, se ríen
				local lider = t.lider and a or t.compa
				local lt = lider.trabajo
				if lider == a and lt then
					local conv = lt.conv
					if not conv or now > conv.hasta then
						if not conv or conv.i >= #conv.lineas then
							conv = { lineas = Frases and Frases.charla(a.biome) or { "..." }, i = 0, hasta = now }
							lt.conv = conv
						end
						conv.i += 1
						conv.habla = (conv.i % 2 == 1) and a or t.compa
						local texto = conv.lineas[conv.i]
						local dura = 1.8 + #texto * 0.055
						conv.hasta = now + dura + 0.5
						burbuja(conv.habla, texto, dura)
						if conv.i >= #conv.lineas and rng:NextNumber() < 0.5 then
							conv.risa = now + dura - 0.2
							conv.risaHasta = conv.risa + 1.8
						end
					end
				end
				local conv = lt and lt.conv
				if conv and conv.risa and now > conv.risa and now < conv.risaHasta then
					clipAhora = "laugh"
				elseif conv and conv.habla == a then
					clipAhora = "talk"
				else
					clipAhora = "listen"
				end
			elseif not esperando and act.tipo == "fijo" and Frases and now - (t.desde or now) > 8 and not t.murmuro and rng:NextNumber() < dt * 0.02 then
				-- trabajando, de vez en cuando dice algo
				t.murmuro = true
				burbuja(a, Frases.una(Frases.TRABAJO), 2)
			end
			clip(a, esperando and "idle" or clipAhora, now)
			if act.tipo == "pareja" and t.compa then
				local otro = t.compa
				a.yaw = yawTo(flat(otro.pos - a.pos))
				if esperando then
					-- espera a que llegue el compañero (no empieza solo)
					t.hasta += dt
				end
				-- si el compañero se fue a otra cosa, se acaba
				if not (otro.trabajo and otro.trabajo.act == act) then
					t.hasta = math.min(t.hasta or now, now + 2)
				end
			end
			if now > (t.hasta or now) then
				terminar(a, now)
			end
		elseif t.fase == "cargar" then
			-- la ruta: va hacia t.hacia cargando; en cada punta, una parada
			clip(a, act.clip, now)
			if t.parada then
				a.speedNow = 0
				if now > t.parada then
					t.parada = nil
					t.hacia = (t.hacia == t.A) and t.B or t.A
				end
			elseif (function()
				local llego, estado = irA(a, t.hacia, a.def.speed * 0.75, dt, now)
				if estado == "sinruta" then
					t.viajes = 0
				end
				return llego
			end)() then
				t.viajes -= 1
				if t.viajes <= 0 then
					terminar(a, now)
				else
					t.parada = now + rng:NextNumber(2, 3.5)
				end
			end
		elseif t.fase == "dar" then
			-- el circuito (patinar): vueltas alrededor del centro
			clip(a, act.clip, now)
			local r = act.r or 10
			t.ang += (5 / r) * dt
			local p = t.centro + Vector3.new(math.cos(t.ang) * r, 0, math.sin(t.ang) * r)
			local antes = a.pos
			a.pos = Vector3.new(p.X, groundY, p.Z)
			local d = flat(a.pos - antes)
			if d.Magnitude > 0.001 then
				a.yaw = yawTo(d)
			end
			a.speedNow = 0
			if now > t.hasta then
				terminar(a, now)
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
			local y = Lobby.groundY(a.center) + 0.12 + a.height
			if a.def.swim then
				y = (Lobby.biomeAt(a.center) and Lobby.WATER_Y or groundY) + 0.05 + (a.height or 0)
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
			--[[
				(16/11/2026) CADA UNO A SU AIRE dentro de la manada (el dueño:
				"se mueven exactamente igual en grupo"): al cambiar el destino,
				cada uno reacciona con su retraso, va a su velocidad, hace su
				curva (no todos en línea recta) y cambia un poco su sitio en el
				grupo; parados, cada uno hace sus cosas a su ritmo.
			]]
			local h = a.herd
			updateHerd(h, now)
			a.herdSpd = a.herdSpd or rng:NextNumber(0.82, 1.15)
			if a.herdSeen ~= h.until_ then
				a.herdSeen = h.until_
				a.herdGo = now + rng:NextNumber(0, 2.6)
				a.offset = a.offset + Vector3.new(rng:NextNumber(-3, 3), 0, rng:NextNumber(-3, 3))
				if a.offset.Magnitude > 11 then
					a.offset = a.offset.Unit * 9
				end
				a.herdCurve = rng:NextNumber(-1, 1)
			end
			local target = h.center + a.offset
			target = Vector3.new(target.X, groundY, target.Z)
			if not okSpot(a, target) then
				target = Vector3.new(h.center.X, groundY, h.center.Z)
			end
			local running = (h.running and now < h.running) or (h.panic and now < h.panic)
			local far = flat(target - a.pos)
			if far.Magnitude > 1.5 and (running or now >= (a.herdGo or 0)) then
				-- su curva: un desvío de lado que se cierra al llegar
				local side = Vector3.new(-far.Z, 0, far.X)
				if side.Magnitude > 0.01 then
					side = side.Unit * math.clamp(far.Magnitude * 0.25, 0, 4) * (a.herdCurve or 0)
				end
				local speed = (running and (a.def.run or a.def.speed * 2) or a.def.speed) * a.herdSpd
				stepToward(a, target + side, speed, dt)
				a.graze = math.max(0, a.graze - dt * 3)
				a.action = nil
			else
				a.speedNow = 0
				if a.def.graze then
					a.graze += ((math.sin(now * 0.7 + a.phase) > -0.3) and 0.9 - a.graze or -a.graze) * math.min(1, dt)
				end
				if not a.action and rng:NextNumber() < dt * 0.08 then
					startAction(a, now)
				end
				if a.action and now > a.action.untilT then
					a.action = nil
					a.eyesClosed = false
				end
				actionPose(a, now)
			end
		elseif mode == "noob" then
			noobThink(a, now, dt)
		elseif mode == "oficio" then
			oficioThink(a, now, dt)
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
	-- (22/11/2026) SALUDAR a un noob: deja lo que hace unos segundos, se gira
	-- hacia el jugador, saluda con la mano y le dice algo de su zona
	function self.saludar(a)
		if a.hidden or a.clip == "ride" then
			return
		end
		local now = os.clock()
		a.saludo = { t0 = now, hasta = now + 3.6 }
		burbuja(a, Frases and Frases.saludo(a.biome) or "¡Hola!", 3)
	end
	local function brain(a, now, dt)
		local sal = a.saludo
		if sal then
			if now < sal.hasta and not a.hidden then
				a.speedNow = 0
				if self.player then
					local d = flat(self.player - a.pos)
					if d.Magnitude > 0.5 then
						a.yaw += angleDiff(a.yaw, yawTo(d)) * math.min(1, dt * 8)
					end
				end
				clip(a, now - sal.t0 < 1.7 and "wave" or "talk", now)
				return
			end
			a.saludo = nil
			-- (lo que estaba haciendo sigue; si cargaba, retoma el camino)
			a.ruta = nil
		end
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

		end
		-- El boton de "Acariciar", fuera mientras va contigo, te sigue o esta
		-- en un evento (estorbaba encima de la cabeza y se amontonaba).
		if a.prompt then
			local want = a.override == nil and not a.fleeing
			if a.prompt.Enabled ~= want then
				a.prompt.Enabled = want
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
		-- (18/11/2026) su sonido de contento
		if Voxel and Voxel.Son and a.body and a.body.voxel then
			pcall(Voxel.Son.feliz, a.body.model)
		end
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
	if game:GetService("RunService"):IsStudio() then
		-- (solo en Studio) para mirar en las pruebas qué hace cada noob de oficio
		local bf = Instance.new("BindableFunction")
		bf.Name = "PruebaNoobs"
		bf.OnInvoke = function(zona)
			local l = {}
			for _, a in ipairs(self.byKind.noob or {}) do
				if a.mode == "oficio" and (not zona or a.biome == zona) then
					local t = a.trabajo
					table.insert(l, {
						zona = a.biome,
						fase = t and t.fase,
						act = t and t.act and t.act.id,
						casa = t and t.casa,
						lift = a.liftY,
						oculto = a.hidden,
						clip = a.clip,
						pos = a.pos,
						yaw = a.yaw,
					})
				end
			end
			return l
		end
		bf.Parent = folder
	end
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
				if self.onPrompt then
					self.onPrompt(a)
					return
				end
				if self.events and self.events.prompt(a) then
					return
				end
				self.pet(a)
			end)
		end
	end
	-- (22/11/2026, el dueño: "que todo sea bien interactivo") un "Saludar" en
	-- cada noob: se para, se gira hacia ti, te saluda y te dice algo
	-- (23/11/2026, el dueño: "el botón para hablar con los noobs tapa todo en
	-- celular, mejor no hablar con ellos") apagado; self.saludar sigue ahí
	local BOTON_SALUDAR = false
	for _, a in ipairs(BOTON_SALUDAR and self.animals or {}) do
		local head = a.kind == "noob" and a.body.model and a.body.model:FindFirstChild("Head")
		if head then
			local prompt = Instance.new("ProximityPrompt")
			prompt.Name = "NoobPrompt"
			prompt.ObjectText = "Vecino"
			prompt.ActionText = "Saludar"
			prompt.KeyboardKeyCode = Enum.KeyCode.E
			prompt.GamepadKeyCode = Enum.KeyCode.ButtonX
			prompt.RequiresLineOfSight = false
			prompt.MaxActivationDistance = 10
			prompt.HoldDuration = 0
			prompt.Parent = head
			prompt.Triggered:Connect(function()
				self.saludar(a)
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
