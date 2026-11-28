# MARUJA CANTERA · la que escucha las piedras. Casco con lámpara grande, martillo de afinar al hombro, soga en bandolera, delantal de cuero.
import math
from sl import *
from hum import hum, pivs

CASCO, CASCO_O, CASCO_C = "#A67C3E", "#7E5C2C", "#BE9455"
CUERO, CUERO_O, CUERO_C = "#6B4A2E", "#4E3420", "#84603C"
CAMISA, CAMISA_O, CAMISA_C = "#5E6A70", "#48535A", "#74828A"
SOGA, SOGA_O = "#B79E70", "#8F7A52"
HIERRO, HIERRO_O, HIERRO_C = "#5B5754", "#3E3B39", "#7A7571"
PIEL = "#7A5238"; POLVO = "#9C9890"

@golem(10, "cantera", "Maruja Cantera", "Entrada al Foso", "canteras",
       "cantera de 5.2 studs, ancha de hombros, con casco ocre y una gran lámpara frontal, un martillo de afinar enorme al hombro, una soga enrollada en bandolera, delantal de cuero y botas altas cubiertas de polvo de piedra",
       "práctica, seca y maternal sin decirlo; odia las palabras de más y habla golpeando las rocas", "casco-lámpara y martillo de afinar gigante",
       dict(tempo=1.1, energia=0.7, marcha="firme", saludo="seco", feliz="contenida", idle="atenta"))
def cantera():
    M = nuevo("cantera"); pal = dict(casco=CASCO, lampara=LAMP if False else "#FFE2A8", delantal=CUERO, camisa=CAMISA)
    K = hum(M, ll=1.55, tw=2.6, th=1.95, td=1.35, hw=1.5, hh=1.35, hd=1.25, aw=0.86, al=2.0, lw=0.85, skin=PIEL, shirt=CAMISA, pants="#3C3631",
            boot="#3A2616", sleeve=CAMISA, ceja="#17110D", ojo="#17110D", ojo_w=0.32, ojo_h=0.11, brazos=False, hand_scale=1.2, sep=0.26)
    b, h, t, hr = "body", "head", "tail", "hair"
    cy = K["cy"]; zf = K["zf"]; ty = K["top"]
    # ---- cara severa: cejas bajas y gruesas, boca recta, polvo en la mejilla
    for L, s in (("L", -1), ("R", 1)):
        M.b(f"ceja_gruesa_{L}", (0.5, 0.16, 0.14), (0.4*s, cy + 0.3, zf - 0.07), "#17110D", h, "Plastic", r=(0, 0, -10*s))
        M.b(f"polvo_cara_{L}", (0.34, 0.2, 0.04), (0.52*s, cy - 0.2, zf - 0.01), POLVO, h, "Fabric")
    M.b("cicatriz", (0.06, 0.4, 0.04), (-0.32, cy - 0.05, zf - 0.015), "#5E3A28", h, "Plastic", r=(0, 0, 20))
    M.b("pañuelo", (1.1, 0.6, 1.1), (0, K["ny"] + 0.05, 0.0), "#9C5A3C", b, "Fabric")      # pañuelo al cuello
    # ---- casco ocre con visera y cresta, lámpara grande al frente (crit1 pivota en la visera)
    M.b("casco_base", (1.9, 0.38, 1.7), (0, ty + 0.04, 0.0), CASCO_O, h, "Metal")
    M.b("casco_a", (1.7, 0.45, 1.55), (0, ty + 0.4, 0.0), CASCO, h, "Metal"); M.b("casco_b", (1.35, 0.4, 1.25), (0, ty + 0.78, 0.0), CASCO_C, h, "Metal")
    M.b("casco_cresta", (0.34, 0.2, 1.6), (0, ty + 1.0, 0.0), CASCO_O, h, "Metal"); M.b("casco_visera", (1.7, 0.16, 0.7), (0, ty + 0.12, -1.1), CASCO_O, h, "Metal", r=(-8, 0, 0))
    for L, s in (("L", -1), ("R", 1)):
        M.b(f"casco_orejera_{L}", (0.2, 0.7, 1.1), (0.92*s, ty - 0.35, 0.05), CASCO_O, h, "Metal"); M.b(f"casco_remache_{L}", (0.12, 0.12, 0.12), (1.0*s, ty - 0.1, -0.4), HIERRO_C, h, "Metal")
    M.b("casco_banda", (1.95, 0.14, 1.75), (0, ty + 0.22, 0.0), HIERRO, h, "Metal")
    for k in range(4): M.b(f"casco_golpe{k+1}", (0.16, 0.1, 0.04), (-0.5 + 0.35*k, ty + 0.55 + 0.05*(k % 2), -0.79), CASCO_O, h, "Metal")
    M.b("lampara_soporte", (0.6, 0.35, 0.5), (0, ty + 0.72, -0.8), HIERRO_O, h, "Metal")
    c1 = "crit1"; lz = -1.05; ly = ty + 0.72
    M.b("lampara_carcasa", (1.15, 1.0, 0.95), (0, ly, lz - 0.35), HIERRO, c1, "Metal"); M.b("lampara_aro", (1.35, 1.2, 0.2), (0, ly, lz - 0.88), LATON, c1, "Metal")
    M.b("lampara_cristal", (1.0, 0.85, 0.1), (0, ly, lz - 0.99), "#FFE2A8", c1, "Neon"); M.b("lampara_cristal2", (0.7, 0.55, 0.12), (0, ly, lz - 1.02), "#FFF3D6", c1, "Neon")
    M.b("lampara_reja_h", (1.1, 0.07, 0.07), (0, ly, lz - 1.06), HIERRO_O, c1, "Metal"); M.b("lampara_reja_v", (0.07, 0.9, 0.07), (0, ly, lz - 1.06), HIERRO_O, c1, "Metal")
    M.b("lampara_tapa", (1.0, 0.18, 0.75), (0, ly + 0.58, lz - 0.3), HIERRO_O, c1, "Metal"); M.b("lampara_asa", (0.18, 0.3, 0.5), (0, ly + 0.8, lz - 0.3), LATON, c1, "Metal")
    M.b("lampara_pila", (0.5, 0.45, 0.5), (0, ly - 0.7, lz - 0.28), LATON, c1, "Metal")
    # ---- trenza gruesa de pelo (hair) que sale por detrás del casco
    for k in range(6): M.b(f"trenza{k+1}", (0.55 - 0.03*k, 0.5, 0.55 - 0.03*k), (0.0, cy + 0.2 - 0.48*k, 0.78 + 0.02*k), "#17110D" if k % 2 == 0 else "#2B2019", hr, "Fabric")
    M.b("trenza_cinta", (0.62, 0.18, 0.62), (0, cy - 2.6, 0.84), "#9C5A3C", hr, "Fabric")
    # ---- torso: camisa gris azulada remangada, delantal de cuero con bolsillos y herramientas, tirantes, rodilleras
    M.b("hombros", (2.8, 0.55, 1.45), (0, K["sh"] + 0.45, 0.0), CAMISA_C, b, "Fabric")
    M.b("delantal_pecho", (1.9, 1.5, 0.16), (0, 2.75, -0.7), CUERO, b, "Leather"); M.b("delantal_babero", (1.2, 0.5, 0.17), (0, 3.7, -0.7), CUERO_C, b, "Leather")
    for L, s in (("L", -1), ("R", 1)):
        M.b(f"tirante_{L}", (0.3, 1.5, 0.2), (0.62*s, 4.15, -0.55), CUERO_O, b, "Leather", r=(0, 0, -0)); M.b(f"tirante_remache_{L}", (0.16, 0.16, 0.08), (0.62*s, 3.65, -0.8), LATON, b, "Metal")
    M.b("cinturon", (2.7, 0.36, 1.45), (0, 1.8, 0.0), CUERO_O, b, "Leather"); boton(M, "cinturon_hebilla", b, (0, 1.8, -0.74), r=0.3, col=HIERRO_C, agujeros=0)
    for L, s in (("L", -1), ("R", 1)):
        M.b(f"bolsillo_{L}", (0.8, 0.7, 0.14), (0.55*s, 2.3, -0.8), CUERO_C, b, "Leather"); M.b(f"bolsillo_borde_{L}", (0.86, 0.1, 0.16), (0.55*s, 2.62, -0.81), CUERO_O, b, "Leather")
    for k, (x, ang) in enumerate(((0.38, 12), (0.6, 0), (0.78, -10))):          # herramientas que asoman del bolsillo derecho
        M.b(f"cincel{k+1}", (0.12, 0.8, 0.12), (x, 2.8, -0.82), HIERRO_C if k != 1 else CUERO_C, b, "Metal" if k != 1 else "Leather", r=(0, 0, ang))
    for k in range(3): M.b(f"polvo_camisa{k+1}", (0.5 - 0.1*k, 0.2, 0.04), (-0.8 + 0.55*k, 3.0 + 0.5*(k % 2), -0.72), POLVO, b, "Fabric", r=(0, 0, 12*k))
    # estetoscopio-trompetilla de latón para escuchar piedras: cuelga del cuello
    M.b("trompetilla_cordon", (0.12, 0.8, 0.1), (-0.35, 3.45, -0.72), CUERO_O, b, "Leather", r=(0, 0, -14)); M.b("trompetilla_tubo", (0.26, 0.5, 0.26), (-0.55, 2.95, -0.8), LATON, b, "Metal", r=(0, 0, 14))
    M.b("trompetilla_boca", (0.7, 0.2, 0.7), (-0.6, 2.6, -0.82), LATON_C, b, "Metal"); M.b("trompetilla_boca2", (0.5, 0.3, 0.5), (-0.6, 2.72, -0.82), LATON, b, "Metal")
    # soga enrollada en bandolera (de hombro izquierdo a cadera derecha)
    p0 = np.array((-1.0, 4.3, -0.15)); p1 = np.array((1.05, 1.9, -0.15))
    thet = math.degrees(math.atan2(p1[1] - p0[1], p1[0] - p0[0])) - 90
    for k in range(8):
        c = p0 + (p1 - p0)*(k + 0.5)/8
        M.b(f"soga_v{k+1}", (1.0, 0.62, 0.5), (c[0], c[1], -0.86 + 0.02*(k % 2)), SOGA if k % 2 == 0 else "#A38C5F", b, "Fabric", r=(0, 0, thet))
        M.b(f"soga_hebra{k+1}", (0.9, 0.14, 0.12), (c[0], c[1], -1.12), SOGA_O, b, "Fabric", r=(0, 0, thet + (12 if k % 2 else -12)))
    M.b("soga_nudo", (0.5, 0.5, 0.5), (1.05, 1.9, -0.95), SOGA_O, b, "Fabric", r=(0, 0, 45))
    # ---- vuelo inferior del delantal + cabo suelto de la soga (tail)
    M.b("delantal_falda", (1.9, 1.05, 0.16), (0, 1.15, -0.72), CUERO, t, "Leather"); M.b("delantal_falda_borde", (2.0, 0.14, 0.2), (0, 0.6, -0.72), CUERO_O, t, "Leather")
    for L, s in (("L", -1), ("R", 1)): M.b(f"delantal_cuña_{L}", (0.3, 1.0, 0.7), (0.98*s, 1.15, -0.4), CUERO_O, t, "Leather")
    for k in range(4): M.b(f"cabo{k+1}", (0.3, 0.5, 0.3), (1.05 + 0.04*k, 1.65 - 0.45*k, -0.62 - 0.03*k), SOGA if k % 2 else SOGA_O, t, "Fabric", r=(0, 0, 14*k))
    M.b("mosqueton", (0.3, 0.5, 0.14), (1.2, -0.25 + 0.0, -0.78), HIERRO_C, t, "Metal") if False else None
    M.b("mosqueton2", (0.28, 0.5, 0.14), (1.14, -0.0, -0.78), HIERRO_C, t, "Metal") if False else None
    # ---- botas altas con polvo y rodilleras
    for L, s in (("L", -1), ("R", 1)):
        g = "leg" + L; lx = 0.85*0.62
        M.b(f"bota_caña_{L}", (1.05, 0.9, 1.1), (lx*s, 0.95, -0.1), "#4A301D", g, "Leather"); M.b(f"bota_polvo_{L}", (1.08, 0.3, 1.12), (lx*s, 0.45, -0.1), POLVO, g, "Fabric")
        M.b(f"rodillera_{L}", (0.75, 0.6, 0.2), (lx*s, 1.4, -0.52), CUERO_O, g, "Leather"); M.b(f"bota_correa_{L}", (1.1, 0.14, 1.14), (lx*s, 1.15, -0.1), LATON_O, g, "Leather")
    # ---- brazo izquierdo: guante de cuero con el puño apoyado en el cinturón; brazo derecho: martillo enorme al hombro
    sx = K["xs"]; sh = K["sh"] + 0.2
    g = "armL"; xs = -sx
    P_sh = np.array((xs, sh, 0)); P_el = np.array((xs - 0.5, sh - 1.0, 0.0)); P_mu = np.array((xs + 0.15, sh - 1.9, -0.45))
    M.b("L_hombro", (1.15, 0.9, 1.1), tuple(P_sh), CAMISA, g, "Fabric"); barra(M, "L_manga_alta", P_sh, P_el, 0.92, CAMISA, g, "Fabric"); barra(M, "L_antebrazo", P_el, P_mu - (P_mu - P_el)*0.12, 0.8, PIEL, g, "Fabric")
    M.b("L_remanga", (1.0, 0.26, 1.0), tuple(P_el + (P_mu - P_el)*0.12), "#B8AE98", g, "Fabric", r=(0, 0, -18)); M.b("L_guante", (0.98, 0.78, 0.98), tuple(P_mu), CUERO_C, g, "Leather"); M.b("L_guante_puño", (1.06, 0.2, 1.06), tuple(P_mu + np.array((-0.06, 0.4, 0.05))), CUERO_O, g, "Leather")
    g = "armR"
    P_sh = np.array((sx, sh, 0)); P_el = np.array((sx + 0.8, sh - 1.0, -0.4)); P_mu = np.array((sx + 0.15, sh - 0.8, -0.95))
    M.b("R_hombro", (1.15, 0.9, 1.1), tuple(P_sh), CAMISA, g, "Fabric"); barra(M, "R_manga_alta", P_sh, P_el, 0.92, CAMISA, g, "Fabric"); barra(M, "R_antebrazo", P_el, P_mu, 0.82, PIEL, g, "Fabric")
    M.b("R_remanga", (1.0, 0.26, 1.0), tuple(P_el + (P_mu - P_el)*0.15), "#B8AE98", g, "Fabric", r=(0, 0, 40)); M.b("R_guante", (1.0, 0.85, 1.0), tuple(P_mu), CUERO_C, g, "Leather")
    hnd = P_mu + np.array((0.05, 0.1, 0.0)); hd = np.array((0.5, 0.78, 0.42)); hd /= np.linalg.norm(hd)
    h0 = hnd - hd*1.0; h1 = hnd + hd*2.7
    xax = np.cross(np.array((0, 0, 1.0)), hd); xax /= np.linalg.norm(xax); zax = np.cross(xax, hd); Rf = np.column_stack((xax, hd, zax)); rf = euler(Rf)
    barra(M, "martillo_mango", h0, h1, 0.36, CUERO_C, g, "Wood")
    for k in range(5): barra(M, f"martillo_vendas{k+1}", hnd + hd*(-0.45 + 0.28*k), hnd + hd*(-0.35 + 0.28*k), 0.44, "#C9B58A" if k % 2 == 0 else "#A89368", g, "Fabric")
    M.b("martillo_pomo", (0.5, 0.35, 0.5), tuple(h0), HIERRO_O, g, "Metal", r=rf)
    hc = h1 + hd*0.2
    M.b("martillo_cabeza", (2.6, 1.15, 1.1), tuple(hc), HIERRO, g, "Metal", r=rf)
    for s_ in (-1, 1): M.b(f"martillo_boca_{s_}", (0.5, 1.3, 1.25), tuple(hc + xax*1.55*s_), HIERRO_C if s_ > 0 else HIERRO_O, g, "Metal", r=rf)
    M.b("martillo_banda", (0.34, 1.3, 1.2), tuple(hc), LATON, g, "Metal", r=rf); M.b("martillo_cuña", (0.2, 0.3, 0.3), tuple(hc + hd*0.7), LATON_O, g, "Metal", r=rf)
    pivotes(M, pivs(K, armL=(xs, sh, 0), armR=(sx, sh, 0), tail=(0, 1.9, 0), crit1=(0, ly, lz), hair=(0, K["top"] - 0.3, 0.5)),
            par={"tail": "body", "crit1": "head", "hair": "head"})
    return M, pal
