# Dancing Line (Roblox)

Juego rítmico: una línea avanza sola y el jugador toca para girar 90 grados
en el momento exacto de la canción.

## La regla que sostiene el proyecto

**Los archivos de esta carpeta son la única fuente de verdad.**

Con Rojo conectado, lo que está en disco se copia a Studio. Si editas un
script dentro de Studio, Rojo lo va a sobrescribir y vas a perder el cambio.
Studio queda solo para dos cosas: ver el juego y jugarlo.

## Montaje

Necesitas tres piezas instaladas en el computador:

1. **git** — el historial del proyecto.
2. **Rojo** — sincroniza estos archivos con Studio. La forma más simple es la
   extensión *Rojo — Roblox Studio Sync* en VS Code, que ya trae el binario.
   También hace falta el **plugin de Rojo dentro de Studio**, que se instala
   desde la propia extensión o desde la librería de Roblox.
3. **Claude Code** — ya lo tienes.

Una vez instalado:

```bash
cd dancing-line
git init
git add .
git commit -m "Prototipo inicial: nucleo ritmico funcionando"
rojo serve
```

Luego, en Studio: abre el plugin de Rojo y dale **Connect**. Debe decir que
está conectado y los scripts aparecen solos en el árbol.

## Antes de conectar por primera vez

Studio ya tiene copias de estos scripts, creadas durante el prototipo. Rojo
va a crear las suyas y quedarían duplicadas. Borra a mano, dentro de Studio,
estas cuatro cosas antes de conectar:

- `ReplicatedStorage > DancingLine` (la carpeta completa)
- `ServerScriptService > GameSetup`
- `StarterPlayer > StarterPlayerScripts > LineClient`

Después de conectar vuelven a aparecer, esta vez gestionadas por Rojo.

## Estructura

```
src/
  ReplicatedStorage/DancingLine/
    Config.luau        Ajustes GLOBALES del juego: sensacion, look, diagnostico.
    Run.luau           LA SIMULACION: la linea avanza, gira, cae, choca y gana a
                       pasos fijos. La corren igual el juego, el editor y el servidor.
    World.luau         El mundo de un nivel para Run (World.forRun), sacado de sus piezas.
    Stage.luau         Lee las piezas: marcas del juez (inicio, meta, triggers, suelo,
                       solidos) y animaciones por atributos, claves de camara y cielo.
    Chart.luau         El registro de niveles por id, y la velocidad que sale del tempo.
    PathBuilder.luau   Lo que el juego dibuja a su manera: diamantes, coronas, cajas, guia.
    Theme.luau         Colores y luz de cada lugar.
    Scenery.luau       El vocabulario del decorado (arboles, cristales...), para el
                       catalogo del editor y la plaza.
    Decor.luau         Los diseños de decorado del catalogo.
    Lobby.luau         La plaza: islas, salas, geometria (servidor) y vida (cliente).
    GameCamera.luau    La camara del juego: base, claves y encuadre (juego y editor).
    LevelData.luau     Niveles del EDITOR como datos: formato, validacion, datos->Model.
    Review.luau        El Revisor: lo que esta mal en un nivel, con los ojos del juez.
    EditorAccess.luau  Quien usa el editor, quien marca oficial y los topes de un jugador.
    Groups.luau        Los grupos de una pieza (hasta 10): formato y consultas.
    Skins.luau         Los diseños (linea, estela, adorno, avatar), la cartera de notas.
    Achievements.luau, Daily.luau, ShareCode.luau
                       Logros, cofre y desafio diario, codigos para compartir.
    Levels/
      Tutorial.luau    El unico nivel del juego por ahora (piezas; los demas, con el editor).
  ReplicatedFirst/
    Loading.client.luau       Pantalla de carga propia. Autonoma: corre antes que todo.
  ServerScriptService/
    GameSetup.server.luau         Sin avatar, y el look visual (luz, niebla, bloom).
    LobbyService.server.luau      Arma la plaza, el avatar segun donde estes, las estatuas.
    EditorService.server.luau     Niveles del editor: guardar/listar/cargar/borrar, oficiales,
                                  compartir por codigo.
    EditorStore.luau              Los datos de los niveles del editor (DataStore + cache);
                                  marca un nivel verificado (con su duracion y su solucion).
    ProgressService.server.luau   Progreso, notas, juez de corridas (Run.judge) y fantasmas.
    Tests/                        Pruebas automaticas (ver "Pruebas").
  StarterPlayer/StarterPlayerScripts/
    LineClient.client.luau   El juego: menu, plaza, partida (con Run), HUD, resultados.
    EditorHome.luau          Pestana Editor del inicio (solo cuentas de Config.editors).
    SkinShop.luau            La tienda: diseños, vista previa, el anuncio del avatar (Robux).
    LineLook.luau            Lo que se ve encima de la linea: estela, adorno y tu avatar.
    Calibrate.luau, UI.luau
    Editor/                  El editor 3D (estilo Geometry Dash), en partes:
      init.luau              abrir y cerrar; da el estado S a cada parte
      Common.luau            medidas de la interfaz, aviso de errores, utilidades
      Catalog.luau           piezas, marcadores, materiales, animaciones con su nombre
      Workshop.luau          el taller: lienzo infinito, su luz y su clima
      Scene.luau             el nivel (tema, duracion), etiquetas de marcadores, rejilla
      Timeline.luau          cursor de la cancion, por donde paso la linea, camara del juego
      FreeCamera.luau        camara libre y raycast del mouse
      Selection.luau         objetos, pivotes y seleccion
      History.luau           deshacer / rehacer
      Actions.luau           colocar, transformar, pintar, animar, copiar, guardar
      Arrange.luau           repetir, alinear, repartir, reflejar, elegir, a la linea
      Gizmo.luau             mover, girar y cambiar el tamano con el raton
      Rhythm.luau            pestana Ritmo: cancion, tempo, marcas de golpe, metronomo
      Layers.luau            capas de la sesion: ocultar, aislar, bloquear
      Channels.luau          canales de color
      Motion.luau            grabar fotogramas clave (posar y guardar)
      Playtest.luau          probar dentro del editor (P), con Run
      Touch.luau             gestos de la pantalla tactil
      Tour.luau, Help.luau   la guia paso a paso y el texto de la ayuda (boton ?)
      Thumbs.luau            miniaturas 3D de las fichas del catalogo
      Interface.luau         la interfaz (buildUI)
      Input.luau             el frame, el teclado y el raton
tools/test.luau              Corre las mismas pruebas fuera de Studio (con Lune).
tools/compile.luau           Comprueba que todo compila (y el limite de 200 locales).
```

## Pruebas

La simulación (`Run`), el mundo que la alimenta (`World.forRun`,
`Stage.judge`), el formato de los niveles (`LevelData`), el Revisor y las
herramientas del editor tienen pruebas automáticas en
`src/ServerScriptService/Tests/`.

- **En Studio**: con `Config.runTests = true` corren solas al darle a Play y
  dejan una línea en la ventana **Salida**: `[Pruebas] N/N bien` o, en
  amarillo, la lista de lo que falla. Nunca corren en el juego publicado.
- **Fuera de Studio** (en la nube, o antes de abrir Studio): con
  [Lune](https://lune-org.github.io/docs) instalado, desde `dancing-line/`:

  ```bash
  lune run tools/test
  ```

  Rojo construye el place y Lune ejecuta los mismos módulos. Lune imita
  Roblox pero no del todo (ver la cabecera de `tools/test.luau`): en las
  pruebas, `part.CFrame.Position` en vez de `part.Position`, y nunca
  depender de los números exactos de un `Random` con semilla.

- **Que todo compile**, también sin Studio y sin `luau-lsp`:

  ```bash
  lune run tools/compile
  ```

  No ejecuta nada: le pide a Luau que compile todos los archivos. Saca los
  errores que no se ven leyendo y, sobre todo, el límite de 200 variables
  locales por función del que habla el apartado siguiente.

Una prueba nueva es un archivo `Algo.spec.luau` en esa carpeta (ver
`Spec.luau`). Cada nivel del juego tiene la suya automática (`World.spec`):
su solución tiene que llegar a la META.

Una limitación de Luau que ya nos mordió: **máximo 200 variables locales
por ámbito**. `LineClient` es un archivo largo y se pasó ("Out of local
registers", pantalla negra en Play sin más aviso en pantalla). Por eso los
elementos que van juntos se agrupan en tablas (`hud`, `results`, `play`,
`gems`, `sfx`, `home`). Si vuelve a pasar, el síntoma es ese error en la ventana
**Salida** de Studio, y la cura es agrupar o partir el archivo en módulos.

## Las dos decisiones técnicas que no hay que romper

**Un nivel son piezas, y el juez es una simulación.** Lo que el autor
construye (suelo, sólidos, INICIO, META, triggers) es todo el nivel; `Run`
lo recorre a pasos fijos con los toques del jugador. El juego, el "probar
aquí" del editor y el servidor corren la misma simulación con el mismo mundo,
así que no pueden discrepar (ver "EL MODELO NUEVO").

**La música es el reloj maestro.** El segundo de la partida sale de la
canción, nunca de acumular delta time por frame; la simulación avanza hasta
ese segundo en pasos enteros (`Run.advance`). Acumular por frame desincroniza
unos milisegundos por segundo y al minuto la línea ya no coincide con la
música. Si algún día alguien "optimiza" esto moviendo la línea con
`deltaTime`, el juego se rompe de una forma difícil de diagnosticar.

## EL MODELO NUEVO (decidido el 04/10/2026, después de probarlo de verdad)

**Leer esto antes que nada de lo que viene debajo.** El dueño probó el juego
a fondo el fin de semana y la conclusión fue tirar el modelo, no seguir
parcheándolo. Todo lo que se cuenta más abajo sobre `turns`, `spins`,
`World.check`, la pestaña Camino, el Mapa libre, los Cruces, la parte de Ritmo
que marcaba giros y el plugin de Studio **ya no existe**: queda escrito porque
explica por qué se llegó aquí, no porque sea lo vigente.

### Qué se tiró y por qué

Un nivel era **una lista de segundos de giro**, y el lado de tu giro número N
salía de N. Eso ataba al jugador a ejecutar un guion: si te desviabas, los
giros siguientes iban a donde el autor había escrito para otras esquinas y te
morías. Tres sesiones de parches (lados a medida, el lado según el suelo, ver
los cruces, la línea con altura) arreglaron síntomas y dejaron el diagnóstico
claro: **el problema era el modelo**. Palabras del dueño: *"en vez de matarnos
con mierdas complicadas lo haremos así de sencillo"*.

### Qué es un nivel ahora

Un sitio donde empiezas, un sitio donde acabas, suelo, y cosas que te empujan.
No hay camino. **Todo lo coloca el autor; nada se genera solo** (ni diamantes,
ni coronas, ni checkpoints, ni el inicio, ni la meta).

- **Marca de INICIO** (con una flecha en el editor: la línea sale hacia su
  cara frontal) y **marca de META**, donde el autor quiera. Pisar la meta es
  ganar (en el aire se pasa por encima).
- **Tocar gira 90°, alternando lado.** Alternar es lo que hace que la línea
  vaya y venga entre dos direcciones perpendiculares, que es exactamente el
  original. En el aire, tocar no hace nada.
- **GIRO**: no gira solo, **decide el lado del toque**. Hay dos: el de
  TOQUE (una caja: si el jugador toca con la línea dentro, gira hacia el
  lado del giro) y el de MOMENTO (un tramo de la canción: si toca entre su
  segundo y su segundo + duración, gira hacia ese lado). Fuera de ellos el
  toque alterna como siempre, y después de uno la alternancia sigue desde
  él. Puede repetir lado, así que dos seguidos dan media vuelta. (Corregido
  el 05/10/2026: la primera versión giraba sola al pisarla, y no era eso.)
- **VELOCIDAD**: uno de toque (al pisarlo) y uno de momento (un segundo de
  la canción, esté donde esté la línea).
- **Sin suelo no se muere: se cae.** Con gravedad, arrastrando la velocidad
  que llevaba. Un hueco estrecho se cruza de carrerilla; una plataforma más
  baja se alcanza. Morirse es **caerse del nivel** (40 studs por debajo del
  suelo más bajo) o chocar con un sólido.
- **El impulso** lanza hacia arriba (`Rise`, cuánto sube) y desde ahí la línea
  es una piedra. Se para en lo primero que encuentra.
- **El peso es siempre el mismo** (`Run.GRAVITY`), a propósito: lo que hace
  que un juego así se pueda aprender es que la caída se sienta igual siempre,
  y que mirando un hueco sepas sin pensarlo si lo vas a cruzar.
- La canción sigue siendo el reloj (ver arriba) y la guía para construir: las
  marcas de golpe del editor dicen dónde cae la música.

### La decisión técnica que lo sostiene

El juez deja de ser una fórmula y pasa a ser una **simulación**
(`Run.luau`): pasos fijos, sin azar, y la corren igual el jugador, el "probar
aquí" del editor y el servidor. Con los mismos toques y el mismo nivel, los
tres llegan al mismo sitio.

`Run.STEP` (1/120 s) no se negocia. Si el cliente avanzara de 1/144 y el
servidor de 1/60, los dos recorrerían caminos ligeramente distintos y el juez
empezaría a mentir — o peor, acusaría a gente que jugó bien. Quien usa la
simulación acumula el tiempo real y gasta pasos enteros (`Run.advance`). Hay
dos pruebas dedicadas a esto, y son las más importantes del archivo: **los
mismos toques dan exactamente lo mismo**, y **avanzar de golpe o a trocitos da
lo mismo** (o el veredicto cambiaría según los fps del jugador).

### Estado (04/10/2026): las cuatro capas hechas — falta verlo en Studio

1. **La simulación** (`Run.luau`): avanzar, girar alternando, los triggers
   (giro, velocidad al pisar y en un segundo, impulso), caer y aterrizar, no
   atravesar plataformas finas cayendo rápido, los sólidos con altura, la
   meta, recoger, checkpoints (`Run.snapshot`/`restore`) y el determinismo.
   Marcas nuevas en `Stage.judge`: `Start`, `Finish`, `TurnHere`,
   `SpeedHere`, `SpeedWhen` y el `Rise` del impulso (llevan "Here" y "When"
   porque `Turn` y `Speed` a secas ya eran de las animaciones).
2. **El servidor juzga con la simulación** (`Run.judge` en
   `ProgressService`): repite la corrida con los toques que manda el cliente.
   Verificar guarda en el nivel lo que dura (`meta.length`) y los toques con
   que se completó (`meta.solution`). El fantasma guarda toques.
3. **El juego corre con `Run`** (`LineClient`, tabla `play`): la línea, la
   estela, la caída, los diamantes y coronas puestos a mano, Continuar desde
   el último checkpoint (con 0 diamantes y 0 coronas), la guía (flechas en los
   giros de la solución), el fantasma y la precisión al ritmo.
4. **El editor** (este último paso):
   - **Fuera**: la pestaña Camino (pintar la ruta), Mapa libre, Cruces, Zonas,
     Ayudas, Paisaje, "Vestir la ruta", y en Ritmo todo lo de marcar, mover,
     cuadrar y arrastrar giros. Borrados `Draw.luau`, `Track.luau`, el plugin
     de Studio (`plugin/`, todo él dibujaba rutas) y lo de ruta de `World`,
     `Chart` y `Scenery`.
   - **Marcadores** en el catálogo: Inicio (con flecha), Meta, Giro →
     derecha / ← izquierda, Velocidad (al pisar) y Velocidad (en el segundo).
     Cada uno lleva en el editor una **etiqueta** que dice lo que hace
     ("GIRO ↱ derecha", "VELOCIDAD 21 · en 4.50 s"...). Las etiquetas se
     refrescan solas tras cada cambio (también al deshacer).
   - **Pestaña "Marcador"** (antes "Cámara y cielo") en Editar: con un
     marcador elegido, qué hace, el lado del giro (botones), la velocidad, y
     "Ver cuándo pasa la línea". El impulso solo tiene **Sube** (`Rise`);
     dice cuánto vuela según la gravedad.
   - **Probar aquí (P)** sale siempre del INICIO; **Shift+P** sigue desde el
     último checkpoint de la prueba anterior. Lo que recorrió la línea queda
     guardado (`S.lastRun`) y de ahí salen: la posición en la línea de tiempo,
     "A la línea", la cámara del juego, la vista del jugador, las marcas de la
     pista y el salto `,` `.` entre marcas. Sobrevive a salir a probar en el
     juego y volver.
   - **Ritmo** queda para la música: canción, marcas de golpe (M o K; Supr
     quita; ajustar 0.01 s; detectar solas; cuadrar al tempo; borrar todas),
     tempo con tap, metrónomo. Dice a qué velocidad sale la línea.
   - **El Revisor** con **X arriba a la derecha** (el dueño se quedó con él
     encima sin poder cerrarlo), igual la Ayuda; **Esc** cierra lo que flote
     encima antes de soltar la selección. Revisa: sin INICIO / dos INICIOS /
     inicio sin suelo / sin META / meta en el aire (errores), giros e impulsos
     en el aire (avisos), partes, canción, verificado.
   - **Copiar un nivel** (pestaña Editor) copia sus piezas: copiar el Tutorial
     da un nivel jugable de entrada.
   - Guía (Tour) y Ayuda reescritas para el modelo nuevo.

Pruebas: 220/220 con Lune; todo compila. **Nada de esto se ha visto en
Studio todavía**: lo que hay que mirar está en `PRUEBAS_STUDIO.md`
("El modelo nuevo").

### El giro, corregido, y el giro de momento (05/10/2026)

El dueño lo probó: el giro no tiene que girar solo al pisarlo. Su caja es
una **zona de toque**: si el jugador toca con la línea dentro, el giro va
hacia el lado del marcador (y no hacia el que tocaba por la alternancia).
Faltaba además el **giro de momento**: lo mismo, pero por tiempo.

- `Run.sideFor(s)` decide el lado de cada toque: la caja de un giro de
  toque (`TurnHere`) manda; si no, el tramo de un giro de momento
  (`TurnWhen`, entre `At` y `At + Duration`, medio segundo por defecto); si
  no, la alternancia. Después del toque, la alternancia sigue desde él.
- Marcadores: "Giro de toque → / ←" (caja de 6×6, más margen que antes;
  agrandarla da más margen al jugador) y "Giro de momento → / ←" (nace en el
  segundo del cursor). Etiquetas: "GIRO ↱ derecha · toca dentro" y
  "GIRO ↱ derecha · toca de 4.50 a 5.00 s". En la pestaña Marcador, el de
  momento enseña At y "Dura".
- Pruebas: pisarlo sin tocar no gira; tocar dentro gira a su lado (y dos
  seguidos dan media vuelta); manda sobre la alternancia y ésta sigue
  después; el de momento, antes, dentro y después de su tramo; y los dos
  llegan del editor al juez.

## La tienda (05/10/2026)

Pedido del dueño: mejorar todos los diseños, hacer el de Robux ("Tu avatar
corriendo"), tenerlo todo desbloqueado en su cuenta para probar, una
interfaz mejor con **X para cerrar**, y en la plaza una casita acorde con
su tendero, que sea su propio avatar.

**Los diseños** (`Skins.luau`, ahora con cuatro partes que se llevan a la
vez: línea, estela, adorno y avatar):

- **Líneas (19)**: cada una con su material de Roblox (Hielo de verdad,
  lámina de Oro, Acero, Mármol, Lava agrietada, campo de fuerza que
  chisporrotea en Eléctrica, Fantasma, Tóxica, Galaxia y Estrellas), rayas
  por tramo (Menta, Chicle, Noche, Caramelo, Píxel, Eléctrica, Galaxia),
  reflejos y una **luz propia** en la punta para las que brillan. Nuevas:
  Chicle, Acero, Mármol, Tóxica.
- **Estelas (11)**: ahora tienen **cinta de luz** (un `Trail` plano sobre
  la línea que se desvanece) además de partículas. Nuevas: Cinta, Humo,
  Burbujas, Rayos y Arcoíris; Chispas, Nieve, Fuego y Polvo de estrellas
  llevan cinta y partículas.
- **Adornos (11)**: Cubo, Nota musical, Órbita (tres lunas), Diamante,
  Estrella, Auriculares (puestos en la cabeza), Gorro de fiesta, Alas (que
  aletean), Halo y Corona (ahora con joyas). Los "puestos" van pegados a la
  punta y miran hacia donde va; los demás flotan y giran.
- **Tu avatar corriendo** (Robux; corregido el mismo día: ahora REEMPLAZA
  la línea, ver "Tu avatar ES la línea"): tu personaje de Roblox corre encima de
  la línea con la animación de correr de siempre, y salta al ir por el
  aire. El servidor arma una copia de tu avatar al entrar
  (`DancingLine.Runners`, LobbyService); el cliente la clona y la anima
  (`LineLook`). Si no se puede cargar (Studio sin acceso a la API), corre
  un noob de bloques. Se vende con un **GamePass**: hay que crearlo en el
  Creator Hub y poner su número en `Config.avatarPassId` (en 0 dice "aún no
  está a la venta"). El servidor lo da al entrar si lo tienes y al
  comprarlo (`PromptGamePassPurchaseFinished`).
- **Lava y Estrellas** se ganaban con mundos y coronas que ya no existen;
  ahora son premio de los logros "Ritmo puro" y "Ahorrador".
- **Rareza** (solo de vista, sale del precio): Común, Rara, Épica,
  Legendaria, De logro y Premium; es el color del borde de cada ficha.
- **Tu cuenta lo tiene todo** (`Skins.isTester`: las de `Config.editors`).
  No se apunta en tu cartera: se mira cada vez, en el servidor (al ponerte
  algo) y en la tienda. Sale una pastilla "Cuenta de prueba: todo tuyo".

**Lo que se ve** vive en un módulo nuevo, `LineLook` (cliente): la estela,
el adorno y el avatar, para el juego y para la vista previa de la tienda.
En la vista previa (un ViewportFrame) Roblox no dibuja partículas ni
cintas, así que `LineLook` las imita con piezas que nacen, se mueven y se
apagan: en la tienda se ve la estela de verdad, y el avatar corre (dentro
de un `WorldModel`, que es donde funcionan las animaciones).

**La interfaz de la tienda** (`SkinShop`): **X redonda arriba a la
derecha** (y Esc, y B del mando); la vista previa enseña la combinación
entera (lo elegido más lo que llevas puesto de las otras partes), con la
rareza, el tipo y una fila "lo que llevas"; el **anuncio de Tu avatar
corriendo** con tu cara y el precio; fichas con icono, borde de rareza y
etiqueta (precio, "tuya", "✓ puesta", R$); y si te faltan notas, cuántas.

**La casita** (`Lobby`, sala "tienda"): casita de dulces rosa y nata con
tejado a dos aguas, toldo de rayas con bolitas, escaparates, estanterías
llenas de muestras de línea, mostrador con caja registradora, farolillos y
alfombra; delante, pedestales con una L de cada color. **Detrás del
mostrador atiende tu avatar** (`Config.shopkeeper`, LobbyService), con tu
nombre y "Tienda de líneas" encima, y saluda con la mano cada pocos
segundos; si el avatar no carga, atiende un noob de bloques que también
saluda. Acercarse al mostrador abre la tienda.

Pruebas: 228/228 (las del giro, del dueño con todo, de la rareza, de la
casita, y una que arma y mueve **cada** estela con **cada** adorno y el
avatar, en el juego y en la vista previa). `tools/test.luau` aprendió
`Model:ScaleTo`. Sin ver en Studio todavía.

### Tu avatar ES la línea (05/10/2026, corregido)

El dueño lo probó: "Tu avatar" no es el personaje encima de la línea, es
que el personaje **reemplace** la línea, un cambio de diseño notable. Ahora
es un diseño de LÍNEA (`avatar = true`, pestaña Especiales): los tramos de
la línea se vuelven invisibles (`Skins.apply`) y tu personaje corre en su
lugar con los pies en el suelo que pisa la línea, a tamaño normal; la
estela y el adorno siguen funcionando con él. Se quitó la cuarta parte
("runner"): quedan línea, estela y adorno.

## El lobby, un parque (05/10/2026)

Pedido del dueño: el lobby se veía desorganizado y sin estética; quería
calidad y optimización, "como una mini ciudad o un mini parque". Y que se
aprovechara la biblioteca de diseños que había dado (`Decor`), **solo con
lo que combine**, creando lo que haga falta.

Qué lo hacía desordenado (leyendo el código): islas flotantes con baldosas
en ajedrez, cada una de un color sin relación; formas de colores flotando
al azar alrededor; árboles y adornos tirados al azar (28 intentos por
mundo, 72 por el parque); pasarelas sueltas sin nada.

Ahora es un **parque musical a ras del césped**:

- **Parcelas**, no islas: cada sala es una losa lisa a ras del suelo con
  una cenefa de su color (5 partes por sala, antes decenas de baldosas).
  Las salas que no son mundo comparten un suelo claro: el color va en la
  cenefa y en lo que hay encima, así el parque combina entero.
- **Calles** con firme, bordillos y una farola nueva (4 partes) cada 16
  studs alternando de lado; en las diagonales, una banca a media calle.
- **La plaza enmarcada por setos con flores**, por fuera, con un hueco en
  cada calle; se chocan, no se atraviesan.
- **Cada mundo, ordenado y con lo suyo**: en las esquinas y el borde del
  fondo, a distancias iguales: robles, árboles de cubos y abedules en el
  bosque; setas gigantes, setas que brillan y faroles de noche en la
  Noche; estalagmitas y setas brillantes en la Cueva; cactus y pilares en
  el Desierto.
- **La avenida**: una hilera de robles alrededor de todo el pueblo, y uno
  de cada tres un cerezo rosa. Fuera, pocos árboles sueltos.
- **El lago** con un muelle nuevo de tablones, una banca al final, juncos,
  nenúfares y un barquito de vela.
- **Globos aerostáticos** en el cielo en lugar de las formas flotantes.
- **Sala de música**: bola de disco sobre la pista y un ecualizador que
  brilla detrás de la cabina.

De la biblioteca se usó solo lo que pega con un parque pastel (roble,
cerezo, abedul, árbol de cubos, seto, banca, juncos, nenúfares, barco,
globo, bola de disco, ecualizador, setas, estalagmitas, cactus, faroles de
noche); se dejaron fuera volcanes, icebergs, calabazas, muñecos de nieve,
islas flotantes y demás. La farola y el muelle son nuevos.

**Optimización**: lo que solo adorna no participa en la física ni en los
rayos (`CanQuery`/`CanTouch` apagados) y lo pequeño no echa sombra. En el
cliente se mueve menos cada frame: 3 líneas lejanas (antes 6), 12 nubes
(antes 18), 10 mariposas (antes 16) y ninguna forma flotante (antes 30).
Las piezas fijas suben de 1165 a 1746, porque hay árboles, setos y
faroles de verdad; la prueba ahora vigila que no pasen de 2200.

Sin ver en Studio (las capturas desde Studio salían en blanco: la ventana
no estaba dibujando). Lista en `PRUEBAS_STUDIO.md`, sección 000.

### El parque, segunda vuelta (05/10/2026)

El dueño: fuera las salas de los mundos; las demás bases, con el nivel de
la Tienda; fuera los letreros de madera; el parque seguía simple y sin
vida (pasto sin matices ni decoración); las montañas eran "un triángulo
gigante"; nubes grandes y variadas; mapa más pequeño (sin pasarse); y
NPCs con los avatares de los amigos de cada jugador, que paseen de forma
natural y den consejos. Dijo también que no importa que sea pesado.

Esta vez **se miró en Studio** (capturas desde el modo edición, armando
el lobby en una carpeta temporal que luego se borró), y se corrigió lo
que se vio: el templo y la casita de "mármol" de Roblox salían grises
(ahora blanco liso), el frontón y el tejado del taller no se veían de
frente (ahora el triángulo mira a la plaza), el lápiz del letrero del
Taller no se dibujaba, las manchas de césped amarillentas parecían
recortes y las lomas altas, discos con borde.

- **Sin mundos**: las cuatro salas de las esquinas, sus arcos, pedestales y
  tableros, fuera. Los niveles se juegan desde el menú; el tutorial sigue
  en el centro de la plaza, ahora bajo un arco blanco "EMPIEZA AQUÍ".
  `Lobby.WORLDS` sigue (agrupa niveles y da los colores de la línea viva).
- **Los edificios** (`kit` + `headerSign` en `Lobby.luau`, como la Tienda):
  - **Escenario**: tarima con concha y marquesina inclinada, cabina del DJ,
    torres de altavoces con aros de luz, ecualizador, notas, luces de feria
    hasta la pista, bola de disco y la pista que late.
  - **Pabellón del desafío**: templete redondo de ocho columnas con pies y
    capiteles dorados, cúpula dorada a escalones, trofeo, gema que gira
    dentro, jardineras y bancas.
  - **Taller**: cabaña con tejado a dos aguas de frente y ventanita
    redonda, chimenea, mesa de dibujo con un nivel trazado, banco de
    trabajo con herramientas, cubos, cajas y jardineras.
  - **Templo de la fama**: escalinata, diez columnas, friso con el nombre,
    frontón con remates dorados, podio numerado, tablero de récords al
    fondo y alfombra roja.
  - Ningún letrero de madera: cada edificio lleva el suyo grabado.
- **Cuatro jardines en las esquinas**, por senderos de grava con piedras:
  la **fuente** (patio, fuente de dos tazas con chorro de partículas,
  parterres, topiarios, cipreses y bancas), el **lago** (playa, muelle con
  banca, juncos, nenúfares, barco, rocas, sauces y patos que nadan), el
  **picnic** (cerezos, mantas de cuadros, cesta, mesa y luces de feria) y
  el **molino** con su campo de girasoles, cerca y pacas.
- **El césped**: franjas de corte dentro de la avenida, manchas de verdes
  parecidos (sutiles), lomas bajas, prados de flores, matas de pasto,
  arbustos, rocas y **siete arboledas** entre el pueblo y la avenida.
- **El cielo y el horizonte** (los arma cada cliente, `buildLife`): 26
  **nubes** de tres tipos (cúmulos gordos, alargadas bajas y nubecitas),
  **montañas** de la biblioteca (un anillo de cerros verdes y otro de
  picos nevados), tres **globos** que dan vueltas, tres **bandadas** de
  pájaros y los patos. Para verlas, el lobby pide niebla lejana
  (`fogStart`/`fogEnd`/`atmosphere` en `Lobby.theme`; `Theme.apply` los
  usa y los niveles siguen con su niebla de siempre).
- **Mapa más pequeño**: avenida a 175 studs (`Lobby.AVENUE_RADIUS`), campo
  hasta unos 420, montañas a 400-650.
- **Los amigos** (`LobbyNPCs`, cliente): el servidor (LobbyService) arma
  los avatares de hasta 4 amigos de cada jugador al azar y los deja en su
  `PlayerGui` (Roblox solo se lo manda a él: cada uno ve a los suyos). El
  cliente los clona y los hace pasear por el grafo `Lobby.WALKERS`
  (plaza, calles, senderos y jardines): andan a su paso, cada uno por su
  lado del camino, se paran un rato en los sitios con algo que ver, a
  veces en un cruce, y miran alrededor. Con el aviso **Hablar** (E, toque
  o mando) se paran, te miran, saludan y te dan uno de 20 **consejos** en
  un bocadillo. Sin amigos (o en Studio sin API), pasean tres noobs.
- Piezas: unas 4500 en el servidor y 2400 en el cliente (el dueño prefiere
  detalle). `Scenery.animate`, sin `Heartbeat` (Lune), mueve todo una vez:
  así las pruebas pasan también por las animaciones.

**La puerta de los amigos (05/10/2026).** Pedido del dueño: que los amigos
entren y salgan por una puerta para que vayan variando, bonita pero
discreta, "tipo una puerta en una piedra". Junto al sendero de la fuente
hay una roca (bloques girados, gris cálido, musgo encima) con una
puertecita redonda de madera de cuento, marco de piedra, pomo dorado,
escalón, farolito, flores y setas, y un caminito de grava
(`Lobby.DOOR`, `Lobby.doorway()`, nodos `pathNW` y `puerta` del grafo).
El servidor prepara hasta 12 amigos y se los va mandando uno a uno; en el
cliente pasean a la vez uno menos que los que hay (máximo 4). Cada uno
visita de 2 a 4 sitios y vuelve a la roca: la puerta se abre hacia fuera
(gira sobre su bisagra), entra y desaparece; al rato sale el siguiente
que no esté paseando (`LobbyNPCs.nextEntry`), así no son siempre los
mismos. Se miró en Studio (la "pizarra" la volvía azulada: ahora liso).

**Los pies de los NPC (corregido el mismo día).** El dueño vio que unos
flotaban y otros atravesaban el suelo. Dos causas: la altura de la raíz se
sacaba de la caja del modelo, que los accesorios estiran (alas, colas,
faldas largas), y los NPC iban siempre a la misma altura, aunque el
césped está más bajo que la plaza, las calles y los senderos. Ahora la
altura sale del propio Humanoid (`Scenery.rootHeight`: HipHeight y media
raíz en R15, piernas de 2 en R6; lo mismo para "Tu avatar" en LineLook)
y cada NPC mide el suelo con un rayo hacia abajo en cada paso (solo
responde lo que se pisa), suavizado al subir un bordillo.

Pruebas (236): el lobby sin mundos ni letreros de madera, cada edificio
con su letrero, el templo con sus podios, los jardines, la vida del
cliente (nubes, montañas, pájaros, patos), el grafo de paseo (todo se
pisa, todo está unido y nada cruza un seto) y un NPC que pasea dos minutos
simulados pasando por varios sitios sin apartarse del camino.

## Lo que pidió el dueño el 02/10/2026 (plan de la Fase E6)

Cinco peticiones, con el orden en que conviene hacerlas y por qué:

1. **Giros libres: que la línea no alterne siempre.** Hoy la dirección
   sale de `World.directionFor(i)`, que alterna +X/+Z sin más; es *la*
   regla del núcleo y la usan `World.corners`/`walkable`/`check`,
   `Track`, `PathBuilder`, `LineClient`, `Playtest`, `Arrange` y
   `Scenery`. Para permitir girar dos veces al mismo lado hay que guardar
   el **sentido de cada giro** en el nivel y que la dirección salga de esa
   lista (con la alternancia como valor por defecto, para no romper lo que
   ya existe). **Va primero** porque todo lo demás se construye encima: si
   se cambia después, hay que rehacer el resto.
2. **Lienzo de inicio y tramos anchos.** Un nivel nuevo no nace vacío sino
   con una **plantilla plana** donde construir, y el camino deja de ser
   siempre angosto: tramos anchos donde se pueda explorar un poco.
3. **Precisión al construir**: colocar, mover, redimensionar y afinar
   triggers con pasos finos y valores exactos, no a ojo.
4. **Interfaz y ratón**: el manejo actual es incómodo. Rehacer la
   disposición y la interacción (arrastre, selección, casillas).
5. **Errores**: los que salgan al probar, y los que encuentren las pruebas.

### Hecho el 02/10/2026

**1. Giros libres ✓.** `World.directionFor(i, spins)`: un nivel puede
traer el sentido de cada giro (1 o -1) y la línea puede doblar dos veces
al mismo lado, volver sobre sí misma o hacer eses. Sin `spins` alterna
exactamente como siempre, así que ningún nivel viejo cambia. Propagado
por `World` (corners, walkable, diamonds, checkpoints, of, collected,
check), `Track`, `PathBuilder` (que además dibujaba mal los tramos hacia
−X/−Z: decidía la forma comparando con `DIR_A` en vez de mirar el eje),
`LevelData`, `LineClient`, `Playtest`, `Arrange` y `Timeline`. El mundo
lleva sus `spins` para que **el juez del servidor doble por donde dobló
el jugador**. En el editor: "Girar al otro lado" (tecla **J**) en Ritmo.

**2. Lienzo en blanco y pintar el camino ✓.** Un nivel nuevo nace
**vacío** (el botón de antes copiaba el nivel elegido; copiar sigue
estando como segunda opción). Y hay un modo nuevo, **Camino** (tecla
**5**, `Editor/Draw.luau`): cada clic en el suelo es la siguiente
esquina. De cada clic salen dos cosas: **cuándo** dobla (la línea va a
velocidad fija, así que el largo del tramo *es* el tiempo) y **hacia
dónde** sigue (el lado del eje donde cayó el clic). Así no hay que elegir
"izquierda o derecha" a mano: se deduce de dónde pinchas, que es como lo
piensa quien dibuja. Retroceso deshace el último trazo. El cálculo vive
aparte y sin interfaz, con 7 pruebas propias.

**3. Precisión ✓.** Hasta ahora todo se movía a golpe de botón "±1 paso
de rejilla": bien para tantear, imposible para dejar dos piezas al
milímetro. Hay una columna **Valores exactos** en Transformar con tres
filas (sitio, tamaño, giro) y una caja por eje: se escribe el número y la
selección entera va a ese valor (con varias piezas elegidas, también
sirve para alinearlas de una vez). Las cajas enseñan lo que tiene la
pieza elegida, así que valen para copiar valores de una a otra. El tamaño
respeta la base (crece hacia arriba) y el giro es el **ángulo**, no un
giro relativo (`Actions.setExact*`). La rejilla añade pasos de **0,1 y
0,25**.

**4. La piel del editor ✓** (primera parte de "interfaz"). El juego pinta
sus menús con los colores del nivel y está bien: ahí el menú es parte del
sitio. Pero una **herramienta no es un sitio**: siguiendo al tema, con un
nivel claro el editor se volvía una pared de blanco que cansa y se come
lo que estás construyendo. Ahora tiene piel propia (`UI.editorPalette`,
`UI.setEditorSkin`): gris azulado profundo, sin blancos grandes, y un
solo acento vivo para lo elegido. Se enciende al abrir el editor y se
quita al salir; con ella puesta, `UI.setTheme` no repinta la herramienta.

### Lo probado el 02/10 (segunda vuelta) y lo que salió

- **Corregir el camino sin deshacerlo todo ✓.** Pinchar **sobre** una
  esquina ya puesta la quita (`Draw.cornerAt` + `Draw.removeAt`); pinchar
  en vacío sigue añadiendo. Antes solo quedaba deshacer, que se llevaba
  por delante todo lo pintado después.
- **Las ayudas de la ruta ya no estorban ✓.** Las flechas de giro, los
  diamantes y las etiquetas con el segundo de cada esquina **vienen
  apagadas**: son parte de la ruta (no piezas), así que se plantaban
  encima del nivel y no había forma de quitarlas. Botón **Ayudas** para
  encenderlas, y botón **Zonas 10%** que parte el camino en franjas de
  color con su porcentaje, para saber dónde cae el 30% o el 70% al
  colocar cosas.
- **Las capas ya no sacan números infinitos ✓.** Dos fallos míos: la capa
  subía y bajaba con el **paso de rejilla**, así que al añadir el paso de
  0,1 (para precisión) se movía 0,1 y parecía rota; y el valor arrastraba
  decimales (0,1 + 0,1 + 0,1 ≠ 0,3). Ahora la capa usa su propio paso
  (`S.layerStep`, mínimo medio stud) y el número se redondea.
- **El parpadeo al superponer piezas ✓** (z-fighting). Dos caras en el
  **mismo plano exacto** hacen que la gráfica no sepa cuál va delante y a
  cada frame gane una: ese es el rayado. No se puede decir "esta va
  delante", así que se hace lo que hacen los motores: separarlas un pelo
  (`SEPARACION`, 0,004 studs, invisible y sin efecto en el juez, que
  trabaja con cajas).
- **"Sólido" sí llega al juez** (comprobado con una prueba nueva: las
  sub-partes de un Model, como una escalera, cuentan). Lo que NO existe
  es **subir**: la línea va siempre a la misma altura, el juego es plano
  en XZ. "Sólido" mata al chocar y "Suelo" amplía el terreno pisable,
  pero ninguno levanta la línea. Subir de verdad es "altura por tramo",
  que está en E8 y es trabajo aparte.

**5. Decorado ✓** (`Decor.luau`, 02/10). 106 diseños en 11 categorías
(árboles, plantas, flores, desierto, rocas, paisaje, cielo, música,
objetos, luces, fantasía), escritos por otra sesión en la nube. Están
hechos **solo con piezas básicas** (Part y WedgePart: las formas low poly
salen de triángulos, dos cuñas cada uno), así que `LevelData` los guarda
en el nivel como cualquier otra cosa y funcionan en móvil y consola. Cada
diseño acepta semilla, escala, paleta, detalle y opciones propias, y con
la misma semilla sale igual siempre. Entran en el catálogo del editor tal
cual (`Catalog.luau`), antes de "Marcadores".

Lo verifican 4 pruebas: los 106 se construyen con tres semillas, son
**solo decorado** (anclados y sin colisión), la misma semilla da el mismo
diseño, `detail = 1` cuesta menos que `detail = 3`, y todos traen lo que
el catálogo necesita. **Nadie los ha visto aún en Studio**: lo primero es
mirar los de triángulos (pinos, montañas, rocas). Los pesados (isla
flotante ~220 partes, cordillera ~200, volcán ~120) son para usarlos
pocas veces: un nivel admite 6000 (`LevelData.MAX_PARTS`).

Con 11 categorías más, la fila de pestañas del dock **se desplaza en
horizontal**; en una fila fija las últimas se salían de la pantalla.

Queda la tensión de fondo, dicha claro: **libertad de trazo y ritmo
tiran en direcciones contrarias**. Pintando a mano, los giros caen donde
caigan; para que caigan en la música está "Cuadrar todos" en Ritmo. El
orden que funciona es pintar primero y cuadrar después.

**Antes de tocar el núcleo (punto 1) tienen que correr las pruebas.** Son
182 y cubren justo `World`, `Track`, `LevelData` y el editor: son la red
que avisa si el juez deja de dar el mismo veredicto en cliente y
servidor. Necesitan `lune` instalado (ver "Cómo comprobar"); el sandbox
del MCP de Studio no puede correrlas (no deja `require` de
`ServerScriptService`) y en este PC no se puede dar a Play.

### Mapa libre, el Taller, los extremos y el final (02/10/2026, tercera vuelta)

Cuatro peticiones del dueño, en el orden en que se hicieron.

**1. Mapa libre: el camino deja de ser el suelo ✓.** Hasta hoy un nivel
era un pasillo: la cinta blanca del camino *era* el terreno y fuera de
ella se caía. Eso es lo que hacía imposible una explanada ancha o un
nivel de solo pilares. Ahora un nivel puede ser **mapa libre**
(`meta.freeform`, botón *Mapa libre* en la pestaña Camino):

- `World.walkable` **no devuelve nada** en mapa libre: el suelo son las
  piezas marcadas "Suelo" y nada más. El juez del servidor hace lo mismo,
  así que no hay forma de que cliente y servidor opinen distinto.
- `Scenery.build` tampoco pinta la losa del pasillo. Esto importa más de
  lo que parece: si la pintara, se vería un suelo por el que no se puede
  andar, que es la peor mentira que puede contar un nivel.
- `PathBuilder.build(parent, level, guide)` solo dibuja la cinta si se le
  pide. **Para el jugador no existe**; dentro del editor se ve siempre
  (translúcida y de neón) porque ahí es el plano de trabajo: dice por
  dónde pasará la línea y en qué segundo.
- La **guía** del jugador (las flechas de giro) ahora también le pinta la
  cinta cuando el nivel es mapa libre: es justo lo que significa ahí.

**El interruptor de la guía se fue del HUD a Perfil.** Estaba arriba a la
derecha mientras jugabas, y así la guía era un botón de emergencia: en
cuanto un pasaje costaba se encendía y el nivel ya no era el mismo nivel.
Ahora se decide **antes de entrar** (Perfil, o la tecla **G** en el
menú); en la pausa solo dice con qué entraste. El botón de pausa se corre
a la esquina que ha quedado libre.

**2. El Taller: una zona de trabajo que no se acaba ✓**
(`Editor/Workshop.luau`). Antes el editor abría sobre una placa finita, y
con un nivel nuevo esa placa era un pañuelo. Ahora:

- **El lienzo.** Baldosas de 80 studs que aparecen y se tiran alrededor
  de donde mira la cámara, en siete anillos, **desvaneciéndose hacia
  fuera** hasta ser invisibles. Eso es lo que quita la sensación de
  placa: no hay orilla que delate el tamaño, te vayas donde te vayas hay
  suelo donde apoyar la vista. Van 2 studs por debajo del cero, así que
  en un nivel de pasillo el suelo del paisaje las tapa y **solo se ven
  donde no hay nivel**, que es cuando hacen falta.
- **Su propia luz.** La niebla del taller acaba a 2300 studs. No es un
  número bonito: la plaza está en `Lobby.ORIGIN` (3676 studs del origen,
  con su borde a unos 2700), así que con esa niebla **no se asoma por el
  horizonte**. Hay una prueba que lo comprueba contra `Lobby.ORIGIN`, por
  si algún día se mueve la plaza.
- **La plaza, apagada mientras construyes.** No se borra ni se mueve
  (eso pelearía con el servidor, que es quien la puso): se apaga **solo
  en esta pantalla** (`LocalTransparencyModifier` y los `Enabled` de
  luces, partículas y carteles), se apunta lo que se apagó y al cerrar el
  editor vuelve exactamente como estaba. Al revés no hace falta nada: el
  taller es dibujado del cliente, **nadie más lo ve nunca**.
- **Clima del taller**: nieve o motas, botón *Clima*. Decorado puro, no
  se guarda en el nivel y no sale en la partida; está para que construir
  no sea mirar un vacío negro.

**3. Dónde empieza y dónde acaba el nivel ✓.** La ruta siempre tuvo
principio (el origen) y final (la última esquina más la cola), pero no se
veían, y en mapa libre menos. Ahora el editor planta dos marcas que no se
apagan: **INICIO** con una flecha hacia donde sale la línea, y **META**
con su segundo y un **arco** del ancho del camino. El arco no es adorno:
marca el hueco por el que sale la línea, que es donde encaja el final.

**4. El final del nivel, como en el original ✓.** En Dancing Line varios
niveles acaban con la línea metiéndose en un tubo o túnel mientras la
cámara se abre ([The Time](https://dancingline.fandom.com/wiki/The_Time)
es el caso claro: entra en un cilindro, pasa una pirámide y sale por un
portal). Dos piezas nuevas en *Estructuras*:

- **Túnel final**: 84 studs de túnel con su boca de piedra. Trae **su
  propio suelo marcado "Suelo"**, así que funciona también en mapa libre
  (si no, la línea se caería justo al entrar, el peor sitio posible). La
  profundidad no son 300 piezas: cada tramo es un poco más oscuro que el
  anterior y el fondo se pierde solo.
- **Boca de montaña**: la pared de roca con el hueco, para pegarla a la
  boca y que parezca que la montaña se abre, no un tubo en el aire.

Para que al entrar se apague la luz (lo que hace que parezca que te
tragan) **no hacía falta nada nuevo**: se pone una *Clave de cielo* en el
segundo en que la línea entra. Las piezas que ya había se combinan.

**Dos arreglos que salieron por el camino.** `spins` (a qué lado dobla
cada giro) vive al lado de `turns`, no en `meta`, y se había quedado
**fuera del historial**: al deshacer volvían los giros pero no sus lados,
así que el camino salía distinto del que había. Y la niebla del taller
estaba escrita a mano dentro de `Timeline.applyFog`; ahora es
`Workshop.applyLook`, un solo sitio.

**Nuevo: `lune run tools/compile`.** En este PC no hay `luau-lsp`, así que
no había forma de comprobar el código sin Studio más allá de las pruebas.
Este comando compila los 97 archivos sin ejecutarlos: saca errores de
sintaxis y, sobre todo, el **límite de Luau de 200 variables locales por
función**, que es el que se roza en `LineClient` y en `Interface` del
editor. 218 pruebas y los 97 archivos compilando.

### El ratón: lo que se aprendió de Theme Park Tycoon 2 (02/10/2026)

El dueño dijo que la interfaz ya le gusta, pero que **el ratón y la
cuadrícula azul son incómodos**, y puso como referencia el sistema de
construcción de [Theme Park Tycoon 2](https://tpt2.fandom.com/wiki/List_of_hot_keys_in_Theme_Park_Tycoon_2).
Mirando sus atajos de verdad, la lección no es que tenga una cuadrícula más
bonita. Es otra cosa, y es más profunda: **en TPT2 la altura se señala en el
mundo, no se escribe**. Sus teclas de construir son *lock column* (Ctrl),
*lock height* (Shift), *set plane lock to selection* (clic central), *remove
mode* (Y mantenida) y cambiar los saltos de rejilla con J/K/L, todo sin
soltar el ratón ni bajar a un menú.

Lo que se hizo con eso:

**1. El cursor ya no es una cuadrícula, es la pieza.** Antes te seguían 26
líneas de neón y un plano translúcido que tapaban justo lo que mirabas, y
no contestaban la única pregunta que importa: *¿dónde va a caer esto y a qué
altura?* Ahora el cursor es:

- **la huella**: el contorno exacto de lo que vas a colocar, girado como lo
  vas a colocar y pegado a la rejilla. No una celda genérica: si la pieza
  mide 84 studs, el contorno mide 84;
- **el palo**: una barra fina de la huella al suelo, que solo aparece
  cuando la pieza está en el aire. Sin él, una pieza flotando parece estar
  en el suelo desde casi cualquier ángulo.

La cuadrícula de antes sigue ahí, en el botón **Rejilla**, apagada.

**2. «Capa aquí» (tecla C).** Es el *set plane lock to selection* de TPT2:
la capa de construcción salta a la altura de la cara que señala el ratón.
Subir con ▲▼ hasta la altura de una pieza ya puesta era contar a ciegas;
esto lo resuelve en una tecla. Sin nada bajo el ratón, va al suelo.

**3. Pintar arrastrando.** Mantener pulsado y mover coloca una pieza en
cada celda nueva por la que pasas, como se tiran los caminos en TPT2. Un
suelo de veinte losas eran veinte clics. Todas caen en el **mismo paso de
deshacer** (el paso se abre al empezar el arrastre y las piezas se suman a
él), porque "deshacer la pasada" es como lo piensa quien construye. Dos
topes, porque esto se puede ir de las manos: 120 piezas por pasada si es de
una sola parte, 20 si es un diseño del catálogo (que puede traer 200
partes), y **los marcadores no se pintan** — veinte triggers de un barrido
no es un atajo, es un estropicio.

**4. Y mantenida borra**, sin cambiar de modo, y el contorno bajo el ratón
se pone rojo mientras la tienes. Cambiar a Borrar, quitar una pieza y
volver a Construir era el viaje más repetido del editor.

**5. X cambia el paso de rejilla**, sin bajar al dock.

### Lo que quedaba pendiente, cerrado (02/10/2026)

**El impulso ya vuela en el juego, no solo al probar.** Hasta ahora volaba
dentro del editor (`Playtest`) y en el juego publicado la línea pasaba por
encima del impulso sin enterarse. Ahora `LineClient` hace lo mismo: al
pasar por un impulso sale volando **solo el cubo**, la estela se queda
plantada donde despegó y al aterrizar el camino vuelve a crecer desde ahí,
con un estallido de partículas. Mientras vuela no hay suelo ni obstáculos,
y eso no es una concesión del dibujado: `World.jumpAt` lo sabe, así que el
juez del servidor perdona exactamente los mismos instantes y probar y jugar
dan el mismo veredicto. Un detalle que costó verlo: **girar en el aire no
estira la estela**; si lo hiciera, el tramo que quedó en el suelo se
alargaría hasta debajo del cubo y se vería un camino por donde no se pasó.

**Mapa libre avisa si no hay suelo en el arranque.** La línea sale del
origen: en mapa libre, si ahí no hay ninguna pieza marcada "Suelo", el
nivel mata en el segundo 0, y caerse sin saber por qué parece un fallo del
juego. Ahora el panel de Camino lo dice en naranja y al darle a Probar sale
el aviso. No se impide probar: a lo mejor lo que quieres mirar está más
adelante y arrancas con "Probar aquí".

222 pruebas (4 nuevas para el cursor, que comprueban que el contorno mide
lo que mide la pieza, que gira con ella y que el palo solo sale en el aire)
y los 99 archivos compilando.

### El Revisor, y un bug de perder trabajo (02/10/2026)

**El bug primero, porque es el importante.** Un nivel admite 6000 partes
(`LevelData.MAX_PARTS`). Si te pasabas, `cleanPart` devolvía `nil` y quien
lo llama simplemente saltaba esa parte: **las partes de más se tiraban en
silencio al guardar**. Guardabas, parecía que todo iba bien, y el nivel
volvía con trozos menos. Y no había contador de partes en ningún sitio, así
que no había forma de ver que te estabas acercando. Pasarse de **objetos**
sí daba un error claro ("demasiados objetos"): el límite peligroso era justo
el que fallaba callado. Con los diseños del catálogo (hasta 200 partes cada
uno) y el pintar arrastrando, llegar ahí ahora es fácil.

Arreglado donde importa: `Actions.save` **no guarda** si se pasaría, dice
cuánto sobra y no toca nada, así que el nivel sigue entero en pantalla para
que borres lo que quieras. Un tope que te hace perder trabajo no es un tope,
es una trampa.

**El Revisor** (`Review.luau`, botón *Revisar* arriba a la izquierda). Un
sitio donde enterarse de todo lo que está mal antes de publicar, en vez de
descubrirlo probando veinte veces:

- cuántas partes y objetos llevas de los que caben, con aviso al 85%;
- sin giros (el nivel es una recta), sin canción, nivel de menos de 20 s;
- giros a menos de 0,25 s del anterior (un redoble imposible de tocar);
- mapa libre sin suelo en el arranque;
- **que la ruta del propio nivel se pueda recorrer**;
- cuántos de los 10 diamantes caen fuera de la ruta;
- impulsos más allá del final del nivel.

Cada problema es un botón: lleva el cursor al segundo y la cámara al sitio,
que es la mitad del trabajo de arreglarlo. *Probar* (el que guarda y puede
dejar el nivel verificado) no sale si hay errores; *Probar aquí* sigue
libre, que es el camino rápido cuando algo está roto.

**La decisión de diseño que lo sostiene:** el Revisor **no tiene reglas
propias** sobre si un nivel se puede jugar. Hace correr la ruta por el MISMO
juez que juzga la partida (`World.check`) y cuenta lo que pasa. Así no puede
contradecir al servidor, que es la regla de oro del proyecto: si el Revisor
dice que pasa, pasa. Lo que sí tiene son reglas sobre lo que es *buena idea*
(presupuesto, redobles, duración), y ésas son avisos, no errores. Para poder
decir dónde, `World.check` devuelve ahora también **cuándo y dónde** se
acabó la corrida; a juzgar no le hacía falta y nadie lo usaba, pero sin eso
el Revisor solo podría decir "tu nivel es imposible" y dejarte buscando.

Dos cosas que salieron al escribir las pruebas:

- El Revisor **mutaba los datos del editor**. Para que el juez no use el
  escenario que tenga en caché hay que darle una marca de tiempo nueva, y
  `toLevel` deja `scene` apuntando a los mismos datos del editor: escribir
  ahí le cambiaba al nivel su fecha de verdad. Ahora se copia el `meta` (los
  objetos solo se leen) y la marca va en la copia. El id se queda fijo: con
  un id distinto cada vez, la caché se llenaría de escenarios muertos.
- El aviso de giros apretados estaba **en dos sitios** (el de la pestaña
  Ritmo y el del Revisor). Ahora la regla y el número viven en `Review` y
  `Rhythm` los usa: tenerlos duplicados era pedir que un día dijeran cosas
  distintas.

233 pruebas (11 nuevas del Revisor) y 101 archivos compilando.

### La línea tiene altura (02/10/2026)

Lo que reportó el dueño: puso un bloque de suelo en el aire donde el cubo
tenía que caer después de un impulso, y **el cubo lo atravesaba**. No era un
fallo del impulso: era que **el juego era plano**. La línea iba siempre a
cero, un impulso era un arco que salía de cero y volvía a cero, y los suelos
eran cajas *en planta*, sin altura. Así que una plataforma a 20 studs no se
podía pisar (nadie sabía a qué altura estaba) y, al revés, servía de suelo a
ras. Los dos fallos eran el mismo fallo.

Ahora cada impulso lleva **«Cae a»** (`Land`): la altura en la que deja la
línea, y donde se queda hasta el siguiente impulso. Subir a una plataforma
es un impulso con `Land` = su altura; bajar es otro impulso con `Land` más
bajo. Las piezas (suelos y sólidos) llevan su cara de arriba y la de abajo
(`Stage.box`), y el juez comprueba la altura: `World.standing` en vez de
`World.contains`, y `Stage.blockedAt` con la altura de la línea, así que
volar por encima de unos pinchos hasta una plataforma alta ya no mata.
`Stage.REACH` / `World.REACH` (1,5 studs) es lo que perdona: apoyar piezas al
milímetro sería una tortura para quien construye.

**La decisión que importa, y por qué no es la obvia.** Lo intuitivo sería que
el cubo aterrice en la plataforma que encuentre debajo. No se hizo así: el
sitio donde cae depende de los giros del jugador, así que el cliente y el
servidor podrían elegir plataformas distintas y el juez empezaría a mentir.
Con `Land` escrito en el nivel, la altura es **una función pura del tiempo**
(`World.baseYAt`) y no hay forma de que discrepen. Lo que sí adivina es el
editor: el botón **«Buscar suelo»** del panel del Impulso calcula en qué
segundo salta, dónde cae y qué plataforma hay ahí, y escribe el número
(`Actions.findLanding`). El editor adivina una vez; el nivel lo dice para
siempre.

El Revisor caza el error que va a pasar: **un impulso que cae al vacío**
(pusiste la plataforma y olvidaste darle a «Buscar suelo»). Es el peor sitio
donde puede fallar un nivel, porque el jugador hace todo bien y se cae igual.

Esto es, de hecho, la puerta a «altura por tramo» (E8): la línea ya sabe
estar a distintas alturas. Lo que falta para eso es que la altura pueda
cambiar sin un impulso.

5 pruebas nuevas, y dos de ellas son el bug entero de punta a punta: el mismo
nivel y el mismo juez, con `Land = 18` se cruza el hueco y con `Land = 0` el
cubo atraviesa la plataforma y se cae.

### Dos arreglos del ratón y de la guía (02/10/2026)

**Pintar arrastrando soltaba un montón de piezas con un clic normal.** Dos
frenos: hasta que el ratón no se ha movido 10 píxeles esto es un clic con
pulso humano y no un arrastre (coloca **una** pieza), y cuando ya es un
arrastre, la siguiente pieza no entra hasta haberse alejado **lo que mide la
pieza**. Antes bastaba con cambiar de celda de rejilla, y con la rejilla fina
(0,1) mover el ratón un píxel ya era otra celda: salían cien piezas
encimadas. Lo que se quiere al arrastrar es una fila de piezas pegadas, no un
montón en el mismo sitio.

**La cinta del mapa libre era demasiado cinta.** Aunque fuera translúcida, el
ojo seguía leyendo "el nivel es este pasillo" y la libertad no se sentía. En
mapa libre ahora se dibuja como una **raya de 2 studs** por el medio: dice lo
que tiene que decir —por aquí va a pasar la línea y aquí dobla— sin pintar un
pasillo que no existe.

### El lado del giro lo decide el suelo (02/10/2026) — rutas de verdad

El problema lo vio el dueño jugando, y no era un bug sino **el modelo del
juego**: el lado de tu giro número N salía de **N**, del número de giros que
llevabas. Con `spins` (lo de "girar al otro lado"), el lado del giro N era el
que el autor eligió para *su* giro N. Entonces, si tomabas una ruta que
necesitaba otra cantidad de giros, o los mismos en otros momentos, a partir
de ahí doblabas hacia donde el autor había escrito para una esquina que no
era la tuya, y te ibas al vacío. **No se podían hacer rutas alternativas ni
secretas: el nivel era un guion que había que ejecutar clavado.**

Un dato que ayudó a entenderlo: **el juego original nunca usa lados a
medida.** Alterna siempre entre dos direcciones perpendiculares. Con
alternancia pura el lado depende solo de si el giro es par o impar, así que
girar antes o después sigue dando un zigzag válido — la libertad que se
recuerda de esos niveles viene de que **el terreno es ancho y perdona**, no de
rutas que se bifurcan. Lo que volvía quebradizos nuestros niveles era sobre
todo la lista de lados.

**La regla nueva** (`World.turnInto`): al girar se mira por cuál de los dos
lados **hay suelo**.

- solo uno tiene suelo → por ahí;
- los dos tienen suelo (una explanada, un cruce abierto) → el lado que
  eligió el autor, igual que antes;
- ninguno → el del autor, para que el veredicto no cambie según dónde mires.

Mira a `Config.pathWidth` de distancia: tiene que ser más que medio camino,
porque dentro del cuadrado de la esquina hay suelo en los dos sentidos y
mirando más cerca los dos lados parecerían buenos siempre.

Con esto el **terreno pasa a ser el diseño del nivel**: dos caminos saliendo
de un cruce son dos rutas reales, y los giros de cada una se resuelven con su
propio suelo. Una ruta secreta es algo que se construye, no algo que el
sistema prohíbe. Y `spins` deja de ser un guion: es la pista para los cruces
ambiguos.

**Por qué esto es válido en este juego:** es una función **pura** de (dónde
estás, hacia dónde vas, qué suelo hay, a qué altura). El juez del servidor la
recalcula igual que el cliente, así que no hay que confiar más en nadie. Y en
un pasillo no cambia nada: en una esquina solo la continuación tiene suelo.
Las 244 pruebas lo confirman, incluida la del Tutorial recorriendo su propia
ruta.

Dónde se aplica: `World.runPath` (el recorrido de una corrida, que ahora va
giro a giro porque el lado de cada uno depende de la esquina donde ocurre, y
devuelve también la dirección de cada tramo), y de ahí `World.check`,
`World.collected`, `LineClient.turn`, `Playtest.turn` y **el fantasma** — que
si trazara su camino con los lados escritos, en un nivel de dos rutas se
iría al vacío por la que el jugador no tomó.

Lo que **no** se hizo, y por qué: darle al jugador dos botones
(izquierda/derecha) resuelve todo de golpe, pero convierte el juego en otro
juego. El original es un toque, y ahí está su alma.

4 pruebas nuevas, y una es el caso entero: un nivel con un tronco y dos
ramales. Girando pronto se pasa por uno, girando tarde por el otro, y girando
donde no hay ramal se cae. **El mismo nivel y el mismo juez; lo único que
cambia es cuándo toca el jugador.** Antes, una de las dos rutas tenía que
morir.

#### Ver los cruces (el mismo día, después)

Construir una bifurcación a ciegas no servía de nada, así que el editor tenía
que poder enseñarlas. Botón **Cruces** (`Scene.drawForks`): recorre el camino
de seis en seis studs y en cada punto hace **la misma pregunta que hará el
juego si el jugador toca ahí**, y pinta la respuesta.

- **cian**: tocando aquí dobla hacia el lado que marcaste (la ruta normal);
- **magenta**: tocando aquí dobla hacia el OTRO lado, porque es donde hay
  suelo: ahí tienes una ruta alternativa (o una trampa);
- **rojo**: tocando aquí se muere, no hay suelo a ninguno de los dos lados.

Leído de corrido, el camino queda marcado con las **ventanas** en las que se
puede doblar, que es exactamente lo que significa "semi libertad": no es que
puedas ir a cualquier parte, es que hay varios momentos válidos y cada uno te
lleva a un sitio distinto. El botón además cuenta cuántos puntos de cada tipo
hay, y si no hay ninguno magenta lo dice: *"ningún ramal todavía; cuelga suelo
a un lado del camino"*.

Y un aviso nuevo del Revisor, que cierra el agujero que abrió la regla: **si
marcaste un giro a un lado y el terreno solo tiene suelo en el otro, la ruta
que el editor te pinta NO es la que va a recorrer la línea.** Eso es
justamente lo que da libertad, pero callado es una trampa, porque colocas los
diamantes y las animaciones sobre una ruta que nadie va a pisar. Sale como
aviso (no como error) con el segundo del primer desvío: es una decisión del
autor, no un fallo.

**Lo que queda de esto**: el Revisor revisa la ruta del autor, no los ramales,
así que un ramal roto no lo caza. No rompe nada; es una ayuda que falta.

## El editor es el centro (plan del 29/09/2026; vigente: Fase E)

Decisión del proyecto: **todo el trabajo se centra en el modo editor**,
porque es la herramienta con la que se van a hacer los niveles oficiales.
El juego ya está terminado como juego; lo que falta es que la herramienta
sea de fiar. Orden pensado como lo pensaría un estudio: primero no perder
trabajo, luego cimientos, luego herramientas, y solo al final más
funciones.

### Auditoría del 29/09/2026 (lo que hay hoy)

Lo sano: el nivel es **datos** (`LevelData`), el juez es **compartido**
entre cliente y servidor (`World` + `Stage`), el servidor no confía en el
cliente (`sanitize`), la música es el reloj, y el repo está limpio (una
rama, un commit por fase, sin TODO/FIXME pendientes). La separación
módulos compartidos / cliente / servidor / plugin es correcta.

Los problemas, por gravedad:

1. **Lo que construyes a mano no está respaldado.** `ReplicatedStorage.Scenes`
   (`Level01`, `Level02`) y `ReplicatedStorage.Prefabs` (`Silla`) viven
   solo dentro del archivo del place, que **no está en git**, y los
   niveles del editor viven solo en el DataStore. Hoy no hay copia de
   nada de eso: un archivo corrupto o un guardado malo se lleva el
   trabajo por delante.
2. **Dos archivos monolíticos**: `LineClient` (2836 líneas) y
   `Editor.luau` (2200 líneas, 88 KB). El límite de 200 locales de Luau
   ya mordió una vez; el editor va a crecer el doble con lo que falta.
3. **La verdad del juego está escrita dos veces.** "Dónde está la línea
   en el segundo t" y "cómo encuadra la cámara" existen en `LineClient` y
   otra vez en `Editor.luau`. Si divergen, el editor **miente** sobre lo
   que verá quien juegue: el peor fallo posible en una herramienta de
   autoría. (Duplicados menores: `partsOf`, `snap`, `cloud`.)
4. **Deshacer reconstruye el nivel entero** (instantánea completa de los
   datos + `rebuildScene`), con 60 pasos guardados. Funciona con lo de
   ahora; con miles de objetos será lento y se comerá la memoria.
5. **Nombres que se pisan**: `LevelEditor` (el de tap, viejo) frente a
   `Editor` (el 3D) y `EditorHome` (la pestaña del menú).
6. **Sin pruebas.** Las reglas que deciden si mueres (`World.check`,
   `Stage.judge`) se comprueban a mano. La prueba temporal que validó los
   triggers (rise@10 + vanish@30) fue útil justo por eso.
7. **Los errores del editor no se ven.** Hoy un fallo en `Editor.start`
   abortaba a medias y la pantalla quedaba muda (el caso real de
   `corners[0]`).

### Fase 0 — No perder trabajo. ✓ Hecha (29/09/2026)

- **El trabajo hecho a mano, en git** (carpeta `assets/`, con su propio
  README). Los escenarios se guardan como **datos** (`Level01.json`,
  sacado con `LevelData.objectsFromModel`): legible y con diff. Los
  prefabs **no pueden** guardarse así —`Silla` son 10 `UnionOperation` y
  una unión no se reconstruye desde datos—, así que van como `.rbxm`
  binario y `.gitignore` hace una excepción para `assets/prefabs/`. Ese
  export es manual (Save to File en Studio): no hay API para escribir
  archivos desde un script. `Level02` está vacío, no hay nada que copiar.
- **Copias rotativas al guardar** (`EditorService`): antes de pisar un
  nivel, la versión anterior se aparta en `B_<id>_<n>` (5 copias por
  nivel, puntero en `H_<id>`). Van en claves propias y no dentro del
  nivel, porque el DataStore tiene tope por clave. Si la copia falla se
  avisa pero **no** se impide guardar. Al borrar un nivel se borran sus
  copias. Remotos `EditorHistory` y `EditorRestore`; en el editor, el
  botón "Copias…" las lista y abre una (no pisa nada: la carga y decides
  tú, y Ctrl+Z la descarta).
- **Los errores se ven.** `openLevelEditor` abre el editor con `pcall`: si
  no arranca, cierra lo que quedó, vuelve al menú y lo dice, en vez de
  dejar la pantalla muda (el caso real de `corners[0]`). Dentro del
  editor, el dibujado y la entrada van envueltos en `guard`, que avisa una
  sola vez en la barra de estado y manda el detalle a la consola.

### Fase 1 — Cimientos (que la herramienta no mienta ni estorbe). ✓ Hecha (01/10/2026)

- ✓ **Una sola fuente de verdad** (01/10/2026). `Track.luau` responde
  "dónde está la línea, siguiendo la ruta, en el segundo t" y
  `GameCamera.luau` "dónde va la cámara del juego" (base del nivel, claves
  de cámara del escenario y encuadre `lookAt(cabeza + offset, cabeza +
  LOOK_DIR × lookAhead)`). Había **cuatro** copias: `LineClient`,
  `Editor.luau`, y en el plugin `State.positionAt` y `Cursor`/`Keys`. Ahora
  las cuatro llaman a estos dos módulos. Al unificar apareció una mentira
  real: la cámara del juego del plugin (pestaña Tiempo) **ignoraba las
  claves de cámara**; ahora las lee con `Stage.cameraKeys(model)`, que
  recorre el escenario igual que `Stage.attach` pero sin moverlo. El
  fantasma usa `World.corners` en vez de su propia copia.
- ✓ **Partir `Editor.luau`** (01/10/2026) por responsabilidades, siguiendo
  las secciones que ya tenía: ahora es la carpeta `Editor/` (ver
  "Estructura"). Se movió cada sección **sin tocar su código**: cada parte
  importa las funciones de las de arriba con alias (`local snapshot =
  History.snapshot`) y recibe el estado del editor abierto con `bind(S)`,
  que `init` llama al abrir y al cerrar; así todo se comporta igual que
  antes. Las dependencias van en un solo sentido (Common → Catalog → Scene
  → Timeline → FreeCamera → Selection → History → Actions → Interface →
  Input → init). Comprobado fuera de Studio: los once módulos cargan y
  ningún alias queda en nil. De paso se arregló un fallo de rendimiento:
  con una pieza de varias partes elegida (estructuras, props, prefabs) el
  fantasma se destruía y se volvía a crear **en cada frame** (`ghostShape`
  guardaba `piece.shape`, que es nil, en vez de `shape`).
- ✓ **Historial por pasos** (01/10/2026) en lugar de instantáneas del
  nivel entero (`Editor/History.luau`). Cada paso guarda solo los objetos
  que la acción tocó, antes y después, en el formato de `LevelData`, y
  deshacer reconstruye solo esos. Cada objeto del escenario lleva un id en
  el atributo `EditorId` (no viaja a los datos: `LevelData` solo copia los
  atributos de `Stage`). Lo que una acción **crea** no hace falta decirlo:
  al cerrar el paso, lo que no tiene id es nuevo. Los pasos que no cambian
  nada no se guardan, lo que no cambió conserva su instancia, y deshacer
  deja elegido lo que devolvió. Se eligió esto en vez de comandos con
  "hacer/deshacer" por acción porque las acciones no cambian: siguen
  llamando a `snapshot()` antes de tocar (con la lista de objetos si no
  es la selección). Con pruebas (`EditorHistory.spec`). De paso:
  - Abrir una copia de seguridad con otros giros no redibujaba la ruta, y
    Ctrl+Z solo devolvía los objetos; ahora redibuja y el paso guarda
    también los giros.
  - Volver a dibujar la ruta (botón Paisaje) traía la niebla del juego a
    la cámara libre; ahora se vuelve a poner la del taller (`applyFog`).
- ✓ **Pruebas que corren en Studio** (01/10/2026) para el juez, `Stage` y
  `LevelData` (más `Track` y `GameCamera`), con un script que se ejecuta en
  Play y deja el resultado a la vista, y las mismas fuera de Studio con
  Lune. Ver "Pruebas". Se comprobó que fallan si se rompe la regla que
  cuidan (girar en la esquina, la ventana de un grupo, salirse del
  terreno). Hallazgo: en un nivel muy corto y denso dos diamantes pueden
  caer encimados (`World.diamonds` mueve al centro del tramo los que caen
  cerca de una esquina); en los niveles actuales no pasa y la prueba de
  cada nivel lo vigila.

### Fase 2 — Herramientas de construcción. Absorbida por la Fase E (01/10/2026)

Lo hecho queda aquí como registro; lo pendiente pasó a la Fase E (E0 y E2).

- ✓ Gizmos de arrastre (mover, rotar y escalar con el ratón, no a golpe
  de botón). 01/10/2026, `Editor/Gizmo.luau`, con las flechas y aros de
  Roblox (`Handles`, `ArcHandles`). **Primera versión, a probar en
  Studio**: la lógica tiene pruebas (`EditorGizmo.spec`) pero las flechas
  en pantalla no se pudieron ver desde la nube. Ver "La interfaz del
  editor" para cómo funciona y qué mirar si algo falla.
- Selección de verdad: por grupo, por tipo, por categoría; invertir,
  añadir y quitar; y aislar lo elegido. **En parte (01/10/2026)**: pestaña
  Organizar → Elegir: todo, invertir, iguales (mismo nombre = mismo tipo
  de pieza). Por grupo ya existía; Shift+clic suma y quita. Falta: por
  categoría y aislar.
- ✓ Repetir en fila y en rejilla, alinear, distribuir, reflejar
  (01/10/2026, `Editor/Arrange.luau`, pestaña **Organizar**; ver "La
  interfaz del editor"). Con pruebas (`EditorArrange.spec`).
- Pegado a la ruta: colocar relativo al camino y al segundo de la
  canción, no solo a la rejilla del mundo. **Primer paso (01/10/2026)**:
  "A la línea" lleva la selección a donde pasa la línea en el segundo del
  cursor (`Track`). Falta: a un lado de la línea, y colocar directamente
  desde el catálogo en ese punto.
- ✓ (01/10/2026) Miniaturas en las fichas del catálogo
  (`Editor/Thumbs.luau`): la pieza de verdad, construida con el mismo
  código que la coloca, en un `ViewportFrame` visto desde la diagonal del
  juego. Comprobado fuera de Studio que todas las piezas la generan (la
  del árbol con fruta solo falla en Lune, por `part.Position`). Falta:
  atajos visibles en cada botón.

### Fase E — El Editor (mega proyecto, plan vigente desde el 01/10/2026)

Decisión del 01/10/2026: **el siguiente trabajo es un único gran proyecto
para pulir el modo editor al máximo**. Absorbe las antiguas fases 3
(ritmo), 4 (vida), 5 (jugabilidad) y 6 (publicar). Referencia de ideas:
el editor de Geometry Dash 2.2 (grupos, triggers, triggers de área,
keyframes, cámara, auto-build), traducido a Dancing Line.

**Para quién y dónde** (decidido):
- Primero lo usa el dueño del proyecto para hacer los **niveles
  oficiales**. Después se abre a **todos los jugadores** para crear
  niveles de la comunidad. Desde ya: todo lo que llega del editor pasa
  por la frontera (`LevelData.sanitize`), con topes, y la interfaz se
  diseña para alguien que no leyó este README.
- **Todas las plataformas**: PC, móvil, tablet y consola. Ningún paso
  puede depender solo de teclado o de ratón: cada acción tiene botón, la
  cámara se maneja con el dedo (arrastrar, pellizcar) y la interfaz se
  adapta a pantallas pequeñas.
- **Descartado**: caminos que se ramifican o con azar (Random, Item,
  contadores de GD). Dancing Line es lineal y el juez del servidor
  (`World.check`) se queda así.

**Reglas que no cambian**: un nivel es datos; la música es el reloj; lo
que se ve en el editor es lo que verá el jugador (`Track`, `GameCamera`,
`Stage` compartidos); toda acción se deshace (`History.snapshot`); cada
regla nueva del motor lleva su prueba (`Tests/*.spec`). Cada bloque se
cierra con su commit y una nota aquí.

#### E0 — Base firme
- Probar en Studio lo hecho sin poder verlo (gizmos, Organizar, historial
  por pasos) y arreglar lo que falle. **Pendiente: el dueño lo prueba.**
- ✓ (primera parte, 01/10/2026, a probar en un móvil) **Táctil y
  pantallas pequeñas**: `Editor/Touch.luau` reconoce los gestos (con
  pruebas, `EditorTouch.spec`) e `Input` los usa: tocar = clic (coloca,
  elige o borra), un dedo orbita, dos dedos desplazan, pellizcar acerca.
  Botones nuevos para lo que era solo tecla o ratón: "↻ Girar pieza" (Q/E
  al construir), "Sumar" (Shift: sumar a la selección) y "Barrer" (con el
  dedo, arrastrar sobre el vacío elige lo que quede dentro). La interfaz
  se encoge con `UIScale` en pantallas pequeñas (nunca menos de 0.75) y
  el dock empieza plegado si la pantalla es baja. **Falta**: una
  disposición propia para móvil (las columnas laterales en un cajón), que
  hace falta para pantallas de teléfono. Plan original:
  cámara con un dedo (orbitar), dos
  dedos (desplazar y pellizcar para acercar); tocar elige / coloca;
  botones para todo lo que hoy es solo tecla (deshacer, copiar, borrar,
  mover a pasos, girar, tocar la línea de tiempo); interfaz que escala
  con el tamaño de pantalla (`UIScale`) y dock plegable por defecto en
  móvil. Detectar plataforma con `UserInputService.TouchEnabled` /
  `GamepadEnabled` y `GuiService:IsTenFootInterface()`.
- Mando de consola: mover el cursor, elegir y las acciones principales.
- Rendimiento con niveles grandes (4000 objetos): nada que recorra todo el
  escenario cada frame; medir con el microprofiler.
- ✓ (01/10/2026) Ayuda dentro del editor: botón "?" arriba a la
  izquierda, con primeros pasos y todos los controles (ratón y teclado, y
  con el dedo). El texto vive en `Editor/Help.luau`: **si se añade un
  atajo o un botón, se añade ahí**. Falta: que cada botón muestre su
  tecla.
- Pendiente de probar en Studio antes de seguir con la interfaz:
  disposición propia para teléfono (columnas laterales en un cajón) y mando
  de consola (mover el cursor, elegir, acciones principales).
- ✓ (01/10/2026) Límites para jugadores: `EditorAccess.luau` decide
  quién edita (`Config.editors` siempre; todos si `Config.editorOpen`),
  quién marca oficial (solo `Config.editors`) y los topes de un jugador
  (`Config.playerEditorLimits`: 20 niveles, 1500 piezas, 3000 partes, 8 s
  entre guardados). El servidor (`EditorService`) lo comprueba en cada
  remoto; el cliente esconde la pestaña y el botón de oficial, y el editor
  muestra "Piezas: N / tope". Si un jugador no puede guardar por la
  espera, "Probar" prueba igual con lo que hay y el editor recuerda al
  volver que quedan cambios sin guardar. Con pruebas
  (`EditorAccess.spec`). **Abrir el editor a todos = `editorOpen = true`.**
  Falta: qué piezas del catálogo puede usar un jugador (hoy todas).

#### E1 — Ritmo primero
El nivel nace de la canción: primero los golpes, después la geometría.

**Hecho (01/10/2026, a probar en Studio)**: modo **Ritmo** (cuarto botón,
tecla 4; `Editor/Rhythm.luau`, con pruebas en `EditorRhythm.spec`).
Espacio reproduce; tocar el mundo, clic o **M** marca un giro en el
segundo de ahora (cuantizado a nada / beat / ½ / ¼); **Supr** quita el más
cercano al cursor; ◀ / ▶ lo mueven 0.01 s; **B** es tap tempo (mediana de
los intervalos, "Usar" lo aplica); BPM, desfase y studs por beat
editables; "Cuantizar todos"; metrónomo; aviso de giros a menos de 0.25 s
con "Ir al aviso". Los giros se ven siempre como marcas sobre la línea de
tiempo y, en Ritmo, también la rejilla de beats. Marcar con la canción
sonando no redibuja la ruta en cada toque: se redibuja al parar, y toda
la sesión es **un** Ctrl+Z (el historial guarda giros, BPM, desfase y
studs por beat juntos). Arreglos de paso: un nivel sin giros (recién
creado) ya no rompe la ruta (`Chart.build` devuelve una recta), y la
línea de tiempo dura lo que dure la canción, no solo la ruta (antes,
con pocos giros, la canción se paraba a los pocos segundos).
**Arrastrar giros** (01/10/2026): en Ritmo, cada marca de giro de la
línea de tiempo se agarra y se arrastra (cuantizada si está encendido,
nunca más allá de sus vecinos; el cursor la sigue). Todo el arrastre es
un Ctrl+Z y la ruta se redibuja al soltar (`Rhythm.dragTurn`,
`Rhythm.endDrag`). Falta: marcadores de golpe que no son giros. El editor de tap viejo
(`LevelEditor`) sigue existiendo para publicar en la comunidad; se
retira cuando el editor 3D publique (E6).

Plan original:
- Pestaña/modo **Ritmo** en el editor 3D (sustituye a `LevelEditor`):
  reproducir, marcar giros tocando al ritmo (clic, tecla o toque), quitar
  y mover giros, cuantizar (beat, medio, cuarto), BPM, desfase del primer
  golpe, tap tempo, metrónomo, studs por beat.
- Los giros y una **rejilla de beats** sobre la línea de tiempo;
  arrastrar un giro lo mueve (y la ruta se redibuja al soltar).
- Marcadores de golpes que **no** son giros (para atar animaciones a un
  golpe sin girar).
- Un paso de historial por sesión de marcado (no uno por toque).
- Aviso de giros demasiado juntos para la ventana de tiempo.

#### E2 — Construir rápido

**Hecho (01/10/2026)**: en Organizar, columna **Con la ruta**: "← lado /
Encima / lado →" lleva la selección a la línea en el segundo del cursor,
encima o justo al lado del camino (más el hueco); y **Vestir la ruta**
("Vestir ←", "Ambos", "Vestir →", cada N studs): la selección es una
plantilla (pensada para un tramo en +X) que se repite por todo el camino,
girando con cada tramo y sin ponerse donde pisaría el camino (esquinas).
Lo copiado sobrevive a cerrar el editor (se pega en otro nivel). Con
pruebas (`EditorArrange.spec`).

**Capas** (01/10/2026, `Editor/Layers.luau`, pestaña Capas en Editar):
ocultar, aislar (ocultar todo menos lo elegido) y bloquear (se ve pero
los clics lo atraviesan). Son de la sesión: usan `LocalTransparencyModifier`
y `CanQuery`, que no viajan a los datos. Se recuerdan por id
(`History.idOf`) y vuelven tras deshacer (`S.reapplyLayers`). Ojo, regla
de `History`: darle id a un objeto cierra antes el paso abierto; si no,
algo colocado y ocultado en el mismo paso no se deshacía. Con pruebas
(`EditorLayers.spec`).

**Varios grupos por pieza** (01/10/2026, `Groups.luau`): hasta 10, como
en GD. Instancia: `Group` (el principal) + `Groups = "3,7,12"`; datos:
`g` + `gs`. Un trigger anima a una pieza por cualquiera de sus grupos, y
el juez (`Stage.judge`) le da la ventana del primer trigger de entrada y
del primero de salida de cualquiera de ellos. `LevelData.sanitize` limpia
`gs`; los niveles viejos (solo `g`) no cambian. En el editor: "Más
grupos" en Grupo y trigger. Con pruebas (`Groups.spec`).

**Canales de color** (01/10/2026, `Editor/Channels.luau` + `LevelData`):
una pieza (o un Model entero) con `Channel = N` toma al construirse el
color del canal N de `meta.channels` (hasta 16; el editor ofrece 8). En
Color y material → Canal de color: "Al canal" (no cambia el color: un
canal nuevo toma el de la primera pieza), "Canal = color" (cambia todas
sus piezas a la vez), "Elegir canal", "Sacar del canal". Pintar a mano
saca la pieza de su canal. El historial guarda la paleta junto al ritmo.
Con pruebas (`Channels.spec`). Pendiente (E3): animar un canal (el
"cambio de color en el drop" con triggers).

- Catálogo con **iconos** (vista en miniatura de cada pieza con
  `ViewportFrame`), búsqueda, favoritos y recientes.
- **Capas del editor**: ocultar, aislar y bloquear (no se guardan en el
  nivel, son de la sesión).
- **Varios grupos por pieza** (hasta 10, como GD) y elegir por grupo, por
  categoría y por capa.
- **Canales de color**: piezas que toman su color de un canal (suelo,
  fondo, acento 1..N); cambiar el canal cambia todas, y se puede animar.
- Colocar **a un lado de la línea** (izquierda/derecha, a N studs) y desde
  el catálogo directamente en el segundo del cursor.
- **Vestir la ruta** (auto-build): plantillas de borde, bajo-ruta y
  decoración que se repiten solas a lo largo de todo el camino o de un
  tramo de tiempo.
- Copiar y pegar entre niveles; prefabs propios desde el editor.

#### E3 — Animación (el corazón visual)

**Motor hecho (01/10/2026, `Stage.luau`, pruebas en `StageMotion.spec`)**:
- Transformaciones que **se suman en orden de segundo** sobre la pose
  base, en una "pista" por objeto: `move` (Move, Vector3 del mundo),
  `turn` (Turn, grados), `scale` (Scale), `fade` (Fade 0..1), `tint`
  (Tint, Color3). Con At, Duration y Easing, en el objeto o por trigger.
- **Fotogramas clave** (`key`): Move / Turn / Scale absolutos respecto a
  la base; se llega a cada uno en su At viajando durante Duration desde
  el anterior.
- **Area**: en cualquier animación (también las viejas: rise, appear...),
  `Area = R` hace que avance con la distancia de la línea y no con el
  reloj (0 lejos, 1 a menos de R − Spread). `Stage.update` recibe la
  cabeza: en el juego, la de verdad; en el editor, la de la ruta.
- **El juez lo sabe**: `Stage.trackPose` es pura y la usan el dibujo y
  `Stage.blockedAt`, así que un sólido con `move`/`key` mata donde está en
  ese segundo; uno que se va por Area no mata y uno que llega por Area sí.
**Interfaz hecha (01/10/2026)**: en Animar, las animaciones nuevas
(Mover, Rotar, Escalar, Fundir, Color, Clave) con sus valores en Detalles
(vectores como "x, y, z"); columna **Por cercanía** (Radio y Suave = Area
y Spread; 0 = por el segundo); y **Clave desde la vista**
(`Editor/Motion.luau`, pruebas en `EditorMotion.spec`): "Posar" recuerda
dónde está la selección (desde la pose base, y el escenario se queda
quieto mientras se posa), se mueve y gira con las herramientas de
siempre, y "Guardar clave" la devuelve a su sitio y crea un trigger `key`
en el segundo del cursor con ese desplazamiento y giro (si las piezas no
tienen grupo común, reciben uno libre). Las páginas del dock se desplazan
en horizontal si no caben (pantallas estrechas).
**Animar un canal** (01/10/2026): un trigger con `TargetChannel = N` (y
`Target = 0`) anima todo lo del canal de color N; en el editor, Color y
material → "Cambio de color aquí" lo crea en el segundo del cursor con
el color elegido (el cambio de color en el drop). Con prueba.
Falta: "seguir a la línea", encadenar con retardo, y ver cada animación
como una barra arrastrable en la línea de tiempo.

- Triggers generales por grupo: **mover, girar, escalar, desvanecer,
  color**, con suavizado, duración y "desde/hasta" (generalizar las
  `Anim` de `Stage`).
- **Keyframes**: varias poses de un grupo en segundos de la canción y el
  motor interpola entre ellas (curvas suaves).
- **Triggers de área**: la animación depende de la **distancia de la
  línea**, no del reloj (el camino que surge, crece o cae al acercarse).
  Determinista en cliente y servidor: es lo que juzga `World`.
- **Seguir a la línea**, encadenar (un trigger dispara otros con
  retardo), repetir en bucle.
- Ver en la línea de tiempo cada animación como una barra que se arrastra.
- Todo con pruebas: `Stage` es el juez de lo sólido.

#### E4 — Cámara y ambiente

**Hecho (01/10/2026)**: claves de cámara con **Roll** (inclinar, grados)
y **Shake** (temblor en studs; sale del tiempo con ruido de Perlin, así
que es igual en cada intento y en el editor: `GameCamera.shakeAt`).
Claves de cielo con **post-proceso**: Bloom, Blur, Saturation, Contrast,
Brightness y Tint, mezclados desde la base del tema (`Theme.POST`, a la
que vuelve `Theme.apply`; el desenfoque es un `BlurEffect` "DL_Blur").
En el editor: Cámara y cielo → "Movimiento de cámara" y "Efectos de
imagen". Con pruebas (`GameCamera.spec`, `Stage.spec`).

**Partículas y sonidos** (01/10/2026): dos marcadores nuevos en el
catálogo (Marcadores). **Partículas** (`Emit`): emite desde el volumen de
la pieza entre At y At + Duration con un preset de `Stage.PARTICLES`
(chispas, lluvia, polvo, pétalos, nieve, confeti; texturas de Roblox) y
`Rate`. **Sonido** (`Sfx`): uno de `Config.sounds` o el número de un audio,
con `Volume`; suena una vez al pasar la canción por At (no al saltar en el
tiempo). En el juego los marcadores son invisibles; no cuentan para el
juez. Se ajustan en Cámara y cielo. Con pruebas (`StageMotion.spec`).

- Claves de cámara ampliadas: zoom, desplazamiento, giro, cámara fija o
  mirando un grupo, temblor; **rectángulo de lo que ve el jugador** en el
  editor.
- Post-proceso de Roblox animable: Bloom, Blur, ColorCorrection, niebla,
  luz y cielo.
- **Partículas** (editor de emisores con presets: chispas, lluvia, polvo,
  pétalos) y **sonidos** en un segundo de la canción.

#### E5 — Jugabilidad desde el editor
- Diamantes colocados a mano (el servidor los valida igual).
- Coronas / checkpoints, punto de inicio, modo práctica.
- **Verificar**: un nivel solo se publica o se hace oficial si su autor
  lo completó.

**Hecho (01/10/2026)**: tres marcadores en el catálogo (Marcadores),
todos con su segundo sacado de su sitio en la ruta (`World.routeTime`),
no del cursor. `World.of` devuelve `diamonds`, `crowns` y `checkpoints`,
así que cliente y servidor leen lo mismo.

- **Diamante** (`Diamond`): ocupa el lugar del diamante automático más
  cercano (siempre hay 10; `World.mixDiamonds`), a la altura donde se puso.
- **Corona** (`Crown`, hasta `World.CROWNS` = 3): se recoge como un
  diamante (la tarjeta dice "x de 3 coronas", el progreso guarda
  `crowns`) y además es checkpoint.
- **Checkpoint** (`Checkpoint`): una caja translúcida con un corazón
  dentro (`PathBuilder.buildCheckpoints`). Si el autor no pone ninguna,
  el nivel trae tres automáticas al 25, 50 y 75 % de la canción
  (`World.AUTO_CHECKPOINTS`; `World.checkpointsOf`).

**Continuar desde un checkpoint** (regla del dueño, 01/10/2026): al morir
con un checkpoint atrás, la tarjeta ofrece **Continuar**. La línea sigue
desde el último checkpoint pasado (caja o corona), pero **con cero
diamantes y cero coronas**: lo recogido antes se perdió al morir, y lo que
quedó atrás ya no se puede recoger. Si se llega al final cuenta como
**nivel completado**, con solo lo recogido en ese último tramo. Después
de continuar, "Reintentar" pasa a "Desde el inicio". El servidor lo
revisa igual (`ReportRun` lleva `from`): tiene que ser un checkpoint real
del nivel (`World.checkpointAt`) al que el jugador llegó en una corrida
aceptada de esta sesión; lo anterior a `from` no cuenta
(`World.collected(..., from)`) y esa corrida no compite por el fantasma ni
verifica un nivel del editor. Reemplaza al "modo práctica" anterior.
Con pruebas (`World.spec`, `Stage.spec`).

**Verificar** (01/10/2026): `EditorStore` (servidor) guarda los datos de
los niveles del editor y los comparte con ProgressService, que ahora
también juzga corridas de niveles del editor que aún no son oficiales.
Si su autor lo completa desde el inicio y el servidor acepta la corrida,
`meta.verifiedAt = meta.updated`; cada guardado nuevo lo borra
(`LevelData.isVerified`). "Hacer oficial" se niega si no está verificado
(los que ya eran oficiales siguen siéndolo). Al ganar probando desde el
editor la tarjeta dice "verificado". Con pruebas (`LevelData.spec`).

**La canción del nivel** (01/10/2026): en Ritmo hay una columna
**Canción**: pegas el número del audio (o su enlace) y "Poner"; se
guardan solo los dígitos (`Rhythm.songId`). Dice si está cargando, cuánto
dura o que no suena (casi siempre: el audio no tiene permiso para este
juego). Antes el editor 3D no tenía forma de elegir la canción.

Cómo subir música propia a Roblox (investigado el 01/10/2026):
Creator Hub (create.roblox.com) → Creations → subir audio, o desde Studio
con el Asset Manager. .mp3/.ogg/.wav/.flac, menos de 7 minutos y de 20 MB;
10 subidas cada 30 días (100 con la cuenta verificada con documento). El
audio queda privado: solo suena en los juegos de quien lo subió; si el
juego es de un grupo, se sube a nombre del grupo o se le da permiso al
juego desde el audio. Recortar el silencio del principio y nivelar el
volumen antes de subir.

#### E6 — Probar y publicar
- Probar desde cualquier segundo (existe), a velocidad lenta, con la ruta
  ideal como fantasma.
- Calibración de latencia del dispositivo.
- Portada del nivel, publicar para la comunidad, marcar oficial,
  importar y exportar.
- Extensiones del núcleo: altura y velocidad por tramo, teletransporte.

### Fase V — Imagen y plaza (decidido el 01/10/2026, maquetas aprobadas)

Maquetas: https://claude.ai/artifact/TAVArvZZEXTUes82d2vv9A (privadas del
dueño). Nombre del juego: **Mixing Line**. Decisiones del dueño:

- **Pantalla de carga** con el logo nuevo, la línea dibujándose sobre el
  camino, porcentaje y pasos reales de carga (aprobada).
- **Modo oscuro** (interruptor en Ajustes): menús oscuros y el lobby de
  noche (cielo oscuro, neón). Los niveles conservan los colores de su mundo.
- **Plaza grande**: un archipiélago. Al centro la plaza del tocadiscos
  (aparición, baldosas que laten, cofre diario) y 9 islas unidas por
  pasarelas: 4 **salas de mundo** (un pedestal por nivel con su maqueta,
  su récord y un círculo para jugar; reemplazan a los portales), tienda
  de líneas, pista de baile y música, salón de la fama, desafío diario y
  taller. Botón **Jugar** siempre visible para no tener que caminar.
- **Líneas (skins)**: antes de jugar se elige la línea con vista previa
  en vivo. Tienda de líneas: unas se compran con **notas** (moneda que se
  gana jugando) y otras se ganan por logros. "Tu avatar corriendo" (el
  avatar con la animación clásica de Roblox en vez de la línea) costará
  Robux: queda para después.

**Hecho: pantalla de carga nueva** (01/10/2026, a probar en Studio).
`ReplicatedFirst/Loading.client.luau` reconstruye la maqueta sobre un
lienzo de 1280 × 720 escalado a la pantalla: logo de Mixing Line (letras
con contorno y relieve, zigzag y diamante, latiendo), el camino
isométrico con la línea recogiendo diamantes hasta la corona y cayendo
al final, el porcentaje con lo que se carga, cuatro pasos reales (Mundo:
`game:IsLoaded`; Música: cola de assets vacía; Escenario: el lobby avisó
`DancingLineReady`; Jugadores) y consejos que rotan. Las figuras (corona,
palomita, diamante) son piezas, no símbolos de fuente. Si el jugador
tiene el modo oscuro, el servidor pone el atributo `DarkMode` al entrar
(`ProgressService`, ajuste `dark`) y la carga pasa a la paleta de noche.

**Hecho: modo oscuro** (01/10/2026, a probar en Studio). Interruptor en
Perfil ("Modo oscuro"), guardado con los ajustes (`_settings.dark`). En
`UI.paletteFor` el fondo del tema se hunde hacia la noche (`UI.NIGHT`) y
paneles y tinta lo siguen solos; `UI.setDark` repinta todo. En el lobby
se aplica `Lobby.nightTheme` (cielo violeta oscuro, luz baja, el neón
destaca; `Theme.apply` acepta `brightness`). Solo cambia la luz en el
cliente de quien lo elige. Los niveles conservan los colores de su mundo.
Con pruebas (`UI.spec`).

**Hecho: la plaza grande** (01/10/2026, a probar en Studio). Ver "El
lobby" más abajo.

**Hecho: líneas, tienda y notas** (01/10/2026, a probar en Studio).
`Skins.luau` (compartido) tiene el catálogo: Clásica (el color de cada
mundo, de todos), Hielo, Menta, Noche, Oro, Neón, Píxel, Cristal y
Arcoíris (con **notas**), Lava (completa la Cueva) y Estrellas (30 coronas)
por logro, y "Tu avatar corriendo" (Robux, **pronto**: no se vende aún).
Cada línea dice su color, material (neón, metal, cristal), transparencia
y color de chispas; el Arcoíris cambia de color en cada tramo.
**Notas**: cada corrida aceptada da `Skins.reward` (completar 20 + 3 por
diamante + 6 por corona; morir, por lo recorrido; morir enseguida no da
nada), también al continuar desde un checkpoint; las cuenta el
**servidor** (`ProgressService`, cartera `_wallet` en el registro). El
cliente las ve por los atributos `Notas` y `Skin`. Remotos `BuySkin`
(comprar con notas o reclamar una de logro) y `EquipSkin`.
`SkinShop.luau` (cliente) es la pantalla de las maquetas: modo **pick**
(botón **Línea** junto a JUGAR: eliges, la ves correr en la vista previa
3D y "Jugar con …") y modo **tienda** (pestañas, comprar, reclamar,
ponérsela; se abre en el mostrador de la sala Tienda o con el botón
Tienda de la plaza). La línea del juego se pinta con la puesta, y las
chispas al girar y al morir, con sus colores. La tarjeta de resultados
dice "+N notas" y la plaza muestra cuántas tienes. Con pruebas
(`Skins.spec`).

**Hecho: cofre diario y desafío diario** (01/10/2026, a probar en
Studio). `Daily.luau` (día = día UTC, igual para todos). **Cofre** (junto
al tocadiscos): una vez al día, notas según la racha de días seguidos
(50, 75, 100, 150, 200, 300, 500); saltarse un día la rompe. **Desafío**
(sala Desafío): cada día un nivel de los del juego y una regla
(completarlo sin continuar, con los 10 diamantes, con 5, o con las 3
coronas si el nivel las tiene); cumplirlo da 250 notas una vez al día.
Registro `_daily = { last, streak, challenge }`; remotos `ClaimChest` y
`GetDaily`; el desafío lo juzga `ProgressService` con la corrida ya
validada. En la plaza: el cofre celebra con la pastilla dorada y el
desafío abre un panel con el nivel, la regla, el premio y el estado del
cofre. Con pruebas (`Daily.spec`).

**Hecho: diseños únicos, personalización por partes y logros**
(01/10/2026, a probar en Studio).
- Se llevan **tres partes a la vez** (`Skins.SLOTS`): **línea** (color,
  material y ahora **patrones**: Caramelo, Eléctrica, Galaxia alternan
  colores por tramo; Fantasma casi invisible), **estela** (partículas que
  deja la punta: Chispas, Nieve, Fuego con luz, Confeti, Polvo de
  estrellas; `Skins.FX`, `Skins.buildFx`) y **cabeza** (un adorno que
  flota y gira sobre la punta: Cubo, Diamante, Halo, Corona;
  `Skins.buildHead`). Cada parte tiene su pieza gratis ("Sin estela",
  "Sin adorno"). En el juego, `home.buildFx` / `home.updateFx` las pegan a
  la punta; la cartera guarda `equipped`, `trail` y `head` y el jugador
  tiene los atributos `Skin`, `Trail` y `Head`.
- **Logros** (`Achievements.luau`, 12): Primer paso, ¡Lo lograste!, Segunda
  oportunidad, Coleccionista, Perfecto, Realeza, Ritmo puro (<40 ms),
  Persistente, Maratonista, Ahorrador, Con estilo, Creador. Cada uno da
  notas y algunos un diseño que **no se compra** (Confeti, Polvo de
  estrellas, Halo, Corona). El servidor lleva contadores (`_stats`:
  corridas, fallos, completados, continuar, notas ganadas, precisión,
  niveles verificados) y lo cumplido (`_achievements`); al cumplir uno da
  el premio y avisa con el remoto `AchievementUnlocked` (pastilla dorada
  en pantalla). La lista con el progreso de cada logro se abre con el
  botón **Logros** de la plaza (modo "logros" de `SkinShop`). Con pruebas
  (`Skins.spec`, `Achievements.spec`).

**Hecho: un solo nivel, el Tutorial** (01/10/2026, decisión del dueño:
los demás niveles los hace él con el editor). `Level01` y `Level02` salen
del juego (guardados en `assets/old-levels/` por si acaso; su escenario
sigue en `assets/scenes/`). `Levels/Tutorial.luau`: tema nuevo
**tutorial** (sala de práctica: suelo claro, cielo lila, cubos de colores
y pizarras con flechas; `Scenery` builder `tutorial`), pasillo, 100 bpm.
Enseña en orden: tocar para girar (cada 4 beats), las flechas del suelo,
diamantes, coronas (`crownTimes`), la caja con corazón (`checkpointTimes`),
más rápido con la música (cada 2 beats), cuatro seguidos y el final. Con
**textos en pantalla** en el momento justo (`hints`), que nunca se pisan.
En la plaza, el tutorial está en el centro del tocadiscos con el letrero
**"Empieza aquí"**, delante de donde aparece todo el que entra. Los
niveles de archivo ahora pueden dar coronas y cajas por segundo
(`World.of`: `crownTimes`, `checkpointTimes`). Con pruebas (`World.spec`).

**Hecho: mejoras del editor** (01/10/2026):
- Marcador **Texto** (Marcadores): un texto en pantalla desde el segundo
  del cursor durante `Duration` (3 s). Se escribe en Cámara y cielo →
  "Texto en pantalla"; mientras se mueve la línea de tiempo se ve arriba
  como lo verá el jugador. En el juego sale en la misma pastilla que los
  textos del tutorial (`Stage.texts`, `Stage.textAt`). Hasta 90
  caracteres (`LevelData.MAX_TEXT`). Los textos de jugadores pasan por el
  **filtro de Roblox** al guardar (obligatorio; los del dueño no).
- **Probar lento**: junto a "Probar aquí", un botón 1x / 0.75x / 0.5x. La
  canción suena más despacio y el reloj del juego la sigue; sirve para
  practicar un pasaje. No cuenta como corrida ni verifica el nivel.

## Estado actual

Funciona (al 04/10/2026, con EL MODELO NUEVO; ver arriba): la simulación
(`Run`) en el juego, en el editor y en el juez del servidor; la línea libre
con caída, triggers de giro, velocidad e impulso; el editor 3D con marcadores
de INICIO y META; un nivel jugable (desde el 05/11/2026, **Primera Luz**;
el Tutorial y Ciudad de Neón se borraron, ver "El primer nivel y la
pantalla de niveles"); cámara isométrica, precisión al ritmo en
milisegundos, cuenta atrás, partículas, caída; menú y plaza; progreso,
notas, logros, cofre y desafío diario validados en servidor; fantasma;
niveles del editor que se comparten por código; guía de giros activable;
diamantes y coronas puestos a mano; checkpoints con Continuar; tarjeta de
resultados validada en servidor.

Pendiente, en fases. Cada fase se cierra con su commit y una nota aquí,
para poder retomar el proyecto en cualquier máquina sin adivinar por dónde
íbamos.

### Bloque 1 — Arte y experiencia (antes de más niveles)

El juego ya funciona; lo que falta es que se sienta como un juego terminado
antes de invertir en niveles y música, que es lo caro. Referencias: las
capturas del original (piano sobre arena, prado con mariposas, cinta blanca
sobre verde) y la regla de siempre: cada cosa que se ve sale de datos.

**Fase A — Fin de partida y diamantes. ✓ Hecha** (ver "Fin de partida y
diamantes"). La muerte no es un corte: la línea
choca o cae, estalla en partículas, la cámara se queda mirando un segundo y
solo entonces entra la tarjeta de resultados con el **porcentaje** del nivel
grande y los **diamantes** recogidos de 10. Cada nivel tiene siempre 10
diamantes, sembrados por `World` (deterministas, con la semilla del nivel)
a lo largo de la ruta; se recogen pasando por encima, y el servidor valida
la recogida recorriendo la corrida igual que valida que sobrevivió. Un nivel
se puede completar sin diamantes, pero la puntuación alta (nivel perfecto)
exige los 10. El progreso guarda el mejor porcentaje y los diamantes por
nivel; el inicio los muestra en la ficha del nivel.

**Fase B — Entrada al juego. ✓ Hecha.** Pantalla de carga propia en
`src/ReplicatedFirst/Loading.client.luau`: quita la de Roblox y pone la
suya (fondo del tema noche con los discos que respiran, la línea
dibujándose sola en zigzag, el título, un consejo que rota y una barra que
mezcla la cola real de assets con un mínimo de 2.2 s). Es autónoma a
propósito —no puede depender de `UI.luau` ni de `Config`, que aún no han
llegado al cliente— y se retira en fundido cuando `LineClient` marca el
atributo `DancingLineReady` al mostrar el menú.

**Fase C — Lobby social. ✓ Hecha** (ver "El lobby"). Una plaza en el
estilo del juego donde los jugadores caminan con su avatar de Roblox. Un
**portal por mundo** (un mundo = un tema), cada uno con su color y un
pedazo de su paisaje; cruzarlo abre la selección de niveles de ese mundo.
Tableros de récords junto a cada portal. Mientras juegas, tu avatar
desaparece del lobby y vuelve al salir, al pie del portal. Todo en un solo
place. Pendiente de pulir en la Fase D: las caras en los tableros, sonido
ambiente de la plaza y el aspecto del menú al abrirse desde un portal.

**Fase D — HUD y pulido. ✓ Hecha** (ver "HUD, pausa y ajustes"). HUD de
partida definitivo (porcentaje, los diez diamantes en fila, nombre del
nivel), menú de pausa con cuenta corta al reanudar, ajustes de música y
guía guardados en el servidor, sonidos de interfaz, entradas animadas
(HUD que se desliza, paneles y pestañas que entran, telón entre lobby y
menú), pantalla de carga v2 (la línea recoge diamantes y cae al terminar,
título letra por letra, barrido de salida), y en el lobby: caras en los
tableros, música ambiente en fundido y la estación Música con
previsualización de canciones.

### Bloque 2 — Autoría de niveles (el corazón del juego)

Diagnóstico honesto al cerrar el Bloque 1: el núcleo rítmico y la tubería
(progreso, fantasmas, comunidad, lobby, HUD) están bien, pero **los
niveles son procedurales** y eso nunca va a parecerse al original, donde
cada nivel es una obra: cosas que suben del suelo en el beat, la cámara
que cambia en el estribillo, el escenario que cambia de color en el drop.
La comunidad puede esperar; sin niveles buenos no hay nada que descubrir.

La herramienta para construir es **Roblox Studio** (mover, escalar,
colorear, agrupar): no tiene sentido rehacer eso dentro del juego. Lo que
Studio no sabe —por dónde va la línea, en qué segundo pasa por cada
esquina, cómo se ata un bloque a la música— lo pone un **plugin propio**.

1. ✓ **Formato de nivel con autoría** (`Stage.luau`). Un nivel del juego
   puede tener un **escenario** construido a mano: un Model en
   `ReplicatedStorage.Scenes` con el nombre del nivel. Sus partes se atan
   a la canción con **atributos** (`Anim`, `At`, `Duration`...), hay
   **claves de cámara** y **claves de cielo** por tiempo, y las partes
   marcadas `Solid` / `Floor` cuentan para el juez (`World`) en cliente y
   servidor. Todo se mueve con el reloj de la canción, nunca por frame.
2. ✓ **Plugin "Dancing Line Tools"** para Studio (primera version, a probar): dibuja la ruta con el
   tiempo de cada esquina y una rejilla de beats, un cursor de tiempo que
   muestra dónde está la línea en el segundo X, un panel para atar la
   selección a la música sin escribir atributos a mano, claves de cámara
   con vista previa desde Studio, y "reproducir desde el segundo X".
3. **Partir `LineClient`** en módulos cuando haga falta sitio (ya se
   agrupan cosas en tablas por el límite de 200 locales). 01/10/2026: hizo
   falta (189 de 200); se ganó sitio agrupando la pantalla de inicio en
   `home` (131). Partirlo en módulos sigue pendiente: la pantalla de
   inicio, ya toda en una tabla, es la primera candidata.
4. **El primer nivel de verdad**, con música propia: giros marcados con
   el editor de tap, escenario en Studio con la ruta dibujada, eventos y
   cámara puestos entre los dos.

5. **Editor dentro del juego, estilo Geometry Dash** (E1 ✓ datos, DataStore,
   oficiales, pestaña Editor, puente con el plugin · E2 ✓ núcleo: cámara
   libre, rejilla, capas, colocar/mover/rotar/escalar, deshacer, guardar,
   probar y volver · E3 ✓ catálogo por categorías, prefabs por referencia
   (`Editor/`, `LevelData.clonePrefab`), colocar encima, barrido ·
   E4a ✓ línea de tiempo (cursor con la canción, marcador de la línea,
   saltar de giro en giro, el escenario se ve como en ese segundo) y
   panel Animación (las `Anim` de `Stage` sobre la selección, "Segundo"
   = el cursor, duración, suavizado, desde dónde, velocidad/amplitud,
   "Ver") · E4b ✓ "Probar aquí" (la corrida arranca en el segundo del
   cursor y no se reporta), claves de cámara y de cielo desde el catálogo
   ("Cámara y cielo") con sus propiedades, y "Cám. juego" para ver por la
   cámara del jugador en ese segundo · E4c ✓ grupos (número, "Elegir el
   grupo") y triggers (marcador con "grupo →" + animación; `Stage`
   admite varias animaciones por objeto ordenadas por segundo; **pendiente
   confirmar con el usuario cómo se usa**) · P1 ✓ interfaz reorganizada
   como Geometry Dash (ver "La interfaz del editor") y cámara con I/O +
   Shift · E5 pendiente: partículas, sonido, animar prefabs, seguir,
   zonas. Pulido pendiente: gizmos de arrastre, filtros de selección,
   iconos 2D para las fichas, menú y navegación del juego. Solo para
   cuentas en `Config.editors`, verificado en el servidor). Catálogo de
   piezas prefabricadas + rejilla de 2 studs + capas de altura, pestañas
   Construir / Editar / Borrar / Ritmo / Triggers / Probar / Ajustes.
   Grupos y triggers (los `Anim` de `Stage`, más cámara y cielo) que se
   compilan a atributos al jugar. Nivel = JSON en DataStore
   (`{ meta, turns, objects, triggers, keys }`), reconstruido por
   `SceneData.build` en cliente y servidor; "oficial" lo marca un
   administrador y exige haberlo completado una vez. Studio queda como
   taller de prefabs (lo construido con el plugin aparece en el catálogo).
   Persistencia: lo construido en Play NO son instancias sino DATOS en un
   DataStore (con "Enable Studio Access to API Services"), asi que se
   guarda desde Studio y desde el juego publicado en cualquier dispositivo;
   el plugin importa/exporta niveles entre el DataStore y el place
   (`ReplicatedStorage.LevelData`) para versionarlos en git.
   Catalogo previsto: basicos con dimensiones/material/color libres,
   estructuras parametricas, props por mundo, prefabs de Studio con
   animaciones nombradas (el "monstruo" de GD), criaturas con rig,
   pickeables (diamantes a mano, coronas/checkpoints, secretos), objetos
   que matan, suelo que cae, plataformas moviles, portales de
   teletransporte, marcadores (start pos, checkpoint, camara, cielo, zona).
   Triggers previstos: mover, rotar, escalar, transparencia, activar/
   desactivar, latir, color, encadenar (spawn), seguir, sacudir, animar
   prefab, detener, camara, cielo/luz, particulas, sonido, velocidad por
   tramo, checkpoint, zona, "al pasar". Practica con checkpoints; pruebas
   de audio con tap tempo y offset.
   Fases: E1 datos+DataStore+oficial · E2 nucleo (camara libre, rejilla,
   capas, transformar, deshacer) · E3 catalogo, materiales, seleccion
   multiple, copiar/pegar · E4 grupos y triggers, camara, cielo, linea de
   tiempo · E5 particulas, sonido, animar, seguir, zonas · E6 pickeables,
   checkpoints, practica · E7 Ritmo, ajustes, portada, publicar/verificar,
   importar/exportar · E8 nucleo ampliado (altura por tramo, velocidad por
   tramo, teletransporte).

### Bloque 3 — Comunidad

1. **Descubrir niveles**: lista de los mejores y los nuevos, con
   moderación (propuesta: lista abierta con reportes; un nivel con N
   reportes se oculta de la lista pero sigue accesible por código).
2. **Manejar tus niveles publicados**: borrarlos o reemplazarlos.
3. **Carrera en vivo** contra otro jugador (sala de espera y cuenta atrás
   compartida).

## Autoria de niveles: escenarios y el plugin

> **Retirado el 04/10/2026.** El plugin dibujaba rutas, y ya no hay rutas
> (ver "EL MODELO NUEVO"). Se borró `plugin/`; lo de abajo queda como historia.

Un nivel del juego puede tener un **escenario** construido a mano: un
Model en `ReplicatedStorage.Scenes` con el nombre del nivel (o el que diga
`level.scene`). `Stage.luau` lo clona junto al camino y lo anima con el
reloj de la cancion segun **atributos** de sus partes (o de un Model
entero, que se mueve junto):

- `Anim` (`rise`, `drop`, `appear`, `vanish`, `slide`, `grow`, `spin`,
  `pulse`, `bob`), `At` (segundo), `Duration`, `Easing`, y segun el caso
  `From`, `Speed`, `Amplitude`.
- `Solid = true`: chocar mata (una caja en XZ; si ademas sube o aparece,
  solo mata desde su `At`). `Floor = true`: es suelo. Los lee `World` en
  cliente y servidor, asi que lo construido cuenta para el juez.
- Claves: una parte con `CameraKey = true` (`At`, `Offset`, `LookAhead`,
  `Fov`, `Blend`) o `SkyKey = true` (`At`, `Fog`, `Ambient`, `Blend`).
  Entre claves se interpola durante `Blend`.

No hay estado acumulado: en cualquier instante t el escenario se ve igual,
se llegue como se llegue. Por eso reintentar, pausar y previsualizar desde
el segundo X funcionan solos.

**El plugin "Dancing Line Tools"** vive en `plugin/` y se compila con:

```bash
rojo build plugin.project.json -o "%LOCALAPPDATA%RobloxPluginsDancingLineTools.rbxm"
```

Studio carga los plugins de esa carpeta y los recarga al cambiar el
archivo. Aparece en la pestana **Plugins → Dancing Line → Herramientas**.
Lee los modulos del juego desde el propio place (sincronizado por Rojo), asi
que dibuja exactamente lo que el juego construye. Pestanas: **Ruta**
(elegir nivel, dibujar la ruta con el segundo de cada esquina, una marca
por beat y los diamantes; abrir/guardar el escenario), **Tiempo** (cursor:
segundo, beat, donde esta la linea; escuchar desde ahi; camara del juego),
**Objeto** (atar la seleccion a la musica y previsualizarla en Studio),
**Camara** y **Cielo** (claves; "Usar la vista actual de Studio" toma la
camara que tengas puesta), **Probar** (Play entra directo al nivel desde
el segundo del cursor, por atributos `DL_Preview*` del Workspace) y **?**
(el flujo paso a paso).

El escenario se edita a la vista en `workspace.DancingLineEdit` y se
guarda de vuelta a `Scenes`; si se le da a Play con el escenario abierto,
`GameSetup` lo guarda solo y quita la ruta dibujada. El place (`.rbxl`)
es donde viven los escenarios: commitealo cuando cambie uno.

## Editor del juego (Bloque 2, E1)

Un nivel del editor es **datos** (`LevelData.luau`): `{ version, meta,
turns, objects }`, con objetos `part` (forma, posicion, rotacion, tamano,
color, material, transparencia, grupo, atributos de `Stage`) o `model`
(grupo de partes que se anima junto). `LevelData.sanitize` reconstruye
desde cero lo que llega de un cliente (topes: 4000 objetos, 6000 partes,
1500 giros); `LevelData.buildModel` levanta el Model que `Stage` anima y
`World` juzga, identico en cliente y servidor; `Stage.find` lo cachea por
id y marca de tiempo. `objectsFromModel` convierte un escenario de Studio.

`EditorService` guarda en DataStore (`DancingLine_EditorLevels_v1` por
nivel, `DancingLine_EditorIndex_v1` por cuenta, `DancingLine_Official_v1`
el indice de oficiales). Solo las cuentas de `Config.editors` pueden
guardar, borrar o marcar oficial; cada remoto lo comprueba. Los oficiales
se registran en `Chart` al arrancar (el lobby espera `OfficialsLoaded`
para contarlos), llegan a los clientes ligeros por `GetOfficialLevels` y
el escenario se pide con `EditorLoad` al ir a jugar.

En el juego, la pestana **Editor** (inicio y plaza, solo para editores)
lista tus niveles: crear a partir del nivel elegido, jugar, hacer oficial
(aparece en Niveles y en el portal de su mundo), borrar. En el plugin, la
pestana **Editor** exporta el nivel elegido + su escenario al DataStore
(id fijo `e<usuario>_<nivel>`) e importa uno al place para retocarlo.
Para que funcione desde Studio: Game Settings → Security → Enable Studio
Access to API Services.

### La línea de tiempo y las animaciones (E4a)

Abajo del editor hay un **cursor de tiempo** con la canción del nivel:
reproducir/pausar (Espacio), saltar al giro anterior/siguiente (`,` y
`.`), un deslizador por toda la canción y "ir a" un segundo. Un bloque del
color de la línea marca dónde estaría la cabeza en ese instante (la misma
regla de `PathBuilder`: tramos por tiempo × velocidad) y el escenario se
coloca como se vería entonces con `Stage.attach`/`Stage.update` sobre las
mismas instancias que se editan. Regla de oro: **antes de editar o de
derivar datos, todo vuelve a su pose base** (`Stage.reset` en
`serialize`/`copySelection`), y el frame siguiente se vuelve a registrar
(`stageDirty`); así nunca se guarda ni se mueve una pose animada.

En **Editar → Animación con la música** se elige qué hace la selección
(las `Anim` de `Stage`: sube, cae, aparece, se esfuma, desliza, crece,
gira, late, flota), el **segundo** en que ocurre (al elegir la animación
toma el del cursor; "Usar el cursor" lo vuelve a poner), cuánto dura,
el suavizado, desde dónde llega (desliza), velocidad y amplitud (gira,
flota), y "Ver" reproduce desde un segundo antes. Los atributos van en
el objeto entero (la parte o el Model), que es lo que `Stage` anima; el
juez (`Stage.judge`) hereda la animación del Model para las partes
sólidas de dentro.

### Cámara, cielo y probar desde el cursor (E4b)

En el catálogo, **Cámara y cielo** tiene dos marcadores (esferas que en
el juego son invisibles): la **clave de cámara** nace en el segundo del
cursor con la cámara del juego (`Offset`, `LookAhead`, `Fov`, fundido
1.5 s) y se ajusta con "Tomar de la vista del editor" (el `Offset` pasa
a ser donde está la cámara libre respecto a la línea en ese segundo) o
con más alta/baja/lejos/cerca; la **clave de cielo** nace con el fondo y
la luz del tema y toma el color elegido en la paleta como fondo o luz.
El botón **Cám. juego** de la barra de tiempo enseña lo que verá el
jugador en ese segundo (misma fórmula que `LineClient`: `lookAt(cabeza +
offset, cabeza + LOOK_DIR × lookAhead)` con `Stage.camera`), y las
claves de cielo se aplican al editor con `Stage.sky` (si se quitan
todas, vuelve el tema). **Probar aquí** guarda y arranca la corrida en
el segundo del cursor (el `previewStart` de la vista previa del plugin);
esas corridas no se reportan al servidor.

### La interfaz del editor (P1)

Organización de Geometry Dash con el acabado limpio de Dancing Line
(paneles del tema, esquinas 12, fichas con fondo suave y acento al
elegir). Todo en `buildUI` de `Editor/Interface.luau`, dentro de la tabla `ui`:

- **Barra superior**: Deshacer · Rehacer · ? · **Guía** | nombre del
  nivel | Guardar · Probar · Probar aquí · velocidad (1x/0.75x/0.5x) ·
  Salir.
- **Guía paso a paso** (`Editor/Tour.luau`, botón Guía; nunca sale sola):
  29 pasos que recorren todas las herramientas. Oscurece la pantalla menos
  lo que explica, lo marca con un borde que late y pone al lado una
  tarjeta con Atrás / Siguiente / Salir (← → Esc). Algunos pasos cambian
  de modo o de pestaña para enseñar lo de dentro; al salir vuelve al modo
  en que estabas. Los objetivos se buscan por `Name` (Interface nombra
  lo que la guía señala: `Undo`, `Save`, `Mode_build`, `Tab_anim`,
  `Timeline`...), así que si un botón se mueve la guía lo sigue
  encontrando. Mientras está abierta, las teclas son de la guía.
- **Descripciones al pasar el ratón** (`tip` en Interface, `S.tip`): qué
  hace cada botón y su atajo, en una pastilla que sigue al ratón.
- **Columna izquierda**: los modos **Construir / Editar / Borrar** (1, 2,
  3), la pista del modo y la vista: rejilla, capa ▼▲, paisaje.
- **Columna derecha**: acciones sobre la selección (Copiar, Pegar,
  Duplicar, Borrar, Soltar, Centrar) y qué hay elegido.
- **Dock inferior** con pestañas que cambian con el modo. Construir: una
  pestaña por categoría (Básicos, Estructuras, Bosque, Noche, Cueva,
  Desierto, Marcadores, Mis prefabs) con las piezas en fichas de 6
  columnas. Editar: **Transformar** (mover, rotar, tamaño, sólido/suelo),
  **Organizar** (ver abajo), **Animar** (animación, cuándo, detalles),
  **Grupo y trigger**, **Cámara y cielo** (se abre sola al elegir una
  clave) y **Color y material**. La pestaña se recuerda por modo
  (`S.category`, `S.editPage`).
- **Con el ratón** (`Editor/Gizmo.luau`, en Transformar: Mover · Girar ·
  Tamaño · Nada). Sobre la selección aparecen flechas (mover, en los ejes
  del mundo y a pasos de rejilla), aros (girar alrededor del centro, de
  15° en 15°) o flechas en las caras (tamaño: solo con UNA parte suelta,
  en sus propios ejes; la cara contraria no se mueve). Un arrastre entero
  es un solo Ctrl+Z. Por defecto, Mover. Dos reglas:
  - Mientras se arrastra, el escenario se queda en su pose base
    (`S.holdPose`, ver `Timeline.poseScene`): si la línea de tiempo
    animara la pieza a la vez, `Stage` volvería a escribir la pose que
    registró y la pieza no se movería (o volvería atrás al soltar).
  - Con el ratón sobre una flecha (`S.gizmoHover`, de `MouseEnter`) el
    clic es del gizmo: `Input` no elige ni empieza un barrido. Soltar en
    cualquier sitio termina el arrastre.
  Si en Studio algo no responde: lo primero a mirar es si las flechas
  reciben el clic (deberían: van dentro del ScreenGui del editor, en
  PlayerGui) y si `S.gizmoHover` se enciende al pasar por encima.
- **Organizar** (`Editor/Arrange.luau`), todo sobre la selección y todo
  se deshace con Ctrl+Z:
  - *Repetir*: N copias en fila hacia ±X, ±Z o arriba, cada una pegada a
    la anterior más un hueco; o una rejilla N×N en el suelo. Quedan
    elegidas la original y las copias, para mover la fila entera.
  - *Alinear* en X, Y o Z: el borde menor, el centro o el borde mayor de
    cada pieza con el de toda la selección (Y: abajo/arriba).
  - *Repartir* en X o Z con huecos iguales (los extremos no se mueven) y
    *Espejo* en X o Z: un reflejo de verdad en el plano del centro de la
    selección (las rampas miran al otro lado; un Model se refleja pieza
    por pieza, un prefab entero).
  - *Copiar estado / Pegar estado* (columna derecha, Ctrl+Shift+C/V),
    como en Geometry Dash: los atributos de una pieza (animaciones,
    grupos, canal, sólido/suelo, lo que hace un marcador) y su color y
    material pasan a lo elegido sin moverlo ni cambiarle la forma.
  - *Elegir*: todo, invertir, iguales (lo que se llama igual, es decir,
    la misma ficha del catálogo) y *A la línea*: el centro de la
    selección va a donde pasa la línea en el segundo del cursor (la
    altura no cambia). Es la forma rápida de poner un obstáculo en un
    golpe de la música.
- **Línea de tiempo** justo encima del dock.

Pantalla táctil (`Editor/Touch.luau` + `Input`): tocar es un clic; un
dedo orbita; dos dedos desplazan; pellizcar acerca o aleja. Un toque solo
cuenta si es corto, quieto y con un dedo, para que orbitar no coloque
nada al soltar. Los puntos de pantalla van siempre en coordenadas de
`GetMouseLocation` (los de un dedo se convierten sumando la franja de
arriba de Roblox), y el ratón y el dedo terminan en la misma función,
`clickAt`.

Cámara libre: WASD desplaza, **I/O sube y baja**, **Shift acelera ×3**,
Q/E gira, rueda acerca **hacia donde apunta el ratón** (el punto bajo el
cursor no se mueve; hasta `MAX_ZOOM`, 2500 studs), botón derecho orbita,
botón central desplaza. **G** encuadra el nivel entero (`frameLevel`),
**F** encuadra lo elegido (centro y distancia justa; también **doble
clic** sobre una pieza) y **H** pliega el dock (Tab no: Roblox lo
reserva). **Seguir línea** (botón en Vista o **L**): al reproducir, la
cámara va con la cabeza de la línea.

Comodidad (01/10/2026): la cámara usa el tiempo **real** del frame (antes
asumía 60 fps: a 30 iba a la mitad y a 144 al doble) y su suavizado
también; con **Ctrl** apretado WASD no mueve la cámara (antes Ctrl+S
guardaba y además la tiraba hacia atrás). Atajos nuevos: Ctrl+D duplicar,
Ctrl+A elegir todo, flechas con Shift (×4) o Alt (fino), [ ] capa, P
probar, Shift+P probar aquí, Shift + , . de beat en beat, Inicio / Fin.
Están en la ayuda (?) y en la guía.

**Probar dentro del editor** (`Editor/Playtest.luau`, 01/10/2026), como
en Geometry Dash: "Probar aquí" (o **P**; Shift+P desde el principio)
juega sin salir del editor, desde el segundo del cursor y con lo que hay
en la escena ahora (sin guardar: `Actions.collectData`). La interfaz se
esconde (queda una barra con Detener), la cámara es la del juego y se
juzga igual que en el juego (`World`: salirse, obstáculos, sólidos del
escenario, con un id propio para que `Stage` rehaga su caché). Clic,
toque, Espacio o ↑ giran; Esc o P paran. La barra dice la precisión de
cada giro. Al morir o terminar vuelve el editor un segundo antes de ese
punto, con la cámara ahí, el resumen (porcentaje, diamantes, coronas) y
la línea que hiciste dibujada con una **marca roja** donde moriste (se
borra en la siguiente prueba o al salir). La velocidad de prueba vale
también aquí. No cuenta ni verifica: para eso está **Probar**, que juega
en el juego de verdad.

Más comodidad (01/10/2026):
- **Resaltado bajo el ratón**: en Editar y Borrar, un contorno fino (blanco
  o rojo) marca la pieza que vas a tocar antes de tocarla.
- **Vista jugador** (botón o **V**): cuatro barras doradas en el suelo con
  lo que abarca la cámara del juego en el segundo del cursor
  (`Timeline.drawPlayerView`).
- **Marcas de golpe** (**K**, Shift+K quita; botones en Ritmo): segundos de
  la música que no son giros, para atar animaciones a un golpe. Se ven
  verdes en la línea de tiempo, Ctrl + , . salta entre ellas, entran en
  el historial y se guardan (`meta.beats`, `LevelData.cleanBeats`).
- **Detectar golpes** (Ritmo → "Detectar golpes"): suena la canción desde
  el cursor y el editor anota su volumen (`PlaybackLoudness`) cada frame;
  al parar, donde el volumen salta sobre su media reciente
  (`Rhythm.detectOnsets`, con pruebas) quedan **marcas de golpe**
  (cuantizadas si está encendido), en un solo Ctrl+Z. "Golpes → giros"
  las convierte en giros. Es un borrador para corregir a mano.
- **Posiciones de cámara**: Ctrl+Shift+1..4 guarda, Ctrl+1..4 vuelve.
  Junto con Seguir línea y Vista jugador, se recuerdan al probar y volver.

Dos reglas que se ganaron a pulso:

- **El centro óptico no es el centro de la pantalla.** La barra de arriba
  y el dock de abajo tapan franjas, así que `cameraCFrame` desplaza la
  cámara por su eje vertical lo que haga falta (`blockedPixels` →
  studs/píxel según distancia y campo de visión) para que lo que miras
  caiga en el hueco libre y no detrás del dock.
- **La niebla del tema es para la cámara del juego, no para el editor**
  (`applyFog`): va pegada a la línea, así que a 70+ studs lo blanquea
  todo. Con la cámara libre se aleja (FogEnd 6000, atmósfera casi nula) y
  con "Cám. juego" vuelve `Theme.apply`, que es lo que verá quien juegue.

Al añadir un botón a la línea de tiempo hay que descontar su ancho del
tamaño del deslizador, o el último se sale del panel y queda debajo de la
columna derecha, donde no se puede pulsar.

### Grupos y triggers (E4c)

Como en Geometry Dash, una pieza pertenece a un **grupo** (un número
1..9999, atributo `Group`, el `g` de los datos); en Editar, "Grupo nº" lo
asigna a la selección y "Elegir el grupo" selecciona todo lo que lo
tiene. Un **trigger** es un marcador (`Target` = número de grupo,
invisible en el juego) con la misma rejilla de animaciones y el mismo
"Segundo": `Stage.attach` lo aplica a cada objeto del grupo, así que una
pieza puede subir a los 10 s por un trigger, latir por otro y esfumarse
por un tercero, además de su animación propia.

Regla del motor para que eso funcione (`Stage.update`): los ítems se
ordenan por segundo; las animaciones de **entrada** (sube, aparece,
crece, desliza) escriben siempre (antes de su segundo el objeto está
escondido) y al entrar dejan el objeto visible; las de **salida** (cae,
se esfuma) y las **continuas** (gira, late, flota) no tocan nada hasta su
segundo. Un objeto que tenga alguna de estas últimas, o varias
animaciones, parte cada frame de su pose base (`stage.resets`). El juez
(`Stage.judge`) da a los sólidos sin animación propia la ventana del
grupo: mortal desde el primer trigger de entrada hasta el primero de
salida. Verificado con un script temporal en el servidor (rise@10 +
vanish@30: escondido a los 5 s, en su sitio a los 20, esfumado a los 35,
juez `from=10, until=30`).

## Arte e interfaz

Siguiendo las capturas del Dancing Line original (fuentes: [wiki](https://dancingline.fandom.com/wiki/Dancing_Line_Wiki),
[coronas](https://dancingline.fandom.com/wiki/Crowns), [menú de niveles](https://dancingline.fandom.com/wiki/Level_Menu)).

**La línea** es una barra continua, mate, de un solo color, de sección
**cuadrada** (`lineWidth` = `lineHeight`): así al girar 90° las esquinas forman
una L perfecta. No hay "cabeza" aparte: el frente de la barra es la cabeza. La
regla de la esquina, que vale igual para el camino: el tramo que **termina** se
queda con el cubo completo de la esquina y el que **empieza** arranca detrás de
esa cara. Dos cajas que se tocan, nunca tres que se atraviesan (así se veía
antes, con una pieza de unión y un tramo tintado). Al morir, el tramo activo se
desprende y **cae rotando al vacío** con física real — el único momento en que
la línea toca la física; el movimiento normal sigue siendo matemático desde el
tiempo de la canción. Esa decisión NO se negocia por ningún prompt que diga
"velocidad × deltaTime".

**Temas**: un nivel elige un lugar por nombre (`theme = "bosque"`). El cielo de
color liso se logra con la `Atmosphere` densa y sol y estrellas apagados,
porque Roblox no tiene "cielo de color". `Scenery` construye el lugar desde el
mismo `World` que juzga la partida: en un pasillo, suelo infinito con cosas a
los lados; en un campo, la meseta **exacta** que se puede pisar (dibujada por
filas de celdas para que ninguna losa se solape con otra), los árboles con los
que de verdad se choca, y encima lo que le da vida y no se toca: matas, flores
de colores, mariposas que vuelan en círculos batiendo las alas, nubes que
derivan. Todo con semilla fija. Lo animado lo mueve un solo `Heartbeat` por
escena que se desconecta al destruirla.

**La pantalla de inicio** es la del original adaptada a Roblox: arriba tu
avatar y cuántos hay en el servidor; en el centro un **diorama 3D real** del
arranque del nivel (un `ViewportFrame` con el mismo generador del juego),
girando sobre una sombra; debajo, fichas que salen de los datos del nivel
(número, lugar, duración, dificultad por giros por minuto o "Campo abierto",
completado), el título en el color de la línea, y la mejor corrida con la
**cara** de quien la dejó. Pestañas abajo: Niveles · Comunidad · Récords ·
Perfil.

**La paleta sigue al tema** (`UI.paletteFor`): fondo, paneles, botones y
tinta salen del color de fondo del nivel elegido y del color de su línea. Sobre
un fondo claro los paneles son el fondo aclarado hacia blanco, como vidrio
esmerilado; sobre uno oscuro, el fondo apenas más claro; el acento es siempre
la línea. No hay ningún negro fijo: un panel negro sobre un prado era lo que
rompía la armonía. Cada elemento que quiera seguir el tema se registra con
`UI.bind` (botones por `role`, textos por `tone`) y `UI.setTheme` los repinta
al cambiar de nivel. Detrás de todo derivan unos discos apenas más claros que
el fondo, para que la pantalla respire.

Todo el vocabulario visual vive en `UI.luau`: fuente redondeada gorda para
títulos, paneles, botones con hover, cajas de texto. Cambiar la fuente o el
radio de esquina es tocar un número.

### La interfaz pastel (05/10/2026): botones que se sienten

El dueño pidió una "super mejora de diseño": botones pastel, animados, con
sonido, y que todo quepa en cualquier dispositivo. Lo que se hizo, todo en
`UI.luau` para que valga en todas las pantallas:

- **La pastelería (`UI.pastel`)**: ocho tintes fijos (rosa, durazno,
  mantequilla, menta, cielo, lila, coral, nube). Cada uno trae relleno,
  brillo de arriba, "labio" (el canto oscuro de abajo) y tinta. No siguen
  al tema: un botón menta es menta de día y de noche, y cada botón se
  reconoce por su color.
- **La pastilla (`UI.tile`)**: el botón grande del juego. Labio abajo, cara
  con degradado, media luna de brillo arriba, un **brillo que pasa** cada
  pocos segundos (`UI.shine`) y, en LA acción de la pantalla, un **aro que
  late** (`UI.pulse`). Al apretar, la cara baja hasta el labio. Icono emoji
  arriba y texto abajo, o en fila (`layout = "row"`). `UI.retint` le cambia
  el color (la pestaña elegida) y `UI.setTileText` el texto.
- **El rebote (`UI.juice`)**: todos los botones (también los de antes,
  `UI.button`) crecen un poco al pasar el ratón o el mando, se encogen al
  apretar y vuelven con rebote de goma. En pantallas táctiles no hay "pasar
  por encima" (se quedaría grande). En el editor solo el apretón: es una
  herramienta con cien botones.
- **Sonidos**: tic al pasar por encima (`UI.hover`, con freno para no
  ametrallar), clic al tocar y "pop" al abrir (`UI.whoosh`). Los ids son
  audios gratis del Creator Store y están en `Config.sounds` (`uiHover`,
  `uiClick`, `uiOpen`; y `reward`, `fanfare`, `welcome`, `splash`, `reel`
  para lo nuevo). Si uno deja de sonar, se cambia el id ahí.
  `Config.sounds.click` sigue siendo el del metrónomo del editor.
- **Cualquier pantalla (`UI.fit`)**: cada grupo se diseña a tamaño de PC y
  un UIScale llamado "Fit" lo encoge entero en móvil o tableta (con un
  mínimo para que se pueda tocar). `UI.pop` y `UI.enter` saben de él: si un
  panel tiene "Fit", la animación vuelve a su tamaño de pantalla, no a 1.
- Los menús tienen el acento **en pastel** (la línea aclarada un 22 %), los
  paneles un degradado suave de arriba abajo, y esquinas un poco más
  redondas (16).

**La plaza** (`LineClient`, tabla `lobbyUI`): arriba a la izquierda **tu
tarjeta** (cara, nombre, notas en una pastilla amarilla con un "+" que
lleva a la tienda premium, y cuántos hay); a la izquierda, en el centro,
la **rejilla de pastillas** (Tienda, Premium, Logros, Récords, Comunidad,
Perfil y Editor), que en el móvil no choca con el joystick ni con el
salto; abajo al centro **JUGAR**, grande y latiendo, y al lado **Bailar**.
Al entrar a la plaza aparecen una tras otra con rebote (`lobbyUI.popIn`).

**El menú de niveles**: manchas pastel que derivan y notas musicales (♪ ♫)
que suben despacio por el fondo; las fichas del nivel, cada una de su color
con su canto; el título más grande con un filo suave; JUGAR menta latiendo,
Línea rosa, flechas redondas; la barra de pestañas con iconos, y la elegida
toma su color (Niveles menta, Comunidad cielo, Récords mantequilla, Perfil
durazno, Editor coral). El botón de volver es "🏠 Plaza". Pausa y
resultados: Continuar/Reintentar en menta, Continuar desde checkpoint en
mantequilla, Menú en nube; las tarjetas se encogen en el móvil.

### La bienvenida (05/10/2026)

Al entrar al juego, cuando la pantalla de carga se retira (marca el
atributo `LoadingDone` en el jugador), `Welcome.luau` monta su propia
ScreenGui encima de todo: la pantalla se oscurece un poco, gira un halo
con los cinco pastel, cae confeti, y en el centro aparece **tu propio
personaje** saltando a escena y **saludándote con la mano** (una copia de
tu avatar en un ViewportFrame con WorldModel, raíz anclada y la animación
de saludo de Roblox: el emote de R15 o la clásica de R6), con una manita 👋
que se mece al lado. Debajo, un **letrero de cinta rosa** con
"¡Hola, <tu nombre>!" que entra **letra a letra** con rebote, el subtítulo
"Te damos la bienvenida a Mixing Line ♪" y un botón "¡A jugar!" que late.
Se va solo a los 10 s, al tocar el botón o al tocar fuera. Una vez por
sesión. Si el avatar no carga a tiempo, sale la foto de tu busto. Suena
`Config.sounds.welcome`.

### La Torre del Ritmo: parkour con premio (05/10/2026)

Al sur del pueblo, pasada la avenida de árboles, con su sendero de grava
desde el hueco entre el Desafío y el Taller (`Lobby.PARKOUR`). Una
columna blanca con anillos de colores y, alrededor, una **espiral de 21
escalones** en los seis pastel (`Lobby.PARKOUR_STEPS`: tipo, ángulo,
altura, radio): bloques de 5×5, bloques pequeños de 3×3, postes redondos,
dos pasarelas finas, una **escalera de rejilla** (TrussPart) que se trepa
hasta un descansillo con cartel "¡Mitad!", y un salto largo. 77 studs de
alto: si te caes, abajo otra vez. "No tan fácil": una prueba exige que
todos los saltos se puedan hacer con el salto normal de Roblox, pero que
al menos 8 sean largos, y que ningún escalón tape a otro.

Arriba, la **meta**: un disco dorado con barandilla (con dos huecos: el de
llegada y el de bajar), una **nota musical gigante** que brilla, y la
nube "**Bajar ⬇**" que te deja otra vez en la salida. Abajo, el arco
"TORRE DEL RITMO" y un cartel con el premio.

- **Cronómetro**: al pisar la salida aparece arriba un reloj lila; al
  llegar arriba se muestra tu tiempo. Si te alejas de la torre, se apaga.
- **El premio lo decide el servidor** (`Minigames.parkour`, remoto
  `ClaimParkour`): mira que tu personaje esté de verdad sobre la meta. La
  primera cima de tu vida da **120 notas**; después, **30 notas** cada 10
  minutos (antes, solo el aviso de cuánto falta). Se guarda en `_parkour`
  (`last`, `count`).
- **La celebración** (`LobbyGames.celebrate`, la usan todos los
  minijuegos): una tarjeta mantequilla con el icono que se mece, el título,
  tu tiempo y las notas contando hacia arriba, confeti y fanfarria.

El cliente de los minijuegos es `LobbyGames.luau`: LineClient le pasa cada
disparador que se pisa y cada frame en la plaza. Los adornos al azar del
parque no caen sobre la torre ni su sendero (`Lobby.ZONES`, que mira
`freeSpot`, también para los árboles de la avenida).

### Pantalla negra al entrar (05/10/2026, arreglado)

Al probar la gran mejora, tras la pantalla de carga todo quedaba negro.
Causa: Rojo no había aplicado el último cambio de `default.project.json`
y faltaban los remotos `FishCast` y `ClaimTutor`; `ProgressService` los
esperaba con `WaitForChild` y se quedaba colgado sin contestar
`GetProgress`, así que el cliente nunca terminaba de arrancar. Ahora
`ProgressService` crea el remoto que falte (y avisa en Output). Si pasa
algo parecido: reconectar Rojo en Studio (Disconnect y Connect).

### Arreglos del 06/10/2026 (lo que vio el dueño)

- **Sin fantasmas**: el fantasma de la mejor corrida de otro jugador se
  quitó (`Config.showGhost = false`; no se pide ni se pinta).
- **El texto "Friend" al empezar un nivel**: los avatares de los amigos se
  llamaban "Friend1…" y Roblox podía pintar ese nombre; ahora se llaman
  "Amigo1…", su Humanoid no enseña nombre, y mientras se juega un nivel
  los amigos de la plaza se quitan del mundo (`LobbyNPCs.setActive`).
- **La pesca no servía**: la lista de disparadores de la plaza se hacía
  una vez al entrar y, con StreamingEnabled, el muelle (lejos) aún no
  había llegado. Ahora la lista es viva (`Lobby.triggerOf`, y LineClient
  apunta cada disparador que llega y quita el que se va). Además es más
  fácil: zona verde casi el doble, aguja lenta y constante, 3 intentos y
  6 s mientras pica.
- **Sin botón de Bailar** (Roblox ya trae sus emotes).
- **Textos flotantes más pequeños**: título y nombre VIP (TitleTags),
  nombres de los amigos, el del tendero y el cartel del Tutorial.

### El parque, tercera vuelta (06/10/2026)

- **Pared invisible**: un anillo de 72 paredes que nadie ve, a 6 studs del
  borde del césped (`EdgeWall`): nadie se tira del mapa.
- **Árboles sin amontonarse**: cada árbol que se pone se apunta y ninguno
  cae a menos de 12 studs de otro (arboledas, avenida y sueltos).
- **Caminos orgánicos** (`gravelPath`): losas redondas de grava que se
  solapan, de tamaños y tonos un poco distintos, que serpentean un pelo,
  con guijarros sueltos; en todos los senderos (jardines, torre, academia,
  puerta). Se quitaron las franjas de corte rectangulares.
- **El lago de verdad**: agua de **Terrain** de Roblox, radio 44 (antes
  30) y 16 de hondo, para nadar. El servidor le abre al suelo del parque
  un agujero redondo con CSG (`SubtractAsync`) y lo llena de agua con
  lecho de arena (`lakeWater`); si no se puede (pruebas en Lune), queda un
  estanque de cristal. Playa en anillo, un muelle largo hasta casi el
  centro con la pesca en la punta, juncos en la orilla, nenúfares y barco
  flotando, sauces y rocas alrededor. Lo que se pone al azar aparta más al
  lago (`freeSpot`), y el paseo de los amigos se para en la orilla.
- **El sol**, amarillo y vivo: núcleo amarillo con centro claro, doce
  rayos que giran despacio (en el plano que mira al parque) y halos
  dorados que laten.
- **Pájaros variados**: bandadas en V, pajaritos de colores bajos y
  nerviosos, gaviotas sobre el lago, golondrinas en zigzag y un águila
  grande y sola, casi planeando (cada pájaro con cabeza y puntas de ala de
  otro color). Y cinco patos en el lago.
- **Prueba tu canción** (escenario): en el panel de música, una caja para
  pegar el número de un audio, Escuchar / Parar, barra y tiempo. Suena
  solo para quien lo pone; si el audio no carga avisa ("¿es público?").
  Para probar canciones antes de usarlas en el editor.
- **El cofre diario, rehecho**: cofre del tesoro sobre un pedestal con
  anillo de neón, madera con bandas y esquinas doradas, tapa redondeada
  con cerradura y gema, luz cálida y destellos. Al reclamarlo la tapa se
  abre sobre su bisagra y saltan monedas (`lobbyUI.animateChest`).
- **Los amigos, más y con cosas que hacer**: pasean hasta 9 a la vez (eran
  4) de 20 preparados; quien tiene pocos amigos ve también VISITANTES
  (avatares de colores con nombre, hasta 12 en total; LobbyService). En
  algunas paradas hacen algo (`act` en `Lobby.WALKERS`): en la fuente, el
  picnic y el molino se SIENTAN en una banca nueva junto al camino
  (`Lobby.benchFor`, animación de sentarse); en la orilla del lago PESCAN
  mirando al agua (caña en la mano, hilo y corcho que se mece); en el
  escenario BAILAN. Un rato, y siguen. Si les hablas, lo dejan.
- **Cuatro minijuegos** repartidos justo pasada la avenida, cada uno con
  su arco, su círculo de salida y su sendero (`Lobby.MINIGAMES`; el juego
  en `LobbyMinigames.luau`, un marcador arriba al centro):
  - **Eco del Ritmo** (este, tras el escenario): cuatro baldosas que
    suenan; se encienden en serie y hay que pisarlas en el mismo orden.
    Cada ronda, una más; fallar acaba. 2 notas por ronda (hasta 24).
  - **Baldosas Locas** (sureste): 20 rondas; pisa la baldosa encendida
    antes de que se apague, cada vez más rápido. 1 nota cada 2 aciertos.
  - **Laberinto de setos** (suroeste): un laberinto de verdad (9×9,
    perfecto, con semilla fija: siempre el mismo) con reloj; cofre en el
    centro, 25 notas cada 10 minutos.
  - **Lluvia de Notas** (noreste): 30 s; caen notas doradas en la
    pradera, atrapa las que puedas. 1 nota por nota (hasta 25).
  El servidor cobra (`ClaimMinigame`, `Minigames.claimGame`): mira que
  estés en el juego (en el laberinto, sobre el cofre), recorta los puntos
  a su tope, espera 30 s entre premios de un mismo juego y hay un tope de
  200 notas al día entre los de puntos. Las pruebas comprueban que el
  laberinto tiene salida y llega a todas sus celdas.
- **La zona de los mundos** (norte, pasada la avenida; sendero desde
  detrás de la Tienda): plaza redonda de piedra con anillo de luces y un
  obelisco "MUNDOS", y tres **portales** en arco (`Lobby.PORTALS`), cada
  uno con su base, pilares, arco con el nombre, una puerta de luz con
  destellos y su paisaje: **Montañas y primavera** (montaña verde con
  nieve, cerezos, tulipanes), **Desierto** (pirámide, dunas, saguaros,
  palmera) y **Nieve** (montaña nevada, abetos, muñeco de nieve,
  cristales). Pisar el círculo de un portal abre los niveles de su mundo
  (disparador "portal"); si aún no hay, avisa "¡pronto llegan sus
  niveles!". Los mundos (`Lobby.WORLDS`) son ahora esos tres, con sus
  temas en `Config.themes` (`primavera` y `nieve` nuevos); al marcar un
  nivel del editor como oficial se le elige mundo.
- **La galería del Taller**: dentro de la cabaña, tres pedestales
  (`Lobby.showcaseSpots`) con las **maquetas de tus tres últimos niveles**
  del editor, girando despacio, con su nombre ("★ Oficial" si lo es).
  Cada jugador ve los suyos (`WorkshopShowcase.luau` los pide con
  EditorList/EditorLoad); sin niveles, un holograma "¡Crea un nivel!". La
  maqueta es lo cercano al INICIO sin marcadores, escalada al pedestal. Se
  refresca al volver a la plaza (como mucho cada 30 s).
- **La vida del parque** (`LobbyLife.luau`, solo en el cliente: no gasta
  servidor ni red; se quita mientras se juega un nivel):
  - **césped que se mece**: 320 mechones de tres briznas, 110 flores,
    tréboles y piedrecitas por los sitios libres; los cercanos se mecen con
    el viento, que va en ráfagas;
  - **hojas que caen** de los árboles cercanos, balanceándose y girando
    (pétalos rosas de los cerezos), y se apagan en el suelo;
  - **viento**: remolinos de estela blanca que cruzan el aire en las
    ráfagas;
  - **animales** de bloques, estilo Dancing Line: conejos y pollitos que
    van a saltitos, zorros y ciervos que mueven las patas; pasean de un
    sitio libre a otro sin cruzar salas, calles ni el lago, y se paran a
    mirar.

### El editor, abierto a todos (06/10/2026)

`Config.editorOpen = true`: cualquier jugador ve la pestaña Editor, la
pastilla 🛠️ de la plaza, y crea sus niveles. Lo que NO tiene (y lo
comprueba el servidor, no solo la interfaz):

- **Topes de jugador** (`Config.playerEditorLimits`): 20 niveles, 1500
  piezas y 3000 partes por nivel, 8 s entre guardado y guardado.
- **Nada oficial**: marcar oficial es solo de `Config.editors`; y un nivel
  oficial (aunque fuera de un jugador) solo lo guarda o lo borra un dueño
  (el autor tiene que guardarlo como copia).
- **Solo lo suyo**: guardar, borrar, compartir, ver copias y restaurar
  exigen ser el autor.
- **Filtro de Roblox** en los textos en pantalla Y en el nombre del nivel.
- **Freno de lecturas**: 30 peticiones de lista/carga/copias cada 10 s
  por cuenta (para que nadie gaste el DataStore de todo el servidor).
- **Sin ventajas de dueño**: lo de "cuenta de prueba" (todo desbloqueado,
  títulos) sigue siendo solo de `Config.editors`; jugar tus niveles del
  editor no da notas (solo cuentan para verificarlos, y eso lo juzga el
  servidor repitiendo la corrida).

### Los minijuegos, rehechos (07/10/2026)

El dueño los vio pequeños, confusos y fáciles de romper (en el laberinto
se saltaban los setos). Lo que había de verdad:

- **Un fallo de marcos**: las baldosas de Eco del Ritmo y Baldosas Locas se
  construían en un marco girado media vuelta respecto al que usaba el juego
  para saber cuál pisabas: se encendía una y contaba otra. Y las entradas
  (arco, círculo de salida, hueco del laberinto) quedaban del lado de
  atrás, lejos del sendero. Ahora el constructor pone cada baldosa
  exactamente en `Lobby.simonPads()` / `Lobby.tilePads()` (lo comprueba
  una prueba) y todo se arma en `Lobby.gameFrame` (z hacia la plaza). El
  sendero de la zona de los mundos tenía el mismo giro y llegaba por
  detrás: arreglado.
- **Más grandes** (`Lobby.GAME_SIZE`): Eco del Ritmo con escenario de 40 y
  baldosas de 10 (cada una con su símbolo ♪ ★ ♥ ◆); Baldosas Locas 5x5 de
  5,6; el laberinto 11x11 celdas de 8 (88 de lado) con setos de **12** de
  alto (un salto llega a ~7: ya no se saltan), suelo de tierra, faroles en
  la entrada y un **haz de luz** sobre el cofre para orientarse; la
  pradera de la lluvia, de 72.
- **Más claros**: pisar el círculo de salida abre una **tarjeta a la
  derecha** con el juego en tres pasos y el premio, y **¡Empezar!** (E o A
  del mando); luego cuenta atrás 3-2-1. El marcador de arriba tiene una
  **X para salir**. Cada juego tiene una **pantalla** grande al fondo que
  dice qué toca ("👀 MIRA", "¡TU TURNO!", aciertos, notas, récord).
  Baldosas Locas: la baldosa se pone roja cuando le queda poco, verde al
  acertar, y cuenta rachas. Lluvia de notas: cada nota tiene su **sombra**
  en el suelo donde va a caer, caen más cerca de ti, y las de **arcoíris**
  valen 3 (tope 40). Al llegar al cofre del laberinto te saca a la entrada.
- **Sin trampas en el laberinto**: al cruzar la entrada el cliente avisa
  (`ClaimMinigame("mazeStart")`) y el servidor apunta la hora; el cofre
  solo paga si entraste hace 8 s o más (`Minigames.mazeTimeOk`).
- **La pesca**: el panel ya no va abajo en el centro tapando el lago: va a
  la derecha, a media altura.

### El gran rediseño (03/11/2026): plan y fase 1

El dueño pidió un trabajo largo para que el juego deje de verse infantil
(elegante, rústico, voxel). El plan, con casillas, está en
`PLAN_DE_TRABAJO.md` (raíz). Fase 1:
- Los personajes 3D ya NO reaccionan a cada giro (inclinarse, escupir
  fuego...): con giros rápidos saturaba. `Runtime` cuenta los giros pero
  solo hace la reacción con `opts.turnReact = true` (nadie lo pasa);
  `notifyTurn` no hace nada sin eso. Quedan correr, caer y aterrizar.
- Sin la etiqueta "3D" en las fichas de personajes (ni en el letrero).

**Robux (03/11/2026)**: los 3 pases (VIP 2067025924, Pack Premium
2071428262, Tu avatar corriendo 2070858317) y los 5 productos (Notas x2
3728101073, Suerte x3 3728101109, 500/1500/5000 notas 3728101169 /
3728101220 / 3728101254) se crearon en el Creator Hub con la guía
`GUIA_PASES_ROBLOX.md` y se comprobaron con
`MarketplaceService:GetProductInfo` (nombre, precio, a la venta). Sus
números están en `Config.avatarPassId` y `Config.premium`.

Fase 2, el catálogo de líneas, adornos y efectos:
- **Líneas** (`Skins.LIST`): rehechas en 7 familias
  (`Skins.LINE_FAMILIES`: Clásicas, Neón, Metales y piedra, Cristal,
  Rayas, Degradados, De logro), cada línea con `family`, todas baratas
  (150 a 700 notas) y sin el material de campo de fuerza (casi no se
  veía). Nuevas: Carbón, Marfil, Rubí, Zafiro, Jade, Ámbar, Lavanda,
  Neón Cian/Violeta/Sol, Plata, Cobre, Nogal, Pizarra, Obsidiana, Teclas,
  Abeja, Atardecer, Océano, Bosque y Aurora (logro Maratonista). Los
  DEGRADADOS (`gradient` + `period`): `Skins.lineColor` va de un color a
  otro poco a poco, tramo a tramo, y vuelve.
- **Retirados** (`retired = true`): no se venden (`buy` dice "ya no se
  vende"), no salen en la tienda ni en la pasarela (`Skins.visible`), y
  quien los tenía recibe `replacedBy` (`Skins.wallet`); si lo llevaba
  puesto y el reemplazo es de la misma parte, lo lleva puesto. Eléctrica →
  Neón Cian, Tóxica → Neón Lima, Cubo → Diamante, Órbita → Estrella, Gorro
  → Sombrero de copa.
- **Efectos (estelas) QUITADOS**: todas retiradas; `LineLook` no arma
  ninguna. Los logros que daban una ahora dan Vinilo (Perfecto) y Aurora
  (Maratonista); el Pack Premium da Alas de oro en lugar de Cometa.
- **Adornos** rehechos de CUBITOS y del tamaño de la punta (cubo de 2.8):
  puestos (sombrero de copa, vaquero, auriculares, gafas de píxel, orejas
  de gato, flor, antena que parpadea, alas que aletean levantadas, corona,
  corona de diamante) y que flotan 1.9 por encima (corchea, estrella,
  diamante, vinilo que gira, halo, pez). `pixels()` arma una figura plana
  a partir de un dibujo de texto. Revisados con capturas en Studio, de
  frente y desde detrás, sobre líneas de varios colores.
- **Vista previa de cerca**: en la tienda, líneas y adornos se ven en el
  pedestal como los personajes (la punta y cuatro tramos, para ver rayas y
  degradados, con el adorno puesto), girando, con arrastrar y zoom. El
  zigzag visto de lejos ya no se usa. "Choque" solo sale con personajes.
- Pruebas: `Skins.spec` (catálogo barato con familias, degradado,
  reemplazos, no se vende lo retirado).

Fase 3, seis personajes a cubitos (estilo vóxel de Morita): Zorro Ártico,
Pingüino Tobogán, Colibrí Esmeralda, Oso Polar con Gafas, Fantasmita y Rey
Slime. Solo cambió su `build` (cajas de píxeles `pixelBox` con dibujos en
las caras: pelaje con mechones, bufandas tejidas a rayas, ojos con brillo,
gafas de píxel, gelatina escalonada translúcida, sábana de cubos...); los
huesos, animaciones, efectos y decoraciones son los mismos. El Zorro se
rehízo entero (su escarcha también es de cubitos). Herramienta:
`splice_build` (en el borrador de la sesión) cambia solo el bloque
`build` de un archivo de skin. Revisados con capturas en Studio. Las fotos
de la tienda de esos seis se rehicieron: capturas de Studio sobre fondo
negro que `assets/iconos/fuente/personajes.html` recorta, pinta del azul
del catálogo y mete en `personajes.png` (subida de nuevo,
`Config.figureSheet`).

Fase 4, entrar al juego:
- **Pantalla de carga rehecha** (`ReplicatedFirst/Loading.client.luau`):
  primero el AVISO DE FOTOSENSIBILIDAD (negro, rombo de latón con "!",
  título espaciado y el texto; ~3,4 s, se desvanece, tocar lo salta);
  detrás, la carga de noche: cielo con estrellas que titilan, brillo
  cálido en el horizonte, tres capas de montañas de cubitos en pirámide
  que derivan (cada una dos pantallas de ancho, se repite sin corte),
  niebla, la línea coral que traza su zigzag recogiendo diamantes de
  latón, el logo MIXING LINE (Montserrat Heavy crema con contorno de
  latón y la línea en zigzag debajo), barra fina dorada, estado y
  consejos. NO SE SALTA SOLA: al terminar aparece ENTRAR (late); se entra
  tocando, con clic, tecla o A/Start del mando. `BACKGROUND` = el fondo
  pintado cuando llegue la imagen A1 del encargo a Grok.
- **Bienvenida nueva** (`Welcome.luau`): entrada de cine. Franjas negras,
  "B I E N V E N I D O" en latón, tu nombre en grande que se descubre
  desde el centro, la línea coral que traza su zigzag con tres pulsos en
  la punta, ~4,5 s o tocar. LineClient espera la carga sin límite de 40 s
  (ahora hay que pulsar ENTRAR).
- **Sonidos**: fuera el "pop" de abrir ventanas (tono de menú sobrio) y la
  bienvenida de mascota (ahora "Easy As Pie - Tag3" de APM, acústico con
  violín). Clic, paso por encima y premios se quedan.
- **Música del lobby**: rústica y elegante, instrumental: guitarra folk
  acústica y jazz tranquilo (6 temas, `Config.lobbyMusic`). Se eligieron
  por su ficha (no se pueden escuchar desde aquí): que el dueño los
  escuche y cambie los que no le gusten.

Fase 5, la interfaz de pastel a elegante (todo desde el centro):
- `UI.pastel`: los 8 tintes de las pastillas con los MISMOS nombres pero
  en tonos sobrios y cálidos (pink = burdeos, peach = terracota, butter =
  latón, mint = verde azulado, sky = azul hondo, lilac = ciruela, coral =
  coral de la línea, cloud = carbón), tinta crema. Menos brillo de
  plástico (borde blanco 0.82, reflejo 0.88).
- `UI.paletteFor`: los menús siempre oscuros y cálidos con el tono del
  mundo (fog hacia la noche al 80 %), tinta crema, acento = la línea (ya
  no pastel). Se acabó el vidrio blanco sobre niveles claros.
- Letra: Fredoka One (redonda, infantil) → Gotham Black en todo el juego
  (`UI.font.display` y los 14 sitios que la ponían a mano).
- La tienda, de cabaña: paleta `C` de pergamino crema, nogal, latón y
  coral; fondo de tablones de madera con juntas y vetas, luz cálida
  arriba (antes lavanda con lunares blancos).
- Iconos: la hoja repintada con colores más profundos (`iconos.html`,
  paleta `P`) y 4 nuevos para los adornos (gafas, orejas, vinilo, antena);
  `Icons.SHEET` nuevo. La página ya NO rehace `personajes.png` salvo con
  `?personajes`.
- Revisado con capturas en Studio (una fila de pastillas con iconos).

Fase 6 (primera parte), la tienda del lobby como CABAÑA de madera
(`Lobby.luau`, `shopRoom`; ver su comentario):
- La parcela creció a 84 x 63 studs (rect `{11.5, 0.5, 25.5, 11}`):
  hacia la derecha no cabe (el lago), así que crece hacia la izquierda y
  hacia la plaza; su calle es ahora `{17.5, 11, 19.5, 14}` y los puntos
  de paseo de los amigos `sN`/`shop` se movieron con la puerta. La cabaña
  va recta (`axisToward`) aunque la parcela no esté centrada.
- Cabaña de troncos (vigas en dos tonos de miel), esquinas de nogal,
  tejado a dos aguas de tejas de pizarra con hileras, hastiales en
  escalones (vóxel), chimenea de piedra con humo, ventanas con marco y
  cruz, porche con baranda, alero, faroles de latón y un banco; letrero
  TIENDA en tabla de nogal con borde de latón y la línea en zigzag.
- Dentro: tablones, alfombra burdeos con borde de latón, hogar encendido
  con repisa y velas, faroles colgados, vigas del techo, mostrador de
  madera con caja de latón, estanterías con muestras de las líneas
  nuevas, plantas. El DESTACADO en un pedestal pequeño con vitrina
  redonda (5,4 de ancho; `ShopShowcase.FEATURED_SCALE` 3,4) y las 8
  vitrinas de madera y cristal a lo largo de las paredes (`CASE_SCALE`
  3,2).
- La pasarela de líneas va a la IZQUIERDA del camino, en una tarima baja,
  con las líneas a media escala (`ShopShowcase.RUNWAY_SCALE` 0,5): ya no
  pasa gigante por la entrada.
- Revisado con capturas en Studio (de lejos, la fachada y el interior).

Fase 6 (segunda parte), la plaza y lo principal del lobby:
- **La plaza** (`plaza`): suelo de piedra cálida, anillo de adoquines con
  filete de latón, vinilo oscuro con etiqueta burdeos y aro de latón,
  luces del ritmo cálidas (`BEAT_COLORS`, subidas por encima de los
  adoquines), pedestal y arco del tutorial de nogal con latón ("EMPIEZA
  AQUÍ" en crema), pedestal del cofre de piedra.
- **Las puertas de la plaza** (modelo `PlazaGates`): un arco de nogal en
  cada calle con letrero hacia dentro (TIENDA, ESCENARIO, DESAFÍO DIARIO,
  TALLER, SALÓN DE LA FAMA) y PLAZA hacia fuera, faroles; guirnaldas de
  bombillas cálidas de arco en arco y a postes en las esquinas; bancos en
  tres esquinas. (Se probó antes una pérgola: las calles la cortaban en
  trozos sueltos y chocaba con los setos.)
- **El Salón de la fama**: piedra oscura, columnas de mármol crema con
  latón, friso de nogal, paneles de madera, podio de oro/plata/bronce de
  metal sobre piedra, alfombra burdeos y el tablero de récords de madera
  con marco de latón (antes neón celeste).
- **Farolas del parque** (`streetLamp`) rehechas: basa de piedra, poste de
  hierro oscuro con aros de latón y farol de jaula ámbar con luz.
- **Colores**: `Lobby.theme` de menta/durazno a tarde cálida (calles de
  piedra clara, bordes de nogal, coral, latón); las salas en tonos sobrios
  (`Lobby.ROOMS`); los suelos de sala ya no se aclaran casi a blanco
  (`plainRoom`, 20 %).
- El tope de partes del parque sube a 27000 (la prueba).
- **Escenario, Desafío y Taller**: tarima, postes y letrero del Escenario
  de nogal (concha y marquesina ciruela); el pabellón del Desafío en
  mármol crema y latón con letrero de nogal; el Taller de madera de
  verdad (antes menta claro y blanco). Letreros sin emojis ni estrellas.
- Falta: repasar sillas/bancas y decorados sueltos del resto del parque.

**El parque a juego** (03/11/2026, "el césped, árboles y demás también
deben combinar"): el `decor` del lobby pasa `voxel = true` (en `Decor`,
`Ctx:part` convierte bolas y cilindros en cajas; el editor de niveles no
lo pasa y sus decorados siguen igual) y un tinte cálido suave (`tint`
tierra al 18 %) que apaga los colores chillones; el césped (`ParkGround`)
es de un verde más cálido y la hierba y las flores de `LobbyLife` en
tonos naturales. Arreglado de paso en `LobbyFauna`: las direcciones sin
largo (dos puntos iguales) daban NaN y el animal se perdía (`unit()` y
destino roto = llegado); la prueba de la fauna fallaba a veces por eso.

**La tarde dorada del lobby** (03/11/2026, "el cielo no va, el césped es
muy chillón"): `Theme.apply` admite en el tema `clockTime`, `sun`, `haze`,
`glare` y `post` (retoque de color propio; crea el ColorCorrection si
falta). `Lobby.theme` pide sol a las 16.2 a la vista, bruma tostada y un
retoque cálido algo menos saturado; la noche del lobby vuelve a su luz.
Los niveles siguen con la suya (`Theme.POST`). Revisado en Studio (y la
iluminación de Studio devuelta tal cual desde una copia).

**Fase 6b, el lobby a fondo (04/11/2026), primera tanda:**
- Cielo: fuera los tres globos de colores; en su lugar POLVO DE LUZ (un
  emisor que ocupa el parque: motas doradas que flotan despacio).
- El aro del tocadiscos: el filete de latón pasa a bronce oscuro y más
  fino, el círculo del tutorial deja de ser neón amarillo y las luces del
  ritmo van en tonos apagados. Retoque del lobby algo menos saturado
  (`post.saturation` -0.12).
- EL LABERINTO de verdad: 13 x 13 celdas de 6.5 con setos de 16, verde
  natural, sin el haz de luz que delataba el centro (un farolito sobre el
  cofre) y, mientras se juega, la cámara no se aleja (`maze.lockCamera`,
  `CameraMaxZoomDistance` 7) para no ver por encima; vuelve al salir.

**Fase 6b, segunda tanda: el Taller y el Pabellón del desafío REHECHOS**
(no solo de color) y más grandes:
- Desafío (`dailyRoom`, parcela `{14, 31, 21, 41}`): plataforma de piedra
  de dos escalones con filete de latón y rombo en el suelo, ocho columnas
  de mármol de cubitos con basa y capitel de latón, techo escalonado de
  pizarra en cuatro pisos y el trofeo de cubitos arriba, farol colgado
  sobre el pedestal (GemAnchor), pórtico de nogal con el letrero
  (DailyHeader), camino ceremonial de losas con cuatro pebeteros con
  fuego, cuatro estandartes burdeos con la línea en zigzag bordada,
  bancos, setos bajos y farolas.
- Taller (`workshopRoom`, parcela `{23, 31, 31, 40}`, el granero 6 studs
  hacia la plaza: `Lobby.WORKSHOP_SHIFT`): granero de tablones en dos
  tonos con esquinas de nogal, tejado de pizarra con hastiales en
  escalones, chimenea de ladrillo con humo, PORTÓN corredizo abierto
  alineado con su calle (proyectado sobre el eje del marco) y el letrero
  TALLER (CabinHeader); dentro, tablero de dibujo con un nivel trazado,
  pared de herramientas, banco con botes, MAQUETA de nivel con la línea en
  zigzag, tablones, caballete, cajas, altillo con escalera, faroles y la
  galería (`Lobby.SHOWCASE` nueva); fuera, andamio, barriles y farolas.
- Revisado en Studio (fuera y dentro).

**Fase 6b, tercera tanda: minijuegos y árboles.**
- Las copas grandes de los decorados del lobby (`Decor`, `Ctx:part` con
  `voxel`) salen como un RACIMO de cubos (uno grande y tres alrededor, de
  tonos un poco distintos) en vez de un solo cubo liso. Tope de partes de
  la prueba a 31000.
- Minijuegos al estilo nuevo: el ARCO de cada uno (`gameArch`) es de
  nogal sobre basas de piedra, con remates de latón, faroles y tabla con
  el nombre en crema; los círculos de salida crema con aro de latón; las
  pantallas con marco de nogal. Eco del Ritmo: escenario cuadrado de
  tablones con borde de piedra, postes con faroles, altavoces de nogal con
  conos de latón y baldosas coral/latón/verde azulado/ciruela (el cliente,
  `PAD_COLORS`, las mismas). Baldosas Locas: tablero de pizarra con marco
  de latón, baldosas crema y farolas. Lluvia de Notas: borde de piedra con
  farolitos y notas de latón de cubitos sobre pedestales.

**Fase 6b, cuarta tanda: la zona de los mundos, el club y el agua.**
- Zona de los mundos: plaza de adoquines con borde de piedra, pilones con
  farolito cálido (no bolitas de neón), obelisco de pizarra con bandas y
  diamante de latón y letrero de nogal; portales de piedra según su mundo
  (musgosa, arenisca, de hielo) con remates de latón, letrero de nogal y
  luz más suave; colores de portal menos chillones (`Lobby.PORTALS`).
- Club de juegos de mesa: postes y vigas de nogal, TECHO octogonal de
  pizarra en tres pisos con filetes de latón, arco de entrada como los de
  los minijuegos, placas de nogal sin símbolos, tres en raya de latón,
  marcos de cuatro en raya de nogal y sillas de nogal con cojín burdeos o
  azul (antes postes blancos, arco morado y sillas pastel).
- El agua del terreno (lago y lagunas): `Lobby.build` le pone color verde
  azulado profundo, reflejo y olas suaves.

- La Academia del Editor, una ESCUELA DE PUEBLO: suelo de tablones,
  escalón y basas de piedra, pared de ladrillo con zócalo de nogal,
  columnas de piedra con latón, tejado a dos aguas de pizarra con
  hastiales en escalones y CAMPANARIO con campana de latón, letrero de
  nogal colgado entre las columnas, pupitres y taburetes de madera. La
  pizarra (AcademyBoard) y el sitio del profe no se movieron.

- La Torre del Ritmo: columna de piedra con anillos de latón, peldaños en
  madera, piedra, burdeos y latón (`PARKOUR_TINTS`, distintos entre sí),
  remates y cartel "¡Mitad!" de nogal, meta de tablones con aro de latón
  y la nota de la meta de latón de cubitos. El seto con puertas (`parkFence`)
  en un verde menos vivo y piedra cálida (antes casi blanca).

**Fase 6b, quinta tanda: EL CAMPAMENTO (04/11/2026).** El dueño: "la
idea es que el lobby sea tipo un campamento; zonas libres muy verdes o
coloridas rompen la idea; los árboles mal distribuidos se retiran; el sol
y el cielo más apagados, no noche pero casi".
- Atardecer: `Lobby.theme` con `clockTime = 17.35`, sol del cielo de
  Roblox pequeño (`SunAngularSize` 7), bruma y niebla tostadas y retoque
  (`post`) menos saturado. La noche del lobby no cambia.
- Suelo oliva apagado (`ParkGround`), setos de la plaza tintados.
- Fuera las arboledas sueltas, la avenida de robles y cerezos y los
  árboles al azar; cerezos → robles y sauces → pinos. Pinos SIN nieve
  (`snow = false`). Una avenida de 30 pinos y un anillo de pinos junto al
  seto (`clearOfGates`: ninguno delante de las puertas de las zonas).
- RINCONES DE ACAMPADA (`Lobby.campSites()`, seis, con su propia semilla
  para que el cliente sepa dónde están): fogata, tres troncos oscuros para
  sentarse, dos tiendas de lona de cubitos (faldones, trasera en
  escalones, solapas, mástil, vientos y piquetas), leña apilada y farol.

**Fase 6b, sexta tanda: cielo, lago, pasto y caminos (04/11/2026).** El
dueño: "muy saturado el cielo con muchas aves y cosas volando; la estela
de aire, elimínala; las nubes con más sentido y mejor tonalidad, igual el
sol, muy animado; pinos que tapan las puertas; el río donde se pesca es
horrible, usa el agua real de Roblox, aléjalo de la tienda, su propia
zona, profundo; pasto semialto en todo el suelo y caminos de piedra; quita
las piedras y cosas pequeñas del suelo".
- Cielo (`Lobby.buildLife`): fuera el SOL de dibujo (rayos que giraban y
  halos que latían; queda el sol del cielo), las mariposas, las líneas de
  neón lejanas con gemas, los pajaritos de colores, gaviotas, golondrinas
  y el águila. Quedan DOS bandadas en V oscuras, altas y lentas, que
  aletean y planean. NUBES nuevas de cubos: cúmulos de cubos casi
  cuadrados que se solapan sobre una base plana, y bancos largos y bajos;
  tonos de atardecer (base malva, cuerpo rosado, cimas melocotón) con luz
  propia (Neon), lejos, en un anillo alrededor del parque. Patos de cubitos
  con colores de pato de verdad.
- `LobbyLife`: fuera los remolinos de viento con estela, las flores
  sueltas, los tréboles y las piedrecitas; los pinos no sueltan hojas y
  las de los robles van en tonos apagados. EL CAMPO DE PASTO SEMIALTO
  (`Field`): todo el suelo lleva pasto (tres briznas finas en abanico por
  casilla de 2 studs, de 1,2 a 2,2 de alto, algunas secas), pero solo
  existe alrededor del jugador (40 studs) y se recicla al caminar; cada
  casilla sale siempre igual (`hash`). Nada encima de caminos (PathBed),
  salas, calles, el lago ni las fogatas. Unas 3500 piezas fijas, movidas
  con `BulkMoveTo`. (Roblox no deja activar su pasto animado desde el
  código: `Terrain.Decoration` no es accesible.)
- En el servidor: fuera las matas de pasto y las rocas sueltas, los
  parches de césped (discos de otro verde cuyos bordes dibujaban líneas
  curvas) y las lomas (tapaban los caminos).
- CAMINOS DE PIEDRA: `gravelPath` hace ahora losas de pizarra de tonos
  grises cálidos, un poco giradas, sobre una cama de tierra (`PathBed`),
  sin guijarros. Todos los senderos del parque cambian a la vez.
- `freeSpot` no deja nada encima de los caminos de las puertas de las
  zonas (de `AVENUE_RADIUS - 24` al seto).
- EL LAGO DE LOS PINOS, en su propia zona: pasada la avenida, entre las
  puertas de la sabana y del invierno (`GARDENS.lago.at = {47.5, -7.5}`,
  donde estaba la Lluvia de notas; la Lluvia pasa a `{36, 4}`, lejos de la
  tienda, con sendero desde la esquina de la plaza). `Lobby.LAKE = {radius
  = 40, depth = 16, surface = -4}`. Muelle sobre pilotes con barandilla y
  faroles, puesto de pesca con estera de tablas, arco "PESCA" de nogal y
  cubo de madera, CASETA DEL PESCADOR (tablas, pizarra, ventana con luz,
  red y remos, letrero "CEBOS"), barca, juncos, nenúfares, rocas grandes y
  pinos. `fishWater` queda a ras del agua.
- EL AGUA DE VERDAD: la CSG del agujero fallaba SIEMPRE ("CSG API requires
  at least one object to be linked to a DataModel": el parque aún no está
  en el juego cuando se arma) y salía el disco de cristal de reserva ("esa
  textura"). Ahora el molde se pone un momento en el workspace. Además el
  agua de Terrain solo llena lo vacío: se llena el hoyo de arena, se vacía
  por capas y se llena de agua en escalones (cada vez más hondo y
  estrecho, 16 en el centro), con orilla de arena.
- Los amigos ya no pescan junto a la plaza (nodo `lago` del paseo fuera).
- Tope de partes de la prueba: sigue en 31000 (un solo anillo de pinos,
  menos juncos y rocas en el lago).
- Revisado en Studio con capturas (sin Play), y Studio devuelto tal cual.

**Fase 6b, séptima tanda: pasto de Roblox, solo pinos y LA CÚPULA
(04/11/2026).** El dueño: "el pasto de Roblox, el normal, hace que el
césped se vea poblado: lo necesito en todo, medio llenito; borra los
árboles que no sean pinos y crea variantes de pinos; y una cúpula de vidrio
que encierre el lobby (no los biomas), bien trabajada, con madera".
- EL SUELO DE TERRENO: el parque es terreno de pasto de Roblox (su pasto
  animado sale solo, con la casilla Decoration del Terrain, la misma que
  ya usan las zonas). Medido en Studio: con celdas llenas hasta y = -4 la
  superficie se ve en -2 y cada cuarto de la celda de encima la sube 1
  stud; así que se llena hasta -4 y la capa [-4, 0] va a 0,4375
  (`WriteVoxels`): la superficie queda justo en `GRASS_TOP`. El disco
  `ParkGround` queda invisible 40 más abajo, de red. En Lune no hay
  terreno y queda el disco como antes (`Lobby.parkIsTerrain`).
- `groundUnderParts`: el pasto animado atraviesa las piezas finas, así que
  bajo todo lo que toca el suelo (losas, plazas, salas, tiendas...) el
  terreno pasa a tierra (Ground), sin cambiar la altura: se marcan las
  casillas de la huella real de cada pieza y se escribe todo de una vez.
  Los caminos quedan con un borde de tierra.
- El lago: la orilla de arena va en la misma capa; el agua se ve en
  `LAKE.surface = -2` (sin CSG cuando el parque es terreno).
- El verde del pasto del terreno, más apagado (`TERRAIN_COLORS`): también
  cambia el de las zonas que lo usan.
- Fuera el pasto de piezas del cliente (`LobbyLife`).
- SOLO PINOS en el lobby, con variantes: `Decor` pino con `form`
  (esbelto, ancho, joven, "copa" = pino piñonero de tronco alto y copa
  plana) y `leaf` (su verde). En el lobby, `pineAt` elige forma y uno de
  cinco verdes. Los cipreses de la fuente, los robles del picnic, los
  robles, la palmera y los abetos nevados de los portales pasan a pinos
  (o se quitan). La avenida alterna clásicos y esbeltos.
- LA CÚPULA (`Lobby.buildDome`, la arma el cliente desde `buildLife`;
  `Lobby.DOME`): pared baja por fuera del seto (r 297) con zócalo de
  piedra, postes de nogal con remate de latón, vidrio con travesaño de
  latón y viga de nogal; en cada puerta de zona un PORTAL abierto con
  postes, tornapuntas, dintel y filete de latón (las 40 costillas caen
  entre puertas). Encima, un casquete de esfera hasta y 190: paneles de
  vidrio entre costillas de nogal y aros de latón (9 aros). Arriba, una
  LINTERNA octogonal de vidrio con postes de nogal, tejado escalonado de
  pizarra y remate de latón. No choca ni echa sombra. Cabe la torre del
  ritmo; los pájaros vuelan dentro (más cerca y más bajo).
- Revisado en Studio con capturas (sin Play) y Studio devuelto tal cual
  (también los colores del terreno).

**Fase 6b, octava tanda: jardines, roca de los amigos y bancas
(04/11/2026).**
- LA FUENTE DE PIEDRA (`fountainGarden`): patio de adoquines con bordillo
  de bloques, pilón octogonal de piedra con esquineros, agua verde
  azulado hondo, columna de bloques con taza cuadrada girada y caño de
  latón (chorro más suave), jardineras de madera, cuatro faroles, bancas y
  pinos esbeltos (antes patio blanco, tazas redondas y agua celeste).
- EL MERENDERO (`picnicGarden`): claro de tierra apisonada, dos mesas de
  merendero de cubitos (`picnicTable`: tablero, bancos y patas en A), una
  con mantel burdeos a cuadros, farol y tetera, la otra con cesta y pan;
  parrilla de piedra con brasas, humo y luz; manta burdeos en la hierba;
  luces cálidas entre postes; pinos de copa (antes mantas roja y azul,
  manzanas y luces de colores).
- EL MOLINO (`windmillGarden`): patio de tierra, molino con tinte de
  madera, tres hileras de girasoles con cerca alrededor, pacas de heno
  cuadradas atadas y una carretilla.
- LA ROCA DE LOS AMIGOS: piedra caliza de tono cálido (`Limestone`; la
  "roca" de Roblox salía sucia), musgo apagado, puerta de nogal, pomo de
  latón y farol de hierro.
- Jardineras (`planter`): cajón de tablas de nogal con esquineros, matas
  verdes y pocas flores apagadas (antes ladrillo y flores de caramelo).
  `meadow` hace matas de cubitos con flores que asoman sobre el pasto
  (antes florecitas a ras del suelo). Luces de feria en ámbar y crema
  (`BULBS`).
- LAS BANCAS revisadas: `parkBench` (tablas de nogal, respaldo inclinado,
  patas de hierro forjado y brazos de nogal) en vez de la banca naranja
  con patas azuladas de Decor, en las calles, el desafío, la fuente y el
  lago; las de los amigos (`NPCBench`) en nogal y hierro.
- Revisado en Studio con capturas (sin Play) y Studio devuelto tal cual.

**Fase 6b, novena tanda: escenario, cúpula, túneles, tienda y top 3
(04/11/2026).**
- EL ESCENARIO DEL CAMPAMENTO (`musicRoom`, rehecho: "desentona con el
  mundo"): tarima de tablones sobre zócalo de piedra con candilejas,
  pared de tablas con alas, tejado a dos aguas de pizarra (cumbrera de
  delante atrás) sobre postes con tornapuntas, frontón de tablas con el
  letrero (StageHeader) y faroles colgados; piano de pared con banqueta,
  batería (bombo burdeos, platillos de latón), contrabajo y altavoces de
  madera; pista de tablones (DanceTile) que se enciende en un ámbar suave
  (no de discoteca); bancas a los lados. Fuera la cabina de DJ
  (`djBooth`), el ecualizador, las notas y la bola de disco. Colores de la
  sala en madera y latón.
- LA CÚPULA, segunda vuelta ("más realista, como una cúpula real"): 12
  aros (los de cada tres, vigas de nogal; los demás de latón), parteluz
  en cada panel, ventilas abiertas en el tercer aro, vidrio con ligeras
  variaciones de tono; abajo, zócalo de piedra con albardilla,
  CONTRAFUERTES de piedra en cada costilla, viga de anillo con pernos y
  canalón de cobre; en cada puerta un PORTAL con jambas de piedra, arco
  de dovelas de nogal con clave de latón y faroles; arriba, linterna de
  columnas con cornisa, CUPULITA de pizarra en octógonos y veleta; y una
  LÁMPARA DE ARAÑA de latón con velas colgada sobre la plaza.
- Fuera la LÍNEA VIVA que daba vueltas a la plaza (con sus diamantes y
  cajas).
- LOS TÚNELES DE LAS LÍNEAS (`Lobby.TUNNELS`, `Lobby.tunnelPaths`): tres
  parejas de bocas en huecos libres del bosque (oeste, noreste y
  suroeste). El recorrido es un zigzag con giros de 90° entre A y B (dos
  direcciones: la de A a B girada ±45°, tramos de largos distintos con
  semilla); se comprueba que no pisa nada (`freeSpot`) y queda reservado
  (`freeSpot` no deja nada encima). Bocas de piedra caliza con musgo,
  hueco con marco de mina y farolito; rastro de tierra por donde corre
  (`groundUnderParts`). En el cliente, `TunnelRunners` (lo arranca
  LobbyLife): cada túnel echa una carrera cada rato con un diseño de la
  tienda al azar: una línea con su estela y adorno (LineLook) que dibuja
  sus tramos y se apaga, o un personaje 3D; a media escala y solo con el
  jugador cerca.
- LA TIENDA sin carteles flotantes: placas de nogal con filete de latón
  integradas en cada vitrina (`ShopCaseTag_i`, en la cara que da al
  pasillo), un atril delante del destacado (`ShopFeaturedTag`) y una
  placa colgada bajo el cartel de la pasarela (`ShopRunwayTag`); el
  cliente (ShopShowcase, `plateGui`) escribe en ellas: franja del color de
  la rareza, nombre y rareza con precio (sin emojis).
- EL TOP 3 (Salón de la fama): los podios separados y centrados en los
  huecos entre columnas (antes se tocaban), el primero un poco más atrás;
  un ATRIL con placa delante de cada uno (`PodiumPlaque1..3`) donde
  LobbyService escribe el puesto, el nombre y los puntos ("Este sitio te
  espera" si no hay nadie), en vez del cartel sobre la cabeza; un foco
  cálido sobre cada podio; los topiarios de la entrada, apartados.
- Revisado en Studio con capturas (sin Play; la línea del túnel corriendo
  incluida) y Studio devuelto tal cual.

**Noobs** (arreglo): los brazos se iban hacia atrás al hacer tareas o
saludar y al sentarse/montar doblaban las piernas hacia atrás; el signo
del giro estaba al revés para una persona (`S.noob.biped`).

Fase 7 (primera vuelta), los animales a cubitos: `LobbyFauna.VOXEL =
true`. Las piezas que eran óvalos y cilindros (EGG, TUBE, BALL, CYL) se
hacen cajas del mismo tamaño, `onEgg` devuelve la cara plana y los ojos
son tres cuadritos de frente. Cambian las 52 especies a la vez con sus
detalles de siempre (manchas, crines, cuernos...). Revisado con una fila
de todas las especies en Studio. Pendiente: una segunda vuelta especie
por especie con texturas de pelo como las de Morita.

**Fase 8, primera tanda: las zonas de animales, ordenadas (04/11/2026).**
Se armaron las ocho zonas en Studio (modo edición, carpeta temporal) y un
revisor automático buscó modelos que se pisan, hundidos, flotando o
metidos en el agua: ~230 choques y ~40 cosas en el agua antes, 8 roces
pequeños (una mata al pie de su árbol, calabazas en su hilera) después.
Lo que se arregló:
- **El arroyo del otoño** solo se apartaba en su punto medio: tenía
  dentro un farol, una banca, un arce y montones de hojas y setas. Ahora
  su recorrido (`creekLine`) se fija ANTES de los caminos y se aparta a
  lo largo (cada 4 studs); los faroles miran el agua con la lista `wet`.
- **Una duna se comía el portal de los noobs** del desierto: las dunas
  solo salen donde no tapan nada.
- **Faroles y bancas dentro de los sitios** (el corral...): `trails`
  recibe los sitios (`sites`) y no pone nada dentro.
- **Cosas giradas al azar**: Decor gira cada diseño al azar si no se le
  da `yaw`, así que la casa, el torii, los faroles japoneses, la cascada,
  la valla y el muñeco miraban a cualquier lado. Ahora van con `yaw = 0`
  y de cara al camino (la cascada, hacia su laguna y un poco más atrás:
  `fallsSpot`, apartada antes de decorar la orilla).
- **El desorden de cosas sueltas**: fuera los prados de flores
  (`meadowPatch`), las matas de los caminos (`trailFlowers`), las setas,
  hojas, calabazas y piedrecitas repartidas. Al pie de los árboles, como
  mucho una mata y sin pisar nada (`UNDER`). Juncos, rocas y nenúfares de
  las orillas, repartidos alrededor y sin pisarse.
- **Colores**: el suelo de cada zona, poco saturado (`TERRAIN_COLORS`:
  hojarasca tostada, arenisca, arena y barro apagados, nieve sin brillo);
  todo lo de Decor en las zonas con un tinte cálido más fuerte
  (`bdecor`, 0,42); las puertas (`GATE_COLORS`) y los peñascos del borde
  (`EdgeCliffs`) en tonos apagados; abetos y palmeras con verdes de pino.
- **A cubitos y rehecho** (no solo color): el silo, octogonal de chapa
  con aros, tejado en escalones y escalera; pacas de heno cuadradas y
  atadas (`hayBale`); el espantapájaros de cubos; la CASA DE CAMPO y la
  CABAÑA DEL OTOÑO nuevas (`farmCabin`: zócalo de piedra, paredes de
  tablones en dos tonos, esquinas de troncos, tejado de pizarra con
  hastiales en escalones, chimenea, porche y ventanas con luz); las
  tiendas del otoño y las jaimas del desierto de lona (`canvasTent`, como
  las del campamento; la de Decor salía morada); la pagoda de revoque con
  postes oscuros, tejados de pizarra y remate de bronce; el depósito del
  oeste con duelas, aros, vigas y tejado; las acacias con ramas y copa
  plana de cubos; los iglús de bloques de nieve en hiladas; los cocos de
  cubito; el portal de los noobs de piedra con remates de bronce y un velo
  violeta apagado (sin gemas de neón). `octo` hace lo "redondo de
  cubitos" (una cruz y un cuadrado: esquinas en escalón).
- **Bancas**: las de las zonas son la banca de nogal y hierro del parque
  (`parkBench`).
- **Peso**: las zonas pasan de ~18 600 a ~12 100 partes y el lobby
  entero de ~30 900 a ~24 300.
- Revisado en Studio con capturas (sin Play) y Studio devuelto tal cual.
  Queda para las siguientes tandas: los peñascos del borde (bloques
  grandes y lisos), la selva algo vacía sin el sotobosque y una vuelta
  zona por zona a lo que aún es de Decor (granero, templo, saloon,
  pirámide...).

### Los iconos propios del juego y las fotos de los personajes (03/11/2026)

El dueño no quiere los emojis de siempre: pidió "nuestros propios emojis
tematizados de todo el juego". Hecho así:

- **La hoja de iconos**: 93 dibujos con el estilo de la interfaz pastel
  (pegatina redonda, contorno oscuro `#2f2a4a`, colores pastel, brillo
  blanco), en una sola imagen de 10 columnas de casillas de 100 px
  (1000x1000; Roblox achica lo que pase de 1024). Se dibuja con código en
  `assets/iconos/fuente/iconos.html` (abrirla con `servidor.ps1` de esa
  carpeta: guarda `assets/iconos/iconos.png`) y está subida como
  `rbxassetid://137120699432739`. Para añadir uno: dibujarlo al FINAL de
  `ICONS` en la página, volver a subir la hoja y poner el nombre al final de
  `Icons.LIST` y el id nuevo en `Icons.SHEET`.
- **`Icons.luau`** (ReplicatedStorage/DancingLine): `LIST` (el orden de la
  hoja), `EMOJI` (qué emoji se cambia por qué dibujo, ~150),
  `Icons.image(parent, nombre o emoji, props)`, `Icons.apply(img, …)`, y
  `Icons.swap(label)`: si el texto de una etiqueta es SOLO un emoji con
  dibujo, pone el dibujo encima (hijo `_Icon`) y esconde el texto (el
  texto sigue siendo el emoji, así que el código que lo compara no cambia;
  si alguien la desvanece, el dibujo la sigue). `Icons.watch(PlayerGui)`
  (lo llama `LineClient`) lo hace con TODA la interfaz, ahora y después:
  pastillas de la plaza, tienda, editor, minijuegos, paneles... Además
  `UI.tile`/`UI.setTileText` lo hacen directamente y las burbujas de los
  animales (`LobbyFauna` `say`) también.
- Lo que NO cambia: los emojis dentro de una frase ("🎓 Academia"),
  porque Roblox no mete imágenes en mitad de un texto; las notas de colores
  que suben por el fondo del menú (atributo `KeepEmoji`); y los emojis sin
  dibujo todavía (se pueden ir añadiendo).
- En la tienda, "sin estela/sin adorno" es el icono 🚫 propio (antes "—").
- **Las fotos de los personajes** en las fichas de la tienda: el
  `catalogo.png` del paquete (880x1600, pasaba de 1024) reempaquetado en
  6x6 casillas de 168x165 (`assets/iconos/personajes.png`, 1008x990, misma
  página), subido como `rbxassetid://103660885538933`;
  `Config.figureSheet` ya lo usa (6 columnas).
- Prueba: `Icons.spec.luau` (hoja, emojis, nombres, swap).

### Personajes más grandes, tienda fluida y la tienda del lobby (03/11/2026, segunda vuelta)

El dueño, tras probar: al empezar el nivel se veía el cubo de siempre
tapando la skin; en los saltos (impulso) salía el bloque hasta aterrizar;
las skins se veían "súper chiquitas"; las abstractas hacían un giro raro
y trabado en cada toque; la tienda iba trabada en un móvil potente y "no
quedó linda" ("investiga interfaces de tiendas"); y la tienda del lobby
tenía que ser mucho mejor, con las líneas y los personajes a la vista
(por ejemplo Morita en una vitrina para verla y comprarla).

- **El cubo al empezar**: el primer tramo se crea antes que el personaje;
  ahora, al armar el personaje, `LineClient` esconde lo ya dibujado.
- **El bloque en los saltos**: en el aire el juego ponía el cubo volador
  visible cada frame; con personaje (o "Tu avatar") se queda invisible.
- **Más grandes**: `Config.figureScale = 1.75` (el personaje se dibuja
  1,75 veces el ancho de la línea, apoyado en el suelo). El choque sigue
  siendo el de la línea; una HUELLA cuadrada tenue del ancho de la línea,
  del color del personaje, va en el suelo bajo él para que se sepa dónde
  está (`LineLook`, modelo "Huella"). La estela crece con él.
- **Los quietos** (`Skins.FIGURE_STEADY`: las 5 abstractas, Núcleo
  Atómico y Copo de Nieve) miran siempre igual: ni giran ni hacen la
  reacción de giro; su estela sigue el camino. En la vitrina no sale ↪.
- **Fluidez**: el paquete movía las piezas una a una dentro de las
  vitrinas (fuera de workspace); ahora usa el `BulkMoveTo` del WorldModel
  (`Runtime`: `rig.bulk` es el WorldRoot). Y la tienda ya no tiene 36
  miniaturas 3D vivas: una sola vista 3D (la vitrina).
- **La tienda, tercera versión** (`SkinShop.luau`, rehecha con una guía
  sacada de la guía de UI de Roblox, las de Fortnite para tiendas y foros
  de Roblox sobre ViewportFrames): la piel PASTEL del juego (fichas con
  relieve); la vitrina grande a la izquierda con el precio y el botón de
  comprar debajo (lo importante a la vista en 3 segundos); secciones en
  fichas de color arriba a la derecha; "Destacado del día" grande
  (`Skins.featuredFigure`, el mismo de la tienda del lobby); fichas 2D con
  la foto del personaje (recorte de `catalogo.png` cuando esté subido:
  `Config.figureSheet.image`; si no, un emoji grande); precio en ROJO si
  no alcanza y botón gris; comprar/ponerse ya no rehace la tienda (solo
  cambia las fichas); buscar espera a que dejes de escribir;
  `open(mode, { select = id })` abre enseñando un diseño.
- **La tienda del lobby** (`Lobby.shopRoom`, rehecha; vista en Studio en
  modo edición y borrada): una boutique de cristal que ocupa la parcela
  (60x48), con letrero TIENDA grande (fondo de color, letras blancas), la
  línea en zigzag de neón en el tejado, toldo, macetas; dentro, la
  PLATAFORMA del destacado del día bajo una cúpula y un foco, OCHO
  VITRINAS (`Lobby.SHOP_CASES`; `Skins.showcaseFigures`: Morita y la
  Pareja de Gala siempre y seis que cambian cada día), el mostrador con el
  tendero y estanterías; fuera, la PASARELA DE LÍNEAS (lila con zigzag
  blanco, `Lobby.SHOP_RUNWAY`) con su cartel a un lado (un arco a lo ancho
  tapaba la fachada). El cliente (`ShopShowcase.luau`, lo arranca
  `LineClient` al entrar a la plaza) pone los personajes 3D, sus carteles
  (nombre, rareza, precio en rojo si no alcanza, "Tuyo", "✓ Puesto") y
  "Ver en la tienda" (abre la tienda con ese elegido), hace girar el
  destacado (a ratos corre) y pasea por la pasarela las líneas, estelas y
  adornos de uno en uno con su nombre. Solo anima con el jugador cerca y
  las 3 vitrinas más cercanas; lejos lo deshace.
- Pruebas: en `LineLook.spec` la huella y los quietos; en `Lobby.spec` la
  tienda nueva (destacado mirando a la plaza, 8 vitrinas mirando dentro,
  la pasarela, y que las vitrinas no repiten, llevan siempre a Morita y la
  Pareja y no repiten el destacado).

### Los personajes 3D y la tienda nueva (03/11/2026)

Tras dos meses sin tocarlo, el dueño trajo `LineSkins/` (raíz del
proyecto): 36 skins de alta calidad hechas en otro chat. "Impleméntalas en
la tienda y rediseña toda la tienda: muchísimo mejor, más interactiva,
grande, detallada, mejor menú, previsualización, interfaz".

- **El paquete** se copió tal cual a `ReplicatedStorage/DancingLine/LineSkins`
  (init + Builder + Runtime + Skins/<Tema>/*.luau; ver su README en
  `LineSkins/LineSkins/LineSkins/README.md`). Son modelos 3D de piezas de
  Roblox (88 a 760), con huesos, animación, partículas, estela plana y
  huellas en el suelo. Todo cosmético y en el cliente.
- **Una cuarta parte**, `figure` (`Skins.SLOTS.figure`, atributo `Figure`,
  campo `_wallet.figure`, gratis `"sinfigura"`). Los datos de los 36 están
  en `Skins.FIGURES` (id, nombre, tema, rareza, descripción) para que el
  servidor cobre y valide sin cargar modelos; `LineSkins.spec` comprueba que
  coinciden con el paquete. Precio por rareza (`Skins.FIGURE_PRICE`): Rara
  2500, Épica 4000, Legendaria 6500 notas. Compra y equipar van por los
  remotos de siempre (`BuySkin`, `EquipSkin`), que ya eran genéricos.
- **En el juego** (`LineLook`): el personaje ES la línea, como "Tu avatar"
  (el dueño, 03/11: "la skin es la línea; no debe haber una línea atrás").
  Se crea en la punta (escala = ancho de la línea) con su estela plana y
  sus huellas; los tramos y el cubo que vuela en los saltos existen pero
  no se ven (`LineLook:styleSegment` los pone transparentes, desde
  `LineClient.linePart`). La estela, el adorno y el avatar normales no se
  arman. Los destellos al girar, chocar y ganar salen del color del
  personaje (`home.figureTint`). Al morir estalla (`LineLook:die`, que sigue
  animando los pedazos 3 s por su cuenta porque el juego deja de mover la
  punta).
- **La tienda nueva** (`SkinShop.luau`, rehecha entera; mismos modos
  "pick", "shop" y "logros" y el mismo `ctx`):
  - piel propia de escaparate (noche violeta, turquesa y dorado) con dos
    manchas de luz que respiran;
  - menú lateral: ⭐ Destacados, 🧸 Personajes 3D, 〰️ Líneas, ✨ Estelas,
    🎩 Adornos, 💎 Especiales, 🎒 Lo mío, con cuánto tienes de cada uno, y
    debajo "Puesto ahora" (las 4 partes; tocarlas las enseña);
  - en medio: buscador (sin tildes), orden (rareza / precio / nombre),
    temas de los personajes (🐾 🧑 🌸 🐉 🚀 🌀) y fichas grandes. Los
    personajes salen EN 3D en su ficha (se arman de uno en uno por frame) y
    corren al pasar el ratón; borde y franja del color de su rareza; ✓ si
    lo llevas;
  - Destacados: portada "Nuevo · Personajes 3D", la de "Tu avatar" (Robux)
    y los destacados del día (tres legendarios que cambian cada día);
  - LA VITRINA: el personaje en un pedestal, sin línea detrás (él es la
    línea; con "Sin personaje" se ve la línea sola). Se gira
    arrastrando, se acerca con la rueda o ＋ −, y se prueba: 🏃 correr / 🧍
    quieto, ↪ girar (cada uno reacciona a su manera), 💥 choque (estalla y
    vuelve). Gira sola si no la tocas. Líneas, estelas y adornos se ven en
    el zigzag de siempre (LineLook);
  - comprar celebra con una tarjeta y confeti del color de la rareza; un
    personaje puesto se puede quitar; si eliges una línea, estela o adorno
    llevando un personaje, avisa de que no se verá hasta quitarlo.
- `tools/test.luau` imita `ParticleEmitter:Emit/Clear` y `Trail:Clear` (en
  Lune no existen). Pruebas: `LineSkins.spec` (los 36 se arman, corren,
  giran, caen, mueren y reviven; datos = paquete; la cartera) y una nueva
  en `LineLook.spec` (el personaje en la punta, sin adorno ni estela,
  pinta, estalla y vuelve). Nada visto aún en Studio.

### La silla y el Noob, el color del editor, el fantasma y copiar piezas (10/10/2026)

El dueño: "en el modo editor me sale la silla y el noob y no los puedo
quitar"; "todo se ve bien en celular, no lo toquemos"; "dale un mejor
color a la interfaz"; "mira si hace falta algo para optimizar la
construcción sin perder calidad"; y "en PC, con una pieza elegida, al
pasar el ratón se previsualiza el bloque que pondrías: eso ayuda".

- **La silla, los asientos y el Noob** eran objetos del archivo de Studio
  junto al origen (Silla, dos Seat, el Noob de referencia). Antes no se
  veían porque nadie iba ahí; con el editor andando, sí (y uno se sentaba
  sin querer). `GameSetup` ahora quita al arrancar la partida todo lo que
  quede suelto a menos de 3000 studs del origen (con un aviso en la
  consola). El archivo de Studio no cambia; ya quitaba antes la Baseplate,
  `DL_Route` y `DancingLineEdit` del plugin viejo.
- **Color**: `UI.editorPalette` pasa de gris azulado con acento azul a
  noche violeta con acento turquesa (el de TPT2); el lienzo del taller y su
  niebla, a juego. No se tocó la distribución (en el móvil se ve bien).
- **El fantasma** (`Input.ensureGhost`): la pieza que pondrías, donde la
  pondrías, con su forma, su giro, el color y el material elegidos, medio
  transparente y con contorno turquesa (`GhostOutline`). Las piezas de
  varias partes (decorado, pirámides, tubos, arcos, prefabs, copias) ya no
  son una caja: es la pieza de verdad (`ghostModelOf`).
- **💧 copia la pieza**, como en TPT2: tocar una pieza con el cuentagotas
  copia su color y material y además la pieza entera
  (`Input.copyPiece`: un clon como plantilla y su pivote respecto a la
  base). Vuelves a Poner con copias iguales (tamaño, giro, color,
  animaciones), con su fantasma; Q/E giran encima del giro que traía.
  Desde el pincel solo copia el color. Los marcadores no se copian como
  pieza. A las copias se les quitan las marcas del editor de la original
  y se marcan solas (`S.markJudged`).
- **Recientes**: con la caja de 🔎 Buscar vacía salen las 12 últimas
  piezas usadas (`S.recent`).

### Herramientas y barra de la pieza, como en Theme Park Tycoon 2 (10/10/2026)

El dueño: "¿agregaste lo de las fotos, como cuando tienes algo
seleccionado y los otros botones que pueden ayudar?". No estaba; se hizo.

- **Seis herramientas con icono** (`QuickBar.TOOLS`) en la columna
  izquierda, en el hueco de los cuatro botones de modo: 🧱 Poner, ✋ Mano
  (Editar), 💧 Copiar, 🖌 Pintar, 🗑 Borrar y 🎵 Ritmo. Siguen los nombres
  `Mode_*` (la guía los usa).
  - 💧 Cuentagotas (modo `"pick"`): tocas una pieza y su color y material
    pasan a ser los elegidos (`S.setColor` / `S.setMaterial`); luego vuelves
    a la herramienta de antes (`S.pickBack`), por ejemplo al pincel.
  - 🖌 Pincel (modo `"paint"`): enseña "Color y material" abajo y lo que
    tocas se pinta entero (todas sus partes); Ctrl+Z lo deshace.
- **La barra de la pieza** (`Editor/QuickBar.luau`): con algo elegido,
  encima flota ↻ girar · ▼ ▲ bajar/subir · la altura de su base en metros ·
  ⇔ paso de la rejilla · paso de giro (90°, 45°, 15° o 5°; `S.rotStep`, que
  también usan R, Q/E y "Girar pieza") · Se pisa (`S.toggleAttr("Floor")`)
  · ✕ quitar · ✓ listo. Sigue a la pieza en pantalla sin salirse. Con el
  dedo sale también al poner (la pieza puesta queda elegida: pones,
  ajustas, ✓). Con el ratón sale solo con la Mano, porque poniendo piezas
  taparía el sitio del siguiente clic.
- **🔎 Buscar**: la primera pestaña del catálogo. Escribes "tubo", "rampa",
  "árbol"... (sin tildes ni mayúsculas) y salen hasta 60 piezas de todas
  las pestañas, con su miniatura.
- Guía (Tour) y Ayuda actualizadas. Prueba: `EditorQuickBar.spec` (paso de
  giro, altura de la base girada, las seis herramientas).

### Los primitivos, como en Theme Park Tycoon 2 (10/10/2026)

El dueño, con capturas de TPT2: "su sistema de objetos primitivos es muy
amplio y bueno porque funcionan para hacer cosas nuevas juntando,
pintando...". Dijo "dale con los primitivos" (la interfaz tipo TPT2
queda para después).

- **78 primitivos en 5 pestañas nuevas**, justo después de Básicos
  (`Catalog.PRIMITIVE_CATEGORIES`):
  - Cubos (18): cubos de 2, 4 y 8, bloque largo, baldosa, placa, losa
    grande, escalón, muros (bajo, alto, largo), panel fino, vigas, barra,
    postes, pilar grueso.
  - Cuñas (18): rampas (normal, suave, empinada, ancha), cuñas (pequeña,
    plana, larga), triángulo de pared, rampa del revés, cuñas de esquina
    (normal, plana, alta), tejados (normal, largo, empinado), pirámides
    (normal, baja) y aguja.
  - Redondos (18): esferas de 2, 4, 8 y 16, cilindro de pie, columna
    redonda, poste redondo, varilla, disco, plataforma redonda, moneda,
    rueda, tubos, prismas hexagonales y octogonales.
  - Tubos y curvas (12): tubo en T, en X, codo, esquina de 3, cruce de 6,
    aros (tumbado y de pie, para que pase la línea), curva de tubo, medio
    aro, arco redondo, curva de suelo y curva de muro.
  - Inclinados (12): vigas a 30° y 45°, poste, losa, placa y muro
    inclinados, cubo de canto, cubo de punta, cilindro, varilla y disco
    inclinados, rampa ladeada.
- **Cómo**: con las cinco formas que el formato de nivel ya guardaba
  (Block, Wedge, CornerWedge, Cylinder, Ball). Un primitivo simple puede
  traer `rot` (su giro propio, en grados) que se aplica después del giro
  con Q/E; `Catalog.footprint` da lo que ocupa ya girado, para apoyarlo
  en la capa, para el fantasma y para la huella del cursor. Los
  compuestos juntan formas básicas (`paint = true`: al colocarlos se
  pintan del color y material elegidos) y se guardan como grupo:
  - pirámide = 4 cuñas de esquina con la punta al centro;
  - tejado = 2 cuñas espalda con espalda;
  - hexágono = 3 rectángulos a × a√3 girados de 60 en 60;
  - octógono = 4 rectángulos W × W(√2−1) girados de 45 en 45;
  - aros, arcos y curvas = tramos a lo largo del arco, con una bola en
    cada unión.
- Medido en Studio: la cuña sube hacia +Z y la cuña de esquina tiene la
  punta en (+X, −Z). `Catalog.newPart` crea la parte de cada forma (ahora
  también la cuña de esquina, que antes no se podía colocar).
- Las fichas de los primitivos salen en celeste, como en TPT2, para leer
  la forma de un vistazo.
- Pruebas (`EditorPrimitives.spec`): ids únicos, que hay más de 70, que
  cada simple se apoya justo en el suelo gire como gire, que los
  compuestos no se hunden ni se salen de su caja, que la pirámide junta
  las puntas en el centro y el tejado la cumbrera en medio, que los
  prismas son regulares y que el cubo de punta tiene la diagonal de pie.
  No se pudieron ver en Studio (la vista salía en blanco).

### Construir andando y volando, como en Theme Park Tycoon 2 (10/10/2026)

El dueño: "el movimiento para construir es lento. En Theme Park Tycoon 2
uno se movía con su personaje por su terreno, colocaba sus bloques, los
miraba donde quería solo moviéndose... no se podía volar, pero podías
alejar mucho la cámara. Quiero eso, y un botón para volar". Y: "vi el
mapa del lobby al fondo: ¿afecta a los triggers de cielo, o si se hace un
nivel largo?".

- **Tu personaje en el editor** (`Editor/Walk.luau`). Arriba al centro:
  🚶 Caminar · 🕊 Volar · 🎥 Cámara. Se abre caminando.
  - Caminar: WASD / palanca / mando, Espacio salta, Shift corre (24 → 42).
    Clic derecho gira la cámara alrededor de ti y la rueda (o pellizcar)
    la aleja hasta 600 studs. Construir es igual que antes: el clic (o el
    toque) coloca donde apuntas.
  - Volar (J): Espacio sube, Ctrl baja, Shift más rápido (48 → 130). En
    el móvil el botón de saltar sube y aparece ▼ para bajar; en el mando,
    R2 / L2. El cuerpo va anclado y se mueve a mano (sin pelear con la
    física); `Humanoid.MoveDirection` da la dirección de cualquier control.
  - Cámara: la cámara libre de antes; el personaje espera quieto y la
    palanca se esconde. G pasa a ella y encuadra el nivel. Al volver a
    Caminar apareces donde mirabas.
  - Las piezas del nivel no guardan colisión (la línea no es física): en
    tu pantalla, y solo mientras vas con el cuerpo, se vuelven sólidas para
    pisarlas; los marcadores (`Stage.isMarker`) se atraviesan. Al cerrar o
    pasar a Cámara vuelven como estaban.
  - Con tu personaje las flechas te mueven a ti (como en cualquier juego);
    las piezas se mueven con el gizmo o Re Pág / Av Pág. Espacio salta (la
    canción, con su botón). Q / E siguen girando la pieza.
  - Al probar dentro del editor (P) el cuerpo se esconde y espera.
  - Los demás jugadores que editan su nivel están en el mismo sitio: en tu
    pantalla se esconden y no chocan contigo.
- **El servidor** (`LobbyService`): presencia nueva `"editing"`. Antes al
  abrir el editor se quitaba el avatar; ahora se pone junto al origen
  (`EDITOR_SPAWN`) y el cliente lo lleva a tu nivel. Bajo el lienzo del
  taller hay un suelo invisible y persistente (`EditorFloor`, 3x3 placas
  de 2048, tope en -1.9, `CanQuery = false`): no te caes al vacío. Si
  mueres editando, vuelves al editor. El bloqueo de ratón con Shift
  (`DevEnableMouseLock`) se apaga mientras editas.
- **El lobby, lejos** (`Lobby.ORIGIN` de (-2600, 0, -2600) a (-9000, 0,
  -9000), unos 12700 studs del origen). Asomaba porque el editor esconde
  las piezas del lobby solo en tu pantalla, pero el terreno de las zonas
  no se puede esconder así. Ahora, además, tu personaje está en el nivel
  y con StreamingEnabled el lobby ni se carga. Un nivel tendría que medir
  más de 8000 studs para acercarse. La niebla del taller acaba a 4500
  (antes 2300) para ver niveles largos desde lejos.
- **Los triggers de cielo y ambiente no se ven afectados**: cambian la
  luz de tu pantalla (Lighting), y el lobby no está en ella mientras
  editas o juegas; al volver al lobby, él pone su propia luz.
- Pruebas: `EditorWalk.spec` (las piezas se pisan, los marcadores no, la
  cámara libre las suelta) y la de la niebla del taller, que ahora pide
  que la plaza quede a más de 8000 del borde de lo que se ve.

### Portada e imágenes para Roblox (10/10/2026)

El dueño: "una mejor imagen para la portada del juego, única, llamativa,
buen plano, que den ganas de entrar; y las imágenes rectangulares de la
descripción". Las capturas de Studio salen pequeñas (506x481), así que se
armaron escenas 3D en el navegador con lo del juego (la línea, el camino
en zigzag, diamantes, coronas, el Noob, el parque y sus animales, el
editor, los diseños) y se pintó encima el logo de la pantalla de carga
(Fredoka, MIXING blanco, LINE rojo, zigzag y diamante).

- En `portadas/` (raíz): `icono_512.png` (icono 512x512: la línea roja
  subiendo en zigzag entre montañas, sin el Noob, que "no simboliza
  nada"; poco detalle en la cabeza, sin brillos que tapen) y cuatro
  miniaturas de 1920x1080: `miniatura_1_ritmo` (Ciudad de Neón),
  `miniatura_2_parque` (+50 animales, montar), `miniatura_3_editor`
  (crea y comparte con código) y `miniatura_4_disenos` (Lava, Hielo,
  Arcoíris, Galaxia y tu avatar).
- Para rehacerlas: `portadas/fuente/servidor.ps1` (sirve la carpeta y
  guarda lo que manda la página) y abrir
  `http://localhost:8765/portadas.html` (o `?solo=icono,parque`).

### Los noobs de las zonas y sus portales (10/10/2026)

El dueño: "el sistema de NPC del lobby en los biomas, pero con el modelo
de NOOB que te dejé en el explorador; que salgan de portales pequeños
pegados al muro límite y que interactúen con las funciones de los
animales; aprovecha lo que ya tenemos".

- **El noob** es una "especie" más de `LobbyFauna` (`S.noob`), copiada
  del `Workspace.Noob` del dueño: R6 de 7 piezas con sus colores
  (cabeza y brazos amarillos, torso azul, piernas verdes), la malla de
  cabeza y la cara `rbxassetid://144080495`. Usa todo lo de la fauna:
  caminar, globos, poses (nuevo papel `arm`: braceo al andar, brazo
  arriba en las tareas, saludo).
- **Dos por zona** (16 en total), `mode = "noob"`, y su cerebro es
  `noobThink`: escondido en el portal → sale saludando 👋 → elige el
  animal libre más cercano de su zona y le hace una de SUS tareas
  (acariciar, dar de comer, cepillar…, con los mismos globos que el
  jugador; el animal se queda quieto y se pone contento) → a veces
  (35 %) busca uno de montar (caballo, mustang, camello, elefante, reno)
  y se pasea montado 14–24 s (`override noobRide`); los dos noobs de una
  zona no van al mismo animal (`noobBy`) → tras 2–4 tareas
  vuelve al portal y desaparece 10–25 s.
- **El portal** (`Lobby.noobPortal(id)`): en cada zona, 12° a un lado de
  su centro y pegado a los peñascos del borde, mirando al parque. Dos
  pilares de pizarra con gemas de neón, dintel y un remolino morado con
  chispas y luz (`NoobPortal` dentro del grupo de la zona; reserva su
  sitio para que no le caigan árboles encima).
- Pruebas: "los noobs salen de su portal y hacen cosas con los animales"
  (16 noobs, nunca fuera de su zona, salen, hacen tareas, montan y
  vuelven). `lune run tools/test LobbyFauna` corre solo ese archivo (el
  filtro es nuevo en `tools/test.luau`): la fauna es lenta en Lune.

### Las zonas como escenas, el seto con puertas, animales redondos y tareas (09/10/2026)

El dueño: "los animales se siguen sintiendo de mala calidad", "el botón de
acariciar estorba", "la distribución de las cosas parece aleatoria: todo
debe verse organizado, natural, amplio", "las fuentes están bugueadas,
árboles mal distribuidos, los puentes con agua mal hechos", "crea más
lagunas", "el lobby cerrado por una valla con puertas grandes que se
abren", "apóyate en Studio con capturas" y "más tareas con los animales".
Todo se miró en Studio en modo edición (carpeta temporal, capturas,
borrada después; iluminación y terreno como estaban).

**Los animales, redondos y con textura** (`LobbyFauna.luau`): se probó en
Studio un prototipo y se rehízo la base. Ya no son cajas: cada pieza
"blanda" es un óvalo (Part con SpecialMesh de esfera, que se estira a lo
que mida) o un cilindro (SpecialMesh de cilindro), con textura de tela
(Fabric) en el pelo y las plumas y lisa en ojos, narices, pezuñas y picos.
`quad`: cuerpo con pecho y grupa que se solapan, barriga, muslos que salen
del cuerpo, patas de cilindro con pezuña, cuello, cabeza con hocico,
nariz u orificios, boca, ojos esféricos de tres piezas sobre la cara
(`onEgg` los pone en la superficie del óvalo), orejas con su interior y
cola con punta. Las manchas van sobre la piel. Cada especie se repasó
(vaca con mancha en la cara, cuernitos, ubre y cencerro; caballo con
cabeza grande, crin, lucero y montura con estribos; perro con collar y
chapa; etc.).

**El botón de Interactuar no estorba**: se apaga mientras el animal va
contigo (el pollito en tu cabeza), te sigue, lo montas o está en un
evento.

**Las zonas, rehechas como escenas** (`Lobby`: `BIOMES`, `LANDMARKS`,
`LAGOONS`, `TRAILS`, y el constructor `SCENE`):
- **Suelo de terreno de Roblox** (con su textura y su hierba que se
  mueve), una meseta a `BIOME_Y` = 4,75, cada zona con su material
  (hierba, hojarasca naranja, arenisca roja, arena, tierra dorada,
  nieve). El suelo de piezas del parque llega solo hasta el seto.
  Medido en Studio: el terreno sube su superficie 2 studs sobre lo que se
  rellena y el agua solo queda en múltiplos de 4; `tfill` lo compensa y
  todo relleno es grueso.
- **Caminos** de terreno (tierra, o baldosa en otoño, bambú e invierno)
  desde la puerta hacia cada sitio, con **faroles** del estilo de la zona
  cada 30 studs y **una banca** junto a uno de cada dos.
- **14 lagunas** de agua de verdad (antes una por zona, y de mentira):
  hondas (fondo a -3: se puede nadar), con forma de varios lóbulos (un
  círculo solo sale octogonal), orilla de arena o barro, juncos, rocas y
  nenúfares en la orilla real (`shoreAlong`), y las grandes con **muelle**
  y banca. El lago del invierno y una charca más, de hielo pisable.
- **Puentes de verdad**: cuando un camino cruza agua, un puente de tablas
  en arco con barandillas de orilla a orilla (rojo en el bambú). El
  arroyo del otoño sale de la orilla del lago y el camino lo cruza con su
  puente. (Los caminos se pintan antes que el agua: el agua los corta.)
- **Cada sitio en su lugar**, de cara al camino: granero con silo, casa
  de campo, gallinero, corral con valla y abrevadero, corral del barro,
  cuatro campos en cuadrícula con espantapájaros y girasoles detrás,
  huerto; cabaña y campamento en otoño; torii, jardín zen y **pagoda** de
  tres pisos en el bambú; templo con antorchas y cascada en la selva; una
  **calle** con el saloon y la **tienda** enfrente en el oeste; pirámide
  con obeliscos, oasis con corro de palmeras y jaimas en el desierto;
  acacias colocadas a mano, gran roca y termiteros en la sabana; dos
  iglús, muñeco de nieve y cristales en el invierno.
- **Árboles en bosquecillos** (el mejor sitio de varios: ni en fila ni
  amontonados), con matas al pie, **bosque de fondo** en dos hileras junto
  a los peñascos, bosquecillos de relleno y **prados de flores** en los
  claros, y una hilera de rocas y matas entre zona y zona.

**El seto con puertas** (`parkFence`, `LobbyGates.luau`): el parque queda
rodeado por un seto recortado de 14 de alto (no se salta ni desde la
meseta) con pilares de piedra y faroles, y en cada zona una **puerta
grande**: dos torres con tejado de su color, un arco con el nombre
("GRANJA", "OTOÑO"...), suelo de piedra y dos hojas de madera con
herrajes que **se abren hacia fuera al acercarte** (a 30 studs) y se
cierran al irte (las mueve tu cliente; el choque también). Fuera, una
rampa de terreno sube a la meseta. Del pueblo a cada puerta, un camino de
grava con farolas.

**Más que hacer con los animales** (`AnimalTasksClient.luau`): el botón
ahora es **Interactuar** y abre un menú a la derecha: ❤️ Acariciar,
🥕 Dar de comer (cada uno su comida), 🪮 Cepillar (brilla), 🥛 Ordeñar
(vacas: cubo de leche), 🥚 Recoger huevos (gallinas: nido y huevo),
✂️ Esquilar (ovejas: se quedan sin lana 90 s), 🦴 Lanzar el palo (perros:
corren y te lo traen), **🐎 Montar** (caballos, mustangs, camellos,
elefantes y renos: subes la cadera de tu personaje, te sientas y el
animal va debajo contigo, más rápido; saltar te baja) y el evento del
animal si tiene. Cada tarea da 3 notas (hasta 20 tareas pagadas al día,
una cada 3 s: `AnimalEvents.task`) y cuenta para los logros **Cuidador**
(30 tareas) y **Jinete** (montar tres especies distintas).

Peso: el parque pasa a ~24 600 partes (tope de la prueba: 26 000); lo que
más pesaba (helechos de 40 partes, margaritas, rocas de Decor en las
lindes) se cambió por cosas más ligeras.

### Los animales, rehechos, y los eventos con animales (08/10/2026)

El dueño: "los animales son demasiado simples: uno por uno mejóralos, más
animados, detallados, con más animaciones y eventos; que el jugador pueda
interactuar con ellos; que te puedas robar un pollito y la gallina te
persiga, y si aguantas x tiempo te dé monedas y un logro secreto; y así
eventos con animales de alrededor".

**El diseño** (`LobbyFauna.luau`, reescrito): cada animal se arma con
`quad` (cuadrúpedos) o `bird` (aves), que ahora ponen ojos de tres piezas
(blanco, pupila y brillo), nariz u orificios, boca, rubor, pezuñas o
patitas de otro color, orejas con su interior, colas con punta, pecho,
franja del lomo y manchas. Y lo de cada especie: la vaca con manchas,
ubre y cencerro; el caballo con crin, mechón, lucero y montura; la oveja
de bolitas de lana; la cabra con cuernos y perilla; el perro pastor con
collar y lengua; el gato con bigotes; el cerdo con colita en espiral; la
gallina con cresta y barbilla; la ardilla con su cola en tres tramos y una
bellota; el erizo de púas; la osa con pecho claro; el panda con su caña
de bambú; la carpa koi con manchas; el ciervo moteado con astas; el mono
con cola enroscada; la capibara con un pajarito encima; el jaguar
moteado; el longhorn con cuernos de punta oscura; la serpiente con lengua;
el camello con manta y borlas; el escorpión con aguijón rojo; la jirafa
moteada con crin y osiconos; la elefanta con orejas rosadas por dentro; la
cebra rayada hasta las patas y la cara; el león con melena doble; el ñu
con barba; el rinoceronte con su picabueyes; el pingüino con pechera
amarilla; la foca con bigotes; el reno con cascabel; la liebre ártica con
puntas negras en las orejas... Hay 52 especies (nuevas: cabra, gato y
camellito).

**Las animaciones**: las patas giran desde la cadera (y la pezuña con
ellas), respiran, parpadean, mueven las orejas, menean la cola (deprisa
si están contentos), giran la cabeza para mirar alrededor o a ti, pastan,
y parados hacen cosas (`idles`): sentarse, tumbarse, **dormirse (💤)**,
olfatear, rascarse, dar un saltito, picotear, batir las alas, revolcarse,
ponerse de pie (suricatas, ardillas, conejos), aullar a la luna (coyote),
rugir (león), echarse agua (elefantes), aplaudir (focas), comer bambú
(pandas), rumiar... Burbujas encima: ❗ susto, ❤️ cariño, 💢 enfado,
😋, 💤, 📸...

**Con el jugador**: los asustadizos (conejos, ardillas, ciervos, cebras,
lagartijas, zorros...) **huyen si llegas corriendo**; los curiosos
(perros, gatos, cabras, cerdos, vacas, pingüinos, focas...) te miran,
menean la cola y a veces **se acercan a verte (❓)**. Todos los de tierra
tienen **"Acariciar"** (E, o X en mando): ❤️, saltito y meneo de cola;
perros, gatos, cabras, cerdos y las crías **te siguen** un rato. Acariciar
15 especies distintas da el logro **"Amigo de los animales"**. Los
animales del parque de siempre (conejos, ardillas, gatos, un perro y
mariposas) también son ahora de LobbyFauna (LobbyLife ya no saca los
suyos).

**Los eventos** (`AnimalEventsClient.luau`; reglas y premios en
`AnimalEvents.luau`; remoto `AnimalEvent`):

| Evento | Zona | Cómo empieza | Qué hay que hacer |
| --- | --- | --- | --- |
| 🐥 ¡Roba un pollito! | Granja | "Robar pollito" en un pollito | Te lo llevas en la cabeza y su gallina te persigue (cada vez más rápida, con arrancones 💢). Aguanta 25 s sin que te alcance ni salir de la granja |
| 🍯 La miel de la osa | Otoño | El tarro junto al campamento | La osa te persigue 20 s |
| 🐷 ¡Cerditos escapados! | Granja | El saco de comida junto al barro | Atrapa a los tres cerdos (45 s) |
| 🐒 El mono ladrón | Selva | El cesto de plátanos delante del templo | Alcanza al mono que se llevó el plátano (40 s) |
| 🎋 Comida para el panda | Bambú | "Dar de comer" en un panda | Cuatro brotes brillan por la zona: recógelos y vuelve (90 s) |
| 🐪 El camellito perdido | Desierto | "¿Qué te pasa?" en el primer camello | Busca al camellito (❗), te sigue: llévalo a la caravana (2 min) |
| 🐧 Carrera de pingüinos | Invierno | "¡Echar una carrera!" en un pingüino | 3-2-1 y a la bandera del otro lado del lago |
| 📷 Safari | Sabana | La cámara junto a la charca | Acércate a seis animales distintos (150 s) |
| 🤠 Rodeo | Oeste | "Domar" en un mustang | Corre a su lado 8 s en total mientras da vueltas (45 s) |

Premios de 25 a 40 notas, una vez cada 8 minutos por evento (se puede
repetir antes, sin premio). El del pollito da además el logro secreto
**"Ladrón de pollitos"** (150 notas), y hacer los nueve, el secreto
**"Guardabosques"** (300). En la lista de logros, los secretos salen como
"🔒 Logro secreto" hasta conseguirlos.

**El servidor**: los animales viven solo en el cliente, así que se fía lo
justo: al empezar apunta la hora y mira que estés en la zona del evento;
al acabar mira que haya pasado al menos `minTime` (nadie aguanta 25 s en
10), que no se pase de `maxTime`, que sigas en la zona y la espera entre
premios (`AnimalEvents.finish`). Acariciar cuenta especies distintas en
`_pets` (como mucho una cada 0,8 s). Contadores nuevos en `_stats`:
`animalFriends`, `pollito`, `animalEvents`.

### Lo que vio el dueño el 07/10/2026 (segunda vuelta)

- **Las fichas de ajedrez en pantalla**: con los símbolos de ajedrez de
  Unicode algunas piezas no salían con la letra de Roblox, y el peón salía
  como emoji (negro para los dos). Ahora cada pieza es una ficha redonda,
  blanca o negra, con su inicial en español (R rey, D dama, T torre, A
  alfil, C caballo, P peón; la leyenda va debajo del tablero). La dama de
  las damas es una "D" dorada, y el tres en raya usa X y O.
- **Los pingüinos parpadeaban al deslizarse**: pasaban de tumbados a de
  pie en cada fotograma (el que va detrás arrancaba y paraba sin parar) y
  se hundían en el hielo. Ahora el que sigue tiene margen (arranca a más de
  1,8 y para a menos de 0,6), deslizarse dura un rato y entra y sale poco a
  poco, y sobre el lago helado todos pisan por encima del hielo.
- **Las montañas tapaban las zonas**: el anillo cercano de cerros (a
  400-445 del centro) caía dentro de las zonas temáticas: se quitó. Quedan
  16 picos lejanos (a 650-730), dos detrás de cada zona y de su color.
- **El borde del mapa**: además de la pared invisible (ahora de 200 de
  alto), un anillo de **peñascos** de bloques alrededor de todo el césped
  (`EdgeCliffs`: 140 rocas de 18 a 30 de alto, con picos más altos cada
  tres), cada tramo del color de la zona que cierra (musgo, hojas, roca
  roja, arenisca, nieve). Nadie los salta (un salto llega a ~7).

### Los animales de las zonas (07/10/2026)

El dueño: "muchos más animales, más variedad, que unos interactúen entre
sí (un zorro persiguiendo un conejo, un oso con sus crías, caballos
pastando...) e innova". `LobbyFauna.luau` (cliente, lo arranca LobbyLife;
solo adorna y no gasta servidor): **unas 50 especies y ~150 animales** de
bloques, cada zona con los suyos (`LobbyFauna.POPULATION`):

- **Granja**: vacas que pastan, caballos dentro del corral, un rebaño de
  ovejas con su **perro pastor** dando vueltas alrededor, cerdos en el
  barro, **gallinas con sus pollitos detrás**, una **pata con patitos**
  nadando en el estanque y mariposas.
- **Otoño**: ardillas que corren a saltos, erizos, una **osa con dos
  oseznos** que va a beber al riachuelo, jabalíes y un **zorro que acecha
  y persigue a los conejos**.
- **Bambú**: pandas **sentados comiendo bambú** (y un pandita), grullas
  metidas en el estanque, **carpas koi nadando** en círculo, ciervos con
  manchas en manada y tanukis.
- **Selva**: monos que dan **brincos** alrededor del templo, tucanes y
  loros volando en círculo, ranas a saltos y capibaras junto a la
  cascada, tortugas, un jaguar y mariposas.
- **Oeste**: una manada de **mustangs que a veces sale al galope**, vacas
  de cuernos largos, buitres en círculo, un **coyote que persigue al
  correcaminos**, serpientes que reptan, armadillos y **rodadoras** que
  cruzan con el viento dando botes.
- **Desierto**: una **caravana de camellos** en fila que va a beber al
  oasis, escorpiones, lagartijas, fenecs, **suricatas que se ponen de pie a
  vigilar** y buitres sobre la pirámide.
- **Sabana**: **jirafas que van a comer de las acacias** (estiran el
  cuello), una **elefanta con su cría** que va a la charca, una manada de
  cebras y una **leona que las acecha: al echar a correr, sale huyendo toda
  la manada**, un león tumbado junto a la gran roca, ñus, avestruces y un
  rinoceronte.
- **Invierno**: **pingüinos en fila que se tiran de panza** al cruzar el
  lago helado, una **osa polar con sus crías**, focas tumbadas que
  aletean, renos en manada y un **zorro ártico que persigue a las
  liebres**.

Cómo se portan: pasear y pararse (los que pastan bajan la cabeza), ir a
beber, seguir a la madre (o al de delante, en fila), ir en manada (y huir
todos juntos), acechar y perseguir (el cazador se acerca despacio y a 28
studs echa a correr; la presa siempre corre un poco más y al rato los dos
se cansan: nadie atrapa a nadie), volar o nadar en círculo, brincar,
rodar, ponerse de pie, sentarse o tumbarse. No pisan el granero, la
pirámide, el templo... (`OBSTACLES`) ni salen de su zona.

**El tiempo de cada zona** alrededor de la cámara: nieve en el invierno,
hojas naranjas en otoño, pétalos en el bambú, luciérnagas en la selva y
polvo en el oeste y el desierto. Y los árboles de otoño también sueltan
hojas naranjas (LobbyLife).

Rendimiento: solo piensa y se mueve lo cercano (a menos de 140 studs; a
media distancia, un fotograma de cada tres) y todas las piezas se mueven
juntas con `BulkMoveTo`. La prueba (`LobbyFauna.spec`) simula dos minutos
con todos: nadie se sale de su zona ni del parque, y los cuatro cazadores
persiguen a alguien.

### Las zonas temáticas alrededor del parque (07/10/2026)

El dueño pidió que alrededor hubiera zonas con tema (desierto, invierno,
oeste, otoño "y así") para darle vida al mapa. El anillo de fuera
(`Lobby.BIOME_RING`, de 300 a 466 studs del centro: pasados los
minijuegos, la torre, los portales y el club, hasta la pared invisible) se
reparte en **ocho porciones de 45°** (`Lobby.BIOMES`), cada una con su
suelo (manchas grandes que se solapan y se salen un poco, para que el paso
de una a otra no sea una raya), su vegetación y lo que la distingue:

- **La Granja**: campos arados con hileras de lechuga, maíz y trigo,
  girasoles, un granero rojo con silo, balas de paja, un corral con valla y
  abrevadero, un charco de barro, un estanque, un espantapájaros y una casita.
- **El Bosque de Otoño**: árboles naranjas y abedules, montones de hojas,
  setas, calabazas, troncos, un campamento con tienda y fogata, y un
  riachuelo con su puente.
- **El Jardín de Bambú**: bambú, cerezos, bonsáis, un torii a la entrada
  con faroles, un jardín zen rastrillado con tres rocas y un estanque de
  carpas con puente y nenúfares.
- **La Selva**: palmeras, helechos, flores, una cascada y las ruinas de un
  templo escalonado con musgo, lianas y escalera.
- **El Lejano Oeste**: tierra roja, mesetas, arcos y pilares de roca,
  saguaros, un SALOON con porche y puertas batientes, un depósito de agua
  sobre patas y una carreta.
- **El Desierto**: dunas, una pirámide, un oasis con palmeras y una jaima.
- **La Sabana**: hierba dorada, acacias de copa plana, baobabs, una charca,
  termiteros y la gran roca.
- **El Invierno**: nieve, bosque de abetos nevados, un lago helado con
  icebergs, un iglú con su túnel, un muñeco de nieve y cristales.

Los sitios que las distinguen tienen posición fija (`Lobby.LANDMARKS`,
`Lobby.landmark`): los usan también los animales (van a beber a la charca,
al corral...). Para no pasarse de peso, lo repartido usa `detail = 1` de
Decor, y los abetos y palmeras de las zonas son de bloques (`blockFir`,
`blockPalm`: 8 y 12 partes; los de Decor tienen 80 y 57). El parque entero
pasa de ~8000 a ~14300 partes (tope de la prueba: 16000); con
StreamingEnabled cada cliente carga lo cercano. Los árboles sueltos, las
lomas y las manchas de verde del parque ya no salen fuera del anillo.

### El club de juegos de mesa (07/10/2026)

El dueño pidió juegos para dos jugadores "como un ajedrez, un 4 en línea".
Al suroeste, pasada la avenida (`Lobby.CLUB`, sendero desde el jardín de
la fuente): una tarima redonda de madera con pérgola, guirnaldas de luces,
topiarios y un arco "CLUB DE JUEGOS", y **seis mesas**
(`Lobby.CLUB_TABLES`): dos de **ajedrez**, una de **damas**, dos de
**4 en línea** (marco azul de pie) y una de **tres en raya**, cada una con
su placa y dos sillas (Seat de Roblox).

- **Cómo se juega**: te sientas; con los dos lados ocupados empieza la
  partida. A la derecha sale el tablero en pantalla (`BoardGamesUI`):
  tocas tu ficha (se marcan sus destinos) y adónde va; en 4 en línea, la
  columna. Cada uno lo ve desde su lado. Si estás solo, **🤖 Contra la
  máquina**. Durante la partida, **🏳️ Rendirse**; al acabar, **🔁 Otra**
  (cambia quién sale; en ajedrez, de color). Saltar te levanta (a media
  partida es rendirse). Cada turno tiene su tiempo (ajedrez 120 s, damas
  60, 4 en línea 45, tres en raya 30); si se acaba, pierdes.
- **Las fichas en la mesa** las pone el servidor y las ve todo el que
  pase: piezas de ajedrez de bloques con su silueta (peón, torre con
  almenas, caballo, alfil, dama con corona, rey con cruz), damas (la dama
  con dos pisos y aro dorado), fichas rojas y amarillas en el marco, ✕ y ◯
  de neón; la última jugada, marcada.
- **Las reglas** (`BoardGames.luau`, con pruebas): ajedrez completo
  (enroque, al paso, coronar a dama, jaque mate, ahogado, tablas por solo
  reyes o 50 jugadas; la prueba clásica de 8902 posiciones a tres medias
  jugadas da exacto), damas sencillas (comer obligatorio y en cadena,
  coronar), 4 en línea y tres en raya. El servidor solo acepta jugadas de
  la lista de legales y en tu turno. La máquina: tres en raya y 4 en línea
  con reglas (ganar, tapar, no regalar, centro), damas y ajedrez mirando
  dos o tres medias jugadas con algo de azar.
- **Premio** (`Minigames.GAMES.mesa`, lo cobra el servidor con
  `AwardMinigame` de ProgressService): ganar a una persona 15 notas,
  tablas 5, ganar a la máquina 5; una vez cada 2 minutos y dentro del tope
  diario de los minijuegos.
- **Servidor**: `BoardService.server.luau` (remotos `BoardAction` y
  `BoardUpdate`; el tablero viaja como texto: `BoardGames.encode`).

### Los círculos ya no se reabren solos (07/10/2026)

Al pisar el círculo del Taller o el del Tutorial se abría el menú; al
cerrarlo con Esc, como seguías encima, se volvía a abrir sin parar. Ahora,
al volver a la plaza, el círculo donde estás de pie queda "en espera"
(`lobbyUI.holdTriggers`) hasta que sales de él.

### Enviar niveles a revisión (06/10/2026)

El dueño pidió que los jugadores le ENVÍEN sus niveles, con la dificultad
que creen que tienen, y tener un botón para revisarlos, darles nota y
elegir cuáles van al desafío diario.

- **El jugador** (pestaña Editor): en cada nivel suyo, botón **Enviar**;
  se abre una fila con las cinco dificultades (🟢 Fácil, 🟡 Normal,
  🟠 Difícil, 🔴 Experto, 😈 Demonio). Tiene que estar **verificado**
  (completado desde el INICIO después del último guardado). Máximo 3
  esperando a la vez por cuenta, 150 en toda la cola, 5 s entre envíos.
  La ficha dice cómo va: "📨 En revisión", "✅ ¡Aceptado! ★★★★☆" o
  "❌ No aceptado: <nota del dueño>". Mientras espera puede cambiar la
  dificultad o **retirarlo**; si lo rechazan, puede volver a enviarlo; si
  lo borra, sale de la cola.
- **El dueño** (solo `Config.editors`): pastilla **📋 Revisar** en la
  plaza (`ReviewPanel.luau`), con tres pestañas:
  - **📨 Enviados**: del más viejo al más nuevo. Cada nivel: autor,
    cuándo, la dificultad que dice el autor, lo que dura, y avisos si lo
    cambió después de enviarlo o si ya no está verificado. **Jugar** (lo
    abre como cualquier nivel), **estrellas** 1 a 5, **dificultad**
    final, **mundo** (Montañas y primavera, Desierto, Nieve), **Diario**
    sí/no, una nota para el autor, y **Aceptar** (pasa a oficial en ese
    mundo) o **Rechazar**.
  - **⭐ Oficiales**: todos los oficiales, para ponerlos o quitarlos del
    diario y cambiar sus estrellas y dificultad.
  - **🗂️ Decididos**: las últimas decisiones.
- **El desafío diario** (`Daily.pool`): si hay algún oficial marcado
  "Diario", el desafío elige solo entre esos; si no, entre todos, como
  antes. La lista se ordena por id para que todos los servidores elijan
  el mismo nivel el mismo día.
- **Servidor** (`EditorService`): remotos `EditorSubmit` (enviar, o
  retirar con "cancel"), `ReviewList` y `ReviewDecide` (solo el dueño;
  acciones accept, reject, daily, rate). La cola está en el DataStore
  `MixingLine_Review_v1`, clave `queue`, y se cambia con UpdateAsync. Las
  reglas están en `Submissions.luau` (con sus pruebas). Los oficiales
  guardan además `daily`, `stars` y `difficulty`, que van al nivel
  (`level.daily`…) y a la lista ligera del menú. El dueño puede abrir
  cualquier nivel con `EditorLoad` (así revisa). Cada 5 minutos cada
  servidor relee el índice de oficiales: lo que aceptas en un servidor
  llega a los demás sin reiniciarlos.

### Ciudad de Neón: un nivel hecho por Claude (05/10/2026)

El dueño pidió un nivel completo, con nombre, una canción con ritmo del
catálogo y las herramientas del editor bien usadas. Está en
`Levels/CiudadDeNeon.luau` (DATOS, como el Tutorial: se juega desde el
menú y con "Copiar" en la pestaña Editor se abre una copia para
retocarla). Lo armó `tools/levels/CiudadDeNeon.luau`, un cuaderno que
coloca cada pieza con números y no corre nunca en el juego.

**La canción**: "Neon Beats" (Creator Store 100211958181285), medida en
Studio SIN darle a Probar: un AudioPlayer en modo edición, sin conectar
a los altavoces (no suena), cableado a un AudioAnalyzer; se graba la
energía de graves y medios 60 veces por segundo y se saca el tempo por
autocorrelación y la fase con un peine. El método se validó con dos
relojes del Creator Store de tempo conocido (midió 99,99 y 135,01 BPM).
Resultado: **128,00 BPM, primer golpe a 0,016 s**, 142 s, estable de
principio a fin. Estructura por compases: intro (0-3), subida (4-15),
drop (16-31), drop 2 (32-47), calma (48-63), final (64-75).
(De paso: la canción del Tutorial mide unos 128 BPM, no los 100 que
dice su archivo.)

**El nivel** (140,6 s, 163 toques, 6 saltos, 3.354 piezas), siguiendo lo
que pidió el dueño: **carretera ancha, nada de un hilo sobre el vacío**.

- **Avenidas** de 20 studs en las partes tranquilas y 16 en los drops,
  con **aceras** alrededor, **bordillos de neón** del color de cada
  sección (Sólidos: chocar es perder) y baldosas que **suben desde abajo**
  cuando la línea se acerca (rise por Area).
- **Una ciudad** alrededor: manzanas de edificios con azoteas y ventanas de
  neón (más bajos cerca de la avenida para no tapar la cámara), rascacielos
  al fondo, suelo con cuadrícula de neón.
- **Por secciones**: intro con un giro por compás; subida cada dos golpes
  con farolas que se encienden al pasar y un último compás a cada golpe;
  **drop** con giros seguidos, pilares con cubos que **laten** con cada
  golpe y **saltos** (plataformas de impulso del ancho de la carretera:
  vuelas justo dos golpes sobre un canal de luz); **drop 2** con
  **contratiempos**; **calma** más lenta (velocidad x0,85) con cubos que
  flotan; **final** más rápido (x1,15) y una meta dorada con confeti.
- **Cámara** (claves): se acerca antes del drop, se abre con temblor en
  cada drop, se inclina en el drop 2 y sube lenta en la calma. **Cielo**
  (claves): color de niebla, bloom y saturación por sección. **Chispas**
  en cada drop y **textos** en pantalla ("Se acerca el drop…", "¡Impulso!",
  "Ojo a los contratiempos", "Respira…").
- **Lo que se recoge**: 10 diamantes (uno en lo alto de un salto: se coge
  volando), 3 coronas y 2 checkpoints de corazón.
- **Justo**: el cuaderno comprueba con la simulación del juego que se
  completa recogiéndolo todo y que **tocando 0,2 s antes o después en
  todos los toques también se completa**. Tras cada salto el siguiente
  toque va un golpe después de aterrizar (para que tocar un pelo antes no
  caiga en el aire), y el impulso y la meta cubren todo el ancho.

**La guía, antes de empezar**: en el menú de niveles, a la izquierda de
JUGAR, el botón **🧭 Guía** (menta encendida, nube apagada) enciende o
apaga las flechas de giro antes de la canción; a la derecha sigue **🎨
Línea** para elegir el diseño. También sigue en Perfil.

### La Academia del Editor y el Profe Noob (05/10/2026)

Al **oeste, pasada la avenida**, detrás del Templo de la fama y con su
sendero (`Lobby.ACADEMY`): un pabellón abierto con suelo crema, pared de
franjas pastel, una **pizarra** grande, cuatro columnas de colores, techo
cielo con su frontis "ACADEMIA DEL EDITOR", la mesa del profe con su
portátil y una manzana, tres filas de pupitres, jardineras y banderines.

**El Profe Noob** (`EditorTutor.luau`, en el cliente: cada uno ve el
suyo) es un noob de bloques con **birrete** y **puntero**, y está vivo:
respira, **te sigue con la mirada** cuando te acercas, te saluda y cambia
lo que dice su bocadillo ("¿Te enseño a usar el editor? 🎓"), y si no hay
nadie se estira, se rasca la cabeza o se pone a pensar. Pulsa **E** (o X
en el mando) para la clase.

**La clase**: la cámara se pone delante del profe, tu personaje y la
interfaz de la plaza se esconden, y aparecen la **pizarra** (izquierda) y
el **diálogo** (abajo). 7 capítulos y 24 pasos que cubren el editor de
verdad (sacado de `Editor/Help` y `Editor/Tour`): abrirlo y los cuatro
modos; construir (arrastrar, la capa con C y [ ], Suelo / Sólido); la
línea (INICIO y META, cómo se mueve, giros de toque y de momento,
velocidad e impulso, diamantes, coronas y checkpoints); editar (elegir,
mover, Transformar, Organizar); ritmo (la canción y los golpes, la línea
de tiempo, Animar, grupos y triggers, cámara y cielo); probar (P y
Shift+P, Revisar, guardar, Copias, verificado, código); y atajos.

- Cada paso tiene un **dibujo animado** en la pizarra (`EditorTutor.ART`):
  piezas que se colocan en una rejilla y una fila que se pinta de una
  pasada, la capa que salta con C, la línea que choca con un Sólido, la
  línea que va del INICIO a la META, la que gira con cada toque y cae sin
  suelo, la caja del giro y su tramo en la canción, la onda con los golpes
  marcados, el bloque que hace cada animación, el grupo que salta con su
  trigger, el Revisor con su lista, las teclas que se iluminan…
- El profe hace **un gesto por paso** (saluda, señala la pizarra con su
  puntero, piensa, aplaude, salta, pulgar arriba) y **habla** moviendo la
  cabeza mientras el texto **se escribe solo** con un tic de voz.
- Arriba de la pizarra, los **capítulos** (se puede saltar a cualquiera; los
  hechos en menta). La pizarra 3D del pabellón muestra el capítulo y el
  título. Teclado: → o Espacio sigue (el primer toque termina de escribir),
  ← vuelve, Esc sale; mando: A sigue, B sale.
- Al terminar, un **diploma** con tu nombre: **100 notas** y el título
  **"Arquitecto 🎓"**, una sola vez (remoto `ClaimTutor`, `_tutor`).
- A quien todavía no puede abrir el editor (`Config.editors`), el profe le
  dice que pronto podrá.

Las pruebas miran que cada paso tenga dibujo, gesto y texto, que cada
dibujo se arme sin romperse y que las teclas que enseña estén en la Ayuda
del editor.

**El profe es el avatar del dueño (05/10/2026).** El noob "daba mal
rollo": ahora el profe es el avatar de `Config.teacher` (el dueño), y así
lo ven todos. El servidor (LobbyService) lo arma una vez y lo deja en
`DancingLine.TutorAvatar` con su `UserId` y su `DisplayName`; cada cliente
lo clona (`EditorTutor.makeAvatarProfe`): raíz anclada, puntero en la
mano, y las animaciones de Roblox (de pie; saludar, señalar, celebrar y
reír según el gesto del paso). A mano encima: el cuerpo gira hacia quien
se acerca (y hacia la pizarra al señalar) y el cuello mira, se ladea al
pensar y asiente al hablar. En el diálogo salen su foto y "Profe
<nombre>". Si el avatar no llega (Studio sin acceso a la API), vuelve el
noob de bloques.

**Arreglo (05/10/2026): el profe no salía.** El juego tiene
`StreamingEnabled`: el mapa llega al cliente por partes, primero lo
cercano. El profe buscaba su sitio (`TutorSpot`) en el mapa al entrar a la
plaza y, como la academia está lejos, aún no había llegado: no salía.
Ahora el sitio se calcula de los datos (`Lobby.academyFrame`,
`Lobby.tutorSpot`) y la pizarra 3D se pinta cuando llega. Regla para lo
que venga: **en el cliente, no buscar en el mapa piezas lejanas al
arrancar**; calcular su sitio desde `Lobby` (como `fishSpot` y
`parkourGoal`) o esperarlas.

### La pesca en el lago (05/10/2026)

En la **punta del muelle del lago** (la banca pasó a la arena): una
alfombrilla azul que se pisa, un arco "🎣 Pesca" que se cruza por debajo,
un cubo y una caja de cebos (`Lobby.FISHING`, `Lobby.fishSpot()`,
`Lobby.fishWater()`). Al pisarla aparece el **panel de pesca** abajo:

1. **Lanzar**: tu personaje mira al agua y se queda quieto, saca una
   **caña** rosa (solo la ves tú), el **corcho** vuela en arco con su hilo
   hasta el agua, salpica, y se mece esperando.
2. **¡Pica!** (cuando lo decide el servidor, de 2 a 6 s): el corcho se
   hunde y salpica, el botón se vuelve coral "¡TIRA!", y aparece la
   **barra**: una aguja va y viene, cada vez más rápido, y hay que tocar
   (botón, Espacio, E o A del mando) con la aguja en la **zona verde**.
   Hay 4 s; si no, se escapa.
3. Lo que sale lo decide el **servidor** (`FishCast` / `FishReel`): mira
   que estés en el muelle, que el lance sea el último que pidió y que el
   toque llegue a tiempo, y tira los dados (`Minigames.fish`). Se celebra
   con la tarjeta de premio.

**Lo que puede picar** (`Minigames.FISH`): pececito plateado (1 nota),
carpa (2), pez globo (4), una bota vieja (0, para reírse), cangrejo (5),
pulpo (8), pez dorado (25), cofre del lago (60) y, muy raro (0,7 %), el
**Pececito mágico** (un adorno de cabeza que solo sale aquí) o el título
**Pescador Legendario**; si ya los tienes, salen como un cofre de 60
notas. La **suerte x3** (potenciador Premium) triplica lo raro y ensancha
la zona verde. El VIP y el x2 también cuentan. Se guarda en `_fishing`
(`count`, `caught`); a los 50 peces, el título **Rey del Lago**.

### La tienda Premium y los títulos (05/10/2026)

Lo que se paga con Robux, con su ventana propia (`PremiumShop.luau`): una
noche de caramelo con destellos que suben, el título dorado, tus notas, la
X, y cinco pestañas de pastilla a la izquierda:

- **✨ Destacado**: el **Pack Premium** (línea Nebulosa, estela Cometa,
  Corona de diamante y el título "★ Superestrella ★") y el **VIP** (+50 %
  de notas para siempre, el título "VIP ✦" y tu nombre dorado en la
  plaza), en grande; debajo, tu multiplicador de notas y los
  potenciadores activos con su reloj.
- **⚡ Potenciadores** (productos, se compran las veces que quieras):
  **Notas x2** y **Suerte de pesca x3**, 30 minutos; si compras otro con
  uno activo, el tiempo se suma.
- **👑 Accesorios**: los diseños premium (y "Tu avatar corriendo"), y el
  **Pececito**, que no se vende: solo sale pescando.
- **🏷️ Títulos**: todos. Los tuyos se llevan o se quitan; los de notas se
  compran ahí mismo; los demás dicen cómo se consiguen.
- **♪ Notas**: paquetes de 500, 1500 y 5000.

Se abre con la pastilla **Premium** de la plaza, con el **"+"** de tus
notas (va a la pestaña Notas) y con el botón **🏷️ Títulos** de la tienda
normal. Las compras usan los avisos de Roblox; al terminar, una tarjeta de
celebración (la de los minijuegos).

**Las reglas** están en `Premium.luau` (pases, productos, potenciadores,
multiplicador) y `Titles.luau` (títulos y cómo se consiguen), los dos sin
nada de Roblox y con pruebas. **El servidor** (`ProgressService`):

- guarda `_premium` (pases, cuándo vence cada potenciador, ids de compras
  ya dadas) y `_titles` (comprados o pescados, y el puesto);
- mira los **pases** al entrar (`UserOwnsGamePassAsync`) y al comprarlos,
  y entrega sus diseños;
- da los **productos** en `ProcessReceipt`: guarda al momento y, si no
  pudo guardar, lo deshace y contesta "todavía no" (Roblox reintenta); un
  id de compra nunca se da dos veces;
- aplica el **VIP y el x2** a lo que se gana jugando (corridas y la
  torre; no al cofre ni a los logros);
- remotos `GetPremium`, `BuyTitle`, `EquipTitle`; atributos `Vip`,
  `BoostNotas`, `BoostLuck` y `Title`.

**Los títulos** flotan sobre la cabeza de cada uno en la plaza
(`TitleTags.server.luau`: su color o su degradado, con filo oscuro; los VIP,
además, el nombre dorado) y salen en tu tarjeta, debajo del nombre. Se
consiguen con notas (Bailarín, Melómano, Alma de la Fiesta, Estrella del
Parque, Leyenda del Ritmo), con un pase (VIP, Superestrella), pescando
(Pescador Legendario, raro; Rey del Lago por 50 peces), subiendo la torre
10 veces (Escalador del Ritmo) o por **logros** (Perfeccionista, Realeza):
el sistema ya admite "por logro" y se añaden más cuando haya logros nuevos.

**Pendiente del dueño**: crear en el Creator Hub los pases (VIP, Pack
Premium, Tu avatar) y los productos (Notas x2, Suerte x3, 500/1500/5000
notas) y poner sus números en `Config.premium` y `Config.avatarPassId`.
Mientras estén en 0, la tienda dice "Pronto" y no se vende nada. Las
cuentas de `Config.editors` tienen todos los títulos y diseños para probar.

## Menu y progreso

El cliente abre en el lobby; cruzar un portal lleva al menú de ese mundo.
Al elegir un nivel se juega; `M` en cualquier momento de "listo",
"fallaste" o "completado" vuelve al menú, y desde el menú "‹ Lobby"
devuelve a la plaza.

Cada corrida se reporta por `ReportRun` (RemoteEvent), termine como
termine: `(levelId, elapsed, turns, finished)`. `ProgressService.server.luau`
no le cree al cliente: recorre los giros por el mundo del nivel
(`World.check`) y solo guarda si la línea sobrevivió hasta `elapsed` (una
corrida que murió se revisa hasta un instante antes de morir). Por nivel se
guarda `{ done, best, diamonds }`: si se completó, la mayor fracción de la
canción alcanzada y los diamantes recogidos en la mejor pasada. Los
registros viejos (`true`) se leen como completado sin diamantes.
`GetProgress` (RemoteFunction) le devuelve al menú ese registro para pintar
las fichas.

## El lobby

### Lo probado en Studio el 01/10/2026 (primera vez con ojos humanos)

Lo que falló al jugarlo publicado y ya está arreglado:

- **Caer por el borde dejaba sin avatar para siempre.** El juego carga los
  avatares a mano (`CharacterAutoLoads = false`), así que al morir nadie
  los volvía a cargar: `CharacterRemoving` no se dispara solo. Ahora hay
  dos redes en `LobbyService`: un **rescate por altura** (cada 0,4 s, quien
  baja de `Lobby.ORIGIN.Y - 40` vuelve arriba **sin morir**, que es lo que
  toca en un lobby) y, por si acaso, `Humanoid.Died` reaparece.
- **La línea viva se recortaba en cada giro.** Cada tramo sobresalía medio
  ancho por los **dos** extremos, así que en la esquina dos cajas peleaban
  por el mismo cubo. Ahora vale la regla de siempre: el tramo que termina
  se queda la esquina, el que empieza arranca en su sitio.
- **Las estatuas del Salón de la fama salían mal**: un avatar recién creado
  viene en pose de T y, con el Humanoid suelto, se derrumba. Ahora se les
  pone la pose de estar de pie, se congela y se ancla después.
- **La plaza ya no flota sobre el vacío**: debajo hay un **manto de nubes**
  (un disco ancho + 30 nubes) que cierra la vista. Con el rescate, caerse
  es blando, no una muerte.
- **Compañía a lo lejos**: tres **líneas lejanas** corren por circuitos en
  zigzag alrededor (radios 260/320/380, a distintas alturas), recogiendo
  gemas. No se puede llegar a ellas: son ambiente.
- **La música de la plaza** ya no es una sola pista en bucle (cansaba):
  `Config.lobbyMusic` es una **lista** que se baraja y se encadena. Cuatro
  pistas gratis del Creator Store.

Pendiente de esta tanda: la interfaz de la plaza es demasiado plana y
blanca; faltan color, textura, decoración y una disposición mejor.

Al entrar no hay menú: hay un **hub** (`Lobby.luau`), la plaza grande de la
maqueta aprobada (Fase V). Es un **archipiélago** sobre una rejilla de
`Lobby.U` = 6 studs (coordenadas de la maqueta: 0 a 40, centro en 20, 20;
`Lobby.at(gx, gy)`), unas 240 studs de punta a punta. Cada isla tiene tapa
de baldosas en dos tonos, cuerpo del color de su lado y una raíz debajo
para que flote. Las pasarelas quedan un pelo por debajo de las islas
donde se montan, así no parpadean.

- **Plaza del tocadiscos** (centro): un disco de vinilo gigante (se pisa;
  lo que gira es el brillo de la etiqueta), un anillo de 20 **baldosas que
  laten** a `Lobby.BEAT_BPM`, el **cofre diario** (por ahora avisa
  "pronto") y la **línea viva**: da la vuelta a la plaza en zigzag, se
  dibuja sola, recoge diamantes, pasa por dos cajas checkpoint y vuelve a
  empezar (`Lobby.livePath`). Aquí aparece quien entra.
- **4 salas de mundo** (diagonales, unidas por pasarelas con la línea del
  mundo en zigzag): arco de entrada del color de su línea con el umbral
  que respira, letrero con cuántos niveles y el **tablero de récords** del
  mundo. Dentro, hasta `Lobby.SLOTS` = 6 **pedestales** en arco, uno por
  nivel (`Lobby.levelsOf`: los de Levels y los oficiales), con su maqueta
  encima y un **círculo** delante: pisarlo abre la selección de ese mundo
  parada en ese nivel. El cliente pone sobre cada pedestal el nombre y tu
  marca. Alrededor, el paisaje del mundo.
- **Tienda de líneas** (norte): pedestales con muestras de línea y el
  mostrador (por ahora avisa "pronto"; llega con las líneas).
- **Pista de baile y música** (este): baldosas que se encienden en cada
  golpe, cabina de DJ y piano; delante de la cabina se escuchan las
  canciones.
- **Desafío diario** y **Taller** (sur): arco dorado ("pronto") y la mesa
  de dibujo del editor (abre Comunidad).
- **Salón de la fama** (oeste): podio de tres alturas y el tablero de
  récords de todos los niveles.

Los disparadores salen de la propia geometría (partes con atributo
`Trigger`: `level`, `shop`, `music`, `daily`, `community`, `chest`), así
que el círculo y su nivel vienen del mismo sitio (`Lobby.triggers(model)`).
En la barra de abajo hay un botón **Jugar** siempre visible: nadie tiene
que caminar para jugar.

Quién construye qué: el **servidor** arma la geometría una vez
(`LobbyService`, `Lobby.build`, después de cargar los oficiales) y sobre
eso caminan todos; cada **cliente** arma encima lo que se mueve
(`Lobby.buildLife`) y escribe tableros y letreros. Lo animado nunca viaja
por la red.

El hub vive lejos del origen **en horizontal** (`Lobby.ORIGIN`), no en
altura: la `Atmosphere` de Roblox se adelgaza al subir. Los niveles se
construyen en el origen hacia +X +Z, así que no se cruzan.

El avatar: `CharacterAutoLoads` está apagado y `LobbyService` decide
cuándo hay personaje según lo que el cliente informa por `SetPresence`:
en `"lobby"` se carga (dentro de la sala del mundo del que se vuelve, si
lo hay; si no, en la plaza); en `"playing"` se destruye. Caerse reaparece
en la plaza. La cámara es la normal de Roblox en el hub y vuelve a ser
`Scriptable` en el menú y en los niveles. Con pruebas (`Lobby.spec`: las
salas no se pisan, cada disparador y cada pedestal cae en su isla, la
línea viva cierra la vuelta, aparición en su sitio, tope de partes).

## HUD, pausa y ajustes

El HUD de partida entra deslizándose desde arriba al cargar un nivel:
nombre del nivel, porcentaje grande, los **diez diamantes en fila** que se
van llenando (la misma gema que en la tarjeta de resultados), el conteo, la
lectura de precisión, y arriba a la derecha el interruptor de la guía y el
botón de **pausa** (también `P`).

Pausar detiene la canción y el reloj; la línea se queda donde está. El
panel trae los ajustes que se tocan jugando (**música** y **guía**) y las
tres salidas: continuar, reintentar, menú. Al continuar hay una cuenta
corta (3-2-1, más rápida que la de inicio) y el reloj se vuelve a anclar a
la posición real del audio: manda la canción, no el tiempo acumulado.

Los ajustes (`settings`: `guide` y `music` 0..1) se guardan en el servidor
por `SetSettings` junto al progreso, con escritura espaciada. La música se
aplica al instante a lo que suene: la pista del nivel (`Config.musicVolume`
por el ajuste), la de la plaza (`Config.lobbyMusic`, en bucle y bajita,
que entra y sale en fundido y se apaga al cargar un nivel) y las
previsualizaciones. El deslizador es `UI.slider`; el mismo aparece en
Perfil y en pausa.

Sonidos de interfaz: cada botón toca `UI.sounds.click` al pulsarse (el
cliente lo registra desde `Config.sounds.click`). Transiciones: `UI.enter`
(un panel aparece desde un poco más abajo), `UI.slideIn` (el HUD desde
arriba) y `withCurtain` (un fundido del color del lugar entre lobby y
menú), para que ningún cambio de pantalla sea un corte.

## Fin de partida y diamantes

Morir es en dos tiempos. La línea choca (el tramo rebota hacia atrás y la
cámara se sacude) o cae (se desliza por el borde), estalla en partículas
de su color y del de peligro, la música se apaga en un tercio de segundo y
la cámara se queda mirando `deathHoldSeconds`. Solo entonces entra la
**tarjeta de resultados**: el porcentaje enorme contando desde cero, los
diez diamantes encendiéndose uno a uno con una nota que sube, y la mejor
marca (o "¡nueva mejor marca!"). Ganar es la misma tarjeta en verde, con
"¡Perfecto!" si se recogieron los diez. Mientras se ve la caída el input se
ignora (`state = "dying"`), para que un toque nervioso no reinicie antes de
ver qué pasó.

**Diamantes**: siempre diez por nivel (`World.DIAMONDS`), sembrados por
`World.diamonds` repartidos por la *canción* (no por la geometría) y
siempre sobre la ruta sugerida, corridos al centro del tramo si caen
demasiado cerca de una esquina. Quien sigue el ritmo los recoge todos;
quien se desvía o muere antes los pierde. Se recogen al pasar la cabeza a
menos de `World.DIAMOND_REACH`, y el servidor deduce cuántos se recogieron
recorriendo la corrida (`World.collected`): el cliente no manda esa cifra.
Se ven como un cubo apoyado en un vértice (`PathBuilder.buildDiamonds`),
del color de acento del tema, girando y flotando sobre la ruta; en la
interfaz son un cuadrado girado 45° (`UI.diamond`), lleno del acento o
vacío. Un nivel se completa sin diamantes; la puntuación alta exige los
diez.

Para probar el guardado real entre sesiones hace falta activar **Enable
Studio Access to API Services** en Game Settings → Security: sin eso,
`DataStoreService` falla en Studio (capturado con `pcall`, no rompe nada,
pero tampoco persiste mas alla de la sesion de Play).

## El fantasma

Al jugar aparece corriendo al lado la **mejor corrida guardada de ese nivel**,
con el nombre de quien la dejó.

Lo que lo hace barato es la misma decisión de siempre: como la posición sale
de `f(tiempo de la canción, instantes de giro)`, una corrida entera cabe en su
lista de giros. No se transmiten posiciones por la red ni se graba video: el
fantasma son los mismos números que el servidor ya valida, pasados por la
misma fórmula que mueve al jugador. Por eso además va perfectamente
sincronizado aunque se haya grabado hace meses — los dos corren contra la
misma canción, no contra el mismo reloj.

Esa es también la razón por la que **no** se hizo "fantasma de otro jugador en
tiempo real", que era lo que decía este README antes: como todo está anclado
al tiempo de la canción y no al reloj de pared, dos jugadores que arrancaron
en momentos distintos no son comparables en vivo (si el otro va atrasado en la
canción, sus giros futuros todavía no existen). Una carrera en vivo de verdad
necesitaría arrancarlos juntos, que es otra función.

Un detalle que se nota jugando: como solo compite por fantasma una corrida
que siguió la ruta dentro de `hitWindow` (0.2 s), el fantasma nunca puede
separarse más de ~3 studs de una línea bien jugada. Siempre es una carrera
apretada, por construcción.

## Niveles de la comunidad

Ahora un nivel puede venir de dos lados: de un archivo de `Levels/` (los del
juego, que manda Rojo) o del servidor (los que hace la gente). Abajo de eso no
cambia nada, porque un nivel sigue siendo solo datos: `Chart.register` mete los
de la comunidad en el mismo lugar del que salen los de archivo, y `PathBuilder`,
el progreso y el fantasma no se enteran de la diferencia.

El circuito completo:

1. En el menú, **"Crear un nivel"** abre el editor en blanco.
2. Pegas el id del audio (un número pelado sirve), tocas `P` y marcas los
   giros al ritmo con espacio.
3. Le pones nombre y aprietas `S`: el servidor te devuelve un **código** de 6
   caracteres (`6Z7QGD`), y el nivel aparece de una vez en tu menú.
4. Quien tenga el código lo escribe en "Agregar nivel de la comunidad" y le
   queda guardado para siempre en el suyo.

Tus propios niveles publicados aparecen solos: el autor queda anotado como
dueño para que no pueda perder su nivel por perder el código.

`M` sale del editor y vuelve al menú. `editorMode` en `Config.luau` sigue
existiendo como atajo de desarrollo: entra directo al editor partiendo de un
nivel que ya existe, para re-marcarlo.

### La frontera

`CommunityLevels.luau` es el único lugar donde entran datos hechos por otra
persona, y ahí no se cree nada: se revisa campo por campo y se **reconstruye la
tabla desde cero** en vez de guardar la que llegó. El `audioId` se vuelve a
armar a partir de los dígitos que se le sacaron con un patrón, nunca se guarda
el texto original.

Dos cosas que no son paranoia:

- **El tope de 1500 giros.** `PathBuilder` crea partes por cada giro, así que un
  nivel con cien mil giros congelaría a cualquiera que lo abra. El límite
  protege al que juega, no al que publica.
- **El filtro del nombre.** El nombre lo escribe una persona y lo ven otras, así
  que pasa por `TextService:FilterStringAsync`. Si el filtro falla, no se
  publica: es preferible perder una publicación que mostrar texto sin revisar.

Publicar tiene además un límite de ritmo por jugador, porque cada publicación
cuesta una escritura de DataStore y una revisión de texto.

## Calibración

El bpm ya está confirmado en 120 (medido con tap tempo en el editor sobre la
pista actual). Sigue siendo un dato por nivel, no global: vive en el archivo
de cada nivel dentro de `Levels/`, junto a `audioId`, `firstBeatOffset` y
`studsPerBeat`.

Para verificar el bpm de una canción nueva, la forma más confiable es tocar
`T` varias veces al ritmo dentro del editor. También puedes poner
`metronome = true` en `Config.luau` y escuchar si los clics caen sobre el
ritmo. `showTiming` muestra en pantalla el error en milisegundos de cada giro
acertado: errores siempre positivos significan problema de lectura o velocidad,
errores aleatorios en ambos sentidos significan que el bpm está mal.

### Calibrar el retraso del dispositivo

Perfil → **Calibrar ritmo** abre un metrónomo (100 bpm, 12 golpes, los 4
primeros para entrar en ritmo). El jugador toca el botón o Espacio en cada
golpe; la mediana de lo tarde que toca (ignorando toques a más de 300 ms) es
su retraso, guardado en `_settings.offset` (0 a 0.3 s). `LineClient.turn()`
lo resta al tiempo de la música, así el giro cuenta cuando el jugador *creyó*
oír el golpe (útil en móvil y con audífonos Bluetooth). Código en
`StarterPlayerScripts/Calibrate.luau`; prueba en `Tests/Calibrate.spec.luau`.

### Estatuas del Salón de la fama

Cada vez que se guarda el progreso, `ProgressService` calcula los puntos
del jugador con `Achievements.fame` (diamantes + 3·coronas + 2·veces
completado) y, si cambiaron, los escribe en el OrderedDataStore
`MixingLine_Fame_v1`. `LobbyService` lee los tres primeros cada 5 minutos y
pone su avatar real (`Players:CreateHumanoidModelFromUserId`, anclado y sin
colisión) sobre los escalones `Podium1..3` de `Room_fama`, mirando hacia
donde mira el tablero de récords, con medalla, nombre y puntos. Quedan en
`workspace.Lobby.FameStatues`. Sin datos el podio queda vacío.

### Bailar en la plaza

Botón **💃 Bailar** encima de la barra de la plaza (`lobbyUI.dance`). Cada
toque pone el siguiente de los tres bailes de Roblox en el Animator del
avatar propio (se replica a los demás); el cuarto toque lo para, y caminar
también. Va a la derecha porque abajo a la izquierda está el joystick del
móvil.

### Compartir niveles por código

En la pestaña Editor cada nivel tiene el botón **Código**: el servidor
(`EditorShare`) guarda una foto del nivel tal como está guardado en
`MixingLine_Shared_v1` (`C_<código>` → `{data, owner, id}`, y `S_<id>` →
código, para que el mismo nivel tenga siempre el mismo código; pedirlo de
nuevo pone la foto al día). Los códigos (`ShareCode.luau`) son 6 letras y
números sin los que se confunden (0/O, 1/I/L). Arriba de la lista, la
casilla **Abrir código** (`EditorImport`) busca el código y crea una
**copia nueva** para quien lo abre, por el mismo camino que un guardado
normal (`saveFor`: permisos, topes de `EditorAccess`, filtro de textos,
autor = quien la abre); el nombre lleva "(de <autor>)". El original nunca
se toca. Hay 6 s de espera entre pedidos por cuenta. Prueba en
`Tests/ShareCode.spec.luau`.

### Tabla del desafío diario

Cada corrida que cumple el desafío de hoy da puntos (`Daily.score`:
diamantes ×10, coronas ×30 y hasta 100 por precisión, con el error medio de
los giros de `checkRun`). `ProgressService` guarda el mejor de cada jugador
en el OrderedDataStore `MixingLine_Daily_v1` con el día UTC como ámbito (una
tabla nueva cada día, sin borrar nada) y en `_daily.best/bestDay`.
`GetDaily` devuelve el top 5 (releído como mucho cada 30 s, nombres en
caché) y `myBest`; el panel del desafío los muestra.

### Estadísticas en Perfil

Debajo del nombre, 8 cuadritos en dos columnas (`home.profileNumbers`,
`home.renderNumbers`): partidas, completadas, caídas, coronas, notas
ganadas, logros, racha del cofre y puntos de fama. Salen de
`Achievements.stats` sobre el progreso; al abrir Perfil se pide
`GetProgress` para tenerlas al día y se repinta.

### Mando y teclado en la plaza

En la plaza, **X** del mando abre Jugar y **Y** (o la tecla **B**) hace
bailar (`lobbyUI.dance.next`). Start no se usa: Roblox lo reserva para su
menú.

## El primer nivel y la pantalla de niveles (04-05/11/2026)

El dueño pidió (04/11) rehacer **toda la pantalla de niveles** y **borrar los
niveles que había** (Tutorial y Ciudad de Neón) para hacer **el primer nivel
del juego**, "profesional, completo, no un prototipo", con lo aprendido del
informe de Grok (`Informes de GROK/` en la raíz: cómo se hacen los niveles
del género, no copiar nombres, música ni niveles).

### Primera Luz

`Levels/PrimeraLuz.luau` son DATOS (piezas); lo arma el cuaderno
`tools/levels/PrimeraLuz.luau` (`lune run tools/levels/PrimeraLuz`, unos 5
minutos), que explica cada número. Canción "Early Morning Uplift" (KPM,
cortesía de APM Music, gratis en Roblox; 105 BPM medidos en Studio sin
Probar). Cinco secciones que cambian con la música: noche en el bosque de
faroles → el lago al alba (muelle de tablas, farolillos que despegan) → la
cascada (dos caídas) → los campos dorados → el huerto, y la puerta de la
meta. 86 toques en 1:55, 10 diamantes, 3 coronas, un corazón, textos que
enseñan a jugar, % pintados en el camino.

**Segunda vuelta (05/11)**, tras jugarla el dueño ("entorno ultra simple y
repetitivo, parece un sector de prueba; la gravedad demasiado fuerte; la
velocidad hiper lenta") y con un **video del original** que mandó (se vio
cuadro a cuadro con un servidor local y el navegador del panel). Lo que se
aprendió del video y se aplicó:

- El camino es una **franja estrecha y elevada** (8 studs, antes 12) **sin
  paredes**: se ven sus cantos, y caerse es salirse.
- El suelo **no es un plano**: el cuaderno esculpe **terrazas** en celdas de
  8 studs alrededor del camino (colinas de bosque y cañones con agua de
  noche, lecho y agua del lago al alba, rocas en la caída, bancales en los
  campos, prado con **mesetas** de piedra caliza en el huerto); más allá, el
  valle 24 studs más abajo. Pegado al camino siempre es llano; lo que
  taparía la cámara no sube.
- El camino **se forma** delante de ti de un modo distinto en cada sección
  (sube del suelo, cae del cielo, cae desde muy alto, llega de los lados).
- **Cámara más alta y empinada** (claves de cámara del nivel).
- **Velocidad**: 14 studs por golpe en este nivel (24,5 studs/s; antes 8 =
  14 studs/s); por defecto en niveles nuevos, 12 (`LevelData.new` y
  `sanitize`, editor). **Gravedad**: `Run.GRAVITY` 60 (antes 120).
- El cuaderno lo comprueba con el juez: se completa con la solución,
  tocando ±0,05 y ±0,1 s, y con 8 "jugadores" que tocan en cada esquina con
  ±0,1 s de error.

### La pantalla de niveles (`LevelSelect.luau`)

Módulo aparte (LineClient está en el tope de locales) que no sabe nada del
juego: LineClient le pasa lo que necesita (`ctx`: lista, elegido, progreso,
récord, autor, mundo, tema, jugar). Lienzo de 1200×600 que se escala (móvil
y PC). A la izquierda, la **maqueta 3D** del nivel girando sobre una isla
con peana de nogal y latón, flechas y la tira de niveles (con
"Próximamente"); a la derecha, la ficha: "NIVEL 1 · mundo", nombre en
Merriweather, frase del nivel, dificultad en estrellas, duración, BPM, tu
mejor marca con barra, diamantes y coronas, récord con la cara de quien lo
tiene, créditos de la música, JUGAR (latón), Guía y Línea. ← → cambian de
nivel, Enter / A juega. En LineClient, `home.levelSelect` sustituye a la
pestaña vieja (`home.playButton`, `guideButton`, `lineButton`, `diorama`,
`refreshStage`, `fitLevelsCanvas`, `buildDiorama` apuntan al módulo;
`home.onPlay` y `home.inMenu` los usa la pantalla). El fondo del menú ya no
lleva manchas pastel ni notas: luces muy tenues sobre el color del nivel
oscurecido.

Datos nuevos del nivel que usa la pantalla: `order`, `subtitle`, `credits`,
`difficulty`, `world`, `cover` (centro y radio de la maqueta). Atributos
nuevos de pieza: `Label` (texto pintado encima, para los %) y en las claves
de cielo `Clock` (hora del día). Partículas nuevas: `fireflies`, `embers`,
`pollen`, `celebration`.

### Entrar, jugar y acabar, como en el original (`PlayScreens.luau`, 05/11/2026)

El dueño: "cuando entras a un nivel, que sea como en el original, con esa
interfaz" y "hay exceso de información". Visto en su video:

- **Al entrar** (`state == "ready"`): el nivel a pantalla completa con la
  línea en la salida; abajo, dos botones finos de contorno, **Guía** y
  **Línea**, un "toca para jugar" que respira y **←** para volver
  (`hud.intro`). Tocar en cualquier otro sitio empieza: los botones se
  encogen hacia la izquierda y se van, y la canción arranca **sin cuenta
  atrás** (`startRun` ya no rearma el escenario si viene de la entrada; la
  cuenta queda solo para Continuar desde un checkpoint).
- **Jugando**: nada en pantalla (`hud.frame` oculto: ni nombre, ni %, ni
  gemas, ni milisegundos; sin barra), solo una pausa de contorno. Los
  textos del nivel son letra fina sobre el mundo, sin pastilla, y Primera
  Luz solo tiene tres.
- **Al acabar**: el mundo oscurecido, cómo acabó en pequeño, el nombre,
  las tres coronas, el porcentaje con su barra marcada cada 10 %, los
  diamantes "4 / 10", el detalle, y botones cuadrados de contorno
  (Continuar con filo de latón, Reintentar, Editor, Menú). Un toque suelto
  ya no reinicia: se decide con los botones. **Reintentar** (y Reintentar
  de la pausa) vuelve a la entrada (`hud.toReady`).

En Primera Luz, el muelle del lago ya no cae del cielo: **sale del agua**
(forma "float"), y la caída de las terrazas sube de abajo. Y hay vida
como en el original: **rebaños de ovejas** que cruzan los llanos mientras
pasas y un **ave** que vuela junto a la línea.

### El terreno es el suelo, y el constructor de niveles (05/11/2026)

El dueño: "hazlo, es lo mejor" (rehacer el nivel con el terreno como
suelo, como el original) y "prográmate algo que tenga memoria para futuros
niveles y lo vayas perfeccionando; así cada nivel no es empezar de 0".

- **El terreno es el suelo.** El camino ya no son losas: cada tramo es una
  franja más del terreno (césped arriba, `Floor`; tierra a los lados,
  `Solid`) y lo dibuja la **estela** de la línea. Las celdas del terreno
  son pisables por arriba y sólidas por los lados: salirse es caer a la
  terraza de abajo o chocar con la de arriba; el agua (lago, arroyos) es
  sólida y mata. El valle queda 70 studs más abajo (más hondo que donde el
  juez da la caída por perdida, para no "atravesarlo"). Run ya tiene un
  índice espacial: miles de suelos no lo frenan. Solo el muelle del lago
  es de tablas.
- **El constructor de niveles**, con memoria:
  - `tools/lib/LevelKit.luau`, el KIT: lo que repiten todos los niveles
    (ritmo y toques, trazo con Run, caídas, tramos, cámara y `viewClear`,
    piezas y azar con semilla, camino que se forma, terreno esculpido por
    perfiles `hills/rocks/lake/fields/meadow`, marcadores, comprobación
    con el juez y tolerancia, % pintados, escribir el nivel).
  - `tools/lib/LevelProps.luau`, el CATÁLOGO de decorado reutilizable.
  - `tools/levels/MANUAL.md`, el MANUAL: lo que pide el dueño, principios
    (informe de Grok + video del original), paso a paso, esqueleto, cómo
    mirar en Studio sin Play y la BITÁCORA de cada nivel con lo que dijo
    el dueño.
  - `.claude/skills/hacer-nivel` (raíz), la instrucción que carga Claude
    cuando se pide un nivel: leer el manual, usar el kit, y al acabar
    apuntar lo aprendido.
  - `tools/levels/PrimeraLuz.luau` queda como ejemplo: solo lo propio del
    nivel (1.770 líneas → 740).
- Junto al camino el terreno va hundido y **oliva** (el camino, verde
  claro), o no se ve por dónde sigue. El césped es de 1,8 studs: la tierra
  sólida debe quedar a más de `Run.REACH` (1,5) bajo los pies.
- `World.forRun` con miles de suelos tarda ~1 s: LineClient lo guarda por
  nivel (`play.worldOf`) y ProgressService también (`judgeWorlds`, solo
  los niveles del juego; los borradores del editor se arman cada vez).

### El arte nuevo de los niveles (05/11/2026)

El dueño: "en gameplay es aburrido y estéticamente horrible; mira las
capturas en su totalidad", y "su uso de colores vivos y bien contrastados…
los colores pastel o suaves… no hay tanto caos visual; la ambientación es lo
que debes investigar". Se vieron las 75 hojas de capturas del informe de
Grok, se hizo una escena de muestra en Studio hasta dar con el tono y se
llevó al juego (detalle y reglas en `tools/levels/MANUAL.md`, "La dirección
de arte"):

- **Juego**: atributo `Backdrop` (LevelData) — Stage pinta esas piezas del
  color del cielo de cada momento (`stage.backdrops` en `Stage.sky`).
  `Theme.apply`: `plainSky` (cielo claro de Roblox en los niveles; el lobby
  recupera sus texturas), `latitude` y `envDiffuse` (sol de lado). El tema
  `alba` con los valores nuevos.
- **Kit v2**: `L.mesas()` (una meseta por tramo), camino crema
  (`route.style = "path"`), `L.terrace` / `L.terraceFits`, `L.block`,
  `L.backdrop()` (plano y pasillo de paredes), `L.groundTop` sobre mesetas
  y terrazas. Catálogo: `facetTree`, `facetPine`, `facetRock`, `arch`,
  `farMesas`, `lamp`.
- **Primera Luz** rehecha con cinco paletas (lavanda, rosa, melocotón,
  dorado, menta), el decorado en terrazas y en grupos, un momento por
  sección; de 8.700 piezas a 2.350.

### Más juego y formas de verdad (05/11/2026, noche)

El dueño: "el estilo ha mejorado, nos falta mucho pero vamos por buen camino;
revisa el archivo miles de veces si es necesario… si tienes que meter
mecánicas al editor lo haces, o nuevos bloques; innova".

- **Juego** (reglas del informe, sección 12): el kit admite `spec.speeds`
  (cambios de velocidad por golpe, marcadores `SpeedWhen`), `spec.jumps`
  (IMPULSOS que se ven, con un HUECO de verdad bajo el vuelo; el kit
  comprueba que ningún toque caiga en el aire) y `spec.bridges` (puentes de
  tablas sin meseta debajo). Primera Luz: curva de tensión (intro de 20,
  clímax de 12 y un puente, coda de 20), 16 studs por golpe en el segundo
  acto, cuatro saltos en las respiraciones entre frases, coronas al
  25/60/92 %, el camino acaba de formarse ~2 s antes (Area 80).
- **Formas** (comparando con The Spring, Spring Lullaby, The Memory…): el
  módulo compartido `Shapes.luau` describe una sola vez el pino de conos
  (pirámides de `CornerWedge`), el árbol de copa-gema con fruta, la roca
  facetada, el pico nevado, matas, flores y el arco. Lo usan el kit de
  niveles (Lune) y el EDITOR: categoría nueva **Valle** (con la meseta que
  se pisa y el panel de Fondo). Prueba: `Tests/Shapes.spec.luau`.
- **Cielo**: los niveles usan una textura BLANCA en el cielo
  (`Config.plainSkyTexture`, subida el 05/11) y la Atmosphere con
  `atmosOffset` 0,2: el cielo entero toma el color de cada momento (con el
  cielo azul la bruma salía verdosa). Densidad 0,3.
- Ojo en Studio: la captura de pantalla del MCP muestra el estado ANTERIOR;
  capturar dos veces tras cada cambio.
- Retoques de la 2ª ronda en Studio: impulso blanco con flecha coral (el
  amarillo no se veía), sin mesetas lejanas de caja (solo picos), lila más
  suave, coda de fiesta (arriates de flores y faroles que laten), la
  primera clave de cielo antes del 0 (la entrada ya se ve lavanda) y el
  tema `alba` con fondo lavanda. La meseta del editor, sin colisión (como
  todas las piezas del catálogo).
- Nota: `LobbyFauna` a veces falla en la tanda completa ("leona persiguió a
  alguien": depende del azar) y pasa sola; no viene de estos cambios.

### Ruta de Ámbar, el segundo nivel (05/11/2026, noche)

`Levels/RutaDeAmbar.luau` (datos; lo arma `tools/levels/RutaDeAmbar.luau`,
el primer nivel hecho entero con el kit). Mundo `desierto`, orden 2,
dificultad 2, tema `ambar` (Config: el desierto con el arte nuevo y la
línea turquesa). "Arabian Night Caravan" (Creator Store 95869931651984),
113,35 BPM, primer golpe 0,518 s, medida en Studio sin Probar con un
AudioPlayer sin altavoces cableado a un AudioAnalyzer (flujo espectral 60
veces por segundo, autocorrelación, peine; el empate entre 113,20 y 113,36
se resolvió mirando la energía en los golpes por cuartos de canción).
Siete secciones con su paleta; la idea del nivel, GIRA Y SALTA (10 saltos
en el clímax); dos caídas; un puente; velocidad 14 → 16 → 12 → 15 → 16 →
14. Formas nuevas en `Shapes` (cactus, palmera, duna, obelisco, columna,
camello) y la categoría **Dunas** del editor; `Props.shape` y
`Props.caravans` en el catálogo. El kit: el jugador simulado adelanta una
copia de la línea para saber cuándo llega a cada esquina, y si una
comprobación falla dice qué hay alrededor y qué toques hubo.
- **Se desmorona** (kit, 05/11): `sec.crumble` y `bridge.crumble`: las
  losas, los pilares (mesetas) y los impulsos no se forman: ya están, y se
  CAEN (Anim "drop" a su segundo) justo después de que la línea pase. El
  juez no cambia (la línea ya pasó). En Ruta de Ámbar, los pilares del
  clímax y el puente de las ruinas; en Primera Luz, el puente.

### Senda de Escarcha, el tercer nivel: CAMBIA DE RUMBO (05-06/11/2026)

`Levels/SendaDeEscarcha.luau` (datos; lo arma
`tools/levels/SendaDeEscarcha.luau`). Mundo `nieve`, orden 3, dificultad
3, tema `escarcha` (Config: la nieve con el arte nuevo, cielo lila de hielo
y la línea frambuesa). "Glitter Pulse Parade" (Creator Store
89782618179034), 99,98 BPM, primer golpe 0,010 s, 116 s: se midieron diez
canciones de invierno y era la de pulso más firme (las de piano lento no
tenían golpe para tocar).

- **La mecánica, cambios de rumbo** (kit, `spec.uturns`): en esos toques
  la línea gira al MISMO lado que en el anterior, así que el zigzag gira
  90° (y la cámara con él); dos seguidos iguales, una HERRADURA. En el
  nivel son cajas `TurnHere` en cada esquina (tocar dentro gira al lado
  bueno), que ya entendían el juez, el juego y el editor. En el nivel: uno
  en el bosque, otro al revés en el lago, la herradura (dos y la salida) y
  uno en la cumbre.
- **La cámara gira despacio** con el rumbo (LineClient, `play.look`,
  ~0,6 s; antes saltaba de golpe al cambiar la diagonal).
- El kit con rumbo: `L.headAt`/`L.sideAt`/`L.sideNear` (el decorado de
  "a los lados" sigue al rumbo), `L.farFromRoad`, el fondo por tramos, la
  cámara simulada girada, y comprueba que el camino no pase cerca de sí
  mismo. Sin caídas en niveles con rumbos. Primera Luz y Ruta de Ámbar
  salen idénticos.
- Formas de nieve en `Shapes` (abeto nevado, cristales, roca nevada,
  montículo, cabaña, farol, ciervo) y la categoría **Nieve** del editor;
  las formas pueden llevar material (`m = "Neon"` en ventanas y faroles).
- Herramientas: `tools/levels/tempo/` (medir el tempo en Studio sin
  Probar, paso a paso) y `tools/levels/studio/vista_previa.luau` (mirar un
  nivel por capturas).

### Niveles de cine: lo que pidió el dueño tras jugar los tres (06/11/2026)

El dueño, tras jugar Primera Luz, Ruta de Ámbar y Senda de Escarcha: "me
encanta el avance", y ocho cosas (más una):

1. **Nunca lenta.** El kit exige 28 studs/s o más en todo momento
   (`L.MIN_SPEED`, falla si un tramo va más lento). Primera Luz 28 → 31,5;
   Ruta de Ámbar 28,3 → 32,1 (el oasis iba a 22,7); Senda de Escarcha
   28,3 → 31,7.
2. **Los % y las coronas, como en el original.** Los % se pintan GRANDES
   en el decorado (`L.percentLabels`): en una terraza cercana, en su cara
   de arriba o en la cara que mira a la cámara, con letra fina del color de
   la superficie más oscuro (`LevelData.paintLabel` con `LabelColor` y
   `LabelFace`). Cada corona deja un **sello**: la corona de los iconos
   dibujada, apagada, en una terraza cerca (`L.crownEmblem`, atributo
   `Emblem` = dónde está su corona); al cogerla, una bola de luz dorada vuela
   de la corona al sello, lo enciende y levanta un destello
   (`LineFx.lightEmblem`; al continuar desde un checkpoint, las que ya se
   tenían salen encendidas).
3. **De cine y con vida.** Lo que llevan las terrazas (árboles, cabañas,
   rocas, cristales) SUBE al acercarse la línea (`L.ambientAnim =
   L.RISE_NEAR`); los picos, montañas y mesetas lejanas salen de la bruma
   (`Props.MOUNTAIN_RISE`, Area 460); en las partes con energía, la mitad
   de las terrazas LATEN con el golpe (árboles con ritmo); y sucesos por
   nivel: globos que suben con el sol en Primera Luz, arcos de roca en el
   cañón de Ruta de Ámbar, un faro, icebergs que salen del agua y fogatas
   en Senda de Escarcha.
4. **La música**: le encanta la de Ruta de Ámbar ("movida y genial, sirve
   para niveles difíciles"). Apuntado en el manual para elegir las próximas.
5. **El final: un gran túnel.** La meta es la boca de una montaña
   (`L.tunnel`: paredes, techo, marco del color de la línea, luces que
   laten dentro y una cumbre encima; todo sube al acercarse). Al ganar, la
   línea NO se para: sigue recta por el túnel (`play.outro` en LineClient),
   la cámara la acompaña hasta la boca y la ve irse; la tarjeta sale a los
   2,6 s (`Config.winHoldSeconds`).
6. **Caer con suavidad y con polvo.** `Run.GRAVITY` de 60 a 45. Al aterrizar,
   un anillo que se abre a ras del suelo y bolitas de polvo (más en un vuelo
   largo) (`LineFx.land`); en el aire, el cubo rueda hacia delante.
7. **Sin textos de guía** en los niveles ("todo es intuitivo visualmente").
8. **La salida en una plataforma**: la línea espera ARRIBA sobre una
   plataforma con un poste; el primer toque la baja hasta la salida (con un
   pequeño rebote y polvo), el segundo empieza; al empezar se hunde y se va
   (`LineFx.platform`, `hud.raisePlatform`). Al continuar desde un
   checkpoint no hay plataforma.
9. **El catálogo Decor en los niveles**: `Kit.decor(id, opts)` arma
   cualquiera de los 106 diseños del editor en Lune y los pasa a piezas de
   nivel; `Props.decor(id, p, opts)` los apoya en el suelo.

Ojo: la gravedad nueva cambia el juez para todos los niveles. Los tres del
juego se regeneraron y comprobaron; los niveles del editor ya verificados
con la gravedad de antes podrían tener que verificarse otra vez.

### Segunda vuelta de cine y las herramientas del dueño (06/11/2026, noche)

Tras jugarlo, el dueño ("vamos bien") pidió cinco cosas:

1. **El final, rehecho**: la montaña de bloques "horrible" fuera. `L.tunnel`
   v2: la senda pasa por una hilera de 15 ARCOS octogonales (pilares,
   chaflanes, dintel) que se levantan uno tras otro al acercarse, los
   primeros más grandes, con filo de luz del color de la línea en uno de
   cada dos y luces en el suelo que laten; al fondo, una luz blanca por la
   que la línea se va (sigue sola, `play.outro`).
2. **No ver a kilómetros, y no gastar en lo que no se ve**:
   - cámara más empinada (`L.steep`, 44° en los niveles; `Config.cameraOffset`
     (-20, 40, -20) y lookAhead 18 para los demás): sin horizonte;
   - bruma cerca (fogStart 90, fogEnd 400) en los temas de nivel;
   - `Stage.cull`: cada 0,2 s, lo que está a más de 340 studs delante o 110
     detrás sale del mundo (a una carpeta fuera de él) y `Stage.update` no
     lo anima. El fondo (Backdrop) se queda.
   - **Más difícil y sin repetir**: los toques de los tres niveles rehechos
     (frases distintas cada 8 golpes, contratiempos de medio golpe,
     ráfagas, tres giros y un salto en los clímax; el oasis de Ruta de Ámbar
     ya no es un toque por compás).
3. **Sin sonidos al recoger y al morir** (`sfx.collect/crash/fall` en nil).
   **Diamantes nuevos**: gemas talladas (corona clara de Neon y pabellón
   alto, corazón de luz y un PointLight; `PathBuilder.gemModel`).
   **Coronas nuevas**: aro de ocho caras con filo de luz, cinco puntas con
   perla, joya delante y brillo dentro; giran y flotan.
4. **El inicio**:
   - el nivel ya está formado alrededor de la salida antes de empezar
     (`Stage.update` también en "ready");
   - la plataforma v2 (`LineFx.platform`): un pedestal octogonal con aro de
     luz que respira, columna escalonada que se pierde abajo y cuatro luces
     que giran; flota mientras espera; baja en 1,5 s con suavidad (las luces
     se enroscan) y al empezar se hunde;
   - Guía y Línea, abajo a la derecha (en el centro tapaban la línea);
   - **Línea** ya no abre la tienda: `LinePicker` enseña lo que TIENES en
     cuatro pestañas (Línea, Estela, Adorno, Personaje) y al tocar uno se
     pone y la línea de la plataforma cambia delante (`home.restyleLine`).
5. **Las herramientas del dueño** (solo él las ve; el servidor lo comprueba,
   `OwnerService.server.luau`):
   - **Mapear** (`MapTool.luau`): elegir canción (las sugeridas,
     `Config.mapperSongs`, o cualquier id), nombre y velocidad; suena y la
     línea va por un suelo plano sin fin; cada toque es un giro (se resta
     su calibración); J/C/M (o los botones) marcan salto, caída y momento.
     Al terminar se guarda en el DataStore `MixingLine_Mapeos_v1` (remotos
     `MapSave`, `MapList`) y se enseña el texto por si hay que copiarlo.
     Claude lo lee con `tools/levels/studio/leer_mapeo.luau` y hace el nivel
     con `Kit.loadMap` / `Kit.tapsFromSeconds` (ver el MANUAL).
   - **Dueño** (`OwnerPanel.luau`): volar (hacia donde mira la cámara;
     Espacio sube, Shift/Q baja, o ▲ ▼), rápido (×3) y la lista de jugadores
     con "Sacar" (dos toques; remoto `AdminKick`).

### Tercera vuelta: selector, final y encuadre (06/11/2026, noche)

- **El selector de líneas no salía en el celular**: `LinePicker` ponía
  `AutoButtonColor` a un TextLabel (solo existe en botones) y el panel
  entero fallaba al construirse. Arreglado, y con prueba nueva
  (`Tests/LinePicker.spec.luau`: se abre con tus líneas y se cierra).
- **Los arcos del final atravesaban el suelo**: ahora CRECEN en su sitio
  (Anim "grow", por tiempo, uno tras otro antes de que llegue la línea), no
  suben de abajo; y mientras la línea se va por el túnel, el escenario y lo
  que se esconde (`Stage.cull`) se quedan como en la meta (antes lo de
  alrededor se deshacía hacia abajo a la vista de la cámara).
- **Ver menos de lo que viene** (mirando los fotogramas del archivo: The
  Spring, The Autumn, The Mountains): en el original la CABEZA va en el
  centro de la pantalla y lo que viene ocupa solo la mitad de arriba.
  `L.frameKey` recoloca cada clave de cámara de los niveles: mira a la
  cabeza (lookAhead 4) y el borde de arriba toca el suelo a 75 studs por
  delante (~2,5 s); `Config.cameraOffset` (-17, 34, -17) y lookAhead 4 para
  los demás. Y las MESETAS bajo el camino se forman al acercarse (antes
  estaban hechas de lejos y delataban por dónde iba).
- **El primer mapeo del dueño** ("prueba 1", "Powerful Engine"): 444 giros y
  35 marcas en 1:55; guardado en `tools/levels/mapeos/prueba_1.json`.

### La Fragua, el cuarto nivel: el primer mapeo del dueño (06/11/2026)

`Levels/LaFragua.luau` (datos; lo arma `tools/levels/LaFragua.luau`). Los
444 giros son los del mapeo "prueba 1" del dueño (MapTool), tal cual.
"Powerful Engine" (APM, 9042020196), 130 BPM, primer golpe 0,325 s. Mundo
`primavera` (montañas), orden 4, dificultad 4, tema `fragua` (Config: el
volcán pastel, del ocaso a la noche, lava coral y la línea turquesa).
Cinco secciones (brasas, erupción, río de lava, géiseres, cumbre); de sus
marcas: 11 saltos y un gran salto, 3 caídas (una en cascada en su silencio
de los 42 s, con el volcán que revienta al fondo), géiseres de luz y
columnas de luz al final; el túnel de arcos. Donde va rápido, mesetas de 16
de ancho: se completa con 8 jugadores simulados con ±0,1 s de error en cada
toque (no es "al fotograma").

### El estudio de caminos, la "tesis" (05/11/2026)

`tools/levels/ESTUDIO_CAMINOS.md`. El dueño: "siempre el camino de la línea
es lo mismo de siempre". Salió de revisar las ~800 imágenes del archivo de
Grok (fotogramas, wiki, marcadores y miniaturas) y las 65 fichas del
informe. Contiene:
- **44 tipos de camino en 9 familias**:
  - terreno;
  - estructuras elevadas;
  - pasos sueltos;
  - puentes;
  - verticales;
  - luz;
  - escala gigante;
  - engaños y ramas;
  - cambios de vista.

  Cada tipo con su receta en el kit, lo que ya existe y lo que falta.
- **Las reglas para que el juez y lo que se ve coincidan**, y la de las
  caras que parpadean.
- **La dificultad por tipo**, con la ventana de cada ancho a cada
  velocidad.
- **Triggers y mecánicas**: pilar que aplasta, péndulo, camino que se
  forma al ritmo, booster, apagón.
- **Fondos, color 60-30-10 con paletas por tema, y temáticas**.
- **Las rutas opcionales con diamantes**: el ROMBO, probado con `Run`.
  Dos zigzags entre las mismas esquinas llegan en el mismo segundo.
- **El tutorial de 14 pasos** y la hoja de ruta del kit.

Al comprobar las recetas con `Run` salió algo que no sabíamos: **andando,
la línea no sube ni baja escalones** (solo cambia de altura al aterrizar).
Los desniveles van con caídas o impulsos; la escalera "a saltitos" (rise
1,6) funciona. Está enlazado desde el MANUAL y la skill `hacer-nivel`.
No cambia el juego (solo documentos).

### Los estilos de camino nuevos y los desvíos en rombo, en el kit (05/11/2026)

Lo primero del estudio de caminos, ya construido en `tools/lib/LevelKit.luau`
(recetas en `tools/levels/ESTUDIO_CAMINOS.md`):
- **Seis estilos de camino nuevos** (`route.style`):
  - `rails`: vías con traviesas a cada medio golpe;
  - `racing`: pista con pianos;
  - `stones`: losas sueltas sobre el vacío;
  - `walkway`: pasarela con torres en cada giro;
  - `trench`: surco entre muros;
  - `keys`: teclas de piano que se hunden al pasar.

  Además, `none`, que deja solo la meseta.
- **Tres estilos de meseta** (`mesa.style`): `pillars` (la espina de
  pilares), `island` (islas flotantes) y `wall` (muralla con almenas).
- **Los desvíos en rombo** (`spec.branches`): rutas opcionales más
  estrechas y con toques más densos, con su diamante, que vuelven al
  camino en el mismo segundo. El kit comprueba:
  - que cierran;
  - que no pisan ni rozan el camino;
  - que se completan y cogen lo suyo;
  - que perdonan ±0,1 s con los 8 jugadores simulados.

  El servidor ya acepta cualquier corrida que llegue a la meta, así que no
  hubo que tocarlo.

La regla de todos: lo que se pisa son cajas sin girar, y lo que se ve es
igual o más pequeño. Lo de los bordes va solo en el tramo recto; en la
esquina, una placa, una torre o un muro.

Lo prueba `tools/levels/Muestrario.luau`, que escribe en
`tools/levels/muestrario/` (ignorado por git). No es un nivel del juego.
Se miró en Studio, copiado un rato en Levels y luego borrado. Los niveles
de antes salen idénticos con el kit nuevo (La Fragua, rehecha, byte a
byte). Aún no lo usa ningún nivel del juego.

### Ruta de Ámbar, con caminos de verdad distintos (05/11/2026)

El dueño eligió "mejora Ruta de Ámbar" para estrenar los estilos nuevos. Lo
cambia su cuaderno (`tools/levels/RutaDeAmbar.luau`, "CADA SECCIÓN CON SU
TIPO DE CAMINO"):
- **El cañón es un desfiladero** (`trench`): la senda va entre muros de
  roca, más bajos del lado de la cámara. Las piedras que caen al ritmo van
  ahora encima de los muros, medio golpe después de cada esquina.
- **El oasis tiene un desvío de pasaderas** (`spec.branches`). Del toque
  108 al 118 se puede ir por fuera, por losas sueltas de 6 sobre el vacío
  y tocando a cada golpe. El desvío vuelve a la senda en el mismo segundo.
  Uno de los 10 diamantes solo está ahí. El oasis pasa a 14 de ancho.
- **Las ruinas van por lo alto de una muralla** (`wall`), con almenas.
  Donde se apoyan los arcos, se quitan.
- **Los pilares son una espina de pilares** (`pillars`, sin camino crema):
  cada pilar sube por su lado y se cae al dejarlo.

**Fallo viejo arreglado en el kit**: donde un salto corta un tramo, su
dirección salía torcida una millonésima y el kit la tomaba por el otro eje,
así que el suelo del aterrizaje salía de ancho cero. Con la espina de
pilares, los jugadores simulados caían tras cada salto. Ahora cada tramo va
derecho en su eje: en Ruta de Ámbar eran 8 tramos, en Primera Luz 2, en
Senda de Escarcha 1 y en La Fragua ninguno (sale igual). Los cuatro se
rehicieron y pasan el juez.

El rombo admite ahora 3 pasos del juez de diferencia al cerrar: con 113,35
BPM, las dos rutas redondean distinto los toques (0,24 studs).

Visto en Studio con capturas: el desfiladero, el desvío (las losas iban del
color de la arena y no se veían: ahora son de terracota), la muralla y los
pilares.

El nivel guarda también la solución del desvío (`branchSolutions`). La
prueba de los niveles (`Tests/World.spec.luau`) comprueba que llega a la
meta y que, entre la senda y el desvío, se cogen los 10 diamantes. En el
kit, una meseta sin camino crema (`route.style = "none"`) va a la altura
del camino, para que la línea no flote ni se hunda.

### Modelos de verdad en los niveles (11/11/2026)

El dueño, tras ver Ruta de Ámbar con los caminos nuevos: "seguimos teniendo
un nivel 0 innovador, aburrido, nada que valga". Autorizó usar el generador
de modelos 3D con IA de Roblox Studio. Lo que hay ahora:
- **17 modelos del desierto**, hechos con `generate_mesh` (MCP de Studio):
  - grandes: faro, templo, zorro guardián, observatorio, barco, globo,
    campamento, palmeras, camello;
  - pequeños: puesto, vasijas, pozo, farol, cactus, ruina, banderín, carga.

  Viven en `ReplicatedStorage.Prefabs` **dentro del place** (no en git).
  Sus ids de malla y textura y sus tamaños están en
  `tools/levels/modelos/modelos.json`, para poder rehacerlos.
- **El juego ya sabía poner prefabs** (`t = "prefab"` en `LevelData`).
  Ahora admiten escala (`sc`, con `Model:ScaleTo`).
- **El kit**: `L.prefab(nombre, pos, { yaw, scale, a })`. Es decorado: el
  juez no lo ve.
- **Ruta de Ámbar los estrena** (su cuaderno, "LOS PROTAGONISTAS" y "EL
  BORDE VIVO"):
  - 18 protagonistas, cada uno en su pedestal o en el aire, que surgen al
    acercarse. Los globos se mecen y los barcos cruzan el abismo;
  - 19 balcones pegados a la senda con un modelo pequeño de cada escena.

  Ninguno se pone donde tape la línea a la cámara.
- **El sello de corona va más adelante que su corona** (donde la línea
  estará 1,6 s después), para que se vea encenderse. Cambia en los cuatro
  niveles.
- **El cubo ya no gira en el aire** (`LineClient`).
- `QUICK=1 lune run tools/levels/RutaDeAmbar` arma el nivel sin la
  comprobación del margen, para mirarlo deprisa. Lo que se guarda en git
  se arma siempre entero.

Visto en Studio con capturas: los modelos se integran bien con la luz y los
colores. Pero el conjunto sigue dominado por mesetas lisas: falta rehacer
el propio suelo de la senda y la cámara (lo pidió el dueño).

### Ruta de Ámbar: el suelo con relieve y los modelos cerca (11/11/2026, 2ª tanda)

El dueño: "no olvides mejorar el mismo terreno de camino de la línea,
cámara y demás; no quiero nada mediocre". Y: "no superponer objetos en
otros".
- **Estratos en los acantilados** (`mesa.strata`, y `L.terraceStrata` para
  las terrazas): repisas de roca que sobresalen a cuatro alturas, de tonos
  hermanos. Las paredes lisas de 70 studs eran lo que más se veía.
- **La senda con losas y borde** (`route.trim`): dos tonos casi iguales
  alternos y un borde más oscuro a cada lado.
- **Los modelos grandes, cerca** (a ~9 studs de la senda, no a 60: con la
  cámara del juego lo lejano no sale en pantalla). Si a esa distancia
  taparía la línea, va hundido en el abismo y solo asoma lo de arriba.
- **Los balcones no se ponen sobre una terraza** (`onTerrace`). Quedan 15.

Las tres opciones son del kit pero solo las usa Ruta de Ámbar. Visto en
Studio con capturas (alba, cañón, caravana, ruinas). La cámara no se ha
tocado todavía.

### La línea sube y baja escalones (11/11/2026)

El dueño, tras estudiar The Winter (ESTUDIO_CAMINOS.md §14): la senda tiene
que "subir y bajar". Hasta hoy la línea solo cambiaba de altura al
aterrizar: un escalón de 1,2 la estrellaba y uno más bajo la dejaba
flotando. Lo aprobó él ("Sí, que suba").
- **`Run.step`**: andando, la línea pasa a la altura del suelo que pisa si
  está a su alcance (`Run.REACH`, 1,5) y la diferencia es de `Run.STEP_MIN`
  (0,2) o más. Deja una marca `"step"` en su trazo. Más alto que el
  alcance sigue siendo una pared; más bajo, una caída. Es la misma
  simulación para el juego, el editor y el servidor.
- **`LineClient` y el editor (`Playtest`)**: con la marca `"step"`, la
  estela sigue a la altura nueva.
- **El kit**: `spec.steps = { { b0, b1, rise, every } }`: una rampa de
  escalones entre dos golpes (rise 1,2; negativo, baja). Se puede tocar en
  mitad de la rampa.
- **Pruebas**: 5 nuevas en `Run.spec` (sube, baja, pared, caída, casi a
  ras). El muestrario sube 7 escalones y baja 5 en su muralla.

Efecto en los niveles de antes: si la línea se sale de la senda crema a la
pradera de la meseta (0,3 más baja), ahora baja esos 0,3 en vez de flotar.
Sus soluciones siguen llegando a la meta (lo comprueba `World.spec`).

### Ruta de Ámbar, rehecha con lo de The Winter (11/11/2026)

El dueño: los modelos "a lo loco o sin sentido" no hacen nada; el nivel
tiene que variar y tener transiciones (su ejemplo, The Winter; estudiado en
`ESTUDIO_CAMINOS.md` §14). Ahora es UNA travesía del alba a la noche con
ocho terrenos, un vocabulario (el bloque de arenisca: en fila, en pilar, en
rejilla), lleno y vacío alternados y un solo cambio grande de color:
1. **Alba**: la senda entre dos filas de bloques que salen al golpe (son
   sólidos). Cámara cerca. El campamento y un globo.
2. **Campo abierto** (vacío): cresta estrecha, nada alrededor; la senda
   sube cuatro escalones. Cámara lejos y ladeada.
3. **Desfiladero**: el surco entre muros; el zorro guardián.
4. **Caravana**: dunas; la senda baja cuatro escalones; cinco camellos en
   fila.
5. **Oasis**: palmeras, el pozo; el desvío de pasaderas.
6. **La ciudad de pilares** (lo más lleno): la muralla entre pilares que
   crecen, bajos donde taparían y altos como torres donde no; sube cuatro
   escalones. Cámara baja y hacia delante. Al final, el templo.
7. **El vacío**: la espina de pilares y un barco que cruza. Cámara lejos.
8. **La noche**: una rejilla de bloques con luces que se encienden en ola
   delante de la línea. Cámara casi cenital. El faro y el túnel.

Se quitaron los balcones con objetos por turnos, los camellos de bloques y
las terrazas de las escenas que tienen su propio terreno. Quedan 13
modelos, cada uno por algo. El cielo es cálido todo el día (el oasis ya no
es turquesa ni las ruinas lilas): el único cambio grande es la noche.

En el kit: `raw = true` en una clave de `L.camera` la deja tal cual (antes
`L.frameKey` las igualaba todas).

Visto en Studio con capturas: el alba, la ciudad de pilares y la noche.

### Los escalones solo bajan (11/11/2026, tras jugarlo el dueño)

El dueño jugó Ruta de Ámbar: "el tema de que la línea baje escaleras
funciona, pero que suba se ve mal, eso no está en el original".
- En Ruta de Ámbar, los tramos que subían (campo abierto y ciudad de
  pilares) ahora bajan. La caravana ya bajaba.
- El kit rechaza `spec.steps` con `rise` positivo (salvo `allowUp`, que
  solo usa el muestrario de pruebas). `Run` sigue sabiendo subir: hace
  falta para el escalón pequeño entre la senda y la pradera de la meseta.

### Lo que dijo el dueño tras jugar Ruta de Ámbar rehecha (11/11/2026)

Sus indicaciones (guardadas todas en la memoria `indicaciones-niveles-dueno`,
que pidió para "no estar empezando de 0"):
- **La construcción del camino, más cerca.** `Kit.FORMS` pasa de Area 80 /
  Spread 30 a 46 / 20; las mesetas, de 140 / 50 a 66 / 26; `L.RISE_NEAR`,
  de 150 / 70 a 96 / 44.
- **Los pilares subían mal** ("su base ya está arriba flotando y solo sube
  su cuerpo"): `rise` sube cada pieza su propia altura + 2, así que una
  tapa fina casi no se movía. Ahora la forma `rise` del kit, los bloques
  del alba y los pilares de la ciudad usan `slide` con una distancia fija,
  igual para el cuerpo y la tapa.
- **El puente era "horrible".** Nuevo `route.style = "bridge"` (el de
  `spec.bridges`): tablas sueltas de tres tonos, largueros, travesaños
  sobre pilotes, postes con remate y cuerda que cuelga.
- **Variedad de diamantes**: un segundo desvío, de otro tipo (una pasarela
  larga y estrecha en el campo abierto, golpes 40-46, con solo dos giros).
  Los 10 se ganan de cuatro maneras.
- **Corona y diamante 3D nuevos**: mallas del generador
  (`Prefabs.corona`, `Prefabs.diamante`); `PathBuilder` las usa y, si no
  están, arma los de piezas de antes.
- **Los escalones solo bajan** (ver arriba).
- **The Desert, visto en video** (`ESTUDIO_CAMINOS.md` §15).

Sin ver en Studio: el puente, la corona y el diamante (el visor se quedó en
blanco). Pendiente: el dibujo (sprite) de la corona y aplicar lo de The
Desert.

### Ruta de Ámbar: suelos que no son "meseta alargada" y el apagón (11/11/2026)

El dueño eligió seguir por "el suelo" tras ver lo aprendido de The Desert
(`ESTUDIO_CAMINOS.md` §15): allí la línea va por planos, losas y franjas,
no siempre por un camino elevado.
- **El alba es un plano ancho** (60, `mesa.style = "plane"`, sin senda
  marcada): la línea va libre y los bloques que brotan al golpe forman un
  pasillo de 10. El campamento va sobre el plano, sin pedestal.
- **La noche va por losas sueltas** (`stones`) que cruzan la rejilla de
  bloques. Se quitaron los faroles del borde (ya no hay borde).
- **El apagón**: en el golpe 157 el cielo se va a negro y, al volver, el
  vacío de los pilares es de otro color (verde azulado y coral). Es el
  suceso del nivel. No hay toques dentro.

Sin ver en Studio: el visor se quedó en blanco durante toda esta tanda.

### Las tres prácticas, en el juego para probarlas (12/11/2026)

El dueño pidió poder jugar en Roblox lo hecho en las prácticas ("hazlo como
dijiste, lo reviso y ya luego te digo si van para el nivel original"). Se
promovieron con el candado del arquitecto (`promover.luau ...
--dueño-dijo-promover`; puerta abierta y score ≥ 70 en las tres) a
`Levels/`: `EscenaCaravana` (orden 91), `Persecucion` (92) y `Tormenta`
(93), del mundo **desierto**, con la canción de Ruta de Ámbar y "Práctica
N" en el subtítulo. Son de PRUEBA: sin diamantes ni coronas. Ruta de Ámbar
y los demás niveles, sin tocar. Antes de promover se les cambió en
`tools/ver/salida/` el mundo (primavera → desierto), el orden, el subtítulo
y los créditos (OJO: si se regenera un borrador, vuelve a "primavera" y
orden 90). Pruebas 352/352, compila. Llegaron a Studio por Rojo; sin jugar
aún. Si el dueño no las quiere en el juego, basta con borrar esos tres
archivos de `Levels/`.

Arreglo (12/11/2026, el dueño: "no puedo jugarlos, el audio no se puede reproducir"): las prácticas guardaban `audioId` con solo el número y el juego lo pone tal cual en `Sound.SoundId`. Arreglado en los tres niveles (`rbxassetid://...`), en `L.write` del kit (pone el prefijo si falta) y en `LineClient` (al jugar y en la vista previa del menú).

### La línea flota un pelín sobre el suelo (12/11/2026)

Idea del dueño: "algunos niveles pueden tener terreno irregular u objetos
que alteran el avance de la línea o que no se vea tan fluido; que la línea
no esté tocando directamente el suelo, sino dejar siempre una distancia
súper pequeña, y en gameplay se sienta igual". Hecho SOLO en el dibujo (la
simulación y el juez, `Run`, no cambian):
- `Config.lineHover = 0.15`: la línea, el cubo en el aire y el fantasma se
  dibujan 0,15 studs por encima del suelo (`headY` en LineClient y en el
  Playtest del editor). Ya no roza ni "muerde" las losas un pelín más
  altas ni las piezas que aún se están acomodando.
- `Config.lineStepMin = 0.5`: un desnivel menor no cambia la altura
  dibujada: la estela no se corta ni da un saltito, y la cámara y el
  personaje (que siguen a `headPart`) tampoco se mueven. Los escalones de
  verdad (≥ 0,5) siguen igual.
- Medido con la herramienta nueva `tools/ver/escalones.luau <nivel...>`
  (cuenta los escalones de la línea y su altura): los saltitos pequeños
  eran pocos (2 de 0,3 en Ruta de Ámbar y 2 en La tormenta).
Pruebas 352/352, compila. SIN VER en Studio.

### Paquete de modelos v2, coronas y diamantes más grandes, y la cabaña de los donadores (12/11/2026)

**Paquete v2 del dueño** (`assets/dl-assets-v2/`, fase 1, parte 1: 21 modelos
FBX con su paleta, 2 texturas sin costuras y 2 cielos de 6 caras; LEEME_v2.md).
Irá mandando más partes: se guardan en `assets/` y se aplican. La corona
(`DL_Crown.fbx`) y el diamante (`DL_Gem.fbx`) nuevos le gustaron: PENDIENTE
de entrar en Studio (Importar 3D, lo hace el dueño; el MCP no puede subir
FBX sin una carpeta aprobada) para ponerlos en `ReplicatedStorage.Prefabs`
como `corona` y `diamante` (PathBuilder ya los usa por nombre).

**Coronas y diamantes 1,5 veces más grandes** ("son algo pequeños"):
`PathBuilder.PICKUP_SCALE = 1.5` (diamante de 4,5 de ancho, corona de 4,35)
y `diamondHeight` 0,5 más alto para que no rocen la línea.

**La cabaña de los donadores** (diseño del dueño en `assets/leaderboard-cabana/`):
- El modelo de piezas de Roblox (`leaderboard_cabana_parts.rbxmx`, sin
  scripts) entra por Rojo como `ServerScriptService.LeaderboardCabana`.
- Sitio: `Lobby.DONORS` (rejilla -22, 20), al oeste pasada la avenida,
  entre las puertas del Oeste y de la Selva, con su zona (los árboles se
  apartan) y su sendero desde la avenida (`donorPath`); `Lobby.donorFrame`
  la orienta con el tablero mirando a la plaza. Comprobado en Studio con
  el lobby armado en modo edición: dentro de su huella solo está su sendero.
- `LobbyService` la clona sin su decorado de nieve (disco, pinos nevados y
  la nieve del tejado), ENDEREZA los 26 paneles con texto (venían volteados:
  el texto daba a la pared o salía boca abajo), pone tierra bajo la tarima
  (el pasto la atravesaba), y cada 2 min (o al momento tras una donación,
  atributo `DonorsVersion`) rellena el top 10 desde
  `MixingLine_DonorsTop_v1` y pone a los 3 primeros de estatua en el podio
  (la misma función `standing` que el Salón de la fama).
- Donar: `ProximityPrompt` "Donar" en el atril; el menú es
  `DonorKiosk.client.luau` (10, 50, 100 y 500 R$). En `ProgressService`,
  `ProcessReceipt` mira primero si es una donación: suma al total en
  `MixingLine_Donations_v1` con los ids de compra (sin contar dos veces) y
  escribe el total ordenado. PENDIENTE: crear los 4 productos de
  desarrollador y poner sus números en `Config.donations` (con 0 el atril
  dice "Pronto").
Pruebas 352/352, compila. Vista en Studio solo en modo edición (sin Play).

Donaciones (12/11/2026, el dueño): 15 cantidades, 25, 50, 100, 250, 500, 750, 1.000, 1.500, 2.000, 5.000, 10.000, 50.000, 100.000, 500.000 y 1.000.000 R$ (`Config.donations`); el menú del atril es una rejilla de tres que se desliza. Los productos aún no existen: el MCP de Studio no tiene el permiso `developer-product:write` (lo da el dueño en Assistant → MCP Permissions); con él, se crean por Open Cloud (`POST /developer-products/v2/universes/10766271409/developer-products`) y sus números van a `Config.donations`.

Corona y diamante v2 EN EL JUEGO (12/11/2026): subidos por Open Cloud (assets 99420141938628 y 139322795376108) e insertados como `ReplicatedStorage.Prefabs.corona` y `.diamante` (los de antes quedan como `corona_v1`/`diamante_v1`; solo en el place: el dueño tiene que GUARDAR). `fromPrefab` mide una malla sola por su tamaño (la caja del modelo salía más ancha). Diamante 4,5 de ancho, tumbado como viene; corona 4,35. Ids en `tools/levels/modelos/modelos.json`.

Los 15 productos de donación CREADOS por Open Cloud (en venta, icono = foto de la cabaña) y sus números en `Config.donations`. Se pueden comprar las veces que se quiera; cada compra suma (solo se descartan los reintentos de una misma compra, por su PurchaseId).

PAQUETE v2 COMPLETO del dueño (12/11/2026, "servirán más adelante"): `assets/dl-assets-v2/` con 473 piezas originales (300 modelos FBX con su paleta y 97 con malla `_Glow` para Neon, 11 kits de Parts `.rbxmx` en `roblox/`, 90 texturas de 1024 por tema y PBR, 20 cielos de 6 caras, 63 de interfaz en `ui2d/`). Catálogo: `ASSETS.md`, `asset_index.json`, `AssetCatalog.lua` (datos, sin ids: los ids se ponen al subir). La primera entrega quedó en `fase1/`. Para usarlos: subir por Open Cloud (`/assets/v1/assets`, la carpeta `assets` está aprobada en el MCP) e insertar con `insert_asset`, como la corona y el diamante.

### Tanda del 12/11/2026 (noche): cabaña junto a la plaza, globos legibles, bailes, la fogata y el cofre de racha

- **La cabaña de los donadores, junto a la plaza** ("está algo lejos, la idea es que sea notoria"; luego "¿podemos cambiar el escenario a la del donadores?"): la cabaña va donde estaba el Escenario, al final de la calle del este (`Lobby.DONORS.at = {35, 20}`, el arco de esa calle dice ahora TOP DONADORES) y el Escenario pasa detrás (`rect = {40, 21.5, 47.5, 29}`, con el sendero `Lobby.STAGE_PATH` que rodea la cabaña por el sur; nodos del paseo `donors`, `stagePath`, `music`). Los sitios se buscaron en Studio con el lobby armado: nada se pisa (el camino de la puerta de la Granja quedaba cerca: se evitó). Y un **mástil** de 34 studs con el estandarte TOP DONADORES (LobbyService).
- **Globos ilegibles** (academia, minijuegos): desde el rediseño, la "ink" de `UI.pastel` es crema; los globos y tarjetas blancos la usaban. Ahora letra oscura (`lip`) en el globo del Profe, el marcador y la tarjeta "Cómo se juega" de los minijuegos, la pesca y los avisos de animales.
- **El podio baila**: `standing(..., dance)` en LobbyService: cada puesto con un baile de Roblox distinto (R15 y R6), en bucle; en el Salón de la fama y en la cabaña.
- **LA FOGATA** ("el disco y el globo con el primer nivel no me convencen; algo que compagine con el lobby"): fuera el tocadiscos (vinilo, etiqueta, surcos, baldosas de neón), el pedestal con maqueta, el arco y el globo azul. Ahora: losa de piedra cálida, fogata de piedra con leña en tipi, núcleo de cubitos encendidos que tiembla (`FireCore`), `Fire` y luz cálida; cuatro bancos de tronco en las diagonales; ocho faroles que laten al pulso (`PlazaLamp`); y el primer nivel: una **senda en zigzag** de losas con la línea de latón (la línea del juego en el suelo) hasta el círculo de piedra, y un **monolito** con "EMPIEZA AQUÍ" grabado y una placa de latón con el nombre y tu marca (`PedestalTop` con `Plaque`: el cliente la escribe en la placa, no en un globo).
- **El cofre de racha**: cofre de campamento (nogal oscuro, flejes de hierro, latón, gema ámbar) sobre una basa de piedra con placa grabada "COFRE DIARIO · racha N" y un arco de **siete faroles** (`StreakLamp`) que se encienden con los días de racha (`lobbyUI.chestStreak`, al entrar a la plaza, al abrirlo y en el panel del desafío).
Vistos en Studio en modo edición (sin Play). Pruebas del lobby 38/38.

- **Los setos** ("mejora esos arbustos feos que solo son un rectángulo"): `Decor.seto` rehecho en voxel: alma oscura, zócalo de tierra y matas de cubos de varios verdes con su alto, un pelín giradas, brotes encima y flores de cubitos. Pruebas del lobby y de Decor bien; SIN VER en Studio (el visor se quedó en blanco).

- **OFERTAS POR TIEMPO** ("ofertas de líneas o paquetes visibles en su interfaz, de x tiempo, que se vayan cambiando; más visibilidad las de Robux y otras a precio de notas"): `Offers.luau` elige cada 6 h (la misma tanda para todos, sale de la hora) 2 productos de Robux con un extra (+30 % de notas en los paquetes, +50 % de tiempo en los potenciadores; `ProcessReceipt` lo da si el producto está de oferta al pagar) y 3 diseños de notas con un 30-50 % de descuento (`BuySkin` cobra el precio de oferta: `Skins.buy(..., price)`). El panel (`OffersUI.luau`, a la derecha de la plaza): OFERTAS con la cuenta atrás, las de Robux siempre a la vista con marco dorado, las de notas plegables (dos toques para comprar). Se esconde si está abierto el panel de música. Prueba `Offers.spec` (3/3). SIN VER en Studio (es interfaz: solo se ve jugando).

- **La tienda, sin fondos negros ni desorden de colores**: las fotos de los personajes vienen con fondo azul noche (quitarlo borra las partes negras de algunos: pingüino, tucán, trajes), así que la foto va en una VITRINA oscura del mismo tono (degradado de 46,46,64 a 18,19,28) y se funde; todas las fichas con el mismo marco (`C.lip`); la rareza, en una franja fina bajo la foto y en su nombre; las seis pestañas, de nogal (antes un color cada una). SIN VER (es interfaz).

- **Ofertas, segunda versión** ("más trabajo de diseño: llamativo, único, animado"): `OffersUI.luau` rehecho, todo latiendo al pulso de la plaza (`Lobby.BEAT_BPM`): cabecera con una estrella de latón que gira detrás de un %, OFERTAS que late y la cuenta atrás (roja y temblando en los últimos 10 min); el cartel de Robux en grande, de nogal con marco de latón, con un brillo que lo cruza cada 3 s, carrusel que desliza solo de una oferta a otra, cinta "+30 % NOTAS", lo que te llevas ("♪ 5.000 + 1.500 de regalo"), botón de precio que late y un ecualizador al fondo que salta al ritmo; las de notas como ENTRADAS DE CONCIERTO (papel, troquel de puntos, la línea en zigzag con sus colores o la foto del personaje, sello "−40 %" torcido que late, precio tachado). Se pliega tocando la cabecera. Visto en Studio en modo edición (dibujado en StarterGui y borrado). Pruebas 355/355.

### Tanda del 12-13/11/2026: caminos, sin neón, salón de la fama, taller, pantalla de inicio, adornos y ofertas como un nivel

- **Caminos** ("los caminos a las estructuras son blancos y contrastan mal"): las calles de la plaza (`walkway`) son ahora cama de tierra con LOSAS de piedra cálida de cuatro tonos y bordillo de vigas de nogal (antes losa casi blanca y bordillo gris claro); las explanadas de los edificios (`plainRoom`) tiran a tierra en vez de aclararse.
- **Sin neón ni luces** ("algunas líneas y personajes generan efectos de luz o neón que afectan el gameplay y la tienda física"): en el origen, `LineSkins/Builder` (piezas de neón → mate, sin `PointLight`, partículas sin `LightEmission`), la estela de los personajes (`Runtime`, sin brillo), `LineSkins.lineStyle`, `Skins.apply` (las líneas "neón", mate), y `LineLook` (adornos, chispas y cinta sin neón; sin la luz de la estela ni de la línea). Vale para el juego, la tienda y las vitrinas del lobby.
- **Salón de la fama** ("apagado, y los personajes muy pegados a los barrotes"): arenisca cálida y cubierta de nogal, dos luces cálidas dentro, delante solo cuatro columnas en los HUECOS entre podios (eran seis: parecían barrotes), los podios más al fondo y el tablero de récords más alto.
- **Portón del taller** ("las puertas del taller están mal"): alineado con su calle caía a 10,5 del centro (la ventana quedaba dentro del hueco y una hoja se salía por la esquina); ahora centrado, y la ventana de delante fuera del recorrido de las hojas.
- **Pantalla de inicio** ("la línea y los diamantes no van bien"): camino de losas en zigzag por los dos ejes isométricos (dibujado en tres pasadas: sin aros en las esquinas), la línea con juntas redondas y cabeza en cubo con su cara de arriba, por encima de la barra de carga; los diamantes SOBRE el camino, flotando con su sombra, y estallan en chispas justo cuando la línea llega (por distancia recorrida, no por la x).
- **Adornos**: rehechos con más detalle el sombrero de copa (ala de dos pisos, copa que se abre, cinta con hebilla, reflejo de seda), el vaquero (ala que sube en escalera, pellizco, hendidura, tres tachuelas, costura), las gafas (montura de latón, cristales ahumados de dos tonos, reflejo) y la estrella (con volumen); y en la tienda cada adorno se ve en 3D de verdad sobre la cabeza de la línea (un `ViewportFrame` por ficha; los que flotan, por encima).
- **Ofertas, tercera versión** ("mejora aún más, diseña algo único"): LAS OFERTAS SON UN NIVEL. Un escenario de noche con estrellas y un camino en zigzag; en las esquinas, CORONAS de latón (Robux, con su cintita de precio) y DIAMANTES (notas, con la línea en zigzag o la foto y su descuento); una LÍNEA recorre el camino al pulso y, al llegar a cada oferta, la hace saltar con chispas y la enseña abajo en grande con su botón; la cuenta atrás es la BARRA DE LA CANCIÓN ("NIVEL: EL MERCADILLO").
Todo visto en Studio en modo edición salvo la tienda (solo jugando). Pruebas 355/355.

### El editor, primera tanda de la gran mejora (12-13/11/2026)

El dueño: "haz una mejora gigantesca al modo editor: UI, colores y composición, completo, profesional y agradable" y "mejora las funciones, botones, funcionalidad, crea cosas nuevas".
- **La piel del taller** (`UI.editorPalette`): carbón cálido en tres alturas, letra crema y un solo acento, el latón; verde para lo bueno, rojo teja para lo malo (antes noche violeta con turquesa).
- **Piezas más finas con esa piel**: `UI.panel` con borde de latón de un pelo y luz cálida arriba; `UI.button` sin rebotes de juguete (1,015 / 0,97) y la opción elegida con su filo claro; `UI.textBox` hundida; y `UI.section`, cabecera de sección en versalitas espaciadas con un filo de latón (en Herramientas, Vista, Selección, las columnas del dock y los paneles).
- **Composición**: marca "◆ EDITOR" junto al nombre del nivel, "▶ Probar" en verde (la otra acción grande, distinta de Guardar), la barra de estado como pastilla legible sobre cualquier cielo.
- **Nuevo: el buscador de acciones** (`Editor/Palette.luau`, Ctrl+K o el botón ⌘): escribes lo que quieres hacer y sale cualquier botón del editor que encaje (por su nombre o su descripción), con las últimas usadas arriba; flechas, Enter y Esc. No hay lista aparte: recorre `UI.actions` (lo rellena `UI.button`) y `S.tips` (lo rellena `tip`).
- **Nuevo: lo sin guardar a la vista**: el botón dice "Guardar •" o "✓ Guardado" y su descripción, hace cuánto (`S.savedAt`).
- Símbolos: la fuente no tiene ⌕ ni ↶ ↷ (salen cuadrados); sí ⌘ « » ✓ • ◆.
Visto en Studio en modo edición con piezas de ejemplo (el editor entero solo se ve jugando). Pruebas 355/355.

### El editor, fase 2: el ESQUEMA del nivel (12-13/11/2026)

`Editor/Outline.luau` (como el Explorer de Studio o el Outliner de Blender): una ventana junto a la columna derecha (botón "Esquema" bajo Selección, o el buscador Ctrl+K) con TODO lo del nivel agrupado y plegable: Inicio y meta, Marcadores (giro, velocidad, cámara, cielo, texto, corona, sonido, trigger...), Suelo, Sólidos y Decorado. Cada fila: el color de la pieza, su nombre, lo que es (con su grupo y su animación), un OJO para ocultarla y un CANDADO para que no se elija sin querer (dibujados con piezas: la fuente no tiene esos símbolos; por pieza con `Layers.setHidden`/`setLocked`, de la sesión). Clic elige (Shift o Ctrl suma), doble clic la encuadra. Arriba, buscador (nombre, tipo o "grupo 3") y filtros Todo / Elegido / Animado / Oculto. Dibuja hasta 150 filas y dice cuántas más hay; se refresca solo cada medio segundo mientras está abierto (si cambian el nivel, la selección, lo oculto o lo bloqueado). Esc lo cierra. Visto en Studio con un nivel de ejemplo. Pruebas 355/355.

### El editor, fase 3: el INSPECTOR de propiedades (13/11/2026)

`Editor/Inspector.luau` (como el Properties de Studio o el "Edit Group" de GD), en el hueco del Esquema (botón "Propiedades" bajo "Esquema"; abrir uno cierra el otro; Esc lo cierra; el buscador Ctrl+K lo encuentra). Todo lo de lo elegido: POSICIÓN, TAMAÑO y GIRO en campos X/Y/Z (rojo, verde, azul) que se escriben o se ARRASTRAN desde el nombre del eje (a pasos de la rejilla; giro de 15 en 15; se aplica una vez al soltar: un solo Ctrl+Z); COLOR con su código (#hex o r,g,b) y muestras de los colores que ya usa el nivel (los más usados primero); MATERIAL en fichas; SE COMPORTA: Sólido, Suelo y grupo. Con varias piezas, lo que no coincide sale "—" y escribir lo pone en todas. Todo pasa por las funciones de siempre (`Actions.setExact*`, `paintSelection`, `setAnimAttr`), así que se deshace. Visto en Studio con una pieza de ejemplo.

### El editor, fase 4: las HERRAMIENTAS DE ZONA (13/11/2026)

`Editor/Tools.luau` (lo mejor de WorldEdit), en el hueco del Esquema y del Inspector (botón "Herramientas"; las tres ventanas se turnan; Esc cierra): REEMPLAZAR un color por otro (con cuentagotas) o un material por otro, en lo elegido o en todo el nivel; APILAR N copias desplazadas X/Y/Z (escaleras, diagonales); RELLENAR el área entre la PRIMERA pieza elegida (la baldosa; `Selection.selectObject` recuerda `S.firstPicked`, porque la selección es un conjunto sin orden) y lo demás elegido, a su paso; DISPERSAR N copias en un radio con giro variado y SEMILLA (la misma semilla da siempre el mismo reparto). Las copias son piezas de verdad (`LevelData.objectToData`/`buildObject`) y todo se deshace. Probado en Studio (modo edición) con los módulos de verdad del editor: apilar 3 (la última en 12,3,0), rellenar 19 baldosas de la clara, dispersar 6, reemplazar color y material, y todo en la lista de deshacer.

### El editor, fase 5 (y parte de la 6): la LÍNEA DE TIEMPO profesional (13/11/2026)

Sobre la pista de la línea de tiempo (`S.drawTicks`, en Interface), además de los golpes y los giros de la última prueba: arriba, un puntito por cada ANIMACIÓN del nivel (cuándo empieza) y, en azul, las claves de CÁMARA y CIELO; abajo, el MAPA DE DIFICULTAD de la última prueba (rojo si dos toques van a menos de 0,22 s, naranja a menos de 0,35 s); y el BUCLE A–B (botón nuevo junto a "ir a"): un toque pone el principio en el cursor, otro el final, y al reproducir el tramo se repite solo; un tercero lo quita; se ve en latón. Se redibuja sola cuando cambia el nivel (cada 1,5 s mira si cambió). Sin ver aún (la línea de tiempo solo se ve con el editor abierto, jugando).

### El editor, fase 7: el MENÚ CIRCULAR (13/11/2026)

`Editor/Pie.luau` (los "pie menus" de Blender): un clic derecho RÁPIDO y quieto (menos de 0,28 s y menos de 6 px: arrastrar sigue girando la cámara; `Input` lo decide al soltar) abre alrededor del ratón un anillo de ocho botones redondos. Con algo elegido: Copiar, Pegar, Duplicar, Borrar, Girar 90°, Centrar, Propiedades, Esquema. Sin nada: Pegar, Deshacer, Rehacer, Buscar, Ver todo, Esquema, Herramientas, Propiedades. Entra con un saltito; se cierra al elegir, con Esc o tocando fuera. Visto en Studio.

### El editor, fase 8: la ACADEMIA y la GUÍA al día (13/11/2026)

- **Academia del editor** (`EditorTutor.luau`, el Profe Noob): capítulo nuevo **"El taller pro"** (8 capítulos ahora) con seis pasos y sus dibujos animados en el estilo del taller (carbón y latón): Buscar acciones (Ctrl+K escribiendo "dupl" y saltando a Duplicar), El esquema (el ojo que se apaga), Propiedades (la X de la posición que sube al arrastrar), Herramientas de zona (un suelo que se rellena y una escalera que se apila), Menú circular (el anillo que aparece) y Bucle y dificultad (el cursor que recorre el tramo A–B y las franjas rojas y naranjas). Los Atajos añaden Ctrl+K; la línea de tiempo explica los puntitos de animación. Prueba `EditorTutor.spec` a 8 capítulos (5/5).
- **Ayuda** (`Editor/Help.luau`): sección "El taller pro (lo nuevo)" con todo lo nuevo.
- **Guía paso a paso** (`Editor/Tour.luau`): pasos nuevos que señalan Esquema, Propiedades, Herramientas, el buscador (⌘) y el bucle A–B.
Vistos en Studio los dibujos nuevos. Pruebas 355/355.

### Primer Play en la laptop nueva: la rejilla de la plaza y la guirnalda (13/11/2026)

Primer Play de verdad (MCP de Studio en la laptop nueva). Todo arranca sin errores de nuestros scripts (en Studio `[Pruebas] 356/356 bien`); los avisos de animaciones `1113752682` / `203785492` vienen de los avatares de Roblox, no del juego. Dos fallos vistos y arreglados:
- **La rejilla de pastillas tapaba la tarjeta del jugador** (el dueño: también en el celular). Iba centrada en un marco fijo de 4 filas; el dueño tiene 10 pastillas (5 filas) y en pantallas bajas (móvil apaisado, ventana de Studio) se salía por arriba. Ahora (`lobbyUI.layoutNav`, LineClient) va justo debajo de la tarjeta, mide sus filas reales y encoge si no cabe hasta abajo; se recoloca al añadir pastillas o cambiar el tamaño de pantalla.
- **Cuadros blancos enormes en la plaza**: eran las bombillas de la guirnalda (`PlazaBulb`), que cuelgan a la altura de la cámara (7,5 frente a 8) y pasaban a 4 studs delante de ella. `LobbyLife` desvanece en tu pantalla (`LocalTransparencyModifier`) bombillas y cable a menos de 16 studs de la cámara (a 7, no se ven); vuelve a buscarlas cada 5 s por StreamingEnabled.
Pendiente de mirar: en Ofertas, la tarjeta de "Notas x2" salió una vez con el cuadro del icono vacío.

**Segunda vuelta, paseando por el lobby (13/11/2026)** — con permiso del dueño para arreglar lo que se vea mal:
- **Tarjeta del jugador** en nogal con filo de latón (era blanca y, desde que la tinta de `UI.pastel` es crema, tu nombre no se leía).
- **Tu propio título** (TitleTags) ya no lo ves tú (`PlayerToHideFrom`): en el centro de la pantalla tapaba letreros y tableros (p. ej. el top de donadores). Los demás sí lo ven.
- **Letreros de los arcos** (`headerSign` en Lobby: "CLUB DE JUEGOS", "BALDOSAS LOCAS"…): margen interior del 8 %; los postes y faroles tapaban la primera y la última letra.
- **Error del servidor** al salir un jugador: `ProgressService` usaba `lastAnimalTask` antes de declararla ("attempt to index nil"). Declarada antes. Pasado `luau-lsp analyze` a todo `src`: no quedan globales desconocidas.
- **Tienda**: la vista 3D de una línea mira su centro desde más lejos (se veía un bloque cortado); franjas "36 personajes" y "Tu avatar" en nogal y latón (eran lila y naranja); "Ordenar ▼" (el ▾ no existe en la fuente y salía un cuadrito); ya no dice "✓ Puesto" dos veces.
- **Tienda Premium**: títulos de las fichas en tinta oscura (no se veían), el botón Potenciadores ya no se sale del panel, "VIP ★" (el ✦ tampoco existe en la fuente).
- Visto bien: menú de Donar (nogal y latón), salón de la fama, taller, torre (cabe en la cúpula), zona de los mundos, Club de juegos.
- Queda para el rediseño de la fase 9 (un solo estilo): el menú principal (fondo gris con círculos; el Perfil se mete debajo de la barra en pantallas bajas), la tienda Premium (morada) y la pantalla de niveles.


### Icono y miniatura de la experiencia

En `assets/branding/`: `icono_512.png` (icono, 512×512) y
`miniatura_1920x1080.png` (miniatura horizontal). Mismo estilo que la
pantalla de carga: el logo con Fredoka One, el cielo en degradado, el
camino isométrico con la línea, diamantes y la corona. Se suben en
Creator Hub → la experiencia → Places/Basic info → Icon y Thumbnails.

**El editor no abría ningún nivel (arreglado, 13/11/2026).** Al pulsar Editar salía `[Editor] no pudo abrir: Editor.Interface:2429: attempt to index nil with 'Text'`. Desde la fase 1 del editor (12/11) las cabeceras de columna son un `UI.section` (un marco con la etiqueta dentro), pero 13 sitios seguían buscando la etiqueta con `col:FindFirstChildOfClass("TextLabel")` y recibían nil. Ahora usan `heading(col)` (Interface): `.Visible` esconde la fila de la cabecera y `.Text` la reescribe en versalitas (`UI.sectionCaps`, sacado de `UI.section`). Visto con Play: abre, Ctrl+K busca ("dupl" → Duplicar), Esquema y Propiedades se abren. También: "Girar pieza (Q/E)" y "Girar 90° / 15° / −15°" sin las flechas ↻ ↺, que la fuente no tiene.

### Fase 9: el MENÚ PRINCIPAL en nogal y latón (13/11/2026, primera tanda, vista con Play)

El dueño: "mejora brutalmente y rediseña el menú… algo llamativo, bonito y bien trabajado", y al revisar con Play: "además de encontrar fallos, es rediseñar o mejorar notablemente el arte de cada interfaz". Antes: fondo gris lila con discos flotando, pestañas de colores sueltos, el Perfil debajo de la barra.
- **Una paleta** (`UI.paletteFor`): todos los menús son nogal de noche con un 8 % del color del mundo elegido, tinta crema y **latón** de acento (antes el gris lila del nivel con el color de la línea). Nueva pastilla `UI.pastel.walnut` (teclas apagadas).
- **`MenuArt.luau`** (cliente, `MenuArt.dress(home, {UI, back})` desde LineClient tras crear "Plaza"):
  - Fondo vivo: pared de tablas con juntas y vetas, la luz de una lámpara, **la línea del juego** que se dibuja en zigzag a 45° sobre su camino oscuro, llega, se apaga y vuelve; **chispas de latón** que suben; **ecualizador** al pie. Solo anima con el menú a la vista.
  - Tu **placa** (cara con aro de latón, nombre) que mide su texto y se coloca a la derecha de los botones de Roblox (`GuiService.TopbarInset`); **Plaza** en latón.
  - La **consola de pestañas**: teclas de nogal, la elegida en latón con su **piloto** (`home.paintNav`, lo llama `showTab`).
  - **El escenario** mide el hueco exacto entre la placa y la consola: nada queda debajo de la barra.
  - **Perfil a dos columnas** (quién eres | tus cifras en 4 columnas + ajustes, con cabeceras) y se desplaza si no cabe.
  - **Récords** como **entradas de concierto** (talón de latón numerado, corte de puntos, cara con aro, precisión en latón; lo hace `refreshRecords` en LineClient). Paneles más anchos (hasta 640) y opacos.
  - **Comunidad**: en vez del panel vacío, la sala que espera (tres carteles de nivel con su camino en zigzag, el del centro encendido "TU NIVEL AQUÍ") y el botón **Crear en el Editor**.
- **Niveles** (`LevelSelect`): ficha y fichas de nivel en nogal (era carbón), nombres de las fichas en Gotham (la serifa a 14 px no se leía), Guía/Línea en nogal (la guía encendida sigue en verde).
- Falta: más arte en la pestaña Editor del menú, la isla de vista previa como portada ilustrada (pedido futuro), y que el dueño lo vea.
- **Tienda Premium = la VITRINA DE LATÓN** (13/11/2026, segunda tanda de la fase 9, vista con Play): fondo de nogal con chispas de latón (era morado), panel de nogal con filo de latón, cada ficha de nogal con una **vitrina** oscura iluminada desde arriba y un **foco** cálido detrás del icono (los dibujos oscuros, como el de VIP, se perdían), título crema y descripción tinta suave; botones de compra en latón y lo tuyo en nogal; pestañas de nogal con la elegida en latón; títulos en filas de nogal con el puesto marcado en latón. Ya no hay un color por sección.

### Las PORTADAS de los niveles: islas ilustradas (13/11/2026, vistas con Play)

El dueño: "la isla de previsualización de cada nivel no debe ser una captura literal del gameplay, sino una isla ilustrativa del arte y concepto del nivel, es como la portada de un videojuego". Antes `LevelSelect.buildDiorama` recortaba un trozo del nivel real sobre una losa, girando y cortado por abajo.
- **`LevelCovers.luau`** (ReplicatedStorage): una PORTADA compuesta a mano por mundo, sobre una **isla flotante de vóxeles** (baldosas de 6 dentro de un círculo de borde mordido por ruido, capas de tierra y roca que se estrechan, rocas que cuelgan), con **el camino elevado del juego** girando a 90°, **la línea** recorriéndolo hasta su cabeza, diamantes y una **corona de vóxeles** en la meta (la del juego lleva textura y en un ViewportFrame salía como un bloque blanco), y el **sol o la luna** detrás. Recetas: `alba` (Primera Luz: valle al alba, lago, meseta con cascada, pinos, nubes), `ambar` (pirámide escalonada, oasis con palmeras, dunas de vóxeles, cactus, el camello de Prefabs), `caravana` (las prácticas del desierto: tiendas en A, hoguera, fardos, camellos), `escarcha` (lago helado, cristales, pinos nevados, iglú, copos, luna) y `fragua` (volcán de pisos girados, ríos de lava, obsidiana, brasas). `recipeFor(level)`: `level.cover.style`, si no el tema, si no el mundo; los niveles sin receta (comunidad) siguen con la maqueta de antes.
- **Regla de composición** (aprendida al verlas): todo se coloca en el espacio de la cámara (`place(fondo, derecha)`, `behind(...)` para nubes): lo ALTO al fondo, delante solo lo bajo; el camino y la línea siempre a la vista. Una nube puesta en coordenadas salió delante de la cámara.
- **La pantalla** (`LevelSelect`): con portada, un **cuadro** de 660×404 con el cielo del nivel en degradado (`info.sky`), un velo de bruma abajo y **marco de latón**; sin peana; luz del visor más suave; la cámara **no gira**, se mece (±0,1 rad) desde el ángulo de la portada.
- Prueba `LevelCovers.spec` (3): cada nivel oficial tiene portada, se arma siempre igual, entre 60 y 900 piezas, y lo de la isla cabe en el cuadro.

### Fase C: LA ECONOMÍA (13/11/2026, vista con Play) — PLAN_HISTORIA_Y_ECONOMIA.md

Aprobado por el dueño (sus respuestas en el plan, sección 7). Las reglas viven en **`Economy.luau`** (ReplicatedStorage, sin Roblox, prueba `Economy.spec` 9/9); el servidor (`ProgressService`) las aplica:
- **Se paga por progresar**: completar por primera vez **+150** (sin el ×VIP), repetir **+20** y **+20** el primero del día de cada nivel, sin acabar hasta **10**; diamantes (3) y coronas (6) **solo los nuevos** (lo que supera tu mejor marca). Repetir un nivel dominado pasa de ≈ 2.000 notas/hora a ≈ 620. `entry.clearDay` guarda el día. (`Skins.reward` ya no se usa en el servidor.)
- **Corazones** (`data._hearts`, atributo `Hearts`): empiezas con 3, tope 10. **Continuar** desde el checkpoint cuesta 1 (gratis en Primera Luz, `Economy.LEARNING`; y uno de **cortesía** al día si no tienes corazones ni notas para uno). El cliente pide permiso (`UseHeart`) y `ReportRun` con `from` solo cuenta si hay permiso para ese nivel (`continueTokens`). Se ganan: cofre (1; 3 el día 7), primer completado (1), desafío diario (1). Con notas, **caros** (el dueño): **150** uno, **650** cinco (`BuyHearts`). Revivir ya no contaba para fantasma/récord ni "preciso" (`from`).
- **La guía** (`UseGuide`/`BuyGuide`, `data._guide`): gratis en Primera Luz y en tus **3 primeros intentos** con guía de cada nivel; luego **♪10 por un pase de 10 min** en ese nivel o **♪150 para siempre**; sin notas, esa partida va sin guía. Las pruebas del editor no pagan.
- **Pesca** con tope de **100 notas/día** (`data._fishPay`).
- **Métricas**: cada entrada/salida de notas y corazones va a `AnalyticsService:LogEconomyEvent` (cofre, desafío, partida, primera vez, pesca, corazones, guía): se ve en el panel de la experiencia.
- **Interfaz** (`HeartsUI.luau`): la **pastilla de corazones** (corazón de vóxeles + número) en tu tarjeta del lobby, junto a las notas (sustituye a "cuántos hay en la plaza"); el **puesto de corazones** en nogal y latón (tienes N de 10, para qué sirven, 1 por ♪150 o 5 por ♪650); el botón **Continuar** dice "(gratis)" o "(te quedan N)"; si no hay corazones abre el puesto y, al comprar, continúa solo; avisos cortos arriba (`HeartsUI.flash`) para la guía y los corazones. Remotos nuevos en `default.project.json`.
- Visto con Play: pastilla y puesto; comprar 1 (3→4 corazones, −150 notas, "¡Un corazón más!"); `UseHeart` en Ruta de Ámbar gasta uno (4→3) y en Primera Luz es gratis; la guía se pide al entrar a un nivel; en Studio `[Pruebas] 368/368`.
- Pendiente de la fase C: corazones con **Robux** (hay que crear el producto en Roblox), comprar un nivel con notas (va con los capítulos, fase E), +25 % en minijuegos jugando con otra persona y récords semanales.

### Fase D: EL PRÓLOGO de la historia "La Gran Mezcla" (13/11/2026) — BORRADOR, NO TERMINADO

La historia que aprobó el dueño (PLAN_HISTORIA_Y_ECONOMIA.md, 3): los mundos son canales de una mesa de mezclas, el Silencio los apagó y la Línea —una chispa que solo vive mientras avanza al pulso— los devuelve. La guía es **la Afinadora** (él no eligió; se puede cambiar en `Story.GUIDE_NAME`).
- **`Story.luau`** (datos y reglas, prueba `Story.spec` 4/4): los planos de la cinemática (una frase cada uno, ≈ 58 s), las 7 paradas del recorrido, los cuatro canales (cada uno con su portada de `LevelCovers`), el registro `_story` y el premio de una vez (100 notas y 1 corazón).
- **`StoryClient.luau`** (cliente; cada jugador ve su propia historia):
  - **La Afinadora** de vóxel (`buildAfinadora`): moño canoso, gafas redondas de latón, auriculares de latón y nogal, jersey burdeos, delantal de nogal con bolsillo de latón; respira.
  - **La cinemática** (saltable, franjas de cine, subtítulos que se escriben, música de Primera Luz): la **mesa de mezclas** de nogal y latón flotando en la noche con estrellas, cuatro canales con su fader, pilotos y su nombre en el frente, y **las islas de los cuatro mundos** (las portadas en pequeño) encima; los faders suben y cada isla se enciende con su color; **el Silencio** (bruma de cubos grises) cruza y los apaga uno a uno; queda **la chispa** roja en el maestro; la chispa es **la Línea**, que traza su zigzag a 90° sobre la consola y devuelve el color a la primavera; y **la Afinadora** habla. La iluminación se guarda y se devuelve; la escena se construye lejos (7000, 400, 7000) y se borra al acabar.
  - **El recorrido** por el campamento: la cámara va a cada sitio (plaza, JUGAR con un aro de latón que late, tienda, cofre, taller, portales) y la Afinadora lo cuenta en un **cuadro de diálogo** de nogal y latón con su retrato 3D, "N de 7" y "Siguiente". Se puede saltar. Al acabar, ella **se queda en la plaza**; hablarle (ProximityPrompt) repite el recorrido.
- **Servidor**: `StoryDone` marca `_story.prologue` y da el premio una vez (con su métrica de economía "onboarding"); `StoryStep` manda cada paso al **embudo del tutorial** de Roblox (`LogOnboardingFunnelStepEvent`), para ver dónde se pierde la gente.
- **LineClient**: la primera vez, en vez de la bienvenida, `lobbyUI.playStory` lanza el prólogo; en Perfil, **"Ver el prólogo de la historia"**. Si la historia fallara, no se marca como vista.
- Visto con Play: la consola, los canales que se encienden (la isla recupera su color), la chispa, la Afinadora y el recorrido con su diálogo. Ajustes hechos al verla: más luz (lámparas bajas sobre la consola, luz en la mano de la Afinadora), el Silencio desatura menos (la chispa y la Línea en rojo), cámaras más cerca; un fallo con los diamantes (MeshPart sin `Shape`) arreglado.
- Pendiente (fases E-F): los capítulos y portales que se abren, cubos, el primer nivel guiado como parte del prólogo, más planos del Silencio y que el dueño la vea.

### Fase D, segunda vuelta: el LORE denso, Coda y Lira (13/11/2026, vista con Play) — SIGUE SIN DARSE POR TERMINADA

El dueño: "quiero un lore más denso y heavy, solo dices que se fue el sonido sin razón" y "no des la fase D terminada… no le hiciste animaciones detalladas y vivas". Y después: "algunos diálogos son demasiado literales, como cuando explica lo que hace la línea".
- **`LORE.md`** (raíz) es ahora la biblia de la historia y manda sobre todo texto del juego: la Partitura, la Mesa Mayor, los cuatro canales y sus guardianes, los Mezcladores ("Ninguna canción es eterna. Por eso se toca."), **Aria, la Afinadora** (la maestra, con una culpa), **Coda** (el Gran Mezclador: perdió a su hija **Lira** y bajó el fader maestro para que nada más terminara; de su pena nació el Silencio, "el Fundido") y **la Línea** (la última nota de Lira: el secreto del final). También qué es cada cosa del juego dentro de la historia, los capítulos y las reglas para escribir.
- **Las frases** (`Story.PROLOGUE`, `Story.TOUR`): sugieren en vez de explicar. Nada de reglas de juego dichas en voz alta ("si se detiene, se apaga…"): las enseña el juego. Ej.: "Coda sabía escuchar cada silencio. Menos uno: el de su hija, Lira." / "Nadie sabe de dónde vino. Solo que, por donde pasa, el mundo recuerda."
- **`StoryClient` v2**: muñecos **articulados** (raíz, cintura, caderas, hombros, cuello) que andan, miran, señalan, hablan con la boca, parpadean y se agachan; Aria y **Coda** (abrigo gris, capucha, ojos apagados, batuta partida). Cámara con base que se interpola, vaivén de cámara en mano, temblores, profundidad de campo que enfoca lo que importa, bloom y etalonaje.
  - **Coda y Lira**: Lira es solo una **luz cálida que canta** (cada nota suelta un anillo); Coda la mira de tres cuartos, le tiende la mano, la luz se apaga y él **cae de rodillas** con la mano aún tendida.
  - **El Fundido**: corte a Coda tras el fader maestro (metal oscuro con la raya roja), dice "Si nada termina… nada se pierde." con las manos en él y lo **arrastra hacia sí en dos tirones** andando de espaldas (`Rig.backwards`, `bothHands`, blancos que se mueven); a cada tirón los canales caen; sus ojos se apagan y **se deshace en bruma de cubos**. El Silencio **nace ahí** y rueda del maestro hacia la izquierda, apagando cada canal justo cuando le llega.
  - **La chispa** nace donde se apagó Lira y cae botando a la mesa, con el mismo halo que tenía ella (la pista del final, en rojo).
  - Arreglos al verla: islas quemadas por el brillo (bloom 0,3/umbral 1,6, luz de canal 0,9, ambiente más bajo), plano del Silencio desenfocado, la Línea acaba a la izquierda del canal 1 (un fader tapaba el primer plano de Aria), luz de la mano de Aria más suave, su nombre sale cuando habla (no con la frase anterior).

### Las OFERTAS, cuarta versión: un escaparate tranquilo (13/11/2026, vista con Play)

El dueño, de la tercera (el mini-nivel con la línea corriendo y el borde latiendo al pulso): "se me hace horrible, no me cuadra para nada y es estroboso". **`OffersUI.luau`** rehecho en el nogal y latón del menú: cabecera "OFERTAS" con "Cambian en 4 h 38 min" y un filo de latón que se llena (cambia una vez por segundo); **dos tarjetas grandes** para las de Robux (icono en su hueco, el extra en latón, nombre que encoge para caber, lo que das y el precio en pastilla) y, bajo "C O N  N O T A S", **tres filas** (foto del diseño, precio de antes tachado y el descuento, precio nuevo o "TUYA ✓"; primer toque "¿Seguro?", segundo compra). **Nada se mueve solo**: solo responde al pasar el ratón y al tocar. Misma API (`start`, `rebuild`), mismas reglas (`Offers.luau`).

### El CAMPAMENTO HERIDO que se cura (13/11/2026, idea del dueño, vista con Play)

"Que las estructuras estén medio dañadas al principio por el lore, y que a medida que avanzas en niveles le vas dando más vida al lobby… no algo masivo, sino esos detalles". En el lore el Silencio también alcanzó el Campamento.
- **`Story.CAMP_LEVELS`** (Primera Luz, Ruta de Ámbar, Senda de Escarcha, La Fragua) y **`Story.campStage(progress)`**: cuántos canales has recuperado (0-4). `_story.camp` guarda hasta dónde ya lo viste curarse (`Story.seeCamp`, remoto **`CampSeen`**: nunca más de lo recuperado ni hacia atrás). Prueba en `Story.spec`.
- **`CampRestore.luau`** (cliente: cada uno ve su Campamento): etapa 0 = fogata de la plaza casi apagada y humeando, cinco farolas de la plaza fundidas y una que parpadea, tablas caídas frente al taller y el pabellón, la fuente seca y ocho manchas de **bruma del Silencio** (cubos grises que trepan por la esquina de cada edificio, respiran y humean). La Melodía devuelve fuego y farolas, el Ritmo recoge las tablas, la Armonía la fuente, y cada canal se lleva dos manchas. Lo del lobby se cambia guardando lo de antes en atributos (`CampOrig_*`) y se repinta cada 3 s por el streaming.
- **Al curarse** (al volver a la plaza con un canal nuevo, nunca durante el prólogo ni la bienvenida): etapa a etapa, la llamarada con chispas, las farolas que se encienden una a una, la bruma que sube y se deshace en destellos, y una frase (`Story.CAMP_STEPS`, p. ej. "Algo vuelve a sonar en el Campamento: la fogata arde otra vez.").
- Visto con Play forzando la etapa 0 (los datos del dueño ya están en 4) y la curación 0→4 sin errores. Falta que el dueño diga si las heridas se notan lo justo.

### Fase D, tercera vuelta: sonido, animación, entorno y un plano más (13/11/2026, vista con Play) — SIGUE SIN DARSE POR TERMINADA

El dueño: "has avanzado en la cinemática pero hay que mejorar los sonidos y la calidad de animación, entorno y desarrollo, sigue detallando".
- **Sonido** (`AUDIO` en `StoryClient`): efectos de las librerías gratuitas oficiales (Pro Sound Effects y APM), comprobados en Studio: zumbido grave del vacío, coro oscuro (Coda y el Silencio), **la canción de Lira es una caja de música que se frena como si se le acabara la cuerda** cuando ella se apaga, campanillas al encenderse cada canal y en cada giro de la Línea, el fader arrastrado sobre la madera, golpe grave al llegar al fondo, un soplo al revés cuando Coda se deshace, viento del Silencio, latido (la chispa late **al ritmo real del sonido**, leyendo su volumen) y pasos de Aria sobre la madera. Todo pasa por un `SoundGroup` con reverberación de sala grande, y la música tiene un ecualizador: **se ahoga** cuando llega el Silencio y se abre cuando vuelve la Línea.
- **Animación** (el esqueleto, `Rig`): rodillas y codos (muslo + espinilla, brazo + antebrazo), al andar dobla la rodilla del paso, la cadera gira contra los hombros y arranca y frena con suavidad; quieto respira y reparte el peso; el faldón del abrigo y el delantal se quedan atrás al andar; de rodillas apoya **una rodilla en el suelo** de verdad; la cabeza mira con un poco de retraso y se ladea al hablar; cejas; cada paso avisa (`onStep`) para su sonido. **Coda con o sin capucha** (`setHood`): sin ella (antes del Fundido) tiene cara, pelo y ojos normales; con ella, sombra y ojos pálidos.
- **Entorno** (`decorate`): **la Partitura** (un pentagrama gigante tras las islas con notas que fluyen; el Silencio la congela, las notas se vuelven grises y caen; cuando vuelve la Línea, un tramo se enciende y echan a andar unas notas rojas), polvo en el aire, **lámparas colgantes con su haz de luz** (que se apagan cuando las alcanza la bruma), un **vúmetro de aguja** por canal, **cables** que cuelgan bajo la mesa y dos **altavoces** enormes cuyo cono late con la música.
- **Desarrollo**: plano nuevo **"El maestro y el alumno"** (8 s, recuerdo en tono cálido): Coda joven y sin capucha ajusta el fader de los graves, Aria se lo señala, la isla brilla y ella le pone la mano en el hombro; él la mira. "Aria le enseñó el oficio. Pronto, el alumno mezclaba mejor que la maestra." Así pesa su frase final. El prólogo dura ≈ 85 s.
- Para revisarla: el jugador lleva el atributo `StoryBeat` con el plano actual.
- Arreglos al verla: el fader del recuerdo se le metía debajo (ahora solo se mueve ±1,5); el primer plano de Aria salía de espaldas (la cámara se pone hacia donde ella va a mirar y ella se gira a esa cámara); su pelo y la luz de su mano brillaban demasiado.

### Fase D, cuarta vuelta: el guion, Coda de verdad y el Fundido como una película (14/11/2026, vista con Play) — SIGUE SIN DARSE POR TERMINADA

El dueño: "todavía tenemos que hacer una optimización y una mejoría en el guión como en el personaje malvado, ya que no tiene un lore adecuado, está mal diseñado y las animaciones cuando baja los sintetizadores se ve mal… desarrolla muy bien una historia… la ambientación teniendo en cuenta el guión, como si fuera una película".
- **Investigación y guion** (`GUION_PROLOGO.md`, raíz; documento de trabajo): la herida del villano explica pero no excusa, objetivo ≠ motivación, el prólogo enseña el punto sin retorno y siembra el final. Guion plano a plano (imagen, sonido, frase) y reglas de rodaje. **`LORE.md`**: "Coda, más a fondo" (su nombre, de niño bajo la Mesa, los auriculares que le regaló Aria, su caída en tres pasos, lo que quiere ahora: que nada se mueva, por eso persigue a la Línea sin saber que es la voz de su hija).
- **Coda rediseñado** (`buildCoda`, `Rig:setLook`): ANTES, abrigo azul noche de faldones (dos colas que ondean), chaleco verde azulado con botones de latón, camisa y pañuelo granate, solapas, barba corta y bigote, pelo, los **auriculares de latón al cuello** y su batuta; DESPUÉS (el Director del Silencio), el mismo cuerpo sin color, **capucha con pico**, cara en sombra con ojos pálidos, auriculares rotos, batuta partida y **cubos grises que le caen de los hombros como ceniza** (`aura`), que siguen saliendo aunque el mundo esté congelado.
- **El guion nuevo** (≈ 99 s): la Partitura → los canales → el maestro y el alumno → **Lira** (su luz baja de la isla de la Melodía y gira alrededor de su padre, que la dirige con la batuta; su canción es la caja de música) → **su voz se apaga** (parpadea y se encoge, la caja se tuerce; él empuja su fader por encima del tope, los pilotos se ponen en rojo y las otras islas tiemblan y pierden color, con arena, ventisca y humo) → **la súplica** (Aria le pone la mano en el hombro: "Ninguna canción es eterna, Coda. Déjala terminar." Él aparta la cara; ella retrocede) → **el Fundido** → el Silencio → la chispa → la Línea → Aria.
- **El Gran Fader** (lo que "se veía mal"): ya no arrastra un fader por el suelo andando de espaldas. Es una **palanca de latón en un atril de nogal** ("MAESTRO") al final de la Mesa: Coda dice su frase, **se sube la capucha** (y se le va el color), la agarra con las dos manos delante del pecho y la baja despacio doblando las rodillas; plano de tres cuartos con la luz roja de la palanca en la cara y plano lateral de cuerpo entero mientras baja.
- **El congelado**: al llegar abajo, **todo se para**: las partículas en el aire (`TimeScale` 0), las notas de la Partitura, las islas, los personajes, la cámara sin pulso; la música se corta en seco con un golpe grave. Solo la **última nota de Lira cuelga, roja**, al fondo. Luego el hielo se rompe: el Silencio sale de Coda (estallido de cubos), él queda dentro casi transparente con dos ojos pálidos, y la bruma rueda por la Mesa. El mundo sigue quieto hasta que **la Línea, en su primer giro, devuelve la Melodía** y todo vuelve a moverse.
- **Ambientación por escena**: cálido en el recuerdo, frío al perderla, gris en el Silencio, rojo la nota; tiempo en las islas (arena, ventisca, humo); la Línea sale del canal de Lira y cruza la Mesa hacia el Gran Fader sin pisar ningún fader; al final, detrás de Aria se ven el Gran Fader y el fantasma de Coda ("Yo le enseñé a usar ese fader…").
- **Optimización**: las islas van soldadas a una sola pieza (mecerlas mueve una pieza, no cientos), los pilotos solo se repintan si cambian, fuera las cuatro luces de los vúmetros, menos ceniza por segundo. Medido en Studio: 33-58 fps según el plano (con las capturas del MCP encima; lo más caro son los primeros planos con desenfoque).
- Para revisarla: el atributo `StoryBeat` del jugador dice el plano actual.

### Las PISTAS y sus GUARDIANES; la tienda con guardianes (14/11/2026, vista con Play)

El dueño dio su visión de la historia y la aprobó el mismo día:
`PLAN_MUNDOS_Y_GUARDIANES.md` (raíz). Siete planetas, las **Pistas**, unidos
por **el Pentagrama** al **Núcleo**; cada Pista tiene 4 guardianes que son
**skins de la tienda** (1 Mayor, el jefe, y 3 Menores); completar abre la
Pista siguiente y el perfecto da lo extra; **Fast Pass** que adelanta y
nunca da ventaja; primera publicación **solo con la Primavera**; los niveles,
más adelante, con el plan de Ruta de Ámbar.

- **`Pistas.luau`** (nuevo, compartido): las 7 Pistas (id, nombre, qué
  toca, color, zonas del lobby, Mayor, Menores, niveles y nivel del
  Guardián), el Núcleo (6 guardianes) y el Campamento (Morita y la Pareja de
  Gala, siempre a la venta). `Pistas.freed(progress)`: cada nivel completado
  libera a su Menor (el 1.º al 1.º…), el nivel del Guardián al Mayor; los
  del Núcleo, en el final. `Pistas.locked`, `Pistas.lockText`. Prueba
  `Pistas.spec` (las 36 skins, cada una en un solo sitio; niveles y zonas
  que existen; liberar; el servidor no vende un guardián enmudecido).
- **`Skins`**: `stats.freed` y `Skins.guardianLocked`; `Skins.buy` rechaza
  un guardián enmudecido ("Sigue enmudecido: libéralo en su Pista"). Lo ya
  comprado sigue siendo tuyo; las cuentas de prueba lo tienen todo.
- **`Offers`**: ya no pone guardianes de oferta.
- **La tienda (`SkinShop`)**: pestañas Destacado, **Líneas**, **Adornos**,
  **Guardianes**, Especiales, Lo mío (las estelas siguen quitadas desde el
  03/11). La portada destaca lo de la LÍNEA: el destacado del día es una
  línea o un adorno (no las casi invisibles), dos carteles "LÍNEAS" y
  "ADORNOS" con cuántos hay, y "MÁS PARA TU LÍNEA HOY" (4 líneas y 4
  adornos que cambian cada día); el cartel de los guardianes dice cuántos
  tienes despiertos. En Guardianes, el filtro es por Pista (fila que se
  desliza) y el orden, por Pista con el Mayor delante. Un guardián
  enmudecido: ficha con velo gris y "Enmudecido"; en la vitrina, una
  **estatua gris** (colores a gris, sin texturas ni luces); el botón dice
  "Aún en silencio" y debajo cómo liberarlo.
- Visto con Play como un jugador normal (quitando la cuenta de prueba solo en
  ese cliente). Pruebas 376/376 con Lune (377 en Studio), compila 257.
- **Pendiente** (anotado por el dueño): hacer **más accesorios para la
  línea**. Y lo que sigue del plan: el reloj del ritmo (H2), el prólogo
  nuevo (H3) y el mapa del Pentagrama con el Fast Pass (H4).

### Fase H2: EL RELOJ DEL RITMO y el Campamento que late (14/11/2026, visto con Play)

"Todo se mueve por la música" (PLAN_MUNDOS_Y_GUARDIANES.md, 8.5): un solo
reloj sabe en qué golpe va la canción que suena.

- **`Beat.luau`** (compartido): `Beat.TRACKS` con el tempo MEDIDO de las 6
  canciones de la plaza (tools/levels/tempo, sin darle a Probar: Slow
  Mornings 108,90; Coffee and Strings 93,72, que mide 187,4 y va a la
  mitad; September Jazz 81,10; Wooden Strings 77,40; Quiet Jazz Affair
  80,00; Late Afternoon 97,02; cada una con su primer golpe).
  `Beat.at`, `Beat.envelope` (el latido sube en el 6 % del golpe, sin
  destellar, se apaga antes del siguiente y el primero del compás pesa
  más), `Beat.register` (para una canción de nivel), `Beat.follow(sound)`
  y `Beat.state()` (`beat`, `pulse`, `strength`: 0 si no suena o la música
  está apagada en Perfil). Prueba `Beat.spec`.
- **`LobbyPulse.luau`** (cliente): las luces del Campamento suben hasta un
  35 % y los fuegos un 22 % en el golpe fuerte; solo lo que está a menos de
  160 studs de la cámara; lo lejano vuelve a su brillo. Late más cuanto más
  curado está el Campamento (Story.campStage: del 35 % herido al 100 %), y
  no toca lo que CampRestore tiene herido. Lo arranca `lobbyUI.campUpdate`
  (LineClient); `Beat.follow(lobbyTrack)` al crear la música de la plaza.
- Visto con Play: reloj a 80 BPM con Quiet Jazz Affair, farolas de 0,90 a
  ~1,1 y fogata de 10 a 11,5 en los golpes fuertes (253 luces y 25 fuegos
  en el Campamento).
- Lo usarán después el prólogo nuevo (H3: cortes en compás) y los menús.

### Fase H3: EL PRÓLOGO NUEVO, el universo de las Pistas (14/11/2026, revisado plano a plano con Play) — sin darlo por terminado

PLAN_MUNDOS_Y_GUARDIANES.md, 8.3. Lo que el dueño dijo del anterior: "no
veo tanto ambiente, no me siento bien enganchado" y, de la canción, "casi
no me gustó". Ahora (≈ 74 s + la espera del toque), casi sin frases:

1. **cosmos**: desde el Núcleo, a lo largo del Pentagrama; la cámara se abre
   de lado y se ven las siete Pistas en fila bajo una nebulosa.
2. **orchestra**: un plano por Pista con su Guardián Mayor en su estrado
   (Colibrí, T-Rex, Oso Polar, Fénix, Tucán, Grimorio, Astronauta), que
   salta con la música; chispas y campanillas.
3. **nucleo**: la Mesa desde el Pentagrama con la figura encapuchada al
   fondo; la mano en el Gran Fader; los ojos. La música se tuerce.
4. **fundido**: baja la palanca, congelado y silencio. Única frase de Coda.
5. **apagon**: la bruma del Silencio corre por el Pentagrama y apaga las
   Pistas una a una (golpe sordo, gris, luz fría) y encierra a cada
   guardián en cubos grises (estatua).
6. **caida**: una Nota roja se suelta y cae a la Primavera.
7. **sola**: la Nota late en el prado gris delante del Colibrí de piedra;
   "TOCA". Espera al jugador (14 s como mucho).
8. **color**: el toque devuelve la canción en su pico; el color corre por
   la Primavera desde la Nota, la Línea arranca y gira con el pulso, el hilo
   al Núcleo se enciende, la cámara se aleja y sale el título MIXING LINE.

- **La música**: "Changing Colours" (APM, Bruton, versión principal,
  `9043249362`), elegida MIDIENDO la forma de 9 candidatas: suave hasta los
  16 s, cima hacia los 46 s (ahí el Fundido), valle tranquilo (70-86 s) y la
  orquesta vuelve a los ~88 s (el toque). `Story.PROLOGUE_MUSIC`. Su pulso es
  suave: `Beat` tiene un modo `"loud"` que late con el volumen.
- **Piezas nuevas**: `PistaWorlds.luau` (los 7 planetas con su estrado; lo
  usará también el mapa H4; prueba `PistaWorlds.spec`), `LevelCovers.KIT`
  (las piezas de las portadas, compartidas). En `StoryClient`:
  `buildCosmos` (planetas soldados a una raíz, guardianes con LineSkins,
  hilos del Pentagrama, Notas que viajan), `greyPista`, `alongThread`, y los
  planos `cosmos…color`. Los planos de antes quedan en `Story.MEMORIES` para
  los RECUERDOS que se desbloquearán Pista a Pista.
- **El cielo**: un skybox de nebulosa (solo sus imágenes: el modelo público
  traía scripts escondidos y se borró sin usarlo) y la escena a MEDIODÍA SIN
  SOL (`ClockTime 12`, `Brightness 0`): de noche Roblox oscurece el skybox, y
  la niebla clásica lo tapa (`FogEnd` 100000 en el espacio).
- **Horario fijo**: los planos van a un reloj absoluto (no suman retrasos);
  la música arranca con el primer plano. Para revisar con capturas:
  atributo `StorySlow` del jugador (multiplica la duración; solo Studio).
- Arreglos vistos con Play: lo alto de cada planeta tapaba al guardián (se
  movió detrás del estrado), guardianes más grandes (escala 10), la Nota caía
  dentro del estrado, la Partitura vieja se confundía con el Pentagrama (se
  oculta), las NumberValue de los planos se borraban a medias (ahora cuelgan
  de la escena), el primer plano de Coda se metía en el atril.
- Pruebas 380/380, compila 262. **No se da por terminado**: falta que lo vea
  el dueño.

### La TIENDA DE CABAÑA, el diseño del dueño; y las líneas en 3D (14/11/2026, vista con Play)

El dueño mandó un paquete de diseño (`assets/tienda-cabana/`: documento
`diseno-tienda.md`, fondo y piezas en PNG con 9-slice, maqueta, modelo 3D).
Se usó la forma "piezas 2D": las 23 imágenes se redujeron a 1024 px como
máximo (lo que admite Roblox) y se subieron (`upload_image` del MCP con un
servidor local); sus ids están en `assets/tienda-cabana/ids_roblox.json`.

- **`SkinShop`, la capa `cabin`**: la tienda de siempre (comprar, ponerse,
  guardianes en silueta, buscar, vitrina 3D) vestida y recolocada en los
  rectángulos del diseño sobre el lienzo de 1280 x 720:
  arriba volver (`‹`), el cartel (sin letras, con "TIENDA" / "ELIGE TU LOOK"
  / "LOGROS" escrito encima), Títulos y las notas con su moneda y el `+`
  (abre la compra de notas: `ctx.openNotas`, nuevo en LineClient); las seis
  pestañas de madera (la elegida, de pergamino con brillo); a la izquierda el
  ARCO con la vitrina 3D de siempre sin su pedestal (el personaje, de pie
  sobre el pedestal dibujado; zoom según lo que se enseña) y la placa con el
  nombre; a la derecha el ESTANTE con 6 tarjetas por página (‹ ›), la
  cabecera con la sección y la página (en Guardianes, tocarla cambia de
  Pista) y el buscador; abajo la ayuda (rareza, tipo, descripción, nota),
  DETALLES (ficha grande con cómo liberarlo y los mandos de la vitrina),
  EQUIPAR (ponerse / QUITAR el personaje) y COMPRAR (verde; con el precio;
  apagado si no se puede). Mayúsculas que respetan las tildes. Los LOGROS se
  ven dentro del mismo marco.
- **Las portadas de las LÍNEAS** (el dueño: "cristal, plata, etc. se ven
  mal"): ya no son tres rectángulos planos; cada tarjeta lleva un
  ViewportFrame con la línea en 3D corriendo en zigzag sobre su camino
  blanco, un cubo por paso con `Skins.apply` (su material, sus rayas y sus
  degradados de verdad).
- Visto con Play (como jugador normal y con la cuenta de prueba). Compila.
- `TAREA_PARA_OTRO_CLAUDE.md` (raíz): encargo para el otro Claude del dueño
  (12 adornos nuevos con el formato exacto de `LineLook.DECOS` y las fichas
  de historia de los 36 guardianes y las 7 Pistas). Pendiente de que vuelva.

### Fase H4: el MAPA DE LAS PISTAS, abrir Pistas y el Fast Pass (14/11/2026, vista con Play)

- **`Pistas.luau`**: `NOTES_PRICE` (4.000), `levelsOf`, `pistaOfLevel`,
  `ready`, `complete`, `owned`, `open` (la Primavera siempre; las demás al
  COMPLETAR todos los niveles de la anterior, o compradas), `nextLocked`,
  `buy` (con notas) y `grantPass` (Fast Pass "siguiente" o "todas", sin dar
  dos veces el mismo recibo). Lo comprado vive en `progress._pistas`.
  Pruebas en `Pistas.spec` (abrir, comprar, Fast Pass).
- **Servidor** (`ProgressService`): remoto `BuyPista` (notas), el Fast Pass
  en `ProcessReceipt` (`Config.fastPass`: 0 = aún no se vende; precios
  propuestos 149 y 449 R$; crearlo necesita el permiso del dueño) y una
  corrida de una Pista cerrada no da progreso (las cuentas de prueba sí).
- **Pantalla de niveles** (`LevelSelect`): debajo de la tira, EL PENTAGRAMA:
  las 7 Pistas en fila (punto de su color; cerrada con candado; sin niveles
  "· pronto") y "Más" (todos). Tocar una enseña sus niveles
  (`worldFilter = "pista:<id>"` en LineClient). Cerrada: la ficha tapa JUGAR
  y dice qué falta, con "♪ 4.000" y "Fast Pass · pronto". La portada se
  bajó un poco para que quepa.
- Visto con Play: la fila y la ficha de Pista cerrada funcionan. Quedó un
  arreglo sin ver (la fila salía desplazada porque el hilo contaba como una
  ficha más) porque Studio se reinició y Rojo dejó de sincronizar.

### Los 102 ADORNOS NUEVOS y las FICHAS DE HISTORIA (14/11/2026, del otro Claude del dueño, vistos con Play)

El encargo de `TAREA_PARA_OTRO_CLAUDE.md` volvió con 102 adornos (en vez de
12) y las fichas de los 36 guardianes y las 8 Pistas. El dueño: "deja todos
los adornos que hizo".
- Revisados con un simulador en Lune: cargan sin errores, 8-57 piezas cada
  uno, ningún adorno choca con los de antes. Seis ids de la tienda chocaban
  (abeja, lava, cometa, aurora, arcoiris, confeti): llevan `_adorno`.
  Precio máximo 700 (la regla del 03/11 para adornos; se rebajaron 13).
- `LineDecosExtra.luau` (cliente): los 102 dibujos; `LineLook` los añade a
  `DECOS` con sus mismas piezas. `SkinsAdornos.luau`: sus fichas; `Skins`
  los añade a la lista. `GuardianLore.luau`: las fichas de historia; la
  tienda las enseña en DETALLES (enmudecido: lo que le pasó; libre: lo que
  recuerda).
- Pruebas 382/382, compila 265. Vistos con Play tras reconectar Rojo: la pestaña Adornos con 20 páginas, la Corona de teclas en la vitrina y la ficha de historia del T-Rex en DETALLES.
- (H4, después de reconectar Rojo) la fila del Pentagrama ya sale centrada y
  entera; el Desierto enseña sus 4 niveles (Caravana, Persecución, La
  tormenta, Ruta de Ámbar).

### El PAQUETE "ui-juego" del dueño en el menú, y la bienvenida nueva (14-15/11/2026, visto con Play)

El dueño mandó un sistema de diseño entero (zip `ui-juego`, copiado en
`assets/ui-juego/`: `diseno-ui-juego.md`, 57 piezas PNG, 53 iconos de línea
y las maquetas de cada pantalla) "para mejorar algunas que tenemos.
Adaptarlas lo mejor posible".
- Las 109 imágenes están subidas a Roblox: ids en
  `assets/ui-juego/ids_roblox.json`. `panel_principal`, `fila_lista` y
  `fondo_menu` se encogieron a 1024 px para subirlas (sus recortes 9-slice
  escalados están en `UISkin`).
- **`UISkin.luau`** (cliente): ids, recortes y sombras de cada pieza, los
  colores del paquete (`UISkin.C`) y Fredoka para los títulos.
  `UISkin.image` (una pieza con su sombra por fuera), `UISkin.icon`,
  `UISkin.skinTile` (viste una pastilla de `UI.tile` con un botón del
  paquete: primario/secundario/fantasma/destructivo, con su icono y su
  pieza "presionado"; `UI.retint` ya no la toca) y `UISkin.frame` (una
  pieza DETRÁS de un panel que ya existe, siguiéndolo; para listas que se
  desplazan y la barra con UIListLayout). Las piezas van a la mitad de la
  maqueta (`UISkin.K = 0.5`).
- **El menú** (`MenuArt`, rehecho por fuera, misma API): fondo
  `fondo_menu` con luz y chispas de oro; tu chip ARRIBA AL CENTRO
  (`hud_pildora`, cara con aro de oro, "Solo tú en el servidor"); "Plaza"
  secundario con su casa; Comunidad, Récords y Perfil dentro del PANEL
  PRINCIPAL (filete dorado y tachuelas); la barra de pestañas
  `barra_pestanas` con iconos de línea, la elegida con
  `pestana_seleccionada`, texto en oro e indicador. El chip y Plaza se
  encogen en pantallas bajas (`UI.fit`).
- **Niveles** (`LevelSelect`): el lienzo dentro del panel principal; JUGAR
  es el único botón dorado (con su ▶ y el aro de "tócame" en oro); Guía y
  Línea, fantasmas con sus iconos. El lienzo puede encogerse hasta 0,3
  para no salirse del panel en pantallas muy bajas.
- La paleta del menú (`UI.paletteFor`) usa el crema y el oro del paquete.
- **La bienvenida** (`Welcome.luau`, 15/11): el dueño: "cuando sale tu
  nombre grande en la pantalla se me hace innecesario, no agrega nada;
  mejor un efecto en pantalla no tan abusivo para cuando ya entres". Ya no
  hay franjas de cine ni nombre: una luz de oro en los bordes y la línea
  coral que traza un zigzag corto encima de JUGAR, late y se apaga (2 s,
  no tapa nada ni pide tocar).
- Visto con Play: Niveles, Perfil y Récords con el diseño nuevo; la
  bienvenida nueva. Pendiente para otra vuelta: la Comunidad y el Editor
  con más piezas del paquete (filas, tarjetas de dato, interruptores), el
  HUD del lobby (`hud_panel`) y los iconos del paquete en las cifras del
  Perfil.

### Fuera los amigos que paseaban por el parque (15/11/2026, visto con Play)

El dueño, después de publicar el paquete de UI: "quites los npc de tus
amigos y eso, pero no quites la cueva, que la usaremos para después. De
hecho si podemos mejorar el estilo de la cueva mejor, pero después".
- `Config.friendNPCs = false`: el servidor ya no arma los avatares de los
  amigos ni los visitantes (`LobbyService.buildFriends`) y el cliente no
  arranca `LobbyNPCs`. El código sigue (con true vuelven).
- La cueva (la roca con su puerta por donde salían, `Lobby`) se queda tal
  cual. PENDIENTE para después: mejorar su estilo.
- Los noobs de las zonas de animales (`LobbyFauna`) siguen: no son amigos.
- Visto con Play: no sale ningún amigo, sin errores; pruebas 383/383.

### Segunda tanda del paquete ui-juego y los corazones con Robux (15/11/2026, vista con Play)

El dueño respondió: el PRÓLOGO queda APROBADO; crear los productos de Robux
del Fast Pass y de los corazones "con esos precios"; seguir con las
interfaces, por tandas.
- **Comunidad** (maqueta 05): "Comunidad" y su frase a la izquierda, tres
  carteles (`tarjeta`; el del centro `tarjeta_punteada` en oro, "Tu nivel
  aquí" con "Ir al Editor").
- **Editor** del menú: la lista dentro del panel principal y sus botones
  con las piezas del paquete (`UISkin.dressButtons`: Nivel nuevo dorado;
  Copiar y Borrar, fantasmas; el resto, secundarios).
- **Perfil** (maqueta 08): cada cifra con su icono de línea (partidas,
  bandera, caída, corona, nota, logros, fuego, fama) y la cifra en Fredoka;
  los ajustes con botones del paquete (la barra de la música, igual).
- **HUD del lobby** (maqueta 02, `MenuArt.dressLobby`): tu tarjeta en la
  pieza oscura translúcida (sobre el mundo, sin madera), las notas en una
  pastilla oscura con su "+" de oro, las diez pastillas como botones de
  icono oscuros con iconos de línea (Premium en oro), JUGAR dorado y
  "Explora el parque, o toca JUGAR" en su píldora.
- `UISkin`: `skinButton` (botones de UI.button: el texto pasa a una
  etiqueta sobre la pieza), `dressButtons`, `iconTile`; las piezas de los
  botones se afinan según su alto.
- Pausa y resultados NO se tocan: el paquete no los trae y siguen "como el
  original" (pedido del 05/11).
- **Corazones con Robux** (`Config.heartsRobux`, 1 a 19 R$ y 5 a 79 R$:
  el mismo valor que con notas): el servidor los da en `ProcessReceipt`
  (sin pasar del tope de 10, sin dar dos veces el mismo recibo) y el
  puesto de corazones enseña los botones de Robux cuando el producto
  existe. Continuar no cuenta para récords (ya era así).
- **Los productos** (Fast Pass 149/449 y corazones 19/79): la API de Roblox
  sí deja crearlos, pero pide la imagen y solo sube archivos de carpetas
  aprobadas por el dueño (Assistant Settings → MCP Permissions). Los
  iconos están hechos en `assets/productos/` (oscuros con filete de oro y
  el icono de línea). En cuanto el dueño apruebe esa carpeta, se crean y
  sus números van a `Config.fastPass` y `Config.heartsRobux`.
- Pruebas 382/382, compila 266.

### Tercera tanda del paquete ui-juego (15/11/2026, vista con Play)

Publicado antes de empezar (versión 757, con los amigos ya quitados). El
dueño pidió que yo aprobara la carpeta de subidas en su lugar: no se hizo,
porque es un permiso de seguridad que decide qué puede subir Claude; lo
aprueba él cuando esté en la laptop.
- **El grupo "Creador"** (maqueta 02): Editor, Revisar, Mapear y Dueño se
  recogen en un botón "Creador" (icono de oro) que abre su barra al lado,
  en la pieza `hud_panel` (`MenuArt.dressLobby`, `lobbyUI.creatorTools`).
  Solo si hay dos o más herramientas.
- **Tienda Premium**: las pestañas de la izquierda con iconos de línea y la
  elegida en la pieza clara de pestaña (`UISkin.railTab`; `UI.retint` pone
  el atributo `SkinOn` en las pastillas vestidas), comprar en oro y "Tuyo"
  fantasma, la X redonda del paquete y las notas en su pastilla oscura.
- **Puesto de corazones**: el panel principal con filete dorado, comprar
  con notas en oro, con Robux en secundario y Cerrar fantasma.
- Ofertas no se toca: ya es casi igual a la maqueta 01. Los logros viven en
  la tienda de cabaña, que tiene su propio diseño del dueño.
- Pruebas 382/382, compila 266.

### LAS OFERTAS, quinta versión: el diseño "ofertas-ui-v2" del dueño (15/11/2026, visto con Play)

El dueño mandó un diseño nuevo y completo ("lo quiero ver aplicado ya, y
bien aplicado respecto a nuestros datos reales"), copiado en
`assets/ofertas-ui-v2/` (diseño, maquetas, piezas, arte 3D y sus scripts
de ejemplo); 34 imágenes subidas (ids en `ids_roblox.json`). No se
instalaron sus scripts (traían su propia economía): se rehízo
`OffersUI.luau` con sus medidas exactas (`BOTON`/`PANT`, diseño de
1920x1080) sobre lo nuestro:
- **El cofre del ritmo** (HUD, arriba a la derecha): disco con aro de oro,
  cofre que rebota al pulso del lobby (`Lobby.BEAT_BPM`), cinta "OFERTAS"
  y reloj. Tanda no vista: tapa entreabierta, rayos (3 vueltas), halo que
  respira 3 veces, sello con cuántas hay y "¡Oferta nueva!" 3 s. Menos de
  1 h: cinta y reloj en oro.
- **La pantalla** crece desde el cofre (morph), con velo, desenfoque
  (`BlurEffect` en Lighting, se quita al cerrar), viga, letrero que cae y
  se balancea, el HÉROE (1.ª de Robux de `Offers.current`: arte según el
  producto, rayos que giran, pedestal, sello de cera con el extra real,
  cinta, "CAMBIAN EN" y el único botón dorado), la TARJETA DE ARCO (2.ª de
  Robux), el TICKET del regalo diario (= el cofre diario: `GetDaily` y
  `lobbyUI.openChest`; reclamado: sello y "En 17 h") y la REPISA "CON
  NOTAS" (los 3 diseños rebajados en 3D, de pie, con su etiqueta colgante:
  precio, antes tachado y descuento; "¿Seguro?" y compra; los tuyos con el
  sello verde TUYA). Cerrar con la X, Esc o B; el HUD de la plaza se
  esconde mientras está abierta.
- Lo que no es real no sale: sin precio "antes" (no hay producto normal
  con el que comparar), sin vitrina de edición limitada (no hay stock real)
  y sin pack inicial. Los precios de Robux se confirman con
  `GetProductInfo`. La celebración al comprar es la de siempre.
- Reducir movimiento (`GuiService.ReducedMotionEnabled`): sin tweens.

### La tienda en pantallas anchas (15/11/2026, vista con Play)

El dueño: "la tienda se ve apiñada y no aprovecha todo el espacio de la
pantalla; arréglalo sin dañar o estirar feo el modelo". En pantallas más
anchas que 16:9 (móvil acostado) el lienzo de la cabaña se ensancha hasta
2,2:1 (`wide` en SkinShop): la imagen de la cabaña va en tres trozos
(`ImageRectOffset`) y solo se ensancha una franja lisa del centro
(pergamino y tablas, x 544-608 de la imagen de 1024); el toldo se tapa con
un mosaico de sus picos; la fila de arriba (cartel, pestañas, notas) se
reparte; lo de la izquierda (arco, mostrador) se queda y lo de la derecha
se desplaza; y la repisa gana columnas de fichas (4 o 5 en vez de 3, la
página tiene `cols * 2`). En 16:9 todo queda como antes. Y las fotos de
las fichas, sobre fondo claro de pergamino (el dueño: "me siguen molestando
los fondos negros").

### El fallo de la vaca: montar se ve también desde fuera (15/11/2026)

Lo vio el dueño: "montando una vaca, los demás te ven montando en el
aire". Los animales son de cada cliente (LobbyFauna): al montar, tu
personaje sube y en tu pantalla el animal va debajo, pero en las de los
demás no había nada. Ahora:
- `AnimalTasksClient` avisa al montar y al bajarse (remoto `Mount`).
- `ProgressService` pone en el jugador el atributo `Riding` con la especie
  (solo caballo, mustang, camello, elefante y reno; se borra al
  reaparecer).
- `MountsClient` (cliente, nuevo) dibuja ese animal (`LobbyFauna.mountModel`)
  bajo cada OTRO jugador que monta, a ras del suelo (`Lobby.groundY`),
  mirando hacia donde mira y con un trote suave al andar.
- Comprobado en Play que el modelo sale bien bajo un jinete; con dos
  jugadores de verdad falta verlo (Studio con un solo jugador).
- (15/11/2026, después) **LOS CUATRO CONCEPTOS del botón**, al azar en
  cada sesión (el dueño: "que todos los conceptos se vayan variando, cada
  que entras puede tocar uno, para aprovechar el trabajo"): A letrero
  colgante (se balancea ±4°, reloj en etiqueta colgada, asoma el regalo),
  B cofre del ritmo, C medallón de cera (nota de oro en el sello, rayos que
  giran, cinta roja `cinta_roja` subida; golpe de sello) y D caja musical
  (se aplasta y estira al pulso; salen corcheas). El elegido queda en el
  atributo `Concept` del botón. Vistos los cuatro con Play.

### La cueva, rehecha (15/11/2026, vista con Play)

El dueño: "no quites la cueva, la usaremos para después; si podemos mejorar
su estilo, mejor". La roca de la puerta de los amigos (`friendDoor` en
`Lobby.luau`) era un montón de bloques grises girados al azar. Ahora es una
colina de piedra ESCALONADA en bloques ordenados (voxel, como el resto del
lobby; piedra cálida en tres tonos), con musgo en cada escalón y en las
esquinas, un borde de musgo y lianas que cuelgan por el frente, piedras
sueltas al pie y una ENTRADA DE MADERA (postes con sus pies, dintel,
alero y riostras) que enmarca la puerta redonda de siempre (`FriendDoor`
con su bisagra, que sigue igual para cuando se use). El farolito pasa al
lado de la entrada. Pruebas 382/382.

### La TIENDA PREMIUM v3 del dueño (15/11/2026, vista con Play)

El dueño mandó dos paquetes nuevos ("necesito que añadas esto ya"):
`ui-juego-v3` (HUD y menús como escenario) y `tienda-premium-v3`
(escaparate ilustrado), copiados en `assets/`. 103 imágenes subidas (ids en
`ids_roblox.lua`; las repetidas con las Ofertas dan el mismo id). Primera
tanda: LA TIENDA PREMIUM.
- Sus módulos van en `DancingLine/UIv3`: `Kit3` (su constructor, con un
  arreglo: los textos se ensanchan un 40 % y encogen en una sola línea,
  porque FredokaOne es más ancha que la letra de las maquetas) y
  `TiendaConfig` (su config con nuestros ids).
- `PremiumShopV3.luau` (cliente) monta sus páginas tal cual pero con
  NUESTROS datos (las suyas eran de ejemplo) y adapta las maquetas
  (`adapt`): Pack Premium 249 R$ y VIP 299 R$ (pases reales; "Tuyo" si los
  tienes); Potenciadores: Notas x2 y Suerte de pesca x3 (30 min, 49 y
  39 R$; el ACTIVO con el tiempo real; fuera la tercera poción);
  Accesorios: los tres del Pack (Corona en el maniquí, Alas y Nebulosa en
  el estante; equipar o ir al Pack; fuera lo que no vendemos); Títulos: los
  nuestros (tuyos → Equipar, de notas → ♪ precio con BuyTitle, el resto en
  la placa apagada con cómo se consigue); Notas: 500 / 1500 / 5000 (59,
  149, 399 R$) con el extra calculado de verdad (+19 % y +48 % sobre el de
  500). La revelación del Pack al comprarlo. Misma API que la tienda
  anterior (`PremiumShop.luau` sigue ahí): LineClient solo cambia el
  `require`.
- (después) El dueño: "veo que quitaste algunos diseños, déjalos pero sin
  nada que comprar o interactuar, y luego trabajamos en crear más
  productos". La tercera poción, el cofre de 3000 notas y los accesorios
  que no vendemos (aura, halo, capa, gafas, estela) vuelven al escaparate
  con "Pronto" y no hacen nada al tocarlos (`pronto = true` en los datos).

### El HUD v3 de la plaza (15/11/2026, visto con Play)

`HudV3.luau` (cliente; `DancingLine/UIv3/Kit3Juego` + `JuegoConfig`)
construye el HUD de la maqueta 01/02 dentro del HUD de la plaza: la
tarjeta (tu cara de verdad en el disco de madera, nombre en el tablón,
título en la cinta morada, notas con "+" y corazones al día), los seis
botones-objeto (Tienda, Premium, Logros, Récords, Comunidad, Perfil),
CREADOR con su bandeja (Editor, Revisar, Mapear, Dueño; solo los que
tienes) y JUGAR de héroe (emblema, halo, rayos lentos, late cada 4 s). Lo
de antes se esconde pero sigue debajo: cada botón nuevo llama a lo que
hacía su pastilla (`UI.tile` guarda su `onClick` en `UI.actions`). El
Cofre de las Ofertas sigue igual. Pruebas 382/382.

### Las pantallas v4 de Grok (16/11/2026, sin ver aún con Play)

El dueño pasó los 10 paquetes v4 que respondían a `ENCARGO_GROK_UI.md`
(kit universal, resultados, celebraciones, diario, carga, minijuegos,
animales, iconos, diálogos). 266 imágenes subidas (ids en los configs de
`DancingLine/KitV4`). El kit: `Kit3` (con el arreglo de textos de v3),
`BitmapText` + `FuenteMaderaOro` (títulos tallados en oro o crema),
`PantallaV4` (abrir, texto, imagen, barra, cerrar). Todas comparten la capa
`PantallasV4` (DisplayOrder 25; la crea LineClient o `LobbyGames.v4Layer`).
Regla de siempre: datos reales; lo que no tenemos, no sale.
- **Fin de nivel y pausa** (`ResultadosV4`): mismos botones que antes
  (Reintentar, Continuar con corazón, Siguiente nivel, Menú; Reanudar,
  Reiniciar, Salir, Guía, Música). Perfecto solo si el nivel tiene diamantes
  y los cogiste todos; sin tiempo, "—".
- **Celebraciones** (`CelebracionesV4`): logros, el cofre con su racha, el
  desafío y los premios de los minijuegos; si falla, la tarjeta de antes.
- **Diario** (`DiarioV4` en `lobbyUI.openDaily`): el desafío de hoy, el top 5
  de hoy en puntos, la racha y el calendario del cofre con lo que de verdad
  da (`Daily.CHEST`: 50…500 notas; el 7.º, +3 corazones), no "+25" de la
  maqueta.
- **Carga** (`Loading.client.luau`): encima de la de antes (que queda de
  respaldo) el campamento pintado a pantalla completa (3x2 piezas, se
  recorta como Crop), el logo tallado (2 piezas), la barra de madera con la
  cabeza de la línea y el único botón dorado ENTRAR. Mismo aviso de
  fotosensibilidad, mismo progreso y `LoadingDone`. Los consejos son los
  nuestros (los del paquete hablaban de notas largas y "Perfecto").
- **Menú de animales** (`AnimalesMenuV4` en `AnimalTasksClient`): caballo,
  vaca, oveja y perro, con solo las acciones que ese animal tiene (nuevo
  `ocultas`); si le falta la acción dorada, el menú de antes. Sin esperas
  ni "hecho hoy" (el servidor aún no los manda).
- **Minijuegos** (`MinijuegosV4` en `LobbyMinigames`): tarjeta "Cómo se
  juega" (Eco del ritmo y Baldosas locas, con nuestro título y premio), la
  cuenta 3-2-1 y ganar/perder (también el laberinto) con lo que hiciste y el
  premio del servidor. Al salir a un nivel no se abre (`self.quiet`).
  FALTA: la barra superior en juego (`MJ.hud`) y la Pesca (está en
  LobbyGames); la lluvia de notas no tiene diseño v4.
- **Diálogos** (`StoryClient.buildOverlay`): el prólogo está aprobado, así
  que solo se viste: caja de pergamino, placa de latón para el nombre,
  franjas de cine y sombra tras los subtítulos. Coda sigue en 3D.
  `DialogosV4` (secuencia, cine, capítulo) queda listo para lo nuevo.
- **Iconos** (`IconosV4Config`): 105 iconos blancos que se tiñen; ya los usan
  las pantallas v4. Cambiar con ellos los iconos viejos (`Icons`) queda para
  otra tanda.
- OJO con `tools/edit/patch.luau`: cada bloque `<<<` necesita su propia
  línea `@@@ ruta` delante; sin ella, el bloque se ignora sin avisar.
Pruebas 382/382, compila 292.
- Visto con Play (16/11): la carga v4 y el diario v4 funcionan con datos
  reales. Arreglos: la regla del desafío va CORTA en el sello rojo
  (`lobbyUI.shortRule`: "SIN CONTINUAR", "14 DIAMANTES"...) y se ajusta en
  dos líneas; el día 7 dice "+500" (los corazones ya van dibujados); y el
  HUD v3 de la plaza se aparta mientras haya una pantalla v4 con velo
  (`HudV3`, mira la capa `PantallasV4`), porque el JUGAR grande asomaba.
- (16/11) El dueño: en la pantalla de inicio "solo sirve la Tienda". En
  Studio con ratón funcionan todos, así que es del MÓVIL: el joystick
  táctil de Roblox (TouchGui, abajo a la izquierda) quedaba por encima del
  HUD y se comía los toques de Logros, Récords, Comunidad, Perfil...
  `DancingLineHUD` pasa a `DisplayOrder = 1`. Falta que el dueño lo
  confirme en el móvil.
- Vistos con Play (16/11, segunda vuelta): fin de nivel (¡Casi!, Reintentar,
  Continuar, Menú), pausa (Continuar reanuda), menú de animales (perro:
  comer, acariciar, traer pelota; acariciar funciona), minijuego (tarjeta,
  cuenta y resultado) y la caja de diálogo del recorrido. Arreglos: el
  fin de nivel ya no enseña el "récord 30 ms" de la maqueta (pone
  "precisión" si no hay récord previo); en el menú de animales los rótulos
  sueltos "FAROLILLO / Evento" se ocultan sin evento (y con evento llevan
  su nombre); en el resultado del minijuego se oculta la cuerda de "Tu
  mejor" cuando no hay marca. Sin ver aún: las celebraciones.

### Los menús v3 del dueño (16/11/2026, vistos con Play)

`MenusV3.luau` (cliente) monta las cinco pantallas del paquete
`ui-juego-v3` (`UIv3/JuegoConfig`, `C.Pantallas` y `C.Capas`) ENCIMA del
menú de siempre, con nuestros datos: `home.showTab` las abre y se cierran
al salir del menú (jugar, la plaza, el editor).
- **Niveles**: el diorama del mundo del nivel (primavera, ámbar,
  escarcha, fragua) en el escenario; nombre, zona, descripción, estrellas
  de dificultad, duración, BPM, diamantes, coronas, sello con el % y el
  récord de verdad; postales de 4 en 4 con flechas; JUGAR (si la Pista
  está cerrada lleva al de siempre, que lo explica); Guías y Línea.
- **Récords**: el podio con el récord que guarda el servidor (el mejor de
  cada nivel); los puestos 2 y 3 quedan vacíos porque no hay más datos.
  "TU MEJOR": tu precisión si el récord es tuyo; si no, hasta dónde
  llegaste. Sin récord: "Sé el primero" con el nombre del nivel.
- **Comunidad**: las vitrinas "Pronto" y "Ir al Editor".
- **Editor**: los 3 niveles guardados más recientes como planos (Editar,
  ▶, ⋯ con Hacer oficial / Enviar a revisión, Ver código y Borrar con
  confirmación), y Crear nivel. El banco se resubió (el id viejo salía en
  blanco).
- **Perfil**: tu avatar de verdad en el pedestal, logros, coronas,
  diamantes, fama, partidas, completadas, caídas, notas, racha; Guía y
  Música (de 25 en 25).
- Lo que estas pantallas no tienen sigue en el menú de siempre, con un
  chip: "Las Pistas", "Abrir un código", "Ver todos (N)" y "Más ajustes".
- `player:GetAttribute("UIState")` dice el estado del cliente ("lobby",
  "menu"...), para depurar: el dueño vio botones de la plaza que no
  respondían y aquí salió una vez (la plaza a la vista con otro estado),
  sin repetirse.

### Los animales voxel de Grok y sus animaciones (16/11/2026)

El dueño pasó tres paquetes de Grok: los lotes 1 y 2 de animales voxel (62
especies, hojas en `assets/animales-voxel/`) y el pack de animaciones
(`PLAN_ANIMACIONES.md` en esa carpeta). Van en `DancingLine/Animales`:
`AnimalesData` (geometría y esqueleto, "rig v2"), `ConstruirAnimal` (el
modelo: Raiz anclada + Motor6D por grupo), `AnimalAnimator` (el motor:
capas base/acción/aditiva, respiración, parpadeo, mirar al jugador, LOD) y
`Clips/<especie>` (1696 clips horneados).
- `LobbyFauna`: solo cambian el CUERPO y la POSE. La IA de siempre se
  queda; `voxelPose` le pasa al motor dónde está el animal, su velocidad y
  su giro, y traduce las acciones de la IA (sentarse, dormir, olfatear...)
  a clips con `accionLobby`; al acabar, `despertar`/`levantarse`. Vuelan
  en círculo con `medio = "aire"`, los koi nadan, montado con `montado`.
  Los lejanos (LOD congelado) se colocan aquí cada segundo para que no se
  queden escondidos. El noob sigue con su cuerpo. Si algo falla, el
  cuerpo de antes.
- Tareas (`AnimalTasksClient.clip`): dar de comer = `comer_mano`,
  cepillar = `feliz`, esquilar = `esquilada`; caricia = `feliz`.
- Para montar se usa `backHeight` del modelo (el lomo de verdad).
- Visto en Studio: 202 animales voxel en el parque, ninguno bajo tierra,
  modelos como en las hojas. Falta verlos moverse de cerca con calma.

### Lo que faltaba de la v4 (16/11/2026, visto con Play)
- **Barra de los minijuegos en juego** (`MinijuegosV4.hud`): el Eco del
  ritmo (ronda, la secuencia con formas, TU TURNO; sin vidas porque este
  juego no las tiene), las Baldosas (aciertos y ronda N/20, racha) y el
  laberinto (tiempo hacia arriba). Un adaptador en `show()` de
  `LobbyMinigames` lee el estado real de cada juego. Los rótulos de la
  maqueta que no son nuestros se cambian (`api.cambiar`, `api.visible`).
- **La Pesca v4**: peces de la sesión, el tiempo que queda para tirar
  mientras pica, estado, la aguja y la zona dorada de verdad, el sello
  "¡PICÓ!", y el botón grande que lanza o tira (se toca, no se mantiene);
  sin "captura %" (este juego no la tiene).
- **Celebraciones** vistas: el banner de logro baja si hay una barra de
  minijuego arriba; la tarjeta dura 3,5 s (2,6 era poco para leer). Fallo
  arreglado: los círculos de la racha salían rotos al cambiar de dibujo
  (la pieza de latón con el corte en 9 de la dorada). `P.imagen` ahora pone
  el recorte de SU pieza, así no pasa en ninguna pantalla v4.
- El HUD de la plaza también se aparta mientras hay barra de minijuego.

### Segunda vuelta a lo de Grok (16/11/2026, lo pidió el dueño; visto con Play)
- **Niveles v3 con NUESTRAS islas dinámicas**: la imagen del diorama de
  Grok se esconde y en el escenario va un visor (`MenusV3`, "Isla") donde
  `LevelSelect.buildDiorama` arma la isla del nivel (con su portada) y la
  cámara gira despacio, como antes. Todo lo demás, el diseño de Grok.
- **Nada del menú de antes**: "Más ajustes" del Perfil es el tablón de
  Grok (Calibrar con tu retraso, Modo oscuro, Ver el prólogo, iconos v4) y
  la calibración sale ENCIMA del menú v3 con un velo; "Las Pistas" es un
  tablón con las 7 (pronto / cerrada) y "Todos los niveles"; con la Pista
  cerrada, JUGAR ofrece abrirla con notas o Fast Pass; "Abrir un código"
  es un tablón con su caja y botón dorado; el Editor pasa de 3 en 3 con
  flechas (todos tus niveles); "Enviar a revisión" elige la dificultad en
  un tablón (o retira si ya está en revisión).
- **Fondo**: la pared de tablones entera sobre un marrón cálido (antes
  casi negro) y la viñeta más suave.
- **Animales**: la montura que ven los demás es el animal voxel con sus
  clips de montar (`LobbyFauna.voxelMount`); el susto al huir
  (`asustado`) y menear la cola cuando está contento (`menear_cola`).
  Comprobado con Play: los cercanos se animan y caminan.
- Récord con nombres largos recortado ("…"); el icono del juego de Grok
  (1024 y 512) está en `assets/branding/icono_juego_v4_*.png` para ponerlo
  en Creator Hub.

### Los botones de inicio que no respondían: la causa de verdad (16/11/2026)
`UI.actions` (lo que hace cada pastilla, que el HUD v3 llama por su
nombre) era una tabla de CLAVES DÉBILES con botones como clave. En Roblox,
Lua puede soltar la clave de una instancia viva cuando nadie más guarda su
referencia: al pasar el recolector, Logros, Récords, Tienda… se quedaban
sin acción y no hacían nada, sin error. Iba y venía; en el móvil (menos
memoria) casi siempre. Reproducido en Studio con el atributo `UIState`
("lobby" y aun así no abría). Arreglo: tabla normal y cada entrada se
borra al destruirse su botón (`UI.setAction`). Mismo arreglo en las otras
tablas débiles con instancias: `Kit3` (las tres copias: el orden de
capas), `UI.bind` (el tema), `Icons` (etiquetas vigiladas), los avisos
del Editor y `BitmapText` (las opciones de cada título).
Además, la columna de botones del HUD es hasta un 30 % más grande (sin
salirse por abajo) y va por debajo de los botones de Roblox de arriba.

### Los animales: tamaño, parpadeos y ojos (16/11/2026, lo vio el dueño)
- **Tamaño realista** respecto al avatar (~5 studs ≈ 1,75 m):
  `LobbyFauna.VOXEL_TALLA` (vaca 4,8, caballo 6, elefante 9, jirafa 13…);
  solo se agranda, los pequeños ya están exagerados para verse.
  `ConstruirAnimal.construir(..., escala)` escala piezas y articulaciones;
  `AnimalAnimator` escala las traslaciones de los clips y divide la
  velocidad por la escala (pasos más largos, no patinan). El lomo para
  montar (`BackHeight`) también.
- **Sin parpadeos de texturas**: 39 piezas finas en 15 especies (la mancha
  de la frente de la vaca, ojos de la gallina, pies, rayas…) tenían su cara
  en el mismo plano que otra pieza; `ConstruirAnimal` las detecta y las
  saca 0,012 hacia fuera (manda la pieza más grande).
- **Ojos invisibles de lejos**: el parpadeo encoge los ojos al 15 % y solo
  se calcula de cerca (LOD < 35 studs); si un animal se alejaba con los
  ojos cerrados, se quedaban así. Ahora, de lejos, se abren.

### Los animales, tercera vuelta (16/11/2026, lo pidió el dueño)
- **Manadas a su aire**: al cambiar el destino, cada uno reacciona con su
  retraso (0–2,6 s), va a su velocidad (×0,82–1,15), hace su curva y su
  sitio en el grupo se mueve un poco; parados, cada uno pasta y hace sus
  cosas (`startAction`) a su ritmo. Medido con Play: seis cebras
  recorrieron de 44 a 59 studs en 6 s (antes, lo mismo todas).
- **Dormir es dormir**: el motor dejaba "dormido" puesto para siempre
  (solo lo quitaba su cerebro autónomo, que no usamos): andaban con los
  ojos cerrados. Ahora `accion`/`detenerAccion` lo quitan y `voxelPose`
  lo pone mientras la IA duerme (también las especies que solo se echan:
  antes dormían con los ojos abiertos). Echado, sentado o dormido no anda
  (velocidad 0 al motor) y, si echa a andar, sin el clip de levantarse
  encima (se mezclaban: patas andando tumbado).
- **Los pequeños, más grandes que lo realista** (`VOXEL_TALLA`: gallina
  2,4, gato 2,6, conejo 2,2, perro 3…), para que se vean.
- **La hierba del terreno más baja**: `Terrain.GrassLength` 0,35 (era
  0,7), en el place y desde `GameSetup`.

### Los paquetes v5 de Grok: letras, carga, pausa y ajustes (18/11/2026, vistos con Play)
- **Letras ("Mixing Rótulo")**: `BitmapText` dibuja con `FuenteRotulo`. La
  regla del dueño: **crema (la blanca) para casi todo**; **latón (la dorada)
  solo en premios y récords** (`BT.reestilo(raiz, "laton")` en la tarjeta
  de premio, el cartel de logro y los resultados Perfecto o con récord);
  **tinta** sobre pergamino. El estilo viejo "oro" pasa a crema. Texto
  normal: Nunito. Todas las imágenes v5 en `KitV4/IdsV5` (prefijos `c_`
  carga, `p_`/`pi_` pausa y ajustes, `r_`/`rp_` ruleta, `t_` letras).
- **Pantalla de carga v5** (`Loading.client.luau`, bloque "CARGA v5"):
  bosque de noche con luciérnagas, logo, aviso de audífonos, cubo al pulso,
  barra con la cabeza roja, porcentaje en rótulo y botón ENTRAR de
  pergamino.
- **Pausa v5** (`KitV4/PausaV5.luau`, en lugar de la pausa v4): nombre del
  nivel, su subtítulo, % y la pista con la línea roja y las coronas YA
  recogidas donde se cogieron, coronas y diamantes, CONTINUAR (la imagen
  ya trae el texto) y tres discos: Reiniciar, Ajustes, Salir al menú. Velo
  algo más oscuro que la maqueta (0,24) porque nuestros niveles son claros.
  Al seguir, la **cuenta 3-2-1** con aro de madera y arco rojo
  (`P5.cuenta`, 0,55 s por número).
- **Ajustes v5** (`P5.ajustes`, capa `AjustesV5`, encima de todo): se abren
  desde la pausa y desde "Más ajustes" del Perfil. **Solo lo que funciona**:
  Audio (música), Juego (calibración ±5 ms, Probar mi ritmo = el panel de
  calibrar de siempre por encima con `home.calibrarEncima`, línea guía,
  modo oscuro), Gráficos (sombras No/Suaves/Nítidas, resplandor, FPS),
  Idioma (español; "más idiomas, muy pronto") y Cuenta (tu avatar y, desde
  el menú, ver el prólogo). Lo de la maqueta que no existe en el juego
  (efectos, vibración, indicadores TOCA) no sale.
- **El servidor guarda los ajustes nuevos**: `_settings` admite ahora
  `shadows` ("off"/"soft"/"sharp"), `bloom` y `fps`, solo con esos valores.
  `P5.aplicarGraficos` los pone en este cliente y los vuelve a poner si un
  tema (`Theme.apply`) enciende otra vez las sombras.
- Visto con Play: pausa, ajustes (todas las pestañas), cuenta, calibrar
  encima y vuelta, y que el servidor guarda sombras/FPS (luego devueltos
  a como estaban).
- La ruleta, abajo (premios aprobados por el dueño el mismo día).

### La RULETA DEL RITMO (18/11/2026, premios aprobados por el dueño; vista con Play)
- **Reglas** en `Ruleta.luau` (con pruebas, `Ruleta.spec`): un giro gratis
  al día (día UTC de `Daily.day`, se guarda en `_ruleta`), ocho premios
  con peso: 25 notas (26), 50 (24), 150 (14), 300 (6), 1 corazón (14),
  2 corazones (6), notas x2 15 min (7) y el **cofre grande** (3): 1.000
  notas o, a cara o cruz, un diseño de notas de 300–1.500 que no tengas.
  **Premio seguro**: si en 10 giros no sale el cofre, el siguiente lo es.
  Sin gemas ni anuncios.
- **El servidor decide** (`GetRuleta`/`SpinRuleta` en ProgressService): da
  las notas, los corazones (los que no caben por el tope, en notas a 150
  cada uno), el x2 (`Premium.addBoost "notas2"`) o el diseño, y apunta
  todo en las métricas de la economía.
- **La pantalla** (`KitV4/RuletaV5.luau`, capa PantallasV4: el HUD de la
  plaza se aparta): rueda sin premios grabados con los iconos y textos
  puestos en código, aro con bombillas que se encienden suaves (nada
  parpadea de golpe; deprisa solo al girar), puntero con tic en cada
  segmento, 5 vueltas Quint de 4,6 s, resaltado y la tarjeta del premio
  (título en **latón**, la regla de los premios) con RECLAMAR. Los saldos
  de arriba (notas y corazones) se quedan quietos mientras gira, para no
  destapar el premio. Sin giro: "Próximo giro gratis en X h Y min".
- **El botón**: una ruedita bajo el Cofre de las Ofertas, a la derecha de
  la plaza (`RV.botonPlaza`), que dice "¡GIRO GRATIS!" cuando hay giro.
- **Arreglo de la carga v5**: si la pantalla nueva terminaba de armarse
  después de la carga, se quedaba en 0 % sin ENTRAR; ahora se pone al día.
- Los remotos nuevos están en `default.project.json`; Rojo no los recogió
  sin reiniciarse, así que se crearon también en el place.

### LOS CIELOS DE LA CÚPULA: la palanca (18/11/2026, paquete "domo" de Grok; visto con Play)
- **Qué hace**: en la plaza, a la derecha de la salida, hay una palanca de
  madera y latón (`DomoCielos/Palanca`, escalada 1,4). Quien la tira
  cambia el cielo **para todos** los del servidor: el cielo de fondo, la
  luz, la niebla, el retoque de color y el tinte del vidrio de la cúpula,
  con una ola de color que cruza los paneles y una niebla que tapa el
  cambio. El dial tiene 9 puntos y la placa dice el nombre del cielo.
- **9 cielos**: el primero es **"El campamento", el de siempre** (sin
  cielo propio: su luz sale de `Lobby.themeFor(modo oscuro)` y el vidrio
  vuelve a ser el nuestro), así el lobby sigue como lo aprobó el dueño
  hasta que alguien tira; luego los 8 de Grok: Primavera, Amanecer, Día,
  Atardecer, Noche, Aurora, Tormenta (con relámpagos) y Cosmos (vitral).
  Las 48 caras de cielo y las 4 texturas de vidrio están subidas (ids en
  `DomoCielos/Config`). La música de cada cielo está vacía: suena la
  lista de la plaza (el dueño puede elegirla, `musica`).
- **Arreglos al probar**: Roblox apaga el cielo pintado de noche (salía
  negro): la hora se lleva a la ventana en que se ve
  (`Logica.relojVisible`, 6,6–17,6) y lo oscuro lo pone la luz de cada
  cielo. Las nubes de cubos de neón del lobby se apagan en los cielos de
  noche y se ponen grises en la tormenta (`nubes`). El retoque del tema se
  deja neutro en la plaza y lo lleva `DomoCC`. La palanca de Grok pisaba
  el cofre de la racha: movida. Sin emojis en el dial (regla del dueño).
- **Archivos**: `DomoCielos/{Config,Logica,Palanca}`,
  `DomoCielosService.server`, `DomoCielosCliente` (+ `DomoCielos.client`),
  pruebas `DomoCielos.spec` (8). Enganches en LineClient (`sfx.domo`): la
  música de la plaza, `reaplicar()` tras cada `Theme.apply` del lobby y el
  tema de "El campamento".

### LOS 25 GOLEMS DE BIOMA (18/11/2026, paquete de Grok; vistos con Play)
- **Código**: `Animales/Golem`, `Animales/GolemsData` y 25 clips
  `Animales/Clips/golem_*` (30 clips cada uno, con personalidad). Nuestro
  `ConstruirAnimal`/`AnimalAnimator` aceptan ahora los golems (sus grupos
  de brazos, piernas y criaturas) sin perder lo nuestro (escala, sin
  parpadeos, ojos).
- **Dónde** (`LobbyGolems.luau`, lo arranca LobbyLife; el dueño: "cada uno
  en su zona", "en la entrada de la zona, a un lado, sin estorbar ni
  traspasar"): justo pasada la puerta de su zona, a un lado del camino de
  entrada, buscando solo un hueco libre (lejos de caminos, lagunas, sitios
  de la zona, el portal de los noobs, otros golems y lo construido; pide
  cargar la zona antes de mirar, por el StreamingEnabled). Granja:
  primavera y girasoles; Otoño: otoño, hongos y luciérnagas; Bambú: bambú y
  cerezo; Selva: selva, manglar, pantano, ruinas y arrecife; Oeste: oeste y
  volcán; Desierto: desierto, oasis y playa; Sabana: sabana y tormenta;
  Invierno: invierno, glaciar, aurora, montaña y cristal; y el del Compás,
  el musical, en la plaza (a la izquierda de la salida). Comprobado en
  Play: los 25 sin chocar con nada (con 2 studs de margen).
- **Qué hacen**: pasean un poco en su sitio con el cerebro del motor (te
  miran, se sientan, duermen y se despiertan si llegas), un gesto suelto
  de vez en cuando y "Saludar" (E): saludan a su manera y se alegran.
- **Para la historia** (el dueño: "en un futuro los vamos a usar en la
  historia"): `LobbyGolems.de(nombre)` da su modelo y su animador, y
  `Golem` tiene estatua / despertar / hablar / emerger.
- Prueba `Golems.spec` (los 25 con datos y clips, cada uno en una zona).
- **El césped del terreno, al mínimo**: `GrassLength` 0,1 (lo mínimo de
  Roblox; comprobado con Play que el ajuste sí cambia la hierba).

### Revisión del 18/11/2026 (noche): interfaces, guía nueva, pases de calidad, cubos

El dueño: "vas a hacer de pruebas: todas las interfaces, menús, lobby, que
todo funcione y se vea bien", "que la música cambie con el fondo de la
cúpula", "lo que ofrecemos en los pases es terrible, las alas de oro se ven
terribles: todo lo de pago de muy buena calidad", revisar la economía,
implementar los cubos y crear los pases. Y, urgente, la **guía nueva**
(zip `linea-guia`).

Visto con Play (capturas) y arreglado:
- **Lobby**: la placa de latón del monolito "EMPIEZA AQUÍ" salía en blanco
  (con StreamingEnabled la placa llega después: `lobbyUI.signWatch` la
  rellena cuando aparece). Al entrar, la cámara quedaba detrás de la línea
  de arcos y un poste con su viga tapaba un tercio de la pantalla: el sitio
  de aparecer pasa a `Lobby.at(21.17, 24.5)` (dentro de la plaza, a la
  derecha del círculo de jugar).
- **Niveles**: los rótulos DIFICULTAD/DURACIÓN/RITMO pisaban el filo de la
  placa; los nombres de las postales se cortaban ("Senda de Escarch") y
  "Completado" se salía por abajo. El récord dice "precisión 30 ms".
- **Perfil**: igual con las etiquetas colgantes y las placas de datos.
- **Comunidad / Editor**: "Ir al Editor", "Crear nivel", "Editar" y sus
  iconos quedaban altos dentro del botón.
- **Tienda (cabaña)**: la moneda y el "+" salían DOBLES (el panel ya los
  trae dibujados). Con el diseño puesto salían dos "PUESTO": el del medio
  dice ahora "EQUIPAR" apagado.
- Ruleta, Ofertas, Premium, pausa y resultados: bien.

**La música de la cúpula**: cada cielo tiene la suya (`DomoCielos/Config`,
`musica`; APM y Distrokid de la Creator Store, comprobadas en Studio). La
lista de la plaza se calla mientras suena la del cielo y vuelve con "El
campamento" (`DomoCielosCliente.alCambiarMusica`).

**LA GUÍA NUEVA** (paquete del dueño, `assets/linea-guia/`): `LineaGuia`,
`LineaGuiaConfig` y `GuiaBoton` en `ReplicatedStorage/DancingLine`, las 35
imágenes subidas y sus ids en la config. Sustituye a las flechas
(`refreshGuide` en LineClient; si algo fallara, vuelven las flechas):
trazo punteado de latón por la ruta de la solución, recuadro de esquinas en
los 3 próximos giros que se vuelve oro al acertar, y "TOCA" en Primera Luz
(el nivel de aprender; el Tutorial ya no existe). Sin brillo en las
partículas (regla del 12/11). Trazo un poco más opaco y "TOCA" algo más
grande que en el paquete (en caminos claros se perdía). Vista con Play en
Primera Luz. El medallón SÍ/NO (`GuiaBoton`) queda instalado pero el menú
sigue con su píldora "Guías" del v3.

**LOS ADORNOS DE PAGO, rehechos** (`LineDecosPremium.luau`, lo carga
LineLook después de los 102 de LineDecosExtra; los adornos pueden traer
`animate`, y LineLook mueve sus piezas cada frame):
- **Alas de oro**: tres filas de plumas anchas que se solapan (cobertoras,
  secundarias y primarias repartidas por la mano, con la curva de un ala),
  hueso de latón y un zafiro en cada hombro; aletean como antes.
- **Corona de diamante**: aro redondo con filos, 8 gemas engastadas,
  terciopelo granate, 8 puntas (perlas en las altas), 4 arcos al orbe y la
  cruz, y un diamante de cristal que flota y gira.
- **Nebulosa**: cristal pulido de cuatro colores (material Glass con
  reflejo) en vez de un neón que ya no brillaba.
- **Cinco accesorios nuevos de Robux, un pase cada uno**
  (`Premium.PASSES`: aura, halo, capa, gafas, notas; ids en
  `Config.premium.accessories`, en 0 hasta crearlos): Aura dorada (179,
  tres anillos de oro que orbitan y motas que suben), Halo de luz (129,
  cuentas de cristal que brillan por turnos), Capa real (199, terciopelo
  que ondea, armiño y broche con rubí), Gafas estrella (99, montura de oro
  y cristal ahumado con destello), Estela de notas (149, seis notas que
  orbitan). En la tienda Premium, Accesorios: su precio y su compra; en 0,
  "Pronto".
- Productos nuevos: Notas x2 de 15 min (29) y 3.000 notas (279, +27 %),
  que eran de escaparate (`Config.premium.products.notas2corto/notas3000`).

**LOS CUBOS** (`Economy` 5, con pruebas; `UseCube`/`BuyCube` en
ProgressService; menú de una Pista cerrada en MenusV3): un cubo = un
intento de un nivel de una Pista cerrada (no la abre; lo conseguido se
guarda; continuar con corazón dentro del intento vale). Se empieza con 1;
+1 el primer perfecto sin revivir, +1 al completar una Pista; 300 notas;
tope 5; nunca con Robux. Atributo "Cubos" y aviso "CuboGanado".

**Economía**: revisión completa en `ECONOMIA_REVISION.md` (raíz).

**Pendiente**: crear en Roblox los 5 pases y los 6 productos (Notas x2 15
min, 3.000 notas, Fast Pass x2, corazones x2): la API pide imagen y las
carpetas de imágenes no están aprobadas en Studio (Assistant → Settings →
MCP Permissions → añadir `dancing-line/assets`). Imágenes definitivas:
`ENCARGO_GROK_PASES.md` (raíz). Ver las alas nuevas con Play (la última
sesión de Play se quedó en negro al cambiar el plugin del Assistant).

Pruebas 399/399 (a veces falla una de LobbyFauna, aleatoria y de antes),
compila 405.

**Creados en Roblox el 18/11/2026** (Open Cloud, después de que el dueño
aprobara `dancing-line/assets` en las MCP Permissions; icono provisional =
el arte de la maqueta, el definitivo lo hará Grok, `ENCARGO_GROK_PASES.md`):
pases Gafas estrella 2092503333 (99), Halo de luz 2092275410 (129), Estela
de notas 2094051313 (149), Aura dorada 2092359439 (179), Capa real
2092911392 (199); productos Notas x2 15 min 3733191302 (29), 3.000 notas
3733191476 (279), Fast Pass siguiente 3733191495 (149) y todas 3733191515
(449), 1 corazón 3733191541 (19), 5 corazones 3733191560 (79). Todo en
`Config`. OJO: el filtro de Roblox tapó con "####" la descripción de los
Fast Pass ("Abre ya … Pistas … guardianes"); se dejó "Desbloquea el
siguiente mundo / todos los mundos del juego". Vistos con Play como jugador
sin cuenta de prueba: los precios salen de Roblox. Fuera el candado de la
Estela de notas. Alas de oro, última vuelta vista con Play: bien.

**LO QUE SE VENDE, TAL CUAL ES (18/11/2026, el dueño: "una imagen
semejante no es lo mismo; si no ponemos lo mismo estaríamos estafando a la
gente")**:
- `Vitrina3D.luau` (cliente): cambia un dibujo de la tienda por la vista 3D
  del objeto REAL (el mismo LineLook del juego, con su animación), con la
  cámara girando o mirando un lado (`mira`, `oscila`). En la tienda
  Premium: los 8 de Accesorios (y el maniquí: la Corona de verdad) y el
  Pack de Destacado (sus tres piezas, una tras otra). Las pociones y
  paquetes de notas siguen con dibujo (no son un objeto que se lleve).
  La tienda de la cabaña ya era 3D.
- Los ICONOS de los pases en Roblox también son fotos reales del objeto en
  3D (sacadas en Studio y recortadas con PowerShell, `assets/pases/`):
  Aura, Halo, Capa, Gafas, Estela y el Pack Premium (la corona). Grok ya no
  dibuja objetos (`ENCARGO_GROK_PASES.md`), solo los consumibles.
- Al fotografiarlos se arreglaron: la Capa real (terciopelo liso con
  ribete fino de oro; el cuadriculado parecía una alfombra y las motas del
  armiño parecían ojos) y las Gafas estrella (dibujo de la estrella más
  limpio y cristal oscuro opaco: el de cristal salía gris).

### Tanda del 18/11/2026 (última): editor privado, ruleta con notas, logros, títulos, Pack

Todo detallado en `PENDIENTES.md` (sección 000). En corto:
- **Editor privado**: `Editor/Walk.luau` (hideOne/hideCharacter/watchPlayer:
  esconde cuerpo, Decals, nombre del Humanoid, GUIs, partículas, luces y
  sonidos de los demás al aparecer) y `LobbyService` (grupo de colisión
  "EditorPrivado" que no choca consigo mismo, en `spawnEditor`).
- **Ruleta con notas**: `Ruleta.PRECIO` 250, `PAGADOS_DIA` 5,
  `pagablesHoy`, `girarPagado` (cuentan para el premio seguro);
  `SpinRuleta(player, pagar)`; `RuletaV5` enseña "Otro giro: ♪ 250".
- **Logros**: 22 nuevos (39), contadores `ruleta, ruletaCofre, streakMax,
  challenges, minigames, fish, cubes, pistas` (+ `levelsDone` derivado),
  `bump/bumpMax`; `checkAchievements` también al entrar. OJO: `statsOf`
  devuelve una tabla NUEVA cada vez (en reportRun usar la `stats` local).
- **LogrosV5.luau**: la sala de trofeos (trofeo, recuento, filtros Todos /
  En curso / Conseguidos, placas con medalla bronce/plata/oro, barra,
  premio y sello HECHO). El botón Logros ya no abre la tienda.
- **Insignias**: `Config.badges` (vacío), `Achievements.BADGES`,
  `awardBadges` (al cumplir y al entrar). Sin crear: falta el permiso
  `legacy-universe.badge:manage-and-spend-robux` en las MCP Permissions.
- **Títulos**: `TitleTags.server.luau` quita el nombre de Roblox y pone el
  nombre del color del título (VIP dorado, sin título crema) con el título
  pequeño encima, para todos. Premium → Títulos: foto de tu avatar.
- **Nebulosa**: `stars = true` → `Skins.apply` pone `SkinEstrellas`
  (Texture, `Skins.STAR_TEXTURE`) en 5 caras; sin Glass.
- **Pack Premium**: `Premium.PACK_BONUS` 1,15 y `PACK_LUCK` 1,5 (se suman
  al VIP y a la poción); descripción del pase en Roblox actualizada.

### LA PESCA, modo de juego completo (18/11/2026; el dueño: "no solo hacer clic, es aburrido"; vista con Play)
- **Reglas** en `Pesca.luau` (con pruebas, `Pesca.spec`); lo que pica sigue
  en `Minigames.FISH` (16 cosas: 6 especies nuevas — trucha, perca,
  anguila, koi, lucio y esturión ancestral).
- **Un solo botón que se mantiene** (el grande de la barra v4, Espacio, E o A):
  1. **Lanzar con fuerza**: la fuerza sube y baja mientras se mantiene; al
     soltar, más fuerza = más lejos = más suerte con lo raro, y en la franja
     dorada, **lanzamiento perfecto** (x1,9 de suerte).
  2. **Esperar**: el corcho hace **amagos**; tirar en un amago asusta al pez.
  3. **Clavar**: cuando se hunde de verdad hay 1,1 s.
  4. **Pelear** (la barra de tensión de Grok, por fin con su juego): mantener
     tensa y soltar afloja; la zona dorada es el pez y se mueve a su manera
     (dificultad 1–5 por especie); con la aguja encima sube la captura, fuera
     baja; a tope de tensión mucho rato **se rompe el hilo**.
- **Tallas** (cm) por especie: lo grande paga más (x0,8–x1,3) y cada especie
  guarda tu **récord**. **Pez del día** (paga el doble, igual para todos),
  **racha** de capturas seguidas (+10 % cada una, hasta +50 %) y **de noche**
  (cielos noche, aurora, cosmos de la cúpula) pican más los nocturnos.
- **Libro de peces** (`LibroPeces.luau`, botón "Libro" junto a Salir): las 16
  con nombre, rareza, cuántas y récord (en latón); lo que falta, en silueta.
- **El servidor manda**: `FishCast(fuerza)` decide cuándo pica, `FishHook`
  (nuevo) qué pica y su talla (solo si clavas a tiempo), `FishReel` solo
  paga si la pelea duró algo creíble (2–60 s); `FishBook` (nuevo) da el libro.
  Mismo tope diario de notas que antes (`Economy.fishPay`).
- **Caña nueva** (el dueño: "está bien fea"): mango de corcho, carrete de
  latón con manivela, vara de nogal en tres tramos con anillas y puntera.
- Equilibrio medido con un jugador simulado con 0,25 s de reflejos: fáciles
  siempre, dificultad 4 ~80 %, 5 ~50 % (el esturión y el pececito cuestan).

### La palanca de la cúpula: ELEGIR el cielo, y música para la aurora (18/11/2026; vistas con Play)
- El dueño: "que el jugador pueda elegir cuál poner, y no como ahora que
  solo es en orden". Tirar de la palanca ("Elegir el cielo") abre un tablero
  de madera v5 (`SelectorCielos.luau`) con los 9 cielos: cada ficha enseña
  el cielo DE VERDAD (una cara de su skybox; el de siempre, sus colores),
  su nombre y "PUESTO AHORA" en el actual. Al tocar uno, `DomoElegir`
  (RemoteFunction nueva) lo pone para todos; el servidor mira que estés
  junto a la palanca, las esperas (6 s global, 2 s por jugador) y que no
  sea el que ya está. La palanca baja igual y el dial gira al elegido.
- **Aurora**: "Elixir" sonaba casi en silencio (medido con PlaybackLoudness:
  media 9,7 frente a ~80 de las otras). Ahora "Northern Lights" (APM,
  instrumental, 4:32, media 60).

### Los CUBOS, a la vista y explicados (18/11/2026; el dueño: "el jugador no sabe para qué sirven y deben estar al lado de los corazones"; visto con Play)
- En el HUD de la plaza, una **pastilla de cubos** a la derecha de la de
  corazones (copia de la suya, icono de cubo propio subido, `Cubos` del
  servidor, siempre al día).
- Al tocarla, **`CubosInfo.luau`**: tablero v5 con un **cubo 3D de verdad**
  girando (madera clara, aristas de latón y la línea roja), "x / 5 cubos
  guardados" y tres bloques: para qué sirven (un intento de un nivel de una
  Pista cerrada; no la abre; lo que consigas se guarda), cómo se ganan (1
  por el primer perfecto de un nivel, 1 por completar una Pista, se empieza
  con 1) y cómo se usan ("Probar con un cubo" en un nivel cerrado del menú).
  Botón **COMPRAR · 300 NOTAS** (`BuyCube`; tope 5). Cifras de `Economy`.

### LA TORRE DEL RITMO SIGUE SUBIENDO, por una escotilla de la cúpula (18/11/2026; vista con Play)
- El dueño: "ábrele una escotilla a la cúpula para que la torre pueda seguir
  subiendo naturalmente, súper alta y cada vez más difícil, con mecánicas de
  parkour de Roblox; según cuánto suba, más notas".
- **La escotilla** (`Lobby.buildDome`): fuera lo que caía sobre la torre
  (hueco de 27), aro de latón sobre la esfera, marco de nogal y dos tapas de
  vidrio abiertas a los lados.
- **Nueve tramos nuevos** (`TorreArriba.luau`, datos y cuentas con pruebas)
  desde el disco de 77 hasta la **cumbre a 426**, cada uno con una mecánica
  clásica de obby y más difícil: escalera de rejilla y postes (la escotilla),
  cuerda floja, plataformas que caen, barras que giran, trampolines, rodeos
  (wraparound alrededor de una pared), cintas que empujan hacia atrás, lava, y
  la cumbre con todo mezclado y más pequeño. Las pruebas miran que **cada
  salto se pueda hacer** (hueco < 9,5, sube ≤ 5 salvo trampolín/rejilla) y
  que nada se pise.
- **Diez puestos** (checkpoints, cartel "PUESTO n · tramo"): guardan dónde
  vuelves; la lava y las barras te devuelven al puesto; botón "Al puesto" en
  la pastilla de la torre ("Puesto n de 10 · altura h / 426").
- **Notas por altura** (el servidor juzga, `ClaimParkour(n)`): la primera vez
  en tu vida 20 + 14·n (la cumbre, +500 más), y la primera de cada día
  4 + 3·n. No se pueden saltar puestos ni subir de golpe (mínimo 4 s entre
  puestos, siempre el siguiente al último). La cumbre cuenta para el título
  "Escalador del Ritmo" como antes.
- Cliente `TorreParkour.luau` (lo arranca LobbyGames): plataformas que tiemblan
  y caen, barras que giran, lava, trampolines y la pastilla.

### EL CLUB DE JUEGOS DE MESA, remodelado (18/11/2026; el dueño: "se ve pequeño y estrecho... animaciones, más grande, mejor diseño, más juegos, textura para el ajedrez, interfaces tematizadas"; visto con Play)
- **Más grande y abierto**: radio 32 → 42; sin el techo de pizarra que tapaba
  todo (el dueño: "el techo es ultra bajo"): **pérgola abierta de 20 de alto**
  con vigas radiales, farolillos de papel colgando y guirnaldas arriba, y un
  tejadito pequeño solo sobre el centro.
- **Ocho mesas** (antes seis): ajedrez ×2, damas, tres en raya, 4 en línea ×2 y
  el juego nuevo, **Reversi** ×2 (tapete verde).
- **Estatua del caballo** en el centro: pedestal de piedra con aro de latón y un
  caballo de ajedrez gigante de nogal con crin de latón; gira despacio.
- **Texturas propias de madera** (generadas y subidas): arce claro y nogal
  oscuro para las piezas (ajedrez y damas, con remates de latón) y dos maderas
  para las casillas. Van como `MaterialVariant` en MaterialService del place
  (`AjedrezArce`, `AjedrezNogal`, `TableroClaro`, `TableroOscuro`; si faltan,
  madera de Roblox).
- **Animaciones** (`BoardService`): la pieza que se mueve salta de su casilla a
  la nueva, la ficha del 4 en línea cae por su columna, en el Reversi la puesta
  cae y las volteadas giran una tras otra, y **confeti** al ganar.
- **Reversi** (`BoardGames`, con pruebas): voltear en línea recta, pasa solo si
  no puede, acaba contando; máquina con esquinas y movilidad.
- **La pantalla** (`BoardGamesUI`) al estilo v5: tablón de madera, Nunito
  crema, botones de pergamino/madera, sin emojis; en el Reversi, puntos donde
  puedes poner y la cuenta de fichas.

### LA NOVIA en la plaza (18/11/2026; paquete `personaje-novia-v2` del dueño: "añádela en la zona del lobby; ya después le vamos a dar un trabajo en la historia"; visto con Play)
- Chica afro voxel (241 piezas, sin gafas) con sus **mariquitas**: tres que
  vuelan alrededor del afro, una posada en el pelo y la compañera grande a su
  lado. Mismo motor que los animales y los golems.
- Archivos en `Animales/`: `PersonajesData` (el modelo), `Clips/novia` (15
  animaciones: idle, caminar, saludar, **tocar_afro** —su gesto—,
  mirar_mariquita, feliz, abrazar, tímida, sentarse, bailar…),
  `PersonajeNovia` (`PN.crear`, `PN.decir`, `PN.emote`) y `BurbujasDialogo`
  (burbujas de pergamino que escriben letra a letra; las **14 imágenes
  subidas** al place, ids en `Burbujas.IMAGENES`). `ConstruirAnimal` y
  `AnimalAnimator` aprenden los grupos nuevos (pelo y mariquitas).
- Vive en la **plaza**, en el anillo de fuera (225°, entre dos faroles, mirando
  al centro; `LobbyGolems.SITIOS_NOVIA`), pasea un poco y hace gestos sueltos.
  **"Hablar"** (E / X): la primera vez saluda; luego una frase al azar con su
  gesto (`LobbyGolems.FRASES_NOVIA`, sin explicar reglas del juego: LORE §9).
  A veces habla una mariquita, o sale un corazón o una nota.
- **Para la historia**: `LobbyGolems.de("novia")` da `{ modelo, anim, PN }`;
  `PN.decir(modelo, "novia" | "lado" | "pelo" | "vuela1..3", texto, { tipo =
  "pensamiento" | "grito" })`, `anim:accion("abrazar")`, `anim:bailar(bpm)`.
- Prueba `Tests/Novia.spec` (grupos, padres y clips en orden).
- De paso: las pruebas en Studio (`RunTests`) ya hacen una pausa entre archivo
  y archivo (con tantas, Studio las cortaba por tiempo).

### QUINCE JUEGOS DE MESA NUEVOS: las reglas (18/11/2026; el dueño: "unos 20 juegos de mesa que existan… un pasadizo subterráneo bien grande"; A MEDIAS)
- `JuegosMesa.luau` (sin Roblox, se prueba en Lune): Cinco en línea (13x13),
  Hex (9x9), Tres en raya gigante, Go 9x9 (pases, ko, territorio, komi 6,5),
  Mancala (Kalah), Nim (1-3-5-7, quien se lleva el último pierde), Zorro y
  gansos, Hasami shogi, Avance (Breakthrough), Clobber, Konane, Alquerque,
  Tablut, Ataxx y Serpientes y escaleras. Cada uno: reglas, su máquina
  (propia o minimax con poda) y cómo se ve (colores, nombres de los lados,
  casillas, forma de ficha: `J.ver`, `J.casilla`).
- `BoardGames` los lista (20 en total) y reparte las llamadas (`legal`,
  `play`, `apply`, `encode` con una letra por casilla, `bot`, `info`); jugadas
  nuevas `{ pasar = true }` (go) y `{ tirar = true }` (serpientes).
- Medido en Lune: la máquina tarda < 0,1 s por jugada (hasami, tablut y ataxx,
  que a profundidad 2 llegaban a 1 s, piensan solo su jugada).
- Prueba `Tests/JuegosMesa.spec`: partidas enteras máquina contra azar en los
  15, texto que va y vuelve, y reglas concretas (cinco en línea, Hex, captura
  en go, mancala, nim, tablut, serpientes, zorro).
- FALTA (ver `PENDIENTES.md` 0000): la Galería bajo tierra en el sitio del
  laberinto, sus mesas, las fichas en 3D y la pantalla.

### La Galería de juegos bajo tierra (18/11/2026)

El dueño: "unos 20 juegos de mesa ... un pasadizo subterráneo bien grande"
en lugar del laberinto. Las reglas de los 15 juegos nuevos ya estaban
(`JuegosMesa.luau`); ahora el sitio, las mesas, las fichas y la pantalla.
- **Fuera el laberinto** (`Lobby.MINIGAMES` ya no tiene `maze`; `Lobby.MAZE`
  y sus funciones siguen, sin usarse; `minigameAt("maze")` da la Galería).
- **`Lobby.GALERIA`** (`floor` -38, `ceil` -17, sala `hallW` 104 x `hallD`
  84 desde `hallZ0` 4, hacia la plaza): caseta de piedra y nogal con tejado
  a dos aguas y el letrero GALERÍA DE JUEGOS, barandilla alrededor del
  hueco, escalera de dos tramos con descansillo y faroles (tramo A baja
  hacia el fondo, tramo B vuelve hacia la plaza), y la sala: tablones,
  ladrillo con zócalo, vigas, 8 columnas, alfombras, apliques y una lámpara
  sobre cada mesa. `Lobby.carveGaleria()` cava el terreno del hueco al
  final de `Lobby.build` (después de `groundUnderParts`).
- **`Lobby.GALERIA_TABLES`**: 15 mesas (`galeria1..15`, una por juego de
  `JM.ORDEN`, tres filas de cinco, `sala = "galeria"`); `clubTable`,
  `tableFrame` (con `Lobby.galeriaFrame()`), `cellOffset` y `boardCell`
  sirven para las dos salas. Tableros según `d.tablero`: casillas a/b/e,
  líneas de lado a lado (go, cinco en línea), segmentos y diagonales (zorro,
  alquerque), hexágonos corridos (Hex), hoyos (mancala), separadores de
  latón (tres en raya gigante) y escaleras y serpientes dibujadas.
- **BoardService**: busca también las mesas de la Galería; `fichaNueva`
  pinta piedra, peón, rey (con corona), palito, semillas (bolitas y número),
  ficha (las dos juntas) y X/O; manda `payload.info`.
- **BoardGamesUI**: colores, nombres y casillas de cada juego (las que no
  hay, invisibles), Hex corrido, separadores, botones **Pasar** (go) y
  **Tirar el dado** (serpientes), puntos solo en los juegos que los piden
  (pequeños y en la esquina) y la ayuda + lo que cuenta el juego en la pista.
- Prueba del lobby: 15 mesas con dos sillas, tablero dentro de la sala y a
  la altura de la mesa, sala entre el terreno y el disco. Las líneas
  enteras dejaron el lobby bajo el tope de partes (la Galería ~1.300).
- Visto con Play: caseta, escalera, sala, y partidas contra la máquina de Go,
  Serpientes y escaleras y Mancala. Pruebas 426/427 (falla a veces una de
  LobbyFauna, aleatoria y de antes), compila 422.

### Los SONIDOS de los golems y los animales (18/11/2026; paquete del dueño: "te dejo también los sonidos de los animales y golem"; visto con Play)
- El paquete (audio sintetizado y original, sin muestras externas;
  `assets/sonidos/fuente/FUENTES.txt`): 1170 `.ogg`. Para los 25 golems,
  balbuceo de 10 sílabas, 9 emotes, 3 frases, pisadas, emerger, estatua,
  sentarse, ambiente y ding. Para los 62 animales, voces, feliz, clips
  propios, pisadas compartidas, comer, ronquido y ambiente. Más sus módulos
  (`SonidosCore`, `GolemSonidos`, `AnimalSonidos`, configs, `FasesPasos`).
  Guardado tal cual en `assets/sonidos/fuente/` (con `PLAN_SONIDOS.md`).
- **Las HOJAS de sonido**: subir 1170 audios de uno en uno no tenía sentido
  (y Roblox limita las subidas al mes). Por eso `tools/audio/hojas.luau`
  junta muchos `.ogg` en UNO solo SIN volver a codificar: copia los paquetes
  Vorbis en un único flujo, rehace tiempos y CRC, y apunta dónde empieza y
  cuánto dura cada sonido (`assets/sonidos/hojas/indice.json`). Comprueba
  que todos tengan los mismos ajustes y que la cuenta de bloques cuadre con
  el final de cada archivo. Salen **31 hojas** (una por golem y 6 de
  animales, ~9 MB), ya **subidas** como Audio (ids en
  `assets/sonidos/hojas/ids.json`; casi todas aprobadas, las de animales en
  revisión al subirlas). Plan de las hojas: `assets/sonidos/plan_hojas.json`.
- `tools/audio/hojas_luau.luau` escribe
  `Animales/Sonidos/SonidosHojas.luau` (cada sonido =
  `"rbxassetid://<hoja>|<inicio>|<duración>"`) y copia los módulos del
  paquete a `Animales/Sonidos/` con su tabla IDS leyendo de ahí.
  `SonidosCore` aprende el formato: el Sound toca solo su trozo
  (`PlaybackRegion`, y `LoopRegion` en los bucles, que arrancan en un punto
  al azar DENTRO de su trozo); `Core.duracion` para las frases de "hablar".
- `BurbujasDialogo` lleva el parche del paquete (`op.alLetra`,
  `op.alTerminarEscribir`, `SOPORTA_AL_LETRA`): el golem balbucea letra a
  letra mientras escribe su globo.
- Conectado en el lobby: **`LobbyGolems`** (`GolemSonidos.agregar` a cada
  golem; al saludarle, ding + un globo con balbuceo, `LobbyGolems.SALUDOS`,
  sin reglas del juego) y **`LobbyFauna`** (`AnimalSonidos.agregar` a cada
  animal voxel; `feliz` al acariciar). Lo demás suena solo con los clips.
- Prueba nueva `Sonidos.spec` (los 1170 con su trozo, cada golem con lo
  suyo, cada animal de `AnimalesData` con voces, pasos y clips propios).
  En Studio, la prueba del lobby da ~26.500 partes con el Decor de verdad
  (la Galería): el tope sube a 27.000.
- Visto con Play: 25 golems con sonido, el Compás saluda con "Mmm… ¡hola!"
  y su balbuceo, el ambiente suena en bucle dentro de su trozo; el perro da
  su voz y sus pisadas. (Yo no oigo: que el dueño escuche si el volumen y la
  mezcla le gustan.)
- Además, **`ENCARGO_GROK_JUEGOS_MESA.md`** (raíz): el encargo a Grok para
  el diseño de los juegos de mesa (pantalla, fichas por juego, el autómata
  contrincante con sus globos, marcas del tablero y cuadros de la Galería).

### Publicado y juegos de la Galería pulidos (18/11/2026, noche; el dueño: "guardar y publicar" y "sigue con la ruta de trabajo")
- **Publicado** en Roblox a petición del dueño: guardado (versión 853, "Sonidos
  de golems y animales, Galería de juegos") y publicado con Alt+P en Studio
  (el registro de Studio dice "Publish succeeded"). Lo de abajo vino DESPUÉS
  y no está publicado.
- **Probados con Play los 15 juegos** de la Galería: faltaban tablut y ataxx
  (sin errores).
- **Zorro y gansos**: `J.ver` da `zorro` / `ganso` (antes "rey" y peones con
  una "R"). En 3D (`fichaNueva`): cabeza de zorro con orejas, hocico blanco y
  nariz; ganso con cuerpo, cuello, cabeza y pico naranja. En la pantalla
  (`BoardGamesUI`), adornos con atributo `Adorno`: orejas, hocico, nariz y
  ojos del zorro; pico y ojos del ganso.
- **La última jugada** en la mesa 3D: cuatro esquinas finas de latón (antes,
  un cuadrado de neón que tapaba la casilla); la casilla de salida, más tenue.
- **Hex**: los bordes de cada jugador de su color, en la mesa
  (`HexBorde` en `galeriaMesa`, sobre el canto de latón) y en la pantalla
  (bandas en las casillas del borde): rojas arriba y abajo, azules a los lados.
- **Tres en raya gigante**: X/O más grandes; cada tablero pequeño ganado, con
  un velo de su color y una X u O grande (pantalla: `ganFrames`; mesa: X u O
  grande encima; el servidor manda `payload.gan`). Los empatados, velo gris.
- Arreglado durante la prueba: `Enum.FontWeight.Black` no existe (es
  `Heavy`); rompía la pantalla del tres en raya gigante.
- Pruebas 430/430, compila 432.

### CÓMO SE JUEGA cada juego de mesa (18/11/2026; el dueño: "debe haber un mini tutorial o nota que diga cómo se juegan los juegos"; visto con Play)
- **`ComoSeJuega.luau`** (ReplicatedStorage/DancingLine): una nota por juego,
  los 5 del club y los 15 de la Galería, con frases cortas: `meta` (de qué
  va), `pasos` (2 a 4), `gana` (cómo se gana) y `toca` (qué tocar en la
  pantalla). Escritas mirando las reglas de verdad (`BoardGames`,
  `JuegosMesa`): si cambian allí, cambiar también aquí.
- **En la pantalla del tablero** (`BoardGamesUI`): una hoja de pergamino
  encima del tablero ("Cómo se juega", el nombre del juego, la meta en
  negrita, los pasos numerados, "Cómo se gana" y "En la pantalla"; se
  desplaza si no cabe) con el botón "¡A jugar!". Sale **sola la primera vez
  que te sientas en cada juego** (en cada visita) y siempre con el **disco
  "?"** de arriba a la derecha del panel (abre y cierra).
- Prueba `ComoSeJuega.spec`: los 20 juegos con su nota completa, corta y
  sin emojis, y ninguna nota de un juego que no existe.
- Visto con Play (mancala y ajedrez, la nota más larga): sale sola al
  sentarse, cabe entera con letra grande, "¡A jugar!" la cierra y "?" la
  abre. Pruebas 431/431, compila 434.
- **PUBLICADO** a petición del dueño ("antes de quedarte sin uso guarda y
  publica"): guardado como versión 858 y publicado con Alt+P (registro de
  Studio: "Publish succeeded", 19/11 04:39 UTC). Va TODO lo de hoy: sonidos,
  Galería, juegos pulidos y "Cómo se juega".

### Los juegos de mesa v5 de Grok, montados (19/11/2026; el dueño mandó tablero-v5, fichas-v5, automata-v5, marcas-v5 y galeria-arte-v5; visto con Play)
- Paquetes en `dancing-line/assets/grok/juegos-mesa-v5/`. **164 imágenes subidas**
  (ids en `KitV4/IdsMesaV5.luau`; las de más de 1024 px se achicaron, su
  factor en `I.ESCALA`). Las referencias 3D del autómata y los lienzos sin
  marco no se subieron (no hacen falta en el juego).
- **`BoardGamesV5.luau`** (cliente) dibuja; `BoardGamesUI` sigue con la lógica:
  panel de nogal 840x1032·0,7 (`V5.K`), cabecera de pergamino, **tarjetas de
  los dos jugadores** (tu cabeza de avatar; la máquina es el **autómata**, que
  pone cara de pensar en su turno, contento si gana y triste si pierde),
  medallón VS, **barra de turno con reloj** de latón (arco por pasos de 10 %),
  marco del tablero (cuadrado, mancala o serpientes) con fondo de madera,
  fieltro o pergamino, **botones** oro (solo "Contra la máquina"), pergamino y
  madera con su icono, cinta de ayuda y **tarjeta del final** (cinta de
  victoria/derrota/empate, trofeo con destello o sello; se cierra tocándola).
- **Fichas como imágenes** (`V5.ficha`, capa encima de las casillas): piedras
  del go y del cinco en línea, fichas del Hex, discos del Reversi, damas y
  reyes (damas, alquerque, hasami), peones del avance, cantos (clobber,
  konane), tablut con su rey, zorro y ocas, palito del nim, gemas del ataxx
  (ahora **verdes y moradas**), X/O de latón y crema (y grandes en los
  subtableros ganados), peones de serpientes (ahora **claro y oscuro**). El
  ajedrez y el 4 en línea siguen como estaban (no venían en el paquete).
- Casillas: el go y el cinco en línea con rejilla de tinta, el Hex con casillas
  de arce, el mancala con hoyos tallados.
- **Marcas** (`marcas-v5`): última jugada con escuadras de latón (aro en el go,
  el cinco en línea y el Hex), punto crema para las jugadas posibles, brillo
  cálido bajo la ficha elegida, filete crema en las que puedes mover y velo
  oscuro en los subtableros ganados.
- **El autómata habla** (`V5.globo`, globos de pergamino de `automata-v5`):
  "¿Jugamos?" al empezar, los tres puntos mientras piensa, a veces "¡Tu
  turno!", y al acabar "¡Te gané!", "¡Bien jugado!" o "¡Empate!".
- **La Galería, decorada** (`galeria-arte-v5`): un cuadro al óleo por juego con
  su placa de latón (4 en cada pared larga, entre los apliques, y 7 en la del
  fondo), estandartes a los lados del letrero del fondo y de la escalera, y
  los carteles del autómata, el trofeo y los dados en la pared de la entrada.
- En Studio el **plugin de Rojo no estaba conectado** (Studio se reinició) y
  Windows no dejó traer la ventana delante para pulsar "Connect": los cambios
  se pasaron a Studio con el MCP (`ScriptEditorService:UpdateSourceAsync`, que
  admite archivos grandes como `Lobby.luau`; `Source` tiene tope de 200 000) y
  se comprobó que quedaron iguales que en el disco. Guardado (versión 864),
  sin publicar.
- Pruebas 431/431, compila 436.

### La Galería, más bonita y más amplia (19/11/2026; el dueño: el ladrillo "hace un contraste negativo con los cuadros", las sillas "un poco simples", "muy poco espacio entre mesa y mesa", "pilares de madera en las esquinas"; visto con Play)
- **Paredes de estuco liso verde salvia oscuro** (`Plaster`), como una sala de
  museo, con **zócalo alto de nogal** y moldura de latón (antes ladrillo).
- **Pilares de nogal** con base y capitel de latón: en las cuatro esquinas, tres
  por pared larga enmarcando los cuadros (con el aplique de luz encima) y dos
  en la pared del fondo. Los cuadros, uno por hueco.
- **Sala más grande** (`Lobby.GALERIA` 128x100, antes 104x84) y **mesas más
  separadas** (x -48..48 de 24 en 24, filas a ±30): unos 13-15 studs libres
  entre mesas (antes ~9). Columnas, alfombras y apliques, recolocados.
- **Sillas nuevas**: bastidor y cuatro patas de nogal, respaldo tapizado del
  color de cada lado (burdeos / azul profundo) entre dos postes con remate
  de latón, copete y brazos.
- Arreglado: con la sala más grande, el terreno del parque asomaba bajo el
  techo (se veía tierra). `Lobby.carveGaleria` vacía ahora la sala desde
  `galeriaFrame` y una franja de 8 a la altura del techo (el bloque alto solo
  no limpiaba esa última celda de 4 studs), y lo repite a los 3 s.
- Rojo volvió a conectarse en Studio (los cambios llegan solos). Tope de
  piezas del lobby: 27 600. Pruebas 431/431, compila 436. Guardado (versión
  867) y PUBLICADO a petición del dueño (Alt+P en Studio; registro:
  "Publish succeeded", 20/11 00:38 UTC). Va todo: juegos v5 y Galería nueva.

### Sonidos de los animales, más bajos (19/11/2026; el dueño: "todos los pasos de los animales suenan fuertísimo y se escucha súper saturado todo el ambiente")
- `AnimalSonidosConfig`: pisadas de 0,28 a **0,06** y solo a menos de **14 studs**
  (antes 30); voces y efectos de 0,5 a 0,3; ambiente de 0,2 a 0,1; se oyen hasta
  32 studs (antes 50); las voces sueltas cada 20-45 s (antes 9-22) y solo con
  un jugador a menos de 20. El SoundGroup "Animales" entero, a 0,75
  (`VOLUMEN_GRUPO`).
- Golems: pisadas al 45 % (`MARCHAS`) y solo a menos de 24 studs (antes 45).
- `tools/audio/hojas_luau.luau` ya no pisa los módulos ni los configs que
  existen (para no perder estos volúmenes).
- Medido con Play entre 11 animales: de media 1,7 sonidos a la vez (máx. 4).
  Sin publicar.

### Fuera los minijuegos del parque y lo que ya no se usa (19/11/2026; el dueño: "elimínalos ... deja el espacio libre, solo césped" y "todos los recursos que ya no usemos o que fueron reemplazados ... toca quitarlos")
- **Quitados Eco del ritmo, Baldosas locas y Lluvia de notas** (el dueño prepara
  otros): su construcción (escenarios, baldosas, pradera, arcos, pantallas,
  círculos de salida, senderos) y los ayudantes que solo usaban ellos
  (`gameArch`, `startPad`, `bigScreen`), `Lobby.GAME_SIZE`, `simonPads`,
  `tilePads` y lo que quedaba del laberinto (`Lobby.MAZE`, `mazeWalls`,
  `mazeEntry`, `mazeGoal`); el cliente `LobbyMinigames.luau`; en el servidor,
  la parte del laberinto de `ClaimMinigame`; en `Minigames`, sus premios y
  `mazeTimeOk`. `Lobby.MINIGAMES` queda **vacío** y `ClaimMinigame` listo para
  los nuevos. `minigames(model)` solo arma la Galería.
- Sus sitios quedan de **césped reservado** (`Lobby.SITIOS_LIBRES`: entran en
  `Lobby.ZONES` sin sendero, así no crecen árboles ni adornos encima).
- **Módulos sin uso, borrados**: `GuiaBoton` (guía vieja), `KitV4/CargaV4Config`
  (carga v4), `KitV4/DialogosV4` y su config (nunca se conectaron),
  `KitV4/FuenteMaderaOro` (la letra vieja; ahora `FuenteRotulo`),
  `KitV4/Tokens` y `PremiumShop.luau` (la Premium vieja; ahora la v3).
- **La carga vieja**, de `Loading.client.luau`: fuera el valle dibujado
  (montañas, estrellas, niebla, la línea que corría con diamantes), que ya no
  se veía porque la v5 va encima. Queda una de respaldo sencilla (fondo de
  noche, logo, barra, consejo y ENTRAR) por si KitV4 no llega. 995 → 696 líneas.
- Se queda `KitV4/MinijuegosV4` (lo usan la pesca y su libro; sus pantallas de
  "Cómo se juega", cuenta y resultado servirán para los minijuegos nuevos).
- El logro "Jugón de la plaza" ahora dice "Juega 20 partidas en el club o en la
  Galería de juegos" (las de mesa ya contaban).
- Pruebas: la del lobby comprueba que no quedan los minijuegos y que el centro
  de los sitios libres está vacío; las de premios usan los juegos de mesa.
  431/431, compila 428. Visto con Play (la carga v5 y el césped). Guardado
  (versión 870) y PUBLICADO a petición del dueño (registro de Studio: "Publish
  succeeded", 20/11 01:24 UTC), junto con los sonidos de animales más bajos.

### EL TAMBOR DEL COMPÁS, minijuego 1 de 5 (19/11/2026; paquete del dueño `assets/minijuegos/1-tambor`, guía `IMPLEMENTACION.md`; visto con Play)
- **Dónde**: en el sitio de Eco del ritmo (`Lobby.MINIGAMES.tambor`, grid 55, 20),
  la zona del paquete (escenario, tambores, gradas, 25 anclas) armada en
  `gameFrame("tambor")` con `Minijuegos/Tambor/ConstruirZonaTambor`.
- **Quién**: el golem Metrónomo "Maese Péndulo" (`GolemsDataRitmo`), la
  Maestra Celestina y Don Garzón (`PersonajesDataRitmo`, `PersonajesTambor`,
  `DialogosTambor`, clips), solo en el cliente, con sus voces.
- **El juego** (`RitmoCore` común a los 5 minijuegos, `TamborFrases`,
  `TamborJuego`, `VFXTambor`; pantalla `TamborUI` con `TamborUIConfig` e
  `IdsTambor`; cliente `MinijuegoTambor`, lo arranca `LobbyGames`): al pisar la
  entrada se abre el menú; 3-2-1 y 12 frases a 100 bpm: el golem toca, tú
  repites con PUM (F / botón izq.) y TAC (J / botón der.); juicio
  perfecto/bien/justo con el retraso calibrado; combo, fiebre x2 y rango
  S/A/B/C. Premio: `ClaimMinigame("tambor", frases)` = 2 notas por frase (24
  como mucho, 30 s entre premios, `Minigames.GAMES.tambor`).
- **Sonidos**: 127 en 4 hojas de audio subidas (juego, golem, maestra, garzón;
  ids en `assets/minijuegos/1-tambor/_hojas/ids.json`); módulo generado
  `SonidosHojasTambor` con `lune run tools/minijuegos/hojas_tambor.luau`.
- **Arreglos tras verlo con Play**: mientras está abierto se esconde la
  interfaz de la plaza (`LobbyHUD`: pastillas, JUGAR, ofertas, ruleta) y se
  vuelve a enseñar al salir; tu personaje se ve medio transparente y sin el
  nombre encima mientras tocas (estaba entre la cámara y el golem).
- **MODO DÚO** (el dueño: "debe quedar el modo dúo activo"):
  `TamborDuoService` (remoto `TamborDuo`, lo crea el servidor) empareja al
  primero que elige Dúo y toca "¡A tocar!" con el siguiente que lo haga (los
  dos cerca de la zona). A los dos les manda la MISMA semilla de frases y el
  MISMO tiempo 0 (hora del servidor + 7,5 s), así que tocan a la vez. El
  lado 1 toca en su tambor de siempre y el lado 2 en el del golem, que pasa a
  árbitro a un lado (`PuntoNPC_Golem_Lado`), con la cámara del dúo. Ves y
  oyes los golpes del otro en su tambor (efecto `golpe_rival`, sin juicio) y
  sus puntos junto a la frase ("Frase 4 / 12 · Ana 640"); al final, "¡GANASTE
  EL DUELO!", "GANÓ …" o "¡EMPATE!" con "Tú … · … …". Si el otro se va, ganas.
  Cada uno cobra sus notas como en Solo. "Otra vez" en el dúo vuelve al menú
  para buscar pareja.
- Probado con Play: Solo entero (menú, cámara de entrada, frases, resultados,
  salir) y el Dúo con un compañero simulado desde el servidor (espera, inicio
  sincronizado en el lado 2, golpes y puntos del otro, resultados). FALTA
  probarlo con dos jugadores de verdad (Studio: Test → Clientes y servidores,
  2 jugadores).
- Las texturas de efectos `anillo_golpe`, `anillo_roto` y `polvo` estaban aún
  procesándose en Roblox al probar ("No asset content representation"):
  mirarlas otra vez.
- **PUBLICADO** a petición del dueño ("Publícalo", 19/11): guardado como
  versión 876 y publicado con Alt+P (registro de Studio: "Publish succeeded",
  20/11 02:56 UTC). Va el Tambor del Compás con el modo Dúo.

### El Tambor: GUÍA DEL RITMO y COLISIONES (19/11/2026; el dueño: "no sé cómo seguirle el ritmo... no se señala bien... ni doy con ninguna" y "añade colisiones a los personajes y cosas que no lo tienen"; visto con Play)
- **Por qué no se acertaba**: (1) nada marcaba CUÁNDO tocar: las 8 cuentas salían
  todas al empezar la frase con un retraso fijo, sin seguir al golem ni tu
  turno; (2) fallo de tiempo: la frase siguiente no se preparaba hasta acabar de
  juzgar la anterior (fin + ventana), así que su primer golpe sonaba ~0,15 s
  tarde; (3) ventanas muy justas (±50/100/150 ms); (4) el juez restaba el
  retraso calibrado de los niveles (hasta 0,3 s): siguiendo la guía a la vista,
  los toques a tiempo contaban como adelantados; (5) cada sonido se creaba y
  cargaba en cada golpe.
- **Arreglado**: EL CURSOR DEL RITMO (`TamborJuego:_cursor`, `TamborUI:cursor`):
  un aro recorre las 8 cuentas al compás; al escuchar, cada golpe del Maestro
  enciende su cuenta; en tu turno se apagan y se encienden justo cuando debes
  tocar (aro rojo = PUM, crema = TAC), el botón de ese golpe da un salto y tu
  tambor se ilumina (VFX `guia`); tic suave en cada tiempo. Cada frase se
  programa un tiempo antes y el juicio del eco corre aparte. Ventanas
  ±70/130/200 ms. Retraso calibrado, como mucho 0,05 s. Sonidos reutilizados
  (4 copias por sonido) y las hojas precargadas; PUM/TAC más fuertes. Arreglada
  una luz de tambor que podía quedarse encendida (dos luces seguidas).
- **Colisiones**: (1) personajes hechos con `ConstruirAnimal` (golems, novia,
  Maestra, Garzón, animales de las zonas): una caja invisible "Choque" del
  tamaño del cuerpo, pegada a la Raiz (los que vuelan o nadan, sin caja; al
  montar un animal se apaga). OJO: con `Massless` el jugador la atravesaba.
  (2) La zona del Tambor: choca todo lo que tiene cuerpo (tambores, atril,
  decorado), no luces ni lo fino. (3) El lobby: `Lobby.solidificar` vuelve
  sólido lo que tiene cuerpo a la altura de una persona (pinos, arbustos, rocas,
  tiendas, troncos, portales, estatuas, zonas): visible, no neón, ni fino ni
  plano; quedan atravesables puertas, verjas, cortinas, arcos, agua, flores y
  hierba, y lo que tenga el atributo `Atravesable`. Probado: el golem y un pino
  frenan al jugador; en el tambor sigues en tu sitio.

### LA COMBA DE LOS GOLEMS, minijuego 2 de 5 (19/11/2026; paquete del dueño en 8 zips, `assets/minijuegos/2-comba`, guía `IMPLEMENTACION.md`; visto con Play)
- **Dónde**: en el sitio de Baldosas locas (`Lobby.MINIGAMES.comba`, grid 45.5,
  45.5), la zona del paquete (tarima, círculo de salto de 12 sitios, pedestales
  de los golems, campana, marcador, gradas, 50 anclas) en `gameFrame("comba")`.
- **Quién**: Tío Molinete (golem cabrestante) y Doña Badajo (golem campanario)
  baten la cuerda; Pita Cuentasaltos (árbitra) y Tito Cordel (animador), con sus
  clips, diálogos y voces (`GolemsDataComba`, `PersonajesDataComba`,
  `PersonajesComba`, `DialogosComba`; `RegistroRitmo` v2 registra Tambor y Comba).
- **El juego** (`Minijuegos/Comba`: `CombaPatrones` reglas compartidas,
  `CombaJuego` cliente, `VFXComba` cuerda y efectos, `CombaUIConfig` pantallas;
  servidor `ServerScriptService/Minijuegos/CombaRonda` + `CombaServidor`, lo
  arranca `CombaService`; cliente `MinijuegoComba` + `CombaUI`): al acercarte a la
  alfombra se abre el menú con la COLA de hasta 12; "¡Me apunto!" (o pisar la
  alfombra) y a los 10 s empieza la ronda para todos a la vez (misma semilla y
  mismo tiempo 0). Salta (Espacio / A / botón de salto) cuando la cuerda toca la
  tarima; quieto en los SILENCIOS; DOBLE tiempo = salto alto; cada 8 saltos más
  rápido (90 → 150 bpm). Gana el último en pie (solo: contra el récord). El
  servidor vuelve a juzgar cada salto. Premio: `ClaimMinigame("comba")` = medio
  punto por salto (+6 si ganas, tope 24 = 12 notas), recortado en el servidor
  con `CombaServidor.scoreMaximo`.
- **La pantalla** (`CombaUI`, sobre el constructor de `TamborUI`): las maquetas
  se completan (brillo en cada cuenta, un halo y un cursor que se mueven a la
  activa, 8º segmento del dial, nombres de las 12 plazas, avisos de silencio /
  doble / más rápido dentro del HUD). Piezas giradas (`rot`).
- **Imágenes**: 90 subidas (75 de pantalla y 15 de efectos), ids en
  `assets/minijuegos/2-comba/ids_imagenes.json` → `IdsComba` con
  `tools/minijuegos/ids_comba.luau`.
- **Sonidos**: 164 en 5 hojas subidas (juego con la música a 100/120/140/160
  bpm, los dos golems, Pita y Tito; `assets/minijuegos/2-comba/_hojas`) →
  `SonidosHojasComba` con `tools/minijuegos/hojas_comba.luau`. Estaban "en
  revisión" en Roblox al subirlas.
- Prueba `Tests/Comba.spec` (plan determinista, tempo, saltador perfecto,
  silencio elimina, premio y rangos). Visto con Play: menú y cola, ronda con la
  cuerda girando y los golems, HUD, resultados. FALTA probarlo con varios
  jugadores y que el dueño salte una ronda entera.
- Las texturas de efectos nuevas (cuerda, tiza, polvo...) aún se procesaban en
  Roblox al probar.
- **PUBLICADO** a petición del dueño (19/11): guardado como versión 884 y publicado
  con Alt+P (registro de Studio: "Publish succeeded", 20/11 03:49 UTC). Antes, a
  mitad de la Comba, se publicó la 880 con el Tambor arreglado (03:34 UTC).

### La Comba, segunda vuelta (19/11/2026; el dueño la probó: golem mal colocado, la X de la cola no iba, "demasiado rápido, frenético y castigador, no es progresivo", "mi personaje es invisible al saltar"; visto con Play)
- **El golem gordo** (Tío Molinete): su ancla del paquete estaba 1,85 studs fuera
  del centro de la tapa del pedestal (para que su mano cayera en el eje de la
  cuerda) y le colgaban los pies del borde. Ahora va en el centro de la tapa
  (`CombaJuego:prepararPersonajes`).
- **La X**: en el paquete era una IMAGEN, no un botón (`CombaUI` convierte todo
  `boton_*` en botón). Además pisar la alfombra ya NO apunta a la cola (solo
  "¡Me apunto!"): al salir te volvía a apuntar por seguir encima.
- **Más progresivo y menos castigador** (`CombaPatrones`): empieza a 70 bpm
  (antes 90), sube +5 cada 12 saltos (antes +10 cada 8) hasta 125 (antes 150), 3
  frases de calentamiento (antes 1), silencios desde la 5ª frase (antes 3ª), dobles
  desde la 8ª (antes 5ª), ventanas más anchas (±80/140/160-260 ms) y **3 VIDAS**:
  un fallo (no saltar, a destiempo o saltar en un silencio) quita una vida y la
  ronda sigue; al tercero, fuera. El servidor juzga igual (mismo `P.evaluar`).
  En pantalla, "en pie · 2 vidas" y la placa tiembla al perder una. 9,5 s de
  preparación antes del 3-2-1 (antes 7,5).
- **Visibilidad**: la cámara de Roblox desvanecía tu personaje al saltar hacia
  ella. Mientras está abierta la comba, tú siempre visible y los demás jugadores
  cerca, medio transparentes (0,6), solo en tu pantalla (`MinijuegoComba`).
- Pruebas: calentamiento sin silencios, empieza a 70, saltar en un silencio quita
  una vida, tres fallos echan. 434/434.
- **PUBLICADO** a petición del dueño (19/11): versión 886, publicada con Alt+P
  (registro de Studio: "Publish succeeded", 20/11 04:12 UTC).

### Revisión de fallos y CALIDAD GRÁFICA para móvil (21/11/2026; el dueño: "céntrate en encontrar bugs, organizar tu información y optimizar el lobby para celular o configuración gráfica ajustable"; visto con Play)
- **Organización**: `CLAUDE.md` pasa de ~650 a 95 líneas (lo que hace falta para
  trabajar); la historia completa, intacta, en `docs/HISTORIAL_CLAUDE.md`. Los
  scripts de publicar (`tools/studio/publicar.ps1`, Alt+P) y de servir imágenes
  (`tools/studio/servir_imagenes.ps1`) ya viven en el proyecto.
- **Búsqueda de fallos**: `luau-lsp analyze` sobre todo `src` (sin nombres mal
  escritos; los avisos de argumentos de más son inofensivos), paseo por las 8
  zonas, club, pesca, Tambor y Comba, y los botones de la plaza, con la consola
  del servidor y del cliente: sin errores de código. Los avisos "animation
  1113752682" y "203785492" vienen del avatar con el que se prueba, no del juego.
  Queda por mirar: la prueba de la fauna que en Studio falla a veces (un animal
  se sale de su zona en la simulación de 2 minutos; cada vez uno distinto).
- **Medido**: el jugador tenía ~45.000 piezas a la vista, ~18.500 con sombra (la
  mayoría pequeñas), 328 luces, ~40 efectos y ~200 seres animados: ~14 FPS en
  Studio con el lobby detrás.
- **`CalidadGrafica`** (cliente; Ajustes → Gráficos → **Calidad**: AUTO / BAJA /
  MEDIA / ALTA, guardado en `_settings.calidad`): AUTO = teléfono BAJA, tableta
  MEDIA, PC ALTA. ALTA quita solo la sombra de piezas de menos de 1,5 studs;
  MEDIA, de las de menos de 4, y apaga luces / efectos / esconde animales y golems
  a más de 180 / 160 / 220 studs; BAJA sin sombras (GlobalShadows), a 70 / 70 /
  130 studs, sin rayos de sol ni desenfoque. Todo reversible (lo que se apaga lleva
  el atributo "CG"; las sombras quitadas se apuntan para devolverlas). Medido en
  la plaza: **ALTA ~30 FPS, MEDIA ~55 (con sombras), BAJA ~61** (antes ~14).
- **Rueda de Ajustes en la plaza**, arriba a la derecha (el dueño: "no entrar
  hasta el perfil"): el disco `p_disco_ajustes` de los Ajustes v5; abre Gráficos.
- **PUBLICADO** a petición del dueño (21/11): versión 891, con Alt+P
  (registro de Studio: "Publish succeeded", 21/11 22:50 UTC).

### Fauna, lago de los koi, MUROS ENTRE ZONAS, puertas y dinero de pruebas (21/11/2026; visto con Play)
- **Fauna** (el dueño: "los pingüinos y las focas están debajo del hielo y casi no
  se mueven; los peces y las garzas se quedan en el lago todas saturadas"): los
  animales pisan el suelo de verdad (rayo al terreno, guardado por celdas de 2
  studs; antes la altura plana de la zona: en el lago helado quedaban 1,3 studs
  por debajo). Medido: pies a ±0,1 del hielo, y en 8 s andan de 1 a 15 studs.
  Rutas nuevas: paseos de 10 a 34 studs hacia delante (no vueltas en el sitio),
  visitas a los sitios de su zona, sin acercarse a menos de 8 studs del borde.
  Pingüinos y focas con más radio y más velocidad; 3 garzas en la orilla.
- **El lago de los koi**, grande (radio 22; antes un estanque): 10 koi en
  círculo, el puente, 16 nenúfares con flor, y en la orilla cerezos, piedras con
  musgo y faroles japoneses (no salían: el propio lago "apartaba" su orilla).
- **Muros entre zonas** (el dueño: "un muro bonito y tematizado entre cada zona,
  que se irán desbloqueando mientras pasas canciones; cada muro con su puerta
  estilizada; solo a mí se me abren"; y luego "cada muro con decoración de su
  zona"): 8 muros rectos (`Lobby.ZONE_WALL`, `zoneWalls`), del seto a los
  peñascos, 10 de alto, con una barrera invisible encima (no se salta desde un
  árbol). Cada CARA viste su zona: granja (tablones rojos, cruces blancas, heno,
  jardineras), otoño (piedra, calabazas, hojas, guirnalda), bambú (encalado con
  tejas, bambú, farolillos), selva (piedra con musgo, lianas, helechos), oeste
  (tablones, barriles, ruedas de carreta), desierto (arenisca, almenas,
  vasijas), sabana (adobe pintado, hierba seca, vasijas), invierno (pizarra,
  nieve, carámbanos, ventisqueros). En medio, una puerta de dos hojas entre dos
  torres, con el nombre de la zona a la que se entra. **Solo se abren para el
  dueño** (`Config.editors`, en `LobbyGates`), hacia el lado contrario de donde
  viene; para los demás, cerradas. Las rocas y matas del borde se apartan al pie
  del muro. ~1.700 piezas (tope de la prueba del lobby: 30 000).
- **Las puertas del seto** (el dueño: "el marco redondo con la puerta cuadrada
  buguea la animación y se traspasa"): detrás de cada puerta está el arco
  redondo de la cúpula de cristal, y las hojas se abrían 100° hacia la zona,
  atravesándolo (y metiéndose en las torres, y empujando al que venía de la
  zona). Ahora se abren hacia el PARQUE, 88°, sobre una bisagra un poco dentro
  del hueco, con un rebote suave, y no chocan mientras se mueven.
- **Dinero de pruebas del dueño**: en su panel (botón Dueño), notas ±1000,
  corazones ±5 y cubos ±1, y "0" para vaciar (remoto `OwnerWallet` en
  `ProgressService`, que comprueba que es el dueño). Probado: suma y quita bien.
- La prueba de los noobs que montan fallaba a veces (100 s no siempre bastaban
  con los paseos más largos): ahora simula 160 s.
- **PUBLICADO** a petición del dueño (21/11): guardado como versión 900 y
  publicado con Alt+P (registro de Studio: "Publish succeeded", 21/11 23:42 UTC).

### ZONAS CERRADAS y LA VIDA DE LAS 8 ZONAS (21/11/2026; el dueño: "verificar que las paredes invisibles no permitan entrar a las zonas sin autorización, solo por las puertas; que no puedan saltar la pared" y "estudiar y mejorar todas las zonas de los biomas, darle más vida, mejor distribución, que los animales no estén escondidos o atraviesen cosas, con partículas y efectos de su bioma, sin texturas que parpadean"; visto con Play)

**Cerrar las zonas.** Lo que pasaba: las puertas del SETO se abrían para todos
(solo las de los muros entre zonas eran del dueño), así que cualquiera entraba.
- `Lobby.ZONE_UNLOCK` (vacío = cerradas; a futuro, el nivel que abre cada zona),
  `Lobby.zonasAbiertas(player)` / `Lobby.puedeEntrarZona(set, id)` /
  `Lobby.zonaDelPunto(p)`.
- `ZonasService.server.luau` (nuevo): pone a cada jugador el atributo
  `ZonasAbiertas` ("*" al dueño, `Config.editors`; los demás, las de
  `ZONE_UNLOCK` que tengan) y es EL VIGILANTE: dos veces por segundo, quien esté
  dentro de una zona que no tiene abierta vuelve al último sitio permitido (o
  delante de la puerta, del lado del parque).
- `LobbyGates`: cada puerta del seto se abre solo a quien tiene su zona; la de un
  muro, a quien tiene las dos. Manda solo el atributo del servidor.
- Techo invisible sobre todo el seto y las puertas (`SetoVeto`, de 13,5 a 260 de
  alto) y el de los muros entre zonas subido a 260 (`MuroVeto`).
- Probado con Play quitándole el permiso al dueño: la puerta no se abre y es
  sólida; andando y saltando contra ella se queda en el seto (r = 291); puesto
  ENCIMA del seto y andando hacia fuera, no pasa; metido a la fuerza dentro de la
  granja, el vigilante lo devuelve a la plaza.

**La vida de las zonas** (`BiomasVida.luau`, nuevo; se arma desde `biomes()`).
Visto desde arriba con Play: en las 8 zonas el centro estaba casi vacío.
- Escenas nuevas en los huecos, cada una buscando sitio libre (en espiral, sin
  pisar caminos, agua ni lo de antes): granja (huerto de frutales con valla,
  colmenas con abejas, girasoles con espantapájaros, molino, pozo, carro de heno);
  otoño (TRONCO HUECO que se cruza por dentro, corro de setas mágicas, ruinas con
  hiedra, árbol con columpio); bambú (TÚNEL DE BAMBÚ con faroles, puerta de luna,
  casa de té, bonsáis, pasaderas); selva (ARCO DE RAÍCES, cabezas de piedra,
  columnas caídas, helechos y hojas gigantes); oeste (BANCO, HOTEL y SHERIFF en
  la calle con barriles y amarres, MINA con raíles y vagoneta, arcos y pilares de
  roca); desierto (ruinas de columnas con obelisco, BAZAR de toldos, cañón con
  arco de roca, esqueleto, dunas); sabana (termiteros, roquedal, MIRADOR de
  safari, pasto alto); invierno (CUEVA DE HIELO con montículos de nieve y
  carámbanos, cabaña con chimenea que humea, leña y trineo, cascada helada,
  cristales de hielo propios, muñecos de nieve).
- La selva: árboles de selva (`BiomasVida.arbolSelva`: raíces, copa en tres
  pisos, lianas) en vez de solo palmeras, que parecían árboles secos.
- EL RELLENO DE LOS CLAROS: se recorre la zona en rejilla barajada y en cada claro
  de más de 10 studs se pone un grupito de la zona (hasta 10 por zona).
- ~+7.300 piezas: el tope de la prueba sube a 38.000 (StreamingEnabled y
  CalidadGrafica para el móvil).

**El ambiente** (`AmbienteZonas.luau`, cliente, nuevo; lo arranca LobbyLife):
solo alrededor del jugador y solo en su zona. Hojas que caen (otoño), pétalos y
luciérnagas (bambú), luciérnagas, mariposas y bruma (selva), mariposas y polen
(granja), polvo con viento (oeste, sabana), arena a ras de suelo y remolinos
(desierto), nieve (invierno). Texturas de cubitos propias, blancas y teñidas
(`assets/ambiente`, subidas). Menos partículas en calidad media y baja.

**Los animales.** Solo esquivaban los sitios grandes y las lagunas. Ahora el
servidor hace `Lobby.mapaObstaculos` (casillas de 2x2 con lo que está a la altura
de un animal: troncos, rocas, faroles, casas, muros) y lo deja en
`ReplicatedStorage.LobbyMapaFauna`; `LobbyFauna` no va ni pasa por ahí (el camino
se mira cada 1,5 studs) y no se mete en el bosque del fondo. Con Play: 8 de 221
"dentro de algo", casi todos peces koi bajo el puente.

**Parpadeos** (un detector de caras en el mismo plano, pasado en Studio): arreglados
los de los remates de los muros, las bandas de las puertas, el umbral, los
tablones de los puentes, y lo nuevo. Y en `Decor` (solo en el lobby, voxel) cada
pieza sale unas centésimas de otro tamaño: las calabazas, cerezos y cactus
tenían cubos iguales cara con cara.

### Granja, segunda vuelta y animales que ya no huyen (21/11/2026; el dueño: "los cultivos con una estructura elevada para que no traspase el césped", "el molino lo veo al revés y no veo grandes cambios", "que los animales que corren del jugador no se alerten ni corran de ti"; visto con Play)
- Los CAMPOS de la granja son BANCALES de madera (1,4 de alto, tablas que no
  coinciden cara con cara): el pasto del terreno ya no asoma entre las hileras.
- El MOLINO nuevo mira al camino (las aspas de Decor van a -z) y es más grande.
- Más cambios que se ven a la primera: VALLAS de postes y travesaños a los dos
  lados del camino de entrada (saltando faroles y bancas) y un ESTABLO rojo con
  cercado blanco, pacas, abrevadero y veleta.
- Las pasaderas del bambú, más altas (el pasto las tapaba).
- LOS ANIMALES YA NO HUYEN DE TI: los asustadizos (conejos, ciervos...) no se
  alertan ni corren al acercarte (`LobbyFauna.HUYEN_DEL_JUGADOR = false`). Siguen
  huyendo de los cazadores de su zona y en los eventos que lo piden. La prueba
  dice ahora "el conejo ya no huye si llegas corriendo".

### Las zonas, más LINDAS: luz, sonido, relieve y fondo (21/11/2026; el dueño: "ha mejorado, pero las zonas tienen sus cosas y no son lindas... que entres y realmente se sienta lindo y vivo todo el lugar, el nivel debe subir"; visto con Play)
Estudio: lo que afeaba no era la falta de cosas, sino la IMAGEN: suelo de mesa
plana, cada zona acabando en un muro gris, la misma luz en todas, silencio y
nada moviéndose en el cielo. Lo hecho:
- COLOR DE CADA ZONA (`AmbienteZonas.COLOR`): un filtro propio, "ZonaColor"
  (la Atmosphere no se toca: la usa la cúpula), que entra suave: granja dorada,
  otoño cálido, bambú rosado, selva verde y húmeda, oeste anaranjado, desierto
  claro, sabana dorada, invierno frío.
- SONIDO DE CADA ZONA (`AmbienteZonas.SONIDO`, Pro Sound Effects, libres; los 8
  comprobados cargando en Studio): campo con pájaros e insectos, bosque
  tranquilo, pájaros de montaña, selva, viento del oeste y del desierto,
  cigarras, viento suave en la nieve. Entran y salen con fundido.
- BANDADAS (`AmbienteZonas.AVES`): pájaros de cubitos que dan vueltas en lo alto
  de tu zona (golondrinas, cuervos, grullas, loros, buitres...), aleteando.
- PECES que saltan de vez en cuando en las lagunas de agua, con salpicadura.
- LOMAS de terreno (`BiomasVida`, LOMAS) en los claros libres, del material de
  la zona; en el desierto, DUNAS de arena de verdad (las de piezas puntiagudas
  se quitaron) y en el invierno ventisqueros.
- LADERA DEL FONDO: una pendiente de terreno hasta media altura de los
  peñascos (sin pisar lagunas, sitios ni el portal de los noobs).
- LOS PEÑASCOS de granja, otoño, bambú y selva ya no son de piedra gris: son
  colinas de hierba y hojarasca (mismos bloques, otro color y textura).
- (Revisadas a ras de suelo con Play las 8: bambú, oeste, sabana e invierno
  también.) En el invierno quedaban cristales rosas del decorado antiguo: ahora
  son de hielo (`BiomasVida.cristalesHielo`, también en `SCENE.invierno`). Copos
  de nieve algo más pequeños (de cerca se veían enormes).
- PINGÜINOS Y FOCAS repartidos (21/11/2026; el dueño: "saturados en el mismo
  sitio, que sean varias líneas de pingüinos por la zona y varias focas así"):
  antes, una fila de 7 pingüinos y 3 focas, todos en el lago helado. Ahora cuatro
  filas de pingüinos (lago, este, entrada y fondo; 17 en total) y tres parejas de
  focas (lago, hielo pequeño y rocas), con sus sitios nuevos en `Lobby.LANDMARKS`
  (`pinguinosEste`, `pinguinosEntrada`, `pinguinosFondo`, `focasHielo`,
  `focasRoca`; no apartan nada). Visto con Play.
- LA SABANA Y LOS PRADOS (21/11/2026, cuarta vuelta: "sigue con la sabana y
  todo lo demás"; visto con Play): la tierra de la sabana pasa a un dorado
  cálido (el color del material Mud, solo lo usa ella y el barro), tres acacias
  más en el centro pelado (`Lobby.ACACIAS`), y PRADOS (`BiomasVida`, PRADOS):
  corros de matas de hierba fina de cubitos por los claros. Sabana: 22 corros
  de pasto dorado alto; granja: 9 prados de flores silvestres altas (blancas,
  amarillas, lilas, rojas; asoman sobre el césped del terreno); oeste: 6 de
  hierba seca. Los animales pasan por en medio. Tope de piezas de la prueba:
  39.000.
- PRADOS EN LAS DEMÁS ZONAS (21/11/2026, quinta vuelta: "sigue con las demás
  zonas"; visto con Play): otoño, 12 alfombras de hojas caídas (planas, en cuatro
  tonos); bambú, 8 prados de hierba fina con flores rosas y blancas; selva, 8
  de flores tropicales sobre tallos altos (rojas, naranjas, moradas, amarillas);
  desierto, 5 de matas secas; invierno, 7 de hierba helada. Tope de piezas de
  la prueba: 40.500.

### Los noobs vestidos según su zona y sus portales tematizados (21/11/2026; el dueño: "los noobs que salen del portal tendrán variaciones de ropa según el bioma en el que estén, y su portal tematizado con la zona"; visto con Play)
- `LobbyFauna.ROPA_NOOB` (el `build` de las especies recibe ahora la zona):
  granja, camisa roja con peto vaquero y sombrero de paja; otoño, leñador de
  cuadros con gorro de lana; bambú, kimono índigo con faja y sombrero cónico;
  selva, explorador caqui con mochila y sombrero de safari; oeste, vaquero con
  chaleco, pañuelo rojo y sombrero; desierto, túnica, faja y turbante; sabana,
  guarda de safari con casco y prismáticos; invierno, abrigo naranja, bufanda,
  gorro con pompón y manoplas. Con mangas, las manos van aparte; todos con botas.
- `PORTAL_ESTILO` y `portalAdornos` (Lobby): cada portal con su material, su
  remate, su velo de color y sus adornos: madera y heno (granja), troncos con
  hojas (otoño), torii rojo con dintel negro (bambú), piedra con musgo y lianas
  (selva), tablones con tirantes y herradura (oeste), arenisca y oro (desierto),
  madera con colmillos y paja (sabana), hielo con nieve y carámbanos (invierno).
- CINCO TRAJES POR ZONA Y MÁS NOOBS (21/11/2026; el dueño: "unos 5 trajes por
  zona para que todos los noobs no parezcan una simple copia, y que salgan más
  noobs del portal"; visto con Play en la granja): cada zona tiene 5 paletas
  (camisa, mangas, pantalón, acento, sombrero) y varias prendas (peto, cuadros,
  chaleco, poncho, haori, mochila, bandolera, capa, bolsillos, bufanda,
  plumas...) y sombreros (paja, gorra, pañuelo, lana, orejeras, cónico, cinta,
  safari, vaquero, sombrero plano, turbante, velo, fez, casco, capucha); el
  traje n junta la paleta n con una prenda y un sombrero distintos
  (`LobbyFauna.ROPA_NOOB[zona]` = lista de 5; se reparten por turnos). Y salen
  CINCO noobs por portal (antes dos): uno por traje.

### Los noobs con ROPA DE VERDAD y sombreros 3D (21/11/2026; el dueño: "la ropa de los noobs es muy sencilla y los sombreros no se ven bien, no se ve nada orgánico y bien trabajado"; visto con Play, fila de muestra)
- El noob es ahora un cuerpo R6 con sus nombres (Torso, Head, Left Arm...) y un
  Humanoid (sin nombre ni vida a la vista): lleva CAMISA y PANTALÓN de Roblox de
  verdad. Se quitaron las cajas de color que hacían de ropa.
- Los 40 trajes (8 zonas x 5) están en `Animales/RopaNoob.luau` (datos puros).
  `tools/noobs/ropa_json.luau` los pasa a `assets/noobs/ropa.json` y
  `tools/noobs/ropa.ps1` dibuja cada camisa y pantalón en la plantilla R6 (585 x
  559): tela con grano, sombras en los lados, costuras, cuadros o rayas, peto
  vaquero, tirantes, chaleco, botones, bolsillos, cuello en V, faja, kimono
  cruzado, abrigo acolchado con cuello de pelo, poncho, bufanda, cinturón con
  hebilla, rodilleras, botas, túnica. 80 plantillas subidas (`RopaNoob.IDS`;
  la lista en `assets/noobs/ids_ropa.txt`).
- Los SOMBREROS son mallas 3D generadas en Studio (generate_mesh), con su
  textura: paja con lazo, safari, vaquero, plano negro, gorro de lana con
  pompón, cónico de paja, gorro de orejeras, fez, gorra, pañuelo, salacot,
  turbante y orejeras redondas (`RopaNoob.SOMBREROS`: malla, textura, tamaño
  original, tamaño y altura). Van como SpecialMesh en el código (no dependen
  del place); algunos trajes los tiñen (`tint`). El velo y la capucha se
  probaron y se quitaron (el velo tapaba la cara; la capucha quedaba como un
  bulto).
- Mochila y prismáticos siguen como piezas 3D aparte.

### Noobs: PACK DE ANIMACIONES, objetos en la mano, montar bien sentados, 20 trajes por zona y NOOBS DE OFICIO (22/11/2026; el dueño: "ajusta los sombreros, varios mal ubicados; crea un pack de animaciones bien detalladito; que queden bien sentados en los caballos, camellos...; si van a alimentar saquen la manzana o la fruta; al menos 20 variantes de ropa por bioma; noobs con rastrillos, picando hielo, haciendo tareas"; visto con Play)
- `AnimNoob.luau` (cliente, nuevo): esqueleto R6 propio (cadera, torso, cuello,
  hombros, piernas) y una biblioteca de MOVIMIENTOS que se mezclan al cambiar
  (0,3 s): idle (respira, cambia el peso, mira alrededor), walk, wave, pet, feed
  (mete la mano al bolsillo, saca la comida, la ofrece, se la comen y vuelve),
  brush, milk (sentado en su taburete con el cubo), eggs (con la cesta), shear,
  fetch (lanza el palo), ride (a horcajadas, riendas, se mece con el paso) y los
  OFICIOS: rake, hoe, water, chop, icepick, sweep, shovel, pan, lasso,
  binoculars, machete, pick.
- OBJETOS de cubitos que aparecen en la mano cuando toca (manzana, zanahoria,
  heno, hueso, pescado, maíz, plátano, bambú, hojas, sandía, huevo, cepillo,
  tijeras, palo, cesta, prismáticos, rastrillo, azada, regadera, hacha, pico,
  escoba, pala, batea, lazo con su aro, machete) o en el suelo (taburete, cubo,
  leña, bloque de hielo, saco). `AnimNoob.COMIDA`: qué come cada animal.
- MONTAR: el noob se sienta cada momento encima del ASIENTO de la silla del
  animal (o la giba del camello), que sube y baja con su paso (antes, una
  altura calculada con el cuerpo viejo: quedaba mal).
- SOMBREROS: revisados de frente y de perfil; la gorra llevaba la visera atrás
  (girada) y el pañuelo era pequeño (más grande).
- 20 TRAJES POR ZONA (`Animales/RopaNoobTrajes.luau`, generado por
  `tools/noobs/generar.luau`): 1-5 los de siempre, 6-15 combinados de la paleta
  de cada zona, 16-20 ROPA DE TRABAJO con su oficio. Las plantillas iguales
  comparten imagen (huella md5): 93 nuevas subidas (`tools/noobs/ids_ropa.luau`,
  `assets/noobs/todos_ids.txt`). `LobbyFauna.vestirNoob`: los del portal cambian
  de traje cada vez que salen.
- NOOBS DE OFICIO (`oficioThink`): 4 por zona trabajando en su sitio
  (`OFICIO_SITIO`): rastrillar, cavar y regar los bancales de la granja; cortar
  leña y rastrillar hojas en el otoño; barrer junto a la pagoda y rastrillar el
  jardín zen; machete y recoger fruta en la selva; lazo, pala y batea en el oeste;
  arqueólogos con pala y prismáticos en el desierto; prismáticos en la sabana;
  picar hielo en el lago helado y cortar leña en el invierno. Trabajan un rato,
  descansan y cambian de punto.

### PUEBLITOS: zonas más largas, un pueblo en cada una y la vida de los noobs (22/11/2026; el dueño: "que se sienta vivo... noobs llevando carretillas, cultivando, pruebas de tiro en el oeste... que no se repitan, cada zona como su mini pueblito", "si te hace falta espacio haces más espacio, cuevas de minería o cosas subterráneas, no hay excusa de cosas mediocres"; visto con Play)
- **Zonas más largas** hacia fuera, sin quitar sitio a las demás: `Lobby.BIOME_RING.outer` de 466 a **596** y `GROUND_RADIUS` de 480 a **610**. Con ellas se movieron los peñascos (178), la pared invisible, el bosque del fondo, la ladera (`BiomasVida`, ya sin números a mano), el portal de los noobs, el mapa de obstáculos (`MAPA.lado` 620), las montañas (800-880), las nubes y la niebla (fin 1150).
- **Un pueblito por zona** (`PueblosZonas.luau`, se arma en `Lobby.biomes` antes que las escenas, así lo demás se aparta), en la franja nueva:
  - una **plaza** con su centro: pozo, fogata, campana, tótem, molino de agua, fuente, baobab o escultura de hielo;
  - **4 casas** alrededor y **2 calles** con vecinos, del estilo de su zona: dos aguas con nieve, pagodas, casas sobre pilotes, fachadas falsas del oeste, azoteas y cúpulas, chozas redondas;
  - cada casa con su **oficio** en la puerta: yunque y fragua, horno, leñera, telar, tinajas, secadero, carro, mesa;
  - **mercado** con puestos, **4 huertos** con valla y su cultivo, y un **camino con faroles** buscado sin pisar lagunas ni sitios;
  - al fondo, **lo característico de la zona** (el dueño: "la cueva era un ejemplo, no en todas"):
    - solo el **oeste** tiene la **MINA DE ORO** con escalera a una sala bajo tierra (terreno vaciado, techo de roca), vetas y montón;
    - los demás: **silos** (granja), **aserradero** con rueda de agua (otoño), **santuario** pagoda de tres pisos con gong (bambú), **árbol gigante** con casa y puente colgante (selva), **noria** con alberca y descanso de caravana (desierto), **lapa**, la gran choza de reuniones con tambores (sabana), y **termas** humeantes con sauna (invierno).
- **ACTIVIDADES de los noobs de oficio** (`ActividadesNoob.luau` + `oficioThink` en `LobbyFauna`): **8 por zona**.
  - Eligen una actividad que no hayan hecho hace poco y que no esté haciendo otro; como mucho, una pareja charlando por zona.
  - Hay cuatro tipos:
    - **fijo**: tiro al blanco, guitarra, yunque, horno, pescar, picar hielo, meditar...
    - **ruta**: carretillas con su carga, sacos, tablones, leña, cubos, jarras, la vagoneta de la mina...
    - **pareja**: charlar, regatear, guerra de bolas de nieve...
    - **circuito**: patinar en el lago helado.
  - Los sitios de las escenas se publican en `ReplicatedStorage.LobbySitiosVida`.
- **RUTAS** (`RutasNoob.luau`; el dueño: "se quedan trabados caminando sobre las vallas, no llegan a su punto"):
  - Los noobs buscan el camino con **A\*** en la rejilla de 2 studs del mapa de obstáculos, sin cortar esquinas, sin lagunas y sin salirse de su zona.
  - Alisan el camino (tramos rectos, giros en las esquinas).
  - Si en 3 s no avanzan, vuelven a buscar. Si no hay camino, no van a ciegas: eligen otra cosa.
  - Lo pisable se guarda por casilla, y como mucho hacen 3 búsquedas por fotograma.
- **SOMBREROS Y ACCESORIOS** (`RopaNoob`; el dueño: "algunos sombreros se ven muy arriba; 20-25 variables bien ejecutadas de sombreros y accesorios por sección; expresiones distintas conservando la sonrisa"):
  - **32 sombreros**: 19 nuevos generados en Studio (bombín, boina, gorra plana, pescador, minero, cocinero, chistera, kufiya, kufi, jardinero, cazador, borla, gaucho, canotier, cinta, trampero, sheriff, palma, gele). Todos ajustados en una fila de prueba; los que flotaban, bajados.
  - **Accesorios de piezas**: cinturón, cinturón de herramientas, faja, bandolera con bolso, cartuchera, bufanda, collar, collar de cuentas, delantal, pañuelo al cuello, placa, cadena de reloj, cantimplora, gafas, gafas de sol, pluma y flor en el sombrero.
  - **24 LOOKS por zona** (`RopaNoob.LOOKS`): sombrero + tinte + 1-2 accesorios con los colores de la zona. Se eligen aparte del traje: 20 trajes × 24 looks.
  - **CARAS** según lo que hacen, siempre sonriendo: gusto, concentrado, risa, guiño, sonrojado, esfuerzo, soñador y carcajada (`tools/noobs/caras.ps1` las dibuja).
- **Pruebas**:
  - El tope de piezas del parque es 55 000.
  - En `LobbyFauna.spec`: 64 noobs de oficio, 280 s simulados, y se cede el turno para que Studio no corte la prueba.

### Noobs VIVOS: charlas por turnos, bocadillos, casas, saludo y golpes que se notan (22/11/2026; el dueño: "que todo sea bien interactivo, que los noobs tengan buenas animaciones con sus herramientas, que cuando hablan se sientan vivos, que entren a sus casitas, que tengan sus tareas bien programadas"; visto con Play)
- **Charlas por turnos**:
  - El que empieza la charla lleva la conversación (frases de `FrasesNoob.luau`: comunes y de cada zona, sin reglas de juego).
  - El que habla gesticula (`talk`, cara de risa); el otro escucha (`listen`: asiente, se cruza de brazos, manos en la cintura o en la barbilla).
  - Al acabar, a veces se ríen los dos (`laugh`, cara de carcajada).
  - **Bocadillos** sobre la cabeza (madera oscura, letra crema, solo de cerca).
  - Trabajando, de vez en cuando dicen algo ("Ya casi termino").
- **Entran en sus casas**: actividad `casa` (a la suya, que les toca la primera vez) y `visita` (a otra).
  - Van a la puerta (`Puerta_<casa>`), la puerta se abre hacia dentro sobre su bisagra, cruzan, se quedan dentro 10-26 s, salen y la puerta se cierra.
  - En las casas sobre pilotes de la selva suben y bajan la escalera.
  - A veces se despiden ("¡Ahora vuelvo!").
- **Saludar**: cada noob tiene un botón "Saludar" (E). Al pulsarlo deja lo que hace, se gira hacia el jugador, saluda con la mano y le dice algo de su zona; luego sigue con lo suyo.
- **Herramientas con peso**:
  - El martillo sube despacio, baja de golpe y rebota.
  - En el momento del impacto cada herramienta suelta lo suyo, solo en el cliente: chispas en el yunque, astillas en la leña, tierra con la azada y la pala, esquirlas de hielo, hojas con el machete.
- **Caras**: "concentrado" y "esfuerzo" redibujadas (antes, con las cejas hacia el centro, parecían enfadados).

### Pulido de los pueblitos (23/11/2026; el dueño: "publica y sigue puliendo"; visto con Play)
- Comprobado con Play:
  - las puertas giran 100° al entrar y salir;
  - en la selva los noobs suben la escalera de su casa sobre pilotes (hasta 3,5 de alto);
  - los golpes de herramienta sueltan sus partículas.
- **Árbol gigante** (selva):
  - la copa va en racimos alrededor, con lianas colgando (antes eran tres losas planas);
  - lleva faroles de papel con luz en las plataformas;
  - el árbol pequeño del puente tiene copa de verdad (antes parecía una mesa).
- **Noria** (desierto): una llanta de tablas con radios y cangilones (antes un disco con otro de arena encima: parecía un espejo).
- **Las ruedas giran**: la noria y la rueda del aserradero son modelos con la etiqueta `RuedaGira` (centro, eje y velocidad). `AmbienteZonas` las hace girar despacio, solo cerca de la cámara y en el cliente.
- **Silos**: uno de chapa limpia y otro oxidado (antes los dos parecían iguales).

### Más vida y cosas que se mueven; noobs sin globos de texto (23/11/2026; el dueño: "sigue añadiendo más vida y cosas dinámicas a los biomas" y "que los noobs no tengan globos de texto"; visto con Play)
- **Sin globos de texto**: los bocadillos quedan apagados (`BOCADILLOS = false` en `LobbyFauna`). Las charlas siguen por turnos con sus gestos (hablar, escuchar, reír) y sus caras; el saludo, con la mano y la cara.
- **Lo que gira** (etiqueta `RuedaGira`; `AmbienteZonas` lo gira en el cliente, solo cerca de la cámara y ahora también en el parque):
  - las aspas de los dos molinos (`Lobby.aspasQueGiran`: el de la granja y el del jardín del parque);
  - las aspas de la bomba de agua de la plaza del oeste;
  - la noria y la rueda del aserradero.
- **Lo que se mece con el viento** (etiqueta `Balancea`: pivote, eje, amplitud, frecuencia; un vaivén con racha):
  - banderines de colores cruzando las calles laterales de cada pueblo (32 cuerdas);
  - ropa tendida detrás de las casas (24 tendederos);
  - la campana de la plaza del bambú y su mazo.
- **Fuegos que titilan** (etiqueta `Parpadea`): la luz de fraguas, hogueras, antorchas de la plaza y antorchas de los caminos sube y baja como una llama.
- (23/11/2026, el dueño: "el botón para hablar con los noobs tapa todo en celular, mejor no hablar con ellos") **sin botón "Saludar"** en los noobs (`BOTON_SALUDAR = false` en `LobbyFauna.start`; los animales siguen con su "Acariciar").

### Pulido: nada se atraviesa en los pueblos (23/11/2026; el dueño: "sigue puliendo detalles"; revisado con Play)
- **Revisión automática de solapes** en los 8 pueblos: cosas cuyo centro cae dentro de una casa, un puesto, un huerto, el montón o las vetas. Salieron 98, ahora 0:
  - las casas de la plaza se metían en las primeras de las calles laterales: ahora van a ±40°/±140° (antes ±48°/±132°) y las calles empiezan 5 studs más fuera (casas en 37, 59 y 81; banderines en 48 y 70);
  - los puestos del mercado se metían en las casas de la plaza: ahora van a los lados de la plaza (±65°, a 21 del centro);
  - el montón de la mina del oeste estaba dentro de los establos: ahora va junto a la calle de la mina.
- **Nombres repetidos** que confundían a los noobs (iban al sitio equivocado y la puerta no se abría):
  - el aserradero grande del otoño ahora se llama "Serreria" (la casa del pueblo sigue siendo "Aserradero");
  - la casa "Mercado" del otoño es ahora el "ALMACÉN" (así no choca con los puestos).

### EL DUELO DE LÍNEAS, minijuego 3 de 5 (28/11/2026; paquete del dueño en 8 zips, `assets/minijuegos/3-duelo`, guía `IMPLEMENTACION.md`; el dueño: "bueno listo, a trabajar"; visto con Play)
- **Dónde**: el paquete decía "en lugar del Laberinto", pero ese sitio ya es la
  Galería. Va en el prado de la antigua Lluvia de notas, un poco al sur y al este
  (`Lobby.MINIGAMES.duelo`, grid 35.5, 6.5): en el sitio exacto del prado, el
  palco y las gradas pisaban la cabaña de donadores y la tienda (la pista va
  girada 45° y sus torres de las esquinas llegan a ~60 studs del centro).
  **Comprobado con Play: ninguna pieza de la zona se toca con nada del parque.**
  La zona (544 piezas: pista de 24×24 casillas, 4 palcos, gradas, marcador,
  metrónomo, palanca de autómatas, 4 marcas de cola) la arma `ConstruirZonaDuelo`
  en `gameFrame("duelo")`.
- **Quién**: Don Agujas (golem guardagujas), Paco Bocina (cuervo comentarista) y
  Tomasa Remaches (mecánica), con sus clips, diálogos y voces
  (`GolemsDataDuelo`, `PersonajesDataDuelo`, `PersonajesDuelo`, `DialogosDuelo`;
  `RegistroRitmo` v3 registra los 5 minijuegos de una vez).
- **El juego** (`Minijuegos/Duelo`: `DueloLogica` reglas, `DueloJuego` cliente,
  `VFXDuelo` líneas y efectos, `DueloUIConfig` pantallas; servidor
  `ServerScriptService/Minijuegos/DueloServidor` + `DueloBot`, lo arranca
  `DueloService`; cliente `MinijuegoDuelo` + `DueloUI`): al pisar una de las 4
  marcas de la entrada se abre el menú con la COLA de hasta 4; "¡A la pista!" (o
  pisar la marca) y a los 10 s empieza. Cada jugador va a su palco y dirige su
  línea: A/D o flechas (en móvil, tocar a un lado) para girar en el SIGUIENTE
  tiempo; justo en el tiempo = tramo dorado (+3). Muro o rastro = fuera. Gana la
  última línea; al mejor de 3; cada 32 tiempos más rápido (100 → 136 bpm). Si
  juegas solo, autómatas de relleno (palanca en el menú o en el pabellón).
  Premio: `ClaimMinigame("duelo")` (tarifa 1, tope 25, espera 60 s), recortado
  en el servidor con `DueloServidor.scoreMaximo`; la distancia permitida para
  cobrar es 64 studs (los palcos están a ~49 del centro).
- **La pantalla** (`DueloUI`, el constructor de `CombaUI`): las maquetas se
  completan (nombre de la 4ª plaza, botones de verdad para la X y la palanca, el
  cartel de aviso y el borde de choque dentro del HUD, la capa de "fuera" en las 4
  tarjetas). Cola con tú / otro / autómata / libre; tarjetas con emblema y color
  de cada línea, rondas ganadas y giros dorados; el aro del pulso se cierra hacia
  el siguiente tiempo; el chevrón de tu lado empuja al girar (dorado si aciertas);
  avisos de giro dorado, más rápido y fin de ronda; resultados con podio, sello y
  números.
- **Arreglos al paquete**:
  - `ConstruirZonaDuelo`: el ancla `Rejilla_Origen` trae `celda` como número y
    tumbaba la construcción de TODO el parque;
  - `DueloBot` buscaba `DueloLogica` a su lado (aquí vive en ReplicatedStorage) y
    dejaba al servidor esperando para siempre;
  - durante la ronda los personajes ya no sacan bocadillos (tapaban las flechas y,
    en móvil, media pantalla); al empezar cada ronda se callan; hablan en el menú,
    entre rondas y al final;
  - de la ronda 2 en adelante ya no avisa "transición no válida juego -> cuenta".
- **Imágenes**: 100 subidas (83 de pantalla y 17 de efectos), ids en
  `assets/minijuegos/3-duelo/ids_imagenes.json` → `IdsDuelo` con
  `tools/minijuegos/ids_duelo.luau`; `VFXDuelo.Texturas` los toma de ahí.
- **Sonidos**: 131 en 4 hojas subidas (juego con la música a 100/112/124/136 bpm,
  Don Agujas, Paco y Tomasa; `assets/minijuegos/3-duelo/_hojas`,
  `plan_hojas_duelo.json`) → `SonidosHojasDuelo` con
  `tools/minijuegos/hojas_duelo.luau`. Estaban "en revisión" en Roblox al subirlas,
  y algunas texturas de efectos aún se procesaban al probar.
- Prueba `Tests/Duelo.spec` = las del paquete (lógica y autómatas) tal cual, con
  menos partidas; en Studio solo la parte rápida (entera con `lune run tools/test`;
  la rapidez de decisión, < 20 ms en Lune). Visto con Play: menú, cola con
  autómata, cuenta atrás, ronda con las líneas, resultados con +4 notas cobradas y
  "Salir" (todo vuelve a la normalidad). FALTA: probarlo con varios jugadores y que
  el dueño juegue una partida entera girando de verdad. SIN publicar.

### LA ORQUESTA DEL GRANERO, minijuego 4 de 5 (28/11/2026; paquete del dueño en `assets/minijuegos/4-orquesta`, guía `IMPLEMENTACION.md`; el dueño: "Sí, la Orquesta"; visto con Play)
- **Dónde**: el paquete la ponía en el prado de la Lluvia (ya es del Duelo). Va en
  el prado entre la Galería de juegos y la Academia del Editor
  (`Lobby.MINIGAMES.orquesta`, grid -5, 36.5), con caminos a los dos lados;
  comprobado con Play colocando la zona real (641 piezas): no toca nada.
- **Cómo se juega**: el que pulsa "Dirigir" en el atril es el DIRECTOR: elige qué
  animal toca en cada una de las 4 secciones (ranas, gallinas, vacas, patos; con
  Bravos se desbloquean cerdo, oveja, loro, cabra, perro, gato, elefante y
  pingüino), y en la pieza da la entrada a cada sección al compás (WASD / flechas,
  deslizar en el móvil o tocar la rosa). Los demás que están cerca son el
  PÚBLICO: dan palmas y llenan la Ovación (+10 % para todos). Una pieza por día
  (Polca del Pajar 104, Nana de la Vaca 88, Galop de las Gallinas 120 bpm).
  Maese Fuelle (golem), Remigio Pajares y Lula Clavijas, con sus voces.
- **Piezas del proyecto**: `MinijuegoOrquesta` (une zona, juego, pantalla,
  sonidos y premio; solo se entera quien está a menos de 45 studs), `OrquestaUI`
  (la pantalla, con retratos 3D de los animales), `OrquestaService` +
  `Minijuegos/OrquestaServidor` (el atril, el juicio de verdad y el pago), pago
  `"orquesta"` (tope 40, cada 30 s; el servidor lo recorta con lo que juzgó él).
- **Subido**: 142 sonidos en 4 hojas (`SonidosHojasOrquesta`) y 101 imágenes
  (`IdsOrquesta`, con `tools/minijuegos/ids_orquesta.luau`; el panel del atril
  medía 1060 de ancho y se subió a 1024, con su corte a escala).
- **Arreglado del paquete**: el premio no se cobraba nunca (por la red, la lista
  de premios llega con las claves en texto); los Bravos no se guardaban (vivían
  solo en un atributo: ahora en el registro del jugador, `_orquestaBravos`); el
  "en uso" / "N Bravos" de los músicos quedaba tapado por los botones; los
  bocadillos no tapan al director mientras dirige; el público lejano no ve el
  HUD ni oye la música.
- **Visto con Play** (con un autómata que daba las entradas a tiempo): atril,
  menú con los retratos, pieza entera con la orquesta, "¡BRAVO, MAESTRO!" al 100 %,
  músico nuevo desbloqueado, +63 notas cobradas, y al volver a entrar los Bravos
  seguían ahí. Pruebas: la del paquete en `Tests/Orquesta.spec` (Studio 438/438).
- FALTA: que el dueño dirija una pieza de verdad y probarlo con público (varios
  jugadores). Tres texturas de efectos recién subidas (haz, confeti, paja) aún las
  revisaba Roblox. SIN publicar.

### LA CAMPANERÍA, minijuego 5 de 5 (28/11/2026; paquete del dueño en `assets/minijuegos/5-campanas`, guía `IMPLEMENTACION.md`; el dueño: "sigue y publica"; visto con Play)
- **Dónde**: el paquete la ponía en {55, 5.5}, pero allí pisaba el camino de una
  puerta de zona. Probé 8 sitios colocando la zona de verdad: va en el prado
  entre el Tambor y el camino de la puerta de la Granja (`Lobby.MINIGAMES.campanas`,
  grid 58, 30), mirando a la plaza; no toca nada. Su sendero sale de ese camino.
- **Cómo se juega**: cooperativo, hasta 6. Pisar uno de los 6 círculos = esa
  campana es tuya (Do, Re, Mi, Sol, La, Do agudo). Por el raíl de cada campana
  bajan luces: se tañe al llegar abajo (Espacio, clic o el botón TAÑE; las notas
  largas se mantienen). Las campanas libres las toca un autómata de latón. Si
  todo el coro acierta una frase, repica la campana mayor. Todos cobran lo mismo.
  Una canción por día (Repique de Boda 100, Campanas del Alba 84, Tarantela del
  Campanario 126 bpm). Tío Crisol (golem horno), Adelina Repiques y Gaspar
  Cigüeño, con sus voces.
- **Piezas del proyecto**: `MinijuegoCampanas` (une zona, juego, pantalla,
  sonidos y premio; solo oye quien está a menos de 45 studs), `CampanasUI`
  (espera, reglas, cuenta, juego y resultados, con las caras de los campaneros),
  `CampanasService` + `Minijuegos/CampanasServidor`, pago `"campanas"` (tope 30,
  cada 30 s; el servidor lo recorta con lo que juzgó él).
- **Subido**: 142 sonidos en 4 hojas (`SonidosHojasCampanas`, con
  `tools/minijuegos/hojas_campanas.luau`) y 106 imágenes (`IdsCampanas`, con
  `tools/minijuegos/ids_campanas.luau`; el tablón de espera y la viga del
  campanario medían más de 1024 de ancho y se subieron a 1024).
- **Arreglado del paquete**: al acabar la canción no salían los resultados (los
  efectos usaban `GetDebugId`, que solo pueden usar los plugins); el premio y la
  ventana amplia no se leían bien (por la red las claves llegan en texto); si
  seguías en tu círculo, la siguiente espera tapaba los resultados (ahora se
  quedan hasta que los cierras); "Dejar la campana" justo al empezar te dejaba
  la pantalla de juego puesta; el público lejano oía la canción; los bocadillos
  tapaban los raíles mientras tocas.
- **Visto con Play** (con un autómata que tañía a tiempo): espera con las 6
  campanas y tu cara, la canción con el campanario, los raíles y los autómatas,
  "¡REPIQUE COMPLETO!" al 100 %, +45 notas cobradas, "Otra canción" (vuelve a la
  espera) y la siguiente canción sola si sigues en el círculo. Pruebas: la del
  paquete en `Tests/Campanas.spec` (~9.900 comprobaciones; Studio 439/439).
- FALTA: que el dueño toque una canción de verdad y probarlo con varios
  campaneros.
- **PUBLICADO** a petición del dueño (28/11, "sigue y publica"): la Orquesta a las
  21:54 UTC y la Campanería a las 22:36 UTC (guardado v1012; registro de Studio:
  "Publish succeeded").

### HISTORIA «La Última Nota», primera tanda: los personajes y los datos (29/11/2026; el dueño: "sigue trabajando"; visto con Play)
- Siguiendo el orden que recomienda la propia biblia (personajes primero), sin
  tocar nada visible del juego ni el LORE:
  - **ConstruirAnimal** ya sabe construir los personajes de la historia
    (`PersonajesHistoriaData`: "sombra_<nombre>"; `MentoresData`:
    "mentor_<nombre>"). El parche de las fases 2-3 se aplicó a mano: su
    `ConstruirAnimal` era de una copia antigua.
  - **La sombra** (Fase 2 datos + Fase 4 v2 clips y `Sombra`): Don Sordina, los
    Mudos Raso, Plomo y Polilla, Madama Batuta despierta y dormida.
  - **Los mentores** (Fase 3 datos y `Mentor` + Fase 5 clips): Doña Concha, Doña
    Tarabita, Capitana Diapasón, Maruja Cantera, Aníbal Barlovento, Pinta,
    Lucero y Lucero sin voz.
  - **Los 25 golems**: sus clips de la Fase 5, comprobados uno por uno contra los
    nuestros: idénticos, más el clip nuevo `despertar_historia`. Y
    `GolemHistoria` + `EscenasClips` (el índice de escenas de la Fase 5).
  - **StoryData** (los datos puros de la historia: 33 niveles, 25 teclas,
    desbloqueos, escenas, Páginas, logros, títulos) en `DancingLine/StoryData`.
- Pruebas nuevas: `Story.spec` (la del paquete) y `HistoriaPersonajes.spec` (cada
  personaje con sus grupos y clips; los 25 despertares). Studio 437/437.
- Visto con Play: los 14 personajes construidos en fila sobre una tarima
  (temporal, ya quitada), sin errores. A revisar: las dos Lucero salen mirando al
  lado contrario que los demás con el mismo giro.
- (Studio se había reiniciado y Rojo no estaba en marcha: se arrancó `rojo serve`
  y se conectó el plugin con "Connect" y "Accept", con permiso del dueño.)
- FALTA decidir con el dueño (PENDIENTES): si la biblia sustituye a `LORE.md`
  (cuentan mundos distintos), el Foso (la Galería que ya existe o el nuevo), y el
  modo Espejo y el Dúo de pareja, que no existen en el juego.

### UNA SOLA HISTORIA: `LORE.md` v2 (29/11/2026; el dueño: "combinar ambas historias en una sola historia con sentido, predominando un poquito más la de nuestro lore")
- `LORE.md` reescrito (el v1, en `docs/LORE_v1_hasta_29nov.md`). Base del LORE:
  la Partitura, las 7 Pistas, el Pentagrama, el Núcleo y la Mesa Mayor, Coda y
  Lira, Aria, el Fundido, el Silencio, la Línea (la última nota de Lira, el
  secreto del final) y la frase "Ninguna canción es eterna. Por eso se toca."
- De la biblia, todo dentro: el Gran Teatro (en el Núcleo), Madama Batuta, Don
  Sordina y el Calderón (Coda bajó el fader; Sordina hizo eterna la pausa: el
  mismo miedo, dos caras), los Mudos (= los Enmudecidos), Lucero (la aprendiz de
  Aria) y Pinta, los cinco mentores (uno por Pista), las 25 teclas-golem
  repartidas por Pista, el día como reloj (un cielo por Pista), el Concertino =
  nivel del Guardián Mayor, las 10 Páginas, el Gran Teclado y el Escenario en el
  Campamento, el Foso (la Galería como primera sala, propuesta), el final de la
  fermata (Coda sube el fader, Sordina suelta el Calderón, Lucero toca la nota
  26), el Final B y el Bis.
- Pendiente: que el dueño lo lea; confirmar el Foso y los modos Espejo y Dúo de
  pareja. `StoryData` sigue los 5 actos de la biblia: se reordenará cuando se
  lleve la historia al juego.

### LA CAVERNA (tanda 1 del Campamento en dos pisos): la cueva vacía y su montacargas (29/11/2026; plan `PLAN_LOBBY_ARRIBA_ABAJO.md`, aprobado con "Dale"; visto con Play)
- **Qué es**: una cueva enorme bajo todo el parque (en la historia, «el Foso»).
  Suelo a y -108, techo a -48 (unos 60 de alto), radio 226 (roca hasta 244).
  Es de terreno: roca con bultos en paredes y techo, suelo de tierra con
  montículos de barro, una plaza empedrada en el centro (radio 42), un anillo de
  camino a 120 con radios hacia la plaza y 6 columnas de roca.
- **Ambiente** (unas 950 piezas): estalactitas y estalagmitas, raíces que
  cuelgan, setas que brillan (la mitad con luz), cristales y faroles alrededor
  de la plaza y del anillo. Cada pieza se coloca solo donde hay hueco.
- **Las 9 grutas** (`Caverna.GRUTAS`, a radio 175, cada 40 grados) son los
  sitios reservados para lo que baja en las tandas 2 y 3.
- **La entrada**: un montacargas de mina (castillete, rueda que gira, jaula y
  cartel) junto a la roca de los amigos, al lado del Salón de la Fama (x -55, z
  -15 desde el centro; hueco comprobado). Arriba dice «LA CAVERNA» (Bajar) y
  abajo «AL CAMPAMENTO» (Subir). Se mantiene E: la pantalla funde a negro y te
  lleva (`CavernaService` + `CavernaCliente`).
- **Arreglos**: el disco de seguridad del parque bajó 140 (a -152) para no
  quedar dentro de la cueva, y el rescate de caídas (`LobbyService`) ya no
  devuelve a la plaza a quien está dentro de la Caverna: ahí solo rescata por
  debajo de -132.
- **Probado con Play**: bajar y subir funcionan, el jugador se queda abajo,
  51 FPS dentro de la cueva. Tope de piezas del parque en la prueba: 56 500.
- **Sigue (tanda 2)**: bajar los 5 minijuegos a sus grutas. Ojo: sus
  controladores miden la distancia en plano (sin altura); hay que tenerlo en
  cuenta al bajarlos.

### LA CAVERNA, segunda vuelta (roca, paredes y luz) y TANDA 2: los 5 minijuegos bajan (29/11/2026; el dueño: "quitar los hongos y añadir mejores detalles de la piedra y las paredes y mejorar la iluminación… sigue con todo lo demás"; visto con Play)
- **Sin setas.** La roca, de pizarra y basalto (colores propios de la cueva:
  `Slate`, `Basalt`, `Limestone`, `Salt` = grava, `Concrete` = ocre; ningún
  otro sitio los usa), el suelo de roca oscura con manchas de tierra y grava,
  peñascos sueltos, dos CAPAS de color por las paredes (caliza y ocre),
  repisas de roca, piedras caídas, ENTIBADOS de mina (postes, viga y farol),
  faroles que cuelgan del techo con cadena y racimos de cuarzo con luz suave
  en el techo. Las estalactitas y raíces se pegan al techo de verdad.
- **Ojo (aprendido):** los rayos no ven el terreno recién escrito hasta el
  siguiente fotograma; por eso lo que se pega a paredes y techo se hace un
  momento después (`Caverna.paredes`). Y `Pebble` no es material de terreno.
- **La luz de la cueva** (`Caverna.LUZ`, la pone `CavernaCliente`): al bajar,
  la luz azulada de la cúpula se cambia poco a poco por una cálida (ambiente,
  niebla y filtro `CavernaCC`; el filtro azul de la cúpula `DomoCC`, neutro
  abajo). Al subir vuelve lo de antes (solo lo que nadie tocó: si empieza un
  nivel, manda el nivel). 55-60 FPS dentro.
- **Más grande**: radio 272 (antes 226) y un anillo de camino a 86, para que
  quepa todo. **9 grutas** con su sitio medido (`Caverna.GRUTAS`): tambor,
  campanas, baile, comba, taller, club, orquesta, academia, duelo; el hueco
  grande entre el Duelo y el Tambor queda para la Fase 7.
- **TANDA 2, hecha**: los 5 minijuegos (Tambor, Comba, Duelo, Orquesta,
  Campanería) se construyen en su gruta (`Lobby.MINIGAMES[id].cueva = true`:
  `minigameAt` y `gameFrame` dan el sitio de abajo). Su sitio de arriba queda
  de césped libre (para el Escenario y el Gran Teclado). Cada uno con su
  cartel en el anillo. Comprobado con Play: ninguna pieza se toca, casi nada
  de roca dentro, el Tambor y la Comba abren su menú abajo y NO desde arriba
  (todas las comprobaciones de distancia miran también la altura, en el
  cliente y en el servidor: cobro, Dúo, Duelo).
- El montacargas carga el suelo de llegada antes de moverte (si no, con
  StreamingEnabled te caías) y arriba dice «LA CAVERNA · MINIJUEGOS».

### TANDA 3: el Club, la Academia, el Taller y el Escenario bajan a la Caverna (29/11/2026; visto con Play)
- **El Club de juegos de mesa**: `Lobby.clubFrame()` da su gruta («club»,
  junto a donde irá la bajada de la Galería): la tarima y las mesas se arman
  ahí y las partidas (`tableFrame`) van con él. Sin sendero de arriba.
- **La Academia del editor, el Taller y el Escenario de baile**: se
  construyen arriba como siempre y, al final, cada grupo entero se mueve a su
  gruta (de frente hacia el centro de la cueva). Sus disparadores van dentro:
  comprobado, el Taller abre «Comunidad» abajo. `Lobby.academyFrame()` (y el
  profe, `tutorSpot`) dan el sitio de abajo (`Lobby.bajadaAcademia`); el ancla
  «TutorSpot» se recoloca después de mover (si no, bajaba dos veces).
- Sin senderos arriba (`STAGE_PATH = {}`; los ZONES de la Academia y el Club,
  sin `pathFrom`): sus sitios de arriba quedan libres para la tanda 5.
- Cada gruta con su cartel: EL ESCENARIO, EL TALLER, EL CLUB DE JUEGOS, LA
  ACADEMIA DEL EDITOR. Ninguna pieza toca la roca ni otra zona.
- **PENDIENTE: la Galería unida a la Caverna.** Dentro de su sala no cabe un
  montacargas (mesas y pilares en todos los rincones, comprobado). Irá en un
  hueco nuevo en una pared de la sala: `Caverna.montacargasGaleria` ya lo
  arma y su sitio de abajo (`Caverna.ASCENSOR_GALERIA`, junto al Club) está
  reservado.

### TANDA 4: las hormiguitas y la vida de la cueva (29/11/2026; visto con Play)
- **Las hormiguitas** (`Caverna.hormigueros`, siempre los mismos: semilla
  fija): 7 hormigueros (montículo de tierra con su boca) y, a 24-40 studs,
  un montoncito de hojas y semillas. El cliente (`CavernaVida`) mueve una
  fila de 14 hormigas por camino: van por un lado y vuelven por el otro con
  su hoja o su semilla encima. Solo las filas a menos de 150 studs, todas de
  una vez (`BulkMoveTo`). Nada se pone encima de sus caminos (`Caverna.libre`).
- **Luciérnagas** cálidas que parpadean, **gotas** que caen del techo y un
  poco de **polvo**, en una caja que te sigue (menos en calidad BAJA).
- **El sonido**: gotas con eco en bucle (Pro Sound Effects), que entra y sale
  suave al bajar y subir.
- **Arreglo del suelo**: el terreno va de 4 en 4 y el suelo quedaba 2 studs
  por encima de lo previsto (las alfombras de los minijuegos, enterradas).
  Ahora `Caverna.SUELO = -106` y todo el suelo se pinta en la capa de debajo:
  queda parejo y justo en SUELO (comprobado en 8 sitios).
- La tanda 3, rematada: el profe ya mira a sus alumnos (la dirección iba al
  revés) y los amigos de arriba ya no van al Escenario ni al Taller (que
  están abajo). Pruebas del parque: 39/39.

### TANDA 5 (primera parte): el Escenario, el Gran Teclado y el Calderón de la historia, arriba al este (29-30/11/2026; Fase 6; visto con Play)
- El paquete de Grok de la Fase 6 (`historia/fase6-lobby-teclado-escenario`),
  tal cual, en `ReplicatedStorage/DancingLine/Historia/Lobby1/`
  (`ConstruirLobby1`, `Lobby1Logica` y los datos de las tres zonas).
- **Dónde**: al este (`Lobby.ESCENARIO_HISTORIA = { grados = 0, radio = 230 }`),
  en el hueco que dejaron el Tambor, la Campanería y el Escenario de baile:
  entre los caminos de las puertas de la Granja y del Invierno, con la
  espalda hacia el seto y las teclas hacia la plaza. Su sitio, reservado en
  `Lobby.ZONES` (sin árboles ni tiendas). Comprobado con Play: ninguna pieza
  toca nada (1242 piezas a la vista).
- **El Calderón**, sobre la platea (`calderon = { 0, 46, 40 }`), no detrás del
  Escenario como en el paquete: allí se salía de la cúpula.
- Todo empieza **en silencio**: teclas grises con su sello de cera, el
  Escenario gris y con polvo, el Calderón entero. Lo que falta (tanda D de la
  historia): que el cliente de cada jugador lo pinte con su progreso
  (`CL.aplicarProgreso`) y los 25 golems de estatua y Doña Concha en sus anclas.
- Uno de los túneles de las líneas pasaba justo por ahí: ahora sale donde
  estaba la Comba, al noreste (`Lobby.TUNNELS`; ese sitio de arriba ya no se
  reserva). Tope de piezas del parque en la prueba: 59 000 (Lune: 57 363).
- **Los 25 golems de estatua y Doña Concha** (30/11, `TecladoGolems`, en el
  cliente; se arman al acercarte a 260 studs y se quitan a 330). El paquete
  ponía los 25 en una fila, a 4 studs (miden de 3 a 11 de ancho): se
  pisaban. Ahora: los 15 de las **teclas blancas**, sobre su tecla; los 10 de
  las **negras**, en una **fila de atrás** (8 studs más lejos del centro del
  arco), cada uno en su **peana** de piedra con filo de latón, como un coro;
  los más anchos, algo más pequeños (`ANCHO_MAX`). De piedra (sus colores
  apagados, guardados en el atributo `ColorVivo` para despertarlos), ojos
  apagados. Comprobado pieza por pieza: ninguno toca a otro. Doña Concha,
  viva, en su concha del Escenario. (Los golems que pasean por las zonas
  siguen ahí: las zonas están cerradas a los jugadores.)
- **El sendero** de grava desde la esquina de la plaza hasta las teclas, por
  el norte de la cabaña de los donadores (`Lobby.ESCENARIO_HISTORIA.sendero`,
  reservado sin árboles).

### TANDA 6: los dos pisos no se dibujan a la vez (30/11/2026; visto con Play)
- `CalidadGrafica` (en todos los niveles de calidad) sabe en qué piso está la
  cámara (`Caverna.dentro`): las luces y efectos del OTRO piso, apagados, y
  sus modelos, escondidos solo en este cliente (LocalTransparencyModifier;
  lo que llega después por streaming también): arriba no se dibuja la
  Caverna ni lo que bajó (menos la boca del montacargas de la plaza); abajo,
  el Escenario de la historia, el Teclado y el Calderón. Al cambiar de piso
  vuelve todo en menos de un segundo.
- Medido con Play en la plaza: 6296 piezas y 173 luces menos que dibujar. En
  este PC casi no cambia (48 frente a 47 FPS: la tarjeta gráfica sobra); en
  el móvil, donde más pesan las luces, tiene que notarse. **Falta probarlo en
  un móvil de verdad.** En la cueva, 46-50 FPS.

### LA CUEVA EN OBRAS: madera a medio construir (30/11/2026; el dueño: "agrega detalles de madera a la cueva, como si estuviera semi construida o en construcción, para que combine con los detalles de madera de varias de las zonas"; visto con Play)
- La misma madera que los pueblos de las zonas y el montacargas
  (`Caverna.luau`, modelo «Obras» y, pegado a las paredes, en «Paredes»):
  - **vías de vagoneta** por el borde de dentro del anillo (dos tramos, el
    final de cada uno sin raíles, con los raíles sueltos al lado) y tres
    vagonetas, dos con carga;
  - en la boca de cada gruta, un **pórtico** de postes y dintel (con una tabla
    atravesada) y una **pasarela** de tablones desde el anillo (le faltan
    algunas tablas: está en obras), con un **rincón de obra** al lado;
  - **andamios** contra las paredes (dos o tres pisos de tablones, crucetas,
    escalera, polea con su cubo y su farol), donde no hay grutas ni entibados;
  - **armazones** de casas a medio levantar (postes, vigas, cerchas, media
    pared, medio suelo, escalera y farol);
  - **rincones de obra** sueltos: cajas, toneles, tablones apilados en cruz,
    caballetes con su tablón, carretillas con piedras.
- 811 piezas en «Obras»; comprobado con Play: no tocan ningún minijuego ni
  edificio de las grutas. 44 FPS dentro (una medida de 15 FPS fue del PC, no
  de esto: con las obras escondidas daba lo mismo).

### FASE 7 de la historia: el Mirador, el Muelle, el Foso y la Cámara del Eco (30/11/2026; paquete de Grok en `Historia/Lobby2`; visto con Play)
- El paquete traía un reparto "de propuesta" que no cabía en el parque de dos
  pisos (el Foso bajo el Escenario chocaba con el suelo de las zonas y el
  seto; el Muelle traía un lago propio de 160 studs). Decidido así
  (`Lobby.FASE7`, `Caverna.TRAMPILLA`, `Caverna.fosoFrame`):
  - **El Mirador**, al noreste del Escenario (150, 90): a 98 studs del
    Calderón, justo para que su telescopio (21° hacia arriba) le dé de lleno.
    Es lo único que se ve ya: la torre de piedra, su antena y su cartel.
  - **El Muelle de la Capitana**, en el lago de la pesca, por su lado noreste
    (a 40°: por el lado de 20° chocaba con el embarcadero de la pesca). Sin el
    agua del paquete (el lago es de terreno); se quita el pino que pisaba; la
    barca zarpa 45 studs (con 70 se salía del lago).
  - **El Foso y la Cámara del Eco, BAJO LA CAVERNA**, en el hueco que se
    guardó para la Fase 7 (entre el Duelo y el Tambor), en el vacío de debajo
    (sin cavar). Se baja por **la trampilla** del suelo de la cueva (de dos
    hojas, con herrajes y candado, cerrada; un pozo de 9 con su escalera de
    mano) y la escalera del Foso sube justo a ella. El rescate de caídas, en
    la cueva, a 40 por debajo de su suelo (el Foso está a 27).
- Todo empieza **cerrado** (invisible y sin choques): se abre con la historia
  (tanda D, `CL.aplicarProgreso` de cada jugador). Comprobado con Play:
  ninguna pieza toca nada del parque. Tope de piezas del parque en la prueba:
  62 000.

### FASES 8 y 9 de la historia: las cámaras de las escenas, en el parque real (30/11/2026; paquetes de Grok en `Historia/Escenas`; visto con Play)
- El motor de cámaras de Grok (el de la Fase 9, que trae todas: C00 a C20 y
  el Final B; C04 es la plantilla del despertar de cada golem):
  `EscenaCamara` (cámara de cine, franjas 2.35:1, mantener para saltar),
  `EscenaRunner`, `EscenasMundo`, `EscenasData`.
- **`ResolverParque`** (nuevo): las escenas piensan en el marco del Escenario
  con la composición del paquete; aquí cada ancla sale de SU zona en el sitio
  real del parque (`Lobby.escenarioHistoriaFrame`, `Lobby.fase7Frames`), y
  los puntos propios de las escenas que caían en el Foso, el Eco, el Mirador
  o el Muelle del paquete se llevan con su zona. Sale de los datos (no del
  mapa): funciona aunque las zonas lejanas no estén cargadas.
- `EscenaCamara` acepta `marco` (el Escenario en el parque) para pasar la
  cámara al mundo (cambio nuestro, comentado en el archivo).
- Comprobado con Play: las 23 escenas resuelven todas sus anclas; cada una
  cae donde toca (C06 en el Mirador, C10 sobre el Muelle, C15 en la Cámara
  del Eco, C16 en el Foso, C03 en el Teclado). Vista la C03 entera.
- **Para probarlas en Studio**: en Play, **F7** reproduce la siguiente escena
  (F6, la anterior; mantener Espacio salta) — `ProbarEscenas`, solo en Studio.
- **Falta (tanda D)**: lanzarlas con el progreso de la historia, esconder el
  HUD mientras duran, mover a los personajes con sus clips (`EC.conClips`
  con `Sombra.escena` / `GolemHistoria.escena`) y aplicar el estado del lobby
  de cada plano (`plano.mundo`). Los puntos de la plaza del paquete (la
  fuente, el cerezo, el cable de la cabina...) siguen su propuesta: hay que
  llevarlos a sitios reales del parque. La C14 (Cantera abre el Foso) pasa en
  la trampilla del Escenario; en el parque el Foso está bajo la cueva.

### TANDA D (primera parte): la historia avanza en el parque con el progreso de cada jugador (30/11/2026; "continúa donde lo dejó Claude 2"; visto con Play)
- **`StoryData` v2** (manda `LORE.md` v2, sección 9): un **Prólogo**, las **7 Pistas**
  (Primavera, Desierto, Invierno, Volcán, Selva, Otoño, Órbita), el **Núcleo** (La
  Última Nota) y el **Bis**; 34 niveles de la historia y las **25 teclas en el orden
  del LORE** (`StoryData.TECLAS`: 1 Compás, 2 Primavera, 3 Girasoles, 4 Cerezo, 5
  Desierto...).
  - Los niveles que **ya existen** van enlazados a su golem (`levelId`):
    | Nivel | Golem |
    |---|---|
    | Primera Luz | Primavera |
    | Caravana (`EscenaCaravana`) | Desierto |
    | Persecución | Oeste |
    | La tormenta | Oasis |
    | Senda de Escarcha | Invierno |
    | La Fragua | Volcán |
    | Ruta de Ámbar | Concertino del Desierto (T-Rex) |
  - El Prólogo cuenta como completado al acabarlo o saltarlo (`_story.prologue`).
  - Los de la biblia v1 quedan en `StoryData.BIBLIA` (de allí salen lugares,
    despertares y balbuceos), y sus ids siguen valiendo (`StoryData.ALIAS`, por
    golem): los datos de Grok (Muelle, Mirador...) funcionan sin tocarlos.
  - Las Pistas cuentan de 0 a 7 (y 8 con el final). `CALDERON_ESCALA` (de 1 a 0) y
    `ESCENARIO_ESTADO` (de 0 a 5) siguen esas 9 etapas.
  - Desbloqueos, escenas y Páginas, según el LORE. El Muelle se abre con Ruta de
    Ámbar, el Foso con el Concertino del Invierno y el Mirador con el del Otoño.
  - El modo Espejo y el Dúo de pareja se quitan de los desbloqueos y logros: no
    existen (LORE 13, por decidir).
- **El Gran Teclado, en el orden del LORE**: `ZonaTecladoData` reordenada.
  - Cada tecla lleva su golem y su nivel nuevo, y su ancla `Golem_<golem>`, la fila
    `Fila_NN_<golem>` y los colores del testigo y del aro siguen al golem.
  - Las escenas ya buscaban a cada golem por su nombre: no cambian.
- **Servidor** (`ProgressService`): `GetHistoria` da al cliente su historia (su
  `_story` y los niveles que cuentan), y `HistoriaCambio` le avisa al completar o
  mejorar un nivel o el prólogo.
- **Cliente** (`HistoriaParque`):
  - Adopta las piezas que construyó el servidor (`ConstruirLobby1/2.adoptar`): cada
    pieza lleva su número `I`. Las que llegan tarde por el streaming se pintan al
    llegar, y en el Calderón con su tamaño de ahora.
  - Las pinta con el progreso del jugador: teclas encendidas (dorada si el nivel
    es perfecto), estandartes, el Escenario, el Calderón y las zonas de la Fase 7
    abiertas.
  - Abre la tapa de la trampilla del Foso en la Caverna (piezas con el atributo
    `Tapa`).
  - Deja en el jugador `HistoriaTeclas` (25 cifras). Con eso `TecladoGolems`
    despierta las estatuas: sus colores de verdad y los ojos encendidos.
  - Al avisar el servidor, repinta: el Calderón se encoge despacio y la tecla nueva
    se hunde y vuelve.
- **Visto con Play** con la cuenta del dueño: 6 teclas encendidas (Compás, Primavera
  en dorado, Desierto, Oasis, Invierno, Volcán), sus estatuas despiertas y las demás
  de piedra y con sello.
- Prueba `Story.spec` reescrita para la v2. Studio: 437/437.
- **FALTA** (lo que sigue de la tanda D):
  - lanzar las escenas cuando toque (`EscenaCamara` + `ResolverParque`, con el HUD
    oculto) y guardar las vistas en `_story.seen`;
  - las 10 Páginas, los logros y los títulos de la historia.
- SIN publicar.
