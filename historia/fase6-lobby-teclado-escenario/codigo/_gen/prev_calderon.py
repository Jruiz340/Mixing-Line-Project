import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fotos import *
Z = cargar("zona_calderon")
SAL = f"{RAIZ}/render/calderon"
ESC = {0: 1.0, 1: 0.8, 2: 0.6, 3: 0.4, 4: 0.25, 5: 0.0}
def suelo(): return [dict(name="env_suelo", shape="Block", size=[3000, 0.2, 3000], center=[0, -70, 0], rot=[0, 0, 0], color="#BDB3A2", material="Slate")]
def luces(fz=0.6):
    return [dict(tipo="area", pos=[-120, 160, 220], obj=[0, 26, 0], energia=2.2e6*fz, color="#FFF0DC", tam=120),
            dict(tipo="area", pos=[160, 60, 140], obj=[0, 26, 0], energia=6e5*fz, color="#FFE0C0", tam=100),
            dict(tipo="area", pos=[0, 120, -160], obj=[0, 26, 0], energia=6e5*fz, color="#FFE8C8", tam=120)]
def escena(k, silueta=False, gotas=False):
    mostrar = tuple(r for r, on in (("silueta", silueta), ("gota", gotas)) if on)
    P = resolver(Z["parts"], estado=0, mostrar=mostrar)
    return (colocar(P, (0, 0, 0), 0, "", k) if k > 0 else []) + suelo()
CAMS = dict(
    heroe=dict(pos=[-30, 8, 172], obj=[0, 30, 0], lente=30, res=[1800, 1000], samples=96),
    pequeno=dict(pos=[-30, 8, 205], obj=[0, 30, 0], lente=30, res=[1000, 620], samples=48),
    eventos=dict(pos=[-20, 12, 150], obj=[0, 22, 0], lente=32, res=[1800, 1000], samples=96),
    plano=dict(pos=[0, 300, 0.1], obj=[0, 0, 0], orto=160, res=[1600, 500], samples=24))
if __name__ == "__main__":
    modo = sys.argv[1]; ks = [float(x) for x in sys.argv[2].split(",")] if len(sys.argv) > 2 else [1.0]
    for k in ks:
        P = escena(k, silueta=(modo == "eventos"), gotas=(modo == "eventos"))
        cam = dict(CAMS[modo], nombre=f"calderon_{modo}_{k}")
        E = dict(parts=P, luces=luces(), camaras=[cam], cielo=CIELO_DIA, fondo="#8A8478", fondo_fuerza=1.0, neon=4.0, exposicion=0.0, samples=64)
        render(f"cal_{modo}_{k}", E, SAL)
