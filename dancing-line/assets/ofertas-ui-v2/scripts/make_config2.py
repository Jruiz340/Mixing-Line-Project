from escena import *
def tup(v): return "{ "+", ".join(str(x) for x in v)+" }"
def build():
    pz=[];img=[]
    for n,e in IDX.items():
        sc=e.get("slice_center"); s=f"Rect.new({sc[0]}, {sc[1]}, {sc[2]}, {sc[3]})" if sc else "nil"
        pz.append(f'\t{n} = {{ tipo = "{e["scale_type"]}", slice = {s}, pad = {e["pad_px"]}, w = {e["w"]}, h = {e["h"]} }}, -- {e["uso"]}')
        img.append(f'\t{n} = "", -- {e["archivo"]}')
    for f in sorted(os.listdir(f"{OR}/arte")): img.append(f'\t{f[:-4]} = "", -- arte/{f}')
    for f in sorted(os.listdir(f"{OR}/iconos")): img.append(f'\t{f[:-4]} = "", -- iconos/{f} (blanco, se tiñe)')
    lay=["\tBOTON = {"]+[f"\t\t{k} = {tup(v)}," for k,v in BOTON.items()]+["\t},","\tPANT = {"]
    for k,v in PANT.items():
        if isinstance(v,list): lay.append(f"\t\t{k} = {{ "+", ".join(tup(t) for t in v)+" }, -- {x, y, w, h, centroEtiqueta}")
        elif isinstance(v,tuple): lay.append(f"\t\t{k} = {tup(v)},")
        else: lay.append(f"\t\t{k} = {v},")
    lay.append("\t},")
    col="\n".join(f'\t{k} = Color3.fromHex("{v[0]}"), -- {v[1]}' for k,v in COL.items())
    tpl=open(f"{OR}/scripts/OfertasConfig.template.lua").read()
    out=tpl.replace("--@@PIEZAS@@","\n".join(pz)).replace("--@@IMAGENES@@","\n".join(img)).replace("--@@LAYOUT@@","\n".join(lay)).replace("--@@COLORES@@",col)
    open(f"{OR}/roblox/OfertasConfig.lua","w").write(out); print("OfertasConfig.lua",len(out))
if __name__=="__main__": build()
