--[[
	SelectorCielos (18/11/2026): EL TABLERO DE LOS CIELOS de la palanca de la
	cúpula. El dueño: "que el jugador pueda elegir cuál poner, y no como ahora
	que solo es en orden". Tablero de madera v5 con los 9 cielos en fichas:
	la foto es el cielo DE VERDAD (una cara de su skybox; el de siempre, sus
	colores), su nombre y "Puesto ahora" en el que hay. Al tocar uno se pide
	al servidor (DomoElegir), que lo pone para todos.

	SelectorCielos.abrir(gui, { cielos, actual, alElegir(i) -> resultado })
]]

local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local KitV4 = Modules:WaitForChild("KitV4")
local I = require(KitV4:WaitForChild("IdsV5"))
local BT = require(KitV4:WaitForChild("BitmapText"))

local SelectorCielos = {}

local NUNITO = "rbxasset://fonts/families/Nunito.json"
local CREMA, NEUTRO, LATON = Color3.fromHex("#EFE3C8"), Color3.fromHex("#CBBFA9"), Color3.fromHex("#D9B26A")
local abierto = nil

local function texto(padre, s, x, y, w, h, tam, peso, col, z)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Text = s
	t.FontFace = Font.new(NUNITO, peso or Enum.FontWeight.SemiBold)
	t.TextSize = tam
	t.TextColor3 = col or CREMA
	t.AnchorPoint = Vector2.new(0.5, 0.5)
	t.Position = UDim2.fromOffset(x, y)
	t.Size = UDim2.fromOffset(w, h)
	t.TextWrapped = true
	t.ZIndex = z or 66
	t.Parent = padre
	return t
end

function SelectorCielos.cerrar()
	local a = abierto
	if not a then
		return
	end
	abierto = nil
	if a.blur then
		local b = a.blur
		TweenService:Create(b, TweenInfo.new(0.2), { Size = 0 }):Play()
		task.delay(0.22, function()
			b:Destroy()
		end)
	end
	a.raiz:Destroy()
end

function SelectorCielos.abierto()
	return abierto ~= nil
end

function SelectorCielos.abrir(gui, d)
	if abierto then
		return
	end
	local raiz = Instance.new("Frame")
	raiz.Name = "SelectorCielos"
	raiz.BackgroundTransparency = 1
	raiz.Size = UDim2.fromScale(1, 1)
	raiz.ZIndex = 60
	raiz.Parent = gui
	local velo = Instance.new("TextButton")
	velo.Name = "Velo"
	velo.Text = ""
	velo.AutoButtonColor = false
	velo.BackgroundColor3 = Color3.fromHex("#0E0D14")
	velo.BackgroundTransparency = 0.4
	velo.BorderSizePixel = 0
	velo.Size = UDim2.fromScale(1, 1)
	velo.ZIndex = 60
	velo.Parent = raiz
	velo.Activated:Connect(SelectorCielos.cerrar)
	local blur = Instance.new("BlurEffect")
	blur.Name = "SelectorCielosBlur"
	blur.Size = 0
	blur.Parent = Lighting
	TweenService:Create(blur, TweenInfo.new(0.3), { Size = 12 }):Play()
	abierto = { raiz = raiz, blur = blur }

	local m = Instance.new("Frame")
	m.Name = "Marco"
	m.BackgroundTransparency = 1
	m.AnchorPoint = Vector2.new(0.5, 0.5)
	m.Position = UDim2.fromScale(0.5, 0.5)
	m.Size = UDim2.fromOffset(1920, 1080)
	m.ZIndex = 61
	m.Parent = raiz
	local esc = Instance.new("UIScale")
	esc.Parent = m
	local function ajustar()
		local s = raiz.AbsoluteSize
		if s.X > 0 then
			esc.Scale = math.min(s.X / 1920, s.Y / 1080)
		end
	end
	raiz:GetPropertyChangedSignal("AbsoluteSize"):Connect(ajustar)
	ajustar()

	local tablero = Instance.new("ImageLabel")
	tablero.BackgroundTransparency = 1
	tablero.Image = I.p_tablero or ""
	tablero.ScaleType = Enum.ScaleType.Slice
	tablero.SliceCenter = Rect.new(46, 46, 978, 568)
	tablero.SliceScale = 1.6
	tablero.AnchorPoint = Vector2.new(0.5, 0.5)
	tablero.Position = UDim2.fromOffset(960, 540)
	tablero.Size = UDim2.fromOffset(1500, 960)
	tablero.ZIndex = 62
	tablero.Parent = m
	local titulo = BT.crear(m, "ELIGE EL CIELO", { alto = 60, estilo = "crema", alin = "centro", pos = UDim2.fromOffset(960, 120) })
	titulo.ZIndex = 64
	local aviso = texto(m, "Lo verán todos los de la plaza", 960, 176, 1100, 36, 28, Enum.FontWeight.SemiBold, NEUTRO, 64)
	local cerrar = Instance.new("ImageButton")
	cerrar.Name = "Cerrar"
	cerrar.BackgroundTransparency = 1
	cerrar.Image = I.p_disco_cerrar_normal or ""
	cerrar.AnchorPoint = Vector2.new(0.5, 0.5)
	cerrar.Position = UDim2.fromOffset(1640, 118)
	cerrar.Size = UDim2.fromOffset(96, 96)
	cerrar.ZIndex = 66
	cerrar.Parent = m
	cerrar.Activated:Connect(SelectorCielos.cerrar)

	local COLS, W, H, GAP = 3, 420, 230, 26
	local x0 = 960 - (COLS * W + (COLS - 1) * GAP) / 2
	local y0 = 222
	local ocupado = false
	for i, c in ipairs(d.cielos) do
		local col, fila = (i - 1) % COLS, (i - 1) // COLS
		local b = Instance.new("ImageButton")
		b.Name = "Cielo_" .. c.id
		b.AutoButtonColor = false
		b.BackgroundColor3 = c.pip or Color3.fromRGB(60, 50, 40)
		b.BorderSizePixel = 0
		b.Position = UDim2.fromOffset(x0 + col * (W + GAP), y0 + fila * (H + GAP))
		b.Size = UDim2.fromOffset(W, H)
		b.ZIndex = 63
		b.ScaleType = Enum.ScaleType.Crop
		-- la foto: una cara de su skybox (el cielo de verdad)
		if c.skybox and c.skybox.Ft and c.skybox.Ft ~= "" then
			b.Image = c.skybox.Ft
		else
			-- el de siempre: sus colores (malva arriba, naranja abajo)
			local g = Instance.new("UIGradient")
			g.Rotation = 90
			g.Color = ColorSequence.new(Color3.fromRGB(120, 104, 140), Color3.fromRGB(214, 128, 86))
			g.Parent = b
			b.BackgroundColor3 = Color3.new(1, 1, 1)
		end
		b.Parent = m
		local cc = Instance.new("UICorner")
		cc.CornerRadius = UDim.new(0, 18)
		cc.Parent = b
		local borde = Instance.new("UIStroke")
		borde.Thickness = i == d.actual and 6 or 3
		borde.Color = i == d.actual and LATON or Color3.fromHex("#4A3C30")
		borde.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		borde.Parent = b
		-- la placa del nombre, abajo
		local placa = Instance.new("Frame")
		placa.BackgroundColor3 = Color3.fromHex("#1E1610")
		placa.BackgroundTransparency = 0.15
		placa.BorderSizePixel = 0
		placa.AnchorPoint = Vector2.new(0, 1)
		placa.Position = UDim2.new(0, 0, 1, 0)
		placa.Size = UDim2.new(1, 0, 0, 62)
		placa.ZIndex = 64
		placa.Parent = b
		local pc = Instance.new("UICorner")
		pc.CornerRadius = UDim.new(0, 18)
		pc.Parent = placa
		local punto = Instance.new("Frame")
		punto.BackgroundColor3 = c.pip or CREMA
		punto.AnchorPoint = Vector2.new(0, 0.5)
		punto.Position = UDim2.new(0, 20, 0.5, 0)
		punto.Size = UDim2.fromOffset(18, 18)
		punto.ZIndex = 65
		punto.Parent = placa
		local pcc = Instance.new("UICorner")
		pcc.CornerRadius = UDim.new(1, 0)
		pcc.Parent = punto
		local nombre = texto(placa, c.nombre or c.id, W / 2 + 10, 31, W - 70, 40, 30, Enum.FontWeight.ExtraBold, CREMA, 65)
		local _ = nombre
		if i == d.actual then
			local ahora = texto(b, "PUESTO AHORA", W - 96, 26, 170, 30, 20, Enum.FontWeight.ExtraBold, LATON, 65)
			ahora.BackgroundTransparency = 0.25
			ahora.BackgroundColor3 = Color3.fromHex("#1E1610")
			local ac = Instance.new("UICorner")
			ac.CornerRadius = UDim.new(0, 10)
			ac.Parent = ahora
		end
		local e = Instance.new("UIScale")
		e.Parent = b
		b.MouseEnter:Connect(function()
			TweenService:Create(e, TweenInfo.new(0.12), { Scale = 1.04 }):Play()
		end)
		b.MouseLeave:Connect(function()
			TweenService:Create(e, TweenInfo.new(0.12), { Scale = 1 }):Play()
		end)
		b.Activated:Connect(function()
			if ocupado or i == d.actual then
				if i == d.actual then
					aviso.Text = "Ese cielo ya está puesto: elige otro"
				end
				return
			end
			ocupado = true
			aviso.Text = "Cambiando el cielo…"
			local r = d.alElegir and d.alElegir(i)
			if typeof(r) == "table" and r.ok then
				SelectorCielos.cerrar()
			else
				ocupado = false
				local motivo = typeof(r) == "table" and r.motivo or "no se pudo"
				if typeof(r) == "table" and r.espera then
					motivo = string.format("%s: espera %d s", motivo, math.ceil(r.espera))
				end
				aviso.Text = motivo:sub(1, 1):upper() .. motivo:sub(2)
			end
		end)
	end
	return raiz
end

return SelectorCielos
