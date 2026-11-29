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
local AnimalesData = require(script.Parent:WaitForChild("AnimalesData")) :: any
-- (18/11/2026) los golems de bioma de Grok (GolemsData, mismo formato; claves "golem_<nombre>")
local modGolems = script.Parent:FindFirstChild("GolemsData")
local GolemsData = if modGolems then require(modGolems :: ModuleScript) :: any else {}
-- (18/11/2026) los personajes (PersonajesData, mismo formato; p. ej. "novia")
local modPersonajes = script.Parent:FindFirstChild("PersonajesData")
local PersonajesData = if modPersonajes then require(modPersonajes :: ModuleScript) :: any else {}
-- (29/11/2026) los personajes de la historia «La Última Nota» (opcionales):
-- "sombra_<nombre>" en PersonajesHistoriaData (Sordina, los Mudos, Batuta) y
-- "mentor_<nombre>" en MentoresData (los mentores, Pinta, Lucero); se buscan
-- después de los animales, los golems y los personajes. (El parche de las
-- fases 2 y 3, aplicado a mano: su ConstruirAnimal era de una copia antigua.)
local modHistoria = script.Parent:FindFirstChild("PersonajesHistoriaData")
local HistoriaData = if modHistoria then require(modHistoria :: ModuleScript) :: any else {}
local modMentores = script.Parent:FindFirstChild("MentoresData")
local MentoresData = if modMentores then require(modMentores :: ModuleScript) :: any else {}
local function esHistoria(t: any): boolean
	return t == "sombra" or t == "mentor" or t == "mascota"
end

local CA = {}

function CA.datos(especie: string): any
	return AnimalesData[especie] or GolemsData[especie] or PersonajesData[especie] or HistoriaData[especie] or MentoresData[especie]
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

--[[
	(Mixing Line, 16/11/2026) SIN PARPADEOS: algunas piezas finas (la mancha
	de la frente de la vaca, ojos, pies, rayas...) tenían su cara en el MISMO
	plano que la de otra pieza y se peleaban al dibujarse (z-fighting: se ve
	parpadear). Se detecta una vez por especie y la pieza fina sale un poco
	hacia fuera (AJUSTE studs del modelo base) por ese lado.
]]
local AJUSTE = 0.012
local ajustesCache: { [string]: { [number]: { number } } } = {}
local function sinRotar(r: { number }): boolean
	return math.abs(r[1]) < 0.01 and math.abs(r[2]) < 0.01 and math.abs(r[3]) < 0.01
end
local function ajustes(especie: string, d: any): { [number]: { number } }
	local hecho = ajustesCache[especie]
	if hecho then return hecho end
	local out: { [number]: { number } } = {}
	for i, a in d.parts do
		if not sinRotar(a.rot) then continue end
		local ax, fino = 1, a.size[1]
		for k = 2, 3 do
			if a.size[k] < fino then ax, fino = k, a.size[k] end
		end
		if fino > 0.12 then continue end
		for _, b in d.parts do
			if b == a or not sinRotar(b.rot) or b.size[ax] <= fino then continue end
			for _, lado in { -1, 1 } do
				local caraA = a.center[ax] + lado * a.size[ax] / 2
				local caraB = b.center[ax] + lado * b.size[ax] / 2
				if math.abs(caraA - caraB) < 0.004 then
					local toca = true
					for k = 1, 3 do
						if k ~= ax then
							local a0, a1 = a.center[k] - a.size[k] / 2, a.center[k] + a.size[k] / 2
							local b0, b1 = b.center[k] - b.size[k] / 2, b.center[k] + b.size[k] / 2
							if a1 <= b0 or b1 <= a0 then toca = false end
						end
					end
					if toca then
						-- manda la pieza más grande (su cara es la que se ve)
						local area = 1
						for k = 1, 3 do
							if k ~= ax then area *= b.size[k] end
						end
						if not out[i] or area > (out[i][4] or 0) then
							local o = { 0, 0, 0, area }
							o[ax] = lado * AJUSTE
							out[i] = o
						end
					end
				end
			end
		end
	end
	ajustesCache[especie] = out
	return out
end

-- orden de creación: padres antes que hijos
local ORDEN = { "body", "neck", "head", "earL", "earR", "jaw", "jawL", "jawR", "tail", "tail2", "wingL", "wingR", "leg1", "leg2", "leg3", "leg4",
	-- golems (GolemsData): brazos y piernas, segundo par de brazos y criaturas compañeras
	-- (las criaturas van al final porque pueden colgar de body, head, armL/armR o Raiz)
	"armL", "armR", "legL", "legR", "arm2L", "arm2R", "crit1", "crit2", "crit3", "crit4",
	-- (18/11/2026) personajes humanoides (PersonajesData): hair cuelga de head,
	-- las mariquitas de hair; bugSide de Raiz
	"hair", "bugHair", "bug1", "bug2", "bug3", "bugSide" }

-- (Mixing Line, 16/11/2026) `escala`: a qué tamaño se construye (1 = el de
-- los datos). Escala posiciones, tamaños y articulaciones; el motor
-- (AnimalAnimator) escala con ella las traslaciones de los clips y la
-- velocidad (atributo "Escala").
function CA.construir(especie: string, origen: CFrame, padre: Instance?, escala: number?): Model
	local d = AnimalesData[especie] or GolemsData[especie] or PersonajesData[especie] or HistoriaData[especie] or MentoresData[especie]
	assert(d, "[ConstruirAnimal] especie desconocida: " .. especie)
	local e = escala or 1
	local function cf(c: { number }, r: { number }): CFrame
		return CFrame.new(c[1] * e, c[2] * e, c[3] * e) * CFrame.Angles(math.rad(r[1]), math.rad(r[2]), math.rad(r[3]))
	end
	local modelo = Instance.new("Model")
	modelo.Name = (if d.tipo == "golem" or esHistoria(d.tipo) then "" else "Animal_") .. especie
	local raiz = parteInvisible("Raiz", origen, modelo)
	raiz.Anchored = true
	modelo.PrimaryPart = raiz
	local pivotes: { [string]: BasePart } = { Raiz = raiz }
	local local_: { [string]: CFrame } = { Raiz = CFrame.new() }
	for _, grupo in ORDEN do
		local p = d.pivots[grupo]
		if p then
			local pv = parteInvisible("Pivote_" .. grupo, origen * CFrame.new(p[1] * e, p[2] * e, p[3] * e), modelo)
			pivotes[grupo] = pv
			local_[grupo] = CFrame.new(p[1] * e, p[2] * e, p[3] * e)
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
	local aj = ajustes(especie, d)
	for i, p in d.parts do
		local o = aj[i]
		if o then
			p = table.clone(p)
			p.center = { p.center[1] + o[1], p.center[2] + o[2], p.center[3] + o[3] }
		end
		local part = Instance.new("Part")
		part.Name = p.name
		part.Size = Vector3.new(p.size[1] * e, p.size[2] * e, p.size[3] * e)
		local local_cf = cf(p.center, p.rot)
		part.CFrame = origen * local_cf
		part.Color = Color3.fromHex(p.color)
		part.Material = (Enum.Material :: any)[p.material]
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		part.Anchored = false
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.Massless = true
		if p.reflectance then part.Reflectance = p.reflectance end
		if p.transparency then part.Transparency = p.transparency end
		part.CastShadow = p.group == "body" or p.group == "head" or p.group == "neck"
			or ((d.tipo == "golem" or esHistoria(d.tipo)) and (p.group == "armL" or p.group == "armR" or p.group == "legL" or p.group == "legR"))
		local w = Instance.new("Weld")
		w.Part0 = pivotes[p.group]
		w.Part1 = part
		w.C0 = local_[p.group]:Inverse() * local_cf
		w.C1 = CFrame.new()
		w.Parent = part
		part.Parent = modelo
	end
	--[[
		(19/11/2026, el dueño: "añade colisiones a los personajes para que no
		los traspase") EL CHOQUE: una caja invisible del tamaño del cuerpo,
		pegada a la Raiz (se mueve con ella), que es lo único que choca: así
		no se cruzan el jugador y el personaje sin que cada pieza choque. Los
		que vuelan o nadan, sin caja. Montar un animal la apaga (AnimalTasks).
	]]
	if d.totalSize and not d.hoverHeight and not d.swimDepth then
		local s = d.totalSize
		local alto = math.max(0.6, s[2] * e * 0.92)
		local choque = Instance.new("Part")
		choque.Name = "Choque"
		choque.Size = Vector3.new(math.max(0.6, s[1] * e * 0.7), alto, math.max(0.6, s[3] * e * 0.7))
		choque.CFrame = origen * CFrame.new(0, alto / 2, 0)
		choque.Transparency = 1
		choque.CanCollide = true
		choque.CanQuery = false
		choque.CanTouch = false
		-- (probado con Play: con Massless el jugador la atravesaba)
		choque.CastShadow = false
		choque.Anchored = false
		local wc = Instance.new("WeldConstraint")
		wc.Part0 = raiz
		wc.Part1 = choque
		wc.Parent = choque
		choque.Parent = modelo
	end
	modelo:SetAttribute("Especie", especie)
	modelo:SetAttribute("Escala", e)
	modelo:SetAttribute("BackHeight", (d.backHeight or 0) * e)
	modelo:SetAttribute("Rideable", d.rideable)
	modelo:SetAttribute("Zona", d.zona)
	if d.hoverHeight then modelo:SetAttribute("HoverHeight", d.hoverHeight * e) end -- vuela: su Y=0 va a esta altura sobre el suelo
	if d.swimDepth then modelo:SetAttribute("SwimDepth", d.swimDepth * e) end -- nada: su Y=0 va a esta profundidad bajo el agua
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
