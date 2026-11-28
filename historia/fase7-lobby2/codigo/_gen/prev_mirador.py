import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from prev2 import *
Z = cargar("zona_mirador"); SAL = f"{RAIZ}/render/mirador"
VIENTOS = {4: (1, 2), 5: (1, 2, 3, 4, 5)}
def escena(s, mentores=True):
    P = resolver2(Z["parts"], estado=s, abierta=(s >= 2), items={"vientos": {n: 1 for n in VIENTOS.get(s, ())}})
    if mentores and s >= 4:
        a = A(Z, "PuntoNPC_Barlovento"); P += mentor("barlovento", "hoy_sopla_del_sur", 1, a["pos"], a["mira"])
    return P
CAMS = dict(
    heroe=dict(pos=[30, 11, 28], obj=[0, 3.2, -2], lente=22, res=[1800, 1050], samples=96),
    chico=dict(pos=[30, 11, 28], obj=[0, 3.2, -2], lente=22, res=[900, 560], samples=40),
    torre=dict(pos=[44, 6, 52], obj=[0, -2, 0], lente=22, res=[1000, 1500], samples=64),
    pov=dict(pos=[3.4, 4.3, 2.8], obj=[3.4, 30, -60], lente=20, res=[1500, 1000], samples=64),
    rincon=dict(pos=[-5, 6.0, 7.5], obj=[3.5, 3.4, -4], lente=30, res=[1500, 1000], samples=80),
    plano=dict(pos=[0, 110, 0.1], obj=[0, 0, 0], orto=34, res=[1400, 1400], samples=48))
if __name__ == "__main__":
    modo = sys.argv[1]; est = [int(x) for x in sys.argv[2].split(",")] if len(sys.argv) > 2 else [5]
    for s in est:
        P = escena(s)
        cam = dict(CAMS[modo], nombre=f"mirador_{modo}_e{s}")
        render_cams(f"mirador_{modo}_{s}", P, [cam], s, salida=SAL)
