# Los dos golems giradores de «La Comba de los Golems» (pareja cómica, contraste bajito/ancho vs. altísima/flaca):
#  · Golem Cabrestante — «Tío Molinete»: barril-cabrestante de roble con cuerda enrollada en la panza, antebrazos enormes
#    con poleas por manos, barba de cuerda trenzada, ojos de ojo de buey y un molinete de latón que gira en la coronilla.
#  · Golem Campanario — «Doña Badajo»: torre-campanario sobre zancos, campana viva en el pecho (crit1), tejadillo de pizarra
#    por hombros, cabecita-linterna con chapitel y veleta (crit2) y dos trenzas de cuerda; brazos larguísimos.
# Mismo formato que golems/_gen (Modelo.b, pivotes, JSON rig=2) -> personajes/modelo/golem_<n>.json
import sys, math
sys.path.insert(0, "/workspace/mixing-line-v4/golems/_gen")
import comun
OUT = "/workspace/mixing-line-v5/minijuegos-ritmo/2-comba/personajes"
comun.RAIZ = OUT
from comun import Modelo

ROB, ROB2, ROB3, OSC = "#6B4A2E", "#7D5836", "#57391F", "#2E1F15"
LAT, LAT2, COB, HIE = "#B48F55", "#CDAE72", "#9A5E3A", "#3A3532"
CUE, CUE2, CERA, CERA2 = "#B9A27A", "#9C8560", "#8E3329", "#6E2620"
OJO, PIE, PIE2, PIZ, PIZ2 = "#F0B85A", "#8C8072", "#776C60", "#3F4247", "#34373C"

def cabrestante():
    M = Modelo("cabrestante", "Golem Cabrestante")
    b = M.b
    # ---- piernas cortas y gruesas
    for L, k in (("L", -1), ("R", 1)):
        g = "leg" + L; x = 1.0*k
        b(f"pie_{L}", (1.55, 0.36, 1.95), (x, 0.18, -0.15), OSC, g, "Wood")
        b(f"pie_clavos_{L}", (1.3, 0.1, 0.22), (x, 0.4, -0.98), LAT, g, "Metal")
        b(f"pierna_{L}", (1.3, 0.85, 1.3), (x, 0.78, 0.0), ROB2, g, "Wood")
        b(f"tobillera_{L}", (1.4, 0.18, 1.4), (x, 0.46, 0.0), LAT, g, "Metal")
        b(f"rodilla_{L}", (1.36, 0.16, 1.36), (x, 1.12, 0.0), HIE, g, "Metal")
    # ---- barril-cabrestante (cuerpo)
    g = "body"; y0, y1 = 1.3, 4.7
    yc = (y0 + y1)/2
    b("barril_nucleo", (3.5, y1 - y0, 2.9), (0, yc, 0), ROB, g, "Wood")
    b("barril_duelas_fb", (3.0, y1 - y0 - 0.1, 3.3), (0, yc, 0), ROB2, g, "Wood")
    b("barril_duelas_lr", (3.9, y1 - y0 - 0.1, 2.4), (0, yc, 0), ROB3, g, "Wood")
    for j, y in enumerate((y0 + 0.25, y1 - 0.25)):
        b(f"aro_fb_{j}", (3.1, 0.2, 3.4), (0, y, 0), LAT, g, "Metal")
        b(f"aro_lr_{j}", (4.0, 0.2, 2.5), (0, y, 0), LAT, g, "Metal")
    for j in range(4):    # cuerda enrollada en la cintura
        y = 2.45 + j*0.24; col = CUE if j % 2 == 0 else CUE2
        b(f"cuerda_fb_{j}", (3.08, 0.2, 3.42), (0, y, 0), col, g, "Fabric")
        b(f"cuerda_lr_{j}", (4.02, 0.2, 2.52), (0, y, 0), col, g, "Fabric")
    b("cuerda_cabo", (0.22, 1.1, 0.22), (0.95, 2.05, -1.72), CUE, g, "Fabric", r=(0, 0, 18))
    b("cuerda_cabo_nudo", (0.36, 0.3, 0.36), (1.1, 1.5, -1.74), CUE2, g, "Fabric")
    b("sombrerete", (4.1, 0.4, 3.5), (0, 4.9, 0), OSC, g, "Wood")
    b("sombrerete_filo", (4.2, 0.1, 3.6), (0, 4.72, 0), LAT, g, "Metal")
    b("placa", (1.0, 0.7, 0.08), (0, 3.85, -1.7), LAT2, g, "Metal")
    b("placa_sello", (0.46, 0.46, 0.1), (0, 3.85, -1.75), CERA, g, "SmoothPlastic", r=(0, 0, 45))
    b("placa_sello_c", (0.22, 0.22, 0.06), (0, 3.85, -1.81), CERA2, g, "SmoothPlastic", r=(0, 0, 45))
    for L, k in (("L", -1), ("R", 1)):
        b(f"remache_s_{L}", (0.14, 0.14, 0.06), (k*1.25, 4.45, -1.72), LAT2, g, "Metal")
        b(f"remache_i_{L}", (0.14, 0.14, 0.06), (k*1.25, 1.55, -1.72), LAT2, g, "Metal")
    # eje de la rueda (espalda)
    b("rueda_eje", (0.5, 0.5, 0.4), (0, 3.0, 1.8), LAT, g, "Metal")
    # ---- rueda de molinete en la espalda (crit1)
    g = "crit1"; zr = 2.05
    b("rueda_cubo", (0.7, 0.7, 0.3), (0, 3.0, zr), LAT2, g, "Metal")
    for i in range(6):
        a = 30*i
        b(f"rueda_radio_{i}", (0.18, 2.6, 0.16), (0, 3.0, zr + 0.02), ROB2, g, "Wood", r=(0, 0, a))
        ra = math.radians(a); x, y = -1.45*math.sin(ra), 3.0 + 1.45*math.cos(ra)
        b(f"rueda_cabilla_{i}", (0.22, 0.22, 0.5), (x, y, zr + 0.2), LAT, g, "Metal")
        x2, y2 = 1.45*math.sin(ra), 3.0 - 1.45*math.cos(ra)
        b(f"rueda_cabilla_b{i}", (0.22, 0.22, 0.5), (x2, y2, zr + 0.2), LAT, g, "Metal")
    for i in range(8):
        a = 22.5 + 45*i; ra = math.radians(a)
        b(f"rueda_aro_{i}", (0.78, 0.2, 0.18), (1.0*math.cos(ra), 3.0 + 1.0*math.sin(ra), zr + 0.04), LAT, g, "Metal", r=(0, 0, a + 90))
    # ---- cabeza ancha y achatada (sin cuello)
    g = "head"; yh = 5.85; hz = -0.6; zf = -1.05 + hz
    b("cabeza", (2.5, 1.35, 2.05), (0, yh, hz), ROB2, g, "Wood")
    b("cabeza_banda", (2.56, 0.16, 2.11), (0, yh + 0.55, hz), LAT, g, "Metal")
    b("cabeza_nuca", (2.2, 1.0, 0.8), (0, yh - 0.1, 0.6), ROB3, g, "Wood")
    b("cara", (2.2, 0.95, 0.06), (0, yh - 0.05, zf - 0.01), ROB3, g, "Wood")
    for L, k in (("L", -1), ("R", 1)):
        x = 0.58*k; ye = yh + 0.12
        b(f"ojo_marco_s_{L}", (0.66, 0.1, 0.1), (x, ye + 0.3, zf - 0.06), LAT2, g, "Metal")
        b(f"ojo_marco_i_{L}", (0.66, 0.1, 0.1), (x, ye - 0.3, zf - 0.06), LAT2, g, "Metal")
        b(f"ojo_marco_l_{L}", (0.1, 0.66, 0.1), (x - 0.3, ye, zf - 0.06), LAT2, g, "Metal")
        b(f"ojo_marco_r_{L}", (0.1, 0.66, 0.1), (x + 0.3, ye, zf - 0.06), LAT2, g, "Metal")
        b(f"ojo_{L}", (0.5, 0.5, 0.05), (x, ye, zf - 0.04), OJO, g, "Neon")
        b(f"pupila_{L}", (0.2, 0.22, 0.04), (x + 0.04*k, ye - 0.02, zf - 0.08), OSC, g, "SmoothPlastic")
        b(f"ojo_remache_{L}", (0.1, 0.1, 0.06), (x + 0.3*k, ye + 0.3, zf - 0.1), LAT, g, "Metal")
        b(f"ceja_{L}", (0.8, 0.22, 0.22), (x + 0.04*k, yh + 0.62, zf - 0.1), OSC, g, "Wood", r=(0, 0, 10*k))
    b("nariz", (0.42, 0.36, 0.3), (0, yh - 0.24, zf - 0.15), ROB, g, "Wood")
    b("boca", (0.7, 0.1, 0.05), (0, yh - 0.47, zf - 0.04), OSC, g)
    # barba de cuerda (rollos que bajan por el pecho)
    for j, (w, y) in enumerate(((2.0, yh - 0.66), (1.7, yh - 0.9), (1.3, yh - 1.12))):
        b(f"barba_{j}", (w, 0.26, 0.5), (0, y - 0.02, zf - 0.12 - j*0.06), CUE if j % 2 == 0 else CUE2, g, "Fabric")
    for L, k in (("L", -1), ("R", 1)):
        b(f"barba_trenza_{L}", (0.26, 0.8, 0.26), (k*0.4, yh - 1.6, zf - 0.28), CUE2, g, "Fabric", r=(0, 0, 8*k))
        b(f"barba_anilla_{L}", (0.34, 0.16, 0.34), (k*0.45, yh - 1.95, zf - 0.28), LAT2, g, "Metal")
    # ---- molinete de latón en la coronilla (crit2)
    g = "crit2"; ym = 6.85
    b("molinete_tambor", (0.9, 0.5, 0.9), (0, ym, hz), LAT, g, "Metal")
    b("molinete_tapa", (0.6, 0.18, 0.6), (0, ym + 0.33, hz), LAT2, g, "Metal")
    b("molinete_barra_x", (2.6, 0.16, 0.16), (0, ym + 0.1, hz), ROB2, g, "Wood")
    b("molinete_barra_z", (0.16, 0.16, 2.6), (0, ym + 0.1, hz), ROB2, g, "Wood")
    for (x, z) in ((1.3, 0), (-1.3, 0), (0, 1.3), (0, -1.3)):
        b(f"molinete_pomo_{x}_{z}", (0.26, 0.26, 0.26), (x, ym + 0.1, z + hz), CERA, g, "SmoothPlastic")
    # ---- brazos: hombro de latón, antebrazo enorme, mano-polea
    for L, k in (("L", -1), ("R", 1)):
        g = "arm" + L; x = 2.5*k
        b(f"hombro_{L}", (1.15, 1.05, 1.15), (x, 4.35, 0), LAT, g, "Metal")
        b(f"brazo_{L}", (0.8, 0.95, 0.85), (x, 3.45, 0), ROB3, g, "Wood")
        b(f"antebrazo_{L}", (1.35, 1.25, 1.35), (x + 0.05*k, 2.35, -0.05), ROB2, g, "Wood")
        b(f"antebrazo_veta_{L}", (0.08, 1.1, 1.38), (x + 0.4*k, 2.35, -0.05), ROB3, g, "Wood")
        b(f"guantelete_{L}", (1.45, 0.24, 1.45), (x + 0.05*k, 1.8, -0.05), LAT, g, "Metal")
        b(f"polea_{L}", (0.8, 0.8, 0.95), (x + 0.05*k, 1.3, -0.05), OSC, g, "Wood")
        b(f"polea_rueda_{L}", (0.86, 0.5, 0.5), (x + 0.05*k, 1.25, -0.05), LAT2, g, "Metal")
        b(f"polea_gancho_{L}", (0.18, 0.4, 0.18), (x + 0.05*k, 0.75, -0.05), HIE, g, "Metal")
    M.piv = {"body": [0, 1.3, 0], "legL": [-1.0, 1.3, 0], "legR": [1.0, 1.3, 0], "head": [0, 5.1, 0],
             "armL": [-2.5, 4.4, 0], "armR": [2.5, 4.4, 0], "crit1": [0, 3.0, zr], "crit2": [0, ym, hz]}
    M.par = {"body": "Raiz", "legL": "body", "legR": "body", "head": "body", "armL": "body", "armR": "body",
             "crit1": "body", "crit2": "head"}
    M.crit = {"crit1": {"tipo": "rueda", "modo": "fijo"}, "crit2": {"tipo": "molinete", "modo": "fijo"}}
    return M

INFO_A = dict(numero=102, bioma="Minijuego · La Comba de los Golems", arquetipo="bipedo",
              silueta="barril-cabrestante bajito y ancho con cuerda enrollada en la panza, antebrazos enormes con poleas, barba de cuerda, ojos de buey y molinete en la coronilla; rueda de timón a la espalda",
              personalidad="bonachón, fortachón y despistado; se ríe a carcajadas de todo (también de sí mismo) y anima a quien tropieza",
              rasgo="la rueda de la espalda y el molinete de la cabeza giran con la cuerda",
              animacion=dict(tempo=0.9, energia=1.0, marcha="pesada", saludo="brazos_arriba", feliz="carcajada", idle="bonachon"),
              paleta=dict(base=ROB, claro=ROB2, oscuro=OSC, laton=LAT, cera=CERA, ojo=OJO, cuerda=CUE), version=2)

def campanario():
    M = Modelo("campanario", "Golem Campanario")
    b = M.b
    # ---- zancos largos
    for L, k in (("L", -1), ("R", 1)):
        g = "leg" + L; x = 0.62*k
        b(f"pie_{L}", (0.95, 0.3, 1.5), (x, 0.15, -0.18), PIZ2, g, "Slate")
        b(f"pie_contrafuerte_{L}", (0.7, 0.4, 0.5), (x, 0.45, 0.25), PIE2, g, "Slate")
        b(f"espinilla_{L}", (0.5, 2.2, 0.55), (x, 1.45, 0), ROB3, g, "Wood")
        b(f"espinilla_anillo_{L}", (0.62, 0.14, 0.66), (x, 0.8, 0), LAT, g, "Metal")
        b(f"rodilla_{L}", (0.66, 0.24, 0.7), (x, 2.62, 0), LAT, g, "Metal")
        b(f"muslo_{L}", (0.58, 1.55, 0.62), (x, 3.5, 0), ROB2, g, "Wood")
    # ---- cuerpo: base de sillería + cuerpo de campanas abierto + tejadillo
    g = "body"
    b("cadera", (1.75, 0.45, 1.4), (0, 4.42, 0), OSC, g, "Wood")
    b("cinturon", (1.85, 0.2, 1.5), (0, 4.62, 0), CUE, g, "Fabric")
    for L, k in (("L", -1), ("R", 1)):
        b(f"borla_{L}", (0.18, 0.7, 0.18), (k*0.55, 4.25, -0.8), CUE2, g, "Fabric")
        b(f"borla_nudo_{L}", (0.28, 0.2, 0.28), (k*0.55, 4.62, -0.8), LAT2, g, "Metal")
    b("silleria", (1.95, 1.2, 1.6), (0, 5.3, 0), PIE, g, "Slate")
    for j, y in enumerate((5.0, 5.4, 5.8)):
        b(f"junta_{j}", (1.97, 0.05, 1.62), (0, y, 0), PIE2, g, "Slate")
    b("puertecita", (0.55, 0.75, 0.06), (0, 5.15, -0.81), ROB3, g, "Wood")
    b("puertecita_arco", (0.35, 0.2, 0.06), (0, 5.6, -0.81), ROB3, g, "Wood")
    b("puertecita_pomo", (0.08, 0.08, 0.06), (0.15, 5.1, -0.85), LAT2, g, "Metal")
    b("cornisa", (2.15, 0.2, 1.8), (0, 5.98, 0), LAT, g, "Metal")
    yb0, yb1 = 6.08, 8.1
    for (sx, sz) in ((-1, -1), (1, -1), (-1, 1), (1, 1)):
        b(f"pilar_{sx}_{sz}", (0.32, yb1 - yb0, 0.32), (sx*0.84, (yb0 + yb1)/2, sz*0.66), ROB2, g, "Wood")
    b("fondo_campanario", (1.5, yb1 - yb0, 0.12), (0, (yb0 + yb1)/2, 0.66), OSC, g, "Wood")
    for sx in (-1, 1):
        b(f"lado_campanario_{sx}", (0.1, (yb1 - yb0)*0.55, 1.1), (sx*0.84, yb0 + 0.55, 0), ROB3, g, "Wood")
    b("arco_frente", (1.7, 0.3, 0.3), (0, yb1 - 0.15, -0.66), ROB, g, "Wood")
    b("arco_frente2", (1.1, 0.16, 0.3), (0, yb1 - 0.38, -0.66), ROB, g, "Wood")
    b("viga_campana", (1.4, 0.2, 0.2), (0, yb1 - 0.2, 0), HIE, g, "Metal")
    b("barandilla", (1.7, 0.12, 0.12), (0, yb0 + 0.42, -0.68), LAT, g, "Metal")
    for j in range(4):
        b(f"barandilla_barrote_{j}", (0.07, 0.36, 0.07), (-0.6 + j*0.4, yb0 + 0.22, -0.68), LAT, g, "Metal")
    for j, (w, d, y) in enumerate(((2.5, 2.0, 8.2), (2.0, 1.6, 8.42), (1.45, 1.2, 8.62))):
        b(f"tejado_{j}", (w, 0.24, d), (0, y, 0), PIZ if j % 2 == 0 else PIZ2, g, "Slate")
    b("tejado_filo", (2.56, 0.08, 2.06), (0, 8.07, 0), LAT, g, "Metal")
    # ---- campana viva (crit1), cuelga de la viga
    g = "crit1"; yp = yb1 - 0.3
    b("campana_asa", (0.24, 0.2, 0.24), (0, yp - 0.1, 0), LAT2, g, "Metal")
    b("campana_hombro", (0.55, 0.28, 0.55), (0, yp - 0.33, 0), LAT, g, "Metal")
    b("campana_cuerpo", (0.82, 0.45, 0.82), (0, yp - 0.68, 0), LAT, g, "Metal")
    b("campana_falda", (1.04, 0.36, 1.04), (0, yp - 1.06, 0), LAT, g, "Metal")
    b("campana_labio", (1.18, 0.12, 1.18), (0, yp - 1.28, 0), LAT2, g, "Metal")
    b("campana_franja", (0.86, 0.08, 0.86), (0, yp - 0.86, 0), CERA, g, "SmoothPlastic")
    b("badajo", (0.26, 0.26, 0.26), (0, yp - 1.45, 0), HIE, g, "Metal")
    # ---- cabecita-linterna con chapitel
    g = "head"; yh = 9.25; zf = -0.56
    b("cuello", (0.5, 0.3, 0.5), (0, 8.85, 0), LAT, g, "Metal")
    b("cabeza", (1.25, 1.05, 1.1), (0, yh, 0), ROB2, g, "Wood")
    b("cabeza_cornisa", (1.4, 0.14, 1.25), (0, yh + 0.56, 0), LAT, g, "Metal")
    b("cara", (1.05, 0.8, 0.06), (0, yh - 0.03, zf - 0.01), ROB3, g, "Wood")
    for L, k in (("L", -1), ("R", 1)):
        x = 0.27*k
        b(f"ojo_{L}", (0.2, 0.42, 0.05), (x, yh + 0.08, zf - 0.04), OJO, g, "Neon")
        b(f"ojo_arco_{L}", (0.28, 0.08, 0.07), (x, yh + 0.33, zf - 0.05), LAT2, g, "Metal")
        b(f"ojo_marco_{L}", (0.28, 0.06, 0.07), (x, yh - 0.15, zf - 0.05), LAT2, g, "Metal")
        b(f"pupila_{L}", (0.12, 0.16, 0.04), (x, yh + 0.02, zf - 0.08), OSC, g, "SmoothPlastic")
        b(f"pestana_{L}", (0.1, 0.18, 0.06), (x + 0.16*k, yh + 0.33, zf - 0.06), OSC, g, r=(0, 0, -30*k))
        b(f"mejilla_{L}", (0.18, 0.1, 0.04), (x + 0.12*k, yh - 0.25, zf - 0.04), CERA, g, "SmoothPlastic")
        # trenzas de cuerda que cuelgan de los lados
        for j in range(4):
            b(f"trenza_{L}{j}", (0.24, 0.32, 0.24), (k*0.72, yh + 0.1 - j*0.34, 0.05 + j*0.04), CUE if j % 2 == 0 else CUE2, g, "Fabric", r=(0, 0, 14*k*(1 if j % 2 else -1)))
        b(f"trenza_lazo_{L}", (0.32, 0.18, 0.18), (k*0.72, yh - 1.3, 0.2), CERA, g, "Fabric")
        b(f"trenza_punta_{L}", (0.2, 0.22, 0.2), (k*0.72, yh - 1.5, 0.22), CUE2, g, "Fabric")
    b("boca", (0.26, 0.06, 0.04), (0, yh - 0.3, zf - 0.04), OSC, g)
    b("boca_o", (0.1, 0.1, 0.04), (0, yh - 0.36, zf - 0.04), OSC, g)
    for j, (w, h) in enumerate(((1.05, 0.3), (0.75, 0.4), (0.48, 0.5), (0.24, 0.55))):
        y = yh + 0.7 + sum(hh for _, hh in ((1.05, 0.3), (0.75, 0.4), (0.48, 0.5), (0.24, 0.55))[:j]) + h/2
        b(f"chapitel_{j}", (w, h, w), (0, y, 0), PIZ if j % 2 == 0 else PIZ2, g, "Slate")
    ytop = yh + 0.7 + 1.75
    b("chapitel_bola", (0.22, 0.22, 0.22), (0, ytop + 0.05, 0), LAT2, g, "Metal")
    # ---- veleta (crit2)
    g = "crit2"
    b("veleta_vara", (0.07, 0.75, 0.07), (0, ytop + 0.45, 0), LAT, g, "Metal")
    b("veleta_flecha", (0.07, 0.07, 1.1), (0, ytop + 0.62, 0), LAT, g, "Metal")
    b("veleta_punta", (0.18, 0.18, 0.18), (0, ytop + 0.62, -0.58), LAT2, g, "Metal", r=(45, 0, 0))
    b("veleta_cola", (0.05, 0.36, 0.3), (0, ytop + 0.62, 0.52), LAT2, g, "Metal")
    b("veleta_pajaro", (0.18, 0.24, 0.42), (0, ytop + 0.86, 0.05), LAT2, g, "Metal")
    b("veleta_pajaro_cola", (0.06, 0.24, 0.16), (0, ytop + 0.95, 0.3), LAT2, g, "Metal", r=(-30, 0, 0))
    # ---- brazos larguísimos
    for L, k in (("L", -1), ("R", 1)):
        g = "arm" + L; x = 1.42*k
        b(f"hombro_{L}", (0.62, 0.6, 0.62), (x, 7.85, 0), LAT, g, "Metal")
        b(f"brazo_{L}", (0.38, 1.7, 0.42), (x, 6.75, 0), ROB2, g, "Wood")
        b(f"codo_{L}", (0.48, 0.2, 0.5), (x, 5.82, 0), LAT, g, "Metal")
        b(f"antebrazo_{L}", (0.42, 1.6, 0.45), (x, 4.95, 0), ROB, g, "Wood")
        b(f"puno_cuerda_{L}", (0.52, 0.32, 0.55), (x, 4.2, 0), CUE, g, "Fabric")
        b(f"mano_{L}", (0.5, 0.55, 0.5), (x, 3.8, -0.04), ROB3, g, "Wood")
        b(f"pulgar_{L}", (0.16, 0.26, 0.18), (x - 0.22*k, 3.9, -0.26), ROB3, g, "Wood")
        b(f"cascabel_{L}", (0.26, 0.26, 0.26), (x + 0.3*k, 4.2, 0), LAT2, g, "Metal")
    M.piv = {"body": [0, 4.3, 0], "legL": [-0.62, 4.3, 0], "legR": [0.62, 4.3, 0], "head": [0, 8.75, 0],
             "armL": [-1.42, 7.9, 0], "armR": [1.42, 7.9, 0], "crit1": [0, yp, 0], "crit2": [0, ytop + 0.1, 0]}
    M.par = {"body": "Raiz", "legL": "body", "legR": "body", "head": "body", "armL": "body", "armR": "body",
             "crit1": "body", "crit2": "head"}
    M.crit = {"crit1": {"tipo": "campana", "modo": "fijo"}, "crit2": {"tipo": "veleta", "modo": "fijo"}}
    return M

INFO_B = dict(numero=103, bioma="Minijuego · La Comba de los Golems", arquetipo="bipedo",
              silueta="torre-campanario altísima y flaca sobre zancos, campana viva en el pecho, tejadillo de pizarra por hombros, cabecita-linterna con chapitel, veleta y dos trenzas de cuerda; brazos larguísimos",
              personalidad="estirada, perfeccionista y teatral; adora el silencio y lo usa para pillar a los impacientes (amagos), pero se emociona y repica cuando alguien aguanta",
              rasgo="la campana del pecho repica al compás y la veleta gira cuando se distrae",
              animacion=dict(tempo=1.05, energia=0.85, marcha="zancos", saludo="reverencia", feliz="repique", idle="altiva"),
              paleta=dict(base=ROB, claro=ROB2, oscuro=OSC, piedra=PIE, pizarra=PIZ, laton=LAT, cera=CERA, ojo=OJO, cuerda=CUE), version=2)

if __name__ == "__main__":
    import json
    for f, info in ((cabrestante, INFO_A), (campanario, INFO_B)):
        M = f(); M.guardar(extra=info)
        d = json.load(open(f"{OUT}/modelo/golem_{M.n if hasattr(M,'n') else ''}.json")) if False else None
    import glob
    for p in sorted(glob.glob(f"{OUT}/modelo/golem_*.json")):
        d = json.load(open(p)); print(p.split("/")[-1], len(d["parts"]), "parts", d.get("totalSize"))
