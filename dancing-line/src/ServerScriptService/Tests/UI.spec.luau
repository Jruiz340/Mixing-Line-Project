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
	-- Desde el gran rediseño (03/11/2026) los menús son SIEMPRE oscuros y
	-- cálidos (nada de vidrio blanco); de noche, aún más.
	t.test("menús oscuros con tinta clara, de día y (más) de noche", function()
		local was = UI.dark
		UI.dark = false
		local day = UI.paletteFor(Lobby.theme)
		UI.dark = true
		local night = UI.paletteFor(Lobby.theme)
		UI.dark = was
		t.ok(luminance(day.panel) < 0.35, "de día el panel también es oscuro")
		t.ok(luminance(day.ink) > 0.75, "con tinta clara")
		t.ok(luminance(night.panel) <= luminance(day.panel) + 1e-6, "de noche, igual o más oscuro")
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
