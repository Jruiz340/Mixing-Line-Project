import sys; sys.path.insert(0,'/workspace/mixing-line-v5/historia/_gen')
from datos_cap import CAPS, ACTOS
from datos_resto import *
OUT='/workspace/mixing-line-v5/historia/biblia/'
NOTAS=["Do","Do♯","Re","Re♯","Mi","Fa","Fa♯","Sol","Sol♯","La","La♯","Si"]
NEGRAS={1,3,6,8,10}
def nota(i):  # i 0..24
    return NOTAS[i%12] + ("" if i<12 else ("" ))
def nota_full(i):
    octv = 3 + i//12
    return f"{NOTAS[i%12]}{octv}"
def tecla(i): return "negra" if (i%12) in NEGRAS else "blanca"
def bpm(c): lo,hi=c['bpm']; return f"{lo}" if lo==hi else f"{lo}–{hi}"
RM={1:"I",2:"II",3:"III",4:"IV",5:"V"}

# ---- 04 actos y capítulos
s=["## 5. Actos y capítulos\n",
"Cada capítulo = **un nivel** + **una zona** + **un golem**. Las canciones aún no existen: se dan **ánimo y rango de bpm** para que Juan las elija o las componga; el `audioId` queda vacío. Los bpm de los dos niveles que ya existen son los reales.\n",
"**Estructura de un acto (cinco capítulos + un remix):**  \n`cap 1 → cap 2 → cap 3 → cap 4 → cap 5 → Concertino (remix de los cinco)`. Dentro de cada acto, la **forma** del orden cambia (ver sección 7): Actos I y IV son lineales; II, III y V dejan elegir.\n",
"### 5.1 Prólogo\n",
f"| Nivel | Lugar | Cielo | bpm | Qué pasa |\n|---|---|---|---|---|\n| **{PROLOGO['nivel']}** (ya existe: `{PROLOGO['existente']}`) | {PROLOGO['lugar']} | `{PROLOGO['cielo']}` | {PROLOGO['bpm'][0]} | {PROLOGO['rol']} |\n"]
for a in range(1,6):
    A=ACTOS[a]
    s.append(f"\n### 5.{a+1} ACTO {RM[a]} · {A['nombre'].upper()} — «{A['sub']}»\n")
    s.append(f"*Cielo:* `{A['cielo']}` · *Mentor/a:* **{A['mentor']}** · *Cara del miedo de Sordina:* «{A['miedo']}»\n")
    s.append("| # | Nivel | Golem guardián | Lugar | Ánimo de la canción | bpm | Foco de diseño | Tecla |\n|---|---|---|---|---|---|---|---|")
    for c in [x for x in CAPS if x['act']==a]:
        i=c['n']-1
        ex = " *(ya existe)*" if c['existente'] else ""
        s.append(f"| {c['n']} | **{c['nivel']}**{ex} | {c['gnombre']} | {c['lugar']} | {c['mood']} | {bpm(c)} | {c['foco']} | {nota_full(i)} ({tecla(i)}) |")
    k=[x for x in CONCERTINOS if x['act']==a][0]
    s.append(f"| ★ | **{k['nombre']}** (remix) | — | el Escenario, a la hora del acto | mezcla de los 5 niveles del acto | {k['bpm'][0]}–{k['bpm'][1]} | transiciones entre motivos; es el jefe | — |")
    s.append(f"\n**Concertino:** {k['pasa']}  \n**Jefe:** {k['jefe']}  \n**Premio:** {k['premio']}\n")
s.append("\n### 5.7 El final y el Bis\n")
s.append(f"**{FINAL['nombre']}** — {FINAL['lugar']}. Cielo `{FINAL['cielo']}`, bpm {FINAL['bpm'][0]} → {FINAL['bpm'][1]}, {FINAL['duracion']}. Ánimo: {FINAL['mood']}.\n")
for t,d in FINAL['partes']: s.append(f"- **{t}.** {d}")
s.append(f"\n*Premio:* {FINAL['premio']}\n")
s.append(f"**{BIS['nombre']}** — {BIS['lugar']}. Cielo `{BIS['cielo']}`, {BIS['bpm'][0]} bpm, {BIS['duracion']}. {BIS['rol']}\n")
s.append("\n**Total: 1 Prólogo + 25 capítulos + 5 Concertinos + 1 Final + 1 Bis = 33 niveles.** Con el Tutorial, «Teclas de Marfil» y «Ciudad de Neón» ya hechos, faltan **30 niveles nuevos** (los Concertinos reutilizan tramos de los de su acto: bajan el trabajo).\n")
s.append("\n### 5.8 Fichas de capítulo (beat sheet)\nCinco golpes de historia por nivel, con el **porcentaje del nivel** en que caen: **0–10 %** entrada, **10–40 %** desarrollo, **40–60 %** pausa/giro, **60–90 %** clímax, **90–100 %** despertar. Claude los usa para colocar `SkyKey`, `CameraKey` y partículas (formato en la sección 12).\n")
pct=["0–10 %","10–40 %","40–60 %","60–90 %","90–100 %"]
s.append(f"\n**Prólogo · {PROLOGO['nivel']}**\n")
for p,b in zip(pct,PROLOGO['beats']): s.append(f"- *{p}* — {b}")
for c in CAPS:
    s.append(f"\n**{c['n']}. {c['nivel']}** · {c['gnombre']} · `{c['cielo']}`\n")
    for p,b in zip(pct,c['beats']): s.append(f"- *{p}* — {b}")
open(OUT+'04_actos_capitulos.md','w').write("\n".join(s)+"\n")

# ---- 05 golems
g=["## 6. Los 25 Guardianes: papel y arco\n",
"Los 25 golems son **las 25 teclas del Gran Teclado** (Do3 a Do5, dos octavas): **15 blancas y 10 negras**. Empiezan como **estatua** (la pose que ya traen: `Golem.estatua(modelo, a, true)`), y despiertan con su clip de `despertar_estatua`, su balbuceo y su nota (el `ding` de su pack de sonidos). Ninguno habla con palabras; **todo se entiende por el gesto**.\n",
"**Distinción importante:** los **25 Guardianes** son *la naturaleza* (bioma, estación). Los **6 Artesanos** de los minijuegos (Péndulo, Molinete, Badajo, Agujas, Fuelle, Crisol) son *el oficio* de la plaza: no se volvieron piedra porque estaban en sus talleres; cuando el Calderón cayó, siguieron trabajando para que el parque no se apagara del todo. Los dos grupos se juntan en la escena «Los veinticinco» (C17).\n",
"| Cap. | Golem | Tecla | Papel en la historia | Arco | Cómo despierta | Qué hace en el lobby después | Estela (3 coronas) |\n|---|---|---|---|---|---|---|---|"]
for c in CAPS:
    i=c['n']-1
    g.append(f"| {c['n']} | **{c['gnombre']}** | {nota_full(i)} ({tecla(i)}) | {c['rol']} | {c['arco']} | {c['despierta']} | {c['lobby']} | {c['estela']} |")
g.append("\n### 6.1 Los 6 Artesanos y el reparto de los minijuegos\n")
g.append("| Minijuego | Clave de premio | Quién | Papel en la historia | Cambios por acto |\n|---|---|---|---|---|")
for m in MINIJUEGOS: g.append(f"| {m[0]} | `{m[1]}` | {m[2]} | {m[3]} | {m[4]} |")
g.append("\n*Nota:* «La Campanería» usa una clave nueva (`campanas`) porque ya no queda ninguna de las cuatro viejas libre (la deja así el trabajo anterior).\n")
g.append("### 6.2 Los demás\n- **Tictac** (autómata de latón, club de mesa y Foso): guardián solitario del Foso; su arco es *perder bien*.\n- **Los 62 animales:** son el público de la Canción. Se «apagan» (quedan quietos y en silencio) según el acto y vuelven con la Sabana (cap. 7); en el final, aplauden.\n- **Profe Noob** (Academia del Editor): sigue igual; en el Bis es el primero en recibir una batuta en blanco.\n- **Los amigos que pasean** (NPC de cada jugador): no cambian; reciben una línea nueva por acto.\n")
open(OUT+'05_golems.md','w').write("\n".join(g)+"\n")
print("ok")
