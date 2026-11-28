# Texturas de partículas de La Campanería (sin texto). Blancas = se tiñen con Color.
# Reutiliza el generador de la Comba (chispa, brillo, onda, estrella, polvo->humo) y añade corchea, campanita, rayos de la campana
# mayor, engranaje del autómata, brasa del horno, partitura enrollada, «clanc» (golpe sordo) y confeti con los 6 colores.
# Nombres = claves de VFXCampanas.Texturas.
import os, json, math, random, shutil, tempfile
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
B = "/workspace/mixing-line-v5/minijuegos-ritmo/5-campanas/vfx"; O = f"{B}/png"
shutil.rmtree(O, ignore_errors=True); os.makedirs(O, exist_ok=True)
tmp = tempfile.mkdtemp(); os.makedirs(f"{tmp}/png")
src = open("/workspace/mixing-line-v5/minijuegos-ritmo/2-comba/_gen/vfx_png.py").read().split("# hoja de muestra")[0]
src = src.replace('B = "/workspace/mixing-line-v5/minijuegos-ritmo/2-comba/vfx"', f'B = "{tmp}"')
G = {}; exec(src, G)
IDX = {}
def guardar(n, im, uso, flip=None, tinte=True, modo=None):
    im.save(f"{O}/{n}.png", optimize=True); IDX[n] = dict(archivo=f"png/{n}.png", w=im.width, h=im.height, uso=uso, flipbook=flip, blanco=tinte, modo=modo)
de_alfa, radial, hx = G["de_alfa"], G["radial"], G["hx"]
S = 256
for a, b, uso in (("chispa", "chispa", "Chispa de bronce de 4 puntas (tañido)."), ("brillo", "brillo", "Resplandor suave (campana, horno)."),
                  ("onda", "onda", "Onda de sonido que sale de la campana al tañer (FacingCamera; se tiñe con su color)."),
                  ("estrella", "estrella", "Estrella de 5 puntas (Repique, Aplausos)."), ("polvo", "humo", "Humo (fallo, resoplido de Tío Crisol).")):
    im = Image.open(f"{tmp}/png/{a}.png"); guardar(b, im, uso, modo=G["IDX"][a].get("modo"))
shutil.rmtree(tmp)

def lienzo(C=512): im = Image.new("L", (C, C), 0); return im, ImageDraw.Draw(im)
def a_rgba(m, blur=1.2): return Image.merge("RGBA", (Image.new("L", m.size, 255),)*3 + (m.filter(ImageFilter.GaussianBlur(blur)),))
def cabeza(d, cx, cy, rx=70, ry=50, ang=-22):
    pts = [(cx + rx*math.cos(t)*math.cos(math.radians(ang)) - ry*math.sin(t)*math.sin(math.radians(ang)),
            cy + rx*math.cos(t)*math.sin(math.radians(ang)) + ry*math.sin(t)*math.cos(math.radians(ang))) for t in np.linspace(0, 2*math.pi, 60)]
    d.polygon(pts, fill=255)
def campana(d, cx, top, w, h, fill=255):
    pts = []; n = 30
    for k in range(n + 1):
        t = k/n; y = top + h*t
        half = w*(0.30 + 0.06*math.sin(t*math.pi*0.9) + 0.22*max(0, t - 0.55)**1.6/0.45**1.6)
        if t < 0.18: half = w*0.30*math.sqrt(max(t/0.18, 0.02))
        pts.append((cx + half, y))
    pts += [(cx + w*0.58, top + h*1.04), (cx - w*0.58, top + h*1.04)] + [(2*cx - x, y) for x, y in reversed(pts)]
    d.polygon(pts, fill=fill)
    d.ellipse((cx - w*0.1, top + h*1.02, cx + w*0.1, top + h*1.2), fill=fill)

m, d = lienzo(); cabeza(d, 200, 380); d.rectangle((256, 110, 284, 372), fill=255); d.polygon([(284, 110), (400, 190), (392, 250), (284, 176)], fill=255)
guardar("nota_corchea", a_rgba(m.resize((S, S), Image.LANCZOS), 0.6), "Corchea (brotan de la campana en el tañido PERFECTO; se tiñe con su color).")
m, d = lienzo(); campana(d, 256, 80, 300, 300); d.ellipse((236, 50, 276, 90), outline=255, width=14)
guardar("campanita", a_rgba(m.resize((S, S), Image.LANCZOS), 0.6), "Campanita (lluvia de la FRASE PERFECTA y del Repique; se tiñe bronce).")
a_, t_ = radial(S, lambda r: 0*r)
yy, xx = np.mgrid[0:S, 0:S].astype(float); ang = np.arctan2(yy - S/2, xx - S/2); r = np.hypot(xx - S/2, yy - S/2)/(S/2)
ray = (0.5 + 0.5*np.cos(ang*12))**6*np.clip(1 - r, 0, 1)**0.8 + np.exp(-(r/0.18)**2)
guardar("rayos", de_alfa(np.clip(ray, 0, 1)), "Rayos de la CAMPANA MAYOR (12 haces; gira con RotSpeed).")
m, d = lienzo()
for k in range(10):
    a = k*math.pi/5; d.polygon([(256 + 150*math.cos(a - 0.2), 256 + 150*math.sin(a - 0.2)), (256 + 210*math.cos(a - 0.12), 256 + 210*math.sin(a - 0.12)),
                               (256 + 210*math.cos(a + 0.12), 256 + 210*math.sin(a + 0.12)), (256 + 150*math.cos(a + 0.2), 256 + 150*math.sin(a + 0.2))], fill=255)
d.ellipse((96, 96, 416, 416), fill=255); d.ellipse((196, 196, 316, 316), fill=0)
for k in range(5):
    a = k*2*math.pi/5; d.ellipse((256 + 100*math.cos(a) - 22, 256 + 100*math.sin(a) - 22, 256 + 100*math.cos(a) + 22, 256 + 100*math.sin(a) + 22), fill=0)
guardar("engranaje", a_rgba(m.resize((S, S), Image.LANCZOS), 0.6), "Engranaje del AUTÓMATA de latón (saltan al darle cuerda / al tañer).")
a_, _ = radial(128, lambda r: np.exp(-(r/0.22)**2) + 0.35*np.exp(-(r/0.55)**2))
guardar("brasa", de_alfa(np.clip(a_, 0, 1)), "Brasa (suben del horno de Tío Crisol; se tiñe naranja).")
m, d = lienzo(); d.rounded_rectangle((110, 150, 400, 360), radius=30, fill=255)
for k in range(5): d.line([(140, 200 + k*30), (370, 200 + k*30)], fill=0, width=8)
d.ellipse((90, 130, 160, 380), fill=255); d.ellipse((350, 130, 420, 380), fill=255); d.ellipse((110, 220, 140, 290), fill=0)
guardar("partitura", a_rgba(m.resize((S, S), Image.LANCZOS), 0.6), "Partitura medio enrollada (Gaspar reparte la canción; vuela hacia las 6 campanas). Color propio crema.")
m, d = lienzo()
for k in range(9):
    a = k*2*math.pi/9 + 0.2; r0, r1 = (120, 230) if k % 2 == 0 else (130, 190)
    d.line([(256 + r0*math.cos(a), 256 + r0*math.sin(a)), (256 + r1*math.cos(a), 256 + r1*math.sin(a))], fill=255, width=26)
d.line([(200, 210), (280, 260), (220, 300), (310, 330)], fill=255, width=22)
guardar("clanc", a_rgba(m.resize((S, S), Image.LANCZOS), 0.8), "«Clanc»: golpe sordo de campana a destiempo (estallido quebrado + rayo). Se tiñe gris.")
MARCA = ["#B5533F", "#D9893A", "#D8B040", "#7FA06A", "#5F8FB0", "#8C6BA8", "#DEB260", "#EFE3C8"]
rnd = random.Random(15); C = 128; hoja = Image.new("RGBA", (C*4, C*4))
for i in range(16):
    big = Image.new("RGBA", (C*2, C*2)); d = ImageDraw.Draw(big); col = hx(MARCA[i % len(MARCA)]) + (255,); k = i % 4
    sombra = tuple(int(v*0.72) for v in col[:3]) + (255,)
    if k == 0: d.rectangle((70, 100, 186, 156), fill=col); d.rectangle((70, 140, 186, 156), fill=sombra)
    elif k == 1: campana(d, 128, 60, 120, 110, col)
    elif k == 2: d.polygon([(128, 60), (196, 186), (60, 186)], fill=col); d.polygon([(128, 150), (196, 186), (60, 186)], fill=sombra)
    else: d.polygon([(128, 56), (200, 128), (128, 200), (56, 128)], fill=col); d.polygon([(128, 128), (200, 128), (128, 200)], fill=sombra)
    big = big.rotate(rnd.uniform(0, 360), resample=Image.BICUBIC).resize((C, C), Image.LANCZOS)
    hoja.alpha_composite(big, ((i % 4)*C, (i//4)*C))
guardar("confeti", hoja, "Confeti con los colores de las 6 campanas, bronce y crema, con campanitas: flipbook 4x4 (Grid4x4, Random). Color propio.", flip="Grid4x4", tinte=False)
json.dump(IDX, open(f"{B}/png_index.json", "w"), ensure_ascii=False, indent=1)

cell = 300; ks = list(IDX); cols = 5; rows = math.ceil(len(ks)/cols)
sheet = Image.new("RGB", (cols*cell, rows*cell), (34, 24, 18)); d = ImageDraw.Draw(sheet)
TINTES = dict(chispa="#FFE2A0", onda="#7FA06A", brillo="#FFC870", humo="#B8A48E", estrella="#DEB260", nota_corchea="#FFE2A0", campanita="#DEB260",
              rayos="#FFE2A0", engranaje="#DEB260", brasa="#FF8A3A", partitura="#F1E8D2", clanc="#B8A48E")
f = ImageFont.truetype("/usr/share/fonts/truetype/sand-box/google/Nunito/Nunito-VariableFont_wght.ttf", 20)
for i, k in enumerate(ks):
    im = Image.open(f"{O}/{k}.png").convert("RGBA")
    if k in TINTES:
        c = hx(TINTES[k]); arr = np.asarray(im).astype(float); arr[..., :3] = arr[..., :3]/255*np.array(c); im = Image.fromarray(arr.astype(np.uint8), "RGBA")
    im.thumbnail((cell-40, cell-60)); x, y = (i % cols)*cell, (i//cols)*cell
    sheet.paste(im, (x+(cell-im.width)//2, y+14+(cell-60-im.height)//2), im)
    d.text((x+cell/2, y+cell-26), k, fill=(239, 227, 200), font=f, anchor="mm")
sheet.save(f"{B}/_hoja_texturas.png"); print(len(IDX), "texturas")
