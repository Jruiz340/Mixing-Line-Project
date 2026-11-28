# Hojas de storyboard para el celular (1080 px de ancho, vertical): una o más por escena, línea de tiempo con las ataduras, y la hoja de C04 con los 25 despertares.
# uso: hojas.py            -> previews/*.jpg  y  modelo/resumen_camaras.json
import json, os, sys, textwrap
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from PIL import Image, ImageDraw, ImageFont
import camara as C, escenas_datos as D
RAIZ = D.RAIZ; REN = f"{RAIZ}/render"; OUT = f"{RAIZ}/previews"
FD = "/usr/share/fonts/truetype/dejavu/"
def F(n, s): return ImageFont.truetype(FD + n, s)
fB, fR, fS, fM = lambda s: F("DejaVuSans-Bold.ttf", s), lambda s: F("DejaVuSans.ttf", s), lambda s: F("DejaVuSans-Oblique.ttf", s), lambda s: F("DejaVuSansMono.ttf", s)
BG = (24, 22, 28); PAN = (40, 37, 48); TXT = (240, 236, 228); DIM = (170, 165, 160); ACC = (255, 196, 72); ROJO = (240, 96, 80)
COL = [(86, 156, 214), (230, 140, 90), (120, 190, 120), (200, 120, 200), (230, 200, 90), (110, 200, 200)]
W = 1080; M = 20; CW = (W - 3*M)//2; CH = round(CW*408/960)
IDX = json.load(open(f"{RAIZ}/modelo/indice_C00_C09.json"))
def recorte(path, w):
    im = Image.open(path).convert("RGB"); W0, H0 = im.size; h0 = round(W0*1000/2350); y0 = (H0 - h0)//2
    return im.crop((0, y0, W0, y0 + h0)).resize((w, round(w*h0/W0)), Image.LANCZOS)
def fmt_s(x): return f"{x:.1f}".rstrip("0").rstrip(".") + " s" if x != int(x) else f"{int(x)} s"
def mov(p):
    m = []
    if "dolly" in p: m.append(f"dolly {p['dolly'][0]}→{p['dolly'][1]} studs" if isinstance(p["dolly"], (list, tuple)) else f"dolly {p['dolly']['d1']}→{p['dolly']['d2']}")
    if "orbita" in p: m.append(f"órbita {p['orbita']['grados']}°")
    if "sigue" in p: m.append("sigue a " + p["sigue"]["a"].split(":")[-1])
    if "pan" in p: m.append("pan a " + p["pan"]["a"].split(":")[-1])
    if "entre" in p:
        ee = p["entre"] if isinstance(p["entre"], (list, tuple)) else [p.get("cam", ""), p["entre"]]
        m.append("entre " + " → ".join(x.split(":")[-1] for x in ee))
    if p.get("shake"): m.append(f"temblor {p['shake']['amp'] if isinstance(p['shake'], dict) else ''}".strip())
    if p.get("roll"): m.append(f"roll {p['roll']}°")
    return " · ".join(m) or "fija"
def info_plano(c, i, spb):
    p = c["planos"][i]; q = C.norm(p, C.resolver(p["cam"]).get("fov") if "cam" in p else None); a = p.get("ata")
    t0 = p["t"]*spb; t1 = (p["t"] + p["dur"])*spb
    if a: ata = ("evento " + a["ev"] + "=" + a["valor"]) if "ev" in a else ("clip " + a["pj"] + "/" + a["clip"]); ata += f"  (±{p.get('err', 0):g} golpe)"
    else: ata = "—"
    return dict(n=i + 1, plano=p["plano"], t=p["t"], dur=p["dur"], t0=t0, t1=t1, fov=q["fov"], mov=mov(p), ata=ata, nota=p.get("nota", ""), sujeto=(p.get("cam") or p.get("sujeto") or "").split(":")[-1])
def cab(d, titulo, sub, alto=118):
    im = Image.new("RGB", (W, alto), PAN); g = ImageDraw.Draw(im)
    g.text((M, 14), titulo, font=fB(34), fill=ACC); g.text((M, 66), sub, font=fR(21), fill=TXT); return im
def linea_tiempo(c, spb):
    h = 176; im = Image.new("RGB", (W, h), BG); g = ImageDraw.Draw(im); x0, x1 = M, W - M; T = c["dur"]
    X = lambda s: x0 + (x1 - x0)*s/T
    for i, p in enumerate(c["planos"]):
        a, b = X(p["t"]*spb), X((p["t"] + p["dur"])*spb); g.rectangle([a, 14, b - 2, 62], fill=COL[i % 6])
        g.text(((a + b)/2 - 9, 22), str(i + 1), font=fB(26), fill=(20, 20, 20)); g.text((a + 4, 66), p["plano"], font=fR(14), fill=DIM)
    idx = IDX.get(c["id"].split(":")[0])
    if idx:
        pj = json.dumps(idx).replace("golem:<clave>", "golem:" + c["id"][4:]) if c["id"].startswith("C04:") else None
        for x in (json.loads(pj)["pistas"] if pj else idx["pistas"]):
            xx = X(x["t"]); cam = x.get("tipo") == "evento" and x.get("ev") == "camara"
            if cam: g.polygon([(xx, 96), (xx - 6, 108), (xx + 6, 108)], fill=ROJO)
            elif x.get("tipo") == "evento": g.ellipse([xx - 3, 110, xx + 3, 116], fill=(120, 170, 255))
            else: g.line([xx, 120, xx, 130], fill=DIM, width=2)
    for s in range(0, int(T) + 1, 5): g.line([X(s), 136, X(s), 142], fill=DIM); g.text((X(s) - 8, 142 - 2), str(s), font=fR(12), fill=DIM)
    g.text((x0, 156), "índice de clips:", font=fR(14), fill=DIM); g.text((x0 + 130, 156), "▼ evento camara", font=fR(14), fill=ROJO); g.text((x0 + 290, 156), "● otro evento", font=fR(14), fill=(120, 170, 255)); g.text((x0 + 430, 156), "| inicio de clip", font=fR(14), fill=DIM)
    return im
def bloque(c, i, spb, nombres):
    d = info_plano(c, i, spb); fr = [f for f in nombres if os.path.exists(f)]
    lineas = textwrap.wrap(d["nota"], 62) + textwrap.wrap(f"fov {d['fov']:g} · {d['mov']}", 62) + textwrap.wrap("ata: " + d["ata"], 62)
    h = 44 + CH + 14 + 26*len(lineas) + 16; im = Image.new("RGB", (W, h), BG); g = ImageDraw.Draw(im)
    g.rectangle([M, 6, W - M, 40], fill=COL[i % 6]); g.text((M + 10, 9), f"{d['n']}  {d['plano']}", font=fB(24), fill=(20, 20, 20))
    g.text((M + 230, 12), f"golpes {d['t']}–{d['t'] + d['dur']} ({d['dur']})  ·  {d['t0']:g}–{d['t1']:g} s", font=fM(19), fill=(20, 20, 20))
    for k, f in enumerate(fr[:2]): im.paste(recorte(f, CW), (M + k*(CW + M), 48))
    if len(fr) == 1:
        g.rectangle([M*2 + CW, 48, M*2 + 2*CW, 48 + CH], fill=PAN)
        g.text((M*2 + CW + 14, 56), "cámara fija\n(un solo cuadro)", font=fR(18), fill=DIM)
        if d["sujeto"]: g.text((M*2 + CW + 14, 110), "ancla/sujeto:\n" + d["sujeto"], font=fR(17), fill=DIM)
    y = 48 + CH + 10
    for k, ln in enumerate(lineas): g.text((M, y), ln, font=fR(20) if k < len(textwrap.wrap(d["nota"], 62)) else fR(17), fill=TXT if k < len(textwrap.wrap(d["nota"], 62)) else DIM); y += 26
    return im
def apilar(ims):
    H = sum(i.size[1] for i in ims); out = Image.new("RGB", (W, H), BG); y = 0
    for i in ims: out.paste(i, (0, y)); y += i.size[1]
    return out
def hojas_escena(e, nomb, resumen):
    c = C.compilar(e); pr = C.revisar(c); spb = 60.0/c["bpm"]; n = len(c["planos"])
    errs = [p.get("err", 0) for p in c["planos"] if p.get("ata")]
    resumen[c["id"].split(":")[0]] = dict(titulo=c.get("titulo", ""), bpm=c["bpm"], golpes=c["golpes"], dur=c["dur"], planos=n, ataduras=len(errs), err_max=max(errs) if errs else 0, problemas=pr)
    sub = f"{c['dur']} s · {c['bpm']} bpm · {c['golpes']} golpes · {n} planos · {len(errs)} ataduras (máx {max(errs) if errs else 0:g} golpe)"
    pags = [list(range(k, min(k + 4, n))) for k in range(0, n, 4)]; sal = []
    for pg, ids in enumerate(pags):
        ims = [cab(c, f"{c['id'].split(':')[0]}  {c.get('titulo', '')}" + (f"   ({pg + 1}/{len(pags)})" if len(pags) > 1 else ""), sub)]
        if pg == 0: ims.append(linea_tiempo(c, spb))
        for i in ids:
            fs = [f"{REN}/{nomb(c, i, t)}.png" for t in ("a", "b")]; ims.append(bloque(c, i, spb, fs))
        sal.append(apilar(ims))
    return c, sal
def main():
    os.makedirs(OUT, exist_ok=True)
    for f in os.listdir(OUT): os.remove(f"{OUT}/{f}")
    resumen = {}; arch = []
    def nm(c, i, t): return f"{c['id'].split(':')[0]}_{i + 1}{t}"
    for e in D.ESC:
        c, sal = hojas_escena(e, nm, resumen)
        for k, im in enumerate(sal):
            fn = f"{OUT}/storyboard_{c['id'].split(':')[0]}" + (f"_{k + 1}" if len(sal) > 1 else "") + ".jpg"; im.save(fn, quality=82, optimize=True); arch.append(fn)
    # C04: plantilla (golem del Compás) + 25 despertares
    c, sal = hojas_escena(C.c04("compas"), nm, resumen); resumen["C04"]["titulo"] = "Despertar de un golem (plantilla; 25 variantes por datos)"
    for k, im in enumerate(sal):
        fn = f"{OUT}/storyboard_C04" + (f"_{k + 1}" if len(sal) > 1 else "") + ".jpg"; im.save(fn, quality=82, optimize=True); arch.append(fn)
    cl = list(D.DESPERTAR); errs = []; tipos = {}; pr_t = []
    for q in cl:
        cc = C.compilar(C.c04(q)); pr = C.revisar(cc); pr_t += pr; errs += [p.get("err", 0) for p in cc["planos"] if p.get("ata")]; tipos[q] = cc["planos"][1]["plano"]
    resumen["C04"].update(variantes=len(cl), ataduras_variantes=len(errs), err_max_variantes=max(errs), problemas_variantes=pr_t, planos_variante=len(cc["planos"]))
    th = Image.new("RGB", (W, 0))
    for pg in range(0, len(cl), 14):
        sub = cl[pg:pg + 14]; filas = (len(sub) + 1)//2; H = 118 + filas*(CH + 40) + M
        im = Image.new("RGB", (W, H), BG); im.paste(cab(None, f"C04  25 despertares ({pg//14 + 1}/2)", "plano 3 (PM) de cada golem, a mitad del despertar · cámara = ancla del Teclado"), (0, 0)); g = ImageDraw.Draw(im)
        for j, q in enumerate(sub):
            x = M + (j % 2)*(CW + M); y = 118 + (j//2)*(CH + 40) + 8; f = f"{REN}/C04v_{q}.png"
            if os.path.exists(f): im.paste(recorte(f, CW), (x, y))
            g.text((x, y + CH + 4), f"{D.DESPERTAR[q]['cap']:>2}  {q}  ·  plano 2 {tipos[q]}", font=fR(18), fill=TXT)
        fn = f"{OUT}/storyboard_C04_variantes_{pg//14 + 1}.jpg"; im.save(fn, quality=82, optimize=True); arch.append(fn)
    return resumen, arch
if __name__ == "__main__":
    r, a = main(); json.dump(r, open(f"{RAIZ}/modelo/resumen_camaras.json", "w"), ensure_ascii=False, indent=1); print(len(a), "hojas")
