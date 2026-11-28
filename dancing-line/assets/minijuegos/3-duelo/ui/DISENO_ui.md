# Duelo de Líneas · diseño de la UI

Kit v5 (nogal + pergamino + latón + lacre), piezas @2x sin texto horneado (SliceScale 0.5; `choque_borde` a 1).
Identidad propia del duelo: **vía de latón** (raíles + traviesas) en cabecera y separador, **semáforo de vía** para la cuenta,
**emblemas de forma** por hueco y **chevrones** de giro.

## Pantallas (mismo flujo que el resto de minijuegos de ritmo)
1. **Menú y cola** — panel con cabecera de vía, 4 ranuras (Tú / jugador / Autómata / vacía) con su emblema, interruptor
   «Rellenar con autómatas», cuenta de espera, placa «Rey de la Pista» (récord semanal) y dos botones (Cómo se juega · ¡A la pista!).
2. **Cómo se juega** — 4 filas con icono: girar en el siguiente tiempo · tramo dorado · muro o rastro = fuera · al mejor de 3.
   Controles: teclas A / D (o flechas) en escritorio; «toca la mitad izquierda o derecha» en móvil.
3. **Cuenta 3-2-1** — disco de semáforo con el número (se tiñe de verde en «¡vía libre!»), cinta «Ronda N» y consejo abajo al centro.
4. **HUD** — 4 tarjetas de jugador arriba (2 a cada lado): retrato con anillo del color del hueco, emblema, nombre, 2 pips de ronda y
   contador de dorados. Arriba al centro: placa «Ronda 2 / 3 · tiempo · bpm» y el **metrónomo**: aro de latón con un anillo que se
   cierra hacia cada tiempo (`cerrar_pulso`) y destella al llegar. Chevrones a media altura en los bordes (zonas táctiles).
5. **HUD · giro dorado** — cinta de latón «¡Giro dorado! +3» y brillo de la mitad de pantalla tocada.
6. **HUD · choque** — viñeta roja, cinta de lacre «¡Choque!» con la causa, la tarjeta del eliminado se apaga.
7. **Eliminado (espectador)** — cinta de pizarra con vías rotas «¡Fin del trayecto!» + ronda/puesto/dorados; consejo «Mirando desde la grada».
8. **Resultados** — podio de 3 (emblema + nombre + rondas), sello de rango (S Rey de la Pista · A Vía libre · B Buen trazado ·
   C A la próxima), filas de rondas / dorados / notas de pista / puntos, premio en notas y botones Revancha / Salir.

## Reglas de maquetación
- Márgenes: escritorio arriba 64 / lados 40; móvil arriba 96 / lados 210 (zona segura y barra de Roblox).
- **Esquinas inferiores (680×400 en móvil) siempre libres** (joystick y salto nativos en menú/resultados; durante la ronda se ocultan).
  `ui_mockups.py` aborta si alguna pieza entra ahí.
- Nunca sólo color: cada hueco = color + forma (rombo granate, círculo azul, triángulo verde, cuadrado ciruela).
- Un solo botón principal (cera/oro) por pantalla.
- Textos de las maquetas son de ejemplo; el juego los rellena (`DueloJuego` llama a `ctx.ui:*`).

## Animaciones (Config.Anim)
Las del kit (entrar_*, caer_cartel, aparecer, pulsar, pulso_suave, latido, golpe_valor, destello, aviso_sacudida, contar_puntos,
girar_destello, cuenta_golpe, sello_golpe) + `cerrar_pulso` (anillo del metrónomo, 1 tiempo, lineal) y `empujon` (chevrón al tocar).

## Piezas (83)
Paneles 9-slice (panel_duelo, tarjeta_reglas, resultado_tarjeta, tarjeta_jugador, placa_ronda, placa_tiempo, placa_cola, placa_puntos,
consejo_movil) · cabecera_duelo, cinta_via · botones del kit · pulso_base / pulso_aro / pulso_destello · chevron_izq/der ·
zona_giro_izq/der · emblema_rombo/circulo/triangulo/cuadrado · marco_retrato, anillo_hueco, pip_vacio/ganado · aviso_dorado,
aviso_choque, choque_borde · banner_eliminado · podio · cola_ranura_vacia/ocupada/tu/bot · palanca_bots_on/off · cuenta_semaforo ·
cuenta_destello · tecla · sellos (oro, rojo, cobre, gris) · resultado_cinta · fila_separador · placa_record · 20 iconos blancos
(solo, corona, cerrar, salir, reglas, reloj, estrella, metronomo, nota, fuego, giro_izq, giro_der, linea, choque, bot, bandera,
trofeo, dorado, semaforo, grupo).
