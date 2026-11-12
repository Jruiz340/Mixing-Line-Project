# Arquitecto de niveles

**Empieza por `PARA_CLAUDE.md`.**

Herramienta para que Claude (u otra IA) **deje de diseñar a ciegas** y
deje de caer en la zona de confort (meseta + senda crema + props).

El dueño prioriza **mejorar estas herramientas**, no crear niveles nuevos
sin pedirlo. Claroscuro y el ejemplo caravana son fixtures de prueba.

**No toca el código del juego.** Solo trabaja bajo `tools/levels/arquitecto/`
y escribe borradores / datos de práctica en `tools/ver/salida/`. Los
niveles oficiales en `src/.../Levels/` no se sobrescriben.

## ¿Esto ayuda de verdad?

**Sí, si Claude lo obedece.** Solo el kit + docs no bastó: diseñaba a
ciegas, a escala grande y con niveles quietos. El arquitecto fuerza el
orden (guion → validar → borrador seguro → tira → linter) y ahora también
la **vida** (animación). Sin pasar validar/linter, no hay “nivel listo”.

No sustituye tu ojo ni tu mapeo de ritmo. Sí evita el 80 % de los fallos
repetidos (meseta eterna, sin viaje, sin movimiento, escribir en `src/` a
lo loco).

## Por qué existe

Ya había manual, estudio, informe Grok, kit y `tira.luau`. Aun así los
niveles salían mal porque:

1. Se escribía el cuaderno sin un **guion** de 6–8 suelos distintos.
2. `L.verify` solo dice “se completa”, no “se ve profesional”.
3. La escala era demasiado grande (Winter gana con senda ~5).
4. Se copiaba la superficie del original en vez de responder las 7 preguntas.
5. Las secciones no se **animaban** distinto (el original se forma, late, se rompe).

## Flujo obligatorio (antes de enseñar nada al dueño)

```text
0. Lee ANIMACIONES.md (y prueba 4_banco_vida.luau + tira)
1. Escribe guiones/<Nombre>.json   (copia _ejemplo_caravana.json)
   → cada sección con vida { llegada, ritmo, heroe, suceso }
2. lune run tools/levels/arquitecto/1_validar.luau guiones/<Nombre>.json
3. lune run tools/levels/arquitecto/2_plantilla.luau guiones/<Nombre>.json
4. Rellena decorado que CUENTE en borradores/<Id>.luau
5. lune run tools/levels/arquitecto/borradores/<Id>.luau
      → escribe tools/ver/salida/<Id>.luau   (NO src/)
6. lune run tools/ver/tira.luau tools/ver/salida/<Id>.luau
7. lune run tools/levels/arquitecto/3_linter.luau guiones/<Nombre>.json tools/ver/salida/<Id>.luau
8. Solo si validar+linter+tira están bien: enseñar capturas / pedir prueba
```

Ideal: el **ritmo** viene de un mapeo del dueño (`mapeo`: ruta a
`tools/levels/mapeos/....json`). Claude diseña el **viaje y el suelo**, no
inventa taps a la vez.

## Escala

| Valor     | Uso                                      |
|-----------|------------------------------------------|
| `winter`  | Por defecto. Senda 5, mesa ≤ 8           |
| `banco`   | Solo ejercicios tipo `copia_winter`      |
| `normal`  | Permitido, pero el validador avisa       |

## Qué exige el validador

- Las **7 preguntas** del estudio (§16.8), con respuestas del **tema propio**.
- **4–10 secciones** (aviso si no son 6–8).
- Cada sección: `se_mira`, `momento`, `vocabulario` (1–4), `camara`, `paleta`.
- **Suelo distinto** entre secciones seguidas (`route.style` + `mesa.style`).
- Prohibido encadenar `path` + meseta por defecto (zona de confort).
- Velocidad ≥ 28 studs/s (salvo `escala: banco`).

## Promover a nivel oficial

Solo cuando el dueño lo diga:

1. Copiar / adaptar el borrador a `tools/levels/<Id>.luau`.
2. Quitar `out = "tools/ver/salida/..."` para que escriba el path por defecto
   del kit (`src/.../Levels/`).
3. Pasar tests, capturas, bitácora del MANUAL.

Hasta entonces: **todo es práctica**.

## Archivos

| Archivo | Qué hace |
|---------|----------|
| `PARA_CLAUDE.md` | Tarjeta corta (léela primero) |
| `claude_check.luau` | Veredicto único PASS/FAIL (protege+puerta+score) |
| `0_puerta.luau` | PASS/FAIL de un guion (+salida/tira) |
| `protege_src.luau` | Detecta borradores que pisarían Levels |
| `5_lectura.luau` | Lista de lectura y comandos |
| `lib.luau` | Validación compartida (suelo + vida) |
| `Vida.luau` | Presets: metrónomo, héroe, despegan, etc. |
| `ANIMACIONES.md` | Original → kit (lectura obligatoria) |
| `1_validar.luau` | Solo valida el JSON |
| `2_plantilla.luau` | Genera borrador seguro + Vida.apply |
| `3_linter.luau` | Guion + métricas + cuenta Anim |
| `4_banco_vida.luau` | Ejercicio 20 s de movimiento |
| `guiones/_ejemplo_caravana.json` | Ejemplo completo con vida |
| `borradores/` | Cuadernos generados |

## Ojo (en `tools/ver/`)

| Comando | Qué hace |
|---------|----------|
| `ojo.luau juicio <tira.png>` | Looks distintos / cielo vacío |
| `movimiento.luau <nivel> [t]` | 8 frames en 2 s + diff |
| `ojo.luau huellas <guion> <nivel>` | Frame por sección, deben diferir |
| `Raster.luau` | Motor compartido con `tira.luau` |

La `0_puerta` ejecuta el **juicio** automáticamente si hay tira.

| Archivo | Qué hace |
|---------|----------|
| `6_score.luau` | Nota 0–100 → `ojo_total_<Id>.json` (mín. 70) |
| `promover.luau` | Copia a `Levels/` solo con `--dueño-dijo-promover` |
