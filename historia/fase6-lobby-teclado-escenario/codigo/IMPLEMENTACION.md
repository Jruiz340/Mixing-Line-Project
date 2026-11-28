# Lobby 1 · Gran Teclado + Escenario (6 estados) + Calderón · guía de implementación

Fase 6, Lobby 1. Tres zonas 3D con el mismo pipeline que los minijuegos: generador Python → JSON (`modelo/`) → módulo Lua de Parts (`roblox/*Data.lua`) → renders de Blender (`previews/`). Probado solo en Luau puro (`test_lobby1.luau`, 871 comprobaciones) y en Blender; **no** en Roblox Studio.

## 1. Módulos y dónde van (todos en la misma carpeta, p. ej. `ReplicatedStorage.Lobby1`)

| Archivo | Qué es |
|---|---|
| `roblox/ZonaTecladoData.lua` | 928 Parts + 97 anclas del Gran Teclado (`Z.parts`, `Z.anclas`, `Z.TECLAS`, `Z.ARCO`, `Z.ACTOS`) |
| `roblox/ZonaEscenarioData.lua` | 1189 Parts + 77 anclas del Escenario (`Z.ESTADOS`, `Z.ESCENARIO`) |
| `roblox/CalderonData.lua` | 210 Parts + 6 anclas del Calderón (`Z.ESCALAS`, `Z.DIMENSIONES`) |
| `roblox/Lobby1Logica.lua` | lógica **pura** de estados (aspecto de una Part, progreso → estados, escala, composición). Sin APIs de Roblox |
| `roblox/ConstruirLobby1.lua` | construye los 3 Models y expone el cambio de estados |

Formato de Part (igual que los minijuegos): `name, shape (Block|Cylinder|Ball), size, center, rot (grados, CFrame.Angles = Rx·Ry·Rz), color, material, grupo` + opcionales `transparency, luz{tipo,color,brillo,rango,desde}, rol, oculto, n, act, id, hunde, desde, hasta, est`.
Marco local: +X derecha, +Y arriba, +Z hacia la plaza/butacas. Cylinder = eje X (como en el JSON).

## 2. Uso

```lua
local CL = require(ReplicatedStorage.Lobby1.ConstruirLobby1)
local lobby = CL.construir(marcoCFrame, workspace)          -- marco = frente del Escenario (origen), +Z mira a la platea
CL.aplicarProgreso(lobby, progreso, StoryData, oro)         -- oro = { [nivelId] = true } para teclas doradas (opcional)
```

`aplicarProgreso` es el **interruptor de estados**: teclas = capítulos hechos (`StoryData.completado(progreso, Z.TECLAS[n].nivel)`, su cuenta coincide con `StoryData.teclas`), estandartes = teclas de su acto, Escenario = `StoryData.ESCENARIO_ESTADO[StoryData.actosCompletos]`, Calderón = `StoryData.CALDERON_ESCALA[...]`. Devuelve `{teclas, teclasEncendidas, actos, actosCompletos, escenario, calderon}`.

Llamadas sueltas (eventos): 

| Llamada | Efecto |
|---|---|
| `CL.Teclado.estado(lobby, n, 0/1/2)` · `encender/dorar/apagar(lobby, n)` | tecla n: 0 gris con sello de cera y cinta roja · 1 encendida (marfil/ébano, aro y testigo con el color del golem, esquirlas del sello) · 2 dorada (sello y filo de oro). Recalcula el estandarte de su acto |
| `CL.Teclado.acto(lobby, a, completo)` | estandarte del acto a: gris / en su color |
| `CL.Teclado.presionar(lobby, n, abajo)` | hunde 0.45 studs la tecla y su pedestal; **devuelve** el Vector3 (mundo) que debe bajar el golem de esa tecla |
| `CL.Escenario.estado(lobby, 0..5)` | 0 gris y polvo · 1 telón · 2 luces · 3 butacas · 4 orquesta de animales · 5 completo (coro de 25 en gradas, guirnalda, rayos dorados). Cada estado también cambia colores/materiales (fieltro gris → madera, neón…) y enciende las luces de `luz.desde` |
| `CL.Escenario.trapos(lobby, true/false)` | los 24 trapos grises de los Mudos (Concertino del Alba). Cambiar de estado no los revela |
| `CL.Escenario.luz(lobby, "M1".."M31" / "F1".."F6", bool)` | lámpara individual de la marquesina / foco |
| `CL.Escenario.animar(lobby, reloj?)` | polvo flotante del estado gris (cliente); devuelve la conexión |
| `CL.Calderon.escala(lobby, k)` · `animarEscala(lobby, k, seg)` | escala sizes y centers alrededor de `Calderon_Centro`; k = 0 lo oculta |
| `CL.Calderon.silueta(lobby, bool)` · `gotas(lobby, bool)` | silueta dorada de Madama Batuta (8 Parts, Neon) y 14 gotas de fieltro. Son eventos: **no** los activa `aplicarProgreso` (con escala 0 el arco desaparece; el Gran Concertino debe hacer `escala(1)` + `silueta(true)` si quiere la silueta) |
| `CL.ancla(lobby, nombre)` · `CL.anclas(lobby)` | Attachment de cualquier zona (en la Part `Anclas` de cada Model) |

## 3. Composición

`Lobby1Logica.COMPOSICION`: el Escenario va en el origen del marco; el arco del Teclado se gira 180° con `Centro_Arco` (0,0,60 local) sobre el frente del Escenario (z = 0): las teclas rodean la platea (radio 60) y los golems miran al escenario. El Calderón va 42 studs arriba y 85 al fondo, mirando a la plaza. `CL.construir(marco, padre, {teclado=, escenario=, calderon=})` permite poner cada zona a mano.

Para el Calderón a escala 1.0 el ancho es 140 studs; llega a verse desde la plaza por encima del proscenio.

## 4. Anclas (180 en total)

- **Teclado (97)**: `Golem_<clave>` ×25 (donde se para cada golem, mira al centro del arco) · `Nota_01..25` (VFX de nota) · `Fila_<n>_<clave>` ×25 (línea «Los veinticinco») · `Artesano_1..6` · `Estandarte_Acto1..5` · `Camara_PG_Teclado`, `Camara_Picado_Teclado`, `Camara_PP_Tecla_1`, `Camara_Dolly_Ini/Fin`, `Camara_Contra_Teclado`, `Camara_Plaza_Niebla` · `VFX_Niebla_Centro`, `VFX_Confeti_L/R` · `Centro_Arco`.
- **Escenario (77)**: `PuntoNPC_Concha`, `PuntoNPC_Batuta`, `PuntoNPC_Lucero_Entrada/Escenario/Centro`, `PuntoNPC_Sordina_Butaca/Lejos`, `PuntoNPC_Cantera_Trampilla`, `Trampilla_Foso` · `Camara_PG_Escenario`, `Camara_Picado_Concha`, `Camara_PM_Concha`, `Camara_PP_Libreto`, `Camara_Picado_Trampilla`, `Camara_PM_Cantera`, `Camara_Contra_Sordina`, `Camara_PM_Lucero`, `Camara_Lateral`, `Camara_Plaza_Niebla` · `VFX_Polvo_Centro`, `VFX_Telon`, `VFX_Luces_Centro`, `VFX_Confeti_L/R` · `Orquesta_1..8`, `Publico_Animal_1..8`, `Golem_Fila_<clave>` ×25 (3 filas por altura del golem; estado 5), `Artesano_1..6`, `Mudos_Trapo_1..6`.
- **Calderón (6)**: `Calderon_Centro`, `Calderon_Punto`, `Batuta_Silueta`, `Camara_Contra_Calderon`, `Camara_PG_Cielo`, `Gotas_Origen`.

Anclas con `mira` son Attachments con `CFrame.lookAt`; las cámaras llevan atributo `FOV`.

## 5. Lo que NO está aquí
- Los **25 golems** y **Doña Concha** son modelos aparte (`Golem.crear`, `ConstruirAnimal`) que se colocan en las anclas; los previews los muestran congelados.
- Foso, Libreto y Mirador son Fase 7 (solo tienen anclas de cámara/punto: `Trampilla_Foso`, `Camara_PP_Libreto`…).
- Props y VFX (niebla, confeti, telón que se abre, rayos) son anclas + grupos ocultos que enciende el código.
- Las colisiones: solo suelo, escenario, podio, plaza y caja grandes; el resto decorativo (barato en móvil).

## 6. Regenerar
`python3 _gen/teclado.py && python3 _gen/escenario.py && python3 _gen/calderon.py` (escriben `modelo/*.json` y `roblox/*Data.lua`) · `python3 _gen/armar_test.py && luau test_lobby1.luau` · renders: `_gen/prev_teclado.py`, `prev_escenario.py`, `prev_calderon.py`, `prev_comp.py` (Blender 4.2) y `_gen/previews.py` para los JPG de móvil.
