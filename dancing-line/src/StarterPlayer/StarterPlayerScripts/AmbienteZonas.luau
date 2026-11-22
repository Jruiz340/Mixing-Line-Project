--[[
	AmbienteZonas (21/11/2026, el dueño: "que cada bioma se sienta vivo y
	completo, todo con sus partículas y efectos de su bioma"). Solo en el
	CLIENTE: cada uno ve lo de la zona donde está, alrededor suyo, y nada más
	(no pesa: las demás zonas no emiten).

	  granja    mariposas y polen
	  otono     hojas que caen con el viento (tres colores) y bruma baja
	  bambu     pétalos de cerezo y luciérnagas
	  selva     luciérnagas, mariposas azules y bruma verde
	  oeste     polvo que arrastra el viento
	  desierto  arena que vuela a ras del suelo y remolinos de polvo
	  sabana    motas doradas, polvo y alguna mariposa
	  invierno  nieve que cae y nieve que corre por el suelo

	Las texturas son de cubitos (pixel), blancas, y aquí se tiñen
	(assets/ambiente, subidas el 21/11/2026). Dos cajas invisibles siguen
	al jugador: una ALTA (lo que cae) y una BAJA (lo que flota a ras de
	suelo). Con CalidadGrafica media/baja, menos partículas.
]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))

local AmbienteZonas = {}

AmbienteZonas.TEX = {
	hoja = "rbxassetid://96555397740313",
	petalo = "rbxassetid://94844642177178",
	copo = "rbxassetid://133168044641259",
	mariposa = "rbxassetid://71180034894233",
	mota = "rbxassetid://119505268050449",
	polvo = "rbxassetid://127450254981979",
}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end
local NS, NR = NumberSequence.new, NumberRange.new
-- transparencia que aparece y se va (0 = se ve del todo)
local function fundido(base)
	return NS({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, base), NumberSequenceKeypoint.new(0.8, base), NumberSequenceKeypoint.new(1, 1) })
end
-- parpadeo suave (luciérnagas)
local PARPADEO = NS({
	NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.1), NumberSequenceKeypoint.new(0.35, 0.7),
	NumberSequenceKeypoint.new(0.5, 0.05), NumberSequenceKeypoint.new(0.7, 0.6), NumberSequenceKeypoint.new(0.85, 0.1),
	NumberSequenceKeypoint.new(1, 1),
})

--[[
	Los efectos de cada zona. caja "alta" (cae desde ~26 studs) o "baja"
	(de 0 a 7 studs sobre el suelo). dir: hacia dónde salen (Bottom = caen,
	Right = con el viento, Top = suben). rate: por segundo en toda la caja.
]]
local VIENTO = Vector3.new(1.6, 0, 0.7)
AmbienteZonas.ZONAS = {
	granja = {
		{ caja = "baja", tex = "mariposa", color = { rgb(238, 232, 214), rgb(226, 196, 120) }, size = NR(0.55, 0.8), rate = 2.5, life = NR(7, 10), speed = NR(0.8, 1.8), spread = 180, rot = NR(-40, 40), acc = Vector3.new(0, 0.15, 0), drag = 0.6, alpha = 0.05, flip = true },
		{ caja = "baja", tex = "mariposa", color = { rgb(150, 180, 214), rgb(196, 212, 230) }, size = NR(0.5, 0.7), rate = 1.2, life = NR(7, 10), speed = NR(0.8, 1.8), spread = 180, rot = NR(-40, 40), drag = 0.6, alpha = 0.05, flip = true },
		{ caja = "baja", tex = "mota", color = { rgb(244, 226, 150) }, size = NR(0.12, 0.22), rate = 14, life = NR(6, 9), speed = NR(0.2, 0.6), spread = 180, acc = VIENTO * 0.25, light = 0.35, alpha = 0.2 },
	},
	otono = {
		{ caja = "alta", tex = "hoja", color = { rgb(196, 104, 52) }, size = NR(0.55, 0.85), rate = 5, life = NR(11, 15), speed = NR(1.5, 3), spread = 25, rot = NR(-150, 150), acc = VIENTO + Vector3.new(0, -0.6, 0), drag = 0.4, alpha = 0 },
		{ caja = "alta", tex = "hoja", color = { rgb(214, 160, 70) }, size = NR(0.5, 0.8), rate = 4, life = NR(11, 15), speed = NR(1.5, 3), spread = 25, rot = NR(-150, 150), acc = VIENTO + Vector3.new(0, -0.6, 0), drag = 0.4, alpha = 0 },
		{ caja = "alta", tex = "hoja", color = { rgb(150, 62, 44) }, size = NR(0.5, 0.8), rate = 3, life = NR(11, 15), speed = NR(1.5, 3), spread = 25, rot = NR(-150, 150), acc = VIENTO + Vector3.new(0, -0.6, 0), drag = 0.4, alpha = 0 },
		{ caja = "suelo", tex = "polvo", color = { rgb(214, 196, 176) }, size = NR(7, 11), rate = 1.5, life = NR(8, 12), speed = NR(0.3, 0.8), spread = 60, dirName = "Right", alpha = 0.9 },
	},
	bambu = {
		{ caja = "alta", tex = "petalo", color = { rgb(238, 190, 200), rgb(246, 214, 220) }, size = NR(0.25, 0.4), rate = 16, life = NR(10, 14), speed = NR(1, 2), spread = 30, rot = NR(-180, 180), acc = VIENTO * 1.2 + Vector3.new(0, -0.4, 0), drag = 0.5, alpha = 0 },
		{ caja = "baja", tex = "mota", color = { rgb(222, 236, 150) }, size = NR(0.22, 0.32), rate = 4, life = NR(5, 8), speed = NR(0.3, 0.9), spread = 180, light = 1, parpadeo = true },
	},
	selva = {
		{ caja = "baja", tex = "mota", color = { rgb(210, 240, 140) }, size = NR(0.22, 0.34), rate = 9, life = NR(5, 8), speed = NR(0.3, 1), spread = 180, light = 1, parpadeo = true },
		{ caja = "baja", tex = "mariposa", color = { rgb(84, 150, 196), rgb(120, 196, 210) }, size = NR(0.6, 0.9), rate = 2, life = NR(7, 10), speed = NR(1, 2), spread = 180, rot = NR(-40, 40), drag = 0.6, alpha = 0.05, light = 0.15, flip = true },
		{ caja = "suelo", tex = "polvo", color = { rgb(196, 214, 190) }, size = NR(8, 13), rate = 2, life = NR(9, 13), speed = NR(0.2, 0.6), spread = 60, dirName = "Right", alpha = 0.88 },
	},
	oeste = {
		{ caja = "suelo", tex = "polvo", color = { rgb(200, 150, 112) }, size = NR(3, 6), rate = 4, life = NR(4, 6), speed = NR(5, 9), spread = 12, dirName = "Right", acc = Vector3.new(0, 0.3, 0), rot = NR(-30, 30), alpha = 0.78 },
		{ caja = "baja", tex = "mota", color = { rgb(214, 176, 130) }, size = NR(0.1, 0.2), rate = 12, life = NR(3, 5), speed = NR(6, 10), spread = 10, dirName = "Right", alpha = 0.3 },
	},
	desierto = {
		{ caja = "suelo", tex = "mota", color = { rgb(224, 200, 156) }, size = NR(0.1, 0.18), rate = 45, life = NR(2, 3.5), speed = NR(9, 15), spread = 6, dirName = "Right", alpha = 0.25 },
		{ caja = "suelo", tex = "polvo", color = { rgb(222, 198, 156) }, size = NR(4, 8), rate = 3, life = NR(4, 6), speed = NR(6, 10), spread = 10, dirName = "Right", rot = NR(-40, 40), alpha = 0.8 },
		-- algún remolino de polvo que sube
		{ caja = "suelo", tex = "polvo", color = { rgb(214, 190, 150) }, size = NR(2, 4), rate = 1.2, life = NR(3, 4), speed = NR(4, 6), spread = 8, dirName = "Top", rot = NR(-200, 200), alpha = 0.82 },
	},
	sabana = {
		{ caja = "baja", tex = "mota", color = { rgb(236, 206, 132) }, size = NR(0.14, 0.24), rate = 14, life = NR(6, 9), speed = NR(0.3, 0.8), spread = 180, acc = VIENTO * 0.3, light = 0.3, alpha = 0.15 },
		{ caja = "suelo", tex = "polvo", color = { rgb(204, 170, 120) }, size = NR(3, 6), rate = 2, life = NR(4, 6), speed = NR(4, 7), spread = 12, dirName = "Right", alpha = 0.82 },
		{ caja = "baja", tex = "mariposa", color = { rgb(216, 150, 80) }, size = NR(0.5, 0.7), rate = 1, life = NR(7, 10), speed = NR(1, 2), spread = 180, rot = NR(-40, 40), drag = 0.6, alpha = 0.05, flip = true },
	},
	invierno = {
		{ caja = "alta", tex = "copo", color = { rgb(244, 246, 250) }, size = NR(0.3, 0.55), rate = 42, life = NR(9, 12), speed = NR(2.5, 4), spread = 15, rot = NR(-60, 60), acc = VIENTO * 0.6, drag = 0.2, alpha = 0.05 },
		{ caja = "suelo", tex = "mota", color = { rgb(240, 244, 250) }, size = NR(0.12, 0.2), rate = 18, life = NR(2, 3), speed = NR(6, 10), spread = 8, dirName = "Right", alpha = 0.2 },
	},
}

-- Las cajas: tamaño (x, y, z) y altura de su centro sobre el suelo.
local CAJAS = {
	alta = { size = Vector3.new(110, 2, 110), y = 26 },
	baja = { size = Vector3.new(70, 6, 70), y = 3.5 },
	suelo = { size = Vector3.new(80, 2, 80), y = 1.2 },
}

function AmbienteZonas.start()
	local self = {}
	local player = Players.LocalPlayer
	local carpeta = Instance.new("Folder")
	carpeta.Name = "AmbienteZonas"
	carpeta.Parent = workspace.CurrentCamera
	local cajas = {}
	for nombre, c in pairs(CAJAS) do
		local p = Instance.new("Part")
		p.Name = "Caja_" .. nombre
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Transparency = 1
		p.Size = c.size
		p.Parent = carpeta
		cajas[nombre] = p
	end
	-- la calidad gráfica: cuánto de cada efecto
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
	-- los emisores de cada zona (apagados hasta que entras)
	local emisores = {}
	for zona, lista in pairs(AmbienteZonas.ZONAS) do
		emisores[zona] = {}
		for i, d in ipairs(lista) do
			local e = Instance.new("ParticleEmitter")
			e.Name = zona .. "_" .. i
			e.Texture = AmbienteZonas.TEX[d.tex]
			if #d.color == 1 then
				e.Color = ColorSequence.new(d.color[1])
			else
				e.Color = ColorSequence.new(d.color[1], d.color[2])
			end
			e.Size = NS(d.size.Min, d.size.Max)
			if d.flip then
				-- las mariposas aletean: el tamaño sube y baja deprisa
				local ks = {}
				for k = 0, 10 do
					table.insert(ks, NumberSequenceKeypoint.new(k / 10, k % 2 == 0 and d.size.Max or d.size.Min * 0.45))
				end
				e.Size = NS(ks)
			end
			e.Transparency = d.parpadeo and PARPADEO or fundido(d.alpha or 0)
			e.Lifetime = d.life
			e.Speed = d.speed
			e.SpreadAngle = Vector2.new(d.spread or 0, d.spread or 0)
			e.Rotation = NR(0, 360)
			e.RotSpeed = d.rot or NR(0, 0)
			e.Acceleration = d.acc or Vector3.zero
			e.Drag = d.drag or 0
			e.LightEmission = d.light or 0
			e.LightInfluence = d.light and 0.4 or 1
			e.EmissionDirection = Enum.NormalId[d.dirName or (d.caja == "alta" and "Bottom" or "Top")]
			e.Shape = Enum.ParticleEmitterShape.Box
			e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
			e.Orientation = Enum.ParticleOrientation.FacingCamera
			e.Enabled = false
			e:SetAttribute("Rate", d.rate)
			e.Rate = d.rate
			e.Parent = cajas[d.caja]
			table.insert(emisores[zona], e)
		end
	end
	local actual = nil
	local function encender(zona)
		if zona == actual then
			return
		end
		if actual then
			for _, e in ipairs(emisores[actual]) do
				e.Enabled = false
			end
		end
		actual = zona
		if zona and emisores[zona] then
			local f = factor()
			for _, e in ipairs(emisores[zona]) do
				e.Rate = (e:GetAttribute("Rate") or 1) * f
				e.Enabled = true
			end
		end
	end
	self.encender = encender
	local acum = 0
	self.conn = RunService.Heartbeat:Connect(function(dt)
		acum += dt
		if acum < 0.1 then
			return
		end
		acum = 0
		local ch = player.Character
		local root = ch and ch:FindFirstChild("HumanoidRootPart")
		if not root or self.paused then
			encender(nil)
			return
		end
		local pos = root.Position
		local b = Lobby.biomeAt(pos)
		-- (también un poco antes de la puerta, en la franja del seto)
		b = b or Lobby.zonaDelPunto(pos)
		encender(b and b.id or nil)
		if b then
			local suelo = Lobby.BIOME_Y
			for nombre, c in pairs(CAJAS) do
				-- un poco por delante de donde mira la cámara
				local cam = workspace.CurrentCamera
				local delante = cam and (cam.CFrame.LookVector * Vector3.new(1, 0, 1)) or Vector3.zero
				local centro = pos + (delante.Magnitude > 0.01 and delante.Unit * 14 or Vector3.zero)
				cajas[nombre].CFrame = CFrame.new(centro.X, suelo + c.y, centro.Z)
			end
		end
	end)
	function self.setActive(on)
		self.paused = not on
	end
	function self.stop()
		self.conn:Disconnect()
		carpeta:Destroy()
	end
	return self
end

return AmbienteZonas
