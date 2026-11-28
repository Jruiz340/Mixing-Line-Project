# Vistas previas JPG para móvil (≈1600 px) a partir de los renders de Blender + rótulos + planos con anclas.
import os, json, sys
from PIL import Image, ImageDraw, ImageFont
B = "/workspace/mixing-line-v5/lobby-teclado-escenario"; P = f"{B}/previews"; R = f"{B}/render"; os.makedirs(P, exist_ok=True)
FN = "/usr/share/fonts/truetype/sand-box/google/Nunito/Nunito-VariableFont_wght.ttf"
def f(s):
    ft = ImageFont.truetype(FN, s)
    try: ft.set_variation_by_name("Bold")
    except Exception: pass
    return ft
CREMA, TINTA = (239, 227, 200), (58, 40, 27)
def guardar(im, n, ancho=1600):
    im = im.convert("RGB")
    if im.width > ancho: im = im.resize((ancho, round(im.height*ancho/im.width)), Image.LANCZOS)
    im.save(f"{P}/{n}.jpg", quality=86, optimize=True, progressive=True); print(n, im.size, os.path.getsize(f"{P}/{n}.jpg")//1024, "KB")
def rotulo(im, t, sub=None):
    im = im.convert("RGBA"); h = 64 if sub else 52; k = im.width/1600
    h = round(h*k)
    ov = Image.new("RGBA", im.size); ImageDraw.Draw(ov).rectangle((0, im.height-h-round(20*k), im.width, im.height), fill=(20, 14, 10, 175))
    im = Image.alpha_composite(im, ov); d = ImageDraw.Draw(im)
    d.text((round(24*k), im.height-h-round(8*k)), t, font=f(round(30*k)), fill=CREMA)
    if sub: d.text((round(24*k), im.height-round(34*k)), sub, font=f(round(20*k)), fill=(210, 196, 170))
    return im
def hoja(rutas, etiquetas, cols, fondo=(150, 138, 124), alto=700, titulo=None):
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
            S.alpha_composite(i, (x, T+r*(alto+50))); d.text((x+i.width//2, T+r*(alto+50)+alto+24), etiquetas[k], font=f(26), fill=TINTA, anchor="mm"); x += i.width; k += 1
    return S
COL = {"Camara": (150, 210, 255), "VFX": (255, 140, 110), "Punto": (255, 214, 120), "Golem": (170, 240, 150), "Fila": (170, 240, 150), "Nota": (170, 240, 150),
       "Orquesta": (255, 180, 90), "Publico": (255, 180, 90), "Artesano": (230, 170, 255), "Mudos": (200, 200, 200), "Estandarte": (255, 230, 150), "Trampilla": (255, 214, 120), "Batuta": (255, 214, 120), "Centro": (255, 255, 255)}
def color(n): return next((v for k, v in COL.items() if n.startswith(k)), (255, 255, 255))
def plano(png, anclas, centro, ancho_u, etiquetar, tx=None, escala_txt=1.0):
    """anclas sobre un render ortográfico (cámara arriba; +x a la derecha, +z hacia abajo)."""
    im = Image.open(png).convert("RGBA"); W, H = im.size; s = W/ancho_u; d = ImageDraw.Draw(im)
    for a in anclas:
        x, z = a["pos"][0], a["pos"][2]
        if tx: x, z = tx(x, z)
        px, py = W/2 + (x - centro[0])*s, H/2 + (z - centro[1])*s
        if not (0 <= px <= W and 0 <= py <= H): continue
        c = color(a["name"]); r = 5 if not a["name"].startswith(("Camara", "VFX", "PuntoNPC", "Centro", "Trampilla")) else 8
        d.ellipse((px-r, py-r, px+r, py+r), fill=c, outline=(0, 0, 0), width=2)
        if etiquetar(a["name"]):
            d.text((px+r+3, py-11), a["name"].replace("PuntoNPC_", "NPC_"), font=f(17), fill=c, stroke_width=3, stroke_fill=(0, 0, 0))
    return im
LEY = "amarillo = puntos NPC · azul = cámaras · rojo = VFX · verde = golems/notas · naranja = animales · lila = artesanos"
def cargar(n): return json.load(open(f"{B}/modelo/{n}.json"))

def teclado():
    Z = cargar("zona_teclado"); a = lambda n: f"{R}/teclado/{n}.png"
    guardar(rotulo(Image.open(a("teclado_heroe")), "El Gran Teclado · zona", "25 teclas en arco (15 blancas + 10 negras) · 928 partes · 97 anclas · aquí con 9 teclas encendidas (3 doradas)"), "01_teclado_heroe")
    guardar(rotulo(Image.open(a("teclado_frente")), "Las 25 teclas desde el centro del arco", "estandartes de los 5 actos: gris hasta que sus 5 teclas se encienden, luego toman su color · 14 teclas, acto 1 dorado"), "02_teclado_frente")
    guardar(rotulo(Image.open(a("teclado_claves")), "Estados de una tecla", "teclas 1-2: grises con sello de cera · 3 y 4 (negra): encendidas, con aro y testigo del golem · 5: dorada · 6 en adelante: encendidas"), "03_teclado_estados")
    nombres = lambda n: n.startswith(("Camara", "VFX", "Centro", "Artesano_1", "Estandarte_Acto1", "Golem_compas", "Golem_montana", "Fila_1_", "Fila_25"))
    im = plano(a("teclado_plano"), Z["anclas"], (0, 30), 140, nombres)
    guardar(rotulo(im, "Plano y anclas del Teclado", LEY), "04_teclado_plano")

def escenario():
    Z = cargar("zona_escenario"); a = lambda n: f"{R}/escenario/{n}.png"
    NOM = ["0 · gris y polvo", "1 · telón", "2 · luces", "3 · butacas", "4 · orquesta", "5 · coro y aurora"]
    SUB = ["Acto 0 · fieltro gris, polvo y trapos; Doña Concha cerrada en su nicho", "Acto 1 · telón rojo abierto, cielo de amanecer; Concha asoma", "Acto 2 · candilejas, marquesina y rosetón encendidos", "Acto 3 · 7 filas de butacas y palcos, atardecer", "Acto 4 · orquesta de 8 animales, noche", "Acto 5 · coro de 25 golems en gradas, guirnalda y rayos dorados, aurora"]
    guardar(rotulo(Image.open(a("escenario_heroe_e5")), "El Escenario · estado 5 (completo)", SUB[5]), "05_escenario_heroe")
    for s in range(6):
        guardar(rotulo(Image.open(a(f"escenario_heroe_e{s}")), f"Escenario · estado {NOM[s]}", SUB[s]), f"06_escenario_estado_{s}")
    guardar(hoja([a(f"escenario_heroe_e{s}") for s in range(6)], NOM, 2, alto=560, titulo="El Escenario en sus 6 estados (0 = gris … 5 = completo)"), "07_escenario_estados", 1600)
    guardar(hoja([a(f"escenario_concha_e{s}") for s in (0, 1, 2)], ["0 · cerrada en el nicho", "1 · asoma", "2 · lista (idle)"], 3, alto=520, titulo="Doña Concha en su nicho"), "08_escenario_concha", 1800)
    nombres = lambda n: n.startswith(("Camara", "VFX_Telon", "VFX_Polvo", "PuntoNPC", "Trampilla", "Orquesta_1", "Publico_Animal_1", "Artesano_1", "Mudos_Trapo_1"))
    im = plano(a("escenario_plano_e5"), Z["anclas"], (0, 8), 100, nombres)
    guardar(rotulo(im, "Plano y anclas del Escenario", LEY), "09_escenario_plano", 1400)

def calderon():
    Z = cargar("zona_calderon"); a = lambda n: f"{R}/calderon/{n}.png"
    guardar(rotulo(Image.open(a("calderon_heroe_1.0")), "El Calderón en el cielo · escala 1.0", "fermata de fieltro gris de 140 studs (semielipse + punto) sobre la plaza silenciosa · 210 partes · 6 anclas"), "10_calderon_heroe")
    ks = [1.0, 0.8, 0.6, 0.4, 0.25, 0.0]; et = ["0 actos · 1.0", "1 acto · 0.8", "2 actos · 0.6", "3 actos · 0.4", "4 actos · 0.25", "5 actos · 0 (se va)"]
    guardar(hoja([a(f"calderon_pequeno_{k}") for k in ks], et, 2, alto=520, titulo="El Calderón se encoge con cada acto (StoryData.CALDERON_ESCALA)"), "11_calderon_escalas", 1600)
    guardar(rotulo(Image.open(a("calderon_eventos_1.0")), "Eventos: silueta de Madama Batuta y gotas de fieltro", "grupos ocultos que el código enciende: Calderon.silueta(true) · Calderon.gotas(true)"), "12_calderon_eventos")

def composicion():
    Z = [cargar(n) for n in ("zona_teclado", "zona_escenario", "zona_calderon")]; a = lambda n: f"{R}/composicion/{n}.png"
    guardar(rotulo(Image.open(a("comp_heroe_inicio")), "Lobby 1 · composición · inicio", "7 teclas encendidas · Escenario estado 1 · Calderón a 0.8: el arco del Teclado rodea la platea mirando al Escenario"), "13_composicion_inicio")
    guardar(rotulo(Image.open(a("comp_heroe_final")), "Lobby 1 · composición · final", "25 teclas doradas · Escenario estado 5 con el coro · el Calderón ya no está"), "14_composicion_final")
    tx = lambda x, z: (-x, 60 - z)                      # teclado -> marco del Escenario (yaw 180 alrededor de Centro_Arco)
    im = Image.open(a("comp_plano_inicio")).convert("RGBA"); W = im.width
    im = plano(a("comp_plano_inicio"), Z[0]["anclas"], (0, 12), 190, lambda n: n.startswith(("Camara_PG", "Centro")), tx=tx)
    # anclas del escenario encima
    d = ImageDraw.Draw(im); s = im.width/190
    for an in Z[1]["anclas"]:
        if an["name"].startswith(("Camara_PG_Escenario", "PuntoNPC_Concha", "Trampilla_Foso")):
            px, py = im.width/2 + an["pos"][0]*s, im.height/2 + (an["pos"][2] - 12)*s; c = color(an["name"])
            d.ellipse((px-8, py-8, px+8, py+8), fill=c, outline=(0, 0, 0), width=2); d.text((px+12, py-11), an["name"], font=f(18), fill=c, stroke_width=3, stroke_fill=(0, 0, 0))
    guardar(rotulo(im, "Plano de la composición", "Escenario en el origen · arco del Teclado girado 180° con su centro en el frente del Escenario · Calderón 42 studs arriba y 85 al fondo"), "15_composicion_plano")

if __name__ == "__main__":
    for fn in sys.argv[1:]: globals()[fn]()
