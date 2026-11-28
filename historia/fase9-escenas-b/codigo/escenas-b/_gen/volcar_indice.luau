local Idx = require("../test_refs/EscenasClips")
local ids = { "C00", "C01", "C02", "C03", "C04", "C05", "C06", "C07", "C08", "C09", "C10", "C11", "C12", "C13", "C14", "C15", "C16", "C17", "C18", "C19", "C20", "FB" }
local function esc(s) return (string.gsub(tostring(s), '[\\"]', function(c) return "\\" .. c end)) end
local out = {}
for _, id in ids do
	local e = Idx.ESCENAS[id]
	local ps = {}
	for _, p in e.pistas do
		local f = {}
		for _, k in { "t", "ritmo", "hasta" } do if p[k] ~= nil then table.insert(f, string.format('"%s":%s', k, tostring(p[k]))) end end
		for _, k in { "tipo", "pj", "clip", "ev", "valor" } do if p[k] ~= nil then table.insert(f, string.format('"%s":"%s"', k, esc(p[k]))) end end
		for _, k in { "mantener", "bucle" } do if p[k] then table.insert(f, string.format('"%s":true', k)) end end
		table.insert(ps, "{" .. table.concat(f, ",") .. "}")
	end
	table.insert(out, string.format('"%s":{"dur":%s,"reparto":[%s],"pistas":[%s]}', id, tostring(e.dur), (function() local r = {} for _, x in e.reparto do table.insert(r, '"' .. x .. '"') end return table.concat(r, ",") end)(), table.concat(ps, ",")))
end
print("{" .. table.concat(out, ",") .. "}")
