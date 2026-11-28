# Composición de escenas para render: zona + golem/personajes posados con sus clips (cinemática directa de anim_core).
import json, math, os, sys, subprocess
import numpy as np
sys.path.insert(0, "/workspace/mixing-line-v4/golems/_gen"); sys.path.insert(0, "/workspace/mixing-line-v4/animaciones/pack/_gen")
from comun import R, euler
BASE = "/workspace/mixing-line-v5/minijuegos-ritmo/5-campanas"
BLENDER = "/workspace/tools/blender-4.2.3-linux-x64/blender"

def zona():
    return json.load(open(f"{BASE}/zona/zona_campanas.json"))

def posar(sp, pose, pos=(0, 0, 0), yaw=0.0, pre=""):
    """sp: anim_core.Especie; pose {g:[rx,ry,rz,px,py,pz]} -> lista de parts en mundo (Roblox)."""
    W = sp.mundo(pose)
    T = np.eye(4); T[:3, :3] = R(0, yaw, 0); T[:3, 3] = pos
    out = []
    for p in sp.parts:
        g = p["group"]; Wg = T @ W[g]
        c = Wg[:3, :3] @ (np.array(p["center"]) - sp.piv[g]) + Wg[:3, 3]
        Rw = Wg[:3, :3] @ R(*p["rot"])
        q = dict(p); q["name"] = pre + p["name"]; q["center"] = c.round(4).tolist(); q["rot"] = list(euler(Rw)); q.setdefault("shape", "Block")
        out.append(q)
    return out

def pose_clip(C, nombre, t, extra=None):
    from anim_core import evaluar
    c = C[nombre]; c.ordenar(); P = evaluar(c, t)
    for e in (extra or []):
        c2 = C[e[0]]; c2.ordenar(); P2 = evaluar(c2, e[1])
        for g, v in P2.items():
            P[g] = [a + b for a, b in zip(P.get(g, [0]*6), v)]
    return P

def luces_zona(Z, fuerza=1.0, bombillas=True):
    L = []
    for f in Z["focos"]:
        L.append(dict(tipo="foco", pos=f["pos"], obj=f["obj"], energia=12000*fuerza, color=f["color"], angulo=f["angulo"], blend=0.55, radio=0.6))
    if bombillas:
        for i, b in enumerate(Z["bombillas"]):
            L.append(dict(tipo="punto", pos=b, energia=30*fuerza, color="#FFC48A", radio=0.15))
    for p in Z["parts"]:
        if p["name"].startswith(("Farol", "Arco_Farolillo")) and p["material"] == "Neon":
            L.append(dict(tipo="punto", pos=p["center"], energia=700*fuerza, color="#FFB870", radio=0.4))
    return L

def render(nombre, E, bloquear=True):
    os.makedirs(f"{BASE}/_tmp", exist_ok=True)
    js = f"{BASE}/_tmp/escena_{nombre}.json"; json.dump(E, open(js, "w"))
    cmd = [BLENDER, "-b", "-P", f"{BASE}/_gen/render_escena.py", "--", js]
    if not bloquear: return subprocess.Popen(cmd, stdout=open(f"{BASE}/_tmp/log_{nombre}.txt", "w"), stderr=subprocess.STDOUT)
    r = subprocess.run(cmd, capture_output=True, text=True)
    errs = [l for l in r.stdout.splitlines() if "RENDER" in l or "Error" in l]
    print("\n".join(errs[-12:]))
    return r
