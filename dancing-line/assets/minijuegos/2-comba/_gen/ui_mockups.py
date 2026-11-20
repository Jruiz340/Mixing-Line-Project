# La Comba de los Golems · maquetas UI + CombaUIConfig.lua desde LA MISMA lista de elementos.
# r = caja en px 1x de la pantalla de referencia (1920x1080 escritorio / 2376x1080 móvil).
# En el .lua: r relativo a la caja exportada del padre; 9-slice ya ampliadas con pad/2 por lado (convención tablero-v5 / Tambor).
# MÓVIL: el salto es el botón NATIVO de Roblox (abajo a la derecha) y el joystick va abajo a la izquierda -> ninguna pieza en
# las esquinas inferiores (zona prohibida: 680x400 px en cada esquina inferior de la pantalla de referencia móvil).
import sys, os, json, math
import numpy as np
sys.path.insert(0, "/workspace/mixing-line-v5/pausa-y-ajustes/_scripts"); sys.path.insert(0, "/workspace/mixing-line-v5/carga-y-ruleta/_scripts")
sys.path.insert(0, "/workspace/ui-juego/scripts")
from ui6 import txt
from ui5 import nunito
import rotulo as R
from lib import nine_slice
from PIL import Image, ImageDraw, ImageFilter
B = "/workspace/mixing-line-v5/minijuegos-ritmo/2-comba"; U = f"{B}/ui"
IDX = json.load(open(f"{U}/png_index.json"))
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
def cabecera(p, x, y, w, h, tit, sub=None):
    I("cabecera", p, (x, y, w, h), "cabecera_comba", anim="caer_cartel")
    T("cabecera_titulo", "cabecera", (x+110, y+22, w-220, h*0.46), tit, h*0.30, "crema", "rotulo")
    if sub: T("cabecera_subtitulo", "cabecera", (x+120, y+h*0.56, w-240, h*0.2), sub, h*0.13, "crema")
def area(Wp, movil):
    """márgenes: arriba deja libre la barra de Roblox; en móvil, insets laterales de 210."""
    return dict(top=96 if movil else 64, lado=210 if movil else 40, cx=Wp/2)

# ---------------------------------------------------------------- frase de ejemplo (8 tiempos de la barra)
FRASE = ["salto", "salto", "salto", "silencio", "salto", "doble", "salto", "salto"]
def barra_compas(p, cx, y, activa, silencio_activo=False):
    w, h = 900, 124; x = cx - w/2
    I("compas", p, (x, y, w, h), "compas_barra", anim="entrar_arriba")
    d, paso = 86, 104; x0 = cx - (7*paso + d)/2; yb = y + (h - d)/2
    for i, k in enumerate(FRASE):
        bx = x0 + i*paso; bid = f"compas_t{i+1}"
        if i < activa: I(f"{bid}_brillo", "compas", (bx - d*0.1, yb - d*0.1, d*1.2, d*1.2), "cuenta_superada")
        I(bid, "compas", (bx, yb, d, d), "cuenta_hueco")
        I(f"{bid}_cuenta", bid, (bx + d*0.06, yb + d*0.06, d*0.88, d*0.88), f"cuenta_{k}", anim="cuenta_entrar")
        if i == activa:
            I(f"{bid}_halo", bid, (bx - d*0.12, yb - d*0.12, d*1.24, d*1.24), "cuenta_activa_silencio" if k == "silencio" else "cuenta_activa", anim="latido")
            I("compas_cursor", "compas", (bx + d/2 - 20, y - 22, 40, 37), "compas_cursor", anim="mover_cursor")
def supervivientes(p, x, y, vivos, total):
    I("supervivientes", p, (x, y, 330, 116), "placa_supervivientes", anim="entrar_izquierda")
    I("supervivientes_icono", "supervivientes", (x + 20, y + 22, 72, 72), "icono_saltador", tinte="laton")
    T("supervivientes_valor", "supervivientes", (x + 104, y + 10, 204, 62), f"{vivos} / {total}", 52, "crema", "rotulo", anim="golpe_valor")
    T("supervivientes_etiqueta", "supervivientes", (x + 104, y + 70, 204, 32), "en pie", 24, "crema")
def dial(p, x, y, saltos, seg, bpm, brillo=False):
    S = 196
    if brillo: I("dial_brillo", p, (x - 10, y - 10, S + 20, S + 20), "dial_brillo", anim="destello")
    I("dial", p, (x, y, S, S), "dial_racha", anim="entrar_derecha")
    for k in range(seg): I(f"dial_seg_{k+1}", "dial", (x, y, S, S), "dial_segmento", rot=45*k, anim="aparecer_seg")
    T("dial_valor", "dial", (x + 40, y + 58, S - 80, 62), str(saltos), 56, "crema", "rotulo", anim="golpe_valor")
    T("dial_etiqueta", "dial", (x + 40, y + 114, S - 80, 26), "saltos", 20, "crema")
    I("bpm", p, (x - 2, y + S + 6, 200, 70), "placa_bpm", anim="entrar_derecha")
    I("bpm_icono", "bpm", (x + 22, y + S + 21, 40, 40), "icono_metronomo", tinte="laton")
    T("bpm_valor", "bpm", (x + 70, y + S + 10, 112, 60), f"{bpm} bpm", 28, "crema", alin="izq")
def pista_teclado(p, cx, H):
    I("tecla", p, (cx - 200, H - 112, 260, 84), "tecla_espacio", anim="pulso_suave")
    T("tecla_texto", "tecla", (cx - 200, H - 110, 260, 66), "Espacio", 30, "tinta")
    T("tecla_accion", p, (cx + 74, H - 112, 160, 74), "= saltar", 30, "crema", alin="izq")

# ---------------------------------------------------------------- pantallas
def menu(Wp=1920, H=1080, movil=False):
    L.clear(); a = area(Wp, movil); cx = a["cx"]
    add("Frame", "pantalla", None, (0, 0, Wp, H), velo=0.25)
    PW, PH = 820, 800; X, Y = cx - PW/2, 186 if not movil else 196
    I("panel", "pantalla", (X, Y, PW, PH), "panel_comba", anim="entrar_abajo")
    cabecera("panel", cx - 430, Y - 116, 860, 180, "La Comba de los Golems")
    I("boton_cerrar", "panel", (X + PW - 50, Y - 34, 84, 84), "boton_madera_normal", anim="pulsar")
    I("boton_cerrar_icono", "boton_cerrar", (X + PW - 26, Y - 12, 36, 36), "icono_cerrar", tinte="crema")
    T("lema_1", "panel", (X + 50, Y + 84, PW - 100, 34), "Tío Molinete y Doña Badajo giran la cuerda.", 26, "crema")
    T("lema_2", "panel", (X + 50, Y + 118, PW - 100, 34), "Salta en cada golpe, quieto en los silencios. ¡Gana el último en pie!", 22, "crema")
    QX, QY = X + 40, Y + 170
    I("cola", "panel", (QX, QY, 740, 300), "placa_cola")
    I("cola_icono", "cola", (QX + 30, QY + 18, 38, 38), "icono_grupo", tinte="laton")
    T("cola_titulo", "cola", (QX + 78, QY + 14, 300, 46), "En la cola", 26, "crema", alin="izq")
    T("cola_valor", "cola", (QX + 470, QY + 14, 240, 46), "5 / 12", 34, "laton", "rotulo", alin="der", anim="golpe_valor")
    nombres = ["Tú", "Lucía", "Mateo", "Valen", "Sofi"] + [""]*7
    d, paso = 84, 112; x0 = QX + 370 - (5*paso + d)/2
    for i, nmb in enumerate(nombres):
        fila, col = divmod(i, 6); sx, sy = x0 + col*paso, QY + 72 + fila*112
        est = "tu" if i == 0 else ("ocupada" if nmb else "vacia")
        I(f"cola_{i+1}", "cola", (sx, sy, d, d), f"cola_ranura_{est}", anim="aparecer" if est != "vacia" else None)
        if nmb: T(f"cola_{i+1}_nombre", f"cola_{i+1}", (sx - 14, sy + d - 2, d + 28, 24), nmb, 18, "laton" if est == "tu" else "crema")
    I("espera_icono", "panel", (X + 70, Y + 500, 40, 40), "icono_reloj", tinte="laton")
    T("espera_texto", "panel", (X + 120, Y + 494, 420, 52), "La ronda empieza en", 26, "crema", alin="izq")
    T("espera_valor", "panel", (X + 430, Y + 490, 150, 60), "0:08", 44, "laton", "rotulo", alin="izq", anim="latido")
    I("record", "panel", (X + 70, Y + 560, PW - 140, 96), "placa_puntos")
    I("record_icono", "record", (X + 100, Y + 586, 44, 44), "icono_corona", tinte="laton")
    T("record_etiqueta", "record", (X + 160, Y + 566, 220, 84), "Récord de hoy", 24, "crema", alin="izq")
    T("record_valor", "record", (X + 360, Y + 566, PW - 470, 84), "87 saltos · Lucía", 36, "laton", "rotulo", alin="der")
    boton("boton_reglas", "panel", X + 60, Y + 682, 330, 84, "madera", "normal", "reglas", "Cómo se juega")
    boton("boton_unirse", "panel", X + PW - 390, Y + 682, 330, 84, "cera", "normal", "saltador", "¡Me apunto!", anim="pulso_suave")

def reglas(Wp=1920, H=1080, movil=False):
    L.clear(); a = area(Wp, movil); cx = a["cx"]
    add("Frame", "pantalla", None, (0, 0, Wp, H), velo=0.4)
    TW, TH = 900, 620; X, Y = cx - TW/2, 230
    I("tarjeta", "pantalla", (X, Y, TW, TH), "tarjeta_reglas", anim="entrar_abajo")
    cabecera("tarjeta", cx - 430, Y - 120, 860, 180, "Cómo se juega")
    filas = (("cuerda", "Salta cuando la cuerda toca el suelo", "Cada golpe del compás, un salto. Mira la barra de arriba."),
             ("silencio", "¡Silencio! = quieto", "Las cuentas rojas no suenan: si saltas, te enredas."),
             ("metronomo", "Cada 8 saltos, más rápido", "Doble tiempo: la cuerda pasa dos veces en un solo salto alto."),
             ("corona", "El último en pie gana", "Quien se enreda mira desde la grada hasta la próxima ronda."))
    for i, (ic, t1, t2) in enumerate(filas):
        y = Y + 70 + i*112
        I(f"regla_{i+1}_icono", "tarjeta", (X + 70, y + 14, 70, 70), f"icono_{ic}", tinte="tinta_suave")
        T(f"regla_{i+1}_titulo", "tarjeta", (X + 170, y + 4, 660, 46), t1, 32, "tinta", alin="izq")
        T(f"regla_{i+1}_texto", "tarjeta", (X + 170, y + 50, 660, 40), t2, 22, "tinta_suave", alin="izq")
        if i < 3: I(f"regla_{i+1}_sep", "tarjeta", (X + 160, y + 98, 680, 22), "fila_separador")
    if movil:
        T("controles", "tarjeta", (X + 60, Y + 520, TW - 120, 40), "Salta con el botón de salto de la pantalla.", 24, "tinta")
    else:
        I("controles_tecla", "tarjeta", (X + 200, Y + 516, 200, 64), "tecla_espacio")
        T("controles_tecla_texto", "controles_tecla", (X + 200, Y + 516, 200, 52), "Espacio", 24, "tinta")
        I("controles_mando", "tarjeta", (X + 420, Y + 516, 64, 64), "tecla_redonda")
        T("controles_mando_letra", "controles_mando", (X + 420, Y + 518, 64, 54), "A", 30, "tinta", "rotulo")
        T("controles_texto", "tarjeta", (X + 500, Y + 516, 300, 64), "o toca saltar", 24, "tinta", alin="izq")
    boton("boton_entendido", "tarjeta", cx - 170, Y + TH - 30, 340, 84, "oro", "normal", "saltador", "¡Entendido!")

def cuenta(Wp=1920, H=1080, movil=False, n="3"):
    L.clear(); a = area(Wp, movil); cx = a["cx"]
    add("Frame", "pantalla", None, (0, 0, Wp, H))
    S = 380; y = 250 if not movil else 260
    I("cuenta_destello", "pantalla", (cx - S*0.85, y + S/2 - S*0.85, S*1.7, S*1.7), "cuenta_destello", anim="girar_destello")
    I("cuenta_aro", "pantalla", (cx - S/2, y, S, S), "cuenta_cuerda", anim="cuenta_golpe")
    T("cuenta_numero", "cuenta_aro", (cx - S/2, y + S*0.16, S, S*0.62), n, S*0.5, "tinta", "rotulo", anim="cuenta_golpe")
    I("aviso", "pantalla", (cx - 340, y - 170, 680, 160), "aviso_doble", anim="caer_cartel")
    T("aviso_texto", "aviso", (cx - 260, y - 140, 520, 96), "¡Al círculo!", 52, "tinta", "rotulo")
    supervivientes("pantalla", a["lado"], a["top"], 12, 12)
    I("consejo", "pantalla", (cx - 280, H - 250, 560, 80), "consejo_movil", anim="aparecer")
    if movil:
        I("consejo_icono", "consejo", (cx - 250, H - 232, 44, 44), "icono_saltador", tinte="tinta_suave")
        T("consejo_texto", "consejo", (cx - 196, H - 250, 456, 80), "Salta con el botón de salto", 26, "tinta", alin="izq")
    else:
        I("consejo_icono", "consejo", (cx - 250, H - 232, 44, 44), "icono_cuerda", tinte="tinta_suave")
        T("consejo_texto", "consejo", (cx - 196, H - 250, 456, 80), "Mira la cuerda y escucha el golpe", 24, "tinta", alin="izq")

def hud(Wp=1920, H=1080, movil=False, modo="normal"):
    L.clear(); a = area(Wp, movil); cx, top, lado = a["cx"], a["top"], a["lado"]
    add("Frame", "pantalla", None, (0, 0, Wp, H))
    if modo == "silencio": I("silencio_borde", "pantalla", (0, 0, Wp, H), "silencio_borde", anim="pulso_silencio")
    activa = {"normal": 4, "silencio": 3, "doble": 5}[modo]
    barra_compas("pantalla", cx, top + 16, activa)
    supervivientes("pantalla", lado, top, 7, 12)
    dial("pantalla", Wp - lado - 196, top, 23 if modo != "doble" else 32, 7 if modo == "normal" else (6 if modo == "silencio" else 0), 120 if modo != "doble" else 140, brillo=(modo == "doble"))
    if modo == "silencio":
        I("aviso", "pantalla", (cx - 340, top + 190, 680, 160), "aviso_silencio", anim="aviso_sacudida")
        T("aviso_texto", "aviso", (cx - 250, top + 222, 500, 64), "¡Silencio!", 56, "crema", "rotulo")
        T("aviso_sub", "aviso", (cx - 250, top + 282, 500, 34), "no saltes", 26, "crema")
    if modo == "doble":
        I("aviso", "pantalla", (cx - 340, top + 190, 680, 160), "aviso_doble", anim="caer_cartel")
        T("aviso_texto", "aviso", (cx - 250, top + 222, 500, 64), "¡Doble tiempo!", 50, "tinta", "rotulo")
        T("aviso_sub", "aviso", (cx - 250, top + 282, 500, 34), "la cuerda pasa dos veces · ¡salto alto!", 22, "tinta")
    if not movil: pista_teclado("pantalla", cx, H)

def eliminado(Wp=1920, H=1080, movil=False):
    L.clear(); a = area(Wp, movil); cx, top, lado = a["cx"], a["top"], a["lado"]
    add("Frame", "pantalla", None, (0, 0, Wp, H), velo=0.12)
    barra_compas("pantalla", cx, top + 16, 6)
    supervivientes("pantalla", lado, top, 4, 12)
    dial("pantalla", Wp - lado - 196, top, 23, 0, 140)
    BW, BH = 780, 190; y = top + 180
    I("eliminado", "pantalla", (cx - BW/2, y, BW, BH), "banner_eliminado", anim="caer_cartel")
    I("eliminado_icono", "eliminado", (cx - 300, y + 58, 72, 72), "icono_caido", tinte="crema")
    T("eliminado_titulo", "eliminado", (cx - 210, y + 42, 470, 64), "¡Te enredaste!", 52, "crema", "rotulo")
    T("eliminado_sub", "eliminado", (cx - 210, y + 102, 470, 34), "23 saltos · puesto 5º de 12", 24, "laton")
    I("espectador", "pantalla", (cx - 280, H - 250, 560, 80), "consejo_movil", anim="aparecer")
    I("espectador_icono", "espectador", (cx - 250, H - 232, 44, 44), "icono_grupo", tinte="tinta_suave")
    T("espectador_texto", "espectador", (cx - 196, H - 250, 456, 80), "Mirando desde la grada · quedan 4", 24, "tinta", alin="izq")

def resultados(Wp=1920, H=1080, movil=False, rango="A"):
    L.clear(); a = area(Wp, movil); cx = a["cx"]
    add("Frame", "pantalla", None, (0, 0, Wp, H), velo=0.45)
    RW, RH = 900, 820; X, Y = cx - RW/2, 200
    I("resultado", "pantalla", (X, Y, RW, RH), "resultado_tarjeta", anim="entrar_abajo")
    I("resultado_cinta", "resultado", (cx - 430, Y - 80, 860, 150), "resultado_cinta", anim="caer_cartel")
    T("resultado_titulo", "resultado_cinta", (cx - 280, Y - 68, 560, 80), "¡Gana Lucía!", 50, "crema", "rotulo")
    # podio (720x300) con nombres
    PX, PY = cx - 360, Y + 60
    I("podio", "resultado", (PX, PY, 720, 300), "podio", anim="aparecer")
    cajon = {2: (60, 150), 1: (260, 210), 3: (460, 110)}; gente = {1: ("Lucía", "61"), 2: ("Tú", "48"), 3: ("Mateo", "40")}
    for pos, (dx, h) in cajon.items():
        bx = PX + dx; by = PY + 300 - h - 8
        T(f"podio_{pos}_num", "podio", (bx + 64, by + 30, 72, 64), str(pos), 44, "crema" if pos != 1 else "tinta", "rotulo")
        T(f"podio_{pos}_nombre", "podio", (bx, by - 72, 200, 38), gente[pos][0], 30, "tinta")
        T(f"podio_{pos}_saltos", "podio", (bx, by - 38, 200, 30), gente[pos][1] + " saltos", 20, "tinta_suave")
    sello = {"S": "sello_oro", "A": "sello_rojo", "B": "sello_cobre", "C": "sello_gris"}[rango]
    SY = Y + 390
    I("sello", "resultado", (X + 60, SY, 220, 220), sello, anim="sello_golpe")
    T("sello_letra", "sello", (X + 60, SY + 34, 220, 140), rango, 116, "crema" if rango != "S" else "tinta", "rotulo")
    T("sello_nombre", "sello", (X + 40, SY + 222, 260, 30), "Pies de pluma", 22, "tinta")
    filas = (("saltador", "Saltos", "48"), ("silencio", "Silencios superados", "9"), ("fuego", "Racha máxima", "31"), ("grupo", "Puesto", "2 / 12"))
    for i, (ic, t1, v) in enumerate(filas):
        y = SY + i*58
        I(f"fila_{i+1}_icono", "resultado", (X + 320, y + 8, 40, 40), f"icono_{ic}", tinte="tinta_suave")
        T(f"fila_{i+1}_nombre", "resultado", (X + 374, y, 300, 56), t1, 26, "tinta", alin="izq")
        T(f"fila_{i+1}_valor", "resultado", (X + 640, y, 200, 56), v, 32, "tinta", "rotulo", alin="der", anim="contar_puntos")
        I(f"fila_{i+1}_sep", "resultado", (X + 320, y + 50, 520, 22), "fila_separador")
    I("nuevo_record", "resultado", (X + RW - 250, SY + 238, 200, 80), "placa_record", anim="sello_golpe")
    I("nuevo_record_icono", "nuevo_record", (X + RW - 230, SY + 260, 34, 34), "icono_corona", tinte="laton")
    T("nuevo_record_texto", "nuevo_record", (X + RW - 190, SY + 250, 130, 54), "¡Récord!", 22, "crema", alin="izq")
    T("premio", "resultado", (X + 320, SY + 246, 300, 60), "+24 notas  (hoy: 104 / 200)", 24, "tinta", alin="izq")
    boton("boton_otra", "resultado", X + 80, Y + RH - 120, 350, 84, "cera", "normal", "cuerda", "Otra ronda")
    boton("boton_salir_res", "resultado", X + RW - 430, Y + RH - 120, 350, 84, "madera", "normal", "salir", "Salir")
# ---------------------------------------------------------------- dibujo
COL = dict(tinta=(58, 40, 27, 255), tinta_suave=(98, 74, 52, 255), crema=(239, 227, 200, 255), gris=(120, 110, 96, 255), laton=(222, 178, 96, 255))
def pegar(cv, im, x, y): cv.alpha_composite(im, (int(round(x)), int(round(y))))
def teñir(im, col):
    c = COL[col]; out = Image.new("RGBA", im.size, c[:3]+(0,)); out.putalpha(im.getchannel("A")); return out
def img_para(e):
    n = e.png; im = png(n); x, y, w, h = e.r; info = IDX[n]; p = info["pad"]/2
    if info["ScaleType"] == "Slice":
        tw, th = int(round(w+2*p)), int(round(h+2*p))
        return nine_slice(im, info["SliceCenter"], tw, th, 0.5 if n != "silencio_borde" else 1.0), x-p, y-p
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
        if e.kw.get("rot"): c.append(f'rot = {e.kw["rot"]}')
        out.append("\t\t{ "+", ".join(c)+" },")
    return f"\t{nombre} = {{\n"+"\n".join(out)+"\n\t},"


_img_para0 = img_para
def img_para(e):
    im, x, y = _img_para0(e)
    if e.kw.get("rot"): im = im.rotate(-e.kw["rot"], resample=Image.BICUBIC)
    return im, x, y
def fondo(Wp, H, cual):
    R_ = f"{B}/personajes/render"
    rutas = {"menu": f"{B}/zona/render/zona_heroe.png", "juego": f"{R_}/juego_escritorio.png", "juego_movil": f"{R_}/juego_movil.png",
             "eliminado": f"{R_}/juego_eliminado.png", "eliminado_movil": f"{R_}/juego_eliminado_movil.png", "outro": f"{R_}/reparto_zona.png"}
    p = rutas[cual]
    if not os.path.exists(p): print("  (falta fondo", p, ")"); p = f"{B}/zona/render/zona_heroe.png"
    im = Image.open(p).convert("RGBA"); sw, sh = im.size; ar = Wp/H
    if sw/sh > ar: nw = int(sh*ar); im = im.crop(((sw-nw)//2, 0, (sw-nw)//2+nw, sh))
    else: nh = int(sw/ar); im = im.crop((0, (sh-nh)//2, sw, (sh-nh)//2+nh))
    im = im.resize((Wp, H), Image.LANCZOS)
    if cual in ("menu", "outro"): im = im.filter(ImageFilter.GaussianBlur(3))
    return im
ZONA_MOVIL = (680, 400)   # esquinas inferiores reservadas (joystick / botón de salto nativo)
def comprobar_esquinas(Wp, H, nombre):
    zw, zh = ZONA_MOVIL
    for e in L:
        if e.t == "Frame" or e.id == "silencio_borde": continue
        x, y, w, h = e.r
        if y + h > H - zh and (x < zw or x + w > Wp - zw): raise SystemExit(f"{nombre}: {e.id} invade una esquina inferior {e.r}")

ANIM = '''Config.Anim = {
	-- Tweens (TweenService). desde = desplazamiento/escala inicial relativo a la pose final. dur en s; "beat" = 1 tiempo del tempo actual.
	entrar_abajo     = { prop = "Position", desde = {0, 80},  transp = 1, dur = 0.38, estilo = "Back",  dir = "Out" },
	entrar_arriba    = { prop = "Position", desde = {0, -70}, transp = 1, dur = 0.32, estilo = "Back",  dir = "Out" },
	entrar_izquierda = { prop = "Position", desde = {-90, 0}, transp = 1, dur = 0.32, estilo = "Quart", dir = "Out" },
	entrar_derecha   = { prop = "Position", desde = {90, 0},  transp = 1, dur = 0.32, estilo = "Quart", dir = "Out" },
	caer_cartel      = { prop = "Position", desde = {0, -140}, dur = 0.55, estilo = "Bounce", dir = "Out", retraso = 0.1 },
	aparecer         = { prop = "Size", desde_escala = 0.6, transp = 1, dur = 0.28, estilo = "Back", dir = "Out", retraso = 0.15 },
	pulsar           = { prop = "Size", escala = 0.94, dur = 0.08, estilo = "Quad", dir = "Out", vuelta = true },
	pulso_suave      = { prop = "Size", escala = 1.04, dur = 0.9, estilo = "Sine", dir = "InOut", bucle = true },
	latido           = { prop = "Size", escala = 1.12, dur = "beat", estilo = "Sine", dir = "Out", bucle = true, al_pulso = true },
	cuenta_entrar    = { prop = "Size", desde_escala = 0.2, dur = 0.18, estilo = "Back", dir = "Out" },              -- al entrar una frase nueva
	mover_cursor     = { prop = "Position", eje = "X", dur = 0.12, estilo = "Quad", dir = "Out", al_pulso = true },  -- salta a la cuenta siguiente en cada golpe
	golpe_valor      = { prop = "Size", escala = 1.2, dur = 0.12, estilo = "Back", dir = "Out", vuelta = true },      -- al cambiar el número
	aparecer_seg     = { prop = "ImageTransparency", desde = 1, hasta = 0, desde_escala = 1.25, dur = 0.15, estilo = "Back", dir = "Out" },
	destello         = { prop = "ImageTransparency", desde = 0, hasta = 1, desde_escala = 0.8, escala = 1.3, dur = 0.6, estilo = "Quad", dir = "Out" },
	aviso_sacudida   = { prop = "Rotation", secuencia = {-6, 5, -3, 2, 0}, dur = 0.3, luego = "latido" },
	pulso_silencio   = { prop = "ImageTransparency", desde = 0.65, hasta = 0.25, dur = "beat", estilo = "Sine", dir = "InOut", bucle = true, vuelta = true },
	contar_puntos    = { prop = "Text", contador = true, dur = 0.45, estilo = "Quad", dir = "Out" },
	girar_destello   = { prop = "Rotation", hasta = 360, dur = 6, estilo = "Linear", bucle = true },
	cuenta_golpe     = { prop = "Size", desde_escala = 1.8, transp = 1, dur = 0.22, estilo = "Back", dir = "Out", al_pulso = true },  -- 3, 2, 1, ¡YA!
	sello_golpe      = { prop = "Size", desde_escala = 2.4, transp = 1, rot_desde = -25, dur = 0.3, estilo = "Back", dir = "Out", retraso = 0.6 },
}
'''

def main():
    os.makedirs(f"{U}/mockups", exist_ok=True); bloques = []
    planes = [("01_menu", menu, {}, "menu"), ("02_reglas", reglas, {}, "menu"), ("03_cuenta", cuenta, {}, "juego"),
              ("04_hud", hud, {}, "juego"), ("05_hud_silencio", hud, dict(modo="silencio"), "juego"), ("06_hud_doble", hud, dict(modo="doble"), "juego"),
              ("07_eliminado", eliminado, {}, "eliminado"), ("08_resultados", resultados, {}, "outro"),
              ("09_movil_menu", menu, dict(movil=True), "menu"), ("10_movil_reglas", reglas, dict(movil=True), "menu"), ("11_movil_cuenta", cuenta, dict(movil=True), "juego_movil"),
              ("12_movil_hud", hud, dict(movil=True), "juego_movil"), ("13_movil_hud_silencio", hud, dict(movil=True, modo="silencio"), "juego_movil"),
              ("14_movil_hud_doble", hud, dict(movil=True, modo="doble"), "juego_movil"),
              ("15_movil_eliminado", eliminado, dict(movil=True), "eliminado_movil"), ("16_movil_resultados", resultados, dict(movil=True), "outro")]
    for nom, fn, kw, bg in planes:
        Wp = 2376 if kw.get("movil") else 1920
        fn(Wp=Wp, **kw)
        if kw.get("movil"): comprobar_esquinas(Wp, 1080, nom)
        im = dibujar(Wp, 1080, bg); im.save(f"{U}/mockups/{nom}.png", optimize=True)
        bloques.append(exportar(nom[3:])); print(nom, len(L))
    cab = '''--[[
	CombaUIConfig (ModuleScript) · La Comba de los Golems · Mixing Line
	Generado por _gen/ui_mockups.py con LOS MISMOS números que dibujan ui/mockups/.
	Cada elemento: { t, p, r = {x, y, w, h}, id, anim } (+ opcionales: png, texto, fuente, tam, color, alin, tinte, tile, velo, rot).
	- r en píxeles 1x de la pantalla de referencia (Ref: 1920x1080 escritorio, 2376x1080 móvil), RELATIVO a la caja exportada del padre p.
	- Las 9-slice vienen con su sombra incluida (r = caja visible + pad/2 por lado). SliceScale = 0.5 (piezas @2x), salvo silencio_borde (1).
	- tinte = ImageColor3 para los iconos blancos. velo = negro con transparencia 1 - velo. rot = Rotation (segmentos del dial: k*45).
	- anim = clave de Config.Anim. Los textos son de maqueta (los pone el juego).
	- MÓVIL: el salto es el botón NATIVO de Roblox. Config.ZonaLibreMovil = esquinas inferiores que NUNCA se ocupan.
	- Colores: tinta #3A281B, tinta_suave #624A34, crema #EFE3C8, gris #786E60, laton #DEB260.
]]
local Config = {}
Config.Ref = { escritorio = {1920, 1080}, movil = {2376, 1080} }
Config.SliceScale = 0.5
Config.SliceScaleExcepciones = { silencio_borde = 1 }
Config.ZonaLibreMovil = { ancho = 680, alto = 400 } -- px de referencia en cada esquina inferior (joystick izq. / botón de salto der.)
Config.Colores = { tinta = Color3.fromRGB(58, 40, 27), tinta_suave = Color3.fromRGB(98, 74, 52), crema = Color3.fromRGB(239, 227, 200), gris = Color3.fromRGB(120, 110, 96), laton = Color3.fromRGB(222, 178, 96) }
Config.Fuentes = { rotulo = "MixingRotulo (fuente de carga-y-ruleta/tipografia)", nunito = "Enum.Font.Nunito / FontFace Nunito ExtraBold" }
Config.Cuentas = { salto = "cuenta_salto", silencio = "cuenta_silencio", doble = "cuenta_doble" }
Config.Halo = { salto = "cuenta_activa", doble = "cuenta_activa", silencio = "cuenta_activa_silencio" }
Config.ColaRanura = { vacia = "cola_ranura_vacia", ocupada = "cola_ranura_ocupada", tu = "cola_ranura_tu" }
Config.Rangos = { S = "sello_oro", A = "sello_rojo", B = "sello_cobre", C = "sello_gris" }
Config.NombreRango = { S = "Pies de compás", A = "Pies de pluma", B = "Buen brinco", C = "A la próxima" }
Config.DialSegmentos = 8 -- saltos por escalón de tempo (igual que CombaJuego.SALTOS_POR_TEMPO)
'''
    open(f"{U}/CombaUIConfig.lua", "w").write(cab + ANIM + "Config.Pantallas = {\n" + "\n".join(bloques) + "\n}\nreturn Config\n")

if __name__ == "__main__":
    main()
