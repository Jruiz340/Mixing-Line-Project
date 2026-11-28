# Piezas PNG del UI de La Campanería (@2x, sin texto horneado). Identidad propia: BRONCE de campana + soga de cáñamo + nogal.
# CAMPANARIO del HUD (6 campanas: color + FORMA propia + nota), botón TAÑE (campana grande), anillo de próxima nota, barra de nota
# larga, medidor de ARMONÍA (frases = campanitas), disco de cuenta con forma de campana, retratos (humano / yo / autómata).
# Reutiliza del kit (Tambor/Comba): botones, sellos, cinta de resultados, separador, etiqueta de récord, cintas de aviso.
# Escribe ui/png + ui/png_index.json
import sys, os, json, math, importlib.util
sys.path.insert(0, "/workspace/mixing-line-v5/minijuegos-ritmo/1-tambor/_gen")
import ui_piezas as T
from ui_piezas import *
_sp = importlib.util.spec_from_file_location("ui_comba", "/workspace/mixing-line-v5/minijuegos-ritmo/2-comba/_gen/ui_piezas.py")
CB = importlib.util.module_from_spec(_sp); _sp.loader.exec_module(CB)
OUT = "/workspace/mixing-line-v5/minijuegos-ritmo/5-campanas/ui"
IDX = {}
T.OUT = OUT; T.IDX = IDX; CB.OUT = OUT; CB.IDX = IDX
reg = T.reg
CAMP = [("#B5533F", "circulo"), ("#D9893A", "triangulo"), ("#D8B040", "cuadrado"), ("#7FA06A", "rombo"), ("#5F8FB0", "hexagono"), ("#8C6BA8", "estrella")]

def campana_pts(cx, top, w, h):
    """silueta de campana: hombro redondo, cintura, falda abierta (lista de puntos, sentido horario)."""
    pts = []
    n = 24
    for k in range(n + 1):           # lado derecho de arriba a abajo
        t = k/n
        y = top + h*t
        half = w*(0.30 + 0.06*math.sin(t*math.pi*0.9) + 0.22*max(0, t - 0.55)**1.6/0.45**1.6)
        if t < 0.18: half = w*0.30*math.sqrt(max(t/0.18, 0.02))
        pts.append((cx + half, y))
    pts += [(cx + w*0.58, top + h*1.04), (cx - w*0.58, top + h*1.04)]
    for x, y in reversed(pts[:n + 1]): pts.append((2*cx - x, y))
    return pts

def forma_mask(W, H, forma, cx, cy, r):
    if forma == "circulo": return circ(W, H, cx, cy, r)
    if forma == "triangulo": return poly(W, H, [(cx, cy - r*1.1), (cx + r*1.05, cy + r*0.75), (cx - r*1.05, cy + r*0.75)])
    if forma == "cuadrado": return rrect_mask(W, H, (cx - r*0.85, cy - r*0.85, cx + r*0.85, cy + r*0.85), r*0.15)
    if forma == "rombo": return poly(W, H, [(cx, cy - r*1.15), (cx + r*0.95, cy), (cx, cy + r*1.15), (cx - r*0.95, cy)])
    if forma == "hexagono": return poly(W, H, [(cx + r*math.cos(a), cy + r*math.sin(a)) for a in [k*math.pi/3 for k in range(6)]])
    pts = []
    for k in range(10):
        a = -math.pi/2 + k*math.pi/5; rr = r*1.1 if k % 2 == 0 else r*0.48
        pts.append((cx + rr*math.cos(a), cy + rr*math.sin(a)))
    return poly(W, H, pts)

def glow(cv, W, H, m, col, s, a=0.9, k=1.7):
    cv.layer(np.clip(ndimage.gaussian_filter(m, s)*k, 0, 1), np.broadcast_to(hx(col), (H, W, 3)), a)

def soga_h(cv, W, H, x0, x1, yc, g, seed=0):
    m, col = CB.cuerda_mask_y_color(W, H, x0, x1, yc, g)
    cv.shadow(m, 2*SS, (0, 2*SS), 0.45); cv.layer(m, col)

# ================================================================= 1. paneles + cabecera
def panel(nombre, w, h, uso, **kw): CB.panel(nombre, w, h, uso, **kw)
def paneles():
    panel("panel_espera", 960, 560, "Tablón de espera: canción del día + las 6 campanas (quién toca cada una) + cuenta atrás. 9-slice.")
    panel("tarjeta_reglas", 900, 640, "Tarjeta '¿cómo se tañe?' (pergamino en nogal). 9-slice.", frame="madera_oscura", inner="pergamino", trim=None, border=22, r=26, pad=30, seed=5, studs=True)
    panel("resultado_tarjeta", 900, 840, "Tarjeta de resultados: pergamino enmarcado en nogal con filete de bronce. 9-slice.", inner="pergamino", seed=8)
    panel("placa_cancion", 540, 110, "Placa de la canción arriba al centro ('Repique de Boda · 100 bpm'). 9-slice.", frame="madera_premium", inner="madera_oscura", border=18, r=28, pad=26, seed=13, trim_w=4)
    panel("placa_valor", 300, 96, "Placa pequeña de valor (precisión, armonía, notas). 9-slice.", frame="madera_oscura", inner="madera_oscura", border=12, r=20, pad=20, seed=14, trim_w=3)
    panel("consejo_movil", 600, 80, "Tira de consejo ('toca TAÑE cuando la luz llegue a tu campana'). 9-slice.", frame="madera_oscura", inner="pergamino", trim=None, border=10, r=24, pad=20, seed=17)

def cabecera():
    W, H, P = 860*SS, 200*SS, 22*SS
    cv = Canvas(W, H); y0, y1 = P + 30*SS, H - P - 40*SS
    viga = rrect_mask(W, H, (P + 30*SS, y0, W - P - 30*SS, y1), 18*SS)
    cv.shadow(viga, 8*SS, (0, 8*SS), 0.55); cv.layer(viga, sh("madera_premium", viga, 6*SS, 2, 0.55))
    filo = np.clip(viga - rrect_mask(W, H, (P + 36*SS, y0 + 6*SS, W - P - 36*SS, y1 - 6*SS), 14*SS), 0, 1)
    cv.layer(filo, sh("laton", filo, 2*SS, 3, 0.9))
    for x in (P + 46*SS, W - P - 46*SS):           # dos campanitas colgando de los extremos
        b = poly(W, H, campana_pts(x, y1 - 30*SS, 52*SS, 62*SS)); cv.shadow(b, 4*SS, (0, 5*SS), 0.5); cv.layer(b, sh("laton", b, 6*SS, 5, 0.9))
        bd = circ(W, H, x, y1 + 40*SS, 8*SS); cv.layer(bd, sh("madera_oscura", bd, 3*SS, 6, 0.8))
    reg("cabecera_campaneria", cv.image(SS), "Cabecera = viga de nogal con filete de bronce y dos campanitas colgando. Título encima (rótulo crema). 9-slice horizontal.",
        "Slice", (220, 60, 640, 130), 22)
    W2, H2 = 200*SS, 40*SS; cv = Canvas(W2, H2); soga_h(cv, W2, H2, -10*SS, W2 + 10*SS, H2/2, 14*SS)
    reg("cinta_soga", cv.image(SS), "Soga de cáñamo horizontal (separador). ScaleType Tile, TileSize = (100, 20) a 1x.", "Tile")

# ================================================================= 2. campanario del HUD (6 campanas)
def campanas():
    S = 180*SS; c = S/2
    for i, (col, forma) in enumerate(CAMP, 1):
        for est in ("reposo", "toca", "mia"):
            cv = Canvas(S, S)
            if est == "toca": glow(cv, S, S, circ(S, S, c, c, 70*SS), col, 12*SS, 0.95, 1.9)
            if est == "mia":
                a = anillo(S, S, c, c + 6*SS, 74*SS, 82*SS); glow(cv, S, S, a, "#FFE2A0", 4*SS, 0.9, 1.4); cv.layer(a, sh("laton", a, 2*SS, 9, 1.0))
            b = poly(S, S, campana_pts(c, 30*SS, 100*SS, 100*SS)); cv.shadow(b, 4*SS, (0, 5*SS), 0.55)
            cv.layer(b, np.broadcast_to(hx(col), (S, S, 3))*bevel_shade(b, 10*SS, 0.6)[..., None]*(1.0 if est != "reposo" else 0.72))
            lab = rrect_mask(S, S, (c - 52*SS, 30*SS + 96*SS, c + 52*SS, 30*SS + 108*SS), 6*SS); cv.layer(lab, sh("laton", lab, 2*SS, 3, 1.0))
            asa = anillo(S, S, c, 26*SS, 8*SS, 14*SS); cv.layer(asa, sh("laton", asa, 2*SS, 4, 1.0))
            bd = circ(S, S, c, 30*SS + 118*SS, 11*SS); cv.shadow(bd, 2*SS, (0, 2*SS), 0.5); cv.layer(bd, sh("laton", bd, 4*SS, 5, 0.9))
            f = forma_mask(S, S, forma, c, 30*SS + 56*SS, 20*SS); cv.shadow(f, 2*SS, (0, 2*SS), 0.4); cv.layer(f, sh("pergamino", f, 3*SS, 6, 0.7))
            reg(f"campana_{i}_{est}", cv.image(SS), f"Campana {i} ({forma}) en el campanario del HUD — {est}. 'toca' = suena ahora; 'mia' = la mía (aro de bronce). Nota debajo (rótulo crema).", "Fit")
    # base del campanario: viga con 6 cuencos
    W, H, P = 1200*SS, 210*SS, 20*SS; cv = Canvas(W, H)
    viga = rrect_mask(W, H, (P, 40*SS, W - P, H - P - 10*SS), 40*SS); cv.shadow(viga, 8*SS, (0, 8*SS), 0.55); cv.layer(viga, sh("madera_premium", viga, 8*SS, 3, 0.55))
    fi = np.clip(viga - rrect_mask(W, H, (P + 8*SS, 48*SS, W - P - 8*SS, H - P - 18*SS), 34*SS), 0, 1); cv.layer(fi, sh("laton", fi, 2*SS, 4, 0.9))
    for k in range(6):
        x = P + 100*SS + k*(W - 2*P - 200*SS)/5
        h = circ(W, H, x, H/2 + 10*SS, 70*SS); cv.layer(h, sh("hueco", h, 3*SS, 5 + k, -0.5, inner_shadow(h, 8*SS, 0.7, (0, 4*SS))))
        r = anillo(W, H, x, H/2 + 10*SS, 68*SS, 74*SS); cv.layer(r, sh("laton", r, 2*SS, 7, 1.0))
    reg("campanario_base", cv.image(SS), "Viga del campanario del HUD con 6 cuencos (arriba al centro): una campana_i_* en cada cuenco, de Do a Do agudo.", "Fit")
    # anillo de próxima nota + destello
    S3 = 200*SS; c3 = S3/2; cv = Canvas(S3, S3); a = anillo(S3, S3, c3, c3, 78*SS, 88*SS)
    cv.layer(np.clip(ndimage.gaussian_filter(a, 2*SS)*1.3, 0, 1), np.broadcast_to(hx("#FFFFFF"), (S3, S3, 3)), 1.0)
    reg("proxima_anillo", cv.image(SS), "Anillo BLANCO que se cierra sobre el botón TAÑE / mi campana hacia el tiempo de mi próxima nota (ImageColor3 = color de mi campana; Size 2 -> 1 en LEAD tiempos).", "Fit")
    cv = Canvas(S3, S3); glow(cv, S3, S3, circ(S3, S3, c3, c3, 60*SS), "#FFE2A0", 14*SS, 0.95, 1.6)
    reg("tanido_destello", cv.image(SS), "Destello del tañido / del juicio (aditivo).", "Fit")

# ================================================================= 3. botón TAÑE, pulso, nota larga, armonía, progreso
def boton_tane():
    S = 320*SS; c = S/2
    for est in ("reposo", "pulsado", "aviso"):
        cv = Canvas(S, S)
        if est != "reposo": glow(cv, S, S, circ(S, S, c, c, 140*SS), "#FFD27A" if est == "pulsado" else "#FFFFFF", 14*SS, 0.9 if est == "pulsado" else 0.7, 1.6)
        dy = 5*SS if est == "pulsado" else 0
        m = circ(S, S, c, c + dy, 128*SS); cv.shadow(m, 3*SS if dy else 10*SS, (0, 3*SS if dy else 10*SS), 0.55); cv.layer(m, sh("madera_premium", m, 10*SS, 3, 0.55))
        a = anillo(S, S, c, c + dy, 112*SS, 128*SS); cv.layer(a, sh("laton", a, 5*SS, 4, 1.0))
        tachuelas(cv, S, S, c, c + dy, 120*SS, 16, 4*SS, 6)
        b = poly(S, S, campana_pts(c, c - 76*SS + dy, 132*SS, 130*SS)); cv.shadow(b, 4*SS, (0, 4*SS), 0.5); cv.layer(b, sh("laton", b, 12*SS, 7, 0.9))
        bd = circ(S, S, c, c + 70*SS + dy, 14*SS); cv.layer(bd, sh("madera_oscura", bd, 4*SS, 8, 0.8))
        reg(f"boton_tane_{est}", cv.image(SS), f"Botón grande TAÑE (campana de bronce en nogal) — {est}. Abajo al centro, FUERA de las esquinas libres. Rótulo 'TAÑE' debajo o encima. 'aviso' = halo en el tiempo de mi nota.", "Fit")

def pulso():
    S = 160*SS; c = S/2
    cv = Canvas(S, S); m = circ(S, S, c, c, 70*SS); cv.shadow(m, 4*SS, (0, 4*SS), 0.5); cv.layer(m, sh("madera_oscura", m, 6*SS, 1, 0.6))
    a = anillo(S, S, c, c, 58*SS, 70*SS); cv.layer(a, sh("laton", a, 4*SS, 2, 1.0))
    b = poly(S, S, campana_pts(c, c - 36*SS, 64*SS, 64*SS)); cv.layer(b, sh("laton", b, 5*SS, 3, 0.9))
    reg("pulso_campanita", cv.image(SS), "Medallón con campanita (late en cada tiempo; acento en el 1). Junto a la placa de canción.", "Fit")
    cv = Canvas(S, S); a = anillo(S, S, c, c, 46*SS, 54*SS); cv.layer(np.clip(ndimage.gaussian_filter(a, 2*SS)*1.3, 0, 1), np.broadcast_to(hx("#FFD890"), (S, S, 3)), 1.0)
    reg("pulso_aro", cv.image(SS), "Anillo que se cierra hacia el tiempo (Size 1.8 -> 1.0).", "Fit")

def barras():
    # nota larga (sostener): soga que se tensa
    W, H, P = 620*SS, 90*SS, 16*SS; cv = Canvas(W, H); cy = H/2
    caja = rrect_mask(W, H, (P, cy - 28*SS, W - P, cy + 28*SS), 28*SS); cv.shadow(caja, 5*SS, (0, 5*SS), 0.55); cv.layer(caja, sh("madera_oscura", caja, 5*SS, 3, 0.55))
    tubo = rrect_mask(W, H, (P + 14*SS, cy - 16*SS, W - P - 14*SS, cy + 16*SS), 16*SS); cv.layer(tubo, sh("hueco", tubo, 3*SS, 4, -0.4, inner_shadow(tubo, 6*SS, 0.7, (0, 4*SS))))
    marco = np.clip(rrect_mask(W, H, (P + 9*SS, cy - 21*SS, W - P - 9*SS, cy + 21*SS), 21*SS) - tubo, 0, 1); cv.layer(marco, sh("laton", marco, 3*SS, 5, 1.0))
    reg("sostener_marco", cv.image(SS), "Barra de NOTA LARGA (aparece sobre el botón TAÑE mientras se mantiene). Relleno = sostener_relleno.", "Fit")
    RW, RH = W - 2*P - 28*SS, 32*SS; cv = Canvas(RW, RH); soga_h(cv, RW, RH, 0, RW, RH/2, 22*SS)
    reg("sostener_relleno", cv.image(SS), "Relleno de la nota larga: soga de cáñamo (ancho = fracción mantenida). Tile horizontal o Stretch.", "Stretch")
    # armonía: barra de bronce + 12 campanitas (frases)
    W, H, P = 900*SS, 130*SS, 22*SS; cv = Canvas(W, H); cy = H/2
    caja = rrect_mask(W, H, (P, cy - 40*SS, W - P, cy + 40*SS), 40*SS); cv.shadow(caja, 6*SS, (0, 6*SS), 0.55); cv.layer(caja, sh("madera_premium", caja, 6*SS, 3, 0.55))
    med = circ(W, H, P + 52*SS, cy, 48*SS); cv.shadow(med, 5*SS, (0, 5*SS), 0.5); cv.layer(med, sh("laton", med, 8*SS, 9, 0.9))
    hue = circ(W, H, P + 52*SS, cy, 36*SS); cv.layer(hue, sh("madera_oscura", hue, 4*SS, 10, 0.5))
    tubo = rrect_mask(W, H, (P + 110*SS, cy - 22*SS, W - P - 26*SS, cy + 22*SS), 22*SS); cv.layer(tubo, sh("hueco", tubo, 4*SS, 4, -0.4, inner_shadow(tubo, 8*SS, 0.7, (0, 5*SS))))
    marco = np.clip(rrect_mask(W, H, (P + 104*SS, cy - 28*SS, W - P - 20*SS, cy + 28*SS), 28*SS) - tubo, 0, 1); cv.layer(marco, sh("laton", marco, 4*SS, 5, 1.0))
    reg("armonia_marco", cv.image(SS), "Medidor de ARMONÍA (frases perfectas / total): tubo de bronce en nogal + medallón para el icono 'campana_mayor'. Relleno = armonia_relleno; encima, una campanita por frase.", "Fit")
    RW, RH = W - 2*P - 136*SS, 44*SS; cv = Canvas(RW, RH); m = rrect_mask(RW, RH, (0, 0, RW - 1, RH - 1), 22*SS)
    x = np.linspace(0, 1, RW)[None, :, None]
    col = np.where(x < 0.5, hx("#7A4A22")*(1 - x*2) + hx("#C08A48")*(x*2), hx("#C08A48")*(2 - x*2) + hx("#FFE2A0")*(x*2 - 1))
    y = np.linspace(0, 1, RH)[:, None, None]; col = col*(0.75 + 0.45*np.exp(-((y - 0.32)/0.2)**2))
    cv.layer(m, np.broadcast_to(col, (RH, RW, 3)))
    reg("armonia_relleno", cv.image(SS), "Relleno del medidor de armonía (bronce -> oro). Frame con ClipsDescendants, ancho = armonía 0..1.", "Stretch")
    S2 = 64*SS; c2 = S2/2
    for est in ("pendiente", "perfecta", "rota"):
        cv = Canvas(S2, S2)
        if est == "perfecta": glow(cv, S2, S2, circ(S2, S2, c2, c2, 24*SS), "#FFD890", 5*SS, 0.8, 1.6)
        b = poly(S2, S2, campana_pts(c2, 10*SS, 34*SS, 36*SS)); cv.shadow(b, 2*SS, (0, 2*SS), 0.5)
        cv.layer(b, sh({"pendiente": "hueco", "perfecta": "laton", "rota": "pizarra"}[est], b, 3*SS, 3, -0.3 if est == "pendiente" else 1.0))
        if est == "rota":
            d = Image.new("L", (S2, S2), 0); dr = ImageDraw.Draw(d)
            dr.line([(c2 - 2*SS, 14*SS), (c2 + 5*SS, 26*SS), (c2 - 4*SS, 36*SS), (c2 + 3*SS, 46*SS)], fill=255, width=int(3*SS))
            cv.layer(np.asarray(d, float)/255*b, np.broadcast_to(hx("#1C1714"), (S2, S2, 3)), 0.9)
        reg(f"frase_{est}", cv.image(SS), f"Campanita de frase ({est}). Una por frase en fila sobre el medidor de armonía; 'rota' lleva grieta (no sólo color).", "Fit")
    # progreso: soga con nudo que avanza
    W, H = 900*SS, 50*SS; cv = Canvas(W, H); soga_h(cv, W, H, 20*SS, W - 20*SS, H/2, 16*SS)
    reg("progreso_soga", cv.image(SS), "Barra de progreso de la canción: soga de cáñamo. El 'progreso_badajo' avanza encima (X = progreso).", "Fit")
    S = 60*SS; cv = Canvas(S, S); n = circ(S, S, S/2, S/2, 18*SS); cv.shadow(n, 2*SS, (0, 2*SS), 0.5); cv.layer(n, sh("laton", n, 6*SS, 2, 0.9))
    reg("progreso_badajo", cv.image(SS), "Badajo de bronce que marca el progreso.", "Fit")

# ================================================================= 4. cuenta, retratos, espera, teclas, avisos
def cuenta():
    S = 480*SS; c = S/2; cv = Canvas(S, S)
    b = poly(S, S, campana_pts(c, 40*SS, 340*SS, 360*SS)); cv.shadow(b, 12*SS, (0, 12*SS), 0.55); cv.layer(b, sh("laton", b, 16*SS, 3, 0.85))
    i = poly(S, S, campana_pts(c, 66*SS, 290*SS, 314*SS)); cv.layer(i, sh("pergamino", i, 10*SS, 5, 0.4, inner_shadow(i, 12*SS, 0.5, (0, 6*SS))))
    lab = rrect_mask(S, S, (c - 170*SS, 40*SS + 350*SS, c + 170*SS, 40*SS + 372*SS), 10*SS); cv.layer(lab, sh("laton", lab, 4*SS, 6, 1.0))
    reg("cuenta_campana", cv.image(SS), "Disco de cuenta con forma de campana ('din, don, din, ¡YA!': número encima, rótulo tinta, ~45% del alto).", "Fit")

def destello():
    S2 = 400*SS; c2 = S2/2; cv2 = Canvas(S2, S2); rayos = np.zeros((S2, S2))
    for k in range(16):
        a = k*math.pi/8; rayos = np.maximum(rayos, poly(S2, S2, [(c2, c2), (c2 + 200*SS*math.cos(a - 0.09), c2 + 200*SS*math.sin(a - 0.09)), (c2 + 200*SS*math.cos(a + 0.09), c2 + 200*SS*math.sin(a + 0.09))]))
    yy, xx = np.mgrid[0:S2, 0:S2]; fade = np.clip(1 - np.hypot(xx - c2, yy - c2)/(200*SS), 0, 1)
    cv2.layer(ndimage.gaussian_filter(rayos, 3*SS)*fade, np.broadcast_to(hx("#FFE2A0"), (S2, S2, 3)), 0.8)
    reg("cuenta_destello", cv2.image(SS), "Rayos de bronce detrás de la campana de la cuenta (aditivo; gira despacio).", "Fit")

def retratos():
    S = 150*SS; c = S/2
    for est in ("libre", "humano", "yo", "automata"):
        cv = Canvas(S, S)
        if est == "yo": glow(cv, S, S, circ(S, S, c, c, 64*SS), "#FFD27A", 7*SS, 0.9, 1.8)
        m = circ(S, S, c, c, 58*SS); cv.shadow(m, 4*SS, (0, 4*SS), 0.5)
        cv.layer(m, sh("laton" if est in ("humano", "yo") else ("pizarra" if est == "libre" else "cobre"), m, 4*SS, 3, 0.9))
        i = circ(S, S, c, c, 48*SS); cv.layer(i, sh("pergamino" if est != "libre" else "madera_oscura", i, 4*SS, 4, -0.3, inner_shadow(i, 6*SS, 0.5, (0, 3*SS))))
        if est == "automata":   # engranaje dentro (sin retrato)
            d = Image.new("L", (S, S), 0); dr = ImageDraw.Draw(d)
            for k in range(8):
                a = k*math.pi/4; dr.polygon([(c + 30*SS*math.cos(a - 0.22), c + 30*SS*math.sin(a - 0.22)), (c + 40*SS*math.cos(a - 0.14), c + 40*SS*math.sin(a - 0.14)),
                                             (c + 40*SS*math.cos(a + 0.14), c + 40*SS*math.sin(a + 0.14)), (c + 30*SS*math.cos(a + 0.22), c + 30*SS*math.sin(a + 0.22))], fill=255)
            dr.ellipse((c - 31*SS, c - 31*SS, c + 31*SS, c + 31*SS), fill=255); dr.ellipse((c - 12*SS, c - 12*SS, c + 12*SS, c + 12*SS), fill=0)
            cv.layer(np.asarray(d, float)/255*i, np.broadcast_to(hx("#9A7440"), (S, S, 3)), 0.95)
        if est == "libre":
            d = Image.new("L", (S, S), 0); dr = ImageDraw.Draw(d)
            dr.ellipse((c - 26*SS, c - 26*SS, c + 26*SS, c + 26*SS), outline=255, width=int(5*SS))
            cv.layer(np.asarray(d, float)/255*i, np.broadcast_to(hx("#B8A47E"), (S, S, 3)), 0.7)
        reg(f"retrato_{est}", cv.image(SS), f"Retrato de campanero ({est}). humano/yo: avatar del jugador (ViewportFrame/Thumbnail) dentro; automata: engranaje; libre: círculo vacío ('pisa el círculo').", "Fit")

def teclas():
    S = 84*SS; cv = Canvas(S, S); m = rrect_mask(S, S, (6*SS, 6*SS, S - 6*SS, S - 10*SS), 16*SS); cv.shadow(m, 3*SS, (0, 4*SS), 0.55)
    cv.layer(m, sh("madera_oscura", m, 5*SS, 3, 0.5)); t = rrect_mask(S, S, (13*SS, 10*SS, S - 13*SS, S - 20*SS), 12*SS); cv.layer(t, sh("pergamino", t, 6*SS, 4, 0.5))
    reg("tecla", cv.image(SS), "Tecla cuadrada (rótulo tinta encima). Sólo escritorio.", "Fit")
    W, H = 300*SS, 84*SS; cv = Canvas(W, H); m = rrect_mask(W, H, (6*SS, 6*SS, W - 6*SS, H - 10*SS), 16*SS); cv.shadow(m, 3*SS, (0, 4*SS), 0.55)
    cv.layer(m, sh("madera_oscura", m, 5*SS, 3, 0.5)); t = rrect_mask(W, H, (13*SS, 10*SS, W - 13*SS, H - 20*SS), 12*SS); cv.layer(t, sh("pergamino", t, 6*SS, 4, 0.5))
    reg("tecla_espacio", cv.image(SS), "Tecla ESPACIO larga (rótulo 'ESPACIO' encima). Sólo escritorio.", "Fit")

def avisos():
    CB.avisos()
    ren = {"aviso_silencio": ("aviso_fallo", "Cinta de lacre '¡A DESTIEMPO!' / '¡FRASE ROTA!'. Texto encima (rótulo crema). Anim: sacudida."),
           "aviso_doble": ("aviso_perfecto", "Cinta de bronce '¡PERFECTO!' / '¡FRASE PERFECTA!'. Texto encima (rótulo tinta). Anim: caer + rebote."),
           "silencio_borde": ("fallo_borde", "Viñeta roja suave al fallar (ImageTransparency 0.5 -> 1 en 0,4 s). SliceScale 1.")}
    for a, (b, uso) in ren.items():
        os.replace(f"{OUT}/png/{a}.png", f"{OUT}/png/{b}.png")
        d = IDX.pop(a); d["archivo"] = f"png/{b}.png"; d["uso"] = uso; IDX[b] = d

# ================================================================= 5. iconos (blancos)
def ic_automata(dr, k, S):
    dr.rounded_rectangle((40*k, 44*k, 88*k, 96*k), radius=int(10*k), fill=255); dr.ellipse((44*k, 8*k, 84*k, 48*k), fill=255)
    dr.ellipse((54*k, 22*k, 62*k, 30*k), fill=0); dr.ellipse((66*k, 22*k, 74*k, 30*k), fill=0)
    dr.rectangle((46*k, 96*k, 58*k, 122*k), fill=255); dr.rectangle((70*k, 96*k, 82*k, 122*k), fill=255)
    dr.rectangle((88*k, 64*k, 116*k, 72*k), fill=255); dr.ellipse((106*k, 54*k, 124*k, 82*k), outline=255, width=int(6*k))
def ic_soga(dr, k, S):
    dr.line([(64*k, 6*k), (64*k, 84*k)], fill=255, width=int(10*k))
    dr.ellipse((44*k, 80*k, 84*k, 120*k), outline=255, width=int(10*k))
def ic_campana_mayor(dr, k, S):
    CB.ic_campana(dr, k, S)
    for x0, y0, x1, y1 in ((10, 40, 0, 30), (118, 40, 128, 30), (6, 66, -4, 66), (122, 66, 132, 66)):
        dr.line([(x0*k, y0*k), (x1*k, y1*k)], fill=255, width=int(6*k))
def ic_carta(dr, k, S):
    dr.rectangle((14*k, 30*k, 114*k, 100*k), fill=255); dr.line([(14*k, 30*k), (64*k, 72*k), (114*k, 30*k)], fill=0, width=int(6*k))
def ic_horno(dr, k, S):
    dr.rounded_rectangle((18*k, 30*k, 110*k, 118*k), radius=int(12*k), fill=255); dr.rectangle((84*k, 4*k, 100*k, 34*k), fill=255)
    dr.pieslice((40*k, 60*k, 88*k, 124*k), 180, 360, fill=0); dr.rectangle((40*k, 92*k, 88*k, 108*k), fill=0)
def iconos():
    base = dict(solo=T.ic_solo, corona=T.ic_corona, cerrar=T.ic_cerrar, salir=T.ic_salir, reglas=T.ic_reglas, reloj=T.ic_reloj,
                estrella=T.ic_estrella, metronomo=T.ic_metronomo, nota=T.ic_nota)
    nuevos = dict(campana=CB.ic_campana, campana_mayor=ic_campana_mayor, automata=ic_automata, soga=ic_soga, carta=ic_carta, horno=ic_horno,
                  grupo=CB.ic_grupo)
    for n, f in list(base.items()) + list(nuevos.items()): T.icono(n, f)

if __name__ == "__main__":
    import shutil
    if os.path.isdir(f"{OUT}/png"): shutil.rmtree(f"{OUT}/png")
    os.makedirs(f"{OUT}/png/iconos", exist_ok=True)
    paneles(); cabecera(); T.botones(); campanas(); boton_tane(); pulso(); barras(); cuenta(); destello(); retratos(); teclas(); avisos()
    T.sellos(); T.cinta_resultado(); T.separador(); T.etiqueta_record(); iconos()
    json.dump(IDX, open(f"{OUT}/png_index.json", "w"), indent=1, ensure_ascii=False)
    print(len(IDX), "piezas")
