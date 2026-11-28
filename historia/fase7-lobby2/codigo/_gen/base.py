# Base común de los generadores de zona del Lobby 2 (mismo pipeline que minijuegos-ritmo/*/_gen/zona.py):
# Parts de Roblox (Block / Cylinder / Ball) + anclas (Attachments) -> JSON + módulo Lua de datos.
# Ejes Roblox, studs: X derecha, Y arriba, +Z hacia la plaza. Rotaciones en grados (CFrame.Angles(rx, ry, rz) = Rx*Ry*Rz).
import json, math, os, sys
import numpy as np
sys.path.insert(0, "/workspace/mixing-line-v4/golems/_gen")
from comun import R, euler
RAIZ = "/workspace/mixing-line-v5/lobby2"

PAL = dict(
    # madera / teatro
    NOG_OSC="#3A2619", NOG="#4E3424", NOG_MED="#674630", CLARA="#8A6342", MIEL="#A87B4F", T1="#5C3E2A", T2="#523726", T3="#4A3122",
    LAT="#B48F55", LAT2="#CDAE72", ORO="#E2B84A", ORO2="#F4D277", CERA="#7E2E25", CERA_OSC="#6E2620", TERC="#8C2F2A", TERC_OSC="#5E1F1C",
    PERG="#E3D3B0", PERG2="#D6C29A", MARFIL="#EFE6CF", MARFIL2="#E2D6B8", EBANO="#1F1A18", EBANO2="#2D2622", HIERRO="#3A3532",
    PIEDRA="#6A6158", PIEDRA2="#554D45", MARMOL="#D9D0BE",
    # fieltro gris del silencio (gris cálido, nunca negro puro)
    FIELTRO="#8E8882", FIELTRO_C="#A29C95", FIELTRO_O="#6F6962", FIELTRO_OO="#57524C", POLVO="#B3ABA0",
    LUZ="#FFD9A0", BOMB="#FFE2A8",
)
class Zona:
    def __init__(s, nombre, nombre_es, lua_nombre):
        s.nombre, s.nombre_es, s.lua = nombre, nombre_es, lua_nombre
        s.P, s.A, s._n, s.extra = [], [], {}, {}
    def nom(s, n):
        if n in s._n: s._n[n] += 1; return f"{n}_{s._n[n]}"
        s._n[n] = 1; return n
    def part(s, nm, size, pos, col, mat="Wood", rot=(0, 0, 0), shape="Block", grupo="Decorado", **ex):
        d = dict(name=s.nom(nm), shape=shape, size=[round(float(v), 3) for v in size], center=[round(float(v), 3) for v in pos],
                 rot=[round(float(v), 2) for v in rot], color=PAL.get(col, col), material=mat, grupo=grupo)
        if "est" in ex:    # lista de dicts por estado {c=, t=, m=}; los campos que faltan heredan el valor base
            ex["est"] = [dict(e, c=PAL.get(e["c"], e["c"])) if "c" in e else e for e in ex["est"]]
        d.update(ex); s.P.append(d); return d
    def cil_v(s, nm, diam, alto, pos, col, mat="Wood", **ex):
        return s.part(nm, (alto, diam, diam), pos, col, mat, rot=(0, 0, 90), shape="Cylinder", **ex)
    def cil_m(s, nm, diam, largo, pos, Rm, col, mat="Wood", **ex):
        return s.part(nm, (largo, diam, diam), pos, col, mat, rot=euler(Rm), shape="Cylinder", **ex)
    def caja_m(s, nm, size, pos, Rm, col, mat="Wood", **ex):
        return s.part(nm, size, pos, col, mat, rot=euler(Rm), **ex)
    def bola(s, nm, diam, pos, col, mat="Metal", **ex):
        return s.part(nm, (diam, diam, diam), pos, col, mat, shape="Ball", **ex)
    def ancla(s, nm, pos, mira=None, **ex):
        s.A.append(dict(name=nm, pos=[round(float(v), 3) for v in pos], mira=[round(float(v), 3) for v in mira] if mira is not None else None, **ex))
    # ---------------------------------------------------------------- salida
    def caja(s):
        pts = []
        for p in s.P:
            sz = np.array(p["size"])/2; c = np.array(p["center"]); Rr = R(*p["rot"])
            q = np.array([[a, b, cc] for a in (-1, 1) for b in (-1, 1) for cc in (-1, 1)])*sz
            pts += list((Rr @ q.T).T + c)
        pts = np.array(pts); return pts.min(0).round(2).tolist(), pts.max(0).round(2).tolist()
    def guardar(s, cabecera, extra_lua=""):
        os.makedirs(f"{RAIZ}/roblox", exist_ok=True); os.makedirs(f"{RAIZ}/modelo", exist_ok=True)
        lo, hi = s.caja()
        d = dict(nombre=s.nombre, nombre_es=s.nombre_es, partes=len(s.P), anclas=s.A, parts=s.P, caja=[lo, hi], **s.extra)
        json.dump(d, open(f"{RAIZ}/modelo/{s.nombre}.json", "w"), indent=0, ensure_ascii=False)
        f = lambda v: "{" + ", ".join(("%g" % x) for x in v) + "}"
        def lv(v):
            if isinstance(v, bool): return "true" if v else "false"
            if isinstance(v, (int, float)): return "%g" % v
            if isinstance(v, str): return '"' + v.replace("\\", "\\\\").replace('"', '\\"') + '"'
            if isinstance(v, dict): return "{" + ", ".join((f"[{k}]" if isinstance(k, int) else k) + f" = {lv(x)}" for k, x in v.items()) + "}"
            if isinstance(v, (list, tuple)): return "{" + ", ".join(lv(x) for x in v) + "}"
            return "nil"
        L = ["--!strict", f"-- {s.lua} (ModuleScript) · Mixing Line · La Última Nota · Lobby 2 · {s.nombre_es}",
             f"-- Generado por lobby2/_gen/{s.nombre}.py. No editar a mano.", *cabecera,
             "local Z = {}", f"Z.PARTES = {len(s.P)}", f"Z.CAJA = {{ {f(lo)}, {f(hi)} }}"]
        for k, v in s.extra.items(): L.append(f"Z.{k.upper()} = {lv(v)}")
        L.append("Z.anclas = {")
        for a in s.A:
            L.append(f'\t{{name = "{a["name"]}", pos = {f(a["pos"])}' + (f', mira = {f(a["mira"])}' if a["mira"] else "")
                     + (f', fov = {a["fov"]}' if a.get("fov") else "") + (f', desc = "{a["desc"]}"' if a.get("desc") else "") + "},")
        L += ["}", "Z.parts = {"]
        for p in s.P:
            ex = ""
            for k in ("transparency", "luz", "rol", "n", "sensor", "gira", "desde", "hasta", "oculto", "hunde", "id", "act", "lista", "flag", "sinflag", "siempre", "mueve"):
                if k in p: ex += f", {k} = {lv(p[k])}"
            if "est" in p:
                cs = [e.get("c", p["color"]) for e in p["est"]]; ts = [e.get("t", p.get("transparency", 0)) for e in p["est"]]; ms = [e.get("m", p["material"]) for e in p["est"]]
                ex += f", est = {{c = {lv(cs)}" + (f", t = {lv(ts)}" if any(t != p.get("transparency", 0) for t in ts) else "") + (f", m = {lv(ms)}" if any(m != p["material"] for m in ms) else "") + "}"
            L.append(f'\t{{name = "{p["name"]}", shape = "{p["shape"]}", size = {f(p["size"])}, center = {f(p["center"])}, rot = {f(p["rot"])}, '
                     f'color = "{p["color"]}", material = "{p["material"]}", grupo = "{p["grupo"]}"{ex}}},')
        L += ["}", extra_lua, "return Z", ""]
        open(f"{RAIZ}/roblox/{s.lua}.lua", "w").write("\n".join(L))
        from collections import Counter
        print(s.nombre, len(P := s.P), "partes;", sum(1 for p in s.P if p.get("luz")), "luces;", len(s.A), "anclas; caja", lo, hi)
        print(dict(Counter(p["grupo"] for p in s.P)))
def Ry(a): return R(0, a, 0)
