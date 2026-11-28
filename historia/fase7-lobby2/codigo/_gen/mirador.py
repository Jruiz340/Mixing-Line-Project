# Zona 3D «Mirador del Calderón» (Lobby 2): la cima de la Torre del Ritmo. Plataforma gris (estado 0-1) -> mirador (desde el Acto II cerrado) -> Barlovento y su faro (Acto V).
# Marco LOCAL: origen = centro de la cara superior de la plataforma (y = 0); +Z = hacia la plaza (sur); el Calderón queda al norte (-Z) y arriba.
# Estado global = actos completos 0..5. «siempre» = visible aunque la zona esté cerrada (torre, plataforma vieja hasta el estado 1, antena, cartel desde el 1).
# Lista vientos[n=1..5] = capítulos del Acto V (tormenta, invierno, glaciar, aurora, montaña): banderola apagada/encendida.
import math, numpy as np
from lib2 import *
Zi = Zona("zona_mirador", "Zona · Mirador del Calderón", "ZonaMiradorData")
G = "Mirador"
def P_(nm, size, pos, col, mat="Wood", **ex): return Zi.part(nm, size, pos, col, mat, **ex)
TEJA, CREMA = "#9C5A3C", "#E9DFC8"
# ------------------------------------------------------------------ 1. torre (siempre)
P_("Torre_Fuste", (14, 34, 14), (0, -18.6, 0), "FIELTRO_O", "Slate", grupo="Torre", siempre=True, est=E6("FIELTRO_O", "PIEDRA", "PIEDRA", "PIEDRA2", "PIEDRA2", "PIEDRA"))
for k in range(8):
    P_("Torre_Cinta", (14.6, 0.5, 14.6), (0, -4 - k*4.2, 0), "FIELTRO_OO", "Slate", grupo="Torre", siempre=True, est=E6("FIELTRO_OO", "LAT", "LAT", "LAT", "LAT", "ORO"))
for sx in (-1, 1):
    for sz in (-1, 1):
        P_("Torre_Contrafuerte", (1.6, 34, 1.6), (sx*7.4, -18.6, sz*7.4), "FIELTRO_OO", "Slate", grupo="Torre", siempre=True, est=E6("FIELTRO_OO", "PIEDRA2"))
for k in range(5):
    for sz, rt in ((7.05, 0), (-7.05, 0)):
        P_("Torre_Aspillera", (0.7, 2.2, 0.2), (-3 + (k % 3)*3, -9 - k*4.8, sz), "EBANO", "Slate", grupo="Torre", siempre=True)
P_("Plataforma_Losa", (20, 1.2, 20), (0, -0.6, 0), "FIELTRO_OO", "Slate", grupo="Torre", siempre=True, est=E6("FIELTRO_OO", "PIEDRA2", "PIEDRA2"))
P_("Plataforma_Cornisa", (22, 0.5, 22), (0, -1.5, 0), "FIELTRO_O", "Slate", grupo="Torre", siempre=True, est=E6("FIELTRO_O", "PIEDRA", "LAT", "LAT"))
for i in range(20):                                  # modillones bajo la cornisa
    t = -9.5 + i
    for sx, sz, r in ((t, 10.7, 0), (t, -10.7, 0)): P_("Modillon", (0.6, 0.9, 0.7), (sx, -2.2, sz), "FIELTRO_OO", "Slate", grupo="Torre", siempre=True)
    for sx, sz in ((10.7, t), (-10.7, t)): P_("Modillon", (0.7, 0.9, 0.6), (sx, -2.2, sz), "FIELTRO_OO", "Slate", grupo="Torre", siempre=True)
# ------------------------------------------------------------------ 2. plataforma vieja (estados 0-1) y mirador (desde el 2)
P_("Suelo_Viejo", (19.4, 0.12, 19.4), (0, 0.06, 0), "FIELTRO_O", "Slate", grupo="Plataforma", siempre=True, hasta=1)
for sx in (-9.4, 9.4):
    for sz in (-9.4, 9.4): P_("Poste_Viejo", (1.2, 0.35, 0.35), (sx, 0.6, sz), "HIERRO", "Metal", grupo="Plataforma", siempre=True, hasta=1, shape="Cylinder", rot=(0, 0, 90))
for sd in (-9.4, 9.4):
    P_("Baranda_Vieja", (18.8, 0.14, 0.14), (0, 1.0, sd), "HIERRO", "Metal", grupo="Plataforma", siempre=True, hasta=1)
    P_("Baranda_Vieja", (0.14, 0.14, 18.8), (sd, 1.0, 0), "HIERRO", "Metal", grupo="Plataforma", siempre=True, hasta=1)
for i in range(14):                                  # tablas del mirador
    P_("Suelo_Tabla", (19.4, 0.16, 1.36), (0, 0.08, -9.0 + i*1.385), "CLARA" if i % 2 else "MIEL", "Wood", grupo="Plataforma", desde=2)
P_("Rosa_Anillo", (0.07, 9.0, 9.0), (0, 0.19, 0), "LAT", "Metal", grupo="Plataforma", desde=2, shape="Cylinder", rot=(0, 0, 90))
P_("Rosa_Centro", (0.09, 7.8, 7.8), (0, 0.17, 0), "NOG_MED", "Wood", grupo="Plataforma", desde=2, shape="Cylinder", rot=(0, 0, 90))
for a in range(4):
    P_("Rosa_Aguja", (0.06, 0.5, 9.0), (0, 0.22, 0), "LAT", "Metal", grupo="Plataforma", desde=2, rot=(0, a*45, 0))
P_("Rosa_Norte", (0.08, 1.2, 1.4), (0, 0.24, -5.0), "ORO", "Metal", grupo="Plataforma", desde=2)
# balaustrada de latón
for s in range(4):
    yaw = s*90; ux, uz = math.sin(math.radians(yaw)), math.cos(math.radians(yaw))      # normal de cada lado
    tx, tz = uz, -ux
    for k in range(13):
        t = -9.0 + k*1.5
        P_("Balaustre", (1.5, 0.3, 0.3), (ux*9.4 + tx*t, 0.95, uz*9.4 + tz*t), "LAT", "Metal", grupo="Balaustrada", desde=2, shape="Cylinder", rot=(0, 0, 90))
    P_("Pasamanos", (19.0, 0.4, 0.5), (ux*9.4, 1.85, uz*9.4), "NOG", "Wood", grupo="Balaustrada", desde=2, rot=(0, yaw, 0))
    P_("Zocalo_Baranda", (19.0, 0.35, 0.5), (ux*9.4, 0.3, uz*9.4), "NOG_MED", "Wood", grupo="Balaustrada", desde=2, rot=(0, yaw, 0))
for sx in (-1, 1):
    for sz in (-1, 1):
        P_("Pilar_Esquina", (2.2, 0.7, 0.7), (sx*9.4, 1.1, sz*9.4), "NOG_OSC", "Wood", grupo="Balaustrada", desde=2)
        Zi.bola("Pilar_Remate", 0.9, (sx*9.4, 2.4, sz*9.4), "LAT2", "Metal", grupo="Balaustrada", desde=2)
# telescopio hacia el Calderón
v = np.array([0.0, 40.0, -100.0]); v /= np.linalg.norm(v)
TP = np.array([3.4, 3.2, 2.0])
def mat_dir(d):
    x = d/np.linalg.norm(d); z = np.cross(x, [0, 1, 0]); z /= np.linalg.norm(z); y = np.cross(z, x); return np.array([x, y, z]).T
Mt = mat_dir(v)
for k, a in enumerate((0, 120, 240)):
    ox, oz = 1.1*math.sin(math.radians(a)), 1.1*math.cos(math.radians(a))
    Zi.cil_m("Tripode_Pata", 0.22, 3.8, (TP[0] + ox*0.5, 1.6, TP[2] + oz*0.5), mat_dir(np.array([ox*0.5, 3.0, oz*0.5])) @ R(0, 0, 0), "NOG_MED", "Wood", grupo="Telescopio", desde=2) if False else None
    Zi.caja_m("Tripode_Pata", (0.24, 3.4, 0.24), (TP[0] + ox*0.55, 1.55, TP[2] + oz*0.55), R(0, a, 0) @ R(math.degrees(math.atan2(1.1, 3.0))*0 + 0, 0, 0), "NOG_MED", "Wood", grupo="Telescopio", desde=2) if False else None
    P_("Tripode_Pata", (3.4, 0.24, 0.24), (TP[0] + ox*0.55, 1.6, TP[2] + oz*0.55), "NOG_MED", "Wood", grupo="Telescopio", desde=2, shape="Cylinder", rot=(0, 0, 90))
Zi.bola("Tripode_Rotula", 0.7, tuple(TP), "LAT", "Metal", grupo="Telescopio", desde=2)
Zi.cil_m("Telescopio_Tubo", 0.9, 4.6, tuple(TP + v*2.0), Mt, "LAT2", "Metal", grupo="Telescopio", desde=2, rol="telescopio")
Zi.cil_m("Telescopio_Boca", 1.15, 0.5, tuple(TP + v*4.45), Mt, "LAT", "Metal", grupo="Telescopio", desde=2, rol="telescopio")
Zi.cil_m("Telescopio_Lente", 0.8, 0.1, tuple(TP + v*4.72), Mt, "#BFE3F2", "Glass", grupo="Telescopio", desde=2, rol="telescopio")
Zi.cil_m("Telescopio_Ocular", 0.5, 1.0, tuple(TP - v*0.7), Mt, "NOG_OSC", "Metal", grupo="Telescopio", desde=2, rol="telescopio")
# bancos de piedra
for sx in (-1, 1):
    P_("Banco_Asiento", (1.6, 0.4, 4.2), (sx*7.6, 0.6, 3.6), "NOG", "Wood", grupo="Bancos", desde=2)
    P_("Banco_Respaldo", (0.3, 1.2, 4.2), (sx*8.2, 1.4, 3.6), "NOG", "Wood", grupo="Bancos", desde=2)
    for dz in (-1.7, 1.7): P_("Banco_Pata", (0.3, 0.5, 0.3), (sx*7.6, 0.25, 3.6 + dz), "HIERRO", "Metal", grupo="Bancos", desde=2)
# escala del Calderón: 6 muescas (una por estado; se encienden hasta el estado actual)
for i in range(6):
    a = -75 + i*30; x, z = pol(6.6, a + 180)           # semicírculo hacia el sur
    P_("Escala_Muesca", (0.4, 0.1, 1.6), (x, 0.22, z), "FIELTRO_C", "Fabric", grupo="Escala", desde=2, rot=(0, a + 180, 0),
       est=E6(*[("FIELTRO_C", "Fabric") if j < i else ("ORO2", "Neon") for j in range(6)]))
# escotilla de bajada con escalerilla
P_("Escotilla_Marco", (3.0, 0.2, 3.0), (-5.0, 0.12, 5.2), "NOG_OSC", "Wood", grupo="Plataforma", siempre=True)
P_("Escotilla_Hueco", (2.4, 0.22, 2.4), (-5.0, 0.13, 5.2), "EBANO", "Slate", grupo="Plataforma", siempre=True)
P_("Escotilla_Tapa", (2.6, 0.2, 2.6), (-5.0, 1.2, 3.6), "NOG", "Wood", grupo="Plataforma", siempre=True, rot=(-80, 0, 0))
for sx in (-0.8, 0.8): P_("Escalera_Larguero", (0.2, 3.0, 0.2), (-5.0 + sx, -0.8, 5.2), "NOG_MED", "Wood", grupo="Plataforma", siempre=True)
for i in range(4): P_("Escalera_Peldano", (1.6, 0.18, 0.18), (-5.0, 0.6 - i*0.7, 5.2), "NOG_MED", "Wood", grupo="Plataforma", siempre=True, shape="Cylinder", rot=(0, 0, 90)) if False else P_("Escalera_Peldano", (1.6, 0.18, 0.18), (-5.0, 0.6 - i*0.7, 5.2), "NOG_MED", "Wood", grupo="Plataforma", siempre=True)
# ------------------------------------------------------------------ 3. antena (Primer Pulso) y cartel de la Página 1
AX, AZ = -7.0, -7.0
P_("Antena_Base", (1.4, 1.8, 1.8), (AX, 0.7, AZ), "HIERRO", "Metal", grupo="Antena", siempre=True, shape="Cylinder", rot=(0, 0, 90))
P_("Antena_Mastil", (26, 0.7, 0.7), (AX, 14.0, AZ), "HIERRO", "Metal", grupo="Antena", siempre=True, shape="Cylinder", rot=(0, 0, 90))
for i, (h, d) in enumerate(((6, 5.0), (11, 4.0), (16, 3.2), (21, 2.4))):
    P_("Antena_Anillo", (0.16, d, d), (AX, h, AZ), "LAT", "Metal", grupo="Antena", siempre=True, shape="Cylinder", rot=(0, 0, 90), est=E6("FIELTRO_O", "LAT", "LAT", "LAT", "LAT", "ORO"))
Zi.bola("Antena_Punta", 1.5, (AX, 27.2, AZ), "FIELTRO_C", "Fabric", grupo="Antena", siempre=True, est=E6(("FIELTRO_C", "Fabric"), ("ORO2", "Neon")), luz=dict(tipo="PointLight", color="#FFE2A8", brillo=1.2, rango=26, desde=1))
P_("Cartel_Tabla", (2.2, 2.8, 0.1), (AX, 3.0, AZ - 0.95), "PERG", "Fabric", grupo="Antena", siempre=True, desde=1)
for k in range(5): P_("Cartel_Linea", (1.5 - (k % 2)*0.5, 0.12, 0.05), (AX, 3.9 - k*0.45, AZ - 1.03), "EBANO", "SmoothPlastic", grupo="Antena", siempre=True, desde=1)
P_("Cartel_Cinta", (0.6, 0.18, 0.12), (AX + 0.8, 4.35, AZ - 0.98), "PERG2", "Fabric", grupo="Antena", siempre=True, desde=1)
# ------------------------------------------------------------------ 4. Barlovento (desde el estado 4): veleta, manga de viento, farolito, mesa de vientos
VX, VZ = 6.8, -6.6
P_("Veleta_Mastil", (10.0, 0.3, 0.3), (VX, 5.0, VZ), "HIERRO", "Metal", grupo="Veleta", desde=4, shape="Cylinder", rot=(0, 0, 90))
Zi.bola("Veleta_Rotula", 0.7, (VX, 10.1, VZ), "LAT", "Metal", grupo="Veleta", desde=4)
P_("Veleta_Flecha", (0.18, 0.18, 3.6), (VX, 10.6, VZ), "LAT2", "Metal", grupo="Veleta", desde=4, rol="veleta")
for sx in (-1, 1): P_("Veleta_Punta", (0.14, 0.14, 0.9), (VX + sx*0.28, 10.6, VZ - 1.55), "LAT2", "Metal", grupo="Veleta", desde=4, rol="veleta", rot=(0, sx*-35, 0))
for sx in (-1, 1): P_("Veleta_Cola", (0.12, 0.9, 0.9), (VX, 10.6 + sx*0.3, VZ + 1.7), "LAT", "Metal", grupo="Veleta", desde=4, rol="veleta", rot=(sx*20, 0, 0))
for dirv, nm in ((0, "N"), (90, "E"), (180, "S"), (270, "O")):
    x, z = pol(1.4, dirv + 180*0); P_("Veleta_Cruz", (1.6, 0.12, 0.12), (VX + x*0.7, 7.6, VZ + z*0.7), "LAT", "Metal", grupo="Veleta", desde=4, rot=(0, dirv, 0))
# manga de viento: 5 aros troncocónicos (rol manga, n = 1..5) que flamean con Logica.manga
MX, MZ_ = -6.8, -6.8
P_("Manga_Mastil", (7.0, 0.26, 0.26), (MX, 3.5, MZ_ + 0.0), "NOG_MED", "Wood", grupo="Manga", desde=4, shape="Cylinder", rot=(0, 0, 90)) if False else None
for i in range(5):
    d = 1.9 - i*0.28
    P_("Manga_Aro", (0.8, d, d), (MX + 0.2, 7.2, MZ_ + 1.2 + i*0.95), TEJA if False else (TEJA if i % 2 == 0 else CREMA), "Fabric", grupo="Manga", desde=4, shape="Cylinder", rot=(0, 90, 0), rol="manga", n=i + 1)
P_("Manga_Boca", (0.3, 2.2, 2.2), (MX + 0.2, 7.2, MZ_ + 0.55), "LAT", "Metal", grupo="Manga", desde=4, shape="Cylinder", rot=(0, 90, 0))
P_("Manga_Mastil", (7.6, 0.28, 0.28), (MX + 0.2, 3.8, MZ_), "NOG_MED", "Wood", grupo="Manga", desde=4, shape="Cylinder", rot=(0, 0, 90))
# farolito-barómetro colgado de un bastón de rama
P_("Baston", (6.0, 0.26, 0.26), (-0.8, 3.0, -8.0), "NOG", "Wood", grupo="Barlovento", desde=4, shape="Cylinder", rot=(0, 0, 90))
P_("Baston_Gancho", (0.8, 0.2, 0.2), (-0.4, 6.0, -8.0), "NOG", "Wood", grupo="Barlovento", desde=4)
P_("Farolito_Cuerpo", (0.9, 0.7, 0.7), (0.2, 5.0, -8.0), "FIELTRO_O", "Fabric", grupo="Barlovento", desde=4, shape="Cylinder", rot=(0, 0, 90),
   est=E6(None, None, None, None, ("FIELTRO_O", "Fabric"), ("BOMB", "Neon")), luz=dict(tipo="PointLight", color="#FFC98A", brillo=1.0, rango=18, desde=5))
P_("Farolito_Tapa", (0.2, 0.9, 0.9), (0.2, 5.5, -8.0), "LAT", "Metal", grupo="Barlovento", desde=4, shape="Cylinder", rot=(0, 0, 90))
P_("Barometro_Esfera", (0.16, 1.1, 1.1), (-0.8, 4.4, -7.8), "MARFIL", "SmoothPlastic", grupo="Barlovento", desde=4, shape="Cylinder", rot=(0, 90, 0))
P_("Barometro_Aguja", (0.04, 0.7, 0.06), (-0.8, 4.4, -7.7), "EBANO", "SmoothPlastic", grupo="Barlovento", desde=4, rot=(0, 0, 35))
# banco y mesa de vientos
P_("Taburete", (0.5, 1.2, 1.2), (3.6, 0.6, -4.0), "NOG", "Wood", grupo="Barlovento", desde=4, shape="Cylinder", rot=(0, 0, 90))
P_("Mesa_Vientos", (0.25, 3.0, 3.0), (6.0, 1.4, -2.2), "NOG_MED", "Wood", grupo="Barlovento", desde=4, shape="Cylinder", rot=(0, 0, 90))
P_("Mesa_Pata", (1.2, 0.5, 0.5), (6.0, 0.7, -2.2), "NOG_OSC", "Wood", grupo="Barlovento", desde=4, shape="Cylinder", rot=(0, 0, 90))
P_("Mapa_Vientos", (0.04, 2.4, 2.4), (6.0, 1.56, -2.2), "PERG", "Fabric", grupo="Barlovento", desde=4, shape="Cylinder", rot=(0, 0, 90))
for a in range(8): P_("Mapa_Flecha", (0.04, 0.1, 1.9), (6.0, 1.6, -2.2), TEJA if a % 2 == 0 else "EBANO", "SmoothPlastic", grupo="Barlovento", desde=4, rot=(0, a*22.5, 0))
P_("Termo", (0.7, 0.45, 0.45), (6.9, 1.9, -2.9), "LAT", "Metal", grupo="Barlovento", desde=4, shape="Cylinder", rot=(0, 0, 90))
# ------------------------------------------------------------------ 5. banderolas del Acto V (lista vientos n=1..5) y lámpara del Faro (estado 5)
BAN = ["#7F8FB8", "#CFE6F2", "#7FD3E0", "#6FD3B5", "#E8E0D0"]
for i in range(5):
    x = -7.2 + i*3.6; z = 8.9
    P_("Banderola_Asta", (4.6, 0.2, 0.2), (x, 2.7, z), "NOG_OSC", "Wood", grupo="Banderolas", desde=2, shape="Cylinder", rot=(0, 0, 90))
    for k in range(4):
        w = 1.8 - k*0.4
        P_("Banderola", (w, 0.42, 0.06), (x + w/2 + 0.12, 4.5 - k*0.0 - k*0.42, z), "FIELTRO_C", "Fabric", grupo="Banderolas", lista="vientos", n=i + 1, est=E2(("FIELTRO_C", "Fabric"), (BAN[i], "Fabric")))
    Zi.bola("Banderola_Remate", 0.4, (x, 5.2, z), "LAT", "Metal", grupo="Banderolas", desde=2)
FX, FZ = 0.0, -8.0
P_("Faro_Base", (3.4, 2.4, 2.4), (FX + 3.0, 1.2, FZ - 1.6), "PIEDRA2", "Slate", grupo="Faro", desde=4, shape="Cylinder", rot=(0, 0, 90)) if False else None
P_("Faro_Zocalo", (3.2, 2.6, 2.6), (3.2, 1.6, -9.0), "PIEDRA2", "Slate", grupo="Faro", desde=4, shape="Cylinder", rot=(0, 0, 90))
P_("Faro_Fuste", (2.2, 1.8, 1.8), (3.2, 4.1, -9.0), "MARFIL2", "Slate", grupo="Faro", desde=4, shape="Cylinder", rot=(0, 0, 90))
P_("Faro_Balcon", (0.3, 2.8, 2.8), (3.2, 5.3, -9.0), "LAT", "Metal", grupo="Faro", desde=4, shape="Cylinder", rot=(0, 0, 90))
P_("Faro_Linterna", (1.5, 1.4, 1.4), (3.2, 6.2, -9.0), "FIELTRO_C", "Glass", grupo="Faro", desde=4, shape="Cylinder", rot=(0, 0, 90),
   est=E6(None, None, None, None, ("FIELTRO_C", "Glass"), ("ORO2", "Neon")), luz=dict(tipo="PointLight", color="#FFE2A8", brillo=1.4, rango=34, desde=5))
P_("Faro_Techo", (0.9, 1.9, 1.9), (3.2, 7.4, -9.0), "NOG_OSC", "Metal", grupo="Faro", desde=4, shape="Cylinder", rot=(0, 0, 90))
Zi.bola("Faro_Remate", 0.5, (3.2, 8.1, -9.0), "LAT2", "Metal", grupo="Faro", desde=4)
# ------------------------------------------------------------------ 6. anclas
Zi.ancla("Punto_Subida", (-5.0, 0.15, 5.2), (-5.0, 0.15, -2), desc="sale de la escotilla: Lucero aparece aquí al subir la Torre")
Zi.ancla("PuntoNPC_Lucero_Llegada", (-5.0, 0.15, 3.2), (0, 3.2, -30), desc="Lucero llega a la plataforma y mira al Calderón")
Zi.ancla("PuntoNPC_Barlovento", (5.0, 0.15, -4.6), (0, 8, -40), desc="Barlovento de pie junto a la veleta, mirando al norte (estado 4+)")
Zi.ancla("PuntoNPC_Barlovento_Banco", (3.6, 1.2, -4.0), (0, 8, -40), desc="Barlovento sentado en el taburete")
Zi.ancla("Telescopio_Ojo", tuple(TP - v*1.3), tuple(TP + v*30), fov=30, desc="ojo del telescopio (POV hacia el Calderón)")
Zi.ancla("Mira_Calderon", tuple(TP), (0, 40, -100), desc="dirección al Calderón (escala 1.0 a 100 studs al norte; la composición lo orienta)")
Zi.ancla("Veleta", (VX, 10.6, VZ), desc="eje de la veleta (Mirador.viento gira el grupo rol veleta)")
Zi.ancla("Manga_Origen", (MX + 0.2, 7.2, MZ_ + 0.55), desc="boca de la manga de viento")
Zi.ancla("Antena_Punta", (AX, 27.2, AZ), desc="punta de la antena: el Primer Pulso")
Zi.ancla("Cartel_Pagina1", (AX, 3.0, AZ - 1.1), (AX, 3.0, AZ - 8), desc="cartel de la Página 1 «Gran Función de Despedida»")
Zi.ancla("Faro_Lampara", (3.2, 6.2, -9.0), desc="lámpara del Faro de los Vientos (estado 5)")
for i in range(5): Zi.ancla(f"Banderola_{i+1}", (-7.2 + i*3.6, 4.5, 8.9), desc=f"banderola {i+1}: capítulo {21 + i} del Acto V")
Zi.ancla("Camara_PG_Mirador", (30, 11, 28), (0, 3, -2), fov=60, desc="PG del mirador desde el sureste")
Zi.ancla("Camara_Picado_Torre", (0, 70, 20), (0, -8, 0), fov=50, desc="picado sobre la torre")
Zi.ancla("Camara_PM_Barlovento", (1.0, 2.7, 1.2), (5.0, 2.7, -4.6), fov=42, desc="PM de Barlovento")
Zi.ancla("Camara_POV_Telescopio", tuple(TP - v*1.3), tuple(TP + v*30), fov=30, desc="POV del telescopio: el Calderón crece o se encoge")
Zi.ancla("Camara_Contra_Mirador", (0, -26, 46), (0, 3, 0), fov=58, desc="CONTRA desde abajo: la torre y la plataforma")
Zi.ancla("Camara_Cartel", (AX + 2.6, 3.2, AZ + 3.0), (AX, 3.1, AZ - 1.0), fov=40, desc="PP del cartel de la Página 1")
Zi.ancla("Camara_Dolly_Ini", (-14, 4, 14), (0, 4, 0), fov=50, desc="dolly alrededor del mirador: inicio")
Zi.ancla("Camara_Dolly_Fin", (14, 4, 14), (0, 4, 0), fov=50, desc="dolly alrededor del mirador: fin")
Zi.ancla("VFX_Viento_Origen", (0, 3, 14), (0, 3, -14), desc="de aquí sopla el viento del Sur")
Zi.ancla("VFX_Pulso_Antena", (AX, 27.2, AZ), desc="onda del Primer Pulso")
Zi.ancla("VFX_Confeti_L", (-8, 4, -2), desc="confeti izquierdo")
Zi.ancla("VFX_Confeti_R", (8, 4, -2), desc="confeti derecho")
Zi.extra["vientos"] = [dict(n=i + 1, nivel=n, golem=g) for i, (n, g) in enumerate((("nubes_de_tormenta", "tormenta"), ("valle_invernal", "invierno"), ("glaciar_gigante", "glaciar"), ("aurora_boreal", "aurora"), ("la_montana_anciana", "montana")))]
Zi.extra["abre"] = "zona_mirador"
Zi.extra["escalas"] = [1, 0.8, 0.6, 0.4, 0.25, 0]
Zi.extra["telescopio"] = dict(pos=[round(float(x), 3) for x in TP], dir=[round(float(x), 4) for x in v])
Zi.guardar(["-- Marco LOCAL: origen = centro de la cara superior de la plataforma, +Z sur, el Calderón al norte (-Z). Estado global = StoryData.actosCompletos; la zona se abre con StoryData.desbloqueados.zona_mirador.",
            "-- Part.siempre = visible aunque la zona esté cerrada (torre, plataforma vieja hasta el estado 1, antena, cartel). rol veleta/manga: animables con Mirador.viento. lista vientos n = capítulos 21..25."])
