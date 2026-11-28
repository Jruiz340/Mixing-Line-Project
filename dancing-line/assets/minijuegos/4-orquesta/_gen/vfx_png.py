# Texturas de partículas de La Orquesta del Granero (sin texto). Blancas = se tiñen con Color.
# Reutiliza el generador de la Comba (chispa, brillo, onda, estrella, haz, polvo->humo) y añade notas, clave, chevrón, batuta, palmas y paja.
import os, json, math, random, shutil, tempfile
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
B = "/workspace/mixing-line-v5/minijuegos-ritmo/4-orquesta/vfx"; O = f"{B}/png"; shutil.rmtree(O, ignore_errors=True) if False else None; os.makedirs(O, exist_ok=True)
tmp = tempfile.mkdtemp(); os.makedirs(f"{tmp}/png")
src = open("/workspace/mixing-line-v5/minijuegos-ritmo/2-comba/_gen/vfx_png.py").read().split("# hoja de muestra")[0]
src = src.replace('B = "/workspace/mixing-line-v5/minijuegos-ritmo/2-comba/vfx"', f'B = "{tmp}"')
G = {}; exec(src, G)
IDX = {}
def guardar(n, im, uso, flip=None, tinte=True, modo=None):
    im.save(f"{O}/{n}.png", optimize=True); IDX[n] = dict(archivo=f"png/{n}.png", w=im.width, h=im.height, uso=uso, flipbook=flip, blanco=tinte, modo=modo)
de_alfa, radial, hx = G["de_alfa"], G["radial"], G["hx"]
S = 256
for a, b, uso in (("chispa", "chispa", "Destello de 4 puntas (chispas de la batuta)."), ("brillo", "brillo", "Resplandor suave (sección, ovación)."),
                  ("onda", "onda", "Onda expansiva sobre el escenario (sube la Armonía)."), ("estrella", "estrella", "Estrella de 5 puntas (Bravo, Aplausos)."),
                  ("haz", "haz", "Haz de luz sobre el atril al empezar la pieza."), ("polvo", "humo", "Humo de colofonia (fallo / desafinado).")):
    im = Image.open(f"{tmp}/png/{a}.png"); guardar(b, im, uso, modo=G["IDX"][a].get("modo"))
shutil.rmtree(tmp)

# --- notas musicales (blancas, se tiñen): corchea, doble corchea, negra, nota agria (torcida, con borde roto)
def lienzo(C=512): im = Image.new("L", (C, C), 0); return im, ImageDraw.Draw(im)
def a_rgba(m, blur=1.2): return Image.merge("RGBA", (Image.new("L", m.size, 255),)*3 + (m.filter(ImageFilter.GaussianBlur(blur)),))
def cabeza(d, cx, cy, rx=70, ry=50, ang=-22):
    pts = [(cx + rx*math.cos(t)*math.cos(math.radians(ang)) - ry*math.sin(t)*math.sin(math.radians(ang)),
            cy + rx*math.cos(t)*math.sin(math.radians(ang)) + ry*math.sin(t)*math.cos(math.radians(ang))) for t in np.linspace(0, 2*math.pi, 60)]
    d.polygon(pts, fill=255)
m, d = lienzo(); cabeza(d, 200, 380); d.rectangle((256, 110, 284, 372), fill=255); d.polygon([(284, 110), (400, 190), (392, 250), (284, 176)], fill=255)
guardar("nota_corchea", a_rgba(m.resize((S, S), Image.LANCZOS), 0.6), "Corchea (notas que brotan de la sección en la entrada PERFECTA).")
m, d = lienzo(); cabeza(d, 150, 390, 60, 44); cabeza(d, 350, 350, 60, 44); d.rectangle((196, 140, 220, 384), fill=255); d.rectangle((396, 100, 420, 344), fill=255)
d.polygon([(196, 140), (420, 100), (420, 150), (196, 190)], fill=255)
guardar("nota_doble", a_rgba(m.resize((S, S), Image.LANCZOS), 0.6), "Doble corchea (armonía / bravo).")
m, d = lienzo(); cabeza(d, 210, 380); d.rectangle((266, 100, 294, 372), fill=255)
guardar("nota_negra", a_rgba(m.resize((S, S), Image.LANCZOS), 0.6), "Negra (entrada BIEN / JUSTO; se tiñe con el color de la sección).")
m, d = lienzo(); cabeza(d, 210, 370); d.line([(270, 360), (290, 260), (250, 200), (300, 110)], fill=255, width=30)
for k in range(5): d.line([(90 + k*80, 450), (130 + k*80, 490)], fill=255, width=14)
guardar("nota_agria", a_rgba(m.resize((S, S), Image.LANCZOS), 0.6), "Nota AGRIA (desafinado): plica torcida y rayas. Se tiñe lila grisáceo.")
# --- clave de sol (armonía sube de nivel): curva paramétrica gruesa
m, d = lienzo(); pts = []
for t in np.linspace(0, 1, 400):
    if t < 0.55:   # espiral central
        u = t/0.55; ang = 4.2*math.pi*u + math.pi*0.9; r = 30 + 120*u
        pts.append((256 + r*math.cos(ang)*0.82, 320 + r*math.sin(ang)))
    else:          # subida al bucle superior y bajada recta
        u = (t - 0.55)/0.45
        if u < 0.5: ang = math.pi*(1 + 2*u); pts.append((262 + 60*math.cos(ang), 120 + 90*math.sin(ang)*-1 + (1 - 2*u)*120))
        else: v = (u - 0.5)/0.5; pts.append((250 - 10*v, 90 + 380*v))
d.line(pts, fill=255, width=26, joint="curve"); d.ellipse((190, 440, 250, 500), fill=255)
guardar("clave_sol", a_rgba(m.resize((S, S), Image.LANCZOS), 0.6), "Clave de sol (sube un nivel de Armonía, sobre el escenario).")
# --- chevrón del aviso (apunta arriba; se orienta con la sección)
m, d = lienzo(); d.polygon([(256, 70), (450, 300), (370, 300), (256, 170), (142, 300), (62, 300)], fill=255); d.polygon([(256, 250), (450, 470), (370, 470), (256, 350), (142, 470), (62, 470)], fill=255)
guardar("chevron", a_rgba(m.resize((S, S), Image.LANCZOS), 0.8), "Doble chevrón del AVISO (sube desde la sección; se tiñe con su color).")
a_, t_ = radial(S, lambda r: np.exp(-((r - 0.78)/0.06)**2) + 0.25*np.exp(-((r - 0.6)/0.04)**2))
guardar("anillo_aviso", de_alfa(np.clip(a_, 0, 1)), "Anillo doble del aviso que se cierra sobre la sección (FacingCamera).")
# --- estela de la batuta (trazo afilado)
W, H = 256, 64; y, x = np.mgrid[0:H, 0:W].astype(float); u = x/W; vv = np.abs(y - H/2)/(H/2)
a = (1 - u)**1.2*np.clip(1 - vv/(0.25 + 0.75*(1 - u)), 0, 1)**0.8
guardar("estela_batuta", de_alfa(a), "Estela del gesto de batuta (partículas alargadas desde la punta hacia la sección).", modo="Trail")
# --- mano de palmada y paja
m, d = lienzo(); d.rounded_rectangle((160, 230, 352, 470), radius=70, fill=255)
for k, (x0, l) in enumerate(((170, 170), (214, 200), (258, 196), (302, 160))): d.rounded_rectangle((x0, 230 - l, x0 + 40, 280), radius=20, fill=255)
d.polygon([(160, 330), (90, 250), (110, 230), (190, 300)], fill=255)
guardar("mano_palmada", a_rgba(m.resize((S, S), Image.LANCZOS), 0.6), "Mano abierta (palmas del público que suben del graderío).")
C = 128; m = Image.new("L", (C, C), 0); d = ImageDraw.Draw(m); d.line([(18, 100), (110, 30)], fill=255, width=7); d.line([(60, 70), (88, 74)], fill=255, width=4)
guardar("paja", a_rgba(m, 0.8), "Brizna de paja (cae en el BRAVO). Se tiñe paja.")
# --- confeti 4x4: colores de las 4 secciones + latón y crema, formas de nota y rombo
MARCA = ["#7FA06A", "#E0A63C", "#6F8FB0", "#C4675A", "#DEB260", "#EFE3C8"]
rnd = random.Random(11); C = 128; hoja = Image.new("RGBA", (C*4, C*4))
for i in range(16):
    big = Image.new("RGBA", (C*2, C*2)); d = ImageDraw.Draw(big); col = hx(MARCA[i % len(MARCA)]); k = i % 4
    sombra = tuple(int(v*0.72) for v in col)
    if k == 0: d.rectangle((70, 100, 186, 156), fill=col); d.rectangle((70, 140, 186, 156), fill=sombra)
    elif k == 1: d.ellipse((78, 120, 150, 176), fill=col); d.rectangle((140, 50, 152, 150), fill=col); d.polygon([(152, 50), (196, 80), (190, 96), (152, 74)], fill=sombra)
    elif k == 2: d.polygon([(128, 60), (196, 186), (60, 186)], fill=col); d.polygon([(128, 150), (196, 186), (60, 186)], fill=sombra)
    else: d.polygon([(128, 56), (200, 128), (128, 200), (56, 128)], fill=col); d.polygon([(128, 128), (200, 128), (128, 200)], fill=sombra)
    big = big.rotate(rnd.uniform(0, 360), resample=Image.BICUBIC).resize((C, C), Image.LANCZOS)
    hoja.alpha_composite(big, ((i % 4)*C, (i//4)*C))
guardar("confeti", hoja, "Confeti con los colores de las 4 secciones, latón y corcheas: flipbook 4x4 (Grid4x4, Random). Color propio.", flip="Grid4x4", tinte=False)
json.dump(IDX, open(f"{B}/png_index.json", "w"), ensure_ascii=False, indent=1)

cell = 300; ks = list(IDX); cols = 6; rows = math.ceil(len(ks)/cols)
sheet = Image.new("RGB", (cols*cell, rows*cell), (34, 24, 18)); d = ImageDraw.Draw(sheet)
TINTES = dict(chispa="#FFE2A0", onda="#FFF0D0", brillo="#FFC870", humo="#B8A48E", haz="#FFE6B8", estrella="#DEB260", nota_corchea="#FFE2A0",
              nota_doble="#FFE2A0", nota_negra="#6F8FB0", nota_agria="#8C7AA0", clave_sol="#FFE2A0", chevron="#E0A63C", anillo_aviso="#7FA06A",
              estela_batuta="#FFF0C8", mano_palmada="#FFF0C8", paja="#E6C470")
f = ImageFont.truetype("/usr/share/fonts/truetype/sand-box/google/Nunito/Nunito-VariableFont_wght.ttf", 20)
for i, k in enumerate(ks):
    im = Image.open(f"{O}/{k}.png").convert("RGBA")
    if k in TINTES:
        c = hx(TINTES[k]); arr = np.asarray(im).astype(float); arr[..., :3] = arr[..., :3]/255*np.array(c); im = Image.fromarray(arr.astype(np.uint8), "RGBA")
    im.thumbnail((cell-40, cell-60)); x, y = (i % cols)*cell, (i//cols)*cell
    sheet.paste(im, (x+(cell-im.width)//2, y+14+(cell-60-im.height)//2), im)
    d.text((x+cell/2, y+cell-26), k, fill=(239, 227, 200), font=f, anchor="mm")
sheet.save(f"{B}/_hoja_texturas.png"); print(len(IDX), "texturas")
