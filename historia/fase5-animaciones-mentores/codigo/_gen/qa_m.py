# QA de la Fase 5 (mentores, Pinta, Lucero): 4 poses por clip -> hojas para teléfono previews/qa_<pj>_<k>.jpg.
# uso: python3 qa_m.py <pj> [clip ...]     (sin clips = todos los nuevos). QA_TAG=_v2 para no pisar hojas.
import sys, os, json, subprocess, copy
sys.path.insert(0, os.path.dirname(__file__))
import numpy as np
import clips_mentor as CG
import clips_extra as X
import clips_historia_m as H
from anim_core import evaluar, rot
from comun import euler
RAIZ = "/workspace/mixing-line-v5/animaciones-mentores"; B = "/workspace/tools/blender-4.2.3-linux-x64/blender"
def clips(pj):
    if pj.startswith("lucero"):
        import clips_lucero as L
        N = L.N; sp = CG.Especie("mentor_" + pj); C = N.C
        for c in C.values():
            if not c.meta.get("aditivo"): N.suelo(c, N.PLANTAR.get(c.nombre, "no_hundir"))
            c.ordenar()
        return sp, C, "mariquitas"
    sp, G, C = CG.construir_clips(pj)
    sin = CG.SIN_SUELO | X.SIN_SUELO.get(pj, set())
    for c in C.values():
        if c.nombre not in sin: CG.suelo(sp, c, "plantar" if (c.nombre in CG.PLANTAR and G["arq"] != "flotante") else "no_hundir")
        c.ordenar()
    return sp, C, "secundario"
def congelar(sp, C, aux, clip, t):
    pose = evaluar(C[clip], t); a = evaluar(C[aux], t)
    for g, v in a.items(): pose[g] = [x + y for x, y in zip(pose.get(g, [0]*6), v)]
    W = sp.mundo(pose); d = copy.deepcopy(sp.d)
    for p in d["parts"]:
        g = p["group"]; Rg = W[g][:3, :3]; c = Rg @ (np.array(p["center"]) - sp.piv[g]) + W[g][:3, 3]
        p["center"] = [float(x) for x in c]; p["rot"] = list(euler(Rg @ rot(*p["rot"])))
    return d
def corners(p):
    R = rot(*p["rot"]); h = np.array(p["size"])/2
    return np.array([R @ (np.array([a, b, c])*h) + p["center"] for a in (-1, 1) for b in (-1, 1) for c in (-1, 1)])
def main(pj, lista=None, samples=10, tiempos=None):
    sp, C, aux = clips(pj); lista = lista or H.NUEVOS[pj]; nombres = []; meta = []
    os.makedirs(f"{RAIZ}/render/qa", exist_ok=True); os.makedirs(f"{RAIZ}/modelo_qa", exist_ok=True)
    for cn in lista:
        ts = (tiempos or {}).get(cn, [0.15, 0.4, 0.65, 0.9]); ds = [congelar(sp, C, aux, cn, t) for t in ts]
        pts = np.vstack([np.vstack([corners(p) for p in d["parts"]]) for d in ds])
        tot = [float(pts[:, 0].max() - pts[:, 0].min()), float(max(pts[:, 1].max(), 1)), float(pts[:, 2].max() - pts[:, 2].min())]
        for k, d in enumerate(ds):
            d["totalSize"] = tot; nm = f"{pj}__{cn}__{k}"; json.dump(d, open(f"{RAIZ}/modelo_qa/mentor_{nm}.json", "w")); nombres.append(nm)
        meta.append((cn, ts, C[cn].dur))
    subprocess.run([B, "-b", "-P", f"{RAIZ}/_gen/render_mentor.py", "--", "rapido", f"{RAIZ}/modelo_qa", f"{RAIZ}/render/qa", str(samples)] + nombres, capture_output=True)
    from PIL import Image, ImageDraw, ImageFont
    F = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 22); F2 = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 18)
    W = 300; por = 4; hojas = [meta[i:i+por] for i in range(0, len(meta), por)]
    os.makedirs(f"{RAIZ}/previews", exist_ok=True)
    for h, grupo in enumerate(hojas):
        sh = Image.new("RGB", (4*W, len(grupo)*(W+34)), (28, 22, 18)); d = ImageDraw.Draw(sh)
        for r, (cn, ts, dur) in enumerate(grupo):
            y = r*(W+34); d.text((8, y+4), f"{pj} · {cn}  ({dur:.1f} s)", font=F, fill=(240, 225, 200))
            for k, t in enumerate(ts):
                im = Image.open(f"{RAIZ}/render/qa/{pj}__{cn}__{k}_34.png").convert("RGB").resize((W, W), Image.LANCZOS)
                sh.paste(im, (k*W, y+34)); d.text((k*W+6, y+W+8-26), f"t={t:.2f}", font=F2, fill=(210, 190, 160))
        sh.save(f"{RAIZ}/previews/qa_{pj}_{h+1}{os.environ.get('QA_TAG', '')}.jpg", quality=82)
    print(pj, len(meta), "clips ->", len(hojas), "hojas")
if __name__ == "__main__": main(sys.argv[1], sys.argv[2:] or None)
