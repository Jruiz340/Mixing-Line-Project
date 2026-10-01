-- Canales de color: el formato (LevelData) y el editor (Editor/Channels).

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local LevelData = require(Modules:WaitForChild("LevelData"))
local Editor = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts"):WaitForChild("Editor")
local Channels = require(Editor:WaitForChild("Channels"))
local Actions = require(Editor:WaitForChild("Actions"))
local History = require(Editor:WaitForChild("History"))
local Selection = require(Editor:WaitForChild("Selection"))
local Timeline = require(Editor:WaitForChild("Timeline"))
local Scene = require(Editor:WaitForChild("Scene"))
local Common = require(Editor:WaitForChild("Common"))

local RED, BLUE = Color3.fromRGB(255, 0, 0), Color3.fromRGB(0, 0, 255)

local function newState()
	local S = {
		scene = Instance.new("Model"),
		grid = Instance.new("Folder"),
		selected = {},
		boxes = {},
		undo = {},
		redo = {},
		time = 0,
		step = 2,
		data = { meta = { bpm = 120 }, turns = {}, objects = {} },
	}
	for _, m in ipairs({ Channels, Actions, History, Selection, Timeline, Scene, Common }) do
		(m :: any).bind(S)
	end
	-- Deshacer con cambios de paleta redibuja la ruta: en la prueba no hace falta.
	return S
end

local function block(S, name, color)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = Vector3.new(2, 2, 2)
	p.Color = color
	p.Parent = S.scene
	return p
end

local function same(a, b)
	return (Vector3.new(a.R, a.G, a.B) - Vector3.new(b.R, b.G, b.B)).Magnitude < 0.01
end

return function(t)
	t.test("la frontera limpia meta.channels", function()
		local data = LevelData.sanitize({ meta = { channels = {
			{ id = 1, c = { 255, 0, 0 } }, { id = 1, c = { 0, 0, 0 } }, { id = 99, c = { 1, 1, 1 } }, { id = 2, c = "x" }, { id = 3, c = { 0, 0, 255 } },
		} }, turns = {}, objects = {} })
		t.eq(#data.meta.channels, 2)
		t.eq(data.meta.channels[1].id, 1)
		t.eq(data.meta.channels[2].id, 3)
		t.no(LevelData.sanitize({ meta = {}, turns = {}, objects = {} }).meta.channels)
	end)

	t.test("al construir, cada pieza toma el color de su canal (el de la parte manda)", function()
		local data = LevelData.sanitize({
			meta = { channels = { { id = 1, c = { 255, 0, 0 } }, { id = 2, c = { 0, 0, 255 } } } },
			turns = {},
			objects = {
				{ t = "part", p = { 0, 0, 0 }, c = { 9, 9, 9 }, a = { Channel = 1 } },
				{ t = "model", n = "M", a = { Channel = 2 }, parts = {
					{ t = "part", p = { 1, 0, 0 }, c = { 9, 9, 9 } },
					{ t = "part", p = { 2, 0, 0 }, c = { 9, 9, 9 }, a = { Channel = 1 } },
				} },
			},
		})
		local model = LevelData.buildModel(data, "S")
		local loose, group
		for _, child in ipairs(model:GetChildren()) do
			if child:IsA("Model") then group = child else loose = child end
		end
		t.ok(same(loose.Color, RED))
		local reds, blues = 0, 0
		for _, p in ipairs(group:GetChildren()) do
			if same(p.Color, RED) then reds += 1 elseif same(p.Color, BLUE) then blues += 1 end
		end
		t.eq(reds, 1, "la parte con su propio canal")
		t.eq(blues, 1, "la que hereda el del Model")
		model:Destroy()
	end)

	t.test("editor: asignar no cambia el color; cambiar el canal cambia todas", function()
		local S = newState()
		local a = block(S, "A", RED)
		local b = block(S, "B", RED)
		local c = block(S, "C", RED)
		S.selected = { [a] = true, [b] = true }
		t.eq(Channels.assign(1), 2)
		t.ok(same(a.Color, RED), "el canal nuevo toma el color de la primera")
		Channels.setColor(1, BLUE)
		t.ok(same(S.scene:FindFirstChild("A").Color, BLUE))
		t.ok(same(S.scene:FindFirstChild("B").Color, BLUE))
		t.ok(same(c.Color, RED), "lo que no esta en el canal no cambia")
		t.eq(#Channels.members(1), 2)
	end)

	t.test("pintar a mano saca la pieza del canal", function()
		local S = newState()
		local a = block(S, "A", RED)
		S.selected = { [a] = true }
		Channels.assign(1)
		Actions.paintSelection(BLUE, nil)
		t.no(a:GetAttribute("Channel"))
		t.eq(#Channels.members(1), 0)
	end)

	t.test("los datos guardan el canal y la paleta viaja en meta", function()
		local S = newState()
		local a = block(S, "A", RED)
		S.selected = { [a] = true }
		Channels.assign(3)
		local data = History.serialize()
		t.eq(data[1].a.Channel, 3)
		t.eq(S.data.meta.channels[1].id, 3)
	end)
end
