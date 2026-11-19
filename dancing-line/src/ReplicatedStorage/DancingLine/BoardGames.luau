--[[
	LOS JUEGOS DE MESA DEL CLUB (07/10/2026): las reglas, sin nada de
	Roblox (se prueban en Lune). Los juega el servidor (BoardService) y el
	cliente solo los pinta (BoardGamesUI).

	  tres     TRES EN RAYA (3x3).
	  cuatro   4 EN LINEA (7 columnas x 6 filas; la ficha cae).
	  damas    DAMAS (8x8, reglas sencillas: las fichas avanzan en
	           diagonal, comer es obligatorio y se encadena; al llegar al
	           final se coronan y la dama va y come hacia los dos lados,
	           de una en una).
	  ajedrez  AJEDREZ completo: enroque, al paso, coronar (siempre dama),
	           jaque, jaque mate y tablas por ahogado, por solo reyes o por
	           cincuenta jugadas sin comer ni mover peon.

	El estado: { game, board[r][c], turn (1|2), plies, ... }. La fila 1 es
	la del jugador 1 (las blancas en ajedrez; la de abajo en 4 en linea).
	Una jugada es una tabla: tres {r,c}; cuatro {c}; damas y ajedrez
	{fr,fc,tr,tc}. play() solo acepta jugadas de legal(): lo que mande un
	cliente se compara con la lista, nunca se aplica tal cual.

	Por la red el tablero va como texto (encode/decode): una tabla con
	huecos no viaja bien.
]]

local BoardGames = {}

BoardGames.LIST = {
	{ id = "ajedrez", name = "Ajedrez", icon = "♞", rows = 8, cols = 8, turnTime = 120 },
	{ id = "damas", name = "Damas", icon = "⛀", rows = 8, cols = 8, turnTime = 60 },
	{ id = "cuatro", name = "4 en línea", icon = "🔴", rows = 6, cols = 7, turnTime = 45 },
	{ id = "tres", name = "Tres en raya", icon = "⭕", rows = 3, cols = 3, turnTime = 30 },
	-- (18/11/2026) el club remodelado: REVERSI (Otelo). Pones una ficha que
	-- encierre fichas del otro en línea recta y se vuelven tuyas; si no
	-- puedes poner, pasas solo; acaba cuando nadie puede y gana quien tenga más.
	{ id = "reversi", name = "Reversi", icon = "●", rows = 8, cols = 8, turnTime = 45 },
}
-- (18/11/2026) los QUINCE juegos nuevos de la Galería (JuegosMesa): cada
-- uno trae sus reglas; aquí solo se listan y se reparten las llamadas.
local J = require(script.Parent:WaitForChild("JuegosMesa"))
BoardGames.J = J
for _, d in ipairs(J.ORDEN) do
	table.insert(BoardGames.LIST, { id = d.id, name = d.name, icon = "", rows = d.rows, cols = d.cols, turnTime = d.turnTime, extra = true })
end
BoardGames.BY_ID = {}
for _, g in ipairs(BoardGames.LIST) do
	BoardGames.BY_ID[g.id] = g
end

-- Tablas a las 300 medias jugadas (para que nada dure para siempre).
BoardGames.MAX_PLIES = 300

local function other(side)
	return 3 - side
end

local function emptyBoard(rows, cols)
	local b = {}
	for r = 1, rows do
		b[r] = {}
	end
	return b
end

local function copyBoard(b)
	local out = {}
	for r, row in pairs(b) do
		out[r] = table.clone(row)
	end
	return out
end

local function inside(state, r, c)
	local g = BoardGames.BY_ID[state.game]
	return r >= 1 and r <= g.rows and c >= 1 and c <= g.cols
end

----------------------------------------------------------------------
-- TRES EN RAYA y 4 EN LINEA (celdas 0/1/2 -> nil/1/2)
----------------------------------------------------------------------

-- Cuantas iguales seguidas pasan por (r, c) en la direccion (dr, dc).
local function run(board, rows, cols, r, c, dr, dc, side)
	local n = 0
	local rr, cc = r + dr, c + dc
	while rr >= 1 and rr <= rows and cc >= 1 and cc <= cols and board[rr][cc] == side do
		n += 1
		rr += dr
		cc += dc
	end
	return n
end

local function lineAt(board, rows, cols, r, c, need)
	local side = board[r][c]
	if not side then
		return false
	end
	for _, d in ipairs({ { 0, 1 }, { 1, 0 }, { 1, 1 }, { 1, -1 } }) do
		if 1 + run(board, rows, cols, r, c, d[1], d[2], side) + run(board, rows, cols, r, c, -d[1], -d[2], side) >= need then
			return true
		end
	end
	return false
end

----------------------------------------------------------------------
-- REVERSI (celdas 0/1/2 -> nil/1/2): las que se voltean al poner en (r, c)
local DIRS8 = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } }
local function reversiFlips(board, r, c, side)
	if board[r][c] ~= nil then
		return {}
	end
	local out = {}
	for _, d in ipairs(DIRS8) do
		local line = {}
		local rr, cc = r + d[1], c + d[2]
		while rr >= 1 and rr <= 8 and cc >= 1 and cc <= 8 and board[rr][cc] ~= nil and board[rr][cc] ~= side do
			table.insert(line, { rr, cc })
			rr += d[1]
			cc += d[2]
		end
		if #line > 0 and rr >= 1 and rr <= 8 and cc >= 1 and cc <= 8 and board[rr][cc] == side then
			for _, x in ipairs(line) do
				table.insert(out, x)
			end
		end
	end
	return out
end
local function reversiMoves(board, side)
	local out = {}
	for r = 1, 8 do
		for c = 1, 8 do
			if board[r][c] == nil and #reversiFlips(board, r, c, side) > 0 then
				table.insert(out, { r = r, c = c })
			end
		end
	end
	return out
end
BoardGames.reversiFlips = reversiFlips
function BoardGames.reversiCount(board)
	local a, b = 0, 0
	for r = 1, 8 do
		for c = 1, 8 do
			if board[r][c] == 1 then
				a += 1
			elseif board[r][c] == 2 then
				b += 1
			end
		end
	end
	return a, b
end

-- DAMAS: celda = { s = lado, king = bool }
----------------------------------------------------------------------

local function checkersSteps(piece)
	local fwd = piece.s == 1 and 1 or -1
	if piece.king then
		return { { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } }
	end
	return { { fwd, 1 }, { fwd, -1 } }
end

local function checkersCaptures(state, r, c)
	local piece = state.board[r][c]
	local out = {}
	for _, d in ipairs(checkersSteps(piece)) do
		local mr, mc, tr, tc = r + d[1], c + d[2], r + 2 * d[1], c + 2 * d[2]
		if inside(state, tr, tc) then
			local mid = state.board[mr][mc]
			if mid and mid.s ~= piece.s and not state.board[tr][tc] then
				table.insert(out, { fr = r, fc = c, tr = tr, tc = tc, capture = true })
			end
		end
	end
	return out
end

local function checkersLegal(state)
	local side = state.turn
	if state.chain then
		return checkersCaptures(state, state.chain.r, state.chain.c)
	end
	local captures, steps = {}, {}
	for r = 1, 8 do
		for c = 1, 8 do
			local piece = state.board[r][c]
			if piece and piece.s == side then
				for _, m in ipairs(checkersCaptures(state, r, c)) do
					table.insert(captures, m)
				end
				for _, d in ipairs(checkersSteps(piece)) do
					local tr, tc = r + d[1], c + d[2]
					if inside(state, tr, tc) and not state.board[tr][tc] then
						table.insert(steps, { fr = r, fc = c, tr = tr, tc = tc })
					end
				end
			end
		end
	end
	return #captures > 0 and captures or steps
end

local function checkersApply(state, m)
	local b = state.board
	local piece = b[m.fr][m.fc]
	b[m.fr][m.fc] = nil
	b[m.tr][m.tc] = piece
	local promoted = false
	if m.capture then
		b[(m.fr + m.tr) // 2][(m.fc + m.tc) // 2] = nil
	end
	local last = piece.s == 1 and 8 or 1
	if not piece.king and m.tr == last then
		b[m.tr][m.tc] = { s = piece.s, king = true }
		promoted = true
	end
	-- Si comio y puede seguir comiendo con la misma, sigue (salvo si corono).
	if m.capture and not promoted then
		state.chain = { r = m.tr, c = m.tc }
		if #checkersCaptures(state, m.tr, m.tc) > 0 then
			return false -- no cambia el turno
		end
	end
	state.chain = nil
	return true
end

----------------------------------------------------------------------
-- AJEDREZ: celda = { s = lado, p = "P"|"N"|"B"|"R"|"Q"|"K" }
----------------------------------------------------------------------

local KNIGHT = { { 1, 2 }, { 2, 1 }, { 2, -1 }, { 1, -2 }, { -1, -2 }, { -2, -1 }, { -2, 1 }, { -1, 2 } }
local DIAG = { { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } }
local ORTHO = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
local ALL = { { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 }, { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
BoardGames.VALUE = { P = 1, N = 3, B = 3.2, R = 5, Q = 9, K = 0 }

local function on(r, c)
	return r >= 1 and r <= 8 and c >= 1 and c <= 8
end

-- Si (r, c) lo ataca alguna pieza de `by`.
local function attacked(b, r, c, by)
	local dir = by == 1 and 1 or -1
	for _, dc in ipairs({ -1, 1 }) do
		local pr, pc = r - dir, c + dc
		if on(pr, pc) then
			local p = b[pr][pc]
			if p and p.s == by and p.p == "P" then
				return true
			end
		end
	end
	for _, d in ipairs(KNIGHT) do
		local nr, nc = r + d[1], c + d[2]
		if on(nr, nc) then
			local p = b[nr][nc]
			if p and p.s == by and p.p == "N" then
				return true
			end
		end
	end
	for _, d in ipairs(ALL) do
		local nr, nc = r + d[1], c + d[2]
		local first = true
		while on(nr, nc) do
			local p = b[nr][nc]
			if p then
				if p.s == by then
					local diag = d[1] ~= 0 and d[2] ~= 0
					if p.p == "Q" or (diag and p.p == "B") or (not diag and p.p == "R") or (first and p.p == "K") then
						return true
					end
				end
				break
			end
			first = false
			nr += d[1]
			nc += d[2]
		end
	end
	return false
end
BoardGames.attacked = attacked

local function kingOf(b, side)
	for r = 1, 8 do
		for c = 1, 8 do
			local p = b[r][c]
			if p and p.s == side and p.p == "K" then
				return r, c
			end
		end
	end
	return nil
end

function BoardGames.inCheck(state, side)
	local r, c = kingOf(state.board, side)
	return r ~= nil and attacked(state.board, r, c, other(side))
end

local function chessPseudo(state, side)
	local b = state.board
	local out = {}
	local function add(fr, fc, tr, tc, extra)
		local m = { fr = fr, fc = fc, tr = tr, tc = tc }
		for k, v in pairs(extra or {}) do
			m[k] = v
		end
		table.insert(out, m)
	end
	local dir = side == 1 and 1 or -1
	local startRow = side == 1 and 2 or 7
	for r = 1, 8 do
		for c = 1, 8 do
			local p = b[r][c]
			if p and p.s == side then
				if p.p == "P" then
					local r1 = r + dir
					if on(r1, c) and not b[r1][c] then
						add(r, c, r1, c)
						local r2 = r + 2 * dir
						if r == startRow and not b[r2][c] then
							add(r, c, r2, c, { double = true })
						end
					end
					for _, dc in ipairs({ -1, 1 }) do
						local tc = c + dc
						if on(r1, tc) then
							local t = b[r1][tc]
							if t and t.s ~= side then
								add(r, c, r1, tc)
							elseif state.ep and state.ep.r == r1 and state.ep.c == tc then
								add(r, c, r1, tc, { enPassant = true })
							end
						end
					end
				elseif p.p == "N" or p.p == "K" then
					for _, d in ipairs(p.p == "N" and KNIGHT or ALL) do
						local tr, tc = r + d[1], c + d[2]
						if on(tr, tc) and (not b[tr][tc] or b[tr][tc].s ~= side) then
							add(r, c, tr, tc)
						end
					end
				else
					local dirs = p.p == "B" and DIAG or p.p == "R" and ORTHO or ALL
					for _, d in ipairs(dirs) do
						local tr, tc = r + d[1], c + d[2]
						while on(tr, tc) do
							local t = b[tr][tc]
							if t then
								if t.s ~= side then
									add(r, c, tr, tc)
								end
								break
							end
							add(r, c, tr, tc)
							tr += d[1]
							tc += d[2]
						end
					end
				end
			end
		end
	end
	-- Enroques: el rey y la torre sin mover, el camino libre y sin pasar
	-- por casillas atacadas (ni estar en jaque).
	local home = side == 1 and 1 or 8
	local rights = state.castle[side]
	local king = b[home][5]
	if king and king.p == "K" and king.s == side and not attacked(b, home, 5, other(side)) then
		if rights.k and b[home][8] and b[home][8].p == "R" and b[home][8].s == side
			and not b[home][6] and not b[home][7]
			and not attacked(b, home, 6, other(side)) and not attacked(b, home, 7, other(side)) then
			add(home, 5, home, 7, { castle = "k" })
		end
		if rights.q and b[home][1] and b[home][1].p == "R" and b[home][1].s == side
			and not b[home][2] and not b[home][3] and not b[home][4]
			and not attacked(b, home, 4, other(side)) and not attacked(b, home, 3, other(side)) then
			add(home, 5, home, 3, { castle = "q" })
		end
	end
	return out
end

-- Mueve en un tablero (copia o no); devuelve la pieza comida (o nil).
local function chessMove(b, m)
	local p = b[m.fr][m.fc]
	local taken = b[m.tr][m.tc]
	b[m.fr][m.fc] = nil
	if m.enPassant then
		taken = b[m.fr][m.tc]
		b[m.fr][m.tc] = nil
	end
	if p.p == "P" and (m.tr == 8 or m.tr == 1) then
		p = { s = p.s, p = "Q" }
	end
	b[m.tr][m.tc] = p
	if m.castle == "k" then
		b[m.tr][6], b[m.tr][8] = b[m.tr][8], nil
	elseif m.castle == "q" then
		b[m.tr][4], b[m.tr][1] = b[m.tr][1], nil
	end
	return taken
end

-- Las legales: cada pseudolegal se prueba en el mismo tablero (se hace y
-- se deshace, sin copiar: es lo que mas veces corre la maquina).
local function chessLegal(state)
	local side = state.turn
	local b = state.board
	local out = {}
	local kingR, kingC = kingOf(b, side)
	if not kingR then
		return out
	end
	for _, m in ipairs(chessPseudo(state, side)) do
		local p = b[m.fr][m.fc]
		local taken = b[m.tr][m.tc]
		b[m.fr][m.fc] = nil
		b[m.tr][m.tc] = p
		local epTaken = nil
		if m.enPassant then
			epTaken = b[m.fr][m.tc]
			b[m.fr][m.tc] = nil
		end
		local rookFrom, rookTo = nil, nil
		if m.castle then
			rookFrom, rookTo = m.castle == "k" and 8 or 1, m.castle == "k" and 6 or 4
			b[m.tr][rookTo], b[m.tr][rookFrom] = b[m.tr][rookFrom], nil
		end
		local kr, kc = kingR, kingC
		if p.p == "K" then
			kr, kc = m.tr, m.tc
		end
		if not attacked(b, kr, kc, other(side)) then
			table.insert(out, m)
		end
		if rookFrom then
			b[m.tr][rookFrom], b[m.tr][rookTo] = b[m.tr][rookTo], nil
		end
		if m.enPassant then
			b[m.fr][m.tc] = epTaken
		end
		b[m.tr][m.tc] = taken
		b[m.fr][m.fc] = p
	end
	return out
end

local function chessApply(state, m)
	local b = state.board
	local p = b[m.fr][m.fc]
	local taken = chessMove(b, m)
	-- Derechos de enroque: se pierden al mover el rey o la torre, o si
	-- se comen la torre.
	if p.p == "K" then
		state.castle[p.s] = { k = false, q = false }
	end
	local function rookGone(r, c)
		for s = 1, 2 do
			local home = s == 1 and 1 or 8
			if r == home and c == 8 then
				state.castle[s].k = false
			elseif r == home and c == 1 then
				state.castle[s].q = false
			end
		end
	end
	rookGone(m.fr, m.fc)
	rookGone(m.tr, m.tc)
	state.ep = m.double and { r = (m.fr + m.tr) // 2, c = m.fc } or nil
	state.quiet = (p.p == "P" or taken) and 0 or (state.quiet or 0) + 1
	return true
end

----------------------------------------------------------------------
-- Lo comun
----------------------------------------------------------------------

function BoardGames.new(id, first)
	local g = BoardGames.BY_ID[id]
	assert(g, "juego desconocido")
	local state = { game = id, board = emptyBoard(g.rows, g.cols), turn = first or 1, plies = 0 }
	if J.DEFS[id] then
		J.DEFS[id].nuevo(state)
		return state
	end
	if id == "damas" then
		for r = 1, 8 do
			for c = 1, 8 do
				if (r + c) % 2 == 0 then
					if r <= 3 then
						state.board[r][c] = { s = 1 }
					elseif r >= 6 then
						state.board[r][c] = { s = 2 }
					end
				end
			end
		end
	elseif id == "ajedrez" then
		local back = { "R", "N", "B", "Q", "K", "B", "N", "R" }
		for c = 1, 8 do
			state.board[1][c] = { s = 1, p = back[c] }
			state.board[2][c] = { s = 1, p = "P" }
			state.board[7][c] = { s = 2, p = "P" }
			state.board[8][c] = { s = 2, p = back[c] }
		end
		state.turn = 1 -- en ajedrez siempre empiezan las blancas
		state.castle = { { k = true, q = true }, { k = true, q = true } }
		state.quiet = 0
	elseif id == "reversi" then
		state.board[4][4], state.board[5][5] = 2, 2
		state.board[4][5], state.board[5][4] = 1, 1
	end
	return state
end

-- Las jugadas que puede hacer quien tiene el turno.
function BoardGames.legal(state)
	if state.over then
		return {}
	end
	local g = BoardGames.BY_ID[state.game]
	if J.DEFS[state.game] then
		return J.DEFS[state.game].legal(state)
	end
	if state.game == "tres" then
		local out = {}
		for r = 1, 3 do
			for c = 1, 3 do
				if not state.board[r][c] then
					table.insert(out, { r = r, c = c })
				end
			end
		end
		return out
	elseif state.game == "cuatro" then
		local out = {}
		for c = 1, g.cols do
			if not state.board[g.rows][c] then
				table.insert(out, { c = c })
			end
		end
		return out
	elseif state.game == "damas" then
		return checkersLegal(state)
	elseif state.game == "reversi" then
		return reversiMoves(state.board, state.turn)
	else
		return chessLegal(state)
	end
end

-- La llave de una jugada, para comparar lo que manda el cliente.
function BoardGames.key(move)
	if typeof(move) ~= "table" then
		return ""
	end
	local function n(v)
		return typeof(v) == "number" and tostring(math.floor(v)) or "?"
	end
	if move.pasar then
		return "pasar"
	elseif move.tirar then
		return "tirar"
	end
	if move.fr then
		return n(move.fr) .. "," .. n(move.fc) .. ">" .. n(move.tr) .. "," .. n(move.tc)
	elseif move.r then
		return n(move.r) .. "," .. n(move.c)
	end
	return "c" .. n(move.c)
end

-- Como acaba (o nil si sigue): { winner = 1|2, why } o { winner = 0, why }.
local function finish(state)
	local g = BoardGames.BY_ID[state.game]
	local d = J.DEFS[state.game]
	if d then
		local res = d.fin(state)
		if res then
			return res
		end
		if state.plies >= (d.maxPlies or BoardGames.MAX_PLIES) then
			return { winner = 0, why = "demasiado largo" }
		end
		return nil
	end
	if state.game == "tres" or state.game == "cuatro" then
		local need = state.game == "tres" and 3 or 4
		if state.last and lineAt(state.board, g.rows, g.cols, state.last.r, state.last.c, need) then
			return { winner = state.board[state.last.r][state.last.c], why = "linea" }
		end
		if #BoardGames.legal(state) == 0 then
			return { winner = 0, why = "lleno" }
		end
	elseif state.game == "damas" then
		if #BoardGames.legal(state) == 0 then
			return { winner = other(state.turn), why = "sin jugadas" }
		end
	elseif state.game == "reversi" then
		-- (apply ya pasa el turno si uno no puede; si ninguno puede, se cuenta)
		if #BoardGames.legal(state) == 0 then
			local a, b = BoardGames.reversiCount(state.board)
			local why = string.format("%d a %d", math.max(a, b), math.min(a, b))
			return { winner = a > b and 1 or (b > a and 2 or 0), why = why }
		end
	else
		if #BoardGames.legal(state) == 0 then
			if BoardGames.inCheck(state, state.turn) then
				return { winner = other(state.turn), why = "jaque mate" }
			end
			return { winner = 0, why = "ahogado" }
		end
		local pieces = 0
		for r = 1, 8 do
			for c = 1, 8 do
				local p = state.board[r][c]
				if p and p.p ~= "K" then
					pieces += 1
				end
			end
		end
		if pieces == 0 then
			return { winner = 0, why = "solo reyes" }
		end
		if (state.quiet or 0) >= 100 then
			return { winner = 0, why = "50 jugadas" }
		end
	end
	if state.plies >= BoardGames.MAX_PLIES then
		return { winner = 0, why = "demasiado largo" }
	end
	return nil
end

--[[
	Jugar. Devuelve true (y el estado cambiado) o false y el motivo. La
	jugada tiene que estar en legal(state).
]]
function BoardGames.play(state, move)
	if state.over then
		return false, "ya acabó"
	end
	local want = BoardGames.key(move)
	local chosen = nil
	for _, m in ipairs(BoardGames.legal(state)) do
		if BoardGames.key(m) == want then
			chosen = m
			break
		end
	end
	if not chosen then
		return false, "esa jugada no vale"
	end
	BoardGames.apply(state, chosen)
	local result = finish(state)
	if result then
		state.over = result
	end
	return true
end

-- Hacer una jugada que ya se sabe legal (sin comprobar ni mirar si acaba:
-- es lo que usa la maquina para pensar deprisa).
function BoardGames.apply(state, chosen)
	if J.DEFS[state.game] then
		J.aplicar(J.DEFS[state.game], state, chosen)
		return
	end
	local nextTurn = true
	if state.game == "tres" then
		state.board[chosen.r][chosen.c] = state.turn
		state.last = { r = chosen.r, c = chosen.c }
	elseif state.game == "cuatro" then
		local r = 1
		while state.board[r][chosen.c] do
			r += 1
		end
		state.board[r][chosen.c] = state.turn
		state.last = { r = r, c = chosen.c }
	elseif state.game == "damas" then
		nextTurn = checkersApply(state, chosen)
		state.last = { r = chosen.tr, c = chosen.tc, fr = chosen.fr, fc = chosen.fc }
	elseif state.game == "reversi" then
		local flips = reversiFlips(state.board, chosen.r, chosen.c, state.turn)
		state.board[chosen.r][chosen.c] = state.turn
		for _, x in ipairs(flips) do
			state.board[x[1]][x[2]] = state.turn
		end
		state.last = { r = chosen.r, c = chosen.c }
		state.flipped = flips
		-- si el otro no puede poner y tú sí, vuelve a ser tu turno (pasa solo)
		local foe = other(state.turn)
		if #reversiMoves(state.board, foe) == 0 and #reversiMoves(state.board, state.turn) > 0 then
			nextTurn = false
			state.passed = foe
		else
			state.passed = nil
		end
	else
		chessApply(state, chosen)
		state.last = { r = chosen.tr, c = chosen.tc, fr = chosen.fr, fc = chosen.fc }
	end
	state.plies += 1
	if nextTurn then
		state.turn = other(state.turn)
	end
end

-- Rendirse (o irse): gana el otro.
function BoardGames.resign(state, side, why)
	if not state.over then
		state.over = { winner = other(side), why = why or "se rindió" }
	end
end

----------------------------------------------------------------------
-- Por la red: el tablero como texto, fila a fila
----------------------------------------------------------------------

local CHESS_CHAR = { P = "p", N = "n", B = "b", R = "r", Q = "q", K = "k" }

function BoardGames.encode(state)
	local g = BoardGames.BY_ID[state.game]
	local out = table.create(g.rows * g.cols)
	local extra = J.DEFS[state.game] ~= nil
	for r = 1, g.rows do
		for c = 1, g.cols do
			local v = state.board[r][c]
			local ch = "."
			if v ~= nil then
				if extra then
					ch = J.ALFA:sub(v + 1, v + 1)
				elseif state.game == "tres" or state.game == "cuatro" or state.game == "reversi" then
					ch = tostring(v)
				elseif state.game == "damas" then
					ch = v.s == 1 and (v.king and "A" or "a") or (v.king and "B" or "b")
				else
					local low = CHESS_CHAR[v.p]
					ch = v.s == 1 and low:upper() or low
				end
			end
			table.insert(out, ch)
		end
	end
	return table.concat(out)
end

-- De texto a celdas para pintar: devuelve board[r][c] como en el estado.
function BoardGames.decode(id, text)
	local g = BoardGames.BY_ID[id]
	local b = emptyBoard(g.rows, g.cols)
	if typeof(text) ~= "string" then
		return b
	end
	local i = 0
	for r = 1, g.rows do
		for c = 1, g.cols do
			i += 1
			local ch = text:sub(i, i)
			if ch ~= "." and ch ~= "" then
				if J.DEFS[id] then
					local k = J.ALFA:find(ch, 1, true)
					b[r][c] = k and (k - 1) or nil
				elseif id == "tres" or id == "cuatro" or id == "reversi" then
					b[r][c] = tonumber(ch)
				elseif id == "damas" then
					b[r][c] = { s = (ch == "a" or ch == "A") and 1 or 2, king = ch == "A" or ch == "B" }
				else
					b[r][c] = { s = ch == ch:upper() and 1 or 2, p = ch:upper() }
				end
			end
		end
	end
	return b
end

----------------------------------------------------------------------
-- La maquina (para jugar sola si no hay nadie)
----------------------------------------------------------------------

local function clone(state)
	local s = table.clone(state)
	s.board = copyBoard(state.board)
	if state.castle then
		s.castle = { table.clone(state.castle[1]), table.clone(state.castle[2]) }
	end
	if state.chain then
		s.chain = table.clone(state.chain)
	end
	return s
end
BoardGames.clone = clone

-- Lo que vale el tablero para `side` (damas y ajedrez).
local function material(state, side)
	local total = 0
	if state.game == "tres" or state.game == "cuatro" then
		return 0
	end
	for r, row in pairs(state.board) do
		for c, v in pairs(row) do
			local value
			if state.game == "damas" then
				value = v.king and 1.7 or 1 + (v.s == 1 and r or 9 - r) * 0.03
			else
				value = BoardGames.VALUE[v.p]
				-- Un poco mejor en el centro.
				if v.p ~= "K" then
					value += (3.5 - math.abs(4.5 - c)) * 0.02 + (3.5 - math.abs(4.5 - r)) * 0.02
				end
			end
			total += v.s == side and value or -value
		end
	end
	return total
end

local function score(state, side)
	if state.over then
		if state.over.winner == side then
			return 1000
		elseif state.over.winner == 0 then
			return 0
		end
		return -1000
	end
	return material(state, side)
end

-- Lo mejor que puede sacar `side` mirando `depth` medias jugadas.
local function search(state, side, depth)
	if depth == 0 or state.over then
		return score(state, side)
	end
	local moves = BoardGames.legal(state)
	if #moves == 0 then
		-- Sin jugadas: en damas pierde quien tiene el turno; en ajedrez,
		-- mate si esta en jaque, y si no, ahogado (tablas).
		if state.game == "ajedrez" and not BoardGames.inCheck(state, state.turn) then
			return 0
		end
		return state.turn == side and -1000 or 1000
	end
	local maximizing = state.turn == side
	local best = maximizing and -math.huge or math.huge
	for _, m in ipairs(moves) do
		local s = clone(state)
		BoardGames.apply(s, m)
		-- En damas, si sigue comiendo, es la misma "jugada": no gasta profundidad.
		local v = search(s, side, (s.turn == state.turn and state.game == "damas") and depth or depth - 1)
		if maximizing then
			best = math.max(best, v)
		else
			best = math.min(best, v)
		end
	end
	return best
end

-- Un texto corto con lo que no se ve en el tablero (capturas, el dado...).
function BoardGames.info(state)
	local d = J.DEFS[state.game]
	return d and d.info and d.info(state) or nil
end

function BoardGames.bot(state, rng)
	if J.DEFS[state.game] then
		return J.bot(state, rng or Random.new())
	end
	local moves = BoardGames.legal(state)
	if #moves == 0 then
		return nil
	end
	local side = state.turn
	local random = function(a, b)
		return rng and rng:NextInteger(a, b) or math.random(a, b)
	end
	if state.game == "tres" then
		-- Ganar, tapar, el centro, una esquina; y un despiste de vez en cuando.
		for pass = 1, 2 do
			for _, m in ipairs(moves) do
				local s = clone(state)
				if pass == 2 then
					s.turn = other(side)
				end
				BoardGames.play(s, m)
				if s.over and s.over.winner == (pass == 1 and side or other(side)) then
					return m
				end
			end
		end
		if random(1, 5) == 1 then
			return moves[random(1, #moves)]
		end
		if not state.board[2][2] then
			return { r = 2, c = 2 }
		end
		local corners = {}
		for _, m in ipairs(moves) do
			if m.r ~= 2 and m.c ~= 2 then
				table.insert(corners, m)
			end
		end
		if #corners > 0 then
			return corners[random(1, #corners)]
		end
		return moves[random(1, #moves)]
	elseif state.game == "cuatro" then
		-- Ganar si se puede; si no, tapar; no regalar; y mejor al centro.
		for _, m in ipairs(moves) do
			local s = clone(state)
			BoardGames.play(s, m)
			if s.over and s.over.winner == side then
				return m
			end
		end
		local foe = clone(state)
		foe.turn = other(side)
		for _, m in ipairs(moves) do
			local s = clone(foe)
			BoardGames.play(s, m)
			if s.over and s.over.winner == other(side) then
				return m
			end
		end
		local good = {}
		for _, m in ipairs(moves) do
			local s = clone(state)
			BoardGames.play(s, m)
			local gives = false
			for _, reply in ipairs(BoardGames.legal(s)) do
				local s2 = clone(s)
				BoardGames.play(s2, reply)
				if s2.over and s2.over.winner == other(side) then
					gives = true
					break
				end
			end
			if not gives then
				local weight = 5 - math.abs(4 - m.c)
				for _ = 1, weight do
					table.insert(good, m)
				end
			end
		end
		if #good > 0 then
			return good[random(1, #good)]
		end
		return moves[random(1, #moves)]
	end
	if state.game == "reversi" then
		-- Esquinas sí; las casillas junto a una esquina vacía, no; y mejor lo
		-- que deja al otro con pocas jugadas. Con un poco de azar.
		local PESO = {
			{ 100, -20, 10, 5, 5, 10, -20, 100 },
			{ -20, -40, -2, -2, -2, -2, -40, -20 },
			{ 10, -2, 2, 1, 1, 2, -2, 10 },
			{ 5, -2, 1, 0, 0, 1, -2, 5 },
			{ 5, -2, 1, 0, 0, 1, -2, 5 },
			{ 10, -2, 2, 1, 1, 2, -2, 10 },
			{ -20, -40, -2, -2, -2, -2, -40, -20 },
			{ 100, -20, 10, 5, 5, 10, -20, 100 },
		}
		local best, bestV = moves[1], -math.huge
		for _, m in ipairs(moves) do
			local s = clone(state)
			BoardGames.apply(s, m)
			local v = PESO[m.r][m.c] + #reversiFlips(state.board, m.r, m.c, side) * 1.5
			v -= #reversiMoves(s.board, other(side)) * 2
			v += (rng and rng:NextNumber(0, 6) or math.random() * 6)
			if v > bestV then
				best, bestV = m, v
			end
		end
		return best
	end
	-- Damas y ajedrez: dos medias jugadas por delante, con un poco de azar
	-- para que no juegue siempre igual.
	local best, bestV = {}, -math.huge
	for _, m in ipairs(moves) do
		local s = clone(state)
		BoardGames.apply(s, m)
		local depth = state.game == "damas" and 2 or 1
		local v = search(s, side, (s.turn == side) and depth + 1 or depth) + (rng and rng:NextNumber(0, 0.3) or math.random() * 0.3)
		if v > bestV + 0.05 then
			best, bestV = { m }, v
		elseif math.abs(v - bestV) <= 0.05 then
			table.insert(best, m)
		end
	end
	return best[random(1, #best)]
end

return BoardGames
