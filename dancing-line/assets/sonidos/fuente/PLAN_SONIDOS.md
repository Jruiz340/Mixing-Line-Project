# Sonidos de golems y animales

Todo es audio sintetizado por código. No hay muestras externas (ver `FUENTES.txt`). Los golems no hablan ningún idioma: balbucean con sílabas inventadas.

## 1. Contenido

| Pack | Archivos (.ogg mono) | Qué trae |
|---|---|---|
| Golems · voces | 25 × 22 = 550 | 10 sílabas para blips, 9 emotes y 3 frases de "hablar" |
| Golems · sfx | 25 × 9 = 225 | 3 pisadas, emerger, estatua, despertar_estatua, sentarse, bucle de ambiente y ding |
| Animales | 395 | 62 especies × (3 voces + feliz), 67 sonidos de clips especiales, 18 bucles de ambiente y 62 sonidos compartidos (`_comun/`): pisadas, comer, ronquido y sacudirse |

### Identidad de cada voz de golem
- **Timbre:** sale del material. Algunos ejemplos:
  - piedra: grava y temblor
  - hielo y cristal: campanitas
  - hojas: soplo
  - bambú y liana: tubo hueco
  - agua: burbujeo
  - lava: chisporroteo
  - aurora: coro brillante
  - tormenta: zumbido eléctrico
  - Compás: notas de escala
- **Tono:** sale del tamaño. Montaña y Glaciar son graves; Luciérnagas y Pantano, agudos.
- **Forma de hablar:** sale de la personalidad (`Golem.PERSONALIDAD`). Pantano es nervioso y rápido; Otoño, lento y dormilón; Invierno, áspero y gruñón; Compás, cantarín.

### Emotes (`voz/emote_*`)
`saludo`, `pregunta`, `afirmar`, `negar`, `risa`, `enojo`, `triste`, `sorpresa` y `bostezo`.

### Pisadas por material
tierra, nieve, arena, hojas, madera, barro, piedra pesada, pinzas (cangrejo), cristal, blando (hongo), desliz (aurora), raíces, hielo, vidrio (farol), marmol, tortuga y tambor.
Tormenta flota, así que en lugar de pisar suena un zumbido con chispas.

### Animales: pisadas compartidas (`animales/_comun/pasos/<set>_1..3`)
`diminuto`, `pequeno`, `zarpa`, `oso`, `pezuna`, `pezuna_grande`, `pesado`, `ave`, `ave_grande`, `palmipedo`, `pinguino`, `reptante`, `salto`, `alas`, `alas_peq`, `nado`, `aleteo_mariposa`, `insecto` y `rodar`.

## 2. Instalación en Roblox (cliente)
1. Copia a `ReplicatedStorage` (o junto a tus módulos de golems y animales) los módulos de `roblox/`:
   - `SonidosCore`
   - `GolemSonidos`
   - `GolemSonidosConfig`
   - `AnimalSonidos`
   - `AnimalSonidosConfig`
   - `FasesPasos`
2. Sube los `.ogg` con **Asset Manager → Bulk Import** y pega cada id en `IDS` del config correspondiente, como `"rbxassetid://123…"`.
   - La clave es la ruta del archivo sin la extensión. Ejemplos: `primavera/voz/silaba_01` y `_comun/pasos/zarpa_2`.
   - Un id vacío no suena y no da error, así que puedes ir subiendo por partes.
   - `codigo/_gen/rellenar_ids.py` pega los ids automáticamente desde un CSV `ruta,id`.
3. Voz de los golems por letra:
   - Reemplaza `BurbujasDialogo` por `roblox/parches/BurbujasDialogo.lua`. Son 6 líneas: añade `op.alLetra(i, letra)` y `op.alTerminarEscribir()`. Los cambios están en el `.diff`.
   - Sin el parche también funciona: `GolemSonidos` simula el tecleo con los mismos tiempos, aunque puede desfasarse si hay frases en cola.

```lua
-- LocalScript
local GolemSonidos = require(RS.GolemSonidos)
local AnimalSonidos = require(RS.AnimalSonidos)

local modelo, anim = Golem.crear("primavera", cf)
GolemSonidos.agregar(modelo, anim, "primavera")       -- pisadas, emotes por clip, ambiente
GolemSonidos.decir(modelo, "¡Hola, viajero!")        -- burbuja + balbuceo letra a letra
prompt.Triggered:Connect(function() GolemSonidos.ding(modelo) end)

local a = gestor:agregar(animal)                       -- AnimalAnimator
AnimalSonidos.agregar(animal, a)                       -- usa el atributo "Especie"
AnimalSonidos.feliz(animal)                            -- al acariciarlo
```

## 3. Qué suena solo (enganchado a los clips)

### Golems (`GolemSonidosConfig.ACCIONES`)

| Clip | Sonido |
|---|---|
| saludar | emote_saludo |
| asentir | emote_afirmar |
| negar | emote_negar |
| reir / feliz | emote_risa |
| enojado | emote_enojo |
| triste | emote_triste |
| senalar | emote_pregunta |
| explicar | hablar_* |
| despertar | emote_sorpresa |
| dormir | emote_bostezo |
| sentarse / levantarse_sentado | sfx/sentarse |
| emerger, estatua, despertar_estatua | sus sfx |
| hablar (en bucle) | frases hablar_1..3 con pausas, salvo mientras una burbuja escribe |

Otros sonidos automáticos de los golems:
- **Pisadas:** se sincronizan con `caminar` y `correr` según las fases del ciclo de `FasesPasos.lua`. Esas fases se calcularon de cada clip, en el momento en que cada pierna llega al frente.
- **Ambiente de criaturas:** suena en bucle cerca del golem; baja a la mitad cuando duerme y se calla en modo estatua.
- **Blips:** suena una sílaba cada N letras (`PERFIL.cadaLetras`: 2 en parlanchines, 4 en lentos), con variación de tono (`variacionTono`) y velocidad de texto propia (`velocidadTexto`). La misma letra suena parecida cada vez, así el balbuceo parece una frase. Si la frase acaba en `?` se añade emote_pregunta al final; si acaba en `!`, a veces suena afirmar.

### Animales (`AnimalSonidosConfig`)
- **Clips comunes:**

  | Clip | Sonido |
  |---|---|
  | feliz / comer_mano / bailar | feliz |
  | mirar_jugador | una voz al azar |
  | asustado | voz_3 más aguda |
  | comer | `_comun/comer_<talla>` |
  | idle_sacudir | `_comun/sacudirse` |
  | dormir | ronquido compartido según la talla |

- **Clips propios:** aullar, rugir, trompeta, balar, croar, cascabel, bip_bip, resoplar, encabritarse, tambor_barriga, aplaudir, nadar, comer_bambu, poner_huevo y otros. `jadear` suena en bucle mientras dura el clip.
- **Pisadas:** 4 apoyos por ciclo en cuadrúpedos, con las patas traseras más suaves.
  - Las aves que vuelan usan `alas` en `volar` y `planear`; las que nadan, `nado` en `nadar` y `flotar`.
  - Serpiente, koi, mariposa y rodadora no tienen patas, así que suenan a ritmo fijo.
- **Ambiente** donde tiene sentido:

  | Animal | Ambiente | Cuándo |
  |---|---|---|
  | gato | ronroneo | echado, feliz o sentado |
  | perro | jadeo | sentado |
  | vaca, longhorn, ñu, camello, camellito y jirafa | rumia | idle |
  | osos y pandas | ronquido | dormido |
  | koi | burbujas | idle |
  | gallina | cloqueo suave | idle |
  | capibara | ronroneo con clics | idle |
  | rodadora | viento | idle |

- **Voces espontáneas:** cada 9–22 s, si el animal está en idle y hay un jugador cerca.

## 4. Mezcla, 3D y móvil
- **Loudness:**
  - voces y emotes ≈ −16 LUFS
  - pisadas entre −18 y −28 LUFS según el tamaño
  - efectos ≈ −17/−19 LUFS
  - bucles de ambiente entre −26 y −28 LUFS
  - pico máximo de −1 dBFS en todos los archivos
- **Formato:** mono, para que el 3D funcione bien. Silencio recortado y fundidos de 2–12 ms.
- **3D:** `RollOffMode = InverseTapered`.
  - Golems: volumen completo hasta 10 studs; dejan de oírse a 70.
  - Animales: 6 y 50 studs.
- **Límite de voces:** 10 sonidos simultáneos (`MAX_VOCES`). Cuando se llena, solo entran voces y emotes, y las pisadas y los bucles se descartan primero.
- **Distancias de corte:** a más de 45 studs de la cámara (30 en animales) no se reproducen pisadas. El ambiente solo suena a menos de 40 (28) studs. Esto ahorra CPU en móviles.
- **Mezcla global:** todo pasa por los `SoundGroup` "Golems" y "Animales" de SoundService, para poner un control de volumen en el menú.

## 5. Calidad (autocomprobación)
- **Espectrogramas:** `demos/hoja_golems_voces.jpg` y `demos/hoja_animales_voces.jpg`.
- **Script de chequeo:** revisa picos, NaN, bordes sin fundido, saltos (clicks) y bucles que saltan o tienen silencio.
  - Avisos que quedan, todos intencionales:
    - el golpe seco inicial de `despertar_estatua`;
    - las chispas de los bucles de tormenta, volcán y manglar;
    - los bucles con pausas naturales (rumia, ronquido, cloqueo y notas de Compás).
- **Prueba de la lógica Luau** (`codigo/_gen/prueba`): 18/18 casos OK con stubs de la API de Roblox, cubriendo pisadas por fase, emotes por clip, bucle de hablar, blips por letra, estatua, ding, aullar, comer por talla, jadeo en bucle, ronquido, reptar y ronroneo. **No está probado en Studio.**

## 6. Regenerar o ajustar
```
cd codigo/_gen
python3 golems.py [nombre…]      # 25 golems (≈75 s)
python3 animales.py [especie…]   # 62 animales (≈40 s)
python3 config_luau.py           # regenera los configs (¡borra los ids pegados! usa rellenar_ids.py después)
python3 demos.py ; python3 hojas.py ; python3 chequeo.py ../golems
```
- La voz de cada golem se define en `golems.py` → `P[nombre]`: `f0`, `escala`, `vel`, `rango`, consonantes, vocales y material.
- Cada animal se define en `animales.py` → `AN[especie]`.
