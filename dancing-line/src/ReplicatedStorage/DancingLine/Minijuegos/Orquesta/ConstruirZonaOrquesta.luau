--!strict
--[[
	ConstruirZonaOrquesta (ModuleScript) · construye el Model de «La Orquesta del Granero» desde ZonaOrquestaData (sustituye a Lluvia de Notas).

	local CZ = require(ReplicatedStorage.Minijuegos.Orquesta.ConstruirZonaOrquesta)
	local zona = CZ.construir(marcoCFrame, workspace.Lobby)   -- marcoCFrame: +Z local mira a la plaza (centro = Lobby.MINIGAMES.notes)
	local a = CZ.ancla(zona, "PuntoAtril")                     -- Attachment ; CZ.anclas(zona) -> {nombre = Attachment}
	CZ.farol(zona, "Izq", true)                                 -- farol de entrada de la sección (se enciende 1 tiempo antes)
	CZ.rosa(zona, "Arr", true)                                  -- brazo de la rosa del atril resaltado
	CZ.ovacion(zona, 0.65)                                      -- aguja + luces del ovaciómetro (0..1)
	CZ.asientos(zona)                                           -- {Izq = {CFrame x4}, ...}: dónde sentar a los animales músicos
	CZ.enPublico(zona, pos)                                     -- ¿está en la explanada? (puede aplaudir)

	- Todas las Parts ancladas. CanCollide en lo marcado 'colision', gradas, tarima, atril y balas del público; el resto es decorado
	  sin colisión ni consultas; CastShadow sólo en piezas grandes -> barato en móvil (~650 Parts, 21 luces, la mayoría pequeñas).
	- 'rol': farol_<sec> (PointLight a 0 hasta el aviso), rosa_<sec>, luz_ovacion_1..5, aguja_ovacion, rotulo (SurfaceGui con el título),
	  zona_publico (sensor invisible: quien esté dentro puede aplaudir). 'superficie' = atril (ProximityPrompt «Dirigir»).
]]
local TweenService = game:GetService("TweenService")
local Data = require(script.Parent:WaitForChild("ZonaOrquestaData")) :: any

local CZ = {}
CZ.SECCIONES = Data.SECCIONES
local COLISION = { Suelo = true, Tarima = true, Atril = true, Gradas = true, Concha = true, Granero = true }
local GRANDES = 3.0

local function cf(p): CFrame
	local r = p.rot
	return CFrame.new(p.center[1], p.center[2], p.center[3]) * CFrame.Angles(math.rad(r[1]), math.rad(r[2]), math.rad(r[3]))
end

function CZ.construir(marco: CFrame, padre: Instance?): Model
	local modelo = Instance.new("Model")
	modelo.Name = "Zona_OrquestaGranero"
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
		part.CanCollide = (p.colision == true or (COLISION[p.grupo] == true and grande) or p.name:find("Poste") ~= nil
			or p.name:find("^Torre$") ~= nil or p.name:find("^Grada_%a+$") ~= nil or p.name:find("^Bala_Publico$") ~= nil) and p.sensor ~= true
		if p.sensor then part.CanCollide = false end
		part.CanQuery = part.CanCollide or p.sensor == true or p.rol ~= nil
		part.CanTouch = p.sensor == true
		part.CastShadow = grande and p.material ~= "Neon"
		if p.transparency then part.Transparency = p.transparency end
		if p.rol then part:SetAttribute("Rol", p.rol) end
		if p.superficie then part:SetAttribute("Superficie", true) end
		if p.rol then part:SetAttribute("CFrameBase", part.CFrame) end
		if p.luz then
			local L: Light
			if p.luz.tipo == "SpotLight" then
				local s = Instance.new("SpotLight"); s.Angle = p.luz.angulo or 40; s.Face = (Enum.NormalId :: any)[p.luz.cara or "Front"]; L = s
			else
				L = Instance.new("PointLight")
			end
			L.Color = Color3.fromHex(p.luz.color); L.Brightness = p.luz.brillo; (L :: any).Range = p.luz.rango
			L.Shadows = p.luz.sombras == true
			L.Parent = part
		end
		part.Parent = g
		n += 1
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

local function porRol(zona: Model, rol: string): BasePart?
	for _, d in zona:GetDescendants() do
		if d:IsA("BasePart") and d:GetAttribute("Rol") == rol then return d end
	end
	return nil
end
CZ.porRol = porRol

-- farol de entrada: encendido = Neon + PointLight; apagado = cristal oscuro (no depende sólo del color: también se hincha)
function CZ.farol(zona: Model, sec: string, encendido: boolean, dur: number?)
	local p = porRol(zona, "farol_" .. sec)
	if not p then return end
	local s = CZ.SECCIONES[sec]
	local luz = p:FindFirstChildOfClass("PointLight")
	p.Material = if encendido then Enum.Material.Neon else Enum.Material.Glass
	p.Color = if encendido then Color3.fromHex(s.claro) else Color3.fromHex("#6B5A48")
	if luz then TweenService:Create(luz, TweenInfo.new(dur or 0.08), { Brightness = if encendido then 3 else 0 }):Play() end
	local base = p:GetAttribute("CFrameBase") :: CFrame?
	if base then p.Size = if encendido then Vector3.new(1.3, 1.3, 1.3) else Vector3.new(1, 1, 1) end
end

function CZ.rosa(zona: Model, sec: string, activo: boolean)
	local p = porRol(zona, "rosa_" .. sec)
	if not p then return end
	local s = CZ.SECCIONES[sec]
	p.Material = if activo then Enum.Material.Neon else Enum.Material.SmoothPlastic
	p.Color = Color3.fromHex(if activo then s.claro else s.color)
end

-- ovaciómetro: aguja de -80° (vacío) a +80° (lleno) y 5 luces por quintos
function CZ.ovacion(zona: Model, frac: number)
	frac = math.clamp(frac, 0, 1)
	local ag = porRol(zona, "aguja_ovacion")
	local eje = zona:FindFirstChild("Ovacion_Eje", true) :: BasePart?
	if ag and eje then
		local ang = math.rad(-80 + 160 * frac)
		local c = eje.CFrame * CFrame.Angles(0, 0, -ang) * CFrame.new(0, 0.9, -0.05)
		TweenService:Create(ag, TweenInfo.new(0.25, Enum.EasingStyle.Back), { CFrame = c }):Play()
	end
	for k = 1, 5 do
		local l = porRol(zona, "luz_ovacion_" .. k)
		if l then
			local on = frac >= k / 5 - 1e-6
			l.Material = if on then Enum.Material.Neon else Enum.Material.Glass
			l.Color = if on then Color3.fromHex(if k == 5 then "#F4CB70" else "#FFD49A") else Color3.fromHex("#5A4A3A")
		end
	end
end

-- CFrames de los 16 asientos (4 por sección) en el mundo: {Izq = {cf1..cf4}, ...}; mira al atril
function CZ.asientos(zona: Model): { [string]: { CFrame } }
	local A = CZ.anclas(zona)
	local out = {}
	for sec in CZ.SECCIONES do
		out[sec] = {}
		for k = 1, 4 do
			local a = A["PuntoMusico_" .. sec .. "_" .. k]
			if a then out[sec][k] = a.WorldCFrame end
		end
	end
	return out
end

-- ¿está 'pos' dentro de la explanada del público?
function CZ.enPublico(zona: Model, pos: Vector3): boolean
	local s = porRol(zona, "zona_publico")
	if not s then return false end
	local l = s.CFrame:PointToObjectSpace(pos)
	return math.abs(l.X) <= s.Size.X / 2 and math.abs(l.Y) <= s.Size.Y / 2 + 4 and math.abs(l.Z) <= s.Size.Z / 2
end

return CZ
