# Genera los cuadros del storyboard: resuelve cámara (camara.solve), posa personajes (poser), arma la escena real y renderiza con Blender.
# uso: frames.py poses | escenas [ids] | lista    (los renders los lanza render_frames.sh con log)
import json, math, os, sys, subprocess
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
import escena_mundo as W, camara as C, escenas_datos as D, mundo as M
RAIZ = D.RAIZ; RES = (960, 540)
MOV = ("dolly", "orbita", "sigue", "pan", "entre")
def lista_frames(ids=None):
    fr = []
    for e in D.ESC:
        if ids and e["id"] not in ids: continue
        c = C.compilar(e); spb = 60.0/c["bpm"]
        for i, p in enumerate(c["planos"]):
            mov = any(k in p for k in MOV) or p["plano"] == "RESPIRO"
            for tag, u in (("a", 0.0), ("b", 0.97)) if mov else (("a", 0.0),):
                fr.append(dict(esc=e["id"], i=i, tag=tag, u=u, c=c, p=p, cfg=W.merge(e["mundo"], p.get("mundo")), spb=spb, T=(p["t"] + u*p["dur"])*spb, clave=None))
    # C04: plantilla con el Golem del Compás (4 planos)
    if not ids or "C04" in ids:
        e = C.c04("compas"); c = C.compilar(e); spb = 60.0/c["bpm"]
        for i, p in enumerate(c["planos"]):
            for tag, u in (("a", 0.0), ("b", 0.97)) if i == 1 else (("a", 0.0),):
                cfg = dict(escenario=0, teclas=1 if i == 3 else 0, vivos="piedra", calderon=1.0, cielo=0, luz=0)
                fr.append(dict(esc="C04", i=i, tag=tag, u=u, c=c, p=p, cfg=cfg, spb=spb, T=(p["t"] + u*p["dur"])*spb, clave="compas"))
    return fr
def nombre(f): return f"C04v_{f['clave']}" if f["esc"] == "C04v" else f"{f['esc']}_{f['i']+1}{f['tag']}"
def variantes_c04():
    fr = []
    for cl in D.DESPERTAR:
        e = C.c04(cl); c = C.compilar(e); spb = 60.0/c["bpm"]; p = c["planos"][2]
        fr.append(dict(esc="C04v", i=2, tag="a", u=0.5, c=c, p=p, cfg=dict(escenario=0, teclas=0, vivos="piedra", calderon=1.0, cielo=0, luz=0), spb=spb, T=(p["t"] + 0.5*p["dur"])*spb, clave=cl))
    return fr
def pedidos_poses(fr):
    ped = {"m": [], "s": []}
    for f in fr:
        if f["esc"] == "C04": continue
        lst = [(pj, None) for (pj, _p, _m) in W.reparto(f["esc"], f["T"])] if f["esc"] in W.CASTB else W.CAST.get(f["esc"], [])
        for (pj, anc) in lst:
            ped[W.FAM[pj]].append(dict(id=f"{nombre(f)}__{pj}", pj=pj, T=f["T"], pistas=W.pistas_de(f["esc"], pj)))
    return ped
def correr_poses(fr):
    ped = pedidos_poses(fr)
    for fam, lst in ped.items():
        js = f"{RAIZ}/_tmp/ped_{fam}.json"; json.dump(lst, open(js, "w"))
        r = subprocess.run([sys.executable, f"{RAIZ}/_gen/poser.py", fam, js], capture_output=True, text=True); print(fam, r.stdout.strip(), r.stderr[-400:])
def escena_json(f):
    esc, cfg, p = f["esc"], f["cfg"], f["p"]
    poses = {}
    lst = [(pj, None) for (pj, _p, _m) in W.reparto(esc, f["T"])] if esc in W.CASTB else W.CAST.get(esc, [])
    for (pj, anc) in lst:
        fp = f"{RAIZ}/modelo_poses/{nombre(f)}__{pj}.json"
        if os.path.exists(fp): poses[pj] = json.load(open(fp))["parts"]
    extra = None
    c04 = esc in ("C04", "C04v"); cl = f.get("clave")
    if c04:
        T = f["T"]; k = 0 if T < 3.2 else min(4, int(math.ceil((T - 3.2)/5.5*4)))
        extra = [(cl, "teclado:Golem_" + cl, k)]
    P, L, sky = W.armar(esc if not c04 else "C04", p, f["u"], f["T"], cfg, poses) if not c04 else W.armar("C04", p, f["u"], f["T"], cfg, {})
    if c04:
        a = C.resolver("teclado:Golem_" + cl); P += W.F.golem_parts(cl, a["pos"], a["mira"], extra[0][2], "GA_" + cl + "_")
    sol = C.solve(p, f["u"]*p["dur"], spb=f["spb"])
    cam = dict(nombre=nombre(f), pos=list(sol["pos"]), obj=list(sol["look"]), fov=sol["fov"], res=list(RES), samples=int(os.environ.get("SAMPLES", 40)), rodar=sol["roll"])
    P = P + W.suelo(cfg)
    E = dict(parts=P, luces=L, camaras=[cam], cielo=sky, fondo="#8A8478", fondo_fuerza=1.0, neon=4.0, exposicion=0.0, samples=40, niebla=cfg.get("niebla"))
    return E
def guardar_jsons(fr):
    os.makedirs(f"{RAIZ}/_tmp/esc", exist_ok=True); os.makedirs(f"{RAIZ}/render", exist_ok=True)
    lst = []
    for f in fr:
        E = escena_json(f); E["salida"] = f"{RAIZ}/render"; js = f"{RAIZ}/_tmp/esc/{nombre(f)}.json"; json.dump(E, open(js, "w")); lst.append(js)
    open(f"{RAIZ}/_tmp/esc/lista.txt", "w").write("\n".join(lst) + "\n"); return lst
if __name__ == "__main__":
    modo = sys.argv[1]; ids = sys.argv[2:] or None
    fr = variantes_c04() if modo == "variantes" else lista_frames(ids)
    if modo == "variantes": modo = "escenas"
    if modo == "lista": print(len(fr), [nombre(f) for f in fr])
    elif modo == "poses": correr_poses(fr)
    elif modo == "escenas": print(len(guardar_jsons(fr)), "escenas")
