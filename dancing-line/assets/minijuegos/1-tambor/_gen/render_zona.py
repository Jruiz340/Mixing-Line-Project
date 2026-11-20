import sys; sys.path.insert(0, "/workspace/mixing-line-v5/minijuegos-ritmo/1-tambor/_gen")
from escenas import *
Z = zona()
parts = list(Z["parts"])
# entorno de cueva subterránea: suelo de piedra alrededor y paredes de roca lejanas (solo para el render)
parts.append(dict(name="env_suelo", shape="Block", size=[140, 0.2, 140], center=[0, -0.1, 0], rot=[0, 0, 0], color="#3B332C", material="Slate"))
parts.append(dict(name="env_pared", shape="Block", size=[140, 60, 2], center=[0, 30, -46], rot=[0, 0, 0], color="#2E2620", material="Slate"))
L = luces_zona(Z)
L += [dict(tipo="area", pos=[-30, 40, 40], obj=[0, 0, -5], energia=30000, color="#FFE2C0", tam=30),      # llave cálida
      dict(tipo="area", pos=[35, 22, 18], obj=[0, 2, -5], energia=9000, color="#FFD2A6", tam=25),       # relleno cálido
      dict(tipo="area", pos=[0, 30, -40], obj=[0, 4, -6], energia=30000, color="#FFC890", tam=20),       # contraluz
      dict(tipo="foco", pos=[6, 16, 6], obj=[0, 3.8, -3.6], energia=26000, color="#FFE8C8", angulo=26, blend=0.5, radio=0.8),   # tambor jugador
      dict(tipo="foco", pos=[-6, 17, 0], obj=[0, 4.2, -9.5], energia=30000, color="#FFE0B8", angulo=26, blend=0.5, radio=0.8),  # tambor maestro
      dict(tipo="foco", pos=[0, 22, 10], obj=[0, 2, -5], energia=14000, color="#FFDDB0", angulo=55, blend=0.7, radio=1.0)]      # baño del escenario
modo = sys.argv[1] if len(sys.argv) > 1 else "todo"
cams = []
if modo in ("todo", "heroe"):
    cams.append(dict(nombre="zona_heroe", pos=[5, 15.5, 15], obj=[-0.5, 3.0, -7.5], lente=30, res=[1800, 1100], samples=96))
if modo in ("todo", "plano"):
    cams.append(dict(nombre="zona_plano", pos=[0, 120, 0.01], obj=[0, 0, 0], orto=50, res=[1400, 1400], samples=48))
if modo in ("todo", "tambores"):
    cams.append(dict(nombre="zona_tambores", pos=[7.5, 7.5, 5.5], obj=[0, 3.6, -6.5], lente=32, res=[1800, 1100], samples=96))
if modo == "debug":
    cams.append(dict(nombre="zona_debug", pos=[9, 8, 5], obj=[0, 3, -7], lente=35, res=[1000, 700], samples=24))
    cams.append(dict(nombre="zona_debug2", pos=[0, 40, 0.01], obj=[0, 0, -4], orto=20, res=[800, 800], samples=16))
if modo in ("todo", "frente"):
    cams.append(dict(nombre="zona_frente", pos=[0, 14.5, 33], obj=[0, 3.5, -7], lente=30, res=[1800, 1100], samples=96))
E = dict(parts=parts, luces=L, camaras=cams, salida=f"{BASE}/zona/render", fondo="#1C140F", fondo_fuerza=0.35, neon=4.0, exposicion=0.0, samples=64)
render("zona_" + modo, E)
