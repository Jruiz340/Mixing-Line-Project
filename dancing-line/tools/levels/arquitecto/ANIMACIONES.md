# Animaciones fluidas (original → Mixing Line)

El original **no es un camino estático con adornos**. El mundo se forma,
late, se rompe y avisa con la música. Si una sección no se MUEVE distinto
a la anterior, se siente a “sector de prueba”.

Esto NO copia niveles del original: copia **principios** y los traduce al
kit (`Anim` + `Area`/`At` + puentes/forms).

## Gramática (obligatoria)

| Disparo | Cuándo | Para qué |
|---------|--------|----------|
| **Area** (cercanía) | Al acercarse la línea; se deshace al irse | Camino, mesetas, héroe, decorado que “se forma” |
| **At** (tiempo) | Segundo fijo (`L.beat(b)`) | Metrónomo, estandartes, crumble, olas, pulsos |
| **stagger** | At + k × (½ o ¼ golpe) | Filas que “corren” con la música (cine) |

Easing: `back` (alegre), `out` (posa), `in` (cae), `linear` (giros).

**Regla del dueño:** el camino y lo grande **suben de abajo o salen del
agua**. Nunca caen del cielo.

**Seguridad:** Floor del juez en pose base cuando la línea pasa.
`Area - Spread` debe dejar la pieza hecha ~1–2 s antes. Solids que amenazan
sin matar se paran a ≥2 del borde.

## Catálogo (principio → kit)

| # | Principio (original) | Receta Mixing Line | Preset `Vida` |
|---|----------------------|--------------------|---------------|
| 1 | Cubos que emergen al ritmo (Winter) | `rise` por At, lados alternos, cada 1–2 golpes | `metro_cubos` |
| 2 | Camino/puente que se forma al pulso (Piano/Chaos) | losas `rise` At = paso − 2–3 golpes; o `form` rise/float + Area | `losas_al_golpe` + `form` |
| 3 | Puente trampa (Autumn) | `bridges = {…, crumble=true}` o `sec.crumble` → `drop` | `crumble` (spec) |
| 4 | Tablas/teclas que se hunden al pisar (Piano) | `Anim=move`, Move (0,-0.3,0), At ≈ paso | (route `keys` / kit) |
| 5 | Pilares que disparan y se paran (Chaos) | `slide` Area `From` lejos; Solid a 2 del borde | `pilares_tension` |
| 6 | Pilar que aplasta con sombra (Chaos) | `move` entre dos pasos + losa sombra `fade` | (avanzado; probar juez) |
| 7 | Héroe que nace de la bruma | `rise` Area ~250 / `L.RISE_NEAR` / `P.MOUNTAIN_RISE` | `heroe_surge` |
| 8 | Farolillos / aves que despegan | `slide` From abajo/atrás, At frase, Duration larga | `despegan` |
| 9 | Estandartes / cristales por frase | `rise` At = beat − P, Duration 0.4–0.6, back | `estandartes` |
| 10 | Terrazas que laten en el drop | `pulse` At en 1 de cada 3 objetos | `latido` |
| 11 | Vida continua (rebaño, nubes) | `bob` / `spin` amplitudes chicas | `bob` |
| 12 | Ola por una fila | misma anim + stagger ¼–½ golpe | `ola_stagger` |
| 13 | Llegada distinta por sección | `form`: rise → side → float → none | campo `form` del guion |
| 14 | Apagón (Chaos) | SkyKey oscuro corto; **nunca** tap dentro | solo si el tema lo pide (no copiar Desert) |

## Qué debe llevar CADA sección del guion

Campo `vida` (lo exige el validador):

```json
"vida": {
  "llegada": "rise",
  "ritmo": "metro_cubos",
  "heroe": "heroe_surge",
  "suceso": "ninguno",
  "nota": "metrónomo suave; el sol asoma como héroe"
}
```

- `llegada` = `form` (debe cambiar entre secciones vecinas).
- Al menos uno de `ritmo` / `heroe` / `suceso` distinto de `ninguno`.
- Secciones seguidas: **no** el mismo trío ritmo+heroe+suceso.

Valores permitidos: ver `Vida.KINDS` en `Vida.luau`.

## Orden al construir

1. Guion con `vida` por sección.
2. Validar → plantilla (ya llama a `Vida.apply` según el guion).
3. Generar a `tools/ver/salida/` → **tira** (mira si se forma / late).
4. Linter: avisa si el .luau casi no tiene `Anim`.

## Banco rápido

```text
lune run tools/levels/arquitecto/4_banco_vida.luau
lune run tools/ver/tira.luau tools/ver/salida/banco_vida.luau 1 18 12 4
```

Solo práctica: metrónomo + camino que sube. No es un nivel oficial.
