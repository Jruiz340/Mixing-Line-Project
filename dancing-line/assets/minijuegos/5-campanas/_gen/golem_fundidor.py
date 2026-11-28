# Golem único de «La Campanería»: Golem Fundidor — «Tío Crisol» (#106).
# El horno vivo que funde las campanas del pueblo: BAJO y ANCHÍSIMO (lo contrario de Doña Badajo, la torre flaca sobre zancos de la Comba).
# Piernas cortas de ladrillo con botas de hierro, cuerpo-horno abombado de ladrillo con la BOCA DEL HORNO encendida en la tripa (crit1: las
# brasas laten), mandil de cuero con remaches de bronce y un cinturón de campanitas de prueba; cabeza-CRISOL de barro cocido con pico de
# colada, ojos de brasa, cejas y barbaza de hollín; chimenea corta por sombrero con sombrerete que bota al soltar humo (crit2).
# Mano derecha: martillo de afinar con cabeza de bronce; izquierda: tenazas sujetando una campanita recién fundida.
import sys, math
sys.path.insert(0, "/workspace/mixing-line-v4/golems/_gen")
import comun
OUT = "/workspace/mixing-line-v5/minijuegos-ritmo/5-campanas/personajes"
comun.RAIZ = OUT
from comun import Modelo

LAD, LAD2, LAD3, MORT = "#9A4B34", "#83402C", "#B0603F", "#C9B79C"
HIE, HIE2, BRO, BRO2, BRO3 = "#3A3532", "#55504B", "#A8743A", "#C08A48", "#7A5228"
CUE, CUE2, BARRO, BARRO2 = "#6B4A2E", "#553A24", "#B97A52", "#A0663F"
BRASA, BRASA2, LLAMA, HOLLIN, HOLLIN2, OSC = "#FF8A3A", "#FFC266", "#FFE29A", "#4A4440", "#5E5752", "#241A14"

def fundidor():
    M = Modelo("fundidor", "Golem Fundidor")
    b = M.b
    # ---- piernas: tocones de ladrillo con faja de hierro y botas de hierro con remaches
    for L, k in (("L", -1), ("R", 1)):
        g = "leg" + L; x = 1.45*k
        b(f"bota_{L}", (1.5, 0.7, 1.8), (x, 0.35, -0.15), HIE, g, "Metal")
        b(f"bota_puntera_{L}", (1.3, 0.5, 0.5), (x, 0.3, -1.1), HIE2, g, "Metal")
        for j in (-1, 1): b(f"bota_remache_{L}{j}", (0.18, 0.18, 0.1), (x + j*0.45, 0.45, -1.06), BRO2, g, "Metal")
        b(f"pierna_{L}", (1.3, 1.1, 1.3), (x, 1.25, 0), LAD, g, "Brick")
        b(f"pierna_faja_{L}", (1.38, 0.2, 1.38), (x, 1.5, 0), HIE, g, "Metal")
    # ---- cuerpo: horno abombado de ladrillo (capas que se ensanchan y estrechan) + boca del horno
    g = "body"
    for i, (w, h, d, y) in enumerate(((4.6, 0.7, 3.4, 2.15), (5.4, 1.2, 3.9, 3.1), (5.6, 1.1, 4.0, 4.25), (5.0, 0.8, 3.7, 5.2), (4.0, 0.5, 3.0, 5.8))):
        b(f"horno_{i}", (w, h, d), (0, y, 0.1), (LAD, LAD2, LAD, LAD3, LAD2)[i], g, "Brick")
    for i, y in enumerate((2.5, 3.7, 4.8)):              # juntas de mortero (relieve)
        b(f"junta_{i}", (5.0 + (i == 1)*0.62, 0.08, 0.06), (0, y, -1.88 - (i == 1)*0.1), MORT, g, "Concrete")
    for L, k in (("L", -1), ("R", 1)):
        b(f"costado_aro_{L}", (0.1, 1.9, 2.6), (k*2.82, 3.7, 0.1), HIE, g, "Metal")
        b(f"costado_tornillo_{L}", (0.16, 0.4, 0.4), (k*2.88, 3.7, 0.1), BRO2, g, "Metal")
    # boca del horno: arco de hierro con puertecilla abierta (bisagra) y brasas dentro (crit1)
    b("boca_marco", (2.2, 1.7, 0.2), (0, 3.55, -2.02), HIE, g, "Metal")
    b("boca_hueco", (1.7, 1.25, 0.1), (0, 3.45, -2.05), OSC, g, "SmoothPlastic")
    b("boca_arco", (1.9, 0.3, 0.24), (0, 4.42, -2.04), HIE2, g, "Metal")
    b("puertecilla", (0.12, 1.2, 1.0), (1.32, 3.45, -2.5), HIE2, g, "Metal", r=(0, 30, 0))
    b("puertecilla_pomo", (0.2, 0.2, 0.2), (1.62, 3.45, -2.95), BRO2, g, "Metal")
    # mandil de cuero con remaches y bolsillo con una lima
    b("mandil", (3.4, 1.3, 0.12), (0, 2.25, -2.0), CUE, g, "Leather")
    b("mandil_bolsillo", (1.0, 0.6, 0.08), (-0.9, 2.15, -2.1), CUE2, g, "Leather")
    b("mandil_lima", (0.12, 0.7, 0.1), (-0.75, 2.6, -2.15), HIE2, g, "Metal")
    for j in range(4): b(f"mandil_remache_{j}", (0.14, 0.14, 0.06), (-1.4 + j*0.93, 2.82, -2.08), BRO2, g, "Metal")
    # cinturón con campanitas de prueba colgando
    b("cinturon", (5.5, 0.32, 3.95), (0, 2.75, 0.1), CUE2, g, "Leather")
    b("hebilla", (0.6, 0.45, 0.1), (0, 2.75, -1.9), BRO2, g, "Metal")
    for j, x in enumerate((-2.2, 1.6, 2.35)):
        b(f"campanita_{j}", (0.5, 0.55, 0.5), (x, 2.3, -1.65 + abs(x)*0.2), (BRO, BRO2, BRO)[j], g, "Metal")
        b(f"campanita_labio_{j}", (0.62, 0.12, 0.62), (x, 2.05, -1.65 + abs(x)*0.2), BRO3, g, "Metal")
    # espalda: saco de arena de moldes y conducto de cobre
    b("saco", (2.4, 1.6, 1.0), (0, 3.9, 2.4), "#B8A27A", g, "Fabric")
    b("saco_cuerda", (2.5, 0.16, 1.06), (0, 4.4, 2.4), "#8A7550", g, "Fabric")
    b("conducto", (0.5, 2.6, 0.5), (-1.9, 4.6, 1.9), BRO, g, "Metal")
    # ---- BRASAS del horno (crit1): laten con el compás
    g = "crit1"
    b("brasa_fondo", (1.5, 0.5, 0.3), (0, 3.05, -2.12), BRASA, g, "Neon")
    for j, (x, h) in enumerate(((-0.45, 0.6), (0.0, 0.85), (0.45, 0.55))):
        b(f"llama_{j}", (0.36, h, 0.12), (x, 3.3 + h/2, -2.16), (BRASA2, LLAMA, BRASA2)[j], g, "Neon")
    # ---- cabeza: CRISOL de barro cocido (más ancho arriba), cara con ojos de brasa, cejas y barbaza de hollín
    g = "head"; yh = 7.2; hz = -0.1; zf = -1.1 + hz
    b("cuello", (2.0, 0.4, 1.8), (0, 6.2, 0), HIE, g, "Metal")
    b("crisol_base", (2.3, 0.6, 2.0), (0, 6.6, hz), BARRO2, g, "Slate")
    b("crisol", (2.8, 1.6, 2.3), (0, yh + 0.1, hz), BARRO, g, "Slate")
    b("crisol_boca", (3.2, 0.45, 2.6), (0, yh + 1.05, hz), BARRO2, g, "Slate")
    b("crisol_filo", (3.3, 0.08, 2.7), (0, yh + 1.25, hz), BRO3, g, "Metal")
    b("pico_colada", (0.9, 0.3, 0.9), (1.85, yh + 1.12, hz - 0.7), BARRO2, g, "Slate", r=(0, 45, 18))
    b("pico_gota", (0.26, 0.26, 0.26), (2.2, yh + 0.8, hz - 1.0), BRASA2, g, "Neon")
    for L, k in (("L", -1), ("R", 1)):
        x = 0.62*k; ye = yh + 0.3
        b(f"ojo_cuenca_{L}", (0.62, 0.48, 0.08), (x, ye, zf - 0.1), OSC, g, "SmoothPlastic")
        b(f"ojo_{L}", (0.4, 0.3, 0.06), (x, ye, zf - 0.14), BRASA2, g, "Neon")
        b(f"pupila_{L}", (0.14, 0.18, 0.04), (x + 0.03*k, ye, zf - 0.18), OSC, g, "SmoothPlastic")
        b(f"ceja_{L}", (0.9, 0.3, 0.3), (x + 0.08*k, ye + 0.42, zf - 0.12), HOLLIN, g, "Fabric", r=(0, 0, 10*k))
        b(f"moflete_{L}", (0.45, 0.25, 0.06), (k*1.0, yh - 0.12, zf - 0.08), "#D06A4A", g, "SmoothPlastic")
        b(f"asa_{L}", (0.3, 0.7, 0.7), (k*1.55, yh + 0.2, hz), HIE, g, "Metal")
    b("nariz", (0.6, 0.55, 0.5), (0, yh - 0.05, zf - 0.3), BARRO2, g, "Slate")
    b("nariz_punta", (0.4, 0.3, 0.3), (0, yh - 0.22, zf - 0.5), "#C97C54", g, "Slate")
    b("barba", (2.6, 1.3, 0.7), (0, yh - 0.85, zf + 0.15), HOLLIN, g, "Fabric")
    b("barba_punta", (1.6, 0.6, 0.6), (0, yh - 1.6, zf + 0.15), HOLLIN2, g, "Fabric")
    for L, k in (("L", -1), ("R", 1)):
        b(f"barba_lado_{L}", (0.6, 1.1, 1.0), (k*1.3, yh - 0.55, zf + 0.5), HOLLIN, g, "Fabric")
    b("bigote", (1.6, 0.32, 0.3), (0, yh - 0.42, zf - 0.22), HOLLIN2, g, "Fabric")
    b("boca", (0.7, 0.14, 0.06), (0, yh - 0.68, zf - 0.22), OSC, g)
    # ---- sombrero-chimenea con sombrerete (crit2): bota al soltar humo
    b("chimenea", (1.1, 1.2, 1.1), (-0.4, yh + 1.85, hz + 0.2), LAD2, g, "Brick")
    b("chimenea_aro", (1.25, 0.18, 1.25), (-0.4, yh + 2.3, hz + 0.2), HIE, g, "Metal")
    g = "crit2"; xs, ys, zs = -0.4, yh + 2.75, hz + 0.2
    for j in range(2): b(f"sombrerete_pata_{j}", (0.1, 0.4, 0.1), (xs + (j*2 - 1)*0.4, ys - 0.15, zs), HIE, g, "Metal")
    b("sombrerete", (1.5, 0.16, 1.5), (xs, ys + 0.1, zs), HIE2, g, "Metal")
    b("sombrerete_punta", (0.9, 0.2, 0.9), (xs, ys + 0.28, zs), HIE2, g, "Metal")
    # ---- brazos: hombro de ladrillo con faja de hierro, guantelete de cuero; der = martillo de afinar, izq = tenazas con campanita
    for L, k in (("L", -1), ("R", 1)):
        g = "arm" + L; x = 3.25*k
        b(f"hombro_{L}", (1.5, 1.4, 1.5), (x, 5.15, 0.1), LAD3, g, "Brick")
        b(f"hombro_faja_{L}", (1.58, 0.22, 1.58), (x, 4.6, 0.1), HIE, g, "Metal")
        b(f"brazo_{L}", (1.2, 1.1, 1.2), (x, 3.95, 0.1), LAD, g, "Brick")
        b(f"guante_{L}", (1.4, 1.2, 1.4), (x, 2.85, 0.05), CUE, g, "Leather")
        b(f"guante_vuelta_{L}", (1.5, 0.3, 1.5), (x, 3.4, 0.05), CUE2, g, "Leather")
        b(f"mano_{L}", (1.2, 0.8, 1.2), (x, 1.95, 0.0), CUE2, g, "Leather")
    g = "armR"; x = 3.25
    b("martillo_mango", (0.22, 0.22, 2.4), (x, 1.95, -1.1), "#6E5236", g, "Wood")
    b("martillo_cabeza", (0.7, 0.7, 1.3), (x, 1.95, -2.4), BRO2, g, "Metal", r=(0, 90, 0))
    b("martillo_aro", (0.76, 0.76, 0.16), (x, 1.95, -2.0), BRO3, g, "Metal")
    g = "armL"; x = -3.25
    for j in (-1, 1): b(f"tenaza_{'a' if j < 0 else 'b'}", (0.14, 0.14, 1.9), (x + j*0.18, 1.85, -1.1), HIE, g, "Metal", r=(0, j*6, 0))
    b("tenaza_campanita", (0.7, 0.75, 0.7), (x, 1.75, -2.15), BRO2, g, "Metal")
    b("tenaza_campanita_labio", (0.86, 0.14, 0.86), (x, 1.42, -2.15), BRO, g, "Metal")
    M.piv = {"body": [0, 1.8, 0], "legL": [-1.45, 1.8, 0], "legR": [1.45, 1.8, 0], "head": [0, 6.1, 0],
             "armL": [-3.25, 5.4, 0.1], "armR": [3.25, 5.4, 0.1], "crit1": [0, 3.3, -1.9], "crit2": [xs, ys, zs]}
    M.par = {"body": "Raiz", "legL": "body", "legR": "body", "head": "body", "armL": "body", "armR": "body", "crit1": "body", "crit2": "head"}
    M.crit = {"crit1": {"tipo": "brasas", "modo": "fijo"}, "crit2": {"tipo": "sombrerete", "modo": "fijo"}}
    return M

INFO = dict(numero=106, bioma="Minijuego · La Campanería", arquetipo="bipedo",
            silueta="horno de fundir campanas, bajo y anchísimo: piernas cortas de ladrillo con botas de hierro, cuerpo abombado de ladrillo con la boca del horno encendida en la tripa, mandil de cuero con remaches y cinturón de campanitas de prueba, cabeza-crisol de barro con pico de colada, ojos de brasa, cejas y barbaza de hollín, chimenea corta con sombrerete por sombrero; martillo de afinar de bronce en la derecha y tenazas con una campanita en la izquierda",
            personalidad="fundidor gruñón y orgulloso: presume de no haber fundido jamás una campana desafinada, prueba cada nota con un martillazo y la tararea grave como un trueno; refunfuña cuando alguien se adelanta, pero se le ponen las mejillas al rojo vivo y suelta un humo de alegría cuando todo el coro acierta",
            rasgo="las brasas de la tripa laten con el compás y se avivan con la armonía; el sombrerete de la chimenea bota y suelta humo al acabar cada frase",
            animacion=dict(tempo=0.9, energia=0.9, marcha="pesada", saludo="martillazo", feliz="golpear_yunque", idle="resoplar"),
            paleta=dict(base=LAD, claro=BARRO, oscuro=LAD2, laton=BRO2, cera=CUE, ojo=BRASA2, senal=HOLLIN), version=1)

if __name__ == "__main__":
    import json
    M = fundidor(); M.guardar(extra=INFO)
    d = json.load(open(f"{OUT}/modelo/golem_fundidor.json")); print(len(d["parts"]), "parts", d.get("totalSize"))
