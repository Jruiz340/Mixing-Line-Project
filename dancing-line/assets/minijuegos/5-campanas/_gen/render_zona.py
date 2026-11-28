import sys, json, math; sys.path.insert(0, "/workspace/mixing-line-v5/minijuegos-ritmo/5-campanas/_gen")
import numpy as np
from escenas import *
from comun import R, euler
Z = zona()
Z["parts"] = [p for p in Z["parts"] if not p.get("sensor")]
AN = {a["name"]: a for a in Z["anclas"]}
CAMP = Z["campanas"]

def yaw_hacia(pos, mira):
    dx, dz = mira[0] - pos[0], mira[2] - pos[2]
    return math.degrees(math.atan2(-dx, -dz))
COLS = ["#B04A3C", "#4F7CA6", "#6E9447", "#8A5A9C", "#C98A3A", "#3E8A86"]
def avatar(i, pos, yaw=180.0, brazos=False, pre="av"):
    cam = COLS[i % 6]; pan = "#2E2A28"; piel = ("#C68E6A", "#8A5A3E", "#E0B08A", "#A86E4E")[i % 4]
    x, y, z = pos; Rm = R(0, yaw, 0)
    def p(nm, size, off, col):
        c = np.array([x, y, z]) + Rm @ np.array(off, float)
        return dict(name=f"{pre}{i}_{nm}", shape="Block", size=size, center=c.round(3).tolist(), rot=list(euler(Rm)), color=col, material="SmoothPlastic")
    ab = 0.9 if brazos else 0
    return [p("pL", [0.48, 1.0, 0.48], [-0.25, 0.5, 0], pan), p("pR", [0.48, 1.0, 0.48], [0.25, 0.5, 0], pan),
            p("torso", [1.0, 1.0, 0.5], [0, 1.5, 0], cam), p("bL", [0.48, 1.0, 0.48], [-0.75, 1.5 + ab, 0], cam),
            p("bR", [0.48, 1.0, 0.48], [0.75, 1.5 + ab, 0], cam), p("cabeza", [0.62, 0.62, 0.62], [0, 2.32, 0], piel)]
def automata(i, pos, yaw=180.0, brazo=0.0, pre="aut"):
    """El autómata de latón (relleno de las campanas libres): cuerpo de barril, cabeza de bombilla con llave de cuerda."""
    x, y, z = pos; Rm = R(0, yaw, 0)
    def p(nm, size, off, col, shape="Block", mat="Metal", rot=(0, 0, 0)):
        c = np.array([x, y, z]) + Rm @ np.array(off, float)
        return dict(name=f"{pre}{i}_{nm}", shape=shape, size=size, center=c.round(3).tolist(), rot=list(euler(Rm @ R(*rot))), color=col, material=mat)
    L, L2, O = "#B48F55", "#CDAE72", "#3A3532"
    return [p("pL", [0.42, 0.95, 0.42], [-0.26, 0.48, 0], O), p("pR", [0.42, 0.95, 0.42], [0.26, 0.48, 0], O),
            p("torso", [1.0, 1.05, 1.0], [0, 1.5, 0], L, "Cylinder", rot=(0, 0, 90)), p("faja", [0.12, 1.06, 1.06], [0, 1.3, 0], L2, "Cylinder", rot=(0, 0, 90)),
            p("bL", [0.36, 0.95, 0.36], [-0.72, 1.55, 0], L2, rot=(0, 0, -10)), p("bR", [0.36, 0.95, 0.36], [0.72, 1.55 + brazo, 0], L2, rot=(0, 0, 10 + brazo*40)),
            p("cuello", [0.2, 0.3, 0.3], [0, 2.1, 0], O, "Cylinder", rot=(0, 0, 90)),
            p("cabeza", [0.72, 0.72, 0.72], [0, 2.55, 0], "#E8D9B0", "Ball", "Glass"), p("ojoL", [0.12, 0.12, 0.06], [-0.15, 2.6, -0.35], O),
            p("ojoR", [0.12, 0.12, 0.06], [0.15, 2.6, -0.35], O), p("llave", [0.08, 0.36, 0.5], [0, 1.6, 0.6], L2)]
def jugadores(humanos=(1, 4), brazos=()):
    out = []
    for i in range(1, 7):
        a = AN[f"PuntoCampana_{i}"]; y = yaw_hacia(a["pos"], a["mira"])
        out += avatar(i, a["pos"], y, i in brazos) if i in humanos else automata(i, a["pos"], y, 0.6 if i in brazos else 0.0)
    return out
def entorno():
    return [dict(name="env_suelo", shape="Block", size=[220, 0.2, 220], center=[0, -0.1, 0], rot=[0, 0, 0], color="#3B332C", material="Slate"),
            dict(name="env_pared", shape="Block", size=[220, 80, 2], center=[0, 40, -40], rot=[0, 0, 0], color="#2E2620", material="Slate")]
def con_rieles(parts, fase=0):
    """Enciende en cada raíl las luces que tocan (fase para variar entre planos)."""
    out = []
    for p in parts:
        n = p["name"]
        if n.startswith("Riel_Luz_"):
            _, _, i, j = n.split("_"); i, j = int(i), int(j)
            lit = (j + i + fase) % 3 == 0
            p = dict(p, color=CAMP[i - 1]["color"] if lit else "#5A4A3A", material="Neon" if lit else "Glass")
        out.append(p)
    return out
def luces_campanas(Z, k=1.0):
    L = luces_zona(Z, fuerza=1.5*k)
    L += [dict(tipo="area", pos=[-36, 46, 50], obj=[0, 0, -4], energia=70000*k, color="#FFE2C0", tam=45),
          dict(tipo="area", pos=[40, 30, 30], obj=[0, 2, -4], energia=24000*k, color="#FFD2A6", tam=35),
          dict(tipo="area", pos=[0, 24, 18], obj=[0, 4, -6], energia=26000*k, color="#FFE0B8", tam=30),
          dict(tipo="foco", pos=[0, 30, 6], obj=[0, 14, -11.5], energia=22000*k, color="#FFE0B8", angulo=24, blend=0.5, radio=0.6),
          dict(tipo="punto", pos=[12.4, 3.0, -3.6], energia=1600*k, color="#FF8A3A", radio=0.6)]
    for p in Z["parts"]:
        if p["name"].startswith("Riel_Luz_") and p["material"] == "Neon":
            L.append(dict(tipo="punto", pos=p["center"], energia=60*k, color=p["color"], radio=0.2))
    return L
if __name__ == "__main__":
    modo = sys.argv[1] if len(sys.argv) > 1 else "todo"
    parts = con_rieles(list(Z["parts"])) + jugadores() + entorno(); Zl = dict(Z, parts=parts); L = luces_campanas(Zl)
    cams = []
    if modo in ("todo", "heroe"): cams.append(dict(nombre="zona_heroe", pos=[30, 24, 38], obj=[-1, 6.0, -4], lente=27, res=[1800, 1100], samples=96))
    if modo in ("todo", "plano"): cams.append(dict(nombre="zona_plano", pos=[0, 160, 0.01], obj=[0, 0, 0], orto=40, res=[1400, 1400], samples=48))
    if modo in ("todo", "detalle"): cams.append(dict(nombre="zona_detalle", pos=[-7, 7.5, 9.0], obj=[2, 5.0, -8], lente=26, res=[1800, 1100], samples=96))
    if modo in ("todo", "frente"): cams.append(dict(nombre="zona_frente", pos=[0, 7, 34], obj=[0, 8, 0], lente=26, res=[1800, 1100], samples=96))
    if modo in ("todo", "juego"): cams.append(dict(nombre="zona_juego", pos=[0, 16, 22], obj=[0, 4.6, -5], lente=24, res=[1920, 1080], samples=64))
    if modo == "debug":
        cams.append(dict(nombre="zona_debug", pos=[30, 24, 38], obj=[-1, 6, -4], lente=27, res=[900, 550], samples=16))
        cams.append(dict(nombre="zona_debug2", pos=[0, 16, 22], obj=[0, 4.6, -5], lente=24, res=[960, 540], samples=16))
        cams.append(dict(nombre="zona_debug3", pos=[0, 160, 0.01], obj=[0, 0, 0], orto=40, res=[700, 700], samples=12))
    E = dict(parts=parts, luces=L, camaras=cams, salida=f"{BASE}/{'_tmp/debug' if modo == 'debug' else 'zona/render'}", fondo="#1C140F", fondo_fuerza=0.35,
             neon=4.0, exposicion=0.0, samples=64)
    render("zona_" + modo, E)
