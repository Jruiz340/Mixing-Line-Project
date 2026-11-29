--[[
	LA CAVERNA (29/11/2026; el dueño: "algunas cosas que ya tenemos las dejamos
	subterráneas para tener el doble de espacio… que la subterránea sea de alto
	espacio, con buenas decoraciones y ambientación de cueva, con hormiguitas y
	cosas de cueva"). Plan: PLAN_LOBBY_ARRIBA_ABAJO.md. En la historia es EL
	FOSO, bajo el Campamento (LORE.md, 8).

	Una cueva enorme bajo el parque: de TERRENO (roca; no cuesta piezas), con el
	suelo en SUELO y el techo en TECHO (60 de alto), por debajo de la Galería de
	juegos (que llega a -38). Paredes y techo irregulares (bolas de roca), seis
	columnas, un camino en anillo y otro al centro, y el ambiente: estalactitas,
	estalagmitas, setas que brillan, cristales, raíces que cuelgan y faroles.
	Se baja en un MONTACARGAS de mina junto a la plaza (CavernaService hace el
	viaje; CavernaCliente funde a negro).

	Las GRUTAS (Caverna.GRUTAS): los huecos que se dejan libres en el anillo de
	fuera para lo que baja en las tandas siguientes (minijuegos, club…).

	En Lune no hay terreno: se construyen solo las piezas.
]]
local Caverna = {}

Caverna.SUELO = -108 -- la cara de arriba del suelo (múltiplo de 4: el agua del terreno)
Caverna.TECHO = -48 -- el techo (la roca llega a -42; la Galería empieza en -38)
Caverna.RADIO = 226 -- el hueco de la cueva
Caverna.RADIO_ROCA = 244
Caverna.ANILLO = 120 -- el camino en anillo
Caverna.PLAZA = 42 -- la plaza del centro (la Gran Gruta)
-- el montacargas: la misma columna arriba (junto a la plaza, al lado de la
-- roca de los amigos; comprobado con Play: no toca nada) y abajo
Caverna.ASCENSOR = { x = -55, z = -15 }
-- los huecos de las grutas: { grados, radio, radio libre }
Caverna.GRUTAS = {}
for i = 0, 8 do
	table.insert(Caverna.GRUTAS, { grados = i * 40 + 20, radio = 175, libre = 46 })
end
-- las columnas de roca
Caverna.COLUMNAS = {}
for i = 0, 5 do
	table.insert(Caverna.COLUMNAS, { grados = i * 60 + 40, radio = 84 })
end

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end
local ROCA, ROCA2, ROCA3 = rgb(96, 90, 84), rgb(78, 74, 70), rgb(112, 104, 94)
local MADERA, MADERA2 = rgb(104, 72, 48), rgb(78, 54, 38)
local LATON = rgb(176, 136, 70)

local function caja(padre, cf, size, color, mat, choca)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = choca == true
	p.CanTouch = false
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
	l.Parent = p
	return l
end

-- un punto de la cueva: (grados, radio) desde el centro del parque, a altura y
local function polar(O, grados, r, y)
	local a = math.rad(grados)
	return Vector3.new(O.X + math.cos(a) * r, y, O.Z + math.sin(a) * r)
end

-- ¿está libre (fuera de la plaza, los caminos, las grutas y el ascensor)?
local function libre(O, p, margen)
	local d = Vector3.new(p.X - O.X, 0, p.Z - O.Z)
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
	for _, g in Caverna.GRUTAS do
		local c = polar(O, g.grados, g.radio, 0)
		if (Vector3.new(p.X, 0, p.Z) - Vector3.new(c.X, 0, c.Z)).Magnitude < g.libre + margen then
			return false
		end
	end
	for _, c in Caverna.COLUMNAS do
		local q = polar(O, c.grados, c.radio, 0)
		if (Vector3.new(p.X, 0, p.Z) - Vector3.new(q.X, 0, q.Z)).Magnitude < 14 + margen then
			return false
		end
	end
	-- los caminos del centro a cada gruta (de la plaza al anillo)
	local ang = math.deg(math.atan2(d.Z, d.X)) % 360
	if r < Caverna.ANILLO then
		for _, g in Caverna.GRUTAS do
			local dg = math.abs(((ang - g.grados + 180) % 360) - 180)
			if math.rad(dg) * r < 6 + margen then
				return false
			end
		end
	end
	return true
end

-- EL TERRENO: la roca, el hueco, las paredes y el techo irregulares, el suelo
-- de tierra, los caminos y las columnas
local function terreno(O, rng)
	local T = workspace:FindFirstChildOfClass("Terrain")
	assert(T, "sin Terrain")
	local S, C = Caverna.SUELO, Caverna.TECHO
	local alto = (C + 6) - (S - 4)
	T:FillCylinder(CFrame.new(O.X, (S - 4 + C + 6) / 2, O.Z), alto, Caverna.RADIO_ROCA, Enum.Material.Rock)
	-- el hueco
	T:FillCylinder(CFrame.new(O.X, (S + C) / 2, O.Z), C - S, Caverna.RADIO, Enum.Material.Air)
	-- paredes irregulares: bolas de roca por el borde
	for g = 0, 359, 9 do
		local r = Caverna.RADIO + rng:NextNumber(-8, 6)
		local rad = rng:NextNumber(12, 22)
		T:FillBall(polar(O, g + rng:NextNumber(-3, 3), r, rng:NextNumber(S + 8, C - 8)), rad, Enum.Material.Rock)
	end
	-- el techo: bultos que cuelgan
	for _ = 1, 140 do
		local g, r = rng:NextNumber(0, 360), rng:NextNumber(30, Caverna.RADIO - 6)
		T:FillBall(polar(O, g, r, C + rng:NextNumber(-1, 3)), rng:NextNumber(4, 10), Enum.Material.Rock)
	end
	-- el suelo de tierra (la roca de abajo, pintada) y lomas suaves cerca de la pared
	local reg = Region3.new(Vector3.new(O.X - Caverna.RADIO, S - 8, O.Z - Caverna.RADIO), Vector3.new(O.X + Caverna.RADIO, S, O.Z + Caverna.RADIO)):ExpandToGrid(4)
	T:ReplaceMaterial(reg, 4, Enum.Material.Rock, Enum.Material.Ground)
	for g = 0, 359, 14 do
		T:FillBall(polar(O, g + rng:NextNumber(-5, 5), Caverna.RADIO - rng:NextNumber(6, 18), S), rng:NextNumber(6, 12), Enum.Material.Mud)
	end
	-- los caminos: la plaza del centro, el anillo y un camino a cada gruta
	T:FillCylinder(CFrame.new(O.X, S - 0.5, O.Z), 1, Caverna.PLAZA, Enum.Material.Cobblestone)
	for g = 0, 359, 3 do
		T:FillBlock(CFrame.new(polar(O, g, Caverna.ANILLO, S - 0.5)) * CFrame.Angles(0, -math.rad(g), 0), Vector3.new(8, 1, 8), Enum.Material.Pavement)
	end
	for _, gr in Caverna.GRUTAS do
		local a = polar(O, gr.grados, Caverna.PLAZA - 2, S - 0.5)
		local b = polar(O, gr.grados, gr.radio - gr.libre + 6, S - 0.5)
		local mid, len = (a + b) / 2, (b - a).Magnitude
		T:FillBlock(CFrame.lookAt(mid, b), Vector3.new(7, 1, len), Enum.Material.Pavement)
	end
	-- las columnas: del suelo al techo, más anchas abajo y arriba
	for _, c in Caverna.COLUMNAS do
		local p = polar(O, c.grados, c.radio, (S + C) / 2)
		T:FillCylinder(CFrame.new(p), C - S + 8, rng:NextNumber(5, 7), Enum.Material.Rock)
		T:FillBall(Vector3.new(p.X, S + 2, p.Z), rng:NextNumber(9, 11), Enum.Material.Rock)
		T:FillBall(Vector3.new(p.X, C - 2, p.Z), rng:NextNumber(10, 12), Enum.Material.Rock)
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

-- un corro de setas que brillan (una con luz)
local function setas(padre, base, rng, conLuz)
	local tonos = { rgb(84, 150, 140), rgb(150, 120, 84), rgb(120, 100, 160) }
	local tono = tonos[rng:NextInteger(1, #tonos)]
	for i = 1, rng:NextInteger(3, 5) do
		local off = Vector3.new(rng:NextNumber(-3, 3), 0, rng:NextNumber(-3, 3))
		local h = rng:NextNumber(1.2, 3.6)
		local pie = caja(padre, CFrame.new(base + off + Vector3.new(0, h / 2, 0)), Vector3.new(0.5, h, 0.5), rgb(214, 204, 186), Enum.Material.SmoothPlastic)
		pie.CastShadow = false
		local w = h * rng:NextNumber(0.7, 1.1)
		local som = caja(padre, CFrame.new(base + off + Vector3.new(0, h + 0.25, 0)) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0),
			Vector3.new(w, 0.6, w), tono, Enum.Material.Neon)
		som.CastShadow = false
		if conLuz and i == 1 then
			luz(som, tono, 12, 0.9)
		end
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

-- un farol de mina en su poste
local function farol(padre, base)
	local poste = caja(padre, CFrame.new(base + Vector3.new(0, 3, 0)), Vector3.new(0.6, 6, 0.6), MADERA2, Enum.Material.Wood, true)
	poste.CastShadow = false
	caja(padre, CFrame.new(base + Vector3.new(0.9, 5.8, 0)), Vector3.new(1.8, 0.3, 0.3), MADERA2, Enum.Material.Wood).CastShadow = false
	local lamp = caja(padre, CFrame.new(base + Vector3.new(1.6, 5, 0)), Vector3.new(0.9, 1.2, 0.9), rgb(255, 210, 150), Enum.Material.Neon)
	lamp.CastShadow = false
	luz(lamp, rgb(255, 200, 140), 22, 1.3)
	caja(padre, CFrame.new(base + Vector3.new(1.6, 5.75, 0)), Vector3.new(1.2, 0.25, 1.2), rgb(52, 48, 46), Enum.Material.Metal).CastShadow = false
end

--[[
	EL MONTACARGAS de mina: castillete de madera (cuatro postes, riostras, la
	rueda arriba) con la jaula y su plataforma. `marco`: en el suelo, +Z hacia
	donde se entra (la plaza). `destino` = adónde lleva.
]]
local function montacargas(padre, marco, alto, texto, destino, accion)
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
	for _, sx in ipairs({ -1, 1 }) do
		local f = caja(m, en(sx * 8.4, 6.5, 7.6), Vector3.new(0.9, 1.2, 0.9), rgb(255, 210, 150), Enum.Material.Neon)
		luz(f, rgb(255, 200, 140), 16, 1)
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
	-- estalactitas
	local n = 0
	for _ = 1, 400 do
		if n >= 70 then
			break
		end
		local p = polar(O, rng:NextNumber(0, 360), rng:NextNumber(20, Caverna.RADIO - 14), C)
		if libre(O, p, -8) then
			n += 1
			punta(deco, p, true, rng:NextNumber(4, 12), rng:NextNumber(2, 4.5), rng)
		end
	end
	-- estalagmitas (más cerca de las paredes)
	n = 0
	for _ = 1, 400 do
		if n >= 40 then
			break
		end
		local p = polar(O, rng:NextNumber(0, 360), rng:NextNumber(60, Caverna.RADIO - 12), S)
		if libre(O, p, 2) then
			n += 1
			punta(deco, p, false, rng:NextNumber(3, 9), rng:NextNumber(2, 4), rng)
		end
	end
	-- setas
	n = 0
	for _ = 1, 400 do
		if n >= 26 then
			break
		end
		local p = polar(O, rng:NextNumber(0, 360), rng:NextNumber(55, Caverna.RADIO - 12), S)
		if libre(O, p, 2) then
			n += 1
			setas(deco, p, rng, n % 2 == 0)
		end
	end
	-- cristales
	n = 0
	for _ = 1, 400 do
		if n >= 16 then
			break
		end
		local p = polar(O, rng:NextNumber(0, 360), rng:NextNumber(70, Caverna.RADIO - 10), S)
		if libre(O, p, 2) then
			n += 1
			cristales(deco, p, rng, n % 2 == 1)
		end
	end
	-- raíces
	n = 0
	for _ = 1, 300 do
		if n >= 34 then
			break
		end
		local p = polar(O, rng:NextNumber(0, 360), rng:NextNumber(30, Caverna.RADIO - 20), C)
		if libre(O, p, -4) then
			n += 1
			raiz(deco, p, rng)
		end
	end
	-- faroles: alrededor de la plaza del centro y a lo largo del anillo
	for g = 0, 359, 45 do
		farol(deco, polar(O, g + 22, Caverna.PLAZA + 3, S))
	end
	for g = 0, 359, 20 do
		farol(deco, polar(O, g + 10, Caverna.ANILLO + 7, S))
	end
	-- los dos montacargas: arriba (junto a la plaza) y abajo, en la misma columna
	local A = Caverna.ASCENSOR
	local arriba = Vector3.new(O.X + A.x, -0.25, O.Z + A.z)
	-- la boca mira a la plaza (arriba) y al centro de la cueva (abajo)
	local hacia = Vector3.new(O.X, 0, O.Z)
	local abajo = Vector3.new(O.X + A.x, S, O.Z + A.z)
	local mArriba = montacargas(modelo, CFrame.lookAt(arriba, Vector3.new(hacia.X, arriba.Y, hacia.Z)) * CFrame.Angles(0, math.pi, 0), 16, "LA CAVERNA", abajo + Vector3.new(0, 4, 0), "Bajar")
	mArriba.Name = "MontacargasArriba"
	local mAbajo = montacargas(modelo, CFrame.lookAt(abajo, Vector3.new(hacia.X, abajo.Y, hacia.Z)) * CFrame.Angles(0, math.pi, 0), C - S - 4, "AL CAMPAMENTO", arriba + Vector3.new(0, 4, 0), "Subir")
	mAbajo.Name = "MontacargasAbajo"
	modelo.Parent = padre
	return modelo
end

return Caverna
