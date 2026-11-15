---
name: cine-y-detalle
description: "Lo que el dueño exige en cinemáticas y escenas (13/11/2026): animaciones detalladas y vivas, nada flotando, no dar por terminado un primer borrador"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 60707f8a-b895-4073-b59b-2a6afbf1c4dd
  modified: 2026-11-14T19:55:15.314Z
---

Tras ver el primer borrador del prólogo (13/11/2026): "no des la fase D terminada, falta demasiado a nivel de detalle y cine, funciona pero si ves ahí estás volando, no le hiciste animaciones detalladas y vivas, haz todo mejor".

**Why:** un primer borrador que "funciona" no es lo que pide: quiere calidad de cine desde el principio (ver también la regla 0 de PLAN_HISTORIA_Y_ECONOMIA.md). La Afinadora estaba puesta fuera del borde de la consola, flotando en el aire.
**How to apply:** en cinemáticas y escenas: (1) nada flota: todo apoyado (comprobar con un rayo hacia abajo o con las medidas del suelo); (2) personajes animados de verdad: caminar, gestos con los brazos al hablar, mirar, parpadear, boca al hablar; (3) el mundo vivo en cada plano: árboles que se mecen, agua, partículas, luces que laten, sonido (efectos, no solo música); (4) cámara de cine: movimientos suaves con intención, primeros planos, profundidad de campo; (5) revisar CADA plano con capturas antes de enseñar; (6) nunca decir "terminado" a un primer pase: decir "borrador" y seguir puliendo. Relacionado: [[estilo-visual-mixing-line]], [[pedido-futuro-historia-economia]].

También pidió (13/11): **Ofertas** "se me hace horrible, no me cuadra y es estroboso" (parpadea demasiado) → HECHO: escaparate quieto de nogal y latón (lección: en interfaces, nada que lata o cambie solo cada segundo); y **el lobby empieza medio dañado por el Silencio** y se restaura al completar niveles → HECHO (`CampRestore`), pendiente que él diga si se nota lo justo.

**Cuarta vuelta (14/11):** el dueño pidió guion investigado, villano con lore y diseño de verdad, y arreglar "cuando baja los sintetizadores se ve mal". Hecho: `GUION_PROLOGO.md` (guion de trabajo), Coda con dos aspectos, Gran Fader de PALANCA (gesto grande y legible delante del pecho, nunca arrastrar algo a ras de suelo andando de espaldas) y el CONGELADO. Para revisar planos: atributo `StoryBeat` + esperar con un listener (las llamadas al MCP tardan ~5 s). Si las capturas salen grises, Studio está MINIMIZADO: restaurarlo con PowerShell (user32 ShowWindow 9 + SetForegroundWindow sobre RobloxStudioBeta).

**Diálogos (13/11, tras la segunda vuelta del prólogo):** "has mejorado, aunque algunos diálogos son demasiado literales, como cuando explica lo que hace la línea; se siente antinatural". Los personajes no explican reglas de juego: sugieren y recuerdan; las reglas las enseña el juego. Regla 6 de `LORE.md` §9. El lore denso está en `LORE.md` (Coda, Lira, el Fundido): manda sobre todo texto.

**Quinta vuelta (14/11, fase H3):** el dueño: la música anterior "casi no me gustó" → se eligió MIDIENDO la forma de las candidatas (AudioAnalyzer, volumen cada 2-4 s): "Changing Colours" (APM) por su arco (suave, cima, valle, vuelve fuerte). Lecciones de rodaje: (1) de NOCHE Roblox oscurece el skybox y la niebla clásica lo tapa: para cielo de espacio, `ClockTime 12` + `Brightness 0` + `FogEnd` enorme; (2) las capturas del MCP llegan 5-10 s tarde: atributo `StorySlow` (x4) para revisar planos; (3) una NumberValue sin padre que se tweenea mucho rato se puede borrar: colgarla de la escena; (4) los MODELOS PÚBLICOS de la Creator Store (p. ej. "skyboxes") pueden traer scripts/RemoteFunction escondidos: insertarlos aparte, mirar qué traen, quedarse solo con ids de imágenes y borrarlos.
