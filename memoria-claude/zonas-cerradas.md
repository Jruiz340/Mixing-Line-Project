---
name: zonas-cerradas
description: "Las 8 zonas de animales están CERRADAS (solo el dueño entra); se abrirán al completar niveles, solo por las puertas"
metadata:
  node_type: memory
  type: project
  originSessionId: 07dfea68-64b1-4c9b-bd3e-aaa3e1489d78
  modified: 2026-11-22T00:46:21.125Z
---

21/11/2026: el dueño pidió que nadie entre a las zonas de los biomas sin autorización
("que será a futuro al completar niveles, solo por las puertas"), y que no se puedan
saltar ni el seto ni los muros.

**Why:** las zonas son parte de la progresión (se desbloquean con canciones/niveles),
como los mundos y guardianes ([[mundos-y-guardianes]]).

**How to apply:** nada debe abrir una zona salvo `Lobby.ZONE_UNLOCK` (vacío hasta que
el dueño diga qué nivel abre cada una) y el atributo "ZonasAbiertas" que pone
`ZonasService`; el dueño (`Config.editors`) tiene "*". Cualquier cosa nueva que
lleve jugadores a una zona (eventos, teletransportes, misiones) debe respetarlo o el
vigilante del servidor los devolverá al parque.
