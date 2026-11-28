--!strict
--[[
	DueloBot (ModuleScript, SERVIDOR · puro) · IA de relleno del Duelo de Líneas: 1 jugador contra 1–3 bots siempre funciona.

	  local Bot = require(path.DueloBot)
	  local giro, dorado = Bot.decidir(ronda, slot, "normal", rng)   -- antes de resolver cada tiempo (ronda:avanzar())
	  if giro ~= 0 then ronda:fijarGiro(slot, ronda.golpe + 1, giro, dorado) end

	Cómo piensa (por cada opción: recto / izquierda / derecha):
	  1. Descarta casillas mortales (borde, rastro). Penaliza casillas a las que otra cabeza puede entrar este mismo tiempo
	     (choque frontal) salvo que no quede otra.
	  2. Espacio: relleno por inundación (BFS) desde la casilla destino -> casillas alcanzables. Evita meterse en bolsas.
	  3. Territorio (Voronoi): casillas a las que llega antes que cualquier rival (BFS multi-origen). Corta el paso a los rivales.
	  4. Anticipación: en "dificil" mira 2 tiempos (la mejor continuación de cada opción).
	  5. Notas doradas: las busca sólo si el espacio es seguro. Pequeña preferencia por seguir recto (líneas limpias).
	  Niveles: facil (despistes, pocos dorados) · normal · dificil. Determinista con la semilla de la ronda (rng = DueloLogica.Rng).
	  NO mira los giros pendientes de los humanos para ese tiempo (sería ventaja injusta): decide con el estado ya resuelto.
]]
local Bot = {}

Bot.NIVELES = {
	facil = { despiste = 0.14, dorado = 0.25, voronoi = 0.0, anticipa = false, nota = 6, ruido = 6 },
	normal = { despiste = 0.04, dorado = 0.5, voronoi = 0.5, anticipa = false, nota = 10, ruido = 2 },
	dificil = { despiste = 0.0, dorado = 0.75, voronoi = 1.0, anticipa = true, nota = 12, ruido = 0.5 },
}
Bot.TOPE_BFS = 260   -- casillas máximas a contar por inundación (suficiente para distinguir bolsas)

local function vecinos(L: any, k: number): { number }
	local i, j = L.ij(k)
	local out = {}
	for d = 0, 3 do
		local v = L.DIRS[d]
		local ni, nj = i + v[1], j + v[2]
		if L.dentro(ni, nj) then table.insert(out, L.idx(ni, nj)) end
	end
	return out
end

-- casillas alcanzables desde 'k' sin pisar ocupadas ni 'extra'
local function inundar(L: any, ocup: { [number]: any }, extra: { [number]: boolean }, k: number, tope: number): number
	local visto = { [k] = true }
	local cola = { k }
	local n, h = 0, 1
	while h <= #cola and n < tope do
		local c = cola[h]; h += 1; n += 1
		for _, v in vecinos(L, c) do
			if not visto[v] and not ocup[v] and not extra[v] then visto[v] = true; table.insert(cola, v) end
		end
	end
	return n
end

-- Voronoi: nº de casillas a las que 'yo' (desde k) llega estrictamente antes que cualquier rival
local function territorio(L: any, ocup: { [number]: any }, k: number, rivales: { number }): number
	local dist: { [number]: number } = {}
	local dueno: { [number]: number } = {}   -- 1 = yo, 2 = rival, 0 = empate
	local cola = {}
	dist[k] = 0; dueno[k] = 1; table.insert(cola, k)
	for _, r in rivales do
		if dist[r] == nil then dist[r] = 0; dueno[r] = 2; table.insert(cola, r) end
	end
	local h, mio = 1, 0
	while h <= #cola do
		local c = cola[h]; h += 1
		if dueno[c] == 1 then mio += 1 end
		for _, v in vecinos(L, c) do
			if not ocup[v] then
				if dist[v] == nil then
					dist[v] = dist[c] + 1; dueno[v] = dueno[c]; table.insert(cola, v)
				elseif dist[v] == dist[c] + 1 and dueno[v] ~= dueno[c] then
					dueno[v] = 0
				end
			end
		end
	end
	return mio
end

-- distancia BFS a la nota más cercana (o nil)
local function distNota(L: any, ocup: { [number]: any }, notas: { [number]: boolean }, k: number): number?
	if notas[k] then return 0 end
	local dist = { [k] = 0 }
	local cola, h = { k }, 1
	while h <= #cola do
		local c = cola[h]; h += 1
		if dist[c] > 14 then break end
		for _, v in vecinos(L, c) do
			if dist[v] == nil and not ocup[v] then
				dist[v] = dist[c] + 1
				if notas[v] then return dist[v] end
				table.insert(cola, v)
			end
		end
	end
	return nil
end

-- puntúa entrar en la casilla k mirando hacia 'dir'
local function evaluar(L: any, ronda: any, slot: number, k: number, peligro: { [number]: boolean }, cfg: any, rivales: { number }): number
	local ocup = ronda.ocup
	local espacio = inundar(L, ocup, { [k] = true }, k, Bot.TOPE_BFS)
	-- inundar cuenta desde k (k no está en ocup aún): espacio incluye la propia k
	local s = espacio * 10
	if cfg.voronoi > 0 and #rivales > 0 then
		ocup[k] = slot
		s += territorio(L, ocup, k, rivales) * 4 * cfg.voronoi
		ocup[k] = nil
	end
	if peligro[k] then s -= 2500 end
	if espacio >= 40 then
		local dn = distNota(L, ocup, ronda.notas, k)
		if dn then s += math.max(0, 14 - dn) * cfg.nota end
	end
	return s
end

function Bot.decidir(ronda: any, slot: number, nivel: string?, rng: any): (number, boolean)
	local L = Bot.L
	local cfg = Bot.NIVELES[nivel or "normal"] or Bot.NIVELES.normal
	local ln = ronda.lineas[slot]
	if not ln or not ln.vivo then return 0, false end
	-- casillas que una cabeza rival puede pisar este tiempo (frontal) y cabezas rivales
	local peligro: { [number]: boolean } = {}
	local rivales: { number } = {}
	for _, s in ronda.orden do
		local o = ronda.lineas[s]
		if s ~= slot and o.vivo then
			table.insert(rivales, L.idx(o.i, o.j))
			for _, g in { 0, -1, 1 } do
				local d = L.DIRS[L.girarDir(o.dir, g)]
				local ni, nj = o.i + d[1], o.j + d[2]
				if L.dentro(ni, nj) then peligro[L.idx(ni, nj)] = true end
			end
		end
	end
	local opciones = {}
	for _, g in { 0, -1, 1 } do
		local dir = L.girarDir(ln.dir, g)
		local d = L.DIRS[dir]
		local ni, nj = ln.i + d[1], ln.j + d[2]
		if L.dentro(ni, nj) and not ronda.ocup[L.idx(ni, nj)] then
			local k = L.idx(ni, nj)
			local s = evaluar(L, ronda, slot, k, peligro, cfg, rivales)
			if cfg.anticipa then   -- 2 tiempos: la mejor continuación desde k
				ronda.ocup[k] = slot
				local mejor2 = -1e9
				for _, g2 in { 0, -1, 1 } do
					local d2 = L.DIRS[L.girarDir(dir, g2)]
					local mi, mj = ni + d2[1], nj + d2[2]
					if L.dentro(mi, mj) and not ronda.ocup[L.idx(mi, mj)] then
						mejor2 = math.max(mejor2, inundar(L, ronda.ocup, { [L.idx(mi, mj)] = true }, L.idx(mi, mj), Bot.TOPE_BFS) * 10)
					end
				end
				ronda.ocup[k] = nil
				if mejor2 < 0 then s -= 5000 else s = s * 0.5 + mejor2 * 0.5 end
			end
			if g == 0 then s += 6 end                       -- preferencia leve por seguir recto
			s += (rng:real() - 0.5) * cfg.ruido * 10
			table.insert(opciones, { giro = g, s = s })
		end
	end
	if #opciones == 0 then return 0, false end            -- sin salida: sigue recto (y choca)
	table.sort(opciones, function(a, b) return a.s > b.s end)
	local elegido = opciones[1]
	-- despiste (facil/normal): a veces elige otra opción segura si no es claramente peor
	if #opciones > 1 and rng:real() < cfg.despiste and opciones[2].s > opciones[1].s * 0.6 then elegido = opciones[2] end
	local dorado = elegido.giro ~= 0 and rng:real() < cfg.dorado
	return elegido.giro, dorado
end

-- nivel recomendado para rellenar según la racha del humano (adaptativo, opcional)
function Bot.nivelPara(victoriasHumano: number): string
	if victoriasHumano >= 3 then return "dificil" elseif victoriasHumano >= 1 then return "normal" end
	return "facil"
end

-- nombres de los autómatas de Tomasa (original)
Bot.NOMBRES = { "Tuerca", "Bielita", "Remachín", "Chispa", "Manivela", "Engranajito" }

-- inyección de DueloLogica (para poder testear sin Roblox): Bot.L = require(DueloLogica)
Bot.L = nil :: any
if script then
	-- (Mixing Line) DueloLogica vive en ReplicatedStorage.DancingLine.Minijuegos.Duelo,
	-- no junto a este módulo: con WaitForChild aquí el servidor se quedaba esperando
	local junto = (script :: any).Parent:FindFirstChild("DueloLogica")
	Bot.L = require(junto or game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
		:WaitForChild("Minijuegos"):WaitForChild("Duelo"):WaitForChild("DueloLogica"))
end

return Bot
