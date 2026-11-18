--[[
	RuletaV5 (18/11/2026): la RULETA DEL RITMO del paquete v5 de Grok (rueda
	de pergamino y madera, aro con bombillas, puntero con sello de cera y el
	botón GIRAR de pergamino). Las reglas y los premios están en Ruleta (los
	aprobó el dueño); el servidor decide dónde cae (SpinRuleta) y aquí solo
	se enseña: 5 vueltas Quint de 4,6 s, el tic del puntero en cada
	segmento, el resaltado y la tarjeta del premio.

	Sin gemas ni anuncios. Las bombillas se encienden y apagan suaves (nada
	que parpadee de golpe), más deprisa solo mientras gira.

	RV.abrir(gui, deps)   deps = { alCerrar(), alGanar(estado) }
	RV.cerrar()
]]

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local KitV4 = Modules:WaitForChild("KitV4")
local I = require(KitV4:WaitForChild("IdsV5"))
local BT = require(KitV4:WaitForChild("BitmapText"))
local Ruleta = require(Modules:WaitForChild("Ruleta"))
local Config = require(Modules:WaitForChild("Config"))

local RV = {}

local NUNITO = "rbxasset://fonts/families/Nunito.json"
local CREMA, NEUTRO, NEUTRO2 = Color3.fromHex("#EFE3C8"), Color3.fromHex("#CBBFA9"), Color3.fromHex("#8F8574")
-- arte grande de los premios (kit v4)
local ARTE = {
	cofre = "rbxassetid://70623769110937",
	corazon = "rbxassetid://79663953274718",
	nota = "rbxassetid://131761636344588",
	linea = "rbxassetid://73394966828670",
	rayos = "rbxassetid://116696754454443",
}

local abierto = nil -- { raiz, blur, cons }

local function tw(o, t, props, estilo, dir)
	local x = TweenService:Create(o, TweenInfo.new(t, estilo or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
	x:Play()
	return x
end

local function img(padre, imagen, x, y, w, h, z)
	local o = Instance.new("ImageLabel")
	o.BackgroundTransparency = 1
	o.Image = imagen or ""
	o.ScaleType = Enum.ScaleType.Fit
	o.AnchorPoint = Vector2.new(0.5, 0.5)
	o.Position = UDim2.fromOffset(x, y)
	o.Size = UDim2.fromOffset(w, h)
	o.ZIndex = z or 3
	o.Parent = padre
	return o
end

local function texto(padre, s, x, y, w, h, tam, peso, col, z)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Text = s
	t.FontFace = Font.new(NUNITO, peso or Enum.FontWeight.SemiBold)
	t.TextSize = tam
	t.TextColor3 = col or NEUTRO
	t.AnchorPoint = Vector2.new(0.5, 0.5)
	t.Position = UDim2.fromOffset(x, y)
	t.Size = UDim2.fromOffset(w, h)
	t.TextWrapped = true
	t.ZIndex = z or 4
	t.Parent = padre
	return t
end

local function rot(padre, s, x, y, alto, estilo, z, maxAncho)
	local f = BT.crear(padre, s, { alto = alto, estilo = estilo or "crema", alin = "centro", pos = UDim2.fromOffset(x, y), maxAncho = maxAncho })
	f.ZIndex = z or 4
	return f
end

local function sonar(id, vol)
	if not id then
		return
	end
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = vol or 0.5
	s.Parent = SoundService
	s:Play()
	s.Ended:Connect(function()
		s:Destroy()
	end)
	task.delay(6, function()
		if s.Parent then
			s:Destroy()
		end
	end)
end

local function miles(n)
	local s = tostring(math.floor(n or 0)):reverse():gsub("(%d%d%d)", "%1 "):reverse()
	return (s:gsub("^ ", ""))
end

local function duracion(seg)
	seg = math.max(0, math.floor(seg))
	local h = math.floor(seg / 3600)
	local m = math.floor((seg % 3600) / 60)
	if h > 0 then
		return string.format("%d h %d min", h, m)
	end
	return string.format("%d min", math.max(1, m))
end

-- un botón de imagen con sus tres estados
local function boton(padre, base, x, y, w, h, z)
	local b = Instance.new("ImageButton")
	b.Name = base
	b.BackgroundTransparency = 1
	b.AutoButtonColor = false
	b.Image = I[base .. "_normal"] or ""
	b.ScaleType = Enum.ScaleType.Fit
	b.AnchorPoint = Vector2.new(0.5, 0.5)
	b.Position = UDim2.fromOffset(x, y)
	b.Size = UDim2.fromOffset(w, h)
	b.ZIndex = z or 4
	b.Parent = padre
	local esc = Instance.new("UIScale")
	esc.Parent = b
	local apagado = false
	b.InputBegan:Connect(function(i)
		if apagado then
			return
		end
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			b.Image = I[base .. "_presionado"] or b.Image
			esc.Scale = 0.97
		end
	end)
	b.InputEnded:Connect(function(i)
		if apagado then
			return
		end
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			b.Image = I[base .. "_normal"] or b.Image
			esc.Scale = 1
		end
	end)
	local api = {}
	function api.activo(si)
		apagado = not si
		b.Active = si
		b.AutoButtonColor = false
		b.Image = I[base .. (si and "_normal" or "_desactivado")] or b.Image
		esc.Scale = 1
	end
	api.b = b
	return api
end

function RV.cerrar()
	local a = abierto
	if not a then
		return
	end
	abierto = nil
	for _, c in ipairs(a.cons) do
		c:Disconnect()
	end
	if a.blur then
		local bl = a.blur
		tw(bl, 0.2, { Size = 0 })
		task.delay(0.22, function()
			bl:Destroy()
		end)
	end
	a.raiz:Destroy()
	if a.alCerrar then
		a.alCerrar()
	end
end

function RV.abierto()
	return abierto ~= nil
end

function RV.abrir(gui, deps)
	deps = deps or {}
	if abierto then
		return
	end
	local Remotes = Modules:WaitForChild("Remotes")
	local player = Players.LocalPlayer

	local raiz = Instance.new("Frame")
	raiz.Name = "RuletaV5"
	raiz.BackgroundTransparency = 1
	raiz.Size = UDim2.fromScale(1, 1)
	raiz.ZIndex = 50
	raiz.Parent = gui
	local velo = Instance.new("Frame")
	velo.Name = "Velo"
	velo.BackgroundColor3 = Color3.fromHex("#0E0D14")
	velo.BackgroundTransparency = 1
	velo.BorderSizePixel = 0
	velo.Size = UDim2.fromScale(1, 1)
	velo.Active = true
	velo.Parent = raiz
	tw(velo, 0.35, { BackgroundTransparency = 0.22 })
	local blur = Instance.new("BlurEffect")
	blur.Name = "RuletaV5Blur"
	blur.Size = 0
	blur.Parent = Lighting
	tw(blur, 0.35, { Size = 16 })
	local cons = {}
	abierto = { raiz = raiz, blur = blur, cons = cons, alCerrar = deps.alCerrar }

	local m = Instance.new("Frame")
	m.Name = "Marco"
	m.BackgroundTransparency = 1
	m.AnchorPoint = Vector2.new(0.5, 0.5)
	m.Position = UDim2.fromScale(0.5, 0.5)
	m.Size = UDim2.fromOffset(1920, 1080)
	m.ZIndex = 2
	m.Parent = raiz
	local esc = Instance.new("UIScale")
	esc.Parent = m
	local function ajustar()
		local s = raiz.AbsoluteSize
		if s.X > 0 then
			esc.Scale = math.min(s.X / 1920, s.Y / 1080)
		end
	end
	table.insert(cons, raiz:GetPropertyChangedSignal("AbsoluteSize"):Connect(ajustar))
	ajustar()

	-- cabecera
	rot(m, "RULETA DEL RITMO", 720, 100, 80, "crema", 4, 900)
	texto(m, string.format("Un giro gratis al día y hasta %d más con notas. Si en %d giros no sale el cofre, el siguiente es tuyo.", Ruleta.PAGADOS_DIA, Ruleta.SEGURO), 720, 155, 1000, 40, 26, Enum.FontWeight.SemiBold, NEUTRO)
	-- saldos: notas y corazones, de verdad (los atributos del servidor).
	-- Mientras gira se quedan quietos: si no, destapan el premio antes de
	-- que pare la rueda.
	local congelar = false
	local saldos = {}
	local function pintarSaldos()
		for _, s in ipairs(saldos) do
			BT.cambiar(s.n, miles(player:GetAttribute(s.atributo) or 0))
		end
	end
	local function chip(x, icono, atributo)
		local c = img(m, I.r_chip, x, 78, 228, 66, 3)
		c.ScaleType = Enum.ScaleType.Slice
		c.SliceCenter = Rect.new(40, 37, 222, 39)
		img(m, icono, x - 78, 78, 40, 40, 4)
		local n = rot(m, miles(player:GetAttribute(atributo) or 0), x + 16, 78, 34, "crema", 5, 140)
		table.insert(saldos, { n = n, atributo = atributo })
		table.insert(cons, player:GetAttributeChangedSignal(atributo):Connect(function()
			if not congelar then
				BT.cambiar(n, miles(player:GetAttribute(atributo) or 0))
			end
		end))
	end
	chip(1440, I.pi_ic_nota, "Notas")
	chip(1680, I.rp_premio_vida_crema, "Hearts")
	local cerrar = Instance.new("ImageButton")
	cerrar.Name = "Cerrar"
	cerrar.BackgroundTransparency = 1
	cerrar.Image = I.r_boton_cerrar or ""
	cerrar.AnchorPoint = Vector2.new(0.5, 0.5)
	cerrar.Position = UDim2.fromOffset(1850, 78)
	cerrar.Size = UDim2.fromOffset(96, 96)
	cerrar.ZIndex = 5
	cerrar.Parent = m

	-- LA RUEDA (D = tamaño del aro)
	local D, CX, CY = 840, 720, 600
	local halo = img(m, I.r_halo, CX, CY, D * 1.45, D * 1.45, 2)
	halo.ImageTransparency = 0.2
	local rueda = img(m, I.r_rueda_base, CX, CY, D * 0.776, D * 0.776, 3)
	rueda.Name = "Rueda"
	local RD = D * 0.776
	local resaltado = img(rueda, I.r_resaltado, RD / 2, RD / 2, RD, RD, 4)
	resaltado.ImageTransparency = 1
	for i, p in ipairs(Ruleta.PREMIOS) do
		local a = math.rad((i - 1) * 45)
		local claro = (i % 2 == 1) -- 1, 3, 5, 7: pergamino; 2, 4, 6: madera; 8: vino
		local estilo = claro and "tinta" or "crema"
		local ic = img(rueda, I["rp_premio_" .. p.icono .. (claro and "" or "_crema")], RD / 2 + math.sin(a) * RD * 0.335, RD / 2 - math.cos(a) * RD * 0.335, 96, 96, 5)
		ic.Rotation = (i - 1) * 45
		local t = rot(rueda, p.texto, RD / 2 + math.sin(a) * RD * 0.205, RD / 2 - math.cos(a) * RD * 0.205, p.texto == "COFRE" and 34 or (#p.texto > 4 and 30 or 40), estilo, 5, 120)
		t.Rotation = (i - 1) * 45
	end
	img(m, I.r_marco, CX, CY, D, D, 6)
	local lucesA = img(m, I.r_luces_a, CX, CY, D, D, 7)
	local lucesB = img(m, I.r_luces_b, CX, CY, D, D, 7)
	img(m, I.r_centro, CX, CY, D * 0.22, D * 0.22, 8)
	local PH = D * 0.13
	local puntero = img(m, I.r_puntero, CX, CY - D * 0.388, PH * 202 / 390, PH, 9)
	puntero.AnchorPoint = Vector2.new(0.5, 0.27)

	-- LA COLUMNA: premio seguro y GIRAR
	local RX = 1480
	rot(m, "PREMIO SEGURO", RX, 330, 52, "crema", 4)
	local cuenta = texto(m, "", RX, 382, 600, 36, 30, Enum.FontWeight.SemiBold, NEUTRO)
	img(m, I.rp_premio_cofre_crema, RX, 470, 112, 112, 4)
	local BW, BH = 420, 47
	local barra = img(m, I.r_progreso_marco, RX, 572, BW, BH, 4)
	barra.ScaleType = Enum.ScaleType.Stretch
	local clip = Instance.new("Frame")
	clip.BackgroundTransparency = 1
	clip.ClipsDescendants = true
	clip.AnchorPoint = Vector2.new(0, 0.5)
	clip.Position = UDim2.fromOffset(RX - BW / 2, 572)
	clip.Size = UDim2.fromOffset(0, BH)
	clip.ZIndex = 5
	clip.Parent = m
	local relleno = img(clip, I.r_progreso_relleno, BW / 2, BH / 2, BW, BH, 5)
	relleno.ScaleType = Enum.ScaleType.Stretch
	local cabeza = img(m, I.r_progreso_cabeza, RX - BW / 2, 572, 30, 30, 6)
	local girar = boton(m, "r_boton_girar", RX, 715, 480, 164, 5)
	girar.b.Name = "Boton_Girar"
	local nota = texto(m, "", RX, 812, 640, 36, 28, Enum.FontWeight.SemiBold, NEUTRO)

	local estado = { puede = false, seguro = 0, falta = 0 }
	local girando = false
	local function pintar(e)
		estado = e or estado
		local seguro = estado.seguro or 0
		cuenta.Text = string.format("%d de %d giros", seguro, Ruleta.SEGURO)
		local INI, FIN = 22 / 540, 1 - 22 / 540
		local f = INI + (FIN - INI) * math.clamp(seguro / Ruleta.SEGURO, 0, 1)
		tw(clip, 0.4, { Size = UDim2.fromOffset(BW * f, BH) })
		tw(cabeza, 0.4, { Position = UDim2.fromOffset(RX - BW / 2 + BW * f, 572) })
		if girando then
			return
		end
		-- (18/11/2026) después del gratis, giros con notas (Ruleta.PRECIO)
		local pagables = estado.pagables or 0
		girar.activo(estado.puede == true or pagables > 0)
		if estado.puede then
			nota.Text = seguro >= Ruleta.SEGURO - 1 and "¡Este giro es el cofre!" or "1 giro gratis disponible"
		elseif pagables > 0 then
			nota.Text = string.format("Otro giro: ♪ %d · te quedan %d hoy", estado.precio or Ruleta.PRECIO, pagables)
		else
			nota.Text = "Próximo giro gratis en " .. duracion(estado.falta or 0)
		end
	end
	girar.activo(false)
	nota.Text = "Mirando tu giro…"
	task.spawn(function()
		local ok, e = pcall(function()
			return Remotes:WaitForChild("GetRuleta"):InvokeServer()
		end)
		if ok and typeof(e) == "table" and abierto and abierto.raiz == raiz then
			pintar(e)
		elseif abierto and abierto.raiz == raiz then
			nota.Text = "No se pudo mirar tu giro. Prueba otra vez."
		end
	end)
	-- la cuenta atrás del próximo giro, al minuto
	task.spawn(function()
		while abierto and abierto.raiz == raiz do
			task.wait(30)
			if not girando and not estado.puede and estado.falta then
				estado.falta = math.max(0, estado.falta - 30)
				if estado.falta <= 0 then
					estado.puede = true
				end
				pintar()
			end
		end
	end)

	-- las bombillas: suaves en reposo, deprisa al girar
	local t0 = os.clock()
	local vel = 1
	local ultimoSeg = nil
	table.insert(cons, RunService.RenderStepped:Connect(function(dt)
		local t = os.clock() - t0
		local fase = 0.5 + 0.5 * math.sin(t * math.pi * 2 / (girando and 0.25 or 1.6))
		lucesA.ImageTransparency = 0.15 + 0.7 * fase
		lucesB.ImageTransparency = 0.15 + 0.7 * (1 - fase)
		halo.Rotation += dt * 4 * vel
		-- el tic del puntero en cada segmento
		local seg = math.floor((math.abs(rueda.Rotation) + 22.5) / 45)
		if girando and ultimoSeg and seg ~= ultimoSeg then
			puntero.Rotation = 14
			tw(puntero, 0.12, { Rotation = 0 }, Enum.EasingStyle.Back)
			sonar(Config.sounds.uiHover, 0.25)
		end
		ultimoSeg = seg
	end))

	-- la tarjeta del premio
	local function tarjeta(e)
		local premio = e.premio or {}
		local p = Ruleta.PREMIOS[premio.k or 1] or Ruleta.PREMIOS[1]
		local capaP = Instance.new("Frame")
		capaP.Name = "Premio"
		capaP.BackgroundColor3 = Color3.fromHex("#0E0D14")
		capaP.BackgroundTransparency = 1
		capaP.BorderSizePixel = 0
		capaP.Size = UDim2.fromScale(1, 1)
		capaP.Active = true
		capaP.ZIndex = 60
		capaP.Parent = raiz
		tw(capaP, 0.3, { BackgroundTransparency = 0.13 })
		local pm = Instance.new("Frame")
		pm.BackgroundTransparency = 1
		pm.AnchorPoint = Vector2.new(0.5, 0.5)
		pm.Position = UDim2.fromScale(0.5, 0.5)
		pm.Size = UDim2.fromOffset(1920, 1080)
		pm.ZIndex = 61
		pm.Parent = capaP
		local pesc = Instance.new("UIScale")
		pesc.Scale = esc.Scale
		pesc.Parent = pm
		local rayos = img(pm, ARTE.rayos, 960, 430, 900, 900, 61)
		rayos.ImageTransparency = 0.35
		table.insert(cons, RunService.RenderStepped:Connect(function(dt)
			rayos.Rotation += dt * 8
		end))
		local arte, titulo, detalle
		if p.tipo == "cofre" then
			arte = ARTE.cofre
			titulo = "¡COFRE GRANDE!"
			detalle = premio.diseno and ("Dentro: un diseño nuevo, " .. (premio.disenoNombre or "") .. ". Ya es tuyo en la tienda.")
				or string.format("Dentro: %s notas", miles(premio.notas or p.n))
		elseif p.tipo == "corazones" then
			arte = ARTE.corazon
			local n = premio.corazones or p.n
			titulo = n == 1 and "+1 CORAZÓN" or string.format("+%d CORAZONES", n)
			detalle = "Para continuar desde el último punto si caes"
			if (premio.notas or 0) > 0 then
				titulo = string.format("+%s NOTAS", miles(premio.notas))
				detalle = "Tus corazones estaban llenos: te los damos en notas"
			end
		elseif p.tipo == "x2" then
			arte = I.rp_premio_x2_crema
			titulo = "NOTAS X2"
			detalle = string.format("Durante %d minutos, todo lo que ganes jugando vale el doble", math.floor((premio.segundos or p.segundos) / 60))
		else
			arte = ARTE.nota
			titulo = string.format("+%s NOTAS", miles(premio.notas or p.n))
			detalle = "Úsalas en la tienda de líneas y personajes"
		end
		local o = img(pm, arte, 960, 430, 420, 420, 62)
		local oe = Instance.new("UIScale")
		oe.Scale = 0.6
		oe.Parent = o
		tw(oe, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
		-- el premio, en latón (la regla de la tipografía v5)
		local tt = rot(pm, titulo, 960, 720, 66, "laton", 62, 1400)
		local dd = texto(pm, detalle, 960, 782, 1200, 40, 30, Enum.FontWeight.SemiBold, NEUTRO, 62)
		dd.TextTransparency = 1
		task.delay(0.2, function()
			tw(dd, 0.3, { TextTransparency = 0 })
		end)
		local _ = tt
		local rec = boton(pm, "r_boton_reclamar", 960, 900, 480, 164, 62)
		rec.b.Name = "Boton_Reclamar"
		sonar(Config.sounds.reward, 0.6)
		rec.b.Activated:Connect(function()
			sonar(Config.sounds.uiClick, 0.5)
			tw(capaP, 0.2, { BackgroundTransparency = 1 })
			capaP:Destroy()
			resaltado.ImageTransparency = 1
			girando = false
			congelar = false
			pintarSaldos()
			pintar(e)
			if deps.alGanar then
				deps.alGanar(e)
			end
		end)
	end

	girar.b.Activated:Connect(function()
		if girando or not (estado.puede or (estado.pagables or 0) > 0) then
			return
		end
		local pagar = not estado.puede
		girando = true
		congelar = true
		girar.activo(false)
		nota.Text = pagar and string.format("¡Gira, gira! (♪ %d)", estado.precio or Ruleta.PRECIO) or "¡Gira, gira!"
		sonar(Config.sounds.uiClick, 0.5)
		local ok, e = pcall(function()
			return Remotes:WaitForChild("SpinRuleta"):InvokeServer(pagar)
		end)
		if not ok or typeof(e) ~= "table" or not e.ok then
			girando = false
			congelar = false
			pintarSaldos()
			pintar(typeof(e) == "table" and e or nil)
			if not ok then
				nota.Text = "No se pudo girar. Prueba otra vez."
			elseif pagar then
				nota.Text = string.format("Te faltan notas: el giro cuesta ♪ %d", estado.precio or Ruleta.PRECIO)
			end
			return
		end
		local k = (e.premio and e.premio.k) or 1
		local jitter = math.random(-15, 15)
		rueda.Rotation = rueda.Rotation % 360
		local destino = -(5 * 360 + (k - 1) * 45) + jitter
		vel = 6
		local giro = tw(rueda, 4.6, { Rotation = destino }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		giro.Completed:Wait()
		vel = 1
		if not (abierto and abierto.raiz == raiz) then
			return
		end
		-- el resaltado sobre el segmento ganador (relativo a la rueda)
		resaltado.Rotation = (k - 1) * 45
		for _ = 1, 2 do
			tw(resaltado, 0.2, { ImageTransparency = 0 }, Enum.EasingStyle.Sine)
			task.wait(0.2)
			tw(resaltado, 0.2, { ImageTransparency = 0.5 }, Enum.EasingStyle.Sine)
			task.wait(0.2)
		end
		resaltado.ImageTransparency = 0
		if abierto and abierto.raiz == raiz then
			tarjeta(e)
		end
	end)
	cerrar.Activated:Connect(function()
		if girando then
			return -- que no se pierda el premio a medio giro
		end
		RV.cerrar()
	end)
	sonar(Config.sounds.uiOpen, 0.4)
	return raiz
end

--[[
	El botón de la plaza: una ruedita quieta (aro, rueda y puntero de la
	ruleta) a la derecha, debajo del Cofre de las Ofertas. Dice "¡GIRO
	GRATIS!" cuando hay uno. Devuelve { refrescar() }.
]]
function RV.botonPlaza(parent, alPulsar)
	local Remotes = Modules:WaitForChild("Remotes")
	local b = Instance.new("TextButton")
	b.Name = "RuletaButton"
	b.Text = ""
	b.AutoButtonColor = false
	b.BackgroundTransparency = 1
	b.AnchorPoint = Vector2.new(1, 0)
	b.Position = UDim2.new(1, -18, 0, 300)
	b.Size = UDim2.fromOffset(150, 168)
	b.ZIndex = 3
	b.Parent = parent
	local esc = Instance.new("UIScale")
	esc.Parent = b
	local D = 128
	img(b, I.r_rueda_base, 75, 66, D * 0.776, D * 0.776, 4)
	img(b, I.r_marco, 75, 66, D, D, 5)
	img(b, I.r_centro, 75, 66, D * 0.22, D * 0.22, 6)
	local pt = img(b, I.r_puntero, 75, 66 - D * 0.388, D * 0.16 * 202 / 390, D * 0.16, 7)
	pt.AnchorPoint = Vector2.new(0.5, 0.27)
	local etiqueta = rot(b, "RULETA", 75, 146, 24, "crema", 8, 150)
	local hay = false
	-- se coloca debajo del botón de las Ofertas (si está) y escala como él
	local function colocar()
		local cam = workspace.CurrentCamera
		local v = cam and cam.ViewportSize or Vector2.new(1280, 720)
		esc.Scale = 0.8 * math.clamp(math.min(v.X / 1280, v.Y / 720), 0.6, 1)
		local of = parent:FindFirstChild("OffersButton")
		if of and of.Visible then
			local top = of.AbsolutePosition.Y - parent.AbsolutePosition.Y + of.AbsoluteSize.Y + 12
			b.Position = UDim2.new(1, -18, 0, top)
		end
	end
	colocar()
	task.delay(1, colocar)
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(colocar)
	end
	local of = parent:FindFirstChild("OffersButton")
	if of then
		of:GetPropertyChangedSignal("AbsoluteSize"):Connect(colocar)
		of:GetPropertyChangedSignal("AbsolutePosition"):Connect(colocar)
	end
	b.MouseEnter:Connect(function()
		tw(esc, 0.15, { Scale = esc.Scale * 1.05 })
	end)
	b.MouseLeave:Connect(colocar)
	b.Activated:Connect(function()
		sonar(Config.sounds.uiClick, 0.5)
		if alPulsar then
			alPulsar()
		end
	end)
	local api = {}
	function api.refrescar()
		task.spawn(function()
			local ok, e = pcall(function()
				return Remotes:WaitForChild("GetRuleta"):InvokeServer()
			end)
			if ok and typeof(e) == "table" then
				hay = e.puede == true
				BT.cambiar(etiqueta, hay and "¡GIRO GRATIS!" or "RULETA")
			end
		end)
	end
	function api.hay()
		return hay
	end
	api.boton = b
	api.refrescar()
	return api
end

return RV
