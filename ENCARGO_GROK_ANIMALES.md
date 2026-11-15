# Encargo para Grok: el nuevo diseño de los ANIMALES del lobby

(15/11/2026) El dueño: "el tema de mejorar el diseño de los animales se lo
dejamos a Grok". Este archivo es para pegárselo a Grok por partes. Cuando
Grok termine, el dueño me pasa lo que hizo y yo lo construyo en Roblox.

## Cómo usarlo

1. Pega primero en Grok el **BLOQUE 0** (la guía), en la misma
   conversación donde vayas a hacer todos los animales.
2. Después pide los animales **de uno en uno** con el **BLOQUE 1** (cambia
   solo el nombre del animal). Uno por mensaje sale mucho mejor.
3. Por cada animal, Grok debe dar **dos cosas**:
   - una **imagen** de referencia (3 vistas, fondo MAGENTA), y
   - una **ficha de bloques** (una tabla de texto con cada pieza: tamaño,
     posición y color).
4. Guarda cada imagen como `animal_<nombre>.png` y la ficha como
   `animal_<nombre>.txt` en:
   `dancing-line\assets\grok\animales\`
5. Empieza por la **prioridad** (abajo). Si un animal sale mal, pídele que
   lo repita; si dudas entre dos versiones, guarda las dos con `_a` y `_b`.

**Prioridad**: primero los que se montan (caballo, mustang, camello,
elefante, reno), luego la granja (vaca, oveja, cabra, cerdo, gallina,
pollito, pato, patito, perro, gato) y después el resto, zona por zona.

---

## BLOQUE 0: la guía (pegar primero)

```
You are the character artist for "Mixing Line", a Roblox rhythm game. Its
lobby is a camp at sunset surrounded by eight themed zones (farm, bamboo
forest, jungle, wild west, desert, savanna, snow, autumn forest) where
about 50 animal species walk around, graze, sleep, follow the player and
can be fed, brushed, milked, sheared and ridden.

We are REDESIGNING THESE ANIMALS. They are built in Roblox from simple
blocks (boxes, a few wedges), like voxel art. Your job is to design each
animal so it looks great when built from blocks.

STYLE RULES (very important):
- Voxel / blocky, clean and charming, NOT childish and NOT a cartoon with
  big rubber eyes. Think tasteful low-poly figurines.
- Calm, slightly desaturated natural colors (no neon, no candy colors).
  Each species must be instantly readable by its SILHOUETTE.
- Few pieces: 15 to 45 blocks per animal. Every block must earn its place.
- Eyes: small and simple (a dark block with a tiny light block for the
  shine). Same eye style for every species.
- Keep proportions believable but slightly stylised (heads a bit bigger,
  legs a bit shorter).
- Original designs only: do not copy any existing game's animals.

SIZE AND AXES (so I can build them exactly):
- Unit = "stud". A Roblox avatar is about 5 studs tall.
- Ground is Y = 0. The animal stands centered on X = 0, Z = 0.
- The animal faces -Z: head towards negative Z, tail towards positive Z.
  It is symmetric left/right around X = 0.
- Rideable animals (horse, mustang, camel, elephant, reindeer) must have a
  flat back where a seated avatar fits, and their back height must be
  between 2.5 and 4.5 studs. Include a simple saddle.

FOR EACH ANIMAL YOU GIVE ME TWO THINGS:

1) AN IMAGE: a clean reference sheet of the blocky 3D animal in three views
   side by side (front, side, 3/4 view), soft studio light, on a FLAT PURE
   MAGENTA background (#FF00FF), no shadows on the background, no text.

2) A BLOCK SHEET as plain text, one line per block, in this exact format:
   part | size X,Y,Z | center X,Y,Z | rotation X,Y,Z degrees | color #hex | material | moves with
   Where "moves with" is one of: body, head, tail, leg1, leg2, leg3, leg4,
   ear, wing, jaw (so I can animate it). Materials: Plastic, Fabric (for
   fur and wool), Leather, Metal, Wood. Example lines:
   torso | 1.6,1.8,4.0 | 0,3.3,0 | 0,0,0 | #96623C | Fabric | body
   head | 1.05,1.1,1.8 | 0,5.0,-2.6 | 30,0,0 | #96623C | Fabric | head
   front left leg | 0.4,2.4,0.4 | 0.5,1.2,-1.3 | 0,0,0 | #84543A | Fabric | leg1

   At the end add one line:  back height = <studs>   (where a rider sits)
   and one line:  total size = <X>,<Y>,<Z>

Reply with the image and the block sheet for ONE animal per message.
```

---

## BLOQUE 1: pedir un animal (cambiar solo el nombre)

```
Design the animal: CABALLO (horse). It lives in the farm zone. Give me the
image (3 views, magenta background) and the block sheet in the exact
format. Keep the style rules.
```

---

## La lista de animales (52)

Pon cada nombre en el BLOQUE 1. Entre paréntesis, el nombre en inglés para
Grok, y lo que hace en el juego (para que su diseño lo permita).

**Se montan** (lomo plano, montura):
- caballo (horse) · mustang (wild mustang, west) · camello (camel, desert)
  · elefante (elephant, savanna) · reno (reindeer, snow)

**Granja**:
- vaca (cow: se ordeña) · oveja (sheep: se esquila, lana gruesa) · cabra
  (goat) · cerdo (pig) · gallina (hen: pone huevos) · pollito (chick) · pato
  (duck: nada) · patito (duckling) · perro (dog: trae el palo) · gato (cat)

**Bosque de bambú**: panda · pandita (panda cub) · grulla (crane) · koi
(koi fish, nada) · ciervo (deer) · tanuki · mono (monkey)

**Selva**: tucan (toucan) · loro (parrot) · rana (frog) · tortuga (turtle)
· capibara (capybara) · jaguar · mariposa (butterfly, vuela)

**Oeste**: longhorn (longhorn cattle) · buitre (vulture) · coyote ·
correcaminos (roadrunner) · serpiente (snake) · armadillo · rodadora
(tumbleweed: no es un animal, es una bola de ramas que rueda)

**Desierto**: camellito (camel calf) · escorpion (scorpion) · lagartija
(lizard) · fenec (fennec fox) · suricata (meerkat)

**Sabana**: jirafa (giraffe) · elefantito (elephant calf) · cebra (zebra)
· leona (lioness) · leon (lion) · nu (wildebeest) · avestruz (ostrich) ·
rinoceronte (rhino)

**Nieve**: pinguino (penguin) · osopolar (polar bear) · oseznopolar (polar
bear cub) · foca (seal) · zorroartico (arctic fox) · liebre (snow hare)

**Bosque de otoño**: ardilla (squirrel) · erizo (hedgehog) · oso (brown
bear) · osezno (bear cub) · jabali (wild boar) · zorro (red fox) · conejo
(rabbit)

(El "noob" de las zonas no se rediseña: es el modelo del dueño.)

---

## Lo que haré yo cuando me lo pases

- Leer cada ficha y construir el animal pieza a pieza en `LobbyFauna.luau`
  (el mismo sistema de ahora: cada pieza se mueve con su parte para que
  ande, mire, mueva la cola y las orejas).
- Comparar con su imagen en Studio y ajustar.
- Mantener lo que ya funciona: lo que hace cada animal (comer, montar,
  ordeñar...), los eventos y que los demás jugadores vean lo que montas.
