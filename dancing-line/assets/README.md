# assets — el trabajo hecho a mano, respaldado

Lo que se construye **dentro del place** (escenarios y prefabs) no vive en
git por sí solo: vive dentro del archivo `.rbxl`, que es binario y no está
versionado. Si ese archivo se pierde o se corrompe, ese trabajo se va con
él. Esta carpeta es la copia.

## `scenes/` — escenarios (datos)

Un escenario de `ReplicatedStorage.Scenes` es un Model de partes, así que
se puede guardar como **datos** (el mismo formato de `LevelData`) y
reconstruir tal cual. Son archivos JSON legibles y con diff.

Exportar (en Studio, modo edición):

```lua
local HttpService = game:GetService("HttpService")
local LevelData = require(game.ReplicatedStorage.DancingLine.LevelData)
local model = game.ReplicatedStorage.Scenes.Level01
print(HttpService:JSONEncode({ version = 1, scene = model.Name, objects = LevelData.objectsFromModel(model) }))
```

Restaurar:

```lua
local HttpService = game:GetService("HttpService")
local LevelData = require(game.ReplicatedStorage.DancingLine.LevelData)
local data = HttpService:JSONDecode("<el contenido del json>")
local model = LevelData.buildModel(data, data.scene)
model.Parent = game.ReplicatedStorage.Scenes
```

Estado: vacía. Los niveles viejos (Level01, Level02 y su escenario) se
borraron el 04/10/2026 al pasar al modelo nuevo (ver el README, "EL MODELO
NUEVO"); si alguna vez hicieran falta, siguen en el historial de git.

## `prefabs/` — prefabs (binario)

Un prefab puede tener **uniones** (`UnionOperation`), y una unión no se
puede reconstruir desde datos: hay que guardar el binario. Por eso los
prefabs se guardan como `.rbxm` y `.gitignore` hace una excepción para
esta carpeta.

Exportar: en Studio, clic derecho sobre el Model en
`ReplicatedStorage.Prefabs` → **Save to File…** → guardarlo aquí con su
mismo nombre.

Restaurar: clic derecho en `ReplicatedStorage.Prefabs` → **Insert from
File…**.

Pendiente: `Silla.rbxm` (10 uniones) — hay que exportarla a mano.
