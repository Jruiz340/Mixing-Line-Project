-- Calibrate: el retraso es la mediana de lo tarde que se toca.

local Calibrate = require(game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts"):WaitForChild("Calibrate"))

return function(t)
	t.test("offsetFrom: mediana, sin negativos y sin toques sueltos", function()
		local beats = { 10, 10.6, 11.2, 11.8, 12.4, 13.0 }
		local taps = { 10.08, 10.69, 11.27, 11.88, 12.5, 13.07 }
		t.near(Calibrate.offsetFrom(taps, beats), 0.08, 0.01)
		-- Un toque desastroso no mueve la mediana.
		local wild = table.clone(taps)
		wild[3] = 11.2 + 0.29
		t.near(Calibrate.offsetFrom(wild, beats), 0.08, 0.02)
		-- Tocar antes no da retraso negativo.
		t.eq(Calibrate.offsetFrom({ 9.95, 10.55, 11.15, 11.75 }, beats), 0)
		-- Muy pocos toques: nada.
		t.eq(Calibrate.offsetFrom({ 10.1 }, beats), nil)
	end)
end
