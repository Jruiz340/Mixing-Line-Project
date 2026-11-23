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
		{ caja = "alta", tex = "copo", color = { rgb(244, 246, 250) }, size = NR(0.25, 0.42), rate = 42, life = NR(9, 12), speed = NR(2.5, 4), spread = 15, rot = NR(-60, 60), acc = VIENTO * 0.6, drag = 0.2, alpha = 0.05 },
		{ caja = "suelo", tex = "mota", color = { rgb(240, 244, 250) }, size = NR(0.12, 0.2), rate = 18, life = NR(2, 3), speed = NR(6, 10), spread = 8, dirName = "Right", alpha = 0.2 },
	},
}

-- Las cajas: tamaño (x, y, z) y altura de su centro sobre el suelo.
local CAJAS = {
	alta = { size = Vector3.new(110, 2, 110), y = 26 },
	baja = { size = Vector3.new(70, 6, 70), y = 3.5 },
	suelo = { size = Vector3.new(80, 2, 80), y = 1.2 },
}

--[[
	(21/11/2026, segunda vuelta; el dueño: "las zonas tienen sus cosas pero
	no son lindas... busco que entres y realmente se sienta lindo y vivo
	todo el lugar")

	EL COLOR DE CADA ZONA: un filtro de color propio ("ZonaColor", aparte del
	del lobby, que se suma a él; la Atmosphere no se toca: la usa la cúpula)
	que cambia suave al entrar: la granja dorada, el otoño cálido, el bambú
	rosado y suave, la selva verde y húmeda, el oeste anaranjado, el desierto
	claro y caliente, la sabana dorada, el invierno frío y azulado.

	EL SONIDO DE CADA ZONA: un fondo en bucle que entra y sale con fundido
	(Pro Sound Effects, libres en la tienda de Roblox): campo con pájaros e
	insectos, bosque tranquilo, pájaros de montaña, selva de día, viento del
	oeste, viento del desierto, cigarras de la sabana, viento suave en la nieve.

	LAS BANDADAS: unos pájaros de cubitos dando vueltas en lo alto de la zona
	donde estás (golondrinas, cuervos, grullas blancas, loros, buitres...).

	LOS PECES QUE SALTAN: de vez en cuando uno salta en una laguna de agua de
	la zona, con su salpicadura.
]]
AmbienteZonas.COLOR = {
	granja = { tint = rgb(255, 246, 226), sat = 0.1, con = 0.05, bri = 0.02 },
	otono = { tint = rgb(255, 238, 216), sat = 0.12, con = 0.06, bri = 0 },
	bambu = { tint = rgb(252, 240, 244), sat = 0.04, con = 0.03, bri = 0.03 },
	selva = { tint = rgb(234, 250, 232), sat = 0.16, con = 0.08, bri = -0.01 },
	oeste = { tint = rgb(255, 234, 212), sat = 0.08, con = 0.1, bri = 0.01 },
	desierto = { tint = rgb(255, 242, 220), sat = 0.04, con = 0.06, bri = 0.05 },
	sabana = { tint = rgb(255, 240, 210), sat = 0.07, con = 0.06, bri = 0.02 },
	invierno = { tint = rgb(228, 240, 255), sat = -0.08, con = 0.04, bri = 0.04 },
}
AmbienteZonas.SONIDO = {
	granja = { id = "rbxassetid://9112779493", vol = 0.45 },
	otono = { id = "rbxassetid://9113444532", vol = 0.5 },
	bambu = { id = "rbxassetid://9112832297", vol = 0.45 },
	selva = { id = "rbxassetid://9112801967", vol = 0.4 },
	oeste = { id = "rbxassetid://9113286969", vol = 0.3 },
	desierto = { id = "rbxassetid://9114057128", vol = 0.3 },
	sabana = { id = "rbxassetid://9112807589", vol = 0.4 },
	invierno = { id = "rbxassetid://9114057104", vol = 0.25 },
}
-- n pájaros, color del cuerpo y de las alas, tamaño, altura, radio del
-- círculo y vueltas por segundo (radianes)
AmbienteZonas.AVES = {
	granja = { n = 7, cuerpo = rgb(58, 64, 92), ala = rgb(40, 44, 66), tam = 0.8, alto = 30, radio = 34, vel = 0.32 },
	otono = { n = 5, cuerpo = rgb(44, 40, 44), ala = rgb(30, 28, 32), tam = 1, alto = 38, radio = 44, vel = 0.22 },
	bambu = { n = 4, cuerpo = rgb(236, 236, 232), ala = rgb(226, 226, 222), tam = 1.6, alto = 36, radio = 46, vel = 0.14 },
	selva = { n = 6, cuerpo = rgb(196, 70, 56), ala = rgb(66, 120, 176), tam = 1, alto = 32, radio = 36, vel = 0.3 },
	oeste = { n = 3, cuerpo = rgb(40, 34, 34), ala = rgb(30, 26, 26), tam = 1.8, alto = 54, radio = 52, vel = 0.12 },
	desierto = { n = 3, cuerpo = rgb(54, 44, 40), ala = rgb(36, 30, 28), tam = 1.8, alto = 58, radio = 56, vel = 0.11 },
	sabana = { n = 9, cuerpo = rgb(120, 92, 66), ala = rgb(96, 72, 52), tam = 0.8, alto = 34, radio = 40, vel = 0.26 },
	invierno = { n = 5, cuerpo = rgb(238, 240, 244), ala = rgb(200, 206, 214), tam = 0.7, alto = 28, radio = 30, vel = 0.3 },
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

	-- EL COLOR (filtro propio, neutro fuera de las zonas)
	local Lighting = game:GetService("Lighting")
	local TweenService = game:GetService("TweenService")
	local cc = Lighting:FindFirstChild("ZonaColor") or Instance.new("ColorCorrectionEffect")
	cc.Name = "ZonaColor"
	cc.Parent = Lighting
	local function colorDe(zona)
		local c = zona and AmbienteZonas.COLOR[zona]
		local t = TweenInfo.new(2.5, Enum.EasingStyle.Sine)
		TweenService:Create(cc, t, {
			TintColor = c and c.tint or Color3.new(1, 1, 1),
			Saturation = c and c.sat or 0,
			Contrast = c and c.con or 0,
			Brightness = c and c.bri or 0,
		}):Play()
	end

	-- EL SONIDO (uno por zona, con fundido)
	local SoundService = game:GetService("SoundService")
	local grupo = SoundService:FindFirstChild("AmbienteZonas") or Instance.new("SoundGroup")
	grupo.Name = "AmbienteZonas"
	grupo.Volume = 0.8
	grupo.Parent = SoundService
	local sonidos = {}
	local function sonidoDe(zona)
		for id, snd in pairs(sonidos) do
			if id ~= zona then
				TweenService:Create(snd, TweenInfo.new(2), { Volume = 0 }):Play()
			end
		end
		local d = zona and AmbienteZonas.SONIDO[zona]
		if d then
			local snd = sonidos[zona]
			if not snd then
				snd = Instance.new("Sound")
				snd.Name = "Ambiente_" .. zona
				snd.SoundId = d.id
				snd.Looped = true
				snd.Volume = 0
				snd.SoundGroup = grupo
				snd.Parent = SoundService
				sonidos[zona] = snd
			end
			if not snd.IsPlaying then
				snd:Play()
			end
			TweenService:Create(snd, TweenInfo.new(2.5), { Volume = d.vol }):Play()
		end
	end

	-- LAS BANDADAS (solo las de la zona donde estás)
	local bandada = nil
	local function avesDe(zona)
		if bandada then
			bandada.modelo:Destroy()
			bandada = nil
		end
		local d = zona and AmbienteZonas.AVES[zona]
		local b = zona and Lobby.BIOME_BY_ID[zona]
		if not (d and b) then
			return
		end
		local m = Instance.new("Model")
		m.Name = "Bandada_" .. zona
		m.Parent = carpeta
		local aves = {}
		local rng = Random.new()
		for i = 1, d.n do
			local function pieza(nombre, size, color)
				local p = Instance.new("Part")
				p.Name = nombre
				p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
				p.Size = size
				p.Color = color
				p.Material = Enum.Material.SmoothPlastic
				p.Parent = m
				return p
			end
			local t = d.tam
			table.insert(aves, {
				cuerpo = pieza("Ave", Vector3.new(t * 0.5, t * 0.45, t * 1.5), d.cuerpo),
				izq = pieza("Ala", Vector3.new(t * 1.4, t * 0.1, t * 0.7), d.ala),
				der = pieza("Ala", Vector3.new(t * 1.4, t * 0.1, t * 0.7), d.ala),
				fase = (i / d.n) * math.pi * 2 + rng:NextNumber(-0.3, 0.3),
				radio = d.radio * rng:NextNumber(0.75, 1.15),
				alto = d.alto + rng:NextNumber(-4, 4),
				aleteo = rng:NextNumber(7, 10),
			})
		end
		bandada = { modelo = m, aves = aves, d = d, centro = Lobby.polar(b.angle, 385, Lobby.BIOME_Y) }
	end
	local function moverAves(now)
		if not bandada then
			return
		end
		local d = bandada.d
		local partes, cfs = {}, {}
		for _, a in ipairs(bandada.aves) do
			local ang = now * d.vel + a.fase
			local p = bandada.centro + Vector3.new(math.cos(ang) * a.radio, a.alto + math.sin(now * 0.7 + a.fase) * 2, math.sin(ang) * a.radio)
			local delante = Vector3.new(-math.sin(ang), 0, math.cos(ang))
			local cf = CFrame.lookAt(p, p + delante) * CFrame.Angles(0, 0, -0.25)
			-- los grandes planean más (aleteo más corto y lento)
			local amp = d.tam >= 1.5 and 0.25 or 0.7
			local flap = math.sin(now * a.aleteo * (d.tam >= 1.5 and 0.4 or 1)) * amp
			local w = d.tam * 0.7
			table.insert(partes, a.cuerpo)
			table.insert(cfs, cf)
			table.insert(partes, a.izq)
			table.insert(cfs, cf * CFrame.new(-0.25 * d.tam, 0, 0) * CFrame.Angles(0, 0, flap) * CFrame.new(-w, 0, 0))
			table.insert(partes, a.der)
			table.insert(cfs, cf * CFrame.new(0.25 * d.tam, 0, 0) * CFrame.Angles(0, 0, -flap) * CFrame.new(w, 0, 0))
		end
		workspace:BulkMoveTo(partes, cfs, Enum.BulkMoveMode.FireCFrameChanged)
	end

	-- LOS PECES QUE SALTAN (en las lagunas de agua de la zona)
	local lagunas = {}
	local proximoPez = 0
	local pez = nil
	local splash = Instance.new("Part")
	splash.Name = "Salpicadura"
	splash.Anchored, splash.CanCollide, splash.CanQuery, splash.CanTouch = true, false, false, false
	splash.Transparency = 1
	splash.Size = Vector3.new(1, 0.2, 1)
	splash.Parent = carpeta
	local gotas = Instance.new("ParticleEmitter")
	gotas.Texture = AmbienteZonas.TEX.mota
	gotas.Color = ColorSequence.new(rgb(230, 244, 250))
	gotas.Size = NumberSequence.new(0.25, 0.05)
	gotas.Lifetime = NumberRange.new(0.5, 0.9)
	gotas.Speed = NumberRange.new(4, 7)
	gotas.SpreadAngle = Vector2.new(40, 40)
	gotas.Acceleration = Vector3.new(0, -20, 0)
	gotas.EmissionDirection = Enum.NormalId.Top
	gotas.Rate = 0
	gotas.Parent = splash
	local function lagunasDe(zona)
		lagunas = {}
		local b = zona and Lobby.BIOME_BY_ID[zona]
		if not b then
			return
		end
		for _, l in ipairs(Lobby.LAGOONS or {}) do
			if l[1] == zona and l[5] == "agua" then
				table.insert(lagunas, { centro = Lobby.polar(b.angle + l[2], l[3], Lobby.WATER_Y), radio = l[4] })
			end
		end
	end
	local function peces(now)
		if pez then
			local t = (now - pez.t0) / pez.dur
			if t >= 1 then
				splash.Position = pez.p1
				gotas:Emit(6)
				pez.part:Destroy()
				pez = nil
			else
				local p = pez.p0:Lerp(pez.p1, t) + Vector3.new(0, math.sin(t * math.pi) * pez.alto, 0)
				local dir = (pez.p1 - pez.p0).Unit
				pez.part.CFrame = CFrame.lookAt(p, p + dir) * CFrame.Angles(math.cos(t * math.pi) * 0.9, 0, 0)
			end
			return
		end
		if #lagunas == 0 or now < proximoPez then
			return
		end
		proximoPez = now + math.random(30, 80) / 10
		local l = lagunas[math.random(1, #lagunas)]
		local a, r = math.random() * math.pi * 2, math.sqrt(math.random()) * l.radio * 0.6
		local p0 = l.centro + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
		local b2 = math.random() * math.pi * 2
		local p1 = p0 + Vector3.new(math.cos(b2), 0, math.sin(b2)) * (2 + math.random() * 2)
		local part = Instance.new("Part")
		part.Name = "PezSalta"
		part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
		part.Size = Vector3.new(0.35, 0.6, 1.3)
		part.Color = math.random() < 0.5 and rgb(226, 122, 60) or rgb(196, 204, 210)
		part.Parent = carpeta
		pez = { part = part, p0 = p0, p1 = p1, t0 = now, dur = 0.8, alto = 2 + math.random() * 1.5 }
		splash.Position = p0
		gotas:Emit(5)
	end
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
		colorDe(zona)
		sonidoDe(zona)
		avesDe(zona)
		lagunasDe(zona)
		if zona and emisores[zona] then
			local f = factor()
			for _, e in ipairs(emisores[zona]) do
				e.Rate = (e:GetAttribute("Rate") or 1) * f
				e.Enabled = true
			end
		end
	end
	self.encender = encender
	--[[
		(23/11/2026) LAS RUEDAS QUE GIRAN (PueblosZonas: la noria del desierto,
		la rueda de agua del aserradero...): modelos con la etiqueta "RuedaGira"
		y su centro, eje y velocidad. Giran solo cerca de la cámara.
	]]
	local CS = game:GetService("CollectionService")
	local ruedas, ruedasMirado = {}, -99
	local function girarRuedas(now)
		if now - ruedasMirado > 5 then
			ruedasMirado = now
			for _, m in ipairs(CS:GetTagged("RuedaGira")) do
				if m:IsA("Model") and not ruedas[m] and #m:GetChildren() > 0 then
					ruedas[m] = { base = m:GetPivot(), centro = m:GetAttribute("Centro"), eje = m:GetAttribute("Eje"), vel = m:GetAttribute("Vel") or 0.4 }
				end
			end
		end
		local cam = workspace.CurrentCamera
		local ojo = cam and cam.CFrame.Position or Vector3.zero
		for m, r in pairs(ruedas) do
			if not m.Parent then
				ruedas[m] = nil
			elseif r.centro and r.eje and (r.centro - ojo).Magnitude < 160 then
				local giro = CFrame.new(r.centro) * CFrame.fromAxisAngle(r.eje, now * r.vel) * CFrame.new(-r.centro)
				m:PivotTo(giro * r.base)
			end
		end
	end
	--[[
		(23/11/2026, el dueño: "más vida y cosas dinámicas") LO QUE SE MECE
		(etiqueta "Balancea": banderines, ropa tendida, la campana; pivote,
		eje, amplitud y frecuencia) y LOS FUEGOS QUE TITILAN (etiqueta
		"Parpadea": su luz sube y baja como una llama). Solo cerca de la cámara.
	]]
	local meces, mecesMirado = {}, -99
	local fuegos, fuegosMirado = {}, -99
	local function mecer(now)
		if now - mecesMirado > 5 then
			mecesMirado = now
			for _, m in ipairs(CS:GetTagged("Balancea")) do
				if m:IsA("Model") and not meces[m] and #m:GetChildren() > 0 then
					meces[m] = {
						base = m:GetPivot(), pivote = m:GetAttribute("Pivote"), eje = m:GetAttribute("Eje"),
						amp = m:GetAttribute("Amp") or 0.15, freq = m:GetAttribute("Freq") or 0.4, fase = m:GetAttribute("Fase") or 0,
					}
				end
			end
		end
		local cam = workspace.CurrentCamera
		local ojo = cam and cam.CFrame.Position or Vector3.zero
		for m, r in pairs(meces) do
			if not m.Parent then
				meces[m] = nil
			elseif r.pivote and r.eje and (r.pivote - ojo).Magnitude < 140 then
				-- un vaivén con un poco de racha (dos ondas)
				local ang = r.amp * (math.sin(now * r.freq * 6.283 + r.fase) * 0.8 + math.sin(now * r.freq * 2.7 + r.fase * 1.7) * 0.2)
				m:PivotTo(CFrame.new(r.pivote) * CFrame.fromAxisAngle(r.eje, ang) * CFrame.new(-r.pivote) * r.base)
			end
		end
	end
	local function titilar(now)
		if now - fuegosMirado > 5 then
			fuegosMirado = now
			for _, p in ipairs(CS:GetTagged("Parpadea")) do
				if p:IsA("BasePart") and not fuegos[p] then
					local l = p:FindFirstChildWhichIsA("PointLight")
					if l then
						fuegos[p] = { luz = l, base = l.Brightness, fase = (p.Position.X + p.Position.Z) % 10 }
					end
				end
			end
		end
		local cam = workspace.CurrentCamera
		local ojo = cam and cam.CFrame.Position or Vector3.zero
		for p, f in pairs(fuegos) do
			if not p.Parent then
				fuegos[p] = nil
			elseif (p.Position - ojo).Magnitude < 120 then
				local t = now * 7 + f.fase
				f.luz.Brightness = f.base * (0.82 + 0.12 * math.sin(t) + 0.08 * math.sin(t * 2.3 + 1) + 0.05 * math.sin(t * 5.1))
			end
		end
	end
	local acum = 0
	self.conn = RunService.Heartbeat:Connect(function(dt)
		if not self.paused then
			-- (las ruedas, lo que se mece y los fuegos: también en el parque,
			-- como el molino del jardín)
			local now = os.clock()
			girarRuedas(now)
			mecer(now)
			titilar(now)
		end
		if actual and not self.paused then
			local now = os.clock()
			moverAves(now)
			peces(now)
		end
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
		cc:Destroy()
		for _, snd in pairs(sonidos) do
			snd:Destroy()
		end
	end
	return self
end

return AmbienteZonas
