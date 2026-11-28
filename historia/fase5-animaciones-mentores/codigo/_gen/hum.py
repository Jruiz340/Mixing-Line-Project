# Base humana vóxel para los mentores (Fase 3): piernas, torso, cabeza con cara y brazos colgando. Cada personaje añade su vestuario.
import math
from sl import *

def hum(M, ll=1.9, tw=1.7, th=2.2, td=1.0, hw=1.35, hh=1.4, hd=1.15, aw=0.5, al=2.0, lw=0.55, skin="#C69A74", shirt="#6E6258", pants="#3A3430",
        boot="#2A1D14", sleeve=None, mano=None, brazos=True, piernas=True, ceja="#3A2F2A", ojo="#2A2018", mat="Fabric", ojo_w=0.28, ojo_h=0.13,
        cuello=True, torso=True, hand_scale=1.0, mejilla=True, sep=0.27):
    sleeve = sleeve or shirt; mano = mano or skin
    K = {}
    if piernas:
        for L, s in (("L", -1), ("R", 1)):
            g = "leg" + L; lx = lw*0.62
            M.b(f"pierna_{L}", (lw, ll - 0.35, lw), (lx*s, (ll + 0.35)/2, 0), pants, g, mat)
            M.b(f"bota_{L}", (lw + 0.12, 0.5, lw + 0.55), (lx*s, 0.25, -0.22), boot, g, "Leather")
            M.b(f"bota_suela_{L}", (lw + 0.14, 0.1, lw + 0.6), (lx*s, 0.05, -0.22), "#1C130C", g, "Leather")
    if torso:
        M.b("cadera", (tw*0.96, 0.55, td*0.96), (0, ll + 0.1, 0), pants, "body", mat)
        M.b("torso", (tw, th, td), (0, ll + th/2 + 0.05, 0), shirt, "body", mat)
    ny = ll + th + 0.05
    if cuello: M.b("cuello", (0.55, 0.4, 0.55), (0, ny + 0.1, -0.02), skin, "head", mat)
    cy = ny + 0.2 + hh/2
    M.b("cara", (hw, hh, hd), (0, cy, 0), skin, "head", mat)
    zf = -hd/2
    M.b("nariz", (0.22, 0.34, 0.28), (0, cy - 0.05*hh, zf - 0.1), skin, "head", mat)
    for L, s in (("L", -1), ("R", 1)):
        x = hw*sep*s; ey = cy + 0.12*hh
        M.b(f"esclera_{L}", (ojo_w, ojo_h, 0.05), (x, ey, zf - 0.005), "#EDE6D8", "head", "SmoothPlastic")
        M.b(f"ojo_{L}", (ojo_w*0.5, ojo_h*1.05, 0.05), (x + 0.02*s*-1, ey, zf - 0.04), ojo, "head", "SmoothPlastic")
        M.b(f"ceja_{L}", (ojo_w*1.4, 0.09, 0.09), (x, ey + 0.2, zf - 0.04), ceja, "head", "Plastic", r=(0, 0, 8*s))
        M.b(f"oreja_{L}", (0.12, hh*0.3, 0.3), (s*(hw/2 + 0.05), cy - 0.05, 0.05), skin, "head", mat)
    M.b("boca", (hw*0.3, 0.06, 0.04), (0, cy - 0.3*hh, zf - 0.015), "#5A2E2A", "head")
    K.update(ll=ll, sh=ll + th - 0.35, ny=ny, cy=cy, zf=zf, top=cy + hh/2, xs=tw/2 + aw/2 + 0.02, hw=hw, hh=hh, th=th, tw=tw, td=td)
    if brazos:
        for L, s in (("L", -1), ("R", 1)):
            g = "arm" + L; xs = K["xs"]; sh = K["sh"]
            M.b(f"manga_{L}", (aw, al*0.62, aw), (xs*s, sh - al*0.31 + 0.2, 0), sleeve, g, mat)
            M.b(f"antebrazo_{L}", (aw*0.88, al*0.4, aw*0.88), (xs*s, sh - al*0.62 - al*0.1, 0), mano if mano != skin else skin, g, mat)
            hs = hand_scale
            M.b(f"mano_{L}", (aw*0.95*hs, 0.5*hs, aw*1.05*hs), (xs*s, sh - al - 0.0, -0.02), mano, g, mat)
    return K

def pivs(K, **extra):
    d = {"body": (0, K["ll"], 0), "legL": (-0.34, K["ll"] - 0.05, 0), "legR": (0.34, K["ll"] - 0.05, 0), "head": (0, K["ny"], 0),
         "armL": (-K["xs"], K["sh"] + 0.2, 0), "armR": (K["xs"], K["sh"] + 0.2, 0)}
    d.update(extra); return d
