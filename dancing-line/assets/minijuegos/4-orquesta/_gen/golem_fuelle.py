# Golem único de «La Orquesta del Granero»: Golem Fuelle — «Maese Fuelle».
# Un armonio de granero vivo, de nogal y latón: patas torneadas de piano con ruedecillas, cuerpo-mueble con teclado en la tripa,
# FUELLE plisado de cuero granate en el pecho que respira con la música (crit1), tubos de órgano a la espalda como una corona,
# cabeza ovalada de nogal con nariz-registro (tirador de órgano), ojos de porcelana con aros de latón, cejas y mostacho de crin de arco,
# sombrero de paja con cinta granate y un DIAPASÓN por pluma que vibra (crit2). Mano derecha: batuta larga; izquierda: carpeta de partituras.
import sys, math
sys.path.insert(0, "/workspace/mixing-line-v4/golems/_gen")
import comun
OUT = "/workspace/mixing-line-v5/minijuegos-ritmo/4-orquesta/personajes"
comun.RAIZ = OUT
from comun import Modelo

NOG, NOG2, NOG3, OSC = "#5A3B27", "#47301F", "#6E4A31", "#2E1F15"
LAT, LAT2, HIE = "#B48F55", "#CDAE72", "#3A3532"
CUE, CUE2, PERG, PERG2 = "#7E2E25", "#62231C", "#E8DEC6", "#CDB98F"
MARFIL, EBANO, PAJA, PAJA2, OJO, CRIN = "#EFE6D2", "#1E1612", "#D2AC58", "#B8913F", "#F2C46A", "#E9E1CF"

def fuelle():
    M = Modelo("fuelle", "Golem Fuelle")
    b = M.b
    # ---- piernas: pata torneada de piano (nogal) con anillos de latón y ruedecilla
    for L, k in (("L", -1), ("R", 1)):
        g = "leg" + L; x = 1.0*k
        b(f"rueda_{L}", (0.5, 0.6, 0.6), (x, 0.3, -0.1), LAT, g, "Metal")
        b(f"rueda_horquilla_{L}", (0.7, 0.3, 0.7), (x, 0.66, -0.1), HIE, g, "Metal")
        b(f"pata_pie_{L}", (1.0, 0.5, 1.0), (x, 1.0, -0.05), NOG2, g, "Wood")
        b(f"pata_bulbo_{L}", (1.25, 0.8, 1.25), (x, 1.6, 0), NOG3, g, "Wood")
        b(f"pata_anillo_{L}", (1.32, 0.14, 1.32), (x, 1.98, 0), LAT, g, "Metal")
        b(f"pata_{L}", (0.95, 0.6, 0.95), (x, 2.3, 0), NOG, g, "Wood")
    # ---- cuerpo: mueble de armonio con teclado en la tripa y fuelle en el pecho
    g = "body"; y0, y1 = 2.55, 6.3; yc = (y0 + y1)/2
    b("mueble", (3.6, y1 - y0, 2.6), (0, yc, 0.1), NOG, g, "Wood")
    b("mueble_zocalo", (3.8, 0.45, 2.8), (0, y0 + 0.22, 0.1), NOG2, g, "Wood")
    b("mueble_zocalo_filo", (3.86, 0.1, 2.86), (0, y0 + 0.47, 0.1), LAT, g, "Metal")
    b("mueble_tapa", (3.9, 0.3, 2.9), (0, y1 + 0.1, 0.1), NOG3, g, "Wood")
    b("mueble_tapa_filo", (3.96, 0.08, 2.96), (0, y1 - 0.06, 0.1), LAT, g, "Metal")
    for L, k in (("L", -1), ("R", 1)):
        b(f"costado_panel_{L}", (0.06, 2.4, 1.8), (k*1.82, yc + 0.1, 0.1), NOG3, g, "Wood")
        b(f"costado_roseta_{L}", (0.08, 0.7, 0.7), (k*1.84, yc + 0.1, 0.1), LAT2, g, "Metal", r=(45, 0, 0))
        b(f"columna_{L}", (0.3, y1 - y0 - 0.5, 0.3), (k*1.68, yc, -1.15), NOG3, g, "Wood")
        b(f"columna_capitel_{L}", (0.42, 0.18, 0.42), (k*1.68, y1 - 0.4, -1.15), LAT, g, "Metal")
    # teclado: repisa + 9 teclas blancas + 6 negras (la tripa)
    zt = -1.25; yt = 3.35
    b("teclado_repisa", (3.2, 0.22, 0.8), (0, yt - 0.14, zt - 0.2), NOG2, g, "Wood")
    for i in range(9):
        b(f"tecla_{i}", (0.3, 0.1, 0.62), (-1.28 + i*0.32, yt + 0.02, zt - 0.26), MARFIL, g, "SmoothPlastic")
    for i in (0, 1, 3, 4, 5, 7):
        b(f"tecla_negra_{i}", (0.16, 0.1, 0.36), (-1.12 + i*0.32, yt + 0.1, zt - 0.14), EBANO, g, "SmoothPlastic")
    # tiradores de registro a los lados del teclado
    for L, k in (("L", -1), ("R", 1)):
        b(f"registro_{L}", (0.18, 0.18, 0.3), (k*1.45, yt + 0.5, zt - 0.1), MARFIL, g, "SmoothPlastic")
    # rejilla dorada sobre el fuelle + placa
    b("rejilla", (2.9, 0.5, 0.08), (0, 5.85, zt + 0.03), LAT, g, "Metal")
    for i in range(7): b(f"rejilla_barra_{i}", (0.08, 0.42, 0.1), (-1.2 + i*0.4, 5.85, zt - 0.02), OSC, g, "Wood")
    b("placa", (1.2, 0.3, 0.06), (0, 2.95, zt - 0.02), LAT2, g, "Metal")
    # tubos de órgano a la espalda (corona) — 7 tubos de latón de alturas en arco
    for i, h in enumerate((2.2, 2.9, 3.6, 4.2, 3.6, 2.9, 2.2)):
        x = -1.5 + i*0.5
        b(f"tubo_{i}", (0.38, h, 0.38), (x, y1 + h/2 - 0.3, 1.05), LAT if i % 2 == 0 else LAT2, g, "Metal")
        b(f"tubo_boca_{i}", (0.28, 0.14, 0.06), (x, y1 + 0.35, 0.85), OSC, g, "SmoothPlastic")
        b(f"tubo_remate_{i}", (0.46, 0.12, 0.46), (x, y1 + h - 0.3, 1.05), LAT2, g, "Metal")
    # pedales en la espalda baja (detalle) y manivela del fuelle
    for L, k in (("L", -1), ("R", 1)): b(f"pedal_{L}", (0.6, 0.12, 0.9), (k*0.6, 2.85, 1.45), LAT, g, "Metal", r=(20, 0, 0))
    # ---- FUELLE del pecho (crit1): 6 pliegues de cuero granate entre marcos de nogal; respira
    g = "crit1"; zf = -1.3; yf = 4.7
    b("fuelle_marco_f", (2.3, 1.2, 0.12), (0, yf, zf - 0.62), NOG3, g, "Wood")
    b("fuelle_marco_f_filo", (2.36, 1.26, 0.06), (0, yf, zf - 0.69), LAT, g, "Metal")
    b("fuelle_asa", (1.0, 0.16, 0.16), (0, yf, zf - 0.78), LAT2, g, "Metal")
    for i in range(6):
        z = zf - 0.08 - i*0.09
        b(f"fuelle_pliegue_{i}", (3.0 if i % 2 == 0 else 2.6, 1.66 if i % 2 == 0 else 1.4, 0.09), (0, yf, z), CUE if i % 2 == 0 else CUE2, g, "Leather")
    for L, k in (("L", -1), ("R", 1)):
        for j in (-1, 1): b(f"fuelle_esquina_{L}{j}", (0.2, 0.2, 0.62), (k*1.5, yf + j*0.84, zf - 0.32), LAT, g, "Metal")
    # ---- cabeza: óvalo de nogal, nariz-registro, ojos de porcelana, cejas y mostacho de crin
    g = "head"; yh = 7.55; hz = -0.15; zfh = -0.9 + hz
    b("cuello", (1.1, 0.5, 1.1), (0, 6.55, 0), LAT, g, "Metal")
    b("cabeza", (2.3, 1.9, 1.8), (0, yh, hz), NOG3, g, "Wood")
    b("cabeza_mofletes", (2.5, 1.0, 1.6), (0, yh - 0.3, hz), NOG3, g, "Wood")
    b("cabeza_menton", (1.4, 0.4, 1.4), (0, yh - 0.98, hz), NOG, g, "Wood")
    b("cara", (2.0, 1.4, 0.06), (0, yh, zfh - 0.02), NOG3, g, "Wood")
    for L, k in (("L", -1), ("R", 1)):
        x = 0.52*k; ye = yh + 0.2
        b(f"ojo_aro_{L}", (0.66, 0.66, 0.1), (x, ye, zfh - 0.06), LAT2, g, "Metal", r=(0, 0, 45))
        b(f"ojo_aro2_{L}", (0.66, 0.66, 0.1), (x, ye, zfh - 0.061), LAT2, g, "Metal")
        b(f"ojo_{L}", (0.5, 0.5, 0.05), (x, ye, zfh - 0.1), MARFIL, g, "SmoothPlastic")
        b(f"iris_{L}", (0.24, 0.26, 0.04), (x + 0.02*k, ye - 0.02, zfh - 0.13), OJO, g, "Neon")
        b(f"pupila_{L}", (0.11, 0.13, 0.03), (x + 0.02*k, ye - 0.02, zfh - 0.155), OSC, g, "SmoothPlastic")
        b(f"ceja_{L}", (0.72, 0.22, 0.2), (x + 0.06*k, ye + 0.5, zfh - 0.12), CRIN, g, "Fabric", r=(0, 0, -14*k))
        b(f"moflete_{L}", (0.36, 0.2, 0.05), (k*0.85, yh - 0.35, zfh - 0.03), "#8A4E3A", g, "Wood")
        b(f"oreja_clavija_{L}", (0.3, 0.5, 0.5), (k*1.28, yh, hz), LAT, g, "Metal")
        b(f"oreja_pala_{L}", (0.16, 0.7, 0.24), (k*1.48, yh + 0.1, hz), EBANO, g, "Wood")
    b("nariz_registro", (0.34, 0.34, 0.5), (0, yh - 0.12, zfh - 0.25), MARFIL, g, "SmoothPlastic")
    b("nariz_vastago", (0.16, 0.16, 0.3), (0, yh - 0.12, zfh - 0.05), LAT, g, "Metal")
    b("mostacho", (1.5, 0.24, 0.22), (0, yh - 0.48, zfh - 0.12), CRIN, g, "Fabric")
    for L, k in (("L", -1), ("R", 1)):
        b(f"mostacho_rizo_{L}", (0.4, 0.2, 0.2), (k*0.88, yh - 0.36, zfh - 0.12), CRIN, g, "Fabric", r=(0, 0, 32*k))
    b("boca", (0.6, 0.12, 0.05), (0, yh - 0.7, zfh - 0.04), OSC, g)
    b("pajarita", (0.9, 0.36, 0.14), (0, 6.65, zfh + 0.06), CUE, g, "Fabric")
    b("pajarita_nudo", (0.22, 0.22, 0.16), (0, 6.65, zfh + 0.02), CUE2, g, "Fabric")
    # sombrero de paja (canotier) con cinta granate
    b("sombrero_ala", (3.2, 0.14, 2.8), (0, yh + 1.02, hz), PAJA, g, "Fabric")
    b("sombrero_copa", (2.2, 0.62, 1.86), (0, yh + 1.38, hz), PAJA2, g, "Fabric")
    b("sombrero_cinta", (2.24, 0.2, 1.9), (0, yh + 1.18, hz), CUE, g, "Fabric")
    b("sombrero_tapa", (2.1, 0.06, 1.76), (0, yh + 1.7, hz), PAJA, g, "Fabric")
    # ---- diapasón-pluma en la cinta (crit2): vibra antes de cada entrada
    g = "crit2"; xd, yd, zd = 0.85, yh + 1.3, hz + 0.6
    b("diapason_mango", (0.16, 0.7, 0.16), (xd, yd + 0.35, zd), LAT2, g, "Metal", r=(0, 0, -12))
    b("diapason_puente", (0.5, 0.14, 0.14), (xd + 0.08, yd + 0.72, zd), LAT2, g, "Metal", r=(0, 0, -12))
    for j in (-1, 1): b(f"diapason_punta_{'L' if j < 0 else 'R'}", (0.12, 1.1, 0.12), (xd + 0.2 + j*0.2, yd + 1.28, zd), LAT2, g, "Metal", r=(0, 0, -12))
    # ---- brazos: hombrera de latón, manga de nogal con puño de encaje; der = batuta, izq = carpeta
    for L, k in (("L", -1), ("R", 1)):
        g = "arm" + L; x = 2.25*k
        b(f"hombro_{L}", (1.0, 0.9, 1.0), (x, 5.85, 0.1), LAT, g, "Metal")
        b(f"brazo_{L}", (0.76, 1.2, 0.76), (x, 4.9, 0.1), NOG3, g, "Wood")
        b(f"codo_{L}", (0.86, 0.18, 0.86), (x, 4.24, 0.1), LAT, g, "Metal")
        b(f"antebrazo_{L}", (0.8, 1.0, 0.8), (x, 3.7, 0.1), NOG, g, "Wood")
        b(f"puno_encaje_{L}", (0.96, 0.24, 0.96), (x, 3.18, 0.1), PERG, g, "Fabric")
        b(f"mano_{L}", (0.84, 0.72, 0.84), (x, 2.75, 0.05), NOG3, g, "Wood")
    g = "armR"; x = 2.25
    b("batuta", (0.1, 0.1, 2.6), (x, 2.75, -1.2), PERG, g, "Wood")
    b("batuta_mango", (0.22, 0.22, 0.5), (x, 2.75, -0.15), LAT2, g, "Metal")
    g = "armL"; x = -2.25
    b("carpeta", (0.14, 1.5, 1.1), (x - 0.5, 2.7, -0.3), CUE, g, "Leather")
    b("carpeta_hojas", (0.1, 1.38, 1.0), (x - 0.42, 2.7, -0.3), PERG, g, "Fabric")
    b("carpeta_nota", (0.04, 0.3, 0.3), (x - 0.58, 2.8, -0.3), LAT2, g, "Metal", r=(45, 0, 0))
    M.piv = {"body": [0, 2.55, 0], "legL": [-1.0, 2.5, 0], "legR": [1.0, 2.5, 0], "head": [0, 6.6, 0],
             "armL": [-2.25, 5.9, 0.1], "armR": [2.25, 5.9, 0.1], "crit1": [0, yf, zf], "crit2": [xd, yd, zd]}
    M.par = {"body": "Raiz", "legL": "body", "legR": "body", "head": "body", "armL": "body", "armR": "body", "crit1": "body", "crit2": "head"}
    M.crit = {"crit1": {"tipo": "fuelle", "modo": "fijo"}, "crit2": {"tipo": "diapason", "modo": "fijo"}}
    return M

INFO = dict(numero=105, bioma="Minijuego · La Orquesta del Granero", arquetipo="bipedo",
            silueta="armonio de granero de nogal sobre patas torneadas de piano con ruedecillas, teclado en la tripa, fuelle de cuero granate en el pecho, corona de tubos de órgano a la espalda, cabeza ovalada con nariz de tirador de registro, mostacho y cejas de crin de arco, canotier de paja con un diapasón por pluma; batuta en la derecha y carpeta de partituras en la izquierda",
            personalidad="maestro extravagante y despistado: olvida los nombres de todos pero ninguna melodía; respira a fuellazos, se ríe en acordes, llora serrín de colofonia con los finales bonitos y perdona cualquier fallo si suena con gracia",
            rasgo="el fuelle del pecho se hincha y se vacía con la música; el diapasón del sombrero vibra un tiempo antes de cada entrada",
            animacion=dict(tempo=1.0, energia=1.0, marcha="rodada", saludo="reverencia", feliz="dirigir", idle="respirar"),
            paleta=dict(base=NOG3, claro=PAJA, oscuro=NOG, laton=LAT, cera=CUE, ojo=OJO, senal=MARFIL), version=2)

if __name__ == "__main__":
    import json
    M = fuelle(); M.guardar(extra=INFO)
    d = json.load(open(f"{OUT}/modelo/golem_fuelle.json")); print(len(d["parts"]), "parts", d.get("totalSize"))
