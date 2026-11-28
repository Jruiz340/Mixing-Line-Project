import sys, json; sys.path.insert(0, "/workspace/mixing-line-v5/minijuegos-ritmo/4-orquesta/_gen")
from escenas import *
# vista rápida de un modelo en reposo: python3 vista_rapida.py ruta.json nombre_salida
d = json.load(open(sys.argv[1])); H = d["totalSize"][1]
parts = [dict(p, shape="Block") for p in d["parts"]]
L = [dict(tipo="area", pos=[-6*H/5, 8*H/5, -9*H/5], obj=[0, H/2, 0], energia=900*H*H/25, color="#FFE8D0", tam=3*H/5),
     dict(tipo="area", pos=[7*H/5, 4*H/5, -4*H/5], obj=[0, H/2, 0], energia=300*H*H/25, color="#D8E2F0", tam=4*H/5),
     dict(tipo="area", pos=[2*H/5, 6*H/5, 8*H/5], obj=[0, H/2, 0], energia=500*H*H/25, color="#FFD8B0", tam=3*H/5)]
c = [dict(nombre=sys.argv[2] + "_34", pos=[-0.8*3*H, 0.55*H + 0.4*3*H, -0.95*3*H], obj=[0, H*0.5, 0], orto=H*1.25, res=[800, 900]),
     dict(nombre=sys.argv[2] + "_lado", pos=[3*H, H*0.5, 0], obj=[0, H*0.5, 0], orto=H*1.15, res=[800, 900])]
E = dict(parts=parts, luces=L, camaras=c, salida=f"{BASE}/_tmp/vistas", transparente=True, samples=24, neon=2.0, fondo="#808080", fondo_fuerza=0.6)
render("vr_" + sys.argv[2], E)
