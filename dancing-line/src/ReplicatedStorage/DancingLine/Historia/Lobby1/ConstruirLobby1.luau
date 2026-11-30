--!strict
--[[
	ConstruirLobby1 (ModuleScript) · Mixing Line · La Última Nota · Lobby 1: Gran Teclado + Escenario (6 estados) + Calderón en el cielo.

	local CL = require(ReplicatedStorage.Lobby1.ConstruirLobby1)
	local lobby = CL.construir(marcoCFrame, workspace.Lobby)      -- marco: frente del Escenario en el origen, +Z local mira a la plaza (butacas)
	CL.aplicarProgreso(lobby, progreso, StoryData, oro)           -- teclas, estandartes, Escenario y Calderón según StoryData (oro = {[nivel]=true})
	local d = CL.Teclado.presionar(lobby, 7, true)                -- hunde la tecla 7 y devuelve el Vector3 que debe bajar su golem (suelta con false)
	CL.Escenario.estado(lobby, 3)                                  -- 0 gris … 5 completo (lo hace aplicarProgreso con StoryData.ESCENARIO_ESTADO)
	CL.Escenario.trapos(lobby, true)                               -- los Mudos tapan el Escenario con trapos grises
	CL.Escenario.luz(lobby, "M5", true)                            -- una bombilla de la marquesina / foco F1..F6
	CL.Calderon.escala(lobby, 0.6)                                 -- StoryData.CALDERON_ESCALA[actos]; animarEscala(lobby, k, dur) la reduce suave
	CL.Calderon.silueta(lobby, true) ; CL.Calderon.gotas(lobby, true)
	CL.ancla(lobby, "Camara_PG_Escenario")                         -- cualquiera de las 180 anclas (Attachment en cualquier zona); CL.anclas(lobby)

	- Tres Models (Zona_Teclado, Zona_Escenario, Zona_Calderon) dentro de Lobby1; cada uno con su Folder por grupo y su Part «Anclas».
	- Todas las Parts ancladas; colisión solo en suelo/escenario/podio/cubierta grandes; resto decorativo (barato en móvil).
	- Los 25 golems y Doña Concha NO van aquí: son modelos aparte que se colocan en las anclas Golem_<clave> / Golem_Fila_<clave> / PuntoNPC_*.
	- Hecho para el cliente; el servidor solo necesita el progreso.
]]
local RunService = game:GetService("RunService")
local Logica = require(script.Parent:WaitForChild("Lobby1Logica")) :: any
local DTeclado = require(script.Parent:WaitForChild("ZonaTecladoData")) :: any
local DEscenario = require(script.Parent:WaitForChild("ZonaEscenarioData")) :: any
local DCalderon = require(script.Parent:WaitForChild("CalderonData")) :: any

local CL: any = {}
CL.Teclado = {}
CL.Escenario = {}
CL.Calderon = {}
CL.COMPOSICION = Logica.COMPOSICION

local COLISION = { Suelo = true, Escenario = true, Podio = true, Caja = true, Plaza = true }
local GRANDES = 3.0

type Zona = {
	nombre: string, data: any, modelo: Model, marco: CFrame,
	partes: { { inst: BasePart, d: any, base: CFrame, tam: Vector3, luces: { Light }, vis: boolean } },
	porN: { [number]: { any } }, porAct: { [number]: { any } }, porId: { [string]: { any } }, porRol: { [string]: { any } }, porGrupo: { [string]: { any } },
	ctx: any, mostrar: { [string]: boolean }, forzar: { [string]: boolean }, anclas: Part,
}

local function cf(p: any): CFrame
	local r = p.rot
	return CFrame.new(p.center[1], p.center[2], p.center[3]) * CFrame.Angles(math.rad(r[1]), math.rad(r[2]), math.rad(r[3]))
end

local function indexar(t: { [any]: { any } }, k: any, v: any)
	local l = t[k]; if not l then l = {}; t[k] = l end
	table.insert(l, v)
end

local function construirZona(nombre: string, data: any, marco: CFrame, padre: Instance): Zona
	local modelo = Instance.new("Model")
	modelo.Name = nombre
	local z: Zona = {
		nombre = nombre, data = data, modelo = modelo, marco = marco, partes = {},
		porN = {}, porAct = {}, porId = {}, porRol = {}, porGrupo = {}, ctx = {}, mostrar = {}, forzar = {}, anclas = nil :: any,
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
		part.CanCollide = (COLISION[p.grupo] == true and grande and not p.oculto) or p.sensor == true
		part.CanQuery = part.CanCollide or p.rol ~= nil
		part.CanTouch = p.sensor == true
		part.CastShadow = grande and p.material ~= "Neon"
		if p.transparency then part.Transparency = p.transparency end
		if p.rol then part:SetAttribute("Rol", p.rol) end
		if p.n then part:SetAttribute("Tecla", p.n) end
		if p.act then part:SetAttribute("Acto", p.act) end
		if p.id then part:SetAttribute("Lampara", p.id) end
		part:SetAttribute("I", i) -- (30/11/2026) para que el cliente la reconozca (CL.adoptar)
		local luces: { Light } = {}
		if p.luz then
			local L: Light
			if p.luz.tipo == "SpotLight" then
				local s = Instance.new("SpotLight"); s.Angle = p.luz.angulo or 40; s.Face = Enum.NormalId[p.luz.cara or "Front"]; L = s
			else L = Instance.new("PointLight") end
			L.Color = Color3.fromHex(p.luz.color); L.Brightness = p.luz.brillo; (L :: any).Range = p.luz.rango
			L.Shadows = p.luz.sombras == true
			L.Parent = part
			table.insert(luces, L)
		end
		part.Parent = g
		local reg = { inst = part, d = p, base = part.CFrame, tam = part.Size, luces = luces, vis = true }
		table.insert(z.partes, reg)
		if p.n then indexar(z.porN, p.n, reg) end
		if p.act then indexar(z.porAct, p.act, reg) end
		if p.id then indexar(z.porId, p.id, reg) end
		if p.rol then indexar(z.porRol, p.rol, reg) end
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
		if a.visible then
			inst.Color = Color3.fromHex(a.color)
			inst.Material = (Enum.Material :: any)[a.material]
		end
		for _, l in r.luces do l.Enabled = a.visible and a.luz end
	end
end

-- ---------------------------------------------------------------- construcción
-- opciones: { teclado = CFrame?, escenario = CFrame?, calderon = CFrame? } para recolocar zonas; por defecto la COMPOSICION.
function CL.construir(marco: CFrame, padre: Instance?, opciones: any?)
	local raiz = Instance.new("Model"); raiz.Name = "Lobby1"
	local C = Logica.COMPOSICION
	local mEsc = (opciones and opciones.escenario) or marco
	local c = C.teclado.centroArco
	-- p_esc = Ry(180°) * (p_teclado - centroArco): el centro del arco cae en el frente del Escenario y las teclas lo miran
	local mTec = (opciones and opciones.teclado) or (mEsc * CFrame.new(C.teclado.comoEscenario[1], C.teclado.comoEscenario[2], C.teclado.comoEscenario[3])
		* CFrame.Angles(0, math.rad(C.teclado.yaw), 0) * CFrame.new(-c[1], -c[2], -c[3]))
	local mCal = (opciones and opciones.calderon) or (mEsc * CFrame.new(C.calderon.pos[1], C.calderon.pos[2], C.calderon.pos[3]) * CFrame.Angles(0, math.rad(C.calderon.yaw), 0))
	local lobby = {
		modelo = raiz,
		teclado = construirZona("Zona_Teclado", DTeclado, mTec, raiz),
		escenario = construirZona("Zona_Escenario", DEscenario, mEsc, raiz),
		calderon = construirZona("Zona_Calderon", DCalderon, mCal, raiz),
		progreso = nil :: any,
	}
	-- estado inicial: todo en silencio
	lobby.teclado.ctx = { teclas = {}, actos = {}, estado = 0 }
	lobby.escenario.ctx = { estado = 0 }
	lobby.calderon.ctx = { estado = 0 }
	pintar(lobby.teclado, lobby.teclado.partes); pintar(lobby.escenario, lobby.escenario.partes); pintar(lobby.calderon, lobby.calderon.partes)
	raiz.Parent = padre
	return lobby
end

--[[
	(30/11/2026, tanda D) ADOPTAR en el cliente lo que construyó el servidor:
	el servidor arma el Lobby 1 en silencio (gris) para todos; cada cliente
	lo pinta con SU progreso. Cada pieza lleva el atributo "I" (su número en
	los datos). Con StreamingEnabled las piezas llegan y se van: cuando una
	vuelve, se registra otra vez y se pinta.
]]
local function adoptarZona(nombre: string, data: any, modelo: Model): Zona
	local raizA = modelo:FindFirstChild("Anclas") :: Part?
	local z: Zona = {
		nombre = nombre, data = data, modelo = modelo, marco = if raizA then raizA.CFrame else modelo:GetPivot(), partes = {},
		porN = {}, porAct = {}, porId = {}, porRol = {}, porGrupo = {}, ctx = {}, mostrar = {}, forzar = {}, anclas = raizA :: any,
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
			local k = z.ctx and z.ctx.escala
			if k and k > 0 and k ~= 1 then
				local rel = z.marco:ToObjectSpace(reg.base)
				inst.Size = reg.tam * k
				inst.CFrame = z.marco * (rel.Rotation + rel.Position * k)
			end
			if k and k <= 0 then
				inst.Transparency = 1
			else
				pintar(z, { reg })
			end
			return
		end
		reg = { inst = inst, d = p, base = inst.CFrame, tam = inst.Size, luces = luces, vis = true }
		porI[i] = reg
		table.insert(z.partes, reg)
		if p.n then indexar(z.porN, p.n, reg) end
		if p.act then indexar(z.porAct, p.act, reg) end
		if p.id then indexar(z.porId, p.id, reg) end
		if p.rol then indexar(z.porRol, p.rol, reg) end
		indexar(z.porGrupo, p.grupo, reg)
		-- (la que llega tarde por el streaming, con lo que ya se pintó; y en
		-- el Calderón, a su tamaño de ahora)
		if z.pintada then
			local k = z.ctx and z.ctx.escala
			if k and k ~= 1 then
				if k <= 0 then
					inst.Transparency = 1
				else
					local rel = z.marco:ToObjectSpace(reg.base)
					inst.Size = reg.tam * k
					inst.CFrame = z.marco * (rel.Rotation + rel.Position * k)
				end
			end
			if not (k and k <= 0) then
				pintar(z, { reg })
			end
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

-- el Lobby 1 que ya está en el mundo (workspace.Lobby.Lobby1): misma tabla que CL.construir
function CL.adoptar(raiz: Model)
	local function zona(nombre: string, data: any)
		local m = raiz:WaitForChild(nombre, 30) :: Model
		return adoptarZona(nombre, data, m)
	end
	local lobby = {
		modelo = raiz,
		teclado = zona("Zona_Teclado", DTeclado),
		escenario = zona("Zona_Escenario", DEscenario),
		calderon = zona("Zona_Calderon", DCalderon),
		progreso = nil :: any,
	}
	lobby.teclado.ctx = { teclas = {}, actos = {}, estado = 0 }
	lobby.escenario.ctx = { estado = 0 }
	lobby.calderon.ctx = { estado = 0 }
	return lobby
end

local function buscarAncla(zona: Zona, nombre: string): Attachment?
	if not zona.anclas then return nil end
	local a = zona.anclas:FindFirstChild(nombre)
	return if a and a:IsA("Attachment") then a else nil
end
function CL.ancla(lobby: any, nombre: string): Attachment?
	return buscarAncla(lobby.teclado, nombre) or buscarAncla(lobby.escenario, nombre) or buscarAncla(lobby.calderon, nombre)
end
function CL.anclas(lobby: any): { [string]: Attachment }
	local out = {}
	for _, k in { "teclado", "escenario", "calderon" } do
		for _, a in (if lobby[k].anclas then lobby[k].anclas:GetChildren() else {}) do
			if a:IsA("Attachment") and not out[a.Name] then out[a.Name] = a end
		end
	end
	return out
end

-- ---------------------------------------------------------------- Gran Teclado
-- estado de una tecla: 0 gris con sello de cera · 1 encendida (marfil/ébano + aro y testigo del color del golem) · 2 dorada
function CL.Teclado.estado(lobby: any, n: number, s: number)
	local z: Zona = lobby.teclado
	z.ctx.teclas[n] = s
	pintar(z, z.porN[n] or {})
	-- si esa tecla completa (o rompe) un acto, el estandarte cambia
	local acto = nil
	for _, t in z.data.TECLAS do if t.n == n then acto = t.acto end end
	if acto then CL.Teclado.acto(lobby, acto, Logica.actoCompleto(z.ctx.teclas, z.data.TECLAS, acto)) end
end
function CL.Teclado.encender(lobby: any, n: number) CL.Teclado.estado(lobby, n, 1) end
function CL.Teclado.dorar(lobby: any, n: number) CL.Teclado.estado(lobby, n, 2) end
function CL.Teclado.apagar(lobby: any, n: number) CL.Teclado.estado(lobby, n, 0) end

-- estandarte del acto a: gris / en el color del acto
function CL.Teclado.acto(lobby: any, a: number, completo: boolean)
	local z: Zona = lobby.teclado
	z.ctx.actos[a] = completo
	pintar(z, z.porAct[a] or {})
end

-- hunde (o suelta) la tecla; devuelve el Vector3 (mundo) que debe bajar el golem de esa tecla
function CL.Teclado.presionar(lobby: any, n: number, abajo: boolean): Vector3
	local z: Zona = lobby.teclado
	local d = z.data.ARCO.hunde
	local off = z.marco:VectorToWorldSpace(Vector3.new(0, if abajo then -d else 0, 0))
	for _, r in z.porN[n] or {} do
		if r.d.hunde then r.inst.CFrame = r.base + off end
	end
	return off
end

function CL.Teclado.estadoDesdeProgreso(lobby: any, est: any)
	local z: Zona = lobby.teclado
	z.ctx.teclas = est.teclas; z.ctx.actos = est.actos
	pintar(z, z.partes)
end

-- ---------------------------------------------------------------- Escenario (0 gris … 5 completo)
function CL.Escenario.estado(lobby: any, s: number)
	local z: Zona = lobby.escenario
	z.ctx.estado = s
	pintar(z, z.partes)
	lobby.estadoEscenario = s
end

-- los Mudos tapan el Escenario con trapos grises (Concertino del Alba); también "trampilla" (rol) si se quiere forzar
function CL.Escenario.trapos(lobby: any, on: boolean)
	local z: Zona = lobby.escenario
	z.mostrar.trapo = on or nil
	pintar(z, z.porRol.trapo or {})
end

-- lámpara individual: "M1".."M31" (marquesina) · "F1".."F6" (focos). on -> Neon encendido; off -> aspecto del estado 1 (apagada)
function CL.Escenario.luz(lobby: any, id: string, on: boolean)
	local z: Zona = lobby.escenario
	for _, r in z.porId[id] or {} do
		local aspOn = Logica.aspecto(r.d, { estado = 5 }, nil)
		local aspOff = Logica.aspecto(r.d, { estado = 1 }, nil)
		local a = if on then aspOn else aspOff
		r.inst.Color = Color3.fromHex(a.color); r.inst.Material = (Enum.Material :: any)[a.material]
		for _, l in r.luces do l.Enabled = on end
	end
end

-- polvo flotante (estado gris) · devuelve la conexión
function CL.Escenario.animar(lobby: any, reloj: (() -> number)?): RBXScriptConnection
	local z: Zona = lobby.escenario
	local motas = z.porGrupo.Polvo or {}
	return RunService.RenderStepped:Connect(function()
		local t = if reloj then reloj() else os.clock()
		for i, r in motas do
			if r.vis then
				local dy, dx = Logica.polvo(t, i)
				r.inst.CFrame = r.base + z.marco:VectorToWorldSpace(Vector3.new(dx, dy, 0))
			end
		end
	end)
end

-- ---------------------------------------------------------------- Calderón
function CL.Calderon.escala(lobby: any, k: number)
	local z: Zona = lobby.calderon
	z.ctx.escala = k
	for _, r in z.partes do
		local inst: BasePart = r.inst
		if k <= 0 then
			inst.Transparency = 1; inst.CastShadow = false
		else
			local rel = z.marco:ToObjectSpace(r.base)             -- CFrame local original
			inst.Size = r.tam * k
			inst.CFrame = z.marco * (rel.Rotation + rel.Position * k)
		end
	end
	if k > 0 then pintar(z, z.partes) end
end

-- reduce/crece el Calderón suavemente (cliente); devuelve la conexión
function CL.Calderon.animarEscala(lobby: any, k: number, dur: number?): RBXScriptConnection
	local z: Zona = lobby.calderon
	local k0: number = z.ctx.escala or 1
	local d = dur or 3
	local t0 = os.clock()
	local con: RBXScriptConnection
	con = RunService.Heartbeat:Connect(function()
		local u = math.clamp((os.clock() - t0) / d, 0, 1)
		u = u * u * (3 - 2 * u)
		CL.Calderon.escala(lobby, k0 + (k - k0) * u)
		if u >= 1 then con:Disconnect() end
	end)
	return con
end

function CL.Calderon.silueta(lobby: any, on: boolean)
	local z: Zona = lobby.calderon
	z.mostrar.silueta = on or nil
	pintar(z, z.porRol.silueta or {})
end
function CL.Calderon.gotas(lobby: any, on: boolean)
	local z: Zona = lobby.calderon
	z.mostrar.gota = on or nil
	pintar(z, z.porRol.gota or {})
end

-- ---------------------------------------------------------------- progreso (StoryData)
-- oro = { [nivel] = true } para teclas doradas. Devuelve los estados aplicados.
function CL.aplicarProgreso(lobby: any, progreso: any, Story: any, oro: { [string]: boolean }?)
	local est = Logica.desdeProgreso(Story, progreso, lobby.teclado.data.TECLAS, oro)
	CL.Teclado.estadoDesdeProgreso(lobby, est)
	CL.Escenario.estado(lobby, est.escenario)
	CL.Calderon.escala(lobby, est.calderon)
	lobby.progreso = est
	return est
end

return CL
