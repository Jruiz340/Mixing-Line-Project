# LOS MUDOS · muñecos de fieltro encapuchados con un botón de latón cosido donde iría la boca. Tres tipos: Raso, Plomo, Polilla.
import math
from sl import *

GRIS = dict(base="#8A857F", claro="#A09B94", oscuro="#625E59", capa="#6F6A66")

def _cara(M, g, y, zf, kind):
    """cara dentro de la capucha: abertura oscura, dos puntitos de luz y un botón de latón en lugar de boca."""
    M.b("abertura", (1.02, 0.86, 0.14), (0, y, zf), "#241E1B", g)
    M.b("abertura_marco", (1.2, 0.99, 0.1), (0, y, zf + 0.04), "#4E4A46", g, "Fabric")
    if kind == "plomo":   # párpados pesados
        for L, s in (("L", -1), ("R", 1)):
            M.b(f"ojo_{L}", (0.2, 0.09, 0.06), (0.25*s, y + 0.13, zf - 0.07), LUZ, g, "Neon")
            M.b(f"parpado_{L}", (0.3, 0.12, 0.08), (0.25*s, y + 0.2, zf - 0.08), "#4E4A46", g, "Fabric")
    else:
        for L, s in (("L", -1), ("R", 1)): M.b(f"ojo_{L}", (0.13, 0.15, 0.06), (0.25*s, y + 0.15, zf - 0.07), LUZ, g, "Neon")
    boton(M, "boton_boca", g, (0, y - 0.2, zf - 0.09), r=0.27 if kind != "plomo" else 0.24, agujeros=4)

def _capucha(M, g, y0, ancho, kind, inclina=0.0):
    w = ancho
    M.b("capucha", (w, 1.25, w*0.88), (0, y0, -0.02), "#8A857F" if kind != "plomo" else "#7E7A75", g, "Fabric")
    M.b("capucha_lado_L", (0.2, 1.1, w*0.8), (-w/2 - 0.04, y0 - 0.05, 0.0), "#625E59", g, "Fabric"); M.b("capucha_lado_R", (0.2, 1.1, w*0.8), (w/2 + 0.04, y0 - 0.05, 0.0), "#625E59", g, "Fabric")
    M.b("capucha_borde", (w + 0.12, 0.22, w*0.88 + 0.12), (0, y0 - 0.62, -0.02), "#A09B94", g, "Fabric")
    # punta: tres tiers que se doblan hacia un lado (como un gorro caído)
    tw = [w*0.8, w*0.58, w*0.4, w*0.26]; y = y0 + 0.62; sg = (1 if kind != "polilla" else -1)
    for k, ww in enumerate(tw):
        M.b(f"punta{k+1}", (ww, 0.4, ww*0.85), (0.15*k*k*sg + inclina*k, y + 0.19, -0.02 + 0.04*k), ("#8A857F", "#A09B94", "#8A857F", "#A09B94")[k], g, "Fabric", r=(0, 0, -(14 if kind != "polilla" else 0)*k*sg))
        y += 0.37
    kk = 3; xl = 0.15*kk*kk*sg + inclina*kk
    M.b("pompon", (0.26, 0.26, 0.26), (xl + 0.06*sg, y - 0.1, 0.05), "#625E59", g, "Fabric", r=(0, 0, -(14 if kind != "polilla" else 0)*kk*sg))
    costura(M, "costura_capucha", g, (0.0, y0 - 0.5, -w*0.44 - 0.03), (0.0, y0 + 0.55, -w*0.44 - 0.03), HILO, n=5, tam=(0.04, 0.14, 0.03))

def _brazo(M, g, s, kind, largo=0.9, col="#6F6A66", y=1.7, x=0.98):
    M.b(f"hombro_{g[-1]}", (0.55, 0.5, 0.55), (x*s, y + 0.3, 0.0), "#625E59", g, "Fabric")
    M.b(f"manga_{g[-1]}", (0.46, largo, 0.46), (x*s + 0.05*s, y - 0.2, -0.05), col, g, "Fabric", r=(0, 0, 0))
    M.b(f"puno_{g[-1]}", (0.54, 0.16, 0.54), (x*s + 0.05*s, y - 0.2 - largo/2 + 0.05, -0.05), "#A09B94", g, "Fabric")
    M.b(f"mano_{g[-1]}", (0.56, 0.4, 0.5), (x*s + 0.06*s, y - 0.2 - largo/2 - 0.2, -0.08), "#A09B94", g, "Fabric")
    M.b(f"pulgar_{g[-1]}", (0.18, 0.24, 0.2), (x*s + 0.06*s + 0.25*s*-1, y - 0.2 - largo/2 - 0.12, -0.2), "#A09B94", g, "Fabric")

# ===================================================================== MUDO RASO
@golem(2, "raso", "Mudo Raso", "Gran Teatro", "mudo",
       "muñeco encapuchado de fieltro gris, 3.6 studs; capucha caída con punta torcida y un botón de latón gigante como boca; cubre cosas con un trapo gris",
       "callado, obediente, un poco perdido; siempre en grupo, no ataca: cubre y calla", "botón de latón por boca y un trapo gris en la mano",
       dict(tempo=0.85, energia=0.5, marcha="trote", saludo="no", feliz="no", idle="calmo"))
def raso():
    M = nuevo("raso"); pal = dict(GRIS, ojo=LUZ, laton=LATON, cuenca="#241E1B")
    b = "body"
    # piernas y botas
    for L, s in (("L", -1), ("R", 1)):
        g = "leg" + L
        M.b(f"pierna_{L}", (0.42, 0.7, 0.42), (0.38*s, 0.75, 0.0), "#625E59", g, "Fabric")
        M.b(f"bota_{L}", (0.62, 0.36, 0.86), (0.38*s, 0.2, -0.12), "#4E4A46", g, "Fabric")
        M.b(f"bota_punta_{L}", (0.5, 0.2, 0.2), (0.38*s, 0.15, -0.58), "#625E59", g, "Fabric")
        costura(M, f"cos_bota_{L}", g, (0.38*s - 0.2, 0.37, -0.1), (0.38*s + 0.2, 0.37, -0.1), HILO, n=3, tam=(0.07, 0.04, 0.04))
    # capa-túnica de fieltro en tiers, borde deshilachado
    M.b("nucleo", (1.0, 1.7, 0.8), (0, 1.75, 0.0), "#4E4A46", b, "Fabric")
    for k, (y, r0, r1) in enumerate(((1.15, 1.05, 0.9), (1.7, 0.9, 0.78), (2.2, 0.78, 0.64))):
        rm = (r0 + r1)/2; tilt = math.degrees(math.atan2(r0 - r1, 0.55)); w = 2*rm*math.tan(math.pi/8)*1.14
        aro(M, f"capa{k+1}_", b, y, rm, rm*0.86, 8, (w, 0.62, 0.22), None, "Fabric", tilt=tilt, cols=["#6F6A66", "#7C7771"], jit=0.02, semilla=k)
    M.b("esclavina", (1.9, 0.34, 1.5), (0, 2.58, 0.0), "#8A857F", b, "Fabric")
    for i in range(9): M.b(f"fleco{i+1}", (0.12, 0.26, 0.1), (-0.72 + i*0.18, 0.88, -0.74 + (0.04 if i % 2 else 0)), "#625E59", b, "Fabric")
    M.b("cinturon", (1.7, 0.14, 1.3), (0, 1.62, 0.0), "#4E4A46", b, "Fabric")
    M.b("hebilla", (0.26, 0.3, 0.1), (0, 1.62, -0.7), LATON, b, "Metal")
    remiendo(M, "remiendo", b, (-0.35, 2.0, -0.62), w=0.4, h=0.34, col="#58544F")
    # capucha
    h = "head"; M.b("cuello", (0.7, 0.3, 0.7), (0, 2.78, 0.0), "#625E59", h, "Fabric")
    _capucha(M, h, 3.45, 1.55, "raso"); _cara(M, h, 3.42, -0.7, "raso")
    # brazos; el derecho sostiene un trapo gris (lo que usan para cubrir las cosas)
    _brazo(M, "armL", -1, "raso"); _brazo(M, "armR", 1, "raso")
    g = "armR"
    M.b("trapo1", (1.15, 1.5, 0.1), (1.35, 1.0, -0.62), "#9A958E", g, "Fabric", r=(0, -12, 4)); M.b("trapo2", (0.5, 1.1, 0.1), (0.9, 0.82, -0.72), "#8A857F", g, "Fabric", r=(0, -12, -6))
    M.b("trapo3", (0.55, 0.8, 0.1), (1.75, 0.55, -0.6), "#7C7771", g, "Fabric", r=(0, -12, 8)); M.b("trapo_borde", (1.25, 0.12, 0.14), (1.35, 1.78, -0.6), "#7C7771", g, "Fabric", r=(0, -12, 4))
    pivotes(M, {"body": (0, 1.1, 0), "legL": (-0.38, 0.95, 0), "legR": (0.38, 0.95, 0), "head": (0, 2.75, 0), "armL": (-0.98, 2.2, 0), "armR": (0.98, 2.2, 0)})
    return M, pal

# ===================================================================== MUDO PLOMO
@golem(3, "plomo", "Mudo Plomo", "Gran Teatro", "mudo",
       "mudo bajo y ancho (3 studs), botas de plomo enormes y una plancha de plomo remachada en el pecho; hombros caídos, capucha aplastada; camina muy despacio",
       "cansado y pesado, arrastra los pies; cuando se detiene nada lo mueve", "plancha de plomo en el pecho y botas de plomo",
       dict(tempo=1.5, energia=0.3, marcha="arrastrado", saludo="no", feliz="no", idle="pesado"))
def plomo():
    M = nuevo("plomo"); pal = dict(GRIS, ojo=LUZ, laton=LATON, plomo="#5A6068", cuenca="#241E1B")
    b = "body"; PL, PL2 = "#5A6068", "#474C53"
    for L, s in (("L", -1), ("R", 1)):
        g = "leg" + L
        M.b(f"pierna_{L}", (0.55, 0.5, 0.55), (0.55*s, 0.7, 0.0), "#625E59", g, "Fabric")
        M.b(f"bota_{L}", (0.95, 0.55, 1.25), (0.55*s, 0.28, -0.1), PL, g, "Metal")
        M.b(f"bota_suela_{L}", (1.0, 0.14, 1.3), (0.55*s, 0.06, -0.1), PL2, g, "Metal")
        M.b(f"bota_caña_{L}", (0.8, 0.3, 0.8), (0.55*s, 0.62, 0.0), PL2, g, "Metal")
        for k in range(3): M.b(f"remache_{L}{k+1}", (0.12, 0.12, 0.08), (0.55*s - 0.25 + k*0.25, 0.4, -0.74), "#8A9097", g, "Metal")
    M.b("tunica1", (2.3, 0.7, 1.5), (0, 1.25, 0.0), "#625E59", b, "Fabric"); M.b("tunica2", (2.05, 0.6, 1.35), (0, 1.8, 0.0), "#6F6A66", b, "Fabric")
    M.b("esclavina", (2.45, 0.4, 1.65), (0, 2.2, 0.0), "#7C7771", b, "Fabric")
    M.b("plancha", (1.35, 1.05, 0.2), (0, 1.8, -0.8), PL, b, "Metal")
    M.b("plancha_borde", (1.5, 0.12, 0.26), (0, 2.36, -0.8), PL2, b, "Metal"); M.b("plancha_borde2", (1.5, 0.12, 0.26), (0, 1.25, -0.8), PL2, b, "Metal")
    for k, (x, y) in enumerate(((-0.55, 2.2), (0.55, 2.2), (-0.55, 1.4), (0.55, 1.4))): M.b(f"remache{k+1}", (0.16, 0.16, 0.1), (x, y, -0.93), "#8A9097", b, "Metal")
    M.b("correa_L", (0.14, 1.3, 0.1), (-0.78, 2.0, -0.83), "#3E3A36", b, "Leather", r=(0, 0, 8)); M.b("correa_R", (0.14, 1.3, 0.1), (0.78, 2.0, -0.83), "#3E3A36", b, "Leather", r=(0, 0, -8))
    for k in range(6): M.b(f"fleco{k+1}", (0.14, 0.3, 0.1), (-0.95 + k*0.38, 0.85, -0.74), "#4E4A46", b, "Fabric")
    h = "head"; M.b("cuello", (0.9, 0.3, 0.8), (0, 2.5, 0.0), "#625E59", h, "Fabric")
    M.b("capucha", (1.85, 1.0, 1.4), (0, 3.0, -0.02), "#7E7A75", h, "Fabric")
    M.b("capucha_lado_L", (0.22, 0.9, 1.25), (-1.0, 2.95, 0.0), "#625E59", h, "Fabric"); M.b("capucha_lado_R", (0.22, 0.9, 1.25), (1.0, 2.95, 0.0), "#625E59", h, "Fabric")
    M.b("capucha_borde", (1.98, 0.22, 1.52), (0, 2.5, -0.02), "#A09B94", h, "Fabric")
    for k, ww in enumerate((1.35, 0.9)): M.b(f"punta{k+1}", (ww, 0.34, ww*0.85), (0.1*k, 3.65 + k*0.32, 0.0), ("#7E7A75", "#8A857F")[k], h, "Fabric", r=(0, 0, -16*k))
    M.b("pompon", (0.28, 0.28, 0.28), (0.1 + 0.1, 4.0, 0.0), "#625E59", h, "Fabric", r=(0, 0, -16))
    _cara(M, h, 3.0, -0.73, "plomo")
    for L, s in (("L", -1), ("R", 1)):
        g = "arm" + L
        M.b(f"hombro_{L}", (0.7, 0.5, 0.7), (1.28*s, 2.0, 0.0), "#625E59", g, "Fabric"); M.b(f"manga_{L}", (0.56, 1.0, 0.56), (1.33*s, 1.4, -0.05), "#6F6A66", g, "Fabric")
        M.b(f"peso_{L}", (0.62, 0.5, 0.62), (1.35*s, 0.78, -0.05), PL, g, "Metal"); M.b(f"mano_{L}", (0.6, 0.4, 0.5), (1.36*s, 0.4, -0.08), "#A09B94", g, "Fabric")
        M.b(f"cadena_{L}", (0.07, 0.3, 0.07), (1.35*s, 1.1, -0.4), "#8A9097", g, "Metal")
    pivotes(M, {"body": (0, 1.1, 0), "legL": (-0.55, 0.95, 0), "legR": (0.55, 0.95, 0), "head": (0, 2.45, 0), "armL": (-1.28, 2.05, 0), "armR": (1.28, 2.05, 0)})
    return M, pal

# ===================================================================== MUDO POLILLA
@golem(4, "polilla", "Mudo Polilla", "Gran Teatro", "mudo_volador",
       "mudo delgado que flota con grandes alas de polilla color ceniza-lavanda con ojos pintados; antenas plumosas en la capucha; capa raída",
       "inquieto y glotón de color: se acerca a lo que brilla y se lo come", "alas de polilla; come el color de lo que roza",
       dict(tempo=0.7, energia=0.8, marcha="flota", saludo="no", feliz="no", idle="aleteo"))
def polilla():
    M = nuevo("polilla"); pal = dict(GRIS, ojo=LUZ, laton=LATON, ala="#A58AA8", cuenca="#241E1B")
    b = "body"; AL, AL2, AL3 = "#9A8499", "#7E6B7F", "#C2B3C0"
    for L, s in (("L", -1), ("R", 1)):
        g = "leg" + L
        M.b(f"pierna_{L}", (0.3, 0.9, 0.3), (0.26*s, 0.85, 0.0), "#625E59", g, "Fabric"); M.b(f"pie_{L}", (0.4, 0.2, 0.6), (0.26*s, 0.3, -0.1), "#4E4A46", g, "Fabric")
    M.b("tunica1", (1.15, 0.8, 0.95), (0, 1.55, 0.0), "#6F6A66", b, "Fabric"); M.b("tunica2", (1.0, 0.7, 0.85), (0, 2.2, 0.0), "#7C7771", b, "Fabric")
    M.b("esclavina", (1.5, 0.3, 1.1), (0, 2.65, 0.0), "#8A857F", b, "Fabric")
    for i in range(7): M.b(f"giron{i+1}", (0.15, 0.55 + 0.2*(i % 3), 0.1), (-0.5 + i*0.17, 1.0 - 0.08*(i % 3), -0.45 + 0.02*i), "#625E59", b, "Fabric", r=(0, 0, 4*(i - 3)))
    M.b("cinturon", (1.1, 0.12, 0.92), (0, 1.9, 0.0), "#4E4A46", b, "Fabric")
    # polvillo de color robado: 3 motas pequeñas encima del hombro
    for k, (x, y, z, c) in enumerate(((0.6, 3.0, 0.2, "#D9A23C"), (-0.55, 2.95, 0.3, "#C9889A"), (0.2, 3.2, 0.4, "#7FA06A"))): M.b(f"mota{k+1}", (0.12, 0.12, 0.12), (x, y, z), c, b, "SmoothPlastic")
    h = "head"; M.b("cuello", (0.6, 0.25, 0.6), (0, 2.95, 0.0), "#625E59", h, "Fabric")
    _capucha(M, h, 3.55, 1.3, "polilla"); _cara(M, h, 3.5, -0.58, "polilla")
    for L, s in (("L", -1), ("R", 1)):   # antenas plumosas
        M.b(f"antena_{L}", (0.08, 0.9, 0.08), (0.35*s, 4.55, -0.1), "#4E4A46", h, "Plastic", r=(0, 0, -24*s))
        for k in range(5): M.b(f"pluma_{L}{k+1}", (0.3 - 0.03*k, 0.07, 0.07), (0.35*s + 0.12*s*(k+1) + 0.0, 4.35 + 0.17*k, -0.1), "#3E3A36", h, "Plastic", r=(0, 0, -24*s))
    _brazo(M, "armL", -1, "polilla", largo=0.8, y=2.2, x=0.78); _brazo(M, "armR", 1, "polilla", largo=0.8, y=2.2, x=0.78)
    # alas de polilla (dos pares por lado), con ojos pintados y borde pálido
    for L, s in (("L", -1), ("R", 1)):
        g = "wing" + L
        M.b(f"ala_raiz_{L}", (0.6, 0.9, 0.12), (0.5*s, 2.5, 0.65), AL2, g, "Fabric")
        M.b(f"ala_alta_{L}", (1.9, 1.7, 0.1), (1.45*s, 3.05, 0.78), AL, g, "Fabric", r=(0, 0, -14*s)); M.b(f"ala_alta_punta_{L}", (0.9, 0.9, 0.09), (2.55*s, 3.65, 0.8), AL, g, "Fabric", r=(0, 0, -30*s))
        M.b(f"ala_baja_{L}", (1.4, 1.5, 0.1), (1.15*s, 1.85, 0.8), AL2, g, "Fabric", r=(0, 0, 16*s)); M.b(f"ala_baja_punta_{L}", (0.7, 0.8, 0.09), (1.7*s, 1.2, 0.82), AL2, g, "Fabric", r=(0, 0, 28*s))
        M.b(f"ala_borde_{L}", (0.12, 2.0, 0.12), (2.2*s, 3.15, 0.8), AL3, g, "Fabric", r=(0, 0, -14*s))
        M.b(f"ojo_ala_{L}", (0.6, 0.6, 0.06), (1.6*s, 3.1, 0.7), AL3, g, "Fabric", r=(0, 0, 45)); M.b(f"ojo_ala_in_{L}", (0.34, 0.34, 0.06), (1.6*s, 3.1, 0.66), "#3E3A36", g, "Fabric", r=(0, 0, 45))
        M.b(f"ojo_ala_pupila_{L}", (0.12, 0.12, 0.05), (1.6*s, 3.1, 0.62), LUZ, g, "SmoothPlastic", r=(0, 0, 45))
        for k in range(3): M.b(f"vena_{L}{k+1}", (0.8, 0.05, 0.05), (1.1*s + 0.2*k*s, 2.6 + 0.3*k, 0.7), AL2, g, "Fabric", r=(0, 0, (-20 - 15*k)*s))
        M.b(f"agujero_{L}", (0.22, 0.22, 0.12), (1.9*s, 2.5, 0.8), "#241E1B", g)
    pivotes(M, {"body": (0, 1.4, 0), "legL": (-0.26, 1.3, 0), "legR": (0.26, 1.3, 0), "head": (0, 2.9, 0), "armL": (-0.78, 2.6, 0), "armR": (0.78, 2.6, 0),
                "wingL": (-0.4, 2.5, 0.65), "wingR": (0.4, 2.5, 0.65)}, par={"wingL": "body", "wingR": "body"})
    return M, pal
