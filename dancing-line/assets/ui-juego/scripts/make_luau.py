import sys,os,json; sys.path.insert(0,os.path.dirname(__file__))
import pantallas as P
from ds import COL,TYPE,SPACE,RADIUS,hx
ROOT="/workspace/ui-juego"; IDX=json.load(open(f"{ROOT}/ui_png/ui_png_index.json"))
ICONS=sorted(f[:-4] for f in os.listdir(f"{ROOT}/iconos"))
def ls(s): return '"'+str(s).replace('\\','\\\\').replace('"','\\"').replace("\n","\\n")+'"'
def lv(v):
    if v is None: return "nil"
    if isinstance(v,bool): return "true" if v else "false"
    if isinstance(v,(int,float)): return repr(round(v,4)) if isinstance(v,float) else str(v)
    if isinstance(v,str): return ls(v)
    if isinstance(v,(list,tuple)): return "{"+", ".join(lv(x) for x in v)+"}"
    if isinstance(v,dict): return "{"+", ".join((f"{k} = " if k.isidentifier() else f"[{ls(k)}] = ")+lv(x) for k,x in v.items())+"}"
def screen(els):
    out=[]
    for e in els:
        d=dict(e); x,y,w,h=d["r"]; d["udim"]=[round(x/1920,4),round(y/1080,4),round(w/1920,4),round(h/1080,4)]; out.append("\t\t"+lv(d)+",")
    return "{\n"+"\n".join(out)+"\n\t}"
L=["--!nonstrict","-- UIConfig (ModuleScript) · GENERADO por scripts/make_luau.py. Fuente única: scripts/pantallas.py (igual que los mockups).",
"-- Lienzo de diseño 1920x1080. Cada elemento: n=nombre, t=tipo, a=ancla ('L' izquierda, 'C' centro, 'R' derecha, 'FULL' ancho completo),",
"-- r={x,y,ancho,alto} en px de diseño, udim={x,y,ancho,alto} = UDim2.fromScale de referencia para pantalla 16:9.",
"-- UIKit escala con k = min(altoPantalla/1080, anchoPantalla/1440) y ancla por bordes, así funciona en 16:9, 19.5:9 y 22:9.","local C = {}",
f"C.HIT_MIN = {P.HIT_MIN} -- px de diseño = 44 pt en un celular de 360 pt de alto",f"C.ZONA_ROBLOX = {lv(P.TOPBAR)} -- arriba-izquierda: nada clicable",
f"C.CONTENIDO = {lv(P.CONTENIDO)} -- área con scroll dentro del panel (Editor)","",
"-- 1) IDs: sube ui_png/ e iconos/ y pega 'rbxassetid://...'. La foto de nivel ('ref_vista_nivel.png') es solo ejemplo.","C.ASSETS = {"]
for n in IDX: L.append(f'\t{n} = "", -- ui_png/{n}.png')
for n in ICONS: L.append(f'\t{n} = "", -- iconos/{n}.png (blanco, se tiñe)')
L.append('\t["ref_vista_nivel.png"] = "", -- ejemplos/ref_vista_nivel.png (cámbiala por la imagen de cada nivel)')
L+=["}",'C.ROBUX_ICONO = "" -- id del ícono OFICIAL de Robux (no incluido). Vacío = glifo "\\u{E002}"','C.ROBUX_GLIFO = "\\u{E002}"',"","-- 2) Piezas: tamaño PNG, pad de sombra (px), ScaleType y SliceCenter","C.PIEZAS = {"]
for n,e in IDX.items():
    W,H=e["tamano_px"]; s=f'\t{n} = {{ tamano = Vector2.new({W}, {H}), pad = {e["pad_px"]}, scaleType = "{e["scale_type"]}"'
    if e.get("slice_center"): sc=e["slice_center"]; s+=f", slice = Rect.new({sc[0]}, {sc[1]}, {sc[2]}, {sc[3]})"
    L.append(s+" },")
L+=["}","","-- 3) Tokens del sistema de diseño","C.COLORES = {"]
for k,(v,u) in COL.items():
    r,g,b=[int(t) for t in hx(v)]; L.append(f"\t{k} = Color3.fromRGB({r}, {g}, {b}), -- {v} · {u}")
L+=['\toscuro = Color3.fromRGB(42, 29, 21), -- texto sobre oro',"}",
"-- Tipografía: títulos FredokaOne, texto BuilderSans (fuentes de Roblox). tamano = px de diseño a 1080",
"C.TIPOS = {"]
fm={"display":"titulo","h1":"titulo","h2":"titulo","h3":"titulo","cuerpo":"texto","pie":"texto","etiqueta":"etiqueta"}
for n,sz,wt,lh,u in TYPE: L.append(f'\t{n} = {{ tamano = {sz}, linea = {lh}, familia = "{fm[n]}" }}, -- {wt} · {u}')
L+=["}","C.FUENTES = {",'\ttitulo = Font.new("rbxasset://fonts/families/FredokaOne.json"),',
'\ttexto = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Medium),',
'\tetiqueta = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold),',"}",
f"C.ESPACIO = {lv(SPACE)} -- rejilla de 8 px",f"C.RADIOS = {lv({k:v for k,v in RADIUS.items()})}","",
"-- 4) Pantallas (datos de ejemplo del jugador). Claude cambia textos por datos reales vía refs[nombre].","C.PANTALLAS = {"]
editor=P.editor_arriba(); n0=len(editor); P._fila_nivel(editor,3,968,*P.NIVELES_ED[2])
for e in editor[n0:]: e["scroll"]=True
scr={"hud":P.hud(True,False),"hud_ofertas_cerradas":P.hud(False,False),"hud_creador":P.hud(True,True),"hud_ofertas_cerradas_creador":P.hud(False,True),
     "niveles":P.niveles(),"comunidad":P.comunidad(),"records":P.records(),"perfil":P.perfil(),"editor":editor}
for k,v in scr.items(): L.append(f"\t{k} = {screen(v)},")
L.append("}")
dlg=[e for e in P.editor_lista(confirmar=True) if e["n"] in("Velo","Dialogo","DialogoIcono","DialogoTitulo","DialogoTexto","Cancelar","ConfirmarBorrar")]
mn=[e for e in P.editor_lista(menu=True) if e["n"].startswith("Menu")]
L.append(f"-- Plantillas superpuestas\nC.DIALOGO_BORRAR = {screen(dlg)}\nC.MENU_OPCIONES = {screen(mn)} -- posicion de ejemplo (fila 2); UIKit lo mueve junto al botón ⋯")
L.append("return C")
open(f"{ROOT}/roblox/UIConfig.lua","w").write("\n".join(L)); print("ok",len(L))
