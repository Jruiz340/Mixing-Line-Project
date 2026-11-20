--[[
	JUEGOS DE MESA NUEVOS (18/11/2026). El dueño: "crea una alta variedad de
	juegos de mesa que existan, unos 20; puedes hacer hasta un pasadizo
	subterráneo así bien grande para tener espacio". A los cinco del club
	(ajedrez, damas, 4 en línea, tres en raya, Reversi) se suman QUINCE, que
	viven en la Galería de juegos, bajo tierra:

	  gomoku      CINCO EN LÍNEA (13x13): cinco piedras seguidas.
	  hex         HEX (9x9, rombo): une tus dos lados.
	  ultimate    TRES EN RAYA GIGANTE (9x9): nueve tres en raya; tu casilla
	              manda al otro al tablero pequeño que toca.
	  go          GO (9x9): rodea y captura; acaban dos pases seguidos; cuenta
	              piedras + territorio (las blancas, 6,5 de ventaja).
	  mancala     MANCALA (Kalah, 6 hoyos y un granero cada uno).
	  nim         NIM (1-3-5-7 palitos): quien se lleva el último pierde.
	  zorro       ZORRO Y GANSOS (cruz 7x7): 13 gansos encierran al zorro.
	  hasami      HASAMI SHOGI (9x9): mueve como la torre y atrapa en medio.
	  avance      AVANCE (Breakthrough 8x8): llega a la última fila.
	  clobber     CLOBBER (5x6): come al lado; sin jugadas, pierdes.
	  konane      KONANE (6x6): salta en línea recta; sin jugadas, pierdes.
	  alquerque   ALQUERQUE (5x5 con diagonales): las damas de hace mil años.
	  tablut      TABLUT (9x9, ajedrez vikingo): el rey escapa a un borde.
	  ataxx       ATAXX (7x7): clónate o salta y conquista lo de al lado.
	  serpientes  SERPIENTES Y ESCALERAS (10x10): dado, escaleras y serpientes.

	Todo sin nada de Roblox (se prueba en Lune). BoardGames los lista y los
	juega con las mismas funciones que a los de siempre (legal / play /
	apply / encode / bot): cada juego es una tabla con sus reglas
	(nuevo, legal, aplicar, fin, evaluar o bot) y cómo se ve (colores en
	{r, g, b}, nombres de los lados, casillas, la forma de cada ficha).

	Las casillas guardan números: nil vacía, 1 y 2 el lado, y algunos juegos
	usan más (3 el rey del tablut; en el mancala, las semillas). Por la red
	cada casilla es UNA letra de J.ALFA (0-61).
]]

local J = {}

J.ALFA = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"

local function otro(s)
	return 3 - s
end

local function copia(v)
	if type(v) ~= "table" then
		return v
	end
	local t = {}
	for k, x in pairs(v) do
		t[k] = copia(x)
	end
	return t
end
J.copia = copia

local ORTO = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
local DIAG = { { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } }
local OCHO = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } }

local function valida(def, r, c)
	return r >= 1 and r <= def.rows and c >= 1 and c <= def.cols and (not def.valida or def.valida(r, c))
end
J.valida = valida

-- Todas las casillas vacías (y válidas): los juegos de "poner".
local function vacias(def, b)
	local out = {}
	for r = 1, def.rows do
		for c = 1, def.cols do
			if b[r][c] == nil and valida(def, r, c) then
				table.insert(out, { r = r, c = c })
			end
		end
	end
	return out
end

local function cuenta(def, b, v)
	local n = 0
	for r = 1, def.rows do
		for c = 1, def.cols do
			if b[r][c] == v then
				n += 1
			end
		end
	end
	return n
end

-- Cuántas seguidas de `s` pasan por (r, c) en la dirección (dr, dc), y
-- cuántas puntas quedan abiertas (vacías).
local function racha(def, b, r, c, dr, dc, s)
	local n, abiertas = 1, 0
	for _, sg in ipairs({ 1, -1 }) do
		local rr, cc = r + dr * sg, c + dc * sg
		while valida(def, rr, cc) and b[rr][cc] == s do
			n += 1
			rr += dr * sg
			cc += dc * sg
		end
		if valida(def, rr, cc) and b[rr][cc] == nil then
			abiertas += 1
		end
	end
	return n, abiertas
end

local function lineaDe(def, b, r, c, cuantas)
	local s = b[r][c]
	if not s then
		return false
	end
	for _, d in ipairs({ { 0, 1 }, { 1, 0 }, { 1, 1 }, { 1, -1 } }) do
		if (racha(def, b, r, c, d[1], d[2], s)) >= cuantas then
			return true
		end
	end
	return false
end

-- El "dueño" de lo que hay en una casilla (1 o 2): en casi todos es el
-- número; el rey del tablut (3) es de los defensores (2).
local function dueno(v)
	if v == 3 then
		return 2
	end
	return v
end
J.dueno = dueno

-- Mover como la torre (en línea recta, sin saltar). `para` dice si se puede
-- parar en (r, c).
local function torre(def, b, r, c, para)
	local out = {}
	for _, d in ipairs(ORTO) do
		local rr, cc = r + d[1], c + d[2]
		while valida(def, rr, cc) and b[rr][cc] == nil do
			if not para or para(rr, cc) then
				table.insert(out, { fr = r, fc = c, tr = rr, tc = cc })
			end
			rr += d[1]
			cc += d[2]
		end
	end
	return out
end

local DEFS = {}
J.DEFS = DEFS
J.ORDEN = {}
local function def(d)
	DEFS[d.id] = d
	table.insert(J.ORDEN, d)
	return d
end

local NEGRA, BLANCA = { 34, 30, 36 }, { 240, 234, 220 }

----------------------------------------------------------------------
-- CINCO EN LÍNEA (gomoku)
----------------------------------------------------------------------
local gomoku = def({
	id = "gomoku",
	name = "Cinco en línea",
	rows = 13,
	cols = 13,
	turnTime = 45,
	tipo = "poner",
	celda = 0.66,
	colores = { NEGRA, BLANCA },
	nombres = { "negras", "blancas" },
	tablero = { fondo = { 196, 150, 92 }, a = { 222, 182, 120 }, lineas = true },
	ayuda = "Pon tus piedras: gana quien junte cinco seguidas (en cualquier dirección).",
})
function gomoku.nuevo(_state) end
function gomoku.legal(state)
	return vacias(gomoku, state.board)
end
function gomoku.aplicar(state, m)
	state.board[m.r][m.c] = state.turn
	state.last = { r = m.r, c = m.c }
end
function gomoku.fin(state)
	local l = state.last
	if l and lineaDe(gomoku, state.board, l.r, l.c, 5) then
		return { winner = state.board[l.r][l.c], why = "cinco en línea" }
	end
	if #gomoku.legal(state) == 0 then
		return { winner = 0, why = "lleno" }
	end
	return nil
end
-- Lo que vale poner `s` en (r, c): sus rachas en las cuatro direcciones.
local function valorGomoku(b, r, c, s)
	local v = 0
	b[r][c] = s
	for _, d in ipairs({ { 0, 1 }, { 1, 0 }, { 1, 1 }, { 1, -1 } }) do
		local n, ab = racha(gomoku, b, r, c, d[1], d[2], s)
		if n >= 5 then
			v += 100000
		elseif n == 4 then
			v += ab == 2 and 12000 or ab == 1 and 2500 or 0
		elseif n == 3 then
			v += ab == 2 and 1600 or ab == 1 and 160 or 0
		elseif n == 2 then
			v += ab == 2 and 110 or ab == 1 and 12 or 0
		else
			v += ab
		end
	end
	b[r][c] = nil
	return v
end
function gomoku.bot(state, rng)
	local b = state.board
	local me, foe = state.turn, otro(state.turn)
	local hay = false
	local best, bestV = nil, -math.huge
	for r = 1, 13 do
		for c = 1, 13 do
			if b[r][c] == nil then
				-- solo cerca de lo que ya hay (a dos casillas)
				local cerca = false
				for rr = math.max(1, r - 2), math.min(13, r + 2) do
					for cc = math.max(1, c - 2), math.min(13, c + 2) do
						if b[rr][cc] ~= nil then
							cerca = true
						end
					end
				end
				if cerca then
					hay = true
					local v = valorGomoku(b, r, c, me) * 1.1 + valorGomoku(b, r, c, foe) + rng:NextNumber(0, 6)
					if v > bestV then
						best, bestV = { r = r, c = c }, v
					end
				end
			end
		end
	end
	if not hay then
		return { r = 7, c = 7 }
	end
	return best
end

----------------------------------------------------------------------
-- HEX (rombo de 9x9; cada fila corrida media casilla)
----------------------------------------------------------------------
local hex = def({
	id = "hex",
	name = "Hex",
	rows = 9,
	cols = 9,
	turnTime = 45,
	tipo = "poner",
	celda = 0.74,
	hex = true,
	colores = { { 196, 72, 60 }, { 60, 104, 168 } },
	nombres = { "rojas", "azules" },
	tablero = { fondo = { 92, 66, 46 }, a = { 226, 208, 176 } },
	ayuda = "Rojas unen las filas de arriba y abajo; azules, los lados. Nunca hay empate.",
})
local VECINOS_HEX = { { 0, -1 }, { 0, 1 }, { -1, 0 }, { -1, 1 }, { 1, 0 }, { 1, -1 } }
J.VECINOS_HEX = VECINOS_HEX
function hex.nuevo(_state) end
function hex.legal(state)
	return vacias(hex, state.board)
end
function hex.aplicar(state, m)
	state.board[m.r][m.c] = state.turn
	state.last = { r = m.r, c = m.c }
end
-- Lo que le falta a `s` para unir sus lados (0 = ya unidos), contando las
-- vacías como 1 y las suyas como 0 (0-1 BFS).
local function faltaHex(b, s)
	local INF = 999
	local dist = {}
	local cola = {}
	local cabeza = 1
	local function poner(r, c, d, alFrente)
		local k = r * 16 + c
		if (dist[k] or INF) <= d then
			return
		end
		dist[k] = d
		if alFrente then
			cabeza -= 1
			cola[cabeza] = { r, c, d }
		else
			table.insert(cola, { r, c, d })
		end
	end
	for i = 1, 9 do
		local r, c = (s == 1) and 1 or i, (s == 1) and i or 1
		local v = b[r][c]
		if v == s then
			poner(r, c, 0, true)
		elseif v == nil then
			poner(r, c, 1, false)
		end
	end
	local mejor = INF
	while cola[cabeza] do
		local x = cola[cabeza]
		cola[cabeza] = nil
		cabeza += 1
		local r, c, d = x[1], x[2], x[3]
		if d == dist[r * 16 + c] then
			if (s == 1 and r == 9) or (s == 2 and c == 9) then
				mejor = math.min(mejor, d)
			end
			for _, n in ipairs(VECINOS_HEX) do
				local rr, cc = r + n[1], c + n[2]
				if rr >= 1 and rr <= 9 and cc >= 1 and cc <= 9 then
					local v = b[rr][cc]
					if v == s then
						poner(rr, cc, d, true)
					elseif v == nil then
						poner(rr, cc, d + 1, false)
					end
				end
			end
		end
	end
	return mejor
end
J.faltaHex = faltaHex
function hex.fin(state)
	if state.last then
		local s = state.board[state.last.r][state.last.c]
		if s and faltaHex(state.board, s) == 0 then
			return { winner = s, why = "lados unidos" }
		end
	end
	return nil
end
function hex.bot(state, rng)
	local b = state.board
	local me, foe = state.turn, otro(state.turn)
	if state.plies == 0 then
		return { r = 5, c = 5 }
	end
	local best, bestV = nil, -math.huge
	for _, m in ipairs(hex.legal(state)) do
		b[m.r][m.c] = me
		local v = faltaHex(b, foe) * 1.0 - faltaHex(b, me) * 1.15
		b[m.r][m.c] = nil
		if faltaHex(b, me) >= 0 then
			v += rng:NextNumber(0, 0.4)
		end
		if v > bestV then
			best, bestV = m, v
		end
	end
	return best
end

----------------------------------------------------------------------
-- TRES EN RAYA GIGANTE (ultimate)
----------------------------------------------------------------------
local ultimate = def({
	id = "ultimate",
	name = "Tres en raya gigante",
	rows = 9,
	cols = 9,
	turnTime = 40,
	tipo = "poner",
	celda = 0.86,
	puntos = true,
	colores = { { 200, 70, 92 }, { 64, 118, 190 } },
	nombres = { "X", "O" },
	tablero = { fondo = { 92, 66, 46 }, a = { 239, 227, 200 }, separa = 3 },
	ficha = "marca",
	ayuda = "Gana tableros pequeños; tres en raya de tableros gana. Tu casilla elige dónde juega el otro.",
})
local function subDe(r, c)
	return math.floor((r - 1) / 3) * 3 + math.floor((c - 1) / 3) + 1
end
J.subDe = subDe
local LINEAS3 = { { 1, 2, 3 }, { 4, 5, 6 }, { 7, 8, 9 }, { 1, 4, 7 }, { 2, 5, 8 }, { 3, 6, 9 }, { 1, 5, 9 }, { 3, 5, 7 } }
local function ganaSub(b, sub, s)
	local r0, c0 = math.floor((sub - 1) / 3) * 3, (sub - 1) % 3 * 3
	for _, l in ipairs(LINEAS3) do
		local ok = true
		for _, i in ipairs(l) do
			if b[r0 + math.floor((i - 1) / 3) + 1][c0 + (i - 1) % 3 + 1] ~= s then
				ok = false
				break
			end
		end
		if ok then
			return true
		end
	end
	return false
end
local function llenoSub(b, sub)
	local r0, c0 = math.floor((sub - 1) / 3) * 3, (sub - 1) % 3 * 3
	for i = 1, 3 do
		for k = 1, 3 do
			if b[r0 + i][c0 + k] == nil then
				return false
			end
		end
	end
	return true
end
function ultimate.nuevo(state)
	state.gan = {}
end
function ultimate.legal(state)
	local out = {}
	for r = 1, 9 do
		for c = 1, 9 do
			local s = subDe(r, c)
			if state.board[r][c] == nil and not state.gan[s] and (state.zona == nil or state.zona == s) then
				table.insert(out, { r = r, c = c })
			end
		end
	end
	return out
end
function ultimate.aplicar(state, m)
	local b = state.board
	b[m.r][m.c] = state.turn
	state.last = { r = m.r, c = m.c }
	local s = subDe(m.r, m.c)
	if ganaSub(b, s, state.turn) then
		state.gan[s] = state.turn
	elseif llenoSub(b, s) then
		state.gan[s] = 3
	end
	local destino = ((m.r - 1) % 3) * 3 + (m.c - 1) % 3 + 1
	state.zona = (not state.gan[destino]) and destino or nil
end
function ultimate.fin(state)
	for _, l in ipairs(LINEAS3) do
		local a = state.gan[l[1]]
		if a and a ~= 3 and state.gan[l[2]] == a and state.gan[l[3]] == a then
			return { winner = a, why = "tres tableros" }
		end
	end
	if #ultimate.legal(state) == 0 then
		local a, b = 0, 0
		for i = 1, 9 do
			if state.gan[i] == 1 then
				a += 1
			elseif state.gan[i] == 2 then
				b += 1
			end
		end
		return { winner = a > b and 1 or b > a and 2 or 0, why = string.format("tableros %d a %d", math.max(a, b), math.min(a, b)) }
	end
	return nil
end
function ultimate.bot(state, rng)
	local me, foe = state.turn, otro(state.turn)
	local best, bestV = nil, -math.huge
	for _, m in ipairs(ultimate.legal(state)) do
		local s = copia(state)
		ultimate.aplicar(s, m)
		local sub = subDe(m.r, m.c)
		local v = rng:NextNumber(0, 4)
		if s.gan[sub] == me then
			v += 50
		end
		-- ¿le quitaba al otro un tablero?
		state.board[m.r][m.c] = foe
		if ganaSub(state.board, sub, foe) then
			v += 30
		end
		state.board[m.r][m.c] = nil
		s.turn = me
		if ultimate.fin(s) then
			v += 1000
		end
		-- adonde mando al otro
		if s.zona == nil then
			v -= 18
		else
			local r0, c0 = math.floor((s.zona - 1) / 3) * 3, (s.zona - 1) % 3 * 3
			for i = 1, 3 do
				for k = 1, 3 do
					if s.board[r0 + i][c0 + k] == nil then
						s.board[r0 + i][c0 + k] = foe
						if ganaSub(s.board, s.zona, foe) then
							v -= 35
						end
						s.board[r0 + i][c0 + k] = nil
					end
				end
			end
		end
		if (m.r - 1) % 3 == 1 and (m.c - 1) % 3 == 1 then
			v += 3
		end
		if v > bestV then
			best, bestV = m, v
		end
	end
	return best
end

----------------------------------------------------------------------
-- GO (9x9)
----------------------------------------------------------------------
local go = def({
	id = "go",
	name = "Go",
	rows = 9,
	cols = 9,
	turnTime = 45,
	tipo = "poner",
	celda = 0.92,
	colores = { NEGRA, BLANCA },
	nombres = { "negras", "blancas" },
	tablero = { fondo = { 186, 138, 80 }, a = { 222, 178, 112 }, lineas = true },
	ayuda = "Rodea para capturar. Pasa cuando no quede nada: cuentan piedras y territorio (blancas +6,5).",
	komi = 6.5,
})
-- El grupo de (r, c) y sus libertades.
local function grupo(b, r, c)
	local s = b[r][c]
	local visto, piedras, libres, nLibres = {}, {}, {}, 0
	local pila = { { r, c } }
	visto[r * 16 + c] = true
	while #pila > 0 do
		local p = table.remove(pila)
		table.insert(piedras, p)
		for _, d in ipairs(ORTO) do
			local rr, cc = p[1] + d[1], p[2] + d[2]
			if rr >= 1 and rr <= 9 and cc >= 1 and cc <= 9 then
				local k = rr * 16 + cc
				local v = b[rr][cc]
				if v == nil then
					if not libres[k] then
						libres[k] = true
						nLibres += 1
					end
				elseif v == s and not visto[k] then
					visto[k] = true
					table.insert(pila, { rr, cc })
				end
			end
		end
	end
	return piedras, nLibres
end
J.grupo = grupo
function go.nuevo(state)
	state.capturas = { 0, 0 }
	state.pasadas = 0
end
local function goVale(state, r, c)
	local b = state.board
	if b[r][c] ~= nil then
		return false
	end
	if state.ko and state.ko[1] == r and state.ko[2] == c then
		return false
	end
	local s = state.turn
	for _, d in ipairs(ORTO) do
		local rr, cc = r + d[1], c + d[2]
		if rr >= 1 and rr <= 9 and cc >= 1 and cc <= 9 then
			local v = b[rr][cc]
			if v == nil then
				return true
			end
			local _, libres = grupo(b, rr, cc)
			if v == s and libres > 1 then
				return true
			elseif v ~= s and libres == 1 then
				return true
			end
		end
	end
	return false
end
function go.legal(state)
	local out = {}
	for r = 1, 9 do
		for c = 1, 9 do
			if goVale(state, r, c) then
				table.insert(out, { r = r, c = c })
			end
		end
	end
	table.insert(out, { pasar = true })
	return out
end
function go.aplicar(state, m)
	if m.pasar then
		state.pasadas += 1
		state.ko = nil
		state.paso = state.turn
		return
	end
	state.pasadas = 0
	state.paso = nil
	local b = state.board
	local s = state.turn
	b[m.r][m.c] = s
	local comidas = {}
	for _, d in ipairs(ORTO) do
		local rr, cc = m.r + d[1], m.c + d[2]
		if rr >= 1 and rr <= 9 and cc >= 1 and cc <= 9 and b[rr][cc] == otro(s) then
			local piedras, libres = grupo(b, rr, cc)
			if libres == 0 then
				for _, p in ipairs(piedras) do
					if b[p[1]][p[2]] then
						b[p[1]][p[2]] = nil
						table.insert(comidas, p)
					end
				end
			end
		end
	end
	state.capturas[s] += #comidas
	state.comidas = comidas
	state.ko = nil
	if #comidas == 1 then
		local propias, libres = grupo(b, m.r, m.c)
		if #propias == 1 and libres == 1 then
			state.ko = { comidas[1][1], comidas[1][2] }
		end
	end
	state.last = { r = m.r, c = m.c }
end
-- Puntos de cada uno: piedras + vacíos que solo tocan sus piedras.
function J.puntosGo(b, komi)
	local p = { 0, komi and 0 or 0 }
	local visto = {}
	for r = 1, 9 do
		for c = 1, 9 do
			local v = b[r][c]
			if v then
				p[v] += 1
			elseif not visto[r * 16 + c] then
				local zona, toca = 0, {}
				local pila = { { r, c } }
				visto[r * 16 + c] = true
				while #pila > 0 do
					local q = table.remove(pila)
					zona += 1
					for _, d in ipairs(ORTO) do
						local rr, cc = q[1] + d[1], q[2] + d[2]
						if rr >= 1 and rr <= 9 and cc >= 1 and cc <= 9 then
							local w = b[rr][cc]
							if w then
								toca[w] = true
							elseif not visto[rr * 16 + cc] then
								visto[rr * 16 + cc] = true
								table.insert(pila, { rr, cc })
							end
						end
					end
				end
				if toca[1] and not toca[2] then
					p[1] += zona
				elseif toca[2] and not toca[1] then
					p[2] += zona
				end
			end
		end
	end
	p[2] += komi or 0
	return p
end
local function textoPuntos(x)
	if x == math.floor(x) then
		return tostring(math.floor(x))
	end
	return string.format("%.1f", x):gsub("%.", ",")
end
function go.fin(state)
	if state.pasadas >= 2 or state.plies >= 260 then
		local p = J.puntosGo(state.board, go.komi)
		return { winner = p[1] > p[2] and 1 or 2, why = "negras " .. textoPuntos(p[1]) .. " · blancas " .. textoPuntos(p[2]) }
	end
	return nil
end
function go.info(state)
	local t = string.format("Capturas: negras %d · blancas %d", state.capturas[1], state.capturas[2])
	if state.pasadas == 1 then
		t ..= "   ·   " .. (state.paso == 1 and "Negras" or "Blancas") .. " pasó"
	end
	return t
end
-- ¿Rellenaría su propio ojo? (todo alrededor suyo o borde)
local function esOjo(b, r, c, s)
	for _, d in ipairs(ORTO) do
		local rr, cc = r + d[1], c + d[2]
		if rr >= 1 and rr <= 9 and cc >= 1 and cc <= 9 and b[rr][cc] ~= s then
			return false
		end
	end
	return true
end
function go.bot(state, rng)
	local me = state.turn
	local p = J.puntosGo(state.board, go.komi)
	local voy = (me == 1 and p[1] > p[2]) or (me == 2 and p[2] > p[1])
	-- si el otro pasó y voy ganando, paso también
	if state.pasadas == 1 and voy and state.plies > 30 then
		return { pasar = true }
	end
	local best, bestV = nil, -math.huge
	for _, m in ipairs(go.legal(state)) do
		if not m.pasar and not esOjo(state.board, m.r, m.c, me) then
			local s = copia(state)
			go.aplicar(s, m)
			local piedras, libres = grupo(s.board, m.r, m.c)
			local v = #s.comidas * 12 + math.min(libres, 4) * 0.8 + rng:NextNumber(0, 2.2)
			if libres == 1 then
				v -= 12
			end
			-- salvar a un grupo propio en atari
			for _, d in ipairs(ORTO) do
				local rr, cc = m.r + d[1], m.c + d[2]
				if rr >= 1 and rr <= 9 and cc >= 1 and cc <= 9 then
					local w = state.board[rr][cc]
					if w == me then
						local _, l0 = grupo(state.board, rr, cc)
						if l0 == 1 and libres > 1 then
							v += 9
						end
					elseif w == otro(me) and s.board[rr][cc] == w then
						local _, l1 = grupo(s.board, rr, cc)
						if l1 == 1 then
							v += 3
						end
					end
				end
			end
			-- ni en el borde de primeras
			if state.plies < 12 and (m.r == 1 or m.r == 9 or m.c == 1 or m.c == 9) then
				v -= 3
			end
			local _ = piedras
			if v > bestV then
				best, bestV = m, v
			end
		end
	end
	if not best or (bestV < -5 and state.plies > 60) then
		return { pasar = true }
	end
	return best
end

----------------------------------------------------------------------
-- MANCALA (Kalah: 6 hoyos con 4 semillas y un granero cada uno)
----------------------------------------------------------------------
--[[
	Fila 1 = el jugador 1 (hoyos en las columnas 2-7, granero en la 8, a su
	derecha); fila 2 = el jugador 2 (granero en la columna 1). Se siembra en
	sentido contrario a las agujas: por tu fila hacia tu granero y luego por
	la del otro. Si la última cae en tu granero, repites; si cae en un hoyo
	tuyo vacío, te llevas también lo del hoyo de enfrente.
]]
local mancala = def({
	id = "mancala",
	name = "Mancala",
	rows = 2,
	cols = 8,
	turnTime = 40,
	tipo = "poner",
	celda = 1.15,
	puntos = true,
	valida = function(r, c)
		return not ((r == 2 and c == 8) or (r == 1 and c == 1))
	end,
	colores = { { 214, 170, 92 }, { 150, 196, 210 } },
	nombres = { "abajo", "arriba" },
	tablero = { fondo = { 92, 60, 38 }, a = { 132, 92, 60 } },
	ficha = "semillas",
	ayuda = "Siembra de una en una hacia tu granero. Si acabas en él, repites; en un hoyo tuyo vacío, robas el de enfrente.",
})
local CICLO = {}
for c = 2, 7 do
	table.insert(CICLO, { 1, c })
end
table.insert(CICLO, { 1, 8 })
for c = 7, 2, -1 do
	table.insert(CICLO, { 2, c })
end
table.insert(CICLO, { 2, 1 })
J.CICLO_MANCALA = CICLO
local GRANERO = { { 1, 8 }, { 2, 1 } }
function mancala.nuevo(state)
	for c = 2, 7 do
		state.board[1][c] = 4
		state.board[2][c] = 4
	end
	state.board[1][8] = 0
	state.board[2][1] = 0
end
function mancala.legal(state)
	local out = {}
	local r = state.turn
	for c = 2, 7 do
		if (state.board[r][c] or 0) > 0 then
			table.insert(out, { r = r, c = c })
		end
	end
	return out
end
local function indiceCiclo(r, c)
	for i, p in ipairs(CICLO) do
		if p[1] == r and p[2] == c then
			return i
		end
	end
	return nil
end
function mancala.aplicar(state, m)
	local b = state.board
	local s = state.turn
	local n = b[m.r][m.c]
	b[m.r][m.c] = 0
	local i = indiceCiclo(m.r, m.c)
	local suyo = GRANERO[otro(s)]
	local ultimo
	while n > 0 do
		i = i % #CICLO + 1
		local p = CICLO[i]
		if not (p[1] == suyo[1] and p[2] == suyo[2]) then
			b[p[1]][p[2]] += 1
			n -= 1
			ultimo = p
		end
	end
	state.last = { r = m.r, c = m.c }
	local otraVez = false
	local mio = GRANERO[s]
	if ultimo[1] == mio[1] and ultimo[2] == mio[2] then
		otraVez = true
	elseif ultimo[1] == s and b[ultimo[1]][ultimo[2]] == 1 then
		local frente = b[otro(s)][ultimo[2]]
		if frente > 0 then
			b[mio[1]][mio[2]] += frente + 1
			b[otro(s)][ultimo[2]] = 0
			b[ultimo[1]][ultimo[2]] = 0
		end
	end
	-- si un lado se queda sin semillas, cada uno se lleva las suyas
	local vacio = { true, true }
	for r = 1, 2 do
		for c = 2, 7 do
			if b[r][c] > 0 then
				vacio[r] = false
			end
		end
	end
	if vacio[1] or vacio[2] then
		for r = 1, 2 do
			for c = 2, 7 do
				b[GRANERO[r][1]][GRANERO[r][2]] += b[r][c]
				b[r][c] = 0
			end
		end
		state.acabado = true
	end
	if otraVez and not state.acabado then
		return false
	end
	return true
end
function mancala.fin(state)
	if state.acabado then
		local a, b = state.board[1][8], state.board[2][1]
		return { winner = a > b and 1 or b > a and 2 or 0, why = string.format("%d a %d", math.max(a, b), math.min(a, b)) }
	end
	return nil
end
function mancala.evaluar(state, side)
	local b = state.board
	local v = b[GRANERO[side][1]][GRANERO[side][2]] - b[GRANERO[otro(side)][1]][GRANERO[otro(side)][2]]
	return v
end
mancala.profundidad = 4

----------------------------------------------------------------------
-- NIM (1-3-5-7 palitos; quien se lleva el último, pierde)
----------------------------------------------------------------------
local nim = def({
	id = "nim",
	name = "Nim",
	rows = 4,
	cols = 7,
	turnTime = 30,
	tipo = "poner",
	celda = 1.1,
	valida = function(r, c)
		return math.abs(c - 4) <= r - 1
	end,
	colores = { { 214, 170, 92 }, { 214, 170, 92 } },
	nombres = { "primero", "segundo" },
	tablero = { fondo = { 72, 50, 34 }, a = { 110, 78, 52 } },
	ficha = "palito",
	ayuda = "Toca un palito: te llevas ese y los de su derecha en esa fila. Quien se lleva el último, pierde.",
})
function nim.nuevo(state)
	for r = 1, 4 do
		for c = 1, 7 do
			if nim.valida(r, c) then
				state.board[r][c] = 1
			end
		end
	end
end
function nim.legal(state)
	local out = {}
	for r = 1, 4 do
		for c = 1, 7 do
			if state.board[r][c] == 1 then
				table.insert(out, { r = r, c = c })
			end
		end
	end
	return out
end
function nim.aplicar(state, m)
	for c = m.c, 7 do
		state.board[m.r][c] = nil
	end
	state.last = { r = m.r, c = m.c }
end
function nim.fin(state)
	if #nim.legal(state) == 0 then
		-- el turno ya pasó: quien juega ahora NO se llevó el último
		return { winner = state.turn, why = "se llevó el último palito" }
	end
	return nil
end
local function montones(b)
	local m = {}
	for r = 1, 4 do
		local n = 0
		for c = 1, 7 do
			if b[r][c] == 1 then
				n += 1
			end
		end
		m[r] = n
	end
	return m
end
-- ¿Pierde quien tenga que mover aquí? (Nim "misère")
local function pierdeQuienMueve(m)
	local x, grandes, unos = 0, 0, 0
	for _, n in ipairs(m) do
		x = bit32.bxor(x, n)
		if n > 1 then
			grandes += 1
		elseif n == 1 then
			unos += 1
		end
	end
	if grandes == 0 then
		return unos % 2 == 1
	end
	return x == 0
end
J.pierdeQuienMueve = pierdeQuienMueve
function nim.bot(state, rng)
	local legal = nim.legal(state)
	-- a veces se despista (si no, nunca se le gana)
	if rng:NextNumber() < 0.25 then
		return legal[rng:NextInteger(1, #legal)]
	end
	local m = montones(state.board)
	for r = 1, 4 do
		for quedan = 0, m[r] - 1 do
			local m2 = table.clone(m)
			m2[r] = quedan
			local total = 0
			for _, n in ipairs(m2) do
				total += n
			end
			if total > 0 and pierdeQuienMueve(m2) then
				-- quitar desde el palito quedan+1 (contando desde la izquierda)
				local c0 = 4 - (r - 1)
				return { r = r, c = c0 + quedan }
			end
		end
	end
	return legal[rng:NextInteger(1, #legal)]
end

----------------------------------------------------------------------
-- ZORRO Y GANSOS (cruz de 7x7)
----------------------------------------------------------------------
local zorro = def({
	id = "zorro",
	name = "Zorro y gansos",
	rows = 7,
	cols = 7,
	turnTime = 45,
	tipo = "mover",
	celda = 1.05,
	valida = function(r, c)
		return not ((r <= 2 or r >= 6) and (c <= 2 or c >= 6))
	end,
	colores = { { 240, 234, 220 }, { 210, 108, 46 } },
	nombres = { "gansos", "zorro" },
	tablero = { fondo = { 92, 66, 46 }, a = { 168, 186, 120 }, lineas = true },
	-- (18/11/2026) un zorro de verdad (orejas y hocico) y gansos, no "rey" y peones
	ficha = function(v)
		return v == 2 and "zorro" or "ganso"
	end,
	ayuda = "Los gansos avanzan y encierran al zorro; el zorro salta sobre ellos para comérselos (con 8 gana).",
})
function zorro.nuevo(state)
	local b = state.board
	for c = 3, 5 do
		b[1][c] = 1
		b[2][c] = 1
	end
	for c = 1, 7 do
		b[3][c] = 1
	end
	b[5][4] = 2
	state.comidos = 0
end
local function saltosZorro(state, r, c)
	local out = {}
	local b = state.board
	for _, d in ipairs(ORTO) do
		local r1, c1, r2, c2 = r + d[1], c + d[2], r + 2 * d[1], c + 2 * d[2]
		if valida(zorro, r2, c2) and b[r1][c1] == 1 and b[r2][c2] == nil then
			table.insert(out, { fr = r, fc = c, tr = r2, tc = c2 })
		end
	end
	return out
end
function zorro.legal(state)
	local b = state.board
	local out = {}
	if state.chain then
		return saltosZorro(state, state.chain.r, state.chain.c)
	end
	for r = 1, 7 do
		for c = 1, 7 do
			if b[r][c] == state.turn then
				if state.turn == 2 then
					for _, m in ipairs(saltosZorro(state, r, c)) do
						table.insert(out, m)
					end
				end
				for _, d in ipairs(ORTO) do
					-- los gansos no vuelven atrás
					if not (state.turn == 1 and d[1] < 0) then
						local rr, cc = r + d[1], c + d[2]
						if valida(zorro, rr, cc) and b[rr][cc] == nil then
							table.insert(out, { fr = r, fc = c, tr = rr, tc = cc })
						end
					end
				end
			end
		end
	end
	return out
end
function zorro.aplicar(state, m)
	local b = state.board
	b[m.tr][m.tc] = b[m.fr][m.fc]
	b[m.fr][m.fc] = nil
	state.last = { r = m.tr, c = m.tc, fr = m.fr, fc = m.fc }
	state.chain = nil
	if math.abs(m.tr - m.fr) + math.abs(m.tc - m.fc) == 2 then
		b[(m.tr + m.fr) / 2][(m.tc + m.fc) / 2] = nil
		state.comidos += 1
		if state.comidos < 8 and #saltosZorro(state, m.tr, m.tc) > 0 then
			state.chain = { r = m.tr, c = m.tc }
			return false
		end
	end
	return true
end
function zorro.fin(state)
	if state.comidos >= 8 then
		return { winner = 2, why = "se comió 8 gansos" }
	end
	if #zorro.legal(state) == 0 then
		if state.turn == 2 then
			return { winner = 1, why = "zorro encerrado" }
		end
		return { winner = 2, why = "los gansos no pueden mover" }
	end
	return nil
end
function zorro.evaluar(state, side)
	-- desde los gansos: menos salidas del zorro y gansos vivos
	local fr, fc
	for r = 1, 7 do
		for c = 1, 7 do
			if state.board[r][c] == 2 then
				fr, fc = r, c
			end
		end
	end
	local salidas = 0
	if fr then
		for _, d in ipairs(ORTO) do
			local rr, cc = fr + d[1], fc + d[2]
			if valida(zorro, rr, cc) and state.board[rr][cc] == nil then
				salidas += 1
			end
		end
		salidas += #saltosZorro(state, fr, fc) * 3
	end
	local v = (13 - state.comidos) * 10 - salidas * 4
	return side == 1 and v or -v
end
zorro.profundidad = 3

----------------------------------------------------------------------
-- HASAMI SHOGI (9x9)
----------------------------------------------------------------------
local hasami = def({
	id = "hasami",
	name = "Hasami shogi",
	rows = 9,
	cols = 9,
	turnTime = 45,
	tipo = "mover",
	celda = 0.82,
	colores = { { 232, 212, 172 }, { 92, 60, 40 } },
	nombres = { "claras", "oscuras" },
	tablero = { fondo = { 92, 66, 46 }, a = { 226, 196, 140 } },
	ficha = "peon",
	ayuda = "Mueve en línea recta como la torre. Encierra fichas del otro entre dos tuyas para quitarlas: gana quien quite cinco.",
})
function hasami.nuevo(state)
	for c = 1, 9 do
		state.board[1][c] = 1
		state.board[9][c] = 2
	end
	state.capturas = { 0, 0 }
end
function hasami.legal(state)
	local out = {}
	for r = 1, 9 do
		for c = 1, 9 do
			if state.board[r][c] == state.turn then
				for _, m in ipairs(torre(hasami, state.board, r, c)) do
					table.insert(out, m)
				end
			end
		end
	end
	return out
end
-- Quitar las del otro encerradas en línea entre (r, c) y otra mía.
local function encerrar(def, b, r, c, s, puedeComer)
	local comidas = {}
	for _, d in ipairs(ORTO) do
		local linea = {}
		local rr, cc = r + d[1], c + d[2]
		while valida(def, rr, cc) and b[rr][cc] ~= nil and dueno(b[rr][cc]) == otro(s) do
			table.insert(linea, { rr, cc })
			rr += d[1]
			cc += d[2]
		end
		if #linea > 0 and valida(def, rr, cc) and b[rr][cc] ~= nil and dueno(b[rr][cc]) == s then
			for _, p in ipairs(linea) do
				if not puedeComer or puedeComer(p[1], p[2]) then
					b[p[1]][p[2]] = nil
					table.insert(comidas, p)
				end
			end
		end
	end
	return comidas
end
function hasami.aplicar(state, m)
	local b = state.board
	b[m.tr][m.tc] = b[m.fr][m.fc]
	b[m.fr][m.fc] = nil
	state.last = { r = m.tr, c = m.tc, fr = m.fr, fc = m.fc }
	local comidas = encerrar(hasami, b, m.tr, m.tc, state.turn)
	state.capturas[state.turn] += #comidas
	state.comidas = comidas
end
function hasami.fin(state)
	for s = 1, 2 do
		if state.capturas[s] >= 5 then
			return { winner = s, why = "quitó cinco" }
		end
	end
	if #hasami.legal(state) == 0 then
		return { winner = otro(state.turn), why = "sin jugadas" }
	end
	return nil
end
function hasami.info(state)
	return string.format("Quitadas: claras %d · oscuras %d (gana quien llegue a 5)", state.capturas[1], state.capturas[2])
end
function hasami.evaluar(state, side)
	return (state.capturas[side] - state.capturas[otro(side)]) * 10
end
-- (medido: a 2 tardaba hasta 1 s por jugada; a 1, nada)
hasami.profundidad = 1

----------------------------------------------------------------------
-- AVANCE (Breakthrough, 8x8)
----------------------------------------------------------------------
local avance = def({
	id = "avance",
	name = "Avance",
	rows = 8,
	cols = 8,
	turnTime = 45,
	tipo = "mover",
	celda = 0.9,
	colores = { { 232, 212, 172 }, { 92, 60, 40 } },
	nombres = { "claras", "oscuras" },
	tablero = { fondo = { 92, 66, 46 }, a = { 246, 232, 204 }, b = { 150, 112, 78 } },
	ficha = "peon",
	ayuda = "Avanza una casilla (recto o en diagonal); comes solo en diagonal. Gana quien llegue a la última fila.",
})
function avance.nuevo(state)
	for c = 1, 8 do
		state.board[1][c], state.board[2][c] = 1, 1
		state.board[7][c], state.board[8][c] = 2, 2
	end
end
function avance.legal(state)
	local out = {}
	local b = state.board
	local s = state.turn
	local dir = s == 1 and 1 or -1
	for r = 1, 8 do
		for c = 1, 8 do
			if b[r][c] == s then
				local rr = r + dir
				if rr >= 1 and rr <= 8 then
					for dc = -1, 1 do
						local cc = c + dc
						if cc >= 1 and cc <= 8 then
							local v = b[rr][cc]
							if v == nil or (dc ~= 0 and v == otro(s)) then
								table.insert(out, { fr = r, fc = c, tr = rr, tc = cc })
							end
						end
					end
				end
			end
		end
	end
	return out
end
function avance.aplicar(state, m)
	local b = state.board
	b[m.tr][m.tc] = b[m.fr][m.fc]
	b[m.fr][m.fc] = nil
	state.last = { r = m.tr, c = m.tc, fr = m.fr, fc = m.fc }
end
function avance.fin(state)
	local b = state.board
	for c = 1, 8 do
		if b[8][c] == 1 then
			return { winner = 1, why = "llegó al final" }
		end
		if b[1][c] == 2 then
			return { winner = 2, why = "llegó al final" }
		end
	end
	if cuenta(avance, b, otro(state.turn)) == 0 or #avance.legal(state) == 0 then
		return { winner = otro(state.turn), why = "sin fichas" }
	end
	return nil
end
function avance.evaluar(state, side)
	local v = 0
	for r = 1, 8 do
		for c = 1, 8 do
			local x = state.board[r][c]
			if x then
				local avanzado = x == 1 and (r - 1) or (8 - r)
				local w = 10 + avanzado * avanzado * 0.6
				v += (x == side) and w or -w
			end
		end
	end
	return v
end
avance.profundidad = 2

----------------------------------------------------------------------
-- CLOBBER (5x6)
----------------------------------------------------------------------
local clobber = def({
	id = "clobber",
	name = "Clobber",
	rows = 5,
	cols = 6,
	turnTime = 40,
	tipo = "mover",
	celda = 1.15,
	colores = { NEGRA, BLANCA },
	nombres = { "negras", "blancas" },
	tablero = { fondo = { 72, 50, 34 }, a = { 210, 186, 140 }, b = { 186, 160, 116 } },
	ayuda = "Mueve una piedra encima de una del otro que tenga al lado (y la quitas). Quien no pueda mover, pierde.",
})
function clobber.nuevo(state)
	for r = 1, 5 do
		for c = 1, 6 do
			state.board[r][c] = (r + c) % 2 == 0 and 1 or 2
		end
	end
end
function clobber.legal(state)
	local out = {}
	local b = state.board
	for r = 1, 5 do
		for c = 1, 6 do
			if b[r][c] == state.turn then
				for _, d in ipairs(ORTO) do
					local rr, cc = r + d[1], c + d[2]
					if valida(clobber, rr, cc) and b[rr][cc] == otro(state.turn) then
						table.insert(out, { fr = r, fc = c, tr = rr, tc = cc })
					end
				end
			end
		end
	end
	return out
end
function clobber.aplicar(state, m)
	state.board[m.tr][m.tc] = state.board[m.fr][m.fc]
	state.board[m.fr][m.fc] = nil
	state.last = { r = m.tr, c = m.tc, fr = m.fr, fc = m.fc }
end
function clobber.fin(state)
	if #clobber.legal(state) == 0 then
		return { winner = otro(state.turn), why = "sin jugadas" }
	end
	return nil
end
function clobber.evaluar(state, side)
	local s = copia(state)
	s.turn = side
	local a = #clobber.legal(s)
	s.turn = otro(side)
	return a - #clobber.legal(s)
end
clobber.profundidad = 2

----------------------------------------------------------------------
-- KONANE (6x6)
----------------------------------------------------------------------
local konane = def({
	id = "konane",
	name = "Konane",
	rows = 6,
	cols = 6,
	turnTime = 40,
	tipo = "mover",
	celda = 1.1,
	colores = { NEGRA, BLANCA },
	nombres = { "negras", "blancas" },
	tablero = { fondo = { 60, 54, 50 }, a = { 120, 112, 104 }, b = { 104, 96, 90 } },
	ayuda = "Salta en línea recta sobre piedras del otro (una o varias seguidas) y quítalas. Quien no pueda saltar, pierde.",
})
function konane.nuevo(state)
	for r = 1, 6 do
		for c = 1, 6 do
			state.board[r][c] = (r + c) % 2 == 0 and 1 or 2
		end
	end
	-- se empieza con dos huecos en el centro
	state.board[3][3] = nil
	state.board[3][4] = nil
end
function konane.legal(state)
	local out = {}
	local b = state.board
	for r = 1, 6 do
		for c = 1, 6 do
			if b[r][c] == state.turn then
				for _, d in ipairs(ORTO) do
					local rr, cc = r, c
					while true do
						local r1, c1, r2, c2 = rr + d[1], cc + d[2], rr + 2 * d[1], cc + 2 * d[2]
						if valida(konane, r2, c2) and b[r1][c1] == otro(state.turn) and b[r2][c2] == nil then
							table.insert(out, { fr = r, fc = c, tr = r2, tc = c2 })
							rr, cc = r2, c2
						else
							break
						end
					end
				end
			end
		end
	end
	return out
end
function konane.aplicar(state, m)
	local b = state.board
	local dr, dc = math.sign(m.tr - m.fr), math.sign(m.tc - m.fc)
	local rr, cc = m.fr, m.fc
	while rr ~= m.tr or cc ~= m.tc do
		rr += dr
		cc += dc
		if b[rr][cc] == otro(state.turn) then
			b[rr][cc] = nil
		end
	end
	b[m.tr][m.tc] = state.turn
	b[m.fr][m.fc] = nil
	state.last = { r = m.tr, c = m.tc, fr = m.fr, fc = m.fc }
end

function konane.fin(state)
	if #konane.legal(state) == 0 then
		return { winner = otro(state.turn), why = "sin saltos" }
	end
	return nil
end
function konane.evaluar(state, side)
	local s = copia(state)
	s.turn = side
	local a = #konane.legal(s)
	s.turn = otro(side)
	return a - #konane.legal(s)
end
konane.profundidad = 2

----------------------------------------------------------------------
-- ALQUERQUE (5x5, con diagonales en la mitad de los puntos)
----------------------------------------------------------------------
local alquerque = def({
	id = "alquerque",
	name = "Alquerque",
	rows = 5,
	cols = 5,
	turnTime = 45,
	tipo = "mover",
	celda = 1.35,
	colores = { { 232, 212, 172 }, { 92, 60, 40 } },
	nombres = { "claras", "oscuras" },
	tablero = { fondo = { 186, 150, 104 }, a = { 214, 184, 140 }, lineas = true, diagonales = true },
	ficha = "peon",
	ayuda = "Muévete por las líneas a un punto libre (nunca hacia atrás). Comer saltando es obligatorio y se encadena.",
	maxPlies = 200,
})
local function lineasDe(r, c)
	if (r + c) % 2 == 0 then
		return OCHO
	end
	return ORTO
end
J.lineasAlquerque = lineasDe
function alquerque.nuevo(state)
	local b = state.board
	for c = 1, 5 do
		b[1][c], b[2][c] = 1, 1
		b[4][c], b[5][c] = 2, 2
	end
	b[3][4], b[3][5] = 1, 1
	b[3][1], b[3][2] = 2, 2
end
local function comidasAlq(state, r, c)
	local out = {}
	local b = state.board
	for _, d in ipairs(lineasDe(r, c)) do
		local r1, c1, r2, c2 = r + d[1], c + d[2], r + 2 * d[1], c + 2 * d[2]
		if valida(alquerque, r2, c2) and b[r1][c1] == otro(state.turn) and b[r2][c2] == nil then
			table.insert(out, { fr = r, fc = c, tr = r2, tc = c2 })
		end
	end
	return out
end
function alquerque.legal(state)
	local b = state.board
	if state.chain then
		return comidasAlq(state, state.chain.r, state.chain.c)
	end
	local comer, pasos = {}, {}
	local adelante = state.turn == 1 and 1 or -1
	for r = 1, 5 do
		for c = 1, 5 do
			if b[r][c] == state.turn then
				for _, m in ipairs(comidasAlq(state, r, c)) do
					table.insert(comer, m)
				end
				for _, d in ipairs(lineasDe(r, c)) do
					if d[1] ~= -adelante then
						local rr, cc = r + d[1], c + d[2]
						if valida(alquerque, rr, cc) and b[rr][cc] == nil then
							table.insert(pasos, { fr = r, fc = c, tr = rr, tc = cc })
						end
					end
				end
			end
		end
	end
	return #comer > 0 and comer or pasos
end
function alquerque.aplicar(state, m)
	local b = state.board
	b[m.tr][m.tc] = b[m.fr][m.fc]
	b[m.fr][m.fc] = nil
	state.last = { r = m.tr, c = m.tc, fr = m.fr, fc = m.fc }
	state.chain = nil
	if math.max(math.abs(m.tr - m.fr), math.abs(m.tc - m.fc)) == 2 then
		b[(m.tr + m.fr) / 2][(m.tc + m.fc) / 2] = nil
		if #comidasAlq(state, m.tr, m.tc) > 0 then
			state.chain = { r = m.tr, c = m.tc }
			return false
		end
	end
	return true
end
function alquerque.fin(state)
	if cuenta(alquerque, state.board, otro(state.turn)) == 0 and cuenta(alquerque, state.board, state.turn) > 0 then
		return { winner = state.turn, why = "sin fichas" }
	end
	if #alquerque.legal(state) == 0 then
		return { winner = otro(state.turn), why = "sin jugadas" }
	end
	return nil
end
function alquerque.evaluar(state, side)
	return (cuenta(alquerque, state.board, side) - cuenta(alquerque, state.board, otro(side))) * 10
end
alquerque.profundidad = 2

----------------------------------------------------------------------
-- TABLUT (ajedrez vikingo, 9x9)
----------------------------------------------------------------------
--[[
	Los atacantes (1, oscuros, 16) mueven primero. Los defensores (2, claros,
	8) protegen al rey (3), en el trono del centro. Todos mueven como la
	torre; en el trono solo se para el rey (y nadie lo cruza). Se captura
	encerrando una ficha entre dos tuyas (o una tuya y el trono vacío). El
	rey cae si lo rodean por los cuatro lados (o tres y el trono). Si el rey
	llega a un borde, ganan los defensores.
]]
local tablut = def({
	id = "tablut",
	name = "Tablut",
	rows = 9,
	cols = 9,
	turnTime = 50,
	tipo = "mover",
	celda = 0.82,
	colores = { { 70, 58, 52 }, { 232, 212, 172 } },
	nombres = { "atacantes", "defensores" },
	tablero = { fondo = { 92, 66, 46 }, a = { 214, 190, 150 }, especiales = { { 5, 5 } }, bordes = true },
	ficha = function(v)
		return v == 3 and "rey" or "peon"
	end,
	ayuda = "Defensores: lleva al rey a un borde. Atacantes: rodéalo por los cuatro lados. Captura encerrando entre dos.",
	maxPlies = 240,
})
local function esTrono(r, c)
	return r == 5 and c == 5
end
function tablut.nuevo(state)
	local b = state.board
	for _, p in ipairs({
		{ 1, 4 }, { 1, 5 }, { 1, 6 }, { 2, 5 }, { 9, 4 }, { 9, 5 }, { 9, 6 }, { 8, 5 },
		{ 4, 1 }, { 5, 1 }, { 6, 1 }, { 5, 2 }, { 4, 9 }, { 5, 9 }, { 6, 9 }, { 5, 8 },
	}) do
		b[p[1]][p[2]] = 1
	end
	for _, p in ipairs({ { 5, 3 }, { 5, 4 }, { 5, 6 }, { 5, 7 }, { 3, 5 }, { 4, 5 }, { 6, 5 }, { 7, 5 } }) do
		b[p[1]][p[2]] = 2
	end
	b[5][5] = 3
end
function tablut.legal(state)
	local out = {}
	local b = state.board
	for r = 1, 9 do
		for c = 1, 9 do
			local v = b[r][c]
			if v and dueno(v) == state.turn then
				local rey = v == 3
				for _, d in ipairs(ORTO) do
					local rr, cc = r + d[1], c + d[2]
					while rr >= 1 and rr <= 9 and cc >= 1 and cc <= 9 and b[rr][cc] == nil do
						if esTrono(rr, cc) and not rey then
							break
						end
						table.insert(out, { fr = r, fc = c, tr = rr, tc = cc })
						rr += d[1]
						cc += d[2]
					end
				end
			end
		end
	end
	return out
end
local function hostil(b, r, c, s)
	-- ¿Ayuda a capturar al lado `s`? (una ficha suya o el trono vacío)
	if r < 1 or r > 9 or c < 1 or c > 9 then
		return false
	end
	local v = b[r][c]
	if v == nil then
		return esTrono(r, c)
	end
	return dueno(v) == s
end
local function reyEn(b)
	for r = 1, 9 do
		for c = 1, 9 do
			if b[r][c] == 3 then
				return r, c
			end
		end
	end
	return nil
end
function tablut.aplicar(state, m)
	local b = state.board
	local s = state.turn
	b[m.tr][m.tc] = b[m.fr][m.fc]
	b[m.fr][m.fc] = nil
	state.last = { r = m.tr, c = m.tc, fr = m.fr, fc = m.fc }
	for _, d in ipairs(ORTO) do
		local r1, c1 = m.tr + d[1], m.tc + d[2]
		if r1 >= 1 and r1 <= 9 and c1 >= 1 and c1 <= 9 then
			local v = b[r1][c1]
			if v and v ~= 3 and dueno(v) == otro(s) and hostil(b, r1 + d[1], c1 + d[2], s) then
				b[r1][c1] = nil
			end
		end
	end
	if s == 1 then
		local kr, kc = reyEn(b)
		if kr then
			local cerco = 0
			for _, d in ipairs(ORTO) do
				if hostil(b, kr + d[1], kc + d[2], 1) then
					cerco += 1
				end
			end
			if cerco == 4 then
				b[kr][kc] = nil
				state.reyCaido = true
			end
		end
	end
end
function tablut.fin(state)
	if state.reyCaido then
		return { winner = 1, why = "rey rodeado" }
	end
	local kr, kc = reyEn(state.board)
	if kr and (kr == 1 or kr == 9 or kc == 1 or kc == 9) then
		return { winner = 2, why = "el rey escapó" }
	end
	if #tablut.legal(state) == 0 then
		return { winner = otro(state.turn), why = "sin jugadas" }
	end
	return nil
end
function tablut.evaluar(state, side)
	local b = state.board
	local atac, def_ = cuenta(tablut, b, 1), cuenta(tablut, b, 2)
	local v = def_ * 2 - atac
	local kr, kc = reyEn(b)
	if kr then
		-- caminos libres del rey a un borde
		local libres = 0
		for _, d in ipairs(ORTO) do
			local rr, cc = kr + d[1], kc + d[2]
			local ok = true
			while rr >= 1 and rr <= 9 and cc >= 1 and cc <= 9 do
				if b[rr][cc] ~= nil then
					ok = false
					break
				end
				rr += d[1]
				cc += d[2]
			end
			if ok then
				libres += 1
			end
		end
		v += libres * 12
		for _, d in ipairs(ORTO) do
			if hostil(b, kr + d[1], kc + d[2], 1) then
				v -= 3
			end
		end
	end
	return side == 2 and v or -v
end
tablut.profundidad = 1

----------------------------------------------------------------------
-- ATAXX (7x7)
----------------------------------------------------------------------
local ataxx = def({
	id = "ataxx",
	name = "Ataxx",
	rows = 7,
	cols = 7,
	turnTime = 45,
	tipo = "mover",
	celda = 1,
	-- (19/11/2026) las gemas de Grok: verdes y moradas
	colores = { { 72, 160, 96 }, { 130, 84, 170 } },
	nombres = { "verdes", "moradas" },
	tablero = { fondo = { 60, 54, 50 }, a = { 190, 180, 166 }, b = { 168, 158, 146 } },
	ayuda = "A una casilla te clonas; a dos, saltas. Las del otro que queden a tu lado se vuelven tuyas.",
	maxPlies = 250,
})
function ataxx.nuevo(state)
	local b = state.board
	b[1][1], b[7][7] = 1, 1
	b[1][7], b[7][1] = 2, 2
end
local function ataxxMovs(b, s)
	local out = {}
	for r = 1, 7 do
		for c = 1, 7 do
			if b[r][c] == s then
				for dr = -2, 2 do
					for dc = -2, 2 do
						local rr, cc = r + dr, c + dc
						if (dr ~= 0 or dc ~= 0) and rr >= 1 and rr <= 7 and cc >= 1 and cc <= 7 and b[rr][cc] == nil then
							table.insert(out, { fr = r, fc = c, tr = rr, tc = cc })
						end
					end
				end
			end
		end
	end
	return out
end
function ataxx.legal(state)
	return ataxxMovs(state.board, state.turn)
end
function ataxx.aplicar(state, m)
	local b = state.board
	local s = state.turn
	local salto = math.max(math.abs(m.tr - m.fr), math.abs(m.tc - m.fc)) == 2
	b[m.tr][m.tc] = s
	if salto then
		b[m.fr][m.fc] = nil
	end
	local volteadas = {}
	for _, d in ipairs(OCHO) do
		local rr, cc = m.tr + d[1], m.tc + d[2]
		if rr >= 1 and rr <= 7 and cc >= 1 and cc <= 7 and b[rr][cc] == otro(s) then
			b[rr][cc] = s
			table.insert(volteadas, { rr, cc })
		end
	end
	state.flipped = volteadas
	state.last = { r = m.tr, c = m.tc, fr = salto and m.fr or nil, fc = salto and m.fc or nil }
	-- si el otro no puede mover y tú sí, vuelves a mover
	if #ataxxMovs(b, otro(s)) == 0 and #ataxxMovs(b, s) > 0 and cuenta(ataxx, b, otro(s)) > 0 then
		return false
	end
	return true
end
function ataxx.fin(state)
	local b = state.board
	local a, c = cuenta(ataxx, b, 1), cuenta(ataxx, b, 2)
	if a == 0 or c == 0 or #ataxx.legal(state) == 0 then
		return { winner = a > c and 1 or c > a and 2 or 0, why = string.format("%d a %d", math.max(a, c), math.min(a, c)) }
	end
	return nil
end
function ataxx.evaluar(state, side)
	return cuenta(ataxx, state.board, side) - cuenta(ataxx, state.board, otro(side))
end
function ataxx.info(state)
	return string.format("Verdes %d · Moradas %d", cuenta(ataxx, state.board, 1), cuenta(ataxx, state.board, 2))
end
ataxx.profundidad = 1

----------------------------------------------------------------------
-- SERPIENTES Y ESCALERAS (10x10)
----------------------------------------------------------------------
local serpientes = def({
	id = "serpientes",
	name = "Serpientes y escaleras",
	rows = 10,
	cols = 10,
	turnTime = 25,
	tipo = "dado",
	celda = 0.82,
	-- (19/11/2026) los peones de Grok: claro y oscuro
	colores = { { 236, 222, 196 }, { 74, 54, 40 } },
	nombres = { "claro", "oscuro" },
	tablero = { fondo = { 92, 66, 46 }, a = { 239, 227, 200 }, b = { 222, 204, 168 } },
	ficha = "ficha",
	ayuda = "Tira el dado y avanza. Las escaleras suben, las serpientes bajan. Hay que caer justo en la 100.",
})
serpientes.ESCALERAS = { [4] = 14, [9] = 31, [21] = 42, [28] = 84, [51] = 67, [72] = 91, [80] = 99 }
serpientes.SERPIENTES = { [17] = 7, [54] = 34, [62] = 19, [64] = 60, [87] = 36, [93] = 73, [95] = 75, [98] = 79 }
-- La casilla (r, c) del número n (1-100), en zigzag desde abajo a la izquierda.
function J.casillaDe(n)
	local r = math.floor((n - 1) / 10) + 1
	local k = (n - 1) % 10
	local c = (r % 2 == 1) and (k + 1) or (10 - k)
	return r, c
end
function J.numeroDe(r, c)
	local k = (r % 2 == 1) and (c - 1) or (10 - c)
	return (r - 1) * 10 + k + 1
end
local function ponerFichas(state)
	local b = state.board
	for r = 1, 10 do
		for c = 1, 10 do
			b[r][c] = nil
		end
	end
	for s = 1, 2 do
		local n = state.pos[s]
		if n >= 1 then
			local r, c = J.casillaDe(n)
			b[r][c] = (b[r][c] and b[r][c] ~= s) and 3 or s
		end
	end
end
function serpientes.nuevo(state)
	state.pos = { 0, 0 }
	state.semilla = math.floor((os.clock() * 7919) % 2147483) + 17
end
function serpientes.legal(_state)
	return { { tirar = true } }
end
function serpientes.aplicar(state, _m)
	state.semilla = (state.semilla * 48271) % 2147483647
	local dado = state.semilla % 6 + 1
	local s = state.turn
	local n = state.pos[s] + dado
	if n > 100 then
		n = 200 - n
	end
	state.salto = nil
	if serpientes.ESCALERAS[n] then
		state.salto = "subió por una escalera"
		n = serpientes.ESCALERAS[n]
	elseif serpientes.SERPIENTES[n] then
		state.salto = "bajó por una serpiente"
		n = serpientes.SERPIENTES[n]
	end
	state.pos[s] = n
	state.dado = dado
	state.quien = s
	ponerFichas(state)
	local r, c = J.casillaDe(n)
	state.last = { r = r, c = c }
end
function serpientes.fin(state)
	for s = 1, 2 do
		if state.pos[s] == 100 then
			return { winner = s, why = "llegó a la 100" }
		end
	end
	return nil
end
function serpientes.bot(_state, _rng)
	return { tirar = true }
end
function serpientes.info(state)
	if not state.dado then
		return "Rojo en la casilla 0 · Azul en la casilla 0"
	end
	local t = string.format("%s sacó un %d%s   ·   rojo %d · azul %d", state.quien == 1 and "Rojo" or "Azul", state.dado,
		state.salto and (" y " .. state.salto) or "", state.pos[1], state.pos[2])
	return t
end

----------------------------------------------------------------------
-- La máquina para los que no traen la suya: minimax con poda
----------------------------------------------------------------------

-- Hacer una jugada (como BoardGames.apply: cuenta la media jugada y pasa
-- el turno salvo que el juego diga que repite).
function J.aplicar(d, state, m)
	local sigue = d.aplicar(state, m)
	state.plies += 1
	if sigue ~= false then
		state.turn = otro(state.turn)
	end
end

local function minimax(d, st, prof, alfa, beta, lado)
	local res = d.fin(st)
	if res then
		if res.winner == lado then
			return 100000 + prof
		elseif res.winner == 0 then
			return 0
		end
		return -100000 - prof
	end
	if prof == 0 then
		return d.evaluar(st, lado)
	end
	local movs = d.legal(st)
	if #movs == 0 then
		return d.evaluar(st, lado)
	end
	if st.turn == lado then
		local v = -math.huge
		for _, m in ipairs(movs) do
			local s = copia(st)
			J.aplicar(d, s, m)
			v = math.max(v, minimax(d, s, prof - 1, alfa, beta, lado))
			alfa = math.max(alfa, v)
			if alfa >= beta then
				break
			end
		end
		return v
	else
		local v = math.huge
		for _, m in ipairs(movs) do
			local s = copia(st)
			J.aplicar(d, s, m)
			v = math.min(v, minimax(d, s, prof - 1, alfa, beta, lado))
			beta = math.min(beta, v)
			if alfa >= beta then
				break
			end
		end
		return v
	end
end

function J.bot(state, rng)
	local d = DEFS[state.game]
	if d.bot then
		return d.bot(state, rng)
	end
	local movs = d.legal(state)
	if #movs == 0 then
		return nil
	end
	local lado = state.turn
	local best, bestV = movs[1], -math.huge
	for _, m in ipairs(movs) do
		local s = copia(state)
		J.aplicar(d, s, m)
		local v = minimax(d, s, (d.profundidad or 2) - 1, -math.huge, math.huge, lado) + rng:NextNumber(0, 0.9)
		if v > bestV then
			best, bestV = m, v
		end
	end
	return best
end

----------------------------------------------------------------------
-- Cómo se ve cada ficha (lo usan la mesa y la pantalla)
----------------------------------------------------------------------
--[[
	J.ver(id, v) -> { lado = 1|2|nil, forma = "piedra" | "peon" | "rey" |
	"palito" | "semillas" | "ficha" | "marca", n = semillas, dos = ambas
	fichas (serpientes) }
]]
function J.ver(id, v)
	local d = DEFS[id]
	if v == nil then
		return nil
	end
	if d.ficha == "semillas" then
		return { forma = "semillas", n = v }
	end
	if id == "serpientes" and v == 3 then
		return { forma = "ficha", dos = true }
	end
	local forma = d.ficha
	if type(forma) == "function" then
		forma = forma(v)
	end
	return { lado = dueno(v), forma = forma or "piedra", rey = v == 3 }
end

-- Qué tono tiene la casilla (r, c): "a", "b", "e" (especial) o nil (no hay).
function J.casilla(id, r, c)
	local d = DEFS[id]
	if not valida(d, r, c) then
		return nil
	end
	local t = d.tablero
	if t.especiales then
		for _, e in ipairs(t.especiales) do
			if e[1] == r and e[2] == c then
				return "e"
			end
		end
	end
	if t.bordes and (r == 1 or r == d.rows or c == 1 or c == d.cols) then
		return "e"
	end
	if t.b and (r + c) % 2 == 0 then
		return "b"
	end
	return "a"
end

return J
