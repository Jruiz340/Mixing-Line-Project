# Piezas PNG del UI de La Comba de los Golems (@2x, sin texto horneado). Identidad propia: cuerda trenzada con anillas de latón,
# cuentas del compás (crema = salta, lacre rojo = silencio), sobre el kit v5 (nogal + pergamino + latón + lacre).
# Reutiliza del Tambor (mismo kit): botones, sellos de rango, cinta de resultados, separador, etiqueta de récord, destello e iconos base.
# Escribe ui/png + ui/png_index.json
import sys, os, json, math
sys.path.insert(0, "/workspace/mixing-line-v5/minijuegos-ritmo/1-tambor/_gen")
import ui_piezas as T                      # módulo del Tambor (mismas utilidades y materiales)
from ui_piezas import *                    # Canvas, sh, circ, anillo, poly, tachuelas, plaque, hx, ndimage, Image, ImageDraw, np...
OUT = "/workspace/mixing-line-v5/minijuegos-ritmo/2-comba/ui"
T.OUT = OUT; IDX = {}; T.IDX = IDX
reg = T.reg

CUE, CUE2, CUE3 = "#C9B48A", "#A8915F", "#7E6A44"
def cuerda_mask_y_color(W, H, x0, x1, yc, grosor, paso=None, sesgo=0.55):
    """cuerda trenzada horizontal: hebras inclinadas alternas con sombreado (devuelve mask, rgb)."""
    paso = paso or grosor*0.9
    mask = rrect_mask(W, H, (x0, yc - grosor/2, x1, yc + grosor/2), grosor/2)
    d = Image.new("L", (W, H), 0); dr = ImageDraw.Draw(d)
    x = x0 - grosor
    k = 0
    while x < x1 + grosor:
        dx = grosor*sesgo
        dr.polygon([(x, yc + grosor/2), (x + paso*0.55, yc + grosor/2), (x + paso*0.55 + dx, yc - grosor/2), (x + dx, yc - grosor/2)], fill=255 if k % 2 == 0 else 120)
        x += paso*0.55; k += 1
    hebra = np.asarray(d, float)/255
    y = np.linspace(0, 1, H)[:, None]
    cil = np.clip(1 - ((y*H - yc)/(grosor/2))**2, 0, 1)**0.5
    base = np.where(hebra[..., None] > 0.7, hx(CUE), np.where(hebra[..., None] > 0.3, hx(CUE2), hx(CUE3)))
    col = base*(0.55 + 0.6*cil[..., None])
    # surcos entre hebras
    edges = np.abs(ndimage.sobel(hebra, axis=1)) > 0.5
    col[edges] *= 0.65
    return mask, col
def anilla(cv, W, H, cx, cy, r, grosor, seed=0, vertical=True):
    m = np.clip(ellipse_mask(W, H, (cx - r*(0.45 if vertical else 1), cy - r, cx + r*(0.45 if vertical else 1), cy + r))
                - ellipse_mask(W, H, (cx - (r - grosor)*(0.45 if vertical else 1), cy - r + grosor, cx + (r - grosor)*(0.45 if vertical else 1), cy + r - grosor)), 0, 1)
    cv.layer(m, sh("laton", m, grosor*0.5, seed, 0.9))

# ================================================================= 1. paneles (generados al tamaño de uso)
def panel(nombre, w, h, uso, frame="madera_premium", inner="madera_media", trim="laton", border=36, r=36, pad=50, seed=3, studs=False, glow=None, trim_w=6):
    im, sl = plaque(w, h, r=r, frame=frame, inner=inner, border=border, trim=trim, trim_w=trim_w, ss=2, pad=pad, seed=seed, studs=studs, glow=glow)
    reg(nombre, im, uso, "Slice", (sl, sl, im.width - sl, im.height - sl), pad)
def paneles():
    panel("panel_comba", 820, 800, "Panel de nogal con filete de latón (menú de cola). 9-slice; generado a 820x800.")
    panel("tarjeta_reglas", 900, 620, "Tarjeta de 'cómo se juega' (pergamino, nogal). 9-slice.", frame="madera_oscura", inner="pergamino", trim=None, border=22, r=26, pad=30, seed=5, studs=True)
    panel("resultado_tarjeta", 900, 820, "Tarjeta de resultados: pergamino enmarcado en nogal. 9-slice.", inner="pergamino", seed=8)
    panel("compas_barra", 900, 124, "Barra del compás (8 cuentas) arriba al centro. 9-slice.", frame="madera_premium", inner="madera_oscura", border=20, r=30, pad=30, seed=11, trim_w=4)
    panel("placa_supervivientes", 330, 116, "Placa '7 / 12 en pie' (arriba izquierda). 9-slice.", frame="madera_premium", inner="madera_media", border=18, r=28, pad=26, seed=13, trim_w=4)
    panel("placa_bpm", 200, 70, "Placa pequeña del bpm (bajo el dial). 9-slice.", frame="madera_oscura", inner="madera_oscura", border=12, r=20, pad=20, seed=14, trim_w=3)
    panel("placa_cola", 740, 300, "Marco de la cola (12 ranuras en 2 filas). 9-slice.", frame="madera_oscura", inner="madera_oscura", border=16, r=22, pad=26, seed=15, trim_w=3)
    panel("placa_puntos", 420, 120, "Placa de valor (notas/récord). 9-slice.", frame="madera_premium", inner="madera_media", border=18, r=28, pad=26, seed=16, trim_w=4)
    panel("consejo_movil", 560, 80, "Tira de consejo abajo al centro (p. ej. 'usa el botón de salto'). 9-slice; nunca en las esquinas.", frame="madera_oscura", inner="pergamino", trim=None, border=10, r=24, pad=20, seed=17)

def cabecera():
    """cabecera = viga de nogal con cuerda trenzada delante y anillas de latón + sellos de lacre en los extremos (9-slice horizontal)."""
    W, H, P = 860*SS, 180*SS, 22*SS
    cv = Canvas(W, H); y0, y1 = P + 16*SS, H - P - 16*SS
    viga = rrect_mask(W, H, (P + 30*SS, y0, W - P - 30*SS, y1), 20*SS)
    cv.shadow(viga, 8*SS, (0, 8*SS), 0.55); cv.layer(viga, sh("madera_premium", viga, 6*SS, 2, 0.55))
    filo = np.clip(rrect_mask(W, H, (P + 30*SS, y0, W - P - 30*SS, y1), 20*SS) - rrect_mask(W, H, (P + 36*SS, y0 + 6*SS, W - P - 36*SS, y1 - 6*SS), 16*SS), 0, 1)
    cv.layer(filo, sh("laton", filo, 2*SS, 3, 0.9))
    # cuerda por debajo de la viga (bucle inferior), con anillas
    m, col = cuerda_mask_y_color(W, H, P + 70*SS, W - P - 70*SS, y1 - 4*SS, 22*SS)
    cv.shadow(m, 4*SS, (0, 4*SS), 0.5); cv.layer(m, col)
    for x in (P + 150*SS, W - P - 150*SS):
        anilla(cv, W, H, x, y1 - 4*SS, 20*SS, 6*SS, 4)
    for x in (P + 34*SS, W - P - 34*SS):   # sellos de lacre en los extremos
        s = circ(W, H, x, H/2, 40*SS); cv.shadow(s, 5*SS, (0, 5*SS), 0.5); cv.layer(s, sh("cera", s, 10*SS, 5, 0.8))
        a = anillo(W, H, x, H/2, 24*SS, 29*SS); cv.layer(a, np.broadcast_to(hx("#4A1410"), (H, W, 3)), 0.6)
        n = circ(W, H, x, H/2, 9*SS); cv.layer(n, sh("laton", n, 4*SS, 6, 1.0))
    im = cv.image(SS)
    reg("cabecera_comba", im, "Cabecera = viga de nogal con cuerda trenzada y anillas, sellos de lacre en los extremos. Título encima (rótulo crema). 9-slice horizontal.",
        "Slice", (220, 60, 640, 120), 22)

def cinta_cuerda():
    W, H = 200*SS, 40*SS; cv = Canvas(W, H)
    m, col = cuerda_mask_y_color(W, H, -20*SS, W + 20*SS, H/2, 22*SS); cv.layer(m, col)
    reg("cinta_cuerda", cv.image(SS), "Cuerda trenzada horizontal (separador decorativo). ScaleType Tile, TileSize = (100, 20) a 1x.", "Tile")

# ================================================================= 2. cuentas del compás
def cuentas():
    S = 112*SS
    def base(): return Canvas(S, S)
    cv = base(); m = circ(S, S, S/2, S/2, 46*SS); cv.layer(m, sh("laton", m, 6*SS, 1, 0.9))
    h = circ(S, S, S/2, S/2, 36*SS); cv.layer(h, sh("hueco", h, 4*SS, 2, -0.5, inner_shadow(h, 6*SS, 0.7, (0, 4*SS))))
    reg("cuenta_hueco", cv.image(SS), "Hueco de un tiempo en la barra del compás (vacío/pasado).", "Fit")
    # salto (crema con anilla de latón) — tiempo normal: ¡salta!
    cv = base(); m = circ(S, S, S/2, S/2 + 2*SS, 34*SS); cv.shadow(m, 3*SS, (0, 3*SS), 0.5); cv.layer(m, sh("parche", m, 14*SS, 3, 0.9))
    r_ = anillo(S, S, S/2, S/2 + 2*SS, 26*SS, 34*SS); cv.layer(r_, sh("laton", r_, 4*SS, 4, 1.0))
    c = circ(S, S, S/2, S/2 + 2*SS, 9*SS); cv.layer(c, sh("laton", c, 4*SS, 5, 1.1))
    hl = circ(S, S, S/2 - 10*SS, S/2 - 10*SS, 9*SS); cv.layer(ndimage.gaussian_filter(hl, 3*SS), np.broadcast_to(hx("#FFF4E0"), (S, S, 3)), 0.55)
    reg("cuenta_salto", cv.image(SS), "Tiempo normal = SALTA (cuenta crema con anilla de latón). Va dentro de cuenta_hueco.", "Fit")
    # silencio (lacre rojo con barra horizontal hundida) — ¡no saltes!
    cv = base(); m = circ(S, S, S/2, S/2 + 2*SS, 36*SS); cv.shadow(m, 3*SS, (0, 3*SS), 0.5); cv.layer(m, sh("cera", m, 14*SS, 3, 0.8))
    bar = rrect_mask(S, S, (S/2 - 20*SS, S/2 - 4*SS, S/2 + 20*SS, S/2 + 8*SS), 5*SS)
    cv.layer(bar, np.broadcast_to(hx("#3A0E0A"), (S, S, 3))*bevel_shade(bar, 3*SS, -0.8)[..., None], 0.85)
    hl = circ(S, S, S/2 - 11*SS, S/2 - 11*SS, 8*SS); cv.layer(ndimage.gaussian_filter(hl, 3*SS), np.broadcast_to(hx("#FFD6C8"), (S, S, 3)), 0.4)
    reg("cuenta_silencio", cv.image(SS), "Tiempo de SILENCIO = no saltes (lacre rojo con ranura). Va dentro de cuenta_hueco.", "Fit")
    # doble (dos cuentas pequeñas juntas)
    cv = base()
    for dx in (-15, 15):
        m = circ(S, S, S/2 + dx*SS, S/2 + 2*SS, 17*SS); cv.shadow(m, 2*SS, (0, 2*SS), 0.5); cv.layer(m, sh("parche", m, 8*SS, 6 + dx, 0.9))
        r_ = anillo(S, S, S/2 + dx*SS, S/2 + 2*SS, 12*SS, 17*SS); cv.layer(r_, sh("laton", r_, 3*SS, 7, 1.0))
    reg("cuenta_doble", cv.image(SS), "Tiempo a DOBLE (dos saltitos: dos cuentas pequeñas). Va dentro de cuenta_hueco.", "Fit")
    cv = base(); ring = anillo(S, S, S/2, S/2, 40*SS, 50*SS); cv.layer(ndimage.gaussian_filter(ring, 4*SS)*1.4, np.broadcast_to(hx("#FFD890"), (S, S, 3)), 1.0)
    reg("cuenta_activa", cv.image(SS), "Halo del tiempo que suena ahora (encima del hueco). Anim: latido.", "Fit")
    cv = base(); ring = anillo(S, S, S/2, S/2, 40*SS, 50*SS); cv.layer(ndimage.gaussian_filter(ring, 4*SS)*1.4, np.broadcast_to(hx("#FF6A50"), (S, S, 3)), 1.0)
    reg("cuenta_activa_silencio", cv.image(SS), "Halo rojo del tiempo de silencio que suena ahora. Anim: latido.", "Fit")
    cv = base(); gl = ndimage.gaussian_filter(circ(S, S, S/2, S/2, 40*SS), 8*SS); cv.layer(np.clip(gl*1.5, 0, 1), np.broadcast_to(hx("#F2C66E"), (S, S, 3)), 0.85)
    reg("cuenta_superada", cv.image(SS), "Brillo dorado del tiempo superado (detrás de la cuenta).", "Fit")
    # cursor (aguja de metrónomo de latón apuntando abajo)
    W, H = 48*SS, 44*SS; cv = Canvas(W, H)
    m = poly(W, H, [(6*SS, 4*SS), (W - 6*SS, 4*SS), (W/2, H - 4*SS)]); cv.shadow(m, 2*SS, (0, 2*SS), 0.5); cv.layer(m, sh("laton", m, 5*SS, 8, 0.9))
    reg("compas_cursor", cv.image(SS), "Aguja de latón sobre el tiempo actual (se desliza de cuenta en cuenta al compás).", "Fit")

# ================================================================= 3. avisos (silencio, doble tiempo, tempo)
def avisos():
    W, H, P = 680*SS, 160*SS, 22*SS
    def cinta(kind, glow, borde="laton", picos=True):
        cv = Canvas(W, H); cx, cy = W/2, H/2
        if glow:
            g = ndimage.gaussian_filter(rrect_mask(W, H, (P + 20*SS, P + 16*SS, W - P - 20*SS, H - P - 16*SS), 30*SS), 16*SS)
            cv.layer(np.clip(g*1.6, 0, 1), np.broadcast_to(hx(glow), (H, W, 3)), 0.75)
        pts = [(P, cy - 40*SS), (P + 60*SS, cy - 40*SS), (P + 60*SS, cy + 40*SS), (P, cy + 40*SS), (P + 24*SS, cy)]
        for sgn in (-1, 1):
            q = [(cx + sgn*(cx - x), y) for x, y in pts]; m = poly(W, H, q); cv.layer(m, sh(kind, m, 4*SS, 2, 0.5)*0.7)
        body = rrect_mask(W, H, (P + 46*SS, cy - 54*SS, W - P - 46*SS, cy + 54*SS), 16*SS)
        cv.shadow(body, 6*SS, (0, 6*SS), 0.5); cv.layer(body, sh(kind, body, 6*SS, 4, 0.5))
        i1 = rrect_mask(W, H, (P + 56*SS, cy - 44*SS, W - P - 56*SS, cy + 44*SS), 10*SS)
        i2 = rrect_mask(W, H, (P + 61*SS, cy - 39*SS, W - P - 61*SS, cy + 39*SS), 8*SS)
        cv.layer(np.clip(i1 - i2, 0, 1), sh(borde, np.clip(i1 - i2, 0, 1), 2*SS, 5, 0.9))
        for x in (P + 80*SS, W - P - 80*SS):
            m = circ(W, H, x, cy, 9*SS); cv.layer(m, sh("laton", m, 4*SS, 6, 1.1))
        return cv.image(SS)
    reg("aviso_silencio", cinta("cera", "#FF5A40"), "Cinta de lacre del aviso '¡SILENCIO!' (no saltes). Texto encima (rótulo crema). Anim: sacudida + latido.", "Fit")
    reg("aviso_doble", cinta("laton", "#FFD27A", borde="madera_oscura"), "Cinta de latón '¡DOBLE TIEMPO!' / '¡TEMPO ARRIBA!'. Texto encima (rótulo tinta).", "Fit")
    # viñeta roja de silencio (9-slice 1:1)
    S = 512; yy, xx = np.mgrid[0:S, 0:S].astype(float)
    d = np.minimum.reduce([xx, yy, S - 1 - xx, S - 1 - yy])/150.0; a = np.clip(1 - d, 0, 1)**2.2
    im = np.zeros((S, S, 4), np.uint8); im[..., 0] = 200; im[..., 1] = (40 + 30*(1 - a)).astype(np.uint8); im[..., 2] = 30; im[..., 3] = (a*220).astype(np.uint8)
    Image.fromarray(im, "RGBA").save(f"{OUT}/png/silencio_borde.png")
    IDX["silencio_borde"] = dict(archivo="png/silencio_borde.png", w=S, h=S, uso="Viñeta roja de pantalla durante los silencios (ImageTransparency 0.25-0.6). SliceScale 1.",
                                 ScaleType="Slice", SliceCenter=[160, 160, 352, 352], pad=0)

# ================================================================= 4. dial de racha / tempo
def dial():
    S = 210*SS; c = S/2
    cv = Canvas(S, S)
    m = circ(S, S, c, c, 98*SS); cv.shadow(m, 6*SS, (0, 6*SS), 0.55); cv.layer(m, sh("madera_premium", m, 8*SS, 3, 0.6))
    a = anillo(S, S, c, c, 88*SS, 96*SS); cv.layer(a, sh("laton", a, 3*SS, 4, 0.9))
    h = circ(S, S, c, c, 56*SS); cv.layer(h, sh("madera_oscura", h, 4*SS, 5, -0.4, inner_shadow(h, 6*SS, 0.6, (0, 4*SS))))
    a2 = anillo(S, S, c, c, 56*SS, 62*SS); cv.layer(a2, sh("laton", a2, 2*SS, 6, 0.9))
    for k in range(8):   # 8 huecos de segmento
        ang = -math.pi/2 + 2*math.pi*k/8
        seg = segmento(S, c, ang, 66*SS, 84*SS, 0.62)
        cv.layer(seg, sh("hueco", seg, 3*SS, 7 + k, -0.5, inner_shadow(seg, 3*SS, 0.6, (0, 2*SS))))
    reg("dial_racha", cv.image(SS), "Dial de racha: 8 huecos = 8 saltos hasta que sube el tempo. Nº de saltos en el centro (rótulo crema). Arriba derecha.", "Fit")
    cv = Canvas(S, S); seg = segmento(S, c, -math.pi/2, 66*SS, 84*SS, 0.62)
    cv.layer(np.clip(ndimage.gaussian_filter(seg, 4*SS)*1.3, 0, 1), np.broadcast_to(hx("#FFD27A"), (S, S, 3)), 0.6)
    cv.layer(seg, sh("laton", seg, 4*SS, 9, 1.0))
    reg("dial_segmento", cv.image(SS), "Segmento encendido (a las 12). Mismo tamaño que dial_racha: duplica y rota k*45° (Rotation) para el salto k.", "Fit")
    cv = Canvas(S, S); g = ndimage.gaussian_filter(circ(S, S, c, c, 92*SS), 12*SS); cv.layer(np.clip(g*1.6, 0, 1)*(1 - circ(S, S, c, c, 60*SS)*0.6), np.broadcast_to(hx("#FFC870"), (S, S, 3)), 0.9)
    reg("dial_brillo", cv.image(SS), "Halo del dial al completar 8 (sube el tempo). Anim: destello.", "Fit")
def segmento(S, c, ang, r0, r1, ancho):
    pts = []
    for t in np.linspace(-ancho/2, ancho/2, 12): pts.append((c + r1*math.cos(ang + t*2*math.pi/8), c + r1*math.sin(ang + t*2*math.pi/8)))
    for t in np.linspace(ancho/2, -ancho/2, 12): pts.append((c + r0*math.cos(ang + t*2*math.pi/8), c + r0*math.sin(ang + t*2*math.pi/8)))
    return ndimage.gaussian_filter(poly(S, S, pts), 0.8*SS)

# ================================================================= 5. cola, banner de eliminado, podio, cuenta atrás
def cola():
    S = 104*SS; c = S/2
    for est in ("vacia", "ocupada", "tu"):
        cv = Canvas(S, S)
        if est == "tu":
            g = ndimage.gaussian_filter(circ(S, S, c, c, 46*SS), 6*SS); cv.layer(np.clip(g*1.8, 0, 1), np.broadcast_to(hx("#FFD27A"), (S, S, 3)), 0.9)
        m = circ(S, S, c, c, 42*SS); cv.shadow(m, 3*SS, (0, 3*SS), 0.5)
        # aro de cuerda (anillo trenzado)
        ring = anillo(S, S, c, c, 32*SS, 42*SS)
        ang = np.arctan2(*np.mgrid[0:S, 0:S][::-1] - c)
        hebra = (np.sin(ang*18) > 0).astype(float)
        col = np.where(hebra[..., None] > 0.5, hx(CUE), hx(CUE2))*bevel_shade(ring, 4*SS, 0.7)[..., None]
        cv.layer(ring, col)
        inner = circ(S, S, c, c, 32*SS)
        cv.layer(inner, sh("madera_oscura" if est == "vacia" else "pergamino", inner, 4*SS, 3, -0.3, inner_shadow(inner, 5*SS, 0.5, (0, 3*SS))))
        if est != "vacia":   # silueta de saltador
            d = Image.new("L", (S, S), 0); dr = ImageDraw.Draw(d)
            dr.ellipse((c - 9*SS, c - 26*SS, c + 9*SS, c - 8*SS), fill=255)
            dr.rounded_rectangle((c - 15*SS, c - 6*SS, c + 15*SS, c + 22*SS), radius=12*SS, fill=255)
            mm = np.asarray(d, float)/255*inner; cv.layer(mm, np.broadcast_to(hx("#7E2E25" if est == "tu" else "#624A34"), (S, S, 3)), 0.9)
        anilla(cv, S, S, c, c + 42*SS, 9*SS, 3*SS, 5, vertical=False)
        reg(f"cola_ranura_{est}", cv.image(SS), f"Ranura de la cola ({est}): aro de cuerda; {'vacía' if est == 'vacia' else 'con saltador' if est == 'ocupada' else 'TÚ (halo dorado)'}. Nombre debajo (Nunito).", "Fit")

def banner_eliminado():
    W, H, P = 780*SS, 190*SS, 24*SS; cv = Canvas(W, H); cy = H/2
    body = rrect_mask(W, H, (P + 30*SS, cy - 60*SS, W - P - 30*SS, cy + 60*SS), 18*SS)
    cv.shadow(body, 8*SS, (0, 8*SS), 0.55); cv.layer(body, sh("pizarra", body, 6*SS, 3, 0.5))
    i1 = rrect_mask(W, H, (P + 42*SS, cy - 48*SS, W - P - 42*SS, cy + 48*SS), 12*SS); i2 = rrect_mask(W, H, (P + 47*SS, cy - 43*SS, W - P - 47*SS, cy + 43*SS), 9*SS)
    cv.layer(np.clip(i1 - i2, 0, 1), sh("madera_media", np.clip(i1 - i2, 0, 1), 2*SS, 4, 0.8))
    # cuerda enredada: dos tramos que cruzan la cinta por los extremos con un nudo
    for sgn in (-1, 1):
        x0 = W/2 + sgn*(W/2 - P - 10*SS)
        m, col = cuerda_mask_y_color(W, H, min(x0, x0 - sgn*170*SS), max(x0, x0 - sgn*170*SS), cy + 50*SS, 18*SS)
        cv.layer(m, col)
        k = circ(W, H, x0 - sgn*150*SS, cy + 50*SS, 18*SS); cv.shadow(k, 3*SS, (0, 3*SS), 0.5)
        hebra = (np.sin(np.arctan2(*np.mgrid[0:H, 0:W][::-1] - np.array([x0 - sgn*150*SS, cy + 50*SS])[:, None, None])*7) > 0).astype(float)
        cv.layer(k, np.where(hebra[..., None] > 0.5, hx(CUE), hx(CUE2))*bevel_shade(k, 6*SS, 0.8)[..., None])
    reg("banner_eliminado", cv.image(SS), "Cinta de pizarra '¡Te enredaste!' con cuerda anudada en los extremos. Texto encima (rótulo crema + Nunito). Arriba al centro bajo la barra.", "Fit")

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
        m2, col = cuerda_mask_y_color(W, H, x0 + 14*SS, x1 - 14*SS, y0 + 22*SS, 10*SS); cv.layer(m2, col)
    reg("podio", cv.image(SS), "Podio de 3 cajones (2º izq, 1º centro, 3º der) con sello en cada uno (número encima en rótulo). Nombres y saltos encima de cada cajón.", "Fit")

def cuenta_cuerda():
    S = 520*SS; c = S/2; cv = Canvas(S, S)
    m = circ(S, S, c, c, 236*SS); cv.shadow(m, 10*SS, (0, 10*SS), 0.6)
    ring = anillo(S, S, c, c, 196*SS, 238*SS)
    yy, xx = np.mgrid[0:S, 0:S]; ang = np.arctan2(yy - c, xx - c); rr = np.hypot(yy - c, xx - c)
    hebra = (np.sin(ang*40 + rr/(10*SS)) > 0).astype(float)
    col = np.where(hebra[..., None] > 0.5, hx(CUE), hx(CUE2))*bevel_shade(ring, 16*SS, 0.8)[..., None]
    cv.layer(ring, col)
    p = circ(S, S, c, c, 198*SS); cv.layer(p, sh("parche", p, 16*SS, 3, 0.3, inner_shadow(p, 14*SS, 0.45, (0, 8*SS))))
    r_ = anillo(S, S, c, c, 150*SS, 155*SS); cv.layer(r_, np.broadcast_to(hx("#B8A47E"), (S, S, 3)), 0.6)
    for k in range(4):
        a = math.pi/4 + k*math.pi/2; anilla(cv, S, S, c + 217*SS*math.cos(a), c + 217*SS*math.sin(a), 30*SS, 9*SS, 4 + k, vertical=False)
    reg("cuenta_cuerda", cv.image(SS), "Aro de cuerda trenzada con parche crema para la cuenta 3-2-1 (número encima, rótulo tinta, ~60% del alto).", "Fit")

def teclas():
    W, H = 260*SS, 84*SS; cv = Canvas(W, H)
    m = rrect_mask(W, H, (6*SS, 6*SS, W - 6*SS, H - 10*SS), 18*SS); cv.shadow(m, 3*SS, (0, 4*SS), 0.55)
    cv.layer(m, sh("madera_oscura", m, 5*SS, 3, 0.5))
    t = rrect_mask(W, H, (14*SS, 10*SS, W - 14*SS, H - 22*SS), 14*SS); cv.layer(t, sh("pergamino", t, 6*SS, 4, 0.5))
    reg("tecla_espacio", cv.image(SS), "Tecla ESPACIO (texto 'Espacio' encima, Nunito tinta). Sólo escritorio.", "Fit")
    S = 84*SS; cv = Canvas(S, S); m = circ(S, S, S/2, S/2, 36*SS); cv.shadow(m, 3*SS, (0, 4*SS), 0.55)
    cv.layer(m, sh("madera_oscura", m, 6*SS, 5, 0.5)); t = circ(S, S, S/2, S/2 - 3*SS, 28*SS); cv.layer(t, sh("laton", t, 6*SS, 6, 0.8))
    reg("tecla_redonda", cv.image(SS), "Botón redondo de mando (letra 'A' encima en rótulo tinta). Sólo con mando.", "Fit")

# ================================================================= 6. iconos (blancos)
def ic_saltador(dr, k, S):
    dr.ellipse((50*k, 6*k, 78*k, 34*k), fill=255)
    dr.polygon([(46*k, 40*k), (82*k, 40*k), (86*k, 76*k), (42*k, 76*k)], fill=255)
    dr.line([(48*k, 46*k), (22*k, 28*k)], fill=255, width=int(11*k)); dr.line([(80*k, 46*k), (106*k, 28*k)], fill=255, width=int(11*k))
    dr.line([(52*k, 74*k), (40*k, 100*k)], fill=255, width=int(13*k)); dr.line([(76*k, 74*k), (88*k, 100*k)], fill=255, width=int(13*k))
    dr.arc((6*k, 60*k, 122*k, 140*k), 200, 340, fill=255, width=int(7*k))
def ic_caido(dr, k, S):
    dr.ellipse((10*k, 70*k, 36*k, 96*k), fill=255)
    dr.rounded_rectangle((38*k, 70*k, 92*k, 96*k), radius=12*k, fill=255)
    dr.line([(92*k, 84*k), (118*k, 100*k)], fill=255, width=int(11*k)); dr.line([(90*k, 78*k), (116*k, 62*k)], fill=255, width=int(11*k))
    for a, b in (((20, 30), (60, 50)), ((40, 20), (96, 56)), ((70, 26), (30, 60))):
        dr.line([(a[0]*k, a[1]*k), (b[0]*k, b[1]*k)], fill=255, width=int(5*k))
def ic_cuerda(dr, k, S):
    dr.arc((14*k, 20*k, 114*k, 120*k), 200, 340, fill=255, width=int(10*k))
    dr.rounded_rectangle((6*k, 40*k, 26*k, 96*k), radius=8*k, fill=255); dr.rounded_rectangle((102*k, 40*k, 122*k, 96*k), radius=8*k, fill=255)
def ic_campana(dr, k, S):
    dr.polygon([(64*k, 12*k), (88*k, 26*k), (96*k, 84*k), (110*k, 96*k), (18*k, 96*k), (32*k, 84*k), (40*k, 26*k)], fill=255)
    dr.ellipse((54*k, 98*k, 74*k, 118*k), fill=255); dr.ellipse((58*k, 4*k, 70*k, 16*k), fill=255)
def ic_silbato(dr, k, S):
    dr.ellipse((14*k, 44*k, 78*k, 108*k), fill=255); dr.rectangle((46*k, 44*k, 116*k, 70*k), fill=255)
    dr.ellipse((32*k, 62*k, 60*k, 90*k), fill=0); dr.rectangle((60*k, 34*k, 76*k, 46*k), fill=255)
    dr.line([(84*k, 30*k), (96*k, 14*k)], fill=255, width=int(6*k)); dr.line([(100*k, 34*k), (116*k, 24*k)], fill=255, width=int(6*k))
def ic_cronometro(dr, k, S):
    dr.ellipse((16*k, 24*k, 112*k, 120*k), outline=255, width=int(12*k)); dr.rectangle((54*k, 6*k, 74*k, 20*k), fill=255)
    dr.line([(64*k, 72*k), (64*k, 44*k)], fill=255, width=int(10*k)); dr.line([(64*k, 72*k), (84*k, 84*k)], fill=255, width=int(8*k))
    dr.line([(98*k, 24*k), (110*k, 12*k)], fill=255, width=int(9*k))
def ic_silencio(dr, k, S):
    # campana con aspa (no suena): silencio
    ic_campana(dr, k*0.86, S); dr.line([(14*k, 14*k), (114*k, 114*k)], fill=0, width=int(20*k)); dr.line([(14*k, 14*k), (114*k, 114*k)], fill=255, width=int(10*k))
def ic_grupo(dr, k, S):
    for dx, s in ((-30, 0.8), (30, 0.8), (0, 1.0)):
        cx = 64 + dx; r = 15*s; y = 30 if dx == 0 else 40
        dr.ellipse(((cx - r)*k, y*k, (cx + r)*k, (y + 2*r)*k), fill=255); dr.rounded_rectangle(((cx - 24*s)*k, (y + 2*r + 4)*k, (cx + 24*s)*k, 112*k), radius=int(20*s*k), fill=255)
def iconos():
    base = dict(solo=T.ic_solo, corona=T.ic_corona, cerrar=T.ic_cerrar, salir=T.ic_salir, reglas=T.ic_reglas, reloj=T.ic_reloj,
                estrella=T.ic_estrella, metronomo=T.ic_metronomo, nota=T.ic_nota, fuego=T.ic_fuego)
    nuevos = dict(saltador=ic_saltador, caido=ic_caido, cuerda=ic_cuerda, campana=ic_campana, silbato=ic_silbato, cronometro=ic_cronometro,
                  silencio=ic_silencio, grupo=ic_grupo)
    for n, f in list(base.items()) + list(nuevos.items()): T.icono(n, f)

if __name__ == "__main__":
    paneles(); cabecera(); cinta_cuerda(); T.botones(); cuentas(); avisos(); dial(); cola(); banner_eliminado(); podio(); cuenta_cuerda(); teclas()
    T.cuenta_aro(); del IDX["cuenta_aro"]; os.remove(f"{OUT}/png/cuenta_aro.png")     # sólo se conserva cuenta_destello
    T.sellos(); T.cinta_resultado(); T.separador(); T.etiqueta_record(); iconos()
    json.dump(IDX, open(f"{OUT}/png_index.json", "w"), indent=1, ensure_ascii=False)
    print(len(IDX), "piezas")
