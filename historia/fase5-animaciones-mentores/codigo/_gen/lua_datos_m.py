# MentoresData.lua (ModuleScript) · Fase 3 (mentor_*). Mismo formato que GolemsData / AnimalesData. (La Fase 2 sigue en PersonajesHistoriaData.lua, sin cambios.)
import json, glob, os
RAIZ = "/workspace/mixing-line-v5/animaciones-mentores"
f = lambda v: "{ " + ", ".join(("%g" % x) for x in v) + " }"
js = []
for p in glob.glob(f"{RAIZ}/modelo/mentor_*.json"):
    d = json.load(open(p)); d["_clave"] = os.path.basename(p)[:-5]; js.append(d)
js.sort(key=lambda d: d["numero"])
FASES = {"PersonajesHistoriaData": [d for d in js if d["_clave"].startswith("sombra_")], "MentoresData": [d for d in js if d["_clave"].startswith("mentor_")]}
HOVER = {"mentor_pinta": 0.95}
TIPO = lambda k: "sombra" if k.startswith("sombra_") else ("personaje" if "lucero" in k else ("mascota" if k == "mentor_pinta" else "mentor"))
L = ["--!strict", "-- MentoresData (ModuleScript) · Mixing Line · La Última Nota · Fase 3: mentores, Pinta y Lucero (voxel de Parts)",
     "-- Claves `mentor_<nombre>`: concha, tarabita, diapason, cantera, barlovento, pinta (mariquita compañera), lucero (= la novia con nombre) y lucero_muda (con el fieltro de Sordina en los labios).",
     "-- Generado por personajes-mentores/_gen/lua_datos_m.py desde modelo/mentor_*.json. No editar a mano. Se complementa con PersonajesHistoriaData (Fase 2, claves sombra_*).",
     "-- Ejes Roblox en studs: X derecha, Y arriba, mira a -Z. Suelo Y=0. rot en grados (CFrame.Angles).",
     "-- RIG: Raiz -> body(cadera) -> head, armL/armR, legL/legR + extras por personaje (tail, tail2, hair, wingL/wingR, crit1..crit3, bug1). El padre de cada grupo está en `parents`:",
     "--   la concha de Doña Concha (tail, tail2, crit1) cuelga de Raiz y se queda fija; la bufanda de Barlovento es una cadena tail -> tail2 -> hair -> bug1; Pinta usa wingL/wingR (élitros) y tail/tail2 (alas traseras).",
     "-- Todos los grupos ya existen en ORDEN de ConstruirAnimal/AnimalAnimator: no hace falta tocar el animador.",
     "local MentoresData = {}", ""]
for d in js:
    k = d["_clave"]
    L += [f"MentoresData.{k} = {{", f'\tnombre_es = "{d["nombre_es"]}",', f'\tnumero = {d["numero"]},', f'\tbioma = "{d["bioma"]}",',
          f'\tarquetipo = "{d.get("arquetipo", "")}",', "\trig = 2,", "\trideable = false,", "\tbackHeight = 0,", f'\ttotalSize = {f(d["totalSize"])},',
          f'\tblocks = {d["blocks"]},', '\tzona = "lobby",', f'\ttipo = "{TIPO(k)}",']
    if k in HOVER: L.append(f'\thoverHeight = {HOVER[k]},')
    L += ["\tcriaturas = {"]
    for g, c in sorted(d.get("criaturas", {}).items()): L.append(f'\t\t{g} = {{ tipo = "{c["tipo"]}", modo = "{c["modo"]}" }},')
    L += ["\t},", "\tpivots = {"] + [f"\t\t{g} = {f(v)}," for g, v in d["pivots"].items()] + ["\t},", "\tparents = {"]
    L += [f'\t\t{g} = "{v}",' for g, v in d["parents"].items()] + ["\t},", "\tparts = {"]
    for p in d["parts"]:
        L.append(f'\t\t{{ name = "{p["name"]}", size = {f(p["size"])}, center = {f(p["center"])}, rot = {f(p["rot"])}, '
                 f'color = "{p["color"]}", material = "{p["material"]}", group = "{p["group"]}"'
                 + (f', reflectance = {p["reflectance"]}' if p.get("reflectance") else "")
                 + (f', transparency = {p["transparency"]}' if p.get("transparency") else "") + ' },')
    L += ["\t},", "}", ""]
L += ["return MentoresData", ""]
open(f"{RAIZ}/roblox/MentoresData.lua", "w").write("\n".join(L))
mats = sorted({p["material"] for d in js for p in d["parts"]})
print(len(js), "personajes", sum(d["blocks"] for d in js), "piezas; materiales:", mats, "KB", round(os.path.getsize(f"{RAIZ}/roblox/MentoresData.lua")/1024))
