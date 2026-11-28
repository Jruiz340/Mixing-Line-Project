--!strict
--[[
	ConstruirZonaCampanas (ModuleScript) · construye el Model de «La Campanería» desde ZonaCampanasData.
	El Model se llama "Game_campanas" (Lobby.spec / LobbyMinigames lo buscan con ese nombre).

	local CZ = require(ReplicatedStorage.Minijuegos.Campanas.ConstruirZonaCampanas)
	local zona = CZ.construir(marcoCFrame, workspace.Lobby)   -- marcoCFrame: +Z local mira a la plaza (centro = Lobby.minigameAt("campanas"))
	local a = CZ.ancla(zona, "PuntoCampana_3")                 -- Attachment ; CZ.anclas(zona) -> {nombre = Attachment}
	CZ.riel(zona, 3, 5, true)                                  -- luz 5 (de 7, 7 = arriba) del raíl de la campana 3
	CZ.circulo(zona, 3, "yo")                                  -- libre | humano | yo | automata
	CZ.balancear(zona, 3, 1)                                   -- la campana 3 se balancea al tañer (fuerza 0..1)
	CZ.campanaMayor(zona, 1)                                   -- la mayor de la torre (frase perfecta)
	CZ.horno(zona, 0.8)                                        -- brillo de la boca del horno de Tío Crisol (0..1)

	- Todas las Parts ancladas. CanCollide en suelo, pabellón, torre y horno (piezas grandes); el resto es decorado sin colisión
	  ni consultas; CastShadow sólo en piezas grandes -> barato en móvil (~475 Parts, 3 luces).
	- 'rol': campana_<i>, circulo_<i>, sensor_<i> (cilindro invisible: el servidor mira quién pisa), riel_<i>_<j>, placa_<i>,
	  campana_mayor, horno_boca, rotulo (SurfaceGui con el título, opcional).
]]
local TweenService = game:GetService("TweenService")
local Data = require(script.Parent:WaitForChild("ZonaCampanasData")) :: any

local CZ = {}
CZ.NOMBRE = "Game_campanas"
CZ.CAMPANAS = Data.CAMPANAS
CZ.LUCES_RIEL = 7
local COLISION = { Suelo = true, Pabellon = true, Torre = true, Horno = true, Golem = true }
local GRANDES = 3.0
local roles: { [Model]: { [string]: { BasePart } } } = setmetatable({}, { __mode = "k" }) :: any
local prefijos: { [Model]: { [string]: { BasePart } } } = setmetatable({}, { __mode = "k" }) :: any

local function cf(p): CFrame
	local r = p.rot
	return CFrame.new(p.center[1], p.center[2], p.center[3]) * CFrame.Angles(math.rad(r[1]), math.rad(r[2]), math.rad(r[3]))
end

function CZ.construir(marco: CFrame, padre: Instance?): Model
	local modelo = Instance.new("Model")
	modelo.Name = CZ.NOMBRE
	local grupos: { [string]: Folder } = {}
	local n = 0
	for _, p in Data.parts do
		if p.render_solo then continue end
		local g = grupos[p.grupo]
		if not g then
			g = Instance.new("Folder"); g.Name = p.grupo; g.Parent = modelo; grupos[p.grupo] = g
		end
		local part = Instance.new("Part")
		part.Name = p.name
		if p.shape == "Cylinder" then part.Shape = Enum.PartType.Cylinder
		elseif p.shape == "Ball" then part.Shape = Enum.PartType.Ball end
		part.Size = Vector3.new(p.size[1], p.size[2], p.size[3])
		part.CFrame = marco * cf(p)
		part.Color = Color3.fromHex(p.color)
		part.Material = (Enum.Material :: any)[p.material]
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		part.Anchored = true
		local grande = math.max(p.size[1], p.size[2], p.size[3]) >= GRANDES
		part.CanCollide = (p.colision == true or (COLISION[p.grupo] == true and grande)) and p.sensor ~= true
		part.CanQuery = part.CanCollide or p.sensor == true or p.rol ~= nil
		part.CanTouch = p.sensor == true
		part.CastShadow = grande and p.material ~= "Neon" and p.sensor ~= true
		if p.transparency then part.Transparency = p.transparency end
		if p.rol then part:SetAttribute("Rol", p.rol) end
		part:SetAttribute("CFrameBase", part.CFrame)
		if p.luz then
			local L = Instance.new("PointLight")
			L.Color = Color3.fromHex(p.luz.color); L.Brightness = p.luz.brillo; L.Range = p.luz.rango
			L.Shadows = p.luz.sombras == true
			L.Parent = part
		end
		part.Parent = g
		n += 1
	end
	-- la boca del horno siempre lleva su luz (late con las brasas de Tío Crisol)
	local boca = modelo:FindFirstChild("Horno_Boca", true) :: BasePart?
	if boca and not boca:FindFirstChildOfClass("PointLight") then
		local L = Instance.new("PointLight"); L.Color = Color3.fromHex("#FF8A3A"); L.Brightness = 1.5; L.Range = 12; L.Parent = boca
	end
	local raiz = Instance.new("Part")
	raiz.Name = "Anclas"; raiz.Size = Vector3.new(1, 1, 1); raiz.Transparency = 1; raiz.Anchored = true
	raiz.CanCollide = false; raiz.CanQuery = false; raiz.CanTouch = false; raiz.CFrame = marco; raiz.Parent = modelo
	for _, a in Data.anclas do
		local at = Instance.new("Attachment")
		at.Name = a.name
		local pos = Vector3.new(a.pos[1], a.pos[2], a.pos[3])
		at.CFrame = if a.mira then CFrame.lookAt(pos, Vector3.new(a.mira[1], a.mira[2], a.mira[3])) else CFrame.new(pos)
		if a.fov then at:SetAttribute("FOV", a.fov) end
		at:SetAttribute("Desc", a.desc)
		at.Parent = raiz
	end
	modelo.PrimaryPart = raiz
	modelo:SetAttribute("Partes", n)
	modelo.Parent = padre
	return modelo
end

function CZ.anclas(zona: Model): { [string]: Attachment }
	local out = {}
	local raiz = zona:FindFirstChild("Anclas")
	if raiz then for _, a in raiz:GetChildren() do if a:IsA("Attachment") then out[a.Name] = a end end end
	return out
end

function CZ.ancla(zona: Model, nombre: string): Attachment?
	local raiz = zona:FindFirstChild("Anclas")
	local a = raiz and raiz:FindFirstChild(nombre)
	return if a and a:IsA("Attachment") then a else nil
end

local function indice(zona: Model)
	if roles[zona] then return end
	local r, pf = {}, {}
	for _, d in zona:GetDescendants() do
		if d:IsA("BasePart") then
			local rol = d:GetAttribute("Rol")
			if type(rol) == "string" then r[rol] = r[rol] or {}; table.insert(r[rol], d) end
			local i = d.Name:match("^Campana_(%d)_")
			local k = if i then "campana_" .. i elseif d.Name:find("^CampanaMayor_") and not d.Name:find("Cuerda") and not d.Name:find("Polea") then "mayor" else nil
			if k then pf[k] = pf[k] or {}; table.insert(pf[k], d) end
		end
	end
	roles[zona], prefijos[zona] = r, pf
end
function CZ.porRol(zona: Model, rol: string): { BasePart }
	indice(zona)
	return roles[zona][rol] or {}
end
function CZ.unoPorRol(zona: Model, rol: string): BasePart?
	return CZ.porRol(zona, rol)[1]
end

-- luz j (1 = abajo, junto a la campana · 7 = arriba) del raíl de la campana i
function CZ.riel(zona: Model, i: number, j: number, encendido: boolean, brillo: number?)
	local p = CZ.unoPorRol(zona, ("riel_%d_%d"):format(i, j))
	if not p then return end
	local c = CZ.CAMPANAS[i]
	p.Material = if encendido then Enum.Material.Neon else Enum.Material.Glass
	p.Color = if encendido then Color3.fromHex(c.color):Lerp(Color3.new(1, 1, 1), (brillo or 0) * 0.35) else Color3.fromHex("#5A4A3A")
	local s = if encendido then 0.36 * (1 + 0.35 * (brillo or 0)) else 0.36
	p.Size = Vector3.new(s, s, s)
end
function CZ.apagarRieles(zona: Model)
	for i = 1, #CZ.CAMPANAS do for j = 1, CZ.LUCES_RIEL do CZ.riel(zona, i, j, false) end end
end

-- círculo del suelo: libre (apagado) · humano (color) · yo (color + Neon) · automata (latón)
function CZ.circulo(zona: Model, i: number, estado: string)
	local p = CZ.unoPorRol(zona, "circulo_" .. i)
	if not p then return end
	local c = Color3.fromHex(CZ.CAMPANAS[i].color)
	if estado == "yo" then p.Material = Enum.Material.Neon; p.Color = c:Lerp(Color3.new(1, 1, 1), 0.2)
	elseif estado == "humano" then p.Material = Enum.Material.SmoothPlastic; p.Color = c
	elseif estado == "automata" then p.Material = Enum.Material.Metal; p.Color = Color3.fromHex("#B48F55")
	else p.Material = Enum.Material.SmoothPlastic; p.Color = c:Lerp(Color3.fromHex("#6B5A48"), 0.55) end
end

-- balanceo de una campana alrededor de su asa (eje = tangente del arco); fuerza 0..1
local balanceos: { [any]: any } = setmetatable({}, { __mode = "k" }) :: any
local function balancearPiezas(zona: Model, piezas: { BasePart }, fuerza: number, dur: number)
	if #piezas == 0 then return end
	local previo = balanceos[piezas]            -- un tañido nuevo corta el balanceo anterior de esa campana
	if previo then previo.t1:Cancel(); previo.t2:Cancel(); previo.con:Disconnect(); previo.v:Destroy() end
	local arriba = piezas[1]
	for _, p in piezas do if p.Position.Y > arriba.Position.Y then arriba = p end end
	local eje = (arriba:GetAttribute("CFrameBase") :: CFrame?) or arriba.CFrame
	local base: { [BasePart]: CFrame } = {}
	for _, p in piezas do base[p] = (p:GetAttribute("CFrameBase") :: CFrame?) or p.CFrame end
	-- eje de giro: horizontal y tangente al arco (perpendicular a la línea centro de la zona -> campana)
	local centro = if zona.PrimaryPart then zona.PrimaryPart.Position else Vector3.zero
	local radial = Vector3.new(eje.Position.X - centro.X, 0, eje.Position.Z - centro.Z)
	local ejeGiro = if radial.Magnitude > 0.1 then radial.Unit:Cross(Vector3.yAxis) else Vector3.xAxis
	local v = Instance.new("NumberValue")
	local con = v.Changed:Connect(function(a: number)
		local giro = CFrame.new(eje.Position) * CFrame.fromAxisAngle(ejeGiro, math.rad(a)) * CFrame.new(-eje.Position)
		for p, c in base do p.CFrame = giro * c end
	end)
	local amp = 14 * math.clamp(fuerza, 0, 1)
	local t1 = TweenService:Create(v, TweenInfo.new(dur * 0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Value = amp })
	local t2 = TweenService:Create(v, TweenInfo.new(dur * 0.75, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), { Value = 0 })
	local yo = { t1 = t1, t2 = t2, con = con, v = v }
	balanceos[piezas] = yo
	t1.Completed:Connect(function(estado) if estado == Enum.PlaybackState.Completed then t2:Play() end end)
	t2.Completed:Connect(function(estado)
		if estado ~= Enum.PlaybackState.Completed then return end
		con:Disconnect(); v:Destroy(); for p, c in base do p.CFrame = c end
		if balanceos[piezas] == yo then balanceos[piezas] = nil end
	end)
	t1:Play()
end
function CZ.balancear(zona: Model, i: number, fuerza: number?)
	indice(zona)
	balancearPiezas(zona, prefijos[zona]["campana_" .. i] or {}, fuerza or 1, 0.7)
end
function CZ.campanaMayor(zona: Model, fuerza: number?)
	indice(zona)
	balancearPiezas(zona, prefijos[zona]["mayor"] or {}, fuerza or 1, 1.6)
end

function CZ.horno(zona: Model, intensidad: number)
	local p = CZ.unoPorRol(zona, "horno_boca")
	if not p then return end
	local k = math.clamp(intensidad, 0, 1)
	p.Color = Color3.fromHex("#B8461E"):Lerp(Color3.fromHex("#FFC266"), k)
	local luz = p:FindFirstChildOfClass("PointLight")
	if luz then TweenService:Create(luz, TweenInfo.new(0.15), { Brightness = 0.6 + 2.4 * k }):Play() end
end

return CZ
