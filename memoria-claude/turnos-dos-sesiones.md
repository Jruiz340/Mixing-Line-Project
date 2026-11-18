---
name: turnos-dos-sesiones
description: "el dueño alterna dos sesiones de Claude cuando se acaba el uso; el traspaso va en CLAUDE.md (\"TURNO DE TRABAJO\")"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 60707f8a-b895-4073-b59b-2a6afbf1c4dd
  modified: 2026-11-18T20:28:03.615Z
---

El dueño trabaja con dos sesiones de Claude por turnos: cuando a una se le acaba el uso, sigue la otra (18/11/2026: "actualiza el md para que mientras se reinicia tu uso el otro claude trabaje y así se turnan").

**Why:** así no se para el trabajo mientras se reinicia el límite de uso.

**How to apply:** al acabar una tanda (o si lo pide), dejar al día la sección "TURNO DE TRABAJO" arriba del todo en `CLAUDE.md` (qué se hizo, qué queda, trucos que funcionaron) y `PENDIENTES.md`, con commit; copiar la memoria a `memoria-claude/`. Al empezar, leer esa sección primero. Reglas que siguen: no push a GitHub, no publicar sin que lo pida. Ver [[paquete-ui-juego]] y [[mundos-y-guardianes]].
