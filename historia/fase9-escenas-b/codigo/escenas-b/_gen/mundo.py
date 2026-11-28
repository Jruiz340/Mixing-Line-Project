# Mundo: composición de las zonas del Lobby 1 y 2 en el marco del Escenario (origen; +Z hacia la plaza) y anclas en coordenadas de mundo.
import json, math, os, sys
import numpy as np
L1 = "/workspace/mixing-line-v5/lobby-teclado-escenario"; L2 = "/workspace/mixing-line-v5/lobby2"
def cargar(ruta): return json.load(open(ruta))
ZONAS = {  # clave -> (json, composición)
    "escenario": (f"{L1}/modelo/zona_escenario.json", dict(pos=(0, 0, 0), yaw=0.0, centro=None)),
    "teclado": (f"{L1}/modelo/zona_teclado.json", dict(pos=(0, 0, 0), yaw=180.0, centro=(0, 0, 60))),   # (x,y,z) -> R(180)(p - centro) + pos
    "calderon": (f"{L1}/modelo/zona_calderon.json", dict(pos=(0, 42, -85), yaw=0.0, centro=None)),
    "muelle": (f"{L2}/modelo/zona_muelle.json", dict(pos=(-170, 0, 70), yaw=90.0, centro=None)),
    "mirador": (f"{L2}/modelo/zona_mirador.json", dict(pos=(150, 35.6, 40), yaw=50.2, centro=None)),
    "foso": (f"{L2}/modelo/zona_foso.json", dict(pos=(-11, -14.16, -54.9), yaw=0.0, centro=None)),
    "eco": (f"{L2}/modelo/zona_camara_eco.json", dict(pos=(-11, -14.16, -96.2), yaw=0.0, centro=None)),
}
ORDEN = ["escenario", "teclado", "calderon", "mirador", "muelle", "foso", "eco"]
def giroY(v, yaw):
    c, s = math.cos(math.radians(yaw)), math.sin(math.radians(yaw)); x, y, z = v
    return (x*c + z*s, y, -x*s + z*c)
def amundo(zona, p):
    """punto local de una zona -> mundo"""
    _, cmp_ = ZONAS[zona]; q = tuple(p)
    if cmp_["centro"]: q = tuple(a - b for a, b in zip(q, (0, 0, 60)))
    q = giroY(q, cmp_["yaw"]); q = tuple(a + b for a, b in zip(q, cmp_["pos"]))
    if cmp_["centro"]: q = (q[0], q[1], q[2])  # (centro 60 -> el arco queda concéntrico con el frente del Escenario)
    return q
def _check_teclado():
    # equivale a (-x, y, 60 - z)  (misma regla que prev_comp.py: colocar(P,(0,0,60),180))
    for p in [(3, 1, 7), (-51.156, 2.2, 8.485)]:
        a = giroY(p, 180); b = (a[0], a[1], a[2] + 60)
        assert abs(b[0] + p[0]) < 1e-6 and abs(b[2] - (60 - p[2])) < 1e-6
_check_teclado()
def amundo(zona, p):   # definición final (teclado: giro 180° y +60 en Z)
    _, cmp_ = ZONAS[zona]; q = giroY(tuple(p), cmp_["yaw"])
    pos = (0, 0, 60) if zona == "teclado" else cmp_["pos"]
    return tuple(a + b for a, b in zip(q, pos))
def ydir(zona, v):
    """dirección local -> mundo (solo giro)"""
    return giroY(tuple(v), ZONAS[zona][1]["yaw"])
_ANC = None
def anclas_zonas():
    """{zona: {nombre: {pos, mira, fov, desc}}} en coordenadas de mundo"""
    global _ANC
    if _ANC: return _ANC
    out = {}
    for z in ORDEN:
        d = cargar(ZONAS[z][0]); out[z] = {}
        for a in d["anclas"]:
            e = dict(pos=amundo(z, a["pos"]), desc=a.get("desc", ""))
            if a.get("mira"): e["mira"] = amundo(z, a["mira"])
            if a.get("fov"): e["fov"] = a["fov"]
            out[z][a["name"]] = e
    _ANC = out; return out
