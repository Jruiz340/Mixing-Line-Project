import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from prev2 import *
Z = cargar("zona_foso"); SAL = f"{RAIZ}/render/foso"
def escena(s, faroles=(), plano=False, d=0.0, mentores=True):
    P = resolver2(Z["parts"], estado=s, abierta=(s >= 3), items={"faroles": {n: 1 for n in faroles}}, flags=("plano",) if plano else ())
    for p in P:
        if p.get("mueve") == "puerta": p["center"] = [p["center"][0], p["center"][1] + d, p["center"][2]]
    if mentores and s >= 3:
        a = A(Z, "PuntoNPC_Cantera"); P += mentor("cantera", "invitar_a_bajar", 1, a["pos"], a["mira"])
    return P
def luz_int(s, e=3500):
    c = {3: "#FFD9B0", 4: "#FFE6BC", 5: "#FFF0CC"}.get(s, "#FFD9B0")
    return [dict(tipo="punto", pos=[x, 9.2, z], energia=e, color=c, radio=0.6) for x in (-6, 6) for z in (-26, -9, 8)] + [dict(tipo="punto", pos=[0, 7, 18], energia=e, color=c, radio=0.6)]
CAMS = dict(
    heroe=dict(pos=[0, 6.5, 26], obj=[0, 3.5, -20], lente=20, res=[1800, 1050], samples=96),
    chico=dict(pos=[0, 6.5, 26], obj=[0, 3.5, -20], lente=20, res=[900, 560], samples=40),
    puerta=dict(pos=[0, 3.4, -14], obj=[0, 4.0, -32], lente=22, res=[1500, 1000], samples=80),
    techo=dict(pos=[0, 2.0, 20.5], obj=[0, 10.5, -14], lente=18, res=[1500, 1000], samples=64),
    escalera=dict(pos=[0, 15.4, 44], obj=[0, 3, 18], lente=22, res=[1000, 1500], samples=64),
    nicho=dict(pos=[0, 3.5, 7], obj=[-11, 3.0, 4], lente=28, res=[1500, 1000], samples=64),
    plano=dict(pos=[0, 90, 2.4], obj=[0, 0, 2.3], orto=100, res=[760, 1500], samples=48))
if __name__ == "__main__":
    modo = sys.argv[1]; est = [int(x) for x in sys.argv[2].split(",")] if len(sys.argv) > 2 else [4]
    for s in est:
        fa = range(1, 16) if s == 5 else (range(1, 9) if s == 4 else range(1, 4))
        plano = s == 5 or "plano" in sys.argv[3:]
        P = escena(s, faroles=fa, plano=plano, d=(8.8 if "abierta" in sys.argv[3:] else 0), mentores=modo in ("chico", "heroe", "escalera"))
        if "abierta" in sys.argv[3:]: P = [p for p in P if p.get("rol") != "tapon"]
        if modo == "plano": P = [p for p in P if not p["name"].startswith(("Techo_", "Pozo_Techo", "Pliegue", "Boveda_", "Estrella"))]
        lz = luz_int(s) + ([dict(tipo="punto", pos=[0, 14, 40], energia=3500, color="#FFE6BC", radio=0.6), dict(tipo="punto", pos=[0, 9, 30], energia=3500, color="#FFE6BC", radio=0.6), dict(tipo="punto", pos=[0, 5, 24], energia=3000, color="#FFE6BC", radio=0.6)] if modo == "escalera" else [])
        cam = dict(CAMS[modo], nombre=f"foso_{modo}{'_abierta' if 'abierta' in sys.argv[3:] else ''}_e{s}")
        render_cams(f"foso_{modo}_{s}", P, [cam], s, lz=lz, salida=SAL, fondo="#1A1612")
