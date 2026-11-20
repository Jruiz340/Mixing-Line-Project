--[[
	Loading (rehecha el 03/11/2026, el gran rediseño)
	La primera pantalla que ve quien entra. Vive en ReplicatedFirst porque es
	lo único que Roblox manda al cliente ANTES del resto del juego: no puede
	depender de UI.luau ni de Config, y trae sus colores aquí.

	1. EL AVISO DE LUCES FUERTES (fotosensibilidad): sobre negro, se ve unos
	   segundos, se desvanece (o se salta tocando) y deja ver la carga.
	2. LA CARGA: la v5 de Grok (más abajo, "CARGA v5"). Debajo queda una de
	   respaldo, sencilla (fondo de noche, el logo, la barra fina dorada, lo
	   que se carga, un consejo y ENTRAR), por si KitV4 no llega. (19/11/2026:
	   el valle dibujado de antes —montañas, estrellas, la línea que corría—
	   se quitó: ya no se veía, la v5 va encima.)
	3. NO SE SALTA SOLA: cuando todo está listo, la barra se cambia por el
	   botón ENTRAR (que late). Se entra tocando la pantalla, con clic, con
	   una tecla o con el mando. Entonces se desvanece y avisa a la
	   bienvenida (atributo LoadingDone).

	Espera a que el juego esté listo (LineClient pone DancingLineReady al
	armar el lobby), al menos MIN_SECONDS. Si pasa MAX_SECONDS, se puede
	entrar igual.

]]

local ReplicatedFirst = game:GetService("ReplicatedFirst")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

ReplicatedFirst:RemoveDefaultLoadingScreen()

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local MIN_SECONDS = 3.5
local MAX_SECONDS = 30
local WARNING_SECONDS = 3.4
local W, H = 1280, 720

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

-- La paleta del rediseño (ver PLAN_DE_TRABAJO.md).
local NIGHT = rgb(27, 30, 43)
local NIGHT_DEEP = rgb(13, 15, 23)
local CREAM = rgb(242, 234, 216)
local CREAM_SOFT = rgb(176, 170, 160)
local BRASS = rgb(217, 164, 65)
local LINE = rgb(232, 87, 74) -- (el botón ENTRAR de respaldo)

local TITLE_FONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy)
local BODY_FONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Medium)
local BOLD_FONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)

local function tween(object, seconds, goal, style, direction)
	local t = TweenService:Create(object, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out), goal)
	t:Play()
	return t
end

local function frame(parent, props)
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	f.BackgroundColor3 = props.color or NIGHT
	f.BackgroundTransparency = props.alpha or 0
	f.Size = props.size or UDim2.new(1, 0, 1, 0)
	f.Position = props.pos or UDim2.new(0, 0, 0, 0)
	f.AnchorPoint = props.anchor or Vector2.zero
	f.Rotation = props.rotation or 0
	f.ZIndex = props.z or 1
	f.Name = props.name or "Frame"
	if props.radius then
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, props.radius)
		c.Parent = f
	end
	f.Parent = parent
	return f
end

local function text(parent, value, props)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Text = value
	l.FontFace = props.font or BODY_FONT
	l.TextSize = props.size or 18
	l.TextColor3 = props.color or CREAM
	l.TextTransparency = props.alpha or 0
	l.TextWrapped = props.wrap == true
	l.TextXAlignment = props.align or Enum.TextXAlignment.Center
	l.Size = props.box or UDim2.new(1, 0, 0, (props.size or 18) + 8)
	l.Position = props.pos or UDim2.new(0, 0, 0, 0)
	l.AnchorPoint = props.anchor or Vector2.zero
	l.ZIndex = props.z or 5
	l.Parent = parent
	return l
end

local function stroke(parent, color, thickness, alpha)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.Transparency = alpha or 0
	s.Parent = parent
	return s
end

-- Separa las letras con espacios finos (Roblox no tiene interletrado).
local function spaced(s)
	local out = {}
	for _, cp in utf8.codes(s) do
		table.insert(out, utf8.char(cp))
	end
	return table.concat(out, " ")
end

local gui = Instance.new("ScreenGui")
gui.Name = "LoadingScreen"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

----------------------------------------------------------------------
-- El fondo: noche (degradado liso)
----------------------------------------------------------------------

local root = frame(gui, { name = "Root", color = NIGHT })
local sky = Instance.new("UIGradient")
sky.Rotation = 90
sky.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, rgb(22, 25, 40)),
	ColorSequenceKeypoint.new(0.55, rgb(38, 34, 54)),
	ColorSequenceKeypoint.new(1, NIGHT_DEEP),
})
sky.Parent = root

----------------------------------------------------------------------
-- El lienzo de 1280 x 720 (se escala a cualquier pantalla)
----------------------------------------------------------------------

local canvas = frame(root, { name = "Canvas", alpha = 1, size = UDim2.new(0, W, 0, H), pos = UDim2.new(0.5, 0, 0.5, 0), anchor = Vector2.new(0.5, 0.5), z = 6 })
local scale = Instance.new("UIScale")
scale.Parent = canvas
local function fit()
	local size = root.AbsoluteSize
	if size.X > 0 then
		scale.Scale = math.min(size.X / W, size.Y / H)
	end
end
root:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
fit()

-- El logo.
local logo = frame(canvas, { name = "Logo", alpha = 1, size = UDim2.new(0, 900, 0, 200), pos = UDim2.new(0.5, 0, 0, 120), anchor = Vector2.new(0.5, 0), z = 7 })
local title = text(logo, "MIXING LINE", { font = TITLE_FONT, size = 104, color = CREAM, box = UDim2.new(1, 0, 0, 120), z = 9 })
stroke(title, BRASS, 3)
local shadow = text(logo, "MIXING LINE", { font = TITLE_FONT, size = 104, color = rgb(10, 10, 16), alpha = 0.35, box = UDim2.new(1, 0, 0, 120), pos = UDim2.new(0, 4, 0, 6), z = 8 })
shadow.Name = "Shadow"
local tagline = text(logo, spaced("UN JUEGO DE RITMO"), { font = BOLD_FONT, size = 15, color = BRASS, pos = UDim2.new(0, 0, 0, 168), z = 9 })
tagline.Name = "Tagline"

----------------------------------------------------------------------
-- Abajo: la barra, lo que se carga, el consejo, y el botón ENTRAR
----------------------------------------------------------------------

local bottom = frame(canvas, { name = "Bottom", alpha = 1, size = UDim2.new(0, 560, 0, 120), pos = UDim2.new(0.5, 0, 0, 640), anchor = Vector2.new(0.5, 0.5), z = 9 })
local track = frame(bottom, { name = "Track", color = rgb(255, 255, 255), alpha = 0.88, size = UDim2.new(1, 0, 0, 4), pos = UDim2.new(0, 0, 0, 30), z = 9, radius = 2 })
local fill = frame(track, { name = "Fill", color = BRASS, size = UDim2.new(0, 0, 1, 0), z = 10, radius = 2 })
local doing = text(bottom, "Preparando el escenario", { font = BOLD_FONT, size = 15, color = CREAM, align = Enum.TextXAlignment.Left, box = UDim2.new(0.7, 0, 0, 22), z = 10 })
local percent = text(bottom, "0%", { font = BOLD_FONT, size = 15, color = BRASS, align = Enum.TextXAlignment.Right, box = UDim2.new(0.3, 0, 0, 22), pos = UDim2.new(0.7, 0, 0, 0), z = 10 })
local TIPS = {
	"Toca al ritmo: cada toque gira la línea noventa grados.",
	"En el aire no se gira. Espera a tocar suelo.",
	"Los diamantes y las coronas suben tu nota del nivel.",
	"Si mueres, puedes continuar desde la última caja con corazón.",
	"Calibra el ritmo de tu dispositivo en Perfil si notas retraso.",
	"Con el editor puedes crear tus propios niveles y compartirlos.",
	"Las notas que ganas jugando compran líneas, adornos y personajes.",
}
local tip = text(bottom, TIPS[math.random(1, #TIPS)], { font = BODY_FONT, size = 15, color = CREAM_SOFT, box = UDim2.new(1.4, 0, 0, 22), pos = UDim2.new(0.5, 0, 0, 52), anchor = Vector2.new(0.5, 0), z = 10 })

-- El botón ENTRAR (aparece cuando todo está listo).
local enter = Instance.new("TextButton")
enter.Name = "Enter"
enter.AutoButtonColor = false
enter.Text = spaced("ENTRAR")
enter.FontFace = TITLE_FONT
enter.TextSize = 26
enter.TextColor3 = CREAM
enter.BackgroundColor3 = LINE
enter.BackgroundTransparency = 1
enter.TextTransparency = 1
enter.Size = UDim2.new(0, 260, 0, 58)
enter.Position = UDim2.new(0.5, 0, 0, 14)
enter.AnchorPoint = Vector2.new(0.5, 0)
enter.ZIndex = 11
enter.Visible = false
enter.Parent = bottom
local enterCorner = Instance.new("UICorner")
enterCorner.CornerRadius = UDim.new(0, 6)
enterCorner.Parent = enter
local enterStroke = stroke(enter, BRASS, 2, 1)
local enterHint = text(bottom, "Toca la pantalla, haz clic o pulsa cualquier botón", { font = BODY_FONT, size = 14, color = CREAM_SOFT, alpha = 1, pos = UDim2.new(0, 0, 0, 82), z = 10 })

----------------------------------------------------------------------
-- El aviso de luces fuertes, encima de todo
----------------------------------------------------------------------

local warning = frame(gui, { name = "Warning", color = rgb(6, 6, 10), z = 50 })
local warnBox = frame(warning, { name = "Box", alpha = 1, size = UDim2.new(0, 760, 0, 330), pos = UDim2.new(0.5, 0, 0.5, 0), anchor = Vector2.new(0.5, 0.5), z = 51 })
local warnScale = Instance.new("UIScale")
warnScale.Parent = warnBox
local function fitWarning()
	local size = warning.AbsoluteSize
	if size.X > 0 then
		warnScale.Scale = math.clamp(math.min(size.X / 860, size.Y / 420), 0.45, 1.4)
	end
end
warning:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitWarning)
fitWarning()
-- el símbolo: un rombo de latón con una exclamación
local mark = frame(warnBox, { name = "Mark", alpha = 1, size = UDim2.new(0, 64, 0, 64), pos = UDim2.new(0.5, 0, 0, 22), anchor = Vector2.new(0.5, 0), rotation = 45, z = 52, radius = 8 })
local markStroke = stroke(mark, BRASS, 3, 0)
local markText = text(warnBox, "!", { font = TITLE_FONT, size = 40, color = BRASS, box = UDim2.new(0, 64, 0, 64), pos = UDim2.new(0.5, 0, 0, 22), anchor = Vector2.new(0.5, 0), z = 53 })
local warnTitle = text(warnBox, spaced("AVISO DE FOTOSENSIBILIDAD"), { font = BOLD_FONT, size = 20, color = CREAM, pos = UDim2.new(0, 0, 0, 122), z = 52 })
local warnBody = text(warnBox, "Algunos niveles tienen luces intermitentes, destellos y movimientos rápidos. Si tú o alguien de tu familia tiene epilepsia o es sensible a la luz, consulta con un médico antes de jugar. Si notas mareo, molestias en la vista o cualquier malestar, deja de jugar.", {
	font = BODY_FONT, size = 17, color = CREAM_SOFT, wrap = true, box = UDim2.new(0.86, 0, 0, 100), pos = UDim2.new(0.5, 0, 0, 160), anchor = Vector2.new(0.5, 0), z = 52,
})
local warnParts = { warnTitle, warnBody, markText }
for _, l in ipairs(warnParts) do
	l.TextTransparency = 1
end
markStroke.Transparency = 1

-- Aparece, se queda y se va (o se salta tocando).
local skipped = false
local skipConn = UserInputService.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
		or input.UserInputType == Enum.UserInputType.Keyboard or input.UserInputType == Enum.UserInputType.Gamepad1 then
		skipped = true
	end
end)
task.spawn(function()
	for _, l in ipairs(warnParts) do
		tween(l, 0.6, { TextTransparency = 0 })
	end
	tween(markStroke, 0.6, { Transparency = 0 })
	local t = os.clock()
	while os.clock() - t < WARNING_SECONDS and not skipped do
		task.wait(0.05)
	end
	skipConn:Disconnect()
	for _, l in ipairs(warnParts) do
		tween(l, 0.5, { TextTransparency = 1 })
	end
	tween(markStroke, 0.5, { Transparency = 1 })
	task.wait(0.35)
	tween(warning, 0.7, { BackgroundTransparency = 1 }).Completed:Wait()
	warning:Destroy()
end)

----------------------------------------------------------------------
-- El bucle: anima el valle y la línea, y sigue la carga
----------------------------------------------------------------------

----------------------------------------------------------------------
-- (18/11/2026) LA CARGA v5 (diseño de Grok, paquete carga v5): bosque de
-- noche con luciérnagas, el logo nuevo, el aviso de los audífonos, el cubo
-- con audífonos latiendo a 120 BPM, la barra de madera y pergamino que se
-- destapa con la cabeza roja de la línea, el % en "Mixing Rótulo" (crema)
-- y los consejos de TIPS. Al acabar, la barra deja sitio al único botón
-- claro, ENTRAR. Encima de la de antes (que queda de respaldo si KitV4 no
-- llega). Los fondos van en 2x2 trozos (horizontal y vertical).
----------------------------------------------------------------------

local v4 = nil
task.spawn(function()
	local ok, err = pcall(function()
		local RS = game:GetService("ReplicatedStorage")
		local dl = RS:WaitForChild("DancingLine", 25)
		local kit = dl and dl:WaitForChild("KitV4", 10)
		if not kit then
			return
		end
		local I = require(kit:WaitForChild("IdsV5"))
		local BT = require(kit:WaitForChild("BitmapText"))
		local NUNITO = "rbxasset://fonts/families/Nunito.json"

		-- precargar lo que se ve primero
		local pre = {}
		for _, k in ipairs({ "c_fondo_00", "c_fondo_01", "c_fondo_10", "c_fondo_11", "c_fondo_vertical_00", "c_fondo_vertical_01",
			"c_fondo_vertical_10", "c_fondo_vertical_11", "c_logo", "c_emblema", "c_brillo_emblema", "c_emblema_sombra",
			"c_barra_marco", "c_barra_relleno", "c_barra_cabeza", "c_aviso_burbuja", "c_aviso_cola", "c_icono_audifonos",
			"c_luciernaga", "r_boton_principal_normal" }) do
			if I[k] then
				table.insert(pre, I[k])
			end
		end
		pcall(function()
			ContentProvider:PreloadAsync(pre)
		end)

		local layer = Instance.new("Frame")
		layer.Name = "V4"
		layer.BackgroundColor3 = rgb(27, 30, 43)
		layer.BorderSizePixel = 0
		layer.Size = UDim2.fromScale(1, 1)
		layer.ZIndex = 30
		layer.ClipsDescendants = true
		layer.Parent = gui

		-- el fondo, 2x2 trozos, siempre cubriendo (vertical si la pantalla está de pie)
		local bg = Instance.new("Frame")
		bg.Name = "Fondo"
		bg.BackgroundTransparency = 1
		bg.AnchorPoint = Vector2.new(0.5, 0.5)
		bg.Position = UDim2.fromScale(0.5, 0.5)
		bg.Parent = layer
		local piezas = {}
		for f = 0, 1 do
			for c = 0, 1 do
				local im = Instance.new("ImageLabel")
				im.Name = string.format("Pieza_%d%d", f, c)
				im.BackgroundTransparency = 1
				im.Size = UDim2.new(0.5, 1, 0.5, 1)
				im.Position = UDim2.fromScale(c / 2, f / 2)
				im.Parent = bg
				piezas[f * 2 + c + 1] = { im = im, f = f, c = c }
			end
		end
		local function cover()
			local s = layer.AbsoluteSize
			if s.X <= 0 then
				return
			end
			local vertical = s.Y > s.X
			local w, h = vertical and 1080 or 1920, vertical and 1920 or 1080
			for _, p in ipairs(piezas) do
				p.im.Image = I[string.format(vertical and "c_fondo_vertical_%d%d" or "c_fondo_%d%d", p.f, p.c)] or ""
			end
			local k = math.max(s.X / w, s.Y / h)
			bg.Size = UDim2.fromOffset(math.ceil(w * k), math.ceil(h * k))
		end
		layer:GetPropertyChangedSignal("AbsoluteSize"):Connect(cover)
		cover()

		-- luciérnagas: cada una con su fase, todas desde un solo RenderStepped
		local bichos = {}
		local rnd = Random.new()
		for i = 1, 22 do
			local im = Instance.new("ImageLabel")
			im.Name = "Luciernaga"
			im.BackgroundTransparency = 1
			im.Image = I.c_luciernaga or ""
			local t = rnd:NextNumber(24, 56)
			im.Size = UDim2.fromOffset(t, t)
			im.AnchorPoint = Vector2.new(0.5, 0.5)
			im.ZIndex = 2
			im.Parent = layer
			bichos[i] = {
				im = im, x = rnd:NextNumber(0.03, 0.97), y = rnd:NextNumber(0.35, 0.95),
				dx = rnd:NextNumber(8, 26), dy = rnd:NextNumber(6, 18), v = rnd:NextNumber(0.6, 1.4), fase = rnd:NextNumber(0, 6.28),
			}
		end

		-- lo demás, en un marco de diseño 1920x1080 escalado
		local marco = Instance.new("Frame")
		marco.Name = "Marco"
		marco.BackgroundTransparency = 1
		marco.AnchorPoint = Vector2.new(0.5, 0.5)
		marco.Position = UDim2.fromScale(0.5, 0.5)
		marco.Size = UDim2.fromOffset(1920, 1080)
		marco.ZIndex = 3
		marco.Parent = layer
		local escala = Instance.new("UIScale")
		escala.Parent = marco
		local function ajustar()
			local s = layer.AbsoluteSize
			if s.X > 0 then
				escala.Scale = math.min(s.X / 1920, s.Y / 1080)
			end
		end
		layer:GetPropertyChangedSignal("AbsoluteSize"):Connect(ajustar)
		ajustar()
		local function img(nombre, key, x, y, w, h, z, slice)
			local im = Instance.new("ImageLabel")
			im.Name = nombre
			im.BackgroundTransparency = 1
			im.Image = I[key] or ""
			im.AnchorPoint = Vector2.new(0.5, 0.5)
			im.Position = UDim2.fromOffset(x, y)
			im.Size = UDim2.fromOffset(w, h)
			im.ZIndex = z or 4
			if slice then
				im.ScaleType = Enum.ScaleType.Slice
				im.SliceCenter = slice[1]
				im.SliceScale = slice[2] or 1
			else
				im.ScaleType = Enum.ScaleType.Fit
			end
			im.Parent = marco
			return im
		end
		local function texto(nombre, s, x, y, w, h, tam, peso, col, alin)
			local t = Instance.new("TextLabel")
			t.Name = nombre
			t.BackgroundTransparency = 1
			t.Text = s
			t.FontFace = Font.new(NUNITO, peso)
			t.TextSize = tam
			t.TextColor3 = col
			t.TextXAlignment = alin or Enum.TextXAlignment.Center
			t.AnchorPoint = Vector2.new(0.5, 0.5)
			t.Position = UDim2.fromOffset(x, y)
			t.Size = UDim2.fromOffset(w, h)
			t.TextWrapped = true
			t.ZIndex = 6
			t.Parent = marco
			return t
		end

		img("Logo", "c_logo", 960, 157, 960, 113, 5)
		local burbuja = img("Aviso", "c_aviso_burbuja", 960, 330, 1000, 92, 5, { Rect.new(52, 52, 852, 64), 0.8 })
		img("AvisoCola", "c_aviso_cola", 960, 385, 40, 22, 5)
		img("Audifonos", "c_icono_audifonos", 488, 330, 46, 46, 6)
		texto("AvisoTexto", "Mixing Line es un juego de música: ponte audífonos para vivirlo mejor.", 985, 330, 900, 60, 30,
			Enum.FontWeight.SemiBold, rgb(242, 234, 216))
		local _ = burbuja
		local brillo = img("Brillo", "c_brillo_emblema", 960, 555, 640, 640, 3)
		local sombra = img("Sombra", "c_emblema_sombra", 960, 708, 300, 60, 4)
		local emblema = img("Emblema", "c_emblema", 960, 555, 318, 300, 5)
		local paso = texto("Paso", "Preparando el mundo…", 760, 732, 520, 34, 24, Enum.FontWeight.SemiBold, rgb(201, 187, 164), Enum.TextXAlignment.Left)
		local consejo = texto("Consejo", "", 960, 872, 1100, 40, 24, Enum.FontWeight.Medium, rgb(191, 179, 162))

		-- la barra: el relleno se destapa (no se estira) y la cabeza roja tapa el corte
		local barW, barH = 900, 74
		local barra = Instance.new("Frame")
		barra.Name = "Barra"
		barra.BackgroundTransparency = 1
		barra.AnchorPoint = Vector2.new(0.5, 0.5)
		barra.Position = UDim2.fromOffset(960, 790)
		barra.Size = UDim2.fromOffset(barW, barH)
		barra.ZIndex = 5
		barra.Parent = marco
		local sc = barW / 1020
		local marcoBarra = Instance.new("ImageLabel")
		marcoBarra.Name = "BarraMarco"
		marcoBarra.BackgroundTransparency = 1
		marcoBarra.Image = I.c_barra_marco or ""
		marcoBarra.ScaleType = Enum.ScaleType.Slice
		marcoBarra.SliceCenter = Rect.new(50, 16, 970, 68)
		marcoBarra.SliceScale = sc
		marcoBarra.Size = UDim2.fromScale(1, 1)
		marcoBarra.ZIndex = 5
		marcoBarra.Parent = barra
		local clip = Instance.new("Frame")
		clip.Name = "Clip"
		clip.BackgroundTransparency = 1
		clip.ClipsDescendants = true
		clip.Size = UDim2.fromScale(0, 1)
		clip.ZIndex = 6
		clip.Parent = barra
		local relleno = Instance.new("ImageLabel")
		relleno.Name = "Relleno"
		relleno.BackgroundTransparency = 1
		relleno.Image = I.c_barra_relleno or ""
		relleno.ScaleType = Enum.ScaleType.Slice
		relleno.SliceCenter = Rect.new(50, 18, 970, 66)
		relleno.SliceScale = sc
		relleno.Size = UDim2.fromOffset(barW, barH)
		relleno.ZIndex = 6
		relleno.Parent = clip
		local cabeza = Instance.new("ImageLabel")
		cabeza.Name = "Cabeza"
		cabeza.BackgroundTransparency = 1
		cabeza.Image = I.c_barra_cabeza or ""
		cabeza.AnchorPoint = Vector2.new(0.5, 0.5)
		cabeza.Size = UDim2.fromOffset(48, 48)
		cabeza.ZIndex = 8
		cabeza.Parent = barra
		local pct = BT.crear(barra, "0 %", { alto = 34, estilo = "crema", alin = "centro", pos = UDim2.fromOffset(barW / 2, barH / 2 - 2) })
		pct.ZIndex = 9
		local INI, FIN = 22 / 1020, 1 - 22 / 1020
		local mostrado = 0

		-- el pulso (120 BPM), el vaivén, las luciérnagas y el brillo
		local t0 = os.clock()
		local con
		con = RunService.RenderStepped:Connect(function()
			if not layer.Parent then
				con:Disconnect()
				return
			end
			local t = os.clock() - t0
			local fase = (t % 0.5) / 0.5
			local golpe = fase < 0.5 and (1 + 0.035 * (1 - fase * 2)) or 1
			local bob = math.sin(t / 4 * math.pi * 2) * 10
			emblema.Size = UDim2.fromOffset(318 * golpe, 300 * golpe)
			emblema.Position = UDim2.fromOffset(960, 555 + bob)
			sombra.Size = UDim2.fromOffset(300 * (1 - bob / 120), 60)
			brillo.ImageTransparency = 0.5 + math.sin(t * 1.3) * 0.1
			local c = 48 * (fase < 0.3 and (1 + 0.18 * (1 - fase / 0.3)) or 1)
			cabeza.Size = UDim2.fromOffset(c, c)
			local s = layer.AbsoluteSize
			for _, b in ipairs(bichos) do
				b.im.Position = UDim2.new(b.x, math.sin(t * b.v * 0.6 + b.fase) * b.dx, b.y, math.cos(t * b.v * 0.45 + b.fase) * b.dy)
				b.im.ImageTransparency = 1 - (0.35 + 0.65 * (0.5 + 0.5 * math.sin(b.fase + t * b.v * 2.1)))
			end
			local _ = s
		end)

		local api = {}
		function api.set(frac, textoPaso, textoConsejo)
			frac = math.clamp(frac, 0, 1)
			mostrado += (frac - mostrado) * 0.25
			local x = INI + (FIN - INI) * mostrado
			clip.Size = UDim2.new(x, 0, 1, 0)
			cabeza.Position = UDim2.new(x, 0, 0.5, 0)
			local nuevoPct = string.format("%d %%", math.floor(frac * 100 + 0.5))
			if nuevoPct ~= pct.Name then
				BT.cambiar(pct, nuevoPct)
			end
			paso.Text = textoPaso == "Todo listo" and "¡Listo!" or (textoPaso .. "…")
			if textoConsejo and consejo.Text ~= textoConsejo then
				consejo.Text = textoConsejo
			end
		end
		function api.ready(textoConsejo, onEnter)
			barra.Visible = false
			paso.Visible = false
			consejo.Text = textoConsejo or consejo.Text
			local boton = Instance.new("ImageButton")
			boton.Name = "Boton_Entrar"
			boton.BackgroundTransparency = 1
			boton.Image = I.r_boton_principal_normal or ""
			boton.PressedImage = I.r_boton_principal_presionado or ""
			boton.ScaleType = Enum.ScaleType.Slice
			boton.SliceCenter = Rect.new(52, 52, 464, 114)
			boton.SliceScale = 0.8
			boton.AnchorPoint = Vector2.new(0.5, 0.5)
			boton.Position = UDim2.fromOffset(960, 790)
			boton.Size = UDim2.fromOffset(440, 130)
			boton.ZIndex = 8
			local lista = Instance.new("Frame")
			lista.Name = "CargaLista"
			lista.BackgroundTransparency = 1
			lista.Size = UDim2.fromScale(1, 1)
			lista.ZIndex = 8
			lista.Parent = marco
			boton.Parent = lista
			local etq = BT.crear(boton, "ENTRAR", { alto = 50, estilo = "tinta", alin = "centro", pos = UDim2.fromOffset(220, 63) })
			etq.ZIndex = 9
			local esc = Instance.new("UIScale")
			esc.Parent = boton
			esc.Scale = 0.85
			TweenService:Create(esc, TweenInfo.new(0.4, Enum.EasingStyle.Back), { Scale = 1 }):Play()
			boton.Activated:Connect(onEnter)
		end
		api.layer = layer
		root.Visible = false
		v4 = api
	end)
	if not ok then
		warn("[Carga v5] " .. tostring(err))
	end
end)

local t0 = os.clock()
local initialQueue = math.max(ContentProvider.RequestQueueSize, 1)
local shown = 0
local tipClock = os.clock()

local function progress()
	local queue = ContentProvider.RequestQueueSize
	local assets = 1 - math.clamp(queue / initialQueue, 0, 1)
	local time = math.clamp((os.clock() - t0) / MIN_SECONDS, 0, 1)
	local ready = player:GetAttribute("DancingLineReady") == true and 1 or 0.9
	return math.min(assets * 0.5 + time * 0.5, ready)
end

local function statusText(elapsed, ready)
	if ready then
		return "Llamando a los demás"
	elseif ContentProvider.RequestQueueSize == 0 and elapsed > 1.4 then
		return "Montando el escenario"
	elseif game:IsLoaded() then
		return "Afinando la música"
	end
	return "Preparando el mundo"
end

local loaded = false
local entered = false
local conn
conn = RunService.RenderStepped:Connect(function(dt)
	local now = os.clock()
	-- el botón ENTRAR late
	if enter.Visible then
		local k = 0.5 + 0.5 * math.sin(now * 3.2)
		enter.BackgroundTransparency = 0.05 + k * 0.1
		enterStroke.Transparency = k * 0.6
	end
	-- consejo que rota
	if not loaded and now - tipClock > 4.5 then
		tipClock = now
		tip.Text = TIPS[math.random(1, #TIPS)]
	end
end)

-- La carga.
while true do
	local target = progress()
	shown += (target - shown) * 0.08
	fill.Size = UDim2.new(shown, 0, 1, 0)
	percent.Text = string.format("%d%%", math.floor(shown * 100))
	local elapsed = os.clock() - t0
	local ready = player:GetAttribute("DancingLineReady") == true
	doing.Text = statusText(elapsed, ready)
	if v4 then
		pcall(v4.set, shown, doing.Text, tip.Text)
	end
	if (ready and game:IsLoaded() and elapsed >= MIN_SECONDS) or elapsed >= MAX_SECONDS then
		break
	end
	RunService.RenderStepped:Wait()
end
fill.Size = UDim2.new(1, 0, 1, 0)
percent.Text = "100%"
doing.Text = "Todo listo"
loaded = true
if v4 then
	pcall(v4.set, 1, "Todo listo", tip.Text)
end
task.wait(0.4)

-- La barra se va y entra el botón.
for _, l in ipairs({ doing, percent, tip }) do
	tween(l, 0.35, { TextTransparency = 1 })
end
tween(track, 0.35, { BackgroundTransparency = 1 })
tween(fill, 0.35, { BackgroundTransparency = 1 })
task.wait(0.3)
enter.Visible = true
enter.Size = UDim2.new(0, 220, 0, 50)
tween(enter, 0.5, { TextTransparency = 0, BackgroundTransparency = 0.05, Size = UDim2.new(0, 260, 0, 58) }, Enum.EasingStyle.Back)
tween(enterHint, 0.5, { TextTransparency = 0.2 })
if UserInputService.GamepadEnabled then
	enterHint.Text = "Pulsa A para entrar"
end

-- Esperar a que el jugador entre (cualquier toque, clic, tecla o botón).
local function go()
	entered = true
end
-- (18/11/2026) la carga v5 se arma aparte: si llega tarde (la carga ya
-- acabó), se pone al día aquí abajo, en el bucle de esperar
local v5listo = v4 ~= nil
if v4 then
	pcall(v4.ready, tip.Text, go)
end
enter.Activated:Connect(go)
local inputConn = UserInputService.InputBegan:Connect(function(input)
	local kind = input.UserInputType
	if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.Keyboard
		or (kind == Enum.UserInputType.Gamepad1 and (input.KeyCode == Enum.KeyCode.ButtonA or input.KeyCode == Enum.KeyCode.ButtonStart)) then
		go()
	end
end)
while not entered do
	if v4 and not v5listo then
		v5listo = true
		pcall(v4.set, 1, "Todo listo", tip.Text)
		pcall(v4.ready, tip.Text, go)
	end
	task.wait()
end
inputConn:Disconnect()

-- Salida: el botón se aprieta y todo se desvanece a negro y descubre el lobby.
tween(enter, 0.12, { Size = UDim2.new(0, 240, 0, 52) })
task.wait(0.12)
local veil = frame(gui, { name = "Veil", color = NIGHT_DEEP, alpha = 1, z = 60 })
tween(veil, 0.45, { BackgroundTransparency = 0 }).Completed:Wait()
conn:Disconnect()
root:Destroy()
if v4 and v4.layer then
	v4.layer:Destroy()
end
tween(veil, 0.8, { BackgroundTransparency = 1 }).Completed:Wait()
gui:Destroy()
-- La bienvenida (Welcome, en LineClient) espera esta señal para salir.
player:SetAttribute("LoadingDone", true)
