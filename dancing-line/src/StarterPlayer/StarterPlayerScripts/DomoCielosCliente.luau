--[[
	DomoCielosCliente
	Lo que se VE y se OYE del cielo del domo, en cada cliente (Lighting es local a quien lo ve).

	Escucha ReplicatedStorage.DancingLine.DomoCielosEstado (atributos que pone DomoCielosService) y, cuando el
	cielo cambia, hace una transición suave:
	  1. la luz (ClockTime por el camino corto, Ambient, ColorShift...) y la corrección de color se mezclan;
	  2. la Atmosphere se espesa hasta un pico (niebla del color del cielo nuevo), y con la niebla al máximo se cambian
	     las 6 caras del skybox (Roblox no puede mezclar dos skybox: la niebla tapa el salto); luego se aclara;
	  3. una OLA recorre el domo desde el lado de la palanca: cada panel cambia de color, transparencia, reflejo,
	     material y textura con un pequeño destello en el frente de la ola;
	  4. la música del cielo entra en fundido cruzado (si ese cielo tiene música; si no, sigue la de la plaza);
	  5. la palanca baja con su clac, la aguja del dial gira al cielo nuevo, el orbe cambia de color y la placa de nombre.

	API (para LineClient):
	  Cliente.start()              -- una vez (lo llama DomoCielos.client.luau)
	  Cliente.lobby(on)            -- true al volver a la plaza, false al entrar a un nivel (restaura el skybox original)
	  Cliente.reaplicar()          -- después de Theme.apply(Lobby.themeFor(...)) en el lobby: vuelve a poner la luz del cielo
	  Cliente.tieneMusica()        -- true si el cielo actual trae música propia (entonces la lista de la plaza debe callar)
	  Cliente.volumen(v)           -- volumen base de la música del cielo (Config.lobbyMusicVolume * settings.music)
	  Cliente.oscuro(on)           -- modo oscuro del jugador (solo si Config.modoOscuro == "noche")
	  Cliente.actual()             -- id del cielo que se está mostrando
	  Cliente.alCambiar(fn)        -- fn(cielo, jugadorNombre) en cada cambio (para un aviso en pantalla, si se quiere)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local CollectionService = game:GetService("CollectionService")
local ContentProvider = game:GetService("ContentProvider")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local Carpeta = Modules:WaitForChild("DomoCielos")
local Config = require(Carpeta:WaitForChild("Config"))
local Logica = require(Carpeta:WaitForChild("Logica"))

local Cliente = {}

--[[
	(18/11/2026, Mixing Line) Adaptado a nuestro lobby:
	  - el cielo con `tema = true` (el primero, "El campamento") es el de siempre: su luz,
	    niebla, sol y retoque salen del tema del lobby (Cliente.tema(fn) -> Lobby.themeFor(oscuro))
	    y su skybox es el original;
	  - el retoque de color lo lleva solo DomoCC: el del tema (Theme.apply) se deja neutro
	    mientras se está en la plaza, para que los cielos nocturnos no salgan anaranjados;
	  - la cúpula la arma el cliente y se rehace al volver de un nivel: los paneles se
	    vuelven a buscar si los de antes ya no existen.
]]
local LUCES = { "ClockTime", "Brightness", "Ambient", "OutdoorAmbient", "ColorShift_Top", "ColorShift_Bottom", "EnvironmentDiffuseScale", "EnvironmentSpecularScale", "FogColor" }
local temaFn = nil -- function() -> el tema del lobby (Lobby.themeFor(oscuro))
local base = nil -- la luz de Lighting al arrancar (para lo que el tema no toca)
local Theme = require(Modules:WaitForChild("Theme"))

local iniciado = false
local enLobby = true
local modoOscuro = false
local indice = 0 -- el que se está mostrando (0 = ninguno todavía)
local indiceServidor = 1
local volumenBase = Config.musica.volumen
local oyentes = {}
local token = 0 -- cada transición nueva invalida la anterior

----------------------------------------------------------------------
-- Objetos de Lighting
----------------------------------------------------------------------

local CARAS = { "Bk", "Dn", "Ft", "Lf", "Rt", "Up" }
local skyOriginal = nil -- las texturas que tenía el Sky antes de tocarlo (se restauran al ir a un nivel)

local function sky(): Sky
	local s = Lighting:FindFirstChildOfClass("Sky")
	if not s then
		s = Instance.new("Sky")
		s.Parent = Lighting
	end
	if not skyOriginal then
		skyOriginal = { orient = s.SkyboxOrientation }
		for _, k in CARAS do
			skyOriginal[k] = (s :: any)["Skybox" .. k]
		end
	end
	return s
end

local function atmosfera(): Atmosphere
	local a = Lighting:FindFirstChildOfClass("Atmosphere")
	if not a then
		a = Instance.new("Atmosphere")
		a.Parent = Lighting
	end
	return a
end

local function propio(clase, nombre)
	local o = Lighting:FindFirstChild(nombre)
	if not o then
		o = Instance.new(clase)
		o.Name = nombre
		o.Parent = Lighting
	end
	return o
end

local cc: ColorCorrectionEffect -- propia, para no pelear con Theme.POST
local rayo: ColorCorrectionEffect -- destellos de la tormenta

----------------------------------------------------------------------
-- Paneles del domo
----------------------------------------------------------------------

type Panel = { part: BasePart, pos: Vector3, tex: Texture?, retraso: number }
local paneles: { Panel } = {}
local marcos: { BasePart } = {}
local centro = Vector3.zero

local function excluido(nombre)
	for _, e in Config.domo.excluir do
		if string.find(nombre, e, 1, true) then
			return true
		end
	end
	return false
end

local function esPanel(p: Instance)
	if not p:IsA("BasePart") or excluido(p.Name) then
		return false
	end
	return p.Material == Enum.Material.Glass or p.Material == Enum.Material.ForceField or p.Transparency >= Config.domo.minTransparencia
end

local function encontrarPartes()
	local lista = {}
	local etiquetadas = CollectionService:GetTagged(Config.domo.etiqueta)
	if #etiquetadas > 0 then
		for _, p in etiquetadas do
			if p:IsA("BasePart") then
				table.insert(lista, p)
			elseif p:IsA("Model") or p:IsA("Folder") then
				for _, d in p:GetDescendants() do
					if esPanel(d) then
						table.insert(lista, d)
					end
				end
			end
		end
		return lista
	end
	for _, nombre in Config.domo.nombres do
		local m = workspace:FindFirstChild(nombre, true)
		if m and (m:IsA("Model") or m:IsA("Folder")) then
			for _, d in m:GetDescendants() do
				if esPanel(d) then
					table.insert(lista, d)
				end
			end
			if #lista > 0 then
				return lista
			end
		end
	end
	return lista
end

-- La cara del panel que mira al centro del domo (ahí va la textura).
local NORMALES = { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right, Enum.NormalId.Top, Enum.NormalId.Bottom }
local function caraInterior(p: BasePart)
	local haciaCentro = (centro - p.Position)
	if haciaCentro.Magnitude < 1e-3 then
		return Enum.NormalId.Bottom
	end
	haciaCentro = haciaCentro.Unit
	local mejor, cara = -2, Enum.NormalId.Front
	for _, n in NORMALES do
		local d = p.CFrame:VectorToWorldSpace(Vector3.FromNormalId(n)):Dot(haciaCentro)
		if d > mejor then
			mejor, cara = d, n
		end
	end
	return cara
end

--[[
	Marcos: barras en las aristas de los paneles Part (las 4 de su cara grande) y WedgePart (las 3 del triángulo).
	Las aristas compartidas por dos paneles se dibujan una vez. Las MeshPart/Union se saltan.
]]
local function aristas(p: BasePart)
	local s = p.Size
	local out = {}
	local function w(x, y, z)
		return p.CFrame:PointToWorldSpace(Vector3.new(x, y, z))
	end
	if p:IsA("WedgePart") then
		-- triángulo en el plano YZ (grosor en X): abajo-delante, abajo-detrás, arriba-detrás
		local a, b, c = w(0, -s.Y / 2, -s.Z / 2), w(0, -s.Y / 2, s.Z / 2), w(0, s.Y / 2, s.Z / 2)
		if s.X > math.min(s.Y, s.Z) then
			return out -- no es un panel fino
		end
		out = { { a, b }, { b, c }, { c, a } }
	elseif p:IsA("Part") and p.Shape == Enum.PartType.Block then
		local m = math.min(s.X, s.Y, s.Z)
		local hx, hy, hz = s.X / 2, s.Y / 2, s.Z / 2
		local q
		if m == s.X then
			q = { w(0, -hy, -hz), w(0, hy, -hz), w(0, hy, hz), w(0, -hy, hz) }
		elseif m == s.Y then
			q = { w(-hx, 0, -hz), w(hx, 0, -hz), w(hx, 0, hz), w(-hx, 0, hz) }
		else
			q = { w(-hx, -hy, 0), w(hx, -hy, 0), w(hx, hy, 0), w(-hx, hy, 0) }
		end
		out = { { q[1], q[2] }, { q[2], q[3] }, { q[3], q[4] }, { q[4], q[1] } }
	end
	return out
end

local function crearMarcos()
	local cfg = Config.domo.marcos
	if not cfg.crear or #marcos > 0 then
		return
	end
	local carpeta = Instance.new("Folder")
	carpeta.Name = "DomoMarcos"
	local vistos = {}
	local function clave(v: Vector3)
		return string.format("%d,%d,%d", math.round(v.X * 2), math.round(v.Y * 2), math.round(v.Z * 2))
	end
	for _, pa in paneles do
		for _, e in aristas(pa.part) do
			local a, b = e[1], e[2]
			local k1, k2 = clave(a), clave(b)
			local k = k1 < k2 and (k1 .. "|" .. k2) or (k2 .. "|" .. k1)
			local largo = (b - a).Magnitude
			if not vistos[k] and largo > 0.5 then
				vistos[k] = true
				local mid = (a + b) / 2
				local adentro = (centro - mid).Magnitude > 1e-3 and (centro - mid).Unit or Vector3.zero
				local bar = Instance.new("Part")
				bar.Name = "Marco"
				bar.Anchored, bar.CanCollide, bar.CanQuery, bar.CanTouch, bar.CastShadow = true, false, false, false, false
				bar.Material = cfg.material
				bar.Size = Vector3.new(cfg.grosor, cfg.grosor, largo + cfg.grosor)
				bar.CFrame = CFrame.lookAt(mid + adentro * cfg.grosor * 0.5, b + adentro * cfg.grosor * 0.5)
				bar.Parent = carpeta
				table.insert(marcos, bar)
			end
		end
	end
	carpeta.Parent = workspace
end

local function prepararPaneles()
	local partes = encontrarPartes()
	if #partes == 0 then
		return false
	end
	-- Centro del domo: el promedio en X/Z y la base (lo más bajo) en Y: así la "dirección" de cada panel es la de la cúpula.
	local suma, minY = Vector3.zero, math.huge
	for _, p in partes do
		suma += p.Position
		minY = math.min(minY, p.Position.Y)
	end
	local m = suma / #partes
	centro = Vector3.new(m.X, minY, m.Z)
	paneles = {}
	for _, p in partes do
		local pa: Panel = { part = p, pos = p.Position, tex = nil, retraso = 0 }
		if Config.domo.texturaEnPaneles and (p:IsA("Part") or p:IsA("WedgePart")) then
			local t = Instance.new("Texture")
			t.Name = "DomoTextura"
			t.Face = caraInterior(p)
			t.StudsPerTileU = Config.domo.estudiosPorMosaico
			t.StudsPerTileV = Config.domo.estudiosPorMosaico
			t.Transparency = 1
			t.Parent = p
			pa.tex = t
		end
		table.insert(paneles, pa)
	end
	crearMarcos()
	return true
end

local function calcularOla()
	if #paneles == 0 then
		return
	end
	local origen = Vector3.new(0, 1, 0)
	if Config.domo.ola == "palanca" then
		local pal = workspace:FindFirstChild(Config.palanca.nombre, true)
		if pal and pal:IsA("Model") then
			local d = pal:GetPivot().Position - centro
			d = Vector3.new(d.X, 0, d.Z)
			if d.Magnitude > 1 then
				origen = (d.Unit + Vector3.new(0, 0.35, 0)).Unit
			end
		end
	end
	local pos = {}
	for i, pa in paneles do
		pos[i] = pa.pos
	end
	local r = Logica.retrasosOla(pos, centro, origen, Config.transicion.ola)
	for i, pa in paneles do
		pa.retraso = r[i]
	end
end

----------------------------------------------------------------------
-- Estado visual: leer, mezclar y aplicar
----------------------------------------------------------------------

local function texturaId(clave)
	if not clave or clave == "" then
		return ""
	end
	return Config.texturas[clave] or ""
end

-- El retoque del tema (el ColorCorrection de Theme.apply), neutro en la plaza: manda DomoCC.
local function neutralizarTema()
	for _, e in Lighting:GetChildren() do
		-- (29/11/2026) ni el de la Caverna (CavernaCliente), que solo vale abajo
		if e:IsA("ColorCorrectionEffect") and e.Name ~= "DomoCC" and e.Name ~= "DomoRayo" and e.Name ~= "CavernaCC" then
			e.TintColor = Color3.new(1, 1, 1)
			e.Brightness, e.Contrast, e.Saturation = 0, 0, 0
		end
	end
end

-- Lo que pondría Theme.apply con el tema del lobby, en el formato de un cielo.
local function desdeTema(c)
	local t = temaFn and temaFn() or nil
	if not t then
		return nil
	end
	local post = t.post or Theme.POST
	local luz = {
		ClockTime = t.clockTime or 13.5,
		Brightness = t.brightness or 1.7,
		Ambient = t.ambient,
		OutdoorAmbient = t.ambient,
		EnvironmentDiffuseScale = t.envDiffuse or 0,
		EnvironmentSpecularScale = 0,
		FogColor = t.fog,
	}
	if base then
		luz.ColorShift_Top = base.ColorShift_Top
		luz.ColorShift_Bottom = base.ColorShift_Bottom
	end
	return {
		luz = luz,
		atm = { Density = t.atmosphere or 0.48, Offset = t.atmosOffset or 0.75, Color = t.fog, Decay = t.skyDecay or t.fog, Glare = t.glare or 0, Haze = t.haze or 2.4 },
		cc = { TintColor = post.tint or Color3.new(1, 1, 1), Brightness = post.brightness or 0, Contrast = post.contrast or 0, Saturation = post.saturation or 0 },
		bloom = post.bloom or 0.4,
		cielo = { CelestialBodiesShown = t.sun == true, SunAngularSize = t.sun and 7 or 0, MoonAngularSize = 0, StarCount = 0 },
	}
end

local function objetivo(c)
	local v = c.vidrio
	local tt = c.tema and desdeTema(c) or nil
	local luz = tt and tt.luz or c.luz
	if not tt then
		luz = table.clone(c.luz)
		luz.ClockTime = Logica.relojVisible(c.luz.ClockTime)
	end
	return {
		luz = luz,
		atm = tt and tt.atm or c.atmosfera,
		cc = tt and tt.cc or c.correccion,
		bloom = tt and tt.bloom or c.bloom,
		cielo = tt and tt.cielo or c.cielo,
		vidrio = {
			Color = v.Color,
			Transparency = v.Transparency,
			Reflectance = v.Reflectance,
			Material = v.Material,
			tex = texturaId(v.textura),
			texT = v.texturaTransparencia,
			texC = v.texturaColor,
		},
		marco = c.marco,
	}
end

local function foto()
	local a = atmosfera()
	local luz = {}
	for _, k in LUCES do
		luz[k] = (Lighting :: any)[k]
	end
	local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
	return {
		luz = luz,
		atm = { Density = a.Density, Offset = a.Offset, Color = a.Color, Decay = a.Decay, Glare = a.Glare, Haze = a.Haze },
		cc = { TintColor = cc.TintColor, Brightness = cc.Brightness, Contrast = cc.Contrast, Saturation = cc.Saturation },
		bloom = bloom and bloom.Intensity or 0,
	}
end

local function mezcla(a, b, u)
	if typeof(a) == "number" then
		return a + (b - a) * u
	elseif typeof(a) == "Color3" then
		return a:Lerp(b, u)
	end
	return u < 0.5 and a or b
end

-- Joroba de la niebla: 0 al principio y al final, 1 en `pico` (fracción de la transición).
local function joroba(u, pico)
	if u <= pico then
		return Logica.suave(u / pico)
	end
	return Logica.suave((1 - u) / (1 - pico))
end

local function aplicarAmbiente(desde, hacia, u)
	for k, v in hacia.luz do
		if k == "ClockTime" then
			Lighting.ClockTime = Logica.reloj(desde.luz.ClockTime or v, v, u)
		elseif desde.luz[k] ~= nil then
			(Lighting :: any)[k] = mezcla(desde.luz[k], v, u)
		end
	end
	local a = atmosfera()
	local j = joroba(u, Config.transicion.cambioSkybox)
	for k, v in hacia.atm do
		(a :: any)[k] = mezcla(desde.atm[k], v, u)
	end
	if u > 0 and u < 1 then
		a.Density = a.Density + (Config.transicion.nieblaPico - a.Density) * j
		a.Haze = a.Haze + (Config.transicion.hazePico - a.Haze) * j
	end
	for k, v in hacia.cc do
		(cc :: any)[k] = mezcla(desde.cc[k], v, u)
	end
	local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
	if bloom then
		bloom.Intensity = mezcla(desde.bloom, hacia.bloom, u)
	end
end

--[[
	(Mixing Line) Las nubes de cubos de neón del lobby (LobbyLife.SkyCloud) brillan
	demasiado en un cielo de noche: c.nubes = "noche" las apaga a azul oscuro y
	"tormenta" las pone grises. Sin c.nubes vuelven a ser como eran.
]]
local nubesOriginal = {}
local function pintarNubes(modo)
	local life = workspace:FindFirstChild("LobbyLife")
	if not life then
		return
	end
	for _, m in life:GetChildren() do
		if m.Name == "SkyCloud" then
			for _, p in m:GetDescendants() do
				if p:IsA("BasePart") then
					local o = nubesOriginal[p]
					if not o then
						o = { Color = p.Color, Material = p.Material, Transparency = p.Transparency }
						nubesOriginal[p] = o
						p.Destroying:Connect(function()
							nubesOriginal[p] = nil
						end)
					end
					if modo == "noche" then
						p.Material = Enum.Material.SmoothPlastic
						p.Color = o.Color:Lerp(Color3.fromRGB(30, 34, 62), 0.82)
						p.Transparency = math.max(o.Transparency, 0.6)
					elseif modo == "tormenta" then
						p.Material = Enum.Material.SmoothPlastic
						p.Color = o.Color:Lerp(Color3.fromRGB(96, 100, 112), 0.75)
						p.Transparency = math.max(o.Transparency, 0.45)
					else
						p.Material, p.Color, p.Transparency = o.Material, o.Color, o.Transparency
					end
				end
			end
		end
	end
end

local restaurarSkybox
local function ponerSkybox(c)
	pintarNubes(c.nubes)
	local s = sky()
	local cs = objetivo(c).cielo or c.cielo
	s.CelestialBodiesShown = cs.CelestialBodiesShown
	s.SunAngularSize = cs.SunAngularSize
	s.MoonAngularSize = cs.MoonAngularSize
	s.StarCount = cs.StarCount
	if c.tema then
		restaurarSkybox()
	elseif Logica.skyboxCompleto(c.skybox) then
		for _, k in CARAS do
			(s :: any)["Skybox" .. k] = c.skybox[k]
		end
		local giro = 0
		if c.resplandorAzimut and Config.alinearResplandor.activo then
			local d = Lighting:GetSunDirection()
			local azSol = math.deg(math.atan2(d.X, -d.Z))
			giro = Config.alinearResplandor.signo * (azSol - c.resplandorAzimut)
		end
		s.SkyboxOrientation = Vector3.new(0, giro, 0)
	end
end

function restaurarSkybox()
	if not skyOriginal then
		return
	end
	local s = sky()
	for _, k in CARAS do
		(s :: any)["Skybox" .. k] = skyOriginal[k]
	end
	s.SkyboxOrientation = skyOriginal.orient
end

-- Precarga las 6 caras del cielo que viene después (para que el cambio no muestre caras grises).
local function precargar(i)
	local c = Config.cielos[i]
	if not c or not Logica.skyboxCompleto(c.skybox) then
		return
	end
	task.spawn(function()
		local ids = {}
		for _, k in CARAS do
			table.insert(ids, c.skybox[k])
		end
		local t = texturaId(c.vidrio.textura)
		if t ~= "" then
			table.insert(ids, t)
		end
		pcall(function()
			ContentProvider:PreloadAsync(ids)
		end)
	end)
end

local estadoPaneles = nil -- lo último aplicado a los paneles (para mezclar desde ahí)

local function pintarPaneles(desde, hacia, t, instantaneo)
	local dur = Config.transicion.panel
	local brillo = Config.transicion.brillo
	local blanco = Color3.new(1, 1, 1)
	local listo = true
	for _, pa in paneles do
		local p = pa.part
		local u = instantaneo and 1 or math.clamp((t - pa.retraso) / dur, 0, 1)
		if u < 1 then
			listo = false
		end
		local e = Logica.suave(u)
		local flash = instantaneo and 0 or math.sin(math.pi * u) * brillo
		p.Color = desde.Color:Lerp(hacia.Color, e):Lerp(blanco, flash)
		p.Transparency = math.clamp(desde.Transparency + (hacia.Transparency - desde.Transparency) * e - flash * 0.5, 0, 1)
		p.Reflectance = desde.Reflectance + (hacia.Reflectance - desde.Reflectance) * e
		p.Material = u >= 0.5 and hacia.Material or desde.Material
		local tx = pa.tex
		if tx then
			if desde.tex == hacia.tex then
				tx.Texture = hacia.tex
				tx.Transparency = hacia.tex == "" and 1 or (desde.texT + (hacia.texT - desde.texT) * e)
			elseif u < 0.5 then
				tx.Texture = desde.tex
				tx.Transparency = desde.tex == "" and 1 or (desde.texT + (1 - desde.texT) * (u * 2))
			else
				tx.Texture = hacia.tex
				tx.Transparency = hacia.tex == "" and 1 or (1 + (hacia.texT - 1) * ((u - 0.5) * 2))
			end
			tx.Color3 = desde.texC:Lerp(hacia.texC, e)
		end
	end
	return listo
end

local function pintarMarcos(desde, hacia, u)
	if #marcos == 0 then
		return
	end
	local c = desde:Lerp(hacia, Logica.suave(u))
	for _, m in marcos do
		m.Color = c
	end
end

----------------------------------------------------------------------
-- Música
----------------------------------------------------------------------

local pistas = {}
local pistaActiva = nil
local function pista(nombre)
	local s = pistas[nombre]
	if not s then
		s = Instance.new("Sound")
		s.Name = nombre
		s.Looped = true
		s.Volume = 0
		s.Parent = SoundService
		pistas[nombre] = s
	end
	return s
end

local function musicaHacia(id: string, fundido: number)
	local A, B = pista("DomoMusicaA"), pista("DomoMusicaB")
	local anterior = pistaActiva
	if id == "" or not enLobby then
		pistaActiva = nil
	elseif not (anterior and anterior.SoundId == id) then
		local libre = (anterior == A) and B or A
		libre.SoundId = id
		libre.Volume = 0
		libre:Play()
		pistaActiva = libre
	end
	-- (18/11/2026) que la lista de la plaza calle o vuelva al cambiar de cielo
	if Cliente.alCambiarMusica then
		task.spawn(Cliente.alCambiarMusica, pistaActiva ~= nil, fundido)
	end
	for _, s in { pista("DomoMusicaA"), pista("DomoMusicaB") } do
		local meta = (s == pistaActiva) and volumenBase or 0
		local tw = TweenService:Create(s, TweenInfo.new(fundido, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Volume = meta })
		tw:Play()
		if meta == 0 then
			tw.Completed:Connect(function()
				if s.Volume <= 0.001 and s ~= pistaActiva then
					s:Stop()
				end
			end)
		end
	end
end

----------------------------------------------------------------------
-- La palanca (animación local)
----------------------------------------------------------------------

local palanca = { model = nil, bisagraC0 = nil, agujaC0 = nil, giroAguja = 0 }

local function buscarPalanca()
	if palanca.model and palanca.model.Parent then
		return palanca.model
	end
	local m = workspace:FindFirstChild(Config.palanca.nombre, true)
	if m and m:IsA("Model") then
		palanca.model = m
		local b = m:FindFirstChild("Bisagra", true)
		local a = m:FindFirstChild("Aguja", true)
		palanca.bisagraC0 = b and b.C0
		palanca.agujaC0 = a and a.C0
		calcularOla()
	end
	return palanca.model
end

local function tweenNumero(desde, hasta, info, alPaso)
	local v = Instance.new("NumberValue")
	v.Value = desde
	v.Changed:Connect(alPaso)
	local tw = TweenService:Create(v, info, { Value = hasta })
	tw.Completed:Connect(function()
		v:Destroy()
	end)
	tw:Play()
	return tw
end

local function sonidoPalanca()
	local id = Config.sonidos.palanca
	if id == "" then
		local ok, JuegoConfig = pcall(require, Modules:FindFirstChild("Config"))
		id = ok and JuegoConfig and JuegoConfig.sounds and JuegoConfig.sounds.uiClick or ""
	end
	local m = buscarPalanca()
	if id == "" or not m then
		return
	end
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = 0.7
	s.RollOffMaxDistance = 60
	s.Parent = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
	s:Play()
	s.Ended:Connect(function()
		s:Destroy()
	end)
end

local function dial(i, animar)
	local m = buscarPalanca()
	if not m then
		return
	end
	local c = Config.cielos[i]
	local aguja = m:FindFirstChild("Aguja", true)
	if aguja and palanca.agujaC0 then
		local meta = Logica.anguloAguja(i, #Config.cielos)
		-- siempre gira hacia delante (horario), dando la vuelta si hace falta
		local desde = palanca.giroAguja
		local hasta = meta
		while hasta < desde - 1e-3 do
			hasta += 360
		end
		if animar then
			tweenNumero(desde, hasta, TweenInfo.new(0.9, Enum.EasingStyle.Back, Enum.EasingDirection.Out), function(v)
				aguja.C0 = palanca.agujaC0 * CFrame.Angles(0, 0, math.rad(v))
			end)
		else
			aguja.C0 = palanca.agujaC0 * CFrame.Angles(0, 0, math.rad(hasta))
		end
		palanca.giroAguja = hasta % 360
	end
	local nucleo = m:FindFirstChild("orbe_nucleo", true)
	if nucleo and nucleo:IsA("BasePart") then
		if animar then
			TweenService:Create(nucleo, TweenInfo.new(1.2), { Color = c.pip }):Play()
		else
			nucleo.Color = c.pip
		end
	end
	local icono = m:FindFirstChild("Icono", true)
	local lbl = icono and icono:FindFirstChild("Texto", true)
	if lbl and lbl:IsA("TextLabel") then
		lbl.Text = c.icono
	end
	local nombre = m:FindFirstChild("Nombre", true)
	local lbl2 = nombre and nombre:FindFirstChild("Texto", true)
	if lbl2 and lbl2:IsA("TextLabel") then
		lbl2.Text = c.nombre
	end
end

local function tirarPalanca()
	local m = buscarPalanca()
	local b = m and m:FindFirstChild("Bisagra", true)
	if not (b and palanca.bisagraC0) then
		return
	end
	local giro = math.rad(Config.palanca.tirada - Config.palanca.reposo)
	local base = palanca.bisagraC0
	tweenNumero(0, 1, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In), function(v)
		b.C0 = base * CFrame.Angles(giro * v, 0, 0)
	end).Completed:Connect(function()
		sonidoPalanca()
		task.delay(0.35, function()
			tweenNumero(1, 0, TweenInfo.new(0.7, Enum.EasingStyle.Back, Enum.EasingDirection.Out), function(v)
				b.C0 = base * CFrame.Angles(giro * v, 0, 0)
			end)
		end)
	end)
end

----------------------------------------------------------------------
-- Relámpagos (solo en los cielos con relampagos = true)
----------------------------------------------------------------------

local function relampagos(miToken)
	task.spawn(function()
		while token == miToken and enLobby do
			task.wait(math.random(60, 140) / 10)
			if token ~= miToken or not enLobby then
				break
			end
			for _, fuerza in { 0.35, 0.2 } do
				rayo.Brightness = fuerza
				TweenService:Create(rayo, TweenInfo.new(0.18), { Brightness = 0 }):Play()
				task.wait(0.12)
			end
			if Config.sonidos.trueno ~= "" then
				local s = Instance.new("Sound")
				s.SoundId = Config.sonidos.trueno
				s.Volume = 0.5
				s.Parent = SoundService
				task.delay(math.random(5, 20) / 10, function()
					s:Play()
					s.Ended:Wait()
					s:Destroy()
				end)
			end
		end
	end)
end

----------------------------------------------------------------------
-- Cambiar de cielo
----------------------------------------------------------------------

local function indiceVisible()
	if modoOscuro and Config.modoOscuro == "noche" then
		return Logica.indice(Config.cielos, "noche") or indiceServidor
	end
	return indiceServidor
end

local function aplicar(i: number, instantaneo: boolean)
	local c = Config.cielos[i]
	if not c then
		return
	end
	token += 1
	local miToken = token
	local anterior = indice
	indice = i
	local hacia = objetivo(c)
	cc.Enabled = enLobby
	if not enLobby then
		return
	end
	neutralizarTema()
	local desdePaneles = estadoPaneles or (anterior > 0 and objetivo(Config.cielos[anterior]).vidrio) or hacia.vidrio
	local marcoDesde = anterior > 0 and Config.cielos[anterior].marco or c.marco
	if instantaneo or anterior == 0 then
		aplicarAmbiente(foto(), hacia, 1)
		ponerSkybox(c)
		pintarPaneles(hacia.vidrio, hacia.vidrio, 0, true)
		pintarMarcos(c.marco, c.marco, 1)
		estadoPaneles = hacia.vidrio
		musicaHacia(c.musica, 0.8)
	else
		local desde = foto()
		local dur = Config.transicion.duracion
		local durPaneles = Config.transicion.ola + Config.transicion.panel
		local t0 = os.clock()
		local skyboxPuesto = false
		musicaHacia(c.musica, Config.musica.fundido)
		local con
		con = RunService.Heartbeat:Connect(function()
			if token ~= miToken then
				con:Disconnect()
				return
			end
			local t = os.clock() - t0
			local u = math.clamp(t / dur, 0, 1)
			aplicarAmbiente(desde, hacia, u)
			if not skyboxPuesto and u >= Config.transicion.cambioSkybox then
				skyboxPuesto = true
				ponerSkybox(c)
			end
			local tp = t - dur * 0.15 -- la ola arranca un poco después del tirón
			local listos = pintarPaneles(desdePaneles, hacia.vidrio, math.max(tp, 0), false)
			pintarMarcos(marcoDesde, c.marco, math.clamp(tp / durPaneles, 0, 1))
			if u >= 1 and listos then
				estadoPaneles = hacia.vidrio
				con:Disconnect()
			end
		end)
	end
	if c.relampagos then
		relampagos(miToken)
	end
	precargar(Logica.siguiente(i, #Config.cielos))
	for _, fn in oyentes do
		task.spawn(fn, c, (Modules:FindFirstChild("DomoCielosEstado") :: any):GetAttribute("Jugador"))
	end
end

----------------------------------------------------------------------
-- API
----------------------------------------------------------------------

function Cliente.start()
	if iniciado then
		return Cliente
	end
	iniciado = true
	base = {}
	for _, k in LUCES do
		base[k] = (Lighting :: any)[k]
	end
	cc = propio("ColorCorrectionEffect", "DomoCC")
	rayo = propio("ColorCorrectionEffect", "DomoRayo")
	rayo.Brightness = 0
	sky()
	-- (18/11/2026) Tirar de la palanca abre el tablero para ELEGIR el cielo
	-- (SelectorCielos); el servidor lo pone para todos (DomoElegir).
	game:GetService("ProximityPromptService").PromptTriggered:Connect(function(prompt)
		local pal = buscarPalanca()
		if not (pal and prompt:IsDescendantOf(pal)) then
			return
		end
		local ok, Selector = pcall(require, script.Parent:WaitForChild("SelectorCielos"))
		if not ok then
			return
		end
		local pg = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
		local capa = pg:FindFirstChild("SelectorCielosGui")
		if not capa then
			capa = Instance.new("ScreenGui")
			capa.Name = "SelectorCielosGui"
			capa.IgnoreGuiInset = true
			capa.ResetOnSpawn = false
			capa.DisplayOrder = 55
			capa.ZIndexBehavior = Enum.ZIndexBehavior.Sibling -- (si no, el título en mapa de bits queda debajo)
			capa.Parent = pg
		end
		Selector.abrir(capa, {
			cielos = Config.cielos,
			actual = indiceServidor,
			alElegir = function(i)
				local okR, r = pcall(function()
					return Modules:WaitForChild("Remotes"):WaitForChild("DomoElegir", 5):InvokeServer(i)
				end)
				return okR and r or { ok = false, motivo = "no se pudo" }
			end,
		})
	end)
	local estado = Modules:WaitForChild("DomoCielosEstado")
	indiceServidor = estado:GetAttribute("Indice") or Logica.indice(Config.cielos, Config.cieloInicial) or 1
	-- Los paneles pueden tardar en existir (el lobby se arma al entrar): se buscan unos segundos.
	task.spawn(function()
		for _ = 1, 30 do
			if prepararPaneles() then
				calcularOla()
				if indice > 0 and enLobby then
					pintarPaneles(objetivo(Config.cielos[indice]).vidrio, objetivo(Config.cielos[indice]).vidrio, 0, true)
					pintarMarcos(Config.cielos[indice].marco, Config.cielos[indice].marco, 1)
				end
				break
			end
			task.wait(2)
		end
		if #paneles == 0 then
			warn("[DomoCielos] No encontré los paneles del domo (etiqueta '" .. Config.domo.etiqueta .. "' o un Model llamado Domo/Dome/Cupula). El cielo cambia igual.")
		end
	end)
	task.spawn(function()
		for _ = 1, 30 do
			if buscarPalanca() then
				dial(indiceVisible(), false)
				break
			end
			task.wait(2)
		end
	end)
	aplicar(indiceVisible(), true)
	local ultimoCambio = estado:GetAttribute("Cambio") or 0
	estado:GetAttributeChangedSignal("Cambio"):Connect(function()
		local cambio = estado:GetAttribute("Cambio") or 0
		if cambio == ultimoCambio then
			return
		end
		ultimoCambio = cambio
		indiceServidor = estado:GetAttribute("Indice") or indiceServidor
		tirarPalanca()
		dial(indiceServidor, true)
		local i = indiceVisible()
		if i ~= indice then
			aplicar(i, false)
		end
	end)
	return Cliente
end

function Cliente.lobby(on: boolean)
	if on == enLobby then
		return
	end
	enLobby = on
	if on then
		indice = 0
		aplicar(indiceVisible(), true)
		Cliente._repasarPaneles()
	else
		token += 1
		cc.Enabled = false
		rayo.Brightness = 0
		restaurarSkybox()
		pintarNubes(nil)
		musicaHacia("", 0.8)
	end
end

function Cliente.reaplicar()
	if enLobby and indice > 0 then
		local c = Config.cielos[indice]
		neutralizarTema()
		aplicarAmbiente(foto(), objetivo(c), 1)
		ponerSkybox(c)
	end
end

-- (Mixing Line) de dónde sale el cielo "de siempre": fn() -> Lobby.themeFor(oscuro)
function Cliente.tema(fn)
	temaFn = fn
end

-- (Mixing Line) la cúpula se rehízo (al volver a la plaza): buscar otra vez sus paneles
local function repasarPaneles()
	local vivos = #paneles > 0 and paneles[1].part.Parent ~= nil
	if vivos then
		return
	end
	task.spawn(function()
		for _ = 1, 20 do
			if prepararPaneles() then
				calcularOla()
				if indice > 0 and enLobby then
					local v = objetivo(Config.cielos[indice]).vidrio
					pintarPaneles(v, v, 0, true)
					estadoPaneles = v
				end
				return
			end
			task.wait(1)
		end
	end)
end
Cliente._repasarPaneles = repasarPaneles

function Cliente.tieneMusica()
	local c = Config.cielos[indice > 0 and indice or indiceVisible()]
	return enLobby and c ~= nil and c.musica ~= ""
end

function Cliente.volumen(v: number)
	volumenBase = v
	if pistaActiva then
		pistaActiva.Volume = v
	end
end

function Cliente.oscuro(on: boolean)
	modoOscuro = on
	local i = indiceVisible()
	if iniciado and i ~= indice then
		aplicar(i, false)
	end
end

function Cliente.actual()
	local c = Config.cielos[indice]
	return c and c.id
end

function Cliente.alCambiar(fn)
	table.insert(oyentes, fn)
end

-- Solo para probar en Studio (no cambia el cielo de los demás).
function Cliente.aplicarLocal(id: string, instantaneo: boolean?)
	local i = Logica.indice(Config.cielos, id)
	if i then
		aplicar(i, instantaneo == true)
	end
end

return Cliente
