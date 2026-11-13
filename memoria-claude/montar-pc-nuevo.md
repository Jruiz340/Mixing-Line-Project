---
name: montar-pc-nuevo
description: "Receta probada para montar Mixing Line en un PC nuevo (laptop USUARIO, 13/11/2026): memoria, Aftman/Rojo/Lune, Git, MCP de Studio"
metadata:
  node_type: memory
  type: project
  originSessionId: 6e93da45-1d33-4007-a2ba-3d0f50018c8d
  modified: 2026-11-13T21:13:42.632Z
---

El 13/11/2026 el dueño pasó a una laptop nueva (usuario de Windows `USUARIO`, antes `namen`). Lo que hizo falta, en orden:

1. **Memoria**: la carpeta de memoria de Claude estaba vacía; se copiaron los .md de `memoria-claude/` (raíz del repo). Al acabar cada sesión, copiar la memoria de vuelta a `memoria-claude/` y hacer commit, para que viaje con git.
2. **Rojo y Lune**: VS Code no conseguía bajar Rojo. Aftman ya estaba instalado (`C:\Users\USUARIO\.aftman\bin`, en el PATH). `aftman install --no-trust-check` en la raíz y en `dancing-line/` bajó Rojo 7.7.0 y Lune 0.10.3. Tras eso, reiniciar VS Code para que su extensión de Rojo lo encuentre.
3. **Git no venía instalado**: `winget install --id Git.Git -e --silent` (2.56). En la sesión que lo instala hay que añadir `C:\Program Files\Git\cmd` al PATH a mano. Identidad puesta SOLO en el repo (`git config user.name/user.email`, la misma de los commits anteriores, Jruiz340). `git fetch` pide iniciar sesión en GitHub: la primera vez el dueño tiene que hacerlo él (ventana del Git Credential Manager).
4. **MCP de Studio**: Studio trae su propio MCP (`%LOCALAPPDATA%\Roblox\mcp.bat` → `StudioMCP.exe`). El dueño lo conectó él mismo con el comando que funciona:
   `claude mcp add --transport stdio Roblox_Studio -- "cmd.exe" "/c" "cd /d %LOCALAPPDATA%\Roblox && .\mcp.bat"`
   y el mismo comando quedó en `.mcp.json` de la raíz (viaja con git). Solo aparece en una conversación NUEVA de Claude, con Studio abierto; la conversación donde se añade no lo ve.
5. **Comprobado**: `lune run tools/test` 355/355 (los avisos "prefab no encontrado" son normales en Lune: los Prefabs viven solo en el place), `lune run tools/compile` 245 archivos, `rojo build` bien.
6. El plugin de Rojo de Studio no está en `%LOCALAPPDATA%\Roblox\Plugins` (vacío): es el de la Creator Store. Debe ser 7.7.x para hablar con `rojo serve` 7.7.0. El dueño lo conectó el 13/11/2026.

7. **Primer Play por el MCP (13/11/2026)**: funciona (`start_stop_play`, `user_mouse_input` para pulsar ENTRAR en ~(820,532) de la captura, `screen_capture`, `get_console_output`). Las capturas salen a 1641x615 y la ventana de juego real mide 1094x410 (escala 1,5); baja como un móvil apaisado, así que sirve para ver fallos de pantalla pequeña. Prefabs comprobados: 22 (17 del desierto, corona/diamante v2 y v1, Silla). Rojo sincroniza al momento (Config idéntico a git). Con Rojo 7.7 en esta laptop, `tools/edit/patch.luau` funcionó; Write/Edit en `src` aún sin probar.

**Why:** el dueño pidió dejar memoria de cada paso "por si un día me vuelvo a cambiar de PC".
**How to apply:** en un PC nuevo, seguir estos pasos tal cual; ver también CLAUDE.md "LAPTOP NUEVA". Pendiente tras montar: comprobar con el MCP que `ReplicatedStorage.Prefabs` está en el place. Relacionado: [[paquete-assets-v2]].
