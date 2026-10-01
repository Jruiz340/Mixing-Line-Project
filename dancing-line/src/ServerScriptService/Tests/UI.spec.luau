-- UI: la paleta sale del tema; el modo oscuro la hunde hacia la noche.

local StarterPlayer = game:GetService("StarterPlayer")
local Scripts = StarterPlayer:WaitForChild("StarterPlayerScripts")
local UI = require(Scripts:WaitForChild("UI"))
local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Lobby = require(Modules:WaitForChild("Lobby"))

local function luminance(c)
	return 0.2126 * c.R + 0.7152 * c.G + 0.0722 * c.B
end

return function(t)
	t.test("modo oscuro: paneles oscuros y tinta clara sobre un tema claro", function()
		local was = UI.dark
		UI.dark = false
		local day = UI.paletteFor(Lobby.theme)
		UI.dark = true
		local night = UI.paletteFor(Lobby.theme)
		UI.dark = was
		t.ok(luminance(day.panel) > 0.6, "de dia el panel es claro")
		t.ok(luminance(night.panel) < 0.3, "de noche el panel es oscuro")
		t.ok(luminance(night.ink) > 0.8, "y la tinta, clara")
		t.eq(night.accent, day.accent)
	end)

	t.test("el lobby tiene su noche", function()
		t.eq(Lobby.themeFor(false), Lobby.theme)
		local night = Lobby.themeFor(true)
		t.ok(luminance(night.fog) < 0.2)
		t.eq(night.path, Lobby.theme.path)
	end)
end
