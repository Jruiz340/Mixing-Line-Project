local nombres = { "batuta", "batuta_dormida", "plomo", "polilla", "raso", "sordina" }
local function fin(C: any)
  local out = {}
  for n, c in C.clips do
    if type(c) == "table" and not c.bucle and c.pistas then
      local m, w = 0, ""
      for g, chs in c.pistas do for ch, tr in chs do
        if ch:sub(1,1) == "r" then local v = math.abs(tr.v[#tr.v]); if v > m then m = v; w = g .. "." .. ch end end
      end end
      out[n] = { m, w }
    end
  end
  return out
end
local peor_old, peor_new, mejorados, n = 0, 0, 0, 0
for _, nm in nombres do
  local a = fin(require("./clips_v1/sombra_" .. nm)); local b = fin(require("../roblox/Clips/sombra_" .. nm))
  for k, v in a do
    n += 1
    local w = b[k]
    if v[1] > 0.6 or w[1] > 0.6 then print(string.format("%s.%s  antes %.1f (%s)  ahora %.1f (%s)", nm, k, v[1], v[2], w[1], w[2])) end
    if w[1] < v[1] - 0.3 then mejorados += 1 end
  end
end
print("clips no-bucle:", n, "mejorados:", mejorados)
