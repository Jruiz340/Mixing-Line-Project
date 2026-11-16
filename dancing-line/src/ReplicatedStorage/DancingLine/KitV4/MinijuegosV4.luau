--!strict
--[[
	MinijuegosV4  (ModuleScript)  ->  ReplicatedStorage/KitV4/MinijuegosV4                   · Mixing Line · v4 (C)
	Pantallas comunes de los 4 minijuegos: Simón, Baldosas, Laberinto y Pesca.
	Todo lo que se dibuja sale de MinijuegosV4Config (mismos números que los mockups).

	local MJ = require(KitV4.MinijuegosV4)
	-- 1) Cómo se juega  (mejor = nil -> la etiqueta "Tu mejor" no aparece)
	MJ.comoJugar(gui, "Simon", { mejor = "12 rondas" }, { empezar = function() ... end, cerrar = function() ... end })
	-- 2) Cuenta 3-2-1 (llama a alTerminar al acabar)
	MJ.cuenta(gui, "Simon", function() ... end)
	-- 3) Barra superior durante la partida
	local hud = MJ.hud(gui, "Pesca", { salir = function() ... end, recoger = function(apretado: boolean) ... end })
	hud.texto("Valor_Peces", "2")                     -- cualquier id de texto del juego (ver DISENO)
	hud.tiempo(75)                                    -- segundos que dice EL SERVIDOR -> "1:15"
	hud.secuencia({ "circulo", "rombo", "cuadrado" }, 1) -- Simón: formas de la ronda y pasos ya acertados
	hud.vidas(2, 3)                                   -- Simón: corazones llenos / total
	hud.barra(0.4)                                    -- Laberinto: tiempo restante 0..1
	hud.tension(0.52, 0.43, 0.68)                     -- Pesca: aguja y zona dorada (0..1 sobre la pista)
	hud.captura(0.6)                                  -- Pesca: progreso de la captura
	hud.pica(true)                                    -- Pesca: sello "¡PICÓ!" encima (false para quitarlo)
	hud.cerrar()
	-- 4) Resultado (sólo se muestran las etiquetas que el juego manda)
	MJ.resultado(gui, "Simon", { gana = true, rotulo = "Rondas", valor = "12", mejor = "12", record = true, premio = 25 },
		{ otraVez = function() ... end, salir = function() ... end })
	MJ.cerrar()
]]
local KitV4 = script.Parent
local C = require(KitV4:WaitForChild("MinijuegosV4Config")) :: any
local P = require(KitV4:WaitForChild("PantallaV4")) :: any

local MJ = {}
local actual: any = nil
local capa: any = nil
local vivo = 0

local ARTE = { Simon = "arte_tablero_simon", Baldosas = "arte_baldosas", Laberinto = "arte_laberinto", Pesca = "arte_cana_pesca" }
local NOMBRE = { Simon = "Simón", Baldosas = "Baldosas", Laberinto = "Laberinto", Pesca = "Pesca" }

local function mmss(s: number): string
	s = math.max(0, math.floor(s))
	return string.format("%d:%02d", s // 60, s % 60)
end

function MJ.cerrar()
	vivo += 1
	if capa then P.cerrar(capa); capa = nil end
	if actual then P.cerrar(actual); actual = nil end
end

local function abrir(seccion: string, op: any): any
	MJ.cerrar()
	local h = P.abrir(op.gui, C, C[seccion], op)
	actual = h
	return h
end

-- 1 -------------------------------------------------------------- CÓMO SE JUEGA
function MJ.comoJugar(gui: ScreenGui, juego: string, d: any, cb: any)
	local h = abrir("ComoJugar_" .. juego, { gui = gui, blur = true, velo = 0.35, nombre = "MinijuegoComoJugar" })
	d = d or {}
	if d.mejor then
		P.texto(h, "Mejor_Valor", d.mejor)
	else
		P.visible(h, "Mejor", false) -- primera vez: sin marca, sin etiqueta (nada inventado)
	end
	P.alPulsar(h, "Boton_Empezar", function()
		MJ.cerrar()
		if cb.empezar then cb.empezar() end
	end)
	P.alPulsar(h, "Cerrar", function()
		MJ.cerrar()
		if cb.cerrar then cb.cerrar() end
	end)
	return h
end

-- 2 -------------------------------------------------------------- CUENTA 3-2-1
function MJ.cuenta(gui: ScreenGui, juego: string, alTerminar: (() -> ())?)
	local h = abrir("Cuenta", { gui = gui, blur = true, velo = 0.2, nombre = "MinijuegoCuenta" })
	P.texto(h, "Sub", (NOMBRE[juego] or juego) .. " · empieza en un momento")
	local yo = vivo
	task.spawn(function()
		for n = 3, 1, -1 do
			if vivo ~= yo then return end
			P.texto(h, "Numero", tostring(n))
			local num = h.mapa["Numero"]
			if num then
				local esc = num:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
				esc.Parent = num; esc.Scale = 1.35
				game:GetService("TweenService"):Create(esc, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
			end
			task.wait(1)
		end
		if vivo ~= yo then return end
		MJ.cerrar()
		if alTerminar then alTerminar() end
	end)
end

-- 3 -------------------------------------------------------------- BARRA SUPERIOR
function MJ.hud(gui: ScreenGui, juego: string, cb: any): any
	local h = abrir("EnJuego_" .. juego, { gui = gui, blur = false, nombre = "MinijuegoHUD" })
	cb = cb or {}
	P.alPulsar(h, "Boton_Salir", function() if cb.salir then cb.salir() end end)
	local api: any = {}
	function api.texto(id: string, s: string) P.texto(h, id, s) end
	-- (Mixing Line) ocultar piezas y cambiar rótulos fijos de la maqueta por los nuestros
	function api.visible(id: string, v: boolean) P.visible(h, id, v) end
	function api.cambiar(viejo: string, nuevo: string)
		for _, o in h.marco:GetDescendants() do
			if o:IsA("TextLabel") and o.Text == viejo then o.Text = nuevo end
		end
	end
	function api.textoEn(id: string, s: string)
		local o = h.mapa[id]
		if not o then return end
		for _, d in o:GetDescendants() do
			if d:IsA("TextLabel") then d.Text = s; return end
		end
	end
	function api.tiempo(seg: number)
		P.texto(h, "Valor_Tiempo", mmss(seg))
	end
	function api.barra(frac: number) P.barra(h, "Tiempo", frac) end
	-- Simón: pips con forma + color (nunca sólo color)
	function api.secuencia(formas: { string }, hechos: number)
		for i = 1, 7 do
			local id = "Pip_" .. i
			local f = formas[i]
			P.visible(h, id, f ~= nil)
			if f then P.imagen(h, id, "pad_" .. f .. (i <= hechos and "_luz" or "")) end
		end
		P.texto(h, "Valor_Ronda", tostring(#formas))
	end
	function api.vidas(n: number, total: number)
		for i = 1, 3 do
			P.visible(h, "Vida_" .. i, i <= total)
			P.imagen(h, "Vida_" .. i, i <= n and "corazon" or "corazon_vacio")
		end
	end
	function api.turno(miTurno: boolean)
		P.visible(h, "Turno", miTurno)
		P.texto(h, "Pista", miTurno and "Pisa los pads en el mismo orden" or "Mira la secuencia")
	end
	-- Pesca
	local pista, aguja, zona = h.mapa["Tension"], h.mapa["Tension_Aguja"], h.mapa["Tension_Zona"]
	function api.tension(frac: number, zIni: number, zFin: number)
		if not (pista and aguja and zona) then return end
		local x0, w = pista.Position.X.Offset, pista.Size.X.Offset
		aguja.Position = UDim2.fromOffset(x0 + w * math.clamp(frac, 0, 1) - aguja.Size.X.Offset / 2, aguja.Position.Y.Offset)
		zona.Position = UDim2.fromOffset(x0 + w * zIni, zona.Position.Y.Offset)
		zona.Size = UDim2.fromOffset(w * math.max(0, zFin - zIni), zona.Size.Y.Offset)
	end
	function api.captura(frac: number)
		P.texto(h, "Captura_Valor", string.format("Captura %d %%", math.floor(frac * 100 + 0.5)))
	end
	function api.pica(si: boolean)
		if capa then P.cerrar(capa); capa = nil end
		P.imagen(h, "Boton_Recoger", si and "boton_disco_sel" or "boton_disco")
		P.texto(h, "Estado", si and "¡Picó!" or "Anzuelo listo")
		if si then capa = P.abrir(gui, C, C.Pica_Capa, { blur = false, nombre = "MinijuegoPica" }) end
	end
	local rec = h.mapa["Boton_Recoger"]
	if rec and cb.recoger then
		rec.InputBegan:Connect(function(i: InputObject)
			if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then cb.recoger(true) end
		end)
		rec.InputEnded:Connect(function(i: InputObject)
			if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then cb.recoger(false) end
		end)
	end
	function api.cerrar() MJ.cerrar() end
	return api
end

-- 4 -------------------------------------------------------------- GANAR / PERDER
function MJ.resultado(gui: ScreenGui, juego: string, d: any, cb: any)
	local h = abrir(d.gana and "Ganar" or "Perder", { gui = gui, blur = true, velo = 0.4, nombre = "MinijuegoResultado" })
	P.imagen(h, "Arte_Juego", ARTE[juego] or ARTE.Simon)
	P.texto(h, "Resumen", d.resumen or (NOMBRE[juego] or juego))
	P.texto(h, "Puntos_Rotulo", string.upper(d.rotulo or "Puntos"))
	P.texto(h, "Puntos_Valor", tostring(d.valor or ""))
	if d.mejor then P.texto(h, "Mejor_Valor", tostring(d.mejor)) else P.visible(h, "Mejor", false); P.visible(h, "Mejor_Cuerda", false) end
	P.visible(h, "Sello_Record", d.record == true)
	if d.premio and d.premio > 0 then P.texto(h, "Premio_Valor", "+" .. tostring(d.premio)) else P.visible(h, "Premio", false) end
	P.alPulsar(h, "Boton_OtraVez", function()
		MJ.cerrar()
		if cb.otraVez then cb.otraVez() end
	end)
	P.alPulsar(h, "Boton_Salir", function()
		MJ.cerrar()
		if cb.salir then cb.salir() end
	end)
	return h
end

return MJ
