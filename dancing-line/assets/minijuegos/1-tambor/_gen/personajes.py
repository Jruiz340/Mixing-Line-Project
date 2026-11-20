# Personajes con contexto humano del Tambor del Compás (estilo voxel de Parts como la novia, rig humanoide v2).
#  maestra_celestina : profesora de percusión (humana mayor), moño con dos baquetas, gafas de latón, chaleco largo, redoblante a la cadera.
#  don_garzon        : garza presentadora/anunciante del escenario, chaleco y frac, pajarita, chistera ladeada, megáfono de latón.
import json, os, sys, math
import numpy as np
sys.path.insert(0, "/workspace/mixing-line-v4/golems/_gen")
from comun import R, euler
OUT = "/workspace/mixing-line-v5/minijuegos-ritmo/1-tambor/personajes/modelo"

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

# =====================================================================================  MAESTRA CELESTINA
def maestra():
    M = Pj("maestra_celestina", "Maestra Celestina Redobles"); b = M.b
    PIEL, PIEL_O, LAB = "#B4846A", "#9C6F57", "#8A5048"
    CANA, CANA2, CANA3 = "#A8A196", "#8F887E", "#BDB6AA"
    BLUSA, BLUSA_O = "#E2D6BE", "#CDBFA4"
    CHAL, CHAL_O, CHAL_C = "#5C2A2A", "#47201F", "#6E3533"
    FAL, FAL2, FAL_L = "#3D4840", "#4A564C", "#9C8448"
    BOTA, SUELA = "#2C211B", "#1D1612"
    LAT, LAT2, CERA, MAD = "#B48F55", "#CDAE72", "#7E2E25", "#5A3B28"
    # piernas
    for L, x in (("L", -0.26), ("R", 0.26)):
        g = "leg" + L
        b(f"media_{L}", (0.34, 0.62, 0.38), (x, 0.82, 0), "#3A302C", g, "Fabric")
        b(f"bota_{L}", (0.42, 0.5, 0.6), (x, 0.3, -0.06), BOTA, g, "Leather")
        b(f"bota_cana_{L}", (0.44, 0.08, 0.44), (x, 0.56, 0), "#3A2B22", g, "Leather")
        b(f"suela_{L}", (0.44, 0.07, 0.64), (x, 0.035, -0.07), SUELA, g, "Leather")
        b(f"tacon_{L}", (0.3, 0.12, 0.16), (x, 0.06, 0.2), SUELA, g, "Leather")
        b(f"hebilla_{L}", (0.1, 0.1, 0.04), (x + 0.12*(-1 if L == "L" else 1), 0.42, -0.3), LAT, g, "Metal")
    g = "body"
    # falda acampanada de cuadros (franjas) + cinturón
    for i, (w, d, y) in enumerate(((1.3, 0.92, 0.66), (1.2, 0.84, 0.96), (1.08, 0.74, 1.24))):
        b(f"falda_{i+1}", (w, 0.32, d), (0, y, 0.02), (FAL, FAL2, FAL)[i], g, "Fabric")
        b(f"falda_raya_{i+1}", (w + 0.02, 0.04, d + 0.02), (0, y - 0.12, 0.02), FAL_L, g, "Fabric")
    for k in range(5):
        x = -0.52 + k*0.26
        b(f"falda_pliegue_{k+1}", (0.05, 0.62, 0.05), (x, 0.82, -0.46 + abs(x)*0.08), "#323B34", g, "Fabric")
    b("cinturon", (1.02, 0.12, 0.66), (0, 1.42, 0.0), "#3A271C", g, "Leather")
    b("hebilla", (0.18, 0.14, 0.05), (0, 1.42, -0.34), LAT, g, "Metal")
    # blusa y chaleco largo
    b("blusa", (0.92, 0.96, 0.56), (0, 1.96, 0), BLUSA, g, "Fabric")
    b("chaleco_espalda", (1.0, 1.25, 0.2), (0, 1.86, 0.22), CHAL, g, "Fabric")
    for L, k in (("L", -1), ("R", 1)):
        b(f"chaleco_{L}", (0.34, 1.25, 0.62), (k*0.34, 1.86, 0.0), CHAL, g, "Fabric")
        b(f"chaleco_borde_{L}", (0.06, 1.25, 0.05), (k*0.18, 1.86, -0.32), CHAL_C, g, "Fabric")
        b(f"chaleco_bolsillo_{L}", (0.24, 0.18, 0.04), (k*0.34, 1.5, -0.33), CHAL_O, g, "Fabric")
        b(f"solapa_{L}", (0.16, 0.36, 0.05), (k*0.24, 2.3, -0.33), CHAL_O, g, "Fabric", r=(0, 0, 18*k))
    for i, y in enumerate((1.62, 1.84, 2.06)):
        b(f"boton_{i+1}", (0.07, 0.07, 0.04), (-0.22, y, -0.34), LAT2, g, "Metal")
    b("chaleco_bajo", (1.04, 0.14, 0.66), (0, 1.27, 0.0), CHAL_O, g, "Fabric")
    b("cuello_volante", (0.5, 0.16, 0.44), (0, 2.48, -0.02), BLUSA_O, g, "Fabric")
    b("cuello_volante_f", (0.3, 0.2, 0.06), (0, 2.38, -0.26), BLUSA, g, "Fabric")
    b("broche", (0.16, 0.12, 0.06), (0, 2.32, -0.3), CERA, g, "SmoothPlastic")
    b("broche_aro", (0.18, 0.04, 0.07), (0, 2.38, -0.3), LAT, g, "Metal")
    b("cuello", (0.26, 0.14, 0.26), (0, 2.6, 0), PIEL_O, g)
    # redoblante a la cadera izquierda con correa cruzada
    rx, ry, rz = -0.78, 1.32, 0.06
    b("redoblante", (0.62, 0.36, 0.62), (rx, ry, rz), CERA, g, "Wood")
    b("redoblante_oct", (0.62, 0.36, 0.62), (rx, ry, rz), CERA, g, "Wood", r=(0, 45, 0))
    b("redoblante_parche", (0.66, 0.05, 0.66), (rx, ry + 0.2, rz), "#E0CFAA", g, "Fabric")
    b("redoblante_aro_s", (0.68, 0.06, 0.68), (rx, ry + 0.16, rz), LAT, g, "Metal")
    b("redoblante_aro_i", (0.68, 0.06, 0.68), (rx, ry - 0.16, rz), LAT, g, "Metal")
    b("redoblante_tensor", (0.05, 0.3, 0.05), (rx, ry, rz - 0.33), LAT2, g, "Metal")
    b("correa", (0.08, 1.5, 0.04), (-0.08, 1.92, -0.33), "#3A271C", g, "Leather", r=(0, 0, -36))
    b("correa_esp", (0.08, 1.5, 0.04), (-0.08, 1.92, 0.33), "#3A271C", g, "Leather", r=(0, 0, -36))
    # brazos
    for L, k in (("L", -1), ("R", 1)):
        g = "arm" + L; x = 0.62*k
        b(f"manga_{L}", (0.3, 0.82, 0.34), (x, 1.98, 0), CHAL, g, "Fabric")
        b(f"hombro_{L}", (0.34, 0.2, 0.38), (x, 2.36, 0), CHAL_O, g, "Fabric")
        b(f"puno_{L}", (0.32, 0.14, 0.36), (x, 1.53, 0), BLUSA, g, "Fabric")
        b(f"puno_encaje_{L}", (0.34, 0.05, 0.38), (x, 1.46, 0), BLUSA_O, g, "Fabric")
        b(f"mano_{L}", (0.22, 0.24, 0.26), (x, 1.33, -0.02), PIEL, g)
    b("baqueta_mano", (0.06, 0.06, 0.95), (0.62, 1.3, -0.42), "#D2BB8C", "armR", "Wood", r=(-12, 0, 0))
    b("baqueta_mano_punta", (0.1, 0.1, 0.1), (0.62, 1.4, -0.88), "#E8DCC0", "armR", "Wood")
    b("reloj", (0.12, 0.1, 0.12), (-0.62, 1.6, -0.18), LAT2, "armL", "Metal")
    # cabeza
    g = "head"; yh = 3.08
    b("cabeza", (0.8, 0.8, 0.74), (0, yh, 0), PIEL, g)
    b("mandibula", (0.72, 0.16, 0.66), (0, yh - 0.44, 0.0), PIEL_O, g)
    b("nariz", (0.12, 0.2, 0.12), (0, yh - 0.04, -0.41), PIEL_O, g)
    for L, k in (("L", -1), ("R", 1)):
        b(f"ojo_{L}", (0.09, 0.1, 0.03), (k*0.17, yh + 0.06, -0.38), "#231A15", g)
        b(f"ojo_brillo_{L}", (0.03, 0.03, 0.02), (k*0.17 + 0.02, yh + 0.09, -0.4), "#FFFFFF", g)
        b(f"ceja_{L}", (0.2, 0.05, 0.04), (k*0.18, yh + 0.2, -0.385), CANA2, g, r=(0, 0, -10*k))
        b(f"arruga_{L}", (0.08, 0.025, 0.02), (k*0.31, yh + 0.04, -0.375), PIEL_O, g, r=(0, 0, 20*k))
        b(f"mejilla_{L}", (0.14, 0.08, 0.02), (k*0.24, yh - 0.12, -0.375), "#B8786A", g)
        b(f"oreja_{L}", (0.06, 0.2, 0.14), (k*0.42, yh + 0.0, 0.02), PIEL_O, g)
        b(f"pendiente_{L}", (0.08, 0.1, 0.08), (k*0.43, yh - 0.17, 0.0), CERA, g, "SmoothPlastic")
        # gafas redondas de latón (cuadrado + esquinas biseladas)
        cx = k*0.17
        b(f"gafa_s_{L}", (0.22, 0.03, 0.03), (cx, yh + 0.15, -0.41), LAT, g, "Metal")
        b(f"gafa_i_{L}", (0.22, 0.03, 0.03), (cx, yh - 0.03, -0.41), LAT, g, "Metal")
        b(f"gafa_e_{L}", (0.03, 0.16, 0.03), (cx + k*0.11, yh + 0.06, -0.41), LAT, g, "Metal")
        b(f"gafa_n_{L}", (0.03, 0.16, 0.03), (cx - k*0.11, yh + 0.06, -0.41), LAT, g, "Metal")
        b(f"gafa_cristal_{L}", (0.19, 0.15, 0.01), (cx, yh + 0.06, -0.405), "#DCE6E8", g, "Glass", transparency=0.6)
        b(f"gafa_patilla_{L}", (0.02, 0.025, 0.4), (k*0.4, yh + 0.12, -0.2), LAT, g, "Metal")
    b("gafa_puente", (0.1, 0.025, 0.03), (0, yh + 0.1, -0.415), LAT, g, "Metal")
    b("boca", (0.2, 0.04, 0.03), (0, yh - 0.26, -0.38), LAB, g)
    b("boca_comisura", (0.05, 0.03, 0.03), (0.12, yh - 0.24, -0.38), LAB, g, r=(0, 0, 25))
    # pelo cano (hair cuelga de head) + moño alto con dos baquetas
    g = "hair"
    b("pelo_casco", (0.86, 0.26, 0.8), (0, yh + 0.42, 0.03), CANA, g, "Fabric")
    b("pelo_nuca", (0.84, 0.6, 0.26), (0, yh + 0.12, 0.3), CANA2, g, "Fabric")
    b("pelo_flequillo", (0.72, 0.12, 0.1), (0.04, yh + 0.34, -0.38), CANA3, g, "Fabric", r=(0, 0, -6))
    b("pelo_mecha", (0.2, 0.1, 0.12), (-0.24, yh + 0.36, -0.38), CANA2, g, "Fabric")
    for L, k in (("L", -1), ("R", 1)):
        b(f"pelo_sien_{L}", (0.08, 0.42, 0.56), (k*0.43, yh + 0.17, 0.08), CANA, g, "Fabric")
    b("mono", (0.56, 0.5, 0.56), (0, yh + 0.78, 0.12), CANA, g, "Fabric")
    b("mono_vuelta", (0.62, 0.14, 0.62), (0, yh + 0.68, 0.12), CANA2, g, "Fabric")
    b("mono_lazo", (0.64, 0.08, 0.64), (0, yh + 0.6, 0.12), CERA, g, "Fabric")
    for L, k in (("L", -1), ("R", 1)):
        b(f"mono_baqueta_{L}", (0.06, 0.06, 1.25), (k*0.02, yh + 0.86, 0.14), "#C9B080", g, "Wood", r=(0, 34*k, 12*k))
        b(f"mono_baqueta_punta_{L}", (0.11, 0.11, 0.11), (k*0.35, yh + 0.86 + 0.0, 0.14 - 0.5), "#E6D8BC", g, "Wood")
    piv = {"body": [0, 1.3, 0], "legL": [-0.26, 1.2, 0], "legR": [0.26, 1.2, 0], "armL": [-0.62, 2.36, 0], "armR": [0.62, 2.36, 0],
           "head": [0, 2.62, 0], "hair": [0, yh + 0.4, 0.1]}
    par = {"body": "Raiz", "legL": "body", "legR": "body", "armL": "body", "armR": "body", "head": "body", "hair": "head"}
    return M.guardar(piv, par, dict(arquetipo="humanoide", oficio="profesora de percusión",
        personalidad="exigente y cariñosa: cuenta en voz alta, corrige con una ceja y celebra con el palillo en alto",
        silueta="moño alto atravesado por dos baquetas, gafas de latón, chaleco granate largo y falda de cuadros, redoblante a la cadera"))

# =====================================================================================  DON GARZÓN
def garzon():
    M = Pj("don_garzon", "Don Garzón Altavoz"); b = M.b
    PLU, PLU2, PLU3, BLAN, BLAN2 = "#6C757A", "#596166", "#4A5155", "#DCD7CB", "#C8C2B4"
    PICO, PICO2, PATA = "#C29A4C", "#9E7A38", "#8A7A5C"
    FRAC, FRAC2, CHAL, CHAL2 = "#24201F", "#302A28", "#6A2A26", "#55211E"
    LAT, LAT2, CERA, NEG = "#B48F55", "#CDAE72", "#7E2E25", "#1B1716"
    # patas largas
    for L, x in (("L", -0.24), ("R", 0.24)):
        g = "leg" + L
        b(f"pantalon_{L}", (0.36, 0.62, 0.4), (x, 2.12, 0.02), "#3A3634", g, "Fabric")
        b(f"pantalon_raya_{L}", (0.04, 0.62, 0.42), (x, 2.12, 0.02), "#55504C", g, "Fabric")
        b(f"rodilla_{L}", (0.2, 0.18, 0.2), (x, 1.74, 0.02), PATA, g)
        b(f"canilla_{L}", (0.13, 1.6, 0.13), (x, 0.92, 0.02), PATA, g)
        b(f"tobillo_{L}", (0.18, 0.12, 0.18), (x, 0.12, 0.02), PICO2, g)
        b(f"polaina_{L}", (0.22, 0.26, 0.24), (x, 0.32, 0.02), BLAN, g, "Fabric")
        for j, a in enumerate((-22, 0, 22)):
            b(f"dedo_{L}{j+1}", (0.08, 0.05, 0.52), (x + math.sin(math.radians(a))*0.24, 0.03, -0.22), PATA, g, r=(0, a, 0))
        b(f"dedo_atras_{L}", (0.07, 0.05, 0.28), (x, 0.03, 0.2), PATA, g)
    g = "body"
    b("panza", (0.96, 1.15, 0.82), (0, 3.0, 0.02), BLAN, g, "Fabric")
    b("chaleco", (1.02, 0.95, 0.86), (0, 2.92, 0.02), CHAL, g, "Fabric")
    b("chaleco_punta_L", (0.26, 0.2, 0.06), (-0.2, 2.42, -0.42), CHAL2, g, "Fabric", r=(0, 0, 20))
    b("chaleco_punta_R", (0.26, 0.2, 0.06), (0.2, 2.42, -0.42), CHAL2, g, "Fabric", r=(0, 0, -20))
    b("camisa", (0.34, 0.5, 0.06), (0, 3.25, -0.43), BLAN2, g, "Fabric")
    for i in range(4): b(f"boton_{i+1}", (0.08, 0.08, 0.04), (0, 2.6 + i*0.17, -0.45), LAT2, g, "Metal")
    b("frac_espalda", (1.08, 1.05, 0.2), (0, 3.02, 0.4), FRAC, g, "Fabric")
    for L, k in (("L", -1), ("R", 1)):
        b(f"frac_lado_{L}", (0.18, 1.05, 0.82), (k*0.53, 3.02, 0.06), FRAC, g, "Fabric")
        b(f"solapa_{L}", (0.2, 0.62, 0.06), (k*0.3, 3.2, -0.44), FRAC2, g, "SmoothPlastic", r=(0, 0, -14*k))
        b(f"cola_{L}", (0.32, 1.1, 0.1), (k*0.2, 2.1, 0.5), FRAC, g, "Fabric", r=(8, 0, 4*k))
        b(f"cola_punta_{L}", (0.32, 0.2, 0.1), (k*0.24, 1.48, 0.58), FRAC2, g, "Fabric", r=(8, 0, 4*k))
    b("pecho_plumas", (0.7, 0.4, 0.7), (0, 3.66, -0.02), BLAN, g, "Fabric")
    b("cuello_1", (0.38, 0.5, 0.4), (0, 4.0, -0.02), BLAN, g, "Fabric")
    b("cuello_2", (0.32, 0.5, 0.34), (0, 4.42, -0.06), BLAN, g, "Fabric")
    b("cuello_raya", (0.08, 0.9, 0.05), (0, 4.2, -0.24), PLU2, g, "Fabric")
    b("pajarita_c", (0.14, 0.14, 0.1), (0, 3.78, -0.4), CERA, g, "SmoothPlastic")
    b("pajarita_L", (0.24, 0.2, 0.08), (-0.17, 3.78, -0.39), CERA, g, "SmoothPlastic", r=(0, 0, 10))
    b("pajarita_R", (0.24, 0.2, 0.08), (0.17, 3.78, -0.39), CERA, g, "SmoothPlastic", r=(0, 0, -10))
    b("cuello_camisa", (0.46, 0.12, 0.42), (0, 3.86, -0.04), BLAN2, g, "Fabric")
    b("leontina", (0.32, 0.03, 0.03), (0.22, 2.75, -0.45), LAT2, g, "Metal", r=(0, 0, -14))
    b("clavel", (0.14, 0.14, 0.08), (-0.34, 3.4, -0.46), CERA, g, "Fabric")
    # cabeza
    g = "head"; yh = 4.95
    b("cabeza", (0.62, 0.56, 0.72), (0, yh, 0), BLAN, g, "Fabric")
    b("frente", (0.5, 0.18, 0.4), (0, yh + 0.3, -0.06), BLAN2, g, "Fabric")
    for L, k in (("L", -1), ("R", 1)):
        b(f"antifaz_{L}", (0.04, 0.16, 0.5), (k*0.31, yh + 0.08, 0.02), NEG, g)
        b(f"ojo_{L}", (0.03, 0.12, 0.12), (k*0.32, yh + 0.08, -0.16), "#D8A24A", g, "Neon")
        b(f"pupila_{L}", (0.02, 0.07, 0.06), (k*0.335, yh + 0.08, -0.17), NEG, g)
        b(f"ceja_{L}", (0.04, 0.05, 0.22), (k*0.32, yh + 0.2, -0.14), NEG, g, r=(14, 0, 0))
    b("pico_sup", (0.17, 0.12, 1.2), (0, yh - 0.02, -0.9), PICO, g, "SmoothPlastic")
    b("pico_inf", (0.13, 0.08, 1.05), (0, yh - 0.11, -0.84), PICO2, g, "SmoothPlastic")
    b("pico_punta", (0.1, 0.1, 0.16), (0, yh - 0.05, -1.55), PICO2, g, "SmoothPlastic")
    b("pico_base", (0.24, 0.24, 0.14), (0, yh - 0.04, -0.36), PICO2, g, "SmoothPlastic")
    # cresta y chistera (hair)
    g = "hair"
    b("cresta_1", (0.06, 0.06, 0.9), (-0.06, yh + 0.12, 0.72), NEG, g, r=(-14, 6, 0))
    b("cresta_2", (0.06, 0.06, 0.75), (0.07, yh + 0.04, 0.66), NEG, g, r=(-6, -8, 0))
    b("chistera_ala", (0.74, 0.06, 0.74), (0.04, yh + 0.33, 0.02), NEG, g, "Fabric", r=(0, 0, -10))
    b("chistera", (0.48, 0.6, 0.48), (0.08, yh + 0.64, 0.02), NEG, g, "Fabric", r=(0, 0, -10))
    b("chistera_cinta", (0.5, 0.1, 0.5), (0.06, yh + 0.44, 0.02), CERA, g, "Fabric", r=(0, 0, -10))
    b("chistera_pluma", (0.04, 0.42, 0.12), (-0.18, yh + 0.62, 0.12), LAT2, g, "Fabric", r=(0, 0, 18))
    # alas-brazos con guantes blancos; megáfono en la derecha, tarjetero en la izquierda
    for L, k in (("L", -1), ("R", 1)):
        g = "arm" + L; x = 0.6*k
        b(f"hombro_{L}", (0.32, 0.34, 0.6), (x, 3.42, 0.02), FRAC, g, "Fabric")
        b(f"manga_{L}", (0.28, 0.9, 0.4), (x, 2.92, 0.04), FRAC, g, "Fabric")
        b(f"remera_{L}", (0.12, 0.8, 0.5), (x + 0.12*k, 2.8, 0.22), PLU2, g, "Fabric")
        b(f"remera2_{L}", (0.1, 0.6, 0.4), (x + 0.12*k, 2.32, 0.34), PLU3, g, "Fabric")
        b(f"puno_{L}", (0.3, 0.1, 0.42), (x, 2.42, 0.04), BLAN2, g, "Fabric")
        b(f"guante_{L}", (0.24, 0.3, 0.3), (x, 2.22, 0.0), "#EAE6DC", g, "Fabric")
    g = "armR"; hx, hy = 0.6, 2.18
    for j, (s_, z) in enumerate(((0.16, -0.24), (0.24, -0.46), (0.34, -0.68), (0.46, -0.9), (0.58, -1.1))):
        b(f"megafono_{j+1}", (s_, s_, 0.24), (hx, hy + 0.04, z), (LAT, LAT2)[j % 2], g, "Metal")
    b("megafono_boca", (0.68, 0.68, 0.06), (hx, hy + 0.04, -1.24), LAT2, g, "Metal")
    b("megafono_hueco", (0.5, 0.5, 0.04), (hx, hy + 0.04, -1.27), "#3A2A1A", g, "Metal")
    b("megafono_asa", (0.06, 0.26, 0.06), (hx, hy - 0.12, -0.36), "#3A2A1A", g, "Leather")
    g = "armL"
    b("tarjetero", (0.08, 0.5, 0.38), (-0.68, 2.2, -0.16), "#5A3B28", g, "Wood")
    b("tarjetero_hoja", (0.03, 0.42, 0.32), (-0.73, 2.22, -0.16), "#E3D3B0", g, "Fabric")
    b("tarjetero_pinza", (0.06, 0.06, 0.14), (-0.73, 2.45, -0.16), LAT, g, "Metal")
    piv = {"body": [0, 2.42, 0], "legL": [-0.24, 2.42, 0], "legR": [0.24, 2.42, 0], "armL": [-0.6, 3.5, 0], "armR": [0.6, 3.5, 0],
           "head": [0, 4.62, -0.04], "hair": [0, yh + 0.3, 0.05]}
    par = {"body": "Raiz", "legL": "body", "legR": "body", "armL": "body", "armR": "body", "head": "body", "hair": "head"}
    return M.guardar(piv, par, dict(arquetipo="humanoide", oficio="presentador y regidor del escenario",
        personalidad="teatral y grandilocuente: anuncia cada frase como una final; le ponen nervioso los silencios",
        silueta="garza alta de patas finas con frac de colas, chaleco granate, pajarita, chistera ladeada y megáfono de latón"))

if __name__ == "__main__":
    maestra(); garzon()
