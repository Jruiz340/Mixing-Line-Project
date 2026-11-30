--!strict
--[[
	ConstruirLobby2 (ModuleScript) · Mixing Line · La Última Nota · Lobby 2: Muelle de la Capitana, Mirador del Calderón, el Foso (subterráneo) y la Cámara del Eco.

	local CL = require(ReplicatedStorage.Lobby2.ConstruirLobby2)
	local lobby = CL.construir(marcoCFrame, workspace.Lobby)      -- marco = el del Lobby 1 (frente del Escenario en el origen, +Z a la plaza); compone las 4 zonas con Lobby2Logica.COMPOSICION
	local est = CL.aplicarProgreso(lobby, progreso, StoryData)    -- abre/cierra zonas (desbloqueados), estado global (actosCompletos), boyas, vientos, faroles, páginas, plano y Final B
	CL.Muelle.estado(lobby, 3) ; CL.Muelle.boya(lobby, 2, true) ; CL.Muelle.afinar(lobby, true)   -- anillos del Diapasón
	CL.Muelle.zarpar(lobby, 0.5)  /  CL.Muelle.animarZarpa(lobby, 8)                             -- La Corchea se desplaza Z.ZARPA.dz (-70 studs) por el lago
	CL.Mirador.estado(lobby, 5) ; CL.Mirador.viento(lobby, 40, 40) ; CL.Mirador.banderola(lobby, 3, true)
	CL.Foso.estado(lobby, 4) ; CL.Foso.farol(lobby, 7, true) ; CL.Foso.plano(lobby, true) ; CL.Foso.puerta(lobby, 1)  -- la puerta secreta sube Z.PUERTA.dy
	CL.Eco.estado(lobby, 5) ; CL.Eco.pagina(lobby, 4, true) ; CL.Eco.finalB(lobby, true) ; CL.Eco.campana(lobby, 6) ; CL.Eco.anillos(lobby, true)
	CL.ancla(lobby, "Camara_PG_Foso")                              -- cualquiera de las anclas (Attachment de cualquier zona); CL.anclas(lobby)

	- Cuatro Models (Zona_Muelle, Zona_Mirador, Zona_Foso, Zona_CamaraEco) dentro de Lobby2; cada uno con un Folder por grupo y su Part «Anclas».
	- Todas las Parts ancladas; colisión solo en suelo/casco/escalera/cubierta grandes y mientras estén visibles; resto decorativo (barato en móvil).
	- Los golems y los mentores (Diapasón, Barlovento, Cantera, Concha, Lucero) NO van aquí: se colocan en las anclas PuntoNPC_* / Golem_*.
	- Hecho para el cliente; el servidor solo necesita el progreso.
]]
local RunService = game:GetService("RunService")
local Logica = require(script.Parent:WaitForChild("Lobby2Logica")) :: any
local DMuelle = require(script.Parent:WaitForChild("ZonaMuelleData")) :: any
local DMirador = require(script.Parent:WaitForChild("ZonaMiradorData")) :: any
local DFoso = require(script.Parent:WaitForChild("ZonaFosoData")) :: any
local DEco = require(script.Parent:WaitForChild("ZonaCamaraEcoData")) :: any

local CL: any = {}
CL.Muelle = {}
CL.Mirador = {}
CL.Foso = {}
CL.Eco = {}
CL.COMPOSICION = Logica.COMPOSICION

local COLISION = { Casco = true, Suelo = true, Escalera = true, Pasillo = true, Estrado = true, Orilla = true, Muelle = true, Barca = true, Plataforma = true, Torre = true, PuertaSecreta = true }
local GRANDES = 3.0

type Zona = {
	nombre: string, clave: string, data: any, modelo: Model, marco: CFrame,
	partes: { { inst: BasePart, d: any, base: CFrame, off: CFrame, tam: Vector3, luces: { Light }, vis: boolean, colBase: boolean } },
	porLista: { [string]: { [number]: { any } } }, porRol: { [string]: { any } }, porGrupo: { [string]: { any } }, porMueve: { [string]: { any } },
	ctx: any, mostrar: { [string]: boolean }, anclas: Part,
}

local function cf(p: any): CFrame
	local r = p.rot
	return CFrame.new(p.center[1], p.center[2], p.center[3]) * CFrame.Angles(math.rad(r[1]), math.rad(r[2]), math.rad(r[3]))
end

local function indexar(t: { [any]: { any } }, k: any, v: any)
	local l = t[k]; if not l then l = {}; t[k] = l end
	table.insert(l, v)
end

local function construirZona(nombre: string, clave: string, data: any, marco: CFrame, padre: Instance): Zona
	local modelo = Instance.new("Model")
	modelo.Name = nombre
	local z: Zona = {
		nombre = nombre, clave = clave, data = data, modelo = modelo, marco = marco, partes = {},
		porLista = {}, porRol = {}, porGrupo = {}, porMueve = {}, ctx = {}, mostrar = {}, anclas = nil :: any,
	}
	local carpetas: { [string]: Folder } = {}
	for i, p in data.parts do
		local g = carpetas[p.grupo]
		if not g then g = Instance.new("Folder"); g.Name = p.grupo; g.Parent = modelo; carpetas[p.grupo] = g end
		local part = Instance.new("Part")
		part.Name = p.name
		if p.shape == "Cylinder" then part.Shape = Enum.PartType.Cylinder
		elseif p.shape == "Ball" then part.Shape = Enum.PartType.Ball end
		part.Size = Vector3.new(p.size[1], p.size[2], p.size[3])
		part.CFrame = marco * cf(p)
		part.Color = Color3.fromHex(p.color)
		part.Material = (Enum.Material :: any)[p.material]
		part.TopSurface = Enum.SurfaceType.Smooth; part.BottomSurface = Enum.SurfaceType.Smooth
		part.Anchored = true
		local grande = math.max(p.size[1], p.size[2], p.size[3]) >= GRANDES
		local colBase = COLISION[p.grupo] == true and grande and not p.oculto
		part.CanCollide = colBase or p.sensor == true
		part.CanQuery = colBase or p.rol ~= nil
		part.CanTouch = p.sensor == true
		part.CastShadow = grande and p.material ~= "Neon"
		if p.transparency then part.Transparency = p.transparency end
		if p.rol then part:SetAttribute("Rol", p.rol) end
		if p.n then part:SetAttribute("N", p.n) end
		if p.lista then part:SetAttribute("Lista", p.lista) end
		if p.mueve then part:SetAttribute("Mueve", p.mueve) end
		part:SetAttribute("I", i) -- (30/11/2026) para que el cliente la reconozca (CL.adoptar)
		local luces: { Light } = {}
		if p.luz then
			local L: Light = Instance.new("PointLight")
			L.Color = Color3.fromHex(p.luz.color); L.Brightness = p.luz.brillo; (L :: any).Range = p.luz.rango
			L.Shadows = false
			L.Parent = part
			table.insert(luces, L)
		end
		part.Parent = g
		local reg = { inst = part, d = p, base = part.CFrame, off = CFrame.new(0, 0, 0), tam = part.Size, luces = luces, vis = true, colBase = colBase }
		table.insert(z.partes, reg)
		if p.lista then
			local l = z.porLista[p.lista]; if not l then l = {}; z.porLista[p.lista] = l end
			indexar(l, p.n, reg)
		end
		if p.rol then indexar(z.porRol, p.rol, reg) end
		if p.mueve then indexar(z.porMueve, p.mueve, reg) end
		indexar(z.porGrupo, p.grupo, reg)
	end
	local raiz = Instance.new("Part")
	raiz.Name = "Anclas"; raiz.Size = Vector3.new(1, 1, 1); raiz.Transparency = 1; raiz.Anchored = true
	raiz.CanCollide = false; raiz.CanQuery = false; raiz.CanTouch = false; raiz.CFrame = marco; raiz.Parent = modelo
	for _, a in data.anclas do
		local at = Instance.new("Attachment")
		at.Name = a.name
		local pos = Vector3.new(a.pos[1], a.pos[2], a.pos[3])
		at.CFrame = if a.mira then CFrame.lookAt(pos, Vector3.new(a.mira[1], a.mira[2], a.mira[3])) else CFrame.new(pos)
		if a.fov then at:SetAttribute("FOV", a.fov) end
		at:SetAttribute("Desc", a.desc)
		at.Parent = raiz
	end
	z.anclas = raiz
	modelo.PrimaryPart = raiz
	modelo:SetAttribute("Partes", #data.parts)
	modelo.Parent = padre
	return z
end

-- aplica el aspecto de una lista de partes con el contexto de la zona
local function pintar(z: Zona, lista: { any })
	for _, r in lista do
		local a = Logica.aspecto(r.d, z.ctx, z.mostrar)
		local inst: BasePart = r.inst
		r.vis = a.visible
		inst.Transparency = if a.visible then a.transparencia else 1
		inst.CastShadow = a.visible and math.max(r.tam.X, r.tam.Y, r.tam.Z) >= GRANDES and a.material ~= "Neon"
		if r.colBase then inst.CanCollide = a.visible end
		if a.visible then
			inst.Color = Color3.fromHex(a.color)
			inst.Material = (Enum.Material :: any)[a.material]
		end
		for _, l in r.luces do l.Enabled = a.visible and a.luz end
	end
end

local function refrescar(z: Zona) pintar(z, z.partes) end

-- coloca un grupo móvil: CFrame = marco * off * (CFrame original local)
local function mover(z: Zona, lista: { any }, off: CFrame)
	for _, r in lista do
		r.off = off
		r.inst.CFrame = z.marco * off * z.marco:ToObjectSpace(r.base)
	end
end

local function animar(dur: number, f: (number) -> ()): RBXScriptConnection
	local t0 = os.clock()
	local con: RBXScriptConnection
	con = RunService.Heartbeat:Connect(function()
		local u = math.clamp((os.clock() - t0) / dur, 0, 1)
		f(u * u * (3 - 2 * u))
		if u >= 1 then con:Disconnect() end
	end)
	return con
end

local function anclaPos(z: Zona, nombre: string): { number }
	for _, a in z.data.anclas do if a.name == nombre then return a.pos end end
	error("falta el ancla " .. nombre)
end

-- gira un grupo de roles alrededor de un pivote local, eje Y (yaw, grados)
local function girarY(z: Zona, rol: string, pivote: { number }, yaw: number)
	local lista = z.porRol[rol]; if not lista then return end
	local off = CFrame.new(pivote[1], pivote[2], pivote[3]) * CFrame.Angles(0, math.rad(yaw), 0) * CFrame.new(-pivote[1], -pivote[2], -pivote[3])
	mover(z, lista, off)
end

-- ---------------------------------------------------------------- construcción
-- opciones: { muelle = CFrame?, mirador = CFrame?, foso = CFrame?, camaraEco = CFrame? } para recolocar zonas; por defecto la COMPOSICION.
function CL.construir(marco: CFrame, padre: Instance?, opciones: any?)
	local raiz = Instance.new("Model"); raiz.Name = "Lobby2"
	local C = Logica.COMPOSICION
	local function m(k: string, c: any): CFrame
		return (opciones and opciones[k]) or (marco * CFrame.new(c.pos[1], c.pos[2], c.pos[3]) * CFrame.Angles(0, math.rad(c.yaw), 0))
	end
	local mFoso = m("foso", C.foso)
	local mEco = (opciones and opciones.camaraEco) or (mFoso * CFrame.new(C.camaraEco.enFoso[1], C.camaraEco.enFoso[2], C.camaraEco.enFoso[3]) * CFrame.Angles(0, math.rad(C.camaraEco.yaw), 0))
	local lobby = {
		modelo = raiz,
		muelle = construirZona("Zona_Muelle", "muelle", DMuelle, m("muelle", C.muelle), raiz),
		mirador = construirZona("Zona_Mirador", "mirador", DMirador, m("mirador", C.mirador), raiz),
		foso = construirZona("Zona_Foso", "foso", DFoso, mFoso, raiz),
		eco = construirZona("Zona_CamaraEco", "eco", DEco, mEco, raiz),
		progreso = nil :: any,
	}
	-- estado inicial: todo cerrado y en silencio (solo la Torre del Mirador, su antena y el cartel son visibles)
	for _, z in { lobby.muelle, lobby.mirador, lobby.foso, lobby.eco } do
		z.ctx = { abierta = false, estado = 0, items = { boyas = {}, vientos = {}, faroles = {}, paginas = {} }, flags = { plano = false, finalb = false }, ocultar = {} }
		refrescar(z)
	end
	raiz.Parent = padre
	return lobby
end

--[[
	(30/11/2026, tanda D) ADOPTAR en el cliente lo que construyó el servidor
	(todo cerrado para todos); cada cliente abre y pinta con SU progreso. Ver
	ConstruirLobby1.adoptar: el atributo "I" de cada pieza y el streaming.
]]
local function adoptarZona(nombre: string, clave: string, data: any, modelo: Model): Zona
	local raizA = modelo:FindFirstChild("Anclas") :: Part?
	local z: Zona = {
		nombre = nombre, clave = clave, data = data, modelo = modelo, marco = if raizA then raizA.CFrame else modelo:GetPivot(), partes = {},
		porLista = {}, porRol = {}, porGrupo = {}, porMueve = {}, ctx = {}, mostrar = {}, anclas = raizA :: any,
	}
	local porI: { [number]: any } = {}
	local function registrar(inst: Instance)
		if not inst:IsA("BasePart") then return end
		local i = inst:GetAttribute("I")
		local p = type(i) == "number" and data.parts[i]
		if not p then return end
		local luces: { Light } = {}
		for _, l in inst:GetChildren() do if l:IsA("Light") then table.insert(luces, l) end end
		local reg = porI[i]
		if reg then
			reg.inst, reg.luces = inst, luces
			if reg.off ~= CFrame.new() then inst.CFrame = z.marco * reg.off * z.marco:ToObjectSpace(reg.base) end
			pintar(z, { reg })
			return
		end
		local grande = math.max(p.size[1], p.size[2], p.size[3]) >= GRANDES
		reg = { inst = inst, d = p, base = inst.CFrame, off = CFrame.new(0, 0, 0), tam = inst.Size, luces = luces, vis = true,
			colBase = COLISION[p.grupo] == true and grande and not p.oculto }
		porI[i] = reg
		table.insert(z.partes, reg)
		if p.lista then
			local l = z.porLista[p.lista]; if not l then l = {}; z.porLista[p.lista] = l end
			indexar(l, p.n, reg)
		end
		if p.rol then indexar(z.porRol, p.rol, reg) end
		if p.mueve then indexar(z.porMueve, p.mueve, reg) end
		indexar(z.porGrupo, p.grupo, reg)
		-- (la que llega tarde por el streaming, con lo que ya se pintó)
		if z.pintada then
			pintar(z, { reg })
		end
	end
	for _, d in modelo:GetDescendants() do registrar(d) end
	z.pintada = true
	modelo.DescendantAdded:Connect(function(d)
		registrar(d)
		if z.anclas == nil and d.Name == "Anclas" and d:IsA("Part") then z.anclas = d end
	end)
	return z
end

-- el Lobby 2 que ya está en el mundo (workspace.Lobby.Lobby2): misma tabla que CL.construir
function CL.adoptar(raiz: Model)
	local function zona(nombre: string, clave: string, data: any)
		local m = raiz:WaitForChild(nombre, 30) :: Model
		return adoptarZona(nombre, clave, data, m)
	end
	local lobby = {
		modelo = raiz,
		muelle = zona("Zona_Muelle", "muelle", DMuelle),
		mirador = zona("Zona_Mirador", "mirador", DMirador),
		foso = zona("Zona_Foso", "foso", DFoso),
		eco = zona("Zona_CamaraEco", "eco", DEco),
		progreso = nil :: any,
	}
	for _, z in { lobby.muelle, lobby.mirador, lobby.foso, lobby.eco } do
		z.ctx = { abierta = false, estado = 0, items = { boyas = {}, vientos = {}, faroles = {}, paginas = {} }, flags = { plano = false, finalb = false }, ocultar = {} }
	end
	return lobby
end

local ZONAS = { "muelle", "mirador", "foso", "eco" }
local function buscarAncla(zona: Zona, nombre: string): Attachment?
	if not zona.anclas then return nil end
	local a = zona.anclas:FindFirstChild(nombre)
	return if a and a:IsA("Attachment") then a else nil
end
function CL.ancla(lobby: any, nombre: string): Attachment?
	for _, k in ZONAS do
		local a = buscarAncla(lobby[k], nombre)
		if a then return a end
	end
	return nil
end
function CL.anclas(lobby: any): { [string]: Attachment }
	local out = {}
	for _, k in ZONAS do
		for _, a in (if lobby[k].anclas then lobby[k].anclas:GetChildren() else {}) do
			if a:IsA("Attachment") and not out[a.Name] then out[a.Name] = a end
		end
	end
	return out
end

-- cambios de contexto comunes
local function setEstado(z: Zona, s: number) z.ctx.estado = s; refrescar(z) end
local function setItem(z: Zona, lista: string, n: number, on: boolean)
	z.ctx.items[lista][n] = if on then 1 else 0
	pintar(z, (z.porLista[lista] and z.porLista[lista][n]) or {})
end
local function setFlag(z: Zona, flag: string, on: boolean) z.ctx.flags[flag] = on; refrescar(z) end
local function setMostrar(z: Zona, rol: string, on: boolean)
	z.mostrar[rol] = on or nil
	pintar(z, z.porRol[rol] or {})
end
function CL.abrir(lobby: any, clave: string, abierta: boolean)
	local z: Zona = lobby[clave]
	z.ctx.abierta = abierta
	refrescar(z)
end

-- ---------------------------------------------------------------- Muelle de la Capitana
function CL.Muelle.estado(lobby: any, s: number) setEstado(lobby.muelle, s) end
function CL.Muelle.boya(lobby: any, n: number, on: boolean) setItem(lobby.muelle, "boyas", n, on) end
function CL.Muelle.afinar(lobby: any, on: boolean) setMostrar(lobby.muelle, "anillo", on) end
-- La Corchea: u = 0 amarrada · 1 al final de la travesía (Z.ZARPA.dz studs en el eje Z local)
function CL.Muelle.zarpar(lobby: any, u: number)
	local z: Zona = lobby.muelle
	local Zp = z.data.ZARPA
	mover(z, z.porMueve[Zp.grupo] or {}, CFrame.new(0, 0, Zp.dz * u))
	z.ctx.zarpe = u
end
function CL.Muelle.animarZarpa(lobby: any, dur: number?): RBXScriptConnection
	return animar(dur or 8, function(u) CL.Muelle.zarpar(lobby, u) end)
end

-- ---------------------------------------------------------------- Mirador del Calderón
function CL.Mirador.estado(lobby: any, s: number) setEstado(lobby.mirador, s) end
function CL.Mirador.banderola(lobby: any, n: number, on: boolean) setItem(lobby.mirador, "vientos", n, on) end
-- viento del Sur: gira la veleta y la manga de viento (yaw en grados; 0 = hacia -Z, el Calderón)
function CL.Mirador.viento(lobby: any, yawVeleta: number, yawManga: number?)
	local z: Zona = lobby.mirador
	girarY(z, "veleta", anclaPos(z, "Veleta"), yawVeleta)
	girarY(z, "manga", anclaPos(z, "Manga_Origen"), yawManga or yawVeleta)
end

-- ---------------------------------------------------------------- El Foso
function CL.Foso.estado(lobby: any, s: number) setEstado(lobby.foso, s) end
function CL.Foso.farol(lobby: any, n: number, on: boolean) setItem(lobby.foso, "faroles", n, on) end
-- Página 4 «plano»: aparece la puerta secreta y el pasillo a la Cámara del Eco
function CL.Foso.plano(lobby: any, on: boolean) setFlag(lobby.foso, "plano", on) end
-- u = 0 cerrada · 1 abierta (la hoja sube Z.PUERTA.dy)
function CL.Foso.puerta(lobby: any, u: number)
	local z: Zona = lobby.foso
	local P = z.data.PUERTA
	mover(z, z.porMueve[P.grupo] or {}, CFrame.new(0, P.dy * u, 0))
	z.ctx.puerta = u
end
function CL.Foso.animarPuerta(lobby: any, abrir: boolean?): RBXScriptConnection
	local z: Zona = lobby.foso
	local P = z.data.PUERTA
	local u0: number = z.ctx.puerta or 0
	local u1 = if abrir == false then 0 else 1
	return animar(P.dur, function(u) CL.Foso.puerta(lobby, u0 + (u1 - u0) * u) end)
end

-- ---------------------------------------------------------------- La Cámara del Eco
function CL.Eco.estado(lobby: any, s: number) setEstado(lobby.eco, s) end
function CL.Eco.pagina(lobby: any, n: number, on: boolean) setItem(lobby.eco, "paginas", n, on) end
-- Final B: mural 7, campana dorada con badajo, auras de los murales, estrellas
function CL.Eco.finalB(lobby: any, on: boolean) setFlag(lobby.eco, "finalb", on) end
function CL.Eco.anillos(lobby: any, on: boolean) setMostrar(lobby.eco, "anillo", on) end
-- balanceo de la campana (grados alrededor de X en el pivote Z.CAMPANA.pivote)
function CL.Eco.campana(lobby: any, ang: number)
	local z: Zona = lobby.eco
	local pv = z.data.CAMPANA.pivote
	local off = CFrame.new(pv[1], pv[2], pv[3]) * CFrame.Angles(math.rad(ang), 0, 0) * CFrame.new(-pv[1], -pv[2], -pv[3])
	mover(z, z.porRol[z.data.CAMPANA.rol] or {}, off)
end

-- ---------------------------------------------------------------- progreso (StoryData)
-- Aplica todo desde el progreso guardado. Devuelve los estados aplicados (Lobby2Logica.desdeProgreso).
function CL.aplicarProgreso(lobby: any, progreso: any, Story: any)
	local est = Logica.desdeProgreso(Story, progreso, { muelle = lobby.muelle.data, mirador = lobby.mirador.data })
	for _, par in { { "muelle", "zona_muelle" }, { "mirador", "zona_mirador" }, { "foso", "zona_foso" }, { "eco", "zona_camara_eco" } } do
		local k, abre = par[1], par[2]
		local z: Zona = lobby[k]
		z.ctx = Logica.ctxZona(est, abre)
		if k == "foso" and est.abiertas.zona_camara_eco then z.ctx.ocultar.tapon = true end   -- el pasillo del Foso se abre a la Cámara del Eco
		refrescar(z)
	end
	CL.Foso.puerta(lobby, if est.flags.plano then 1 else 0)
	lobby.progreso = est
	return est
end

return CL
