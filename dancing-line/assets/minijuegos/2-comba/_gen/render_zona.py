import sys; sys.path.insert(0, "/workspace/mixing-line-v5/minijuegos-ritmo/2-comba/_gen")
from escenas import *
Z = zona()
parts = list(Z["parts"])
parts.append(dict(name="env_suelo", shape="Block", size=[140, 0.2, 140], center=[0, -0.1, 0], rot=[0, 0, 0], color="#3B332C", material="Slate"))
parts.append(dict(name="env_pared", shape="Block", size=[140, 60, 2], center=[0, 30, -46], rot=[0, 0, 0], color="#2E2620", material="Slate"))
L = luces_zona(Z)
L += [dict(tipo="area", pos=[-30, 40, 40], obj=[0, 0, -1], energia=30000, color="#FFE2C0", tam=30),
      dict(tipo="area", pos=[35, 22, 18], obj=[0, 2, -1], energia=9000, color="#FFD2A6", tam=25),
      dict(tipo="area", pos=[0, 30, -40], obj=[0, 4, -2], energia=30000, color="#FFC890", tam=20),
      dict(tipo="foco", pos=[0, 22, 12], obj=[0, 1.2, -1], energia=22000, color="#FFE6C4", angulo=40, blend=0.6, radio=1.0),      # saltadores
      dict(tipo="foco", pos=[-6, 18, 6], obj=[13.2, 5, -1], energia=16000, color="#FFE0B8", angulo=22, blend=0.5, radio=0.8),     # golem der
      dict(tipo="foco", pos=[6, 18, 6], obj=[-13.2, 5, -1], energia=16000, color="#FFE0B8", angulo=22, blend=0.5, radio=0.8),     # golem izq
      dict(tipo="foco", pos=[0, 20, 6], obj=[0, 6, -17.4], energia=12000, color="#FFDDB0", angulo=26, blend=0.6, radio=0.8),      # marcador
      dict(tipo="foco", pos=[0, 26, 4], obj=[0, 1, -1], energia=14000, color="#FFDDB0", angulo=62, blend=0.7, radio=1.0)]         # baño
modo = sys.argv[1] if len(sys.argv) > 1 else "todo"
cams = []
if modo in ("todo", "heroe"):
    cams.append(dict(nombre="zona_heroe", pos=[24, 21, 33], obj=[-1, 3.0, -3], lente=26, res=[1800, 1100], samples=96))
if modo in ("todo", "plano"):
    cams.append(dict(nombre="zona_plano", pos=[0, 120, 0.01], obj=[0, 0, 0], orto=46, res=[1400, 1400], samples=48))
if modo in ("todo", "detalle"):
    cams.append(dict(nombre="zona_detalle", pos=[-2.5, 6.0, 4.0], obj=[-9.5, 4.2, -12.5], lente=30, res=[1800, 1100], samples=96))
if modo in ("todo", "frente"):
    cams.append(dict(nombre="zona_frente", pos=[0, 12.5, 21.0], obj=[0, 3.4, -2.0], lente=24, res=[1800, 1100], samples=96))
if modo == "debug":
    cams.append(dict(nombre="zona_debug", pos=[17, 17, 25], obj=[-1, 2.5, -3], lente=28, res=[900, 550], samples=16))
E = dict(parts=parts, luces=L, camaras=cams, salida=f"{BASE}/zona/render", fondo="#1C140F", fondo_fuerza=0.35, neon=4.0, exposicion=0.0, samples=64)
render("zona_" + modo, E)
