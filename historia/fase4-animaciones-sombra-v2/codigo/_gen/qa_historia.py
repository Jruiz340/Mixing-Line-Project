# QA de la Fase 4: renderiza 4 poses por clip y compone hojas de contacto para teléfono (previews/qa_<pj>_<k>.jpg).
# uso: python3 qa_historia.py <pj> [clip ...]   (sin clips = todos los nuevos del personaje)
import sys, os, json, subprocess, glob
sys.path.insert(0, os.path.dirname(__file__))
import numpy as np, qa_lib as Q, clips_historia as H
RAIZ = Q.RAIZ; B = "/workspace/tools/blender-4.2.3-linux-x64/blender"
TIEMPOS = {}                       # clip -> lista de t (si no, 4 por defecto)
def corners(p):
    from anim_core import rot
    R = rot(*p["rot"]); h = np.array(p["size"])/2
    return np.array([R @ (np.array([a, b, c])*h) + p["center"] for a in (-1, 1) for b in (-1, 1) for c in (-1, 1)])
def main(pj, clips_=None, samples=10):
    sp, G, C = Q.clips(pj); clips_ = clips_ or H.NUEVOS[pj]; nombres = []; meta = []
    os.makedirs(f"{RAIZ}/render/qa", exist_ok=True)
    for cn in clips_:
        ts = TIEMPOS.get(cn, [0.15, 0.4, 0.65, 0.9]); ds = [Q.congelar(sp, C, cn, t) for t in ts]
        pts = np.vstack([np.vstack([corners(p) for p in d["parts"]]) for d in ds])
        tot = [float(pts[:, 0].max() - pts[:, 0].min()), float(max(pts[:, 1].max(), 1)), float(pts[:, 2].max() - pts[:, 2].min())]
        for k, d in enumerate(ds):
            d["totalSize"] = tot; nm = f"{pj}__{cn}__{k}"
            json.dump(d, open(f"{RAIZ}/modelo_qa/sombra_{nm}.json", "w")); nombres.append(nm)
        meta.append((cn, ts, C[cn].dur))
    subprocess.run([B, "-b", "-P", f"{RAIZ}/_gen/render_sombra.py", "--", "rapido", f"{RAIZ}/modelo_qa", f"{RAIZ}/render/qa", str(samples)] + nombres, capture_output=True)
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
