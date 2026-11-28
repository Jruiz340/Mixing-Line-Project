# Personajes con contexto humano de La Orquesta del Granero (estilo voxel de Parts como la novia, rig humanoide v2).
#  remigio_pajares : acomodador y taquillero veterano del granero (humano): boina, gafas redondas, mostacho blanco, chaleco de pana,
#                    brazalete de acomodador, picadora de entradas y unas tablillas de madera para marcar el aplauso.
#  lula_clavijas   : afinadora y luthier joven (humana, estilo de la novia): afro en dos moños, cinta con lupa de relojero,
#                    blusa lila, delantal mostaza con diapasones, falda verde y botines; diapasón gigante y llave de afinar.
import json, os, sys, math
import numpy as np
sys.path.insert(0, "/workspace/mixing-line-v4/golems/_gen")
from comun import R, euler
OUT = "/workspace/mixing-line-v5/minijuegos-ritmo/4-orquesta/personajes/modelo"

class Pj:
    def __init__(s, n, n_es): s.n, s.n_es, s.P = n, n_es, []
    def b(s, n, size, c, col, g, mat="Plastic", r=(0, 0, 0), **ex):
        assert not any(p["name"] == n for p in s.P), n
        d = dict(name=n, size=[round(float(v), 3) for v in size], center=[round(float(v), 3) for v in c], rot=[round(float(v), 2) for v in r],
                 color=col, material=mat, group=g); d.update(ex); s.P.append(d); return d
    def sim(s, n, size, c, col, g, mat="Plastic", r=(0, 0, 0), **ex):
        for L, k in (("L", -1), ("R", 1)):
            gg = g[:-1] + L if g.endswith("*") else g
            s.b(f"{n}_{L}", size, (c[0]*k, c[1], c[2]), col, gg, mat, r=(r[0], r[1]*k, r[2]*k), **ex)
    def guardar(s, piv, par, extra):
        os.makedirs(OUT, exist_ok=True)
        pts = []
        for p in s.P:
            q = np.array([[a, b, c] for a in (-1, 1) for b in (-1, 1) for c in (-1, 1)])*np.array(p["size"])/2
            pts += list((R(*p["rot"]) @ q.T).T + np.array(p["center"]))
        pts = np.array(pts); lo, hi = pts.min(0), pts.max(0)
        d = dict(nombre=s.n, nombre_es=s.n_es, rig=2, rideable=False, backHeight=0, totalSize=[round(float(v), 3) for v in hi - lo],
                 blocks=len(s.P), pivots=piv, parents=par, parts=s.P, zona="lobby", tipo="personaje")
        d.update(extra)
        json.dump(d, open(f"{OUT}/{s.n}.json", "w"), indent=1, ensure_ascii=False)
        print(s.n, len(s.P), "piezas", d["totalSize"], "min", lo.round(2))
        return d


# =====================================================================================  REMIGIO PAJARES (acomodador)
def remigio():
    M = Pj("remigio_pajares", "Remigio Pajares"); b = M.b
    PIEL, PIEL_O, PIEL_C, LAB = "#D9A98A", "#C4927A", "#E6BCA0", "#A86858"
    CANA, CANA2 = "#ECE8E0", "#D6D0C6"
    PANA, PANA2, CAM, CAM2 = "#6B4A2E", "#5A3D25", "#EDE6D6", "#D8CFBC"
    CHAL, CHAL2, PANT, PANT2 = "#3F5A44", "#34493A", "#5E4636", "#4C382B"
    BOTA, SUELA, LAT, LAT2, CERA, MAD, BOI = "#3A2618", "#1E140E", "#B48F55", "#CDAE72", "#7E2E25", "#8A6342", "#2C2A30"
    for L, x in (("L", -0.24), ("R", 0.24)):
        g = "leg" + L
        b(f"pantalon_{L}", (0.36, 0.78, 0.4), (x, 0.98, 0.02), PANT, g, "Fabric")
        for j in range(3): b(f"pana_{L}{j}", (0.03, 0.74, 0.41), (x - 0.1 + j*0.1, 0.98, 0.02), PANT2, g, "Fabric")
        b(f"zapato_{L}", (0.38, 0.3, 0.62), (x, 0.2, -0.08), BOTA, g, "Leather")
        b(f"suela_{L}", (0.4, 0.08, 0.66), (x, 0.04, -0.08), SUELA, g, "Leather")
        b(f"calcetin_{L}", (0.32, 0.1, 0.34), (x, 0.4, 0.02), CERA, g, "Fabric")
    g = "body"
    b("cadera", (0.84, 0.3, 0.52), (0, 1.48, 0.02), PANT, g, "Fabric")
    b("camisa", (0.8, 1.0, 0.5), (0, 2.08, 0), CAM, g, "Fabric")
    b("chaleco", (0.84, 0.86, 0.54), (0, 2.02, 0), CHAL, g, "Fabric")
    b("chaleco_abertura", (0.22, 0.86, 0.04), (0, 2.08, -0.27), CAM, g, "Fabric")
    for j in range(4): b(f"boton_{j}", (0.05, 0.05, 0.03), (0.13, 1.74 + j*0.16, -0.285), LAT, g, "Metal")
    for L, k in (("L", -1), ("R", 1)): b(f"solapa_{L}", (0.14, 0.34, 0.04), (k*0.16, 2.34, -0.28), CHAL2, g, "Fabric", r=(0, 0, -14*k))
    b("bolsillo_reloj", (0.18, 0.12, 0.03), (-0.24, 1.86, -0.28), CHAL2, g, "Fabric")
    b("leontina", (0.3, 0.03, 0.03), (-0.1, 1.88, -0.29), LAT2, g, "Metal", r=(0, 0, -12))
    b("insignia", (0.16, 0.16, 0.03), (-0.26, 2.28, -0.285), LAT2, g, "Metal", r=(0, 0, 45))
    b("cinto", (0.86, 0.1, 0.54), (0, 1.6, 0.02), "#2A1D16", g, "Leather")
    b("rollo_entradas", (0.22, 0.26, 0.26), (0.38, 1.5, -0.18), CERA, g, "SmoothPlastic")
    b("rollo_cinta", (0.08, 0.3, 0.2), (0.38, 1.36, -0.33), "#E8D6A8", g, "Fabric")
    b("cuello_camisa", (0.42, 0.1, 0.38), (0, 2.56, -0.02), CAM, g, "Fabric")
    b("corbata_cordon", (0.04, 0.3, 0.03), (0, 2.38, -0.28), "#1E1612", g, "Fabric")
    b("corbata_pasador", (0.1, 0.07, 0.04), (0, 2.46, -0.29), LAT2, g, "Metal")
    b("cuello", (0.3, 0.12, 0.28), (0, 2.64, 0), PIEL_O, g)
    for L, k in (("L", -1), ("R", 1)):
        g = "arm" + L; x = 0.55*k
        b(f"hombro_{L}", (0.3, 0.26, 0.34), (x, 2.44, 0), CAM, g, "Fabric")
        b(f"manga_{L}", (0.28, 0.42, 0.32), (x, 2.14, 0), CAM, g, "Fabric")
        b(f"remango_{L}", (0.3, 0.12, 0.34), (x, 1.9, 0), CAM2, g, "Fabric")
        b(f"antebrazo_{L}", (0.24, 0.36, 0.26), (x, 1.66, 0), PIEL, g)
        b(f"mano_{L}", (0.24, 0.22, 0.26), (x, 1.4, -0.02), PIEL_O, g)
    b("brazalete", (0.3, 0.16, 0.34), (-0.55, 2.16, 0), CERA, "armL", "Fabric")
    b("brazalete_nota", (0.03, 0.1, 0.1), (-0.705, 2.16, 0), LAT2, "armL", "Metal", r=(45, 0, 0))
    # picadora de entradas (mano derecha)
    g = "armR"; hx, hy, hz = 0.55, 1.38, -0.18
    b("picadora_mango", (0.08, 0.06, 0.4), (hx, hy, hz), "#2A2826", g, "Metal")
    b("picadora_mango2", (0.08, 0.06, 0.36), (hx, hy + 0.1, hz - 0.02), "#2A2826", g, "Metal", r=(-12, 0, 0))
    b("picadora_boca", (0.12, 0.18, 0.1), (hx, hy + 0.05, hz - 0.24), LAT, g, "Metal")
    # tablillas de aplauso (mano izquierda): dos palas de madera unidas por un cordel
    g = "armL"; tx, ty, tz = -0.55, 1.34, -0.2
    b("tablilla_1", (0.06, 0.5, 0.16), (tx - 0.04, ty + 0.06, tz - 0.12), MAD, g, "Wood", r=(-25, 0, 6))
    b("tablilla_2", (0.06, 0.5, 0.16), (tx + 0.05, ty + 0.06, tz - 0.12), "#7A5638", g, "Wood", r=(-25, 0, -6))
    b("tablilla_cordel", (0.14, 0.04, 0.04), (tx, ty - 0.14, tz - 0.02), CERA, g, "Fabric")
    # cabeza: cara sonrosada, gafas redondas, mostacho blanco de manillar, boina
    g = "head"; yh = 3.06
    b("cabeza", (0.76, 0.78, 0.74), (0, yh, 0), PIEL, g)
    b("mandibula", (0.7, 0.16, 0.68), (0, yh - 0.43, 0.0), PIEL_O, g)
    b("nariz", (0.18, 0.22, 0.16), (0, yh - 0.06, -0.42), PIEL_O, g)
    b("nariz_punta", (0.14, 0.1, 0.06), (0, yh - 0.14, -0.5), "#D69482", g)
    for L, k in (("L", -1), ("R", 1)):
        b(f"ojo_{L}", (0.08, 0.08, 0.03), (k*0.17, yh + 0.06, -0.39), "#2A1D16", g)
        b(f"gafa_aro_{L}", (0.22, 0.22, 0.03), (k*0.17, yh + 0.06, -0.405), LAT, g, "Metal")
        b(f"gafa_cristal_{L}", (0.16, 0.16, 0.02), (k*0.17, yh + 0.06, -0.42), "#CFE0E0", g, "Glass", transparency=0.55)
        b(f"gafa_patilla_{L}", (0.02, 0.03, 0.4), (k*0.39, yh + 0.08, -0.2), LAT, g, "Metal")
        b(f"ceja_{L}", (0.22, 0.08, 0.05), (k*0.18, yh + 0.22, -0.39), CANA, g, "Fabric", r=(0, 0, -12*k))
        b(f"mejilla_{L}", (0.14, 0.1, 0.02), (k*0.25, yh - 0.12, -0.38), "#E08C7A", g)
        b(f"oreja_{L}", (0.06, 0.24, 0.14), (k*0.4, yh, 0.02), PIEL_O, g)
        b(f"patilla_{L}", (0.08, 0.26, 0.14), (k*0.4, yh + 0.1, -0.1), CANA2, g, "Fabric")
        b(f"mostacho_punta_{L}", (0.2, 0.08, 0.08), (k*0.26, yh - 0.2, -0.43), CANA, g, "Fabric", r=(0, 0, -28*k))
    b("gafa_puente", (0.1, 0.03, 0.03), (0, yh + 0.07, -0.41), LAT, g, "Metal")
    b("mostacho", (0.4, 0.12, 0.1), (0, yh - 0.22, -0.43), CANA, g, "Fabric")
    b("boca", (0.2, 0.04, 0.03), (0, yh - 0.31, -0.375), LAB, g)
    b("arruga_frente", (0.3, 0.02, 0.02), (0, yh + 0.3, -0.375), PIEL_O, g)
    g = "hair"
    b("pelo_nuca", (0.78, 0.3, 0.26), (0, yh + 0.0, 0.3), CANA2, g, "Fabric")
    b("boina", (0.9, 0.16, 0.86), (-0.04, yh + 0.42, 0.0), BOI, g, "Fabric", r=(0, 0, 6))
    b("boina_copa", (0.8, 0.12, 0.78), (-0.06, yh + 0.52, 0.02), BOI, g, "Fabric", r=(0, 0, 6))
    b("boina_rabito", (0.04, 0.1, 0.04), (-0.06, yh + 0.62, 0.02), BOI, g, "Fabric")
    b("boina_cinta", (0.84, 0.05, 0.8), (-0.03, yh + 0.35, 0.0), "#1A181E", g, "Leather", r=(0, 0, 6))
    piv = {"body": [0, 1.42, 0], "legL": [-0.24, 1.42, 0], "legR": [0.24, 1.42, 0], "armL": [-0.55, 2.48, 0], "armR": [0.55, 2.48, 0],
           "head": [0, 2.66, 0], "hair": [0, yh + 0.4, 0.05]}
    par = {"body": "Raiz", "legL": "body", "legR": "body", "armL": "body", "armR": "body", "head": "body", "hair": "head"}
    return M.guardar(piv, par, dict(arquetipo="humanoide", oficio="acomodador y taquillero del granero; dirige el aplauso del público",
        personalidad="abuelo serio de boina que presume de no emocionarse nunca, pero es el primero en levantarse a aplaudir; cuenta todo (entradas, aplausos, balas de paja), tararea fuera de tiempo y llama a todo el mundo «maestro»",
        silueta="anciano alto y delgado con boina negra, gafas redondas de latón, mostacho blanco de manillar, camisa remangada, chaleco verde botella con leontina, pantalón de pana, brazalete granate de acomodador, rollo de entradas al cinto, picadora y tablillas de aplauso"))

# =====================================================================================  LULA CLAVIJAS (afinadora)
def lula():
    M = Pj("lula_clavijas", "Lula Clavijas"); b = M.b
    PIEL, PIEL_O, PIEL_C, LAB = "#8A5A3C", "#764C32", "#9C6A4A", "#6A3A2C"
    PELO, PELO2 = "#1E1612", "#2C201A"
    BLU, BLU2, DEL, DEL2 = "#A58FC0", "#8E78AA", "#D9A441", "#C08E33"
    FAL, FAL2, MED, BOT, SUELA = "#4E7A68", "#416658", "#3A3036", "#6A4430", "#2A1A12"
    LAT, LAT2, CERA, MAD, PERG = "#B48F55", "#CDAE72", "#7E2E25", "#8A6342", "#E3D3B0"
    for L, x in (("L", -0.2), ("R", 0.2)):
        g = "leg" + L
        b(f"media_{L}", (0.28, 0.6, 0.3), (x, 0.82, 0.02), MED, g, "Fabric")
        b(f"botin_{L}", (0.32, 0.36, 0.48), (x, 0.24, -0.06), BOT, g, "Leather")
        b(f"botin_vuelta_{L}", (0.34, 0.08, 0.34), (x, 0.42, 0.02), "#8A5A3E", g, "Leather")
        b(f"suela_{L}", (0.34, 0.08, 0.52), (x, 0.04, -0.06), SUELA, g, "Leather")
        b(f"botin_cordon_{L}", (0.12, 0.16, 0.03), (x, 0.3, -0.31), PERG, g, "Fabric")
    g = "body"
    b("falda", (0.78, 0.46, 0.56), (0, 1.22, 0.02), FAL, g, "Fabric")
    b("falda_vuelo", (0.86, 0.12, 0.62), (0, 1.02, 0.02), FAL2, g, "Fabric")
    b("blusa", (0.7, 0.78, 0.44), (0, 1.8, 0), BLU, g, "Fabric")
    b("blusa_cuello", (0.4, 0.1, 0.36), (0, 2.2, -0.02), BLU2, g, "Fabric")
    for L, k in (("L", -1), ("R", 1)): b(f"cuello_pico_{L}", (0.14, 0.1, 0.04), (k*0.09, 2.15, -0.23), "#F0E8DA", g, "Fabric", r=(0, 0, 20*k))
    b("delantal", (0.6, 0.98, 0.05), (0, 1.5, -0.26), DEL, g, "Fabric")
    b("delantal_bolsillo", (0.46, 0.22, 0.04), (0, 1.32, -0.3), DEL2, g, "Fabric")
    for j in range(3): b(f"diapasoncito_{j}", (0.03, 0.2, 0.03), (-0.12 + j*0.12, 1.47, -0.31), LAT2, g, "Metal")
    b("delantal_lazo", (0.7, 0.08, 0.5), (0, 1.48, 0.02), DEL2, g, "Fabric")
    b("delantal_lazo_nudo", (0.16, 0.14, 0.06), (0, 1.48, 0.27), DEL2, g, "Fabric")
    for L, k in (("L", -1), ("R", 1)): b(f"tirante_{L}", (0.08, 0.5, 0.04), (k*0.24, 2.0, -0.25), DEL, g, "Fabric")
    b("lapiz_bolsillo", (0.03, 0.16, 0.03), (0.15, 1.46, -0.31), "#C9A23A", g, "Wood")
    b("cuello", (0.24, 0.12, 0.24), (0, 2.26, 0), PIEL_O, g)
    for L, k in (("L", -1), ("R", 1)):
        g = "arm" + L; x = 0.47*k
        b(f"hombro_{L}", (0.28, 0.24, 0.3), (x, 2.08, 0), BLU, g, "Fabric")
        b(f"manga_{L}", (0.3, 0.3, 0.32), (x, 1.84, 0), BLU, g, "Fabric")
        b(f"puno_{L}", (0.26, 0.08, 0.28), (x, 1.66, 0), BLU2, g, "Fabric")
        b(f"antebrazo_{L}", (0.2, 0.3, 0.22), (x, 1.48, 0), PIEL, g)
        b(f"mano_{L}", (0.2, 0.2, 0.22), (x, 1.24, -0.02), PIEL_O, g)
        b(f"pulsera_{L}", (0.22, 0.05, 0.24), (x, 1.36, 0), LAT2, g, "Metal")
    # diapasón gigante (mano derecha)
    g = "armR"; hx, hy, hz = 0.47, 1.24, -0.14
    b("diapason_mango", (0.07, 0.36, 0.07), (hx, hy + 0.08, hz), LAT2, g, "Metal")
    b("diapason_puente", (0.22, 0.07, 0.07), (hx, hy + 0.28, hz), LAT2, g, "Metal")
    for j, s in (("L", -1), ("R", 1)): b(f"diapason_punta_{j}", (0.05, 0.6, 0.05), (hx + s*0.09, hy + 0.6, hz), LAT2, g, "Metal")
    # llave de afinar en T (mano izquierda)
    g = "armL"; tx, ty, tz = -0.47, 1.22, -0.18
    b("llave_barra", (0.32, 0.06, 0.06), (tx, ty, tz), "#4A4642", g, "Metal")
    b("llave_vastago", (0.06, 0.06, 0.36), (tx, ty, tz - 0.2), "#4A4642", g, "Metal")
    b("llave_boca", (0.1, 0.1, 0.1), (tx, ty, tz - 0.4), LAT, g, "Metal")
    # cabeza: cara redonda y alegre, pecas, pendientes de corchea
    g = "head"; yh = 2.62
    b("cabeza", (0.74, 0.72, 0.7), (0, yh, 0), PIEL, g)
    b("mandibula", (0.66, 0.14, 0.64), (0, yh - 0.4, 0.0), PIEL_O, g)
    b("nariz", (0.14, 0.12, 0.1), (0, yh - 0.06, -0.38), PIEL_C, g)
    for L, k in (("L", -1), ("R", 1)):
        b(f"ojo_{L}", (0.12, 0.13, 0.03), (k*0.17, yh + 0.04, -0.36), "#1A120E", g)
        b(f"ojo_brillo_{L}", (0.04, 0.04, 0.02), (k*0.17 + 0.03, yh + 0.08, -0.375), "#FFFFFF", g)
        b(f"pestana_{L}", (0.14, 0.03, 0.03), (k*0.19, yh + 0.12, -0.365), PELO, g, r=(0, 0, -10*k))
        b(f"ceja_{L}", (0.18, 0.05, 0.04), (k*0.17, yh + 0.2, -0.36), PELO, g, r=(0, 0, 8*k))
        b(f"mejilla_{L}", (0.14, 0.08, 0.02), (k*0.23, yh - 0.1, -0.355), "#A8604A", g)
        for j in range(2): b(f"peca_{L}{j}", (0.03, 0.03, 0.02), (k*(0.2 + j*0.06), yh - 0.04 - j*0.03, -0.358), "#5E3A28", g)
        b(f"oreja_{L}", (0.06, 0.2, 0.12), (k*0.38, yh, 0.02), PIEL_O, g)
        b(f"pendiente_{L}", (0.04, 0.12, 0.04), (k*0.4, yh - 0.17, 0.0), LAT2, g, "Metal")
        b(f"pendiente_bola_{L}", (0.07, 0.06, 0.07), (k*0.4, yh - 0.24, -0.02), LAT2, g, "Metal")
    b("boca", (0.22, 0.05, 0.03), (0, yh - 0.24, -0.355), LAB, g)
    b("sonrisa_L", (0.05, 0.04, 0.03), (-0.13, yh - 0.21, -0.355), LAB, g, r=(0, 0, 25))
    b("sonrisa_R", (0.05, 0.04, 0.03), (0.13, yh - 0.21, -0.355), LAB, g, r=(0, 0, -25))
    b("dientes", (0.14, 0.03, 0.02), (0, yh - 0.25, -0.36), "#F4EEE4", g)
    # pelo (hair): afro en dos moños altos + flequillo rizado + cinta con lupa de relojero
    g = "hair"
    b("pelo_base", (0.82, 0.34, 0.78), (0, yh + 0.32, 0.04), PELO, g, "Fabric")
    b("pelo_nuca", (0.8, 0.5, 0.3), (0, yh + 0.06, 0.3), PELO2, g, "Fabric")
    for L, k in (("L", -1), ("R", 1)):
        b(f"mono_{L}", (0.56, 0.54, 0.56), (k*0.34, yh + 0.66, 0.06), PELO, g, "Fabric")
        b(f"mono_rizo_{L}", (0.42, 0.42, 0.42), (k*0.42, yh + 0.82, 0.0), PELO2, g, "Fabric", r=(0, 45, 0))
        b(f"mono_lazo_{L}", (0.4, 0.08, 0.4), (k*0.3, yh + 0.42, 0.06), CERA, g, "Fabric")
        b(f"sien_{L}", (0.1, 0.3, 0.44), (k*0.4, yh + 0.12, 0.08), PELO, g, "Fabric")
    for j in range(4): b(f"flequillo_{j}", (0.16, 0.12, 0.12), (-0.24 + j*0.16, yh + 0.3, -0.34), PELO2, g, "Fabric", r=(0, 45, 0))
    b("cinta", (0.84, 0.08, 0.82), (0, yh + 0.22, 0.03), CERA, g, "Fabric")
    b("lupa_aro", (0.2, 0.2, 0.12), (0.22, yh + 0.26, -0.42), LAT, g, "Metal")
    b("lupa_cristal", (0.14, 0.14, 0.04), (0.22, yh + 0.26, -0.49), "#CFE0E0", g, "Glass", transparency=0.45)
    b("lapiz_oreja", (0.03, 0.03, 0.34), (-0.42, yh + 0.12, -0.05), "#C9A23A", g, "Wood", r=(0, 0, -30))
    piv = {"body": [0, 1.1, 0], "legL": [-0.2, 1.1, 0], "legR": [0.2, 1.1, 0], "armL": [-0.47, 2.1, 0], "armR": [0.47, 2.1, 0],
           "head": [0, 2.26, 0], "hair": [0, yh + 0.4, 0.05]}
    par = {"body": "Raiz", "legL": "body", "legR": "body", "armL": "body", "armR": "body", "head": "body", "hair": "head"}
    return M.guardar(piv, par, dict(arquetipo="humanoide", oficio="afinadora y luthier de la orquesta",
        personalidad="alegre, perfeccionista y parlanchina: oye una cuerda desafinada a veinte pasos, tararea «laaa» a 440 para calmar a los músicos nerviosos y habla de frecuencias como quien habla de golosinas; se pone colorada cuando la aplauden a ella",
        silueta="chica joven de piel morena con afro en dos moños altos y lazos granates, cinta con lupa de relojero, pecas, blusa lila con cuello blanco, delantal mostaza con diapasones en el bolsillo, falda verde, medias oscuras y botines; diapasón gigante en una mano y llave de afinar en la otra"))

if __name__ == "__main__":
    remigio(); lula()
