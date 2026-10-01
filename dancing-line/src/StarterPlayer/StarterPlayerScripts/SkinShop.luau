--[[
	SkinShop
	La pantalla de las lineas (maquetas "Elige tu linea" y "Tienda de
	lineas", README Fase V). Dos modos sobre la misma pantalla:

	  - "pick": antes de jugar un nivel. Eliges la linea, la ves correr en
	    la vista previa y "Jugar con <linea>" la equipa y empieza.
	  - "shop": la tienda. Pestanas por tipo, el especial de Robux arriba
	    ("pronto"), y comprar con notas, reclamar las de logro o ponertela.

	  - "logros": la lista de logros, cuanto llevas y lo que da cada uno.

	La vista previa es un ViewportFrame con un tramo de camino en zigzag y
	la linea dibujandose sobre el con la linea elegida, en bucle.

	Es un modulo aparte para no cargar a LineClient de locales: recibe lo
	que necesita en `ctx` y no sabe nada del resto del juego.
	ctx:
	  UI, Skins
	  wallet()        -- { notas, skins, equipped } (lo que se sabe ahora)
	  stats()         -- para los logros (Skins.stats)
	  buy(id)         -- pide al servidor; devuelve { ok, error?, notas?, skins? }
	  equip(id)       -- pide al servidor ponerse la linea
	  theme()         -- el tema del nivel elegido (para la Clasica)
	  achievements()  -- { { def, done, cur, goal } } para el modo "logros"
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local SkinShop = {}

local W, H = 1280, 720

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
	-- Arriba: volver, titulo, notas

	local back = UI.button(canvas, { name = "Back", text = "‹  Volver", size = 18, width = UDim2.new(0, 140, 0, 50), radius = 16 })
	back.Position = UDim2.new(0, 24, 0, 22)
	local title = UI.text(canvas, { text = "", size = 38, font = UI.font.display, width = UDim2.new(0, 700, 0, 44), position = UDim2.new(0.5, 0, 0, 18), anchor = Vector2.new(0.5, 0) })
	local subtitle = UI.text(canvas, { text = "", size = 15, font = UI.font.bold, tone = "inkSoft", width = UDim2.new(0, 700, 0, 20), position = UDim2.new(0.5, 0, 0, 62), anchor = Vector2.new(0.5, 0) })
	local notasChip = UI.panel(canvas, { name = "Notas", size = UDim2.new(0, 170, 0, 46), position = UDim2.new(1, -24, 0, 24), anchor = Vector2.new(1, 0), radius = 23, tone = "panelSoft", transparency = 0 })
	local notasLabel = UI.text(notasChip, { text = "", size = 20, font = UI.font.display, width = UDim2.new(1, 0, 1, 0) })

	local function refreshNotas()
		local n = player:GetAttribute("Notas") or ctx.wallet().notas or 0
		notasLabel.Text = "♪  " .. tostring(n) .. " notas"
	end
	player:GetAttributeChangedSignal("Notas"):Connect(refreshNotas)

	----------------------------------------------------------------
	-- Vista previa

	local previewBox = UI.panel(canvas, { name = "Preview", size = UDim2.new(0, 560, 0, 520), position = UDim2.new(0, 24, 0, 110), anchor = Vector2.new(0, 0), radius = 26, tone = "panelSoft", transparency = 0 })
	local viewport = Instance.new("ViewportFrame")
	viewport.BackgroundTransparency = 1
	viewport.Size = UDim2.new(1, 0, 1, -70)
	viewport.Ambient = Color3.fromRGB(200, 200, 210)
	viewport.LightColor = Color3.fromRGB(255, 255, 255)
	viewport.LightDirection = Vector3.new(-1, -2, -0.6)
	viewport.Parent = previewBox
	local vcam = Instance.new("Camera")
	vcam.FieldOfView = 30
	vcam.Parent = viewport
	viewport.CurrentCamera = vcam
	local skinName = UI.text(previewBox, { text = "", size = 30, font = UI.font.display, align = "Left", width = UDim2.new(1, -36, 0, 34), position = UDim2.new(0, 18, 1, -66) })
	local skinDesc = UI.text(previewBox, { text = "", size = 14, font = UI.font.bold, tone = "inkSoft", align = "Left", width = UDim2.new(1, -36, 0, 20), position = UDim2.new(0, 18, 1, -30) })

	-- El tramo de camino de la vista previa y la linea que lo recorre.
	local PATH = { Vector3.new(0, 0, 0), Vector3.new(16, 0, 0), Vector3.new(16, 0, 12), Vector3.new(28, 0, 12), Vector3.new(28, 0, 24), Vector3.new(40, 0, 24) }
	local function part(size, cf, color)
		local p = Instance.new("Part")
		p.Anchored = true
		p.Size = size
		p.CFrame = cf
		p.Color = color
		p.Material = Enum.Material.SmoothPlastic
		p.Parent = viewport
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
		segments[i] = part(Vector3.new(1.2, 1.2, 1.2), CFrame.new(PATH[i] + Vector3.new(0, 0.6, 0)), Color3.new(1, 1, 1))
	end
	local center = Vector3.new(20, 0, 12)
	vcam.CFrame = CFrame.lookAt(center + Vector3.new(-30, 52, 46), center)

	local previewSkin = nil
	local previewHead = nil -- Model del adorno en la vista previa
	local loopStart = os.clock()
	local function paintPreview()
		local theme = ctx.theme()
		for i, seg in ipairs(segments) do
			Skins.apply(seg, previewSkin, theme, i)
		end
	end
	local renderConn = nil
	local function stepPreview()
		local total = 0
		for i = 1, #PATH - 1 do
			total += (PATH[i + 1] - PATH[i]).Magnitude
		end
		local d = ((os.clock() - loopStart) * 14) % (total + 14)
		local acc = 0
		local headAt = PATH[#PATH] + Vector3.new(0, 0.6, 0)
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
				seg.Size = Vector3.new(1.2, 1.2, along + 1.2)
				seg.CFrame = CFrame.lookAt((a + p) / 2 + Vector3.new(0, 0.6, 0), p + Vector3.new(0, 0.6, 0) + dir * 0.01)
			end
			acc += len
			if along > 0 and along < len then
				headAt = p
			end
		end
		if previewHead and headAt then
			local t = os.clock()
			previewHead:PivotTo(CFrame.new(headAt + Vector3.new(0, 2.6, 0)) * CFrame.Angles(0, t * 2.2, 0))
		end
	end

	----------------------------------------------------------------
	-- Pestanas (tienda) y fichas

	local tabsRow = Instance.new("Frame")
	tabsRow.BackgroundTransparency = 1
	tabsRow.Position = UDim2.new(0, 608, 0, 110)
	tabsRow.Size = UDim2.new(0, 648, 0, 46)
	tabsRow.Parent = canvas
	UI.list(tabsRow, 8, true)
	local tabButtons = {}

	local grid = Instance.new("ScrollingFrame")
	grid.BackgroundTransparency = 1
	grid.BorderSizePixel = 0
	grid.ScrollBarThickness = 6
	grid.AutomaticCanvasSize = Enum.AutomaticSize.Y
	grid.CanvasSize = UDim2.new()
	grid.Parent = canvas
	local layout = Instance.new("UIGridLayout")
	layout.CellSize = UDim2.new(0, 152, 0, 168)
	layout.CellPadding = UDim2.new(0, 12, 0, 12)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = grid
	UI.pad(grid, 4, 4)

	local action = UI.button(canvas, { name = "Action", text = "", size = 22, font = UI.font.display, role = "primary", width = UDim2.new(0, 360, 0, 62), radius = 18 })
	action.AnchorPoint = Vector2.new(1, 1)
	action.Position = UDim2.new(1, -24, 1, -24)
	local note = UI.text(canvas, { text = "", size = 14, font = UI.font.bold, tone = "inkSoft", align = "Right", width = UDim2.new(0, 560, 0, 20), position = UDim2.new(1, -400, 1, -44), anchor = Vector2.new(1, 1) })

	-- La muestra de una ficha: una L con el color de la linea (el
	-- arcoiris, en degradado).
	local function swatch(parent, skin)
		local holder = Instance.new("Frame")
		holder.BackgroundTransparency = 1
		holder.Size = UDim2.new(1, -16, 0, 74)
		holder.Position = UDim2.new(0, 8, 0, 8)
		holder.Parent = parent
		local kind = Skins.kindOf(skin)
		if kind ~= "line" then
			-- Estela: puntos del color de sus particulas. Cabeza: su adorno.
			local fx = skin.fx and Skins.FX[skin.fx]
			if kind == "trail" then
				for i = 1, 5 do
					local dot = Instance.new("Frame")
					dot.BorderSizePixel = 0
					dot.AnchorPoint = Vector2.new(0.5, 0.5)
					dot.Position = UDim2.new(0.15 + i * 0.13, 0, 0.5 + math.sin(i) * 0.18, 0)
					dot.Size = UDim2.new(0, 14 - i * 2, 0, 14 - i * 2)
					dot.BackgroundColor3 = fx and fx.color or Color3.fromRGB(200, 200, 210)
					dot.BackgroundTransparency = fx and (i - 1) * 0.12 or 0.6
					dot.Parent = holder
					UI.corner(dot, 8)
				end
			else
				local gem = Instance.new("Frame")
				gem.BorderSizePixel = 0
				gem.AnchorPoint = Vector2.new(0.5, 0.5)
				gem.Position = UDim2.new(0.5, 0, 0.5, 0)
				gem.Size = UDim2.new(0, 26, 0, 26)
				gem.Rotation = 45
				gem.BackgroundColor3 = skin.deco == "cubo" and Color3.fromRGB(240, 82, 66)
					or skin.deco == "halo" and Color3.fromRGB(255, 245, 190)
					or skin.deco and Color3.fromRGB(255, 200, 70) or Color3.fromRGB(200, 200, 210)
				gem.BackgroundTransparency = skin.deco and 0 or 0.6
				gem.Parent = holder
				UI.corner(gem, skin.deco == "halo" and 13 or 4)
			end
			return
		end
		local theme = ctx.theme()
		local pieces = {
			{ UDim2.new(0.12, 0, 0.62, 0), UDim2.new(0.42, 0, 0, 12) },
			{ UDim2.new(0.5, 0, 0.18, 0), UDim2.new(0, 12, 0.56, 0) },
			{ UDim2.new(0.5, 0, 0.18, 0), UDim2.new(0.4, 0, 0, 12) },
		}
		for i, piece in ipairs(pieces) do
			local f = Instance.new("Frame")
			f.BorderSizePixel = 0
			f.Position = piece[1]
			f.Size = piece[2]
			f.BackgroundColor3 = Skins.lineColor(skin, theme, i * 4)
			f.BackgroundTransparency = skin.transparency or 0
			f.Parent = holder
			if skin.rainbow then
				local g = Instance.new("UIGradient")
				g.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 74, 74)), ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 200, 70)),
					ColorSequenceKeypoint.new(0.66, Color3.fromRGB(46, 204, 113)), ColorSequenceKeypoint.new(1, Color3.fromRGB(156, 123, 234)),
				})
				g.Parent = f
			end
			if skin.id == "avatar" then
				f.BackgroundColor3 = Color3.fromRGB(240, 82, 66)
				f.BackgroundTransparency = 0.5
			end
		end
		if skin.id == "avatar" then
			local body = Instance.new("Frame")
			body.BorderSizePixel = 0
			body.BackgroundColor3 = Color3.fromRGB(91, 141, 239)
			body.Size = UDim2.new(0, 12, 0, 20)
			body.Position = UDim2.new(0.86, -6, 0.1, 10)
			body.Parent = holder
			UI.corner(body, 3)
			local head = Instance.new("Frame")
			head.BorderSizePixel = 0
			head.BackgroundColor3 = Color3.fromRGB(255, 224, 184)
			head.Size = UDim2.new(0, 11, 0, 11)
			head.Position = UDim2.new(0.86, -5.5, 0.1, -2)
			head.Parent = holder
			UI.corner(head, 3)
		end
	end

	local function stateOf(skin)
		local wallet, stats = ctx.wallet(), ctx.stats()
		local equipped = wallet[Skins.SLOTS[Skins.kindOf(skin)].field]
		if skin.soon then
			return "soon", string.format("R$ %d · pronto", skin.robux or 0)
		elseif skin.id == equipped then
			return "equipped", "puesta"
		elseif Skins.owns(wallet, skin, stats) then
			if skin.unlock and not wallet.skins[skin.id] then
				return "claim", "¡ganada! reclámala"
			end
			return "owned", "tuya"
		elseif skin.unlock then
			return "locked", "🔒 " .. skin.desc
		end
		return "price", string.format("♪ %d", skin.price or 0)
	end

	local cards = {}
	local refresh

	-- Lo que se lleva puesto de una parte (en la cartera).
	local function worn(kind)
		local slot = Skins.SLOTS[kind]
		return Skins.byId(ctx.wallet()[slot.field]) or Skins.byId(slot.default)
	end

	local function choose(skin)
		self.selected = skin
		local kind = Skins.kindOf(skin)
		-- La vista previa lleva lo elegido y, del resto, lo que tienes puesto.
		previewSkin = kind == "line" and skin or worn("line")
		if previewHead then
			previewHead:Destroy()
		end
		previewHead = Skins.buildHead(viewport, kind == "head" and skin or worn("head"), Skins.lineColor(previewSkin, ctx.theme(), 1))
		loopStart = os.clock()
		paintPreview()
		skinName.Text = skin.name
		skinDesc.Text = (skin.desc or "") .. (kind == "trail" and skin.fx and "  ·  la estela se ve al jugar" or "")
		for id, card in pairs(cards) do
			local stroke = card:FindFirstChild("Pick")
			if stroke then
				stroke.Enabled = id == skin.id
			end
		end
		refresh()
	end

	local function buildCards()
		for _, card in pairs(cards) do
			card:Destroy()
		end
		cards = {}
		for i, skin in ipairs(Skins.LIST) do
			if self.tab == "todo" or skin.tab == self.tab or self.mode == "pick" then
				local card = UI.button(grid, { name = skin.id, text = "", order = i, radius = 16 })
				card.Size = UDim2.new(0, 152, 0, 168)
				swatch(card, skin)
				UI.text(card, { text = skin.name, size = 16, font = UI.font.display, width = UDim2.new(1, -10, 0, 36), position = UDim2.new(0, 5, 0, 86), wrap = true })
				local _, tagText = stateOf(skin)
				UI.text(card, { text = tagText, size = 12, font = UI.font.bold, tone = "inkSoft", width = UDim2.new(1, -10, 0, 34), position = UDim2.new(0, 5, 0, 124), wrap = true })
				local pick = Instance.new("UIStroke")
				pick.Name = "Pick"
				pick.Thickness = 3.5
				pick.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				pick.Enabled = self.selected ~= nil and self.selected.id == skin.id
				pick.Parent = card
				UI.bind(pick, function(p)
					pick.Color = p.accent
				end)
				card.MouseButton1Click:Connect(function()
					choose(skin)
				end)
				cards[skin.id] = card
			end
		end
	end

	-- El boton de abajo dice lo que se puede hacer con la elegida.
	function refresh()
		refreshNotas()
		local skin = self.selected
		if not skin then
			return
		end
		local state = stateOf(skin)
		action.Visible = true
		note.Text = ""
		if state == "soon" then
			action.Text = "Pronto"
			note.Text = "Se podrá comprar con Robux más adelante."
		elseif state == "locked" then
			action.Text = "Bloqueada"
			note.Text = skin.desc
		elseif state == "claim" then
			action.Text = "Reclamar " .. skin.name
		elseif state == "price" then
			action.Text = string.format("Comprar · ♪ %d", skin.price)
		elseif self.mode == "pick" then
			action.Text = "Jugar con " .. skin.name
		else
			action.Text = state == "equipped" and "Puesta" or "Ponérmela"
		end
	end

	action.MouseButton1Click:Connect(function()
		local skin = self.selected
		if not skin then
			return
		end
		local state = stateOf(skin)
		if state == "claim" or state == "price" then
			local result = ctx.buy(skin.id)
			if result and result.ok then
				note.Text = "¡Es tuya!"
				ctx.equip(skin.id)
			else
				note.Text = (result and result.error) or "No se pudo."
			end
			task.delay(0.4, function()
				buildCards()
				choose(skin)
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
				task.delay(0.4, function()
					buildCards()
					choose(skin)
				end)
			end
		end
	end)

	for i, tab in ipairs(Skins.TABS) do
		local b = UI.button(tabsRow, { name = tab.id, text = tab.label, size = 16, order = i, role = "tab", width = UDim2.new(0, 116, 1, 0), radius = 14 })
		tabButtons[tab.id] = b
		b.MouseButton1Click:Connect(function()
			self.tab = tab.id
			for id, other in pairs(tabButtons) do
				UI.setActive(other, id == tab.id)
			end
			buildCards()
		end)
	end

	----------------------------------------------------------------
	-- Abrir y cerrar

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
			UI.text(card, { text = (a.done and "✓  " or "") .. a.def.name, size = 18, font = UI.font.display, tone = a.done and "accent" or "ink", align = "Left", width = UDim2.new(1, -24, 0, 24), position = UDim2.new(0, 12, 0, 10) })
			UI.text(card, { text = a.def.desc, size = 12, font = UI.font.bold, tone = "inkSoft", align = "Left", wrap = true, width = UDim2.new(1, -24, 0, 30), position = UDim2.new(0, 12, 0, 36) })
			local reward = string.format("♪ %d", a.def.reward or 0)
			if a.def.skin and Skins.byId(a.def.skin) then
				reward ..= "  +  " .. Skins.byId(a.def.skin).name
			end
			UI.text(card, { text = reward, size = 12, font = UI.font.bold, tone = "accent", align = "Left", width = UDim2.new(0.6, 0, 0, 18), position = UDim2.new(0, 12, 0, 84) })
			UI.text(card, { text = a.done and "cumplido" or string.format("%d / %d", a.cur, a.goal), size = 12, font = UI.font.bold, tone = "inkDim", align = "Right", width = UDim2.new(0.4, -12, 0, 18), position = UDim2.new(0.6, 0, 0, 84) })
			-- Barra de progreso.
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

	function self.open(mode, opts)
		opts = opts or {}
		self.mode = mode
		local logros = mode == "logros"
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
			grid.Position = UDim2.new(0, 24, 0, 110)
			grid.Size = UDim2.new(1, -48, 0, 590)
			layout.CellSize = UDim2.new(0, 300, 0, 112)
			buildAchievementCards()
			overlay.Visible = true
			fit()
			refreshNotas()
			return
		end
		layout.CellSize = UDim2.new(0, 152, 0, 168)
		self.onPlay = opts.onPlay
		self.tab = "todo"
		for id, b in pairs(tabButtons) do
			UI.setActive(b, id == "todo")
		end
		local shop = mode == "shop"
		title.Text = shop and "TIENDA DE LÍNEAS" or "ELIGE TU LÍNEA"
		subtitle.Text = opts.subtitle or (shop and "Compra con notas · las especiales se ganan" or "")
		tabsRow.Visible = shop
		grid.Position = UDim2.new(0, 608, 0, shop and 168 or 110)
		grid.Size = UDim2.new(0, 660, 0, shop and 440 or 500)
		local equipped = worn("line")
		self.selected = equipped
		buildCards()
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
		if self.onClose then
			self.onClose()
		end
	end

	function self.isOpen()
		return overlay.Visible
	end

	back.MouseButton1Click:Connect(function()
		self.close()
	end)

	return self
end

return SkinShop
