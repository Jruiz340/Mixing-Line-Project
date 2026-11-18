--!strict
--[[
	ResultadosV4  (ModuleScript)  ->  ReplicatedStorage/KitV4/ResultadosV4                     · Mixing Line · v4 (A)
	Fin de nivel + pausa. Lo llaman PlayScreens.luau (al terminar o morir) y LineClient (botón de pausa).

	local R = require(KitV4.ResultadosV4)
	R.mostrar(playerGui.Pantallas, {
		nivel = "Nivel 1 · Primera Luz", pct = 64, coronas = 1, diamantes = 6, ms = 42, notas = 20,
		record = false, recordPrevio = "30 ms",
		bandera = 50,          -- % del punto de control alcanzado (nil = no hay -> no se ofrece Continuar)
		coste = 1, corazones = 10,   -- coste REAL de continuar y corazones del jugador
	}, function(accion) ... end)  -- accion: "Reintentar" | "Continuar" | "Siguiente" | "Menu"
	R.pausa(gui, { nivel=..., pct=38, guia=true, musica=0.7 }, function(accion, valor) ... end)
	   -- accion: "Reanudar" | "Reiniciar" | "Salir" | "Guia"(bool) | "Musica"(0..1)
	R.cerrar()
	Variante automática: pct < 100 -> Caida · pct = 100 y 10/10 diamantes -> Perfecto · si no -> Completado.
]]
local UserInputService = game:GetService("UserInputService")
local KitV4 = script.Parent
local C = require(KitV4:WaitForChild("ResultadosV4Config")) :: any
local P = require(KitV4:WaitForChild("PantallaV4")) :: any

local K = require(KitV4:WaitForChild("Kit3")) :: any
local function K_tween(o: Instance, props: any) K.tween(o, "soltar", props) end
local R = {}
local actual: any = nil

function R.cerrar()
	if actual then P.cerrar(actual); actual = nil end
end

function R.mostrar(gui: ScreenGui, d: any, alElegir: (string) -> ())
	R.cerrar()
	local lleno = (d.pct or 0) >= 100
	-- (Mixing Line) cada nivel tiene sus diamantes (d.total), no siempre 10
	local total = d.total or 10
	local variante = (not lleno and "Caida") or (total > 0 and (d.diamantes or 0) >= total and "Perfecto") or "Completado"
	local h = P.abrir(gui, C, C.Resultados[variante], { blur = true, velo = C.VeloTransparencia, nombre = "ResultadosV4" })
	-- (tipografía v5) el latón solo para lo que es premio o récord
	if variante == "Perfecto" or d.record then
		pcall(function()
			require(script.Parent:WaitForChild("BitmapText")).reestilo(h.marco, "laton")
		end)
	end
	actual = h
	P.texto(h, "Nivel", string.upper(d.nivel or ""))
	P.texto(h, "Porcentaje", tostring(math.floor(d.pct or 0)) .. " %")
	P.barra(h, "Progreso", (d.pct or 0) / 100)
	for i = 1, 3 do P.imagen(h, "Corona_" .. i, i <= (d.coronas or 0) and "corona" or "corona_vacia") end
	P.texto(h, "Dato_Diamantes_Valor", string.format("%d/%d", d.diamantes or 0, total))
	P.texto(h, "Dato_Precision_Valor", d.ms and string.format("%d ms", d.ms) or "—")
	-- (Mixing Line) sin récord previo de verdad no se deja el "récord 30 ms" de la maqueta
	if d.recordPrevio and not d.record then
		P.texto(h, "Dato_Precision_Rotulo", "récord " .. d.recordPrevio)
	else
		P.texto(h, "Dato_Precision_Rotulo", d.record and "¡récord!" or "precisión")
	end
	P.texto(h, "Dato_Notas_Valor", "+" .. tostring(d.notas or 0))
	-- Continuar con corazón: solo si murió, hay punto de control y le alcanza
	if variante == "Caida" then
		local puede = d.bandera ~= nil and (d.corazones or 0) >= (d.coste or 1)
		P.visible(h, "Boton_Continuar", puede)
		P.visible(h, "Continuar_Coste", puede)
		P.texto(h, "Continuar_Coste", string.format("cuesta %d  ·  tienes %d", d.coste or 1, d.corazones or 0))
		if d.bandera and h.mapa.Bandera then
			local b = h.mapa.Bandera
			b.Position = UDim2.fromOffset(760 + 8 + 544 * d.bandera / 100 - 14, b.Position.Y.Offset)
		end
	end
	for _, a in { "Reintentar", "Continuar", "Siguiente", "Menu" } do
		P.alPulsar(h, "Boton_" .. a, function()
			R.cerrar()
			alElegir(a)
		end)
	end
end

function R.pausa(gui: ScreenGui, d: any, alElegir: (string, any?) -> ())
	R.cerrar()
	local h = P.abrir(gui, C, C.Pausa, { blur = true, velo = C.VeloTransparencia, nombre = "PausaV4" })
	actual = h
	P.texto(h, "Nivel", string.upper(d.nivel or ""))
	P.texto(h, "Porcentaje", tostring(math.floor(d.pct or 0)) .. " %")
	P.barra(h, "Progreso", (d.pct or 0) / 100)
	local guia = d.guia ~= false
	local vol = d.musica or 0.7
	local function pintarGuia()
		local x = guia and 1200 or 1132 -- 1130 + 70 / 1130 + 2 (mismos números que el mockup)
		local per, ico, rel = h.mapa.Perilla_Guia, h.mapa.Perilla_Guia_Icono, h.mapa.Relleno_Guia
		if per then K_tween(per, { Position = UDim2.fromOffset(x, per.Position.Y.Offset) }) end
		if ico then
			ico.Image = C.Imagenes[guia and "ic_check" or "ic_cerrar"] or ico.Image
			K_tween(ico, { Position = UDim2.fromOffset(x + 16, ico.Position.Y.Offset) })
		end
		if rel then rel.ImageTransparency = guia and 0 or 1 end
	end
	pintarGuia()
	P.alPulsar(h, "Ajuste_Guia", function()
		guia = not guia
		pintarGuia()
		alElegir("Guia", guia)
	end)
	-- volumen: arrastrar sobre la barra
	local pista = h.mapa.Ajuste_Musica
	local tirador = h.mapa.Ajuste_Musica_Tirador
	local function ponerVol(x: number)
		if not pista then return end
		local a = pista.AbsolutePosition.X
		local w = pista.AbsoluteSize.X
		vol = math.clamp((x - a) / w, 0, 1)
		P.barra(h, "Ajuste_Musica", vol)
		if tirador then tirador.Position = UDim2.fromOffset(880 + 8 + 284 * vol - 28, tirador.Position.Y.Offset) end
		P.texto(h, "Musica_Valor", tostring(math.floor(vol * 100 + 0.5)) .. " %")
		alElegir("Musica", vol)
	end
	local arrastrando = false
	if pista then
		pista.InputBegan:Connect(function(i: InputObject)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				arrastrando = true
				ponerVol(i.Position.X)
			end
		end)
	end
	UserInputService.InputChanged:Connect(function(i: InputObject)
		if arrastrando and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then ponerVol(i.Position.X) end
	end)
	UserInputService.InputEnded:Connect(function(i: InputObject)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then arrastrando = false end
	end)
	for _, a in { "Reanudar", "Reiniciar", "Salir" } do
		P.alPulsar(h, "Boton_" .. a, function()
			R.cerrar()
			alElegir(a)
		end)
	end
	P.barra(h, "Ajuste_Musica", vol)
end

-- HUD: botón de pausa + progreso + diamantes (construye C.HUD y devuelve el mapa)
function R.hud(gui: ScreenGui, alPausar: () -> ())
	local h = P.abrir(gui, C, C.HUD, { nombre = "HUDJuegoV4", entrada = false })
	P.alPulsar(h, "Boton_Pausa", alPausar)
	return h
end

return R
