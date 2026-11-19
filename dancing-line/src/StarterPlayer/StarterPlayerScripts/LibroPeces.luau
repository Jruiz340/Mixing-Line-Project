--[[
	LibroPeces (18/11/2026): EL LIBRO DE PECES de la pesca nueva. Tablero de
	madera v5 con las 16 cosas que pueden picar: lo pescado con su nombre,
	rareza, cuántos llevas y tu RÉCORD de talla (el récord en latón: es un
	premio); lo que falta, en silueta y con "???". Datos reales del servidor
	(FishBook).

	LibroPeces.abrir(gui)  /  LibroPeces.cerrar()
]]

local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local KitV4 = Modules:WaitForChild("KitV4")
local I = require(KitV4:WaitForChild("IdsV5"))
local BT = require(KitV4:WaitForChild("BitmapText"))
local MJC = require(KitV4:WaitForChild("MinijuegosV4Config"))
local Minigames = require(Modules:WaitForChild("Minigames"))
local Pesca = require(Modules:WaitForChild("Pesca"))

local LibroPeces = {}

local NUNITO = "rbxasset://fonts/families/Nunito.json"
local CREMA, NEUTRO, NEUTRO2, LATON = Color3.fromHex("#EFE3C8"), Color3.fromHex("#CBBFA9"), Color3.fromHex("#8F8574"), Color3.fromHex("#D9B26A")
local COLOR_RAREZA = {
	["común"] = Color3.fromHex("#CBBFA9"),
	["poco común"] = Color3.fromHex("#9FD0A8"),
	["raro"] = Color3.fromHex("#8FC0E8"),
	["épico"] = Color3.fromHex("#C9A0E8"),
	["legendario"] = Color3.fromHex("#E8C46A"),
	["¿basura?"] = Color3.fromHex("#A89A86"),
}

local abierto = nil

local function texto(padre, s, x, y, w, h, tam, peso, col, alin, z)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Text = s
	t.FontFace = Font.new(NUNITO, peso or Enum.FontWeight.SemiBold)
	t.TextSize = tam
	t.TextColor3 = col or CREMA
	t.TextXAlignment = alin or Enum.TextXAlignment.Left
	t.AnchorPoint = Vector2.new(alin == Enum.TextXAlignment.Center and 0.5 or 0, 0.5)
	t.Position = UDim2.fromOffset(x, y)
	t.Size = UDim2.fromOffset(w, h)
	t.TextTruncate = Enum.TextTruncate.AtEnd
	t.ZIndex = z or 5
	t.Parent = padre
	return t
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

function LibroPeces.cerrar()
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

function LibroPeces.abrir(gui)
	if abierto then
		return
	end
	local raiz = Instance.new("Frame")
	raiz.Name = "LibroPeces"
	raiz.BackgroundTransparency = 1
	raiz.Size = UDim2.fromScale(1, 1)
	raiz.ZIndex = 60
	raiz.Parent = gui
	local velo = Instance.new("TextButton")
	velo.Name = "Velo"
	velo.Text = ""
	velo.AutoButtonColor = false
	velo.BackgroundColor3 = Color3.fromHex("#0E0D14")
	velo.BackgroundTransparency = 0.35
	velo.BorderSizePixel = 0
	velo.Size = UDim2.fromScale(1, 1)
	velo.ZIndex = 60
	velo.Parent = raiz
	local blur = Instance.new("BlurEffect")
	blur.Name = "LibroPecesBlur"
	blur.Size = 0
	blur.Parent = Lighting
	TweenService:Create(blur, TweenInfo.new(0.3), { Size = 14 }):Play()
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

	local tablero = img(m, I.p_tablero, 960, 540, 1700, 980, 62)
	tablero.ScaleType = Enum.ScaleType.Slice
	tablero.SliceCenter = Rect.new(46, 46, 978, 568)
	tablero.SliceScale = 1.6
	local titulo = BT.crear(m, "LIBRO DE PECES", { alto = 60, estilo = "crema", alin = "centro", pos = UDim2.fromOffset(960, 118) })
	titulo.ZIndex = 64
	local resumen = texto(m, "Mirando tu libro…", 960, 178, 1300, 38, 30, Enum.FontWeight.SemiBold, NEUTRO, Enum.TextXAlignment.Center, 64)
	local cerrar = Instance.new("ImageButton")
	cerrar.Name = "Cerrar"
	cerrar.BackgroundTransparency = 1
	cerrar.Image = I.p_disco_cerrar_normal or ""
	cerrar.AnchorPoint = Vector2.new(0.5, 0.5)
	cerrar.Position = UDim2.fromOffset(1730, 116)
	cerrar.Size = UDim2.fromOffset(96, 96)
	cerrar.ZIndex = 66
	cerrar.Parent = m
	cerrar.Activated:Connect(LibroPeces.cerrar)

	-- las fichas: de lo más común a lo más raro
	local lista = table.clone(Minigames.FISH)
	table.sort(lista, function(a, b)
		return a.weight > b.weight
	end)
	local fichas = {}
	local COLS, W, H = 4, 380, 168
	local x0, y0 = 960 - (COLS * W + (COLS - 1) * 18) / 2, 232
	for i, f in ipairs(lista) do
		local c, r = (i - 1) % COLS, (i - 1) // COLS
		local x, y = x0 + c * (W + 18), y0 + r * (H + 14)
		local fr = Instance.new("Frame")
		fr.Name = "Ficha_" .. f.id
		fr.BackgroundTransparency = 1
		fr.Position = UDim2.fromOffset(x, y)
		fr.Size = UDim2.fromOffset(W, H)
		fr.ZIndex = 63
		fr.Parent = m
		local placa = img(fr, MJC.Imagenes.placa_peq, W / 2, H / 2, W, H, 63)
		placa.ScaleType = Enum.ScaleType.Slice
		placa.SliceCenter = Rect.new(34, 34, 274, 114)
		placa.SliceScale = 0.6
		local arte = img(fr, MJC.Imagenes.arte_pez, 72, H / 2, 112, 72, 64)
		local nombre = texto(fr, "???", 138, 40, W - 150, 36, 30, Enum.FontWeight.ExtraBold, CREMA, nil, 65)
		local rareza = texto(fr, f.rarity or "", 138, 74, W - 150, 28, 23, Enum.FontWeight.Bold, COLOR_RAREZA[f.rarity or ""] or NEUTRO, nil, 65)
		local cuenta = texto(fr, "", 138, 104, W - 150, 28, 23, Enum.FontWeight.SemiBold, NEUTRO, nil, 65)
		local record = texto(fr, "", 138, 134, W - 150, 28, 23, Enum.FontWeight.Bold, LATON, nil, 65)
		local _ = rareza
		fichas[f.id] = { f = f, arte = arte, nombre = nombre, cuenta = cuenta, record = record }
	end

	local function pintar(libro)
		local especies, total = 0, 0
		for id, fi in fichas do
			local n = libro.caught[id] or 0
			total += n
			if n > 0 then
				especies += 1
				fi.nombre.Text = (fi.f.name or id):gsub("^¡", ""):gsub("!$", "")
				fi.arte.ImageColor3 = Color3.new(1, 1, 1)
				fi.arte.ImageTransparency = 0
				fi.cuenta.Text = n == 1 and "1 pescado" or (n .. " pescados")
				local best = libro.best[id]
				local t = Pesca.especie(id).talla
				fi.record.Text = best and string.format("Récord: %s cm", tostring(best)) or ""
				if best and best >= t[2] * 0.95 then
					fi.record.Text ..= " · ¡gigante!"
				end
			else
				fi.nombre.Text = "???"
				fi.arte.ImageColor3 = Color3.fromHex("#14100C")
				fi.arte.ImageTransparency = 0.25
				fi.cuenta.Text = "Sin pescar"
				fi.cuenta.TextColor3 = NEUTRO2
				fi.record.Text = ""
			end
		end
		local extra = ""
		if (libro.racha or 0) > 0 then
			extra ..= string.format(" · racha %d (+%d %%)", libro.racha, 10 * math.min(libro.racha, Pesca.RACHA_MAX))
		end
		if libro.noche then
			extra ..= " · de noche pican los nocturnos"
		end
		resumen.Text = string.format("%d de %d especies · %d capturas", especies, #lista, libro.count or total) .. extra
		-- el pez del día: paga el doble (en latón: es un premio)
		for id, fi in fichas do
			if fi.delDia then
				fi.delDia:Destroy()
				fi.delDia = nil
			end
			if libro.delDia == id then
				local sello = texto(fi.nombre.Parent, "PEZ DEL DÍA · x2", 366, 18, 240, 28, 22, Enum.FontWeight.ExtraBold, LATON, Enum.TextXAlignment.Right, 66)
				sello.AnchorPoint = Vector2.new(1, 0.5)
				fi.delDia = sello
			end
		end
	end
	pintar({ caught = {}, best = {}, count = 0 })
	task.spawn(function()
		local ok, libro = pcall(function()
			return Modules:WaitForChild("Remotes"):WaitForChild("FishBook"):InvokeServer()
		end)
		if ok and typeof(libro) == "table" and abierto and abierto.raiz == raiz then
			libro.caught = libro.caught or {}
			libro.best = libro.best or {}
			pintar(libro)
		end
	end)
	return raiz
end

return LibroPeces
