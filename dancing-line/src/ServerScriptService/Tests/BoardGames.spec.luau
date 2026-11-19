-- BoardGames: las reglas de los juegos de mesa del club.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local BoardGames = require(Modules:WaitForChild("BoardGames"))

local function playAll(state, moves)
	for _, m in ipairs(moves) do
		local ok, why = BoardGames.play(state, m)
		assert(ok, "jugada no valida: " .. BoardGames.key(m) .. " " .. tostring(why))
	end
	return state
end

-- Cuantas posiciones hay a `depth` medias jugadas (la prueba clasica).
local function perft(state, depth)
	if depth == 0 then
		return 1
	end
	local n = 0
	for _, m in ipairs(BoardGames.legal(state)) do
		local s = BoardGames.clone(state)
		BoardGames.apply(s, m)
		n += perft(s, depth - 1)
	end
	return n
end

local function sq(name)
	-- "e2" -> fila 2, columna 5
	return tonumber(name:sub(2, 2)), string.byte(name:sub(1, 1)) - 96
end
local function mv(from, to)
	local fr, fc = sq(from)
	local tr, tc = sq(to)
	return { fr = fr, fc = fc, tr = tr, tc = tc }
end

return function(t)
	t.test("tres en raya: gana la linea y el lleno es tablas", function()
		local s = playAll(BoardGames.new("tres"), { { r = 1, c = 1 }, { r = 2, c = 1 }, { r = 1, c = 2 }, { r = 2, c = 2 }, { r = 1, c = 3 } })
		t.eq(s.over.winner, 1)
		t.eq(#BoardGames.legal(s), 0, "acabado, sin jugadas")
		local d = playAll(BoardGames.new("tres"), {
			{ r = 1, c = 1 }, { r = 1, c = 2 }, { r = 1, c = 3 },
			{ r = 2, c = 2 }, { r = 2, c = 1 }, { r = 2, c = 3 },
			{ r = 3, c = 2 }, { r = 3, c = 1 }, { r = 3, c = 3 },
		})
		t.eq(d.over.winner, 0)
		local x = BoardGames.new("tres")
		BoardGames.play(x, { r = 1, c = 1 })
		t.no(BoardGames.play(x, { r = 1, c = 1 }), "casilla ocupada")
		t.no(BoardGames.play(x, { r = 9, c = 1 }), "fuera")
		t.no(BoardGames.play(x, "hola"), "basura")
	end)

	t.test("4 en linea: las fichas caen, la columna llena no vale y gana en vertical", function()
		local s = BoardGames.new("cuatro")
		for _ = 1, 3 do
			BoardGames.play(s, { c = 1 })
			BoardGames.play(s, { c = 2 })
		end
		t.eq(s.board[3][1], 1)
		t.eq(s.board[3][2], 2)
		BoardGames.play(s, { c = 1 })
		t.eq(s.over.winner, 1)
		local f = BoardGames.new("cuatro")
		for _ = 1, 6 do
			BoardGames.play(f, { c = 4 })
		end
		t.no(BoardGames.play(f, { c = 4 }), "columna llena")
		-- Diagonal.
		local d = playAll(BoardGames.new("cuatro"), {
			{ c = 1 }, { c = 2 }, { c = 2 }, { c = 3 }, { c = 3 }, { c = 4 }, { c = 3 }, { c = 4 }, { c = 4 }, { c = 7 }, { c = 4 },
		})
		t.eq(d.over and d.over.winner, 1, "diagonal")
	end)

	t.test("damas: empiezan con 12, comer es obligatorio, se encadena y se corona", function()
		local s = BoardGames.new("damas")
		local count = 0
		for r = 1, 8 do
			for c = 1, 8 do
				if s.board[r][c] then
					count += 1
				end
			end
		end
		t.eq(count, 24)
		t.eq(#BoardGames.legal(s), 7)
		-- Un tablero a mano: blanca en (3,3), negras en (4,4) y (6,6).
		local m = BoardGames.new("damas")
		for r = 1, 8 do
			m.board[r] = {}
		end
		m.board[3][3] = { s = 1 }
		m.board[4][4] = { s = 2 }
		m.board[6][6] = { s = 2 }
		m.board[8][2] = { s = 2 }
		local legal = BoardGames.legal(m)
		t.eq(#legal, 1, "solo comer")
		t.ok(legal[1].capture)
		BoardGames.play(m, legal[1])
		t.eq(m.turn, 1, "sigue comiendo: el mismo turno")
		t.ok(m.chain ~= nil)
		BoardGames.play(m, BoardGames.legal(m)[1])
		t.eq(m.board[7][7].s, 1)
		t.eq(m.turn, 2)
		-- Coronar.
		local k = BoardGames.new("damas")
		for r = 1, 8 do
			k.board[r] = {}
		end
		k.board[7][3] = { s = 1 }
		k.board[1][7] = { s = 2 }
		BoardGames.play(k, { fr = 7, fc = 3, tr = 8, tc = 4 })
		t.ok(k.board[8][4].king, "dama")
	end)

	t.test("ajedrez: 20 jugadas al empezar y el recuento clasico a 3 (8902)", function()
		local s = BoardGames.new("ajedrez")
		t.eq(#BoardGames.legal(s), 20)
		t.eq(perft(s, 2), 400)
		t.eq(perft(s, 3), 8902)
	end)

	t.test("ajedrez: mate del pastor, enroque, al paso y coronar", function()
		local s = playAll(BoardGames.new("ajedrez"), { mv("e2", "e4"), mv("e7", "e5"), mv("f1", "c4"), mv("b8", "c6"), mv("d1", "h5"), mv("g8", "f6"), mv("h5", "f7") })
		t.eq(s.over and s.over.winner, 1)
		t.eq(s.over.why, "jaque mate")
		-- Enroque corto de las blancas.
		local c = playAll(BoardGames.new("ajedrez"), { mv("e2", "e4"), mv("e7", "e5"), mv("g1", "f3"), mv("b8", "c6"), mv("f1", "c4"), mv("g8", "f6"), mv("e1", "g1") })
		t.eq(c.board[1][7].p, "K")
		t.eq(c.board[1][6].p, "R")
		t.eq(c.castle[1].k, false)
		-- Al paso.
		local e = playAll(BoardGames.new("ajedrez"), { mv("e2", "e4"), mv("a7", "a6"), mv("e4", "e5"), mv("d7", "d5"), mv("e5", "d6") })
		t.eq(e.board[5][4], nil, "el peon comido al paso desaparece")
		t.eq(e.board[6][4].p, "P")
		-- Coronar: siempre dama.
		local p = BoardGames.new("ajedrez")
		for r = 1, 8 do
			p.board[r] = {}
		end
		p.board[7][1] = { s = 1, p = "P" }
		p.board[1][5] = { s = 1, p = "K" }
		p.board[8][8] = { s = 2, p = "K" }
		p.castle = { { k = false, q = false }, { k = false, q = false } }
		BoardGames.play(p, mv("a7", "a8"))
		t.eq(p.board[8][1].p, "Q")
		-- No se puede dejar al rey en jaque.
		local j = playAll(BoardGames.new("ajedrez"), { mv("e2", "e4"), mv("f7", "f6"), mv("d1", "h5") })
		t.no(BoardGames.play(j, mv("a7", "a6")), "hay que salir del jaque")
		t.ok(BoardGames.play(j, mv("g7", "g6")))
	end)

	t.test("ajedrez: ahogado es tablas", function()
		local s = BoardGames.new("ajedrez")
		for r = 1, 8 do
			s.board[r] = {}
		end
		s.board[8][8] = { s = 2, p = "K" }
		s.board[6][7] = { s = 1, p = "Q" }
		s.board[1][1] = { s = 1, p = "K" }
		s.castle = { { k = false, q = false }, { k = false, q = false } }
		BoardGames.play(s, mv("a1", "b1"))
		t.eq(s.over and s.over.winner, 0)
		t.eq(s.over.why, "ahogado")
	end)

	t.test("por la red: el tablero va y vuelve igual", function()
		for _, g in ipairs(BoardGames.LIST) do
			local s = BoardGames.new(g.id)
			local m = BoardGames.legal(s)[1]
			BoardGames.play(s, m)
			local text = BoardGames.encode(s)
			t.eq(#text, g.rows * g.cols)
			local back = BoardGames.decode(g.id, text)
			t.eq(BoardGames.encode({ game = g.id, board = back }), text, g.id)
		end
	end)

	t.test("la maquina: siempre juega algo que vale, y en tres y 4 en linea acaba", function()
		local rng = Random.new(3)
		for _, id in ipairs({ "tres", "cuatro" }) do
			local s = BoardGames.new(id)
			local n = 0
			while not s.over and n < 60 do
				local m = BoardGames.bot(s, rng)
				t.ok(BoardGames.play(s, m), id .. " jugada valida")
				n += 1
			end
			t.ok(s.over ~= nil, id .. " acaba")
		end
		for _, id in ipairs({ "damas", "ajedrez" }) do
			local s = BoardGames.new(id)
			for _ = 1, 4 do
				local m = BoardGames.bot(s, rng)
				t.ok(BoardGames.play(s, m), id .. " jugada valida")
			end
		end
		-- En 4 en linea tapa una de tres.
		local b = playAll(BoardGames.new("cuatro"), { { c = 1 }, { c = 7 }, { c = 1 }, { c = 7 }, { c = 1 } })
		t.eq(BoardGames.bot(b, rng).c, 1, "tapa")
		-- Y en ajedrez come la dama que regalan.
		local q = playAll(BoardGames.new("ajedrez"), { mv("e2", "e4"), mv("d7", "d5"), mv("d1", "h5"), mv("g8", "f6"), mv("h5", "d5") })
		local reply = BoardGames.bot(q, rng)
		t.eq(BoardGames.key(reply), BoardGames.key(mv("f6", "d5")), "come la dama")
	end)

	t.test("reversi: empieza con cuatro, voltea y acaba contando", function()
		local s = BoardGames.new("reversi")
		local a, b = BoardGames.reversiCount(s.board)
		t.eq(a + b, 4)
		local moves = BoardGames.legal(s)
		t.eq(#moves, 4, "cuatro aperturas")
		t.ok(BoardGames.play(s, moves[1]))
		local a2, b2 = BoardGames.reversiCount(s.board)
		t.eq(a2, 4, "una puesta y una volteada")
		t.eq(b2, 1)
		t.no((BoardGames.play(s, { r = 1, c = 1 })), "donde no voltea, no vale")
		-- dos máquinas hasta el final: siempre acaba y el tablero cuadra
		local rng = Random.new(5)
		local g = BoardGames.new("reversi")
		for _ = 1, 80 do
			if g.over then
				break
			end
			local m = BoardGames.bot(g, rng)
			t.ok(m ~= nil, "la máquina siempre tiene jugada si no acabó")
			BoardGames.play(g, m)
		end
		t.ok(g.over ~= nil, "acaba")
		local x, y = BoardGames.reversiCount(g.board)
		t.eq(g.over.winner, x > y and 1 or (y > x and 2 or 0))
		t.eq(BoardGames.decode("reversi", BoardGames.encode(g))[4][4], g.board[4][4])
	end)
end
