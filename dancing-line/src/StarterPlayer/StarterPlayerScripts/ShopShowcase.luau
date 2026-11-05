--[[
	ShopShowcase — lo que se mueve en la tienda del lobby (03/11/2026)

	El edificio lo pone el servidor (Lobby, shopRoom) con sus SITIOS; esto,
	en la pantalla de cada jugador, les da vida:

	  - ShopFeatured: el DESTACADO DEL DÍA (Skins.featuredFigure, el mismo
	    de la portada de la tienda) girando en su plataforma; a ratos corre.
	  - ShopCase_1..8: un personaje 3D en cada vitrina (Skins.showcaseFigures:
	    Morita y la Pareja de Gala siempre, y seis que cambian cada día),
	    con su placa en el mueble (04/11/2026; antes un cartel flotante):
	    nombre, rareza y precio, o "Tuyo" / "✓ Puesto".
	    Acercarse deja "Ver en la tienda": abre la tienda con ese elegido.
	  - ShopRunway_1..6: la PASARELA: por el zigzag corren, de una en una,
	    las líneas, estelas y adornos de la tienda (LineLook, como al
	    jugar), con su nombre en el cartel y "Ver en la tienda".

	Para no pesar: solo se anima con el jugador cerca (NEAR) y, de las
	vitrinas, solo las más cercanas; lejos (jugando un nivel, que está a
	12700 studs) se deshace todo. Con StreamingEnabled los sitios llegan
	cuando el jugador se acerca: se buscan cada medio segundo.

	ShopShowcase.start({ openShop(id), owns(skin), wallet() })
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))
local Skins = require(Modules:WaitForChild("Skins"))
local Config = require(Modules:WaitForChild("Config"))
local LineLook = require(script.Parent:WaitForChild("LineLook"))

local LineSkins = nil
local function lineSkins()
	if not LineSkins then
		LineSkins = require(Modules:WaitForChild("LineSkins"))
	end
	return LineSkins
end

local ShopShowcase = {}

ShopShowcase.NEAR = 120 -- a menos de esto se anima
ShopShowcase.FAR = 420 -- a más de esto se deshace
-- 03/11/2026: la tienda es una cabaña; vitrinas de 5.2 y el destacado en
-- una vitrina redonda de 5.4 (antes ocupaba media tienda).
ShopShowcase.CASE_SCALE = 3.2
ShopShowcase.FEATURED_SCALE = 3.4
-- Las líneas de la pasarela, a media escala (antes pasaban gigantes
-- sobre la entrada).
ShopShowcase.RUNWAY_SCALE = 0.5
ShopShowcase.ANIMATED_CASES = 3 -- cuántas vitrinas se mueven a la vez (las más cercanas)
ShopShowcase.RUNWAY_SECONDS = 7
ShopShowcase.RUNWAY_SPEED = 14

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local function thousands(n)
	local s = tostring(math.floor(n or 0))
	local out = string.reverse(s):gsub("(%d%d%d)", "%1."):reverse()
	return (string.gsub(out, "^%.", ""))
end

--[[
	La PLACA de cada vitrina (04/11/2026, el dueño: "nada de letreros
	flotantes, que sea un letrero integrado a la vitrina"). La placa de
	nogal la pone el servidor en el mueble (ShopCaseTag_i,
	ShopFeaturedTag, ShopRunwayTag); aquí se escribe en su cara: una
	franja del color de la rareza, el nombre en crema y debajo la rareza y
	el precio (o lo que ya es tuyo). `header` es una línea pequeña encima
	(p. ej. "DESTACADO DEL DÍA").
]]
local CREAM = rgb(242, 234, 216)
local function plateGui(part, face, header)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "ShopTag"
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 60
	gui.MaxDistance = 70
	gui.LightInfluence = 0.3
	gui.Parent = part
	local bar = Instance.new("Frame")
	bar.Name = "Rarity"
	bar.BorderSizePixel = 0
	bar.Size = UDim2.new(1, 0, 0.08, 0)
	bar.Parent = gui
	local top = 0.1
	if header then
		local h = Instance.new("TextLabel")
		h.Name = "Header"
		h.BackgroundTransparency = 1
		h.Size = UDim2.new(0.9, 0, 0.2, 0)
		h.Position = UDim2.new(0.05, 0, 0.12, 0)
		h.Font = Enum.Font.GothamBold
		h.TextScaled = true
		h.TextColor3 = rgb(217, 164, 65)
		h.Text = header
		h.Parent = gui
		top = 0.33
	end
	local name = Instance.new("TextLabel")
	name.Name = "Name"
	name.BackgroundTransparency = 1
	name.Size = UDim2.new(0.9, 0, header and 0.32 or 0.44, 0)
	name.Position = UDim2.new(0.05, 0, top, 0)
	name.Font = Enum.Font.GothamBlack
	name.TextScaled = true
	name.TextColor3 = CREAM
	name.Parent = gui
	local line = Instance.new("TextLabel")
	line.Name = "Line"
	line.BackgroundTransparency = 1
	line.Size = UDim2.new(0.9, 0, header and 0.26 or 0.34, 0)
	line.Position = UDim2.new(0.05, 0, header and 0.68 or 0.6, 0)
	line.Font = Enum.Font.GothamBold
	line.TextScaled = true
	line.Parent = gui
	return { gui = gui, bar = bar, name = name, line = line }
end

-- Lo que es cada cosa de la pasarela (sin emojis).
local KIND_TEXT = { line = "Línea", trail = "Estela", head = "Adorno" }

local function prompt(part, objectText, onTrigger)
	local p = Instance.new("ProximityPrompt")
	p.ActionText = "Ver en la tienda"
	p.ObjectText = objectText
	p.HoldDuration = 0
	p.MaxActivationDistance = 11
	p.RequiresLineOfSight = false
	p.KeyboardKeyCode = Enum.KeyCode.E
	p.Parent = part
	p.Triggered:Connect(onTrigger)
	return p
end

function ShopShowcase.start(opts)
	opts = opts or {}
	local self = {}
	local player = Players.LocalPlayer
	local folder = Instance.new("Folder")
	folder.Name = "ShopShowcase"
	folder.Parent = workspace
	local center = Lobby.roomFrame(Lobby.room("tienda"))

	local built = false
	local attached: { Instance } = {} -- las placas escritas y sus avisos
	local featured: any = nil -- { inst, anchor, yaw, skin, tag }
	local cases: { any } = {} -- { inst, cf, skin, tag, at }
	local runway: any = nil -- { points, segments, look, index, started, tag, skin }

	local function stateText(skin)
		local wallet = opts.wallet and opts.wallet() or {}
		local slot = Skins.SLOTS[Skins.kindOf(skin)]
		if slot and wallet[slot.field] == skin.id then
			return "✓ Puesto", rgb(52, 176, 108)
		elseif opts.owns and opts.owns(skin) then
			return "Tuyo", rgb(64, 126, 210)
		elseif skin.robux then
			return string.format("R$ %d", skin.robux), rgb(220, 150, 20)
		elseif skin.unlock then
			return "De logro", rgb(186, 176, 200)
		end
		local notas = player:GetAttribute("Notas") or 0
		return "♪ " .. thousands(skin.price or 0), (skin.price or 0) <= notas and rgb(236, 180, 80) or rgb(214, 110, 100)
	end

	local function paintTag(tag, skin, kindText)
		local rarity = Skins.RARITY[Skins.rarity(skin)] or Skins.RARITY.gratis
		tag.bar.BackgroundColor3 = rarity.color
		tag.name.Text = (kindText and (kindText .. ": ") or "") .. skin.name
		local text, color = stateText(skin)
		tag.line.Text = rarity.label .. "  ·  " .. text
		tag.line.TextColor3 = color
	end

	local function clear()
		if featured then
			pcall(featured.inst.destroy, featured.inst)
		end
		for _, entry in ipairs(cases) do
			pcall(entry.inst.destroy, entry.inst)
		end
		if runway and runway.look then
			runway.look:destroy()
		end
		folder:ClearAllChildren()
		-- lo que se escribió en las placas del servidor
		for _, inst in ipairs(attached) do
			inst:Destroy()
		end
		table.clear(attached)
		featured, cases, runway = nil, {}, nil
		built = false
	end

	local function figureAt(anchor, skin, scale)
		local ok, inst = pcall(function()
			return lineSkins().create(skin.figure, { parent = folder, scale = scale, decor = false, estela = false })
		end)
		if not ok then
			warn("[ShopShowcase] " .. tostring(inst))
			return nil
		end
		local cf = anchor.CFrame * CFrame.new(0, scale / 2, 0)
		pcall(inst.update, inst, 1 / 60, cf, { speed = 0 })
		return inst, cf
	end

	-- La pasarela: el zigzag, las líneas que corren y su cartel.
	local RUNWAY_ITEMS = {}
	for _, s in ipairs(Skins.LIST) do
		local kind = Skins.kindOf(s)
		if Skins.visible(s) and not s.avatar and kind ~= "figure" and (s.price or s.unlock or s.robux) then
			table.insert(RUNWAY_ITEMS, s)
		end
	end

	local function runwayShow(index)
		local skin = RUNWAY_ITEMS[(index - 1) % #RUNWAY_ITEMS + 1]
		runway.index = index
		runway.skin = skin
		runway.started = os.clock()
		if runway.look then
			runway.look:destroy()
		end
		local kind = Skins.kindOf(skin)
		local line = kind == "line" and skin or Skins.byId("clasica")
		for i, seg in ipairs(runway.segments) do
			Skins.apply(seg, line, Lobby.theme, i)
			seg.Size = Vector3.new(0.1, 0.1, 0.1)
			seg.CFrame = CFrame.new(runway.points[1] - Vector3.new(0, 20, 0))
		end
		runway.look = LineLook.new(folder, {
			line = line,
			trail = kind == "trail" and skin or Skins.byId("sinestela"),
			head = kind == "head" and skin or Skins.byId("sincabeza"),
			theme = Lobby.theme, scale = Config.lineWidth / 2.8 * ShopShowcase.RUNWAY_SCALE, lineHeight = Config.lineHeight * ShopShowcase.RUNWAY_SCALE,
		})
		paintTag(runway.tag, skin, KIND_TEXT[kind])
	end

	local function stepRunway()
		if not runway then
			return
		end
		local elapsed = os.clock() - runway.started
		if elapsed > ShopShowcase.RUNWAY_SECONDS then
			runwayShow(runway.index + 1)
			elapsed = 0
		end
		local d = elapsed * ShopShowcase.RUNWAY_SPEED
		local w, h = Config.lineWidth * ShopShowcase.RUNWAY_SCALE, Config.lineHeight * ShopShowcase.RUNWAY_SCALE
		local acc = 0
		local pts = runway.points
		local headAt, headDir = pts[#pts], (pts[#pts] - pts[#pts - 1]).Unit
		for i, seg in ipairs(runway.segments) do
			local a, b = pts[i], pts[i + 1]
			local len = (b - a).Magnitude
			local along = math.clamp(d - acc, 0, len)
			local dir = (b - a).Unit
			local p = a + dir * along
			if along > 0 then
				seg.Size = Vector3.new(w, h, along + w)
				seg.CFrame = CFrame.lookAt((a + p) / 2 + Vector3.new(0, h / 2, 0), p + Vector3.new(0, h / 2, 0) + dir * 0.01)
			end
			acc += len
			if along > 0 and along < len then
				headAt, headDir = p + dir * (w / 2), dir
			end
		end
		if runway.look then
			runway.look:update(headAt + Vector3.new(0, h / 2, 0), headDir, false)
		end
	end

	local function build(room)
		built = true
		-- El destacado del día.
		local fAnchor = room:FindFirstChild("ShopFeatured")
		local fPlate = room:FindFirstChild("ShopFeaturedTag")
		local fSkin = Skins.featuredFigure()
		if fAnchor and fPlate and fSkin then
			local inst = figureAt(fAnchor, fSkin, ShopShowcase.FEATURED_SCALE)
			if inst then
				local tag = plateGui(fPlate, Enum.NormalId.Back, "DESTACADO DEL DÍA")
				table.insert(attached, tag.gui)
				paintTag(tag, fSkin)
				table.insert(attached, prompt(fPlate, fSkin.name, function()
					if opts.openShop then
						opts.openShop(fSkin.id)
					end
				end))
				featured = { inst = inst, anchor = fAnchor, skin = fSkin, yaw = 0, tag = tag }
			end
		end
		-- Las vitrinas, con su placa en el mueble.
		for i, skin in ipairs(Skins.showcaseFigures()) do
			local anchor = room:FindFirstChild("ShopCase_" .. i)
			local plate = room:FindFirstChild("ShopCaseTag_" .. i)
			if anchor and plate then
				local inst, cf = figureAt(anchor, skin, ShopShowcase.CASE_SCALE)
				if inst then
					local tag = plateGui(plate, Enum.NormalId.Front)
					table.insert(attached, tag.gui)
					paintTag(tag, skin)
					table.insert(attached, prompt(plate, skin.name, function()
						if opts.openShop then
							opts.openShop(skin.id)
						end
					end))
					table.insert(cases, { inst = inst, cf = cf, skin = skin, tag = tag, at = anchor.CFrame.Position })
				end
			end
		end
		-- La pasarela.
		local points = {}
		for i = 1, #Lobby.SHOP_RUNWAY do
			local a = room:FindFirstChild("ShopRunway_" .. i)
			if not a then
				points = nil
				break
			end
			points[i] = a.CFrame.Position
		end
		local runPlate = room:FindFirstChild("ShopRunwayTag")
		if points and runPlate and #RUNWAY_ITEMS > 0 then
			local segments = {}
			for i = 1, #points - 1 do
				local seg = Instance.new("Part")
				seg.Name = "RunwayLine"
				seg.Anchored = true
				seg.CanCollide = false
				seg.CanQuery = false
				seg.CanTouch = false
				seg.TopSurface = Enum.SurfaceType.Smooth
				seg.BottomSurface = Enum.SurfaceType.Smooth
				seg.Parent = folder
				segments[i] = seg
			end
			local tag = plateGui(runPlate, Enum.NormalId.Back, "AHORA EN LA PASARELA")
			tag.gui.MaxDistance = 90
			table.insert(attached, tag.gui)
			runway = { points = points, segments = segments, tag = tag, index = 0 }
			local p = prompt(runPlate, "Pasarela", function()
				if opts.openShop and runway and runway.skin then
					opts.openShop(runway.skin.id)
				end
			end)
			p.MaxActivationDistance = 16
			table.insert(attached, p)
			runwayShow(1 + (Skins.today() % #RUNWAY_ITEMS))
		end
	end

	local function refreshTags()
		if featured then
			paintTag(featured.tag, featured.skin)
		end
		for _, entry in ipairs(cases) do
			paintTag(entry.tag, entry.skin)
		end
		if runway and runway.skin then
			paintTag(runway.tag, runway.skin, KIND_TEXT[Skins.kindOf(runway.skin)])
		end
	end
	player:GetAttributeChangedSignal("Notas"):Connect(refreshTags)
	for _, slot in pairs(Skins.SLOTS) do
		player:GetAttributeChangedSignal(slot.attribute):Connect(refreshTags)
	end
	self.refresh = refreshTags

	-- Cada medio segundo: ¿cerca, lejos, ha llegado la sala?
	local near = false
	local lastCheck = 0
	local last = os.clock()
	self.connection = RunService.Heartbeat:Connect(function()
		local now = os.clock()
		local dt = math.min(now - last, 0.1)
		last = now
		local camera = workspace.CurrentCamera
		local eye = camera and camera.CFrame.Position or center
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local me = root and root.CFrame.Position or eye
		if now - lastCheck > 0.5 then
			lastCheck = now
			local dist = (eye - center).Magnitude
			near = dist < ShopShowcase.NEAR
			if dist > ShopShowcase.FAR then
				if built then
					clear()
				end
			elseif not built then
				local lobby = workspace:FindFirstChild("Lobby")
				local room = lobby and lobby:FindFirstChild("Room_tienda")
				if room and room:FindFirstChild("ShopFeatured") and room:FindFirstChild("ShopCase_1") then
					build(room)
				end
			end
		end
		if not built or not near then
			return
		end
		-- El destacado gira; cada 8 s corre un rato.
		if featured then
			featured.yaw += dt * 0.6
			local running = (now % 8) > 5.5
			local cf = CFrame.new(featured.anchor.CFrame.Position) * CFrame.Angles(0, featured.yaw, 0) * CFrame.new(0, ShopShowcase.FEATURED_SCALE / 2, 0)
			pcall(featured.inst.update, featured.inst, dt, cf, { speed = running and 8 * ShopShowcase.FEATURED_SCALE or 0 })
		end
		-- Las vitrinas: solo las más cercanas se mueven.
		table.sort(cases, function(a, b)
			return (a.at - me).Magnitude < (b.at - me).Magnitude
		end)
		for i, entry in ipairs(cases) do
			if i <= ShopShowcase.ANIMATED_CASES then
				pcall(entry.inst.update, entry.inst, dt, entry.cf, { speed = 0 })
			end
		end
		stepRunway()
	end)

	function self.destroy()
		if self.connection then
			self.connection:Disconnect()
		end
		clear()
		folder:Destroy()
	end

	return self
end

return ShopShowcase
