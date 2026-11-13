# Pedido del dueño para el futuro (13/11/2026)

Guardado tal cual lo escribió el dueño, para trabajarlo **después** de
terminar el plan actual (pruebas con Play y fase 9 del editor). Cuando se
retome: leerlo entero, hacer el ESTUDIO que pide (economía y progresión),
corregir/añadir al plan y armar un plan de trabajo por fases en un archivo
propio (`PLAN_HISTORIA_Y_ECONOMIA.md`), ordenando los pendientes actuales
junto a estos.

---

Terminar plan de trabajo

Implementar consumible (checkpoints/corazones) comprables en packs, individual, con moneda del juego o robux

Crear una economía dentro del juego basándose en como se gastan las notas (moneda) y el valor de cada cosa. Es decir, se gasta en corazones (qué son algo más caros) para que el jugador tenga un proceso no tan acelerado al conseguir cosméticos del juego.

Algunas fases a futuro requerirán pasarse x nivel de forma perfecta para jugar ese nivel libremente, o, para jugarlo antes de todo, consumira el otro recurso llamado cubos, para jugar niveles no desbloqueados o de otros biomas no conseguidos. Estos gastandose por intento (no desbloqueando el nivel por siempre) y siendo también en precio de notas. No es obligatorio comprarlos para jugar, es para aquellos curiosos que quieren desbloquear niveles más avanzados.

Con esto la idea es generar un proceso de juego tipo historia donde vas recorriendo diferentes mundos donde cada mundo tiene sus tipos de niveles. Lo ideal es que el jugador siempre pueda jugar los niveles que ya tiene sin tener vidas solo por jugar, puede jugar un nivel cuantas veces quiera, ya es diferente usar un checkpoint para revivir o un cubo para un nivel de otro mundo.

También la opción de la guía en los niveles costará notas, no tan caro pero si algo pocamente notable.

También la idea es que ningún jugador naturalmente se quede sin recursos porque abandona el juego porque no puede jugar, solo pasaría para aquellos que hacen compras muy grandes o corren el riesgo, la idea no es castigar al jugador normal/casual. Debe haber una curva de aprendizaje y de progresión. Harás un estudio sobre eso para corregirme o añadir cosas al plan.

Otra cosa es generar una historia en el juego: la línea recorre y sobrevive por un motivo, las skins y eso hacen parte de la historia, todo tiene lore y debe ser cinematográfico:

Debe haber cinemática al ingresar por primera vez al juego, haciendo un tutorial donde te explican cada cosa de la historia y además te dicen como es el lobby y que hace cada cosa, todo bien detallado. Crear personajes y demás que tenga sentido con la historia del juego.

Las zonas de los biomas se irán desbloqueando poco a poco a medida que se complete la historia, ya que la idea a futuro es qje cada bioma tenga sus portales y sus niveles ocultos y demás lore.

La idea es que a futuro manejemos la historia por capítulos y demás. Hay que dejar un plan de trabajo muy fuerte para nunca perder el hilo

-------

El modo editor debe quedar bien pulido al igusl qué la interfaz de niveles, perfil, etc. La isla de previsualizacionude cada nivel no debe ser una captura literal del Gameplay, sino una isla ilustrativa del arte y concepto del nivel, es como la portada de un videojuego, para que me entiendas.

--------------

La zona del lobby sirve actualmente para el juego que tenemos, y siento que podría mantenerse:

So agregamos un modo "historia" sería claramente mediante un proceso que ocurrirá en el servidor del usuario, similar a como trabajan los animales de las zonas de los biomas, donde cada jugadores ve sus propios animales e interactua con ellos (me di cuenta que cuando etas en la de una vaca, un jugador te ve montando en el aire) entinces podríamos manejar personajes o sucesos de historia en el mopa de forma local en cada usuario.

El punto fundamental de todo esto es que podamos asegurar un equilibrio en estos aspectos:
El uso debido de todas las moneda o consumibles:
Corazones (checkpoints)
Cubos
Notas

Esto involucra todas las formas de obtener y de gastar estos productos (los robux no entran porque rompen la regla al ser conseguidos con dinero real y da ventaja en progreso (fast) y cosméticos.

Hablar de esto incluye no inutilizar ni explotar la generación o uso de estos recursos, quiere decir mantener una inflación moderada:
Los mini juegos que dan notas deben ser funcionales, no tan rotos ni tan inútiles, y que incentiven el carácter social del juego, por eso deben estar equilibrados tanto en generación de notas y que funcionen en planos como records entre amigos, vs casuales, etc.

Otro tema fundamental es que sigas trs ajando mediante el plan que tenemos de aprendizaje de creación de niveles y ir trabajando ambos de la mano para conseguir mínimo 3 niveles bien hechos para hacer la primera publicación del juego

El modo editor debe estar bien completo con el plan que tuviste para que este a la orden de cualquier usuario desde el inicio del juego, ya qye este puede ser el plus donde los propios jugadores más dedicados pueden servir de ayuda al desarrollo del juego o popularidad de este, al encontrar errores o buenas prácticas para aprender hadta de ellos mismos con el modo editor, como pasa en Geometry Dash o diferentes juegos de libre creación qué hacen obras increíbles.Teniendo en cuenta lo anterior es un plan severamente largo y pesado, es importante organizar los pendientes actuales entre todos estos nuevos para generar un flujo de trabajo y revisiones óptimas sin colapsarnos.

Eso requiere que, desde el inicio el plan no esté predispuesto a ser reemplazable o mejorable ¿Qué quiere decir esto?
Cómo cusndo haces diseños de UI o de animales 3D, se cumple con la tarea pero el primer intento es bastante mediocre y requiere de varios prompts adicionales para cumplir con el apartado de diseño. Si podemos acatar prompts desde el inicio con el nivel de calidad esperado desde siempre, podremos ahorrar tiempo y agilizar el flujo de trabajo que tenemosCómo tal, es dentro de todas las características del plan hacer qué sea un juego completo (hasta donde cabe al ser algo indie) a nivel de diseño y gameplay, algo llamativo, con tutorial completo pero no sofocante y fácil de entender para la mayoría del público, al final el juego pir el momento se limita a un GA. Gameplay de un botón.

A futuro me gustaría añadir herramientas en el editor que te permita variar el modo de juego sin salir de la mecanica principal, es decir, que no se transforme en otro juego. Como por ejemplo, manejar dos líneas al mismo tiempo y que sean un espejo de la otra, pero con caminos distintos para estar pendientes en ambas. Y otros modos que podrías ayudarme a pensar para generar más contenido para la variedad de niveles que necesitamos, al menos esto en el apartado de gameplay.

---

## Notas de Claude al guardarlo (13/11/2026)

- Bug que menciona y hay que mirar: **cuando montas una vaca en las zonas,
  los demás jugadores te ven montando en el aire** (los animales son
  locales de cada jugador, pero tu personaje sí se replica).
- Su regla de calidad: "acatar desde el inicio el nivel de calidad
  esperado" (nada de primer intento mediocre en UI ni modelos 3D).
- Meta de publicación: mínimo **3 niveles bien hechos**.
