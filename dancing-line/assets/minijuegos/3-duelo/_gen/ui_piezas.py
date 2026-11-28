# Piezas PNG del UI del Duelo de Líneas (@2x, sin texto horneado). Identidad propia: VÍA de latón (raíles + traviesas),
# semáforo de vía para la cuenta, emblemas de forma por hueco (rombo/círculo/triángulo/cuadrado) y chevrones de giro.
# Reutiliza del kit (Tambor/Comba): botones, sellos de rango, cinta de resultados, separador, etiqueta de récord, destello, cintas de aviso.
# Escribe ui/png + ui/png_index.json
import sys, os, json, math, importlib.util
sys.path.insert(0, "/workspace/mixing-line-v5/minijuegos-ritmo/1-tambor/_gen")
import ui_piezas as T
from ui_piezas import *
_sp = importlib.util.spec_from_file_location("ui_comba", "/workspace/mixing-line-v5/minijuegos-ritmo/2-comba/_gen/ui_piezas.py")
CB = importlib.util.module_from_spec(_sp); _sp.loader.exec_module(CB)
OUT = "/workspace/mixing-line-v5/minijuegos-ritmo/3-duelo/ui"
IDX = {}
T.OUT = OUT; T.IDX = IDX; CB.OUT = OUT; CB.IDX = IDX
reg = T.reg
SLOT = ["#B04A3C", "#4F7CA6", "#6E9447", "#8A5A9C"]

def via(cv, W, H, x0, x1, yc, ancho, seed=0):
    """vía horizontal: traviesas de nogal + dos raíles de latón."""
    paso = ancho*0.9
    x = x0
    while x < x1:
        t = rrect_mask(W, H, (x, yc - ancho*0.62, x + ancho*0.32, yc + ancho*0.62), ancho*0.06)
        cv.shadow(t, 2*SS, (0, 2*SS), 0.4); cv.layer(t, sh("madera_oscura", t, 2*SS, seed + int(x) % 7, 0.5)); x += paso
    for dy in (-ancho*0.36, ancho*0.36):
        r = rrect_mask(W, H, (x0 - ancho*0.2, yc + dy - ancho*0.09, x1 + ancho*0.2, yc + dy + ancho*0.09), ancho*0.05)
        cv.shadow(r, 2*SS, (0, 2*SS), 0.5); cv.layer(r, sh("laton", r, 2*SS, seed + 3, 1.0))

# ================================================================= 1. paneles
def panel(nombre, w, h, uso, **kw): CB.panel(nombre, w, h, uso, **kw)
def paneles():
    panel("panel_duelo", 820, 760, "Panel de nogal con filete de latón (menú de cola). 9-slice; generado a 820x760.")
    panel("tarjeta_reglas", 900, 620, "Tarjeta de 'cómo se juega' (pergamino, nogal). 9-slice.", frame="madera_oscura", inner="pergamino", trim=None, border=22, r=26, pad=30, seed=5, studs=True)
    panel("resultado_tarjeta", 900, 820, "Tarjeta de resultados: pergamino enmarcado en nogal. 9-slice.", inner="pergamino", seed=8)
    panel("tarjeta_jugador", 300, 112, "Tarjeta de jugador del HUD (retrato + nombre + pips de ronda + dorados). 9-slice. Arriba, 2 a cada lado.", frame="madera_premium", inner="madera_media", border=16, r=26, pad=24, seed=12, trim_w=4)
    panel("placa_ronda", 300, 110, "Placa 'Ronda 2 / 3' arriba al centro. 9-slice.", frame="madera_premium", inner="madera_oscura", border=18, r=28, pad=26, seed=13, trim_w=4)
    panel("placa_tiempo", 220, 76, "Placa pequeña del tiempo restante y bpm. 9-slice.", frame="madera_oscura", inner="madera_oscura", border=12, r=20, pad=20, seed=14, trim_w=3)
    panel("placa_cola", 680, 230, "Marco de la cola (4 ranuras). 9-slice.", frame="madera_oscura", inner="madera_oscura", border=16, r=22, pad=26, seed=15, trim_w=3)
    panel("placa_puntos", 420, 120, "Placa de valor (notas/récord). 9-slice.", frame="madera_premium", inner="madera_media", border=18, r=28, pad=26, seed=16, trim_w=4)
    panel("consejo_movil", 560, 80, "Tira de consejo abajo al centro ('toca izquierda o derecha'). 9-slice.", frame="madera_oscura", inner="pergamino", trim=None, border=10, r=24, pad=20, seed=17)

def cabecera():
    """viga de nogal con una vía de latón delante y dos discos de semáforo en los extremos."""
    W, H, P = 860*SS, 180*SS, 22*SS
    cv = Canvas(W, H); y0, y1 = P + 16*SS, H - P - 16*SS
    viga = rrect_mask(W, H, (P + 30*SS, y0, W - P - 30*SS, y1), 20*SS)
    cv.shadow(viga, 8*SS, (0, 8*SS), 0.55); cv.layer(viga, sh("madera_premium", viga, 6*SS, 2, 0.55))
    filo = np.clip(viga - rrect_mask(W, H, (P + 36*SS, y0 + 6*SS, W - P - 36*SS, y1 - 6*SS), 16*SS), 0, 1)
    cv.layer(filo, sh("laton", filo, 2*SS, 3, 0.9))
    via(cv, W, H, P + 90*SS, W - P - 90*SS, y1 - 2*SS, 34*SS, 4)
    for x, col in ((P + 34*SS, "#B04A3C"), (W - P - 34*SS, "#6E9447")):
        s = circ(W, H, x, H/2, 40*SS); cv.shadow(s, 5*SS, (0, 5*SS), 0.5); cv.layer(s, sh("madera_oscura", s, 8*SS, 5, 0.6))
        a = anillo(W, H, x, H/2, 30*SS, 38*SS); cv.layer(a, sh("laton", a, 3*SS, 6, 1.0))
        n = circ(W, H, x, H/2, 22*SS); cv.layer(n, np.broadcast_to(hx(col), (H, W, 3))*bevel_shade(n, 6*SS, 0.8)[..., None])
        hl = circ(W, H, x - 7*SS, H/2 - 7*SS, 7*SS); cv.layer(ndimage.gaussian_filter(hl, 3*SS), np.broadcast_to(hx("#FFF4E0"), (H, W, 3)), 0.5)
    reg("cabecera_duelo", cv.image(SS), "Cabecera = viga de nogal con vía de latón y discos de semáforo (rojo/verde). Título encima (rótulo crema). 9-slice horizontal.",
        "Slice", (220, 60, 640, 120), 22)
    W2, H2 = 200*SS, 44*SS; cv = Canvas(W2, H2); via(cv, W2, H2, -10*SS, W2 + 10*SS, H2/2, 34*SS, 2)
    reg("cinta_via", cv.image(SS), "Vía de latón horizontal (separador). ScaleType Tile, TileSize = (100, 22) a 1x.", "Tile")

# ================================================================= 2. pulso, giro, emblemas
def pulso():
    S = 160*SS; c = S/2
    cv = Canvas(S, S); m = circ(S, S, c, c, 70*SS); cv.shadow(m, 4*SS, (0, 4*SS), 0.5); cv.layer(m, sh("madera_oscura", m, 6*SS, 1, 0.6))
    a = anillo(S, S, c, c, 58*SS, 70*SS); cv.layer(a, sh("laton", a, 4*SS, 2, 1.0))
    for k in range(4):
        ang = k*math.pi/2 - math.pi/2; x, y = c + 64*SS*math.cos(ang), c + 64*SS*math.sin(ang)
        d = circ(S, S, x, y, 5*SS); cv.layer(d, np.broadcast_to(hx("#3A2014"), (S, S, 3)), 0.7)
    reg("pulso_base", cv.image(SS), "Metrónomo del HUD: aro de latón (4 marcas = 4 tiempos del compás). Arriba al centro bajo la placa de ronda.", "Fit")
    cv = Canvas(S, S); a = anillo(S, S, c, c, 46*SS, 54*SS); cv.layer(ndimage.gaussian_filter(a, 2*SS)*1.3, np.broadcast_to(hx("#FFD890"), (S, S, 3)), 1.0)
    reg("pulso_aro", cv.image(SS), "Anillo que se CIERRA hacia el tiempo (Size 1.8 -> 1.0 en cada tiempo). Al llegar: destello.", "Fit")
    cv = Canvas(S, S); g = ndimage.gaussian_filter(circ(S, S, c, c, 52*SS), 10*SS); cv.layer(np.clip(g*1.6, 0, 1), np.broadcast_to(hx("#FFE2A0"), (S, S, 3)), 0.95)
    reg("pulso_destello", cv.image(SS), "Destello del tiempo (acento más fuerte en el 1). Anim: destello.", "Fit")
    # chevrones de giro (zonas táctiles de media pantalla)
    S2 = 180*SS; c2 = S2/2
    for lado, sg in (("izq", 1), ("der", -1)):
        cv = Canvas(S2, S2)
        m = circ(S2, S2, c2, c2, 78*SS); cv.shadow(m, 6*SS, (0, 6*SS), 0.5); cv.layer(m, sh("madera_premium", m, 8*SS, 3, 0.55))
        a = anillo(S2, S2, c2, c2, 70*SS, 78*SS); cv.layer(a, sh("laton", a, 3*SS, 4, 1.0))
        pts = [(c2 + sg*34*SS, c2 - 40*SS), (c2 - sg*16*SS, c2), (c2 + sg*34*SS, c2 + 40*SS), (c2 + sg*10*SS, c2 + 40*SS), (c2 - sg*40*SS, c2), (c2 + sg*10*SS, c2 - 40*SS)]
        ch = poly(S2, S2, pts); cv.shadow(ch, 3*SS, (0, 3*SS), 0.5); cv.layer(ch, sh("pergamino", ch, 5*SS, 5, 0.8))
        reg(f"chevron_{lado}", cv.image(SS), f"Chevrón de giro a la {'izquierda' if sg > 0 else 'derecha'}: indica la mitad de pantalla que gira. A media altura, junto al borde (nunca en las esquinas inferiores). Anim: empujón al tocar.", "Fit")
    # zona de giro (gradiente lateral que se ilumina al tocar)
    W, H = 256, 512; xx = np.linspace(0, 1, W)[None, :].repeat(H, 0)
    for lado in ("izq", "der"):
        a = (1 - xx) if lado == "izq" else xx
        im = np.zeros((H, W, 4), np.uint8); im[..., 0] = 255; im[..., 1] = 226; im[..., 2] = 160; im[..., 3] = (np.clip(a, 0, 1)**2.4*150).astype(np.uint8)
        Image.fromarray(im, "RGBA").save(f"{OUT}/png/zona_giro_{lado}.png")
        IDX[f"zona_giro_{lado}"] = dict(archivo=f"png/zona_giro_{lado}.png", w=W, h=H, uso="Brillo de la mitad de pantalla al tocar (ImageTransparency 1 -> 0.4 -> 1). Stretch a media pantalla.", ScaleType="Stretch", pad=0)
    # emblemas de forma (blancos, se tiñen con el color del hueco)
    S3 = 96*SS; c3 = S3/2
    formas = {"rombo": poly(S3, S3, [(c3, 8*SS), (S3 - 8*SS, c3), (c3, S3 - 8*SS), (8*SS, c3)]),
              "circulo": circ(S3, S3, c3, c3, 38*SS),
              "triangulo": poly(S3, S3, [(c3, 8*SS), (S3 - 6*SS, S3 - 12*SS), (6*SS, S3 - 12*SS)]),
              "cuadrado": rrect_mask(S3, S3, (12*SS, 12*SS, S3 - 12*SS, S3 - 12*SS), 8*SS)}
    for n, m in formas.items():
        cv = Canvas(S3, S3); cv.shadow(m, 2*SS, (0, 2*SS), 0.35); cv.layer(m, np.broadcast_to(hx("#FFFFFF"), (S3, S3, 3))*bevel_shade(m, 5*SS, 0.35)[..., None])
        reg(f"emblema_{n}", cv.image(SS), f"Emblema '{n}' del hueco (BLANCO: ImageColor3 = color del hueco). Accesibilidad: color + forma. También en la cabeza de la línea.", "Fit")
    # marco de retrato y pips de ronda
    S4 = 100*SS; c4 = S4/2
    cv = Canvas(S4, S4); a = anillo(S4, S4, c4, c4, 38*SS, 46*SS); cv.shadow(a, 3*SS, (0, 3*SS), 0.5); cv.layer(a, sh("laton", a, 3*SS, 7, 1.0))
    reg("marco_retrato", cv.image(SS), "Aro de latón del retrato (avatar de Roblox dentro, recortado en círculo). Debajo va anillo_hueco teñido con el color del hueco.", "Fit")
    cv = Canvas(S4, S4); a = anillo(S4, S4, c4, c4, 46*SS, 50*SS); cv.layer(a, np.broadcast_to(hx("#FFFFFF"), (S4, S4, 3)))
    reg("anillo_hueco", cv.image(SS), "Anillo fino BLANCO alrededor del retrato (teñido con el color del hueco).", "Fit")
    S5 = 44*SS; c5 = S5/2
    cv = Canvas(S5, S5); m = circ(S5, S5, c5, c5, 18*SS); cv.layer(m, sh("hueco", m, 3*SS, 2, -0.5, inner_shadow(m, 4*SS, 0.7, (0, 2*SS))))
    a = anillo(S5, S5, c5, c5, 15*SS, 19*SS); cv.layer(a, sh("laton", a, 2*SS, 3, 0.9)); reg("pip_vacio", cv.image(SS), "Pip de ronda sin ganar.", "Fit")
    cv = Canvas(S5, S5); m = circ(S5, S5, c5, c5, 18*SS); cv.shadow(m, 2*SS, (0, 2*SS), 0.5); cv.layer(m, sh("laton", m, 5*SS, 4, 1.1))
    hl = circ(S5, S5, c5 - 5*SS, c5 - 5*SS, 5*SS); cv.layer(ndimage.gaussian_filter(hl, 2*SS), np.broadcast_to(hx("#FFF4E0"), (S5, S5, 3)), 0.6)
    reg("pip_ganado", cv.image(SS), "Pip de ronda GANADA (latón). Partida al mejor de 3: 2 pips.", "Fit")

# ================================================================= 3. avisos y banners
def avisos():
    CB.avisos()   # crea aviso_silencio / aviso_doble / silencio_borde con la cinta del kit -> se renombran
    ren = {"aviso_silencio": ("aviso_choque", "Cinta de lacre del aviso '¡CHOQUE!' / '¡FUERA!'. Texto encima (rótulo crema). Anim: sacudida."),
           "aviso_doble": ("aviso_dorado", "Cinta de latón '¡GIRO DORADO!' / '¡TEMPO ARRIBA!' / 'RONDA 2'. Texto encima (rótulo tinta). Anim: caer + rebote."),
           "silencio_borde": ("choque_borde", "Viñeta roja de pantalla al chocar (ImageTransparency 0.3 -> 1 en 0,6 s). SliceScale 1.")}
    for a, (b, uso) in ren.items():
        os.replace(f"{OUT}/png/{a}.png", f"{OUT}/png/{b}.png")
        d = IDX.pop(a); d["archivo"] = f"png/{b}.png"; d["uso"] = uso; IDX[b] = d

def banner_eliminado():
    W, H, P = 780*SS, 190*SS, 24*SS; cv = Canvas(W, H); cy = H/2
    body = rrect_mask(W, H, (P + 30*SS, cy - 60*SS, W - P - 30*SS, cy + 60*SS), 18*SS)
    cv.shadow(body, 8*SS, (0, 8*SS), 0.55); cv.layer(body, sh("pizarra", body, 6*SS, 3, 0.5))
    i1 = rrect_mask(W, H, (P + 42*SS, cy - 48*SS, W - P - 42*SS, cy + 48*SS), 12*SS); i2 = rrect_mask(W, H, (P + 47*SS, cy - 43*SS, W - P - 47*SS, cy + 43*SS), 9*SS)
    cv.layer(np.clip(i1 - i2, 0, 1), sh("madera_media", np.clip(i1 - i2, 0, 1), 2*SS, 4, 0.8))
    for sgn in (-1, 1):   # tramos de vía rotos en los extremos (raíl doblado)
        x0 = W/2 + sgn*(W/2 - P - 20*SS); x1 = x0 - sgn*150*SS
        via(cv, W, H, min(x0, x1), max(x0, x1), cy + 58*SS, 26*SS, 6 + sgn)
        bx = x1 - sgn*8*SS
        doblado = poly(W, H, [(bx, cy + 50*SS), (bx - sgn*40*SS, cy + 20*SS), (bx - sgn*46*SS, cy + 26*SS), (bx - sgn*6*SS, cy + 58*SS)])
        cv.layer(doblado, sh("laton", doblado, 2*SS, 9, 1.0))
    reg("banner_eliminado", cv.image(SS), "Cinta de pizarra '¡Fin del trayecto!' con vías rotas en los extremos. Texto encima (rótulo crema + Nunito). Arriba al centro.", "Fit")

def podio():
    W, H = 720*SS, 300*SS; cv = Canvas(W, H)
    alturas = {1: 210, 2: 150, 3: 110}; xs = {2: 60, 1: 260, 3: 460}
    for pos in (2, 3, 1):
        x0, h = xs[pos]*SS, alturas[pos]*SS; x1 = x0 + 200*SS; y0 = H - h - 8*SS
        m = rrect_mask(W, H, (x0, y0, x1, H - 8*SS), 10*SS); cv.shadow(m, 6*SS, (0, 6*SS), 0.5)
        cv.layer(m, sh("madera_premium" if pos != 1 else "madera_clara", m, 6*SS, pos, 0.55))
        t = rrect_mask(W, H, (x0 - 6*SS, y0 - 6*SS, x1 + 6*SS, y0 + 14*SS), 6*SS); cv.layer(t, sh("laton", t, 3*SS, 10 + pos, 0.9))
        cx_ = (x0 + x1)/2; cyy = y0 + 62*SS
        s = circ(W, H, cx_, cyy, 36*SS); cv.shadow(s, 3*SS, (0, 3*SS), 0.5)
        cv.layer(s, sh({1: "laton", 2: "cera", 3: "cobre"}[pos], s, 10*SS, 20 + pos, 0.8))
        a = anillo(W, H, cx_, cyy, 24*SS, 28*SS); cv.layer(a, np.broadcast_to(hx("#3A2014"), (H, W, 3)), 0.5)
    reg("podio", cv.image(SS), "Podio de 3 cajones (2º izq, 1º centro, 3º der) con sello (número encima en rótulo). Retrato y nombre encima de cada cajón.", "Fit")

def cola():
    S = 120*SS; c = S/2
    for est in ("vacia", "ocupada", "tu", "bot"):
        cv = Canvas(S, S)
        if est == "tu":
            g = ndimage.gaussian_filter(circ(S, S, c, c, 54*SS), 6*SS); cv.layer(np.clip(g*1.8, 0, 1), np.broadcast_to(hx("#FFD27A"), (S, S, 3)), 0.9)
        m = circ(S, S, c, c, 48*SS); cv.shadow(m, 3*SS, (0, 3*SS), 0.5)
        ring = anillo(S, S, c, c, 38*SS, 48*SS); cv.layer(ring, sh("laton", ring, 4*SS, 3, 0.9))
        inner = circ(S, S, c, c, 38*SS)
        cv.layer(inner, sh("madera_oscura" if est in ("vacia", "bot") else "pergamino", inner, 4*SS, 3, -0.3, inner_shadow(inner, 5*SS, 0.5, (0, 3*SS))))
        d = Image.new("L", (S, S), 0); dr = ImageDraw.Draw(d)
        if est in ("ocupada", "tu"):
            dr.ellipse((c - 10*SS, c - 28*SS, c + 10*SS, c - 8*SS), fill=255); dr.rounded_rectangle((c - 17*SS, c - 6*SS, c + 17*SS, c + 24*SS), radius=13*SS, fill=255)
            col = "#7E2E25" if est == "tu" else "#624A34"
        elif est == "bot":   # cabeza de autómata: caja con dos ojos y antena
            dr.rounded_rectangle((c - 20*SS, c - 16*SS, c + 20*SS, c + 18*SS), radius=6*SS, fill=255); dr.line([(c, c - 16*SS), (c, c - 28*SS)], fill=255, width=int(4*SS))
            dr.ellipse((c - 5*SS, c - 33*SS, c + 5*SS, c - 23*SS), fill=255)
            dr.ellipse((c - 13*SS, c - 6*SS, c - 3*SS, c + 4*SS), fill=0); dr.ellipse((c + 3*SS, c - 6*SS, c + 13*SS, c + 4*SS), fill=0)
            col = "#CDAE72"
        else: col = None
        if col:
            mm = np.asarray(d, float)/255*inner; cv.layer(mm, np.broadcast_to(hx(col), (S, S, 3)), 0.9)
        reg(f"cola_ranura_{est}", cv.image(SS), f"Ranura de la cola ({est}). Emblema del hueco abajo a la derecha; nombre debajo (Nunito).", "Fit")
    # palanca de bots (encendida / apagada)
    W, H = 150*SS, 90*SS
    for on in (True, False):
        cv = Canvas(W, H)
        m = rrect_mask(W, H, (8*SS, 20*SS, W - 8*SS, H - 12*SS), 30*SS); cv.shadow(m, 3*SS, (0, 4*SS), 0.5); cv.layer(m, sh("madera_oscura", m, 5*SS, 2, 0.5))
        f = rrect_mask(W, H, (18*SS, 30*SS, W - 18*SS, H - 22*SS), 20*SS); cv.layer(f, np.broadcast_to(hx("#6E9447" if on else "#5A4A40"), (H, W, 3))*bevel_shade(f, 5*SS, -0.6)[..., None])
        x = W - 46*SS if on else 46*SS
        b = circ(W, H, x, H/2 + 4*SS, 26*SS); cv.shadow(b, 3*SS, (0, 3*SS), 0.5); cv.layer(b, sh("laton", b, 6*SS, 5, 1.0))
        reg(f"palanca_bots_{'on' if on else 'off'}", cv.image(SS), f"Interruptor 'rellenar con bots' ({'activado' if on else 'apagado'}). Etiqueta 'Bots' al lado.", "Fit")

def cuenta_semaforo():
    S = 460*SS; c = S/2; cv = Canvas(S, S)
    m = circ(S, S, c, c, 200*SS); cv.shadow(m, 12*SS, (0, 12*SS), 0.55); cv.layer(m, sh("madera_premium", m, 14*SS, 3, 0.55))
    a = anillo(S, S, c, c, 182*SS, 200*SS); cv.layer(a, sh("laton", a, 6*SS, 4, 1.0))
    p = circ(S, S, c, c, 170*SS); cv.layer(p, sh("pergamino", p, 10*SS, 5, 0.4, inner_shadow(p, 12*SS, 0.5, (0, 6*SS))))
    for k in range(8):
        ang = k*math.pi/4; x, y = c + 190*SS*math.cos(ang), c + 190*SS*math.sin(ang)
        r = circ(S, S, x, y, 8*SS); cv.layer(r, sh("laton", r, 3*SS, 6 + k, 1.1))
    reg("cuenta_semaforo", cv.image(SS), "Disco de semáforo de vía para la cuenta 3-2-1 (número encima, rótulo tinta, ~60% del alto). Con '¡VÍA LIBRE!' se tiñe de verde (ImageColor3).", "Fit")

def teclas():
    S = 84*SS; cv = Canvas(S, S); m = rrect_mask(S, S, (6*SS, 6*SS, S - 6*SS, S - 10*SS), 16*SS); cv.shadow(m, 3*SS, (0, 4*SS), 0.55)
    cv.layer(m, sh("madera_oscura", m, 5*SS, 3, 0.5)); t = rrect_mask(S, S, (13*SS, 10*SS, S - 13*SS, S - 20*SS), 12*SS); cv.layer(t, sh("pergamino", t, 6*SS, 4, 0.5))
    reg("tecla", cv.image(SS), "Tecla cuadrada (letra 'A'/'D' o flecha encima, rótulo tinta). Sólo escritorio.", "Fit")

# ================================================================= 4. iconos (blancos)
def ic_giro(sg):
    def f(dr, k, S):
        cx = 64
        dr.arc(((cx - 40)*k, 30*k, (cx + 40)*k, 110*k), 180 if sg < 0 else 270, 270 if sg < 0 else 360, fill=255, width=int(16*k))
        dr.line([(cx*k, 30*k), (cx*k, 116*k)], fill=0, width=0)
        x = (cx - 40)*k if sg < 0 else (cx + 40)*k
        dr.rectangle(((x - 8*k), 68*k, (x + 8*k), 118*k), fill=255)
        tip = [((cx + sg*0)*k, 12*k), ((cx - sg*26)*k, 30*k), ((cx + sg*0)*k, 48*k)]
        dr.polygon(tip, fill=255)
    return f
def ic_linea(dr, k, S):
    dr.line([(14*k, 108*k), (14*k, 64*k), (64*k, 64*k), (64*k, 24*k), (112*k, 24*k)], fill=255, width=int(16*k), joint="curve")
    dr.rectangle((100*k, 12*k, 124*k, 36*k), fill=255)
def ic_choque(dr, k, S):
    pts = []
    for i in range(16):
        r = 56 if i % 2 == 0 else 26; a = i*math.pi/8
        pts.append(((64 + r*math.cos(a))*k, (64 + r*math.sin(a))*k))
    dr.polygon(pts, fill=255)
def ic_bot(dr, k, S):
    dr.rounded_rectangle((24*k, 34*k, 104*k, 104*k), radius=int(12*k), fill=255); dr.line([(64*k, 34*k), (64*k, 14*k)], fill=255, width=int(8*k))
    dr.ellipse((54*k, 4*k, 74*k, 24*k), fill=255); dr.ellipse((40*k, 54*k, 58*k, 72*k), fill=0); dr.ellipse((70*k, 54*k, 88*k, 72*k), fill=0)
    dr.rectangle((46*k, 84*k, 82*k, 92*k), fill=0)
def ic_bandera(dr, k, S):
    dr.rectangle((20*k, 10*k, 30*k, 120*k), fill=255)
    for i in range(3):
        for j in range(4):
            if (i + j) % 2 == 0: dr.rectangle(((30 + j*20)*k, (14 + i*18)*k, (50 + j*20)*k, (32 + i*18)*k), fill=255)
    dr.rectangle((30*k, 14*k, 110*k, 68*k), outline=255, width=int(4*k))
def ic_trofeo(dr, k, S):
    dr.pieslice((28*k, -20*k, 100*k, 80*k), 0, 180, fill=255); dr.rectangle((56*k, 78*k, 72*k, 100*k), fill=255)
    dr.rounded_rectangle((36*k, 100*k, 92*k, 118*k), radius=int(4*k), fill=255)
    dr.arc((8*k, 20*k, 44*k, 60*k), 90, 270, fill=255, width=int(8*k)); dr.arc((84*k, 20*k, 120*k, 60*k), 270, 90, fill=255, width=int(8*k))
def ic_dorado(dr, k, S):
    dr.polygon([(64*k, 6*k), (76*k, 52*k), (122*k, 64*k), (76*k, 76*k), (64*k, 122*k), (52*k, 76*k), (6*k, 64*k), (52*k, 52*k)], fill=255)
def ic_semaforo(dr, k, S):
    dr.rounded_rectangle((40*k, 6*k, 88*k, 96*k), radius=int(14*k), fill=255); dr.rectangle((58*k, 96*k, 70*k, 124*k), fill=255)
    dr.ellipse((50*k, 16*k, 78*k, 44*k), fill=0); dr.ellipse((50*k, 56*k, 78*k, 84*k), fill=0)
def iconos():
    base = dict(solo=T.ic_solo, corona=T.ic_corona, cerrar=T.ic_cerrar, salir=T.ic_salir, reglas=T.ic_reglas, reloj=T.ic_reloj,
                estrella=T.ic_estrella, metronomo=T.ic_metronomo, nota=T.ic_nota, fuego=T.ic_fuego)
    nuevos = dict(giro_izq=ic_giro(1), giro_der=ic_giro(-1), linea=ic_linea, choque=ic_choque, bot=ic_bot, bandera=ic_bandera,
                  trofeo=ic_trofeo, dorado=ic_dorado, semaforo=ic_semaforo, grupo=CB.ic_grupo)
    for n, f in list(base.items()) + list(nuevos.items()): T.icono(n, f)

if __name__ == "__main__":
    os.makedirs(f"{OUT}/png/iconos", exist_ok=True)
    paneles(); cabecera(); T.botones(); pulso(); avisos(); banner_eliminado(); podio(); cola(); cuenta_semaforo(); teclas()
    T.cuenta_aro(); del IDX["cuenta_aro"]; os.remove(f"{OUT}/png/cuenta_aro.png")
    T.sellos(); T.cinta_resultado(); T.separador(); T.etiqueta_record(); iconos()
    json.dump(IDX, open(f"{OUT}/png_index.json", "w"), indent=1, ensure_ascii=False)
    print(len(IDX), "piezas")
