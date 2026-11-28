# La Campanería · maquetas UI + CampanasUIConfig.lua desde LA MISMA lista de elementos (motor de maquetas de la Comba).
# r = caja en px 1x de la pantalla de referencia (1920x1080 escritorio / 2376x1080 móvil).
# Una sola acción: TAÑER (botón grande abajo al centro, Espacio / clic / A). MÓVIL: ninguna pieza entra en las esquinas
# inferiores (680x400): joystick y salto nativos conviven con todo (y además se ocultan durante la canción).
import sys, os, importlib.util
_sp = importlib.util.spec_from_file_location("mock_comba", "/workspace/mixing-line-v5/minijuegos-ritmo/2-comba/_gen/ui_mockups.py")
M = importlib.util.module_from_spec(_sp); _sp.loader.exec_module(M)
from PIL import Image, ImageFilter
import json
B = "/workspace/mixing-line-v5/minijuegos-ritmo/5-campanas"; U = f"{B}/ui"
M.B, M.U = B, U; M.IDX = json.load(open(f"{U}/png_index.json")); M._c.clear()
L, add, I, T, boton, area, Rn = M.L, M.add, M.I, M.T, M.boton, M.area, M.Rn
CAMP = [("Do", "#B5533F", "círculo"), ("Re", "#D9893A", "triángulo"), ("Mi", "#D8B040", "cuadrado"), ("Sol", "#7FA06A", "rombo"),
        ("La", "#5F8FB0", "hexágono"), ("Do agudo", "#8C6BA8", "estrella")]
# quién toca cada campana en las maquetas: yo = campana 4 (Sol)
QUIEN = ["Lucía", "autómata", "Mateo", "yo", "autómata", "Sofi"]

def cabecera(p, x, y, w, h, tit):
    I("cabecera", p, (x, y, w, h), "cabecera_campaneria", anim="caer_cartel")
    T("cabecera_titulo", "cabecera", (x+110, y+30, w-220, h*0.40), tit, h*0.27, "crema", "rotulo")

def cancion(p, cx, top, t="0:41", frac=0.45):
    I("cancion", p, (cx - 270, top, 540, 110), "placa_cancion", anim="entrar_arriba")
    T("cancion_nombre", "cancion", (cx - 240, top + 12, 480, 56), "Repique de Boda", 40, "crema", "rotulo")
    T("cancion_sub", "cancion", (cx - 240, top + 64, 480, 32), f"quedan {t} · 100 bpm", 22, "laton")
    I("progreso", p, (cx - 300, top + 114, 600, 34), "progreso_soga")
    I("progreso_badajo", "progreso", (cx - 290 + 580*frac - 20, top + 111, 40, 40), "progreso_badajo", anim="mover_cursor")

def pulso(p, x, y, cierre=0.4):
    S = 96
    I("pulso", p, (x, y, S, S), "pulso_campanita", anim="latido")
    s2 = S*(1 + cierre*0.8)
    I("pulso_aro", "pulso", (x + S/2 - s2/2, y + S/2 - s2/2, s2, s2), "pulso_aro", anim="cerrar_pulso")

def campanario(p, cx, y, w=780, toca=(), estados=None, retratos=True):
    h = w*210/1200; x0 = cx - w/2; k = w/1200
    I("campanario", p, (x0, y, w, h), "campanario_base", anim="entrar_arriba")
    for i in range(6):
        bx = x0 + (20 + 100 + i*(1200 - 40 - 200)/5)*k
        S = 150*k; by = y + (105 + 10)*k - S/2 - 4*k
        est = "toca" if (i + 1) in toca else ("mia" if QUIEN[i] == "yo" else "reposo")
        I(f"campana_{i+1}", "campanario", (bx - S/2, by, S, S), f"campana_{i+1}_{est}", anim="balanceo")
        T(f"campana_{i+1}_nota", f"campana_{i+1}", (bx - 70, y + h - 6, 140, 30), CAMP[i][0], 20, "crema", "rotulo")
        if retratos:
            q = QUIEN[i]; r = 54; ry = y + h + 22
            tipo = "yo" if q == "yo" else ("automata" if q == "autómata" else ("libre" if q == "libre" else "humano"))
            I(f"retrato_{i+1}", "campanario", (bx - r/2, ry, r, r), f"retrato_{tipo}", anim="aparecer")
            if tipo in ("humano", "yo"):
                I(f"retrato_{i+1}_avatar", f"retrato_{i+1}", (bx - r*0.3, ry + r*0.2, r*0.6, r*0.6), "icono_solo", tinte="tinta_suave", avatar=True)

def armonia(p, x, y, w=540, frac=0.5, frases=10, perfectas=(1, 2, 4, 5, 6), rotas=(3,), actual=7):
    h = w*130/900; k = w/900
    I("armonia", p, (x, y, w, h), "armonia_marco", anim="entrar_izquierda")
    rx, ry, rw, rh = x + 132*k, y + h/2 - 22*k, (900 - 44 - 136)*k*frac, 44*k
    I("armonia_relleno", "armonia", (rx, ry, max(rw, 4), rh), "armonia_relleno")
    I("armonia_icono", "armonia", (x + 44*k, y + h/2 - 28*k, 56*k, 56*k), "icono_campana_mayor", tinte="crema")
    T("armonia_titulo", "armonia", (x + 132*k, y + h - 4, (900 - 176)*k, 30), f"Armonía {int(frac*100)} %", 22, "crema")
    s = 34; sx = x + 132*k
    for f in range(frases):
        est = "perfecta" if f + 1 in perfectas else ("rota" if f + 1 in rotas else "pendiente")
        I(f"frase_{f+1}", "armonia", (sx + f*(s + 6), y + h + 30, s, s), f"frase_{est}", anim="pulsar" if f + 1 == actual else "aparecer")

def precision(p, x, y, val="88 %"):
    I("precision", p, (x, y, 300, 96), "placa_valor", anim="entrar_derecha")
    I("precision_icono", "precision", (x + 22, y + 26, 44, 44), "icono_estrella", tinte="laton")
    T("precision_titulo", "precision", (x + 76, y + 8, 200, 34), "Mi precisión", 20, "crema", alin="izq")
    T("precision_valor", "precision", (x + 76, y + 38, 200, 50), val, 34, "laton", "rotulo", alin="izq", anim="contar_puntos")

def tane(p, cx, H, est="reposo", cierre=0.4, sostener=None, movil=False):
    S = 250; x0, y0 = cx - S/2, H - S - 36
    I("tane", p, (x0, y0, S, S), f"boton_tane_{est}", anim="pulsar")
    T("tane_texto", "tane", (x0, y0 + S - 6, S, 40), "TAÑE", 30, "crema", "rotulo")
    if cierre is not None:
        s2 = S*(1 + cierre)
        I("proxima_anillo", "tane", (cx - s2/2, y0 + S/2 - s2/2, s2, s2), "proxima_anillo", tinte_hex=CAMP[3][1], anim="cerrar_pulso")
    if sostener is not None:
        W = 520; h = W*90/620; yb = y0 - h - 14; k = W/620
        I("sostener", p, (cx - W/2, yb, W, h), "sostener_marco", anim="aparecer")
        I("sostener_relleno", "sostener", (cx - W/2 + 30*k, yb + h/2 - 16*k, (620 - 60)*k*sostener, 32*k), "sostener_relleno")
        T("sostener_texto", "sostener", (cx - W/2, yb - 34, W, 34), "¡Mantén… Sol largo!", 24, "crema", "rotulo")
    if not movil:
        I("tecla_espacio", p, (cx + S/2 + 30, H - 150, 220, 62), "tecla_espacio", anim="pulso_suave")
        T("tecla_espacio_texto", "tecla_espacio", (cx + S/2 + 30, H - 148, 220, 46), "ESPACIO", 26, "tinta", "rotulo")
        T("tecla_otro", p, (cx + S/2 + 30, H - 84, 300, 30), "o clic · botón A", 20, "crema", alin="izq")

# ---------------------------------------------------------------- pantallas
def espera(Wp=1920, H=1080, movil=False):
    L.clear(); a = area(Wp, movil); cx = a["cx"]
    add("Frame", "pantalla", None, (0, 0, Wp, H), velo=0.25)
    PW, PH = 960, 560; X, Y = cx - PW/2, 210
    I("panel", "pantalla", (X, Y, PW, PH), "panel_espera", anim="entrar_abajo")
    cabecera("panel", cx - 430, Y - 130, 860, 200, "La Campanería")
    I("cancion_icono", "panel", (X + 60, Y + 82, 40, 40), "icono_carta", tinte="laton")
    T("cancion_hoy", "panel", (X + 110, Y + 76, PW - 320, 52), "Hoy: Repique de Boda · 100 bpm · 58 s", 26, "crema", alin="izq")
    I("espera_reloj", "panel", (X + PW - 200, Y + 82, 40, 40), "icono_reloj", tinte="laton")
    T("espera_tiempo", "panel", (X + PW - 152, Y + 76, 110, 52), "0:09", 34, "laton", "rotulo", alin="izq", anim="latido")
    T("espera_titulo", "panel", (X + 60, Y + 134, PW - 120, 34), "Cada círculo es una campana · 3 campaneros · el autómata toca el resto", 22, "crema", alin="izq")
    for i in range(6):
        sx = X + 70 + i*140; sy = Y + 186
        q = QUIEN[i]; est = "mia" if q == "yo" else ("reposo" if q != "autómata" else "reposo")
        I(f"plaza_{i+1}", "panel", (sx, sy, 120, 120), f"campana_{i+1}_{est}", anim="balanceo")
        T(f"plaza_{i+1}_nota", f"plaza_{i+1}", (sx - 10, sy + 118, 140, 30), CAMP[i][0], 22, "laton", "rotulo")
        tipo = "yo" if q == "yo" else ("automata" if q == "autómata" else "humano")
        I(f"plaza_{i+1}_retrato", f"plaza_{i+1}", (sx + 26, sy + 154, 68, 68), f"retrato_{tipo}")
        if tipo != "automata":
            I(f"plaza_{i+1}_avatar", f"plaza_{i+1}_retrato", (sx + 40, sy + 168, 40, 40), "icono_solo", tinte="tinta_suave", avatar=True)
        T(f"plaza_{i+1}_nombre", f"plaza_{i+1}", (sx - 14, sy + 226, 148, 30), "Tú" if q == "yo" else ("Autómata" if q == "autómata" else q), 20,
          "laton" if q == "yo" else "crema")
    boton("boton_reglas", "panel", X + 60, Y + PH - 118, 360, 84, "madera", "normal", "reglas", "¿Cómo se tañe?")
    boton("boton_salir", "panel", X + PW - 420, Y + PH - 118, 360, 84, "cera", "normal", "salir", "Dejar la campana")

def reglas(Wp=1920, H=1080, movil=False):
    L.clear(); a = area(Wp, movil); cx = a["cx"]
    add("Frame", "pantalla", None, (0, 0, Wp, H), velo=0.4)
    TW, TH = 900, 640; X, Y = cx - TW/2, 220
    I("tarjeta", "pantalla", (X, Y, TW, TH), "tarjeta_reglas", anim="entrar_abajo")
    cabecera("tarjeta", cx - 430, Y - 130, 860, 200, "¿Cómo se tañe?")
    filas = (("campana", "Tu círculo = tu campana", "Do, Re, Mi, Sol, La o Do agudo: cada una con su color y su forma."),
             ("nota", "Tañe cuando la luz llegue", "La luz baja por el raíl de tu campana: toca justo al llegar abajo."),
             ("soga", "Notas largas: mantén", "Si la luz es larga, mantén pulsado hasta que se apague."),
             ("campana_mayor", "Frase perfecta = ¡la mayor!", "Si todo el coro acierta una frase, repica la campana de la torre."))
    for i, (ic, t1, t2) in enumerate(filas):
        y = Y + 66 + i*112
        I(f"regla_{i+1}_icono", "tarjeta", (X + 70, y + 14, 70, 70), f"icono_{ic}", tinte="tinta_suave")
        T(f"regla_{i+1}_titulo", "tarjeta", (X + 170, y + 4, 660, 46), t1, 32, "tinta", alin="izq")
        T(f"regla_{i+1}_texto", "tarjeta", (X + 170, y + 50, 660, 40), t2, 22, "tinta_suave", alin="izq")
        if i < 3: I(f"regla_{i+1}_sep", "tarjeta", (X + 160, y + 98, 680, 22), "fila_separador")
    if movil:
        T("controles", "tarjeta", (X + 60, Y + 516, TW - 120, 40), "Toca TAÑE o la mitad de abajo de la pantalla.", 24, "tinta")
    else:
        I("controles_tecla", "tarjeta", (X + 120, Y + 506, 220, 62), "tecla_espacio")
        T("controles_tecla_texto", "controles_tecla", (X + 120, Y + 508, 220, 46), "ESPACIO", 26, "tinta", "rotulo")
        T("controles_texto", "tarjeta", (X + 370, Y + 500, 470, 72), "o clic izquierdo · botón A del mando", 26, "tinta", alin="izq")
    boton("boton_entendido", "tarjeta", cx - 170, Y + TH - 30, 340, 84, "oro", "normal", "campana", "¡Entendido!")

def cuenta(Wp=1920, H=1080, movil=False, n="3"):
    L.clear(); a = area(Wp, movil); cx, top, lado = a["cx"], a["top"], a["lado"]
    add("Frame", "pantalla", None, (0, 0, Wp, H))
    cancion("pantalla", cx, top, "0:58", 0.0)
    S = 340; y = 250
    I("cuenta_destello", "pantalla", (cx - S*0.85, y + S/2 - S*0.85, S*1.7, S*1.7), "cuenta_destello", anim="girar_destello")
    I("cuenta_campana", "pantalla", (cx - S/2, y, S, S), "cuenta_campana", anim="cuenta_golpe")
    T("cuenta_numero", "cuenta_campana", (cx - S/2, y + S*0.26, S, S*0.5), n, S*0.40, "tinta", "rotulo", anim="cuenta_golpe")
    tane("pantalla", cx, H, cierre=None, movil=movil)
    I("consejo", "pantalla", (cx - 300, H - 400, 600, 80), "consejo_movil", anim="aparecer")
    I("consejo_icono", "consejo", (cx - 270, H - 382, 44, 44), "icono_campana", tinte="tinta_suave")
    T("consejo_texto", "consejo", (cx - 216, H - 400, 500, 80), "Tu campana: Sol · toca cuando la luz llegue", 24, "tinta", alin="izq")

def hud(Wp=1920, H=1080, movil=False, modo="normal"):
    L.clear(); a = area(Wp, movil); cx, top, lado = a["cx"], a["top"], a["lado"]
    add("Frame", "pantalla", None, (0, 0, Wp, H))
    if modo == "fallo": I("fallo_borde", "pantalla", (0, 0, Wp, H), "fallo_borde", anim="destello")
    cancion("pantalla", cx, top, "0:31", 0.45)
    pulso("pantalla", cx + 290, top + 6, cierre=0.35 if modo == "normal" else 0.0)
    fr = {"normal": 0.5, "perfecto": 0.6, "fallo": 0.4, "sostener": 0.5}[modo]
    armonia("pantalla", lado + 20, top + 10, 520, fr, perfectas=(1, 2, 4, 5, 6) + ((7,) if modo == "perfecto" else ()),
            rotas=(3,) + ((7,) if modo == "fallo" else ()), actual=8 if modo in ("perfecto", "fallo") else 7)
    precision("pantalla", Wp - lado - 320, top + 10, {"normal": "88 %", "perfecto": "91 %", "fallo": "84 %", "sostener": "88 %"}[modo])
    campanario("pantalla", cx, top + 166, 720, toca={"normal": (1, 3), "perfecto": (1, 3, 4, 6), "fallo": (2,), "sostener": (4,)}[modo])
    tane("pantalla", cx, H, est={"normal": "aviso", "perfecto": "pulsado", "fallo": "reposo", "sostener": "pulsado"}[modo],
         cierre=0.35 if modo == "normal" else None, sostener=0.6 if modo == "sostener" else None, movil=movil)
    if modo == "perfecto":
        I("aviso", "pantalla", (cx - 340, top + 380, 680, 160), "aviso_perfecto", anim="caer_cartel")
        T("aviso_texto", "aviso", (cx - 250, top + 412, 500, 64), "¡Frase perfecta!", 50, "tinta", "rotulo")
        T("aviso_sub", "aviso", (cx - 250, top + 472, 500, 34), "Sol clavado · repica la campana mayor", 24, "tinta")
    if modo == "fallo":
        I("aviso", "pantalla", (cx - 340, top + 380, 680, 160), "aviso_fallo", anim="aviso_sacudida")
        T("aviso_texto", "aviso", (cx - 250, top + 412, 500, 64), "¡A destiempo!", 50, "crema", "rotulo")
        T("aviso_sub", "aviso", (cx - 250, top + 472, 500, 34), "Sol se adelantó · la frase se rompe", 22, "crema")

def resultados(Wp=1920, H=1080, movil=False, rango="Repique"):
    L.clear(); a = area(Wp, movil); cx = a["cx"]
    add("Frame", "pantalla", None, (0, 0, Wp, H), velo=0.45)
    RW, RH = 900, 800; X, Y = cx - RW/2, 210
    I("resultado", "pantalla", (X, Y, RW, RH), "resultado_tarjeta", anim="entrar_abajo")
    I("resultado_cinta", "resultado", (cx - 430, Y - 80, 860, 150), "resultado_cinta", anim="caer_cartel")
    T("resultado_titulo", "resultado_cinta", (cx - 280, Y - 68, 560, 80), "¡Repique completo!", 48, "crema", "rotulo")
    T("resultado_cancion", "resultado", (X + 60, Y + 74, RW - 120, 40), "Repique de Boda · 3 campaneros + autómata", 24, "tinta_suave")
    sello = {"Repique": "sello_oro", "Aplausos": "sello_rojo", "Silencio": "sello_gris"}[rango]
    SY = Y + 130
    I("sello", "resultado", (X + 50, SY, 260, 260), sello, anim="sello_golpe")
    T("sello_texto", "sello", (X + 60, SY + 92, 240, 80), rango, 42, "tinta" if rango == "Repique" else "crema", "rotulo")
    T("sello_nombre", "sello", (X + 40, SY + 262, 280, 30), "84 % del coro", 22, "tinta")
    filas = (("estrella", "Mi precisión · Sol", "88 %"), ("campana_mayor", "Frases perfectas", "8 / 10"), ("nota", "Notas perfectas", "17 / 24"), ("soga", "Notas largas", "4 / 5"))
    for i, (ic, t1, v) in enumerate(filas):
        y = SY + 10 + i*64
        I(f"fila_{i+1}_icono", "resultado", (X + 340, y + 8, 40, 40), f"icono_{ic}", tinte="tinta_suave")
        T(f"fila_{i+1}_nombre", "resultado", (X + 394, y, 300, 56), t1, 26, "tinta", alin="izq")
        T(f"fila_{i+1}_valor", "resultado", (X + 640, y, 200, 56), v, 32, "tinta", "rotulo", alin="der", anim="contar_puntos")
        I(f"fila_{i+1}_sep", "resultado", (X + 340, y + 52, 500, 22), "fila_separador")
    NY = SY + 330
    for i in range(6):
        q = QUIEN[i]; tipo = "yo" if q == "yo" else ("automata" if q == "autómata" else "humano")
        I(f"coro_{i+1}", "resultado", (X + 70 + i*70, NY, 60, 60), f"campana_{i+1}_{'mia' if q == 'yo' else 'toca'}", anim="balanceo")
    T("coro_texto", "resultado", (X + 500, NY + 4, 360, 50), "El coro entero cobra igual", 24, "tinta", alin="izq")
    T("premio", "resultado", (X + 70, NY + 80, 760, 40), "+30 notas para cada campanero  ·  hoy: 30 / 30", 26, "tinta", alin="izq")
    boton("boton_otra", "resultado", X + 80, Y + RH - 120, 350, 84, "cera", "normal", "campana", "Otra canción")
    boton("boton_salir_res", "resultado", X + RW - 430, Y + RH - 120, 350, 84, "madera", "normal", "salir", "Salir")

# ---- tinte por color hex + avatar del jugador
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
        if e.kw.get("avatar"): s = s.replace(f'id = "{e.id}",', f'id = "{e.id}", avatar = true,', 1)
    return s
def fondo(Wp, H, cual):
    R_ = f"{B}/personajes/render"
    rutas = {"menu": f"{B}/zona/render/zona_heroe.png", "juego": f"{R_}/juego_escritorio.png", "juego_movil": f"{R_}/juego_movil.png",
             "outro": f"{R_}/juego_final.png", "outro_movil": f"{R_}/juego_final_movil.png"}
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
        if e.t == "Frame" or e.id in ("fallo_borde",): continue
        x, y, w, h = e.r
        if y + h > H - zh and (x < zw or x + w > Wp - zw): raise SystemExit(f"{nombre}: {e.id} invade una esquina inferior {e.r}")

ANIM = M.ANIM.rstrip().rstrip("}") + '''	cerrar_pulso     = { prop = "Size", desde_escala = 2.0, escala = 1.0, dur = "lead", estilo = "Linear", al_pulso = true },  -- anillo de próxima nota / pulso
	balanceo         = { prop = "Rotation", desde = -12, hasta = 12, dur = 0.35, estilo = "Sine", rebote = true },              -- campana del HUD que suena
}
'''
def main():
    os.makedirs(f"{U}/mockups", exist_ok=True); bloques = []
    for f in os.listdir(f"{U}/mockups"): os.remove(f"{U}/mockups/{f}")
    planes = [("01_espera", espera, {}, "menu"), ("02_reglas", reglas, {}, "menu"), ("03_cuenta", cuenta, {}, "juego"),
              ("04_hud", hud, {}, "juego"), ("05_hud_perfecto", hud, dict(modo="perfecto"), "juego"), ("06_hud_fallo", hud, dict(modo="fallo"), "juego"),
              ("07_hud_sostener", hud, dict(modo="sostener"), "juego"), ("08_resultados", resultados, {}, "outro"),
              ("09_movil_espera", espera, dict(movil=True), "menu"), ("10_movil_reglas", reglas, dict(movil=True), "menu"),
              ("11_movil_cuenta", cuenta, dict(movil=True), "juego_movil"), ("12_movil_hud", hud, dict(movil=True), "juego_movil"),
              ("13_movil_hud_perfecto", hud, dict(movil=True, modo="perfecto"), "juego_movil"),
              ("14_movil_hud_fallo", hud, dict(movil=True, modo="fallo"), "juego_movil"),
              ("15_movil_hud_sostener", hud, dict(movil=True, modo="sostener"), "juego_movil"), ("16_movil_resultados", resultados, dict(movil=True), "outro_movil")]
    for nom, fn, kw, bg in planes:
        Wp = 2376 if kw.get("movil") else 1920
        fn(Wp=Wp, **kw)
        if kw.get("movil"): comprobar_esquinas(Wp, 1080, nom)
        im = M.dibujar(Wp, 1080, bg); im.save(f"{U}/mockups/{nom}.png", optimize=True)
        bloques.append(exportar(nom[3:])); print(nom, len(L))
    cab = '''--[[
	CampanasUIConfig (ModuleScript) · La Campanería · Mixing Line
	Generado por _gen/ui_mockups.py con LOS MISMOS números que dibujan ui/mockups/.
	Cada elemento: { t, p, r = {x, y, w, h}, id, anim } (+ opcionales: png, texto, fuente, tam, color, alin, tinte, tinte_hex, velo, avatar).
	- r en píxeles 1x de la pantalla de referencia (Ref: 1920x1080 escritorio, 2376x1080 móvil), RELATIVO a la caja exportada del padre p.
	- Las 9-slice vienen con su sombra incluida (r = caja visible + pad/2 por lado). SliceScale = 0.5 (piezas @2x), salvo fallo_borde (1).
	- avatar = true: en vez de icono_solo, la miniatura del jugador (Players:GetUserThumbnailAsync, HeadShot) de esa campana.
	- Campanas: color + FORMA (círculo, triángulo, cuadrado, rombo, hexágono, estrella) + NOTA escrita. Nunca sólo color.
	- tinte_hex del anillo de próxima nota = color de MI campana (Config.Campanas[i].color). dur = "lead": VFXCampanas.LEAD tiempos.
	- Pantallas de juego: hud (normal / perfecto / fallo / sostener son ESTADOS del mismo hud; el controlador cambia png y avisos).
	- MÓVIL: botón TAÑE abajo al centro (y toque en la mitad inferior). Config.ZonaLibreMovil = esquinas inferiores que ninguna
	  pantalla ocupa (joystick y salto nativos; además se ocultan durante la canción y se restauran al acabar).
	- Colores: tinta #3A281B, tinta_suave #624A34, crema #EFE3C8, gris #786E60, laton #DEB260.
]]
local Config = {}
Config.Ref = { escritorio = {1920, 1080}, movil = {2376, 1080} }
Config.SliceScale = 0.5
Config.SliceScaleExcepciones = { fallo_borde = 1 }
Config.ZonaLibreMovil = { ancho = 680, alto = 400 }
Config.Colores = { tinta = Color3.fromRGB(58, 40, 27), tinta_suave = Color3.fromRGB(98, 74, 52), crema = Color3.fromRGB(239, 227, 200), gris = Color3.fromRGB(120, 110, 96), laton = Color3.fromRGB(222, 178, 96) }
Config.Fuentes = { rotulo = "MixingRotulo (fuente de carga-y-ruleta/tipografia)", nunito = "Enum.Font.Nunito / FontFace Nunito ExtraBold" }
Config.Campanas = {
	{ nota = "Do", color = Color3.fromHex("B5533F"), forma = "circulo", png = "campana_1" },
	{ nota = "Re", color = Color3.fromHex("D9893A"), forma = "triangulo", png = "campana_2" },
	{ nota = "Mi", color = Color3.fromHex("D8B040"), forma = "cuadrado", png = "campana_3" },
	{ nota = "Sol", color = Color3.fromHex("7FA06A"), forma = "rombo", png = "campana_4" },
	{ nota = "La", color = Color3.fromHex("5F8FB0"), forma = "hexagono", png = "campana_5" },
	{ nota = "Do agudo", color = Color3.fromHex("8C6BA8"), forma = "estrella", png = "campana_6" },
}
Config.EstadoCampana = { reposo = "_reposo", toca = "_toca", mia = "_mia" }     -- png = Config.Campanas[i].png .. Config.EstadoCampana[estado]
Config.Retrato = { libre = "retrato_libre", humano = "retrato_humano", yo = "retrato_yo", automata = "retrato_automata" }
Config.Frase = { pendiente = "frase_pendiente", perfecta = "frase_perfecta", rota = "frase_rota" }
Config.Tane = { reposo = "boton_tane_reposo", pulsado = "boton_tane_pulsado", aviso = "boton_tane_aviso" }
Config.Rangos = { Repique = "sello_oro", Aplausos = "sello_rojo", Silencio = "sello_gris" }
Config.Juicios = { perfecto = "aviso_perfecto", bien = nil, justo = nil, fallo = "aviso_fallo" }      -- bien/justo: sólo destello + texto flotante
Config.TextoJuicio = { perfecto = "¡Perfecto!", bien = "¡Bien!", justo = "Justo", fallo = "¡A destiempo!", sostenida = "¡Bien sostenida!", soltada = "Soltaste pronto" }
'''
    open(f"{U}/CampanasUIConfig.lua", "w").write(cab + ANIM + "Config.Pantallas = {\n" + "\n".join(bloques) + "\n}\nreturn Config\n")

if __name__ == "__main__":
    main()
