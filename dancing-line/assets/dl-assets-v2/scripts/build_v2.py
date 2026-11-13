# usage: blender -b -P build_v2.py -- [--render] [--samples N] [names...]
import sys, os, json, math
sys.path.insert(0, os.path.dirname(__file__))
import bpy
from mathutils import Vector
import kit
from kit import *
import assets_v2
from assets_v2 import REG
ROOT="/workspace/dl-assets-v2"
argv=sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else []
RENDER="--render" in argv; SAMPLES=64; RES=900
if "--samples" in argv: SAMPLES=int(argv[argv.index("--samples")+1])
names=[a for a in argv if not a.startswith("--") and not a.isdigit()] or list(REG)

def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc=bpy.context.scene; sc.unit_settings.system='NONE'

def attr_material():
    m=bpy.data.materials.new("DLv2_Attr"); m.use_nodes=True; nt=m.node_tree; N=nt.nodes; L=nt.links
    bs=N["Principled BSDF"]
    col=N.new("ShaderNodeVertexColor"); col.layer_name="Col"
    def at(n):
        a=N.new("ShaderNodeAttribute"); a.attribute_type='GEOMETRY'; a.attribute_name=n; return a
    em,mt,rg=at("Emit"),at("Metal"),at("Rough")
    L.new(col.outputs["Color"],bs.inputs["Base Color"])
    L.new(col.outputs["Color"],bs.inputs["Emission Color"])
    L.new(em.outputs["Fac"],bs.inputs["Emission Strength"])
    L.new(mt.outputs["Fac"],bs.inputs["Metallic"])
    L.new(rg.outputs["Fac"],bs.inputs["Roughness"])
    bs.inputs["Specular IOR Level"].default_value=0.4
    return m

def tris(o): return sum(len(p.vertices)-2 for p in o.data.polygons)

def check_unpainted(o):
    me=o.data
    if "Col" not in me.color_attributes: return -1
    return 0

def export(o,name,cat):
    """per-asset palette (<=256 swatches) + per-face UV; FBX with embedded texture"""
    me=o.data; ca=me.color_attributes["Col"]
    em=me.attributes["Emit"].data
    cols={}; facecol=[]
    for p in me.polygons:
        c=tuple(round(x*255) for x in ca.data[p.loop_indices[0]].color_srgb[:3])
        facecol.append(c); cols.setdefault(c,0); cols[c]+=1
    uniq=list(cols)
    if len(uniq)>256:   # quantize by merging nearest to the 256 most common
        top=sorted(uniq,key=lambda c:-cols[c])[:256]
        def near(c): return min(top,key=lambda t:sum((a-b)**2 for a,b in zip(c,t)))
        mp={c:(c if c in top else near(c)) for c in uniq}; uniq=top
    else: mp={c:c for c in uniq}
    idx={c:i for i,c in enumerate(uniq)}
    G=16; S=16; W=G*S
    px=[1.0,0.0,1.0,1.0]*(W*W)
    for c,i in idx.items():
        x0=(i%G)*S; y0=W-((i//G)+1)*S
        lin=[ (v/255) for v in c]
        for y in range(y0,y0+S):
            for x in range(x0,x0+S):
                k=(y*W+x)*4; px[k:k+3]=lin
    os.makedirs(f"{ROOT}/modelos/{cat}",exist_ok=True)
    png=f"{ROOT}/modelos/{cat}/{name}_pal.png"
    im=bpy.data.images.new(name+"_pal",W,W,alpha=False); im.pixels[:]=px
    im.filepath_raw=png; im.file_format='PNG'; im.save()
    if "UVMap" not in me.uv_layers: me.uv_layers.new(name="UVMap")
    uv=me.uv_layers["UVMap"].data
    for p,c in zip(me.polygons,facecol):
        i=idx[mp[c]]; u=((i%G)+0.5)/G; v=1-((i//G)+0.5)/G
        for li in p.loop_indices: uv[li].uv=(u,v)
    m=bpy.data.materials.new(name+"_Mat"); m.use_nodes=True; nt=m.node_tree
    tex=nt.nodes.new("ShaderNodeTexImage"); tex.image=bpy.data.images.load(png); tex.interpolation='Closest'
    nt.links.new(tex.outputs["Color"],nt.nodes["Principled BSDF"].inputs["Base Color"])
    old=list(o.data.materials); o.data.materials.clear(); o.data.materials.append(m)
    bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o
    fbx=f"{ROOT}/modelos/{cat}/{name}.fbx"
    bpy.ops.export_scene.fbx(filepath=fbx,use_selection=True,apply_scale_options='FBX_SCALE_UNITS',axis_forward='-Z',axis_up='Y',
        object_types={'MESH'},use_mesh_modifiers=True,mesh_smooth_type='FACE',path_mode='COPY',embed_textures=True,colors_type='SRGB')
    o.data.materials.clear()
    for mm in old: o.data.materials.append(mm)
    return fbx,len(uniq),png

def studio(o,out,samples=SAMPLES,res=RES,bg=("#D9E1EC","#B9C8DE")):
    sc=bpy.context.scene; sc.render.engine='CYCLES'; sc.cycles.device='CPU'; sc.cycles.samples=samples
    sc.cycles.use_denoising=True; sc.render.resolution_x=res; sc.render.resolution_y=res; sc.render.film_transparent=False
    sc.view_settings.view_transform='Standard'; sc.view_settings.look='Medium Contrast'; sc.view_settings.exposure=-0.35
    sc.cycles.max_bounces=6; sc.render.threads_mode='FIXED'; sc.render.threads=8
    bb=[o.matrix_world@Vector(c) for c in o.bound_box]
    mn=Vector((min(v.x for v in bb),min(v.y for v in bb),min(v.z for v in bb))); mx=Vector((max(v.x for v in bb),max(v.y for v in bb),max(v.z for v in bb)))
    ctr=(mn+mx)/2; rad_=(mx-mn).length/2
    # cyclorama backdrop
    bpy.ops.mesh.primitive_plane_add(size=1); fl=bpy.context.object; fl.scale=(rad_*12,rad_*12,1)
    bpy.ops.object.transform_apply(scale=True)
    import bmesh as _bm
    bm=_bm.new(); bm.from_mesh(fl.data); _bm.ops.subdivide_edges(bm,edges=bm.edges[:],cuts=30,use_grid_fill=True); bm.to_mesh(fl.data); bm.free()
    for v in fl.data.vertices:
        d=-v.co.y-rad_*1.8
        if d>0: v.co.z=d**2/(rad_*2.5)
    for p in fl.data.polygons: p.use_smooth=True
    fm=bpy.data.materials.new("bg"); fm.use_nodes=True; b=fm.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value=(*hexrgb(bg[0]),1); b.inputs["Roughness"].default_value=0.9
    fl.data.materials.append(fm)
    w=bpy.data.worlds.new("w"); sc.world=w; w.use_nodes=True; w.node_tree.nodes["Background"].inputs[0].default_value=(*hexrgb(bg[1]),1); w.node_tree.nodes["Background"].inputs[1].default_value=0.45
    def area(name,loc,energy,size,col):
        L=bpy.data.lights.new(name,'AREA'); L.energy=energy; L.size=size; L.color=col
        ob=bpy.data.objects.new(name,L); sc.collection.objects.link(ob); ob.location=loc
        d=ctr-Vector(loc); ob.rotation_euler=d.to_track_quat('-Z','Y').to_euler()
    k=rad_
    area("key",ctr+Vector((k*1.6,k*2.0,k*2.4)),900*k*k/9,k*1.6,(1.0,0.95,0.88))
    area("fill",ctr+Vector((-k*2.4,k*1.4,k*1.0)),320*k*k/9,k*2.4,(0.85,0.9,1.0))
    area("rim",ctr+Vector((-k*0.6,-k*2.6,k*2.2)),800*k*k/9,k*1.2,(1.0,1.0,1.0))
    cam=bpy.data.cameras.new("c"); cam.lens=50; co=bpy.data.objects.new("c",cam); sc.collection.objects.link(co); sc.camera=co
    dirv=Vector((0.62,1.0,0.55)).normalized()
    fov=2*math.atan(18/cam.lens); dist=rad_/math.sin(fov/2)*0.9
    co.location=ctr+dirv*dist; co.rotation_euler=(ctr-co.location).to_track_quat('-Z','Y').to_euler()
    cam.clip_end=dist*10
    sc.render.filepath=out; bpy.ops.render.render(write_still=True)

if __name__=="__main__":
    stats={}
    sp=f"{ROOT}/modelos/stats_v2.json"
    if os.path.exists(sp): stats=json.load(open(sp))
    for name in names:
        cat,theme,fn=REG[name]
        reset(); fn(); o=finish(name)
        bad=[0]
        t=tris(o)
        if "Col" not in o.data.color_attributes: print("NO COL",name)
        fbx,ncol,png=export(o,name,cat)
        o.data.materials.append(attr_material())
        stats[name]=dict(categoria=cat,tema=theme,tris=t,colores=ncol,fbx=fbx.replace(ROOT+"/",""),
            size_studs=[round(x,2) for x in o.dimensions])
        print("BUILT",name,t,"tris",ncol,"colors",tuple(round(x,1) for x in o.dimensions),flush=True)
        if RENDER:
            studio(o,f"{ROOT}/renders/{name}.png")
        json.dump(stats,open(sp,"w"),indent=1)
