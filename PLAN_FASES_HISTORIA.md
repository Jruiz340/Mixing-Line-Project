# Plan de trabajo: la historia «La Última Nota» en el juego

Al día 29/11/2026. Lo que mandaste, qué está hecho, qué sigue y en qué orden.
Se trabaja **por tandas**: cada una se prueba en Studio con capturas antes de
seguir. **No se publica hasta que lo pidas.**

## Ya hecho

| Qué | Estado |
|---|---|
| Minijuegos 3, 4 y 5 (Duelo, Orquesta, Campanería) | Hechos y publicados |
| Fase 1 · la biblia → los datos de la historia (`StoryData`) | Metidos en el proyecto (no se ven aún) |
| Fases 2, 3, 4 y 5 · los 14 personajes nuevos y sus animaciones, y el despertar de los 25 golems | Metidos y probados (no se ven aún) |
| La historia combinada (`LORE.md` v2) | Escrita: tu LORE de base y toda la biblia dentro |

## Lo que sigue, en este orden

| Tanda | Qué se hace | ¿Depende de algo tuyo? |
|---|---|---|
| **A · Fase 6** | En el Campamento: el **Gran Teclado** (25 teclas en arco, con los golems de estatua encima), el **Escenario** con la concha de Doña Concha (6 estados, de gris a vivo) y **el Calderón** en el cielo (se encoge con la historia). Buscar sitio en la plaza sin pisar nada y revisar el rendimiento en el móvil (unas 2300 piezas). | **No.** Empiezo por aquí. |
| **B · Fase 7** | **El Muelle** de la Capitana con su barca (en el lago), **el Mirador** sobre la Torre del Ritmo, **la Cámara del Eco** y **el Foso**. | Solo **el Foso**: si es la Galería de juegos o uno nuevo. El Muelle y el Mirador, no. |
| **C · Fases 8 y 9** | Las **escenas** con sus cámaras (C00 a C20 y el Final B): colocar sus puntos de cámara en el Campamento real y el reproductor de escenas. | **No**, pero necesita A y B hechas (las escenas pasan en esos sitios). |
| **D · Conectar al progreso** | Que la historia avance al jugar: reordenar `StoryData` a Prólogo + 7 Pistas + Núcleo, encender las teclas y despertar los golems al completar niveles, las 10 Páginas (en la Torre, la pesca, el club y los minijuegos), logros y títulos. | **No.** |
| **E · Los niveles** | Los niveles de cada Pista. | **Al final, a propósito** (tu plan). |

## Estado al 30/11/2026
| Tanda | Estado |
|---|---|
| A · Fase 6 | HECHA y publicada: Escenario + Gran Teclado + Calderón al este; 25 golems de estatua en dos filas; Doña Concha. |
| B · Fase 7 | HECHA y publicada: Mirador (noreste del Escenario), Muelle (lago de la pesca), Foso y Cámara del Eco **bajo la Caverna** (el Foso = la Caverna; la Galería NO es el Foso). Cerrado todo hasta la tanda D. |
| C · Fases 8 y 9 | HECHAS (sin publicar): las cámaras de las 23 escenas, en el parque real (`ResolverParque`; F7 en Studio). Faltan los personajes moviéndose y llevar a sitios reales los puntos de la plaza del paquete. |
| **D · Conectar al progreso** | **SIGUIENTE** (ver CLAUDE.md, "TRASPASO 30/11"). |
| E · Los niveles | Al final, a propósito. |

## Lo que todavía no ha llegado de Grok

Según el plan de la biblia faltan: Fase 10 y 11 (decorado de los niveles), 12
(sonidos de la historia), 13 (efectos y pantallas de la historia: el Libreto,
el selector de capítulos…) y 14 (arte final). Cuando lleguen, se suman al
plan en su tanda.

## Lo que te pregunté (no frena el trabajo)

1. **El Foso**: ¿la Galería de juegos es su primera sala (ahorra espacio), o
   un Foso nuevo bajo el Escenario? Solo hace falta para la tanda B.
2. **Modo Espejo y Dúo de pareja**: no existen en el juego. No frenan nada;
   son para más adelante.
