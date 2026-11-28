# Referencia en Python del solver de cámara (idéntico a roblox/EscenaRunner.lua). Compila escenas (segundos -> golpes), comprueba reglas 12.4 y las ataduras al índice de clips.
import math, json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mundo as M
import escenas_datos as D
IDX = json.load(open(f"{D.RAIZ}/modelo/indice_C00_C09.json"))
_Z = None
def resolver(nombre):
    """ancla -> dict(pos, mira|None, fov|None). 'zona:Nombre' fuerza la zona; sin prefijo: Esc_* y luego el orden de zonas."""
    global _Z
    if _Z is None: _Z = M.anclas_zonas()
    if nombre in D.PUNTOS: return D.PUNTOS[nombre]
    if ":" in nombre:
        z, n = nombre.split(":"); return _Z[z][n]
    for z in M.ORDEN:
        if nombre in _Z[z]: return _Z[z][nombre]
    raise KeyError(nombre)
def ease(u, lineal=False):
    u = min(1.0, max(0.0, u)); return u if lineal else u*u*(3 - 2*u)
def lerp(a, b, t): return tuple(x + (y - x)*t for x, y in zip(a, b))
def giroY(v, deg): return M.giroY(v, deg)
def dir0(S):
    if S.get("mira"):
        dx, dz = S["mira"][0] - S["pos"][0], S["mira"][2] - S["pos"][2]; n = math.hypot(dx, dz)
        if n > 1e-6: return (dx/n, 0.0, dz/n)
    return (0.0, 0.0, 1.0)
def compilar(e, bpm=None):
    b = 60.0/(bpm or e["bpm"]); out = dict(id=e["id"], bpm=bpm or e["bpm"], dur=e["dur"], golpes=math.ceil(e["dur"]/b - 1e-9), planos=[], titulo=e.get("titulo", ""))
    for i, p in enumerate(e["planos"]):
        d = dict(p); d["t"] = int(round(p["s"]/b)); d.pop("s"); out["planos"].append(d)
    for i, d in enumerate(out["planos"]):
        fin = out["planos"][i + 1]["t"] if i + 1 < len(out["planos"]) else out["golpes"]
        d["dur"] = fin - d["t"]
    return out
def norm(p, fov_anclas=None):
    """aplica los defaults del tipo de plano (igual que EscenaRunner.normalizar)"""
    base = D.PLANOS[p["plano"]]; q = dict(p)
    for k in ("dist", "alto", "dy"): q.setdefault(k, base[k])
    q.setdefault("az", 0.0); q.setdefault("roll", base.get("roll", 0.0))
    if "fov" not in q: q["fov"] = fov_anclas or base["fov"]
    return q
def solve(p, b_rel, lat=None, spb=0.5):
    """cámara en el golpe b_rel (0..dur) del plano p (compilado). spb = segundos por golpe. -> dict(pos, look, fov, roll)"""
    if "_n" not in p:
        fa = resolver(p["cam"]).get("fov") if "cam" in p else None
        p = dict(norm(p, fa), _n=1)
    u = 0.0 if p["dur"] <= 0 else min(1.0, max(0.0, b_rel/p["dur"])); e = ease(u, p.get("lineal"))
    mov = {k: p[k] for k in ("dolly", "orbita", "sigue", "pan", "entre") if k in p}
    az = p["az"]; alto = p["alto"]; dist = p["dist"]
    if "cam" in p:
        C = resolver(p["cam"]); pos0 = C["pos"]; S = resolver(p["sujeto"]) if p.get("sujeto") else None
        look0 = C.get("mira") or (S["pos"] if S else pos0); fov = p["fov"]
        if "entre" in p:
            C2 = resolver(p["entre"]); pos = lerp(pos0, C2["pos"], e); look = lerp(look0, C2.get("mira") or C2["pos"], e)
        else: pos, look = pos0, look0
        if "dolly" in p or "orbita" in p:
            v = tuple(a - c for a, c in zip(pos, look)); d0 = math.sqrt(sum(x*x for x in v))
            if "dolly" in p: k = (p["dolly"][0] + (p["dolly"][1] - p["dolly"][0])*e)/d0; v = tuple(x*k for x in v)
            if "orbita" in p: v = giroY(v, p["orbita"]["grados"]*e)
            pos = tuple(a + c for a, c in zip(look, v))
    else:
        S = resolver(p["sujeto"]); S0 = S["pos"]; Sp = S0
        if "sigue" in p: Sp = lerp(S0, resolver(p["sigue"]["a"])["pos"], e)
        a_ = az + (p["orbita"]["grados"]*e if "orbita" in p else 0.0)
        al = alto + (p["orbita"].get("sube", 0.0)*e if "orbita" in p else 0.0)
        ds = dist
        if "dolly" in p: ds = p["dolly"][0] + (p["dolly"][1] - p["dolly"][0])*e
        if p["plano"] == "RESPIRO": ds = dist - b_rel*1.0
        d = giroY(dir0(S), a_)
        pos = (Sp[0] + d[0]*ds, Sp[1] + al, Sp[2] + d[2]*ds); look = (Sp[0], Sp[1] + p["dy"], Sp[2])
        if "pan" in p:
            d0 = giroY(dir0(S), az); pos = (S0[0] + d0[0]*dist, S0[1] + alto, S0[2] + d0[2]*dist)
            A = resolver(p["pan"]["a"])["pos"]; k = p["pan"].get("k", 1.0)
            T1 = (A[0], A[1] + p["dy"], A[2]); T0 = (S0[0], S0[1] + p["dy"], S0[2]); look = lerp(T0, T1, e*k)
        fov = p["fov"]
    if "fovFin" in p: fov = fov + (p["fovFin"] - fov)*e
    roll = p["roll"] + ((p.get("rollFin", p["roll"]) - p["roll"])*e)
    sh = p.get("shake")
    if sh:
        tau = (b_rel - sh.get("t", 0.0))*spb
        if 0 <= tau < sh["dur"]:
            env = 1 - tau/sh["dur"]; ox, oy = sh["amp"]*env*math.sin(47*tau), sh["amp"]*env*math.sin(61*tau + 1.3)
            pos = (pos[0] + ox, pos[1] + oy, pos[2]); look = (look[0] + ox, look[1] + oy, look[2])
    return dict(pos=tuple(pos), look=tuple(look), fov=fov, roll=roll)
def revisar(c):
    """reglas 12.4 + ataduras al índice. -> lista de problemas"""
    pr = []; spb = 60.0/c["bpm"]; idx = IDX.get(c["id"].split(":")[0])
    if c["id"].startswith("C04:"):
        idx = json.loads(json.dumps(idx).replace("golem:<clave>", "golem:" + c["id"][4:]))
    for i, p in enumerate(c["planos"]):
        p = norm(p, resolver(p["cam"]).get("fov") if "cam" in p else None)
        if p["dur"] < 4: pr.append(f"{c['id']} plano {i+1} dura {p['dur']} golpes (<4)")
        if not (35 <= p["fov"] <= 65): pr.append(f"{c['id']} plano {i+1} fov {p['fov']}")
        if p["plano"] == "DOLLY" and p["dur"] < 8: pr.append(f"{c['id']} plano {i+1} DOLLY < 8 golpes")
        if abs(p["roll"]) > 3: pr.append(f"{c['id']} plano {i+1} roll {p['roll']}")
        a = p.get("ata")
        if idx and a:
            ts = [x["t"] for x in idx["pistas"] if (("ev" in a and x.get("tipo") == "evento" and x["ev"] == a["ev"] and x["valor"] == a["valor"]) or ("pj" in a and x.get("pj") == a["pj"] and x.get("clip") == a["clip"] and x.get("tipo") != "evento"))]
            if not ts: pr.append(f"{c['id']} plano {i+1}: atadura {a} no existe en el índice")
            else:
                err = min(abs(p["t"]*spb - t) for t in ts)/spb; c["planos"][i]["err"] = round(err, 3)
                if err > 1.0 + 1e-9: pr.append(f"{c['id']} plano {i+1}: corte a {p['t']*spb:.2f}s vs índice {ts} (err {err:.2f} golpes)")
    return pr
if __name__ == "__main__":
    tot = 0
    for e in D.ESC:
        c = compilar(e); pr = revisar(c); tot += len(c["planos"])
        print(c["id"], c["bpm"], "golpes", c["golpes"], "planos", len(c["planos"]), "cortes(golpe)", [p["t"] for p in c["planos"]], "errmax", max([p.get("err", 0) for p in c["planos"]]), pr)
        for p in c["planos"]:
            try: s = solve(p, 0)
            except Exception as ex: print("  ERROR", p["plano"], ex)
    print("planos", tot)

def c04(clave):
    """instancia la plantilla de despertar para un golem (igual que EscenaRunner.escenaC04)"""
    import copy
    d = D.DESPERTAR[clave]; e = copy.deepcopy(D.C04)
    def sub(v):
        if isinstance(v, str) and v.startswith("{") and v.endswith("}"): return d[v[1:-1]]
        if isinstance(v, str) and "{" in v:
            for k_, x in d.items(): v = v.replace("{" + k_ + "}", str(x))
            return v
        if isinstance(v, dict): return {k: sub(x) for k, x in v.items()}
        return v
    e["planos"] = [{k: sub(x) for k, x in p.items()} for p in e["planos"]]
    e["id"] = "C04:" + clave
    p2 = e["planos"][1]; h = d["altura"]
    if p2["plano"] == "CONTRA": p2.update(dist=14, alto=0.8, dy=0.0, dolly=(16, 8), fov=50, roll=3); p2["dy"] = math.floor(h*0.78*100 + 0.5)/100
    else: p2.update(dist=12, alto=math.floor((h + 6)*100 + 0.5)/100, dy=math.floor(h*0.7*100 + 0.5)/100, dolly=(16, 8), fov=50)
    e["planos"][2].update(alto=d["dyPM"], dy=d["dyPM"])
    return e
