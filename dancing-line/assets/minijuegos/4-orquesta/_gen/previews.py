# Vistas previas JPG para móvil + hoja de VFX + zips de entrega (< 18 MB cada uno) de La Orquesta del Granero.
import os, json, sys, random, math
import numpy as np
from PIL import Image, ImageDraw
sys.path.insert(0, "/workspace/mixing-line-v5/minijuegos-ritmo/_scripts")
from comun_entrega import guardar as _g, rotulo, hoja, plano_anclas, empaquetar, f, CREMA, FONDO
B = "/workspace/mixing-line-v5/minijuegos-ritmo/4-orquesta"; P = f"{B}/previews"
def guardar(im, n, ancho=1600): _g(P, im, n, ancho)
Z = json.load(open(f"{B}/zona/zona_orquesta.json")); A = {a["name"]: a for a in Z["anclas"]}

def zona():
    R = f"{B}/zona/render"
    guardar(rotulo(Image.open(f"{R}/zona_heroe.png"), "La Orquesta del Granero · zona (51×58 studs)",
                   f"{Z['partes']} partes · {Z['luces']} luces · granero abierto con concha acústica y ovaciómetro en el frontón · tarima en medio disco con 4 secciones · atril del director · explanada de público"), "01_zona_heroe")
    guardar(rotulo(Image.open(f"{R}/zona_juego.png"), "Lo que ve el director (Camara_Juego)",
                   "4 secciones en abanico: Izquierda (tecla A) verde · Arriba (W) mostaza · Derecha (D) azul · Abajo (S) teja"), "02_zona_juego")
    guardar(rotulo(Image.open(f"{R}/zona_detalle.png"), "Detalle: concha acústica y gradas de los músicos",
                   "farol de sección encendido (Arriba) · atriles de cada sección · cartel con la flecha de cada sección"), "03_zona_detalle")
    guardar(rotulo(Image.open(f"{R}/zona_frente.png"), "Desde la explanada del público",
                   "filas de balas de paja con pasillo · atril del director · tarimilla de Maese Fuelle · taquilla de Remigio"), "04_zona_frente")
    ocultar = lambda n: n in ("Camara_Juego_Movil", "VFX_Confeti_R", "Camara_Intro_2", "Camara_Intro_3", "Camara_Final_2", "UI_Ancla", "PuntoAtril_Salida",
                              "PuntoNPC_Acomodador_Pasillo", "PuntoNPC_Afinadora_Tarima")
    def saltar(n):
        if n.startswith("PuntoMusico_") and not n.endswith("_1"): return True
        if n.startswith("PuntoPublico_") and n not in ("PuntoPublico_1", "PuntoPublico_20"): return True
        return False
    im = plano_anclas(Image.open(f"{R}/zona_plano.png"), Z["anclas"], 60, saltar, ocultar)
    guardar(rotulo(im, "Plano y anclas", "amarillo = puntos (atril, secciones, músicos, público, golem, NPC) · azul = cámaras · rojo = VFX · se muestra 1 de cada grupo"), "05_zona_plano")

def personajes():
    R = f"{B}/personajes/render"; V = f"{R}/vistas"
    guardar(rotulo(Image.open(f"{R}/fuelle_heroe.png"), "Golem Fuelle · «Maese Fuelle» (#105)",
                   "maestro extravagante y despistado: olvida los nombres pero ninguna melodía; perdona cualquier fallo si suena con gracia · 144 partes · 43 clips"), "06_fuelle_heroe", 1200)
    vistas = [f"{V}/golem_fuelle_{k}.png" for k in ("frente", "lado", "espalda", "34")]
    guardar(hoja(vistas, ["Maese Fuelle · frente", "lado", "espalda", "3/4"], 4, titulo="El golem armonio · vistas"), "07_golem_vistas", 2000)
    guardar(rotulo(Image.open(f"{R}/remigio_heroe.png"), "Remigio Pajares",
                   "acomodador y taquillero: presume de no emocionarse nunca y es el primero en aplaudir · 83 partes · 34 clips"), "08_remigio_heroe", 1200)
    guardar(rotulo(Image.open(f"{R}/lula_heroe.png"), "Lula Clavijas",
                   "afinadora y luthier: alegre, perfeccionista y parlanchina; calma a los músicos con un «laaa» a 440 · 91 partes · 33 clips"), "09_lula_heroe", 1200)
    vistas = [f"{V}/remigio_pajares_{k}.png" for k in ("frente", "lado", "espalda", "34")] + [f"{V}/lula_clavijas_{k}.png" for k in ("frente", "lado", "espalda", "34")]
    guardar(hoja(vistas, ["Remigio · frente", "lado", "espalda", "3/4", "Lula · frente", "lado", "espalda", "3/4"], 4, titulo="Personajes · vistas"), "10_personajes_vistas", 2000)
    guardar(rotulo(Image.open(f"{R}/alineacion.png"), "El reparto en la tarima", "Remigio Pajares · Maese Fuelle · Lula Clavijas"), "11_reparto")
    guardar(rotulo(Image.open(f"{R}/final_saludo.png"), "Final de la pieza (Camara_Final_1)", "el director saluda al público en pie · el confeti y las estrellas los añade VFXOrquesta en el juego"), "12_final")

def ui():
    M = f"{B}/ui/mockups"
    esc = ["01_menu", "02_reglas", "03_cuenta", "04_hud", "05_hud_perfecto", "06_hud_fallo", "07_publico", "08_resultados"]
    et = ["Menú y elección de músicos", "Cómo se juega", "Cuenta 1-2-3-4", "HUD", "HUD · entrada perfecta", "HUD · fallo", "Público (palmas)", "Resultados"]
    guardar(hoja([f"{M}/{n}.png" for n in esc], et, 2, fondo=(60, 48, 40), alto=540), "13_ui_escritorio", 1800)
    mov = ["09_movil_menu", "10_movil_reglas", "11_movil_cuenta", "12_movil_hud", "13_movil_hud_perfecto", "14_movil_hud_fallo", "15_movil_publico", "16_movil_resultados"]
    guardar(hoja([f"{M}/{n}.png" for n in mov], ["Móvil · " + e for e in et], 2, fondo=(60, 48, 40), alto=440), "14_ui_movil", 1800)
    guardar(Image.open(f"{M}/05_hud_perfecto.png"), "15_ui_hud_escritorio", 1920)
    im = Image.open(f"{M}/12_movil_hud.png").convert("RGBA"); W, H = im.size
    ov = Image.new("RGBA", im.size); d = ImageDraw.Draw(ov); V = (140, 230, 160)
    cx, cy = W/2, H*0.47
    for (dx, dy, txt) in ((-1, 0, "desliza a la izquierda"), (1, 0, "desliza a la derecha"), (0, -1, "desliza hacia arriba"), (0, 1, "desliza hacia abajo")):
        x1, y1 = cx + dx*300, cy + dy*170
        d.line((cx + dx*60, cy + dy*40, x1, y1), fill=V + (220,), width=6)
        a = math.atan2(dy, dx); p = [(x1 + 26*math.cos(a), y1 + 26*math.sin(a)), (x1 + 22*math.cos(a + 2.4), y1 + 22*math.sin(a + 2.4)), (x1 + 22*math.cos(a - 2.4), y1 + 22*math.sin(a - 2.4))]
        d.polygon(p, fill=V + (240,))
        tx = x1 + (40 if dx > 0 else (-330 if dx < 0 else -150)); ty = y1 + (-60 if dy < 0 else (20 if dy > 0 else -50))
        d.text((tx, ty), txt, font=f(28), fill=V + (255,))
    d.text((cx - 760, cy + 30), "(en cualquier punto por encima de la franja inferior)", font=f(22), fill=V + (230,))
    for x0 in (0, W - 680): d.rectangle((x0 + 8, H - 400, x0 + 672, H - 8), outline=V + (230,), width=5)
    d.text((40, H - 390), "esquina libre", font=f(30), fill=V + (255,)); d.text((W - 640, H - 390), "esquina libre", font=f(30), fill=V + (255,))
    guardar(Image.alpha_composite(im, ov), "16_ui_hud_movil", 2376)

def _tinte(im, col):
    a = im.getchannel("A"); out = Image.new("RGBA", im.size, col + (0,)); out.putalpha(a); return out
def proyectar(p, cam="Camara_Juego", W=1920, H=1080):
    c = A[cam]; o = np.array(c["pos"], float); fw = np.array(c["mira"], float) - o; fw /= np.linalg.norm(fw)
    r = np.cross(fw, [0, 1, 0]); r /= np.linalg.norm(r); u = np.cross(r, fw)
    v = np.array(p, float) - o; z = v @ fw; fpx = (H/2)/math.tan(math.radians(c.get("fov", 50))/2)
    return W/2 + fpx*(v @ r)/z, H/2 - fpx*(v @ u)/z
def demo_vfx():
    """Simulación 2D (no es un render del motor): efectos de VFXOrquesta pegados sobre la cámara de juego."""
    V = f"{B}/vfx/png"; base = Image.open(f"{B}/personajes/render/juego_escritorio.png").convert("RGBA")
    def T(n): return Image.open(f"{V}/{n}.png").convert("RGBA")
    def pegar(im, cx, cy, w, h=None, alfa=1.0, rot=0):
        im = im.resize((int(w), int(h or w)), Image.LANCZOS)
        if rot: im = im.rotate(rot, expand=True, resample=Image.BICUBIC)
        if alfa < 1: im.putalpha(im.getchannel("A").point(lambda v: int(v*alfa)))
        base.alpha_composite(im, (int(cx - im.width/2), int(cy - im.height/2)))
    def aditivo(im, cx, cy, w, h=None, k=1.0):
        im = im.resize((int(w), int(h or w)), Image.LANCZOS); x0, y0 = int(cx - im.width/2), int(cy - im.height/2)
        reg = base.crop((x0, y0, x0 + im.width, y0 + im.height)).convert("RGB")
        a = np.asarray(im, float); r = np.asarray(reg, float)
        base.paste(Image.fromarray(np.clip(r + a[..., :3]*(a[..., 3:4]/255)*k, 0, 255).astype("uint8")), (x0, y0))
    col = {"Izq": (127, 160, 106), "Arr": (224, 166, 60), "Der": (111, 143, 176), "Aba": (196, 103, 90)}
    S = {k: proyectar(A[f"VFX_Seccion_{k}"]["pos"]) for k in col}
    # Arriba: aviso (anillo que se cierra + chevron apuntando) un tiempo antes de la entrada
    x, y = S["Arr"]
    aditivo(_tinte(T("anillo_aviso"), col["Arr"]), x, y, 230, 230, 1.0)
    aditivo(_tinte(T("chevron"), (255, 230, 170)), x, y + 120, 70, 70, 1.0)
    # Izquierda: entrada perfecta (haz de luz + notas que salen + estrellas)
    x, y = S["Izq"]
    aditivo(_tinte(T("haz"), col["Izq"]), x, y + 40, 200, 380, 0.8)
    aditivo(_tinte(T("brillo"), (230, 255, 200)), x, y, 220, 220, 0.9)
    for i, (dx, dy, n) in enumerate(((-60, -70, "nota_negra"), (40, -110, "nota_corchea"), (90, -40, "nota_doble"), (-20, -150, "clave_sol"))):
        pegar(_tinte(T(n), (250, 244, 225)), x + dx, y + dy, 56 if n != "clave_sol" else 70, None, 1.0, (-12, 10, -6, 4)[i])
    for dx, dy in ((-90, -10), (70, -90), (10, -60)): pegar(_tinte(T("estrella"), (255, 230, 150)), x + dx, y + dy, 30, 30)
    # Derecha: entrada a destiempo (nota agria + humo)
    x, y = S["Der"]
    pegar(_tinte(T("humo"), (120, 110, 104)), x, y - 20, 260, 180, 0.8)
    pegar(_tinte(T("nota_agria"), (170, 120, 200)), x + 10, y - 70, 110, 110, 1.0, 14)
    # Abajo: onda de armonía (4 secciones en racha) sobre la tarima
    x, y = proyectar(A["VFX_Escenario"]["pos"])
    aditivo(_tinte(T("onda"), (255, 226, 160)), x, y, 900, 260, 0.45)
    # batuta: estela del gesto hacia Arriba desde la punta
    bx, by = proyectar(A["VFX_Batuta"]["pos"]); tx, ty = S["Arr"]
    for t in np.linspace(0.04, 0.22, 6): aditivo(_tinte(T("chispa"), (255, 236, 190)), bx + (tx - bx)*t + 14, by + (ty - by)*t, 44, 44, 0.7)
    # público: manos de palmada sobre la explanada (abajo del encuadre)
    rnd = random.Random(5)
    for _ in range(6): pegar(_tinte(T("mano_palmada"), (255, 236, 200)), rnd.uniform(300, 1620), rnd.uniform(930, 1030), 54, 54, 0.9, rnd.uniform(-20, 20))
    # confeti y paja del final
    cf = T("confeti"); rnd = random.Random(4)
    for _ in range(60):
        i = rnd.randrange(16); celda = cf.crop(((i % 4)*128, (i//4)*128, (i % 4)*128 + 128, (i//4)*128 + 128))
        pegar(celda, rnd.uniform(150, 1770), rnd.uniform(30, 230), rnd.uniform(26, 44), None, 1.0, rnd.uniform(0, 360))
    for _ in range(10): pegar(_tinte(T("paja"), (230, 196, 120)), rnd.uniform(200, 1700), rnd.uniform(60, 260), 50, 50, 1.0, rnd.uniform(0, 360))
    base = base.convert("RGB"); base.save(f"{B}/vfx/_demo_efectos.png"); return base

def vfx():
    hojaT = Image.open(f"{B}/vfx/_hoja_texturas.png").convert("RGBA"); demo = demo_vfx().convert("RGBA")
    W = 1600; t1 = hojaT.resize((W, round(hojaT.height*W/hojaT.width))); d2 = demo.resize((W, round(demo.height*W/demo.width)))
    S = Image.new("RGBA", (W, 90 + t1.height + 60 + d2.height + 20), FONDO + (255,)); d = ImageDraw.Draw(S)
    d.text((24, 22), "VFX · 17 texturas de la orquesta (sin texto)", font=f(34), fill=CREMA)
    S.alpha_composite(t1, (0, 90)); y = 90 + t1.height + 10
    d.text((24, y + 8), "Simulación 2D: aviso en Arriba · entrada perfecta en Izquierda · destiempo en Derecha · onda de armonía · palmas · confeti", font=f(22), fill=CREMA)
    S.alpha_composite(d2, (0, y + 50)); guardar(S, "17_vfx_hoja")

def zips():
    exc = lambda r: os.path.basename(r).startswith(("juego_", "reparto_zona"))     # fondos de maqueta: quedan en la caja (salen en las maquetas)
    grupos = [("orquesta_1_zona", ["zona", "_gen/zona_orquesta.py", "_gen/render_zona.py", "_gen/render_escena.py", "_gen/escenas.py"]),
              ("orquesta_2_personajes", ["personajes", "_gen/golem_fuelle.py", "_gen/clips_golem_orquesta.py", "_gen/personajes.py", "_gen/clips_personajes.py",
                                         "_gen/lua_datos.py", "_gen/render_personajes.py", "_gen/vista_rapida.py"]),
              ("orquesta_3_sonidos", ["sonidos", "_gen/sonidos_orquesta.py", "_gen/lua_sonidos.py"]),
              ("orquesta_4_ui", ["ui/png", "ui/png_index.json", "ui/OrquestaUIConfig.lua", "ui/DISENO_ui.md", "_gen/ui_piezas.py", "_gen/ui_mockups.py"]),
              ("orquesta_5_ui_maquetas", ["ui/mockups"]),
              ("orquesta_6_vfx_codigo", ["vfx", "codigo", "_gen/vfx_png.py", "_gen/previews.py"])]
    extra = {"orquesta_6_vfx_codigo": [(f"{B}/../1-tambor/codigo/RitmoCore.lua", "1-tambor/codigo/RitmoCore.lua"), (f"{B}/../_scripts/comun_entrega.py", "_scripts/comun_entrega.py")]}
    return empaquetar(B, "4-orquesta", grupos, comunes=["IMPLEMENTACION.md"], extra=extra, excluir=exc)

if __name__ == "__main__":
    for q in sys.argv[1:] or ["zona", "personajes", "ui", "vfx", "zips"]: globals()[q]()
