--[[
	CavernaVida (29/11/2026, tanda 4 del Campamento en dos pisos; el dueño: "la
	subterránea… con buenas decoraciones y ambientación de cueva, con
	hormiguitas y cosas de cueva"). Solo en el cliente y solo cuando estás
	dentro de la Caverna (Caverna.dentro):

	- LAS HORMIGUITAS: en cada camino de Caverna.hormigueros una fila de hormigas
	  de cubitos que sale del hormiguero por un lado y vuelve por el otro con su
	  hoja o su semilla a cuestas. Se mueven todas juntas (BulkMoveTo) y solo
	  las filas que tienes cerca.
	- LUCIÉRNAGAS cálidas que parpadean cerca del suelo, GOTAS que caen del techo
	  y un poco de polvo en el aire, en una caja que te sigue (como AmbienteZonas).
	- EL SONIDO de la cueva: gotas con eco, en bucle, que entra y sale suave.
]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local Caverna = require(Modules:WaitForChild("Caverna"))
local Lobby = require(Modules:WaitForChild("Lobby"))

local player = Players.LocalPlayer
local O = Lobby.ORIGIN
local S = Caverna.SUELO

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end
local NS, NR = NumberSequence.new, NumberRange.new

-- la calidad gráfica (menos efectos en BAJA)
local CG = nil
pcall(function()
	CG = require(Modules:WaitForChild("CalidadGrafica", 5))
end)
local function factor()
	local n = "alta"
	pcall(function()
		n = CG and CG.real() or "alta"
	end)
	return n == "baja" and 0.35 or (n == "media" and 0.65 or 1)
end

local carpeta = Instance.new("Folder")
carpeta.Name = "CavernaVida"
carpeta.Parent = workspace.CurrentCamera

----------------------------------------------------------------------
-- LAS HORMIGUITAS
----------------------------------------------------------------------
local POR_FILA = 14
local VEL = 2.6 -- studs por segundo
local CARRIL = 0.45 -- media separación entre la ida y la vuelta
local CERCA = 150 -- solo las filas a menos de esto

local function pieza(size, color, mat)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Size = size
	p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	return p
end

local filas = {}
local function armarFilas()
	local cargas = {
		{ Vector3.new(0.75, 0.07, 0.55), rgb(96, 118, 60), Enum.Material.Grass },
		{ Vector3.new(0.7, 0.07, 0.5), rgb(150, 92, 52), Enum.Material.Grass },
		{ Vector3.new(0.3, 0.25, 0.3), rgb(196, 160, 96), Enum.Material.SmoothPlastic },
	}
	for fi, h in ipairs(Caverna.hormigueros(O)) do
		-- la ruta y sus largos acumulados
		local acum = { 0 }
		for i = 2, #h.ruta do
			acum[i] = acum[i - 1] + (h.ruta[i] - h.ruta[i - 1]).Magnitude
		end
		local fila = { ruta = h.ruta, acum = acum, largo = acum[#acum], centro = (h.nido + h.comida) / 2, hormigas = {} }
		for i = 1, POR_FILA do
			local cuerpo = pieza(Vector3.new(0.34, 0.28, 0.9), rgb(42, 30, 26))
			cuerpo.Name = "Hormiga"
			local c = cargas[(i + fi) % #cargas + 1]
			local carga = pieza(c[1], c[2], c[3])
			carga.Name = "Carga"
			table.insert(fila.hormigas, { cuerpo = cuerpo, carga = carga, fase = (i - 1) / POR_FILA })
		end
		table.insert(filas, fila)
	end
end
armarFilas()

-- el punto y la dirección a `d` studs del principio de la ruta
local function enRuta(fila, d)
	local r, a = fila.ruta, fila.acum
	d = math.clamp(d, 0, fila.largo)
	for i = 2, #r do
		if d <= a[i] or i == #r then
			local tramo = a[i] - a[i - 1]
			local u = tramo > 0 and (d - a[i - 1]) / tramo or 0
			local dir = (r[i] - r[i - 1])
			dir = dir.Magnitude > 0 and dir.Unit or Vector3.new(0, 0, 1)
			return r[i - 1]:Lerp(r[i], u), dir
		end
	end
	return r[1], Vector3.new(0, 0, 1)
end

local LEJOS = CFrame.new(0, -5000, 0)
local visibles = {} -- [fila] = true si sus piezas están en el mundo
local function mostrar(fila, on)
	if (visibles[fila] == true) == on then
		return
	end
	visibles[fila] = on or nil
	for _, hm in ipairs(fila.hormigas) do
		hm.cuerpo.Parent = on and carpeta or nil
		hm.carga.Parent = on and carpeta or nil
	end
end

local partes, marcos = {}, {}
local function moverHormigas(t, pos)
	table.clear(partes)
	table.clear(marcos)
	for _, fila in ipairs(filas) do
		local cerca = (Vector3.new(pos.X, 0, pos.Z) - Vector3.new(fila.centro.X, 0, fila.centro.Z)).Magnitude < CERCA
		mostrar(fila, cerca)
		if cerca then
			local L = fila.largo
			for i, hm in ipairs(fila.hormigas) do
				local s = (t * VEL + hm.fase * 2 * L) % (2 * L)
				local ida = s < L
				local p, dir = enRuta(fila, ida and s or (2 * L - s))
				if not ida then
					dir = -dir
				end
				local lado = Vector3.new(-dir.Z, 0, dir.X)
				local paso = math.abs(math.sin(t * 14 + i * 1.7)) * 0.05
				local base = p + lado * CARRIL + Vector3.new(0, 0.14 + paso, 0)
				local cf = CFrame.lookAt(base, base + dir)
				table.insert(partes, hm.cuerpo)
				table.insert(marcos, cf)
				table.insert(partes, hm.carga)
				-- a la vuelta, la carga encima; a la ida, nada
				table.insert(marcos, ida and LEJOS or (cf * CFrame.new(0, 0.26, -0.1) * CFrame.Angles(0, i, 0)))
			end
		end
	end
	if #partes > 0 then
		workspace:BulkMoveTo(partes, marcos, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

----------------------------------------------------------------------
-- LUCIÉRNAGAS, GOTAS Y POLVO (una caja que te sigue)
----------------------------------------------------------------------
local PARPADEO = NS({
	NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.1), NumberSequenceKeypoint.new(0.35, 0.7),
	NumberSequenceKeypoint.new(0.5, 0.05), NumberSequenceKeypoint.new(0.7, 0.6), NumberSequenceKeypoint.new(0.85, 0.1),
	NumberSequenceKeypoint.new(1, 1),
})
local MOTA = "rbxassetid://119505268050449"
local POLVO = "rbxassetid://127450254981979"

local function caja(size)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Transparency = 1
	p.Size = size
	p.Parent = carpeta
	return p
end
local cajaBaja = caja(Vector3.new(90, 12, 90))
local cajaTecho = caja(Vector3.new(70, 1, 70))

local emisores = {}
local function emisor(padre, props)
	local e = Instance.new("ParticleEmitter")
	for k, v in pairs(props) do
		e[k] = v
	end
	e.Enabled = false
	e:SetAttribute("Rate", props.Rate)
	e.Parent = padre
	table.insert(emisores, e)
	return e
end
emisor(cajaBaja, {
	Texture = MOTA, Color = ColorSequence.new(rgb(255, 210, 140)), Size = NS(0.22, 0.32), Rate = 7,
	Lifetime = NR(5, 8), Speed = NR(0.3, 0.9), SpreadAngle = Vector2.new(180, 180), LightEmission = 1, LightInfluence = 0.4,
	Transparency = PARPADEO, Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
})
emisor(cajaBaja, {
	Texture = POLVO, Color = ColorSequence.new(rgb(176, 160, 140)), Size = NS(6, 11), Rate = 2,
	Lifetime = NR(9, 13), Speed = NR(0.2, 0.5), SpreadAngle = Vector2.new(60, 60),
	Transparency = NS({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.92), NumberSequenceKeypoint.new(0.7, 0.92), NumberSequenceKeypoint.new(1, 1) }),
	Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
})
emisor(cajaTecho, {
	Texture = MOTA, Color = ColorSequence.new(rgb(196, 214, 226)), Size = NS(0.12, 0.16), Rate = 6,
	Lifetime = NR(1.2, 1.6), Speed = NR(0, 0), Acceleration = Vector3.new(0, -46, 0), LightEmission = 0.3,
	Transparency = NS(0.25), EmissionDirection = Enum.NormalId.Bottom,
	Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
})

----------------------------------------------------------------------
-- EL SONIDO
----------------------------------------------------------------------
local sonido = Instance.new("Sound")
sonido.Name = "CavernaGotas"
sonido.SoundId = "rbxassetid://9126190860" -- gotas en una cueva, con eco (Pro Sound Effects)
sonido.Looped = true
sonido.Volume = 0
sonido.Parent = SoundService
local VOLUMEN = 0.35

----------------------------------------------------------------------
local dentro = false
local function entrar(on)
	if on == dentro then
		return
	end
	dentro = on
	local f = factor()
	for _, e in ipairs(emisores) do
		e.Rate = (e:GetAttribute("Rate") or 1) * f
		e.Enabled = on
	end
	if on then
		if not sonido.IsPlaying then
			sonido:Play()
		end
		TweenService:Create(sonido, TweenInfo.new(2), { Volume = VOLUMEN }):Play()
	else
		local tw = TweenService:Create(sonido, TweenInfo.new(1.5), { Volume = 0 })
		tw.Completed:Connect(function()
			if not dentro then
				sonido:Stop()
			end
		end)
		tw:Play()
		for _, fila in ipairs(filas) do
			mostrar(fila, false)
		end
	end
end

local acum, reloj = 0, 0
RunService.Heartbeat:Connect(function(dt)
	reloj += dt
	acum += dt
	local ch = player.Character
	local root = ch and ch:FindFirstChild("HumanoidRootPart")
	if acum >= 0.25 then
		acum = 0
		entrar(root ~= nil and Caverna.dentro(root.Position, O))
	end
	if not dentro or not root then
		return
	end
	local pos = root.Position
	-- las cajas, un poco por delante de donde mira la cámara
	local cam = workspace.CurrentCamera
	local delante = cam and (cam.CFrame.LookVector * Vector3.new(1, 0, 1)) or Vector3.zero
	local c = pos + (delante.Magnitude > 0.01 and delante.Unit * 14 or Vector3.zero)
	cajaBaja.CFrame = CFrame.new(c.X, S + 6, c.Z)
	cajaTecho.CFrame = CFrame.new(c.X, Caverna.TECHO - 6, c.Z)
	moverHormigas(reloj, pos)
end)
