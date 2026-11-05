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
-- picos de onset
local peaks = {}
local mean = 0
for i = 1, n do mean += sm[i] end
mean /= n
for i = 3, n - 2 do
	local v = sm[i]
	if v > mean * 2.5 and v >= sm[i - 1] and v >= sm[i + 1] and v >= sm[i - 2] and v >= sm[i + 2] then
		table.insert(peaks, { t = (i - 1) / RATE, v = v })
	end
end
local function fit(bpm, ph)
	local P = 60 / bpm
	local xs, ys, ws = {}, {}, {}
	local k = 0
	while ph + k * P < rec.length - 0.2 do
		local tb = ph + k * P
		local bestD, bestV = nil, 0
		for _, p in ipairs(peaks) do
			local d = p.t - tb
			if math.abs(d) < P * 0.2 and p.v > bestV then bestD, bestV = d, p.v end
		end
		if bestD then table.insert(xs, tb); table.insert(ys, bestD); table.insert(ws, bestV) end
		k += 1
	end
	local sw, sx, sy, sxx, sxy = 0, 0, 0, 0, 0
	for i = 1, #xs do
		local wv = ws[i]
		sw += wv; sx += wv * xs[i]; sy += wv * ys[i]; sxx += wv * xs[i] * xs[i]; sxy += wv * xs[i] * ys[i]
	end
	local b = (sw * sxy - sx * sy) / (sw * sxx - sx * sx)
	local a = (sy - b * sx) / sw
	-- delta(t) = a + b t  → golpes reales en ph + a + kP(1+b)
	local newP = P * (1 + b)
	return 60 / newP, ph + a, #xs, k
end
local out = {}
for _, start in ipairs({ { 113.2, 0.46 }, { 113.37, 0.524 } }) do
	local bpm, ph, hits, beats = fit(start[1], start[2])
	local bpm2, ph2, hits2 = fit(bpm, ph)
	table.insert(out, string.format("desde %.2f: %.3f BPM fase %.3f (aciertos %d/%d) -> %.3f fase %.3f (%d)", start[1], bpm, ph, hits, beats, bpm2, ph2, hits2))
end
table.insert(out, "picos " .. #peaks)
return table.concat(out, "\n")