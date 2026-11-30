--!strict
--[[
	Lobby2Logica (ModuleScript) · Mixing Line · La Última Nota · Lobby 2 · lógica PURA de estados (sin APIs de Roblox -> se prueba en Luau puro).

	La usa ConstruirLobby2 para decidir, por Part, si se ve, con qué color/material/transparencia y si su luz está encendida.
	Es la MISMA regla que usan las vistas previas de Blender (lobby2/_gen/fotos.py: resolver2).

	Contexto (ctx) por zona:
	  { abierta = boolean,                 -- StoryData.desbloqueados(progreso)[Z.ABRE]
	    estado = int,                      -- StoryData.actosCompletos 0..5 (estado global, índice del est de cada Part)
	    items = { boyas|vientos|faroles|paginas = { [n] = 0|1 } },   -- listas: Part.lista + Part.n
	    flags = { plano = boolean, finalb = boolean },               -- Part.flag (solo con la bandera) / Part.sinflag (solo sin ella)
	    ocultar = { [rol] = true }? }      -- roles que el código esconde (p. ej. 'tapon' del pasillo del Foso cuando la Cámara del Eco está abierta)
	Part.siempre = visible aunque la zona esté cerrada. Part.est = { c, m, t } por estado (índice 1 = estado 0; para Parts con lista, por item 0/1).
	Part.desde / hasta = visible solo con estado (o item) en [desde, hasta]. Part.oculto + Part.rol = solo si el rol está en 'mostrar'.
	Part.mueve = grupo móvil (barca, puerta) que ConstruirLobby2 desplaza con Muelle.zarpar / Foso.puerta.
]]
local L = {}

export type Aspecto = { visible: boolean, color: string, material: string, transparencia: number, luz: boolean }

function L.estadoDe(p: any, ctx: any): number
	if p.lista ~= nil then
		local l = ctx.items and ctx.items[p.lista]
		return (l and l[p.n]) or 0
	end
	return ctx.estado or 0
end

function L.aspecto(p: any, ctx: any, mostrar: { [string]: boolean }?): Aspecto
	local a: Aspecto = { visible = true, color = p.color, material = p.material, transparencia = p.transparency or 0, luz = true }
	local flags = ctx.flags or {}
	if p.oculto and not (mostrar and p.rol and mostrar[p.rol]) then a.visible = false end
	if p.rol ~= nil and ctx.ocultar ~= nil and ctx.ocultar[p.rol] then a.visible = false end
	if not ctx.abierta and not p.siempre then a.visible = false end
	if p.flag ~= nil and not flags[p.flag] then a.visible = false end
	if p.sinflag ~= nil and flags[p.sinflag] then a.visible = false end
	local e = L.estadoDe(p, ctx)
	if p.desde ~= nil and e < p.desde then a.visible = false end
	if p.hasta ~= nil and e > p.hasta then a.visible = false end
	local es = p.est
	if es ~= nil then
		local n = (es.c and #es.c) or (es.m and #es.m) or (es.t and #es.t) or 1
		local i = math.min(e + 1, n)
		if es.c then a.color = es.c[math.min(i, #es.c)] or a.color end
		if es.m then a.material = es.m[math.min(i, #es.m)] or a.material end
		if es.t then a.transparencia = es.t[math.min(i, #es.t)] or a.transparencia end
	end
	if p.luz ~= nil and p.luz.desde ~= nil and e < p.luz.desde then a.luz = false end
	return a
end

-- lista de la progresión que guarda StoryData: progreso._story.faroles = { [n] = true } (o un número N = los N primeros).
-- Nuevo campo del contrato de progreso (lo escribe el minijuego de cada farol de la Galería del Foso); StoryData.paginas ya lee _story.pages.
function L.faroles(progreso: any): { [number]: number }
	local out: { [number]: number } = {}
	local f = progreso and progreso._story and progreso._story.faroles
	if type(f) == "number" then
		for n = 1, math.min(15, math.floor(f)) do out[n] = 1 end
	elseif type(f) == "table" then
		for n = 1, 15 do if f[n] == true or f[n] == 1 then out[n] = 1 end end
	end
	return out
end

-- progreso -> estados del Lobby 2. Story = StoryData. datos = { muelle = Z, mirador = Z, ... } (para boyas/vientos: nivel completado).
function L.desdeProgreso(Story: any, progreso: any, datos: any)
	local estado = Story.actosCompletos(progreso)
	local abiertas = Story.desbloqueados(progreso)
	local pages = progreso and progreso._story and progreso._story.pages
	local function pagina(id: string): boolean return type(pages) == "table" and pages[id] == true end
	local boyas: { [number]: number } = {}
	for _, b in datos.muelle.BOYAS do boyas[b.n] = if Story.completado(progreso, b.nivel) then 1 else 0 end
	local vientos: { [number]: number } = {}
	for _, v in datos.mirador.VIENTOS do vientos[v.n] = if Story.completado(progreso, v.nivel) then 1 else 0 end
	local paginas: { [number]: number } = {}
	for n, pg in Story.PAGINAS do paginas[n] = if pagina(pg.id) then 1 else 0 end
	local faroles = L.faroles(progreso)
	local nF = 0
	for _ in faroles do nF += 1 end
	return {
		estado = estado, abiertas = abiertas,
		items = { boyas = boyas, vientos = vientos, faroles = faroles, paginas = paginas },
		flags = { plano = pagina("plano") or abiertas.zona_camara_eco == true, finalb = Story.finalB(progreso) },
		nFaroles = nF, nPaginas = Story.paginas(progreso),
		calderon = Story.CALDERON_ESCALA[estado],
	}
end

-- contexto de cada zona a partir del resultado de desdeProgreso
function L.ctxZona(est: any, abre: string): any
	return { abierta = est.abiertas[abre] == true, estado = est.estado, items = est.items, flags = est.flags, ocultar = {} }
end

-- Composición propuesta (marco del Lobby 1: frente del Escenario en el origen, +Z a la plaza). Cada zona va en su marco local; ConstruirLobby2 compone con CFrame.
--   foso: su 'Trampilla_Foso_Base' = Trampilla_Foso del Escenario (Lobby 1: -11, 2.74, -9.5); sin giro (la galería corre bajo el Escenario hacia el fondo).
--   camaraEco: su umbral encaja en 'Pasillo_Eco_Fin' del Foso (se compone con el marco del Foso: z local -41.3).
--   mirador: yaw para que el -Z local mire al Calderón (Lobby 1: 0, 42, -85); el cabeceo del telescopio es fijo (21°), ver IMPLEMENTACION.md.
--   muelle: orilla al oeste de la plaza, el lago hacia -X. Posiciones del Muelle y del Mirador = propuesta a validar con el mapa del parque.
L.COMPOSICION = {
	muelle = { pos = { -170, 0, 70 }, yaw = 90 },
	mirador = { pos = { 150, 35.6, 40 }, yaw = 50.2 },
	foso = { pos = { -11, -14.16, -54.9 }, yaw = 0 },
	camaraEco = { enFoso = { 0, 0, -41.3 }, yaw = 0 },
}

return L
