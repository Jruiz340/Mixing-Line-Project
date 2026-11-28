import os
from PIL import Image, ImageDraw, ImageFont
R="render"; P="previews"; os.makedirs(P,exist_ok=True)
NOM={"sordina":"Don Sordina","raso":"Raso","plomo":"Plomo","polilla":"Polilla","batuta":"Madama Batuta","batuta_dormida":"Batuta dormida (estatua)"}
try: F=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",34); F2=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",24)
except: F=F2=ImageFont.load_default()
for n,t in NOM.items():
    im=Image.open(f"{R}/{n}_heroe.png").convert("RGB"); im.thumbnail((1100,1300))
    d=ImageDraw.Draw(im); d.rectangle((0,im.height-70,im.width,im.height),fill=(20,14,10)); d.text((24,im.height-56),t,font=F,fill=(240,225,200))
    im.save(f"{P}/{n}_heroe.jpg",quality=86)
    vs=[Image.open(f"{R}/tmp/{n}_{v}.png").convert("RGBA") for v in ("frente","34","lado","atras")]
    bx=[a.getbbox() for a in vs]; x0=min(b[0] for b in bx); y0=min(b[1] for b in bx); x1=max(b[2] for b in bx); y1=max(b[3] for b in bx)
    cw=x1-x0+40; ch=y1-y0+40; sc=min(520/cw,640/ch)
    sheet=Image.new("RGB",(520*2,680*2+60),(34,28,24))
    for i,a in enumerate(vs):
        c=a.crop((x0-20,y0-20,x1+20,y1+20)); c=c.resize((int(c.width*sc),int(c.height*sc)),Image.LANCZOS)
        bg=Image.new("RGB",(520,640),(58,48,42)); bg.paste(c,((520-c.width)//2,640-c.height),c)
        sheet.paste(bg,((i%2)*520,60+(i//2)*680))
    d=ImageDraw.Draw(sheet); d.text((20,12),t+" - frente / 3/4 / lado / espalda",font=F2,fill=(240,225,200))
    sheet.save(f"{P}/{n}_vistas.jpg",quality=86)
l=Image.open(f"{P}/lineup_raw.png").convert("RGB"); l.thumbnail((1800,1100)); l.save(f"{P}/lineup.jpg",quality=86)
