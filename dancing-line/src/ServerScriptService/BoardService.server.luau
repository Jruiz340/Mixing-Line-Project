--[[
	BoardService: las partidas del CLUB DE JUEGOS DE MESA (07/10/2026).

	Cada mesa del club (Lobby.CLUB_TABLES) tiene dos sillas (Seat). Al
	sentarse alguien, el servidor lo apunta en su lado; con los dos lados
	ocupados empieza la partida. Si estas solo, puedes pedir jugar contra
	la maquina (BoardGames.bot). Las jugadas llegan por BoardAction y solo
	valen si son legales y es tu turno (BoardGames.play las compara con la
	lista de jugadas legales). Cada jugada se pinta en la mesa (las fichas
	son piezas del mundo: las ve todo el que pase) y se manda a los dos
	jugadores por BoardUpdate, con el tablero como texto y sus jugadas.

	Levantarse (saltar) a media partida es rendirse. Cada turno tiene su
	tiempo (BoardGames.LIST: turnTime); si se acaba, pierde quien tenia que
	jugar. Al acabar, el ganador cobra con AwardMinigame (ProgressService,
	Minigames.GAMES.mesa: 15 notas a una persona, 5 a la maquina o en
	tablas; con su espera y el tope del dia). "Otra" empieza la revancha,
	cambiando quien sale (en ajedrez, cambiando de color: los lados se
	intercambian).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Modules = ReplicatedStorage:WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))
local BoardGames = require(Modules:WaitForChild("BoardGames"))

local Remotes = Modules:WaitForChild("Remotes")
local function remote(name, class)
	local r = Remotes:FindFirstChild(name)
	if not r then
		r = Instance.new(class)
		r.Name = name
		r.Parent = Remotes
	end
	return r
end
local boardAction = remote("BoardAction", "RemoteFunction")
local boardUpdate = remote("BoardUpdate", "RemoteEvent")

local rng = Random.new()

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local SIDE_COLOR = {
	ajedrez = { rgb(246, 240, 228), rgb(58, 54, 72) },
	damas = { rgb(240, 70, 80), rgb(46, 44, 58) },
	cuatro = { rgb(240, 70, 80), rgb(255, 210, 60) },
	tres = { rgb(255, 110, 160), rgb(80, 160, 255) },
	reversi = { rgb(240, 234, 220), rgb(34, 30, 36) },
}

-- tables[id] = { def, seats = {Seat, Seat}, players = {Player?, Player?},
--   state, bot (lado de la maquina o nil), first, turnStart, folder }
local tables = {}

----------------------------------------------------------------------
-- Pintar las fichas en la mesa
----------------------------------------------------------------------

local function part(parent, size, cf, color, shape, material)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then
		p.Shape = shape
	end
	p.Parent = parent
	return p
end

-- Un cilindro de pie (el de Roblox esta tumbado sobre X).
local function column(parent, base, y, height, diameter, color)
	return part(parent, Vector3.new(height, diameter, diameter), base * CFrame.new(0, y + height / 2, 0) * CFrame.Angles(0, 0, math.rad(90)), color, Enum.PartType.Cylinder)
end

-- Una pieza de ajedrez de bloques, con la base en `base`. Cada una tiene
-- su silueta: el peon bajito con bola, la torre con almenas, el caballo
-- con la cabeza inclinada, el alfil con su mitra, la dama con corona y el
-- rey, el mas alto, con su cruz.
local function chessPiece(parent, base, kind, color, side)
	local trim = color:Lerp(rgb(255, 214, 90), 0.35)
	column(parent, base, 0, 0.14, 0.72, color)
	if kind == "P" then
		column(parent, base, 0.14, 0.42, 0.38, color)
		part(parent, Vector3.new(0.42, 0.42, 0.42), base * CFrame.new(0, 0.72, 0), color, Enum.PartType.Ball)
	elseif kind == "R" then
		column(parent, base, 0.14, 0.7, 0.52, color)
		for i = 0, 3 do
			local a = i * math.pi / 2
			part(parent, Vector3.new(0.18, 0.2, 0.18), base * CFrame.new(math.cos(a) * 0.2, 0.94, math.sin(a) * 0.2), color)
		end
	elseif kind == "N" then
		column(parent, base, 0.14, 0.45, 0.5, color)
		local facing = side == 1 and 0 or math.pi
		part(parent, Vector3.new(0.34, 0.62, 0.62), base * CFrame.Angles(0, facing, 0) * CFrame.new(0, 0.86, -0.08) * CFrame.Angles(math.rad(-25), 0, 0), color)
		part(parent, Vector3.new(0.3, 0.14, 0.14), base * CFrame.Angles(0, facing, 0) * CFrame.new(0, 1.16, 0.14), trim)
	elseif kind == "B" then
		column(parent, base, 0.14, 0.75, 0.36, color)
		part(parent, Vector3.new(0.44, 0.52, 0.44), base * CFrame.new(0, 1.02, 0), color, Enum.PartType.Ball)
		part(parent, Vector3.new(0.14, 0.14, 0.14), base * CFrame.new(0, 1.34, 0), trim, Enum.PartType.Ball)
	elseif kind == "Q" then
		column(parent, base, 0.14, 0.95, 0.42, color)
		column(parent, base, 1.05, 0.12, 0.6, trim)
		part(parent, Vector3.new(0.36, 0.36, 0.36), base * CFrame.new(0, 1.3, 0), color, Enum.PartType.Ball)
		part(parent, Vector3.new(0.14, 0.14, 0.14), base * CFrame.new(0, 1.52, 0), trim, Enum.PartType.Ball)
	elseif kind == "K" then
		column(parent, base, 0.14, 1.1, 0.46, color)
		column(parent, base, 1.2, 0.12, 0.58, trim)
		part(parent, Vector3.new(0.12, 0.42, 0.12), base * CFrame.new(0, 1.55, 0), trim)
		part(parent, Vector3.new(0.34, 0.12, 0.12), base * CFrame.new(0, 1.6, 0), trim)
	end
end

--[[
	(18/11/2026, el club remodelado) LAS FICHAS, cada una en su grupo (para
	animarla) y con la MADERA nueva: el ajedrez y las damas de arce (claras)
	y de nogal (oscuras) con remates de latón (MaterialVariant AjedrezArce /
	AjedrezNogal, en MaterialService; si falta, madera de Roblox). El Reversi,
	discos de dos caras. Y se ANIMAN: la pieza que se mueve salta de su
	casilla a la nueva, la del 4 en línea cae por su columna rebotando, en el
	Reversi la puesta cae y las volteadas giran una tras otra.
]]
local RunService = game:GetService("RunService")
local CLARO, OSCURO = "AjedrezArce", "AjedrezNogal"
local LATON = rgb(206, 160, 76)

--[[
	(18/11/2026) LAS FICHAS DE LOS JUEGOS NUEVOS (JuegosMesa, la Galería):
	J.ver dice su forma y su lado; aquí se arman a la medida de su casilla.
	  piedra  disco (go, cinco en línea, hex, ataxx...)
	  peon    disco con cuello y bola (hasami, avance, alquerque...)
	  rey     el peón más alto con corona de latón (tablut)
	  palito  un palito de madera tumbado (nim)
	  semillas tantas bolitas como semillas, y el número encima (mancala)
	  ficha   la ficha de serpientes (las dos juntas si comparten casilla)
	  marca   X / O del tres en raya gigante
]]
local J = BoardGames.J
for _, d in ipairs(J.ORDEN) do
	SIDE_COLOR[d.id] = {
		rgb(d.colores[1][1], d.colores[1][2], d.colores[1][3]),
		rgb(d.colores[2][1], d.colores[2][2], d.colores[2][3]),
	}
end
local function fichaNueva(m, cf, game, v)
	local d = J.DEFS[game]
	local s = d.celda
	local info = J.ver(game, v)
	if not info then
		return
	end
	local colors = SIDE_COLOR[game]
	local color = info.lado and colors[info.lado] or rgb(222, 190, 130)
	local forma = info.forma
	if forma == "piedra" then
		column(m, cf, 0, 0.2, s * 0.82, color)
		column(m, cf, 0.2, 0.04, s * 0.5, color:Lerp(Color3.new(1, 1, 1), 0.18))
	elseif forma == "peon" or forma == "rey" or (forma == "ficha" and not info.dos) then
		local alto = forma == "rey" and 1.4 or 1
		column(m, cf, 0, 0.16, s * 0.72, color)
		column(m, cf, 0.16, 0.36 * alto, s * 0.3, color)
		part(m, Vector3.new(s * 0.4, s * 0.4, s * 0.4), cf * CFrame.new(0, 0.16 + 0.36 * alto + s * 0.15, 0), color, Enum.PartType.Ball)
		if forma == "rey" or info.rey then
			for i = 0, 5 do
				local a = i / 6 * math.pi * 2
				part(m, Vector3.new(0.09, 0.2, 0.09), cf * CFrame.new(math.cos(a) * s * 0.17, 0.16 + 0.36 * alto + s * 0.36, math.sin(a) * s * 0.17), LATON, nil, Enum.Material.Metal)
			end
		end
	elseif forma == "ficha" then
		-- las dos fichas en la misma casilla, una junto a la otra
		for lado = 1, 2 do
			local c2 = cf * CFrame.new((lado == 1 and -1 or 1) * s * 0.2, 0, 0)
			column(m, c2, 0, 0.14, s * 0.4, colors[lado])
			part(m, Vector3.new(s * 0.3, s * 0.3, s * 0.3), c2 * CFrame.new(0, 0.14 + s * 0.15, 0), colors[lado], Enum.PartType.Ball)
		end
	elseif forma == "zorro" then
		-- (18/11/2026) cabeza de zorro: base, cabeza, dos orejas, hocico blanco y nariz
		local rojizo, blanco, negro = color, rgb(244, 236, 222), rgb(40, 30, 26)
		column(m, cf, 0, 0.14, s * 0.74, rojizo:Lerp(Color3.new(0, 0, 0), 0.25))
		local cabeza = cf * CFrame.new(0, 0.14 + s * 0.24, 0)
		part(m, Vector3.new(s * 0.56, s * 0.44, s * 0.5), cabeza, rojizo)
		for _, lado in ipairs({ -1, 1 }) do
			part(m, Vector3.new(s * 0.16, s * 0.24, s * 0.1), cabeza * CFrame.new(lado * s * 0.18, s * 0.3, s * 0.06) * CFrame.Angles(0, 0, math.rad(-lado * 14)), rojizo)
			part(m, Vector3.new(s * 0.08, s * 0.14, s * 0.04), cabeza * CFrame.new(lado * s * 0.18, s * 0.28, s * 0.0), negro)
		end
		part(m, Vector3.new(s * 0.3, s * 0.2, s * 0.26), cabeza * CFrame.new(0, -s * 0.08, -s * 0.32), blanco)
		part(m, Vector3.new(s * 0.1, s * 0.08, s * 0.06), cabeza * CFrame.new(0, -s * 0.02, -s * 0.46), negro)
	elseif forma == "ganso" then
		-- un ganso: cuerpo blanco, cuello, cabeza y pico naranja
		local blanco, naranja = color, rgb(232, 150, 52)
		column(m, cf, 0, 0.12, s * 0.62, blanco:Lerp(Color3.new(0, 0, 0), 0.12))
		part(m, Vector3.new(s * 0.5, s * 0.34, s * 0.6), cf * CFrame.new(0, 0.12 + s * 0.17, s * 0.04), blanco, Enum.PartType.Ball)
		part(m, Vector3.new(s * 0.12, s * 0.34, s * 0.12), cf * CFrame.new(0, 0.12 + s * 0.42, -s * 0.18), blanco)
		part(m, Vector3.new(s * 0.2, s * 0.18, s * 0.22), cf * CFrame.new(0, 0.12 + s * 0.62, -s * 0.2), blanco, Enum.PartType.Ball)
		part(m, Vector3.new(s * 0.08, s * 0.06, s * 0.16), cf * CFrame.new(0, 0.12 + s * 0.6, -s * 0.36), naranja)
	elseif forma == "palito" then
		part(m, Vector3.new(s * 0.14, 0.12, s * 0.84), cf * CFrame.new(0, 0.07, 0), rgb(222, 186, 124), nil, Enum.Material.Wood)
	elseif forma == "semillas" then
		local n = info.n or 0
		for i = 1, math.min(n, 12) do
			local a = i * 2.4
			local rr = s * 0.08 * math.sqrt(i)
			local tono = ({ rgb(196, 160, 96), rgb(150, 110, 70), rgb(210, 190, 140) })[i % 3 + 1]
			part(m, Vector3.new(0.2, 0.2, 0.2), cf * CFrame.new(math.cos(a) * rr, 0.1 + (i > 7 and 0.14 or 0), math.sin(a) * rr), tono, Enum.PartType.Ball, Enum.Material.Wood)
		end
		local anchor = part(m, Vector3.new(0.1, 0.1, 0.1), cf * CFrame.new(0, 0.6, 0), color)
		anchor.Transparency = 1
		local bb = Instance.new("BillboardGui")
		bb.Size = UDim2.fromOffset(34, 22)
		bb.MaxDistance = 40
		bb.AlwaysOnTop = false
		bb.Parent = anchor
		local tl = Instance.new("TextLabel")
		tl.BackgroundTransparency = 1
		tl.Size = UDim2.fromScale(1, 1)
		tl.FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold)
		tl.TextScaled = true
		tl.TextColor3 = rgb(239, 227, 200)
		tl.TextStrokeTransparency = 0.3
		tl.Text = tostring(n)
		tl.Parent = bb
	elseif forma == "marca" then
		if info.lado == 1 then
			for _, a in ipairs({ 45, -45 }) do
				part(m, Vector3.new(s * 0.78, 0.16, 0.18), cf * CFrame.new(0, 0.1, 0) * CFrame.Angles(0, math.rad(a), 0), color)
			end
		else
			for i = 0, 11 do
				local a = i / 12 * math.pi * 2
				part(m, Vector3.new(0.16, 0.16, s * 0.2), cf * CFrame.new(math.cos(a) * s * 0.3, 0.1, math.sin(a) * s * 0.3) * CFrame.Angles(0, -a, 0), color)
			end
		end
	end
end

local function madera(model, lado)
	for _, p in ipairs(model:GetDescendants()) do
		if p:IsA("BasePart") then
			if p:GetAttribute("Remate") then
				p.Material = Enum.Material.Metal
				p.Color = LATON
			else
				p.Material = Enum.Material.Wood
				p.MaterialVariant = lado == 1 and CLARO or OSCURO
				p.Color = lado == 1 and rgb(255, 250, 240) or rgb(170, 150, 140)
			end
		end
	end
end

local function celda(folder, r, c)
	local m = Instance.new("Model")
	m.Name = r .. "," .. c
	m.Parent = folder
	return m
end

-- un disco de Reversi: la cara de arriba del dueño y la de abajo del otro
local REVERSI = { rgb(240, 234, 220), rgb(34, 30, 36) }
local function disco(m, cf, lado)
	column(m, cf, 0.02, 0.1, 0.74, REVERSI[3 - lado])
	column(m, cf, 0.12, 0.1, 0.74, REVERSI[lado])
end

-- mueve un grupo de A a B en `dur` segundos (con un saltito de `alto`)
local function animar(m, desde, hasta, dur, alto, giro)
	if not m.Parent then
		return
	end
	local t0 = os.clock()
	m:PivotTo(desde)
	local con
	con = RunService.Heartbeat:Connect(function()
		if not m.Parent then
			con:Disconnect()
			return
		end
		local k = math.clamp((os.clock() - t0) / dur, 0, 1)
		local e = 1 - (1 - k) ^ 3
		local cf = desde:Lerp(hasta, e) * CFrame.new(0, math.sin(math.pi * k) * alto, 0)
		if giro then
			cf = cf * CFrame.Angles(math.pi * (1 - e), 0, 0)
		end
		m:PivotTo(cf)
		if k >= 1 then
			m:PivotTo(hasta)
			con:Disconnect()
		end
	end)
end

local function render(t)
	local viejo = t.folder
	local folder = Instance.new("Model")
	folder.Name = "Pieces_" .. t.def.id
	t.folder = folder
	local state = t.state
	if not state then
		folder.Parent = workspace
		if viejo then
			viejo:Destroy()
		end
		return
	end
	local game = t.def.game
	local colors = SIDE_COLOR[game]
	local g = BoardGames.BY_ID[game]
	for r = 1, g.rows do
		for c = 1, g.cols do
			local v = state.board[r][c]
			if v ~= nil then
				local cf = Lobby.boardCell(t.def.id, r, c)
				local m = celda(folder, r, c)
				if J.DEFS[game] then
					fichaNueva(m, cf, game, v)
				elseif game == "ajedrez" then
					chessPiece(m, cf, v.p, colors[v.s], v.s)
					for _, p in ipairs(m:GetChildren()) do
						if p:IsA("BasePart") and p.Color ~= colors[v.s] then
							p:SetAttribute("Remate", true)
						end
					end
					madera(m, v.s)
				elseif game == "damas" then
					column(m, cf, 0, 0.22, 0.72, colors[v.s])
					column(m, cf, 0.22, 0.03, 0.5, colors[v.s]):SetAttribute("Remate", true)
					if v.king then
						column(m, cf, 0.25, 0.22, 0.72, colors[v.s])
						column(m, cf, 0.47, 0.08, 0.4, colors[v.s]):SetAttribute("Remate", true)
					end
					madera(m, v.s)
				elseif game == "reversi" then
					disco(m, cf, v)
				elseif game == "cuatro" then
					part(m, Vector3.new(0.3, 0.86, 0.86), cf * CFrame.Angles(0, math.rad(90), 0), colors[v], Enum.PartType.Cylinder, Enum.Material.SmoothPlastic)
				else
					if v == 1 then
						for _, a in ipairs({ 45, -45 }) do
							part(m, Vector3.new(1.5, 0.25, 0.3), cf * CFrame.new(0, 0.15, 0) * CFrame.Angles(0, math.rad(a), 0), colors[1], nil, Enum.Material.Neon)
						end
					else
						for i = 0, 11 do
							local a = i / 12 * math.pi * 2
							part(m, Vector3.new(0.3, 0.25, 0.42), cf * CFrame.new(math.cos(a) * 0.6, 0.15, math.sin(a) * 0.6) * CFrame.Angles(0, -a, 0), colors[2], nil, Enum.Material.Neon)
						end
					end
				end
			end
		end
	end
	-- La ultima jugada, marcada. (18/11/2026) con cuatro esquinas de latón,
	-- finas y quietas (antes, un cuadrado de neón que tapaba la casilla); la
	-- casilla de donde salió, con las esquinas más tenues.
	if state.last and game ~= "cuatro" then
		local cell = Lobby.CELL[game]
		for k, at in ipairs({ { state.last.r, state.last.c }, state.last.fr and { state.last.fr, state.last.fc } or nil }) do
			if at then
				local base = Lobby.boardCell(t.def.id, at[1], at[2]) * CFrame.new(0, 0.03, 0)
				local largo, ancho, e = cell * 0.26, math.max(0.05, cell * 0.06), cell * 0.47
				for _, sx in ipairs({ -1, 1 }) do
					for _, sz in ipairs({ -1, 1 }) do
						local a = part(folder, Vector3.new(largo, 0.05, ancho), base * CFrame.new(sx * (e - largo / 2), 0, sz * (e - ancho / 2)), LATON, nil, Enum.Material.Metal)
						local b = part(folder, Vector3.new(ancho, 0.05, largo), base * CFrame.new(sx * (e - ancho / 2), 0, sz * (e - largo / 2)), LATON, nil, Enum.Material.Metal)
						if k == 2 then
							a.Transparency, b.Transparency = 0.5, 0.5
						end
					end
				end
			end
		end
	end
	-- (18/11/2026) tres en raya gigante: los tableros pequeños ganados, con
	-- una X o una O grande encima (los empatados, con un velo gris)
	if game == "ultimate" and state.gan then
		local cell = Lobby.CELL[game]
		local colors = SIDE_COLOR[game]
		for sIdx = 1, 9 do
			local g = state.gan[sIdx]
			if g then
				local r0 = math.floor((sIdx - 1) / 3) * 3 + 2
				local c0 = (sIdx - 1) % 3 * 3 + 2
				local centro = Lobby.boardCell(t.def.id, r0, c0) * CFrame.new(0, 0.3, 0)
				local velo = part(folder, Vector3.new(cell * 2.9, 0.04, cell * 2.9), centro * CFrame.new(0, -0.12, 0), g == 3 and rgb(120, 110, 100) or colors[g])
				velo.Transparency = 0.6
				if g == 1 then
					for _, a in ipairs({ 45, -45 }) do
						part(folder, Vector3.new(cell * 3.4, 0.14, cell * 0.36), centro * CFrame.Angles(0, math.rad(a), 0), colors[1])
					end
				elseif g == 2 then
					for i = 0, 15 do
						local a = i / 16 * math.pi * 2
						part(folder, Vector3.new(cell * 0.32, 0.14, cell * 0.44), centro * CFrame.new(math.cos(a) * cell * 1.05, 0, math.sin(a) * cell * 1.05) * CFrame.Angles(0, -a, 0), colors[2])
					end
				end
			end
		end
	end
	folder.Parent = workspace
	if viejo then
		viejo:Destroy()
	end
	-- LAS ANIMACIONES de la última jugada (solo si es nueva)
	local last = state.last
	local llave = last and (tostring(last.fr) .. "," .. tostring(last.fc) .. ">" .. last.r .. "," .. last.c .. "#" .. state.plies)
	if not last or t.animada == llave then
		return
	end
	t.animada = llave
	local m = folder:FindFirstChild(last.r .. "," .. last.c)
	if not m then
		return
	end
	local hasta = m:GetPivot()
	if last.fr then
		-- salta de su casilla a la nueva
		local desde = Lobby.boardCell(t.def.id, last.fr, last.fc)
		local off = desde.Position - Lobby.boardCell(t.def.id, last.r, last.c).Position
		animar(m, hasta + off, hasta, 0.42, 1.1)
	elseif game == "cuatro" then
		local alto = (g.rows - last.r + 1) * Lobby.CELL.cuatro + 0.6
		animar(m, hasta + Vector3.new(0, alto, 0), hasta, 0.32 + 0.04 * (g.rows - last.r), 0)
	else
		animar(m, hasta + Vector3.new(0, 1.4, 0), hasta, 0.3, 0)
	end
	if game == "reversi" and state.flipped then
		for i, x in ipairs(state.flipped) do
			local fm = folder:FindFirstChild(x[1] .. "," .. x[2])
			if fm then
				local h = fm:GetPivot()
				fm:PivotTo(h * CFrame.Angles(math.pi, 0, 0))
				task.delay(0.25 + i * 0.07, function()
					animar(fm, h, h, 0.35, 0.5, true)
				end)
			end
		end
	end
end

-- El confeti de la victoria, sobre la mesa.
local function confeti(t)
	local ok, f = pcall(Lobby.tableFrame, t.def.id)
	if not ok or not f then
		return
	end
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.Transparency = 1
	p.Size = Vector3.new(1, 1, 1)
	p.CFrame = f * CFrame.new(0, 2, 0)
	p.Parent = workspace
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, rgb(232, 87, 74)),
		ColorSequenceKeypoint.new(0.5, rgb(217, 164, 65)),
		ColorSequenceKeypoint.new(1, rgb(240, 234, 220)),
	})
	e.Size = NumberSequence.new(0.5, 0)
	e.Lifetime = NumberRange.new(1, 1.8)
	e.Speed = NumberRange.new(10, 18)
	e.SpreadAngle = Vector2.new(60, 60)
	e.Acceleration = Vector3.new(0, -25, 0)
	e.Rate = 0
	e.Parent = p
	e:Emit(70)
	game:GetService("Debris"):AddItem(p, 3)
end

----------------------------------------------------------------------
-- Avisar a los jugadores
----------------------------------------------------------------------

local function nameOf(t, side)
	if t.bot == side then
		return "🤖 Máquina"
	end
	local p = t.players[side]
	return p and p.DisplayName or nil
end

local function send(t)
	local state = t.state
	for side = 1, 2 do
		local player = t.players[side]
		if player and player.Parent then
			local payload = {
				table = t.def.id,
				game = t.def.game,
				you = side,
				names = { nameOf(t, 1) or "", nameOf(t, 2) or "" },
				bot = t.bot ~= nil,
				waiting = state == nil,
			}
			if state then
				payload.text = BoardGames.encode(state)
				payload.turn = state.turn
				payload.over = state.over
				payload.last = state.last
				payload.chain = state.chain
				payload.check = t.def.game == "ajedrez" and not state.over and BoardGames.inCheck(state, state.turn) or nil
				local limit = BoardGames.BY_ID[t.def.game].turnTime
				payload.timeLeft = math.max(0, math.floor(limit - (os.clock() - (t.turnStart or os.clock()))))
				if not state.over and state.turn == side then
					payload.legal = BoardGames.legal(state)
				end
				-- (18/11/2026) lo que cuenta cada juego nuevo (puntos, granero...)
				payload.info = BoardGames.info(state)
				-- (18/11/2026) los tableros pequeños ganados del tres en raya gigante
				if t.def.game == "ultimate" and state.gan then
					local gan = {}
					for i = 1, 9 do
						gan[i] = state.gan[i] or 0
					end
					payload.gan = gan
				end
			end
			boardUpdate:FireClient(player, payload)
		end
	end
end

local function closeFor(player, id)
	if player and player.Parent then
		boardUpdate:FireClient(player, { table = id, closed = true })
	end
end

----------------------------------------------------------------------
-- La partida
----------------------------------------------------------------------

local award = nil
local function pay(player, score, label)
	if not player or not player.Parent then
		return
	end
	award = award or ServerStorage:WaitForChild("AwardMinigame", 10)
	if not award then
		return
	end
	local ok, result = pcall(function()
		return award:Invoke(player, "mesa", score)
	end)
	if ok and typeof(result) == "table" then
		boardUpdate:FireClient(player, { table = "", prize = result.reward or 0, why = result.why, wait = result.wait, label = label })
	end
end

local botMove

local function ended(t)
	local over = t.state.over
	if over.winner ~= 0 then
		confeti(t)
	end
	if over.winner == 0 then
		for side = 1, 2 do
			if t.bot ~= side and t.bot == nil then
				pay(t.players[side], 5, "Tablas")
			end
		end
	else
		local winner = t.players[over.winner]
		if t.bot == nil then
			pay(winner, 15, "¡Victoria!")
		elseif t.bot ~= over.winner then
			pay(winner, 5, "¡Le ganaste a la máquina!")
		end
	end
end

local function afterMove(t)
	t.turnStart = os.clock()
	render(t)
	send(t)
	if t.state.over then
		ended(t)
	elseif t.bot and t.state.turn == t.bot then
		task.delay(0.9, botMove, t)
	end
end

function botMove(t)
	local state = t.state
	if not state or state.over or t.bot ~= state.turn then
		return
	end
	local move = BoardGames.bot(state, rng)
	if move then
		BoardGames.play(state, move)
		afterMove(t)
	end
end

local function startGame(t)
	-- Quien sale va cambiando de una partida a la siguiente.
	t.first = (t.first == 1) and 2 or 1
	if t.def.game == "ajedrez" and t.state then
		-- En ajedrez salen siempre las blancas (lado 1): para cambiar de
		-- color, se cambian los jugadores de lado.
		t.players[1], t.players[2] = t.players[2], t.players[1]
		if t.bot then
			t.bot = 3 - t.bot
		end
	end
	t.state = BoardGames.new(t.def.game, t.first)
	afterMove(t)
end

local function stopGame(t, leaverSide)
	if t.state and not t.state.over and leaverSide then
		BoardGames.resign(t.state, leaverSide, "se levantó")
		render(t)
		send(t)
		ended(t)
	end
end

----------------------------------------------------------------------
-- Las sillas
----------------------------------------------------------------------

local function sideOfPlayer(t, player)
	for side = 1, 2 do
		if t.players[side] == player then
			return side
		end
	end
	return nil
end

local function onSeat(t, seat)
	local side = seat:GetAttribute("Side")
	local occupant = seat.Occupant
	local player = occupant and Players:GetPlayerFromCharacter(occupant.Parent)
	if player then
		-- (En ajedrez los lados pueden haberse cambiado: se busca hueco.)
		local free = t.players[side] == nil and side or (t.players[3 - side] == nil and 3 - side) or nil
		if not free then
			return
		end
		t.players[free] = player
		t.seatOf = t.seatOf or {}
		t.seatOf[seat] = player
		if t.bot or (t.state and t.state.over) then
			-- Alguien se sienta donde jugaba la maquina (o en una mesa con
			-- una partida ya acabada): se limpia.
			t.bot = nil
			t.state = nil
			render(t)
		end
		if t.players[1] and t.players[2] then
			t.state = nil
			startGame(t)
		else
			send(t)
		end
	else
		local leaver = t.seatOf and t.seatOf[seat]
		if t.seatOf then
			t.seatOf[seat] = nil
		end
		local leaverSide = leaver and sideOfPlayer(t, leaver)
		if leaverSide then
			stopGame(t, leaverSide)
			t.players[leaverSide] = nil
			closeFor(leaver, t.def.id)
			if t.bot then
				t.bot = nil
			end
			-- La mesa se limpia al rato (para que se vea como acabo).
			task.delay(6, function()
				if not t.players[1] and not t.players[2] then
					t.state = nil
					render(t)
				end
			end)
			t.state = (t.state and t.state.over) and t.state or nil
			send(t)
		end
	end
end

local function setup(lobby)
	local club = lobby:WaitForChild("BoardClub", 60)
	if not club then
		warn("BoardService: no hay club en el lobby")
		return
	end
	-- (18/11/2026) y las quince mesas de la Galería, bajo tierra
	local galeria = lobby:FindFirstChild("Galeria", true) or lobby:WaitForChild("Galeria", 30)
	local todas = {}
	for _, def in ipairs(Lobby.CLUB_TABLES) do
		table.insert(todas, { def = def, sala = club })
	end
	for _, def in ipairs(Lobby.GALERIA_TABLES) do
		table.insert(todas, { def = def, sala = galeria })
	end
	for _, entry in ipairs(todas) do
		local def = entry.def
		local t = { def = def, players = {}, seats = {} }
		tables[def.id] = t
		local tm = entry.sala and entry.sala:WaitForChild("Table_" .. def.id, 10)
		if tm then
			for _, seat in ipairs(tm:GetChildren()) do
				if seat:IsA("Seat") then
					seat:GetPropertyChangedSignal("Occupant"):Connect(function()
						onSeat(t, seat)
					end)
				end
			end
		end
	end
end

task.spawn(function()
	setup(workspace:WaitForChild("Lobby", 120))
end)

----------------------------------------------------------------------
-- Lo que piden los jugadores
----------------------------------------------------------------------

boardAction.OnServerInvoke = function(player, id, action, arg)
	local t = typeof(id) == "string" and tables[id]
	if not t then
		return { ok = false }
	end
	local side = sideOfPlayer(t, player)
	if not side then
		return { ok = false, error = "no estás sentado en esta mesa" }
	end
	if action == "move" then
		local state = t.state
		if not state or state.over then
			return { ok = false, error = "no hay partida" }
		end
		if state.turn ~= side then
			return { ok = false, error = "no es tu turno" }
		end
		local ok, why = BoardGames.play(state, arg)
		if not ok then
			return { ok = false, error = why }
		end
		afterMove(t)
		return { ok = true }
	elseif action == "bot" then
		if t.players[3 - side] or (t.state and not t.state.over) then
			return { ok = false, error = "ya hay partida" }
		end
		t.bot = 3 - side
		t.state = nil
		startGame(t)
		return { ok = true }
	elseif action == "resign" then
		if t.state and not t.state.over then
			BoardGames.resign(t.state, side)
			render(t)
			send(t)
			ended(t)
		end
		return { ok = true }
	elseif action == "again" then
		if t.state and t.state.over and (t.bot or (t.players[1] and t.players[2])) then
			startGame(t)
			return { ok = true }
		end
		return { ok = false, error = "falta el otro jugador" }
	elseif action == "sync" then
		send(t)
		return { ok = true }
	end
	return { ok = false }
end

-- El reloj de cada turno.
task.spawn(function()
	while true do
		task.wait(1)
		for _, t in pairs(tables) do
			local state = t.state
			if state and not state.over and t.bot ~= state.turn then
				local limit = BoardGames.BY_ID[t.def.game].turnTime
				if os.clock() - (t.turnStart or os.clock()) > limit then
					BoardGames.resign(state, state.turn, "se acabó su tiempo")
					render(t)
					send(t)
					ended(t)
				end
			end
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	for _, t in pairs(tables) do
		local side = sideOfPlayer(t, player)
		if side then
			stopGame(t, side)
			t.players[side] = nil
			t.bot = nil
			send(t)
		end
	end
end)
