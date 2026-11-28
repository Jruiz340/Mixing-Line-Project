# Golem único de «Duelo de Líneas»: Golem Guardagujas — «Don Agujas».
# Una garita de guardagujas viva, de pizarra y latón: pies de rueda de vagoneta con pestaña, cuerpo-caseta con ventanucos,
# rosa de los vientos en el pecho con una aguja que gira sola (crit1), cabeza-farol de señales con visera, dos lentes por ojos,
# chimenea por la que resopla vapor y un brazo semafórico en la coronilla (crit2). Mano izquierda = palanca de cambio de agujas
# (pomo de cera roja); la derecha empuña el banderín a cuadros. Mismo formato que golems/_gen -> personajes/modelo/golem_<n>.json
import sys, math
sys.path.insert(0, "/workspace/mixing-line-v4/golems/_gen")
import comun
OUT = "/workspace/mixing-line-v5/minijuegos-ritmo/3-duelo/personajes"
comun.RAIZ = OUT
from comun import Modelo

PIZ, PIZ2, PIZ3, OSC = "#4C5158", "#3E4248", "#5E636B", "#2E1F15"
LAT, LAT2, COB, HIE = "#B48F55", "#CDAE72", "#9A5E3A", "#3A3532"
CERA, CERA2, PERG, PERG2 = "#8E3329", "#6E2620", "#E3D3B0", "#CDB98F"
OJO, ROJO, VERDE, MAD, MAD2 = "#F0B85A", "#B5452F", "#7FA06A", "#5A3E29", "#6E4B31"

def guardagujas():
    M = Modelo("guardagujas", "Golem Guardagujas")
    b = M.b
    # ---- piernas: columna de pizarra + rodillera de latón + pie de rueda de vagoneta con pestaña
    for L, k in (("L", -1), ("R", 1)):
        g = "leg" + L; x = 0.95*k
        b(f"rueda_{L}", (0.9, 1.25, 1.25), (x, 0.62, -0.15), HIE, g, "Metal", r=(0, 0, 0))
        b(f"rueda_pestana_{L}", (0.16, 1.5, 1.5), (x - 0.45*k, 0.75, -0.15), LAT, g, "Metal")
        b(f"rueda_cubo_{L}", (0.2, 0.42, 0.42), (x + 0.5*k, 0.62, -0.15), LAT2, g, "Metal")
        b(f"chasis_{L}", (1.15, 0.36, 1.9), (x, 1.32, -0.15), PIZ2, g, "Slate")
        b(f"chasis_filo_{L}", (1.2, 0.1, 1.95), (x, 1.53, -0.15), LAT, g, "Metal")
        b(f"pierna_{L}", (1.0, 1.0, 1.0), (x, 2.0, 0.0), PIZ, g, "Slate")
        b(f"rodilla_{L}", (1.12, 0.2, 1.12), (x, 2.28, 0.0), LAT, g, "Metal")
    # ---- cuerpo: caseta de señales (pizarra) con tejadillo, ventanucos y rosa de los vientos
    g = "body"; y0, y1 = 2.5, 6.0; yc = (y0 + y1)/2
    b("caseta", (3.3, y1 - y0, 2.6), (0, yc, 0), PIZ, g, "Slate")
    b("caseta_zocalo", (3.5, 0.5, 2.8), (0, y0 + 0.25, 0), PIZ2, g, "Slate")
    b("caseta_zocalo_filo", (3.56, 0.1, 2.86), (0, y0 + 0.52, 0), LAT, g, "Metal")
    for L, k in (("L", -1), ("R", 1)):
        b(f"esquinal_f_{L}", (0.2, y1 - y0, 0.2), (k*1.62, yc, -1.27), LAT, g, "Metal")
        b(f"esquinal_t_{L}", (0.2, y1 - y0, 0.2), (k*1.62, yc, 1.27), LAT, g, "Metal")
        # ventanuco lateral con cuarterón
        b(f"ventanuco_{L}", (0.06, 0.9, 1.0), (k*1.66, 4.9, 0), OJO, g, "Neon")
        b(f"ventanuco_marco_{L}", (0.08, 1.1, 1.2), (k*1.65, 4.9, 0), MAD, g, "Wood")
        b(f"ventanuco_cruz_v_{L}", (0.1, 0.9, 0.08), (k*1.69, 4.9, 0), MAD2, g, "Wood")
        b(f"ventanuco_cruz_h_{L}", (0.1, 0.08, 1.0), (k*1.69, 4.9, 0), MAD2, g, "Wood")
        b(f"remache_{L}", (0.12, 0.12, 0.06), (k*1.3, 5.75, -1.32), LAT2, g, "Metal")
    b("tejadillo", (3.9, 0.36, 3.2), (0, 6.15, 0), PIZ2, g, "Slate")
    b("tejadillo_filo", (4.0, 0.1, 3.3), (0, 5.97, 0), LAT, g, "Metal")
    b("tejadillo_alero_f", (3.9, 0.12, 0.5), (0, 6.0, -1.75), PIZ3, g, "Slate", r=(-18, 0, 0))
    # rosa de los vientos (esfera) en el pecho
    zf = -1.32; yr = 4.15
    b("rosa_marco", (2.05, 2.05, 0.14), (0, yr, zf - 0.02), LAT, g, "Metal")
    b("rosa_esfera", (1.8, 1.8, 0.1), (0, yr, zf - 0.07), PERG, g, "Fabric")
    b("rosa_esfera_d", (1.8, 1.8, 0.09), (0, yr, zf - 0.065), PERG, g, "Fabric", r=(0, 0, 45))
    for i in range(8):
        a = 45*i; ra = math.radians(a); L_ = 0.62 if i % 2 == 0 else 0.4
        b(f"rosa_punta_{i}", (0.14, L_, 0.04), (math.sin(ra)*0.5, yr + math.cos(ra)*0.5, zf - 0.13), CERA if i % 2 == 0 else PERG2, g, "SmoothPlastic", r=(0, 0, -a))
    b("rosa_N", (0.24, 0.24, 0.05), (0, yr + 0.88, zf - 0.13), CERA, g, "SmoothPlastic", r=(0, 0, 45))
    b("placa", (1.4, 0.36, 0.06), (0, 2.95, zf - 0.04), LAT2, g, "Metal")
    b("placa_sello", (0.4, 0.4, 0.08), (0, 2.95, zf - 0.08), CERA, g, "SmoothPlastic", r=(0, 0, 45))
    # farolillo de cola (espalda) y escalerilla
    b("farolillo_cola", (0.5, 0.5, 0.2), (0.9, 5.2, 1.38), ROJO, g, "Neon")
    b("farolillo_cola_marco", (0.62, 0.62, 0.14), (0.9, 5.2, 1.33), HIE, g, "Metal")
    for j in range(4): b(f"escalerilla_{j}", (0.8, 0.08, 0.1), (-0.6, 3.0 + j*0.6, 1.36), LAT, g, "Metal")
    for L, k in (("L", -1), ("R", 1)): b(f"escalerilla_lat_{L}", (0.08, 2.2, 0.1), (-0.6 + 0.4*k, 3.9, 1.36), LAT, g, "Metal")
    # ---- aguja de la rosa (crit1): gira sola, apunta al ganador
    g = "crit1"; za = zf - 0.2
    b("aguja_eje", (0.26, 0.26, 0.12), (0, yr, za), LAT2, g, "Metal")
    b("aguja_norte", (0.16, 0.8, 0.06), (0, yr + 0.38, za - 0.02), CERA2, g, "SmoothPlastic")
    b("aguja_punta", (0.22, 0.22, 0.06), (0, yr + 0.76, za - 0.02), CERA2, g, "SmoothPlastic", r=(0, 0, 45))
    b("aguja_sur", (0.14, 0.6, 0.06), (0, yr - 0.3, za - 0.02), HIE, g, "Metal")
    # ---- cabeza: farol de señales con visera, dos lentes por ojos, chimenea
    g = "head"; yh = 7.0; hz = -0.2; zfh = -0.85 + hz
    b("cuello", (1.1, 0.4, 1.1), (0, 6.45, 0), HIE, g, "Metal")
    b("farol", (2.2, 1.6, 1.7), (0, yh, hz), PIZ3, g, "Slate")
    b("farol_banda_s", (2.26, 0.12, 1.76), (0, yh + 0.72, hz), LAT, g, "Metal")
    b("farol_banda_i", (2.26, 0.12, 1.76), (0, yh - 0.72, hz), LAT, g, "Metal")
    b("cara", (1.95, 1.2, 0.06), (0, yh, zfh - 0.01), PIZ2, g, "Slate")
    for L, k in (("L", -1), ("R", 1)):
        x = 0.5*k; ye = yh + 0.12
        b(f"ojo_aro_{L}", (0.72, 0.72, 0.1), (x, ye, zfh - 0.05), LAT2, g, "Metal", r=(0, 0, 45))
        b(f"ojo_aro2_{L}", (0.72, 0.72, 0.1), (x, ye, zfh - 0.051), LAT2, g, "Metal")
        b(f"ojo_{L}", (0.5, 0.5, 0.05), (x, ye, zfh - 0.1), OJO if k < 0 else "#E9C77A", g, "Neon")
        b(f"pupila_{L}", (0.18, 0.2, 0.04), (x + 0.03*k, ye - 0.02, zfh - 0.14), OSC, g, "SmoothPlastic")
        b(f"visera_{L}", (0.8, 0.12, 0.36), (x, ye + 0.46, zfh - 0.18), HIE, g, "Metal", r=(-12, 0, -6*k))
    b("bigote", (1.3, 0.2, 0.18), (0, yh - 0.38, zfh - 0.1), LAT2, g, "Metal")
    for L, k in (("L", -1), ("R", 1)):
        b(f"bigote_punta_{L}", (0.34, 0.16, 0.16), (k*0.76, yh - 0.3, zfh - 0.1), LAT2, g, "Metal", r=(0, 0, 25*k))
    b("boca", (0.56, 0.08, 0.05), (0, yh - 0.56, zfh - 0.04), OSC, g)
    b("gorra", (2.35, 0.3, 1.9), (0, yh + 0.95, hz), OSC, g, "Leather")
    b("gorra_visera", (1.6, 0.1, 0.6), (0, yh + 0.82, zfh - 0.22), OSC, g, "Leather", r=(8, 0, 0))
    b("gorra_insignia", (0.38, 0.38, 0.06), (0, yh + 0.97, zfh - 0.03), LAT2, g, "Metal", r=(0, 0, 45))
    b("chimenea", (0.36, 0.7, 0.36), (0.75, yh + 1.42, hz + 0.45), HIE, g, "Metal")
    b("chimenea_boca", (0.5, 0.14, 0.5), (0.75, yh + 1.8, hz + 0.45), LAT, g, "Metal")
    # ---- brazo semafórico (crit2) sobre la gorra: poste + pala roja/blanca que bascula
    g = "crit2"; ys = yh + 1.25; xs = -0.6
    b("semaforo_poste", (0.18, 1.3, 0.18), (xs, ys + 0.6, hz + 0.1), LAT, g, "Metal")
    b("semaforo_pala", (1.6, 0.34, 0.08), (xs - 0.8, ys + 1.15, hz + 0.0), ROJO, g, "SmoothPlastic")
    b("semaforo_franja", (0.16, 0.3, 0.09), (xs - 1.2, ys + 1.15, hz - 0.005), PERG, g, "SmoothPlastic")
    b("semaforo_lente", (0.3, 0.3, 0.08), (xs + 0.16, ys + 1.15, hz - 0.02), VERDE, g, "Neon")
    b("semaforo_remate", (0.22, 0.22, 0.22), (xs, ys + 1.34, hz + 0.1), LAT2, g, "Metal")
    # ---- brazos: hombro de latón, brazo de pizarra; izq = palanca de agujas, der = banderín a cuadros
    for L, k in (("L", -1), ("R", 1)):
        g = "arm" + L; x = 2.15*k
        b(f"hombro_{L}", (1.0, 0.95, 1.0), (x, 5.55, 0), LAT, g, "Metal")
        b(f"brazo_{L}", (0.72, 1.1, 0.72), (x, 4.6, 0), PIZ3, g, "Slate")
        b(f"codo_{L}", (0.84, 0.18, 0.84), (x, 4.0, 0), LAT, g, "Metal")
        b(f"antebrazo_{L}", (0.8, 1.0, 0.8), (x, 3.45, 0), PIZ2, g, "Slate")
        b(f"puno_{L}", (0.86, 0.7, 0.86), (x, 2.65, -0.05), HIE, g, "Metal")
    # palanca de cambio de agujas en la mano izquierda (vertical, pomo rojo)
    g = "armL"; x = -2.15
    b("palanca_vara", (0.18, 2.6, 0.18), (x, 2.75, -0.55), LAT, g, "Metal", r=(-10, 0, 0))
    b("palanca_pomo", (0.42, 0.42, 0.42), (x, 4.05, -0.78), CERA, g, "SmoothPlastic")
    b("palanca_trinquete", (0.3, 0.5, 0.12), (x, 3.35, -0.66), HIE, g, "Metal", r=(-10, 0, 0))
    b("palanca_contrapeso", (0.5, 0.5, 0.5), (x, 1.5, -0.33), HIE, g, "Metal")
    # banderín a cuadros en la mano derecha (asta + 3x2 cuadros pergamino/nogal)
    g = "armR"; x = 2.15
    b("bandera_asta", (0.14, 3.2, 0.14), (x, 3.6, -0.6), MAD, g, "Wood")
    b("bandera_remate", (0.26, 0.26, 0.26), (x, 5.25, -0.6), LAT2, g, "Metal")
    for r_ in range(2):
        for c_ in range(3):
            b(f"bandera_cuadro_{r_}{c_}", (0.42, 0.42, 0.05), (x + 0.28 + c_*0.42, 4.85 - r_*0.42, -0.6), PERG if (r_ + c_) % 2 == 0 else OSC, g, "Fabric")
    M.piv = {"body": [0, 2.5, 0], "legL": [-0.95, 2.4, 0], "legR": [0.95, 2.4, 0], "head": [0, 6.3, 0],
             "armL": [-2.15, 5.6, 0], "armR": [2.15, 5.6, 0], "crit1": [0, yr, za], "crit2": [xs, ys + 1.15, hz + 0.1]}
    M.par = {"body": "Raiz", "legL": "body", "legR": "body", "head": "body", "armL": "body", "armR": "body",
             "crit1": "body", "crit2": "head"}
    M.crit = {"crit1": {"tipo": "aguja", "modo": "fijo"}, "crit2": {"tipo": "semaforo", "modo": "fijo"}}
    return M

INFO = dict(numero=104, bioma="Minijuego · Duelo de Líneas", arquetipo="bipedo",
            silueta="garita de guardagujas de pizarra y latón sobre ruedas de vagoneta, rosa de los vientos con aguja viva en el pecho, cabeza-farol con gorra de jefe de estación, chimenea de vapor y brazo semafórico; palanca de agujas en una mano y banderín a cuadros en la otra",
            personalidad="ceremonioso y exacto como un horario de trenes; habla a resoplidos de vapor, se toma cada choque como un descarrilamiento personal y se le cae la baba con un giro limpio a tiempo",
            rasgo="la aguja del pecho gira y señala al ganador; el semáforo de la gorra baja a 'vía libre' en la cuenta atrás",
            animacion=dict(tempo=1.0, energia=0.9, marcha="rodada", saludo="banderin", feliz="silbato", idle="ferroviario"),
            paleta=dict(base=PIZ, claro=PIZ3, oscuro=PIZ2, laton=LAT, cera=CERA, ojo=OJO, senal=ROJO), version=2)

if __name__ == "__main__":
    import json
    M = guardagujas(); M.guardar(extra=INFO)
    d = json.load(open(f"{OUT}/modelo/golem_guardagujas.json")); print(len(d["parts"]), "parts", d.get("totalSize"))
