# Composición de escenas para render: zonas JSON + estados + golems/Concha congelados -> Blender (render_base.py).
import json, math, os, subprocess, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from base import R, euler, RAIZ
BLENDER = "/workspace/tools/blender-4.2.3-linux-x64/blender"
QA = "/workspace/mixing-line-v5/animaciones-mentores/modelo_qa"
def cargar(nombre): return json.load(open(f"{RAIZ}/modelo/{nombre}.json"))
def colocar(parts, pos=(0, 0, 0), yaw=0.0, pre="", esc=1.0):
    """lleva Parts (marco local) al mundo: giro yaw (grados, eje Y) y desplazamiento."""
    Rr = R(0, yaw, 0); out = []
    for p in parts:
        q = dict(p); c = Rr @ (np.array(p["center"])*esc) + np.array(pos)
        q["center"] = [round(float(v), 3) for v in c]; q["rot"] = [round(float(v), 2) for v in euler(Rr @ R(*p["rot"]))]
        q["size"] = [round(float(v)*esc, 3) for v in p["size"]]; q["name"] = pre + p["name"]; q.setdefault("shape", "Block"); out.append(q)
    return out
def punto(a, pos=(0, 0, 0), yaw=0.0):
    return (R(0, yaw, 0) @ np.array(a) + np.array(pos)).tolist()
def resolver(parts, estado=None, teclas=None, actos=None, mostrar=(), ocultar_roles=()):
    """aplica la lógica de estados (la misma que ConstruirLobby1): estado global, estado por tecla (n) y por acto (act)."""
    out = []
    for p in parts:
        if p.get("oculto") and p.get("rol") not in mostrar: continue
        if p.get("rol") in ocultar_roles: continue
        e = estado if isinstance(estado, int) else None
        if "n" in p and teclas is not None: e = teclas.get(p["n"], 0)
        if "act" in p and actos is not None: e = 1 if actos.get(p["act"]) else 0
        if e is not None:
            if "desde" in p and e < p["desde"]: continue
            if "hasta" in p and e > p["hasta"]: continue
        q = dict(p)
        if e is not None and "est" in p:
            es = p["est"][min(e, len(p["est"]) - 1)]
            q["color"] = es.get("c", q["color"]); q["material"] = es.get("m", q["material"])
            if "t" in es: q["transparency"] = es["t"]
        out.append(q)
    return out
def golem_parts(clave, pos, mira, k=0, pre=None):
    d = json.load(open(f"{QA}/golem_{clave}__despertar_historia__{k}.json"))
    dx, dz = mira[0] - pos[0], mira[2] - pos[2]; yaw = math.degrees(math.atan2(-dx, -dz))
    return colocar(d["parts"], pos, yaw, pre or f"G_{clave}_")
def luces_zona(parts, fuerza=1.0, max_luces=40):
    L = []
    for p in parts:
        if p.get("luz") and len(L) < max_luces:
            lz = p["luz"]; L.append(dict(tipo="punto", pos=p["center"], energia=lz.get("brillo", 1)*260*fuerza*(lz.get("rango", 12)/12), color=lz.get("color", "#FFC98A"), radio=0.4))
    return L
def render(nombre, E, salida):
    os.makedirs(f"{RAIZ}/_tmp", exist_ok=True); E = dict(E, salida=salida)
    js = f"{RAIZ}/_tmp/escena_{nombre}.json"; json.dump(E, open(js, "w"))
    r = subprocess.run([BLENDER, "-b", "-P", f"{RAIZ}/_gen/render_base.py", "--", js], capture_output=True, text=True)
    o = "\n".join(l for l in r.stdout.splitlines() if "RENDER" in l or "Error" in l or "Traceback" in l)[-1500:]
    print(o if "RENDER" in o else "FALLO RENDER " + nombre + "\n" + (r.stdout + r.stderr)[-900:])
# cielo: 0 = horizonte, 1 = cenit (el mundo de Blender da z = 0 en el horizonte y bajo él)
CIELO_DIA = [(0.0, "#F1DDBB"), (0.30, "#CFDDE3"), (1.0, "#7FA6C9")]
CIELO_GRIS = [(0.0, "#CFC6B8"), (0.35, "#B3ADA4"), (1.0, "#8E8A85")]       # silencio: cielo de fieltro desaturado

def resolver2(parts, estado=0, abierta=True, items=None, flags=(), mostrar=(), ocultar_roles=()):
    """lógica de estados del Lobby 2 (la misma que Lobby2Logica.aspecto): zona abierta, estado global (actos completos), items por lista/n, flags."""
    items = items or {}; out = []
    for p in parts:
        if p.get("oculto") and p.get("rol") not in mostrar: continue
        if p.get("rol") in ocultar_roles: continue
        if not abierta and not p.get("siempre"): continue
        if p.get("flag") and p["flag"] not in flags: continue
        if p.get("sinflag") and p["sinflag"] in flags: continue
        e = items.get(p["lista"], {}).get(p["n"], 0) if p.get("lista") else estado
        if "desde" in p and e < p["desde"]: continue
        if "hasta" in p and e > p["hasta"]: continue
        q = dict(p)
        if "est" in p:
            es = p["est"][min(e, len(p["est"]) - 1)]
            q["color"] = es.get("c", q["color"]); q["material"] = es.get("m", q["material"])
            if "t" in es: q["transparency"] = es["t"]
        if q.get("luz") and "desde" in q["luz"] and e < q["luz"]["desde"]: q["luz"] = None
        out.append(q)
    return out
