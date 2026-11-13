# hero scenes: several v2 assets composed on a Dancing-Line-style zigzag path
import sys, os, math
sys.path.insert(0, os.path.dirname(__file__))
import bpy
from mathutils import Vector
from kit import *
from assets_v2 import REG, brilliant
import build_v2 as B
ROOT="/workspace/dl-assets-v2"
argv=sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else []
SAMPLES=int(argv[0]) if argv else 64
which=argv[1:] or ["bosque","templo","neon"]
MAT=None
def inst(name,loc,rotz=0,scale=1.0):
    REG[name][2](); o=finish(name)
    o.location=loc; o.rotation_euler=(0,0,rad(rotz)); o.scale=(scale,)*3
    o.data.materials.append(MAT); return o
def mesh_parts(fn,name):
    fn(); o=finish(name); o.data.materials.append(MAT); return o
def path(cells,trim="#22E5F0",top="#F7F3EA",head_col="#FF4FD8",trail_upto=None):
    """cells: list of (kind,x,y,rot)"""
    for k,x,y,r in cells:
        nm="DL_Tile_Straight_8" if k=="S" else "DL_Tile_Corner"
        inst(nm,(x,y,0),r)
    return cells
def trail(points,col,w=1.4,h=0.8,z=1.15):
    for a,b in zip(points[:-1],points[1:]):
        a=Vector((*a,0)); b=Vector((*b,0)); d=b-a; L=d.length
        o=box((w if abs(d.x)<1e-3 else L+w, L+w if abs(d.x)<1e-3 else w, h),((a+b)/2).to_tuple()[:2]+(z+h/2,))
        bevel(o,0.08,1); paint(o,col,emit=0.8,rough=0.3)
    hd=box((1.7,1.7,1.7),(points[-1][0],points[-1][1],z+0.85)); bevel(hd,0.12,2); paint(hd,shade(col,1.2),emit=1.2,rough=0.2)
    import kit as _k
    o=finish("Trail"); o.data.materials.append(MAT); o.location=-_k.LAST_OFF; return o
def ground(col,size=400,z=0.0,water=False):
    bpy.ops.mesh.primitive_plane_add(size=size,location=(0,0,z)); g=bpy.context.object
    m=bpy.data.materials.new("g"); m.use_nodes=True; bs=m.node_tree.nodes["Principled BSDF"]
    bs.inputs["Base Color"].default_value=(*hexrgb(col),1); bs.inputs["Roughness"].default_value=0.25 if water else 0.95
    g.data.materials.append(m)
def env(img,strength=1.0,sunrot=0):
    sc=bpy.context.scene; w=bpy.data.worlds.new("w"); sc.world=w; w.use_nodes=True; nt=w.node_tree
    t=nt.nodes.new("ShaderNodeTexEnvironment"); t.image=bpy.data.images.load(img)
    mp=nt.nodes.new("ShaderNodeMapping"); tc=nt.nodes.new("ShaderNodeTexCoord"); mp.inputs["Rotation"].default_value[2]=rad(sunrot)
    nt.links.new(tc.outputs["Generated"],mp.inputs["Vector"]); nt.links.new(mp.outputs["Vector"],t.inputs["Vector"])
    bg=nt.nodes["Background"]; nt.links.new(t.outputs["Color"],bg.inputs["Color"]); bg.inputs["Strength"].default_value=strength
def sun(rot,energy,col=(1,0.95,0.85),angle=4):
    L=bpy.data.lights.new("sun",'SUN'); L.energy=energy; L.color=col; L.angle=rad(angle)
    o=bpy.data.objects.new("sun",L); bpy.context.scene.collection.objects.link(o); o.rotation_euler=[rad(a) for a in rot]
def camera(loc,target,lens=40):
    sc=bpy.context.scene; c=bpy.data.cameras.new("c"); c.lens=lens; c.clip_end=2000; o=bpy.data.objects.new("c",c); sc.collection.objects.link(o); sc.camera=o
    o.location=loc; o.rotation_euler=(Vector(target)-Vector(loc)).to_track_quat('-Z','Y').to_euler()
def render(out,exposure=-0.3):
    sc=bpy.context.scene; sc.render.engine='CYCLES'; sc.cycles.samples=SAMPLES; sc.cycles.use_denoising=True
    sc.render.resolution_x=1600; sc.render.resolution_y=900; sc.view_settings.view_transform='Standard'; sc.view_settings.look='Medium Contrast'; sc.view_settings.exposure=exposure
    sc.render.threads_mode='FIXED'; sc.render.threads=8; sc.cycles.max_bounces=5
    sc.render.filepath=out; bpy.ops.render.render(write_still=True); print("SAVED",out,flush=True)
# zigzag helper on a 4-stud cell grid: returns tile cells, trail points, ordered cell centers
def zig(segs,start=(0,0)):
    cur=Vector((start[0],start[1]-4,0)); d=Vector((0,1,0)); cells=[]; pts=[(cur.x,cur.y)]; seq=[]
    for i,n in enumerate(segs):
        for k in range(n):
            c=cur+d*6; cells.append(("S",c.x,c.y,0 if d.y else 90)); seq+= [cur+d*4,cur+d*8]; cur=cur+d*8
        if i==len(segs)-1: break
        cur=cur+d*4; seq.append(cur.copy())
        cells.append(("C",cur.x,cur.y,90 if d.y else -90)); pts.append((cur.x,cur.y))
        d=Vector((1,0,0)) if d.y else Vector((0,1,0))
    pts.append(((cur).x,(cur).y))
    return cells,pts,[(v.x,v.y) for v in seq]
def ground2(c1,c2,scale=0.04):
    bpy.ops.mesh.primitive_plane_add(size=600); g=bpy.context.object
    m=bpy.data.materials.new("g"); m.use_nodes=True; nt=m.node_tree; bs=nt.nodes["Principled BSDF"]; bs.inputs["Roughness"].default_value=0.95
    n=nt.nodes.new("ShaderNodeTexNoise"); n.inputs["Scale"].default_value=scale*1500; n.inputs["Detail"].default_value=2
    r=nt.nodes.new("ShaderNodeValToRGB"); r.color_ramp.interpolation='CONSTANT'
    r.color_ramp.elements[0].color=(*hexrgb(c1),1); r.color_ramp.elements[1].position=0.52; r.color_ramp.elements[1].color=(*hexrgb(c2),1)
    nt.links.new(n.outputs["Fac"],r.inputs["Fac"]); nt.links.new(r.outputs["Color"],bs.inputs["Base Color"]); g.data.materials.append(m)
def scene_bosque():
    B.reset(); global MAT; MAT=B.attr_material()
    cells,pts,seq=zig([2,1,2,2,2])
    path(cells); trail(pts[:3]+[seq[12]],"#FF4FD8")
    inst("DL_Gate_Start",(0,4,0.9),0,0.55)
    X=lambda i,dx=0,dy=0:(seq[min(i,len(seq)-1)][0]+dx,seq[min(i,len(seq)-1)][1]+dy,0)
    inst("Bosque_Windmill",X(7,-20,6),-60,1.0)
    inst("Bosque_Round_Tree",X(1,-7),0,1.1); inst("Bosque_Round_Tree",X(4,9,-3),70,0.9); inst("Bosque_Round_Tree",X(18,9,2),20,1.2)
    inst("Invierno_Pine_Snow",X(14,-9,4),0,0.9); inst("Bosque_Round_Tree",X(20,-8,0),140,1.0)
    inst("Comun_Rock",X(9,0,-7),30,0.9); inst("Comun_Rock",X(0,6,0),200,0.7)
    inst("Animal_Deer",X(11,4,-6),-140,1.0); inst("Animal_Fox",X(5,-6,-2),-120,1.0)
    inst("Animal_Bird",X(13,-5,3),-135,0.8)
    for i in (14,15,16,17,19): g=inst("DL_Gem",X(i),0,0.6); g.location.z=2.3
    c=inst("DL_Crown",X(21),20,0.8); c.location.z=1.4
    ground2("#5FA04E","#6FB257")
    env(f"{ROOT}/renders/_env/Sky_Bosque_Dia_equirect.png",0.9,0)
    sun((50,0,140),3.2)
    tx,ty=seq[11]; camera((tx-34,ty-34,30),(tx,ty+4,0),34)
    render(f"{ROOT}/renders/escena_01_bosque.png")
def scene_templo():
    B.reset(); global MAT; MAT=B.attr_material()
    cells,pts,seq=zig([2,1,1,2,1])
    path(cells); trail(pts[:3]+[seq[9]],"#FFB347")
    X=lambda i,dx=0,dy=0:(seq[min(i,len(seq)-1)][0]+dx,seq[min(i,len(seq)-1)][1]+dy,0)
    inst("Templo_Pagoda",X(8,-16,6),20,1.0)
    inst("Bosque_Wood_Bridge",X(4,16,-2),0,0.8)
    inst("Espacio_Crystals",X(11,6,-6),0,1.0); inst("Comun_Rock",X(1,-6),0,0.8)
    inst("Invierno_Pine_Snow",X(0,-9,-4),0,0.8); inst("Bosque_Round_Tree",X(15,-8,2),0,1.0)
    inst("Animal_Whale",X(13,22,6),200,0.9).location.z=-1.2
    for i in (10,11,12,13): g=inst("DL_Gem",X(i),0,0.6); g.location.z=2.3
    c=inst("DL_Crown",X(len(seq)-1),0,0.8); c.location.z=1.4
    ground2("#5FB8CC","#7FCBDB",0.02)
    env(f"{ROOT}/renders/_env/Sky_Bosque_Dia_equirect.png",0.9,70)
    sun((55,0,60),3.0,(1,0.88,0.7))
    tx,ty=seq[8]; camera((tx-36,ty-30,28),(tx,ty+4,0),34)
    render(f"{ROOT}/renders/escena_02_templo.png")
def scene_neon():
    B.reset(); global MAT; MAT=B.attr_material()
    cells,pts,seq=zig([2,1,2,1,2])
    path(cells); trail(pts[:3]+[seq[11]],"#22E5F0")
    X=lambda i,dx=0,dy=0:(seq[min(i,len(seq)-1)][0]+dx,seq[min(i,len(seq)-1)][1]+dy,0)
    inst("Voxel_Tower",X(8,-14,4),0,0.9)
    for i,dx,dy in [(0,-6,0),(2,6,0),(5,-6,6),(9,6,-6),(13,-6,6),(17,6,-6)]: inst("Music_Beat_Pillar",X(i,dx,dy),0,0.7)
    inst("Music_Speaker_Cube",X(4,7,-7),135,1.0); inst("Music_Speaker_Cube",X(12,-7,7),150,0.9)
    inst("Music_EQ_Bars_Row",X(7,-9,9),135,0.9)
    inst("Music_Piston",X(11,6.5,-6.5),0,0.9); inst("Music_Piston",X(15,-6.5,6.5),0,0.9)
    inst("Espacio_Crystals",X(18,8,0),0,1.0)
    for i in (12,13,14,15,16): g=inst("DL_Gem",X(i),0,0.6); g.location.z=2.3
    c=inst("DL_Crown",X(len(seq)-1),0,0.8); c.location.z=1.4
    ground2("#16143A","#1E1A4A",0.02)
    env(f"{ROOT}/renders/_env/Sky_Voxel_Noche_equirect.png",1.3,-40)
    sun((55,0,-30),1.0,(0.65,0.7,1.0))
    tx,ty=seq[10]; camera((tx-34,ty-32,28),(tx,ty+4,0),34)
    render(f"{ROOT}/renders/escena_03_neon.png",0.0)
for w in which: {"bosque":scene_bosque,"templo":scene_templo,"neon":scene_neon}[w]()
