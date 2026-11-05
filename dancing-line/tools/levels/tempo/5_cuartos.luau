local rec = _G.REC["mia"] -- la clave de 1_grabar
local RATE = 200
local n = math.floor(rec.length * RATE)
local env = table.create(n, 0)
local j = 1
for i = 1, n do
	local t = (i - 1) / RATE
	while j < #rec.t and rec.t[j + 1] <= t do j += 1 end
	env[i] = rec.flux[j] or 0
end
local sm = table.create(n, 0)
local acc, w = 0, RATE
for i = 1, n do
	acc += env[i]
	if i > w then acc -= env[i - w] end
	sm[i] = math.max(env[i] - acc / math.min(i, w), 0)
end
-- energía en una ventana estrecha (±25 ms) alrededor de cada golpe, por cuartos de canción
local function profile(bpm, ph)
	local P = 60 / bpm
	local quarters = { 0, 0, 0, 0 }
	local counts = { 0, 0, 0, 0 }
	local k = 0
	while ph + k * P < rec.length - 0.1 do
		local tb = ph + k * P
		local q = math.min(4, math.floor(tb / rec.length * 4) + 1)
		local c = math.floor(tb * RATE) + 1
		local s = 0
		for d = -5, 5 do s += sm[c + d] or 0 end
		quarters[q] += s
		counts[q] += 1
		k += 1
	end
	for q = 1, 4 do quarters[q] = math.floor(quarters[q] / counts[q] * 100) / 100 end
	return table.concat(quarters, " / ")
end
return "113.20: " .. profile(113.204, 0.469) .. "\n113.36: " .. profile(113.354, 0.518) .. "\n113.28: " .. profile(113.28, 0.49)