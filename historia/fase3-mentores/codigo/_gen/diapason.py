# CAPITANA DIAPASÓN · la afinadora del mar. Sombrero de tres picos con pluma, abrigo largo de capitana con vuelo ancho, diapasón gigante en Y.
import math
from sl import *
from hum import hum, pivs

PETR, PETR_O, PETR_C = "#3F5560", "#2E3F48", "#52707E"
ACERO, ACERO_O, ACERO_C = "#B7B0A6", "#8C867D", "#D6D0C6"
PIEL = "#C0895F"; CUERO = "#4E3420"; CUERO_C = "#6B4A2E"

@golem(9, "diapason", "Capitana Diapasón", "Muelle de la Capitana", "capitana",
       "capitana de 6.5 studs con sombrero de tres picos y pluma corta, abrigo largo azul petróleo de vuelo ancho con botones de latón y un diapasón gigante de acero en Y que lleva como bastón y arpón",
       "teatral, ruidosa y leal; se ríe a carcajadas, nunca falla una nota y llora fácil, pero lo disimula con otra carcajada", "el diapasón gigante en Y y el abrigo de capitana",
       dict(tempo=0.9, energia=0.95, marcha="zancada", saludo="efusivo", feliz="expansiva", idle="marinero"))
def diapason():
    M = nuevo("diapason"); pal = dict(abrigo=PETR, laton=LATON, camisa=CREMA, acero=ACERO)
    K = hum(M, ll=2.0, tw=2.0, th=2.1, td=1.1, hw=1.45, hh=1.45, hd=1.2, aw=0.62, al=2.2, lw=0.62, skin=PIEL, shirt=PETR, pants=PETR_O, boot=CUERO,
            sleeve=PETR, ceja="#2A1E18", ojo="#2A1E18", ojo_w=0.32, ojo_h=0.15, brazos=False, hand_scale=1.1, sep=0.27)
    b, h, t, t2, hr = "body", "head", "tail", "tail2", "hair"
    cy = K["cy"]; zf = K["zf"]; ty = K["top"]
    # ---- cara: carcajada (boca abierta con dientes), mejillas, cejas arqueadas, patillas
    M.b("boca_abierta", (0.7, 0.32, 0.05), (0, cy - 0.38, zf - 0.02), "#4A1F1F", h, "SmoothPlastic"); M.b("dientes", (0.6, 0.1, 0.05), (0, cy - 0.27, zf - 0.04), "#F0EADB", h, "SmoothPlastic")
    M.b("lengua", (0.3, 0.1, 0.05), (0, cy - 0.5, zf - 0.04), "#C45A55", h, "SmoothPlastic")
    for L, s in (("L", -1), ("R", 1)):
        M.b(f"mejilla_{L}", (0.4, 0.24, 0.06), (0.55*s, cy - 0.22, zf - 0.02), "#D1775A", h, "SmoothPlastic")
        M.b(f"patilla_{L}", (0.22, 0.7, 0.3), (0.76*s, cy + 0.05, 0.0), "#2A1E18", h, "Fabric")
        M.b(f"arruga_risa_{L}", (0.06, 0.28, 0.04), (0.5*s, cy + 0.02, zf - 0.01), "#9E6A48", h, "Fabric", r=(0, 0, -20*s))
    M.b("pelo_frente", (1.5, 0.3, 0.3), (0, ty - 0.12, zf + 0.1), "#2A1E18", h, "Fabric")
    # ---- sombrero de tres picos: copa baja + tres alas levantadas con galón de latón
    M.b("copa", (1.7, 0.85, 1.5), (0, ty + 0.42, 0.0), PETR_O, h, "Fabric"); M.b("copa_cinta", (1.78, 0.18, 1.58), (0, ty + 0.12, 0.0), LATON, h, "Fabric")
    for nm, yaw, ln in (("frente", 0, 1.3), ("izq", 120, 1.3), ("der", -120, 1.3)):
        a = math.radians(yaw); rr = 1.2
        cx, cz = rr*math.sin(a), -rr*math.cos(a)
        Rm = R(0, -yaw, 0) @ R(-40, 0, 0)       # ala levantada hacia fuera
        M.b(f"ala_{nm}", (2.5, 0.2, 1.5), (cx, ty + 0.5, cz), PETR if nm != "frente" else PETR_C, h, "Fabric", r=euler(Rm))
        out = np.array((cx, ty + 0.5, cz)) + (R(0, -yaw, 0) @ R(-40, 0, 0) @ np.array((0, 0.1, -0.74)))
        M.b(f"ala_galon_{nm}", (2.5, 0.12, 0.14), tuple(out + np.array((0, 0.05, 0))), LATON, h, "Metal", r=euler(R(0, -yaw, 0) @ R(-40, 0, 0)))
    M.b("escarapela", (0.5, 0.5, 0.12), (0.0, ty + 0.55, zf - 0.6), "#B8473E", h, "Fabric", r=(0, 0, 45)) if False else boton(M, "escarapela", h, (0.0, ty + 0.5, -1.05), r=0.26, col=LATON, agujeros=0)
    # pluma corta en el sombrero + coleta con mechón gris (hair)
    p0 = np.array((0.7, ty + 0.65, -0.3)); p1 = np.array((1.7, ty + 1.9, 0.0))
    barra(M, "pluma_raquis", p0, p1, 0.07, "#CFC7B1", hr, "SmoothPlastic")
    for k in range(6):
        t_ = 0.2 + 0.8*k/5; c = p0 + (p1 - p0)*t_; w = 0.7 - 0.3*abs(k - 2)/3
        M.b(f"pluma_v{k+1}", (0.4*w + 0.2, 0.34, 0.06), tuple(c + np.array((0.12, -0.08, 0))), "#C8493E" if k % 2 else "#A03A32", hr, "Fabric", r=(0, 0, 35))
        M.b(f"pluma_w{k+1}", (0.4*w + 0.2, 0.34, 0.06), tuple(c + np.array((-0.12, 0.1, 0))), "#B8423A", hr, "Fabric", r=(0, 0, 35))
    for k in range(5):
        M.b(f"coleta{k+1}", (0.6 - 0.07*k, 0.55, 0.6 - 0.07*k), (0.0, cy + 0.2 - 0.55*k, 0.78 + 0.04*k), "#2A1E18" if k != 2 else "#8F8A82", hr, "Fabric", r=(8*k, 0, 0))
    M.b("coleta_lazo", (0.7, 0.2, 0.7), (0.0, cy + 0.15, 0.7), LATON, hr, "Fabric")
    # ---- abrigo de capitana: pechera con doble botonadura, solapas anchas, volantes de camisa, faja y bandolera
    M.b("pechera", (1.55, 2.0, 0.12), (0, K["ll"] + 1.15, -0.58), CREMA, b, "Fabric")
    for L, s in (("L", -1), ("R", 1)):
        M.b(f"solapa_{L}", (0.7, 1.9, 0.18), (0.62*s, 3.35 + 0.1, -0.6), PETR_C, b, "Fabric", r=(0, 0, 14*s)); M.b(f"solapa_borde_{L}", (0.12, 1.9, 0.2), (0.98*s - 0.06*s, 3.45, -0.6), LATON, b, "Metal", r=(0, 0, 14*s))
        for j in range(4): boton(M, f"boton_{L}{j}", b, (0.62*s, 4.0 - 0.52*j - 0.1, -0.72), r=0.14, col=LATON, agujeros=0)
        M.b(f"hombrera_{L}", (1.1, 0.24, 1.2), (1.55*s, K["sh"] + 0.5, 0.0), LATON_O, b, "Metal"); 
        for k in range(5): M.b(f"hombrera_fleco_{L}{k+1}", (0.1, 0.4, 0.08), (1.2*s + 0.22*s*(k - 0) * 0.5 + 0.3*s, K["sh"] + 0.15, -0.6 + 0.3*k - 0.3), LATON, b, "Metal")
    M.b("pañuelo", (1.0, 0.6, 0.55), (0, K["ny"] - 0.1, -0.45), CREMA, b, "Fabric"); M.b("pañuelo_nudo", (0.34, 0.34, 0.2), (0, K["ny"] - 0.35, -0.78), "#B8473E", b, "Fabric", r=(0, 0, 45))
    M.b("faja", (2.1, 0.45, 1.2), (0, 2.1, 0.0), "#7A2F2F", b, "Fabric"); boton(M, "hebilla", b, (0, 2.1, -0.62), r=0.3, col=LATON, agujeros=0)
    M.b("bandolera", (0.36, 3.0, 0.14), (0.0, 3.1, -0.62), CUERO, b, "Leather", r=(0, 0, -34)) if False else barra(M, "bandolera", np.array((-0.9, 4.25, -0.62)), np.array((0.9, 2.2, -0.62)), 0.32, CUERO, b, "Leather", prof=0.14)
    boton(M, "bandolera_hebilla", b, (0.0, 3.3, -0.72), r=0.2, col=LATON, agujeros=0)
    # ---- faldones del abrigo con vuelo ancho (tail) + faldón trasero partido (tail2) + puños y bajo con galón
    n = 12
    for k, y in enumerate((1.7, 1.15, 0.6)):
        r0 = 1.25 + 0.35*(1.9 - (y + 0.28))*0.9 + 0.08; r1 = r0 + 0.32; rm = (r0 + r1)/2; tilt = math.degrees(math.atan2(r1 - r0, 0.55)); w = 2*rm*math.tan(math.pi/n)*1.16
        aro(M, f"faldon{k+1}_", t, y, rm, rm*0.84, n, (w, 0.62, 0.22), None, "Fabric", tilt=tilt, cols=[PETR, PETR_C] if k % 2 == 0 else [PETR_C, PETR], jit=0.015, semilla=k, skip=(6,) if False else ())
    aro(M, "galon_bajo_", t, 0.32, 2.05, 2.05*0.84, 24, (0.38, 0.16, 0.1), LATON, "Metal", tilt=-10)
    for k, x in enumerate((-0.75, 0.0, 0.75)):
        M.b(f"cola_{k}", (0.8, 1.9, 0.26), (x, 1.3, 1.05 + 0.04*abs(x)), PETR if k != 1 else PETR_O, t2, "Fabric", r=(-6, 0, 0)); M.b(f"cola_galon_{k}", (0.8, 0.14, 0.3), (x, 0.4, 1.2), LATON, t2, "Metal")
    for j in range(3): M.b(f"cola_boton_{j}", (0.14, 0.14, 0.1), (0.0, 1.9 - 0.45*j, 0.95), LATON, t2, "Metal")
    # ---- botas altas con vuelta (legL/legR ya llevan la caña corta): caña ancha de cuero
    for L, s in (("L", -1), ("R", 1)):
        M.b(f"bota_caña_{L}", (0.95, 1.2, 1.2), (0.38*s, 1.1, -0.12), CUERO_C, "leg" + L, "Leather"); M.b(f"bota_vuelta_{L}", (1.1, 0.34, 1.35), (0.38*s, 1.75, -0.12), CUERO, "leg" + L, "Leather")
        M.b(f"bota_hebilla_{L}", (0.28, 0.28, 0.1), (0.38*s, 1.3, -0.78), LATON, "leg" + L, "Metal")
    # ---- brazo derecho: sostiene el diapasón; manga con puño de galón; brazo izquierdo: puño en la cadera
    sx = K["xs"]; sh = K["sh"] + 0.2
    g = "armR"; P_sh = np.array((sx, sh, 0)); P_el = np.array((sx + 0.55, sh - 1.15, -0.35)); P_mu = np.array((sx + 0.4, sh - 1.9, -1.15))
    M.b("R_hombro", (0.95, 0.8, 0.95), tuple(P_sh), PETR, g, "Fabric"); barra(M, "R_manga_alta", P_sh, P_el, 0.78, PETR, g, "Fabric"); barra(M, "R_manga_baja", P_el, P_mu - (P_mu - P_el)*0.1, 0.72, PETR_C, g, "Fabric")
    M.b("R_puño", (0.95, 0.4, 0.95), tuple(P_mu), LATON, g, "Metal", r=(35, 0, 0)); M.b("R_mano", (0.9, 0.7, 0.9), tuple(P_mu + np.array((0, -0.25, -0.2))), PIEL, g, "Fabric")
    sx2, sy2 = P_mu[0], P_mu[1] - 0.25; sz2 = P_mu[2] - 0.2
    M.b("diapason_mango", (0.34, 2.0, 0.34), (sx2, sy2 + 0.1, sz2), CUERO_C, g, "Leather"); M.b("diapason_mango_vendas", (0.4, 0.2, 0.4), (sx2, sy2 + 0.7, sz2), "#D8CDB0", g, "Fabric")
    M.b("diapason_tope", (0.46, 0.3, 0.46), (sx2, sy2 - 1.0, sz2), LATON, g, "Metal"); M.b("diapason_punta", (0.26, 0.8, 0.26), (sx2, sy2 - 1.35, sz2), ACERO_O, g, "Metal")
    M.b("diapason_collar", (0.5, 0.26, 0.5), (sx2, sy2 + 1.2, sz2), LATON, g, "Metal")
    top_y = sy2 + 1.4
    M.b("diapason_vastago", (0.3, 1.4, 0.3), (sx2, top_y + 0.7, sz2), ACERO, g, "Metal")
    M.b("diapason_cuello", (0.62, 0.45, 0.4), (sx2, top_y + 1.5, sz2), ACERO_C, g, "Metal")
    for L, s in (("L", -1), ("R", 1)):
        p0 = np.array((sx2 + 0.28*s, top_y + 1.55, sz2)); p1 = np.array((sx2 + 0.95*s, top_y + 4.2, sz2))
        barra(M, f"diapason_pua_{L}", p0, p1, 0.4, ACERO if s > 0 else ACERO_C, g, "Metal", prof=0.4)
        M.b(f"diapason_punta_{L}", (0.46, 0.2, 0.46), tuple(p1 + np.array((0.05*s, 0.08, 0))), ACERO_O, g, "Metal", r=(0, 0, -12*s))
        barra(M, f"diapason_brillo_{L}", p0 + np.array((0, 0.2, -0.17)), p1 + np.array((0, -0.2, -0.17)), 0.08, "#EEE9E0", g, "SmoothPlastic", prof=0.04)
    g = "armL"; xs = -sx
    P_sh = np.array((xs, sh, 0)); P_el = np.array((xs - 0.8, sh - 1.05, 0.0)); P_mu = np.array((xs - 0.1, sh - 1.9, -0.5))
    M.b("L_hombro", (0.95, 0.8, 0.95), tuple(P_sh), PETR, g, "Fabric"); barra(M, "L_manga_alta", P_sh, P_el, 0.78, PETR, g, "Fabric"); barra(M, "L_manga_baja", P_el, P_mu - (P_mu - P_el)*0.1, 0.72, PETR_C, g, "Fabric")
    M.b("L_puño", (0.95, 0.4, 0.95), tuple(P_mu), LATON, g, "Metal", r=(0, 0, -30)); M.b("L_mano", (0.9, 0.7, 0.9), tuple(P_mu + np.array((0.12, -0.3, -0.05))), PIEL, g, "Fabric")
    pivotes(M, pivs(K, armL=(xs, sh, 0), armR=(sx, sh, 0), tail=(0, K["ll"], 0), tail2=(0, 2.6, 0.7), hair=(0, K["top"] - 0.3, 0.4)),
            par={"tail": "body", "tail2": "body", "hair": "head"})
    return M, pal
