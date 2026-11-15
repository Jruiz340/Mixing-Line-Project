import json
from PIL import Image, ImageDraw, ImageFont
OUT="/workspace/tienda-cabana"; R=f"{OUT}/renders"
LIL="/usr/share/fonts/truetype/sand-box/google/Lilita One/LilitaOne-Regular.ttf"; F=lambda s: ImageFont.truetype(LIL,s)
rects=json.load(open(f"{OUT}/scripts/ui_rects.json")); proj=json.load(open(f"{OUT}/scripts/proj_front.json"))
# 10: names + rects on the plain UI-camera render
im=Image.open(f"{R}/01_frontal_camara_ui.png").convert("RGB"); W,H=im.size; ov=Image.new("RGBA",im.size,(0,0,0,0)); d=ImageDraw.Draw(ov)
COL={"TextButton":(255,80,60),"ImageButton":(255,80,60),"TextLabel":(60,160,255),"ViewportFrame":(80,220,120)}
for n,r in rects.items():
    x0,y0,x1,y1=r["x"]*W,r["y"]*H,(r["x"]+r["w"])*W,(r["y"]+r["h"])*H; c=COL.get(r["ui"],(255,255,0))
    d.rectangle([x0,y0,x1,y1],outline=c+(255,),width=4,fill=c+(40,))
    t=n; f=F(22); tw=d.textlength(t,font=f); d.rectangle([x0,y0,x0+tw+12,y0+30],fill=(20,14,10,215)); d.text((x0+6,y0+3),t,font=f,fill=(255,255,255,255))
for n in ["Lantern_Glow","Arch_Keystone","Shelf_Backboard","Counter_Top","Awning_Verde","Frame_Posts","Sign_Title_Text","Preview_Pedestal","Decor_Compass","Decor_Sack"]:
    if n not in proj: continue
    x,y=proj[n][0]*W,(1-proj[n][1])*H; f=F(20); tw=d.textlength(n,font=f)
    d.ellipse([x-6,y-6,x+6,y+6],fill=(255,220,0,255)); d.rectangle([x+8,y-14,x+tw+20,y+14],fill=(255,220,0,230)); d.text((x+14,y-11),n,font=f,fill=(30,20,10,255))
im=Image.alpha_composite(im.convert("RGBA"),ov)
d=ImageDraw.Draw(im); d.rectangle([0,H-44,W,H],fill=(20,14,10,230))
d.text((16,H-38),"Rojo = botón (TextButton/ImageButton) · Azul = texto (TextLabel) · Verde = ViewportFrame · Amarillo = mallas de referencia",font=F(24),fill=(255,255,255))
im.convert("RGB").save(f"{R}/10_diagrama_nombres_y_zonas.png")
# 11: phone check (iPhone 14 landscape 844x390 pt @3x)
S=3; PW,PH=844*S,390*S; ph=Image.new("RGB",(PW,PH),(12,12,14)); d=ImageDraw.Draw(ph)
mock=Image.open(f"{R}/07_mock_ui_frontal.png").convert("RGB")
safeL,safeR,safeB=47*S,47*S,21*S
avail_w=PW-safeL-safeR; avail_h=PH-safeB; ch=avail_h; cw=int(ch*16/9)
if cw>avail_w: cw=avail_w; ch=int(cw*9/16)
x0=safeL+(avail_w-cw)//2; y0=0
ph.paste(mock.resize((cw,ch),Image.LANCZOS),(x0,y0))
ov=Image.new("RGBA",ph.size,(0,0,0,0)); o=ImageDraw.Draw(ov)
o.rectangle([0,0,safeL,PH],fill=(255,0,0,60)); o.rectangle([PW-safeR,0,PW,PH],fill=(255,0,0,60)); o.rectangle([0,PH-safeB,PW,PH],fill=(255,0,0,60))
o.rounded_rectangle([8,PH//2-95*S//2,8+30*S,PH//2+95*S//2],40,fill=(0,0,0,255))  # notch (landscape, left)
o.rounded_rectangle([PW//2-70*S,PH-9*S,PW//2+70*S,PH-6*S],6,fill=(240,240,240,200))  # home indicator
o.rounded_rectangle([safeL+12*S,10*S,safeL+52*S,50*S],22,outline=(255,255,255,200),width=5); o.text((safeL+12*S,52*S),'menú Roblox',font=F(30),fill=(255,255,255,220))
ptpx=ch/1080
for n,r in rects.items():
    if r["ui"] not in("TextButton","ImageButton"): continue
    hpt=r["h"]*ch/S; col=(60,220,90,255) if hpt>=44 else (255,190,40,255)
    bx=[x0+r["x"]*cw,y0+r["y"]*ch,x0+(r["x"]+r["w"])*cw,y0+(r["y"]+r["h"])*ch]; o.rectangle(bx,outline=col,width=5)
    o.text((bx[0]+6,bx[3]-34),f"{hpt:.0f} pt",font=F(30),fill=col,stroke_width=3,stroke_fill=(0,0,0,255))
ph=Image.alpha_composite(ph.convert("RGBA"),ov).convert("RGB")
fr=Image.new("RGB",(PW+120,PH+260),(235,232,226)); fr.paste(ph,(60,60)); d=ImageDraw.Draw(fr)
d.text((60,PH+80),"Prueba en teléfono: iPhone 14 horizontal (844×390 pt). Contenedor 16:9 dentro del área segura (rojo = zonas no seguras).",font=F(44),fill=(40,30,20))
d.text((60,PH+140),"Verde = alto visible de 44 pt o más · Naranja = menos de 44 pt (usar la zona táctil ampliada hx/hy/hw/hh de TiendaUIConfig).",font=F(44),fill=(40,30,20))
fr.save(f"{R}/11_prueba_movil.png"); print("ok")
