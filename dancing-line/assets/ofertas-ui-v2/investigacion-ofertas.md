# Investigación: cómo diseñar el panel OFERTAS para que venda (sin abusar)

Proyecto: lobby tipo Dancing Line en Roblox. Objetivo de Juan: que el panel de ofertas "se note pero sin abusar" y que la gente gaste.
Fecha: 14 nov 2026. Todas las afirmaciones llevan su fuente. No hay cifras inventadas: los números que aparecen vienen de la fuente citada.

---

## 0. Resumen en 10 líneas

1. **Ancla + valor**: la gente evalúa precios en relación con una referencia (anclaje). Tachar un precio funciona, pero **solo si ese precio existe de verdad**. Si no, es engaño (FTC, Roblox).
2. **Una sola oferta héroe** y el resto calmado. Lo que parece anuncio se ignora (ceguera de banner, NN/g).
3. **Packs iniciales**: se compran sobre todo al principio. Mejor dar *más contenido* que bajar mucho el precio.
4. **Personalización por contexto** (le faltan notas, falló 3 veces, nunca compró): es la práctica estándar de los juegos que más facturan.
5. **Rotación con temporizador real** (Brawl Stars, Clash Royale, Fortnite, Blox Fruits). Si el contador se reinicia y vuelve la misma oferta, es un patrón oscuro.
6. **Escasez real**: stock global contado en el servidor. Nunca un "quedan 3" falso.
7. **Movimiento sutil y corto** (100–500 ms). Un brillo de vez en cuando sí; parpadeos infinitos no.
8. **Roblox es para todas las edades**: nada de "¡COMPRA YA!". Roblox recomienda "Ver artículo", "Ver precio", "Abrir tienda".
9. **Técnico**: el servidor entrega en `ProcessReceipt` de forma idempotente y lee los precios de `MarketplaceService`. Nunca se escriben a mano.
10. **Medir**: los pasos del embudo (Visto, Abierto, Clic, Prompt, Comprado) se registran con `AnalyticsService`, y una variante A/B con campos personalizados.

---

## 1. Psicología de precios: ancla, valor y señuelo

- **Anclaje**: según Tversky y Kahneman (1974), las personas parten de un valor inicial y lo ajustan de forma insuficiente. En su experimento de la ruleta, anclas arbitrarias de 10 y 65 dieron medianas de 25 % y 45 %.
  Fuente: Tversky & Kahneman, *Judgment under Uncertainty: Heuristics and Biases*, Science 1974. https://www.science.org/doi/10.1126/science.185.4157.1124 (PDF: https://pages.ucsd.edu/~mckenzie/TverskyKahneman1974Science.pdf)
  - **Aplicación**: el precio tachado o el "Por separado: R$ 237" tiene que ser el **precio real** del producto normal. En el código se lee de `anclaProductId(s)` con `MarketplaceService`. Si no existe, no se tacha nada.
- **Efecto señuelo (dominancia asimétrica)**: añadir una opción claramente peor puede aumentar la elección de la opción que la domina.
  Fuente: Huber, Payne & Puto (1982), *Journal of Consumer Research* 9(1). https://doi.org/10.1086/208899
  - **Aplicación**: el héroe (650 notas por R$ 59) y la secundaria (x2 por R$ 49) se comparan entre sí. No se crean señuelos falsos; basta con que el héroe tenga el mejor valor por nota y lo diga ("Mejor precio por nota").
- **Valor en una cifra**: Brawl Stars muestra "Nx Value" en los packs baratos y "X % Off" con precio tachado en los caros (análisis de la tienda F2P).
  Fuente: https://reversenerf.com/why-people-spend-in-brawl-stars-f2p-store-analysis/
  - **Aplicación**: una sola insignia de oro lleno por panel: "+30 % NOTAS" o "x3 VALOR".

## 2. Temporizadores, rotación y escasez

- **Clash Royale**: las ofertas diarias se renuevan cada 24 h, el primer espacio suele ser un regalo diario y los espacios varían según el nivel del rey.
  Fuente: https://support.clashroyale.com/hc/en-us/articles/49484889956251-Shop-Offers
- **Fortnite**: la Tienda de objetos se renueva cada día a las 00:00 UTC. Algunas secciones duran varios días y cada una tiene su propia cuenta atrás.
  Fuente: https://www.epicgames.com/help/en-US/c-Category_Fortnite/c-Fortnite_Gameplay/when-does-fortnite-s-item-shop-refresh-a000094323
- **Blox Fruits (Roblox)**: el stock del vendedor rota cada 4 h, igual en todos los servidores.
  Fuentes: https://bffr.fr/wiki/en/pnj/blox-fruit-dealer/ · https://blox-fruits.fandom.com/wiki/Blox_Fruit_Dealer
- **Pet Simulator 99 (Roblox)**: combina gamepasses permanentes, packs limitados por evento y una cadena de recompensas con temporizador ("Forever Pack"). Se cita como ejemplo de monetización agresiva, lo que también sirve de advertencia.
  Fuentes: https://petsimulatorwiki.com/wiki/exclusive-shop-pet-simulator-99/ · https://petsimulatorwiki.com/wiki/the-forever-pack-pet-simulator-99/ · https://rowatcher.com/news/pet-simulator-99-inside-roblox-s-most-aggressive-monetization-machine
- **Límite legal**: la FTC (EE. UU.) considera engañosos los temporizadores falsos que se reinician y la escasez falsa ("solo quedan X" sin ser verdad).
  Fuente: FTC, *Bringing Dark Patterns to Light* (2022). https://search.ftc.gov/system/files/ftc_gov/pdf/P214800%20Dark%20Patterns%20Report%209.14.2022%20-%20FINAL.pdf
  - **Aplicación**: rotación global cada 4 h calculada desde una época fija (`OfertasConfig.Rotacion`). La ventana del pack inicial es de 72 h por jugador desde que lo ve por primera vez, y no se reinicia. El stock es global y real, en un DataStore.

## 3. Packs iniciales / primera compra

- PocketGamer.biz cita un estudio de la Amazon Appstore (2015): a los 7 días, el 80 % de los jugadores no vuelve a abrir el juego. La mayoría de las compras dentro de la app se hicieron en las primeras 24 h tras instalar, y supusieron el 18 % de los ingresos. Recomiendan enseñar el pack cuando el jugador ya entiende el juego.
  Fuente: https://www.pocketgamer.biz/best-practices-starter-bundles/
- Deconstructor of Fun (2024): muchos estudios ponen el pack inicial **demasiado barato**, porque la primera compra fija la referencia de gasto futuro.
  Fuente: https://www.deconstructoroffun.com/blog/2024/4/8/free-to-play-starter-pack-pricing-when-conversion-is-king-we-may-price-too-low
- Alexandre Macmillan: enseñar el pack justo después del tutorial y dar **más contenido** al mismo precio en lugar de un descuento más profundo.
  Fuente: https://alexandremacmillan.com/2018/08/17/treat-every-game-as-if-it-were-an-ip-how-to-design-your-starter-pack-and-increase-your-day-0-conversion/
- designthegame: los descuentos muy grandes en el pack inicial dañan la conversión posterior, porque el resto de la tienda parece cara.
  Fuente: https://www.designthegame.com/learning/courses/course/achieving-successful-game-monetization/why-discount-starter-packs-dangerous
- **Genshin Impact**: bonificación de primera compra (doble de cristales por cada nivel de recarga), que se reinicia en ocasiones.
  Fuente: https://support.hoyoverse.com/hc/en-us/articles/50333903392153-How-does-the-First-Purchase-Bonus-work
  - **Aplicación**: el "Pack del Bosque" (1 vez) aparece desde la 2.ª sesión y tras 10 min jugados, con contenido variado (notas, un artículo y un boost) y el valor "por separado" calculado con precios reales.

## 4. Personalización (ofertas por contexto)

- GameRefinery: las ofertas por tiempo limitado y los bundles son casi universales entre los juegos que más facturan. Las ofertas dirigidas se ligan a hitos y a momentos de fallo.
  Fuentes: https://www.gamerefinery.com/best-practice-and-strategies-for-targeted-iap-offers-in-mobile-games/ · https://www.gamerefinery.com/how-to-build-your-next-iap-offer/
- **Candy Crush**: vende "Movimientos extra" justo al quedarse sin movimientos. Es el ejemplo clásico de monetizar el momento de fallo, y también hay alternativa con anuncios.
  Fuentes: https://www.gamedeveloper.com/design/candy-crush-saga-a-sweet-journey-into-monetization · https://candycrush.fandom.com/wiki/Extra_Moves
  - Estudio sobre los "casi aciertos" de Candy Crush, que aumentan la frustración y las ganas de seguir: https://pmc.ncbi.nlm.nih.gov/articles/PMC5445157/ . **Ojo**: aquí está el límite ético. En el diseño, la oferta tras fallar **nunca** aparece en la pantalla de derrota, solo en el lobby, y como mucho 1 vez por sesión.
- **Royal Match**: tienda con bundles curados, feed vertical, insignias, temporizadores, límites de compra y ofertas encadenadas y personalizadas.
  Fuentes: https://www.gamigion.com/game-shop-best-practices-royal-match-from-dream-games/ · https://www.gamigion.com/royal-match-quietly-updated-their-shop-ui-recently/ · https://balancy.co/blog/2023/03/13/how-to-set-up-liveops-in-match-3-games-case-royal-match/
  - **Aplicación**: `OfertasConfig.Reglas`, con la personalización escrita como datos:
    - `pack_inicial`;
    - `edicion_limitada`;
    - `le_faltan_notas` (intentó comprar algo y no le alcanzaba);
    - `tras_fallar` (3 fallos seguidos);
    - `por_defecto`.

## 5. Visibilidad sin abuso: ceguera de banner y movimiento

- NN/g: los usuarios ignoran lo que **parece anuncio** y las zonas típicas de anuncios, como la columna derecha. Pasa también en móvil.
  Fuente: https://www.nngroup.com/articles/banner-blindness-old-and-new-findings/
  - **Aplicación**: el panel usa el mismo lenguaje visual del HUD (no "parece anuncio") y tiene contenido útil (saldo "Tienes ♪ 13 267", artículos que ya son tuyos). Hay una sola zona con brillo.
- NN/g, duración de animaciones: la mayoría deben durar entre 100 y 500 ms. Lo que pasa de 500 ms se siente como espera, y para entradas conviene ease-out.
  Fuente: https://www.nngroup.com/articles/animation-duration/
  - **Aplicación**: entrada 0,28 s (Quint Out), insignia 0,24 s (Back Out), presión 0,08 s. El brillo (0,9 s) es la única excepción decorativa: se repite cada 7 s, como máximo 3 veces por apertura, y nunca con el panel colapsado. El halo respira solo 3 ciclos cuando hay oferta NUEVA. Si el sistema tiene "movimiento reducido", todo es instantáneo.
- PocketGamer.biz sobre tiendas que convierten: ofertas destacadas arriba, claridad de valor y frecuencia de renovación.
  Fuente: https://www.pocketgamer.biz/best-practices-for-in-game-shops-how-to-convert-players-into-spending/

## 6. Divulgación progresiva y frecuencia (cansancio de ofertas)

- La píldora colapsada (temporizador + contador + punto NUEVO) mantiene la oferta presente sin tapar el juego. Es la misma idea de "revelar al pedir" que sigue NN/g. Se apoya en lo anterior: menos ruido, más atención a lo importante.
- **Reglas de frecuencia** (en `OfertasConfig.Frecuencia`):
  - se abre sola como mucho 1 vez por sesión y solo si hay algo nuevo;
  - si el jugador la cierra, no se reabre sola en 15 min;
  - se colapsa sola a los 12 s de moverse por el mundo sin tocarla, y siempre al empezar un nivel;
  - nada de ofertas en los primeros 5 min de un jugador nuevo.
- Estos números son **puntos de partida**, no datos de la industria. Se ajustan con A/B (sección 9).

## 7. Prueba social

- No encontré fuentes sólidas y públicas sobre prueba social *dentro* de tiendas de juegos móviles con cifras verificables, así que no se citan números.
- **Recomendación prudente**: solo prueba social **real y agregada**, por ejemplo "Quedan 37 de 500", que es un dato de stock real. Nunca "Pepito acaba de comprar" inventado. Encaja con la regla de la FTC contra la escasez y la urgencia falsas.

## 8. Patrones oscuros a evitar y normas de Roblox

- **FTC vs Epic Games (Fortnite)**: acuerdo de 245 millones de dólares por patrones oscuros que provocaron cargos sin consentimiento expreso. Epic añadió confirmación (mantener para comprar), deshacer y reembolsos más fáciles.
  Fuentes: https://search.ftc.gov/system/files/ftc_gov/pdf/1923203epicgamesfinalconsent.pdf · https://www.epicgames.com/site/en-US/news/epic-ftc-settlement-and-moving-beyond-long-standing-industry-practices
- **Normas de la comunidad de Roblox**: prohíben el "contenido o metadatos engañosos, sensacionalistas, duplicados o de otro modo engañosos… usados para impulsar la descubribilidad, la **monetización** o la interacción".
  Fuente: https://about.roblox.com/community-standards
- **Roblox Support, "Promoting Items to Younger Audiences"**: las promociones deben ser aptas para todo público por defecto y PolicyService es obligatorio para lo que tenga restricciones (objetos aleatorios de pago, comercio, suscripciones…).
  - Evitar: "GET IT NOW", "LAST CHANCE, ACT NOW", "BUY BEFORE IT'S GONE!".
  - Usar en su lugar: "View Item", "See Price", "Open Shop".
  Fuente: https://en.help.roblox.com/hc/en-us/articles/47965190783892-Promoting-Items-to-Younger-Audiences
- **Objetos aleatorios de pago** (cajas): hay que publicar las probabilidades de todos los resultados (que sumen 100 %) y consultar `PolicyService:GetPolicyInfoForPlayerAsync().ArePaidRandomItemsRestricted`.
  Fuentes: https://create.roblox.com/docs/production/monetization/paid-random-items · https://create.roblox.com/docs/reference/engine/classes/PolicyService · https://devforum.roblox.com/t/clarifying-requirements-for-paid-random-items/4654622
  - **Decisión**: este panel **no vende nada aleatorio** (`C.Politicas.ofertasAleatorias = false`).
- **Lista de "no" del diseño**:
  - contadores que se reinician;
  - stock falso;
  - precio tachado inventado;
  - mensajes de presión;
  - ofertas en la pantalla de derrota;
  - abrir el diálogo de compra sin que el jugador toque;
  - esconder el precio real;
  - parpadeo infinito.

## 9. Roblox: implementación correcta

- **Productos de desarrollador o Game Pass**: los productos son consumibles y se pueden comprar varias veces (notas, boosts de 45 min). Los Game Pass son permanentes.
  Fuente: https://create.roblox.com/docs/production/monetization/developer-products
- **`ProcessReceipt`**:
  - entrega como mínimo una vez, puede ejecutarse a la vez en dos servidores y no reintenta por tiempo;
  - orden correcto: comprobar que el `PurchaseId` no está procesado, entregar, registrar el `PurchaseId`, guardar y devolver `PurchaseGranted`; si algo falla, `NotProcessedYet`;
  - **no** usar `PromptProductPurchaseFinished` para entregar.
  Fuentes: https://create.roblox.com/docs/reference/engine/classes/MarketplaceService · https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing
  - **Aplicación**: la entrega y el `PurchaseId` se escriben en el **mismo** `UpdateAsync` del perfil, así que la operación es atómica.
- **Precios dinámicos**: Roblox puede probar precios distintos (Price optimization / Managed pricing). Los precios se leen con `GetProductInfoAsync(id, Enum.InfoType.Product)`, porque `GetProductInfo` está obsoleto.
  Fuentes: https://create.roblox.com/docs/production/monetization/price-optimization · https://create.roblox.com/docs/production/monetization/managed-pricing · https://github.com/Roblox/creator-docs/blob/main/content/en-us/reference/engine/classes/MarketplaceService.yaml
- **Analytics**:
  - `LogEconomyEvent`: las compras con Robux van como transacción `IAP` y las compras con notas como `Shop`;
  - `LogFunnelStepEvent`: embudo recurrente con `funnelSessionId`;
  - hasta 3 campos personalizados (`Enum.AnalyticsCustomFieldKeys.CustomField01..03.Name`), con valores en texto;
  - solo desde el servidor y en juegos publicados.
  Fuentes: https://create.roblox.com/docs/production/analytics/economy-events · https://create.roblox.com/docs/production/analytics/funnel-events · https://create.roblox.com/docs/production/analytics/custom-fields · https://create.roblox.com/docs/reference/engine/classes/AnalyticsService
  - **Aplicación**:
    - embudo `Ofertas` con los pasos Visto → Abierto → ClicComprar → Prompt → Comprado;
    - CustomField01 = variante A/B, 02 = oferta, 03 = regla.

## 10. Qué medir (para decidir con datos, no con intuición)

| Métrica | Dónde | Pregunta |
|---|---|---|
| Visto → Abierto | Embudo | ¿El panel llama la atención sin molestar? |
| Abierto → ClicComprar | Embudo | ¿El héroe convence? (precio, arte, valor) |
| Prompt → Comprado | Embudo | ¿El precio real (que Roblox puede variar) convierte? |
| Fuente IAP de "Notas" | Economía | ¿Cuántas notas entran por compras y de qué oferta? |
| Sumidero Shop de "Notas" | Economía | ¿Qué artículos con notas se compran? |
| Variante A vs B | Campo 01 | ¿El brillo suma o distrae? (A con brillo, B sin) |

Duración sugerida del experimento: hasta tener volumen suficiente por variante. No cortar el experimento al primer día.
