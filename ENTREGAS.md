# Entregas del dueño (índice general)

Lo que el dueño manda en paquetes, guardado y ordenado. **No se trabaja nada
hasta que él avise.** Al trabajar cada cosa, su detalle va al README del
proyecto y aquí se marca como hecho.

| Fecha | Qué | Dónde | Estado |
|---|---|---|---|
| 28/11/2026 | Minijuego 3 · Duelo de Líneas (8 zips) | `dancing-line/assets/minijuegos/3-duelo/` | Recibido, sin trabajar |
| 28/11/2026 | Minijuego 4 · La Orquesta del Granero (8 zips) | `dancing-line/assets/minijuegos/4-orquesta/` | Recibido, sin trabajar |
| 28/11/2026 | Minijuego 5 · La Campanería (8 zips) | `dancing-line/assets/minijuegos/5-campanas/` | Recibido, sin trabajar |
| 28/11/2026 | **Historia «La Última Nota» · Fase 1: la biblia** (2 zips) | `historia/` | Recibido, sin trabajar |

El detalle de los minijuegos (qué trae cada uno, a qué sustituye y avisos)
está en `dancing-line/assets/minijuegos/RECIBIDO.md`.

## Historia «La Última Nota» (Fase 1 de 14)

Es la biblia completa: mundo, personajes, 33 niveles, golems, desbloqueos,
guiones, finales, implementación y un plan de 14 fases.

| Archivo | Qué es |
|---|---|
| `historia/HISTORIA_MIXING_LINE.md` (y `.pdf`) | La biblia entera en un solo documento |
| `historia/biblia/00_resumen.md` … `11_apendice.md` | La misma biblia por capítulos: 00 resumen, 01 mundo, 02 protagonistas, 03 personajes nuevos, 04 actos y capítulos, 05 golems, 06 desbloqueos, 07 guiones, 08 finales, 09 implementación, 10 plan de producción, 11 apéndice |
| `historia/StoryData.lua` + `test_story.luau` | Los datos de la historia como código puro, con su prueba |
| `historia/previews/` | 7 imágenes: mapa del mundo, mapa de desbloqueos, los 25 guardianes, siluetas de los personajes nuevos, curva del día, lenguaje de cámara y golems existentes |
| `historia/_gen/` | Los generadores (Python): solo de referencia |
| `historia/LISTO.txt` | Estado de la entrega |

Avisos para cuando se trabaje:
- **Hay que cruzarla con `LORE.md`**, que hasta hoy mandaba sobre todo texto
  del juego. Hay que ver si la biblia lo sustituye o se ajusta a él, y
  preguntarle al dueño antes de cambiar nada del LORE.
- Trae **16 puntos marcados `[CONFIRMAR CON CLAUDE]`**. Los principales:
  - el modo Espejo;
  - el Dúo de pareja;
  - la zona subterránea;
  - la bolsa de notas «de historia», aparte del tope diario de los minijuegos.

  La biblia se escribió con una copia antigua del código: estos puntos hay
  que revisarlos contra lo que ya existe.
- El plan tiene 14 fases. Solo la 1 está hecha; las 2 a 14 (personajes,
  animaciones, escenarios del lobby, cámaras, escenografía de niveles,
  sonido, VFX/UI y arte clave) llegarán como entregas aparte.
- Recordatorio de las reglas del dueño: los niveles van al final, a
  propósito, y nada se genera solo dentro de los niveles.
