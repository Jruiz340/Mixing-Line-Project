# Renders del Duelo de Líneas: héroes en la zona, 3 vistas, alineación y planos de juego (fondos de maquetas UI).
# python3 render_personajes.py [vistas|zona|podio|alineacion|todo|solo <camaras...>]
import sys, math
sys.path.insert(0, "/workspace/mixing-line-v5/minijuegos-ritmo/3-duelo/_gen")
from escenas import *
import clips_golem_duelo as CGD
import clips_personajes as CP
import clips_golem as CG
from render_zona import luces_duelo
OUT = f"{BASE}/personajes/render"
Z = zona(); A = {a["name"]: a for a in Z["anclas"]}

sp, G, C = CGD.construir()
SIN = CG.SIN_SUELO | {"criaturas", "criaturas_quietas"}
for c in C.values():
    if c.nombre not in SIN: CG.suelo(sp, c, "plantar" if c.nombre in (CG.PLANTAR | {"marcar_compas", "senalar_giro_izq", "senalar_giro_der", "esperar"}) else "no_hundir")
    c.ordenar()
GOL = (sp, C)
PJ = {}
for n in CP.NOMBRES:
    s2, C2 = CP.construir(n)
    for c in C2.values():
        if c.nombre not in {"sentado", "sentarse", "levantarse_sentado"}: CP.suelo(s2, c, "plantar" if c.nombre in CP.PLANTAR else "no_hundir")
        c.ordenar()
    PJ[n] = (s2, C2)

def yaw_hacia(pos, mira):
    dx, dz = mira[0] - pos[0], mira[2] - pos[2]
    return math.degrees(math.atan2(-dx, -dz))
def golem(clip, t, pos=None, yaw=None, crit=0.25):
    s, Cc = GOL; P = pose_clip(Cc, clip, t, extra=[("criaturas", crit)])
    a = A["PuntoGolem"]; pos = pos or a["pos"]; yaw = yaw_hacia(a["pos"], a["mira"]) if yaw is None else yaw
    return posar(s, P, pos, yaw, "gua_")
def pj(n, clip, t, ancla=None, pos=None, yaw=None):
    s, Cc = PJ[n]; P = pose_clip(Cc, clip, t)
    if ancla: a = A[ancla]; pos = a["pos"]; yaw = yaw_hacia(a["pos"], a["mira"]) if yaw is None else yaw
    return posar(s, P, pos, yaw or 0.0, n[:3] + "_")

COLS = ["#B04A3C", "#4F7CA6", "#6E9447", "#8A5A9C"]
def avatar(i, pos, yaw=180.0, brazos=False):
    cam = COLS[i % 4]; pan = "#2E2A28"; piel = ("#C68E6A", "#8A5A3E", "#E0B08A", "#A86E4E")[i % 4]
    x, y, z = pos; Rm = R(0, yaw, 0)
    def p(nm, size, off, col):
        c = np.array([x, y, z]) + Rm @ np.array(off, float)
        return dict(name=f"av{i}_{nm}", shape="Block", size=size, center=c.round(3).tolist(), rot=list(euler(Rm)), color=col, material="SmoothPlastic")
    ab = 0.9 if brazos else 0
    return [p("pL", [0.48, 1.0, 0.48], [-0.25, 0.5, 0], pan), p("pR", [0.48, 1.0, 0.48], [0.25, 0.5, 0], pan),
            p("torso", [1.0, 1.0, 0.5], [0, 1.5, 0], cam), p("bL", [0.48, 1.0, 0.48], [-0.75, 1.5 + ab, 0], cam),
            p("bR", [0.48, 1.0, 0.48], [0.75, 1.5 + ab, 0], cam), p("cabeza", [0.62, 0.62, 0.62], [0, 2.32, 0], piel)]

def entorno(k=1.0):
    parts = list(Z["parts"])
    parts.append(dict(name="env_suelo", shape="Block", size=[220, 0.2, 220], center=[0, -0.1, 0], rot=[0, 0, 0], color="#3B332C", material="Slate"))
    parts.append(dict(name="env_pared", shape="Block", size=[220, 80, 2], center=[0, 40, -62], rot=[0, 0, 0], color="#2E2620", material="Slate"))
    parts.append(dict(name="env_pared2", shape="Block", size=[220, 80, 2], center=[0, 40, 66], rot=[0, 0, 0], color="#2E2620", material="Slate"))
    return parts, luces_duelo(Z, k)
def cam_ancla(nombre, ancla, res, samples=96, **kw):
    a = A[ancla]; fov = a.get("fov", 50)
    lente = 0.5*36*res[1]/res[0]/math.tan(math.radians(fov)/2)
    return dict(nombre=nombre, pos=a["pos"], obj=a["mira"], lente=round(lente, 2), res=res, samples=samples, **kw)
def jugadores(n=4, brazos=()):
    out = []
    for i in range(n):
        a = A[f"PuntoJugador_{i+1}"]; out += avatar(i, a["pos"], yaw_hacia(a["pos"], a["mira"]), i in brazos)
    return out
E0 = dict(fondo="#1C140F", fondo_fuerza=0.35, neon=4.0, exposicion=0.0, samples=96)

def escena_zona(solo=None):
    parts, L = entorno()
    parts += golem("agitar_bandera", 0.3)
    parts += pj("paco_bocina", "narrar", 0.4, "PuntoNPC_Comentarista")
    parts += pj("tomasa_remaches", "martillar", 0.3, "PuntoNPC_Mecanica")
    parts += jugadores(4, brazos=(1,))
    g = A["PuntoGolem"]["pos"]; pc = A["PuntoNPC_Comentarista"]["pos"]; pm = A["PuntoNPC_Mecanica"]["pos"]
    L += [dict(tipo="area", pos=[6, 16, -22], obj=[0, 9, -36], energia=9000, color="#FFE0C0", tam=8),
          dict(tipo="area", pos=[pc[0] + 3, 8, pc[2] - 7], obj=[pc[0], 2, pc[2]], energia=2600, color="#FFE6CC", tam=5),
          dict(tipo="area", pos=[pm[0] - 3, 8, pm[2] - 7], obj=[pm[0], 2, pm[2]], energia=2600, color="#FFE6CC", tam=5)]
    cams = [dict(nombre="agujas_heroe", pos=[7.0, 9.5, -20.5], obj=[0, 8.6, -36], lente=30, res=[1200, 1500], samples=128),
            dict(nombre="paco_heroe", pos=[pc[0] + 2.2, 4.6, pc[2] - 7.6], obj=[pc[0], 2.3, pc[2]], lente=44, res=[1200, 1500], samples=128),
            dict(nombre="tomasa_heroe", pos=[pm[0] - 2.2, 4.6, pm[2] - 7.6], obj=[pm[0], 2.3, pm[2]], lente=44, res=[1200, 1500], samples=128),
            cam_ancla("juego_escritorio", "Camara_Juego", [1920, 1080], 96),
            cam_ancla("juego_movil", "Camara_Juego_Movil", [2376, 1080], 96),
            cam_ancla("juego_espectador", "Camara_Espectador", [1920, 1080], 96),
            dict(nombre="reparto_zona", pos=[30, 26, 58], obj=[0, 3, 0], lente=22, res=[1800, 1100], samples=128)]
    if solo: cams = [c for c in cams if c["nombre"] in solo]
    E = dict(parts=parts, luces=L, camaras=cams, salida=OUT, **E0)
    render("pj_zona" + ("_" + "_".join(solo) if solo else ""), E)

def escena_podio():
    """fondo de resultados: podio con el ganador, golem señalando, comentarista y mecánica celebrando."""
    parts, L = entorno()
    parts += golem("senalar_ganador", 1.5)
    for k in (1, 2, 3):
        a = A[f"PuntoPodio_{k}"]; parts += avatar(k - 1, a["pos"], 0.0, k == 1)
    parts += pj("paco_bocina", "megafono_grito", 0.6, pos=[-5.95, 1.0, 36.2], yaw=-25)
    parts += pj("tomasa_remaches", "vitorear", 0.4, pos=[5.95, 1.0, 36.2], yaw=25)
    L += [dict(tipo="area", pos=[0, 12, 26], obj=[0, 3, 37], energia=5000, color="#FFE4C8", tam=10)]
    cams = [cam_ancla("juego_podio", "Camara_Podio_1", [1920, 1080], 96), cam_ancla("juego_podio_movil", "Camara_Podio_1", [2376, 1080], 96)]
    render("pj_podio", dict(parts=parts, luces=L, camaras=cams, salida=OUT, **E0))

def escena_vistas(solo=None):
    lista = [("golem_guardagujas", lambda: golem("idle", 0.0, pos=[0, 0, 0], yaw=0, crit=0.0), 9.8),
             ("paco_bocina", lambda: pj("paco_bocina", "idle", 0.0, pos=[0, 0, 0], yaw=0), 3.75),
             ("tomasa_remaches", lambda: pj("tomasa_remaches", "idle", 0.0, pos=[0, 0, 0], yaw=0), 3.75)]
    for n, f, H in lista:
        if solo and n not in solo: continue
        parts = f()
        L = [dict(tipo="area", pos=[-6*H/5, 8*H/5, -9*H/5], obj=[0, H/2, 0], energia=1000*H*H/25, color="#FFE8D0", tam=3*H/5),
             dict(tipo="area", pos=[7*H/5, 4*H/5, -6*H/5], obj=[0, H/2, 0], energia=380*H*H/25, color="#FFE2C8", tam=4*H/5),
             dict(tipo="area", pos=[0, 6*H/5, 9*H/5], obj=[0, H/2, 0], energia=700*H*H/25, color="#FFD8B0", tam=3*H/5),
             dict(tipo="area", pos=[-6*H/5, 8*H/5, 9*H/5], obj=[0, H/2, 0], energia=500*H*H/25, color="#FFE8D0", tam=3*H/5)]
        d = 4*H; o = [0, H*0.5, 0]; oz = H*1.12
        c = [dict(nombre=f"{n}_frente", pos=[0, H*0.55, -d], obj=o, orto=oz, res=[760, 1000], samples=64),
             dict(nombre=f"{n}_lado", pos=[d, H*0.55, 0], obj=o, orto=oz, res=[760, 1000], samples=64),
             dict(nombre=f"{n}_espalda", pos=[0, H*0.55, d], obj=o, orto=oz, res=[760, 1000], samples=64),
             dict(nombre=f"{n}_34", pos=[-0.75*d, H*0.75 + 0.3*d, -0.9*d], obj=o, orto=oz*1.05, res=[900, 1000], samples=64)]
        render("vistas_" + n, dict(parts=parts, luces=L, camaras=c, salida=OUT + "/vistas", transparente=True, samples=64, neon=2.5, fondo="#9A8C7C", fondo_fuerza=0.7))

def escena_alineacion():
    parts, L = entorno()
    zc = 6.0
    parts += golem("saludar", 0.5, pos=[0, 1.0, zc - 1.5], yaw=180)
    parts += pj("paco_bocina", "presentar", 0.5, pos=[-4.6, 1.0, zc + 1.0], yaw=200)
    parts += pj("tomasa_remaches", "saludar", 0.45, pos=[4.6, 1.0, zc + 1.0], yaw=160)
    L += [dict(tipo="area", pos=[0, 12, zc + 14], obj=[0, 4, zc], energia=4200, color="#FFE4C8", tam=10),
          dict(tipo="area", pos=[-10, 10, zc - 6], obj=[0, 4, zc], energia=2200, color="#FFC890", tam=6),
          dict(tipo="area", pos=[10, 10, zc - 6], obj=[0, 4, zc], energia=2200, color="#FFC890", tam=6)]
    cams = [dict(nombre="alineacion", pos=[0, 5.6, zc + 16.0], obj=[0, 4.4, zc], lente=30, res=[1800, 1100], samples=128)]
    render("pj_alineacion", dict(parts=parts, luces=L, camaras=cams, salida=OUT, **E0))

if __name__ == "__main__":
    m = sys.argv[1] if len(sys.argv) > 1 else "todo"
    if m in ("vistas", "todo"): escena_vistas()
    if m in ("zona", "todo"): escena_zona()
    if m in ("podio", "todo"): escena_podio()
    if m in ("alineacion", "todo"): escena_alineacion()
    if m == "solo": escena_zona(sys.argv[2:])
    if m == "vistas1": escena_vistas(sys.argv[2:])
