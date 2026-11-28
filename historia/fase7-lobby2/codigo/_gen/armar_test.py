# Arma test_lobby2.luau: mocks de Roblox + los módulos en línea + el cuerpo de pruebas.
import sys
R = "/workspace/mixing-line-v5"; B = f"{R}/lobby2"
mocks = r'''
-- ===== mocks mínimos de Roblox: Vector3 y CFrame con traslación + giro en Y (suficiente para probar estados, grupos móviles y veleta) =====
local V3 = {}; V3.__index = V3
local function v3(x, y, z) return setmetatable({ X = x, Y = y, Z = z }, V3) end
V3.__add = function(a, b) return v3(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
V3.__sub = function(a, b) return v3(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
V3.__mul = function(a, b) if type(b) == "number" then return v3(a.X * b, a.Y * b, a.Z * b) end return v3(a.X * b.X, a.Y * b.Y, a.Z * b.Z) end
Vector3 = { new = function(x, y, z) return v3(x or 0, y or 0, z or 0) end }
local function ry(v, yaw) local c, s = math.cos(yaw), math.sin(yaw); return v3(v.X * c + v.Z * s, v.Y, -v.X * s + v.Z * c) end
local CF = {}
CF.__index = function(t, k)
	if k == "p" or k == "Position" then return t._p
	elseif k == "Rotation" then return setmetatable({ _p = v3(0, 0, 0), _yaw = t._yaw }, CF)
	elseif k == "VectorToWorldSpace" then return function(self, v) return ry(v, t._yaw) end
	elseif k == "ToObjectSpace" then return function(self, o) return setmetatable({ _p = ry(o._p - t._p, -t._yaw), _yaw = o._yaw - t._yaw }, CF) end end
end
CF.__mul = function(a, b)
	if getmetatable(b) == CF then return setmetatable({ _p = a._p + ry(b._p, a._yaw), _yaw = a._yaw + b._yaw }, CF) end
	return a._p + ry(b, a._yaw)
end
local function nuevoCF(p, yaw) return setmetatable({ _p = p, _yaw = yaw or 0 }, CF) end
CFrame = { new = function(x, y, z) if type(x) == "table" then return nuevoCF(x) end return nuevoCF(v3(x or 0, y or 0, z or 0)) end,
	Angles = function(rx, yy, rz) return nuevoCF(v3(0, 0, 0), yy or 0) end,   -- solo se modela el giro en Y
	lookAt = function(a, b) return nuevoCF(a, math.atan2(-(b.X - a.X), -(b.Z - a.Z))) end }
Color3 = { fromHex = function(h) return "#" .. h:gsub("#", ""):upper() end }
local function enum() return setmetatable({}, { __index = function(_, k) return k end }) end
Enum = { Material = enum(), PartType = enum(), SurfaceType = enum(), NormalId = enum() }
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
local HEART = {}
game = { GetService = function(_, n) return { RenderStepped = { Connect = function() return { Disconnect = function() end } end },
	Heartbeat = { Connect = function(_, f) local c = { Disconnect = function(self) self.off = true end, f = f }; table.insert(HEART, c); return c end } } end }
function PASO() for _, c in HEART do if not c.off then c.f() end end end
'''
def mod(nombre, ruta):
    s = open(ruta).read().replace("--!strict", "")
    return f"MODS.{nombre} = (function(script)\nlocal require = function(x) return x end\n{s}\nend)(SCRIPT)\n"
out = mocks + "\nMODS = {}\nSCRIPT = { Parent = { WaitForChild = function(_, n) return MODS[n] end } }\n"
out += mod("StoryData", f"{R}/historia/StoryData.lua")
for n in ("ZonaMuelleData", "ZonaMiradorData", "ZonaFosoData", "ZonaCamaraEcoData", "Lobby2Logica", "ConstruirLobby2"):
    out += mod(n, f"{B}/roblox/{n}.lua")
# ---- esperados de Python (resolver2) para cruzar con la lógica Lua
sys.path.insert(0, f"{B}/_gen")
from fotos import cargar, resolver2
def lv(v):
    if isinstance(v, bool): return "true" if v else "false"
    if isinstance(v, (int, float)): return str(v)
    if isinstance(v, str): return '"' + v + '"'
    if isinstance(v, dict): return "{" + ", ".join((f"[{k}]" if isinstance(k, int) else k) + " = " + lv(x) for k, x in v.items()) + "}"
    return "{" + ", ".join(lv(x) for x in v) + "}"
ESC = []
ZN = dict(muelle="zona_muelle", mirador="zona_mirador", foso="zona_foso", eco="zona_camara_eco")
def firma(P):
    vis = len(P); luz = sum(1 for q in P if q.get("luz")); crc = 0
    for q in P: crc += sum(q["color"].upper().encode()) + 7*len(q["material"]) + int(1000*q.get("transparency", 0))
    return vis, luz, crc
def esc(z, estado, abierta, items=None, flags=(), ocultar=(), mostrar=()):
    Z = cargar(ZN[z]); P = resolver2(Z["parts"], estado=estado, abierta=abierta, items=items or {}, flags=flags, mostrar=mostrar, ocultar_roles=ocultar)
    v, l, c = firma(P)
    ESC.append(dict(zona=z, estado=estado, abierta=abierta, items=items or {}, flags={f: True for f in flags}, ocultar={r: True for r in ocultar}, mostrar={r: True for r in mostrar}, vis=v, luz=l, crc=c))
for e in range(6):
    esc("muelle", e, True); esc("mirador", e, True); esc("mirador", e, False)
esc("muelle", 3, True, {"boyas": {1: 1, 2: 1}}); esc("muelle", 5, True, {"boyas": {i: 1 for i in range(1, 6)}}, mostrar=("anillo",)); esc("muelle", 3, False)
esc("mirador", 4, True, {"vientos": {1: 1, 2: 1}}); esc("mirador", 5, True, {"vientos": {i: 1 for i in range(1, 6)}})
for e in (3, 4, 5):
    esc("foso", e, True); esc("foso", e, True, {"faroles": {i: 1 for i in range(1, 9)}}, ("plano",)); esc("foso", e, True, {"faroles": {i: 1 for i in range(1, 16)}}, ("plano",), ocultar=("tapon",))
esc("foso", 2, False)
for e in (3, 5):
    esc("eco", e, True); esc("eco", e, True, {"paginas": {i: 1 for i in range(1, 5)}}, ("plano",)); esc("eco", e, True, {"paginas": {i: 1 for i in range(1, 11)}}, ("finalb",)); esc("eco", e, True, {"paginas": {i: 1 for i in range(1, 11)}}, ("finalb",), mostrar=("anillo",))
esc("eco", 1, False)
out += "\nEXPECT = {" + ",\n".join(lv(e) for e in ESC) + "}\n"
out += open(f"{B}/_gen/test_cuerpo.luau").read()
open(f"{B}/test_lobby2.luau", "w").write(out)
print("test_lobby2.luau", len(out))
