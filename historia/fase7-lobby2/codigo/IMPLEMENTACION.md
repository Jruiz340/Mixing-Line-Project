# Lobby 2 · Muelle de la Capitana + Mirador del Calderón + el Foso + la Cámara del Eco · guía de implementación

Fase 7, Lobby 2. Cuatro zonas 3D con el mismo pipeline que el Lobby 1 y los minijuegos: generador Python → JSON (`modelo/`) → módulo Lua de Parts (`roblox/*Data.lua`) → renders de Blender (`previews/`). Probado solo en Luau puro (`test_lobby2.luau`) y en Blender; **no** en Roblox Studio.

Totales: **2486 partes · 122 anclas** (Muelle 438/26 · Mirador 321/28 · Foso 618/32 · Cámara del Eco 1109/36).

## 1. Módulos y dónde van (misma carpeta, p. ej. `ReplicatedStorage.Lobby2`)

| Archivo | Qué es |
|---|---|
| `roblox/ZonaMuelleData.lua` | 438 Parts + 26 anclas (`Z.BOYAS`, `Z.ABRE`, `Z.ZARPA`) |
| `roblox/ZonaMiradorData.lua` | 321 Parts + 28 anclas (`Z.VIENTOS`, `Z.ABRE`, `Z.ESCALAS`, `Z.TELESCOPIO`) |
| `roblox/ZonaFosoData.lua` | 618 Parts + 32 anclas (`Z.FAROLES`, `Z.ABRE`, `Z.PUERTA`, `Z.TECHO`) |
| `roblox/ZonaCamaraEcoData.lua` | 1109 Parts + 36 anclas (`Z.ATRILES`, `Z.ABRE`, `Z.CAMPANA`, `Z.MURALES`) |
| `roblox/Lobby2Logica.lua` | lógica **pura** de estados (aspecto de una Part, progreso → estados, composición). Sin APIs de Roblox |
| `roblox/ConstruirLobby2.lua` | construye los 4 Models y expone el cambio de estados y las animaciones |

Formato de Part (igual que Lobby 1) + campos nuevos del Lobby 2: `lista` + `n` (la Part pertenece al item n de una lista: `boyas`, `vientos`, `faroles`, `paginas`; su `est` tiene 2 entradas: 0 apagado, 1 encendido), `flag` / `sinflag` (`plano` o `finalb`: solo con / solo sin la bandera), `siempre` (visible aunque la zona esté cerrada), `mueve` (grupo móvil: `barca`, `puerta`), `rol` (`anillo`, `timon`, `veleta`, `manga`, `telescopio`, `campana`, `pauta`, `tapon`).
Marco local de cada zona: +X derecha, +Y arriba, +Z hacia la plaza (Muelle, Mirador) / hacia la escalera (Foso) / hacia la entrada (Cámara). Cylinder = eje X (como en el JSON).

## 2. Los estados y su ligadura con StoryData

El **estado global** es `StoryData.actosCompletos(progreso)` (0..5); cada Part `est` da color/material/transparencia por estado (índice 1 = estado 0, el último se repite) y `desde`/`hasta` limitan en qué estados existe. Una zona se **abre** con `StoryData.desbloqueados(progreso)[Z.ABRE]` (`DESBLOQUEOS` de StoryData, condición **dura**: cerrada, solo se ve lo `siempre`).

| Zona | Se abre con (`DESBLOQUEOS`) | Estados |
|---|---|---|
| Muelle (`zona_muelle`) | `concertino_mediodia` → estado ≥ 2 | 2 amanecer-día · 3 atardecer (naranja) · 4 noche (azul) · 5 aurora (verde). Lista **boyas** n = 1..5 = los 5 capítulos del Acto III (farolillo apagado/encendido con luz). `Muelle.afinar` = anillos del Diapasón. `Muelle.zarpar(u)` desplaza La Corchea 70 studs |
| Mirador (`zona_mirador`) | `concertino_mediodia` → estado ≥ 2 | **siempre** (aun cerrado): Torre, antena del Primer Pulso, cartel de la Página 1 (desde el 1) y plataforma gris (hasta el 1). 2: mirador de tablas con balaustrada, rosa de los vientos y telescopio · 4: llega Barlovento (veleta, manga, farolito, mesa) · 5: lámpara del Faro encendida. Lista **vientos** n = 1..5 = los 5 capítulos del Acto V (banderola gris → de color). `Z.ESCALAS` = `CALDERON_ESCALA` |
| Foso (`zona_foso`) | `concertino_atardecer` → estado ≥ 3 | 3 techo de fieltro con pliegues · 4 (`concertino_foso`, escena C16) el fieltro se derrite → bóveda de costillas y estrellas, hilo de luz en el suelo · 5 piedra cálida. Lista **faroles** n = 1..15 (juegos ganados una vez, Página 4). `flag plano` → puerta secreta + pasillo + plano en el atril; `Foso.puerta(u)` sube la hoja 8.8 studs |
| Cámara del Eco (`zona_camara_eco`) | página `plano` (**no** el estado) | Lista **paginas** n = 1..10 (atril con la Página). `flag finalb` (`StoryData.finalB`: `la_ultima_nota` + las 10 Páginas) → mural 7, campana dorada con badajo, auras de los murales, estrellas, atril del director. Sin Final B: mural 7 cubierto y campana de fieltro |

**Contrato de progreso nuevo (único):** `progreso._story.faroles` = `{ [n] = true }` (n = 1..15) **o** un número N (los N primeros). Lo escribe el minijuego de cada farol; `StoryData.paginas` ya lee `_story.pages` y `plano` es `pages.plano`. `Lobby2Logica.faroles(progreso)` lo normaliza (satura en 15).

**Discrepancia de la biblia:** el texto del Muelle habla de «inicio del Acto III», pero `StoryData.DESBLOQUEOS` dice `concertino_mediodia` (fin del Acto II, estado 2) para Muelle y Mirador. Se usa la tabla (autoritativa). Las boyas son capítulos del Acto III, así que el Muelle abre ya con estado 2 y sus boyas se encienden durante el Acto III.

## 3. Uso

```lua
local CL = require(ReplicatedStorage.Lobby2.ConstruirLobby2)
local lobby = CL.construir(marcoDelLobby1, workspace)      -- marco = el del Lobby 1 (frente del Escenario en el origen, +Z a la plaza)
local est = CL.aplicarProgreso(lobby, progreso, StoryData)  -- abre zonas, estado global, boyas, vientos, faroles, páginas, plano y Final B
```

`aplicarProgreso` devuelve `{estado, abiertas, items = {boyas, vientos, faroles, paginas}, flags = {plano, finalb}, nFaroles, nPaginas, calderon}`. Llamadas sueltas:

| Llamada | Efecto |
|---|---|
| `CL.abrir(lobby, "muelle"|"mirador"|"foso"|"eco", bool)` | abre/cierra una zona a mano |
| `CL.Muelle.estado(lobby, s)` · `boya(lobby, n, bool)` · `afinar(lobby, bool)` | estado global del Muelle · farolillo n · anillos del Diapasón |
| `CL.Muelle.zarpar(lobby, u)` · `animarZarpa(lobby, seg)` | La Corchea (grupo `barca`) se desplaza `Z.ZARPA.dz` = -70 studs en Z local; devuelve la conexión |
| `CL.Mirador.estado(lobby, s)` · `banderola(lobby, n, bool)` | estado global · banderola n del Acto V |
| `CL.Mirador.viento(lobby, yawVeleta, yawManga?)` | gira veleta y manga alrededor de `Veleta` / `Manga_Origen` (grados, eje Y) |
| `CL.Foso.estado(lobby, s)` · `farol(lobby, n, bool)` · `plano(lobby, bool)` | estado global · farol n · aparece la puerta secreta (Página 4) |
| `CL.Foso.puerta(lobby, u)` · `animarPuerta(lobby, abrir?)` | hoja y pautas suben `Z.PUERTA.dy` · animación de `Z.PUERTA.dur` s |
| `CL.Eco.estado(lobby, s)` · `pagina(lobby, n, bool)` · `finalB(lobby, bool)` | estado · atril n · Final B |
| `CL.Eco.campana(lobby, ang)` · `anillos(lobby, bool)` | balanceo de la campana alrededor de X (grados) · anillos del eco (VFX) |
| `CL.ancla(lobby, nombre)` · `CL.anclas(lobby)` | Attachment de cualquier zona (en la Part `Anclas` de cada Model) |

`aplicarProgreso` quita el `tapon` del pasillo del Foso cuando la Cámara del Eco está abierta y deja la puerta abierta si hay `plano` (`Foso.puerta(1)`); si quieres la animación, llama `animarPuerta` en el momento de la escena y no uses `aplicarProgreso` para esa transición.

## 4. Composición (propuesta, `Lobby2Logica.COMPOSICION`, marco del Lobby 1)

- **Foso**: su `Trampilla_Foso_Base` coincide con la `Trampilla_Foso` del Escenario (Lobby 1: -11, 2.74, -9.5); sin giro, la galería corre bajo el Escenario hacia el fondo (suelo a y = -14.16).
- **Cámara del Eco**: su umbral (`Eco_Entrada`) encaja en `Pasillo_Eco_Fin` del Foso (z local -41.3); se compone con el marco del Foso.
- **Mirador**: Torre en (150, 35.6, 40) con yaw 50.2° para que el -Z local mire al Calderón (0, 42, -85). El telescopio tiene cabeceo fijo (21° hacia arriba); no está calculado con la altura real del Calderón.
- **Muelle**: orilla en (-170, 0, 70), yaw 90 (el +Z local mira a +X, a la plaza; el lago corre hacia -X).
- Las posiciones del **Muelle y del Mirador son una propuesta**: hay que validarlas con el mapa del parque. `CL.construir(marco, padre, {muelle=, mirador=, foso=, camaraEco=})` permite poner cada zona a mano. Ver `previews/24_composicion_plano.jpg`.

## 5. Anclas (122 en total; hay 3 nombres repetidos entre Muelle y Mirador: `PuntoNPC_Lucero_Llegada`, `VFX_Confeti_L/R`; `CL.anclas` devuelve 119 únicas)

- **Muelle (26)**: `PuntoNPC_Diapason`, `PuntoNPC_Diapason_Proa`, `PuntoNPC_Lucero_Llegada`, `Punto_Barca_Pasajeros`, `Barca_Amarre`, `Barca_Zarpa_Fin`, `Diapason_Monumental`, `Golem_manglar_Orilla`, `Boya_1..5`, `Camara_PG_Muelle`, `Camara_Picado_Muelle`, `Camara_PM_Diapason`, `Camara_Proa`, `Camara_Zarpa_Ini`, `Camara_Zarpa_Fin`, `Camara_Contra_Muelle`, `VFX_Anillos_Diapason`, `VFX_Espuma_Proa`, `VFX_Estela_Barca`, `VFX_Niebla_Lago`, `VFX_Confeti_L`, `VFX_Confeti_R`
- **Mirador (28)**: `Punto_Subida`, `PuntoNPC_Lucero_Llegada`, `PuntoNPC_Barlovento`, `PuntoNPC_Barlovento_Banco`, `Telescopio_Ojo`, `Mira_Calderon`, `Veleta`, `Manga_Origen`, `Antena_Punta`, `Cartel_Pagina_1`, `Faro_Lampara`, `Banderola_1..5`, `Camara_PG_Mirador`, `Camara_Picado_Torre`, `Camara_PM_Barlovento`, `Camara_POV_Telescopio`, `Camara_Contra_Mirador`, `Camara_Cartel`, `Camara_Dolly_Ini`, `Camara_Dolly_Fin`, `VFX_Viento_Origen`, `VFX_Pulso_Antena`, `VFX_Confeti_L`, `VFX_Confeti_R`
- **Foso (32)**: `Farol_1..15`, `Trampilla_Foso_Base`, `Escalera_Inicio`, `Escalera_Fin`, `PuntoNPC_Cantera`, `PuntoNPC_Tictac`, `Plano_Marco`, `Puerta_Eco`, `Pasillo_Eco_Fin`, `Camara_PG_Galeria`, `Camara_Escalera`, `Camara_PM_Cantera`, `Camara_Puerta`, `Camara_Picado_Galeria`, `Camara_Techo`, `VFX_Polvo_Foso`, `VFX_Gotera`, `VFX_Puerta_Polvo`
- **Cámara del Eco (36)**: `Atril_1..10`, `Eco_Entrada`, `PuntoNPC_Concha_Eco`, `PuntoNPC_Lucero_Eco`, `Eco_Campana`, `Eco_Estrado`, `Eco_Mural_1..7`, `Camara_PG_Eco`, `Camara_Picado_Eco`, `Camara_Mural_1..7`, `Camara_Contra_Campana`, `Camara_Atriles`, `VFX_Eco_Anillos`, `VFX_Polvo_Eco`, `VFX_Silencio_Final`

Anclas con `mira` son Attachments con `CFrame.lookAt`; las cámaras llevan atributo `FOV`.

## 6. Grupos (carpetas) por zona
- **muelle**: Orilla 56, Lago 10, Muelle 113, Diapason 12, Farolillos 25, Barca 200, Cabana 22
- **mirador**: Torre 105, Plataforma 39, Balaustrada 68, Telescopio 8, Bancos 8, Escala 6, Antena 14, Veleta 11, Manga 7, Barlovento 19, Banderolas 30, Faro 6
- **foso**: Casco 16, Suelo 51, TechoFieltro 35, Boveda 60, Nichos 90, Juegos 189, Faroles 60, Escalera 52, Tictac 32, Plano 7, PuertaSecreta 17, Pasillo 9
- **camara_eco**: Casco 11, Cunas 240, Murales 508, Mural7 209, Atriles 90, Estrado 2, Campana 8, Eco 2, Mobiliario 6, Final 33

## 7. Lo que NO está aquí
- Los **mentores** (Diapasón, Barlovento, Cantera, Concha, Lucero), Tictac y los golems son modelos aparte que se colocan en las anclas `PuntoNPC_*`; los previews los muestran congelados.
- Los 15 **juegos** del Foso son solo props decorativos (5 tipos × 3); la lógica de cada juego y la escritura de `progreso._story.faroles` están por programar.
- Las **escenas** (C14 el descenso, C16 la voz de Lucero, la secuencia de los 6 murales, el silencio del Final B), las cámaras animadas y los VFX (anillos, espuma, estela, niebla, confeti, polvo, goteras) son anclas + grupos ocultos que enciende el código.
- El **Libreto 3D** no entra en esta fase.
- Probado solo en Luau puro y Blender; los mocks de CFrame solo modelan traslación y giro en Y (no cabeceo/alabeo: `Eco.campana` y las Parts con `rot` en X/Z no se verifican numéricamente).
