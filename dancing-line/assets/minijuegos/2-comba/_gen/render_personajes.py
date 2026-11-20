# Renders de golems y personajes de la Comba: héroes en la zona, 3 vistas, alineación y planos de juego (fondo de maquetas UI).
# python3 render_personajes.py [vistas|zona|alineacion|todo|solo <camaras...>]
import sys, math, json
sys.path.insert(0, "/workspace/mixing-line-v5/minijuegos-ritmo/2-comba/_gen")
from escenas import *
import clips_golems_comba as CGC
import clips_personajes as CP
import clips_golem as CG
OUT = f"{BASE}/personajes/render"
Z = zona(); A = {a["name"]: a for a in Z["anclas"]}

def preparar(sp, C, suelo_fn, sin):
    for c in C.values():
        if c.nombre not in sin: suelo_fn(c)
        c.ordenar()
    return sp, C
GOL = {}
for n in ("cabrestante", "campanario"):
    sp, G, C = CGC.construir(n)
    SIN = CG.SIN_SUELO | {"criaturas", "criaturas_quietas"}
    preparar(sp, C, lambda c, sp=sp: CG.suelo(sp, c, "plantar" if c.nombre in (CG.PLANTAR | set(CGC.JUEGO) - {"celebrar_superviviente"}) else "no_hundir"), SIN)
    GOL[n] = (sp, C)
PJ = {}
for n in CP.NOMBRES:
    sp, C = CP.construir(n)
    preparar(sp, C, lambda c, sp=sp: CP.suelo(sp, c, "plantar" if c.nombre in CP.PLANTAR else "no_hundir"), {"sentado", "sentarse", "levantarse_sentado"})
    PJ[n] = (sp, C)
LADO = {"cabrestante": "PuntoGolem_Izq", "campanario": "PuntoGolem_Der"}

def yaw_hacia(pos, mira):
    dx, dz = mira[0] - pos[0], mira[2] - pos[2]
    return math.degrees(math.atan2(-dx, -dz))
def golem(n, clip, t, pos=None, yaw=None, crit=0.25):
    sp, C = GOL[n]; P = pose_clip(C, clip, t, extra=[("criaturas", crit)])
    a = A[LADO[n]]; pos = pos or a["pos"]; yaw = yaw_hacia(a["pos"], a["mira"]) if yaw is None else yaw
    return posar(sp, P, pos, yaw, n[:3] + "_")
def pj(n, clip, t, ancla=None, pos=None, yaw=None):
    sp, C = PJ[n]; P = pose_clip(C, clip, t)
    if ancla: a = A[ancla]; pos = a["pos"]; yaw = yaw_hacia(a["pos"], a["mira"]) if yaw is None else yaw
    return posar(sp, P, pos, yaw or 0.0, n[:3] + "_")

# avatares genéricos (solo para el render: sustituyen a los jugadores de Roblox)
ROPA = [("#3F5A7A", "#2E3440"), ("#7A3F3F", "#3A2E2A"), ("#4F6A3E", "#2F3A2A"), ("#8A6A3A", "#3A3226"), ("#5A4A7A", "#2E2A3A"),
        ("#3E6A6A", "#2A3434"), ("#8A4A6A", "#3A2A34"), ("#6A6A6A", "#2E2E2E"), ("#A0703A", "#3A2A1E"), ("#3A4A8A", "#262A3A"),
        ("#7A5A3A", "#2A2622"), ("#4A7A5A", "#26302A")]
def avatar(i, pos, salto=0.0, yaw=180.0, cae=False):
    cam, pan = ROPA[i % len(ROPA)]; piel = ("#C68E6A", "#8A5A3E", "#E0B08A", "#A86E4E")[i % 4]
    x, y, z = pos; y += salto
    Rm = R(0, yaw, 0) @ (R(0, 0, 70) if cae else np.eye(3))
    def p(nm, size, off, col):
        c = np.array([x, y, z]) + Rm @ np.array(off, float)
        return dict(name=f"av{i}_{nm}", shape="Block", size=size, center=c.round(3).tolist(), rot=list(euler(Rm)), color=col, material="SmoothPlastic")
    lg = 0.25 if salto > 0.2 else 0.0
    return [p("pL", [0.48, 1.0, 0.48], [-0.25, 0.5 + lg, 0], pan), p("pR", [0.48, 1.0, 0.48], [0.25, 0.5 + lg, 0], pan),
            p("torso", [1.0, 1.0, 0.5], [0, 1.5, 0], cam), p("bL", [0.48, 1.0, 0.48], [-0.75, 1.5 + (0.3 if salto > 0.2 else 0), 0], cam),
            p("bR", [0.48, 1.0, 0.48], [0.75, 1.5 + (0.3 if salto > 0.2 else 0), 0], cam), p("cabeza", [0.62, 0.62, 0.62], [0, 2.32, 0], piel)]

def entorno():
    parts = list(Z["parts"])
    parts.append(dict(name="env_suelo", shape="Block", size=[140, 0.2, 140], center=[0, -0.1, 0], rot=[0, 0, 0], color="#3B332C", material="Slate"))
    parts.append(dict(name="env_pared", shape="Block", size=[140, 60, 2], center=[0, 30, -46], rot=[0, 0, 0], color="#2E2620", material="Slate"))
    L = luces_zona(Z)
    L += [dict(tipo="area", pos=[-30, 40, 40], obj=[0, 0, -1], energia=30000, color="#FFE2C0", tam=30),
          dict(tipo="area", pos=[35, 22, 18], obj=[0, 2, -1], energia=9000, color="#FFD2A6", tam=25),
          dict(tipo="area", pos=[0, 30, -40], obj=[0, 4, -2], energia=30000, color="#FFC890", tam=20),
          dict(tipo="foco", pos=[0, 22, 12], obj=[0, 1.2, -1], energia=22000, color="#FFE6C4", angulo=40, blend=0.6, radio=1.0),
          dict(tipo="foco", pos=[-6, 18, 6], obj=[13.2, 6, -1], energia=16000, color="#FFE0B8", angulo=22, blend=0.5, radio=0.8),
          dict(tipo="foco", pos=[6, 18, 6], obj=[-13.2, 6, -1], energia=16000, color="#FFE0B8", angulo=22, blend=0.5, radio=0.8),
          dict(tipo="foco", pos=[0, 20, 6], obj=[0, 6, -17.4], energia=12000, color="#FFDDB0", angulo=26, blend=0.6, radio=0.8),
          dict(tipo="foco", pos=[0, 26, 4], obj=[0, 1, -1], energia=14000, color="#FFDDB0", angulo=62, blend=0.7, radio=1.0)]
    return parts, L
def cam_ancla(nombre, ancla, res, samples=96, **kw):
    a = A[ancla]; fov = a.get("fov", 50)
    lente = 0.5*36*res[1]/res[0]/math.tan(math.radians(fov)/2)
    return dict(nombre=nombre, pos=a["pos"], obj=a["mira"], lente=round(lente, 2), res=res, samples=samples, **kw)
SALTOS = [A[f"PuntoSalto_{i:02d}"]["pos"] for i in range(1, 13)]

def escena_zona(solo=None):
    parts, L = entorno()
    parts += golem("cabrestante", "girar_cuerda_medio", 0.5*0.07)
    parts += golem("campanario", "girar_cuerda_medio", 0.5*0.07)
    parts += pj("pita_cuentasaltos", "contar_saltos", 0.1, "PuntoNPC_Arbitro")
    parts += pj("tito_cordel", "animar", 0.3, "PuntoNPC_Animador")
    for k, i in enumerate((0, 2, 3, 5, 7, 8, 10)):      # 7 de 12 en pie, saltando
        parts += avatar(k, SALTOS[i], salto=0.55 if k % 2 == 0 else 0.35)
    L += [dict(tipo="area", pos=[-6, 10, 2], obj=[-8.2, 3, -9.6], energia=2600, color="#FFE0C0", tam=6),
          dict(tipo="area", pos=[6, 10, 2], obj=[7.6, 3, -8.4], energia=2600, color="#FFE0C0", tam=6),
          dict(tipo="area", pos=[-6, 12, 8], obj=[-13, 6, -1], energia=3200, color="#FFE6CC", tam=6),
          dict(tipo="area", pos=[6, 14, 8], obj=[13, 9, -1], energia=3200, color="#FFE6CC", tam=6)]
    cams = [dict(nombre="molinete_heroe", pos=[-2.6, 8.6, 9.4], obj=[-12.4, 7.4, -2.4], lente=32, res=[1600, 1200], samples=128),
            dict(nombre="badajo_heroe", pos=[4.0, 8.0, 8.5], obj=[12.8, 8.2, -0.6], lente=34, res=[1200, 1500], samples=128),
            dict(nombre="pita_heroe", pos=[-4.0, 4.6, -3.0], obj=[-8.2, 3.2, -9.6], lente=48, res=[1200, 1500], samples=128),
            dict(nombre="tito_heroe", pos=[4.2, 4.8, -2.6], obj=[7.6, 3.3, -8.4], lente=48, res=[1200, 1500], samples=128),
            cam_ancla("juego_escritorio", "Camara_Juego", [1920, 1080], 96),
            cam_ancla("juego_movil", "Camara_Juego_Movil", [2376, 1080], 96),
            dict(nombre="reparto_zona", pos=[0, 7.5, 16.0], obj=[0, 4.6, -3.0], lente=20, res=[1800, 1100], samples=128)]
    if solo: cams = [c for c in cams if c["nombre"] in solo]
    E = dict(parts=parts, luces=L, camaras=cams, salida=OUT, fondo="#1C140F", fondo_fuerza=0.35, neon=4.0, exposicion=0.0, samples=96)
    render("pj_zona" + ("_" + "_".join(solo) if solo else ""), E)

def escena_eliminado():
    """fondo de la pantalla de espectador / resultados: uno cae (enredado), los golems reaccionan."""
    parts, L = entorno()
    parts += golem("cabrestante", "reir", 0.7)
    parts += golem("campanario", "compadecer", 0.9)
    parts += pj("pita_cuentasaltos", "reaccion_eliminado", 1.5, "PuntoNPC_Arbitro")
    parts += pj("tito_cordel", "vitorear", 0.5, "PuntoNPC_Animador")
    parts += avatar(0, SALTOS[5], salto=0.6)
    parts += avatar(3, SALTOS[8], cae=True)
    E = dict(parts=parts, luces=L, camaras=[cam_ancla("juego_eliminado", "Camara_Eliminado", [1920, 1080], 96),
                                            cam_ancla("juego_eliminado_movil", "Camara_Eliminado", [2376, 1080], 96)],
             salida=OUT, fondo="#1C140F", fondo_fuerza=0.35, neon=4.0, exposicion=0.0, samples=96)
    render("pj_eliminado", E)

def escena_vistas(solo=None):
    lista = [("golem_cabrestante", lambda: golem("cabrestante", "idle", 0.0, pos=[0, 0, 0], yaw=0, crit=0.0), 7.3),
             ("golem_campanario", lambda: golem("campanario", "idle", 0.0, pos=[0, 0, 0], yaw=0, crit=0.0), 12.8),
             ("pita_cuentasaltos", lambda: pj("pita_cuentasaltos", "idle", 0.0, pos=[0, 0, 0], yaw=0), 4.4),
             ("tito_cordel", lambda: pj("tito_cordel", "idle", 0.0, pos=[0, 0, 0], yaw=0), 4.55)]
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
        E = dict(parts=parts, luces=L, camaras=c, salida=OUT + "/vistas", transparente=True, samples=64, neon=2.5, fondo="#9A8C7C", fondo_fuerza=0.7)
        render("vistas_" + n, E)

def escena_alineacion():
    parts, L = entorno()
    zc = 4.0
    parts += golem("cabrestante", "saludar", 0.5, pos=[-5.6, 1.2, zc], yaw=180)
    parts += golem("campanario", "reverencia_final" if "reverencia_final" in GOL["campanario"][1] else "saludar", 0.5, pos=[5.4, 1.2, zc - 0.4], yaw=180)
    parts += pj("pita_cuentasaltos", "pitar", 0.5, pos=[-1.7, 1.2, zc + 2.6], yaw=195)
    parts += pj("tito_cordel", "vitorear", 0.35, pos=[1.7, 1.2, zc + 2.6], yaw=165)
    L += [dict(tipo="area", pos=[0, 10, 14], obj=[0, 4, zc], energia=2600, color="#FFE4C8", tam=10),
          dict(tipo="area", pos=[-10, 9, -6], obj=[0, 4, zc], energia=1800, color="#FFC890", tam=6),
          dict(tipo="area", pos=[10, 9, -6], obj=[0, 4, zc], energia=1800, color="#FFC890", tam=6)]
    cams = [dict(nombre="alineacion", pos=[0, 7.0, 20.0], obj=[0, 6.0, zc], lente=26, res=[1800, 1100], samples=128)]
    E = dict(parts=parts, luces=L, camaras=cams, salida=OUT, fondo="#1C140F", fondo_fuerza=0.35, neon=4.0, exposicion=0.0, samples=96)
    render("pj_alineacion", E)

if __name__ == "__main__":
    m = sys.argv[1] if len(sys.argv) > 1 else "todo"
    if m in ("vistas", "todo"): escena_vistas()
    if m in ("zona", "todo"): escena_zona()
    if m in ("eliminado", "todo"): escena_eliminado()
    if m in ("alineacion", "todo"): escena_alineacion()
    if m == "solo": escena_zona(sys.argv[2:])
    if m == "vistas1": escena_vistas(sys.argv[2:])
