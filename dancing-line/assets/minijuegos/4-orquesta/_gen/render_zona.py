import sys, json, math; sys.path.insert(0, "/workspace/mixing-line-v5/minijuegos-ritmo/4-orquesta/_gen")
import numpy as np
from escenas import *
from comun import R, euler
Z = zona()
Z["parts"] = [p for p in Z["parts"] if not p.get("sensor")]
AN = {a["name"]: a for a in Z["anclas"]}
ESPECIES = {"Izq": "rana", "Arr": "gallina", "Der": "vaca", "Aba": "pato"}
ESCALA = {"rana": 1.6, "gallina": 1.4, "vaca": 0.95, "pato": 1.35}
def animal(esp, pos, mira, pre, escala=1.0):
    d = json.load(open(f"/workspace/mixing-line-v4/animales-voxel/animales/animal_{esp}.json"))
    dx, dz = mira[0] - pos[0], mira[2] - pos[2]; yaw = math.degrees(math.atan2(-dx, -dz))   # el frente del animal es -Z
    Rm = R(0, yaw, 0); out = []
    for p in d["parts"]:
        q = dict(p); q["name"] = pre + p["name"]
        q["center"] = (Rm @ (np.array(p["center"])*escala) + np.array(pos)).round(4).tolist()
        q["size"] = [v*escala for v in p["size"]]; q["rot"] = list(euler(Rm @ R(*p["rot"]))); q.setdefault("shape", "Block")
        out.append(q)
    return out
def musicos(especies=ESPECIES):
    out = []
    for sec, esp in especies.items():
        for k in range(1, 5):
            a = AN[f"PuntoMusico_{sec}_{k}"]; out += animal(esp, a["pos"], a["mira"], f"anim_{sec}{k}_", ESCALA[esp])
    return out
def entorno():
    return [dict(name="env_suelo", shape="Block", size=[220, 0.2, 220], center=[0, -0.1, 0], rot=[0, 0, 0], color="#3B332C", material="Slate"),
            dict(name="env_pared", shape="Block", size=[220, 80, 2], center=[0, 40, -46], rot=[0, 0, 0], color="#2E2620", material="Slate")]
def luces_orquesta(Z, k=1.0, farol=None):
    L = luces_zona(Z, fuerza=1.6*k)
    L += [dict(tipo="area", pos=[-40, 50, 60], obj=[0, 0, -4], energia=80000*k, color="#FFE2C0", tam=45),
          dict(tipo="area", pos=[44, 30, 34], obj=[0, 2, -4], energia=26000*k, color="#FFD2A6", tam=35),
          dict(tipo="area", pos=[0, 26, 6], obj=[0, 4, -16], energia=26000*k, color="#FFE0B8", tam=30),       # baño frontal en la concha
          dict(tipo="area", pos=[0, 40, 16], obj=[0, 0, 16.01], energia=14000*k, color="#FFE6C8", tam=40),    # explanada
          dict(tipo="foco", pos=[0, 20, 2], obj=[0, 3, -14], energia=30000*k, color="#FFE0B8", angulo=60, blend=0.6, radio=1.0),
          dict(tipo="foco", pos=[0, 14, 14], obj=[0, 2, 3.4], energia=9000*k, color="#FFE6C4", angulo=22, blend=0.5, radio=0.5),
          dict(tipo="foco", pos=[0, 22, 4], obj=[0, 21, -7], energia=9000*k, color="#FFE0B8", angulo=14, blend=0.4, radio=0.4)]    # ovaciómetro
    for p in Z["parts"]:
        if p["name"].startswith(("Concha_Lampara", "Arco_Farol")) and p["material"] == "Neon":
            L.append(dict(tipo="punto", pos=p["center"], energia=900*k, color="#FFC890", radio=0.5))
        if farol and p["name"] == f"Farol_{farol}":
            L.append(dict(tipo="punto", pos=p["center"], energia=2500*k, color=p["color"], radio=0.6))
    return L
def con_farol(parts, sec):
    out = []
    for p in parts:
        if p["name"] == f"Farol_{sec}": p = dict(p, emision=4.0)
        elif p["name"].startswith("Farol_"): p = dict(p, color="#6B5A48", material="Glass")
        out.append(p)
    return out
if __name__ == "__main__":
    modo = sys.argv[1] if len(sys.argv) > 1 else "todo"
    parts = con_farol(list(Z["parts"]), "Arr") + musicos() + entorno(); L = luces_orquesta(Z, farol="Arr")
    cams = []
    if modo in ("todo", "heroe"): cams.append(dict(nombre="zona_heroe", pos=[34, 26, 48], obj=[-1, 5.0, -6], lente=26, res=[1800, 1100], samples=96))
    if modo in ("todo", "plano"): cams.append(dict(nombre="zona_plano", pos=[0, 160, 0.01], obj=[0, 0, 0], orto=60, res=[1400, 1400], samples=48))
    if modo in ("todo", "detalle"): cams.append(dict(nombre="zona_detalle", pos=[8, 9.0, 10.0], obj=[-1, 4.5, -14], lente=26, res=[1800, 1100], samples=96))
    if modo in ("todo", "frente"): cams.append(dict(nombre="zona_frente", pos=[0, 9, 48], obj=[0, 6, 0], lente=26, res=[1800, 1100], samples=96))
    if modo in ("todo", "juego"): cams.append(dict(nombre="zona_juego", pos=[0, 10.5, 17], obj=[0, 4.6, -12], lente=24, res=[1920, 1080], samples=64))
    if modo == "debug":
        cams.append(dict(nombre="zona_debug", pos=[34, 26, 48], obj=[-1, 5, -6], lente=26, res=[900, 550], samples=16))
        cams.append(dict(nombre="zona_debug2", pos=[0, 10.5, 17], obj=[0, 4.6, -12], lente=24, res=[960, 540], samples=16))
        cams.append(dict(nombre="zona_debug3", pos=[0, 160, 0.01], obj=[0, 0, 0], orto=60, res=[700, 700], samples=12))
    E = dict(parts=parts, luces=L, camaras=cams, salida=f"{BASE}/zona/render", fondo="#1C140F", fondo_fuerza=0.35, neon=4.0, exposicion=0.0, samples=64)
    render("zona_" + modo, E)
