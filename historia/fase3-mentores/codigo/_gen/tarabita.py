# DOÑA TARABITA · la tarabitera. Ancha y fuerte; sombrero de ala ancha con polea de madera y cable; cabina de teleférico a la espalda; manivela enorme.
import math
from sl import *
from hum import hum, pivs

OCRE, OCRE_O, OCRE_C = "#9A7A4E", "#7A603C", "#B08E5E"
TERRA, TERRA_O = "#9C5A3C", "#7A4430"
MAD, MAD_O, MAD_C = "#6B4A2E", "#4E3420", "#84603C"
ACERO, ACERO_O, ACERO_C = "#6F6A66", "#524E4B", "#8E8983"
CINTA = "#58654A"; PIEL = "#A4714C"

@golem(8, "tarabita", "Doña Tarabita", "Cañón / Selva", "tarabitera",
       "mujer ancha y fuerte (6 studs) con sombrero de ala ancha que lleva una polea de madera con su cable arriba, una cabinita de teleférico de madera con ventana a la espalda como mochila, poncho corto ocre con rayas terracota y un brazo con una manivela enorme",
       "brusca por fuera y tierna por dentro; canta bajito mientras trabaja y llama a todos «mijo» y «mija»", "polea-sombrero y cabina a la espalda",
       dict(tempo=0.95, energia=0.8, marcha="firme", saludo="efusivo", feliz="expansiva", idle="canturreo"))
def tarabita():
    M = nuevo("tarabita"); pal = dict(poncho=OCRE, raya=TERRA, madera=MAD, cable=ACERO, cinta=CINTA)
    K = hum(M, ll=1.75, tw=2.3, th=2.0, td=1.3, hw=1.55, hh=1.45, hd=1.25, aw=0.72, al=2.1, lw=0.8, skin=PIEL, shirt="#7A5A3E", pants="#4E3C2A",
            boot="#3A2616", sleeve="#7A5A3E", ceja="#1E1612", ojo="#1E1612", ojo_w=0.32, ojo_h=0.14, brazos=False, hand_scale=1.2, sep=0.27)
    b, h, t, t2 = "body", "head", "tail", "tail2"
    cy = K["cy"]; zf = K["zf"]; ty = K["top"]
    # ---- rostro: mejillas encendidas, sonrisa torcida, cejas gruesas
    for L, s in (("L", -1), ("R", 1)):
        M.b(f"mejilla_{L}", (0.38, 0.24, 0.06), (0.52*s, cy - 0.25, zf - 0.02), "#C4724E", h, "SmoothPlastic")
        M.b(f"pata_{L}", (0.3, 0.5, 0.2), (0.8*s, cy - 0.15, zf + 0.15), "#2A1E18", h, "Fabric")
    M.b("boca", (0.5, 0.08, 0.05), (0.05, cy - 0.42, zf - 0.02), "#5A2A22", h) if False else None
    M.b("sonrisa_der", (0.2, 0.08, 0.05), (0.32, cy - 0.37, zf - 0.025), "#5A2A22", h, "Plastic", r=(0, 0, 25))
    # ---- pelo: dos trenzas gruesas que salen de bajo el sombrero (hair)
    hr = "hair"
    for L, s in (("L", -1), ("R", 1)):
        for k in range(6):
            M.b(f"trenza_{L}{k+1}", (0.5 - 0.02*k, 0.45, 0.5 - 0.02*k), (0.95*s + 0.02*k*s, cy + 0.3 - 0.42*k, 0.15 - 0.06*k + 0.0), "#1E1612" if k % 2 == 0 else "#2C211A", hr, "Fabric", r=(0, 0, 6*s*(k % 2)))
        M.b(f"trenza_lazo_{L}", (0.56, 0.2, 0.56), (0.95*s + 0.12*s, cy - 2.4, 0.03), TERRA, hr, "Fabric")
    M.b("pelo_nuca", (1.45, 1.0, 0.3), (0, cy + 0.1, 0.72), "#1E1612", hr, "Fabric")
    # ---- sombrero de ala ancha (head): disco de fieltro, copa, cinta verde con hebilla, barboquejo
    disco(M, "ala", h, (0, ty + 0.12, -0.0), d=4.3, grosor=0.2, col="#B49A6C", col2="#8E7650", eje="y", mat="Fabric")
    M.b("ala_borde_f", (2.4, 0.16, 0.22), (0, ty + 0.1, -2.05), "#7C6644", h, "Fabric"); M.b("ala_borde_b", (2.4, 0.16, 0.22), (0, ty + 0.1, 2.05), "#7C6644", h, "Fabric")
    for L, s in (("L", -1), ("R", 1)): M.b(f"ala_borde_{L}", (0.22, 0.16, 2.4), (2.05*s, ty + 0.1, 0), "#7C6644", h, "Fabric")
    M.b("copa_a", (1.9, 0.5, 1.7), (0, ty + 0.46, 0.0), "#A88F62", h, "Fabric"); M.b("copa_b", (1.6, 0.5, 1.45), (0, ty + 0.94, 0.0), "#B49A6C", h, "Fabric")
    M.b("copa_c", (1.25, 0.3, 1.15), (0, ty + 1.3, 0.0), "#A88F62", h, "Fabric")
    M.b("cinta_sombrero", (2.0, 0.34, 1.78), (0, ty + 0.5, 0.0), CINTA, h, "Fabric"); boton(M, "hebilla_sombrero", h, (0.5, ty + 0.5, -0.9), r=0.2, col=LATON, agujeros=0)
    for L, s in (("L", -1), ("R", 1)):
        M.b(f"barboquejo_{L}", (0.08, 1.1, 0.08), (0.78*s, cy - 0.1, zf - 0.02), "#4E3420", h, "Leather", r=(0, 0, 0))
        M.b(f"ala_baja_{L}", (0.6, 0.16, 1.6), (2.15*s, ty - 0.05, 0.1), "#9A8258", h, "Fabric", r=(0, 0, -14*s))
    # ---- polea de madera con cable (crit1: la rueda gira en rz); soporte y cable fijos en head
    py_ = ty + 2.15
    M.b("polea_soporte", (0.3, 0.8, 0.3), (0, ty + 1.7, 0.0), ACERO_O, h, "Metal")
    for L, s in (("L", -1), ("R", 1)): M.b(f"polea_horquilla_{L}", (0.16, 0.9, 0.5), (0.5*s, ty + 2.1, 0.0), ACERO, h, "Metal")
    M.b("polea_eje", (1.3, 0.2, 0.2), (0, py_, 0.0), ACERO_C, h, "Metal")
    c1 = "crit1"
    M.b("polea_rueda_a", (1.9, 1.9*0.42, 0.45), (0, py_, 0.0), MAD, c1, "Wood"); M.b("polea_rueda_b", (1.9*0.42, 1.9, 0.43), (0, py_, 0.0), MAD, c1, "Wood")
    M.b("polea_rueda_c", (1.5, 1.5, 0.41), (0, py_, 0.0), MAD_C, c1, "Wood", r=(0, 0, 45)); M.b("polea_garganta", (1.1, 1.1, 0.6), (0, py_, 0.0), MAD_O, c1, "Wood", r=(0, 0, 45))
    for k in range(4): M.b(f"polea_radio{k+1}", (0.16, 1.7, 0.48), (0, py_, 0.0), ACERO_O, c1, "Metal", r=(0, 0, 45*k))
    M.b("polea_buje", (0.4, 0.4, 0.62), (0, py_, 0.0), ACERO_C, c1, "Metal", r=(0, 0, 45))
    # cable de acero horizontal (la tarabita): la rueda rueda sobre él; terminales con nudo y gancho colgando
    for L, s in (("L", -1), ("R", 1)):
        barra(M, f"cable_{L}", np.array((0.0, py_ + 1.0, 0)), np.array((3.3*s, py_ + 0.78, 0)), 0.14, ACERO, h, "Metal")
        M.b(f"cable_nudo_{L}", (0.34, 0.34, 0.34), (3.4*s, py_ + 0.76, 0), ACERO_O, h, "Metal", r=(0, 0, 45)); M.b(f"cable_gancho_{L}", (0.2, 0.55, 0.2), (3.4*s, py_ + 0.4, 0), ACERO_C, h, "Metal")
        for k in range(4): M.b(f"cable_trenza_{L}{k+1}", (0.18, 0.18, 0.18), (0.7*s + 0.65*s*k, py_ + 0.98 - 0.07*k, 0.0), ACERO_O if k % 2 else ACERO_C, h, "Metal", r=(0, 0, 25*s))
    M.b("cable_guia", (0.6, 0.2, 0.7), (0, py_ + 0.95, 0.0), ACERO_O, h, "Metal")
    # ---- poncho corto ocre con rayas terracota (body arriba, tail2 vuelo inferior)
    M.b("poncho_hombros", (3.35, 0.55, 2.1), (0, 3.45, 0.0), OCRE, b, "Fabric")
    M.b("poncho_pecho", (2.9, 0.9, 1.9), (0, 2.85, 0.0), OCRE_C, b, "Fabric")
    M.b("poncho_cuello", (1.1, 0.4, 0.8), (0, 3.78, 0.0), OCRE_O, b, "Fabric")
    for k, y in enumerate((3.38, 2.85, 2.35)):
        M.b(f"raya_alta{k+1}", (3.4 - 0.4*k, 0.14, 2.14 - 0.1*k), (0, y, 0.0), TERRA if k != 1 else "#E0CBA2", b, "Fabric")
    for L, s in (("L", -1), ("R", 1)):
        M.b(f"poncho_manga_{L}", (1.3, 0.55, 1.5), (1.72*s, 3.12, 0.0), OCRE, b, "Fabric", r=(0, 0, -22*s)); M.b(f"poncho_raya_manga_{L}", (1.34, 0.12, 1.54), (1.74*s, 3.1, 0.0), TERRA, b, "Fabric", r=(0, 0, -22*s))
    n = 8
    for k, (y, r0, r1) in enumerate(((2.05, 1.5, 1.65), (1.55, 1.65, 1.8))):
        rm = (r0 + r1)/2; tilt = math.degrees(math.atan2(r1 - r0, 0.55)); w = 2*rm*math.tan(math.pi/n)*1.18
        aro(M, f"poncho_vuelo{k+1}_", t2, y, rm, rm*0.86, n, (w, 0.62, 0.2), None, "Fabric", tilt=-tilt, cols=[OCRE, OCRE_C] if k == 0 else [TERRA, OCRE_O], jit=0.015, semilla=k)
    for i in range(14):
        a = math.radians(360*i/14); M.b(f"poncho_fleco{i+1}", (0.12, 0.34, 0.09), (1.82*math.sin(a), 1.2, -1.55*math.cos(a)), TERRA_O if i % 2 else OCRE_O, t2, "Fabric", r=(0, -360*i/14, 0))
    # ---- correaje de la cabina: dos tirantes de cuero cruzando el pecho, cinturón con hebilla, cantimplora
    for L, s in (("L", -1), ("R", 1)):
        M.b(f"tirante_{L}", (0.34, 2.3, 0.14), (0.7*s, 2.95, -0.72), "#4E3420", b, "Leather", r=(0, 0, -8*s)); M.b(f"tirante_hebilla_{L}", (0.4, 0.3, 0.1), (0.75*s, 2.0, -0.78), LATON, b, "Metal")
    M.b("cinturon", (2.4, 0.34, 1.4), (0, 1.85, 0.0), "#3A2616", b, "Leather"); boton(M, "hebilla_cinturon", b, (0, 1.85, -0.72), r=0.28, col=LATON, agujeros=0)
    M.b("cantimplora", (0.7, 0.9, 0.5), (1.3, 1.5, -0.45), "#8A6B3E", b, "Leather"); M.b("cantimplora_tapon", (0.28, 0.24, 0.28), (1.3, 2.05, -0.45), MAD_O, b, "Wood")
    # ---- CABINA de teleférico a la espalda (tail)
    cz = 2.05; cy0 = 3.0
    M.b("cab_cuerpo", (2.5, 2.5, 2.0), (0, cy0, cz), MAD, t, "Wood"); M.b("cab_zocalo", (2.65, 0.3, 2.15), (0, cy0 - 1.3, cz), MAD_O, t, "Wood")
    for k, yy in enumerate((cy0 + 0.45, cy0 - 0.8)): M.b(f"cab_franja{k}", (2.56, 0.3, 2.06), (0, yy, cz), TERRA, t, "Wood")
    M.b("cab_techo_a", (2.9, 0.16, 1.45), (0, cy0 + 1.62, cz - 0.55), TERRA_O, t, "Wood", r=(0, 0, 0)) if False else None
    for L, s in (("L", -1), ("R", 1)): M.b(f"cab_techo_{L}", (1.7, 0.22, 2.3), (0.68*s, cy0 + 1.5, cz), TERRA_O, t, "Wood", r=(0, 0, -24*s))
    M.b("cab_cumbrera", (0.3, 0.3, 2.35), (0, cy0 + 1.88, cz), ACERO_O, t, "Metal")
    M.b("cab_barra", (0.18, 0.8, 0.18), (0, cy0 + 2.25, cz), ACERO, t, "Metal"); M.b("cab_gancho", (0.6, 0.2, 0.2), (0, cy0 + 2.7, cz), ACERO_C, t, "Metal")
    # ventana al frente de la cabina (hacia ella: la espalda es lo que se ve por detrás)
    M.b("cab_ventana_marco", (1.3, 1.1, 0.12), (0, cy0 + 0.2, cz + 1.04), MAD_O, t, "Wood"); M.b("cab_ventana_vidrio", (1.0, 0.8, 0.08), (0, cy0 + 0.2, cz + 1.08), "#B9CFD6", t, "Glass", transparency=0.45)
    M.b("cab_ventana_cruz1", (0.08, 0.84, 0.1), (0, cy0 + 0.2, cz + 1.1), MAD_O, t, "Wood"); M.b("cab_ventana_cruz2", (1.04, 0.08, 0.1), (0, cy0 + 0.2, cz + 1.1), MAD_O, t, "Wood")
    for L, s in (("L", -1), ("R", 1)):
        M.b(f"cab_lado_ventana_marco_{L}", (0.12, 0.9, 0.9), (1.28*s, cy0 + 0.2, cz), MAD_O, t, "Wood"); M.b(f"cab_lado_vidrio_{L}", (0.08, 0.64, 0.64), (1.32*s, cy0 + 0.2, cz), "#B9CFD6", t, "Glass", transparency=0.45)
    M.b("cab_placa", (0.9, 0.34, 0.08), (0, cy0 - 0.4, cz + 1.04), LATON, t, "Metal")
    for k in range(5): M.b(f"cab_tabla{k+1}", (0.05, 2.3, 0.04), (-1.0 + 0.5*k, cy0 - 0.05, cz + 1.02), MAD_O, t, "Wood")
    # ---- brazo derecho con la manivela enorme (armR doblado al frente) y brazo izquierdo suelto
    sx = K["xs"]; sh = K["sh"] + 0.2; g = "armR"
    P_sh = np.array((sx, sh, 0)); P_el = np.array((sx + 0.35, sh - 1.1, -0.55)); P_mu = np.array((sx + 0.15, sh - 1.1, -1.9))
    M.b("R_hombro", (1.1, 0.9, 1.0), tuple(P_sh), "#7A5A3E", g, "Fabric"); barra(M, "R_brazo_alto", P_sh, P_el, 0.85, "#7A5A3E", g, "Fabric"); barra(M, "R_brazo_bajo", P_el, P_mu, 0.78, "#7A5A3E", g, "Fabric")
    M.b("R_puño", (0.9, 0.9, 0.3), tuple(P_mu + np.array((0, 0, 0.3))), "#C9B58A", g, "Fabric")
    M.b("R_mano", (1.0, 0.85, 0.9), tuple(P_mu + np.array((0.05, 0, -0.3))), PIEL, g, "Fabric")
    for i in range(4): M.b(f"R_dedo{i+1}", (0.2, 0.26, 0.5), (P_mu[0] + (i - 1.5)*0.22 + 0.05, P_mu[1] - 0.1, P_mu[2] - 0.88), PIEL, g, "Fabric")
    hub = P_mu + np.array((0.2, 0.0, -0.6))
    M.b("manivela_tambor", (1.4, 1.0, 1.0), tuple(hub + np.array((0.2, 0, 0.1))), MAD, g, "Wood"); M.b("manivela_tapa_a", (0.16, 1.2, 1.2), tuple(hub + np.array((-0.55, 0, 0.1))), ACERO_O, g, "Metal"); M.b("manivela_tapa_b", (0.16, 1.2, 1.2), tuple(hub + np.array((0.95, 0, 0.1))), ACERO_O, g, "Metal")
    for k in range(3): M.b(f"manivela_cable{k+1}", (1.3, 0.22, 0.2), tuple(hub + np.array((0.2, 0.55 - 0.1*k, 0.1))), ACERO, g, "Metal") if False else None
    for k in range(5): M.b(f"manivela_vuelta{k+1}", (0.2, 1.02, 1.02), tuple(hub + np.array((-0.4 + 0.3*k, 0, 0.1))), ACERO if k % 2 == 0 else ACERO_O, g, "Metal")
    M.b("manivela_soporte", (0.2, 0.2, 0.9), tuple(hub + np.array((-0.7, -0.15, 0.55))), ACERO_O, g, "Metal")
    c2 = "crit2"; hx = hub + np.array((1.15, 0, 0.1))
    M.b("manivela_eje", (1.3, 0.34, 0.34), tuple(hx + np.array((-0.4, 0, 0))), ACERO_C, c2, "Metal"); M.b("manivela_plato", (0.16, 0.9, 0.9), tuple(hx + np.array((0.12, 0, 0))), ACERO_O, c2, "Metal")
    barra(M, "manivela_brazo", hx + np.array((0.2, 0, 0)), hx + np.array((0.2, 0, 1.7)), 0.28, ACERO, c2, "Metal"); M.b("manivela_codo", (0.4, 0.4, 0.4), tuple(hx + np.array((0.2, 0, 1.75))), ACERO_C, c2, "Metal")
    M.b("manivela_mango", (0.9, 0.3, 0.3), tuple(hx + np.array((0.55, 0, 1.75))), MAD_C, c2, "Wood"); M.b("manivela_mango_tope", (0.14, 0.42, 0.42), tuple(hx + np.array((1.05, 0, 1.75))), LATON, c2, "Metal")
    # brazo izquierdo: suelto, manga arremangada y puño grande con la venda
    g = "armL"; xs = -sx
    M.b("L_manga", (0.9, 1.4, 0.9), (xs, sh - 0.7, 0), "#7A5A3E", g, "Fabric"); M.b("L_hombro", (1.1, 0.7, 1.0), (xs, sh, 0), "#7A5A3E", g, "Fabric")
    M.b("L_remanga", (0.98, 0.3, 0.98), (xs, sh - 1.45, 0), "#B9A47E", g, "Fabric"); M.b("L_antebrazo", (0.78, 0.75, 0.78), (xs, sh - 1.95, 0), PIEL, g, "Fabric")
    M.b("L_venda", (0.86, 0.32, 0.86), (xs, sh - 2.25, 0), "#D8CDB0", g, "Fabric"); M.b("L_mano", (0.95, 0.7, 0.98), (xs, sh - 2.65, -0.02), PIEL, g, "Fabric")
    pivotes(M, pivs(K, armL=(-sx, sh, 0), armR=(sx, sh, 0), tail=(0, 3.0, 0.9), tail2=(0, 2.1, 0), crit1=(0, py_, 0), crit2=tuple(hx), hair=(0, K["top"] - 0.3, 0.3)),
            par={"tail": "body", "tail2": "body", "crit1": "head", "crit2": "armR", "hair": "head"})
    return M, pal
