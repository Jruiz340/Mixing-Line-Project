# Variants (pressed / selected) + 9-slice metadata for ui_png pieces
import json, os, shutil
from PIL import Image, ImageFilter, ImageEnhance, ImageChops
OUT="/workspace/tienda-cabana/ui_png"; RAW=f"{OUT}/_raw"
meta=json.load(open(f"{RAW}/meta.json"))
def pressed(im):
    W,H=im.size; rgb=ImageEnhance.Brightness(im.convert("RGBA")).enhance(0.84)
    s=rgb.resize((int(W*0.965),int(H*0.965)),Image.LANCZOS); o=Image.new("RGBA",(W,H),(0,0,0,0)); o.alpha_composite(s,((W-s.width)//2,(H-s.height)//2+int(H*0.02))); return o
def selected(im,col=(255,206,84)):
    W,H=im.size; pad=18; big=Image.new("RGBA",(W+2*pad,H+2*pad),(0,0,0,0)); big.alpha_composite(im,(pad,pad))
    a=big.split()[3].filter(ImageFilter.MaxFilter(15)).filter(ImageFilter.GaussianBlur(6))
    glow=Image.new("RGBA",big.size,col+(0,)); glow.putalpha(a.point(lambda v:min(255,int(v*1.4))))
    glow.alpha_composite(big); return glow
SLICE_BORDER={ "pestana":0.25,"pestana_seleccionada":0.25,"tarjeta_item":0.25,"boton":0.25,"boton_principal":0.25,"boton_volver":0.25,
  "panel_info":0.25,"placa_nombre":0.25,"cabecera_estante":0.25,"barra_inferior":0.6,"estante_fondo":0.7,"panel_monedas":None}
out={}
for name,m in meta.items():
    src=f"{RAW}/{name}.png"; im=Image.open(src).convert("RGBA")
    bb=im.getbbox(); im=im.crop(bb)   # trim empty margin
    im.save(f"{OUT}/{name}.png"); W,H=im.size
    e=dict(archivo=f"ui_png/{name}.png",tamano_px=[W,H],px_por_stud=m["px_por_stud"])
    b=SLICE_BORDER.get(name)
    if b:
        px=int(round(b*m["px_por_stud"]))+8
        e["slice_center"]=[px,px,W-px,H-px]; e["nota_9slice"]="ScaleType=Slice, SliceCenter=Rect.new(%d,%d,%d,%d)"%(px,px,W-px,H-px)
    else: e["nota_9slice"]="Sin 9-slice: usar ScaleType=Fit (tiene detalles que no deben estirarse)"
    out[name]=e
    if name in("pestana","tarjeta_item","boton","boton_principal","boton_volver","pestana_seleccionada"):
        pressed(im).save(f"{OUT}/{name}_presionado.png"); out[name+"_presionado"]=dict(e,archivo=f"ui_png/{name}_presionado.png")
    if name in("tarjeta_item","pestana"):
        s=selected(im); s.save(f"{OUT}/{name}_seleccion_brillo.png")
        out[name+"_seleccion_brillo"]=dict(archivo=f"ui_png/{name}_seleccion_brillo.png",tamano_px=list(s.size),nota_9slice="Capa de brillo dorado para poner detrás de la pieza seleccionada (18 px de margen extra por lado); ScaleType=Fit")
for f in ("fondo_tienda_1920x1080.png",):
    if os.path.exists(f"{OUT}/{f}"): out["fondo_tienda"]=dict(archivo=f"ui_png/{f}",tamano_px=list(Image.open(f"{OUT}/{f}").size),nota_9slice="Fondo completo sin placas, renderizado con la cámara UI: los rectángulos de ui_rects aplican directo. ScaleType=Fit en un contenedor 16:9")
json.dump(out,open(f"{OUT}/ui_png_index.json","w"),indent=1,ensure_ascii=False)
shutil.rmtree(RAW); print(len(out),"pieces")
