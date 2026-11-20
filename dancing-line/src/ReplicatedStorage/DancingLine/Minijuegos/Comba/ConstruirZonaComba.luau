--!strict
--[[
	ConstruirZonaComba (ModuleScript) · construye el Model de la zona «La Comba de los Golems» desde ZonaCombaData.

	local CZ = require(ReplicatedStorage.Minijuegos.Comba.ConstruirZonaComba)
	local zona = CZ.construir(marcoCFrame, workspace.Lobby)   -- marcoCFrame: +Z local mira a la plaza (gameFrame("tiles"))
	local a = CZ.ancla(zona, "PuntoSalto_01")                  -- Attachment (WorldCFrame) ; CZ.anclas(zona) -> {nombre = Attachment}
	CZ.marcador(zona, 7, 12)                                    -- enciende 7 de las 12 lámparas del marcador de supervivientes
	CZ.animarPendulos(zona, fnReloj)                            -- campana y metrónomo de adorno (cliente)

	- Todas las Parts ancladas. CanCollide sólo en lo marcado 'colision' (tarima, pedestales, escalones…), en el suelo, bancos grandes y postes;
	  el resto es decorado sin colisión ni consultas (CanQuery/CanTouch apagados) y CastShadow sólo en piezas grandes -> barato en móvil.
	- 'render_solo' (la cuerda de muestra de los renders) NO se construye: la cuerda real es el Beam de VFXComba.crearCuerda.
	- 'luz' crea PointLight/SpotLight; 'superficie' marca las Parts del cartel (pon tu SurfaceGui: récord y "7 / 12");
	  'sensor' = PadEntrada (Touched -> unirse a la cola); 'rol = superviviente' = las 12 lámparas del marcador.
]]
local RunService = game:GetService("RunService")
local Data = require(script.Parent:WaitForChild("ZonaCombaData")) :: any

local CZ = {}
local COLISION = { Suelo = true, Bancos = true }
local GRANDES = 3.0   -- arista mínima para proyectar sombra / colisionar por grupo

local function cf(p): CFrame
	local r = p.rot
	return CFrame.new(p.center[1], p.center[2], p.center[3]) * CFrame.Angles(math.rad(r[1]), math.rad(r[2]), math.rad(r[3]))
end

function CZ.construir(marco: CFrame, padre: Instance?): Model
	local modelo = Instance.new("Model")
	modelo.Name = "Zona_CombaGolems"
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
		part.CanCollide = p.colision == true or (COLISION[p.grupo] == true and grande) or p.name:find("Poste") ~= nil
			or p.name:find("Torre") ~= nil or p.sensor == true
		part.CanQuery = part.CanCollide or p.sensor == true or p.rol ~= nil
		part.CanTouch = p.sensor == true
		part.CastShadow = grande and p.material ~= "Neon"
		if p.transparency then part.Transparency = p.transparency end
		if p.rol then part:SetAttribute("Rol", p.rol) end
		if p.superficie then part:SetAttribute("Superficie", true) end
		if p.gira then
			part:SetAttribute("GiraAmp", p.gira.amp); part:SetAttribute("GiraBpm", p.gira.bpm); part:SetAttribute("GiraEje", p.gira.eje or "Z")
			part:SetAttribute("CFrameBase", part.CFrame)
		end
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
	-- anclas: Part invisible en el origen del marco con Attachments orientados (lookAt)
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

-- Sitio de salto k (1..12) en coordenadas del mundo, mirando a la cámara de juego
function CZ.sitio(zona: Model, k: number): CFrame
	local a = CZ.ancla(zona, ("PuntoSalto_%02d"):format(math.clamp(k, 1, 12)))
	return if a then a.WorldCFrame else (zona.PrimaryPart :: BasePart).CFrame
end

-- Marcador de supervivientes: 'vivos' lámparas encendidas de 'total' (las sobrantes, apagadas y oscuras)
local ENCENDIDA, APAGADA, VACIA = Color3.fromHex("FFD49A"), Color3.fromHex("6E2620"), Color3.fromHex("3A2619")
function CZ.marcador(zona: Model, vivos: number, total: number)
	for _, d in zona:GetDescendants() do
		if d:IsA("BasePart") and d:GetAttribute("Rol") == "superviviente" then
			local k = tonumber(string.match(d.Name, "_(%d+)$")) or 0
			if k <= vivos then d.Material = Enum.Material.Neon; d.Color = ENCENDIDA
			elseif k <= total then d.Material = Enum.Material.SmoothPlastic; d.Color = APAGADA
			else d.Material = Enum.Material.SmoothPlastic; d.Color = VACIA end
		end
	end
end

-- péndulos de adorno (campana con bpm 0 = sólo cuando la tocas con CZ.tocarCampana; metrónomo al compás). Cliente.
local campanaHasta = 0
function CZ.tocarCampana(dur: number?) campanaHasta = os.clock() + (dur or 1.2) end

function CZ.animarPendulos(zona: Model, reloj: (() -> number)?, bpmFn: (() -> number)?): RBXScriptConnection
	local lista = {}
	for _, d in zona:GetDescendants() do
		if d:IsA("BasePart") and d:GetAttribute("GiraAmp") then table.insert(lista, d) end
	end
	return RunService.RenderStepped:Connect(function()
		local t = if reloj then reloj() else os.clock()
		for _, p in lista do
			local amp, bpm = p:GetAttribute("GiraAmp") :: number, p:GetAttribute("GiraBpm") :: number
			local base = p:GetAttribute("CFrameBase") :: CFrame
			local a
			if bpm == 0 then   -- campana: oscila amortiguada tras tocarla
				local q = campanaHasta - os.clock()
				a = if q > 0 then math.rad(amp) * math.sin(os.clock() * 14) * q else 0
			else
				local b = if bpmFn then bpmFn() else bpm
				a = math.rad(amp) * math.sin(math.pi * t * b / 60)   -- extremo en cada tiempo
			end
			if p:GetAttribute("GiraEje") == "X" then   -- campana (cilindro vertical: eje local X = arriba): cuelga de su parte alta
				p.CFrame = base * CFrame.new(p.Size.X / 2, 0, 0) * CFrame.Angles(0, a, 0) * CFrame.new(-p.Size.X / 2, 0, 0)
			else                                          -- varilla del metrónomo: pivota en su base
				p.CFrame = base * CFrame.new(0, -p.Size.Y / 2, 0) * CFrame.Angles(0, 0, a) * CFrame.new(0, p.Size.Y / 2, 0)
			end
		end
	end)
end

return CZ
