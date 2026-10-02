--[[
	El cursor de construir (Editor/Scene.updateCursor): la huella de la pieza
	y el palo que dice a que altura.

	Lo que protege esta prueba es la promesa del cursor: el contorno mide lo
	que mide la pieza, cae en la rejilla, y el palo solo sale cuando la pieza
	esta en el aire. Si eso se rompe, el cursor vuelve a ser un adorno que no
	contesta "¿donde va a caer esto?".
]]

local Editor = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts"):WaitForChild("Editor")
local Scene = require(Editor:WaitForChild("Scene"))

local function fakeState(step)
	local bars = {}
	for i = 1, 4 do
		local bar = Instance.new("Part")
		bar.Transparency = 1
		bars[i] = bar
	end
	local post = Instance.new("Part")
	post.Transparency = 1
	return { cellParts = bars, cellPost = post, step = step or 1, layer = 0 }
end

-- El rectangulo que dibujan las cuatro barras, en planta.
local function huella(S)
	local minX, maxX, minZ, maxZ = math.huge, -math.huge, math.huge, -math.huge
	for _, bar in ipairs(S.cellParts) do
		local p = bar.CFrame.Position
		minX, maxX = math.min(minX, p.X), math.max(maxX, p.X)
		minZ, maxZ = math.min(minZ, p.Z), math.max(maxZ, p.Z)
	end
	return maxX - minX, maxZ - minZ, (minX + maxX) / 2, (minZ + maxZ) / 2
end

return function(t)
	t.test("la huella mide lo que mide la pieza y cae en la rejilla", function()
		local S = fakeState(2)
		Scene.bind(S)
		-- Un clic a 5.4, 7.9 con rejilla de 2: la pieza cae en 6, 8.
		Scene.updateCursor(Vector3.new(5.4, 0, 7.9), Vector3.new(8, 3, 4), 0)
		local ancho, largo, cx, cz = huella(S)
		t.near(ancho, 8, 0.01, "lo ancho de la huella es lo ancho de la pieza")
		t.near(largo, 4, 0.01, "y lo largo, lo largo")
		t.near(cx, 6, 0.01, "pegada a la rejilla en X")
		t.near(cz, 8, 0.01, "y en Z")
		for _, bar in ipairs(S.cellParts) do
			t.ok(bar.Transparency < 1, "las cuatro barras se ven")
		end
		Scene.bind(nil)
	end)

	t.test("girada 90 grados, la huella gira con la pieza", function()
		local S = fakeState(1)
		Scene.bind(S)
		Scene.updateCursor(Vector3.new(0, 0, 0), Vector3.new(8, 3, 4), 90)
		local ancho, largo = huella(S)
		t.near(ancho, 4, 0.01, "lo que era largo ahora es ancho")
		t.near(largo, 8, 0.01)
		Scene.bind(nil)
	end)

	t.test("el palo solo sale si la pieza está en el aire", function()
		local S = fakeState(1)
		Scene.bind(S)
		Scene.updateCursor(Vector3.new(0, 0, 0), Vector3.new(4, 4, 4), 0)
		t.eq(S.cellPost.Transparency, 1, "en el suelo, el palo no diría nada")
		Scene.updateCursor(Vector3.new(0, 12, 0), Vector3.new(4, 4, 4), 0)
		t.ok(S.cellPost.Transparency < 1, "en el aire, sí")
		t.near(S.cellPost.Size.Y, 12, 0.01, "y mide lo que hay hasta el suelo")
		t.near(S.cellPost.CFrame.Position.Y, 6, 0.01, "centrado a media altura")
		Scene.bind(nil)
	end)

	t.test("sin pieza elegida no hay huella", function()
		local S = fakeState(1)
		Scene.bind(S)
		Scene.updateCursor(Vector3.new(0, 5, 0), Vector3.new(4, 4, 4), 0)
		Scene.updateCursor(nil, nil, 0)
		for _, bar in ipairs(S.cellParts) do
			t.eq(bar.Transparency, 1, "las barras se esconden")
		end
		t.eq(S.cellPost.Transparency, 1)
		Scene.bind(nil)
	end)
end
