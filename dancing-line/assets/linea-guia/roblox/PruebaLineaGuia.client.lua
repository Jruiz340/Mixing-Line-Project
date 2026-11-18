--[[
	PruebaLineaGuia (LocalScript)  ->  StarterPlayerScripts          · Mixing Line
	Prueba aislada de la línea guía, sin tocar LineClient: construye la ruta del Tutorial (su `solution` real,
	bpm 100, 7 studs por golpe), unas losas, una línea roja que avanza y la guía encima.

	  MODO = "auto"   : gira solo en cada toque de la solución con un pequeño error al azar (perfectos, buenos y algún fallo)
	  MODO = "manual" : gira con Espacio / clic / toque (como en el juego). Sin muerte: es solo para ver la guía.
	  G = encender/apagar la guía · R = reiniciar · C = continuar desde la mitad (prueba de checkpoint)

	Si existe ReplicatedStorage.DancingLine.Run usa la simulación real (Run.play) con el Tutorial; si no, la de aquí.
]]
local MODO = "auto"

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local carpetaDL = ReplicatedStorage:WaitForChild("DancingLine")
local LineaGuia = require(carpetaDL:WaitForChild("LineaGuia"))
local GuiaBoton = require(carpetaDL:WaitForChild("GuiaBoton"))

local SOLUCION = { 3.6, 6, 8.4, 10.8, 13.2, 14.4, 15.6, 16.8, 18, 19.2, 21.6, 22.8, 24, 25.2, 26.4, 27.6, 28.8, 31.2, 31.8, 32.4, 33, 35.4 }
local VEL = 7 * 100 / 60
local LARGO = 37.4
local ORIGEN = Vector3.new(0, 60, 0) -- en el aire, lejos del lobby

-- Run.rotate del juego
local function rotar(dir, lado)
	if lado < 0 then
		return Vector3.new(dir.Z, 0, -dir.X)
	end
	return Vector3.new(-dir.Z, 0, dir.X)
end

-- Trazo tipo Run (kind/pos/y/t/dir/source) a partir de unos toques
local function simular(toques)
	local pos, dir, lado, t = Vector3.zero, Vector3.new(1, 0, 0), 1, 0
	local path = { { kind = "start", pos = pos, y = 0, t = 0, dir = dir } }
	for _, tt in ipairs(toques) do
		pos += dir * VEL * (tt - t)
		t = tt
		dir = rotar(dir, lado)
		lado = -lado
		table.insert(path, { kind = "turn", source = "tap", pos = pos, y = 0, t = tt, dir = dir })
	end
	return path, pos + dir * VEL * (LARGO - t)
end

local ruta
local okRun, Run = pcall(function()
	return require(carpetaDL:FindFirstChild("Run"))
end)
local path, fin = simular(SOLUCION)
ruta = LineaGuia.rutaDesdeTrazo(path, fin, 0, LARGO)
if okRun and Run and carpetaDL:FindFirstChild("Levels") and carpetaDL:FindFirstChild("World") then
	local okW, ruta2 = pcall(function()
		local World = require(carpetaDL.World)
		local lvl = require(carpetaDL.Levels.Tutorial)
		return LineaGuia.rutaDesdeNivel(Run, World.forRun(lvl, "Tutorial"), lvl.solution, lvl.length)
	end)
	if okW and ruta2 then
		ruta = ruta2
		print("[PruebaLineaGuia] ruta de Run.play (Tutorial real):", #ruta.giros, "giros")
	end
end

-- Mover la ruta al ORIGEN (para no pisar el lobby)
-- (pos lleva Y = 0 como en Run; la altura va en `y`)
local function mover(r)
	local plano = Vector3.new(ORIGEN.X, 0, ORIGEN.Z)
	for _, tr in ipairs(r.tramos) do
		tr.a += plano
		tr.b += plano
		tr.y += ORIGEN.Y
	end
	for _, g in ipairs(r.giros) do
		g.pos += plano
		g.y += ORIGEN.Y
	end
	if r.inicio then
		r.inicio.pos += plano
		r.inicio.y += ORIGEN.Y
	end
end
mover(ruta)

-- Losas bajo cada tramo + la línea
local escena = Instance.new("Folder")
escena.Name = "PruebaLineaGuia"
escena.Parent = workspace
for _, tr in ipairs(ruta.tramos) do
	local p = Instance.new("Part")
	p.Anchored = true
	p.Color = Color3.fromRGB(252, 252, 255)
	p.Material = Enum.Material.SmoothPlastic
	local largo = (tr.b - tr.a).Magnitude + 6
	p.Size = Vector3.new(largo, 1, 6)
	local c = (tr.a + tr.b) / 2
	local centro = Vector3.new(c.X, tr.y - 0.5, c.Z)
	p.CFrame = CFrame.lookAt(centro, centro + tr.dir) * CFrame.Angles(0, math.rad(90), 0)
	p.Parent = escena
end
local linea = Instance.new("Part")
linea.Anchored = true
linea.CanCollide = false
linea.Color = Color3.fromRGB(240, 82, 66)
linea.Material = Enum.Material.SmoothPlastic
linea.Size = Vector3.new(2.8, 2.8, 2.8)
linea.Parent = escena

local guia = LineaGuia.new(workspace, { activa = true, nivel = "Tutorial" }) -- el Tutorial lleva TOCA
guia:construir(ruta, 0)

-- Botón (para ver los estados) y fila de ajustes
local gui = Instance.new("ScreenGui")
gui.Name = "PruebaGuiaUI"
gui.ResetOnSpawn = false
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
local boton
boton = GuiaBoton.crear(gui, {
	activa = guia.activa, posicion = UDim2.new(0, 24, 0.5, -76), tooltip = true,
	alCambiar = function(nueva)
		guia:setActiva(nueva)
		boton:set(nueva)
	end,
})

-- Reloj y "jugador"
local t, corriendo = -1.0, true
local pos, dir, lado = ruta.inicio.pos, Vector3.new(1, 0, 0), 1
local idxToque = 1
local errores = {}
local rng = Random.new(7)
for i = 1, #SOLUCION do
	local r = rng:NextNumber()
	errores[i] = r < 0.6 and rng:NextNumber(-0.04, 0.04) or (r < 0.9 and rng:NextNumber(0.08, 0.16) or 0.35)
end

local function girar(ahora)
	dir = rotar(dir, lado)
	lado = -lado
	guia:alGirar({ t = ahora })
end

local function reiniciar(desde)
	t = desde
	idxToque = 1
	pos, dir, lado = ruta.inicio.pos, Vector3.new(1, 0, 0), 1
	-- avanzar sin efectos hasta `desde`
	local tt = 0
	for i, s in ipairs(SOLUCION) do
		if s < desde then
			pos += dir * VEL * (s - tt)
			tt = s
			dir = rotar(dir, lado)
			lado = -lado
			idxToque = i + 1
		end
	end
	pos += dir * VEL * math.max(0, desde - tt)
	guia:reiniciar(desde)
end

UserInputService.InputBegan:Connect(function(input, gp)
	if gp then
		return
	end
	if input.KeyCode == Enum.KeyCode.G then
		guia:setActiva(not guia.activa)
		boton:set(guia.activa)
	elseif input.KeyCode == Enum.KeyCode.R then
		reiniciar(0)
	elseif input.KeyCode == Enum.KeyCode.C then
		reiniciar(SOLUCION[10] - 0.5)
	elseif MODO == "manual" and (input.KeyCode == Enum.KeyCode.Space or input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
		if t > 0 then
			girar(t)
		end
	end
end)

local camara = workspace.CurrentCamera
RunService.RenderStepped:Connect(function(dt)
	if not corriendo then
		return
	end
	local antes = t
	t += dt
	if t > LARGO + 1 then
		reiniciar(0)
		return
	end
	if t > 0 then
		local desde = math.max(antes, 0)
		-- toques automáticos dentro de este frame
		if MODO == "auto" then
			while SOLUCION[idxToque] and SOLUCION[idxToque] + errores[idxToque] <= t do
				local tt = SOLUCION[idxToque] + errores[idxToque]
				-- La línea gira en la esquina real (para que la prueba no se salga); la guía juzga con el error.
				pos += dir * VEL * (SOLUCION[idxToque] - desde)
				desde = SOLUCION[idxToque]
				dir = rotar(dir, lado)
				lado = -lado
				guia:alGirar({ t = tt })
				idxToque += 1
			end
		end
		pos += dir * VEL * (t - desde)
	end
	linea.CFrame = CFrame.new(pos + Vector3.new(0, ORIGEN.Y + 1.4, 0))
	guia:actualizar(t)
	camara.CameraType = Enum.CameraType.Scriptable
	local foco = pos + Vector3.new(0, ORIGEN.Y, 0) + dir * 12
	camara.CFrame = camara.CFrame:Lerp(CFrame.lookAt(foco + Vector3.new(-27, 20, -27), foco), math.min(1, dt * 6))
end)
print("[PruebaLineaGuia] lista · G guía · R reiniciar · C continuar a la mitad · modo:", MODO)
