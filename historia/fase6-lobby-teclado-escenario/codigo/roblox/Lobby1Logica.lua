--!strict
--[[
	Lobby1Logica (ModuleScript) · Mixing Line · La Última Nota · Lobby 1 · lógica PURA de estados (sin APIs de Roblox -> se prueba en Luau puro).

	La usa ConstruirLobby1 para decidir, por Part, si se ve, con qué color/material/transparencia y si su luz está encendida.
	Es la MISMA regla que usan las vistas previas de Blender (_gen/fotos.py: resolver).

	Contexto (ctx):  { estado = int?,           -- estado global del Escenario 0..5 (Part sin n/act)
	                   teclas = { [n] = 0|1|2 }?, -- por tecla: 0 gris con sello · 1 encendida · 2 dorada
	                   actos  = { [a] = boolean }? }  -- estandarte del acto a: gris / en su color
	Part.est = { c = {color por estado}, m = {material por estado}, t = {transparencia por estado} } (índice 1 = estado 0; el último se repite).
	Part.desde / Part.hasta = visible solo con estado en [desde, hasta]. Part.oculto + Part.rol = solo si el rol está en 'mostrar'.
]]
local L = {}

export type Aspecto = { visible: boolean, color: string, material: string, transparencia: number, luz: boolean }

-- estado efectivo de una Part según su tipo (tecla n, acto act o global)
function L.estadoDe(p: any, ctx: any): number?
	local e: number? = ctx.estado
	if p.n ~= nil and ctx.teclas ~= nil then e = ctx.teclas[p.n] or 0 end
	if p.act ~= nil and ctx.actos ~= nil then e = (if ctx.actos[p.act] then 1 else 0) end
	return e
end

function L.aspecto(p: any, ctx: any, mostrar: { [string]: boolean }?): Aspecto
	local a: Aspecto = { visible = true, color = p.color, material = p.material, transparencia = p.transparency or 0, luz = true }
	if p.oculto and not (mostrar and p.rol and mostrar[p.rol]) then a.visible = false end
	local e = L.estadoDe(p, ctx)
	if e ~= nil then
		if p.desde ~= nil and e < p.desde then a.visible = false end
		if p.hasta ~= nil and e > p.hasta then a.visible = false end
		local es = p.est
		if es ~= nil then
			local i = math.min(e, (es.c and #es.c) or (es.m and #es.m) or (es.t and #es.t) or 1) + 1
			if es.c then a.color = es.c[math.min(i, #es.c)] or a.color end
			if es.m then a.material = es.m[math.min(i, #es.m)] or a.material end
			if es.t then a.transparencia = es.t[math.min(i, #es.t)] or a.transparencia end
		end
		if p.luz ~= nil and p.luz.desde ~= nil and e < p.luz.desde then a.luz = false end
	end
	return a
end

-- progreso -> estados del Lobby 1. Story = StoryData (teclas/actosCompletos/completado/ESCENARIO_ESTADO/CALDERON_ESCALA).
-- tecla n encendida = su capítulo (Z.TECLAS[n].nivel) completado; dorada si su nivel está en 'oro' ({[nivel] = true}).
function L.desdeProgreso(Story: any, progreso: any, teclasInfo: { any }, oro: { [string]: boolean }?)
	local teclas: { [number]: number } = {}
	local n = 0
	for _, t in teclasInfo do
		local on = Story.completado(progreso, t.nivel)
		teclas[t.n] = if not on then 0 elseif oro and oro[t.nivel] then 2 else 1
		if on then n += 1 end
	end
	local actosOk = Story.actosCompletos(progreso)
	local actos: { [number]: boolean } = {}
	for a = 1, 5 do actos[a] = L.actoCompleto(teclas, teclasInfo, a) end
	return {
		teclas = teclas, teclasEncendidas = n, actos = actos, actosCompletos = actosOk,
		escenario = Story.ESCENARIO_ESTADO[actosOk], calderon = Story.CALDERON_ESCALA[actosOk],
	}
end

-- un estandarte de acto se colorea cuando sus 5 teclas están encendidas
function L.actoCompleto(teclas: { [number]: number }, teclasInfo: { any }, a: number): boolean
	local hay = false
	for _, t in teclasInfo do
		if t.acto == a then
			hay = true
			if (teclas[t.n] or 0) < 1 then return false end
		end
	end
	return hay
end

-- Calderón: posición y tamaño escalados alrededor de Calderon_Centro (origen del marco local)
function L.escalar(centro: { number }, tam: { number }, k: number): ({ number }, { number })
	return { centro[1] * k, centro[2] * k, centro[3] * k }, { tam[1] * k, tam[2] * k, tam[3] * k }
end

-- polvo flotante del Escenario en gris: desplazamiento vertical/lateral en el tiempo t para la mota i
function L.polvo(t: number, i: number): (number, number)
	return math.sin(t * 0.35 + i * 1.7) * 0.5, math.cos(t * 0.23 + i * 2.3) * 0.35
end

-- Composición: el arco del teclado concéntrico con el frente del Escenario (girado 180°), el Calderón arriba al fondo.
-- Cada zona va en su marco local; ConstruirLobby1 compone con CFrame.
L.COMPOSICION = {
	teclado = { yaw = 180, centroArco = { 0, 0, 60 }, comoEscenario = { 0, 0, 0 } }, -- centro del arco = frente del Escenario (z = 0)
	calderon = { pos = { 0, 42, -85 }, yaw = 0 },                                     -- sobre el fondo del Escenario, mira a la plaza (+Z)
}

return L
