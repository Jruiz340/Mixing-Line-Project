--[[
	CubosInfo (18/11/2026): QUÉ SON LOS CUBOS. El dueño: "el jugador no sabe
	para qué sirve". Tablero de madera v5 con un cubo 3D de verdad girando
	(el fragmento de la Línea, con su línea roja), cuántos tienes, para qué
	sirven, cómo se ganan y cómo se usan, y el botón para comprar uno con
	notas (BuyCube). Las cifras salen de Economy (nada inventado).

	CubosInfo.abrir(gui)  /  CubosInfo.cerrar()
]]

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local KitV4 = Modules:WaitForChild("KitV4")
local I = require(KitV4:WaitForChild("IdsV5"))
local BT = require(KitV4:WaitForChild("BitmapText"))
local Economy = require(Modules:WaitForChild("Economy"))

local CubosInfo = {}
CubosInfo.ICONO = "rbxassetid://97915642689325"

local NUNITO = "rbxasset://fonts/families/Nunito.json"
local CREMA, NEUTRO, LATON, ROJO = Color3.fromHex("#EFE3C8"), Color3.fromHex("#CBBFA9"), Color3.fromHex("#D9B26A"), Color3.fromHex("#E8574A")
local abierto = nil

local function texto(padre, s, x, y, w, h, tam, peso, col, alin, z)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Text = s
	t.RichText = true
	t.FontFace = Font.new(NUNITO, peso or Enum.FontWeight.SemiBold)
	t.TextSize = tam
	t.TextColor3 = col or CREMA
	t.TextXAlignment = alin or Enum.TextXAlignment.Left
	t.TextYAlignment = Enum.TextYAlignment.Top
	t.TextWrapped = true
	t.Position = UDim2.fromOffset(x, y)
	t.Size = UDim2.fromOffset(w, h)
	t.ZIndex = z or 66
	t.Parent = padre
	return t
end

-- el cubo de verdad: madera clara con la línea roja que lo cruza
local function cubo3D(padre, x, y, tam)
	local vp = Instance.new("ViewportFrame")
	vp.BackgroundTransparency = 1
	vp.AnchorPoint = Vector2.new(0.5, 0.5)
	vp.Position = UDim2.fromOffset(x, y)
	vp.Size = UDim2.fromOffset(tam, tam)
	vp.LightDirection = Vector3.new(-1, -1.4, -0.6)
	vp.Ambient = Color3.fromRGB(150, 140, 130)
	vp.LightColor = Color3.fromRGB(255, 240, 220)
	vp.ZIndex = 65
	vp.Parent = padre
	local modelo = Instance.new("Model")
	local base = Instance.new("Part")
	base.Size = Vector3.new(2, 2, 2)
	base.Color = Color3.fromRGB(226, 208, 176)
	base.Material = Enum.Material.SmoothPlastic
	base.CFrame = CFrame.new()
	base.Parent = modelo
	-- la línea roja en zigzag por tres caras
	local function tramo(a, b)
		local p = Instance.new("Part")
		p.Color = ROJO
		p.Material = Enum.Material.Neon
		local len = (b - a).Magnitude
		p.Size = Vector3.new(0.18, 0.18, len + 0.18)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
		p.Parent = modelo
	end
	local z = 1.01
	tramo(Vector3.new(-0.8, -0.5, z), Vector3.new(-0.2, -0.5, z))
	tramo(Vector3.new(-0.2, -0.5, z), Vector3.new(-0.2, 0.3, z))
	tramo(Vector3.new(-0.2, 0.3, z), Vector3.new(0.5, 0.3, z))
	tramo(Vector3.new(0.5, 0.3, z), Vector3.new(0.5, 1.01, z))
	tramo(Vector3.new(0.5, 1.01, z), Vector3.new(0.5, 1.01, -0.4))
	tramo(Vector3.new(1.01, -0.2, 0.6), Vector3.new(1.01, -0.2, -0.8))
	-- aristas de latón
	for _, e in ipairs({
		{ Vector3.new(-1, 1, 1), Vector3.new(1, 1, 1) }, { Vector3.new(1, 1, 1), Vector3.new(1, 1, -1) },
		{ Vector3.new(1, 1, -1), Vector3.new(-1, 1, -1) }, { Vector3.new(-1, 1, -1), Vector3.new(-1, 1, 1) },
		{ Vector3.new(-1, -1, 1), Vector3.new(1, -1, 1) }, { Vector3.new(1, -1, 1), Vector3.new(1, -1, -1) },
		{ Vector3.new(-1, -1, 1), Vector3.new(-1, 1, 1) }, { Vector3.new(1, -1, 1), Vector3.new(1, 1, 1) },
		{ Vector3.new(1, -1, -1), Vector3.new(1, 1, -1) },
	}) do
		local p = Instance.new("Part")
		p.Color = Color3.fromRGB(196, 150, 70)
		p.Material = Enum.Material.Metal
		p.Size = Vector3.new(0.12, 0.12, (e[2] - e[1]).Magnitude + 0.12)
		p.CFrame = CFrame.lookAt((e[1] + e[2]) / 2, e[2])
		p.Parent = modelo
	end
	modelo.PrimaryPart = base
	modelo.Parent = vp
	local cam = Instance.new("Camera")
	cam.FieldOfView = 30
	cam.CFrame = CFrame.lookAt(Vector3.new(4.4, 3.4, 5.4), Vector3.zero)
	cam.Parent = vp
	vp.CurrentCamera = cam
	local t0 = os.clock()
	local con
	con = RunService.RenderStepped:Connect(function()
		if not vp.Parent then
			con:Disconnect()
			return
		end
		local t = os.clock() - t0
		modelo:PivotTo(CFrame.Angles(0, t * 0.8, 0) * CFrame.new(0, math.sin(t * 2) * 0.12, 0))
	end)
	return vp
end

function CubosInfo.cerrar()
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

function CubosInfo.abrir(gui)
	if abierto then
		return
	end
	local player = Players.LocalPlayer
	local raiz = Instance.new("Frame")
	raiz.Name = "CubosInfo"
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
	velo.Activated:Connect(CubosInfo.cerrar)
	local blur = Instance.new("BlurEffect")
	blur.Name = "CubosInfoBlur"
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
	tablero.Size = UDim2.fromOffset(1400, 880)
	tablero.ZIndex = 62
	tablero.Parent = m
	local titulo = BT.crear(m, "LOS CUBOS", { alto = 64, estilo = "crema", alin = "centro", pos = UDim2.fromOffset(960, 178) })
	titulo.ZIndex = 64
	local cerrar = Instance.new("ImageButton")
	cerrar.Name = "Cerrar"
	cerrar.BackgroundTransparency = 1
	cerrar.Image = I.p_disco_cerrar_normal or ""
	cerrar.AnchorPoint = Vector2.new(0.5, 0.5)
	cerrar.Position = UDim2.fromOffset(1590, 158)
	cerrar.Size = UDim2.fromOffset(96, 96)
	cerrar.ZIndex = 66
	cerrar.Parent = m
	cerrar.Activated:Connect(CubosInfo.cerrar)

	-- izquierda: el cubo y cuántos tienes
	cubo3D(m, 520, 470, 380)
	local cuenta = BT.crear(m, "0 / " .. Economy.CUBE_CAP, { alto = 64, estilo = "crema", alin = "centro", pos = UDim2.fromOffset(520, 720) })
	cuenta.ZIndex = 65
	texto(m, "cubos guardados", 320, 760, 400, 34, 26, Enum.FontWeight.Bold, NEUTRO, Enum.TextXAlignment.Center)
	local function pintarCuenta()
		BT.cambiar(cuenta, string.format("%d / %d", player:GetAttribute("Cubos") or 0, Economy.CUBE_CAP))
	end
	pintarCuenta()
	local con = player:GetAttributeChangedSignal("Cubos"):Connect(pintarCuenta)
	raiz.Destroying:Connect(function()
		con:Disconnect()
	end)

	-- derecha: qué son, cómo se ganan, cómo se usan
	local X, W = 800, 760
	local function bloque(y, titulo_, cuerpo)
		texto(m, titulo_, X, y, W, 40, 32, Enum.FontWeight.ExtraBold, LATON)
		return texto(m, cuerpo, X, y + 44, W, 110, 26, Enum.FontWeight.SemiBold, CREMA)
	end
	bloque(240, "¿Para qué sirven?", "Un cubo es <b>un intento</b> de un nivel de una Pista que todavía no has abierto. No la abre: lo que consigas (récord, diamantes, coronas) sí se guarda.")
	bloque(410, "¿Cómo se ganan?", string.format("<b>%d</b> la primera vez que haces un nivel <b>perfecto</b> (sin revivir) y <b>%d</b> al completar una Pista entera. Empiezas con %d.", Economy.CUBES_PERFECT, Economy.CUBES_PISTA, Economy.CUBE_START))
	bloque(580, "¿Cómo se usan?", "En el menú de Niveles, toca un nivel de una Pista cerrada y elige <b>«Probar con un cubo»</b>.")

	-- comprar uno con notas
	local aviso = texto(m, string.format("También con notas: ♪%d cada uno (como mucho %d guardados)", Economy.CUBE_PRICE, Economy.CUBE_CAP), X, 760, W, 34, 24, Enum.FontWeight.SemiBold, NEUTRO)
	local b = Instance.new("ImageButton")
	b.Name = "Comprar"
	b.BackgroundTransparency = 1
	b.Image = I.r_boton_secundario_normal or ""
	b.ScaleType = Enum.ScaleType.Slice
	b.SliceCenter = Rect.new(52, 52, 464, 114)
	b.SliceScale = 0.6
	b.AnchorPoint = Vector2.new(0, 0.5)
	b.Position = UDim2.fromOffset(X, 850)
	b.Size = UDim2.fromOffset(560, 104)
	b.ZIndex = 65
	b.Parent = m
	local bt = BT.crear(b, string.format("COMPRAR · %d NOTAS", Economy.CUBE_PRICE), { alto = 32, estilo = "crema", alin = "centro", pos = UDim2.fromOffset(280, 50), maxAncho = 480 })
	bt.ZIndex = 66
	local ocupado = false
	b.Activated:Connect(function()
		if ocupado then
			return
		end
		ocupado = true
		local ok, r = pcall(function()
			return Modules:WaitForChild("Remotes"):WaitForChild("BuyCube", 5):InvokeServer()
		end)
		ocupado = false
		if ok and typeof(r) == "table" and r.ok then
			aviso.Text = string.format("¡Cubo comprado! Tienes %d.", r.cubes or 0)
			aviso.TextColor3 = LATON
		else
			aviso.Text = (ok and typeof(r) == "table" and r.why) or "No se pudo comprar ahora."
			aviso.TextColor3 = ROJO
		end
	end)
	return raiz
end

return CubosInfo
