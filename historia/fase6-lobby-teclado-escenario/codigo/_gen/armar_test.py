# Arma test_lobby1.luau: mocks de Roblox + los módulos en línea + el cuerpo de pruebas.
import re, os
R = "/workspace/mixing-line-v5"; B = f"{R}/lobby-teclado-escenario"
mocks = r'''
-- ===== mocks mínimos de Roblox (solo traslación: suficiente para probar la lógica de estados) =====
local V3 = {}; V3.__index = V3
local function v3(x, y, z) return setmetatable({ X = x, Y = y, Z = z }, V3) end
V3.__add = function(a, b) return v3(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
V3.__mul = function(a, b) if type(b) == "number" then return v3(a.X * b, a.Y * b, a.Z * b) end return v3(a.X * b.X, a.Y * b.Y, a.Z * b.Z) end
Vector3 = { new = function(x, y, z) return v3(x or 0, y or 0, z or 0) end }
local CF = {}; CF.__index = function(t, k) if k == "p" or k == "Position" then return t._p elseif k == "Rotation" then return setmetatable({ _p = v3(0, 0, 0) }, CF) elseif k == "VectorToWorldSpace" then return function(self, v) return v end elseif k == "ToObjectSpace" then return function(self, o) return setmetatable({ _p = v3(o._p.X - t._p.X, o._p.Y - t._p.Y, o._p.Z - t._p.Z) }, CF) end end end
CF.__mul = function(a, b) if getmetatable(b) == CF then return setmetatable({ _p = a._p + b._p }, CF) end return a._p + b end
CF.__add = function(a, v) return setmetatable({ _p = a._p + v }, CF) end
CFrame = { new = function(x, y, z) if type(x) == "table" then return setmetatable({ _p = x }, CF) end return setmetatable({ _p = v3(x or 0, y or 0, z or 0) }, CF) end,
	Angles = function() return setmetatable({ _p = v3(0, 0, 0) }, CF) end,
	lookAt = function(a, b) return setmetatable({ _p = a }, CF) end }
Color3 = { fromHex = function(h) return "#" .. h:gsub("#", ""):upper() end }
local function enum() return setmetatable({}, { __index = function(_, k) return k end }) end
Enum = { Material = enum(), PartType = enum(), SurfaceType = enum(), NormalId = enum() }
local Inst = {}
local function nuevo(clase)
	local o = { ClassName = clase, _hijos = {}, _attr = {}, Name = clase }
	local mt = {}
	mt.__newindex = function(t, k, v)
		rawset(t, k, v)
		if k == "Parent" and v then table.insert(v._hijos, t) end
	end
	function o:SetAttribute(k, v) self._attr[k] = v end
	function o:GetAttribute(k) return self._attr[k] end
	function o:FindFirstChild(n) for _, h in self._hijos do if h.Name == n then return h end end return nil end
	function o:GetChildren() return self._hijos end
	function o:IsA(c) return self.ClassName == c or (c == "BasePart" and self.ClassName == "Part") or (c == "Light" and self.ClassName:find("Light") ~= nil) end
	return setmetatable(o, mt)
end
Instance = { new = function(c) local o = nuevo(c); if c == "Part" then o.Transparency = 0; o.CastShadow = true end; return o end }
workspace = nuevo("Workspace")
game = { GetService = function(_, n) return { RenderStepped = { Connect = function() return { Disconnect = function() end } end }, Heartbeat = { Connect = function() return { Disconnect = function() end } end } } end }
'''
def mod(nombre, ruta):
    s = open(ruta).read().replace("--!strict", "")
    return f"MODS.{nombre} = (function(script)\nlocal require = function(x) return x end\n{s}\nend)(SCRIPT)\n"
out = mocks + "\nMODS = {}\nSCRIPT = { Parent = { WaitForChild = function(_, n) return MODS[n] end } }\n"
for n, r in (("StoryData", f"{R}/historia/StoryData.lua"),):
    out += mod(n, r)
for n in ("ZonaTecladoData", "ZonaEscenarioData", "CalderonData", "Lobby1Logica", "ConstruirLobby1"):
    out += mod(n, f"{B}/roblox/{n}.lua")
out += open(f"{B}/_gen/test_cuerpo.luau").read()
open(f"{B}/test_lobby1.luau", "w").write(out)
print("test_lobby1.luau", len(out))
