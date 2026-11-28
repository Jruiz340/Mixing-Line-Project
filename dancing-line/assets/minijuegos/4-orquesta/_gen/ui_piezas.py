# Piezas PNG del UI de La Orquesta del Granero (@2x, sin texto horneado). Identidad propia: PENTAGRAMA de latón, ROSA de las
# 4 secciones (flecha + color + forma propia por sección), OVACIÓMETRO de palmas, medallón de ARMONÍA, disco de cuenta con batuta,
# ranuras de músico (elegido / libre / bloqueado). Reutiliza del kit (Tambor/Comba): botones, sellos, cinta de resultados, separador,
# etiqueta de récord, destello, cintas de aviso. Escribe ui/png + ui/png_index.json
import sys, os, json, math, importlib.util
sys.path.insert(0, "/workspace/mixing-line-v5/minijuegos-ritmo/1-tambor/_gen")
import ui_piezas as T
from ui_piezas import *
_sp = importlib.util.spec_from_file_location("ui_comba", "/workspace/mixing-line-v5/minijuegos-ritmo/2-comba/_gen/ui_piezas.py")
CB = importlib.util.module_from_spec(_sp); _sp.loader.exec_module(CB)
OUT = "/workspace/mixing-line-v5/minijuegos-ritmo/4-orquesta/ui"
IDX = {}
T.OUT = OUT; T.IDX = IDX; CB.OUT = OUT; CB.IDX = IDX
reg = T.reg
SEC = {"izq": "#7FA06A", "arr": "#E0A63C", "der": "#6F8FB0", "aba": "#C4675A"}
ANG = {"izq": math.pi, "arr": -math.pi/2, "der": 0.0, "aba": math.pi/2}

def pentagrama(cv, W, H, x0, x1, yc, alto, seed=0):
    """5 líneas de latón con dos clavijas en los extremos."""
    for k in range(5):
        y = yc - alto/2 + alto*k/4
        r = rrect_mask(W, H, (x0, y - alto*0.035, x1, y + alto*0.035), alto*0.03)
        cv.shadow(r, 1.5*SS, (0, 1.5*SS), 0.45); cv.layer(r, sh("laton", r, 1.2*SS, seed + k, 1.0))
    for x in (x0, x1):
        b = rrect_mask(W, H, (x - alto*0.06, yc - alto*0.56, x + alto*0.06, yc + alto*0.56), alto*0.04)
        cv.layer(b, sh("laton", b, 2*SS, seed + 7, 1.0))

def flecha_pts(c, ang, r0, r1, ancho):
    """chevrón macizo apuntando en 'ang' (la punta en r1)."""
    ux, uy = math.cos(ang), math.sin(ang); vx, vy = -uy, ux
    P = lambda a, b: (c[0] + ux*a + vx*b, c[1] + uy*a + vy*b)
    return [P(r1, 0), P(r0, ancho), P(r0 + (r1 - r0)*0.38, 0), P(r0, -ancho)]

# ================================================================= 1. paneles
def panel(nombre, w, h, uso, **kw): CB.panel(nombre, w, h, uso, **kw)
def paneles():
    panel("panel_atril", 960, 820, "Panel de nogal con filete de latón (menú del atril: pieza del día + 4 secciones + músicos). 9-slice.")
    panel("tarjeta_reglas", 900, 640, "Tarjeta de 'cómo se dirige' (pergamino, nogal). 9-slice.", frame="madera_oscura", inner="pergamino", trim=None, border=22, r=26, pad=30, seed=5, studs=True)
    panel("resultado_tarjeta", 900, 840, "Tarjeta de resultados: pergamino enmarcado en nogal. 9-slice.", inner="pergamino", seed=8)
    panel("placa_pieza", 520, 110, "Placa de la pieza arriba al centro ('Polca del Pajar · 104 bpm'). 9-slice.", frame="madera_premium", inner="madera_oscura", border=18, r=28, pad=26, seed=13, trim_w=4)
    panel("placa_valor", 300, 96, "Placa pequeña de valor (puntos, cadena, director). 9-slice.", frame="madera_oscura", inner="madera_oscura", border=12, r=20, pad=20, seed=14, trim_w=3)
    panel("placa_seccion", 420, 150, "Fila de sección en el menú (flecha + animal + nombre). 9-slice.", frame="madera_oscura", inner="madera_media", border=14, r=22, pad=22, seed=15, trim_w=3)
    panel("consejo_movil", 600, 80, "Tira de consejo abajo al centro ('desliza hacia la sección que avisa'). 9-slice.", frame="madera_oscura", inner="pergamino", trim=None, border=10, r=24, pad=20, seed=17)

def cabecera():
    W, H, P = 860*SS, 180*SS, 22*SS
    cv = Canvas(W, H); y0, y1 = P + 16*SS, H - P - 16*SS
    viga = rrect_mask(W, H, (P + 30*SS, y0, W - P - 30*SS, y1), 20*SS)
    cv.shadow(viga, 8*SS, (0, 8*SS), 0.55); cv.layer(viga, sh("madera_premium", viga, 6*SS, 2, 0.55))
    filo = np.clip(viga - rrect_mask(W, H, (P + 36*SS, y0 + 6*SS, W - P - 36*SS, y1 - 6*SS), 16*SS), 0, 1)
    cv.layer(filo, sh("laton", filo, 2*SS, 3, 0.9))
    for x, col in ((P + 34*SS, "#E0A63C"), (W - P - 34*SS, "#E0A63C")):   # dos farolillos encendidos
        s = circ(W, H, x, H/2, 40*SS); cv.shadow(s, 5*SS, (0, 5*SS), 0.5); cv.layer(s, sh("madera_oscura", s, 8*SS, 5, 0.6))
        a = anillo(W, H, x, H/2, 30*SS, 38*SS); cv.layer(a, sh("laton", a, 3*SS, 6, 1.0))
        g = ndimage.gaussian_filter(circ(W, H, x, H/2, 20*SS), 6*SS); cv.layer(np.clip(g*1.8, 0, 1), np.broadcast_to(hx("#FFD890"), (H, W, 3)), 0.95)
    reg("cabecera_orquesta", cv.image(SS), "Cabecera = viga de nogal con filete de latón y dos farolillos. Título encima (rótulo crema). 9-slice horizontal.",
        "Slice", (220, 60, 640, 120), 22)
    W2, H2 = 200*SS, 44*SS; cv = Canvas(W2, H2); pentagrama(cv, W2, H2, -10*SS, W2 + 10*SS, H2/2, 30*SS, 2)
    reg("cinta_pentagrama", cv.image(SS), "Pentagrama de latón horizontal (separador). ScaleType Tile, TileSize = (100, 22) a 1x.", "Tile")

# ================================================================= 2. rosa de secciones (HUD del director)
def rosa():
    S = 420*SS; c = (S/2, S/2); cv = Canvas(S, S)
    m = circ(S, S, c[0], c[1], 170*SS); cv.shadow(m, 10*SS, (0, 10*SS), 0.55); cv.layer(m, sh("madera_premium", m, 10*SS, 3, 0.55))
    a = anillo(S, S, c[0], c[1], 158*SS, 170*SS); cv.layer(a, sh("laton", a, 4*SS, 4, 1.0))
    i = circ(S, S, c[0], c[1], 150*SS); cv.layer(i, sh("madera_oscura", i, 6*SS, 5, -0.3, inner_shadow(i, 10*SS, 0.55, (0, 5*SS))))
    for n, ang in ANG.items():   # cuencos donde encajan las flechas
        x, y = c[0] + 100*SS*math.cos(ang), c[1] + 100*SS*math.sin(ang)
        h = circ(S, S, x, y, 48*SS); cv.layer(h, sh("hueco", h, 3*SS, 6, -0.5, inner_shadow(h, 6*SS, 0.7, (0, 3*SS))))
        r = anillo(S, S, x, y, 46*SS, 52*SS); cv.layer(r, sh("laton", r, 2*SS, 7, 1.0))
    b = circ(S, S, c[0], c[1], 44*SS); cv.shadow(b, 4*SS, (0, 4*SS), 0.5); cv.layer(b, sh("laton", b, 8*SS, 8, 0.9))
    bi = circ(S, S, c[0], c[1], 32*SS); cv.layer(bi, sh("cera", bi, 6*SS, 9, 0.5))
    reg("rosa_base", cv.image(SS), "Rosa de las 4 secciones (abajo al centro, ENTRE las esquinas libres). 4 cuencos: izq/arr/der/aba. Botón central = pulso (batuta).", "Fit")
    # flechas: una por sección con su forma propia (accesibilidad: color + forma + posición)
    S2 = 120*SS; c2 = (S2/2, S2/2)
    for n, col in SEC.items():
        for est in ("reposo", "aviso"):
            cv = Canvas(S2, S2)
            if est == "aviso":
                g = ndimage.gaussian_filter(circ(S2, S2, c2[0], c2[1], 50*SS), 8*SS); cv.layer(np.clip(g*1.8, 0, 1), np.broadcast_to(hx(col), (S2, S2, 3)), 0.9)
            base = circ(S2, S2, c2[0], c2[1], 42*SS); cv.shadow(base, 3*SS, (0, 3*SS), 0.5)
            cv.layer(base, np.broadcast_to(hx(col), (S2, S2, 3))*bevel_shade(base, 6*SS, 0.7 if est == "aviso" else 0.35)[..., None]*(1.0 if est == "aviso" else 0.62))
            fl = poly(S2, S2, flecha_pts(c2, ANG[n], -22*SS, 30*SS, 24*SS)); cv.shadow(fl, 2*SS, (0, 2*SS), 0.5)
            cv.layer(fl, sh("pergamino", fl, 4*SS, 3, 0.8)*(1.0 if est == "aviso" else 0.8))
            # marca de forma en la base de la flecha: izq = barra, arr = punto, der = doble barra, aba = rombo
            ux, uy = math.cos(ANG[n]), math.sin(ANG[n]); bx, by = c2[0] - ux*28*SS, c2[1] - uy*28*SS
            if n == "izq": mk = rrect_mask(S2, S2, (bx - 3*SS, by - 10*SS, bx + 3*SS, by + 10*SS), 2*SS)
            elif n == "arr": mk = circ(S2, S2, bx, by, 5*SS)
            elif n == "der": mk = np.clip(rrect_mask(S2, S2, (bx - 7*SS, by - 9*SS, bx - 2*SS, by + 9*SS), 2*SS) + rrect_mask(S2, S2, (bx + 2*SS, by - 9*SS, bx + 7*SS, by + 9*SS), 2*SS), 0, 1)
            else: mk = poly(S2, S2, [(bx, by - 7*SS), (bx + 7*SS, by), (bx, by + 7*SS), (bx - 7*SS, by)])
            cv.layer(mk, np.broadcast_to(hx("#3A281B"), (S2, S2, 3)), 0.8)
            reg(f"flecha_{n}_{est}", cv.image(SS), f"Flecha de la sección {n} ({est}). Encaja en su cuenco de rosa_base; es también botón táctil. 'aviso' = se enciende UN tiempo antes de la entrada.", "Fit")
    # anillo de aviso (se cierra hacia el tiempo de la entrada)
    S3 = 160*SS; c3 = S3/2; cv = Canvas(S3, S3); a = anillo(S3, S3, c3, c3, 60*SS, 68*SS)
    cv.layer(ndimage.gaussian_filter(a, 2*SS)*1.3, np.broadcast_to(hx("#FFFFFF"), (S3, S3, 3)), 1.0)
    reg("aviso_anillo", cv.image(SS), "Anillo BLANCO que se cierra sobre la flecha que avisa (ImageColor3 = color de la sección; Size 1.8 -> 1.0 en un tiempo).", "Fit")
    cv = Canvas(S3, S3); g = ndimage.gaussian_filter(circ(S3, S3, c3, c3, 52*SS), 10*SS); cv.layer(np.clip(g*1.6, 0, 1), np.broadcast_to(hx("#FFE2A0"), (S3, S3, 3)), 0.95)
    reg("pulso_destello", cv.image(SS), "Destello del tiempo / del juicio sobre la flecha (aditivo).", "Fit")
    # zona de deslizamiento (pista visual en móvil)
    W, H = 512, 512; yy, xx = np.mgrid[0:H, 0:W].astype(float); d = np.hypot(xx - W/2, yy - H/2)/(W/2)
    im = np.zeros((H, W, 4), np.uint8); im[..., 0] = 255; im[..., 1] = 226; im[..., 2] = 160; im[..., 3] = (np.clip(1 - d, 0, 1)**2*110).astype(np.uint8)
    Image.fromarray(im, "RGBA").save(f"{OUT}/png/desliz_brillo.png")
    IDX["desliz_brillo"] = dict(archivo="png/desliz_brillo.png", w=W, h=H, uso="Halo suave donde empieza el dedo al deslizar (móvil). Se desvanece en 0,3 s.", ScaleType="Stretch", pad=0)

# ================================================================= 3. batuta / pulso, armonía, ovación, progreso
def pulso():
    S = 160*SS; c = S/2
    cv = Canvas(S, S); m = circ(S, S, c, c, 70*SS); cv.shadow(m, 4*SS, (0, 4*SS), 0.5); cv.layer(m, sh("madera_oscura", m, 6*SS, 1, 0.6))
    a = anillo(S, S, c, c, 58*SS, 70*SS); cv.layer(a, sh("laton", a, 4*SS, 2, 1.0))
    bt = poly(S, S, [(c - 40*SS, c + 34*SS), (c + 36*SS, c - 38*SS), (c + 40*SS, c - 34*SS), (c - 34*SS, c + 40*SS)]); cv.layer(bt, sh("pergamino", bt, 2*SS, 3, 0.9))
    mg = circ(S, S, c - 36*SS, c + 36*SS, 9*SS); cv.layer(mg, sh("madera_premium", mg, 4*SS, 4, 0.8))
    reg("batuta_pulso", cv.image(SS), "Medallón con batuta (late en cada tiempo; acento en el 1). Arriba al centro bajo la placa de pieza.", "Fit")
    cv = Canvas(S, S); a = anillo(S, S, c, c, 46*SS, 54*SS); cv.layer(ndimage.gaussian_filter(a, 2*SS)*1.3, np.broadcast_to(hx("#FFD890"), (S, S, 3)), 1.0)
    reg("pulso_aro", cv.image(SS), "Anillo que se cierra hacia el tiempo (Size 1.8 -> 1.0).", "Fit")

def armonia():
    S = 260*SS; c = S/2; cv = Canvas(S, S)
    m = circ(S, S, c, c, 110*SS); cv.shadow(m, 6*SS, (0, 6*SS), 0.55); cv.layer(m, sh("laton", m, 10*SS, 3, 0.9))
    i = circ(S, S, c, c, 90*SS); cv.layer(i, sh("madera_oscura", i, 8*SS, 4, -0.3, inner_shadow(i, 8*SS, 0.5, (0, 4*SS))))
    tachuelas(cv, S, S, c, c, 100*SS, 16, 4*SS, 5)
    reg("armonia_medallon", cv.image(SS), "Medallón de ARMONÍA (cadena de entradas: número encima, rótulo crema). Debajo, 4 notas = niveles x1,25..x2.", "Fit")
    S2 = 64*SS; c2 = S2/2
    for on in (False, True):
        cv = Canvas(S2, S2)
        if on:
            g = ndimage.gaussian_filter(circ(S2, S2, c2, c2, 26*SS), 5*SS); cv.layer(np.clip(g*1.6, 0, 1), np.broadcast_to(hx("#FFD890"), (S2, S2, 3)), 0.8)
        cab = ellipse_mask(S2, S2, (c2 - 18*SS, c2 + 4*SS, c2 + 4*SS, c2 + 20*SS)); pl = rrect_mask(S2, S2, (c2 + 0*SS, c2 - 22*SS, c2 + 5*SS, c2 + 12*SS), 2*SS)
        fl = poly(S2, S2, [(c2 + 3*SS, c2 - 22*SS), (c2 + 18*SS, c2 - 12*SS), (c2 + 16*SS, c2 - 6*SS), (c2 + 3*SS, c2 - 14*SS)])
        nota = np.clip(cab + pl + fl, 0, 1); cv.shadow(nota, 2*SS, (0, 2*SS), 0.5)
        cv.layer(nota, sh("laton" if on else "hueco", nota, 3*SS, 3, 1.0 if on else -0.3))
        reg(f"armonia_nota_{'on' if on else 'off'}", cv.image(SS), f"Nota de nivel de armonía ({'alcanzado' if on else 'pendiente'}). 4 en fila bajo el medallón.", "Fit")

def ovacion():
    W, H, P = 900*SS, 140*SS, 22*SS; cv = Canvas(W, H); cy = H/2
    caja = rrect_mask(W, H, (P, cy - 42*SS, W - P, cy + 42*SS), 42*SS)
    cv.shadow(caja, 6*SS, (0, 6*SS), 0.55); cv.layer(caja, sh("madera_premium", caja, 6*SS, 3, 0.55))
    tubo = rrect_mask(W, H, (P + 110*SS, cy - 24*SS, W - P - 30*SS, cy + 24*SS), 24*SS)
    cv.layer(tubo, sh("hueco", tubo, 4*SS, 4, -0.4, inner_shadow(tubo, 8*SS, 0.7, (0, 5*SS))))
    marco = np.clip(rrect_mask(W, H, (P + 104*SS, cy - 30*SS, W - P - 24*SS, cy + 30*SS), 30*SS) - tubo, 0, 1)
    cv.layer(marco, sh("laton", marco, 4*SS, 5, 1.0))
    for k in range(1, 5):
        x = P + 110*SS + (W - 2*P - 140*SS)*k/5
        mm = rrect_mask(W, H, (x - 3*SS, cy - 28*SS, x + 3*SS, cy + 28*SS), 2*SS); cv.layer(mm, sh("laton", mm, 2*SS, 6 + k, 1.0))
    med = circ(W, H, P + 54*SS, cy, 50*SS); cv.shadow(med, 5*SS, (0, 5*SS), 0.5); cv.layer(med, sh("laton", med, 8*SS, 9, 0.9))
    hue = circ(W, H, P + 54*SS, cy, 38*SS); cv.layer(hue, sh("cera", hue, 4*SS, 10, 0.5))
    reg("ovacion_marco", cv.image(SS), "OVACIÓMETRO: tubo de latón en caja de nogal + medallón de lacre para icono 'palmas'. 5 marcas = 5 luces del dial de la concha. Relleno = ovacion_relleno.", "Fit")
    RW, RH = (W - 2*P - 140*SS), 48*SS; cv = Canvas(RW, RH); m = rrect_mask(RW, RH, (0, 0, RW - 1, RH - 1), 24*SS)
    x = np.linspace(0, 1, RW)[None, :, None]
    col = np.where(x < 0.5, hx("#8A5A2A")*(1 - x*2) + hx("#D08A3A")*(x*2), hx("#D08A3A")*(2 - x*2) + hx("#F0D080")*(x*2 - 1))
    y = np.linspace(0, 1, RH)[:, None, None]; col = col*(0.75 + 0.45*np.exp(-((y - 0.32)/0.2)**2))
    cv.layer(m, np.broadcast_to(col, (RH, RW, 3)))
    reg("ovacion_relleno", cv.image(SS), "Relleno del ovaciómetro (ámbar -> oro). Frame con ClipsDescendants, ancho = valor 0..1.", "Stretch")
    cv = Canvas(W, H); g = ndimage.gaussian_filter(rrect_mask(W, H, (P + 20*SS, cy - 34*SS, W - P - 20*SS, cy + 34*SS), 34*SS), 14*SS)
    cv.layer(np.clip(g*1.8, 0, 1), np.broadcast_to(hx("#FFC870"), (H, W, 3)), 0.9)
    reg("ovacion_brillo", cv.image(SS), "Halo de OVACIÓN LLENA (+10 % de notas). Anim: latido al compás.", "Fit")
    # progreso de la pieza: pentagrama fino con cabeza de nota que avanza
    W, H = 900*SS, 60*SS; cv = Canvas(W, H); pentagrama(cv, W, H, 20*SS, W - 20*SS, H/2, 30*SS, 11)
    reg("progreso_pentagrama", cv.image(SS), "Barra de progreso de la pieza: pentagrama de latón. La cabeza 'progreso_nota' avanza encima (X = progreso).", "Fit")
    S = 60*SS; cv = Canvas(S, S); n = ellipse_mask(S, S, (S/2 - 16*SS, S/2 - 11*SS, S/2 + 16*SS, S/2 + 11*SS)); cv.shadow(n, 2*SS, (0, 2*SS), 0.5); cv.layer(n, sh("cera", n, 5*SS, 2, 0.6))
    reg("progreso_nota", cv.image(SS), "Cabeza de nota de lacre que marca el progreso.", "Fit")

# ================================================================= 4. palmas (público), cuenta, músicos, teclas
def palmas():
    S = 260*SS; c = S/2
    for est in ("reposo", "pulsado"):
        cv = Canvas(S, S)
        if est == "pulsado":
            g = ndimage.gaussian_filter(circ(S, S, c, c, 118*SS), 12*SS); cv.layer(np.clip(g*1.6, 0, 1), np.broadcast_to(hx("#FFD27A"), (S, S, 3)), 0.9)
        dy = 4*SS if est == "pulsado" else 0
        m = circ(S, S, c, c + dy, 104*SS); cv.shadow(m, 3*SS if dy else 8*SS, (0, 3*SS if dy else 8*SS), 0.55); cv.layer(m, sh("laton", m, 10*SS, 3, 0.9))
        i = circ(S, S, c, c + dy, 86*SS); cv.layer(i, sh("cera", i, 10*SS, 4, 0.5 if not dy else 0.3))
        tachuelas(cv, S, S, c, c + dy, 95*SS, 14, 4*SS, 6)
        reg(f"boton_palmas_{est}", cv.image(SS), f"Botón grande PALMAS del público ({est}). Abajo al centro (fuera de las esquinas libres). Icono 'palmas' encima.", "Fit")

def cuenta():
    S = 480*SS; c = S/2; cv = Canvas(S, S)
    m = circ(S, S, c, c, 210*SS); cv.shadow(m, 12*SS, (0, 12*SS), 0.55); cv.layer(m, sh("madera_premium", m, 14*SS, 3, 0.55))
    a = anillo(S, S, c, c, 192*SS, 210*SS); cv.layer(a, sh("laton", a, 6*SS, 4, 1.0))
    p = circ(S, S, c, c, 180*SS); cv.layer(p, sh("pergamino", p, 10*SS, 5, 0.4, inner_shadow(p, 12*SS, 0.5, (0, 6*SS))))
    pentagrama(cv, S, S, c - 150*SS, c + 150*SS, c + 120*SS, 34*SS, 7)
    reg("cuenta_disco", cv.image(SS), "Disco de la cuenta 'y 1, y 2, y 3, y 4' (número encima, rótulo tinta, ~55% del alto). Pentagrama abajo.", "Fit")

def musicos():
    S = 150*SS; c = S/2
    for est in ("libre", "elegido", "bloqueado"):
        cv = Canvas(S, S)
        if est == "elegido":
            g = ndimage.gaussian_filter(rrect_mask(S, S, (8*SS, 8*SS, S - 8*SS, S - 8*SS), 26*SS), 7*SS); cv.layer(np.clip(g*1.8, 0, 1), np.broadcast_to(hx("#FFD27A"), (S, S, 3)), 0.9)
        m = rrect_mask(S, S, (16*SS, 16*SS, S - 16*SS, S - 16*SS), 22*SS); cv.shadow(m, 4*SS, (0, 4*SS), 0.5)
        cv.layer(m, sh("laton" if est != "bloqueado" else "pizarra", m, 4*SS, 3, 0.9))
        i = rrect_mask(S, S, (26*SS, 26*SS, S - 26*SS, S - 26*SS), 14*SS)
        cv.layer(i, sh("pergamino" if est != "bloqueado" else "madera_oscura", i, 4*SS, 4, -0.3, inner_shadow(i, 6*SS, 0.5, (0, 3*SS))))
        if est == "bloqueado":
            d = Image.new("L", (S, S), 0); dr = ImageDraw.Draw(d)
            dr.arc((c - 18*SS, c - 32*SS, c + 18*SS, c + 4*SS), 180, 360, fill=255, width=int(7*SS))
            dr.rectangle((c - 18*SS, c - 14*SS, c - 11*SS, c - 2*SS), fill=255); dr.rectangle((c + 11*SS, c - 14*SS, c + 18*SS, c - 2*SS), fill=255)
            dr.rounded_rectangle((c - 26*SS, c - 4*SS, c + 26*SS, c + 34*SS), radius=int(6*SS), fill=255)
            mm = np.asarray(d, float)/255*i; cv.layer(mm, np.broadcast_to(hx("#B8A47E"), (S, S, 3)), 0.85)
        reg(f"ranura_musico_{est}", cv.image(SS), f"Ranura de músico ({est}). Retrato del animal (ViewportFrame) dentro; 'bloqueado' lleva candado y debajo 'x Bravos'.", "Fit")

def teclas():
    S = 84*SS; cv = Canvas(S, S); m = rrect_mask(S, S, (6*SS, 6*SS, S - 6*SS, S - 10*SS), 16*SS); cv.shadow(m, 3*SS, (0, 4*SS), 0.55)
    cv.layer(m, sh("madera_oscura", m, 5*SS, 3, 0.5)); t = rrect_mask(S, S, (13*SS, 10*SS, S - 13*SS, S - 20*SS), 12*SS); cv.layer(t, sh("pergamino", t, 6*SS, 4, 0.5))
    reg("tecla", cv.image(SS), "Tecla cuadrada (W/A/S/D o C encima, rótulo tinta). Sólo escritorio.", "Fit")

def avisos():
    CB.avisos()
    ren = {"aviso_silencio": ("aviso_fallo", "Cinta de lacre '¡DESAFINADO!' / '¡SE PERDIÓ!'. Texto encima (rótulo crema). Anim: sacudida."),
           "aviso_doble": ("aviso_perfecto", "Cinta de latón '¡PERFECTO!' / '¡ARMONÍA x1,5!' / '¡OVACIÓN!'. Texto encima (rótulo tinta). Anim: caer + rebote."),
           "silencio_borde": ("fallo_borde", "Viñeta roja suave al desafinar (ImageTransparency 0.5 -> 1 en 0,4 s). SliceScale 1.")}
    for a, (b, uso) in ren.items():
        os.replace(f"{OUT}/png/{a}.png", f"{OUT}/png/{b}.png")
        d = IDX.pop(a); d["archivo"] = f"png/{b}.png"; d["uso"] = uso; IDX[b] = d

# ================================================================= 5. iconos (blancos)
def ic_palmas(dr, k, S):
    def mano(cx, cy, ang, esp):
        ca, sa = math.cos(ang), math.sin(ang)
        def P(x, y): return ((cx + x*ca - y*sa)*k, (cy + x*sa + y*ca)*k)
        palma = [P(x, y) for x, y in ((-15, -10), (15, -10), (17, 30), (8, 44), (-8, 44), (-17, 30))]
        dr.polygon(palma, fill=255)
        for j, (x, l) in enumerate(((-11, 30), (-3.5, 36), (4, 34), (11, 28))):
            dr.polygon([P(x - 3.6, -8), P(x + 3.6, -8), P(x + 3.6, -8 - l), P(x - 3.6, -8 - l)], fill=255)
            dr.ellipse((P(x, -8 - l)[0] - 3.6*k, P(x, -8 - l)[1] - 3.6*k, P(x, -8 - l)[0] + 3.6*k, P(x, -8 - l)[1] + 3.6*k), fill=255)
        dr.polygon([P(esp*15, 6), P(esp*30, -8), P(esp*34, -2), P(esp*17, 22)], fill=255)
    mano(44, 78, 0.30, -1); mano(84, 78, -0.30, 1)
    for x0, y0, x1, y1 in ((20, 26, 10, 14), (64, 16, 64, 2), (108, 26, 118, 14)):
        dr.line([(x0*k, y0*k), (x1*k, y1*k)], fill=255, width=int(6*k))
def ic_batuta(dr, k, S):
    dr.line([(22*k, 108*k), (112*k, 16*k)], fill=255, width=int(8*k)); dr.ellipse((10*k, 94*k, 38*k, 122*k), fill=255)
def ic_partitura(dr, k, S):
    dr.rounded_rectangle((18*k, 10*k, 110*k, 118*k), radius=int(8*k), fill=255)
    for j in range(5): dr.line([(28*k, (34 + j*12)*k), (100*k, (34 + j*12)*k)], fill=0, width=int(3*k))
    dr.ellipse((50*k, 70*k, 66*k, 82*k), fill=0); dr.line([(65*k, 76*k), (65*k, 40*k)], fill=0, width=int(4*k))
def ic_candado(dr, k, S):
    dr.arc((36*k, 14*k, 92*k, 70*k), 180, 360, fill=255, width=int(12*k)); dr.rectangle((36*k, 40*k, 48*k, 58*k), fill=255); dr.rectangle((80*k, 40*k, 92*k, 58*k), fill=255)
    dr.rounded_rectangle((24*k, 56*k, 104*k, 118*k), radius=int(10*k), fill=255); dr.ellipse((56*k, 74*k, 72*k, 90*k), fill=0)
def ic_armonia(dr, k, S):
    for x in (36, 84):
        dr.ellipse(((x - 18)*k, 88*k, (x + 6)*k, 108*k), fill=255); dr.rectangle(((x + 0)*k, 24*k, (x + 6)*k, 98*k), fill=255)
    dr.polygon([(36*k, 20*k), (90*k, 10*k), (90*k, 26*k), (36*k, 36*k)], fill=255)
def ic_sol(dr, k, S):   # diapasón
    dr.rounded_rectangle((44*k, 10*k, 56*k, 74*k), radius=int(5*k), fill=255); dr.rounded_rectangle((72*k, 10*k, 84*k, 74*k), radius=int(5*k), fill=255)
    dr.rounded_rectangle((44*k, 62*k, 84*k, 80*k), radius=int(9*k), fill=255); dr.rectangle((58*k, 78*k, 70*k, 118*k), fill=255)
def ic_flecha(dr, k, S):
    dr.polygon([(118*k, 64*k), (60*k, 18*k), (60*k, 46*k), (12*k, 46*k), (12*k, 82*k), (60*k, 82*k), (60*k, 110*k)], fill=255)
def ic_publico(dr, k, S):
    for x, y, r in ((34, 58, 15), (94, 58, 15), (64, 46, 18)):
        dr.ellipse(((x - r)*k, (y - r)*k, (x + r)*k, (y + r)*k), fill=255)
        dr.pieslice(((x - r*1.8)*k, (y + r*0.9)*k, (x + r*1.8)*k, (y + r*4.4)*k), 180, 360, fill=255)
def iconos():
    base = dict(solo=T.ic_solo, corona=T.ic_corona, cerrar=T.ic_cerrar, salir=T.ic_salir, reglas=T.ic_reglas, reloj=T.ic_reloj,
                estrella=T.ic_estrella, metronomo=T.ic_metronomo, nota=T.ic_nota, fuego=T.ic_fuego)
    nuevos = dict(palmas=ic_palmas, batuta=ic_batuta, partitura=ic_partitura, candado=ic_candado, armonia=ic_armonia, diapason=ic_sol,
                  flecha=ic_flecha, publico=ic_publico, campana=CB.ic_campana)
    for n, f in list(base.items()) + list(nuevos.items()): T.icono(n, f)

if __name__ == "__main__":
    import shutil
    if os.path.isdir(f"{OUT}/png"): shutil.rmtree(f"{OUT}/png")
    os.makedirs(f"{OUT}/png/iconos", exist_ok=True)
    paneles(); cabecera(); T.botones(); rosa(); pulso(); armonia(); ovacion(); palmas(); cuenta(); musicos(); teclas(); avisos()
    T.cuenta_aro(); del IDX["cuenta_aro"]; os.remove(f"{OUT}/png/cuenta_aro.png")
    T.sellos(); T.cinta_resultado(); T.separador(); T.etiqueta_record(); iconos()
    json.dump(IDX, open(f"{OUT}/png_index.json", "w"), indent=1, ensure_ascii=False)
    print(len(IDX), "piezas")
