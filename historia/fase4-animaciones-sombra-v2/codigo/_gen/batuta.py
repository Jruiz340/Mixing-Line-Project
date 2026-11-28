# MADAMA BATUTA · la Gran Directora. 9 studs, muy delgada y erguida; mangas de campana (alas); pelo de cometa; batuta marfil.
import math
from sl import *

PAL_DESP = dict(bata=VINO.replace("#4F2B35", "#6B3A44"), bata2="#7E4753", bata_o="#4F2A33", forro=CREMA, piel="#D8CAB4", pelo="#E9E2D0", pelo_o="#CFC7B3",
                laton=LATON, batuta="#E3D7BE", ojo="#F0D9A0", zap="#2A1D14", mat="Fabric", metal="Metal")
PAL_DORM = dict(bata="#B58E4A", bata2="#C4A05C", bata_o="#8F6F38", forro="#7C8E6E", piel="#B58E4A", pelo="#8A9A78", pelo_o="#6E7E5E",
                laton="#8F6F38", batuta="#7C8E6E", ojo="#4A3A20", zap="#6E5A30", mat="Metal", metal="Metal")

def construir(nombre, P):
    M = nuevo(nombre); pal = dict(P); mt, mm = P["mat"], P["metal"]
    b, t, h = "body", "tail", "head"
    # ---------- falda larga de la bata (tail) en tiers acampanados + zapatos que asoman
    def rf(y): return 0.85 + 0.7*max(0, 1 - y/3.6)**1.3
    n = 10
    for k, y in enumerate((0.45, 1.3, 2.15, 3.0)):
        alt = 0.9; r0, r1 = rf(y - alt/2), rf(y + alt/2); r = (r0 + r1)/2; tilt = math.degrees(math.atan2(r0 - r1, alt))
        w = 2*r*math.tan(math.pi/n)*1.13
        aro(M, f"falda{k+1}_", t, y, r, r*0.88, n, (w, alt + 0.08, 0.3), None, mt, tilt=tilt, cols=[P["bata"], P["bata2"]] if k % 2 == 0 else [P["bata2"], P["bata"]], jit=0.01, semilla=k)
    aro(M, "bajo_", t, 0.1, rf(0.1) + 0.06, (rf(0.1) + 0.06)*0.88, 20, (0.5, 0.2, 0.1), P["laton"], mm, tilt=-5)
    for k, x in enumerate((-0.5, 0.5)):
        for j, y in enumerate((0.55, 1.4, 2.25, 3.05)):
            rr_ = rf(y)*0.88 + 0.16; sl = math.degrees(math.atan2(rf(y - 0.4) - rf(y + 0.4), 0.8))
            M.b(f"franja_{k}{j}", (0.15, 0.86, 0.1), (x*(rf(y)/1.1), y, -rr_), P["laton"], t, mm, r=(sl, 0, 0))
    # ---------- torso estrecho y erguido
    M.b("cintura", (1.35, 0.7, 1.0), (0, 3.55, 0.0), P["bata_o"], b, mt)
    M.b("faja", (1.5, 0.4, 1.12), (0, 3.95, 0.0), P["laton"], b, mm); M.b("faja_nudo", (0.5, 0.5, 0.18), (0.45, 3.9, -0.68), P["laton"], b, mm)
    M.b("pecho", (1.55, 2.1, 1.12), (0, 5.2, 0.0), P["bata"], b, mt)
    M.b("pecho_cruce_L", (0.55, 2.0, 0.1), (-0.3, 5.2, -0.66), P["bata2"], b, mt, r=(0, 0, -10)); M.b("pecho_cruce_R", (0.55, 2.0, 0.1), (0.3, 5.2, -0.66), P["bata_o"], b, mt, r=(0, 0, 10))
    for k, y in enumerate((4.5, 5.1, 5.7)):
        boton(M, f"bot_a{k+1}", b, (-0.18, y, -0.74), r=0.11, col=P["laton"], agujeros=0); boton(M, f"bot_b{k+1}", b, (0.18, y, -0.74), r=0.11, col=P["laton"], agujeros=0)
    M.b("hombros", (2.2, 0.5, 1.1), (0, 6.45, 0.0), P["bata2"], b, mt); M.b("hombrera_L", (0.9, 0.28, 1.1), (-1.15, 6.65, 0.0), P["laton"], b, mm); M.b("hombrera_R", (0.9, 0.28, 1.1), (1.15, 6.65, 0.0), P["laton"], b, mm)
    # medalla sobre el pecho (sol de latón con rayos)
    disco(M, "medalla", b, (-0.65, 5.9, -0.7), d=0.62, grosor=0.12, col=P["laton"], col2=P["laton"], eje="z")
    for k in range(8):
        a = math.radians(45*k); M.b(f"rayo{k+1}", (0.06, 0.2, 0.05), (-0.65 + 0.42*math.sin(a), 5.9 + 0.42*math.cos(a), -0.72), P["laton"], b, mm, r=(0, 0, -45*k))
    # cuello alto de la bata (cuello de «directora») con borde de forro
    for k, th in enumerate(range(0, 360, 60)):
        a = math.radians(th)
        Rm = R(0, -th, 0) @ R(-14, 0, 0)
        M.b(f"cuello_alto{k+1}", (0.85, 1.1, 0.2), (0.85*math.sin(a), 7.15, -0.7*math.cos(a)), P["bata"], b, mt, r=euler(Rm))
        M.b(f"cuello_forro{k+1}", (0.85, 0.15, 0.24), (0.95*math.sin(a), 7.72, -0.8*math.cos(a)), P["forro"], b, mt, r=euler(Rm))
    # espalda: cola larga de la bata (tail2)
    for k, (x, w, hh) in enumerate(((-0.6, 0.9, 6.2), (0.0, 0.95, 6.6), (0.6, 0.9, 6.0))):
        M.b(f"cola{k+1}", (w, hh, 0.28), (x, 3.8, 0.95 + 0.05*k), (P["bata"], P["bata2"], P["bata"])[k], "tail2", mt, r=(-3, 0, 0))
    M.b("cola_borde", (2.8, 0.18, 0.4), (0, 0.8, 1.15), P["laton"], "tail2", mm)
    # ---------- cabeza: cara serena, gafas de media luna, pelo de cometa
    M.b("cuello", (0.7, 0.6, 0.7), (0, 7.55, -0.02), P["piel"], h, mt)
    M.b("cara", (1.3, 1.45, 1.15), (0, 8.5, -0.05), P["piel"], h, mt)
    M.b("mejilla_L", (0.24, 0.2, 0.08), (-0.45, 8.22, -0.6), "#C79F90" if mt == "Fabric" else P["piel"], h, "SmoothPlastic"); M.b("mejilla_R", (0.24, 0.2, 0.08), (0.45, 8.22, -0.6), "#C79F90" if mt == "Fabric" else P["piel"], h, "SmoothPlastic")
    for L, s in (("L", -1), ("R", 1)):
        if mt == "Fabric":
            M.b(f"ojo_{L}", (0.3, 0.1, 0.06), (0.36*s, 8.6, -0.63), P["ojo"], h, "Neon")
            M.b(f"ceja_{L}", (0.46, 0.1, 0.1), (0.36*s, 8.82, -0.62), P["pelo_o"], h, "Plastic", r=(0, 0, 10*s))
        else:
            M.b(f"ojo_{L}", (0.3, 0.06, 0.05), (0.36*s, 8.6, -0.63), P["ojo"], h, "Plastic")
            M.b(f"ceja_{L}", (0.46, 0.1, 0.1), (0.36*s, 8.82, -0.62), P["laton"], h, "Metal", r=(0, 0, 10*s))
        M.b(f"lente_{L}", (0.5, 0.06, 0.05), (0.36*s, 8.5, -0.66), P["laton"], h, "Metal")      # media luna
        M.b(f"lente_vidrio_{L}", (0.42, 0.22, 0.04), (0.36*s, 8.62, -0.67), "#C9D6DC", h, "Glass", transparency=0.55)
    M.b("puente_gafas", (0.2, 0.05, 0.05), (0, 8.62, -0.66), P["laton"], h, "Metal")
    M.b("nariz", (0.2, 0.42, 0.3), (0, 8.38, -0.72), P["piel"], h, mt); M.b("boca", (0.42, 0.07, 0.05), (0, 7.98, -0.62), "#6B3A44" if mt == "Fabric" else P["laton"], h)
    M.b("flequillo", (1.4, 0.34, 1.2), (0, 9.28, -0.08), P["pelo"], h, mt if mt == "Fabric" else "Metal")
    for L, s in (("L", -1), ("R", 1)):
        M.b(f"patilla_{L}", (0.32, 1.2, 0.8), (0.76*s, 8.8, 0.15), P["pelo"], h, mt if mt == "Fabric" else "Metal")
        M.b(f"mecha_{L}", (0.2, 0.9, 0.2), (0.68*s, 8.0, -0.4), P["pelo_o"], h, mt if mt == "Fabric" else "Metal", r=(0, 0, -6*s))
    # ---------- pelo (hair): atado con un aro de latón y arrastrado hacia atrás como la cola de un cometa
    hr = "hair"; M.b("moño_nudo", (0.9, 0.8, 0.9), (0, 9.15, 0.62), P["pelo"], hr, mt if mt == "Fabric" else "Metal")
    M.b("aro_pelo", (1.0, 0.24, 1.0), (0, 9.05, 0.95), P["laton"], hr, "Metal")
    seg = [(0.8, 0.8, 1.2, 0.0, 9.1, 1.7), (0.7, 0.7, 1.15, 0.0, 9.15, 2.8), (0.58, 0.58, 1.1, 0.0, 9.2, 3.85), (0.44, 0.44, 1.0, 0.0, 9.3, 4.8), (0.3, 0.3, 0.9, 0.0, 9.4, 5.65)]
    for k, (a, b_, c, x, y, z) in enumerate(seg):
        M.b(f"cometa{k+1}", (a, b_, c), (x, y, z), (P["pelo"], P["pelo_o"])[k % 2], hr, mt if mt == "Fabric" else "Metal", r=(-4 - 2*k, 0, 0))
    for k, (x, y, z, L) in enumerate(((-0.4, 8.85, 2.2, 1.8), (0.4, 8.75, 2.4, 2.0), (-0.25, 8.5, 3.4, 1.6), (0.3, 8.4, 3.7, 1.8), (0.0, 8.2, 4.6, 1.5))):
        M.b(f"hebra{k+1}", (0.22, 0.22, L), (x, y, z + L*0.2), P["pelo_o"] if k % 2 == 0 else P["pelo"], hr, mt if mt == "Fabric" else "Metal", r=(-12 - 3*k, 0, 4*(k - 2)))
    # ---------- mangas de campana (alas) + forro que asoma en el borde (arm2)
    for L, s in (("L", -1), ("R", 1)):
        g = "arm" + L
        M.b(f"hombro_{L}", (0.8, 0.7, 0.8), (1.15*s, 6.35, 0.0), P["bata2"], g, mt)
        M.b(f"manga_a_{L}", (0.7, 1.3, 0.7), (1.4*s, 5.6, 0.0), P["bata"], g, mt)
        # campana real: cuatro anillos de 8 paneles que se abren hacia el puño
        for k, (y, r0, r1, alt) in enumerate(((4.75, 0.5, 0.62, 0.9), (4.0, 0.62, 0.82, 0.85), (3.3, 0.82, 1.05, 0.85), (2.65, 1.05, 1.3, 0.8))):
            r = (r0 + r1)/2; tilt = math.degrees(math.atan2(r1 - r0, alt))
            w = 2*r*math.tan(math.pi/8)*1.15
            aro(M, f"campana_{L}{k+1}_", g, y, r, r, 8, (w, alt + 0.08, 0.2), None, mt, tilt=tilt, cols=[P["bata"], P["bata2"]], dx=(1.6 + 0.15*k)*s, dz=-0.05, yaw0=22.5)
        M.b(f"campana_borde_{L}", (2.7, 0.14, 2.7), ((1.6 + 0.15*3)*s, 2.22, -0.05), P["laton"], g, "Metal", r=(0, 45, 0))
        costura(M, f"costura_campana_{L}", g, ((1.6 + 0.15*2)*s, 3.6, -1.0), ((1.6 + 0.15*3)*s, 2.5, -1.28), HILO, n=4, tam=(0.06, 0.16, 0.04), r=(0, 0, 0))
    g = "arm2L"
    for L, s in (("L", -1), ("R", 1)):
        g = "arm2" + L
        M.b(f"forro_{L}", (2.3, 0.26, 2.3), (2.05*s, 2.12, -0.05), P["forro"], g, mt, r=(0, 45, 0)); M.b(f"forro_aro_{L}", (2.0, 0.3, 2.0), (2.05*s, 2.2, -0.05), P["forro"], g, mt)
        pass
        for k in range(3): M.b(f"forro_pliegue_{L}{k+1}", (0.1, 0.5, 1.5), ((1.6 + 0.25*k)*s, 2.45, -0.05), P["bata_o"], g, mt)
    # manos de marfil: la izquierda abierta, la derecha sostiene la batuta
    g = "armL"; M.b("mano_L", (0.55, 0.5, 0.6), (-2.05, 2.9, -1.0), P["piel"], g, mt); M.b("dedos_L", (0.5, 0.3, 0.3), (-2.05, 2.75, -1.45), P["piel"], g, mt)
    g = "armR"; M.b("mano_R", (0.6, 0.5, 0.6), (2.1, 3.0, -1.2), P["piel"], g, mt)
    p0 = np.array((2.1, 2.85, -1.25)); p1 = np.array((3.2, 8.6, -3.7)); barra(M, "batuta", p0, p1, 0.26, P["batuta"], g, "SmoothPlastic" if mt == "Fabric" else "Metal")
    barra(M, "batuta_mango", p0 + (p1 - p0)*(-0.05), p0 + (p1 - p0)*0.2, 0.34, P["laton"], g, "Metal")
    barra(M, "batuta_punta", p1 - (p1 - p0)*0.05, p1 + (p1 - p0)*0.06, 0.26, P["laton"], g, "Metal")
    M.b("batuta_remate", (0.34, 0.34, 0.34), tuple(p1 + (p1 - p0)*0.08), P["laton"], g, "Metal", r=(0, 0, 45))
    # ---------- piernas: finas, escondidas bajo la bata; asoman las puntas de los zapatos
    for L, s in (("L", -1), ("R", 1)):
        g = "leg" + L
        M.b(f"pierna_{L}", (0.55, 2.3, 0.55), (0.45*s, 1.9, 0.0), P["bata_o"], g, mt); M.b(f"zapato_{L}", (0.62, 0.34, 1.25), (0.45*s, 0.2, -0.38), P["zap"], g, "Leather" if mt == "Fabric" else "Metal")
        M.b(f"zapato_punta_{L}", (0.42, 0.26, 0.4), (0.45*s, 0.17, -1.05), P["zap"], g, "Leather" if mt == "Fabric" else "Metal"); M.b(f"hebilla_{L}", (0.3, 0.18, 0.08), (0.45*s, 0.4, -0.78), P["laton"], g, "Metal")
    pivotes(M, {"body": (0, 3.4, 0), "legL": (-0.45, 3.0, 0), "legR": (0.45, 3.0, 0), "head": (0, 7.5, 0), "armL": (-1.25, 6.4, 0), "armR": (1.25, 6.4, 0),
                "arm2L": (-2.1, 2.5, -0.05), "arm2R": (2.1, 2.5, -0.05), "hair": (0, 9.1, 0.55), "tail": (0, 3.2, 0), "tail2": (0, 6.4, 0.8)},
            par={"arm2L": "armL", "arm2R": "armR", "hair": "head", "tail": "body", "tail2": "body"})
    return M, pal

@golem(5, "batuta", "Madama Batuta", "Gran Teatro", "directora",
       "muy delgada y erguida (9 studs); bata burdeos de cuello alto con mangas de campana que se abren como alas; pelo blanco largo que sale hacia atrás como cola de cometa atado con un aro de latón; batuta marfil casi tan larga como ella",
       "serena, exacta y generosa; ordena sin gritar y escucha antes de dirigir", "mangas de campana como alas y pelo de cometa",
       dict(tempo=1.0, energia=0.65, marcha="erguida", saludo="solemne", feliz="contenida", idle="calmo"))
def batuta(): return construir("batuta", PAL_DESP)

@golem(6, "batuta_dormida", "Madama Batuta (dormida)", "Gran Teatro", "directora",
       "la misma Madama Batuta convertida en estatua de bronce dorado envejecido con pátina verde; pose de directora con los brazos a medio alzar",
       "dormida: la Canción se detuvo con ella", "versión estatua (dorado envejecido y pátina) del primer capítulo",
       dict(tempo=1.0, energia=0.1, marcha="erguida", saludo="no", feliz="no", idle="estatua"))
def batuta_dormida(): return construir("batuta_dormida", PAL_DORM)
