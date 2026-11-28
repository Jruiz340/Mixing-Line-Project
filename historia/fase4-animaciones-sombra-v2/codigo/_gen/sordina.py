# DON SORDINA · el telonero. 12 studs, se desliza bajo una capa de telón. Cono torcido, discos de fieltro, apagavelas.
import math
from sl import *

@golem(1, "sordina", "Don Sordina", "Gran Teatro", "sordina",
       "cabeza cónica larga y torcida con reborde ancho; capa de telón en campana sin pies (se desliza); brazos muy largos con discos de fieltro; apagavelas de latón",
       "educado, cansado y con miedo a que lo bello se acabe; habla bajito y casi nunca levanta la voz", "se desliza, no camina; todo en él pide silencio",
       dict(tempo=1.25, energia=0.45, marcha="desliza", saludo="timido", feliz="no", idle="calmo"))
def sordina(variante=None):
    M = nuevo("sordina")
    pal = dict(base=FELT_N, claro=FELT_C, oscuro=FELT_O, vino=VINO, laton=LATON, ojo=LUZ, cuenca="#2A2420")
    b = "body"; t = "tail"
    # ---------- campana de telón (vino) por tiers: radios que se ensanchan hacia el suelo
    def rr(y): return 1.25 + 2.55*max(0.0, 1 - y/6.6)**1.55
    alt = 1.05
    tiers = [0.55 + k*alt for k in range(6)]
    for k, y in enumerate(tiers):
        r0, r1 = rr(y - alt/2), rr(y + alt/2); r = (r0 + r1)/2
        tilt = math.degrees(math.atan2(r0 - r1, alt)); n = 12 if y < 3.4 else 10
        w = 2*r*math.tan(math.pi/n)*1.13
        g = t if y < 3.4 else b
        cols = [VINO, "#57303B", VINO, "#472632"]
        aro(M, f"capa{k+1}_", g, y, r, r, n, (w, alt + 0.09, 0.4), None, "Fabric", tilt=tilt, cols=cols, jit=0.015, semilla=k, skip={0})
    # galón de latón en el borde inferior (en la tira del bajo) y flecos
    aro(M, "galon_", t, 0.12, rr(0.12) + 0.06, rr(0.12) + 0.06, 24, (0.52, 0.24, 0.12), LATON, "Metal", tilt=-6, skip={0, 23, 1})
    for i in range(24):
        if i in (0, 1, 23): continue
        th = 360*i/24; a = math.radians(th); r = rr(0.0) + 0.12
        M.b(f"fleco{i+1}", (0.09, 0.3, 0.09), (r*math.sin(a), 0.1, -r*math.cos(a)), LATON_O, t, "Metal")
    # bordes del frente abierto (galón de latón bajando por los dos lados)
    for L, s in (("L", -1), ("R", 1)):
        for k, y in enumerate(tiers):
            r0, r1 = rr(y - alt/2), rr(y + alt/2); r = (r0 + r1)/2; tilt = math.degrees(math.atan2(r0 - r1, alt))
            th = 360/(12 if y < 3.4 else 10)*0.5; a = math.radians(th)
            Rm = R(0, th*s, 0) @ R(tilt, 0, 0)
            M.b(f"canto_{L}{k+1}", (0.15, alt + 0.02, 0.4), (s*r*math.sin(a), y, -r*math.cos(a)), LATON_O, t if y < 3.4 else b, "Metal", r=euler(Rm))
    # forro/relleno interior y chaleco de fieltro con botones
    M.b("nucleo", (1.8, 5.2, 1.5), (0, 4.0, 0.05), VINO_O, b)
    M.b("chaleco", (1.55, 3.4, 0.2), (0, 4.5, -0.78), FELT_O, b, "Fabric")
    M.b("chaleco_borde_L", (0.14, 3.4, 0.24), (-0.8, 4.5, -0.79), LATON_O, b, "Metal"); M.b("chaleco_borde_R", (0.14, 3.4, 0.24), (0.8, 4.5, -0.79), LATON_O, b, "Metal")
    for k, y in enumerate((5.6, 4.9, 4.2)): boton(M, f"bot{k+1}", b, (0.0, y, -0.9), r=0.16, agujeros=0)
    # ---------- mantilla de fieltro gris sobre los hombros
    aro(M, "mantilla_", b, 6.0, 2.15, 1.7, 10, (1.45, 1.15, 0.32), None, "Fabric", tilt=14, cols=[FELT_N, FELT_C, FELT_N, FELT_O], jit=0.03, semilla=5, skip={0})
    aro(M, "mantilla_alta_", b, 6.85, 1.75, 1.35, 8, (1.4, 0.7, 0.3), None, "Fabric", tilt=22, cols=[FELT_C, FELT_N], jit=0.03, semilla=6, skip={0})
    M.b("hombros", (3.2, 0.5, 1.6), (0, 6.95, 0.0), FELT_N, b, "Fabric")
    M.b("cuello_alto", (1.5, 0.9, 1.3), (0, 7.2, 0.05), FELT_O, b, "Fabric")
    for L, s in (("L", -1), ("R", 1)): M.b(f"hombro_pico_{L}", (0.9, 0.5, 0.9), (1.55*s, 7.05, 0.0), FELT_C, b, "Fabric", r=(0, 0, -12*s))
    remiendo(M, "remiendo_capa", t, (-1.65, 2.2, -2.62), w=0.9, h=0.75, col="#5C3340", r=(0, -30, 0))
    remiendo(M, "remiendo_mant", b, (1.05, 5.6, -1.62), w=0.55, h=0.5, col="#6A6560", r=(0, 28, 0))
    # alfiler de latón en la mantilla
    M.b("alfiler", (0.12, 0.7, 0.12), (-1.0, 6.2, -1.62), LATON_C, b, "Metal", r=(0, 0, 40)); M.b("alfiler_cab", (0.26, 0.26, 0.2), (-1.2, 6.5, -1.62), LATON_C, b, "Metal", r=(0, 0, 45))
    # ---------- cola de la capa (tail2): tres pliegues largos que arrastra detrás
    pr = "tail2"
    for k, (x, w, h, z, col) in enumerate(((-1.0, 1.15, 5.9, 1.95, VINO), (0.0, 1.2, 6.2, 2.1, "#57303B"), (1.0, 1.15, 5.8, 1.95, VINO))):
        M.b(f"cola{k+1}", (w, h, 0.38), (x, 3.55 + (6.2 - h)/2*0 + (0.25 if k == 1 else 0), z), col, pr, "Fabric", r=(8 - 4*(k == 1), 0, 0))
    M.b("cola_galon", (3.5, 0.2, 0.5), (0, 0.45, 2.25), LATON_O, pr, "Metal")
    # ---------- cabeza: ES la sordina de trompeta (cono recto y largo, un poco torcido) apoyada en el reborde ancho
    h = "head"
    M.b("cuello", (1.1, 0.5, 1.0), (0, 7.35, -0.05), FELT_O, h, "Fabric")
    M.b("reborde", (3.5, 0.34, 3.1), (0.0, 7.7, -0.05), FELT_O, h, "Fabric")
    M.b("reborde_cinta", (3.64, 0.14, 3.24), (0.0, 7.58, -0.05), LATON_O, h, "Metal")
    M.b("reborde_alto", (2.9, 0.22, 2.55), (0.0, 7.98, -0.05), FELT_N, h, "Fabric")
    # cono: 8 tramos, ancho 2.5 -> 1.05; se tuerce un poco hacia un lado (+x) y hacia atrás
    alt = 0.62; y = 8.1
    for k in range(8):
        w = 2.5 - 1.45*k/7; x = 0.13*k; zc = 0.05*k
        col = (FELT_C, FELT_N)[k % 2] if k not in (2, 5) else FELT_O
        M.b(f"cono{k+1}", (w, alt + 0.03, w*0.9), (x, y + alt/2, -0.05 + zc), col, h, "Fabric", r=(0, 0, -2.4*k*0.45))
        y += alt*0.98
        if k in (2, 5): M.b(f"costilla{k+1}", (w + 0.16, 0.12, w*0.9 + 0.16), (x, y - 0.02, -0.05 + zc), FELT_O, h, "Fabric", r=(0, 0, -2.4*k*0.45))
    xt = 0.13*7 + 0.1
    M.b("tapa", (1.25, 0.26, 1.15), (xt, y + 0.12, 0.3), LATON, h, "Metal", r=(0, 0, -7)); M.b("tapa_hueco", (0.5, 0.1, 0.5), (xt, y + 0.27, 0.3), "#2A2018", h, r=(0, 0, -7))
    M.b("tapa_aro", (0.95, 0.14, 0.85), (xt, y + 0.3, 0.3), LATON_C, h, "Metal", r=(0, 0, -7))
    # cara de luz tenue en la parte baja del cono: dos ojos cansados y una costura
    ojitos(M, h, 8.75, -1.2, sep=0.55, hueco=0.6)
    M.b("cuenca_marco", (1.9, 0.9, 0.12), (0.0, 8.7, -1.16), FELT_O, h, "Fabric")
    for L, s in (("L", -1), ("R", 1)): M.b(f"ojera_{L}", (0.66, 0.13, 0.08), (0.55*s, 8.5, -1.24), FELT_O, h, "Fabric")
    costura(M, "zurcido", h, (-0.5, 8.02, -1.25), (0.5, 8.02, -1.25), HILO, n=7, tam=(0.07, 0.18, 0.04))
    remiendo(M, "remiendo_cono", h, (0.55, 10.2, -0.95), w=0.65, h=0.6, col="#5E5953", r=(-4, 0, 3))
    costura(M, "costura_cono", h, (-0.4, 9.2, -1.0), (-0.1, 11.6, -0.85), HILO, n=6, tam=(0.05, 0.18, 0.04), r=(0, 0, -6))
    # ---------- brazos larguísimos con disco de fieltro en vez de dedos
    for L, s in (("L", -1), ("R", 1)):
        g = "arm" + L
        M.b(f"hombro_{L}", (0.95, 0.9, 0.95), (1.7*s, 6.55, 0.0), FELT_C, g, "Fabric")
    g = "armL"
    M.b("brazo_L", (0.68, 2.35, 0.68), (-1.85, 5.15, 0.0), FELT_N, g, "Fabric"); M.b("manga_L", (0.9, 0.35, 0.9), (-1.85, 4.0, 0.0), VINO, g, "Fabric")
    M.b("antebrazo_L", (0.6, 2.4, 0.6), (-1.9, 2.75, -0.15), FELT_N, g, "Fabric"); M.b("puno_L", (0.78, 0.3, 0.78), (-1.9, 1.65, -0.15), LATON, g, "Metal")
    disco(M, "mano_L", g, (-1.9, 1.15, -0.15), d=1.5, grosor=0.3, col=FELT_C, col2=FELT_N, eje="z")
    costura(M, "costura_manoL", g, (-2.35, 1.15, -0.33), (-1.45, 1.15, -0.33), HILO, n=5, tam=(0.1, 0.05, 0.04))
    g = "armR"     # sostiene el apagavelas: el brazo se dobla al frente
    M.b("brazo_R", (0.68, 2.2, 0.68), (1.95, 5.3, -0.25), FELT_N, g, "Fabric", r=(-10, 0, -4)); M.b("manga_R", (0.9, 0.35, 0.9), (2.0, 4.2, -0.5), VINO, g, "Fabric", r=(-14, 0, 0))
    M.b("antebrazo_R", (0.6, 2.0, 0.6), (2.1, 3.6, -1.35), FELT_N, g, "Fabric", r=(-55, 0, 0)); M.b("puno_R", (0.78, 0.3, 0.78), (2.15, 2.85, -2.05), LATON, g, "Metal", r=(-55, 0, 0))
    disco(M, "mano_R", g, (2.2, 2.55, -2.3), d=1.5, grosor=0.3, col=FELT_C, col2=FELT_N, eje="y")
    # apagavelas: vara de madera + copa cónica de latón (la vara cruza el disco)
    M.b("vara", (0.2, 11.2, 0.2), (2.2, 5.9, -2.3), "#6B4A2E", g, "Wood")
    for k, y in enumerate((2.6, 3.1, 8.2)): M.b(f"vara_anillo{k+1}", (0.3, 0.14, 0.3), (2.2, y, -2.3), LATON, g, "Metal")
    cw = [1.7, 1.4, 1.1, 0.78, 0.46]; y = 11.2
    for k, w in enumerate(cw):
        M.b(f"copa{k+1}", (w, 0.36, w), (2.2, y + 0.18, -2.3), (LATON, LATON_C)[k % 2], g, "Metal"); y += 0.34
    M.b("copa_hueco", (1.2, 0.08, 1.2), (2.2, 11.18, -2.3), "#2A2018", g)
    M.b("copa_punta", (0.2, 0.3, 0.2), (2.2, y + 0.1, -2.3), LATON_O, g, "Metal")
    M.b("vara_pie", (0.3, 0.3, 0.3), (2.2, 0.32, -2.3), LATON_O, g, "Metal")
    # ---------- reloj de bolsillo sin agujas (crit1: cuelga del chaleco y se balancea)
    c1 = "crit1"; ox, oy, oz = 0.35, 4.55, -0.92
    for k in range(4): M.b(f"cadena{k+1}", (0.07, 0.3, 0.07), (ox, oy - 0.2 - k*0.28, oz - 0.02*k), LATON_O, c1, "Metal", r=(0, 0, 18*(-1)**k))
    disco(M, "reloj_marco", c1, (ox, oy - 1.6, oz - 0.1), d=0.95, grosor=0.2, col=LATON, col2=LATON_O, eje="z")
    disco(M, "reloj_cara", c1, (ox, oy - 1.6, oz - 0.22), d=0.66, grosor=0.06, col=CREMA, col2="#D8CDB4", eje="z")
    M.b("reloj_centro", (0.1, 0.1, 0.05), (ox, oy - 1.6, oz - 0.27), HILO, c1)
    M.b("reloj_corona", (0.14, 0.2, 0.14), (ox, oy - 1.08, oz - 0.1), LATON_C, c1, "Metal")
    # ---------- pies de fieltro escondidos bajo la capa (el rig los necesita; no se ven)
    for L, s in (("L", -1), ("R", 1)):
        g = "leg" + L; M.b(f"pie_{L}", (0.9, 0.5, 1.3), (0.8*s, 0.28, 0.4), FELT_O, g, "Fabric"); M.b(f"tobillo_{L}", (0.6, 1.0, 0.6), (0.8*s, 1.0, 0.5), FELT_O, g, "Fabric")
    pivotes(M, {"body": (0, 3.4, 0), "legL": (-0.8, 1.5, 0.5), "legR": (0.8, 1.5, 0.5), "head": (0, 7.3, -0.05),
                "armL": (-1.7, 6.55, 0), "armR": (1.7, 6.55, 0), "tail": (0, 3.5, 0), "tail2": (0, 6.2, 1.3), "crit1": (0.35, 4.55, -0.92)},
            par={"tail": "body", "tail2": "body", "crit1": "body"})
    M.crit = {"crit1": dict(tipo="reloj", modo="cuelga")}
    return M, pal
