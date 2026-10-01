-- Copiar y pegar estado (Editor/Actions): el comportamiento de una pieza
-- pasa a otras sin moverlas, y todo es un Ctrl+Z.

local Editor = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts"):WaitForChild("Editor")
local Actions = require(Editor:WaitForChild("Actions"))
local History = require(Editor:WaitForChild("History"))
local Selection = require(Editor:WaitForChild("Selection"))
local Timeline = require(Editor:WaitForChild("Timeline"))
local Scene = require(Editor:WaitForChild("Scene"))
local Common = require(Editor:WaitForChild("Common"))

local function stableIdentity()
	local parent, child = Instance.new("Folder"), Instance.new("Folder")
	child.Parent = parent
	return ({ [child] = true })[parent:GetChildren()[1]] == true
end

local function newState()
	local S = {
		scene = Instance.new("Model"), grid = Instance.new("Folder"), selected = {}, boxes = {},
		undo = {}, redo = {}, time = 0, step = 2,
		data = { meta = { bpm = 120 }, turns = { 1, 2 }, objects = {} },
	}
	Actions.bind(S)
	History.bind(S)
	Selection.bind(S)
	Timeline.bind(S)
	Scene.bind(S)
	Common.bind(S)
	return S
end

local function block(S, at, color)
	local p = Instance.new("Part")
	p.Size = Vector3.new(2, 2, 2)
	p.CFrame = CFrame.new(at)
	p.Color = color
	p.Parent = S.scene
	return p
end

return function(t)
	if not stableIdentity() then
		t.test("estado (se salta: Lune no da identidad estable a las instancias)", function() end)
		return
	end

	t.test("copiar y pegar estado: atributos y color, sin mover", function()
		local S = newState()
		local source = block(S, Vector3.new(0, 1, 0), Color3.new(1, 0, 0))
		source:SetAttribute("Anim", "drop")
		source:SetAttribute("At", 2.5)
		source:SetAttribute("Group", 3)
		local target = block(S, Vector3.new(10, 1, 0), Color3.new(0, 0, 1))
		target:SetAttribute("Solid", true)
		S.selected = { [source] = true }
		t.ok(Actions.copyState())
		S.selected = { [target] = true }
		t.ok(Actions.pasteState())
		t.eq(target:GetAttribute("Anim"), "drop")
		t.eq(target:GetAttribute("At"), 2.5)
		t.eq(target:GetAttribute("Group"), 3)
		t.eq(target:GetAttribute("Solid"), nil, "lo que el original no tenia se quita")
		t.eq(target.Color, Color3.new(1, 0, 0))
		t.near((target.CFrame.Position - Vector3.new(10, 1, 0)).Magnitude, 0, 1e-6, "no se mueve")
	end)

	t.test("sin nada copiado o sin nada elegido no hace nada", function()
		local S = newState()
		local p = block(S, Vector3.new(0, 1, 0), Color3.new(1, 1, 1))
		S.selected = { [p] = true }
		t.no(Actions.pasteState())
		S.selected = {}
		t.no(Actions.copyState())
	end)
end
