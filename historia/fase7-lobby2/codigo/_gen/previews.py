# Lobby 2 · vistas previas JPG para móvil (≈1600 px) a partir de los renders de Blender + rótulos + planos con anclas.
import os, json, sys
from PIL import Image, ImageDraw, ImageFont
B = "/workspace/mixing-line-v5/lobby2"; P = f"{B}/previews"; R = f"{B}/render"; os.makedirs(P, exist_ok=True)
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
       "Orquesta": (255, 180, 90), "Publico": (255, 180, 90), "Artesano": (230, 170, 255), "Mudos": (200, 200, 200), "Estandarte": (255, 230, 150), "Trampilla": (255, 214, 120), "Batuta": (255, 214, 120), "Centro": (255, 255, 255), "Farol": (255, 214, 120), "Atril": (200, 170, 255), "Eco_": (170, 240, 150), "Boya": (255, 180, 90), "Banderola": (255, 180, 90), "Escalera": (255, 214, 120), "Puerta": (255, 214, 120), "Plano": (255, 214, 120), "Pasillo": (255, 214, 120), "Barca": (255, 214, 120), "Telescopio": (255, 214, 120), "Mira": (255, 214, 120), "Veleta": (255, 214, 120), "Manga": (255, 214, 120), "Antena": (255, 214, 120), "Cartel": (255, 214, 120), "Faro": (255, 214, 120), "Diapason": (255, 214, 120)}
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


def plano2(png, anclas, centro, orto, etiquetar, r_ini=6):
    """anclas sobre un render ortográfico (cámara arriba; +x a la derecha, +z hacia abajo); orto = lado mayor en studs."""
    im = Image.open(png).convert("RGBA"); W, H = im.size; s = max(W, H)/orto; d = ImageDraw.Draw(im)
    for a in anclas:
        x, z = a["pos"][0], a["pos"][2]
        px, py = W/2 + (x - centro[0])*s, H/2 + (z - centro[1])*s
        if not (0 <= px <= W and 0 <= py <= H): continue
        c = color(a["name"]); r = r_ini if not a["name"].startswith(("Camara", "VFX", "PuntoNPC", "Centro")) else r_ini + 3
        d.ellipse((px-r, py-r, px+r, py+r), fill=c, outline=(0, 0, 0), width=2)
        if etiquetar(a["name"]):
            d.text((px+r+3, py-11), a["name"].replace("PuntoNPC_", "NPC_"), font=f(15), fill=c, stroke_width=3, stroke_fill=(0, 0, 0))
    return im
LEY = "amarillo = puntos NPC/props · azul = cámaras · rojo = VFX · verde = murales · lila = atriles · naranja = boyas/banderolas"

def muelle():
    Z = cargar("zona_muelle"); a = lambda n: f"{R}/muelle/{n}.png"
    guardar(rotulo(Image.open(a("muelle_heroe_e5")), "Muelle de la Capitana · estado 5", "muelle de tablones sobre el lago, farolillos de las 5 boyas, Diapasón y La Corchea amarrada · 438 partes · 26 anclas"), "01_muelle_heroe")
    NOM = ["2 · se abre", "3 · atardecer", "4 · noche", "5 · aurora"]
    guardar(hoja([a(f"muelle_estado_e{s}") for s in (2, 3, 4, 5)], NOM, 2, alto=560, titulo="El Muelle por estado global (StoryData.actosCompletos; cerrado antes del 2)"), "02_muelle_estados", 1600)
    guardar(rotulo(Image.open(a("muelle_diapason_e3")), "El Diapasón monumental y sus anillos", "Muelle.afinar(true) muestra los anillos de vibración (rol anillo); Capitana Diapasón junto a la bota"), "03_muelle_diapason")
    guardar(rotulo(Image.open(a("muelle_zarpa_e5")), "La Corchea zarpa", "Muelle.zarpar(u) / animarZarpa(): el grupo «barca» se desplaza Z.ZARPA.dz = -70 studs por el lago (aquí a 40)"), "04_muelle_zarpa")
    nombres = lambda n: n.startswith(("Camara", "VFX_Anillos", "VFX_Niebla", "PuntoNPC", "Barca", "Diapason", "Boya_1", "Boya_5", "Punto_Barca"))
    im = plano2(a("muelle_plano_e5"), Z["anclas"], (0, -48), 170, nombres)
    guardar(rotulo(im, "Plano y anclas del Muelle", LEY), "05_muelle_plano", 1400)

def mirador():
    Z = cargar("zona_mirador"); a = lambda n: f"{R}/mirador/{n}.png"
    guardar(rotulo(Image.open(a("mirador_heroe_e5")), "Mirador del Calderón · estado 5", "cima de la Torre del Ritmo: balaustrada de latón, rosa de los vientos, telescopio, Barlovento, veleta, manga y las 5 banderolas · 321 partes · 28 anclas"), "06_mirador_heroe")
    guardar(hoja([a(f"mirador_chico_e{s}") for s in range(6)], ["0 · plataforma gris", "1 · cartel (Pág. 1)", "2 · se abre el mirador", "3 · atardecer", "4 · Barlovento llega", "5 · Faro encendido"], 3, alto=460, titulo="El Mirador por estado (cerrado entre 0-1: solo torre, plataforma vieja, antena y cartel)"), "07_mirador_estados", 1600)
    guardar(rotulo(Image.open(a("mirador_torre_e5")), "La Torre del Ritmo entera", "34 studs de fuste con contrafuertes, cintas de latón y antena del Primer Pulso"), "08_mirador_torre", 1000)
    guardar(rotulo(Image.open(a("mirador_rincon_e5")), "El telescopio y Barlovento", "telescopio de latón que mira 21° hacia arriba y al norte (-Z), mesa de vientos y Barlovento con su manga · ancla Camara_POV_Telescopio para el POV"), "09_mirador_telescopio")
    nombres = lambda n: n.startswith(("Camara_PG", "Camara_Dolly", "VFX_Viento", "PuntoNPC", "Telescopio", "Mira", "Veleta", "Manga", "Antena", "Cartel", "Faro", "Banderola_1", "Banderola_5", "Punto_Subida"))
    im = plano2(a("mirador_plano_e5"), Z["anclas"], (0, 0), 34, nombres, r_ini=7)
    guardar(rotulo(im, "Plano y anclas del Mirador", LEY), "10_mirador_plano", 1400)

def foso():
    Z = cargar("zona_foso"); a = lambda n: f"{R}/foso/{n}.png"
    guardar(rotulo(Image.open(a("foso_heroe_e5")), "El Foso · estado 5 (15 faroles + puerta secreta)", "Galería de juegos bajo el Escenario: 15 nichos con su juego y su farol · bóveda de estrellas · 618 partes · 32 anclas"), "11_foso_heroe")
    guardar(hoja([a(f"foso_heroe_e{s}") for s in (3, 4, 5)], ["3 · techo de fieltro, 3 faroles", "4 · fieltro derretido, 8 faroles", "5 · 15 faroles, plano y puerta"], 1, alto=560, titulo="El Foso por estado (cerrado antes del 3)"), "12_foso_estados", 1100)
    from PIL import Image as I
    ims = [I.open(a("foso_puerta_e5")).convert("RGB"), I.open(a("foso_puerta_abierta_e5")).convert("RGB")]
    S = I.new("RGB", (ims[0].width, ims[0].height*2)); S.paste(ims[0], (0, 0)); S.paste(ims[1], (0, ims[0].height))
    guardar(rotulo(S, "La puerta secreta · Página 4 «plano»", "arriba cerrada (cinco líneas de pauta y notas de oro) · abajo abierta con Foso.puerta(1): la hoja sube 8.8 studs y se ve el pasillo a la Cámara del Eco"), "13_foso_puerta", 1400)
    guardar(rotulo(Image.open(a("foso_techo_e4")), "El techo se derrite · estado 4", "el fieltro gris (hasta el estado 3) cede a una bóveda de costillas de nogal y estrellas, tras el Concierto del Foso (escena C16)"), "14_foso_techo")
    guardar(rotulo(Image.open(a("foso_escalera_e4")), "La escalera bajo la Trampilla_Foso", "26 peldaños de piedra desde el Escenario hasta la Galería; el pozo encaja con la trampilla del Lobby 1"), "15_foso_escalera", 1000)
    guardar(rotulo(Image.open(a("foso_nicho_e5")), "Nichos y juegos", "tablero · ruleta · diana · dados · ábaco, tres de cada uno; cada nicho tiene su farol (lista faroles n = 1..15)"), "16_foso_nichos")
    nombres = lambda n: n.startswith(("Camara_PG", "Camara_Escalera", "Camara_Puerta", "VFX_Puerta", "PuntoNPC", "Escalera_Fin", "Trampilla", "Puerta_Eco", "Pasillo", "Plano_Marco")) or n in ("Farol_1", "Farol_8", "Farol_9", "Farol_15")
    im = plano2(a("foso_plano_e5"), Z["anclas"], (0, 2.3), 100, nombres, r_ini=6)
    guardar(rotulo(im, "Plano y anclas del Foso", LEY), "17_foso_plano", 900)

def eco():
    Z = cargar("zona_camara_eco"); a = lambda n: f"{R}/eco/{n}.png"
    guardar(rotulo(Image.open(a("eco_heroe_fb_e5")), "La Cámara del Eco · Final B", "10 atriles con sus Páginas, 7 murales (el 7.º aparece con el Final B), campana dorada con badajo · 1109 partes · 36 anclas"), "18_eco_heroe_final_b")
    guardar(rotulo(Image.open(a("eco_heroe_e3")), "La Cámara del Eco · recién abierta", "con 4 Páginas encontradas: 4 atriles encendidos, el mural 7 tapado con fieltro y la campana muda"), "19_eco_heroe_inicio")
    from PIL import Image as I
    ims = [I.open(a("eco_mural_e3")).convert("RGB"), I.open(a("eco_mural5_fb_e5")).convert("RGB")]
    S = I.new("RGB", (ims[0].width, ims[0].height*2)); S.paste(ims[0], (0, 0)); S.paste(ims[1], (0, ims[0].height))
    guardar(rotulo(S, "Los murales de píxeles", "mural 1 (la Directora dirige, izq.) y mural 5 (el Calderón baja, der.) · pintados con bloques fusionados; con el Final B los marcos brillan"), "20_eco_murales", 1400)
    guardar(rotulo(Image.open(a("eco_campana_fb_e5")), "La campana del eco y el mural 7", "Final B: campana dorada con badajo (Eco.campana(ang) la balancea) sobre el estrado; anillos del eco con Eco.anillos(true)"), "21_eco_campana")
    guardar(rotulo(Image.open(a("eco_atriles_fb_e5")), "Los 10 atriles", "lista paginas n = 1..10: vacío = tablero oscuro; con la Página = pergamino y luz cálida (Eco.pagina(n, true))"), "22_eco_atriles")
    nombres = lambda n: n.startswith(("Camara_PG", "Camara_Picado", "VFX", "PuntoNPC", "Eco_", "Atril_1", "Atril_6", "Atril_10", "Atril_5"))
    im = plano2(a("eco_plano_fb_e5"), Z["anclas"], (0, -26), 60, nombres, r_ini=6)
    guardar(rotulo(im, "Plano y anclas de la Cámara del Eco", LEY), "23_eco_plano", 800)

def composicion():
    """plano 2D de la composición propuesta (marco del Lobby 1): cajas de cada zona transformadas con su pos/yaw"""
    import math
    C = {"muelle": ((-170, 70), 90), "mirador": ((150, 40), 50.2), "foso": ((-11, -54.9), 0), "eco": ((-11, -96.2), 0)}
    Zs = {"muelle": cargar("zona_muelle"), "mirador": cargar("zona_mirador"), "foso": cargar("zona_foso"), "eco": cargar("zona_camara_eco")}
    L1 = {k: json.load(open(f"/workspace/mixing-line-v5/lobby-teclado-escenario/modelo/{k}.json")) for k in ("zona_escenario", "zona_teclado")}
    W, H, esc = 1600, 1250, 3.1; cx, cz = -60, 20
    im = Image.new("RGB", (W, H), (233, 224, 200)); d = ImageDraw.Draw(im)
    def px(x, z): return (W/2 + (x - cx)*esc, H/2 + (z - cz)*esc)
    def caja(c, pos, yaw, col, rot_extra=None, rel=None):
        lo, hi = c["caja"]; ps = []
        for x, z in ((lo[0], lo[2]), (hi[0], lo[2]), (hi[0], hi[2]), (lo[0], hi[2])):
            r = math.radians(yaw); xr, zr = x*math.cos(r) + z*math.sin(r), -x*math.sin(r) + z*math.cos(r)
            ps.append(px(xr + pos[0], zr + pos[1]))
        d.polygon(ps, fill=col + (110,) if False else col, outline=(40, 28, 20)); d.line(ps + [ps[0]], fill=(40, 28, 20), width=3)
        return ps
    d.rectangle((0, 0, W, H), fill=(226, 217, 190))
    # Lobby 1 de referencia
    for k, col in (("zona_teclado", (206, 196, 168)), ("zona_escenario", (196, 184, 156))):
        lo, hi = L1[k]["caja"]
        pts = [(lo[0], lo[2]), (hi[0], lo[2]), (hi[0], hi[2]), (lo[0], hi[2])]
        if k == "zona_teclado": pts = [(-x, 60 - z) for x, z in pts]
        d.polygon([px(*p) for p in pts], fill=col, outline=(120, 108, 90))
    d.text(px(-4, 10), "Escenario / Teclado (Lobby 1)", font=f(22), fill=(90, 74, 58))
    cols = {"muelle": (150, 190, 205), "mirador": (230, 190, 120), "foso": (170, 150, 130), "eco": (150, 135, 160)}
    nom = {"muelle": "Muelle de la Capitana", "mirador": "Mirador (torre)", "foso": "El Foso (subterráneo)", "eco": "Cámara del Eco (subterránea)"}
    for k in ("foso", "eco", "muelle", "mirador"):
        ps = caja(Zs[k], C[k][0], C[k][1], cols[k])
        tx, ty = sum(p[0] for p in ps)/4, sum(p[1] for p in ps)/4
        d.text((tx, ty), nom[k], font=f(24), fill=(40, 28, 20), anchor="mm", stroke_width=3, stroke_fill=(240, 232, 210))
    # referencias: trampilla, Calderón, ejes
    tr = px(-11, -9.5); d.ellipse((tr[0]-9, tr[1]-9, tr[0]+9, tr[1]+9), fill=(255, 214, 120), outline=(0, 0, 0), width=3); d.text((tr[0]+14, tr[1]-30), "Trampilla_Foso", font=f(20), fill=(40, 28, 20), stroke_width=3, stroke_fill=(240, 232, 210))
    ca = px(0, -85); d.ellipse((ca[0]-9, ca[1]-9, ca[0]+9, ca[1]+9), fill=(220, 90, 70), outline=(0, 0, 0), width=3); d.text((ca[0]+14, ca[1]-12), "Calderón (0, 42, -85)", font=f(20), fill=(40, 28, 20), stroke_width=3, stroke_fill=(240, 232, 210))
    mi = px(*C["mirador"][0]); d.line((mi[0], mi[1], ca[0], ca[1]), fill=(220, 90, 70), width=3)
    d.text((W-30, 24), "+Z (plaza) hacia abajo   ·   marco del Lobby 1   ·   posiciones del Muelle y el Mirador = propuesta", font=f(22), fill=(70, 56, 44), anchor="ra")
    guardar(rotulo(im, "Composición propuesta del Lobby 2", "el Foso cuelga de la Trampilla_Foso del Escenario; la Cámara del Eco encaja al final de su pasillo; el telescopio del Mirador mira al Calderón"), "24_composicion_plano", 1600)

if __name__ == "__main__":
    for fn in sys.argv[1:]: globals()[fn]()
