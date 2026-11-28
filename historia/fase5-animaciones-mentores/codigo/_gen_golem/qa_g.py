# QA de los 25 despertares: 5 poses por golem (t = 0, .25, .5, .7, .9) -> previews/qa_golems_<k>.jpg (3 golems por hoja). uso: python3 qa_g.py [golem ...]
import sys, os, json, subprocess, copy
sys.path.insert(0, os.path.dirname(__file__))
import numpy as np
import clips_golem as CG
from anim_core import evaluar, rot
from comun import euler
RAIZ = "/workspace/mixing-line-v5/animaciones-mentores"; B = "/workspace/tools/blender-4.2.3-linux-x64/blender"
CLIP = os.environ.get("QA_CLIP", "despertar_historia"); TS = [float(x) for x in os.environ.get("QA_T", "0.0,0.3,0.55,0.72,0.9").split(",")]
def corners(p):
    R = rot(*p["rot"]); h = np.array(p["size"])/2
    return np.array([R @ (np.array([a, b, c])*h) + p["center"] for a in (-1, 1) for b in (-1, 1) for c in (-1, 1)])
def main(noms):
    os.makedirs(f"{RAIZ}/modelo_qa", exist_ok=True); os.makedirs(f"{RAIZ}/render/qa", exist_ok=True); nombres = []; meta = []
    for n in noms:
        sp, G, C = CG.construir_clips(n)
        for c in C.values():
            if c.nombre not in CG.SIN_SUELO: CG.suelo(sp, c, "plantar" if (c.nombre in CG.PLANTAR and G["arq"] != "flotante") else "no_hundir")
            c.ordenar()
        ds = []
        for t in TS:
            pose = evaluar(C[CLIP], t); aux = evaluar(C["criaturas_quietas" if t < 0.2 else "criaturas"], t)
            for g, v in aux.items(): pose[g] = [x + y for x, y in zip(pose.get(g, [0]*6), v)]
            W = sp.mundo(pose); d = copy.deepcopy(sp.d)
            for p in d["parts"]:
                g = p["group"]; Rg = W[g][:3, :3]; c_ = Rg @ (np.array(p["center"]) - sp.piv[g]) + W[g][:3, 3]
                p["center"] = [float(x) for x in c_]; p["rot"] = list(euler(Rg @ rot(*p["rot"])))
            ds.append(d)
        pts = np.vstack([np.vstack([corners(p) for p in d["parts"]]) for d in ds])
        tot = [float(pts[:, 0].max() - pts[:, 0].min()), float(max(pts[:, 1].max(), 1)), float(pts[:, 2].max() - pts[:, 2].min())]
        for k, d in enumerate(ds):
            d["totalSize"] = tot; nm = f"{n}__{CLIP}__{k}"; json.dump(d, open(f"{RAIZ}/modelo_qa/golem_{nm}.json", "w")); nombres.append(nm)
        meta.append((n, C[CLIP].dur))
    subprocess.run([B, "-b", "-P", f"{RAIZ}/_gen_golem/render_golem.py", "--", "rapido", f"{RAIZ}/modelo_qa", f"{RAIZ}/render/qa", "10"] + nombres, capture_output=True)
    from PIL import Image, ImageDraw, ImageFont
    F = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 22); F2 = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 17)
    W = 250; por = 4; hojas = [meta[i:i+por] for i in range(0, len(meta), por)]
    for h, grupo in enumerate(hojas):
        sh = Image.new("RGB", (len(TS)*W, len(grupo)*(W+34)), (28, 22, 18)); d = ImageDraw.Draw(sh)
        for r, (n, dur) in enumerate(grupo):
            y = r*(W+34); d.text((8, y+4), f"golem {n} · {CLIP}  ({dur:.1f} s)", font=F, fill=(240, 225, 200))
            for k, t in enumerate(TS):
                im = Image.open(f"{RAIZ}/render/qa/{n}__{CLIP}__{k}_34.png").convert("RGB").resize((W, W), Image.LANCZOS)
                sh.paste(im, (k*W, y+34)); d.text((k*W+6, y+W+8-24), f"t={t:.2f}", font=F2, fill=(210, 190, 160))
        sh.save(f"{RAIZ}/previews/qa_golems_{os.environ.get('QA_PREFIJO', '')}{h+1}{os.environ.get('QA_TAG', '')}.jpg", quality=80)
    print(len(meta), "golems ->", len(hojas), "hojas")
if __name__ == "__main__":
    import glob
    ORD = ["compas", "primavera", "girasoles", "cerezo", "bambu", "selva", "sabana", "desierto", "oasis", "oeste", "playa", "arrecife", "manglar", "otono", "luciernagas", "pantano", "hongos", "cristal", "ruinas", "volcan", "tormenta", "invierno", "glaciar", "aurora", "montana"]
    main(sys.argv[1:] or ORD)
