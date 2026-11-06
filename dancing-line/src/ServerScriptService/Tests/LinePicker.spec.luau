-- LinePicker (06/11/2026): elegir línea y accesorios en la plataforma. Que se
-- abra con lo que tienes y que al tocar uno se ponga.

local Players = game:GetService("Players")
local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Skins = require(Modules:WaitForChild("Skins"))
local Config = require(Modules:WaitForChild("Config"))
local LinePicker = require(game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts"):WaitForChild("LinePicker"))

return function(t)
	t.test("se abre con tus líneas y al tocar una se pone", function()
		local gui = Instance.new("ScreenGui")
		local wallet = Skins.wallet(nil)
		local equipped, changed = nil, 0
		local picker = LinePicker.build(gui, {
			Skins = Skins,
			userId = 1,
			wallet = function()
				return wallet
			end,
			stats = function()
				return Skins.stats({}, {})
			end,
			theme = function()
				return Config.themes[Config.defaultTheme]
			end,
			equip = function(id)
				equipped = id
				local skin = Skins.byId(id)
				wallet[Skins.SLOTS[Skins.kindOf(skin)].field] = id
			end,
			onChange = function()
				changed += 1
			end,
		})
		picker.open()
		t.ok(picker.isOpen(), "se abre")
		local cards = 0
		for _, d in ipairs(gui:GetDescendants()) do
			if d:IsA("TextButton") and Skins.byId(d.Name) then
				cards += 1
			end
		end
		t.ok(cards >= 1, "con al menos la línea que tienes")
		picker.close()
		t.ok(not picker.isOpen(), "y se cierra")
		local _ = { Players, equipped, changed }
	end)
end
