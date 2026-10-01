--[[
	LevelEditor
	Un nivel es una lista de instantes de la cancion, y escribir esa lista a
	mano es insoportable. Aqui la escuchas y la marcas tocando al ritmo, igual
	que jugando.

	Es un modulo y no un script suelto porque se abre y se cierra en caliente:
	LineClient lo arranca desde el menu y lo apaga al volver. Por eso todo lo
	que crea (interfaz, sonido, conexiones) queda anotado para poder deshacerlo
	en stop(); si no, cada visita al editor dejaria basura corriendo.

	Dos salidas, a proposito:

	  Enter  imprime el nivel como TEXTO para pegarlo en la carpeta Levels.
	         Es el camino de los niveles del juego: Rojo manda, y asi no hay
	         dos fuentes de verdad.

	  S      lo PUBLICA para la comunidad y devuelve un codigo. Ese nivel no
	         vive en disco sino en el servidor, y cualquiera con el codigo
	         puede jugarlo.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ContentProvider = game:GetService("ContentProvider")

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local publishRemote = Modules:WaitForChild("Remotes"):WaitForChild("PublishLevel")
local UI = require(script.Parent:WaitForChild("UI"))

local LevelEditor = {}

-- A cuantas partes se parte cada beat al cuantizar.
-- 2 significa que las marcas se pegan al beat o a la mitad del beat.
local SUBDIVISION = 2

-- Con que empieza un nivel nuevo, cuando se entra al editor sin partir de uno
-- que ya existe.
local BLANK = {
	name = "",
	audioId = "",
	bpm = 120,
	firstBeatOffset = 0,
	studsPerBeat = 7,
}

local active = false
local onExit, onPublished
local connections = {}

local base
local marks, bpm, quantize, tapTimes
local sound, loadedAudioId
local camera, gui
local titleLabel, timeLabel, marksLabel, tempoLabel, lastLabel, publishLabel
local nameBox, audioBox

----------------------------------------------------------------------
-- Utilidades
----------------------------------------------------------------------

local function secondsPerBeat()
	return 60 / bpm
end

-- La gente copia el id de un audio como numero pelado casi siempre, asi que
-- se acepta de las dos formas y se devuelve siempre la larga.
local function normalizeAudioId(text)
	local digits = text:match("^%s*(%d+)%s*$") or text:match("^%s*rbxassetid://(%d+)%s*$")
	if not digits then
		return nil
	end
	return "rbxassetid://" .. digits
end

-- Pega un instante al beat o medio beat mas cercano.
-- Marcar a mano siempre tiene unos milisegundos de error humano; esto lo limpia
-- SIEMPRE QUE el bpm este bien medido. Con un bpm equivocado, cuantizar empeora
-- las cosas, por eso se puede apagar.
local function snap(t)
	if not quantize then
		return t
	end
	local step = secondsPerBeat() / SUBDIVISION
	local offset = base.firstBeatOffset or 0
	return offset + math.round((t - offset) / step) * step
end

local function refresh()
	if not active then
		return
	end

	local title = nameBox.Text
	if #title == 0 then
		title = "nivel nuevo"
	end
	titleLabel.Text = title

	local t = sound and sound.TimePosition or 0
	local total = sound and sound.TimeLength or 0
	timeLabel.Text = string.format("%.2f s  /  %.0f s", t, total)

	marksLabel.Text = string.format("Marcas: %d", #marks)
	tempoLabel.Text = string.format(
		"Tempo: %.1f bpm   ·   Cuantizar: %s",
		bpm,
		quantize and "SI" or "NO"
	)

	if #marks >= 2 then
		local gap = marks[#marks] - marks[#marks - 1]
		lastLabel.Text = string.format("Ultimo intervalo: %.2f s  (%.2f beats)", gap, gap / secondsPerBeat())
	elseif #marks == 1 then
		lastLabel.Text = string.format("Primera marca en %.2f s", marks[1])
	else
		lastLabel.Text = "Sin marcas todavia"
	end
end

----------------------------------------------------------------------
-- Acciones
----------------------------------------------------------------------

-- Deja el Sound apuntando al audio que diga la caja. Solo precarga cuando el
-- id cambio, para no pagar la espera en cada play.
local function applyAudio()
	local audioId = normalizeAudioId(audioBox.Text)
	if not audioId then
		publishLabel.Text = "pon el id del audio (un numero o rbxassetid://...)"
		return false
	end

	if audioId ~= loadedAudioId then
		sound.SoundId = audioId
		loadedAudioId = audioId
		publishLabel.Text = "cargando audio..."

		local ok = pcall(function()
			ContentProvider:PreloadAsync({ sound })
		end)
		publishLabel.Text = ok and "" or "no se pudo cargar ese audio"
		if not ok then
			return false
		end
	end

	return true
end

local function togglePlay()
	if sound.IsPlaying then
		sound:Stop()
		return
	end

	if not applyAudio() then
		return
	end

	sound.TimePosition = 0
	marks = {}
	sound:Play()
end

local function mark()
	if not sound.IsPlaying then
		return
	end

	local t = snap(sound.TimePosition)

	-- Evita marcas duplicadas por doble toque accidental.
	if #marks > 0 and t <= marks[#marks] then
		return
	end

	table.insert(marks, t)
end

local function undo()
	if #marks > 0 then
		table.remove(marks)
	end
end

-- Tap tempo: mide el bpm real de la cancion tocando al ritmo.
-- Resuelve el problema de fondo de tener un bpm supuesto en vez de medido.
local function tap()
	local now = os.clock()

	-- Si pasaron mas de 2 segundos, es una medicion nueva.
	if #tapTimes > 0 and now - tapTimes[#tapTimes] > 2 then
		tapTimes = {}
	end

	table.insert(tapTimes, now)

	if #tapTimes >= 4 then
		local total = tapTimes[#tapTimes] - tapTimes[1]
		local average = total / (#tapTimes - 1)
		bpm = 60 / average
	end
end

local function toggleQuantize()
	quantize = not quantize
end

-- Genera el texto del archivo del nivel, listo para pegar en VS Code.
local function printLevel()
	if #marks == 0 then
		warn("No hay marcas que imprimir.")
		return
	end

	local audioId = normalizeAudioId(audioBox.Text) or ""
	local name = #nameBox.Text > 0 and nameBox.Text or "Nivel nuevo"

	local out = {}
	table.insert(out, "return {")
	table.insert(out, string.format("\tname = %q,", name))
	table.insert(out, string.format("\taudioId = %q,", audioId))
	table.insert(out, string.format("\tbpm = %.2f,", bpm))
	table.insert(out, string.format("\tfirstBeatOffset = %s,", tostring(base.firstBeatOffset or 0)))
	table.insert(out, string.format("\tstudsPerBeat = %s,", tostring(base.studsPerBeat)))
	table.insert(out, "")
	table.insert(out, string.format("\t-- %d giros marcados a mano con el editor", #marks))
	table.insert(out, "\tturns = {")

	local row = {}
	for i, t in ipairs(marks) do
		table.insert(row, string.format("%.3f", t))
		if #row == 8 or i == #marks then
			table.insert(out, "\t\t" .. table.concat(row, ", ") .. ",")
			row = {}
		end
	end

	table.insert(out, "\t},")
	table.insert(out, "}")

	print("\n----- PEGA ESTO EN src/ReplicatedStorage/DancingLine/Levels/ -----\n")
	print(table.concat(out, "\n"))
	print("\n----- FIN -----\n")
end

-- Publica el nivel para la comunidad. El servidor revisa todo de nuevo
-- (rangos, orden de los giros, el nombre con el filtro de Roblox), asi que
-- aca solo se evitan los errores obvios antes de gastar el viaje.
local function publish()
	if #marks == 0 then
		publishLabel.Text = "no hay giros que publicar"
		return
	end

	if #nameBox.Text == 0 then
		publishLabel.Text = "ponle un nombre antes de publicar"
		return
	end

	local audioId = normalizeAudioId(audioBox.Text)
	if not audioId then
		publishLabel.Text = "pon el id del audio antes de publicar"
		return
	end

	publishLabel.Text = "publicando..."

	local ok, result = pcall(function()
		return publishRemote:InvokeServer({
			name = nameBox.Text,
			audioId = audioId,
			bpm = bpm,
			firstBeatOffset = base.firstBeatOffset or 0,
			studsPerBeat = base.studsPerBeat,
			turns = marks,
		})
	end)

	if not ok or typeof(result) ~= "table" then
		publishLabel.Text = "no se pudo publicar"
		return
	end

	if not result.ok then
		publishLabel.Text = result.error or "no se pudo publicar"
		return
	end

	publishLabel.Text = "publicado, codigo: " .. result.code
	print("Nivel publicado. Codigo para compartir: " .. result.code)

	-- El menu se armo antes de que este nivel existiera, asi que hay que
	-- avisarle o el autor no lo veria hasta volver a entrar al juego.
	if onPublished and result.level then
		onPublished(result.code, result.level)
	end
end

----------------------------------------------------------------------
-- Interfaz
----------------------------------------------------------------------

local function buildInterface()
	local player = Players.LocalPlayer

	gui = Instance.new("ScreenGui")
	gui.Name = "LevelEditorHUD"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.Parent = player:WaitForChild("PlayerGui")

	local panel = UI.panel(gui, {
		name = "EditorPanel",
		size = UDim2.new(0, 440, 0, 0),
		position = UDim2.new(0, 24, 0, 24),
		anchor = Vector2.new(0, 0),
		padding = 18, paddingX = 20,
	})
	panel.AutomaticSize = Enum.AutomaticSize.Y
	UI.list(panel, 6)

	UI.text(panel, {
		text = "EDITOR", size = 12, font = UI.font.bold, color = UI.color.inkDim,
		align = "Left", order = 0, height = 16,
	})
	titleLabel = UI.text(panel, {
		size = 24, font = UI.font.display, color = UI.color.accent, align = "Left",
		order = 1, height = 30,
	})
	timeLabel = UI.text(panel, {
		size = 38, font = UI.font.display, align = "Left", order = 2, height = 46,
	})
	marksLabel = UI.text(panel, {
		size = 15, font = UI.font.bold, align = "Left", order = 3, height = 20,
	})
	tempoLabel = UI.text(panel, {
		size = 15, font = UI.font.bold, align = "Left", order = 4, height = 20,
	})
	lastLabel = UI.text(panel, {
		size = 14, color = UI.color.inkDim, align = "Left", order = 5, height = 20,
	})

	-- Estado de la publicacion. Va aparte de lastLabel porque refresh()
	-- reescribe esa etiqueta en cada frame y se comeria el mensaje.
	publishLabel = UI.text(panel, {
		size = 14, font = UI.font.bold, color = UI.color.accent, align = "Left",
		order = 6, height = 22, wrap = true,
	})

	audioBox = UI.textBox(panel, {
		name = "AudioBox", order = 7, height = 38, size = 15,
		placeholder = "id del audio (número o rbxassetid://...)", text = base.audioId or "",
	})
	nameBox = UI.textBox(panel, {
		name = "NameBox", order = 8, height = 38, size = 15,
		placeholder = "nombre para publicar", text = base.name or "",
	})

	local help = UI.text(gui, {
		size = 14, color = UI.color.inkSoft, align = "Left", wrap = true,
		width = UDim2.new(1, -48, 0, 90), position = UDim2.new(0, 24, 1, -110),
		text = "P  reproducir / detener      Espacio o clic  marcar giro      Retroceso  borrar última\n"
			.. "Q  cuantizar      T  tap tempo      Enter  imprimir el nivel en Salida\n"
			.. "S  publicar para la comunidad      M  volver al menú",
	})
	help.TextYAlignment = Enum.TextYAlignment.Bottom
	help.TextStrokeTransparency = 0.7
end

----------------------------------------------------------------------
-- Arranque y apagado
----------------------------------------------------------------------

function LevelEditor.stop()
	if not active then
		return
	end
	active = false

	for _, connection in ipairs(connections) do
		connection:Disconnect()
	end
	table.clear(connections)

	if sound then
		sound:Stop()
		sound:Destroy()
		sound = nil
	end

	if gui then
		gui:Destroy()
		gui = nil
	end

	loadedAudioId = nil
	onExit = nil
	onPublished = nil
end

local function exit()
	local callback = onExit
	LevelEditor.stop()
	if callback then
		callback()
	end
end

--[[
	options.level       nivel del que partir (opcional). Sin el se empieza en
	                    blanco, que es como entra un jugador desde el menu.
	options.onExit      se llama al salir con M, despues de apagar el editor.
	options.onPublished se llama con (codigo, nivel) al publicar, para que el
	                    menu pueda mostrar el nivel recien hecho.
]]
function LevelEditor.start(options)
	if active then
		return
	end
	active = true

	options = options or {}
	onExit = options.onExit
	onPublished = options.onPublished

	local from = options.level or BLANK
	base = {
		name = from.name or "",
		audioId = from.audioId or "",
		bpm = from.bpm or BLANK.bpm,
		firstBeatOffset = from.firstBeatOffset or 0,
		studsPerBeat = from.studsPerBeat or BLANK.studsPerBeat,
	}

	marks = {}
	bpm = base.bpm
	quantize = true
	tapTimes = {}
	loadedAudioId = nil

	camera = workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = CFrame.lookAt(Vector3.new(0, 20, 30), Vector3.new(0, 0, 0))

	buildInterface()

	sound = Instance.new("Sound")
	sound.Name = "EditorTrack"
	sound.Volume = 0.6
	sound.Parent = camera

	table.insert(connections, UserInputService.InputBegan:Connect(function(input, processed)
		-- processed es true mientras se escribe en una caja de texto, que es
		-- justo lo que evita que escribir el nombre marque giros.
		if processed or not active then
			return
		end

		local key = input.KeyCode

		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
			or key == Enum.KeyCode.Space then
			mark()
		elseif key == Enum.KeyCode.P then
			togglePlay()
		elseif key == Enum.KeyCode.Backspace then
			undo()
		elseif key == Enum.KeyCode.Q then
			toggleQuantize()
		elseif key == Enum.KeyCode.T then
			tap()
		elseif key == Enum.KeyCode.Return or key == Enum.KeyCode.KeypadEnter then
			printLevel()
		elseif key == Enum.KeyCode.S then
			publish()
		elseif key == Enum.KeyCode.M then
			exit()
			return
		end

		refresh()
	end))

	table.insert(connections, RunService.RenderStepped:Connect(refresh))

	refresh()
end

return LevelEditor
