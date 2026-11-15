# Genera roblox/UIJuegoV3Config.lua con los MISMOS elementos que dibujan los mockups.
import sys; sys.argv=[sys.argv[0]]
exec(open("/workspace/ui-juego-v3/scripts/juego3.py").read().split("if __name__")[0])
sys.path.insert(0,"/workspace/ui-v3-arte"); import luau_export as LX
def rec(fn,*a,**kw):
    cv=Image.new("RGBA",(1920,1080)); Mo.empezar(); fn(cv,*a,**kw); return Mo.terminar()
sinviga=lambda els:[e for e in els if e.get("p")!="viga"]
hud_el=dict(Izquierda=rec(hud_izq),Centro=rec(hud_centro),Bandeja=rec(bandeja))
pant=dict(Niveles=rec(niveles),Records=rec(records),RecordsVacio=rec(records,vacio=True),Comunidad=rec(comunidad),Editor=rec(editor),Perfil=rec(perfil))
pant={k:sinviga(v) for k,v in pant.items()}
base=[json.dumps(e,sort_keys=True) for e in pant["Editor"]]
def extra(els):
    b=list(base); out=[]
    for e in sinviga(els):
        k=json.dumps(e,sort_keys=True)
        if k in b: b.remove(k)
        else: out.append(e)
    return out
over=dict(EditorOpciones=extra(rec(editor,menu=True)),ConfirmarBorrar=extra(rec(editor,confirmar=True)))
datos=dict(jugador=D["jugador"],menu=[m[0] for m in D["menu"]],creador=[c[0] for c in D["creador"]],
  niveles=[{k:v for k,v in l.items()} for l in D["niveles"]],
  records={"PrimeraLuz":[{"nombre":n,"marca":t} for n,t in D["records"]]},
  editor=D["editor"],perfil=D["perfil"])
pz,img=LX.piezas_imagenes(R3)
out=f'''--[[
	UIJuegoV3Config  (ModuleScript)  ->  ReplicatedStorage/UIJuegoV3/UIJuegoV3Config                    · UI DEL JUEGO v3
	HUD + menús (Niveles, Récords, Comunidad, Editor, Perfil) como escenario ilustrado.
	Generado por scripts/make_config3.py: C.HUD / C.Pantallas / C.Capas son EXACTAMENTE los elementos de los mockups.

	REGLAS:
	  1. Un solo foco por pantalla (JUGAR en el HUD y en Niveles, "Ir al Editor" en Comunidad, "Crear nivel" en Editor).
	  2. El botón "Cofre del ritmo" (OFERTAS v2) NO se toca: sigue siendo OfertasBoton.client.lua.
	  3. Borrar SIEMPRE pasa por la confirmación (C.Capas.ConfirmarBorrar). Es el único botón rojo.
	  4. HUD: Izquierda anclada a la izquierda (respeta ScreenInsets.CoreUISafeInsets), Centro anclado al centro.
]]
local C = {{}}
C.VERSION = 3
C.DISENO = {{ W = 1920, H = 1080 }}
C.ROBUX = utf8.char(0xE002)
C.Imagenes = {{
{img}
}}
C.Piezas = {{
{pz}
}}
C.Colores = {{
{LX.colores()}
}}
{LX.FUENTES}

{LX.MOVIMIENTO}

-- Qué hace cada botón del HUD. tipo: "pantalla" (abre un menú v3) | "tienda" (abre la Tienda Premium v3 en esa página)
-- | "accion" (dispara ReplicatedStorage.UIJuegoV3.Accion:Fire(nombre, ...) para que tu juego responda)
C.Acciones = {{
	Tienda = {{ "tienda", "Potenciadores" }},
	Premium = {{ "tienda", "Destacado" }},
	Logros = {{ "accion", "Logros" }},
	["Récords"] = {{ "pantalla", "Records" }},
	Comunidad = {{ "pantalla", "Comunidad" }},
	Perfil = {{ "pantalla", "Perfil" }},
	Jugar = {{ "pantalla", "Niveles" }},
	Editor = {{ "pantalla", "Editor" }},
	Revisar = {{ "accion", "Revisar" }},
	Mapear = {{ "accion", "Mapear" }},
	["Dueño"] = {{ "accion", "Dueno" }},
}}
C.Tabs = {{ Niveles = "Niveles", Comunidad = "Comunidad", ["Récords"] = "Records", Perfil = "Perfil", Editor = "Editor" }}
C.FondoPared = 0.72

-- Datos de ejemplo (ui-juego v2). El cliente los reemplaza con PUENTE.datos().
C.Datos = {LX.lv(datos,0)}

{LX.ELEMENTOS_DOC}
C.HUD = {LX.lv(hud_el,0)}
C.Pantallas = {LX.lv(pant,0)}
C.Capas = {LX.lv(over,0)}   -- se dibujan encima de C.Pantallas.Editor
C.PASO_TARJETA = 330          -- separación horizontal entre planos del Editor (para mover el menú ⋯)
return C
'''
open(f"{R3}/roblox/UIJuegoV3Config.lua","w").write(out); print(len(out), {k:len(v) for k,v in over.items()})
