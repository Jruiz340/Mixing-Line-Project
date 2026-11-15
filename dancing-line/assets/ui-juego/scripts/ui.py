# Renderer: element lists -> image (simulates the Roblox build: 9-slice, anchors, tinted icons)
import sys,os,json; sys.path.insert(0,os.path.dirname(__file__))
from ds import *
IDX=json.load(open(f"{ROOT}/ui_png/ui_png_index.json"))
_c={}
def load(p):
    if p not in _c: _c[p]=Image.open(p).convert("RGBA")
    return _c[p]
def colr(n,a=255):
    if n=="oscuro": return (42,29,21,a)
    if n in ("plata","bronce"): return {"plata":(169,163,154,a),"bronce":(176,122,82,a)}[n]
    return c(n,a)
def resolve(r,a,W):
    x,y,w,h=r
    if a=="R": x+=W-1920
    elif a=="C": x+=(W-1920)//2
    elif a=="FULL": return (0,y,W,h)
    return (x,y,w,h)
def piece(cv,name,r,state=None):
    e=IDX[name]; path=f"{ROOT}/ui_png/{name}{'_'+state if state else ''}.png"; im=load(path); p=e["pad_px"]; x,y,w,h=r
    tw,th=w+2*p,h+2*p
    if e["scale_type"]=="Slice": out=nine_slice(im,e["slice_center"],tw,th,1.0)
    elif e["scale_type"]=="Crop":
        k=max(tw/im.width,th/im.height); out=im.resize((int(im.width*k)+1,int(im.height*k)+1),Image.LANCZOS); ox=(out.width-tw)//2; out=out.crop((ox,0,ox+tw,th))
    elif e["scale_type"]=="Stretch": out=im.resize((max(1,tw),max(1,th)),Image.LANCZOS)
    else:
        k=min(tw/im.width,th/im.height); out=im.resize((max(1,int(im.width*k)),max(1,int(im.height*k))),Image.LANCZOS); cv.alpha_composite(out,(x-p+(tw-out.width)//2,y-p+(th-out.height)//2)); return
    cv.alpha_composite(out,(x-p,y-p))
def icon(cv,name,r,tint="texto_1"):
    x,y,w,h=r; im=load(f"{ROOT}/iconos/ic_{name}.png").resize((w,h),Image.LANCZOS)
    col=Image.new("RGBA",im.size,colr(tint)); col.putalpha(im.split()[3]); cv.alpha_composite(col,(x,y))
def tlen(d,s,f,track=0): return d.textlength(s,font=f)+track*max(0,len(s)-1)
def draw_text(cv,r,s,style="cuerpo",color="texto_1",align="l",size=None,strike=False,wrapit=False):
    d=ImageDraw.Draw(cv); x,y,w,h=r; sz=size or TY[style][1]; f=F(style,sz); track=1.5 if style=="etiqueta" else 0
    col=colr(color)
    if wrapit:
        lines=wrap(d,s,f,w); lh=TY[style][3]; y0=y+(h-lh*len(lines))/2+lh/2
        for i,l in enumerate(lines):
            xx=x if align=="l" else (x+(w-tlen(d,l,f))/2 if align=="c" else x+w-tlen(d,l,f))
            text(d,(xx,y0+i*lh),l,f,col,"lm",shadow=False)
        return
    while tlen(d,s,f,track)>w and sz>10: sz-=1; f=F(style,sz)
    tw=tlen(d,s,f,track); xx=x if align=="l" else (x+(w-tw)/2 if align=="c" else x+w-tw); yy=y+h/2
    if track:
        for ch in s: d.text((xx,yy),ch,font=f,fill=col,anchor="lm"); xx+=d.textlength(ch,font=f)+track
    else: text(d,(xx,yy),s,f,col,"lm",shadow=False)
    if strike: d.line([(x if align=="l" else xx, yy+1),(x+tw if align=="l" else xx+tw,yy+1)],fill=col,width=2)
    return tw
def price(cv,r,amount,style,color):
    d=ImageDraw.Draw(cv); x,y,w,h=r; f=F(style); s=int(TY[style][1]*1.0); tw=tlen(d,str(amount),f); tot=s+8+tw; x0=x+(w-tot)/2
    piece(cv,"slot_robux",(int(x0),int(y+(h-s)/2),s,s)); d.text((x0+s/2,y+h/2),"R$",font=F("etiqueta",int(s*0.36)),fill=(200,170,110),anchor="mm")
    draw_text(cv,(int(x0+s+8),y,int(tw+4),h),str(amount),style,color,"l")
def render_el(cv,e,W):
    t=e["t"]; r=resolve(e["r"],e["a"],W); x,y,w,h=r
    if t=="img": piece(cv,e["piece"],r,e.get("state"))
    elif t=="ico": icon(cv,e["icon"],r,e["tint"])
    elif t=="txt": draw_text(cv,r,e["text"],e["style"],e["color"],e["align"],e.get("size"),e.get("strike",False),e.get("wrap",False))
    elif t=="btn":
        if e["piece"]: piece(cv,e["piece"],r,e.get("state"))
        col=e["color"]; tint=e.get("icon_tint",col); lay=e.get("layout","h")
        if e.get("price") is not None: price(cv,r,e["price"],e["style"],col); return
        if lay=="vertical":
            s=int(min(48,h*0.38)); icon(cv,e["icon"],(x+(w-s)//2,y+int(h*0.18),s,s),tint); draw_text(cv,(x+4,y+int(h*0.62),w-8,int(h*0.26)),e["text"],e["style"],col,"c"); return
        s=int(min(40,h*0.40)) if e["icon"] else 0
        if lay=="left":
            icon(cv,e["icon"],(x+16,y+(h-s)//2,s,s),tint); draw_text(cv,(x+16+s+16,y,w-s-48,h),e["text"],e["style"],col,"l"); return
        d=ImageDraw.Draw(cv); f=F(e["style"]); tw=tlen(d,e["text"],f) if e["text"] else 0
        sub=e.get("sub"); sw=tlen(d,sub,F("pie"))+12 if sub else 0; trail=e.get("trail"); trw=24+12 if trail else 0
        gap=12 if (s and tw) else 0; tot=s+gap+tw+sw+trw
        x0=x+(w-tot)/2 if not (sub or trail) else x+20
        if s: icon(cv,e["icon"],(int(x0),y+(h-s)//2,s,s),tint)
        if tw: draw_text(cv,(int(x0+s+gap),y,int(tw+2),h),e["text"],e["style"],col,"l")
        if sub: draw_text(cv,(int(x0+s+gap+tw+12),y,int(sw),h),sub,"pie","texto_2","l")
        if trail: icon(cv,trail,(x+w-20-24,y+(h-24)//2,24,24),"texto_2")
    elif t=="chip":
        piece(cv,e["piece"],r); d=ImageDraw.Draw(cv); f=F("pie"); tw=tlen(d,e["text"],f); s=18 if e.get("icon") else 0; tot=tw+(s+6 if s else 0); x0=x+(w-tot)/2
        if s: icon(cv,e["icon"],(int(x0),y+(h-s)//2,s,s),e["color"])
        draw_text(cv,(int(x0+(s+6 if s else 0)),y,int(tw+2),h),e["text"],"pie",e["color"],"l")
    elif t=="avatar":
        piece(cv,"avatar_vacio",(x+2,y+2,w-4,h-4)); piece(cv,"avatar_aro",r)
    elif t=="estrellas":
        s=h
        for k in range(e["max"]): icon(cv,"estrella" if k<e["value"] else "estrella_vacia",(x+k*(s+4),y,s,s),"oro" if k<e["value"] else "texto_3")
    elif t=="barra":
        piece(cv,"progreso_pista",r); fw=int(w*e["value"])
        if fw>=h: piece(cv,"progreso_relleno",(x,y,fw,h))
    elif t=="toggle":
        piece(cv,"toggle_pista_on" if e["value"] else "toggle_pista_off",r); k=h-12; kx=x+w-6-k if e["value"] else x+6; piece(cv,"toggle_perilla",(kx,y+6,k,k))
    elif t=="slider":
        piece(cv,"slider_pista",r); fw=int(w*e["value"]); piece(cv,"slider_relleno",(x,y,fw,h)); k=40; piece(cv,"slider_perilla",(x+fw-k//2,y+h//2-k//2,k,k))
    elif t=="input":
        draw_text(cv,r,e["placeholder"],e["style"],"texto_3","l")
    elif t=="velo":
        cv.alpha_composite(Image.new("RGBA",(w,h),(8,5,3,165)),(x,y))
    elif t=="foto":
        im=load(f"{ROOT}/ejemplos/{e['file']}"); k=max(w/im.width,h/im.height); im=im.resize((int(im.width*k)+1,int(im.height*k)+1),Image.LANCZOS)
        ox,oy=(im.width-w)//2,(im.height-h)//2; im=im.crop((ox,oy,ox+w,oy+h)); m=Image.new("L",(w,h),0); ImageDraw.Draw(m).rounded_rectangle((0,0,w-1,h-1),radius=16,fill=255)
        im.putalpha(m); cv.alpha_composite(im,(x,y)); ImageDraw.Draw(cv).rounded_rectangle((x,y,x+w-1,y+h-1),radius=16,outline=colr("linea"),width=2)
def render(els,W=1920,H=1080,world=False):
    if world:
        bg=load(f"{ROOT}/ejemplos/fondo_mundo.jpg")
        if W!=1920: k=W/1920; bg=bg.resize((W,int(1080*k)),Image.LANCZOS).crop((0,int((1080*k-H)/2),W,int((1080*k-H)/2)+H))
        cv=bg.copy()
    else: cv=Image.new("RGBA",(W,H),c("fondo"))
    sc=[e for e in els if e.get("scroll")]; first=els.index(sc[0]) if sc else None
    for i,e in enumerate(els):
        if first is not None and i==first:
            layer=Image.new("RGBA",(W,H),(0,0,0,0))
            for s in sc: render_el(layer,s,W)
            x,y,w,h=resolve((288,208-16,1344,632+16),"C",W); m=Image.new("L",(W,H),0); md=ImageDraw.Draw(m); md.rectangle((x-24,y,x+w+24,y+h),fill=255)
            for k in range(40): md.line([(x-24,y+h-40+k),(x+w+24,y+h-40+k)],fill=int(255*(1-k/40)))
            a=layer.split()[3]; from PIL import ImageChops; layer.putalpha(ImageChops.multiply(a,m)); cv.alpha_composite(layer)
        if e.get("scroll"): continue
        render_el(cv,e,W)
    return cv
