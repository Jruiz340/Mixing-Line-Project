# ANÍBAL BARLOVENTO · el vigía de los vientos. Muy alto y encorvado, bufanda de 10 studs que ondea, sombrero con veleta de flecha, farolito-barómetro en bastón de rama.
import math
from sl import *
from hum import hum, pivs

PIZ, PIZ_O, PIZ_C = "#5E6A70", "#48535A", "#74828A"
TEJA, TEJA_O, TEJA_C = "#9C5A3C", "#7A4430", "#B26E4C"
LANA = "#E4D7BA"; RAMA, RAMA_O = "#6B4A2E", "#4E3420"
PIEL = "#B88A64"; BARBA = "#CFCABE"
DZ = -0.6; DY = -0.2          # cabeza adelantada y algo más baja (encorvado)

@golem(11, "barlovento", "Aníbal Barlovento", "Mirador del Calderón", "vigia",
       "viejo muy alto y encorvado (más de 8 studs si se estirara) con una bufanda de lana de 10 studs que ondea como bandera, sombrero de fieltro con una veleta de flecha, barba corta y un farolito-barómetro colgando de un bastón de rama",
       "manso, lento y filosófico, con humor seco; dice poco y mirando lejos, y sabe qué es despedir", "bufanda de 10 studs y veleta en el sombrero",
       dict(tempo=1.25, energia=0.3, marcha="encorvada", saludo="lento", feliz="contenida", idle="contemplativo"))
def barlovento():
    M = nuevo("barlovento"); pal = dict(bufanda=TEJA, abrigo=PIZ, laton=LATON, madera=RAMA)
    K = hum(M, ll=2.7, tw=1.7, th=2.9, td=1.0, hw=1.3, hh=1.5, hd=1.15, aw=0.46, al=3.1, lw=0.52, skin=PIEL, shirt=PIZ, pants=PIZ_O, boot="#2A1D14", sleeve=PIZ,
            mano="#C9C0B0", ceja=BARBA, ojo="#2A2018", ojo_w=0.3, ojo_h=0.1, hand_scale=1.1, sep=0.27)
    b, h, t, t2, hr = "body", "head", "tail", "tail2", "hair"
    cy = K["cy"]; zf = K["zf"]; ty = K["top"]; ny = K["ny"]
    # cara de viejo manso: párpados pesados, cejas largas, barba corta, arrugas
    for L, s in (("L", -1), ("R", 1)):
        M.b(f"parpado_{L}", (0.4, 0.1, 0.07), (0.35*s, cy + 0.22, zf - 0.03), "#9E7452", h, "Fabric"); M.b(f"ceja_larga_{L}", (0.62, 0.14, 0.2), (0.38*s, cy + 0.38, zf - 0.07), BARBA, h, "Fabric", r=(0, 0, -14*s))
        M.b(f"arruga_{L}", (0.06, 0.4, 0.04), (0.55*s, cy - 0.15, zf - 0.01), "#8E6644", h, "Fabric", r=(0, 0, -16*s)); M.b(f"mejilla_{L}", (0.3, 0.18, 0.05), (0.42*s, cy - 0.28, zf - 0.02), "#C48D74", h, "SmoothPlastic")
    M.b("barba_a", (1.3, 0.55, 0.35), (0, cy - 0.65, zf + 0.12), BARBA, h, "Fabric"); M.b("barba_b", (0.95, 0.4, 0.4), (0, cy - 1.02, zf + 0.22), "#BDB8AB", h, "Fabric"); M.b("barba_punta", (0.5, 0.4, 0.3), (0, cy - 1.3, zf + 0.3), "#CFCABE", h, "Fabric")
    M.b("bigote", (0.85, 0.2, 0.2), (0, cy - 0.32, zf - 0.1), BARBA, h, "Fabric")
    for L, s in (("L", -1), ("R", 1)): M.b(f"patilla_{L}", (0.2, 0.9, 0.7), (0.66*s, cy - 0.3, 0.05), BARBA, h, "Fabric")
    M.b("pelo_nuca", (1.3, 0.7, 0.3), (0, cy + 0.15, 0.62), "#BDB8AB", h, "Fabric")
    # sombrero de fieltro de ala blanda con cinta y una veleta de flecha (crit1 gira en ry)
    disco(M, "ala", h, (0, ty + 0.05, 0.0), d=2.9, grosor=0.18, col="#6A6560", col2="#524E4A", eje="y", mat="Fabric")
    M.b("copa_a", (1.65, 0.7, 1.5), (0, ty + 0.42, 0.0), "#6A6560", h, "Fabric"); M.b("copa_b", (1.4, 0.6, 1.3), (0, ty + 0.95, 0.0), "#76706A", h, "Fabric"); M.b("copa_hundida", (0.9, 0.2, 0.8), (0, ty + 1.3, 0.0), "#5C5752", h, "Fabric")
    M.b("copa_cinta", (1.72, 0.26, 1.56), (0, ty + 0.3, 0.0), TEJA, h, "Fabric")
    M.b("ala_caida_f", (2.2, 0.14, 0.5), (0, ty - 0.1, -1.55), "#5C5752", h, "Fabric", r=(-14, 0, 0))
    M.b("veleta_poste", (0.16, 1.6, 0.16), (0, ty + 2.0, 0.0), LATON_O, h, "Metal"); M.b("veleta_base", (0.5, 0.3, 0.5), (0, ty + 1.3, 0.0), LATON, h, "Metal")
    c1 = "crit1"; vy = ty + 2.7
    M.b("veleta_eje", (0.22, 0.4, 0.22), (0, vy, 0.0), LATON_C, c1, "Metal")
    M.b("veleta_flecha", (0.16, 0.16, 2.6), (0, vy, 0.0), LATON, c1, "Metal"); M.b("veleta_punta_a", (0.62, 0.14, 0.62), (0, vy, -1.5), LATON_C, c1, "Metal", r=(0, 45, 0))
    M.b("veleta_punta_b", (0.4, 0.16, 0.4), (0, vy, -1.74), LATON, c1, "Metal", r=(0, 45, 0))
    for s in (-1, 1): M.b(f"veleta_aleta_{s}", (0.14, 0.9, 0.9), (0, vy + 0.1, 1.1), LATON_C if s > 0 else LATON, c1, "Metal", r=(0, 0, 0)) if s > 0 else None
    M.b("veleta_cola_h", (0.9, 0.12, 0.9), (0, vy, 1.2), LATON_C, c1, "Metal", r=(0, 0, 0)); M.b("veleta_cola_v", (0.12, 0.9, 0.9), (0, vy + 0.2, 1.2), LATON, c1, "Metal")
    M.b("veleta_cruz", (1.7, 0.1, 0.1), (0, ty + 1.7, 0.0), LATON_O, h, "Metal"); M.b("veleta_cruz2", (0.1, 0.1, 1.7), (0, ty + 1.7, 0.0), LATON_O, h, "Metal")
    # ---- torso encorvado: abrigo de pizarra largo, hombros caídos, joroba, botones, parches en los codos, bolsillo con cuaderno
    M.b("abrigo_pecho", (1.85, 1.6, 1.1), (0, 5.15, -0.1), PIZ, b, "Fabric", r=(-10, 0, 0)); M.b("abrigo_hombros", (2.4, 0.7, 1.35), (0, 6.15, 0.05), PIZ_C, b, "Fabric", r=(-14, 0, 0))
    M.b("joroba", (1.9, 1.1, 0.8), (0, 5.9, 0.62), PIZ_O, b, "Fabric", r=(-16, 0, 0))
    M.b("abrigo_solapa_L", (0.55, 1.5, 0.15), (-0.35, 5.3, -0.7), PIZ_O, b, "Fabric", r=(-10, 0, 8)); M.b("abrigo_solapa_R", (0.55, 1.5, 0.15), (0.35, 5.3, -0.7), PIZ_C, b, "Fabric", r=(-10, 0, -8))
    for j in range(5): boton(M, f"boton{j}", b, (0.0, 6.1 - 0.5*j, -0.78 + 0.02*j), r=0.13, col=LATON_O, agujeros=0)
    M.b("cinturon", (1.9, 0.26, 1.1), (0, 3.45, 0.0), RAMA_O, b, "Leather"); boton(M, "hebilla", b, (0, 3.45, -0.58), r=0.2, col=LATON, agujeros=0)
    M.b("bolsillo", (0.7, 0.8, 0.12), (0.62, 4.3, -0.8), PIZ_O, b, "Fabric"); M.b("cuaderno", (0.5, 0.5, 0.14), (0.62, 4.65, -0.82), "#8A6B3E", b, "Leather", r=(0, 0, 10))
    # ---- falda del abrigo (crit3: vuela con el viento)
    n = 8
    for k, (y, r0, r1) in enumerate(((2.9, 0.95, 1.05), (2.15, 1.05, 1.18), (1.4, 1.18, 1.3))):
        rm = (r0 + r1)/2; tilt = math.degrees(math.atan2(r1 - r0, 0.8)); w = 2*rm*math.tan(math.pi/n)*1.16
        aro(M, f"falda{k+1}_", "crit3", y, rm, rm*0.9, n, (w, 0.88, 0.2), None, "Fabric", tilt=tilt, cols=[PIZ, PIZ_C] if k % 2 == 0 else [PIZ_O, PIZ], jit=0.02, semilla=k, dx=0, dz=0.0)
    aro(M, "falda_bajo_", "crit3", 0.95, 1.36, 1.22, 16, (0.4, 0.14, 0.12), TEJA_O, "Fabric", tilt=-6)
    # ---- botas gastadas con polainas
    for L, s in (("L", -1), ("R", 1)):
        M.b(f"polaina_{L}", (0.7, 0.55, 0.75), (0.32*s, 0.78, -0.18), "#8A7C62", "leg" + L, "Fabric")
    # ---- BUFANDA (cadena de 4 grupos: tail->tail2->hair->bug1; cinta torcida de ~10 studs que ondea hacia atrás): arrollada al cuello en body
    for i in range(2):
        M.b(f"bufanda_vuelta{i+1}", (1.55 + 0.1*i, 0.5, 1.25 + 0.1*i), (0, ny + 0.2 - 0.38*i, DZ*0.5 - 0.05), TEJA if i == 0 else TEJA_C, b, "Fabric")
        M.b(f"bufanda_franja{i+1}", (1.6 + 0.1*i, 0.12, 1.3 + 0.1*i), (0, ny + 0.2 - 0.38*i, DZ*0.5 - 0.05), LANA, b, "Fabric")
    M.b("bufanda_nudo", (0.7, 0.8, 0.5), (-0.45, ny - 0.4, -0.65), TEJA_O, b, "Fabric")
    segs = [("tail", 0.8, 3), ("tail2", 3.35, 3), ("hair", 6.0, 3), ("bug1", 8.6, 2)]
    z = 0.8; k = 0
    for gname, z0, ns in segs:
        for j in range(ns):
            ln = 0.95; zc = z + ln/2; ang = 40*math.sin(0.85*k + 0.4); w = 1.55 - 0.045*k
            y = ny + 0.05 + 0.3*math.sin(0.9*k + 1.0) - 0.04*k
            col = TEJA if k % 2 == 0 else TEJA_C
            M.b(f"bufanda_{k+1}", (w, 0.2, ln + 0.06), (0.0, y, zc + DZ*0.0 + 0.25), col, gname, "Fabric", r=(0, 0, ang))
            M.b(f"bufanda_raya_{k+1}", (w*0.96, 0.24, 0.18), (0.0, y, zc + 0.25), LANA, gname, "Fabric", r=(0, 0, ang))
            M.b(f"bufanda_raya2_{k+1}", (w*0.96, 0.24, 0.1), (0.0, y, zc + 0.25 - 0.3), TEJA_O, gname, "Fabric", r=(0, 0, ang))
            z += ln; k += 1
    for i in range(7): M.b(f"bufanda_fleco{i+1}", (0.14, 0.1, 0.45), ((i - 3)*0.2*math.cos(math.radians(ang)), y - (i - 3)*0.2*math.sin(math.radians(ang)), z + 0.45), LANA if i % 2 else TEJA_C, "bug1", "Fabric", r=(0, 0, ang))
    # ---- bastón de rama (armR) con farolito-barómetro colgando (crit2 se balancea)
    g = "armR"; hx = K["xs"] + 0.08; hy = K["sh"] + 0.2 - 3.1
    pts = [(hx, 0.0, -0.1), (hx + 0.1, 3.0, -0.12), (hx - 0.08, 5.6, -0.15), (hx + 0.1, 7.6, -0.2), (hx + 0.55, 8.7, -0.2)]
    for i in range(len(pts) - 1):
        barra(M, f"baston_{i+1}", np.array(pts[i]), np.array(pts[i + 1]), 0.3 - 0.03*i, RAMA if i % 2 == 0 else RAMA_O, g, "Wood")
        M.b(f"baston_nudo_{i+1}", (0.4 - 0.03*i, 0.28, 0.4 - 0.03*i), pts[i + 1], RAMA_O, g, "Wood", r=(0, 0, 20))
    M.b("baston_gancho", (0.7, 0.2, 0.2), (hx + 0.85, 8.85, -0.2), RAMA_O, g, "Wood", r=(0, 0, -25)); M.b("baston_gancho2", (0.2, 0.55, 0.2), (hx + 1.15, 8.55, -0.2), RAMA, g, "Wood")
    M.b("baston_rama", (0.18, 0.8, 0.18), (hx - 0.3, 6.1, -0.15), RAMA, g, "Wood", r=(0, 0, 50)); M.b("baston_regatón", (0.34, 0.3, 0.34), (hx, 0.1, -0.1), HIERRO if False else "#5B5754", g, "Metal")
    c2 = "crit2"; lx, ly_ = hx + 1.15, 8.1
    M.b("farol_cadena", (0.1, 0.45, 0.1), (lx, ly_ + 0.5, -0.2), LATON_O, c2, "Metal"); M.b("farol_anilla", (0.34, 0.14, 0.34), (lx, ly_ + 0.72, -0.2), LATON_C, c2, "Metal")
    M.b("farol_tapa", (0.9, 0.22, 0.9), (lx, ly_ + 0.2, -0.2), LATON, c2, "Metal"); M.b("farol_techo", (0.55, 0.22, 0.55), (lx, ly_ + 0.4, -0.2), LATON_C, c2, "Metal")
    M.b("farol_base", (0.95, 0.26, 0.95), (lx, ly_ - 0.9, -0.2), LATON_O, c2, "Metal")
    for sx_, sz_ in ((-1, -1), (-1, 1), (1, -1), (1, 1)): M.b(f"farol_poste_{sx_}{sz_}", (0.1, 1.0, 0.1), (lx + 0.38*sx_, ly_ - 0.35, -0.2 + 0.38*sz_), LATON, c2, "Metal")
    M.b("farol_vidrio", (0.66, 0.9, 0.66), (lx, ly_ - 0.35, -0.2), "#E8D8A8", c2, "Glass", transparency=0.55); M.b("farol_llama", (0.28, 0.4, 0.28), (lx, ly_ - 0.5, -0.2), "#FFE2A8", c2, "Neon")
    M.b("barometro_marco", (0.62, 0.62, 0.1), (lx, ly_ - 1.4, -0.72), LATON, c2, "Metal", r=(0, 0, 45)); M.b("barometro_cara", (0.5, 0.5, 0.06), (lx, ly_ - 1.4, -0.78), "#EDE6D0", c2, "SmoothPlastic", r=(0, 0, 45))
    M.b("barometro_aguja", (0.06, 0.34, 0.04), (lx + 0.04, ly_ - 1.36, -0.82), "#8A2A2A", c2, "Plastic", r=(0, 0, -30))
    M.b("barometro_soporte", (0.14, 0.5, 0.14), (lx, ly_ - 1.1, -0.5), LATON_O, c2, "Metal")
    # ---- brazo izquierdo: guante de lana sin dedos (la mano abierta para soltar)
    M.b("L_mitón", (0.6, 0.34, 0.6), (-K["xs"], K["sh"] + 0.2 - 3.1 + 0.34, 0.0), "#9C5A3C", "armL", "Fabric")
    M.b("R_mitón", (0.6, 0.34, 0.6), (K["xs"], K["sh"] + 0.2 - 3.1 + 0.34, 0.0), "#9C5A3C", "armR", "Fabric")
    for L, s in (("L", -1), ("R", 1)): M.b(f"parche_codo_{L}", (0.52, 0.5, 0.52), (K["xs"]*s, K["sh"] + 0.2 - 1.55, 0.0), "#8A7C62", "arm" + L, "Fabric")
    # encorvar: cabeza y cuello adelantados y un poco más bajos (head, hair, crit1 y todo lo que cuelga de la cabeza)
    for p in M.P:
        if p["group"] in ("head", "crit1"): p["center"][1] = round(p["center"][1] + DY, 3); p["center"][2] = round(p["center"][2] + DZ, 3)
    pivotes(M, pivs(K, head=(0, ny + DY, DZ*0.5), armL=(-K["xs"], K["sh"] + 0.1, 0), armR=(K["xs"], K["sh"] + 0.1, 0), tail=(0, ny - 0.1, 0.55), tail2=(0, ny - 0.1, 3.35), hair=(0, ny - 0.1, 6.0), bug1=(0, ny - 0.1, 8.6),
                    crit1=(0, vy + DY, DZ), crit2=(lx, ly_ + 0.7, -0.2), crit3=(0, 3.0, 0)),
            par={"tail": "body", "tail2": "tail", "hair": "tail2", "bug1": "hair", "crit1": "head", "crit2": "armR", "crit3": "body"})
    return M, pal
