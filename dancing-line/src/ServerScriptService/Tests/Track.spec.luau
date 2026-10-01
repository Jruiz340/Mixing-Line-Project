-- Track: donde esta la linea siguiendo la ruta. Es lo que el editor y el
-- plugin dibujan, asi que tiene que coincidir con el camino que construye
-- PathBuilder (si no, el editor miente).

local Modules = game:GetService("ReplicatedStorage"):WaitForChild("DancingLine")
local Config = require(Modules:WaitForChild("Config"))
local Track = require(Modules:WaitForChild("Track"))
local PathBuilder = require(Modules:WaitForChild("PathBuilder"))
local Chart = require(Modules:WaitForChild("Chart"))

local X, Z = Vector3.new(1, 0, 0), Vector3.new(0, 0, 1)

return function(t)
	local track = Track.of({ 1, 3, 4 }, 10)

	t.test("antes del primer giro avanza en +X desde el origen", function()
		local pos, dir, segment = Track.positionAt(track, 0.5)
		t.near(pos, Vector3.new(5, 0, 0))
		t.eq(dir, X)
		t.eq(segment, 1)
	end)

	t.test("despues de un giro avanza en +Z desde la esquina", function()
		local pos, dir, segment = Track.positionAt(track, 2)
		t.near(pos, Vector3.new(10, 0, 10))
		t.eq(dir, Z)
		t.eq(segment, 2)
	end)

	t.test("justo en el giro ya va por el tramo nuevo, en la esquina", function()
		local pos, dir = Track.positionAt(track, 3)
		t.near(pos, Vector3.new(10, 0, 20))
		t.eq(dir, X)
	end)

	t.test("despues del ultimo giro sigue recta por el tramo final", function()
		local pos, dir, segment = Track.positionAt(track, 5)
		t.near(pos, Vector3.new(20, 0, 30))
		t.eq(dir, Z)
		t.eq(segment, 4)
	end)

	t.test("sin giros va recta en +X", function()
		local pos, dir = Track.positionAt(Track.of({}, 7), 2)
		t.near(pos, Vector3.new(14, 0, 0))
		t.eq(dir, X)
	end)

	t.test("la cabeza va a media altura de la linea", function()
		t.near(Track.headAt(track, 0.5), Vector3.new(5, Config.lineHeight / 2, 0))
	end)

	t.test("PathBuilder dibuja un nivel sin giros (una recta)", function()
		local holder = Instance.new("Folder")
		local model, corners, segments, times = PathBuilder.build(holder, { bpm = 120, studsPerBeat = 7, turns = {} })
		t.eq(#times, 0)
		t.eq(#segments, 0)
		t.eq(#corners, 0)
		t.ok(#model:GetChildren() > 0, "al menos el tramo final")
		holder:Destroy()
	end)

	t.test("coincide con los tramos que construye PathBuilder (Tutorial)", function()
		local level = Chart.getLevel("Tutorial")
		local holder = Instance.new("Folder")
		local model, corners, segments, times, speed = PathBuilder.build(holder, level)
		local route = Track.of(times, speed)
		for i, seg in ipairs(segments) do
			t.near(Track.positionAt(route, seg.startTime), seg.startPos, 1e-3, "inicio del tramo " .. i)
			local mid = (seg.startTime + seg.endTime) / 2
			t.near(Track.positionAt(route, mid), seg.startPos + seg.dir * speed * (mid - seg.startTime), 1e-3, "mitad del tramo " .. i)
			t.near(route.corners[i], corners[i], 1e-3, "esquina " .. i)
		end
		model:Destroy()
		holder:Destroy()
	end)
end
