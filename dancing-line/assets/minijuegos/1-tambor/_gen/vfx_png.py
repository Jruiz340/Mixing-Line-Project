# Texturas de partículas del Tambor (sin texto). Blancas = se tiñen con Color en el ParticleEmitter; las de confeti llevan los colores de marca.
import os, json, math, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
B = "/workspace/mixing-line-v5/minijuegos-ritmo/1-tambor/vfx"; O = f"{B}/png"
IDX = {}
def guardar(n, im, uso, flip=None, tinte=True):
    im.save(f"{O}/{n}.png", optimize=True); IDX[n] = dict(archivo=f"png/{n}.png", w=im.width, h=im.height, uso=uso, flipbook=flip, blanco=tinte)
def radial(S, f):
    y, x = np.mgrid[0:S, 0:S].astype(float); r = np.hypot(x-S/2+0.5, y-S/2+0.5)/(S/2); return f(r), np.arctan2(y-S/2, x-S/2)
def de_alfa(a, col=(255, 255, 255)):
    a = np.clip(a, 0, 1); im = np.zeros(a.shape+(4,), np.uint8); im[..., :3] = col; im[..., 3] = (a*255).astype(np.uint8); return Image.fromarray(im, "RGBA")

S = 256
# chispa: estrella de 4 puntas con núcleo
r, t = radial(S, lambda r: r)
a = np.clip(1-r*1.2, 0, 1)**3*0.9 + np.exp(-((np.abs(np.cos(t))**0.5)*0+0)*0)*0
rayos = np.maximum(np.exp(-(np.abs(np.sin(t))*r*S/6)**2), np.exp(-(np.abs(np.cos(t))*r*S/6)**2)) * np.clip(1-r, 0, 1)**1.5
guardar("chispa", de_alfa(np.maximum(a, rayos)), "Destello de 4 puntas (aciertos, fiebre, victoria).")
# anillo_golpe: aro suave grueso
a, _ = radial(S, lambda r: np.exp(-((r-0.72)/0.11)**2) + 0.25*np.exp(-((r-0.5)/0.25)**2)*(r < 0.72))
guardar("anillo_golpe", de_alfa(a/a.max()), "Aro de golpe sobre el parche (Orientation = VelocityPerpendicular / plano del parche).")
# onda: aro fino nítido
a, _ = radial(S, lambda r: np.exp(-((r-0.86)/0.035)**2))
guardar("onda", de_alfa(a), "Onda expansiva fina (frase completa, golpe perfecto).")
# anillo roto (fallo): aro con huecos
a, t = radial(S, lambda r: np.exp(-((r-0.7)/0.07)**2))
cortes = (np.sin(t*5+0.6) > -0.35).astype(float)
guardar("anillo_roto", de_alfa(a*cortes), "Aro partido gris para el fallo.")
# brillo / resplandor
a, _ = radial(S, lambda r: np.clip(1-r, 0, 1)**2.2)
guardar("brillo", de_alfa(a), "Resplandor suave genérico (flash de golpe).")
a, _ = radial(S, lambda r: np.clip(1-r, 0, 1)**1.4*0.85 + 0.15*np.clip(1-r, 0, 1)**6)
im = np.zeros((S, S, 4), np.uint8); im[..., 0] = 255; im[..., 1] = (120+90*a**1.5).clip(0, 255).astype(np.uint8); im[..., 2] = (50+150*a**4).astype(np.uint8); im[..., 3] = (a*255).astype(np.uint8)
guardar("brillo_fiebre", Image.fromarray(im, "RGBA"), "Halo cálido de fiebre (detrás del golem y en el medallón). Ya coloreado.", tinte=False)
# polvo y humo (flipbook 2x2 de bocanadas)
def bocanada(seed, S=256, suave=1.0):
    rnd = np.random.default_rng(seed); a = np.zeros((S, S))
    y, x = np.mgrid[0:S, 0:S].astype(float)
    for i in range(14):
        cx, cy = S/2+rnd.normal(0, S*0.12), S/2+rnd.normal(0, S*0.12); rr = S*rnd.uniform(0.12, 0.24)
        a += np.exp(-((x-cx)**2+(y-cy)**2)/(2*rr**2))
    a = a/a.max(); n = np.array(Image.fromarray((rnd.random((10, 10))*255).astype(np.uint8)).resize((S, S), Image.BICUBIC).filter(ImageFilter.GaussianBlur(10)))/255
    return np.clip(a*(0.75+0.5*n)-0.15, 0, 1)**suave
hoja = Image.new("RGBA", (512, 512))
for i in range(4): hoja.paste(de_alfa(bocanada(10+i)*0.9), ((i % 2)*256, (i//2)*256))
guardar("humo", hoja, "Humo/polvo en flipbook 2x2 (FlipbookLayout Grid2x2, OneShot).", flip="Grid2x2")
guardar("polvo", de_alfa(bocanada(3, suave=1.6)*0.8), "Polvo del escenario (fallo, pisadas del golem).")
# haz de foco (Beam): degradado vertical con bordes suaves
W, H = 128, 512
y, x = np.mgrid[0:H, 0:W].astype(float)
a = np.exp(-((x-W/2)/(W*0.32))**2)*(1-y/H)**0.8*np.clip(y/30, 0, 1)
guardar("haz", de_alfa(a*0.8), "Textura del Beam de los focos (TextureMode Stretch).")
# nota (corchea): silueta, sin letras
S2 = 256; im = Image.new("L", (S2*2, S2*2), 0); d = ImageDraw.Draw(im)
d.ellipse((90, 330, 250, 440), fill=255); d.rectangle((222, 80, 250, 390), fill=255)
d.polygon([(250, 80), (380, 150), (380, 230), (250, 170)], fill=255)
im = im.rotate(12, resample=Image.BICUBIC).resize((S2, S2), Image.LANCZOS).filter(ImageFilter.GaussianBlur(0.6))
guardar("nota", Image.merge("RGBA", (Image.new("L", im.size, 255),)*3+(im,)), "Silueta de corchea (frase completa).")
# confeti: flipbook 4x4 con piezas de colores de marca
MARCA = ["#7E2E25", "#DEB260", "#EFE3C8", "#B8734A", "#62261F", "#C99A3E"]
def hx(h): return tuple(int(h[i:i+2], 16) for i in (1, 3, 5))
rnd = random.Random(7); C = 128; hoja = Image.new("RGBA", (C*4, C*4))
for i in range(16):
    big = Image.new("RGBA", (C*2, C*2)); d = ImageDraw.Draw(big); col = hx(MARCA[i % len(MARCA)]); k = i % 4
    sombra = tuple(int(v*0.72) for v in col)
    if k == 0: d.rectangle((70, 100, 186, 156), fill=col); d.rectangle((70, 140, 186, 156), fill=sombra)
    elif k == 1: d.ellipse((78, 78, 178, 178), fill=col); d.chord((78, 78, 178, 178), 20, 160, fill=sombra)
    elif k == 2: d.polygon([(128, 60), (196, 186), (60, 186)], fill=col); d.polygon([(128, 150), (196, 186), (60, 186)], fill=sombra)
    else:
        pts = [(40+j*18, 128+math.sin(j*0.9)*34) for j in range(10)]; d.line(pts, fill=col, width=26, joint="curve"); d.line([(x, y+10) for x, y in pts], fill=sombra, width=8, joint="curve")
    big = big.rotate(rnd.uniform(0, 360), resample=Image.BICUBIC).resize((C, C), Image.LANCZOS)
    hoja.alpha_composite(big, ((i % 4)*C, (i//4)*C))
guardar("confeti", hoja, "Confeti con colores de marca: flipbook 4x4 (FlipbookLayout Grid4x4, Random). Color = blanco.", flip="Grid4x4", tinte=False)
# moneda/estrella de premio: estrella de 5 puntas dorada (victoria)
S3 = 256; im = Image.new("L", (S3*2, S3*2), 0); d = ImageDraw.Draw(im)
pts = [(256+math.cos(math.radians(-90+i*36))*(220 if i % 2 == 0 else 95), 266+math.sin(math.radians(-90+i*36))*(220 if i % 2 == 0 else 95)) for i in range(10)]
d.polygon(pts, fill=255); im = im.resize((S3, S3), Image.LANCZOS)
guardar("estrella", Image.merge("RGBA", (Image.new("L", im.size, 255),)*3+(im,)), "Estrella de 5 puntas (victoria, rango S).")
json.dump(IDX, open(f"{B}/png_index.json", "w"), ensure_ascii=False, indent=1)

# hoja de muestra para la vista previa
cell = 300; ks = list(IDX); cols = 5; rows = math.ceil(len(ks)/cols)
sheet = Image.new("RGB", (cols*cell, rows*cell+0), (34, 24, 18)); d = ImageDraw.Draw(sheet)
TINTES = dict(chispa="#FFE2A0", anillo_golpe="#FFD38A", onda="#FFF0D0", anillo_roto="#9A9088", brillo="#FFC870", humo="#C9B8A4", polvo="#B8A48E", haz="#FFE6B8", nota="#EFE3C8", estrella="#DEB260")
from PIL import ImageFont
f = ImageFont.truetype("/usr/share/fonts/truetype/sand-box/google/Nunito/Nunito-VariableFont_wght.ttf", 20)
for i, k in enumerate(ks):
    im = Image.open(f"{O}/{k}.png").convert("RGBA")
    if k in TINTES:
        c = hx(TINTES[k]); a = im.getchannel("A"); im = Image.new("RGBA", im.size, c+(0,)); im.putalpha(a)
    im.thumbnail((cell-40, cell-60)); x, y = (i % cols)*cell, (i//cols)*cell
    sheet.paste(im, (x+(cell-im.width)//2, y+14+(cell-60-im.height)//2), im)
    d.text((x+cell/2, y+cell-26), k, fill=(239, 227, 200), font=f, anchor="mm")
sheet.save(f"{B}/_hoja_texturas.png"); print(len(IDX), "texturas")
