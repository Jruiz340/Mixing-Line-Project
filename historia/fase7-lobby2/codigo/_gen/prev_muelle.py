import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from prev2 import *
Z = cargar("zona_muelle"); SAL = f"{RAIZ}/render/muelle"
AGUAC = {0: '#7B746C', 1: '#7E6C5C', 2: '#6FA9B5', 3: '#D49A78', 4: '#27355E', 5: '#6FBFAE'}
def sue(s):
    q = suelo(s, -2.3); q[0]['color'] = AGUAC[s]; q[0]['material'] = 'Fabric'; return q
def escena(s, boyas=(), anillos=False, d=0.0, mentores=True):
    P = resolver2(Z["parts"], estado=s, abierta=True, items={"boyas": {n: 1 for n in boyas}}, mostrar=("anillo",) if anillos else ())
    for p in P:
        if p.get("mueve") == "barca": p["center"] = [p["center"][0], p["center"][1], p["center"][2] - d]
    if mentores:
        a = A(Z, "PuntoNPC_Diapason"); P += mentor("diapason", "golpear_la_bota", 1, a["pos"], a["mira"])
        a = A(Z, "PuntoNPC_Diapason_Proa"); P += mentor("diapason", "pie_en_la_proa", 1, [a["pos"][0], a["pos"][1], a["pos"][2] - d], a["mira"]) if False else []
    return P
CAMS = dict(
    heroe=dict(pos=[-36, 13, 2], obj=[-3, 3.5, -28], lente=23, res=[1800, 1050], samples=96),
    debug=dict(pos=[-36, 13, 2], obj=[-3, 3.5, -28], lente=23, res=[1100, 650], samples=24),
    diapason=dict(pos=[14, 6.0, -29], obj=[1.4, 6.0, -42], lente=26, res=[1500, 1000], samples=96),
    lateral=dict(pos=[-46, 8, -22], obj=[-6, 3, -22], lente=26, res=[1800, 1050], samples=96),
    estado=dict(pos=[-36, 13, 2], obj=[-3, 3.5, -28], lente=23, res=[900, 560], samples=48),
    zarpa=dict(pos=[-62, 14, 8], obj=[-4, 2, -58], lente=22, res=[1800, 1050], samples=96),
    plano=dict(pos=[0, 260, -47.9], obj=[0, 0, -48], orto=170, res=[1400, 1400], samples=48))
if __name__ == "__main__":
    modo = sys.argv[1]; est = [int(x) for x in sys.argv[2].split(",")] if len(sys.argv) > 2 else [3]
    for s in est:
        dd = float(sys.argv[3]) if len(sys.argv) > 3 else 0.0
        P = escena(s, boyas=range(1, 4) if s == 3 else (range(1, 6) if s >= 4 else ()), anillos=(modo == "diapason"), d=dd) + sue(s)
        cam = dict(CAMS[modo], nombre=f"muelle_{modo}_e{s}")
        render_cams(f"muelle_{modo}_{s}", P, [cam], s, salida=SAL)
