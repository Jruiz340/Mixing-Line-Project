--[[
	PausaV5 (18/11/2026): la PAUSA, los AJUSTES y la CUENTA 3-2-1 del paquete
	"pausa y ajustes" de Grok (madera oscura, pergamino para lo elegido,
	"Mixing Rótulo" crema en títulos y números, Nunito en el texto y el rojo
	#E8574A SOLO para la línea). Imágenes en KitV4/IdsV5 (p_ y pi_).

	Solo hay ajustes que funcionan de verdad en este juego: música,
	calibración (y la prueba de ritmo de siempre), línea guía, modo oscuro,
	sombras, resplandor y FPS; idioma (español) y cuenta. Lo demás de la
	maqueta (efectos, vibración, indicadores TOCA…) no sale hasta que exista.

	P5.pausa(gui, d, cb)    d = { nivel, cancion, pct, coronas, diamantes, total }
	                        cb = { continuar, reiniciar, ajustes, salir }
	P5.ajustes(gui, deps)   deps = { get(clave), set(clave, valor), calibrar(), prologo(), alCerrar() }
	P5.cuenta(gui, segundos, alTerminar)
	P5.aplicarGraficos(settings)   sombras / resplandor / FPS (en este cliente)
	P5.cerrar()
]]

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local KitV4 = ReplicatedStorage:WaitForChild("DancingLine"):WaitForChild("KitV4")
local I = require(KitV4:WaitForChild("IdsV5"))
local BT = require(KitV4:WaitForChild("BitmapText"))

local P5 = {}

local NUNITO = "rbxasset://fonts/families/Nunito.json"
local function hex(h)
	return Color3.fromHex(h)
end
local CREMA_TXT, NEUTRO, NEUTRO2, ROJO, SEP = hex("#EFE3C8"), hex("#CBBFA9"), hex("#8F8574"), hex("#E8574A"), hex("#4A3C30")

local abiertos = {} -- { [nombre] = { gui = ScreenGui raíz, blur = BlurEffect } }

local function tween(o, t, props, estilo)
	local tw = TweenService:Create(o, TweenInfo.new(t, estilo or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

-- una capa a pantalla completa con su marco de diseño 1920x1080 escalado
local function capa(gui, nombre, veloAlfa)
	local raiz = Instance.new("Frame")
	raiz.Name = nombre
	raiz.BackgroundTransparency = 1
	raiz.Size = UDim2.fromScale(1, 1)
	raiz.ZIndex = 50
	raiz.Parent = gui
	local velo = Instance.new("Frame")
	velo.Name = "Velo"
	velo.BackgroundColor3 = hex("#0E0D14")
	velo.BackgroundTransparency = 1
	velo.BorderSizePixel = 0
	velo.Size = UDim2.fromScale(1, 1)
	velo.Active = true -- lo de detrás no se toca
	velo.Parent = raiz
	tween(velo, 0.35, { BackgroundTransparency = veloAlfa })
	local marco = Instance.new("Frame")
	marco.Name = "Marco"
	marco.BackgroundTransparency = 1
	marco.AnchorPoint = Vector2.new(0.5, 0.5)
	marco.Position = UDim2.fromScale(0.5, 0.5)
	marco.Size = UDim2.fromOffset(1920, 1080)
	marco.ZIndex = 2
	marco.Parent = raiz
	local esc = Instance.new("UIScale")
	esc.Parent = marco
	local function ajustar()
		local s = raiz.AbsoluteSize
		if s.X > 0 then
			esc.Scale = math.min(s.X / 1920, s.Y / 1080)
		end
	end
	raiz:GetPropertyChangedSignal("AbsoluteSize"):Connect(ajustar)
	ajustar()
	return raiz, marco
end

local function img(padre, key, x, y, w, h, z, slice, sliceEsc)
	local o = Instance.new("ImageLabel")
	o.BackgroundTransparency = 1
	o.Image = I[key] or ""
	o.AnchorPoint = Vector2.new(0.5, 0.5)
	o.Position = UDim2.fromOffset(x, y)
	o.Size = UDim2.fromOffset(w, h)
	o.ZIndex = z or 3
	if slice then
		o.ScaleType = Enum.ScaleType.Slice
		o.SliceCenter = slice
		o.SliceScale = sliceEsc or 1
	else
		o.ScaleType = Enum.ScaleType.Fit
	end
	o.Parent = padre
	return o
end

local function texto(padre, s, x, y, w, h, tam, peso, col, alin, z)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Text = s
	t.FontFace = Font.new(NUNITO, peso or Enum.FontWeight.SemiBold)
	t.TextSize = tam
	t.TextColor3 = col or CREMA_TXT
	t.TextXAlignment = alin or Enum.TextXAlignment.Center
	t.AnchorPoint = Vector2.new(alin == Enum.TextXAlignment.Left and 0 or 0.5, 0.5)
	t.Position = UDim2.fromOffset(x, y)
	t.Size = UDim2.fromOffset(w, h)
	t.TextTruncate = Enum.TextTruncate.AtEnd
	t.ZIndex = z or 4
	t.Parent = padre
	return t
end

local function rot(padre, s, x, y, alto, estilo, alin, maxAncho, z)
	local f = BT.crear(padre, s, { alto = alto, estilo = estilo or "crema", alin = alin or "centro", pos = UDim2.fromOffset(x, y), maxAncho = maxAncho })
	f.ZIndex = z or 4
	return f
end

-- un botón de imagen con sus estados (normal / presionado / desactivado)
local function boton(padre, base, x, y, w, h, fn, z)
	local b = Instance.new("ImageButton")
	b.Name = base
	b.BackgroundTransparency = 1
	b.AutoButtonColor = false
	b.Image = I[base .. "_normal"] or I[base] or ""
	b.ScaleType = Enum.ScaleType.Fit
	b.AnchorPoint = Vector2.new(0.5, 0.5)
	b.Position = UDim2.fromOffset(x, y)
	b.Size = UDim2.fromOffset(w, h)
	b.ZIndex = z or 4
	b.Parent = padre
	local esc = Instance.new("UIScale")
	esc.Parent = b
	b.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			b.Image = I[base .. "_presionado"] or b.Image
			esc.Scale = 0.96
		end
	end)
	b.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			b.Image = I[base .. "_normal"] or b.Image
			esc.Scale = 1
		end
	end)
	if fn then
		b.Activated:Connect(fn)
	end
	return b
end

local function blurOn(nombre)
	local b = Instance.new("BlurEffect")
	b.Name = "PausaV5Blur_" .. nombre
	b.Size = 0
	b.Parent = Lighting
	tween(b, 0.35, { Size = 18 })
	return b
end

local function cerrarUno(nombre)
	local a = abiertos[nombre]
	if not a then
		return
	end
	abiertos[nombre] = nil
	if a.blur then
		local b = a.blur
		tween(b, 0.2, { Size = 0 })
		task.delay(0.22, function()
			b:Destroy()
		end)
	end
	if a.raiz then
		a.raiz:Destroy()
	end
	if a.con then
		a.con:Disconnect()
	end
end

function P5.cerrar()
	for n in pairs(abiertos) do
		cerrarUno(n)
	end
end

function P5.abierto(nombre)
	return abiertos[nombre] ~= nil
end

----------------------------------------------------------------------
-- PAUSA

function P5.pausa(gui, d, cb)
	cerrarUno("pausa")
	-- (el velo, algo más oscuro que la maqueta: nuestros niveles son claros)
	local raiz, m = capa(gui, "PausaV5", 0.24)
	abiertos.pausa = { raiz = raiz, blur = blurOn("pausa") }
	img(m, "pi_ic_pausa", 880, 152, 34, 34)
	rot(m, "PAUSA", 980, 152, 34, "crema", "centro")
	rot(m, d.nivel or "", 960, 232, 80, "crema", "centro", 1500)
	if d.cancion and d.cancion ~= "" then
		texto(m, d.cancion, 960, 292, 1200, 34, 26, Enum.FontWeight.SemiBold, NEUTRO)
	end
	local pct = math.clamp(math.floor(d.pct or 0), 0, 100)
	rot(m, string.format("%d %%", pct), 960, 392, 96, "crema", "centro")
	-- la pista del nivel: el surco, la línea roja recorrida y su cabeza
	local surco = Instance.new("Frame")
	surco.BackgroundColor3 = hex("#0C0907")
	surco.BorderSizePixel = 0
	surco.AnchorPoint = Vector2.new(0.5, 0.5)
	surco.Position = UDim2.fromOffset(960, 498)
	surco.Size = UDim2.fromOffset(900, 10)
	surco.ZIndex = 3
	surco.Parent = m
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(1, 0)
	c.Parent = surco
	local linea = Instance.new("Frame")
	linea.BackgroundColor3 = ROJO
	linea.BorderSizePixel = 0
	linea.AnchorPoint = Vector2.new(0, 0.5)
	linea.Position = UDim2.new(0, 0, 0.5, 0)
	linea.Size = UDim2.new(pct / 100, 0, 0, 6)
	linea.ZIndex = 4
	linea.Parent = surco
	img(m, "p_cabeza_linea", 510 + 900 * pct / 100, 498, 30, 30, 5)
	-- las coronas ya recogidas, sobre la pista donde se cogieron
	for _, f in ipairs(d.marcas or {}) do
		local x = 510 + 900 * math.clamp(f, 0, 1)
		img(m, "pi_ic_corona", x, 452, 38, 38, 5)
		local palo = Instance.new("Frame")
		palo.BackgroundColor3 = NEUTRO
		palo.BorderSizePixel = 0
		palo.AnchorPoint = Vector2.new(0.5, 0)
		palo.Position = UDim2.fromOffset(x, 474)
		palo.Size = UDim2.fromOffset(2, 12)
		palo.ZIndex = 4
		palo.Parent = m
	end
	-- lo recogido
	local hayGemas = (d.total or 0) > 0
	local cx = hayGemas and 855 or 960
	img(m, "pi_ic_corona", cx - 62, 580, 40, 40)
	rot(m, string.format("%d/3", d.coronas or 0), cx + 6, 580, 40, "crema", "centro")
	if hayGemas then
		local sep = Instance.new("Frame")
		sep.BackgroundColor3 = SEP
		sep.BorderSizePixel = 0
		sep.AnchorPoint = Vector2.new(0.5, 0.5)
		sep.Position = UDim2.fromOffset(960, 580)
		sep.Size = UDim2.fromOffset(2, 44)
		sep.Parent = m
		img(m, "pi_ic_gema", 1022, 580, 40, 40)
		rot(m, string.format("%d/%d", d.diamantes or 0, d.total or 0), 1100, 580, 40, "crema", "centro")
	end
	-- el único botón claro y los discos de madera
	boton(m, "p_boton_continuar", 960, 718, 596, 186, function()
		if cb.continuar then
			cb.continuar()
		end
	end)
	local discos = {
		{ "p_disco_reiniciar", 660, "Reiniciar", cb.reiniciar },
		{ "p_disco_ajustes", 960, "Ajustes", cb.ajustes },
		{ "p_disco_casa", 1260, "Salir al menú", cb.salir },
	}
	for _, dd in ipairs(discos) do
		boton(m, dd[1], dd[2], 878, 140, 140, function()
			if dd[4] then
				dd[4]()
			end
		end)
		texto(m, dd[3], dd[2], 968, 300, 34, 26, Enum.FontWeight.Bold, NEUTRO)
	end
	-- entrada escalonada
	local i = 0
	for _, o in ipairs(m:GetChildren()) do
		if o:IsA("GuiObject") then
			i += 1
			local p = o.Position
			o.Position = p + UDim2.fromOffset(0, 24)
			task.delay(math.min(i, 8) * 0.04, function()
				if o.Parent then
					tween(o, 0.35, { Position = p })
				end
			end)
		end
	end
	return raiz
end

function P5.cerrarPausa()
	cerrarUno("pausa")
end

----------------------------------------------------------------------
-- CUENTA 3-2-1 (al reanudar)

function P5.cuenta(gui, segundos, alTerminar)
	cerrarUno("cuenta")
	local raiz, m = capa(gui, "CuentaV5", 0.6)
	local blur = blurOn("cuenta")
	abiertos.cuenta = { raiz = raiz, blur = blur }
	local paso = math.clamp(segundos or 0.5, 0.3, 1)
	img(m, "p_cuenta_aro", 960, 540, 360, 360, 3)
	local arco = img(m, "p_cuenta_arco_000", 960, 540, 360, 360, 4)
	local num = img(m, "p_cuenta_3", 960, 540, 171, 214, 5)
	local esc = Instance.new("UIScale")
	esc.Parent = num
	local t0 = os.clock()
	local ultimo = 0
	local ARCOS = { "p_cuenta_arco_000", "p_cuenta_arco_025", "p_cuenta_arco_050", "p_cuenta_arco_075", "p_cuenta_arco_100" }
	local TAM = { [3] = { 171, 214 }, [2] = { 173, 212 }, [1] = { 147, 208 } }
	local con
	con = RunService.RenderStepped:Connect(function()
		local t = os.clock() - t0
		local n = 3 - math.floor(t / paso)
		if n < 1 then
			con:Disconnect()
			cerrarUno("cuenta")
			if alTerminar then
				alTerminar()
			end
			return
		end
		if n ~= ultimo then
			ultimo = n
			num.Image = I["p_cuenta_" .. n] or num.Image
			num.Size = UDim2.fromOffset(TAM[n][1], TAM[n][2])
			esc.Scale = 1.25
			tween(esc, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
		end
		-- el arco rojo da la vuelta en toda la cuenta
		local f = math.clamp(t / (paso * 3), 0, 1)
		arco.Image = I[ARCOS[math.clamp(math.floor(f * 4 + 0.5) + 1, 1, 5)]] or arco.Image
		blur.Size = 18 * (1 - f)
	end)
	abiertos.cuenta.con = con
end

----------------------------------------------------------------------
-- GRÁFICOS (en este cliente)

local fpsLabel = nil
local graf = { shadows = "soft", bloom = true }
local vigilando = false
-- los temas (Theme.apply) vuelven a encender las sombras al cambiar de
-- escena: lo que eligió el jugador se vuelve a poner encima
-- (21/11/2026) la CALIDAD gráfica (CalidadGrafica): en "baja", sin sombras
local CG = nil
local function sinSombras()
	return graf.shadows == "off" or (CG ~= nil and CG.sinSombras())
end
local function reafirmar()
	if sinSombras() and Lighting.GlobalShadows then
		Lighting.GlobalShadows = false
	elseif not sinSombras() and not Lighting.GlobalShadows then
		Lighting.GlobalShadows = true
	end
	if graf.shadows == "sharp" and math.abs(Lighting.ShadowSoftness - 0.05) > 0.001 then
		Lighting.ShadowSoftness = 0.05
	end
	for _, e in ipairs(Lighting:GetChildren()) do
		if e:IsA("BloomEffect") and e.Enabled ~= (graf.bloom ~= false) then
			e.Enabled = graf.bloom ~= false
		end
	end
end
function P5.aplicarGraficos(s)
	s = s or {}
	graf.shadows = (s.shadows == "off" or s.shadows == "sharp") and s.shadows or "soft"
	graf.bloom = s.bloom ~= false
	if graf.shadows == "soft" then
		Lighting.ShadowSoftness = 0.35
	end
	pcall(function()
		CG = CG or require(script.Parent.Parent:WaitForChild("CalidadGrafica"))
		CG.aplicar(s.calidad)
	end)
	pcall(reafirmar)
	if not vigilando then
		vigilando = true
		Lighting:GetPropertyChangedSignal("GlobalShadows"):Connect(reafirmar)
		Lighting:GetPropertyChangedSignal("ShadowSoftness"):Connect(reafirmar)
		Lighting.ChildAdded:Connect(function()
			task.defer(reafirmar)
		end)
	end
	local quiere = s.fps == true
	if quiere and not fpsLabel then
		local pg = Players.LocalPlayer:WaitForChild("PlayerGui")
		local g = Instance.new("ScreenGui")
		g.Name = "FPSV5"
		g.ResetOnSpawn = false
		g.DisplayOrder = 200
		g.IgnoreGuiInset = true
		g.Parent = pg
		local l = Instance.new("TextLabel")
		l.BackgroundColor3 = hex("#0E0D14")
		l.BackgroundTransparency = 0.4
		l.TextColor3 = NEUTRO
		l.FontFace = Font.new(NUNITO, Enum.FontWeight.Bold)
		l.TextSize = 14
		l.AnchorPoint = Vector2.new(1, 1)
		l.Position = UDim2.new(1, -8, 1, -8)
		l.Size = UDim2.fromOffset(70, 22)
		l.Parent = g
		local acc, n = 0, 0
		local con = RunService.RenderStepped:Connect(function(dt)
			acc += dt
			n += 1
			if acc >= 0.5 then
				l.Text = string.format("%d FPS", math.floor(n / acc + 0.5))
				acc, n = 0, 0
			end
		end)
		fpsLabel = { gui = g, con = con }
	elseif not quiere and fpsLabel then
		fpsLabel.con:Disconnect()
		fpsLabel.gui:Destroy()
		fpsLabel = nil
	end
end

----------------------------------------------------------------------
-- AJUSTES

local PESTANAS = {
	{ id = "audio", nombre = "AUDIO", icono = "altavoz" },
	{ id = "juego", nombre = "JUEGO", icono = "metronomo" },
	{ id = "graficos", nombre = "GRÁFICOS", icono = "calidad" },
	{ id = "idioma", nombre = "IDIOMA", icono = "globo" },
	{ id = "cuenta", nombre = "CUENTA", icono = "persona" },
}

function P5.ajustes(gui, deps)
	cerrarUno("ajustes")
	local raiz, m = capa(gui, "AjustesV5", 0.55)
	abiertos.ajustes = { raiz = raiz, blur = blurOn("ajustes") }
	local function cerrar()
		cerrarUno("ajustes")
		if deps.alCerrar then
			deps.alCerrar()
		end
	end
	-- el tablero (subido a 1024 de ancho: sus esquinas, a escala)
	img(m, "p_tablero", 960, 540, 1600, 940, 2, Rect.new(46, 46, 978, 568), 1.6)
	boton(m, "p_disco_atras", 240, 142, 96, 96, cerrar, 5)
	boton(m, "p_disco_cerrar", 1680, 142, 96, 96, cerrar, 5)
	rot(m, "AJUSTES", 960, 148, 60, "crema", "centro")
	local function raya(x, y, w, h)
		local f = Instance.new("Frame")
		f.BackgroundColor3 = SEP
		f.BorderSizePixel = 0
		f.Position = UDim2.fromOffset(x, y)
		f.Size = UDim2.fromOffset(w, h)
		f.ZIndex = 3
		f.Parent = m
		return f
	end
	raya(200, 218, 1520, 2)
	raya(570, 262, 2, 700)

	local contenido = Instance.new("Frame")
	contenido.Name = "Contenido"
	contenido.BackgroundTransparency = 1
	contenido.Size = UDim2.fromScale(1, 1)
	contenido.ZIndex = 3
	contenido.Parent = m

	local marcador = img(m, "p_pestana_activa", 365, 312, 330, 84, 3, Rect.new(40, 49, 296, 51), 1)
	local tabs = {}
	local actual = nil

	-- piezas de una fila
	local function fila(n, icono, titulo, sub)
		local y = 380 + (n - 1) * 112
		img(contenido, "pi_ic_" .. icono, 662, y, 40, 40, 4)
		if sub then
			texto(contenido, titulo, 710, y - 16, 560, 36, 30, Enum.FontWeight.ExtraBold, CREMA_TXT, Enum.TextXAlignment.Left)
			texto(contenido, sub, 710, y + 20, 560, 28, 22, Enum.FontWeight.SemiBold, NEUTRO, Enum.TextXAlignment.Left)
		else
			texto(contenido, titulo, 710, y, 560, 36, 30, Enum.FontWeight.ExtraBold, CREMA_TXT, Enum.TextXAlignment.Left)
		end
		if n > 1 then
			local r = Instance.new("Frame")
			r.BackgroundColor3 = SEP
			r.BorderSizePixel = 0
			r.Position = UDim2.fromOffset(640, y - 57)
			r.Size = UDim2.fromOffset(1040, 2)
			r.ZIndex = 3
			r.Parent = contenido
		end
		return y
	end

	local function interruptor(y, clave)
		local on = deps.get(clave) == true
		local b = Instance.new("ImageButton")
		b.BackgroundTransparency = 1
		b.AutoButtonColor = false
		b.Image = I[on and "p_interruptor_si" or "p_interruptor_no"] or ""
		b.ScaleType = Enum.ScaleType.Fit
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.Position = UDim2.fromOffset(1610, y)
		b.Size = UDim2.fromOffset(132, 72)
		b.ZIndex = 4
		b.Parent = contenido
		b.Activated:Connect(function()
			on = not on
			deps.set(clave, on)
			b.Image = I[on and "p_interruptor_si" or "p_interruptor_no"] or ""
		end)
	end

	local function deslizador(y, clave)
		local v = math.clamp(tonumber(deps.get(clave)) or 0, 0, 1)
		local W, X0 = 380, 1155
		local pista = img(contenido, "p_deslizador_pista", X0 + W / 2, y, W, 34, 4, Rect.new(19, 16, 513, 18), 1)
		local clip = Instance.new("Frame")
		clip.BackgroundTransparency = 1
		clip.ClipsDescendants = true
		clip.AnchorPoint = Vector2.new(0, 0.5)
		clip.Position = UDim2.fromOffset(X0, y)
		clip.ZIndex = 5
		clip.Parent = contenido
		local rel = img(clip, "p_deslizador_relleno", W / 2, 17, W, 34, 5, Rect.new(19, 16, 513, 18), 1)
		local _ = rel
		local perilla = img(contenido, "p_deslizador_perilla_normal", X0, y, 64, 64, 6)
		local valor = rot(contenido, "", 1610, y, 34, "crema", "centro")
		local function pintar()
			clip.Size = UDim2.fromOffset(W * v, 34)
			perilla.Position = UDim2.fromOffset(X0 + W * v, y)
			BT.cambiar(valor, string.format("%d %%", math.floor(v * 100 + 0.5)))
		end
		pintar()
		local arrastrando = false
		local function desde(px)
			local abs = pista.AbsolutePosition.X
			local w = pista.AbsoluteSize.X
			if w > 0 then
				v = math.clamp(math.floor(((px - abs) / w) * 20 + 0.5) / 20, 0, 1)
				pintar()
				deps.set(clave, v)
			end
		end
		local zona = Instance.new("TextButton")
		zona.BackgroundTransparency = 1
		zona.Text = ""
		zona.AnchorPoint = Vector2.new(0, 0.5)
		zona.Position = UDim2.fromOffset(X0 - 30, y)
		zona.Size = UDim2.fromOffset(W + 60, 70)
		zona.ZIndex = 7
		zona.Parent = contenido
		zona.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				arrastrando = true
				perilla.Image = I.p_deslizador_perilla_presionado or perilla.Image
				desde(i.Position.X)
			end
		end)
		local c1 = UserInputService.InputChanged:Connect(function(i)
			if arrastrando and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
				desde(i.Position.X)
			end
		end)
		local c2 = UserInputService.InputEnded:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				arrastrando = false
				perilla.Image = I.p_deslizador_perilla_normal or perilla.Image
			end
		end)
		zona.Destroying:Connect(function()
			c1:Disconnect()
			c2:Disconnect()
		end)
	end

	local function selector(y, clave, opciones)
		local actualV = deps.get(clave) or opciones[1][1]
		local W = 140 * #opciones + 8
		local x0 = 1680 - W
		img(contenido, "p_selector_fondo", x0 + W / 2, y, W, 76, 4, Rect.new(38, 37, 530, 39), 1)
		local activo = img(contenido, "p_selector_activo_normal", 0, y, 142, 68, 5, Rect.new(33, 33, 109, 35), 1)
		local etiquetas = {}
		local function pintar(animar)
			for i, op in ipairs(opciones) do
				local cx = x0 + 4 + 140 * (i - 1) + 70
				if op[1] == actualV then
					if animar then
						tween(activo, 0.22, { Position = UDim2.fromOffset(cx, y) })
					else
						activo.Position = UDim2.fromOffset(cx, y)
					end
				end
				local e = etiquetas[i]
				if e then
					e:Destroy()
				end
				etiquetas[i] = rot(contenido, op[2], cx, y, 26, op[1] == actualV and "tinta" or "crema", "centro", 130, 7)
			end
		end
		pintar(false)
		for i, op in ipairs(opciones) do
			local b = Instance.new("TextButton")
			b.BackgroundTransparency = 1
			b.Text = ""
			b.AnchorPoint = Vector2.new(0.5, 0.5)
			b.Position = UDim2.fromOffset(x0 + 4 + 140 * (i - 1) + 70, y)
			b.Size = UDim2.fromOffset(140, 70)
			b.ZIndex = 8
			b.Parent = contenido
			b.Activated:Connect(function()
				actualV = op[1]
				deps.set(clave, actualV)
				pintar(true)
			end)
		end
	end

	local function botonFila(y, texto_, fn)
		local b = boton(contenido, "r_boton_secundario", 1530, y, 300, 82, fn, 5)
		b.ScaleType = Enum.ScaleType.Slice
		b.SliceCenter = Rect.new(52, 52, 464, 114)
		b.SliceScale = 0.5
		local t = rot(b, texto_, 150, 39, 26, "crema", "centro", 260)
		t.ZIndex = 6
		return b
	end

	local PAGINAS = {}
	function PAGINAS.audio()
		rot(contenido, "AUDIO", 640, 292, 44, "crema", "izq")
		local y = fila(1, "nota", "Música", "Volumen de la canción del nivel y de la plaza")
		deslizador(y, "music")
		texto(contenido, "Consejo: con audífonos el ritmo se siente mejor.", 640, 520, 1000, 30, 22, Enum.FontWeight.Medium, NEUTRO2, Enum.TextXAlignment.Left)
	end
	function PAGINAS.juego()
		rot(contenido, "JUEGO", 640, 292, 44, "crema", "izq")
		local y = fila(1, "metronomo", "Calibración del ritmo", "Si tocas a tiempo y no cuenta, ajusta aquí")
		local ms = math.floor((tonumber(deps.get("offset")) or 0) * 1000 + 0.5)
		local valor = rot(contenido, "", 1510, y, 34, "crema", "centro")
		local function pintar()
			BT.cambiar(valor, string.format("+%d MS", ms))
		end
		pintar()
		boton(contenido, "p_disco_menos", 1380, y, 64, 64, function()
			ms = math.clamp(ms - 5, 0, 300)
			deps.set("offset", ms / 1000)
			pintar()
		end, 5)
		boton(contenido, "p_disco_mas", 1640, y, 64, 64, function()
			ms = math.clamp(ms + 5, 0, 300)
			deps.set("offset", ms / 1000)
			pintar()
		end, 5)
		y = fila(2, "jugar", "Probar mi ritmo", "Toca al ritmo del clic y se ajusta solo")
		botonFila(y, "PROBAR", function()
			if deps.calibrar then
				deps.calibrar()
			end
		end)
		y = fila(3, "linea", "Línea guía", "Muestra el camino por delante")
		interruptor(y, "guide")
		y = fila(4, "estrella", "Modo oscuro", "Menús oscuros y la plaza de noche")
		interruptor(y, "dark")
	end
	function PAGINAS.graficos()
		rot(contenido, "GRÁFICOS", 640, 292, 44, "crema", "izq")
		-- (21/11/2026) la calidad del lobby: AUTO elige según el aparato
		local y = fila(1, "calidad", "Calidad", "Baja va mejor en móviles")
		selector(y, "calidad", { { "auto", "AUTO" }, { "baja", "BAJA" }, { "media", "MEDIA" }, { "alta", "ALTA" } })
		y = fila(2, "calidad", "Sombras", "Las nítidas pesan más en móviles")
		selector(y, "shadows", { { "off", "NO" }, { "soft", "SUAVES" }, { "sharp", "NÍTIDAS" } })
		y = fila(3, "estrella", "Resplandor", "Brillo suave de la línea y las luces")
		interruptor(y, "bloom")
		y = fila(4, "fps", "Mostrar FPS", "Contador pequeño en una esquina")
		interruptor(y, "fps")
	end
	function PAGINAS.idioma()
		rot(contenido, "IDIOMA", 640, 292, 44, "crema", "izq")
		local y = fila(1, "globo", "Español", "El idioma del juego")
		img(contenido, "pi_ic_check", 1640, y, 44, 44, 4)
		texto(contenido, "Más idiomas, muy pronto.", 640, 520, 1000, 30, 22, Enum.FontWeight.Medium, NEUTRO2, Enum.TextXAlignment.Left)
	end
	function PAGINAS.cuenta()
		rot(contenido, "CUENTA", 640, 292, 44, "crema", "izq")
		local p = Players.LocalPlayer
		local cara = Instance.new("ImageLabel")
		cara.BackgroundColor3 = hex("#2A1E16")
		cara.AnchorPoint = Vector2.new(0, 0.5)
		cara.Position = UDim2.fromOffset(640, 420)
		cara.Size = UDim2.fromOffset(120, 120)
		cara.ZIndex = 4
		cara.Parent = contenido
		local cc = Instance.new("UICorner")
		cc.CornerRadius = UDim.new(1, 0)
		cc.Parent = cara
		task.spawn(function()
			local ok, im = pcall(function()
				return Players:GetUserThumbnailAsync(p.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
			end)
			if ok and cara.Parent then
				cara.Image = im
			end
		end)
		texto(contenido, p.DisplayName, 790, 400, 800, 40, 34, Enum.FontWeight.ExtraBold, CREMA_TXT, Enum.TextXAlignment.Left)
		texto(contenido, "@" .. p.Name .. "  ·  tu progreso se guarda solo en Roblox", 790, 444, 880, 30, 22, Enum.FontWeight.SemiBold, NEUTRO, Enum.TextXAlignment.Left)
		if not deps.prologo then
			return -- (en mitad de un nivel no se puede ir a la plaza)
		end
		local y = 380 + 2 * 112 + 20
		img(contenido, "pi_ic_jugar", 662, y, 40, 40, 4)
		texto(contenido, "Ver el prólogo", 710, y - 16, 560, 36, 30, Enum.FontWeight.ExtraBold, CREMA_TXT, Enum.TextXAlignment.Left)
		texto(contenido, "La historia de Coda y Lira, otra vez", 710, y + 20, 560, 28, 22, Enum.FontWeight.SemiBold, NEUTRO, Enum.TextXAlignment.Left)
		botonFila(y, "VER", function()
			cerrar()
			if deps.prologo then
				deps.prologo()
			end
		end)
	end

	local function mostrar(id)
		actual = id
		for _, c in ipairs(contenido:GetChildren()) do
			c:Destroy()
		end
		for i, t in ipairs(PESTANAS) do
			local el = t.id == id
			local y = 312 + (i - 1) * 120
			if el then
				tween(marcador, 0.25, { Position = UDim2.fromOffset(365, y) })
			end
			local tb = tabs[i]
			if tb then
				for _, c in ipairs(tb:GetChildren()) do
					c:Destroy()
				end
				local ic = img(tb, "pi_ic_" .. t.icono .. (el and "_tinta" or ""), 52, 42, 42, 42, 5)
				ic.ImageTransparency = el and 0 or 0.35
				local et = rot(tb, t.nombre, 92, 42, 34, el and "tinta" or "crema", "izq", 220, 5)
				if not el then
					for _, l in ipairs(et:GetChildren()) do
						if l:IsA("ImageLabel") then
							l.ImageTransparency = 0.4
						end
					end
				end
			end
		end
		PAGINAS[id]()
	end
	for i, t in ipairs(PESTANAS) do
		local b = Instance.new("TextButton")
		b.Name = "Tab_" .. t.id
		b.BackgroundTransparency = 1
		b.Text = ""
		b.Position = UDim2.fromOffset(200, 312 + (i - 1) * 120 - 42)
		b.Size = UDim2.fromOffset(330, 84)
		b.ZIndex = 5
		b.Parent = m
		tabs[i] = b
		b.Activated:Connect(function()
			if actual ~= t.id then
				mostrar(t.id)
			end
		end)
	end
	mostrar(deps.pestana or "audio")
	return raiz
end

return P5
