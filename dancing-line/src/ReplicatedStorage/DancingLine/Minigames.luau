--[[
	MINIJUEGOS DE LA PLAZA (05/10/2026): las cuentas, sin nada de Roblox
	(se prueban en Lune). Las usa el servidor para decidir los premios; el
	cliente solo muestra.

	LA TORRE DEL RITMO (parkour): llegar arriba da notas. La primera vez de
	tu vida, un premio grande; despues, uno normal cada `cooldown`
	segundos (subir otra vez antes no da nada, para que no sea una fabrica
	de notas). El registro va en _parkour: { last, count }.
]]

local Minigames = {}

Minigames.PARKOUR = { reward = 30, first = 120, cooldown = 600 }

function Minigames.parkourRecord(raw)
	raw = typeof(raw) == "table" and raw or {}
	return {
		last = typeof(raw.last) == "number" and raw.last or 0,
		count = typeof(raw.count) == "number" and raw.count or 0,
	}
end

-- Reclamar la cima en el instante `now` (os.time()). Devuelve el registro
-- nuevo y las notas, o nil y los segundos que faltan.
function Minigames.parkour(raw, now)
	local record = Minigames.parkourRecord(raw)
	local rules = Minigames.PARKOUR
	if record.count > 0 and now - record.last < rules.cooldown then
		return nil, rules.cooldown - (now - record.last)
	end
	local notas = record.count == 0 and rules.first or rules.reward
	return { last = now, count = record.count + 1 }, notas
end

-- "7:05" para los segundos que faltan.
function Minigames.clock(seconds)
	seconds = math.max(0, math.ceil(seconds))
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

return Minigames
