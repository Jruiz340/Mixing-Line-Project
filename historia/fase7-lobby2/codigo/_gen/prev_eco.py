import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from prev2 import *
Z = cargar("zona_camara_eco"); SAL = f"{RAIZ}/render/eco"
def escena(s, paginas=(), finalb=False, mentores=True, anillos=False):
    P = resolver2(Z["parts"], estado=s, abierta=True, items={"paginas": {n: 1 for n in paginas}}, flags=("finalb",) if finalb else (), mostrar=("anillo",) if anillos else ())
    if mentores:
        a = A(Z, "PuntoNPC_Concha_Eco"); P += mentor("concha", "asomar_de_la_concha", 1, a["pos"], a["mira"]) if False else []
    return P
def luz_int(finalb, e=5500):
    c = "#FFE2B0" if finalb else "#E8DCC8"
    return [dict(tipo="punto", pos=[x, 12.5, z], energia=e*(1.4 if finalb else 1.0), color=c, radio=0.8) for x in (-7, 7) for z in (-8, -22, -36)] + [dict(tipo="punto", pos=[0, 10, -46], energia=e, color=c, radio=0.8)]
CAMS = dict(
    heroe=dict(pos=[0, 6.0, -1.4], obj=[0, 5.0, -30], lente=17, res=[1800, 1050], samples=96),
    chico=dict(pos=[0, 6.0, -1.4], obj=[0, 5.0, -30], lente=17, res=[900, 560], samples=40),
    mural=dict(pos=[6, 8.2, -12], obj=[-14, 8.4, -12], lente=26, res=[1500, 1000], samples=80),
    mural5=dict(pos=[-6, 8.2, -28], obj=[14, 8.4, -28], lente=26, res=[1500, 1000], samples=80),
    campana=dict(pos=[0, 2.2, -28], obj=[0, 7.0, -50], lente=22, res=[1500, 1000], samples=96),
    atriles=dict(pos=[0, 4.8, -1.5], obj=[0, 3.0, -30], lente=30, res=[1500, 1000], samples=64),
    plano=dict(pos=[0, 110, -25.9], obj=[0, 0, -26], orto=60, res=[760, 1400], samples=48))
if __name__ == "__main__":
    modo = sys.argv[1]; est = [int(x) for x in sys.argv[2].split(",")] if len(sys.argv) > 2 else [5]
    for s in est:
        fb = "finalb" in sys.argv[3:] or s == 6
        pg = range(1, 11) if fb else range(1, 5)
        P = escena(s, paginas=pg, finalb=fb, anillos=(modo == "campana"))
        if modo == "plano": P = [p for p in P if p["name"] not in ("Techo",) and not p["name"].startswith("Cuna_Techo") and not p["name"].startswith("Estrella")]
        cam = dict(CAMS[modo], nombre=f"eco_{modo}{'_fb' if fb else ''}_e{s}")
        render_cams(f"eco_{modo}{'_fb' if fb else ''}_{s}", P, [cam], 5 if fb else s, lz=luz_int(fb), salida=SAL, fondo="#1A1612")
