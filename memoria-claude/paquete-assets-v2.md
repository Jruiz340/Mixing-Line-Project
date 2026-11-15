---
name: paquete-assets-v2
description: "El dueño manda paquetes de modelos/texturas/cielos (dl-assets-v2, 473 piezas) a guardar en assets/ y aplicar al juego; cómo subirlos sin que él importe a mano"
metadata:
  node_type: memory
  type: reference
  originSessionId: 69307b59-10f5-4dc6-b061-2ab750daffc1
  modified: 2026-11-13T04:30:48.208Z
---

- Dónde: `dancing-line/assets/dl-assets-v2/` (catálogo `ASSETS.md`, `asset_index.json`; la primera entrega en `fase1/`). Cabaña de donadores: `dancing-line/assets/leaderboard-cabana/`.
- El dueño irá mandando más partes ("progresivamente"): guardarlas ahí y aplicarlas cuando toque. Le gustaron la corona y el diamante v2 (ya en `Prefabs.corona`/`.diamante`, 12/11/2026).
- Subir sin que él haga nada: `open_cloud_invoke` POST `/assets/v1/assets` con el FBX (la carpeta `dancing-line\assets` está aprobada en el MCP; el 12/11 dio permiso total a las herramientas MCP), esperar la operación y `insert_asset`. Productos de desarrollador: POST `/developer-products/v2/universes/10766271409/developer-products` en multipart (hace falta mandar un `imageFile`).
- No sabe encontrar el panel Assistant de Studio: no pedirle ajustes ahí; probar primero.

Ver [[estilo-visual-mixing-line]] y [[niveles-profesionales-modelos]].

- **Tienda de cabaña (14/11/2026)**: paquete `dancing-line/assets/tienda-cabana/` (diseño del dueño para la UI de la tienda). Aplicado como "piezas 2D" en `SkinShop` (capa `cabin`); ids subidos en `ids_roblox.json`. Subir PNG: reducir a ≤1024 px, servidor local (HttpListener en el scratchpad) + `upload_image` del MCP (devuelve rbxassetid directo). Los modelos públicos de la Creator Store pueden traer scripts: mirar antes y quedarse solo con imágenes.
- **Otro Claude del dueño**: le delega tareas sin acceso al proyecto con un archivo de instrucciones (`TAREA_PARA_OTRO_CLAUDE.md`: 12 adornos `LineLook.DECOS` + fichas de lore de los 36 guardianes). Al volver, integrar y probar con Play.
