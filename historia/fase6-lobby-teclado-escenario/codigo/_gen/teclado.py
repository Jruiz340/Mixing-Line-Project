# Zona 3D «El Gran Teclado» (Lobby 1): 25 teclas (15 blancas + 10 negras, Do3..Do5) en ARCO, cada una con pedestal para su golem, aro de luz y sello de lacre.
# Marco LOCAL: origen = borde delantero (lado de juego) de la tecla central; +Z = hacia el centro del arco (plaza/Escenario); el golem de cada tecla mira a -Z... no: mira al centro del arco (+Z).
# Estados por tecla (0 apagada de fieltro con sello de lacre / 1 encendida / 2 dorada): se cambian con ConstruirLobby1.Teclado.estado.
import json, math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from base import *

# (n, nivel_id, clave golem, nombre golem, midi, tecla, acto)
TECLAS = [
 (1, "teclas_de_marfil", "compas", "Golem del Compás", 48, "blanca", 1), (2, "terrazas_de_primavera", "primavera", "Golem de Primavera", 49, "negra", 1),
 (3, "campo_de_girasoles", "girasoles", "Golem de los Girasoles", 50, "blanca", 1), (4, "petalos_en_el_aire", "cerezo", "Golem del Cerezo", 51, "negra", 1),
 (5, "bosque_de_bambu", "bambu", "Golem de Bambú", 52, "blanca", 1), (6, "selva_inquieta", "selva", "Golem de la Selva", 53, "blanca", 2),
 (7, "sabana_de_acacias", "sabana", "Golem de la Sabana", 54, "negra", 2), (8, "dunas_que_susurran", "desierto", "Golem del Desierto", 55, "blanca", 2),
 (9, "oasis_sin_prisa", "oasis", "Golem del Oasis", 56, "negra", 2), (10, "canon_del_eco_rojo", "oeste", "Golem del Cañón", 57, "blanca", 2),
 (11, "bahia_de_la_playa", "playa", "Golem de la Playa", 58, "negra", 3), (12, "arrecife_de_campanillas", "arrecife", "Golem del Arrecife", 59, "blanca", 3),
 (13, "manglar_de_zancos", "manglar", "Golem del Manglar", 60, "blanca", 3), (14, "otono_dorado", "otono", "Golem de Otoño", 61, "negra", 3),
 (15, "ciudad_de_neon", "luciernagas", "Golem de las Luciérnagas", 62, "blanca", 3), (16, "pantano_sin_luna", "pantano", "Golem del Pantano", 63, "negra", 4),
 (17, "cueva_de_los_hongos", "hongos", "Golem de los Hongos", 64, "blanca", 4), (18, "camara_de_cristal", "cristal", "Golem de Cristal", 65, "blanca", 4),
 (19, "ruinas_del_gran_teatro", "ruinas", "Golem de las Ruinas", 66, "negra", 4), (20, "corazon_del_volcan", "volcan", "Golem del Volcán", 67, "blanca", 4),
 (21, "nubes_de_tormenta", "tormenta", "Golem de la Tormenta", 68, "negra", 5), (22, "valle_invernal", "invierno", "Golem de Invierno", 69, "blanca", 5),
 (23, "glaciar_gigante", "glaciar", "Golem del Glaciar", 70, "negra", 5), (24, "aurora_boreal", "aurora", "Golem de la Aurora", 71, "blanca", 5),
 (25, "la_montana_anciana", "montana", "Golem de la Montaña", 72, "blanca", 5)]
NOTAS = ["Do", "Do♯", "Re", "Re♯", "Mi", "Fa", "Fa♯", "Sol", "Sol♯", "La", "La♯", "Si"]
BLANCAS = [0, 2, 4, 5, 7, 9, 11]
ACTOS = {1: ("Alba", "#F4B183"), 2: ("Mediodía", "#F2D15A"), 3: ("Atardecer", "#E5754A"), 4: ("Noche", "#5B6CC0"), 5: ("Aurora", "#6FD3B5")}

RF = 60.0                 # radio del borde de juego (delantero)
DPHI = 6.4                # grados por tecla blanca
DECK, TB, TN = 0.4, 1.4, 2.7   # cubierta, cara superior de blancas y de negras
Zt = Zona("zona_teclado", "Zona · El Gran Teclado", "ZonaTecladoData")
def pol(r, phi): return (r*math.sin(math.radians(phi)), RF - r*math.cos(math.radians(phi)))
def pieza(nombre_, ancho, alto, largo, r, phi, y0, col, mat="Wood", **ex):
    """bloque radial: ancho tangencial, largo radial; apoyado en y0."""
    x, z = pol(r, phi)
    return Zt.part(nombre_, (ancho, alto, largo), (x, y0 + alto/2, z), col, mat, rot=(0, 180 - phi, 0), **ex)
def cho(r, ang_deg): return 2*r*math.sin(math.radians(ang_deg)/2)      # cuerda a radio r

def info(m):
    pc = (m - 48) % 12; octv = (m - 48)//12
    if pc in BLANCAS: return ("blanca", octv*7 + BLANCAS.index(pc))
    return ("negra", octv*7 + BLANCAS.index(pc - 1) + 0.5)
def fi(w): return (w - 7)*DPHI           # ángulo de la posición de blanca w (puede ser .5)

# golem: color de ojo (brillo de su tecla)
OJO = {}
for t in TECLAS:
    try: OJO[t[2]] = json.load(open(f"/workspace/mixing-line-v4/golems/modelo/golem_{t[2]}.json"))["paleta"]["ojo"]
    except Exception: OJO[t[2]] = "#F2D36A"

# ------------------------------------------------------------------ 1. cubierta en arco, zócalo delantero, trasera y cheeks
for w in range(15):
    phi = fi(w)
    for (r0, r1) in ((55.5, 68.0), (68.0, 81.4)):
        rc = (r0 + r1)/2
        pieza("Cubierta", cho(r1, DPHI) + 0.5, DECK, r1 - r0 + 0.2, rc, phi, 0.0, "T1" if w % 2 else "T2", grupo="Caja")
    # zócalo delantero (nameboard) con filete de latón
    pieza("Zocalo", cho(57.0, DPHI) + 0.05, 1.0, 1.4, 56.7, phi, 0.0, "NOG", grupo="Caja")
    pieza("Zocalo_Filete", cho(57.0, DPHI) - 0.2, 0.12, 0.5, 56.55, phi, 1.0, "LAT", "Metal", grupo="Caja")
    # trasera: panel de nogal con greca de latón + cornisa
    pieza("Trasera", cho(81.4, DPHI) + 0.1, 3.4, 1.8, 82.2, phi, 0.0, "NOG_MED", grupo="Caja")
    pieza("Trasera_Greca", cho(81.0, DPHI) - 1.4, 1.6, 0.3, 81.15, phi, 0.9, "T1", grupo="Caja")
    pieza("Trasera_Filete", cho(81.0, DPHI) - 1.2, 0.14, 0.34, 81.1, phi, 2.0, "LAT", "Metal", grupo="Caja")
    pieza("Cornisa", cho(83.0, DPHI) + 0.2, 0.5, 2.8, 82.4, phi, 3.4, "NOG_OSC", grupo="Caja")
for w in range(16):   # remates en las juntas de las blancas
    phi = fi(w - 0.5); x, z = pol(83.0, phi)
    Zt.bola("Remate", 0.8, (x, 4.4, z), "ORO", "Metal", grupo="Caja"); Zt.cil_v("Remate_Pie", 0.45, 0.6, (x, 4.0, z), "LAT", "Metal", grupo="Caja")
for sgn in (-1, 1):   # cheeks (costados) con voluta
    phi = sgn*(7.5*DPHI + 1.4)
    pieza("Costado", 3.2, 5.4, 27.0, 68.6, phi, 0.0, "NOG", grupo="Caja"); pieza("Costado_Tapa", 3.6, 0.4, 27.4, 68.6, phi, 5.4, "LAT", "Metal", grupo="Caja")
    pieza("Costado_Panel", 0.3, 3.2, 20.0, 69.6, phi + sgn*1.15, 1.0, "NOG_OSC", grupo="Caja")
    for j in range(2):
        x, z = pol(57.0 + j*1.2, phi); Zt.bola("Costado_Voluta", 2.4 - j*0.8, (x, 5.8 + j*0.6, z), "ORO", "Metal", grupo="Caja")

# ------------------------------------------------------------------ 2. las 25 teclas
ANCLA_GOLEM = {}
for (n, nivel, clave, gnom, midi, tecla, acto) in TECLAS:
    kind, w = info(midi); phi = fi(w); oj = OJO[clave]; nn = f"{n:02d}"
    oct_ = 3 + (midi - 48)//12; nota = NOTAS[(midi - 48) % 12] + str(oct_)
    base = dict(n=n, hunde=True)
    if kind == "blanca":
        ang = DPHI - 0.34
        for k, (r0, r1) in enumerate(((58.2, 68.2), (68.2, 78.4))):
            rc = (r0 + r1)/2
            pieza(f"Tecla_{nn}", cho(r1 if k else r0 + 3, ang) + (0.0 if k else 0.05), TB - DECK, r1 - r0 + (0.12 if k == 0 else 0.0), rc, phi, DECK,
                  "FIELTRO", "Fabric", rol="tecla", est=[dict(c="FIELTRO", m="Fabric"), dict(c="MARFIL", m="SmoothPlastic"), dict(c="MARFIL", m="SmoothPlastic")], grupo="Teclas", **base)
        pieza(f"Tecla_{nn}_Borde", cho(58.2, ang) + 0.05, 0.5, 0.5, 58.1, phi, TB - 0.62, "FIELTRO_O", "Fabric", rol="tecla",
              est=[dict(c="FIELTRO_O", m="Fabric"), dict(c="MARFIL2", m="SmoothPlastic"), dict(c="MARFIL2", m="SmoothPlastic")], grupo="Teclas", **base)
        top, rped, dped = TB, 72.6, 6.4
        # filete dorado (estado 2)
        pieza(f"Tecla_{nn}_Oro", cho(58.4, ang) - 0.3, 0.16, 0.34, 58.35, phi, TB, "ORO", "Metal", rol="oro", desde=2, grupo="Teclas", **base)
        # medallón-testigo (lámpara) en el borde delantero
        x, z = pol(60.6, phi)
        Zt.cil_v(f"Testigo_{nn}", 1.3, 0.16, (x, TB + 0.08, z), "FIELTRO_O", "Fabric", rol="testigo", est=[dict(c="FIELTRO_O", m="Fabric"), dict(c=oj, m="Neon"), dict(c="ORO2", m="Neon")], grupo="Teclas", **base)
        r_strip, w_strip = 63.4, cho(63.4, ang) - 0.1
    else:
        ang = 3.9
        pieza(f"Tecla_{nn}", cho(72.4, ang), TN - DECK, 12.0, 72.6, phi, DECK, "FIELTRO_OO", "Fabric", rol="tecla",
              est=[dict(c="FIELTRO_OO", m="Fabric"), dict(c="EBANO", m="SmoothPlastic"), dict(c="EBANO", m="SmoothPlastic")], grupo="Teclas", **base)
        pieza(f"Tecla_{nn}_Tapa", cho(72.4, ang) - 0.9, 0.12, 9.6, 73.2, phi, TN, "FIELTRO_O", "Fabric", rol="tecla",
              est=[dict(c="FIELTRO_O", m="Fabric"), dict(c="EBANO2", m="SmoothPlastic"), dict(c="EBANO2", m="SmoothPlastic")], grupo="Teclas", **base)
        pieza(f"Tecla_{nn}_Oro", 0.3, 0.16, 8.8, 73.2, phi, TN + 0.12, "ORO", "Metal", rol="oro", desde=2, grupo="Teclas", **base)
        x, z = pol(67.2, phi)
        Zt.cil_v(f"Testigo_{nn}", 1.0, 0.16, (x, TN + 0.08, z), "FIELTRO_O", "Fabric", rol="testigo", est=[dict(c="FIELTRO_O", m="Fabric"), dict(c=oj, m="Neon"), dict(c="ORO2", m="Neon")], grupo="Teclas", **base)
        top, rped, dped = TN + 0.12, 73.0, 3.9
        r_strip, w_strip = 69.0, cho(69.0, ang) - 0.5
    # pedestal (3 pisos) + aro de luz
    x, z = pol(rped, phi)
    Zt.cil_v(f"Pedestal_{nn}", dped, 0.5, (x, top + 0.25, z), "PIEDRA", "Slate", rol="pedestal", grupo="Pedestales", **base)
    Zt.cil_v(f"Pedestal_{nn}_Anillo", dped - 0.5, 0.2, (x, top + 0.6, z), "LAT", "Metal", rol="pedestal", grupo="Pedestales", **base)
    Zt.cil_v(f"Pedestal_{nn}_Plato", dped - 1.0, 0.1, (x, top + 0.75, z), "PIEDRA2", "Slate", rol="pedestal", grupo="Pedestales", **base)
    Zt.cil_v(f"Aro_{nn}", dped + 0.35, 0.1, (x, top + 0.07, z), "FIELTRO_OO", "Slate", rol="aro", grupo="Pedestales",
             est=[dict(c="FIELTRO_OO", m="Slate"), dict(c=oj, m="Neon"), dict(c="ORO2", m="Neon")], **base)
    ytop = top + 0.8
    ANCLA_GOLEM[clave] = (x, ytop, z)
    Zt.ancla(f"Golem_{clave}", (x, ytop, z), (0, ytop, RF), desc=f"pie del {gnom} sobre su tecla {n} ({nota}); mira al centro del arco")
    xf, zf = pol(61.5 if kind == "blanca" else 67.0, phi)
    Zt.ancla(f"Nota_{nn}", (xf, top + 0.3, zf), None, desc=f"tecla {n} · {nota} · para VFX y sonido (nota MIDI {midi})")
    # cinta de fieltro + sello de lacre (estado 0)
    xs, zs = pol(r_strip, phi)
    Zt.part(f"Cinta_{nn}", (w_strip, 0.14, 1.0), (xs, top + 0.07, zs), "FIELTRO_C", "Fabric", rot=(0, 180 - phi, 0), rol="sello", hasta=0, grupo="Sellos", **base)
    Zt.cil_v(f"Sello_{nn}", 1.9, 0.32, (xs, top + 0.3, zs), "TERC", "SmoothPlastic", rol="sello", hasta=0, grupo="Sellos", **base)
    Zt.bola(f"Sello_{nn}_Gota", 0.55, (xs + 0.9, top + 0.2, zs + 0.6), "TERC_OSC", "SmoothPlastic", rol="sello", hasta=0, grupo="Sellos", **base)
    Zt.bola(f"Sello_{nn}_Gota", 0.45, (xs - 0.8, top + 0.2, zs - 0.7), "TERC_OSC", "SmoothPlastic", rol="sello", hasta=0, grupo="Sellos", **base)
    # nota grabada en el lacre (cabeza + plica + corchete)
    Zt.bola(f"Sello_{nn}_Nota", 0.52, (xs - 0.2, top + 0.5, zs + 0.28), "TERC_OSC", "SmoothPlastic", rol="sello", hasta=0, grupo="Sellos", **base)
    Zt.part(f"Sello_{nn}_Plica", (0.1, 0.12, 0.8), (xs + 0.05, top + 0.5, zs - 0.12), "TERC_OSC", "SmoothPlastic", rol="sello", hasta=0, grupo="Sellos", **base)
    Zt.part(f"Sello_{nn}_Corchete", (0.3, 0.12, 0.14), (xs + 0.2, top + 0.5, zs - 0.5), "TERC_OSC", "SmoothPlastic", rol="sello", hasta=0, grupo="Sellos", **base)
    # estado 1: restos del lacre roto sobre la tecla
    for j, (dx, dz, tam) in enumerate(((0.7, 0.5, 0.45), (-0.8, -0.2, 0.38), (0.1, -0.9, 0.3))):
        Zt.part(f"Lacre_Roto_{nn}", (tam, 0.12, tam*1.2), (xs + dx, top + 0.06, zs + dz), "TERC_OSC", "SmoothPlastic", rot=(0, 25*j + 10, 0), rol="sello", desde=1, hasta=1, grupo="Sellos", **base)
    # estado 2: sello dorado (teclado-dorado)
    Zt.cil_v(f"SelloOro_{nn}", 1.9, 0.32, (xs, top + 0.3, zs), "ORO", "Metal", rol="sello_oro", desde=2, grupo="Sellos", **base)
    Zt.cil_v(f"SelloOro_{nn}_Aro", 2.2, 0.2, (xs, top + 0.2, zs), "ORO2", "Metal", rol="sello_oro", desde=2, grupo="Sellos", **base)
    Zt.bola(f"SelloOro_{nn}_Nota", 0.55, (xs - 0.2, top + 0.52, zs + 0.28), "ORO2", "Metal", rol="sello_oro", desde=2, grupo="Sellos", **base)
    Zt.part(f"SelloOro_{nn}_Plica", (0.1, 0.12, 0.8), (xs + 0.05, top + 0.52, zs - 0.12), "ORO2", "Metal", rol="sello_oro", desde=2, grupo="Sellos", **base)

# ------------------------------------------------------------------ 3. estandartes de los 5 actos (gris -> color del acto al completarlo) y candelabros
def centro_acto(a):
    ws = [info(t[4])[1] for t in TECLAS if t[6] == a]; return (min(ws) + max(ws))/2
for a in range(1, 6):
    phi = fi(centro_acto(a)); x, z = pol(84.2, phi); nom, col = ACTOS[a]
    Zt.cil_v(f"Mastil_{a}", 0.5, 13.0, (x, 6.5, z), "NOG_OSC", grupo="Estandartes", act=a)
    Zt.bola(f"Mastil_{a}_Remate", 1.0, (x, 13.3, z), "ORO", "Metal", grupo="Estandartes", act=a)
    Zt.cil_v(f"Mastil_{a}_Base", 1.8, 0.8, (x, 0.8, z), "LAT", "Metal", grupo="Estandartes", act=a)
    Zt.part(f"Mastil_{a}_Brazo", (6.2, 0.3, 0.3), (x, 12.6, z), "LAT", "Metal", rot=(0, 180 - phi + 90, 0), grupo="Estandartes", act=a)
    yaw = 180 - phi
    Zt.part(f"Estandarte_{a}", (5.2, 9.0, 0.14), (x, 8.0, z), "FIELTRO", "Fabric", rot=(0, yaw, 0), rol="estandarte", act=a,
            est=[dict(c="FIELTRO"), dict(c=col)], grupo="Estandartes")
    Zt.part(f"Estandarte_{a}_Banda", (5.2, 1.0, 0.2), (x, 4.3, z), "FIELTRO_O", "Fabric", rot=(0, yaw, 0), rol="estandarte", act=a, est=[dict(c="FIELTRO_O"), dict(c="ORO")], grupo="Estandartes")
    Zt.part(f"Estandarte_{a}_Pico", (3.6, 3.6, 0.14), (x, 2.6, z), "FIELTRO", "Fabric", rot=(0, yaw, 45), rol="estandarte", act=a, est=[dict(c="FIELTRO"), dict(c=col)], grupo="Estandartes")
    Zt.bola(f"Estandarte_{a}_Sol", 1.5, (x, 9.6, z), "FIELTRO_O", "Fabric", rol="estandarte", act=a, est=[dict(c="FIELTRO_O", m="Fabric"), dict(c="ORO2", m="Neon")], grupo="Estandartes")
    for dx in (-1.6, 0, 1.6):
        Zt.cil_v(f"Estandarte_{a}_Borla", 0.4, 0.8, (x + dx*1.2*math.cos(math.radians(phi)), 1.0, z - dx*1.2*math.sin(math.radians(phi))), "LAT", "Metal", grupo="Estandartes", act=a)
    Zt.ancla(f"Estandarte_Acto{a}", (x, 8.1, z), (0, 8.1, RF), desc=f"estandarte del acto {a} · {nom}")
for w in range(0, 15, 2):   # candeleros en la trasera
    phi = fi(w); x, z = pol(80.4, phi)
    Zt.part("Candelero_Brazo", (0.2, 0.2, 1.4), (x, 2.8, z + 0.0), "LAT", "Metal", rot=(0, 180 - phi, 0), grupo="Luces")
    Zt.bola("Candelero_Bombilla", 0.9, (x - math.sin(math.radians(phi))*0.8, 3.1, z + math.cos(math.radians(phi))*0.8), "BOMB", "Neon", grupo="Luces", luz=dict(tipo="PointLight", color="#FFC98A", brillo=0.7, rango=14))

# ------------------------------------------------------------------ 4. suelo de la plaza frente al teclado: alfombra de fieltro en arco + escalón corrido
for k in range(-10, 11):
    phi = k*4.6
    for q, (r_, L_) in enumerate(((41.0, 4.2), (45.1, 4.2), (49.2, 4.2), (53.0, 3.6))):
        pieza("Alfombra", cho(r_ + L_/2, 4.6) + 0.35, 0.1 + 0.02*((k + q) % 2), L_ + 0.2, r_ + L_/2 - 0.1, phi, 0.0, "FIELTRO" if (k + q) % 2 else "FIELTRO_C", "Fabric", grupo="Plaza")
    pieza("Alfombra_Borde", cho(54.6, 4.6) + 0.3, 0.16, 0.5, 54.6, phi, 0.0, "LAT", "Metal", grupo="Plaza")
for k in range(-12, 13):
    pieza("Escalon", cho(55.6, 4.4) + 0.2, 0.36, 1.3, 55.6, k*4.2, 0.0, "PIEDRA2", "Slate", grupo="Plaza")

# ------------------------------------------------------------------ 5. anclas: fila de golems / artesanos frente al teclado, cámaras, VFX
FILA = []
for i, (n, nivel, clave, gnom, midi, tecla, acto) in enumerate(TECLAS):
    fila, k = (0, i) if i < 13 else (1, i - 13)
    cnt = 13 if fila == 0 else 12; r = 44.0 if fila == 0 else 33.0
    phi = (k - (cnt - 1)/2)*(7.4 if fila == 0 else 7.9)
    x, z = pol(r, phi); FILA.append((clave, x, z))
    Zt.ancla(f"Fila_{n:02d}_{clave}", (x, DECK, z), (0, DECK, z - 40), desc=f"Los veinticinco: {gnom} en la fila frente al teclado (mira al teclado, -Z)")
for j in range(6):
    phi = (j - 2.5)*10.0; x, z = pol(23.0, phi)
    Zt.ancla(f"Artesano_{j+1}", (x, DECK, z), (0, DECK, -40), desc=f"artesano {j+1}/6 (C17: los 6 artesanos junto a los 25 golems)")
Zt.ancla("Camara_PG_Teclado", (0, 24, 78), (0, 1.5, -2), fov=62, desc="PG desde el centro del arco: la fila de 25 teclas")
Zt.ancla("Camara_Picado_Teclado", (0, 58, 40), (0, 1.5, -4), fov=52, desc="PICADO al Gran Teclado (25 teclas grises)")
p1, p2 = pol(52.5, fi(0)), pol(60.0, fi(0))
Zt.ancla("Camara_PP_Tecla_1", (p1[0], 4.8, p1[1]), (p2[0], 1.4, p2[1]), fov=38, desc="PP de la primera tecla que se hunde y suena (Do3)")
a0, a1 = pol(46, fi(-0.4)), pol(46, fi(14.4))
Zt.ancla("Camara_Dolly_Ini", (a0[0], 6.0, a0[1]), (pol(66, fi(3))[0], 3.5, pol(66, fi(3))[1]), fov=46, desc="DOLLY por la fila: inicio (lado grave)")
Zt.ancla("Camara_Dolly_Fin", (a1[0], 6.0, a1[1]), (pol(66, fi(11))[0], 3.5, pol(66, fi(11))[1]), fov=46, desc="DOLLY por la fila: final (lado agudo)")
Zt.ancla("Camara_Contra_Teclado", (0, 1.2, 24), (0, 14, -22), fov=60, desc="CONTRA desde el suelo: golems enormes sobre sus teclas")
Zt.ancla("Camara_Plaza_Niebla", (0, 16, 90), (0, 4, 0), fov=60, desc="PG de la plaza en niebla (final del Concertino del Alba)")
Zt.ancla("VFX_Niebla_Centro", (0, 3, 38), None, desc="centro de la niebla de fieltro (zona blanda sobre el teclado hasta que se cumpla su 'cuando')")
Zt.ancla("VFX_Confeti_L", (-60, 20, 14), (0, 3, 0), desc="cañón de confeti izquierdo (Los veinticinco)")
Zt.ancla("VFX_Confeti_R", (60, 20, 14), (0, 3, 0), desc="cañón de confeti derecho")
Zt.ancla("Centro_Arco", (0, 0, RF), None, desc="centro de curvatura del arco (donde va el Escenario en la composición)")

# metadatos para el módulo Lua y las pruebas
Zt.extra["teclas"] = [dict(n=n, nivel=nv, golem=c, nombre=g, midi=m, tecla=t, acto=a, nota=NOTAS[(m-48) % 12] + str(3 + (m-48)//12), brillo=OJO[c], ancla=f"Golem_{c}") for (n, nv, c, g, m, t, a) in TECLAS]
Zt.extra["arco"] = dict(radio=RF, paso=DPHI, centro=[0, 0, RF], hunde=0.45)
Zt.extra["actos"] = {a: dict(nombre=ACTOS[a][0], color=ACTOS[a][1]) for a in ACTOS}
if __name__ == "__main__":
    Zt.guardar(["-- Marco LOCAL: X derecha, Y arriba, +Z hacia el centro del arco (plaza). Origen = borde de juego de la tecla central; los golems miran al centro del arco.",
                "-- Part.est = estados {c = {color por estado}, t = {transparencia}, m = {material}} (teclas/testigos/aros/estandartes). desde/hasta = visible solo en ese rango de estado (sellos).",
                "-- Part.n = tecla 1..25 · Part.hunde = baja con la tecla · Part.act = acto 1..5 · rol = tecla | oro | testigo | pedestal | aro | sello | sello_oro | estandarte."])
