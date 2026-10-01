-- Los gestos tactiles del editor (Editor/Touch): toque, arrastre, dos
-- dedos para desplazar y pellizcar.

local Editor = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts"):WaitForChild("Editor")
local Touch = require(Editor:WaitForChild("Touch"))

local function recorder()
	local log = { taps = {}, drags = {}, pans = {}, pinches = {}, ends = 0 }
	local handlers = {
		onTap = function(at) table.insert(log.taps, at) end,
		onDrag = function(d) table.insert(log.drags, d) end,
		onDragEnd = function() log.ends += 1 end,
		onPan = function(d) table.insert(log.pans, d) end,
		onPinch = function(f) table.insert(log.pinches, f) end,
	}
	return Touch.new(handlers), log
end

local function sum(list)
	local total = Vector2.zero
	for _, v in ipairs(list) do
		total += v
	end
	return total
end

return function(t)
	t.test("un toque corto y quieto es un tap", function()
		local g, log = recorder()
		g:began("a", Vector2.new(100, 100), 0)
		g:moved("a", Vector2.new(103, 101))
		g:ended("a", Vector2.new(103, 101), 0.2)
		t.eq(#log.taps, 1)
		t.eq(#log.drags, 0)
		t.no(g:active())
	end)

	t.test("un toque largo no es un tap", function()
		local g, log = recorder()
		g:began("a", Vector2.new(100, 100), 0)
		g:ended("a", Vector2.new(100, 100), 1)
		t.eq(#log.taps, 0)
	end)

	t.test("arrastrar un dedo: drag desde el primer pixel y sin tap al soltar", function()
		local g, log = recorder()
		g:began("a", Vector2.new(100, 100), 0)
		g:moved("a", Vector2.new(105, 100))
		t.eq(#log.drags, 0, "dentro del margen todavia no es arrastre")
		g:moved("a", Vector2.new(130, 100))
		g:moved("a", Vector2.new(140, 110))
		g:ended("a", Vector2.new(140, 110), 0.3)
		t.eq(#log.taps, 0)
		t.eq(log.ends, 1)
		local total = sum(log.drags)
		t.eq(total.X, 40, "todo el recorrido cuenta, tambien el del margen")
		t.eq(total.Y, 10)
	end)

	t.test("dos dedos que se abren: pellizco > 1, sin tap ni drag", function()
		local g, log = recorder()
		g:began("a", Vector2.new(100, 100), 0)
		g:began("b", Vector2.new(200, 100), 0.01)
		g:moved("b", Vector2.new(300, 100))
		g:ended("a", Vector2.new(100, 100), 0.1)
		g:ended("b", Vector2.new(300, 100), 0.1)
		t.eq(#log.pinches, 1)
		t.near(log.pinches[1], 2)
		t.eq(#log.taps, 0)
		t.eq(#log.drags, 0)
	end)

	t.test("dos dedos que se mueven juntos: desplazar", function()
		local g, log = recorder()
		g:began("a", Vector2.new(100, 100), 0)
		g:began("b", Vector2.new(200, 100), 0)
		g:moved("a", Vector2.new(100, 140))
		g:moved("b", Vector2.new(200, 140))
		local total = sum(log.pans)
		t.near(total.Y, 40)
		t.near(total.X, 0)
		g:ended("a", Vector2.new(100, 140), 0.2)
		g:ended("b", Vector2.new(200, 140), 0.2)
		t.eq(#log.taps, 0, "levantar despues de dos dedos no es un tap")
	end)

	t.test("al quedar un dedo tras dos, no orbita de golpe", function()
		local g, log = recorder()
		g:began("a", Vector2.new(100, 100), 0)
		g:began("b", Vector2.new(200, 100), 0)
		g:ended("b", Vector2.new(200, 100), 0.1)
		g:moved("a", Vector2.new(180, 100))
		t.eq(#log.drags, 0)
	end)

	t.test("cancel lo olvida todo", function()
		local g, log = recorder()
		g:began("a", Vector2.new(100, 100), 0)
		g:cancel()
		g:ended("a", Vector2.new(100, 100), 0.1)
		t.eq(#log.taps, 0)
		t.no(g:active())
	end)
end
