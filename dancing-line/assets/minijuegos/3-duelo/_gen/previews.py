# Vistas previas JPG para móvil + hoja de VFX + zips de entrega (< 18 MB cada uno) del Duelo de Líneas.
import os, json, sys, random
import numpy as np
from PIL import Image, ImageDraw
sys.path.insert(0, "/workspace/mixing-line-v5/minijuegos-ritmo/_scripts")
from comun_entrega import guardar as _g, rotulo, hoja, plano_anclas, empaquetar, f, CREMA, FONDO
B = "/workspace/mixing-line-v5/minijuegos-ritmo/3-duelo"; P = f"{B}/previews"
def guardar(im, n, ancho=1600): _g(P, im, n, ancho)

def zona():
    R = f"{B}/zona/render"
    guardar(rotulo(Image.open(f"{R}/zona_heroe.png"), "Duelo de Líneas · zona (85×85 studs)", "700 partes · 15 luces · pista 24×24 casillas de parquet con marquetería · gradas · metrónomo · pabellón de cola"), "01_zona_heroe")
    guardar(rotulo(Image.open(f"{R}/zona_detalle.png"), "Detalle: Don Agujas, el metrónomo gigante y el marcador", "pedestal del golem · marcador con 4 placas de jugador · banderines de los 4 huecos"), "02_zona_detalle")
    guardar(rotulo(Image.open(f"{R}/zona_frente.png"), "Entrada desde la plaza", "pabellón con 4 marcas de cola (pisarla = apuntarse) · podio · palanca de autómatas · cabina del comentarista"), "03_zona_frente")
    Z = json.load(open(f"{B}/zona/zona_duelo.json"))
    ocultar = lambda n: n in ("Camara_Juego_Movil", "VFX_Confeti_R", "Camara_Podio_2", "Pista_Min", "Pista_Max", "Rejilla_Centro", "UI_Ancla")
    saltar = lambda n: n[-1] in "234" and n.rsplit("_", 1)[0] in ("PuntoJugador", "PuntoCola", "VFX_Puerta", "InicioLinea", "PuntoPodio")
    im = plano_anclas(Image.open(f"{R}/zona_plano.png"), Z["anclas"], 90, saltar, ocultar)
    guardar(rotulo(im, "Plano y anclas", "amarillo = puntos (salida de líneas, palcos, cola, podio, golem, NPC) · azul = cámaras · rojo = VFX"), "04_zona_plano")

def personajes():
    R = f"{B}/personajes/render"; V = f"{R}/vistas"
    guardar(rotulo(Image.open(f"{R}/agujas_heroe.png"), "Golem Guardagujas · «Don Agujas»", "puntual, solemne y sentimental: resopla vapor y se emociona con un giro en hora · 111 partes · 38 clips"), "05_agujas_heroe", 1200)
    vistas = [f"{V}/golem_guardagujas_{k}.png" for k in ("frente", "lado", "espalda", "34")]
    guardar(hoja(vistas, ["Don Agujas · frente", "lado", "espalda", "3/4"], 4, titulo="El golem de la pista · vistas"), "06_golem_vistas", 2000)
    guardar(rotulo(Image.open(f"{R}/paco_heroe.png"), "Paco Bocina", "cuervo comentarista: exagerado y teatral, narra cada choque como una final · 94 partes · 32 clips"), "07_paco_heroe", 1200)
    guardar(rotulo(Image.open(f"{R}/tomasa_heroe.png"), "Tomasa Remaches", "veterana guardavías y mecánica: seca, práctica y tierna en el fondo · 104 partes · 33 clips"), "08_tomasa_heroe", 1200)
    vistas = [f"{V}/paco_bocina_{k}.png" for k in ("frente", "lado", "espalda", "34")] + [f"{V}/tomasa_remaches_{k}.png" for k in ("frente", "lado", "espalda", "34")]
    guardar(hoja(vistas, ["Paco · frente", "lado", "espalda", "3/4", "Tomasa · frente", "lado", "espalda", "3/4"], 4, titulo="Personajes · vistas"), "09_personajes_vistas", 2000)
    guardar(rotulo(Image.open(f"{R}/alineacion.png"), "El reparto en la pista", "Paco Bocina · Don Agujas · Tomasa Remaches"), "10_reparto")
    guardar(rotulo(Image.open(f"{R}/juego_podio.png"), "Podio", "el ganador en el cajón dorado · Paco lo grita por el megáfono · Tomasa lo celebra"), "11_podio")

def ui():
    M = f"{B}/ui/mockups"
    esc = ["01_menu", "02_reglas", "03_cuenta", "04_hud", "05_hud_dorado", "06_hud_choque", "07_eliminado", "08_resultados"]
    et = ["Menú y cola (2–4 + autómatas)", "Cómo se juega", "Cuenta 3-2-1", "HUD", "HUD · giro dorado", "HUD · choque", "Eliminado (espectador)", "Resultados"]
    guardar(hoja([f"{M}/{n}.png" for n in esc], et, 2, fondo=(60, 48, 40), alto=540), "12_ui_escritorio", 1800)
    mov = ["09_movil_menu", "10_movil_reglas", "11_movil_cuenta", "12_movil_hud", "13_movil_hud_dorado", "14_movil_hud_choque", "15_movil_eliminado", "16_movil_resultados"]
    guardar(hoja([f"{M}/{n}.png" for n in mov], ["Móvil · " + e for e in et], 2, fondo=(60, 48, 40), alto=440), "13_ui_movil", 1800)
    guardar(Image.open(f"{M}/05_hud_dorado.png"), "14_ui_hud_escritorio", 1920)
    im = Image.open(f"{M}/12_movil_hud.png").convert("RGBA"); W, H = im.size
    ov = Image.new("RGBA", im.size); d = ImageDraw.Draw(ov)
    d.line((W/2, 300, W/2, H - 420), fill=(140, 230, 160, 200), width=4)
    d.text((W/2 - 520, H/2 - 160), "toca aquí = girar a la izquierda", font=f(30), fill=(140, 230, 160, 255))
    d.text((W/2 + 40, H/2 - 160), "toca aquí = girar a la derecha", font=f(30), fill=(140, 230, 160, 255))
    for x0 in (0, W-680): d.rectangle((x0+8, H-400, x0+672, H-8), outline=(140, 230, 160, 230), width=5)
    d.text((40, H-390), "esquina libre", font=f(30), fill=(140, 230, 160, 255)); d.text((W-640, H-390), "esquina libre", font=f(30), fill=(140, 230, 160, 255))
    guardar(Image.alpha_composite(im, ov), "15_ui_hud_movil", 2376)

def _tinte(im, col):
    a = im.getchannel("A"); out = Image.new("RGBA", im.size, col+(0,)); out.putalpha(a); return out
def demo_vfx():
    """Simulación 2D (no es un render del motor): efectos de VFXDuelo pegados sobre la cámara de juego."""
    V = f"{B}/vfx/png"; base = Image.open(f"{B}/personajes/render/juego_escritorio.png").convert("RGBA")
    def T(n): return Image.open(f"{V}/{n}.png").convert("RGBA")
    def pegar(im, cx, cy, w, h=None, alfa=1.0, rot=0):
        im = im.resize((int(w), int(h or w)), Image.LANCZOS)
        if rot: im = im.rotate(rot, expand=True, resample=Image.BICUBIC)
        if alfa < 1: im.putalpha(im.getchannel("A").point(lambda v: int(v*alfa)))
        base.alpha_composite(im, (int(cx-im.width/2), int(cy-im.height/2)))
    def aditivo(im, cx, cy, w, h=None, k=1.0):
        im = im.resize((int(w), int(h or w)), Image.LANCZOS); x0, y0 = int(cx-im.width/2), int(cy-im.height/2)
        reg = base.crop((x0, y0, x0+im.width, y0+im.height)).convert("RGB")
        a = np.asarray(im, float); r = np.asarray(reg, float)
        base.paste(Image.fromarray(np.clip(r + a[..., :3]*(a[..., 3:4]/255)*k, 0, 255).astype("uint8")), (x0, y0))
    # onda de tempo sobre la pista (aplanada por la perspectiva)
    aditivo(_tinte(T("onda"), (255, 226, 160)), 960, 520, 1100, 640, 0.45)
    # giro dorado en la cabeza azul: aro con flechas + chispas + resplandor
    hx_, hy = 1018, 580
    aditivo(_tinte(T("brillo"), (255, 200, 110)), hx_, hy, 200, 160, 0.8)
    aditivo(_tinte(T("anillo_giro"), (255, 216, 140)), hx_, hy, 190, 120, 1.0)
    for dx, dy, s in ((-50, -40, 46), (44, -60, 38), (8, -96, 30), (-28, -80, 24)): aditivo(_tinte(T("chispa"), (255, 240, 200)), hx_+dx, hy+dy, s, s, 1.0)
    # tramo dorado (último tramo de la línea azul brillando)
    for t in np.linspace(0, 1, 18): aditivo(_tinte(T("brillo"), (255, 214, 120)), 1018 + t*150, 580, 40, 40, 0.5)
    # nota cogida por la línea verde: destello + estrellas
    nx, ny = 1229, 685
    aditivo(_tinte(T("brillo"), (255, 210, 120)), nx, ny - 10, 170, 170, 0.9)
    for dx, dy in ((-40, -60), (30, -80), (-10, -110), (50, -40), (-60, -20)): pegar(_tinte(T("estrella"), (255, 214, 120)), nx+dx, ny+dy, 28, 28)
    # choque de la línea morada: estallido + astillas + humo
    cx, cy = 902, 432
    aditivo(_tinte(T("brillo"), (255, 120, 60)), cx, cy, 240, 200, 0.9)
    aditivo(_tinte(T("chispa"), (255, 150, 90)), cx, cy, 280, 280, 1.2)
    pegar(_tinte(T("humo"), (184, 164, 142)), cx - 30, cy - 50, 260, 170, 0.55)
    rnd = random.Random(3)
    for _ in range(12): pegar(_tinte(T("astilla"), (176, 128, 80)), cx + rnd.uniform(-120, 120), cy + rnd.uniform(-110, 40), 46, 46, 1.0, rnd.uniform(0, 360))
    # confeti de victoria
    cf = T("confeti"); rnd = random.Random(4)
    for _ in range(70):
        i = rnd.randrange(16); celda = cf.crop(((i % 4)*128, (i//4)*128, (i % 4)*128+128, (i//4)*128+128))
        pegar(celda, rnd.uniform(150, 1770), rnd.uniform(30, 260), rnd.uniform(26, 44), None, 1.0, rnd.uniform(0, 360))
    base = base.convert("RGB"); base.save(f"{B}/vfx/_demo_efectos.png"); return base

def vfx():
    hojaT = Image.open(f"{B}/vfx/_hoja_texturas.png").convert("RGBA"); demo = demo_vfx().convert("RGBA")
    W = 1600; t1 = hojaT.resize((W, round(hojaT.height*W/hojaT.width))); d2 = demo.resize((W, round(demo.height*W/demo.width)))
    S = Image.new("RGBA", (W, 90+t1.height+60+d2.height+20), FONDO+(255,)); d = ImageDraw.Draw(S)
    d.text((24, 22), "VFX · texturas de las líneas y partículas (sin texto)", font=f(34), fill=CREMA)
    S.alpha_composite(t1, (0, 90)); y = 90+t1.height+10
    d.text((24, y+8), "Simulación 2D sobre la cámara de juego: giro dorado, tramo dorado, nota cogida, choque, onda de tempo y confeti", font=f(24), fill=CREMA)
    S.alpha_composite(d2, (0, y+50)); guardar(S, "16_vfx_hoja")

def zips():
    exc = lambda r: os.path.basename(r).startswith(("juego_", "reparto_zona"))     # fondos de maqueta: quedan en la caja (salen en las maquetas)
    grupos = [("duelo_1_zona", ["zona", "_gen/zona_duelo.py", "_gen/render_zona.py", "_gen/render_escena.py", "_gen/escenas.py", "_gen/trazas.py"]),
              ("duelo_2_personajes", ["personajes", "_gen/golem_guardagujas.py", "_gen/clips_golem_duelo.py", "_gen/personajes.py", "_gen/clips_personajes.py",
                                      "_gen/lua_datos.py", "_gen/render_personajes.py", "_gen/vista_rapida.py"]),
              ("duelo_3_sonidos", ["sonidos", "_gen/sonidos_duelo.py", "_gen/lua_sonidos.py"]),
              ("duelo_4_ui", ["ui/png", "ui/png_index.json", "ui/DueloUIConfig.lua", "ui/DISENO_ui.md", "_gen/ui_piezas.py", "_gen/ui_mockups.py"]),
              ("duelo_5_ui_maquetas", ["ui/mockups"]),
              ("duelo_6_vfx_codigo", ["vfx", "codigo", "_gen/vfx_png.py", "_gen/previews.py"])]
    extra = {"duelo_6_vfx_codigo": [(f"{B}/../1-tambor/codigo/RitmoCore.lua", "1-tambor/codigo/RitmoCore.lua"), (f"{B}/../_scripts/comun_entrega.py", "_scripts/comun_entrega.py")]}
    return empaquetar(B, "3-duelo", grupos, comunes=["IMPLEMENTACION.md"], extra=extra, excluir=exc)

if __name__ == "__main__":
    for q in sys.argv[1:] or ["zona", "personajes", "ui", "vfx", "zips"]: globals()[q]()
