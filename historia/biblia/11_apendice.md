## 14. Apéndice

### 14.1 Glosario
**Calderón** (fermata): signo musical que manda *sostener* una nota. · **Concertino:** remix de los cinco niveles de un acto. · **Gran Teclado:** las 25 teclas (golems) de la plaza. · **Foso:** zona subterránea (orquesta del teatro / Galería de juegos). · **Hilo:** la línea del jugador (y su diseño por acto). · **Libreto:** el panel donde se ven las Páginas y las escenas. · **Mudos:** los muñecos de fieltro de Sordina. · **Páginas de la Partitura:** las 10 piezas secretas del lore. · **Pinta:** la mariquita compañera de Lucero. · **Sellos:** lacre rojo/verde/dorado de cada capítulo.

### 14.2 Nombres que se usan (para no repetir al crear contenido)
**Guardianes (25):** Compás, Primavera, Girasoles, Cerezo, Bambú, Selva, Sabana, Desierto, Oasis, Cañón, Playa, Arrecife, Manglar, Otoño, Luciérnagas, Pantano, Hongos, Cristal, Ruinas, Volcán, Tormenta, Invierno, Glaciar, Aurora, Montaña.
**Artesanos (6):** Maese Péndulo, Tío Molinete, Doña Badajo, Don Agujas, Maese Fuelle, Tío Crisol.
**Personajes de minijuegos (12):** Celestina Redobles, Don Garzón Altavoz, Pita Cuentasaltos, Tito Cordel, Paco Bocina, Tomasa Remaches, Remigio Pajares, Lula Clavijas, Adelina Repiques, Gaspar Cigüeño (y el autómata **Tictac**).
**Nuevos de la historia:** Don Sordina, Los Mudos (Raso, Plomo, Polilla), Doña Concha, Doña Tarabita, Capitana Diapasón, Maruja Cantera, Aníbal Barlovento, Madama Batuta; Lucero (la novia) y su mariquita Pinta.
**Lugares nuevos:** Gran Teatro del Compás, Gran Teclado, Escenario (restaurado), Muelle de la Capitana (*La Corchea*), Mirador del Calderón, Faro de los Vientos, el Foso, Cámara del Eco, el Libreto.

### 14.3 Fuentes de la investigación
- Dancing Line, narración ambiental sin diálogos: [NoobFeed](https://www.noobfeed.com/reviews/dancing-line-review); estructura emocional de cada nivel y retroalimentación visual de los aciertos: [Zhihu](https://www.zhihu.com/en/answer/297100690).
- Sky: narración por murales, espíritus y temporadas: [Game Developer](https://www.gamedeveloper.com/design/crafting-the-mobile-friendly-atmospheric-storytelling-of-i-sky-children-of-the-light-i-), [Nintendo Life](https://www.nintendolife.com/news/2021/07/feature_thatgamecompany_on_sky_children_of_the_light_and_seeking_humanitys_brighter_side).
- Patapon: llamada y respuesta, órdenes que se recuerdan por el sonido: [PlayStation Blog](https://blog.playstation.com/archive/2017/08/01/the-complete-story-behind-rhythm-action-classic-patapon-as-told-by-the-games-creators).
- Rhythm Heaven: desbloqueo por rango y remix cada cinco niveles: [Wiki](https://rhythmheaven.fandom.com/wiki/Rhythm_Game), [Kotaku](https://kotaku.com/rhythm-heaven-s-remix-stages-are-genius-1712462339).
- Alto's Odyssey: el entorno como protagonista y paisajes que sugieren una historia mayor: [Game Developer](https://www.gamedeveloper.com/business/road-to-the-igf-team-alto-s-i-alto-s-odyssey-i-).
- Del propio proyecto: `PLAN_GOLEMS.md`, `PLAN_PERSONAJE.md` (novia), `PLAN_DOMO.md`, `ESCANEO_NIVEL1.md`, `PROPUESTA_MINIJUEGOS.md`, `ENCARGO_CLAUDE.md` (juegos de mesa) y el código en `dancing-line/src` (`Lobby.luau`, `Minigames.luau`, `Achievements.luau`, `Titles.luau`, `Levels/*`).

### 14.4 Originalidad
Todos los nombres, formas, frases y motivos de esta historia son propios. De las referencias solo se toma **cómo se hace** (estructura, ritmo de desbloqueo, narración ambiental), nunca personajes, mundos, melodías ni diálogos de otros juegos. Las canciones de cada capítulo **no existen aún**: se describe su ánimo y su bpm; el audio lo elige o compone Juan.

### 14.5 Limitaciones honestas
- No he probado nada dentro de Roblox Studio. `StoryData.lua` sí se probó con Luau (pasa sus pruebas).
- El código de Juan que tengo en disco es una copia antigua: **no incluye** la zona subterránea construida, ni el modo Espejo, ni el Dúo de pareja. Por eso están marcados **[CONFIRMAR CON CLAUDE]**.
- Los nombres de los cosméticos (estelas, hilos) y los títulos son **propuestas**; hay que dibujarlos con el sistema de `LineSkins`.
- Los cálculos de recompensa en notas son una propuesta que Claude debe ajustar a la economía real.
