# Duelo de Líneas · maquetas UI + DueloUIConfig.lua desde LA MISMA lista de elementos (motor de maquetas de la Comba).
# r = caja en px 1x de la pantalla de referencia (1920x1080 escritorio / 2376x1080 móvil).
# MÓVIL: durante la ronda se toca la MITAD izquierda/derecha de la pantalla (los controles nativos se ocultan); aun así
# ninguna pieza entra en las esquinas inferiores (680x400) para que menú y resultados convivan con joystick y salto nativos.
import sys, os, importlib.util
_sp = importlib.util.spec_from_file_location("mock_comba", "/workspace/mixing-line-v5/minijuegos-ritmo/2-comba/_gen/ui_mockups.py")
M = importlib.util.module_from_spec(_sp); _sp.loader.exec_module(M)
from PIL import Image, ImageFilter
import json
B = "/workspace/mixing-line-v5/minijuegos-ritmo/3-duelo"; U = f"{B}/ui"
M.B, M.U = B, U; M.IDX = json.load(open(f"{U}/png_index.json")); M._c.clear()
L, add, I, T, boton, area, Rn = M.L, M.add, M.I, M.T, M.boton, M.area, M.Rn

def cabecera(p, x, y, w, h, tit):
    I("cabecera", p, (x, y, w, h), "cabecera_duelo", anim="caer_cartel")
    T("cabecera_titulo", "cabecera", (x+110, y+22, w-220, h*0.46), tit, h*0.30, "crema", "rotulo")

JUG = [("Tú", "rombo", 1, 4, True, False, True), ("Lucía", "circulo", 0, 2, True, False, False),
       ("Autómata", "triangulo", 0, 1, False, True, False), ("Mateo", "cuadrado", 1, 3, True, False, False)]
SLOTC = ["#B04A3C", "#4F7CA6", "#6E9447", "#8A5A9C"]
def tarjeta(p, k, x, y, j, vivo=None):
    nom, forma, rondas, dor, v, bot, yo = j
    if vivo is not None: v = vivo
    tid = f"jugador_{k}"
    I(tid, p, (x, y, 300, 112), "tarjeta_jugador", anim="entrar_izquierda" if x < 900 else "entrar_derecha")
    I(f"{tid}_anillo", tid, (x + 14, y + 12, 88, 88), "anillo_hueco", tinte_hex=SLOTC[k-1])
    I(f"{tid}_retrato", tid, (x + 18, y + 16, 80, 80), "cola_ranura_bot" if bot else ("cola_ranura_tu" if yo else "cola_ranura_ocupada"))
    I(f"{tid}_marco", tid, (x + 14, y + 12, 88, 88), "marco_retrato")
    I(f"{tid}_emblema", tid, (x + 74, y + 70, 32, 32), f"emblema_{forma}", tinte_hex=SLOTC[k-1])
    T(f"{tid}_nombre", tid, (x + 112, y + 14, 170, 40), nom, 26, "laton" if yo else "crema", alin="izq")
    for r in range(2): I(f"{tid}_pip{r+1}", tid, (x + 112 + r*34, y + 62, 30, 30), "pip_ganado" if r < rondas else "pip_vacio")
    I(f"{tid}_dor_icono", tid, (x + 196, y + 64, 28, 28), "icono_dorado", tinte="laton")
    T(f"{tid}_dor", tid, (x + 228, y + 58, 60, 40), str(dor), 26, "crema", alin="izq", anim="golpe_valor")
    if not v: add("Frame", f"{tid}_apagado", tid, (x + 8, y + 8, 284, 96), velo=0.5)
def tarjetas(p, Wp, top, lado, vivos=(True, True, True, True)):
    xs = [lado, lado + 316, Wp - lado - 616, Wp - lado - 300]
    for k in range(4): tarjeta(p, k + 1, xs[k], top, JUG[k], vivos[k])
def ronda_pulso(p, cx, top, rnd=2, t="0:41", bpm=112, cierre=0.4):
    I("ronda", p, (cx - 150, top, 300, 110), "placa_ronda", anim="entrar_arriba")
    T("ronda_texto", "ronda", (cx - 130, top + 12, 260, 56), f"Ronda {rnd} / 3", 40, "crema", "rotulo")
    T("ronda_sub", "ronda", (cx - 130, top + 64, 260, 32), f"{t} · {bpm} bpm", 22, "laton")
    S = 128; y = top + 118
    I("pulso", p, (cx - S/2, y, S, S), "pulso_base", anim="latido")
    s2 = S*(1 + cierre*0.8)
    I("pulso_aro", "pulso", (cx - s2/2, y + S/2 - s2/2, s2, s2), "pulso_aro", anim="cerrar_pulso")
    I("pulso_icono", "pulso", (cx - 26, y + S/2 - 26, 52, 52), "icono_metronomo", tinte="laton")
def chevrones(p, Wp, H, lado, activo=None):
    S = 150; y = H*0.5 - S/2 + 40
    if activo == "der": I("zona_der", p, (Wp/2, 0, Wp/2, H), "zona_giro_der", anim="destello")
    if activo == "izq": I("zona_izq", p, (0, 0, Wp/2, H), "zona_giro_izq", anim="destello")
    I("chevron_izq", p, (lado + 10, y, S, S), "chevron_izq", anim="empujon")
    I("chevron_der", p, (Wp - lado - 10 - S, y, S, S), "chevron_der", anim="empujon")
def teclas(p, cx, H):
    y = H - 104
    for i, (tx, dx) in enumerate((("A", -190), ("D", 106))):
        I(f"tecla_{i+1}", p, (cx + dx, y, 84, 84), "tecla", anim="pulso_suave")
        T(f"tecla_{i+1}_texto", f"tecla_{i+1}", (cx + dx, y + 4, 84, 66), tx, 40, "tinta", "rotulo")
    T("tecla_accion", p, (cx - 100, y, 200, 74), "girar", 30, "crema")

def menu(Wp=1920, H=1080, movil=False):
    L.clear(); a = area(Wp, movil); cx = a["cx"]
    add("Frame", "pantalla", None, (0, 0, Wp, H), velo=0.25)
    PW, PH = 820, 760; X, Y = cx - PW/2, 186 if not movil else 196
    I("panel", "pantalla", (X, Y, PW, PH), "panel_duelo", anim="entrar_abajo")
    cabecera("panel", cx - 430, Y - 116, 860, 180, "Duelo de Líneas")
    I("boton_cerrar", "panel", (X + PW - 50, Y - 34, 84, 84), "boton_madera_normal", anim="pulsar")
    I("boton_cerrar_icono", "boton_cerrar", (X + PW - 26, Y - 12, 36, 36), "icono_cerrar", tinte="crema")
    T("lema_1", "panel", (X + 50, Y + 84, PW - 100, 34), "Tu línea contra la de tus amigos, al compás.", 26, "crema")
    T("lema_2", "panel", (X + 50, Y + 118, PW - 100, 34), "Toca para girar · choca y fuera · al mejor de 3", 22, "crema")
    QX, QY = X + 70, Y + 168
    I("cola", "panel", (QX, QY, 680, 230), "placa_cola")
    I("cola_icono", "cola", (QX + 30, QY + 18, 38, 38), "icono_grupo", tinte="laton")
    T("cola_titulo", "cola", (QX + 78, QY + 14, 300, 46), "En la cola", 26, "crema", alin="izq")
    T("cola_valor", "cola", (QX + 410, QY + 14, 240, 46), "2 / 4", 34, "laton", "rotulo", alin="der", anim="golpe_valor")
    gente = [("Tú", "tu"), ("Lucía", "ocupada"), ("Autómata", "bot"), ("", "vacia")]
    d, paso = 100, 150; x0 = QX + 340 - (3*paso + d)/2
    for i, (nmb, est) in enumerate(gente):
        sx, sy = x0 + i*paso, QY + 70
        I(f"cola_{i+1}", "cola", (sx, sy, d, d), f"cola_ranura_{est}", anim="aparecer" if est != "vacia" else None)
        I(f"cola_{i+1}_emblema", f"cola_{i+1}", (sx + d - 30, sy + d - 32, 34, 34), f"emblema_{JUG[i][1]}", tinte_hex=SLOTC[i])
        if nmb: T(f"cola_{i+1}_nombre", f"cola_{i+1}", (sx - 20, sy + d + 2, d + 40, 26), nmb, 19, "laton" if est == "tu" else "crema")
    I("bots", "panel", (X + 70, Y + 424, 120, 72), "palanca_bots_on", anim="pulsar")
    T("bots_texto", "panel", (X + 200, Y + 424, 290, 72), "Rellenar con autómatas", 22, "crema", alin="izq")
    I("espera_icono", "panel", (X + 500, Y + 440, 40, 40), "icono_reloj", tinte="laton")
    T("espera_valor", "panel", (X + 548, Y + 424, 200, 72), "0:06", 44, "laton", "rotulo", alin="izq", anim="latido")
    I("record", "panel", (X + 70, Y + 520, PW - 140, 96), "placa_puntos")
    I("record_icono", "record", (X + 100, Y + 546, 44, 44), "icono_trofeo", tinte="laton")
    T("record_etiqueta", "record", (X + 160, Y + 526, 260, 84), "Rey de la Pista", 24, "crema", alin="izq")
    T("record_valor", "record", (X + 380, Y + 526, PW - 490, 84), "Mateo · 14 victorias", 32, "laton", "rotulo", alin="der")
    boton("boton_reglas", "panel", X + 60, Y + 642, 330, 84, "madera", "normal", "reglas", "Cómo se juega")
    boton("boton_unirse", "panel", X + PW - 390, Y + 642, 330, 84, "cera", "normal", "linea", "¡A la pista!", anim="pulso_suave")

def reglas(Wp=1920, H=1080, movil=False):
    L.clear(); a = area(Wp, movil); cx = a["cx"]
    add("Frame", "pantalla", None, (0, 0, Wp, H), velo=0.4)
    TW, TH = 900, 620; X, Y = cx - TW/2, 230
    I("tarjeta", "pantalla", (X, Y, TW, TH), "tarjeta_reglas", anim="entrar_abajo")
    cabecera("tarjeta", cx - 430, Y - 120, 860, 180, "Cómo se juega")
    filas = (("giro_der", "Toca y tu línea gira", "El giro entra en el SIGUIENTE tiempo: ni antes ni después."),
             ("dorado", "Justo en el tiempo = tramo dorado", "Brilla y suma +3. Las notas doradas de la pista, +2."),
             ("choque", "Muro o rastro = ¡fuera!", "También tu propio rastro. Dos cabezas juntas: las dos fuera."),
             ("trofeo", "La última línea gana la ronda", "Al mejor de 3. Cada 32 tiempos, un poco más rápido."))
    for i, (ic, t1, t2) in enumerate(filas):
        y = Y + 70 + i*112
        I(f"regla_{i+1}_icono", "tarjeta", (X + 70, y + 14, 70, 70), f"icono_{ic}", tinte="tinta_suave")
        T(f"regla_{i+1}_titulo", "tarjeta", (X + 170, y + 4, 660, 46), t1, 32, "tinta", alin="izq")
        T(f"regla_{i+1}_texto", "tarjeta", (X + 170, y + 50, 660, 40), t2, 22, "tinta_suave", alin="izq")
        if i < 3: I(f"regla_{i+1}_sep", "tarjeta", (X + 160, y + 98, 680, 22), "fila_separador")
    if movil:
        T("controles", "tarjeta", (X + 60, Y + 520, TW - 120, 40), "Toca la mitad izquierda o derecha de la pantalla.", 24, "tinta")
    else:
        for i, (tx, dx) in enumerate((("A", 200), ("D", 300))):
            I(f"controles_tecla_{i+1}", "tarjeta", (X + dx, Y + 510, 72, 72), "tecla")
            T(f"controles_tecla_{i+1}_texto", f"controles_tecla_{i+1}", (X + dx, Y + 512, 72, 56), tx, 34, "tinta", "rotulo")
        T("controles_texto", "tarjeta", (X + 390, Y + 510, 420, 72), "o las flechas del teclado", 26, "tinta", alin="izq")
    boton("boton_entendido", "tarjeta", cx - 170, Y + TH - 30, 340, 84, "oro", "normal", "linea", "¡Entendido!")

def cuenta(Wp=1920, H=1080, movil=False, n="3"):
    L.clear(); a = area(Wp, movil); cx, top, lado = a["cx"], a["top"], a["lado"]
    add("Frame", "pantalla", None, (0, 0, Wp, H))
    tarjetas("pantalla", Wp, top, lado)
    S = 360; y = 300
    I("cuenta_destello", "pantalla", (cx - S*0.85, y + S/2 - S*0.85, S*1.7, S*1.7), "cuenta_destello", anim="girar_destello")
    I("cuenta_aro", "pantalla", (cx - S/2, y, S, S), "cuenta_semaforo", anim="cuenta_golpe")
    T("cuenta_numero", "cuenta_aro", (cx - S/2, y + S*0.16, S, S*0.62), n, S*0.5, "tinta", "rotulo", anim="cuenta_golpe")
    I("aviso", "pantalla", (cx - 340, y - 170, 680, 160), "aviso_dorado", anim="caer_cartel")
    T("aviso_texto", "aviso", (cx - 260, y - 140, 520, 96), "Ronda 2", 56, "tinta", "rotulo")
    I("consejo", "pantalla", (cx - 280, H - 250, 560, 80), "consejo_movil", anim="aparecer")
    I("consejo_icono", "consejo", (cx - 250, H - 232, 44, 44), "icono_giro_der", tinte="tinta_suave")
    T("consejo_texto", "consejo", (cx - 196, H - 250, 456, 80), "Toca izquierda o derecha para girar" if movil else "A / D o flechas para girar", 24, "tinta", alin="izq")

def hud(Wp=1920, H=1080, movil=False, modo="normal"):
    L.clear(); a = area(Wp, movil); cx, top, lado = a["cx"], a["top"], a["lado"]
    add("Frame", "pantalla", None, (0, 0, Wp, H))
    if modo == "choque": I("choque_borde", "pantalla", (0, 0, Wp, H), "choque_borde", anim="destello")
    vivos = (True, True, True, modo != "choque")
    tarjetas("pantalla", Wp, top, lado, vivos)
    ronda_pulso("pantalla", cx, top, cierre=0.35 if modo == "normal" else 0.0)
    chevrones("pantalla", Wp, H, lado, "der" if modo == "dorado" else None)
    if modo == "dorado":
        I("aviso", "pantalla", (cx - 340, top + 270, 680, 160), "aviso_dorado", anim="caer_cartel")
        T("aviso_texto", "aviso", (cx - 250, top + 302, 500, 64), "¡Giro dorado!", 52, "tinta", "rotulo")
        T("aviso_sub", "aviso", (cx - 250, top + 362, 500, 34), "+3 · clavado al compás", 24, "tinta")
    if modo == "choque":
        I("aviso", "pantalla", (cx - 340, top + 270, 680, 160), "aviso_choque", anim="aviso_sacudida")
        T("aviso_texto", "aviso", (cx - 250, top + 302, 500, 64), "¡Choque!", 56, "crema", "rotulo")
        T("aviso_sub", "aviso", (cx - 250, top + 362, 500, 34), "Mateo se estrella con el rastro azul", 22, "crema")
    if not movil: teclas("pantalla", cx, H)

def eliminado(Wp=1920, H=1080, movil=False):
    L.clear(); a = area(Wp, movil); cx, top, lado = a["cx"], a["top"], a["lado"]
    add("Frame", "pantalla", None, (0, 0, Wp, H), velo=0.12)
    tarjetas("pantalla", Wp, top, lado, (False, True, False, True))
    ronda_pulso("pantalla", cx, top, cierre=0.0)
    BW, BH = 780, 190; y = top + 270
    I("eliminado", "pantalla", (cx - BW/2, y, BW, BH), "banner_eliminado", anim="caer_cartel")
    I("eliminado_icono", "eliminado", (cx - 300, y + 58, 72, 72), "icono_choque", tinte="crema")
    T("eliminado_titulo", "eliminado", (cx - 210, y + 42, 470, 64), "¡Fin del trayecto!", 50, "crema", "rotulo")
    T("eliminado_sub", "eliminado", (cx - 210, y + 102, 470, 34), "Ronda 2 · 3er puesto · 4 giros dorados", 24, "laton")
    I("espectador", "pantalla", (cx - 280, H - 250, 560, 80), "consejo_movil", anim="aparecer")
    I("espectador_icono", "espectador", (cx - 250, H - 232, 44, 44), "icono_grupo", tinte="tinta_suave")
    T("espectador_texto", "espectador", (cx - 196, H - 250, 456, 80), "Mirando desde la grada · quedan 2", 24, "tinta", alin="izq")

def resultados(Wp=1920, H=1080, movil=False, rango="A"):
    L.clear(); a = area(Wp, movil); cx = a["cx"]
    add("Frame", "pantalla", None, (0, 0, Wp, H), velo=0.45)
    RW, RH = 900, 820; X, Y = cx - RW/2, 200
    I("resultado", "pantalla", (X, Y, RW, RH), "resultado_tarjeta", anim="entrar_abajo")
    I("resultado_cinta", "resultado", (cx - 430, Y - 80, 860, 150), "resultado_cinta", anim="caer_cartel")
    T("resultado_titulo", "resultado_cinta", (cx - 280, Y - 68, 560, 80), "¡Gana Mateo!", 50, "crema", "rotulo")
    PX, PY = cx - 360, Y + 60
    I("podio", "resultado", (PX, PY, 720, 300), "podio", anim="aparecer")
    cajon = {2: (60, 150), 1: (260, 210), 3: (460, 110)}; gente = {1: ("Mateo", "2 rondas", 3), 2: ("Tú", "1 ronda", 0), 3: ("Lucía", "0 rondas", 1)}
    for pos, (dx, h) in cajon.items():
        bx = PX + dx; by = PY + 300 - h - 8
        T(f"podio_{pos}_num", "podio", (bx + 64, by + 30, 72, 64), str(pos), 44, "crema" if pos != 1 else "tinta", "rotulo")
        I(f"podio_{pos}_emblema", "podio", (bx + 4, by - 66, 36, 36), f"emblema_{JUG[gente[pos][2]][1]}", tinte_hex=SLOTC[gente[pos][2]])
        T(f"podio_{pos}_nombre", "podio", (bx + 30, by - 72, 170, 38), gente[pos][0], 30, "tinta")
        T(f"podio_{pos}_rondas", "podio", (bx, by - 38, 200, 30), gente[pos][1], 20, "tinta_suave")
    sello = {"S": "sello_oro", "A": "sello_rojo", "B": "sello_cobre", "C": "sello_gris"}[rango]
    SY = Y + 390
    I("sello", "resultado", (X + 60, SY, 220, 220), sello, anim="sello_golpe")
    T("sello_letra", "sello", (X + 60, SY + 34, 220, 140), rango, 116, "crema" if rango != "S" else "tinta", "rotulo")
    T("sello_nombre", "sello", (X + 40, SY + 222, 260, 30), "Vía libre", 22, "tinta")
    filas = (("trofeo", "Rondas ganadas", "1"), ("dorado", "Giros dorados", "9"), ("nota", "Notas de pista", "4"), ("estrella", "Puntos", "31"))
    for i, (ic, t1, v) in enumerate(filas):
        y = SY + i*58
        I(f"fila_{i+1}_icono", "resultado", (X + 320, y + 8, 40, 40), f"icono_{ic}", tinte="tinta_suave")
        T(f"fila_{i+1}_nombre", "resultado", (X + 374, y, 300, 56), t1, 26, "tinta", alin="izq")
        T(f"fila_{i+1}_valor", "resultado", (X + 640, y, 200, 56), v, 32, "tinta", "rotulo", alin="der", anim="contar_puntos")
        I(f"fila_{i+1}_sep", "resultado", (X + 320, y + 50, 520, 22), "fila_separador")
    T("premio", "resultado", (X + 320, SY + 246, 520, 60), "+15 notas  (hoy: 95 / 200)", 24, "tinta", alin="izq")
    boton("boton_otra", "resultado", X + 80, Y + RH - 120, 350, 84, "cera", "normal", "linea", "Revancha")
    boton("boton_salir_res", "resultado", X + RW - 430, Y + RH - 120, 350, 84, "madera", "normal", "salir", "Salir")

# ---- tinte por color de hueco (hex) además de los tintes con nombre
_img0 = M.img_para
def img_para(e):
    im, x, y = _img0(e)
    if e.kw.get("tinte_hex"):
        h = e.kw["tinte_hex"].lstrip("#"); c = tuple(int(h[i:i+2], 16) for i in (0, 2, 4))
        out = Image.new("RGBA", im.size, c + (0,)); out.putalpha(im.getchannel("A")); im = out
    return im, x, y
M.img_para = img_para
_exp0 = M.exportar
def exportar(nombre):
    s = _exp0(nombre)
    for e in L:
        if e.kw.get("tinte_hex"): s = s.replace(f'id = "{e.id}",', f'id = "{e.id}", tinte_hex = "{e.kw["tinte_hex"]}",', 1)
    return s
def fondo(Wp, H, cual):
    R_ = f"{B}/personajes/render"
    rutas = {"menu": f"{B}/zona/render/zona_heroe.png", "juego": f"{R_}/juego_escritorio.png", "juego_movil": f"{R_}/juego_movil.png",
             "espectador": f"{R_}/juego_espectador.png", "outro": f"{R_}/juego_podio.png", "outro_movil": f"{R_}/juego_podio_movil.png"}
    p = rutas[cual]
    if not os.path.exists(p): print("  (falta fondo", p, ")"); p = f"{B}/zona/render/zona_heroe.png"
    im = Image.open(p).convert("RGBA"); sw, sh = im.size; ar = Wp/H
    if sw/sh > ar: nw = int(sh*ar); im = im.crop(((sw-nw)//2, 0, (sw-nw)//2+nw, sh))
    else: nh = int(sw/ar); im = im.crop((0, (sh-nh)//2, sw, (sh-nh)//2+nh))
    im = im.resize((Wp, H), Image.LANCZOS)
    if cual in ("menu", "outro", "outro_movil"): im = im.filter(ImageFilter.GaussianBlur(3))
    return im
M.fondo = fondo
def comprobar_esquinas(Wp, H, nombre):
    zw, zh = 680, 400
    for e in L:
        if e.t == "Frame" or e.id in ("choque_borde", "zona_der", "zona_izq"): continue
        x, y, w, h = e.r
        if y + h > H - zh and (x < zw or x + w > Wp - zw): raise SystemExit(f"{nombre}: {e.id} invade una esquina inferior {e.r}")

ANIM = M.ANIM.replace("}\n'''", "") if False else M.ANIM.rstrip().rstrip("}") + '''	cerrar_pulso     = { prop = "Size", desde_escala = 1.8, escala = 1.0, dur = "beat", estilo = "Linear", al_pulso = true },  -- anillo que se cierra hacia el tiempo
	empujon          = { prop = "Position", desde = {0, 0}, secuencia_x = {-14, 0}, dur = 0.12, estilo = "Quad", dir = "Out" },      -- chevrón al tocar (signo según lado)
}
'''
def main():
    os.makedirs(f"{U}/mockups", exist_ok=True); bloques = []
    planes = [("01_menu", menu, {}, "menu"), ("02_reglas", reglas, {}, "menu"), ("03_cuenta", cuenta, {}, "juego"),
              ("04_hud", hud, {}, "juego"), ("05_hud_dorado", hud, dict(modo="dorado"), "juego"), ("06_hud_choque", hud, dict(modo="choque"), "juego"),
              ("07_eliminado", eliminado, {}, "espectador"), ("08_resultados", resultados, {}, "outro"),
              ("09_movil_menu", menu, dict(movil=True), "menu"), ("10_movil_reglas", reglas, dict(movil=True), "menu"), ("11_movil_cuenta", cuenta, dict(movil=True), "juego_movil"),
              ("12_movil_hud", hud, dict(movil=True), "juego_movil"), ("13_movil_hud_dorado", hud, dict(movil=True, modo="dorado"), "juego_movil"),
              ("14_movil_hud_choque", hud, dict(movil=True, modo="choque"), "juego_movil"),
              ("15_movil_eliminado", eliminado, dict(movil=True), "espectador"), ("16_movil_resultados", resultados, dict(movil=True), "outro_movil")]
    for nom, fn, kw, bg in planes:
        Wp = 2376 if kw.get("movil") else 1920
        fn(Wp=Wp, **kw)
        if kw.get("movil"): comprobar_esquinas(Wp, 1080, nom)
        im = M.dibujar(Wp, 1080, bg); im.save(f"{U}/mockups/{nom}.png", optimize=True)
        bloques.append(exportar(nom[3:])); print(nom, len(L))
    cab = '''--[[
	DueloUIConfig (ModuleScript) · Duelo de Líneas · Mixing Line
	Generado por _gen/ui_mockups.py con LOS MISMOS números que dibujan ui/mockups/.
	Cada elemento: { t, p, r = {x, y, w, h}, id, anim } (+ opcionales: png, texto, fuente, tam, color, alin, tinte, tinte_hex, velo).
	- r en píxeles 1x de la pantalla de referencia (Ref: 1920x1080 escritorio, 2376x1080 móvil), RELATIVO a la caja exportada del padre p.
	- Las 9-slice vienen con su sombra incluida (r = caja visible + pad/2 por lado). SliceScale = 0.5 (piezas @2x), salvo choque_borde (1).
	- tinte = color con nombre (Config.Colores); tinte_hex = color del hueco del jugador (en juego: DueloLogica.COLORES[slot]).
	- Emblemas por hueco (accesibilidad, nunca sólo color): Config.Emblemas[slot].
	- MÓVIL: durante la ronda se toca la mitad izquierda / derecha (chevrones a media altura); los controles nativos se ocultan
	  y se restauran al salir. Config.ZonaLibreMovil = esquinas inferiores que ninguna pantalla ocupa.
	- Colores: tinta #3A281B, tinta_suave #624A34, crema #EFE3C8, gris #786E60, laton #DEB260.
]]
local Config = {}
Config.Ref = { escritorio = {1920, 1080}, movil = {2376, 1080} }
Config.SliceScale = 0.5
Config.SliceScaleExcepciones = { choque_borde = 1 }
Config.ZonaLibreMovil = { ancho = 680, alto = 400 }
Config.Colores = { tinta = Color3.fromRGB(58, 40, 27), tinta_suave = Color3.fromRGB(98, 74, 52), crema = Color3.fromRGB(239, 227, 200), gris = Color3.fromRGB(120, 110, 96), laton = Color3.fromRGB(222, 178, 96) }
Config.Fuentes = { rotulo = "MixingRotulo (fuente de carga-y-ruleta/tipografia)", nunito = "Enum.Font.Nunito / FontFace Nunito ExtraBold" }
Config.Emblemas = { "emblema_rombo", "emblema_circulo", "emblema_triangulo", "emblema_cuadrado" }
Config.ColaRanura = { vacia = "cola_ranura_vacia", ocupada = "cola_ranura_ocupada", tu = "cola_ranura_tu", bot = "cola_ranura_bot" }
Config.Palanca = { on = "palanca_bots_on", off = "palanca_bots_off" }
Config.Pips = { vacio = "pip_vacio", ganado = "pip_ganado" }
Config.Rangos = { S = "sello_oro", A = "sello_rojo", B = "sello_cobre", C = "sello_gris" }
Config.NombreRango = { S = "Rey de la Pista", A = "Vía libre", B = "Buen trazado", C = "A la próxima" }
Config.Avisos = { dorado = "aviso_dorado", tempo = "aviso_dorado", ronda = "aviso_dorado", choque = "aviso_choque" }
'''
    open(f"{U}/DueloUIConfig.lua", "w").write(cab + ANIM + "Config.Pantallas = {\n" + "\n".join(bloques) + "\n}\nreturn Config\n")

if __name__ == "__main__":
    main()
