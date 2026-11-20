# El Tambor del Compás · UI (diseño)

Identidad: **escenario de percusión de madera oscura, latón y cera roja**. Reutiliza del kit tablero-v5 los botones `oro/madera/pergamino` (copiados en `png/botones/`), los colores de tinta/crema y la convención de Config; lo propio del juego son la cabecera en forma de casco de tambor granate con aros de latón y tensores, los botones PUM/TAC con forma de parche, las cuentas de frase y los sellos de cera.

## Archivos
- `png/` (74 piezas @2x, **sin texto**) + `png_index.json` → `ScaleType`, `SliceCenter` (px @2x), `pad` (sombra @2x).
- `TamborUIConfig.lua` → `Config.Pantallas.<pantalla> = { {t, p, r, id, anim, ...}, ... }` generado con **los mismos números** que dibujan `mockups/`.
- `mockups/` → 01 menú · 02 reglas · 03 cuenta · 04 HUD · 05 HUD fiebre · 06 resultados (1920×1080) y 07–10 móvil (2376×1080).

## Convenciones (iguales que tablero-v5)
- `r` en px 1x de la referencia, **relativo a la caja exportada del padre**. 9-slice: `SliceScale = 0.5`, r ya incluye pad/2 por lado. `fiebre_borde` usa SliceScale 1.
- Iconos (`png/iconos/`) son blancos → `ImageColor3 = Config.Colores[tinte]`.
- Fuentes: `rotulo` = MixingRotulo (títulos, números, PUM/TAC); `nunito` = Nunito ExtraBold/Bold.
- Móvil: la UI baja 72 px (barra superior de Roblox) y los botones PUM/TAC (330 px) van en las **esquinas inferiores**; las cámaras de juego (`Camara_Juego`, `Camara_Juego_Movil`) dejan esas esquinas despejadas (sólo suelo de la tarima).

## Piezas clave
| Pieza | Uso |
|---|---|
| `boton_pum_*`, `boton_tac_*` (normal/presionado/desactivado) | botones de golpe; PC teclas F / J (`cuenta_hueco` + letra como tecla) |
| `cuenta_hueco` + `cuenta_pum/tac/silencio` + `cuenta_acierto/fallo/activa` | 8 cuentas de la frase (fondo, golpe, estado) |
| `turno_escucha` / `turno_tuyo` | indicador de turno (icono oreja / baqueta) |
| `juicio_perfecto/bien/justo/fallo` | marcos de juicio (el texto lo pone el juego) |
| `medidor_marco/relleno/brillo` + `combo_medallon` | medidor de fiebre y combo |
| `sello_oro/rojo/cobre/gris` | rangos S/A/B/C |
| `fiebre_borde` | viñeta cálida de pantalla en fiebre |

## Animaciones (`Config.Anim`)
Tweens con `prop`, `desde`/`hasta`/`escala`, `dur` (o `"beat"` = 1 tiempo), `estilo`, `dir`, `bucle`, `vuelta`, `al_pulso` (sincronizar con el reloj de RitmoCore). Las claves usadas por los elementos: entrar_*, caer_cartel, pulsar, pulso_suave, cuenta_entrar, destello_acierto, temblar, latido, cambiar_turno, contar_puntos, llenar_medidor, brillo_fiebre, golpe_combo, juicio_pop, golpe_boton, girar_destello, cuenta_golpe, sello_golpe, pulso_fiebre.
