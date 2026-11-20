# La Comba de los Golems · UI (diseño)

Identidad: **barraca de comba de nogal, latón, pergamino y lacre**, con la **cuerda trenzada con anillas de latón** como firma (cabecera, ranuras de la cola, aro del 3-2-1, podio). Del kit tablero-v5 reutiliza los botones `oro/madera/pergamino` (+ el `cera` del Tambor), los sellos de rango, la cinta de resultados, el separador, la etiqueta de récord, los colores de tinta/crema y la convención de Config.

## Archivos
- `png/` (75 piezas @2x, **sin texto horneado**) + `png_index.json` → `ScaleType`, `SliceCenter` (px @2x), `pad` (sombra @2x), `uso`.
- `CombaUIConfig.lua` → `Config.Pantallas.<pantalla> = { {t, p, r, id, anim, ...}, ... }` generado con **los mismos números** que dibujan `mockups/`.
- `mockups/` → escritorio 1920×1080: 01 menú/cola · 02 reglas · 03 cuenta · 04 HUD · 05 HUD silencio · 06 HUD doble tiempo · 07 eliminado (espectador) · 08 resultados; móvil 2376×1080: 09–16 (mismas pantallas).

## Convenciones (iguales que tablero-v5 / Tambor)
- `r` en px 1x de la referencia, **relativo a la caja exportada del padre**. 9-slice: `SliceScale = 0.5`, r ya incluye pad/2 por lado. `silencio_borde` usa SliceScale 1.
- Los paneles 9-slice se generaron **a su tamaño de uso** (panel 820×800, tarjeta de reglas 900×620, resultados 900×820, barra del compás 900×124…): se ven nítidos sin estirar las esquinas.
- Iconos (`png/iconos/`, 128 px @2x) blancos → `ImageColor3 = Config.Colores[tinte]`.
- Fuentes: `rotulo` = MixingRotulo (títulos, números, 3-2-1, "7 / 12"); `nunito` = Nunito ExtraBold/Bold (textos).
- `rot` (sólo segmentos del dial) = `Rotation` en grados: el segmento k (1..8) se pinta con `dial_segmento` rotado (k-1)·45°.

## Móvil: el salto es el botón NATIVO de Roblox
- **No hay botón SALTA propio.** El jugador usa el botón de salto de Roblox (abajo a la derecha), Espacio o la A del mando. El juego lee el despegue real (`Humanoid.StateChanged → Jumping`).
- `Config.ZonaLibreMovil = {ancho = 680, alto = 400}`: **ninguna pieza** entra en las dos esquinas inferiores (joystick a la izquierda, salto a la derecha). `ui_mockups.py` lo comprueba en cada pantalla móvil y falla si algo invade.
- Arriba se deja libre la barra de Roblox: `top = 96` y márgenes laterales de 210 px en móvil (`top = 64`, 40 px en escritorio).
- Los consejos ("Salta con el botón de salto", "Mirando desde la grada") van en una tira centrada abajo (`consejo_movil`), lejos de las esquinas.
- En escritorio se muestra abajo al centro la pista `tecla_espacio` + "= saltar"; en móvil no.

## HUD
| Elemento | Piezas | Qué muestra |
|---|---|---|
| Barra del compás (arriba centro) | `compas_barra` + 8× `cuenta_hueco` + `cuenta_salto` / `cuenta_silencio` / `cuenta_doble` + `cuenta_activa(_silencio)` + `cuenta_superada` + `compas_cursor` | la frase de 8 tiempos: crema = salta, **lacre rojo con ranura = silencio** (forma distinta además del color), dos cuentas pequeñas = doble tiempo. El cursor de latón salta de cuenta en cuenta al compás. |
| Supervivientes (arriba izq.) | `placa_supervivientes` + `icono_saltador` | "7 / 12" + "en pie" |
| Dial de racha (arriba der.) | `dial_racha` + 8× `dial_segmento` (rot) + `dial_brillo` + `placa_bpm` + `icono_metronomo` | nº de saltos en el centro; segmentos = saltos hacia la próxima subida de tempo (8); bpm debajo |
| Aviso | `aviso_silencio` (lacre, "¡Silencio!" + "no saltes") · `aviso_doble` (latón, "¡Doble tiempo!" / "¡Tempo arriba!") · `silencio_borde` (viñeta roja que late) | silencios, doble tiempo y subidas de tempo |

## Otras pantallas
- **Menú / cola**: `panel_comba` + `cabecera_comba` (viga de nogal con cuerda y lacres) + `placa_cola` con 12 `cola_ranura_vacia/ocupada/tu` (aros de cuerda; "tú" con halo dorado) + cuenta atrás de la ronda + récord del día (`placa_puntos`, `icono_corona`) + botones "Cómo se juega" (madera) y "¡Me apunto!" (cera).
- **Reglas**: `tarjeta_reglas` con 4 filas (cuerda, silencio, metrónomo, corona) + controles (`tecla_espacio`, `tecla_redonda` "A"; en móvil sólo texto).
- **Cuenta 3-2-1**: `cuenta_cuerda` (aro de cuerda trenzada con parche crema) + `cuenta_destello` girando + cinta "¡Al círculo!".
- **Eliminado (espectador)**: `banner_eliminado` (pizarra con cuerda anudada, "¡Te enredaste!" + saltos y puesto) + tira "Mirando desde la grada · quedan N"; el HUD sigue con los supervivientes.
- **Resultados**: `resultado_tarjeta` + `resultado_cinta` ("¡Gana Lucía!") + `podio` (2º-1º-3º con sellos de lacre/latón/cobre y nombres encima) + sello de rango S/A/B/C con nombre (`Config.NombreRango`: Pies de compás · Pies de pluma · Buen brinco · A la próxima) + filas (saltos, silencios superados, racha máxima, puesto) + "+N notas (hoy: X / 200)" + récord + botones "Otra ronda" / "Salir".

## Animaciones (`Config.Anim`)
Tweens con `prop`, `desde`/`hasta`/`escala`, `dur` (o `"beat"` = 1 tiempo del tempo actual), `estilo`, `dir`, `bucle`, `vuelta`, `al_pulso` (sincronizar con el reloj de RitmoCore). Claves: entrar_*, caer_cartel, aparecer, pulsar, pulso_suave, latido, cuenta_entrar, **mover_cursor** (cursor del compás), **golpe_valor** (números que cambian), **aparecer_seg** (segmento del dial), **destello** (dial al subir el tempo), **aviso_sacudida** (aviso de silencio), **pulso_silencio** (viñeta), contar_puntos, girar_destello, cuenta_golpe, sello_golpe.

## Accesibilidad
Nunca sólo por color: silencio = cuenta roja **con ranura** + aviso con texto + viñeta + corte de música + "tic"; doble = **dos** cuentas + cartel; el salto perfecto suena distinto.
