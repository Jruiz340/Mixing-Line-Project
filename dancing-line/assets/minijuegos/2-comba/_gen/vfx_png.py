# Texturas de partículas/beam de La Comba (sin texto). Blancas = se tiñen con Color; confeti y cuerda llevan color propio.
import os, json, math, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
B = "/workspace/mixing-line-v5/minijuegos-ritmo/2-comba/vfx"; O = f"{B}/png"
IDX = {}
def guardar(n, im, uso, flip=None, tinte=True, modo=None):
    im.save(f"{O}/{n}.png", optimize=True); IDX[n] = dict(archivo=f"png/{n}.png", w=im.width, h=im.height, uso=uso, flipbook=flip, blanco=tinte, modo=modo)
def radial(S, f):
    y, x = np.mgrid[0:S, 0:S].astype(float); r = np.hypot(x-S/2+0.5, y-S/2+0.5)/(S/2); return f(r), np.arctan2(y-S/2, x-S/2)
def de_alfa(a, col=(255, 255, 255)):
    a = np.clip(a, 0, 1); im = np.zeros(a.shape+(4,), np.uint8); im[..., :3] = col; im[..., 3] = (a*255).astype(np.uint8); return Image.fromarray(im, "RGBA")
def hx(h): return tuple(int(h[i:i+2], 16) for i in (1, 3, 5))
S = 256

# --- cuerda trenzada para el Beam (Tile horizontal; color propio, núcleo claro para que brille con LightEmission)
W, H = 512, 64
y, x = np.mgrid[0:H, 0:W].astype(float)
v = (y - H/2)/(H*0.42)
cil = np.clip(1 - v**2, 0, 1)
fase = (x/W*8*2*math.pi) + v*2.2           # 8 vueltas de trenza por tile, inclinadas
h1 = 0.5 + 0.5*np.cos(fase); h2 = 0.5 + 0.5*np.cos(fase + 2*math.pi/3); h3 = 0.5 + 0.5*np.cos(fase + 4*math.pi/3)
hebra = np.max(np.stack([h1, h2, h3]), 0)**3
base = np.array(hx("#D9C08A"), float); oscuro = np.array(hx("#8C6E3E"), float); oro = np.array(hx("#FFE2A0"), float)
col = oscuro[None, None] + (base - oscuro)[None, None]*hebra[..., None]
col = col*(0.55 + 0.55*cil[..., None]**0.6) + oro[None, None]*(cil**6*0.35)[..., None]
alpha = np.clip((1 - np.abs(v))*6, 0, 1)
im = np.dstack([np.clip(col, 0, 255), alpha*255]).astype(np.uint8)
guardar("cuerda_trenzada", Image.fromarray(im, "RGBA"), "Textura del Beam de la cuerda (TextureMode Static/Wrap, TextureLength 1.6, TextureSpeed 0). Color propio.", tinte=False, modo="Beam")
# brillo de la cuerda (Beam 2: halo aditivo encima)
a = np.exp(-(v*1.1)**2*2.5)*0.9
guardar("cuerda_brillo", de_alfa(a), "Halo del Beam de la cuerda (2º Beam más ancho, LightEmission 1). Se tiñe: oro normal / rojo en silencio.", modo="Beam")
# estela de la cuerda (Trail): degradado a lo largo con líneas de velocidad
W, H = 256, 128
y, x = np.mgrid[0:H, 0:W].astype(float)
u = x/W; vv = np.abs(y - H/2)/(H/2)
rnd = np.random.default_rng(4)
lineas = np.zeros((H,)); 
for k in range(9): lineas += np.exp(-((np.arange(H) - rnd.uniform(10, H-10))/rnd.uniform(1.5, 4))**2)*rnd.uniform(0.4, 1)
a = (1 - u)**1.4*(0.35*np.clip(1 - vv, 0, 1)**0.8 + 0.65*np.clip(lineas[:, None], 0, 1)*(1 - u)**0.5)
guardar("estela_cuerda", de_alfa(a/a.max()), "Estela 'whoosh' del barrido de la cuerda (Trail, TextureMode Stretch, Lifetime 0.12-0.2). Se tiñe.", modo="Trail")
# tiza: bocanadas blancas (flipbook 2x2) + polvo
def bocanada(seed, S=256, suave=1.0, n=14):
    rnd = np.random.default_rng(seed); a = np.zeros((S, S))
    y, x = np.mgrid[0:S, 0:S].astype(float)
    for i in range(n):
        cx, cy = S/2+rnd.normal(0, S*0.12), S/2+rnd.normal(0, S*0.12); rr = S*rnd.uniform(0.1, 0.22)
        a += np.exp(-((x-cx)**2+(y-cy)**2)/(2*rr**2))
    a = a/a.max(); nn = np.array(Image.fromarray((rnd.random((12, 12))*255).astype(np.uint8)).resize((S, S), Image.BICUBIC).filter(ImageFilter.GaussianBlur(8)))/255
    return np.clip(a*(0.7+0.6*nn)-0.15, 0, 1)**suave
hoja = Image.new("RGBA", (512, 512))
for i in range(4):
    a = bocanada(20+i, suave=0.9+0.25*i)*(1 - 0.18*i)
    hoja.paste(de_alfa(a), ((i % 2)*256, (i//2)*256))
guardar("tiza", hoja, "Bocanada de tiza en flipbook 2x2 (Grid2x2, OneShot): salto, aterrizaje, golpe de la cuerda en el suelo.", flip="Grid2x2")
guardar("polvo", de_alfa(bocanada(3, suave=1.6)*0.8), "Polvo del escenario (tropiezo, pisadas de los golems).")
# motas de tiza (puntitos)
im = Image.new("L", (128, 128), 0); d = ImageDraw.Draw(im); d.ellipse((40, 40, 88, 88), fill=255); im = im.filter(ImageFilter.GaussianBlur(10))
guardar("mota", Image.merge("RGBA", (Image.new("L", im.size, 255),)*3+(im,)), "Mota suave (granitos de tiza, chispitas lejanas).")
# anillo perfecto: aro dorado con 8 rombos
a, t = radial(S, lambda r: np.exp(-((r-0.7)/0.06)**2) + 0.3*np.exp(-((r-0.62)/0.14)**2))
rombo = np.zeros_like(a); y, x = np.mgrid[0:S, 0:S].astype(float)
for k in range(8):
    ang = k*math.pi/4; cx, cy = S/2 + 0.86*S/2*math.cos(ang), S/2 + 0.86*S/2*math.sin(ang)
    dx, dy = x - cx, y - cy; ra = np.abs(dx*math.cos(ang) + dy*math.sin(ang))/9 + np.abs(-dx*math.sin(ang) + dy*math.cos(ang))/4.5
    rombo = np.maximum(rombo, np.clip(1 - ra, 0, 1))
guardar("anillo_perfecto", de_alfa(np.clip(a/a.max() + rombo, 0, 1)), "Aro dorado de salto PERFECTO a los pies (Orientation VelocityPerpendicular, plano del suelo).")
a, _ = radial(S, lambda r: np.exp(-((r-0.86)/0.035)**2))
guardar("onda", de_alfa(a), "Onda expansiva fina (sube el tempo, superviviente).")
# chispa de 4 puntas
r, t = radial(S, lambda r: r)
rayos = np.maximum(np.exp(-(np.abs(np.sin(t))*r*S/6)**2), np.exp(-(np.abs(np.cos(t))*r*S/6)**2))*np.clip(1-r, 0, 1)**1.5
guardar("chispa", de_alfa(np.maximum(np.clip(1-r*1.2, 0, 1)**3*0.9, rayos)), "Destello de 4 puntas (perfecto, victoria).")
a, _ = radial(S, lambda r: np.clip(1-r, 0, 1)**2.2)
guardar("brillo", de_alfa(a), "Resplandor suave (flash).")
# aspa roja de tropiezo: dos trazos de pincel (ya en color, con borde oscuro)
C = 512; im = Image.new("RGBA", (C, C)); d = ImageDraw.Draw(im)
def trazo(p0, p1, w, col):
    n = 30
    for i in range(n):
        t0 = i/n; ww = w*(0.55 + 0.45*math.sin(math.pi*t0))
        x = p0[0] + (p1[0]-p0[0])*t0; y = p0[1] + (p1[1]-p0[1])*t0
        d.ellipse((x-ww/2, y-ww/2, x+ww/2, y+ww/2), fill=col)
for col, w in (((58, 14, 10, 255), 108), ((205, 62, 44, 255), 84)):
    trazo((120, 110), (400, 400), w, col); trazo((400, 116), (116, 396), w, col)
d.ellipse((150, 140, 200, 175), fill=(255, 150, 120, 160))
im = im.resize((S, S), Image.LANCZOS)
guardar("aspa_tropiezo", im, "Aspa roja (pincel) que salta sobre la cabeza del que se enreda (BillboardGui o partícula, ya en color).", tinte=False)
# chispa de tropiezo: estallido dentado
C = 512; im = Image.new("L", (C, C), 0); d = ImageDraw.Draw(im); rnd = random.Random(3)
pts = []
for k in range(18):
    ang = k*2*math.pi/18; rr = (230 if k % 2 == 0 else 90)*rnd.uniform(0.8, 1.05)
    pts.append((C/2 + rr*math.cos(ang), C/2 + rr*math.sin(ang)))
d.polygon(pts, fill=255); im = im.filter(ImageFilter.GaussianBlur(2)).resize((S, S), Image.LANCZOS)
guardar("chispa_tropiezo", Image.merge("RGBA", (Image.new("L", im.size, 255),)*3+(im,)), "Estallido dentado del tropiezo (se tiñe rojo/naranja).")
# estrella
im = Image.new("L", (512, 512), 0); d = ImageDraw.Draw(im)
pts = [(256+math.cos(math.radians(-90+i*36))*(220 if i % 2 == 0 else 95), 266+math.sin(math.radians(-90+i*36))*(220 if i % 2 == 0 else 95)) for i in range(10)]
d.polygon(pts, fill=255); im = im.resize((S, S), Image.LANCZOS)
guardar("estrella", Image.merge("RGBA", (Image.new("L", im.size, 255),)*3+(im,)), "Estrella de 5 puntas (victoria).")
# confeti 4x4 con colores de marca + trocitos de cuerda
MARCA = ["#7E2E25", "#DEB260", "#EFE3C8", "#B8734A", "#62261F", "#C9B48A"]
rnd = random.Random(7); C = 128; hoja = Image.new("RGBA", (C*4, C*4))
for i in range(16):
    big = Image.new("RGBA", (C*2, C*2)); d = ImageDraw.Draw(big); col = hx(MARCA[i % len(MARCA)]); k = i % 4
    sombra = tuple(int(v*0.72) for v in col)
    if k == 0: d.rectangle((70, 100, 186, 156), fill=col); d.rectangle((70, 140, 186, 156), fill=sombra)
    elif k == 1: d.ellipse((78, 78, 178, 178), fill=col); d.chord((78, 78, 178, 178), 20, 160, fill=sombra)
    elif k == 2: d.polygon([(128, 60), (196, 186), (60, 186)], fill=col); d.polygon([(128, 150), (196, 186), (60, 186)], fill=sombra)
    else:   # trocito de cuerda trenzada
        for j in range(7):
            x0 = 50 + j*22; d.ellipse((x0, 104, x0+34, 152), fill=hx("#D9C08A") if j % 2 == 0 else hx("#A8915F"))
    big = big.rotate(rnd.uniform(0, 360), resample=Image.BICUBIC).resize((C, C), Image.LANCZOS)
    hoja.alpha_composite(big, ((i % 4)*C, (i//4)*C))
guardar("confeti", hoja, "Confeti con colores de marca y trocitos de cuerda: flipbook 4x4 (Grid4x4, Random). Color blanco.", flip="Grid4x4", tinte=False)
# haz de foco
W, H = 128, 512; y, x = np.mgrid[0:H, 0:W].astype(float)
guardar("haz", de_alfa(np.exp(-((x-W/2)/(W*0.32))**2)*(1-y/H)**0.8*np.clip(y/30, 0, 1)*0.8), "Beam de los focos (TextureMode Stretch).", modo="Beam")
json.dump(IDX, open(f"{B}/png_index.json", "w"), ensure_ascii=False, indent=1)

# hoja de muestra
cell = 300; ks = list(IDX); cols = 5; rows = math.ceil(len(ks)/cols)
sheet = Image.new("RGB", (cols*cell, rows*cell), (34, 24, 18)); d = ImageDraw.Draw(sheet)
TINTES = dict(chispa="#FFE2A0", anillo_perfecto="#FFD38A", onda="#FFF0D0", brillo="#FFC870", tiza="#F4EFE4", polvo="#B8A48E", mota="#FFFFFF",
              haz="#FFE6B8", estrella="#DEB260", cuerda_brillo="#FFD27A", estela_cuerda="#FFE6B8", chispa_tropiezo="#FF6A40")
f = ImageFont.truetype("/usr/share/fonts/truetype/sand-box/google/Nunito/Nunito-VariableFont_wght.ttf", 20)
for i, k in enumerate(ks):
    im = Image.open(f"{O}/{k}.png").convert("RGBA")
    if k in TINTES:
        c = hx(TINTES[k]); a = im.getchannel("A"); im = Image.new("RGBA", im.size, c+(0,)); im.putalpha(a)
    im.thumbnail((cell-40, cell-60)); x, y = (i % cols)*cell, (i//cols)*cell
    sheet.paste(im, (x+(cell-im.width)//2, y+14+(cell-60-im.height)//2), im)
    d.text((x+cell/2, y+cell-26), k, fill=(239, 227, 200), font=f, anchor="mm")
sheet.save(f"{B}/_hoja_texturas.png"); print(len(IDX), "texturas")
