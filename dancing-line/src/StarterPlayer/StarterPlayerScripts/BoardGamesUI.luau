--[[
	EL TABLERO EN PANTALLA del club de juegos de mesa (07/10/2026). Sale a
	la DERECHA cuando te sientas en una mesa (no tapa el centro) y se va al
	levantarte. Las reglas las sabe el servidor (BoardService): aqui se
	pinta lo que manda (BoardUpdate, el tablero como texto y tus jugadas
	legales) y se le piden las jugadas (BoardAction).

	  - Tres en raya: toca una casilla.
	  - 4 en linea: toca cualquier casilla de la columna.
	  - Damas y ajedrez: toca tu ficha (se marcan sus destinos con un
	    punto) y luego adonde va. En damas, si tienes que seguir comiendo,
	    la ficha ya sale elegida.
	Cada uno ve el tablero desde su lado (las negras, con su fila abajo).
	Botones: "🤖 Contra la máquina" mientras esperas, "🏳️ Rendirse"
	durante la partida y "🔁 Otra" al acabar. Saltar te levanta.
]]

local Players = game:GetService("Players")

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local BoardGames = require(Modules:WaitForChild("BoardGames"))

local BoardGamesUI = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

--[[
	Las piezas de ajedrez en pantalla: una ficha redonda (blanca o negra)
	con la inicial en español. (07/10/2026: con los simbolos de ajedrez
	unicode algunas piezas no salian en la letra de Roblox y el peon salia
	como emoji, negro para los dos.)
]]
local LETTER = { K = "R", Q = "D", R = "T", B = "A", N = "C", P = "P" }
local TOKEN = { rgb(250, 246, 236), rgb(52, 48, 66) }
local TOKEN_INK = { rgb(52, 48, 66), rgb(250, 246, 236) }
local SIDE_COLOR = {
	ajedrez = { rgb(255, 255, 255), rgb(40, 36, 52) },
	damas = { rgb(240, 70, 80), rgb(46, 44, 58) },
	cuatro = { rgb(240, 70, 80), rgb(255, 210, 60) },
	tres = { rgb(255, 110, 160), rgb(80, 160, 255) },
}
local SIDE_NAME = {
	ajedrez = { "blancas", "negras" },
	damas = { "rojas", "negras" },
	cuatro = { "rojas", "amarillas" },
	tres = { "✕", "◯" },
}

function BoardGamesUI.start(ctx)
	local UI = ctx.UI
	local remotes = Modules:WaitForChild("Remotes")
	local action = remotes:WaitForChild("BoardAction", 20)
	local update = remotes:WaitForChild("BoardUpdate", 20)
	if not action or not update then
		return nil
	end
	local self = { data = nil, selected = nil }

	local panel = Instance.new("Frame")
	panel.Name = "BoardPanel"
	panel.AnchorPoint = Vector2.new(1, 0.5)
	panel.Position = UDim2.new(1, -18, 0.5, 0)
	panel.Size = UDim2.new(0, 400, 0, 590)
	panel.BackgroundColor3 = rgb(36, 32, 58)
	panel.Visible = false
	panel.Parent = ctx.gui
	UI.corner(panel, 24)
	UI.stroke(panel, rgb(150, 126, 230), 3, 0)
	UI.fit(panel, 1280, 760, 0.55, 1)

	local function label(text, size, y, h, color, font)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Font = font or UI.font.bold
		l.Text = text
		l.TextSize = size
		l.TextColor3 = color or Color3.new(1, 1, 1)
		l.TextWrapped = true
		l.Position = UDim2.new(0, 16, 0, y)
		l.Size = UDim2.new(1, -32, 0, h)
		l.Parent = panel
		return l
	end
	local title = label("", 24, 10, 30, Color3.new(1, 1, 1), UI.font.display)
	local who = label("", 15, 42, 22, rgb(214, 206, 240))
	local status = label("", 17, 66, 24, rgb(255, 230, 140))

	local board = Instance.new("Frame")
	board.Name = "Board"
	board.AnchorPoint = Vector2.new(0.5, 0)
	board.Position = UDim2.new(0.5, 0, 0, 98)
	board.Size = UDim2.new(0, 360, 0, 360)
	board.BackgroundColor3 = rgb(120, 84, 60)
	board.Parent = panel
	UI.corner(board, 10)

	local buttons = Instance.new("Frame")
	buttons.BackgroundTransparency = 1
	buttons.AnchorPoint = Vector2.new(0.5, 1)
	buttons.Position = UDim2.new(0.5, 0, 1, -34)
	buttons.Size = UDim2.new(1, -32, 0, 54)
	buttons.Parent = panel
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.Padding = UDim.new(0, 10)
	list.Parent = buttons
	local function ask(what, arg)
		local data = self.data
		if not data then
			return
		end
		task.spawn(function()
			local ok, result = pcall(function()
				return action:InvokeServer(data.table, what, arg)
			end)
			if ok and typeof(result) == "table" and not result.ok and result.error then
				ctx.toast(result.error)
			end
		end)
	end
	local botButton = UI.tile(buttons, { name = "Bot", icon = "🤖", text = "Contra la máquina", tint = "sky", layout = "row", width = UDim2.new(0, 250, 0, 52), radius = 20, textSize = 18, iconSize = 18,
		onClick = function()
			ask("bot")
		end })
	local resignButton = UI.tile(buttons, { name = "Resign", icon = "🏳️", text = "Rendirse", tint = "coral", layout = "row", width = UDim2.new(0, 190, 0, 52), radius = 20, textSize = 18, iconSize = 18,
		onClick = function()
			ask("resign")
		end })
	local againButton = UI.tile(buttons, { name = "Again", icon = "🔁", text = "Otra", tint = "mint", layout = "row", width = UDim2.new(0, 170, 0, 52), radius = 20, textSize = 18, iconSize = 18,
		onClick = function()
			ask("again")
		end })
	local hint = label("Salta para levantarte (a media partida es rendirse).", 12, 0, 18, rgb(170, 160, 210))
	hint.AnchorPoint = Vector2.new(0, 1)
	hint.Position = UDim2.new(0, 16, 1, -10)

	----------------------------------------------------------------
	-- Pintar

	local cells = {}
	local layoutKey = nil
	local timeLeftAt, timeLeft = 0, 0

	local function screenToBoard(data, sr, sc, rows, cols)
		-- sr, sc: fila y columna en pantalla (1 arriba, 1 a la izquierda).
		local flip = data.you == 2 and data.game ~= "cuatro"
		local r = flip and sr or rows - sr + 1
		local c = flip and cols - sc + 1 or sc
		return r, c
	end

	local function movesFrom(data, r, c)
		local out = {}
		for _, m in ipairs(data.legal or {}) do
			if m.fr == r and m.fc == c then
				table.insert(out, m)
			end
		end
		return out
	end

	local paint

	local function onCell(r, c)
		local data = self.data
		if not data or not data.legal or data.over then
			return
		end
		if data.game == "tres" then
			ask("move", { r = r, c = c })
		elseif data.game == "cuatro" then
			ask("move", { c = c })
		else
			local sel = self.selected
			if sel then
				for _, m in ipairs(movesFrom(data, sel.r, sel.c)) do
					if m.tr == r and m.tc == c then
						self.selected = nil
						ask("move", { fr = m.fr, fc = m.fc, tr = m.tr, tc = m.tc })
						return
					end
				end
			end
			if #movesFrom(data, r, c) > 0 then
				self.selected = { r = r, c = c }
			else
				self.selected = nil
			end
			paint()
		end
	end

	local function build(data)
		local g = BoardGames.BY_ID[data.game]
		local key = data.game .. ":" .. tostring(data.you)
		if key == layoutKey then
			return
		end
		layoutKey = key
		for _, child in ipairs(board:GetChildren()) do
			child:Destroy()
		end
		cells = {}
		local size = math.floor(math.min(360 / g.cols, 360 / g.rows))
		board.Size = UDim2.new(0, size * g.cols + 8, 0, size * g.rows + 8)
		board.BackgroundColor3 = data.game == "cuatro" and rgb(60, 104, 210) or data.game == "tres" and rgb(250, 248, 255) or rgb(120, 84, 60)
		for sr = 1, g.rows do
			for sc = 1, g.cols do
				local r, c = screenToBoard(data, sr, sc, g.rows, g.cols)
				local b = Instance.new("TextButton")
				b.Name = "Cell"
				b.AutoButtonColor = false
				b.Text = ""
				b.BorderSizePixel = 0
				b.Position = UDim2.new(0, 4 + (sc - 1) * size, 0, 4 + (sr - 1) * size)
				b.Size = UDim2.new(0, size, 0, size)
				b.Parent = board
				if data.game == "tres" then
					b.BackgroundColor3 = rgb(250, 248, 255)
					local stroke = Instance.new("UIStroke")
					stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					stroke.Color = rgb(150, 126, 230)
					stroke.Thickness = 3
					stroke.Parent = b
				elseif data.game == "cuatro" then
					b.BackgroundTransparency = 1
				else
					b.BackgroundColor3 = (r + c) % 2 == 0 and rgb(120, 84, 60) or rgb(246, 232, 204)
				end
				-- La ficha: un circulo (o una letra de ajedrez).
				local piece = Instance.new("Frame")
				piece.Name = "Piece"
				piece.AnchorPoint = Vector2.new(0.5, 0.5)
				piece.Position = UDim2.new(0.5, 0, 0.5, 0)
				piece.Size = UDim2.new(0.78, 0, 0.78, 0)
				piece.BorderSizePixel = 0
				piece.Parent = b
				local round = Instance.new("UICorner")
				round.CornerRadius = UDim.new(1, 0)
				round.Parent = piece
				local rim = Instance.new("UIStroke")
				rim.Name = "Rim"
				rim.Thickness = 0
				rim.Parent = piece
				local glyph = Instance.new("TextLabel")
				glyph.Name = "Glyph"
				glyph.BackgroundTransparency = 1
				glyph.AnchorPoint = Vector2.new(0.5, 0.5)
				glyph.Position = UDim2.new(0.5, 0, 0.5, 0)
				glyph.Size = UDim2.new(0.6, 0, 0.6, 0)
				glyph.Font = Enum.Font.GothamBlack
				glyph.TextScaled = true
				glyph.Text = ""
				glyph.ZIndex = 2
				glyph.Parent = b
				local dot = Instance.new("Frame")
				dot.Name = "Dot"
				dot.AnchorPoint = Vector2.new(0.5, 0.5)
				dot.Position = UDim2.new(0.5, 0, 0.5, 0)
				dot.Size = UDim2.new(0.32, 0, 0.32, 0)
				dot.BackgroundColor3 = rgb(120, 230, 150)
				dot.BorderSizePixel = 0
				dot.ZIndex = 3
				dot.Visible = false
				dot.Parent = b
				local dr = Instance.new("UICorner")
				dr.CornerRadius = UDim.new(1, 0)
				dr.Parent = dot
				local mark = Instance.new("UIStroke")
				mark.Name = "Mark"
				mark.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				mark.Thickness = 0
				mark.Parent = b
				b.MouseButton1Click:Connect(function()
					onCell(r, c)
				end)
				cells[r .. "," .. c] = { button = b, piece = piece, glyph = glyph, dot = dot, mark = mark, r = r, c = c }
			end
		end
	end

	function paint()
		local data = self.data
		if not data then
			return
		end
		build(data)
		local g = BoardGames.BY_ID[data.game]
		local cellsOf = BoardGames.decode(data.game, data.text)
		local colors = SIDE_COLOR[data.game]
		-- En damas, si hay que seguir comiendo, la ficha ya va elegida.
		if data.chain and data.legal then
			self.selected = { r = data.chain.r, c = data.chain.c }
		end
		local targets = {}
		if self.selected then
			for _, m in ipairs(movesFrom(data, self.selected.r, self.selected.c)) do
				targets[m.tr .. "," .. m.tc] = true
			end
		end
		local playable = {}
		for _, m in ipairs(data.legal or {}) do
			if m.fr then
				playable[m.fr .. "," .. m.fc] = true
			end
		end
		local kingInCheck = nil
		for r = 1, g.rows do
			for c = 1, g.cols do
				local cell = cells[r .. "," .. c]
				local v = cellsOf[r][c]
				cell.glyph.Text = ""
				cell.glyph.TextStrokeTransparency = 1
				cell.piece.Visible = false
				local rim = cell.piece:FindFirstChild("Rim")
				if rim then
					rim.Thickness = 0
				end
				if data.game == "cuatro" then
					cell.piece.Visible = true
					cell.piece.BackgroundColor3 = v and colors[v] or rgb(200, 220, 255)
				elseif data.game == "tres" then
					if v then
						cell.glyph.Text = v == 1 and "X" or "O"
						cell.glyph.TextColor3 = colors[v]
					end
				elseif data.game == "damas" then
					if v then
						cell.piece.Visible = true
						cell.piece.BackgroundColor3 = colors[v.s]
						if v.king then
							-- La dama: una "D" dorada encima.
							cell.glyph.Text = "D"
							cell.glyph.TextColor3 = rgb(255, 214, 90)
							cell.glyph.TextStrokeColor3 = rgb(60, 40, 20)
							cell.glyph.TextStrokeTransparency = 0.3
						end
					end
				else
					if v then
						cell.piece.Visible = true
						cell.piece.BackgroundColor3 = TOKEN[v.s]
						if rim then
							rim.Thickness = 2
							rim.Color = TOKEN_INK[v.s]
						end
						cell.glyph.Text = LETTER[v.p]
						cell.glyph.TextColor3 = TOKEN_INK[v.s]
						if v.p == "K" and data.check and v.s == data.turn then
							kingInCheck = cell
						end
					end
				end
				cell.dot.Visible = targets[r .. "," .. c] == true
				-- Bordes: la ultima jugada (dorado), la elegida (verde),
				-- las que puedes mover (verde suave), el rey en jaque (rojo).
				local stroke, color = 0, rgb(255, 214, 90)
				local last = data.last
				if last and ((last.r == r and last.c == c) or (last.fr == r and last.fc == c)) then
					stroke, color = 3, rgb(255, 214, 90)
				end
				if playable[r .. "," .. c] then
					stroke, color = 2, rgb(150, 240, 170)
				end
				if self.selected and self.selected.r == r and self.selected.c == c then
					stroke, color = 4, rgb(80, 230, 120)
				end
				cell.mark.Thickness = stroke
				cell.mark.Color = color
			end
		end
		if kingInCheck then
			kingInCheck.mark.Thickness = 4
			kingInCheck.mark.Color = rgb(255, 70, 70)
		end

		-- En ajedrez, que quiere decir cada letra.
		hint.Text = data.game == "ajedrez" and "R rey · D dama · T torre · A alfil · C caballo · P peón"
			or "Salta para levantarte (a media partida es rendirse)."
		local names = data.names or {}
		local you = data.you
		local mine, theirs = SIDE_NAME[data.game][you], SIDE_NAME[data.game][3 - you]
		title.Text = (BoardGames.BY_ID[data.game].icon or "") .. "  " .. BoardGames.BY_ID[data.game].name
		who.Text = string.format("Tú (%s)  vs  %s (%s)", mine, names[3 - you] ~= "" and names[3 - you] or "…", theirs)
		botButton.Visible = data.waiting == true or (data.over ~= nil and not data.bot and names[3 - you] == "")
		resignButton.Visible = data.waiting ~= true and data.over == nil
		againButton.Visible = data.over ~= nil and (data.bot or names[3 - you] ~= "")
		if data.waiting then
			status.Text = "Esperando a otro jugador… o juega contra la máquina"
		elseif data.over then
			local w = data.over.winner
			local why = data.over.why and (" · " .. data.over.why) or ""
			status.Text = (w == 0 and "🤝 Tablas" or w == you and "🏆 ¡Ganaste!" or "😅 Perdiste") .. why
		elseif data.turn == you then
			status.Text = (data.check and "⚠️ ¡Jaque! " or "") .. string.format("👉 Tu turno · %d s", math.max(0, timeLeft - math.floor(os.clock() - timeLeftAt)))
		else
			status.Text = (data.check and "¡Jaque! " or "") .. string.format("Turno de %s · %d s", names[3 - you] or "…", math.max(0, timeLeft - math.floor(os.clock() - timeLeftAt)))
		end
	end

	update.OnClientEvent:Connect(function(data)
		if typeof(data) ~= "table" then
			return
		end
		if data.prize ~= nil then
			if data.prize > 0 then
				ctx.celebrate({ icon = "♟️", title = data.label or "¡Victoria!", subtitle = "Club de juegos de mesa", notas = data.prize, tint = "lilac" })
			elseif data.why == "espera" and data.wait then
				ctx.toast(string.format("%s · el próximo premio de la mesa en %d s", data.label or "", math.ceil(data.wait)))
			end
			return
		end
		if data.closed then
			if self.data and self.data.table == data.table then
				self.data = nil
				self.selected = nil
				panel.Visible = false
			end
			return
		end
		if not self.data or self.data.table ~= data.table or self.data.text ~= data.text then
			self.selected = nil
		end
		self.data = data
		timeLeft, timeLeftAt = data.timeLeft or 0, os.clock()
		panel.Visible = true
		paint()
	end)

	-- El reloj del turno, una vez por segundo.
	task.spawn(function()
		while true do
			task.wait(1)
			if panel.Visible and self.data and not self.data.over and not self.data.waiting then
				paint()
			end
		end
	end)

	-- Si te levantas sin que el servidor avise (por si acaso), se cierra.
	local function watch(character)
		local humanoid = character:WaitForChild("Humanoid", 10)
		if humanoid then
			humanoid:GetPropertyChangedSignal("SeatPart"):Connect(function()
				if not humanoid.SeatPart then
					panel.Visible = false
					self.data = nil
				end
			end)
		end
	end
	local player = Players.LocalPlayer
	if player.Character then
		task.spawn(watch, player.Character)
	end
	player.CharacterAdded:Connect(watch)

	function self.setActive(on)
		if not on then
			panel.Visible = false
		end
	end

	return self
end

return BoardGamesUI
