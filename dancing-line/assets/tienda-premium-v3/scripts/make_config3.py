# Genera roblox/TiendaPremiumV3Config.lua a partir de los MISMOS elementos que dibujan los mockups.
import sys; sys.argv=[sys.argv[0]]
exec(open("/workspace/tienda-premium-v3/scripts/tienda3.py").read().split("if __name__")[0])
sys.path.insert(0,"/workspace/ui-v3-arte"); import luau_export as LX
from PIL import Image
def grabar(fn,*a,**kw):
    cv=Image.new("RGBA",(1920,1080)); Mo.empezar(); fn(cv,*a,**kw); return Mo.terminar()
paginas={n:grabar(f,0) for n,f in PAGINAS.items()}
paginas_tuyo={"Destacado":grabar(destacado,0,tuyo=True)}
pest={}; marco_el=None
for n,_ in PESTANAS:
    el=grabar(marco,n)
    pest[n]=[e for e in el if e["r"][0]<300]
    if marco_el is None: marco_el=[e for e in el if e["r"][0]>=300]
Mo.empezar(); rv=revelacion(); rev=Mo.terminar()
fondo_pared={n:(0.82 if n in ("Títulos","Accesorios") else 0.55) for n in PAGINAS}
# datos de ejemplo (v2) con huecos para IDs reales
def prod(d,campo="productId"):
    d=dict(d); d.pop("arte",None) if False else None
    if "precio" in d and campo not in d: d[campo]=0
    return d
datos=dict(
  ofertas=[{**{k:v for k,v in o.items() if k!="contenido"},"contenido":[c[1] for c in o["contenido"]] if "contenido" in o else None} for o in D["ofertas"]],
  potenciadores=[prod(x) for x in D["potenciadores"]], accesorios=[prod(x) for x in D["accesorios"]],
  titulos=[prod(x) for x in D["titulos"]], notas=[prod(x) for x in D["notas"]], saldo=13267, multiplicador=D["multiplicador"])
for o in datos["ofertas"]:
    if o["contenido"] is None: o.pop("contenido")
pz,img=LX.piezas_imagenes(R3)
out=f'''--[[
	TiendaPremiumV3Config  (ModuleScript)  ->  ReplicatedStorage/TiendaPremiumV3/TiendaPremiumV3Config      · TIENDA PREMIUM v3
	Escaparate ilustrado: héroes en pedestales, pociones en estante, maniquí, estandartes y tesoro creciente.
	Generado por scripts/make_config3.py: C.Paginas / C.Marco / C.Pestanas son EXACTAMENTE los elementos de los mockups.

	REGLAS DE ORO (no romper):
	  1. Precio en Robux real: MarketplaceService:GetProductInfoAsync (Product) o (GamePass). 'precio' es solo referencia.
	  2. Sin anclas falsas: los "+10 % / +20 % / +35 %" de Notas son reales (cantidad vs. el paquete de 500 a igual precio por Robux).
	  3. Sin temporizadores falsos. El único contador es el tiempo REAL que le queda a un potenciador activo.
	  4. Un solo foco por página: el héroe con luz y el ÚNICO botón dorado lleno. El resto: botón oscuro.
	  5. No dibujamos el logo de Robux: C.ROBUX = utf8.char(0xE002) en el texto del precio.
	  6. Copia para todas las edades: nada de "¡COMPRA YA!" ni presión.
]]
local C = {{}}
C.VERSION = 3
C.DISENO = {{ W = 1920, H = 1080 }}   -- marco centrado; k = min(ancho/1920, alto/1080). Viga y velo cubren todo el ancho.
C.ROBUX = utf8.char(0xE002)

-- 1) IDs de imagen: sube ui_png/, arte/ e iconos/ y pega "rbxassetid://..." (vacío = hueco gris en Studio)
C.Imagenes = {{
{img}
}}
-- 2) Piezas: ScaleType + SliceCenter + pad
C.Piezas = {{
{pz}
}}
C.Colores = {{
{LX.colores()}
}}
{LX.FUENTES}

{LX.MOVIMIENTO}

-- 3) Productos (datos de ejemplo de la Tienda Premium v2). Pon tus IDs: gamepassId (pases) / productId (developer products).
--    estado: "comprar" | "precio" | "tuyo" | "equipado" | "activo" | "bloqueado". El cliente lo reemplaza con el estado real (PUENTE).
C.Datos = {LX.lv(datos,0)}
C.PESTANAS = {LX.lv([p[0] for p in PESTANAS],0)}
C.FondoPared = {LX.lv(fondo_pared,0)}   -- opacidad de la pared de tablones detrás de cada página

{LX.ELEMENTOS_DOC}
C.Marco = {LX.lv(marco_el,0)}
C.Pestanas = {LX.lv(pest,0)}
C.Paginas = {LX.lv(paginas,0)}
C.PaginasTuyo = {LX.lv(paginas_tuyo,0)}   -- Destacado cuando ya tiene Pack y VIP
C.Revelacion = {LX.lv(rev,0)}
return C
'''
open(f"{R3}/roblox/TiendaPremiumV3Config.lua","w").write(out); print("TiendaPremiumV3Config.lua",len(out))
