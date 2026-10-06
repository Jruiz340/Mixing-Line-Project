-- El taller del editor (Editor/Workshop): el lienzo que no se acaba.

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Config = require(Modules:WaitForChild("Config"))
local Editor = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts"):WaitForChild("Editor")
local Workshop = require(Editor:WaitForChild("Workshop"))

return function(t)
	--[[
		Lo que hace que el lienzo no tenga orilla: las baldosas se van
		borrando hacia fuera y la ultima vuelta es invisible del todo. Si
		alguna vez el anillo de fuera dejara de ser 1, se veria el borde de
		la "placa" y volveria justo lo que se quiso quitar.
	]]
	t.test("lienzo: se desvanece hacia fuera y el borde es invisible", function()
		t.ok(Workshop.fadeFor(0) < 1, "debajo de la camara el suelo se ve")
		t.eq(Workshop.fadeFor(Workshop.RINGS), 1, "el anillo de fuera no se ve: no hay orilla")
		local antes = Workshop.fadeFor(0)
		for anillo = 1, Workshop.RINGS do
			local ahora = Workshop.fadeFor(anillo)
			t.ok(ahora > antes, "cada anillo se ve menos que el de dentro")
			antes = ahora
		end
	end)

	t.test("lienzo: por debajo del camino, para no pelearse con el", function()
		-- El borde del camino va a -0.45; el lienzo tiene que quedar debajo.
		t.ok(Workshop.CANVAS_Y < -0.45 - Config.pathHeight, "el lienzo no toca el camino")
		-- Y por encima de la mitad del suelo del paisaje, que lo tapa.
		t.ok(Workshop.CANVAS_Y > -7, "pero no tan abajo que se pierda de vista")
	end)

	t.test("clima: los tres estados dan la vuelta y tienen nombre", function()
		t.eq(#Workshop.WEATHERS, 3)
		for _, kind in ipairs(Workshop.WEATHERS) do
			t.ok(#Workshop.describeWeather(kind) > 0, "cada clima se llama de algo")
		end
		t.eq(Workshop.describeWeather("nada"), "Sin clima")
	end)

	--[[
		La niebla del taller tiene un trabajo concreto: que la plaza no se
		asome por el horizonte. La plaza esta en Lobby.ORIGIN y su borde (el
		de las zonas, con sus penascos) es el anillo exterior de las zonas.
		Desde el 10/10/2026 la plaza esta a unos 12700 del origen.
	]]
	t.test("niebla del taller: la plaza queda fuera de la vista", function()
		local Lobby = require(Modules:WaitForChild("Lobby"))
		local borde = (Lobby.BIOME_RING and Lobby.BIOME_RING.outer or 900) + 300
		local distancia = Lobby.ORIGIN.Magnitude
		t.ok(Workshop.FOG_END < distancia - borde, "la niebla acaba antes de que empiece la plaza")
		t.ok(distancia - borde > 8000, "un nivel largo no llega a la plaza")
	end)
end
