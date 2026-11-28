# Renders de La Campanería: héroes en la zona, 4 vistas, alineación y planos de juego (fondos de maquetas UI).
# python3 render_personajes.py [vistas|zona|final|alineacion|todo|solo <camaras...>|vistas1 <nombres...>]
import sys, math
sys.path.insert(0, "/workspace/mixing-line-v5/minijuegos-ritmo/5-campanas/_gen")
from escenas import *
import clips_golem_campanas as CGD
import clips_personajes as CP
import clips_golem as CG
import render_zona as RZ
OUT = f"{BASE}/personajes/render"
Z = RZ.Z; A = RZ.AN

sp, G, C = CGD.construir()
SIN = CG.SIN_SUELO | {"criaturas", "criaturas_quietas"}
PL = CG.PLANTAR | {"martillar", "esperar", "aplausos", "tararear", "silencio"} | {f"senalar_{i}" for i in range(1, 7)}
for c in C.values():
    if c.nombre not in SIN: CG.suelo(sp, c, "plantar" if c.nombre in PL else "no_hundir")
    c.ordenar()
GOL = (sp, C)
PJ = {}
for n in CP.NOMBRES:
    s2, C2 = CP.construir(n)
    for c in C2.values():
        if c.nombre not in {"sentado", "sentarse", "levantarse_sentado"}: CP.suelo(s2, c, "plantar" if c.nombre in CP.PLANTAR else "no_hundir")
        c.ordenar()
    PJ[n] = (s2, C2)
yaw_hacia = RZ.yaw_hacia

def golem(clip, t, pos=None, yaw=None, crit=0.25):
    s, Cc = GOL; P = pose_clip(Cc, clip, t, extra=[("criaturas", crit)])
    a = A["PuntoGolem"]; pos = pos or a["pos"]; yaw = yaw_hacia(a["pos"], a["mira"]) if yaw is None else yaw
    return posar(s, P, pos, yaw, "fun_")
def pj(n, clip, t, ancla=None, pos=None, yaw=None):
    s, Cc = PJ[n]; P = pose_clip(Cc, clip, t)
    if ancla: a = A[ancla]; pos = a["pos"]; yaw = yaw_hacia(a["pos"], a["mira"]) if yaw is None else yaw
    return posar(s, P, pos, yaw or 0.0, n[:3] + "_")

def entorno(k=1.0, fase=0, quitar=()):
    parts = RZ.con_rieles(list(Z["parts"]), fase) + RZ.entorno()
    parts.append(dict(name="env_pared2", shape="Block", size=[220, 80, 2], center=[0, 40, 60], rot=[0, 0, 0], color="#2E2620", material="Slate"))
    if quitar: parts = [p for p in parts if not p["name"].startswith(quitar)]
    return parts, RZ.luces_campanas(dict(Z, parts=parts), k)
def cam_ancla(nombre, ancla, res, samples=96, **kw):
    a = A[ancla]; fov = a.get("fov", 50)
    lente = 0.5*36*res[1]/res[0]/math.tan(math.radians(fov)/2)
    return dict(nombre=nombre, pos=a["pos"], obj=a["mira"], lente=round(lente, 2), res=res, samples=samples, **kw)
E0 = dict(fondo="#1C140F", fondo_fuerza=0.35, neon=4.0, exposicion=0.0, samples=96)

def frente(ancla, d, lado, alto, mira_alto, lente, res, nombre, samples=128):
    a = A[ancla]; p = np.array(a["pos"], float); m = np.array(a["mira"], float)
    f = m - p; f[1] = 0; f /= np.linalg.norm(f); s = np.array([-f[2], 0, f[0]])
    pos = p + f*d + s*lado; pos[1] = p[1] + alto
    return dict(nombre=nombre, pos=pos.round(3).tolist(), obj=(p + np.array([0, mira_alto, 0])).round(3).tolist(), lente=lente, res=res, samples=samples)

def luz_heroe(L, nm, alto, energia):
    p = A[nm]["pos"]; m = A[nm]["mira"]
    f = np.array([m[0] - p[0], 0, m[2] - p[2]]); f /= np.linalg.norm(f)
    L.append(dict(tipo="area", pos=(np.array(p) + f*8 + np.array([0, alto, 0])).round(2).tolist(), obj=[p[0], p[1] + alto/4, p[2]],
                  energia=energia, color="#FFE6CC", tam=6))

def escena_zona(solo=None):
    parts, L = entorno()
    parts += golem("martillar", 0.5)
    parts += pj("adelina_repiques", "tirar_soga", 0.3, "PuntoNPC_Campanera")
    parts += pj("gaspar_cigueno", "repartir", 0.6, "PuntoNPC_Cartero")
    parts += RZ.jugadores(humanos=(2, 3, 5), brazos=(3,))
    luz_heroe(L, "PuntoGolem", 18, 7000); luz_heroe(L, "PuntoNPC_Campanera", 8, 2600); luz_heroe(L, "PuntoNPC_Cartero", 8, 2600)
    cams = [cam_ancla("juego_escritorio", "Camara_Juego", [1920, 1080], 96),
            cam_ancla("juego_movil", "Camara_Juego_Movil", [2376, 1080], 96)]
    if solo: cams = [c for c in cams if c["nombre"] in solo]
    E = dict(parts=parts, luces=L, camaras=cams, salida=OUT, **E0)
    render("pj_zona" + ("_" + "_".join(solo) if solo else ""), E)

def despejar(parts, cam, prefijo, radio=2.2):
    """quita las piezas de la zona que tapan al personaje (entre la cámara y él)."""
    C = np.array(cam["pos"], float); T_ = np.array(cam["obj"], float); v = T_ - C; L2 = float(v @ v); out = []
    for q in parts:
        n = q.get("name", "")
        if n.startswith(prefijo) or n.startswith("env_") or n.startswith("Suelo") or "center" not in q: out.append(q); continue
        P = np.array(q["center"], float); t = float((P - C) @ v)/L2
        if 0.02 < t < 0.9:
            d = np.linalg.norm(P - (C + v*t)); r = 0.35*max(q.get("size", [1, 1, 1]))
            if d < radio + r and max(q.get("size", [1, 1, 1])) < 30: continue
        out.append(q)
    return out

def escena_heroes(solo=None):
    """retratos de héroe en la zona, con la línea de visión despejada (cada uno su render)."""
    lista = [("fundidor_heroe", "fun_", lambda: golem("martillar", 0.5), "PuntoGolem", (11.0, 2.0, 6.0, 5.0, 32), 7000, 18),
             ("adelina_heroe", "ade_", lambda: pj("adelina_repiques", "saludar", 0.45, "PuntoNPC_Campanera"), "PuntoNPC_Campanera", (6.0, -1.2, 2.6, 1.8, 42), 2600, 8),
             ("gaspar_heroe", "gas_", lambda: pj("gaspar_cigueno", "presentar", 0.5, "PuntoNPC_Cartero"), "PuntoNPC_Cartero", (6.6, 1.4, 3.0, 2.2, 42), 2600, 8)]
    for nombre, pref, fn, ancla, (d, lado, alto, ma, lente), en, la in lista:
        if solo and nombre not in solo: continue
        parts, L = entorno()
        cam = frente(ancla, d, lado, alto, ma, lente, [1200, 1500], nombre)
        parts = despejar(parts, cam, pref) + fn()
        luz_heroe(L, ancla, la, en)
        render("pj_" + nombre, dict(parts=parts, luces=L, camaras=[cam], salida=OUT, **E0))

def escena_final():
    """fondo de resultados: repique completo — Tío Crisol resopla humo, Adelina con la campanilla, Gaspar aletea, campaneros con los brazos arriba."""
    parts, L = entorno(fase=1)
    parts += golem("armonia", 0.3)
    parts += RZ.jugadores(humanos=(2, 3, 5), brazos=(1, 2, 3, 4, 5, 6))
    parts += pj("adelina_repiques", "contar_dindon", 0.0, pos=[-3.6, 1.2, 8.6], yaw=yaw_hacia([-3.6, 0, 8.6], [0, 0, 16]))
    parts += pj("gaspar_cigueno", "aletear", 0.15, pos=[4.2, 1.2, 8.4], yaw=yaw_hacia([4.2, 0, 8.4], [0, 0, 16]))
    L += [dict(tipo="area", pos=[0, 14, 22], obj=[0, 3, 6], energia=6000, color="#FFE4C8", tam=12)]
    cams = [cam_ancla("juego_final", "Camara_Final_2", [1920, 1080], 96), cam_ancla("juego_final_movil", "Camara_Final_2", [2376, 1080], 96),
            cam_ancla("final_saludo", "Camara_Final_1", [1920, 1080], 96)]
    render("pj_final", dict(parts=parts, luces=L, camaras=cams, salida=OUT, **E0))

def escena_vistas(solo=None):
    lista = [("golem_fundidor", lambda: golem("idle", 0.0, pos=[0, 0, 0], yaw=0, crit=0.0), 11.0),
             ("adelina_repiques", lambda: pj("adelina_repiques", "idle", 0.0, pos=[0, 0, 0], yaw=0), 3.6),
             ("gaspar_cigueno", lambda: pj("gaspar_cigueno", "idle", 0.0, pos=[0, 0, 0], yaw=0), 4.2)]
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
    """los tres en la plaza, delante del pabellón de las campanas, con la torre detrás."""
    parts, L = entorno(quitar=("Arco", "Banco", "Mojon"))
    zc = 9.6
    parts += golem("saludar", 0.5, pos=[0, 0.4, zc - 1.2], yaw=180)
    parts += pj("adelina_repiques", "saludar", 0.45, pos=[-5.0, 0.4, zc + 1.0], yaw=200)
    parts += pj("gaspar_cigueno", "presentar", 0.5, pos=[5.0, 0.4, zc + 1.0], yaw=160)
    L += [dict(tipo="area", pos=[0, 12, zc + 14], obj=[0, 4, zc], energia=4200, color="#FFE4C8", tam=10),
          dict(tipo="area", pos=[-10, 10, zc - 6], obj=[0, 4, zc], energia=2200, color="#FFC890", tam=6),
          dict(tipo="area", pos=[10, 10, zc - 6], obj=[0, 4, zc], energia=2200, color="#FFC890", tam=6)]
    cams = [dict(nombre="alineacion", pos=[0, 5.8, zc + 16.5], obj=[0, 5.0, zc], lente=30, res=[1800, 1100], samples=128)]
    render("pj_alineacion", dict(parts=parts, luces=L, camaras=cams, salida=OUT, **E0))

if __name__ == "__main__":
    m = sys.argv[1] if len(sys.argv) > 1 else "todo"
    if m in ("vistas", "todo"): escena_vistas()
    if m in ("zona", "todo"): escena_zona()
    if m in ("heroes", "todo"): escena_heroes(sys.argv[2:])
    if m in ("final", "todo"): escena_final()
    if m in ("alineacion", "todo"): escena_alineacion()
    if m == "solo": escena_zona(sys.argv[2:])
    if m == "vistas1": escena_vistas(sys.argv[2:])
