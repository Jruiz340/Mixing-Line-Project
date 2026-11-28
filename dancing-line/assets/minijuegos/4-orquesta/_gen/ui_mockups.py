# La Orquesta del Granero · maquetas UI + OrquestaUIConfig.lua desde LA MISMA lista de elementos (motor de maquetas de la Comba).
# r = caja en px 1x de la pantalla de referencia (1920x1080 escritorio / 2376x1080 móvil).
# MÓVIL: el director DESLIZA en cualquier parte (o toca las 4 flechas de la rosa, abajo al centro); el público toca PALMAS
# (abajo al centro). Ninguna pieza entra en las esquinas inferiores (680x400): joystick y salto nativos conviven con todo.
import sys, os, importlib.util
_sp = importlib.util.spec_from_file_location("mock_comba", "/workspace/mixing-line-v5/minijuegos-ritmo/2-comba/_gen/ui_mockups.py")
M = importlib.util.module_from_spec(_sp); _sp.loader.exec_module(M)
from PIL import Image, ImageFilter
import json
B = "/workspace/mixing-line-v5/minijuegos-ritmo/4-orquesta"; U = f"{B}/ui"
M.B, M.U = B, U; M.IDX = json.load(open(f"{U}/png_index.json")); M._c.clear()
# retratos de animales SÓLO para la maqueta (en el juego: ViewportFrame con el modelo del lobby)
ESPECIES = ["rana", "gallina", "vaca", "pato", "cerdo", "oveja", "loro", "cabra", "perro", "gato", "elefante", "pinguino"]
for e in ESPECIES:
    M.IDX[f"retrato_{e}"] = dict(archivo=f"../_tmp/retratos/{e}.png", w=256, h=256, ScaleType="Fit", pad=0)
L, add, I, T, boton, area, Rn = M.L, M.add, M.I, M.T, M.boton, M.area, M.Rn
SEC = [("izq", "Izq", "Izquierda", "#7FA06A"), ("arr", "Arr", "Arriba", "#E0A63C"), ("der", "Der", "Derecha", "#6F8FB0"), ("aba", "Aba", "Abajo", "#C4675A")]
NOMBRE = {"rana": "Ranas", "gallina": "Gallinas", "vaca": "Vacas", "pato": "Patos", "cerdo": "Cerdos", "oveja": "Ovejas"}

def cabecera(p, x, y, w, h, tit):
    I("cabecera", p, (x, y, w, h), "cabecera_orquesta", anim="caer_cartel")
    T("cabecera_titulo", "cabecera", (x+110, y+22, w-220, h*0.46), tit, h*0.30, "crema", "rotulo")

def pieza(p, cx, top, t="0:41", frac=0.45):
    I("pieza", p, (cx - 260, top, 520, 110), "placa_pieza", anim="entrar_arriba")
    T("pieza_nombre", "pieza", (cx - 230, top + 12, 460, 56), "Polca del Pajar", 40, "crema", "rotulo")
    T("pieza_sub", "pieza", (cx - 230, top + 64, 460, 32), f"quedan {t} · 104 bpm", 22, "laton")
    I("progreso", p, (cx - 300, top + 116, 600, 40), "progreso_pentagrama")
    I("progreso_nota", "progreso", (cx - 290 + 580*frac - 20, top + 116, 40, 40), "progreso_nota", anim="mover_cursor")

def pulso(p, cx, y, cierre=0.4):
    S = 104
    I("pulso", p, (cx - S/2, y, S, S), "batuta_pulso", anim="latido")
    s2 = S*(1 + cierre*0.8)
    I("pulso_aro", "pulso", (cx - s2/2, y + S/2 - s2/2, s2, s2), "pulso_aro", anim="cerrar_pulso")

def armonia(p, x, y, cadena=12, nivel=2):
    I("armonia", p, (x, y, 150, 150), "armonia_medallon", anim="golpe_valor")
    T("armonia_valor", "armonia", (x, y + 30, 150, 80), str(cadena), 56, "crema", "rotulo", anim="golpe_valor")
    T("armonia_titulo", "armonia", (x - 20, y + 150, 190, 32), "Armonía", 22, "crema")
    for k in range(4):
        I(f"armonia_nota_{k+1}", "armonia", (x + 3 + k*37, y + 184, 34, 34), "armonia_nota_on" if k < nivel else "armonia_nota_off", anim="aparecer")
    T("armonia_mult", "armonia", (x - 20, y + 220, 190, 30), ("x1", "x1,25", "x1,5", "x1,75", "x2")[nivel], 22, "laton")

def ovacion(p, x, y, w, frac=0.55, llena=False):
    h = w*140/900
    if llena: I("ovacion_brillo", p, (x, y, w, h), "ovacion_brillo", anim="latido")
    I("ovacion", p, (x, y, w, h), "ovacion_marco", anim="entrar_derecha")
    k = w/900; rx, ry, rw, rh = x + 132*k, y + h/2 - 24*k, (900 - 44 - 140)*k*frac, 48*k
    I("ovacion_relleno", "ovacion", (rx, ry, max(rw, 4), rh), "ovacion_relleno")
    I("ovacion_icono", "ovacion", (x + 46*k, y + h/2 - 30*k, 60*k, 60*k), "icono_palmas", tinte="crema")
    T("ovacion_titulo", "ovacion", (x + 132*k, y + h - 6, (900 - 176)*k, 30), "¡OVACIÓN! +10 %" if llena else f"Ovación {int(frac*100)} %", 22, "laton" if llena else "crema")

def rosa(p, cx, H, activo="arr", cierre=0.4, juicio=None):
    S = 300; x0, y0 = cx - S/2, H - S - 30; c = (cx, y0 + S/2); k = S/420
    I("rosa", p, (x0, y0, S, S), "rosa_base", anim="entrar_abajo")
    pos = {"izq": (-100, 0), "arr": (0, -100), "der": (100, 0), "aba": (0, 100)}
    for n, _, _, col in SEC:
        fx, fy = c[0] + pos[n][0]*k, c[1] + pos[n][1]*k; d = 120*k
        est = "aviso" if n == activo else "reposo"
        I(f"flecha_{n}", "rosa", (fx - d/2, fy - d/2, d, d), f"flecha_{n}_{est}", anim="pulsar")
        if n == activo:
            s2 = d*(1 + cierre*0.9)
            I(f"flecha_{n}_aviso", f"flecha_{n}", (fx - s2/2, fy - s2/2, s2, s2), "aviso_anillo", tinte_hex=col, anim="cerrar_pulso")
        if juicio and n == juicio:
            I(f"flecha_{n}_destello", f"flecha_{n}", (fx - d*0.62, fy - d*0.62, d*1.24, d*1.24), "aviso_anillo", tinte="laton", anim="destello")

def teclas(p, cx, H):
    x0, y0, s = cx + 220, H - 250, 76
    for i, (tx, dx, dy) in enumerate((("W", 1, 0), ("A", 0, 1), ("S", 1, 1), ("D", 2, 1))):
        x, y = x0 + dx*(s + 8), y0 + dy*(s + 8)
        I(f"tecla_{i+1}", p, (x, y, s, s), "tecla", anim="pulso_suave")
        T(f"tecla_{i+1}_texto", f"tecla_{i+1}", (x, y + 4, s, s - 18), tx, 36, "tinta", "rotulo")
    T("teclas_texto", p, (x0 - 10, y0 + 2*(s + 8) - 4, 3*(s + 8) + 20, 34), "o las flechas", 22, "crema")

def puntos(p, x, y, val="1 240", titulo="Puntos"):
    I("puntos", p, (x, y, 300, 96), "placa_valor", anim="entrar_derecha")
    I("puntos_icono", "puntos", (x + 22, y + 26, 44, 44), "icono_estrella", tinte="laton")
    T("puntos_titulo", "puntos", (x + 76, y + 8, 200, 34), titulo, 20, "crema", alin="izq")
    T("puntos_valor", "puntos", (x + 76, y + 38, 200, 50), val, 34, "laton", "rotulo", alin="izq", anim="contar_puntos")

# ---------------------------------------------------------------- pantallas
def menu(Wp=1920, H=1080, movil=False):
    L.clear(); a = area(Wp, movil); cx = a["cx"]
    add("Frame", "pantalla", None, (0, 0, Wp, H), velo=0.25)
    PW, PH = 960, 800; X, Y = cx - PW/2, 170 if not movil else 180
    I("panel", "pantalla", (X, Y, PW, PH), "panel_atril", anim="entrar_abajo")
    cabecera("panel", cx - 430, Y - 116, 860, 180, "Orquesta del Granero")
    I("boton_cerrar", "panel", (X + PW - 50, Y - 34, 84, 84), "boton_madera_normal", anim="pulsar")
    I("boton_cerrar_icono", "boton_cerrar", (X + PW - 26, Y - 12, 36, 36), "icono_cerrar", tinte="crema")
    I("pieza_icono", "panel", (X + 60, Y + 82, 40, 40), "icono_partitura", tinte="laton")
    T("pieza_hoy", "panel", (X + 110, Y + 76, PW - 300, 52), "Pieza de hoy: Polca del Pajar · 104 bpm · 75 s", 26, "crema", alin="izq")
    I("menu_reloj", "panel", (X + PW - 180, Y + 82, 40, 40), "icono_reloj", tinte="laton")
    T("menu_tiempo", "panel", (X + PW - 132, Y + 76, 100, 52), "0:24", 34, "laton", "rotulo", alin="izq", anim="latido")
    T("secciones_titulo", "panel", (X + 60, Y + 132, PW - 120, 34), "Tus 4 secciones (cada una entra por su flecha):", 22, "crema", alin="izq")
    elec = {"izq": "rana", "arr": "gallina", "der": "cerdo", "aba": "pato"}
    for i, (n, _, nom, col) in enumerate(SEC):
        sx, sy = X + 60 + (i % 2)*430, Y + 176 + (i // 2)*166
        sid = f"seccion_{n}"
        I(sid, "panel", (sx, sy, 410, 150), "placa_seccion", anim="aparecer")
        I(f"{sid}_flecha", sid, (sx + 18, sy + 37, 76, 76), f"flecha_{n}_aviso")
        I(f"{sid}_ranura", sid, (sx + 104, sy + 15, 120, 120), "ranura_musico_elegido")
        I(f"{sid}_retrato", f"{sid}_ranura", (sx + 124, sy + 35, 80, 80), f"retrato_{elec[n]}", retrato=elec[n])
        T(f"{sid}_animal", sid, (sx + 236, sy + 26, 160, 46), NOMBRE[elec[n]], 30, "crema", "rotulo", alin="izq")
        T(f"{sid}_nombre", sid, (sx + 236, sy + 78, 160, 40), nom, 22, "laton", alin="izq")
    MY = Y + 520
    T("musicos_titulo", "panel", (X + 60, MY, PW - 120, 34), "Músicos (toca una sección y luego un animal) · Bravos: 2", 22, "crema", alin="izq")
    lista = [("rana", "libre"), ("gallina", "libre"), ("vaca", "libre"), ("pato", "libre"), ("cerdo", "elegido"), ("oveja", "libre"), ("loro", "bloqueado")]
    for i, (e, est) in enumerate(lista):
        rx, ry = X + 62 + i*122, MY + 40
        I(f"musico_{i+1}", "panel", (rx, ry, 112, 112), f"ranura_musico_{est}", anim="pulsar")
        if est != "bloqueado": I(f"musico_{i+1}_retrato", f"musico_{i+1}", (rx + 18, ry + 18, 76, 76), f"retrato_{e}", retrato=e)
        else: T(f"musico_{i+1}_req", f"musico_{i+1}", (rx - 6, ry + 108, 124, 26), "3 Bravos", 18, "laton")
    boton("boton_reglas", "panel", X + 60, Y + PH - 118, 360, 84, "madera", "normal", "reglas", "Cómo se dirige")
    boton("boton_dirigir", "panel", X + PW - 420, Y + PH - 118, 360, 84, "cera", "normal", "batuta", "¡A dirigir!", anim="pulso_suave")

def reglas(Wp=1920, H=1080, movil=False):
    L.clear(); a = area(Wp, movil); cx = a["cx"]
    add("Frame", "pantalla", None, (0, 0, Wp, H), velo=0.4)
    TW, TH = 900, 640; X, Y = cx - TW/2, 220
    I("tarjeta", "pantalla", (X, Y, TW, TH), "tarjeta_reglas", anim="entrar_abajo")
    cabecera("tarjeta", cx - 430, Y - 120, 860, 180, "Cómo se dirige")
    filas = (("flecha", "Mira quién avisa", "La sección se ilumina y su animal se prepara UN tiempo antes."),
             ("batuta", "Dale la entrada en el tiempo", "Desliza (o pulsa) hacia esa sección justo cuando toca."),
             ("armonia", "Encadena entradas = Armonía", "4 / 8 / 16 / 32 seguidas: x1,25 hasta x2. Un fallo la rompe."),
             ("palmas", "El público llena la Ovación", "Palmas a tiempo: con la barra llena, +10 % de notas para todos."))
    for i, (ic, t1, t2) in enumerate(filas):
        y = Y + 66 + i*112
        I(f"regla_{i+1}_icono", "tarjeta", (X + 70, y + 14, 70, 70), f"icono_{ic}", tinte="tinta_suave")
        T(f"regla_{i+1}_titulo", "tarjeta", (X + 170, y + 4, 660, 46), t1, 32, "tinta", alin="izq")
        T(f"regla_{i+1}_texto", "tarjeta", (X + 170, y + 50, 660, 40), t2, 22, "tinta_suave", alin="izq")
        if i < 3: I(f"regla_{i+1}_sep", "tarjeta", (X + 160, y + 98, 680, 22), "fila_separador")
    if movil:
        T("controles", "tarjeta", (X + 60, Y + 520, TW - 120, 40), "Desliza en cualquier parte o toca las flechas de la rosa.", 24, "tinta")
    else:
        for i, tx in enumerate("WASD"):
            I(f"controles_tecla_{i+1}", "tarjeta", (X + 150 + i*80, Y + 506, 72, 72), "tecla")
            T(f"controles_tecla_{i+1}_texto", f"controles_tecla_{i+1}", (X + 150 + i*80, Y + 508, 72, 56), tx, 34, "tinta", "rotulo")
        T("controles_texto", "tarjeta", (X + 480, Y + 506, 360, 72), "o las flechas del teclado", 26, "tinta", alin="izq")
    boton("boton_entendido", "tarjeta", cx - 170, Y + TH - 30, 340, 84, "oro", "normal", "batuta", "¡Entendido!")

def cuenta(Wp=1920, H=1080, movil=False, n="3"):
    L.clear(); a = area(Wp, movil); cx, top, lado = a["cx"], a["top"], a["lado"]
    add("Frame", "pantalla", None, (0, 0, Wp, H))
    pieza("pantalla", cx, top, "1:15", 0.0)
    S = 360; y = 280
    I("cuenta_destello", "pantalla", (cx - S*0.85, y + S/2 - S*0.85, S*1.7, S*1.7), "cuenta_destello", anim="girar_destello")
    I("cuenta_aro", "pantalla", (cx - S/2, y, S, S), "cuenta_disco", anim="cuenta_golpe")
    T("cuenta_numero", "cuenta_aro", (cx - S/2, y + S*0.12, S, S*0.56), n, S*0.46, "tinta", "rotulo", anim="cuenta_golpe")
    rosa("pantalla", cx, H, activo=None)
    I("consejo", "pantalla", (cx - 300, H - 430, 600, 80), "consejo_movil", anim="aparecer")
    I("consejo_icono", "consejo", (cx - 270, H - 412, 44, 44), "icono_flecha", tinte="tinta_suave")
    T("consejo_texto", "consejo", (cx - 216, H - 430, 500, 80), "Desliza hacia la sección que avisa" if movil else "W A S D o flechas hacia la sección que avisa", 24, "tinta", alin="izq")

def hud(Wp=1920, H=1080, movil=False, modo="normal"):
    L.clear(); a = area(Wp, movil); cx, top, lado = a["cx"], a["top"], a["lado"]
    add("Frame", "pantalla", None, (0, 0, Wp, H))
    if modo == "fallo": I("fallo_borde", "pantalla", (0, 0, Wp, H), "fallo_borde", anim="destello")
    pieza("pantalla", cx, top, "0:41", 0.45)
    pulso("pantalla", cx, top + 168, cierre=0.35 if modo == "normal" else 0.0)
    cad, niv = {"normal": (12, 2), "perfecto": (16, 3), "fallo": (0, 0)}[modo]
    armonia("pantalla", lado + 20, top + 20, cad, niv)
    ovacion("pantalla", Wp - lado - 560, top + 14, 560, 0.55 if modo != "perfecto" else 0.62)
    puntos("pantalla", Wp - lado - 300, top + 140)
    rosa("pantalla", cx, H, activo="arr" if modo == "normal" else ("der" if modo == "perfecto" else "izq"),
         cierre=0.35 if modo == "normal" else 0.0, juicio="der" if modo == "perfecto" else None)
    if modo == "perfecto":
        I("aviso", "pantalla", (cx - 340, top + 300, 680, 160), "aviso_perfecto", anim="caer_cartel")
        T("aviso_texto", "aviso", (cx - 250, top + 332, 500, 64), "¡Perfecto!", 54, "tinta", "rotulo")
        T("aviso_sub", "aviso", (cx - 250, top + 392, 500, 34), "Vacas en el tiempo · Armonía x1,75", 24, "tinta")
    if modo == "fallo":
        I("aviso", "pantalla", (cx - 340, top + 300, 680, 160), "aviso_fallo", anim="aviso_sacudida")
        T("aviso_texto", "aviso", (cx - 250, top + 332, 500, 64), "¡Desafinado!", 54, "crema", "rotulo")
        T("aviso_sub", "aviso", (cx - 250, top + 392, 500, 34), "Tocaban las ranas · la Armonía se rompe", 22, "crema")
    if not movil: teclas("pantalla", cx, H)

def publico(Wp=1920, H=1080, movil=False):
    L.clear(); a = area(Wp, movil); cx, top, lado = a["cx"], a["top"], a["lado"]
    add("Frame", "pantalla", None, (0, 0, Wp, H))
    pieza("pantalla", cx, top, "0:41", 0.45)
    I("director", "pantalla", (lado + 20, top + 14, 300, 96), "placa_valor", anim="entrar_izquierda")
    I("director_icono", "director", (lado + 40, top + 40, 44, 44), "icono_batuta", tinte="laton")
    T("director_titulo", "director", (lado + 96, top + 22, 210, 34), "Dirige", 20, "crema", alin="izq")
    T("director_nombre", "director", (lado + 96, top + 52, 210, 50), "Mateo", 32, "laton", "rotulo", alin="izq")
    ovacion("pantalla", cx - 380, top + 180, 760, 0.72)
    S = 220; by = H - S - 40
    I("palmas", "pantalla", (cx - S/2, by, S, S), "boton_palmas_pulsado", anim="pulsar")
    I("palmas_icono", "palmas", (cx - 52, by + S/2 - 56, 104, 104), "icono_palmas", tinte="crema")
    I("palmas_aro", "palmas", (cx - S*0.62, by + S/2 - S*0.62, S*1.24, S*1.24), "pulso_aro", anim="cerrar_pulso")
    I("consejo", "pantalla", (cx - 300, by - 96, 600, 80), "consejo_movil", anim="aparecer")
    I("consejo_icono", "consejo", (cx - 270, by - 78, 44, 44), "icono_metronomo", tinte="tinta_suave")
    T("consejo_texto", "consejo", (cx - 216, by - 96, 500, 80), "Palmas en cada tiempo: ¡a tiempo suma!", 24, "tinta", alin="izq")
    T("palmas_bien", "pantalla", (cx + S/2 + 20, by + 40, 260, 50), "¡A tiempo! +1", 30, "laton", "rotulo", alin="izq", anim="golpe_valor")
    if not movil:
        I("tecla_c", "pantalla", (cx + S/2 + 24, by + 110, 76, 76), "tecla", anim="pulso_suave")
        T("tecla_c_texto", "tecla_c", (cx + S/2 + 24, by + 114, 76, 58), "C", 36, "tinta", "rotulo")

def resultados(Wp=1920, H=1080, movil=False, rango="Bravo"):
    L.clear(); a = area(Wp, movil); cx = a["cx"]
    add("Frame", "pantalla", None, (0, 0, Wp, H), velo=0.45)
    RW, RH = 900, 820; X, Y = cx - RW/2, 200
    I("resultado", "pantalla", (X, Y, RW, RH), "resultado_tarjeta", anim="entrar_abajo")
    I("resultado_cinta", "resultado", (cx - 430, Y - 80, 860, 150), "resultado_cinta", anim="caer_cartel")
    T("resultado_titulo", "resultado_cinta", (cx - 280, Y - 68, 560, 80), "¡Bravo, maestro!", 50, "crema", "rotulo")
    T("resultado_pieza", "resultado", (X + 60, Y + 74, RW - 120, 40), "Polca del Pajar · 58 entradas", 24, "tinta_suave")
    sello = {"Bravo": "sello_oro", "Aplausos": "sello_rojo", "Silencio": "sello_gris"}[rango]
    SY = Y + 130
    I("sello", "resultado", (X + 50, SY, 260, 260), sello, anim="sello_golpe")
    T("sello_texto", "sello", (X + 70, SY + 90, 220, 80), rango, 46, "tinta" if rango == "Bravo" else "crema", "rotulo")
    T("sello_nombre", "sello", (X + 40, SY + 262, 280, 30), "86 % de precisión", 22, "tinta")
    filas = (("estrella", "Entradas perfectas", "41 / 58"), ("armonia", "Cadena máxima", "31"), ("nota", "Armonía máxima", "x2"), ("palmas", "Ovación", "¡llena!"))
    for i, (ic, t1, v) in enumerate(filas):
        y = SY + 10 + i*64
        I(f"fila_{i+1}_icono", "resultado", (X + 340, y + 8, 40, 40), f"icono_{ic}", tinte="tinta_suave")
        T(f"fila_{i+1}_nombre", "resultado", (X + 394, y, 300, 56), t1, 26, "tinta", alin="izq")
        T(f"fila_{i+1}_valor", "resultado", (X + 640, y, 200, 56), v, 32, "tinta", "rotulo", alin="der", anim="contar_puntos")
        I(f"fila_{i+1}_sep", "resultado", (X + 340, y + 52, 500, 22), "fila_separador")
    NY = SY + 330
    I("nuevo_musico", "resultado", (X + 70, NY, 112, 112), "ranura_musico_elegido", anim="aparecer")
    I("nuevo_musico_retrato", "nuevo_musico", (X + 88, NY + 18, 76, 76), "retrato_oveja", retrato="oveja")
    T("nuevo_musico_texto", "resultado", (X + 200, NY + 4, 640, 50), "¡Nuevo músico: Oveja!", 30, "tinta", "rotulo", alin="izq")
    T("nuevo_musico_sub", "resultado", (X + 200, NY + 46, 640, 30), "Desbloqueado con 3 Bravos · elígelo en el atril", 20, "tinta_suave", alin="izq")
    T("premio", "resultado", (X + 200, NY + 78, 640, 40), "+40 notas · con la Ovación +10 %  (hoy: 120 / 200)", 24, "tinta", alin="izq")
    boton("boton_otra", "resultado", X + 80, Y + RH - 120, 350, 84, "cera", "normal", "batuta", "Dirigir otra vez")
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
             "publico": f"{R_}/juego_publico.png", "outro": f"{R_}/juego_final.png", "outro_movil": f"{R_}/juego_final_movil.png"}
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

# retratos de la maqueta -> ViewportFrame en el .lua (modelo del animal del lobby)
_exp1 = exportar
def exportar(nombre):
    s = _exp1(nombre)
    for e in L:
        if e.kw.get("retrato"):
            s = s.replace(f't = "ImageLabel", p = "{e.p}"', f't = "ImageLabel", p = "{e.p}"', 1)
            s = s.replace(f'id = "{e.id}", anim = nil, png = "{e.png}"', f'id = "{e.id}", anim = nil, viewport = "{e.kw["retrato"]}"', 1)
    return s

ANIM = M.ANIM.rstrip().rstrip("}") + '''	cerrar_pulso     = { prop = "Size", desde_escala = 1.8, escala = 1.0, dur = "beat", estilo = "Linear", al_pulso = true },  -- anillo de aviso / pulso
}
'''
def main():
    os.makedirs(f"{U}/mockups", exist_ok=True); bloques = []
    for f in os.listdir(f"{U}/mockups"): os.remove(f"{U}/mockups/{f}")
    planes = [("01_menu", menu, {}, "menu"), ("02_reglas", reglas, {}, "menu"), ("03_cuenta", cuenta, {}, "juego"),
              ("04_hud", hud, {}, "juego"), ("05_hud_perfecto", hud, dict(modo="perfecto"), "juego"), ("06_hud_fallo", hud, dict(modo="fallo"), "juego"),
              ("07_publico", publico, {}, "publico"), ("08_resultados", resultados, {}, "outro"),
              ("09_movil_menu", menu, dict(movil=True), "menu"), ("10_movil_reglas", reglas, dict(movil=True), "menu"), ("11_movil_cuenta", cuenta, dict(movil=True), "juego_movil"),
              ("12_movil_hud", hud, dict(movil=True), "juego_movil"), ("13_movil_hud_perfecto", hud, dict(movil=True, modo="perfecto"), "juego_movil"),
              ("14_movil_hud_fallo", hud, dict(movil=True, modo="fallo"), "juego_movil"),
              ("15_movil_publico", publico, dict(movil=True), "publico"), ("16_movil_resultados", resultados, dict(movil=True), "outro_movil")]
    for nom, fn, kw, bg in planes:
        Wp = 2376 if kw.get("movil") else 1920
        fn(Wp=Wp, **kw)
        if kw.get("movil"): comprobar_esquinas(Wp, 1080, nom)
        im = M.dibujar(Wp, 1080, bg); im.save(f"{U}/mockups/{nom}.png", optimize=True)
        bloques.append(exportar(nom[3:])); print(nom, len(L))
    cab = '''--[[
	OrquestaUIConfig (ModuleScript) · La Orquesta del Granero · Mixing Line
	Generado por _gen/ui_mockups.py con LOS MISMOS números que dibujan ui/mockups/.
	Cada elemento: { t, p, r = {x, y, w, h}, id, anim } (+ opcionales: png, texto, fuente, tam, color, alin, tinte, tinte_hex, velo, viewport).
	- r en píxeles 1x de la pantalla de referencia (Ref: 1920x1080 escritorio, 2376x1080 móvil), RELATIVO a la caja exportada del padre p.
	- Las 9-slice vienen con su sombra incluida (r = caja visible + pad/2 por lado). SliceScale = 0.5 (piezas @2x), salvo fallo_borde (1).
	- viewport = especie: en vez de imagen, un ViewportFrame con el modelo del animal del lobby (ConstruirAnimal) mirando a cámara.
	- Secciones: color + FORMA (flecha + marca: barra / punto / doble barra / rombo) + posición en la rosa. Nunca sólo color.
	- tinte_hex del anillo de aviso = color de la sección (Config.Secciones[sec].color).
	- MÓVIL: el director desliza en cualquier parte o toca las flechas de la rosa (abajo al centro); el público toca PALMAS (abajo
	  al centro). Config.ZonaLibreMovil = esquinas inferiores que ninguna pantalla ocupa (joystick y salto nativos).
	- Colores: tinta #3A281B, tinta_suave #624A34, crema #EFE3C8, gris #786E60, laton #DEB260.
]]
local Config = {}
Config.Ref = { escritorio = {1920, 1080}, movil = {2376, 1080} }
Config.SliceScale = 0.5
Config.SliceScaleExcepciones = { fallo_borde = 1 }
Config.ZonaLibreMovil = { ancho = 680, alto = 400 }
Config.Colores = { tinta = Color3.fromRGB(58, 40, 27), tinta_suave = Color3.fromRGB(98, 74, 52), crema = Color3.fromRGB(239, 227, 200), gris = Color3.fromRGB(120, 110, 96), laton = Color3.fromRGB(222, 178, 96) }
Config.Fuentes = { rotulo = "MixingRotulo (fuente de carga-y-ruleta/tipografia)", nunito = "Enum.Font.Nunito / FontFace Nunito ExtraBold" }
Config.Secciones = {
	Izq = { color = Color3.fromHex("7FA06A"), flecha = "flecha_izq", nombre = "Izquierda", tecla = { "A", "Left" } },
	Arr = { color = Color3.fromHex("E0A63C"), flecha = "flecha_arr", nombre = "Arriba", tecla = { "W", "Up" } },
	Der = { color = Color3.fromHex("6F8FB0"), flecha = "flecha_der", nombre = "Derecha", tecla = { "D", "Right" } },
	Aba = { color = Color3.fromHex("C4675A"), flecha = "flecha_aba", nombre = "Abajo", tecla = { "S", "Down" } },
}
Config.Flecha = { reposo = "_reposo", aviso = "_aviso" }      -- png = Config.Secciones[sec].flecha .. Config.Flecha[estado]
Config.Musico = { libre = "ranura_musico_libre", elegido = "ranura_musico_elegido", bloqueado = "ranura_musico_bloqueado" }
Config.ArmoniaNota = { on = "armonia_nota_on", off = "armonia_nota_off" }
Config.Rangos = { Bravo = "sello_oro", Aplausos = "sello_rojo", Silencio = "sello_gris" }
Config.Juicios = { perfecto = "aviso_perfecto", bien = "aviso_perfecto", justo = nil, desafinado = "aviso_fallo", fallo = "aviso_fallo" }
Config.Palmas = { reposo = "boton_palmas_reposo", pulsado = "boton_palmas_pulsado" }
'''
    open(f"{U}/OrquestaUIConfig.lua", "w").write(cab + ANIM + "Config.Pantallas = {\n" + "\n".join(bloques) + "\n}\nreturn Config\n")

if __name__ == "__main__":
    main()
