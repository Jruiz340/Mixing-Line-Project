# PINTA · la mariquita compañera de Lucero (la grande). Cabezona, curiosa; cada élitro lleva una «nota» (una de sus manchas es una negra con plica).
import math
from sl import *

ROJO, ROJO_O, ROJO_C = "#C8372D", "#9E2A22", "#DD4B3F"
NEGRO, NEGRO_O, NEGRO_C = "#1A1716", "#0F0D0C", "#35302D"
HOV = 0.95

def mancha(M, pre, g, c, d, col=NEGRO, rot=(0, 0, 0)):
    x, y, z = c
    M.b(f"{pre}_a", (d, 0.07, d*0.45), (x, y, z), col, g, "SmoothPlastic", r=rot); M.b(f"{pre}_b", (d*0.45, 0.07, d), (x, y - 0.005, z), col, g, "SmoothPlastic", r=rot)
    M.b(f"{pre}_c", (d*0.8, 0.065, d*0.8), (x, y - 0.01, z), col, g, "SmoothPlastic", r=(rot[0], rot[1] + 45, rot[2]))

@golem(12, "pinta", "Pinta", "Compañera de Lucero", "mariquita",
       "mariquita grande de caparazón rojo brillante con siete manchas negras (una es una nota negra con plica), cabeza ancha y cabezona de ojos grandes, antenas con maza y alas transparentes que asoman bajo los élitros; vuela a media altura",
       "curiosa y cabezona: se mete donde no la llaman, no obedece a la primera y zumba en el ritmo de lo que Lucero no puede decir", "caparazón rojo con la mancha-nota",
       dict(tempo=0.7, energia=0.9, marcha="vuelo", saludo="saltito", feliz="exultante", idle="zumbido"))
def pinta():
    M = nuevo("pinta"); pal = dict(elitro=ROJO, negro=NEGRO, ala="#EFE6DA")
    b, h = "body", "head"; y0 = HOV + 0.9      # centro del cuerpo
    # ---- cuerpo (body): tórax negro con las dos manchas blancas de «cara», abdomen bajo los élitros, panza
    M.b("torax", (1.5, 0.75, 0.95), (0, y0 + 0.05, -0.38), NEGRO, b, "SmoothPlastic"); M.b("torax_cresta", (1.2, 0.3, 0.8), (0, y0 + 0.46, -0.4), NEGRO_C, b, "SmoothPlastic")
    M.b("pronoto_borde", (1.64, 0.2, 0.3), (0, y0 + 0.18, -0.9), NEGRO_O, b, "SmoothPlastic")
    for L, s in (("L", -1), ("R", 1)):
        M.b(f"pronoto_mancha_{L}", (0.38, 0.1, 0.34), (0.5*s, y0 + 0.5, -0.78), "#F1ECE0", b, "SmoothPlastic", r=(-8, -14*s, 0))
        M.b(f"hombro_{L}", (0.45, 0.5, 0.6), (0.78*s, y0 - 0.02, -0.3), NEGRO_C, b, "SmoothPlastic")
    M.b("abdomen", (1.55, 0.5, 1.75), (0, y0 - 0.12, 0.72), NEGRO_O, b, "SmoothPlastic"); M.b("panza", (1.2, 0.3, 1.5), (0, y0 - 0.45, 0.62), "#2A2523", b, "SmoothPlastic")
    for k in range(4): M.b(f"panza_segmento{k+1}", (1.1 - 0.12*k, 0.06, 0.07), (0, y0 - 0.62, 0.0 + 0.35*k + 0.05), NEGRO_C, b, "SmoothPlastic")
    # ---- cabeza grande (head): ojos grandes con brillo, cejas decididas, mandíbula, pelusa del cuello
    hz = -1.18; hy = y0 - 0.02
    M.b("cabeza", (1.55, 1.0, 0.95), (0, hy, hz), NEGRO, h, "SmoothPlastic"); M.b("cabeza_frente", (1.3, 0.35, 0.8), (0, hy + 0.55, hz + 0.05), NEGRO_C, h, "SmoothPlastic")
    M.b("cabeza_mejilla_L", (0.3, 0.6, 0.7), (-0.82, hy - 0.05, hz + 0.05), NEGRO_O, h, "SmoothPlastic"); M.b("cabeza_mejilla_R", (0.3, 0.6, 0.7), (0.82, hy - 0.05, hz + 0.05), NEGRO_O, h, "SmoothPlastic")
    M.b("cara_blanca", (0.95, 0.38, 0.1), (0, hy - 0.27, hz - 0.47), "#F1ECE0", h, "SmoothPlastic"); M.b("boca", (0.42, 0.07, 0.06), (0, hy - 0.34, hz - 0.54), "#3A2420", h, "Plastic")
    M.b("boca_comisura_L", (0.14, 0.07, 0.06), (-0.26, hy - 0.3, hz - 0.54), "#3A2420", h, "Plastic", r=(0, 0, -30)); M.b("boca_comisura_R", (0.14, 0.07, 0.06), (0.26, hy - 0.3, hz - 0.54), "#3A2420", h, "Plastic", r=(0, 0, 30))
    for L, s in (("L", -1), ("R", 1)):
        x = 0.42*s
        M.b(f"esclera_{L}", (0.56, 0.58, 0.1), (x, hy + 0.12, hz - 0.5), "#F4F0E6", h, "SmoothPlastic")
        M.b(f"ojo_{L}", (0.32, 0.38, 0.1), (x + 0.03*(-s), hy + 0.1, hz - 0.58), "#141211", h, "SmoothPlastic")
        M.b(f"ojo_brillo_{L}", (0.1, 0.1, 0.06), (x + 0.07*(-s) + 0.0, hy + 0.2, hz - 0.65), "#FFFFFF", h, "SmoothPlastic")
        M.b(f"ceja_{L}", (0.58, 0.12, 0.14), (x, hy + 0.5, hz - 0.5), NEGRO_O, h, "Plastic", r=(0, 0, -16*s))
        M.b(f"mandibula_{L}", (0.2, 0.34, 0.2), (0.22*s, hy - 0.58, hz - 0.45), NEGRO_O, h, "SmoothPlastic", r=(0, 0, 18*s))
    # ---- antenas (armL/armR): cuatro segmentos con maza, se mueven con el humor
    for L, s in (("L", -1), ("R", 1)):
        g = "arm" + L; p = np.array((0.38*s, hy + 0.55, hz - 0.3))
        for k, (dx, dy, dz) in enumerate(((0.12, 0.45, -0.3), (0.16, 0.4, -0.3), (0.16, 0.3, -0.2))):
            q = p + np.array((dx*s, dy, dz)); barra(M, f"antena{k+1}_{L}", p, q, 0.11 - 0.015*k, NEGRO_C, g, "SmoothPlastic"); p = q
        M.b(f"antena_maza_{L}", (0.32, 0.32, 0.4), tuple(p + np.array((0.04*s, 0.12, -0.08))), NEGRO, g, "SmoothPlastic", r=(-20, 0, 0)); M.b(f"antena_punta_{L}", (0.14, 0.14, 0.16), tuple(p + np.array((0.05*s, 0.3, -0.18))), "#F1ECE0", g, "SmoothPlastic")
    # ---- patas: 3 por lado, doble articulación (legL/legR)
    for L, s in (("L", -1), ("R", 1)):
        g = "leg" + L
        for k, z in enumerate((-0.55, 0.1, 0.8)):
            a = np.array((0.7*s, y0 - 0.45, z)); k1 = a + np.array((0.62*s, 0.1, -0.12*(1 - k)*0.8 + (-0.08 if k == 0 else 0.1*k))); e = k1 + np.array((0.2*s, -(k1[1] - HOV) + 0.05, 0.14*(k - 1)))
            barra(M, f"pata_muslo_{L}{k+1}", a, k1, 0.17, NEGRO, g, "SmoothPlastic"); barra(M, f"pata_tibia_{L}{k+1}", k1, e, 0.13, NEGRO_C, g, "SmoothPlastic")
            M.b(f"pata_pie_{L}{k+1}", (0.2, 0.1, 0.3), (e[0], e[1] + 0.03, e[2] - 0.08), NEGRO_O, g, "SmoothPlastic"); M.b(f"pata_rodilla_{L}{k+1}", (0.22, 0.22, 0.22), tuple(k1), NEGRO_O, g, "SmoothPlastic", r=(0, 0, 45))
    # ---- élitros (wingL/wingR): cúpula roja brillante con costura central, siete manchas y una nota negra
    for L, s in (("L", -1), ("R", 1)):
        g = "wing" + L; cx = 0.46*s; ez = 0.78
        M.b(f"elitro_base_{L}", (0.95, 0.55, 1.95), (cx, y0 + 0.28, ez), ROJO_O, g, "SmoothPlastic", r=(0, 4*s, 0)); M.b(f"elitro_{L}", (0.88, 0.5, 1.82), (cx + 0.02*s, y0 + 0.45, ez), ROJO, g, "SmoothPlastic", r=(0, 4*s, 0))
        M.b(f"elitro_cupula_{L}", (0.72, 0.28, 1.5), (cx + 0.03*s, y0 + 0.74, ez + 0.04), ROJO_C, g, "SmoothPlastic", r=(0, 4*s, 0)); M.b(f"elitro_brillo_{L}", (0.12, 0.05, 0.7), (cx - 0.12*s, y0 + 0.9, ez - 0.2), "#F8A79B", g, "SmoothPlastic", r=(0, 4*s, 0))
        M.b(f"elitro_borde_{L}", (0.2, 0.34, 1.9), (cx + 0.5*s, y0 + 0.18, ez), ROJO_O, g, "SmoothPlastic", r=(0, 4*s, 0))
    for L, s, spots in (("L", -1, ((-0.5, 0.0, 0.34), (-0.62, 0.55, 0.28), (-0.35, 1.25, 0.3))), ("R", 1, ((0.5, -0.05, 0.3), (0.64, 0.6, 0.32), (0.34, 1.3, 0.28)))):
        for k, (x, z, d) in enumerate(spots): mancha(M, f"mancha_{L}{k+1}", "wing" + L, (x, y0 + 0.95 - 0.1*abs(x) + 0.0, 0.78 + z - 0.05), d)
    M.b("elitro_costura", (0.09, 0.1, 1.88), (0, y0 + 0.82, 0.78), NEGRO, "wingL", "SmoothPlastic")
    # nota negra con plica sobre el élitro derecho (la «nota» de Pinta)
    M.b("nota_cabeza", (0.3, 0.07, 0.24), (0.52, y0 + 0.86, 1.55), NEGRO, "wingR", "SmoothPlastic", r=(0, -20, 0)); M.b("nota_plica", (0.06, 0.07, 0.62), (0.64, y0 + 0.87, 1.32), NEGRO, "wingR", "SmoothPlastic", r=(0, -4, 0))
    M.b("nota_corchete", (0.26, 0.07, 0.1), (0.76, y0 + 0.87, 1.0), NEGRO, "wingR", "SmoothPlastic", r=(0, -40, 0))
    # ---- alas traseras translúcidas (tail = izq, tail2 = der): asoman bajo los élitros
    for g, s in (("tail", -1), ("tail2", 1)):
        M.b(f"ala_{g}", (1.0, 0.04, 2.5), (0.62*s, y0 + 0.2, 1.1), "#EFE6DA", g, "Glass", r=(0, -6*s, 0), transparency=0.55)
        M.b(f"ala_nervio_{g}", (0.05, 0.05, 2.45), (0.4*s, y0 + 0.22, 1.1), "#B9AE98", g, "SmoothPlastic", r=(0, -6*s, 0)); M.b(f"ala_nervio2_{g}", (0.7, 0.05, 0.05), (0.7*s, y0 + 0.22, 1.9), "#B9AE98", g, "SmoothPlastic")
        M.b(f"ala_punta_{g}", (0.7, 0.04, 0.4), (0.7*s, y0 + 0.2, 2.2), "#C9BBA2", g, "Glass", r=(0, -6*s, 0), transparency=0.45)
    pivotes(M, {"body": (0, y0, 0.2), "head": (0, hy, -0.7), "armL": (-0.38, hy + 0.55, hz - 0.3), "armR": (0.38, hy + 0.55, hz - 0.3), "legL": (-0.7, y0 - 0.45, 0.1), "legR": (0.7, y0 - 0.45, 0.1),
                 "wingL": (-0.12, y0 + 0.65, -0.1), "wingR": (0.12, y0 + 0.65, -0.1), "tail": (-0.2, y0 + 0.2, 0.2), "tail2": (0.2, y0 + 0.2, 0.2)},
            par={"wingL": "body", "wingR": "body", "tail": "body", "tail2": "body", "armL": "head", "armR": "head"})
    return M, pal
