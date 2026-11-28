# QA: congela poses de clips en JSON (modelo_qa/) para renderizarlas con render_sombra.py. Uso: qa_pose_s.py <nombre> clip@t ...
import sys, json, copy, os
import numpy as np
import clips_mentor as CG
import clips_extra as X
from anim_core import evaluar, rot
from comun import euler
nombre = sys.argv[1]; pedidos = sys.argv[2:]
sp, G, C = CG.construir_clips(nombre)
sin = CG.SIN_SUELO | X.SIN_SUELO.get(nombre, set())
for c in C.values():
    if c.nombre not in sin: CG.suelo(sp, c, "plantar" if c.nombre in CG.PLANTAR else "no_hundir")
    c.ordenar()
os.makedirs("/workspace/mixing-line-v5/animaciones-mentores/modelo_qa", exist_ok=True)
for pd in pedidos:
    n, t = pd.split("@"); t = float(t)
    pose = evaluar(C[n], t); aux = evaluar(C["secundario"], t)
    for g, v in aux.items(): pose[g] = [a + b for a, b in zip(pose.get(g, [0]*6), v)]
    W = sp.mundo(pose); d = copy.deepcopy(sp.d); P = []
    for p in d["parts"]:
        g = p["group"]; Rg = W[g][:3, :3]
        c = Rg @ (np.array(p["center"]) - sp.piv[g]) + W[g][:3, 3]
        p["center"] = [float(x) for x in c]; p["rot"] = list(euler(Rg @ rot(*p["rot"]))); P.append(p)
    d["parts"] = P
    json.dump(d, open(f"/workspace/mixing-line-v5/animaciones-mentores/modelo_qa/mentor_{nombre}-{n}.json", "w"))
print("ok")
