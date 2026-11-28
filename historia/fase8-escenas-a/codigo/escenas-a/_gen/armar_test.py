# Arma test_escenas.luau: mocks de Roblox + módulos en línea + esperados de Python (anclas y solver) + el cuerpo de pruebas.
import sys, os, json, re
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import camara as C, escenas_datos as D, mundo as M
B = D.RAIZ
mocks = r'''
-- ===== mocks mínimos de Roblox para probar EscenaCamara (la cámara, la GUI y los servicios son simulados) =====
local V3mt = {}
local function v3(x, y, z) return setmetatable({ X = x, Y = y, Z = z, Magnitude = math.sqrt(x*x + y*y + z*z) }, V3mt) end
V3mt.__sub = function(a, b) return v3(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
Vector3 = { new = function(x, y, z) return v3(x or 0, y or 0, z or 0) end }
Vector2 = { new = function(x, y) return { X = x, Y = y } end }
Color3 = { new = function(r, g, b) return { r, g, b } end }
UDim2 = { new = function(a, b, c, d) return { a, b, c, d } end }
CFrame = { lookAt = function(a, b) return { pos = a, look = b, roll = 0 } end, Angles = function(x, y, z) return { roll = z } end }
local CFmt = { __mul = function(a, b) return { pos = a.pos, look = a.look, roll = b.roll } end }
CFrame.lookAt = function(a, b) return setmetatable({ pos = a, look = b, roll = 0 }, CFmt) end
local function enum() return setmetatable({}, { __index = function(_, k) return k end }) end
Enum = { CameraType = enum(), RaycastFilterType = enum(), UserInputType = enum(), KeyCode = enum() }
RaycastParams = { new = function() return {} end }
local function senal()
	local s = { _f = {} }
	function s:Connect(f) local c = { f = f, on = true }; function c:Disconnect() self.on = false end; table.insert(self._f, c); return c end
	function s:Fire(...) for _, c in self._f do if c.on then c.f(...) end end end
	return s
end
local function obj(clase)
	local o = { ClassName = clase, Name = clase, _h = {} }
	local mt = {}
	mt.__newindex = function(t, k, v) rawset(t, k, v); if k == "Parent" and v and v._h then table.insert(v._h, t) end end
	function o:Destroy() self.destruido = true end
	function o:WaitForChild(n) return self end
	return setmetatable(o, mt)
end
Instance = { new = function(c) return obj(c) end }
CAM = obj("Camera"); CAM.CameraType = "Custom"; CAM.CFrame = "cf0"; CAM.FieldOfView = 70; CAM.ViewportSize = { X = 1920, Y = 1080 }
RAYO = nil
workspace = { CurrentCamera = CAM, Raycast = function(_, o, d, p) if RAYO then return RAYO(o, d) end return nil end }
RENDER, INBEGAN, INENDED = senal(), senal(), senal()
SERV = { RunService = { RenderStepped = RENDER }, UserInputService = { InputBegan = INBEGAN, InputEnded = INENDED },
	Players = { LocalPlayer = { WaitForChild = function() return obj("PlayerGui") end } } }
game = { GetService = function(_, n) return SERV[n] end }
'''
def mod(nombre, ruta):
    s = open(ruta).read().replace("--!strict", "")
    assert "math.random" not in s and "os.time" not in s and "Random.new" not in s, f"{nombre}: nada aleatorio"
    return f"MODS.{nombre} = (function(script)\nlocal require = function(x) return x end\n{s}\nend)(SCRIPT)\n"
def lt(v): return "{ " + ", ".join(f"{x:.4f}" for x in v) + " }"
out = mocks + "\nMODS = {}\nSCRIPT = { Parent = { WaitForChild = function(_, n) return MODS[n] end } }\n"
for n in ("EscenasData", "EscenasMundo", "EscenaRunner", "EscenaCamara"): out += mod(n, f"{B}/roblox/{n}.lua")
# ---- esperados de Python
usadas = set()
def recoger(e):
    for p in e["planos"]:
        for k in ("sujeto", "cam", "entre"):
            if p.get(k): usadas.add(p[k])
        for k in ("sigue", "pan"):
            if p.get(k): usadas.add(p[k]["a"])
escs = [dict(e) for e in D.ESC] + [C.c04(k) for k in D.DESPERTAR]
for e in escs: recoger(e)
A = "ANCLAS_EXP = {\n"
for n in sorted(usadas):
    a = C.resolver(n); A += f'\t["{n}"] = {{ pos = {lt(a["pos"])}, mira = {lt(a["mira"]) if a.get("mira") else "nil"}, fov = {a.get("fov", "nil")} }},\n'
A += "}\n"
S = "SOLVE_EXP = {\n"; n_s = 0
for e in escs:
    c = C.compilar(e); spb = 60.0/c["bpm"]
    for i, p in enumerate(c["planos"]):
        for fr in (0.0, 0.5, 1.0):
            b = p["dur"]*fr; s = C.solve(p, b, spb=spb); n_s += 1
            S += f'\t{{ "{c["id"]}", {i + 1}, {b:.4f}, {lt(s["pos"])}, {lt(s["look"])}, {s["fov"]:.4f}, {s["roll"]:.4f} }},\n'
S += "}\n"
out += "\n-- ===== esperados de Python (camara.py: mismo solver) =====\n" + A + S
out += "\n" + open(f"{B}/_gen/test_cuerpo.luau").read()
open(f"{B}/test_escenas.luau", "w").write(out)
print("test_escenas.luau", len(out)//1024, "KB;", len(usadas), "anclas;", n_s, "muestras")
