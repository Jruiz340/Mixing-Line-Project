# Personajes con contexto humano del Duelo de Líneas (estilo voxel de Parts como la novia, rig humanoide v2).
#  paco_bocina     : urraca comentarista con megáfono, gorra de prensa, chaleco de rayas, monóculo y libreta.
#  tomasa_remaches : guardavías y mecánica veterana (humana): peto, gafas de soldar en la frente, moño canoso, aceitera y rodillo de tiza.
import json, os, sys, math
import numpy as np
sys.path.insert(0, "/workspace/mixing-line-v4/golems/_gen")
from comun import R, euler
OUT = "/workspace/mixing-line-v5/minijuegos-ritmo/3-duelo/personajes/modelo"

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


# =====================================================================================  PACO BOCINA (urraca)
def paco():
    M = Pj("paco_bocina", "Paco Bocina"); b = M.b
    NEG, NEG2, IRI, BLA, BLA2 = "#1E1C1F", "#2A282C", "#2C3C46", "#E8E2D6", "#D4CCBE"
    PICO, PICO2, PATA, OJO = "#3A3836", "#2A2826", "#4A4642", "#120E0C"
    CHA, CHA2, CAM, PAN, PAN_O = "#C9B48A", "#7E2E25", "#E6DECE", "#3E3A40", "#33303A"
    GOR, GOR2, LAT, LAT2, CERA, PERG = "#5A4632", "#4A3928", "#B48F55", "#CDAE72", "#7E2E25", "#E3D3B0"
    # piernas: pantalón de pinzas con vuelta, patas de urraca con tres dedos
    for L, x in (("L", -0.24), ("R", 0.24)):
        g = "leg" + L
        b(f"pantalon_{L}", (0.38, 0.64, 0.42), (x, 0.98, 0.02), PAN, g, "Fabric")
        b(f"pantalon_vuelta_{L}", (0.42, 0.1, 0.46), (x, 0.64, 0.02), PAN_O, g, "Fabric")
        b(f"raya_{L}", (0.03, 0.62, 0.03), (x, 0.98, -0.2), PAN_O, g, "Fabric")
        b(f"tarso_{L}", (0.12, 0.5, 0.12), (x, 0.36, 0.0), PATA, g, "SmoothPlastic")
        for j, a in enumerate((-28, 0, 28)):
            b(f"dedo_{L}{j}", (0.08, 0.06, 0.34), (x + 0.1*(j - 1), 0.04, -0.17), PATA, g, "SmoothPlastic", r=(0, a, 0))
            b(f"una_{L}{j}", (0.06, 0.05, 0.06), (x + 0.19*(j - 1), 0.03, -0.35), PICO2, g, "SmoothPlastic", r=(0, a, 0))
        b(f"dedo_atras_{L}", (0.07, 0.06, 0.22), (x, 0.04, 0.12), PATA, g, "SmoothPlastic")
    g = "body"
    b("cadera", (0.82, 0.3, 0.54), (0, 1.36, 0.02), PAN, g, "Fabric")
    b("cinturon", (0.84, 0.08, 0.56), (0, 1.48, 0.02), "#2A1D16", g, "Leather")
    b("panza", (0.78, 0.9, 0.52), (0, 1.94, 0), BLA, g, "Fabric")                 # plumón blanco (pechera)
    b("espalda", (0.84, 0.95, 0.2), (0, 1.94, 0.2), NEG, g, "Fabric")
    for L, k in (("L", -1), ("R", 1)):   # chaleco de rayas verticales (crema / granate)
        for j in range(3):
            b(f"chaleco_{L}{j}", (0.1, 0.92, 0.56), (k*(0.17 + j*0.1), 1.92, 0), (CHA, CHA2)[j % 2], g, "Fabric")
        b(f"chaleco_punta_{L}", (0.18, 0.14, 0.05), (k*0.14, 1.44, -0.29), CHA2, g, "Fabric", r=(0, 0, -25*k))
        b(f"bolsillo_{L}", (0.16, 0.12, 0.04), (k*0.27, 1.62, -0.3), CHA2, g, "Fabric")
    for i, y in enumerate((1.6, 1.8, 2.0)): b(f"boton_{i+1}", (0.06, 0.06, 0.04), (0.11, y, -0.3), LAT2, g, "Metal")
    b("leontina", (0.26, 0.03, 0.03), (-0.17, 1.66, -0.31), LAT2, g, "Metal", r=(0, 0, 15))
    b("pajarita", (0.36, 0.14, 0.06), (0, 2.3, -0.28), CERA, g, "Fabric")
    b("pajarita_nudo", (0.1, 0.1, 0.07), (0, 2.3, -0.3), "#5E221C", g, "Fabric")
    b("cuello_camisa", (0.46, 0.1, 0.4), (0, 2.38, -0.02), CAM, g, "Fabric")
    b("cuello", (0.36, 0.16, 0.34), (0, 2.46, 0), NEG, g)
    # cola de urraca: plumas largas y escalonadas (negro con reflejo azul verdoso)
    for j, (w, L_) in enumerate(((0.34, 0.62), (0.24, 0.78), (0.14, 0.9))):
        z = 0.26 + L_/2*0.72; y = 1.42 - L_/2*0.69
        b(f"cola_{j}", (w, 0.08 - j*0.005, L_), (0, y + j*0.015, z), (NEG, IRI, NEG2)[j], g, "SmoothPlastic", r=(44, 0, 0))
    # brazos-ala: plumaje negro iridiscente, mancha blanca en el hombro, puños con plumas primarias
    for L, k in (("L", -1), ("R", 1)):
        g = "arm" + L; x = 0.56*k
        b(f"hombro_{L}", (0.32, 0.3, 0.38), (x, 2.3, 0), NEG, g, "Fabric")
        b(f"mancha_{L}", (0.06, 0.34, 0.3), (x + 0.15*k, 2.14, 0), BLA, g, "Fabric")
        b(f"ala_{L}", (0.28, 0.6, 0.34), (x, 1.92, 0), IRI, g, "Fabric")
        b(f"primarias_{L}", (0.08, 0.5, 0.3), (x + 0.15*k, 1.62, 0.06), NEG2, g, "SmoothPlastic", r=(0, 0, -6*k))
        b(f"puno_{L}", (0.3, 0.1, 0.36), (x, 1.6, 0), BLA2, g, "Fabric")
        b(f"mano_{L}", (0.22, 0.22, 0.24), (x, 1.44, -0.02), NEG2, g)
    # megáfono de latón (mano derecha), boca hacia delante
    g = "armR"; hx, hy, hz = 0.56, 1.42, -0.18
    b("bocina_asa", (0.08, 0.26, 0.08), (hx, hy, hz), "#2A1D16", g, "Leather")
    b("bocina_tubo", (0.18, 0.18, 0.36), (hx, hy + 0.14, hz - 0.2), LAT, g, "Metal")
    b("bocina_cono", (0.34, 0.34, 0.28), (hx, hy + 0.14, hz - 0.5), LAT, g, "Metal")
    b("bocina_boca", (0.5, 0.5, 0.1), (hx, hy + 0.14, hz - 0.68), LAT2, g, "Metal")
    b("bocina_hueco", (0.36, 0.36, 0.04), (hx, hy + 0.14, hz - 0.735), "#2A1D16", g, "SmoothPlastic")
    b("bocina_borla", (0.06, 0.2, 0.06), (hx + 0.16, hy - 0.04, hz - 0.5), CERA, g, "Fabric")
    # libreta de reportero con lápiz (mano izquierda)
    g = "armL"; tx, ty, tz = -0.6, 1.42, -0.16
    b("libreta", (0.08, 0.42, 0.3), (tx - 0.06, ty, tz), "#5A3B28", g, "Leather")
    b("libreta_hojas", (0.04, 0.38, 0.27), (tx - 0.11, ty, tz), PERG, g, "Fabric")
    b("libreta_espiral", (0.06, 0.04, 0.3), (tx - 0.08, ty + 0.22, tz), LAT2, g, "Metal")
    for j in range(3): b(f"libreta_raya_{j}", (0.02, 0.02, 0.2), (tx - 0.135, ty + 0.08 - j*0.08, tz), "#6A5A4A", g, "SmoothPlastic")
    # cabeza de urraca: negra, pico recto y puntiagudo, mejillas con reflejo
    g = "head"; yh = 2.84
    b("cabeza", (0.7, 0.64, 0.68), (0, yh, 0), NEG, g)
    b("coronilla", (0.6, 0.12, 0.6), (0, yh + 0.36, 0.02), NEG2, g)
    b("mejillas", (0.72, 0.3, 0.4), (0, yh - 0.12, -0.1), IRI, g)
    b("pico", (0.22, 0.16, 0.34), (0, yh - 0.06, -0.48), PICO, g, "SmoothPlastic")
    b("pico_punta", (0.12, 0.1, 0.2), (0, yh - 0.1, -0.72), PICO2, g, "SmoothPlastic")
    b("pico_juntura", (0.24, 0.02, 0.3), (0, yh - 0.1, -0.47), "#151313", g, "SmoothPlastic")
    for L, k in (("L", -1), ("R", 1)):
        b(f"ojo_{L}", (0.12, 0.13, 0.04), (k*0.2, yh + 0.08, -0.35), OJO, g)
        b(f"ojo_brillo_{L}", (0.04, 0.04, 0.02), (k*0.2 + 0.03, yh + 0.12, -0.375), "#FFFFFF", g)
        b(f"ceja_{L}", (0.18, 0.04, 0.04), (k*0.2, yh + 0.2, -0.35), "#3A3A44", g, r=(0, 0, -18*k))
    # monóculo de latón en el ojo derecho con cadenita
    b("monoculo", (0.22, 0.22, 0.03), (0.2, yh + 0.08, -0.37), LAT2, g, "Metal")
    b("monoculo_vidrio", (0.16, 0.16, 0.02), (0.2, yh + 0.08, -0.385), "#CFE0E0", g, "Glass", transparency=0.55)
    b("monoculo_cadena", (0.02, 0.4, 0.02), (0.3, yh - 0.15, -0.34), LAT2, g, "Metal", r=(0, 0, 12))
    # gorra de prensa (hair) con tarjeta de prensa de pergamino en la cinta
    g = "hair"
    b("gorra", (0.82, 0.24, 0.82), (-0.03, yh + 0.46, 0.02), GOR, g, "Fabric", r=(0, 0, 5))
    b("gorra_copa", (0.9, 0.14, 0.94), (-0.04, yh + 0.6, -0.02), GOR2, g, "Fabric", r=(0, 0, 5))
    b("gorra_visera", (0.66, 0.06, 0.3), (-0.03, yh + 0.38, -0.5), GOR2, g, "Fabric", r=(-10, 0, 5))
    b("gorra_boton", (0.1, 0.06, 0.1), (-0.04, yh + 0.69, -0.02), LAT, g, "Metal")
    b("gorra_cinta", (0.84, 0.06, 0.84), (-0.03, yh + 0.38, 0.02), "#2A1D16", g, "Fabric", r=(0, 0, 5))
    b("tarjeta_prensa", (0.04, 0.22, 0.3), (0.42, yh + 0.48, -0.06), PERG, g, "Fabric", r=(0, 0, -8))
    b("tarjeta_sello", (0.045, 0.08, 0.08), (0.44, yh + 0.48, -0.12), CERA, g, "SmoothPlastic")
    b("cresta", (0.08, 0.16, 0.2), (0, yh + 0.74, 0.32), NEG, g, r=(30, 0, 0))
    piv = {"body": [0, 1.3, 0], "legL": [-0.24, 1.3, 0], "legR": [0.24, 1.3, 0], "armL": [-0.56, 2.32, 0], "armR": [0.56, 2.32, 0],
           "head": [0, 2.5, 0], "hair": [0, yh + 0.4, 0]}
    par = {"body": "Raiz", "legL": "body", "legR": "body", "armL": "body", "armR": "body", "head": "body", "hair": "head"}
    return M.guardar(piv, par, dict(arquetipo="humanoide", oficio="comentarista del Duelo de Líneas",
        personalidad="locutor de radio de los de antes: verborreico, dramático y coleccionista de frases; lo narra todo como una final histórica, apunta cada giro dorado en su libreta y adora el brillo (del latón, de los giros, de su monóculo)",
        silueta="urraca de plumaje negro con reflejo azul verdoso y pechera blanca, gorra de prensa con tarjeta, chaleco de rayas crema y granate, pajarita, monóculo, cola larguísima, megáfono de latón y libreta de reportero"))

# =====================================================================================  TOMASA REMACHES (humana)
def tomasa():
    M = Pj("tomasa_remaches", "Tomasa Remaches"); b = M.b
    PIEL, PIEL_O, PIEL_C, LAB = "#C49276", "#AE7E62", "#D3A386", "#9A5A4A"
    CANA, CANA2, CANA3 = "#BDB7AE", "#A8A198", "#D2CCC2"
    MONO, MONO2, MONO_O = "#4F5B66", "#5C6874", "#414B55"       # peto de mecánica (dril azul pizarra gastado)
    CAM, CAM2 = "#A8834F", "#8E6C3E"                            # camisa de cuadros ocre
    BOTA, SUELA, LAT, LAT2, HIE, CERA = "#4A3020", "#241912", "#B48F55", "#CDAE72", "#3A3532", "#7E2E25"
    CUE, TIZA, MAD = "#6A4A31", "#EAE4D6", "#5A3B28"
    for L, x in (("L", -0.28), ("R", 0.28)):
        g = "leg" + L
        b(f"pernera_{L}", (0.42, 0.66, 0.46), (x, 0.98, 0.02), MONO, g, "Fabric")
        b(f"pernera_vuelta_{L}", (0.46, 0.14, 0.5), (x, 0.62, 0.02), MONO2, g, "Fabric")
        b(f"rodillera_{L}", (0.3, 0.22, 0.04), (x, 1.0, -0.25), MONO_O, g, "Fabric")
        b(f"bota_{L}", (0.42, 0.5, 0.6), (x, 0.3, -0.06), BOTA, g, "Leather")
        b(f"bota_puntera_{L}", (0.38, 0.22, 0.16), (x, 0.12, -0.4), "#2E2018", g, "Metal")
        b(f"suela_{L}", (0.44, 0.08, 0.66), (x, 0.04, -0.07), SUELA, g, "Leather")
        b(f"cordones_{L}", (0.16, 0.24, 0.03), (x, 0.42, -0.37), "#C9B48A", g, "Fabric")
    g = "body"
    b("cadera", (0.92, 0.32, 0.6), (0, 1.36, 0.02), MONO, g, "Fabric")
    b("camisa", (0.9, 0.98, 0.58), (0, 1.94, 0), CAM, g, "Fabric")
    for j in range(4): b(f"cuadro_h_{j}", (0.92, 0.05, 0.6), (0, 1.58 + j*0.24, 0), CAM2, g, "Fabric")
    b("peto", (0.6, 0.66, 0.06), (0, 1.78, -0.3), MONO, g, "Fabric")
    b("peto_bolsillo", (0.3, 0.22, 0.04), (0, 1.86, -0.34), MONO2, g, "Fabric")
    b("peto_lapices", (0.04, 0.16, 0.04), (0.06, 2.02, -0.35), "#C9A23A", g, "Wood")
    b("peto_regla", (0.06, 0.24, 0.03), (-0.08, 2.02, -0.35), LAT2, g, "Metal")
    for L, k in (("L", -1), ("R", 1)):
        b(f"tirante_{L}", (0.12, 0.62, 0.04), (k*0.24, 2.18, -0.3), MONO, g, "Fabric")
        b(f"tirante_esp_{L}", (0.12, 0.9, 0.04), (k*0.2, 2.0, 0.3), MONO, g, "Fabric", r=(0, 0, 14*k))
        b(f"hebilla_{L}", (0.12, 0.1, 0.04), (k*0.24, 2.08, -0.33), LAT, g, "Metal")
    b("panuelo", (0.56, 0.16, 0.5), (0, 2.42, -0.02), CERA, g, "Fabric")
    b("panuelo_pico", (0.2, 0.2, 0.04), (0, 2.3, -0.27), CERA, g, "Fabric", r=(0, 0, 45))
    b("cuello", (0.34, 0.12, 0.3), (0, 2.5, 0), PIEL_O, g)
    # cinturón de herramientas: martillo, llave inglesa, bolsa de remaches
    b("cinto", (0.98, 0.12, 0.66), (0, 1.48, 0.02), CUE, g, "Leather")
    b("cinto_hebilla", (0.14, 0.12, 0.04), (0, 1.48, -0.32), LAT, g, "Metal")
    b("bolsa_remaches", (0.26, 0.28, 0.2), (-0.38, 1.34, -0.24), CUE, g, "Leather")
    for j in range(3): b(f"remache_{j}", (0.05, 0.05, 0.05), (-0.44 + j*0.06, 1.5, -0.24), LAT2, g, "Metal")
    b("martillo_mango", (0.07, 0.5, 0.07), (0.46, 1.24, -0.1), MAD, g, "Wood")
    b("martillo_cabeza", (0.24, 0.1, 0.1), (0.46, 1.52, -0.1), HIE, g, "Metal")
    b("llave_inglesa", (0.05, 0.42, 0.08), (0.42, 1.3, 0.24), "#8C8580", g, "Metal", r=(0, 0, -10))
    b("llave_boca", (0.1, 0.12, 0.1), (0.45, 1.53, 0.24), "#8C8580", g, "Metal")
    b("trapo", (0.2, 0.36, 0.04), (-0.2, 1.24, 0.33), "#B9A27A", g, "Fabric")
    for L, k in (("L", -1), ("R", 1)):
        g = "arm" + L; x = 0.6*k
        b(f"hombro_{L}", (0.34, 0.26, 0.38), (x, 2.3, 0), CAM, g, "Fabric")
        b(f"manga_{L}", (0.32, 0.36, 0.36), (x, 2.04, 0), CAM, g, "Fabric")
        b(f"remango_{L}", (0.34, 0.14, 0.38), (x, 1.82, 0), CAM2, g, "Fabric")
        b(f"antebrazo_{L}", (0.26, 0.34, 0.28), (x, 1.58, 0), PIEL, g)
        b(f"mano_{L}", (0.26, 0.24, 0.28), (x, 1.32, -0.02), PIEL_O, g)
        b(f"mancha_grasa_{L}", (0.27, 0.06, 0.14), (x, 1.46, -0.08), "#5A4A3E", g, transparency=0.3)
    b("tatuaje_ancla", (0.03, 0.12, 0.08), (-0.735, 1.6, -0.02), "#4E5A66", "armL")
    # aceitera de latón (mano derecha)
    g = "armR"; hx, hy, hz = 0.6, 1.3, -0.2
    b("aceitera", (0.28, 0.24, 0.28), (hx, hy, hz), LAT, g, "Metal")
    b("aceitera_tapa", (0.18, 0.06, 0.18), (hx, hy + 0.15, hz), LAT2, g, "Metal")
    b("aceitera_pico", (0.05, 0.05, 0.42), (hx, hy + 0.22, hz - 0.3), LAT2, g, "Metal", r=(-30, 0, 0))
    b("aceitera_gota", (0.05, 0.07, 0.05), (hx, hy + 0.27, hz - 0.54), "#3A2A14", g, "SmoothPlastic")
    # rodillo de tiza de mano (mano izquierda)
    g = "armL"; tx, ty, tz = -0.6, 1.26, -0.2
    b("rodillo_mango", (0.08, 0.08, 0.5), (tx, ty, tz - 0.1), MAD, g, "Wood")
    b("rodillo_horquilla", (0.3, 0.06, 0.06), (tx, ty, tz - 0.36), HIE, g, "Metal")
    b("rodillo", (0.26, 0.22, 0.22), (tx, ty - 0.04, tz - 0.44), TIZA, g, "SmoothPlastic")
    # cabeza: cara curtida, arrugas, lunar, cejas pobladas, gafas de soldar en la frente
    g = "head"; yh = 2.92
    b("cabeza", (0.8, 0.8, 0.76), (0, yh, 0), PIEL, g)
    b("mandibula", (0.74, 0.16, 0.7), (0, yh - 0.44, 0.0), PIEL_O, g)
    b("nariz", (0.16, 0.18, 0.14), (0, yh - 0.06, -0.42), PIEL_O, g)
    b("nariz_punta", (0.12, 0.08, 0.06), (0, yh - 0.13, -0.49), PIEL_C, g)
    for L, k in (("L", -1), ("R", 1)):
        b(f"ojo_{L}", (0.1, 0.1, 0.03), (k*0.18, yh + 0.04, -0.39), "#2A1D16", g)
        b(f"ojo_brillo_{L}", (0.03, 0.03, 0.02), (k*0.18 + 0.02, yh + 0.07, -0.405), "#FFFFFF", g)
        b(f"ceja_{L}", (0.24, 0.08, 0.05), (k*0.19, yh + 0.17, -0.39), CANA2, g, r=(0, 0, 10*k))
        b(f"arruga_{L}", (0.08, 0.02, 0.02), (k*0.31, yh + 0.02, -0.39), PIEL_O, g, r=(0, 0, -20*k))
        b(f"arruga2_{L}", (0.08, 0.02, 0.02), (k*0.31, yh - 0.03, -0.39), PIEL_O, g, r=(0, 0, 15*k))
        b(f"mejilla_{L}", (0.14, 0.08, 0.02), (k*0.24, yh - 0.12, -0.385), "#C47C68", g)
        b(f"oreja_{L}", (0.06, 0.22, 0.14), (k*0.42, yh, 0.02), PIEL_O, g)
        b(f"pendiente_{L}", (0.04, 0.06, 0.04), (k*0.44, yh - 0.14, 0.0), LAT2, g, "Metal")
    b("lunar", (0.04, 0.04, 0.02), (-0.2, yh - 0.22, -0.385), "#5A3A2A", g)
    b("boca", (0.26, 0.04, 0.03), (0, yh - 0.27, -0.385), LAB, g)
    b("boca_L", (0.05, 0.04, 0.03), (-0.15, yh - 0.25, -0.385), LAB, g, r=(0, 0, -25))
    b("surco_L", (0.02, 0.12, 0.02), (-0.2, yh - 0.2, -0.385), PIEL_O, g, r=(0, 0, 15))
    b("surco_R", (0.02, 0.12, 0.02), (0.2, yh - 0.2, -0.385), PIEL_O, g, r=(0, 0, -15))
    # pelo (hair): canas recogidas en moño con lápiz, gafas de soldar subidas a la frente
    g = "hair"
    b("pelo", (0.86, 0.3, 0.82), (0, yh + 0.38, 0.03), CANA, g, "Fabric")
    b("pelo_nuca", (0.84, 0.5, 0.3), (0, yh + 0.12, 0.3), CANA2, g, "Fabric")
    for L, k in (("L", -1), ("R", 1)):
        b(f"sien_{L}", (0.1, 0.36, 0.5), (k*0.43, yh + 0.16, 0.08), CANA2, g, "Fabric")
        b(f"mechon_{L}", (0.08, 0.26, 0.06), (k*0.36, yh + 0.12, -0.36), CANA3, g, "Fabric", r=(0, 0, 8*k))
    b("mono", (0.44, 0.4, 0.4), (0, yh + 0.56, 0.36), CANA, g, "Fabric")
    b("mono_2", (0.32, 0.3, 0.3), (0, yh + 0.62, 0.44), CANA3, g, "Fabric")
    b("mono_lapiz", (0.04, 0.04, 0.6), (0.06, yh + 0.66, 0.4), "#C9A23A", g, "Wood", r=(0, 40, 30))
    b("gafas_cinta", (0.88, 0.1, 0.86), (0, yh + 0.32, 0.02), "#3A2A20", g, "Leather")
    for L, k in (("L", -1), ("R", 1)):
        b(f"gafa_aro_{L}", (0.26, 0.24, 0.12), (k*0.17, yh + 0.38, -0.42), LAT, g, "Metal")
        b(f"gafa_cristal_{L}", (0.18, 0.16, 0.04), (k*0.17, yh + 0.38, -0.48), "#6A8A86", g, "Glass", transparency=0.3)
    b("gafa_puente", (0.1, 0.05, 0.06), (0, yh + 0.38, -0.44), LAT2, g, "Metal")
    piv = {"body": [0, 1.3, 0], "legL": [-0.28, 1.3, 0], "legR": [0.28, 1.3, 0], "armL": [-0.6, 2.34, 0], "armR": [0.6, 2.34, 0],
           "head": [0, 2.52, 0], "hair": [0, yh + 0.4, 0.05]}
    par = {"body": "Raiz", "legL": "body", "legR": "body", "armL": "body", "armR": "body", "head": "body", "hair": "head"}
    return M.guardar(piv, par, dict(arquetipo="humanoide", oficio="guardavías y mecánica de la pista",
        personalidad="veterana gruñona y práctica: cuarenta años pintando rayas y apretando remaches; refunfuña por cada rastro que tiene que borrar, pero se le escapa una lágrima con los finales ajustados y guarda caramelos para quien pierde",
        silueta="mujer mayor y recia con canas en moño atravesado por un lápiz, gafas de soldar en la frente, pañuelo granate, camisa de cuadros ocre remangada, peto de dril azul pizarra, cinturón de herramientas con martillo y llave, aceitera de latón y rodillo de tiza"))

if __name__ == "__main__":
    paco(); tomasa()
