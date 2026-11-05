# Plan de trabajo: el gran rediseño (03/11/2026)

Lo que pidió el dueño, ordenado en fases. Cada fase se cierra con
pruebas (`lune run tools/test`), compilación, capturas en Studio (modo
edición, sin Probar) cuando hay algo que ver, README y commit. Si se acaba
el uso a mitad, se retoma por la primera casilla sin marcar.

**La dirección de todo**: menos infantil. Elegante, rústico y acogedor
(madera, cabaña, luz cálida), minimalista como el juego pero no aburrido.
Modelos en estilo VOXEL (cubitos, como Morita, el Chigüiro, el T-Rex y la
Pareja de Gala), nada de óvalos. Iconos propios, no emojis.

## Fase 1. Lo rápido que molesta al jugar
- [x] Los personajes 3D NO reaccionan a cada giro: solo correr, caer y el
      impulso hacia arriba (se apaga la reacción de giro en el paquete).
- [x] Quitar la etiqueta "3D" de las fichas de personajes en la tienda.

## Fase 2. El catálogo de líneas, adornos y efectos
- [x] Líneas: rehacer el catálogo. Menos y mejores, ordenadas por familias
      (Clásicas, Neón, Metales, Degradados, Patrones), MÁS BARATAS (son
      recolores). Quien ya tenga una que desaparece, conserva una
      equivalente.
- [x] Adornos de cabeza: rehacerlos todos, del tamaño justo para la línea,
      bien hechos, y comprobarlos con capturas sobre la línea.
- [x] Efectos (estelas): se QUITAN de la tienda y del juego (no se veían).
      Lo guardado no se rompe.
- [x] Vista previa de líneas y adornos como la de los personajes: de cerca,
      grande y girando, no desde lejos.

## Fase 3. Seis personajes a estilo voxel
- [x] Zorro Ártico, Pingüino, Colibrí, Oso Polar (con gafas), Fantasmita y
      Rey Slime rehechos a cubitos, con el nivel de detalle de Morita.
      Mismas animaciones (correr, caer, impulso). Nueva foto en la hoja de
      la tienda.

## Fase 4. Entrar al juego: carga, aviso, bienvenida, sonidos
- [x] Aviso de luces fuertes (fotosensibilidad): aparece un momento, se
      desvanece, y luego la pantalla de carga.
- [x] Pantalla de carga rehecha, más trabajada (no "de IA"), y que NO se
      salte sola: botón para entrar.
- [x] Bienvenida nueva en lugar del avatar saludando: algo más "cool" y del
      juego, con un sonido acorde.
- [x] Sonidos: cambiar los infantiles (botones, menú, etc.), dejar los de
      ganar. Música del lobby nueva, elegante.

## Fase 5. La interfaz, de pastel a elegante
- [x] Nueva paleta: fondos oscuros cálidos, madera, crema y un acento
      dorado; botones con relieve pero sobrios. HUD del juego, pausa,
      resultados, plaza, menús.
- [x] La tienda (pantalla) con aire de cabaña: madera, luz cálida, sin
      blanco saturado.

## Fase 6. El lobby principal
- [x] Zona donde apareces: rehecha a fondo, con identidad del juego, más
      ordenada y entendible (se queda el césped y la naturaleza).
- [x] La tienda del lobby: cabaña de madera GRANDE y acogedora; el
      destacado del día en un pedestal que no ocupe media tienda; la
      pasarela de líneas más pequeña y fuera de la entrada.
- [x] El podio del top 3 y los edificios principales, rehechos.
- [ ] Revisar uno por uno los modelos (faroles, bancas, sillas...) hasta
      que estén bien diseñados.

## Fase 7. Los animales del mapa a voxel
- [ ] Las ~52 especies de `LobbyFauna` rehechas a cubitos, cada una bien
      trabajada (ojos, orejas, patas, colas), manteniendo sus animaciones,
      tareas y montar.

## Fase 8. Ordenar el mapa de las zonas
- [x] Buscar y arreglar piezas superpuestas, cosas metidas en el terreno o
      en el agua, desorden visual; reorganizar donde haga falta
      (04/11/2026, primera tanda: revisor automático en Studio, arroyo,
      duna, cosas giradas al azar, cosas sueltas fuera, colores apagados,
      silo, pacas, casas, tiendas, pagoda, depósito, acacias, iglús y
      portales a cubitos; ~18 600 → ~12 100 partes. Ver README). El
      dueño lo revisó: "se ve bien".
- [ ] Segunda tanda: los peñascos del borde (bloques lisos), la selva algo
      vacía, y zona por zona lo que queda (granero, templo, saloon,
      pirámide, cerezos...). Antes, que el dueño mire la primera tanda.

## Fase 9. Juegos de mesa con identidad
- [ ] Ajedrez: piezas 3D propias con estética musical, e imágenes 2D de
      las piezas (no iniciales).
- [ ] Damas, tres en raya, cuatro en raya: mismo juego, arte nuevo del
      juego, nada infantil.

## Dónde quedó (03/11/2026, se acabó el uso)
- Hecho: fases 1 a 5, la tienda-cabaña (fase 6) y la plaza a medias:
  suelo de piedra, adoquines con aro de latón, vinilo con etiqueta
  burdeos, arco del tutorial de nogal, luces del ritmo cálidas y una
  pérgola de madera con bombillas y bancos (último commit; la pérgola y
  las luces del ritmo NO se han visto aún en Studio).
- Siguiente: ver la plaza en Studio y ajustar la pérgola; luego el podio
  del top 3, los modelos (faroles, bancas), fases 7, 8 y 9.

## Fase 6b. El lobby a fondo (pedido del 04/11/2026)
"No es solo un recolor": mejorar de verdad la forma y el detalle de todo
lo que queda, más grande si hace falta (se puede ampliar el mapa).
- [ ] Menos saturado en general, una misma estética (ni chillón ni gris).
- [x] Quitar los adornos de colores que flotan en el cielo; en su lugar
      algo suave (chispas, luciérnagas, polvo de luz).
- [x] El aro alrededor del tocadiscos de la plaza: sin contrastes fuertes.
- [x] El laberinto: un laberinto de verdad, sin poder ver el camino desde
      lejos ni subir la cámara para hacer trampa.
- [x] Taller y Pabellón del desafío: rehechos (no solo color), más grandes
      y detallados.
- [ ] Los minijuegos (Simón, baldosas, lluvia de notas, pesca, torre),
      la zona de los mundos, la Academia y el club de juegos de mesa: al
      estilo nuevo, con mejor estructura.
- [ ] Ampliar el mapa si hace falta espacio.
- [x] Bancas, sillas y mesas del parque revisadas una a una (04/11/2026:
      banca de nogal y hierro, mesas de merendero).
- [x] Jardines rehechos: fuente de piedra, merendero, molino; la roca de
      los amigos en piedra caliza.
- [x] El lobby como CAMPAMENTO: atardecer casi de noche, pinos sin nieve,
      fogatas con tiendas, árboles sueltos fuera (04/11/2026).
- [x] Cielo calmado: fuera el sol de dibujo, el viento con estela, casi
      todos los pájaros y las líneas lejanas; nubes de cubos de atardecer.
- [x] Lago en su propia zona con agua de verdad de Roblox, hondo, con
      muelle, caseta de pesca y barca; lejos de la tienda.
- [x] Pasto semialto en todo el suelo (alrededor del jugador) y caminos de
      losas de piedra; fuera piedrecitas, flores sueltas y lomas.
- [x] Pasto de Roblox (terreno) en todo el parque; solo pinos, con
      variantes; la cúpula de vidrio y madera sobre el parque.
- [ ] Que el dueño lo vea y diga qué falta (después: jardines, roca de los
      amigos, bancas).
