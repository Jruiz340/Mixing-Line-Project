# Renders de La Orquesta del Granero: héroes en la zona, 3 vistas, alineación y planos de juego (fondos de maquetas UI).
# python3 render_personajes.py [vistas|zona|final|alineacion|todo|solo <camaras...>]
import sys, math
sys.path.insert(0, "/workspace/mixing-line-v5/minijuegos-ritmo/4-orquesta/_gen")
from escenas import *
import clips_golem_orquesta as CGD
import clips_personajes as CP
import clips_golem as CG
import render_zona as RZ
OUT = f"{BASE}/personajes/render"
Z = RZ.Z; A = {a["name"]: a for a in Z["anclas"]}

sp, G, C = CGD.construir()
SIN = CG.SIN_SUELO | {"criaturas", "criaturas_quietas"}
for c in C.values():
    if c.nombre not in SIN: CG.suelo(sp, c, "plantar" if c.nombre in (CG.PLANTAR | {"dirigir", "esperar", "aplausos", "dar_la", "dar_entrada_izq", "dar_entrada_arr", "dar_entrada_der", "dar_entrada_aba"}) else "no_hundir")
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
    return posar(s, P, pos, yaw, "fue_")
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

def entorno(k=1.0, farol="Arr"):
    parts = RZ.con_farol(list(Z["parts"]), farol) + RZ.musicos() + RZ.entorno()
    parts.append(dict(name="env_pared2", shape="Block", size=[220, 80, 2], center=[0, 40, 60], rot=[0, 0, 0], color="#2E2620", material="Slate"))
    return parts, RZ.luces_orquesta(Z, k, farol=farol)
def cam_ancla(nombre, ancla, res, samples=96, **kw):
    a = A[ancla]; fov = a.get("fov", 50)
    lente = 0.5*36*res[1]/res[0]/math.tan(math.radians(fov)/2)
    return dict(nombre=nombre, pos=a["pos"], obj=a["mira"], lente=round(lente, 2), res=res, samples=samples, **kw)
def director(brazos=True):
    a = A["PuntoAtril"]; return avatar(0, a["pos"], yaw_hacia(a["pos"], a["mira"]), brazos)
def publico(n=9, brazos=(0, 2, 3, 6, 8)):
    out = []
    for i in range(n):
        a = A[f"PuntoPublico_{[1, 3, 6, 8, 10, 13, 15, 18, 20][i]}"]
        out += avatar(i + 1, a["pos"], yaw_hacia(a["pos"], a["mira"]), i in brazos)
    return out
E0 = dict(fondo="#1C140F", fondo_fuerza=0.35, neon=4.0, exposicion=0.0, samples=96)

def frente(ancla, d, lado, alto, mira_alto, lente, res, nombre, samples=128):
    a = A[ancla]; p = np.array(a["pos"], float); m = np.array(a["mira"], float)
    f = m - p; f[1] = 0; f /= np.linalg.norm(f); s = np.array([-f[2], 0, f[0]])
    pos = p + f*d + s*lado; pos[1] = p[1] + alto
    return dict(nombre=nombre, pos=pos.round(3).tolist(), obj=(p + np.array([0, mira_alto, 0])).round(3).tolist(), lente=lente, res=res, samples=samples)

def escena_zona(solo=None):
    parts, L = entorno()
    parts += golem("dar_entrada_arr", 0.35)
    parts += pj("remigio_pajares", "picar_entrada", 0.4, "PuntoNPC_Acomodador")
    parts += pj("lula_clavijas", "afinar", 0.3, "PuntoNPC_Afinadora")
    parts += director(True) + publico()
    for nm in ("PuntoGolem", "PuntoNPC_Acomodador", "PuntoNPC_Afinadora"):
        p = A[nm]["pos"]; m = A[nm]["mira"]
        f = np.array([m[0] - p[0], 0, m[2] - p[2]]); f /= np.linalg.norm(f)
        alto = 18 if nm == "PuntoGolem" else 8
        L.append(dict(tipo="area", pos=(np.array(p) + f*8 + np.array([0, alto, 0])).round(2).tolist(), obj=[p[0], p[1] + alto/4, p[2]],
                      energia=7000 if nm == "PuntoGolem" else 2600, color="#FFE6CC", tam=6))
    cams = [frente("PuntoGolem", 13.0, -2.0, 6.6, 5.4, 34, [1200, 1500], "fuelle_heroe"),
            frente("PuntoNPC_Acomodador", 5.0, 1.8, 3.2, 1.9, 46, [1200, 1500], "remigio_heroe"),
            frente("PuntoNPC_Afinadora", 5.8, 1.6, 3.4, 2.0, 44, [1200, 1500], "lula_heroe"),
            cam_ancla("juego_escritorio", "Camara_Juego", [1920, 1080], 96),
            cam_ancla("juego_movil", "Camara_Juego_Movil", [2376, 1080], 96),
            cam_ancla("juego_publico", "Camara_Publico", [1920, 1080], 96)]
    if solo: cams = [c for c in cams if c["nombre"] in solo]
    E = dict(parts=parts, luces=L, camaras=cams, salida=OUT, **E0)
    render("pj_zona" + ("_" + "_".join(solo) if solo else ""), E)

def escena_final():
    """fondo de resultados: el director saluda, Maese Fuelle «¡Bravo!», Remigio se emociona, Lula da saltitos, público en pie."""
    parts, L = entorno(farol=None)
    parts += golem("bravo", 0.9)
    parts += director(True) + publico(9, brazos=tuple(range(9)))
    parts += pj("remigio_pajares", "emocionarse", 0.6, pos=[-7.4, 0.4, 12.6], yaw=yaw_hacia([-7.4, 0, 12.6], [0, 0, 4]))
    parts += pj("lula_clavijas", "saltitos", 0.3, pos=[-8.6, 0.4, 5.6], yaw=yaw_hacia([-8.6, 0, 5.6], [0, 0, 4]))
    L += [dict(tipo="area", pos=[0, 14, 22], obj=[0, 3, 6], energia=6000, color="#FFE4C8", tam=12)]
    cams = [cam_ancla("juego_final", "Camara_Final_2", [1920, 1080], 96), cam_ancla("juego_final_movil", "Camara_Final_2", [2376, 1080], 96),
            cam_ancla("final_saludo", "Camara_Final_1", [1920, 1080], 96)]
    render("pj_final", dict(parts=parts, luces=L, camaras=cams, salida=OUT, **E0))

def escena_vistas(solo=None):
    lista = [("golem_fuelle", lambda: golem("idle", 0.0, pos=[0, 0, 0], yaw=0, crit=0.0), 10.8),
             ("remigio_pajares", lambda: pj("remigio_pajares", "idle", 0.0, pos=[0, 0, 0], yaw=0), 3.75),
             ("lula_clavijas", lambda: pj("lula_clavijas", "idle", 0.0, pos=[0, 0, 0], yaw=0), 3.75)]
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
    """los tres en la explanada, delante del atril, con la concha detrás."""
    parts, L = entorno(farol=None)
    zc = 11.5
    parts += golem("saludar", 0.5, pos=[0, 0.4, zc - 1.5], yaw=180)
    parts += pj("remigio_pajares", "presentar", 0.5, pos=[-4.8, 0.4, zc + 1.2], yaw=200)
    parts += pj("lula_clavijas", "saludar", 0.45, pos=[4.8, 0.4, zc + 1.2], yaw=160)
    parts = [p for p in parts if not (p["name"].startswith(("Bala", "Publico_Bala")) and abs(p["center"][0]) < 9 and p["center"][2] > 5)]
    L += [dict(tipo="area", pos=[0, 12, zc + 14], obj=[0, 4, zc], energia=4200, color="#FFE4C8", tam=10),
          dict(tipo="area", pos=[-10, 10, zc - 6], obj=[0, 4, zc], energia=2200, color="#FFC890", tam=6),
          dict(tipo="area", pos=[10, 10, zc - 6], obj=[0, 4, zc], energia=2200, color="#FFC890", tam=6)]
    cams = [dict(nombre="alineacion", pos=[0, 5.6, zc + 16.5], obj=[0, 4.6, zc], lente=30, res=[1800, 1100], samples=128)]
    render("pj_alineacion", dict(parts=parts, luces=L, camaras=cams, salida=OUT, **E0))

if __name__ == "__main__":
    m = sys.argv[1] if len(sys.argv) > 1 else "todo"
    if m in ("vistas", "todo"): escena_vistas()
    if m in ("zona", "todo"): escena_zona()
    if m in ("final", "todo"): escena_final()
    if m in ("alineacion", "todo"): escena_alineacion()
    if m == "solo": escena_zona(sys.argv[2:])
    if m == "vistas1": escena_vistas(sys.argv[2:])
