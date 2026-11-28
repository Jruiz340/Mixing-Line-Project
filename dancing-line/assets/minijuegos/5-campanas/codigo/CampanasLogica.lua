--!strict
--[[
	CampanasLogica (ModuleScript, COMPARTIDO) · La Campanería — reglas puras (sin Instances), igual en cliente y servidor.
	Va en ReplicatedStorage.Minijuegos.Campanas. La usan CampanasServidor (cola, autómatas, validación y pago) y CampanasJuego (juzga al instante y pinta).

	  local L = require(ReplicatedStorage.Minijuegos.Campanas.CampanasLogica)
	  local id = L.cancionDelDia(workspace:GetServerTimeNow())    -- 1..3, rota cada día (UTC)
	  local P = L.partitura(id)          -- {notas = { {i, g, campana, dur, sostenida, frase} }, porCampana = {[1..6] = {...}}, golpes, bpm, beat, duracion}
	  local c = L.Campanero.nuevo(id, 3) -- el jugador de la campana 3 (Mi)
	  local r = c:tanir(tSeg)            -- pulsa TAÑE (tSeg = s desde el golpe 0) -> {tipo, puntos, error, nota, sostenida}
	  c:soltar(tSeg)                     -- suelta (notas largas) -> {tipo = "sostenida"|"soltada", puntos}
	  c:caducar(tSeg, gracia)            -- notas que pasaron sin tañer -> fallo
	  local coro = L.Coro.nuevo(id)      -- armonía del grupo: frase perfecta si NADIE falla una nota de la frase
	  coro:anotar(i, tipo)               -- -> "perfecta" | "rota" | nil cuando la frase se completa
	  L.bot(semilla, i)                  -- resultado DETERMINISTA del autómata de latón para la nota i (todos los clientes lo reproducen)

	Mecánica: cooperativo. Cada jugador ES una campana (pisa su círculo). Las notas de SU campana bajan por su carril de luces y se
	tañen al llegar a la línea (Espacio / clic / botón TAÑE / ButtonA). Notas largas (sostenida = true): mantener hasta el final.
	Las campanas sin jugador las toca un autómata de latón (≈ 92 % de acierto, con algún «clanc» gracioso).
	Puntos por nota: perfecto 3, bien 2, justo 1, fallo 0; +1 si una nota larga se sostiene hasta el final.
	Armonía: % de frases (8 tiempos) en las que nadie falló. Cada frase perfecta hace repicar la campana mayor.
	Recompensa IGUAL para todos los que tocaron: precisión de los humanos x20 + armonía x10, tope 30 (Minigames.GAMES.campanas).
	Quien no toca (menos del 25 % de sus puntos) cobra como mucho la participación (5).
]]
local L = {}

L.N_CAMPANAS = 6
L.CAMPANAS = {
	{ id = 1, nota = "Do", midi = 60, color = "#B5533F", forma = "circulo", sonido = "campana_1_do" },
	{ id = 2, nota = "Re", midi = 62, color = "#D9893A", forma = "triangulo", sonido = "campana_2_re" },
	{ id = 3, nota = "Mi", midi = 64, color = "#D8B040", forma = "cuadrado", sonido = "campana_3_mi" },
	{ id = 4, nota = "Sol", midi = 67, color = "#7FA06A", forma = "rombo", sonido = "campana_4_sol" },
	{ id = 5, nota = "La", midi = 69, color = "#5F8FB0", forma = "hexagono", sonido = "campana_5_la" },
	{ id = 6, nota = "Do agudo", midi = 72, color = "#8C6BA8", forma = "estrella", sonido = "campana_6_do2" },
}

-- ventanas (s, a cada lado) — las mismas que RitmoCore para un toque
L.VENTANAS = {
	{ tipo = "perfecto", ventana = 0.050, puntos = 3 },
	{ tipo = "bien", ventana = 0.100, puntos = 2 },
	{ tipo = "justo", ventana = 0.150, puntos = 1 },
}
L.MAX_VENTANA = 0.150
L.VENTANA_AMPLIA = 1.5            -- accesibilidad
L.VENTANA_SOLTAR = 0.15           -- soltar hasta 0,15 s antes del final de una nota larga cuenta como sostenida
L.PUNTOS_SOSTENIDA = 1
L.GRACIA = 0.30                   -- servidor: espera extra antes de dar por perdida una nota (lag)
L.SOSTENIDA_MIN = 1.0             -- golpes: una nota de >= 1 tiempo es «larga»
L.GOLPES_FRASE = 8

L.RANGOS = { { "Repique", 0.80 }, { "Aplausos", 0.50 }, { "Silencio", 0 } }
L.SCORE_MAX = 30                  -- = cap de Minigames.GAMES.campanas
L.SCORE_PARTICIPACION = 5
L.MIN_PARTICIPACION = 0.25

-- autómata de latón: probabilidades acumuladas (fallo, justo, bien; el resto perfecto)
L.BOT = { fallo = 0.08, justo = 0.15, bien = 0.40 }

--------------------------------------------------------------------------------------------------- canciones
-- Frases de 8 tiempos en medios tiempos (16 caracteres). Dos líneas por frase (melodía y acompañamiento) que pueden sonar a la vez:
-- "1".."6" = campana, "=" = la nota anterior de esa línea se mantiene medio tiempo más, "." = nada.
L.CANCIONES = {
	{
		id = 1, clave = "repique_boda", nombre = "Repique de Boda", bpm = 100, intro = 8, final = 8, musica = "musica_repique_boda",
		frases = {
			{ "1...3...5...6===", "" },
			{ "6...5...3...1===", "" },
			{ "3.3.5...6.5.3...", "1.......1......." },
			{ "2...3...2...1===", "4.......4......." },
			{ "5.6.5.3.2...3...", "1...........1..." },
			{ "3...5...6...5===", "4.......2......." },
			{ "6.5.6.5.3...2...", "1.......4......." },
			{ "1.2.3.5.6...5...", "4...........1..." },
			{ "5...6...5...3...", "1.2.4.2.1.2.4.2." },
			{ "6===....1=======", "3===....4=======" },
		},
	},
	{
		id = 2, clave = "campanas_alba", nombre = "Campanas del Alba", bpm = 84, intro = 8, final = 8, musica = "musica_campanas_alba",
		frases = {
			{ "1===3===5=======", "" },
			{ "6===5===3=======", "" },
			{ "2===3===1=======", "4..............." },
			{ "5...3...2...1===", "....4.......4..." },
			{ "3=5=6===5=3=2===", "1.......1......." },
			{ "6=======5=======", "2===4===1===4===" },
			{ "1...2...3...5...", "....6.......6..." },
			{ "6...5...3...2===", "4.......1......." },
			{ "1===============", "4===....6=======" },
		},
	},
	{
		id = 3, clave = "tarantela_campanario", nombre = "Tarantela del Campanario", bpm = 126, intro = 8, final = 8, musica = "musica_tarantela_campanario",
		frases = {
			{ "1.2.3.5.6.5.3.2.", "" },
			{ "1.3.5.3.1.3.5...", "........4......." },
			{ "6.6.5.5.3.3.2...", "1.......4......." },
			{ "1.2.3.2.1...4...", "5.......6......." },
			{ "3.5.6.5.3.5.6...", "1...4...1...4..." },
			{ "6.5.3.2.1.2.3...", "4...1...4...1..." },
			{ "5.5.6.6.5.5.3...", "1.2.1.2.1.2.4..." },
			{ "2.3.5.3.2.3.1...", "4.......6......." },
			{ "1.3.1.3.5.6.5.6.", "4...2...4...2..." },
			{ "6.5.6.5.3.2.3.2.", "1...4...1...4..." },
			{ "1.2.3.5.6.5.3.2.", "4.......4......." },
			{ "1===....6===....", "4===....3===...." },
		},
	},
}

local cache: { [number]: any } = {}
function L.partitura(id: number): any
	if cache[id] then return cache[id] end
	local cn = L.CANCIONES[id]
	assert(cn, "canción desconocida")
	local notas = {}
	for k, fr in cn.frases do
		local g0 = cn.intro + (k - 1) * L.GOLPES_FRASE
		for _, linea in fr do
			local actual: any = nil
			for i = 1, #linea do
				local c = linea:sub(i, i)
				local n = tonumber(c)
				if n and n >= 1 and n <= L.N_CAMPANAS then
					actual = { g = g0 + (i - 1) * 0.5, campana = n, dur = 0.5, frase = k }
					table.insert(notas, actual)
				elseif c == "=" and actual then
					actual.dur += 0.5
				else
					actual = nil
				end
			end
		end
	end
	table.sort(notas, function(a, b) if a.g == b.g then return a.campana < b.campana end return a.g < b.g end)
	local porCampana = {}
	for c = 1, L.N_CAMPANAS do porCampana[c] = {} end
	for i, n in notas do
		n.i = i
		n.sostenida = n.dur >= L.SOSTENIDA_MIN
		table.insert(porCampana[n.campana], n)
	end
	local golpes = cn.intro + #cn.frases * L.GOLPES_FRASE + cn.final
	local P = { id = id, cancion = cn, notas = notas, porCampana = porCampana, golpes = golpes, bpm = cn.bpm, beat = 60 / cn.bpm,
		duracion = golpes * 60 / cn.bpm, frases = #cn.frases }
	cache[id] = P
	return P
end

function L.cancionDelDia(tServidor: number): number
	return (math.floor(tServidor / 86400) % #L.CANCIONES) + 1
end

-- puntos máximos de una nota (3 + 1 si es larga)
function L.maxNota(n: any): number
	return 3 + (if n.sostenida then L.PUNTOS_SOSTENIDA else 0)
end

-- notas cuyo golpe cae en [g0, g1) (para el cliente: crear las luces que bajan por los carriles)
function L.notasEntre(P: any, g0: number, g1: number, campana: number?): { any }
	local out = {}
	local lista = if campana then P.porCampana[campana] else P.notas
	for _, n in lista do
		if n.g >= g0 and n.g < g1 then table.insert(out, n) end
	end
	return out
end

--------------------------------------------------------------------------------------------------- juez
function L.juzgar(err: number, amplia: boolean?): (string, number)
	local a = math.abs(err)
	local k = if amplia then L.VENTANA_AMPLIA else 1
	for _, v in L.VENTANAS do if a <= v.ventana * k then return v.tipo, v.puntos end end
	return "fallo", 0
end

--------------------------------------------------------------------------------------------------- autómata (determinista)
local M = 2147483647
local function mezclar(a: number, b: number): number
	local h = (a % M) * 48271 % M
	h = (h + (b % M) * 16807) % M
	h = h * 48271 % M
	h = h * 48271 % M
	return h
end
-- resultado del autómata para la nota i con la semilla de la partida -> tipo, error (s), puntos (incluye el +1 de sostenida)
function L.bot(semilla: number, i: number, sostenida: boolean?): (string, number, number)
	local h = mezclar(semilla + 7919, i * 2654435 + 97)
	local u = h / M
	local s = if mezclar(h, i) % 2 == 0 then 1 else -1
	local tipo, err
	if u < L.BOT.fallo then tipo, err = "fallo", s * 0.2
	elseif u < L.BOT.justo then tipo, err = "justo", s * 0.12
	elseif u < L.BOT.bien then tipo, err = "bien", s * 0.07
	else tipo, err = "perfecto", s * 0.015 end
	local pts = 0
	for _, v in L.VENTANAS do if v.tipo == tipo then pts = v.puntos end end
	if tipo ~= "fallo" and sostenida then pts += L.PUNTOS_SOSTENIDA end
	return tipo, err, pts
end

--------------------------------------------------------------------------------------------------- Campanero (una campana, un jugador)
local Campanero = {}
Campanero.__index = Campanero
L.Campanero = Campanero

function Campanero.nuevo(id: number, campana: number, amplia: boolean?): any
	local P = L.partitura(id)
	assert(P.porCampana[campana], "campana fuera de rango")
	local self = setmetatable({}, Campanero)
	self.P = P
	self.campana = campana
	self.notas = P.porCampana[campana]
	self.amplia = amplia == true
	self.siguiente = 1
	self.hechas = {} :: { [number]: any }      -- índice local -> {tipo, puntos}
	self.manteniendo = nil :: any              -- {k, fin}
	self.puntos = 0
	self.maximo = 0
	for _, n in self.notas do self.maximo += L.maxNota(n) end
	self.cuenta = { perfecto = 0, bien = 0, justo = 0, fallo = 0, vacio = 0, sostenida = 0, soltada = 0 }
	return self
end

function Campanero:_vMax(): number
	return L.MAX_VENTANA * (if self.amplia then L.VENTANA_AMPLIA else 1)
end

function Campanero:_anotar(k: number, tipo: string, pts: number, err: number?): any
	local n = self.notas[k]
	self.hechas[k] = { tipo = tipo, puntos = pts }
	self.cuenta[tipo] += 1
	self.puntos += pts
	while self.siguiente <= #self.notas and self.hechas[self.siguiente] do self.siguiente += 1 end
	return { tipo = tipo, puntos = pts, error = err, nota = n.i, k = k, campana = self.campana, sostenida = n.sostenida, frase = n.frase }
end

-- cierra la nota larga en curso (sostenida si llega al final, soltada si no)
function Campanero:_cerrar(t: number): any?
	local m = self.manteniendo
	if not m then return nil end
	self.manteniendo = nil
	if t >= m.fin - L.VENTANA_SOLTAR then
		self.cuenta.sostenida += 1
		self.puntos += L.PUNTOS_SOSTENIDA
		self.hechas[m.k].puntos += L.PUNTOS_SOSTENIDA
		return { tipo = "sostenida", puntos = L.PUNTOS_SOSTENIDA, nota = self.notas[m.k].i, campana = self.campana }
	end
	self.cuenta.soltada += 1
	return { tipo = "soltada", puntos = 0, nota = self.notas[m.k].i, campana = self.campana }
end

-- TAÑE en el instante t (s desde el golpe 0, ya restada la latencia calibrada)
function Campanero:tanir(t: number): any
	if self.manteniendo then self:_cerrar(t) end
	local beat = self.P.beat
	local vMax = self:_vMax()
	local mejor, dMin = nil, math.huge
	for k = self.siguiente, #self.notas do
		local n = self.notas[k]
		local tn = n.g * beat
		if tn - t > vMax then break end
		if not self.hechas[k] then
			local d = math.abs(t - tn)
			if d <= vMax and d < dMin then mejor, dMin = k, d end
		end
	end
	if not mejor then
		self.cuenta.vacio += 1
		return { tipo = "vacio", puntos = 0, campana = self.campana }
	end
	local n = self.notas[mejor]
	local err = t - n.g * beat
	local tipo, pts = L.juzgar(err, self.amplia)
	local r = self:_anotar(mejor, tipo, pts, err)
	if n.sostenida and tipo ~= "fallo" then self.manteniendo = { k = mejor, fin = (n.g + n.dur) * beat } end
	return r
end

function Campanero:soltar(t: number): any?
	return self:_cerrar(t)
end

-- notas cuyo tiempo + ventana (+ gracia) pasó sin tañer -> fallo; una nota larga mantenida más allá del final se da por sostenida
function Campanero:caducar(t: number, gracia: number?): { any }
	local out = {}
	local m = self.manteniendo
	if m and t >= m.fin then
		local r = self:_cerrar(t)
		if r then table.insert(out, r) end
	end
	local vMax = self:_vMax() + (gracia or 0)
	for k = self.siguiente, #self.notas do
		local n = self.notas[k]
		if n.g * self.P.beat + vMax >= t then break end
		if not self.hechas[k] then table.insert(out, self:_anotar(k, "fallo", 0, nil)) end
	end
	return out
end

function Campanero:precision(): number
	if self.maximo <= 0 then return 0 end
	return self.puntos / self.maximo
end

function Campanero:resultado(): any
	return { campana = self.campana, puntos = self.puntos, maximo = self.maximo, precision = self:precision(), cuenta = self.cuenta }
end

--------------------------------------------------------------------------------------------------- Coro (armonía del grupo)
local Coro = {}
Coro.__index = Coro
L.Coro = Coro

function Coro.nuevo(id: number): any
	local P = L.partitura(id)
	local self = setmetatable({}, Coro)
	self.P = P
	self.pendientes = {} :: { [number]: number }   -- frase -> notas sin resolver
	self.rotas = {} :: { [number]: boolean }
	self.estado = {} :: { [number]: string }       -- frase -> "perfecta" | "rota"
	self.resueltas = {} :: { [number]: boolean }   -- nota -> true
	for _, n in P.notas do self.pendientes[n.frase] = (self.pendientes[n.frase] or 0) + 1 end
	self.perfectas = 0
	return self
end

-- registra el resultado de la nota global i. Devuelve "perfecta" | "rota" cuando esa frase queda completa.
function Coro:anotar(i: number, tipo: string): string?
	if self.resueltas[i] then return nil end
	local n = self.P.notas[i]
	if not n then return nil end
	self.resueltas[i] = true
	local f = n.frase
	if tipo == "fallo" then self.rotas[f] = true end
	self.pendientes[f] -= 1
	if self.pendientes[f] == 0 and not self.estado[f] then
		local e = if self.rotas[f] then "rota" else "perfecta"
		self.estado[f] = e
		if e == "perfecta" then self.perfectas += 1 end
		return e
	end
	return nil
end

function Coro:armonia(): number
	return if self.P.frases > 0 then self.perfectas / self.P.frases else 0
end

--------------------------------------------------------------------------------------------------- puntuación
function L.rangoDe(precision: number): string
	for _, r in L.RANGOS do if precision >= r[2] then return r[1] end end
	return "Silencio"
end

-- precisión de los humanos: suma de puntos / suma de máximos de las campanas con jugador
function L.precisionHumana(resultados: { any }): number
	local p, m = 0, 0
	for _, r in resultados do p += r.puntos; m += r.maximo end
	return if m > 0 then p / m else 0
end

-- score de equipo (igual para todos): precisión humana x20 + armonía x10, tope 30
function L.scoreEquipo(precisionHumana: number, armonia: number): number
	local base = math.clamp(precisionHumana, 0, 1) * 20 + math.clamp(armonia, 0, 1) * 10
	return math.clamp(math.floor(base + 0.5), 0, L.SCORE_MAX)
end

-- score de un jugador: el de equipo, salvo que no haya tocado (participación)
function L.scoreJugador(equipo: number, precisionPropia: number): number
	if precisionPropia < L.MIN_PARTICIPACION then return math.min(equipo, L.SCORE_PARTICIPACION) end
	return equipo
end

return L
