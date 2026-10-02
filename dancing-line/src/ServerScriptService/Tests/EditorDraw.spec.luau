-- Pintar el camino (Editor/Draw): de un clic en el suelo sale un giro,
-- con su segundo y su sentido.

local Editor = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts"):WaitForChild("Editor")
local Draw = require(Editor:WaitForChild("Draw"))

return function(t)
	t.test("head: en un lienzo en blanco la linea sale del origen hacia +X", function()
		local corner, lastTime, dir = Draw.head({}, 10, nil)
		t.near(corner, Vector3.zero)
		t.eq(lastTime, 0)
		t.near(dir, Vector3.new(1, 0, 0))
	end)

	t.test("turnAt: el largo del tramo es el segundo del giro", function()
		-- A 10 studs por segundo, pinchar a 25 studs = giro en el 2.5.
		local turn = Draw.turnAt({}, 10, nil, Vector3.new(25, 0, 0))
		t.ok(turn)
		t.near(turn.t, 2.5)
		t.near(turn.at, Vector3.new(25, 0, 0))
	end)

	t.test("turnAt: el lado del clic decide por donde sigue", function()
		-- Yendo hacia +X, pinchar hacia +Z dobla a un lado...
		local derecha = Draw.turnAt({}, 10, nil, Vector3.new(20, 0, 8))
		t.eq(derecha.spin, 1)
		-- ...y hacia -Z, al otro.
		local izquierda = Draw.turnAt({}, 10, nil, Vector3.new(20, 0, -8))
		t.eq(izquierda.spin, -1)
	end)

	t.test("turnAt: no vale pinchar detras ni pegado a la esquina", function()
		t.no(Draw.turnAt({}, 10, nil, Vector3.new(-5, 0, 0)), "detras")
		t.no(Draw.turnAt({}, 10, nil, Vector3.new(1, 0, 0)), "demasiado corto")
	end)

	t.test("append: la ruta crece y se puede doblar dos veces al mismo lado", function()
		local times, spins = {}, nil
		times, spins = Draw.append(times, spins, { t = 2, spin = 1 })
		t.eq(#times, 1)
		t.no(spins, "un giro al lado de siempre no necesita lista")

		-- El segundo clic cae al MISMO lado: eso ya no es la alternancia.
		times, spins = Draw.append(times, spins, { t = 4, spin = 1 })
		t.eq(#times, 2)
		t.ok(spins)
		t.eq(spins[2], 1)
	end)

	t.test("turnAt: despues de un giro, el eje es el nuevo", function()
		-- Primer tramo hacia +X hasta 20; giro hacia +Z.
		local times, spins = Draw.append({}, nil, { t = 2, spin = 1 })
		-- Ahora la linea va por +Z desde (20, 0, 0): pinchar en (20, 0, 50).
		local turn = Draw.turnAt(times, 10, spins, Vector3.new(20, 0, 50))
		t.ok(turn)
		t.near(turn.t, 7, 1e-6, "2 s + 50 studs / 10 = 7")
		t.near(turn.at, Vector3.new(20, 0, 50))
	end)

	--[[
		Corregir sin deshacerlo todo: pinchar sobre una esquina que quedo
		mal la quita, y el resto del camino se queda.
	]]
	t.test("cornerAt: dice que giro hay pinchado", function()
		-- Giros a los 2 y 4 s a 10 st/s: esquinas en (20,0,0) y (20,0,20).
		local times, spins = Draw.append({}, nil, { t = 2, spin = 1 })
		times, spins = Draw.append(times, spins, { t = 4, spin = -1 })
		t.eq(Draw.cornerAt(times, 10, spins, Vector3.new(20, 0, 1)), 1)
		t.eq(Draw.cornerAt(times, 10, spins, Vector3.new(20, 0, 19)), 2)
		t.no(Draw.cornerAt(times, 10, spins, Vector3.new(90, 0, 90)), "lejos de todo")
	end)

	t.test("removeAt: quita ese giro y deja el resto", function()
		local times, spins = Draw.append({}, nil, { t = 2, spin = 1 })
		times, spins = Draw.append(times, spins, { t = 4, spin = 1 })
		times, spins = Draw.append(times, spins, { t = 6, spin = 1 })
		times, spins = Draw.removeAt(times, spins, 2)
		t.eq(#times, 2)
		t.eq(times[1], 2)
		t.eq(times[2], 6, "el tercero se corrio al segundo sitio")
	end)

	t.test("pop: deshacer el ultimo trazo", function()
		local times, spins = Draw.append({}, nil, { t = 2, spin = 1 })
		times, spins = Draw.append(times, spins, { t = 4, spin = 1 })
		times, spins = Draw.pop(times, spins)
		t.eq(#times, 1)
		t.no(spins, "al quitar el raro vuelve a ser la alternancia")
	end)
end
