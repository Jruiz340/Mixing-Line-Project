# Tarjeta para Claude (léeme primero)

El dueño quiere que **no falles como antes**: a ciegas, meseta+crema,
quieto, escala enorme, copiando el original, pisando `src/`.

## Tu trabajo por defecto

Mejorar **herramientas** bajo `tools/levels/arquitecto/` y `tools/ver/`.
**No** inventes niveles ni mapeos si no te lo pidió.

## Si te piden un nivel

```text
lune run tools/levels/arquitecto/claude_check.luau guiones/<Nombre>.json
```

Un solo veredicto: **PASS** o **FAIL** (protege + puerta + score).  
Sin PASS → no enseñar.

Orden completo:

1. Guion JSON (copia `_ejemplo_caravana.json`) + `vida` por sección  
2. `1_validar` → `2_plantilla` → editar borrador  
3. Generar a `tools/ver/salida/` solamente  
4. `tira` → `3_linter`  
5. Enseñar solo con PASS  

## Nunca

| Nunca | En su lugar |
|-------|-------------|
| Play en Studio | `tira` + vista previa edición |
| Escribir `src/.../Levels/` | `out = tools/ver/salida/...` |
| Solo `L.verify` | linter + tira + 7 preguntas |
| path+meseta otra vez | suelo distinto + escala `winter` |
| Copiar Desert/Winter | 7 preguntas del **tema propio** |
| Nivel quieto | `Vida.apply` + `ANIMACIONES.md` |

## Lectura mínima (en este orden)

1. Este archivo  
2. `LEEME.md`  
3. `ANIMACIONES.md`  
4. `ESTUDIO_CAMINOS.md` §1–4, §6, §14–16.8  
5. Bitácora del `MANUAL.md` (quejas del dueño)  

## Comandos de seguridad

```text
lune run tools/levels/arquitecto/protege_src.luau
lune run tools/levels/arquitecto/5_lectura.luau
```

## Ojo automático (innovación)

```text
lune run tools/ver/ojo.luau juicio tools/ver/salida/tira_<Id>.png
lune run tools/ver/movimiento.luau tools/ver/salida/<Id>.luau 40
lune run tools/ver/ojo.luau huellas guiones/<Id>.json tools/ver/salida/<Id>.luau
```

- **juicio**: ¿las celdas de la tira se ven todas iguales / vacías?  
- **movimiento**: 8 frames en 2 s — ¿hay diff real?  
- **huellas**: 1 frame por sección — ¿cambian entre sí?  

La `0_puerta` ya corre el **juicio** si existe la tira.

## Score y promover

```text
lune run tools/levels/arquitecto/6_score.luau guiones/<Id>.json
lune run tools/levels/arquitecto/promover.luau guiones/<Id>.json --dueño-dijo-promover
```

- **Score** ≥ 70 (ojo_total_<Id>.json) o no enseñar/promover.  
- **Promover** sin la bandera exacta → no hace nada.  
- Fixtures (`Claroscuro`, ejemplos, bancos) **no** se promocionan.

Ejemplos de fixture (NO niveles oficiales): `_ejemplo_caravana.json`,
`Claroscuro.json`, `4_banco_vida.luau`.
