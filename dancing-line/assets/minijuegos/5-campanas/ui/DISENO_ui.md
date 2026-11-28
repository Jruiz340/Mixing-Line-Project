# La Campanería · diseño de la UI

Kit v5 (nogal + pergamino + bronce + lacre), piezas @2x sin texto horneado (SliceScale 0.5; `fallo_borde` a 1).
Identidad propia de la campanería: **bronce de campana y soga de cáñamo**. La cabecera es una viga con dos campanitas colgando.
La soga hace de separador, de barra de progreso y de barra de nota larga. El **campanario** del HUD tiene 6 campanas, y el
botón **TAÑE** es una campana grande.

## Pantallas
1. **Espera** (`01_espera`). Aparece al pisar un círculo; no hay menú. Lleva:
   - el tablón con la cabecera «La Campanería»;
   - la canción del día (nombre, bpm y duración) y la cuenta atrás (15 s, o 3 s si ya están las 6);
   - las 6 campanas en fila. Cada una tiene su nota, el retrato de quien la toca (avatar del jugador, *Tú* o *Autómata*) y su
     nombre;
   - dos botones: «¿Cómo se tañe?» y «Dejar la campana» (`juego:salir()`).
2. **Cómo se tañe**. Cuatro filas con icono:
   - tu círculo es tu campana;
   - tañe cuando la luz llegue;
   - en las notas largas, mantén;
   - una frase perfecta hace sonar la campana mayor.

   Controles: ESPACIO, clic o botón A en escritorio; en móvil, «toca TAÑE o la mitad de abajo».
3. **Cuenta din-don**. La campana de la cuenta muestra el número (4, 3, 2, 1) con rayos detrás. Además: la placa de la canción,
   el botón TAÑE en reposo y un consejo con MI campana.
4. **HUD**. Distribución:
   - **Arriba al centro:** la placa de la canción (nombre, tiempo y bpm) y la soga de progreso con su badajo.
   - **Junto a la placa:** la campanita de pulso.
   - **Izquierda:** el medidor de **Armonía** (frases perfectas / total), con una campanita por frase: pendiente, perfecta o
     rota (con grieta).
   - **Derecha:** mi precisión.
   - **Debajo de la placa:** el **campanario**. Son 6 campanas en sus cuencos, en tres estados: `reposo`, `toca` (suena ahora,
     balanceo) y `mia` (aro de bronce). Debajo van los retratos (`humano`, `yo` o `automata`).
   - **Abajo al centro:** el **botón TAÑE**. El `proxima_anillo`, teñido con el color de MI campana, se cierra hacia mi próxima
     nota en `VFXCampanas.LEAD` tiempos. El botón pasa a `aviso` en el tiempo exacto.
5. **HUD · frase perfecta**. Cinta de bronce «¡Frase perfecta!»; la campanita de la frase pasa a `perfecta` y la Armonía sube.
6. **HUD · a destiempo**. Viñeta `fallo_borde`, cinta de lacre «¡A destiempo!» con la causa y la frase marcada como `rota`.
7. **HUD · nota larga**. Encima del botón aparece la barra `sostener_marco`. Su soga se llena mientras se mantiene, con el texto
   «¡Mantén…!».
8. **Resultados**. Contenido:
   - el sello de rango: Repique (oro), Aplausos (rojo) o Silencio (gris), con el % del coro;
   - las filas: mi precisión, frases perfectas, notas perfectas y notas largas;
   - el coro de 6 campanitas;
   - el premio en **notas**, que es igual para todo el coro;
   - los botones «Otra canción» y «Salir».

## Reglas de maquetación
- Márgenes: en escritorio, 64 arriba y 40 a los lados; en móvil, 96 arriba y 210 a los lados (zona segura y barra de Roblox).
- **Las esquinas inferiores (680×400 en móvil) quedan siempre libres** para el joystick y el salto nativos. El botón TAÑE, la
  barra de nota larga y el consejo van abajo al centro. `ui_mockups.py` aborta si alguna pieza entra ahí (`comprobar_esquinas`).
- Nunca se usa sólo el color. Cada campana tiene color, FORMA y NOTA escrita:
  - Do: círculo;
  - Re: triángulo;
  - Mi: cuadrado;
  - Sol: rombo;
  - La: hexágono;
  - Do agudo: estrella.

  La frase rota además lleva una grieta.
- Hay un solo botón principal (cera u oro) por pantalla.
- Los textos de las maquetas son de ejemplo; el juego los rellena (`CampanasJuego` llama a `ctx.ui:*`).
- Los avatares de las maquetas (`icono_solo`) llevan `avatar = true` en el .lua. En el juego son
  `Players:GetUserThumbnailAsync(userId, HeadShot)`.

## Animaciones (Config.Anim)
- **Del kit:** `entrar_*`, `caer_cartel`, `aparecer`, `pulsar`, `pulso_suave`, `latido`, `golpe_valor`, `destello`,
  `aviso_sacudida`, `contar_puntos`, `girar_destello`, `cuenta_golpe`, `sello_golpe`, `mover_cursor`.
- **Nuevas:**
  - `cerrar_pulso`: anillo de próxima nota, de 2 a 1 en LEAD tiempos, lineal.
  - `balanceo`: campana del HUD que suena, ±12°.

## Piezas (93)
- **Paneles 9-slice:** `panel_espera`, `tarjeta_reglas`, `resultado_tarjeta`, `placa_cancion`, `placa_valor`, `consejo_movil`.
- **Cabecera y separador:** `cabecera_campaneria`, `cinta_soga`.
- **Campanario:** `campana_{1..6}_{reposo,toca,mia}`, `campanario_base`, `proxima_anillo`, `tanido_destello`.
- **Botón y pulso:** `boton_tane_{reposo,pulsado,aviso}`, `pulso_campanita`, `pulso_aro`.
- **Barras:**
  - nota larga: `sostener_marco` y `sostener_relleno`;
  - armonía: `armonia_marco`, `armonia_relleno` y `frase_{pendiente,perfecta,rota}`;
  - progreso: `progreso_soga` y `progreso_badajo`.
- **Cuenta:** `cuenta_campana`, `cuenta_destello`.
- **Retratos:** `retrato_{libre,humano,yo,automata}`.
- **Teclas:** `tecla`, `tecla_espacio`.
- **Avisos:** `aviso_perfecto`, `aviso_fallo`, `fallo_borde`.
- **Del kit:** botones, sellos, `resultado_cinta`, `fila_separador`, `placa_record`.
- **Iconos blancos:** `campana`, `campana_mayor`, `automata`, `soga`, `carta`, `horno`, `grupo` y los del kit.
