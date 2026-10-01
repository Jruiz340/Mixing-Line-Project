# Notas para Claude (traspaso, 01/10/2026)

Juego de Roblox **Mixing Line** (antes "Dancing Line"): un juego de ritmo
donde una línea avanza sola y giras al golpe de la música. El código vive
en `dancing-line/` (Rojo + Luau). El dueño habla español: responde en
español sencillo, sin tecnicismos innecesarios. Prueba en Roblox Studio
en su PC; esta sesión en la nube **no podía abrir Studio**, así que todo lo
de abajo está verificado con pruebas automáticas, compilación y análisis
estático, pero **nada se ha visto aún en Studio**. Lo primero al retomar:
pedirle que pruebe y arreglar lo que vea.

## Dónde está todo

- `dancing-line/README.md` es el documento vivo: el plan por fases, cada
  decisión y cada cosa hecha (con fecha). **Léelo antes de tocar nada** y
  sigue la disciplina: cada cambio se documenta ahí en el mismo commit.
  Secciones clave: "Fase E — El Editor", "Fase V — Imagen y plaza",
  "El lobby", "La interfaz del editor", "Estado actual".
- `dancing-line/src/ReplicatedStorage/DancingLine/`: módulos compartidos
  (World = el juez, Stage = escenario animado, LevelData = formato y
  frontera de datos, Lobby, Skins, Theme, Config, PathBuilder...).
- `dancing-line/src/StarterPlayer/StarterPlayerScripts/`: `LineClient`
  (el juego; ojo, roza el límite de 200 locales: agrega en tablas como
  `home`, `hud`, `results`, `lobbyUI`), `SkinShop`, `EditorHome`, `UI`, y
  `Editor/` (un módulo por herramienta; `init.luau` los lista y los ata).
- `dancing-line/src/ServerScriptService/`: servicios (Progress = progreso,
  notas y validación de corridas; Editor/EditorStore = niveles del editor;
  Lobby; Community) y `Tests/*.spec.luau`.
- `dancing-line/src/ReplicatedFirst/Loading.client.luau`: pantalla de carga.

## Cómo comprobar (sin Studio)

Desde `dancing-line/`, con `rojo` y `lune` (0.10.x) instalados:

    lune run tools/test                     # todas las pruebas (182)
    rojo sourcemap default.project.json -o sourcemap.json
    luau-lsp analyze --platform roblox --definitions=@roblox=<rbx.d.luau> --sourcemap sourcemap.json src plugin

En Studio, con `Config.runTests = true`, RunTests imprime `[Pruebas] N/N bien`.
Rarezas de Lune (ya resueltas en `tools/test.luau`): no se puede leer
`part.Position` (usa `part.CFrame.Position` en el código del juego), una
misma instancia puede llegar como dos valores distintos (no la uses de
clave de tabla en pruebas; hay un `stableIdentity()` que salta esas
pruebas), `Random` no da los mismos números que Roblox.

## Decisiones del dueño (no las cambies sin preguntar)

- Por ahora **un solo nivel**: el Tutorial (`Levels/Tutorial.luau`). Los
  demás los hará él con el editor. Level01/02 están apartados en
  `assets/old-levels/`.
- Checkpoints: al morir puedes **Continuar** desde el último (caja con
  corazón o corona) pero empiezas con 0 diamantes y 0 coronas; llegar al
  final cuenta como completado.
- Monedas = **notas**. Líneas (skins) con notas o por logro; "Tu avatar
  corriendo" será de Robux (aún "pronto", no se vende).
- Modo oscuro: menús oscuros y lobby de noche; los niveles mantienen sus
  colores.
- La plaza es un archipiélago con salas (sin portales); botón Jugar
  siempre visible.
- El editor: primero solo para el dueño (`Config.editors`), luego para
  todos (`Config.editorOpen`, con topes de `EditorAccess`). Debe funcionar
  en PC, móvil, tableta y consola. Las ramas/caminos aleatorios están
  descartados. Referencia de interfaz: Geometry Dash.
- No publicar nada todavía.

## Qué se hizo en la nube (resumen; el detalle está en el README)

E0–E5 del editor (historial, ritmo, construir, animar, cámara/cielo,
partículas, sonidos, grupos/canales, diamantes/coronas/checkpoints,
verificar antes de oficial), pantalla de carga, modo oscuro, plaza grande,
líneas/tienda/notas, tutorial, y en el editor: guía paso a paso (botón
Guía), descripciones al pasar el ratón, arrastrar giros, copiar/pegar
estado, marcador Texto, probar lento, **probar dentro del editor** (P),
resaltado bajo el ratón, vista del jugador (V), marcas de golpe (K),
posiciones de cámara (Ctrl+1..4), **detectar golpes** de la canción, y
comodidad de cámara (tiempo real, zoom al ratón, F encuadra, seguir línea).
Al final: diseños por partes (línea con patrones + estela de partículas +
adorno de cabeza), un sistema de 12 **logros** con premios (notas y
diseños que no se compran), el **cofre diario con racha** y el **desafío
diario** (`Daily.luau`, remotos `ClaimChest` y `GetDaily`).
Lo último: **calibrar ritmo** en Perfil (`Calibrate.luau`, guarda
`_settings.offset`, `LineClient.turn()` lo resta), **estatuas del Salón de
la fama** (OrderedDataStore `MixingLine_Fame_v1` con
`Achievements.fame`; `ProgressService.save` escribe, `LobbyService` pone
los 3 primeros avatares en `Podium1..3` cada 5 min, carpeta
`Lobby.FameStatues`) y botón **Bailar** en la plaza (`lobbyUI.dance`,
3 bailes de Roblox, caminar lo para) y **compartir niveles por código**
(`ShareCode.luau`, remotos `EditorShare`/`EditorImport`, DataStore
`MixingLine_Shared_v1`; botón "Código" en cada nivel y "Abrir código" en
la pestaña Editor; quien lo abre recibe una copia propia). Después:
**tabla del desafío diario** (OrderedDataStore `MixingLine_Daily_v1` con
el día de ámbito, `Daily.score`, top 5 en el panel del desafío),
**estadísticas en Perfil** (`home.renderNumbers`, pide `GetProgress` al
abrir) y en la plaza **X del mando = Jugar, Y o tecla B = Bailar**.

**Lista de lo que hay que probar en Studio: `PRUEBAS_STUDIO.md`** (en la
raíz). Pídele al dueño que la recorra y empieza por lo que falle.

## Pendiente (en orden de valor)

1. **Que el dueño lo pruebe en Studio** y arreglar lo que salga (sobre
   todo: la guía marca bien los botones, probar dentro del editor, la
   plaza nueva, la tienda, la pantalla de carga).
2. Mando de consola en el editor y en la tienda/plaza.
3. E6: portada del nivel, importar/exportar,
   altura y velocidad por tramo, teletransporte; retirar `LevelEditor`
   (el editor viejo de toques) cuando el 3D publique en la comunidad.
4. Mando de consola dentro de la tienda y del editor (en la plaza ya hay
   X/Y).
5. "Tu avatar corriendo" con Robux (DeveloperProduct/GamePass).
6. Filtrado de texto: ya se filtran los textos de jugadores al guardar
   (`EditorService.filterTexts`); revisar nombres de nivel cuando se abra
   a todos.
