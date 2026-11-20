# Renders de personajes: héroes en la zona, 3 vistas, alineación y planos de juego (fondo de maquetas UI).
# python3 render_personajes.py [zona|vistas|alineacion|todo]
import sys, math, json
sys.path.insert(0, "/workspace/mixing-line-v5/minijuegos-ritmo/1-tambor/_gen")
from escenas import *
import clips_metronomo as CM
import clips_personajes as CP
import clips_golem as CG
OUT = f"{BASE}/personajes/render"
Z = zona(); A = {a["name"]: a for a in Z["anclas"]}

def preparar(sp, C, suelo_fn, sin):
    for c in C.values():
        if c.nombre not in sin: suelo_fn(c)
        c.ordenar()
    return sp, C
spG, G, CGc = CM.construir(); preparar(spG, CGc, lambda c: CG.suelo(spG, c, "plantar" if c.nombre in (CG.PLANTAR | {"esperar", "escuchar", "celebrar_fiebre"}) else "no_hundir"), CM.SIN_SUELO)
PJ = {}
for n in CP.NOMBRES:
    sp, C = CP.construir(n)
    preparar(sp, C, lambda c, sp=sp: CP.suelo(sp, c, "plantar" if c.nombre in CP.PLANTAR else "no_hundir"), {"sentado", "sentarse", "levantarse_sentado"})
    PJ[n] = (sp, C)

def yaw_hacia(pos, mira):   # modelos miran a -Z
    dx, dz = mira[0] - pos[0], mira[2] - pos[2]
    return math.degrees(math.atan2(-dx, -dz))   # comun.R usa grados
def golem(clip, t, pos=None, yaw=None, pend=0.25):
    P = pose_clip(CGc, clip, t, extra=[("criaturas", pend)])
    a = A["PuntoNPC_Golem"]; pos = pos or a["pos"]; yaw = yaw_hacia(a["pos"], a["mira"]) if yaw is None else yaw
    return posar(spG, P, pos, yaw, "G_")
def pj(n, clip, t, ancla=None, pos=None, yaw=None):
    sp, C = PJ[n]; P = pose_clip(C, clip, t)
    if ancla: a = A[ancla]; pos = a["pos"]; yaw = yaw_hacia(a["pos"], a["mira"]) if yaw is None else yaw
    return posar(sp, P, pos, yaw or 0.0, n[:3] + "_")

def entorno():
    parts = list(Z["parts"])
    parts.append(dict(name="env_suelo", shape="Block", size=[140, 0.2, 140], center=[0, -0.1, 0], rot=[0, 0, 0], color="#3B332C", material="Slate"))
    parts.append(dict(name="env_pared", shape="Block", size=[140, 60, 2], center=[0, 30, -46], rot=[0, 0, 0], color="#2E2620", material="Slate"))
    L = luces_zona(Z)
    L += [dict(tipo="area", pos=[-30, 40, 40], obj=[0, 0, -5], energia=30000, color="#FFE2C0", tam=30),
          dict(tipo="area", pos=[35, 22, 18], obj=[0, 2, -5], energia=9000, color="#FFD2A6", tam=25),
          dict(tipo="area", pos=[0, 30, -40], obj=[0, 4, -6], energia=30000, color="#FFC890", tam=20),
          dict(tipo="foco", pos=[6, 16, 6], obj=[0, 3.8, -3.6], energia=26000, color="#FFE8C8", angulo=26, blend=0.5, radio=0.8),
          dict(tipo="foco", pos=[-6, 17, 0], obj=[0, 4.2, -9.5], energia=30000, color="#FFE0B8", angulo=26, blend=0.5, radio=0.8),
          dict(tipo="foco", pos=[0, 22, 10], obj=[0, 2, -5], energia=14000, color="#FFDDB0", angulo=55, blend=0.7, radio=1.0)]
    return parts, L
def cam_ancla(nombre, ancla, res, samples=96, **kw):
    a = A[ancla]; fov = a.get("fov", 50)
    # fov vertical de Roblox -> lente 36 mm (sensor 36 horizontal en Blender): aproximación por el alto de 20.25 mm (16:9)
    lente = 0.5*36*res[1]/res[0]/math.tan(math.radians(fov)/2)
    return dict(nombre=nombre, pos=a["pos"], obj=a["mira"], lente=round(lente, 2), res=res, samples=samples, **kw)

def escena_zona(solo=None):
    parts, L = entorno()
    parts += golem("golpe_pum", 0.5)
    parts += pj("maestra_celestina", "marcar_pulso", 0.3, "PuntoNPC_Maestra")
    parts += pj("don_garzon", "anunciar", 0.45, "PuntoNPC_Presentador_Escenario")
    # luz de recorte suave para los personajes
    L += [dict(tipo="area", pos=[-14, 9, 2], obj=[-11.0, 4, -7.0], energia=2500, color="#FFE0C0", tam=6),
          dict(tipo="area", pos=[14, 10, 4], obj=[8.8, 5, -3.6], energia=2500, color="#FFE0C0", tam=6),
          dict(tipo="area", pos=[3, 10, -3], obj=[0, 6, -12], energia=2200, color="#FFE6CC", tam=5)]
    cams = [dict(nombre="golem_heroe", pos=[5.5, 10.5, 0.5], obj=[0, 6.4, -11.8], lente=40, res=[1600, 1200], samples=128),
            dict(nombre="maestra_heroe", pos=[-3.6, 5.4, -4.6], obj=[-11.0, 4.0, -7.0], lente=50, res=[1200, 1500], samples=128),
            dict(nombre="garzon_heroe", pos=[4.0, 6.2, 3.2], obj=[8.7, 5.0, -3.6], lente=38, res=[1200, 1500], samples=128),
            cam_ancla("juego_escritorio", "Camara_Juego", [1920, 1080], 96),
            cam_ancla("juego_movil", "Camara_Juego_Movil", [2376, 1080], 96),
            dict(nombre="reparto_zona", pos=[0, 9.5, 12.5], obj=[0, 4.2, -7], lente=26, res=[1800, 1100], samples=128)]
    if solo: cams = [c for c in cams if c["nombre"] in solo]
    E = dict(parts=parts, luces=L, camaras=cams, salida=OUT, fondo="#1C140F", fondo_fuerza=0.35, neon=4.0, exposicion=0.0, samples=96)
    render("pj_zona" + ("_" + "_".join(solo) if solo else ""), E)

def escena_vistas():
    for n, parts, H in (("golem", golem("idle", 0.0, pos=[0, 0, 0], yaw=0, pend=0.0), 8.3),
                        ("maestra_celestina", pj(n := "maestra_celestina", "idle", 0.0, pos=[0, 0, 0], yaw=0), 4.2),
                        ("don_garzon", pj("don_garzon", "idle", 0.0, pos=[0, 0, 0], yaw=0), 6.0)):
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
    parts += golem("idle", 0.0, pos=[0, 2, 1.0], yaw=180)
    parts += pj("maestra_celestina", "saludar", 0.4, pos=[-4.4, 2, 2.6], yaw=200)
    parts += pj("don_garzon", "presentar", 0.5, pos=[4.6, 2, 2.8], yaw=160)
    L += [dict(tipo="area", pos=[0, 10, 10], obj=[0, 4, 2], energia=2200, color="#FFE4C8", tam=10),
          dict(tipo="area", pos=[-10, 9, -8], obj=[0, 4, -2], energia=1800, color="#FFC890", tam=6),
          dict(tipo="area", pos=[10, 9, -8], obj=[0, 4, -2], energia=1800, color="#FFC890", tam=6)]
    cams = [dict(nombre="alineacion", pos=[0, 8.2, 12.6], obj=[0, 5.0, 1.6], lente=22, res=[1800, 1100], samples=128)]
    # quitar el tambor del jugador del primer plano no hace falta: quedan detrás (z -3.6) y los personajes delante
    E = dict(parts=parts, luces=L, camaras=cams, salida=OUT, fondo="#1C140F", fondo_fuerza=0.35, neon=4.0, exposicion=0.0, samples=96)
    render("pj_alineacion", E)

if __name__ == "__main__":
    m = sys.argv[1] if len(sys.argv) > 1 else "todo"
    if m in ("vistas", "todo"): escena_vistas()
    if m in ("zona", "todo"): escena_zona()
    if m in ("alineacion", "todo"): escena_alineacion()
    if m == "solo": escena_zona(sys.argv[2:])
