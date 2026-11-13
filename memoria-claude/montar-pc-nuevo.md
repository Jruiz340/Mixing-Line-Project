---
name: montar-pc-nuevo
description: "Receta probada para montar Mixing Line en un PC nuevo (laptop USUARIO, 13/11/2026): memoria, Aftman/Rojo/Lune, Git, MCP de Studio"
metadata:
  node_type: memory
  type: project
  originSessionId: 6e93da45-1d33-4007-a2ba-3d0f50018c8d
  modified: 2026-11-13T21:01:01.006Z
---

El 13/11/2026 el dueño pasó a una laptop nueva (usuario de Windows `USUARIO`, antes `namen`). Lo que hizo falta, en orden:

1. **Memoria**: la carpeta de memoria de Claude estaba vacía; se copiaron los .md de `memoria-claude/` (raíz del repo). Al acabar cada sesión, copiar la memoria de vuelta a `memoria-claude/` y hacer commit, para que viaje con git.
2. **Rojo y Lune**: VS Code no conseguía bajar Rojo. Aftman ya estaba instalado (`C:\Users\USUARIO\.aftman\bin`, en el PATH). `aftman install --no-trust-check` en la raíz y en `dancing-line/` bajó Rojo 7.7.0 y Lune 0.10.3. Tras eso, reiniciar VS Code para que su extensión de Rojo lo encuentre.
3. **Git no venía instalado**: `winget install --id Git.Git -e --silent` (2.56). En la sesión que lo instala hay que añadir `C:\Program Files\Git\cmd` al PATH a mano. Identidad puesta SOLO en el repo (`git config user.name/user.email`, la misma de los commits anteriores, Jruiz340). `git fetch` pide iniciar sesión en GitHub: la primera vez el dueño tiene que hacerlo él (ventana del Git Credential Manager).
4. **MCP de Studio**: Studio trae su propio MCP (`%LOCALAPPDATA%\Roblox\mcp.bat` → `StudioMCP.exe`). No estaba conectado a Claude; se creó `.mcp.json` en la raíz con `${LOCALAPPDATA}\Roblox\mcp.bat --stdio` (portable). Se activa al abrir una sesión NUEVA de Claude y aprobar el servidor; Studio tiene que estar abierto.
5. **Comprobado**: `lune run tools/test` 355/355 (los avisos "prefab no encontrado" son normales en Lune: los Prefabs viven solo en el place), `lune run tools/compile` 245 archivos, `rojo build` bien.
6. El plugin de Rojo de Studio no está en `%LOCALAPPDATA%\Roblox\Plugins` (vacío): será el de la Creator Store. Debe ser 7.7.x para hablar con `rojo serve` 7.7.0.

**Why:** el dueño pidió dejar memoria de cada paso "por si un día me vuelvo a cambiar de PC".
**How to apply:** en un PC nuevo, seguir estos pasos tal cual; ver también CLAUDE.md "LAPTOP NUEVA". Pendiente tras montar: comprobar con el MCP que `ReplicatedStorage.Prefabs` está en el place. Relacionado: [[paquete-assets-v2]].
