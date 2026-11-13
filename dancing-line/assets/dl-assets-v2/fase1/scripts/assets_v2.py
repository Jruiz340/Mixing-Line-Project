from kit import *
from kit import _apply_tf
REG={}
def reg(name,cat,theme):
    def d(fn): REG[name]=(cat,theme,fn); return fn
    return d
GOLD=["#8A5A12","#C98A1E","#F2B632","#FFE08A"]
# ======================================================================= GAMEPLAY
def tile_body(L,W=4.0,T=1.0,top="#F7F3EA",trim="#22E5F0",side=("#B9C2D0","#E4E8EF")):
    b=box((W,L,T),(0,0,T/2)); bevel(b,0.12,2)
    paint(b,zgrad(list(side),0,T,steps=3))
    paint(b,top,faces=set(p.index for p in b.data.polygons if p.normal.z>0.9))
    u=box((W-0.5,L-0.5,0.5),(0,0,-0.2)); bevel(u,0.06,1); paint(u,zgrad(["#5E6878","#8C96A8"],-0.45,0.05,steps=3))
    n=max(1,int(L//4))
    for k in range(n):
        y=-L/2+L/n*(k+0.5)
        p=box((W-1.0,L/n-0.5,0.12),(0,y,T+0.02)); bevel(p,0.04,1)
        inner=inset_top(p,0.22,-0.05)
        paint(p,"#C9D6E6"); paint(p,"#EAF0F7",faces=inner)
        for j in range(2):
            for s in (-1,1):
                c=box((1.0,0.22,0.06),(s*0.4,y-0.5+j*0.9,T+0.11),(0,0,s*-35)); bevel(c,0.02,1); paint(c,mixc(trim,"#1A5E7A",0.4),emit=0.3)
    for s in (-1,1):
        t=box((0.22,L-0.2,0.28),(s*(W/2-0.05),0,T+0.04)); bevel(t,0.06,1)
        paint(t,zgrad([shade(trim,0.6),trim,shade(trim,1.25)],T-0.1,T+0.18,steps=3),emit=0.6)
    for sx in (-1,1):
        for sy in (-1,1):
            s_=cyl(0.16,0.12,(sx*(W/2-0.45),sy*(L/2-0.35),T+0.07),seg=8); bevel(s_,0.03,1); paint(s_,"#AEB6C4",metal=0.8,rough=0.3)
@reg("DL_Tile_Straight_8","Jugabilidad","comun")
def _(): tile_body(8)
@reg("DL_Tile_Corner","Jugabilidad","comun")
def _():
    W=4.0;T=1.0
    b=box((W,W,T),(0,0,T/2)); bevel(b,0.12,2); paint(b,zgrad(["#B9C2D0","#E4E8EF"],0,T,steps=3))
    paint(b,"#F7F3EA",faces=set(p.index for p in b.data.polygons if p.normal.z>0.9))
    u=box((W-0.5,W-0.5,0.5),(0,0,-0.2)); bevel(u,0.06,1); paint(u,zgrad(["#5E6878","#8C96A8"],-0.45,0.05,steps=3))
    pts=[(-W/2+0.6,-W/2+0.6)]+[(-W/2+0.6+2.6*math.cos(a),-W/2+0.6+2.6*math.sin(a)) for a in [i*math.pi/2/10 for i in range(11)]]
    q=extrude_poly(pts,0.1,(0,0,T+0.03)); paint(q,"#ECE6D8")
    r=torus(2.6,0.09,(-W/2+0.6,-W/2+0.6,T+0.06),seg=40,seg2=4)
    bm=bmesh.new(); bm.from_mesh(r.data)
    bmesh.ops.delete(bm,geom=[v for v in bm.verts if v.co.x< -W/2+0.6 or v.co.y< -W/2+0.6],context='VERTS'); bm.to_mesh(r.data); bm.free()
    paint(r,"#22E5F0",emit=0.8)
    for (x,y,rot,L) in [(W/2-0.05,0,0,W-0.2),(0,W/2-0.05,90,W-0.2)]:
        t=box((0.22,L,0.28),(x,y,T+0.04),(0,0,rot)); bevel(t,0.06,1); paint(t,zgrad(["#0B6F85","#22E5F0","#9FF6FA"],T-0.1,T+0.18,steps=3),emit=0.6)
    for (x,y) in [(-1.55,1.55),(1.55,-1.55),(1.55,1.55),(-1.55,-1.55)]:
        s_=cyl(0.16,0.12,(x,y,T+0.07),seg=8); bevel(s_,0.03,1); paint(s_,"#AEB6C4",metal=0.8,rough=0.3)
def brilliant(R=1.0,table=0.55,crown_h=0.35,pav_h=0.85,col=("#B0127F","#FF4FD8","#FFB3EE"),loc=(0,0,0),n=8):
    V=[];F=[]
    for i in range(n): a=2*math.pi*i/n+math.pi/n; V.append((R*table*math.cos(a),R*table*math.sin(a),crown_h))
    for i in range(2*n): a=2*math.pi*i/(2*n); V.append((R*math.cos(a),R*math.sin(a),0))
    for i in range(2*n): a=2*math.pi*i/(2*n); V.append((R*math.cos(a),R*math.sin(a),-0.06*R))
    V.append((0,0,-pav_h*R)); cul=len(V)-1
    for i in range(len(V)-1):
        if V[i][2]==crown_h: V[i]=(V[i][0],V[i][1],crown_h*R)
    F.append(tuple(range(n)))
    for i in range(n):
        t0=i; t1=(i+1)%n; g0=n+2*i; g=n+2*i+1; g2=n+(2*i+2)%(2*n)
        F.append((g0,g,t0)); F.append((g,t1,t0)); F.append((g,g2,t1))
    for i in range(2*n):
        a=n+i; b=n+(i+1)%(2*n); F.append((a+2*n,b+2*n,b,a)); F.append((b+2*n,a+2*n,cul))
    o=from_pydata(V,F,loc)
    bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.normals_make_consistent(inside=False); bpy.ops.object.mode_set(mode='OBJECT')
    def f(c,nrm,i):
        if nrm.z>0.95: return col[2]
        k=(math.atan2(nrm.y,nrm.x)+math.pi)/(2*math.pi)
        light=0.5+0.5*math.sin(k*2*math.pi*3+(0 if nrm.z>0 else 1.3))
        return mixc(col[0],col[1],0.35+0.65*light) if nrm.z<0 else mixc(col[1],col[2],0.2+0.6*light)
    paint(o,f,emit=0.35,rough=0.15); return o
@reg("DL_Gem","Jugabilidad","comun")
def _():
    brilliant(1.0,loc=(0,0,0.9),n=12)
    for k in range(6):
        a=2*math.pi*k/6; s=ico(0.07,(1.25*math.cos(a),1.25*math.sin(a),1.0+0.25*math.sin(3*a)),sub=1); paint(s,"#FFE6FA",emit=2)
@reg("DL_Crown","Jugabilidad","comun")
def _():
    R=1.5
    band=profile_lathe([(R,0),(R*1.04,0.08),(R*1.04,0.22),(R,0.3),(R,0.95),(R*1.05,1.02),(R*1.05,1.14),(R*0.98,1.2),(R*0.9,1.2),(R*0.92,0.3),(R*0.92,0.0)],seg=40)
    paint(band,lambda c,n,i: GOLD[3] if n.z>0.6 else (GOLD[1] if c.z<0.3 or c.z>0.95 else (GOLD[2] if math.sin(math.atan2(c.y,c.x)*20)>0 else shade(GOLD[2],0.9))),metal=1,rough=0.25)
    for k in range(10):
        a=2*math.pi*k/10+math.pi/10
        d=box((0.26,0.06,0.26),(R*1.0*math.cos(a),R*1.0*math.sin(a),0.62),(0,45,math.degrees(a)+90)); paint(d,GOLD[0],metal=1,rough=0.4)
    for k in range(5):
        a=2*math.pi*k/5+math.pi/2
        sp=extrude_poly([(-0.5,0),(0.5,0),(0.12,1.1),(0,1.25),(-0.12,1.1)],0.16,(R*0.98*math.cos(a),R*0.98*math.sin(a),1.15),(90,0,math.degrees(a)+90))
        bevel(sp,0.03,1); paint(sp,zgrad([GOLD[1],GOLD[2],GOLD[3]],1.1,2.4,steps=3),metal=1,rough=0.25)
        o=ico(0.17,(R*0.98*math.cos(a),R*0.98*math.sin(a),2.48),sub=1); paint(o,"#FFF3C4",metal=1,rough=0.15)
        b2=a+math.pi/5
        sp2=extrude_poly([(-0.3,0),(0.3,0),(0,0.55)],0.12,(R*0.98*math.cos(b2),R*0.98*math.sin(b2),1.15),(90,0,math.degrees(b2)+90)); paint(sp2,GOLD[2],metal=1,rough=0.3)
    for k in range(5):
        a=2*math.pi*k/5+math.pi/2
        g=brilliant(0.24 if k else 0.36,col=(("#7A0E5C","#FF4FD8","#FFC2F1") if k%2==0 else ("#0B4F8A","#3D7BFF","#BFD8FF")))
        place(g,(R*1.07*math.cos(a),R*1.07*math.sin(a),0.62),(0,90,math.degrees(a)))
    cap=sphere(R*0.88,(0,0,0.6),scale=(1,1,0.55),seg=20,rings=10); paint(cap,lambda c,n,i:"#C42B5A" if c.z>0.6 else "#8E1B3E",rough=0.9)
@reg("DL_Gate_Start","Jugabilidad","comun")
def _():
    W=9; H=9
    for s in (-1,1):
        x=s*W/2
        for k,(w,h,z) in enumerate([(2.6,0.6,0.3),(2.2,0.5,0.85),(1.8,0.4,1.3)]):
            b=box((w,w,h),(x,0,z)); bevel(b,0.08,1); paint(b,shade("#C9D1DE",0.85+k*0.06))
        p=box((1.3,1.3,H-2.4),(x,0,1.5+(H-2.4)/2)); bevel(p,0.12,2)
        paint(p,zgrad(["#DDE3EC","#F7F9FC"],1.5,H-0.9,steps=4))
        for yy in (-0.66,0.66):
            g=box((0.18,0.06,H-3.4),(x,yy,1.5+(H-2.4)/2)); paint(g,"#22E5F0",emit=1.5)
        for z in (2.6,H-1.6):
            r=box((1.5,1.5,0.25),(x,0,z)); bevel(r,0.05,1); paint(r,"#9AA3B2",metal=0.6,rough=0.35)
        cap=box((1.9,1.9,0.5),(x,0,H-0.6)); bevel(cap,0.1,1); paint(cap,"#E6EBF2")
        orb=ico(0.45,(x,0,H+0.1),sub=1); paint(orb,"#22E5F0",emit=2)
    beam=box((W+1.6,1.2,1.1),(0,0,H-1.6)); bevel(beam,0.1,2)
    inner=inset_top(beam,0.12,-0.06,select=lambda f:abs(f.normal.y)>0.9)
    paint(beam,"#E6EBF2"); paint(beam,"#2B3556",faces=inner)
    for i in range(9):
        l=box((0.55,0.1,0.55),(-4+i,0.62,H-1.6)); bevel(l,0.04,1); paint(l,"#22E5F0" if i%2==0 else "#FF4FD8",emit=1.6)
        l2=box((0.55,0.1,0.55),(-4+i,-0.62,H-1.6)); paint(l2,"#22E5F0" if i%2 else "#FF4FD8",emit=1.6)
    for s in (-1,1):
        ch=cyl(0.04,0.8,(s*0.5,0,H-2.55),seg=6); paint(ch,"#5E6878",metal=0.8)
    em=extrude_poly([(-0.9,0),(0.9,0),(0.9,0.7),(0.5,0.35),(0.25,0.95),(0,0.45),(-0.25,0.95),(-0.5,0.35),(-0.9,0.7)],0.18,(0,0,H-3.75),(90,0,0))
    bevel(em,0.03,1); paint(em,zgrad(GOLD[1:],H-3.75,H-2.8,steps=3),metal=1,rough=0.25)
# ======================================================================= STRUCTURES
def roof_curved(half,h,thick=0.3,up=0.9,n=10,loc=(0,0,0),cols=("#7A1F1A","#C73A2C","#E85A40"),under="#3B1A14"):
    V=[];F=[]
    for j in range(n+1):
        for i in range(n+1):
            x=-half+2*half*i/n; y=-half+2*half*j/n
            m=min(1.0,max(abs(x),abs(y))/half)
            z=h*(1-m)**1.7 + up*(abs(x)/half)**4*(abs(y)/half)**4 + up*0.35*m**6
            V.append((x,y,z))
    for j in range(n):
        for i in range(n):
            a=j*(n+1)+i; F.append((a,a+1,a+n+2,a+n+1))
    o=from_pydata(V,F,loc); solidify(o,thick)
    def f(c,nrm,i):
        if nrm.z<-0.2: return under
        m=max(abs(c.x-loc[0]),abs(c.y-loc[1]))/half
        k=int(m*8)
        return cols[2] if k%2==0 and m>0.2 else (cols[1] if m>0.2 else cols[0])
    paint(o,f,rough=0.7); return o
@reg("Templo_Pagoda","Estructuras","templo")
def _():
    for k,(s,h) in enumerate([(13,0.8),(11.4,0.8)]):
        b=box((s,s,h),(0,0,h/2+k*0.8)); bevel(b,0.1,1); paint(b,facet_var("#C9B48A",0.05,k)); paint(b,"#E3D3AE",faces=set(p.index for p in b.data.polygons if p.normal.z>0.9))
    for i in range(4):
        st=box((3.6,0.6,0.4),(0,6.5+0.6*(3-i)-0.6,0.2+0.4*i)); bevel(st,0.05,1); paint(st,shade("#E3D3AE",0.95+0.02*i))
    z=1.6
    for tier,(w,hw) in enumerate([(8.2,3.2),(6.6,2.6),(5.0,2.2)]):
        core=box((w-1.6,w-1.6,hw),(0,0,z+hw/2)); bevel(core,0.06,1); paint(core,"#F3E6C8")
        for a in range(4):
            R_=Matrix.Rotation(rad(90*a),3,'Z')
            p=R_@Vector((0,(w-1.6)/2+0.02,z+hw*0.42))
            d=box((1.3 if tier==0 else 0.9,0.12,hw*0.65),tuple(p),(0,0,90*a)); paint(d,"#5E2A1E" if tier==0 else "#3B2E20")
            fr=box((1.6 if tier==0 else 1.2,0.16,0.18),tuple(R_@Vector((0,(w-1.6)/2+0.04,z+hw*0.78))),(0,0,90*a)); paint(fr,"#D94F3D")
        for sx in (-1,1):
            for sy in (-1,1):
                c=cyl(0.28,hw,(sx*(w/2-0.9),sy*(w/2-0.9),z+hw/2),seg=10); paint(c,"#C73A2C")
                c2=cyl(0.36,0.2,(sx*(w/2-0.9),sy*(w/2-0.9),z+0.1),seg=10); paint(c2,"#E8B33A",metal=0.7,rough=0.3)
        bracket=box((w-0.9,w-0.9,0.3),(0,0,z+hw+0.15)); bevel(bracket,0.05,1); paint(bracket,"#3B2E20")
        roof_curved(w/2+1.2,1.3,0.28,0.9,12,(0,0,z+hw+0.25))
        for sx in (-1,1):
            for sy in (-1,1):
                o=cone(0.18,0.6,(sx*(w/2+1.0),sy*(w/2+1.0),z+hw+1.35),seg=6); paint(o,"#E8B33A",metal=0.8,rough=0.3)
        z+=hw+1.3
    for k,(r,h) in enumerate([(0.5,0.3),(0.35,0.3),(0.42,0.25),(0.3,0.25),(0.36,0.2)]):
        f=cyl(r,h,(0,0,z+0.15+k*0.3),seg=10); paint(f,"#E8B33A",metal=0.9,rough=0.25)
    sp=cone(0.18,1.4,(0,0,z+2.1),seg=8); paint(sp,"#FFE08A",metal=0.9,rough=0.2)
    for sx in (-1,1):
        x=sx*4.6; y=4.4
        a=box((0.9,0.9,0.3),(x,y,1.75)); paint(a,"#BFA77A")
        b=cyl(0.2,1.0,(x,y,2.4),seg=6); paint(b,"#BFA77A")
        c=box((0.8,0.8,0.6),(x,y,3.2)); inner=inset_top(c,0.12,-0.1,select=lambda f:abs(f.normal.z)<0.1); paint(c,"#BFA77A"); paint(c,"#FFD27F",emit=2,faces=inner)
        r=cone(0.75,0.5,(x,y,3.75),seg=4,rot=(0,0,45)); paint(r,"#9C8660")
@reg("Voxel_Tower","Estructuras","voxel")
def _():
    floors=9; w=4.0
    pal=["#3E5CA8","#4A6CC0","#3E5CA8","#7A4DE8","#3E5CA8","#4A6CC0","#1BA6A0","#3E5CA8","#4A6CC0"]
    base=box((7,7,0.8),(0,0,0.4)); bevel(base,0.1,1); paint(base,"#2B3556"); paint(base,"#F5EEDC",faces=set(p.index for p in base.data.polygons if p.normal.z>0.9))
    for s in range(3):
        st=box((2.6,0.7,0.27),(0,3.85+0.7*(2-s)-0.7,0.13+0.27*s)); paint(st,"#E6DCC4")
    z=0.8
    for f in range(floors):
        ww=w-(0.4 if f%3==2 else 0)
        b=box((ww,ww,2.0),(0,0,z+1)); bevel(b,0.08,1)
        paint(b,zgrad([shade(pal[f],0.8),pal[f],shade(pal[f],1.15)],z,z+2,steps=3))
        for a in range(4):
            R_=Matrix.Rotation(rad(90*a),3,'Z')
            for i in range(3):
                lit=(f*7+i*3+a)%5!=0
                p=R_@Vector((-1.1+i*1.1,ww/2+0.02,z+1.05))
                wnd=box((0.62,0.1,0.8),tuple(p),(0,0,90*a)); paint(wnd,"#22E5F0" if lit and (i+f)%2 else ("#FFB347" if lit else "#0F1630"),emit=1.4 if lit else 0)
                sill=box((0.8,0.18,0.1),tuple(R_@Vector((-1.1+i*1.1,ww/2+0.08,z+0.6))),(0,0,90*a)); paint(sill,"#F5EEDC")
        band=box((ww+0.3,ww+0.3,0.2),(0,0,z+2.0)); bevel(band,0.05,1); paint(band,"#F5EEDC")
        if f%3==1:
            bal=box((1.8,0.9,0.15),(0,ww/2+0.45,z+0.55)); paint(bal,"#F5EEDC")
            for k in range(5):
                pst=box((0.08,0.08,0.5),(-0.8+k*0.4,ww/2+0.85,z+0.85)); paint(pst,"#FF6B4A")
        z+=2.0
    rt=box((3.2,3.2,0.8),(0,0,z+0.4)); bevel(rt,0.08,1); paint(rt,"#2B3556")
    for i in range(4):
        v=box((0.6,0.6,0.6),(-1.2+i*0.8,-1.2,z+1.1)); paint(v,"#FF6B4A" if i%2 else "#FFC83D")
    ant=cyl(0.08,3.5,(0.8,0.6,z+2.55),seg=6); paint(ant,"#C9CED6",metal=0.8)
    for k in range(3):
        rr=torus(0.35-k*0.08,0.04,(0.8,0.6,z+2.0+k*0.8),seg=12,seg2=4); paint(rr,"#22E5F0",emit=1.5)
    tip=ico(0.18,(0.8,0.6,z+4.35),sub=1); paint(tip,"#FF4FD8",emit=2)
    dish=cyl(0.7,0.15,(-0.7,0.7,z+1.3),seg=14,rot=(30,0,0),r2=0.3); paint(dish,"#E6E8EC")
@reg("Bosque_Windmill","Estructuras","bosque")
def _():
    base=cyl(3.2,6.5,(0,0,3.25),seg=8,r2=2.5); subdivide(base,2); jitter(base,0.05,1); bevel(base,0.05,1,angle=50)
    paint(base,lambda c,n,i: "#4A4A44" if c.z<0.4 else ["#B7B1A2","#A39C8C","#C9C3B4","#9A9384"][random.Random(i).randrange(4)])
    fr=box((1.9,0.4,2.9),(0,2.95,1.45),(-5,0,0)); bevel(fr,0.08,1); paint(fr,"#8C8574")
    d=box((1.4,0.2,2.4),(0,3.1,1.25),(-5,0,0)); paint(d,lambda c,n,i:"#7A4E2D" if int((c.x+0.7)*5)%2 else "#6B4226")
    k=cyl(0.08,0.1,(0.45,3.25,1.3),rot=(90,0,0),seg=8); paint(k,"#E8B33A",metal=0.8)
    for z_,a in ((4.2,0),(4.6,180)):
        R_=Matrix.Rotation(rad(a+45),3,'Z'); p=R_@Vector((0,2.75,z_))
        w_=box((0.8,0.3,1.0),tuple(p),(0,0,a+45)); inner=inset_top(w_,0.1,-0.08,select=lambda f:abs(f.normal.z)<0.2 and f.calc_area()>0.25)
        paint(w_,"#5E5848"); paint(w_,"#FFD27F",emit=1.2,faces=inner)
    deck=cyl(3.3,0.25,(0,0,6.6),seg=16); bevel(deck,0.04,1); paint(deck,lambda c,n,i:"#9C6B43" if (i%2) else "#8A5A3C")
    for k in range(16):
        a=2*math.pi*k/16; p=cyl(0.07,0.8,(3.15*math.cos(a),3.15*math.sin(a),7.1),seg=6); paint(p,"#6B4226")
    rail=torus(3.15,0.07,(0,0,7.5),seg=32,seg2=4); paint(rail,"#6B4226")
    cap=cyl(2.4,2.2,(0,0,7.85),seg=8,r2=2.2); bevel(cap,0.05,1)
    paint(cap,lambda c,n,i:["#C88A55","#B87A48","#D49A65"][int((math.atan2(c.y,c.x)+math.pi)*8/math.pi)%3])
    zz=8.95
    for k in range(6):
        r1=2.9-k*0.45; r2=r1-0.55
        ring=cyl(r1,0.55,(0,0,zz+0.27),seg=16,r2=max(r2,0.05)); bevel(ring,0.03,1,angle=60)
        paint(ring,facet_var("#7A2E26" if k%2 else "#93382D",0.06,k)); zz+=0.45
    tip=cone(0.35,1.0,(0,0,zz+0.5),seg=8); paint(tip,"#E8B33A",metal=0.7)
    hub=cyl(0.45,1.2,(0,2.6,8.1),rot=(90,0,0),seg=12); bevel(hub,0.05,1); paint(hub,"#5A3A1E")
    cap2=sphere(0.4,(0,3.25,8.1),scale=(1,0.6,1),seg=12,rings=6); paint(cap2,"#E8B33A",metal=0.7)
    for k in range(4):
        a=k*90+20; R_=Matrix.Rotation(rad(a),3,'Y')
        def P(x,z): return tuple(Vector((0,3.0,8.1))+R_@Vector((x,0,z)))
        arm=box((0.22,0.22,5.6),P(0,2.9),(0,a,0)); paint(arm,"#6B4226")
        for j in range(6):
            bar=box((1.5,0.08,0.08),P(0.75,0.9+j*0.85),(0,a,0)); paint(bar,"#8A5A3C")
        sail=box((1.35,0.05,4.2),P(0.78,3.0),(0,a,0)); paint(sail,lambda c,n,i:"#F4EBD6" if (i%3) else "#E6DABF")
        rail2=box((0.08,0.08,4.6),P(1.5,3.0),(0,a,0)); paint(rail2,"#6B4226")
    for x in (-1.6,1.6):
        bx=box((0.9,0.4,0.35),(x,2.85,0.18)); paint(bx,"#7A4E2D")
        for j in range(3):
            fl=ico(0.14,(x-0.3+j*0.3,2.85,0.45),sub=1); paint(fl,["#E86A5C","#FFCF56","#C77DFF"][j])
    br=cyl(0.45,1.0,(2.6,2.0,0.5),seg=12); paint(br,lambda c,n,i:"#3B3B3B" if abs(c.z-0.2)<0.08 or abs(c.z-0.8)<0.08 else "#8A5A3C")
@reg("Bosque_Wood_Bridge","Estructuras","bosque")
def _():
    L=14; N=22
    def arc(y): return 2.2+1.4*math.cos(y/(L/2)*math.pi/2)
    r=random.Random(3)
    for i in range(N):
        y=-L/2+L*(i+0.5)/N; z=arc(y); dz=(arc(y+0.1)-arc(y-0.1))/0.2
        p=box((3.8+r.uniform(-0.15,0.15),L/N*0.88,0.22),(r.uniform(-0.08,0.08),y,z),(math.degrees(math.atan(dz)),r.uniform(-1.5,1.5),r.uniform(-2,2)))
        bevel(p,0.03,1); paint(p,facet_var(["#A87A4F","#9C6B43","#B58658","#8E6040"][i%4],0.04,i))
    for s in (-1,1):
        for i in range(14):
            y0=-L/2+L*i/14; y1=-L/2+L*(i+1)/14; ym=(y0+y1)/2
            beam=box((0.35,L/14+0.05,0.4),(s*1.5,ym,arc(ym)-0.3),(math.degrees(math.atan((arc(y1)-arc(y0))/(y1-y0))),0,0)); paint(beam,"#5A3A1E")
    for s in (-1,1):
        for k in range(8):
            y=-L/2+0.5+k*(L-1)/7; z=arc(y)
            p=box((0.28,0.28,1.5),(s*1.95,y,z+0.65)); bevel(p,0.04,1); paint(p,zgrad(["#5A3A1E","#7A4E2D"],z,z+1.4))
            t=cone(0.22,0.3,(s*1.95,y,z+1.55),seg=4,rot=(0,0,45)); paint(t,"#4A2F18")
        for i in range(14):
            y0=-L/2+0.5+i*(L-1)/14; y1=y0+(L-1)/14; ym=(y0+y1)/2
            ang=math.degrees(math.atan((arc(y1)-arc(y0))/(y1-y0)))
            rl=box((0.14,(L-1)/14+0.04,0.16),(s*1.95,ym,arc(ym)+1.2),(ang,0,0)); paint(rl,"#8A5A3C")
            rp=cyl(0.04,(L-1)/14,(s*1.95,ym,arc(ym)+0.7),rot=(90+ang,0,0),seg=5); paint(rp,"#D9C08A")
    for s in (-1,1):
        ab=box((4.6,2.2,2.0),(0,s*(L/2+0.6),1.0)); bevel(ab,0.12,1); subdivide(ab,1); jitter(ab,0.06,s+5)
        paint(ab,facet_var("#9A9384",0.1,s+7)); paint(ab,"#6CC24A",faces=set(p.index for p in ab.data.polygons if p.normal.z>0.8))
        for k in range(4):
            rk=ico(0.5+0.25*(k%2),(-2.3+k*1.5,s*(L/2+1.6),0.35),sub=1); organic(rk,0.12,1.5,k); paint(rk,facet_var("#8C8F86",0.12,k))
    w=box((6,L-3,0.1),(0,0,0.05)); paint(w,lambda c,n,i:"#3FB8C9" if i%3 else "#7FD6E0",emit=0.1,rough=0.2)
# ======================================================================= NATURE
def branch(p0,p1,r0,r1,seg=7,col=("#5A3A1E","#7A4E2D","#8E6040")):
    v=Vector(p1)-Vector(p0); L=v.length
    o=cyl(r0,L,(0,0,L/2),seg=seg,r2=r1)
    q=Vector((0,0,1)).rotation_difference(v.normalized())
    o.rotation_mode='QUATERNION'; o.rotation_quaternion=q; o.location=Vector(p0)
    _apply_tf(o); organic(o,0.03,3,int(L*10))
    paint(o,facet_var(col[1],0.12,int(L*100))); return o
def foliage(c,r,cols,seed,squash=0.85):
    o=ico(r,c,scale=(1,1,squash),sub=2); organic(o,r*0.22,1.4/r,seed); jitter(o,r*0.04,seed)
    z0=c[2]-r*squash; z1=c[2]+r*squash
    def f(cc,n,i):
        t=(cc.z-z0)/(z1-z0)*0.75+max(0,n.z)*0.25+ (0.12 if n.x+n.y>0.6 else 0)
        return shade(qgrad(cols,t,steps=4),1+random.Random(i+seed).uniform(-0.04,0.04))
    paint(o,f,rough=0.8); return o
@reg("Bosque_Round_Tree","Naturaleza","bosque")
def _():
    branch((0,0,0),(0.2,0.1,3.2),0.55,0.32,seg=9)
    branch((0.2,0.1,3.2),(0.6,0.3,5.0),0.32,0.2)
    for (a,b,r0,r1) in [((0.15,0.05,2.6),(-1.6,0.4,4.2),0.22,0.1),((0.3,0.1,3.4),(1.8,-0.6,4.6),0.2,0.09),((0.4,0.2,4.2),(-0.4,-1.6,5.4),0.16,0.08),((0.5,0.3,4.6),(0.9,1.5,5.7),0.14,0.07)]:
        branch(a,b,r0,r1)
    for k in range(5):
        an=2*math.pi*k/5+0.4; branch((0,0,0.5),(1.2*math.cos(an),1.2*math.sin(an),-0.05),0.28,0.08,seg=6)
    cols=["#1F6B3A","#2F8F46","#58B84E","#A6DB63"]
    for i,(c,r) in enumerate([((0.4,0.2,6.4),2.2),((-1.7,0.4,5.0),1.6),((1.9,-0.6,5.4),1.7),((-0.4,-1.7,5.9),1.5),((1.0,1.6,6.1),1.5),((0.1,0.3,7.9),1.4)]):
        foliage(c,r,cols,i*11)
    r=random.Random(2)
    for k in range(9):
        a=r.uniform(0,6.28); rr=r.uniform(1.2,2.0); z=r.uniform(4.6,7.4)
        fr=ico(0.16,(rr*math.cos(a),rr*math.sin(a),z),sub=1); paint(fr,"#E8453C" if k%3 else "#FFB347",rough=0.3)
    for k in range(10):
        a=r.uniform(0,6.28); d=r.uniform(0.9,2.0)
        g=cone(0.12,0.45,(d*math.cos(a),d*math.sin(a),0.2),seg=3,rot=(r.uniform(-15,15),r.uniform(-15,15),0)); paint(g,"#58B84E")
@reg("Invierno_Pine_Snow","Naturaleza","invierno")
def _():
    branch((0,0,0),(0,0,2.2),0.45,0.32,seg=8,col=("#4A3020","#5A3A24","#6B4630"))
    z=1.4; R=3.4
    for t in range(5):
        h=2.6-t*0.25; n=9+t%2
        V=[(0,0,z+h)]
        for i in range(2*n):
            a=2*math.pi*i/(2*n)+t*0.3; rr=R if i%2==0 else R*0.72
            V.append((rr*math.cos(a),rr*math.sin(a),z-(0.25 if i%2==0 else 0)))
        V.append((0,0,z+0.25))
        F=[(0,1+i,1+(i+1)%(2*n)) for i in range(2*n)]+[(len(V)-1,1+(i+1)%(2*n),1+i) for i in range(2*n)]
        o=from_pydata(V,F); jitter(o,0.06,t)
        def f(c,nrm,i,z=z,h=h):
            if nrm.z>0.25 and (c.z>z+h*0.45 or i%3==0): return "#F4FAFF" if i%2 else "#DCEBFA"
            return ["#1E5B4A","#2A7560","#174A3D"][i%3] if nrm.z>-0.1 else "#0F3A30"
        paint(o,f,rough=0.7)
        for i in range(0,2*n,2):
            a=2*math.pi*i/(2*n)+t*0.3
            d=cone(0.12,0.35,(R*0.95*math.cos(a),R*0.95*math.sin(a),z-0.4),rot=(180,0,0),seg=4); paint(d,"#F4FAFF")
        z+=h*0.62; R*=0.76
    st=brilliant(0.5,col=("#C98A1E","#FFD54A","#FFF3B0")); place(st,(0,0,z+1.1),(90,0,0))
    m=ico(2.4,(0,0,0),scale=(1,1,0.22),sub=2); organic(m,0.12,1,4); paint(m,facet_var("#EEF6FF",0.04,3))
@reg("Comun_Rock","Naturaleza","comun")
def _():
    specs=[((0,0,1.1),1.6,(1.2,1,0.85)),((1.8,0.6,0.7),1.0,(1,1.1,0.8)),((-1.5,0.9,0.55),0.85,(1.1,0.9,0.75)),((0.6,-1.4,0.4),0.6,(1,1,0.8))]
    for k,(c,r,s) in enumerate(specs):
        o=ico(r,c,scale=s,sub=1); organic(o,r*0.18,0.9/r,k*5); bevel(o,r*0.06,1,angle=20)
        def f(cc,n,i,k=k):
            if n.z>0.72: return ["#4E9A3C","#6CBB4A","#3E8233"][i%3]
            t=(n.z+1)/2
            return shade(qgrad(["#5E6470","#8A909C","#B4BAC4"],t,steps=4),1+random.Random(i+k).uniform(-0.05,0.05))
        paint(o,f,rough=0.85)
    r=random.Random(9)
    for k in range(8):
        a=r.uniform(0,6.28); d=r.uniform(2.0,3.0)
        p=ico(r.uniform(0.15,0.3),(d*math.cos(a),d*math.sin(a),0.1),sub=1,scale=(1,1,0.6)); paint(p,facet_var("#9AA0AA",0.1,k))
    for k in range(7):
        a=r.uniform(0,6.28); d=r.uniform(1.0,2.6)
        g=cone(0.1,0.4,(d*math.cos(a),d*math.sin(a),0.18),seg=3); paint(g,"#6CBB4A")
@reg("Espacio_Crystals","Naturaleza","espacio")
def _():
    def crystal(base,h,r,tilt,az,cols,seed):
        prof=[(r*0.85,0),(r,h*0.15),(r*0.92,h*0.75),(0.0,h)]
        o=profile_lathe(prof,seg=6)
        place(o,(0,0,0),(tilt,0,az)); o.location=base; _apply_tf(o)
        def f(c,n,i): return qgrad(cols,0.3+0.7*((i*37+seed)%6)/5,steps=4) if n.z<0.6 else cols[-1]
        paint(o,f,emit=0.7,rough=0.15); return o
    pals=[["#4B1E8A","#7A3DE8","#B98CFF","#EBDDFF"],["#0B5F7A","#18A7C9","#6FE3F5","#DDFBFF"],["#8A1460","#E83D9E","#FF8AD0","#FFE0F2"]]
    r=random.Random(4)
    specs=[((0,0,0.4),4.2,0.75,4,0,0),((0.9,0.4,0.3),3.0,0.55,22,30,1),((-0.9,0.3,0.3),2.6,0.5,25,160,2),((0.2,-0.9,0.3),2.2,0.45,28,260,0),((-0.4,1.0,0.3),1.8,0.4,30,100,1),((1.2,-0.6,0.2),1.4,0.32,40,310,2),((-1.3,-0.5,0.2),1.6,0.35,35,210,1)]
    for k,(b,h,rr,t,az,pi) in enumerate(specs): crystal(b,h,rr,t,az,pals[pi],k)
    base=ico(1.9,(0,0,0.2),scale=(1,1,0.35),sub=1); organic(base,0.18,1,2); paint(base,facet_var("#3A3550",0.12,1,tones=["#2C2840","#3A3550","#4A4466","#5A537A"]),rough=0.9)
    for k in range(8):
        a=r.uniform(0,6.28); d=r.uniform(1.6,2.4)
        crystal((d*math.cos(a),d*math.sin(a),0),r.uniform(0.4,0.8),0.12,r.uniform(10,40),math.degrees(a)+90,pals[k%3],k+20)
# ======================================================================= ANIMALS (+Y forward)
def eye(c,r=0.14,out=(0,1,0)):
    w=sphere(r,c,seg=10,rings=6); paint(w,"#FFFFFF",rough=0.2)
    o=Vector(out).normalized()
    pp=sphere(r*0.68,tuple(Vector(c)+o*r*0.45),seg=10,rings=6); paint(pp,"#14161C",rough=0.1)
    hl=sphere(r*0.22,tuple(Vector(c)+o*r*0.95+Vector((0,0,r*0.35))),seg=6,rings=4); paint(hl,"#FFFFFF",emit=0.6)
@reg("Animal_Whale","Animales","oceano")
def _():
    b=sphere(1.0,(0,0,0),seg=20,rings=12)
    def fn(v):
        y=v.y; k=1.0 if y>0 else 1.0
        sx=2.0*(1-0.55*max(0,-y)**1.4); sz=1.8*(1-0.5*max(0,-y)**1.3)
        return (v.x*sx, y*6.0 + (0.3 if y>0.5 else 0), v.z*sz + 0.25*max(0,-y)*1.5 + (-0.25 if (y>0.3 and v.z<0) else 0))
    deform(b,fn); place(b,(0,0,2.2))
    def f(c,n,i):
        if n.z<-0.45 and c.y>-2: return "#E8EEF5" if int((c.x+5)*3.2)%2 else "#C9D6E4"
        if n.z<-0.1: return "#5D8FC2"
        return qgrad(["#23477A","#2E5C99","#3F74B5"],(n.z+0.1)/1.1,steps=3)
    paint(b,f,rough=0.5)
    for s in (-1,1):
        fl=extrude_poly([(0,0),(1.9,-0.8),(2.2,-1.4),(1.4,-1.2),(0,-0.9)],0.18,(s*1.7,2.0,1.3),(0,20*s,0) if s>0 else (0,180-20,0)); bevel(fl,0.04,1); paint(fl,by_normal("#2E5C99","#23477A","#C9D6E4",0.4))
    for s in (-1,1):
        fk=extrude_poly([(0,0),(0.6,0.0),(2.1,-0.9),(2.4,-0.3),(1.6,0.5),(0,0.3)],0.16,(0,-6.1,2.8),(0,0,90) if s>0 else (0,180,90)); bevel(fk,0.04,1); paint(fk,by_normal("#3F74B5","#23477A","#5D8FC2",0.4))
    d=extrude_poly([(0,0),(1.2,0),(0.2,0.8)],0.14,(0,-3.2,3.6),(90,0,-90)); paint(d,"#23477A")
    for s in (-1,1): eye((s*1.85,3.3,1.85),0.2,(s,0.4,0))
    bh=cyl(0.15,0.1,(0,2.2,4.0),seg=8); paint(bh,"#14213A")
    for k,(z,r) in enumerate([(4.4,0.18),(4.9,0.28),(5.4,0.4)]):
        sp=ico(r,(0,2.2+k*0.1,z),sub=1); paint(sp,"#BFF3FF" if k%2 else "#E8FCFF",emit=0.2,rough=0.1)
    for k in range(3):
        s=ico(0.22,(0.35*(k-1)*2,2.3,5.5+0.2*(k%2)),sub=1); paint(s,"#E8FCFF",rough=0.1)
def leg(x,y,top,col,dark,hoof="#2A1E16",r=0.16,knee=0.0):
    branch((x,y,top),(x,y+knee,top*0.45),r,r*0.75,seg=6,col=(col,col,col)); ASSET[-1] and paint(ASSET[-1],col)
    branch((x,y+knee,top*0.45),(x,y,0.12),r*0.75,r*0.6,seg=6,col=(dark,dark,dark)); paint(ASSET[-1],dark)
    h=cyl(r*0.75,0.18,(x,y+0.03,0.09),seg=6); paint(h,hoof)
@reg("Animal_Deer","Animales","bosque")
def _():
    b=sphere(1.0,(0,0,0),seg=16,rings=10)
    deform(b,lambda v:(v.x*0.75,v.y*1.7,v.z*0.75+0.12*v.y))
    place(b,(0,0,2.6))
    r=random.Random(1)
    spots=set()
    def f(c,n,i):
        if n.z<-0.4: return "#F3E6CF"
        if n.z>0.5 and abs(c.x)<0.4 and r.random()<0.35: return "#F7EBD8"
        return qgrad(["#9C5A2C","#B86E36","#CF8648"],(n.z+1)/2,steps=3)
    paint(b,f)
    nk=cyl(0.38,1.4,(0,1.75,3.55),rot=(-35,0,0),seg=8,r2=0.28); paint(nk,lambda c,n,i:"#F3E6CF" if n.y>0.5 and n.z<0.3 else "#B86E36")
    h=sphere(0.5,(0,0,0),seg=12,rings=8); deform(h,lambda v:(v.x*0.85,v.y*1.4+(0.25 if v.y>0.3 else 0),v.z*0.8)); place(h,(0,2.4,4.25))
    paint(h,lambda c,n,i:"#2A1E16" if c.y>3.05 else ("#F3E6CF" if n.z<-0.3 else "#B86E36"))
    for s in (-1,1):
        eye((s*0.36,2.6,4.4),0.11,(s,0.5,0))
        e=extrude_poly([(0,0),(0.25,0.15),(0.55,0),(0.25,-0.15)],0.08,(s*0.45,2.15,4.55),(0,-25*s,90+s*25)); paint(e,by_normal("#B86E36","#E8B08A",None,2))
        a0=(s*0.2,2.2,4.65); a1=(s*0.55,2.0,5.5); a2=(s*0.9,1.6,6.3)
        branch(a0,a1,0.07,0.055,seg=5,col=("#E8DCC0",)*3); branch(a1,a2,0.055,0.04,seg=5,col=("#E8DCC0",)*3)
        branch(a1,(s*0.95,2.4,6.0),0.045,0.03,seg=5,col=("#E8DCC0",)*3); branch(((a1[0]+a2[0])/2,(a1[1]+a2[1])/2,(a1[2]+a2[2])/2),(s*0.5,1.3,6.4),0.04,0.025,seg=5,col=("#E8DCC0",)*3)
        for o in ASSET[-4:]: paint(o,facet_var("#E8DCC0",0.06,1))
    for x in (-0.45,0.45):
        leg(x,1.0,2.3,"#B86E36","#7A4422",knee=0.12); leg(x,-1.05,2.3,"#B86E36","#7A4422",knee=-0.15)
    t=cone(0.3,0.6,(0,-1.75,3.0),rot=(-120,0,0),seg=6); paint(t,lambda c,n,i:"#FFFFFF" if n.z<0 else "#B86E36")
@reg("Animal_Fox","Animales","bosque")
def _():
    b=sphere(1.0,(0,0,0),seg=16,rings=10); deform(b,lambda v:(v.x*0.6,v.y*1.35,v.z*0.6)); place(b,(0,0,1.55))
    paint(b,lambda c,n,i:"#FFF4E6" if n.z<-0.35 or (n.y>0.6 and n.z<0.4) else qgrad(["#C2410C","#E8641C","#F58A3A"],(n.z+1)/2,steps=3))
    h=sphere(0.62,(0,0,0),seg=14,rings=8)
    deform(h,lambda v:(v.x*(1.15-0.35*max(0,v.y)),v.y*1.0+(0.45*max(0,v.y)**2),v.z*0.85-0.15*max(0,v.y)))
    place(h,(0,1.6,2.25))
    paint(h,lambda c,n,i:"#14161C" if c.y>2.5 else ("#FFF4E6" if (n.z<-0.1 or (abs(c.x)>0.45 and c.z<2.2)) else ("#F58A3A" if n.z>0.5 else "#E8641C")))
    sn=cone(0.34,0.75,(0,2.35,2.1),rot=(-90,0,0),seg=6); deform(sn,lambda v:(v.x,v.y,2.1+(v.z-2.1)*0.75))
    paint(sn,lambda c,n,i:"#FFF4E6" if n.z<0.1 else "#E8641C")
    ns=ico(0.1,(0,2.72,2.12),sub=1); paint(ns,"#14161C",rough=0.2)
    for s in (-1,1):
        ear=cone(0.26,0.6,(s*0.35,1.45,2.85),rot=(-10,s*-18,0),seg=4); paint(ear,lambda c,n,i:"#2A1A12" if c.z>3.0 else "#E8641C")
        inn=cone(0.14,0.38,(s*0.35,1.58,2.78),rot=(-10,s*-18,0),seg=4); paint(inn,"#FFE2D0")
        eye((s*0.3,2.1,2.4),0.1,(s*0.6,1,0.1))
    for x in (-0.3,0.3):
        for y in (0.75,-0.75):
            branch((x,y,1.3),(x,y,0.35),0.15,0.12,seg=6); paint(ASSET[-1],"#E8641C")
            branch((x,y,0.45),(x,y+0.05,0.05),0.13,0.11,seg=6); paint(ASSET[-1],"#2A1A12")
    t=sphere(1.0,(0,0,0),seg=12,rings=8); deform(t,lambda v:(v.x*0.42*(1-0.3*max(0,v.y)),v.y*1.2,v.z*0.42))
    jitter(t,0.03,4); place(t,(0,-2.0,1.85),(-35,0,10))
    paint(t,lambda c,n,i:"#FFF4E6" if c.y<-2.65 or c.z>2.55 else qgrad(["#C2410C","#E8641C","#F58A3A"],(n.z+1)/2,steps=3))
@reg("Animal_Bird","Animales","bosque")
def _():
    p=box((3.2,0.35,0.35),(0,0,2.0)); bevel(p,0.05,1); paint(p,facet_var("#7A4E2D",0.08,2))
    for s in (-1,1):
        lf=ico(0.3,(s*1.75,0,2.1),scale=(1.2,0.6,0.25),sub=1); paint(lf,"#58B84E")
    b=sphere(1.0,(0,0,0),seg=14,rings=10); deform(b,lambda v:(v.x*0.55,v.y*0.85,v.z*0.65)); place(b,(0,0,3.0),(15,0,0))
    paint(b,lambda c,n,i:"#FF8A3D" if (n.y>0.3 and n.z<0.5) else ("#FFE3C2" if n.z<-0.5 else qgrad(["#1F4FA3","#2F6BD0","#5A93F0"],(n.z+1)/2,steps=3)))
    h=sphere(0.48,(0,0.55,3.75),seg=12,rings=8); paint(h,lambda c,n,i:"#FF8A3D" if n.y>0.4 and n.z<0.0 else "#2F6BD0")
    for k in range(3):
        cr=cone(0.1,0.45-k*0.08,(0,0.35-k*0.18,4.2-k*0.05),rot=(-30-k*15,0,0),seg=4); paint(cr,"#1F4FA3")
    bk=cone(0.15,0.42,(0,1.15,3.75),rot=(-90,0,0),seg=4); paint(bk,"#FFC23D")
    bk2=cone(0.11,0.3,(0,1.08,3.66),rot=(-100,0,0),seg=4); paint(bk2,"#E89B1A")
    for s in (-1,1): eye((s*0.3,0.82,3.85),0.09,(s*0.7,1,0))
    for s in (-1,1):
        for k in range(5):
            f=extrude_poly([(0,0),(0.25,-0.1),(0.15,-1.1-k*0.12),(0,-1.2-k*0.12),(-0.1,-0.9)],0.06,(s*0.58,0.2-k*0.13,3.15+k*0.02),(-75+k*4,s*-8,s*(-8+k*3)))
            paint(f,qgrad(["#1A3E80","#2F6BD0","#5A93F0"],k/4) if k<4 else "#14161C")
    for k in range(5):
        f=extrude_poly([(-0.12,0),(0.12,0),(0.18,-1.1),(0,-1.25),(-0.18,-1.1)],0.05,(0,-0.75,2.75),(-40,0,(k-2)*14)); paint(f,"#1F4FA3" if k%2 else "#14161C")
    for s in (-1,1):
        branch((s*0.2,0,2.5),(s*0.2,0.05,2.18),0.04,0.035,seg=5); paint(ASSET[-1],"#E89B1A")
        for a in (-30,0,30,180):
            t=cyl(0.03,0.28,(s*0.2+0.13*math.sin(rad(a)),0.05+0.13*math.cos(rad(a)),2.2),rot=(90,0,-a),seg=4); paint(t,"#E89B1A")
# ======================================================================= MUSIC
@reg("Music_Speaker_Cube","Musica","neon")
def _():
    S=4.0
    c=box((S,S*0.85,S*1.2),(0,0,S*0.6)); bevel(c,0.22,2)
    inner=inset_top(c,0.35,-0.15,select=lambda f:f.normal.y>0.9)
    paint(c,zgrad(["#1A1B2E","#26284A","#33365E"],0,S*1.2,steps=3)); paint(c,"#0E0F1C",faces=inner)
    yf=S*0.425-0.13
    sr=torus(1.25,0.16,(0,yf,1.75),rot=(90,0,0),seg=24,seg2=6); paint(sr,"#2A2A2A",rough=0.9)
    cn=cyl(1.15,0.5,(0,yf-0.2,1.75),rot=(-90,0,0),seg=24,r2=0.45,cap=False); paint(cn,lambda c,n,i:"#3A3D55" if i%2 else "#444867")
    dc=sphere(0.45,(0,yf-0.25,1.75),scale=(1,0.5,1),seg=14,rings=7); paint(dc,"#FF4FD8",emit=2.2)
    rl=torus(1.5,0.06,(0,yf+0.02,1.75),rot=(90,0,0),seg=32,seg2=4); paint(rl,"#22E5F0",emit=2.5)
    tw=cyl(0.42,0.2,(0,yf,3.85),rot=(90,0,0),seg=16); paint(tw,"#2A2A2A")
    td=sphere(0.25,(0,yf+0.08,3.85),scale=(1,0.6,1),seg=10,rings=6); paint(td,"#C9CED6",metal=0.9,rough=0.2)
    tr=torus(0.55,0.04,(0,yf+0.04,3.85),rot=(90,0,0),seg=20,seg2=4); paint(tr,"#FF4FD8",emit=2)
    for x in (-1.3,1.3):
        pt=cyl(0.25,0.15,(x,yf,3.85),rot=(90,0,0),seg=12); paint(pt,"#05060D")
    for sx in (-1,1):
        for sz in (0.12,S*1.2-0.12):
            for sy in (-1,1):
                cc=box((0.5,0.5,0.5),(sx*(S/2-0.15),sy*(S*0.425-0.15),sz if sz<1 else sz-0.12)); bevel(cc,0.08,1); paint(cc,"#C9CED6",metal=0.9,rough=0.3)
    for x in (-1.6,1.6):
        for z in (0.55,4.2):
            sc=cyl(0.09,0.08,(x,yf+0.05,z),rot=(90,0,0),seg=6); paint(sc,"#C9CED6",metal=0.9)
    hd=torus(0.6,0.1,(0,0,S*1.2+0.05),rot=(90,0,0),seg=16,seg2=6)
    bm=bmesh.new(); bm.from_mesh(hd.data); bmesh.ops.delete(bm,geom=[v for v in bm.verts if v.co.z<S*1.2+0.05],context='VERTS'); bm.to_mesh(hd.data); bm.free(); paint(hd,"#14161C")
@reg("Music_EQ_Bars_Row","Musica","neon")
def _():
    W=10
    c=box((W,2.6,1.0),(0,0,0.5)); bevel(c,0.12,2); inner=inset_top(c,0.2,-0.08); paint(c,zgrad(["#141528","#22243F"],0,1)); paint(c,"#0B0C18",faces=inner)
    fr=box((W-0.6,0.1,0.5),(0,1.31,0.5)); paint(fr,"#0B0C18")
    for i in range(10):
        k=cyl(0.14,0.12,(-4.3+i*0.95,1.38,0.55),rot=(90,0,0),seg=10); paint(k,"#C9CED6",metal=0.8)
        l=box((0.12,0.06,0.12),(-4.3+i*0.95+0.3,1.37,0.55)); paint(l,"#22E5F0" if i%3 else "#FF4FD8",emit=2)
    hs=[3,5,7,9,6,8,10,7,5,4,6,3]
    cols=["#22E5F0","#4AA8FF","#7A5CFF","#C04FFF","#FF4FD8","#FF6B9A"]
    for i,h in enumerate(hs):
        x=-W/2+0.8+i*(W-1.6)/11
        for j in range(h):
            seg=box((0.58,0.9,0.3),(x,0,1.15+j*0.4)); bevel(seg,0.04,1); paint(seg,cols[min(5,j*6//10)],emit=1.6)
        cap=box((0.62,0.94,0.12),(x,0,1.15+h*0.4+0.12)); paint(cap,"#FFFFFF",emit=2.5)
    for s in (-1,1):
        ch=box((0.3,2.8,2.2),(s*(W/2+0.1),0,1.1)); bevel(ch,0.1,1); paint(ch,"#33365E")
        ln=box((0.06,2.0,0.08),(s*(W/2+0.26),0,1.6)); paint(ln,"#22E5F0",emit=2)
@reg("Music_Piston","Musica","neon")
def _():
    b=box((3.6,3.6,0.6),(0,0,0.3)); bevel(b,0.12,1); paint(b,"#2B2E45")
    for sx in (-1,1):
        for sy in (-1,1):
            bo=cyl(0.15,0.15,(sx*1.45,sy*1.45,0.67),seg=6); paint(bo,"#C9CED6",metal=0.9)
    hz=box((3.62,3.62,0.16),(0,0,0.5)); paint(hz,lambda c,n,i:"#FFC83D" if int((c.x+c.y+10)*1.6)%2 else "#14161C")
    hs=profile_lathe([(1.3,0.6),(1.3,0.9),(1.1,1.0),(1.1,1.8),(1.25,1.9),(1.25,2.1),(0.6,2.1)],seg=20); paint(hs,lambda c,n,i:"#22E5F0" if 1.82<c.z<2.0 else "#3A3D5C",emit=0.0,metal=0.5,rough=0.35)
    for k in range(5):
        r=torus(0.62,0.12,(0,0,2.25+k*0.28),seg=18,seg2=6); paint(r,"#14161C",rough=0.8)
    rd=cyl(0.3,1.6,(0,0,2.9),seg=14); paint(rd,"#E6E8EC",metal=1,rough=0.12)
    pd=cyl(1.6,0.4,(0,0,3.85),seg=24); bevel(pd,0.08,1)
    inner=inset_top(pd,0.18,-0.05)
    paint(pd,"#2B2E45"); paint(pd,lambda c,n,i:"#FFFFFF" if (int((c.x+5)*1.4)+int((c.y+5)*1.4))%2 else "#FF4FD8",faces=inner,emit=0.4)
    gl=torus(1.6,0.07,(0,0,3.7),seg=32,seg2=4); paint(gl,"#22E5F0",emit=2.5)
@reg("Music_Beat_Pillar","Musica","neon")
def _():
    for k,(r,h,z) in enumerate([(1.9,0.4,0.2),(1.6,0.4,0.6)]):
        o=cyl(r,h,(0,0,z),seg=8,rot=(0,0,22.5)); bevel(o,0.06,1); paint(o,shade("#2B2E45",1+0.1*k))
    body=cyl(1.2,6.0,(0,0,3.8),seg=8,rot=(0,0,22.5)); paint(body,zgrad(["#1A1B2E","#33365E"],0.8,6.8))
    cols=["#22E5F0","#4AA8FF","#7A5CFF","#C04FFF","#FF4FD8","#FF6B9A"]
    for a in range(8):
        an=rad(45*a); n=Vector((math.cos(an),math.sin(an),0))
        for j in range(12):
            lit=j < (6+3*math.sin(a*1.3))+3
            p=n*(1.2*math.cos(rad(22.5))+0.03)+Vector((0,0,1.25+j*0.46))
            s=box((0.6,0.06,0.32),tuple(p),(0,0,math.degrees(an)+90)); paint(s,cols[j//2] if lit else "#1E2038",emit=1.8 if lit else 0)
    cap=cyl(1.45,0.35,(0,0,6.95),seg=8,rot=(0,0,22.5)); bevel(cap,0.06,1); paint(cap,"#3A3D5C")
    rg=torus(1.0,0.08,(0,0,7.3),seg=24,seg2=4); paint(rg,"#22E5F0",emit=2.5)
    orb=ico(0.75,(0,0,8.0),sub=1); paint(orb,facet_var("#FF4FD8",0.15,3),emit=1.5,rough=0.1)
