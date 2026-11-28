# Utilidades de QA: congela una pose (o clip@t) en JSON de modelo y la renderiza.  (Fase 4)
import sys, json, copy, os
import numpy as np
import clips_sombra as CG
import clips_extra as X
from anim_core import evaluar, rot
from comun import euler
RAIZ = "/workspace/mixing-line-v5/animaciones-sombra"
def clips(nombre):
    sp, G, C = CG.construir_clips(nombre)
    sin = CG.SIN_SUELO | X.SIN_SUELO.get(nombre, set())
    for c in C.values():
        if c.nombre not in sin: CG.suelo(sp, c, "plantar" if c.nombre in CG.PLANTAR else "no_hundir")
        c.ordenar()
    return sp, G, C
def congelar_pose(sp, pose, salida):
    W = sp.mundo(pose); d = copy.deepcopy(sp.d)
    for p in d["parts"]:
        g = p["group"]; Rg = W[g][:3, :3]
        c = Rg @ (np.array(p["center"]) - sp.piv[g]) + W[g][:3, 3]
        p["center"] = [float(x) for x in c]; p["rot"] = list(euler(Rg @ rot(*p["rot"])))
    if salida is None: return d
    os.makedirs(f"{RAIZ}/modelo_qa", exist_ok=True)
    json.dump(d, open(f"{RAIZ}/modelo_qa/{salida}.json", "w")); return d
def congelar(sp, C, clip, t, salida=None):
    pose = evaluar(C[clip], t); aux = evaluar(C["secundario"], t)
    for g, v in aux.items(): pose[g] = [a + b for a, b in zip(pose.get(g, [0]*6), v)]
    return congelar_pose(sp, pose, salida)
