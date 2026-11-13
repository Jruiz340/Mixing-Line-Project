---
name: constructor-de-niveles
description: "Los niveles de Mixing Line se hacen con el kit tools/lib/LevelKit + catálogo LevelProps + manual tools/levels/MANUAL.md (con bitácora) y la skill del proyecto \"hacer-nivel\""
metadata:
  node_type: memory
  type: project
  originSessionId: 69307b59-10f5-4dc6-b061-2ab750daffc1
  modified: 2026-11-05T15:16:19.496Z
---

Desde el 05/11/2026 hay un "constructor de niveles con memoria" (lo pidió el dueño: "que cada nivel no sea empezar de 0"): kit `dancing-line/tools/lib/LevelKit.luau` (ritmo, trazo, cámara, camino, terreno esculpido que ES el suelo, marcadores, comprobación con el juez, escribir), catálogo `tools/lib/LevelProps.luau` (pinos, rocas, cabañas, molino, frutales, ovejas, aves, montañas), manual `tools/levels/MANUAL.md` (principios, lo que pide el dueño, paso a paso, BITÁCORA por nivel) y la skill del proyecto `.claude/skills/hacer-nivel`. Ejemplo: `tools/levels/PrimeraLuz.luau`. Niveles hechos con el kit: Primera Luz (1), Ruta de Ámbar (2, desierto, saltos/velocidad/desmorona), Senda de Escarcha (3, nieve, cambios de rumbo `spec.uturns` con cajas TurnHere). Herramientas: `tools/levels/tempo/` (medir tempo en Studio sin Probar) y `tools/levels/studio/vista_previa.luau`. Regla aprendida: lo que depende del camino, por SITIO (cajas); lo de la música, por tiempo.

**Why:** cada nivel debe partir de lo aprendido en los anteriores y de lo que dijo el dueño al probarlos.
**How to apply:** para cualquier nivel, cargar la skill hacer-nivel / leer el MANUAL primero; al acabar, apuntar en la bitácora lo nuevo y las palabras del dueño, y pasar lo reutilizable al kit o catálogo. Ver [[niveles-variados]], [[informes-grok-niveles]], [[estilo-visual-mixing-line]].
