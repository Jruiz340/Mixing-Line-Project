# El Tambor del Compás · maquetas UI + TamborUIConfig.lua desde LA MISMA lista de elementos.
# r = caja en px 1x de la pantalla de referencia (1920x1080 escritorio / 2376x1080 móvil).
# En el .lua: r relativo a la caja exportada del padre; 9-slice ya ampliadas con pad/2 por lado (misma convención que tablero-v5).
import sys, os, json, math, random
import numpy as np
sys.path.insert(0, "/workspace/mixing-line-v5/pausa-y-ajustes/_scripts"); sys.path.insert(0, "/workspace/mixing-line-v5/carga-y-ruleta/_scripts")
sys.path.insert(0, "/workspace/ui-juego/scripts")
from ui6 import txt
from ui5 import nunito
import rotulo as R
from lib import nine_slice
from PIL import Image, ImageDraw, ImageFilter, ImageEnhance
B = "/workspace/mixing-line-v5/minijuegos-ritmo/1-tambor"; U = f"{B}/ui"
IDX = json.load(open(f"{U}/png_index.json"))

# ---------------------------------------------------------------- pieza extra: borde de fiebre (viñeta cálida 9-slice, sin texto)
def pieza_fiebre():
    W, H, P = 512, 512, 0
    yy, xx = np.mgrid[0:H, 0:W].astype(float)
    d = np.minimum.reduce([xx, yy, W-1-xx, H-1-yy]) / 150.0
    a = np.clip(1-d, 0, 1)**2.2
    im = np.zeros((H, W, 4), np.uint8); im[..., 0] = 255; im[..., 1] = (150+70*(1-a)).astype(np.uint8); im[..., 2] = 60; im[..., 3] = (a*235).astype(np.uint8)
    Image.fromarray(im, "RGBA").save(f"{U}/png/fiebre_borde.png")
    IDX["fiebre_borde"] = dict(archivo="png/fiebre_borde.png", w=W, h=H, uso="Viñeta cálida de pantalla en modo fiebre (ImageTransparency pulsa 0.2-0.6).",
                               ScaleType="Slice", SliceCenter=[160, 160, 352, 352], pad=0)
    json.dump(IDX, open(f"{U}/png_index.json", "w"), ensure_ascii=False, indent=1)
pieza_fiebre()

_c = {}
def png(n):
    if n not in _c: _c[n] = Image.open(f"{U}/{IDX[n]['archivo']}").convert("RGBA")
    return _c[n]

class E:
    def __init__(s, t, id, p, r, png=None, anim=None, **kw):
        s.t, s.id, s.p, s.r, s.png, s.anim, s.kw = t, id, p, tuple(float(v) for v in r), png, anim, kw
L = []
def add(*a, **k): e = E(*a, **k); L.append(e); return e
def Rn(s, sz): return nunito(sz, "ExtraBold").getlength(s)
def T(id, p, r, s, tam, color="tinta", fuente="nunito", alin="centro", anim=None): return add("TextLabel", id, p, r, texto=s, fuente=fuente, tam=tam, color=color, alin=alin, anim=anim)
def I(id, p, r, n, anim=None, **kw): return add("ImageLabel", id, p, r, png=n, anim=anim, **kw)

def boton(id, p, x, y, w, h, cara, estado, icono, texto, anim="pulsar"):
    add("ImageButton", id, p, (x, y, w, h), png=f"boton_{cara}_{estado}", anim=anim)
    col = "tinta" if cara in ("oro", "pergamino") else "crema"
    if estado == "desactivado": col = "gris"
    ih = h*0.46; tw = Rn(texto, h*0.32); gx = x+w/2-(ih+12+tw)/2
    I(f"{id}_icono", id, (gx, y+h/2-ih/2-3, ih, ih), f"icono_{icono}", tinte=col)
    T(f"{id}_texto", id, (gx+ih+12, y, tw+6, h-6), texto, h*0.32, col, alin="izq")

# ---------------------------------------------------------------- frase de ejemplo (8 tiempos)
FRASE = ["pum", "pum", "tac", "silencio", "pum", "tac", "tac", "pum"]
def fila_cuentas(p, x, y, n, d, paso, estados):
    for i, (k, st) in enumerate(zip(FRASE[:n], estados)):
        bx = x+i*paso; bid = f"cuenta_{i+1}"
        I(bid, p, (bx, y, d, d), "cuenta_hueco")
        if st == "acierto": I(f"{bid}_estado", bid, (bx-d*0.08, y-d*0.08, d*1.16, d*1.16), "cuenta_acierto", anim="destello_acierto")
        if st != "vacio": I(f"{bid}_golpe", bid, (bx+d*0.1, y+d*0.1, d*0.8, d*0.8), f"cuenta_{k}", anim="cuenta_entrar")
        if st in ("fallo", "activa"): I(f"{bid}_estado", bid, (bx-d*0.08, y-d*0.08, d*1.16, d*1.16), f"cuenta_{st}", anim={"acierto": "destello_acierto", "fallo": "temblar", "activa": "latido"}[st])

def cabecera(p, x, y, w, h, tit, sub=None):
    I("cabecera", p, (x, y, w, h), "cabecera_tambor", anim="caer_cartel")
    T("cabecera_titulo", "cabecera", (x+80, y+8, w-160, h*0.62), tit, h*0.40, "crema", "rotulo")
    if sub: T("cabecera_subtitulo", "cabecera", (x+90, y+h*0.60, w-180, h*0.30), sub, h*0.17, "crema")

def placa_puntos(p, x, y, w, h, etiqueta, valor):
    I("puntos", p, (x, y, w, h), "placa_puntos", anim="entrar_izquierda")
    T("puntos_etiqueta", "puntos", (x+20, y+8, w-40, h*0.36), etiqueta, h*0.22, "crema")
    T("puntos_valor", "puntos", (x+16, y+h*0.38, w-32, h*0.52), valor, h*0.40, "laton", "rotulo", anim="contar_puntos")

def medidor(p, x, y, w, frac, fiebre, combo):
    h = w*150/940
    I("medidor", p, (x, y, w, h), "medidor_marco", anim="entrar_derecha")
    # relleno: hueco interior del marco (752x52 @2x sobre 940x150) -> proporción fija
    ix, iy, iw, ih = x+w*94/940, y+h*49/150, w*752/940, h*52/150
    I("medidor_relleno", "medidor", (ix, iy, iw*frac, ih), "medidor_relleno", anim="llenar_medidor")
    if fiebre: I("medidor_brillo", "medidor", (x, y, w, h), "medidor_brillo", anim="brillo_fiebre")
    cd = h*1.25
    I("combo", "medidor", (x-cd*0.62, y+h/2-cd/2, cd, cd), "combo_medallon", anim="golpe_combo")
    T("combo_valor", "combo", (x-cd*0.62, y+h/2-cd*0.22, cd, cd*0.36), f"x{combo}", cd*0.26, "crema", "rotulo")
    T("combo_etiqueta", "combo", (x-cd*0.62, y+h/2+cd*0.12, cd, cd*0.2), "combo", cd*0.12, "crema")
    ic = h*0.5
    I("medidor_icono", "medidor", (x+w-ic*1.0, y+h/2-ic/2, ic, ic), "icono_fuego", anim=("latido" if fiebre else None), tinte=("laton" if fiebre else "gris"))

def botones_juego(p, xL, xR, y, w, pres=None, teclas=True):
    h = w*420/400
    for lado, k, x in (("izq", "pum", xL), ("der", "tac", xR)):
        est = "presionado" if pres == k else "normal"
        add("ImageButton", f"boton_{k}", p, (x, y, w, h), png=f"boton_{k}_{est}", anim="golpe_boton")
        T(f"boton_{k}_texto", f"boton_{k}", (x, y+h*0.36, w, h*0.2), k.upper(), w*0.15, "crema", "rotulo")
        if teclas:
            kc = 76; kx = x+w/2-kc/2; ky = y+h+4
            I(f"boton_{k}_tecla", f"boton_{k}", (kx, ky, kc, kc), "cuenta_hueco")
            T(f"boton_{k}_tecla_letra", f"boton_{k}_tecla", (kx, ky+4, kc, kc-8), "F" if k == "pum" else "J", 44, "laton", "rotulo")

def juicio(p, cx, cy, w, tipo, texto):
    h = w*220/620
    I("juicio", p, (cx-w/2, cy-h/2, w, h), f"juicio_{tipo}", anim="juicio_pop")
    col = {"perfecto": "tinta", "bien": "crema", "justo": "tinta", "fallo": "crema"}[tipo]
    T("juicio_texto", "juicio", (cx-w/2+w*0.12, cy-h*0.26, w*0.76, h*0.46), texto, h*0.30, col, "rotulo")

def turno(p, x, y, w, h, tuyo):
    I("turno", p, (x, y, w, h), "turno_tuyo" if tuyo else "turno_escucha", anim="cambiar_turno")
    ic = h*0.5; s = "¡Tu turno!" if tuyo else "Escucha al Maestro"
    tw = Rn(s, h*0.3); gx = x+w/2-(ic+12+tw)/2
    I("turno_icono", "turno", (gx, y+h/2-ic/2-2, ic, ic), "icono_baqueta" if tuyo else "icono_oreja", tinte="crema" if tuyo else "tinta")
    T("turno_texto", "turno", (gx+ic+12, y, tw+8, h-4), s, h*0.3, "crema" if tuyo else "tinta", alin="izq")

# ---------------------------------------------------------------- pantallas escritorio
def menu(Wp=1920, H=1080):
    L.clear(); cx = Wp/2
    add("Frame", "pantalla", None, (0, 0, Wp, H), velo=0.35)
    PW, PH = 800, 820; PX, PY = cx-PW/2, 150
    add("Frame", "panel", "pantalla", (PX, PY, PW, PH), anim="entrar_abajo")
    I("panel_fondo", "panel", (PX, PY, PW, PH), "panel_tambor")
    cabecera("panel", cx-400, PY-92, 800, 186, "El Tambor del Compás", "Repite las frases del Maestro Péndulo")
    I("cinta", "panel", (PX+60, PY+124, PW-120, 24), "cinta_cordaje", tile=12)
    # modos
    T("modo_titulo", "panel", (PX+60, PY+160, PW-120, 40), "Elige cómo tocar", 26, "crema")
    for i, (k, ic, tit, sub, sel) in enumerate((("solo", "solo", "Solo", "Contra el Golem", True), ("duo", "duo", "Dúo", "Con un amigo", False))):
        bx = PX+60+i*350; by = PY+210; bw, bh = 330, 150
        add("ImageButton", f"modo_{k}", "panel", (bx, by, bw, bh), png=f"boton_modo_{'seleccionado' if sel else 'normal'}", anim="pulsar")
        I(f"modo_{k}_icono", f"modo_{k}", (bx+26, by+bh/2-38, 76, 76), f"icono_{ic}", tinte="tinta")
        T(f"modo_{k}_titulo", f"modo_{k}", (bx+116, by+28, bw-136, 48), tit, 36, "tinta", "rotulo", alin="izq")
        T(f"modo_{k}_sub", f"modo_{k}", (bx+116, by+80, bw-136, 40), sub, 24, "tinta_suave", alin="izq")
    # récord
    I("record", "panel", (cx-170, PY+392, 340, 152), "placa_record", anim="aparecer")
    I("record_icono", "record", (cx-140, PY+440, 54, 54), "icono_corona", tinte="laton")
    T("record_etiqueta", "record", (cx-78, PY+424, 220, 34), "Tu récord", 22, "crema", alin="izq")
    T("record_valor", "record", (cx-78, PY+456, 220, 50), "12 480", 40, "laton", "rotulo", alin="izq")
    T("premio_hoy", "panel", (PX+60, PY+560, PW-120, 34), "Notas de hoy: 80 / 200", 22, "crema")
    boton("boton_reglas", "panel", PX+60, PY+620, 330, 84, "pergamino", "normal", "reglas", "Cómo se juega", anim="pulsar")
    boton("boton_jugar", "panel", PX+410, PY+620, 330, 84, "cera", "normal", "baqueta", "¡A tocar!", anim="pulso_suave")
    add("ImageButton", "boton_cerrar", "panel", (PX+PW+24, PY-84, 72, 72), png="cuenta_hueco", anim="pulsar")
    I("boton_cerrar_icono", "boton_cerrar", (PX+PW+42, PY-66, 36, 36), "icono_cerrar", tinte="crema")

def reglas(Wp=1920, H=1080):
    L.clear(); cx = Wp/2
    add("Frame", "pantalla", None, (0, 0, Wp, H), velo=0.5)
    W_, H_ = 900, 620; X, Y = cx-W_/2, 250
    I("reglas", "pantalla", (X, Y, W_, H_), "tarjeta_reglas", anim="entrar_abajo")
    cabecera("reglas", cx-330, Y-100, 660, 150, "Cómo se juega")
    pasos = (("oreja", "1. Escucha", "El Maestro Péndulo toca una frase de 4 a 8 golpes."),
             ("baqueta", "2. Repite", "Tócala igual: PUM en el centro, TAC en el aro."),
             ("fuego", "3. Fiebre", "4 frases perfectas seguidas: ¡los puntos valen doble!"))
    for i, (ic, t1, t2) in enumerate(pasos):
        y = Y+90+i*140
        I(f"paso_{i+1}_fondo", "reglas", (X+70, y, 104, 104), "cuenta_aro")
        I(f"paso_{i+1}_icono", f"paso_{i+1}_fondo", (X+92, y+22, 60, 60), f"icono_{ic}", tinte="tinta")
        T(f"paso_{i+1}_titulo", "reglas", (X+200, y+8, 600, 44), t1, 32, "tinta", "rotulo", alin="izq")
        T(f"paso_{i+1}_texto", "reglas", (X+200, y+54, 640, 40), t2, 23, "tinta_suave", alin="izq")
        if i < 2: I(f"paso_{i+1}_sep", "reglas", (X+200, y+118, 600, 30), "fila_separador")
    for j, (k, s) in enumerate((("pum", "PUM: tecla F o botón izquierdo"), ("tac", "TAC: tecla J o botón derecho"))):
        x = X+70+j*400
        I(f"tecla_{k}_icono", "reglas", (x, Y+H_-70, 40, 40), f"icono_{k}", tinte="tinta")
        T(f"tecla_{k}_texto", "reglas", (x+50, Y+H_-72, 330, 44), s, 21, "tinta", alin="izq")
    boton("boton_entendido", "reglas", cx-170, Y+H_+20, 340, 84, "oro", "normal", "baqueta", "¡Entendido!")

def cuenta(Wp=1920, H=1080, n="3"):
    L.clear(); cx, cy = Wp/2, H*0.46
    add("Frame", "pantalla", None, (0, 0, Wp, H), velo=0.2)
    I("cuenta_destello", "pantalla", (cx-300, cy-300, 600, 600), "cuenta_destello", anim="girar_destello")
    I("cuenta_aro", "pantalla", (cx-170, cy-170, 340, 340), "cuenta_aro", anim="cuenta_golpe")
    T("cuenta_numero", "cuenta_aro", (cx-170, cy-120, 340, 230), n, 190, "tinta", "rotulo", anim="cuenta_golpe")
    T("cuenta_pista", "pantalla", (cx-400, cy+200, 800, 50), "Escucha primero… luego repite", 34, "crema")
    for i in range(4):
        I(f"cuenta_pulso_{i+1}", "pantalla", (cx-130+i*70, cy+262, 44, 44), "cuenta_acierto" if i < 1 else "cuenta_hueco", anim="latido")

def hud(Wp=1920, H=1080, fiebre=False, movil=False):
    L.clear(); cx = Wp/2
    add("Frame", "pantalla", None, (0, 0, Wp, H))
    if fiebre: I("fiebre_borde", "pantalla", (0, 0, Wp, H), "fiebre_borde", anim="pulso_fiebre")
    top = 96 if movil else 24          # móvil: deja libre la barra superior de Roblox
    # barra de frase
    BW, BH = (760, 112) if not movil else (820, 120)
    I("barra_frase", "pantalla", (cx-BW/2, top, BW, BH), "hud_barra", anim="entrar_arriba")
    d = 66 if not movil else 72; paso = d+18; x0 = cx-(8*paso-18)/2
    est = ["acierto", "acierto", "acierto", "activa", "vacio", "vacio", "vacio", "vacio"] if not fiebre else ["acierto"]*5 + ["activa", "vacio", "vacio"]
    if not fiebre: est = ["acierto", "acierto", "fallo", "acierto", "activa", "vacio", "vacio", "vacio"]
    fila_cuentas("barra_frase", x0, top+BH/2-d/2, 8, d, paso, est)
    TW, TH = (470, 92)
    turno("pantalla", cx-TW/2, H-TH-(34 if not movil else 40), TW, TH, True)   # abajo al centro: no tapa al golem
    # puntos
    pw, ph = (260, 104)
    placa_puntos("pantalla", (40 if not movil else 210), top+8, pw, ph, "Puntos", "9 640" if fiebre else "4 820")
    T("frase_contador", "puntos", ((40 if not movil else 210), top+ph+16, pw, 34), "Frase 6 / 12" if fiebre else "Frase 3 / 12", 22, "crema")
    # medidor
    mw = 400 if not movil else 440
    medidor("pantalla", Wp-(40 if not movil else 210)-mw, top+12, mw, 1.0 if fiebre else 0.55, fiebre, 24 if fiebre else 7)
    if fiebre: T("fiebre_texto", "medidor", (Wp-(40 if not movil else 210)-mw, top+12+mw*0.16+10, mw, 40), "¡FIEBRE! puntos x2", 26, "crema", "rotulo", anim="latido")
    # juicio
    juicio("pantalla", cx, H*0.40, 360 if not movil else 380, "perfecto" if not fiebre else "bien", "¡Perfecto!" if not fiebre else "¡Bien!")
    # botones
    if movil:
        bw = 330; botones_juego("pantalla", 150, Wp-150-bw, H-bw*1.05-40, bw, pres="pum", teclas=False)
    else:
        bw = 230; botones_juego("pantalla", 90, Wp-90-bw, H-bw*1.05-110, bw, pres=("tac" if fiebre else "pum"))
    add("ImageButton", "boton_salir", "pantalla", ((40 if not movil else 210), top+ph+60, 64, 64), png="cuenta_hueco", anim="pulsar")
    I("boton_salir_icono", "boton_salir", ((40 if not movil else 210)+16, top+ph+76, 32, 32), "icono_salir", tinte="crema")

def resultados(Wp=1920, H=1080, rango="S"):
    L.clear(); cx = Wp/2
    add("Frame", "pantalla", None, (0, 0, Wp, H), velo=0.45)
    RW, RH = 860, 800; X, Y = cx-RW/2, 200
    I("resultado", "pantalla", (X, Y, RW, RH), "resultado_tarjeta", anim="entrar_abajo")
    I("resultado_cinta", "resultado", (cx-430, Y-70, 860, 150), "resultado_cinta", anim="caer_cartel")
    T("resultado_titulo", "resultado_cinta", (cx-260, Y-58, 520, 80), "¡Gran compás!", 50, "crema", "rotulo")
    sello = {"S": "sello_oro", "A": "sello_rojo", "B": "sello_cobre", "C": "sello_gris"}[rango]
    I("sello", "resultado", (X+50, Y+110, 250, 250), sello, anim="sello_golpe")
    T("sello_letra", "sello", (X+50, Y+150, 250, 160), rango, 130, "crema" if rango != "S" else "tinta", "rotulo")
    T("sello_nombre", "sello", (X+50, Y+366, 250, 34), "Maestro del compás", 22, "tinta")
    filas = (("estrella", "Perfectos", "31"), ("nota", "Bien", "9"), ("cerrar", "Fallos", "2"), ("fuego", "Combo máximo", "24"), ("tambor", "Frases", "12 / 12"))
    for i, (ic, a, b) in enumerate(filas):
        y = Y+110+i*62
        I(f"fila_{i+1}_icono", "resultado", (X+340, y+8, 40, 40), f"icono_{ic}", tinte="tinta_suave")
        T(f"fila_{i+1}_nombre", "resultado", (X+396, y, 260, 56), a, 26, "tinta", alin="izq")
        T(f"fila_{i+1}_valor", "resultado", (X+620, y, 190, 56), b, 32, "tinta", "rotulo", alin="der", anim="contar_puntos")
        I(f"fila_{i+1}_sep", "resultado", (X+340, y+52, 470, 22), "fila_separador")
    I("total", "resultado", (cx-300, Y+440, 420, 120), "placa_puntos", anim="aparecer")
    T("total_etiqueta", "total", (cx-280, Y+450, 380, 36), "Puntos", 24, "crema")
    T("total_valor", "total", (cx-280, Y+484, 380, 64), "14 260", 54, "laton", "rotulo", anim="contar_puntos")
    I("nuevo_record", "resultado", (X+RW-270, Y+455, 210, 94), "placa_record", anim="sello_golpe")
    I("nuevo_record_icono", "nuevo_record", (X+RW-248, Y+484, 36, 36), "icono_corona", tinte="laton")
    T("nuevo_record_texto", "nuevo_record", (X+RW-206, Y+474, 136, 56), "¡Récord!", 24, "crema", alin="izq")
    T("premio", "resultado", (X+60, Y+584, RW-120, 40), "+24 notas  (hoy: 104 / 200)", 26, "tinta")
    boton("boton_otra", "resultado", X+70, Y+650, 350, 84, "oro", "normal", "tambor", "Otra vez")
    boton("boton_salir_res", "resultado", X+RW-420, Y+650, 350, 84, "madera", "normal", "salir", "Salir")

def menu_movil(): menu(2376, 1080)

# ---------------------------------------------------------------- dibujo
COL = dict(tinta=(58, 40, 27, 255), tinta_suave=(98, 74, 52, 255), crema=(239, 227, 200, 255), gris=(120, 110, 96, 255), laton=(222, 178, 96, 255))
def pegar(cv, im, x, y): cv.alpha_composite(im, (int(round(x)), int(round(y))))
def teñir(im, col):
    c = COL[col]; out = Image.new("RGBA", im.size, c[:3]+(0,)); out.putalpha(im.getchannel("A")); return out
def img_para(e):
    n = e.png; im = png(n); x, y, w, h = e.r; info = IDX[n]; p = info["pad"]/2
    if info["ScaleType"] == "Slice":
        tw, th = int(round(w+2*p)), int(round(h+2*p))
        return nine_slice(im, info["SliceCenter"], tw, th, 0.5 if n != "fiebre_borde" else 1.0), x-p, y-p
    if info["ScaleType"] == "Tile":
        t = im.resize((int(w/e.kw.get("tile", 8)), int(h)), Image.LANCZOS); out = Image.new("RGBA", (int(w), int(h)))
        for xx in range(0, int(w), max(1, t.width)): out.alpha_composite(t, (xx, 0))
        return out, x, y
    if info["ScaleType"] == "Stretch": return im.resize((max(1, int(w)), max(1, int(h))), Image.LANCZOS), x, y
    im2 = im.resize((max(1, int(round(w))), max(1, int(round(h)))), Image.LANCZOS)
    if e.kw.get("tinte"): im2 = teñir(im2, e.kw["tinte"])
    return im2, x, y
def texto(cv, e):
    x, y, w, h = e.r; k = e.kw; s = k["texto"]
    if k["fuente"] == "rotulo":
        est = k["color"] if k["color"] in ("tinta", "crema", "laton") else "crema"
        al = R.medir(s, k["tam"]); alto = k["tam"] if al <= w else k["tam"]*w/al
        a = k.get("alin", "centro"); px = {"izq": x, "der": x+w, "centro": x+w/2}[a]
        R.texto(cv, (px, y+h/2+alto*0.12), s, alto, est, alin=a)
    else:
        tam = k["tam"]; f = nunito(tam, "ExtraBold" if tam > 20 else "Bold")
        while f.getlength(s) > w and tam > 10: tam -= 1; f = nunito(tam, "Bold")
        a = k.get("alin", "centro"); anchor = {"izq": "lm", "der": "rm", "centro": "mm"}[a]
        px = {"izq": x, "der": x+w, "centro": x+w/2}[a]
        txt(cv, (px, y+h/2), s, f, COL[k["color"]], anchor=anchor, shadow=(1, 120, 1.2) if k["color"] == "crema" else None)

def fondo(Wp, H, cual):
    rutas = {"menu": f"{B}/zona/render/zona_heroe.png", "juego": f"{B}/personajes/render/juego_escritorio.png", "juego_movil": f"{B}/personajes/render/juego_movil.png",
             "outro": f"{B}/personajes/render/alineacion.png"}
    p = rutas[cual]
    if not os.path.exists(p): p = f"{B}/zona/render/zona_heroe.png"
    im = Image.open(p).convert("RGBA"); sw, sh = im.size; ar = Wp/H
    if sw/sh > ar: nw = int(sh*ar); im = im.crop(((sw-nw)//2, 0, (sw-nw)//2+nw, sh))
    else: nh = int(sw/ar); im = im.crop((0, (sh-nh)//2, sw, (sh-nh)//2+nh))
    im = im.resize((Wp, H), Image.LANCZOS)
    if cual in ("menu", "outro"): im = im.filter(ImageFilter.GaussianBlur(3))
    return im

def dibujar(Wp, H, cual):
    cv = fondo(Wp, H, cual)
    for e in L:
        if e.t == "Frame":
            if e.kw.get("velo"):
                ov = Image.new("RGBA", cv.size, (18, 12, 8, int(255*e.kw["velo"]))); cv.alpha_composite(ov)
            continue
        if e.t in ("ImageLabel", "ImageButton"):
            im, x, y = img_para(e); pegar(cv, im, x, y)
        elif e.t == "TextLabel": texto(cv, e)
    return cv.convert("RGB")

# ---------------------------------------------------------------- exportación .lua
def lua_val(v):
    if isinstance(v, bool): return "true" if v else "false"
    if isinstance(v, (int, float)): return str(int(round(v))) if abs(v-round(v)) < 1e-6 else f"{v:.2f}"
    if isinstance(v, str): return '"'+v.replace('"', '\\"')+'"'
    if v is None: return "nil"
    return "{"+", ".join(lua_val(x) for x in v)+"}"
def rect_export(e):
    x, y, w, h = e.r; pd = 0
    if e.png and IDX[e.png]["ScaleType"] == "Slice": pd = IDX[e.png]["pad"]/2
    return (x-pd, y-pd, w+2*pd, h+2*pd)
def exportar(nombre):
    EXP = {e.id: rect_export(e) for e in L}; out = []
    for e in L:
        px, py = (EXP[e.p][0], EXP[e.p][1]) if e.p else (0, 0)
        rx, ry, rw, rh = EXP[e.id]
        c = [f't = "{e.t}"', f'p = {lua_val(e.p)}', f'r = {{x = {lua_val(rx-px)}, y = {lua_val(ry-py)}, w = {lua_val(rw)}, h = {lua_val(rh)}}}', f'id = "{e.id}"', f'anim = {lua_val(e.anim)}']
        if e.png: c.append(f'png = "{e.png}"')
        if e.t == "TextLabel":
            k = e.kw; c += [f'texto = {lua_val(k["texto"])}', f'fuente = "{k["fuente"]}"', f'tam = {lua_val(k["tam"])}', f'color = "{k["color"]}"', f'alin = "{k.get("alin", "centro")}"']
        if e.kw.get("tinte"): c.append(f'tinte = "{e.kw["tinte"]}"')
        if e.kw.get("tile"): c.append(f'tile = {e.kw["tile"]}')
        if e.kw.get("velo"): c.append(f'velo = {e.kw["velo"]}')
        out.append("\t\t{ "+", ".join(c)+" },")
    return f"\t{nombre} = {{\n"+"\n".join(out)+"\n\t},"

ANIM = '''Config.Anim = {
	-- Especificación de tweens (TweenService). desde = desplazamiento/escala inicial relativo a la pose final.
	-- estilo/dir = Enum.EasingStyle / Enum.EasingDirection. dur en segundos. "beat" = dura 1 tiempo del compás actual (0.6 s a 100 bpm).
	entrar_abajo     = { prop = "Position", desde = {0, 80},  transp = 1, dur = 0.38, estilo = "Back",  dir = "Out" },
	entrar_arriba    = { prop = "Position", desde = {0, -70}, transp = 1, dur = 0.32, estilo = "Back",  dir = "Out" },
	entrar_izquierda = { prop = "Position", desde = {-90, 0}, transp = 1, dur = 0.32, estilo = "Quart", dir = "Out" },
	entrar_derecha   = { prop = "Position", desde = {90, 0},  transp = 1, dur = 0.32, estilo = "Quart", dir = "Out" },
	caer_cartel      = { prop = "Position", desde = {0, -140}, dur = 0.55, estilo = "Bounce", dir = "Out", retraso = 0.1 },
	aparecer         = { prop = "Size", desde_escala = 0.6, transp = 1, dur = 0.28, estilo = "Back", dir = "Out", retraso = 0.25 },
	pulsar           = { prop = "Size", escala = 0.94, dur = 0.08, estilo = "Quad", dir = "Out", vuelta = true },       -- al pulsar cualquier botón
	pulso_suave      = { prop = "Size", escala = 1.04, dur = 0.9, estilo = "Sine", dir = "InOut", bucle = true },
	cuenta_entrar    = { prop = "Size", desde_escala = 0.2, dur = 0.18, estilo = "Back", dir = "Out" },             -- el Maestro toca ese golpe
	destello_acierto = { prop = "ImageTransparency", desde = 0, hasta = 0.25, desde_escala = 1.5, dur = 0.25, estilo = "Quad", dir = "Out" },
	temblar          = { prop = "Rotation", secuencia = {-10, 9, -6, 4, 0}, dur = 0.3 },
	latido           = { prop = "Size", escala = 1.12, dur = "beat", estilo = "Sine", dir = "Out", bucle = true, al_pulso = true },
	cambiar_turno    = { prop = "Position", desde = {0, -24}, transp = 1, dur = 0.22, estilo = "Back", dir = "Out", cambiar_png = true },
	contar_puntos    = { prop = "Text", contador = true, dur = 0.45, estilo = "Quad", dir = "Out" },               -- cuenta de valor a valor
	llenar_medidor   = { prop = "Size", eje = "X", dur = 0.25, estilo = "Quad", dir = "Out" },
	brillo_fiebre    = { prop = "ImageTransparency", desde = 0.6, hasta = 0, dur = "beat", estilo = "Sine", dir = "InOut", bucle = true, vuelta = true },
	golpe_combo      = { prop = "Size", escala = 1.22, dur = 0.12, estilo = "Back", dir = "Out", vuelta = true },   -- en cada acierto
	juicio_pop       = { prop = "Size", desde_escala = 1.6, transp = 1, dur = 0.16, estilo = "Back", dir = "Out", mantener = 0.35, salida = { prop = "Position", hasta = {0, -40}, transp = 1, dur = 0.25 } },
	golpe_boton      = { prop = "Size", escala = 0.9, dur = 0.06, estilo = "Quad", dir = "Out", vuelta = true, cambiar_png = "presionado" },
	girar_destello   = { prop = "Rotation", hasta = 360, dur = 6, estilo = "Linear", bucle = true },
	cuenta_golpe     = { prop = "Size", desde_escala = 1.8, transp = 1, dur = 0.22, estilo = "Back", dir = "Out", al_pulso = true },  -- 3, 2, 1, ¡YA! (uno por tiempo)
	sello_golpe      = { prop = "Size", desde_escala = 2.4, transp = 1, rot_desde = -25, dur = 0.3, estilo = "Back", dir = "Out", retraso = 0.6 },
	pulso_fiebre     = { prop = "ImageTransparency", desde = 0.65, hasta = 0.2, dur = "beat", estilo = "Sine", dir = "InOut", bucle = true, vuelta = true },
	aparecer_globo   = { prop = "Size", desde_escala = 0.5, transp = 1, dur = 0.2, estilo = "Back", dir = "Out" },
}
'''

def main():
    os.makedirs(f"{U}/mockups", exist_ok=True); bloques = []
    planes = [("01_menu", menu, {}, "menu", 1920), ("02_reglas", reglas, {}, "menu", 1920), ("03_cuenta", cuenta, {}, "juego", 1920),
              ("04_hud", hud, {}, "juego", 1920), ("05_hud_fiebre", hud, dict(fiebre=True), "juego", 1920), ("06_resultados", resultados, {}, "outro", 1920),
              ("07_movil_menu", menu, dict(Wp=2376), "menu", 2376), ("08_movil_hud", hud, dict(Wp=2376, movil=True), "juego_movil", 2376),
              ("09_movil_hud_fiebre", hud, dict(Wp=2376, movil=True, fiebre=True), "juego_movil", 2376), ("10_movil_resultados", resultados, dict(Wp=2376), "outro", 2376)]
    for nom, fn, kw, bg, Wp in planes:
        fn(**kw); im = dibujar(Wp, 1080, bg); im.save(f"{U}/mockups/{nom}.png", optimize=True)
        bloques.append(exportar(nom[3:])); print(nom, len(L))
    cab = '''--[[
	TamborUIConfig (ModuleScript) · El Tambor del Compás · Mixing Line
	Generado por _gen/ui_mockups.py con LOS MISMOS números que dibujan ui/mockups/.
	Cada elemento: { t, p, r = {x, y, w, h}, id, anim } (+ opcionales: png, texto, fuente, tam, color, alin, tinte, tile, velo).
	- r en píxeles 1x de la pantalla de referencia (Ref: 1920x1080 escritorio, 2376x1080 móvil), RELATIVO a la caja exportada del padre p.
	- Las 9-slice vienen con su sombra incluida (r = caja visible + pad/2 por lado). SliceScale = 0.5 (piezas @2x), salvo fiebre_borde (1).
	- tinte = color de ImageColor3 para los iconos blancos (png/iconos). velo = negro con transparencia 1 - velo.
	- anim = clave de Config.Anim. Los textos son de maqueta (los pone el juego).
	- Colores: tinta #3A281B, tinta_suave #624A34, crema #EFE3C8, gris #786E60, laton #DEB260.
]]
local Config = {}
Config.Ref = { escritorio = {1920, 1080}, movil = {2376, 1080} }
Config.SliceScale = 0.5
Config.SliceScaleExcepciones = { fiebre_borde = 1 }
Config.Colores = { tinta = Color3.fromRGB(58, 40, 27), tinta_suave = Color3.fromRGB(98, 74, 52), crema = Color3.fromRGB(239, 227, 200), gris = Color3.fromRGB(120, 110, 96), laton = Color3.fromRGB(222, 178, 96) }
Config.Fuentes = { rotulo = "MixingRotulo (fuente de carga-y-ruleta/tipografia)", nunito = "Enum.Font.Nunito / FontFace Nunito ExtraBold" }
Config.Juicios = { perfecto = "juicio_perfecto", bien = "juicio_bien", justo = "juicio_justo", fallo = "juicio_fallo" }
Config.Rangos = { S = "sello_oro", A = "sello_rojo", B = "sello_cobre", C = "sello_gris" }
'''
    open(f"{U}/TamborUIConfig.lua", "w").write(cab+ANIM+"Config.Pantallas = {\n"+"\n".join(bloques)+"\n}\nreturn Config\n")

if __name__ == "__main__":
    main()
