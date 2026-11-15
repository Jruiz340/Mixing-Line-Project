# UI DEL JUEGO v3: HUD y menús como escenario ilustrado

Usa el mismo lenguaje que el Cofre del ritmo y la Tienda Premium v3: objetos renderizados en Blender, foco de luz, madera, cera, postales y planos. **Todo son PNG.** La regla es **un solo foco por pantalla** y nada que parezca formulario o lista plana.

## Qué hay en el zip
| Carpeta | Contenido |
|---|---|
| `00_VISTA_PREVIA.jpg` | Las 8 pantallas principales en una sola imagen |
| `mockups/` | 01 HUD · 02 HUD con Creador abierto · 03 Niveles · 04 Récords · 04b Récords sin marcas · 05 Comunidad · 06 Editor · 06b menú ⋯ · 06c confirmar Borrar · 07 Perfil · 08a/08b prueba de teléfono 2376×1080 · 09 antes/después · 10 storyboard de movimiento · 11 hoja de piezas y arte |
| `ui_png/` | 56 piezas 2D, incluida la nueva `boton_peligro` (cera roja, solo para Borrar), + `ui_png_index.json` |
| `arte/` | 25 objetos: dioramas de los 4 niveles, podio, medallas, trofeo, vitrina tapada, banco de trabajo, emblema JUGAR, puesto, fogata, avatar, herramientas… |
| `iconos/` | Iconos blancos que se tiñen |
| `roblox/` | `UIJuegoV3Config.lua`, `Kit3.lua` (el mismo constructor que la Tienda v3), `UIJuegoV3.client.lua` |
| `scripts/` | Generadores de mockups, arte y config |

## Pantallas
- **HUD.**
  - **Tarjeta del jugador:** avatar en un disco de madera, nombre en un tablón y título en una cinta morada. Debajo, el saldo de notas (con “+”) y las vidas.
  - **6 botones-objeto** en discos de madera con aro de oro: Tienda (un puesto), Premium (gemas), Logros (trofeo), Récords (medalla), Comunidad (fogata) y Perfil (avatar). Son compactos y del mismo tamaño.
  - **Creador** es un tablón con herramientas. Al tocarlo cae una **bandeja** con Editor, Revisar, Mapear y Dueño.
  - **JUGAR es el héroe:** botón dorado grande, emblema de “play” que sobresale, halo y rayos lentos detrás.
  - El **Cofre del ritmo** queda **exactamente igual** (OFERTAS v2).
- **Niveles.**
  - El nivel es un **diorama sobre una tarima de escenario**, con cortinas y foco.
  - La ficha va sin panel: zona, nombre grande y descripción. Dificultad, duración y ritmo van en 3 placas de madera. Las coronas usan una corona de verdad y el progreso es un sello verde “100 %”.
  - **JUGAR** es el único botón dorado. Al lado van el récord con medalla y los chips Guías y Línea.
  - El selector son **postales colgadas de una cuerda con pinzas**. La elegida brilla.
- **Récords.**
  - **Podio** con números 1, 2 y 3. Las medallas de oro, plata y bronce caen, y debajo de cada una hay una **placa** con nombre y marca.
  - A la derecha, un sello de cera con **TU MEJOR** marca.
  - Arriba a la izquierda, una postal del nivel con flechas para cambiarlo.
  - Si el nivel no tiene marcas (La Fragua), el podio queda vacío con un trofeo, el texto **“Sé el primero”** y JUGAR.
- **Comunidad.** Hay dos **vitrinas tapadas con candado** y la etiqueta “Próximamente”, en penumbra. El foco va a un pedestal con un **plano “Tu nivel aquí”**, la cinta “TU ESCAPARATE” y el botón dorado **Ir al Editor**.
- **Editor.**
  - A la izquierda, un **banco de trabajo** con herramientas y el botón dorado **Crear nivel**.
  - A la derecha, los niveles guardados son **planos azules colgados de una cuerda**, con nombre y fecha.
  - Cada plano tiene sus botones: Editar, ▶ (jugar) y ⋯.
  - El **⋯** abre un tablón con Hacer oficial, Copiar código y **Borrar** (en rojo).
  - **Borrar siempre pide confirmación:** un pergamino con un sello “!”, el texto “No se puede deshacer” y el **único botón rojo**.
- **Perfil (sala de trofeos).**
  - El avatar va en un pedestal con foco, con el nombre en una cinta y el título.
  - Hay un **estante con trofeo, corona, gemas y medalla**, y en cada uno una etiqueta colgante: Logros 16/17, Coronas 18, Diamantes 40 y Fama 306.
  - Debajo, 4 **placas**: Partidas, Completadas, Caídas y Notas ganadas. Luego va el resumen de niveles y la racha.
  - Los ajustes (Guía de giros y Música) son dos chapas pequeñas arriba a la izquierda.
- **Barra de pestañas táctil.** Es un tablón de madera con 5 discos. El de la pestaña activa es más grande, con halo dorado y la etiqueta en oro. Arriba a la derecha está siempre **Plaza** (volver al HUD).

## Cómo montarlo en Roblox
1. Sube `ui_png/`, `arte/` e `iconos/` y pega los `rbxassetid://` en `C.Imagenes` de `UIJuegoV3Config.lua`.
2. En ReplicatedStorage crea la carpeta `UIJuegoV3` con `UIJuegoV3Config` y `Kit3` (ModuleScripts).
3. `UIJuegoV3.client.lua` va como LocalScript en StarterPlayerScripts. **Quita o desactiva el HUD y los menús antiguos (ui-juego v2)**, pero deja `OfertasBoton.client.lua` y `OfertasPantalla.client.lua` como están.
4. Conecta tu juego con los eventos de `ReplicatedStorage.UIJuegoV3`:
   - `Accion` (lo dispara la UI): `"Jugar", nivelId`, `"EditarNivel", id`, `"JugarNivel", id`, `"CrearNivel"`, `"HacerOficial", id`, `"CopiarCodigo", id`, `"BorrarNivel", id`, `"Logros"`, `"Revisar"`, `"Mapear"`, `"Dueno"` y `"Ajuste", nombre`.
   - `Abrir` (lo escucha la UI): `"Niveles"`, `"Records"`, `"Comunidad"`, `"Editor"`, `"Perfil"` o `nil` para volver al HUD.
5. **PUENTE.datos()** (arriba del cliente) debe devolver tus datos reales con la forma de `C.Datos`. Por ahora devuelve los datos de ejemplo de la v2: Atheus, 13 267 notas, los 4 niveles, los récords de Primera Luz, los 3 niveles guardados y las cifras del perfil.
6. Los botones Tienda y Premium abren la **Tienda Premium v3** (`ReplicatedStorage.TiendaPremiumV3.Abrir`). Puedes cambiarlo en `C.Acciones`.

### Para Claude
- `scripts/juego3.py` dibuja y **graba** cada elemento. `make_config3.py` los exporta así:
  - `C.HUD.Izquierda`, `C.HUD.Centro` y `C.HUD.Bandeja`;
  - `C.Pantallas.{Niveles, Records, RecordsVacio, Comunidad, Editor, Perfil}`;
  - y las capas `C.Capas.{EditorOpciones, ConfirmarBorrar}`.
- HUD: la columna izquierda va anclada a la izquierda con `ScreenInsets = CoreUISafeInsets`, para que no quede bajo el notch (ver `08a`). JUGAR y la pista van centrados. La escala es k = min(alto/1080, ancho/1440).
- Ids útiles:
  - `Boton_<Nombre>` (HUD, Plaza, Jugar, CrearNivel, IrEditor…), `Tab_<Pestaña>`, `Postal_<nivelId>`;
  - `Accion_Editar_/Jugar_/Mas_<slot>`, `Menu_Oficial/Copiar/Borrar`, `Accion_Cancelar/Borrar`;
  - textos: `Nivel_Nombre`, `Nivel_Zona`, `Nivel_Desc`, `Nivel_Duración`, `Nivel_Ritmo`, `Nivel_Coronas`, `Nivel_Record`, `Dato_<…>`, `Saldo`, `Vidas` y `Jugador_Nombre`.

### Movimiento (ver `mockups/10_storyboard_movimiento.png`)
| Momento | Qué pasa |
|---|---|
| HUD | Los rayos de JUGAR giran (60 s por vuelta) y JUGAR late 1→1.04 cada 4 s |
| Creador | La bandeja cae 60 px (Back Out 0.45 s) y la flecha gira 180° |
| Abrir un menú | Blur 0→18 y los elementos entran en escalera de 0.05 s: `caer`, `pop`, `golpe` (sellos y medalla de oro), `balanceo` (postales, placas, etiquetas) |
| Elegir nivel | La postal sube a 1.06 y cambian el diorama y la ficha |
| Borrar | El pergamino aparece con pop y el sello golpea |
Con Movimiento reducido activado, todo aparece directo.

## Límites conocidos
- El Editor muestra **3 planos** (los más recientes). Si hay más, habrá que añadir flechas para paginar.
- El **avatar** es un render genérico. Si quieres el avatar real del jugador, pon un `ViewportFrame` o `Players:GetUserThumbnailAsync` en la tarjeta y en el Perfil.
- Las fuentes en Roblox son FredokaOne y BuilderSans, no Lilita One y Fredoka. Las estrellas de dificultad usan los iconos `estrella` y `estrella_vacia`.
- Solo `Primera Luz` tiene récords en los datos de ejemplo. Los demás niveles muestran la variante “Sé el primero”.
- Lo probé compilando con `luau-compile` y `luau-analyze` (sin errores fuera de los globales de Roblox). **No lo probé en Roblox Studio.**
