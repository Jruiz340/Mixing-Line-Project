# DOÑA CONCHA · la apuntadora. Se ve de la cintura para arriba dentro de una concha de vieira (cabina de nogal y crema).
import math
from sl import *
from hum import hum, pivs

NOGAL, NOGAL_O, NOGAL_C = "#6B4A2E", "#4E3420", "#82603E"
CONCHA_A, CONCHA_B, CONCHA_C = "#C9B79C", "#8A6B47", "#DCCDB4"
MUSGO, MUSGO_O, MUSGO_C = "#58654A", "#434E38", "#6D7B5C"
TINTA = "#2F3A5A"; LAMP = "#FFE2A8"
PIEL = "#D9BFA3"

def ink(M, g, x, y, z, n=3, s=0.14):
    for i in range(n): M.b(f"tinta_{g}_{i+1}_{round(x*10)}", (s*(1.4 - 0.25*i), s*0.7, 0.04), (x + 0.12*(i - 1), y + 0.1*((i*2) % 3 - 1), z), TINTA, g, "SmoothPlastic")

@golem(7, "concha", "Doña Concha", "Escenario del parque", "apuntadora",
       "solo de la cintura para arriba dentro de una gran concha de vieira (medio abanico de 6 studs) de nogal y crema con bisagras de latón; coque blanco con pluma de ganso, brazo de latón con lamparita de lectura sobre la cabeza y manos enormes manchadas de tinta con el libreto",
       "susurrona, seca, aguda y cariñosa; contesta con preguntas y lo sabe todo, pero lo dice a medias", "la concha-cabina y el brazo de latón con la lámpara",
       dict(tempo=1.05, energia=0.4, marcha="menuda", saludo="discreto", feliz="contenida", idle="calmo"))
def concha():
    M = nuevo("concha"); pal = dict(concha=CONCHA_A, nogal=NOGAL, musgo=MUSGO, laton=LATON, luz=LAMP)
    # ---- persona: de pie dentro de la cabina (mostrador a y=2.95)
    K = hum(M, ll=1.75, tw=1.75, th=2.25, td=1.0, hw=1.4, hh=1.45, hd=1.15, aw=0.5, al=2.0, lw=0.6, skin=PIEL, shirt="#7A6E62", pants="#3B342F",
            boot="#2A1D14", sleeve="#6A5F55", ceja="#CFC9BE", ojo="#2A2018", ojo_w=0.3, ojo_h=0.12, brazos=False, hand_scale=1.0)
    b, h = "body", "head"
    # blusa con cuello alto y cinta; chal verde musgo sobre los hombros con flecos y broche
    M.b("cuello_blusa", (0.95, 0.5, 0.85), (0, 4.1, -0.02), "#B9AE9C", b, "Fabric")
    M.b("chal_hombros", (2.5, 0.55, 1.35), (0, 3.88, 0.0), MUSGO, b, "Fabric")
    M.b("chal_espalda", (2.3, 1.7, 0.3), (0, 3.2, 0.62), MUSGO_O, b, "Fabric")
    for L, s in (("L", -1), ("R", 1)):
        M.b(f"chal_punta_{L}", (0.62, 1.7, 0.2), (0.42*s, 3.15, -0.62), MUSGO_C if s > 0 else MUSGO, b, "Fabric", r=(0, 0, -16*s))
        M.b(f"chal_hombro_{L}", (0.95, 0.4, 1.3), (1.55*s, 3.78, 0.0), MUSGO_O, b, "Fabric")
        for i in range(5):
            M.b(f"fleco_{L}{i+1}", (0.09, 0.4, 0.08), ((0.15 + 0.17*i)*s + 0.0, 2.2 + 0.02*i, -0.7 + 0.01*i), MUSGO_O if i % 2 else MUSGO_C, b, "Fabric", r=(0, 0, -16*s))
    boton(M, "broche", b, (0.0, 3.5, -0.74), r=0.2, col=LATON, agujeros=0)
    M.b("cinta_cuello", (1.0, 0.14, 0.9), (0, 3.92, -0.02), "#6D3A3A", b, "Fabric")
    # ---- cara de anciana lista: arrugas, cejas blancas, ojos entornados
    cy = K["cy"]; zf = K["zf"]
    for L, s in (("L", -1), ("R", 1)):
        M.b(f"parpado_{L}", (0.42, 0.1, 0.07), (0.38*s, cy + 0.22, zf - 0.03), "#BFA486", h, "Fabric")
        M.b(f"arruga_{L}", (0.06, 0.34, 0.04), (0.64*s, cy - 0.05, zf - 0.01), "#B79476", h, "Fabric", r=(0, 0, -14*s))
        M.b(f"mejilla_{L}", (0.3, 0.2, 0.06), (0.45*s, cy - 0.28, zf - 0.02), "#D4A18C", h, "SmoothPlastic")
    M.b("arruga_frente", (0.9, 0.06, 0.04), (0, cy + 0.5, zf - 0.01), "#B79476", h, "Fabric")
    # pelo blanco recogido a los lados
    M.b("pelo_tapa", (1.56, 0.4, 1.3), (0, K["top"] + 0.08, 0.05), "#EDE8DC", h, "Fabric")
    for L, s in (("L", -1), ("R", 1)): M.b(f"pelo_lado_{L}", (0.22, 0.9, 1.0), (0.78*s, cy + 0.35, 0.18), "#E2DCCD", h, "Fabric")
    M.b("pelo_nuca", (1.4, 0.9, 0.3), (0, cy + 0.2, 0.62), "#DCD5C5", h, "Fabric")
    # ---- coque alto con pluma de ganso (hair)
    hr = "hair"; ty = K["top"]
    M.b("coque_base", (1.0, 0.5, 1.0), (0.0, ty + 0.4, 0.15), "#EDE8DC", hr, "Fabric")
    M.b("coque", (1.25, 0.9, 1.25), (0.0, ty + 0.95, 0.15), "#F3EFE4", hr, "Fabric")
    M.b("coque_alto", (0.8, 0.5, 0.8), (0.0, ty + 1.55, 0.15), "#E2DCCD", hr, "Fabric")
    M.b("horquilla", (1.5, 0.12, 0.12), (0, ty + 1.05, -0.45), LATON, hr, "Metal")
    p0 = np.array((0.35, ty + 1.2, 0.35)); p1 = np.array((1.9, ty + 2.75, 0.7))
    barra(M, "pluma_cañon", p0, p0 + (p1 - p0)*0.35, 0.1, "#E8E0CC", hr, "SmoothPlastic")
    for k in range(7):
        t = 0.3 + 0.7*k/6; c = p0 + (p1 - p0)*t; w = 0.55 - 0.3*abs(k - 3)/3
        M.b(f"pluma_v{k+1}", (0.5 + 0.3*w, 0.3, 0.05), tuple(c + np.array((0.12, -0.12, 0.0))), "#F3EEDF" if k % 2 else "#E4DCC8", hr, "Fabric", r=(0, 0, 40))
        M.b(f"pluma_w{k+1}", (0.5 + 0.3*w, 0.3, 0.05), tuple(c + np.array((-0.12, 0.12, 0.0))), "#EAE3D0" if k % 2 else "#F5F1E6", hr, "Fabric", r=(0, 0, 40))
    barra(M, "pluma_raquis", p0 + (p1 - p0)*0.25, p1, 0.06, "#CFC7B1", hr, "SmoothPlastic")
    M.b("pluma_punta_tinta", (0.12, 0.12, 0.12), tuple(p1 + (p1 - p0)*0.02), TINTA, hr, "SmoothPlastic")
    # ---- brazos doblados al frente: la izquierda sostiene el libreto, la derecha pasa la página (manos enormes con tinta)
    for L, s in (("L", -1), ("R", 1)):
        g = "arm" + L; sx = 1.28*s
        sh = np.array((sx, 3.75, 0.0)); el = np.array((1.38*s, 3.0, -0.35)); mu = np.array(((0.75 if L == "L" else 1.0)*s, 3.4, -1.5))
        M.b(f"hombro_{L}", (0.8, 0.8, 0.8), tuple(sh), "#6A5F55", g, "Fabric")
        barra(M, f"manga_alta_{L}", sh, el, 0.62, "#6A5F55", g, "Fabric")
        barra(M, f"manga_baja_{L}", el, mu - (mu - el)*0.18, 0.56, "#7A6E62", g, "Fabric")
        M.b(f"puño_{L}", (0.62, 0.62, 0.18), tuple(mu - (mu - el)*0.18), "#B9AE9C", g, "Fabric", r=(0, 0, 0))
        M.b(f"mano_{L}", (0.98, 0.72, 0.9), tuple(mu + np.array((0.0, 0.0, -0.18))), PIEL, g, "Fabric")
        for i in range(4): M.b(f"dedo_{L}{i+1}", (0.2, 0.2, 0.62), (mu[0] + (i - 1.5)*0.22, mu[1] + 0.2, mu[2] - 0.82), PIEL, g, "Fabric")
        M.b(f"pulgar_{L}", (0.28, 0.2, 0.55), (mu[0] - 0.55*s*(-1 if False else 1)*(-1), mu[1] - 0.05, mu[2] - 0.3), PIEL, g, "Fabric", r=(0, 40*s, 0))
        ink(M, g, mu[0], mu[1] + 0.38, mu[2] - 0.2, 3, 0.15)
    # libreto: cuaderno gordo y gastado (en la mano izquierda), lomo de cuero, hojas, marcapáginas
    g = "armL"; bx, by, bz = -0.55, 4.0, -1.85
    M.b("libreto_tapa", (1.75, 1.35, 0.42), (bx, by, bz + 0.1), "#5A3A28", g, "Leather", r=(-24, 0, 0))
    M.b("libreto_hojas", (1.55, 1.2, 0.34), (bx + 0.03, by + 0.02, bz - 0.12), "#E6DAB8", g, "Fabric", r=(-24, 0, 0))
    M.b("libreto_hojas2", (1.45, 1.1, 0.1), (bx, by + 0.04, bz - 0.3), "#D8CBA4", g, "Fabric", r=(-24, 0, 0))
    M.b("libreto_lomo", (0.24, 1.38, 0.48), (bx - 0.9, by, bz + 0.1), "#4A2E1E", g, "Leather", r=(-24, 0, 0))
    M.b("libreto_marca", (0.14, 0.7, 0.04), (bx + 0.45, by - 0.9, bz - 0.55), "#9C3A3A", g, "Fabric", r=(-24, 0, 0))
    for i in range(3): M.b(f"libreto_renglon{i+1}", (1.0 - 0.15*i, 0.05, 0.03), (bx - 0.1, by + 0.25 - 0.22*i + 0.04, bz - 0.5 - 0.06*i), "#6A5A4A", g, "Plastic", r=(-24, 0, 0))
    # ---- LA CONCHA (tail, fija: cuelga de Raiz). Cabina de nogal con frente de rayos de vieira.
    t = "tail"; cz = -1.55
    M.b("cab_base", (6.4, 0.35, 3.6), (0, 0.18, -0.1), NOGAL_O, t, "Wood")
    M.b("cab_frente", (6.0, 2.6, 0.45), (0, 1.6, cz), NOGAL, t, "Wood")
    M.b("cab_marco_sup", (6.3, 0.28, 0.6), (0, 2.88, cz), NOGAL_C, t, "Wood")
    M.b("cab_marco_inf", (6.3, 0.3, 0.6), (0, 0.45, cz), NOGAL_C, t, "Wood")
    for L, s in (("L", -1), ("R", 1)):
        M.b(f"cab_lado_{L}", (0.45, 2.7, 3.5), (3.02*s, 1.55, -0.1), NOGAL, t, "Wood"); M.b(f"cab_lado_marco_{L}", (0.55, 0.28, 3.6), (3.02*s, 2.88, -0.1), NOGAL_C, t, "Wood")
        M.b(f"cab_poste_{L}", (0.5, 2.9, 0.5), (3.0*s, 1.5, cz), NOGAL_C, t, "Wood")
    M.b("cab_espalda", (6.0, 2.6, 0.4), (0, 1.6, 1.55), NOGAL_O, t, "Wood")
    M.b("mostrador", (5.6, 0.22, 1.35), (0, 3.0, -1.65), CONCHA_C, t, "Wood"); M.b("mostrador_borde", (5.8, 0.14, 0.18), (0, 2.98, -2.36), LATON, t, "Metal")
    # rayos de vieira en el frente (abanico de cuñas)
    for k, a in enumerate(range(-80, 81, 20)):
        ar = math.radians(a); c0 = np.array((0, 0.55, cz - 0.3)); d = np.array((math.sin(ar), math.cos(ar), 0))
        barra(M, f"rayo_cab{k+1}", c0 + d*0.6, c0 + d*2.1 if abs(a) < 70 else c0 + d*1.9, 0.34 if abs(a) < 70 else 0.28, CONCHA_A if k % 2 == 0 else CONCHA_B, t, "Wood", prof=0.1)
    M.b("placa_laton", (1.7, 0.4, 0.1), (0, 2.45, cz - 0.3), LATON, t, "Metal")
    for s in (-1, 1): M.b(f"remache_p{s}", (0.1, 0.1, 0.06), (0.7*s, 2.45, cz - 0.37), LATON_C, t, "Metal")
    M.b("placa_texto", (1.2, 0.12, 0.04), (0, 2.45, cz - 0.38), "#3A2F20", t, "Plastic")
    # bisagras de latón (lados) y orejas de la vieira
    for L, s in (("L", -1), ("R", 1)):
        for j, z in enumerate((-0.9, 0.9)):
            M.b(f"bisagra_{L}{j}", (0.2, 0.9, 0.5), (3.28*s, 2.2, z), LATON, t, "Metal"); M.b(f"bisagra_pasador_{L}{j}", (0.28, 0.2, 0.2), (3.3*s, 2.2, z), LATON_C, t, "Metal")
        M.b(f"oreja_concha_{L}", (1.1, 0.5, 0.35), (2.5*s, 3.4, 1.3), CONCHA_B, t, "Wood", r=(0, 0, 28*s))
    # ---- ABANICO de la concha (tail2: tapa trasera que sube y baja con rx)
    c0 = np.array((0.0, 3.0, 1.35)); t2 = "tail2"
    M.b("abanico_charnela", (1.6, 0.6, 0.6), tuple(c0 + np.array((0, 0.2, 0))), NOGAL_C, t2, "Wood")
    n = 11
    for k in range(n):
        a = math.radians(-84 + 168*k/(n - 1)); d = np.array((math.sin(a), math.cos(a), 0.0))
        col = (CONCHA_A, CONCHA_B)[k % 2]; col2 = (CONCHA_C, CONCHA_A)[k % 2]
        def pt(r): p = c0 + d*r; return p + np.array((0, 0, 0.0 + 0.09*(p[1] - 3.0)))
        barra(M, f"abanico_a{k+1}", pt(0.9), pt(2.2), 0.62, col, t2, "Wood", prof=0.28)
        barra(M, f"abanico_b{k+1}", pt(2.1), pt(3.0), 0.82, col2, t2, "Wood", prof=0.3)
        barra(M, f"abanico_c{k+1}", pt(2.95), pt(3.55), 0.74, col, t2, "Wood", prof=0.26)
        barra(M, f"abanico_surco{k+1}", pt(1.2), pt(3.4), 0.07, "#5A452D", t2, "Wood", prof=0.4)
    M.b("abanico_borde_der", (0.3, 3.0, 0.38), (3.12, 4.7, 1.55), NOGAL_C, t2, "Wood", r=(0, 0, 0)) if False else None
    # ---- brazo de latón con lamparita de lectura (crit1: pivota en la base, detrás-izquierda)
    c1 = "crit1"; bx0 = np.array((-2.35, 3.1, 0.35))
    M.b("brazo_base", (0.8, 0.4, 0.8), tuple(bx0), LATON_O, c1, "Metal"); M.b("brazo_base2", (0.55, 0.3, 0.55), tuple(bx0 + np.array((0, 0.3, 0))), LATON, c1, "Metal")
    pa = bx0 + np.array((0, 0.2, 0)); pb = np.array((-2.35, 6.7, 0.25)); pc = np.array((-0.55, 7.35, -0.4)); pd = np.array((0.0, 6.95, -0.65))
    barra(M, "brazo_1", pa, pb, 0.24, LATON, c1, "Metal"); M.b("brazo_codo", (0.4, 0.4, 0.4), tuple(pb), LATON_C, c1, "Metal", r=(0, 0, 45))
    barra(M, "brazo_2", pb, pc, 0.2, LATON, c1, "Metal"); M.b("brazo_codo2", (0.34, 0.34, 0.34), tuple(pc), LATON_C, c1, "Metal", r=(0, 0, 45))
    barra(M, "brazo_3", pc, pd, 0.16, LATON, c1, "Metal")
    for k in range(3): M.b(f"brazo_muelle{k+1}", (0.3, 0.08, 0.3), (pa[0], 4.2 + k*0.9, pa[2]), LATON_O, c1, "Metal")
    M.b("lampara_casquete", (1.05, 0.22, 1.05), (pd[0], pd[1] + 0.05, pd[2]), LATON_O, c1, "Metal"); M.b("lampara_pantalla1", (1.25, 0.28, 1.25), (pd[0], pd[1] - 0.2, pd[2]), LATON, c1, "Metal")
    M.b("lampara_pantalla2", (1.5, 0.28, 1.5), (pd[0], pd[1] - 0.45, pd[2]), LATON_C, c1, "Metal"); M.b("lampara_foco", (0.7, 0.3, 0.7), (pd[0], pd[1] - 0.65, pd[2]), LAMP, c1, "Neon")
    M.b("lampara_cuenco", (1.1, 0.12, 1.1), (pd[0], pd[1] - 0.58, pd[2]), "#FFF3D6", c1, "Neon", transparency=0.5)
    pivotes(M, pivs(K, armL=(-1.28, 3.95, 0), armR=(1.28, 3.95, 0), tail=(0, 0, 0), tail2=(0, 3.0, 1.35), crit1=(-2.35, 3.2, 0.35), hair=(0, K["top"], 0.1)),
            par={"tail": "Raiz", "tail2": "Raiz", "crit1": "Raiz", "hair": "head"})
    return M, pal
