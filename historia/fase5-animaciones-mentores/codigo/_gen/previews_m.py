# Compone los JPG para teléfono: héroe con barra de nombre, hoja de vistas (frente/3-4/lado/espalda) y lineup.   cd personajes-mentores && python3 _gen/previews_m.py
import os
from PIL import Image, ImageDraw, ImageFont
R="render"; P="previews"; os.makedirs(P,exist_ok=True)
NOM={"concha":("Doña Concha","susurrona, seca y cariñosa · concha-cabina · Acto I"),
     "tarabita":("Doña Tarabita","brusca por fuera, tierna por dentro · polea y cabina · Acto II"),
     "diapason":("Capitana Diapasón","teatral, ruidosa y leal · diapasón gigante · Acto III"),
     "cantera":("Maruja Cantera","práctica, seca, maternal · martillo y lámpara · Acto IV"),
     "barlovento":("Aníbal Barlovento","manso, lento y filosófico · bufanda al viento · Acto V"),
     "pinta":("Pinta","curiosa y cabezona · la mariquita compañera"),
     "lucero":("Lucero","valiente, tímida, curiosa · la novia con nombre (con voz)"),
     "lucero_muda":("Lucero · sin voz","fieltro en los labios · gestos, tarareo y Pinta")}
INDIV={"barlovento"}
FB="/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"; FR="/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
try: F=ImageFont.truetype(FB,34); F1=ImageFont.truetype(FR,21); F2=ImageFont.truetype(FR,24)
except: F=F1=F2=ImageFont.load_default()
for n,(t,sub) in NOM.items():
    im=Image.open(f"{R}/{n}_heroe.png").convert("RGB"); im.thumbnail((1100,1300))
    d=ImageDraw.Draw(im); d.rectangle((0,im.height-96,im.width,im.height),fill=(20,14,10)); d.text((24,im.height-88),t,font=F,fill=(240,225,200)); d.text((24,im.height-40),sub,font=F1,fill=(200,180,150))
    im.save(f"{P}/{n}_heroe.jpg",quality=86)
    vs=[Image.open(f"{R}/tmp/{n}_{v}.png").convert("RGBA") for v in ("frente","34","lado","atras")]
    bx=[a.getbbox() for a in vs]
    sheet=Image.new("RGB",(520*2,680*2+60),(34,28,24))
    x0=min(b[0] for b in bx); y0=min(b[1] for b in bx); x1=max(b[2] for b in bx); y1=max(b[3] for b in bx)
    for i,a in enumerate(vs):
        if n in INDIV: b=bx[i]; c=a.crop((b[0]-20,b[1]-20,b[2]+20,b[3]+20))
        else: c=a.crop((x0-20,y0-20,x1+20,y1+20))
        sc=min(500/c.width,620/c.height); c=c.resize((max(1,int(c.width*sc)),max(1,int(c.height*sc))),Image.LANCZOS)
        bg=Image.new("RGB",(520,640),(58,48,42)); bg.paste(c,((520-c.width)//2,640-c.height-6),c)
        sheet.paste(bg,((i%2)*520,60+(i//2)*680))
    d=ImageDraw.Draw(sheet); d.text((20,14),t+" · frente / 3/4 / lado / espalda",font=F2,fill=(240,225,200))
    sheet.save(f"{P}/{n}_vistas.jpg",quality=86)
if os.path.exists(f"{P}/lineup_raw.png"):
    l=Image.open(f"{P}/lineup_raw.png").convert("RGB"); l.thumbnail((1800,1100)); l.save(f"{P}/lineup.jpg",quality=86)
print("PREVIEWS OK")
