import os
R = "/workspace/mixing-line-v4/sonidos/roblox"
mods = ["SonidosCore", "GolemSonidosConfig", "AnimalSonidosConfig", "FasesPasos", "GolemSonidos", "AnimalSonidos"]
out = [open("stubs.luau").read(), "local FUENTES = {}"]
for m in mods:
    src = open(f"{R}/{m}.lua").read().replace("--!strict", "")
    out.append(f"FUENTES['{m}'] = function(script)\n{src}\nend")
out.append('''
local cache = {}
local PARENT = setmetatable({}, { __index = function(_, k) return { __mod = k } end })
PARENT.FindFirstChild = function(_, k) if k == "BurbujasDialogo" then return { __mod = "BurbujasDialogo" } end return nil end
FUENTES["BurbujasDialogo"] = function() return BURBUJAS end
function require(m)
	local k = m.__mod
	if not cache[k] then cache[k] = FUENTES[k]({ Parent = PARENT }) end
	return cache[k]
end
''')
out.append(open("prueba.luau").read())
open("todo.luau", "w").write("\n".join(out))
