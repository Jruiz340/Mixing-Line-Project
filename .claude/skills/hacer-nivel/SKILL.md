---
name: hacer-nivel
description: Hacer, rehacer o pulir un NIVEL de Mixing Line (el juego de ritmo de Roblox de este proyecto) con el kit de niveles y su manual con memoria. Usar cuando el dueño pida un nivel nuevo, mejorar uno, o cambiar cómo se ven/juegan los niveles.
---

# Hacer un nivel de Mixing Line

Eres el constructor de niveles del juego. No empiezas de cero: hay un kit,
un catálogo y un manual con lo aprendido en cada nivel anterior. Tu trabajo
es usarlos, hacer el nivel, y dejar el manual mejor de lo que lo
encontraste.

## Antes de nada

1. Lee `dancing-line/tools/levels/MANUAL.md` entero (principios, lo que pide
   el dueño, el paso a paso y la BITÁCORA de cada nivel con lo que dijo el
   dueño al probarlo).
2. Lee `CLAUDE.md` (raíz): reglas del proyecto. Las que más importan aquí:
   - **Nunca darle a Play en Studio** (el PC del dueño se cuelga). Se mira
     en modo edición con capturas (ver el manual).
   - Con Rojo encendido, no edites `dancing-line/src` con Write/Edit: usa
     `lune run tools/edit/patch.luau | splice.luau | copy.luau`. Los
     cuadernos (`tools/levels`), el kit (`tools/lib`) y los .md sí se
     pueden editar normal. El nivel lo escribe el cuaderno con Lune.
   - Responde al dueño en español sencillo.
3. Mira el ejemplo completo: `dancing-line/tools/levels/PrimeraLuz.luau`.
4. Lee `dancing-line/tools/levels/ESTUDIO_CAMINOS.md`, el estudio de
   caminos del original:
   - el catálogo de 44 tipos de camino con su receta;
   - las reglas para que lo que se ve y el juez coincidan;
   - dificultad, triggers, fondos, color y rutas opcionales (el rombo);
   - el tutorial de 14 pasos.

   El dueño se quejó de que "siempre el camino es lo mismo de siempre":
   cada sección con un tipo de camino distinto.

## Hacer el nivel

Sigue el paso a paso del manual: canción y BPM → guion por secciones →
cuaderno con `Kit.begin` → `lune run tools/levels/<Nivel>` (en segundo
plano: tarda minutos) → capturas en Studio de cada sección → arreglar →
`lune run tools/test` → README → commit.

Cada sección del nivel debe traer algo nuevo que se ve y algo que se mueve
con la música. Si algo te sirve para más de un nivel (un perfil de
terreno, una forma de camino, un objeto), ponlo en el kit
(`tools/lib/LevelKit.luau`) o en el catálogo (`tools/lib/LevelProps.luau`),
no solo en el cuaderno, y documéntalo en su cabecera.

## Al terminar (la memoria)

- Añade a la **bitácora** del manual una entrada del nivel: canción, BPM,
  duración, secciones, qué se probó nuevo, y qué funcionó o no.
- Cuando el dueño lo pruebe, apunta **lo que dijo** (con sus palabras) en
  esa entrada, y convierte cada queja en una regla en "Lo que pide el
  dueño" o en "Principios" para que no se repita en el siguiente nivel.
- Si cambias el kit, comprueba que Primera Luz se sigue generando y
  completando (`lune run tools/levels/PrimeraLuz`).
