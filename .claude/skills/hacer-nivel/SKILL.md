---
name: hacer-nivel
description: >-
  Herramientas y flujo seguro para niveles de Mixing Line (Roblox). Usar cuando
  el dueño hable de niveles, guiones, tira, arquitecto, animaciones de nivel,
  o pida hacer/pulir un nivel. Por defecto mejora herramientas; solo crea
  nivel si el dueño lo pide explícitamente.
---

# Niveles Mixing Line — skill para Claude

## Prioridad del dueño (11/11/2026)

1. **Herramientas óptimas** bajo `dancing-line/tools/levels/arquitecto/` y
   `tools/ver/` — para que dejes de fallar (ciego, meseta, quieto, escala
   grande, copiar el original, pisar `src/`).
2. **No inventes niveles** ni mapeos “de regalo” si no te lo pidió.
3. Claroscuro / ejemplos del arquitecto son **fixtures de prueba**, no
   trabajo de diseño pendiente.

## Antes de nada

Lee en este orden:

1. `dancing-line/tools/levels/arquitecto/PARA_CLAUDE.md`
2. `dancing-line/tools/levels/arquitecto/LEEME.md`
3. `dancing-line/tools/levels/arquitecto/ANIMACIONES.md`
4. Bitácora de `dancing-line/tools/levels/MANUAL.md` (quejas reales)
5. `CLAUDE.md` (raíz): Play en Studio **solo en la laptop nueva** (13/11/2026; en el PC viejo se colgaba); con Rojo on no edites
   `src` a mano (usa `tools/edit/*`).

Comandos:

```text
lune run tools/levels/arquitecto/5_lectura.luau
lune run tools/levels/arquitecto/protege_src.luau
```

## Si el dueño pide un nivel (solo entonces)

Orden fijo — no empieces por el cuaderno:

1. Guion `arquitecto/guiones/<Nombre>.json` (copia `_ejemplo_caravana.json`)
   con 7 preguntas propias, suelos distintos, `vida`, escala `winter`.
2. Ritmo: mapeo del dueño si existe.
3. `1_validar` → `2_plantilla` → rellenar borrador.
4. Generar **solo** a `tools/ver/salida/`.
5. `tira` + linter + movimiento/huellas recomendados.
6. Veredicto: `claude_check.luau guiones/<Id>.json` → debe decir **PASS**.
7. Enseñar solo con PASS.
9. **Promover** solo con:
   `promover.luau guiones/<Id>.json --dueño-dijo-promover`
   (y solo si el dueño lo pidió). Fixtures no se promocionan.

Detalles de diseño: `ESTUDIO_CAMINOS.md` (§1–4, §6, §12, §14–16.8),
kit `tools/lib/LevelKit.luau`, catálogo `LevelProps.luau`.

## Si el dueño pide herramientas / mejorar el flujo

Haz eso: validador, `Vida`, linter, puerta, docs, bancos. No generes un
nivel nuevo “para demostrar”.

## Al terminar cualquier cambio de herramienta

- Actualiza `PARA_CLAUDE.md` / `LEEME.md` si cambia el flujo.
- Corre `protege_src.luau` y, si tocaste validación, `0_puerta` sobre
  `_ejemplo_caravana.json`.
