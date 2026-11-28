# Índice de clips por escena · Fase 4 (Sordina, Mudos, Batuta)

Tiempos `t` en segundos desde el inicio de la escena. 🔁 = bucle · ⏹ = corte (`hasta`). Lo marcado *(Fase 3)* es de Lucero/Concha.

## C00 · Apertura: «La nota última» (30 s)

| t | quién | clip | qué pasa |
|---|---|---|---|
| 0 | sordina | `idle` (base) | Sordina de espaldas, quieto junto a la cuerda del telón |
| 0 | batuta | `dirigir_acorde_final` | la Directora dirige el acorde final, crescendo (8 s) |
| 6 | sordina | `mirar_reloj` | mira su reloj sin agujas y cierra los ojos |
| 8 | batuta | `acorde_sostenido` 🔁 ⏹14 | el acorde se sostiene |
| 10 | sordina | `bajar_telon_a_medias` | baja el telón a medias… y lo detiene (el temblor al final es de la mano) |
| 13.8 | — | *evento* `sonido`: acorde_no_se_apaga | Sordina detiene el telón; el acorde NO se apaga |
| 14 | batuta | `corte_de_golpe` | ella corta el compás; nada se apaga |
| 16 | batuta | `no_se_apaga` | extrañada: el acorde sigue sonando |
| 20 | — | *evento* `vfx`: golems_a_piedra | los 25 golems se vuelven piedra en orden de teclas (VFX de escena) |
| 26 | — | *evento* `camara`: calderon_baja | baja el Calderón: se corta todo menos una nota aguda |

## C07 · Una silueta (15 s)

| t | quién | clip | qué pasa |
|---|---|---|---|
| 0 | sordina | `idle` (base) | cono torcido y capa de telón, lejísimos, entre la niebla |
| 0 | polilla | `volar_en_circulo` 🔁 ⏹15 | una polilla revolotea entre los trapos |
| 0.5 | sordina | `idle_vigilante` 🔁 ⏹9 | quieto, la cabeza vuelta hacia la plaza |
| 1 | sordina | `girar_hacia_la_plaza` | vuelve el cono despacio hacia la cámara |
| 2 | raso | `cubrir` | un Mudo cubre un farol con un trapo gris |
| 4.5 | plomo | `cubrir` | otro Mudo tapa un banco |
| 8.5 | sordina | `apagar` | apaga una luz del Escenario con el apagavelas |
| 11.2 | — | *evento* `vfx`: luz_escenario_off | se apaga una luz del Escenario |
| 12 | — | *evento* `flag`: sordina_visto | marca el flag al terminar |

## C11 · El recuerdo del arrecife (30 s)

| t | quién | clip | qué pasa |
|---|---|---|---|
| 0 | sordina | `idle` (base) | recuerdo en sepia (la imagen es de Sordina, esa noche) |
| 5 | — | *evento* `vfx`: recuerdo_sepia | borde redondeado y tono sepia desaturado |
| 6 | sordina | `bajar_telon_despacio` | baja el telón despacio, con las manos temblando |
| 18 | sordina | `escuchar` | se queda un segundo escuchando el silencio |
| 22 | — | *evento* `camara`: pp_ojos | CORTE al primer plano de sus ojos de luz |

## C13 · Un dedo de fieltro (40 s)

| t | quién | clip | qué pasa |
|---|---|---|---|
| 2 | sordina | `caminar` (base) | aparece y se desliza sin tocar el suelo (velocidad 3.4) |
| 8 | lucero | `escuchar` *(Fase 3)* | Lucero lo escucha llegar |
| 9.5 | sordina | `idle` (base) | se detiene frente a Lucero |
| 10.5 | sordina | `mirar_a_lucero` | se inclina despacio hacia ella |
| 14 | sordina | `acercar_dedo` | el disco de fieltro hacia los labios de Lucero |
| 17.6 | — | *evento* `sonido`: soplo_fieltro | «Shhh.» (burbuja gris sin lacre) |
| 18.5 | — | *evento* `vfx`: pinta_gris | Pinta se apaga: gris |
| 22 | sordina | `quedate` | «Quédate.» |
| 23 | — | *evento* `modelo`: lucero->lucero_muda | cambio de variante: Mentor.reemplazar(lucero, a, "lucero_muda") |
| 25 | lucero_muda | `tocar_labios` *(Fase 3)* | Lucero abre la boca y no sale sonido |
| 27 | sordina | `pedir_perdon` | inclina el cono, como pidiendo perdón |
| 29.5 | — | *evento* `sonido`: musica_se_corta | la música se corta; solo queda el zumbido de Pinta, cada vez más bajo |
| 32 | sordina | `caminar` (base) | se va deslizando |
| 32 | sordina | `alejarse_lento` 🔁 | mirando atrás mientras se aleja |
| 40 | — | *evento* `flag`: lucero_muda | flag lucero_muda; Acto IV; Foso |

## C15 · Seis piedras (murales) (50 s)

| t | quién | clip | qué pasa |
|---|---|---|---|
| 3 | batuta | `marcar_compas` 🔁 ⏹10.5 | mural 1: la Directora dirige y los golems tocan |
| 10.5 | sordina | `bajar_telon_despacio` ×1.35 | mural 2: baja el telón cada noche |
| 16.5 | sordina | `sonreir_al_silencio` ×1.3 | …y sonríe al silencio |
| 18 | — | *evento* `camara`: mural_3 | mural 3: el cartel «Última Función» (sin personajes) |
| 26 | sordina | `manos_en_la_cabeza` | mural 4: Sordina con las manos en la cabeza |
| 34 | batuta | `corte_de_golpe` | mural 5: el Calderón baja y los golems se vuelven piedra |
| 41 | — | *evento* `camara`: mural_6 | mural 6: un hilo de luz sale corriendo por la puerta |

## C18 · El Calderón (45 s)

| t | quién | clip | qué pasa |
|---|---|---|---|
| 0 | sordina | `idle` (base) | teatro de fieltro gris; Sordina junto al telón a medio bajar |
| 6 | sordina | `quedate` | «Quédate.» |
| 10 | lucero_muda | `negar` *(Fase 3)* | «No.» (Lucero niega con la cabeza) |
| 14 | sordina | `apagar_dudando` | baja el apagavelas sobre la luz… y no la apaga |
| 18.1 | — | *evento* `vfx`: luz_no_se_apaga | la luz sigue encendida |
| 22 | sordina | `para_que_terminar` | «¿Para qué terminar?» |
| 26 | — | *evento* `camara`: linea_avanza | la línea avanza |

## C19 · La última nota (60 s)

| t | quién | clip | qué pasa |
|---|---|---|---|
| 0 | batuta_dormida | `estatua` (base) | Madama Batuta, estatua dorada dentro del Calderón |
| 0 | sordina | `idle` (base) | Sordina de pie |
| 12 | batuta_dormida | `latido_dorado` 🔁 ⏹22 | un latido apenas visible bajo el bronce |
| 14 | — | *evento* `sonido`: silencio_4s | la nota se acaba: 4 s de silencio de verdad |
| 22 | batuta_dormida | `despertar_estatua` | la estatua despierta |
| 26 | — | *evento* `modelo`: batuta_dormida->batuta | el bronce se vuelve bata burdeos (fundido; Sombra.estatua + cambio de modelo) |
| 26 | batuta | `abrir_los_ojos` | despierta y sonríe |
| 30 | batuta | `agradecer` | «Gracias por escuchar hasta el final.» |
| 35.5 | sordina | `inclinar_cono` | Sordina, de pie, inclina el cono |
| 40 | sordina | `sentir_el_final` | «…Qué hermoso. Se acabó. Y no duele.» |
| 47 | sordina | `soltar_apagavelas` | deja ir el apagavelas |
| 48.5 | — | *evento* `atrezo`: soltar:apagavelas | separar la pieza del puño y dejarla caer al suelo |
| 50.5 | sordina | `sentarse_en_la_butaca` | se sienta en la primera butaca (encadena sentado_escuchando) |
| 55 | batuta | `aplaudir` 🔁 | los animales aplauden; ella también |

## C20 · Bis (60 s)

| t | quién | clip | qué pasa |
|---|---|---|---|
| 0 | sordina | `sentado` (base) | Sordina, Guardián del Descanso, en la primera butaca |
| 0 | sordina | `sentado_escuchando` 🔁 | escuchando todo el epílogo |
| 4 | batuta | `mirar_al_cielo` | amanece en la plaza |
| 14 | concha | `reir_bajito` *(Fase 3)* | Doña Concha sale de la concha por primera vez |
| 16 | batuta | `entregar_batuta` | entrega la batuta en blanco |
| 19 | — | *evento* `atrezo`: transferir:baton_blanca | la batuta pasa de Batuta a la línea (Lucero) |
| 24 | batuta | `decir_sabio` | «Una canción que termina deja sitio a la siguiente.» |
| 30 | batuta | `mirar_a_la_linea` | «No eras la única nota. Eras la que no se quedó quieta.» |
| 40 | batuta | `abrir_mangas` | créditos: las mangas se abren como alas |
| 48 | batuta | `mirar_al_cielo` | órbita final de todos mirando al cielo |

## FB · Un compás de silencio (Final B) (40 s)

| t | quién | clip | qué pasa |
|---|---|---|---|
| 0 | sordina | `sentado` (base) | Sordina sentado en la primera butaca |
| 0.5 | sordina | `levantarse_sentado` | se levanta |
| 4 | batuta | `tender_la_batuta` | le tiende la batuta a Sordina |
| 6 | sordina | `tomar_la_batuta` | la toma con la mano temblorosa |
| 7.5 | — | *evento* `atrezo`: transferir:batuta | la batuta pasa al puño derecho de Sordina |
| 11 | batuta | `observar_silencio` | ella lo mira, inmóvil, las manos al pecho |
| 12 | sordina | `dirigir_silencio` | dirige un compás de silencio: el temblor se apaga, 4 s inmóvil, corte seco |
| 16.5 | — | *evento* `sonido`: silencio_dirigido_4s | todo el teatro calla A PROPÓSITO (4 s) |
| 22 | batuta | `aplaudir` 🔁 ⏹40 | estalla el aplauso |
| 22.5 | sordina | `inclinar_cono` | Sordina inclina el cono ante el aplauso |
| 22.5 | — | *evento* `sonido`: aplauso_sala | estalla el aplauso |

## Mudos en niveles y lobby (no son escenas)

| Mudo | situación → clip |
|---|---|
| raso | aparece → `emerger` · marcha → `caminar` · marcha_con_trapo → `arrastrar_trapo` · cubrir → `cubrir` · vigila → `idle_vigilar` · curioso → `mirar_curioso` · acierto → `estremecerse` · se_va → `deshacerse_en_pelusa` |
| plomo | aparece → `emerger` · marcha → `caminar` · marcha_con_trapo → `arrastrar_trapo` · cubrir → `cubrir` · vigila → `idle_vigilar` · curioso → `mirar_curioso` · acierto → `estremecerse` · tramo_lento → `aplastar_paso` · cansado → `cansarse` · se_va → `deshacerse_en_pelusa` |
| polilla | aparece → `emerger` · vuelo → `volar` · revolotea → `volar_en_circulo` · come → `comer_color` · alarma → `aletear_fuerte` · vigila → `idle_vigilar` · curioso → `mirar_curioso` · acierto → `estremecerse` · se_va → `deshacerse_en_pelusa` |

Al acertar el compás: estremecerse (0,3 s) y luego deshacerse_en_pelusa (3,4 s). La pelusa/transparencia y el vuelo como semillas los pone el VFX; el modelo se destruye al terminar el clip.
