-- Los quince juegos nuevos de la Galería (JuegosMesa, por BoardGames).

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")

return function(t)
	local BG = require(Modules:WaitForChild("BoardGames"))
	local J = BG.J

	t.test("galeria: veinte juegos en la lista, sin repetir", function()
		local visto = {}
		for _, g in ipairs(BG.LIST) do
			t.ok(not visto[g.id], g.id .. " repetido")
			visto[g.id] = true
		end
		t.ok(#BG.LIST == 20, "son " .. #BG.LIST)
	end)

	t.test("galeria: cada juego se juega entero (maquina contra azar) y el texto va y vuelve", function()
		local rng = Random.new(77)
		for _, d in ipairs(J.ORDEN) do
			for partida = 1, 2 do
				local s = BG.new(d.id, partida)
				local n = 0
				while not s.over and n < 400 do
					n += 1
					local legal = BG.legal(s)
					t.ok(#legal > 0, d.id .. ": sin jugadas y sin acabar")
					if #legal == 0 then
						break
					end
					local m
					if s.turn == partida then
						m = BG.bot(s, rng)
					else
						m = legal[rng:NextInteger(1, #legal)]
					end
					local ok, why = BG.play(s, m)
					t.ok(ok, d.id .. ": la jugada no valió (" .. tostring(why) .. ")")
					if not ok then
						break
					end
					local txt = BG.encode(s)
					t.ok(BG.encode({ game = d.id, board = BG.decode(d.id, txt) }) == txt, d.id .. ": encode/decode")
				end
				t.ok(s.over ~= nil, d.id .. ": no acabó")
			end
		end
	end)

	t.test("gomoku: cinco seguidas gana", function()
		local s = BG.new("gomoku")
		for i = 1, 4 do
			BG.play(s, { r = 7, c = i })
			BG.play(s, { r = 1, c = i })
		end
		BG.play(s, { r = 7, c = 5 })
		t.ok(s.over and s.over.winner == 1, "gana el 1")
	end)

	t.test("hex: unir los dos lados gana", function()
		local s = BG.new("hex")
		for r = 1, 9 do
			BG.play(s, { r = r, c = 1 })
			if r < 9 then
				BG.play(s, { r = r, c = 9 })
			end
		end
		t.ok(s.over and s.over.winner == 1, "rojas unen arriba y abajo")
	end)

	t.test("go: capturar una piedra rodeada", function()
		local s = BG.new("go")
		-- negras rodean la blanca de (5,5)
		BG.play(s, { r = 4, c = 5 })
		BG.play(s, { r = 5, c = 5 })
		BG.play(s, { r = 6, c = 5 })
		BG.play(s, { r = 1, c = 1 })
		BG.play(s, { r = 5, c = 4 })
		BG.play(s, { r = 1, c = 2 })
		BG.play(s, { r = 5, c = 6 })
		t.ok(s.board[5][5] == nil and s.capturas[1] == 1, "capturada")
		-- y dos pases acaban
		BG.play(s, { pasar = true })
		BG.play(s, { pasar = true })
		t.ok(s.over ~= nil, "acaba con dos pases")
	end)

	t.test("mancala: acabar en tu granero repite; robar el de enfrente", function()
		local s = BG.new("mancala")
		-- el hoyo de la columna 4 tiene 4: la última cae en el granero (1,8)
		BG.play(s, { r = 1, c = 4 })
		t.ok(s.turn == 1 and s.board[1][8] == 1, "repite")
		local s2 = BG.new("mancala")
		s2.board[1][2] = 1
		s2.board[1][3] = 0
		s2.board[2][3] = 5
		BG.play(s2, { r = 1, c = 2 })
		t.ok(s2.board[1][8] == 6 and s2.board[2][3] == 0, "robó")
	end)

	t.test("nim: quien se lleva el ultimo pierde", function()
		local s = BG.new("nim")
		BG.play(s, { r = 4, c = 1 })
		BG.play(s, { r = 3, c = 2 })
		BG.play(s, { r = 2, c = 3 })
		t.ok(not s.over, "aún quedan")
		BG.play(s, { r = 1, c = 4 })
		t.ok(s.over and s.over.winner == 1, "pierde el 2, que se llevó el último")
	end)

	t.test("tablut: el rey que llega al borde gana", function()
		local s = BG.new("tablut")
		local b = s.board
		for r = 1, 9 do
			for c = 1, 9 do
				b[r][c] = nil
			end
		end
		b[5][5] = 3
		b[9][9] = 1
		s.turn = 2
		BG.play(s, { fr = 5, fc = 5, tr = 1, tc = 5 })
		t.ok(s.over and s.over.winner == 2, "escapó")
	end)

	t.test("serpientes: el dado da 1-6 y las escaleras suben", function()
		local s = BG.new("serpientes")
		for _ = 1, 30 do
			if s.over then
				break
			end
			local antes = s.pos[s.turn]
			BG.play(s, { tirar = true })
			t.ok(s.dado >= 1 and s.dado <= 6, "dado")
			local _ = antes
		end
		t.ok(J.DEFS.serpientes.ESCALERAS[4] == 14, "escalera")
		local r, c = J.casillaDe(11)
		t.ok(r == 2 and c == 10 and J.numeroDe(r, c) == 11, "zigzag")
	end)

	t.test("zorro: saltar un ganso se lo come", function()
		local s = BG.new("zorro")
		s.turn = 2
		s.board[4][4] = 1
		local ok = BG.play(s, { fr = 5, fc = 4, tr = 3, tc = 4 })
		t.ok(not ok, "no puede caer encima de otro ganso")
		s.board[3][4] = nil
		ok = BG.play(s, { fr = 5, fc = 4, tr = 3, tc = 4 })
		t.ok(ok and s.comidos == 1 and s.board[4][4] == nil, "comido")
	end)
end
