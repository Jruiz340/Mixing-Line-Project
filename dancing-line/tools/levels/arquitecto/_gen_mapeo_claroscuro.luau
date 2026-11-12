--[[ Genera tools/levels/mapeos/claroscuro.json (provisional). ]]
local fs = require("@lune/fs")
local serde = require("@lune/serde")

local BPM, OFFSET = 112, 0.28
local P = 60 / BPM
local function sec(b)
	return math.floor((OFFSET + b * P) * 1000 + 0.5) / 1000
end

local beats = {}
local function add(list)
	for _, b in ipairs(list) do
		table.insert(beats, b)
	end
end

add({ 8, 12, 16, 20, 24, 28, 32, 36 })
add({ 40, 42, 44, 48, 50, 52, 56, 58, 60, 64 })
add({ 66, 68, 70, 72, 76, 78, 80 })
add({ 88, 96, 104 })
add({ 112, 114, 116, 118, 120, 122, 124, 126 })
add({ 128, 130, 131, 132, 134, 136, 138, 140 })
add({ 148, 150, 152, 153.5, 156, 158, 160, 164 })
add({ 166, 168, 170, 172, 174, 176 })
add({ 184, 186, 188, 190, 192, 196, 198, 200, 204 })
add({ 208, 210, 212, 214, 216, 218, 220, 222 })
add({ 224, 226, 228, 230, 232, 234, 236, 240 })
add({ 242, 244, 246, 248, 250, 252 })

table.sort(beats)
local taps, last = {}, -1
for _, b in ipairs(beats) do
	if b > last then
		table.insert(taps, sec(b))
		last = b
	end
end

local map = {
	name = "claroscuro",
	by = 0,
	audioId = "133088938491174",
	songName = "Arand Tribe",
	speed = 29,
	length = sec(256),
	savedAt = os.time(),
	taps = taps,
	marks = {
		{ kind = "momento", t = sec(40) },
		{ kind = "momento", t = sec(112) },
		{ kind = "salto", t = sec(104.5) },
		{ kind = "caida", t = sec(176.5) },
		{ kind = "salto", t = sec(204.5) },
		{ kind = "momento", t = sec(208) },
		{ kind = "momento", t = sec(240) },
	},
	note = "Mapeo provisional del arquitecto (112 BPM estimado para Arand Tribe). Medir con tools/levels/tempo/ y ajustar.",
}

fs.writeFile("tools/levels/mapeos/claroscuro.json", serde.encode("json", map))
print(string.format("OK mapeo taps=%d length=%.1fs", #taps, map.length))
