# Entregas recibidas (sin trabajar todavía)

El dueño manda los paquetes por partes y avisa cuando hay que empezar a
trabajarlos. Aquí queda lo que llegó, dónde está y lo que hay que saber antes
de empezar. Cuando se trabaje un paquete, su detalle pasa al README del
proyecto (como el Tambor y la Comba) y aquí se marca como hecho.

## 3 · Duelo de Líneas — recibido el 28/11/2026 (HECHO el 28/11: ver el README, "EL DUELO DE LÍNEAS")

Llegó en 8 zips (`duelo_1_zona` … `duelo_6_vfx_codigo`). Ya están
descomprimidos y ordenados en `3-duelo/`, con la misma forma que `1-tambor/` y
`2-comba/`. Son 317 archivos y unos 61 MB.

**La guía para empezar es `3-duelo/IMPLEMENTACION.md`.** Resumen:
- Es un minijuego de 2-4 líneas en una pista de 24×24 casillas, al compás.
  Tocar es girar, y si aciertas el tiempo es un giro dorado. Se juega al mejor
  de 3, con bots de relleno.
- **Sustituye al LABERINTO** (id de cobro `"maze"`), en el mismo claro. (Al final: clave `"duelo"` y en el prado de la antigua Lluvia, porque el sitio del Laberinto ya es la Galería.)

| Carpeta | Qué hay |
|---|---|
| `codigo/` | `DueloLogica`, `DueloBot`, `DueloServidor`, `DueloJuego` y `pruebas/` (logica, bot) |
| `zona/` | `roblox/ConstruirZonaDuelo.lua` + `ZonaDueloData.lua` (543 piezas, anclas, marcador, palanca de bots, metrónomo); `render/` |
| `personajes/` | Don Agujas (golem guardagujas), Paco Bocina (cuervo comentarista) y Tomasa Remaches (mecánica): datos, clips, diálogos y `RegistroRitmo` en `roblox/`; `modelo/` y `render/` para ver |
| `sonidos/` | `juego/` (36), voces y efectos de los 3 personajes, y `roblox/SonidosDueloConfig.lua` (4 bucles de música de 100 a 136 bpm) |
| `ui/` | `DueloUIConfig.lua`, `png/` (pantallas, botones, iconos), `png_index.json`, `DISENO_ui.md`, `mockups/` (maquetas grandes) |
| `vfx/` | `roblox/VFXDuelo.lua`, `png/` (17 texturas), hoja y demo |
| `_gen/` | Los scripts con los que se generó el paquete (Python): no se ejecutan, solo de referencia |

Avisos:
- El zip 6 traía también `1-tambor/codigo/RitmoCore.lua`. Es idéntico al que
  ya había, así que no se tocó.
- También traía `_scripts/comun_entrega.py` (ayudante de los generadores), que
  quedó en `_scripts/`.
- Los `.rbxm`/`.rbxmx` que haya no entran en git (`.gitignore`): solo están en
  este PC.

## 4 · La Orquesta del Granero — recibido el 28/11/2026 (PENDIENTE, esperar el aviso)

Llegó en 8 zips (`orquesta_1_zona` … `orquesta_6_vfx_codigo`). Ya están
descomprimidos y ordenados en `4-orquesta/`: 327 archivos, unos 68 MB.

**La guía para empezar es `4-orquesta/IMPLEMENTACION.md`.** Resumen:
- Es un minijuego de ritmo para un director y todo el público cercano. La
  orquesta de animales toca y cada sección avisa un tiempo antes.
- El director da la entrada deslizando hacia esa sección justo a tiempo, y las
  entradas encadenadas suman Armonía.
- El público hace palmas a tiempo y llena el Ovaciómetro.
- **Sustituye a LLUVIA DE NOTAS** (id de cobro `"notes"`), en su mismo prado. (OJO: ese prado ya es del Duelo. Buscar otro sitio de verdad libre, contando que la zona puede ir girada; si no cabe, bajo tierra o en alto, como pide el dueño.)

| Carpeta | Qué hay |
|---|---|
| `codigo/` | `OrquestaLogica`, `OrquestaServidor`, `OrquestaJuego` y `pruebas/` |
| `zona/` | `roblox/ConstruirZonaOrquesta.lua` + `ZonaOrquestaData.lua`; `render/` |
| `personajes/` | Maese Fuelle (golem armonio), Remigio Pajares (acomodador) y Lula Clavijas (afinadora): datos, clips, diálogos y `RegistroRitmo` en `roblox/`; `modelo/` y `render/`. Los músicos son los animales del lobby |
| `sonidos/` | `juego/` (42), voces y efectos de los 3 personajes, y `roblox/` con la config |
| `ui/` | config, `png/` (pantallas, botones, iconos), `mockups/` |
| `vfx/` | `roblox/`, `png/` (17 texturas), hoja y demo |
| `_gen/` | Los generadores (Python): solo de referencia |

Avisos:
- `RitmoCore.lua` y `_scripts/comun_entrega.py` venían repetidos; eran
  idénticos a los que ya había y no se tocaron.
- **`personajes/roblox/RegistroRitmo.lua` es DISTINTO en el Duelo y en la
  Orquesta**: cada paquete añade sus golems. Al implementarlos hay que juntar
  los dos en uno solo, sin pisar el que ya usan el Tambor y la Comba.

## 5 · La Campanería — recibido el 28/11/2026 (PENDIENTE, esperar el aviso)

Llegó en 8 zips (`campanas_1_zona` … `campanas_6_vfx_codigo`). Ya están
descomprimidos y ordenados en `5-campanas/`: 333 archivos, unos 66 MB.

**La guía para empezar es `5-campanas/IMPLEMENTACION.md`.** Resumen:
- Es un minijuego de ritmo COOPERATIVO para hasta 6 jugadores, y cada jugador
  es una campana (Do, Re, Mi, Sol, La, Do agudo).
- Se entra pisando su círculo. Se tañe cuando la luz llega abajo y, en las
  notas largas, hay que mantener pulsado.
- Un autómata toca las campanas libres. Si todo el coro acierta una frase
  entera, repica la campana mayor.
- **Clave de cobro NUEVA `"campanas"`, en un CLARO NUEVO** del parque: no
  sustituye a ningún minijuego.

| Carpeta | Qué hay |
|---|---|
| `codigo/` | `CampanasLogica`, `CampanasServidor`, `CampanasJuego`, `RitmoCore` (idéntico al del Tambor) y `pruebas/` |
| `zona/` | `roblox/ConstruirZonaCampanas.lua` + `ZonaCampanasData.lua`; `render/` |
| `personajes/` | Tío Crisol (golem fundidor, nº 106), Adelina Repiques (campanera medio sorda) y Gaspar Cigüeño (cigüeña cartera): datos, clips, diálogos y `RegistroRitmo` en `roblox/`; `modelo/` y `render/` |
| `sonidos/` | `juego/`, voces y efectos de los 3 personajes, `registro.json` y `roblox/` con la config |
| `ui/` | `CampanasUIConfig.lua`, `png/`, `png_index.json`, `DISENO_ui.md`, `mockups/` |
| `vfx/` | `roblox/`, `png/`, hoja y demo |
| `_gen/` | Los generadores (Python): solo de referencia |

Avisos:
- `RitmoCore.lua` y `_scripts/comun_entrega.py` venían repetidos e idénticos:
  no se tocó nada.
- El `RegistroRitmo.lua` de la Campanería es **igual al de la Orquesta** (y
  distinto del del Duelo). Al juntarlos, partir del de la Orquesta/Campanería
  y añadir lo del Duelo.

## Orden de trabajo previsto (cuando el dueño avise)
1. Duelo de Líneas (sustituye al Laberinto).
2. La Orquesta del Granero (sustituye a Lluvia de Notas).
3. La Campanería (claro nuevo).
4. Después, "el montonazo de cosas más" que mande el dueño, siguiendo su plan.
