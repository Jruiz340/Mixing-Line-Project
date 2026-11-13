---
name: niveles-profesionales-modelos
description: "El dueño exige niveles profesionales, no mediocres; usar modelos 3D generados en Studio y sus reglas de orden, historia y detalle"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 69307b59-10f5-4dc6-b061-2ab750daffc1
  modified: 2026-11-11T07:55:10.143Z
---

El 11/11/2026 el dueño dijo que Ruta de Ámbar, aun con caminos distintos, seguía siendo "un nivel 0 innovador, aburrido, nada que valga", y pidió sacar el máximo de las herramientas ("no quiero nada mediocre"). Autorizó usar el generador de modelos 3D con IA de Roblox Studio.

**Why:** cambiar el suelo de cada tramo no basta; el mundo eran cajas lisas. El original es una maqueta con objetos reconocibles que cuentan una historia.

**How to apply:**
- Los niveles llevan modelos de verdad: `generate_mesh` del MCP de Studio (prompt "low poly stylized ..., flat shaded facets, soft pastel ..., minimalist mobile game art", `segmentation: none`), guardados en `ReplicatedStorage.Prefabs`, apuntados en `dancing-line/tools/levels/modelos/modelos.json`, y colocados con `L.prefab` del kit (objeto `t = "prefab"` con `sc`).
- Con la cámara del juego se ve poco mundo: lo que cuenta es lo que está pegado a la senda, no lo lejano.
- No superponer objetos ni dejar que el jugador los atraviese: "rompe la temática".
- Todo nivel tiene orden y cuenta su historia con ambientaciones y sucesos.
- Mejorar también el propio suelo del camino y la cámara, no solo el decorado.
- El sello de corona va más adelante que la corona, para verlo encenderse. El cubo en el aire no gira.
- Ver también [[estilo-visual-mixing-line]], [[niveles-variados]] y [[constructor-de-niveles]].

**Corrección del dueño (11/11/2026, tras ver los modelos puestos):** "ponerlos a lo loco o sin sentido o repetir el mismo muchas veces, no hace nada". Mejorar el camino fue un acierto; se queda la temática de camino elevado de rectángulos largos, pero tiene que variar y tener transiciones. Su referencia es The Winter: el camino sube y baja, se va transformando, los obstáculos aparecen con el ritmo y no es predecible solo con la vista. El análisis escena a escena está en `dancing-line/tools/levels/ESTUDIO_CAMINOS.md` §14: 8 terrenos en 107 s, un solo vocabulario (el cubo), lleno y vacío alternados, la cámara cambia en cada escena, una paleta con un solo cambio grande. Antes de poner un objeto: ¿qué cuenta?

**Escalones (11/11/2026, tras jugarlo el dueño):** "que la línea baje escaleras funciona, pero que suba se ve mal, eso no está en el original". La senda puede bajar escalones y caer, nunca subir; el kit rechaza `spec.steps` con rise positivo.
