## 8. Escenas y diálogos

### 8.1 Cómo se escribe una escena (convenciones)
- **Duración:** 10–60 s, siempre con botón de **saltar** (mantener pulsado). Una escena importante se puede ver otra vez desde el **Libreto**.
- **Texto:** burbujas del estilo del juego (pergamino, marco de nogal, filete de latón; sin lacre salvo el grito). **Máximo 2 burbujas por escena** y cada una de **3–9 palabras**.
- **Golems:** nunca texto real; **balbuceo** escrito entre signos de exclamación, con su sonido propio. Se subtitula solo con una nota ♪ y el gesto.
- **Sordina:** burbuja **gris, fina, sin lacre**, y la música baja casi a cero.
- **Cámara:** en el compás. Los cortes caen **en el golpe**; el lenguaje completo está en la sección 12.4.
- **Resultado de cada escena:** apunta un *flag* y puede abrir algo (ver StoryData).

### 8.2 El balbuceo de cada golem (para los despertares)
| Cap. | Golem | Su balbuceo | Cómo suena (del pack de voces) |
|---|---|---|---|
| 1 | Golem del Compás | *¡Pa-pa-RAM, tin-tin-TÍN!* | notas de escala, cantarín |
| 2 | Golem de Primavera | *Mmo-ro, mmo-ro… ¡mmo-ROOO!* | calmo, grave cálido |
| 3 | Golem de los Girasoles | *¡Ji-ji-jii-LÍ!* | agudito alegre |
| 4 | Golem del Cerezo | *Aaah-lu… lu-lai… lai.* | suspiro suave |
| 5 | Golem de Bambú | *¡Toc. Toc-toc. TOC!* | tubo hueco, seco |
| 6 | Golem de la Selva | *¡Uu-a-a-UU! Ka-ka-KAA!* | saltarín, doble |
| 7 | Golem de la Sabana | *Rrrom-bo… rrom-BO.* | grave, tranquilo |
| 8 | Golem del Desierto | *S-s-su… sss-suu?* | tímido, bajito |
| 9 | Golem del Oasis | *Glu-glu… glooo.* | burbujeo |
| 10 | Golem del Cañón | *Jey-jo… jeyyy-JO.* | arrastrado, socarrón |
| 11 | Golem de la Playa | *¡Pfff-ja-ja-JAA!* | risa de olas |
| 12 | Golem del Arrecife | *¡Clic-clic! ¿Clic-CLAC?* | clics curiosos |
| 13 | Golem del Manglar | *Uuum… uuum-mmm.* | zumbido lento |
| 14 | Golem de Otoño | *Hhh-aaa-ahmm… zzz.* | bostezo largo |
| 15 | Golem de las Luciérnagas | *Pi-pi… pi-PI-pi.* | campanitas diminutas |
| 16 | Golem del Pantano | *¡Kro! ¡Kro-kro-kro!* | croar nervioso |
| 17 | Golem de los Hongos | *Pomf… po-po-pomf…?* | esporas, blandito |
| 18 | Golem de Cristal | *¡Tiiin-ling! Ti-ling.* | campanita fina |
| 19 | Golem de las Ruinas | *Mmmh… arr-oo… mmhh.* | murmullo de piedra |
| 20 | Golem del Volcán | *¡RRRUM-ba-BUM!* | retumbo y chisporroteo |
| 21 | Golem de la Tormenta | *¡Bzzt-KRAK! Bzzt!* | zumbido eléctrico |
| 22 | Golem de Invierno | *Grrrmf. Hmpf. …Grmf.* | gruñido áspero |
| 23 | Golem del Glaciar | *Brrr-RUUM… bruu.* | muy grave |
| 24 | Golem de la Aurora | *Aaa-ooo-iii (coro)* | coro brillante |
| 25 | Golem Anciano de la Montaña | *Muuuu… mmmm… ¡MUUU!* | el más grave y lento |

### 8.3 Las 20 escenas clave (guiones)
Formato: **Dónde / cuándo** · **Quién** · **Cámara** · **Guion** · **Sonido y efectos** · **Al terminar**.

#### C00 · Apertura: «La nota última» (sin palabras, 30 s)
- **Dónde / cuándo:** primera vez que se abre el juego, antes del Tutorial. **Quién:** la Directora (dorada de luz), 25 golems en miniatura, Sordina de espaldas, animales de público.
- **Cámara:** PG del Gran Teatro lleno → DOLLY hacia la Directora → PM de su batuta → PICADO del telonero junto a la cuerda del telón → PP de sus manos temblando → CONTRA del Calderón bajando como un arco gris.
- **Guion:** la Directora dirige el acorde final. Sordina mira su reloj sin agujas, cierra los ojos y baja el telón *a medias*… y lo detiene. El acorde no se apaga. Los golems se quedan quietos y se vuelven piedra uno por uno (en orden de teclas). Una mariquita sale volando; detrás de ella, un **hilo de luz**.
- **Sonido:** el acorde final de una orquesta; al bajar el Calderón, todo se **corta** menos una nota aguda (el hilo). Un único latido de metrónomo.
- **Al terminar:** flag `apertura_vista`. Pasa a C01.

#### C01 · La plaza gris (25 s)
- **Quién:** Lucero, Pinta, la línea. **Cámara:** PG de la plaza gris (el Calderón enorme arriba) → PM de Lucero sentada en el borde de la fuente → PP de Pinta posándose en su mano → la línea entra por un lado; DOLLY-IN en Lucero.
- **Guion:** Lucero toca su afro (`tocar_afro`). Pinta zumba. **Lucero:** *«Mira. Las mariquitas se mueven.»* — se pone de pie y señala el camino. **Lucero:** *«Vamos.»*
- **Al terminar:** `prologo_visto`. Empieza el Tutorial.

#### C02 · «Chisss.» (20 s)
- **Cuándo:** al terminar el Tutorial, al pisar el Escenario. **Quién:** Doña Concha.
- **Cámara:** PG del Escenario apagado → PICADO a la concha polvorienta → PM al abrirse → PP de la mano manchada de tinta con el libreto.
- **Guion:** la concha cruje y se abre; asoma Doña Concha y baja el dedo a los labios. **Concha:** *«Chisss. Que hay función.»* Mira a Lucero. **Concha:** *«Esa página la tenía yo… ¿dónde la dejé?»* (ríe bajito y cierra la concha).
- **Al terminar:** `concha_conocida`; se abre el Acto I.

#### C03 · Primera tecla (25 s)
- **Cuándo:** tras «Teclas de Marfil». **Quién:** Golem del Compás, Doña Concha, Lucero.
- **Cámara:** PG de la plaza → PICADO al Gran Teclado (25 teclas grises) → PP de la primera tecla que se hunde y suena → DOLLY por la fila → PM del Compás que sale de la sala del piano y hace su reverencia.
- **Guion:** suena el **Do**. Una mancha de color corre desde la primera tecla por la plaza (el suelo gris se vuelve nogal y latón). El Compás: *«¡Pa-pa-RAM, tin-tin-TÍN!»* y señala las otras 24 teclas. **Concha:** *«Faltan veinticuatro.»*
- **Sonido:** su nota + una fanfarria breve. **Al terminar:** `tecla_1`, estado 1 del Escenario.

#### C04 · Despertar de golem (plantilla, 10–14 s)
- **Cámara en 4 planos:** (1) PG del lugar con el golem de piedra → (2) PICADO/CONTRA lento hacia su cara → (3) PM al abrir los ojos y hacer su clip de despertar → (4) CORTE en el golpe a la plaza: su tecla se hunde en el Gran Teclado y suena su nota.
- **Guion:** el golem balbucea su frase (tabla 8.2), hace su gesto de «feliz» y mira a la línea. Lucero asiente.
- **Datos:** `clip_despertar`, `babble`, `nota` y `camara_template` por capítulo (ver StoryData).

#### C05 · El primer Dúo (25 s)
- **Cuándo:** tras «Pétalos en el Aire». **Quién:** Lucero, la línea, Golem del Cerezo.
- **Cámara:** PG del cerezo → ÓRBITA lenta alrededor de Lucero y la línea → PP de la mano de Lucero y el hilo de la línea → PICADO al cielo: el Calderón se agrieta.
- **Guion:** los pétalos caen solo cuando suenan juntas. **Lucero:** *«Otra vez. Tú pones el compás, yo la nota.»* El cielo hace «crac»; una grieta de luz cruza el arco gris y se cierra.
- **Al terminar:** `duo_presentado`.

#### C06 · Primer Pulso (30 s)
- **Cuándo:** primera subida a la Torre del Ritmo tras el Concertino del Alba. **Quién:** Lucero y la línea. (El cartel de la Página 1 está pegado arriba.)
- **Cámara:** subida en PICADO por la espiral de plataformas → llega arriba: PG de todo el mundo, el Calderón enorme al fondo → PP del cartel → CONTRA de la línea lanzando un pulso.
- **Guion:** *Cartel:* «Gran Función de Despedida. Mañana, última nota.» **Lucero:** *«Eso ya estaba escrito.»* El pulso de luz cruza el mundo y hace temblar todas las estatuas.
- **Al terminar:** `primer_pulso`; Página 1.

#### C07 · Una silueta (15 s)
- **Cuándo:** final del Concertino del Alba. **Cámara:** PG de la plaza en niebla → lejos, entre los trapos grises, un cono torcido y una capa de telón (CONTRA muy lejano) → una luz del Escenario se apaga.
- **Guion:** sin palabras. Pinta se esconde en el afro de Lucero.
- **Al terminar:** `sordina_visto`; Acto II.

#### C08 · La cabina (20 s)
- **Cuándo:** inicio del Acto II. **Quién:** Doña Tarabita.
- **Cámara:** PG del cañón → PAN lateral siguiendo el cable → PM de la cabina vacía que llega sola → PP de Tarabita girando la manivela.
- **Guion:** **Tarabita:** *«¡Móntate, mija, que el cable aguanta!»* La cabina se balancea, la polea del sombrero gira. **Tarabita (bajito):** *«Del otro lado se oye algo.»*

#### C09 · Cabina llena (25 s)
- **Cuándo:** final del Concertino del Mediodía. **Cámara:** PG del cielo → la cabina, llena de golems, cruza el arco del Calderón → PM de la cabina con los 10 golems asomados → llegada a la plaza: DOLLY-IN al Compás, que baja la mano para recibirlos.
- **Guion:** el Compás: *«¡Pa-pa-RAM!»* (los golems le contestan cada uno con su balbuceo). **Tarabita:** *«Vean pues.»*

#### C10 · La Corchea (20 s)
- **Cuándo:** inicio del Acto III. **Quién:** Capitana Diapasón.
- **Cámara:** PG del mar quieto → CONTRA de la capitana en la proa → PP del diapasón al golpear la bota → anillos de vibración que corren por el agua y la afinan.
- **Guion:** **Diapasón:** *«¡La mar también tiene su La!»* (carcajada). Las olas suenan: el mar entero afinado.

#### C11 · El recuerdo del arrecife (30 s)
- **Cuándo:** capítulo 12. **Quién:** Golem del Arrecife; recuerdo de Sordina.
- **Cámara:** PM de la pinza que abre un nicho → entra la luz → la imagen (en tono sepia desaturado, borde redondeado) del teatro: Sordina bajando el telón *despacio* con las manos temblando → CORTE al PP de sus ojos de luz.
- **Guion:** sin palabras. La línea baja la «mirada» (la cámara) al suelo.

#### C12 · «Era un buen hombre» (25 s)
- **Cuándo:** capítulo 13. **Quién:** Diapasón, Lucero.
- **Cámara:** PG del manglar al atardecer → PM de la Capitana de espaldas al mar → PP de Lucero mirando al suelo.
- **Guion:** **Diapasón:** *«Era un buen hombre. Solo tenía miedo.»* **Lucero:** *«¿De qué?»* **Diapasón:** *«De que se acabara.»*

#### C13 · Un dedo de fieltro (40 s)
- **Cuándo:** final del Concertino del Atardecer. **Quién:** Sordina, Lucero, Pinta, la línea.
- **Cámara:** PG del Escenario naranja → CONTRA lento de Sordina que se desliza → PM de Lucero → PP de su dedo de fieltro (disco) acercándose a los labios de ella → PP de Pinta, que se apaga (gris).
- **Guion:** **Sordina:** *«Shhh.»* **Sordina:** *«Quédate.»* Lucero abre la boca y no sale sonido. Sordina inclina el cono, como pidiendo perdón, y se va. La música **se corta**; solo queda el zumbido de Pinta, cada vez más bajo.
- **Al terminar:** `lucero_muda`; Acto IV; **Foso**.

#### C14 · El Foso (30 s)
- **Cuándo:** inicio del Acto IV. **Quién:** Maruja Cantera, Tictac, Lucero (muda).
- **Cámara:** PG del Escenario de noche → PICADO a la trampilla → PM de Cantera golpeando: «tac, tac-tac, tac» → baja la escalera, PP del ojo de latón de Tictac que se abre.
- **Guion:** Cantera habla en toques (pulsos de luz sobre la piedra); **Lucero** los entiende y asiente. **Tictac:** *«Llegan tarde. Pero llegan.»*

#### C15 · Seis piedras (50 s)
- **Cuándo:** capítulo 19. **Quién:** Golem de las Ruinas; la Directora y Sordina (como imagen).
- **Cámara:** PG de las ruinas → seis planos de seis murales (cada uno en un marco de piedra flotante, ligera ÓRBITA).
- **Murales (sin palabras):** (1) la Directora dirige y los golems tocan; (2) Sordina baja el telón cada noche y sonríe al silencio; (3) un cartel de «Última Función»; (4) Sordina con las manos en la cabeza; (5) el Calderón baja, los golems se vuelven piedra; (6) un hilo de luz sale corriendo por la puerta.
- **Al terminar:** `murales_vistos`; Maruja y Lucero bajan la cabeza.

#### C16 · «Sigue.» (35 s)
- **Cuándo:** final de El Concierto del Foso. **Quién:** Lucero, Pinta, Cantera, la línea.
- **Cámara:** PM de Lucero → PP de su boca → PP de Pinta zumbando a ritmo → PM de las dos juntas → PICADO hacia el techo de fieltro que se derrite.
- **Guion:** Lucero abre la boca: nada. Pinta zumba. Lucero tararea, primero bajito, luego su voz. **Lucero:** *«Sigue.»* Cantera golpea la roca una sola vez. El fieltro del techo cae como lluvia gris.
- **Al terminar:** `lucero_voz`.

#### C17 · Los veinticinco (40 s)
- **Cuándo:** final del Gran Concertino. **Quién:** los 25 golems, los 6 artesanos, los animales, Concha, Tarabita, Diapasón, Cantera, Barlovento.
- **Cámara:** PG de la plaza → recorrido DOLLY por las 25 teclas, cada golem tocando su tecla → PG de todos juntos y, al fondo, la silueta dorada de la Directora dentro del Calderón.
- **Guion:** suena la **escala de dos octavas**, tecla por tecla. **Compás:** *«¡Pa-pa-RAM!»* **Concha:** *«Ya casi.»*

#### C18 · El Calderón (45 s)
- **Cuándo:** inicio de «La Última Nota». **Quién:** Sordina, Lucero, la línea.
- **Cámara:** PG del interior del Calderón (un teatro de fieltro gris, el telón a medio bajar) → CONTRA de Sordina → PM de Lucero → PP del apagavelas sobre una luz.
- **Guion:** **Sordina:** *«Quédate.»* **Lucero:** *«No.»* Sordina baja el apagavelas sobre la luz… y no la apaga. **Sordina:** *«¿Para qué terminar?»* La línea avanza.

#### C19 · La última nota (60 s)
- **Cuándo:** final de «La Última Nota». **Quién:** todos.
- **Cámara:** PG del teatro → PP de la línea y Lucero en la última nota → cámara que sube y se aleja → silencio → PM de la Directora, que abre los ojos → PM de Sordina.
- **Guion:** la nota suena, **se acaba**. **Cuatro segundos de silencio de verdad.** Madama Batuta despierta y sonríe. **Batuta:** *«Gracias por escuchar hasta el final.»* Sordina, de pie, inclina el cono. **Sordina:** *«…Qué hermoso. Se acabó. Y no duele.»* Se sienta en la primera butaca. Los animales aplauden; los golems, uno a uno.
- **Al terminar:** `final_a`; Bis; el Calderón desaparece del cielo.

#### C20 · Bis (60 s)
- **Cuándo:** tras el Bis. **Quién:** Concha, Batuta, todos, Lucero.
- **Cámara:** PG de la plaza al amanecer → PM de Doña Concha saliendo de la concha por primera vez → PM de Batuta que entrega la batuta en blanco → ÓRBITA de todos mirando al cielo; créditos sobre la plaza, con mariquitas.
- **Guion:** **Concha:** *«Siempre quise ver la función de frente.»* **Batuta:** *«Una canción que termina deja sitio a la siguiente.»* **Batuta (a la línea):** *«No eras la única nota. Eras la que no se quedó quieta.»*
- **Al terminar:** `final_bis`; abre el editor como «Partitura en blanco» y las temporadas.

#### Final B (solo con las 10 Páginas) · «Un compás de silencio» (40 s)
Tras C19: Doña Concha cose el compás que faltaba en el libreto («Si lees esto: termina bien. Con cariño. — B.»). Madama Batuta le tiende **la batuta a Sordina**. Sordina, temblando, **dirige un compás de silencio**: todo el teatro calla *a propósito* (4 s), y después estalla el aplauso. Es la imagen final del juego: **el silencio dirigido es música**.
