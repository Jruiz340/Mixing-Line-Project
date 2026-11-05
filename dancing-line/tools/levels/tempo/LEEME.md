# Medir el tempo de una canción (sin darle a Probar)

Scripts para pegar, en orden, en `execute_luau` del MCP de Studio (modo
edición). Ninguno suena: el AudioPlayer no va a los altavoces, solo a un
AudioAnalyzer. Lo midió bien con dos relojes de tempo conocido (99,99 y
135,01 BPM) y con las canciones de Ciudad de Neón, Ruta de Ámbar y Senda de
Escarcha.

1. `1_grabar.luau`: poner las canciones en `CANCIONES` (clave = id). Graba
   el flujo espectral 60 veces por segundo. Tarda lo que dura la canción
   (varias a la vez, en paralelo).
2. `2_analizar.luau`: BPM, primer golpe, si el ritmo es FIRME (pico/media
   y fase pico/media: con menos de ~1,3 no hay pulso para tocar; es una
   canción de ambiente) y la energía por compás (las secciones).
3. `3_fino.luau`: afina BPM y fase alrededor de lo del paso 2 (cambiar el
   rango del bucle).
4. `4_ajuste.luau`: ajusta por mínimos cuadrados los picos reales a la
   rejilla (desde uno o dos tempos de partida).
5. `5_cuartos.luau`: si dos tempos empatan, el bueno es el que NO pierde
   energía en los golpes de un cuarto de la canción a otro (el malo se
   desfasa y decae).

Al acabar: borrar `workspace.ClaudeAudio` y `_G.REC = nil`.
