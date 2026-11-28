import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fotos import *
Z = cargar("zona_escenario")
SAL = f"{RAIZ}/render/escenario"
CIELOS = {0: CIELO_GRIS,
          1: [(0.0, "#F9C9A2"), (0.30, "#F2B2A4"), (1.0, "#8EA6D8")],
          2: [(0.0, "#F4E6C6"), (0.30, "#BFDDF0"), (1.0, "#5E9BD0")],
          3: [(0.0, "#FFB070"), (0.30, "#E8826E"), (1.0, "#6B4E8E")],
          4: [(0.0, "#454A86"), (0.30, "#2A2F5E"), (1.0, "#0E1230")],
          5: [(0.0, "#C6EBDB"), (0.30, "#82CCC2"), (1.0, "#2E5A86")]}
LUZ = {0: ("#E8E0D4", 0.7), 1: ("#FFD2B0", 1.0), 2: ("#FFF0D6", 1.0), 3: ("#FFB98A", 1.0), 4: ("#9FB0FF", 0.9), 5: ("#D8FFF0", 1.0)}
SUELOC = {0: "#7B746C", 1: "#7E6C5C", 2: "#8A8070", 3: "#7D6050", 4: "#3F4258", 5: "#7E8274"}
def suelo(s): return [dict(name="env_suelo", shape="Block", size=[500, 0.2, 500], center=[0, -0.12, 0], rot=[0, 0, 0], color=SUELOC[s], material="Slate")]
def luces(s, fz=1.0):
    c, k = LUZ[s]
    return [dict(tipo="area", pos=[-50, 80, 110], obj=[0, 8, 0], energia=3.2e5*k*fz, color=c, tam=60),
            dict(tipo="area", pos=[80, 40, 70], obj=[0, 8, -6], energia=9e4*k*fz, color=c, tam=50),
            dict(tipo="area", pos=[0, 60, -80], obj=[0, 10, -14], energia=1.0e5*k*fz, color=c, tam=60)]
def escena(s, golems=None, concha=True, extra=()):
    P = resolver(Z["parts"], estado=s)
    if concha:
        f = "cerrar_la_concha" if s == 0 else ("asomar_de_la_concha" if s == 1 else "idle")
        d = json.load(open(f"{QA}/mentor_concha-{f}.json")); P += colocar(d["parts"], (0, 2.6 + 0.3, -3.6), 180, "Concha_")
    if s == 5 and golems is not False:
        A = {a["name"]: a for a in Z["anclas"]}
        for n, a in A.items():
            if n.startswith("Golem_Fila_"):
                clave = n[len("Golem_Fila_"):]
                P += golem_parts(clave, a["pos"], a["mira"], 4)
    return P + suelo(s) + list(extra)
CAMS = dict(
    heroe=dict(pos=[0, 14, 56], obj=[0, 9.5, -10], lente=27, res=[1800, 1100], samples=96),
    debug=dict(pos=[0, 15, 62], obj=[0, 9, -10], lente=26, res=[1100, 700], samples=24),
    lateral=dict(pos=[44, 17, 30], obj=[0, 6, -8], lente=30, res=[1800, 1100], samples=96),
    plano=dict(pos=[0, 160, 8], obj=[0, 0, 8], orto=100, res=[1400, 1400], samples=48),
    concha=dict(pos=[3.5, 9.5, 11.5], obj=[0, 6.3, -3.6], lente=34, res=[1500, 1000], samples=96))
if __name__ == "__main__":
    modo = sys.argv[1]; estados = [int(x) for x in sys.argv[2].split(",")] if len(sys.argv) > 2 else [0]
    for s in estados:
        P = escena(s)
        cam = dict(CAMS[modo], nombre=f"escenario_{modo}_e{s}")
        E = dict(parts=P, luces=luces(s) + luces_zona(P), camaras=[cam], cielo=CIELOS[s], fondo="#8A8478", fondo_fuerza=1.0, neon=4.0, exposicion=0.0, samples=64)
        render(f"esc_{modo}_{s}", E, SAL)
