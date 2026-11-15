--[[
	LA TIENDA PREMIUM (05/10/2026): la ventana. Lo que se vende y como se
	da esta en Premium y Titles (compartidos) y en ProgressService; aqui
	solo se muestra y se piden las compras a Roblox.

	Una noche de caramelo (fondo lila oscuro con destellos que suben) y, a
	la izquierda, cinco pestanas de pastilla:
	  ✨ Destacado      el Pack Premium y el VIP, en grande, y tu
	                    multiplicador de notas.
	  ⚡ Potenciadores  notas x2 y suerte de pesca x3 (30 min), con el
	                    tiempo que les queda si estan activos.
	  👑 Accesorios     los diseños premium (y el del lago, que no se
	                    vende: se pesca).
	  🏷️ Títulos        todos los titulos: los tuyos se llevan, los de
	                    notas se compran aqui mismo, y los demas dicen
	                    como se consiguen.
	  ♪ Notas           paquetes de notas.
	Se compra con los avisos de Roblox (PromptProductPurchase y
	PromptGamePassPurchase). Lo que tiene numero 0 en Config.premium dice
	"Pronto". Se cierra con la X, Esc o B.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local MarketplaceService = game:GetService("MarketplaceService")

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Premium = require(Modules:WaitForChild("Premium"))
local Titles = require(Modules:WaitForChild("Titles"))
-- (15/11/2026) las piezas del paquete ui-juego del dueño
local UISkin = require(script.Parent:WaitForChild("UISkin"))
local TAB_ICON = { destacado = "estrella", boosts = "rayo", accesorios = "corona", titulos = "etiqueta", notas = "nota" }

local PremiumShop = {}

local W, H = 1180, 700
-- (fase 9, 13/11/2026) LA VITRINA DE LATÓN: la tienda Premium era morada
-- con fichas blancas de un color por sección ("desorden visual"). Ahora es
-- nogal de noche como Ofertas y Donar: fichas de nogal con una vitrina
-- oscura iluminada para el icono, filos y botones de latón.
local NIGHT = Color3.fromRGB(20, 14, 10)
local NIGHT2 = Color3.fromRGB(62, 42, 29)
local INK = Color3.fromRGB(242, 234, 216)
local INK_SOFT = Color3.fromRGB(206, 194, 174)
local BRASS = Color3.fromRGB(217, 164, 65)
local BRASS_L = Color3.fromRGB(255, 214, 120)
local WALNUT = Color3.fromRGB(62, 43, 30)
local WALNUT_D = Color3.fromRGB(40, 28, 20)

local TABS = {
	{ id = "destacado", icon = "✨", text = "Destacado", tint = "butter" },
	{ id = "boosts", icon = "⚡", text = "Potenciadores", tint = "mint" },
	{ id = "accesorios", icon = "👑", text = "Accesorios", tint = "lilac" },
	{ id = "titulos", icon = "🏷️", text = "Títulos", tint = "pink" },
	{ id = "notas", icon = "♪", text = "Notas", tint = "peach" },
}

-- Los iconos de los diseños premium en sus fichas.
local SKIN_ICON = { nebulosa = "🌌", cometa = "☄️", coronadiamante = "💎", avatar = "🏃", pez = "🐟" }

local function tween(object, seconds, goal, style, direction)
	local t = TweenService:Create(object, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out), goal)
	t:Play()
	return t
end

local function clock(seconds)
	seconds = math.max(0, math.floor(seconds))
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

--[[
	ctx: { UI, Skins, wallet(), equip(id), toast(text), celebrate(info) }
]]
function PremiumShop.build(gui, ctx)
	local UI, Skins = ctx.UI, ctx.Skins
	local player = Players.LocalPlayer
	local remotes = Modules:WaitForChild("Remotes")
	local self: any = { tab = "destacado", data = nil }

	local overlay = Instance.new("Frame")
	overlay.Name = "PremiumShop"
	overlay.Size = UDim2.new(1, 0, 1, 0)
	overlay.BorderSizePixel = 0
	overlay.BackgroundColor3 = Color3.new(1, 1, 1)
	overlay.Visible = false
	overlay.ZIndex = 25
	overlay.Parent = gui
	local night = Instance.new("UIGradient")
	night.Rotation = 90
	night.Color = ColorSequence.new(NIGHT2, NIGHT)
	night.Parent = overlay

	-- Destellos que suben despacio por el fondo.
	local sparkles = Instance.new("Frame")
	sparkles.BackgroundTransparency = 1
	sparkles.Size = UDim2.new(1, 0, 1, 0)
	sparkles.ClipsDescendants = true
	sparkles.Parent = overlay
	local rng = Random.new(5)
	for i = 1, 16 do
		local s = Instance.new("TextLabel")
		s.BackgroundTransparency = 1
		s.Text = i % 3 == 0 and "✦" or "✧"
		s.Font = UI.font.display
		s.TextSize = rng:NextInteger(14, 30)
		s.TextColor3 = i % 2 == 0 and BRASS_L or BRASS
		s.Size = UDim2.new(0, 30, 0, 30)
		s.AnchorPoint = Vector2.new(0.5, 0.5)
		s.Parent = sparkles
		task.spawn(function()
			task.wait(i * 0.7)
			while s.Parent do
				local x = rng:NextNumber(0.02, 0.98)
				local seconds = rng:NextNumber(9, 15)
				s.Position = UDim2.new(x, 0, 1.05, 0)
				s.TextTransparency = 0.2
				tween(s, seconds, { Position = UDim2.new(x, 0, -0.05, 0), TextTransparency = 0.8, Rotation = rng:NextNumber(-90, 90) }, Enum.EasingStyle.Linear)
				task.wait(seconds)
			end
		end)
	end

	local canvas = Instance.new("Frame")
	canvas.BackgroundTransparency = 1
	canvas.AnchorPoint = Vector2.new(0.5, 0.5)
	canvas.Position = UDim2.new(0.5, 0, 0.5, 0)
	canvas.Size = UDim2.new(0, W, 0, H)
	canvas.Parent = overlay
	-- Se llama "Fit" para que UI.pop sepa volver a este tamano (ver UI.fit).
	local scale = Instance.new("UIScale")
	scale.Name = "Fit"
	scale.Parent = canvas
	local function fit()
		local size = overlay.AbsoluteSize
		if size.X > 0 then
			local value = math.clamp(math.min(size.X / W, size.Y / H), 0.4, 1.4)
			scale:SetAttribute("Base", value)
			scale.Scale = value
		end
	end
	overlay:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)

	----------------------------------------------------------------
	-- Arriba: titulo dorado, tus notas y la X

	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Font = UI.font.display
	title.Text = "💎 TIENDA PREMIUM"
	title.TextSize = 42
	title.TextColor3 = Color3.new(1, 1, 1)
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Position = UDim2.new(0, 28, 0, 18)
	title.Size = UDim2.new(0, 600, 0, 50)
	title.Parent = canvas
	local gold = Instance.new("UIGradient")
	gold.Rotation = 90
	gold.Color = ColorSequence.new(Color3.fromRGB(255, 244, 190), Color3.fromRGB(255, 190, 80))
	gold.Parent = title
	local titleEdge = Instance.new("UIStroke")
	titleEdge.Color = Color3.fromRGB(90, 50, 20)
	titleEdge.Thickness = 2
	titleEdge.Transparency = 0.4
	titleEdge.Parent = title
	local subtitle = Instance.new("TextLabel")
	subtitle.BackgroundTransparency = 1
	subtitle.Font = UI.font.bold
	subtitle.Text = "Potenciadores, accesorios exclusivos, títulos y notas"
	subtitle.TextSize = 15
	subtitle.TextColor3 = INK_SOFT
	subtitle.TextXAlignment = Enum.TextXAlignment.Left
	subtitle.Position = UDim2.new(0, 30, 0, 66)
	subtitle.Size = UDim2.new(0, 600, 0, 20)
	subtitle.Parent = canvas

	local close = UI.tile(canvas, { name = "Close", icon = "✕", iconSize = 26, tint = "coral", width = UDim2.new(0, 56, 0, 58), radius = 28, shine = false })
	close.AnchorPoint = Vector2.new(1, 0)
	close.Position = UDim2.new(1, -24, 0, 18)
	UISkin.skinTile(close, "circular", "cerrar")

	local notasPill = Instance.new("Frame")
	notasPill.BackgroundColor3 = UI.pastel.butter.fill
	notasPill.Size = UDim2.new(0, 170, 0, 44)
	notasPill.AnchorPoint = Vector2.new(1, 0)
	notasPill.Position = UDim2.new(1, -96, 0, 24)
	notasPill.Parent = canvas
	UI.corner(notasPill, 22)
	UI.stroke(notasPill, UI.pastel.butter.lip, 3, 0)
	-- (15/11/2026) las notas en su pastilla oscura con filo de oro
	notasPill.BackgroundColor3 = UISkin.C.fondo
	notasPill:FindFirstChildOfClass("UIStroke").Color = UISkin.C.oroOscuro
	notasPill:FindFirstChildOfClass("UIStroke").Thickness = 1.5
	local notasLabel = Instance.new("TextLabel")
	notasLabel.BackgroundTransparency = 1
	notasLabel.Size = UDim2.new(1, 0, 1, 0)
	notasLabel.Font = UI.font.display
	notasLabel.TextSize = 22
	notasLabel.TextColor3 = UISkin.C.oro
	notasLabel.Parent = notasPill
	local function refreshNotas()
		notasLabel.Text = "♪ " .. tostring(player:GetAttribute("Notas") or ctx.wallet().notas or 0)
	end
	player:GetAttributeChangedSignal("Notas"):Connect(refreshNotas)

	-- Un aviso abajo al centro (compras, errores).
	local note = Instance.new("TextLabel")
	note.BackgroundTransparency = 1
	note.Font = UI.font.bold
	note.TextSize = 15
	note.TextColor3 = UI.pastel.butter.fill
	note.Text = ""
	note.AnchorPoint = Vector2.new(0.5, 1)
	note.Position = UDim2.new(0.5, 110, 1, -6)
	note.Size = UDim2.new(0, 800, 0, 22)
	note.Parent = canvas
	local function say(text)
		note.Text = text
		UI.pop(note, 1.15)
	end

	----------------------------------------------------------------
	-- Pestanas a la izquierda y la zona de contenido

	local rail = Instance.new("Frame")
	rail.BackgroundTransparency = 1
	rail.Position = UDim2.new(0, 24, 0, 110)
	rail.Size = UDim2.new(0, 220, 0, 400)
	rail.Parent = canvas
	UI.list(rail, 12)

	local content = Instance.new("ScrollingFrame")
	content.Name = "Content"
	content.BackgroundColor3 = WALNUT_D
	content.BackgroundTransparency = 0.05
	content.BorderSizePixel = 0
	content.Position = UDim2.new(0, 262, 0, 106)
	content.Size = UDim2.new(0, 894, 0, 560)
	content.ScrollBarThickness = 6
	content.ScrollBarImageColor3 = BRASS
	UI.stroke(content, BRASS, 1.5, 0.35)
	content.AutomaticCanvasSize = Enum.AutomaticSize.Y
	content.CanvasSize = UDim2.new()
	content.Parent = canvas
	UI.corner(content, 24)
	UI.pad(content, 18, 18)

	local tabTiles = {}
	local timers = {}

	local function clear()
		timers = {}
		for _, child in ipairs(content:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
	end

	-- Un texto blanco sobre la noche.
	local function text(parent, props)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Font = props.font or UI.font.display
		l.Text = props.text or ""
		l.TextSize = props.size or 18
		l.TextColor3 = props.color or INK
		l.TextWrapped = props.wrap or false
		l.TextXAlignment = Enum.TextXAlignment[props.align or "Center"]
		l.TextYAlignment = Enum.TextYAlignment[props.valign or "Center"]
		l.Position = props.position or UDim2.new()
		l.Size = props.sizeU or UDim2.new(1, 0, 0, (props.size or 18) + 6)
		l.AnchorPoint = props.anchor or Vector2.zero
		l.LayoutOrder = props.order or 0
		l.Parent = parent
		return l
	end

	-- Una ficha: tarjeta blanca con una franja de color arriba, el icono,
	-- el nombre, la descripcion y un boton abajo.
	local function card(parent, props)
		local tint = UI.pastel[props.tint or "lilac"]
		local f = Instance.new("Frame")
		f.Name = props.name or "Card"
		f.BackgroundColor3 = WALNUT
		f.Size = props.sizeU or UDim2.new(0, 270, 0, 300)
		f.LayoutOrder = props.order or 0
		f.Parent = parent
		UI.corner(f, 22)
		UI.stroke(f, BRASS, 1.5, 0.2)
		do
			local wood = Instance.new("UIGradient")
			wood.Rotation = 90
			wood.Color = ColorSequence.new(Color3.fromRGB(255, 236, 214), Color3.fromRGB(150, 132, 120))
			wood.Parent = f
		end
		-- La vitrina: un hueco oscuro con su luz arriba y su filo de latón.
		local band = Instance.new("Frame")
		band.Name = "Band"
		band.BorderSizePixel = 0
		band.BackgroundColor3 = Color3.new(1, 1, 1)
		band.Position = UDim2.new(0, 10, 0, 10)
		band.Size = UDim2.new(1, -20, 0, (props.band or 120) - 10)
		band.Parent = f
		UI.corner(band, 16)
		UI.stroke(band, BRASS, 1.2, 0.45)
		local g = Instance.new("UIGradient")
		g.Rotation = 90
		g.Color = ColorSequence.new(Color3.fromRGB(84, 60, 42), Color3.fromRGB(18, 13, 10))
		g.Parent = band
		UI.shine(band, 4, 16)
		-- El foco: un halo cálido detrás del icono (los dibujos oscuros, como
		-- el de VIP, se perdían en la vitrina).
		local spotSize = math.floor((props.iconSize or 60) * 1.7)
		local spot = Instance.new("Frame")
		spot.Name = "Spot"
		spot.BorderSizePixel = 0
		spot.BackgroundColor3 = BRASS_L
		spot.BackgroundTransparency = 0.55
		spot.AnchorPoint = Vector2.new(0.5, 0.5)
		spot.Position = UDim2.new(0.5, 0, 0.5, 0)
		spot.Size = UDim2.new(0, spotSize, 0, spotSize)
		spot.Parent = band
		UI.corner(spot, spotSize)
		do
			local halo = Instance.new("UIGradient")
			halo.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0.25),
				NumberSequenceKeypoint.new(1, 1),
			})
			halo.Parent = spot
		end
		local icon = text(band, { text = props.icon or "", size = props.iconSize or 60, sizeU = UDim2.new(1, 0, 1, 0), color = BRASS_L })
		icon.Name = "Icon"
		text(f, { text = props.title or "", size = 22, color = INK, position = UDim2.new(0, 12, 0, (props.band or 120) + 8), sizeU = UDim2.new(1, -24, 0, 28) })
		local desc = text(f, {
			text = props.desc or "", size = 14, font = UI.font.bold, color = INK_SOFT, wrap = true, valign = "Top",
			position = UDim2.new(0, 14, 0, (props.band or 120) + 40), sizeU = UDim2.new(1, -28, 0, 52),
		})
		desc.Name = "Desc"
		return f, tint
	end

	-- El boton de una ficha (abajo, ancho).
	local function cardButton(f, label, tintName, onClick)
		-- latón para comprar o usar; nogal para lo que ya es tuyo
		local b = UI.tile(f, {
			name = "Buy", text = label, tint = tintName == "cloud" and "walnut" or "butter", layout = "row", textSize = 20,
			width = UDim2.new(1, -28, 0, 50), radius = 18, onClick = onClick,
		})
		b.AnchorPoint = Vector2.new(0.5, 1)
		b.Position = UDim2.new(0.5, 0, 1, -14)
		-- (15/11/2026) comprar en oro; lo que ya es tuyo, fantasma
		UISkin.skinTile(b, tintName == "cloud" and "fantasma" or "primario")
		return b
	end

	----------------------------------------------------------------
	-- Comprar

	local function promptPass(pass)
		if not pass or pass.id <= 0 then
			say("Pronto: aún no está a la venta.")
			return
		end
		pcall(function()
			MarketplaceService:PromptGamePassPurchase(player, pass.id)
		end)
	end
	local function promptProduct(product)
		if not product or product.id <= 0 then
			say("Pronto: aún no está a la venta.")
			return
		end
		pcall(function()
			MarketplaceService:PromptProductPurchase(player, product.id)
		end)
	end

	local function fetch()
		local ok, result = pcall(function()
			return remotes:WaitForChild("GetPremium"):InvokeServer()
		end)
		if ok and typeof(result) == "table" then
			self.data = result
			self.fetchedAt = os.clock()
		end
		return self.data
	end

	local function owned(passKey)
		local d = self.data
		return d and d.passes and d.passes[passKey] == true or Skins.isTester(player.UserId)
	end

	local function boostLeft(kind)
		local d = self.data
		if not d or not d.boosts then
			return 0
		end
		return math.max(0, (d.boosts[kind] or 0) - (os.clock() - (self.fetchedAt or os.clock())))
	end

	local render

	----------------------------------------------------------------
	-- Las pestanas

	local builders = {}

	-- Una ficha grande de pase (Destacado).
	local function passBanner(parent, pass, order)
		local f, tint = card(parent, {
			name = pass.key, tint = pass.tint, icon = pass.icon, iconSize = 70, title = pass.name, desc = pass.desc,
			order = order, sizeU = UDim2.new(0, 420, 0, 330), band = 150,
		})
		local mine = owned(pass.key)
		local price = text(f, {
			text = mine and "✓ Ya es tuyo" or (pass.id > 0 and string.format("R$ %d", pass.price) or "Pronto"),
			size = 15, font = UI.font.bold, color = BRASS_L, position = UDim2.new(0, 0, 0, 252), sizeU = UDim2.new(1, 0, 0, 18),
		})
		price.Name = "Price"
		cardButton(f, mine and "✓ Tuyo" or string.format("Comprar · R$ %d", pass.price), mine and "cloud" or pass.tint, function()
			if not mine then
				promptPass(pass)
			end
		end)
		return f
	end

	builders.destacado = function()
		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1
		row.Size = UDim2.new(1, 0, 0, 330)
		row.Parent = content
		UI.list(row, 18, true)
		passBanner(row, Premium.pass("pack"), 1)
		passBanner(row, Premium.pass("vip"), 2)

		-- Tu multiplicador y los potenciadores activos.
		local strip = Instance.new("Frame")
		strip.BackgroundColor3 = WALNUT
		strip.BackgroundTransparency = 0
		UI.stroke(strip, BRASS, 1.2, 0.4)
		-- (13/11/2026: con -4 el boton se salia del panel por la derecha)
		strip.Size = UDim2.new(1, -24, 0, 76)
		strip.Position = UDim2.new(0, 0, 0, 350)
		strip.Parent = content
		UI.corner(strip, 20)
		local d = self.data or {}
		local multi = d.multiplier or 1
		text(strip, {
			text = string.format("Tus notas ahora: x%s", (multi % 1 == 0) and tostring(math.floor(multi)) or string.format("%.1f", multi)),
			size = 26, align = "Left", position = UDim2.new(0, 22, 0, 6), sizeU = UDim2.new(0.5, 0, 0, 34),
		})
		local live = text(strip, {
			text = "", size = 15, font = UI.font.bold, color = INK_SOFT, align = "Left",
			position = UDim2.new(0, 22, 0, 42), sizeU = UDim2.new(0.6, 0, 0, 20),
		})
		table.insert(timers, function()
			local parts = {}
			if boostLeft("notas2") > 0 then
				table.insert(parts, "⚡ x2 " .. clock(boostLeft("notas2")))
			end
			if boostLeft("luck") > 0 then
				table.insert(parts, "🍀 suerte " .. clock(boostLeft("luck")))
			end
			live.Text = #parts > 0 and table.concat(parts, "   ·   ") or "Sin potenciadores activos"
		end)
		local go = UI.tile(strip, { name = "ToBoosts", icon = "⚡", text = "Potenciadores", tint = "butter", layout = "row", textSize = 18, iconSize = 20, width = UDim2.new(0, 220, 0, 52), radius = 18 })
		go.AnchorPoint = Vector2.new(1, 0.5)
		go.Position = UDim2.new(1, -20, 0.5, 0)
		go.MouseButton1Click:Connect(function()
			render("boosts")
		end)
	end

	local function grid(cell)
		local g = Instance.new("Frame")
		g.BackgroundTransparency = 1
		g.Size = UDim2.new(1, 0, 0, 0)
		g.AutomaticSize = Enum.AutomaticSize.Y
		g.Parent = content
		local layout = Instance.new("UIGridLayout")
		layout.CellSize = cell
		layout.CellPadding = UDim2.new(0, 18, 0, 18)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = g
		return g
	end

	builders.boosts = function()
		local g = grid(UDim2.new(0, 272, 0, 320))
		for i, product in ipairs(Premium.PRODUCTS) do
			if product.boost then
				local f = card(g, { name = product.key, tint = product.tint, icon = product.icon, title = product.name, desc = product.desc, order = i })
				local left = text(f, { text = "", size = 15, font = UI.font.bold, color = BRASS_L, position = UDim2.new(0, 0, 0, 216), sizeU = UDim2.new(1, 0, 0, 18) })
				table.insert(timers, function()
					local s = boostLeft(product.boost)
					left.Text = s > 0 and ("Activo · quedan " .. clock(s)) or "30 minutos"
				end)
				cardButton(f, product.id > 0 and string.format("R$ %d", product.price) or "Pronto", product.tint, function()
					promptProduct(product)
				end)
			end
		end
		text(content, {
			text = "Si compras otro con uno activo, el tiempo se suma.", size = 14, font = UI.font.bold, color = INK_SOFT,
			position = UDim2.new(0, 0, 0, 340), sizeU = UDim2.new(1, 0, 0, 20),
		})
	end

	builders.accesorios = function()
		local g = grid(UDim2.new(0, 272, 0, 320))
		local list = { "nebulosa", "cometa", "coronadiamante", "avatar", "pez" }
		for i, id in ipairs(list) do
			local skin = Skins.byId(id)
			if skin then
				local wallet = ctx.wallet()
				local mine = Skins.owns(wallet, skin, nil, player.UserId)
				local slot = Skins.SLOTS[Skins.kindOf(skin)]
				local wearing = wallet[slot.field] == id
				local tint = skin.fish and "sky" or (skin.pass == "pack" and "lilac" or "pink")
				local f = card(g, { name = id, tint = tint, icon = SKIN_ICON[id] or "✨", title = skin.name, desc = skin.desc, order = i })
				local label, onClick
				if wearing then
					label = "✓ Puesto"
				elseif mine then
					label = "Ponérmelo"
					onClick = function()
						ctx.equip(id)
						say("¡Puesto! " .. skin.name)
						render("accesorios")
					end
				elseif skin.fish then
					label = "🎣 Se pesca"
					onClick = function()
						say("Ve al muelle del lago y pesca: a veces sale.")
					end
				else
					local pass = Premium.pass(skin.pass or "avatar")
					label = pass and pass.id > 0 and string.format("R$ %d", pass.price) or "Pronto"
					onClick = function()
						promptPass(pass)
					end
				end
				cardButton(f, label, (wearing or mine) and "cloud" or tint, onClick)
			end
		end
	end

	-- Un titulo dibujado con su color o su degradado.
	local function titleLabel(parent, title, size, props)
		local l = text(parent, {
			text = title.text, size = size, color = title.gradient and Color3.new(1, 1, 1) or title.color,
			align = props.align, position = props.position, sizeU = props.sizeU,
		})
		local edge = Instance.new("UIStroke")
		edge.Color = Color3.fromRGB(30, 20, 14)
		edge.Thickness = 2
		edge.Transparency = 0.3
		edge.Parent = l
		if title.gradient then
			local keys = {}
			for i, c in ipairs(title.gradient) do
				table.insert(keys, ColorSequenceKeypoint.new((i - 1) / math.max(#title.gradient - 1, 1), c))
			end
			if #keys == 1 then
				table.insert(keys, ColorSequenceKeypoint.new(1, title.gradient[1]))
			end
			local g = Instance.new("UIGradient")
			g.Color = ColorSequence.new(keys)
			g.Parent = l
		end
		return l
	end

	builders.titulos = function()
		local d = self.data or {}
		local mine = d.titles or {}
		local equipped = player:GetAttribute("Title") or ""
		local list = Instance.new("Frame")
		list.BackgroundTransparency = 1
		list.Size = UDim2.new(1, 0, 0, 0)
		list.AutomaticSize = Enum.AutomaticSize.Y
		list.Parent = content
		UI.list(list, 10)
		for i, title in ipairs(Titles.LIST) do
			local isMine = mine[title.id] == true or Skins.isTester(player.UserId)
			local row = Instance.new("Frame")
			row.Name = title.id
			row.BackgroundColor3 = WALNUT
			row.BackgroundTransparency = isMine and 0 or 0.4
			row.Size = UDim2.new(1, -8, 0, 66)
			row.LayoutOrder = i
			row.Parent = list
			UI.corner(row, 18)
			if equipped == title.id then
				UI.stroke(row, BRASS_L, 2, 0)
			end
			titleLabel(row, title, 26, { align = "Left", position = UDim2.new(0, 20, 0, 6), sizeU = UDim2.new(0.6, 0, 0, 32) })
			text(row, {
				text = (isMine and "✓ Tuyo · " or "🔒 ") .. Titles.howText(title), size = 13, font = UI.font.bold, color = INK_SOFT, align = "Left",
				position = UDim2.new(0, 22, 0, 40), sizeU = UDim2.new(0.6, 0, 0, 18),
			})
			local label, tintName, onClick
			if equipped == title.id then
				label, tintName = "Quitar", "walnut"
				onClick = function()
					remotes:WaitForChild("EquipTitle"):FireServer("")
					say("Sin título")
					task.delay(0.4, function()
						render("titulos")
					end)
				end
			elseif isMine then
				label, tintName = "Llevar", "butter"
				onClick = function()
					remotes:WaitForChild("EquipTitle"):FireServer(title.id)
					say("Ahora llevas: " .. title.text)
					task.delay(0.4, function()
						render("titulos")
					end)
				end
			elseif title.how == "notas" then
				label, tintName = string.format("♪ %d", title.price), "butter"
				onClick = function()
					local ok, result = pcall(function()
						return remotes:WaitForChild("BuyTitle"):InvokeServer(title.id)
					end)
					if ok and typeof(result) == "table" and result.ok then
						if ctx.celebrate then
							ctx.celebrate({ icon = "🏷️", title = "¡TÍTULO NUEVO!", subtitle = title.text, tint = "pink" })
						end
						fetch()
						render("titulos")
					else
						say((ok and typeof(result) == "table" and result.error) or "No se pudo.")
					end
				end
			elseif title.how == "pass" then
				label, tintName = "Ver pase", "walnut"
				onClick = function()
					render("destacado")
				end
			end
			if label then
				local b = UI.tile(row, { name = "Act", text = label, tint = tintName, layout = "row", textSize = 17, width = UDim2.new(0, 150, 0, 48), radius = 16, shine = false, onClick = onClick })
				b.AnchorPoint = Vector2.new(1, 0.5)
				b.Position = UDim2.new(1, -12, 0.5, 0)
			end
		end
	end

	builders.notas = function()
		local g = grid(UDim2.new(0, 272, 0, 320))
		for i, product in ipairs(Premium.PRODUCTS) do
			if product.notas then
				local f = card(g, { name = product.key, tint = product.tint, icon = product.icon, title = product.name, desc = product.desc, order = i })
				cardButton(f, product.id > 0 and string.format("R$ %d", product.price) or "Pronto", product.tint, function()
					promptProduct(product)
				end)
			end
		end
	end

	function render(tabId)
		self.tab = tabId
		for id, tile in pairs(tabTiles) do
			local def
			for _, t in ipairs(TABS) do
				if t.id == id then
					def = t
				end
			end
			UI.retint(tile, id == tabId and "butter" or "walnut")
		end
		clear()
		content.CanvasPosition = Vector2.zero
		builders[tabId]()
		for _, f in ipairs(timers) do
			f()
		end
		-- Las fichas entran con un rebote, una tras otra.
		local i = 0
		for _, d in ipairs(content:GetDescendants()) do
			if d:IsA("Frame") and d.Name ~= "Band" and d.Parent and (d.Parent:FindFirstChildOfClass("UIGridLayout") or d.Parent:FindFirstChildOfClass("UIListLayout")) and d.Parent ~= content then
				i += 1
				local s = d:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
				s.Scale = 0.85
				s.Parent = d
				task.delay(0.03 * i, function()
					tween(s, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
				end)
			end
		end
	end

	for i, t in ipairs(TABS) do
		tabTiles[t.id] = UI.tile(rail, {
			name = t.id, icon = t.icon, text = t.text, tint = "walnut", layout = "row", order = i,
			width = UDim2.new(1, 0, 0, 62), radius = 20, textSize = 19, iconSize = 22, shine = false,
			onClick = function()
				render(t.id)
			end,
		})
		UISkin.railTab(tabTiles[t.id], TAB_ICON[t.id] or "estrella")
	end

	-- Los relojes de los potenciadores, una vez por segundo.
	task.spawn(function()
		while true do
			task.wait(1)
			if overlay.Visible then
				for _, f in ipairs(timers) do
					f()
				end
			end
		end
	end)

	-- Al terminar una compra: avisar, celebrar y volver a pintar.
	MarketplaceService.PromptProductPurchaseFinished:Connect(function(userId, productId, purchased)
		if userId ~= player.UserId or not purchased then
			return
		end
		local product = Premium.productById(productId)
		if not product then
			return
		end
		task.wait(1.2)
		fetch()
		if ctx.celebrate then
			ctx.celebrate({
				icon = product.icon, title = "¡GRACIAS!", tint = product.tint,
				subtitle = product.boost and (product.name .. " · 30 min") or product.name,
				notas = product.notas,
			})
		end
		if overlay.Visible then
			render(self.tab)
		end
	end)
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(who, passId, purchased)
		local pass = who == player and purchased and Premium.passById(passId)
		if not pass then
			return
		end
		task.wait(1.2)
		fetch()
		if ctx.celebrate then
			ctx.celebrate({ icon = pass.icon, title = "¡ES TUYO!", subtitle = pass.name, tint = pass.tint })
		end
		if overlay.Visible then
			render(self.tab)
		end
	end)

	----------------------------------------------------------------

	function self.open(tabId)
		overlay.Visible = true
		fit()
		refreshNotas()
		UI.whoosh()
		UI.pop(canvas, 0.92)
		fetch()
		render(tabId or "destacado")
	end

	function self.close()
		overlay.Visible = false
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
	UserInputService.InputBegan:Connect(function(input, processed)
		if overlay.Visible and not processed and (input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB) then
			self.close()
		end
	end)

	return self
end

return PremiumShop
