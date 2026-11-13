# v2 textures: seamless 1024, layered flat-stylized detail (bevel light, AO in gaps, moss, cracks, speckle, engraving)
import numpy as np, math
from PIL import Image, ImageFilter
from scipy.spatial import cKDTree
from scipy import ndimage as ndi
OUT="/workspace/dl-assets-v2/texturas"; N=1024
def hx(h): h=h.lstrip('#'); return np.array([int(h[i:i+2],16) for i in (0,2,4)],np.float32)
def pnoise(seed,freqs=(2,4,8,16),amps=(1,.5,.25,.12)):
    """periodic fourier noise in [0,1]"""
    r=np.random.default_rng(seed); y,x=np.mgrid[0:N,0:N]/N*2*np.pi; out=np.zeros((N,N),np.float32)
    for f,a in zip(freqs,amps):
        for _ in range(4):
            kx,ky=r.integers(-f,f+1,2); ph=r.uniform(0,6.28)
            if kx==0 and ky==0: continue
            out+=a*np.cos(kx*x+ky*y+ph)
    out-=out.min(); return out/out.max()
def wrap_grad(a):
    gx=(np.roll(a,-1,1)-np.roll(a,1,1))/2; gy=(np.roll(a,-1,0)-np.roll(a,1,0))/2; return gx,gy
def wrap_blur(a,s): return ndi.gaussian_filter(a,s,mode='wrap')
def quant(a,steps): return np.round(np.clip(a,0,1)*(steps-1))/(steps-1)
def shade_img(base,light,ao):
    return np.clip(base*(0.55+0.6*light[...,None])*ao[...,None],0,255)

# ------------------------------------------------ 1) Bosque_Camino_Piedras (cobblestone path)
def cobble():
    r=np.random.default_rng(11); n=70
    pts=r.uniform(0,1,(n,2))
    # relax (lloyd-lite) for even stones
    for _ in range(3):
        tiles=np.concatenate([pts+[dx,dy] for dx in (-1,0,1) for dy in (-1,0,1)])
        tr=cKDTree(tiles); g=np.mgrid[0:128,0:128].reshape(2,-1).T/128
        _,ii=tr.query(g); ii%=n
        for k in range(n):
            m=g[ii==k]
            if len(m): 
                c=pts[k]; d=(m-c+0.5)%1-0.5; pts[k]=(c+d.mean(0))%1
    tiles=np.concatenate([pts+[dx,dy] for dx in (-1,0,1) for dy in (-1,0,1)])
    tr=cKDTree(tiles); y,x=np.mgrid[0:N,0:N]; P=np.stack([x.ravel()/N,y.ravel()/N],1)
    d,ii=tr.query(P,k=2); F1=d[:,0].reshape(N,N); F2=d[:,1].reshape(N,N); cell=(ii[:,0]%n).reshape(N,N)
    edge=(F2-F1)*N                         # px distance-ish to border
    warp=pnoise(3,(8,16,32),(1,.6,.3))*6
    e=edge-3.5-warp*0.5                     # gap width w/ irregular chipped border
    stone=e>0
    h=np.clip(e/14,0,1); h=np.sqrt(h)       # beveled dome height
    h=wrap_blur(h,1.5)
    gx,gy=wrap_grad(h*30)
    L=np.array([-0.6,-0.7]); light=np.clip(0.5+(gx*L[0]+gy*L[1])*0.9,0,1)
    light=quant(light,5)*0.85+0.15*light    # stylized banding
    pal=[hx(c) for c in ["#8E8A80","#A39D90","#7D7A73","#B2AB9C","#968B7A","#8A8F93"]]
    cr=np.random.default_rng(5).integers(0,len(pal),n)
    tint=np.random.default_rng(6).uniform(0.9,1.08,n)
    base=np.stack([pal[c] for c in cr])[cell]*tint[cell][...,None]
    sp=pnoise(8,(64,128),(1,1)); base*=(0.94+0.1*sp)[...,None]       # grain
    speck=np.random.default_rng(9).random((N,N)); base[speck>0.985]*=0.75; base[speck<0.01]*=1.15
    # cracks: on 25% stones, thin lines from noise contour
    cn=pnoise(21,(6,12),(1,.5)); cm=pnoise(22,(3,6),(1,.5)); crack=(np.abs(cn-0.5)<0.009)&(cm>0.55)&np.isin(cell,np.where(np.random.default_rng(2).random(n)<0.3)[0])&(e>3)
    ao=np.clip(0.55+e/10,0.55,1.0); ao=wrap_blur(ao,2)
    col=shade_img(base,light,ao)
    col[crack]*=0.55
    # gaps: dirt + moss/grass with variation
    mossn=pnoise(31,(4,8,16),(1,.6,.3))
    dirt=np.stack([hx("#5C4632")]*1,0)[0]*np.ones((N,N,3))*(0.85+0.25*sp[...,None])
    moss=np.where((mossn>0.45)[...,None],hx("#5A7F3A"),hx("#3E6230"))*(0.9+0.2*sp[...,None])
    blade=(np.random.default_rng(4).random((N,N))>0.93)&(mossn>0.4); moss[blade]=hx("#86B04E")
    gap=np.where((mossn>0.35)[...,None],moss,dirt)
    gao=np.clip(0.6+np.clip(-e,0,6)/12,0.6,1)
    gap=gap*gao[...,None]
    # moss creeping onto stone edges
    creep=(e>0)&(e<2.5+4*np.clip(mossn-0.55,0,1)*3)&(mossn>0.55)
    col[creep]=moss[creep]*0.95
    out=np.where(stone[...,None],col,gap)
    return out
# ------------------------------------------------ 2) Templo_Piedra_Losas (temple flagstones)
def losas():
    rows=8; out_h=np.zeros((N,N),np.float32); cell=np.zeros((N,N),np.int32)
    r=np.random.default_rng(7); y,x=np.mgrid[0:N,0:N]
    rh=N//rows; cid=0; dist=np.zeros((N,N),np.float32)
    for ri in range(rows):
        # widths summing to N, offset per row (periodic in x)
        ws=[]; tot=0
        while tot<N:
            w=int(r.choice([128,192,256])); w=min(w,N-tot) if N-tot<128+64 else w
            if N-tot-w<96 and N-tot-w>0: w=N-tot
            ws.append(w); tot+=w
        off=int(r.integers(0,N)); x0=0
        y0=ri*rh; ym=(y>=y0)&(y<y0+rh)
        for w in ws:
            xs=(x-off-x0)%N; m=ym&(xs<w)
            dx=np.minimum(xs,w-1-xs); dy=np.minimum(y-y0,y0+rh-1-y)
            dist[m]=np.minimum(dx,dy)[m]; cell[m]=cid; cid+=1; x0+=w
    n=cid
    warp=pnoise(13,(16,32,64),(1,.5,.3))*5
    corner=pnoise(17,(8,16),(1,.5))
    e=dist-4-warp*0.6
    stone=e>0
    h=np.clip(e/10,0,1)**0.6; h=wrap_blur(h,1.2)
    gx,gy=wrap_grad(h*26); light=np.clip(0.5+(gx*-0.6+gy*-0.7)*0.9,0,1); light=quant(light,5)*0.85+0.15*light
    pal=[hx(c) for c in ["#D9C49A","#CDB487","#E3D1AA","#C4A97A","#D6BD8E"]]
    ci=r.integers(0,len(pal),n); tint=r.uniform(0.92,1.06,n)
    base=np.stack([pal[c] for c in ci])[cell]*tint[cell][...,None]
    g=pnoise(23,(32,64,128),(1,.8,.6)); base*=(0.92+0.14*g)[...,None]
    # dappled weathering stains
    st=pnoise(29,(4,8),(1,.6)); base*=(1-0.12*np.clip((st-0.6)*4,0,1))[...,None]
    # engraved motif on ~35% slabs: concentric squares + center circle (carved = darker groove with lit lower edge)
    eng=np.zeros((N,N),bool)
    chosen=np.where(r.random(n)<0.35)[0]
    for c in chosen:
        m=cell==c
        dd=dist[m]
        groove=((dd>16)&(dd<21))|((dd>30)&(dd<33))
        tmp=np.zeros((N,N),bool); tmp[m]=groove; eng|=tmp
    ao=np.clip(0.5+e/8,0.5,1); ao=wrap_blur(ao,2)
    col=shade_img(base,light,ao)
    engs=np.roll(eng,1,0)&~eng
    col[eng]*=0.68; col[engs]*=1.12
    cn=pnoise(37,(5,10),(1,.5)); cm=pnoise(38,(3,6),(1,.5)); crack=(np.abs(cn-0.5)<0.008)&(cm>0.6)&(e>3)&np.isin(cell,np.where(r.random(n)<0.4)[0])
    col[crack]*=0.5
    speck=np.random.default_rng(3).random((N,N)); col[(speck>0.99)&stone]*=0.8
    # gaps: dark mortar w/ moss tufts concentrated at slab corners
    mossn=pnoise(41,(4,8,16),(1,.6,.3))
    mort=hx("#6E5E48")*(0.85+0.2*g[...,None])
    moss=np.where((mossn>0.5)[...,None],hx("#6A8A40"),hx("#4A6A32"))*(0.9+0.2*g[...,None])
    gap=np.where(((mossn>0.42)|(corner>0.7))[...,None],moss,mort)*np.clip(0.6+np.clip(-e,0,5)/10,0.6,1)[...,None]
    creep=(e>0)&(e<1+6*np.clip(mossn-0.6,0,1)*3)&(mossn>0.6)
    col[creep]=moss[creep]
    return np.where(stone[...,None],col,gap)
for nm,fn in [("Tex_Bosque_Camino_Piedras",cobble),("Tex_Templo_Piedra_Losas",losas)]:
    a=np.clip(fn(),0,255).astype(np.uint8); im=Image.fromarray(a); im.save(f"{OUT}/{nm}.png",optimize=True)
    t=Image.new("RGB",(N*2,N*2)); [t.paste(im,(i*N,j*N)) for i in (0,1) for j in (0,1)]; t.resize((1024,1024)).save(f"{OUT}/{nm}_tile2x2_preview.png")
    print("ok",nm)
