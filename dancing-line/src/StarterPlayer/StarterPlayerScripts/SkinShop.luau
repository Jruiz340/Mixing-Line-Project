--[[
	SkinShop
	La pantalla de los diseños de la linea. Tres modos sobre la misma
	pantalla:

	  - "pick": antes de jugar un nivel. Eliges, lo ves correr en la vista
	    previa y "Jugar con <diseño>" lo pone y empieza.
	  - "shop": la tienda. Pestañas por tipo, el anuncio de "Tu avatar
	    corriendo" (Robux) arriba, y comprar con notas, reclamar los de
	    logro o ponértelo.
	  - "logros": la lista de logros, cuanto llevas y lo que da cada uno.

	LA VISTA PREVIA enseña la COMBINACION entera: la linea elegida (o la
	que llevas) corriendo en zigzag, con su estela y su adorno, o tu avatar
	corriendo en su lugar (LineLook). En un ViewportFrame Roblox no dibuja particulas ni
	cintas, asi que LineLook las imita con piezas: se ven igual que al jugar.

	La X de arriba a la derecha (y Esc, y el boton del mando B) cierra.

	Es un modulo aparte para no cargar a LineClient de locales: recibe lo
	que necesita en `ctx` y no sabe nada del resto del juego.
	ctx:
	  UI, Skins
	  wallet()        -- { notas, skins, equipped, trail, head }
	  stats()         -- para los logros (Skins.stats)
	  buy(id)         -- pide al servidor; devuelve { ok, error?, notas?, skins? }
	  equip(id)       -- pide al servidor ponerse el diseño
	  theme()         -- el tema del nivel elegido (para la Clasica)
	  achievements()  -- { { def, done, cur, goal } } para el modo "logros"
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local MarketplaceService = game:GetService("MarketplaceService")

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Config = require(Modules:WaitForChild("Config"))
local Premium = require(Modules:WaitForChild("Premium"))
local LineLook = require(script.Parent:WaitForChild("LineLook"))

local SkinShop = {}

local W, H = 1280, 720

-- El icono de cada estela y cada adorno en su ficha.
local ICONS = {
	sinestela = "—", cinta = "🎀", humo = "💨", chispas = "✨", nieve = "❄️", burbujas = "🫧",
	rayos = "⚡", fuego = "🔥", estelaarcoiris = "🌈", confeti = "🎉", polvo = "🌟",
	sincabeza = "—", cubo = "🧊", nota = "🎵", orbita = "🪐", gema = "💎", estrella = "⭐",
	auriculares = "🎧", gorro = "🥳", alas = "🕊️", halo = "😇", corona = "👑",
	coronadiamante = "💎", pez = "🐟",
}

local KIND_LABEL = { line = "Línea", trail = "Estela", head = "Adorno" }

function SkinShop.build(gui, ctx)
	local UI, Skins = ctx.UI, ctx.Skins
	local player = Players.LocalPlayer
	local self: any = { mode = "pick", tab = "todo", selected = nil, onPlay = nil, onClose = nil }

	local overlay = Instance.new("Frame")
	overlay.Name = "SkinShop"
	overlay.Size = UDim2.new(1, 0, 1, 0)
	overlay.BorderSizePixel = 0
	overlay.BackgroundTransparency = 0.04
	overlay.Visible = false
	overlay.ZIndex = 20
	overlay.Parent = gui
	UI.bind(overlay, function(p)
		overlay.BackgroundColor3 = p.bg
	end)
	-- Un brillo suave de arriba abajo: la tienda no es un menu mas.
	local glow = Instance.new("UIGradient")
	glow.Rotation = 90
	glow.Transparency = NumberSequence.new(0, 0)
	glow.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(225, 215, 240))
	glow.Parent = overlay

	local canvas = Instance.new("Frame")
	canvas.BackgroundTransparency = 1
	canvas.AnchorPoint = Vector2.new(0.5, 0.5)
	canvas.Position = UDim2.new(0.5, 0, 0.5, 0)
	canvas.Size = UDim2.new(0, W, 0, H)
	canvas.Parent = overlay
	local scale = Instance.new("UIScale")
	scale.Parent = canvas
	local function fit()
		local size = overlay.AbsoluteSize
		if size.X > 0 then
			scale.Scale = math.clamp(math.min(size.X / W, size.Y / H), 0.4, 1.5)
		end
	end
	overlay:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)

	----------------------------------------------------------------
	-- Arriba: titulo, notas y la X

	local title = UI.text(canvas, { text = "", size = 38, font = UI.font.display, width = UDim2.new(0, 700, 0, 44), position = UDim2.new(0.5, 0, 0, 16), anchor = Vector2.new(0.5, 0) })
	local subtitle = UI.text(canvas, { text = "", size = 15, font = UI.font.bold, tone = "inkSoft", width = UDim2.new(0, 760, 0, 20), position = UDim2.new(0.5, 0, 0, 60), anchor = Vector2.new(0.5, 0) })

	--[[
		LA X: arriba a la derecha, redonda y grande, que es donde todo el
		mundo la busca. Antes solo habia un "Volver" a la izquierda y el
		dueño no encontraba como salir.
	]]
	local close = UI.button(canvas, { name = "Close", text = "✕", size = 26, font = UI.font.display, width = UDim2.new(0, 54, 0, 54), radius = 27 })
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.new(1, -24, 0, 20)

	local notasChip = UI.panel(canvas, { name = "Notas", size = UDim2.new(0, 190, 0, 46), position = UDim2.new(1, -92, 0, 24), anchor = Vector2.new(1, 0), radius = 23, tone = "panelSoft", transparency = 0 })
	local notasLabel = UI.text(notasChip, { text = "", size = 20, font = UI.font.display, width = UDim2.new(1, 0, 1, 0) })
	-- Los titulos viven en la tienda Premium (pestana Titulos); desde aqui
	-- se llega con este boton (ctx.openTitles).
	if ctx.openTitles then
		local titlesTile = UI.tile(canvas, {
			name = "Titles", icon = "🏷️", text = "Títulos", tint = "pink", layout = "row",
			width = UDim2.new(0, 150, 0, 48), radius = 18, textSize = 18, iconSize = 18, shine = false,
			onClick = function()
				self.close()
				ctx.openTitles()
			end,
		})
		titlesTile.Position = UDim2.new(0, 290, 0, 24)
	end
	local testerChip = UI.panel(canvas, { name = "Tester", size = UDim2.new(0, 250, 0, 30), position = UDim2.new(0, 24, 0, 30), anchor = Vector2.new(0, 0), radius = 15, color = Color3.fromRGB(255, 214, 102), transparency = 0, visible = false })
	UI.text(testerChip, { text = "🔓  Cuenta de prueba: todo tuyo", size = 13, font = UI.font.bold, color = Color3.fromRGB(70, 50, 10), width = UDim2.new(1, 0, 1, 0) })

	local function refreshNotas()
		local n = player:GetAttribute("Notas") or ctx.wallet().notas or 0
		notasLabel.Text = "♪  " .. tostring(n) .. " notas"
	end
	player:GetAttributeChangedSignal("Notas"):Connect(refreshNotas)

	----------------------------------------------------------------
	-- Vista previa

	local previewBox = UI.panel(canvas, { name = "Preview", size = UDim2.new(0, 560, 0, 586), position = UDim2.new(0, 24, 0, 100), anchor = Vector2.new(0, 0), radius = 26, tone = "panelSoft", transparency = 0 })
	local viewport = Instance.new("ViewportFrame")
	viewport.BackgroundTransparency = 1
	viewport.Size = UDim2.new(1, 0, 1, -150)
	viewport.Ambient = Color3.fromRGB(205, 205, 215)
	viewport.LightColor = Color3.fromRGB(255, 255, 255)
	viewport.LightDirection = Vector3.new(-1, -2, -0.6)
	viewport.Parent = previewBox
	-- Las animaciones (el avatar corriendo) solo funcionan dentro de un WorldModel.
	local world = Instance.new("WorldModel")
	world.Parent = viewport
	local vcam = Instance.new("Camera")
	vcam.FieldOfView = 30
	vcam.Parent = viewport
	viewport.CurrentCamera = vcam

	local rarityPill = UI.panel(previewBox, { name = "Rarity", size = UDim2.new(0, 120, 0, 24), position = UDim2.new(0, 18, 1, -142), anchor = Vector2.new(0, 0), radius = 12, color = Color3.new(1, 1, 1), transparency = 0 })
	local rarityLabel = UI.text(rarityPill, { text = "", size = 13, font = UI.font.bold, color = Color3.new(1, 1, 1), width = UDim2.new(1, 0, 1, 0) })
	local kindLabel = UI.text(previewBox, { text = "", size = 13, font = UI.font.bold, tone = "inkDim", align = "Left", width = UDim2.new(0, 200, 0, 24), position = UDim2.new(0, 148, 1, -142) })
	local skinName = UI.text(previewBox, { text = "", size = 30, font = UI.font.display, align = "Left", width = UDim2.new(1, -36, 0, 36), position = UDim2.new(0, 18, 1, -114) })
	local skinDesc = UI.text(previewBox, { text = "", size = 14, font = UI.font.bold, tone = "inkSoft", align = "Left", wrap = true, width = UDim2.new(1, -36, 0, 22), position = UDim2.new(0, 18, 1, -78) })
	-- Lo que llevas puesto de cada parte.
	local wornRow = Instance.new("Frame")
	wornRow.BackgroundTransparency = 1
	wornRow.Size = UDim2.new(1, -36, 0, 30)
	wornRow.Position = UDim2.new(0, 18, 1, -46)
	wornRow.Parent = previewBox
	UI.list(wornRow, 6, true)
	local wornChips = {}
	for i, kind in ipairs({ "line", "trail", "head" }) do
		local chip = UI.panel(wornRow, { name = kind, size = UDim2.new(1 / 3, -4, 1, 0), anchor = Vector2.new(0, 0), radius = 10, tone = "panel", transparency = 0, order = i })
		wornChips[kind] = UI.text(chip, { text = "", size = 11, font = UI.font.bold, tone = "inkSoft", width = UDim2.new(1, -8, 1, 0), position = UDim2.new(0, 4, 0, 0), wrap = true })
	end

	-- El zigzag de la vista previa (una tira de suelo) y la linea que lo recorre.
	local PATH = { Vector3.new(0, 0, 0), Vector3.new(16, 0, 0), Vector3.new(16, 0, 12), Vector3.new(28, 0, 12), Vector3.new(28, 0, 24), Vector3.new(40, 0, 24) }
	local LINE = 1.2
	local function part(size, cf, color)
		local p = Instance.new("Part")
		p.Anchored = true
		p.Size = size
		p.CFrame = cf
		p.Color = color
		p.Material = Enum.Material.SmoothPlastic
		p.Parent = world
		return p
	end
	for i = 1, #PATH - 1 do
		local a, b = PATH[i], PATH[i + 1]
		local mid = (a + b) / 2
		local len = (b - a).Magnitude
		local horizontal = math.abs(b.X - a.X) > 0
		part(horizontal and Vector3.new(len + 3, 1, 3) or Vector3.new(3, 1, len + 3), CFrame.new(mid - Vector3.new(0, 0.5, 0)), Color3.fromRGB(248, 248, 252))
		part(horizontal and Vector3.new(len + 3, 2, 3) or Vector3.new(3, 2, len + 3), CFrame.new(mid - Vector3.new(0, 2, 0)), Color3.fromRGB(124, 207, 188))
	end
	local segments = {}
	for i = 1, #PATH - 1 do
		segments[i] = part(Vector3.new(LINE, LINE, LINE), CFrame.new(PATH[i] + Vector3.new(0, LINE / 2, 0)), Color3.new(1, 1, 1))
	end
	local center = Vector3.new(20, 0, 12)
	vcam.CFrame = CFrame.lookAt(center + Vector3.new(-30, 52, 46), center)

	local preview = { line = nil, look = nil }
	local loopStart = os.clock()
	local renderConn = nil

	local function stepPreview()
		local total = 0
		for i = 1, #PATH - 1 do
			total += (PATH[i + 1] - PATH[i]).Magnitude
		end
		local d = ((os.clock() - loopStart) * 12) % (total + 10)
		local acc = 0
		local headAt, headDir = PATH[#PATH], (PATH[#PATH] - PATH[#PATH - 1]).Unit
		for i, seg in ipairs(segments) do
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
		if preview.look then
			preview.look:update(headAt + Vector3.new(0, LINE / 2, 0), headDir, false)
		end
	end

	----------------------------------------------------------------
	-- Pestañas, anuncio y fichas

	local tabsRow = Instance.new("Frame")
	tabsRow.BackgroundTransparency = 1
	tabsRow.Position = UDim2.new(0, 608, 0, 100)
	tabsRow.Size = UDim2.new(0, 648, 0, 44)
	tabsRow.Parent = canvas
	UI.list(tabsRow, 8, true)
	local tabButtons = {}

	--[[
		EL ANUNCIO: "Tu avatar", lo unico que se paga con Robux.
		Con tu cara (la foto de tu avatar) y el precio; tocarlo lo elige.
	]]
	local banner = Instance.new("TextButton")
	banner.Name = "AvatarBanner"
	banner.Text = ""
	banner.AutoButtonColor = false
	banner.BorderSizePixel = 0
	banner.Position = UDim2.new(0, 608, 0, 152)
	banner.Size = UDim2.new(0, 648, 0, 92)
	banner.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	banner.Parent = canvas
	UI.corner(banner, 20)
	local bannerGradient = Instance.new("UIGradient")
	bannerGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 196, 64)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 120, 170)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 110, 255)),
	})
	bannerGradient.Parent = banner
	local face = Instance.new("ImageLabel")
	face.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	face.BackgroundTransparency = 0.3
	face.Size = UDim2.new(0, 72, 0, 72)
	face.Position = UDim2.new(0, 10, 0.5, 0)
	face.AnchorPoint = Vector2.new(0, 0.5)
	face.Parent = banner
	UI.corner(face, 36)
	task.spawn(function()
		local ok, image = pcall(function()
			return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
		end)
		if ok then
			face.Image = image
		end
	end)
	UI.text(banner, { text = "TU AVATAR ES LA LÍNEA", size = 24, font = UI.font.display, color = Color3.new(1, 1, 1), align = "Left", width = UDim2.new(0, 420, 0, 30), position = UDim2.new(0, 96, 0, 14) })
	UI.text(banner, { text = "En vez de la línea corre tu personaje de Roblox, con tu ropa y tus accesorios", size = 13, font = UI.font.bold, color = Color3.fromRGB(255, 250, 240), align = "Left", wrap = true, width = UDim2.new(0, 380, 0, 36), position = UDim2.new(0, 96, 0, 44) })
	local bannerPrice = UI.text(banner, { text = "", size = 20, font = UI.font.display, color = Color3.new(1, 1, 1), width = UDim2.new(0, 130, 0, 44), position = UDim2.new(1, -16, 0.5, 0), anchor = Vector2.new(1, 0.5) })
	local bannerStroke = UI.stroke(banner, Color3.new(1, 1, 1), 2.5, 0.2)
	bannerStroke.Enabled = false

	local grid = Instance.new("ScrollingFrame")
	grid.BackgroundTransparency = 1
	grid.BorderSizePixel = 0
	grid.ScrollBarThickness = 6
	grid.AutomaticCanvasSize = Enum.AutomaticSize.Y
	grid.CanvasSize = UDim2.new()
	grid.Parent = canvas
	local layout = Instance.new("UIGridLayout")
	layout.CellSize = UDim2.new(0, 152, 0, 176)
	layout.CellPadding = UDim2.new(0, 10, 0, 10)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = grid
	UI.pad(grid, 4, 4)

	local action = UI.button(canvas, { name = "Action", text = "", size = 22, font = UI.font.display, role = "primary", width = UDim2.new(0, 360, 0, 62), radius = 18 })
	action.AnchorPoint = Vector2.new(1, 1)
	action.Position = UDim2.new(1, -24, 1, -24)
	local note = UI.text(canvas, { text = "", size = 14, font = UI.font.bold, tone = "inkSoft", align = "Right", wrap = true, width = UDim2.new(0, 280, 0, 40), position = UDim2.new(1, -396, 1, -34), anchor = Vector2.new(1, 1) })

	local function owns(skin)
		return Skins.owns(ctx.wallet(), skin, ctx.stats(), player.UserId)
	end

	-- El numero del GamePass que da un diseño de Robux (0 = no se vende).
	local function passIdFor(skin)
		local pass = Premium.pass(skin.pass or "avatar")
		return pass and pass.id or 0
	end

	local function stateOf(skin)
		local wallet, stats = ctx.wallet(), ctx.stats()
		local equipped = wallet[Skins.SLOTS[Skins.kindOf(skin)].field]
		if skin.id == equipped then
			return "equipped", "✓ puesta"
		elseif skin.unlock and Skins.unlocked(skin, stats) and not wallet.skins[skin.id] then
			return "claim", "¡ganada! reclámala"
		elseif owns(skin) then
			return "owned", "tuya"
		elseif skin.robux then
			return "robux", string.format("R$ %d", skin.robux)
		elseif skin.unlock then
			return "locked", "🔒 " .. skin.desc
		end
		return "price", string.format("♪ %d", skin.price or 0)
	end

	-- La muestra de una ficha: la linea en L (con su material y sus rayas),
	-- o el icono de la estela / el adorno, sobre el color de su rareza.
	local function swatch(parent, skin)
		local holder = Instance.new("Frame")
		holder.BorderSizePixel = 0
		holder.Size = UDim2.new(1, -16, 0, 78)
		holder.Position = UDim2.new(0, 8, 0, 10)
		holder.BackgroundColor3 = Skins.RARITY[Skins.rarity(skin)].color
		holder.BackgroundTransparency = 0.78
		holder.Parent = parent
		UI.corner(holder, 12)
		local kind = Skins.kindOf(skin)
		if skin.avatar then
			local img = face:Clone()
			img.Size = UDim2.new(0, 64, 0, 64)
			img.Position = UDim2.new(0.5, 0, 0.5, 0)
			img.AnchorPoint = Vector2.new(0.5, 0.5)
			img.Parent = holder
			return
		end
		if kind ~= "line" then
			local icon = UI.text(holder, { text = ICONS[skin.id] or "?", size = 42, font = UI.font.display, width = UDim2.new(1, 0, 1, 0) })
			icon.TextTransparency = (ICONS[skin.id] == "—") and 0.5 or 0
			-- La cinta de la estela, de sus colores, por debajo del icono.
			if skin.ribbon then
				local bar = Instance.new("Frame")
				bar.BorderSizePixel = 0
				bar.Size = UDim2.new(0.8, 0, 0, 6)
				bar.Position = UDim2.new(0.1, 0, 1, -12)
				bar.BackgroundColor3 = Color3.new(1, 1, 1)
				bar.Parent = holder
				UI.corner(bar, 3)
				local g = Instance.new("UIGradient")
				local colors = skin.ribbon.rainbow and Skins.RAINBOW or skin.ribbon.colors
				local keys = {}
				for i, c in ipairs(colors) do
					table.insert(keys, ColorSequenceKeypoint.new((i - 1) / math.max(#colors - 1, 1), c))
				end
				if #keys == 1 then
					table.insert(keys, ColorSequenceKeypoint.new(1, colors[1]))
				end
				g.Color = ColorSequence.new(keys)
				g.Transparency = NumberSequence.new(1, 0)
				g.Parent = bar
			end
			return
		end
		local theme = ctx.theme()
		local pieces = {
			{ UDim2.new(0.14, 0, 0.62, 0), UDim2.new(0.42, 0, 0, 14) },
			{ UDim2.new(0.5, 0, 0.18, 0), UDim2.new(0, 14, 0.58, 0) },
			{ UDim2.new(0.5, 0, 0.18, 0), UDim2.new(0.38, 0, 0, 14) },
		}
		for i, piece in ipairs(pieces) do
			local f = Instance.new("Frame")
			f.BorderSizePixel = 0
			f.Position = piece[1]
			f.Size = piece[2]
			f.BackgroundColor3 = Skins.lineColor(skin, theme, i)
			f.BackgroundTransparency = math.min(skin.transparency or 0, 0.5)
			f.Parent = holder
			UI.corner(f, 3)
			if skin.rainbow then
				local g = Instance.new("UIGradient")
				local keys = {}
				for k, c in ipairs(Skins.RAINBOW) do
					table.insert(keys, ColorSequenceKeypoint.new((k - 1) / (#Skins.RAINBOW - 1), c))
				end
				g.Color = ColorSequence.new(keys)
				g.Parent = f
			elseif skin.neon or skin.glow then
				-- Lo que brilla lleva un halo.
				UI.stroke(f, skin.glow or Skins.lineColor(skin, theme, i), 2, 0.4)
			end
		end
	end

	local cards = {}
	local refresh

	-- Lo que se lleva puesto de una parte (en la cartera).
	local function worn(kind)
		local slot = Skins.SLOTS[kind]
		return Skins.byId(ctx.wallet()[slot.field]) or Skins.byId(slot.default)
	end

	local function refreshWorn()
		for kind, label in pairs(wornChips) do
			label.Text = KIND_LABEL[kind] .. ": " .. worn(kind).name
		end
	end

	-- Rehace la vista previa con lo elegido y, de lo demas, lo que llevas.
	local function rebuildPreview(skin)
		local kind = Skins.kindOf(skin)
		local function pick(k)
			return kind == k and skin or worn(k)
		end
		preview.line = pick("line")
		for i, seg in ipairs(segments) do
			Skins.apply(seg, preview.line, ctx.theme(), i)
		end
		if preview.look then
			preview.look:destroy()
		end
		preview.look = LineLook.new(world, {
			line = preview.line, trail = pick("trail"), head = pick("head"),
			theme = ctx.theme(), viewport = true, scale = LINE / 2.8, lineHeight = LINE,
			runnerTemplate = LineLook.runnerTemplate(player.UserId),
		})
		loopStart = os.clock()
	end

	local function choose(skin)
		self.selected = skin
		local kind = Skins.kindOf(skin)
		rebuildPreview(skin)
		local rarity = Skins.RARITY[Skins.rarity(skin)]
		rarityPill.BackgroundColor3 = rarity.color
		rarityLabel.Text = rarity.label
		kindLabel.Text = KIND_LABEL[kind]
		skinName.Text = skin.name
		skinDesc.Text = skin.desc or ""
		for id, card in pairs(cards) do
			local stroke = card:FindFirstChild("Pick")
			if stroke then
				stroke.Enabled = id == skin.id
			end
		end
		bannerStroke.Enabled = skin.id == "avatar"
		refresh()
	end

	local function visible(skin)
		if self.tab == "todo" then
			return skin.id ~= "avatar" -- el avatar va en el anuncio de arriba
		end
		return skin.tab == self.tab
	end

	local function buildCards()
		for _, card in pairs(cards) do
			card:Destroy()
		end
		cards = {}
		for i, skin in ipairs(Skins.LIST) do
			if visible(skin) then
				local state, tagText = stateOf(skin)
				local card = UI.button(grid, { name = skin.id, text = "", order = i, radius = 16 })
				card.Size = UDim2.new(0, 152, 0, 176)
				swatch(card, skin)
				UI.text(card, { text = skin.name, size = 16, font = UI.font.display, width = UDim2.new(1, -10, 0, 36), position = UDim2.new(0, 5, 0, 92), wrap = true })
				-- La etiqueta de abajo: precio, "tuya", "puesta"...
				local tag = UI.panel(card, { name = "Tag", size = UDim2.new(1, -20, 0, 26), position = UDim2.new(0.5, 0, 1, -10), anchor = Vector2.new(0.5, 1), radius = 13,
					color = state == "equipped" and Color3.fromRGB(80, 200, 130) or (state == "robux" and Color3.fromRGB(255, 196, 64)) or nil,
					tone = "panel", transparency = 0 })
				UI.text(tag, { text = tagText, size = 12, font = UI.font.bold, tone = (state == "equipped" or state == "robux") and nil or "inkSoft",
					color = (state == "equipped" or state == "robux") and Color3.new(1, 1, 1) or nil, width = UDim2.new(1, -6, 1, 0), position = UDim2.new(0, 3, 0, 0) })
				-- El borde de su rareza.
				local rare = UI.stroke(card, Skins.RARITY[Skins.rarity(skin)].color, 2, 0.35)
				rare.Name = "Rarity"
				local pick = Instance.new("UIStroke")
				pick.Name = "Pick"
				pick.Thickness = 4
				pick.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				pick.Enabled = self.selected ~= nil and self.selected.id == skin.id
				pick.Parent = card
				UI.bind(pick, function(p)
					pick.Color = p.accent
				end)
				if state == "locked" then
					card.BackgroundTransparency = 0.35
				end
				card.MouseButton1Click:Connect(function()
					choose(skin)
				end)
				cards[skin.id] = card
			end
		end
	end

	-- El boton de abajo dice lo que se puede hacer con lo elegido.
	function refresh()
		refreshNotas()
		refreshWorn()
		local avatar = Skins.byId("avatar")
		local avatarState = stateOf(avatar)
		bannerPrice.Text = avatarState == "equipped" and "✓ Puesto" or (avatarState == "owned" and "Tuyo" or string.format("R$ %d", avatar.robux or 0))
		local skin = self.selected
		if not skin then
			return
		end
		local state = stateOf(skin)
		action.Visible = true
		note.Text = ""
		if state == "robux" then
			action.Text = string.format("Comprar · R$ %d", skin.robux or 0)
			if passIdFor(skin) <= 0 then
				note.Text = "Aún no está a la venta."
			elseif skin.pass == "pack" then
				note.Text = "Viene en el Pack Premium (con 2 piezas más y un título)."
			end
		elseif state == "locked" then
			action.Text = "Bloqueada"
			note.Text = skin.desc
		elseif state == "claim" then
			action.Text = "Reclamar " .. skin.name
		elseif state == "price" then
			action.Text = string.format("Comprar · ♪ %d", skin.price)
			local notas = player:GetAttribute("Notas") or ctx.wallet().notas or 0
			if notas < skin.price then
				note.Text = string.format("Te faltan %d notas: se ganan jugando.", skin.price - notas)
			end
		elseif self.mode == "pick" then
			action.Text = "Jugar con " .. skin.name
		else
			action.Text = state == "equipped" and "✓ Puesta" or "Ponérmela"
		end
	end

	local function rebuildKeeping(skin)
		buildCards()
		choose(skin)
	end

	-- Comprar lo de Robux: el GamePass que lo da (Premium.PASSES).
	local function buyRobux(skin)
		local passId = passIdFor(skin)
		if passId <= 0 then
			note.Text = "Aún no está a la venta (falta crear el pase en Roblox)."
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
				note.Text = pass.key == "avatar" and "¡Tu avatar ya corre contigo!" or "¡Ya es tuyo!"
				rebuildKeeping(self.selected or Skins.byId("avatar"))
			end
		end
	end)

	action.MouseButton1Click:Connect(function()
		local skin = self.selected
		if not skin then
			return
		end
		local state = stateOf(skin)
		if state == "robux" then
			buyRobux(skin)
		elseif state == "claim" or state == "price" then
			local result = ctx.buy(skin.id)
			if result and result.ok then
				note.Text = "¡Es tuya!"
				ctx.equip(skin.id)
			else
				note.Text = (result and result.error) or "No se pudo."
			end
			task.delay(0.3, function()
				rebuildKeeping(skin)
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
				task.delay(0.2, function()
					rebuildKeeping(skin)
				end)
			end
		end
	end)

	banner.MouseButton1Click:Connect(function()
		choose(Skins.byId("avatar"))
	end)

	local function setTab(id)
		self.tab = id
		for other, b in pairs(tabButtons) do
			UI.setActive(b, other == id)
		end
		buildCards()
	end
	for i, tab in ipairs(Skins.TABS) do
		local b = UI.button(tabsRow, { name = tab.id, text = tab.label, size = 16, order = i, role = "tab", width = UDim2.new(0, 120, 1, 0), radius = 14 })
		tabButtons[tab.id] = b
		b.MouseButton1Click:Connect(function()
			setTab(tab.id)
		end)
	end

	----------------------------------------------------------------
	-- Logros

	--[[
		Modo "logros": la lista de logros (ctx.achievements()), cada uno con
		lo que pide, cuanto llevas y lo que da. Los cumplidos, con borde de
		color y ✓.
	]]
	local function buildAchievementCards()
		for _, card in pairs(cards) do
			card:Destroy()
		end
		cards = {}
		for i, a in ipairs(ctx.achievements()) do
			local card = UI.panel(grid, { name = a.def.id, size = UDim2.new(0, 300, 0, 112), anchor = Vector2.new(0, 0), radius = 16, tone = "panelSoft", transparency = a.done and 0 or 0.25 })
			card.LayoutOrder = (a.done and 0 or 100) + i
			-- Los secretos no se cuentan hasta que se consiguen.
			local hidden = a.def.secret and not a.done
			UI.text(card, { text = (a.done and "✓  " or "") .. (hidden and "🔒 Logro secreto" or a.def.name), size = 18, font = UI.font.display, tone = a.done and "accent" or "ink", align = "Left", width = UDim2.new(1, -24, 0, 24), position = UDim2.new(0, 12, 0, 10) })
			UI.text(card, { text = hidden and "¿Qué será? Explora el parque y sus animales..." or a.def.desc, size = 12, font = UI.font.bold, tone = "inkSoft", align = "Left", wrap = true, width = UDim2.new(1, -24, 0, 30), position = UDim2.new(0, 12, 0, 36) })
			local reward = string.format("♪ %d", a.def.reward or 0)
			if a.def.skin and Skins.byId(a.def.skin) then
				reward ..= "  +  " .. Skins.byId(a.def.skin).name
			end
			UI.text(card, { text = reward, size = 12, font = UI.font.bold, tone = "accent", align = "Left", width = UDim2.new(0.6, 0, 0, 18), position = UDim2.new(0, 12, 0, 84) })
			UI.text(card, { text = a.done and "cumplido" or string.format("%d / %d", a.cur, a.goal), size = 12, font = UI.font.bold, tone = "inkDim", align = "Right", width = UDim2.new(0.4, -12, 0, 18), position = UDim2.new(0.6, 0, 0, 84) })
			local track = Instance.new("Frame")
			track.BorderSizePixel = 0
			track.Size = UDim2.new(1, -24, 0, 4)
			track.Position = UDim2.new(0, 12, 0, 74)
			track.Parent = card
			UI.corner(track, 2)
			UI.bind(track, function(pal) track.BackgroundColor3 = pal.panel end)
			local fill = Instance.new("Frame")
			fill.BorderSizePixel = 0
			fill.Size = UDim2.new(a.goal > 0 and math.clamp(a.cur / a.goal, 0, 1) or 0, 0, 1, 0)
			fill.Parent = track
			UI.corner(fill, 2)
			UI.bind(fill, function(pal) fill.BackgroundColor3 = pal.accent end)
			cards[a.def.id] = card
		end
	end

	----------------------------------------------------------------
	-- Abrir y cerrar

	function self.open(mode, opts)
		opts = opts or {}
		self.mode = mode
		local logros = mode == "logros"
		testerChip.Visible = Skins.isTester(player.UserId) and not logros
		previewBox.Visible = not logros
		action.Visible = not logros
		note.Visible = not logros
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
			tabsRow.Visible = false
			banner.Visible = false
			grid.Position = UDim2.new(0, 24, 0, 100)
			grid.Size = UDim2.new(1, -48, 0, 596)
			layout.CellSize = UDim2.new(0, 300, 0, 112)
			buildAchievementCards()
			overlay.Visible = true
			fit()
			refreshNotas()
			return
		end
		layout.CellSize = UDim2.new(0, 152, 0, 176)
		self.onPlay = opts.onPlay
		local shop = mode == "shop"
		title.Text = shop and "TIENDA" or "ELIGE TU LÍNEA"
		subtitle.Text = opts.subtitle or (shop and "Líneas, estelas, adornos y tu avatar · se compran con notas, y las especiales se ganan" or "")
		tabsRow.Visible = true
		banner.Visible = shop
		grid.Position = UDim2.new(0, 608, 0, shop and 254 or 152)
		grid.Size = UDim2.new(0, 660, 0, shop and 360 or 462)
		local equipped = worn("line")
		self.selected = equipped
		setTab("todo")
		overlay.Visible = true
		fit()
		choose(equipped)
		local s = Instance.new("UIScale")
		s.Scale = 0.94
		s.Parent = previewBox
		TweenService:Create(s, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		if not renderConn then
			renderConn = RunService.RenderStepped:Connect(stepPreview)
		end
	end

	function self.close()
		overlay.Visible = false
		if renderConn then
			renderConn:Disconnect()
			renderConn = nil
		end
		if preview.look then
			preview.look:destroy()
			preview.look = nil
		end
		if self.onClose then
			self.onClose()
		end
	end

	function self.isOpen()
		return overlay.Visible
	end

	close.MouseButton1Click:Connect(function()
		self.close()
	end)
	-- Esc, o B en el mando, tambien cierran.
	UserInputService.InputBegan:Connect(function(input, processed)
		if overlay.Visible and not processed and (input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB) then
			self.close()
		end
	end)

	return self
end

return SkinShop
