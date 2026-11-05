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
local best = { s = -1 }
for bpm = 112.9, 113.5, 0.01 do
	local P = 60 / bpm
	for ph = 0.40, 0.56, 0.004 do
		local s, t = 0, ph
		while t < rec.length - 0.1 do
			local k = math.floor(t * RATE) + 1
			s += (sm[k] or 0) + 0.6 * ((sm[k - 1] or 0) + (sm[k + 1] or 0)) + 0.3 * ((sm[k - 2] or 0) + (sm[k + 2] or 0))
			t += P
		end
		if s > best.s then best = { s = s, bpm = bpm, ph = ph } end
	end
end
return string.format("fino: %.2f BPM, primer golpe %.3f s, largo %.2f s, golpes %d", best.bpm, best.ph, rec.length, math.floor((rec.length - best.ph) / (60 / best.bpm)))