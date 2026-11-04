# Guía para crear los pases y productos de Mixing Line

Para el bot que va a crearlos en el **Creator Hub** de Roblox. Al terminar,
hay que devolver la **tabla final** (al final de esta guía) con el número de
cada uno: ese número se pone en el juego (`Config.luau`). Mientras un número
sea 0, la tienda del juego muestra "Pronto" y no lo vende.

- Experiencia: **Mixing Line** (universe id `10766271409`).
- Dónde: https://create.roblox.com/dashboard/creations → la experiencia →
  **Monetización** (Monetization).
- No publicar ni cambiar nada más de la experiencia.

## Reglas importantes

1. Los **nombres, descripciones y precios** deben ser **exactamente** los de
   abajo. El juego muestra esos mismos precios: si no coinciden, el jugador
   ve un precio y paga otro.
2. Todos los pases y productos deben quedar **en venta** (On Sale / A la
   venta activado).
3. **No** crear nada que no esté en esta lista y no borrar nada que ya exista.
4. Si ya existe uno con el mismo nombre, **no** crear otro igual: usa el que
   ya hay, corrige su precio y su descripción si hace falta, y apunta su
   número.
5. Imagen de cada uno: cuadrada, 512×512, sin texto. Si no hay imagen
   todavía, se puede crear sin imagen y ponerla después; no bloquea nada.
6. El número que hay que apuntar:
   - **Pases**: el *Pass ID*, que sale en la página del pase y en su enlace
     (`.../passes/NÚMERO/...`).
   - **Productos**: el *Product ID* (no el Asset ID), que sale en la lista
     de Developer Products.

---

## A. PASES (Game Passes): se compran una vez y duran para siempre

Monetización → **Passes** → *Create a Pass*.

### A1. VIP
- **Nombre:** `VIP`
- **Precio:** **299 Robux**
- **Descripción:**
  > +50 % de notas para siempre en todo lo que ganas jugando, el título VIP ✦ sobre tu cabeza y tu nombre dorado en la plaza.
- **Imagen (idea):** emblema circular de latón con una estrella de cuatro
  puntas crema en el centro, fondo azul noche.
- Clave en el juego: `vipPass`

### A2. Pack Premium
- **Nombre:** `Pack Premium`
- **Precio:** **249 Robux**
- **Descripción:**
  > Tres diseños exclusivos que no se venden con notas: la línea Nebulosa, las Alas de oro y la Corona de diamante. Y el título ★ Superestrella ★.
- **Imagen (idea):** corona de latón con un diamante celeste encima, sobre
  fondo morado oscuro con destellos.
- Clave en el juego: `packPass`

### A3. Tu avatar corriendo
- **Nombre:** `Tu avatar corriendo`
- **Precio:** **199 Robux**
- **Descripción:**
  > Tu propio personaje de Roblox ES la línea: corre en su lugar en todos los niveles.
- **Imagen (idea):** silueta de un personaje de bloques corriendo sobre una
  línea roja coral en zigzag, fondo azul noche.
- Clave en el juego: `avatarPassId`

---

## B. PRODUCTOS (Developer Products): se compran las veces que quieran

Monetización → **Developer Products** → *Create a Developer Product*.

### B1. Notas x2
- **Nombre:** `Notas x2`
- **Precio:** **49 Robux**
- **Descripción:**
  > Ganas el doble de notas durante 30 minutos. Si compras otro con uno activo, se suma el tiempo.
- Clave en el juego: `notas2`

### B2. Suerte de pesca x3
- **Nombre:** `Suerte de pesca x3`
- **Precio:** **39 Robux**
- **Descripción:**
  > Tres veces más suerte pescando en el lago durante 30 minutos. Si compras otro con uno activo, se suma el tiempo.
- Clave en el juego: `luck`

### B3. 500 notas
- **Nombre:** `500 notas`
- **Precio:** **59 Robux**
- **Descripción:**
  > Un saquito de 500 notas para la tienda.
- Clave en el juego: `notas500`

### B4. 1500 notas
- **Nombre:** `1500 notas`
- **Precio:** **149 Robux**
- **Descripción:**
  > Un cofre de 1500 notas para la tienda (¡+25 % gratis!).
- Clave en el juego: `notas1500`

### B5. 5000 notas
- **Nombre:** `5000 notas`
- **Precio:** **399 Robux**
- **Descripción:**
  > Una montaña de 5000 notas para la tienda (¡+50 % gratis!).
- Clave en el juego: `notas5000`

---

## Al terminar: devuelve esta tabla rellena

| Tipo | Nombre | Precio | Clave en el juego | Número (ID) |
|---|---|---|---|---|
| Pase | VIP | 299 | `vipPass` | |
| Pase | Pack Premium | 249 | `packPass` | |
| Pase | Tu avatar corriendo | 199 | `avatarPassId` | |
| Producto | Notas x2 | 49 | `notas2` | |
| Producto | Suerte de pesca x3 | 39 | `luck` | |
| Producto | 500 notas | 59 | `notas500` | |
| Producto | 1500 notas | 149 | `notas1500` | |
| Producto | 5000 notas | 399 | `notas5000` | |

Además:
- Para cada uno, confirma que quedó **A la venta**.
- Avisa si alguno ya existía (y con qué número), o si alguno no se pudo
  crear y por qué.
- **No** pegues en el chat contraseñas, cookies ni códigos de cuenta: solo
  los números de la tabla.

Cuando tenga la tabla, la paso al juego (`Config.premium` y
`Config.avatarPassId`) y la tienda Premium empieza a vender.
