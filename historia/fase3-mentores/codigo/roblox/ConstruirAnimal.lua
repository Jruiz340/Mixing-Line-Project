--!strict
--[[
	ConstruirAnimal  (ModuleScript)  ->  ReplicatedStorage/Animales/ConstruirAnimal          · Mixing Line · animales voxel · RIG v2
	Construye un animal con Parts a partir de AnimalesData (misma carpeta) y lo deja listo para animar.

	Jerarquía (rig v2):
	  Raiz (Part invisible, ANCLADA, en el suelo Y=0; es el PrimaryPart; se mueve con PivotTo / workspace:BulkMoveTo)
	   └ Motor_body → Pivote_body (desanclado)
	       ├ Motor_neck → Pivote_neck → Motor_head → Pivote_head → { earL, earR, jaw }
	       ├ (o directamente Motor_head si no hay cuello)
	       ├ leg1..leg4, wingL, wingR, jawL, jawR
	       └ Motor_tail → Pivote_tail → Motor_tail2 → Pivote_tail2
	Cada Pivote_<grupo> está en su punto de articulación (cadera, base del cuello, base de la oreja, hombro, raíz de la cola…)
	con la orientación del modelo; Motor6D.C0 = desplazamiento desde el pivote padre y C1 = identidad. Así
	Motor6D.Transform se expresa en los ejes del animal: X = pitch (+ levanta el morro / adelanta la pata),
	Y = yaw (+ gira el morro hacia -X, la izquierda del animal), Z = roll (+ baja el lado -X... ver PLAN_ANIMACIONES).
	Las piezas visibles van soldadas (Weld) a su pivote, desancladas, sin colisión y Massless.

	local CA = require(ReplicatedStorage.Animales.ConstruirAnimal)
	local m = CA.construir("caballo", CFrame.new(0, 0, 0), workspace)   -- CFrame = punto del suelo, el animal mira a -Z
	local motores = CA.motores(m)                                       -- { [grupo] = Motor6D }
]]
local modAnimales = script.Parent:FindFirstChild("AnimalesData")
local AnimalesData = if modAnimales then require(modAnimales :: ModuleScript) :: any else {} -- opcional: los golems funcionan sin animales
-- personajes (opcional): mismo formato, p. ej. "novia"
local modPersonajes = script.Parent:FindFirstChild("PersonajesData")
local PersonajesData = if modPersonajes then require(modPersonajes :: ModuleScript) :: any else {}
-- golems (opcional): mismo formato, claves "golem_<nombre>"
local modGolems = script.Parent:FindFirstChild("GolemsData")
local GolemsData = if modGolems then require(modGolems :: ModuleScript) :: any else {}

-- personajes de la historia (opcionales): "sombra_<nombre>" en PersonajesHistoriaData (Fase 2: Sordina, Mudos, Batuta)
-- y "mentor_<nombre>" en MentoresData (Fase 3: mentores, Pinta, Lucero). Se buscan en ese orden después de los animales, la novia y los golems.
local modHistoria = script.Parent:FindFirstChild("PersonajesHistoriaData")
local HistoriaData = if modHistoria then require(modHistoria :: ModuleScript) :: any else {}
local modMentores = script.Parent:FindFirstChild("MentoresData")
local MentoresData = if modMentores then require(modMentores :: ModuleScript) :: any else {}
local function esHistoria(t: any): boolean return t == "sombra" or t == "mentor" or t == "mascota" end

local CA = {}

function CA.datos(especie: string): any
	return AnimalesData[especie] or PersonajesData[especie] or GolemsData[especie] or HistoriaData[especie] or MentoresData[especie]
end

local function cf(c: { number }, r: { number }): CFrame
	return CFrame.new(c[1], c[2], c[3]) * CFrame.Angles(math.rad(r[1]), math.rad(r[2]), math.rad(r[3]))
end

local function parteInvisible(nombre: string, cframe: CFrame, padre: Instance): Part
	local pv = Instance.new("Part")
	pv.Name = nombre
	pv.Size = Vector3.new(0.2, 0.2, 0.2)
	pv.Transparency = 1
	pv.CanCollide = false
	pv.CanQuery = false
	pv.CanTouch = false
	pv.Massless = true
	pv.CastShadow = false
	pv.Anchored = false
	pv.CFrame = cframe
	pv.Parent = padre
	return pv
end

-- orden de creación: padres antes que hijos
local ORDEN = { "body", "neck", "head", "earL", "earR", "jaw", "jawL", "jawR", "tail", "tail2", "wingL", "wingR", "leg1", "leg2", "leg3", "leg4",
	-- personajes humanoides (PersonajesData): hair cuelga de head, las mariquitas de hair; bugSide de Raiz
	-- golems (GolemsData): crit1..crit4 después de los brazos porque pueden colgar de ellos
	"hair", "bugHair", "bug1", "bug2", "bug3", "armL", "armR", "legL", "legR", "bugSide",
	-- golems (GolemsData): segundo par de brazos y criaturas compañeras (pueden colgar de body, head, armL/armR o Raiz)
	"arm2L", "arm2R", "crit1", "crit2", "crit3", "crit4" }

function CA.construir(especie: string, origen: CFrame, padre: Instance?): Model
	local d = AnimalesData[especie] or PersonajesData[especie] or GolemsData[especie] or HistoriaData[especie] or MentoresData[especie]
	assert(d, "[ConstruirAnimal] especie desconocida: " .. especie)
	local modelo = Instance.new("Model")
	modelo.Name = (if d.tipo == "personaje" then "Personaje_" elseif d.tipo == "golem" or esHistoria(d.tipo) then "" else "Animal_") .. especie
	local raiz = parteInvisible("Raiz", origen, modelo)
	raiz.Anchored = true
	modelo.PrimaryPart = raiz
	local pivotes: { [string]: BasePart } = { Raiz = raiz }
	local local_: { [string]: CFrame } = { Raiz = CFrame.new() }
	for _, grupo in ORDEN do
		local p = d.pivots[grupo]
		if p then
			local pv = parteInvisible("Pivote_" .. grupo, origen * CFrame.new(p[1], p[2], p[3]), modelo)
			pivotes[grupo] = pv
			local_[grupo] = CFrame.new(p[1], p[2], p[3])
			local nombrePadre = d.parents[grupo] or "body"
			local m = Instance.new("Motor6D")
			m.Name = "Motor_" .. grupo
			m.Part0 = pivotes[nombrePadre]
			m.Part1 = pv
			m.C0 = local_[nombrePadre]:Inverse() * local_[grupo]
			m.C1 = CFrame.new()
			m.Parent = pv
		end
	end
	for _, p in d.parts do
		local part = Instance.new("Part")
		part.Name = p.name
		part.Size = Vector3.new(p.size[1], p.size[2], p.size[3])
		local local_cf = cf(p.center, p.rot)
		part.CFrame = origen * local_cf
		part.Color = Color3.fromHex(p.color)
		part.Material = (Enum.Material :: any)[p.material]
		if p.reflectance then part.Reflectance = p.reflectance end -- caparazón de mariquita: brillo suave
		if p.transparency then part.Transparency = p.transparency end -- alas traseras semitransparentes
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		part.Anchored = false
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.Massless = true
		part.CastShadow = p.group == "body" or p.group == "head" or p.group == "neck" or p.group == "hair"
			or ((d.tipo == "golem" or esHistoria(d.tipo)) and (p.group == "armL" or p.group == "armR" or p.group == "legL" or p.group == "legR"))
		local w = Instance.new("Weld")
		w.Part0 = pivotes[p.group]
		w.Part1 = part
		w.C0 = local_[p.group]:Inverse() * local_cf
		w.C1 = CFrame.new()
		w.Parent = part
		part.Parent = modelo
	end
	modelo:SetAttribute("Especie", especie)
	modelo:SetAttribute("BackHeight", d.backHeight)
	modelo:SetAttribute("Rideable", d.rideable)
	modelo:SetAttribute("Zona", d.zona)
	if d.hoverHeight then modelo:SetAttribute("HoverHeight", d.hoverHeight) end -- vuela: su Y=0 va a esta altura sobre el suelo
	if d.swimDepth then modelo:SetAttribute("SwimDepth", d.swimDepth) end -- nada: su Y=0 va a esta profundidad bajo el agua
	modelo.Parent = padre or workspace
	return modelo
end

-- { [grupo] = Motor6D } de un modelo construido
function CA.motores(modelo: Model): { [string]: Motor6D }
	local out: { [string]: Motor6D } = {}
	for _, d in modelo:GetDescendants() do
		if d:IsA("Motor6D") then out[(d.Name:gsub("^Motor_", ""))] = d end
	end
	return out
end

return CA
