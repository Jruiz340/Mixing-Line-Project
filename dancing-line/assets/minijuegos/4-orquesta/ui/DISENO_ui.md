# La Orquesta del Granero · diseño de la UI

Kit v5 (nogal + pergamino + latón + lacre), piezas @2x sin texto horneado (SliceScale 0.5; `fallo_borde` a 1).
Identidad propia de la orquesta: **pentagrama de latón** en cabecera, separador y barra de progreso, **atril** como panel
principal, **rosa de secciones** (4 flechas alrededor de un disco) y **medallón de Armonía** con 4 notas.

## Pantallas (mismo flujo que el resto de minijuegos de ritmo)
1. **Menú y músicos** — panel atril con cabecera «Orquesta del Granero», pieza del día (nombre · bpm · duración) y cuenta de espera,
   4 placas de sección (flecha + retrato del animal en ViewportFrame + nombre del animal + nombre de la sección), fila de ranuras de
   músicos (libre / elegido / bloqueado con candado y «3 Bravos») y dos botones (Cómo se dirige · ¡A dirigir!).
2. **Cómo se dirige** — 4 filas con icono: mira quién avisa · dale la entrada en el tiempo · encadena = Armonía · el público llena la
   Ovación. Controles: teclas W A S D (o flechas) en escritorio; «desliza en cualquier parte o toca las flechas de la rosa» en móvil.
3. **Cuenta 1-2-3-4** — disco de cuenta con el número, cinta con la pieza y el tiempo restante, consejo abajo al centro.
4. **HUD** — arriba al centro la placa de la pieza (nombre · tiempo · bpm) y la barra-pentagrama de progreso; a la izquierda el
   medallón de Armonía (cadena + multiplicador + 4 notas on/off); a la derecha el ovaciómetro (marco + relleno + brillo) y los puntos.
   Abajo al centro la **rosa de secciones**: la sección que va a entrar se pone en `_aviso` y su anillo (`aviso_anillo`, teñido con el
   color de la sección) se cierra en 1 tiempo (`cerrar_pulso`). Batuta y pulso marcan cada tiempo.
5. **HUD · perfecto** — cinta de latón «¡Perfecto!» con sub-línea (sección · Armonía) y destello de anillo teñido de latón.
6. **HUD · fallo** — viñeta `fallo_borde`, cinta de lacre «¡Desafinado!» con la causa; la Armonía vuelve a x1.
7. **Público (palmas)** — para los que miran: placa «Dirige: <nombre>», ovaciómetro grande, consejo «Palmas en cada tiempo» y el
   botón PALMAS abajo al centro (tecla C / ButtonX); «¡A tiempo! +1» al acertar.
8. **Resultados** — sello de rango (Bravo = oro · Aplausos = rojo · Silencio = gris), precisión, filas (entradas perfectas, cadena
   máxima, Armonía máxima, Ovación), músico desbloqueado (rótulo + sub-línea Nunito), premio en **notas** y botones
   Dirigir otra vez / Salir.

## Reglas de maquetación
- Márgenes: escritorio arriba 64 / lados 40; móvil arriba 96 / lados 210 (zona segura y barra de Roblox).
- **Esquinas inferiores (680×400 en móvil) siempre libres** (joystick y salto nativos). La rosa y el botón PALMAS van abajo al centro.
  `ui_mockups.py` aborta si alguna pieza entra ahí (`comprobar_esquinas`).
- Nunca sólo color: cada sección = color + forma de la marca (Izquierda barra · Arriba punto · Derecha doble barra · Abajo rombo)
  + posición en la rosa.
- Un solo botón principal (cera/oro) por pantalla.
- Los textos de las maquetas son de ejemplo; el juego los rellena (`OrquestaJuego` llama a `ctx.ui:*`).
- Los retratos de animales de las maquetas son sólo de referencia: en el juego son `ViewportFrame` (campo `viewport = especie`).

## Animaciones (Config.Anim)
Las del kit (entrar_*, caer_cartel, aparecer, pulsar, pulso_suave, latido, golpe_valor, destello, aviso_sacudida, contar_puntos,
girar_destello, cuenta_golpe, sello_golpe) + `cerrar_pulso` (anillo de aviso, 1 tiempo, lineal), `mover_cursor` (nota de progreso
que salta en cada golpe), `cuenta_entrar`, `aparecer_seg` y `pulso_silencio`.

## Piezas (84)
Paneles 9-slice (panel_atril, tarjeta_reglas, resultado_tarjeta, placa_pieza, placa_valor, placa_seccion, consejo_movil) ·
cabecera_orquesta, cinta_pentagrama · rosa_base + flecha_{izq,arr,der,aba}_{reposo,aviso} · aviso_anillo, pulso_destello,
desliz_brillo, batuta_pulso, pulso_aro · armonia_medallon, armonia_nota_on/off · ovacion_marco/relleno/brillo ·
progreso_pentagrama, progreso_nota · boton_palmas_reposo/pulsado · cuenta_disco · ranura_musico_libre/elegido/bloqueado · tecla ·
aviso_perfecto, aviso_fallo, fallo_borde · botones del kit · sellos · resultado_cinta · fila_separador · placa_record ·
cuenta_destello · iconos blancos (palmas, batuta, partitura, candado, armonia, diapason, flecha, publico, campana y los del kit).
