# Exporta a Luau lo que dibujan los mockups v3 (piezas, imágenes, elementos grabados por página).
import os, json, re
def lv(v, ind=1):
    t = "\t" * ind
    if v is None: return "nil"
    if isinstance(v, bool): return "true" if v else "false"
    if isinstance(v, (int, float)):
        f = round(float(v), 1); return str(int(f)) if f == int(f) else str(f)
    if isinstance(v, str): return json.dumps(v, ensure_ascii=False)
    if isinstance(v, (list, tuple)):
        if all(isinstance(x, (int, float)) and not isinstance(x, bool) for x in v): return "{ " + ", ".join(lv(x) for x in v) + " }"
        if all(isinstance(x, dict) for x in v) and v:
            return "{\n" + "".join(f"{t}\t{lv(x, ind + 1)},\n" for x in v) + t + "}"
        return "{ " + ", ".join(lv(x, ind) for x in v) + " }"
    if isinstance(v, dict):
        parts = []
        for k, x in v.items():
            key = k if re.match(r"^[A-Za-z_][A-Za-z0-9_]*$", k) else f"[{json.dumps(k, ensure_ascii=False)}]"
            parts.append(f"{key} = {lv(x, ind + 1)}")
        s = "{ " + ", ".join(parts) + " }"
        if len(s) < 200 and "\n" not in s: return s
        return "{\n" + "".join(f"{t}\t{p},\n" for p in parts) + t + "}"
    raise TypeError(type(v))
def piezas_imagenes(root):
    idx = json.load(open(f"{root}/ui_png/ui_png_index.json")); pz = []; img = []
    for n, e in idx.items():
        sc = e.get("slice_center"); s = f"Rect.new({sc[0]}, {sc[1]}, {sc[2]}, {sc[3]})" if sc else "nil"
        pz.append(f'\t{n} = {{ tipo = "{e["scale_type"]}", slice = {s}, pad = {e["pad_px"]}, w = {e["w"]}, h = {e["h"]} }}, -- {e["uso"]}')
        img.append(f'\t{n} = "", -- {e["archivo"]}')
    for f in sorted(os.listdir(f"{root}/arte")): img.append(f'\t{f[:-4]} = "", -- arte/{f}')
    for f in sorted(os.listdir(f"{root}/iconos")): img.append(f'\t{f[:-4]} = "", -- iconos/{f} (blanco, se tiñe)')
    return "\n".join(pz), "\n".join(img)
def colores():
    import motor, ds
    return "\n".join(f'\t{k} = Color3.fromHex("{v[0]}"), -- {v[1]}' for k, v in ds.COL.items())
MOVIMIENTO = """C.Movimiento = {
	velo = { 0.25, "Quad", "Out" },          -- blur 0 -> 18 + velo
	marco = { 0.30, "Quint", "Out" },        -- viga y pestañas bajan 40 px
	caer = { 0.45, "Back", "Out" },          -- objetos caen 60 px a su sitio (estante, cartel, estandarte)
	pop = { 0.35, "Back", "Out" },           -- héroe 0.6 -> 1
	golpe = { 0.22, "Back", "Out" },         -- sellos de cera: escala 1.6 -> 1, rotación +25° -> final
	balanceo = { 1.2, "Elastic", "Out" },    -- etiquetas colgantes / placas: rotación +-6° -> final
	girar = { 60, "Linear", "InOut" },       -- rayos del foco: 360° en 60 s (no en movimiento reducido)
	latido = { 0.6, "Sine", "InOut" },       -- botón dorado: 1 -> 1.04 -> 1 cada C.LATIDO_CADA s
	presion = { 0.08, "Quad", "Out" },
	soltar = { 0.18, "Back", "Out" },
	pestana = { 0.35, "Back", "Out" },       -- disco gira 360° al elegirlo
	cerrar = { 0.22, "Quint", "In" },
	revelacion = { 0.45, "Back", "Out" },
}
C.ESCALON = 0.05        -- retardo entre elementos animados de una página (stagger)
C.LATIDO_CADA = 4
function C.tween(nombre: string, repeticiones: number?, reversa: boolean?, retardo: number?)
	local m = C.Movimiento[nombre]
	return TweenInfo.new(m[1], Enum.EasingStyle[m[2]], Enum.EasingDirection[m[3]], repeticiones or 0, reversa or false, retardo or 0)
end"""
FUENTES = """-- Mockups: títulos en Lilita One, texto en Fredoka. En Roblox: FredokaOne (títulos) y BuilderSans (texto).
C.Fuentes = {
	titulo = Font.new("rbxasset://fonts/families/FredokaOne.json"),
	texto = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold),
}"""
ELEMENTOS_DOC = """--[[ Formato de cada elemento (px de diseño en un marco 1920x1080; rot en grados, sentido de los mockups -> el kit usa -rot):
	t = "img"    p = pieza de ui_png (C.Piezas)      r = {x,y,w,h}  a = opacidad  rot  id  anim
	t = "arte"   p = "arte_*" (siempre Fit)          r  a  rot  flip  oscuro (0..1 multiplica el color)
	t = "icono"  p = "ic_*" (blanco, se tiñe col)    r  col
	t = "txt"    s = texto  tam  fuente ("titulo"|"texto")  col  alin ("izq"|"centro"|"der")  borde (color UIStroke)  grosor  tachado  dorado
	t = "precio" n = Robux (referencia: el cliente pone el precio REAL)  tam  col
	t = "grupo"  r  rot  hijos = { ... } (coordenadas relativas al grupo)   (etiquetas colgantes, sellos)
	t = "linea"  r  grosor  col  inv (diagonal de arriba-dcha a abajo-izq)
	id: los que empiezan por "Comprar_" son interactivos (ImageButton). anim: pop | caer | golpe | balanceo | girar
]]"""
