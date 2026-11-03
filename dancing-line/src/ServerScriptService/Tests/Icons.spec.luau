-- Icons: los iconos propios del juego (la hoja subida y el cambio de emojis).

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Icons = require(Modules:WaitForChild("Icons"))

return function(t)
	t.test("la hoja: nombres únicos y todos caben en 1024", function()
		local seen = {}
		for i, name in ipairs(Icons.LIST) do
			t.no(seen[name], "repetido: " .. name)
			seen[name] = true
			local offset, size = Icons.rect(name)
			t.ok(offset.X + size.X <= 1000 and offset.Y + size.Y <= 1024, name .. " se sale de la hoja")
			t.eq(Icons.INDEX[name], i - 1)
		end
		t.eq(#Icons.LIST, 93)
		t.ok(string.find(Icons.SHEET, "^rbxassetid://%d+$"), "la hoja está subida")
	end)

	t.test("cada emoji apunta a un icono que existe", function()
		for emoji, name in pairs(Icons.EMOJI) do
			t.ok(Icons.INDEX[name], emoji .. " -> " .. name .. " no está en la hoja")
		end
	end)

	t.test("nameOf: nombres, emojis con variante y espacios; frases no", function()
		t.eq(Icons.nameOf("star"), "star")
		t.eq(Icons.nameOf("⭐"), "star")
		t.eq(Icons.nameOf("❄️"), "snow", "con el selector U+FE0F")
		t.eq(Icons.nameOf(" 🎣 "), "fishing")
		t.eq(Icons.nameOf("🎓 Academia"), nil, "dentro de una frase se queda como texto")
		t.eq(Icons.nameOf(""), nil)
		t.eq(Icons.nameOf(nil), nil)
	end)

	t.test("los iconos de la tienda (estelas, adornos, categorías) tienen dibujo", function()
		for _, e in ipairs({ "🚫", "🎀", "💨", "✨", "❄️", "🫧", "⚡", "🔥", "🌈", "🎉", "🌟", "☄️", "🧊", "🎵", "🪐",
			"💎", "⭐", "🎧", "🥳", "🕊️", "😇", "👑", "🐟", "🧸", "〰️", "🎩", "🎒", "🐾", "🧑", "🌸", "🐉", "🚀", "🌀" }) do
			t.ok(Icons.nameOf(e), e .. " sin icono")
		end
	end)

	t.test("swap: cambia el emoji suelto por el dibujo y lo deshace", function()
		local label = Instance.new("TextLabel")
		label.Text = "🥕"
		label.TextSize = 20
		t.ok(Icons.swap(label))
		local img = label:FindFirstChild("_Icon")
		t.ok(img, "pone el dibujo")
		t.eq(img.Image, Icons.SHEET)
		t.eq(label.TextTransparency, 1, "esconde el emoji")
		t.eq(label.Text, "🥕", "el texto no cambia")
		label.Text = "Hola"
		t.no(Icons.swap(label))
		t.no(label:FindFirstChild("_Icon"), "quita el dibujo")
		t.eq(label.TextTransparency, 0, "vuelve a verse el texto")
		local keep = Instance.new("TextLabel")
		keep.Text = "♪"
		keep:SetAttribute("KeepEmoji", true)
		t.no(Icons.swap(keep), "KeepEmoji se respeta")
	end)
end
