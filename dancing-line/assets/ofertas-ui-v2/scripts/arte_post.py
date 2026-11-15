# recorta renders Blender -> arte/ (PNG transparente, lado mayor 512; pedestal/estante/cartel más anchos)
from base2 import *
SRC=f"{OR}/render_raw"; DST=f"{OR}/arte"; os.makedirs(DST,exist_ok=True)
MAXW={"pedestal":900,"estante":1400,"cartel":900}
for f in sorted(os.listdir(SRC)):
    n=f[:-4]; im=Image.open(f"{SRC}/{f}").convert("RGBA"); bb=im.split()[3].point(lambda v:255 if v>6 else 0).getbbox(); im=im.crop(bb)
    m=MAXW.get(n,512); k=min(m/im.width,m/im.height,1.0); im=im.resize((int(im.width*k),int(im.height*k)),Image.LANCZOS)
    pad=8; out=Image.new("RGBA",(im.width+2*pad,im.height+2*pad)); out.alpha_composite(im,(pad,pad)); out.save(f"{DST}/arte_{n}.png"); print(n,out.size)
