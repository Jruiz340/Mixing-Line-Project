# Vistas previas JPG para móvil + hoja de VFX + zips de entrega.
import os, json, math, zipfile, sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter
B = "/workspace/mixing-line-v5/minijuegos-ritmo/2-comba"; P = f"{B}/previews"; os.makedirs(P, exist_ok=True)
FN = "/usr/share/fonts/truetype/sand-box/google/Nunito/Nunito-VariableFont_wght.ttf"
def f(s): 
    ft = ImageFont.truetype(FN, s)
    try: ft.set_variation_by_name("Bold")
    except Exception: pass
    return ft
CREMA, TINTA, FONDO = (239, 227, 200), (58, 40, 27), (34, 24, 18)
def guardar(im, n, ancho=1600):
    im = im.convert("RGB")
    if im.width > ancho: im = im.resize((ancho, round(im.height*ancho/im.width)), Image.LANCZOS)
    im.save(f"{P}/{n}.jpg", quality=86, optimize=True, progressive=True); print(n, im.size)
def rotulo(im, t, sub=None):
    d = ImageDraw.Draw(im); h = 64 if sub else 52
    ov = Image.new("RGBA", im.size); ImageDraw.Draw(ov).rectangle((0, im.height-h-20, im.width, im.height), fill=(20, 14, 10, 170))
    im = Image.alpha_composite(im.convert("RGBA"), ov); d = ImageDraw.Draw(im)
    d.text((24, im.height-h-8), t, font=f(30), fill=CREMA)
    if sub: d.text((24, im.height-34), sub, font=f(20), fill=(210, 196, 170))
    return im
def hoja(rutas, etiquetas, cols, fondo=(150, 138, 124), alto=900, titulo=None):
    ims = [Image.open(r).convert("RGBA") for r in rutas]
    ims = [i.resize((round(i.width*alto/i.height), alto), Image.LANCZOS) for i in ims]
    filas = [ims[i:i+cols] for i in range(0, len(ims), cols)]
    W = max(sum(i.width for i in fl) for fl in filas); T = 70 if titulo else 0
    S = Image.new("RGBA", (W, T+len(filas)*(alto+50)), fondo+(255,)); d = ImageDraw.Draw(S)
    if titulo: d.text((24, 16), titulo, font=f(36), fill=TINTA)
    k = 0
    for r, fl in enumerate(filas):
        x = (W-sum(i.width for i in fl))//2
        for i in fl:
            S.alpha_composite(i, (x, T+r*(alto+50))); d.text((x+i.width//2, T+r*(alto+50)+alto+24), etiquetas[k], font=f(26), fill=(TINTA if sum(fondo) > 300 else CREMA), anchor="mm"); x += i.width; k += 1
    return S

def zona():
    R = f"{B}/zona/render"
    guardar(rotulo(Image.open(f"{R}/zona_heroe.png"), "La Comba de los Golems · zona (44×44 studs)", "491 partes · 10 luces · tarima Ø36, círculo de salto Ø16, dos pedestales, marcador de supervivientes"), "01_zona_heroe")
    guardar(rotulo(Image.open(f"{R}/zona_detalle.png"), "Detalle: campana, marcador y rincón de la árbitra", "campana de latón para cada eliminado · 12 lámparas de supervivientes · récord en la placa"), "02_zona_detalle")
    guardar(rotulo(Image.open(f"{R}/zona_frente.png"), "Entrada desde la plaza", "alfombra de cola con 12 marcas (pisarla = apuntarse) · poste indicador · farolas"), "03_zona_frente")
    Z = json.load(open(f"{B}/zona/zona_comba.json")); im = Image.open(f"{R}/zona_plano.png").convert("RGBA"); W = im.width
    d = ImageDraw.Draw(im); col = {"Punto": (255, 214, 120), "Camara": (150, 210, 255), "VFX": (255, 140, 110), "UI": (200, 255, 180), "Cuerda": (255, 240, 200)}
    for a in Z["anclas"]:
        x, y = (a["pos"][0]/46+0.5)*W, (a["pos"][2]/46+0.5)*W
        if not (0 <= x <= W and 0 <= y <= W): continue
        c = next((v for k, v in col.items() if a["name"].startswith(k)), (255, 255, 255))
        d.ellipse((x-6, y-6, x+6, y+6), fill=c, outline=(0, 0, 0), width=2)
        n = a["name"]
        if n.startswith("PuntoSalto_") and n not in ("PuntoSalto_01", "PuntoSalto_12"): continue
        if n.startswith("PuntoCola_") and n not in ("PuntoCola_01",): continue
        if n in ("Camara_Juego_Movil", "VFX_Confeti_R", "Camara_Victoria_2", "Cuerda_Centro"): continue
        d.text((x+9, y-10), n, font=f(16), fill=c, stroke_width=3, stroke_fill=(0, 0, 0))
    guardar(rotulo(im, "Plano y anclas", "amarillo = puntos (salto, cola, golems, NPC) · azul = cámaras · rojo = VFX · crema = cuerda"), "04_zona_plano")

def personajes():
    R = f"{B}/personajes/render"; V = f"{R}/vistas"
    guardar(rotulo(Image.open(f"{R}/molinete_heroe.png"), "Golem Cabrestante · «Tío Molinete»", "bonachón, forzudo y despistado: se ríe de todo y anima al que tropieza · 117 partes · 38 clips"), "05_molinete_heroe")
    guardar(rotulo(Image.open(f"{R}/badajo_heroe.png"), "Golem Campanario · «Doña Badajo»", "estirada, perfeccionista y teatral: adora los silencios y los amagos · 109 partes · 38 clips"), "06_badajo_heroe", 1200)
    vistas = [f"{V}/golem_cabrestante_{k}.png" for k in ("frente", "lado", "espalda", "34")] + [f"{V}/golem_campanario_{k}.png" for k in ("frente", "lado", "espalda", "34")]
    guardar(hoja(vistas, ["Molinete · frente", "lado", "espalda", "3/4", "Badajo · frente", "lado", "espalda", "3/4"], 4, titulo="Los golems de la cuerda · vistas"), "07_golems_vistas", 2000)
    guardar(rotulo(Image.open(f"{R}/pita_heroe.png"), "Doña Pita Cuentasaltos", "liebre árbitra y cronometradora: rápida, rigurosa y justa · 94 partes · 36 clips"), "08_pita_heroe", 1200)
    guardar(rotulo(Image.open(f"{R}/tito_heroe.png"), "Tito Cordel", "cordelero y animador: eléctrico, todo es «¡histórico!» · 94 partes · 36 clips"), "09_tito_heroe", 1200)
    vistas = [f"{V}/pita_cuentasaltos_{k}.png" for k in ("frente", "lado", "espalda", "34")] + [f"{V}/tito_cordel_{k}.png" for k in ("frente", "lado", "espalda", "34")]
    guardar(hoja(vistas, ["Pita · frente", "lado", "espalda", "3/4", "Tito · frente", "lado", "espalda", "3/4"], 4, titulo="Personajes · vistas"), "10_personajes_vistas", 2000)
    guardar(rotulo(Image.open(f"{R}/alineacion.png"), "El reparto en la tarima", "Tío Molinete · Doña Pita · Tito Cordel · Doña Badajo"), "11_reparto")
    guardar(rotulo(Image.open(f"{R}/reparto_zona.png"), "En su sitio durante la ronda", "los golems baten la cuerda desde sus pedestales · Pita junto a la campana · Tito anima desde el fondo"), "12_reparto_zona")

def ui():
    M = f"{B}/ui/mockups"
    esc = ["01_menu", "02_reglas", "03_cuenta", "04_hud", "05_hud_silencio", "06_hud_doble", "07_eliminado", "08_resultados"]
    et = ["Menú y cola (1–12)", "Cómo se juega", "Cuenta 3-2-1", "HUD", "HUD · ¡silencio!", "HUD · doble tiempo", "Eliminado (espectador)", "Resultados"]
    guardar(hoja([f"{M}/{n}.png" for n in esc], et, 2, fondo=(60, 48, 40), alto=540), "13_ui_escritorio", 1800)
    mov = ["09_movil_menu", "10_movil_reglas", "11_movil_cuenta", "12_movil_hud", "13_movil_hud_silencio", "14_movil_hud_doble", "15_movil_eliminado", "16_movil_resultados"]
    guardar(hoja([f"{M}/{n}.png" for n in mov], ["Móvil · " + e for e in et], 2, fondo=(60, 48, 40), alto=440), "14_ui_movil", 1800)
    guardar(Image.open(f"{M}/05_hud_silencio.png"), "15_ui_hud_escritorio", 1920)
    # móvil con las zonas libres de los controles nativos marcadas (sólo en la vista previa)
    im = Image.open(f"{M}/12_movil_hud.png").convert("RGBA"); W, H = im.size
    ov = Image.new("RGBA", im.size); d = ImageDraw.Draw(ov)
    for x0 in (0, W-680):
        d.rectangle((x0+8, H-400, x0+672, H-8), outline=(140, 230, 160, 230), width=5)
    d.text((40, H-390), "joystick (libre)", font=f(30), fill=(140, 230, 160, 255))
    d.text((W-640, H-390), "botón de salto nativo (libre)", font=f(30), fill=(140, 230, 160, 255))
    guardar(Image.alpha_composite(im, ov), "16_ui_hud_movil", 2376)

def _tinte(im, col):
    a = im.getchannel("A"); out = Image.new("RGBA", im.size, col+(0,)); out.putalpha(a); return out
def demo_vfx():
    """Simulación 2D (no es un render del motor): efectos de VFXComba pegados sobre la cámara de juego."""
    V = f"{B}/vfx/png"; base = Image.open(f"{B}/personajes/render/juego_escritorio.png").convert("RGBA")
    def T(n): return Image.open(f"{V}/{n}.png").convert("RGBA")
    def pegar(im, cx, cy, w, h=None, alfa=1.0, rot=0):
        im = im.resize((int(w), int(h or w)), Image.LANCZOS)
        if rot: im = im.rotate(rot, expand=True, resample=Image.BICUBIC)
        if alfa < 1: im.putalpha(im.getchannel("A").point(lambda v: int(v*alfa)))
        base.alpha_composite(im, (int(cx-im.width/2), int(cy-im.height/2)))
    def aditivo(im, cx, cy, w, h=None, k=1.0):
        im = im.resize((int(w), int(h or w)), Image.LANCZOS)
        x0, y0 = int(cx-im.width/2), int(cy-im.height/2)
        reg = base.crop((x0, y0, x0+im.width, y0+im.height)).convert("RGB")
        import numpy as np
        a = np.asarray(im, float); r = np.asarray(reg, float)
        r = np.clip(r + a[..., :3]*(a[..., 3:4]/255)*k, 0, 255).astype("uint8")
        base.paste(Image.fromarray(r), (x0, y0))
    # halo dorado de la cuerda a lo largo del arco (aprox. del render)
    import numpy as np
    halo = _tinte(T("mota"), (255, 210, 122))
    for t in np.linspace(0, 1, 60):
        x = 420 + t*(1580-420); y = 400 + 260*(1-((t-0.5)/0.5)**2) + (t-0.5)*(-60)
        aditivo(halo, x, y, 46, 46, 0.35)
    # estela 'whoosh' bajo la cuerda
    est = _tinte(T("estela_cuerda"), (255, 230, 184)).rotate(90, expand=True)
    aditivo(est.resize((520, 240)), 990, 610, 520, 240, 0.55)
    # salto perfecto: aro dorado (aplanado por la perspectiva) + chispas, a los pies del saltador verde
    aditivo(_tinte(T("anillo_perfecto"), (255, 216, 140)), 1085, 640, 230, 80, 1.0)
    for dx, dy, s in ((-60, -40, 50), (50, -70, 40), (10, -110, 34), (-30, -90, 26)):
        aditivo(_tinte(T("chispa"), (255, 240, 200)), 1085+dx, 600+dy, s, s, 1.0)
    # tiza donde la cuerda golpea la tarima
    tz = T("tiza").crop((0, 0, 256, 256))
    for dx in (-80, 0, 70):
        pegar(_tinte(tz, (244, 239, 228)), 980+dx, 700, 150, 90, 0.55)
    # tropiezo: estallido + aspa roja sobre el saltador rosa
    aditivo(_tinte(T("chispa_tropiezo"), (255, 120, 70)), 1225, 610, 150, 150, 0.9)
    pegar(T("aspa_tropiezo"), 1230, 470, 120, 120, 1.0)
    pegar(_tinte(T("polvo"), (184, 164, 142)), 1225, 650, 180, 90, 0.5)
    # confeti desde los cañones
    cf = T("confeti"); rnd = __import__("random").Random(4)
    for _ in range(70):
        i = rnd.randrange(16); celda = cf.crop(((i % 4)*128, (i//4)*128, (i % 4)*128+128, (i//4)*128+128))
        pegar(celda, rnd.uniform(150, 1770), rnd.uniform(40, 330), rnd.uniform(26, 44), None, 1.0, rnd.uniform(0, 360))
    base = base.convert("RGB")
    base.save(f"{B}/vfx/_demo_efectos.png")
    return base

def vfx():
    hojaT = Image.open(f"{B}/vfx/_hoja_texturas.png").convert("RGBA")
    demo = demo_vfx().convert("RGBA")
    W = 1600; t1 = hojaT.resize((W, round(hojaT.height*W/hojaT.width)))
    d2 = demo.resize((W, round(demo.height*W/demo.width)))
    S = Image.new("RGBA", (W, 90+t1.height+60+d2.height+20), FONDO+(255,)); d = ImageDraw.Draw(S)
    d.text((24, 22), "VFX · texturas de la cuerda y partículas (sin texto)", font=f(34), fill=CREMA)
    S.alpha_composite(t1, (0, 90))
    y = 90+t1.height+10
    d.text((24, y+8), "Simulación 2D sobre la cámara de juego: halo y estela de la cuerda, salto perfecto, tiza, tropiezo y confeti", font=f(24), fill=CREMA)
    S.alpha_composite(d2, (0, y+50))
    guardar(S, "17_vfx_hoja")

def zips():
    E = f"{B}/entrega"; os.makedirs(E, exist_ok=True)
    grupos = {
        "comba_1_zona.zip": ["zona", "_gen/zona_comba.py", "_gen/render_zona.py", "_gen/render_escena.py", "_gen/escenas.py"],
        "comba_2_personajes.zip": ["personajes", "_gen/golems_comba.py", "_gen/clips_golems_comba.py", "_gen/personajes.py", "_gen/clips_personajes.py",
                                   "_gen/lua_datos.py", "_gen/render_personajes.py", "_gen/vista_rapida.py"],
        "comba_5_sonidos.zip": ["sonidos", "_gen/sonidos_comba.py", "_gen/lua_sonidos.py"],
        "comba_3_ui.zip": ["ui/png", "ui/png_index.json", "ui/CombaUIConfig.lua", "ui/DISENO_ui.md", "_gen/ui_piezas.py", "_gen/ui_mockups.py"],
        "comba_3b_ui_mockups_escritorio.zip": [f"ui/mockups/{n}" for n in sorted(os.listdir(f"{B}/ui/mockups")) if n[:2] <= "08"],
        "comba_3c_ui_mockups_movil.zip": [f"ui/mockups/{n}" for n in sorted(os.listdir(f"{B}/ui/mockups")) if n[:2] > "08"],
        "comba_4_vfx_codigo.zip": ["vfx", "codigo", "IMPLEMENTACION.md", "_gen/vfx_png.py", "_gen/previews.py"],
    }
    out = {}
    for nz, items in grupos.items():
        ruta = f"{E}/{nz}"
        with zipfile.ZipFile(ruta, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
            for it in items:
                p = f"{B}/{it}"
                if os.path.isfile(p): z.write(p, f"2-comba/{it}"); continue
                for raiz, _, fs in os.walk(p):
                    for fn in fs:
                        if fn.endswith((".pyc",)) or "/_tmp" in raiz or "debug" in fn or fn.startswith("juego_") or "__pycache__" in raiz: continue
                        if fn.endswith(".wav"): continue          # se entregan los .ogg (los .wav quedan en la caja)
                        full = os.path.join(raiz, fn); z.write(full, "2-comba/" + os.path.relpath(full, B))
            z.write(f"{B}/IMPLEMENTACION.md", "2-comba/IMPLEMENTACION.md") if nz != "comba_4_vfx_codigo.zip" else None
        if nz == "comba_4_vfx_codigo.zip":   # el núcleo común (el MISMO archivo del Tambor, en su ruta) para que las pruebas corran
            with zipfile.ZipFile(ruta, "a", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
                z.write(f"{B}/../1-tambor/codigo/RitmoCore.lua", "1-tambor/codigo/RitmoCore.lua")
        mb = os.path.getsize(ruta)/1e6; out[nz] = round(mb, 2); print(nz, f"{mb:.2f} MB")
        assert mb < 25, nz
    return out

if __name__ == "__main__":
    que = sys.argv[1:] or ["zona", "personajes", "ui", "vfx", "zips"]
    for q in que: globals()[q]()
