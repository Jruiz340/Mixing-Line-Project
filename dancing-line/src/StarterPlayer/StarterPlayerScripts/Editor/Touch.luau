--[[
	Touch
	Los gestos de la pantalla tactil, como datos: recibe los toques
	(empieza, se mueve, termina) y dice que gesto es. No sabe nada del
	editor; Input le da las respuestas:

	  onTap(pos)        un toque corto sin moverse: lo mismo que un clic
	  onDrag(delta)     un dedo que se arrastra (orbitar, o barrer)
	  onDragEnd(pos)    ese dedo se levanta
	  onPan(delta)      dos dedos que se mueven juntos (desplazar)
	  onPinch(factor)   dos dedos que se abren (>1) o se cierran (<1)

	Un toque es un "tap" solo si dura poco, no se movio y nunca hubo un
	segundo dedo: asi orbitar o pellizcar no colocan una pieza al soltar.

	Parte del editor (ver Editor/init.luau).
]]

local Touch = {}
Touch.__index = Touch

-- Cuanto se puede mover un dedo (pixeles) y cuanto puede durar (segundos)
-- para que siga siendo un toque.
Touch.TAP_SLOP = 12
Touch.TAP_TIME = 0.4

function Touch.new(handlers)
	return setmetatable({
		handlers = handlers or {},
		touches = {}, -- id -> { start, pos, at }
		count = 0,
		multi = false, -- hubo dos dedos en este gesto
		dragging = false,
	}, Touch)
end

local function call(self, name, ...)
	local fn = self.handlers[name]
	if fn then
		fn(...)
	end
end

-- Los dos primeros dedos (en orden de llegada).
local function pair(self)
	local list = {}
	for _, t in pairs(self.touches) do
		table.insert(list, t)
	end
	table.sort(list, function(a, b) return a.order < b.order end)
	return list[1], list[2]
end

local order = 0

function Touch:began(id, pos, now)
	order += 1
	self.touches[id] = { start = pos, pos = pos, at = now, order = order }
	self.count += 1
	if self.count >= 2 then
		self.multi = true
		if self.dragging then
			self.dragging = false
		end
	end
end

function Touch:moved(id, pos)
	local t = self.touches[id]
	if not t then
		return
	end
	if self.count >= 2 then
		local a, b = pair(self)
		if not (a and b) then
			t.pos = pos
			return
		end
		local oldA, oldB = a.pos, b.pos
		t.pos = pos
		local oldMid, newMid = (oldA + oldB) / 2, (a.pos + b.pos) / 2
		local oldDist, newDist = (oldA - oldB).Magnitude, (a.pos - b.pos).Magnitude
		if newMid ~= oldMid then
			call(self, "onPan", newMid - oldMid)
		end
		if oldDist > 1 and newDist > 1 and newDist ~= oldDist then
			call(self, "onPinch", newDist / oldDist)
		end
		return
	end
	local delta = pos - t.pos
	t.pos = pos
	if not self.dragging and (pos - t.start).Magnitude > Touch.TAP_SLOP and not self.multi then
		self.dragging = true
		-- El tramo hasta pasar el umbral tambien cuenta.
		delta = pos - t.start
	end
	if self.dragging then
		call(self, "onDrag", delta)
	end
end

function Touch:ended(id, pos, now)
	local t = self.touches[id]
	if not t then
		return
	end
	self.touches[id] = nil
	self.count -= 1
	local wasDragging = self.dragging
	if self.count == 0 then
		local tap = not self.multi and not wasDragging
			and (pos - t.start).Magnitude <= Touch.TAP_SLOP
			and now - t.at <= Touch.TAP_TIME
		self.multi = false
		self.dragging = false
		if tap then
			call(self, "onTap", pos)
		elseif wasDragging then
			call(self, "onDragEnd", pos)
		end
	end
end

-- Olvida todo (por ejemplo, si el gizmo se quedo con el dedo).
function Touch:cancel()
	self.touches = {}
	self.count = 0
	self.multi = false
	self.dragging = false
end

function Touch:active()
	return self.count > 0
end

return Touch
