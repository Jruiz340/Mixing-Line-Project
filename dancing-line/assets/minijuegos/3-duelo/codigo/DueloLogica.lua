--!strict
--[[
	DueloLogica (ModuleScript, COMPARTIDO cliente/servidor, PURO: sin Instances ni servicios)
	«Duelo de Líneas» · Mixing Line · sustituye al Laberinto (id de recompensa "maze").

	Rejilla de 24x24 casillas (2,5 studs). Hasta 4 líneas salen de las esquinas y avanzan UNA casilla por tiempo.
	Tocar = girar (izquierda / derecha). El giro NO es instantáneo: se encola para el SIGUIENTE tiempo
	(cuantizado al compás) -> justo con lag: lo que importa es CUÁNDO tocaste, no cuándo llegó el paquete.
	Toque a menos de VENTANA_DORADA (0,10 s) del tiempo = GIRO DORADO: ese tramo brilla y suma puntos.
	Chocar con el borde o con cualquier rastro (también el propio) elimina. Dos cabezas en la misma casilla: las dos fuera.
	La última línea en pie gana la ronda. Partida al mejor de 3.

	Uso (servidor y cliente simulan igual: misma semilla + mismos giros = mismo resultado):
	  local L = require(path.DueloLogica)
	  local partida = L.Partida.nuevo({ {id = 1, nombre = "Ana"}, {id = -1, nombre = "Bot", bot = true, nivel = "normal"} }, semilla)
	  local ronda = partida:nuevaRonda(t0)            -- t0 = instante (GetServerTimeNow) del tiempo 0
	  local b, dorado = ronda:golpeObjetivo(tToque)    -- a qué tiempo va un toque y si es dorado
	  ronda:girar(slot, giro, tToque)                 -- giro = -1 (izquierda) | 1 (derecha) -> encola
	  local paso = ronda:avanzar()                     -- resuelve el siguiente tiempo -> {golpe, movs, eliminados, notas, fin}
]]
local L = {}

L.N = 24
L.CELDA = 2.5
L.DIRS = { [0] = { 1, 0 }, [1] = { 0, 1 }, [2] = { -1, 0 }, [3] = { 0, -1 } }   -- 0 = +X, 1 = +Z, 2 = -X, 3 = -Z
L.INICIOS = {                                    -- por hueco (slot) 1..4, sentido horario desde la esquina -X,-Z
	{ i = 3, j = 3, dir = 0 }, { i = 20, j = 3, dir = 1 }, { i = 20, j = 20, dir = 2 }, { i = 3, j = 20, dir = 3 },
}
L.HUECOS = { [1] = { 1 }, [2] = { 1, 3 }, [3] = { 1, 2, 3 }, [4] = { 1, 2, 3, 4 } }   -- huecos usados según nº de jugadores
L.COLORES = { "B04A3C", "4F7CA6", "6E9447", "8A5A9C" }      -- granate, azul pizarra, verde oliva, ciruela
L.NOMBRE_COLOR = { "granate", "azul", "verde", "ciruela" }
L.FORMAS = { "rombo", "circulo", "triangulo", "cuadrado" }   -- emblema por hueco (accesibilidad: no sólo color)
L.COLOR_DORADO = "FFE2A0"

L.BPM_INICIO = 100
L.BPM_PASO = 6           -- +6 bpm …
L.BPM_CADA = 32          -- … cada 32 tiempos
L.BPM_MAX = 136
L.VENTANA_DORADA = 0.10  -- s a cada lado del tiempo
L.MAX_COLA = 2           -- giros pendientes por línea
L.GRACIA = 0.30          -- el servidor resuelve el tiempo b en T(b) + GRACIA (margen de red para toques a tiempo)
L.ANTICIPO_MAX = 0.05    -- un toque no puede venir «del futuro» más de esto (desfase de reloj tolerado)
L.RETRASO_MAX = 0.50     -- un toque con más retraso que esto se trata como hecho al llegar
L.RONDA_MAX_S = 90
L.RONDAS_PARA_GANAR = 2  -- al mejor de 3
L.RONDAS_MAX = 3
L.NOTAS_EN_PISTA = 3
L.PUNTOS = { dorado = 3, nota = 2, ronda = 5, superviviente = 1 }   -- superviviente: +1 por cada rival que cae mientras sigues vivo
L.SCORE_MAX = 25         -- tope por partida (igual que el Laberinto: fixed 25)
L.SOSPECHA_PRECISION = 0.012  -- toques con |error| < esto …
L.SOSPECHA_RACHA = 6           -- … tantas veces seguidas -> deja de dar dorados (precisión no humana)

-------------------------------------------------------------------------------- utilidades
function L.idx(i: number, j: number): number return j * L.N + i end
function L.ij(idx: number): (number, number) return idx % L.N, idx // L.N end
function L.dentro(i: number, j: number): boolean return i >= 0 and j >= 0 and i < L.N and j < L.N end
function L.girarDir(dir: number, giro: number): number return (dir + giro) % 4 end

-- Park–Miller (determinista en cliente y servidor)
local Rng = {}
Rng.__index = Rng
L.Rng = Rng
function Rng.nuevo(semilla: number)
	local s = math.floor(math.abs(semilla)) % 2147483646 + 1
	return setmetatable({ s = s }, Rng)
end
function Rng:sig(): number self.s = (self.s * 16807) % 2147483647; return self.s end
function Rng:real(): number return (self:sig() - 1) / 2147483646 end
function Rng:entero(a: number, b: number): number return a + (self:sig() % (b - a + 1)) end

-------------------------------------------------------------------------------- tempo (horario fijo de tiempos)
function L.bpmDe(golpe: number): number
	return math.min(L.BPM_MAX, L.BPM_INICIO + L.BPM_PASO * (golpe // L.BPM_CADA))
end
-- segundos desde el tiempo 0 hasta el tiempo 'golpe' (entero >= 0)
function L.segundosHasta(golpe: number): number
	local s, b = 0, 0
	while b < golpe do
		local bloque = math.min(golpe - b, L.BPM_CADA - (b % L.BPM_CADA))
		s += bloque * 60 / L.bpmDe(b)
		b += bloque
	end
	return s
end
-- tiempo (fraccional) en el instante s desde el tiempo 0
function L.golpeEn(s: number): number
	if s <= 0 then return s * L.BPM_INICIO / 60 end
	local b, acum = 0, 0
	while true do
		local dur = L.BPM_CADA * 60 / L.bpmDe(b)
		if acum + dur > s or L.bpmDe(b) >= L.BPM_MAX then
			return b + (s - acum) * L.bpmDe(b) / 60
		end
		acum += dur; b += L.BPM_CADA
	end
end

-------------------------------------------------------------------------------- Ronda
local Ronda = {}
Ronda.__index = Ronda
L.Ronda = Ronda

-- jugadores: lista {id, nombre, bot?, nivel?, slot}
function Ronda.nuevo(jugadores: { any }, semilla: number, t0: number?)
	local self = setmetatable({}, Ronda)
	self.t0 = t0 or 0
	self.golpe = 0
	self.ocup = {} :: { [number]: number }     -- idx -> slot
	self.lineas = {} :: { [number]: any }
	self.orden = {} :: { number }
	self.notas = {} :: { [number]: boolean }
	self.rng = Rng.nuevo(semilla)
	self.fin = false
	self.ganador = nil :: number?
	self.causaFin = nil :: string?
	self.caidos = {} :: { number }               -- slots en orden de eliminación
	for _, j in jugadores do
		local ini = L.INICIOS[j.slot]
		local k = L.idx(ini.i, ini.j)
		self.lineas[j.slot] = {
			slot = j.slot, id = j.id, nombre = j.nombre, bot = j.bot == true, nivel = j.nivel,
			i = ini.i, j = ini.j, dir = ini.dir, vivo = true,
			celdas = { k }, dorados = {} :: { [number]: boolean },   -- dorados[n] = el tramo que entra en celdas[n] es dorado
			cola = {} :: { [number]: any },                           -- golpe -> {giro, dorado}
			puntos = 0, girosDorados = 0, notas = 0, giros = 0, muerte = nil :: number?, causa = nil :: string?,
			rachaSospecha = 0,
		}
		self.ocup[k] = j.slot
		table.insert(self.orden, j.slot)
	end
	table.sort(self.orden)
	self.inicial = #self.orden
	for _ = 1, L.NOTAS_EN_PISTA do self:_ponerNota() end
	return self
end

function Ronda:tiempoDe(golpe: number): number return self.t0 + L.segundosHasta(golpe) end
function Ronda:golpeAhora(t: number): number return L.golpeEn(t - self.t0) end
function Ronda:vivos(): { number }
	local v = {}
	for _, s in self.orden do if self.lineas[s].vivo then table.insert(v, s) end end
	return v
end

-- casilla libre lejos de las cabezas (>= 4) y del borde (>= 2); determinista
function Ronda:_ponerNota(): number?
	for _ = 1, 60 do
		local i, j = self.rng:entero(2, L.N - 3), self.rng:entero(2, L.N - 3)
		local k = L.idx(i, j)
		if not self.ocup[k] and not self.notas[k] then
			local lejos = true
			for _, s in self.orden do
				local ln = self.lineas[s]
				if ln.vivo and math.abs(ln.i - i) + math.abs(ln.j - j) < 4 then lejos = false; break end
			end
			if lejos then self.notas[k] = true; return k end
		end
	end
	return nil
end

-- A qué tiempo va un toque hecho en el instante t (reloj del servidor, ya sin offset de audio) y si es dorado.
-- Primer tiempo b >= golpe+1 con T(b) >= t - VENTANA. Dorado si |t - T(b)| <= VENTANA.
function Ronda:golpeObjetivo(t: number): (number, boolean)
	local g = self:golpeAhora(t - L.VENTANA_DORADA)   -- tiempo fraccional en t - VENTANA
	local b = math.max(self.golpe + 1, math.ceil(g - 1e-9))
	local dorado = math.abs(t - self:tiempoDe(b)) <= L.VENTANA_DORADA
	return b, dorado
end

-- Encola un giro. giro = -1 izquierda | 1 derecha. t = instante del toque. Devuelve (golpe asignado, dorado) o nil.
-- Un giro por tiempo: si el tiempo ya tiene giro, va al siguiente libre (sin dorado). Máximo MAX_COLA pendientes.
function Ronda:girar(slot: number, giro: number, t: number, sinDorado: boolean?): (number?, boolean?)
	local ln = self.lineas[slot]
	if not ln or not ln.vivo or self.fin or (giro ~= 1 and giro ~= -1) then return nil, nil end
	local pend = 0
	for b in ln.cola do if b > self.golpe then pend += 1 end end
	if pend >= L.MAX_COLA then return nil, nil end
	local b, dorado = self:golpeObjetivo(t)
	local err = math.abs(t - self:tiempoDe(b))
	if dorado then
		if err < L.SOSPECHA_PRECISION then ln.rachaSospecha += 1 else ln.rachaSospecha = 0 end
		if ln.rachaSospecha >= L.SOSPECHA_RACHA then dorado = false end
	end
	while ln.cola[b] do b += 1; dorado = false end
	if sinDorado then dorado = false end
	ln.cola[b] = { giro = giro, dorado = dorado }
	return b, dorado
end

-- Giro ya asignado a un tiempo concreto (lo usa el CLIENTE al recibir los pasos del servidor, y los bots)
function Ronda:fijarGiro(slot: number, golpe: number, giro: number, dorado: boolean)
	local ln = self.lineas[slot]
	if ln and golpe > self.golpe then ln.cola[golpe] = { giro = giro, dorado = dorado } end
end

function Ronda:pendientes(slot: number): { any }
	local out = {}
	local ln = self.lineas[slot]
	if not ln then return out end
	for b, g in ln.cola do if b > self.golpe then table.insert(out, { golpe = b, giro = g.giro, dorado = g.dorado }) end end
	table.sort(out, function(a, c) return a.golpe < c.golpe end)
	return out
end

-- Resuelve el siguiente tiempo. Devuelve el paso: {golpe, movs = {[slot] = {i, j, dir, giro, dorado, nota}}, eliminados = {slot},
-- causas = {[slot] = "muro"|"linea"|"frontal"}, notasNuevas = {idx}, notasCogidas = {idx}, fin, ganador}
function Ronda:avanzar(): any
	if self.fin then return nil end
	local b = self.golpe + 1
	local paso = { golpe = b, movs = {}, eliminados = {}, causas = {}, notasNuevas = {}, notasCogidas = {} }
	local destino: { [number]: { number } } = {}   -- idx -> slots que entran
	for _, s in self.orden do
		local ln = self.lineas[s]
		if not ln.vivo then continue end
		local g = ln.cola[b]
		local giro, dorado = 0, false
		if g then giro, dorado = g.giro, g.dorado; ln.dir = L.girarDir(ln.dir, giro); ln.giros += 1 end
		ln.cola[b] = nil
		local d = L.DIRS[ln.dir]
		local ni, nj = ln.i + d[1], ln.j + d[2]
		paso.movs[s] = { i = ni, j = nj, dir = ln.dir, giro = giro, dorado = dorado }
		if not L.dentro(ni, nj) then
			paso.causas[s] = "muro"
		elseif self.ocup[L.idx(ni, nj)] then
			paso.causas[s] = "linea"
		else
			local k = L.idx(ni, nj)
			destino[k] = destino[k] or {}
			table.insert(destino[k], s)
		end
	end
	for _, lista in destino do
		if #lista > 1 then for _, s in lista do paso.causas[s] = "frontal" end end
	end
	-- aplicar: los que sobreviven ocupan su casilla; los eliminados dejan el rastro como estaba
	for _, s in self.orden do
		local m = paso.movs[s]
		if not m then continue end
		local ln = self.lineas[s]
		if paso.causas[s] then
			ln.vivo = false; ln.muerte = b; ln.causa = paso.causas[s]
			table.insert(paso.eliminados, s)
			table.insert(self.caidos, s)
		else
			ln.i, ln.j = m.i, m.j
			local k = L.idx(m.i, m.j)
			self.ocup[k] = s
			table.insert(ln.celdas, k)
			if m.dorado then
				ln.dorados[#ln.celdas] = true; ln.girosDorados += 1; ln.puntos += L.PUNTOS.dorado
			end
			if self.notas[k] then
				self.notas[k] = nil; ln.notas += 1; ln.puntos += L.PUNTOS.nota; m.nota = true
				table.insert(paso.notasCogidas, k)
			end
		end
	end
	-- +1 a cada superviviente por cada rival caído en este tiempo
	if #paso.eliminados > 0 then
		for _, s in self.orden do
			local ln = self.lineas[s]
			if ln.vivo then ln.puntos += L.PUNTOS.superviviente * #paso.eliminados end
		end
	end
	for _ = 1, #paso.notasCogidas do
		local k = self:_ponerNota()
		if k then table.insert(paso.notasNuevas, k) end
	end
	self.golpe = b
	-- fin de ronda
	local vivos = self:vivos()
	if self.inicial >= 2 and #vivos <= 1 then
		if #vivos == 1 then self:_terminar(vivos[1], "superviviente")
		else self:_terminar(self:_desempate(if #paso.eliminados > 0 then paso.eliminados else self.orden), "empate") end
	elseif self.inicial == 1 and #vivos == 0 then   -- práctica en solitario
		self:_terminar(nil, "solo")
	elseif L.segundosHasta(b) >= L.RONDA_MAX_S and #vivos > 0 then
		self:_terminar(self:_desempate(vivos), "tiempo")
	end
	paso.fin = self.fin
	paso.ganador = self.ganador
	paso.causaFin = self.causaFin
	return paso
end

-- Retira una línea (abandono / se aleja de la zona): queda su rastro; el fin de ronda se decide en el siguiente avanzar()
function Ronda:retirar(slot: number): boolean
	local ln = self.lineas[slot]
	if not ln or not ln.vivo or self.fin then return false end
	ln.vivo = false; ln.muerte = self.golpe; ln.causa = "abandono"
	table.insert(self.caidos, slot)
	return true
end

-- desempate entre slots: más puntos de ronda, luego rastro más largo, luego hueco menor (determinista)
function Ronda:_desempate(lista: { number }): number?
	local mejor: number? = nil
	for _, s in lista do
		local a = self.lineas[s]
		if not mejor then mejor = s
		else
			local m = self.lineas[mejor]
			if a.puntos > m.puntos or (a.puntos == m.puntos and #a.celdas > #m.celdas) then mejor = s end
		end
	end
	return mejor
end

function Ronda:_terminar(ganador: number?, causa: string)
	self.fin = true
	self.ganador = ganador
	self.causaFin = causa
	if ganador then self.lineas[ganador].puntos += L.PUNTOS.ronda end
end

-- instantánea serializable (para quien entra a mitad de ronda / correcciones del cliente)
function Ronda:instantanea(): any
	local lineas = {}
	for _, s in self.orden do
		local ln = self.lineas[s]
		local dor = {}
		for n in ln.dorados do table.insert(dor, n) end
		table.insert(lineas, { slot = s, id = ln.id, nombre = ln.nombre, bot = ln.bot, i = ln.i, j = ln.j, dir = ln.dir, vivo = ln.vivo,
			celdas = table.clone(ln.celdas), dorados = dor, puntos = ln.puntos, girosDorados = ln.girosDorados })
	end
	local notas = {}
	for k in self.notas do table.insert(notas, k) end
	return { golpe = self.golpe, t0 = self.t0, inicial = self.inicial, lineas = lineas, notas = notas, fin = self.fin, ganador = self.ganador, rng = self.rng.s }
end

-- reconstruye una Ronda desde una instantánea (cliente)
function Ronda.desde(inst: any): any
	local self = setmetatable({}, Ronda)
	self.t0, self.golpe, self.fin, self.ganador = inst.t0, inst.golpe, inst.fin, inst.ganador
	self.ocup, self.lineas, self.orden, self.notas, self.caidos = {}, {}, {}, {}, {}
	self.inicial = inst.inicial or #inst.lineas
	self.rng = Rng.nuevo(1); self.rng.s = inst.rng
	for _, l in inst.lineas do
		local dor = {}
		for _, n in l.dorados do dor[n] = true end
		self.lineas[l.slot] = { slot = l.slot, id = l.id, nombre = l.nombre, bot = l.bot, i = l.i, j = l.j, dir = l.dir, vivo = l.vivo,
			celdas = table.clone(l.celdas), dorados = dor, cola = {}, puntos = l.puntos, girosDorados = l.girosDorados, notas = 0, giros = 0,
			rachaSospecha = 0 }
		for _, k in l.celdas do self.ocup[k] = l.slot end
		table.insert(self.orden, l.slot)
	end
	table.sort(self.orden)
	for _, k in inst.notas do self.notas[k] = true end
	return self
end

-------------------------------------------------------------------------------- Partida (al mejor de 3)
local Partida = {}
Partida.__index = Partida
L.Partida = Partida

-- jugadores: lista {id, nombre, bot?, nivel?} (1..4). Asigna huecos según L.HUECOS.
function Partida.nuevo(jugadores: { any }, semilla: number)
	local self = setmetatable({}, Partida)
	local huecos = L.HUECOS[math.clamp(#jugadores, 1, 4)]
	self.jugadores = {}
	for n, j in jugadores do
		if n > 4 then break end
		table.insert(self.jugadores, { id = j.id, nombre = j.nombre, bot = j.bot == true, nivel = j.nivel, slot = huecos[n],
			rondas = 0, puntos = 0, girosDorados = 0, notas = 0 })
	end
	self.semilla = semilla
	self.numRonda = 0
	self.ronda = nil :: any
	self.historial = {} :: { any }
	self.fin = false
	return self
end

function Partida:jugadorDeSlot(slot: number): any
	for _, j in self.jugadores do if j.slot == slot then return j end end
	return nil
end

function L.semillaRonda(semilla: number, numRonda: number): number return (semilla * 7 + numRonda * 7919) % 2147483646 end

function Partida:nuevaRonda(t0: number): any
	self.numRonda += 1
	self.semillaRonda = L.semillaRonda(self.semilla, self.numRonda)
	self.ronda = Ronda.nuevo(self.jugadores, self.semillaRonda, t0)
	return self.ronda
end

-- llamar cuando ronda.fin: suma rondas/puntos y decide si la partida acaba. Devuelve true si terminó.
function Partida:cerrarRonda(): boolean
	local r = self.ronda
	if not r or not r.fin then return false end
	for _, j in self.jugadores do
		local ln = r.lineas[j.slot]
		j.puntos += ln.puntos; j.girosDorados += ln.girosDorados; j.notas += ln.notas
	end
	if r.ganador then
		local g = self:jugadorDeSlot(r.ganador)
		g.rondas += 1
	end
	table.insert(self.historial, { ronda = self.numRonda, ganador = r.ganador, causa = r.causaFin, golpes = r.golpe })
	local maxR = 0
	for _, j in self.jugadores do maxR = math.max(maxR, j.rondas) end
	self.fin = maxR >= L.RONDAS_PARA_GANAR or self.numRonda >= L.RONDAS_MAX or #self.jugadores < 2
	return self.fin
end

-- clasificación final: más rondas, luego más puntos, luego más giros dorados
function Partida:clasificacion(): { any }
	local lista = table.clone(self.jugadores)
	table.sort(lista, function(a, b)
		if a.rondas ~= b.rondas then return a.rondas > b.rondas end
		if a.puntos ~= b.puntos then return a.puntos > b.puntos end
		if a.girosDorados ~= b.girosDorados then return a.girosDorados > b.girosDorados end
		return a.slot < b.slot
	end)
	for n, j in lista do j.puesto = n end
	return lista
end

-- puntuación de recompensa ("notas") de un jugador humano al terminar la partida (tope SCORE_MAX)
function L.scoreRecompensa(puntos: number, ganador: boolean): number
	return math.min(L.SCORE_MAX, 2 + puntos // 6 + (if ganador then 7 else 0))
end

-- rango de sello por puntos de partida (S/A/B/C)
L.RANGOS = { { "S", 40 }, { "A", 26 }, { "B", 14 }, { "C", 0 } }
function L.rango(puntos: number): string
	for _, r in L.RANGOS do if puntos >= r[2] then return r[1] end end
	return "C"
end

return L
