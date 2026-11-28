# Utilidades comunes de vistas previas JPG y zips de entrega (juegos 3-5).
# Zips: cada uno ESTRICTAMENTE < 18 MB (objetivo 16 MB); si un grupo no cabe se parte en _a, _b, ... por tamaño.
import os, json, zipfile
from PIL import Image, ImageDraw, ImageFont
FN = "/usr/share/fonts/truetype/sand-box/google/Nunito/Nunito-VariableFont_wght.ttf"
def f(s):
    ft = ImageFont.truetype(FN, s)
    try: ft.set_variation_by_name("Bold")
    except Exception: pass
    return ft
CREMA, TINTA, FONDO = (239, 227, 200), (58, 40, 27), (34, 24, 18)
def guardar(P, im, n, ancho=1600):
    os.makedirs(P, exist_ok=True)
    im = im.convert("RGB")
    if im.width > ancho: im = im.resize((ancho, round(im.height*ancho/im.width)), Image.LANCZOS)
    im.save(f"{P}/{n}.jpg", quality=86, optimize=True, progressive=True); print(n, im.size)
def rotulo(im, t, sub=None):
    h = 64 if sub else 52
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
    if titulo: d.text((24, 16), titulo, font=f(36), fill=TINTA if sum(fondo) > 300 else CREMA)
    k = 0
    for r, fl in enumerate(filas):
        x = (W-sum(i.width for i in fl))//2
        for i in fl:
            S.alpha_composite(i, (x, T+r*(alto+50))); d.text((x+i.width//2, T+r*(alto+50)+alto+24), etiquetas[k], font=f(26), fill=(TINTA if sum(fondo) > 300 else CREMA), anchor="mm"); x += i.width; k += 1
    return S
def plano_anclas(im, anclas, escala, saltar=lambda n: False, oculto=lambda n: False):
    """dibuja las anclas sobre el plano ortográfico (escala = studs que cubre el ancho de la imagen)."""
    im = im.convert("RGBA"); W = im.width; d = ImageDraw.Draw(im)
    col = {"Punto": (255, 214, 120), "Inicio": (255, 214, 120), "Camara": (150, 210, 255), "VFX": (255, 140, 110), "UI": (200, 255, 180)}
    for a in anclas:
        x, y = (a["pos"][0]/escala+0.5)*W, (a["pos"][2]/escala+0.5)*W
        if not (0 <= x <= W and 0 <= y <= im.height) or oculto(a["name"]): continue
        c = next((v for k, v in col.items() if a["name"].startswith(k)), (255, 255, 255))
        d.ellipse((x-6, y-6, x+6, y+6), fill=c, outline=(0, 0, 0), width=2)
        if not saltar(a["name"]): d.text((x+9, y-10), a["name"], font=f(16), fill=c, stroke_width=3, stroke_fill=(0, 0, 0))
    return im

EXCLUIR_EXT = (".pyc", ".wav", ".blend1")
def _archivos(B, items, excluir):
    out = []
    for it in items:
        p = f"{B}/{it}"
        if os.path.isfile(p): out.append(it); continue
        for raiz, _, fs in os.walk(p):
            if "/_tmp" in raiz or "__pycache__" in raiz: continue
            for fn in sorted(fs):
                rel = os.path.relpath(os.path.join(raiz, fn), B)
                if fn.endswith(EXCLUIR_EXT) or "debug" in fn or excluir(rel): continue
                out.append(rel)
    return out
def empaquetar(B, carpeta_raiz, grupos, comunes=(), extra=None, objetivo_mb=16.0, limite_mb=18.0, excluir=lambda r: False):
    """grupos: [(nombre_zip_sin_ext, [rutas relativas a B])]. comunes: archivos añadidos a todos (p. ej. IMPLEMENTACION.md).
    extra: {nombre_zip: [(ruta_absoluta, arcname)]}. Devuelve {zip: MB}. Parte un grupo en _a/_b… si supera el objetivo."""
    E = f"{B}/entrega"; os.makedirs(E, exist_ok=True)
    for z in os.listdir(E):
        if z.endswith(".zip"): os.remove(f"{E}/{z}")
    out = {}
    for nombre, items in grupos:
        fs = _archivos(B, items, excluir)
        tam_com = sum(os.path.getsize(f"{B}/{c}") for c in comunes) + sum(os.path.getsize(a) for a, _ in (extra or {}).get(nombre, []))
        partes, act, acum = [], [], tam_com
        for r in fs:
            s = os.path.getsize(f"{B}/{r}")
            if act and acum + s > objetivo_mb*1e6: partes.append(act); act, acum = [], tam_com
            act.append(r); acum += s
        if act: partes.append(act)
        for k, lista in enumerate(partes):
            nz = f"{nombre}.zip" if len(partes) == 1 else f"{nombre}_{'abcdefgh'[k]}.zip"
            ruta = f"{E}/{nz}"
            with zipfile.ZipFile(ruta, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
                for r in lista: z.write(f"{B}/{r}", f"{carpeta_raiz}/{r}")
                for c in comunes: z.write(f"{B}/{c}", f"{carpeta_raiz}/{c}")
                for a, arc in (extra or {}).get(nombre, []): z.write(a, arc)
            mb = os.path.getsize(ruta)/1e6
            with zipfile.ZipFile(ruta) as z:
                assert z.testzip() is None, nz
                n = len(z.namelist())
            assert mb < limite_mb, f"{nz} pesa {mb:.2f} MB"
            out[nz] = (round(mb, 2), n); print(f"{nz}: {mb:.2f} MB · {n} archivos")
    return out
