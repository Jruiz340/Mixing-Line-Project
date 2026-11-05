-- MEDIR EL TEMPO, paso 2: define _G.ANALYZE y lo pasa por cada canción
-- grabada. Para cada una: BPM (autocorrelación entre 70 y 190), fase (el
-- primer golpe, con un peine), lo FIRME que es el ritmo (pico/media: más de
-- ~1,6 es un pulso claro; cerca de 1, no hay pulso para tocar), el doble y la
-- mitad (por si el tempo bueno es otro), y la energía por compás (para
-- partir el nivel en secciones). Ver LEEME.md.
_G.ANALYZE = function(rec, lo10, hi10)
	local RATE = 100
	local n = math.floor(rec.length * RATE)
	local env = table.create(n, 0)
	local j = 1
	for i = 1, n do
		local t = (i - 1) / RATE
		while j < #rec.t and rec.t[j + 1] <= t do
			j += 1
		end
		env[i] = rec.flux[j] or 0
	end
	-- quitar la media local (1 s): quedan los golpes
	local smooth = table.create(n, 0)
	local acc, w = 0, RATE
	for i = 1, n do
		acc += env[i]
		if i > w then
			acc -= env[i - w]
		end
		smooth[i] = math.max(env[i] - acc / math.min(i, w), 0)
	end
	local best, bestBpm, total, cnt = -1, 0, 0, 0
	local scores = {}
	for bpm10 = lo10 or 700, hi10 or 1900, 2 do
		local bpm = bpm10 / 10
		local lag = 60 / bpm * RATE
		local s = 0
		for i = 1, n - math.ceil(lag * 2) do
			local a = smooth[i]
			if a > 0 then
				local k1 = i + lag
				local f1 = math.floor(k1)
				s += a * (smooth[f1] + (smooth[f1 + 1] - smooth[f1]) * (k1 - f1))
			end
		end
		scores[bpm10] = s
		total += s
		cnt += 1
		if s > best then
			best, bestBpm = s, bpm
		end
	end
	local P = 60 / bestBpm
	local bestPh, bestPhS, sumPh, nPh = 0, -1, 0, 0
	for ph = 0, P, 0.004 do
		local s, t = 0, ph
		while t < rec.length - 0.05 do
			local k = math.floor(t * RATE) + 1
			s += (smooth[k] or 0) + 0.5 * ((smooth[k - 1] or 0) + (smooth[k + 1] or 0))
			t += P
		end
		sumPh += s
		nPh += 1
		if s > bestPhS then
			bestPhS, bestPh = s, ph
		end
	end
	local bars = {}
	local bar = P * 4
	for b = 0, math.floor(rec.length / bar) - 1 do
		local e, c = 0, 0
		for i = math.floor((bestPh + b * bar) * RATE) + 1, math.floor((bestPh + (b + 1) * bar) * RATE) do
			if env[i] then
				e += env[i]
				c += 1
			end
		end
		table.insert(bars, c > 0 and math.floor(e / c * 10) / 10 or 0)
	end
	local function sc(b)
		return scores[math.floor(b * 10 / 2 + 0.5) * 2] or 0
	end
	return string.format("BPM=%.1f fase=%.3f pico/media=%.2f fase pico/media=%.2f (x2 %.2f, /2 %.2f) largo=%.1f\n compases: %s",
		bestBpm, bestPh, best / (total / cnt), bestPhS / (sumPh / nPh), sc(bestBpm * 2) / best, sc(bestBpm / 2) / best, rec.length, table.concat(bars, " "))
end
local out = {}
for k, r in pairs(_G.REC) do
	if r.done then
		table.insert(out, k .. " " .. _G.ANALYZE(r))
	else
		table.insert(out, k .. " aún grabando")
	end
end
return table.concat(out, "\n")
