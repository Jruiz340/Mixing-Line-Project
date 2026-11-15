--!strict
--[[
	DiarioV4  (ModuleScript)  ->  ReplicatedStorage/KitV4/DiarioV4                             · Mixing Line · v4 (E)
	Sustituye lobbyUI.openDaily.

	local Diario = require(KitV4.DiarioV4)
	Diario.abrir(gui, {
		desafio = { nivel = "Primera Luz", n = "Nivel 1", regla = "SIN GUÍA", premio = 100, mejor = "31 ms" },  -- mejor = nil -> "—"
		top = { { nombre = "Mia_gr", marca = "28 ms" }, ... },  -- top 5 de HOY (servidor)
		yo = "Atheus",
		racha = 3,                 -- días ya abiertos en la racha actual (0..6)
		cofreListo = true,         -- ¿puede abrir el cofre hoy?
		finDelDia = 1763269200,    -- os.time() del próximo reinicio, calculado en el SERVIDOR
	}, { jugar = function() end, abrirCofre = function() end, cerrar = function() end, nuevoDia = function() end })
	Diario.cerrar()
]]
local KitV4 = script.Parent
local C = require(KitV4:WaitForChild("DiarioV4Config")) :: any
local P = require(KitV4:WaitForChild("PantallaV4")) :: any

local Diario = {}
local actual: any = nil
local vivo = 0

local function hhmmss(s: number): string
	s = math.max(0, math.floor(s))
	return string.format("%02d:%02d:%02d", s // 3600, (s % 3600) // 60, s % 60)
end
local function corto(n: string): string
	if utf8.len(n) and (utf8.len(n) :: number) > 13 then
		return n:sub(1, (utf8.offset(n, 13) :: number) - 1) .. "…"
	end
	return n
end

function Diario.cerrar()
	vivo += 1
	if actual then P.cerrar(actual); actual = nil end
end

function Diario.abrir(gui: ScreenGui, d: any, cb: any)
	Diario.cerrar()
	local variante = d.cofreListo and "CofreListo" or "Desafio"
	local h = P.abrir(gui, C, C.Pantallas[variante], { blur = true, velo = 0.3, nombre = "DiarioV4" })
	actual = h
	local de = d.desafio or {}
	P.texto(h, "Desafio_Rotulo", "DESAFÍO DE HOY · " .. string.upper(de.n or ""))
	P.texto(h, "Desafio_Nivel", de.nivel or "")
	P.texto(h, "Regla_Texto", de.regla or "")
	-- (Mixing Line) la regla cabe en el sello aunque sea más larga que "SIN GUÍA"
	local rt = h.mapa.Regla_Texto
	if rt and rt:IsA("TextLabel") then
		rt.TextScaled = true
		rt.TextWrapped = true
	end
	P.texto(h, "Desafio_Premio", "+" .. tostring(de.premio or 0))
	P.texto(h, "Desafio_Mejor", de.mejor or "—")
	for i = 1, 5 do
		local fila = (d.top or {})[i]
		P.texto(h, "Top_" .. i .. "_Nombre", fila and corto(fila.nombre) or "—")
		P.texto(h, "Top_" .. i .. "_Marca", fila and fila.marca or "")
	end
	-- racha: sello verde en los días hechos, la etiqueta de hoy a opacidad completa
	local racha = d.racha or 0
	for i = 1, 6 do
		local hecho = i <= racha
		local hoy = d.cofreListo and i == racha + 1
		local et, se = h.mapa["Dia_" .. i .. "_Etiqueta"], h.mapa["Dia_" .. i .. "_Hecho"]
		if et then et.ImageTransparency = (hecho or hoy) and 0 or 0.4 end
		if se then se.ImageTransparency = hecho and 0.1 or 1 end
	end
	-- (Mixing Line) lo que da de verdad cada día del cofre (Daily.CHEST) y el 7.º
	if d.regalos then
		for i = 1, 6 do
			local et = h.mapa["Dia_" .. i .. "_Etiqueta"]
			local grupo = et and et.Parent
			if grupo then
				for _, t in grupo:GetDescendants() do
					if t:IsA("TextLabel") and t.Text:sub(1, 1) == "+" then
						t.Text = "+" .. tostring(d.regalos[i] or 0)
					end
				end
			end
		end
		local d7 = h.mapa.Dia_7
		if d7 then
			for _, t in d7:GetDescendants() do
				if t:IsA("TextLabel") and t.Text:find("corazones") then
					t.Text = string.format("+%d", d.regalos[7] or 0) -- los 3 corazones ya van dibujados
				end
			end
		end
	end
	if d.cofreListo then
		P.texto(h, "Cofre_Estado", string.format("Día %d listo para abrir", racha + 1))
	else
		P.texto(h, "Cofre_Estado", string.format("Racha: %d %s", racha, racha == 1 and "día" or "días"))
	end
	P.alPulsar(h, "Boton_Jugar", function() if cb.jugar then cb.jugar() end end)
	P.alPulsar(h, "Boton_AbrirCofre", function() if cb.abrirCofre then cb.abrirCofre() end end)
	P.alPulsar(h, "Cerrar", function()
		Diario.cerrar()
		if cb.cerrar then cb.cerrar() end
	end)
	-- cuenta atrás REAL hasta el próximo reinicio
	local yo = vivo
	task.spawn(function()
		while vivo == yo do
			local faltan = (d.finDelDia or os.time()) - os.time()
			P.texto(h, "CuentaAtras", hhmmss(faltan))
			if faltan <= 0 then
				if cb.nuevoDia then cb.nuevoDia() end
				break
			end
			task.wait(1)
		end
	end)
end

return Diario
