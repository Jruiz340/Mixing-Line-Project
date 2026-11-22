--[[
	Escribe assets/noobs/ropa.json con los 40 trajes de RopaNoob, para que
	tools/noobs/ropa.ps1 dibuje sus camisas y pantalones (21/11/2026).
	lune run tools/noobs/ropa_json.luau
]]
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local R = require("../../src/ReplicatedStorage/DancingLine/Animales/RopaNoob")
local T = require("../../src/ReplicatedStorage/DancingLine/Animales/RopaNoobTrajes")
local out = { piel = R.PIEL, trajes = {} }
for zona, lista in T.ZONAS do
	for i, t in ipairs(lista) do
		table.insert(out.trajes, {
			nombre = zona .. "_" .. i, c = t.c, a = t.a, p = t.p, s = t.s, pat = t.pat,
			over = t.over or {}, pover = t.pover or {}, mano = t.mano,
		})
	end
end
fs.writeFile("assets/noobs/ropa.json", serde.encode("json", out, true))
print("ropa.json:", #out.trajes, "trajes")
