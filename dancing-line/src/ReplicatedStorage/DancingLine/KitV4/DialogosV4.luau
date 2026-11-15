--!strict
--[[
	DialogosV4  (ModuleScript)  ->  ReplicatedStorage/KitV4/DialogosV4                       · Mixing Line · v4 (G)
	Caja de diálogo con retrato (Coda, Lira, la Línea), placa de nombre, texto a máquina e indicador de seguir;
	subtítulos de cine con franjas; tarjeta de capítulo.

	local D = require(KitV4.DialogosV4)
	D.secuencia(gui, {
		{ quien = "coda", texto = "¡Bienvenido a la orquesta!" },
		{ quien = "lira", texto = "Yo te marco el ritmo.", lado = "der", alegre = true },
		{ quien = "linea", texto = "¡Sígueme!", alegre = true },
	}, function() print("fin") end)
	D.cine(gui, "coda", "Hace mucho, la música llenaba todo el valle…", 3)   -- segundos en pantalla
	D.capitulo(gui, 1, "La línea despierta", "Coda necesita una nueva orquesta", 2.5)
	D.cerrar()
	Tocar la caja: si el texto aún se escribe, se completa; si ya está, pasa a la siguiente. "Saltar" termina la secuencia.
]]
local KitV4 = script.Parent
local C = require(KitV4:WaitForChild("DialogosV4Config")) :: any
local P = require(KitV4:WaitForChild("PantallaV4")) :: any

local D = {}
local actual: any = nil
local vivo = 0
local ROMANOS = { "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X" }

function D.cerrar()
	vivo += 1
	if actual then P.cerrar(actual); actual = nil end
end

local function abrir(gui: ScreenGui, sec: string, op: any): any
	if actual then P.cerrar(actual) end
	actual = P.abrir(gui, C, C[sec], op)
	return actual
end

-- muestra UNA línea; llama a listo() cuando el jugador pide la siguiente; saltar() si pulsa Saltar
local function linea(gui: ScreenGui, l: any, listo: () -> (), saltar: () -> ())
	local lado = l.lado or "izq"
	local sec = l.quien == "linea" and lado == "izq" and "Dialogo_Linea" or (lado == "der" and "Dialogo_Der" or "Dialogo_Izq")
	local h = abrir(gui, sec, { blur = false, nombre = "DialogoV4", entrada = actual == nil })
	local per = C.Datos.Personajes[l.quien] or C.Datos.Personajes.coda
	P.imagen(h, "Retrato_Arte", l.alegre and per.alegre or per.retrato)
	P.texto(h, "Nombre", per.nombre)
	P.texto(h, "Rol", per.rol)
	-- un solo TextLabel con ajuste de línea para todo el texto
	P.visible(h, "Texto_L2", false)
	P.visible(h, "Texto_L3", false)
	local t = h.mapa["Texto"] :: TextLabel?
	local area = C.Datos.AreaTexto[lado]
	if t and area then
		t.Position = UDim2.fromOffset(area[1], area[2])
		t.Size = UDim2.fromOffset(area[3], area[4])
		t.TextWrapped = true
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.TextYAlignment = Enum.TextYAlignment.Top
		t.Text = l.texto
		t.MaxVisibleGraphemes = 0
	end
	local sig = h.mapa["Siguiente"]
	if sig then sig.Visible = false end
	local total = utf8.len(l.texto) or #l.texto
	local escrito = false
	local yo = vivo
	task.spawn(function()
		local vel = C.Datos.Velocidad or 40
		local n = 0
		while n < total and vivo == yo and not escrito do
			n += 1
			if t then t.MaxVisibleGraphemes = n end
			task.wait(1 / vel)
		end
		escrito = true
		if t then t.MaxVisibleGraphemes = -1 end
		if sig then sig.Visible = true end
	end)
	local function tocar()
		if vivo ~= yo then return end
		if not escrito then
			escrito = true
			if t then t.MaxVisibleGraphemes = -1 end
			if sig then sig.Visible = true end
		else
			vivo += 1
			listo()
		end
	end
	P.alPulsar(h, "Boton_Caja", tocar)
	P.alPulsar(h, "Siguiente", tocar)
	P.alPulsar(h, "Boton_Saltar", function() vivo += 1; saltar() end)
end

function D.secuencia(gui: ScreenGui, lineas: { any }, alTerminar: (() -> ())?)
	local i = 0
	local function fin()
		D.cerrar()
		if alTerminar then alTerminar() end
	end
	local function siguiente()
		i += 1
		if i > #lineas then fin() return end
		linea(gui, lineas[i], siguiente, fin)
	end
	siguiente()
end

function D.cine(gui: ScreenGui, quien: string, texto: string, segundos: number?, alSaltar: (() -> ())?)
	local h = abrir(gui, "Cine", { blur = false, nombre = "CineV4" })
	local per = C.Datos.Personajes[quien]
	P.texto(h, "Sub_Nombre", per and string.upper(per.nombre) or "")
	P.texto(h, "Subtitulo", texto)
	P.alPulsar(h, "Boton_Saltar", function() D.cerrar(); if alSaltar then alSaltar() end end)
	if segundos then
		local yo = vivo
		task.delay(segundos, function() if vivo == yo then D.cerrar() end end)
	end
end

function D.capitulo(gui: ScreenGui, n: number, nombre: string, sub: string?, segundos: number?)
	local h = abrir(gui, "Capitulo", { blur = true, velo = 0.6, nombre = "CapituloV4" })
	P.texto(h, "Cinta", "CAPÍTULO " .. tostring(n))
	P.texto(h, "Titulo", nombre)
	P.texto(h, "Sub", sub or "")
	-- el numeral romano va dentro del grupo del sello (texto hijo sin id): se cambia buscando el TextLabel
	local sello = h.mapa["Sello"]
	if sello then
		for _, o in sello:GetDescendants() do
			if o:IsA("TextLabel") then o.Text = ROMANOS[n] or tostring(n) end
		end
	end
	local yo = vivo
	task.delay(segundos or 2.5, function() if vivo == yo then D.cerrar() end end)
end

return D
