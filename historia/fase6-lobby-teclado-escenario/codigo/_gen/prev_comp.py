import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fotos import *
from teclado import TECLAS, ANCLA_GOLEM, RF
import prev_escenario as PE
ZT, ZE, ZC = cargar("zona_teclado"), cargar("zona_escenario"), cargar("zona_calderon")
SAL = f"{RAIZ}/render/composicion"
CAL = dict(pos=(0, 42, -85), yaw=0)
def compon(lit, estado, k_cal, vivos=0, oro=()):
    teclas = {n: (2 if n in oro else (1 if n <= lit else 0)) for n in range(1, 26)}
    actos = {a: all(teclas[t[0]] >= 1 for t in TECLAS if t[6] == a) for a in range(1, 6)}
    P = resolver(ZT["parts"], teclas=teclas, actos=actos)
    out = colocar(P, (0, 0, RF), 180, "T_")
    for (n, nv, c, g, m, t, a) in TECLAS:
        x, y, zz = ANCLA_GOLEM[c]
        pos = (-x, y, RF - zz)
        out += golem_parts(c, pos, (0, y, 0), 4 if n <= vivos else 0)
    out += resolver(ZE["parts"], estado=estado)
    out += [p for p in PE.escena(estado) if p["name"].startswith(("Concha_", "G_"))]   # Concha y coro del estado 5
    if k_cal > 0:
        out += colocar(resolver(ZC["parts"], estado=0), CAL["pos"], CAL["yaw"], "C_", k_cal)
    return out
def suelo(s): return [dict(name="env_suelo", shape="Block", size=[3000, 0.2, 3000], center=[0, -0.12, 0], rot=[0, 0, 0], color=PE.SUELOC[s], material="Slate")]
CAMS = dict(
    heroe=dict(pos=[54, 32, 128], obj=[-6, 22, -6], lente=17, res=[1800, 1000], samples=96),
    plano=dict(pos=[0, 330, 12], obj=[0, 0, 12], orto=190, res=[1600, 1200], samples=48))
CASOS = {"inicio": (7, 1, 0.8, 7, ()), "final": (25, 5, 0.0, 25, tuple(range(1, 26)))}
if __name__ == "__main__":
    modo, caso = sys.argv[1], sys.argv[2]
    lit, est, k, vivos, oro = CASOS[caso]
    P = compon(lit, est, k, vivos, oro) + suelo(est)
    cam = dict(CAMS[modo], nombre=f"comp_{modo}_{caso}")
    Eo = dict(parts=P, luces=[dict(tipo="area", pos=[-120, 200, 220], obj=[0, 10, 10], energia=2.2e6, color=PE.LUZ[est][0], tam=120),
                              dict(tipo="area", pos=[160, 80, 120], obj=[0, 10, 0], energia=6e5, color=PE.LUZ[est][0], tam=100),
                              dict(tipo="area", pos=[0, 160, -200], obj=[0, 20, -20], energia=6e5, color=PE.LUZ[est][0], tam=120)] + luces_zona(P),
              camaras=[cam], cielo=PE.CIELOS[est], fondo="#8A8478", fondo_fuerza=1.0, neon=4.0, exposicion=0.0, samples=64)
    render(f"comp_{modo}_{caso}", Eo, SAL)
