# v2 skyboxes 1024/face: multi-stop gradients, layered fogged ridges, 2-tone shaded clouds, sun halo rings, stars, aurora, moon, voxel skyline
import numpy as np, os, math
from PIL import Image
OUT="/workspace/dl-assets-v2/cielos"; N=1024
def hx(h): h=h.lstrip('#'); return np.array([int(h[i:i+2],16) for i in (0,2,4)],np.float32)
def face_dirs(face):
    y,x=np.mgrid[0:N,0:N]; s=2*(x+0.5)/N-1; t=2*(y+0.5)/N-1; o=np.ones_like(s)
    d={'px':(o,-t,-s),'nx':(-o,-t,s),'py':(s,o,t),'ny':(s,-o,-t),'pz':(s,-t,o),'nz':(-s,-t,-o)}[face]
    v=np.stack(d,-1).astype(np.float32); return v/np.linalg.norm(v,axis=-1,keepdims=True)
def grad(t,stops):
    t=np.clip(t,0,1); out=np.zeros(t.shape+(3,),np.float32)
    ps=[p for p,_ in stops]; cs=[hx(c) for _,c in stops]
    for i in range(3): out[...,i]=np.interp(t,ps,[c[i] for c in cs])
    return out
# --- 3D value noise (direction-based => seamless across faces)
_r=np.random.default_rng(0); PERM=_r.permutation(4096)
def vnoise(p):
    pi=np.floor(p).astype(np.int64); f=p-pi; f=f*f*(3-2*f)
    def h(ix,iy,iz): return (PERM[(PERM[(PERM[ix&4095]+iy)&4095]+iz)&4095]/4095.0).astype(np.float32)
    x,y,z=pi[...,0],pi[...,1],pi[...,2]; u,v,w=f[...,0],f[...,1],f[...,2]
    c=lambda a,b,t:a+(b-a)*t
    return c(c(c(h(x,y,z),h(x+1,y,z),u),c(h(x,y+1,z),h(x+1,y+1,z),u),v),
             c(c(h(x,y,z+1),h(x+1,y,z+1),u),c(h(x,y+1,z+1),h(x+1,y+1,z+1),u),v),w)
def fbm(p,oct=5):
    a=0.5; s=np.zeros(p.shape[:-1],np.float32)
    for i in range(oct): s+=a*vnoise(p*(2**i)+i*17.3); a*=0.5
    return s/0.97
def perwave(az,seed,ks=(1,2,3,5,7,11,17),amp=1.0):
    r=np.random.default_rng(seed); h=np.zeros_like(az)
    for k in ks: h+=r.uniform(0.3,1)/k**0.9*np.cos(k*az+r.uniform(0,6.28))
    return h*amp
def mix(a,b,t): t=np.clip(t,0,1)[...,None]; return a*(1-t)+b*t
def sun_layers(col,v,sd,r_deg,halo):
    ang=np.degrees(np.arccos(np.clip((v*sd).sum(-1),-1,1)))
    for k,(rr,a) in enumerate(halo):           # quantized halo rings (stylized)
        col=mix(col,hx("#FFFFFF"),(ang<rr)*a)
    col=mix(col,hx("#FFF6D8"),ang<r_deg)
    col=mix(col,hx("#FFFFFF"),ang<r_deg*0.75)
    return col,ang
def sky_bosque(v):
    x,y,z=v[...,0],v[...,1],v[...,2]; el=np.degrees(np.arcsin(np.clip(y,-1,1))); az=np.arctan2(x,-z)
    col=grad((el+5)/90,[(0,"#FFF4DC"),(0.08,"#D6EEF5"),(0.25,"#9ED3F0"),(0.6,"#5AAEE6"),(1,"#3A86D4")])
    sd=np.array([0.25,0.42,-0.87],np.float32); sd/=np.linalg.norm(sd)
    col,ang=sun_layers(col,v,sd,3.2,[(26,0.10),(16,0.12),(10,0.16),(6,0.22)])
    # 2-tone clouds on dome, lit from sun side
    yy=np.maximum(y,0.03); cp=np.stack([x/yy*0.9,z/yy*0.9,np.zeros_like(x)],-1)
    n=fbm(cp*0.55+[3,1,0],4); n2=fbm((cp+(-sd[[0,2,1]]*np.array([1,1,0]))*0.12)*0.55+[3,1,0],4)
    fade=np.clip((el-4)/14,0,1)
    cm=(n>0.58)*fade; sh1=(n2>n+0.012); sh2=(n2>n+0.035)|(n<0.6)
    cl=np.ones(n.shape+(3,),np.float32)*hx("#FFFFFF")
    cl=np.where(sh1[...,None],hx("#DCE7F4"),cl); cl=np.where((sh1&sh2)[...,None],hx("#BFD0E8"),cl)
    rim=(n>0.58)&(n<0.595)&(ang<60); cl[rim]=hx("#FFF7E0")
    col=mix(col,cl,cm)
    # layered ridges with aerial perspective
    layers=[("#A9CFDF",16,6.0,1,0.0),("#8CBDB2",12,5.0,2,0.0),("#6AA67C",8.5,3.5,3,0.0),("#467F52",5.5,2.2,4,1),("#2E683F",2.6,1.2,5,2)]
    for colh,base,amp,seed,trees in layers:
        h=base+perwave(az,seed,amp=amp)
        if trees==1:   # spiky conifer silhouettes
            t=np.abs(((az*60/np.pi)%1)-0.5)*2; h=h+np.clip(1.6-t*3.2,0,None)*(perwave(az,seed+50,(3,7),1)>-0.2)
        if trees==2:
            t=np.abs(((az*90/np.pi)%1)-0.5)*2; h=h+np.clip(2.2-t*4,0,None)*1.0
        m=el<h
        sh=np.clip((h-el)/max(base,1),0,1)
        c=hx(colh)*(1-0.12*sh[...,None])
        col=np.where(m[...,None],c,col)
    # mist band
    col=mix(col,hx("#E8F4F4"),np.clip(1-np.abs(el-1.0)/3.5,0,1)*0.35)
    # ground
    g=el<-0.5; gc=grad(np.clip(-el/40,0,1),[(0,"#4E8F48"),(1,"#2F6B33")])
    gn=fbm(np.stack([x/np.minimum(y,-0.03),z/np.minimum(y,-0.03),np.zeros_like(x)],-1)*0.6,3)
    gc*= (0.95+0.08*(gn>0.55))[...,None]
    col=np.where(g[...,None],gc,col)
    return col
def sky_voxel_noche(v):
    x,y,z=v[...,0],v[...,1],v[...,2]; el=np.degrees(np.arcsin(np.clip(y,-1,1))); az=np.arctan2(x,-z)
    col=grad((el+5)/95,[(0,"#5B3C8C"),(0.1,"#3A2A6E"),(0.3,"#1E1A4A"),(0.7,"#0E0F2E"),(1,"#070818")])
    # nebula wisps
    nb=fbm(v*2.2+[5,2,9],5); col=mix(col,hx("#6A2F8E"),np.clip((nb-0.55)*3,0,1)*0.35*(el>5))
    # stars: random directions with size tiers + twinkle cross on big ones
    r=np.random.default_rng(42); S=r.normal(size=(2600,3)); S/=np.linalg.norm(S,axis=1,keepdims=True); S=S[S[:,1]>0.02]
    sz=r.choice([0.06,0.1,0.16,0.28],len(S),p=[0.55,0.28,0.13,0.04]); tint=r.choice(3,len(S),p=[0.7,0.18,0.12])
    tc=[hx("#FFFFFF"),hx("#BFE3FF"),hx("#FFE6B8")]
    flat=v.reshape(-1,3); out=col.reshape(-1,3).copy()
    from scipy.spatial import cKDTree
    tr=cKDTree(S); d,i=tr.query(flat,k=1,distance_upper_bound=0.006)
    ok=np.isfinite(d); ang=np.degrees(np.arcsin(np.clip(d[ok],0,1)))
    rad_=sz[i[ok]]; a=np.clip(1-ang/rad_,0,1); a=(a>0.0)*np.maximum(a,0.0)
    if ok.any(): out[ok]=out[ok]*(1-a[:,None])+np.array(tc)[tint[i[ok]]]*a[:,None]
    # glow for big stars
    big=ok.copy(); big[ok]=rad_>=0.28
    gl=np.clip(1-ang/(rad_*3.5),0,1)*(rad_>=0.28)
    if ok.any(): out[ok]=out[ok]*(1-0.35*gl[:,None])+hx("#9FD0FF")*0.35*gl[:,None]
    col=out.reshape(col.shape)
    # aurora curtains
    band=perwave(az,7,(1,2,3,5),8)+28
    au=np.exp(-((el-band)/7)**2)*(0.7+0.3*np.sin(az*14+perwave(az,9,(2,5),4)))*(0.6+0.4*fbm(np.stack([az*3,el*0.05,np.zeros_like(az)],-1),3))
    au*=(el>band-6)*np.clip((band+16-el)/16,0,1)
    acol=mix(hx("#2EF2B0")[None,None]*np.ones_like(col),hx("#FF4FD8"),np.clip((el-band)/12,0,1))
    col=mix(col,acol,np.clip(au,0,1)*0.6)
    # moon with craters + quantized halo
    md=np.array([-0.45,0.5,-0.74],np.float32); md/=np.linalg.norm(md)
    ang=np.degrees(np.arccos(np.clip((v*md).sum(-1),-1,1)))
    for rr,aa in [(20,0.06),(13,0.08),(8,0.12)]: col=mix(col,hx("#B8C8FF"),(ang<rr)*aa)
    moon=ang<4.2
    cr=fbm(v*60,3); mc=np.where((cr>0.58)[...,None],hx("#C9CDE6"),hx("#F2F1FF"))
    term=(v*np.cross(md,[0,1,0])).sum(-1)>0.03*np.cos(np.radians(ang))
    mc=np.where(((ang>3.2)&term)[...,None],hx("#B0B6DA"),mc)
    col=np.where(moon[...,None],mc,col)
    # voxel city skyline: stepped blocks (azimuth quantized) in 2 depth layers, lit windows
    for li,(base,amp,seed,cc,win) in enumerate([(10,9,11,"#2A2458",0.25),(5,7,13,"#141236",0.45)]):
        q=np.floor(az*(60+li*30)/np.pi); hh=base+amp*np.abs(np.sin(q*12.9898+seed)*43758.5453%1)
        hh=np.round(hh*2)/2
        m=(el<hh)&(el>-1)
        c=np.ones_like(col)*hx(cc)
        wx=((az*(60+li*30)/np.pi*4)%1); wy=(el*(2.2-li*0.4))%1
        rnd=np.abs(np.sin(np.floor(az*(60+li*30)/np.pi*4)*78.233+np.floor(el*(2.2-li*0.4))*12.9898+seed)*43758.5453)%1
        w=(wx>0.25)&(wx<0.75)&(wy>0.3)&(wy<0.75)&(rnd<win)&(el<hh-0.6)
        wc=np.where((rnd<win*0.4)[...,None],hx("#22E5F0"),hx("#FFC86B"))
        c=np.where(w[...,None],wc,c)
        rim=(el>hh-0.25)&m; c[rim]=hx("#FF4FD8") if li==0 else hx("#3A2E7A")
        col=np.where(m[...,None],c,col)
    col=mix(col,hx("#7A4FB0"),np.clip(1-np.abs(el-0.5)/4,0,1)*0.3)
    g=el<-1; gc=grad(np.clip(-el/50,0,1),[(0,"#1A1640"),(1,"#0A0920")])
    gx=x/np.minimum(y,-0.02); gz=z/np.minimum(y,-0.02)
    grid=(np.abs(gx*1.5-np.round(gx*1.5))<0.02)|(np.abs(gz*1.5-np.round(gz*1.5))<0.02)
    gc=np.where(grid[...,None],hx("#3A2E9A"),gc)
    col=np.where(g[...,None],gc,col)
    return col
ROB={'pz':'SkyboxBk','ny':'SkyboxDn','nz':'SkyboxFt','nx':'SkyboxLf','px':'SkyboxRt','py':'SkyboxUp'}
for name,fn in [("Sky_Bosque_Dia",sky_bosque),("Sky_Voxel_Noche",sky_voxel_noche)]:
    d=f"{OUT}/{name}"; os.makedirs(d,exist_ok=True); faces={}
    for fc,rn in ROB.items():
        im=Image.fromarray(np.clip(fn(face_dirs(fc)),0,255).astype(np.uint8)); faces[fc]=im
        if fc=='py': im=im.rotate(-90)
        if fc=='ny': im=im.rotate(90)
        im.save(f"{d}/{rn}.png",optimize=True)
    s=256; P=Image.new('RGB',(4*s,3*s),(30,30,40))
    for fc,(cx,cy) in {'py':(1,0),'nx':(0,1),'pz':(1,1),'px':(2,1),'nz':(3,1),'ny':(1,2)}.items(): P.paste(faces[fc].resize((s,s)),(cx*s,cy*s))
    P.save(f"{d}/preview_cruz.png")
    strip=Image.new('RGB',(4*s,s))
    for i,fc in enumerate(['px','nz','nx','pz']): strip.paste(faces[fc].resize((s,s)),(i*s,0))
    strip.save(f"{d}/preview_horizonte.png"); print("ok",name)
# equirect (Blender world convention) for hero scene renders
def equirect(fn,W=2048,H=1024):
    v_,u_=np.mgrid[0:H,0:W]; u=(u_+0.5)/W; v=1-(v_+0.5)/H
    az=(u-0.5)*2*np.pi; el=(v-0.5)*np.pi
    xb=-np.cos(el)*np.cos(az); yb=np.cos(el)*np.sin(az); zb=np.sin(el)
    d=np.stack([xb,zb,-yb],-1).astype(np.float32)
    out=np.zeros((H,W,3),np.float32)
    for r0 in range(0,H,128): out[r0:r0+128]=fn(d[r0:r0+128])
    return np.clip(out,0,255).astype(np.uint8)
os.makedirs("/workspace/dl-assets-v2/renders/_env",exist_ok=True)
for name,fn in [("Sky_Bosque_Dia",sky_bosque),("Sky_Voxel_Noche",sky_voxel_noche)]:
    Image.fromarray(equirect(fn)).save(f"/workspace/dl-assets-v2/renders/_env/{name}_equirect.png"); print("eq",name)
