# Personajes con contexto humano de La Campanería (estilo voxel de Parts como la novia, rig humanoide v2).
#  adelina_repiques : campanera veterana del pueblo (humana): bajita y redonda, moño blanco con horquillas de campanita, trompetilla
#                     enorme para oír, toquilla de lana a cuadros, guantes de cuerda, falda larga y zuecos; tira de la soga de la campana mayor.
#  gaspar_cigueno   : cigüeño cartero que vive en el nido de la torre (personaje con oficio humano): zancudo altísimo de patas rojas,
#                     pico naranja larguísimo, gorra y chaqueta de cartero, cartera de cuero cruzada llena de partituras enrolladas.
import json, os, sys, math
import numpy as np
sys.path.insert(0, "/workspace/mixing-line-v4/golems/_gen")
from comun import R, euler
OUT = "/workspace/mixing-line-v5/minijuegos-ritmo/5-campanas/personajes/modelo"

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



# =====================================================================================  ADELINA REPIQUES (campanera)
def adelina():
    M = Pj("adelina_repiques", "Adelina Repiques"); b = M.b
    PIEL, PIEL_O, PIEL_C, LAB = "#E2B496", "#CC9C80", "#ECC4A8", "#B0706A"
    CANA, CANA2 = "#F2EFEA", "#DCD7CF"
    TOQ, TOQ2, TOQ3 = "#B8443A", "#93332B", "#E8C860"          # toquilla a cuadros rojo/mostaza
    VES, VES2, FAL, FAL2 = "#2F3A5A", "#26304A", "#4A3A5E", "#3C2F4E"
    MAND, ZUE, ZUE2 = "#EDE4D2", "#9A6A3E", "#7A5230"
    CUER, CUER2, BRO, BRO2 = "#C8A86A", "#A88A50", "#B07A3A", "#D2A050"
    # piernas cortitas (casi ocultas por la falda) y zuecos de madera
    for L, x in (("L", -0.2), ("R", 0.2)):
        g = "leg" + L
        b(f"media_{L}", (0.26, 0.3, 0.28), (x, 0.42, 0.02), "#5A4A44", g, "Fabric")
        b(f"zueco_{L}", (0.32, 0.26, 0.54), (x, 0.13, -0.08), ZUE, g, "Wood")
        b(f"zueco_punta_{L}", (0.26, 0.14, 0.14), (x, 0.24, -0.34), ZUE2, g, "Wood", r=(20, 0, 0))
    # cuerpo redondo: falda larga acampanada (como una campana), mandil, toquilla de cuadros cruzada
    g = "body"
    b("falda_bajo", (1.06, 0.3, 0.86), (0, 0.66, 0.02), FAL, g, "Fabric")
    b("falda", (0.96, 0.4, 0.78), (0, 0.98, 0.02), FAL, g, "Fabric")
    b("falda_ribete", (1.08, 0.06, 0.88), (0, 0.52, 0.02), TOQ3, g, "Fabric")
    b("cintura", (0.92, 0.3, 0.72), (0, 1.3, 0.0), VES, g, "Fabric")
    b("pecho", (0.86, 0.42, 0.66), (0, 1.62, 0.0), VES, g, "Fabric")
    b("mandil", (0.6, 0.7, 0.05), (0, 1.0, -0.42), MAND, g, "Fabric")
    b("mandil_bolsillo", (0.3, 0.18, 0.04), (0.1, 0.9, -0.45), "#D8CDB6", g, "Fabric")
    b("mandil_campanilla", (0.08, 0.1, 0.08), (0.1, 1.02, -0.47), BRO2, g, "Metal")
    b("toquilla", (0.98, 0.34, 0.74), (0, 1.74, 0.02), TOQ, g, "Fabric")
    b("toquilla_pico", (0.42, 0.42, 0.05), (0, 1.5, 0.39), TOQ, g, "Fabric", r=(0, 0, 45))
    for j in range(5): b(f"cuadro_{j}", (0.04, 0.35, 0.76), (-0.4 + j*0.2, 1.74, 0.02), TOQ3 if j % 2 else TOQ2, g, "Fabric")
    for L, k in (("L", -1), ("R", 1)):
        b(f"toquilla_cruce_{L}", (0.14, 0.5, 0.05), (k*0.14, 1.46, -0.36), TOQ2, g, "Fabric", r=(0, 0, 24*k))
        for j in range(3): b(f"fleco_{L}{j}", (0.03, 0.12, 0.03), (k*(0.3 + j*0.05), 1.2, -0.36), TOQ3, g, "Fabric")
    b("broche", (0.1, 0.1, 0.04), (0, 1.36, -0.39), BRO2, g, "Metal", r=(0, 0, 45))
    b("cuello", (0.24, 0.08, 0.24), (0, 1.94, 0), PIEL_O, g)
    # brazos con guantes de cuerda (palmas de esparto) y soga enrollada en la izquierda
    for L, k in (("L", -1), ("R", 1)):
        g = "arm" + L; x = 0.56*k
        b(f"hombro_{L}", (0.28, 0.24, 0.32), (x, 1.74, 0), TOQ, g, "Fabric")
        b(f"manga_{L}", (0.26, 0.3, 0.28), (x, 1.5, 0), VES, g, "Fabric")
        b(f"puno_{L}", (0.28, 0.06, 0.3), (x, 1.33, 0), VES2, g, "Fabric")
        b(f"guante_{L}", (0.24, 0.24, 0.26), (x, 1.18, -0.02), CUER, g, "Fabric")
        b(f"guante_vuelta_{L}", (0.27, 0.07, 0.29), (x, 1.3, -0.02), CUER2, g, "Fabric")
        for j in range(2): b(f"guante_trenza_{L}{j}", (0.25, 0.025, 0.27), (x, 1.12 + j*0.08, -0.02), CUER2, g, "Fabric")
    g = "armL"; tx, ty, tz = -0.56, 1.12, -0.18
    for j in range(3): b(f"soga_vuelta_{j}", (0.1, 0.36, 0.36), (tx - 0.12 + j*0.06, ty - 0.02, tz), CUER if j % 2 else CUER2, g, "Fabric", r=(0, 0, 0))
    b("soga_cabo", (0.06, 0.34, 0.06), (tx, ty - 0.3, tz - 0.06), CUER, g, "Fabric")
    # campanilla de mano (derecha): la usa para marcar el «din-don»
    g = "armR"; hx, hy, hz = 0.56, 1.1, -0.16
    b("campanilla_mango", (0.07, 0.24, 0.07), (hx, hy + 0.1, hz), "#7A5230", g, "Wood")
    b("campanilla", (0.2, 0.18, 0.2), (hx, hy - 0.1, hz), BRO2, g, "Metal")
    b("campanilla_labio", (0.26, 0.05, 0.26), (hx, hy - 0.2, hz), BRO, g, "Metal")
    # cabeza: carita redonda arrugada, ojos pícaros entrecerrados, mofletes rojos, boca abierta de gritar
    g = "head"; yh = 2.28
    b("cabeza", (0.7, 0.66, 0.66), (0, yh, 0), PIEL, g)
    b("mofletes", (0.76, 0.26, 0.6), (0, yh - 0.16, -0.02), PIEL, g)
    b("nariz", (0.14, 0.14, 0.12), (0, yh - 0.04, -0.37), PIEL_C, g)
    for L, k in (("L", -1), ("R", 1)):
        b(f"ojo_{L}", (0.12, 0.04, 0.03), (k*0.16, yh + 0.07, -0.335), "#2A1D16", g)
        b(f"pata_gallo_{L}", (0.06, 0.02, 0.02), (k*0.27, yh + 0.05, -0.333), PIEL_O, g, r=(0, 0, 20*k))
        b(f"ceja_{L}", (0.16, 0.05, 0.04), (k*0.16, yh + 0.17, -0.335), CANA, g, "Fabric", r=(0, 0, 10*k))
        b(f"moflete_{L}", (0.14, 0.1, 0.02), (k*0.24, yh - 0.12, -0.335), "#E07C6A", g)
        b(f"oreja_{L}", (0.06, 0.2, 0.12), (k*0.36, yh, 0.02), PIEL_O, g)
        b(f"pendiente_{L}", (0.06, 0.07, 0.06), (k*0.37, yh - 0.15, 0.0), BRO2, g, "Metal")
    b("trompetilla_tubo", (0.3, 0.08, 0.08), (0.52, yh - 0.02, 0.02), BRO, g, "Metal")
    b("trompetilla_codo", (0.12, 0.2, 0.12), (0.7, yh - 0.08, 0.02), BRO, g, "Metal")
    b("trompetilla_cono", (0.18, 0.26, 0.26), (0.82, yh - 0.12, 0.02), BRO2, g, "Metal")
    b("trompetilla_campana", (0.12, 0.46, 0.46), (0.95, yh - 0.14, 0.02), BRO2, g, "Metal")
    b("trompetilla_filo", (0.04, 0.52, 0.52), (1.02, yh - 0.14, 0.02), BRO, g, "Metal")
    b("trompetilla_boca", (0.02, 0.36, 0.36), (1.045, yh - 0.14, 0.02), "#3A2A1A", g, "SmoothPlastic")
    b("gafas_aro_L", (0.18, 0.15, 0.03), (-0.16, yh + 0.07, -0.35), "#5A4A3A", g, "Metal")
    b("gafas_aro_R", (0.18, 0.15, 0.03), (0.16, yh + 0.07, -0.35), "#5A4A3A", g, "Metal")
    for L, k in (("L", -1), ("R", 1)): b(f"gafas_cristal_{L}", (0.13, 0.1, 0.02), (k*0.16, yh + 0.07, -0.365), "#CFE0E0", g, "Glass", transparency=0.55)
    b("boca", (0.2, 0.1, 0.03), (0, yh - 0.22, -0.335), "#6A2A26", g)
    b("labio", (0.22, 0.03, 0.03), (0, yh - 0.16, -0.34), LAB, g)
    b("arruga_frente", (0.26, 0.02, 0.02), (0, yh + 0.24, -0.335), PIEL_O, g)
    # pelo: moño blanco enorme con horquillas de campanita + pañuelo
    g = "hair"
    b("pelo_base", (0.74, 0.22, 0.7), (0, yh + 0.32, 0.03), CANA, g, "Fabric")
    b("pelo_nuca", (0.72, 0.36, 0.24), (0, yh + 0.06, 0.26), CANA2, g, "Fabric")
    for L, k in (("L", -1), ("R", 1)): b(f"sien_{L}", (0.08, 0.26, 0.4), (k*0.36, yh + 0.12, 0.06), CANA, g, "Fabric")
    b("mono", (0.56, 0.46, 0.5), (0, yh + 0.62, 0.12), CANA, g, "Fabric")
    b("mono_vuelta", (0.42, 0.18, 0.4), (0, yh + 0.88, 0.12), CANA2, g, "Fabric", r=(0, 45, 0))
    for j, (x, z) in enumerate(((-0.24, -0.04), (0.26, 0.0), (0.02, 0.36))):
        b(f"horquilla_{j}", (0.03, 0.03, 0.22), (x, yh + 0.72, z), "#4A4040", g, "Metal", r=(0, 0, 20 if x < 0 else -20))
        b(f"horquilla_campana_{j}", (0.11, 0.12, 0.11), (x * 1.15, yh + 0.82, z - 0.1), BRO2, g, "Metal")
    piv = {"body": [0, 0.56, 0], "legL": [-0.2, 0.56, 0], "legR": [0.2, 0.56, 0], "armL": [-0.56, 1.78, 0], "armR": [0.56, 1.78, 0],
           "head": [0, 1.94, 0], "hair": [0, yh + 0.4, 0.05]}
    par = {"body": "Raiz", "legL": "body", "legR": "body", "armL": "body", "armR": "body", "head": "body", "hair": "head"}
    return M.guardar(piv, par, dict(arquetipo="humanoide", oficio="campanera veterana del pueblo; toca la campana mayor y lleva la cuenta del repique",
        personalidad="abuelita diminuta, medio sorda de tantos años de campanas: lo grita todo, apunta la trompetilla hacia quien no habla, cuenta el compás en «din-don» con un ritmo perfecto y por cada canción tiene la historia de una boda que repicó; adora a los novatos y les regaña con cariño",
        silueta="ancianita bajita y redonda como una campana: moño blanco enorme con horquillas de campanita, gafitas redondas, mofletes rojos, toquilla de cuadros rojo y mostaza con flecos, vestido azul noche con falda acampanada y mandil, zuecos de madera, guantes de cuerda, trompetilla gigante de latón pegada a la oreja, campanilla de mano y la soga enrollada en la otra"))

# =====================================================================================  GASPAR CIGÜEÑO (cartero)
def gaspar():
    M = Pj("gaspar_cigueno", "Gaspar Cigüeño"); b = M.b
    PLU, PLU2, NEG, NEG2 = "#F2F0EA", "#DCD8CE", "#1E1C20", "#34303A"
    PATA, PATA2, PICO, PICO2 = "#D9502E", "#B8401F", "#EE8A2E", "#D06E1E"
    CHA, CHA2, GOR, GOR2 = "#2E5A8A", "#244A72", "#2E5A8A", "#1E3C5E"
    CUE, CUE2, LAT, PAP, PAP2 = "#8A5A32", "#6E4626", "#D2B060", "#F1E8D2", "#D9CCAA"
    # patas larguísimas rojas con rodilla al revés y pies palmeados
    for L, x in (("L", -0.2), ("R", 0.2)):
        g = "leg" + L
        b(f"muslo_{L}", (0.22, 0.4, 0.24), (x, 1.62, 0.04), PLU2, g, "Fabric")
        b(f"pata_alta_{L}", (0.1, 0.7, 0.1), (x, 1.12, 0.06), PATA, g, "SmoothPlastic")
        b(f"rodilla_{L}", (0.14, 0.14, 0.14), (x, 0.76, 0.08), PATA2, g, "SmoothPlastic")
        b(f"pata_baja_{L}", (0.1, 0.62, 0.1), (x, 0.4, 0.02), PATA, g, "SmoothPlastic")
        b(f"pie_{L}", (0.34, 0.06, 0.4), (x, 0.03, -0.1), PATA, g, "SmoothPlastic")
        for j in (-1, 0, 1): b(f"dedo_{L}{j}", (0.06, 0.05, 0.16), (x + j*0.12, 0.03, -0.34), PATA2, g, "SmoothPlastic", r=(0, j*18, 0))
    # cuerpo de plumas blancas con chaqueta azul de cartero abierta, cola negra, cartera cruzada
    g = "body"
    b("cuerpo", (0.78, 0.9, 0.7), (0, 2.25, 0.02), PLU, g, "Fabric")
    b("pecho_plumas", (0.5, 0.5, 0.06), (0, 2.25, -0.36), PLU2, g, "Fabric")
    b("chaqueta", (0.84, 0.8, 0.66), (0, 2.3, 0.08), CHA, g, "Fabric")
    for L, k in (("L", -1), ("R", 1)):
        b(f"chaqueta_frente_{L}", (0.16, 0.8, 0.05), (k*0.33, 2.3, -0.27), CHA, g, "Fabric")
        b(f"solapa_{L}", (0.12, 0.3, 0.04), (k*0.24, 2.56, -0.3), CHA2, g, "Fabric", r=(0, 0, -18*k))
        for j in range(3): b(f"boton_{L}{j}", (0.05, 0.05, 0.03), (k*0.33, 2.0 + j*0.2, -0.3), LAT, g, "Metal")
    b("chaqueta_bajo", (0.88, 0.14, 0.7), (0, 1.86, 0.08), CHA2, g, "Fabric")
    b("cola", (0.5, 0.2, 0.4), (0, 1.92, 0.52), NEG, g, "Fabric", r=(-25, 0, 0))
    b("cola_punta", (0.36, 0.1, 0.24), (0, 1.84, 0.74), NEG2, g, "Fabric", r=(-30, 0, 0))
    b("bandolera", (0.1, 1.0, 0.72), (0, 2.3, 0.06), CUE2, g, "Leather", r=(0, 0, 38))
    b("cartera", (0.62, 0.48, 0.24), (0.42, 1.78, -0.22), CUE, g, "Leather")
    b("cartera_tapa", (0.64, 0.2, 0.26), (0.42, 1.94, -0.23), CUE2, g, "Leather")
    b("cartera_hebilla", (0.1, 0.1, 0.03), (0.42, 1.88, -0.37), LAT, g, "Metal")
    for j, (x, h) in enumerate(((0.26, 0.42), (0.4, 0.5), (0.56, 0.36))):
        b(f"partitura_{j}", (0.08, h, 0.08), (x, 2.0 + h/2, -0.2), PAP if j != 1 else PAP2, g, "Fabric")
        b(f"partitura_lazo_{j}", (0.1, 0.04, 0.1), (x, 2.08 + h/2 - 0.1, -0.2), "#B8443A", g, "Fabric")
    b("cuello_largo", (0.24, 0.5, 0.26), (0, 2.88, -0.04), PLU, g, "Fabric")
    # alas-brazos: blancas con remeras negras; mano-plumas
    for L, k in (("L", -1), ("R", 1)):
        g = "arm" + L; x = 0.5*k
        b(f"hombro_{L}", (0.26, 0.26, 0.38), (x, 2.58, 0.06), CHA, g, "Fabric")
        b(f"manga_{L}", (0.24, 0.5, 0.34), (x, 2.24, 0.06), CHA, g, "Fabric")
        b(f"bocamanga_{L}", (0.26, 0.08, 0.36), (x, 1.98, 0.06), CHA2, g, "Fabric")
        b(f"ala_blanca_{L}", (0.18, 0.3, 0.4), (x, 1.8, 0.1), PLU, g, "Fabric")
        b(f"remeras_{L}", (0.14, 0.32, 0.46), (x, 1.56, 0.14), NEG, g, "Fabric")
        for j in range(3): b(f"remera_dedo_{L}{j}", (0.08, 0.16, 0.08), (x, 1.36, -0.02 + j*0.13), NEG2, g, "Fabric")
    # carta en la mano derecha (ala)
    g = "armR"
    b("carta", (0.06, 0.26, 0.36), (0.6, 1.5, -0.2), PAP, g, "Fabric")
    b("carta_sello", (0.07, 0.08, 0.08), (0.6, 1.56, -0.32), "#B8443A", g, "SmoothPlastic")
    # cabeza: blanca, ojos con antifaz negro, pico larguísimo naranja
    g = "head"; yh = 3.36
    b("cabeza", (0.5, 0.48, 0.52), (0, yh, -0.02), PLU, g, "Fabric")
    for L, k in (("L", -1), ("R", 1)):
        b(f"antifaz_{L}", (0.1, 0.14, 0.22), (k*0.25, yh + 0.04, -0.12), NEG, g, "Fabric")
        b(f"ojo_{L}", (0.03, 0.1, 0.1), (k*0.305, yh + 0.05, -0.14), "#F4EEDC", g)
        b(f"pupila_{L}", (0.02, 0.06, 0.05), (k*0.32, yh + 0.05, -0.16), "#120E0C", g)
        b(f"ceja_{L}", (0.04, 0.04, 0.16), (k*0.3, yh + 0.15, -0.14), NEG2, g, r=(-14, 0, 0))
    b("pico_base", (0.2, 0.18, 0.26), (0, yh - 0.04, -0.38), PICO2, g, "SmoothPlastic")
    b("pico", (0.14, 0.12, 0.62), (0, yh - 0.04, -0.8), PICO, g, "SmoothPlastic")
    b("pico_punta", (0.08, 0.08, 0.2), (0, yh - 0.06, -1.18), PICO2, g, "SmoothPlastic", r=(10, 0, 0))
    b("pico_raya", (0.15, 0.02, 0.7), (0, yh - 0.08, -0.78), PICO2, g, "SmoothPlastic")
    # gorra de cartero con visera y chapa
    g = "hair"
    b("gorra", (0.56, 0.24, 0.56), (0, yh + 0.34, 0.0), GOR, g, "Fabric")
    b("gorra_copa", (0.6, 0.08, 0.6), (0, yh + 0.48, 0.0), GOR2, g, "Fabric")
    b("gorra_visera", (0.48, 0.05, 0.22), (0, yh + 0.24, -0.36), "#141414", g, "Leather", r=(-8, 0, 0))
    b("gorra_chapa", (0.14, 0.1, 0.03), (0, yh + 0.36, -0.29), LAT, g, "Metal")
    b("gorra_cinta", (0.58, 0.05, 0.58), (0, yh + 0.26, 0.0), "#B8443A", g, "Fabric")
    b("pluma_nuca", (0.08, 0.24, 0.14), (0, yh + 0.1, 0.3), PLU2, g, "Fabric", r=(30, 0, 0))
    piv = {"body": [0, 1.84, 0], "legL": [-0.2, 1.84, 0], "legR": [0.2, 1.84, 0], "armL": [-0.5, 2.62, 0.06], "armR": [0.5, 2.62, 0.06],
           "head": [0, 3.1, 0], "hair": [0, yh + 0.3, 0.0]}
    par = {"body": "Raiz", "legL": "body", "legR": "body", "armL": "body", "armR": "body", "head": "body", "hair": "head"}
    return M.guardar(piv, par, dict(arquetipo="humanoide", oficio="cartero del pueblo; vive en el nido de la torre y reparte las partituras de cada canción",
        personalidad="cigüeño puntualísimo y melodramático: llega siempre con un minuto de adelanto, suspira por su tierra lejana cada vez que suena una canción lenta, crotorea con el pico al compás como unas castañuelas y se toma muy a pecho que nadie pierda una partitura",
        silueta="cigüeño altísimo y zancudo de plumas blancas con patas rojas larguísimas y pies palmeados, antifaz negro, pico naranja larguísimo, gorra azul de cartero con visera y chapa, chaqueta azul abierta con botones de latón, cola negra, alas con remeras negras, cartera de cuero cruzada repleta de partituras enrolladas con lazo y una carta en el ala"))

if __name__ == "__main__":
    adelina(); gaspar()
