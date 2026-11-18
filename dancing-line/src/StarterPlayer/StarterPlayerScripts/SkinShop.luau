--[[
	SkinShop — la tienda de diseños (tercera versión, 03/11/2026)

	La segunda versión (oscura, con 36 miniaturas 3D vivas) se trababa en el
	móvil y "no quedó linda". Esta sigue una guía sacada de lo que hacen
	las tiendas de juegos y de la guía de UI de Roblox:

	  - Lo más importante a la vista en 3 segundos: LA VITRINA (grande, a la
	    izquierda), el precio y el botón de comprar debajo.
	  - Un hueco destacado más grande ("Destacado del día").
	  - Miniaturas nítidas y ligeras: imágenes 2D en las fichas (recortes del
	    catálogo de los personajes si está subido, Config.figureSheet; si no,
	    un emoji grande). UNA sola vista 3D viva en toda la tienda: cada
	    ViewportFrame con cientos de piezas cuesta mucho en el móvil.
	  - La rareza, siempre del mismo color (borde, chip y fondo).
	  - Precio en ROJO si no te alcanza; botón gris si no se puede usar.
	  - Pocos pasos: tocar → ver → comprar/ponérselo; sonido y celebración
	    al comprar; comprar o ponerse algo NO rehace la tienda (antes sí, y
	    era otro tirón): solo cambia las fichas tocadas.
	  - La piel pastel del juego (fichas con relieve, FredokaOne).

	Tres modos (los pide LineClient): "pick" (antes de jugar), "shop" y
	"logros". self.open(mode, { select = id }) abre enseñando ese diseño
	(lo usan las vitrinas de la tienda del lobby).

	ctx: UI, Skins, wallet(), stats(), buy(id), equip(id), theme(),
	     achievements(), openTitles()
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local MarketplaceService = game:GetService("MarketplaceService")

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Config = require(Modules:WaitForChild("Config"))
local Premium = require(Modules:WaitForChild("Premium"))
-- (14/11/2026) los personajes son los GUARDIANES de las Pistas
local Pistas = require(Modules:WaitForChild("Pistas"))
-- (14/11/2026) las fichas de historia de los guardianes (GuardianLore)
local GuardianLore = require(Modules:WaitForChild("GuardianLore"))
local LineLook = require(script.Parent:WaitForChild("LineLook"))

local LineSkins = nil
local function lineSkins()
	if not LineSkins then
		LineSkins = require(Modules:WaitForChild("LineSkins"))
	end
	return LineSkins
end

local SkinShop = {}

local W, H = 1280, 720

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

-- La piel: la pastel del juego. Tinta oscura sobre blanco y colores vivos.
-- La paleta de la tienda, de CABAÑA (03/11/2026: "súper blanca, quiero algo
-- de madera, semi rústico, acogedor"): pergamino crema sobre madera de
-- nogal, latón y el coral de la línea. Nada de blanco puro.
local C = {
	ink = rgb(58, 38, 26),
	inkSoft = rgb(110, 82, 60),
	inkDim = rgb(150, 124, 100),
	white = rgb(250, 242, 226),
	face = rgb(240, 228, 204),
	lip = rgb(150, 112, 76),
	soft = rgb(226, 210, 182),
	accent = rgb(196, 78, 60),
	accentLip = rgb(124, 42, 30),
	mint = rgb(60, 140, 104),
	mintLip = rgb(32, 92, 66),
	sky = rgb(62, 108, 156),
	skyLip = rgb(34, 68, 108),
	butter = rgb(222, 170, 70),
	butterLip = rgb(150, 104, 30),
	coral = rgb(206, 88, 74),
	coralLip = rgb(136, 46, 38),
	grey = rgb(198, 184, 164),
	greyLip = rgb(146, 128, 106),
	gold = rgb(176, 120, 20),
	red = rgb(196, 48, 48),
	good = rgb(44, 140, 88),
	robux = rgb(230, 170, 40),
}

local FONT = { display = Enum.Font.GothamBlack, bold = Enum.Font.GothamBold, body = Enum.Font.GothamMedium }
local LIP = 6

local ICONS = {
	sinestela = "🚫", cinta = "🎀", humo = "💨", chispas = "✨", nieve = "❄️", burbujas = "🫧",
	rayos = "⚡", fuego = "🔥", estelaarcoiris = "🌈", confeti = "🎉", polvo = "🌟", cometa = "☄️",
	sincabeza = "🚫", cubo = "🧊", nota = "🎵", orbita = "🪐", gema = "💎", estrella = "⭐",
	auriculares = "🎧", gorro = "🥳", alas = "🕊️", halo = "😇", corona = "👑",
	coronadiamante = "💎", pez = "🐟", sinfigura = "🚫",
	gafas = "😎", orejas = "🐱", flor = "🌸", antena = "📡", copa = "🎩", vaquero = "🤠", vinilo = "💿", alasoro = "🕊️",
	-- Los personajes 3D, si no está subido el catálogo de imágenes.
	oso_explorador = "🐻", zorro_artico = "🦊", pinguino_tobogan = "🐧", colibri_esmeralda = "🐦",
	rana_saltarina = "🐸", oso_polar = "🥽", chiva_patinadora = "🐐", gato_raton = "🐱",
	chiguiro_zen = "🍊", tucan = "🦜", ajolote = "🦎", t_rex = "🦖", morita = "🐶", pareja_gala = "💃",
	abuelo_obrero = "👷", astronauta = "🧑‍🚀", flor_cerezo = "🌸", bellota_surfista = "🌰",
	geoda_amatista = "💜", copo_nieve = "❄️", seta_luminosa = "🍄", dragon_bebe = "🐉", fenix = "🔥",
	fantasmita = "👻", rey_slime = "👑", grimorio_arcano = "📖", platillo_volador = "🛸",
	cohete_retro = "🚀", robot_monociclo = "🤖", nucleo_atomico = "⚛️", sonda_satelite = "🛰️",
	teseracto = "🔷", helice_adn = "🧬", galaxia_espiral = "🌌", ecualizador = "🎚️", giroscopio = "🌀",
}
SkinShop.ICONS = ICONS

--[[
	(14/11/2026) Lo de la LÍNEA delante (líneas y adornos; el dueño: "en la
	tienda solo salen skins") y los personajes pasan a ser los GUARDIANES de
	las Pistas, en silueta gris hasta liberarlos (PLAN_MUNDOS_Y_GUARDIANES.md).
	Las estelas siguen quitadas (03/11/2026).
]]
local CATS = {
	{ id = "destacados", icon = "⭐", label = "Destacado", tint = "butter" },
	{ id = "lineas", icon = "〰️", label = "Líneas", tint = "sky" },
	{ id = "cabezas", icon = "🎩", label = "Adornos", tint = "peach" },
	{ id = "figuras", icon = "🧸", label = "Guardianes", tint = "lilac" },
	{ id = "especiales", icon = "💎", label = "Especiales", tint = "pink" },
	{ id = "mio", icon = "🎒", label = "Lo mío", tint = "cloud" },
}

-- La Pista de un personaje ("campamento" para la familia del Campamento).
local function pistaKey(id)
	local g = Pistas.guardianOf(id)
	if g then
		return g.pista.id
	end
	return table.find(Pistas.CAMP, id) and "campamento" or nil
end
local function pistaOrder(id)
	local g = Pistas.guardianOf(id)
	if not g then
		return table.find(Pistas.CAMP, id) and 90 or 0, 0
	end
	return (g.pista.n or 80) * 10, g.role == "mayor" and 0 or (g.index or 5)
end

local THEME_ICON = {
	Animales = "🐾", Personajes = "🧑", Naturaleza = "🌸", ["Fantasía"] = "🐉", ["Sci-Fi"] = "🚀", Abstractas = "🌀",
}

local KIND = {
	line = { icon = "〰️", label = "Línea" },
	trail = { icon = "✨", label = "Estela" },
	head = { icon = "🎩", label = "Adorno" },
	figure = { icon = "🧸", label = "Personaje" },
}

local RARITY_ORDER = { legendaria = 1, premium = 2, epica = 3, especial = 4, lago = 5, rara = 6, comun = 7, gratis = 8 }

local function plain(text)
	text = string.lower(text or "")
	for from, to in pairs({ ["á"] = "a", ["é"] = "e", ["í"] = "i", ["ó"] = "o", ["ú"] = "u", ["ü"] = "u", ["ñ"] = "n",
		["Á"] = "a", ["É"] = "e", ["Í"] = "i", ["Ó"] = "o", ["Ú"] = "u", ["Ñ"] = "n" }) do
		text = string.gsub(text, from, to)
	end
	return text
end

local function thousands(n)
	local s = tostring(math.floor(n or 0))
	local out = string.reverse(s):gsub("(%d%d%d)", "%1."):reverse()
	return (string.gsub(out, "^%.", ""))
end

local function lighten(c, k)
	return c:Lerp(Color3.new(1, 1, 1), k)
end
local function darken(c, k)
	return c:Lerp(Color3.new(0, 0, 0), k)
end

----------------------------------------------------------------------
-- Piezas de interfaz
----------------------------------------------------------------------

local function corner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 12)
	c.Parent = parent
	return c
end

local function stroke(parent, color, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Color = color or C.ink
	s.Thickness = thickness or 2
	s.Transparency = transparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function gradient(parent, from, to, rotation)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(from, to)
	g.Rotation = rotation or 90
	g.Parent = parent
	return g
end

local function frame(parent, props)
	local f = Instance.new("Frame")
	f.Name = props.name or "Frame"
	f.BorderSizePixel = 0
	f.Size = props.size or UDim2.new(1, 0, 1, 0)
	f.Position = props.pos or UDim2.new()
	f.AnchorPoint = props.anchor or Vector2.zero
	f.BackgroundColor3 = props.color or C.face
	f.BackgroundTransparency = props.alpha or 0
	f.LayoutOrder = props.order or 0
	f.Visible = props.visible ~= false
	if props.z then
		f.ZIndex = props.z
	end
	f.Parent = parent
	if props.radius then
		corner(f, props.radius)
	end
	return f
end

local function label(parent, text, props)
	local l = Instance.new("TextLabel")
	l.Name = props.name or "Label"
	l.BackgroundTransparency = 1
	l.BorderSizePixel = 0
	l.Text = text or ""
	l.Font = props.font or FONT.bold
	l.TextSize = props.textSize or 14
	l.TextColor3 = props.color or C.ink
	l.TextXAlignment = Enum.TextXAlignment[props.align or "Center"]
	l.TextYAlignment = Enum.TextYAlignment[props.valign or "Center"]
	l.TextWrapped = props.wrap == true
	l.Size = props.size or UDim2.new(1, 0, 0, 20)
	l.Position = props.pos or UDim2.new()
	l.AnchorPoint = props.anchor or Vector2.zero
	l.LayoutOrder = props.order or 0
	if props.z then
		l.ZIndex = props.z
	end
	l.Parent = parent
	return l
end

--[[
	Una ficha con relieve (como UI.tile): el botón es el "labio" de color
	oscuro y encima va la cara. Crece un poco al pasar por encima y se hunde
	al pulsar. Devuelve el botón y su cara (donde va el contenido).
]]
local function tile(UI, parent, props)
	local b = Instance.new("TextButton")
	b.Name = props.name or "Tile"
	b.AutoButtonColor = false
	b.BorderSizePixel = 0
	b.Text = ""
	b.BackgroundColor3 = props.lip or C.lip
	b.Size = props.size or UDim2.new(0, 120, 0, 60)
	b.Position = props.pos or UDim2.new()
	b.AnchorPoint = props.anchor or Vector2.zero
	b.LayoutOrder = props.order or 0
	if props.z then
		b.ZIndex = props.z
	end
	b.Parent = parent
	corner(b, props.radius or 16)
	local face = frame(b, { name = "Face", size = UDim2.new(1, 0, 1, -LIP), color = props.color or C.face, radius = props.radius or 16, z = props.z })
	if props.top then
		gradient(face, props.top, props.color or C.face, 90)
	end
	local scale = Instance.new("UIScale")
	scale.Parent = b
	local quick = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	b.MouseEnter:Connect(function()
		TweenService:Create(scale, quick, { Scale = props.grow or 1.04 }):Play()
		pcall(UI.hover)
	end)
	b.MouseLeave:Connect(function()
		TweenService:Create(scale, quick, { Scale = 1 }):Play()
		face.Position = UDim2.new()
	end)
	b.MouseButton1Down:Connect(function()
		face.Position = UDim2.new(0, 0, 0, LIP - 2)
	end)
	b.MouseButton1Up:Connect(function()
		face.Position = UDim2.new()
	end)
	if props.onClick then
		b.MouseButton1Click:Connect(function()
			pcall(UI.click)
			props.onClick()
		end)
	end
	return b, face
end

local function paintTile(b, face, color, lip)
	b.BackgroundColor3 = lip
	face.BackgroundColor3 = color
	local g = face:FindFirstChildOfClass("UIGradient")
	if g then
		g:Destroy()
	end
end

----------------------------------------------------------------------
-- La tienda
----------------------------------------------------------------------

function SkinShop.build(gui, ctx)
	local UI, Skins = ctx.UI, ctx.Skins
	local player = Players.LocalPlayer
	local self: any = {
		mode = "shop", cat = "destacados", theme = nil, query = "", sort = "rareza",
		selected = nil, onPlay = nil, onClose = nil,
	}
	local sheet = Config.figureSheet
	-- (14/11/2026) LA CABAÑA: el diseño del dueño; se arma más abajo
	local cabin = nil

	local overlay = frame(gui, { name = "SkinShop", color = rgb(92, 60, 38), visible = false, z = 20 })
	local bg = Instance.new("UIGradient")
	bg.Rotation = 35
	-- luz cálida arriba a la izquierda, madera más oscura abajo
	bg.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, rgb(255, 236, 210)),
		ColorSequenceKeypoint.new(0.6, rgb(210, 190, 170)),
		ColorSequenceKeypoint.new(1, rgb(150, 130, 116)),
	})
	bg.Parent = overlay
	-- Tablones de madera de fondo (fijos: no cuestan nada): juntas oscuras
	-- cada 64 px y alguna veta clara.
	do
		local rng = Random.new(5)
		for i = 0, 24 do
			frame(overlay, { size = UDim2.new(1, 0, 0, 3), pos = UDim2.new(0, 0, 0, i * 64), color = rgb(40, 24, 14), alpha = 0.55 })
			for _ = 1, 2 do
				local x = rng:NextNumber()
				frame(overlay, { size = UDim2.new(0, rng:NextInteger(80, 260), 0, 2), pos = UDim2.new(x, 0, 0, i * 64 + rng:NextInteger(14, 48)), color = rgb(150, 104, 66), alpha = 0.6 })
			end
			-- la junta vertical entre dos tablas
			frame(overlay, { size = UDim2.new(0, 3, 0, 64), pos = UDim2.new(rng:NextNumber(), 0, 0, i * 64), color = rgb(40, 24, 14), alpha = 0.6 })
		end
	end

	local canvas = frame(overlay, { name = "Canvas", size = UDim2.new(0, W, 0, H), pos = UDim2.new(0.5, 0, 0.5, 0), anchor = Vector2.new(0.5, 0.5), alpha = 1 })
	local canvasScale = Instance.new("UIScale")
	canvasScale.Parent = canvas
	--[[
		(15/11/2026) PANTALLAS ANCHAS. El dueño: "la tienda se ve apiñada y
		no aprovecha todo el espacio de la pantalla; arréglalo sin dañar o
		estirar feo el modelo". En una pantalla más ancha que 16:9 (un móvil
		acostado) el lienzo se ensancha hasta 2,2:1 en vez de dejar franjas
		vacías: la cabaña se parte en tres y solo crece la parte lisa del
		centro (pergamino y tablas), la repisa gana columnas de fichas y la
		fila de arriba se reparte (ver `wide.apply`, más abajo).
	]]
	local wide = { extra = 0, apply = nil }
	local function fit()
		local size = overlay.AbsoluteSize
		if size.X > 0 then
			local w2 = math.floor(math.clamp(H * size.X / size.Y, W, H * 2.2))
			canvas.Size = UDim2.new(0, w2, 0, H)
			canvasScale.Scale = math.clamp(math.min(size.X / w2, size.Y / H), 0.4, 1.6)
			if wide.apply and w2 - W ~= wide.extra then
				wide.apply(w2 - W)
			end
		end
	end
	overlay:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)

	local function owns(skin)
		return Skins.owns(ctx.wallet(), skin, ctx.stats(), player.UserId)
	end
	local function notas()
		return player:GetAttribute("Notas") or ctx.wallet().notas or 0
	end
	local function worn(kind)
		local slot = Skins.SLOTS[kind]
		return Skins.byId(ctx.wallet()[slot.field]) or Skins.byId(slot.default)
	end
	local function rarityOf(skin)
		return Skins.RARITY[Skins.rarity(skin)] or Skins.RARITY.gratis
	end
	local function passIdFor(skin)
		local pass = Premium.pass(skin.pass or "avatar")
		return pass and pass.id or 0
	end
	local function stateOf(skin)
		local wallet, stats = ctx.wallet(), ctx.stats()
		local equipped = wallet[Skins.SLOTS[Skins.kindOf(skin)].field]
		if skin.id == equipped then
			return "equipped", "✓ Puesto"
		elseif skin.unlock and Skins.unlocked(skin, stats) and not wallet.skins[skin.id] then
			return "claim", "¡Reclámalo!"
		elseif owns(skin) then
			return "owned", "Tuyo"
		elseif skin.robux then
			return "robux", string.format("R$ %d", skin.robux)
		elseif skin.unlock then
			return "locked", "🔒"
		elseif Skins.guardianLocked(skin, stats) then
			-- un guardián que el Silencio aún tiene: silueta gris, no se vende
			return "muted", "Enmudecido"
		end
		return "price", "♪ " .. thousands(skin.price or 0)
	end

	-- La imagen de un diseño: el recorte del catálogo (si está subido), el
	-- emoji, o la muestra de la línea. Va dentro de `holder`.
	local face = nil
	local function picture(holder, skin, big)
		if skin.figure and sheet and sheet.image and sheet.image ~= "" then
			local index = 0
			for i, f in ipairs(Skins.FIGURES) do
				if f[1] == skin.figure then
					index = i - 1
				end
			end
			local cols = sheet.columns or 5
			local cell = sheet.cell or Vector2.new(176, 200)
			local crop = sheet.crop or Vector2.new(176, 172)
			local img = Instance.new("ImageLabel")
			img.Name = "Picture"
			img.BackgroundTransparency = 1
			img.Image = sheet.image
			img.ImageRectOffset = Vector2.new((index % cols) * cell.X, math.floor(index / cols) * cell.Y)
			img.ImageRectSize = crop
			img.ScaleType = Enum.ScaleType.Fit
			img.Size = UDim2.new(1, -8, 1, -8)
			img.Position = UDim2.new(0.5, 0, 0.5, 0)
			img.AnchorPoint = Vector2.new(0.5, 0.5)
			img.Parent = holder
			corner(img, 12)
			return
		end
		if skin.avatar then
			if face then
				local img = face:Clone()
				img.Size = UDim2.new(0, big and 120 or 80, 0, big and 120 or 80)
				img.Position = UDim2.new(0.5, 0, 0.5, 0)
				img.AnchorPoint = Vector2.new(0.5, 0.5)
				img.Parent = holder
			end
			return
		end
		local kind = Skins.kindOf(skin)
		--[[
			(12/11/2026) Los ADORNOS, en 3D de verdad: el adorno sobre la
			cabeza de la línea (un cubo coral), en una vitrinita. Antes era un
			icono dibujado que no se parecía al adorno.
		]]
		local def = kind == "head" and skin.deco and LineLook.DECOS[skin.deco]
		if def then
			local vf = Instance.new("ViewportFrame")
			vf.Name = "Picture"
			vf.BackgroundTransparency = 1
			vf.Size = UDim2.new(1, 0, 1, 0)
			vf.Ambient = rgb(176, 168, 160)
			vf.LightColor = rgb(255, 246, 230)
			vf.LightDirection = Vector3.new(-0.5, -1, 0.6)
			vf.Parent = holder
			local model = Instance.new("Model")
			pcall(def.build, model, rgb(232, 87, 74))
			-- los que flotan, por encima de la cabeza (como en el juego)
			if def.float then
				for _, p in ipairs(model:GetDescendants()) do
					if p:IsA("BasePart") then
						p.CFrame += Vector3.new(0, 3.3, 0)
					end
				end
			end
			local cube = Instance.new("Part")
			cube.Anchored = true
			cube.Size = Vector3.new(2.8, 2.8, 2.8)
			cube.CFrame = CFrame.new(0, -0.1, 0)
			cube.Color = rgb(232, 87, 74)
			cube.Material = Enum.Material.SmoothPlastic
			cube.Parent = model
			model.Parent = vf
			local cam = Instance.new("Camera")
			cam.FieldOfView = 30
			cam.Parent = vf
			vf.CurrentCamera = cam
			local cf, size = model:GetBoundingBox()
			local dist = size.Magnitude * 1.55 + 1
			cam.CFrame = CFrame.lookAt(cf.Position + Vector3.new(0.55, 0.42, -0.72).Unit * dist, cf.Position)
			return
		end
		if kind ~= "line" then
			local icon = label(holder, ICONS[skin.id] or "✨", { font = FONT.display, textSize = big and 96 or 58, size = UDim2.new(1, 0, 1, skin.ribbon and -14 or 0) })
			icon.TextTransparency = (ICONS[skin.id] == "🚫") and 0.5 or 0
			if skin.ribbon then
				local bar = frame(holder, { size = UDim2.new(0.74, 0, 0, 8), pos = UDim2.new(0.13, 0, 1, -16), color = C.white, radius = 4 })
				local colors = skin.ribbon.rainbow and Skins.RAINBOW or skin.ribbon.colors
				local keys = {}
				for i, c in ipairs(colors) do
					table.insert(keys, ColorSequenceKeypoint.new((i - 1) / math.max(#colors - 1, 1), c))
				end
				if #keys == 1 then
					table.insert(keys, ColorSequenceKeypoint.new(1, colors[1]))
				end
				local g = Instance.new("UIGradient")
				g.Color = ColorSequence.new(keys)
				g.Parent = bar
			end
			return
		end
		--[[
			(14/11/2026) LAS LÍNEAS, EN 3D DE VERDAD. El dueño: "las portadas de
			las líneas como cristal, plata, etc. se ven mal" (eran tres
			rectángulos planos). Ahora: la línea corriendo en zigzag sobre su
			camino blanco, hecha de cubos con su material de verdad
			(Skins.apply: cristal, metal, rayas, degradados, colores por tramo),
			vista desde arriba y de lado como en el juego.
		]]
		local theme = ctx.theme()
		local vf = Instance.new("ViewportFrame")
		vf.Name = "Picture"
		vf.BackgroundTransparency = 1
		vf.Size = UDim2.new(1, 0, 1, 0)
		vf.Ambient = rgb(190, 182, 176)
		vf.LightColor = rgb(255, 248, 236)
		vf.LightDirection = Vector3.new(-0.45, -1, 0.3)
		vf.Parent = holder
		local model = Instance.new("Model")
		local LW = 1.4
		-- (de izquierda a derecha: la foto de la tarjeta es ancha y baja)
		local PATHL = { Vector3.new(-9, 0, 2.5), Vector3.new(-4, 0, 2.5), Vector3.new(-4, 0, -0.5), Vector3.new(2, 0, -0.5), Vector3.new(2, 0, -3.5), Vector3.new(8, 0, -3.5) }
		local idx = 0
		for i = 1, #PATHL - 1 do
			local a, b = PATHL[i], PATHL[i + 1]
			local dir = (b - a).Unit
			local len = (b - a).Magnitude
			-- el camino: losa blanca con canto lila (como en el juego)
			local mid = (a + b) / 2
			local along = math.abs(dir.X) > 0
			local slab = Instance.new("Part")
			slab.Anchored = true
			slab.Size = along and Vector3.new(len + LW + 1, 0.5, LW + 1) or Vector3.new(LW + 1, 0.5, len + LW + 1)
			slab.CFrame = CFrame.new(mid - Vector3.new(0, LW / 2 + 0.25, 0))
			slab.Color = rgb(246, 242, 238)
			slab.Material = Enum.Material.SmoothPlastic
			slab.Parent = model
			local side = slab:Clone()
			side.Size = slab.Size + Vector3.new(0, 0.6, 0)
			side.CFrame = slab.CFrame * CFrame.new(0, -0.55, 0)
			side.Color = rgb(170, 152, 214)
			side.Parent = model
			-- la línea: un cubo por paso (así se ven las rayas y los degradados)
			local steps = math.max(1, math.floor(len / LW + 0.5))
			for k = 0, steps - 1 do
				idx += 1
				local cube = Instance.new("Part")
				cube.Anchored = true
				cube.Size = Vector3.one * LW
				cube.CFrame = CFrame.new(a + dir * (k * len / steps))
				Skins.apply(cube, skin, theme, idx)
				cube.Parent = model
			end
		end
		do
			-- la punta, al final
			idx += 1
			local tip = Instance.new("Part")
			tip.Anchored = true
			tip.Size = Vector3.one * LW
			tip.CFrame = CFrame.new(PATHL[#PATHL])
			Skins.apply(tip, skin, theme, idx)
			tip.Parent = model
		end
		model.Parent = vf
		local cam = Instance.new("Camera")
		cam.FieldOfView = 30
		cam.Parent = vf
		vf.CurrentCamera = cam
		local center = Vector3.new(-0.5, -0.4, -0.5)
		cam.CFrame = CFrame.lookAt(center + Vector3.new(0, 14.5, 12.5), center)
	end

	------------------------------------------------------------------
	-- Arriba
	------------------------------------------------------------------

	local title = label(canvas, "TIENDA", { font = FONT.display, textSize = 46, color = C.white, align = "Left", size = UDim2.new(0, 420, 0, 52), pos = UDim2.new(0, 26, 0, 14) })
	local titleStroke = Instance.new("UIStroke")
	titleStroke.Color = C.accentLip
	titleStroke.Thickness = 3
	titleStroke.Parent = title
	local subtitle = label(canvas, "", { textSize = 14, color = C.inkSoft, align = "Left", size = UDim2.new(0, 600, 0, 18), pos = UDim2.new(0, 28, 0, 66) })

	local close, closeFace = tile(UI, canvas, { name = "Close", size = UDim2.new(0, 58, 0, 58), pos = UDim2.new(1, -22, 0, 16), anchor = Vector2.new(1, 0), radius = 18, color = C.coral, lip = C.coralLip, grow = 1.08 })
	label(closeFace, "✕", { font = FONT.display, textSize = 28, color = C.white, size = UDim2.new(1, 0, 1, 0) })

	local _, notasFace = tile(UI, canvas, { name = "Notas", size = UDim2.new(0, 210, 0, 58), pos = UDim2.new(1, -94, 0, 16), anchor = Vector2.new(1, 0), radius = 18, color = C.butter, lip = C.butterLip, top = rgb(255, 238, 170), grow = 1.02 })
	local notasLabel = label(notasFace, "", { font = FONT.display, textSize = 24, color = rgb(110, 70, 0), size = UDim2.new(1, 0, 1, 0) })

	if ctx.openTitles then
		local _, titlesFace = tile(UI, canvas, {
			name = "Titles", size = UDim2.new(0, 140, 0, 58), pos = UDim2.new(1, -318, 0, 16), anchor = Vector2.new(1, 0), radius = 18,
			color = rgb(255, 172, 204), lip = rgb(220, 110, 156), top = rgb(255, 214, 230),
			onClick = function()
				self.close()
				ctx.openTitles()
			end,
		})
		label(titlesFace, "🏷️ Títulos", { font = FONT.display, textSize = 19, color = rgb(120, 30, 70), size = UDim2.new(1, 0, 1, 0) })
	end

	local testerChip = frame(canvas, { name = "Tester", size = UDim2.new(0, 230, 0, 24), pos = UDim2.new(0, 470, 0, 32), color = C.butter, radius = 12, visible = false })
	label(testerChip, "🔓  Cuenta de prueba: todo tuyo", { textSize = 12, color = rgb(90, 60, 0), size = UDim2.new(1, 0, 1, 0) })

	local function refreshNotas()
		-- (en la cabaña ya hay una moneda dibujada al lado: solo el número)
		notasLabel.Text = cabin and thousands(notas()) or ("♪ " .. thousands(notas()))
	end
	player:GetAttributeChangedSignal("Notas"):Connect(function()
		if overlay.Visible then
			refreshNotas()
		end
	end)

	------------------------------------------------------------------
	-- La vitrina (izquierda): lo más grande de la pantalla
	------------------------------------------------------------------

	local heroOuter = frame(canvas, { name = "Hero", size = UDim2.new(0, 560, 0, 620), pos = UDim2.new(0, 22, 0, 90), color = C.lip, radius = 26 })
	local hero = frame(heroOuter, { name = "Face", size = UDim2.new(1, 0, 1, -LIP), color = C.face, radius = 26 })
	local stageBack = frame(hero, { name = "Stage", size = UDim2.new(1, -24, 0, 352), pos = UDim2.new(0, 12, 0, 12), color = C.white, radius = 20 })
	local stageGradient = gradient(stageBack, rgb(236, 228, 255), rgb(206, 196, 246), 90)
	local viewport = Instance.new("ViewportFrame")
	viewport.Name = "Vitrina"
	viewport.BackgroundTransparency = 1
	viewport.Size = UDim2.new(1, 0, 1, 0)
	viewport.Ambient = rgb(200, 196, 220)
	viewport.LightColor = rgb(255, 252, 245)
	viewport.LightDirection = Vector3.new(-0.6, -1, -0.8)
	viewport.Parent = stageBack
	corner(viewport, 20)
	local world = Instance.new("WorldModel")
	world.Parent = viewport
	local vcam = Instance.new("Camera")
	vcam.FieldOfView = 34
	vcam.Parent = viewport
	viewport.CurrentCamera = vcam

	local hintLabel = label(stageBack, "", { textSize = 11, color = C.inkSoft, size = UDim2.new(0, 280, 0, 16), pos = UDim2.new(0.5, 0, 0, 10), anchor = Vector2.new(0.5, 0) })
	local controls = frame(stageBack, { name = "Controls", size = UDim2.new(1, -20, 0, 44), pos = UDim2.new(0.5, 0, 1, -10), anchor = Vector2.new(0.5, 1), alpha = 1 })
	local controlsLayout = Instance.new("UIListLayout")
	controlsLayout.FillDirection = Enum.FillDirection.Horizontal
	controlsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	controlsLayout.Padding = UDim.new(0, 8)
	controlsLayout.SortOrder = Enum.SortOrder.LayoutOrder
	controlsLayout.Parent = controls
	local function control(text, order, width, onClick)
		local b, f = tile(UI, controls, { name = text, size = UDim2.new(0, width, 1, 0), order = order, radius = 14, color = C.white, lip = C.lip, onClick = onClick })
		local l = label(f, text, { font = FONT.display, textSize = 15, size = UDim2.new(1, 0, 1, 0) })
		return b, l
	end

	-- La ficha del elegido, bajo la vitrina.
	local rarityChip = frame(hero, { name = "Rarity", size = UDim2.new(0, 120, 0, 28), pos = UDim2.new(0, 20, 0, 378), color = C.gold, radius = 14 })
	local rarityLabel = label(rarityChip, "", { font = FONT.display, textSize = 14, color = C.white, size = UDim2.new(1, 0, 1, 0) })
	local kindLabel = label(hero, "", { textSize = 13, color = C.inkSoft, align = "Left", size = UDim2.new(0, 280, 0, 28), pos = UDim2.new(0, 150, 0, 378) })
	local nameLabel = label(hero, "", { font = FONT.display, textSize = 36, align = "Left", size = UDim2.new(1, -40, 0, 42), pos = UDim2.new(0, 20, 0, 410) })
	nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
	local descLabel = label(hero, "", { font = FONT.body, textSize = 15, color = C.inkSoft, align = "Left", valign = "Top", wrap = true, size = UDim2.new(1, -40, 0, 42), pos = UDim2.new(0, 20, 0, 456) })
	local priceLabel = label(hero, "", { font = FONT.display, textSize = 34, color = C.gold, align = "Left", size = UDim2.new(0, 230, 0, 64), pos = UDim2.new(0, 20, 0, 516) })
	local action, actionFace = tile(UI, hero, { name = "Action", size = UDim2.new(0, 280, 0, 72), pos = UDim2.new(1, -20, 0, 506), anchor = Vector2.new(1, 0), radius = 22, color = C.mint, lip = C.mintLip, grow = 1.05 })
	local actionLabel = label(actionFace, "", { font = FONT.display, textSize = 26, color = C.white, size = UDim2.new(1, -10, 1, 0), pos = UDim2.new(0, 5, 0, 0) })
	local secondary, secondaryFace = tile(UI, hero, { name = "Secondary", size = UDim2.new(0, 108, 0, 34), pos = UDim2.new(1, -20, 0, 376), anchor = Vector2.new(1, 0), radius = 12, color = C.soft, lip = C.lip })
	label(secondaryFace, "Quitar", { font = FONT.display, textSize = 15, color = C.inkSoft, size = UDim2.new(1, 0, 1, 0) })
	secondary.Visible = false
	local noteLabel = label(hero, "", { textSize = 12, color = C.inkSoft, align = "Left", wrap = true, size = UDim2.new(1, -40, 0, 18), pos = UDim2.new(0, 20, 0, 588) })

	------------------------------------------------------------------
	-- Derecha: secciones, buscar, y las fichas
	------------------------------------------------------------------

	local right = frame(canvas, { name = "Right", size = UDim2.new(0, 666, 0, 626), pos = UDim2.new(0, 596, 0, 88), alpha = 1 })
	local tabs = frame(right, { name = "Tabs", size = UDim2.new(1, 0, 0, 70), alpha = 1 })
	local tabsLayout = Instance.new("UIListLayout")
	tabsLayout.FillDirection = Enum.FillDirection.Horizontal
	tabsLayout.Padding = UDim.new(0, 6)
	tabsLayout.SortOrder = Enum.SortOrder.LayoutOrder
	tabsLayout.Parent = tabs
	local tabTiles = {}

	local searchOuter = frame(right, { name = "SearchOuter", size = UDim2.new(0, 360, 0, 46), pos = UDim2.new(0, 0, 0, 78), color = C.lip, radius = 23 })
	local searchBox = Instance.new("TextBox")
	searchBox.Name = "Search"
	searchBox.ClearTextOnFocus = false
	searchBox.Text = ""
	searchBox.PlaceholderText = "🔎  Buscar: dragón, oso, fuego, oro…"
	searchBox.PlaceholderColor3 = C.inkDim
	searchBox.Font = FONT.bold
	searchBox.TextSize = 15
	searchBox.TextColor3 = C.ink
	searchBox.TextXAlignment = Enum.TextXAlignment.Left
	searchBox.BackgroundColor3 = C.white
	searchBox.BorderSizePixel = 0
	searchBox.Size = UDim2.new(1, 0, 1, -4)
	searchBox.Parent = searchOuter
	corner(searchBox, 23)
	local searchPad = Instance.new("UIPadding")
	searchPad.PaddingLeft = UDim.new(0, 18)
	searchPad.PaddingRight = UDim.new(0, 18)
	searchPad.Parent = searchBox

	local SORTS = { { "rareza", "Rareza" }, { "precio", "Precio" }, { "nombre", "Nombre" } }
	local sortTile, sortFace = tile(UI, right, { name = "Sort", size = UDim2.new(0, 190, 0, 46), pos = UDim2.new(1, 0, 0, 78), anchor = Vector2.new(1, 0), radius = 18, color = C.white, lip = C.lip })
	local sortLabel = label(sortFace, "", { font = FONT.display, textSize = 15, size = UDim2.new(1, 0, 1, 0) })

	-- (14/11/2026) las Pistas no caben en una fila: se desliza de lado
	local themeRow = Instance.new("ScrollingFrame")
	themeRow.Name = "Themes"
	themeRow.BackgroundTransparency = 1
	themeRow.BorderSizePixel = 0
	themeRow.Size = UDim2.new(1, 0, 0, 40)
	themeRow.Position = UDim2.new(0, 0, 0, 132)
	themeRow.ScrollingDirection = Enum.ScrollingDirection.X
	themeRow.AutomaticCanvasSize = Enum.AutomaticSize.X
	themeRow.CanvasSize = UDim2.new()
	themeRow.ScrollBarThickness = 4
	themeRow.ScrollBarImageColor3 = C.accent
	themeRow.Visible = false
	themeRow.Parent = right
	local themeLayout = Instance.new("UIListLayout")
	themeLayout.FillDirection = Enum.FillDirection.Horizontal
	themeLayout.Padding = UDim.new(0, 6)
	themeLayout.SortOrder = Enum.SortOrder.LayoutOrder
	themeLayout.Parent = themeRow
	local themeTiles = {}

	local content = Instance.new("ScrollingFrame")
	content.Name = "Content"
	content.BackgroundTransparency = 1
	content.BorderSizePixel = 0
	content.ScrollBarThickness = 7
	content.ScrollBarImageColor3 = C.accent
	content.AutomaticCanvasSize = Enum.AutomaticSize.Y
	content.CanvasSize = UDim2.new()
	content.ScrollingDirection = Enum.ScrollingDirection.Y
	content.Parent = right
	local contentLayout = Instance.new("UIListLayout")
	contentLayout.Padding = UDim.new(0, 12)
	contentLayout.SortOrder = Enum.SortOrder.LayoutOrder
	contentLayout.Parent = content
	local contentPad = Instance.new("UIPadding")
	contentPad.PaddingTop = UDim.new(0, 6)
	contentPad.PaddingBottom = UDim.new(0, 14)
	contentPad.PaddingLeft = UDim.new(0, 4)
	contentPad.PaddingRight = UDim.new(0, 10)
	contentPad.Parent = content

	local emptyLabel = label(right, "", { textSize = 16, color = C.inkSoft, wrap = true, size = UDim2.new(1, -40, 0, 60), pos = UDim2.new(0.5, 0, 0, 240), anchor = Vector2.new(0.5, 0), visible = false })
	emptyLabel.Visible = false

	------------------------------------------------------------------
	-- Las dos escenas de la vitrina
	------------------------------------------------------------------

	local function part(parent, size, cf, color, material)
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide = false
		p.CastShadow = false
		p.Size = size
		p.CFrame = cf
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = parent
		return p
	end

	-- El zigzag: líneas, estelas y adornos corriendo, como al jugar.
	local zig = Instance.new("Folder")
	zig.Name = "Zigzag"
	local PATH = { Vector3.new(0, 0, 0), Vector3.new(16, 0, 0), Vector3.new(16, 0, 12), Vector3.new(28, 0, 12), Vector3.new(28, 0, 24), Vector3.new(40, 0, 24) }
	local LINE = 1.2
	for i = 1, #PATH - 1 do
		local a, b = PATH[i], PATH[i + 1]
		local mid = (a + b) / 2
		local len = (b - a).Magnitude
		local horizontal = math.abs(b.X - a.X) > 0
		part(zig, horizontal and Vector3.new(len + 3, 1, 3) or Vector3.new(3, 1, len + 3), CFrame.new(mid - Vector3.new(0, 0.5, 0)), rgb(252, 250, 255))
		part(zig, horizontal and Vector3.new(len + 3, 2, 3) or Vector3.new(3, 2, len + 3), CFrame.new(mid - Vector3.new(0, 2, 0)), rgb(150, 132, 230))
	end
	local zigSegments = {}
	for i = 1, #PATH - 1 do
		zigSegments[i] = part(zig, Vector3.new(LINE, LINE, LINE), CFrame.new(PATH[i] + Vector3.new(0, LINE / 2, 0)), C.white)
	end
	local zigCenter = Vector3.new(20, 0, 12)

	-- El pedestal: un personaje 3D (él es la línea: no hay línea detrás).
	local ped = Instance.new("Folder")
	ped.Name = "Pedestal"
	local FIG = 3
	local floorY = -FIG / 2
	local disc = part(ped, Vector3.new(0.8, 24, 24), CFrame.new(0, floorY - 0.4, 0) * CFrame.Angles(0, 0, math.rad(90)), rgb(255, 255, 255))
	disc.Shape = Enum.PartType.Cylinder
	local rim = part(ped, Vector3.new(0.6, 25.4, 25.4), CFrame.new(0, floorY - 0.75, 0) * CFrame.Angles(0, 0, math.rad(90)), C.accent, Enum.Material.Neon)
	rim.Shape = Enum.PartType.Cylinder
	local base = part(ped, Vector3.new(3, 27, 27), CFrame.new(0, floorY - 2.4, 0) * CFrame.Angles(0, 0, math.rad(90)), rgb(196, 186, 240))
	base.Shape = Enum.PartType.Cylinder
	local stripes = {}
	for i = 1, 6 do
		stripes[i] = part(ped, Vector3.new(FIG + 1.4, 0.06, 0.45), CFrame.new(0, floorY + 0.03, -10 + i * 3.4), C.accent, Enum.Material.Neon)
		stripes[i].Transparency = 0.6
	end
	-- La línea de cerca (líneas y adornos, 03/11/2026: "se ve desde lejos,
	-- muy mal"): la punta en el centro y cuatro tramos detrás, para que se
	-- vean las rayas y los degradados.
	local pedLine = {}
	for i = 0, 4 do
		pedLine[i] = part(ped, Vector3.new(FIG, FIG, i == 0 and FIG or 2.6), CFrame.new(0, 0, 6), C.white)
	end

	local view = {
		scene = nil, look = nil, figure = nil, steady = false,
		yaw = math.rad(205), pitch = math.rad(16), dist = 24,
		dragging = false, lastDrag = nil, autoSpin = true, idleSince = 0,
		running = true, facing = 0, turnSign = 1, loopStart = os.clock(), last = os.clock(),
		stripeShift = 0, crashing = false,
	}

	local _, runLabel = control("🧍 Quieto", 1, 116, function()
		view.running = not view.running
	end)
	local turnTile = control("↪ Girar", 2, 100, function()
		if view.figure and not view.steady then
			view.facing += view.turnSign * math.rad(90)
			pcall(view.figure.notifyTurn, view.figure, view.turnSign)
			view.turnSign = -view.turnSign
		end
	end)
	local crashTile, crashLabel = control("💥 Choque", 3, 114, function()
		if view.figure and not view.crashing then
			view.crashing = true
			pcall(view.figure.die, view.figure)
			task.delay(1.7, function()
				if view.figure then
					pcall(view.figure.revive, view.figure)
				end
				view.crashing = false
			end)
		end
	end)
	control("＋", 4, 46, function()
		view.dist = math.clamp(view.dist * 0.82, 10, 46)
	end)
	control("－", 5, 46, function()
		view.dist = math.clamp(view.dist * 1.2, 10, 46)
	end)

	viewport.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			view.dragging = true
			view.lastDrag = input.Position
			view.autoSpin = false
		end
	end)
	viewport.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseWheel then
			view.dist = math.clamp(view.dist * (input.Position.Z > 0 and 0.88 or 1.14), 10, 46)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if view.dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - (view.lastDrag or input.Position)
			view.lastDrag = input.Position
			view.yaw -= delta.X * 0.012
			view.pitch = math.clamp(view.pitch + delta.Y * 0.008, math.rad(-5), math.rad(60))
			view.idleSince = os.clock()
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and view.dragging then
			view.dragging = false
			view.idleSince = os.clock()
		end
	end)

	local function clearScenes()
		if view.look then
			view.look:destroy()
			view.look = nil
		end
		if view.figure then
			pcall(view.figure.destroy, view.figure)
			view.figure = nil
		end
		zig.Parent = nil
		ped.Parent = nil
	end

	local function showZig(skin)
		clearScenes()
		view.scene = "zig"
		zig.Parent = world
		local kind = Skins.kindOf(skin)
		local function pick(k)
			return kind == k and skin or worn(k)
		end
		local line = pick("line")
		for i, seg in ipairs(zigSegments) do
			Skins.apply(seg, line, ctx.theme(), i)
		end
		view.look = LineLook.new(world, {
			line = line, trail = pick("trail"), head = pick("head"),
			theme = ctx.theme(), viewport = true, scale = LINE / 2.8, lineHeight = LINE,
			runnerTemplate = LineLook.runnerTemplate(player.UserId),
		})
		view.loopStart = os.clock()
		controls.Visible = false
		hintLabel.Text = "Así se ve al jugar"
	end

	local function showFigure(skin)
		clearScenes()
		view.scene = "ped"
		ped.Parent = world
		view.facing = 0
		view.crashing = false
		view.dist = 24
		view.pitch = math.rad(16)
		view.focusZ = 0
		view.steady = Skins.FIGURE_STEADY ~= nil and Skins.FIGURE_STEADY[skin.figure or ""] == true
		controls.Visible = true
		turnTile.Visible = not view.steady
		crashTile.Visible = skin.figure ~= nil
		hintLabel.Text = "Arrastra para girar · rueda o ＋ − para acercar"
		if not skin.figure then
			-- Una línea o un adorno: la línea de cerca con el adorno puesto.
			local kind = Skins.kindOf(skin)
			local line = kind == "line" and skin or worn("line")
			local head = kind == "head" and skin or worn("head")
			for i = 0, 4 do
				Skins.apply(pedLine[i], line, ctx.theme(), i + 1)
			end
			-- La linea mide ~13 de largo: se mira su centro, desde mas lejos
			-- (13/11/2026: de cerca solo se veia un bloque cortado).
			view.dist = kind == "head" and 14 or 25
			view.pitch = math.rad(kind == "head" and 22 or 30)
			view.focusZ = kind == "head" and 0 or 6
			local ok, look = pcall(function()
				return LineLook.new(world, {
					line = line, head = head, theme = ctx.theme(), viewport = true,
					scale = FIG / 2.8, lineHeight = FIG,
					runnerTemplate = line.avatar and LineLook.runnerTemplate(player.UserId) or nil,
				})
			end)
			if ok then
				view.look = look
			else
				warn("[SkinShop] vista de la línea: " .. tostring(look))
			end
			return
		end
		for i = 0, 4 do
			pedLine[i].Transparency = 1
		end
		local ok, inst = pcall(function()
			return lineSkins().create(skin.figure, { parent = ped, scale = FIG, decor = false, estela = false })
		end)
		if ok then
			view.figure = inst
			-- (14/11/2026) un guardián enmudecido: una ESTATUA GRIS (el
			-- Silencio le quitó el color), con sus sombras para que se lea
			if (stateOf(skin)) == "muted" and inst and inst.model then
				for _, d in ipairs(inst.model:GetDescendants()) do
					if d:IsA("BasePart") then
						local c = d.Color
						local lum = 0.3 * c.R + 0.59 * c.G + 0.11 * c.B
						local g = 0.34 + lum * 0.42
						d.Color = Color3.new(g, g, g * 1.04)
						d.Material = Enum.Material.SmoothPlastic
						d.Reflectance = 0
						if d:IsA("MeshPart") then
							d.TextureID = ""
						end
					elseif d:IsA("SurfaceAppearance") then
						d:Destroy()
					elseif d:IsA("Decal") or d:IsA("Texture") then
						d.Transparency = 1
					elseif d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Light") then
						d.Enabled = false
					end
				end
			end
		else
			warn("[SkinShop] no se pudo armar " .. tostring(skin.figure) .. ": " .. tostring(inst))
		end
	end

	local function stepZig()
		local total = 0
		for i = 1, #PATH - 1 do
			total += (PATH[i + 1] - PATH[i]).Magnitude
		end
		local d = ((os.clock() - view.loopStart) * 12) % (total + 10)
		local acc = 0
		local headAt, headDir = PATH[#PATH], (PATH[#PATH] - PATH[#PATH - 1]).Unit
		for i, seg in ipairs(zigSegments) do
			local a, b = PATH[i], PATH[i + 1]
			local len = (b - a).Magnitude
			local along = math.clamp(d - acc, 0, len)
			local dir = (b - a).Unit
			local p = a + dir * along
			if along <= 0 then
				seg.Size = Vector3.new(0.1, 0.1, 0.1)
				seg.CFrame = CFrame.new(a + Vector3.new(0, -5, 0))
			else
				seg.Size = Vector3.new(LINE, LINE, along + LINE)
				seg.CFrame = CFrame.lookAt((a + p) / 2 + Vector3.new(0, LINE / 2, 0), p + Vector3.new(0, LINE / 2, 0) + dir * 0.01)
			end
			acc += len
			if along > 0 and along < len then
				headAt, headDir = p + dir * (LINE / 2), dir
			end
		end
		if view.look then
			view.look:update(headAt + Vector3.new(0, LINE / 2, 0), headDir, false)
		end
		vcam.CFrame = CFrame.lookAt(zigCenter + Vector3.new(-30, 52, 46), zigCenter)
	end

	local function stepPed(dt)
		if not view.dragging and (view.autoSpin or os.clock() - view.idleSince > 3) then
			view.autoSpin = true
			view.yaw += dt * 0.35
		end
		local dir = Vector3.new(-math.sin(view.facing), 0, -math.cos(view.facing))
		local head = CFrame.lookAt(Vector3.zero, dir)
		for i = 0, 4 do
			pedLine[i].CFrame = head * CFrame.new(0, 0, i == 0 and 0 or (FIG / 2 + 2.6 * (i - 0.5)))
		end
		if view.look then
			view.look:update(Vector3.zero, dir, false)
		end
		view.stripeShift = (view.stripeShift + dt * (view.running and 10 or 0)) % 3.4
		for i, s in ipairs(stripes) do
			local z = ((i * 3.4 + view.stripeShift) % 20.4) - 10.2
			s.CFrame = head * CFrame.new(0, floorY + 0.03, z)
			-- (en la cabaña no se ven: el pedestal es el del dibujo)
			s.Transparency = (cabin and cabin.on) and 1 or (0.5 + math.abs(z) / 22)
		end
		if view.figure then
			pcall(view.figure.update, view.figure, dt, head, { direction = dir, speed = view.running and 8 * FIG or 0 })
		end
		local target = (head * CFrame.new(0, view.look and FIG * 0.7 or FIG * 0.45, view.focusZ or 0)).Position
		local offset = Vector3.new(math.sin(view.yaw) * math.cos(view.pitch), math.sin(view.pitch), math.cos(view.yaw) * math.cos(view.pitch)) * view.dist
		vcam.CFrame = CFrame.lookAt(target + offset, target)
		runLabel.Text = view.running and "🧍 Quieto" or "🏃 Correr"
		crashLabel.Text = view.crashing and "…" or "💥 Choque"
	end

	------------------------------------------------------------------
	-- Las fichas
	------------------------------------------------------------------

	local cards = {} -- [id] = { button, face, tag, tagFace, tagLabel, badge, pick }
	local choose
	local refresh

	local function tagStyle(skin)
		local state, text = stateOf(skin)
		if state == "equipped" then
			return text, C.mint, C.mintLip, C.white
		elseif state == "owned" then
			return text, C.sky, C.skyLip, C.white
		elseif state == "robux" then
			return text, C.robux, C.butterLip, rgb(90, 60, 0)
		elseif state == "claim" then
			return text, C.butter, C.butterLip, rgb(90, 60, 0)
		elseif state == "locked" then
			return "🔒 " .. (skin.desc or ""), C.grey, C.greyLip, C.inkSoft
		elseif state == "muted" then
			return text, rgb(92, 90, 96), rgb(56, 54, 60), rgb(214, 210, 216)
		end
		-- Con precio: en ROJO si no te alcanza (guía de UI de Roblox).
		local afford = (skin.price or 0) <= notas()
		return text, C.white, C.lip, afford and C.gold or C.red
	end

	local function updateCard(skin)
		local card = cards[skin.id]
		if not card then
			return
		end
		local text, color, lip, ink = tagStyle(skin)
		card.tag.BackgroundColor3 = lip
		card.tagFace.BackgroundColor3 = color
		card.tagLabel.Text = text
		card.tagLabel.TextColor3 = ink
		card.badge.Visible = (stateOf(skin)) == "equipped"
		card.pick.Enabled = self.selected ~= nil and self.selected.id == skin.id
	end

	local function makeCard(parent, skin, order, size)
		local rarity = rarityOf(skin)
		local big = size ~= nil and size.X.Scale > 0.5
		--[[
			(12/11/2026) El dueño: "las imágenes tienen un fondo negro que se ve
			mal, y los colores hacen cierto desorden visual". Todas las fichas
			con el mismo marco de madera; la foto, en una VITRINA oscura del
			mismo tono que el fondo de las fotos (así no queda un recuadro
			negro sobre un color), y la rareza solo en una franja fina y en
			su nombre.
		]]
		local b, f = tile(UI, parent, {
			name = skin.id, size = size or UDim2.new(0, 150, 0, 204), order = order, radius = 20,
			color = C.face, lip = C.lip, grow = big and 1.02 or 1.05,
			onClick = function()
				choose(skin)
			end,
		})
		local pick = stroke(f, C.accent, 4, 0)
		pick.Name = "Pick"
		pick.Enabled = false
		-- La foto, sobre el color de su rareza.
		local photoH = 112
		local photo = frame(f, { name = "Photo", size = big and UDim2.new(0, 190, 1, -16) or UDim2.new(1, -14, 0, photoH), pos = UDim2.new(0, 7, 0, 7), color = rgb(18, 19, 28), radius = 16 })
		gradient(photo, rgb(46, 46, 64), rgb(18, 19, 28), 90)
		photo.ClipsDescendants = true
		picture(photo, skin, big)
		-- Enmudecido: su silueta gris (el Silencio le quitó el color)
		if (stateOf(skin)) == "muted" then
			local pic = photo:FindFirstChild("Picture")
			if pic and pic:IsA("ImageLabel") then
				pic.ImageColor3 = rgb(150, 150, 158)
				-- un velo gris encima: casi sin color, como la estatua
				local veil = frame(photo, { name = "Veil", size = UDim2.new(1, 0, 1, 0), color = rgb(116, 114, 122), radius = 16 })
				veil.BackgroundTransparency = 0.32
				veil.ZIndex = pic.ZIndex + 1
			elseif pic and pic:IsA("TextLabel") then
				pic.TextTransparency = 0.7
			end
		end
		frame(photo, { name = "RarityStrip", size = UDim2.new(1, 0, 0, 4), pos = UDim2.new(0, 0, 1, -4), color = rarity.color })
		local badge = frame(f, { name = "Equipped", size = UDim2.new(0, 30, 0, 30), pos = big and UDim2.new(0, 166, 0, 12) or UDim2.new(1, -12, 0, 12), anchor = big and Vector2.zero or Vector2.new(1, 0), color = C.mint, radius = 15 })
		stroke(badge, C.white, 2, 0)
		label(badge, "✓", { font = FONT.display, textSize = 17, color = C.white, size = UDim2.new(1, 0, 1, 0) })
		if big then
			label(f, "⭐ DESTACADO DEL DÍA", { font = FONT.display, textSize = 14, color = C.accent, align = "Left", size = UDim2.new(1, -230, 0, 18), pos = UDim2.new(0, 212, 0, 16) })
			label(f, skin.name, { font = FONT.display, textSize = 30, align = "Left", size = UDim2.new(1, -230, 0, 36), pos = UDim2.new(0, 212, 0, 36) })
			label(f, rarity.label .. "  ·  " .. (skin.theme or KIND[Skins.kindOf(skin)].label), { font = FONT.display, textSize = 14, color = rarity.color, align = "Left", size = UDim2.new(1, -230, 0, 18), pos = UDim2.new(0, 212, 0, 74) })
			label(f, skin.desc or "", { font = FONT.body, textSize = 13, color = C.inkSoft, align = "Left", valign = "Top", wrap = true, size = UDim2.new(1, -230, 0, 34), pos = UDim2.new(0, 212, 0, 96) })
		else
			local n = label(f, skin.name, { font = FONT.display, textSize = 16, wrap = true, size = UDim2.new(1, -10, 0, 36), pos = UDim2.new(0, 5, 0, photoH + 10) })
			n.TextYAlignment = Enum.TextYAlignment.Top
			label(f, rarity.label, { font = FONT.display, textSize = 12, color = rarity.color, size = UDim2.new(1, 0, 0, 14), pos = UDim2.new(0, 0, 0, photoH + 44) })
		end
		local tag = frame(f, { name = "Tag", size = big and UDim2.new(0, 170, 0, 38) or UDim2.new(1, -18, 0, 28), pos = big and UDim2.new(0, 212, 1, -50) or UDim2.new(0.5, 0, 1, -8), anchor = big and Vector2.zero or Vector2.new(0.5, 1), color = C.lip, radius = 12 })
		local tagFace = frame(tag, { name = "Face", size = UDim2.new(1, 0, 1, -3), color = C.white, radius = 12 })
		local tagLabel = label(tagFace, "", { font = FONT.display, textSize = big and 18 or 15, size = UDim2.new(1, -6, 1, 0), pos = UDim2.new(0, 3, 0, 0) })
		tagLabel.TextTruncate = Enum.TextTruncate.AtEnd
		cards[skin.id] = { button = b, face = f, tag = tag, tagFace = tagFace, tagLabel = tagLabel, badge = badge, pick = pick }
		updateCard(skin)
		return b
	end

	-- Lo que sale en cada sección.
	--[[
		(14/11/2026) La portada destaca lo de la LÍNEA: el destacado del día
		es una línea o un adorno de los caros, y "más para tu línea" mezcla
		las dos (4 líneas y 4 adornos), cambiando cada día. Los guardianes
		tienen su propio cartel.
	]]
	local function featured()
		local byKind = { line = {}, head = {} }
		for _, s in ipairs(Skins.LIST) do
			local kind = Skins.kindOf(s)
			-- (las casi invisibles no lucen en la portada)
			if byKind[kind] and Skins.visible(s) and s.price and not s.robux and not s.unlock and not s.avatar and (s.transparency or 0) < 0.5 then
				table.insert(byKind[kind], s)
			end
		end
		local day = Skins.today()
		local stars = {}
		for _, list in pairs(byKind) do
			table.sort(list, function(a, b)
				if a.price ~= b.price then
					return a.price > b.price
				end
				return a.id < b.id
			end)
			for k = 1, math.min(4, #list) do
				table.insert(stars, list[k])
			end
		end
		table.sort(stars, function(a, b)
			return a.id < b.id
		end)
		local hero = stars[(day * 7) % math.max(#stars, 1) + 1]
		local list, seen = {}, { [hero and hero.id or ""] = true }
		for _, want in ipairs({ { "line", 4 }, { "head", 4 } }) do
			local pool = byKind[want[1]]
			local got, k = 0, 0
			while got < want[2] and k < #pool * 2 do
				k += 1
				local s = pool[(day * 11 + k * 7) % math.max(#pool, 1) + 1]
				if s and not seen[s.id] then
					seen[s.id] = true
					got += 1
					table.insert(list, s)
				end
			end
		end
		return hero, list
	end

	local function itemsFor(cat)
		local list = {}
		local q = plain(self.query)
		if #q >= 2 then
			for _, s in ipairs(Skins.LIST) do
				if Skins.visible(s) and string.find(plain(s.name .. " " .. (s.desc or "") .. " " .. (s.theme or "")), q, 1, true) then
					table.insert(list, s)
				end
			end
			return list
		end
		for _, s in ipairs(Skins.LIST) do
			local ok
			if not Skins.visible(s) then
				ok = false -- retirados (03/11/2026): ni en "Lo mío"
			elseif cat == "figuras" then
				ok = Skins.kindOf(s) == "figure" and (self.theme == nil or pistaKey(s.id) == self.theme or s.id == "sinfigura")
			elseif cat == "mio" then
				ok = owns(s)
			else
				ok = s.tab == cat and Skins.kindOf(s) ~= "figure"
			end
			if ok then
				table.insert(list, s)
			end
		end
		return list
	end

	local function sortItems(list)
		local keep = {}
		for i, s in ipairs(list) do
			keep[s] = i
		end
		table.sort(list, function(a, b)
			local fa, fb = (a.price or a.robux or a.unlock) == nil, (b.price or b.robux or b.unlock) == nil
			if fa ~= fb then
				return fa
			end
			-- Los guardianes, por Pista (en el orden en que se juegan) y el
			-- Mayor delante de sus Menores.
			if self.cat == "figuras" and self.sort == "rareza" then
				local pa, ra = pistaOrder(a.id)
				local pb, rb = pistaOrder(b.id)
				if pa ~= pb then
					return pa < pb
				elseif ra ~= rb then
					return ra < rb
				end
			end
			-- Las líneas, por familia (Skins.LINE_FAMILIES) y luego precio.
			if self.sort == "rareza" and a.family and b.family and a.family ~= b.family then
				return (table.find(Skins.LINE_FAMILIES, a.family) or 99) < (table.find(Skins.LINE_FAMILIES, b.family) or 99)
			end
			if self.sort == "nombre" then
				return plain(a.name) < plain(b.name)
			elseif self.sort == "precio" then
				local pa, pb = a.robux and 1e7 + a.robux or (a.price or 0), b.robux and 1e7 + b.robux or (b.price or 0)
				if pa ~= pb then
					return pa < pb
				end
			else
				local ra, rb = RARITY_ORDER[Skins.rarity(a)] or 9, RARITY_ORDER[Skins.rarity(b)] or 9
				if ra ~= rb then
					return ra < rb
				end
			end
			return keep[a] < keep[b]
		end)
		return list
	end

	local setCat

	local function newGrid(order)
		local grid = frame(content, { name = "Grid", size = UDim2.new(1, -8, 0, 0), alpha = 1, order = order })
		grid.AutomaticSize = Enum.AutomaticSize.Y
		local layout = Instance.new("UIGridLayout")
		layout.CellSize = UDim2.new(0, 150, 0, 204)
		layout.CellPadding = UDim2.new(0, 10, 0, 12)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = grid
		return grid
	end

	local function buildContent()
		-- (la cabaña: las tarjetas van en el estante, 6 por página)
		if cabin and cabin.on and self.mode ~= "logros" then
			cabin.buildShelf()
			return
		end
		for _, child in ipairs(content:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		cards = {}
		local searching = #plain(self.query) >= 2
		if self.cat == "destacados" and not searching then
			local hero, list = featured()
			if hero then
				makeCard(content, hero, 1, UDim2.new(1, -8, 0, 186))
			end
			-- PARA TU LÍNEA: las tres partes, cada una a su sección
			local trio = frame(content, { name = "ForTheLine", size = UDim2.new(1, -8, 0, 96), order = 2, alpha = 1 })
			local trioLayout = Instance.new("UIListLayout")
			trioLayout.FillDirection = Enum.FillDirection.Horizontal
			trioLayout.Padding = UDim.new(0, 10)
			trioLayout.SortOrder = Enum.SortOrder.LayoutOrder
			trioLayout.Parent = trio
			local counts = { lineas = 0, cabezas = 0 }
			for _, s in ipairs(Skins.LIST) do
				if Skins.visible(s) and counts[s.tab or ""] and Skins.kindOf(s) ~= "figure" then
					counts[s.tab] += 1
				end
			end
			for k, part in ipairs({
				{ "lineas", "LÍNEAS", "El color, el brillo y el dibujo" },
				{ "cabezas", "ADORNOS", "Lo que lleva encima" },
			}) do
				local _, pf = tile(UI, trio, {
					name = part[1], size = UDim2.new(0.5, -5, 1, 0), order = k, radius = 18,
					color = rgb(74, 48, 30), lip = rgb(40, 26, 18), top = rgb(104, 68, 42), grow = 1.04,
					onClick = function()
						setCat(part[1])
					end,
				})
				label(pf, part[2], { font = FONT.display, textSize = 20, color = rgb(255, 214, 120), align = "Left", size = UDim2.new(1, -24, 0, 26), pos = UDim2.new(0, 14, 0, 12) })
				label(pf, part[3], { font = FONT.bold, textSize = 12, color = rgb(242, 234, 216), align = "Left", size = UDim2.new(1, -24, 0, 16), pos = UDim2.new(0, 14, 0, 40) })
				label(pf, counts[part[1]] .. " diseños  →", { font = FONT.display, textSize = 14, color = rgb(217, 164, 65), align = "Left", size = UDim2.new(1, -24, 0, 18), pos = UDim2.new(0, 14, 0, 62) })
			end
			-- LOS GUARDIANES: su cartel, con la historia
			local freed, total = 0, 0
			for _, s in ipairs(Skins.LIST) do
				if Skins.kindOf(s) == "figure" and Pistas.guardianOf(s.id) then
					total += 1
					if not Skins.guardianLocked(s, ctx.stats()) or owns(s) then
						freed += 1
					end
				end
			end
			local _, bannerFace = tile(UI, content, {
				name = "Guardians", size = UDim2.new(1, -8, 0, 92), order = 4, radius = 20,
				-- Nogal y laton, como el resto (13/11/2026: era lila y la del
				-- avatar naranja; el dueño: "un solo marco, sin un color por sección").
				color = rgb(74, 48, 30), lip = rgb(40, 26, 18), top = rgb(104, 68, 42), grow = 1.02,
				onClick = function()
					setCat("figuras")
				end,
			})
			label(bannerFace, "LOS GUARDIANES DE LAS PISTAS", { font = FONT.display, textSize = 22, color = rgb(255, 214, 120), align = "Left", size = UDim2.new(1, -150, 0, 30), pos = UDim2.new(0, 20, 0, 14) })
			label(bannerFace, string.format("El Silencio los enmudeció. Libéralos jugando y corren en lugar de tu línea · %d de %d despiertos", freed, total), { font = FONT.bold, textSize = 13, color = rgb(242, 234, 216), align = "Left", wrap = true, size = UDim2.new(1, -150, 0, 34), pos = UDim2.new(0, 20, 0, 46) })
			label(bannerFace, "Verlos →", { font = FONT.display, textSize = 18, color = rgb(217, 164, 65), size = UDim2.new(0, 130, 1, 0), pos = UDim2.new(1, -140, 0, 0) })
			local avatar = Skins.byId("avatar")
			if avatar then
				local _, avatarFace = tile(UI, content, {
					name = "AvatarBanner", size = UDim2.new(1, -8, 0, 92), order = 3, radius = 20,
					-- (14/11/2026: detrás de "para tu línea", antes que los guardianes)
					color = rgb(74, 48, 30), lip = rgb(40, 26, 18), top = rgb(104, 68, 42), grow = 1.02,
					onClick = function()
						choose(avatar)
					end,
				})
				if face then
					local img = face:Clone()
					img.Size = UDim2.new(0, 70, 0, 70)
					img.Position = UDim2.new(0, 14, 0.5, 0)
					img.AnchorPoint = Vector2.new(0, 0.5)
					img.Parent = avatarFace
				end
				label(avatarFace, "TU AVATAR ES LA LÍNEA", { font = FONT.display, textSize = 22, color = rgb(255, 214, 120), align = "Left", size = UDim2.new(1, -230, 0, 28), pos = UDim2.new(0, 96, 0, 14) })
				label(avatarFace, "En vez de la línea corre tu personaje de Roblox", { font = FONT.bold, textSize = 13, color = rgb(242, 234, 216), align = "Left", wrap = true, size = UDim2.new(1, -230, 0, 34), pos = UDim2.new(0, 96, 0, 44) })
				local st, stText = stateOf(avatar)
				label(avatarFace, st == "robux" and stText or (st == "equipped" and "✓ Puesto" or "Tuyo"), { font = FONT.display, textSize = 20, color = rgb(217, 164, 65), size = UDim2.new(0, 120, 1, 0), pos = UDim2.new(1, -130, 0, 0) })
			end
			label(content, "MÁS PARA TU LÍNEA HOY", { font = FONT.display, textSize = 16, color = C.inkSoft, align = "Left", size = UDim2.new(1, 0, 0, 20), order = 5 })
			local grid = newGrid(6)
			for i, skin in ipairs(list) do
				makeCard(grid, skin, i)
			end
			emptyLabel.Visible = false
		else
			local grid = newGrid(1)
			local items = sortItems(itemsFor(self.cat))
			for i, skin in ipairs(items) do
				makeCard(grid, skin, i)
			end
			emptyLabel.Visible = #items == 0
			emptyLabel.Text = searching and "No hay nada que se llame así. Prueba con otra palabra." or (self.cat == "mio" and "Aún no tienes diseños: ¡las notas se ganan jugando!" or "")
		end
		if self.selected and cards[self.selected.id] then
			cards[self.selected.id].pick.Enabled = true
		end
		content.CanvasPosition = Vector2.zero
	end

	------------------------------------------------------------------
	-- Secciones, temas y orden
	------------------------------------------------------------------

	-- (12/11/2026) todas las pestañas de nogal, sin un color por sección
	-- (eran seis colores distintos: el "desorden visual" que vio el dueño)
	local WOOD_TAB = { fill = rgb(118, 78, 48), lip = rgb(74, 46, 28), top = rgb(140, 96, 62), ink = rgb(242, 234, 216) }
	for i, cat in ipairs(CATS) do
		local t = WOOD_TAB
		local b, f = tile(UI, tabs, { name = cat.id, size = UDim2.new(0, 89, 1, 0), order = i, radius = 16, color = t.fill, lip = t.lip, top = t.top,
			onClick = function()
				setCat(cat.id)
			end })
		label(f, cat.icon, { font = FONT.display, textSize = 22, size = UDim2.new(1, 0, 0, 30), pos = UDim2.new(0, 0, 0, 4) })
		label(f, cat.label, { font = FONT.display, textSize = 13, color = t.ink, size = UDim2.new(1, -4, 0, 18), pos = UDim2.new(0, 2, 0, 36) })
		local active = stroke(f, rgb(217, 164, 65), 4, 0)
		active.Enabled = false
		tabTiles[cat.id] = { button = b, active = active }
	end

	local function placeContent()
		local themed = self.cat == "figuras" and #plain(self.query) < 2
		themeRow.Visible = themed
		local top = themed and 178 or 134
		content.Position = UDim2.new(0, 0, 0, top)
		content.Size = UDim2.new(1, 0, 1, -top)
	end

	local function buildThemes()
		for _, t in pairs(themeTiles) do
			t:Destroy()
		end
		themeTiles = {}
		-- (14/11/2026) por Pista, en el orden en que se juegan
		local list = { { nil, "Todos" } }
		for _, p in ipairs(Pistas.LIST) do
			table.insert(list, { p.id, (p.name:gsub("^El ", ""):gsub("^La ", "")) })
		end
		table.insert(list, { "nucleo", "Núcleo" })
		table.insert(list, { "campamento", "Campamento" })
		for i, entry in ipairs(list) do
			local key = entry[1] or "todos"
			local on = (self.theme or "todos") == key
			local b, f = tile(UI, themeRow, { name = key, size = UDim2.new(0, 0, 1, 0), order = i, radius = 14,
				color = on and C.accent or C.white, lip = on and C.accentLip or C.lip,
				onClick = function()
					self.theme = entry[1]
					buildThemes()
					buildContent()
				end })
			b.AutomaticSize = Enum.AutomaticSize.X
			local l = label(f, entry[2], { font = FONT.display, textSize = 14, color = on and C.white or C.ink, size = UDim2.new(0, 0, 1, 0) })
			l.AutomaticSize = Enum.AutomaticSize.X
			local pad = Instance.new("UIPadding")
			pad.PaddingLeft = UDim.new(0, 12)
			pad.PaddingRight = UDim.new(0, 12)
			pad.Parent = f
			themeTiles[key] = b
		end
	end

	function setCat(id)
		self.cat = id
		for other, t in pairs(tabTiles) do
			t.active.Enabled = other == id
		end
		if id ~= "figuras" then
			self.theme = nil
		end
		buildThemes()
		placeContent()
		buildContent()
		if cabin then
			cabin.tabs(id)
		end
	end

	local function refreshSort()
		for _, s in ipairs(SORTS) do
			if s[1] == self.sort then
				sortLabel.Text = "Ordenar: " .. s[2] .. " ▼"
			end
		end
	end
	sortTile.MouseButton1Click:Connect(function()
		pcall(UI.click)
		local i = 1
		for k, s in ipairs(SORTS) do
			if s[1] == self.sort then
				i = k
			end
		end
		self.sort = SORTS[i % #SORTS + 1][1]
		refreshSort()
		buildContent()
	end)
	refreshSort()

	-- Buscar: espera a que dejes de escribir un momento (no rehace a cada letra).
	local searchToken = 0
	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		searchToken += 1
		local mine = searchToken
		task.delay(0.25, function()
			if mine == searchToken and overlay.Visible and self.query ~= searchBox.Text then
				self.query = searchBox.Text
				placeContent()
				buildContent()
			end
		end)
	end)

	------------------------------------------------------------------
	-- Elegir, comprar, ponerse
	------------------------------------------------------------------

	function choose(skin)
		local previous = self.selected
		self.selected = skin
		local kind = Skins.kindOf(skin)
		-- Todo se ve de cerca en el pedestal (el zigzag de lejos se quitó).
		showFigure(skin)
		-- (en la cabaña, el zoom según lo que se enseña: el personaje de cerca,
		-- la línea y el adorno más abiertos)
		if cabin and cabin.on then
			vcam.FieldOfView = skin.figure and 22 or (kind == "head" and 30 or 46)
		end
		-- enmudecido: el guardián es una estatua gris (showFigure) y el
		-- fondo de la vitrina, gris
		local muted = (stateOf(skin)) == "muted"
		local rarity = rarityOf(skin)
		rarityChip.BackgroundColor3 = rarity.color
		rarityLabel.Text = string.upper(rarity.label)
		local stageTint = muted and rgb(150, 148, 156) or rarity.color
		stageGradient.Color = ColorSequence.new(lighten(stageTint, 0.82), lighten(stageTint, 0.55))
		local kindText = KIND[kind].icon .. "  " .. KIND[kind].label
		local g = Pistas.guardianOf(skin.id)
		if g then
			kindText = (g.role == "mayor" and "Guardián Mayor" or "Guardián") .. "  ·  " .. g.pista.name
		elseif table.find(Pistas.CAMP, skin.id) then
			kindText = "Familia del Campamento"
		elseif skin.theme then
			kindText ..= "  ·  " .. (THEME_ICON[skin.theme] or "") .. " " .. skin.theme
		end
		kindLabel.Text = kindText
		nameLabel.Text = skin.name
		descLabel.Text = skin.desc or ""
		if previous and cards[previous.id] then
			cards[previous.id].pick.Enabled = false
		end
		if cards[skin.id] then
			cards[skin.id].pick.Enabled = true
		end
		UI.pop(stageBack, 1.03)
		refresh()
	end

	function refresh()
		refreshNotas()
		local skin = self.selected
		if not skin then
			return
		end
		local state = stateOf(skin)
		noteLabel.Text = ""
		noteLabel.TextColor3 = C.inkSoft
		secondary.Visible = false
		local function setAction(text, color, lip, ink)
			actionLabel.Text = text
			actionLabel.TextColor3 = ink or C.white
			paintTile(action, actionFace, color, lip)
		end
		if state == "robux" then
			priceLabel.Text = string.format("R$ %d", skin.robux or 0)
			priceLabel.TextColor3 = C.robux
			setAction("Comprar con Robux", C.robux, C.butterLip, rgb(90, 60, 0))
			if passIdFor(skin) <= 0 then
				noteLabel.Text = "Aún no está a la venta."
			elseif skin.pass == "pack" then
				noteLabel.Text = "Viene en el Pack Premium (con 2 piezas más y un título)."
			end
		elseif state == "locked" then
			priceLabel.Text = "🔒"
			priceLabel.TextColor3 = C.inkDim
			setAction("Bloqueado", C.grey, C.greyLip, C.inkSoft)
			noteLabel.Text = skin.desc or ""
		elseif state == "muted" then
			local lock = Pistas.lockText(skin.id)
			priceLabel.Text = "Enmudecido"
			priceLabel.TextColor3 = C.inkDim
			setAction("Aún en silencio", C.grey, C.greyLip, C.inkSoft)
			noteLabel.Text = lock and lock.how or ""
		elseif state == "claim" then
			priceLabel.Text = "¡Ganado!"
			priceLabel.TextColor3 = C.gold
			setAction("Reclamar", C.butter, C.butterLip, rgb(90, 60, 0))
		elseif state == "price" then
			local missing = (skin.price or 0) - notas()
			priceLabel.Text = "♪ " .. thousands(skin.price)
			priceLabel.TextColor3 = missing > 0 and C.red or C.gold
			if missing > 0 then
				setAction("Comprar", C.grey, C.greyLip, C.inkSoft)
				noteLabel.Text = string.format("Te faltan ♪ %s: se ganan jugando.", thousands(missing))
				noteLabel.TextColor3 = C.red
			else
				setAction("Comprar", C.mint, C.mintLip)
			end
		else
			-- (13/11/2026: "✓ Puesto" salia dos veces, aqui y en el boton)
			priceLabel.Text = state == "equipped" and "Lo llevas" or "Tuyo"
			priceLabel.TextColor3 = state == "equipped" and C.good or C.skyLip
			if self.mode == "pick" then
				setAction("▶  Jugar", C.mint, C.mintLip)
			elseif state == "equipped" then
				setAction("✓ Puesto", C.soft, C.lip, C.good)
			else
				setAction("Ponérmelo", C.sky, C.skyLip)
			end
			secondary.Visible = state == "equipped" and Skins.kindOf(skin) == "figure" and skin.id ~= "sinfigura"
		end
		local figureOn = worn("figure")
		if Skins.kindOf(skin) ~= "figure" and figureOn and figureOn.figure and noteLabel.Text == "" then
			noteLabel.Text = string.format("Llevas a %s: él es tu línea. Quítalo para ver esto al jugar.", figureOn.name)
		end
		if cabin then
			cabin.afterRefresh()
		end
	end

	-- La celebración al comprar.
	local celebration = frame(canvas, { name = "Celebrate", size = UDim2.new(0, 460, 0, 230), pos = UDim2.new(0.5, 0, 0.5, 0), anchor = Vector2.new(0.5, 0.5), color = C.face, radius = 30, visible = false, z = 40 })
	local celebrationStroke = stroke(celebration, C.gold, 6, 0)
	local celebrationTitle = label(celebration, "¡ES TUYO!", { font = FONT.display, textSize = 44, size = UDim2.new(1, 0, 0, 52), pos = UDim2.new(0, 0, 0, 36), z = 41 })
	local celebrationName = label(celebration, "", { font = FONT.display, textSize = 26, color = C.ink, size = UDim2.new(1, -20, 0, 32), pos = UDim2.new(0, 10, 0, 100), z = 41 })
	local celebrationHint = label(celebration, "", { textSize = 14, color = C.inkSoft, size = UDim2.new(1, 0, 0, 18), pos = UDim2.new(0, 0, 0, 152), z = 41 })
	local celebrationScale = Instance.new("UIScale")
	celebrationScale.Parent = celebration

	local function celebrate(skin)
		local rarity = rarityOf(skin)
		celebrationStroke.Color = rarity.color
		celebrationName.Text = skin.name
		celebrationTitle.TextColor3 = rarity.color
		celebrationHint.Text = Skins.kindOf(skin) == "figure" and "Ahora es tu línea: corre en su lugar" or "Ya lo llevas puesto"
		celebration.Visible = true
		celebrationScale.Scale = 0.6
		TweenService:Create(celebrationScale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		pcall(UI.whoosh)
		local colors = { rarity.color, C.butter, C.accent, C.coral, C.mint }
		local rng = Random.new()
		for k = 1, 30 do
			local bit = frame(canvas, { size = UDim2.new(0, rng:NextInteger(8, 14), 0, rng:NextInteger(5, 9)), pos = UDim2.new(0.5, rng:NextInteger(-60, 60), 0.5, rng:NextInteger(-40, 20)), anchor = Vector2.new(0.5, 0.5), color = colors[k % #colors + 1], z = 42, radius = 2 })
			bit.Rotation = rng:NextInteger(0, 360)
			local angle = rng:NextNumber(0, math.pi * 2)
			local dist = rng:NextInteger(160, 380)
			TweenService:Create(bit, TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = UDim2.new(0.5, math.cos(angle) * dist, 0.5, math.sin(angle) * dist * 0.7 + 120),
				Rotation = bit.Rotation + rng:NextInteger(-360, 360),
				BackgroundTransparency = 1,
			}):Play()
			task.delay(1.5, function()
				bit:Destroy()
			end)
		end
		task.delay(1.9, function()
			celebration.Visible = false
		end)
	end

	-- Tras comprar o ponerse algo: solo cambian las fichas que se ven.
	local function afterChange(skin)
		for id in pairs(cards) do
			local other = Skins.byId(id)
			if other then
				updateCard(other)
			end
		end
		choose(skin)
	end

	local function buyRobux(skin)
		local passId = passIdFor(skin)
		if passId <= 0 then
			noteLabel.Text = "Aún no está a la venta (falta crear el pase en Roblox)."
			return
		end
		pcall(function()
			MarketplaceService:PromptGamePassPurchase(player, passId)
		end)
	end
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(who, passId, purchased)
		local pass = who == player and purchased and Premium.passById(passId)
		if pass then
			local wallet = ctx.wallet()
			for _, id in ipairs(pass.skins or {}) do
				wallet.skins[id] = true
			end
			if pass.key == "avatar" then
				wallet.equipped = "avatar"
			end
			if overlay.Visible and self.mode ~= "logros" then
				local skin = self.selected or Skins.byId("avatar")
				afterChange(skin)
				celebrate(skin)
			end
		end
	end)

	action.MouseButton1Click:Connect(function()
		local skin = self.selected
		if not skin then
			return
		end
		pcall(UI.click)
		local state = stateOf(skin)
		if state == "robux" then
			buyRobux(skin)
		elseif state == "claim" or state == "price" then
			local result = ctx.buy(skin.id)
			if result and result.ok then
				ctx.equip(skin.id)
				celebrate(skin)
			else
				noteLabel.Text = (result and result.error) or "No se pudo."
				noteLabel.TextColor3 = C.red
				UI.pop(action, 0.9)
			end
			task.delay(0.25, function()
				afterChange(skin)
			end)
		elseif state == "owned" or state == "equipped" then
			if state == "owned" then
				ctx.equip(skin.id)
			end
			if self.mode == "pick" and self.onPlay then
				local play = self.onPlay
				self.close()
				play(skin.id)
			else
				task.delay(0.15, function()
					afterChange(skin)
				end)
			end
		end
	end)

	secondary.MouseButton1Click:Connect(function()
		pcall(UI.click)
		ctx.equip("sinfigura")
		task.delay(0.15, function()
			afterChange(Skins.byId("sinfigura"))
		end)
	end)

	------------------------------------------------------------------
	-- Logros
	------------------------------------------------------------------

	local function buildAchievements()
		for _, child in ipairs(content:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		cards = {}
		local grid = frame(content, { name = "Grid", size = UDim2.new(1, -8, 0, 0), alpha = 1, order = 1 })
		grid.AutomaticSize = Enum.AutomaticSize.Y
		local layout = Instance.new("UIGridLayout")
		layout.CellSize = UDim2.new(0, 296, 0, 120)
		layout.CellPadding = UDim2.new(0, 12, 0, 12)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = grid
		for i, a in ipairs(ctx.achievements()) do
			local outer = frame(grid, { name = a.def.id, color = a.done and C.mintLip or C.lip, radius = 20, order = (a.done and 0 or 100) + i })
			local card = frame(outer, { name = "Face", size = UDim2.new(1, 0, 1, -LIP), color = a.done and rgb(232, 252, 240) or C.face, radius = 20 })
			local hidden = a.def.secret and not a.done
			label(card, (a.done and "✓  " or "") .. (hidden and "🔒 Logro secreto" or a.def.name), { font = FONT.display, textSize = 19, color = a.done and C.good or C.ink, align = "Left", size = UDim2.new(1, -24, 0, 24), pos = UDim2.new(0, 14, 0, 10) })
			label(card, hidden and "¿Qué será? Explora el parque y sus animales..." or a.def.desc, { textSize = 12, color = C.inkSoft, align = "Left", valign = "Top", wrap = true, size = UDim2.new(1, -28, 0, 30), pos = UDim2.new(0, 14, 0, 38) })
			local reward = "♪ " .. thousands(a.def.reward or 0)
			if a.def.skin and Skins.byId(a.def.skin) then
				reward ..= "  +  " .. Skins.byId(a.def.skin).name
			end
			label(card, reward, { font = FONT.display, textSize = 14, color = C.gold, align = "Left", size = UDim2.new(0.6, 0, 0, 18), pos = UDim2.new(0, 14, 0, 86) })
			label(card, a.done and "cumplido" or string.format("%d / %d", a.cur, a.goal), { textSize = 12, color = C.inkDim, align = "Right", size = UDim2.new(0.4, -14, 0, 18), pos = UDim2.new(0.6, 0, 0, 86) })
			local track = frame(card, { size = UDim2.new(1, -28, 0, 8), pos = UDim2.new(0, 14, 0, 74), color = C.soft, radius = 4 })
			frame(track, { size = UDim2.new(a.goal > 0 and math.clamp(a.cur / a.goal, 0, 1) or 0, 0, 1, 0), color = C.accent, radius = 4 })
		end
	end

	------------------------------------------------------------------
	-- Cada frame: SOLO la vitrina (lo único que se mueve)
	------------------------------------------------------------------

	local renderConn = nil
	local function step()
		local now = os.clock()
		local dt = math.clamp(now - view.last, 0, 0.1)
		view.last = now
		if view.scene == "zig" then
			stepZig()
		elseif view.scene == "ped" then
			stepPed(dt)
		end
	end

	------------------------------------------------------------------
	-- Abrir y cerrar
	------------------------------------------------------------------

	task.spawn(function()
		local ok, image = pcall(function()
			return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
		end)
		if ok then
			face = Instance.new("ImageLabel")
			face.Name = "Face"
			face.BackgroundColor3 = C.white
			face.BackgroundTransparency = 0.2
			face.Image = image
			corner(face, 60)
		end
	end)

	--[[
		LA CABAÑA (14/11/2026): el diseño que mandó el dueño
		(assets/tienda-cabana, diseno-tienda.md, "piezas 2D"). El fondo es el
		puesto de madera entero (toldo, arco con pedestal, estante de dos
		baldas, mostrador y linterna) y encima van sus placas, en los
		rectángulos del diseño (pantalla 16:9 = el lienzo de 1280 x 720):
		  arriba   volver · cartel · notas (+)
		  pestañas las seis secciones
		  izquierda el arco con la vitrina 3D y la placa con el nombre
		  derecha  el estante: 6 tarjetas por página (‹ ›), su cabecera
		  abajo    ayuda · DETALLES · EQUIPAR · COMPRAR
		La lógica de siempre (comprar, ponerse, guardianes en silueta, buscar)
		no cambia: solo se viste y se recoloca. En "logros", solo el marco.
	]]
	cabin = { on = true, page = 1, slots = {}, tabsUI = {}, shop = {}, common = {} }
	do
		local IMG = {
			fondo = "rbxassetid://85413474270569", cartel = "rbxassetid://80516380784989",
			volver = "rbxassetid://106602622641037", volverP = "rbxassetid://109943866230826",
			monedas = "rbxassetid://123803830161323", moneda = "rbxassetid://119603482198329", mas = "rbxassetid://77477070696970",
			tab = "rbxassetid://91320996292676", tabP = "rbxassetid://74778764043852", tabSel = "rbxassetid://90233715779558",
			tabGlow = "rbxassetid://110014123337699",
			card = "rbxassetid://77887542924340", cardP = "rbxassetid://72229361841798",
			btn = "rbxassetid://119410187852940", btnP = "rbxassetid://134455430424856",
			main = "rbxassetid://115516969159728", mainP = "rbxassetid://83000197138750",
			info = "rbxassetid://96440679301599", placa = "rbxassetid://123113892114269", cabecera = "rbxassetid://100523402665999",
		}
		local CF = Enum.Font.FredokaOne
		local INK = rgb(62, 42, 31)
		local CREAM_T = rgb(244, 232, 204)
		-- (apagado: bien marcado, que se note sobre el verde)
		local GREYED = rgb(104, 100, 96)
		-- mayúsculas que respetan las tildes (string.upper no las cambia)
		local ACCENTS = { ["á"] = "Á", ["é"] = "É", ["í"] = "Í", ["ó"] = "Ó", ["ú"] = "Ú", ["ñ"] = "Ñ", ["ü"] = "Ü" }
		local function upper(s)
			s = string.upper(s)
			for low, up in pairs(ACCENTS) do
				s = s:gsub(low, up)
			end
			return s
		end
		-- un rectángulo del diseño (0-1) en el lienzo
		local function r(x, y, w, h)
			return UDim2.new(0, math.floor(x * W + 0.5), 0, math.floor(y * H + 0.5)), UDim2.new(0, math.floor(w * W + 0.5), 0, math.floor(h * H + 0.5))
		end
		local function into(list, inst)
			table.insert(list, inst)
			return inst
		end
		local function pic(list, name, id, x, y, w, h, slice)
			local i = Instance.new("ImageLabel")
			i.Name = name
			i.BackgroundTransparency = 1
			i.Image = id
			i.Position, i.Size = r(x, y, w, h)
			if slice then
				i.ScaleType = Enum.ScaleType.Slice
				i.SliceCenter = slice
				i.SliceScale = 0.5
			else
				i.ScaleType = Enum.ScaleType.Fit
			end
			i.Parent = canvas
			return into(list, i)
		end
		local function text(parent, value, ink, strokeColor, props)
			local l = Instance.new("TextLabel")
			l.BackgroundTransparency = 1
			l.Font = CF
			l.Text = value or ""
			l.TextScaled = true
			l.TextColor3 = ink or INK
			l.Size = (props and props.size) or UDim2.fromScale(0.84, 0.6)
			l.Position = (props and props.pos) or UDim2.fromScale(0.5, 0.5)
			l.AnchorPoint = (props and props.anchor) or Vector2.new(0.5, 0.5)
			l.TextXAlignment = (props and props.align) or Enum.TextXAlignment.Center
			l.Parent = parent
			if strokeColor then
				local s = Instance.new("UIStroke")
				s.Color = strokeColor
				s.Thickness = 2
				s.Parent = l
			end
			return l
		end
		local function btn(list, name, id, pressed, x, y, w, h, slice, value, ink, strokeColor, onClick)
			local b = Instance.new("ImageButton")
			b.Name = name
			b.BackgroundTransparency = 1
			b.AutoButtonColor = false
			b.Image = id
			b.PressedImage = pressed or ""
			if slice then
				b.ScaleType = Enum.ScaleType.Slice
				b.SliceCenter = slice
				b.SliceScale = 0.5
			else
				b.ScaleType = Enum.ScaleType.Fit
			end
			b.Position, b.Size = r(x, y, w, h)
			b.Parent = canvas
			local sc = Instance.new("UIScale")
			sc.Parent = b
			local quick = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			b.MouseEnter:Connect(function()
				TweenService:Create(sc, quick, { Scale = 1.04 }):Play()
				pcall(UI.hover)
			end)
			b.MouseLeave:Connect(function()
				TweenService:Create(sc, quick, { Scale = 1 }):Play()
			end)
			if onClick then
				b.MouseButton1Click:Connect(function()
					pcall(UI.click)
					onClick()
				end)
			end
			local l = text(b, value, ink, strokeColor)
			into(list, b)
			return b, l
		end

		-- EL MARCO (siempre): fondo, cartel, volver, notas
		local bg = pic(cabin.common, "CabinBG", IMG.fondo, 0, 0, 1, 1)
		bg.ScaleType = Enum.ScaleType.Stretch
		bg.ZIndex = 0
		--[[
			(15/11/2026) La cabaña en TRES trozos de la misma imagen (subida a
			1024x576): la izquierda (postes, farol y arco), una franja lisa del
			centro (x 544-608: pergamino, tablas, sin repisas ni hojas) que es
			lo único que se ensancha, y la derecha. Con el lienzo de 16:9 los
			tres juntos son la imagen de siempre. El toldo de arriba va aparte,
			en mosaico, para que sus picos no se estiren.
		]]
		bg.Image = ""
		local SRC_W, SRC_H, CUT_A, CUT_B = 1024, 576, 544, 608
		local bgParts = {}
		for i, part in ipairs({ { 0, CUT_A }, { CUT_A, CUT_B }, { CUT_B, SRC_W } }) do
			local p = Instance.new("ImageLabel")
			p.Name = "CabinBG" .. i
			p.BackgroundTransparency = 1
			p.Image = IMG.fondo
			p.ScaleType = Enum.ScaleType.Stretch
			p.ImageRectOffset = Vector2.new(part[1], 0)
			p.ImageRectSize = Vector2.new(part[2] - part[1], SRC_H)
			p.ZIndex = 0
			p:SetAttribute("Wide", "skip")
			p.Parent = canvas
			bgParts[i] = into(cabin.common, p)
		end
		local awning = Instance.new("ImageLabel")
		awning.Name = "CabinAwning"
		awning.BackgroundTransparency = 1
		awning.Image = IMG.fondo
		-- dos pares de picos (verde y blanco) del toldo, en mosaico
		awning.ImageRectOffset = Vector2.new(0, 14)
		awning.ImageRectSize = Vector2.new(132, 22)
		awning.ScaleType = Enum.ScaleType.Tile
		awning.ZIndex = 0
		awning:SetAttribute("Wide", "skip")
		awning.Parent = canvas
		local function placeBackground(extra)
			local k = W / SRC_W
			local a, b = CUT_A * k, CUT_B * k
			bgParts[1].Position, bgParts[1].Size = UDim2.new(), UDim2.new(0, math.ceil(a), 0, H)
			bgParts[2].Position, bgParts[2].Size = UDim2.new(0, math.floor(a), 0, 0), UDim2.new(0, math.ceil(b - a + extra) + 1, 0, H)
			bgParts[3].Position, bgParts[3].Size = UDim2.new(0, math.floor(b + extra), 0, 0), UDim2.new(0, math.ceil(W - b), 0, H)
			-- el toldo solo hace falta si el lienzo se ensancha
			awning.Visible = extra > 0 and cabin.on ~= nil
			awning.Position, awning.Size = UDim2.new(0, 0, 0, math.floor(14 * k)), UDim2.new(0, W + extra, 0, math.ceil(22 * k))
			awning.TileSize = UDim2.fromOffset(math.floor(132 * k + 0.5), math.ceil(22 * k))
		end
		placeBackground(0)
		-- Mover lo demás: cada cosa recuerda su rectángulo de 16:9 (FX, FY,
		-- FW, FH) y se coloca según la parte de la cabaña en la que está.
		local function mapX(fx, fy, fw, fh, extra)
			local cx = fx + fw / 2
			if fy + fh / 2 < 0.3 then
				-- la fila de arriba (cartel, pestañas, notas) se reparte
				return cx * (W + extra) - fw * W / 2
			elseif cx < CUT_A / SRC_W then
				return fx * W
			elseif cx > CUT_B / SRC_W then
				return fx * W + extra
			end
			return fx * W + extra / 2
		end
		wide.apply = function(extra)
			wide.extra = extra
			placeBackground(extra)
			for _, c in ipairs(canvas:GetChildren()) do
				if c:IsA("GuiObject") and c:GetAttribute("Wide") == nil and c.Position.X.Scale == 0 and c.Size.X.Scale == 0 then
					if c:GetAttribute("FX") == nil then
						c:SetAttribute("FX", c.Position.X.Offset / W)
						c:SetAttribute("FY", c.Position.Y.Offset / H)
						c:SetAttribute("FW", c.Size.X.Offset / W)
						c:SetAttribute("FH", c.Size.Y.Offset / H)
					end
					local fx, fy, fw, fh = c:GetAttribute("FX"), c:GetAttribute("FY"), c:GetAttribute("FW"), c:GetAttribute("FH")
					c.Position = UDim2.new(0, math.floor(mapX(fx, fy, fw, fh, extra) + 0.5), 0, c.Position.Y.Offset)
				end
			end
			if cabin.on and cabin.buildShelf then
				cabin.buildShelf()
			end
		end
		local sign = pic(cabin.common, "CabinSign", IMG.cartel, 0.3308, 0.0789, 0.3384, 0.1196)
		cabin.titleLabel = text(sign, "TIENDA", CREAM_T, INK, { size = UDim2.fromScale(0.62, 0.5) })
		btn(cabin.common, "CabinBack", IMG.volver, IMG.volverP, 0.0551, 0.0793, 0.0853, 0.0867, Rect.new(28, 28, 350, 206), "‹", CREAM_T, INK, function()
			self.close()
		end)
		-- (18/11/2026) el panel ya trae dibujados la moneda y el "+": encima
		-- se ponían otra moneda y otro "+" un poco movidos y se veían dobles.
		-- Queda el panel solo; el "+" de encima es invisible (solo para pulsar).
		pic(cabin.common, "CabinCoins", IMG.monedas, 0.8108, 0.0793, 0.1341, 0.0867)
		notasLabel.Parent = canvas
		notasLabel.Font = CF
		notasLabel.TextScaled = true
		notasLabel.TextColor3 = INK
		notasLabel.TextXAlignment = Enum.TextXAlignment.Left
		notasLabel.AnchorPoint = Vector2.zero
		notasLabel.Position, notasLabel.Size = r(0.849, 0.1, 0.052, 0.045)
		into(cabin.common, notasLabel)
		if ctx.openNotas then
			local plus = btn(cabin.common, "CabinPlus", IMG.mas, nil, 0.912, 0.0885, 0.033, 0.062, nil, "", nil, nil, function()
				self.close()
				ctx.openNotas()
			end)
			plus.ImageTransparency = 1
		end
		if ctx.openTitles then
			btn(cabin.common, "CabinTitles", IMG.btn, IMG.btnP, 0.69, 0.088, 0.105, 0.07, Rect.new(28, 28, 542, 270), "Títulos", INK, nil, function()
				self.close()
				ctx.openTitles()
			end)
		end
		testerChip.Position, testerChip.Size = r(0.15, 0.1, 0.16, 0.034)

		-- LAS PESTAÑAS
		local TAB_X = { 0.0869, 0.2279, 0.3688, 0.5098, 0.6507, 0.7917 }
		for i, cat in ipairs(CATS) do
			if TAB_X[i] then
				local glow = pic(cabin.shop, "TabGlow_" .. cat.id, IMG.tabGlow, TAB_X[i] - 0.006, 0.2163, 0.1334, 0.0941)
				local b = btn(cabin.shop, "Tab_" .. cat.id, IMG.tab, IMG.tabP, TAB_X[i], 0.2268, 0.1214, 0.0731, Rect.new(28, 28, 510, 182), cat.label, INK, nil, function()
					setCat(cat.id)
				end)
				cabin.tabsUI[cat.id] = { button = b, glow = glow }
			end
		end
		function cabin.tabs(id)
			for cid, t in pairs(cabin.tabsUI) do
				local on = cid == id
				t.button.Image = on and IMG.tabSel or IMG.tab
				t.glow.Visible = on and cabin.on
			end
		end

		-- EL ARCO: la vitrina 3D de siempre, sin su pedestal (el del dibujo
		-- hace de pedestal), y la placa con el nombre
		stageBack.Parent = canvas
		stageBack.BackgroundTransparency = 1
		-- (más abajo y con el zoom cerrado: el personaje, de pie sobre el
		-- pedestal dibujado, y no pequeño en medio del arco)
		stageBack.Position, stageBack.Size = r(0.1249, 0.395, 0.2296, 0.36)
		vcam.FieldOfView = 22
		stageGradient.Enabled = false
		hintLabel.Visible = false
		for _, p in ipairs({ disc, rim, base }) do
			p.Transparency = 1
		end
		for _, p in ipairs(stripes) do
			p.Transparency = 1
		end
		into(cabin.shop, stageBack)
		local plate = pic(cabin.shop, "CabinNamePlate", IMG.placa, 0.1275, 0.7207, 0.1913, 0.0651, Rect.new(28, 28, 766, 158))
		nameLabel.Parent = plate
		nameLabel.Font = CF
		nameLabel.TextScaled = true
		nameLabel.TextColor3 = CREAM_T
		nameLabel.TextXAlignment = Enum.TextXAlignment.Center
		nameLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		nameLabel.Position, nameLabel.Size = UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.86, 0.62)

		-- EL MOSTRADOR: la ayuda (rareza, tipo, descripción y nota) y los botones
		local info = pic(cabin.shop, "CabinInfo", IMG.info, 0.0403, 0.8399, 0.2929, 0.1157, Rect.new(24, 24, 1000, 232))
		rarityChip.Parent = info
		rarityChip.Position, rarityChip.Size = UDim2.fromScale(0.04, 0.12), UDim2.fromScale(0.24, 0.24)
		rarityLabel.TextScaled = true
		kindLabel.Parent = info
		kindLabel.TextScaled = true
		kindLabel.Position, kindLabel.Size = UDim2.fromScale(0.31, 0.12), UDim2.fromScale(0.65, 0.24)
		descLabel.Parent = info
		descLabel.TextScaled = true
		descLabel.Position, descLabel.Size = UDim2.fromScale(0.04, 0.4), UDim2.fromScale(0.92, 0.28)
		noteLabel.Parent = info
		noteLabel.TextScaled = true
		noteLabel.Position, noteLabel.Size = UDim2.fromScale(0.04, 0.7), UDim2.fromScale(0.92, 0.22)
		for _, l in ipairs({ rarityLabel, kindLabel, descLabel, noteLabel }) do
			local cap = Instance.new("UITextSizeConstraint")
			cap.MaxTextSize = 15
			cap.Parent = l
		end
		priceLabel.Visible = false
		secondary.Visible = false
		-- COMPRAR: el botón de siempre (su lógica), vestido de verde
		action.Parent = canvas
		action.Position, action.Size = r(0.6749, 0.8363, 0.2766, 0.1229)
		action.AnchorPoint = Vector2.zero
		action.BackgroundTransparency = 1
		actionFace.BackgroundTransparency = 1
		local mainImg = Instance.new("ImageLabel")
		mainImg.Name = "Wood"
		mainImg.BackgroundTransparency = 1
		mainImg.Image = IMG.main
		mainImg.ScaleType = Enum.ScaleType.Slice
		mainImg.SliceCenter = Rect.new(25, 25, 999, 259)
		mainImg.SliceScale = 0.5
		mainImg.Size = UDim2.fromScale(1, 1)
		mainImg.ZIndex = 0
		mainImg.Parent = action
		cabin.actionImg = mainImg
		actionLabel.Font = CF
		actionLabel.TextScaled = true
		actionLabel.Size, actionLabel.Position = UDim2.fromScale(0.86, 0.56), UDim2.fromScale(0.07, 0.2)
		do
			local s = Instance.new("UIStroke")
			s.Color = INK
			s.Thickness = 2
			s.Parent = actionLabel
		end
		into(cabin.shop, action)
		-- EQUIPAR: ponérselo (o quitarse el personaje)
		cabin.equipBtn, cabin.equipLabel = btn(cabin.shop, "CabinEquip", IMG.btn, IMG.btnP, 0.5142, 0.8399, 0.1342, 0.1157, Rect.new(28, 28, 542, 270), "EQUIPAR", INK, nil, function()
			local skin = self.selected
			if not skin then
				return
			end
			local st = stateOf(skin)
			if st == "owned" then
				ctx.equip(skin.id)
				task.delay(0.15, function()
					afterChange(skin)
				end)
			elseif st == "equipped" and Skins.kindOf(skin) == "figure" and skin.id ~= "sinfigura" then
				ctx.equip("sinfigura")
				task.delay(0.15, function()
					afterChange(Skins.byId("sinfigura"))
				end)
			else
				UI.pop(cabin.equipBtn, 0.9)
			end
		end)
		-- DETALLES: una ficha grande sobre el estante (y los mandos de la vitrina)
		local details = frame(canvas, { name = "CabinDetails", size = UDim2.new(), alpha = 1, visible = false, z = 6 })
		details.Position, details.Size = r(0.405, 0.32, 0.53, 0.47)
		local dBg = Instance.new("ImageLabel")
		dBg.BackgroundTransparency = 1
		dBg.Image = IMG.info
		dBg.ScaleType = Enum.ScaleType.Slice
		dBg.SliceCenter = Rect.new(24, 24, 1000, 232)
		dBg.SliceScale = 0.6
		dBg.Size = UDim2.fromScale(1, 1)
		dBg.ZIndex = 6
		dBg.Parent = details
		local dName = text(details, "", INK, nil, { size = UDim2.fromScale(0.86, 0.14), pos = UDim2.fromScale(0.5, 0.13) })
		local dKind = text(details, "", rgb(120, 86, 60), nil, { size = UDim2.fromScale(0.86, 0.08), pos = UDim2.fromScale(0.5, 0.26) })
		local dDesc = text(details, "", INK, nil, { size = UDim2.fromScale(0.86, 0.3), pos = UDim2.fromScale(0.5, 0.48) })
		dDesc.TextWrapped = true
		dDesc.Font = FONT.bold
		for _, l in ipairs({ dName, dKind, dDesc }) do
			l.ZIndex = 7
		end
		controls.Parent = details
		controls.AnchorPoint = Vector2.new(0.5, 1)
		controls.Position, controls.Size = UDim2.new(0.5, 0, 1, -14), UDim2.new(1, -40, 0, 44)
		controls.ZIndex = 7
		local dClose = text(details, "✕", INK, nil, { size = UDim2.fromScale(0.06, 0.1), pos = UDim2.fromScale(0.95, 0.09) })
		dClose.ZIndex = 8
		local dCloseBtn = Instance.new("TextButton")
		dCloseBtn.BackgroundTransparency = 1
		dCloseBtn.Text = ""
		dCloseBtn.Size = UDim2.fromScale(1, 1)
		dCloseBtn.ZIndex = 9
		dCloseBtn.Parent = dClose
		dCloseBtn.MouseButton1Click:Connect(function()
			details.Visible = false
		end)
		function cabin.fillDetails()
			local skin = self.selected
			if not skin then
				return
			end
			dName.Text = skin.name
			dKind.Text = upper(rarityOf(skin).label) .. "  ·  " .. kindLabel.Text
			local lock = Pistas.lockText(skin.id)
			local muted = (stateOf(skin)) == "muted"
			local more = noteLabel.Text ~= "" and ("\n" .. noteLabel.Text) or ""
			-- un guardián: su ficha de historia (enmudecido: lo que le pasó;
			-- libre: lo que recuerda)
			local lore = GuardianLore.guardianes and GuardianLore.guardianes[skin.id]
			local body = skin.desc or ""
			if lore then
				body = lore.quien .. "\n" .. (muted and lore.silencio or lore.recuerda)
			end
			dDesc.Text = body .. ((lock and muted) and ("\n" .. lock.how) or more)
		end
		btn(cabin.shop, "CabinDetailsBtn", IMG.btn, IMG.btnP, 0.3556, 0.8399, 0.1342, 0.1157, Rect.new(28, 28, 542, 270), "DETALLES", INK, nil, function()
			details.Visible = not details.Visible
			cabin.fillDetails()
		end)
		cabin.details = details

		-- EL ESTANTE: cabecera, flechas, buscador y las 6 tarjetas
		local CARD = {
			{ 0.4292, 0.389, 0.1376, 0.1697 }, { 0.5995, 0.389, 0.1384, 0.1697 }, { 0.7691, 0.389, 0.1398, 0.1697 },
			{ 0.4292, 0.5936, 0.1376, 0.1714 }, { 0.5995, 0.5936, 0.1384, 0.1714 }, { 0.7691, 0.5936, 0.1398, 0.1714 },
		}
		local THEMES = { nil, "primavera", "desierto", "invierno", "volcan", "selva", "bosque", "orbita", "nucleo", "campamento" }
		local function themeName(id)
			if id == "campamento" then
				return "Campamento"
			end
			local p = id and Pistas.byId(id)
			return p and (p.name:gsub("^El ", ""):gsub("^La ", "")) or "Todos"
		end
		local head
		head, cabin.headLabel = btn(cabin.shop, "CabinShelfHead", IMG.cabecera, nil, 0.4961, 0.3373, 0.1618, 0.0411, Rect.new(28, 28, 686, 115), "", CREAM_T, INK, function()
			-- en Guardianes, la cabecera cambia de Pista
			if self.cat == "figuras" then
				local i = 1
				for k = 1, #THEMES + 1 do
					if THEMES[k] == self.theme then
						i = k
					end
				end
				self.theme = THEMES[i % (#THEMES + 1) + 1]
				cabin.buildShelf()
			end
		end)
		cabin.headLabel.Size = UDim2.fromScale(0.9, 0.7)
		cabin.prev = btn(cabin.shop, "CabinPrev", IMG.btn, IMG.btnP, 0.399, 0.53, 0.026, 0.08, Rect.new(28, 28, 542, 270), "‹", INK, nil, function()
			cabin.page -= 1
			cabin.buildShelf()
		end)
		cabin.next = btn(cabin.shop, "CabinNext", IMG.btn, IMG.btnP, 0.9125, 0.53, 0.026, 0.08, Rect.new(28, 28, 542, 270), "›", INK, nil, function()
			cabin.page += 1
			cabin.buildShelf()
		end)
		searchOuter.Parent = canvas
		searchOuter.Position, searchOuter.Size = r(0.705, 0.333, 0.19, 0.047)
		into(cabin.shop, searchOuter)
		emptyLabel.Parent = canvas
		emptyLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		emptyLabel.Position, emptyLabel.Size = r(0.668, 0.57, 0.42, 0.1)
		emptyLabel.TextColor3 = INK

		local function cabinCard(skin, k)
			local c = CARD[k]
			local rarity = rarityOf(skin)
			local b = Instance.new("ImageButton")
			b.Name = skin.id
			b.BackgroundTransparency = 1
			b.AutoButtonColor = false
			b.Image, b.PressedImage = IMG.card, IMG.cardP
			b.ScaleType = Enum.ScaleType.Slice
			b.SliceCenter = Rect.new(28, 28, 574, 406)
			b.SliceScale = 0.5
			-- (15/11/2026) en pantalla ancha la repisa tiene más columnas
			b:SetAttribute("Wide", "skip")
			do
				local cols = cabin.cols or 3
				local col, row = (k - 1) % cols, math.floor((k - 1) / cols)
				local x0, x1 = CARD[1][1] * W, CARD[3][1] * W + (wide.extra or 0)
				local x = cols > 1 and (x0 + (x1 - x0) * col / (cols - 1)) or x0
				local base = CARD[row == 0 and 1 or 4]
				local _ = c
				b.Position = UDim2.new(0, math.floor(x + 0.5), 0, math.floor(base[2] * H + 0.5))
				b.Size = UDim2.new(0, math.floor(CARD[2][3] * W + 0.5), 0, math.floor(base[4] * H + 0.5))
			end
			b.Parent = canvas
			-- (15/11/2026) el dueño: "me siguen molestando los fondos negros de
			-- todas las fotos": ahora un fondo claro y cálido de pergamino,
			-- con una luz arriba, como una vitrinita de la cabaña
			local photo = frame(b, { name = "Photo", size = UDim2.new(1, -16, 0.55, 0), pos = UDim2.new(0, 8, 0, 8), color = rgb(222, 204, 172), radius = 6 })
			gradient(photo, rgb(246, 234, 210), rgb(196, 172, 136), 90)
			photo.ClipsDescendants = true
			picture(photo, skin, false)
			if (stateOf(skin)) == "muted" then
				local p = photo:FindFirstChild("Picture")
				if p and p:IsA("ImageLabel") then
					p.ImageColor3 = rgb(150, 150, 158)
					local veil = frame(photo, { name = "Veil", color = rgb(116, 114, 122), radius = 6 })
					veil.BackgroundTransparency = 0.32
					veil.ZIndex = p.ZIndex + 1
				elseif p and p:IsA("TextLabel") then
					p.TextTransparency = 0.7
				end
			end
			frame(photo, { name = "RarityStrip", size = UDim2.new(1, 0, 0, 3), pos = UDim2.new(0, 0, 1, -3), color = rarity.color })
			text(b, skin.name, INK, nil, { size = UDim2.new(1, -14, 0.15, 0), pos = UDim2.fromScale(0.5, 0.67) })
			local tag = frame(b, { name = "Tag", size = UDim2.new(1, -20, 0.19, 0), pos = UDim2.new(0, 10, 0.76, 0), color = C.lip, radius = 7 })
			local tagFace = frame(tag, { name = "Face", size = UDim2.new(1, 0, 1, -2), color = C.white, radius = 7 })
			local tagLabel = text(tagFace, "", INK, nil, { size = UDim2.fromScale(0.92, 0.78) })
			local badge = frame(b, { name = "Equipped", size = UDim2.new(0, 22, 0, 22), pos = UDim2.new(1, -6, 0, 6), anchor = Vector2.new(1, 0), color = C.mint, radius = 11 })
			label(badge, "✓", { font = FONT.display, textSize = 14, color = C.white, size = UDim2.new(1, 0, 1, 0) })
			local pick = Instance.new("UIStroke")
			pick.Color = rgb(217, 164, 65)
			pick.Thickness = 3
			pick.Enabled = false
			pick.Parent = b
			b.MouseButton1Click:Connect(function()
				pcall(UI.click)
				choose(skin)
			end)
			cards[skin.id] = { button = b, face = b, tag = tag, tagFace = tagFace, tagLabel = tagLabel, badge = badge, pick = pick }
			updateCard(skin)
			table.insert(cabin.slots, b)
		end

		function cabin.buildShelf()
			for _, s in ipairs(cabin.slots) do
				s:Destroy()
			end
			cabin.slots = {}
			cards = {}
			local key = self.cat .. "|" .. tostring(self.theme) .. "|" .. plain(self.query)
			if key ~= cabin.lastKey then
				cabin.lastKey = key
				cabin.page = 1
			end
			local searching = #plain(self.query) >= 2
			local items
			if self.cat == "destacados" and not searching then
				local hero, list = featured()
				items = {}
				if hero then
					table.insert(items, hero)
				end
				local avatar = Skins.byId("avatar")
				if avatar then
					table.insert(items, avatar)
				end
				for _, s in ipairs(list) do
					table.insert(items, s)
				end
			else
				items = sortItems(itemsFor(self.cat))
			end
			-- (15/11/2026) cuántas columnas caben: 3 en 16:9, más si es ancha
			cabin.cols = 3 + math.floor((wide.extra or 0) / ((CARD[2][1] - CARD[1][1]) * W))
			local per = cabin.cols * 2
			local pages = math.max(1, math.ceil(#items / per))
			cabin.page = math.clamp(cabin.page, 1, pages)
			local catLabel = "Destacado"
			for _, cat in ipairs(CATS) do
				if cat.id == self.cat then
					catLabel = cat.label
				end
			end
			if searching then
				catLabel = "Buscar"
			elseif self.cat == "figuras" then
				catLabel ..= " · " .. themeName(self.theme)
			end
			cabin.headLabel.Text = upper(catLabel) .. (pages > 1 and ("  " .. cabin.page .. "/" .. pages) or "")
			cabin.prev.Visible = cabin.on and cabin.page > 1
			cabin.next.Visible = cabin.on and cabin.page < pages
			for k = 1, per do
				local skin = items[(cabin.page - 1) * per + k]
				if skin then
					cabinCard(skin, k)
				end
			end
			emptyLabel.Visible = #items == 0
			emptyLabel.Text = searching and "No hay nada que se llame así. Prueba con otra palabra." or (self.cat == "mio" and "Aún no tienes diseños: ¡las notas se ganan jugando!" or "")
			if self.selected and cards[self.selected.id] then
				cards[self.selected.id].pick.Enabled = true
			end
		end

		-- COMPRAR / EQUIPAR: textos y tono según el estado
		function cabin.afterRefresh()
			local skin = self.selected
			if not skin then
				return
			end
			local st = stateOf(skin)
			local word = ({
				price = "COMPRAR  " .. priceLabel.Text, robux = "COMPRAR  " .. priceLabel.Text, claim = "RECLAMAR",
				muted = "AÚN EN SILENCIO", locked = "BLOQUEADO",
			})[st]
			actionLabel.Text = word or upper(actionLabel.Text)
			local missing = st == "price" and (skin.price or 0) > notas()
			local dim = st == "muted" or st == "locked" or missing or (st == "equipped" and self.mode ~= "pick")
			cabin.actionImg.ImageColor3 = dim and GREYED or (st == "robux" and rgb(255, 214, 140) or Color3.new(1, 1, 1))
			actionLabel.TextColor3 = dim and rgb(206, 198, 186) or CREAM_T
			if st == "owned" then
				cabin.equipLabel.Text = "EQUIPAR"
				cabin.equipBtn.ImageColor3 = Color3.new(1, 1, 1)
			elseif st == "equipped" then
				local removable = Skins.kindOf(skin) == "figure" and skin.id ~= "sinfigura"
				-- (18/11/2026) el botón grande ya dice "✓ PUESTO": aquí no se repite
				cabin.equipLabel.Text = removable and "QUITAR" or "EQUIPAR"
				cabin.equipBtn.ImageColor3 = removable and Color3.new(1, 1, 1) or GREYED
			else
				cabin.equipLabel.Text = "EQUIPAR"
				cabin.equipBtn.ImageColor3 = GREYED
			end
			if cabin.details.Visible then
				cabin.fillDetails()
			end
		end

		function cabin.show(shopMode, titleText)
			cabin.on = shopMode
			cabin.titleLabel.Text = titleText or "TIENDA"
			title.Visible, subtitle.Visible, close.Visible = false, false, false
			heroOuter.Visible = false
			local oldNotas = canvas:FindFirstChild("Notas")
			if oldNotas then
				oldNotas.Visible = false
			end
			local oldTitles = canvas:FindFirstChild("Titles")
			if oldTitles then
				oldTitles.Visible = false
			end
			for _, p in ipairs(cabin.common) do
				p.Visible = true
			end
			for _, p in ipairs(cabin.shop) do
				p.Visible = shopMode
			end
			for _, s in ipairs(cabin.slots) do
				s.Visible = shopMode
			end
			cabin.details.Visible = false
			emptyLabel.Visible = false
			if shopMode then
				right.Visible = false
				cabin.tabs(self.cat)
			else
				-- logros: la lista, sobre el estante y el arco
				right.Visible = true
				right.Position, right.Size = r(0.045, 0.31, 0.91, 0.5)
				cabin.prev.Visible, cabin.next.Visible = false, false
				for _, t in pairs(cabin.tabsUI) do
					t.glow.Visible = false
				end
			end
			refreshNotas()
		end
	end

	function self.open(mode, opts)
		opts = opts or {}
		self.mode = mode
		self.onPlay = opts.onPlay
		local logros = mode == "logros"
		testerChip.Visible = Skins.isTester(player.UserId) and not logros
		heroOuter.Visible = not logros
		tabs.Visible = not logros
		searchOuter.Visible = not logros
		sortTile.Visible = not logros
		themeRow.Visible = false
		overlay.Visible = true
		fit()
		refreshNotas()
		pcall(UI.whoosh)
		if not renderConn then
			renderConn = RunService.RenderStepped:Connect(step)
		end
		if logros then
			local list = ctx.achievements()
			local done = 0
			for _, a in ipairs(list) do
				if a.done then
					done += 1
				end
			end
			title.Text = "LOGROS"
			subtitle.Text = string.format("%d de %d cumplidos · cada uno da notas, y algunos un diseño único", done, #list)
			right.Position = UDim2.new(0, 22, 0, 88)
			right.Size = UDim2.new(1, -44, 0, 626)
			content.Position = UDim2.new()
			content.Size = UDim2.new(1, 0, 1, 0)
			emptyLabel.Visible = false
			clearScenes()
			view.scene = nil
			buildAchievements()
			if cabin then
				cabin.show(false, "LOGROS")
			end
			return
		end
		right.Position = UDim2.new(0, 596, 0, 88)
		right.Size = UDim2.new(0, 666, 0, 626)
		title.Text = mode == "shop" and "TIENDA" or "ELIGE TU LOOK"
		subtitle.Text = opts.subtitle or (mode == "shop" and "Líneas, adornos y guardianes · se compran con notas que ganas jugando" or "")
		if cabin then
			cabin.show(true, mode == "shop" and "TIENDA" or "ELIGE TU LOOK")
		end
		self.query = ""
		searchBox.Text = ""
		local figure = worn("figure")
		local wearing = (figure and figure.figure) and figure or worn("line")
		local first = (opts.select and Skins.byId(opts.select)) or wearing
		local startCat = "destacados"
		if opts.select and first then
			startCat = Skins.kindOf(first) == "figure" and "figuras" or (first.tab or "destacados")
		elseif mode == "pick" then
			startCat = (figure and figure.figure) and "figuras" or "lineas"
		end
		setCat(startCat)
		choose(first)
		UI.pop(heroOuter, 0.94)
	end

	function self.close()
		overlay.Visible = false
		if renderConn then
			renderConn:Disconnect()
			renderConn = nil
		end
		clearScenes()
		view.scene = nil
		for _, child in ipairs(content:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		cards = {}
		if self.onClose then
			self.onClose()
		end
	end

	function self.isOpen()
		return overlay.Visible
	end

	close.MouseButton1Click:Connect(function()
		pcall(UI.click)
		self.close()
	end)
	UserInputService.InputBegan:Connect(function(input, processed)
		if overlay.Visible and not processed and (input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB) then
			self.close()
		end
	end)

	return self
end

return SkinShop
