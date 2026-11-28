# Poser: congela la pose de un personaje en el instante T de una escena (según las pistas del índice de clips). Uso: poser.py <familia: m|s> pedidos.json
# pedido = {id, pj, T, pistas:[{t,tipo,clip,ritmo,hasta,mantener,bucle}]}  -> modelo_poses/<id>.json (Parts en el marco local del personaje, pies en el origen)
import sys, json, os, copy
fam, ped = sys.argv[1], json.load(open(sys.argv[2]))
if fam == "m":
    sys.path.insert(0, "/workspace/mixing-line-v5/animaciones-mentores/_gen"); import qa_m as Q
    def cargar(pj): return Q.clips(pj)
else:
    sys.path.insert(0, "/workspace/mixing-line-v5/animaciones-sombra/_gen"); import qa_lib as Q
    def cargar(pj):
        sp, G, C = Q.clips(pj); return sp, C, "secundario"
import numpy as np
from anim_core import evaluar, rot
from comun import euler
SAL = "/workspace/mixing-line-v5/escenas-b/modelo_poses"; os.makedirs(SAL, exist_ok=True)
def resolver(C, pistas, T, base_def):
    """clip y t local del personaje en T: última acción vigente (bucle/hasta/mantener) o su base."""
    base = base_def; est = (base, None)
    ps = sorted([p for p in pistas if p["t"] <= T + 1e-9], key=lambda p: p["t"])
    for p in ps:
        if p["tipo"] == "base": base = p["clip"]
    res = (base, max(0.0, T - next((p["t"] for p in ps if p["tipo"] == "base" and p["clip"] == base), 0.0)))
    for p in ps:
        if p["tipo"] != "accion" or p["clip"] not in C: continue
        rit = p.get("ritmo") or 1.0; tl = (T - p["t"]) * rit; dur = C[p["clip"]].dur
        if p.get("hasta") is not None and T >= p["hasta"]: continue
        if p.get("bucle"): res = (p["clip"], tl % dur if dur > 0 else 0.0)
        elif tl <= dur: res = (p["clip"], tl)
        elif p.get("mantener"): res = (p["clip"], dur)
    return res
cache = {}
for r in ped:
    pj = r["pj"]
    if pj not in cache: cache[pj] = cargar(pj)
    sp, C, aux = cache[pj]
    clip, tl = resolver(C, r["pistas"], r["T"], "idle")
    if clip not in C: clip, tl = "idle", 0.0
    tl = min(tl, C[clip].dur)
    pose = evaluar(C[clip], tl)
    if aux in C:
        a = evaluar(C[aux], r["T"])
        for g, v in a.items(): pose[g] = [x + y for x, y in zip(pose.get(g, [0]*6), v)]
    W = sp.mundo(pose); d = copy.deepcopy(sp.d)
    for p in d["parts"]:
        g = p["group"]; Rg = W[g][:3, :3]
        c = Rg @ (np.array(p["center"]) - sp.piv[g]) + W[g][:3, 3]
        p["center"] = [float(x) for x in c]; p["rot"] = list(euler(Rg @ rot(*p["rot"])))
    d["clip"] = clip; d["tl"] = round(tl, 3)
    json.dump(d, open(f"{SAL}/{r['id']}.json", "w"))
print("ok", len(ped))
