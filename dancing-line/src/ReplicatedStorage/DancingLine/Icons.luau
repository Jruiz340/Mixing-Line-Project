--[[
	Icons
	Los iconos PROPIOS del juego (03/11/2026): el dueño no quiere los emojis
	de siempre, sino dibujos con el estilo del juego (pegatina pastel con
	contorno oscuro y brillo). Están todos en UNA imagen subida a Roblox, una
	hoja de 10 columnas de casillas de 100 px (`assets/iconos/iconos.png`,
	dibujada por `assets/iconos/fuente/iconos.html`). El orden de LIST es el
	de la hoja: no cambiar uno sin el otro.

	Cómo se usa:
	- Icons.image(parent, "star", props) crea un ImageLabel con ese icono.
	- Icons.swap(label): si el texto de un TextLabel/TextButton es SOLO un
	  emoji que tiene icono propio (ver EMOJI), muestra el dibujo encima y
	  esconde el texto (el texto sigue siendo el emoji, así que el código que
	  lo lee o lo compara no cambia). Si el texto deja de serlo, lo deshace.
	- Icons.watch(root): hace swap con todo lo que hay y habrá debajo de
	  root (LineClient lo llama con el PlayerGui: así todo el juego usa los
	  iconos sin tocar cada pantalla). Una etiqueta con el atributo
	  KeepEmoji = true se deja como está.
	Los emojis que van DENTRO de una frase ("🎓 Academia") siguen siendo
	texto: Roblox no mete imágenes en mitad de un texto.
]]

local Icons = {}

-- 03/11/2026 (fase 5): colores más profundos y 4 iconos nuevos.
Icons.SHEET = "rbxassetid://121819129972123"
Icons.CELL = 100
Icons.COLUMNS = 10

Icons.LIST = {
	"close", "play", "check", "lock", "star", "heart", "note", "music", "sparkle", "bolt",
	"diamond", "crown", "trophy", "gift", "chart", "tag", "grad", "globe", "tools", "smile",
	"home", "gamepad", "palette", "compass", "fishing", "backpack", "bag", "folder", "repeat", "mail",
	"clipboard", "flag", "keyboard", "plus", "pawn", "stop", "teddy", "line", "tophat", "robot",
	"horse", "egg", "carrot", "milk", "bone", "comb", "scissors", "hand", "brick", "drop",
	"brush", "trash", "walk", "fly", "camera", "ribbon", "smoke", "snow", "bubbles", "fire",
	"rainbow", "confetti", "stardust", "comet", "cube", "orbit", "headphones", "partyhat", "wings", "halo",
	"fish", "none", "search", "timer", "coin", "warning", "paw", "person", "flower", "dragon",
	"rocket", "swirl", "cowboy", "wheat", "apple", "honey", "leaf", "bamboo", "boot", "penguin",
	"pig", "chick", "glasses", "catears", "vinyl", "antenna", "calendar",
}

Icons.INDEX = {}
for i, name in ipairs(Icons.LIST) do
	Icons.INDEX[name] = i - 1
end

-- Qué emoji se cambia por qué dibujo (sin el selector de variante U+FE0F).
Icons.EMOJI = {
	["✕"] = "close", ["❌"] = "close", ["✖"] = "close", ["✗"] = "close",
	["▶"] = "play",
	["✓"] = "check", ["✅"] = "check", ["☑"] = "check",
	["🔒"] = "lock",
	["⭐"] = "star", ["★"] = "star",
	["❤"] = "heart", ["♥"] = "heart", ["💜"] = "heart",
	["♪"] = "note", ["♩"] = "note",
	["🎵"] = "music", ["♫"] = "music", ["🎼"] = "music", ["♬"] = "music",
	["✨"] = "sparkle", ["✦"] = "sparkle", ["✧"] = "sparkle",
	["⚡"] = "bolt",
	["💎"] = "diamond", ["🔷"] = "diamond",
	["👑"] = "crown",
	["🏆"] = "trophy", ["🥇"] = "trophy", ["🏅"] = "trophy",
	["🎁"] = "gift",
	["📊"] = "chart",
	["🏷"] = "tag",
	["🎓"] = "grad",
	["🌍"] = "globe",
	["🛠"] = "tools",
	["😊"] = "smile", ["😄"] = "smile",
	["🏠"] = "home",
	["🎮"] = "gamepad",
	["🎨"] = "palette",
	["🧭"] = "compass",
	["🎣"] = "fishing",
	["🎒"] = "backpack",
	["🛍"] = "bag",
	["🗂"] = "folder",
	["🔁"] = "repeat", ["↻"] = "repeat",
	["📨"] = "mail",
	["📋"] = "clipboard",
	["🏁"] = "flag", ["🏳"] = "flag",
	["⌨"] = "keyboard",
	["➕"] = "plus",
	["♟"] = "pawn", ["♞"] = "pawn",
	["■"] = "stop", ["⏹"] = "stop",
	["🧸"] = "teddy", ["🐻"] = "teddy",
	["〰"] = "line",
	["🎩"] = "tophat",
	["🤖"] = "robot",
	["🐎"] = "horse",
	["🥚"] = "egg",
	["🥕"] = "carrot",
	["🥛"] = "milk",
	["🦴"] = "bone",
	["🪮"] = "comb",
	["✂"] = "scissors",
	["✋"] = "hand", ["👋"] = "hand",
	["🧱"] = "brick",
	["💧"] = "drop", ["💦"] = "drop",
	["🖌"] = "brush",
	["🗑"] = "trash",
	["👟"] = "walk", ["🚶"] = "walk", ["🏃"] = "walk",
	["🕊"] = "wings",
	["📷"] = "camera", ["🎥"] = "camera", ["📸"] = "camera",
	["🎀"] = "ribbon",
	["💨"] = "smoke",
	["❄"] = "snow", ["🧊"] = "cube",
	["🫧"] = "bubbles",
	["🔥"] = "fire",
	["🌈"] = "rainbow",
	["🎉"] = "confetti",
	["🌟"] = "stardust",
	["☄"] = "comet",
	["🪐"] = "orbit",
	["🎧"] = "headphones",
	["🥳"] = "partyhat",
	["😇"] = "halo",
	["🐟"] = "fish", ["🐠"] = "fish", ["🐡"] = "fish",
	["🚫"] = "none",
	["🔎"] = "search", ["🔍"] = "search",
	["⏱"] = "timer", ["⏳"] = "timer",
	["💰"] = "coin",
	["⚠"] = "warning", ["❗"] = "warning",
	["📅"] = "calendar",
	["🐾"] = "paw",
	["🧑"] = "person", ["🧍"] = "person",
	["🌸"] = "flower",
	["🐉"] = "dragon",
	["🚀"] = "rocket",
	["🌀"] = "swirl",
	["🤠"] = "cowboy",
	["🌾"] = "wheat",
	["🍎"] = "apple",
	["🍯"] = "honey",
	["🍃"] = "leaf", ["🍀"] = "leaf", ["🌿"] = "leaf", ["🍁"] = "leaf",
	["🎋"] = "bamboo",
	["👢"] = "boot",
	["🐧"] = "penguin",
	["🐷"] = "pig",
	["🐥"] = "chick", ["🐔"] = "chick",
	["😎"] = "glasses",
	["🐱"] = "catears",
	["💿"] = "vinyl", ["📀"] = "vinyl",
	["📡"] = "antenna",
}

-- El nombre del icono para un nombre ("star") o un emoji suelto ("⭐️").
function Icons.nameOf(text: string?): string?
	if type(text) ~= "string" or text == "" then
		return nil
	end
	if Icons.INDEX[text] then
		return text
	end
	local clean = string.gsub(string.gsub(text, "\u{FE0F}", ""), "^%s*(.-)%s*$", "%1")
	return Icons.EMOJI[clean]
end

-- Dónde está el icono en la hoja.
function Icons.rect(name: string): (Vector2, Vector2)
	local i = Icons.INDEX[name] or 0
	return Vector2.new((i % Icons.COLUMNS) * Icons.CELL, (i // Icons.COLUMNS) * Icons.CELL), Vector2.new(Icons.CELL, Icons.CELL)
end

-- Pone el icono `nameOrEmoji` en un ImageLabel/ImageButton. Devuelve si lo encontró.
function Icons.apply(img: any, nameOrEmoji: string): boolean
	local name = Icons.nameOf(nameOrEmoji)
	if not name then
		return false
	end
	local offset, size = Icons.rect(name)
	img.Image = Icons.SHEET
	img.ImageRectOffset = offset
	img.ImageRectSize = size
	img.ScaleType = Enum.ScaleType.Fit
	return true
end

-- Un ImageLabel con el icono. props: size, pos, anchor, z, name, transparency.
function Icons.image(parent: Instance?, nameOrEmoji: string, props: any?): ImageLabel
	props = props or {}
	local img = Instance.new("ImageLabel")
	img.Name = props.name or "Icon"
	img.BackgroundTransparency = 1
	img.Size = props.size or UDim2.fromScale(1, 1)
	img.Position = props.pos or UDim2.fromScale(0.5, 0.5)
	img.AnchorPoint = props.anchor or Vector2.new(0.5, 0.5)
	img.ImageTransparency = props.transparency or 0
	if props.z then
		img.ZIndex = props.z
	end
	Icons.apply(img, nameOrEmoji)
	img.Parent = parent
	return img
end

local SWAPPED = "_Icon"
local quiet = setmetatable({}, { __mode = "k" }) -- etiquetas que estamos tocando nosotros

local function hideText(label: any)
	quiet[label] = true
	label.TextTransparency = 1
	label.TextStrokeTransparency = 1
	quiet[label] = nil
end

-- Cambia el emoji suelto de una etiqueta por su dibujo (o lo deshace).
function Icons.swap(label: any): boolean
	if label:GetAttribute("KeepEmoji") then
		return false
	end
	local name = Icons.nameOf(label.Text)
	local img = label:FindFirstChild(SWAPPED)
	if not name then
		if img then
			img:Destroy()
			quiet[label] = true
			label.TextTransparency = label:GetAttribute("IconTextAlpha") or 0
			label.TextStrokeTransparency = label:GetAttribute("IconStrokeAlpha") or 1
			quiet[label] = nil
		end
		return false
	end
	if not img then
		label:SetAttribute("IconTextAlpha", label.TextTransparency)
		label:SetAttribute("IconStrokeAlpha", label.TextStrokeTransparency)
		img = Instance.new("ImageLabel")
		img.Name = SWAPPED
		img.BackgroundTransparency = 1
		img.ZIndex = label.ZIndex
		img.ImageTransparency = label.TextTransparency
		img.Parent = label
	end
	-- Del tamaño del emoji: toda la etiqueta si el texto se escala, y si
	-- no, un poco más que el tamaño de letra, alineado como el texto.
	if label.TextScaled then
		img.AnchorPoint = Vector2.new(0.5, 0.5)
		img.Position = UDim2.fromScale(0.5, 0.5)
		img.Size = UDim2.fromScale(1, 1)
	else
		local side = math.floor(label.TextSize * 1.15 + 0.5)
		local x = 0.5
		if label.TextXAlignment == Enum.TextXAlignment.Left then
			x = 0
		elseif label.TextXAlignment == Enum.TextXAlignment.Right then
			x = 1
		end
		img.AnchorPoint = Vector2.new(x, 0.5)
		img.Position = UDim2.fromScale(x, 0.5)
		img.Size = UDim2.fromOffset(side, side)
	end
	Icons.apply(img, name)
	hideText(label)
	return true
end

-- Vigila una etiqueta: si cambia su texto o la desvanecen, el dibujo la sigue.
-- (16/11/2026) tabla NORMAL, no de claves débiles: en Roblox Lua puede soltar la
-- clave de una instancia viva; se limpia al destruirse la instancia.
local watched = {}
local function follow(label: any)
	if watched[label] then
		return
	end
	watched[label] = true
	if typeof(label) == "Instance" then
		label.Destroying:Connect(function()
			watched[label] = nil
		end)
	end
	Icons.swap(label)
	label:GetPropertyChangedSignal("Text"):Connect(function()
		Icons.swap(label)
	end)
	label:GetPropertyChangedSignal("TextTransparency"):Connect(function()
		local img = label:FindFirstChild(SWAPPED)
		if img and not quiet[label] then
			-- Alguien la desvanece o la esconde: pasa el valor al dibujo.
			label:SetAttribute("IconTextAlpha", label.TextTransparency)
			img.ImageTransparency = label.TextTransparency
			hideText(label)
		end
	end)
end

function Icons.watch(root: Instance)
	local function consider(d: Instance)
		if d:IsA("TextLabel") or d:IsA("TextButton") then
			follow(d)
		end
	end
	for _, d in ipairs(root:GetDescendants()) do
		consider(d)
	end
	return root.DescendantAdded:Connect(consider)
end

return Icons
