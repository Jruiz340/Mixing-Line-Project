---
name: pedido-futuro-historia-economia
description: "Gran pedido del dueño (13/11/2026) para DESPUÉS del plan actual: economía (notas, corazones, cubos), modo historia con lore y cinemáticas, editor pulido, 3 niveles para publicar; texto íntegro en PEDIDO_FUTURO_DUENO.md"
metadata:
  node_type: memory
  type: project
  originSessionId: 60707f8a-b895-4073-b59b-2a6afbf1c4dd
  modified: 2026-11-13T23:59:03.405Z
---

El 13/11/2026 el dueño dejó un pedido largo "para un futuro" y pidió guardarlo. Está entero en `PEDIDO_FUTURO_DUENO.md` (raíz del repo). Resumen:
- **Economía** con tres recursos ganados jugando: notas (moneda), corazones (checkpoints para revivir, algo caros, en packs/individual, con notas o Robux) y cubos (jugar por intento niveles no desbloqueados u otros biomas). La guía de giros costará unas pocas notas. Jugar niveles propios siempre gratis y sin vidas. Nadie casual debe quedarse sin recursos; inflación moderada; minijuegos equilibrados y sociales (récords entre amigos). Robux NO deben dar ventaja de progreso. Pidió un ESTUDIO para corregirle o añadir.
- **Modo historia**: la línea recorre y sobrevive por un motivo, skins con lore, cinemática y tutorial completo la primera vez (historia + qué hace cada cosa del lobby), personajes, biomas que se desbloquean por capítulos con portales y niveles ocultos; sucesos de historia locales por jugador (como los animales).
- Editor pulido y abierto a todos desde el inicio; interfaz de niveles y perfil pulidas; la isla de vista previa de cada nivel = portada ilustrativa, no captura.
- Meta de primera publicación: mínimo 3 niveles bien hechos, siguiendo el plan de aprendizaje de niveles.
- Futuro: modos de juego en el editor sin salir de la mecánica de un botón (dos líneas espejo con caminos distintos, y otros que Claude proponga).
- Bug visto por él: montando una vaca, los demás te ven montando en el aire.

**Estado (13/11/2026, noche):** HECHO el estudio y el plan: `PLAN_HISTORIA_Y_ECONOMIA.md` (raíz). Economía leída del código (repetir niveles paga igual siempre ≈ 2.000 notas/h; todo cuesta ≈ 206.800; no hay sumideros fuera de la tienda), reglas propuestas (pagar por progresar, desbloquear por completar y el perfecto para lo extra, Robux sin ventaja: tope 10 corazones y revivir no cuenta para récords), corazones 60, guía 10/partida o 150 por nivel, cubos 300, métricas con AnalyticsService:LogEconomyEvent; historia "La Gran Mezcla" (canales de la mesa, el Silencio, la Afinadora, ecos = skins); fases A-G. Quedan 5 preguntas al dueño (sección 7) antes de construir nada. También HECHAS las portadas de nivel (`LevelCovers`).

**Respuestas del dueño (13/11/2026):** 1 sí a La Gran Mezcla (se usa "la Afinadora"); 2 sí a desbloquear por completar + poder COMPRAR el nivel con notas; 3 sí a corazones con Robux con tope y sin récords, pero con notas CAROS (150 uno, 650 cinco); 4 sí, diamantes/coronas pagan solo la primera vez; 5 hacer primero C (economía) y D (prólogo), porque A/B (niveles) llevan semanas.

**Why:** quiere un plan "muy fuerte para nunca perder el hilo" y calidad alta desde el primer intento (sin primeras versiones mediocres de UI o modelos).
**How to apply:** no empezar hasta acabar el plan actual (Play + fase 9). Entonces: leer el archivo, hacer el estudio de economía/progresión, y escribir `PLAN_HISTORIA_Y_ECONOMIA.md` ordenando lo pendiente. Ver [[estilo-visual-mixing-line]], [[indicaciones-niveles-dueno]].
