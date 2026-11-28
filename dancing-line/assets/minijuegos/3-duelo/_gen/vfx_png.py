# Texturas de partículas / líneas del Duelo de Líneas (sin texto). Blancas = se tiñen con Color.
# Reutiliza el generador de la Comba (chispa, brillo, onda, estrella, haz, polvo->humo) y añade las propias del duelo.
import os, json, math, random, shutil, tempfile
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
B = "/workspace/mixing-line-v5/minijuegos-ritmo/3-duelo/vfx"; O = f"{B}/png"; os.makedirs(O, exist_ok=True)
tmp = tempfile.mkdtemp(); os.makedirs(f"{tmp}/png")
src = open("/workspace/mixing-line-v5/minijuegos-ritmo/2-comba/_gen/vfx_png.py").read().split("# hoja de muestra")[0]
src = src.replace('B = "/workspace/mixing-line-v5/minijuegos-ritmo/2-comba/vfx"', f'B = "{tmp}"')
G = {}; exec(src, G)
IDX = {}
def guardar(n, im, uso, flip=None, tinte=True, modo=None):
    im.save(f"{O}/{n}.png", optimize=True); IDX[n] = dict(archivo=f"png/{n}.png", w=im.width, h=im.height, uso=uso, flipbook=flip, blanco=tinte, modo=modo)
de_alfa, radial, hx = G["de_alfa"], G["radial"], G["hx"]
S = 256
for a, b, uso in (("chispa", "chispa", "Destello de 4 puntas (giro dorado, choque)."), ("brillo", "brillo", "Resplandor suave (nota cogida, golem)."),
                  ("onda", "onda", "Onda expansiva fina sobre la pista (sube el tempo)."), ("estrella", "estrella", "Estrella de 5 puntas (nota dorada, podio)."),
                  ("haz", "haz", "Haz de luz de las puertas de salida (Beam, TextureMode Stretch)."), ("polvo", "humo", "Humo / polvo del choque.")):
    im = Image.open(f"{tmp}/png/{a}.png"); guardar(b, im, uso, modo=G["IDX"][a].get("modo"))
shutil.rmtree(tmp)

# --- tramo de línea (Tile a lo largo): marquetería con filete claro en los bordes y juntas cada casilla
W, H = 256, 64; y, x = np.mgrid[0:H, 0:W].astype(float)
v = np.abs(y - H/2)/(H/2)
borde = np.clip((v - 0.72)/0.2, 0, 1)
junta = np.exp(-((x % 128) - 2)**2/6) + np.exp(-((x % 128) - 126)**2/6)
lum = 0.86 + 0.14*(1 - v) - 0.25*borde - 0.25*np.clip(junta, 0, 1)
im = np.dstack([np.clip(lum*255, 0, 255)]*3 + [np.full((H, W), 255.0)]).astype(np.uint8)
guardar("tramo", Image.fromarray(im, "RGBA"), "Textura de los tramos de línea (Texture/SurfaceAppearance o Decal arriba; blanca: se tiñe con el color del hueco o la skin).")
lum2 = 0.9 + 0.1*np.sin(x/W*2*math.pi*4)**2 - 0.2*borde
oro = np.array(hx("#FFE2A0"), float)
im = np.dstack([np.clip(lum2[..., None]*oro, 0, 255), np.full((H, W), 255.0)]).astype(np.uint8)
guardar("tramo_dorado", Image.fromarray(im, "RGBA"), "Tramo DORADO (giro a tiempo): latón brillante con vetas. Color propio (Material Neon detrás).", tinte=False)
# --- estela de la cabeza (Trail)
W, H = 256, 64; y, x = np.mgrid[0:H, 0:W].astype(float); u = x/W; vv = np.abs(y - H/2)/(H/2)
a = (1 - u)**1.6*np.clip(1 - vv, 0, 1)**0.7
guardar("estela_linea", de_alfa(a), "Estela corta de la cabeza (Trail, Lifetime 0.35). Se tiñe con el color del hueco.", modo="Trail")
# --- emblemas de cabeza (Decal arriba de la cabeza: forma blanca con borde oscuro)
C = 512
formas = {"rombo": [(256, 40), (472, 256), (256, 472), (40, 256)], "triangulo": [(256, 44), (470, 440), (42, 440)], "cuadrado": None, "circulo": None}
for n, pts in formas.items():
    im = Image.new("RGBA", (C, C)); d = ImageDraw.Draw(im)
    for col, enc in (((40, 28, 20, 255), 0), ((255, 255, 255, 255), 30)):
        if n == "circulo": d.ellipse((50 + enc, 50 + enc, 462 - enc, 462 - enc), fill=col)
        elif n == "cuadrado": d.rounded_rectangle((70 + enc, 70 + enc, 442 - enc, 442 - enc), radius=40, fill=col)
        else:
            cx, cy = 256, (256 if n == "rombo" else 300)
            q = [(cx + (px - cx)*(1 - enc/220), cy + (py - cy)*(1 - enc/220)) for px, py in pts]; d.polygon(q, fill=col)
    guardar(f"cabeza_{n}", im.resize((S, S), Image.LANCZOS), f"Emblema '{n}' en la cara superior de la cabeza de la línea (Decal Top). Accesibilidad: forma + color.", tinte=False)
# --- nota dorada (BillboardGui sobre la nota de la pista): corchea de latón en un disco
C = 512; im = Image.new("RGBA", (C, C)); d = ImageDraw.Draw(im)
d.ellipse((40, 40, 472, 472), fill=(150, 104, 40, 255)); d.ellipse((60, 60, 452, 452), fill=(255, 214, 122, 255)); d.ellipse((90, 90, 422, 422), fill=(232, 182, 84, 255))
d.ellipse((150, 300, 270, 390), fill=(90, 56, 20, 255)); d.rectangle((246, 130, 274, 350), fill=(90, 56, 20, 255)); d.polygon([(274, 130), (370, 190), (370, 230), (274, 180)], fill=(90, 56, 20, 255))
hl = Image.new("L", (C, C), 0); ImageDraw.Draw(hl).ellipse((120, 100, 240, 190), fill=150); hl = hl.filter(ImageFilter.GaussianBlur(20))
im.alpha_composite(Image.merge("RGBA", (Image.new("L", (C, C), 255),)*3 + (hl,)))
guardar("nota_dorada", im.resize((S, S), Image.LANCZOS), "Nota dorada de la pista (BillboardGui sobre el disco de Neon). Color propio.", tinte=False)
# --- anillo de giro: aro con 4 flechas tangentes (giro dorado)
a, t = radial(S, lambda r: np.exp(-((r - 0.68)/0.05)**2))
y, x = np.mgrid[0:S, 0:S].astype(float); fl = np.zeros_like(a)
for k in range(4):
    ang = k*math.pi/2 + math.pi/4; cx, cy = S/2 + 0.68*S/2*math.cos(ang), S/2 + 0.68*S/2*math.sin(ang)
    tx, ty = -math.sin(ang), math.cos(ang); dx, dy = x - cx, y - cy
    along = dx*tx + dy*ty; perp = dx*math.cos(ang) + dy*math.sin(ang)
    fl = np.maximum(fl, np.clip(1 - np.abs(perp)/(14 - 0.9*np.clip(along, 0, 14)), 0, 1)*((along > 0) & (along < 16)))
guardar("anillo_giro", de_alfa(np.clip(a + fl, 0, 1)), "Aro con 4 flechas que gira en el giro DORADO (plano de la pista, VelocityPerpendicular).")
# --- astilla (trocitos de marquetería del choque)
C = 128; im = Image.new("L", (C, C), 0); d = ImageDraw.Draw(im); d.polygon([(20, 70), (100, 40), (110, 56), (30, 88)], fill=255)
guardar("astilla", Image.merge("RGBA", (Image.new("L", im.size, 255),)*3 + (im.filter(ImageFilter.GaussianBlur(1)),)), "Astilla de madera (choque). Se tiñe nogal.")
# --- confeti 4x4 con los colores de los 4 huecos + latón y emblemas
MARCA = ["#B04A3C", "#4F7CA6", "#6E9447", "#8A5A9C", "#DEB260", "#EFE3C8"]
rnd = random.Random(11); C = 128; hoja = Image.new("RGBA", (C*4, C*4))
for i in range(16):
    big = Image.new("RGBA", (C*2, C*2)); d = ImageDraw.Draw(big); col = hx(MARCA[i % len(MARCA)]); k = i % 4
    sombra = tuple(int(v*0.72) for v in col)
    if k == 0: d.rectangle((70, 100, 186, 156), fill=col); d.rectangle((70, 140, 186, 156), fill=sombra)
    elif k == 1: d.ellipse((78, 78, 178, 178), fill=col); d.chord((78, 78, 178, 178), 20, 160, fill=sombra)
    elif k == 2: d.polygon([(128, 60), (196, 186), (60, 186)], fill=col); d.polygon([(128, 150), (196, 186), (60, 186)], fill=sombra)
    else: d.polygon([(128, 56), (200, 128), (128, 200), (56, 128)], fill=col); d.polygon([(128, 128), (200, 128), (128, 200)], fill=sombra)
    big = big.rotate(rnd.uniform(0, 360), resample=Image.BICUBIC).resize((C, C), Image.LANCZOS)
    hoja.alpha_composite(big, ((i % 4)*C, (i//4)*C))
guardar("confeti", hoja, "Confeti con los colores de los 4 huecos, latón y rombos: flipbook 4x4 (Grid4x4, Random). Color propio.", flip="Grid4x4", tinte=False)
json.dump(IDX, open(f"{B}/png_index.json", "w"), ensure_ascii=False, indent=1)

cell = 300; ks = list(IDX); cols = 6; rows = math.ceil(len(ks)/cols)
sheet = Image.new("RGB", (cols*cell, rows*cell), (34, 24, 18)); d = ImageDraw.Draw(sheet)
TINTES = dict(chispa="#FFE2A0", anillo_giro="#FFD38A", onda="#FFF0D0", brillo="#FFC870", humo="#B8A48E", haz="#FFE6B8", estrella="#DEB260",
              estela_linea="#4F7CA6", tramo="#6E9447", astilla="#A0744A")
f = ImageFont.truetype("/usr/share/fonts/truetype/sand-box/google/Nunito/Nunito-VariableFont_wght.ttf", 20)
for i, k in enumerate(ks):
    im = Image.open(f"{O}/{k}.png").convert("RGBA")
    if k in TINTES:
        c = hx(TINTES[k]); arr = np.asarray(im).astype(float); arr[..., :3] = arr[..., :3]/255*np.array(c); im = Image.fromarray(arr.astype(np.uint8), "RGBA")
    im.thumbnail((cell-40, cell-60)); x, y = (i % cols)*cell, (i//cols)*cell
    sheet.paste(im, (x+(cell-im.width)//2, y+14+(cell-60-im.height)//2), im)
    d.text((x+cell/2, y+cell-26), k, fill=(239, 227, 200), font=f, anchor="mm")
sheet.save(f"{B}/_hoja_texturas.png"); print(len(IDX), "texturas")
