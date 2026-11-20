# Golem único del minijuego 1 (Tambor del Compás): "Golem Metrónomo" — apodo Maese Péndulo.
# Arquetipo nuevo: cuerpo = metrónomo piramidal escalonado (nogal + latón) con péndulo vivo en el pecho (crit1),
# llave de cuerda a la espalda (crit2), cabeza-remate con monóculo, cejas y bigote de cobre; brazos largos con mazas de fieltro.
# Mismo formato que golems/_gen (Modelo.b, pivotes, JSON rig=2).
import sys
sys.path.insert(0, "/workspace/mixing-line-v4/golems/_gen")
import comun
OUT = "/workspace/mixing-line-v5/minijuegos-ritmo/1-tambor/personajes"
comun.RAIZ = OUT
from comun import Modelo

NOG, NOG2, NOG3, OSC = "#4A3022", "#5A3B28", "#3B261B", "#2A1C14"
LAT, LAT2, COB = "#B48F55", "#CDAE72", "#9A5E3A"
CERA, FIEL, OJO = "#8E3329", "#E2D5B8", "#F0B85A"

def construir():
    M = Modelo("metronomo", "Golem Metrónomo")
    b = M.b
    # ---------------- piernas (pilares cortos con tobillera de latón)
    for L, k in (("L", -1), ("R", 1)):
        g = "leg" + L; x = 0.82*k
        b(f"pie_{L}", (1.25, 0.32, 1.65), (x, 0.16, -0.12), OSC, g, "Wood")
        b(f"pie_puntera_{L}", (1.05, 0.12, 0.25), (x, 0.38, -0.82), LAT, g, "Metal")
        b(f"tobillo_{L}", (1.12, 0.22, 1.22), (x, 0.44, 0.0), LAT, g, "Metal")
        b(f"pierna_{L}", (1.0, 1.15, 1.08), (x, 1.12, 0.0), NOG2, g, "Wood")
        b(f"pierna_veta_{L}", (0.08, 0.9, 1.1), (x + 0.22*k, 1.12, 0.0), NOG3, g, "Wood")
        b(f"rodilla_{L}", (1.06, 0.16, 1.14), (x, 1.62, 0.0), LAT2, g, "Metal")
    # ---------------- zócalo + pirámide escalonada (cuerpo)
    g = "body"
    b("zocalo", (3.8, 0.42, 2.8), (0, 1.95, 0), OSC, g, "Wood")
    b("zocalo_filo", (3.95, 0.1, 2.95), (0, 2.2, 0), LAT, g, "Metal")
    b("zocalo_sello", (0.5, 0.5, 0.1), (0, 1.95, -1.44), CERA, g, "SmoothPlastic")
    b("zocalo_sello_c", (0.26, 0.26, 0.06), (0, 1.95, -1.5), "#6E2620", g, "SmoothPlastic")
    capas = 9; y0, y1 = 2.25, 6.15; h = (y1 - y0)/capas
    for i in range(capas):
        t = i/(capas - 1); w = 3.35 - 1.75*t; d = 2.45 - 1.1*t; y = y0 + h*(i + 0.5)
        b(f"piramide_{i+1}", (w, h + 0.01, d), (0, y, 0), (NOG, NOG2)[i % 2], g, "Wood")
        if i in (0, 4, 8): b(f"piramide_filo_{i+1}", (w + 0.08, 0.08, d + 0.08), (0, y - h/2 + 0.04, 0), LAT, g, "Metal")
        # aristas de latón en las esquinas
        for L, k in (("L", -1), ("R", 1)):
            b(f"arista_{L}{i+1}", (0.1, h + 0.01, 0.1), (k*(w/2 + 0.01), y, -(d/2 + 0.01)), LAT2 if i % 2 else LAT, g, "Metal")
    # panel frontal inclinado (esfera del metrónomo)
    zf = lambda y: -(2.45 - 1.1*((y - y0)/(y1 - y0)))/2
    import math
    ang = math.degrees(math.atan((2.45 - 1.1)/2/(y1 - y0)))
    ym = 4.15
    b("panel", (1.28, 3.55, 0.1), (0, ym, zf(ym) - 0.06), OSC, g, "Wood", r=(-ang, 0, 0))
    b("panel_marco_L", (0.09, 3.6, 0.12), (-0.68, ym, zf(ym) - 0.08), LAT, g, "Metal", r=(-ang, 0, 0))
    b("panel_marco_R", (0.09, 3.6, 0.12), (0.68, ym, zf(ym) - 0.08), LAT, g, "Metal", r=(-ang, 0, 0))
    for j in range(8):
        y = 2.75 + 0.42*j; w = 0.34 if j % 2 == 0 else 0.2
        b(f"escala_{j+1}", (w, 0.045, 0.04), (0.38, y, zf(y) - 0.12), LAT2, g, "Metal", r=(-ang, 0, 0))
        b(f"escala_b{j+1}", (w, 0.045, 0.04), (-0.38, y, zf(y) - 0.12), LAT2, g, "Metal", r=(-ang, 0, 0))
    # ventana del eje del péndulo
    b("eje_tapa", (0.42, 0.42, 0.1), (0, 2.6, zf(2.6) - 0.13), LAT, g, "Metal")
    # hombreras
    for L, k in (("L", -1), ("R", 1)):
        b(f"hombro_base_{L}", (0.55, 0.5, 0.9), (k*1.25, 5.2, 0), NOG3, g, "Wood")
    # ---------------- péndulo (crit1): pivote en la base del panel, varilla hacia arriba con pesa
    g = "crit1"; zp = zf(2.6) - 0.22
    b("pendulo_varilla", (0.09, 3.05, 0.06), (0, 2.6 + 1.5, zp), LAT2, g, "Metal")
    b("pendulo_pesa", (0.52, 0.42, 0.2), (0, 4.35, zp - 0.03), LAT, g, "Metal")
    b("pendulo_pesa_c", (0.3, 0.12, 0.22), (0, 4.35, zp - 0.04), CERA, g, "SmoothPlastic")
    b("pendulo_punta", (0.16, 0.16, 0.12), (0, 5.62, zp), LAT2, g, "Metal")
    # ---------------- llave de cuerda (crit2) en la espalda
    g = "crit2"; zb = 1.12
    b("llave_eje", (0.22, 0.22, 0.62), (0, 4.3, zb + 0.15), LAT, g, "Metal")
    b("llave_cuello", (0.4, 0.3, 0.12), (0, 4.3, zb + 0.48), LAT2, g, "Metal")
    for L, k in (("L", -1), ("R", 1)):
        b(f"llave_ala_{L}", (0.62, 0.72, 0.12), (k*0.5, 4.3, zb + 0.5), LAT, g, "Metal")
        b(f"llave_hueco_{L}", (0.26, 0.32, 0.14), (k*0.52, 4.3, zb + 0.5), OSC, g, "Metal")
    # ---------------- cabeza-remate
    g = "head"; yh = 6.85
    b("cuello", (1.0, 0.25, 0.95), (0, 6.25, 0), LAT, g, "Metal")
    b("cabeza", (1.6, 1.1, 1.35), (0, yh, 0), NOG2, g, "Wood")
    b("cabeza_banda", (1.66, 0.12, 1.41), (0, yh - 0.42, 0), LAT, g, "Metal")
    b("remate", (1.15, 0.32, 1.0), (0, 7.56, 0), NOG, g, "Wood")
    b("remate2", (0.7, 0.24, 0.62), (0, 7.84, 0), NOG3, g, "Wood")
    b("remate_bola", (0.3, 0.3, 0.3), (0, 8.1, 0), LAT2, g, "Metal")
    zfh = -0.68
    b("cara", (1.3, 0.7, 0.06), (0, yh + 0.02, zfh - 0.01), NOG3, g, "Wood")
    for L, k in (("L", -1), ("R", 1)):
        b(f"cuenca_{L}", (0.36, 0.24, 0.06), (k*0.34, yh + 0.12, zfh - 0.03), OSC, g)
        b(f"ojo_{L}", (0.26, 0.1, 0.05), (k*0.34, yh + 0.1, zfh - 0.06), OJO, g, "Neon")
        b(f"ceja_{L}", (0.46, 0.13, 0.12), (k*0.36, yh + 0.33, zfh - 0.07), COB, g, "Wood", r=(0, 0, -12*k))
    # monóculo en el ojo derecho (+x)
    mx, my, mz = 0.34, yh + 0.1, zfh - 0.11
    b("monoculo_s", (0.5, 0.06, 0.05), (mx, my + 0.22, mz), LAT2, g, "Metal")
    b("monoculo_i", (0.5, 0.06, 0.05), (mx, my - 0.22, mz), LAT2, g, "Metal")
    b("monoculo_L", (0.06, 0.5, 0.05), (mx - 0.22, my, mz), LAT2, g, "Metal")
    b("monoculo_R", (0.06, 0.5, 0.05), (mx + 0.22, my, mz), LAT2, g, "Metal")
    b("monoculo_vidrio", (0.4, 0.4, 0.02), (mx, my, mz + 0.01), "#D8E4E6", g, "Glass", transparency=0.55)
    b("monoculo_cadena1", (0.04, 0.32, 0.04), (mx + 0.24, my - 0.4, mz + 0.02), LAT, g, "Metal", r=(0, 0, 18))
    b("monoculo_cadena2", (0.04, 0.3, 0.04), (mx + 0.36, my - 0.66, mz + 0.06), LAT, g, "Metal", r=(0, 0, -10))
    # bigote de manubrio
    b("bigote_c", (0.42, 0.14, 0.12), (0, yh - 0.17, zfh - 0.08), COB, g, "Wood")
    for L, k in (("L", -1), ("R", 1)):
        b(f"bigote_{L}", (0.36, 0.13, 0.12), (k*0.34, yh - 0.2, zfh - 0.08), COB, g, "Wood", r=(0, 0, 14*k))
        b(f"bigote_punta_{L}", (0.16, 0.2, 0.1), (k*0.56, yh - 0.1, zfh - 0.08), COB, g, "Wood", r=(0, 0, -20*k))
    b("boca", (0.28, 0.05, 0.04), (0, yh - 0.36, zfh - 0.04), OSC, g)
    # ---------------- brazos largos con mazas de fieltro
    for L, k in (("L", -1), ("R", 1)):
        g = "arm" + L; x = 1.75*k
        b(f"hombro_{L}", (0.92, 0.82, 0.98), (x, 5.25, 0), LAT, g, "Metal")
        b(f"hombro_remache_{L}", (0.2, 0.2, 0.06), (x + 0.47*k, 5.25, 0), LAT2, g, "Metal")
        b(f"brazo_{L}", (0.68, 1.35, 0.72), (x, 4.2, 0), NOG2, g, "Wood")
        b(f"codo_{L}", (0.76, 0.18, 0.8), (x, 3.47, 0), LAT, g, "Metal")
        b(f"antebrazo_{L}", (0.74, 1.15, 0.78), (x, 2.82, -0.02), NOG, g, "Wood")
        b(f"muneca_{L}", (0.8, 0.14, 0.84), (x, 2.22, -0.02), LAT2, g, "Metal")
        b(f"mano_{L}", (0.82, 0.62, 0.82), (x, 1.88, -0.06), NOG3, g, "Wood")
        b(f"maza_mango_{L}", (0.14, 0.14, 1.55), (x, 1.84, -0.98), "#C9B48A", g, "Wood")
        b(f"maza_virola_{L}", (0.22, 0.22, 0.16), (x, 1.84, -1.68), LAT, g, "Metal")
        b(f"maza_cabeza_{L}", (0.56, 0.56, 0.56), (x, 1.84, -1.98), FIEL, g, "Fabric")
        b(f"maza_cinta_{L}", (0.6, 0.12, 0.6), (x, 1.84, -1.98), CERA, g, "Fabric")
    M.piv = {"body": [0, 1.75, 0], "legL": [-0.82, 1.75, 0], "legR": [0.82, 1.75, 0], "head": [0, 6.2, 0],
             "armL": [-1.75, 5.35, 0], "armR": [1.75, 5.35, 0], "crit1": [0, 2.6, round(zp, 3)], "crit2": [0, 4.3, zb]}
    M.par = {"body": "Raiz", "legL": "body", "legR": "body", "head": "body", "armL": "body", "armR": "body",
             "crit1": "body", "crit2": "body"}
    M.crit = {"crit1": {"tipo": "pendulo", "modo": "fijo"}, "crit2": {"tipo": "llave", "modo": "fijo"}}
    return M

INFO = dict(numero=101, bioma="Minijuego · Tambor del Compás", arquetipo="bipedo",
            silueta="pirámide escalonada de metrónomo con péndulo en el pecho, remate con monóculo y bigote; brazos largos con mazas de fieltro y llave de cuerda a la espalda",
            personalidad="maestro de compás puntual y exigente, de humor seco; se le escapa el baile cuando aciertas",
            rasgo="péndulo vivo que marca el pulso y llave de cuerda que gira",
            animacion=dict(tempo=1.0, energia=0.95, marcha="marcial", saludo="reverencia", feliz="baile", idle="orgulloso"),
            paleta=dict(base=NOG, claro=NOG2, oscuro=OSC, laton=LAT, cera=CERA, ojo=OJO), version=2)

if __name__ == "__main__":
    M = construir(); M.guardar(extra=INFO)
