# Piezas PNG del UI del Tambor del Compás (@2x, sin texto horneado). Identidad propia: tambor (parche crema, casco granate,
# aros y tachuelas de latón, cordaje en V) sobre el kit v5 (nogal + pergamino + latón). Escribe ui/png + ui/png_index.json
import sys, os, json, math, shutil
sys.path.insert(0, "/workspace/mixing-line-v5/carga-y-ruleta/_scripts")
from lib5 import *
import lib as LIB
from lib import plaque
OUT = "/workspace/mixing-line-v5/minijuegos-ritmo/1-tambor/ui"
TAB = "/workspace/mixing-line-v5/juegos-mesa-v5/tablero-v5"
IDX = {}
SS = 2
def reg(nombre, im, uso, st="Fit", sc=None, pad=0, sub=""):
    p = f"png/{sub}{nombre}.png"; im.save(f"{OUT}/{p}")
    IDX[nombre] = dict(archivo=p, w=im.width, h=im.height, uso=uso, ScaleType=st, SliceCenter=list(map(int, sc)) if sc else None, pad=pad)
# ---- materiales sobrios propios
_mat = LIB.material
def material2(kind, w, h, seed=0):
    if kind == "laton":
        m = _mat("oro", w, h, seed); g = m.mean(axis=2, keepdims=True); return m*0.72 + g*0.28*np.array([1.0, 0.92, 0.78])
    if kind == "cera":
        y = np.linspace(0, 1, h)[:, None]; a, b = hx("#9A3A2F"), hx("#5E1E18")
        m = np.broadcast_to((a*(1-y) + b*y).reshape(h, 1, 3), (h, w, 3)).copy(); return m*(0.94 + 0.1*noise(w, h, 7, seed))[..., None]
    if kind == "parche":
        m = _mat("pergamino", w, h, seed); return m*np.array([1.0, 0.97, 0.9])*1.02
    if kind == "cobre":
        m = _mat("oro", w, h, seed)*np.array([0.86, 0.6, 0.47]); g = m.mean(axis=2, keepdims=True); return m*0.7 + g*0.3
    if kind == "pizarra":
        return np.broadcast_to(hx("#3A3430"), (h, w, 3)).copy()*(0.85 + 0.25*noise(w, h, 9, seed))[..., None]
    return _mat(kind, w, h, seed)
LIB.material = material2
import lib5; lib5.material = material2
def sh(kind, mask, bev, seed=0, st=0.55, extra=None):
    h, w = mask.shape; m = material2(kind, w, h, seed)*bevel_shade(mask, bev, st)[..., None]
    return m*extra[..., None] if extra is not None else m
def circ(W, H, cx, cy, r): return ellipse_mask(W, H, (cx - r, cy - r, cx + r, cy + r))
def anillo(W, H, cx, cy, r0, r1): return np.clip(circ(W, H, cx, cy, r1) - circ(W, H, cx, cy, r0), 0, 1)
def poly(W, H, pts): return poly_mask(W, H, pts)
def tachuelas(cv, W, H, cx, cy, r, n, tam, seed=0, a0=0.0):
    for k in range(n):
        a = a0 + 2*math.pi*k/n; x, y = cx + r*math.cos(a), cy + r*math.sin(a)
        m = circ(W, H, x, y, tam); cv.layer(m, sh("laton", m, tam*0.7, seed + k, 0.9))

# ================================================================= 1. paneles y cabeceras
def paneles():
    im, sl = plaque(780, 780, r=40, frame="madera_premium", inner="madera_media", border=40, trim="laton", trim_w=6, ss=2, pad=50, seed=3)
    reg("panel_tambor", im, "Panel de nogal con filete de latón (menú/ajustes). 9-slice.", "Slice", (sl*1, sl, im.width - sl, im.height - sl), 50)
    im, sl = plaque(880, 880, r=36, frame="madera_premium", inner="pergamino", border=36, trim="laton", trim_w=6, ss=2, pad=50, seed=8)
    reg("resultado_tarjeta", im, "Tarjeta de resultados: pergamino enmarcado en nogal. 9-slice.", "Slice", (sl, sl, im.width - sl, im.height - sl), 50)
    im, sl = plaque(660, 480, r=26, frame="madera_oscura", inner="pergamino", border=22, trim=None, ss=2, pad=30, seed=5, studs=True)
    reg("tarjeta_reglas", im, "Tarjeta de 'cómo se juega' (pergamino, nogal). 9-slice.", "Slice", (sl, sl, im.width - sl, im.height - sl), 30)
    im, sl = plaque(840, 150, r=30, frame="madera_premium", inner="madera_oscura", border=22, trim="laton", trim_w=4, ss=2, pad=30, seed=11)
    reg("hud_barra", im, "Barra superior del HUD (frase, puntos). 9-slice.", "Slice", (sl, sl, im.width - sl, im.height - sl), 30)
    im, sl = plaque(520, 208, r=28, frame="madera_premium", inner="madera_media", border=18, trim="laton", trim_w=4, ss=2, pad=26, seed=13)
    reg("placa_puntos", im, "Placa pequeña de puntos/récord. 9-slice.", "Slice", (sl, sl, im.width - sl, im.height - sl), 26)
    for est, glow, inner in (("normal", None, "pergamino"), ("seleccionado", "#E0A050", "pergamino")):
        im, sl = plaque(460, 170, r=28, frame="madera_clara" if est == "normal" else "cera", inner=inner, border=16, trim="laton", trim_w=4 if est == "normal" else 6,
                        ss=2, pad=36, seed=17, glow=glow, studs=est == "seleccionado")
        reg(f"boton_modo_{est}", im, f"Tarjeta de modo (Solo/Dúo) — {est}. 9-slice.", "Slice", (sl, sl, im.width - sl, im.height - sl), 36)
    for est, glow, frame in (("escucha", None, "madera_premium"), ("tuyo", "#E8B060", "cera")):
        im, sl = plaque(940, 184, r=56, frame=frame, inner="madera_oscura" if est == "escucha" else "madera_media", border=14, trim="laton", trim_w=4,
                        ss=2, pad=36, seed=19, glow=glow, studs=False)
        reg(f"turno_{est}", im, f"Indicador de turno ({'el golem toca: escucha' if est == 'escucha' else 'tu turno'}). 9-slice.", "Slice",
            (sl + 20, sl, im.width - sl - 20, im.height - sl), 36)

def cabecera():
    W, H, P = 900*SS, 240*SS, 24*SS
    cv = Canvas(W, H); y0, y1 = P + 20*SS, H - P - 20*SS
    body = rrect_mask(W, H, (P, y0, W - P, y1), 22*SS)
    cv.shadow(body, 8*SS, (0, 8*SS), 0.55)
    y = np.linspace(0, 1, H)[:, None, None]
    cil = 0.72 + 0.5*np.exp(-((y - 0.42)/0.22)**2)                      # brillo de casco cilíndrico
    cv.layer(body, sh("cera", body, 6*SS, 2, 0.5)*cil)
    for yy in (y0 + 4*SS, y1 - 30*SS):
        m = rrect_mask(W, H, (P - 6*SS, yy, W - P + 6*SS, yy + 26*SS), 10*SS); cv.layer(m, sh("laton", m, 4*SS, 4, 0.9))
        for x in list(np.linspace(P + 40*SS, P + 130*SS, 3)) + list(np.linspace(W - P - 130*SS, W - P - 40*SS, 3)):
            mm = circ(W, H, x, yy + 13*SS, 7*SS); cv.layer(mm, sh("laton", mm, 4*SS, 6, 1.2))
    # cordaje en V sólo en los extremos (zona no estirable)
    d = Image.new("L", (W, H), 0); dr = ImageDraw.Draw(d)
    for base in (P + 34*SS, W - P - 34*SS):
        for k in range(4):   # columnas de tensores (no letras): barras verticales con tuerca
            x = base + (k*26*SS if base < W/2 else -k*26*SS)
            dr.rounded_rectangle((x - 3*SS, y0 + 36*SS, x + 3*SS, y1 - 36*SS), radius=3*SS, fill=255)
    m = np.asarray(d, float)/255; cv.layer(m, np.broadcast_to(hx("#D9C79E"), (H, W, 3))*bevel_shade(m, 3*SS, 0.8)[..., None])
    im = cv.image(SS)
    reg("cabecera_tambor", im, "Cabecera = casco de tambor granate con aros de latón (título del juego). 9-slice horizontal.", "Slice", (190, 70, 710, 170), 24)

def cordaje():
    W, H = 160*SS, 48*SS; cv = Canvas(W, H)
    d = Image.new("L", (W, H), 0); dr = ImageDraw.Draw(d)
    dr.line([(0, 10*SS), (40*SS, 38*SS), (80*SS, 10*SS), (120*SS, 38*SS), (160*SS, 10*SS)], fill=255, width=6*SS)
    m = np.asarray(d, float)/255; cv.layer(m, np.broadcast_to(hx("#D9C79E"), (H, W, 3))*bevel_shade(m, 3*SS, 0.8)[..., None])
    for x, y in ((0, 8), (80, 8), (160, 8), (40, 40), (120, 40)):
        mm = circ(W, H, x*SS, y*SS, 6*SS); cv.layer(mm, sh("laton", mm, 3*SS, 1, 1.0))
    reg("cinta_cordaje", cv.image(SS), "Cordaje en V con ojales de latón (borde decorativo). ScaleType Tile, TileSize = (80, 24) a 1x.", "Tile")

# ================================================================= 2. botones (kit tablero) + botón de cera propio
def botones():
    os.makedirs(f"{OUT}/png/botones", exist_ok=True)
    tj = json.load(open(f"{TAB}/png_index.json"))
    for cara in ("oro", "madera", "pergamino"):
        for est in ("normal", "hover", "presionado", "desactivado"):
            k = f"boton_{cara}_{est}"
            if k in tj:
                shutil.copy(f"{TAB}/{tj[k]['archivo']}", f"{OUT}/png/botones/{k}.png")
                IDX[k] = dict(tj[k]); IDX[k]["archivo"] = f"png/botones/{k}.png"; IDX[k]["uso"] = "(kit tablero-v5) " + tj[k]["uso"]
    # cera: recoloreado del botón de oro (luminancia -> rampa granate) -> CTA "¡Empezar!" / "Otra vez"
    ramp = [hx("#260C09"), hx("#561C15"), hx("#7E3024"), hx("#A35640"), hx("#D9AE8E")]
    for est in ("normal", "hover", "presionado", "desactivado"):
        k0 = f"boton_oro_{est}"
        if k0 not in tj: continue
        im = Image.open(f"{TAB}/{tj[k0]['archivo']}").convert("RGBA"); a = np.asarray(im, float)
        L = (a[..., :3]@np.array([0.3, 0.55, 0.15]))/255
        if est == "desactivado":
            out = a.copy()
        else:
            # conserva el filete de latón (zonas muy saturadas/amarillas brillantes) y recolorea el cuerpo
            t = np.clip(L*0.95, 0, 1)*(len(ramp) - 1); i = np.clip(t.astype(int), 0, len(ramp) - 2); f = (t - i)[..., None]
            col = np.array(ramp)[i]*(1 - f) + np.array(ramp)[i + 1]*f
            sat = (a[..., :3].max(2) - a[..., :3].min(2))/255
            keep = np.clip((L - 0.62)*4, 0, 1)*np.clip((sat - 0.25)*3, 0, 1)
            if est == "hover": col = col*1.08
            out = a.copy(); out[..., :3] = col*(1 - keep[..., None]) + a[..., :3]*keep[..., None]*0.9
        k = f"boton_cera_{est}"
        Image.fromarray(np.clip(out, 0, 255).astype(np.uint8), "RGBA").save(f"{OUT}/png/botones/{k}.png")
        IDX[k] = dict(tj[k0]); IDX[k]["archivo"] = f"png/botones/{k}.png"; IDX[k]["uso"] = f"Botón de cera granate (llamada principal) — {est}. 9-slice."

# ================================================================= 3. botones de juego PUM / TAC
def boton_pum(est):
    W, H = 400*SS, 420*SS; cv = Canvas(W, H); cx = W/2
    off = 14*SS if est == "presionado" else 0
    r = 165*SS; cy = 175*SS + off; prof = 52*SS - off
    casco = np.clip(rrect_mask(W, H, (cx - r, cy, cx + r, cy + prof), 1) + circ(W, H, cx, cy + prof, r)*0 , 0, 1)
    lado = np.clip(ellipse_mask(W, H, (cx - r, cy + prof - r*0.55, cx + r, cy + prof + r*0.55)) + rrect_mask(W, H, (cx - r, cy, cx + r, cy + prof), 1), 0, 1)
    cv.shadow(lado, 10*SS, (0, 12*SS if est != "presionado" else 5*SS), 0.6)
    kind = "cera" if est != "desactivado" else "pizarra"
    xg = np.linspace(-1, 1, W)[None, :, None]; cil = 0.65 + 0.45*np.exp(-((xg + 0.25)/0.45)**2)
    cv.layer(lado, sh(kind, lado, 4*SS, 3, 0.4)*cil)
    for yy in (cy + prof*0.55,):
        band = np.clip(ellipse_mask(W, H, (cx - r - 2*SS, yy - r*0.55, cx + r + 2*SS, yy + r*0.55)) - ellipse_mask(W, H, (cx - r - 2*SS, yy - r*0.55 - 10*SS, cx + r + 2*SS, yy + r*0.55 - 10*SS)), 0, 1)
        cv.layer(band, sh("laton" if est != "desactivado" else "pizarra", band, 3*SS, 5, 0.9))
    top = ellipse_mask(W, H, (cx - r, cy - r*0.55, cx + r, cy + r*0.55))
    aro = np.clip(top - ellipse_mask(W, H, (cx - r + 16*SS, cy - r*0.55 + 10*SS, cx + r - 16*SS, cy + r*0.55 - 10*SS)), 0, 1)
    parche = ellipse_mask(W, H, (cx - r + 14*SS, cy - r*0.55 + 9*SS, cx + r - 14*SS, cy + r*0.55 - 9*SS))
    pk = "parche" if est != "desactivado" else "pizarra"
    cv.layer(parche, sh(pk, parche, 10*SS, 7, 0.25, inner_shadow(parche, 8*SS, 0.35, (0, 5*SS))))
    centro = ellipse_mask(W, H, (cx - r*0.48, cy - r*0.26, cx + r*0.48, cy + r*0.26))
    cv.layer(centro, np.broadcast_to(hx("#D6C29A") if est != "desactivado" else hx("#55504A"), (H, W, 3))*bevel_shade(centro, 6*SS, -0.3)[..., None], 0.7)
    sello = ellipse_mask(W, H, (cx - r*0.17, cy - r*0.095, cx + r*0.17, cy + r*0.095))
    cv.layer(sello, sh("cera" if est != "desactivado" else "pizarra", sello, 5*SS, 9, 0.9))
    cv.layer(aro, sh("laton" if est != "desactivado" else "pizarra", aro, 5*SS, 11, 0.9))
    if est != "desactivado":
        for k in range(14):
            a = 2*math.pi*k/14; x, y = cx + (r - 8*SS)*math.cos(a), cy + (r - 8*SS)*0.55*math.sin(a)
            m = circ(W, H, x, y, 5*SS); cv.layer(m, sh("laton", m, 3*SS, 20 + k, 1.2))
    if est == "presionado":   # onda de golpe y brillo cálido sobre el parche
        g = ndimage.gaussian_filter(parche, 18*SS); cv.layer(np.clip(g*1.4, 0, 1)*parche, np.broadcast_to(hx("#FFE4B0"), (H, W, 3)), 0.45)
        ring = np.clip(ellipse_mask(W, H, (cx - r*0.78, cy - r*0.43, cx + r*0.78, cy + r*0.43)) - ellipse_mask(W, H, (cx - r*0.7, cy - r*0.385, cx + r*0.7, cy + r*0.385)), 0, 1)
        cv.layer(ndimage.gaussian_filter(ring, 2*SS), np.broadcast_to(hx("#FFF0D0"), (H, W, 3)), 0.55)
    return cv.image(SS)

def boton_tac(est):
    W, H = 400*SS, 420*SS; cv = Canvas(W, H); cx = W/2
    off = 14*SS if est == "presionado" else 0
    r = 165*SS; cy = 175*SS + off; prof = 52*SS - off
    lado = np.clip(ellipse_mask(W, H, (cx - r, cy + prof - r*0.55, cx + r, cy + prof + r*0.55)) + rrect_mask(W, H, (cx - r, cy, cx + r, cy + prof), 1), 0, 1)
    cv.shadow(lado, 10*SS, (0, 12*SS if est != "presionado" else 5*SS), 0.6)
    xg = np.linspace(-1, 1, W)[None, :, None]; cil = 0.65 + 0.45*np.exp(-((xg + 0.25)/0.45)**2)
    cv.layer(lado, sh("madera_oscura" if est != "desactivado" else "pizarra", lado, 4*SS, 3, 0.4)*cil)
    top = ellipse_mask(W, H, (cx - r, cy - r*0.55, cx + r, cy + r*0.55))
    centro = ellipse_mask(W, H, (cx - r + 46*SS, cy - r*0.55 + 26*SS, cx + r - 46*SS, cy + r*0.55 - 26*SS))
    aro = np.clip(top - centro, 0, 1)
    cv.layer(top, sh("madera_media" if est != "desactivado" else "pizarra", top, 6*SS, 6, 0.4))
    cv.layer(centro, sh("madera_oscura" if est != "desactivado" else "pizarra", centro, 6*SS, 8, 0.3, inner_shadow(centro, 10*SS, 0.6, (0, 6*SS))))
    cv.layer(aro, sh("laton" if est != "desactivado" else "pizarra", aro, 12*SS, 10, 1.0))
    inner_line = np.clip(ellipse_mask(W, H, (cx - r + 20*SS, cy - r*0.55 + 12*SS, cx + r - 20*SS, cy + r*0.55 - 12*SS)) -
                         ellipse_mask(W, H, (cx - r + 26*SS, cy - r*0.55 + 15*SS, cx + r - 26*SS, cy + r*0.55 - 15*SS)), 0, 1)
    cv.layer(inner_line, np.broadcast_to(hx("#4A3420"), (H, W, 3)), 0.6)
    if est != "desactivado":
        for k in range(10):
            a = 2*math.pi*k/10 + 0.3; x, y = cx + (r - 23*SS)*math.cos(a), cy + (r - 23*SS)*0.55*math.sin(a)
            m = circ(W, H, x, y, 6*SS); cv.layer(m, sh("cera", m, 3*SS, 30 + k, 1.0))
    if est == "presionado":
        g = ndimage.gaussian_filter(aro, 10*SS); cv.layer(np.clip(g*2.2, 0, 1), np.broadcast_to(hx("#FFE6A8"), (H, W, 3)), 0.6)
    return cv.image(SS)

def botones_juego():
    for est in ("normal", "presionado", "desactivado"):
        reg(f"boton_pum_{est}", boton_pum(est), f"Botón PUM (parche central del tambor) — {est}. Móvil: botón grande izquierdo; PC tecla F.", "Fit", None, 0)
        reg(f"boton_tac_{est}", boton_tac(est), f"Botón TAC (aro de latón) — {est}. Móvil: botón grande derecho; PC tecla J.", "Fit", None, 0)

# ================================================================= 4. cuentas de la frase, juicios, medidor
def cuentas():
    S = 112*SS
    def base():
        cv = Canvas(S, S); return cv
    cv = base(); m = circ(S, S, S/2, S/2, 46*SS); cv.layer(m, sh("laton", m, 6*SS, 1, 0.9))
    h = circ(S, S, S/2, S/2, 36*SS); cv.layer(h, sh("hueco", h, 4*SS, 2, -0.5, inner_shadow(h, 6*SS, 0.7, (0, 4*SS))))
    reg("cuenta_hueco", cv.image(SS), "Hueco de una nota de la frase (vacío).", "Fit")
    for n, kind, desc in (("cuenta_pum", "cera", "nota PUM (granate)"), ("cuenta_tac", "parche", "nota TAC (crema con aro)")):
        cv = base(); m = circ(S, S, S/2, S/2 + 2*SS, 34*SS); cv.shadow(m, 3*SS, (0, 3*SS), 0.5)
        cv.layer(m, sh(kind, m, 14*SS, 3, 0.9))
        if n == "cuenta_tac":
            r_ = anillo(S, S, S/2, S/2 + 2*SS, 24*SS, 34*SS); cv.layer(r_, sh("laton", r_, 4*SS, 4, 1.0))
        hl = circ(S, S, S/2 - 10*SS, S/2 - 10*SS, 9*SS); cv.layer(ndimage.gaussian_filter(hl, 3*SS), np.broadcast_to(hx("#FFF4E0"), (S, S, 3)), 0.55)
        reg(n, cv.image(SS), f"Cuenta: {desc}. Va dentro de cuenta_hueco.", "Fit")
    cv = base(); m = rrect_mask(S, S, (S/2 - 18*SS, S/2 - 5*SS, S/2 + 18*SS, S/2 + 5*SS), 4*SS); cv.layer(m, sh("laton", m, 3*SS, 5, 0.8))
    reg("cuenta_silencio", cv.image(SS), "Cuenta: silencio (guion de latón).", "Fit")
    g = radial_alpha(S, S, S/2, S/2, 54*SS, 54*SS, 1.6) if True else None
    cv = base(); ring = anillo(S, S, S/2, S/2, 40*SS, 50*SS); cv.layer(ndimage.gaussian_filter(ring, 4*SS)*1.4, np.broadcast_to(hx("#FFD890"), (S, S, 3)), 1.0)
    reg("cuenta_activa", cv.image(SS), "Halo de la nota que suena ahora (encima del hueco). Anim: pulso.", "Fit")
    cv = base(); gl = ndimage.gaussian_filter(circ(S, S, S/2, S/2, 40*SS), 8*SS); cv.layer(np.clip(gl*1.5, 0, 1), np.broadcast_to(hx("#F2C66E"), (S, S, 3)), 0.85)
    reg("cuenta_acierto", cv.image(SS), "Brillo dorado de nota acertada (detrás de la cuenta).", "Fit")
    cv = base(); d = Image.new("L", (S, S), 0); dr = ImageDraw.Draw(d)
    dr.line([(S*0.3, S*0.3), (S*0.7, S*0.7)], fill=255, width=11*SS); dr.line([(S*0.7, S*0.3), (S*0.3, S*0.7)], fill=255, width=11*SS)
    m = np.asarray(d, float)/255; cv.shadow(m, 2*SS, (0, 2*SS), 0.6); cv.layer(m, sh("pizarra", m, 3*SS, 7, 0.8))
    cr = poly(S, S, [(S*0.48, S*0.12), (S*0.53, S*0.3), (S*0.46, S*0.42), (S*0.5, S*0.5)]); 
    reg("cuenta_fallo", cv.image(SS), "Aspa de pizarra de nota fallada (encima de la cuenta).", "Fit")

def juicios():
    W, H, P = 620*SS, 220*SS, 20*SS
    def cinta(kind, glow=None, rayos=False, grieta=False, borde="laton"):
        cv = Canvas(W, H); cx, cy = W/2, H/2
        if rayos:
            d = Image.new("L", (W, H), 0); dr = ImageDraw.Draw(d)
            for k in range(18):
                a = 2*math.pi*k/18; a2 = a + 0.09
                dr.polygon([(cx, cy), (cx + 600*SS*math.cos(a), cy + 300*SS*math.sin(a)), (cx + 600*SS*math.cos(a2), cy + 300*SS*math.sin(a2))], fill=255)
            m = np.asarray(d, float)/255*radial_alpha(W, H, cx, cy, W*0.45, H*0.48, 1.4)
            cv.layer(m, np.broadcast_to(hx("#FFE2A0"), (H, W, 3)), 0.55)
        if glow:
            g = ndimage.gaussian_filter(rrect_mask(W, H, (P + 30*SS, P + 30*SS, W - P - 30*SS, H - P - 30*SS), 40*SS), 18*SS)
            cv.layer(np.clip(g*1.6, 0, 1), np.broadcast_to(hx(glow), (H, W, 3)), 0.8)
        # cinta con colas en cola de milano
        pts = [(P, cy - 48*SS), (P + 60*SS, cy - 48*SS), (P + 60*SS, cy + 48*SS), (P, cy + 48*SS), (P + 26*SS, cy)]
        for sgn in (-1, 1):
            q = [(cx + sgn*(cx - x), y) for x, y in pts]
            m = poly(W, H, q); cv.layer(m, sh(kind, m, 4*SS, 2, 0.5)*0.72)
        body = rrect_mask(W, H, (P + 46*SS, cy - 62*SS, W - P - 46*SS, cy + 62*SS), 18*SS)
        cv.shadow(body, 6*SS, (0, 6*SS), 0.5); cv.layer(body, sh(kind, body, 6*SS, 4, 0.5))
        if borde:
            i1 = rrect_mask(W, H, (P + 56*SS, cy - 52*SS, W - P - 56*SS, cy + 52*SS), 12*SS)
            i2 = rrect_mask(W, H, (P + 61*SS, cy - 47*SS, W - P - 61*SS, cy + 47*SS), 9*SS)
            cv.layer(np.clip(i1 - i2, 0, 1), sh(borde, np.clip(i1 - i2, 0, 1), 2*SS, 5, 0.9))
        if grieta:
            d = Image.new("L", (W, H), 0); dr = ImageDraw.Draw(d)
            dr.line([(cx - 120*SS, cy - 60*SS), (cx - 90*SS, cy - 20*SS), (cx - 110*SS, cy + 10*SS), (cx - 70*SS, cy + 60*SS)], fill=255, width=3*SS)
            dr.line([(cx + 150*SS, cy - 60*SS), (cx + 170*SS, cy - 5*SS), (cx + 140*SS, cy + 30*SS)], fill=255, width=3*SS)
            cv.layer(np.asarray(d, float)/255, np.broadcast_to(hx("#1A1512"), (H, W, 3)), 0.8)
        for x in (P + 76*SS, W - P - 76*SS):
            m = circ(W, H, x, cy, 8*SS); cv.layer(m, sh(borde or "laton", m, 4*SS, 6, 1.1))
        return cv.image(SS)
    reg("juicio_perfecto", cinta("laton", "#FFD27A", True), "Marco del juicio PERFECTO (latón con rayos). Texto encima (rótulo, tinta).", "Fit")
    reg("juicio_bien", cinta("cobre", None), "Marco del juicio BIEN (cobre). Texto encima (rótulo, crema).", "Fit")
    reg("juicio_justo", cinta("madera_media", None), "Marco del juicio JUSTO (nogal). Texto encima (rótulo, crema).", "Fit")
    reg("juicio_fallo", cinta("pizarra", None, grieta=True, borde="madera_oscura"), "Marco del juicio FALLO (pizarra agrietada). Texto encima (rótulo, crema).", "Fit")

def medidor():
    W, H, P = 940*SS, 150*SS, 24*SS
    cv = Canvas(W, H); cy = H/2
    caja = rrect_mask(W, H, (P, cy - 44*SS, W - P, cy + 44*SS), 44*SS)
    cv.shadow(caja, 6*SS, (0, 6*SS), 0.55); cv.layer(caja, sh("madera_premium", caja, 6*SS, 3, 0.55))
    tubo = rrect_mask(W, H, (P + 30*SS, cy - 26*SS, W - P - 110*SS, cy + 26*SS), 26*SS)
    cv.layer(tubo, sh("hueco", tubo, 4*SS, 4, -0.4, inner_shadow(tubo, 8*SS, 0.7, (0, 5*SS))))
    marco = np.clip(rrect_mask(W, H, (P + 24*SS, cy - 32*SS, W - P - 104*SS, cy + 32*SS), 32*SS) - tubo, 0, 1)
    cv.layer(marco, sh("laton", marco, 4*SS, 5, 1.0))
    for k in range(1, 4):   # marcas de 4 frases perfectas
        x = P + 30*SS + (W - 2*P - 140*SS)*k/4
        m = rrect_mask(W, H, (x - 3*SS, cy - 30*SS, x + 3*SS, cy + 30*SS), 2*SS); cv.layer(m, sh("laton", m, 2*SS, 6 + k, 1.0))
    med = circ(W, H, W - P - 56*SS, cy, 52*SS); cv.shadow(med, 5*SS, (0, 5*SS), 0.5); cv.layer(med, sh("laton", med, 8*SS, 9, 0.9))
    hue = circ(W, H, W - P - 56*SS, cy, 40*SS); cv.layer(hue, sh("madera_oscura", hue, 4*SS, 10, -0.4, inner_shadow(hue, 6*SS, 0.6, (0, 4*SS))))
    reg("medidor_marco", cv.image(SS), "Medidor de fiebre: tubo de latón en caja de nogal + medallón para icono_fuego. Relleno = medidor_relleno.", "Fit")
    # relleno (se recorta con un Frame ClipsDescendants): granate -> ámbar -> oro
    RW, RH = (W - 2*P - 140*SS), 52*SS
    cv = Canvas(RW, RH); m = rrect_mask(RW, RH, (0, 0, RW - 1, RH - 1), 26*SS)
    x = np.linspace(0, 1, RW)[None, :, None]
    col = np.where(x < 0.5, hx("#7A2A20")*(1 - x*2) + hx("#C0702E")*(x*2), hx("#C0702E")*(2 - x*2) + hx("#E8C068")*(x*2 - 1))
    y = np.linspace(0, 1, RH)[:, None, None]; col = col*(0.75 + 0.45*np.exp(-((y - 0.32)/0.2)**2))
    cv.layer(m, np.broadcast_to(col, (RH, RW, 3)))
    reg("medidor_relleno", cv.image(SS), "Relleno del medidor (degradado granate->oro). Frame con ClipsDescendants, ancho = progreso.", "Stretch")
    cv = Canvas(W, H); g = ndimage.gaussian_filter(rrect_mask(W, H, (P + 20*SS, cy - 34*SS, W - P - 20*SS, cy + 34*SS), 34*SS), 14*SS)
    cv.layer(np.clip(g*1.8, 0, 1), np.broadcast_to(hx("#FFC870"), (H, W, 3)), 0.9)
    reg("medidor_brillo", cv.image(SS), "Halo cálido del medidor en FIEBRE (encima del marco, aditivo). Anim: latido al compás.", "Fit")
    S = 220*SS; cv = Canvas(S, S); m = circ(S, S, S/2, S/2, 96*SS); cv.shadow(m, 6*SS, (0, 6*SS), 0.55); cv.layer(m, sh("laton", m, 10*SS, 3, 0.9))
    i = circ(S, S, S/2, S/2, 78*SS); cv.layer(i, sh("cera", i, 8*SS, 4, 0.5, inner_shadow(i, 6*SS, 0.5, (0, 4*SS))))
    tachuelas(cv, S, S, S/2, S/2, 88*SS, 12, 4*SS, 5)
    reg("combo_medallon", cv.image(SS), "Medallón del combo (número encima en rótulo crema).", "Fit")

# ================================================================= 5. cuenta atrás, sellos, cinta, separadores, etiqueta
def cuenta_aro():
    S = 520*SS; cv = Canvas(S, S); c = S/2
    m = circ(S, S, c, c, 240*SS); cv.shadow(m, 10*SS, (0, 10*SS), 0.6); cv.layer(m, sh("laton", m, 12*SS, 2, 0.9))
    p = circ(S, S, c, c, 212*SS); cv.layer(p, sh("parche", p, 16*SS, 3, 0.3, inner_shadow(p, 14*SS, 0.45, (0, 8*SS))))
    r_ = anillo(S, S, c, c, 150*SS, 156*SS); cv.layer(r_, np.broadcast_to(hx("#B8A47E"), (S, S, 3)), 0.6)
    tachuelas(cv, S, S, c, c, 226*SS, 20, 7*SS, 4)
    reg("cuenta_aro", cv.image(SS), "Parche de tambor para la cuenta 3-2-1 (número encima en rótulo tinta, ~60% del alto).", "Fit")
    S = 768*SS; cv = Canvas(S, S); c = S/2
    d = Image.new("L", (S, S), 0); dr = ImageDraw.Draw(d)
    for k in range(24):
        a = 2*math.pi*k/24; a2 = a + 0.07
        dr.polygon([(c, c), (c + S*math.cos(a), c + S*math.sin(a)), (c + S*math.cos(a2), c + S*math.sin(a2))], fill=255)
    m = np.asarray(d, float)/255*radial_alpha(S, S, c, c, S*0.5, S*0.5, 1.3)
    cv.layer(m, np.broadcast_to(hx("#FFDDA0"), (S, S, 3)), 0.6)
    reg("cuenta_destello", cv.image(SS), "Rayos cálidos detrás de la cuenta / del sello de rango. Anim: giro lento.", "Fit")

def sellos():
    S = 360*SS
    for n, kind, dk in (("oro", "laton", "#7A5A2A"), ("rojo", "cera", "#4A1410"), ("cobre", "cobre", "#5A3020"), ("gris", "pizarra", "#24201C")):
        cv = Canvas(S, S); c = S/2; r = np.random.default_rng(len(n))
        pts = [(c + (150 + 14*r.random())*SS*math.cos(a), c + (150 + 14*r.random())*SS*math.sin(a)) for a in np.linspace(0, 2*math.pi, 40, endpoint=False)]
        m = ndimage.gaussian_filter(poly(S, S, pts), 2*SS)
        cv.shadow(m, 8*SS, (0, 8*SS), 0.55); cv.layer(m, sh(kind, m, 18*SS, 3, 0.7))
        i1 = anillo(S, S, c, c, 104*SS, 116*SS); cv.layer(i1, np.broadcast_to(hx(dk), (S, S, 3))*bevel_shade(i1, 3*SS, -0.8)[..., None], 0.7)
        for k in range(16):
            a = 2*math.pi*k/16; x, y = c + 130*SS*math.cos(a), c + 130*SS*math.sin(a)
            mm = circ(S, S, x, y, 5*SS); cv.layer(mm, np.broadcast_to(hx(dk), (S, S, 3)), 0.55)
        reg(f"sello_{n}", cv.image(SS), f"Sello de lacre del rango ({n}). Letra del rango encima en rótulo (S/A/B/C).", "Fit")

def cinta_resultado():
    W, H, P = 900*SS, 220*SS, 24*SS; cv = Canvas(W, H); cy = H/2
    for sgn in (-1, 1):
        x0 = W/2 + sgn*(W/2 - P)
        pts = [(x0, cy - 40*SS), (x0 - sgn*110*SS, cy - 40*SS), (x0 - sgn*110*SS, cy + 56*SS), (x0, cy + 56*SS), (x0 - sgn*34*SS, cy + 8*SS)]
        m = poly(W, H, pts); cv.layer(m, sh("cera", m, 4*SS, 2, 0.5)*0.62)
        f = poly(W, H, [(x0 - sgn*110*SS, cy + 56*SS), (x0 - sgn*150*SS, cy + 40*SS), (x0 - sgn*110*SS, cy + 40*SS)]); cv.layer(f, np.broadcast_to(hx("#3A100C"), (H, W, 3)))
    body = rrect_mask(W, H, (P + 110*SS, cy - 64*SS, W - P - 110*SS, cy + 40*SS), 10*SS)
    cv.shadow(body, 6*SS, (0, 6*SS), 0.5); cv.layer(body, sh("cera", body, 6*SS, 4, 0.5))
    for yy in (cy - 54*SS, cy + 26*SS):
        m = rrect_mask(W, H, (P + 120*SS, yy, W - P - 120*SS, yy + 5*SS), 2*SS); cv.layer(m, sh("laton", m, 2*SS, 5, 0.9))
    reg("resultado_cinta", cv.image(SS), "Cinta granate del título de resultados. 9-slice horizontal.", "Slice", (280, 60, 620, 150), 24)

def separador():
    W, H = 800*SS, 40*SS; cv = Canvas(W, H); cy = H/2
    m = rrect_mask(W, H, (20*SS, cy - 2*SS, W - 20*SS, cy + 2*SS), 2*SS); cv.layer(m, sh("laton", m, 1.5*SS, 1, 0.8))
    dm = poly(W, H, [(W/2, cy - 13*SS), (W/2 + 13*SS, cy), (W/2, cy + 13*SS), (W/2 - 13*SS, cy)]); cv.layer(dm, sh("cera", dm, 4*SS, 2, 0.9))
    for x in (20*SS, W - 20*SS):
        mm = circ(W, H, x, cy, 6*SS); cv.layer(mm, sh("laton", mm, 3*SS, 3, 1.0))
    reg("fila_separador", cv.image(SS), "Separador de filas de datos (latón con rombo de lacre).", "Fit")

def etiqueta_record():
    W, H = 400*SS, 180*SS; cv = Canvas(W, H)
    pts = [(70*SS, 30*SS), (380*SS, 30*SS), (380*SS, 150*SS), (70*SS, 150*SS), (20*SS, 90*SS)]
    m = ndimage.gaussian_filter(poly(W, H, pts), 1.2*SS); cv.shadow(m, 6*SS, (0, 6*SS), 0.5); cv.layer(m, sh("madera_clara", m, 6*SS, 3, 0.5))
    i = poly(W, H, [(80*SS, 42*SS), (366*SS, 42*SS), (366*SS, 138*SS), (80*SS, 138*SS), (36*SS, 90*SS)])
    cv.layer(np.clip(m - i, 0, 1)*0 + np.clip(i - ndimage.binary_erosion(i > 0.5, iterations=4*SS), 0, 1), np.broadcast_to(hx("#6E5236"), (H, W, 3)), 0.6)
    o = anillo(W, H, 66*SS, 90*SS, 9*SS, 17*SS); cv.layer(o, sh("laton", o, 4*SS, 4, 1.0))
    reg("placa_record", cv.image(SS), "Etiqueta colgante de récord (texto encima, tinta). Fit.", "Fit")

# ================================================================= 6. iconos (blancos: se tiñen con ImageColor3)
def icono(nombre, dibujar):
    S = 128*SS*2; d = Image.new("L", (S, S), 0); dr = ImageDraw.Draw(d); k = S/128
    dibujar(dr, k, S)
    im = d.resize((128*SS, 128*SS), Image.LANCZOS)
    out = Image.new("RGBA", im.size, (255, 255, 255, 0)); out.putalpha(im)
    reg(f"icono_{nombre}", out, f"Icono {nombre} (blanco; tíñelo con ImageColor3: tinta #3A281B o crema #EFE3C8).", "Fit", sub="iconos/")
def ic_solo(dr, k, S):
    dr.ellipse((44*k, 18*k, 84*k, 58*k), fill=255); dr.rounded_rectangle((26*k, 64*k, 102*k, 112*k), radius=30*k, fill=255)
def ic_duo(dr, k, S):
    for dx, s in ((-20, 0.9), (22, 0.9)):
        cx = 64 + dx; dr.ellipse(((cx - 16)*k, 24*k, (cx + 16)*k, 56*k), fill=255); dr.rounded_rectangle(((cx - 28)*k, 62*k, (cx + 28)*k, 108*k), radius=24*k, fill=255)
    dr.rectangle((60*k, 60*k, 68*k, 112*k), fill=0)
def ic_oreja(dr, k, S):
    # oreja de perfil (concha + lóbulo) y dos ondas de sonido entrando
    dr.ellipse((40*k, 12*k, 100*k, 96*k), fill=255)
    dr.ellipse((40*k, 70*k, 76*k, 116*k), fill=255)
    dr.ellipse((54*k, 28*k, 88*k, 72*k), fill=0); dr.ellipse((62*k, 40*k, 82*k, 62*k), fill=255)
    dr.rectangle((62*k, 52*k, 72*k, 80*k), fill=255)
    for r in (16, 28):
        dr.arc(((30 - r)*k, (56 - r)*k, (30 + r)*k, (56 + r)*k), 135, 225, fill=255, width=int(7*k))
def ic_baqueta(dr, k, S):
    dr.line([(24*k, 108*k), (96*k, 28*k)], fill=255, width=int(12*k)); dr.ellipse((86*k, 12*k, 116*k, 42*k), fill=255)
    dr.line([(104*k, 108*k), (36*k, 34*k)], fill=255, width=int(12*k)); dr.ellipse((14*k, 14*k, 44*k, 44*k), fill=255)
def ic_tambor(dr, k, S):
    dr.ellipse((18*k, 26*k, 110*k, 58*k), fill=255); dr.rectangle((18*k, 42*k, 110*k, 92*k), fill=255); dr.ellipse((18*k, 76*k, 110*k, 108*k), fill=255)
    dr.ellipse((26*k, 30*k, 102*k, 54*k), fill=0); dr.ellipse((32*k, 33*k, 96*k, 51*k), fill=255)
    dr.line([(24*k, 62*k), (40*k, 98*k), (56*k, 62*k), (72*k, 98*k), (88*k, 62*k), (104*k, 98*k)], fill=0, width=int(5*k))
def ic_fuego(dr, k, S):
    dr.polygon([(64*k, 8*k), (96*k, 56*k), (104*k, 88*k), (88*k, 114*k), (64*k, 122*k), (40*k, 114*k), (24*k, 88*k), (32*k, 58*k), (46*k, 74*k)], fill=255)
    dr.polygon([(64*k, 56*k), (80*k, 84*k), (78*k, 104*k), (64*k, 112*k), (50*k, 104*k), (48*k, 86*k)], fill=0)
def ic_nota(dr, k, S):
    dr.ellipse((22*k, 82*k, 62*k, 114*k), fill=255); dr.rectangle((52*k, 18*k, 62*k, 98*k), fill=255)
    dr.polygon([(52*k, 18*k), (104*k, 30*k), (104*k, 54*k), (62*k, 44*k)], fill=255)
def ic_corona(dr, k, S):
    dr.polygon([(18*k, 96*k), (18*k, 40*k), (42*k, 66*k), (64*k, 28*k), (86*k, 66*k), (110*k, 40*k), (110*k, 96*k)], fill=255)
    dr.rectangle((18*k, 100*k, 110*k, 112*k), fill=255)
    for x in (18, 64, 110): dr.ellipse(((x - 8)*k, ((40 if x != 64 else 28) - 14)*k, (x + 8)*k, ((40 if x != 64 else 28) + 2)*k), fill=255)
def ic_cerrar(dr, k, S):
    dr.line([(30*k, 30*k), (98*k, 98*k)], fill=255, width=int(18*k)); dr.line([(98*k, 30*k), (30*k, 98*k)], fill=255, width=int(18*k))
def ic_salir(dr, k, S):
    dr.rounded_rectangle((20*k, 16*k, 72*k, 112*k), radius=6*k, outline=255, width=int(10*k)); dr.rectangle((60*k, 40*k, 80*k, 88*k), fill=0)
    dr.line([(50*k, 64*k), (104*k, 64*k)], fill=255, width=int(12*k)); dr.polygon([(92*k, 44*k), (118*k, 64*k), (92*k, 84*k)], fill=255)
def ic_reglas(dr, k, S):
    dr.rounded_rectangle((26*k, 14*k, 102*k, 114*k), radius=10*k, fill=255)
    for y in (36, 56, 76, 96): dr.rectangle((40*k, (y - 3)*k, (88 if y != 96 else 70)*k, (y + 3)*k), fill=0)
def ic_metronomo(dr, k, S):
    dr.polygon([(44*k, 14*k), (84*k, 14*k), (108*k, 114*k), (20*k, 114*k)], fill=255)
    dr.polygon([(52*k, 30*k), (76*k, 30*k), (88*k, 92*k), (40*k, 92*k)], fill=0)
    dr.line([(64*k, 92*k), (84*k, 28*k)], fill=255, width=int(7*k)); dr.rectangle((70*k, 50*k, 86*k, 62*k), fill=255)
def ic_pum(dr, k, S):
    dr.ellipse((10*k, 10*k, 118*k, 118*k), outline=255, width=int(8*k)); dr.ellipse((36*k, 36*k, 92*k, 92*k), fill=255)
def ic_tac(dr, k, S):
    dr.ellipse((10*k, 10*k, 118*k, 118*k), outline=255, width=int(22*k)); dr.ellipse((52*k, 52*k, 76*k, 76*k), outline=255, width=int(4*k))
def ic_reloj(dr, k, S):
    dr.ellipse((14*k, 14*k, 114*k, 114*k), outline=255, width=int(12*k)); dr.line([(64*k, 64*k), (64*k, 32*k)], fill=255, width=int(10*k)); dr.line([(64*k, 64*k), (88*k, 76*k)], fill=255, width=int(10*k))
def ic_estrella(dr, k, S):
    pts = []
    for i in range(10):
        a = -math.pi/2 + i*math.pi/5; r = 56 if i % 2 == 0 else 24; pts.append(((64 + r*math.cos(a))*k, (68 + r*math.sin(a))*k))
    dr.polygon(pts, fill=255)
def iconos():
    for n, f in (("solo", ic_solo), ("duo", ic_duo), ("oreja", ic_oreja), ("baqueta", ic_baqueta), ("tambor", ic_tambor), ("fuego", ic_fuego),
                 ("nota", ic_nota), ("corona", ic_corona), ("cerrar", ic_cerrar), ("salir", ic_salir), ("reglas", ic_reglas), ("metronomo", ic_metronomo),
                 ("pum", ic_pum), ("tac", ic_tac), ("reloj", ic_reloj), ("estrella", ic_estrella)):
        icono(n, f)

if __name__ == "__main__":
    paneles(); cabecera(); cordaje(); botones(); botones_juego(); cuentas(); juicios(); medidor(); cuenta_aro(); sellos(); cinta_resultado(); separador(); etiqueta_record(); iconos()
    json.dump(IDX, open(f"{OUT}/png_index.json", "w"), indent=1, ensure_ascii=False)
    print(len(IDX), "piezas")
