# Animales voxel del lobby · Mixing Line · Lotes 1 y 2

Son 62 especies hechas con bloques (Parts de Roblox):

- **Lote 1:** 5 montables y 10 de granja.
- **Lote 2:** 47 especies de las zonas bambú, selva, oeste, desierto, sabana, nieve y otoño.

Son figuritas low-poly con colores naturales y algo apagados. Tienen la cabeza un poco grande y las patas un poco cortas. Todas llevan los mismos ojos: un bloque oscuro con un brillo claro diminuto. La rodadora no lleva ojos porque no es un animal. Los diseños son originales.

**Destino en el proyecto:** copia la carpeta `animales/` en `dancing-line\assets\grok\animales\`.

## Qué hay

| Ruta | Qué es |
|---|---|
| `animales/animal_<nombre>.png` | Tres vistas en una imagen de 2700×900: frente, lado y 3/4. Fondo magenta puro `#FF00FF`, sin sombras y sin texto. |
| `animales/animal_<nombre>.txt` | La lista de bloques, una línea por pieza (formato abajo). |
| `animales/animal_<nombre>.json` | Lo mismo en JSON, más pivotes, medidas y `zona`. Los que vuelan o nadan llevan además `hoverHeight` o `swimDepth`. |
| `roblox/AnimalesData.lua` | ModuleScript con las 62 especies. |
| `roblox/ConstruirAnimal.lua` | Ejemplo que crea los Parts y los suelda a un pivote por grupo, unido con Motor6D. Incluye un `reposo` suave. |
| `roblox/PruebaAnimales.server.lua` | Script de prueba que pone todos los animales en filas, una por zona. |
| `hoja_contacto_lote1.png` | Los montables y la granja a la misma escala, junto a un avatar de 5 studs. |
| `hoja_contacto_<zona>.png` | Una hoja por zona: `bambu`, `selva`, `oeste`, `desierto`, `sabana`, `nieve` y `otono`. Dentro de cada hoja todo va a la misma escala, con el avatar de 5 studs. |
| `medidas_lote1.txt`, `medidas_lote2.txt` | Bloques, altura del lomo y tamaño total de cada especie. |
| `_gen/` | El generador: `especies.py` (lote 1), `especies2.py` (lote 2), `voxel.py` (núcleo y comprobaciones), `render_blender.py`, `hacer.py` y `medidas.py`. |

**Una sola fuente.** Cada animal se define una sola vez en `_gen/especies*.py`. El `.txt`, el `.json`, `AnimalesData.lua` y los renders salen de esos mismos números, así que la imagen y los datos nunca pueden contradecirse.

## Formato del .txt

```
part | size X,Y,Z | center X,Y,Z | rotation X,Y,Z degrees | color #hex | material | moves with
...
back height = <studs>
total size = X,Y,Z
```

Ejemplo: `cuerpo | 1.6,1.55,3 | 0,2.27,0.523 | 0,0,0 | #8C5E40 | Fabric | body`

- **Unidades:** studs.
- **Materiales:** solo `Plastic`, `Fabric`, `Leather`, `Metal` y `Wood`.
  - El pelo y la lana de los mamíferos van en `Fabric`, como pide el encargo.
  - Pezuñas, cuernos, picos, escamas, plumas y caparazones van en `Plastic`.
  - Las sillas van en `Leather` y `Fabric`, y los estribos en `Metal`.
  - La rodadora va entera en `Wood`.
- **`moves with`:** solo `body`, `head`, `tail`, `leg1`..`leg4`, `ear`, `wing` y `jaw`.
  - `leg1` es la delantera izquierda y `leg2` la delantera derecha.
  - `leg3` es la trasera izquierda y `leg4` la trasera derecha.
- **`back height`:**
  - En los montables es la altura del lomo plano donde va la silla. En el camello es la parte de arriba de la giba.
  - En los demás es la parte de arriba del bloque `cuerpo`. Si no hay `cuerpo`, como en la rodadora, es lo más alto del grupo `body`.
- **`total size`:** la caja que envuelve todo el animal, contando las rotaciones.

## Ejes y rotación

- Son los ejes de Roblox:
  - **X** va a la derecha y **Y** hacia arriba.
  - **El animal mira a -Z**, así que su derecha es +X.
- Las piezas `_izq` están en -X y las `_der` en +X.
- El suelo está en **Y = 0**. Los animales están centrados en **X = 0, Z = 0** y son simétricos respecto a X = 0.
- La rotación se da en grados para `CFrame.Angles(math.rad(rx), math.rad(ry), math.rad(rz))`, que es el orden de Roblox (R = Rx·Ry·Rz).
- La CFrame de cada pieza es `origen * CFrame.new(center) * CFrame.Angles(...)`.
- Una pieza centrada en X = 0 solo gira en X, para no romper la simetría.
- Signos útiles:
  - En una pieza larga en Z, un `rx` positivo baja su extremo de atrás. Por eso las colas caídas llevan `rx` > 0.
  - En una pieza larga en Y, un `rx` positivo echa su parte de arriba hacia atrás.

## Casos especiales (lote 2)

| Especie | Cómo está resuelta |
|---|---|
| **Aves** (grulla, tucán, loro, buitre, correcaminos, avestruz) | Dos patas, `leg1` y `leg2`. Las alas van en `wing`. |
| **Pingüino** | Solo los pies, en `leg1` y `leg2`. Las aletas van en `wing`. |
| **Suricata** | Está de pie. Las piernas van en `leg1` y `leg2`, y los bracitos en `body`. La cola llega al suelo como tercer apoyo. |
| **Ardilla** | Sentada con una bellota. Las ancas y los pies van en `leg3` y `leg4`. Los bracitos van en `body`, porque no tocan el suelo. |
| **Mono** | A cuatro patas: los brazos van en `leg1`/`leg2` (con las manos en el suelo) y las piernas en `leg3`/`leg4`. La cola es larga y enroscada. |
| **Foca** | Las aletas delanteras van en `leg1`/`leg2` y tocan el suelo. La cadera y las aletas traseras van en `tail`. |
| **Escorpión** | Las pinzas van en `jaw` y la cola con el aguijón en `tail`. Tiene 8 patas: las 2 delanteras izquierdas en `leg1`, las 2 delanteras derechas en `leg2`, las 2 traseras izquierdas en `leg3` y las 2 traseras derechas en `leg4`. Sus ojos van en `body`. |
| **Serpiente** | Enroscada: dos anillos simétricos de segmentos en `body`, el cuello levantado y la cabeza en `head`, y la punta de la cola en `tail`. No tiene patas. La comprobación de patas no aplica, pero sí la de tocar el suelo con el anillo de abajo. |
| **Rodadora** | No es un animal: es una bola de ramas secas, toda en `Wood` y en `body`. No tiene ojos. Para que ruede, gira el modelo entero alrededor de su centro. El centro está a 0.845 studs de altura: el radio de la bola es ≈0.85. |
| **Koi** | Pez: cuerpo en `body`, cabeza en `head`, cola y aleta caudal en `tail`, y aletas pectorales en `wing`. |
| **Mariposa** | Las cuatro alas, con sus bordes y puntas, van en `wing`. Las antenas van en `head`. |
| **Crías** (pandita, osezno, osezno polar, elefantito, camellito) | Son más pequeñas que sus padres. La cabeza es proporcionalmente mayor y las patas más cortas. El osezno, el elefantito y el camellito tienen además colores algo más claros. El elefantito no tiene colmillos. |

## Altura de vuelo y de nado

Los modelos tienen su Y = 0 en lo más bajo, como todos. Donde se coloca ese Y = 0 en el juego:

| Especie | Dónde va | Dato en el JSON / Lua |
|---|---|---|
| **Mariposa** (vuela) | Su Y = 0 va a **2.5 studs sobre el suelo**. Sube y baja ±0.3 y aletea con `wing`. Si se posa en una flor, Y = 0 va sobre la flor. | `hoverHeight = 2.5` |
| **Koi** (nada) | Su Y = 0 va a **1.4 studs bajo la superficie del agua**. Así la aleta dorsal queda ≈0.2 bajo el agua y se ve desde arriba. | `swimDepth = 1.4` |
| Pato y patito (lote 1, nadan) | Su Y = 0 va a **0.45 / 0.3 studs bajo la superficie**, así que flotan con el cuerpo medio fuera. En tierra se apoyan en Y = 0. | `swimDepth` |

`PruebaAnimales` coloca la mariposa a su `hoverHeight`. El koi se deja en el suelo para verlo bien.

## Comprobaciones automáticas

`voxel.py` hace estas comprobaciones en cada especie. Si alguna falla, el generador se detiene. Las 62 especies las pasan todas.

- Tiene entre 15 y 45 bloques.
- Todos los tamaños son positivos.
- Nada queda por debajo de Y = 0 y algo toca el suelo.
  - En la mariposa, el koi, la serpiente y la rodadora, `apoyar()` deja lo más bajo exactamente en Y = 0.
- Cada grupo de pata que existe (`leg1`..`leg4`) llega a Y = 0.
  - Si una especie no tiene patas (serpiente, koi, mariposa, rodadora), no se le pide.
- Cada pieza con X ≠ 0 tiene su pareja espejo: el mismo tamaño, color y material, con X negado y rotación (rx, −ry, −rz).
- Está centrado en X.
- No hay piezas sueltas: todas se tocan, con una tolerancia de 0.03 studs.
- En los montables, el lomo está entre 2.5 y 4.5 studs.

## Medidas

<!--TABLAS-->
| Zona | Animal | Bloques | Espalda (studs) | Tamaño total X,Y,Z |
|---|---|---|---|---|
| Montables | Caballo (montable) | 29 | 3.045 | 1.94, 4.791, 5.074 |
| Montables | Mustang (montable) | 31 | 3.025 | 1.84, 5.059, 5.257 |
| Montables | Camello (montable) | 32 | 3.92 | 1.56, 4.71, 5.14 |
| Montables | Elefante (montable) | 28 | 3.65 | 2.694, 4.425, 5.083 |
| Montables | Reno (montable) | 35 | 2.75 | 1.74, 5.035, 3.967 |
| Granja | Vaca | 28 | 2.55 | 1.705, 3.31, 4.12 |
| Granja | Oveja | 18 | 2.005 | 1.78, 2.56, 2.89 |
| Granja | Cabra | 24 | 1.82 | 1.405, 3.199, 2.924 |
| Granja | Cerdo | 21 | 1.695 | 1.45, 2.019, 3.32 |
| Granja | Gallina | 17 | 1.11 | 1.04, 1.86, 1.636 |
| Granja | Pollito | 15 | 0.73 | 0.7, 1.27, 0.982 |
| Granja | Pato | 16 | 1.045 | 1.04, 1.86, 2.032 |
| Granja | Patito | 15 | 0.63 | 0.67, 1.16, 1.208 |
| Granja | Perro | 21 | 1.375 | 1.288, 2.16, 2.708 |
| Granja | Gato | 27 | 1.18 | 0.82, 2.03, 2.098 |
| Bosque de bambú | Panda | 18 | 2.22 | 1.66, 2.625, 3.62 |
| Bosque de bambú | Pandita | 18 | 1.151 | 0.94, 1.466, 2.184 |
| Bosque de bambú | Grulla | 19 | 2.34 | 0.96, 3.98, 2.686 |
| Bosque de bambú | Koi | 17 | 0.82 | 1.396, 1.19, 3.07 |
| Bosque de bambú | Ciervo | 29 | 2.425 | 1.266, 4.032, 3.289 |
| Bosque de bambú | Tanuki | 20 | 1.25 | 1.1, 1.99, 3.033 |
| Bosque de bambú | Mono | 21 | 1.45 | 0.94, 2.07, 2.38 |
| Selva | Tucán | 20 | 1.11 | 0.67, 1.53, 2.048 |
| Selva | Loro | 22 | 1.21 | 0.74, 1.69, 1.567 |
| Selva | Rana | 20 | 0.695 | 1.6, 1.03, 1.5 |
| Selva | Tortuga | 20 | 1.26 | 1.5, 1.26, 2.75 |
| Selva | Capibara | 18 | 1.425 | 1.1, 2.02, 2.85 |
| Selva | Jaguar | 32 | 1.73 | 1.03, 2.24, 4.144 |
| Selva | Mariposa | 22 | 0.15 | 1.817, 0.554, 1.54 |
| Oeste | Longhorn | 30 | 2.625 | 3.658, 3.213, 4.1 |
| Oeste | Buitre | 19 | 1.43 | 1.02, 2.16, 1.97 |
| Oeste | Coyote | 21 | 1.48 | 0.74, 2.244, 3.416 |
| Oeste | Correcaminos | 22 | 1.3 | 0.52, 2.043, 2.514 |
| Oeste | Serpiente | 25 | 0.56 | 1.896, 1.38, 2.62 |
| Oeste | Armadillo | 20 | 0.95 | 0.96, 1.0, 2.763 |
| Oeste | Rodadora | 32 | 1.69 | 1.69, 1.69, 1.69 |
| Desierto | Camellito | 23 | 1.975 | 0.95, 3.112, 2.93 |
| Desierto | Escorpión | 24 | 0.55 | 1.698, 1.449, 2.755 |
| Desierto | Lagartija | 27 | 0.44 | 1.32, 0.48, 3.3 |
| Desierto | Fénec | 20 | 1.065 | 0.57, 1.842, 2.394 |
| Desierto | Suricata | 21 | 1.395 | 0.56, 1.8, 1.21 |
| Sabana | Jirafa | 37 | 3.575 | 1.23, 7.12, 3.53 |
| Sabana | Elefantito | 24 | 1.95 | 1.763, 2.4, 3.29 |
| Sabana | Cebra | 34 | 2.65 | 1.38, 4.139, 4.18 |
| Sabana | Leona | 24 | 1.816 | 1.005, 2.411, 4.353 |
| Sabana | León | 24 | 1.989 | 1.443, 2.639, 4.77 |
| Sabana | Ñu | 31 | 2.65 | 1.448, 3.301, 3.83 |
| Sabana | Avestruz | 19 | 2.875 | 1.22, 4.65, 2.451 |
| Sabana | Rinoceronte | 26 | 2.345 | 1.68, 2.52, 4.061 |
| Nieve | Pingüino | 18 | 1.22 | 1.073, 1.7, 1.101 |
| Nieve | Oso polar | 16 | 2.486 | 1.792, 2.941, 4.382 |
| Nieve | Osezno polar | 16 | 1.214 | 0.928, 1.546, 2.474 |
| Nieve | Foca | 21 | 0.73 | 1.466, 1.39, 3.211 |
| Nieve | Zorro ártico | 19 | 1.184 | 0.672, 1.693, 2.807 |
| Nieve | Liebre | 20 | 0.975 | 1.0, 2.122, 1.53 |
| Bosque de otoño | Ardilla | 25 | 0.85 | 0.66, 1.569, 1.366 |
| Bosque de otoño | Erizo | 26 | 0.62 | 1.266, 1.2, 1.7 |
| Bosque de otoño | Oso | 16 | 2.22 | 1.6, 2.625, 3.62 |
| Bosque de otoño | Osezno | 16 | 1.151 | 0.88, 1.466, 2.184 |
| Bosque de otoño | Jabalí | 25 | 1.55 | 1.05, 1.94, 2.89 |
| Bosque de otoño | Zorro | 22 | 1.258 | 0.647, 1.887, 3.014 |
| Bosque de otoño | Conejo | 20 | 0.829 | 0.85, 1.591, 1.303 |
<!--/TABLAS-->

## Generar o rehacer

```
cd _gen
python3 hacer.py                 # lote 1
python3 hacer.py lote2           # las 47 del lote 2
python3 hacer.py panda koi ...   # solo esas especies
python3 hacer.py lote2 --hojas   # además rehace las hojas de contacto
python3 medidas.py               # medidas_*.txt y la tabla del README
```

`AnimalesData.lua` se rehace siempre con todos los `.json` que haya en `animales/`.

## Roblox (prueba rápida)

1. Crea `ReplicatedStorage/Animales/` con `AnimalesData` y `ConstruirAnimal`, los dos como ModuleScript.
2. Pon `PruebaAnimales.server.lua` en ServerScriptService.
3. `ConstruirAnimal.construir(especie, CFrame, padre)` devuelve un Model:
   - Su PrimaryPart es `Pivote_body`, anclado.
   - Lleva el atributo `BackHeight` para colocar al jinete.
