# Plan: el editor de Mixing Line, a nivel profesional

Pedido del dueño (12-13/11/2026): "mejora absolutamente todo, nivel
profesional tipo GD o MC, investiga herramientas profesionales reales para
que el nuestro sea increíble; luego mejora la academia del editor y la
actualizas". Antes: "UI, colores y composición, completo, profesional y
agradable de usar" y "mejora las funciones, botones, funcionalidad, crea
cosas nuevas, tienes libertad".

## Qué se aprende de las herramientas de verdad

- **Geometry Dash 2.2** (guía oficial de RobTop y notas del 2.2): todo gira
  alrededor de los GRUPOS (un número que une piezas) y de los TRIGGERS que
  los mueven; fotogramas clave para animar grupos; enlaces de eventos
  (al aterrizar, al saltar); capas que se BLOQUEAN; colores con código
  hex; panel "Edit Group" con todo lo de la pieza en un sitio.
- **Minecraft / WorldEdit**: trabajar sobre una REGIÓN elegida con órdenes
  rápidas: apilar (`//stack`), reemplazar con máscara (`//replace`),
  pinceles (suavizar, dispersar), y las estructuras guardadas para pegarlas
  (schematics).
- **Super Mario Maker 2**: lo más valorado es lo ACCESIBLE: se entiende sin
  leer, funciona con el dedo, probar al instante desde cualquier punto.
- **Blender / Roblox Studio / Unity**: buscador de órdenes (F3), un
  ESQUEMA de todo lo que hay (outliner / explorer / hierarchy), un
  INSPECTOR de propiedades con campos que se arrastran, imanes (snap) y
  menú circular con clic derecho.

## Por fases

1. **HECHA (12/11): la piel y lo básico.** Piel del taller (carbón y
   latón), paneles/botones/cajas más finos, cabeceras de sección, marca
   EDITOR, Probar en verde, estado en pastilla, **buscador de acciones**
   (Ctrl+K, ⌘) y **aviso de cambios sin guardar**.
2. **El ESQUEMA del nivel** (como el explorer de Studio): todo lo que hay,
   agrupado (inicio y meta, suelo, sólidos, triggers, decorado, marcadores,
   por grupo y por capa), con buscador, ojo (ocultar en el editor) y
   candado (que no se elija sin querer), y elegir desde la lista.
3. **El INSPECTOR** (como el "Edit Group" de GD y el Properties de
   Studio): posición, tamaño y giro de lo elegido en campos que se
   arrastran, color con código hex y los colores ya usados en el nivel,
   material, sólido/suelo, grupo; con valores mezclados si hay varias.
4. **Herramientas de región** (WorldEdit): REEMPLAZAR (una pieza o un
   color por otro, en lo elegido o en todo el nivel), APILAR con
   desplazamiento libre, RELLENAR un área, PINCEL DE DECORADO (dispersa
   piezas al pintar, con densidad y giro al azar fijo) y guardar lo elegido
   como pieza propia.
5. **La línea de tiempo profesional**: la onda de la canción, zoom, los
   fotogramas clave de cada pieza a la vista, bucle de un tramo,
   marcadores con nombre.
6. **Probar mejor**: ver tus toques y los huecos entre ellos (un MAPA DE
   DIFICULTAD sobre la línea de tiempo), el fantasma de tu mejor prueba.
7. **Comodidad**: menú circular con clic derecho (lo de siempre a un
   gesto), barra de favoritos y recientes, historial de deshacer visible.
8. **La Academia del editor actualizada** (`EditorTutor.luau`, el Profe
   Noob, y la guía `Tour.luau`): capítulos nuevos para el buscador, el
   esquema, el inspector, las herramientas de región y la línea de tiempo,
   con sus dibujos.

Cada fase: se mira en Studio (modo edición, sin Play), pruebas, README y
commit; y se apunta lo que diga el dueño.

Fuentes: [Guía del editor de RobTop](https://www.robtopgames.com/files/GDEditor.pdf),
[wiki de GD (2.2)](https://geometry-dash.fandom.com/wiki/File:Update2.2MapPreview05.jpg),
[órdenes de WorldEdit](https://wiki.retromc.org/WorldEdit_commands),
[WorldEdit útil (BTE)](https://bte.readthedocs.io/en/latest/archive/old/worldedit/),
[Mario Maker 2, cambios de UX](https://mynintendonews.com/2019/06/12/super-mario-maker-2s-course-maker-has-simple-ux-changes-to-make-it-easier-for-creators/),
[reseña de Mario Maker 2](https://www.usgamer.net/articles/super-mario-maker-2-review).

9. **El MENÚ PRINCIPAL rediseñado** (pedido el 13/11: "mejora brutalmente y rediseña el menú donde sale perfil, niveles y eso; algo llamativo, bonito y bien trabajado"), después de la Academia.
   **PRIMERA TANDA HECHA (13/11, vista con Play):** `MenuArt.luau` + paleta de nogal y latón en `UI.paletteFor` (ver README, "Fase 9"). Hecha también la tienda Premium (vitrina de latón). Falta: la pestaña Editor del menú con más arte, la isla de vista previa como portada ilustrada (pedido futuro) y que el dueño lo vea.
