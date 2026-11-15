# Procedural, original tileable textures (wood grain, parchment, canvas) - numpy/PIL only.
import numpy as np
from PIL import Image
from scipy import ndimage
OUT="/workspace/tienda-cabana/texturas"; S=512
rng=np.random.default_rng(7)
def tnoise(s,scale,seed):
    r=np.random.default_rng(seed); n=r.random((scale,scale))
    big=np.tile(n,(3,3)); z=ndimage.zoom(big,s/scale,order=3)
    return z[s:2*s,s:2*s]
def fbm(s,seed,oct=5,base=4):
    a=np.zeros((s,s)); w=1; t=0
    for o in range(oct): a+=w*tnoise(s,base*2**o,seed+o); t+=w; w*=0.5
    a/=t; return (a-a.min())/(a.max()-a.min())
def hx(h): return np.array([int(h[i:i+2],16) for i in (1,3,5)],float)
def wood(name,c_dark,c_mid,c_light,seed,rings=26):
    y,x=np.mgrid[0:S,0:S]/S
    warp=fbm(S,seed,5,2)*1.2+fbm(S,seed+20,4,4)*0.25
    xs=ndimage.zoom(np.tile(rng.random(32),3),S*3/96,order=3)[S:2*S][None,:]
    g=np.sin((x*rings+warp*1.3+xs*1.5)*2*np.pi)*0.5+0.5          # grain lines run vertically (along V)
    g=g**2.2
    fine=fbm(S,seed+40,3,32)
    streak=tnoise(S,64,seed+60); streak=ndimage.zoom(np.tile(rng.random((64,4)),(1,1)),(S/64,S/4),order=1)
    v=np.clip(0.45*g+0.15*fine+0.4*(fbm(S,seed+80,4,3)),0,1)
    # knots
    for _ in range(2):
        cx,cy=rng.random(2); r=rng.uniform(0.03,0.05)
        dx=np.minimum(abs(x-cx),1-abs(x-cx)); dy=np.minimum(abs(y-cy),1-abs(y-cy))*0.45
        d=np.sqrt(dx**2+dy**2); k=np.clip(1-d/r,0,1)
        v=np.clip(v+0.6*k*(np.sin(d*120)*0.5+0.5),0,1)
    A,B,C=hx(c_dark),hx(c_mid),hx(c_light)
    lo=np.clip(v*2,0,1)[...,None]; hi=np.clip(v*2-1,0,1)[...,None]
    img=np.where(v[...,None]<0.5, A+(B-A)*lo, B+(C-B)*hi)
    img*= (0.92+0.08*fbm(S,seed+90,3,8))[...,None]
    Image.fromarray(np.clip(img,0,255).astype(np.uint8)).save(f"{OUT}/{name}.png"); print(name)
wood("Tex_Madera_Oscura","#2A1C14","#3E2A1F","#5A3E2C",1)
wood("Tex_Madera_Media","#4E3828","#6B4F3A","#86664C",2)
wood("Tex_Madera_Clara","#6E4729","#8B5E3C","#A9784F",3)
wood("Tex_Madera_Corte","#9C7448","#C4965F","#DDB27A",4,rings=40)
def paper(name,base,seed,fib=True):
    n=fbm(S,seed,6,4); f=fbm(S,seed+5,3,48)
    b=hx(base); img=b*(0.9+0.12*n[...,None])*(0.97+0.05*f[...,None])
    Image.fromarray(np.clip(img,0,255).astype(np.uint8)).save(f"{OUT}/{name}.png"); print(name)
paper("Tex_Pergamino","#EAD9B5",11)
def canvas(name,c1,seed):
    y,x=np.mgrid[0:S,0:S]
    weave=(np.sin(x*np.pi/2)*np.sin(y*np.pi/2))*0.5+0.5
    n=fbm(S,seed,4,6); b=hx(c1)
    img=b*(0.88+0.07*weave[...,None]+0.1*n[...,None])
    Image.fromarray(np.clip(img,0,255).astype(np.uint8)).save(f"{OUT}/{name}.png"); print(name)
canvas("Tex_Lona_Crema","#E6D7B4",21); canvas("Tex_Lona_Verde","#4E7A3E",22)
