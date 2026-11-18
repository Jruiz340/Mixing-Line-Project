---
name: paquete-ui-juego
description: "Paquete de UI del dueño (assets/ui-juego): piezas subidas, UISkin, qué pantallas ya lo usan y qué falta"
metadata:
  node_type: memory
  type: project
  originSessionId: 60707f8a-b895-4073-b59b-2a6afbf1c4dd
  modified: 2026-11-15T05:33:59.913Z
---

El 14/11/2026 el dueño mandó el zip `ui-juego` (sistema de diseño + piezas + iconos + maquetas por pantalla) "para mejorar algunas que tenemos. Adaptarlas lo mejor posible". Copiado en `dancing-line/assets/ui-juego/`, ids en `ids_roblox.json` (109).

Hecho (15/11, visto con Play): `UISkin.luau` (cliente) + menú (`MenuArt`), Niveles (`LevelSelect`), Perfil, Récords. Reglas del paquete: un solo botón primario dorado por pantalla, filete dorado solo en `panel_principal`, HUD translúcido sin madera.

Falta: Comunidad/Editor con filas/tarjetas/interruptores del paquete, HUD del lobby (`hud_panel`), iconos del paquete en las cifras del Perfil.

**Why:** el dueño quiere un aspecto profesional y coherente en todo ([[estilo-visual-mixing-line]]).
**How to apply:** al tocar cualquier menú, vestirlo con `UISkin` (skinTile/frame/image) en vez de pastillas pastel.

También el 15/11: la bienvenida ya no muestra el nombre gigante (el dueño: "no agrega nada"); ahora luz de oro suave + zigzag corto.

15/11: también se quitaron los amigos que paseaban por el parque (`Config.friendNPCs = false`). La cueva/puerta de la roca se queda; el dueño quiere mejorar su estilo MÁS ADELANTE ("pero después").

15/11: el dueño dijo publicar lo de los amigos "para la próxima publicación" (no ahora). La lista completa de pendientes está en `PENDIENTES.md` (raíz).

15/11 (tarde): respuestas del dueño: prólogo APROBADO; productos de Robux aprobados (Fast Pass 149/449, corazones 19/79) — falta que apruebe la carpeta `dancing-line/assets/productos` para subir sus imágenes por Open Cloud (el create pide multipart con imagen); trabajar POR TANDAS (bloque → Play → capturas → siguiente, sin esperar). Segunda tanda hecha: Comunidad, Editor, Perfil, HUD del lobby. Quedan: Premium, logros, Ofertas, puesto de corazones.

15/11 (noche): APROBADOS por el dueño el campamento herido, el menú, la bienvenida y la tienda de cabaña; pero en la tienda le molestan los FONDOS NEGROS detrás de las fotos. "No más accesorios para la línea". Siguiente fase: el LOBBY (vaca, cueva, zonas); los niveles, lo último de todo.

15/11 (cierre): montados la Premium v3 (`PremiumShopV3`) y el HUD v3 (`HudV3`) con datos reales (lo de ejemplo que no existe queda de escaparate "Pronto", el dueño lo pidió). Publicado versión 769. FALTAN los menús v3 (siguiente sesión). El dueño considera que Grok hace el mejor arte: `ENCARGO_GROK_UI.md` (raíz) lista lo que flojea y los encargos; cuando entregue, montar igual que la v3 (Kit3 + config, conectado a lo real).

16/11/2026: paquetes v4 de Grok integrados en `DancingLine/KitV4` (resultados/pausa, celebraciones, diario, carga, animales, minijuegos, diálogos vestidos, iconos); capa `PantallasV4`. Sin ver con Play (Rojo estaba desconectado). Falta: barra en juego de minijuegos, Pesca v4, iconos viejos → v4. Ojo: en `patch.luau` cada bloque `<<<` lleva su propia línea `@@@ ruta`.
