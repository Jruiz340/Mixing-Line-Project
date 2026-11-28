import sys; sys.path.insert(0, "/workspace/mixing-line-v5/minijuegos-ritmo/3-duelo/_gen")
from escenas import *
Z = zona()
parts = list(Z["parts"])
parts.append(dict(name="env_suelo", shape="Block", size=[220, 0.2, 220], center=[0, -0.1, 0], rot=[0, 0, 0], color="#3B332C", material="Slate"))
parts.append(dict(name="env_pared", shape="Block", size=[220, 80, 2], center=[0, 40, -62], rot=[0, 0, 0], color="#2E2620", material="Slate"))
def luces_duelo(Z, k=1.0):
    L = luces_zona(Z, fuerza=1.6*k)
    L += [dict(tipo="area", pos=[-45, 60, 60], obj=[0, 0, -1], energia=90000*k, color="#FFE2C0", tam=45),
          dict(tipo="area", pos=[50, 34, 30], obj=[0, 2, -1], energia=30000*k, color="#FFD2A6", tam=35),
          dict(tipo="area", pos=[0, 40, -60], obj=[0, 4, -2], energia=60000*k, color="#FFC890", tam=30),
          dict(tipo="area", pos=[0, 50, 0], obj=[0, 0, 0.01], energia=22000*k, color="#FFE6C8", tam=60),                       # baño sobre la pista
          dict(tipo="foco", pos=[0, 30, -12], obj=[0, 6, -36], energia=26000*k, color="#FFE0B8", angulo=24, blend=0.5, radio=0.8),  # golem / metrónomo
          dict(tipo="foco", pos=[0, 22, 12], obj=[0, 10, -41], energia=26000*k, color="#FFDDB0", angulo=30, blend=0.6, radio=0.8),  # marcador
          dict(tipo="foco", pos=[0, 24, 18], obj=[0, 2, 37], energia=24000*k, color="#FFE0B8", angulo=50, blend=0.6, radio=1.0)]    # pabellón
    return L
L = luces_duelo(Z)
if __name__ == "__main__":
    modo = sys.argv[1] if len(sys.argv) > 1 else "todo"
    cams = []
    if modo in ("todo", "heroe"):
        cams.append(dict(nombre="zona_heroe", pos=[44, 38, 62], obj=[-1, 2.0, -4], lente=26, res=[1800, 1100], samples=96))
    if modo in ("todo", "plano"):
        cams.append(dict(nombre="zona_plano", pos=[0, 160, 0.01], obj=[0, 0, 0], orto=90, res=[1400, 1400], samples=48))
    if modo in ("todo", "detalle"):
        cams.append(dict(nombre="zona_detalle", pos=[10, 9.0, -16.0], obj=[0, 7.5, -38], lente=28, res=[1800, 1100], samples=96))
    if modo in ("todo", "frente"):
        cams.append(dict(nombre="zona_frente", pos=[0, 10, 62], obj=[0, 3.5, 32], lente=26, res=[1800, 1100], samples=96))
    if modo in ("todo", "juego"):
        cams.append(dict(nombre="zona_juego", pos=[0, 64, 46], obj=[0, 0, 2], lente=22, res=[1920, 1080], samples=64))
    if modo == "debug":
        cams.append(dict(nombre="zona_debug", pos=[44, 38, 62], obj=[-1, 2, -4], lente=26, res=[900, 550], samples=16))
        cams.append(dict(nombre="zona_debug2", pos=[0, 64, 46], obj=[0, 0, 2], lente=22, res=[960, 540], samples=16))
    E = dict(parts=parts, luces=L, camaras=cams, salida=f"{BASE}/zona/render", fondo="#1C140F", fondo_fuerza=0.35, neon=4.0, exposicion=0.0, samples=64)
    render("zona_" + modo, E)
