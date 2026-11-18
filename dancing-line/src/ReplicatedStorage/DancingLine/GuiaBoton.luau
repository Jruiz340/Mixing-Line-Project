--[[
	GuiaBoton (ModuleScript, CLIENTE)  ->  ReplicatedStorage/DancingLine/GuiaBoton          · Mixing Line
	El interruptor de la guía en PNG (estilo cabaña): medallón SÍ/NO con hover y presionado, insignia de coste
	opcional, tooltip de pergamino las primeras veces, y la fila para Ajustes/Perfil.

	  local GuiaBoton = require(ReplicatedStorage.DancingLine.GuiaBoton)
	  local boton = GuiaBoton.crear(home.levelsCanvas, {
	      activa = settings.guide,
	      posicion = UDim2.new(0.5, -132, 0, 410), anchor = Vector2.new(1, 0),
	      alCambiar = function(nueva) toggleGuide() end,   -- el juego guarda settings.guide como siempre
	      tooltip = true,                                   -- lo enseña Config.tooltip.vecesMax veces (atributo del jugador)
	  })
	  boton:set(settings.guide)                             -- refrescar desde fuera (refreshGuideButton)

	  local fila = GuiaBoton.fila(home.profileCard, { activa = settings.guide, alCambiar = function() toggleGuide() end })
	  fila:set(settings.guide)

	Tamaños en px de pantalla (@1x): los PNG están al doble.
]]
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local Config = require(script.Parent:WaitForChild("LineaGuiaConfig"))
local I = Config.imagenes

local GuiaBoton = {}

local TINTA = Color3.fromHex("#3A2618")
local CREMA = Color3.fromHex("#F3E2B8")

local function tw(o, t, props, estilo, dir)
	local x = TweenService:Create(o, TweenInfo.new(t, estilo or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	x:Play()
	return x
end

local function imagenes(activa: boolean)
	if activa then
		return I.botonSi, I.botonSiHover, I.botonSiPresionado
	end
	return I.botonNo, I.botonNoHover, I.botonNoPresionado
end

function GuiaBoton.crear(padre: Instance, op: any)
	op = op or {}
	local self = { activa = op.activa ~= false, encima = false }
	local b = Instance.new("ImageButton")
	b.Name = "GuiaBoton"
	b.BackgroundTransparency = 1
	b.AutoButtonColor = false
	b.Size = UDim2.fromOffset(130, 152) -- PNG 260×304 @2x
	b.AnchorPoint = op.anchor or Vector2.new(0, 0)
	b.Position = op.posicion or UDim2.fromOffset(24, 200)
	b.ScaleType = Enum.ScaleType.Fit
	b.Parent = padre
	local esc = Instance.new("UIScale")
	esc.Parent = b
	self.boton = b

	-- insignia de coste (si Config.coste.tipo ~= "gratis"): esquina superior derecha del medallón
	if Config.coste.tipo ~= "gratis" then
		local ins = Instance.new("ImageLabel")
		ins.Name = "Coste"
		ins.BackgroundTransparency = 1
		ins.Image = Config.coste.tipo == "anuncio" and I.insigniaAnuncio or I.insigniaNotas
		ins.Size = UDim2.fromOffset(44, 44)
		ins.Position = UDim2.fromOffset(92, 6)
		ins.ZIndex = b.ZIndex + 2
		ins.Parent = b
		if Config.coste.tipo == "notas" then
			local n = Instance.new("TextLabel")
			n.BackgroundTransparency = 1
			n.Size = UDim2.fromOffset(60, 18)
			n.Position = UDim2.fromOffset(-8, 40)
			n.Font = Enum.Font.FredokaOne
			n.TextSize = 15
			n.TextColor3 = CREMA
			n.TextStrokeTransparency = 0.4
			n.TextStrokeColor3 = Color3.fromHex("#1E120A")
			n.Text = tostring(Config.coste.notas)
			n.ZIndex = ins.ZIndex + 1
			n.Parent = ins
		end
		self.coste = ins
	end

	local function pintar()
		local normal, hover = imagenes(self.activa)
		b.Image = self.encima and hover or normal
		local _, _, presionado = imagenes(self.activa)
		b.PressedImage = presionado
		if self.coste then
			self.coste.Visible = not self.activa -- ya pagada / encendida: no se enseña el precio
		end
	end
	self.pintar = pintar

	b.MouseEnter:Connect(function()
		self.encima = true
		pintar()
		tw(esc, 0.12, { Scale = 1.04 })
	end)
	b.MouseLeave:Connect(function()
		self.encima = false
		pintar()
		tw(esc, 0.12, { Scale = 1 })
	end)
	b.MouseButton1Down:Connect(function()
		tw(esc, 0.06, { Scale = 0.94 })
	end)
	b.Activated:Connect(function()
		esc.Scale = 0.9
		tw(esc, 0.32, { Scale = self.encima and 1.04 or 1 }, Enum.EasingStyle.Back)
		if op.alCambiar then
			op.alCambiar(not self.activa) -- el juego decide (puede cobrar) y llama a :set()
		else
			self.activa = not self.activa
			pintar()
		end
	end)

	function self:set(activa: boolean)
		local cambio = activa ~= self.activa
		self.activa = activa
		pintar()
		if cambio then
			esc.Scale = 1.12
			tw(esc, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
		end
	end
	pintar()

	if op.tooltip then
		GuiaBoton.tooltip(b, Config.tooltip.texto)
	end
	return self
end

--[[
	Tooltip de pergamino a la derecha del botón (puntero a la izquierda, arriba). Se enseña Config.tooltip.vecesMax veces
	(cuenta en un atributo del jugador; si queréis que dure entre sesiones, guardadlo con los settings).
]]
function GuiaBoton.tooltip(objetivo: GuiObject, texto: string, forzar: boolean?)
	local jugador = Players.LocalPlayer
	local vistas = (jugador and jugador:GetAttribute("GuiaTooltipVisto")) or 0
	if not forzar and vistas >= Config.tooltip.vecesMax then
		return nil
	end
	if jugador then
		jugador:SetAttribute("GuiaTooltipVisto", vistas + 1)
	end
	local t = Instance.new("ImageLabel")
	t.Name = "GuiaTooltip"
	t.BackgroundTransparency = 1
	t.Image = I.tooltip
	t.ScaleType = Enum.ScaleType.Slice
	t.SliceCenter = Rect.new(70, 116, 494, 158) -- png/ui/guia_tooltip.png (560×224)
	t.SliceScale = 0.5
	t.Size = UDim2.fromOffset(280, 112)
	t.AnchorPoint = Vector2.new(0, 0)
	t.Position = UDim2.new(1, 4, 0, 18)
	t.ZIndex = objetivo.ZIndex + 5
	t.Parent = objetivo
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Position = UDim2.fromOffset(32, 16)
	l.Size = UDim2.new(1, -60, 1, -32)
	l.Font = Enum.Font.FredokaOne
	l.TextSize = 17
	l.TextWrapped = true
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextColor3 = TINTA
	l.Text = texto
	l.ZIndex = t.ZIndex + 1
	l.Parent = t
	local esc = Instance.new("UIScale")
	esc.Scale = 0.6
	esc.Parent = t
	tw(esc, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
	task.delay(Config.tooltip.duracion, function()
		if t.Parent then
			tw(esc, 0.2, { Scale = 0.7 })
			tw(t, 0.2, { ImageTransparency = 1 })
			tw(l, 0.2, { TextTransparency = 1 })
			task.wait(0.22)
			t:Destroy()
		end
	end)
	return t
end

-- Fila para Ajustes / Perfil: tablón (9-slice) + icono + texto + interruptor SÍ/NO.
function GuiaBoton.fila(padre: Instance, op: any)
	op = op or {}
	local self = { activa = op.activa ~= false }
	local f = Instance.new("ImageButton")
	f.Name = "FilaGuia"
	f.BackgroundTransparency = 1
	f.AutoButtonColor = false
	f.Image = I.filaAjustes
	f.ScaleType = Enum.ScaleType.Slice
	f.SliceCenter = Rect.new(50, 50, 694, 78) -- png/ui/fila_ajustes.png (744×128)
	f.SliceScale = 0.5
	f.Size = op.tamano or UDim2.new(1, 0, 0, 64)
	f.LayoutOrder = op.orden or 0
	f.Parent = padre
	local ic = Instance.new("ImageLabel")
	ic.BackgroundTransparency = 1
	ic.Image = I.icono
	ic.Size = UDim2.fromOffset(40, 40)
	ic.Position = UDim2.new(0, 14, 0.5, -20)
	ic.Parent = f
	local tx = Instance.new("TextLabel")
	tx.BackgroundTransparency = 1
	tx.Position = UDim2.fromOffset(64, 0)
	tx.Size = UDim2.new(1, -170, 1, 0)
	tx.Font = Enum.Font.FredokaOne
	tx.TextSize = 19
	tx.TextXAlignment = Enum.TextXAlignment.Left
	tx.TextColor3 = CREMA
	tx.Text = op.texto or "Guía de giros"
	tx.Parent = f
	local sw = Instance.new("ImageLabel")
	sw.BackgroundTransparency = 1
	sw.Size = UDim2.fromOffset(84, 42)
	sw.AnchorPoint = Vector2.new(1, 0.5)
	sw.Position = UDim2.new(1, -14, 0.5, 0)
	sw.Parent = f
	local function pintar()
		sw.Image = self.activa and I.interruptorSi or I.interruptorNo
	end
	f.Activated:Connect(function()
		if op.alCambiar then
			op.alCambiar(not self.activa)
		else
			self.activa = not self.activa
			pintar()
		end
	end)
	function self:set(activa: boolean)
		self.activa = activa
		pintar()
	end
	self.marco = f
	pintar()
	return self
end

return GuiaBoton
