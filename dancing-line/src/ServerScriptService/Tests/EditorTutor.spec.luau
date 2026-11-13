--[[
	EditorTutor: la clase del Profe Noob. No se mira si es bonita (eso, en
	Studio): se mira que cada paso tenga su dibujo, su gesto y su texto,
	que los dibujos se armen sin romperse, y que lo que ensena exista de
	verdad en el editor (las teclas que nombra estan en su Ayuda).
]]

local StarterScripts = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
local EditorTutor = require(StarterScripts:WaitForChild("EditorTutor"))
local Help = require(StarterScripts:WaitForChild("Editor"):WaitForChild("Help"))

local GESTURES = { idle = true, talk = true, wave = true, point = true, think = true, jump = true, clap = true, thumbs = true, stretch = true, scratch = true }

return function(t)
	t.test("ocho capitulos, y el ultimo paso es el diploma", function()
		-- (13/11/2026: + "El taller pro", lo nuevo del editor)
		t.eq(#EditorTutor.CHAPTERS, 8)
		local last = EditorTutor.STEPS[#EditorTutor.STEPS].step
		t.ok(last.final, "el diploma al final")
		t.ok(#EditorTutor.STEPS >= 20, "a fondo: " .. #EditorTutor.STEPS .. " pasos")
	end)

	t.test("cada paso tiene dibujo, gesto, titulo y texto", function()
		for _, entry in ipairs(EditorTutor.STEPS) do
			local step = entry.step
			t.ok(EditorTutor.ART[step.art], "dibujo: " .. tostring(step.art))
			t.ok(GESTURES[step.gesture], "gesto: " .. tostring(step.gesture))
			t.ok(step.title and #step.title > 0, "titulo")
			t.ok(step.say and #step.say > 20, "texto de " .. step.title)
		end
	end)

	t.test("cada dibujo se arma sin romperse", function()
		for name, art in pairs(EditorTutor.ART) do
			local canvas = Instance.new("Frame")
			local ok, err = pcall(art, canvas, function()
				return false
			end, { name = "Prueba" })
			t.ok(ok, name .. ": " .. tostring(err))
			t.ok(#canvas:GetChildren() > 0, name .. " dibuja algo")
		end
	end)

	t.test("el profe con avatar se arma, gesticula y se queda de pie en su sitio", function()
		-- Un avatar de mentira: raiz, torso, cabeza con cuello y mano.
		local template = Instance.new("Model")
		local humanoid = Instance.new("Humanoid")
		humanoid.Parent = template
		local function part(name, size)
			local p = Instance.new("Part")
			p.Name = name
			p.Size = size
			p.Parent = template
			return p
		end
		part("HumanoidRootPart", Vector3.new(2, 2, 1))
		local torso = part("UpperTorso", Vector3.new(2, 2, 1))
		local head = part("Head", Vector3.new(1.2, 1.2, 1.2))
		part("RightHand", Vector3.new(0.5, 0.5, 0.5))
		local neck = Instance.new("Motor6D")
		neck.Name = "Neck"
		neck.Part0 = torso
		neck.Part1 = head
		neck.Parent = head
		local spot = CFrame.new(10, 1, 20)
		local folder = Instance.new("Folder")
		local profe = EditorTutor.makeAvatarProfe(folder, spot, template)
		t.ok(profe, "se arma")
		t.ok(profe.parts.Head and profe.parts.Torso)
		for _, gesture in ipairs({ "idle", "talk", "wave", "point", "think", "jump", "clap", "thumbs" }) do
			profe.gesture = gesture
			profe.talking = gesture == "talk"
			for k = 1, 5 do
				profe.apply(1 / 30, k / 30, Vector3.new(14, 4, 28))
			end
		end
		local placed = profe.model:FindFirstChild("HumanoidRootPart")
		t.ok(placed.Anchored, "la raiz anclada")
		local flat = (placed.CFrame.Position - spot.Position) * Vector3.new(1, 0, 1)
		t.ok(flat.Magnitude < 0.01, "en su sitio")
		t.ok(placed.CFrame.Position.Y > spot.Position.Y, "de pie sobre el suelo")
	end)

	t.test("las teclas que ensena estan en la Ayuda del editor", function()
		local help = ""
		for _, section in ipairs(Help) do
			for _, line in ipairs(section.lines) do
				help ..= line .. "\n"
			end
		end
		local keys = { "Ctrl+Z", "Ctrl+D", "Ctrl+S", "Shift+P", "F:", "G:", "V:", "H:", "C:", "Supr", "R:", "[ / ]" }
		for _, key in ipairs(keys) do
			t.ok(string.find(help, key, 1, true) ~= nil, "la Ayuda nombra " .. key)
		end
	end)
end
