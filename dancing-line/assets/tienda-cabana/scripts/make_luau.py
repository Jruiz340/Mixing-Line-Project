import json
OUT="/workspace/tienda-cabana"
R=json.load(open(f"{OUT}/scripts/ui_rects.json")); U=json.load(open(f"{OUT}/ui_png/ui_png_index.json"))
MINH=44/390; MINW=44/(390*16/9)
def hit(r):
    x,y,w,h=r["x"],r["y"],r["w"],r["h"]
    if r["ui"] in("TextButton","ImageButton"):
        if h<MINH: y-= (MINH-h)/2; h=MINH
        if w<MINW: x-= (MINW-w)/2; w=MINW
    return x,y,w,h
L=["--!strict","-- TiendaUIConfig: datos para la interfaz de la TIENDA (diorama 3D frontal).",
   "-- Generado automáticamente. Coordenadas de pantalla normalizadas 0-1 (origen arriba-izquierda) dentro de un contenedor 16:9.",
   "local Config = {}","",
   "-- Cámara por defecto (modelo importado sin rotar, frente = -Z, base en Y=0, centro en X=0, Z=0)",
   "Config.CameraFOV = 30 -- grados, vertical (Camera.FieldOfView)",
   "Config.CameraCFrame = CFrame.lookAt(Vector3.new(0, 13.9, -53), Vector3.new(0, 13.9, 0))",
   "-- Cámara relativa al CENTRO de model:GetBoundingBox() (no depende de dónde quedó el pivote al importar)",
   "Config.CameraDistance = 53",
   "Config.CameraOffsetFromBBox = CFrame.new(0, 0, -53) * CFrame.Angles(0, math.pi, 0)",
   "-- La versión de Parts (.rbxmx) trae además una Part invisible 'Camara_UI' con este CFrame exacto",
   "Config.AspectRatio = 16 / 9","Config.ContentSizeStuds = Vector3.new(49.6, 27.7, 5.2)","",
   "export type Rect = { x: number, y: number, w: number, h: number, hx: number, hy: number, hw: number, hh: number, kind: string, ui: string, text: string }",
   "-- x,y,w,h = cara visible de la placa; hx,hy,hw,hh = zona táctil recomendada (mínimo ~44 pt en un teléfono de 390 pt de alto)",
   "Config.Rects = {"]
for n,r in R.items():
    hx,hy,hw,hh=hit(r)
    L.append(f'\t{n} = {{ x = {r["x"]}, y = {r["y"]}, w = {r["w"]}, h = {r["h"]}, hx = {hx:.4f}, hy = {hy:.4f}, hw = {hw:.4f}, hh = {hh:.4f}, kind = "{r["kind"]}", ui = "{r["ui"]}", text = "{r["text"]}" }},')
L+=["} :: { [string]: Rect }","","-- Piezas 2D (ui_png/). SliceCenter en píxeles de la imagen original. AssetId vacío hasta subirlas.",
    "export type Piece = { File: string, SizePx: Vector2, SliceCenter: Rect?, AssetId: string }",
    "Config.Pieces = {"]
for n,e in U.items():
    sc=e.get("slice_center"); scs=f"Rect.new({sc[0]}, {sc[1]}, {sc[2]}, {sc[3]})" if sc else "nil"
    L.append(f'\t{n} = {{ File = "{e["archivo"]}", SizePx = Vector2.new({e["tamano_px"][0]}, {e["tamano_px"][1]}), SliceCenter = {scs}, AssetId = "" }},')
L+=["}","","return Config",""]
src="\n".join(L).replace("SliceCenter: Rect?","SliceCenter: any")
open(f"{OUT}/roblox/TiendaUIConfig.lua","w").write(src); print("ok",len(R),len(U))
