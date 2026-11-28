--!strict
--[[
	OrquestaLogica (ModuleScript, COMPARTIDO) · La Orquesta del Granero — reglas puras (sin Instances), igual en cliente y servidor.
	Va en ReplicatedStorage.Minijuegos.Orquesta. Lo usan OrquestaServidor (valida y paga) y OrquestaJuego (juzga al instante y pinta).

	  local L = require(ReplicatedStorage.Minijuegos.Orquesta.OrquestaLogica)
	  local p = L.piezaDelDia(workspace:GetServerTimeNow())        -- 1..3, rota cada día (UTC)
	  local part = L.partitura(p)                                   -- {entradas = { {g, sec, nota, aviso} }, golpes, bpm, ...}
	  local d = L.Director.nuevo(p)
	  local r = d:gesto("Izq", tSeg)    -- tSeg = segundos desde el golpe 0 -> {tipo, error, puntos, entrada, armonia, nivel}
	  d:caducar(tSeg)                   -- marca como fallo lo que ya pasó sin gesto
	  local res = d:resultado()         -- {precision, rango = "Bravo"|"Aplausos"|"Silencio", score, ...}

	Mecánica (estilo Rhythm Heaven): no hay autopista de notas. Cada sección AVISA un tiempo antes (g - 1) y el director desliza
	hacia ella justo en el tiempo g. Dirección equivocada dentro de la ventana = desafinado (fallo). Gesto sin entrada cerca = vacío (no penaliza).
	Armonía: entradas encadenadas sin fallo; niveles a 4 / 8 / 16 / 32 (x1,25 / x1,5 / x1,75 / x2 de puntos).
	Ovación (público): palmadas a tiempo llenan la barra (META_OVACION); llena = +10 % de score para TODOS (director y público).
]]
local L = {}

L.SECCIONES = { "Izq", "Arr", "Der", "Aba" }
L.DIR = { Izq = { x = -1, y = 0 }, Arr = { x = 0, y = 1 }, Der = { x = 1, y = 0 }, Aba = { x = 0, y = -1 } }   -- y+ = arriba
L.NOMBRE_SECCION = { Izq = "Izquierda", Arr = "Arriba", Der = "Derecha", Aba = "Abajo" }

-- ventanas (s, a cada lado): un deslizamiento es menos preciso que un toque -> algo más anchas que RitmoCore
L.VENTANAS = {
	{ tipo = "perfecto", ventana = 0.060, puntos = 3 },
	{ tipo = "bien", ventana = 0.120, puntos = 2 },
	{ tipo = "justo", ventana = 0.180, puntos = 1 },
}
L.MAX_VENTANA = 0.180
L.VENTANA_AMPLIA = 1.5            -- accesibilidad: multiplica las ventanas
L.GRACIA = 0.30                   -- servidor: espera extra antes de dar por perdida una entrada (lag)
L.NIVELES_ARMONIA = { 4, 8, 16, 32 }
L.MULT_ARMONIA = { [0] = 1, 1.25, 1.5, 1.75, 2 }

L.META_OVACION = 40               -- palmadas buenas (o equivalentes) para llenar la barra
L.OVACION_PALMADA = 1
L.OVACION_PALMADA_MALA = -0.5
L.OVACION_PERFECTO = 0.5          -- cada entrada perfecta del director también enciende al público
L.VENTANA_PALMADA = 0.12
L.PALMADA_MIN_INTERVALO = 0.22
L.BONO_OVACION = 1.10             -- +10 % de notas

L.RANGOS = { { "Bravo", 0.80 }, { "Aplausos", 0.50 }, { "Silencio", 0 } }
L.SCORE_MAX = 40                  -- = cap de Minigames.GAMES.notes

--------------------------------------------------------------------------------------------------- piezas
-- Patrones de 8 tiempos en medios tiempos (16 caracteres): I/A/D/B = entrada de Izquierda/Arriba/Derecha/aBajo, "." = nada.
-- Acordes (MIDI) por compás de 4 tiempos, en bucle de 4 compases (encajan con los fondos de sonidos/juego/musica_*).
L.PIEZAS = {
	{
		id = 1, clave = "polca_pajar", nombre = "Polca del Pajar", bpm = 104, intro = 8, final = 10, musica = "musica_polca_pajar",
		acordes = { { 60, 64, 67 }, { 59, 62, 67 }, { 60, 64, 69 }, { 59, 62, 67 } },
		frases = {
			"I.......D.......", "I...D...I...D...", "A.......B.......", "A...B...A...B...",
			"I...A...D...B...", "B...D...A...I...", "I...I...D...D...", "A...A...B...B...",
			"I.A.D...B.......", "D...A...I...B.A.", "I...D...A.B.A...", "B...I...D...A.A.",
			"I.D.I.D.A...B...", "A...D...B...I...",
		},
		cierre = "A.......",
	},
	{
		id = 2, clave = "nana_vaca", nombre = "Nana de la Vaca", bpm = 88, intro = 8, final = 6, musica = "musica_nana_vaca",
		acordes = { { 57, 60, 65 }, { 59, 62, 67 }, { 55, 60, 64 }, { 59, 62, 67 } },
		frases = {
			"D...............", "D.......I.......", "B.......A.......", "D...I...B...A...",
			"I.......I...D...", "A...B.......D...", "D...D...I...I...", "B...A...D...I...",
			"I...A...D.......", "B...D...A...I...", "D.D.....I.I.....", "A...B...D...I...",
		},
		cierre = "B.....",
	},
	{
		id = 3, clave = "galop_gallinas", nombre = "Galop de las Gallinas", bpm = 120, intro = 8, final = 14, musica = "musica_galop_gallinas",
		acordes = { { 62, 66, 69 }, { 61, 64, 69 }, { 62, 66, 71 }, { 61, 64, 69 } },
		frases = {
			"A...A...A...A...", "A...D...A...I...", "A.A.D...A.A.I...", "B...D...B...I...",
			"I.A.D.B.I.A.D.B.", "A...B...A.A.B...", "D.D.I.I.A...B...", "I...A.D.B...A...",
			"A.A.A...D.D.D...", "I.I.I...B.B.B...", "I.A.D.A.I.A.D.A.", "B...A...B...A...",
			"D.I.D.I.A.B.A...", "A...A...D.I.B...", "A.D.B.I.A.D.B.I.", "A.A.....D.D.....",
		},
		cierre = "A.....A.......",
	},
}
local LETRA = { I = "Izq", A = "Arr", D = "Der", B = "Aba" }

-- nota MIDI de una entrada: tónica grave (Izq), tercera (Der), quinta aguda (Arr), tónica media (Aba)
function L.notaDe(pieza: any, g: number, sec: string): number
	local ac = pieza.acordes[(math.floor(g / 4) % #pieza.acordes) + 1]
	if sec == "Izq" then return ac[1] - 12 elseif sec == "Der" then return ac[2] elseif sec == "Arr" then return ac[3] + 12 end
	return ac[1]
end

local cache: { [number]: any } = {}
function L.partitura(id: number): any
	if cache[id] then return cache[id] end
	local pz = L.PIEZAS[id]
	assert(pz, "pieza desconocida")
	local entradas = {}
	local g0 = pz.intro
	local function leer(patron: string, desde: number)
		for i = 1, #patron do
			local c = patron:sub(i, i)
			local sec = LETRA[c]
			if sec then
				local g = desde + (i - 1) * 0.5
				table.insert(entradas, { g = g, sec = sec, nota = L.notaDe(pz, g, sec), aviso = g - 1 })
			end
		end
	end
	for k, f in pz.frases do leer(f, g0 + (k - 1) * 8) end
	leer(pz.cierre, g0 + #pz.frases * 8)
	local golpes = pz.intro + #pz.frases * 8 + pz.final
	local P = { id = id, pieza = pz, entradas = entradas, golpes = golpes, bpm = pz.bpm, beat = 60 / pz.bpm, duracion = golpes * 60 / pz.bpm }
	cache[id] = P
	return P
end

function L.piezaDelDia(tServidor: number): number
	return (math.floor(tServidor / 86400) % #L.PIEZAS) + 1
end

--------------------------------------------------------------------------------------------------- músicos
-- especie -> familia de timbre (nota_<familia> en SonidosOrquestaConfig) · las 4 por defecto + desbloqueables por Bravos
L.MUSICOS = {
	{ especie = "rana", familia = "rana", bravos = 0 }, { especie = "gallina", familia = "gallina", bravos = 0 },
	{ especie = "vaca", familia = "vaca", bravos = 0 }, { especie = "pato", familia = "pato", bravos = 0 },
	{ especie = "cerdo", familia = "vaca", bravos = 1 }, { especie = "oveja", familia = "pato", bravos = 2 },
	{ especie = "loro", familia = "gallina", bravos = 3 }, { especie = "cabra", familia = "pato", bravos = 4 },
	{ especie = "perro", familia = "rana", bravos = 5 }, { especie = "gato", familia = "gallina", bravos = 6 },
	{ especie = "elefante", familia = "vaca", bravos = 8 }, { especie = "pinguino", familia = "rana", bravos = 10 },
}
L.POR_DEFECTO = { Izq = "rana", Arr = "gallina", Der = "vaca", Aba = "pato" }
function L.familia(especie: string): string
	for _, m in L.MUSICOS do if m.especie == especie then return m.familia end end
	return "pato"
end
function L.desbloqueados(bravos: number): { string }
	local out = {}
	for _, m in L.MUSICOS do if bravos >= m.bravos then table.insert(out, m.especie) end end
	return out
end
-- elección del jugador {Izq=..., ...}: valida (desbloqueada, sin repetir); si algo falla vuelve al valor por defecto
function L.validarEleccion(eleccion: any, bravos: number): { [string]: string }
	local ok = {}
	for _, e in L.desbloqueados(bravos) do ok[e] = true end
	local usadas, out = {}, {}
	for _, s in L.SECCIONES do
		local e = type(eleccion) == "table" and eleccion[s] or nil
		if type(e) ~= "string" or not ok[e] or usadas[e] then e = nil end
		out[s] = e or ""
		if e then usadas[e] = true end
	end
	for _, s in L.SECCIONES do
		if out[s] == "" then
			local d = L.POR_DEFECTO[s]
			if usadas[d] then for _, m in L.MUSICOS do if ok[m.especie] and not usadas[m.especie] then d = m.especie; break end end end
			out[s] = d; usadas[d] = true
		end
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
function L.nivelArmonia(cadena: number): number
	local n = 0
	for i, u in L.NIVELES_ARMONIA do if cadena >= u then n = i end end
	return n
end
-- dirección de un deslizamiento (pantalla: +Y hacia abajo) -> sección, o nil si es demasiado corto
function L.direccionDe(dx: number, dy: number, minimo: number?): string?
	local m = minimo or 40
	if math.abs(dx) < m and math.abs(dy) < m then return nil end
	if math.abs(dx) >= math.abs(dy) then return if dx < 0 then "Izq" else "Der" end
	return if dy < 0 then "Arr" else "Aba"
end

--------------------------------------------------------------------------------------------------- Director (estado de una pieza)
local Director = {}
Director.__index = Director
L.Director = Director

function Director.nuevo(id: number, amplia: boolean?): any
	local P = L.partitura(id)
	local self = setmetatable({}, Director)
	self.P = P
	self.amplia = amplia == true
	self.siguiente = 1                 -- índice de la primera entrada aún pendiente
	self.hechas = {} :: { [number]: any }
	self.puntos = 0
	self.puntosBase = 0
	self.cadena = 0
	self.cadenaMax = 0
	self.nivel = 0
	self.nivelMax = 0
	self.cuenta = { perfecto = 0, bien = 0, justo = 0, fallo = 0, desafinado = 0, vacio = 0 }
	self.perfectos = 0
	return self
end

function Director:_anotar(i: number, tipo: string, pts: number, err: number?): any
	local e = self.P.entradas[i]
	self.hechas[i] = { tipo = tipo, error = err }
	if tipo == "fallo" or tipo == "desafinado" then
		self.cuenta[tipo] += 1
		self.cadena = 0
		self.nivel = 0
	else
		self.cuenta[tipo] += 1
		if tipo == "perfecto" then self.perfectos += 1 end
		self.cadena += 1
		self.cadenaMax = math.max(self.cadenaMax, self.cadena)
		self.nivel = L.nivelArmonia(self.cadena)
		self.nivelMax = math.max(self.nivelMax, self.nivel)
		self.puntosBase += pts
		self.puntos += pts * L.MULT_ARMONIA[self.nivel]
	end
	while self.siguiente <= #self.P.entradas and self.hechas[self.siguiente] do self.siguiente += 1 end
	return { tipo = tipo, puntos = pts, error = err, entrada = i, sec = e.sec, nota = e.nota, armonia = self.cadena, nivel = self.nivel }
end

-- gesto del director hacia 'sec' en el instante t (s desde el golpe 0, ya restada la latencia calibrada)
function Director:gesto(sec: string, t: number): any
	local beat = self.P.beat
	local vMax = L.MAX_VENTANA * (if self.amplia then L.VENTANA_AMPLIA else 1)
	local mejor, dMin = nil, math.huge
	for i = self.siguiente, #self.P.entradas do
		local e = self.P.entradas[i]
		local te = e.g * beat
		if te - t > vMax then break end
		if not self.hechas[i] then
			local d = math.abs(t - te)
			if d <= vMax and d < dMin then mejor, dMin = i, d end
		end
	end
	if not mejor then
		self.cuenta.vacio += 1
		return { tipo = "vacio", puntos = 0 }
	end
	local e = self.P.entradas[mejor]
	local err = t - e.g * beat
	if e.sec ~= sec then return self:_anotar(mejor, "desafinado", 0, err) end
	local tipo, pts = L.juzgar(err, self.amplia)
	return self:_anotar(mejor, tipo, pts, err)
end

-- entradas cuyo tiempo + ventana (+ gracia) ya pasó sin gesto -> fallo. Devuelve la lista de resultados nuevos.
function Director:caducar(t: number, gracia: number?): { any }
	local out = {}
	local vMax = L.MAX_VENTANA * (if self.amplia then L.VENTANA_AMPLIA else 1) + (gracia or 0)
	for i = self.siguiente, #self.P.entradas do
		local e = self.P.entradas[i]
		if e.g * self.P.beat + vMax >= t then break end
		if not self.hechas[i] then table.insert(out, self:_anotar(i, "fallo", 0, nil)) end
	end
	return out
end

-- avisos que tocan en [g0, g1) golpes (para el cliente: animar a la sección un tiempo antes)
function Director:avisosEntre(g0: number, g1: number): { any }
	local out = {}
	for _, e in self.P.entradas do
		if e.aviso >= g0 and e.aviso < g1 then table.insert(out, e) end
	end
	return out
end

function Director:terminado(t: number): boolean
	return t >= self.P.duracion
end

function Director:precision(): number
	local n = #self.P.entradas
	if n == 0 then return 0 end
	return self.puntosBase / (3 * n)
end

function L.rangoDe(precision: number): string
	for _, r in L.RANGOS do if precision >= r[2] then return r[1] end end
	return "Silencio"
end

-- score para Minigames ("notes"): base hasta 36 (precisión x30 + nivel máx. de armonía x1,5); x1,10 con Ovación llena; tope 40
function L.scoreDirector(precision: number, nivelMax: number, ovacionLlena: boolean): number
	local base = math.clamp(precision, 0, 1) * 30 + math.clamp(nivelMax, 0, 4) * 1.5
	if ovacionLlena then base *= L.BONO_OVACION end
	return math.clamp(math.floor(base + 0.5), 0, L.SCORE_MAX)
end
-- público: 2 por quedarse + 0,25 por palmada buena (tope 8), x1,10 con Ovación llena
function L.scorePublico(buenas: number, ovacionLlena: boolean): number
	local base = math.min(8, 2 + buenas * 0.25)
	if ovacionLlena then base *= L.BONO_OVACION end
	return math.clamp(math.floor(base + 0.5), 0, L.SCORE_MAX)
end

function Director:resultado(ovacionLlena: boolean?): any
	local p = self:precision()
	return {
		precision = p, rango = L.rangoDe(p), puntos = math.floor(self.puntos + 0.5), cadenaMax = self.cadenaMax, nivelMax = self.nivelMax,
		cuenta = self.cuenta, entradas = #self.P.entradas, score = L.scoreDirector(p, self.nivelMax, ovacionLlena == true),
	}
end

--------------------------------------------------------------------------------------------------- Ovación (palmadas del público)
local Ovacion = {}
Ovacion.__index = Ovacion
L.Ovacion = Ovacion
function Ovacion.nuevo(bpm: number): any
	return setmetatable({ valor = 0, beat = 60 / bpm, llena = false, ultima = {} :: { [any]: number }, buenas = {} :: { [any]: number } }, Ovacion)
end
-- palmada de 'quien' en t (s desde el golpe 0): buena si cae a ±VENTANA_PALMADA de un tiempo entero. Devuelve (buena, valor 0..1, recienLlena)
function Ovacion:palmada(quien: any, t: number): (boolean?, number, boolean)
	local u = self.ultima[quien]
	if u and t - u < L.PALMADA_MIN_INTERVALO then return nil, self.valor / L.META_OVACION, false end
	self.ultima[quien] = t
	local g = t / self.beat
	local err = math.abs(g - math.floor(g + 0.5)) * self.beat
	local buena = err <= L.VENTANA_PALMADA
	if buena then self.buenas[quien] = (self.buenas[quien] or 0) + 1 end
	return buena, self:_sumar(if buena then L.OVACION_PALMADA else L.OVACION_PALMADA_MALA)
end
function Ovacion:perfecto(): (number, boolean)
	return self:_sumar(L.OVACION_PERFECTO)
end
function Ovacion:_sumar(v: number): (number, boolean)
	if self.llena then return 1, false end
	self.valor = math.clamp(self.valor + v, 0, L.META_OVACION)
	local recien = false
	if self.valor >= L.META_OVACION then self.llena = true; recien = true end
	return self.valor / L.META_OVACION, recien
end
-- palmada buena = Ovacion:palmada devuelve true primero; para tests y para la UI
function Ovacion:fraccion(): number return self.valor / L.META_OVACION end

return L
