import sys; sys.path.insert(0,'/workspace/mixing-line-v5/historia/_gen')
from datos_cap import CAPS, ACTOS
from datos_resto import *
from gen_md import nota_full, tecla, RM
OUT='/workspace/mixing-line-v5/historia/biblia/'
s=["## 7. Progresión y desbloqueos\n",
"### 7.1 Principios (las reglas del diseño de progreso)\n",
"1. **Se desbloquea completando, no puliendo.** Como en Rhythm Heaven (con un «Ok» pasa al siguiente), **llegar a la meta** abre lo siguiente (en el juego, llegar al final cuenta como completado, aun usando checkpoints). La maestría (diamantes y coronas) da **extras bonitos**, nunca cierra la puerta de la historia.",
"2. **La historia nunca quita lo que ya se tiene.** Los modos (Espejo, Dúo), los minijuegos, los juegos de mesa, el editor y las zonas actuales siguen abiertos desde el primer día. La historia solo **cambia su estado visual** (apagado → vivo) y **abre lo nuevo**.",
"3. **Dos tipos de zona:** *blanda* (la zona ya existe: pasa de gris/silenciosa a viva; se puede entrar siempre) y *dura* (zona nueva que aparece de verdad). Así no se castiga a quien ya jugaba.",
"4. **Cada acto abre algo grande** (un cielo, una zona, un modo) y **cada capítulo, algo pequeño** (una tecla, un golem en la plaza, una estela).",
"5. **Se enseña lo que se abre.** Cada desbloqueo se acompaña de una escena corta o un cambio visible en la plaza (no un cartel de texto).",
"6. **No hay obligación de pagar ni de esperar.** Nada del hilo principal depende de notas, Robux ni relojes; los cosméticos de historia son por logro.",
"",
"### 7.2 Estados de un capítulo\n",
"| Estado | Cómo se llega | Qué se ve |\n|---|---|---|\n| `bloqueado` | no cumple los requisitos | puerta con candado de latón y fieltro gris; sin nombre (solo la silueta del golem) |\n| `abierto` | cumple los requisitos | la silueta del golem se ve de color suave; el nombre aparece |\n| `completado` | llegaste a la meta | **sello de lacre rojo** en su tecla; el golem despierta |\n| `afinado` | recogiste los 10 diamantes | **sello de lacre verde** |\n| `coronado` | recogiste las 3 coronas | **sello dorado** y su **estela** |\n| `maestro` | afinado + coronado | los dos sellos y un destello en la tecla |\n",
"### 7.3 Cuándo se abre cada cosa (el orden)\n",
"- **Prólogo (Tutorial):** abierto desde el principio. Al completarlo se abre el **Acto I**.",
"- **Acto I (El Alba), lineal:** 1 → 2 → 3 → 4 → 5. El capítulo n se abre al completar el n−1. El **Concertino del Alba** se abre al completar los cinco.",
"- **Actos II, III y V (elige tu camino):** los **cuatro primeros** capítulos del acto se abren a la vez (ordena como quieras, con la dificultad creciente indicada en las fichas); el **quinto** capítulo del acto pide **completar al menos tres de los cuatro**. El Concertino pide **los cinco**. *(Esto da libertad sin dejar el mundo «con vacío».)*",
"- **Acto IV (La Noche), lineal:** es el acto del silencio y del descenso; el orden importa. 16 → 17 → 18 → 19 → 20.",
"- **Acto N+1** se abre al completar el **Concertino N**.",
"- **La Última Nota** se abre al completar el **Gran Concertino**. El **Bis** se abre al completar **La Última Nota**.",
"- **Final B (El Bis completo):** las **10 Páginas** + completar La Última Nota.",
"",
"### 7.4 Hitos: qué abre cada uno\n",
"| Al completar… | Se abre / cambia |\n|---|---|"]
H=[("Escena C00 (primera vez)","Nada: es la apertura. Después empieza el Tutorial."),
("Prólogo · Tutorial","Acto I; escena C02; Doña Concha asoma; el **Gran Teclado** aparece en gris (visible desde el principio, apagado)."),
("1 · Teclas de Marfil","Tecla 1 encendida y suena Do; el Compás anuncia desde el Escenario; **Concha emerge del todo** (puede dar las Páginas); estado 1 del Escenario."),
("2 · Terrazas de Primavera","Zona blanda **La Granja**; el jardín crece."),
("4 · Pétalos en el Aire","**Dúo de pareja** con escena C05 (el modo ya existe en el juego: aquí solo se *presenta*) [CONFIRMAR CON CLAUDE]; cerezo florece junto a la fuente."),
("5 · Bosque de Bambú","Zona blanda **Jardín de Bambú**; el Golem de Bambú guarda la Torre."),
("★ Concertino del Alba","**Acto II**; cielo `amanecer`; **Primer Pulso** (la Torre cuenta la Página 1 al subir); modo **Espejo** presentado (la «partitura al revés», cada nivel completado ofrece su Espejo) [CONFIRMAR CON CLAUDE]; título «Afinador del Alba»; **Hilo del Alba**."),
("6 · Selva Inquieta","Zona blanda **La Selva**."),
("7 · Sabana de Acacias","Zona blanda **La Sabana** y **vuelven las voces de los animales** (ambientes de fauna encendidos)."),
("8 · Dunas que Susurran","Zona blanda **El Desierto**."),
("9 · Oasis sin Prisa","El **cielo de descanso** y la música de descanso se pueden elegir en el domo."),
("10 · Cañón del Eco Rojo","Zona blanda **El Lejano Oeste**; el eco repite tu última nota."),
("★ Concertino del Mediodía","**Acto III**; cielo `dia`; **Mirador del Calderón** (cima de la Torre); título «Viajero del Mediodía»; **Hilo del Mediodía**."),
("Empezar el Acto III (cap. 11)","**Muelle de la Capitana** (zona nueva dura) con su barca; escena C10."),
("14 · Otoño Dorado","Zona blanda **El Bosque de Otoño**."),
("15 · Ciudad de Neón","La plaza luce neones de noche; el farol del Luciérnagas queda encendido."),
("★ Concertino del Atardecer","**Acto IV**; **el Foso** (zona subterránea dura); Lucero queda muda; cielo `atardecer`; título «Despedidor del Atardecer»; **Hilo del Atardecer**; cielo `noche` (se activa al entrar en el Acto IV)."),
("19 · Ruinas del Gran Teatro","Pared de seis piedras (murales) en la plaza junto a la concha; Página del Foso (la de Cantera) deja de ser secreta *(solo la 4 sigue oculta)*."),
("★ El Concierto del Foso","**Acto V**; la **voz de Lucero** vuelve; cielo `tormenta` se desbloquea al llegar al 21 (ver cielos); título «Oyente de la Noche»; **Hilo de la Noche**."),
("22 · Valle Invernal","Zona blanda **El Invierno**."),
("24 · Aurora Boreal","Cielo `aurora`."),
("25 · La Montaña Anciana","**La octava se cierra** (Do agudo); Barlovento se asienta en el Mirador."),
("★ El Gran Concertino","**La Última Nota**; escena C17; título «Voz de la Cima»; **Hilo de la Cima**."),
("La Última Nota","**Final A**; cielo `cosmos`; **Bis**; el Calderón desaparece del cielo de la plaza; título «Última Nota»; **Hilo de la Última Nota**."),
("Bis + 10 Páginas","**Final B**; **Cámara del Eco**; título «Guardián del Silencio»; el diseño **Sordina**; el **modo Descanso/Noche** del lobby."),]
for a,b in H: s.append(f"| {a} | {b} |")
s.append("\n### 7.5 Zonas del lobby\n")
s.append("| Zona | Tipo | Se abre / cambia con | Nota |\n|---|---|---|---|")
for z in DESBLOQUEOS_ZONAS: s.append(f"| **{z[2]}** | {z[1]} | {z[3]} | {z[4]} |")
s.append("\n**El Escenario en 5 estados** (cada acto sube un estado, sin costo de juego): 0 gris y polvo (inicio) → 1 con telón (Acto I) → 2 con luces (Acto II) → 3 con butacas (Acto III) → 4 con orquesta de animales (Acto IV) → 5 completo con los golems en fila (Acto V). **El Calderón en el cielo** encoge acto a acto: 100 % → 80 % → 60 % → 40 % → 25 % → desaparece.\n")
s.append("### 7.6 Cielos, modos, cosméticos y títulos\n")
s.append("**Cielos del domo** (ya existen los 8; aquí solo se *ganan*):\n\n| Cielo | Nombre | Se gana con |\n|---|---|---|")
for c in CIELOS: s.append(f"| `{c[0]}` | {c[1]} | {c[2]} |")
s.append("\n**Modos:**\n- **Espejo** [CONFIRMAR CON CLAUDE]: la «partitura al revés». Se presenta tras el Concertino del Alba; cada nivel completado ofrece su versión espejo; no se bloquea nada que ya se tenga.\n- **Dúo de pareja** [CONFIRMAR CON CLAUDE]: se presenta en el capítulo 4. En el Acto IV (Lucero muda) el Dúo sigue existiendo; la historia solo lo *calla* en las escenas.\n- **Descanso (nuevo, opcional):** modo del lobby con luz cálida baja y música de nana, **ganado con el Final B**; es la herencia de Sordina («el silencio también es música»).\n")
s.append("**Cosméticos de historia** (todos por logro, ninguno comprable; nombres propuestos, hay que dibujarlos con el sistema `LineSkins`):\n")
s.append("| Qué | Cuándo | Lista |\n|---|---|---|\n| **Estela** del capítulo | las 3 coronas del capítulo | "+", ".join(c['estela'] for c in CAPS)+" |\n| **Hilo** (diseño de línea) | cada Concertino y el Final | Hilo del Alba, Hilo del Mediodía, Hilo del Atardecer, Hilo de la Noche, Hilo de la Cima, Hilo de la Última Nota |\n| **Sello** en la tecla | completado / afinado / coronado | lacre rojo / verde / dorado |\n| **Diseño Sordina** | Final B | línea de fieltro con ojos de luz |\n| **Batuta** (adorno de cabeza) | Bis | batuta de marfil |\n")
s.append("**Títulos nuevos** (a sumar a `Titles.LIST` con `how = \"achievement\"` o `\"story\"`): Afinador del Alba, Viajero del Mediodía, Despedidor del Atardecer, Oyente de la Noche, Voz de la Cima, Última Nota, Guardián del Silencio, Teclado Completo (25 teclas coronadas).\n")
s.append("### 7.7 Las 10 Páginas de la Partitura (lo opcional que guarda el lore)\n")
s.append("Cada una usa un sistema que **ya existe** (minijuegos, pesca, club de mesa, eventos de animales, Torre). Doña Concha las guarda en el libreto. Se ven en un **Libreto** (un panel nuevo, parecido al diario) con la silueta de cada página.\n")
s.append("| # | Página | Cómo se consigue | Qué cuenta |\n|---|---|---|---|")
for p in PAGINAS: s.append(f"| {p['n']} | {p['id']} | **{p['via']}:** {p['cond']} | {p['texto']} |")
s.append(f"\n{PAGINA_FINAL}\n")
s.append("### 7.8 Logros nuevos (propuestos, con el mismo formato de `Achievements.LIST`)\n")
s.append("| id | Nombre | Descripción | stat | meta | notas |\n|---|---|---|---|---|---|")
LOG=[("primera-tecla","Primera tecla","Despierta al primer golem","storyKeys",1,50),("una-octava","Una octava","Enciende 13 teclas","storyKeys",13,150),("dos-octavas","Dos octavas","Enciende las 25 teclas","storyKeys",25,300),("concertinos","Directora de orquesta","Completa los 5 Concertinos","storyConcertinos",5,300),("duo-nace","Dúo","Completa un nivel en Dúo","storyDuo",1,100),("espejo-mirado","Al revés","Completa un nivel en Espejo","storyMirror",1,100),("paginas-5","Lectora del libreto","Encuentra 5 Páginas","storyPages",5,150),("paginas-10","La partitura entera","Encuentra las 10 Páginas (secreto)","storyPages",10,300),("terminar-bien","Terminar bien","Completa La Última Nota","storyFinal",1,500),("teclado-dorado","Teclado dorado","25 teclas con sello dorado","storyGold",25,500)]
for l in LOG: s.append(f"| `{l[0]}` | {l[1]} | {l[2]} | `{l[3]}` | {l[4]} | {l[5]} |")
s.append("\n### 7.9 Recompensas de notas (propuesta; Claude las ajusta a la economía)\n- Completar un capítulo **por primera vez:** 60 notas. Concertino: 150. La Última Nota: 500. El Bis: 200.\n- Repetir un nivel ya completado no da más (anti-fábrica, como la Torre y los minijuegos).\n- No tocan el tope diario de 200 notas de los minijuegos (`Minigames.DAILY_CAP`): son otra bolsa, la de «historia». **[CONFIRMAR CON CLAUDE]** cómo la cuenta `ProgressService`.\n")
s.append("### 7.10 Diagrama\nEl mapa visual del mundo y el flujo de desbloqueos están en `previews/01_mapa_del_mundo.jpg` y `previews/02_mapa_de_desbloqueos.jpg`.\n")
open(OUT+'06_desbloqueos.md','w').write("\n".join(s)+"\n")
print('ok')
