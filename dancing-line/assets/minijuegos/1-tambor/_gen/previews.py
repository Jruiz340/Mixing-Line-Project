# Vistas previas JPG para móvil + hoja de VFX + zips de entrega.
import os, json, math, zipfile, sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter
B = "/workspace/mixing-line-v5/minijuegos-ritmo/1-tambor"; P = f"{B}/previews"; os.makedirs(P, exist_ok=True)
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
    guardar(rotulo(Image.open(f"{R}/zona_heroe.png"), "El Tambor del Compás · zona (48×48 studs)", "687 partes · 16 luces · tarima, dos tambores PUM/TAC, guirnaldas, bancos y entrada"), "01_zona_heroe")
    guardar(rotulo(Image.open(f"{R}/zona_tambores.png"), "Los dos tambores", "Tambor del Maestro (Ø4.6) y del jugador (Ø3.8, inclinado hacia él)"), "02_zona_tambores")
    guardar(rotulo(Image.open(f"{R}/zona_frente.png"), "Entrada desde la plaza", "cartel, cola con postes y cordón, pad de entrada"), "03_zona_frente")
    # plano con anclas
    Z = json.load(open(f"{B}/zona/zona_tambor.json")); im = Image.open(f"{R}/zona_plano.png").convert("RGBA"); W = im.width
    d = ImageDraw.Draw(im); col = {"Punto": (255, 214, 120), "Camara": (150, 210, 255), "VFX": (255, 140, 110), "UI": (200, 255, 180)}
    for a in Z["anclas"]:
        x, y = (a["pos"][0]/50+0.5)*W, (a["pos"][2]/50+0.5)*W
        if not (0 <= x <= W and 0 <= y <= W): continue
        c = next((v for k, v in col.items() if a["name"].startswith(k)), (255, 255, 255))
        d.ellipse((x-7, y-7, x+7, y+7), fill=c, outline=(0, 0, 0), width=2)
        if not a["name"].startswith(("VFX_TAC", "Camara_Juego_Movil", "PuntoJugador2", "VFX_Confeti_R")):
            d.text((x+10, y-10), a["name"], font=f(17), fill=c, stroke_width=3, stroke_fill=(0, 0, 0))
    guardar(rotulo(im, "Plano y anclas", "amarillo = puntos NPC/jugador · azul = cámaras · rojo = VFX · verde = UI"), "04_zona_plano")

def personajes():
    R = f"{B}/personajes/render"; V = f"{R}/vistas"
    guardar(rotulo(Image.open(f"{R}/golem_heroe.png"), "Golem Metrónomo · «Maese Péndulo»", "maestro de compás puntual y exigente, de humor seco · 126 partes · 41 clips"), "05_golem_heroe")
    guardar(hoja([f"{V}/golem_{k}.png" for k in ("frente", "lado", "espalda", "34")], ["frente", "lado", "espalda", "3/4"], 4, titulo="Golem Metrónomo · vistas"), "06_golem_vistas", 2000)
    guardar(rotulo(Image.open(f"{R}/maestra_heroe.png"), "Maestra Celestina Redobles", "profesora de percusión, exigente y cariñosa · 110 partes · 31 clips"), "07_maestra_heroe", 1200)
    guardar(hoja([f"{V}/maestra_celestina_{k}.png" for k in ("frente", "lado", "espalda", "34")], ["frente", "lado", "espalda", "3/4"], 4, titulo="Maestra Celestina · vistas"), "08_maestra_vistas", 2000)
    guardar(rotulo(Image.open(f"{R}/garzon_heroe.png"), "Don Garzón Altavoz", "garza presentadora, teatral y grandilocuente · 91 partes · 31 clips"), "09_garzon_heroe", 1200)
    guardar(hoja([f"{V}/don_garzon_{k}.png" for k in ("frente", "lado", "espalda", "34")], ["frente", "lado", "espalda", "3/4"], 4, titulo="Don Garzón · vistas"), "10_garzon_vistas", 2000)
    guardar(rotulo(Image.open(f"{R}/alineacion.png"), "El reparto en el escenario", "Maestra Celestina · Golem Metrónomo · Don Garzón"), "11_reparto")
    guardar(rotulo(Image.open(f"{R}/reparto_zona.png"), "En su sitio durante la partida", "golem tras su tambor, Maestra en el atril, Garzón anunciando"), "12_reparto_zona")

def ui():
    M = f"{B}/ui/mockups"
    for n, t in (("01_menu", "Menú"), ("02_reglas", "Cómo se juega"), ("03_cuenta", "Cuenta 3-2-1"), ("04_hud", "HUD"), ("05_hud_fiebre", "HUD en fiebre"), ("06_resultados", "Resultados")):
        pass
    esc = [f"{M}/{n}.png" for n in ("01_menu", "02_reglas", "03_cuenta", "04_hud", "05_hud_fiebre", "06_resultados")]
    guardar(hoja(esc, ["Menú", "Cómo se juega", "Cuenta 3-2-1", "HUD", "HUD en fiebre", "Resultados"], 2, fondo=(60, 48, 40), alto=540, titulo=None), "13_ui_escritorio", 1800)
    mov = [f"{M}/{n}.png" for n in ("07_movil_menu", "08_movil_hud", "09_movil_hud_fiebre", "10_movil_resultados")]
    guardar(hoja(mov, ["Móvil · menú", "Móvil · HUD", "Móvil · fiebre", "Móvil · resultados"], 2, fondo=(60, 48, 40), alto=440), "14_ui_movil", 1800)
    guardar(Image.open(f"{M}/04_hud.png"), "15_ui_hud_escritorio", 1920)
    guardar(Image.open(f"{M}/08_movil_hud.png"), "16_ui_hud_movil", 2376)

def vfx():
    hojaT = Image.open(f"{B}/vfx/_hoja_texturas.png").convert("RGBA")
    demo = Image.open(f"{B}/vfx/_demo_golpe.png").convert("RGBA") if os.path.exists(f"{B}/vfx/_demo_golpe.png") else None
    W = 1600; t1 = hojaT.resize((W, round(hojaT.height*W/hojaT.width)))
    partes = [t1] + ([demo.resize((W, round(demo.height*W/demo.width)))] if demo else [])
    S = Image.new("RGBA", (W, 80+sum(p.height for p in partes)+30), FONDO+(255,)); d = ImageDraw.Draw(S)
    d.text((24, 20), "VFX · texturas de partículas (sin texto) y golpe perfecto de ejemplo", font=f(34), fill=CREMA)
    y = 80
    for p in partes: S.alpha_composite(p, (0, y)); y += p.height + 10
    guardar(S, "17_vfx_hoja")

def zips():
    E = f"{B}/entrega"; os.makedirs(E, exist_ok=True)
    grupos = {
        "tambor_1_zona.zip": ["zona", "_gen/zona.py", "_gen/render_zona.py", "_gen/render_escena.py", "_gen/escenas.py"],
        "tambor_2_personajes.zip": ["personajes", "sonidos", "_gen/golem_metronomo.py", "_gen/clips_metronomo.py", "_gen/personajes.py", "_gen/clips_personajes.py",
                                    "_gen/sonidos_tambor.py", "_gen/lua_datos.py", "_gen/lua_sonidos.py", "_gen/render_personajes.py", "_gen/vista_rapida.py"],
        "tambor_3_ui.zip": ["ui", "_gen/ui_piezas.py", "_gen/ui_mockups.py"],
        "tambor_4_vfx_codigo.zip": ["vfx", "codigo", "IMPLEMENTACION.md", "_gen/vfx_png.py", "_gen/previews.py"],
    }
    out = {}
    for nz, items in grupos.items():
        ruta = f"{E}/{nz}"
        with zipfile.ZipFile(ruta, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
            for it in items:
                p = f"{B}/{it}"
                if os.path.isfile(p): z.write(p, f"1-tambor/{it}"); continue
                for raiz, _, fs in os.walk(p):
                    for fn in fs:
                        if fn.endswith((".pyc",)) or "/_tmp" in raiz or "debug" in fn or fn.startswith("juego_") or "__pycache__" in raiz: continue
                        if fn.endswith(".wav"): continue          # se entregan los .ogg (los .wav quedan en la caja)
                        full = os.path.join(raiz, fn); z.write(full, "1-tambor/" + os.path.relpath(full, B))
            z.write(f"{B}/IMPLEMENTACION.md", "1-tambor/IMPLEMENTACION.md") if nz != "tambor_4_vfx_codigo.zip" else None
        mb = os.path.getsize(ruta)/1e6; out[nz] = round(mb, 2); print(nz, f"{mb:.2f} MB")
        assert mb < 25, nz
    return out

if __name__ == "__main__":
    que = sys.argv[1:] or ["zona", "personajes", "ui", "vfx", "zips"]
    for q in que: globals()[q]()
