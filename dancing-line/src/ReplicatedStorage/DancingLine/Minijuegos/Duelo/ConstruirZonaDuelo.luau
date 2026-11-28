--!strict
--[[
	ConstruirZonaDuelo (ModuleScript) · construye el Model de la zona «Duelo de Líneas» desde ZonaDueloData (sustituye al Laberinto).

	local CZ = require(ReplicatedStorage.Minijuegos.Duelo.ConstruirZonaDuelo)
	local zona = CZ.construir(marcoCFrame, workspace.Lobby)   -- marcoCFrame: +Z local mira a la plaza (centro = Lobby.MINIGAMES.maze)
	local a = CZ.ancla(zona, "InicioLinea_1")                  -- Attachment (WorldCFrame) ; CZ.anclas(zona) -> {nombre = Attachment}
	CZ.celdaMundo(zona, i, j)                                   -- centro de la casilla (i, j) en el mundo (Vector3, a ras de pista)
	CZ.marcador(zona, k, {rondas = 1, vivo = true, activo = true})  -- placa del jugador k en el marcador
	CZ.palancaBots(zona, true)                                  -- palanca y lámparas de «rellenar con bots»
	CZ.animarMetronomo(zona, fnReloj, fnBpm)                    -- varilla y pesa del metrónomo al compás (cliente)

	- Todas las Parts ancladas. CanCollide sólo en lo marcado 'colision' (zócalo y borde de la pista, gradas, tarima, podio…);
	  el resto es decorado sin colisión ni consultas y CastShadow sólo en piezas grandes -> barato en móvil (~540 Parts, 15 luces).
	- 'render_solo' (las líneas de muestra y notas doradas de los renders) NO se construye: las líneas reales las crea VFXDuelo.
	- 'superficie' = placas de nombre del marcador y cartel (pon tu SurfaceGui); 'sensor' = PadEntrada_k (Touched -> cola) y Palanca_Sensor
	  (ProximityPrompt -> bots); 'rol' = jugador_k / ronda_k_q / palco_k / pulso / palanca_bots / bots_on / bots_off.
	- 'gira' = varilla/pesa/punta del metrónomo: oscilan alrededor de 'pivote' (coordenadas locales de la zona) en el eje Z.
]]
local RunService = game:GetService("RunService")
local Data = require(script.Parent:WaitForChild("ZonaDueloData")) :: any

local CZ = {}
local COLISION = { Suelo = true, Gradas = true, Pista = false }
local GRANDES = 3.0

local function cf(p): CFrame
	local r = p.rot
	return CFrame.new(p.center[1], p.center[2], p.center[3]) * CFrame.Angles(math.rad(r[1]), math.rad(r[2]), math.rad(r[3]))
end

function CZ.construir(marco: CFrame, padre: Instance?): Model
	local modelo = Instance.new("Model")
	modelo.Name = "Zona_DueloLineas"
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
			or p.name:find("^Torre$") ~= nil) and p.sensor ~= true
		if p.sensor then part.CanCollide = false end
		part.CanQuery = part.CanCollide or p.sensor == true or p.rol ~= nil
		part.CanTouch = p.sensor == true
		part.CastShadow = grande and p.material ~= "Neon"
		if p.transparency then part.Transparency = p.transparency end
		if p.rol then part:SetAttribute("Rol", p.rol) end
		if p.superficie then part:SetAttribute("Superficie", true) end
		if p.gira then
			part:SetAttribute("GiraAmp", p.gira.amp); part:SetAttribute("GiraBpm", p.gira.bpm)
			local pv = p.gira.pivote
			part:SetAttribute("Pivote", marco * CFrame.new(pv[1], pv[2], pv[3]))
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
	local raiz = Instance.new("Part")
	raiz.Name = "Anclas"; raiz.Size = Vector3.new(1, 1, 1); raiz.Transparency = 1; raiz.Anchored = true
	raiz.CanCollide = false; raiz.CanQuery = false; raiz.CanTouch = false; raiz.CFrame = marco; raiz.Parent = modelo
	for _, a in Data.anclas do
		local at = Instance.new("Attachment")
		at.Name = a.name
		local pos = Vector3.new(a.pos[1], a.pos[2], a.pos[3])
		at.CFrame = if a.mira then CFrame.lookAt(pos, Vector3.new(a.mira[1], a.mira[2], a.mira[3])) else CFrame.new(pos)
		if a.fov then at:SetAttribute("FOV", a.fov) end
		if a.dir then at:SetAttribute("Dir", a.dir) end
		-- (Mixing Line) en "Rejilla_Origen" celda es el tamaño (un número), no una casilla
		if type(a.celda) == "table" then at:SetAttribute("Celda", Vector2.new(a.celda[1], a.celda[2]))
		elseif type(a.celda) == "number" then at:SetAttribute("Celda", a.celda) end
		if a.n then at:SetAttribute("N", a.n) end
		at:SetAttribute("Desc", a.desc)
		at.Parent = raiz
	end
	modelo.PrimaryPart = raiz
	modelo:SetAttribute("Partes", n)
	modelo:SetAttribute("Celda", Data.REJILLA.celda)
	modelo:SetAttribute("N", Data.REJILLA.n)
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

-- Marco de la rejilla: CFrame en la esquina de la casilla (0,0) a ras de pista; +X = i, +Z = j
function CZ.marcoRejilla(zona: Model): CFrame
	local o = Data.REJILLA.origen
	return (zona.PrimaryPart :: BasePart).CFrame * CFrame.new(o[1], o[2], o[3])
end

-- centro de la casilla (i, j) (0-based, como DueloLogica) en el mundo
function CZ.celdaMundo(zona: Model, i: number, j: number, alto: number?): Vector3
	local c = Data.REJILLA.celda
	return CZ.marcoRejilla(zona) * Vector3.new((i + 0.5) * c, alto or 0, (j + 0.5) * c)
end

-- Marcador: placa del jugador k (1..4). estado = {rondas = n (0..3), vivo = bool, activo = bool (hay jugador en ese hueco)}
local APAGADA, ENCENDIDA, VACIA = Color3.fromHex("6E2620"), Color3.fromHex("FFD49A"), Color3.fromHex("3A2619")
function CZ.marcador(zona: Model, k: number, estado: { rondas: number?, vivo: boolean?, activo: boolean? })
	local colores = { "B04A3C", "4F7CA6", "6E9447", "8A5A9C" }
	for _, d in zona:GetDescendants() do
		if not d:IsA("BasePart") then continue end
		local rol = d:GetAttribute("Rol")
		if rol == ("jugador_" .. k) then
			if estado.activo == false then d.Color = VACIA; d.Material = Enum.Material.SmoothPlastic
			elseif estado.vivo == false then d.Color = Color3.fromHex(colores[k]):Lerp(Color3.new(0.2, 0.18, 0.17), 0.65); d.Material = Enum.Material.SmoothPlastic
			else d.Color = Color3.fromHex(colores[k]); d.Material = Enum.Material.Neon end
		elseif type(rol) == "string" and rol:match("^ronda_" .. k .. "_") then
			local q = tonumber(rol:match("_(%d+)$")) or 0
			if q <= (estado.rondas or 0) then d.Color = ENCENDIDA; d.Material = Enum.Material.Neon
			else d.Color = APAGADA; d.Material = Enum.Material.SmoothPlastic end
		end
	end
end

-- Palanca de «rellenar con bots»: brazo arriba/abajo y lámparas verde (on) / granate (off)
function CZ.palancaBots(zona: Model, on: boolean)
	for _, d in zona:GetDescendants() do
		if not d:IsA("BasePart") then continue end
		local rol = d:GetAttribute("Rol")
		if rol == "bots_on" then d.Material = if on then Enum.Material.Neon else Enum.Material.SmoothPlastic; d.Color = Color3.fromHex(if on then "9FD08A" else "3E4A30")
		elseif rol == "bots_off" then d.Material = if on then Enum.Material.SmoothPlastic else Enum.Material.Neon; d.Color = Color3.fromHex(if on then "6E2620" else "E0614A")
		elseif rol == "palanca_bots" then
			local base = d:GetAttribute("CFrameBase0") :: CFrame?
			if not base then base = d.CFrame; d:SetAttribute("CFrameBase0", base) end
			local caja = zona:FindFirstChild("Palanca_Caja", true) :: BasePart?
			if caja and base then
				local eje = caja.CFrame * CFrame.new(0, caja.Size.Y / 2, 0)
				d.CFrame = if on then base else eje * CFrame.Angles(math.rad(50), 0, 0) * eje:Inverse() * base
			end
		end
	end
end

-- Destello de la lámpara del metrónomo (llámalo en cada tiempo desde el cliente)
function CZ.pulso(zona: Model, fuerte: boolean?)
	for _, d in zona:GetDescendants() do
		if d:IsA("BasePart") and d:GetAttribute("Rol") == "pulso" then
			local L = d:FindFirstChildOfClass("PointLight")
			if L then
				L.Brightness = if fuerte then 3 else 2
				task.delay(0.12, function() L.Brightness = 1.2 end)
			end
		end
	end
end

-- Varilla, pesa y punta del metrónomo: giran alrededor del pivote (extremo en cada tiempo). Cliente.
function CZ.animarMetronomo(zona: Model, reloj: (() -> number)?, bpmFn: (() -> number)?): RBXScriptConnection
	local lista = {}
	for _, d in zona:GetDescendants() do
		if d:IsA("BasePart") and d:GetAttribute("GiraAmp") then table.insert(lista, d) end
	end
	return RunService.RenderStepped:Connect(function()
		local t = if reloj then reloj() else os.clock()
		for _, p in lista do
			local amp, bpm = p:GetAttribute("GiraAmp") :: number, p:GetAttribute("GiraBpm") :: number
			local b = if bpmFn then bpmFn() else bpm
			local a = math.rad(amp) * math.sin(math.pi * t * b / 60)
			local piv = p:GetAttribute("Pivote") :: CFrame
			local base = p:GetAttribute("CFrameBase") :: CFrame
			p.CFrame = piv * CFrame.Angles(0, 0, a) * piv:Inverse() * base
		end
	end)
end

return CZ
