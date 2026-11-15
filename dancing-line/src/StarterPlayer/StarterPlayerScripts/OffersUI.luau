--[[
	LAS OFERTAS, QUINTA VERSIÓN (15/11/2026): el diseño "ofertas-ui-v2" del
	dueño (assets/ofertas-ui-v2: diseno-ofertas-v2.md, mockups, piezas y
	arte), "y bien aplicado respecto a nuestros datos reales".

	Antes era un panel lateral fijo (se leía como una lista). Ahora:
	  - EL COFRE DEL RITMO, arriba a la derecha del HUD: un cofre sobre un
	    disco de madera con aro de oro, su cinta "OFERTAS" y el tiempo que
	    falta. Rebota suave con el pulso del lobby (Lobby.BEAT_BPM). Si hay
	    una tanda que aún no has visto: la tapa entreabierta, rayos, el halo
	    que respira tres veces, el sello con cuántas hay y "¡Oferta nueva!"
	    (una vez por tanda). Con menos de 1 h, cinta y reloj en oro (sin
	    rojo y sin parpadeo).
	  - LA PANTALLA DE OFERTAS, que crece desde el cofre: velo y desenfoque,
	    la viga con el letrero OFERTAS que cae y se balancea, el HÉROE bajo
	    el foco (la primera de Robux de la tanda: su arte, rayos que giran,
	    pedestal, el sello de cera con el extra, la cinta con su nombre, la
	    etiqueta "CAMBIAN EN" y el ÚNICO botón dorado), la TARJETA DE ARCO
	    (la segunda de Robux), el TICKET del regalo diario (es el cofre
	    diario de verdad: ClaimChest) y la REPISA "CON NOTAS" con los tres
	    diseños rebajados de pie y sus etiquetas de precio colgando.

	Todo sale de lo real (Offers.current: igual para todos, cambia cada 6 h;
	precios de Premium y, si Roblox responde, de GetProductInfo). Lo que no
	tenemos de verdad NO se enseña: ni precio "antes" (no hay producto
	normal con el que comparar), ni la vitrina de edición limitada (no hay
	stock real), ni el pack inicial.

	OffersUI.start(parent, deps): deps = { UI, Skins, Offers, owns(skin),
	bought(result, skin), toast(text), avoid = { frames }, bpm,
	openPremium(tab), openChest(), theme() }. Devuelve { panel, rebuild,
	open, close }.
]]

local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local Config = require(Modules:WaitForChild("Config"))
local Premium = require(Modules:WaitForChild("Premium"))
local UISkin = require(script.Parent:WaitForChild("UISkin"))
local LineLook = require(script.Parent:WaitForChild("LineLook"))

local OffersUI = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

-- Las piezas del paquete, subidas a Roblox (assets/ofertas-ui-v2/ids_roblox.json).
local IMG = {
	boton_disco = 111768781932553, boton_disco_presionado = 111628372444027, boton_halo = 132521783776561,
	boton_rayos = 123731423184629, cinta_verde = 97579063436878, cinta_oro = 110275623217778,
	chip_tiempo = 117818979520385, chip_tiempo_urgente = 90969350982505, velo = 101567510830650,
	viga = 109003344396681, foco = 96133228254304, rayos_heroe = 116696754454443, charco_luz = 79116361987906,
	mota = 106858271224259, destello = 108311547062989, etiqueta_tiempo = 105790834662553,
	etiqueta_tiempo_urgente = 86905773607611, etiqueta_precio = 113214268478283, ticket = 139606167088817,
	tarjeta_arco = 107171395807306, letrero_peq = 83255443571643, sello_tinta_verde = 119527507098083,
	sello_tinta_rojo = 110329548672116, arte_bolsa_notas = 98872979403026, arte_caja_notas = 119201821751707,
	arte_cartel = 90605675600837, arte_cofre_cerrado = 120853170864545, arte_cofre_entreabierto = 74180245055076,
	arte_pedestal = 114933162406333, arte_pocion_x2 = 88552434979774, arte_regalo = 118614268492269,
	arte_sello_cera = 84555539437072, arte_moneda_nota = 90871820858609, arte_estante = 79327631179232,
	cinta_roja = 78471602855618,
}
local function id(name)
	return "rbxassetid://" .. tostring(IMG[name] or 0)
end
OffersUI.IMG = IMG

-- Colores del paquete.
local COL = {
	texto1 = rgb(244, 230, 204), texto2 = rgb(196, 174, 144), texto3 = rgb(140, 120, 100),
	oro = rgb(226, 176, 74), oroClaro = rgb(246, 213, 138), oroOscuro = rgb(168, 122, 34),
	oscuro = rgb(42, 29, 21), tinta = rgb(58, 36, 20), tintaSuave = rgb(122, 84, 50),
	verde = rgb(94, 154, 75), verdeTinta = rgb(47, 107, 58), cera = rgb(184, 50, 58), descuento = rgb(176, 96, 30),
}
local TITLE = Font.new("rbxasset://fonts/families/FredokaOne.json")
local BODY = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Medium)
local BOLD = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold)
local ROBUX = utf8.char(0xE002)

-- Las medidas de las maquetas (px de un diseño de 1920x1080).
local BOTON = {
	HIT = { 1676, 150, 240, 262 }, HALO = { 1616, 100, 360, 360 }, RAYOS = { 1586, 70, 420, 420 },
	DISCO = { 1704, 178, 184, 184 }, COFRE = { 1720, 170, 152, 150 }, CINTA = { 1662, 318, 268, 56 },
	TIEMPO = { 1740, 376, 112, 36 }, CONTADOR = { 1848, 160, 60, 60 }, AVISO = { 1430, 214, 232, 60 },
}
local PANT = {
	CARTEL = { 690, 0, 540, 309 }, TITULO = { 690, 150, 540, 110 }, CERRAR = { 1772, 72, 104, 104 },
	SALDO = { 1440, 88, 300, 72 }, FOCO = { 290, 40, 700, 880 }, RAYOS = { 190, 90, 900, 900 },
	PEDESTAL = { 330, 630, 620, 304 }, CHARCO = { 420, 640, 440, 110 }, ARTE = { 410, 236, 460, 460 },
	SELLO = { 800, 250, 190, 190 }, CINTA = { 330, 762, 620, 82 }, DETALLE = { 330, 846, 620, 32 },
	ETIQUETA = { 214, 856, 220, 156 }, COMPRAR = { 490, 892, 300, 104 },
	ARCO = { 1110, 190, 300, 520 }, ARCO_ARTE = { 1160, 222, 200, 240 }, ARCO_SELLO = { 1306, 200, 104, 104 },
	ARCO_TITULO = { 1110, 480, 300, 48 }, ARCO_DETALLE = { 1110, 528, 300, 30 }, ARCO_BOTON = { 1150, 598, 220, 72 },
	-- (sin vitrina de edición limitada, el ticket baja al centro de su columna)
	TICKET = { 1450, 300, 408, 218 }, TICKET_ROT = -5,
	ESTANTE = { 1110, 836, 730, 130 }, LETRERO = { 1124, 784, 196, 58 },
	REPISA = { { 1350, 709, 140, 160, 1420 }, { 1505, 756, 170, 115, 1590 }, { 1705, 704, 110, 165, 1760 } },
	REPISA_TAG_Y = 906,
}
-- El HUD del juego va a ~0,62 del tamaño de las maquetas (sus pastillas de 80 px son las de 128 de la maqueta).
local HUD_K = 0.62

local function thousands(n)
	local out = tostring(math.floor(n)):reverse():gsub("(%d%d%d)", "%1."):reverse()
	return (out:gsub("^%.", ""))
end
local function clockText(seconds)
	seconds = math.max(0, math.floor(seconds))
	local h, m, s = math.floor(seconds / 3600), math.floor(seconds % 3600 / 60), seconds % 60
	if h > 0 then
		return string.format("%d h %02d min", h, m)
	end
	return string.format("%d:%02d", m, s)
end
local ACCENTS = { ["á"] = "Á", ["é"] = "É", ["í"] = "Í", ["ó"] = "Ó", ["ú"] = "Ú", ["ñ"] = "Ñ" }
local function upper(s)
	return (string.upper(s):gsub("[\195][\128-\191]", function(c)
		return ACCENTS[c] or c
	end))
end

local function tween(o, t, goal, style, dir, delay)
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out, 0, false, delay or 0), goal)
	tw:Play()
	return tw
end

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do
		(o :: any)[k] = v
	end
	if parent then
		o.Parent = parent
	end
	return o
end

local function rect(r)
	return UDim2.fromOffset(r[1], r[2]), UDim2.fromOffset(r[3], r[4])
end

-- Una imagen del paquete en un rectángulo de diseño (relativo a `origin`).
local function pic(parent, name, r, props, origin)
	local o = origin or { 0, 0 }
	local img = new("ImageLabel", {
		Name = props and props.name or name, BackgroundTransparency = 1, Image = id(name),
		ScaleType = Enum.ScaleType.Fit,
		Position = UDim2.fromOffset(r[1] - o[1], r[2] - o[2]), Size = UDim2.fromOffset(r[3], r[4]),
		ZIndex = props and props.z or 1,
	}, parent)
	if props then
		for k, v in pairs(props) do
			if k ~= "name" and k ~= "z" then
				(img :: any)[k] = v
			end
		end
	end
	return img
end

local function text(parent, str, size, font, color, props)
	local l = new("TextLabel", {
		BackgroundTransparency = 1, Text = str, TextSize = size, FontFace = font or BODY, TextColor3 = color or COL.texto1,
		TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center,
		Size = UDim2.fromScale(1, 1), ZIndex = 3,
	}, parent)
	for k, v in pairs(props or {}) do
		(l :: any)[k] = v
	end
	return l
end

-- Un diseño de notas en 3D (como en la tienda): la línea en zigzag, el
-- adorno sobre su cubo, o la foto del personaje.
local function picture(holder, skin, Skins, theme)
	local sheet = Config.figureSheet
	if skin.figure and sheet and sheet.image and sheet.image ~= "" then
		local index = 0
		for k, fig in ipairs(Skins.FIGURES) do
			if fig[1] == skin.figure then
				index = k - 1
			end
		end
		local cols, cell = sheet.columns or 6, sheet.cell or Vector2.new(168, 165)
		local img = new("ImageLabel", {
			BackgroundTransparency = 1, Image = sheet.image, ScaleType = Enum.ScaleType.Fit, ZIndex = 3,
			ImageRectOffset = Vector2.new((index % cols) * cell.X, math.floor(index / cols) * cell.Y),
			ImageRectSize = sheet.crop or cell, Size = UDim2.fromScale(1, 1),
		}, holder)
		new("UICorner", { CornerRadius = UDim.new(0, 14) }, img)
		new("UIStroke", { Color = COL.oroOscuro, Thickness = 3 }, img)
		return
	end
	local vf = new("ViewportFrame", {
		BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 3,
		Ambient = rgb(186, 176, 166), LightColor = rgb(255, 246, 230), LightDirection = Vector3.new(-0.5, -1, 0.5),
	}, holder)
	local model = Instance.new("Model")
	local kind = Skins.kindOf(skin)
	local def = kind == "head" and skin.deco and LineLook.DECOS[skin.deco]
	if def then
		pcall(def.build, model, rgb(232, 87, 74))
		local cube = new("Part", { Anchored = true, Size = Vector3.new(2.8, 2.8, 2.8), CFrame = CFrame.new(0, -0.1, 0), Color = rgb(232, 87, 74), Material = Enum.Material.SmoothPlastic }, model)
		local _ = cube
	elseif kind == "line" then
		-- de pie: una "escalera" de la línea, como un trofeo sobre la repisa
		local steps = { Vector3.new(0, 0, 0), Vector3.new(1.3, 0, 0), Vector3.new(1.3, 1.3, 0), Vector3.new(2.6, 1.3, 0), Vector3.new(2.6, 2.6, 0), Vector3.new(3.9, 2.6, 0), Vector3.new(3.9, 3.9, 0) }
		for i, p in ipairs(steps) do
			local c = new("Part", { Anchored = true, Size = Vector3.one * 1.3, CFrame = CFrame.new(p) }, model)
			pcall(Skins.apply, c, skin, theme, i)
		end
	else
		text(holder, skin.icon or "✨", 60, TITLE, COL.oroClaro)
		vf:Destroy()
		return
	end
	model.Parent = vf
	local cam = new("Camera", { FieldOfView = 30 }, vf)
	vf.CurrentCamera = cam
	local cf, size = model:GetBoundingBox()
	local dist = size.Magnitude * 1.5 + 1
	cam.CFrame = CFrame.lookAt(cf.Position + Vector3.new(0.45, 0.3, -0.85).Unit * dist, cf.Position)
end

-- El arte del héroe según el producto real.
local function artOf(p)
	if p.boost then
		return "arte_pocion_x2", p.key == "luck" and rgb(176, 255, 196) or nil
	end
	if (p.notas or 0) >= 1500 then
		return "arte_caja_notas"
	end
	return "arte_bolsa_notas"
end

local function offerTexts(offer)
	local p = offer.product
	local pct = string.format("+%d %%", math.floor(offer.bonus * 100 + 0.5))
	if offer.kind == "time" then
		local mins = math.floor((p.seconds or 0) / 60)
		return pct, "TIEMPO", string.format("%d min en vez de %d", math.floor(mins * (1 + offer.bonus) + 0.5), mins)
	end
	local gift = math.floor((p.notas or 0) * offer.bonus + 0.5)
	return pct, "NOTAS", string.format("%s + %s de regalo", thousands(p.notas or 0), thousands(gift))
end

-- El precio de verdad de un producto (Roblox), o el de Premium mientras llega.
local priceCache = {}
local function realPrice(p, cb)
	if (p.id or 0) == 0 then
		cb(nil)
		return
	end
	if priceCache[p.id] then
		cb(priceCache[p.id])
		return
	end
	cb(p.price)
	task.spawn(function()
		local ok, info = pcall(function()
			return MarketplaceService:GetProductInfo(p.id, Enum.InfoType.Product)
		end)
		if ok and info and typeof(info.PriceInRobux) == "number" then
			priceCache[p.id] = info.PriceInRobux
			cb(info.PriceInRobux)
		end
	end)
end

function OffersUI.start(parent, deps)
	local UI, Skins, Offers = deps.UI, deps.Skins, deps.Offers
	local player = Players.LocalPlayer
	local gui = parent:FindFirstAncestorOfClass("ScreenGui") or parent
	local api = {}
	local seenSlot = nil
	local isOpen = false

	--------------------------------------------------------------------
	-- EL COFRE DEL RITMO (el botón del HUD)
	--------------------------------------------------------------------
	local H = BOTON.HIT
	local root = new("TextButton", {
		Name = "OffersButton", Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 96), Size = UDim2.fromOffset(H[3], H[4]),
	}, parent)
	local rootScale = new("UIScale", {}, root)
	local function fitButton()
		local cam = workspace.CurrentCamera
		local v = cam and cam.ViewportSize or Vector2.new(1280, 720)
		rootScale.Scale = HUD_K * math.clamp(math.min(v.X / 1280, v.Y / 720), 0.6, 1)
	end
	fitButton()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitButton)
	end
	local O = { H[1], H[2] }
	local halo = pic(root, "boton_halo", BOTON.HALO, { z = 1, ImageTransparency = 0.35 }, O)
	local rays = pic(root, "boton_rayos", BOTON.RAYOS, { z = 1, Visible = false }, O)
	local disc = pic(root, "boton_disco", BOTON.DISCO, { z = 2 }, O)
	local chest = pic(root, "arte_cofre_cerrado", BOTON.COFRE, { z = 3, name = "Chest" }, O)
	local chestScale = new("UIScale", {}, chest)
	local ribbon = pic(root, "cinta_verde", BOTON.CINTA, { z = 4, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(52, 24, 236, 44) }, O)
	text(ribbon, "OFERTAS", 30, TITLE, COL.texto1, { Size = UDim2.new(1, -60, 1, -10), Position = UDim2.fromOffset(30, 2), ZIndex = 5 })
	local chip = pic(root, "chip_tiempo", BOTON.TIEMPO, { z = 4, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(24, 24, 184, 20) }, O)
	local chipText = text(chip, "", 22, BOLD, COL.texto1, { ZIndex = 5 })
	local counter = pic(root, "arte_sello_cera", BOTON.CONTADOR, { z = 6, Visible = false }, O)
	local counterText = text(counter, "", 30, TITLE, COL.texto1, { ZIndex = 7 })
	local notice = new("Frame", {
		Name = "Notice", BackgroundTransparency = 1, Visible = false,
		Position = UDim2.fromOffset(BOTON.AVISO[1] - O[1], BOTON.AVISO[2] - O[2]), Size = UDim2.fromOffset(BOTON.AVISO[3], BOTON.AVISO[4]), ZIndex = 6,
	}, root)
	UISkin.image(notice, "hud_pildora", { name = "Skin", z = 6, scale = 0.62 })
	text(notice, "¡Oferta nueva!", 26, BOLD, COL.texto1, { ZIndex = 7 })

	--[[
		(15/11/2026) LOS CUATRO CONCEPTOS del botón (maqueta
		01_conceptos_boton). El dueño: "que todos los conceptos de las ofertas
		se vayan variando, cada que entras al juego puede tocar uno de ellos,
		para aprovechar el trabajo". Cada sesión sale uno al azar:
		  A  el letrero colgante: el cartel OFERTAS se balancea, el reloj en
		     una etiqueta colgada debajo; con tanda nueva asoma el regalo.
		  B  el cofre del ritmo (el elegido en el diseño): rebota al pulso.
		  C  el medallón de cera: una nota de oro en un sello rojo, rayos que
		     giran (1 vuelta en 20 s) y cinta roja; con tanda nueva, golpe.
		  D  la caja musical: se aplasta y estira al pulso; con tanda nueva
		     salen corcheas.
	]]
	local concept = deps.concept or ({ "A", "B", "C", "D" })[math.random(1, 4)]
	root:SetAttribute("Concept", concept)
	local function at(r)
		return UDim2.fromOffset(r[1] - O[1], r[2] - O[2]), UDim2.fromOffset(r[3], r[4])
	end
	local look = {}
	if concept == "A" then
		disc.Visible, halo.Visible, ribbon.Visible, chip.Visible = false, false, false, false
		look.gift = pic(root, "arte_regalo", { 1752, 150, 92, 88 }, { z = 2 }, O)
		chest.Image = id("arte_cartel")
		chest.AnchorPoint = Vector2.new(0.5, 0)
		chest.Position, chest.Size = UDim2.fromOffset(1796 - O[1], 168 - O[2]), UDim2.fromOffset(268, 154)
		local signText = text(chest, "OFERTAS", 40, TITLE, COL.oroClaro, { Position = UDim2.new(0, 30, 0.47, 0), Size = UDim2.new(1, -60, 0.3, 0), ZIndex = 4 })
		new("UIStroke", { Color = rgb(70, 40, 16), Thickness = 3 }, signText)
		look.tag = pic(root, "etiqueta_tiempo", { 1746, 312, 100, 72 }, { z = 4 }, O)
		look.tagText = text(look.tag, "", 20, TITLE, COL.tinta, { Position = UDim2.new(0, 6, 0.46, 0), Size = UDim2.new(1, -12, 0.38, 0), ZIndex = 5 })
	elseif concept == "C" then
		disc.Visible, halo.Visible = false, false
		chest.Image = id("arte_sello_cera")
		chest.Position, chest.Size = at({ 1704, 150, 184, 184 })
		new("ImageLabel", {
			Name = "Coin", BackgroundTransparency = 1, Image = id("arte_moneda_nota"), ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.62, 0.62), ZIndex = 4,
		}, chest)
		rays.Position, rays.Size = at({ 1616, 70, 360, 360 })
		rays.Visible = true
		ribbon.Image = id("cinta_roja")
	elseif concept == "D" then
		disc.Visible, halo.Visible = false, false
		chest.Image = id("arte_caja_notas")
		chest.Position, chest.Size = at({ 1714, 162, 164, 150 })
		look.size = chest.Size
	end
	local function burstNotes()
		for k = 1, 3 do
			local n = UISkin.icon(root, "nota", { size = 30, color = rgb(120, 140, 255), z = 7, position = UDim2.fromOffset(110, 70) })
			local dx = (k - 2) * 60
			tween(n, 0.9, { Position = UDim2.fromOffset(110 + dx, -20 - k * 8), ImageTransparency = 1, Rotation = dx * 0.3 }, Enum.EasingStyle.Quad, nil, (k - 1) * 0.15)
			task.delay(1.3, function()
				n:Destroy()
			end)
		end
	end

	local attention = false
	local function setAttention(on)
		attention = on
		if concept == "B" then
			chest.Image = id(on and "arte_cofre_entreabierto" or "arte_cofre_cerrado")
			rays.Visible = on
		elseif concept == "A" and look.gift then
			-- el regalo asoma por encima del letrero
			local base = UDim2.fromOffset(1752 - O[1], 150 - O[2])
			look.gift.Position = base
			if on then
				tween(look.gift, 0.4, { Position = base + UDim2.fromOffset(0, -46) }, Enum.EasingStyle.Back)
			end
		elseif concept == "C" and on then
			chestScale.Scale = 1.08
			tween(chestScale, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
		elseif concept == "D" and on then
			burstNotes()
		end
		counter.Visible = on
		if on then
			if concept == "B" then
				-- el halo respira tres veces y se queda quieto
				halo.ImageTransparency = 0.35
				local t = TweenService:Create(halo, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 5, true), { ImageTransparency = 0.05 })
				t:Play()
			end
			-- "¡Oferta nueva!" 3 s, una vez por tanda
			notice.Visible = true
			task.delay(3, function()
				notice.Visible = false
			end)
		else
			halo.ImageTransparency = 0.35
			notice.Visible = false
		end
	end

	--------------------------------------------------------------------
	-- LA PANTALLA
	--------------------------------------------------------------------
	local screen = new("Frame", {
		Name = "OffersScreen", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 40,
	}, gui)
	local dim = new("Frame", { Name = "Dim", BackgroundColor3 = rgb(10, 7, 5), BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 1, Active = true }, screen)
	local veil = new("ImageLabel", { Name = "Velo", BackgroundTransparency = 1, Image = id("velo"), ScaleType = Enum.ScaleType.Stretch, Size = UDim2.fromScale(1, 1), ImageTransparency = 1, ZIndex = 2 }, screen)
	-- la viga, de lado a lado
	local beam = new("ImageLabel", {
		Name = "Viga", BackgroundTransparency = 1, Image = id("viga"), ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromOffset(256, 56),
		Size = UDim2.new(1, 0, 0, 56), ZIndex = 6,
	}, screen)
	local beamScale = 1
	-- el escenario de 1920x1080, centrado y escalado
	local stage = new("Frame", {
		Name = "Stage", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(1920, 1080), ZIndex = 5,
	}, screen)
	local stageScale = new("UIScale", {}, stage)
	local function fitStage()
		local s = screen.AbsoluteSize
		if s.X < 1 then
			return
		end
		local k = math.min(s.X / 1920, s.Y / 1080)
		beamScale = k
		beam.Size = UDim2.new(1, 0, 0, math.floor(56 * k + 0.5))
		beam.TileSize = UDim2.fromOffset(math.floor(256 * k + 0.5), math.floor(56 * k + 0.5))
		if not isOpen or stageScale:GetAttribute("Settled") then
			stageScale.Scale = k
		end
		stageScale:SetAttribute("K", k)
	end
	screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitStage)

	-- el letrero que cuelga de la viga
	local sign = pic(stage, "arte_cartel", PANT.CARTEL, { z = 8, AnchorPoint = Vector2.new(0.5, 0) })
	sign.Position = UDim2.fromOffset(PANT.CARTEL[1] + PANT.CARTEL[3] / 2, PANT.CARTEL[2])
	local signTitle = text(sign, "OFERTAS", 84, TITLE, COL.oroClaro, {
		Position = UDim2.fromOffset(0, PANT.TITULO[2] - PANT.CARTEL[2]), Size = UDim2.fromOffset(PANT.TITULO[3], PANT.TITULO[4]), ZIndex = 9,
	})
	new("UIStroke", { Color = rgb(70, 40, 16), Thickness = 4 }, signTitle)
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(255, 232, 160), COL.oro) }, signTitle)

	-- cerrar y el saldo
	local close = new("TextButton", {
		Name = "Close", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, ZIndex = 10,
		Position = UDim2.fromOffset(PANT.CERRAR[1], PANT.CERRAR[2]), Size = UDim2.fromOffset(PANT.CERRAR[3], PANT.CERRAR[4]),
	}, stage)
	UISkin.image(close, "boton_circular", { name = "Skin", z = 10, scale = 1 })
	UISkin.icon(close, "cerrar", { size = 40, color = COL.texto1, z = 11 })
	local wallet = new("Frame", {
		Name = "Saldo", BackgroundTransparency = 1, ZIndex = 10,
		Position = UDim2.fromOffset(PANT.SALDO[1], PANT.SALDO[2]), Size = UDim2.fromOffset(PANT.SALDO[3], PANT.SALDO[4]),
	}, stage)
	UISkin.image(wallet, "hud_pildora", { name = "Skin", z = 10, scale = 0.9 })
	UISkin.icon(wallet, "nota", { size = 34, color = COL.oro, position = UDim2.new(0, 22, 0.5, 0), anchor = Vector2.new(0, 0.5), z = 11 })
	local walletText = text(wallet, "", 36, TITLE, COL.texto1, { Position = UDim2.fromOffset(66, 0), Size = UDim2.new(1, -140, 1, 0), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 11 })
	local plus = new("TextButton", {
		Name = "More", Text = "", AutoButtonColor = false, BackgroundColor3 = COL.oro, ZIndex = 11,
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(48, 48),
	}, wallet)
	new("UICorner", { CornerRadius = UDim.new(0, 12) }, plus)
	UISkin.icon(plus, "mas", { size = 26, color = COL.oscuro, z = 12 })

	-- EL HÉROE
	local hero = new("Frame", { Name = "Hero", BackgroundTransparency = 1, Size = UDim2.fromOffset(1920, 1080), ZIndex = 6 }, stage)
	local spot = pic(hero, "foco", PANT.FOCO, { z = 6, ScaleType = Enum.ScaleType.Stretch, ImageTransparency = 0.1 })
	local heroRays = pic(hero, "rayos_heroe", PANT.RAYOS, { z = 6, ImageTransparency = 0.25 })
	local pedestal = pic(hero, "arte_pedestal", PANT.PEDESTAL, { z = 7 })
	local puddle = pic(hero, "charco_luz", PANT.CHARCO, { z = 8, ScaleType = Enum.ScaleType.Stretch })
	local heroArt = pic(hero, "arte_bolsa_notas", PANT.ARTE, { z = 9, name = "Art" })
	local heroArtScale = new("UIScale", {}, heroArt)
	local seal = pic(hero, "arte_sello_cera", PANT.SELLO, { z = 11, Rotation = 12, name = "Seal" })
	local sealScale = new("UIScale", {}, seal)
	local sealBig = text(seal, "", 56, TITLE, COL.texto1, { Size = UDim2.new(1, -30, 0.36, 0), Position = UDim2.new(0, 15, 0.24, 0), ZIndex = 12 })
	local sealSmall = text(seal, "", 28, TITLE, COL.texto1, { Size = UDim2.new(1, -30, 0.2, 0), Position = UDim2.new(0, 15, 0.58, 0), ZIndex = 12 })
	new("UIStroke", { Color = rgb(90, 14, 20), Thickness = 2 }, sealBig)
	local heroRibbon = pic(hero, "cinta_verde", PANT.CINTA, { z = 10, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(52, 24, 236, 44) })
	local heroName = text(heroRibbon, "", 46, TITLE, COL.texto1, { Size = UDim2.new(1, -120, 1, -14), Position = UDim2.fromOffset(60, 2), ZIndex = 11 })
	new("UIStroke", { Color = rgb(20, 54, 26), Thickness = 3 }, heroName)
	local heroDetail = text(hero, "", 26, BODY, COL.texto2, {
		Position = UDim2.fromOffset(PANT.DETALLE[1], PANT.DETALLE[2]), Size = UDim2.fromOffset(PANT.DETALLE[3], PANT.DETALLE[4]), ZIndex = 10,
	})
	local tag = pic(hero, "etiqueta_tiempo", PANT.ETIQUETA, { z = 11, AnchorPoint = Vector2.new(0.5, 0) })
	tag.Position = UDim2.fromOffset(PANT.ETIQUETA[1] + PANT.ETIQUETA[3] / 2, PANT.ETIQUETA[2])
	local tagTop = text(tag, "CAMBIAN EN", 20, BOLD, COL.tinta, { Size = UDim2.new(1, -40, 0, 26), Position = UDim2.new(0, 20, 0.36, 0), ZIndex = 12 })
	local tagTime = text(tag, "", 40, TITLE, COL.tinta, { Size = UDim2.new(1, -40, 0, 44), Position = UDim2.new(0, 20, 0.52, 0), ZIndex = 12 })
	local _ = tagTop
	local buy = new("TextButton", {
		Name = "Buy", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, ZIndex = 10,
		Position = UDim2.fromOffset(PANT.COMPRAR[1], PANT.COMPRAR[2]), Size = UDim2.fromOffset(PANT.COMPRAR[3], PANT.COMPRAR[4]),
	}, hero)
	local buySkin = UISkin.image(buy, "boton_primario", { name = "Skin", z = 10, scale = 0.72 })
	local buyText = text(buy, "", 48, TITLE, COL.oscuro, { ZIndex = 11 })

	-- LA TARJETA DE ARCO
	local arc = new("Frame", { Name = "Arc", BackgroundTransparency = 1, Size = UDim2.fromOffset(1920, 1080), ZIndex = 6 }, stage)
	pic(arc, "tarjeta_arco", PANT.ARCO, { z = 6 })
	local arcArt = pic(arc, "arte_pocion_x2", PANT.ARCO_ARTE, { z = 7 })
	local arcSeal = pic(arc, "arte_sello_cera", PANT.ARCO_SELLO, { z = 8, Rotation = 10 })
	local arcSealText = text(arcSeal, "", 28, TITLE, COL.texto1, { Size = UDim2.new(1, -16, 0.5, 0), Position = UDim2.new(0, 8, 0.25, 0), ZIndex = 9 })
	local arcTitle = text(arc, "", 38, TITLE, COL.texto1, {
		Position = UDim2.fromOffset(PANT.ARCO_TITULO[1], PANT.ARCO_TITULO[2]), Size = UDim2.fromOffset(PANT.ARCO_TITULO[3], PANT.ARCO_TITULO[4]), ZIndex = 8,
	})
	local arcDetail = text(arc, "", 22, BODY, COL.texto2, {
		Position = UDim2.fromOffset(PANT.ARCO_DETALLE[1], PANT.ARCO_DETALLE[2]), Size = UDim2.fromOffset(PANT.ARCO_DETALLE[3], PANT.ARCO_DETALLE[4]), ZIndex = 8,
	})
	local arcBuy = new("TextButton", {
		Name = "ArcBuy", Text = "", AutoButtonColor = false, BackgroundTransparency = 1, ZIndex = 8,
		Position = UDim2.fromOffset(PANT.ARCO_BOTON[1], PANT.ARCO_BOTON[2]), Size = UDim2.fromOffset(PANT.ARCO_BOTON[3], PANT.ARCO_BOTON[4]),
	}, arc)
	UISkin.image(arcBuy, "boton_secundario", { name = "Skin", z = 8, scale = 0.6 })
	local arcBuyText = text(arcBuy, "", 36, TITLE, COL.texto1, { ZIndex = 9 })

	-- EL TICKET DEL REGALO DIARIO (el cofre diario de verdad)
	local ticket = pic(stage, "ticket", PANT.TICKET, { z = 6, Rotation = PANT.TICKET_ROT, name = "Ticket" })
	pic(ticket, "arte_regalo", { 18, 30, 150, 150 }, { z = 7 })
	text(ticket, "REGALO DIARIO", 20, BOLD, COL.tintaSuave, { Position = UDim2.fromOffset(176, 34), Size = UDim2.fromOffset(210, 26), ZIndex = 7 })
	local giftValue = text(ticket, "Gratis", 44, TITLE, COL.verdeTinta, { Position = UDim2.fromOffset(176, 62), Size = UDim2.fromOffset(210, 52), ZIndex = 7 })
	local giftButton = new("TextButton", {
		Name = "Claim", Text = "", AutoButtonColor = false, BackgroundColor3 = rgb(64, 42, 28), ZIndex = 7,
		Position = UDim2.fromOffset(186, 126), Size = UDim2.fromOffset(190, 52),
	}, ticket)
	new("UICorner", { CornerRadius = UDim.new(0, 12) }, giftButton)
	local giftText = text(giftButton, "Reclamar", 26, TITLE, COL.texto1, { ZIndex = 8 })
	-- (ya reclamado: el sello va sobre el regalo, no sobre el texto)
	local giftStamp = pic(ticket, "sello_tinta_rojo", { 10, 24, 160, 160 }, { z = 9, Rotation = -14, Visible = false })
	text(giftStamp, "RECLAMADO", 24, TITLE, COL.cera, { Rotation = 0, ZIndex = 10 })

	-- LA REPISA "CON NOTAS"
	local shelf = new("Frame", { Name = "Shelf", BackgroundTransparency = 1, Size = UDim2.fromOffset(1920, 1080), ZIndex = 6 }, stage)
	pic(shelf, "arte_estante", PANT.ESTANTE, { z = 7, ScaleType = Enum.ScaleType.Stretch })
	local board = pic(shelf, "letrero_peq", PANT.LETRERO, { z = 8, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(40, 30, 220, 50) })
	text(board, "CON NOTAS", 24, TITLE, COL.texto1, { ZIndex = 9 })
	local shelfItems = {}

	-- motas de polvo dorado (solo con la pantalla abierta)
	local motes = {}
	for i = 1, 14 do
		local m = new("ImageLabel", {
			BackgroundTransparency = 1, Image = id(i % 4 == 0 and "destello" or "mota"), ZIndex = 9,
			Size = UDim2.fromOffset(i % 4 == 0 and 34 or 22, i % 4 == 0 and 34 or 22), AnchorPoint = Vector2.new(0.5, 0.5),
		}, hero)
		table.insert(motes, { img = m, x = 300 + (i * 97) % 680, y = 300 + (i * 211) % 520, sp = 18 + (i * 7) % 22, ph = i })
	end

	--------------------------------------------------------------------
	-- Rellenar con la tanda real
	--------------------------------------------------------------------
	local cur = nil
	local heroOffer, arcOffer = nil, nil
	local heroPrice, arcPrice = nil, nil

	local function setRobux(offer, isHero)
		local p = offer and offer.product
		if not p then
			return
		end
		local big, small, detail = offerTexts(offer)
		local art, tint = artOf(p)
		if isHero then
			heroArt.Image = id(art)
			heroArt.ImageColor3 = tint or Color3.new(1, 1, 1)
			sealBig.Text = big
			sealSmall.Text = small
			heroName.Text = upper(p.name or "")
			heroDetail.Text = detail
			realPrice(p, function(price)
				heroPrice = price
				buyText.Text = price and (ROBUX .. " " .. thousands(price)) or "…"
			end)
		else
			arcArt.Image = id(art)
			arcArt.ImageColor3 = tint or Color3.new(1, 1, 1)
			arcSealText.Text = big
			arcTitle.Text = p.name or ""
			arcDetail.Text = detail
			realPrice(p, function(price)
				arcPrice = price
				arcBuyText.Text = price and (ROBUX .. " " .. thousands(price)) or "…"
			end)
		end
	end

	local function buildShelf()
		for _, it in ipairs(shelfItems) do
			it.object:Destroy()
			it.tag:Destroy()
		end
		table.clear(shelfItems)
		for i, offer in ipairs(cur and cur.notas or {}) do
			local slot = PANT.REPISA[i]
			if not slot then
				break
			end
			-- el objeto, de pie sobre la repisa (todos del mismo alto de base)
			local w = 150
			local object = new("Frame", {
				Name = "Item" .. i, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromOffset(slot[5], PANT.ESTANTE[2] + 26), Size = UDim2.fromOffset(w, 150), ZIndex = 8,
			}, shelf)
			local objectScale = new("UIScale", {}, object)
			picture(object, offer.skin, Skins, deps.theme and deps.theme() or nil)
			text(object, offer.skin.name or "", 22, TITLE, COL.texto1, {
				AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, -2), Size = UDim2.fromOffset(220, 26), ZIndex = 9,
			})
			-- la etiqueta de precio que cuelga del canto
			local tagW, tagH = 148, 132
			local priceTag = new("ImageButton", {
				Name = "Tag" .. i, BackgroundTransparency = 1, Image = id("etiqueta_precio"), ScaleType = Enum.ScaleType.Fit,
				AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(slot[5], PANT.REPISA_TAG_Y), Size = UDim2.fromOffset(tagW, tagH),
				ZIndex = 9, AutoButtonColor = false,
			}, shelf)
			local priceText = text(priceTag, "", 34, TITLE, COL.tinta, { Size = UDim2.new(1, -20, 0, 40), Position = UDim2.new(0, 10, 0.34, 0), ZIndex = 10 })
			local wasText = text(priceTag, "", 20, BOLD, COL.tintaSuave, { Size = UDim2.new(1, -20, 0, 24), Position = UDim2.new(0, 10, 0.66, 0), RichText = true, ZIndex = 10 })
			local stamp = pic(priceTag, "sello_tinta_verde", { 14, 10, 120, 120 }, { z = 11, Rotation = -12, Visible = false })
			text(stamp, "TUYA", 30, TITLE, COL.verdeTinta, { ZIndex = 12 })
			local armed = false
			local function refresh()
				armed = false
				local mine = deps.owns(offer.skin)
				stamp.Visible = mine
				priceText.Text = "♪ " .. thousands(offer.price)
				wasText.Text = string.format("<s>%s</s>  −%d %%", thousands(offer.was), offer.off)
				priceText.TextTransparency = mine and 0.6 or 0
				wasText.TextTransparency = mine and 0.6 or 0
			end
			refresh()
			local function shake()
				for k = 1, 3 do
					tween(priceTag, 0.06, { Rotation = 8 }, Enum.EasingStyle.Sine, nil, (k - 1) * 0.12)
					tween(priceTag, 0.06, { Rotation = -8 }, Enum.EasingStyle.Sine, nil, (k - 1) * 0.12 + 0.06)
				end
				task.delay(0.4, function()
					tween(priceTag, 0.1, { Rotation = 0 })
				end)
			end
			priceTag.Activated:Connect(function()
				if deps.owns(offer.skin) then
					return
				end
				if not armed then
					armed = true
					priceText.Text = "¿Seguro?"
					task.delay(3, function()
						if armed and priceTag.Parent then
							refresh()
						end
					end)
					return
				end
				armed = false
				local ok, result = pcall(function()
					return Modules.Remotes.BuySkin:InvokeServer(offer.skin.id)
				end)
				if ok and typeof(result) == "table" and result.ok then
					deps.bought(result, offer.skin)
					deps.toast(string.format("¡%s es tuya! (♪ %s)", offer.skin.name, thousands(offer.price)))
				else
					local why = ok and typeof(result) == "table" and tostring(result.error or "") or ""
					deps.toast(why ~= "" and why or "No se pudo comprar")
					shake()
				end
				refresh()
			end)
			table.insert(shelfItems, { object = object, scale = objectScale, tag = priceTag, refresh = refresh })
		end
	end

	local giftReady = false
	local function refreshGift()
		task.spawn(function()
			local ok, info = pcall(function()
				return Modules.Remotes.GetDaily:InvokeServer()
			end)
			if not ok or typeof(info) ~= "table" then
				return
			end
			giftReady = info.chestReady == true
			giftValue.Text = giftReady and string.format("♪ %d", info.chestReward or 0) or "Mañana"
			giftText.Text = giftReady and "Reclamar" or ("En " .. clockText(86400 - os.time() % 86400))
			giftText.TextSize = giftReady and 26 or 22
			giftStamp.Visible = not giftReady
		end)
	end

	local function count()
		local n = cur and #cur.robux or 0
		for _, o in ipairs(cur and cur.notas or {}) do
			if not deps.owns(o.skin) then
				n += 1
			end
		end
		return n
	end

	local function rebuild()
		cur = Offers.current(os.time())
		heroOffer, arcOffer = cur.robux[1], cur.robux[2]
		hero.Visible = heroOffer ~= nil
		arc.Visible = arcOffer ~= nil
		if heroOffer then
			setRobux(heroOffer, true)
		end
		if arcOffer then
			setRobux(arcOffer, false)
		end
		buildShelf()
		counterText.Text = tostring(count())
		if seenSlot ~= cur.slot and not isOpen then
			setAttention(true)
		end
	end
	rebuild()

	--------------------------------------------------------------------
	-- Abrir y cerrar (la pantalla crece desde el cofre)
	--------------------------------------------------------------------
	local blur = nil
	local touchGui = nil
	-- con la pantalla abierta, el HUD de la plaza no se transparenta detrás
	local hidingParent = false
	local function hudVisible(on)
		hidingParent = not on
		parent.Visible = on
	end
	local function reduced()
		local ok, on = pcall(function()
			return GuiService.ReducedMotionEnabled
		end)
		return ok and on == true
	end

	function api.open()
		if isOpen then
			return
		end
		isOpen = true
		seenSlot = cur and cur.slot
		setAttention(false)
		root.Visible = false
		screen.Visible = true
		hudVisible(false)
		fitStage()
		walletText.Text = thousands(player:GetAttribute("Notas") or 0)
		for _, it in ipairs(shelfItems) do
			it.refresh()
		end
		refreshGift()
		-- el salto del móvil no estorba con la pantalla abierta
		local pg = player:FindFirstChildOfClass("PlayerGui")
		touchGui = pg and pg:FindFirstChild("TouchGui")
		if touchGui then
			touchGui.Enabled = false
		end
		blur = Instance.new("BlurEffect")
		blur.Name = "OffersBlur"
		blur.Size = 0
		blur.Parent = Lighting
		local k = stageScale:GetAttribute("K") or 1
		if reduced() then
			stageScale.Scale = k
			stageScale:SetAttribute("Settled", true)
			dim.BackgroundTransparency = 0.35
			veil.ImageTransparency = 0
			blur.Size = 18
			return
		end
		-- el morph: del cofre al centro
		local b = root.AbsolutePosition + root.AbsoluteSize / 2
		local s = screen.AbsoluteSize
		stage.Position = UDim2.fromOffset(b.X, b.Y)
		stage.AnchorPoint = Vector2.new(0.5, 0.5)
		stageScale.Scale = k * 0.12
		stageScale:SetAttribute("Settled", false)
		tween(stage, 0.35, { Position = UDim2.fromOffset(s.X / 2, s.Y / 2) }, Enum.EasingStyle.Quint)
		tween(stageScale, 0.35, { Scale = k }, Enum.EasingStyle.Quint).Completed:Connect(function()
			stage.Position = UDim2.fromScale(0.5, 0.5)
			stageScale:SetAttribute("Settled", true)
		end)
		tween(dim, 0.25, { BackgroundTransparency = 0.35 })
		tween(veil, 0.25, { ImageTransparency = 0 })
		tween(blur, 0.25, { Size = 18 })
		-- el letrero cae y se balancea
		sign.Position = UDim2.fromOffset(PANT.CARTEL[1] + PANT.CARTEL[3] / 2, PANT.CARTEL[2] - 260)
		sign.Rotation = -6
		tween(sign, 0.5, { Position = UDim2.fromOffset(PANT.CARTEL[1] + PANT.CARTEL[3] / 2, PANT.CARTEL[2]) }, Enum.EasingStyle.Back, nil, 0.47)
		tween(sign, 1.2, { Rotation = 0 }, Enum.EasingStyle.Elastic, nil, 0.6)
		-- el héroe aparece y sube; el sello golpea
		heroArtScale.Scale = 0.3
		tween(heroArtScale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back, nil, 0.62)
		sealScale.Scale = 1.6
		seal.Rotation = 30
		seal.ImageTransparency = 1
		tween(seal, 0.01, { ImageTransparency = 0 }, nil, nil, 0.87)
		tween(sealScale, 0.22, { Scale = 1 }, Enum.EasingStyle.Back, nil, 0.87)
		tween(seal, 0.22, { Rotation = 12 }, Enum.EasingStyle.Back, nil, 0.87)
		-- la etiqueta del tiempo se balancea
		tag.Rotation = 10
		tween(tag, 1.2, { Rotation = 0 }, Enum.EasingStyle.Elastic, nil, 0.9)
		-- los objetos de la repisa saltan
		for i, it in ipairs(shelfItems) do
			it.scale.Scale = 0
			tween(it.scale, 0.28, { Scale = 1 }, Enum.EasingStyle.Back, nil, 1.25 + 0.05 * (i - 1))
			it.tag.Rotation = 9
			tween(it.tag, 1.2, { Rotation = 0 }, Enum.EasingStyle.Elastic, nil, 1.3 + 0.05 * (i - 1))
		end
	end

	function api.close()
		if not isOpen then
			return
		end
		isOpen = false
		local function done()
			screen.Visible = false
			root.Visible = true
			if hidingParent then
				hudVisible(true)
			end
			if blur then
				blur:Destroy()
				blur = nil
			end
			if touchGui then
				touchGui.Enabled = true
				touchGui = nil
			end
		end
		if reduced() then
			done()
			return
		end
		local b = root.AbsolutePosition + root.AbsoluteSize / 2
		local k = stageScale:GetAttribute("K") or 1
		stageScale:SetAttribute("Settled", false)
		local s = screen.AbsoluteSize
		stage.Position = UDim2.fromOffset(s.X / 2, s.Y / 2)
		tween(stage, 0.22, { Position = UDim2.fromOffset(b.X, b.Y) }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		tween(stageScale, 0.22, { Scale = k * 0.12 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		tween(dim, 0.22, { BackgroundTransparency = 1 })
		tween(veil, 0.22, { ImageTransparency = 1 })
		if blur then
			tween(blur, 0.22, { Size = 0 })
		end
		task.delay(0.23, function()
			stage.Position = UDim2.fromScale(0.5, 0.5)
			done()
		end)
	end

	--------------------------------------------------------------------
	-- Los botones
	--------------------------------------------------------------------
	root.MouseButton1Down:Connect(function()
		root:SetAttribute("Down", true)
		disc.Image = id("boton_disco_presionado")
		tween(chestScale, 0.08, { Scale = 0.92 })
	end)
	local function release()
		root:SetAttribute("Down", false)
		disc.Image = id("boton_disco")
	end
	root.MouseButton1Up:Connect(release)
	root.MouseLeave:Connect(release)
	root.Activated:Connect(function()
		if UI.click then
			UI.click()
		end
		api.open()
	end)
	close.Activated:Connect(function()
		if UI.click then
			UI.click()
		end
		api.close()
	end)
	plus.Activated:Connect(function()
		api.close()
		if deps.openPremium then
			deps.openPremium("notas")
		end
	end)
	local function press(button, skinName, img)
		button.MouseButton1Down:Connect(function()
			img.Image = id(skinName .. "_presionado")
		end)
		local function up()
			img.Image = id(skinName)
		end
		button.MouseButton1Up:Connect(up)
		button.MouseLeave:Connect(up)
	end
	local _ = press
	buy.MouseButton1Down:Connect(function()
		buySkin.Image = UISkin.id("boton_primario_presionado")
	end)
	buy.MouseButton1Up:Connect(function()
		buySkin.Image = UISkin.id("boton_primario")
	end)
	buy.MouseLeave:Connect(function()
		buySkin.Image = UISkin.id("boton_primario")
	end)
	buy.Activated:Connect(function()
		local p = heroOffer and heroOffer.product
		if p and (p.id or 0) ~= 0 and heroPrice then
			MarketplaceService:PromptProductPurchase(player, p.id)
		end
	end)
	arcBuy.Activated:Connect(function()
		local p = arcOffer and arcOffer.product
		if p and (p.id or 0) ~= 0 and arcPrice then
			MarketplaceService:PromptProductPurchase(player, p.id)
		end
	end)
	giftButton.Activated:Connect(function()
		if not giftReady then
			return
		end
		giftReady = false
		if deps.openChest then
			deps.openChest()
		end
		task.delay(0.5, refreshGift)
	end)
	UserInputService.InputBegan:Connect(function(input, processed)
		if isOpen and not processed and (input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB) then
			api.close()
		end
	end)
	player:GetAttributeChangedSignal("Notas"):Connect(function()
		walletText.Text = thousands(player:GetAttribute("Notas") or 0)
	end)

	--------------------------------------------------------------------
	-- Cada fotograma: el pulso del cofre y, con la pantalla, el ambiente.
	-- Una vez por segundo: el reloj y, si toca, la tanda nueva.
	--------------------------------------------------------------------
	local bpm = deps.bpm or 120
	local lastSecond = -1
	local raysTurned = 0
	local conn
	conn = RunService.RenderStepped:Connect(function(dt)
		if not root.Parent then
			conn:Disconnect()
			return
		end
		local now = os.clock()
		if root.Visible and parent.Visible and concept ~= "B" then
			local phase = (now * bpm / 60) % 1
			local hit = math.max(0, 1 - phase * 4)
			if concept == "A" then
				-- el letrero se balancea despacio (±4° cada 2,4 s)
				chest.Rotation = 4 * math.sin(now * math.pi * 2 / 2.4)
			elseif concept == "C" then
				rays.Rotation = (rays.Rotation + dt * 18) % 360
			elseif concept == "D" and look.size and not root:GetAttribute("Down") then
				-- se aplasta y estira al pulso
				local s = 0.07 * hit
				chest.Size = UDim2.fromOffset(look.size.X.Offset * (1 + s), look.size.Y.Offset * (1 - s))
			end
		end
		if root.Visible and parent.Visible and concept == "B" then
			-- el rebote al pulso: golpe al inicio del tiempo, decae en 1/4
			local phase = (now * bpm / 60) % 1
			local s = 1 + 0.06 * math.max(0, 1 - phase * 4)
			if not root:GetAttribute("Down") then
				chestScale.Scale = s
			end
			if attention and raysTurned < 3 * 360 then
				rays.Rotation = (rays.Rotation + dt * 30) % 360
				raysTurned += dt * 30
				if raysTurned >= 3 * 360 then
					rays.Visible = false
				end
			end
		end
		if isOpen then
			heroRays.Rotation = (heroRays.Rotation + dt * 6) % 360
			for _, m in ipairs(motes) do
				local y = m.y - (now * m.sp) % 420
				m.img.Position = UDim2.fromOffset(m.x + math.sin(now * 0.8 + m.ph) * 14, y)
				m.img.ImageTransparency = 0.3 + 0.5 * (0.5 + 0.5 * math.sin(now * 1.6 + m.ph))
			end
			spot.ImageTransparency = 0.12 + 0.05 * math.sin(now * 0.9)
			local _ = pedestal, puddle
		end
		local sec = os.time()
		if sec == lastSecond then
			return
		end
		lastSecond = sec
		if not cur or Offers.slot(sec) ~= cur.slot then
			rebuild()
			raysTurned = 0
		end
		local left = Offers.remaining(sec)
		local urgent = left < 3600
		ribbon.Image = id(urgent and "cinta_oro" or (concept == "C" and "cinta_roja" or "cinta_verde"))
		chip.Image = id(urgent and "chip_tiempo_urgente" or "chip_tiempo")
		chipText.Text = clockText(left)
		if look.tag then
			look.tag.Image = id(urgent and "etiqueta_tiempo_urgente" or "etiqueta_tiempo")
			look.tagText.Text = clockText(left)
		end
		tag.Image = id(urgent and "etiqueta_tiempo_urgente" or "etiqueta_tiempo")
		tagTime.Text = clockText(left)
		if isOpen and not giftReady then
			giftText.Text = "En " .. clockText(86400 - sec % 86400)
		end
	end)

	-- esconderse si hay un panel a la derecha (la música del escenario)
	task.spawn(function()
		while root.Parent do
			local blocked = false
			for _, f in ipairs(deps.avoid or {}) do
				if f and f.Visible then
					blocked = true
				end
			end
			if not isOpen then
				root.Visible = not blocked
			end
			task.wait(0.3)
		end
	end)
	-- al salir de la plaza (a un nivel, al menú) la pantalla se cierra
	parent:GetPropertyChangedSignal("Visible"):Connect(function()
		if not parent.Visible and isOpen and not hidingParent then
			api.close()
		end
	end)

	api.panel = root
	api.screen = screen
	api.rebuild = rebuild
	return api
end

return OffersUI
