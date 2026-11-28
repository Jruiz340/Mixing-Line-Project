# Renders (Blender) de las zonas del Lobby 2: python3 prev2.py <zona> <modo> [estados,coma]
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fotos import *
AQ = "/workspace/mixing-line-v5/animaciones-mentores/modelo_qa"
CIELOS = {0: CIELO_GRIS,
          1: [(0.0, "#F9C9A2"), (0.30, "#F2B2A4"), (1.0, "#8EA6D8")],
          2: [(0.0, "#F4E6C6"), (0.30, "#BFDDF0"), (1.0, "#5E9BD0")],
          3: [(0.0, "#FFB070"), (0.30, "#E8826E"), (1.0, "#6B4E8E")],
          4: [(0.0, "#454A86"), (0.30, "#2A2F5E"), (1.0, "#0E1230")],
          5: [(0.0, "#C6EBDB"), (0.30, "#82CCC2"), (1.0, "#2E5A86")]}
LUZ = {0: ("#E8E0D4", 0.7), 1: ("#FFD2B0", 1.0), 2: ("#FFF0D6", 1.0), 3: ("#FFB98A", 1.0), 4: ("#9FB0FF", 0.9), 5: ("#D8FFF0", 1.0)}
SUELOC = {0: "#7B746C", 1: "#7E6C5C", 2: "#8A8070", 3: "#7D6050", 4: "#3F4258", 5: "#7E8274"}
def suelo(s, y=-0.12, tam=1200): return [dict(name="env_suelo", shape="Block", size=[tam, 0.2, tam], center=[0, y, 0], rot=[0, 0, 0], color=SUELOC[s], material="Slate")]
def luces(s, pos=None, fz=1.0, e=3.2e5):
    c, k = LUZ[s]
    return [dict(tipo="area", pos=[-50, 80, 110], obj=[0, 8, 0], energia=e*k*fz, color=c, tam=60),
            dict(tipo="area", pos=[80, 40, 70], obj=[0, 8, -6], energia=e*0.28*k*fz, color=c, tam=50),
            dict(tipo="area", pos=[0, 60, -80], obj=[0, 10, -14], energia=e*0.3*k*fz, color=c, tam=60)]
def figura(ruta, pos, mira, pre):
    """mentor/golem congelado (modelo_qa) mirando a 'mira'."""
    d = json.load(open(ruta)); dx, dz = mira[0] - pos[0], mira[2] - pos[2]
    return colocar(d["parts"], pos, math.degrees(math.atan2(-dx, -dz)), pre)
def mentor(clave, pose, k, pos, mira): return figura(f"{AQ}/mentor_{clave}__{pose}__{k}.json", pos, mira, f"M_{clave}_")
def render_cams(nombre, P, cams, s, lz=None, salida=None, fondo="#8A8478", extra_luces=(), exposicion=0.0):
    E = dict(parts=P, luces=(lz if lz is not None else luces(s)) + list(extra_luces) + luces_zona(P, max_luces=60), camaras=cams, cielo=CIELOS[s], fondo=fondo, fondo_fuerza=1.0, neon=4.0, exposicion=exposicion, samples=64)
    render(nombre, E, salida)
def A(Z, n): return next(a for a in Z["anclas"] if a["name"] == n)
