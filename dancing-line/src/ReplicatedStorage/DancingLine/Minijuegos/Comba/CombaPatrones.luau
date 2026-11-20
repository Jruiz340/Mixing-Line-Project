--!strict
--[[
	CombaPatrones (ModuleScript, COMPARTIDO cliente+servidor) · La Comba de los Golems · Mixing Line
	Lógica pura (sin servicios de Roblox): plan de la ronda a partir de una semilla, ángulo de la cuerda y juicio de saltos.
	Cliente y servidor generan EXACTAMENTE el mismo plan con la misma semilla (RNG propio, no Random.new).

	  local P = require(ReplicatedStorage.Minijuegos.Comba.CombaPatrones)
	  local plan = P.generar(semilla)                 -- { golpes = {...}, pases = {...}, duracion = s }
	  local ang  = P.angulo(plan, t)                  -- radianes acumulados; cuerda ABAJO cuando ang % 2π == 0, ARRIBA en π
	  local est  = P.evaluar(plan, saltos, hasta, RC) -- juicio de una lista de despegues (s desde t0, ya sin offset)

	Tiempos en SEGUNDOS desde t0 (t0 = primer golpe juzgado, 1 tiempo después del "¡YA!" de RC.cuentaAtras).
	Tipos de golpe:
	  "salto"    la cuerda toca el suelo -> hay que estar en el aire.
	  "silencio" la música calla y la cuerda se queda ARRIBA (amago de los golems) -> si saltas, te enredas.
	  "doble"    doble tiempo: la cuerda da DOS vueltas en ese tiempo -> un salto alto que cubra los dos pases.
	El tempo sube P.BPM_PASO cada P.SALTOS_POR_TEMPO saltos (los silencios no cuentan) hasta P.BPM_MAX.
]]
local P = {}

-- (Mixing Line, 19/11/2026, el dueño: "empieza demasiado rápido y frenético,
-- demasiado castigador, no es progresivo") antes 90 bpm, +10 cada 8 saltos
-- hasta 150, silencios desde la 3ª frase, dobles desde la 5ª y un fallo te
-- echaba. Ahora: 70 bpm, +5 cada 12 saltos hasta 125, 3 frases de
-- calentamiento, silencios desde la 5ª, dobles desde la 8ª y 3 VIDAS.
P.BPM_INICIO = 70
P.BPM_PASO = 5
P.BPM_MAX = 125
P.SALTOS_POR_TEMPO = 12
P.DURACION_MAX = 120          -- s; si quedan varios en pie al final, empate entre los supervivientes
P.GOLPES_CALENTAR = 24        -- 3 frases sin silencios ni dobles al empezar
P.VIDAS = 3                   -- tropiezos que aguantas: al tercero, fuera
P.FRASE = 8                   -- golpes por frase (lo que enseña la barra del HUD)
P.GRAVEDAD = 196.2            -- workspace.Gravity por defecto

-- Ventanas del juez (formato RitmoCore.VENTANAS). La cuerda perdona más que un tambor; se estrechan con el tempo.
function P.ventanas(bpm: number, doble: boolean?)
	local beat = 60 / bpm
	if doble then   -- el salto tiene que cubrir los dos pases (±0.15 del tiempo): ventanas más estrechas
		return {
			{ tipo = "perfecto", ventana = 0.06, puntos = 3 },
			{ tipo = "bien", ventana = 0.10, puntos = 2 },
			{ tipo = "justo", ventana = math.max(0.14, 0.2 * beat), puntos = 1 },
		}
	end
	-- (Mixing Line) más margen que en el paquete (antes ±70/120/130-200 ms)
	return {   -- justo ≈ el margen físico: la cuerda pasa por debajo mientras estás en el aire (±0.3 del tiempo)
		{ tipo = "perfecto", ventana = 0.08, puntos = 3 },
		{ tipo = "bien", ventana = 0.14, puntos = 2 },
		{ tipo = "justo", ventana = math.clamp(0.35 * beat, 0.16, 0.26), puntos = 1 },
	}
end
P.VENTANA_SILENCIO = 0.30     -- fracción del tiempo alrededor del golpe en silencio en la que saltar enreda

-- Tiempo en el aire que pedimos al salto (fracción del tiempo) y JumpHeight equivalente (Humanoid.UseJumpPower = false).
-- Con 0.6 del tiempo, un salto cubre los 2 pases del doble (separados 0.3) con 0.15 de margen a cada lado,
-- y entre dos saltos seguidos quedan >= 0.25 del tiempo en el suelo (también justo antes de un doble).
P.AIRE = 0.6
P.DOBLE_SEP = 0.3             -- en un doble, el 1er pase cae 0.3 del tramo antes del golpe (la 2ª vuelta es un latigazo rápido)
function P.aire(bpm: number): number return P.AIRE * 60 / bpm end
function P.alturaSalto(bpm: number, gravedad: number?): number
	local a = P.aire(bpm)
	return (gravedad or P.GRAVEDAD) * a * a / 8      -- h = g·T²/8
end

-------------------------------------------------------------------------------- RNG determinista (Park–Miller)
local function rng(semilla: number)
	local s = math.floor(math.abs(semilla)) % 2147483646 + 1
	local self = {}
	function self.n(): number
		s = (s * 48271) % 2147483647
		return s / 2147483647
	end
	function self.entero(a: number, b: number): number return a + math.floor(self.n() * (b - a + 1)) end
	return self
end
P.rng = rng

-------------------------------------------------------------------------------- plan
local DOS_PI = 2 * math.pi

-- tipos de una frase de 8 según el nivel (nº de frase desde 0) y el golpe absoluto
local function frase(r, nFrase: number, gAbs: number): { string }
	local t = table.create(P.FRASE, "salto") :: { string }
	if gAbs < P.GOLPES_CALENTAR then return t end
	-- silencios: 1 por frase desde la 3ª; desde la 6ª, 35% de que haya 2 (nunca seguidos, nunca el 1er golpe)
	-- (Mixing Line) silencios desde la 5ª frase (la 5ª y la 6ª, a veces sin), 2 desde la 10ª
	local nSil = if nFrase < 4 then 0 else 1
	if nFrase >= 9 and r.n() < 0.35 then nSil = 2 end
	if (nFrase == 4 or nFrase == 5) and r.n() < 0.35 then nSil = 0 end
	local usados = {}
	for _ = 1, nSil do
		for _ = 1, 8 do
			local i = r.entero(3, P.FRASE)
			if t[i] == "salto" and t[i - 1] ~= "silencio" and t[i + 1] ~= "silencio" then t[i] = "silencio"; usados[i] = true; break end
		end
	end
	-- dobles desde la 5ª frase (40%); desde la 9ª pueden venir 2 seguidos
	-- (Mixing Line) dobles desde la 8ª frase (35 %), 2 seguidos desde la 13ª
	if nFrase >= 7 and r.n() < 0.35 then
		local nDob = if nFrase >= 12 and r.n() < 0.5 then 2 else 1
		for _ = 1, 8 do
			local i = r.entero(2, P.FRASE - nDob + 1)
			local ok = true
			for j = i - 1, i + nDob do if t[j] == "silencio" then ok = false end end
			if ok then for j = i, i + nDob - 1 do t[j] = "doble" end break end
		end
	end
	return t
end

export type Golpe = { i: number, t: number, tipo: string, bpm: number, beat: number, frase: number, enFrase: number,
	ang: number, angAntes: number, saltoN: number, tempoSube: boolean }
export type Pase = { t: number, golpe: number }

function P.generar(semilla: number, duracion: number?)
	local r = rng(semilla)
	local durMax = duracion or P.DURACION_MAX
	local golpes: { Golpe } = {}
	local pases: { Pase } = {}
	local bpm = P.BPM_INICIO
	local t, ang = 0, 0                 -- golpe 1 en t = 0 con la cuerda abajo (ang = 0)
	local saltos = 0
	local nFrase = 0
	local i = 0
	local tAnterior = -60 / bpm
	while t <= durMax do
		local tipos = frase(r, nFrase, i)
		for k = 1, P.FRASE do
			i += 1
			local tipo = tipos[k]
			local beat = 60 / bpm
			local angAntes = if i == 1 then -DOS_PI else golpes[i - 1].ang
			local arribaAntes = (math.floor(angAntes / math.pi + 0.5) % 2) == 1
			local delta
			if tipo == "salto" then delta = if arribaAntes then math.pi else DOS_PI
			elseif tipo == "silencio" then delta = if arribaAntes then 0 else math.pi
			else delta = if arribaAntes then 3 * math.pi else 2 * DOS_PI end
			ang = angAntes + delta
			if i == 1 then ang = 0 end
			local subir = false
			if tipo ~= "silencio" then
				saltos += 1
			end
			local g: Golpe = { i = i, t = t, tipo = tipo, bpm = bpm, beat = beat, frase = nFrase, enFrase = k, ang = ang, angAntes = angAntes,
				saltoN = saltos, tempoSube = false }
			table.insert(golpes, g)
			-- pases de la cuerda por el suelo dentro del tramo (tAnterior, t]
			if i == 1 then
				table.insert(pases, { t = t, golpe = i })
			elseif tipo == "doble" then
				table.insert(pases, { t = t - P.DOBLE_SEP * (t - tAnterior), golpe = i })
				table.insert(pases, { t = t, golpe = i })
			elseif tipo == "salto" then
				table.insert(pases, { t = t, golpe = i })
			end
			-- el tempo sube al completar cada bloque de SALTOS_POR_TEMPO saltos (se aplica desde el golpe siguiente)
			if tipo ~= "silencio" and saltos % P.SALTOS_POR_TEMPO == 0 and bpm < P.BPM_MAX then
				bpm = math.min(P.BPM_MAX, bpm + P.BPM_PASO)
				g.tempoSube = true
			end
			tAnterior = t
			t += 60 / bpm
			if t > durMax then break end
		end
		nFrase += 1
	end
	return { semilla = semilla, golpes = golpes, pases = pases, duracion = golpes[#golpes].t }
end

-- índice del primer golpe con t >= tt (búsqueda binaria)
function P.golpeEn(plan: any, tt: number): number
	local g = plan.golpes
	local lo, hi = 1, #g
	if tt > g[hi].t then return hi + 1 end
	while lo < hi do
		local m = (lo + hi) // 2
		if g[m].t < tt then lo = m + 1 else hi = m end
	end
	return lo
end

-- Ángulo de la cuerda en el instante t (s desde t0). Antes de t0 gira a BPM_INICIO (calentamiento durante la cuenta).
-- En los tramos que no son vuelta completa (subir a un silencio / bajar de él), la cuerda va a velocidad normal y se PARA arriba.
function P.angulo(plan: any, t: number): number
	local g = plan.golpes
	if t <= 0 then return DOS_PI * t / g[1].beat end
	local i = P.golpeEn(plan, t)
	if i > #g then return g[#g].ang end
	local b = g[i]
	local t0 = g[i - 1].t
	local T = b.t - t0
	local delta = b.ang - b.angAntes
	local u = (t - t0) / T
	if delta > DOS_PI + 1e-6 then                -- doble: el resto en (1 - SEP) del tramo y la última vuelta en SEP
		local s = 1 - P.DOBLE_SEP
		if u <= s then return b.angAntes + (delta - DOS_PI) * u / s end
		return b.ang - DOS_PI + DOS_PI * (u - s) / P.DOBLE_SEP
	end
	if delta >= DOS_PI - 1e-6 then return b.angAntes + delta * u end
	if delta <= 1e-6 then return b.angAntes end
	local mover = delta / DOS_PI                -- fracción del tramo que tarda a velocidad normal
	local subiendo = (math.floor(b.angAntes / math.pi + 0.5) % 2) == 0
	if subiendo then
		return b.angAntes + delta * math.min(1, u / mover)
	else
		return b.angAntes + delta * math.max(0, (u - (1 - mover)) / mover)
	end
end

-- Fase 0..1 del giro (para PC.girar): 0 = mano abajo
function P.fase(plan: any, t: number): number
	return (P.angulo(plan, t) / DOS_PI) % 1
end

-- Golpes de la frase visible en el HUD: devuelve { tipos = {8}, activa = 1..8, frase = n }
function P.fraseHUD(plan: any, t: number)
	local i = math.max(1, P.golpeEn(plan, t))
	local g = plan.golpes[math.min(i, #plan.golpes)]
	local ini = i - g.enFrase + 1
	local tipos = {}
	for k = 0, P.FRASE - 1 do
		local gg = plan.golpes[ini + k]
		tipos[k + 1] = if gg then gg.tipo else "salto"
	end
	return { tipos = tipos, activa = g.enFrase, frase = g.frase, golpe = g }
end

-------------------------------------------------------------------------------- juicio
-- Juez por defecto con la misma regla que RitmoCore.Juez:juzgar (si se pasa RC se usa RC.Juez de verdad).
local function juzgador(RC: any?)
	local cache = {}
	return function(te: number, objetivo: number, bpm: number, doble: boolean)
		local key = bpm * 10 + (if doble then 1 else 0)
		if RC then
			local j = cache[key]
			if not j then j = RC.Juez.nuevo(0, P.ventanas(bpm, doble)); cache[key] = j end
			return j:juzgar(te, objetivo)
		end
		local err = te - objetivo
		for _, v in P.ventanas(bpm, doble) do
			if math.abs(err) <= v.ventana then return { tipo = v.tipo, error = err, puntos = v.puntos } end
		end
		return { tipo = "fallo", error = err, puntos = 0 }
	end
end

-- Objetivo de un golpe: instante en que el jugador debe estar en lo más alto (te = despegue + aire/2).
-- salto: el pase; doble: el punto medio de sus dos pases; silencio: el golpe (prohibido).
function P.objetivo(plan: any, g: Golpe): number
	if g.tipo ~= "doble" then return g.t end
	local a, b = nil, nil
	for _, p in plan.pases do
		if p.golpe == g.i then if not a then a = p.t else b = p.t end end
	end
	return if a and b then (a + b) / 2 else g.t
end

--[[
	saltos: lista ORDENADA de despegues (s desde t0, ya restado settings.offset). hasta: evalúa golpes cuyo plazo terminó antes de 'hasta'.
	Devuelve { saltos = nº válidos, perfectos, bien, justos, silencios = superados, racha, rachaMax, eliminado = nil | { t, golpe, causa },
	           juicios = { [i] = res } } . causa: "enredo" (no saltó / salto a destiempo) | "silencio" (saltó en un silencio).
]]
function P.evaluar(plan: any, saltos: { number }, hasta: number, RC: any?)
	local juzgar = juzgador(RC)
	local usado = {}
	local est = { saltos = 0, perfectos = 0, bien = 0, justos = 0, silencios = 0, racha = 0, rachaMax = 0, eliminado = nil :: any, juicios = {},
		tropiezos = 0, vidas = P.VIDAS }
	-- (Mixing Line) un fallo quita una vida; con la última, fuera
	local function tropezar(g: any, causa: string): boolean
		est.tropiezos += 1
		est.vidas = math.max(0, P.VIDAS - est.tropiezos)
		est.racha = 0
		est.juicios[g.i] = { tipo = "fallo", error = 0, puntos = 0 }
		est.ultimoTropiezo = { t = g.t, golpe = g.i, causa = causa }
		if est.tropiezos >= P.VIDAS then
			est.eliminado = { t = g.t, golpe = g.i, causa = causa }
			return true
		end
		return false
	end
	local j0 = 1
	for _, g in plan.golpes do
		local doble = g.tipo == "doble"
		local obj = P.objetivo(plan, g)
		local medio = P.aire(g.bpm) / 2
		local margen = if g.tipo == "silencio" then P.VENTANA_SILENCIO * g.beat else P.ventanas(g.bpm, doble)[3].ventana
		if obj + margen > hasta then break end
		-- saltos candidatos en la ventana
		local elegido, mejor = nil, math.huge
		for k = j0, #saltos do
			local te = saltos[k] + medio
			if te > obj + margen then break end
			if not usado[k] and te >= obj - margen then
				local d = math.abs(te - obj)
				if d < mejor then mejor, elegido = d, k end
			end
		end
		-- descarta para siempre los saltos ya muy atrás
		while j0 <= #saltos and saltos[j0] + medio < obj - margen do j0 += 1 end
		if g.tipo == "silencio" then
			if elegido then
				usado[elegido] = true
				if tropezar(g, "silencio") then break end
			else
				est.silencios += 1
			end
		else
			local res = nil
			if elegido then
				usado[elegido] = true
				res = juzgar(saltos[elegido] + medio, obj, g.bpm, doble)
			end
			if not res or res.tipo == "fallo" then
				if tropezar(g, "enredo") then break end
			else
				est.juicios[g.i] = res
				est.saltos += 1
				est.racha += 1
				est.rachaMax = math.max(est.rachaMax, est.racha)
				if res.tipo == "perfecto" then est.perfectos += 1 elseif res.tipo == "bien" then est.bien += 1 else est.justos += 1; est.racha = 0 end
			end
		end
	end
	return est
end

-------------------------------------------------------------------------------- puntos y rango
P.BONO_GANADOR = 6
P.SCORE_MAX = 24              -- = Minigames.GAMES.tiles.cap (el servidor recorta igualmente)
function P.score(saltos: number, ganador: boolean): number
	return math.min(P.SCORE_MAX, math.floor(saltos / 2) + (if ganador then P.BONO_GANADOR else 0))
end

-- S = último en pie (o récord jugando solo) · A = top 25% o 48+ saltos · B = 16+ saltos · C = el resto
function P.rango(saltos: number, puesto: number, jugadores: number, record: boolean?): string
	if puesto == 1 and (jugadores > 1 or record) then return "S" end
	if puesto <= math.max(1, math.ceil(jugadores * 0.25)) and jugadores > 1 or saltos >= 48 then return "A" end
	if saltos >= 16 then return "B" end
	return "C"
end

return P
