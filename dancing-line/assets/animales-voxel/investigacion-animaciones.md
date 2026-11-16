# Investigación: animaciones "vivas" para los 62 animales voxel de Mixing Line

**Referencia: Actions & Stuff (Minecraft Bedrock). Destino: Roblox Studio.**

Fecha: 15 nov 2026. Carpeta: `/workspace/mixing-line-v4/animaciones/`.

---

## 0. Resumen en 10 líneas

1. **Quién lo hace.** *Actions & Stuff* es de **Oreville Studios**, no de Mojang ni de Spark Universe. Salió gratis como teaser el 12 jun 2024 y se vende en el Marketplace de Bedrock desde el 24–25 dic 2024. Cuesta 1690 Minecoins, tiene nota de 4,9 con unas 167 000 reseñas y la última actualización (1.13) es del 30 oct 2026.
2. **Qué hace.** No crea mobs nuevos: **reanima los de siempre sobre la misma geometría de bloques**. Eso es exactamente nuestro caso: los animales ya existen y solo hay que darles vida.
3. **Los cinco ingredientes de la sensación de "vivo":**
   - **respiración** constante;
   - **varios idles aleatorios** por animal (mirar alrededor, rascarse la oreja, estirarse, acicalarse, sacudirse);
   - **estados de descanso encadenados**: de pie → echado → dormido con "zZz";
   - **caminar con rebote del cuerpo y movimiento secundario** (cabeza, cola y orejas van con retraso);
   - **cara y cabeza que siguen al jugador**.
4. **Por qué se ve fluido:** easing en todas las transiciones, **nunca un corte seco**, amplitudes pequeñas pero constantes, y desfases entre partes (*overlap*).
5. **El rig actual no deja hacer varias cosas clave** y hay que tocarlo antes de animar (sección 5):
   - `body` está **anclado** y es la raíz, así que el cuerpo no puede rebotar ni inclinarse;
   - `ear` y `wing` son **un solo grupo** para los dos lados: no hay aleteo en espejo ni una oreja que se mueva sola.
6. **Recomendación técnica: híbrido.**
   - **Clips de autor** (caminar, idles, echarse, dormir, comer…) guardados como **datos de keyframes**.
   - Encima, una **capa procedural** (respiración, mirar al jugador, parpadeo de orejas y cola, inclinación en curvas).
   - Todo se evalúa **en el cliente**, escribiendo `Motor6D.Transform` en `RunService.PreSimulation`.
7. **Los mismos clips se exportan también a `KeyframeSequence`** (.rbxmx/.rbxm), por si Claude prefiere usar `AnimationController` + `Animator` en los montables. Esa vía obliga a subir ~600–700 assets de animación y pelea con el *throttling* obligatorio del Animator (vigente desde el 29 abr 2026).
8. **Rendimiento con unos 60 animales:**
   - animación solo en el cliente;
   - el servidor solo manda estado y semilla;
   - LOD por distancia (60 → 30 → 10 Hz → congelado);
   - nada animado fuera de cámara;
   - presupuesto de unos 1 ms por frame.
9. **Lista por arquetipo:** son 9 arquetipos con 10–16 clips cada uno (sección 6). La asignación de las 62 especies está en la sección 7.
10. **Referencias descargadas:** 4 videos (unos 10 min en total), 48 fotogramas y 9 tiras de movimiento en `ref_videos/`.

---

## 1. Qué es Actions & Stuff (verificado)

| Dato | Valor | Fuente |
|---|---|---|
| Creador | **Oreville Studios**. Una animadora 3D de su equipo (vippori) figura como "3D generalist on Actions & Stuff" | [chunk.gg](https://chunk.gg/@oreville/actions-and-stuff), [bedrockuniverse](https://www.bedrockuniverse.com/en/minecraft-marketplace/texture-pack/actions-stuff-1-1), [vippori.com/about](https://www.vippori.com/about) |
| Tipo | Paquete de texturas y animaciones (*resource pack*), no un add-on de comportamiento | [Content Guide oficial](https://guides.orevillestudios.com/actions-and-stuff) |
| Lanzamiento | Teaser gratis el 12 jun 2024. Marketplace desde el 24 dic 2024 | [NamuWiki](https://en.namu.wiki/w/Actions%20&%20Stuff), [chunk.gg](https://chunk.gg/@oreville/actions-and-stuff) |
| Lema | "The Animation Pack You Didn't Know You Needed": animaciones de jugador, *New & Improved Mob Animations*, objetos 3D, armaduras… | Marketplace |
| Mojang lo reseñó | Destacan el "rebote alegre" al caminar de Steve y un idle que **parece respirar**. Los aldeanos duermen con "Z" y tienen cara de pánico | [minecraft.net, "Let's Play: Actions & Stuff"](https://www.minecraft.net/en-us/article/let-s-play--actions---stuff) |
| Charla de los autores | Sesión "Oreville Studios: Actions & Stuff" en el Bedrock Creator Camp | [minecraft.net Creator Camp](https://www.minecraft.net/en-us/creator/article/bedrock-creator-camp) |
| Paquete parecido en Java | *Fresh Animations* (FreshLX), con la misma idea: "Make your game like the trailers!" | [Modrinth](https://modrinth.com/resourcepack/fresh-animations) |

### Qué cambia en los mobs (registro de cambios y wikis)

**General.** Según DwarvenWiki:

- se rehace el movimiento, el salto, el **aterrizaje** y el nado;
- **las caras siguen al jugador** con ojos y cejas animados;
- hay ataques y golpes recibidos con variaciones, más **idles**;
- desde la 1.13, cada mob tiene **su propia animación de muerte**.

[DwarvenWiki](https://dwarvenwiki.thehope.family/pack/actions-and-stuff/guides/how-to/by-itself/mob-animations)

**Ejemplos concretos** (de [nullforums: updates](https://nullforums.net/resources/actions-stuff.11550/updates) y [NamuWiki](https://en.namu.wiki/w/Actions%20&%20Stuff)):

| Mob | Qué añade |
|---|---|
| **Gato** | "Loaf mode" con **3 idles** que van rotando. Con el tiempo se queda **dormido con partículas zZz** y se despierta si interactúas. |
| **Lobo** | Se echa, con **4 idles echado**: mirar alrededor, mover las orejas, curiosidad, rascarse la oreja. Luego se duerme. De pie tiene **3 idles**: rascarse, *play bow* (reverencia de juego) y **2 variantes de saltito de alegría**. |
| **Oveja** | Al comer hierba se **tumba boca abajo** para pastar. |
| **Ocelote** | Echado, **mira alrededor, se estira y se acicala**. |
| **Conejo** | Idles de **vigilancia y acicalarse**. |
| **Loro** | El baile mueve el **cuello** en vez de dar cabezazos. En el hombro **flota un poco**. |
| **Peces** | **Las aletas se mueven por separado.** |
| **Vaca** | La **cola se mueve**. |
| **Cerdo** | Orejas y cola rizada separadas. |
| **Llama** | Pelo que ondea. |
| **Panda** | Rodar más lento. Bambú en 3D al comer. |
| **Camello** | Se corrigió el exceso de movimiento de brazos al embestir y se suavizó el salto (lo exagerado también se pule). |
| **Happy Ghast** | 3 idles con **expresiones faciales** y tentáculos "wiggly". |

**Sistema "Expressions".** Parpadeo, pupilas animadas y cejas. Las pupilas se mueven **1 píxel cada vez**, para seguir al jugador.

**Muerte.** El animal **se cae de lado** y desaparece con humo (se ve en el video 03).

---

## 2. Videos de referencia descargados (`ref_videos/`)

Todos están en 1280×720 mp4. Los fotogramas están en `ref_videos/frames/`: 12 por video, con la marca de tiempo en el nombre, y una hoja `hoja_*.jpg` de 4×3 por video. Las tiras de movimiento a 3–5 fps están en `ref_videos/frames/movimiento/`.

| Archivo | Duración | Tamaño | Origen | Qué muestra |
|---|---|---|---|---|
| `01_trailer_oficial_actions_stuff.mp4` | 1:30 | 17 MB | [Tráiler oficial, Oreville (VDk8niB2Obw)](https://www.youtube.com/watch?v=VDk8niB2Obw), 9,4 M de vistas | Montaje cinematográfico: gato y gallina en primer plano, aldeanos con brazos cruzados que respiran, illager, ajolotes, ghast. Sirve para ver las **expresiones**, la **respiración** y el ritmo general. |
| `02_3_minutos_actions_stuff.mp4` | 3:08 | 31 MB | ["3 minutes of Actions & Stuff", oficial (ilEpCcj48Bk)](https://www.youtube.com/watch?v=ilEpCcj48Bk), 28,9 M de vistas | Gameplay real: lobos, abejas, ajolote, cerdo, aldeanos durmiendo. Muestra **cómo se ven los idles en contexto** (lejos y cerca). |
| `03_update_1_13_actions_stuff.mp4` | 2:38 | 23 MB | ["Actions & Stuff 1.13 Update", oficial (RAIp3huX3A0)](https://www.youtube.com/watch?v=RAIp3huX3A0) | Novedades 1.13: **muertes por mob** (el lobo cae de lado, humo), lobo caminando, caballo, abejas, zorro, variantes. |
| `04_animales_recopilacion_doctorhg.mp4` | 3:14 | 46 MB | Fragmentos de ["Action & Stuff – All Mob Animations!", DoctorHg (zumJPDQurbQ)](https://www.youtube.com/watch?v=zumJPDQurbQ): camello, gato, gallina, bacalao, vaca, zorro, caballo, loro | Lo más útil para nosotros: **animales solos, en plano fijo**, caminando, en idle, pastando, **caballo encabritado** y loro. Tramos del original: 5:20–7:23, 10:34–10:55, 12:35–13:05 y 14:50–15:10. |

Otros videos útiles que no descargué:

- comparación con *Fresh Animations*: [u079AFzRxlM](https://www.youtube.com/watch?v=u079AFzRxlM);
- las otras updates oficiales: 1.9 [yioARnF8G9g](https://www.youtube.com/watch?v=yioARnF8G9g), 1.10 [6taUGS9jClk](https://www.youtube.com/watch?v=6taUGS9jClk) y 1.12 [_md9yR7h4o4](https://www.youtube.com/watch?v=_md9yR7h4o4);
- la versión completa de DoctorHg, de 26 min.

### Lo que se ve fotograma a fotograma

- **Caballo** (`tira_caballo_zoom.jpg`):
  - al caminar, **la cabeza sube y baja a contrafase del cuerpo**;
  - el **cuello se estira hacia delante** en cada paso;
  - la cola **va con retraso**;
  - al encabritarse, el cuerpo se inclina unos 35–45°, las patas delanteras se doblan hacia atrás y la cabeza se echa hacia atrás. Luego **asienta con un pequeño rebote** (anticipación → acción → asentamiento).
- **Vaca y camello:**
  - pasos lentos con **balanceo lateral (roll)** del cuerpo de ±2–3°;
  - la cabeza baja a pastar y **mastica** (mandíbula y cabeza), y vuelve a subir mirando alrededor.
- **Gato y zorro:**
  - el trote es rápido, con el **cuerpo bajo y casi plano**;
  - la cola alta va siguiendo el movimiento;
  - en parado: sentarse, echarse, lamerse y **estirarse** (patas delanteras adelante y cadera arriba, un "play bow").
- **Gallina:** la cabeza da **golpes de cuello** (pausa y luego tirón, sin interpolar), picotea el suelo y sacude las alas.
- **Loro:** aleteo rápido con el **cuerpo inclinado**. Posado, mueve el cuello en "S".
- **Lobo** (1.13): la muerte es caer de lado con un rebote pequeño, tras lo cual el cuerpo se queda quieto y desaparece con humo.

---

## 3. Qué hace que se sienta vivo (técnicas para copiar)

### A. Capa siempre activa (procedural, nunca para)

1. **Respiración.**
   - El cuerpo sube y baja 0,5–1,5 % de su altura con un periodo de 2,5–4 s (perezoso) o 0,8–1,2 s (pequeño o nervioso).
   - La cabeza acompaña con 30 % de esa amplitud y unos 0,15 s de retraso.
   - En bloques no hay *squash*: se usa **un offset en Y del cuerpo más un leve pitch**.
2. **Mirar al jugador** (*head look*).
   - Si un jugador está a menos de 12–20 studs y dentro de un cono de unos 100°, la cabeza gira hacia él con límites: yaw ±60°, pitch −30/+20°.
   - Va con **suavizado crítico** (*spring*), sin seguimiento instantáneo.
   - Si el giro necesario pasa del límite, el cuerpo rota un poco (*body follow*) tras un retraso de 0,4 s.
3. **Microgestos aleatorios cada 2–7 s**, cada uno con su probabilidad: una **sacudida de oreja** (0,25 s), un **coletazo**, un **cabeceo**, un **resoplido** o un **cambio de peso** a una pata.
   - Nunca dos a la vez en la misma parte.
   - **Desincronizar** con una semilla por animal: el mismo clip empieza en fases distintas y a velocidades de ±10 %, para que la manada no parezca clonada.
4. **Parpadeo**, si en el futuro se añade un bloque de párpado: cada 3–6 s, durante 0,12 s.
5. **Inclinación en curvas** (*banking*): roll de 3–8° hacia dentro al girar, según la velocidad angular.
6. **Cola y orejas como muelles** (*follow-through*): se calculan como un resorte amortiguado que persigue el movimiento del cuerpo, que es como se consigue el "wiggle".

### B. Clips de autor (se ven claramente animados)

7. **Varios idles por animal** (3–6) elegidos al azar con pesos, sin repetir el mismo dos veces seguidas.
8. **Máquina de descanso:** `de pie` → (20–60 s quieto) → `sentarse/echarse` → (30–90 s) → `dormir` (respiración lenta, cabeza apoyada, "zZz" opcional). Se **despierta** si un jugador se acerca a menos de 6 studs, con el clip `despertar` (anticipación: un sobresalto pequeño).
9. **Transiciones como clips** (`echarse`, `levantarse`, `sentarse`), no como cortes. Fundidos de 0,2–0,35 s entre ciclos.
10. **Locomoción con rebote:**
    - dos rebotes del cuerpo por ciclo (uno por cada apoyo);
    - roll lateral al pasar el peso de una pata a otra;
    - la cabeza a contrafase en los ungulados;
    - **la velocidad del clip se ajusta a la velocidad real** (`AdjustSpeed`, o el factor equivalente en el reproductor propio) para que **los pies no patinen**.
11. **Arrancar y frenar:** inclinación hacia delante al arrancar (anticipación) y hacia atrás al frenar, con un pequeño asentamiento (*settle*).
12. **Reacciones:**
    - que te miren cuando te acercas, en vez de ignorarte;
    - que se asusten y huyan;
    - que celebren (saltito de alegría) cuando se les da comida o caricia;
    - en los montables: `montar` (agacharse y rebote) y `desmontar`.

### C. Principios de animación aplicados a bloques

Son los 12 principios de Disney ([Wikipedia](https://en.wikipedia.org/wiki/Twelve_basic_principles_of_animation)), adaptados a piezas rígidas.

| Principio | En nuestros animales de bloques |
|---|---|
| Squash & stretch | No se puede escalar una Part dentro de un clip de Motor6D. Se **sustituye** por un hundimiento del cuerpo (−Y) y por abrir o cerrar las patas en el contacto, o por el pitch del cuerpo en saltos y aterrizajes. |
| Anticipación | Agacharse 0,1–0,15 s antes de saltar, encabritarse o echarse a correr. Un leve movimiento de la cabeza hacia atrás antes de picotear o pastar. |
| Puesta en escena | Una acción clara cada vez. Los idles grandes, como estirarse o sacudirse, nunca coinciden en dos animales vecinos. |
| Pose a pose más directa | Clips pose a pose y la capa procedural "directa" encima. |
| Continuidad y superposición (*follow-through*, *overlap*) | La cola, las orejas, la cabeza y la papada **van 2–4 frames detrás** del cuerpo y **pasan de largo** antes de asentarse. Es lo que más diferencia "fluido" de "tosco". |
| Aceleración y desaceleración (*slow in/out*) | Easing `CubicV2 InOut` o `Sine InOut` por defecto. `Linear` solo en ciclos continuos de aleteo o nado. `Constant` en los tirones del cuello de la gallina. `Back Out` o `Elastic` muy moderados para asentar tras saltos. |
| Arcos | Las patas describen arcos: rotación desde la cadera más una pequeña subida del cuerpo, nunca un movimiento lineal. La cabeza que mira traza un arco (yaw + pitch), no una línea recta. |
| Acción secundaria | Masticar mientras se mira alrededor. La cola que espanta moscas mientras pasta. |
| Ritmo (*timing*) | Los grandes van lentos y con peso: el elefante camina con un ciclo de 1,6 s. Los pequeños, rápidos y nerviosos: la ardilla, a 0,35 s. |
| Exageración | Moderada. Más en los cachorros (pandita, osezno), con una cabeza grande que rebota más. |
| Dibujo sólido | Mantener los volúmenes: no rotar piezas hasta que atraviesen el cuerpo. Limitar los ángulos por grupo. |
| Atractivo | Ladear la cabeza ("curiosidad") de 10–15° cuando el jugador se para delante. |

### D. Locomoción real (para que el orden de las patas sea creíble)

- **Paso de cuadrúpedo (walk), 4 tiempos laterales:** trasera izquierda → delantera izquierda → trasera derecha → delantera derecha, con 2–3 patas siempre en el suelo. La cabeza y el cuello suben y bajan para equilibrarse ([Wikipedia: Horse gait](https://en.wikipedia.org/wiki/Horse_gait)).
  - Con nuestros nombres: `leg3` (TI) en fase 0, `leg1` (DI) en 0,25, `leg4` (TD) en 0,5 y `leg2` (DD) en 0,75.
  - En el README, `leg1`/`leg2` son las delanteras izquierda y derecha, y `leg3`/`leg4` las traseras.
- **Trote, 2 tiempos diagonales:** `leg1`+`leg4` juntas y luego `leg2`+`leg3`, con un instante de suspensión. Más rebote del cuerpo y la cabeza más quieta.
- **Galope o medio galope (canter), 3–4 tiempos:** trasera, luego diagonal y luego delantera "de mano". El cuerpo cabecea (pitch ±6–10°). Solo para los montables al correr.
- **Paso de ambladura (pace), laterales a la vez:** camello y jirafa caminan así de verdad: `leg1`+`leg3` y luego `leg2`+`leg4`. Mucho balanceo lateral. Detalle de "autenticidad" barato.
- **Aves:**
  - caminar alternando con un **empuje de cabeza** (la cabeza se queda quieta en el espacio y luego avanza de golpe) en gallina, pato y paloma;
  - **saltar con los dos pies juntos** en aves pequeñas (pollito, patito, tucán, loro en el suelo);
  - correcaminos y avestruz corren con zancada larga, el cuerpo horizontal y las alas un poco abiertas para equilibrarse.
- **Serpiente:** ondulación lateral (una onda que viaja de la cabeza a la cola). Con nuestro rig (enroscada, en reposo) basta con levantar y bajar el cuello, sacar la lengua si se añade, ondular la punta de la cola y **cascabeleo**.
- **Peces:** onda carangiforme, en la que la cola tiene la mayor amplitud y la cabeza se mueve poco a contrafase ([Wikipedia: Fish locomotion](https://en.wikipedia.org/wiki/Fish_locomotion)). Las aletas pectorales se mueven **por separado** (A&S lo destaca).
- **Insectos y arácnidos:** marcha en trípode o tetrápodo alternado. El escorpión agrupa sus patas por pares en `leg1`..`leg4`, así que se alternan diagonales (`leg1`+`leg4` y luego `leg2`+`leg3`) con frecuencia alta y amplitud baja. Las pinzas (`jaw`) y la cola (`tail`) van con movimiento propio.
- **Mariposa:** aleteo rápido de 6–10 Hz, con planeos de 0,5–1 s. El cuerpo sube cuando las alas bajan.

---

## 4. Requisitos técnicos de Roblox (verificados en la documentación)

- **Rig sin Humanoid:** `AnimationController` con un `Animator` como hijo; luego `Animator:LoadAnimation(Animation)` → `AnimationTrack` ([Use animations](https://create.roblox.com/docs/animation/using)). `LoadAnimation` en `Humanoid` o `AnimationController` está obsoleto ([anuncio](https://devforum.roblox.com/t/deprecating-loadanimation-on-humanoid-and-animationcontroller/857129)). No hay que llamar a `LoadAnimation` repetidas veces: se usa `GetTrackByAnimationId` ([Animator](https://create.roblox.com/docs/reference/engine/classes/Animator)).
- **Motor6D:** se anima con **`Motor6D.Transform`**, no con `C0`/`C1`. `Transform` se aplica **en lote después de PreSimulation**, lo que es mucho más eficiente. Si hay un Animator, este sobrescribe `Transform` cada frame después de PreAnimation, así que **la capa procedural escribe en `RunService.PreSimulation`** ([Motor6D](https://create.roblox.com/docs/reference/engine/classes/Motor6D), [Task scheduler](https://create.roblox.com/docs/performance-optimization/microprofiler/task-scheduler)).
  - El `CA.reposo` actual de `ConstruirAnimal.lua` escribe `C0` en `Heartbeat`. Para producción hay que pasarlo a `Transform` en `PreSimulation`.
- **Prioridades:** `Core` < `Idle` < `Movement` < `Action` < `Action2–4`. Las pistas de la misma prioridad se mezclan por **peso**; `AdjustWeight(peso, fadeTime)` hace fundidos y `AdjustSpeed` cambia la velocidad (0 pausa, negativo invierte) ([AnimationTrack](https://create.roblox.com/docs/reference/engine/classes/AnimationTrack), [AnimationPriority](https://create.roblox.com/docs/reference/engine/enums/AnimationPriority)).
- **Easing en keyframes:** `Pose.EasingStyle` (`Linear`, `Constant`, `Elastic`, `Bounce`, `CubicV2`; `Cubic` está obsoleto) y `Pose.EasingDirection` (`In`, `Out`, `InOut`) ([PoseEasingStyle](https://create.roblox.com/docs/reference/engine/enums/PoseEasingStyle)). Estructura: `KeyframeSequence` > `Keyframe(Time)` > `Pose` jerárquicas, con el nombre de la Part y su CFrame relativo.
- **Probar sin subir:** `KeyframeSequenceProvider:RegisterKeyframeSequence` **solo funciona en Studio**. En el juego publicado hay que **subir** cada clip como asset Animation ([KeyframeSequenceProvider](https://create.roblox.com/docs/reference/engine/classes/KeyframeSequenceProvider)).
- **Subida y permisos:**
  - Las animaciones son assets "Restricted". Desde el 31 jul 2025, la experiencia necesita **permiso** para cargarlas (se da desde Creator Hub o se concede solo al probar en Studio), pero ya **no tienen que ser del mismo dueño** ([anuncio de permisos](https://devforum.roblox.com/t/improving-animation-asset-permissions/3852101)).
  - Desde el 23 oct 2025 se pueden **subir por Open Cloud Assets API** (`assetType: "Animation"`, archivo `.rbxm`/`.rbxmx` con la KeyframeSequence), así que sería automatizable ([anuncio Open Cloud](https://devforum.roblox.com/t/open-cloud-upload-support-for-more-asset-types/4022082)).
  - No encontré un límite mensual publicado para subir animaciones; el límite documentado es de audio.
- **Replicación:** en un modelo que **no** es `Player.Character`, una animación iniciada en el cliente **no se replica** aunque tenga propiedad de red. Para que la vean todos, se reproduce desde el servidor ([DevForum](https://devforum.roblox.com/t/how-to-replicate-animations-on-models-that-arent-directly-part-of-playercharacter-but-are-network-owned/3612067)). Para animales decorativos esto es justo lo que queremos: **cada cliente anima su copia y no hay tráfico de red**.
- **Throttling del Animator (importante):**
  - Desde el 29 abr 2026, `ClientAnimatorThrottling` está **siempre activo**: los rigs lejanos o fuera de cámara se evalúan con menos frecuencia (25–30 % menos de CPU). `Animator.PreferLodEnabled = false` es **solo una sugerencia** ([anuncio fase 3](https://devforum.roblox.com/t/live-clientanimatorthrottling-phase-3-rollout/4568218)).
  - **Problema conocido:** si se suma una capa procedural a `Transform` en un frame en que el Animator **no** evaluó, el offset **se acumula** y tiembla. La solución es comprobar **`Animator.EvaluationThrottled`** antes de aplicar la capa ([Animator](https://create.roblox.com/docs/reference/engine/classes/Animator)).
  - Además, si no hay ninguna pista reproduciéndose, el Animator no resetea `Transform`.

---

## 5. Diagnóstico del rig actual (`ConstruirAnimal.lua`) y cambios necesarios

Estado actual: un `Pivote_<grupo>` por grupo y **todos van unidos con Motor6D directamente a `Pivote_body`, que está anclado**.

| Problema | Por qué importa | Cambio propuesto (barato, sin rehacer modelos) |
|---|---|---|
| `body` es la raíz **y está anclado** | El cuerpo no puede rebotar, respirar, inclinarse, echarse ni rodar: son el 70 % de la sensación de vida. | Añadir **`Raiz`**: una Part invisible y anclada en el suelo (Y=0), unida al body por `Motor_body` (Raiz → body). El body pasa a estar **desanclado**. El modelo se mueve por la Raiz (`PivotTo` o `workspace:BulkMoveTo`). |
| `ear` es un solo grupo para las dos orejas | Mover una sola oreja (el gesto más "vivo" de A&S: *ear wiggle*) es imposible. Rotar el grupo mueve ambas como un bloque. | Dividir en **`earL` y `earR`**, cada una con su pivote en la base de la oreja. El generador `_gen/especies.py` ya sabe qué piezas son `_izq` y `_der`. |
| `wing` es un solo grupo para las dos alas o aletas | Aletear exige rotaciones **en espejo** (izquierda +Z, derecha −Z). Con un solo pivote centrado solo se puede subir y bajar. | Dividir en **`wingL` y `wingR`**, con el pivote en el hombro. En la mariposa, también alas altas y bajas si se quiere más vida. |
| Cola de un solo segmento | La cola es el mejor *follow-through*: con un segmento queda rígida, con dos ondula. | Opcional: **`tail` + `tail2`** (punta) en las colas largas (gato, zorro, jaguar, leones, mono, lagartija, caballo, vaca y koi). `tail2` cuelga de `tail`, no del body. |
| La cabeza no tiene cuello separado | El caballo, la jirafa, el camello, el avestruz y la grulla mueven el cuello en arco. | Opcional: **`neck`** (body → neck → head) en las especies de cuello largo. En las demás basta con `head`. |
| Todo cuelga del body (sin jerarquía) | No hay cadenas: la oreja no sigue a la cabeza. | **`earL`, `earR` y `jaw` deben colgar de `head`**, no del body. Si no, la cabeza gira y las orejas se quedan quietas. Hay que comprobar el `Part0` de cada Motor. |
| No hay rodillas | Es aceptable: A&S tampoco tiene rodillas en la mayoría de mobs, y la lectura de bloques funciona. | Simular "doblar" con rotación de cadera + hundimiento del body + pitch. |
| Las patas `leg1..4` ya tienen el pivote en la cadera | ✓ Sirve tal cual. | — |

Con estos cambios, el **contrato de grupos animables** queda así:

```
Raiz → body → { head → { earL, earR, jaw }, neck?, leg1..leg4, tail → tail2?, wingL, wingR }
```

---

## 6. Animaciones recomendadas por arquetipo

En la tabla, "proc." indica que la animación es procedural y la hace la capa siempre activa, no un clip. La prioridad indicada corresponde a cada clip si se exporta a Animator. Las duraciones son orientativas y se escalan con el tamaño del animal (`escalaTiempo = (alto/2.5)^0.5`).

### Comunes a todos (capa procedural)

`respirar`, `mirar_jugador`, `oreja_flick`, `cola_flick`, `banking`, `variacion_fase`. También `pies_ajuste`: al quedar quieto, la pata que quedó atrás da un pasito para cuadrar la postura (0,25 s; detalle muy A&S).

### 6.1 Cuadrúpedo grande / montable

Especies: caballo, mustang, camello, elefante, reno (montables) y cebra, ñu, vaca, ciervo, longhorn, jirafa, rinoceronte.

| Clip | Bucle | Duración | Prioridad | Notas |
|---|---|---|---|---|
| idle_base | sí | 3,2 s | Idle | Peso que cambia de una cadera a otra y resoplido suave. |
| idle_mirar | no | 3,5 s | Idle | Gira la cabeza a un lado, se para y gira al otro. Orejas hacia el sonido. |
| idle_cola_moscas | no | 2,0 s | Idle | Coletazo doble con piel que "tiembla": micro roll del body. |
| idle_pisoton | no | 1,4 s | Idle | Pezuña delantera que escarba o patea el suelo (caballo, toro, rinoceronte). |
| idle_sacudida | no | 1,6 s | Action | Sacudida de cabeza y cuello con las orejas que van detrás. |
| pastar | sí | 4,0 s | Action | Baja la cabeza con anticipación, mastica con `jaw` (o cabeza) y sube a mirar cada 2–3 ciclos. Elefante: la trompa va en `head`, así que hay que oscilar el pitch de la cabeza. Jirafa: abre las patas delanteras para bajar. |
| caminar | sí | 1,2–1,6 s | Movement | 4 tiempos laterales. Camello y jirafa en ambladura. Cabeza a contrafase. |
| trotar | sí | 0,7 s | Movement | Diagonales. Solo con jinete o al huir. |
| galopar | sí | 0,55 s | Movement | Pitch del cuerpo ±8°. Solo montables. |
| arrancar / frenar | no | 0,35 s | Action | Inclinación hacia delante y hacia atrás, más asentamiento. |
| echarse | no | 1,4 s | Action | Primero las delanteras, luego la cadera. El body baja hasta el suelo. Elefante y jirafa no se echan: se usa `idle_descanso` (dormitar de pie con la cabeza baja). |
| echado_idle | sí | 4,0 s | Idle | Respiración lenta, la cabeza mira y las orejas se mueven. |
| dormir | sí | 5,0 s | Idle | Cabeza apoyada, respiración muy lenta. Partícula zZz opcional. |
| levantarse | no | 1,2 s | Action | Al revés que echarse, con una sacudida final. |
| encabritarse | no | 1,6 s | Action2 | Solo caballo, mustang y reno. Anticipación, pitch de unos 40° y asentamiento con rebote. |
| montar / desmontar | no | 0,6 s | Action2 | Se agacha unos 0,15 studs al recibir el peso. Mira atrás hacia el jinete. |
| feliz | no | 1,0 s | Action | Al alimentarlo o acariciarlo: cabeceo y orejas atrás y luego arriba. |
| asustado | no | 0,5 s | Action2 | Sobresalto (body hacia atrás) y luego huye al trote. |

### 6.2 Cuadrúpedo pequeño / mediano

Especies: perro, gato, zorro, zorro ártico, fenec, coyote, jaguar, león, leona, cerdo, jabalí, oveja, cabra, capibara, tanuki, oso, oso polar, panda, crías (pandita, osezno, osezno polar, elefantito, camellito), conejo, liebre, erizo, armadillo, mono, rana, lagartija, tortuga.

Clips base, todos con su propio ciclo:

- `idle_base`;
- `idle_mirar`, con una variante de **ladear la cabeza por curiosidad**;
- `rascarse_oreja`: pata trasera hacia la oreja; en perro, gato, zorro y oso, la cabeza se inclina hacia ese lado;
- `estirarse` (*play bow*);
- `acicalarse`: lamer la pata o el costado;
- `sacudirse`: de la cabeza a la cola, en ola;
- `olfatear`: cabeza baja con pitch rápido de 0,1 s y amplitud pequeña;
- `caminar`, `trotar` y `correr` (galope de felinos y cánidos: el body se arquea con pitch);
- `sentarse`, `sentado_idle`, `echarse`, `echado_idle`, `dormir` (gato enroscado, la cola tapa la cara), `levantarse`;
- `saltito_feliz` (como el *happy hop* del lobo de A&S);
- `asustado`.

Específicos por especie:

| Especie | Clips propios |
|---|---|
| Cerdo y jabalí | `hocicar` (escarbar con el morro). |
| Oveja y cabra | `pastar` (la oveja **se tumba a pastar**, como en A&S). Cabra: `cabezazo` y `balar` (`jaw`). |
| Conejo y liebre | `saltar` en lugar de caminar (las 4 patas en dos pares), `vigilar` (se pone de pie con las orejas arriba), `acicalarse_orejas`. |
| Oso, oso polar y panda | `sentarse_culo` (sentado, típico del oso), `comer_bambu` (panda), `rodar` (panda, lento como en A&S). |
| Mono | `colgarse` o `rascarse_cabeza`, `aplaudir` (`leg1`+`leg2`), cola que se enrosca. |
| Rana | `saltar` (anticipación en cuclillas y arco), `croar` (sube y baja el body; garganta si se añade), `atrapar_mosca` (`head` y tirón). |
| Lagartija | `flexiones` (sube y baja el body con las delanteras), `correr` (ondulación del body con roll alternado y las patas diagonales). |
| Tortuga | `esconderse` (la cabeza entra hacia +Z y las patas se recogen), `asomarse`; caminar muy lento. |
| Erizo y armadillo | `hacerse_bola` (body con pitch de 90°, patas y cabeza recogidas, rodar). |
| Crías | Todos los clips de sus padres con un 15 % más de amplitud y un 20 % más de velocidad, más `tropezar` (se cae sentado y se levanta). |

### 6.3 Ave que camina

Especies: gallina, pollito, pato, patito, pingüino, avestruz, correcaminos, grulla.

- `idle_base`;
- `cabezazo` (cuello de gallina: easing `Constant`, quieta y luego tirón);
- `picotear`;
- `acicalar_ala`;
- `sacudir_plumas`: el body hace roll rápido y `wingL`/`wingR` se abren;
- `estirar_ala` (una sola, de ahí la necesidad de `wingL`/`wingR`);
- `caminar`, con empuje de cabeza;
- `correr`: correcaminos y avestruz, con las alas abiertas;
- `aletear_suelo`: carrerita aleteando, la gallina;
- `echarse` / `dormir`: echada sobre las patas, cabeza bajo el ala;
- `graznar` (`jaw` en el pato).

Específicos por especie:

- **Pingüino:** `anadear`, con roll de ±10° y las aletas abiertas, y `deslizarse_panza`.
- **Grulla:** `una_pata` (descansa a la pata coja) y `danza` (saltito con las alas abiertas).
- **Pollito y patito:** `seguir_madre`, que es lógica de IA, más saltitos.

### 6.4 Ave que vuela / posada

Especies: loro, tucán, buitre, mariposa.

- `posado_idle`;
- `mirar` (loro: cuello en "S" y ladear la cabeza);
- `acicalarse`;
- `despegar` (anticipación: se agacha antes);
- `aletear` (cuerpo inclinado unos 15–25° hacia delante, en bucle);
- `planear` (alas fijas con banking);
- `aterrizar` (alas frenando y asentamiento);
- `saltitos` en el suelo;
- `baile` (loro, mueve el cuello como en A&S).

Específicos por especie:

- **Buitre:** `planear_circulos` como estado normal y `alas_abiertas_sol` posado.
- **Mariposa:**
  - `aleteo`: 0,12 s, `wingL`/`wingR` en espejo y el body a contrafase;
  - `posada_abrir_cerrar`: abre y cierra despacio sobre una flor;
  - `vuelo_errático`: ruido en la trayectoria, ±0,3 studs, que va en la capa procedural de movimiento.

### 6.5 Nadador

Especies: koi, foca.

- **Koi:**
  - `nadar` (onda: el body con yaw ±6°, `tail` ±25° con 0,1 de retraso, `tail2` ±35°);
  - `flotar_idle` (aletas pectorales alternas, por separado);
  - `girar_rapido` (la cola da un latigazo);
  - `boquear_superficie`;
  - `asustarse` (un *dart* rápido).
- **Foca:**
  - `reptar` en tierra (el body con pitch alterno, empuje de `leg1`/`leg2` y la cola levantada);
  - `idle_tumbada`, `rodar_panza`, `aplaudir` (aletas), `ladrar` (cabeza arriba);
  - `nadar` en agua (onda vertical, como mamífero marino, a diferencia del pez).

### 6.6 Serpiente

Especie: serpiente.

- `idle_ondulacion`: la cabeza oscila en "8", lento;
- `mirar`, que **amplía** la capa procedural de *head look*;
- `cascabeleo`: `tail` con yaw de 20 Hz y amplitud mínima;
- `levantar_cuello` (alerta);
- `amago` (anticipación hacia atrás y golpe adelante; solo amistoso, nunca morder al jugador);
- `enroscar_dormir`: la cabeza baja sobre los anillos.

El desplazamiento está desaconsejado con el rig actual: la serpiente está enroscada y su body es rígido. Si se pide, se hace "deslizándose enroscada", con traslación de la Raiz y una ondulación leve de la cabeza.

### 6.7 Insecto / arácnido

Especie: escorpión.

- `idle`: las pinzas (`jaw`) se abren y cierran alternas, y la cola se balancea;
- `caminar`: diagonales alternas a frecuencia alta (0,3 s) y body casi plano, con micro yaw;
- `amenaza` (cola arriba y pinzas abiertas);
- `limpiarse_pinzas`;
- `excavar`;
- `esconderse` (body bajo).

### 6.8 Mamífero erguido pequeño

Especie: suricata, de pie sobre `leg1`/`leg2` con la cola de apoyo.

- `vigilar` (giros de cabeza bruscos; easing `Constant` con asentamiento corto);
- `estirarse_alto` (el body sube);
- `bajar_a_cuatro`, que **no existe en el rig**: se simula con pitch del body de unos 60°;
- `escarbar`;
- `bostezo`;
- `calentarse_sol` (el body se reclina hacia atrás).

La ardilla está en la frontera entre este arquetipo y el cuadrúpedo pequeño. Se asigna aquí por el rig: solo tiene `leg3`/`leg4` y la cola grande, que es su elemento clave. Clips:

- `roer` (`head` con pitch rápido);
- `cola_ondear` (con `tail2` ideal);
- `saltar`;
- `quieta_alerta` (congelada con la cola temblando).

### 6.9 Rodadora (planta, no animal)

Especie: rodadora. Sin respiración ni mirada.

- `rodar`: rotación sobre su centro proporcional a la velocidad, más rebotes;
- `rebote`: un salto parabólico con una pequeña rotación extra y aterrizaje con asentamiento;
- `quieta_viento`: balanceo de ±3° con ráfagas de ruido.

Necesita la `Raiz` para separar la traslación (por el suelo) de la rotación del body.

---

## 7. Asignación de las 62 especies

| Arquetipo | Especies |
|---|---|
| 6.1 Grande / montable (12) | caballo★, mustang★, camello★, elefante★, reno★, cebra, ñu, vaca, ciervo, longhorn, jirafa, rinoceronte |
| 6.2 Cuadrúpedo pequeño o mediano (32) | perro, gato, zorro, zorroártico, fenec, coyote, jaguar, león, leona, cerdo, jabalí, oveja, cabra, capibara, tanuki, oso, osopolar, panda, pandita, osezno, oseznopolar, elefantito, camellito, conejo, liebre, erizo, armadillo, mono, rana, lagartija, tortuga, ardilla† |
| 6.3 Ave que camina (8) | gallina, pollito, pato, patito, pingüino, avestruz, correcaminos, grulla |
| 6.4 Ave voladora / posada (4) | loro, tucán, buitre, mariposa |
| 6.5 Nadador (2) | koi, foca |
| 6.6 Serpiente (1) | serpiente |
| 6.7 Arácnido (1) | escorpión |
| 6.8 Erguido pequeño (1) | suricata (+ ardilla† para los clips de cola y roer) |
| 6.9 Rodadora (1) | rodadora |

★ = montable. † = la ardilla hereda los clips de 6.2 y los específicos de 6.8.

Suma: 12 + 32 + 8 + 4 + 2 + 1 + 1 + 1 + 1 = **62**. ✓

**Estrategia de producción.** Se crea **un juego de clips por arquetipo**, con nombres de grupo estándar, y se **reescala** a cada especie con parámetros de la ficha:

- altura de las patas para la amplitud del paso y el rebote;
- `escalaTiempo` para el ritmo;
- límites de ángulo por grupo.

Encima se ponen **los clips específicos** de la tabla de 6.2 y siguientes. Así quedan unos 9 juegos base y unos 60 clips específicos, en vez de 62 × 15 clips hechos a mano, y la calidad es uniforme.

---

## 8. Implementación en Roblox recomendada: híbrido

### 8.1 Opciones comparadas

| | A. Solo Animator (KeyframeSequences subidas) | B. Solo procedural (senos en Luau) | **C. Híbrido recomendado: clips de datos + capa procedural, reproductor propio en el cliente** |
|---|---|---|---|
| Calidad de los clips | Alta (editor de animación) | Baja: se nota "matemático", que es justo lo "tosco" que Juan no quiere | Alta: los mismos keyframes y easings que en A |
| Capa viva (mirar, respirar, flicks) | Hay que sumarla en PreSimulation y vigilar el throttling (`EvaluationThrottled`) | Natural | Natural: se compone en el mismo paso |
| Assets que subir | Unos 600–700 (62 especies × 10–12 clips). Aunque se reescalen por arquetipo, **cada especie necesita sus propios assets** porque los C0 difieren | 0 | **0**: los clips viajan en un ModuleScript |
| Red | Si se reproduce en el servidor, se replica por cada animal | 0 | 0: el cliente anima y el servidor solo manda estado |
| LOD y presupuesto | Lo decide el motor (throttling obligatorio; `PreferLodEnabled` es solo una sugerencia) | Control total | **Control total** |
| Iteración (Claude y yo) | Lenta: editar → subir → permisos | Rápida | **Rápida**: cambiar números en un `.lua`. Podemos generar clips desde Python con la misma fuente que los modelos |
| Riesgo | Permisos, IDs y throttling que tiembla con la capa procedural | Aspecto pobre | Hay que escribir el reproductor (unas 300 líneas): interpolación de CFrame con easing, fundidos y capas |

### 8.2 Diseño recomendado (C)

**1. Datos.** `AnimacionesData.lua`, generado:

```
Clips[arquetipo][nombre] = { duracion, bucle, prioridad, eventos={pasoIzq=0.25,…},
  pistas = { [grupo] = { {t, rot={x,y,z}, pos={x,y,z}?, ease="CubicV2", dir="InOut"}, … } } }
Especies[especie] = { arquetipo, escalaTiempo, escalaAmp, limites={head={yaw=60,pitchMin=-30,pitchMax=20}}, extras={…} }
```

**2. Reproductor** (`AnimadorAnimal`, ModuleScript del cliente):

- Por cada pista activa: busca los keyframes vecinos, calcula `alpha` con `TweenService:GetValue(alpha, EasingStyle, Direction)` e interpola `CFrame:Lerp`.
- Mezcla por capas, igual que las prioridades de Roblox:
  - `Base` (locomoción o idle, con fundido cruzado de 0,25 s);
  - `Accion` (encabritarse, sacudirse…, que sobrescribe por grupo);
  - `Aditiva` (procedural, que se multiplica encima).
- Escribe **`motor.Transform = base * accion * aditiva`** en `RunService.PreSimulation`.
- **No crea `Animator`**, así que no hay throttling externo ni acumulación.

**3. Capa procedural:**

- respiración;
- *head look* con resorte crítico (ω≈8–12);
- resortes de cola y orejas que leen la aceleración del body;
- banking;
- *pies_ajuste*;
- fase y velocidad aleatorias por semilla.

**4. Cerebro ligero** (`IAAnimal`, también en el cliente):

- máquina de estados: `Idle` ↔ `Pasear` ↔ `Comer` ↔ `Echado` ↔ `Dormir`, más `Reaccionar` (jugador cerca, comida, susto);
- elige idles aleatorios por peso sin repetir y ajusta la velocidad de la marcha a la velocidad real para que no patine.

**5. Servidor.**

- **Animales del lobby (decorativos):** el servidor genera cada animal con una **semilla** y una **zona de paseo**, como atributos. Cada cliente simula el paseo de forma determinista con la semilla y el tiempo del servidor (`workspace:GetServerTimeNow()`), así que todos ven lo mismo sin tráfico.
- **Montables:**
  - el **movimiento** es autoritativo del servidor, o del jinete con propiedad de red;
  - el **estado** de animación (`Estado`, `Velocidad`) va como atributo replicado;
  - la animación sigue siendo local en cada cliente.

**6. Compatibilidad opcional con Animator.** El mismo generador exporta cada clip a **`KeyframeSequence` .rbxmx**:

```
Keyframe(Time) > Pose(Name = "Pivote_<grupo>", CFrame, EasingStyle, EasingDirection)
```

Las poses van jerárquicas según el rig. Así Claude puede abrirlas en el Animation Editor, retocarlas o subirlas (Open Cloud `assetType: "Animation"`) si algún día quiere usar `AnimationController` + `Animator`, por ejemplo para un montable concreto. Si se elige esa vía, la capa procedural se aplica en PreSimulation **solo si `not animator.EvaluationThrottled`**.

**Por qué el híbrido C:** junta la calidad de autor de A&S (poses con easing y *overlap*) con la vida procedural barata, sin cientos de uploads ni dependencia del throttling. Además encaja con la forma en que ya trabajamos: un generador Python que es **la misma fuente** para modelo, ficha y animación, y Claude solo integra módulos `.lua`.

### 8.3 Rendimiento con unos 60 animales

| Nivel LOD | Distancia a la cámara | Frecuencia | Qué se evalúa |
|---|---|---|---|
| L0 | < 35 studs y en pantalla | cada frame | Clip completo, todas las capas procedurales y resortes |
| L1 | 35–80 | 30 Hz (frames alternos) | Clip completo y respiración. Sin resortes ni *head look* |
| L2 | 80–150 | 10 Hz | Solo body, patas y cabeza (cola y orejas congeladas) |
| L3 | > 150 o fuera del cono de cámara | 0 | Congelado. Con `StreamingEnabled` y `ModelStreamingMode = Atomic`, puede que ni exista |

- **Presupuesto:** a 60 Hz, ≤ 1 ms por frame en total. Con unos 10 animales en L0 y unos 20 en L1, salen unas 250 escrituras de `Transform` por frame, que es barato porque `Transform` se aplica en lote.
- **Tiempo:** se mide con `debug.profilebegin("Animales")` en el MicroProfiler.
- **Mover los modelos:** la `Raiz` va anclada, y cada paso se mueven todas las raíces con **`workspace:BulkMoveTo({raices}, {cframes}, Enum.BulkMoveMode.FireCFrameChanged)`**, no con 60 `PivotTo`. Las Parts desanclados van soldados y siguen a la raíz.
- **Física:**
  - `CanCollide=false`, `CanQuery=false` y `CanTouch=false` en todas las Parts menos un *hitbox* invisible si hace falta (para montar o clicar);
  - `CastShadow` solo en el body y las piezas grandes;
  - `Massless` en las extremidades.
- **Escalonar la IA:** las decisiones de cada animal se reparten en ventanas distintas (unas 6 IA por frame como mucho), y el raycast al suelo va cada 0,2 s, no cada frame.
- **Paralelismo opcional:** con más de 100 animales, se puede mover el cálculo de poses a **Parallel Luau** (Actors) y escribir `Transform` en la fase serial.

---

## 9. Plan de trabajo para Claude (orden sugerido)

1. **Rig v2** (lo genero yo con `_gen/especies.py` y se regenera `AnimalesData.lua`):
   - añadir `Raiz`;
   - dividir `ear` en `earL`/`earR` y `wing` en `wingL`/`wingR`;
   - añadir `tail2` y `neck` donde aplique;
   - colgar las orejas y la mandíbula de `head`.

   `ConstruirAnimal` crea la jerarquía y deja el body desanclado.
2. **`AnimadorAnimal.lua`:** reproductor de clips, capas y escritura de `Transform` en PreSimulation, con prueba en una vaca.
3. **Capa procedural:** respiración, *head look*, resortes, banking y variación de fase.
4. **Clips base por arquetipo** (los genero yo como datos):
   - 6.1 y 6.2 primero, porque cubren 44 especies;
   - luego aves, nadadores y especiales.
5. **Clips específicos** de cada especie.
6. **`IAAnimal`:** estados, idles por peso, paseo determinista por semilla y reacción al jugador.
7. **Montables:** montar y desmontar, trote y galope sincronizados con la velocidad, y el estado replicado.
8. **LOD y presupuesto:** niveles L0–L3, `BulkMoveTo` y medición con MicroProfiler (≤ 1 ms con 60 animales).
9. **Opcional:** exportar los KeyframeSequences `.rbxmx` para el Animation Editor.

---

## 10. Fuentes

**Actions & Stuff**

- Marketplace y fichas: [chunk.gg](https://chunk.gg/@oreville/actions-and-stuff), [bedrockuniverse](https://www.bedrockuniverse.com/en/minecraft-marketplace/texture-pack/actions-stuff-1-1)
- Oreville Studios: [Content Guide](https://guides.orevillestudios.com/actions-and-stuff), [guía para creadores](https://guides.orevillestudios.com/Creators-23fd7015059881aa8dd8cecb7f948f58), [notas 1.8](https://guides.orevillestudios.com/1-8-2a9d7015059880c1b616f79ad4f3831d)
- Mojang: [Let's Play: Actions & Stuff](https://www.minecraft.net/en-us/article/let-s-play--actions---stuff), [Bedrock Creator Camp](https://www.minecraft.net/en-us/creator/article/bedrock-creator-camp)
- Wikis y registros de cambios: [NamuWiki](https://en.namu.wiki/w/Actions%20&%20Stuff), [DwarvenWiki: mob animations](https://dwarvenwiki.thehope.family/pack/actions-and-stuff/guides/how-to/by-itself/mob-animations), [registro de updates (espejo en nullforums)](https://nullforums.net/resources/actions-stuff.11550/updates)
- Equipo: [vippori (Oreville)](https://www.vippori.com/about)
- Comparación en Java: [Fresh Animations (Modrinth)](https://modrinth.com/resourcepack/fresh-animations)

**Videos**

- Oficiales: [VDk8niB2Obw](https://www.youtube.com/watch?v=VDk8niB2Obw), [ilEpCcj48Bk](https://www.youtube.com/watch?v=ilEpCcj48Bk), [RAIp3huX3A0](https://www.youtube.com/watch?v=RAIp3huX3A0)
- DoctorHg: [zumJPDQurbQ](https://www.youtube.com/watch?v=zumJPDQurbQ), [u079AFzRxlM](https://www.youtube.com/watch?v=u079AFzRxlM)

**Principios y locomoción**

- [Twelve basic principles of animation](https://en.wikipedia.org/wiki/Twelve_basic_principles_of_animation)
- [Horse gait](https://en.wikipedia.org/wiki/Horse_gait)
- [Fish locomotion](https://en.wikipedia.org/wiki/Fish_locomotion)
- [Snake (locomoción)](https://en.wikipedia.org/wiki/Snake)

**Roblox**

- Documentación: [Use animations](https://create.roblox.com/docs/animation/using), [Animator](https://create.roblox.com/docs/reference/engine/classes/Animator), [Motor6D](https://create.roblox.com/docs/reference/engine/classes/Motor6D), [Task scheduler](https://create.roblox.com/docs/performance-optimization/microprofiler/task-scheduler), [AnimationTrack](https://create.roblox.com/docs/reference/engine/classes/AnimationTrack), [AnimationPriority](https://create.roblox.com/docs/reference/engine/enums/AnimationPriority), [PoseEasingStyle](https://create.roblox.com/docs/reference/engine/enums/PoseEasingStyle), [KeyframeSequenceProvider](https://create.roblox.com/docs/reference/engine/classes/KeyframeSequenceProvider)
- Anuncios en DevForum: [permisos de animación (jul 2025)](https://devforum.roblox.com/t/improving-animation-asset-permissions/3852101), [subida de animaciones por Open Cloud (oct 2025)](https://devforum.roblox.com/t/open-cloud-upload-support-for-more-asset-types/4022082), [ClientAnimatorThrottling fase 3 (abr 2026)](https://devforum.roblox.com/t/live-clientanimatorthrottling-phase-3-rollout/4568218), [LoadAnimation obsoleto](https://devforum.roblox.com/t/deprecating-loadanimation-on-humanoid-and-animationcontroller/857129)
- Hilos de DevForum: [Transform sobrescrito por el Animator](https://devforum.roblox.com/t/animation-overriding-motor6dtransform/3630180), [replicación en modelos que no son el personaje](https://devforum.roblox.com/t/how-to-replicate-animations-on-models-that-arent-directly-part-of-playercharacter-but-are-network-owned/3612067)
