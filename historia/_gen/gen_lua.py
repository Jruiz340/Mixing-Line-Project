import sys; sys.path.insert(0,'/workspace/mixing-line-v5/historia/_gen')
from datos_cap import CAPS, ACTOS
from datos_resto import *
from datos_babble import BABBLE
from datos_dialogos import DIALOGOS
NEG={1,3,6,8,10}
def q(s): return '"'+str(s).replace('\\','\\\\').replace('"','\\"').replace('\n','\\n')+'"'
def lst(xs): return "{ "+", ".join(q(x) for x in xs)+" }"
L=[]
w=L.append
w("""--[[
	StoryData · «La Última Nota» (historia de Mixing Line)  ·  versión 1  ·  27/11/2026
	Datos PUROS (sin Roblox: se prueban en Lune/Luau) + cuentas de progreso.
	Va en ReplicatedStorage.DancingLine.StoryData. Nada aquí es aleatorio.

	El `progreso` que reciben las funciones es el registro que ya guarda
	ProgressService, más dos tablas de la historia:
	  progreso[nivelHistoria] = { done = bool, diamonds = n, crowns = n, of = n }
	  progreso._story = { flags = { [flag] = true }, pages = { [id] = true }, seen = { [escena] = true } }
	`nivelHistoria` es el `id` de abajo (p. ej. "teclas_de_marfil"); `levelId` es el
	id real del nivel en LevelData/Levels cuando exista (false = aún no hecho).

	[CONFIRMAR CON CLAUDE] marcados en la biblia: Espejo, Dúo de pareja, la zona
	subterránea y cómo se cuentan las notas de historia en ProgressService.
]]

local StoryData = {}
StoryData.VERSION = 1
""")
w('StoryData.TITULO = "La Última Nota"')
w('StoryData.LUCERO = { name = "Lucero", companera = "Pinta" } -- el nombre es solo una etiqueta: cámbialo aquí')
w('StoryData.NOTA_BASE = 48 -- Do3 (MIDI); la tecla n suena NOTA_BASE + n - 1')
w("")
# actos
w("StoryData.ACTOS = {")
for a in range(1,6):
    A=ACTOS[a]; caps=[c['id'] for c in CAPS if c['act']==a]
    k=[x for x in CONCERTINOS if x['act']==a][0]
    forma = "lineal" if a in (1,4) else "libre"
    w(f"\t[{a}] = {{ id = {a}, nombre = {q(A['nombre'])}, sub = {q(A['sub'])}, cielo = {q(A['cielo'])}, mentor = {q(A['mentor'])}, miedo = {q(A['miedo'])}, forma = {q(forma)},")
    w(f"\t\tcapitulos = {lst(caps)}, concertino = {q(k['id'])}, bpm = {{ {A['bpm'][0]}, {A['bpm'][1]} }} }},")
w("}\n")
# niveles
ORDEN=[]
w("StoryData.NIVELES = {")
def nivel(id,tipo,n,act,nombre,extra):
    w(f"\t[{q(id)}] = {{ id = {q(id)}, tipo = {q(tipo)}, n = {n}, act = {act}, nombre = {q(nombre)}, {extra} }},")
ORDEN.append("prologo_tutorial")
w(f"\t[\"prologo_tutorial\"] = {{ id = \"prologo_tutorial\", tipo = \"prologo\", n = 0, act = 0, nombre = \"Tutorial\", lugar = {q(PROLOGO['lugar'])}, cielo = \"primavera\", bpm = {{ 128, 128 }}, levelId = false, existente = {q(PROLOGO['existente'])}, audioId = \"\", requiere = {{}}, recompensa = {{ notas = 0 }}, beats = {lst(PROLOGO['beats'])} }},")
def req_cap(c):
    n=c['n']; a=c['act']; caps=[x for x in CAPS if x['act']==a]
    prev_conc = None
    if a==1:
        prev = "prologo_tutorial" if n==1 else CAPS[n-2]['id']
        return f"{{ completa = {{ {q(prev)} }} }}"
    pc=[x for x in CONCERTINOS if x['act']==a-1][0]['id']
    pos=n-caps[0]['n']  # 0..4
    if a==4:
        prev = pc if pos==0 else CAPS[n-2]['id']
        return f"{{ completa = {{ {q(prev)} }} }}"
    if pos<4: return f"{{ completa = {{ {q(pc)} }} }}"
    four=[x['id'] for x in caps[:4]]
    return f"{{ completa = {{ {q(pc)} }}, algunos = {{ n = 3, de = {lst(four)} }} }}"
for c in CAPS:
    i=c['n']-1
    ORDEN.append(c['id'])
    ex = q(c['existente']) if c['existente'] else "false"
    extra=(f"golem = {q(c['golem'])}, golemNombre = {q(c['gnombre'])}, nota = {48+i}, tecla = {q('negra' if (i%12) in NEG else 'blanca')}, lugar = {q(c['lugar'])}, cielo = {q(c['cielo'])}, "
      f"animo = {q(c['mood'])}, bpm = {{ {c['bpm'][0]}, {c['bpm'][1]} }}, foco = {q(c['foco'])}, levelId = false, existente = {ex}, audioId = \"\", "
      f"requiere = {req_cap(c)}, recompensa = {{ notas = 60, estela = {q(c['estela'])} }}, despierta = {q(c['despierta'])}, babble = {q(BABBLE[c['golem']])}, "
      f"aparece = {q(c['aparece'])}, beats = {lst(c['beats'])}")
    nivel(c['id'],"capitulo",c['n'],c['act'],c['nivel'],extra)
    if c['n']%5==0:
        k=[x for x in CONCERTINOS if x['act']==c['act']][0]
        ORDEN.append(k['id'])
        caps5=[x['id'] for x in CAPS if x['act']==c['act']]
        hilo={1:"Hilo del Alba",2:"Hilo del Mediodía",3:"Hilo del Atardecer",4:"Hilo de la Noche",5:"Hilo de la Cima"}[c['act']]
        extra=(f"lugar = \"el Escenario\", cielo = {q(ACTOS[c['act']]['cielo'])}, bpm = {{ {k['bpm'][0]}, {k['bpm'][1]} }}, mezcla = {lst(k['mezcla'])}, jefe = {q(k['jefe'])}, levelId = false, existente = false, audioId = \"\", "
          f"requiere = {{ completa = {lst(caps5)} }}, recompensa = {{ notas = 150, hilo = {q(hilo)} }}, pasa = {q(k['pasa'])}, premio = {q(k['premio'])}")
        nivel(k['id'],"concertino",c['act'],c['act'],k['nombre'],extra)
ORDEN.append("la_ultima_nota"); ORDEN.append("bis")
partes="{ "+", ".join("{ "+q(a)+", "+q(b)+" }" for a,b in FINAL['partes'])+" }"
nivel("la_ultima_nota","final",26,6,FINAL['nombre'],f"lugar = {q(FINAL['lugar'])}, cielo = \"cosmos\", bpm = {{ 100, 60 }}, partes = {partes}, levelId = false, existente = false, audioId = \"\", requiere = {{ completa = {{ \"gran_concertino\" }} }}, recompensa = {{ notas = 500, hilo = \"Hilo de la Última Nota\" }}, premio = {q(FINAL['premio'])}")
nivel("bis","bis",27,6,BIS['nombre'],f"lugar = {q(BIS['lugar'])}, cielo = \"primavera\", bpm = {{ 110, 110 }}, levelId = false, existente = false, audioId = \"\", requiere = {{ completa = {{ \"la_ultima_nota\" }} }}, recompensa = {{ notas = 200 }}")
w("}\n")
w("StoryData.ORDEN = "+lst(ORDEN)+"\n")
# zonas
w("-- Desbloqueos: `cuando` usa { completa = id } | { abierto = id } | { pagina = id } | { acto = n }  (acto n completo = su Concertino hecho)")
w("StoryData.DESBLOQUEOS = {")
Z={ "zona_granja":("completa","terrazas_de_primavera"),"zona_otono":("completa","otono_dorado"),"zona_bambu":("completa","bosque_de_bambu"),"zona_selva":("completa","selva_inquieta"),
"zona_oeste":("completa","canon_del_eco_rojo"),"zona_desierto":("completa","dunas_que_susurran"),"zona_sabana":("completa","sabana_de_acacias"),"zona_invierno":("completa","valle_invernal"),
"zona_muelle":("completa","concertino_mediodia"),"zona_foso":("completa","concertino_atardecer"),"zona_camara_eco":("pagina","plano"),"zona_mirador":("completa","concertino_mediodia"),
"zona_teclado":("siempre",""),"zona_escenario":("siempre","")}
for z in DESBLOQUEOS_ZONAS:
    k,v=Z[z[0]]
    cuando = "{ siempre = true }" if k=="siempre" else f"{{ {k} = {q(v)} }}"
    w(f"\t{{ id = {q(z[0])}, tipo = \"zona\", nombre = {q(z[2])}, cuando = {cuando}, dura = {'true' if z[4].startswith('Duro') else 'false'} }},")
CI={"primavera":None,"amanecer":("completa","concertino_alba"),"dia":("completa","concertino_mediodia"),"atardecer":("completa","concertino_atardecer"),"noche":("completa","concertino_atardecer"),"tormenta":("completa","nubes_de_tormenta"),"aurora":("completa","aurora_boreal"),"cosmos":("completa","la_ultima_nota")}
for c in CIELOS:
    k=CI[c[0]]; cuando="{ siempre = true }" if k is None else f"{{ {k[0]} = {q(k[1])} }}"
    w(f"\t{{ id = {q('cielo_'+c[0])}, tipo = \"cielo\", nombre = {q(c[1])}, sky = {q(c[0])}, cuando = {cuando}, dura = true }},")
w('\t{ id = "modo_espejo", tipo = "modo", nombre = "Espejo (la partitura al revés)", cuando = { completa = "concertino_alba" }, dura = false }, -- [CONFIRMAR CON CLAUDE]')
w('\t{ id = "modo_duo", tipo = "modo", nombre = "Dúo de pareja", cuando = { completa = "petalos_en_el_aire" }, dura = false }, -- [CONFIRMAR CON CLAUDE]')
w('\t{ id = "modo_descanso", tipo = "modo", nombre = "Descanso", cuando = { final_b = true }, dura = true },')
w("}\n")
# paginas
w("StoryData.PAGINAS = {")
for p in PAGINAS: w(f"\t{{ n = {p['n']}, id = {q(p['id'])}, via = {q(p['via'])}, cond = {q(p['cond'])}, quien = {q(p['quien'])}, texto = {q(p['texto'])} }},")
w("}\nStoryData.PAGINA_FINAL = "+q(PAGINA_FINAL)+"\n")
# escenas
TR={"C00":'{ inicio = true }',"C01":'{ escena = "C00" }',"C02":'{ completa = "prologo_tutorial" }',"C03":'{ completa = "teclas_de_marfil" }',"C04":'{ despertar = true }',"C05":'{ completa = "petalos_en_el_aire" }',
"C06":'{ evento = "torre_subida", tras = "concertino_alba" }',"C07":'{ completa = "concertino_alba" }',"C08":'{ escena = "C07" }',"C09":'{ completa = "concertino_mediodia" }',"C10":'{ escena = "C09" }',
"C11":'{ completa = "arrecife_de_campanillas" }',"C12":'{ completa = "manglar_de_zancos" }',"C13":'{ completa = "concertino_atardecer" }',"C14":'{ escena = "C13" }',"C15":'{ completa = "ruinas_del_gran_teatro" }',
"C16":'{ completa = "concierto_del_foso" }'.replace("concierto_del_foso","concertino_foso"),"C17":'{ completa = "gran_concertino" }',"C18":'{ inicia = "la_ultima_nota" }',"C19":'{ completa = "la_ultima_nota" }',"C20":'{ completa = "bis" }'}
w("-- Escenas: ver la biblia, sección 8. `dur` en segundos. `flag` se anota al verlas.")
w("StoryData.ESCENAS = {")
for e in ESCENAS:
    dur=e[4].replace(" s","").split("–")[0]
    w(f"\t{{ id = {q(e[0])}, clave = {q(e[1])}, titulo = {q(e[2])}, cuando = {TR[e[0]]}, dur = {dur}, resumen = {q(e[5])} }},")
w("\t{ id = \"FB\", clave = \"un_compas_de_silencio\", titulo = \"Un compás de silencio (Final B)\", cuando = { final_b = true }, dur = 40, resumen = \"Batuta le da la batuta a Sordina: dirige un compás de silencio.\" },")
w("}\n")
# escenas nota: C04 template
w("-- Cámara-plantilla del despertar de golem (C04): ver la biblia, 12.4. Se rellena por capítulo con `clip`, `babble` y `nota`.")
w('StoryData.DESPERTAR_PLANTILLA = { duracion = 12, planos = { "pg_lugar", "contra_cara", "pm_despertar", "corte_tecla" } }\n')
# diálogos
w("StoryData.DIALOGOS = {")
for who,d in DIALOGOS.items():
    w(f"\t{who} = {{")
    for k,v in d.items(): w(f"\t\t{k} = {lst(v)},")
    w("\t},")
w("}\n")
w("StoryData.CALDERON_ESCALA = { [0] = 1.0, [1] = 0.8, [2] = 0.6, [3] = 0.4, [4] = 0.25, [5] = 0 } -- tamaño del arco gris en el cielo según los actos completos")
w("StoryData.ESCENARIO_ESTADO = { [0] = 0, [1] = 1, [2] = 2, [3] = 3, [4] = 4, [5] = 5 } -- estado del Escenario (0 gris … 5 completo)\n")
# logros y titulos
LOG=[("primera-tecla","Primera tecla","Despierta al primer golem","storyKeys",1,50),("una-octava","Una octava","Enciende 13 teclas","storyKeys",13,150),("dos-octavas","Dos octavas","Enciende las 25 teclas","storyKeys",25,300),("concertinos","Directora de orquesta","Completa los 5 Concertinos","storyConcertinos",5,300),("duo-nace","Dúo","Completa un nivel en Dúo","storyDuo",1,100),("espejo-mirado","Al revés","Completa un nivel en Espejo","storyMirror",1,100),("paginas-5","Lectora del libreto","Encuentra 5 Páginas","storyPages",5,150),("paginas-10","La partitura entera","Encuentra las 10 Páginas","storyPages",10,300),("terminar-bien","Terminar bien","Completa La Última Nota","storyFinal",1,500),("teclado-dorado","Teclado dorado","25 teclas con sello dorado","storyGold",25,500)]
w("-- Mismo formato que Achievements.LIST ({ id, name, desc, stat, goal, reward }); las stats las calcula StoryData.stats")
w("StoryData.LOGROS = {")
for l in LOG:
    sec = ", secret = true" if l[0]=="paginas-10" else ""
    w(f"\t{{ id = {q(l[0])}, name = {q(l[1])}, desc = {q(l[2])}, stat = {q(l[3])}, goal = {l[4]}, reward = {l[5]}{sec} }},")
w("}\n")
w('StoryData.TITULOS = { "Afinador del Alba", "Viajero del Mediodía", "Despedidor del Atardecer", "Oyente de la Noche", "Voz de la Cima", "Última Nota", "Guardián del Silencio", "Teclado Completo" }\n')
w("""StoryData.FLAGS = {
	"apertura_vista", "prologo_visto", "concha_conocida", "duo_presentado", "primer_pulso", "sordina_visto",
	"lucero_muda", "lucero_voz", "murales_vistos", "final_a", "final_b", "final_bis",
}
""")
open('/workspace/mixing-line-v5/historia/_gen/_lua_head.txt','w').write("\n".join(L)+"\n")
print("head ok", len(ORDEN))
