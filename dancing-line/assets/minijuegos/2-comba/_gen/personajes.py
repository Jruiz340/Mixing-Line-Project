# Personajes con contexto humano de La Comba de los Golems (estilo voxel de Parts como la novia, rig humanoide v2).
#  pita_cuentasaltos : liebre árbitra y cronometradora: visera de contable, chaleco oliva, silbato de latón, cronómetro y tablilla.
#  tito_cordel       : joven cordelero y animador (humano): afro con gorra plana, jersey de rayas, tirantes, rollo de cuerda en bandolera, matraca.
import json, os, sys, math
import numpy as np
sys.path.insert(0, "/workspace/mixing-line-v4/golems/_gen")
from comun import R, euler
OUT = "/workspace/mixing-line-v5/minijuegos-ritmo/2-comba/personajes/modelo"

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

# =====================================================================================  DOÑA PITA CUENTASALTOS (liebre)
def pita():
    M = Pj("pita_cuentasaltos", "Doña Pita Cuentasaltos"); b = M.b; sim = M.sim
    PEL, PEL_O, PEL_C, CREMA = "#B08E6A", "#97765A", "#C4A27E", "#E6D6BC"
    NARIZ, OJO = "#B9776E", "#2A1D16"
    CHA, CHA_O, CAM, CAM_O = "#4C5A3A", "#3E4A30", "#E2D6BE", "#CDBFA4"
    PAN, PAN_O, MED, MED2 = "#5A4632", "#4A3928", "#E2D6BE", "#7E2E25"
    BOTA, SUELA, LAT, LAT2, CERA = "#3A2A20", "#221812", "#B48F55", "#CDAE72", "#7E2E25"
    VIS, VIS_B = "#52704C", "#3E5A3A"
    # piernas: bombacho corto, medias de rayas, botas largas de liebre
    for L, x in (("L", -0.27), ("R", 0.27)):
        g = "leg" + L; k = -1 if L == "L" else 1
        b(f"bombacho_{L}", (0.42, 0.42, 0.46), (x, 1.02, 0.02), PAN, g, "Fabric")
        b(f"bombacho_vuelta_{L}", (0.44, 0.08, 0.48), (x, 0.8, 0.02), PAN_O, g, "Fabric")
        for j in range(3):
            b(f"media_{L}{j}", (0.3, 0.14, 0.32), (x, 0.69 - j*0.14, 0.02), (MED, MED2)[j % 2], g, "Fabric")
        b(f"bota_{L}", (0.36, 0.3, 0.86), (x, 0.17, -0.18), BOTA, g, "Leather")
        b(f"bota_punta_{L}", (0.3, 0.16, 0.2), (x, 0.1, -0.68), BOTA, g, "Leather")
        b(f"suela_{L}", (0.38, 0.06, 0.94), (x, 0.03, -0.2), SUELA, g, "Leather")
        b(f"cordon_{L}", (0.2, 0.04, 0.3), (x, 0.33, -0.32), CAM, g, "Fabric")
    g = "body"
    b("cadera", (0.86, 0.3, 0.6), (0, 1.27, 0.02), PAN, g, "Fabric")
    b("cola", (0.3, 0.3, 0.26), (0, 1.32, 0.42), CREMA, g, "Fabric")
    b("camisa", (0.82, 0.92, 0.54), (0, 1.86, 0), CAM, g, "Fabric")
    b("chaleco_espalda", (0.88, 0.95, 0.12), (0, 1.84, 0.24), CHA, g, "Fabric")
    for L, k in (("L", -1), ("R", 1)):
        b(f"chaleco_{L}", (0.3, 0.95, 0.56), (k*0.3, 1.84, 0), CHA, g, "Fabric")
        b(f"chaleco_ribete_{L}", (0.05, 0.95, 0.04), (k*0.15, 1.84, -0.29), LAT, g, "Fabric")
        b(f"chaleco_bolsillo_{L}", (0.2, 0.14, 0.04), (k*0.3, 1.56, -0.3), CHA_O, g, "Fabric")
    b("chaleco_bajo_L", (0.22, 0.16, 0.05), (-0.16, 1.32, -0.29), CHA_O, g, "Fabric", r=(0, 0, 20))
    b("chaleco_bajo_R", (0.22, 0.16, 0.05), (0.16, 1.32, -0.29), CHA_O, g, "Fabric", r=(0, 0, -20))
    for i, y in enumerate((1.52, 1.72, 1.92)):
        b(f"boton_{i+1}", (0.07, 0.07, 0.04), (0.19, y, -0.31), LAT2, g, "Metal")
    b("leontina", (0.3, 0.03, 0.03), (-0.2, 1.6, -0.31), LAT2, g, "Metal", r=(0, 0, 18))
    b("pechera", (0.3, 0.4, 0.04), (0, 2.08, -0.29), CREMA, g, "Fabric")
    b("cuello_camisa", (0.48, 0.12, 0.42), (0, 2.34, -0.02), CAM_O, g, "Fabric")
    b("cuello", (0.32, 0.18, 0.3), (0, 2.42, 0), PEL, g)
    # silbato de latón colgado de un cordón granate
    b("silbato_cordon_L", (0.04, 0.5, 0.04), (-0.12, 2.12, -0.3), CERA, g, "Fabric", r=(0, 0, 22))
    b("silbato_cordon_R", (0.04, 0.5, 0.04), (0.12, 2.12, -0.3), CERA, g, "Fabric", r=(0, 0, -22))
    b("silbato", (0.2, 0.12, 0.24), (0, 1.88, -0.34), LAT2, g, "Metal")
    b("silbato_boquilla", (0.08, 0.06, 0.14), (0, 1.9, -0.5), LAT, g, "Metal")
    b("silbato_bola", (0.08, 0.08, 0.06), (0, 1.88, -0.47), CERA, g, "SmoothPlastic")
    # brazos: camisa remangada, ligas de manga, brazalete de árbitra (izq)
    for L, k in (("L", -1), ("R", 1)):
        g = "arm" + L; x = 0.55*k
        b(f"manga_{L}", (0.28, 0.6, 0.32), (x, 2.0, 0), CAM, g, "Fabric")
        b(f"liga_{L}", (0.3, 0.07, 0.34), (x, 2.04, 0), CERA, g, "Fabric")
        b(f"remango_{L}", (0.3, 0.12, 0.34), (x, 1.68, 0), CAM_O, g, "Fabric")
        b(f"antebrazo_{L}", (0.22, 0.3, 0.26), (x, 1.47, 0), PEL, g)
        b(f"mano_{L}", (0.24, 0.22, 0.26), (x, 1.24, -0.02), PEL_C, g)
    b("brazalete", (0.32, 0.16, 0.36), (-0.55, 2.24, 0), CERA, "armL", "Fabric")
    b("brazalete_chapa", (0.04, 0.12, 0.12), (-0.72, 2.24, 0), LAT2, "armL", "Metal")
    # cronómetro (mano derecha)
    g = "armR"; hx, hy, hz = 0.55, 1.18, -0.2
    b("crono", (0.1, 0.36, 0.36), (hx, hy, hz), LAT, g, "Metal")
    b("crono_oct", (0.1, 0.36, 0.36), (hx, hy, hz), LAT, g, "Metal", r=(45, 0, 0))
    b("crono_esfera", (0.02, 0.28, 0.28), (hx - 0.06, hy, hz), CREMA, g, "SmoothPlastic")
    b("crono_aguja", (0.02, 0.12, 0.02), (hx - 0.075, hy + 0.05, hz), "#2A1D16", g, "SmoothPlastic")
    b("crono_corona", (0.08, 0.1, 0.08), (hx, hy + 0.23, hz), LAT2, g, "Metal")
    b("crono_boton", (0.05, 0.06, 0.05), (hx, hy + 0.2, hz - 0.12), LAT2, g, "Metal", r=(40, 0, 0))
    # tablilla (mano izquierda) con bolitas de tiza en fila (sin texto)
    g = "armL"; tx, ty, tz = -0.6, 1.25, -0.2
    b("tablilla", (0.06, 0.62, 0.46), (tx - 0.08, ty, tz), "#5A3B28", g, "Wood")
    b("tablilla_hoja", (0.02, 0.52, 0.38), (tx - 0.12, ty - 0.02, tz), "#E3D3B0", g, "Fabric")
    b("tablilla_pinza", (0.05, 0.08, 0.2), (tx - 0.13, ty + 0.3, tz), LAT, g, "Metal")
    for j in range(5):
        b(f"tablilla_marca_{j}", (0.02, 0.05, 0.05), (tx - 0.135, ty + 0.12 - j*0.08, tz - 0.08), "#3A2A20" if j < 4 else CERA, g, "SmoothPlastic")
    # cabeza de liebre
    g = "head"; yh = 2.86
    b("cabeza", (0.72, 0.66, 0.7), (0, yh, 0), PEL, g)
    b("hocico", (0.42, 0.3, 0.2), (0, yh - 0.15, -0.4), CREMA, g)
    b("nariz", (0.14, 0.09, 0.06), (0, yh - 0.04, -0.52), NARIZ, g)
    b("boca", (0.04, 0.1, 0.03), (0, yh - 0.18, -0.51), "#6A4A3A", g)
    b("dientes", (0.12, 0.08, 0.03), (0, yh - 0.27, -0.5), "#F1EBDD", g)
    b("mejillas", (0.66, 0.24, 0.5), (0, yh - 0.18, -0.12), PEL_C, g)
    for L, k in (("L", -1), ("R", 1)):
        b(f"ojo_{L}", (0.12, 0.14, 0.04), (k*0.21, yh + 0.08, -0.36), OJO, g)
        b(f"ojo_brillo_{L}", (0.04, 0.04, 0.02), (k*0.21 + 0.03, yh + 0.12, -0.385), "#FFFFFF", g)
        b(f"ceja_{L}", (0.16, 0.04, 0.04), (k*0.21, yh + 0.2, -0.36), PEL_O, g, r=(0, 0, 14*k))
        b(f"bigotes_{L}", (0.3, 0.02, 0.02), (k*0.32, yh - 0.12, -0.46), CREMA, g, r=(0, 0, 8*k))
        b(f"bigotes2_{L}", (0.28, 0.02, 0.02), (k*0.31, yh - 0.19, -0.45), CREMA, g, r=(0, 0, -6*k))
    # orejas + visera de contable (hair cuelga de head)
    g = "hair"
    for L, k in (("L", -1), ("R", 1)):
        b(f"oreja_{L}", (0.18, 1.1, 0.12), (k*0.2, yh + 0.86, 0.08), PEL, g, r=(0, 0, -10*k))
        b(f"oreja_dentro_{L}", (0.1, 0.9, 0.04), (k*0.2, yh + 0.84, 0.01), "#C99484", g, r=(0, 0, -10*k))
        b(f"oreja_punta_{L}", (0.16, 0.16, 0.12), (k*0.3, yh + 1.42, 0.08), PEL_O, g)
    b("visera_cinta", (0.76, 0.1, 0.74), (0, yh + 0.3, 0), VIS_B, g, "Fabric")
    b("visera", (0.7, 0.04, 0.38), (0, yh + 0.27, -0.52), VIS, g, "Glass", transparency=0.25, r=(-16, 0, 0))
    b("visera_filo", (0.7, 0.05, 0.04), (0, yh + 0.22, -0.71), LAT, g, "Metal")
    b("lapiz", (0.04, 0.04, 0.4), (0.39, yh + 0.12, 0.0), "#C9A23A", g, "Wood", r=(0, 0, 70))
    piv = {"body": [0, 1.2, 0], "legL": [-0.27, 1.2, 0], "legR": [0.27, 1.2, 0], "armL": [-0.55, 2.26, 0], "armR": [0.55, 2.26, 0],
           "head": [0, 2.48, 0], "hair": [0, yh + 0.3, 0]}
    par = {"body": "Raiz", "legL": "body", "legR": "body", "armL": "body", "armR": "body", "head": "body", "hair": "head"}
    return M.guardar(piv, par, dict(arquetipo="humanoide", oficio="árbitra y cronometradora de la comba",
        personalidad="rápida, rigurosa y justa; habla en ráfagas, pita por todo y se emociona en silencio con un buen récord",
        silueta="liebre de orejas larguísimas con visera verde de contable, chaleco oliva, silbato de latón al cuello, cronómetro y tablilla; medias de rayas y botas largas"))

# =====================================================================================  TITO CORDEL (humano)
def tito():
    M = Pj("tito_cordel", "Tito Cordel"); b = M.b
    PIEL, PIEL_O, LAB = "#8A5A3E", "#774C33", "#6A3C2E"
    PELO, PELO2, PELO3 = "#2A1E18", "#33251D", "#22180F"
    JER, JER2, JER_O = "#E2D6BE", "#7E2E25", "#CDBFA4"
    PAN, PAN_O, TIR = "#4C4A52", "#3E3C44", "#5A3B28"
    BOTA, SUELA, LAT, LAT2 = "#4A3020", "#241912", "#B48F55", "#CDAE72"
    CUE, CUE2, GOR, GOR2, TIZA = "#B9A27A", "#9C8560", "#6B5A44", "#5A4A36", "#EAE4D6"
    for L, x in (("L", -0.27), ("R", 0.27)):
        g = "leg" + L
        b(f"pantalon_{L}", (0.38, 0.62, 0.42), (x, 1.0, 0.02), PAN, g, "Fabric")
        b(f"pantalon_vuelta_{L}", (0.42, 0.12, 0.46), (x, 0.66, 0.02), PAN_O, g, "Fabric")
        b(f"remiendo_{L}", (0.16, 0.16, 0.03), (x + 0.04, 1.06, -0.22), "#6E5A3A" if L == "L" else "#7E2E25", g, "Fabric")
        b(f"bota_{L}", (0.4, 0.5, 0.58), (x, 0.3, -0.06), BOTA, g, "Leather")
        b(f"bota_puntera_{L}", (0.36, 0.2, 0.14), (x, 0.12, -0.38), "#5A3B28", g, "Leather")
        b(f"suela_{L}", (0.42, 0.07, 0.64), (x, 0.035, -0.07), SUELA, g, "Leather")
        b(f"cordones_{L}", (0.16, 0.24, 0.03), (x, 0.42, -0.36), JER, g, "Fabric")
    g = "body"
    b("cadera", (0.84, 0.3, 0.52), (0, 1.38, 0.02), PAN, g, "Fabric")
    b("cinturon", (0.86, 0.1, 0.54), (0, 1.5, 0.02), "#3A271C", g, "Leather")
    b("hebilla", (0.14, 0.12, 0.04), (0, 1.5, -0.27), LAT, g, "Metal")
    for j in range(5):   # jersey de rayas
        b(f"jersey_{j}", (0.88, 0.2, 0.56), (0, 1.66 + j*0.2, 0), (JER, JER2)[j % 2], g, "Fabric")
    b("jersey_cuello", (0.5, 0.14, 0.46), (0, 2.6, 0), JER_O, g, "Fabric")
    b("cuello", (0.28, 0.12, 0.26), (0, 2.68, 0), PIEL_O, g)
    for L, k in (("L", -1), ("R", 1)):
        b(f"tirante_{L}", (0.08, 1.05, 0.04), (k*0.24, 2.05, -0.29), TIR, g, "Leather")
        b(f"tirante_esp_{L}", (0.08, 1.05, 0.04), (k*0.18, 2.05, 0.29), TIR, g, "Leather", r=(0, 0, 10*k))
        b(f"tirante_boton_{L}", (0.07, 0.07, 0.04), (k*0.24, 1.58, -0.31), LAT2, g, "Metal")
    # rollo de cuerda en bandolera (hombro izq -> cadera der) + rollo grande al hombro
    for j in range(6):
        t = j/5; x = -0.36 + 0.72*t; y = 2.48 - 0.85*t
        b(f"bandolera_{j}", (0.2, 0.22, 0.62), (x, y, 0), (CUE, CUE2)[j % 2], g, "Fabric", r=(0, 0, 50))
    b("rollo_hombro", (0.2, 0.8, 0.8), (-0.5, 2.34, 0.1), CUE, g, "Fabric")
    b("rollo_hombro_2", (0.24, 0.6, 0.6), (-0.5, 2.34, 0.1), CUE2, g, "Fabric")
    b("rollo_hombro_hueco", (0.26, 0.34, 0.34), (-0.5, 2.34, 0.1), "#4A3A2A", g, "Fabric")
    b("rollo_hombro_nudo", (0.24, 0.16, 0.16), (-0.5, 1.92, 0.1), LAT, g, "Metal")
    # bolsa de tiza a la cadera
    b("bolsa_tiza", (0.3, 0.34, 0.3), (0.5, 1.38, 0.08), "#7E2E25", g, "Fabric")
    b("bolsa_tiza_boca", (0.32, 0.06, 0.32), (0.5, 1.56, 0.08), TIZA, g, "Fabric")
    b("bolsa_tiza_polvo", (0.2, 0.06, 0.2), (0.5, 1.6, 0.08), TIZA, g, "SmoothPlastic")
    for L, k in (("L", -1), ("R", 1)):
        g = "arm" + L; x = 0.58*k
        b(f"hombro_{L}", (0.32, 0.24, 0.36), (x, 2.42, 0), JER2, g, "Fabric")
        b(f"manga_{L}", (0.3, 0.42, 0.34), (x, 2.12, 0), JER, g, "Fabric")
        b(f"manga_raya_{L}", (0.32, 0.1, 0.36), (x, 2.0, 0), JER2, g, "Fabric")
        b(f"manga_subida_{L}", (0.32, 0.14, 0.36), (x, 1.85, 0), JER_O, g, "Fabric")
        b(f"antebrazo_{L}", (0.24, 0.36, 0.26), (x, 1.6, 0), PIEL, g)
        b(f"mano_{L}", (0.24, 0.24, 0.26), (x, 1.32, -0.02), PIEL, g)
        b(f"tiza_mano_{L}", (0.26, 0.06, 0.28), (x, 1.22, -0.02), TIZA, g, "SmoothPlastic", transparency=0.2)
    # matraca de madera (mano derecha)
    g = "armR"; hx, hy = 0.58, 1.3
    b("matraca_mango", (0.12, 0.5, 0.12), (hx, hy - 0.05, -0.14), "#5A3B28", g, "Wood")
    b("matraca_rueda", (0.18, 0.2, 0.2), (hx, hy + 0.26, -0.14), LAT, g, "Metal")
    b("matraca_tabla", (0.1, 0.18, 0.62), (hx, hy + 0.3, -0.5), "#8A6342", g, "Wood")
    b("matraca_lengueta", (0.12, 0.08, 0.5), (hx, hy + 0.42, -0.44), "#C9B48A", g, "Wood")
    b("matraca_cinta", (0.12, 0.2, 0.06), (hx, hy + 0.3, -0.8), "#7E2E25", g, "Fabric")
    g = "head"; yh = 3.1
    b("cabeza", (0.78, 0.8, 0.74), (0, yh, 0), PIEL, g)
    b("mandibula", (0.7, 0.14, 0.66), (0, yh - 0.44, 0), PIEL_O, g)
    b("nariz", (0.14, 0.16, 0.12), (0, yh - 0.06, -0.41), PIEL_O, g)
    for L, k in (("L", -1), ("R", 1)):
        b(f"ojo_{L}", (0.1, 0.12, 0.03), (k*0.17, yh + 0.06, -0.38), "#1B130E", g)
        b(f"ojo_brillo_{L}", (0.03, 0.03, 0.02), (k*0.17 + 0.02, yh + 0.1, -0.4), "#FFFFFF", g)
        b(f"ceja_{L}", (0.2, 0.06, 0.04), (k*0.18, yh + 0.24, -0.385), PELO, g, r=(0, 0, -12*k))
        b(f"oreja_{L}", (0.06, 0.2, 0.14), (k*0.41, yh + 0.0, 0.02), PIEL_O, g)
        for j in range(3):
            b(f"peca_{L}{j}", (0.03, 0.03, 0.02), (k*(0.18 + j*0.05), yh - 0.1 - (j % 2)*0.04, -0.38), "#5E3826", g)
    b("sonrisa", (0.3, 0.05, 0.03), (0, yh - 0.25, -0.38), LAB, g)
    b("sonrisa_L", (0.06, 0.05, 0.03), (-0.17, yh - 0.22, -0.38), LAB, g, r=(0, 0, -30))
    b("sonrisa_R", (0.06, 0.05, 0.03), (0.17, yh - 0.22, -0.38), LAB, g, r=(0, 0, 30))
    b("dientes", (0.22, 0.04, 0.02), (0, yh - 0.22, -0.385), "#F1EBDD", g)
    # afro + gorra plana (hair)
    g = "hair"
    b("afro", (1.2, 0.9, 1.04), (0, yh + 0.75, 0.12), PELO, g, "Fabric")
    b("afro_2", (1.36, 0.62, 0.86), (0, yh + 0.64, 0.16), PELO2, g, "Fabric")
    b("afro_3", (0.96, 0.62, 1.2), (0, yh + 0.68, 0.08), PELO3, g, "Fabric")
    b("flequillo", (0.7, 0.16, 0.1), (0, yh + 0.36, -0.4), PELO2, g, "Fabric")
    b("afro_nuca", (1.0, 0.7, 0.36), (0, yh + 0.2, 0.38), PELO, g, "Fabric")
    for L, k in (("L", -1), ("R", 1)):
        b(f"afro_sien_{L}", (0.14, 0.5, 0.6), (k*0.45, yh + 0.3, 0.12), PELO2, g, "Fabric")
    b("gorra", (0.98, 0.26, 0.96), (0.04, yh + 1.23, -0.02), GOR, g, "Fabric", r=(0, 0, -6))
    b("gorra_visera", (0.8, 0.07, 0.36), (0.02, yh + 1.11, -0.6), GOR2, g, "Fabric", r=(-8, 0, -6))
    b("gorra_boton", (0.12, 0.08, 0.12), (0.05, yh + 1.38, -0.02), GOR2, g, "Fabric")
    b("gorra_cinta", (1.0, 0.06, 0.98), (0.04, yh + 1.13, -0.02), "#7E2E25", g, "Fabric", r=(0, 0, -6))
    piv = {"body": [0, 1.3, 0], "legL": [-0.27, 1.3, 0], "legR": [0.27, 1.3, 0], "armL": [-0.58, 2.44, 0], "armR": [0.58, 2.44, 0],
           "head": [0, 2.68, 0], "hair": [0, yh + 0.4, 0.05]}
    par = {"body": "Raiz", "legL": "body", "legR": "body", "armL": "body", "armR": "body", "head": "body", "hair": "head"}
    return M.guardar(piv, par, dict(arquetipo="humanoide", oficio="cordelero y animador de la comba",
        personalidad="eléctrico y entusiasta: todo le parece «¡histórico!»; anima a gritos, hace sonar la matraca y consuela con chistes a quien tropieza",
        silueta="chaval con afro enorme y gorra plana, jersey de rayas crema y granate, tirantes, rollo de cuerda en bandolera y al hombro, bolsa de tiza y matraca"))

if __name__ == "__main__":
    pita(); tito()
