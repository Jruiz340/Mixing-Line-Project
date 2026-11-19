--!strict
--[[
	BurbujasDialogo (ModuleScript, CLIENTE)  ->  ReplicatedStorage/Animales/BurbujasDialogo          · Mixing Line
	Burbujas de diálogo sobre la cabeza de la novia y sobre cada mariquita (BillboardGui + PNG @2x de burbujas/png).

	  local Burbujas = require(ReplicatedStorage.Animales.BurbujasDialogo)
	  Burbujas.decir(objetivo, "¡Hola, mi amor!")                               -- objetivo: Model (usa su "cabeza") o una Part
	  Burbujas.decir(objetivo, "¡¡QUÉ BONITO!!", { tipo = "grito" })
	  Burbujas.decir(objetivo, "Mmm… ¿y si me esponjo el afro?", { tipo = "pensamiento" })
	  Burbujas.emote(objetivo, "corazon")                                     -- corazon | nota | exclamacion | pregunta | zzz
	  Burbujas.escribiendo(objetivo, 1.5)                                     -- "…" hasta que llegue la siguiente frase
	  Burbujas.callar(objetivo)

	opciones = { tipo = "dialogo"|"pensamiento"|"grito"|"emote"|"escribiendo", estilo = "novia"|"mariquita" (auto: partes "mq*"),
	             lado = "izq"|"der" (lado de la cola), duracion = s tras terminar de escribir, velocidad = letras/s,
	             icono = "corazon"…, alTerminar = function() end }
	Cada objetivo tiene su propia cola: las frases salen una tras otra (escribe → espera → se oculta → la siguiente).
	Animación: aparece con "pop" (UIScale con rebote) + aplastar/estirar, escribe letra a letra (MaxVisibleGraphemes,
	pausas en . , ! ?), se ajusta al texto (TextService) y se oculta sola.
	IMÁGENES: sube los PNG de burbujas/png y pega los rbxassetid en Burbujas.IMAGENES (o usa Burbujas.configurar{…}).
]]
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")

local Burbujas = {}

Burbujas.IMAGENES = {
	-- (Mixing Line, 18/11/2026) subidas al place
	dialogo = "rbxassetid://99926584338471", -- burbuja_dialogo.png
	dialogo_der = "rbxassetid://129498575130975", -- burbuja_dialogo_der.png
	pensamiento = "rbxassetid://80562221754197", -- burbuja_pensamiento.png
	grito = "rbxassetid://120637704370106", -- burbuja_grito.png
	emote = "rbxassetid://109175005580714", -- burbuja_emote.png
	escribiendo = "rbxassetid://93996158231611", -- burbuja_escribiendo.png
	punto = "rbxassetid://76759948456847", -- burbuja_punto.png
	mq = "rbxassetid://107728516117662", -- mq_burbuja.png
	mq_redonda = "rbxassetid://77778931196424", -- mq_burbuja_redonda.png
	ic_corazon = "rbxassetid://70371716484359",
	ic_nota = "rbxassetid://91729684126132",
	ic_exclamacion = "rbxassetid://94137069257502",
	ic_pregunta = "rbxassetid://114322033546574",
	ic_zzz = "rbxassetid://137043710295077",
}

-- medidas de los PNG (@2x) y SliceCenter (px de la imagen). Se dibujan a la mitad (SliceScale 0.5 / tamaños en px @1x).
local PNG = {
	dialogo = { w = 420, h = 232, slice = Rect.new(124, 70, 350, 130), cola = 58 },
	dialogo_der = { w = 420, h = 232, slice = Rect.new(70, 70, 296, 130), cola = 362 },
	escribiendo = { w = 200, h = 150, slice = Rect.new(98, 54, 146, 72), cola = 46 },
	mq = { w = 220, h = 146, slice = Rect.new(88, 52, 168, 74), cola = 40 },
	pensamiento = { w = 540, h = 330, cola = 103 },
	grito = { w = 540, h = 340, cola = 154 },
	emote = { w = 174, h = 200, cola = 53 },
	mq_redonda = { w = 128, h = 148, cola = 39 },
}

-- estilos: tamaños en px de pantalla (@1x)
Burbujas.ESTILOS = {
	novia = {
		fuente = Enum.Font.FredokaOne, tam = 22, color = Color3.fromHex("#3A2618"), anchoMax = 260,
		pad = { izq = 20, der = 20, arr = 16, aba = 34 }, minW = 100, minH = 86,
		imagen = "dialogo", emote = "emote", alto = 2.5, -- studs sobre el pivote de la cabeza (por encima del afro)
		velocidad = 34, escala = 1,
	},
	mariquita = {
		fuente = Enum.Font.FredokaOne, tam = 16, color = Color3.fromHex("#3A2618"), anchoMax = 150,
		pad = { izq = 14, der = 30, arr = 12, aba = 24 }, minW = 72, minH = 62,
		imagen = "mq", emote = "mq_redonda", alto = nil, -- se calcula con el tamaño de la mariquita
		velocidad = 26, escala = 0.85,
	},
}
Burbujas.DISTANCIA_MAX = 70
Burbujas.SIEMPRE_ENCIMA = false

function Burbujas.configurar(ids: { [string]: string })
	for k, v in ids do
		Burbujas.IMAGENES[k] = v
	end
end

------------------------------------------------------------------ utilidades
local function tween(o: Instance, t: number, props: { [string]: any }, estilo: Enum.EasingStyle?, dir: Enum.EasingDirection?): Tween
	local tw = TweenService:Create(o, TweenInfo.new(t, estilo or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local function resolverAncla(objetivo: Instance): (BasePart?, string)
	if objetivo:IsA("BasePart") then
		return objetivo, if objetivo.Name:sub(1, 2) == "mq" then "mariquita" else "novia"
	end
	if objetivo:IsA("Model") then
		local cab = objetivo:FindFirstChild("cabeza", true)
		if cab and cab:IsA("BasePart") then return cab, "novia" end
		return objetivo.PrimaryPart, "novia"
	end
	return nil, "novia"
end

-- estado por ancla
type Linea = { texto: string, op: any }
type Estado = { gui: BillboardGui, cola: { Linea }, ocupado: boolean, actual: Frame?, cancelar: boolean, estilo: string }
local estados: { [BasePart]: Estado } = {}

local function crearGui(ancla: BasePart, estilo: string): BillboardGui
	local E = Burbujas.ESTILOS[estilo]
	local g = Instance.new("BillboardGui")
	g.Name = "Burbuja"
	g.Adornee = ancla
	g.AlwaysOnTop = Burbujas.SIEMPRE_ENCIMA
	g.LightInfluence = 0
	g.MaxDistance = Burbujas.DISTANCIA_MAX
	g.ResetOnSpawn = false
	g.ClipsDescendants = false
	local alto = E.alto or (ancla.Size.Y * 1.4 + 0.15)
	g.StudsOffsetWorldSpace = Vector3.new(0, alto, 0)
	g.Size = UDim2.fromOffset(10, 10)
	g.Parent = ancla
	return g
end

local function estadoDe(objetivo: Instance, estiloForzado: string?): (Estado?, BasePart?)
	local ancla, auto = resolverAncla(objetivo)
	if not ancla then return nil, nil end
	local st = estados[ancla]
	if not st or not st.gui.Parent then
		local estilo = estiloForzado or auto
		st = { gui = crearGui(ancla, estilo), cola = {}, ocupado = false, actual = nil, cancelar = false, estilo = estilo }
		estados[ancla] = st
		ancla.Destroying:Connect(function()
			estados[ancla] = nil
		end)
	end
	return st, ancla
end

------------------------------------------------------------------ construcción de una burbuja
-- devuelve el Frame raíz (con UIScale) y el TextLabel (o nil)
local function construir(st: Estado, texto: string, op: any): (Frame, TextLabel?, number)
	local E = Burbujas.ESTILOS[op.estilo or st.estilo]
	local tipo = op.tipo or "dialogo"
	local esMq = (op.estilo or st.estilo) == "mariquita"
	local nombreImg: string
	if tipo == "emote" then
		nombreImg = E.emote
	elseif tipo == "escribiendo" then
		nombreImg = esMq and "mq" or "escribiendo"
	elseif tipo == "pensamiento" or tipo == "grito" then
		nombreImg = esMq and "mq" or tipo
	else
		nombreImg = E.imagen
		if not esMq and op.lado == "der" then nombreImg = "dialogo_der" end
	end
	local info = PNG[nombreImg]
	local esc = E.escala
	local w: number, h: number = 0, 0
	local tam = E.tam
	if tipo == "grito" and not esMq then tam = math.floor(E.tam * 1.15) end
	if info.slice then
		if tipo == "escribiendo" then
			w, h = (esMq and 76 or 100), (esMq and 62 or 75)
		else
			local caja = TextService:GetTextSize(texto, tam, E.fuente, Vector2.new(E.anchoMax, 1000))
			w = math.max(E.minW, math.ceil(caja.X) + E.pad.izq + E.pad.der)
			h = math.max(E.minH, math.ceil(caja.Y) + E.pad.arr + E.pad.aba)
		end
	else
		w, h = info.w / 2 * esc, info.h / 2 * esc
	end
	-- el BillboardGui mide lo que la burbuja; la punta de la cola queda sobre el ancla
	local g = st.gui
	g.Size = UDim2.fromOffset(w, h)
	local colaX = info.slice and (if info.cola > info.w / 2 then w - (info.w - info.cola) / 2 else info.cola / 2) or info.cola / 2 * esc
	g.SizeOffset = Vector2.new(0.5 - colaX / w, 0.5)

	local raiz = Instance.new("Frame")
	raiz.Name = "Raiz"
	raiz.BackgroundTransparency = 1
	raiz.AnchorPoint = Vector2.new(colaX / w, 1) -- escala/aplasta desde la punta de la cola
	raiz.Position = UDim2.fromScale(colaX / w, 1)
	raiz.Size = UDim2.fromScale(1, 1)
	local uis = Instance.new("UIScale")
	uis.Scale = 0
	uis.Parent = raiz
	local fondo = Instance.new("ImageLabel")
	fondo.Name = "Fondo"
	fondo.BackgroundTransparency = 1
	fondo.Size = UDim2.fromScale(1, 1)
	fondo.Image = Burbujas.IMAGENES[nombreImg] or ""
	if info.slice then
		fondo.ScaleType = Enum.ScaleType.Slice
		fondo.SliceCenter = info.slice
		fondo.SliceScale = 0.5
	else
		fondo.ScaleType = Enum.ScaleType.Fit
	end
	fondo.Parent = raiz

	local etiqueta: TextLabel? = nil
	if tipo == "emote" then
		local ic = Instance.new("ImageLabel")
		ic.Name = "Icono"
		ic.BackgroundTransparency = 1
		ic.AnchorPoint = Vector2.new(0.5, 0.5)
		ic.Position = UDim2.fromScale(0.5, (info.w / 2) / info.h)
		ic.Size = UDim2.fromScale(0.56, 0.56 * info.w / info.h)
		ic.Image = Burbujas.IMAGENES["ic_" .. (op.icono or "corazon")] or ""
		ic.Parent = raiz
		-- latido suave del icono
		task.spawn(function()
			while ic.Parent do
				tween(ic, 0.35, { Size = UDim2.fromScale(0.62, 0.62 * info.w / info.h) }, Enum.EasingStyle.Sine)
				task.wait(0.35)
				tween(ic, 0.35, { Size = UDim2.fromScale(0.56, 0.56 * info.w / info.h) }, Enum.EasingStyle.Sine)
				task.wait(0.55)
			end
		end)
	elseif tipo == "escribiendo" then
		for k = 1, 3 do
			local p = Instance.new("ImageLabel")
			p.Name = "Punto" .. k
			p.BackgroundTransparency = 1
			p.Image = Burbujas.IMAGENES.punto or ""
			p.AnchorPoint = Vector2.new(0.5, 0.5)
			local s = esMq and 9 or 12
			p.Size = UDim2.fromOffset(s, s)
			local y0 = (h - (esMq and 24 or 30)) * 0.48
			p.Position = UDim2.new(0.5, (k - 2) * (esMq and 13 or 18) - (esMq and 6 or 0), 0, y0)
			p.Parent = raiz
			task.spawn(function()
				task.wait((k - 1) * 0.14)
				while p.Parent do
					tween(p, 0.22, { Position = UDim2.new(0.5, (k - 2) * (esMq and 13 or 18) - (esMq and 6 or 0), 0, y0 - 5) }, Enum.EasingStyle.Sine)
					task.wait(0.22)
					tween(p, 0.22, { Position = UDim2.new(0.5, (k - 2) * (esMq and 13 or 18) - (esMq and 6 or 0), 0, y0) }, Enum.EasingStyle.Sine)
					task.wait(0.5)
				end
			end)
		end
	else
		local t = Instance.new("TextLabel")
		t.Name = "Texto"
		t.BackgroundTransparency = 1
		t.Font = E.fuente
		t.TextSize = tam
		t.TextColor3 = E.color
		t.TextWrapped = true
		t.Text = texto
		t.MaxVisibleGraphemes = 0
		if info.slice then
			t.Position = UDim2.fromOffset(E.pad.izq, E.pad.arr)
			t.Size = UDim2.new(1, -(E.pad.izq + E.pad.der), 1, -(E.pad.arr + E.pad.aba))
			if not esMq and op.lado == "der" then t.Position = UDim2.fromOffset(E.pad.der, E.pad.arr) end
		else -- nube / estallido: texto en la zona central
			t.Position = UDim2.fromScale(0.2, 0.2)
			t.Size = UDim2.fromScale(0.6, tipo == "pensamiento" and 0.42 or 0.5)
			t.TextScaled = true
			local lim = Instance.new("UITextSizeConstraint")
			lim.MaxTextSize = tam
			lim.Parent = t
		end
		t.Parent = raiz
		etiqueta = t
	end
	raiz.Parent = g
	return raiz, etiqueta, E.velocidad
end

------------------------------------------------------------------ animaciones
local function aparecer(raiz: Frame, tipo: string)
	local uis = raiz:FindFirstChildOfClass("UIScale") :: UIScale
	tween(uis, 0.32, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	-- aplastar y estirar: ancha y bajita -> alta y fina -> normal
	raiz.Size = UDim2.fromScale(1.18, 0.78)
	task.delay(0.06, function()
		tween(raiz, 0.12, { Size = UDim2.fromScale(0.92, 1.1) }, Enum.EasingStyle.Quad)
		task.wait(0.12)
		tween(raiz, 0.22, { Size = UDim2.fromScale(1, 1) }, Enum.EasingStyle.Back)
	end)
	if tipo == "grito" then -- temblorcito
		task.delay(0.3, function()
			for k = 1, 4 do
				raiz.Rotation = (k % 2 == 0) and 3 or -3
				task.wait(0.04)
			end
			raiz.Rotation = 0
		end)
	end
end

local function ocultar(raiz: Frame)
	local uis = raiz:FindFirstChildOfClass("UIScale") :: UIScale
	tween(uis, 0.18, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
	task.delay(0.2, function()
		raiz:Destroy()
	end)
end

local PAUSAS = { ["."] = 0.22, [","] = 0.1, ["!"] = 0.2, ["?"] = 0.2, ["…"] = 0.3 }

local function escribir(st: Estado, t: TextLabel, velocidad: number, op: any?)
	local n = utf8.len(t.Text) or #t.Text
	local i = 0
	local alLetra = op and op.alLetra -- (sonidos) por letra: GolemSonidos pone aquí el balbuceo
	for _, cp in utf8.codes(t.Text) do
		if st.cancelar then break end
		i += 1
		t.MaxVisibleGraphemes = i
		local ch = utf8.char(cp)
		if alLetra then task.spawn(alLetra, i, ch) end
		task.wait(1 / velocidad + (PAUSAS[ch] or 0))
	end
	t.MaxVisibleGraphemes = -1
	if op and op.alTerminarEscribir then task.spawn(op.alTerminarEscribir) end
	return n
end

local procesar: (st: Estado) -> ()
procesar = function(st: Estado)
	if st.ocupado then return end
	local linea = table.remove(st.cola, 1)
	if not linea then return end
	st.ocupado = true
	st.cancelar = false
	local op = linea.op
	local tipo = op.tipo or "dialogo"
	local raiz, t, vel = construir(st, linea.texto, op)
	st.actual = raiz
	aparecer(raiz, tipo)
	task.spawn(function()
		task.wait(0.15)
		local n = 0
		if t then n = escribir(st, t, op.velocidad or vel, op) end
		local espera = op.duracion
		if not espera then
			if tipo == "escribiendo" then espera = 1.2
			elseif tipo == "emote" then espera = 1.6
			else espera = 1.1 + 0.045 * n end
		end
		local t0 = os.clock()
		while os.clock() - t0 < espera and not st.cancelar do
			-- "escribiendo…" se corta en cuanto llega la siguiente frase
			if tipo == "escribiendo" and #st.cola > 0 then break end
			task.wait(0.05)
		end
		ocultar(raiz)
		st.actual = nil
		if op.alTerminar then task.spawn(op.alTerminar) end
		task.wait(0.22)
		st.ocupado = false
		procesar(st)
	end)
end

------------------------------------------------------------------ API
function Burbujas.decir(objetivo: Instance, texto: string, opciones: any?)
	local op = opciones or {}
	local st = estadoDe(objetivo, op.estilo)
	if not st then return end
	table.insert(st.cola, { texto = texto, op = op })
	procesar(st)
end

function Burbujas.emote(objetivo: Instance, icono: string, opciones: any?)
	local op = table.clone(opciones or {})
	op.tipo = "emote"
	op.icono = icono
	Burbujas.decir(objetivo, "", op)
end

function Burbujas.escribiendo(objetivo: Instance, segundos: number?, opciones: any?)
	local op = table.clone(opciones or {})
	op.tipo = "escribiendo"
	op.duracion = segundos or 1.2
	Burbujas.decir(objetivo, "", op)
end

function Burbujas.callar(objetivo: Instance)
	local ancla = resolverAncla(objetivo)
	local st = ancla and estados[ancla]
	if st then
		table.clear(st.cola)
		st.cancelar = true
	end
end

Burbujas.SOPORTA_AL_LETRA = true -- (sonidos) GolemSonidos sabe que hay op.alLetra

return Burbujas
