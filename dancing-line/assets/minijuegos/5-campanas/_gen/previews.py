# Vistas previas JPG para móvil + hoja de VFX + zips de entrega (< 18 MB cada uno) de La Campanería.
import os, json, sys, random, math
import numpy as np
from PIL import Image, ImageDraw
sys.path.insert(0, "/workspace/mixing-line-v5/minijuegos-ritmo/_scripts")
from comun_entrega import guardar as _g, rotulo, hoja, plano_anclas, empaquetar, f, CREMA, FONDO
B = "/workspace/mixing-line-v5/minijuegos-ritmo/5-campanas"; P = f"{B}/previews"
def guardar(im, n, ancho=1600): _g(P, im, n, ancho)
Z = json.load(open(f"{B}/zona/zona_campanas.json")); A = {a["name"]: a for a in Z["anclas"]}
COL = [(181, 83, 63), (217, 137, 58), (216, 176, 64), (127, 160, 106), (95, 143, 176), (140, 107, 168)]

def zona():
    R = f"{B}/zona/render"
    guardar(rotulo(Image.open(f"{R}/zona_heroe.png"), "La Campanería · zona (claro nuevo junto al lago)",
                   f"{Z['partes']} partes · {Z['luces']} luces · torre con la campana mayor · pabellón en arco con 6 campanas y sus raíles de luz · horno de Tío Crisol · nido-oficina de Gaspar"), "01_zona_heroe")
    guardar(rotulo(Image.open(f"{R}/zona_juego.png"), "Lo que ven los campaneros (Camara_Juego)",
                   "6 campanas en arco: Do teja · Re naranja · Mi mostaza · Sol verde · La azul · Do agudo lila · cada una con su forma y su raíl de 7 luces"), "02_zona_juego")
    guardar(rotulo(Image.open(f"{R}/zona_detalle.png"), "Detalle: campanas, círculos y raíles",
                   "círculo de 4 studs delante de cada campana = unirse · pedestales de bronce · luces que bajan hacia la campana"), "03_zona_detalle")
    guardar(rotulo(Image.open(f"{R}/zona_frente.png"), "Desde la plaza",
                   "arco de entrada con campanita · bancos para el público · torre del campanario detrás"), "04_zona_frente")
    ocultar = lambda n: n in ("Camara_Juego_Movil", "VFX_Confeti_R", "Camara_Intro_2", "Camara_Intro_3", "Camara_Final_2", "UI_Ancla",
                              "PuntoNPC_Campanera_Banco", "PuntoNPC_Cartero_Nido")
    def saltar(n):
        if n.startswith(("VFX_Riel_", "VFX_Campana_")) and not n.startswith(("VFX_Riel_1", "VFX_Campana_1")): return True
        return False
    im = plano_anclas(Image.open(f"{R}/zona_plano.png"), Z["anclas"], 60, saltar, ocultar)
    guardar(rotulo(im, "Plano y anclas", "amarillo = puntos (6 campanas, golem, NPC, entrada) · azul = cámaras · rojo = VFX · raíles: se muestra el de la campana 1"), "05_zona_plano")

def personajes():
    R = f"{B}/personajes/render"; V = f"{R}/vistas"
    guardar(rotulo(Image.open(f"{R}/fundidor_heroe.png"), "Golem Fundidor · «Tío Crisol» (#106)",
                   "horno de ladrillo con patas: gruñón, orgulloso y perfeccionista; tararea la nota exacta de cada campana y se ablanda con una frase perfecta · 103 partes · 46 clips"), "06_fundidor_heroe", 1200)
    vistas = [f"{V}/golem_fundidor_{k}.png" for k in ("frente", "lado", "espalda", "34")]
    guardar(hoja(vistas, ["Tío Crisol · frente", "lado", "espalda", "3/4"], 4, titulo="El golem fundidor · vistas"), "07_golem_vistas", 2000)
    guardar(rotulo(Image.open(f"{R}/adelina_heroe.png"), "Adelina Repiques",
                   "campanera de 70 años, diminuta y medio sorda: grita con cariño, cuenta din-don con la campanilla y recuerda cada boda que repicó · 92 partes · 34 clips"), "08_adelina_heroe", 1200)
    guardar(rotulo(Image.open(f"{R}/gaspar_heroe.png"), "Gaspar Cigüeño",
                   "cigüeña cartera de la torre: puntualísimo y melancólico; reparte la partitura del día y crotorea clac-clac al compás · 80 partes · 33 clips"), "09_gaspar_heroe", 1200)
    vistas = [f"{V}/adelina_repiques_{k}.png" for k in ("frente", "lado", "espalda", "34")] + [f"{V}/gaspar_cigueno_{k}.png" for k in ("frente", "lado", "espalda", "34")]
    guardar(hoja(vistas, ["Adelina · frente", "lado", "espalda", "3/4", "Gaspar · frente", "lado", "espalda", "3/4"], 4, titulo="Personajes · vistas"), "10_personajes_vistas", 2000)
    guardar(rotulo(Image.open(f"{R}/alineacion.png"), "El reparto en la plaza", "Adelina Repiques · Tío Crisol · Gaspar Cigüeño"), "11_reparto")
    guardar(rotulo(Image.open(f"{R}/final_saludo.png"), "Final de la canción (Camara_Final_1)", "repique completo: campaneros con los brazos arriba · el confeti y las campanitas los añade VFXCampanas en el juego"), "12_final")

def ui():
    M = f"{B}/ui/mockups"
    esc = ["01_espera", "02_reglas", "03_cuenta", "04_hud", "05_hud_perfecto", "06_hud_fallo", "07_hud_sostener", "08_resultados"]
    et = ["Espera: quién toca cada campana", "Cómo se tañe", "Cuenta din-don", "HUD", "HUD · frase perfecta", "HUD · a destiempo", "HUD · nota larga", "Resultados"]
    guardar(hoja([f"{M}/{n}.png" for n in esc], et, 2, fondo=(60, 48, 40), alto=540), "13_ui_escritorio", 1800)
    mov = ["09_movil_espera", "10_movil_reglas", "11_movil_cuenta", "12_movil_hud", "13_movil_hud_perfecto", "14_movil_hud_fallo", "15_movil_hud_sostener", "16_movil_resultados"]
    guardar(hoja([f"{M}/{n}.png" for n in mov], ["Móvil · " + e for e in et], 2, fondo=(60, 48, 40), alto=440), "14_ui_movil", 1800)
    guardar(Image.open(f"{M}/05_hud_perfecto.png"), "15_ui_hud_escritorio", 1920)
    im = Image.open(f"{M}/12_movil_hud.png").convert("RGBA"); W, H = im.size
    ov = Image.new("RGBA", im.size); d = ImageDraw.Draw(ov); V = (140, 230, 160)
    d.rectangle((W/2 - 500, H*0.55, W/2 + 500, H - 8), outline=V + (200,), width=4)
    d.text((W/2 - 480, H*0.55 + 10), "toque en la mitad de abajo = TAÑE · mantener = nota larga", font=f(28), fill=V + (255,))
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
    """Simulación 2D (no es un render del motor): efectos de VFXCampanas pegados sobre la cámara de juego."""
    V = f"{B}/vfx/png"; base = Image.open(f"{B}/personajes/render/juego_escritorio.png").convert("RGBA")
    def T(n): return Image.open(f"{V}/{n}.png").convert("RGBA")
    def pegar(im, cx, cy, w, h=None, alfa=1.0, rot=0):
        im = im.resize((int(w), int(h or w)), Image.LANCZOS)
        if rot: im = im.rotate(rot, expand=True, resample=Image.BICUBIC)
        if alfa < 1: im.putalpha(im.getchannel("A").point(lambda v: int(v*alfa)))
        base.alpha_composite(im, (int(cx - im.width/2), int(cy - im.height/2)))
    def aditivo(im, cx, cy, w, h=None, k=1.0):
        im = im.resize((int(w), int(h or w)), Image.LANCZOS); x0, y0 = int(cx - im.width/2), int(cy - im.height/2)
        x0 = max(0, min(base.width - im.width, x0)); y0 = max(0, min(base.height - im.height, y0))
        reg = base.crop((x0, y0, x0 + im.width, y0 + im.height)).convert("RGB")
        a = np.asarray(im, float); r = np.asarray(reg, float)
        base.paste(Image.fromarray(np.clip(r + a[..., :3]*(a[..., 3:4]/255)*k, 0, 255).astype("uint8")), (x0, y0))
    Cp = {i: proyectar(A[f"VFX_Campana_{i}"]["pos"]) for i in range(1, 7)}
    # campana 1: tañido PERFECTO (ondas de su color + corcheas + chispas)
    x, y = Cp[1]
    for s in (150, 230): aditivo(_tinte(T("onda"), COL[0]), x, y, s, s, 0.9)
    aditivo(_tinte(T("brillo"), (255, 226, 160)), x, y, 160, 160, 0.8)
    for i, (dx, dy) in enumerate(((-40, -90), (30, -130), (60, -60))): pegar(_tinte(T("nota_corchea"), (255, 226, 160)), x + dx, y + dy, 44, None, 1.0, (-12, 10, -4)[i])
    for dx, dy in ((-60, 30), (50, 20), (0, 50)): aditivo(_tinte(T("chispa"), (255, 226, 160)), x + dx, y + dy, 50, 50, 0.9)
    # campana 3: tañido BIEN (una onda)
    x, y = Cp[3]; aditivo(_tinte(T("onda"), COL[2]), x, y, 170, 170, 0.8)
    # campana 5: a destiempo (clanc + humo)
    x, y = Cp[5]
    pegar(_tinte(T("humo"), (120, 110, 104)), x, y - 20, 200, 140, 0.8)
    pegar(_tinte(T("clanc"), (190, 176, 160)), x, y - 60, 110, 110, 1.0)
    # campana 2: autómata (engranajes)
    x, y = Cp[2]
    for dx, dy, r in ((-30, -50, 20), (20, -80, -30), (40, -30, 10)): pegar(_tinte(T("engranaje"), (222, 178, 96)), x + dx, y + dy, 30, 30, 1.0, r)
    # campana mayor: frase perfecta (rayos + onda + campanitas)
    x, y = proyectar(A["VFX_CampanaMayor"]["pos"])
    aditivo(_tinte(T("rayos"), (255, 226, 160)), x, y, 420, 420, 0.9)
    aditivo(_tinte(T("onda"), (255, 226, 160)), x, y, 560, 560, 0.5)
    rnd = random.Random(3)
    for _ in range(8): pegar(_tinte(T("campanita"), (222, 178, 96)), x + rnd.uniform(-200, 200), y + rnd.uniform(-40, 220), 36, 36, 1.0, rnd.uniform(-30, 30))
    # horno: brasas
    hx_, hy = proyectar(A["VFX_Horno"]["pos"])
    for _ in range(14): aditivo(_tinte(T("brasa"), (255, 138, 58)), hx_ + rnd.uniform(-30, 30), hy - rnd.uniform(0, 120), 34, 34, 1.0)
    # confeti del Repique
    cf = T("confeti"); rnd = random.Random(4)
    for _ in range(60):
        i = rnd.randrange(16); celda = cf.crop(((i % 4)*128, (i//4)*128, (i % 4)*128 + 128, (i//4)*128 + 128))
        pegar(celda, rnd.uniform(150, 1770), rnd.uniform(30, 230), rnd.uniform(26, 44), None, 1.0, rnd.uniform(0, 360))
    base = base.convert("RGB"); base.save(f"{B}/vfx/_demo_efectos.png"); return base

def vfx():
    hojaT = Image.open(f"{B}/vfx/_hoja_texturas.png").convert("RGBA"); demo = demo_vfx().convert("RGBA")
    W = 1600; t1 = hojaT.resize((W, round(hojaT.height*W/hojaT.width))); d2 = demo.resize((W, round(demo.height*W/demo.width)))
    S = Image.new("RGBA", (W, 90 + t1.height + 60 + d2.height + 20), FONDO + (255,)); d = ImageDraw.Draw(S)
    d.text((24, 22), "VFX · 13 texturas de la campanería, sin texto", font=f(34), fill=CREMA)
    S.alpha_composite(t1, (0, 90)); y = 90 + t1.height + 10
    d.text((24, y + 8), "Simulación 2D: Do perfecto · Mi bien · La a destiempo · autómata en Re · frase perfecta en la mayor · brasas · confeti", font=f(22), fill=CREMA)
    S.alpha_composite(d2, (0, y + 50)); guardar(S, "17_vfx_hoja")

def zips():
    exc = lambda r: os.path.basename(r).startswith(("juego_",))     # fondos de maqueta: quedan en la caja (salen en las maquetas)
    grupos = [("campanas_1_zona", ["zona", "_gen/zona_campanas.py", "_gen/render_zona.py", "_gen/render_escena.py", "_gen/escenas.py"]),
              ("campanas_2_personajes", ["personajes", "_gen/golem_fundidor.py", "_gen/clips_golem_campanas.py", "_gen/personajes.py", "_gen/clips_personajes.py",
                                         "_gen/lua_datos.py", "_gen/render_personajes.py", "_gen/vista_rapida.py"]),
              ("campanas_3_sonidos", ["sonidos", "_gen/sonidos_campanas.py", "_gen/lua_sonidos.py"]),
              ("campanas_4_ui", ["ui/png", "ui/png_index.json", "ui/CampanasUIConfig.lua", "ui/DISENO_ui.md", "_gen/ui_piezas.py", "_gen/ui_mockups.py"]),
              ("campanas_5_ui_maquetas", ["ui/mockups"]),
              ("campanas_6_vfx_codigo", ["vfx", "codigo", "_gen/vfx_png.py", "_gen/previews.py"])]
    extra = {"campanas_6_vfx_codigo": [(f"{B}/../1-tambor/codigo/RitmoCore.lua", "1-tambor/codigo/RitmoCore.lua"), (f"{B}/../_scripts/comun_entrega.py", "_scripts/comun_entrega.py")]}
    return empaquetar(B, "5-campanas", grupos, comunes=["IMPLEMENTACION.md"], extra=extra, excluir=exc)

if __name__ == "__main__":
    for q in sys.argv[1:] or ["zona", "personajes", "ui", "vfx", "zips"]: globals()[q]()
