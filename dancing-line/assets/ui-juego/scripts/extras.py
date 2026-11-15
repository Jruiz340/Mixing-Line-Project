import sys,os,json; sys.path.insert(0,os.path.dirname(__file__))
from ui import *
import pantallas as P
OUT=f"{ROOT}/mockups"
def label(d,xy,s,size=28,fill=(244,230,204),anchor="mm",w="SemiBold"): d.text(xy,s,font=font("fredoka",size,w),fill=fill,anchor=anchor)
def phone():
    W,H=2376,1080; s=0.42; fw,fh=int(W*s),int(H*s)
    sheet=Image.new("RGBA",(fw+160,2*fh+300),(24,20,18,255)); d=ImageDraw.Draw(sheet)
    label(d,(sheet.width//2,46),"Prueba en celular: pantalla real 2376×1080 (22:9, como tus capturas)",34)
    label(d,(sheet.width//2,88),"Rojo = botones de Roblox (no tocar) · Verde = zona táctil de 44 pt o más",22,(196,174,144),w="Medium")
    for k,(name,els,world) in enumerate([("HUD (ofertas abiertas)",P.hud(True,False),True),("Menú · Niveles",P.niveles(),False)]):
        cv=render(els,W,H,world); dd=ImageDraw.Draw(cv)
        # roblox topbar mock
        dd.ellipse((135,30,244,139),fill=(255,255,255,235)); dd.rounded_rectangle((262,30,608,139),radius=54,fill=(255,255,255,235))
        dd.rectangle(P.TOPBAR[:2]+P.TOPBAR[2:],outline=(255,70,70),width=6)
        for e in els:
            if e["t"] in("btn","toggle","slider") :
                x,y,w,h=resolve(e["r"],e["a"],W); nw,nh=max(w,P.HIT_MIN),max(h,P.HIT_MIN); dd.rectangle((x-(nw-w)//2,y-(nh-h)//2,x-(nw-w)//2+nw,y-(nh-h)//2+nh),outline=(90,255,140),width=3)
        y0=130+k*(fh+80); m=Image.new("L",(fw,fh),0); ImageDraw.Draw(m).rounded_rectangle((0,0,fw-1,fh-1),radius=60,fill=255)
        d.rounded_rectangle((80-18,y0-18,80+fw+18,y0+fh+18),radius=76,fill=(6,6,8)); sheet.paste(cv.resize((fw,fh),Image.LANCZOS),(80,y0),m)
        label(d,(sheet.width//2,y0+fh+40),name,26)
    sheet.convert("RGB").save(f"{OUT}/10_prueba_movil.png")
def antes_despues():
    pairs=[("01_inicio_hud.jpg","01_hud_ofertas_abiertas.png","Inicio / HUD"),("04_niveles.jpg","03_niveles.png","Niveles"),("02_records.jpg","04_records.png","Récords"),
           ("03_comunidad.jpg","05_comunidad.png","Comunidad"),("06_editor.jpg","06_editor_arriba.png","Editor"),("05_editor_lista.jpg","07_editor_lista.png","Editor · lista"),("07_perfil.jpg","08_perfil.png","Perfil")]
    tw=760; th=int(tw*1080/1920); bw=int(th*2376/1080)
    sh=Image.new("RGBA",(bw+tw+120,len(pairs)*(th+70)+140),(24,20,18,255)); d=ImageDraw.Draw(sh)
    label(d,(40+bw//2,70),"ANTES",34,(196,174,144)); label(d,(80+bw+tw//2,70),"DESPUÉS",34,(226,176,74))
    for i,(a,b,n) in enumerate(pairs):
        y=120+i*(th+70); A=Image.open(f"{ROOT}/ref/{a}").convert("RGBA").resize((bw,th),Image.LANCZOS); B=Image.open(f"{OUT}/{b}").convert("RGBA").resize((tw,th),Image.LANCZOS)
        sh.alpha_composite(A,(40,y)); sh.alpha_composite(B,(80+bw,y)); label(d,(sh.width//2,y+th+28),n,24,w="Medium")
    sh.convert("RGB").save(f"{OUT}/09_antes_despues.png")
def contact():
    idx=json.load(open(f"{ROOT}/ui_png/ui_png_index.json")); files=[(n,e["archivo"],e) for n,e in idx.items()]+[(f[:-4],f"iconos/{f}",None) for f in sorted(os.listdir(f"{ROOT}/iconos"))]
    cols=8; cw,ch=240,190; rows=(len(files)+cols-1)//cols; sh=Image.new("RGBA",(cols*cw,rows*ch+90),(34,30,28,255)); d=ImageDraw.Draw(sh)
    label(d,(sh.width//2,45),f"Biblioteca de componentes · {len(files)} PNG (íconos blancos: se tiñen con ImageColor3)",30)
    for i,(n,p,e) in enumerate(files):
        x=(i%cols)*cw; y=90+(i//cols)*ch
        for yy in range(y+6,y+ch-44,14):
            for xx in range(x+6,x+cw-6,14):
                if ((xx-x)//14+(yy-y)//14)%2==0: d.rectangle((xx,yy,xx+13,yy+13),fill=(44,40,38))
        im=Image.open(f"{ROOT}/{p}").convert("RGBA"); k=min((cw-20)/im.width,(ch-56)/im.height,1.0); t=im.resize((max(1,int(im.width*k)),max(1,int(im.height*k))),Image.LANCZOS)
        if e is None: k2=min(1,72/im.width); t=im.resize((72,72),Image.LANCZOS)
        sh.alpha_composite(t,(x+(cw-t.width)//2,y+6+(ch-50-t.height)//2))
        label(d,(x+cw//2,y+ch-30),n,15); label(d,(x+cw//2,y+ch-12),f"{im.width}×{im.height}"+(" · 9-slice" if e and e.get("slice_center") else ""),12,(150,140,130),w="Medium")
    sh.convert("RGB").save(f"{OUT}/11_piezas_png.png")
def sistema():
    W,H=1920,1640; cv=Image.new("RGBA",(W,H),c("fondo")); d=ImageDraw.Draw(cv)
    draw_text(cv,(80,48,1200,64),"Sistema de diseño · UI del juego","display"); draw_text(cv,(80,116,1600,32),"Madera de cabaña tranquila · 2 acentos (oro y verde) + rojo solo para borrar · rejilla de 8 px · ornamento solo en el panel principal","cuerpo","texto_2")
    draw_text(cv,(80,184,600,24),"COLORES","etiqueta","oro")
    keys=[k for k in COL if k not in("plata","bronce")]
    for i,k in enumerate(keys):
        x=80+(i%8)*224; y=220+(i//8)*150
        d.rounded_rectangle((x,y,x+200,y+80),radius=16,fill=c(k),outline=c("linea"),width=2)
        draw_text(cv,(x,y+88,200,26),k,"pie","texto_1"); draw_text(cv,(x,y+112,200,22),COL[k][0],"pie","texto_3",size=17)
    draw_text(cv,(80,540,600,24),"ESCALA TIPOGRÁFICA (Fredoka · Roblox: FredokaOne + BuilderSans)","etiqueta","oro")
    y=580
    for n,sz,wt,lh,use in TYPE:
        draw_text(cv,(80,y,180,lh),n,"pie","texto_3"); draw_text(cv,(260,y,700,lh),"Primera Luz 105 BPM" if n!="etiqueta" else "NIVEL 1 · MONTAÑAS",n,"texto_1")
        draw_text(cv,(980,y,600,lh),f"{sz}/{lh} px · {wt} · {use}","pie","texto_2"); y+=lh+14
    draw_text(cv,(80,y+16,600,24),"ESPACIADO (rejilla de 8 px)","etiqueta","oro")
    x=80
    for s in SPACE:
        d.rectangle((x,y+56,x+s,y+56+s),fill=c("oro")); draw_text(cv,(x,y+56+max(s,8)+6,80,24),str(s),"pie","texto_2"); x+=s+48
    draw_text(cv,(700,y+16,600,24),"RADIOS","etiqueta","oro")
    for i,(n,r) in enumerate(RADIUS.items()):
        xx=700+i*150; d.rounded_rectangle((xx,y+56,xx+120,y+120),radius=min(r,32),outline=c("texto_2"),width=2); draw_text(cv,(xx,y+126,140,24),f"{n} {r if r<999 else ''}","pie","texto_2")
    yc=y+190; draw_text(cv,(80,yc,600,24),"COMPONENTES","etiqueta","oro")
    els=[P.btn("a","L",(80,yc+40,280,96),"boton_primario",text="Primario",icon="jugar"),P.btn("b","L",(384,yc+40,280,96),"boton_secundario",text="Secundario",icon="copiar"),
         P.btn("c","L",(688,yc+40,280,96),"boton_fantasma",text="Fantasma",icon="mas"),P.btn("d","L",(992,yc+40,280,96),"boton_destructivo",text="Borrar",icon="papelera"),
         P.btn("e","L",(1296,yc+40,280,96),"boton_primario",text="Desactivado",state="desactivado",color="texto_3"),
         P.E("t1","toggle","L",(1608,yc+60,96,56),value=True),P.E("t2","toggle","L",(1720,yc+60,96,56),value=False),
         P.E("s","slider","L",(80,yc+200,400,16),value=0.6),P.E("p","barra","L",(528,yc+202,400,12),value=0.85),
         P.E("ch1","chip","L",(976,yc+188,120,40),piece="chip_exito",text="Tuya",icon="check",color="verde"),P.E("ch2","chip","L",(1112,yc+188,120,40),piece="chip_oro",text="-50 %",color="oro"),
         P.E("ch3","chip","L",(1248,yc+188,120,40),piece="chip_neutro",text="Nuevo",color="texto_2"),
         P.img("in","L",(1400,yc+172,416,72),"campo_texto"),P.txt("inp","L",(1424,yc+172,380,72),"Código (ABC-123)","cuerpo","texto_3"),
         P.img("r1","L",(80,yc+280,72,72),"insignia_rango_1"),P.txt("r1t","L",(80,yc+280,72,72),"01","h3","oscuro","c"),P.img("r2","L",(168,yc+280,72,72),"insignia_rango_2"),P.img("r3","L",(256,yc+280,72,72),"insignia_rango_3"),
         P.img("st","L",(368,yc+268,208,112),"tarjeta_dato"),P.txt("stl","L",(384,yc+280,180,24),"PARTIDAS","etiqueta","texto_3"),P.txt("stv","L",(384,yc+316,180,48),"239","h2"),
         P.btn("ic","L",(608,yc+260,128,128),"boton_icono",text="Tienda",icon="tienda",style="pie",layout="vertical"),
         P.img("tb","L",(768,yc+272,560,104),"fila_lista"),P.txt("tbt","L",(792,yc+272,400,104),"Fila de lista","h3"),
         P.img("pt","L",(1360,yc+272,176,104),"pestana_seleccionada"),P.btn("ptb","L",(1360,yc+272,176,104),None,text="Récords",icon="records",style="pie",layout="vertical",color="oro",icon_tint="oro"),P.img("pti","L",(1424,yc+364,48,6),"indicador_pestana"),
         P.E("av","avatar","L",(1576,yc+276,96,96))]
    for e in els: render_el(cv,e,W)
    draw_text(cv,(80,H-60,1760,32),"Reglas: 1 botón primario (oro) por pantalla · el verde solo significa éxito/tuyo/activado · rojo solo para borrar · íconos de línea 10 px a 128 · mínimo 44 pt táctil","pie","texto_2")
    cv.convert("RGB").save(f"{OUT}/12_sistema_diseno.png")
def diagram(name,els,world):
    cv=render(els,world=world); cv=Image.alpha_composite(cv,Image.new("RGBA",cv.size,(0,0,0,160))); d=ImageDraw.Draw(cv); f=font("fredoka",14,"SemiBold")
    d.rectangle(P.TOPBAR,outline=(255,70,70),width=3); d.text((8,8),"zona Roblox",font=f,fill=(255,90,90))
    cols={"L":(110,220,255),"C":(255,214,90),"R":(140,240,140),"FULL":(200,170,255)}
    for e in els:
        if e["t"] in ("ico",) or e["a"]=="FULL": continue
        x,y,w,h=e["r"]; col=cols[e["a"]]; d.rectangle((x,y,x+w,y+h),outline=col,width=1)
        if w>=120 and h>=40 and e["t"] in ("img","btn","foto","toggle","slider","input","chip","barra"):
            s=f"{x/1920:.3f},{y/1080:.3f},{w/1920:.3f},{h/1080:.3f}"; tw=max(d.textlength(e["n"],font=f),d.textlength(s,font=f))
            d.rectangle((x+2,y+2,x+6+tw,y+38),fill=(0,0,0,200)); d.text((x+4,y+3),f"{e['n']} [{e['a']}]",font=f,fill=col); d.text((x+4,y+20),s,font=f,fill=(230,230,230))
    d.rectangle((0,1044,1920,1080),fill=(0,0,0,230)); d.text((960,1062),f"{name}: nombre [ancla L/C/R] + UDim2.fromScale(x, y, ancho, alto) en lienzo 1920×1080. En pantallas más anchas: L se queda a la izquierda, R a la derecha, C centrado.",font=font("fredoka",19,"Medium"),fill=(244,230,204),anchor="mm")
    cv.convert("RGB").save(f"{OUT}/{name}.png")
if __name__=="__main__":
    phone(); antes_despues(); contact(); sistema()
    for i,(n,f) in enumerate(P.SCREENS):
        if n in ("07b_editor_menu_opciones","07c_editor_confirmar_borrar"): continue
        diagram("13_diagrama_"+n[3:] if n[2]=="_" else "13_diagrama_"+n,f(),"hud" in n)
    print("ok")
