# v2 toolkit: real Blender geometry (bevels, insets, organic facets) + per-face color zoning via 'Col' attribute
import bpy, bmesh, math, random
from mathutils import Vector, Matrix, Euler, noise
rad=math.radians
def hexrgb(h): h=h.lstrip('#'); return tuple(int(h[i:i+2],16)/255 for i in (0,2,4))
def rgbhex(c): return '#%02X%02X%02X'%tuple(max(0,min(255,round(x*255))) for x in c)
def mixc(a,b,t):
    a=hexrgb(a); b=hexrgb(b); return rgbhex([a[i]*(1-t)+b[i]*t for i in range(3)])
def shade(h,f):
    c=hexrgb(h)
    return rgbhex([x*f for x in c]) if f<1 else rgbhex([x+(1-x)*(f-1) for x in c])
def qgrad(cols,t,steps=None):
    """multi-stop gradient, optionally quantized to steps (flat-stylized banding)"""
    t=max(0,min(1,t))
    if steps: t=round(t*(steps-1))/(steps-1)
    n=len(cols)-1; i=min(int(t*n),n-1); return mixc(cols[i],cols[i+1],t*n-i)

ASSET=[]   # objects of the asset under construction
def _fin(o):
    ASSET.append(o); return o
def _apply_tf(o):
    bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o
    bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
def place(o,loc=(0,0,0),rot=(0,0,0),scale=(1,1,1)):
    o.location=loc; o.rotation_euler=[rad(a) for a in rot]; o.scale=scale; _apply_tf(o); return o
def box(size,loc=(0,0,0),rot=(0,0,0)):
    bpy.ops.mesh.primitive_cube_add(size=1); return _fin(place(bpy.context.object,loc,rot,size))
def cyl(r,h,loc=(0,0,0),rot=(0,0,0),seg=12,r2=None,cap=True):
    if r2 is None: bpy.ops.mesh.primitive_cylinder_add(vertices=seg,radius=r,depth=h,end_fill_type='NGON' if cap else 'NOTHING')
    else: bpy.ops.mesh.primitive_cone_add(vertices=seg,radius1=r,radius2=r2,depth=h,end_fill_type='NGON' if cap else 'NOTHING')
    return _fin(place(bpy.context.object,loc,rot))
def cone(r,h,loc=(0,0,0),rot=(0,0,0),seg=8):
    bpy.ops.mesh.primitive_cone_add(vertices=seg,radius1=r,radius2=0,depth=h); return _fin(place(bpy.context.object,loc,rot))
def sphere(r,loc=(0,0,0),rot=(0,0,0),scale=(1,1,1),seg=12,rings=8):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=seg,ring_count=rings,radius=r); return _fin(place(bpy.context.object,loc,rot,scale))
def ico(r,loc=(0,0,0),rot=(0,0,0),scale=(1,1,1),sub=2):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=sub,radius=r); return _fin(place(bpy.context.object,loc,rot,scale))
def torus(R,r,loc=(0,0,0),rot=(0,0,0),seg=24,seg2=8):
    bpy.ops.mesh.primitive_torus_add(major_radius=R,minor_radius=r,major_segments=seg,minor_segments=seg2); return _fin(place(bpy.context.object,loc,rot))
def from_pydata(verts,faces,loc=(0,0,0),rot=(0,0,0)):
    me=bpy.data.meshes.new("m"); me.from_pydata(verts,[],faces); me.update()
    o=bpy.data.objects.new("o",me); bpy.context.scene.collection.objects.link(o); return _fin(place(o,loc,rot))
def profile_lathe(prof,seg=16,loc=(0,0,0),rot=(0,0,0),cap_top=True,cap_bot=True):
    """prof: list of (r,z) bottom->top; revolve around Z"""
    V=[];F=[]; n=len(prof)
    for i in range(seg):
        a=2*math.pi*i/seg
        for r,z in prof: V.append((r*math.cos(a),r*math.sin(a),z))
    for i in range(seg):
        j=(i+1)%seg
        for k in range(n-1): F.append((i*n+k,j*n+k,j*n+k+1,i*n+k+1))
    if cap_bot and prof[0][0]>0: F.append(tuple(i*n for i in reversed(range(seg))))
    if cap_top and prof[-1][0]>0: F.append(tuple(i*n+n-1 for i in range(seg)))
    return from_pydata(V,F,loc,rot)
def extrude_poly(pts,depth,loc=(0,0,0),rot=(0,0,0)):
    n=len(pts); V=[(x,y,-depth/2) for x,y in pts]+[(x,y,depth/2) for x,y in pts]
    F=[tuple(range(n-1,-1,-1)),tuple(range(n,2*n))]+[(i,(i+1)%n,n+(i+1)%n,n+i) for i in range(n)]
    return from_pydata(V,F,loc,rot)
# ---------- modifiers / edits
def bake_mods(o):
    dg=bpy.context.evaluated_depsgraph_get(); me=bpy.data.meshes.new_from_object(o.evaluated_get(dg))
    old=o.data; o.modifiers.clear(); o.data=me; bpy.data.meshes.remove(old)
def bevel(o,w=0.08,seg=1,angle=35):
    m=o.modifiers.new("bv",'BEVEL'); m.width=w; m.segments=seg; m.limit_method='ANGLE'; m.angle_limit=rad(angle); m.harden_normals=False
    bake_mods(o); return o
def solidify(o,t):
    m=o.modifiers.new("s",'SOLIDIFY'); m.thickness=t; m.offset=-1; bake_mods(o); return o
def decimate_planar(o,deg=4):
    m=o.modifiers.new("d",'DECIMATE'); m.decimate_type='DISSOLVE'; m.angle_limit=rad(deg); bake_mods(o); return o
def organic(o,amp=0.15,freq=1.2,seed=0):
    me=o.data; off=Vector((seed*3.1,seed*1.7,seed*2.3))
    for v in me.vertices:
        n=noise.noise(v.co*freq+off); v.co+=v.normal*n*amp
    me.update(); return o
def jitter(o,amp=0.1,seed=0):
    r=random.Random(seed)
    for v in o.data.vertices: v.co+=Vector((r.uniform(-amp,amp),r.uniform(-amp,amp),r.uniform(-amp,amp)))
    o.data.update(); return o
def deform(o,fn):
    for v in o.data.vertices: v.co=Vector(fn(Vector(v.co)))
    o.data.update(); return o
def inset_top(o,thick=0.2,depth=-0.05,select=lambda f:f.normal.z>0.9,individual=False):
    """inset faces matching select; returns indices of the inner faces"""
    bm=bmesh.new(); bm.from_mesh(o.data); bm.faces.ensure_lookup_table()
    fs=[f for f in bm.faces if select(f)]
    if individual: res=bmesh.ops.inset_individual(bm,faces=fs,thickness=thick,depth=depth)
    else: res=bmesh.ops.inset_region(bm,faces=fs,thickness=thick,depth=depth)
    bm.normal_update()
    for f in bm.faces: f.tag=False
    for f in fs: f.tag=True
    inner=set(f.index for f in fs)
    bm.to_mesh(o.data); bm.free(); o.data.update()
    return inner
def subdivide(o,cuts=1):
    bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.subdivide_edges(bm,edges=bm.edges[:],cuts=cuts,use_grid_fill=True); bm.to_mesh(o.data); bm.free(); return o
# ---------- painting
def paint(o,col,emit=0.0,metal=0.0,rough=0.6,faces=None):
    """col: hex or fn(center,normal,index)->hex ; faces: optional set of face indices to paint (others untouched)"""
    me=o.data
    for nm,typ in (("Col",'BYTE_COLOR'),):
        if nm not in me.color_attributes: me.color_attributes.new(nm,typ,'CORNER')
    for nm in ("Emit","Metal","Rough"):
        if nm not in me.attributes: me.attributes.new(nm,'FLOAT','FACE')
    ca=me.color_attributes["Col"]; em=me.attributes["Emit"]; mt=me.attributes["Metal"]; rg=me.attributes["Rough"]
    for p in me.polygons:
        if faces is not None and p.index not in faces: continue
        c=col(p.center,p.normal,p.index) if callable(col) else col
        rgb=hexrgb(c)
        for li in p.loop_indices: ca.data[li].color_srgb=(*rgb,1)
        em.data[p.index].value=emit; mt.data[p.index].value=metal; rg.data[p.index].value=rough
    return o
def facet_var(base,amt=0.08,seed=0,tones=None):
    """per-face tone variation for faceted look"""
    def f(c,n,i):
        r=random.Random(i*7919+seed)
        if tones: return tones[r.randrange(len(tones))]
        return shade(base,1+r.uniform(-amt,amt))
    return f
def zgrad(cols,z0,z1,steps=None,var=0.0,seed=0):
    def f(c,n,i):
        h=qgrad(cols,(c.z-z0)/max(1e-6,z1-z0),steps)
        if var: h=shade(h,1+random.Random(i*31+seed).uniform(-var,var))
        return h
    return f
def by_normal(up,side,down=None,th=0.55):
    def f(c,n,i):
        if n.z>th: return up
        if down and n.z<-th: return down
        return side
    return f
# ---------- assembly
def finish(name):
    """join ASSET parts into one object, pivot = base center"""
    objs=[o for o in ASSET]
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs: o.select_set(True)
    bpy.context.view_layer.objects.active=objs[0]
    if len(objs)>1: bpy.ops.object.join()
    o=bpy.context.view_layer.objects.active; o.name=name; o.data.name=name+"_Mesh"
    mn=Vector((min(v.co.x for v in o.data.vertices),min(v.co.y for v in o.data.vertices),min(v.co.z for v in o.data.vertices)))
    mx=Vector((max(v.co.x for v in o.data.vertices),max(v.co.y for v in o.data.vertices),max(v.co.z for v in o.data.vertices)))
    off=Vector((-(mn.x+mx.x)/2,-(mn.y+mx.y)/2,-mn.z))
    for v in o.data.vertices: v.co+=off
    global LAST_OFF; LAST_OFF=off.copy()
    for p in o.data.polygons: p.use_smooth=False
    o.data.update(); ASSET.clear(); return o
