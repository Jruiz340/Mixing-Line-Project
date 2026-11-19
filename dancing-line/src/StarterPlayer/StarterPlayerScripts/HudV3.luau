--[[
	HudV3 (15/11/2026) — EL HUD DE LA PLAZA del paquete "ui-juego-v3" del
	dueño (maquetas 01_hud y 02_hud_creador): "necesito que añadas esto ya".

	Se construye tal cual con su Kit3 (DancingLine/UIv3: Kit3Juego +
	JuegoConfig, con las imágenes subidas) dentro del HUD de la plaza
	(lobbyUI.frame), y se queda con lo que ya funcionaba:
	  - la TARJETA: tu cara (de verdad) en el disco de madera, tu nombre en
	    el tablón y tu título en la cinta morada; las notas (con "+") y los
	    corazones, siempre al día;
	  - los SEIS botones-objeto (Tienda, Premium, Logros, Récords, Comunidad,
	    Perfil) hacen lo mismo que las pastillas de antes (se les llama por
	    su nombre: UI.actions guarda lo que hace cada pastilla);
	  - CREADOR abre su bandeja con Editor, Revisar, Mapear y Dueño (solo
	    los que tienes);
	  - JUGAR es el héroe (emblema, halo y rayos lentos; late cada 4 s).
	Lo de antes (tarjeta, rejilla de pastillas, JUGAR verde, el aviso de
	arriba) se esconde; el Cofre de las Ofertas se queda igual.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local Titles = require(Modules:WaitForChild("Titles"))
local V3 = Modules:WaitForChild("UIv3")

local HudV3 = {}

local function thousands(n)
	local s = tostring(math.floor(n or 0)):reverse():gsub("(%d%d%d)", "%1 "):reverse()
	return (s:gsub("^ ", ""))
end

function HudV3.start(lobbyUI, deps)
	local UI = deps.UI
	local K = require(V3:WaitForChild("Kit3Juego"))
	local C = require(V3:WaitForChild("JuegoConfig"))
	K.usar(C)
	local player = Players.LocalPlayer
	local root = lobbyUI.frame

	local function layer(name, anchor, pos)
		local f = Instance.new("Frame")
		f.Name = name
		f.BackgroundTransparency = 1
		f.Size = UDim2.fromOffset(C.DISENO.W, C.DISENO.H)
		f.AnchorPoint = anchor
		f.Position = pos
		f.ZIndex = 3
		local s = Instance.new("UIScale")
		s.Parent = f
		f.Parent = root
		return f, s
	end
	local left, sLeft = layer("HudV3Izquierda", Vector2.new(0, 0), UDim2.fromScale(0, 0))
	local center, sCenter = layer("HudV3Centro", Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0))
	local function fit()
		local cam = workspace.CurrentCamera
		if not cam then
			return
		end
		local v = cam.ViewportSize
		local k = math.min(v.Y / C.DISENO.H, v.X / 1440)
		-- (16/11/2026) el dueño: "más visibles, están pequeños". La columna
		-- de la izquierda, hasta un 30 % más grande, sin salirse por abajo
		-- (su contenido llega a y = 912 del diseño).
		-- y por debajo de los botones de Roblox (arriba a la izquierda)
		local inset = 0
		pcall(function()
			inset = game:GetService("GuiService"):GetGuiInset().Y
		end)
		sLeft.Scale = math.min(k * 1.3, (v.Y - inset) / 940)
		left.Position = UDim2.fromOffset(0, inset)
		sCenter.Scale = k
	end
	fit()
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
	end

	local mapLeft, animLeft = K.construir(left, C.HUD.Izquierda)
	local mapCenter, animCenter = K.construir(center, C.HUD.Centro)
	local tray = Instance.new("Frame")
	tray.Name = "Bandeja"
	tray.BackgroundTransparency = 1
	tray.Size = UDim2.fromScale(1, 1)
	tray.Visible = false
	tray.ZIndex = 50
	tray.Parent = left
	local mapTray, animTray = K.construir(tray, C.HUD.Bandeja)

	-- Lo de antes se esconde (sigue existiendo: sus funciones se usan aquí).
	for _, old in ipairs({ lobbyUI.card, lobbyUI.nav, lobbyUI.bottom, lobbyUI.hint, lobbyUI.creatorTools }) do
		if old then
			old.Visible = false
			old:GetPropertyChangedSignal("Visible"):Connect(function()
				if old.Visible then
					old.Visible = false
				end
			end)
		end
	end

	-- Lo que hacía cada pastilla de antes (por su nombre).
	local function oldTile(name)
		for _, holder in ipairs({ lobbyUI.nav, lobbyUI.creatorTools }) do
			local t = holder and holder:FindFirstChild(name, true)
			if t and t:IsA("GuiButton") then
				return t
			end
		end
		return nil
	end
	local function act(name)
		local t = oldTile(name)
		local fn = t and UI.actions and UI.actions[t]
		if fn then
			pcall(UI.click)
			fn()
		end
	end

	-- LA TARJETA
	local function setText(map, id, text)
		local o = map[id]
		if o and o:IsA("TextLabel") then
			o.Text = text
		end
	end
	setText(mapLeft, "Jugador_Nombre", player.DisplayName)
	local function refreshTitle()
		local t = Titles.byId(player:GetAttribute("Title") or "")
		local text = t and t.text or "Sin título"
		text = text:gsub("[^%w%sáéíóúñÁÉÍÓÚÑ]", ""):gsub("^%s+", ""):gsub("%s+$", "")
		setText(mapLeft, "Jugador_Titulo", string.upper(text))
	end
	refreshTitle()
	player:GetAttributeChangedSignal("Title"):Connect(refreshTitle)
	local function refreshWallet()
		setText(mapLeft, "Saldo", thousands(player:GetAttribute("Notas") or 0))
		setText(mapLeft, "Vidas", tostring(player:GetAttribute("Hearts") or 0))
	end
	refreshWallet()
	player:GetAttributeChangedSignal("Notas"):Connect(refreshWallet)
	player:GetAttributeChangedSignal("Hearts"):Connect(refreshWallet)
	--[[
		(18/11/2026, el dueño: "el jugador no sabe para qué sirven los cubos y
		deben estar también al lado de los corazones") LA PASTILLA DE LOS
		CUBOS: copia de la de los corazones, a su derecha, con el icono del
		cubo; al tocarla, CubosInfo explica qué son y deja comprar uno.
	]]
	pcall(function()
		local pildora, corazon
		for _, o in ipairs(left:GetDescendants()) do
			if o:IsA("ImageLabel") and o.Image == (C.Imagenes and C.Imagenes.hud_pildora) and o.Position.X.Offset > 300 and o.Position.X.Offset < 340 then
				pildora = o
			elseif o:IsA("ImageLabel") and o.Image == (C.Imagenes and C.Imagenes.ic_corazon) then
				corazon = o
			end
		end
		local vidas = mapLeft.Vidas
		if not (pildora and corazon and vidas) then
			return
		end
		local dx = pildora.Size.X.Offset + 12
		local p2 = pildora:Clone()
		p2.Name = "PildoraCubos"
		p2.Position = pildora.Position + UDim2.fromOffset(dx, 0)
		p2.Parent = pildora.Parent
		local i2 = corazon:Clone()
		i2.Name = "IconoCubos"
		i2.Image = "rbxassetid://97915642689325"
		i2.ImageColor3 = Color3.fromHex("#9FD3E0")
		i2.Position = corazon.Position + UDim2.fromOffset(dx, 0)
		i2.Parent = corazon.Parent
		local t2 = vidas:Clone()
		t2.Name = "Cubos"
		t2.Position = vidas.Position + UDim2.fromOffset(dx, 0)
		t2.Parent = vidas.Parent
		local function pintar()
			t2.Text = tostring(player:GetAttribute("Cubos") or 0)
		end
		pintar()
		player:GetAttributeChangedSignal("Cubos"):Connect(pintar)
		local boton = Instance.new("TextButton")
		boton.Name = "Boton_Cubos"
		boton.Text = ""
		boton.BackgroundTransparency = 1
		boton.Position = p2.Position
		boton.Size = p2.Size
		boton.AnchorPoint = p2.AnchorPoint
		boton.ZIndex = p2.ZIndex + 5
		boton.Parent = p2.Parent
		boton.Activated:Connect(function()
			pcall(UI.click)
			local pg = player:WaitForChild("PlayerGui")
			local capa = pg:FindFirstChild("PantallasV4")
			if capa then
				require(script.Parent:WaitForChild("CubosInfo")).abrir(capa)
			end
		end)
	end)
	-- tu cara de verdad en el disco
	local face = mapLeft.Jugador_Avatar
	if face and face:IsA("ImageLabel") then
		task.spawn(function()
			local ok, img = pcall(function()
				return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
			end)
			if ok and img then
				face.Image = img
				face.ScaleType = Enum.ScaleType.Crop
				face.Size = UDim2.fromOffset(96, 96)
				face.Position = UDim2.fromOffset(27, 27)
				local c = Instance.new("UICorner")
				c.CornerRadius = UDim.new(1, 0)
				c.Parent = face
			end
		end)
	end
	-- el aviso de arriba sigue al de siempre
	if lobbyUI.hint and mapCenter.Pista then
		local function sync()
			mapCenter.Pista.Text = lobbyUI.hint.Text
		end
		lobbyUI.hint:GetPropertyChangedSignal("Text"):Connect(sync)
		sync()
	end

	-- LOS BOTONES
	local MAP = {
		Boton_Tienda = "Shop", Boton_Premium = "Premium", Boton_Logros = "Achievements",
		["Boton_Récords"] = "records", Boton_Comunidad = "comunidad", Boton_Perfil = "perfil",
	}
	for id, name in pairs(MAP) do
		K.alPulsar(mapLeft[id], function()
			act(name)
		end)
	end
	K.alPulsar(mapLeft.MasNotas, function()
		if lobbyUI.openPremium then
			lobbyUI.openPremium("notas")
		end
	end)
	K.alPulsar(mapCenter.Boton_Jugar, function()
		if lobbyUI.play and UI.actions[lobbyUI.play] then
			pcall(UI.click)
			UI.actions[lobbyUI.play]()
		end
	end)
	K.latido(mapCenter.Boton_Jugar)

	-- CREADOR: su bandeja, solo con lo que tienes
	local TRAY = { Boton_Editor = "editor", Boton_Revisar = "Review", Boton_Mapear = "Mapear", ["Boton_Dueño"] = "Owner" }
	for id, name in pairs(TRAY) do
		local b = mapTray[id]
		if b then
			if oldTile(name) then
				K.alPulsar(b, function()
					tray.Visible = false
					act(name)
				end)
			else
				-- sin esa herramienta: fuera su disco, su icono y su nombre
				local r = b.AbsolutePosition
				local _ = r
				b.Visible = false
				for _, o in ipairs(tray:GetChildren()) do
					if o ~= b and o:IsA("GuiObject") and math.abs(o.Position.X.Offset - b.Position.X.Offset) < 40 and o.Position.Y.Offset > b.Position.Y.Offset - 10 then
						o.Visible = false
					end
				end
			end
		end
	end
	local arrow = mapLeft.Creador_Flecha
	if mapLeft.Boton_Creador then
		local any = false
		for _, name in pairs(TRAY) do
			if oldTile(name) then
				any = true
			end
		end
		if not any then
			mapLeft.Boton_Creador.Visible = false
		end
	end
	K.alPulsar(mapLeft.Boton_Creador, function()
		tray.Visible = not tray.Visible
		if arrow then
			K.tween(arrow, "soltar", { Rotation = tray.Visible and 180 or 0 })
		end
		if tray.Visible then
			K.entrada(animTray)
		end
	end)

	-- Al entrar en la plaza, lo de siempre entra con su animación.
	local function enter()
		K.entrada(animLeft)
		K.entrada(animCenter, 0.2)
	end
	root:GetPropertyChangedSignal("Visible"):Connect(function()
		if root.Visible then
			tray.Visible = false
			enter()
		end
	end)
	enter()
	-- (16/11/2026) Mientras haya una pantalla v4 con velo abierta (diario,
	-- celebraciones, minijuegos...), el HUD de la plaza se aparta: si no,
	-- el JUGAR grande asomaba por debajo.
	task.spawn(function()
		local layerV4 = player:WaitForChild("PlayerGui"):WaitForChild("PantallasV4", 30)
		if not layerV4 then
			return
		end
		local function check()
			-- (también mientras se juega un minijuego: su barra va arriba)
			local modal = layerV4:FindFirstChild("Velo") ~= nil
				or layerV4:FindFirstChild("MinijuegoHUD") ~= nil
				or layerV4:FindFirstChild("PausaV5") ~= nil
				or layerV4:FindFirstChild("CuentaV5") ~= nil
				or layerV4:FindFirstChild("RuletaV5") ~= nil
			left.Visible = not modal
			center.Visible = not modal
		end
		layerV4.ChildAdded:Connect(check)
		layerV4.ChildRemoved:Connect(check)
		check()
	end)
	return { left = left, center = center }
end

return HudV3
