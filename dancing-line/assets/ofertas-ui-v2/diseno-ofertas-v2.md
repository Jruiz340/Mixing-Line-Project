# OFERTAS v2: un botón-cofre y una pantalla propia

**Qué cambió respecto a v1.** v1 era un panel lateral desplegable y se leía como un formulario o una lista. En v2:

1. El HUD tiene **un solo botón llamativo, el "Cofre del ritmo"**.
2. Al tocarlo, se abre una **pantalla propia de ofertas**: un escenario con foco, rayos, sello de cera, tarjetas con formas distintas y una repisa con objetos.

Ninguna parte es una lista.

Todo es original: arte 3D renderizado en Blender y piezas 2D procedurales. No se usa ningún asset de Dancing Line ni el logo de Robux; se usa el glifo `utf8.char(0xE002)`.

---

## 1. Mapa de archivos

| Carpeta | Contenido |
|---|---|
| `mockups/` | Las imágenes del diseño, numeradas. Si estás en el celular, empieza por aquí. |
| `ui_png/` | Piezas 2D de la interfaz (cintas, etiquetas, ticket, arco, vitrina, foco, rayos…). Su índice está en `ui_png/ui_png_index.json`. |
| `arte/` | Arte ilustrado renderizado en Blender: cofres, bolsa de notas, poción, farolillos, pedestal, letrero, estante, sello de cera… |
| `iconos/` | Iconos blancos de la UI del juego (se tiñen en Roblox). |
| `roblox/` | Los scripts, listos para pegar en Studio (ver §6). |
| `scripts/` | Los generadores en Python y Blender, para regenerar todo con otros números. |
| `investigacion-ofertas.md` | La investigación de marketing de v1, con fuentes. Sigue vigente. |

**Mockups:**

| Archivo | Qué muestra |
|---|---|
| `01_conceptos_boton` | 4 conceptos de botón (reposo, atención y presionado), las especificaciones y por qué gana B. |
| `02_hud_boton_reposo` | El HUD real con el cofre en reposo. |
| `03_hud_boton_atencion` | El cofre en estado de atención: tapa entreabierta, rayos, halo, sello "3" y la píldora "¡Oferta nueva!". |
| `04_pantalla_ofertas` | La pantalla principal. |
| `05_pantalla_pack_inicial` | La misma pantalla con el Pack del Bosque como héroe (jugador nuevo). |
| `06_revelacion_compra` | La revelación que aparece después de comprar. |
| `07a` / `07b` | Prueba en teléfono a 2376×1080. |
| `08_storyboard_movimiento` | Los 12 cuadros de la animación. |
| `09_hoja_piezas_y_arte` | Todas las piezas y el arte. |
| `10_antes_despues` | Comparación entre v1 y v2. |

---

## 2. El botón: "Cofre del ritmo" (concepto B, el elegido)

**Por qué gana:**
- Un cofre significa *premio*: se entiende sin leer, incluso a tamaño de pulgar.
- Su silueta redonda (cofre sobre un disco de madera con aro dorado) no se confunde con los botones cuadrados de Roblox ni con JUGAR.
- Rebota con el **pulso de la música del lobby**, lo que lo conecta con un juego de ritmo.
- Su luz dorada es el **único brillo del HUD**: llama la atención sin saturar.

**Conceptos descartados:**
- **A (letrero colgante):** se lee como un menú.
- **C (medallón de cera):** es abstracto; no se entiende qué hay dentro.
- **D (caja musical):** se confunde con la Tienda.

| Estado | Cómo se ve | Movimiento |
|---|---|---|
| Reposo | Cofre cerrado y halo suave | Rebota con el pulso (`C.Ritmo.bpm`, amplitud 6 %). El golpe cae al inicio de cada tiempo y decae en ¼ de tiempo. |
| Atención (solo si hay oferta **no vista**) | Tapa entreabierta con monedas brillando, rayos, destellos, sello de cera con el número y la píldora "¡Oferta nueva!" | Tapa con 0,40 s Back Out. Rayos: 360° en 12 s, 3 ciclos. El halo respira 3 veces y se queda quieto. La píldora dura 3 s, una vez por rotación. |
| Presionado | Disco oscurecido y cofre a 0,92 | 0,08 s Quad Out; al soltar, 0,18 s Back Out. |
| Urgente (< 1 h) | Cinta y chip pasan de verde a **oro** | Sin rojo y sin parpadeo. |

- **Contador:** sello de cera rojo (el lacre de la marca, no un color de error). Cuenta solo lo que hay: héroe, arco, vitrina, regalo y repisa sin comprar.
- **Temporizador:** chip colgado de la cinta. Muestra `mm:ss` o "3 h 12 min". Al llegar a 0 pide al servidor la **siguiente** oferta real; nunca reinicia el mismo contador.
- **Colocación:** arriba a la derecha, alrededor de (1704,178) en el diseño de 1920×1080. Está bajo la barra de Roblox y lejos del salto táctil (abajo a la derecha) y de JUGAR (abajo al centro).
- **Tamaño:** disco de 184 px y área táctil de 240×262 px de diseño (≥ 44 pt en un teléfono).
- **Variante A/B:** con ritmo / sin ritmo.

---

## 3. La pantalla de ofertas (marco de diseño 1920×1080)

Hay **un solo punto focal**: el héroe bajo el foco, con el único botón dorado lleno. El resto se presenta como objetos secundarios con formas distintas.

| Zona | Qué es | Por qué |
|---|---|---|
| Fondo | Mundo desenfocado (BlurEffect a 18), velo oscuro y **viga de madera** con remaches dorados a todo lo ancho | Separa la pantalla del juego y mantiene la identidad de cabaña. |
| Título | **Letrero de madera colgado** de la viga, con "OFERTAS" en dorado | Entra cayendo y balanceándose. |
| **Héroe** | Cono de luz, rayos que giran (60 s por vuelta), motas, **pedestal** con aro dorado y runas, arte grande (440 px) | Se presenta como la *revelación de una recompensa*. |
| Sello de valor | Sello de cera rojo inclinado: "+30 % NOTAS" o "x3 VALOR" | El valor se ve antes que el precio. |
| Cinta | Cinta verde (roja en el Pack inicial) con el nombre, cruzando el pedestal | Jerarquía fuerte y legible a distancia. |
| Tiempo | **Etiqueta de pergamino colgada** de la cinta: "CAMBIAN EN 35:10" o "SOLO 1 VEZ · 2 d 4 h" | Es tiempo real, sin falsa urgencia. |
| Compra | **Único botón dorado**: glifo de Robux y el precio real. Al lado, el ancla tachada "antes R$ 79" o "por separado R$ 237", **solo si existe** | Precio honesto. |
| Arco | Tarjeta alta en forma de arco: poción "Notas x2", sello "+50 %", botón oscuro con el precio | Secundaria, con otra forma y otro tamaño. |
| Ticket | **Ticket inclinado −5°**: "REGALO DIARIO · Gratis · Reclamar" | Hay algo gratis en cada visita, lo que crea el hábito de abrir. |
| Vitrina | Caja de cristal con el Farolillo dorado: "EDICIÓN LIMITADA", "Quedan 37 de 500" y una barra | Escasez **real** (stock global). Solo aparece en su ventana y con stock. |
| Repisa CON NOTAS | Estante de madera con soportes de hierro; 3 objetos **de pie**; **etiquetas de precio colgando** del canto (♪125, precio anterior 250 tachado, −50 %) | Ofertas con la moneda blanda. Lo que ya tienes lleva el sello verde "TUYA". |
| Cierre | Botón redondo de madera con una X, más Escape o el botón B del mando | |
| Saldo | Píldora con ♪ 13 267 y + | |

**Pack inicial** (`05`):
- Cofre abierto con monedas y una nota dentro.
- Cinta roja "PACK DEL BOSQUE" y sello "x3 VALOR".
- Chips de contenido: 1 200 notas, Farolillo, x2 · 30 min.
- Ancla "por separado R$ 237", que es la suma **real** de los productos (`anclaProductIds`).

**Después de comprar** (`06`):
- Velo, haz de luz, rayos, halo y el arte enorme.
- 14 monedas salen disparadas.
- Cinta dorada "¡ES TUYO!", "+650 notas añadidas a tu saldo" y "Gracias por apoyar el juego".
- Botón "Genial".
- Al volver, si la oferta no es repetible, el héroe queda con el sello **COMPRADO** y el botón cambia a "Ver tienda".

---

## 4. Movimiento (TweenInfo en `C.Movimiento`; la secuencia está en `C.SECUENCIA`)

| t | Qué pasa | TweenInfo |
|---|---|---|
| 0,00 | Toque: el cofre se hunde a 0,92 | 0,08 Quad Out |
| 0,00 | **Morph:** la pantalla crece *desde el cofre* (escala 0,12 → 1; posición del cofre → centro) | 0,35 Quint Out |
| 0,00 | Velo y blur 0 → 18 | 0,25 Quad Out |
| 0,35 | Foco, rayos, charco de luz y motas | 0,20 Quad Out |
| 0,47 | El letrero cae desde y −260 y se balancea de −6° a 0° | 0,50 Back Out + 1,2 Elastic Out |
| 0,62 | El héroe pasa de 0,3 a 1 (sobrepasa 1,08) y sube 60 px | 0,45 Back Out |
| 0,87 | El sello golpea: escala 1,6 → 1, rotación 30° → 12° | 0,22 Back Out |
| 0,97 | Arco, ticket y vitrina: y +60 → 0 y aparecen; 0,08 s entre cada una | 0,32 Quint Out |
| 1,25 | La repisa: los objetos saltan 0 → 1, con 0,05 s entre ellos; las etiquetas oscilan | 0,28 Back Out + 1,2 Elastic Out |
| — | Cerrar: el morph inverso hacia el cofre | 0,22 Quint In |
| — | Revelación: el arte pasa de 0,2 a 1, la cinta se abre desde el centro y salen las monedas | 0,45 Back Out / 0,7 Quint Out |
| — | "Te faltan notas": la etiqueta tiembla ±8° tres veces | 0,06 Sine |

- **Reducir movimiento:** si `GuiService.ReducedMotionEnabled` está activo, todo aparece sin tween. Solo siguen los bucles lentos de ambiente.
- Los bucles de ambiente (rayos, motas, destellos) **solo** corren con la pantalla abierta.

---

## 5. Reglas honestas (siguen las de v1)

- Precios **siempre** con `GetProductInfoAsync`. Si no hay precio real, se muestra "…" y no se puede comprar.
- El ancla tachada solo aparece si existe el producto normal (`anclaProductId`) o la suma real (`anclaProductIds`). En Studio sin IDs se usa `anclaRef`, solo para probar.
- Los temporizadores rotan a otra oferta real y nunca se reinician. El stock limitado es un contador global real.
- No hay cajas aleatorias pagadas (`C.Politicas.ofertasAleatorias = false`).
- El texto es apto para todas las edades, sin presión ("¡COMPRA YA!" está prohibido).
- La pantalla **nunca se abre sola** en v2: el botón ya cumple esa función.
- ProcessReceipt es idempotente: el PurchaseId se escribe junto con la entrega en un solo `UpdateAsync`.
- El regalo diario usa la misma técnica: entrega y marca de tiempo en la misma escritura.

---

## 6. Instalación en Roblox Studio

1. Crea `ReplicatedStorage/Ofertas` (Folder).
2. Dentro de esa carpeta pon dos ModuleScripts: **OfertasConfig** (`roblox/OfertasConfig.lua`) y **OfertasKit** (`roblox/OfertasKit.lua`).
3. En `ServerScriptService`, crea el Script **OfertasServer** (`roblox/OfertasServer.server.lua`). Crea los Remotes solo.
4. En `StarterPlayer/StarterPlayerScripts`, crea dos LocalScripts: **OfertasBoton** y **OfertasPantalla**.
5. Sube las imágenes de `ui_png/`, `arte/` e `iconos/` y pega cada `rbxassetid://…` en `C.Imagenes`. Si una imagen queda vacía, se dibuja un hueco gris para que puedas probar el layout.
6. Rellena los `productId` (productos de desarrollador) y los `anclaProductId(s)`.
7. Pon tu BPM en `C.Ritmo.bpm`. Si quieres un pulso exacto, pon la ruta del Sound del lobby en `C.Ritmo.sonido`.
8. Durante un nivel, pon `LocalPlayer:SetAttribute("EnNivel", true)` para ocultar el botón, y `false` al volver al lobby.
9. Conecta tu economía en `Juego.darNotas / darArticulo / activarBoost` (OfertasServer).

**Cómo se comunican las piezas:**
- `OfertasKit.Abrir:Fire(posiciónDelCofre)` abre la pantalla, que crece desde esa posición.
- `OfertasKit.Cerrada` vuelve a mostrar el botón.
- La pantalla oculta `TouchGui` (el salto) mientras está abierta y lo restaura al cerrar.

---

## 7. Limitaciones (para quien lo implemente)

- **Fuente:** los mockups usan Lilita One para los títulos. En Roblox se usa **FredokaOne**, que viene integrada; el resultado es muy parecido, pero no idéntico. El "OFERTAS" dorado se hace con un UIGradient y un UIStroke, no con el relieve del mockup.
- **Probado:** los scripts **compilan** (luau-compile) y pasan luau-analyze sin errores. Los únicos avisos son los globales de Roblox, que es lo esperado.
- **No probado en Studio:** hay que ajustar visualmente los ZIndex y la colocación del texto sobre el arte real.
- **Morph:** escala el marco entero desde el cofre, sin CanvasGroup grande (por memoria). Las tarjetas sí usan CanvasGroup, que es pequeño.
- **Etiqueta colgante:** el balanceo usa `Rotation` con AnchorPoint arriba. En Roblox la rotación no recorta a los hijos; está bien porque no hay `ClipsDescendants`.
- **Precio en los mockups:** se ve "R$" dentro de un círculo oscuro como marcador. En el juego se muestra el glifo oficial `utf8.char(0xE002)`.
- **Arte:** son renders de Blender recortados (PNG con transparencia). Para un estilo más "cartoon", ajusta los materiales en `scripts/arte_blender.py`; vuelve a renderizar cada pieza en unos 10 s.
- **"Ver tienda":** cierra la pantalla. Conecta ahí tu Tienda real.

---

## 8. Cómo regenerar

```bash
blender -b -P scripts/arte_blender.py -- --samples 64 --res 768   # arte 3D -> render_raw/ (no incluido en el zip)
python3 scripts/arte_post.py      # recorta -> arte/
python3 scripts/piezas2.py        # piezas 2D -> ui_png/
python3 scripts/mock2.py && python3 scripts/mock2.py resto   # mockups
python3 scripts/make_config2.py   # roblox/OfertasConfig.lua con el MISMO layout de los mockups
```

Los números de `scripts/escena.py` (BOTON y PANT) son la única fuente del layout: dibujan los mockups y también se escriben en `C.Layout`.
