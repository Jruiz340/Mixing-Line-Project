--[[
	PueblosZonas (22/11/2026): EL PUEBLITO DE CADA ZONA.

	El dueño: "que todo quede bien como un pueblito... puedes hacer las zonas
	más largas, no que compriman las otras zonas, sino de largo, que tengan
	más espacio; puedes hacer cuevas de minería o cosas subterráneas... no
	hay excusa de cosas mediocres ni mal hechas".

	Las zonas crecieron hacia fuera (Lobby.BIOME_RING.outer: de 466 a 596).
	En esa franja nueva, detrás de lo de siempre, cada zona tiene su BARRIO:
	  - una PLAZA (terreno de camino) con su centro: pozo, fogata, campana,
	    tótem, abrevadero, fuente, árbol de reunión, escultura de hielo;
	  - SEIS EDIFICIOS de su estilo mirando a la plaza, cada uno con su
	    oficio delante (yunque, horno, puesto, telar, tinajas...);
	  - PUESTOS de mercado entre ellos;
	  - un CAMINO con faroles que lo une a los senderos de antes (buscado
	    sin pisar lagunas ni sitios);
	  - al fondo, un CERRO con una MINA o CUEVA: escalera que baja a una sala
	    BAJO TIERRA (terreno vaciado) con lo suyo: la bodega de la granja,
	    la mina de carbón del otoño, la cueva de jade del bambú, el cenote de
	    la selva, la mina de oro del oeste, la tumba del desierto, la cueva
	    pintada de la sabana y la mina de hielo del invierno.
	Cada cosa con nombre (Mercado, Yunque, Mina, Vetas...) queda en `sitios`
	para las actividades de los noobs (ActividadesNoob).

	Se arma en Lobby (biomes), ANTES que las escenas y los árboles: así lo
	demás se aparta del barrio. En Lune no hay terreno: solo las piezas.
]]
local PZ = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end
local V = Vector3.new
local M = Enum.Material
local CREMA = rgb(236, 224, 200)

-- dónde: la plaza a PLAZA_R del centro del parque (en grados de su zona)
PZ.PLAZA_R = 515
PZ.PLAZA_RADIO = 16

----------------------------------------------------------------------
-- Piezas
----------------------------------------------------------------------
local function pieza(parent, nombre, size, cf, color, mat, choca)
	local p = Instance.new("Part")
	p.Name = nombre
	p.Anchored = true
	p.CanCollide = choca == true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = mat or M.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end
local function cuna(parent, nombre, size, cf, color, mat, choca)
	local p = Instance.new("WedgePart")
	p.Name = nombre
	p.Anchored = true
	p.CanCollide = choca == true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = mat or M.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end
-- un "kit" local: cf en el suelo; b(nombre, size, x, y, z, color, mat, choca)
local function marco(parent, cf)
	local K = { cf = cf, m = parent }
	function K.b(nombre, size, x, y, z, color, mat, choca, rot)
		return pieza(parent, nombre, size, cf * CFrame.new(x, y, z) * (rot or CFrame.identity), color, mat, choca)
	end
	-- cilindro de pie (eje vertical)
	function K.cil(nombre, alto, diam, x, y, z, color, mat, choca)
		local p = pieza(parent, nombre, V(alto, diam, diam), cf * CFrame.new(x, y, z) * CFrame.Angles(0, 0, math.rad(90)), color, mat, choca)
		p.Shape = Enum.PartType.Cylinder
		return p
	end
	-- cilindro tumbado (eje x local)
	function K.rueda(nombre, ancho, diam, x, y, z, color, mat, rot)
		local p = pieza(parent, nombre, V(ancho, diam, diam), cf * CFrame.new(x, y, z) * (rot or CFrame.identity), color, mat)
		p.Shape = Enum.PartType.Cylinder
		return p
	end
	function K.bola(nombre, d, x, y, z, color, mat)
		local p = pieza(parent, nombre, V(d, d, d), cf * CFrame.new(x, y, z), color, mat)
		p.Shape = Enum.PartType.Ball
		return p
	end
	function K.cuna(nombre, size, x, y, z, color, mat, rot, choca)
		return cuna(parent, nombre, size, cf * CFrame.new(x, y, z) * (rot or CFrame.identity), color, mat, choca)
	end
	return K
end

-- (23/11/2026) una RUEDA QUE GIRA: un modelo con la etiqueta "RuedaGira"
-- (el cliente, AmbienteZonas, lo hace girar despacio cuando estás cerca)
local function ruedaQueGira(parent, nombre, centro, eje, vel)
	local rg = Instance.new("Model")
	rg.Name = nombre
	rg:SetAttribute("Centro", centro)
	rg:SetAttribute("Eje", eje)
	rg:SetAttribute("Vel", vel)
	pcall(function()
		game:GetService("CollectionService"):AddTag(rg, "RuedaGira")
	end)
	rg.Parent = parent
	return rg
end
local function luz(part, color, rango, brillo)
	local l = Instance.new("PointLight")
	l.Color = color or rgb(255, 206, 140)
	l.Range = rango or 14
	l.Brightness = brillo or 0.9
	l.Shadows = false
	l.Parent = part
	return l
end
local function humo(part, rate)
	local e = Instance.new("ParticleEmitter")
	e.Name = "Humo"
	e.Texture = "rbxasset://textures/particles/smoke_main.dds"
	e.Color = ColorSequence.new(rgb(206, 202, 198))
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 4) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 1) })
	e.Lifetime = NumberRange.new(4, 6)
	e.Rate = rate or 2.5
	e.Speed = NumberRange.new(2, 3)
	e.SpreadAngle = Vector2.new(8, 8)
	e.Acceleration = V(1, 0.3, 0.4)
	e.LightInfluence = 1
	e.Parent = part
	return e
end
local function fuego(part, size)
	local f = Instance.new("Fire")
	f.Size = size or 3
	f.Heat = 5
	f.Color = rgb(255, 150, 60)
	f.SecondaryColor = rgb(255, 210, 120)
	f.Parent = part
	-- (23/11/2026) su luz titila (AmbienteZonas, etiqueta "Parpadea")
	pcall(function()
		game:GetService("CollectionService"):AddTag(part, "Parpadea")
	end)
	return f
end
-- (23/11/2026) algo que SE BALANCEA con el viento (banderines, ropa tendida,
-- la campana): un modelo con la etiqueta "Balancea", el punto de giro, el
-- eje, cuánto (radianes) y cada cuánto (vueltas por segundo); lo mueve el
-- cliente (AmbienteZonas)
local function balancea(parent, nombre, pivote, eje, amp, freq)
	local m = Instance.new("Model")
	m.Name = nombre
	m:SetAttribute("Pivote", pivote)
	m:SetAttribute("Eje", eje)
	m:SetAttribute("Amp", amp)
	m:SetAttribute("Freq", freq)
	m:SetAttribute("Fase", (pivote.X * 0.37 + pivote.Z * 0.21) % 6.28)
	pcall(function()
		game:GetService("CollectionService"):AddTag(m, "Balancea")
	end)
	m.Parent = parent
	return m
end
-- un letrero de madera con letras crema
local function letrero(K, texto, x, y, z, ancho, madera)
	local tabla = K.b("Letrero", V(ancho, 1.4, 0.3), x, y, z, madera or rgb(92, 62, 40), M.WoodPlanks)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.MaxDistance = 160
	gui.Parent = tabla
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.Font = Enum.Font.GothamBlack
	t.TextScaled = true
	t.TextColor3 = CREMA
	t.Text = texto
	t.Parent = gui
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0.06, 0)
	pad.PaddingRight = UDim.new(0.06, 0)
	pad.PaddingTop = UDim.new(0.14, 0)
	pad.PaddingBottom = UDim.new(0.14, 0)
	pad.Parent = gui
	return tabla
end

----------------------------------------------------------------------
-- LA CASA: un edificio con estilo. `cf` en el suelo, la puerta a -z.
--   o.w, o.d, o.h: ancho, fondo, alto de pared
--   o.pared, o.paredMat, o.techo, o.techoMat, o.zocalo, o.madera
--   o.tipo: "aguas" (dos aguas), "plano" (azotea con pretil), "cupula",
--           "pagoda" (dos pisos de alero), "choza" (redonda con cono),
--           "zancos" (sobre pilotes, techo de paja), "fachada" (del oeste)
--   o.letrero: texto sobre la puerta; o.chimenea; o.nieve; o.porche
----------------------------------------------------------------------
local function casa(parent, nombre, cf, o)
	local m = Instance.new("Model")
	m.Name = nombre
	m.Parent = parent
	local K = marco(m, cf)
	local w, d, h = o.w or 12, o.d or 10, o.h or 7
	local pared, techo = o.pared, o.techo
	local madera = o.madera or rgb(84, 58, 40)
	local zoc = o.zocalo or rgb(124, 118, 110)
	local vidrio = rgb(240, 190, 120)
	local base = 0
	if o.tipo == "zancos" then
		base = 3.5
		for _, x in ipairs({ -1, 1 }) do
			for _, z in ipairs({ -1, 1 }) do
				K.b("Pilote", V(0.8, base, 0.8), x * (w / 2 - 0.6), base / 2, z * (d / 2 - 0.6), madera, M.Wood, true)
			end
		end
		K.b("Plataforma", V(w + 2, 0.5, d + 3), 0, base, -1, madera:Lerp(rgb(255, 255, 255), 0.08), M.WoodPlanks, true)
		-- la escalera de mano hasta la puerta
		for i = 0, 4 do
			K.b("Peldano", V(2.4, 0.25, 0.5), 0, 0.5 + i * 0.75, -d / 2 - 3.2 - (4 - i) * 0.35, madera, M.Wood, true)
		end
		for _, x in ipairs({ -1.25, 1.25 }) do
			K.b("Larguero", V(0.25, 4.4, 0.3), x, 2.1, -d / 2 - 3.9, madera, M.Wood, false, CFrame.Angles(-0.4, 0, 0))
		end
	elseif o.tipo ~= "choza" then
		K.b("Zocalo", V(w + 0.8, 0.8, d + 0.8), 0, 0.4, 0, zoc, M.Cobblestone, true)
		base = 0.8
	end
	if o.tipo == "choza" then
		-- redonda: pared de adobe y techo de paja en cono escalonado
		local r = w / 2
		K.cil("ParedChoza", h, w, 0, h / 2, 0, pared, o.paredMat or M.Sand, true)
		K.cil("Franja", 0.6, w + 0.1, 0, h * 0.35, 0, pared:Lerp(rgb(0, 0, 0), 0.2), o.paredMat or M.Sand)
		for i = 0, 4 do
			local dd = w + 2.4 - i * (w + 2.4) / 5
			K.cil("Paja", 1.1, dd, 0, h + 0.4 + i * 1.05, 0, techo:Lerp(rgb(0, 0, 0), i * 0.03), o.techoMat or M.Grass, i == 0)
		end
		K.b("PajaPunta", V(0.5, 1.6, 0.5), 0, h + 6, 0, madera, M.Wood)
		K.b("Puerta", V(2.2, 3.6, 0.6), 0, 1.8, -r + 0.1, rgb(46, 34, 26), M.Wood)
		K.b("Dintel", V(2.8, 0.4, 0.8), 0, 3.8, -r + 0.05, madera, M.Wood)
		for _, s in ipairs({ -1, 1 }) do
			local win = K.b("Ventana", V(1, 1, 0.4), s * r * 0.72, h * 0.62, -r * 0.7, vidrio, M.Neon)
			win.CFrame = cf * CFrame.Angles(0, s * 0.8, 0) * CFrame.new(0, h * 0.62, -r + 0.05)
			win.CastShadow = false
			if s == 1 then
				luz(win, nil, 12, 0.7)
			end
		end
		return m, K
	end
	-- las paredes en hiladas de dos tonos (las casas sencillas, de una pieza)
	local filas = o.sencilla and 1 or 4
	for i = 0, filas - 1 do
		local c = i % 2 == 0 and pared or pared:Lerp(rgb(0, 0, 0), 0.07)
		K.b("Pared", V(w, h / filas, d), 0, base + (i + 0.5) * h / filas, 0, c, o.paredMat or M.WoodPlanks, true)
	end
	-- esquinas
	for _, x in ipairs({ -1, 1 }) do
		for _, z in ipairs({ -1, 1 }) do
			K.b("Esquina", V(0.8, h + 0.2, 0.8), x * w / 2, base + h / 2, z * d / 2, o.esquina or madera, o.esquinaMat or M.Wood)
		end
	end
	local top = base + h
	-- el techo
	if o.tipo == "fachada" then
		-- EL OESTE: tejado de tablas un poco caído hacia atrás y una FACHADA
		-- FALSA alta delante (con su cornisa), como las calles de los westerns
		K.b("Tejado", V(w + 0.8, 0.5, d + 0.8), 0, top + 0.5, 0.2, techo, M.WoodPlanks, true, CFrame.Angles(math.rad(-6), 0, 0))
		local alta = o.sencilla and 2.6 or 4
		K.b("FachadaFalsa", V(w + 1, alta, 0.6), 0, top + alta / 2, -d / 2 - 0.3, pared:Lerp(rgb(0, 0, 0), 0.12), M.WoodPlanks, true)
		K.b("Cornisa", V(w + 1.6, 0.4, 1), 0, top + alta + 0.2, -d / 2 - 0.3, madera, M.Wood)
		if not o.sencilla then
			K.b("Remate", V(w * 0.4, 0.8, 0.5), 0, top + alta + 0.8, -d / 2 - 0.3, pared:Lerp(rgb(0, 0, 0), 0.12), M.WoodPlanks)
		end
	elseif o.tipo == "plano" or o.tipo == "cupula" then
		K.b("Azotea", V(w + 0.6, 0.6, d + 0.6), 0, top + 0.3, 0, pared:Lerp(rgb(0, 0, 0), 0.1), o.paredMat or M.Sandstone, true)
		for _, z in ipairs({ -1, 1 }) do
			K.b("Pretil", V(w + 0.6, 1, 0.5), 0, top + 1, z * (d / 2 + 0.05), pared, o.paredMat or M.Sandstone)
		end
		for _, x in ipairs({ -1, 1 }) do
			K.b("Pretil", V(0.5, 1, d + 0.6), x * (w / 2 + 0.05), top + 1, 0, pared, o.paredMat or M.Sandstone)
		end
		-- vigas que asoman
		for i = -2, 2 do
			K.b("Viga", V(0.4, 0.4, 1), i * w / 5.5, top - 0.8, -d / 2 - 0.4, madera, M.Wood)
		end
		if o.tipo == "cupula" then
			K.cil("Tambor", 1.2, math.min(w, d) * 0.55, 0, top + 1.2, 0, pared, o.paredMat or M.Sandstone)
			local cup = K.bola("Cupula", math.min(w, d) * 0.55, 0, top + 1.8, 0, techo, o.techoMat or M.SmoothPlastic)
			cup.Size = V(cup.Size.X, cup.Size.Y * 0.9, cup.Size.Z)
			K.b("Remate", V(0.3, 1.4, 0.3), 0, top + 1.8 + math.min(w, d) * 0.27 + 0.6, 0, rgb(176, 140, 80), M.Metal)
		end
	elseif o.tipo == "pagoda" then
		for piso = 0, 1 do
			local ww, dd = w + 3 - piso * 3, d + 3 - piso * 3
			local y = top + 0.3 + piso * 3.2
			K.b("Alero", V(ww, 0.5, dd), 0, y, 0, techo, o.techoMat or M.Slate, true)
			K.b("Alero2", V(ww - 1.6, 0.5, dd - 1.6), 0, y + 0.5, 0, techo:Lerp(rgb(0, 0, 0), 0.1), o.techoMat or M.Slate)
			for _, x in ipairs({ -1, 1 }) do
				for _, z in ipairs({ -1, 1 }) do
					K.b("Punta", V(0.9, 0.5, 0.9), x * (ww / 2 - 0.2), y + 0.4, z * (dd / 2 - 0.2), techo, o.techoMat or M.Slate, false, CFrame.Angles(z * 0.35, 0, -x * 0.35))
				end
			end
			if piso == 0 then
				K.b("Cuerpo2", V(w - 3, 2.4, d - 3), 0, y + 1.6, 0, pared, o.paredMat or M.Plaster)
			end
		end
		K.b("Remate", V(0.5, 2, 0.5), 0, top + 5.2, 0, rgb(176, 140, 80), M.Metal)
	else
		-- a dos aguas (cumbrera a lo ancho), con hastiales de cuña
		local rh = o.alturaTecho or 4
		local over = 0.8
		local half = d / 2 + over
		local slope = math.atan(rh / half)
		local L = math.sqrt(half * half + rh * rh)
		for _, z in ipairs({ -1, 1 }) do
			K.b("Faldon", V(w + over * 2, 0.55, L), 0, top + rh / 2, z * half / 2, techo, o.techoMat or M.Slate, true, CFrame.Angles(z * slope, 0, 0))
			if o.nieve then
				K.b("NieveTecho", V(w + over * 2 - 0.2, 0.35, L - 0.4), 0, top + rh / 2 + 0.4, z * half / 2, rgb(232, 236, 240), M.Snow, false, CFrame.Angles(z * slope, 0, 0) * CFrame.new(0, 0.05, 0))
			end
		end
		K.b("Cumbrera", V(w + over * 2 + 0.3, 0.5, 0.6), 0, top + rh + 0.15, 0, madera, M.Wood)
		for _, x in ipairs({ -1, 1 }) do
			for _, z in ipairs({ -1, 1 }) do
				K.cuna("Hastial", V(0.4, rh, d / 2), x * (w / 2 - 0.2), top + rh / 2, z * d / 4, pared, o.paredMat or M.WoodPlanks, CFrame.Angles(0, z == 1 and math.pi or 0, 0))
			end
		end
		if o.chimenea then
			local ch = K.b("Chimenea", V(1.4, rh + 2.6, 1.4), w * 0.28, top + (rh + 2.6) / 2, d * 0.18, zoc, M.Brick)
			local boca = K.b("ChimeneaBoca", V(1.7, 0.4, 1.7), w * 0.28, top + rh + 2.8, d * 0.18, zoc:Lerp(rgb(0, 0, 0), 0.2), M.Brick)
			humo(boca, 2)
			local _ = ch
		end
	end
	-- la fachada: puerta, dintel, ventanas con luz y contraventanas
	local front = -d / 2
	K.b("Puerta", V(2.2, 3.7, 0.25), 0, base + 1.85, front - 0.1, rgb(58, 40, 28), M.WoodPlanks)
	K.b("Dintel", V(3, 0.45, 0.4), 0, base + 3.95, front - 0.15, madera, M.Wood)
	K.b("Pomo", V(0.25, 0.25, 0.2), 0.7, base + 1.8, front - 0.3, rgb(176, 140, 80), M.Metal)
	local nv = (w >= 11 and not o.sencilla) and 2 or 1
	for i = 1, nv do
		for _, s in ipairs({ -1, 1 }) do
			local x = s * (w * (nv == 2 and (0.18 + i * 0.12) or 0.3))
			if math.abs(x) < w / 2 - 1 then
				local win = K.b("Ventana", V(1.5, 1.5, 0.15), x, base + h * 0.55, front - 0.08, vidrio, M.Neon)
				win.CastShadow = false
				if not o.sencilla then
					K.b("Cruz", V(0.15, 1.5, 0.2), x, base + h * 0.55, front - 0.14, madera, M.Wood)
				end
				K.b("Alfeizar", V(2, 0.25, 0.4), x, base + h * 0.55 - 0.95, front - 0.2, madera, M.Wood)
				if o.contraventanas and not o.sencilla then
					for _, cs in ipairs({ -1, 1 }) do
						K.b("Contraventana", V(0.7, 1.7, 0.15), x + cs * 1.15, base + h * 0.55, front - 0.12, o.contraventanas, M.WoodPlanks)
					end
				end
				if i == 1 and s == 1 then
					luz(win, nil, 14, 0.75)
				end
			end
		end
	end
	-- las ventanas de los lados
	for _, s in ipairs(o.sencilla and {} or { -1, 1 }) do
		local win = K.b("VentanaLado", V(0.15, 1.4, 1.4), s * (w / 2 + 0.05), base + h * 0.55, 0, vidrio, M.Neon)
		win.CastShadow = false
	end
	if o.porche and not o.sencilla then
		K.b("Porche", V(w * 0.8, 0.35, 2.6), 0, base - 0.1, front - 1.4, madera:Lerp(rgb(255, 255, 255), 0.1), M.WoodPlanks, true)
		K.b("Tejadillo", V(w * 0.8, 0.3, 3), 0, base + 4.6, front - 1.5, techo, o.techoMat or M.Slate, false, CFrame.Angles(-0.18, 0, 0))
		for _, x in ipairs({ -1, 1 }) do
			K.b("Poste", V(0.35, 4.6, 0.35), x * (w * 0.4 - 0.3), base + 2.2, front - 2.6, madera, M.Wood)
		end
	end
	if o.letrero then
		local yL = base + h + (o.tipo == "plano" and 2.2 or (o.tipo == "fachada" and 2 or 0.9))
		letrero(K, o.letrero, 0, yL, front - (o.tipo == "fachada" and 0.75 or 0.45), math.min(w - 1, #o.letrero * 0.9 + 2), madera)
	end
	return m, K
end
PZ.casa = casa

----------------------------------------------------------------------
-- Lo que va delante de cada oficio
----------------------------------------------------------------------
local ADORNO = {}
function ADORNO.puesto(K, x, z, toldo, genero)
	local madera = rgb(110, 76, 50)
	K.b("Mostrador", V(5, 2.4, 2), x, 1.2, z, madera, M.WoodPlanks, true)
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			K.b("PostePuesto", V(0.3, 4.6, 0.3), x + sx * 2.35, 2.3, z + sz * 0.85, madera, M.Wood)
		end
	end
	-- el toldo a rayas
	for i = 0, 4 do
		local c = i % 2 == 0 and toldo or CREMA
		K.b("Toldo", V(1.1, 0.2, 3), x - 2.2 + i * 1.1, 4.75, z - 0.3, c, M.Fabric, false, CFrame.Angles(-0.25, 0, 0))
	end
	for i, c in ipairs(genero) do
		local gx = x - 1.8 + (i - 1) * 1.2
		K.b("Caja", V(1.1, 0.5, 1.2), gx, 2.65, z, rgb(150, 112, 70), M.WoodPlanks)
		for j = 0, 2 do
			K.bola("Genero", 0.55, gx - 0.3 + j * 0.3, 3.05 + (j % 2) * 0.12, z - 0.2 + (j % 2) * 0.35, c, M.SmoothPlastic)
		end
	end
end
function ADORNO.yunque(K, x, z)
	local hierro = rgb(62, 60, 64)
	K.b("YunqueBase", V(1, 1.6, 1), x, 0.8, z, rgb(96, 70, 48), M.Wood, true)
	K.b("Yunque", V(2, 0.6, 0.8), x, 1.9, z, hierro, M.Metal)
	K.cuna("YunquePico", V(0.8, 0.5, 0.9), x + 1.4, 1.95, z, hierro, M.Metal, CFrame.Angles(0, math.rad(-90), 0))
	-- la fragua con su fuego
	K.b("Fragua", V(2.6, 2.2, 2.2), x - 2.6, 1.1, z + 1.2, rgb(110, 100, 94), M.Brick, true)
	local brasa = K.b("Brasas", V(1.6, 0.3, 1.2), x - 2.6, 2.3, z + 1.2, rgb(255, 120, 40), M.Neon)
	fuego(brasa, 2)
	luz(brasa, rgb(255, 150, 70), 12, 1.2)
	K.b("Fuelle", V(0.9, 0.5, 1.4), x - 4.2, 1.6, z + 1.2, rgb(92, 60, 40), M.Fabric)
end
function ADORNO.horno(K, x, z)
	local ladrillo = rgb(168, 104, 78)
	K.b("HornoBase", V(3.6, 1.6, 3.2), x, 0.8, z, rgb(130, 122, 114), M.Cobblestone, true)
	local cup = K.bola("Horno", 3.4, x, 1.9, z, ladrillo, M.Brick)
	cup.Size = V(3.4, 2.8, 3.2)
	local boca = K.b("BocaHorno", V(1.3, 1, 0.3), x, 2.1, z - 1.55, rgb(255, 130, 50), M.Neon)
	luz(boca, rgb(255, 150, 70), 10, 1)
	K.b("Pala", V(0.2, 0.2, 3.4), x + 2.2, 1.4, z - 0.5, rgb(120, 86, 56), M.Wood, false, CFrame.Angles(0.5, 0, 0))
	for i = 0, 2 do
		K.b("Pan", V(0.9, 0.45, 0.5), x - 2.6, 1.3 + i * 0.01, z - 1 + i * 0.65, rgb(200, 150, 90), M.SmoothPlastic)
	end
	K.b("MesaPan", V(1.6, 1.1, 2.6), x - 2.6, 0.55, z - 0.35, rgb(110, 76, 50), M.WoodPlanks, true)
end
function ADORNO.barriles(K, x, z, n, color)
	for i = 1, n do
		local bx, bz = x + ((i - 1) % 2) * 1.6, z + math.floor((i - 1) / 2) * 1.6
		local bar = K.cil("Barril", 2, 1.4, bx, 1, bz, color or rgb(124, 86, 54), M.WoodPlanks, true)
		local _ = bar
		for _, y in ipairs({ 0.45, 1.55 }) do
			K.cil("Aro", 0.15, 1.48, bx, y, bz, rgb(70, 66, 66), M.Metal)
		end
	end
end
function ADORNO.cajas(K, x, z, n)
	for i = 1, n do
		local s = 1.2 + (i % 2) * 0.3
		K.b("Caja", V(s, s, s), x + (i - 1) * 1.5, s / 2 + (i == 3 and 1.5 or 0), z + (i % 2) * 0.4, rgb(150, 112, 70):Lerp(rgb(0, 0, 0), (i % 3) * 0.05), M.WoodPlanks, i ~= 3, CFrame.Angles(0, i * 0.3, 0))
	end
end
function ADORNO.tinajas(K, x, z, color)
	for i = 0, 3 do
		local d = 1 + (i % 2) * 0.4
		local t = K.bola("Tinaja", d, x + i * 1.2, d * 0.45, z + (i % 2) * 0.6, color, M.Slate)
		t.Size = V(d, d * 1.15, d)
		K.cil("Cuello", 0.35, d * 0.45, x + i * 1.2, d * 1.05, z + (i % 2) * 0.6, color:Lerp(rgb(0, 0, 0), 0.1), M.Slate)
	end
end
function ADORNO.lena(K, x, z)
	for fila = 0, 2 do
		for i = 0, 4 - fila do
			K.rueda("Lena", 2.6, 0.7, x, 0.35 + fila * 0.62, z - 1.4 + i * 0.7 + fila * 0.35, rgb(120, 84, 56), M.Wood, CFrame.Angles(0, math.rad(90), 0))
		end
	end
	K.b("Tocon", V(1.3, 1, 1.3), x + 2.2, 0.5, z, rgb(110, 80, 52), M.Wood, true)
	K.b("Hacha", V(0.15, 0.15, 1.8), x + 2.2, 1.5, z, rgb(110, 80, 52), M.Wood, false, CFrame.Angles(0.6, 0, 0))
end
function ADORNO.telar(K, x, z, hilo)
	local madera = rgb(110, 76, 50)
	for _, sx in ipairs({ -1, 1 }) do
		K.b("TelarPata", V(0.3, 3.4, 0.3), x + sx * 1.4, 1.7, z, madera, M.Wood)
	end
	K.b("TelarBarra", V(3.2, 0.3, 0.3), x, 3.3, z, madera, M.Wood)
	K.b("TelarBarra", V(3.2, 0.3, 0.3), x, 0.6, z, madera, M.Wood)
	K.b("Tela", V(2.6, 2.4, 0.08), x, 1.95, z, hilo, M.Fabric)
	K.b("TelaRaya", V(2.6, 0.3, 0.1), x, 2.4, z, CREMA, M.Fabric)
	for i = 0, 2 do
		K.cil("Ovillo", 0.6, 0.6, x + 2.2, 0.3 + i * 0.01, z - 0.6 + i * 0.6, hilo:Lerp(CREMA, i * 0.3), M.Fabric)
	end
end
function ADORNO.secadero(K, x, z, colorPieza)
	local madera = rgb(110, 76, 50)
	for _, sx in ipairs({ -1, 1 }) do
		K.b("SecaderoPata", V(0.3, 3.2, 0.3), x + sx * 2, 1.6, z, madera, M.Wood)
	end
	K.b("SecaderoBarra", V(4.4, 0.25, 0.25), x, 3.1, z, madera, M.Wood)
	for i = 0, 4 do
		K.b("Colgado", V(0.5, 1.3, 0.2), x - 1.6 + i * 0.8, 2.3, z, colorPieza:Lerp(rgb(0, 0, 0), (i % 2) * 0.12), M.Fabric)
	end
end
function ADORNO.carro(K, x, z, carga)
	local madera = rgb(124, 88, 58)
	K.b("Carro", V(3, 1, 5), x, 1.6, z, madera, M.WoodPlanks, true)
	for _, sx in ipairs({ -1, 1 }) do
		K.b("Baranda", V(0.25, 0.8, 5), x + sx * 1.4, 2.4, z, madera, M.Wood)
		K.rueda("Rueda", 0.35, 2.4, x + sx * 1.7, 1.2, z, rgb(90, 62, 42), M.Wood)
	end
	K.b("Varal", V(0.25, 0.25, 4), x - 0.6, 1.1, z - 4, madera, M.Wood, false, CFrame.Angles(0.15, 0, 0))
	K.b("Varal", V(0.25, 0.25, 4), x + 0.6, 1.1, z - 4, madera, M.Wood, false, CFrame.Angles(0.15, 0, 0))
	if carga then
		for i = 0, 3 do
			K.b("Carga", V(1.1, 0.9, 1.1), x - 0.6 + (i % 2) * 1.2, 2.55, z - 1.2 + math.floor(i / 2) * 2.2, carga, M.SmoothPlastic, false, CFrame.Angles(0, i * 0.4, 0))
		end
	end
end
function ADORNO.mesa(K, x, z, mantel)
	local madera = rgb(110, 76, 50)
	K.b("Mesa", V(3, 0.3, 2), x, 2.2, z, madera, M.WoodPlanks, true)
	if mantel then
		K.b("Mantel", V(2.4, 0.06, 2.1), x, 2.39, z, mantel, M.Fabric)
	end
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			K.b("PataMesa", V(0.25, 2.1, 0.25), x + sx * 1.3, 1.05, z + sz * 0.8, madera, M.Wood)
		end
		K.b("Banqueta", V(0.9, 1.1, 0.9), x + sx * 2.1, 0.55, z, madera, M.Wood, true)
	end
	K.cil("Jarra", 0.7, 0.5, x - 0.6, 2.7, z, rgb(170, 150, 120), M.Slate)
	K.cil("Jarra", 0.7, 0.5, x + 0.7, 2.7, z + 0.3, rgb(170, 150, 120), M.Slate)
end

----------------------------------------------------------------------
-- LOS BARRIOS: el estilo de cada zona
--   casas: { nombre, letrero, oficio (ADORNO + args) } en los 6 sitios
--   estilo: lo de casa() comun a la zona
--   centro: la pieza de la plaza
--   mina: { nombre, letrero, roca (terreno), rocaParte, madera, veta, sala }
----------------------------------------------------------------------
local B = {}
B.granja = {
	estilo = { tipo = "aguas", pared = rgb(176, 84, 70), paredMat = M.WoodPlanks, techo = rgb(88, 84, 86), chimenea = true, contraventanas = rgb(70, 96, 74), porche = true, esquina = rgb(226, 214, 196) },
	camino = M.Ground,
	casas = {
		{ "Panaderia", "PANADERÍA", "horno", w = 12 },
		{ "Herreria", "HERRERÍA", "yunque", w = 11, pared = rgb(140, 120, 104), paredMat = M.Cobblestone },
		{ "Lecheria", "LECHERÍA", "barriles", w = 10, pared = rgb(226, 214, 196) },
		{ "Granero2", "GRANERO", "carro", w = 13, pared = rgb(150, 70, 58) },
		{ "CasaMolinero", nil, "lena", w = 10, pared = rgb(200, 170, 120) },
		{ "Queseria", "QUESERÍA", "mesa", w = 10, pared = rgb(214, 190, 140) },
	},
	puestos = { { rgb(170, 70, 60), { rgb(200, 60, 50), rgb(230, 170, 60), rgb(120, 160, 70) } }, { rgb(90, 120, 80), { rgb(220, 120, 40), rgb(190, 50, 60), rgb(240, 210, 90) } } },
	centro = "pozo",
	mina = { nombre = "Bodega", letrero = "BODEGA", roca = M.Ground, rocaParte = rgb(120, 104, 84), rocaMat = M.Ground, cerro = rgb(98, 126, 72), cerroMat = M.Grass, madera = rgb(110, 76, 50), sala = "bodega" },
}
B.otono = {
	estilo = { tipo = "aguas", pared = rgb(134, 96, 66), paredMat = M.Wood, techo = rgb(120, 70, 50), chimenea = true, contraventanas = rgb(150, 90, 50), porche = true, alturaTecho = 5 },
	camino = M.Pavement,
	casas = {
		{ "Aserradero", "ASERRADERO", "lena", w = 14 },
		{ "Herreria", "HERRERÍA", "yunque", w = 11, pared = rgb(120, 112, 104), paredMat = M.Cobblestone },
		{ "Posada", "POSADA", "mesa", w = 13 },
		{ "Almacen", "ALMACÉN", "cajas", w = 11 }, -- (no "Mercado": así se llaman los puestos)
		{ "Mieleria", "MIEL", "tinajas", w = 10, pared = rgb(170, 120, 70) },
		{ "CasaLenador", nil, "lena", w = 10 },
	},
	puestos = { { rgb(170, 96, 50), { rgb(200, 120, 50), rgb(150, 60, 40), rgb(220, 180, 80) } }, { rgb(120, 80, 50), { rgb(160, 100, 60), rgb(230, 200, 120), rgb(180, 70, 50) } } },
	centro = "fogata",
	mina = { nombre = "Mina", letrero = "MINA DE CARBÓN", roca = M.Slate, rocaParte = rgb(96, 90, 86), rocaMat = M.Slate, cerro = rgb(150, 108, 70), cerroMat = M.LeafyGrass, madera = rgb(96, 66, 44), sala = "carbon" },
}
B.bambu = {
	estilo = { tipo = "pagoda", pared = rgb(232, 224, 206), paredMat = M.Plaster, techo = rgb(70, 74, 84), techoMat = M.Slate, madera = rgb(150, 60, 48), esquina = rgb(150, 60, 48) },
	camino = M.Pavement,
	casas = {
		{ "CasaTe2", "CASA DE TÉ", "mesa", w = 12 },
		{ "Ceramica", "CERÁMICA", "tinajas", w = 11 },
		{ "Telares", "SEDA", "telar", w = 11 },
		{ "Fideos", "FIDEOS", "horno", w = 11 },
		{ "Herboristeria", "HIERBAS", "secadero", w = 10 },
		{ "CasaPescador", nil, "secadero", w = 10 },
	},
	puestos = { { rgb(150, 60, 48), { rgb(240, 200, 210), rgb(110, 150, 90), rgb(240, 230, 200) } }, { rgb(70, 90, 110), { rgb(200, 80, 60), rgb(230, 200, 120), rgb(130, 170, 100) } } },
	centro = "campana",
	mina = { nombre = "CuevaJade", letrero = "CUEVA DE JADE", roca = M.Slate, rocaParte = rgb(110, 116, 106), rocaMat = M.Slate, cerro = rgb(98, 124, 80), cerroMat = M.Grass, madera = rgb(150, 60, 48), sala = "jade" },
}
B.selva = {
	estilo = { tipo = "zancos", pared = rgb(150, 116, 76), paredMat = M.Wood, techo = rgb(170, 150, 90), techoMat = M.Grass, madera = rgb(96, 70, 46), alturaTecho = 4.5 },
	camino = M.Ground,
	casas = {
		{ "Chamana", "CHAMÁN", "tinajas", w = 10 },
		{ "Cacao", "CACAO", "secadero", w = 11 },
		{ "Tejedora", "TEJIDOS", "telar", w = 10 },
		{ "Pescaderia", "PESCADO", "secadero", w = 10 },
		{ "CasaArbol", nil, "cajas", w = 10 },
		{ "Frutas", "FRUTAS", "carro", w = 11 },
	},
	puestos = { { rgb(200, 120, 50), { rgb(240, 200, 60), rgb(220, 90, 50), rgb(120, 170, 70) } }, { rgb(80, 120, 70), { rgb(160, 80, 160), rgb(240, 150, 50), rgb(230, 220, 120) } } },
	centro = "totem",
	mina = { nombre = "Cenote", letrero = "CENOTE", roca = M.Limestone, rocaParte = rgb(150, 146, 120), rocaMat = M.Limestone, cerro = rgb(72, 106, 62), cerroMat = M.LeafyGrass, madera = rgb(96, 70, 46), sala = "cenote" },
}
B.oeste = {
	estilo = { tipo = "fachada", pared = rgb(150, 104, 70), paredMat = M.WoodPlanks, techo = rgb(88, 62, 44), madera = rgb(104, 70, 46), porche = true, d = 9 },
	camino = M.Ground,
	casas = {
		{ "Barberia", "BARBERÍA", "barriles", w = 12 },
		{ "Herreria", "HERRERÍA", "yunque", w = 12 },
		{ "Correos", "CORREOS", "cajas", w = 12 },
		{ "Establos", "ESTABLOS", "carro", w = 14 },
		{ "Ensayador", "ORO", "barriles", w = 11 },
		{ "Botica", "BOTICA", "tinajas", w = 11 },
	},
	puestos = { { rgb(150, 70, 50), { rgb(200, 160, 90), rgb(120, 80, 50), rgb(220, 190, 120) } } },
	centro = "abrevadero",
	mina = { nombre = "MinaOro", letrero = "MINA DE ORO", roca = M.Sandstone, rocaParte = rgb(160, 102, 76), rocaMat = M.Sandstone, cerro = rgb(170, 116, 84), cerroMat = M.Sandstone, madera = rgb(104, 70, 46), sala = "oro" },
}
B.desierto = {
	estilo = { tipo = "plano", pared = rgb(206, 176, 132), paredMat = M.Sandstone, techo = rgb(90, 140, 150), madera = rgb(110, 80, 52), esquina = rgb(190, 160, 118), esquinaMat = M.Sandstone },
	camino = M.Sandstone,
	casas = {
		{ "Alfareria", "ALFARERÍA", "tinajas", w = 11, tipo = "cupula" },
		{ "Especias", "ESPECIAS", "puesto", w = 11 },
		{ "Alfombras", "ALFOMBRAS", "telar", w = 12 },
		{ "Caravasar", "CARAVASAR", "cajas", w = 14, tipo = "cupula" },
		{ "Perfumeria", "PERFUMES", "tinajas", w = 10 },
		{ "Panaderia", "PAN", "horno", w = 10, tipo = "cupula" },
	},
	puestos = { { rgb(170, 60, 50), { rgb(220, 140, 40), rgb(200, 60, 50), rgb(230, 200, 90) } }, { rgb(60, 100, 130), { rgb(150, 90, 50), rgb(240, 220, 160), rgb(120, 140, 70) } } },
	centro = "fuente",
	mina = { nombre = "Tumba", letrero = "TUMBA", roca = M.Sandstone, rocaParte = rgb(196, 168, 122), rocaMat = M.Sandstone, cerro = rgb(204, 182, 142), cerroMat = M.Sand, madera = rgb(110, 80, 52), sala = "tumba" },
}
B.sabana = {
	estilo = { tipo = "choza", pared = rgb(176, 130, 90), paredMat = M.Sand, techo = rgb(196, 168, 100), techoMat = M.Grass, madera = rgb(110, 80, 52) },
	camino = M.Ground,
	casas = {
		{ "ChozaJefe", nil, "tinajas", w = 12, h = 6 },
		{ "Tambores", nil, "barriles", w = 10 },
		{ "Ceramica", nil, "tinajas", w = 10 },
		{ "Cesteria", nil, "telar", w = 10 },
		{ "ChozaCazador", nil, "secadero", w = 10 },
		{ "Granero", nil, "cajas", w = 9, h = 4.5 },
	},
	puestos = { { rgb(180, 110, 50), { rgb(220, 160, 60), rgb(170, 70, 50), rgb(230, 210, 140) } } },
	centro = "arbol",
	mina = { nombre = "CuevaPintada", letrero = "CUEVA PINTADA", roca = M.Sandstone, rocaParte = rgb(170, 138, 108), rocaMat = M.Sandstone, cerro = rgb(166, 150, 102), cerroMat = M.Grass, madera = rgb(110, 80, 52), sala = "pinturas" },
}
B.invierno = {
	estilo = { tipo = "aguas", pared = rgb(120, 86, 60), paredMat = M.Wood, techo = rgb(80, 76, 80), chimenea = true, nieve = true, contraventanas = rgb(70, 90, 110), porche = true, alturaTecho = 5 },
	camino = M.Pavement,
	casas = {
		{ "Pieles", "PIELES", "secadero", w = 11 },
		{ "Herreria", "HERRERÍA", "yunque", w = 11, pared = rgb(120, 116, 112), paredMat = M.Cobblestone },
		{ "Taberna", "TABERNA", "mesa", w = 13 },
		{ "Trineos", "TRINEOS", "lena", w = 12 },
		{ "Pescaderia", "PESCADO", "barriles", w = 10 },
		{ "Chocolate", "CHOCOLATE", "horno", w = 10 },
	},
	puestos = { { rgb(120, 60, 60), { rgb(200, 80, 60), rgb(230, 220, 200), rgb(110, 80, 60) } }, { rgb(60, 90, 120), { rgb(240, 240, 240), rgb(200, 160, 90), rgb(150, 60, 50) } } },
	centro = "hielo",
	mina = { nombre = "MinaHielo", letrero = "MINA DE HIELO", roca = M.Glacier, rocaParte = rgb(170, 200, 220), rocaMat = M.Glacier, cerro = rgb(222, 226, 232), cerroMat = M.Snow, madera = rgb(96, 70, 50), sala = "hielo" },
}
PZ.BARRIOS = B

----------------------------------------------------------------------
-- El centro de la plaza
----------------------------------------------------------------------
local CENTRO = {}
function CENTRO.pozo(K)
	for i = 0, 7 do
		local a = i / 8 * math.pi * 2
		K.b("PozoPiedra", V(1.6, 2.2, 0.8), math.cos(a) * 1.9, 1.1, math.sin(a) * 1.9, rgb(140, 132, 122):Lerp(rgb(0, 0, 0), (i % 2) * 0.06), M.Cobblestone, true, CFrame.Angles(0, -a + math.pi / 2, 0))
	end
	K.cil("PozoAgua", 0.2, 3.2, 0, 1.6, 0, rgb(70, 110, 130), M.Glass)
	for _, s in ipairs({ -1, 1 }) do
		K.b("PozoPoste", V(0.4, 5, 0.4), s * 2.1, 2.5, 0, rgb(100, 70, 46), M.Wood)
	end
	K.rueda("Torno", 4.6, 0.6, 0, 4, 0, rgb(100, 70, 46), M.Wood)
	K.b("Cuerda", V(0.1, 1.6, 0.1), 0, 3.1, 0, rgb(170, 150, 110), M.Fabric)
	K.cil("Cubo", 0.8, 0.8, 0, 2.2, 0, rgb(120, 90, 60), M.WoodPlanks)
	for _, s in ipairs({ -1, 1 }) do
		K.b("PozoTejado", V(5.6, 0.3, 2.4), 0, 5.6, s * 1.05, rgb(88, 84, 86), M.Slate, false, CFrame.Angles(s * 0.55, 0, 0))
	end
end
function CENTRO.fogata(K)
	for i = 0, 7 do
		local a = i / 8 * math.pi * 2
		K.b("PiedraFogata", V(0.9, 0.6, 0.9), math.cos(a) * 1.6, 0.3, math.sin(a) * 1.6, rgb(110, 106, 100), M.Slate, false, CFrame.Angles(0, a, 0))
	end
	for i = 0, 3 do
		K.b("Tronco", V(0.4, 0.4, 2.6), 0, 0.5, 0, rgb(100, 70, 46), M.Wood, false, CFrame.Angles(0.5, i * math.pi / 4, 0))
	end
	local brasa = K.b("Brasas", V(1.2, 0.3, 1.2), 0, 0.4, 0, rgb(255, 130, 50), M.Neon)
	fuego(brasa, 4)
	luz(brasa, rgb(255, 160, 80), 22, 1.4)
	humo(brasa, 1.5)
	for i = 0, 3 do
		local a = i / 4 * math.pi * 2 + 0.4
		K.rueda("Banco", 4, 1.1, math.cos(a) * 5.5, 0.55, math.sin(a) * 5.5, rgb(120, 84, 56), M.Wood, CFrame.Angles(0, -a + math.pi / 2, 0))
	end
end
function CENTRO.campana(K)
	local rojo = rgb(150, 60, 48)
	K.b("BaseCampana", V(5, 0.8, 5), 0, 0.4, 0, rgb(140, 136, 128), M.Cobblestone, true)
	for _, x in ipairs({ -1, 1 }) do
		for _, z in ipairs({ -1, 1 }) do
			K.b("PilarCampana", V(0.5, 6, 0.5), x * 2, 3.8, z * 2, rojo, M.Wood)
		end
	end
	K.b("TejadoCampana", V(6.4, 0.5, 6.4), 0, 7, 0, rgb(70, 74, 84), M.Slate)
	K.b("TejadoCampana2", V(4.4, 0.5, 4.4), 0, 7.5, 0, rgb(60, 64, 74), M.Slate)
	-- la campana se mece despacio colgada de la viga (23/11/2026)
	local KC = marco(balancea(K.m, "CampanaMece", (K.cf * CFrame.new(0, 6.6, 0)).Position, K.cf.RightVector, 0.09, 0.22), K.cf)
	KC.b("CampanaCuerda", V(0.15, 0.9, 0.15), 0, 6.4, 0, rgb(120, 90, 60), M.Fabric)
	local cam = KC.bola("Campana", 2.2, 0, 5, 0, rgb(150, 120, 70), M.Metal)
	cam.Size = V(2.2, 2.6, 2.2)
	local KM = marco(balancea(K.m, "MazoMece", (K.cf * CFrame.new(2.6, 6.6, 0)).Position, K.cf.LookVector, 0.12, 0.3), K.cf)
	KM.b("MazoCuerda", V(0.1, 1.4, 0.1), 2.6, 5.9, 0, rgb(120, 90, 60), M.Fabric)
	KM.b("Mazo", V(0.4, 0.4, 3), 2.6, 5, 0, rgb(120, 90, 60), M.Wood)
end
function CENTRO.totem(K)
	local caras = { rgb(150, 90, 60), rgb(120, 140, 80), rgb(170, 120, 60), rgb(110, 80, 60) }
	for i = 0, 3 do
		K.b("Totem", V(2.2, 2, 2.2), 0, 1 + i * 2, 0, caras[i + 1], M.Wood, true)
		for _, s in ipairs({ -1, 1 }) do
			K.b("Ojo", V(0.4, 0.4, 0.2), s * 0.5, 1.3 + i * 2, -1.15, rgb(230, 210, 160), M.SmoothPlastic)
		end
		K.b("Boca", V(1.2, 0.3, 0.2), 0, 0.6 + i * 2, -1.15, rgb(50, 36, 30), M.SmoothPlastic)
	end
	K.b("Alas", V(5, 0.4, 1), 0, 7.4, 0, rgb(200, 120, 50), M.Wood)
	for i = 0, 5 do
		local a = i / 6 * math.pi * 2
		local p = K.b("Antorcha", V(0.3, 3, 0.3), math.cos(a) * 6, 1.5, math.sin(a) * 6, rgb(110, 80, 52), M.Wood)
		if i % 2 == 0 then
			local f = K.b("Llama", V(0.5, 0.7, 0.5), math.cos(a) * 6, 3.3, math.sin(a) * 6, rgb(255, 160, 60), M.Neon)
			fuego(f, 1.5)
			luz(f, rgb(255, 160, 80), 12, 0.9)
		end
		local _ = p
	end
end
function CENTRO.abrevadero(K)
	local madera = rgb(104, 70, 46)
	K.b("Abrevadero", V(6, 1.4, 2), 0, 0.7, 0, madera, M.WoodPlanks, true)
	K.b("AguaAbrevadero", V(5.6, 0.2, 1.6), 0, 1.3, 0, rgb(80, 110, 120), M.Glass)
	-- la bomba de agua con su molino
	K.b("TorreMolino", V(0.5, 12, 0.5), 3.8, 6, 0, madera, M.Wood)
	-- las aspas de la bomba giran con el viento (23/11/2026)
	local rg = Instance.new("Model")
	rg.Name = "AspasBomba"
	rg:SetAttribute("Centro", (K.cf * CFrame.new(3.8, 12, -0.4)).Position)
	rg:SetAttribute("Eje", K.cf.LookVector)
	rg:SetAttribute("Vel", 1.1)
	pcall(function()
		game:GetService("CollectionService"):AddTag(rg, "RuedaGira")
	end)
	rg.Parent = K.m
	local KA = marco(rg, K.cf)
	for i = 0, 7 do
		KA.b("Aspa", V(0.2, 2.6, 0.9), 3.8, 12, -0.4, rgb(180, 170, 160), M.Metal, false, CFrame.Angles(0, 0, i * math.pi / 4) * CFrame.new(0, 1.4, 0))
	end
	K.b("Cola", V(0.2, 1.4, 2.6), 3.8, 12, 1.4, rgb(150, 60, 50), M.Metal)
	for _, s in ipairs({ -1, 1 }) do
		K.b("Barandilla", V(5, 0.3, 0.3), -1, 2.6, s * 4, madera, M.Wood)
		for _, x in ipairs({ -3, 1.2 }) do
			K.b("PosteBaranda", V(0.35, 2.8, 0.35), x, 1.4, s * 4, madera, M.Wood)
		end
	end
end
function CENTRO.fuente(K)
	for i = 0, 7 do
		local a = i / 8 * math.pi * 2
		K.b("Fuente", V(3.4, 1.2, 1), math.cos(a) * 4, 0.6, math.sin(a) * 4, rgb(206, 186, 150), M.Sandstone, true, CFrame.Angles(0, -a + math.pi / 2, 0))
	end
	K.cil("AguaFuente", 0.3, 7.6, 0, 0.9, 0, rgb(90, 150, 170), M.Glass)
	K.cil("Pila", 2.4, 1.4, 0, 1.2, 0, rgb(190, 170, 136), M.Sandstone)
	K.cil("Plato", 0.4, 3, 0, 2.5, 0, rgb(190, 170, 136), M.Sandstone)
	local chorro = K.b("Chorro", V(0.4, 1.2, 0.4), 0, 3.3, 0, rgb(170, 210, 230), M.Glass)
	chorro.Transparency = 0.3
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.Color = ColorSequence.new(rgb(200, 230, 240))
	e.Size = NumberSequence.new(0.3, 0)
	e.Lifetime = NumberRange.new(0.6, 1)
	e.Rate = 14
	e.Speed = NumberRange.new(3, 4)
	e.SpreadAngle = Vector2.new(25, 25)
	e.Acceleration = V(0, -12, 0)
	e.Parent = chorro
	-- palmeras en maceta
	for i = 0, 3 do
		local a = i / 4 * math.pi * 2 + math.pi / 4
		K.cil("Maceta", 1.2, 1.6, math.cos(a) * 8, 0.6, math.sin(a) * 8, rgb(170, 100, 70), M.Slate)
		K.b("PalmaTronco", V(0.4, 3, 0.4), math.cos(a) * 8, 2.6, math.sin(a) * 8, rgb(120, 90, 60), M.Wood)
		for j = 0, 3 do
			K.b("Palma", V(0.3, 0.2, 2.2), math.cos(a) * 8, 4.1, math.sin(a) * 8, rgb(90, 130, 70), M.Grass, false, CFrame.Angles(0, j * math.pi / 2, 0) * CFrame.new(0, 0, 1) * CFrame.Angles(-0.4, 0, 0))
		end
	end
end
function CENTRO.arbol(K)
	-- el árbol de las reuniones: un baobab ancho con bancos de troncos
	K.cil("Baobab", 7, 3.6, 0, 3.5, 0, rgb(150, 120, 96), M.Wood, true)
	for i = 0, 4 do
		local a = i / 5 * math.pi * 2
		K.b("Rama", V(0.8, 0.8, 4), math.cos(a) * 1.6, 7.6, math.sin(a) * 1.6, rgb(140, 110, 88), M.Wood, false, CFrame.Angles(0, -a + math.pi / 2, 0) * CFrame.Angles(0.5, 0, 0))
		K.b("Copa", V(4, 1.6, 4), math.cos(a) * 3.4, 9, math.sin(a) * 3.4, rgb(110, 130, 70), M.Grass)
	end
	K.b("CopaCentro", V(5, 1.8, 5), 0, 9.6, 0, rgb(100, 124, 66), M.Grass)
	for i = 0, 2 do
		local a = i / 3 * math.pi * 2 + 0.5
		K.cil("Tambor", 1.6, 1.4, math.cos(a) * 5.5, 0.8, math.sin(a) * 5.5, rgb(140, 90, 60), M.Wood)
		K.cil("Parche", 0.1, 1.45, math.cos(a) * 5.5, 1.62, math.sin(a) * 5.5, rgb(220, 200, 160), M.Fabric)
	end
end
function CENTRO.hielo(K)
	K.b("PedestalHielo", V(4, 1, 4), 0, 0.5, 0, rgb(200, 220, 235), M.Ice, true)
	-- un oso de hielo sentado, de bloques
	local hielo = rgb(190, 220, 240)
	local function h(nombre, s, x, y, z)
		local p = K.b(nombre, s, x, y, z, hielo, M.Ice)
		p.Transparency = 0.15
		return p
	end
	h("OsoCuerpo", V(2.6, 3, 2.2), 0, 2.5, 0)
	h("OsoCabeza", V(1.8, 1.6, 1.6), 0, 4.8, -0.3)
	h("OsoHocico", V(0.8, 0.6, 0.7), 0, 4.6, -1.3)
	for _, s in ipairs({ -1, 1 }) do
		h("OsoOreja", V(0.5, 0.5, 0.3), s * 0.7, 5.7, -0.2)
		h("OsoPata", V(0.8, 1.4, 0.8), s * 1, 1.7, -1.2)
	end
	local brillo = K.b("Brillo", V(0.5, 0.5, 0.5), 0, 1.2, 0, rgb(200, 230, 255), M.Neon)
	luz(brillo, rgb(180, 220, 255), 14, 0.9)
	-- y una hoguera al lado para calentarse
	local brasa = K.b("Brasas", V(1.2, 0.3, 1.2), 5, 0.4, 2, rgb(255, 130, 50), M.Neon)
	fuego(brasa, 3)
	luz(brasa, rgb(255, 160, 80), 18, 1.2)
	for i = 0, 3 do
		K.b("Tronco", V(0.4, 0.4, 2.4), 5, 0.4, 2, rgb(100, 70, 46), M.Wood, false, CFrame.Angles(0.4, i * math.pi / 4, 0))
	end
end

----------------------------------------------------------------------
-- LA MINA (o cueva): un cerro de bloques con la boca entibada, escalera
-- que baja a una sala bajo tierra (el terreno se vacía) y lo de dentro.
-- `cf`: en el suelo, en la boca; -z hacia la plaza (la boca mira allí).
----------------------------------------------------------------------
local SALA = {}
local function sala(parent, cfSala, mina, rng)
	local K = marco(parent, cfSala)
	local f = SALA[mina.sala]
	if f then
		f(K, mina, rng)
	end
end
-- vetas brillantes en las paredes
local function vetas(K, color, mat, n, rng, ancho, fondo)
	for _ = 1, n do
		local lado = rng:NextInteger(0, 2)
		local x, z
		if lado == 0 then
			x, z = rng:NextNumber(-ancho / 2 + 2, ancho / 2 - 2), fondo / 2 - 0.4
		elseif lado == 1 then
			x, z = -ancho / 2 + 0.4, rng:NextNumber(-fondo / 2 + 3, fondo / 2 - 2)
		else
			x, z = ancho / 2 - 0.4, rng:NextNumber(-fondo / 2 + 3, fondo / 2 - 2)
		end
		local p = K.b("Veta", V(rng:NextNumber(0.6, 1.2), rng:NextNumber(0.6, 1.2), rng:NextNumber(0.6, 1.2)), x, rng:NextNumber(1.5, 6), z, color, mat, false, CFrame.Angles(rng:NextNumber(0, 6), rng:NextNumber(0, 6), 0))
		p.CastShadow = false
	end
end
local function farolMina(K, x, y, z)
	K.b("FarolMinaGancho", V(0.15, 0.8, 0.15), x, y + 0.6, z, rgb(60, 56, 56), M.Metal)
	local f = K.b("FarolMina", V(0.6, 0.8, 0.6), x, y, z, rgb(255, 200, 120), M.Neon)
	f.CastShadow = false
	luz(f, rgb(255, 190, 120), 16, 1.1)
end
local function vagoneta(K, x, z, carga, giro)
	local hierro = rgb(70, 66, 66)
	local r = CFrame.Angles(0, giro or 0, 0)
	K.b("Vagoneta", V(2.4, 1.4, 3.2), x, 1.3, z, rgb(110, 80, 56), M.WoodPlanks, true, r)
	K.b("VagonetaBorde", V(2.6, 0.25, 3.4), x, 2.05, z, hierro, M.Metal, false, r)
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			local w = K.rueda("RuedaVagoneta", 0.25, 0.8, x, 0.45, z, hierro, M.Metal, r * CFrame.new(sx * 1.1, 0, sz * 1))
			local _ = w
		end
	end
	if carga then
		for i = 0, 4 do
			K.b("CargaVagoneta", V(0.8, 0.7, 0.8), x, 2.2 + (i % 2) * 0.25, z, carga, M.Slate, false, r * CFrame.new(-0.5 + (i % 2), 0, -1 + i * 0.5) * CFrame.Angles(i, i * 0.7, 0))
		end
	end
end
local function rieles(K, z0, z1, y, x)
	local madera, hierro = rgb(96, 70, 50), rgb(84, 80, 80)
	local len = math.abs(z1 - z0)
	local mid = (z0 + z1) / 2
	for _, s in ipairs({ -0.7, 0.7 }) do
		K.b("Riel", V(0.2, 0.2, len), (x or 0) + s, y + 0.3, mid, hierro, M.Metal)
	end
	for i = 0, math.floor(len / 1.6) do
		K.b("Traviesa", V(2.2, 0.2, 0.5), x or 0, y + 0.1, math.min(z0, z1) + i * 1.6, madera, M.Wood)
	end
end
function SALA.bodega(K, mina, rng)
	-- toneles grandes tumbados, quesos y tarros
	for i = 0, 3 do
		local x = -9 + i * 6
		K.rueda("Tonel", 3.4, 3.2, x, 2.2, 8, rgb(120, 82, 52), M.WoodPlanks, CFrame.Angles(0, math.rad(90), 0))
		K.b("Calzo", V(2.6, 0.6, 1), x, 0.3, 8, rgb(90, 62, 40), M.Wood)
	end
	for i = 0, 2 do
		K.b("Estante", V(0.6, 0.25, 7), -11.4, 1.5 + i * 1.6, 0, rgb(110, 76, 50), M.WoodPlanks)
		for j = 0, 3 do
			K.cil("Queso", 0.7, 1.3, -11.3, 2 + i * 1.6, -2.5 + j * 1.6, rgb(230, 190, 90), M.SmoothPlastic)
		end
		K.b("Estante", V(0.6, 0.25, 7), 11.4, 1.5 + i * 1.6, 0, rgb(110, 76, 50), M.WoodPlanks)
		for j = 0, 4 do
			K.cil("Tarro", 0.8, 0.6, 11.3, 2 + i * 1.6, -3 + j * 1.4, j % 2 == 0 and rgb(200, 90, 60) or rgb(150, 70, 100), M.Glass)
		end
	end
	K.b("Saco", V(1.4, 1.6, 1), -6, 0.8, -4, rgb(190, 170, 130), M.Fabric)
	K.b("Saco", V(1.4, 1.6, 1), -4.6, 0.8, -4.3, rgb(180, 160, 120), M.Fabric)
	local _ = mina
	local _2 = rng
end
function SALA.carbon(K, mina, rng)
	vetas(K, rgb(40, 40, 44), M.Slate, 14, rng, 24, 20)
	vetas(K, rgb(200, 130, 80), M.Metal, 6, rng, 24, 20)
	rieles(K, -9, 8, 0, 0)
	vagoneta(K, 0, 3, rgb(40, 40, 44))
	for _, x in ipairs({ -6, 6 }) do
		for _, z in ipairs({ -4, 4 }) do
			K.b("Puntal", V(0.7, 8.5, 0.7), x, 4.25, z, mina.madera, M.Wood)
		end
		K.b("Viga", V(0.7, 0.7, 10), x, 8.2, 0, mina.madera, M.Wood)
	end
	K.b("Pico", V(0.2, 0.2, 2.6), 8, 1.4, 7, rgb(110, 80, 52), M.Wood, false, CFrame.Angles(0.8, 0.4, 0))
end
function SALA.jade(K, mina, rng)
	-- cristales de jade que salen del suelo y una pequeña capilla
	for _ = 1, 16 do
		local x, z = rng:NextNumber(-10, 10), rng:NextNumber(-7, 8)
		if math.abs(x) > 3 or z > 4 then
			local h = rng:NextNumber(1.5, 4)
			local c = K.b("Jade", V(0.8, h, 0.8), x, h / 2, z, rgb(110, 190, 140), M.Glass, false, CFrame.Angles(rng:NextNumber(-0.4, 0.4), rng:NextNumber(0, 3), rng:NextNumber(-0.4, 0.4)))
			c.Transparency = 0.2
			c.CastShadow = false
		end
	end
	local g = K.b("JadeLuz", V(0.6, 0.6, 0.6), 0, 6, 4, rgb(150, 230, 180), M.Neon)
	luz(g, rgb(140, 230, 170), 24, 1.2)
	K.b("Altar", V(4, 1.2, 2), 0, 0.6, 7, rgb(150, 146, 136), M.Slate, true)
	local buda = K.b("Figura", V(1.6, 2.2, 1.2), 0, 2.3, 7, rgb(120, 180, 140), M.Glass)
	buda.Transparency = 0.1
	K.b("Cabeza", V(1, 1, 1), 0, 3.9, 7, rgb(120, 180, 140), M.Glass)
	local _ = mina
end
function SALA.cenote(K, mina, rng)
	-- un pozo de agua clara con raíces que bajan del techo
	K.cil("AguaCenote", 0.6, 12, 0, 0.3, 3, rgb(60, 140, 150), M.Glass).Transparency = 0.25
	for i = 0, 9 do
		local a = i / 10 * math.pi * 2
		K.b("OrillaCenote", V(2.4, 0.8, 1.4), math.cos(a) * 6.4, 0.4, 3 + math.sin(a) * 6.4, rgb(150, 146, 120), M.Limestone, true, CFrame.Angles(0, -a + math.pi / 2, 0))
	end
	for _ = 1, 10 do
		local x, z = rng:NextNumber(-10, 10), rng:NextNumber(-6, 9)
		local h = rng:NextNumber(2, 5)
		K.b("Raiz", V(0.35, h, 0.35), x, 9 - h / 2, z, rgb(96, 74, 52), M.Wood, false, CFrame.Angles(rng:NextNumber(-0.2, 0.2), 0, rng:NextNumber(-0.2, 0.2)))
	end
	local rayo = K.b("RayoLuz", V(3, 9, 3), 0, 4.5, 3, rgb(240, 240, 200), M.Neon)
	rayo.Transparency = 0.88
	rayo.CastShadow = false
	luz(rayo, rgb(200, 240, 220), 20, 1)
	local _ = mina
end
function SALA.oro(K, mina, rng)
	vetas(K, rgb(230, 190, 70), M.Neon, 12, rng, 24, 20)
	rieles(K, -9, 8, 0, 0)
	vagoneta(K, 0, 2, rgb(220, 180, 70))
	for _, x in ipairs({ -6, 6 }) do
		for _, z in ipairs({ -4, 4 }) do
			K.b("Puntal", V(0.7, 8.5, 0.7), x, 4.25, z, mina.madera, M.Wood)
		end
		K.b("Viga", V(0.7, 0.7, 10), x, 8.2, 0, mina.madera, M.Wood)
	end
	K.b("Tamiz", V(2.4, 0.3, 2.4), -8, 1.2, 6, rgb(110, 80, 52), M.WoodPlanks)
	K.cil("Batea", 0.3, 1.6, 8, 0.6, 6, rgb(90, 84, 80), M.Metal)
	for i = 0, 2 do
		K.b("SacoOro", V(1, 1.2, 1), 9 - i * 1.2, 0.6, -6, rgb(150, 120, 80), M.Fabric)
	end
end
function SALA.tumba(K, mina, rng)
	-- el sarcófago en su tarima, columnas, vasijas y antorchas
	K.b("Tarima", V(6, 1, 4), 0, 0.5, 6, rgb(186, 160, 118), M.Sandstone, true)
	K.b("Sarcofago", V(2.4, 1.6, 5), 0, 1.8, 6, rgb(210, 170, 80), M.Metal, false, CFrame.Angles(0, math.rad(90), 0))
	K.b("Mascara", V(1.2, 1.2, 0.3), -2.4, 2.4, 6, rgb(230, 190, 90), M.Metal, false, CFrame.Angles(0, math.rad(90), 0))
	for _, x in ipairs({ -8, 8 }) do
		for _, z in ipairs({ -5, 3 }) do
			K.b("Columna", V(1.4, 9, 1.4), x, 4.5, z, rgb(196, 168, 122), M.Sandstone, true)
			K.b("Capitel", V(2, 0.6, 2), x, 8.7, z, rgb(170, 140, 96), M.Sandstone)
		end
	end
	for i = 0, 5 do
		local x = -10 + i * 4
		local t = K.bola("Vasija", 1.2, x, 0.6, -8, rgb(170, 100, 70), M.Slate)
		t.Size = V(1.2, 1.5, 1.2)
	end
	for _, x in ipairs({ -4, 4 }) do
		local f = K.b("Antorcha", V(0.4, 0.7, 0.4), x, 4, 9.4, rgb(255, 160, 60), M.Neon)
		fuego(f, 1.5)
		luz(f, rgb(255, 170, 90), 16, 1.1)
	end
	-- jeroglíficos en la pared del fondo
	for i = 0, 7 do
		K.b("Jeroglifico", V(0.6, 0.9, 0.1), -7 + i * 2, 5 + (i % 2) * 1.2, 9.85, rgb(120, 90, 60), M.Sandstone)
	end
	local _ = mina
	local _2 = rng
end
function SALA.pinturas(K, mina, rng)
	-- manos y animales pintados en las paredes, una fogata y pieles
	local pinturas = { rgb(170, 70, 50), rgb(60, 50, 44), rgb(220, 200, 160) }
	for i = 0, 13 do
		local lado = i % 3
		local x, z, rot
		if lado == 0 then
			x, z, rot = -10 + (i / 13) * 20, 9.8, CFrame.identity
		elseif lado == 1 then
			x, z, rot = -11.8, -5 + (i / 13) * 14, CFrame.Angles(0, math.rad(90), 0)
		else
			x, z, rot = 11.8, -5 + (i / 13) * 14, CFrame.Angles(0, math.rad(90), 0)
		end
		local p = K.b("Pintura", V(rng:NextNumber(0.6, 1.6), rng:NextNumber(0.4, 0.9), 0.08), x, rng:NextNumber(2.5, 6), z, pinturas[(i % 3) + 1], M.SmoothPlastic, false, rot)
		p.CastShadow = false
	end
	local brasa = K.b("Brasas", V(1.2, 0.3, 1.2), 0, 0.4, 2, rgb(255, 130, 50), M.Neon)
	fuego(brasa, 3)
	luz(brasa, rgb(255, 160, 80), 20, 1.3)
	for i = 0, 2 do
		K.b("Piel", V(2.4, 0.1, 1.6), -6 + i * 5, 0.1, -3, rgb(170, 130, 90):Lerp(rgb(0, 0, 0), i * 0.1), M.Fabric, false, CFrame.Angles(0, i, 0))
	end
	local _ = mina
end
function SALA.hielo(K, mina, rng)
	for _ = 1, 18 do
		local x, z = rng:NextNumber(-10.5, 10.5), rng:NextNumber(-6, 9)
		if math.abs(x) > 2.5 then
			local h = rng:NextNumber(1.5, 5)
			local c = K.b("CristalHielo", V(0.9, h, 0.9), x, h / 2, z, rgb(170, 220, 250), M.Glass, false, CFrame.Angles(rng:NextNumber(-0.5, 0.5), rng:NextNumber(0, 3), rng:NextNumber(-0.5, 0.5)))
			c.Transparency = 0.25
			c.CastShadow = false
		end
	end
	rieles(K, -9, 8, 0, 0)
	vagoneta(K, 0, 2, rgb(170, 220, 250))
	local g = K.b("HieloLuz", V(0.6, 0.6, 0.6), 0, 7, 5, rgb(180, 230, 255), M.Neon)
	luz(g, rgb(170, 220, 255), 26, 1.2)
	local _ = mina
end

local function mina(parent, cfBoca, est, rng, H, taken)
	local m = Instance.new("Model")
	m.Name = est.nombre
	m.Parent = parent
	local K = marco(m, cfBoca)
	local BY = cfBoca.Position.Y
	-- la sala: 24 de ancho, 20 de fondo, 9 de alto, con el suelo a 16 bajo
	-- tierra (a 13 la capa de tierra de encima era tan fina que el terreno no
	-- la dibujaba y la sala se veía abierta al cielo)
	local HONDO, ALTO, ANCHO, FONDO, Z0 = 16, 10, 24, 20, 18
	local cfSala = cfBoca * CFrame.new(0, -HONDO, Z0 + FONDO / 2)
	if H.tfill then
		-- primero una cáscara de roca (las paredes de la cueva) y luego el aire
		H.tfill("FillBlock", cfSala * CFrame.new(0, ALTO / 2, 0), V(ANCHO + 6, ALTO + 6, FONDO + 6), est.roca)
		H.tfill("FillBlock", cfSala * CFrame.new(0, ALTO / 2, 0), V(ANCHO, ALTO, FONDO), M.Air)
		-- el pasillo de la escalera, inclinado
		local largo = Z0 + 2
		local caida = HONDO
		local ang = math.atan(caida / largo)
		local mid = cfBoca * CFrame.new(0, -caida / 2 + 3.5, largo / 2 - 1)
		-- (sin cáscara: la del pasillo dejaba un labio de roca a la entrada
		-- que no dejaba bajar; las paredes son la tierra de la zona)
		-- (en rodajas rectas, una por tramo: el terreno no vacía bien un bloque
		-- inclinado y dejaba un escalón de tierra a media escalera)
		local _ = mid
		local _2 = ang
		for z = -1, Z0 + 2, 2 do
			local yEsc = -math.clamp((z - 1) * HONDO / (Z0 - 1), 0, HONDO)
			H.tfill("FillBlock", cfBoca * CFrame.new(0, yEsc + 5.5, z), V(7, 13, 2.6), M.Air)
		end
		-- delante de la boca, nada de roca por encima del suelo (la cáscara
		-- del pasillo asomaba) y el suelo, a ras
		H.tfill("FillBlock", cfBoca * CFrame.new(0, 5, -3), V(7, 9.4, 8), M.Air)
	end
	K.b("Rellano", V(6.4, 0.6, 4.4), 0, -0.3, -1.2, est.madera:Lerp(rgb(255, 255, 255), 0.06), M.WoodPlanks, true)
	-- la escalera de tablones (12 peldaños)
	local n = 12
	for i = 0, n - 1 do
		local z = 1 + i * (Z0 - 1) / n
		local y = -(i + 1) * HONDO / n
		K.b("Peldano", V(6, 0.6, (Z0 - 1) / n + 0.2), 0, y + 0.3, z, est.madera:Lerp(rgb(255, 255, 255), 0.06), M.WoodPlanks, true)
		if i % 3 == 1 then
			-- marcos de entibado a lo largo del pasillo
			for _, sx in ipairs({ -1, 1 }) do
				K.b("Entibo", V(0.6, 9.4, 0.6), sx * 3, y + 4.7, z, est.madera, M.Wood)
			end
			K.b("EntiboTecho", V(6.8, 0.6, 0.7), 0, y + 9.4, z, est.madera, M.Wood)
			farolMina(K, 2.4, y + 8.2, z)
		end
	end
	-- el suelo de la sala y su entibado
	local KS = marco(m, cfSala)
	KS.b("SueloSala", V(ANCHO, 0.6, FONDO), 0, -0.3, 0, est.rocaParte:Lerp(rgb(0, 0, 0), 0.25), est.rocaMat, true)
	-- el techo de roca (por si el terreno deja algún hueco) y el del pasillo
	KS.b("TechoSala", V(ANCHO + 4, 1.6, FONDO + 4), 0, ALTO + 0.8, 0, est.rocaParte:Lerp(rgb(0, 0, 0), 0.3), est.rocaMat, true)
	do
		local largo = Z0 - 3
		local ang = math.atan(HONDO / Z0)
		local zc = 3 + largo / 2
		local yc = -zc * HONDO / Z0 + 10.6
		K.b("TechoPasillo", V(8, 1.2, largo / math.cos(ang) + 1), 0, yc, zc, est.rocaParte:Lerp(rgb(0, 0, 0), 0.3), est.rocaMat, true, CFrame.Angles(ang, 0, 0))
	end
	for _, x in ipairs({ -ANCHO / 2 + 2, ANCHO / 2 - 2 }) do
		for _, z in ipairs({ -FONDO / 2 + 2, FONDO / 2 - 2 }) do
			farolMina(KS, x, 6.5, z)
		end
	end
	sala(m, cfSala, est, rng)
	-- LA BOCA: dos postes, el dintel y el letrero
	for _, sx in ipairs({ -1, 1 }) do
		K.b("PosteBoca", V(1, 8, 1), sx * 3.6, 4, 0, est.madera, M.Wood, true)
		K.b("Tornapunta", V(0.6, 0.6, 3), sx * 3.6, 6.5, -0.8, est.madera, M.Wood, false, CFrame.Angles(0.6, 0, 0))
	end
	K.b("DintelBoca", V(9, 1, 1.2), 0, 8.4, 0, est.madera, M.Wood, true)
	letrero(K, est.letrero, 0, 10, -0.4, math.max(6, #est.letrero * 0.75 + 1.5), est.madera)
	farolMina(K, 2.8, 6.6, -0.9)
	farolMina(K, -2.8, 6.6, -0.9)
	-- EL CERRO: bloques de roca escalonados alrededor y encima del pasillo
	-- (nunca dentro del hueco de la escalera: x entre -4 y 4, de 0 a 14)
	local cerroC, cerroM = est.cerro, est.cerroMat
	local function roca(x, y, z, sx, sy, sz, c, mat, giro)
		local p = K.b("Cerro", V(sx, sy, sz), x, y, z, c, mat, true, CFrame.Angles(0, giro or 0, 0))
		return p
	end
	for _, sx in ipairs({ -1, 1 }) do
		-- los costados de la boca
		roca(sx * 7.5, 4, 3, 7, 8, 8, est.rocaParte, est.rocaMat, sx * 0.1)
		roca(sx * 13, 3, 9, 9, 6, 14, est.rocaParte:Lerp(rgb(0, 0, 0), 0.06), est.rocaMat, sx * 0.2)
		roca(sx * 10, 3.5, 22, 12, 7, 14, est.rocaParte, est.rocaMat, -sx * 0.15)
		roca(sx * 7, 9, 10, 8, 4, 12, cerroC, cerroM, sx * 0.1)
		roca(sx * 12, 7.5, 18, 8, 3, 12, cerroC, cerroM, 0)
	end
	-- encima del pasillo (alto: por encima de la cabeza) y detrás
	roca(0, 11, 6, 10, 4, 10, est.rocaParte, est.rocaMat, 0)
	roca(0, 6, 22, 14, 12, 16, est.rocaParte:Lerp(rgb(0, 0, 0), 0.04), est.rocaMat, 0.05)
	roca(0, 13, 18, 12, 4, 14, cerroC, cerroM, 0)
	roca(0, 16, 22, 8, 3, 8, cerroC:Lerp(rgb(255, 255, 255), 0.05), cerroM, 0.3)
	roca(0, 4, 32, 20, 8, 10, est.rocaParte, est.rocaMat, 0)
	roca(0, 9, 30, 14, 3, 8, cerroC, cerroM, 0)
	-- los raíles que salen de la boca hasta la plaza y una vagoneta fuera
	rieles(K, -14, 0, 0, 0)
	vagoneta(K, 0, -8, est.sala == "oro" and rgb(220, 180, 70) or (est.sala == "hielo" and rgb(170, 220, 250) or rgb(60, 58, 56)), 0)
	table.insert(taken, { cfBoca.Position + cfBoca.LookVector * -18, 22 })
	return m
end

----------------------------------------------------------------------
-- EL CAMINO: de la plaza a los senderos de antes, por una rejilla de 4
-- studs que no pisa lagunas ni sitios (búsqueda en anchura).
----------------------------------------------------------------------
local function caminoA(b, desde, segs, circulos, Lobby, H)
	if #segs == 0 then
		return nil
	end
	local O = Lobby.ORIGIN
	local CEL = 4
	local function bloque(p)
		local d = H.flatV(p - O)
		local r = d.Magnitude
		if r < Lobby.FENCE_R + 14 or r > Lobby.BIOME_RING.outer - 20 then
			return true
		end
		local off = (math.deg(math.atan2(d.Z, d.X)) - b.angle + 540) % 360 - 180
		if math.abs(off) > 19 then
			return true
		end
		for _, c in ipairs(circulos) do
			if H.flatV(p - c[1]).Magnitude < c[2] + 7 then
				return true
			end
		end
		-- (lejos de los sitios: sus vallas y corrales van más allá de lo que apartan)
		for nombreLm, lm in pairs(Lobby.LANDMARKS) do
			if lm[1] == b.id and (lm[4] or 0) > 0 then
				if H.flatV(p - Lobby.landmark(nombreLm)).Magnitude < lm[4] + 10 then
					return true
				end
			end
		end
		return false
	end
	local function cercaDeSenda(p)
		for _, s in ipairs(segs) do
			local a, c = s[1], s[2]
			local ab = H.flatV(c - a)
			local t = math.clamp(H.flatV(p - a):Dot(ab) / math.max(ab:Dot(ab), 1e-6), 0, 1)
			if H.flatV(p - (a + ab * t)).Magnitude < 3.5 then
				return true
			end
		end
		return false
	end
	-- BFS en celdas relativas a `desde`
	local function clave(i, j)
		return i * 4096 + j
	end
	local cola, ini, vistos = { { 0, 0 } }, 1, { [clave(0, 0)] = false }
	local fin = nil
	local pasos = 0
	while ini <= #cola and pasos < 30000 do
		local c = cola[ini]
		ini += 1
		pasos += 1
		local p = desde + V(c[1] * CEL, 0, c[2] * CEL)
		if cercaDeSenda(p) and (c[1] ~= 0 or c[2] ~= 0) then
			fin = c
			break
		end
		for _, dd in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { 1, 1 }, { -1, -1 }, { 1, -1 }, { -1, 1 } }) do
			local i, j = c[1] + dd[1], c[2] + dd[2]
			local k = clave(i, j)
			if vistos[k] == nil then
				local q = desde + V(i * CEL, 0, j * CEL)
				if not bloque(q) then
					vistos[k] = c
					table.insert(cola, { i, j })
				else
					vistos[k] = true -- bloqueado
				end
			end
		end
	end
	if not fin then
		return nil
	end
	-- deshacer el camino
	local celdas = {}
	local c = fin
	while c do
		table.insert(celdas, 1, desde + V(c[1] * CEL, 0, c[2] * CEL))
		local prev = vistos[clave(c[1], c[2])]
		if prev == false or prev == true or prev == nil then
			break
		end
		c = prev
	end
	-- simplificar: quedarse con los puntos donde cambia de dirección
	local puntos = { celdas[1] }
	for i = 2, #celdas - 1 do
		local a, p, q = puntos[#puntos], celdas[i], celdas[i + 1]
		local d1, d2 = H.flatV(p - a).Unit, H.flatV(q - p).Unit
		if d1:Dot(d2) < 0.995 then
			table.insert(puntos, p)
		end
	end
	table.insert(puntos, celdas[#celdas])
	return puntos
end

local function pintarCamino(group, b, puntos, ancho, mat, H, taken, Lobby)
	local BY = Lobby.BIOME_Y
	local desdeFarol, lado = 18, 1
	for i, p in ipairs(puntos) do
		if H.tfill then
			H.tfill("FillCylinder", CFrame.new(p.X, BY + 0.2 - 4, p.Z), 8, ancho / 2, mat)
		end
		local q = puntos[i + 1]
		if q then
			local len = H.flatV(q - p).Magnitude
			local mid = (p + q) / 2
			if H.tfill then
				H.tfill("FillBlock", CFrame.lookAt(V(mid.X, BY + 0.2 - 4, mid.Z), V(q.X, BY + 0.2 - 4, q.Z)), V(ancho, 8, len), mat)
			end
			for k = 0, math.max(1, math.floor(len / 6)) do
				table.insert(taken, { p:Lerp(q, k / math.max(1, math.floor(len / 6))), ancho / 2 + 2 })
			end
			local dir = H.flatV(q - p).Unit
			local side = V(-dir.Z, 0, dir.X)
			local t = 0
			while H.pathLamp do
				local need = 28 - desdeFarol
				if t + need > len then
					desdeFarol += len - t
					break
				end
				t += need
				desdeFarol = 0
				local at = p + dir * t + side * lado * (ancho / 2 + 1.6)
				H.pathLamp(group, V(at.X, BY, at.Z), math.atan2(-side.X * lado, -side.Z * lado), H.LAMP_STYLE and H.LAMP_STYLE[b.id])
				table.insert(taken, { at, 2 })
				lado = -lado
			end
		end
	end
end

----------------------------------------------------------------------
-- UN CAMPO de las afueras: tierra labrada, caballones con lo que crece
-- (cada zona lo suyo) y una valla con la entrada hacia la plaza.
----------------------------------------------------------------------
local CULTIVO = {
	granja = { { "Col", rgb(110, 150, 80), "bola", 1.3 }, { "Calabaza", rgb(214, 128, 50), "calabaza", 1.5 } },
	otono = { { "Calabaza", rgb(206, 116, 44), "calabaza", 1.7 }, { "Calabaza", rgb(222, 150, 60), "calabaza", 1.3 } },
	bambu = { { "Te", rgb(64, 104, 62), "mata", 1.5 } },
	selva = { { "Pina", rgb(214, 170, 60), "pina", 1.2 } },
	oeste = { { "Maiz", rgb(170, 170, 80), "tallo", 3.2 } },
	desierto = { { "Melon", rgb(120, 150, 80), "bola", 1.4 } },
	sabana = { { "Mijo", rgb(200, 168, 100), "tallo", 2.4 } },
	invierno = { { "ColInvierno", rgb(170, 196, 170), "bola", 1.2 } },
}
local function campo(parent, cf, est, b, H, rng, j)
	local m = Instance.new("Model")
	m.Name = "Campo" .. j
	m.Parent = parent
	local K = marco(m, cf)
	local W, D = 24, 16
	local tierra = b.id == "invierno" and rgb(120, 110, 104) or (b.id == "desierto" and rgb(170, 130, 90) or rgb(104, 78, 56))
	if H.tfill then
		H.tfill("FillBlock", cf * CFrame.new(0, 0.2 - 4, 0), V(W + 2, 8, D + 2), b.id == "desierto" and M.Ground or M.Mud)
	end
	local cultivos = CULTIVO[b.id] or CULTIVO.granja
	local filas = 5
	for f = 0, filas - 1 do
		local z = -D / 2 + 2 + f * (D - 4) / (filas - 1)
		K.b("Caballon", V(W - 2, 0.5, 1.4), 0, 0.25, z, tierra, M.Ground)
		local cu = cultivos[(f % #cultivos) + 1]
		for k = 0, 5 do
			local x = -W / 2 + 3 + k * (W - 6) / 5 + rng:NextNumber(-0.4, 0.4)
			local s = cu[4] * rng:NextNumber(0.85, 1.1)
			if cu[3] == "bola" then
				K.bola(cu[1], s, x, 0.5 + s * 0.35, z, cu[2], M.Grass)
			elseif cu[3] == "calabaza" then
				local c = K.bola(cu[1], s, x, 0.5 + s * 0.3, z, cu[2], M.SmoothPlastic)
				c.Size = V(s * 1.15, s * 0.8, s)
				K.b("Rabito", V(0.15, 0.4, 0.15), x, 0.5 + s * 0.75, z, rgb(90, 110, 60), M.Wood)
			elseif cu[3] == "mata" then
				K.b(cu[1], V(s, s * 0.8, s), x, 0.5 + s * 0.4, z, cu[2], M.Grass, false, CFrame.Angles(0, rng:NextNumber(0, 1.5), 0))
			elseif cu[3] == "pina" then
				K.b(cu[1], V(0.8, s, 0.8), x, 0.5 + s / 2, z, cu[2], M.SmoothPlastic)
				K.b("PinaHojas", V(1.4, 0.8, 0.3), x, 0.5 + s + 0.3, z, rgb(80, 130, 70), M.Grass, false, CFrame.Angles(0, rng:NextNumber(0, 3), 0))
			else
				K.b(cu[1], V(0.35, s, 0.35), x, 0.5 + s / 2, z, cu[2], M.Grass, false, CFrame.Angles(rng:NextNumber(-0.08, 0.08), 0, rng:NextNumber(-0.08, 0.08)))
				K.b(cu[1] .. "Hoja", V(1.2, 0.15, 0.4), x, 0.5 + s * 0.6, z, cu[2]:Lerp(rgb(60, 90, 50), 0.4), M.Grass, false, CFrame.Angles(0, rng:NextNumber(0, 3), 0.3))
			end
		end
	end
	-- la valla, con la entrada del lado de la plaza (-z)
	local madera = est.mina.madera:Lerp(rgb(255, 255, 255), 0.1)
	local function tramo(a, c)
		local len = (c - a).Magnitude
		local mid = (a + c) / 2
		for _, y in ipairs({ 0.9, 1.7 }) do
			pieza(m, "Valla", V(0.25, 0.25, len), cf * CFrame.lookAt(mid + V(0, y, 0), c + V(0, y, 0)), madera, M.Wood)
		end
		local n = math.max(1, math.floor(len / 6))
		for k = 0, n do
			local p = a:Lerp(c, k / n)
			pieza(m, "PosteValla", V(0.4, 2.2, 0.4), cf * CFrame.new(p + V(0, 1.1, 0)), madera, M.Wood, true)
		end
	end
	local hx, hz = W / 2 + 1, D / 2 + 1
	tramo(V(-hx, 0, hz), V(hx, 0, hz))
	tramo(V(-hx, 0, -hz), V(-hx, 0, hz))
	tramo(V(hx, 0, -hz), V(hx, 0, hz))
	tramo(V(-hx, 0, -hz), V(-2.5, 0, -hz))
	tramo(V(2.5, 0, -hz), V(hx, 0, -hz))
	return m
end

----------------------------------------------------------------------
-- (22/11/2026) EL REMATE DEL PUEBLO: lo que hay al fondo de la calle
-- mayor, distinto en cada zona (el dueño: "la cueva era un ejemplo para
-- variar: en el oeste, que son vaqueros y mineros, tiene sentido una mina;
-- los demás, sus cosas características"). Solo el OESTE tiene la mina con
-- sala bajo tierra; las demás zonas, lo suyo. `cf` en el suelo, -z hacia
-- la plaza. Cada uno apunta sus sitios (para las actividades de los noobs).
----------------------------------------------------------------------
local REMATE = {}
local function anillo(K, nombre, y, diam, alto, color, mat)
	return K.cil(nombre, alto, diam, 0, y, 0, color, mat)
end
-- LA GRANJA: dos silos de chapa con tejado de cono, la nave del grano y
-- los sacos listos para el mercado
function REMATE.granja(g, cf, est, rng, H, taken, sitio)
	local m = Instance.new("Model")
	m.Name = "Silos"
	m.Parent = g
	for _, sx in ipairs({ -1, 1 }) do
		local K = marco(m, cf * CFrame.new(sx * 6, 0, 8))
		local chapa = sx == 1 and rgb(176, 178, 180) or rgb(160, 92, 76)
		K.cil("Silo", 18, 7, 0, 9, 0, chapa, sx == 1 and M.DiamondPlate or M.CorrodedMetal, true)
		for k = 1, 4 do
			K.cil("Aro", 0.3, 7.15, 0, k * 3.8, 0, rgb(90, 88, 88), M.Metal)
		end
		for k = 0, 3 do
			K.cil("Cono", 1, 7.6 - k * 2, 0, 18.5 + k * 0.95, 0, rgb(120, 116, 112), M.Metal)
		end
		K.b("Remate", V(0.4, 1.2, 0.4), 0, 22.6, 0, rgb(170, 140, 80), M.Metal)
		-- la escalera de mano por fuera
		for _, x in ipairs({ -0.5, 0.5 }) do
			K.b("Larguero", V(0.15, 17, 0.15), x, 8.5, -3.6, rgb(80, 78, 78), M.Metal)
		end
		for k = 0, 10 do
			K.b("Peldano", V(1.1, 0.12, 0.12), 0, 1 + k * 1.55, -3.6, rgb(80, 78, 78), M.Metal)
		end
	end
	-- la nave del grano entre los silos, con su tolva
	local K = marco(m, cf)
	K.b("Nave", V(6, 6, 8), 0, 3, 10, rgb(150, 70, 58), M.WoodPlanks, true)
	for _, z in ipairs({ -1, 1 }) do
		K.b("NaveTejado", V(7, 0.4, 5), 0, 7.2, 10 + z * 2.1, rgb(88, 84, 86), M.Slate, false, CFrame.Angles(z * 0.45, 0, 0))
	end
	K.b("Portalon", V(3.4, 4.4, 0.2), 0, 2.2, 5.9, rgb(84, 58, 40), M.WoodPlanks)
	K.cuna("Tolva", V(3, 2.4, 2.4), 0, 9, 6, rgb(130, 126, 120), M.Metal, CFrame.Angles(math.rad(180), 0, 0))
	K.b("Tubo", V(0.8, 0.8, 6), 0, 11, 8.5, rgb(130, 126, 120), M.Metal, false, CFrame.Angles(-0.5, 0, 0))
	-- los sacos apilados y un carro esperando
	for i = 0, 5 do
		K.b("Saco", V(1.5, 1, 1.1), -6 + (i % 3) * 1.6, 0.5 + math.floor(i / 3) * 1, -2, rgb(200, 182, 140):Lerp(rgb(0, 0, 0), (i % 2) * 0.06), M.Fabric, i < 3, CFrame.Angles(0, (i % 2) * 0.2, 0))
	end
	ADORNO.carro(K, 7, -3, rgb(200, 182, 140))
	sitio("Silos", (cf * CFrame.new(0, 0, 3)).Position)
	sitio("Sacos", (cf * CFrame.new(-4.5, 0, -4)).Position)
	table.insert(taken, { (cf * CFrame.new(0, 0, 9)).Position, 16 })
end
-- EL OTOÑO: el aserradero, con su rueda de agua en un canal, la sierra y
-- los troncos esperando
function REMATE.otono(g, cf, est, rng, H, taken, sitio)
	local m = Instance.new("Model")
	m.Name = "Serreria" -- (no "Aserradero": así se llama una casa del pueblo)
	m.Parent = g
	local K = marco(m, cf)
	local madera, oscura = rgb(134, 96, 66), rgb(84, 58, 40)
	-- el cobertizo abierto: postes, tejado a dos aguas
	for _, x in ipairs({ -7, 0, 7 }) do
		for _, z in ipairs({ 4, 14 }) do
			K.b("Poste", V(0.8, 7, 0.8), x, 3.5, z, oscura, M.Wood, true)
		end
	end
	for _, z in ipairs({ -1, 1 }) do
		K.b("Tejado", V(16, 0.5, 7.4), 0, 8.4, 9 + z * 3.2, rgb(120, 70, 50), M.Slate, true, CFrame.Angles(z * 0.42, 0, 0))
	end
	K.b("Cumbrera", V(16.4, 0.5, 0.6), 0, 9.9, 9, oscura, M.Wood)
	K.b("Suelo", V(15, 0.4, 11), 0, 0.2, 9, madera, M.WoodPlanks, true)
	-- la mesa de la sierra con la sierra redonda
	K.b("MesaSierra", V(3, 2.4, 8), 0, 1.4, 9, madera, M.WoodPlanks, true)
	local sierra = K.rueda("Sierra", 0.15, 2.6, 0, 2.7, 9, rgb(190, 190, 196), M.Metal, CFrame.Angles(0, math.rad(90), 0))
	local _ = sierra
	K.rueda("TroncoSierra", 6, 1.4, 0, 3.3, 7, rgb(120, 84, 56), M.Wood, CFrame.Angles(0, math.rad(90), 0))
	-- la rueda de agua, a un lado, en su canal
	local KR = marco(m, cf * CFrame.new(9.5, 0, 9))
	if H.tfill then
		local c = cf * CFrame.new(11.5, 0, 9)
		H.tfill("FillBlock", c * CFrame.new(0, -1, 0), V(4, 6, 22), M.Air)
		H.tfill("FillBlock", c * CFrame.new(0, -2.6, 0), V(4, 2.4, 22), M.Water)
	end
	KR.rueda("Eje", 3, 0.8, 0, 4.5, 0, rgb(70, 66, 66), M.Metal)
	local cfR = cf * CFrame.new(9.5, 0, 9)
	local KG = marco(ruedaQueGira(m, "RuedaAgua", (cfR * CFrame.new(2, 4.5, 0)).Position, cfR.RightVector, 0.6), cfR)
	KG.rueda("Rueda", 0.5, 9, 2, 4.5, 0, oscura, M.WoodPlanks)
	for k = 0, 7 do
		KG.b("Pala", V(1.4, 0.3, 2.2), 2, 4.5, 0, madera, M.WoodPlanks, false, CFrame.Angles(k * math.pi / 4, 0, 0) * CFrame.new(0, 4.2, 0))
	end
	-- los troncos apilados y los tablones ya cortados
	for fila = 0, 2 do
		for i = 0, 3 - fila do
			K.rueda("Tronco", 7, 1.5, -11, 0.75 + fila * 1.3, 4 + i * 1.6 + fila * 0.8, rgb(120, 84, 56):Lerp(rgb(0, 0, 0), (i % 2) * 0.08), M.Wood, CFrame.Angles(0, 0, 0))
		end
	end
	for i = 0, 4 do
		K.b("Tablon", V(1.2, 0.3, 6), -5 + (i % 2) * 0.2, 0.55 + i * 0.32, -1.5, rgb(186, 140, 96), M.WoodPlanks)
	end
	sitio("Serreria", (cf * CFrame.new(0, 0, 3)).Position)
	sitio("Troncos", (cf * CFrame.new(-11, 0, 1)).Position)
	sitio("Tablones", (cf * CFrame.new(-5, 0, -4)).Position)
	table.insert(taken, { (cf * CFrame.new(0, 0, 9)).Position, 17 })
end
-- EL BAMBÚ: el santuario, una pagoda de tres pisos en su terraza de piedra,
-- con faroles y el gong
function REMATE.bambu(g, cf, est, rng, H, taken, sitio)
	local m = Instance.new("Model")
	m.Name = "Santuario"
	m.Parent = g
	local K = marco(m, cf * CFrame.new(0, 0, 10))
	local rojo, blanco, teja = rgb(150, 60, 48), rgb(232, 224, 206), rgb(70, 74, 84)
	K.b("Terraza", V(18, 1.2, 18), 0, 0.6, 0, rgb(150, 146, 136), M.Cobblestone, true)
	for i = 0, 2 do
		K.b("Escalon", V(6, 0.4, 1.2), 0, 0.2 + i * 0.4, -9.6 - (2 - i) * 1.1 + 1.1, rgb(140, 136, 128), M.Cobblestone, true)
	end
	local y = 1.2
	for piso = 0, 2 do
		local s = 9 - piso * 2
		local h = 4.2 - piso * 0.5
		K.b("Cuerpo", V(s, h, s), 0, y + h / 2, 0, blanco, M.Plaster, true)
		for _, x in ipairs({ -1, 1 }) do
			for _, z in ipairs({ -1, 1 }) do
				K.b("Pilar", V(0.6, h, 0.6), x * s / 2, y + h / 2, z * s / 2, rojo, M.Wood)
			end
		end
		K.b("Barandal", V(s + 0.2, 0.4, s + 0.2), 0, y + 0.9, 0, rojo, M.Wood)
		y += h
		local e = s + 4
		K.b("Alero", V(e, 0.5, e), 0, y + 0.25, 0, teja, M.Slate, true)
		K.b("Alero2", V(e - 1.6, 0.5, e - 1.6), 0, y + 0.75, 0, teja:Lerp(rgb(0, 0, 0), 0.1), M.Slate)
		for _, x in ipairs({ -1, 1 }) do
			for _, z in ipairs({ -1, 1 }) do
				K.b("Punta", V(1, 0.5, 1), x * (e / 2 - 0.2), y + 0.7, z * (e / 2 - 0.2), teja, M.Slate, false, CFrame.Angles(z * 0.4, 0, -x * 0.4))
				local f = K.b("Farolillo", V(0.5, 0.7, 0.5), x * (e / 2 - 0.4), y - 0.5, z * (e / 2 - 0.4), rgb(240, 150, 90), M.Neon)
				f.CastShadow = false
				if piso == 0 and x == 1 and z == 1 then
					luz(f, rgb(255, 170, 110), 18, 1)
				end
			end
		end
		y += 1
	end
	K.cil("Aguja", 4, 0.5, 0, y + 2, 0, rgb(176, 140, 80), M.Metal)
	for k = 0, 2 do
		K.cil("Anillo", 0.3, 1.3 - k * 0.3, 0, y + 0.8 + k * 0.9, 0, rgb(176, 140, 80), M.Metal)
	end
	K.b("Puerta", V(2.4, 3.2, 0.2), 0, 2.8, -4.55, rgb(110, 40, 34), M.Wood)
	-- dos faroles de piedra y el gong
	for _, sx in ipairs({ -1, 1 }) do
		local KF = marco(m, cf * CFrame.new(sx * 6, 0, -1.5))
		KF.b("FarolBase", V(1.2, 0.6, 1.2), 0, 0.3, 0, rgb(150, 146, 136), M.Slate)
		KF.b("FarolPie", V(0.6, 2.4, 0.6), 0, 1.8, 0, rgb(150, 146, 136), M.Slate)
		local luzF = KF.b("FarolLuz", V(1.1, 1, 1.1), 0, 3.5, 0, rgb(255, 210, 150), M.Neon)
		luz(luzF, rgb(255, 200, 140), 12, 0.8)
		KF.b("FarolTecho", V(1.8, 0.4, 1.8), 0, 4.2, 0, rgb(130, 126, 118), M.Slate)
	end
	local KG = marco(m, cf * CFrame.new(-10, 0, -2))
	for _, sx in ipairs({ -1, 1 }) do
		KG.b("GongPoste", V(0.4, 5, 0.4), sx * 2, 2.5, 0, rojo, M.Wood)
	end
	KG.b("GongViga", V(4.8, 0.4, 0.4), 0, 5, 0, rojo, M.Wood)
	KG.rueda("Gong", 0.2, 3, 0, 2.9, 0, rgb(190, 150, 70), M.Metal, CFrame.Angles(0, math.rad(90), 0))
	sitio("Santuario", (cf * CFrame.new(0, 0, -3)).Position)
	sitio("Gong", (cf * CFrame.new(-10, 0, -4)).Position)
	table.insert(taken, { (cf * CFrame.new(0, 0, 9)).Position, 16 })
end
-- LA SELVA: la casa del árbol gigante, con dos plataformas, escaleras de
-- mano, la choza arriba y un puente colgante a un árbol pequeño
function REMATE.selva(g, cf, est, rng, H, taken, sitio)
	local m = Instance.new("Model")
	m.Name = "ArbolGigante"
	m.Parent = g
	local K = marco(m, cf * CFrame.new(0, 0, 10))
	local tronco, hoja, tabla = rgb(110, 84, 60), rgb(62, 104, 56), rgb(150, 116, 76)
	K.cil("Tronco", 26, 5, 0, 13, 0, tronco, M.Wood, true)
	for k = 0, 3 do
		local a = k * math.pi / 2 + 0.4
		K.cuna("Raiz", V(1.6, 4, 4), math.cos(a) * 3.2, 2, math.sin(a) * 3.2, tronco:Lerp(rgb(0, 0, 0), 0.1), M.Wood, CFrame.Angles(0, -a - math.pi / 2, 0))
	end
	for k, c in ipairs({ { 16, 26 }, { 12, 29.5 }, { 8, 32.5 } }) do
		K.b("Copa", V(c[1], 3.2, c[1]), 0, c[2], 0, hoja:Lerp(rgb(0, 0, 0), (k % 2) * 0.08), M.LeafyGrass, false, CFrame.Angles(0, k * 0.4, 0))
	end
	-- (23/11/2026) la copa en racimos alrededor (antes tres losas planas) y
	-- lianas que cuelgan
	for k = 0, 9 do
		local ang = k / 10 * math.pi * 2 + 0.3
		local r = 7 + (k % 3) * 1.6
		local s = 4.2 + (k % 4) * 0.9
		K.b("Racimo", V(s, s * 0.75, s), math.cos(ang) * r, 25.5 + (k % 3) * 1.4, math.sin(ang) * r, hoja:Lerp(rgb(255, 255, 255), (k % 3) * 0.05):Lerp(rgb(0, 0, 0), (k % 2) * 0.07), M.LeafyGrass, false, CFrame.Angles(0, ang, (k % 2) * 0.1))
	end
	for k = 0, 7 do
		local ang = k / 8 * math.pi * 2 + 0.7
		local r = 6.5 + (k % 2) * 2
		local largo = 5 + (k % 3) * 2.5
		K.b("Liana", V(0.25, largo, 0.25), math.cos(ang) * r, 24.5 - largo / 2, math.sin(ang) * r, rgb(70, 104, 56), M.Grass)
		K.b("HojaLiana", V(0.7, 0.4, 0.15), math.cos(ang) * r, 24.5 - largo + 0.3, math.sin(ang) * r, rgb(84, 124, 64), M.Grass, false, CFrame.Angles(0, ang, 0))
	end
	-- faroles de papel en las plataformas (de noche se ve vivo)
	for _, f in ipairs({ { 5.6, 9.6, 5.6 }, { -5.6, 9.6, -5.6 }, { 4.2, 17.6, -4.2 }, { -5.6, 9.6, 5.6 } }) do
		K.b("FarolCuerda", V(0.08, 0.8, 0.08), f[1], f[2] + 0.5, f[3], rgb(80, 60, 40), M.Fabric)
		local farol = K.b("FarolPapel", V(0.6, 0.75, 0.6), f[1], f[2], f[3], rgb(255, 190, 110), M.Neon)
		farol.CastShadow = false
		luz(farol, rgb(255, 180, 110), 14, 0.9)
	end
	for _, pl in ipairs({ { 8, 12 }, { 16, 9 } }) do
		local y, s = pl[1], pl[2]
		K.b("Plataforma", V(s, 0.5, s), 0, y, 0, tabla, M.WoodPlanks, true)
		for _, sx in ipairs({ -1, 1 }) do
			K.b("Baranda", V(s, 0.25, 0.25), 0, y + 1.3, sx * s / 2, tabla:Lerp(rgb(0, 0, 0), 0.2), M.Wood)
			K.b("Baranda", V(0.25, 0.25, s), sx * s / 2, y + 1.3, 0, tabla:Lerp(rgb(0, 0, 0), 0.2), M.Wood)
		end
		for _, x in ipairs({ -1, 1 }) do
			for _, z in ipairs({ -1, 1 }) do
				K.b("Puntal", V(0.3, 1.4, 0.3), x * s / 2, y + 0.7, z * s / 2, tabla:Lerp(rgb(0, 0, 0), 0.2), M.Wood)
			end
		end
	end
	-- la choza de arriba
	K.b("Choza", V(5, 3.2, 4), 2, 17.85, 2, tabla, M.Wood, true)
	for _, z in ipairs({ -1, 1 }) do
		K.b("ChozaTecho", V(6, 0.4, 3.2), 2, 20.3, 2 + z * 1.2, rgb(170, 150, 90), M.Grass, false, CFrame.Angles(z * 0.6, 0, 0))
	end
	local v = K.b("ChozaVentana", V(1.2, 1, 0.15), 2, 18.2, -0.05, rgb(240, 190, 120), M.Neon)
	luz(v, nil, 14, 0.8)
	-- escaleras de mano: del suelo a la primera y de la primera a la segunda
	for _, esc in ipairs({ { 0, 8, -6.2 }, { 8, 16, -4.6 } }) do
		local y0, y1, z = esc[1], esc[2], esc[3]
		for _, x in ipairs({ -0.6, 0.6 }) do
			K.b("Larguero", V(0.2, y1 - y0, 0.2), x + 3, (y0 + y1) / 2, z, tronco, M.Wood)
		end
		for k = 1, math.floor((y1 - y0) / 0.9) do
			K.b("Peldano", V(1.3, 0.15, 0.2), 3, y0 + k * 0.9, z, tronco, M.Wood)
		end
	end
	-- el puente colgante a un árbol pequeño
	local KP = marco(m, cf * CFrame.new(-14, 0, 6))
	KP.cil("TroncoPeque", 12, 2.4, 0, 6, 0, tronco, M.Wood, true)
	KP.b("CopaPeque", V(7, 2.4, 7), 0, 12.4, 0, hoja, M.LeafyGrass)
	for k = 0, 4 do
		local ang = k / 5 * math.pi * 2
		KP.b("RacimoPeque", V(3.4, 2.6, 3.4), math.cos(ang) * 3.4, 12 + (k % 2) * 1.2, math.sin(ang) * 3.4, hoja:Lerp(rgb(0, 0, 0), (k % 2) * 0.08), M.LeafyGrass, false, CFrame.Angles(0, ang, 0))
	end
	KP.b("CopaPequeTop", V(4, 2, 4), 0, 14.2, 0, hoja:Lerp(rgb(255, 255, 255), 0.05), M.LeafyGrass)
	KP.b("Rellano", V(4, 0.4, 4), 0, 8, 0, tabla, M.WoodPlanks, true)
	local a, c = (cf * CFrame.new(-12, 8, 6)).Position, (cf * CFrame.new(-6, 8, 9)).Position
	local n = 7
	for k = 0, n - 1 do
		local p = a:Lerp(c, (k + 0.5) / n) - V(0, math.sin((k + 0.5) / n * math.pi) * 0.8, 0)
		pieza(m, "Tabla", V(2.2, 0.2, 0.7), CFrame.lookAt(p, p + (c - a)) * CFrame.Angles(0, math.rad(90), 0), tabla, M.WoodPlanks, true)
	end
	for _, s in ipairs({ -1, 1 }) do
		local off = (CFrame.lookAt(a, c).RightVector) * s * 1.1
		pieza(m, "Cuerda", V(0.12, 0.12, (c - a).Magnitude), CFrame.lookAt((a + c) / 2 + off + V(0, 0.6, 0), c + off + V(0, 0.6, 0)), rgb(170, 150, 110), M.Fabric)
	end
	sitio("ArbolGigante", (cf * CFrame.new(0, 0, 1)).Position)
	sitio("Escalera", (cf * CFrame.new(3, 0, 2.5)).Position)
	table.insert(taken, { (cf * CFrame.new(-3, 0, 9)).Position, 17 })
end
-- EL DESIERTO: la noria del pozo con sus cangilones, la alberca y el
-- descanso de la caravana (toldos, fardos y alfombras)
function REMATE.desierto(g, cf, est, rng, H, taken, sitio)
	local m = Instance.new("Model")
	m.Name = "Noria"
	m.Parent = g
	local K = marco(m, cf * CFrame.new(0, 0, 8))
	local piedra, madera = rgb(196, 168, 122), rgb(110, 80, 52)
	-- el brocal del pozo
	for i = 0, 9 do
		local a = i / 10 * math.pi * 2
		K.b("Brocal", V(2, 2, 1), math.cos(a) * 3, 1, math.sin(a) * 3, piedra, M.Sandstone, true, CFrame.Angles(0, -a + math.pi / 2, 0))
	end
	K.cil("AguaPozo", 0.2, 5, 0, 1.6, 0, rgb(80, 130, 140), M.Glass)
	-- la rueda grande vertical con cangilones
	for _, sx in ipairs({ -1, 1 }) do
		K.b("Pilar", V(1.2, 10, 1.2), sx * 1.5, 5, 0, piedra, M.Sandstone, true)
	end
	K.rueda("Eje", 4, 0.6, 0, 9, 0, madera, M.Wood)
	-- (23/11/2026) la rueda: una llanta de tablas y sus radios (antes un disco
	-- macizo con otro de arena encima: parecía un espejo); gira despacio
	local cfN = cf * CFrame.new(0, 0, 8)
	local KN = marco(ruedaQueGira(m, "RuedaNoria", (cfN * CFrame.new(0, 9, 0)).Position, cfN.RightVector, 0.35), cfN)
	for k = 0, 15 do
		local ang = k / 16 * math.pi * 2
		KN.b("Llanta", V(0.6, 0.55, 2.3), 0, 9 + math.cos(ang) * 5.2, math.sin(ang) * 5.2, madera, M.WoodPlanks, false, CFrame.Angles(ang, 0, 0))
	end
	for k = 0, 7 do
		KN.b("Radio", V(0.35, 9.4, 0.4), 0, 9, 0, madera, M.Wood, false, CFrame.Angles(k * math.pi / 8, 0, 0))
	end
	KN.rueda("Cubo", 0.9, 1.6, 0, 9, 0, madera:Lerp(rgb(0, 0, 0), 0.2), M.Wood)
	for k = 0, 9 do
		local ang = k / 10 * math.pi * 2
		KN.b("Cangilon", V(0.8, 0.8, 0.8), 0.6, 9 + math.cos(ang) * 5.2, math.sin(ang) * 5.2, rgb(170, 100, 70), M.Slate, false, CFrame.Angles(ang, 0, 0))
	end
	-- la alberca donde cae el agua
	local KA = marco(m, cf * CFrame.new(7, 0, 8))
	KA.b("Alberca", V(5, 1.4, 8), 0, 0.7, 0, piedra, M.Sandstone, true)
	KA.b("AguaAlberca", V(4.2, 0.2, 7.2), 0, 1.35, 0, rgb(90, 150, 170), M.Glass)
	KA.b("Canal", V(1, 0.4, 3), -2.5, 3.2, 0, madera, M.Wood, false, CFrame.Angles(0, math.rad(90), -0.3))
	-- el descanso de la caravana: toldo sobre postes, alfombras y fardos
	local KC = marco(m, cf * CFrame.new(-9, 0, 4))
	for _, x in ipairs({ -3, 3 }) do
		for _, z in ipairs({ -3, 3 }) do
			KC.b("PosteToldo", V(0.3, 4.4, 0.3), x, 2.2, z, madera, M.Wood)
		end
	end
	for i = 0, 3 do
		KC.b("Toldo", V(1.6, 0.15, 6.6), -2.4 + i * 1.6, 4.5, 0, i % 2 == 0 and rgb(170, 60, 50) or CREMA, M.Fabric)
	end
	KC.b("Alfombra", V(5, 0.1, 4), 0, 0.05, 0, rgb(150, 50, 50), M.Fabric)
	KC.b("AlfombraBorde", V(4, 0.12, 3), 0, 0.07, 0, rgb(200, 150, 70), M.Fabric)
	for i = 0, 3 do
		KC.b("Fardo", V(1.6, 1.2, 1.2), 4.6, 0.6 + (i % 2) * 1.2, -2 + math.floor(i / 2) * 1.5, rgb(170, 140, 100), M.Fabric)
	end
	ADORNO.tinajas(KC, -3, -5, rgb(170, 110, 76))
	sitio("Noria", (cf * CFrame.new(0, 0, 2.5)).Position)
	sitio("Alberca", (cf * CFrame.new(7, 0, 2.5)).Position)
	sitio("Caravana", (cf * CFrame.new(-9, 0, 4)).Position)
	table.insert(taken, { (cf * CFrame.new(-1, 0, 7)).Position, 16 })
end
-- LA SABANA: la gran choza de reuniones abierta (la lapa), con su techo de
-- paja altísimo, bancos de tronco y los tambores
function REMATE.sabana(g, cf, est, rng, H, taken, sitio)
	local m = Instance.new("Model")
	m.Name = "Lapa"
	m.Parent = g
	local K = marco(m, cf * CFrame.new(0, 0, 10))
	local madera, paja = rgb(110, 80, 52), rgb(196, 168, 100)
	K.cil("Suelo", 0.6, 20, 0, 0.3, 0, rgb(176, 140, 100), M.Ground, true)
	for k = 0, 9 do
		local a = k / 10 * math.pi * 2
		K.b("Poste", V(0.8, 7, 0.8), math.cos(a) * 9, 3.5, math.sin(a) * 9, madera, M.Wood, true)
	end
	K.b("PosteCentral", V(1.2, 14, 1.2), 0, 7, 0, madera, M.Wood, true)
	for k = 0, 6 do
		K.cil("Paja", 1.3, 23 - k * 3.2, 0, 7.4 + k * 1.25, 0, paja:Lerp(rgb(0, 0, 0), k * 0.025), M.Grass, k == 0)
	end
	K.b("Punta", V(0.6, 2, 0.6), 0, 16.5, 0, madera, M.Wood)
	for k = 0, 4 do
		local a = k / 5 * math.pi * 2 + 0.3
		K.rueda("Banco", 4.2, 1, math.cos(a) * 6, 0.9, math.sin(a) * 6, rgb(130, 96, 66), M.Wood, CFrame.Angles(0, -a + math.pi / 2, 0))
	end
	for k = 0, 2 do
		local a = k / 3 * math.pi * 2
		K.cil("Tambor", 1.8, 1.5, math.cos(a) * 2.6, 1.5, math.sin(a) * 2.6, rgb(140, 90, 60), M.Wood)
		K.cil("Parche", 0.1, 1.55, math.cos(a) * 2.6, 2.42, math.sin(a) * 2.6, rgb(220, 200, 160), M.Fabric)
	end
	local brasa = K.b("Brasas", V(1.2, 0.3, 1.2), 0, 0.75, -5.5, rgb(255, 130, 50), M.Neon)
	fuego(brasa, 2.5)
	luz(brasa, rgb(255, 160, 80), 20, 1.2)
	sitio("Lapa", (cf * CFrame.new(0, 0, 4)).Position)
	sitio("Tambores", (cf * CFrame.new(0, 0, 8)).Position)
	table.insert(taken, { (cf * CFrame.new(0, 0, 10)).Position, 13 })
end
-- EL INVIERNO: las aguas termales humeantes entre rocas, la sauna de
-- troncos y el tendedero de toallas
function REMATE.invierno(g, cf, est, rng, H, taken, sitio)
	local m = Instance.new("Model")
	m.Name = "Termas"
	m.Parent = g
	local K = marco(m, cf * CFrame.new(-3, 0, 9))
	local roca = rgb(130, 136, 146)
	for i = 0, 13 do
		local a = i / 14 * math.pi * 2
		local s = rng:NextNumber(1.6, 2.4)
		K.b("RocaTermas", V(s * 1.3, s, s), math.cos(a) * 7.2, s * 0.35, math.sin(a) * 5.6, roca:Lerp(rgb(255, 255, 255), rng:NextNumber(0, 0.15)), M.Slate, true, CFrame.Angles(rng:NextNumber(-0.2, 0.2), a, 0))
	end
	local agua = K.cil("AguaTermal", 0.4, 12, 0, 0.35, 0, rgb(100, 170, 180), M.Glass)
	agua.Size = V(0.4, 13.5, 10.5)
	agua.Transparency = 0.15
	local vapor = Instance.new("ParticleEmitter")
	vapor.Texture = "rbxasset://textures/particles/smoke_main.dds"
	vapor.Color = ColorSequence.new(rgb(240, 244, 248))
	vapor.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2), NumberSequenceKeypoint.new(1, 6) })
	vapor.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(1, 1) })
	vapor.Lifetime = NumberRange.new(3, 5)
	vapor.Rate = 6
	vapor.Speed = NumberRange.new(1, 2)
	vapor.SpreadAngle = Vector2.new(40, 40)
	vapor.Parent = agua
	local brillo = K.b("BrilloTermas", V(0.5, 0.2, 0.5), 0, 0.2, 0, rgb(200, 240, 240), M.Neon)
	luz(brillo, rgb(170, 230, 235), 18, 0.8)
	-- la sauna de troncos con nieve en el tejado
	local cfS = cf * CFrame.new(9, 0, 9) * CFrame.Angles(0, math.rad(-90), 0)
	casa(m, "Sauna", cfS, { tipo = "aguas", w = 8, d = 7, h = 5, pared = rgb(120, 86, 60), paredMat = M.Wood, techo = rgb(80, 76, 80), chimenea = true, nieve = true, sencilla = true, letrero = "SAUNA" })
	sitio("Puerta_Sauna", (cfS * CFrame.new(0, 0, -3.5 - 1.7)).Position)
	sitio("Dentro_Sauna", (cfS * CFrame.new(0, 0, -3.5 + 1.4)).Position)
	-- el tendedero de toallas y dos cubos de madera
	local KT = marco(m, cf * CFrame.new(-11, 0, 3))
	for _, sx in ipairs({ -1, 1 }) do
		KT.b("PosteTendedero", V(0.3, 3.2, 0.3), sx * 2.2, 1.6, 0, rgb(96, 70, 50), M.Wood)
	end
	KT.b("Cuerda", V(4.4, 0.1, 0.1), 0, 3, 0, rgb(170, 150, 110), M.Fabric)
	for i = 0, 3 do
		KT.b("Toalla", V(0.8, 1.4, 0.08), -1.5 + i, 2.25, 0, i % 2 == 0 and rgb(230, 226, 220) or rgb(160, 70, 60), M.Fabric)
	end
	sitio("Termas", (cf * CFrame.new(-3, 0, 1.5)).Position)
	sitio("Sauna", (cf * CFrame.new(5, 0, 9)).Position)
	table.insert(taken, { (cf * CFrame.new(0, 0, 9)).Position, 16 })
end

----------------------------------------------------------------------
-- CONSTRUIR el barrio de una zona
----------------------------------------------------------------------
function PZ.construir(parent, b, idx, taken, segs, circulos, H, Lobby, sitios)
	local est = B[b.id]
	if not est then
		return
	end
	local BY = Lobby.BIOME_Y
	local rng = Random.new(91000 + idx * 53)
	local g = Instance.new("Model")
	g.Name = "Pueblo_" .. b.id
	g.Parent = parent
	sitios[b.id] = sitios[b.id] or {}
	local S = sitios[b.id]
	local function sitio(nombre, p)
		if not S[nombre] then
			S[nombre] = V(p.X, BY, p.Z)
		end
	end
	local Pc = H.bp(b, 0, PZ.PLAZA_R)
	Pc = V(Pc.X, BY, Pc.Z)
	local hacia = H.flatV(Lobby.ORIGIN - Pc).Unit
	-- el marco de la plaza: -z hacia el parque
	local F = CFrame.lookAt(Pc, Pc + hacia)
	local function enPlaza(x, z)
		return (F * CFrame.new(x, 0, z)).Position
	end
	-- LA PLAZA: el suelo y su centro
	if H.tfill then
		H.tfill("FillCylinder", CFrame.new(Pc.X, BY + 0.2 - 4, Pc.Z), 8, PZ.PLAZA_RADIO, est.camino)
	end
	table.insert(taken, { Pc, PZ.PLAZA_RADIO + 3 })
	local pm = Instance.new("Model")
	pm.Name = "Plaza"
	pm.Parent = g
	CENTRO[est.centro](marco(pm, F))
	sitio("Plaza", Pc)
	-- un bordillo de piedra alrededor de la plaza, con huecos para las calles
	for i = 0, 35 do
		local a = i / 36 * math.pi * 2
		local enCalle = math.abs(math.cos(a)) > 0.985
		if not enCalle then
			local p = enPlaza(math.sin(a) * (PZ.PLAZA_RADIO + 0.3), -math.cos(a) * (PZ.PLAZA_RADIO + 0.3))
			pieza(pm, "Bordillo", V(2.5, 0.35, 0.6), CFrame.lookAt(V(p.X, BY + 0.17, p.Z), V(Pc.X, BY + 0.17, Pc.Z)), rgb(150, 144, 134), M.Cobblestone)
		end
	end
	-- LAS CASAS. Cuatro alrededor de la plaza (en diagonal, mirándola) y dos
	-- CALLES a los lados (hacia un lado y otro de la zona) con casas a ambas
	-- aceras mirando a la calle: los seis oficios de la zona primero y luego
	-- casas de vecinos, cada una con algo suyo en la puerta.
	local function ponerCasa(nombre, c, cf, i, conOficio)
		local p = cf.Position
		local o = table.clone(est.estilo)
		for k, v in pairs(c) do
			if type(k) == "string" then
				o[k] = v
			end
		end
		o.letrero = conOficio and c[2] or nil
		o.d = o.d or 10
		-- los vecinos: un tono distinto cada uno
		if not conOficio and o.pared then
			o.pared = o.pared:Lerp(rng:NextInteger(0, 1) == 0 and rgb(0, 0, 0) or rgb(255, 255, 255), rng:NextNumber(0.04, 0.14))
			o.w = (o.w or 11) - rng:NextInteger(0, 2)
			o.sencilla = true
		end
		local m = casa(g, nombre, cf, o)
		table.insert(taken, { p, math.max(o.w or 11, o.d) / 2 + 3 })
		-- (22/11/2026) LA PUERTA: delante de ella esperan los noobs para
		-- entrar en casa (ActividadesNoob, tipo "casa"); "Dentro_", detrás de
		-- la puerta; "Alto_", la puerta de las casas sobre pilotes
		do
			local d2 = o.tipo == "choza" and (o.w or 11) / 2 or o.d / 2
			local frenteP = o.tipo == "zancos" and -(d2 + 4.6) or -(d2 + 1.7)
			sitio("Puerta_" .. nombre, (cf * CFrame.new(0, 0, frenteP)).Position)
			sitio("Dentro_" .. nombre, (cf * CFrame.new(0, 0, -d2 + 1.4)).Position)
			if o.tipo == "zancos" then
				sitio("Alto_" .. nombre, (cf * CFrame.new(0, 0, -d2 - 0.6)).Position)
			end
		end
		-- su oficio (o lo del vecino), delante y a un lado de la puerta
		local frente = -(o.d / 2 + 3.6)
		if o.tipo == "zancos" then
			frente -= 2.5
		end
		local ladoX = (i % 2 == 0) and 3.4 or -3.4
		local of = c[3]
		if not conOficio then
			local VECINO = { "barriles", "cajas", "lena", "tinajas", "mesa" }
			of = VECINO[rng:NextInteger(1, #VECINO)]
		end
		local KO = marco(m, cf)
		if of == "puesto" then
			local pu = est.puestos[1]
			ADORNO.puesto(KO, ladoX, frente, pu[1], pu[2])
		elseif of == "barriles" then
			ADORNO.barriles(KO, ladoX, frente, conOficio and 3 or 2)
		elseif of == "cajas" then
			ADORNO.cajas(KO, ladoX - 1, frente, 3)
		elseif of == "tinajas" then
			ADORNO.tinajas(KO, ladoX - 1.5, frente, rgb(170, 110, 76))
		elseif of == "telar" then
			ADORNO.telar(KO, ladoX, frente, est.puestos[1][1])
		elseif of == "secadero" then
			ADORNO.secadero(KO, ladoX, frente, b.id == "invierno" and rgb(170, 140, 110) or (b.id == "bambu" and rgb(150, 170, 110) or rgb(190, 120, 80)))
		elseif of == "carro" then
			ADORNO.carro(KO, ladoX * 1.4, frente - 1, rgb(190, 164, 100))
		elseif of == "mesa" then
			ADORNO.mesa(KO, ladoX, frente, conOficio and rgb(170, 60, 50) or nil)
		elseif ADORNO[of] then
			ADORNO[of](KO, ladoX, frente)
		end
		local pOficio = (cf * CFrame.new(ladoX, 0, frente)).Position
		sitio(nombre, pOficio)
		if conOficio then
			local PROPIO = { yunque = "Yunque", horno = "Horno", lena = "Lenera", telar = "Telar", mesa = "Mesa", secadero = "Secadero", tinajas = "Tinajas", carro = "Carro" }
			if PROPIO[of] then
				sitio(PROPIO[of], pOficio)
			end
		end
	end
	local n = 0
	-- alrededor de la plaza
	-- (23/11/2026: de ±48/±132 a ±40/±140 y las calles 5 studs más fuera: se
	-- metían en las primeras casas de las calles laterales)
	for _, ang in ipairs({ -40, 40, -140, 140 }) do
		n += 1
		local a = math.rad(ang)
		local p = enPlaza(math.sin(a) * 32, -math.cos(a) * 32)
		ponerCasa(est.casas[n][1], est.casas[n], CFrame.lookAt(p, Pc), n, true)
	end
	-- las dos calles laterales
	for _, lado in ipairs({ -1, 1 }) do
		local x0, x1 = lado * (PZ.PLAZA_RADIO - 1), lado * 100
		if H.tfill then
			local a, c = enPlaza(x0, 0), enPlaza(x1, 0)
			local mid = (a + c) / 2
			H.tfill("FillBlock", CFrame.lookAt(V(mid.X, BY + 0.2 - 4, mid.Z), V(c.X, BY + 0.2 - 4, c.Z)), V(6, 8, (c - a).Magnitude), est.camino)
		end
		for k = 0, 12 do
			table.insert(taken, { enPlaza(x0 + (x1 - x0) * k / 12, 0), 5 })
		end
		for j, x in ipairs({ 37, 59, 81 }) do
			for _, acera in ipairs({ -1, 1 }) do
				local p = enPlaza(lado * x + acera * lado * (j == 2 and 1.5 or 0), acera * 14.5)
				local mira = enPlaza(lado * x, 0)
				n += 1
				local conOficio = n <= #est.casas
				local c = conOficio and est.casas[n] or est.casas[((n - 1) % #est.casas) + 1]
				local nombre = conOficio and c[1] or ("Vecino" .. (n - #est.casas))
				ponerCasa(nombre, c, CFrame.lookAt(p, V(mira.X, BY, mira.Z)), n, conOficio)
			end
			-- un farol en cada cruce de la calle
			if H.pathLamp and j ~= 2 then
				local at = enPlaza(lado * (x + 11), 4.2)
				H.pathLamp(g, V(at.X, BY, at.Z), 0, H.LAMP_STYLE and H.LAMP_STYLE[b.id])
			end
		end
	end
	-- LOS PUESTOS del mercado: en la plaza, a los lados de la calle que va al parque
	for j, pu in ipairs(est.puestos) do
		local a = math.rad(j == 1 and -65 or 65) -- (23/11/2026: antes ±24, dentro de las casas de la plaza)
		local p = enPlaza(math.sin(a) * 21, -math.cos(a) * 21)
		local pm2 = Instance.new("Model")
		pm2.Name = j == 1 and "Mercado" or "Mercado2"
		pm2.Parent = g
		ADORNO.puesto(marco(pm2, CFrame.lookAt(p, Pc)), 0, 0, pu[1], pu[2])
		sitio(pm2.Name, (CFrame.lookAt(p, Pc) * CFrame.new(0, 0, -2.5)).Position)
		table.insert(taken, { p, 4 })
	end
	-- LOS CAMPOS de las afueras: surcos de terreno, valla y lo que crece
	for j, pos in ipairs({ { -58, -44 }, { 58, -44 }, { -74, 42 }, { 74, 42 } }) do
		local p = enPlaza(pos[1], pos[2])
		if H.free and H.free(taken, p, 15) and Lobby.biomeAt(p) and Lobby.biomeAt(p).id == b.id then
			campo(g, CFrame.lookAt(p, V(Pc.X, BY, Pc.Z)), est, b, H, rng, j)
			table.insert(taken, { p, 16 })
			sitio(j == 1 and "Campo" or ("Campo" .. j), p)
		end
	end
	-- (23/11/2026) BANDERINES sobre las calles laterales: cuerdas con
	-- banderitas de los colores de la zona, de un lado a otro, que el viento
	-- mece (Balancea)
	do
		local colores = {}
		for _, pu in ipairs(est.puestos) do
			table.insert(colores, pu[1])
			for _, c in ipairs(pu[2]) do
				table.insert(colores, c)
			end
		end
		table.insert(colores, CREMA)
		for _, lado in ipairs({ -1, 1 }) do
			for _, x in ipairs({ 48, 70 }) do
				local a, c = enPlaza(lado * x, -10.5), enPlaza(lado * x, 10.5)
				local y = BY + 10.5
				local A, Cc = V(a.X, y, a.Z), V(c.X, y, c.Z)
				local eje = (Cc - A).Unit
				local mb = balancea(g, "Banderines", (A + Cc) / 2, eje, 0.22, 0.35)
				pieza(mb, "Cuerda", V(0.08, 0.08, (Cc - A).Magnitude), CFrame.lookAt((A + Cc) / 2, Cc), rgb(120, 100, 80), M.Fabric)
				local n = 9
				for k = 1, n do
					-- la cuerda cuelga un poco por el medio
					local u = k / (n + 1)
					local p = A:Lerp(Cc, u) - V(0, math.sin(u * math.pi) * 0.9, 0)
					local col = colores[((k + x) % #colores) + 1]
					cuna(mb, "Banderin", V(0.08, 1.1, 0.9), CFrame.lookAt(p, p + eje) * CFrame.new(0, -0.55, 0) * CFrame.Angles(math.rad(180), math.rad(90), 0), col, M.Fabric)
				end
				-- los postes en cada acera
				for _, q in ipairs({ A, Cc }) do
					pieza(g, "PosteBanderines", V(0.35, 10.6, 0.35), CFrame.new(q.X, BY + 5.3, q.Z), rgb(100, 72, 50), M.Wood, true)
				end
				table.insert(taken, { a, 1.5 })
				table.insert(taken, { c, 1.5 })
			end
		end
	end
	-- (23/11/2026) ROPA TENDIDA entre dos postes, detrás de las casas: la que
	-- cada zona se pone (los colores de su mercado); se mece con el viento
	do
		for j, pos in ipairs({ { -44, -27 }, { 44, -27 }, { -40, 30 } }) do
			local p = enPlaza(pos[1], pos[2])
			if H.free and H.free(taken, p, 5) then
				local cf = CFrame.lookAt(p, V(Pc.X, BY, Pc.Z)) * CFrame.Angles(0, math.rad(90), 0)
				local A, Cc = (cf * CFrame.new(0, 3.6, -3.2)).Position, (cf * CFrame.new(0, 3.6, 3.2)).Position
				for _, q in ipairs({ A, Cc }) do
					pieza(g, "PosteTendedero", V(0.3, 3.8, 0.3), CFrame.new(q.X, BY + 1.9, q.Z), rgb(110, 80, 56), M.Wood, true)
				end
				local mt = balancea(g, "RopaTendida", (A + Cc) / 2, (Cc - A).Unit, 0.18, 0.45)
				pieza(mt, "Cuerda", V(0.06, 0.06, 6.4), CFrame.lookAt((A + Cc) / 2, Cc), rgb(200, 190, 170), M.Fabric)
				local tonos = est.puestos[1][2]
				for k = 0, 4 do
					local u = (k + 0.7) / 5.6
					local q = A:Lerp(Cc, u) - V(0, math.sin(u * math.pi) * 0.25, 0)
					local col = (k % 2 == 0) and tonos[(k % #tonos) + 1] or CREMA
					local alto = (k % 3 == 0) and 1.6 or 1.1
					pieza(mt, "Prenda", V(0.08, alto, 0.9), CFrame.lookAt(q, q + (Cc - A)) * CFrame.new(0, -alto / 2, 0), col, M.Fabric)
				end
				table.insert(taken, { p, 4 })
			end
			local _ = j
		end
	end
	-- AL FONDO DE LA CALLE MAYOR: en el oeste, la MINA de oro (con su sala
	-- bajo tierra, las vetas de fuera y el montón); en las demás zonas, lo
	-- suyo (REMATE: silos, aserradero, santuario, árbol gigante, noria,
	-- choza de reuniones, termas)
	local boca = enPlaza(0, 40)
	local cfBoca = CFrame.lookAt(boca, boca + hacia)
	if b.id ~= "oeste" then
		REMATE[b.id](g, cfBoca, est, rng, H, taken, sitio)
	else
	local mm = mina(g, cfBoca, est.mina, rng, H, taken)
	sitio(est.mina.nombre, (cfBoca * CFrame.new(0, 0, -9)).Position)
	sitio("Mina", (cfBoca * CFrame.new(0, 0, -9)).Position)
	local _ = mm
	-- unas rocas con veta fuera, para picar (Vetas)
	do
		local vm = Instance.new("Model")
		vm.Name = "Vetas"
		vm.Parent = g
		local pv = enPlaza(-20, 33)
		local K = marco(vm, CFrame.lookAt(pv, Pc))
		for i = 0, 2 do
			K.b("RocaVeta", V(3 - i * 0.5, 2.6 - i * 0.4, 2.6), -2 + i * 2.2, 1.2, (i % 2) * 1.2, est.mina.rocaParte, est.mina.rocaMat, true, CFrame.Angles(0, i, 0.1))
			local v = K.b("Veta", V(0.7, 0.7, 0.7), -2 + i * 2.2, 2.2 - i * 0.3, -1 + (i % 2) * 1.2, est.mina.sala == "oro" and rgb(230, 190, 70) or (est.mina.sala == "hielo" and rgb(170, 220, 250) or (est.mina.sala == "jade" and rgb(110, 190, 140) or rgb(60, 58, 60))), M.Glass, false, CFrame.Angles(i, i * 0.7, 0))
			v.CastShadow = false
		end
		sitio("Vetas", (CFrame.lookAt(pv, Pc) * CFrame.new(0, 0, -3)).Position)
		table.insert(taken, { pv, 5 })
		-- y el montón de lo sacado, junto a la plaza (a donde llevan la vagoneta)
		local pmon = enPlaza(9, 31) -- (23/11/2026: antes en 16, 30, dentro de los establos)
		local mon = Instance.new("Model")
		mon.Name = "Monton"
		mon.Parent = g
		local KM = marco(mon, CFrame.lookAt(pmon, Pc))
		for i = 0, 5 do
			KM.b("Monton", V(1.6, 1, 1.6), -1.5 + (i % 3) * 1.4, 0.5 + math.floor(i / 3) * 0.7, (i % 2) * 0.8, est.mina.rocaParte:Lerp(rgb(0, 0, 0), 0.1 * (i % 2)), est.mina.rocaMat, i < 3, CFrame.Angles(0, i, 0))
		end
		sitio("Monton", pmon)
		table.insert(taken, { pmon, 4 })
	end
	end
	-- LAS CALLES: la de la mina (de la plaza a la boca) y la que va al parque
	if H.tfill then
		local a, c = enPlaza(0, PZ.PLAZA_RADIO - 2), enPlaza(0, 31)
		local mid = (a + c) / 2
		H.tfill("FillBlock", CFrame.lookAt(V(mid.X, BY + 0.2 - 4, mid.Z), V(c.X, BY + 0.2 - 4, c.Z)), V(7, 8, (c - a).Magnitude), est.camino)
	end
	local salida = enPlaza(0, -(PZ.PLAZA_RADIO - 1))
	local puntos = caminoA(b, salida, segs, circulos, Lobby, H)
	if puntos then
		pintarCamino(g, b, puntos, b.id == "oeste" and 9 or 7, est.camino, H, taken, Lobby)
	end
	return g
end

return PZ
