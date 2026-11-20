--!strict
--[[
	ConstruirZonaTambor (ModuleScript) · construye el Model de la zona «El Tambor del Compás» desde ZonaTamborData.

	local CZ = require(ReplicatedStorage.Minijuegos.Tambor.ConstruirZonaTambor)
	local zona = CZ.construir(marcoCFrame, workspace.Lobby)    -- marcoCFrame: +Z local mira a la plaza (gameFrame("simon"))
	local a = CZ.ancla(zona, "PuntoJugador")                    -- Attachment (WorldCFrame) ; CZ.anclas(zona) -> {nombre = Attachment}
	CZ.iluminar(zona, "PUM", "Jugador", 0.12)                   -- destello del parche/aro al golpear (Neon temporal)

	- Todas las Parts ancladas. CanCollide sólo en suelo, escenario, escalones, bancos y postes grandes (el resto decorativo sin colisión,
	  CanQuery/CanTouch apagados y CastShadow sólo en piezas grandes) -> barato en móvil.
	- Cylinder = Enum.PartType.Cylinder (eje X), Ball = Enum.PartType.Ball, igual que en el JSON.
	- 'luz' crea PointLight/SpotLight; 'superficie' marca las Parts del cartel (añade tu SurfaceGui); 'sensor' = PadEntrada (Touched/ProximityPrompt);
	  'gira' = péndulos de adorno (anímalos en el cliente con CZ.animarPendulos(zona)).
]]
local RunService = game:GetService("RunService")
local Data = require(script.Parent:WaitForChild("ZonaTamborData")) :: any

local CZ = {}
local COLISION = { Suelo = true, Escenario = true, Bancos = true }
local GRANDES = 3.0   -- arista mínima para proyectar sombra

local function cf(p): CFrame
	local r = p.rot
	return CFrame.new(p.center[1], p.center[2], p.center[3]) * CFrame.Angles(math.rad(r[1]), math.rad(r[2]), math.rad(r[3]))
end

function CZ.construir(marco: CFrame, padre: Instance?): Model
	local modelo = Instance.new("Model")
	modelo.Name = "Zona_TamborCompas"
	local grupos: { [string]: Folder } = {}
	for _, p in Data.parts do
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
		-- (Mixing Line, 19/11/2026, el dueño: "colisiones a las cosas que no lo
		-- tienen") choca todo lo que tiene cuerpo: tambores, atril, decorado,
		-- fondo y entrada; no las luces, ni lo muy fino (cuerdas, ribetes), ni
		-- lo transparente o de neón
		local mini = math.min(p.size[1], p.size[2], p.size[3])
		local cuerpo = p.grupo ~= "Luces" and math.max(p.size[1], p.size[2], p.size[3]) >= 1.2 and mini >= 0.25
			and (p.transparency or 0) < 0.5 and p.material ~= "Neon"
		part.CanCollide = (COLISION[p.grupo] == true and grande) or cuerpo or p.name:find("Poste") ~= nil or p.name:find("Torre") ~= nil or p.sensor == true
		part.CanQuery = part.CanCollide or p.sensor == true or p.rol ~= nil
		part.CanTouch = p.sensor == true
		part.CastShadow = grande and p.material ~= "Neon"
		if p.transparency then part.Transparency = p.transparency end
		if p.rol then part:SetAttribute("Rol", p.rol) end
		if p.superficie then part:SetAttribute("Superficie", true) end
		if p.gira then part:SetAttribute("GiraAmp", p.gira.amp); part:SetAttribute("GiraBpm", p.gira.bpm); part:SetAttribute("CFrameBase", part.CFrame) end
		if p.luz then
			local L: Light
			if p.luz.tipo == "SpotLight" then
				local s = Instance.new("SpotLight"); s.Angle = p.luz.angulo or 40; s.Face = Enum.NormalId[p.luz.cara or "Front"]; L = s
			else
				L = Instance.new("PointLight")
			end
			L.Color = Color3.fromHex(p.luz.color); L.Brightness = p.luz.brillo; (L :: any).Range = p.luz.rango
			L.Shadows = p.luz.sombras == true
			L.Parent = part
		end
		part.Parent = g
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
	modelo:SetAttribute("Partes", #Data.parts)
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

-- destello del tambor: zona = "PUM" | "TAC", quien = "Jugador" | "Maestro"
function CZ.iluminar(zona: Model, cual: string, quien: string, dur: number?, color: Color3?)
	local p = zona:FindFirstChild("Zona_" .. cual .. "_" .. quien, true)
	if not (p and p:IsA("BasePart")) then return end
	local part = p :: BasePart
	local mat, col = part.Material, part.Color
	part.Material = Enum.Material.Neon
	part.Color = color or (if cual == "PUM" then Color3.fromHex("F2D7A0") else Color3.fromHex("FFE2A8"))
	task.delay(dur or 0.12, function()
		part.Material = mat; part.Color = col
	end)
end

-- péndulos de adorno al compás (cliente). Devuelve la conexión.
function CZ.animarPendulos(zona: Model, reloj: (() -> number)?): RBXScriptConnection
	local lista = {}
	for _, d in zona:GetDescendants() do
		if d:IsA("BasePart") and d:GetAttribute("GiraAmp") then table.insert(lista, d) end
	end
	return RunService.RenderStepped:Connect(function()
		local t = if reloj then reloj() else os.clock()
		for _, p in lista do
			local amp, bpm = p:GetAttribute("GiraAmp") :: number, p:GetAttribute("GiraBpm") :: number
			local base = p:GetAttribute("CFrameBase") :: CFrame
			local a = math.rad(amp) * math.sin(math.pi * t * bpm / 60) -- extremo en cada tiempo
			p.CFrame = base * CFrame.new(0, -p.Size.Y / 2, 0) * CFrame.Angles(0, 0, a) * CFrame.new(0, p.Size.Y / 2, 0)
		end
	end)
end

return CZ
